#!/usr/bin/env bash
# Roda o containerlab (que não existe nativo no macOS) dentro de um container,
# com acesso ao Docker do host. Repasse os argumentos normalmente:
#   scripts/clab.sh deploy  -t labs/ospf-triangulo/ospf-triangulo.clab.yml
#   scripts/clab.sh inspect -t labs/ospf-triangulo/ospf-triangulo.clab.yml
#   scripts/clab.sh destroy -t labs/ospf-triangulo/ospf-triangulo.clab.yml --cleanup
set -euo pipefail
# O diretório de trabalho do lab (clab-<nome>/) fica dentro da VM do Docker:
# o containerlab aplica ACLs nele (ex.: nó VyOS) e o compartilhamento de
# arquivos do macOS não suporta ACL ("operation not supported").
LABDIR_BASE="${CLAB_LABDIR_BASE:-/var/lib/docker/clab-labs}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TTY=(); [ -t 0 ] && TTY=(-it)
exec docker run --rm ${TTY[@]+"${TTY[@]}"} --privileged --network host --pid host \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v /var/run/netns:/var/run/netns \
  -v /var/lib/docker/containers:/var/lib/docker/containers \
  -v "${ROOT}":"${ROOT}" -w "${ROOT}" \
  -v "${LABDIR_BASE}":"${LABDIR_BASE}" -e CLAB_LABDIR_BASE="${LABDIR_BASE}" \
  "${CLAB_IMAGE:-ghcr.io/srl-labs/clab:0.83.0}" containerlab "$@"
