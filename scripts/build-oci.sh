#!/usr/bin/env bash
# Converte a ISO ARM64 mais recente do volume de compilação em imagem Docker,
# usando o script oficial upstream/scripts/iso-to-oci, e aplica uma camada
# que mascara o systemd-binfmt.
#
# Por quê: rodando em --privileged, o systemd-binfmt do container limpa os
# registros binfmt_misc da VM do Docker Desktop (que são compartilhados),
# quebrando a emulação x86 (Rosetta/QEMU) de TODOS os containers até o
# Docker ser reiniciado. O iso-to-oci upstream ainda não mascara essa unit.
#
# Uso: scripts/build-oci.sh            -> imagem local vyos-arm64-lab:<versão> e :latest
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE="${BUILD_IMAGE:-vyos-build:rolling-arm64}"
VOLUME="${BUILD_VOLUME:-vyos-arm64-work}"
REPO="${OCI_REPO:-vyos-arm64-lab}"

# 1. Conversão oficial dentro do container de compilação (gera build/*.tar.xz)
docker run --rm --privileged -v "${VOLUME}":/work -w /work/src "${IMAGE}" \
  sudo sh -c 'rm -f vyos-*-oci-arm64.tar.xz && \
    scripts/iso-to-oci "$(ls -t build/vyos-*-arm64.iso | head -n1)" && \
    chown "$(stat -c %u:%g .)" vyos-*-oci-arm64.tar.xz'

TARBALL="$(docker run --rm -v "${VOLUME}":/work alpine:3 sh -c 'cd /work/src && ls -t vyos-*-oci-arm64.tar.xz | head -n1')"
VERSION="${TARBALL#vyos-}"; VERSION="${VERSION%-oci-arm64.tar.xz}"
TAG="$(printf '%s' "${VERSION}" | tr '+' '_')"   # '+' (versões antigas) não é permitido em tag Docker
echo "I: tarball ${TARBALL} (versão ${VERSION})"

# 2. Importa como imagem base
docker run --rm -v "${VOLUME}":/work alpine:3 cat "/work/src/${TARBALL}" | \
  docker import --platform=linux/arm64 \
    --change 'CMD ["/sbin/init"]' \
    --change 'HEALTHCHECK --start-period=10s CMD systemctl is-system-running' \
    - "${REPO}-base:${TAG}"

# 3. Camada local: mascara systemd-binfmt
docker build --platform=linux/arm64 -t "${REPO}:${TAG}" -t "${REPO}:latest" - <<EOF
FROM ${REPO}-base:${TAG}
RUN for u in systemd-binfmt.service proc-sys-fs-binfmt_misc.automount proc-sys-fs-binfmt_misc.mount; do \
      ln -sf /dev/null /etc/systemd/system/\$u; done
LABEL org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.licenses="GPL-2.0-only AND LGPL-2.1-only" \
      org.opencontainers.image.source="https://github.com/vyos/vyos-build"
EOF
docker images "${REPO}"
