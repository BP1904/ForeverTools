"""Import a reviewed Simple Scrolling Loot release, retaining a private namespace."""
from pathlib import Path
import re, sys

ROOT = Path(__file__).resolve().parents[1]

def import_addon(source):
    target = ROOT / 'ForeverTools/Features/ScrollingLoot'
    target.mkdir(parents=True, exist_ok=True)
    toc = (source / 'SimpleScrollingLoot_Camelot.toc').read_text()
    version = re.search(r'^## Version:\s*(.+)$', toc, re.M).group(1).strip()
    files = [line.strip().replace('\\', '/') for line in
             (source / 'SimpleScrollingLoot_Camelot.toc').read_text().splitlines()
             if line.strip().endswith('.lua')]
    for name in files:
        code = (source / name).read_text(encoding='utf-8-sig')
        code = code.replace('local addonName, ns = ...',
                            'local addonName, FT = ...\nlocal ns = FT.scrollingLoot', 1)
        code = code.replace('SimpleScrollingLoot', 'ForeverToolsScrollingLoot')
        code = code.replace('SSL_CONFIRM_RESET', 'FTSSL_CONFIRM_RESET')
        code = code.replace('SSLSlider', 'FTSSLSlider')
        if name == 'ItemResolver.lua':
            code += '\nfunction ItemResolver.ClearPending()\n    pendingQueue = {}\n    requestedItems = {}\nend\n'
        if name == 'Events.lua':
            code = code.replace('                ns.NotificationManager.AddNotification(resolvedRecord)',
                '                if ns.Core.IsOperational() then ns.NotificationManager.AddNotification(resolvedRecord) end')
        # The parent module owns startup and the master switch.
        if name == 'Core.lua':
            code = code.replace('ns.Events.Initialize()', '-- Started by the ForeverTools module.')
        if name == 'ApiCompat.lua':
            code = code.replace('function ApiCompat.GetAddonMetadata(field)',
                'function ApiCompat.GetAddonMetadata(field)\n'
                f'    if field == "Version" then return "{version}" end')
        # Build the large options window on first use; callback registration stays eager.
        if name == 'Options.lua':
            start = code.index('    local panel = CreateOptionsWindow()\n', code.index('function Options.Initialize()'))
            end = code.index('    ns.Database.RegisterCallback', start)
            code = code[:start] + code[end:]
            code = code.replace('    if window:IsShown() then',
                '    if not Options.opened then window:Hide(); Options.opened = true end\n'
                '    if window:IsShown() then')
        out = target / name
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(code, encoding='utf-8', newline='\n')
    (target / 'LICENSE.txt').write_bytes((source / 'LICENSE').read_bytes())
    manifest = '<Ui xmlns="http://www.blizzard.com/wow/ui/">\n'
    manifest += '    <Script file="Bootstrap.lua"/>\n'
    manifest += ''.join('    <Script file="' + name.replace('/', '\\') + '"/>\n' for name in files)
    (target / 'Manifest.xml').write_text(manifest + '</Ui>\n', encoding='utf-8')

if __name__ == '__main__':
    import_addon(Path(sys.argv[1]))
