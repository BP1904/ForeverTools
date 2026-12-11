"""Embed the reviewed SkillUp release and its pinned ForeverCore dependency."""
from pathlib import Path
import re, shutil, sys, json
ROOT=Path(__file__).resolve().parents[1]

def build(source):
    target=ROOT/'ForeverTools/Features/SkillUp'
    target.mkdir(parents=True,exist_ok=True)
    templates={}
    for package in ('ForeverCore','SkillUpForever'):
        for xml in (source/package).rglob('*.xml'):
            for name in re.findall(r'\bname="([^"]+)"',xml.read_text(encoding='utf-8')):
                templates[name]='ForeverTools'+name
    definitions=[]; manifest=['<Ui xmlns="http://www.blizzard.com/wow/ui/">','  <Script file="Bootstrap.lua"/>']
    for package in ('ForeverCore','SkillUpForever'):
        origin=source/package
        lines=(origin/(package+'.toc')).read_text(encoding='utf-8-sig').splitlines()
        metadata=dict(re.findall(r'^## ([^:]+):\s*(.*)$','\n'.join(lines),re.M))
        definitions.append({'name':package,'deps':[] if package=='ForeverCore' else ['ForeverCore'],'meta':metadata})
        for name in ['LICENSE','THIRD_PARTY.md','README.md']:
            out=target/package/(name+'.txt' if name=='LICENSE' else name)
            out.parent.mkdir(parents=True,exist_ok=True); shutil.copyfile(origin/name,out)
        shutil.copytree(origin/'media',target/package/'media',dirs_exist_ok=True)
        for line in lines:
            if not line or line.startswith('#'):continue
            relative=line.strip().replace('\\','/')
            # ForeverTools owns startup and the private core. New upstream releases
            # wrap both packages for their shared loader; run their original bodies
            # through our existing loader instead of registering a second core.
            if package=='ForeverCore' and relative in ('Begin.lua','End.lua','ForeverCoreReady.lua'):
                continue
            if package=='SkillUpForever' and (relative.startswith('Libs/ForeverCore/') or relative in ('ForeverCoreHost.lua','ForeverCoreRun.lua','ForeverCoreReady.lua')):
                continue
            path=origin/relative
            assert path.suffix in ('.lua','.xml'),relative
            code=path.read_text(encoding='utf-8-sig')
            if code.startswith('local _, host = ...\nhost.ForeverCoreCopy:Define(function(...)\n'):
                code=code.split('\n',2)[2]
                assert code.rstrip().endswith('end)'),relative
                code=code.rstrip()[:-4]+'\n'
            if code.startswith('local ForeverCoreHostChunk = function(...)'):
                code=code.replace('local ForeverCoreHostChunk = function(...)','',1)
                ending='\nend local _, ForeverCoreHostNs = ...'
                assert ending in code,relative
                code=code[:code.rindex(ending)]+'\n'
            if package=='ForeverCore' and relative=='UI/TrackerSection.lua':
                template=next((name for name in templates if name.endswith('ForeverTrackerInteractiveLineTemplate')),None)
                if template:
                    code=code.replace('TrackerLine.template = "ForeverTrackerInteractiveLineTemplate"','TrackerLine.template = "'+template+'"')
            for name,prefix in templates.items():code=code.replace(name,prefix)
            code=code.replace('Interface\\\\AddOns\\\\'+package+'\\\\','Interface\\\\AddOns\\\\ForeverTools\\\\Features\\\\SkillUp\\\\'+package+'\\\\')
            code=code.replace('Interface\\AddOns\\'+package,'Interface\\AddOns\\ForeverTools\\Features\\SkillUp\\'+package)
            code=code.replace('SkillUpForeverDB','ForeverToolsSkillUpDB').replace('ForeverCoreDB','ForeverToolsSkillUpCoreDB')
            if package=='SkillUpForever' and relative=='Integrations/Prices.lua':
                code=code.replace('local PROVIDERS = {','local PROVIDERS = { forevertools = ns.ForeverToolsPrice,')
                code=code.replace('local PROVIDER_ORDER = {','local PROVIDER_ORDER = { "forevertools",')
                code=code.replace('local INSTALLED = {','local INSTALLED = { forevertools = ns.HasForeverToolsPrices,')
            if package=='SkillUpForever' and relative=='Core/Core.lua':
                code=code.replace('priceSource = "auctionator",','priceSource = "forevertools",',1)
                code=code.replace('ns.PRICE_SOURCE_OPTIONS = {','ns.PRICE_SOURCE_OPTIONS = {\n    { "forevertools", "ForeverTools" },')
            if package=='SkillUpForever' and relative=='UI/Tooltip.lua':
                code=code.replace('elseif price.source == "auctionator" then',
                    'elseif price.source == "forevertools" then\n        return "ForeverTools, " .. ns.PriceAgeText(price)\n    elseif price.source == "auctionator" then')
                code=code.replace('if provider == "auctionator" then',
                    'if provider == "forevertools" then\n        return GetLocale() == "deDE" and "Im ForeverTools-Auktionshaus einen Preisscan ausführen." or "Run a price scan in the ForeverTools auction window."\n    elseif provider == "auctionator" then')
            if package=='SkillUpForever' and relative=='UI/Route.lua':
                code=code.replace('local found, stale, tsm','local found, stale, tsm, forevertools')
                code=code.replace('if price and price.source == "auctionator" then',
                    'if price and (price.source == "auctionator" or price.source == "forevertools") then\n            forevertools = forevertools or price.source == "forevertools"',1)
                code=code.replace('local text = stale and L["Latest Auctionator prices: rescan to update old prices."]',
                    'local text = forevertools and (GetLocale() == "deDE" and (stale and "ForeverTools: Preise alt oder undatiert; bitte neu scannen." or "ForeverTools-Scanpreise.") or (stale and "ForeverTools: prices old or undated; rescan." or "ForeverTools scan prices."))\n        or stale and L["Latest Auctionator prices: rescan to update old prices."]')
                code=code.replace('if price and price.source == "auctionator" then',
                    'if price and (price.source == "auctionator" or price.source == "forevertools") then')
                code=code.replace('local function AutoscanNote(reagents)',
                    'local function AutoscanNote(reagents)\n    if ns.AuctionProvider() == "forevertools" then return nil end')
            if path.suffix=='.lua':
                code=('-- Embedded original; license and changes: ../NOTICE.txt\nlocal _, FT = ...\n'
                      'local function Component(...)\n'+code+'\nend\n'
                      'FT.embedded.SkillUpForever:Add('+json.dumps(package)+', Component, '+json.dumps(relative)+')\n')
            out=target/package/relative
            out.parent.mkdir(parents=True,exist_ok=True);out.write_text(code,encoding='utf-8',newline='\n')
            manifest.append('  <'+('Script' if path.suffix=='.lua' else 'Include')+' file="'+package+'\\'+relative.replace('/','\\')+'"/>')
    manifest.append('</Ui>')
    (target/'Manifest.xml').write_text('\n'.join(manifest)+'\n',encoding='utf-8')
    # Lua literals keep metadata exact; the runtime presents virtual addon identities only internally.
    def encode(v):
        if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
        if isinstance(v,list):return '{'+','.join(encode(x) for x in v)+'}'
        if isinstance(v,dict):return '{'+','.join('['+encode(k)+']='+encode(x) for k,x in v.items())+'}'
        raise ValueError(v)
    (target/'Packages.lua').write_text('local _, FT = ...\nFT.skillUpPackages = '+encode(definitions)+'\n',encoding='utf-8')
    text=(target/'Manifest.xml').read_text(encoding='utf-8').replace('  <Script file="Bootstrap.lua"/>','  <Script file="Packages.lua"/>\n  <Script file="Bootstrap.lua"/>')
    (target/'Manifest.xml').write_text(text,encoding='utf-8')
    print('Embedded packages:',[(d['name'],d['meta']['Version']) for d in definitions])

if __name__=='__main__':build(Path(sys.argv[1]))
