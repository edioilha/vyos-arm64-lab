# vyos-arm64-lab

Experimento local: compilar imagens ARM64 a partir do
[vyos-build](https://github.com/vyos/vyos-build) para rodar nativamente em
Macs Apple Silicon (Docker / Containerlab).

> Projeto pessoal, sem afiliação com VyOS Networks / Sentrium S.L.
> "VyOS" é marca registrada. Antes de publicar qualquer imagem, a marca deve
> ser substituída conforme `upstream/LICENSE.artwork`.

## Estrutura

- `upstream/` — submódulo do vyos-build (branch `rolling`), sem alterações
- `scripts/build-iso.sh` — compila a ISO ARM64 dentro de um volume Docker
- `out/` — artefatos gerados (ignorado pelo git)
- `logs/` — logs de compilação (ignorado pelo git)

## Passo a passo

```bash
# 1. imagem de compilação nativa arm64 (uma vez)
docker build -t vyos-build:rolling-arm64 --build-arg ARCH=arm64v8/ upstream/docker

# 2. checar a configuração sem compilar
DRY_RUN=1 scripts/build-iso.sh generic

# 3. compilar a ISO
scripts/build-iso.sh generic
```

## Limitações conhecidas

### Subir um VyOS derruba os containers x86 do Docker Desktop

**Quem é afetado:** quem roda VyOS em container (Docker Desktop / Containerlab)
num Mac Apple Silicon e também usa, no mesmo Docker, imagens `linux/amd64`
emuladas via Rosetta (muito comum: várias imagens não têm build arm64).

**O que acontece:** assim que um container VyOS inicia, todo container
`amd64` que você tentar subir depois falha com `exec format error`, até
reiniciar o Docker Desktop. O VyOS em si continua funcionando; quem quebra
são os *outros* containers.

**Por quê:** o `systemd-binfmt.service` da imagem OCI limpa as entradas de
`binfmt_misc` ao iniciar. Em container privilegiado elas são as do kernel
compartilhado da VM do Docker, onde ficam os handlers do Rosetta/QEMU.

**Quem não é afetado:** as imagens geradas por `scripts/build-oci.sh` deste
projeto, que mascaram o `systemd-binfmt.service`. Já a imagem OCI oficial
do VyOS (amd64, rodando sob Rosetta) e imagens arm64 compiladas sem essa
máscara reproduzem o problema (testado, ver link abaixo).

**Se já aconteceu:** reinicie o Docker Desktop para restaurar os handlers.

> **Status: observação ainda não confirmada de forma ampla.** Reproduzi o
> problema num único ambiente (Docker Desktop, Mac M4, Rosetta) e em poucas
> execuções. Falta estressar mais: outras versões do Docker Desktop, QEMU em
> vez de Rosetta, hosts Linux, repetição dos testes e outras imagens VyOS.
> Trate o diagnóstico como hipótese bem fundamentada, não como fato
> estabelecido.

Análise, testes e patch proposto ao upstream:
[`docs/upstream/binfmt.md`](docs/upstream/binfmt.md). Não encontrei relato
prévio desse problema nos trackers do VyOS.

## Licença

GPL-2.0, a mesma do vyos-build (ver `upstream/LICENSE`).
