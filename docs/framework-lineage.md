# DNA interpreter ancestry: boothill

**Revision:** v20261031-0001

**Exact shared dispatcher:** Boot Hill ROM `$0F95` contains `07 4F 06 00 09 7E 23 66 6F E9`, the same 10-byte handler-table lookup tail seen in Sea Wolf (`$0482`), Tornado Baseball (`$05D0`), Double Play (`$068C`) and Extra Inning (`$074F`). This is a concrete common 8080 implementation pattern; their bytecode vocabularies and handler tables differ. [Full comparative audit](interpreter-lineage-audit.md).


Recovered from the original Intel 8080 ROM image.

Boot Hill uses RAM $2006 for its interpreted program counter.
Its $00 opcode immediately enters scheduler $0F9F and does not
dispatch through the vector table. Nonzero opcodes are doubled
and indexed from $1951, giving sixteen executable slots $01–$10.
Slot zero is the invalid target $C920; it is never executed via
the vector table because zero takes the scheduler branch.

| Opcode | Native handler | First eight original bytes |
|---|---|---|
| $01 | $1B8A | C9 EB 7E 32 22 20 23 5E |
| $02 | $1B68 | 1A 13 CD 8B 1C EB 4F 21 |
| $03 | $1B81 | EB 7E 32 23 20 23 22 06 |
| $04 | $1B8B | EB 7E 32 22 20 23 5E 23 |
| $05 | $1B9D | EB 5E 23 56 EB 22 06 20 |
| $06 | $1BA6 | EB 7E 23 5E 23 56 23 22 |
| $07 | $1BB2 | 21 0D 20 7E 23 B6 FE 04 |
| $08 | $1249 | F3 E1 01 00 00 11 00 00 |
| $09 | $1C11 | EB 5E 23 56 23 0E 05 7E |
| $0A | $1C24 | 11 0D 20 01 29 20 CD 44 |
| $0B | $1C5C | EB 4E 23 46 23 5E 23 56 |
| $0C | $1C6F | 21 0D 3A 11 BD 20 01 06 |
| $0D | $1D2B | 3A 49 20 A7 C0 3E 01 CD |
| $0E | $1D48 | 3A 12 20 A7 C2 D1 16 C9 |
| $0F | $1C7B | CD 8B 1C E9 CD 8B 1C 3A |
| $10 | $1C7F | CD 8B 1C 3A 0A 20 A7 C8 |

Native code installs candidate program roots $1A91 and $1AE7
using LD HL and LD ($2006),HL. Each word's argument shape
requires separate handler analysis; it is NOT the 26/28-opcode
later baseball dictionary.

## Comparison

| Runtime | Commands | Program representation |
|---|---|---|
| Checkmate | Not established | Native 8080 ROM |
| Boot Hill | 16 callable nonzero slots | $2006 script PC; zero yields |
| Tornado Baseball (1976) | 26 | $2000 script PC; $1A boundary |
| Double Play / Extra Inning | 28 | $2000 script PC; $1C boundary |
| Sea Wolf II TERSE | Direct threaded | Z80 BC fetches 16-bit word address |

The smaller Boot Hill VM may represent a distinct framework
design. Similar mechanism alone does not prove inherited source.
