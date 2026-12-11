#!/usr/bin/env bash
# Treasure Cove original Z80 cartridge build — zmac 1.3, no Python.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
fail() { echo "ERROR: $*" >&2; exit 1; }
for cmd in sha1sum zip unzip stat cmp; do command -v "$cmd" >/dev/null 2>&1 || fail "Missing command: $cmd"; done
if [[ -n "${ZMAC:-}" ]]; then zmac_bin="$ZMAC"
elif [[ -x tools/zmac ]]; then zmac_bin="$PWD/tools/zmac"
else zmac_bin=zmac
fi
command -v "$zmac_bin" >/dev/null 2>&1 || fail 'zmac 1.3 not found'
zmac_bin=$(command -v "$zmac_bin")
zmac_bin=$(realpath "$zmac_bin")
[[ -f src/treasure.asm && -f src/HVGLIB.H ]] || fail 'Missing source or HVGLIB.H'
[[ -f roms/original/treasure.zip ]] || fail 'Missing original ROM reference'
mkdir -p build roms
rm -f build/treasure.bin build/treasure.lst build/treasure-reference.bin roms/treasure.zip
echo '[1/3] Assemble complete Z80 source'
(cd src && "$zmac_bin" -o ../build/treasure.bin -x ../build/treasure.lst treasure.asm) || fail 'Assembly failed'
[[ -s build/treasure.bin ]] || fail 'Missing assembled image'
size=$(stat -c %s build/treasure.bin)
(( size == 8192 )) || fail "Expected 8192 bytes, got $size"
echo '[2/3] Verify original cartridge'
unzip -p roms/original/treasure.zip treasure.bin > build/treasure-reference.bin
actual=$(sha1sum build/treasure.bin); actual=${actual%% *}
[[ "$actual" == "3c2a01b0b73664be5b332db2a0d7a91bdee2fdab" ]] || fail "SHA-1 mismatch: $actual"
cmp -s build/treasure.bin build/treasure-reference.bin || fail 'Original ROM byte comparison failed'
echo "  treasure.bin OK $actual"
echo '[3/3] Package MAME cartridge'
(cd build && zip -q -X ../roms/treasure.zip treasure.bin)
echo 'Build complete: roms/treasure.zip'
