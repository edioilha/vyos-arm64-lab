# Rascunho de contribuição upstream: documentação para hosts ARM64 / Apple silicon

Status: **rascunho — não enviado**. Somente local.

Destino sugerido: repositório `vyos/vyos-documentation` (branch `rolling`),
arquivo `docs/installation/virtual/docker.md` — nova seção após
"Import and run the container". Formato MyST Markdown, como o resto da
página (`:::{hint}`, `{ref}`, blocos `none`).

Commit sugerido (padrão do projeto): `docs: T####: add arm64 host and containerlab notes to container guide`

Dependências:
- A nota sobre binfmt só deve ser enviada **depois** de o patch do
  `iso-to-oci` (ver `binfmt.md`) ser aceito — ou reformulada como
  "known issue" com a tarefa referenciada.
- A seção de build arm64 assume que não há imagens arm64 oficiais; se o
  pedido `arm64-images.md` for aceito, simplificar para "download".

---

## Texto proposto (inglês, MyST)

````markdown
## Run on arm64 hosts

VyOS can be built for arm64 from the same sources, which allows running
the container natively on arm64 hosts such as Apple silicon Macs or
Ampere/Graviton servers. Running the amd64 image under emulation (Rosetta
or QEMU user-mode) is not supported and is known to hang during boot.

### Build the arm64 image

Build the vyos-build container natively on the arm64 host, then build the
ISO and convert it as described above:

```none
$ git clone -b rolling https://github.com/vyos/vyos-build.git
$ cd vyos-build
$ docker build -t vyos/vyos-build:rolling-arm64 --build-arg ARCH=arm64v8/ docker
$ docker run --rm -it --privileged -v "$(pwd)":/vyos -w /vyos \
> vyos/vyos-build:rolling-arm64 bash
vyos_bld@...:/vyos$ sudo ./build-vyos-image --architecture arm64 generic
vyos_bld@...:/vyos$ make oci
```

:::{note}
On macOS (Docker Desktop), do not build inside a directory shared from
the Mac. live-build creates device nodes and sets ownership that the
macOS file sharing does not support. Use a Docker volume as the working
directory and copy the resulting ISO out afterwards.
:::

### Containerlab on macOS

Containerlab is not available natively on macOS but can run in a
container against Docker Desktop. Two settings are required when using
the `vyosnetworks_vyos` kind:

* **Lab directory:** containerlab applies POSIX ACLs to the VyOS node
  directory, which fails on directories shared from macOS with
  `operation not supported`. Point `CLAB_LABDIR_BASE` to a path inside
  the Docker VM, e.g. `/var/lib/docker/clab-labs`, and bind-mount it into
  the containerlab container.
* **MTU:** containerlab creates links with an MTU of 9500 while VyOS
  ethernet interfaces default to 1500. OSPF adjacencies with other nodes
  then stay in `ExStart`. Set the MTU explicitly on lab interfaces:

```none
set interfaces ethernet eth1 mtu '9500'
```

:::{warning}
On hosts that use binfmt_misc for foreign-architecture containers (for
example Docker Desktop on Apple silicon), images generated before
T#### start `systemd-binfmt`, which flushes the host's binfmt_misc
handlers. All other non-native containers then fail with
`exec format error` until Docker is restarted.
:::
````
