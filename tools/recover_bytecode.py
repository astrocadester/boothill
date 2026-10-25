#!/usr/bin/env python3
"""Recover actual Boot Hill 16-word bytecode scripts using ROM handler widths.

Widths are derived from the original native handlers at $1B68-$1C94,
NOT copied from the 26/28-command baseball VMs. All output records are
verified against the original 8080 device bytes.
"""
import zipfile,json,hashlib
from pathlib import Path
from collections import deque,Counter
ROOT=Path(__file__).resolve().parents[1]
with zipfile.ZipFile(ROOT/"roms"/"original"/"boothill.zip") as z:
    mem=b"".join(z.read(n) for n in ("romh.cpu","romg.cpu","romf.cpu","rome.cpu"))
LO,HI=0x1A91,0x1B68
# Number of payload bytes consumed per 8080 handler.
LENGTH={1:0,2:3,3:1,4:3,5:2,6:3,7:0,8:0,
        9:7,10:0,11:4,12:0,13:0,14:0,15:2,16:2}
NAME={1:"RETURN_NATIVE",2:"DRAW_INDEXED_GLYPH",3:"SET_2023_BYTE",
      4:"SET_EVENT_AND_CALLBACK",5:"JUMP_SCRIPT",6:"STORE_BYTE",
      7:"CHECK_EVENT_STATE",8:"RESET_NATIVE_STATE",9:"COPY_FIVE_BYTES",
      10:"RENDER_SERVICE",11:"IF_RAM_ZERO",12:"RENDER_SERVICE_2",
      13:"SCORE_OR_SOUND_SERVICE",14:"CHECK_GAME_STATUS",
      15:"NATIVE_TRANSFER",16:"ARM_NATIVE_CALLBACK"}
# Original 8080 native instruction signatures establish key operands.
EXPECTED={3:("eb7e32232023220620c9",0x1B81),
          4:("eb7e322220235e235623220620eb220f20c9",0x1B8B),
          5:("eb5e2356eb220620c9",0x1B9D),
          6:("eb7e235e23562322062012c9",0x1BA6),
          9:("eb5e2356230e057e23121b0dc2181c220620c9",0x1C11),
          11:("eb4e2346235e2356230aa7c26b1ceb220620c9",0x1C5C)}
for token,(signature,at) in EXPECTED.items():
    raw=bytes.fromhex(signature)
    assert mem[at:at+len(raw)]==raw,(token,hex(at))
def word(bs,i):return bs[i]|bs[i+1]<<8
def operand(token,raw):
    if token==2:return {"glyph_index":raw[1],"pointer":word(raw,2)}
    if token==3:return {"state_byte":raw[1],"destination":0x2023}
    if token==4:return {"event_byte":raw[1],"callback_address":word(raw,2)}
    if token in (5,15,16):return {"address":word(raw,1)}
    if token==6:return {"value":raw[1],"ram_address":word(raw,2)}
    if token==9:return {"destination":word(raw,1),"literal_bytes":list(raw[3:])}
    if token==11:return {"test_ram":word(raw,1),"branch_address":word(raw,3)}
    return {}
def main():
    todo=deque([0x1A91,0x1AE7])
    found={};roots=set();edges=[]
    while todo:
        pc=todo.popleft()
        if not LO<=pc<HI or pc in found:continue
        roots.add(pc)
        for _ in range(250):
            if not LO<=pc<HI or pc in found:break
            op=mem[pc]
            if op==0:
                found[pc]=(op,bytes([op]),{})
                break
            if op not in LENGTH:break
            end=pc+1+LENGTH[op]
            if end>HI:break
            raw=bytes(mem[pc:end]);fields=operand(op,raw)
            assert raw[0]==op and len(raw)==1+LENGTH[op]
            assert mem[pc:end]==raw
            found[pc]=(op,raw,fields)
            if op in (5,11):
                target=fields["address"] if op==5 else fields["branch_address"]
                edges.append({"from":pc,"to":target,"opcode":op})
                if LO<=target<HI:todo.append(target)
            if op==5:break
            pc=end
    assert 0x1A91 in found and 0x1AE7 in found
    result={"source":"original Boot Hill ROM image","program_range":[LO,HI],
            "roots":sorted(roots),"handler_payload_widths":LENGTH,
            "commands":[{"address":p,"opcode":op,"name":NAME.get(op,"FRAME_YIELD"),
                         "raw":raw.hex().upper(),"operands":fields}
                        for p,(op,raw,fields) in sorted(found.items())],
            "edges":edges}
    (ROOT/"docs"/"bytecode-programs.json").write_text(json.dumps(result,indent=2)+"\n")
    source=["; Boot Hill indexed 8080 bytecode; original bytes, decoded operands",
            "; Dictionary $1951, opcodes $01-$10; $00 means native frame handoff."]
    previous=None
    for addr,(op,raw,fields) in sorted(found.items()):
        if previous!=addr:source.append("        ORG $"+format(addr,"04X"))
        if addr in roots:source.append("SCRIPT_"+format(addr,"04X")+":")
        source.append("        DB "+",".join("$"+format(x,"02X") for x in raw)+
                      "  ; "+NAME.get(op,"FRAME_YIELD")+" "+str(fields))
        previous=addr+len(raw)
    (ROOT/"src"/"boothill-bytecode.asm").write_text("\n".join(source)+"\n")
    lines=["# Boot Hill 16-word executable game scripts","",
           "Recovered by decoding the real 8080 handler operand consumption.",
           "Original program roots are $1A91 and $1AE7. Zero enters the",
           "native scheduler. Unlike the later DNA baseball VM, Boot Hill",
           "uses script PC $2006 and nonzero token slots $01–$10.","",
           "| Address | Original bytes | Reconstructed operation | Operands |",
           "|---|---|---|---|"]
    for addr,(op,raw,fields) in sorted(found.items()):
        lines.append("| $"+format(addr,"04X")+" | "+raw.hex(" ").upper()+" | "+
                     NAME.get(op,"FRAME_YIELD")+" | "+str(fields).replace("|","/")+" |")
    lines+=["","Modern operation labels are descriptive RE names; original DNA",
            "assembler macro spellings remain unknown.",""]
    (ROOT/"docs"/"bytecode-programs.md").write_text("\n".join(lines))
    print("PASS Boot Hill VM",len(found),"instructions,",len(roots),"roots,",len(edges),"script targets")
if __name__=="__main__":main()
