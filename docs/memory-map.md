# Boot Hill Intel 8080 memory map

![Boot Hill memory map](../images/boothill-memory-map.svg)

Four 2 KB resident program devices occupy CPU $0000–$1FFF, with Intel 8080 reset and interrupts at the start. The working RAM and bitmap display ranges are traced from native software accesses. Board-level mirrors and decoder behavior are not yet verified against the cabinet schematic.

| CPU address | Device or region | Source evidence |
| --- | --- | --- |
| $0000–$07FF | romh.cpu | Startup, test, native drawing and graphics |
| $0800–$0FFF | romg.cpu | Additional graphics and native interpreter entry $0F85 |
| $1000–$17FF | romf.cpu | Frame services, native state and input handlers |
| $1800–$1FFF | rome.cpu | Handler vectors, scripts, callback tables and messages |
| $2000–$23FF | Working RAM | Native reads/writes of state and script pointer |
| $2400–$3FFF | Bitmap display RAM | Native game rendering destinations |
| $4000–$7FFF | Outside documented ROM/RAM | Do not infer missing hardware decodes |

## Interpreter-related addresses

- $017B–$0300: 39 ten-row (8×10) ROM font glyphs.
- $0301–$03C0: 96 two-stage graphic pointers, first 15 then 81 words.
- $03C1–$0E99: 69 consecutive width/height-tagged bitmap records.
- $0F85: indexed bytecode command fetch and dispatch.
- $0F9F: frame scheduler continuation on bytecode $00.
- $1953–$1972: sixteen native command pointers ($01–$10).
- $19B0–$19BF and $19C0–$19CF: two eight-entry controller callback tables.
- $1A24–$1A2B: four-entry state-selected native jump table.
- $1A91–$1AE6: first decoded command stream (86 bytes).
- $1AE7–$1B67: second decoded command stream (129 bytes).
- $1D50–$1D9B: 38 sound-output register pairs; $1D9C–$1E27: five sound sequences.
- $1E28–$1E4D: comic impact captions.
- $1E4E–$1FA1: 19 indexed display message records.

See [native graphics and sound structures](graphics-sound-re.md).

## Original ROM checksums

| Device | SHA-1 |
| --- | --- |
| romh.cpu | e59a26c2f2fc67ab24301e22d2e3f33043acdf72 |
| romg.cpu | 9f36c44b5ae5b912cdbbeb9ff11a42221b8362d2 |
| romf.cpu | b18e8ac9df40c4687ac1acd5174eb99f2ef60081 |
| rome.cpu | 18c57b79df0c66052eef40a694779a5ade15d0e0 |

The Linux and Windows scripts check each of these SHA-1 values after assembling directly with zmac v1.3.
