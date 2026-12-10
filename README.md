# Boot Hill

This project reconstructs the native Intel 8080 source for Boot Hill, developed by Dave Nutting Associates (DNA) and released by Midway in 1977. The build reproduces the four 2 KB program ROMs byte for byte.

- Alan McNeil (Programming)

![Boot Hill marquee](images/boot-hill-24473-marquee.jpg)

Boot Hill is a Western gunfight game in which two gunfighters maneuver and shoot around obstacles, including a moving covered wagon.

The game runs on the Midway 8080 arcade platform, using a bitmap framebuffer, hardware shift register and discrete sound circuitry. DNA's software combines native 8080 routines with a 16-command interpreter that coordinates game sequences through compact bytecode programs.

## Project layout

| Path | Contents |
| --- | --- |
| `src/` | Native Intel 8080 program, interpreter scripts, graphics and sound data |
| `docs/` | Interpreter, memory map and software architecture |
| `roms/original/` | Original MAME ROM set |
| `images/` | Marquee, cabinet photographs and architecture diagrams |
| `tools/` | zmac v1.3 assemblers for Linux and Windows |
| `build.sh`, `build.bat` | Linux and Windows ROM builds |

## Build

Linux:

```sh
./build.sh
```

Windows 10/11:

```bat
build.bat
```

Both scripts use zmac v1.3 to assemble `src/boothill.asm` into an 8 KB program image, split it into four 2 KB ROMs, verify each against its original SHA-1 checksum and package `roms/boothill.zip`.

## Run in MAME

```sh
mame boothill -window -rompath roms
```

## Memory map

![Boot Hill Intel 8080 memory map](images/boothill-memory-map.svg)

| Device | CPU address range | Size |
| --- | --- | --- |
| `romh.cpu` | `$0000–$07FF` | 2 KB |
| `romg.cpu` | `$0800–$0FFF` | 2 KB |
| `romf.cpu` | `$1000–$17FF` | 2 KB |
| `rome.cpu` | `$1800–$1FFF` | 2 KB |

Reset begins at `$0000`, with interrupt entry points at `$0008` and `$0010`. See the [memory map](docs/MEMORY_MAP.md) for RAM and program address details.

## I/O ports and video hardware

The program uses input ports `$00–$03` and output ports `$01–$06`. Port `$03` is direction-sensitive; the native rendering routines access the hardware shift register and the sound sequencer writes ports `$05` and `$06`. The bitmap framebuffer occupies `$2400–$3FFF`, with a 32-byte scanline stride. See [MEMORY_MAP.md](docs/MEMORY_MAP.md) for the software-visible address map.

## Game interpreter

Boot Hill uses an indexed command interpreter to execute game sequences. The interpreter at `$0F85` fetches commands through a script pointer held in RAM at `$2006`. Commands `$01–$10` select native 8080 routines through a sixteen-entry address table at `$1953–$1972`. Command `$00` yields to the native frame scheduler.

![Boot Hill Intel 8080 command interpreter](images/interpreter-boothill.svg)

The vocabulary includes drawing, memory operations, game-state updates, event callbacks, conditional branches and transfers to native code.

| Script address range | Size | Commands |
| --- | ---: | ---: |
| `$1A91–$1AE6` | 86 bytes | 31 |
| `$1AE7–$1B67` | 129 bytes | 39 |

The two scripts coordinate initialization, player selection, display presentation and gameplay transitions. An identical ten-byte dispatcher sequence appears in Sea Wolf, Tornado Baseball, Double Play and Extra Inning, illustrating a shared DNA implementation technique. These game-specific interpreters form part of the software architecture that preceded TERSE.

See [INTERPRETER.md](docs/INTERPRETER.md) for the complete vocabulary, scripts and DNA interpreter lineage.

## Graphics and text

The native graphics routines draw ROM-resident bitmap patterns into the video framebuffer. A two-level graphics index contains 96 pointers referencing 69 bitmap records. Each record begins with width and height bytes followed by its raster data.

| ROM address range | Contents |
| --- | --- |
| `$017B–$0300` | 39 individually named 8 × 10 font glyphs |
| `$0301` | Two-level graphics index |
| `$03C1–$0E99` | 69 bitmap records |
| `$1E4E` | Encoded display-message stream |

The display-message stream contains 19 indexed records combining text and display control commands.

## Sound architecture

The interrupt-driven sound engine plays timed sequences of hardware sound settings. The ROM contains 38 two-byte settings and five zero-terminated sound sequences comprising 65 timing and index events.

Interpreter command `$10` installs a sound-sequence pointer in RAM at `$2000`. The periodic native service processes the sequence and updates the sound hardware.

See [SOUND_MAP.md](docs/SOUND_MAP.md) for the original sound sequence format and playback routines.

## Cabinet controls and game state

Player inputs select native callbacks through two eight-entry address tables at `$19B0` and `$19C0`. Two additional seven-entry tables supply hit-reaction parameters. The native frame scheduler handles player input, game state, events and display processing.

See [ARCHITECTURE.md](docs/ARCHITECTURE.md) for the renderer, entity records, message controls and shared ROM tables.

Cabinet DIP switches 1–2 select coin/player pricing, 3–4 select a game duration of 60–90 seconds, and 5 selects test or play. See the [cabinet switch reference](docs/BootHill.txt).


## References

- [Original program reconstruction](src/boothill.asm)
- [Cabinet configuration](docs/BootHill.txt)
- [MAME Midway 8080 hardware driver](https://github.com/mamedev/mame/blob/master/src/mame/midw8080/mw8080bw.cpp)
