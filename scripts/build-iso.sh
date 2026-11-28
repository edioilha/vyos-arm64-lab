#!/usr/bin/env bash
# Compila a ISO ARM64 a partir de upstream/ (vyos-build) usando o container
# de compilação nativo arm64. A compilação roda num volume Docker (não na
# pasta do macOS), porque o live-build precisa criar nós de dispositivo e
# permissões que o compartilhamento de arquivos do Docker Desktop não suporta.
#
# Uso: scripts/build-iso.sh [flavor]   (padrão: generic)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FLAVOR="${1:-generic}"
IMAGE="${BUILD_IMAGE:-vyos-build:rolling-arm64}"
VOLUME="${BUILD_VOLUME:-vyos-arm64-work}"
OUT="${ROOT}/out"
BUILD_BY="${BUILD_BY:-vyos-arm64-lab}"
# O .git não é copiado para o volume; a versão carrega o commit do upstream
UPSTREAM_SHA="$(git -C "${ROOT}/upstream" rev-parse --short=8 HEAD)"
# Sem '+': é aceito pelo build-vyos-image, mas não pode ir para tag Docker e o
# check-oci-container (make test-oci) deriva a tag da versão
VERSION="${VERSION:-$(date -u +%Y.%m.%d-%H%M)-rolling-${UPSTREAM_SHA}}"

mkdir -p "${OUT}"
docker volume create "${VOLUME}" >/dev/null

# Copia a árvore upstream (sem .git) para o volume, substituindo a anterior
tar -C "${ROOT}/upstream" --exclude=.git -cf - . | docker run --rm -i \
  -v "${VOLUME}":/work alpine:3 sh -c 'rm -rf /work/src && mkdir -p /work/src && tar -C /work/src -xf -'

docker run --rm --privileged \
  --sysctl net.ipv6.conf.lo.disable_ipv6=0 \
  -v "${VOLUME}":/work -w /work/src \
  "${IMAGE}" \
  sudo ./build-vyos-image --architecture arm64 --build-by "${BUILD_BY}" \
  --version "${VERSION}" ${DRY_RUN:+--dry-run} "${FLAVOR}"

[ -n "${DRY_RUN:-}" ] && { echo "I: dry-run ok (versão ${VERSION})"; exit 0; }

# Copia o(s) artefato(s) para out/
docker run --rm -v "${VOLUME}":/work -v "${OUT}":/out alpine:3 \
  sh -c 'cp -v /work/src/build/vyos-*-arm64*.iso /out/ 2>/dev/null || cp -v /work/src/build/*.iso /out/'
ls -lh "${OUT}"
