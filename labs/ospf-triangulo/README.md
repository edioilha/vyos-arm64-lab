# Lab: triângulo OSPF (VyOS arm64 + FRR)

```
           r1 (VyOS) 10.255.255.1
          /eth1        eth2\
  10.0.12.0/30           10.0.13.0/30
        /eth1            eth1\
  r2 (FRR) ---eth2----eth2--- r3 (FRR)
  10.255.255.2  10.0.23.0/30  10.255.255.3
```

Todos na área 0, enlaces point-to-point.

## Subir / inspecionar / derrubar

```bash
scripts/clab.sh deploy  -t labs/ospf-triangulo/ospf-triangulo.clab.yml
scripts/clab.sh inspect -t labs/ospf-triangulo/ospf-triangulo.clab.yml
scripts/clab.sh destroy -t labs/ospf-triangulo/ospf-triangulo.clab.yml --cleanup
```

## Acessar os roteadores

```bash
docker exec -it clab-ospf-triangulo-r1 su - admin  # CLI do VyOS (configure / commit / save)
docker exec -it clab-ospf-triangulo-r2 vtysh       # CLI estilo Cisco do FRR
docker exec -it clab-ospf-triangulo-r3 vtysh
```

Verificações úteis: `show ip ospf neighbor`, `show ip route ospf`,
`ping 10.255.255.3 source-address 10.255.255.1` (no VyOS).

## Observações

- O VyOS usa MTU 1500 por padrão e o containerlab cria enlaces com 9500;
  com MTU diferente o OSPF fica preso em `ExStart`. Por isso `r1` define
  `mtu 9500` em eth1/eth2.
- Credenciais do VyOS definidas no `r1/config.boot`: `admin` / `admin`
  (somente para laboratório).
