"""Import the reviewed ManaRise release as one virtual ForeverTools package."""
from pathlib import Path
import json,re,shutil,sys
ROOT=Path(__file__).resolve().parents[1]
def build(source):
    target=ROOT/'ForeverTools/Features/ManaRise'
    target.mkdir(parents=True,exist_ok=True)
    toc=(source/'ManaRise.toc').read_text(encoding='utf-8-sig')
    meta=dict(re.findall(r'^## ([^:]+):\s*(.*)$',toc,re.M))
    manifest=['<Ui xmlns="http://www.blizzard.com/wow/ui/">','  <Script file="Packages.lua"/>','  <Script file="Bootstrap.lua"/>']
    for folder in ('Media','Sounds'):shutil.copytree(source/folder,target/folder,dirs_exist_ok=True)
    for doc in ('README.md','CHANGELOG.md'):shutil.copyfile(source/doc,target/doc)
    for line in toc.splitlines():
        if not line or line.startswith('#'):continue
        relative=line.strip().replace('\\','/')
        code=(source/relative).read_text(encoding='utf-8-sig')
        code=code.replace('ManaRiseDB','ForeverToolsManaRiseDB')
        code=code.replace('ManaRiseScrollLeftTemplate','ForeverToolsManaRiseScrollLeftTemplate').replace('ManaRiseScrollRightTemplate','ForeverToolsManaRiseScrollRightTemplate')
        code=code.replace('Interface\\\\AddOns\\\\ManaRise\\\\','Interface\\\\AddOns\\\\ForeverTools\\\\Features\\\\ManaRise\\\\')
        if relative=='ActionBars.lua':
            code=code.replace('if v == nil then','if not secret and v == nil then')
            code=code.replace('    local action = button.action',
                '    local action = button.action\n    if IsSecret(action) then return nil, "secret-action" end')
            code=code.replace('        action = button:GetAttribute("action")',
                '        action = button:GetAttribute("action")\n        if IsSecret(action) then return nil, "secret-action" end')
            code=code.replace('    local index = button.GetID and button:GetID()',
                '    local index = button.GetID and button:GetID()\n    if IsSecret(index) then return nil, "secret-action" end')
            code=code.replace('    if type(index) ~= "number" or index < 1 then return nil, "no-slot" end',
                '    if IsSecret(index) then return nil, "secret-action" end\n    if type(index) ~= "number" or index < 1 then return nil, "no-slot" end')
            code=code.replace('function AB:OnRangeEvent(slot, isInRange, checksRange)',
                'function AB:OnRangeEvent(slot, isInRange, checksRange)\n'
                '    if IsSecret(slot) then\n        self.rangeSecret = true\n'
                '        for _, ind in ipairs(list) do ind.rangeOut = false; SetRangeTint(ind, false) end\n'
                '        return\n    end')
        if relative.endswith('.lua'):
            code=('-- Original ManaRise adaptation; see NOTICE.txt.\nlocal _, FT = ...\nlocal function Component(...)\n'+code+
                '\nend\nFT.embedded.ManaRise:Add("ManaRise", Component, '+json.dumps(relative)+')\n')
        out=target/relative;out.parent.mkdir(parents=True,exist_ok=True);out.write_text(code,encoding='utf-8',newline='\n')
        manifest.append('  <'+('Script' if relative.endswith('.lua') else 'Include')+' file="'+relative.replace('/','\\')+'"/>')
    (target/'Manifest.xml').write_text('\n'.join(manifest)+'\n</Ui>\n',encoding='utf-8')
    encoded='{'+','.join('['+json.dumps(k)+']='+json.dumps(v,ensure_ascii=False) for k,v in meta.items())+'}'
    (target/'Packages.lua').write_text('local _, FT = ...\nFT.manaRisePackages={{name="ManaRise",deps={},meta='+encoded+'}}\n',encoding='utf-8')
    print('Imported ManaRise',meta['Version'])
if __name__=='__main__':build(Path(sys.argv[1]))
