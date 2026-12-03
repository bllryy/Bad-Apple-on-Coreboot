#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CB="${COREBOOT_DIR:-$ROOT/coreboot}"
BLOB="$(realpath "${1:-$ROOT/badapple.bin}")"
[[ -f "$BLOB" ]] || { echo "Missing blob: $BLOB (run encode.py first)" >&2; exit 1; }
[[ -d "$CB/payloads/libpayload" ]] || { echo "Clone coreboot first (see README)" >&2; exit 1; }
CB="$(cd "$CB" && pwd)"
if (( $(wc -c < "$BLOB") > 900000 )); then
    echo 'Warning: large blob may exceed the default libpayload heap; try 128x96 at 10 fps.' >&2
fi
cd "$CB/payloads/libpayload"
make defconfig
make -j"$(nproc)"
make install
mkdir -p "$CB/payloads/badapple"
cp "$ROOT/badapple.c" "$CB/payloads/badapple/"
cp "$ROOT/badapple.Makefile" "$CB/payloads/badapple/Makefile"
cd "$CB/payloads/badapple"
make clean
make
cd "$CB"
cp "$ROOT/coreboot.config" .config
make olddefconfig
grep -qx 'CONFIG_BOARD_EMULATION_QEMU_X86_I440FX=y' .config || { echo 'QEMU i440fx board not selected; check coreboot version/config' >&2; exit 1; }
make -j"$(nproc)"
./build/cbfstool build/coreboot.rom remove -n badapple >/dev/null 2>&1 || true
./build/cbfstool build/coreboot.rom add -f "$BLOB" -n badapple -t raw
./build/cbfstool build/coreboot.rom print
printf 'Built: %s/build/coreboot.rom\n' "$CB"
