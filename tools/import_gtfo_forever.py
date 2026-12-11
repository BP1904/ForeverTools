"""Import Forever warning facts; the existing warning engine stays independent."""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'.tools'))
from lupa.lua51 import LuaRuntime

def build(source):
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.execute('GTFO={ForeverMode=true,SpellID={}}')
    for name in ('GTFO_Spells_Forever.lua','GTFO_Fail_Forever.lua'):
        lua.execute((source/'Spells'/name).read_text(encoding='utf-8-sig'))
    def encode(value):
        if isinstance(value,str):return '"'+value.replace('\\','\\\\').replace('"','\\"')+'"'
        if isinstance(value,bool):return 'true' if value else 'false'
        if isinstance(value,(int,float)):return str(value)
        if hasattr(value,'items'):return '{'+','.join('['+encode(k)+']='+encode(v) for k,v in value.items())+'}'
        raise ValueError(value)
    entries=sorted((int(k),v) for k,v in lua.globals().GTFO.SpellID.items())
    text='-- GTFO 6.12.5 Forever facts, Zensunim; https://www.curseforge.com/wow/addons/gtfo/files/9960842\n'
    text+='local _, FT = ...\nFT.gtfoForeverRules = {\n'
    text+=''.join(f'    [{k}]={encode(v)},\n' for k,v in entries)+'}\n'
    (ROOT/'ForeverTools/Data/GTFOForever.lua').write_text(text,encoding='utf-8')
    print('Forever rules:',len(entries))

if __name__=='__main__':build(Path(sys.argv[1]))
