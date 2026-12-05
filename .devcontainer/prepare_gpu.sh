#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
exec 9>"$(git rev-parse --git-path bootcamp-gpu-download.lock)"
flock 9

base=https://dist.gem5.org/dist/v24-0

download() {
  local url=$1
  local name=${url##*/}
  local temporary

  if [ -s "$name" ]; then
    return
  fi

  temporary=$(mktemp ".${name}.XXXXXXXX")
  if wget -O "$temporary" "$url"; then
    mv -- "$temporary" "$name"
  else
    rm -f -- "$temporary"
    return 1
  fi
}

if ! docker pull ghcr.io/gem5/gcn-gpu:v24-0; then
  printf '%s\n' 'Unable to pull the GPU syscall-emulation container.' >&2
fi
download "$base/test-progs/square/square"
download "$base/gpu-fs/kernel/vmlinux-gpu-ml-isca"
download "$base/gpu-fs/diskimage/x86-ubuntu-gpu-ml-isca.gz"

if [ "${1:-}" != "--download-only" ]; then
  exec ./.devcontainer/post_start.sh
fi
