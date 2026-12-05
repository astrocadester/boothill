#!/usr/bin/env bash
# Boot Hill original Intel 8080 ROM build — bundled zmac v1.3, no Python.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
fail() { echo "ERROR: $*" >&2; exit 1; }
for cmd in dd sha1sum zip stat; do command -v "$cmd" >/dev/null 2>&1 || fail "Missing command: $cmd"; done
if [[ -n "${ZMAC:-}" ]]; then zmac_bin="$ZMAC"
elif [[ -x tools/zmac ]]; then zmac_bin=tools/zmac
else zmac_bin=zmac
fi
command -v "$zmac_bin" >/dev/null 2>&1 || fail 'zmac v1.3 not found; set ZMAC or chmod +x tools/zmac'
[[ -f src/boothill.asm ]] || fail 'Missing src/boothill.asm'
[[ -f roms/original/boothill.zip ]] || fail 'Missing original ROM reference'
names=(romh.cpu romg.cpu romf.cpu rome.cpu)
sha1=(e59a26c2f2fc67ab24301e22d2e3f33043acdf72 9f36c44b5ae5b912cdbbeb9ff11a42221b8362d2 b18e8ac9df40c4687ac1acd5174eb99f2ef60081 18c57b79df0c66052eef40a694779a5ade15d0e0)
echo 'Boot Hill original Intel 8080 ROM build'
mkdir -p build roms
rm -f build/boothill.bin build/boothill.lst roms/boothill.zip
for name in "${names[@]}"; do rm -f "build/$name"; done
echo '[1/3] Assemble complete native source'
"$zmac_bin" -c -o build/boothill.bin -x build/boothill.lst src/boothill.asm || fail 'Assembly failed'
[[ -s build/boothill.bin ]] || fail 'Missing assembled image'
size=$(stat -c %s build/boothill.bin)
(( size == 8192 )) || fail "Expected 8192 bytes, got $size"
echo '[2/3] Split and SHA-1 verify original 2 KB devices'
for i in 0 1 2 3; do
  name=${names[i]}
  dd if=build/boothill.bin of="build/$name" bs=2048 skip="$i" count=1 status=none
  [[ $(stat -c %s "build/$name") -eq 2048 ]] || fail "$name wrong size"
  actual=$(sha1sum "build/$name"); actual=${actual%% *}
  [[ "$actual" == "${sha1[i]}" ]] || fail "$name SHA-1 mismatch: expected ${sha1[i]}, got $actual"
  echo "  $name OK $actual"
done
echo '[3/3] Package MAME ROM set'
(cd build && zip -q -X ../roms/boothill.zip "${names[@]}") || fail 'ROM packaging failed'
[[ -s roms/boothill.zip ]] || fail 'Missing ROM ZIP'
echo 'Build complete: roms/boothill.zip'
