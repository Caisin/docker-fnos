#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ISO_PATH=${1:-${FNOS_ISO_PATH:-}}
BASE_IMAGE=fnos:trim-rootfs

if [[ -z "$ISO_PATH" ]]; then
    echo "Set FNOS_ISO_PATH or pass the official fnOS ISO path as the first argument." >&2
    exit 1
fi

if [[ ! -r "$ISO_PATH" ]]; then
    echo "Cannot read fnOS ISO at $ISO_PATH" >&2
    exit 1
fi

if ! command -v bsdtar >/dev/null 2>&1; then
    echo "bsdtar is required to read trimfs.tgz from the ISO." >&2
    exit 1
fi

bsdtar -xOf "$ISO_PATH" trimfs.tgz \
    | python3 "$SCRIPT_DIR/prune_rootfs.py" \
    | docker import --change 'CMD ["/bin/bash"]' - "$BASE_IMAGE"

docker compose -f "$SCRIPT_DIR/compose.yaml" build --build-arg BASE_IMAGE="$BASE_IMAGE"
docker compose -f "$SCRIPT_DIR/compose.yaml" up -d
