"""Share the reviewed embedded node facts without starting the SkillUp UI."""
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

def build():
    source=(ROOT/'ForeverTools/Features/SkillUp/SkillUpForever/Data/Sources.lua').read_text(encoding='utf-8')
    output=['-- Gathering node facts from embedded SkillUp Forever (GPL-3.0-or-later).',
        '-- Sources and license: ../Features/SkillUp/NOTICE.txt and SkillUpForever/LICENSE.txt.',
        '-- Independent of whether SkillUp is enabled. Regenerate with tools/import_gathering_nodes.py.',
        'local _, FT = ...']
    for upstream, shared in [('ns.NodeEntrySkills','FT.gatheringNodeEntries'),('ns.NodeSkills','FT.gatheringNodeNames')]:
        start=source.index(upstream+' = {');end=source.index('\n}',start)+2
        output.append(source[start:end].replace(upstream,shared,1))
    (ROOT/'ForeverTools/Data/GatheringNodes.lua').write_text('\n'.join(output)+'\n',encoding='utf-8',newline='\n')

if __name__=='__main__':build()
