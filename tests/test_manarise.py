"""ManaRise: actual startup, localized profiles and guarded resource decisions."""
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path
from test_forevertools import ROOT
from lupa.luajit21 import LuaRuntime

def runtime(options='{}'):
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.globals().readFile=lambda file:Path(file).read_text(encoding='utf-8-sig')
    files=[]
    for entry in ET.parse(ROOT/'ForeverTools/Features/ManaRise/Manifest.xml').getroot():
        files.append(('lua' if entry.tag.endswith('Script') else 'xml',
            str(ROOT/'ForeverTools/Features/ManaRise'/entry.attrib['file'].replace('\\','/'))))
    lua.globals().entries=lua.table_from([lua.table_from(x) for x in files])
    lua.globals().repo=str(ROOT).replace('\\','/')
    lua.execute((ROOT/'tests/manarise_loader.lua').read_text(encoding='utf-8'))
    lua.globals().clientCode=(ROOT/'tests/skillup_client.lua').read_text(encoding='utf-8')
    lua.execute('Client=assert(loadstring(clientCode))();c=Client.load('+options+');S=c.ns;FT=c.ft;M=FT.modules.manarise')
    return lua

class ManaRiseTest(unittest.TestCase):
    def test_actual_startup_and_defaults(self):
        runtime().execute('''
            assert(M.ready and not M.initError,M.initError)
            assert(S.apiOK and S.db.enabled and S.db.sound=='off' and not S.db.range)
            assert(S.root==c.native.ForeverToolsManaRiseDB and S.root.minimap.hide)
            assert(#S.errors==0,S.errors[1] and S.errors[1].msg)
            assert(S.eventFrame:IsEventRegistered('UNIT_POWER_UPDATE'))
        ''')

    def test_master_and_original_slash_share_one_enabled_state(self):
        runtime().execute('''
            FT:SetEnabled('manarise',false)
            assert(not S.db.enabled and not S.eventFrame:IsEventRegistered('UNIT_POWER_UPDATE'))
            M:Open('on')
            assert(FT:IsEnabled('manarise') and S.db.enabled)
            M:Open('off')
            assert(not FT:IsEnabled('manarise'))
        ''')

    def test_resource_costs_use_minimum_and_current_form(self):
        runtime().execute('''
            c.costs={[123]={
                {type=1,cost=20,requiredAuraID=99,hasRequiredAura=false},
                {type=0,cost=100,minCost=40},
            }}
            local amount,resource=S.Mana:GetRequiredCost(123)
            assert(amount==40 and resource=='mana')
            c.costs[123]={{type=3,cost=35}}
            S.Mana:InvalidateCosts()
            amount,resource=S.Mana:GetRequiredCost(123)
            assert(amount==35 and resource=='energy')
            S.db.resource='mana';S.Mana:InvalidateCosts()
            assert(not S.Mana:GetRequiredCost(123))
        ''')

    def test_hidden_values_are_not_used_for_arithmetic(self):
        runtime().execute('''
            secret=setmetatable({}, {__lt=function() error('hidden compare') end,
                __le=function() error('hidden compare') end,__sub=function() error('hidden arithmetic') end})
            c.secret=secret
            c.costs={[123]={{type=0,cost=secret}}}
            local amount,_,reason=S.Mana:GetRequiredCost(123)
            assert(amount==nil and reason=='secret-cost')
            S.api.UnitPowerMax=function() return secret end
            assert(S.Mana:HasPool('mana'))
            assert(S.Mana:TokenResource(secret)==true)
            local slot,why=S.ActionBars.GetSlot({button={action=secret}})
            assert(slot==nil and why=='secret-action')
            S.ActionBars:OnRangeEvent(secret,true,true)
            assert(S.ActionBars.rangeSecret)
        ''')

    def test_loaded_legacy_copy_waits_and_its_settings_are_copied(self):
        runtime("{legacy=true,legacySaved={enabled=false,fillAlpha=0.3,classes={MAGE={enabled=false}}}}").execute('''
            assert(M.legacyBlocked and not c.runtime.running)
            assert(M.settings.importedProfilePending)
            c.native.ForeverToolsManaRiseDB.classes.MAGE.enabled=true
            assert(c.native.ManaRiseDB.classes.MAGE.enabled==false)
        ''')

    def test_disabled_profile_import_survives_the_required_reload(self):
        runtime("{saved={enabled=false},importPending=true}").execute('''
            assert(M.ready and not S.db.enabled and not S.eventFrame:IsEventRegistered('UNIT_POWER_UPDATE'))
            assert(not FT:IsEnabled('manarise') and not M.settings.importedProfilePending)
        ''')

    def test_combat_defers_discovery_without_creating_frames(self):
        runtime().execute('''
            S.api.InCombatLockdown=function() return true end
            local before=#c.frames
            S.ActionBars:Discover()
            assert(S.ActionBars.discoverAfterCombat and #c.frames==before)
        ''')

    def test_real_button_overlay_ready_and_hidden_resource_paths(self):
        runtime().execute('''
            S.db.style='flat';S.db.smooth=false;S.db.glow=false
            c.power={[0]=10};c.costs={[123]={{type=0,cost=40}}};c.actions={[1]={id=123}}
            b=c.native.CreateFrame('Button','ActionButton1',c.native.UIParent)
            b.action=1;b.icon=b:CreateTexture();b:SetSize(40,40);b.icon:SetSize(40,40)
            b.GetObjectType=function() return 'CheckButton' end
            b.icon.GetObjectType=function() return 'Texture' end
            b.SetAttribute=function() error('protected button changed') end
            S.ActionBars:Discover();S.ActionBars:RefreshSlots()
            ind=S.ActionBars:GetIndicator(b)
            assert(ind and ind.shown and ind.bar.value==10)
            c.power[0]=50;S.ActionBars:UpdateAll()
            assert(not ind.shown)
            c.secret=setmetatable({}, {__lt=function() error('hidden compare') end,
                __le=function() error('hidden compare') end,__sub=function() error('hidden arithmetic') end})
            c.power[0]=c.secret;c.noResource=true
            S.ActionBars:UpdateAll()
            assert(ind.shown and rawequal(ind.bar.value,c.secret))
            S.api.IsUsableAction=function() return true,c.secret end
            S.ActionBars:UpdateAll()
            assert(not ind.shown)
            assert(#S.errors==0,S.errors[1] and S.errors[1].msg)
        ''')

if __name__=='__main__':unittest.main()
