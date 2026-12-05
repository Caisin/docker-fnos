# fnOS services in Docker

Builds a runnable ARM64 fnOS userspace container from the official ISO. The ISO stays on your machine and is ignored by Git. The build filters files that are only useful for booting a physical appliance or running VMs before importing the root filesystem into Docker.

## Requirements

- Docker Desktop or Docker Engine with Compose v2
- Python 3
- `bsdtar` from libarchive
- The official ARM64 fnOS ISO

## Build and start

Pass the local ISO path as the first argument:

```sh
./build.sh /path/to/fnos_Mainland-PE_arm64.iso
```

Or set `FNOS_ISO_PATH`:

```sh
FNOS_ISO_PATH=/path/to/fnos_Mainland-PE_arm64.iso ./build.sh
```

The script extracts `trimfs.tgz` from the ISO, removes container-inapplicable kernel and VM files, imports the filtered filesystem, builds the service image, and starts the Compose project. The resulting images are `fnos:trim-rootfs` and `fnos:trim-services`.

Open [http://localhost:8088](http://localhost:8088). HTTPS is forwarded to port `8443`.

## What the build removes

The host kernel runs the container, so the image does not need a guest kernel, kernel modules, or hardware firmware. VM firmware is also omitted because the container has no VM host. The build keeps English and Simplified Chinese system locales, along with fnOS web assets and service binaries.

The image does not receive host block devices. Storage setup, ZFS, and other functions that need disks or host kernel modules remain limited. The Compose service grants `SYS_ADMIN` for fnOS initialization mount operations.

## Runtime data

- PostgreSQL is stored in the named Docker volume `postgresql-data`.
- `/fs` is stored in the local `data/fs` directory.
- `/vol00` is a tmpfs mount and is cleared when the container is recreated.

The `data/` directory is ignored by Git. Back up the PostgreSQL volume and `data/fs` before removing or rebuilding the Compose project.

## Login services

The `start-fnos` entrypoint starts dependencies in socket-ready order. It also starts the IP blocker and TFA service before exposing the web interface. The login handler calls the TFA socket at `/var/run/tfa_uds.socket`; without `trim_tfa`, login returns a generic internal error. The entrypoint adds the PAM account rules required by fnOS's `common-auth` login flow and sets the static hostname to `fnos`.

## Operations

```sh
docker compose logs -f
docker compose restart
docker compose down
```

`docker compose down` keeps the named PostgreSQL volume. Add `-v` only when you intend to delete that database state.
