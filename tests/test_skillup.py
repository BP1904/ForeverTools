"""Real embedded SkillUp and ForeverCore in the upstream mock client, Lua 5.1."""
import unittest
import xml.etree.ElementTree as ET
from test_forevertools import ROOT
from lupa.luajit21 import LuaRuntime

def runtime(setup='',options='{}'):
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.globals().readFile=lambda file:__import__('pathlib').Path(file).read_text(encoding='utf-8-sig')
    files=[]
    for entry in ET.parse(ROOT/'ForeverTools/Features/SkillUp/Manifest.xml').getroot():
        files.append(('lua' if entry.tag.endswith('Script') else 'xml',
            str(ROOT/'ForeverTools/Features/SkillUp'/entry.attrib['file'].replace('\\','/'))))
    lua.globals().entries=lua.table_from([lua.table_from(x) for x in files])
    lua.globals().repo=str(ROOT).replace('\\','/')
    lua.execute((ROOT/'tests/skillup_loader.lua').read_text(encoding='utf-8'))
    lua.globals().clientCode=(ROOT/'tests/skillup_client.lua').read_text(encoding='utf-8')
    lua.execute('Client=assert(loadstring(clientCode))()\n'+setup+'\nc=Client.load('+options+'); S=c.ns; FT=c.ft')
    return lua

class SkillUpTest(unittest.TestCase):
    def test_legacy_points_use_measured_multiplier_and_refresh_on_respec(self):
        runtime().execute('''
            c.traitConfigs[1187]=42
            c.traitNodes[42]={[110290]={activeRank=5,maxRanks=5}}
            local thresholds={1,50,75,100}
            assert(not S.db.includeWorkingOvertime)
            S.SetIncludeWorkingOvertime(true)
            assert(S.workingOvertimeRank==5)
            assert(math.abs(S.Model.ChanceMultiplier()-1.2)<0.000001)
            assert(math.abs(S.Model.Chance(thresholds,75)-0.6)<0.000001)
            assert(S.Model.Chance(thresholds,25)==1)
            assert(S.Model.Chance(thresholds,100)==0)
            assert(math.abs(S.Model.CostPerSkillUp(60,S.Model.Chance(thresholds,75))-100)<0.000001)
            c.traitNodes[42][110290].activeRank=3
            c.Fire('TRAIT_NODE_CHANGED',110290)
            c.Advance(0)
            assert(S.workingOvertimeRank==3)
            assert(math.abs(S.Model.Chance(thresholds,75)-0.56)<0.000001)
            S.SetIncludeWorkingOvertime(false)
            assert(S.Model.Chance(thresholds,75)==0.5)
        ''')

    def test_legacy_estimate_without_readable_talent_does_not_invent_bonus(self):
        runtime().execute('''
            S.SetIncludeWorkingOvertime(true)
            assert(S.workingOvertimeRank==0 and S.Model.ChanceMultiplier()==1)
            assert(S.Model.Chance({1,50,75,100},75)==0.5)
        ''')

    def test_complete_startup_saved_state_and_external_core_are_independent(self):
        runtime().execute('''
            assert(FT.modules.skillup.ready and not FT.modules.skillup.initError)
            assert(c.runtime.packages.ForeverCore.loaded)
            assert(c.G.ForeverCore~=c.native.ForeverCore and c.native.ForeverCore.external)
            assert(S.db==c.native.ForeverToolsSkillUpDB and c.G.ForeverCore.Registered('SkillUpForever'))
            assert(S.db.priceSource=='forevertools' and not S.db.includeWorkingOvertime)
            assert(#c.errors==0)
        ''')

    def test_settings_and_shopping_open_with_prefixed_escape_frame(self):
        runtime().execute('''
            c.Fire('VARIABLES_LOADED'); c.Fire('PLAYER_ENTERING_WORLD');c.Advance(0)
            FT.modules.skillup:Open('')
            FT.modules.skillup:Open('shopping')
            local found=false
            for _,name in ipairs(c.native.UISpecialFrames) do
                if name=='ForeverToolsSkillUpForeverShoppingList' then found=true;assert(c.native[name]) end
            end
            assert(found)
            assert(#c.errors==0)
        ''')

    def test_updated_core_keeps_forever_surnames_and_server_ids_distinct(self):
        runtime().execute('''
            local core=c.G.ForeverCore
            c.G.UnitGUID=function() return 'Player-6941-00000001' end
            c.G.UnitName=function() return 'Hel','Io' end
            c.G.GetNormalizedRealmName=function() return '' end
            c.G.GetRealmName=function() return '' end
            c.G.GetRealmID=function() return 0 end
            assert(core.CharacterKey()=='Hel Io-6941')
            c.G.UnitName=function() return 'Hel','Other' end
            assert(core.CharacterKey()=='Hel Other-6941')
        ''')

    def test_disabled_module_loads_no_core_and_no_recipe_hooks(self):
        runtime(options='{enabled=false}').execute('''
            assert(not FT.modules.skillup.ready and not c.runtime.running)
            assert(not c.runtime.packages.ForeverCore.loaded)
            assert(not c.runtime.packages.SkillUpForever.loaded)
        ''')

    def test_migration_copies_legacy_data_without_overwriting_it(self):
        runtime(options='{legacy=true,saved={fontSize=19,routeTargets={[164]=150}}}').execute('''
            assert(FT.modules.skillup.legacyBlocked and not c.runtime.running)
            assert(c.native.ForeverToolsSkillUpDB.routeTargets[164]==150)
            c.native.ForeverToolsSkillUpDB.routeTargets[164]=200
            assert(c.native.SkillUpForeverDB.routeTargets[164]==150)
        ''')

    def test_scan_prices_and_age_ignore_random_suffixes_and_missing_prices(self):
        runtime().execute('''
            FT.modules.auctionator={settings={},Market=function() return {prices={
                ['2589:0']={unit=125,stamp=c.native.time()},['2592:77']={unit=50}
            }} end}
            FT.db.modules.auctionator={enabled=true}
            assert(S.ForeverToolsPrice(2589).copper==125)
            assert(S.ForeverToolsPrice(2589).days==0)
            assert(not S.ForeverToolsPrice(2592) and not S.ForeverToolsPrice(99999))
            assert(S.PriceSourceText(S.ForeverToolsPrice(2589)):find('ForeverTools'))
            FT.db.modules.auctionator.enabled=false
            assert(not S.ForeverToolsPrice(2589))
        ''')

    def test_world_professions_and_battle_safe_open(self):
        runtime().execute('''
            c.Fire('PLAYER_LOGIN'); c.Fire('VARIABLES_LOADED'); c.Fire('PLAYER_ENTERING_WORLD')
            c.EnterWorld();c.Advance(0)
            assert(FT.modules.skillup.ready)
            c.native.InCombatLockdown=function() return true end
            FT.modules.skillup:Open('shopping')
            assert(c.chat[#c.chat]:find('nach dem Kampf'))
        ''')

    def test_original_price_cache_refreshes_after_our_scan_finishes(self):
        runtime(options="{market={stamp=1,prices={['2589:0']={unit=125,stamp=0}}}}").execute('''
            assert(not FT.modules.skillup.initError,FT.modules.skillup.initError)
            assert(S.Price(2589).copper==125 and S.Price(2589).source=='forevertools')
            FT.modules.auctionator:Market().prices['2589:0'].unit=250
            FT.modules.auctionator:Tick()
            c.Advance(0)
            assert(S.Price(2589).copper==250)
        ''')

    def test_german_locale_initializes_and_preserves_translations(self):
        runtime(options="{locale='deDE'}").execute('''
            assert(FT.modules.skillup.ready)
            assert(S.L['Auction prices from']~='Auction prices from')
            FT.modules.skillup:Open('')
        ''')

if __name__=='__main__':unittest.main()
