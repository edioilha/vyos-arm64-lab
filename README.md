# vyos-arm64-lab (nome provisório)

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

## Licença

GPL-2.0, a mesma do vyos-build (ver `upstream/LICENSE`).
