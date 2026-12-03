#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec qemu-system-x86_64 -M pc -bios "${1:-${COREBOOT_DIR:-$ROOT/coreboot}/build/coreboot.rom}" -serial stdio -vga std -display gtk
