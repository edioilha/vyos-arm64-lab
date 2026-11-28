# Capacidade do laboratório — MacBook Air M4 (16 GB RAM)

Medições feitas em 28/11/2026 com o lab `ospf-triangulo` em execução
(OSPF convergido, sem tráfego).

## Consumo medido por equipamento

| Equipamento       | RAM        | CPU (ocioso) |
|-------------------|------------|--------------|
| r1 — VyOS arm64   | **394 MB** | 0,17%        |
| r2 — FRR          | **42 MB**  | 0,08%        |
| r3 — FRR          | **36 MB**  | 0,06%        |

O VyOS consome cerca de 10× mais memória que o FRR porque roda o sistema
completo: systemd, os serviços de configuração em Python (vyos-configd,
vyos-commitd, vyos-hostsd) e todos os daemons do FRR.

## Recursos disponíveis

- Docker Desktop: **8 GB de RAM e 10 CPUs** alocados à VM Linux.
- Com o lab rodando, restavam **~6,8 GB livres** dentro da VM.
- O macOS já usava **~2 GB de swap**, em parte por haver **outro usuário
  logado** no Mac; os 16 GB físicos já estão bem disputados.

## Estimativa de capacidade (VM do Docker com 8 GB)

Considerando ~6,5 GB úteis e folga para picos (tabelas de rota maiores,
`commit`):

| Cenário    | Quantidade aproximada |
|------------|-----------------------|
| Só VyOS    | **12 a 15**           |
| Só FRR     | **80 a 120** — antes da memória, o limite passa a ser CPU e convergência dos protocolos |
| Misto      | ex.: **6 VyOS + 40 FRR**, ou **10 VyOS + 20 FRR** |

**Configuração confortável para estudo:** 4 a 6 VyOS + 10 a 20 FRR —
suficiente para BGP entre vários AS, OSPF multiárea e redundância, com folga.

## Cuidados

- **Não suba muitos VyOS de uma vez:** o boot e o primeiro `commit` consomem
  bastante CPU. Para labs com mais de 5 VyOS, use
  `scripts/clab.sh deploy --max-workers 3 -t <lab>` (sobe 3 por vez).
- **Tabelas grandes mudam a conta:** com BGP recebendo dezenas de milhares de
  rotas, cada roteador passa a usar centenas de MB a mais.
- **Memória do Docker pode ser aumentada** (Docker Desktop > Settings >
  Resources) para ~10 GB, ganhando ~5 VyOS. Acima disso, com outro usuário
  logado no Mac, o macOS tende a usar mais swap e tudo fica lento.
- **Arista cEOS** (CLI semelhante ao Cisco) consome 1 a 1,5 GB por
  equipamento — com ele o limite cai para ~4 a 5 nós.

## Como medir de novo

```bash
docker stats --no-stream --format '{{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | grep clab
docker run --rm alpine:3 free -m      # memória livre dentro da VM do Docker
sysctl -n vm.swapusage                # uso de swap do macOS
```
