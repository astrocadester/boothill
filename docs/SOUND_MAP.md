# Boot Hill Sound Architecture

Boot Hill uses timed ROM sound programs serviced by the native interrupt routine. The sound outputs drive the cabinet sound circuitry.

The interrupt sequencer at `$0F18–$0F61` reads its *data-stream pointer* from RAM `$2000`. A stream byte with bit 7 set installs a hold/repeat count in `$2005`; subsequent two-byte entries provide a timing value and a sound index. A standalone `$00` terminates the sequence. The index is doubled to select two original output values from `$1D50`, which the native code writes to ports `$05` and `$06`.

| ROM region | Contents |
| --- | --- |
| `$1D50–$1D9B` | 38 pairs of port-$05/port-$06 sound settings |
| `$1D9C–$1DB9` | Sound sequence 1, 14 timing/index events |
| `$1DBA–$1DC7` | Sound sequence 2, 6 events |
| `$1DC8–$1DDF` | Sound sequence 3, 11 events |
| `$1DE0–$1DF5` | Sound sequence 4, 10 events |
| `$1DF6–$1E27` | Sound sequence 5, 24 events |

## Interpreter Integration

Command `$10` at native handler `$1C7F` installs a *sound data pointer* into `$2000` when its state condition holds. The script operand `$1D9C` is the address of the first sound sequence, a ROM data address. The separate event callback word `$04` stores a callback address in `$200F`.

The five streams contain 65 timing/index events in total. See [the interpreter](INTERPRETER.md) for the command ABI and [the assembly source](../src/boothill.asm) for the original settings and stream bytes.
