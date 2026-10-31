# Boot Hill — 8080 disassembly and DNA interpreter research

**Research revision:** v20261031-0004

Reverse engineering of the original Midway **Boot Hill** arcade ROMs, focused on their native Intel 8080 code and the evolution of Dave Nutting Associates' pre-TERSE interpreted game framework.

## Verified reconstruction

The original `boothill.zip` contains four **2 KB** program devices mapped contiguously at CPU `$0000–$1FFF`. The project recovers **2,150 native 8080 instructions** across **3,566 program bytes**; every remaining byte is retained as original data, not silently classified as code.

The existing project contains [src/boothill.asm](src/boothill.asm), a zmac listing in `src/zout/`, and previously rebuilt ROMs under `roms/build/`. The **merged baseline** was originally checked against its ROM devices. The current v20261031-0004 semantic-source updates have passed independent byte-preservation checks, but still require a fresh local zmac assembly roundtrip.

## Interpreter hard-RE update — v20261031-0004

[Word-by-word interpreter ABI](docs/boot-hill-interpreter-words-abi.md) · [Full source audit](docs/interpreter-lineage-audit.md)

The native reconstruction uses named **functions**, **subroutine entry points**, **loops**, and **control-flow paths** instead of undifferentiated `NATIVE_XXXX` labels. This cycle named **42 additional callable functions** from their native instruction effects and corrected **39 previously misclassified call targets**. Each of the 16 bytecode words includes an inline opcode, operand width and native-state commentary. The ROM-check reference bytes at `$011F–$012F` and interrupt-vector padding at `$000F` are identified; genuine graphics/data/script `DB` declarations are retained.

An independent byte-preservation audit recovered the full 8,192 original bytes without mismatches and checked 130 symbolic address operands against their encoded machine bytes. The updated source was **not** reassembled with zmac in this pass.

## DNA interpreter finding

The [new lineage and source-quality audit](docs/interpreter-lineage-audit.md) identifies Boot Hill's exact 10-byte dispatcher tail `07 4F 06 00 09 7E 23 66 6F E9` at `$0F95`, also present in Sea Wolf, Tornado Baseball, Double Play and Extra Inning. The comparison separates the shared 8080 dispatcher from the different Astrocade BIOS macro interpreter and the later TERSE stack/thread model.

**Source quality:** This is a byte-preserving reconstruction, **not yet a fully semantic disassembly**. The main assembly contains 528 typed and annotated `DB` records (graphics displayed in shorter visual rows) representing original artwork, interpreted scripts, lookup tables, encoded messages, ROM reference data and padding. All sixteen bytecode handlers, game-state destinations and dual joystick callback paths now have recovered native bodies. The source includes functional entry labels, handler-vector `DW` tables, and inline bit-art for 3,359 bytes of packed graphics. The generator carries those annotations forward. The earlier 18-byte unclassified group has now been identified as IRQ padding and ROM-check reference data. See the audit for remaining structure-level labels and the pending local zmac verification.



Boot Hill has a distinct early 8080 indexed-bytecode runtime.

| Component | Original ROM / RAM |
|---|---|
| Opcode fetch and dispatch | `$0F85–$0F9E` |
| Native frame scheduler | `$0F9F` |
| Interpreted program pointer | RAM `$2006` |
| Handler vector base | ROM `$1951` |
| Callable native dictionary | **16 entries**, opcode `$01–$10` |
| Opcode `$00` | Frame scheduler handoff, not dictionary word |
| Native-installed script roots | `$1A91`, `$1AE7` |

The 16 original vectors are checked directly against the ROM, and a separate bytecode decoder reconstructs instruction packets using operand widths recovered from the actual handler instructions. It does **not** reuse the later baseball interpreter's opcode numbers.

The main architectural comparison is against Tornado Baseball's 26-entry VM, Double Play and Extra Inning's 28-entry VMs, and Sea Wolf II's later Z80 direct-threaded TERSE system. Similar design alone is not proof of identical historical source code.

## Hard-RE update (v20261031-0003)

The [current code audit](docs/interpreter-lineage-audit.md#7-hard-rom-backed-recovery-cycle--v20261031-0003) covers all 8,192 bytes: **3,566 recovered native code bytes**, **72 bytes of typed pointer tables**, and **4,554 preserved graphics/script/text/data bytes**. At that revision, **18 bytes** retained an unclassified designation; v20261031-0004 classifies those as IRQ padding and ROM-check data. Byte-preservation was checked independently across the full original image; a new local zmac build was **not run** for this revision. Source and generator were both updated.

## Memory map

| CPU range | Original device / region |
|---|---|
| `$0000–$07FF` | `romh.cpu` |
| `$0800–$0FFF` | `romg.cpu` |
| `$1000–$17FF` | `romf.cpu` |
| `$1800–$1FFF` | `rome.cpu` |
| `$2000–$23FF` | Candidate work RAM; board decoding not yet verified |
| `$2400–$3FFF` | Candidate display RAM; board decoding not yet verified |

See [memory map SVG](docs/memory-map.svg), [map details](docs/memory-map.md), [native machine-code trace](docs/recovery.json), [dictionary and chronology](docs/framework-lineage.md), and [decoded bytecode programs](docs/bytecode-programs.md).

## Rebuild and verify

```bash
chmod +x tools/zmac
bash build.sh
```

The build regenerates original-byte native assembler source, memory maps and interpreter evidence, assembles with `tools/zmac -c -o -x` (v1.3), and refuses success unless the combined image and every bank match the original ROM devices exactly.

Outputs include `roms/build/boothill.bin`, `roms/build/boothill.zip`, four reconstructed `.cpu` files, and `src/zout/boothill.lst`.

The automatic checks are in [.github/workflows/native-re.yml](.github/workflows/native-re.yml). The original ROM ZIP is preserved unchanged in [roms/original/boothill.zip](roms/original/boothill.zip).

## Continued research

The 16 native word bodies are not yet all understood at the gameplay level. Next: recover additional script entry paths and annotate each native handler's machine-state effects; compare mechanisms rather than matching word names speculatively.
