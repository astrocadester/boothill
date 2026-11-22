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

The interpreter uses the command byte as an index into native handler pointers, rather than using the selector-style native routing found in Checkmate. Its dispatcher shares an exact 10-byte 8080 instruction sequence with other DNA arcade games, but the script vocabulary, handler behavior and data layout are specific to Boot Hill.

See [the sixteen commands and handler behavior](docs/boot-hill-interpreter-words-abi.md) and [full decoded scripts](docs/bytecode-programs.md).

## Graphics and text

Packed graphics and animation data include source-address and pixel comments; these are binary artwork, not native instructions. The display-message stream at `$1E4E` contains high-bit record boundaries, control bytes and original uppercase encoded characters. Readable character runs are now represented as literal assembler strings while preserving the encoded `@` character for the game's space glyph. The source separates interpreted programs into individual command records and typed operands, without attempting to execute their data as CPU code.

## Sound and controls

Controller inputs select callbacks through distinct eight-pointer player tables. The native routines also update coin, score and sound-related state. The underlying hardware and timing behavior is documented in the [interpreter and native source audit](docs/interpreter-lineage-audit.md).

## Research and verification

The native ROM reconstruction identifies 16 interpreter handlers, a frame-yield command, two complete scripts and native callback tables. The current source also contains named interior control-flow blocks where a full gameplay-semantic name still requires additional tracing. All remaining packed graphics, lookup parameters and encoded command data are retained as original ROM data.

Verification stages are separate: source review, native assembly and SHA-1 matching, MAME launch and hardware validation. The current changes have **not yet been executed through the bundled zmac or MAME in this session**. Run `./build.sh` or `build.bat` to establish the byte-verification gate, and then launch MAME.

See [current sprint plan](docs/SPRINT-PLAN.md), [technical debt and verification record](docs/TECHNICAL-DEBT.md), and [original interpreter lineage research](docs/framework-lineage.md).
