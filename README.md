# Boot Hill

Boot Hill was developed by Dave Nutting Associates (DNA) and released by Midway in 1977. Its Intel 8080 arcade program combines native game routines, a 16-command indexed interpreter, controller callback tables and encoded display messages.

![Boot Hill cabinet marquee](images/boot-hill-24473-marquee.jpg)

The ROM-backed interpreter reads the current script pointer from RAM `$2006`, fetches a command, and dispatches commands `$01–$10` through a table of native 8080 handler addresses. Command `$00` hands execution to the frame scheduler. Two stored script programs are installed at `$1A91` and `$1AE7`; each is annotated as executable commands in the assembly source.

## Project layout

`src/boothill.asm` — Intel 8080 native assembly, bytecode, display-message data and graphics.

`tools/zmac`, `tools/zmac.exe` — original zmac v1.3 assemblers for Linux and Windows.

`build/` — untracked combined ROM image, assembly listing and individual ROM devices.

`roms/original/boothill.zip` — preserved original reference set.

`roms/boothill.zip` — untracked MAME set produced by the build.

`build.sh`, `build.bat` — native build and byte-identity verification; no Python.

`docs/` — interpreter ABI, original source research, program decode and memory-map details.

`images/` — game illustrations and the memory map.

## Build

Linux:

```sh
./build.sh
```

Windows:

```bat
build.bat
```

Each script directly assembles `src/boothill.asm` with zmac v1.3, checks the 8 KB image size, splits four 2 KB program devices, compares their SHA-1 values against the original ROM inventory, and packages `roms/boothill.zip`. The scripts stop if any original ROM checksum differs. They never regenerate the assembly source or write to `src/zout`.

MAME:

```sh
mame boothill -rompath roms -window -skip_gameinfo
```

## ROM organization

| Device | CPU range | Size |
| --- | --- | --- |
| `romh.cpu` | `$0000–$07FF` | 2 KB |
| `romg.cpu` | `$0800–$0FFF` | 2 KB |
| `romf.cpu` | `$1000–$17FF` | 2 KB |
| `rome.cpu` | `$1800–$1FFF` | 2 KB |

![Boot Hill Intel 8080 memory map](images/boothill-memory-map.svg)

The RAM locations in the diagram come from software references. Precise hardware decoder/mirror behavior remains a separate board-verification topic. See [memory map](docs/memory-map.md).

## Native program architecture

Reset begins at `$0000` and the two interrupt entries are at `$0008` and `$0010`. The game uses native input sampling, frame processing, graphics services and player/game-state tables. Display data is held in the ROM and written to a bitmap framebuffer.

| Function | Address | Native evidence |
| --- | --- | --- |
| Interpreter command fetch | `$0F85` | Loads script PC from RAM `$2006` |
| Interpreter frame yield | `$0F9F` | Special path for opcode `$00` |
| Interpreter vector table | `$1953–$1972` | Sixteen little-endian native addresses |
| First script | `$1A91–$1AE6` | 86 bytes, 31 decoded commands |
| Second script | `$1AE7–$1B67` | 129 bytes, 39 decoded commands |
| Player 1 callbacks | `$19B0` | Eight native pointers selected by input |
| Player 2 callbacks | `$19C0` | Eight native pointers selected by input |
| Game-state jump table | `$1A24` | Four native destinations |
| Display-message stream | `$1E4E` | Encoded text/control records |

Boot Hill (1977), programmed by **Alan McNeil at Dave Nutting Associates**, uses a **16-command Intel 8080 game interpreter** to coordinate gameplay through compact bytecode programs rather than expressing every game operation directly in assembly. The interpreter at **`$0F85`** reads one-byte commands from a script whose address is maintained in RAM **`$2006`**, then uses a table of sixteen 16-bit native handler addresses at **`$1953–$1972`** to execute the requested operation. Its vocabulary includes drawing, game-state updates, memory operations, event callbacks, conditional branches, script jumps and direct transfers into native machine code. The two recovered ROM scripts at **`$1A91`** and **`$1AE7`** contain **70 decoded commands** controlling initialization, player selection, display presentation and gameplay transitions. Command **`$00`** is special: rather than dispatching through the table, it hands execution to the native frame scheduler at **`$0F9F`** for game-state, event, player-input and display processing. Boot Hill's dispatcher contains an **identical ten-byte machine-code sequence** also found in *Sea Wolf*, *Tornado Baseball*, *Double Play* and *Extra Inning*, providing concrete evidence of a shared DNA interpreter implementation technique. Boot Hill retains its own command vocabulary and runtime organization, making it an important example of DNA's progression from game-specific bytecode engines toward the more general threaded TERSE systems.

See [the sixteen commands and handler behavior](docs/boot-hill-interpreter-words-abi.md) and [full decoded scripts](docs/bytecode-programs.md).

![Boot Hill Intel 8080 command interpreter: original game stream, native dispatch loop, and complete command table](images/interpreter-boothill.svg)

## Graphics and text

The complete text font has **39 individually named 8×10 glyphs** at `$017B–$0300`. The two-level graphics index at `$0301` contains **96 genuine word pointers**, leading to **69 individually declared bitmap records** at `$03C1–$0E99`. Each bitmap has a two-byte width/height header and precisely width × height original raster bytes. The previously assumed `$0200` graphics boundary was inside a letter glyph and has been corrected.

The encoded display stream at `$1E4E` is organized into **19 named, high-bit-indexed message records**, with inline character strings, control bytes and a separate erased-ROM padding area. See [graphics and sound hard RE](docs/graphics-sound-re.md) for consumer traces and the exact layouts.

## Sound and controls

Controller inputs select callbacks through two eight-pointer player tables. Two further seven-entry tables hold four-byte hit-reaction parameters. The interrupt-driven sound engine uses **38 two-byte hardware sound settings** and **five zero-terminated timed sound sequences**, totaling 65 timing/index events. Interpreter command `$10` installs a sound-sequence pointer in RAM `$2000`, distinct from the event callback at `$200F`. The native consumer is traced in [graphics and sound hard RE](docs/graphics-sound-re.md).

## Research and verification

The reconstruction identifies all 16 interpreter handlers, the frame-yield command, both complete scripts, the two-level graphics index and bitmap record layout, sound programs, player reaction records, coordinate threshold tables and 13-case entity adjustment tables. Source labels now describe operation-level native behavior. A second native-consumer pass also recovered video-RAM screen-clear pointers, event bitmap-to-screen maps, a controller input normalization lookup, and **shared ROM bytes used both as screen addresses and entity-position corrections**. See [entity action-classifier RE](docs/action-classifier-re.md). All 69 bitmap records have descriptive family names. The 18-byte entity rendering record and secondary sprite offset tables are decoded. Remaining silhouette identities and gameplay-specific flags require runtime confirmation.

Verification stages are separate: source review, native assembly and SHA-1 matching, MAME launch and hardware validation. The Linux native baseline passed all four original ROM checksums on December 5, 2026; final source edits require a repeat build. MAME 0.289 launch and gameplay sample passed; Windows batch script passed static review, with Windows execution unavailable. Run `./build.sh` or `build.bat` to establish the byte-verification gate, and then launch MAME.

The [complete original-data audit](docs/rom-data-audit.md) compares all **4,554 original DB-source bytes** against their reconstructed positions and finds no mismatches. This is source-data verification, not a completed native assembly or MAME test.

See [current sprint plan](docs/SPRINT-PLAN.md), [technical debt and verification record](docs/TECHNICAL-DEBT.md), and [original interpreter lineage research](docs/framework-lineage.md).


### Linux native qualification — 2026-12-05

User-reported `./build.sh` on baseline `21e4e4d16188dc6aa9e852346ae4c2c5000cd6b6`: PASS, 8,192 bytes, all four original device SHA-1 values matched; `roms/boothill.zip` packaged successfully. The subsequent source-label/comment changes require a repeat native build. Windows and MAME qualification remain pending.

### Qualification update — 2026-12-05

User's latest Linux build passed all four original ROM SHA-1 checks and packaged the MAME set. MAME 0.289 displayed both cowboys, covered wagon, score/countdown and DRAW! message. Windows batch script was reviewed against the Linux script: matching assembler arguments, bank order, sizes, hashes, error checks and ZIP packaging. Windows execution is unavailable; static review is accepted for this closeout, not recorded as an execution pass. Final symbol-only source edits require a repeat Linux build.
