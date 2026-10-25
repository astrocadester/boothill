# boothill original memory map

ROM ranges follow original device order.
RAM and display ranges are provisional pending board schematic confirmation.

| Address | Device / region | Provenance |
|---|---|---|
| $0000–$07FF | romh.cpu | e59a26c2f2fc67ab24301e22d2e3f33043acdf72 |
| $0800–$0FFF | romg.cpu | 9f36c44b5ae5b912cdbbeb9ff11a42221b8362d2 |
| $1000–$17FF | romf.cpu | b18e8ac9df40c4687ac1acd5174eb99f2ef60081 |
| $1800–$1FFF | rome.cpu | 18c57b79df0c66052eef40a694779a5ade15d0e0 |
| $2000–$23FF | Work RAM (candidate board space) | Hardware decode unverified |
| $2400–$3FFF | Display RAM (candidate board space) | Check board schematics |
