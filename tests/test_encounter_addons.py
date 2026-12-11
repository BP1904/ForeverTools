"""Internal LoD packages, migration and source integrity for BigWigs/Nova."""
import re
import unittest
import xml.etree.ElementTree as ET
from test_forevertools import ROOT, MOCK, LuaRuntime

FEATURES = ROOT / 'ForeverTools/Features'


def execute(lua, path):
    lua.execute('assert(loadstring(...))("ForeverTools", namespace)', path.read_text(encoding='utf-8-sig'))


class EncounterAddonsTest(unittest.TestCase):
    def test_forever_import_uses_mainline_family_and_excludes_other_games(self):
        from import_encounter_addons import game_entry
        self.assertEqual(game_entry('Auras.lua [AllowLoadGameType mainline]'), ['Auras.lua'])
        self.assertEqual(game_entry('Forever.lua [AllowLoadGameType camelot][ExcludeLoadGameType standard, classic]'), ['Forever.lua'])
        self.assertEqual(game_entry('Classic.lua [AllowLoadGameType classic]'), [])
        self.assertEqual(game_entry('Retail.lua [AllowLoadGameType standard]'), [])
        self.assertEqual(game_entry('Modern.lua [ExcludeLoadGameType classic]'), ['Modern.lua'])

    def test_typed_native_map_calls_keep_the_client_environment_and_nil_results(self):
        lua=self.runtime(registry=False)
        lua.execute('''
            local host=_G
            local vector={x=0.2,y=0.3}
            C_Map={
                GetWorldPosFromMapPos=function(id,point)
                    assert(getfenv(2)==host,'unable to find mixin or metatable (Vector2DMixin)')
                    assert(id==1429 and point==vector);return 1,vector
                end,
                GetPlayerMapPosition=function(id)
                    assert(getfenv(2)==host,'unable to find mixin or metatable (Vector2DMixin)')
                    return nil
                end,
            }
            local original=C_Map.GetWorldPosFromMapPos
            C_Texture={GetAtlasInfo=function(name)
                assert(getfenv(2)==host,'unable to find mixin or metatable (Vector2DMixin)')
                assert(name=='scrollbar');return {width=8,height=16,uv=vector}
            end}
            ColorMixin={native=true};Vector2DMixin={native=true}
            C_TooltipInfo={GetTrainerService=function(index)
                assert(getfenv(2)==host,'unable to find mixin or metatable (ColorMixin)')
                assert(index==1);return {id=123,lines={{leftColor=ColorMixin}}}
            end}
            local runtime=namespace:NewEmbeddedRuntime('MapTest',{{name='MapTest',deps={},meta={}}})
            runtime.running=true
            local entry=function(point)
                local id,result=C_Map.GetWorldPosFromMapPos(1429,point)
                assert(id==1 and result==point)
                assert(select('#',C_Map.GetPlayerMapPosition(1429))==1)
                assert(C_Texture.GetAtlasInfo('scrollbar').uv==point)
                assert(rawget(_G,'Vector2DMixin').native and rawget(_G,'ColorMixin').native)
                assert(C_TooltipInfo.GetTrainerService(1).lines[1].leftColor==ColorMixin)
            end
            setfenv(entry,runtime.env);entry(vector)
            assert(C_Map.GetWorldPosFromMapPos==original)
        ''')

    def runtime(self, registry=True):
        lua = LuaRuntime(unpack_returned_tuples=True)
        lua.execute(MOCK + '''
            namespace={}; disabled={}; nativeLoads={}
            function UnitName() return 'Tester' end
            C_AddOns={
                IsAddOnLoaded=function(name) return legacy and (name=='BigWigs' or name=='NovaInstanceTracker') end,
                DisableAddOn=function(name,character) assert(character=='Tester'); disabled[name]=true end,
                LoadAddOn=function(name) nativeLoads[#nativeLoads+1]=name; return true end,
            }
            local create=CreateFrame
            function CreateFrame(...)
                local f=create(...)
                function f:IsEventRegistered(e) return self.events[e] end
                function f:GetScript(e) return self.scripts[e] end
                function f:UnregisterAllEvents() self.events={} end
                function f:Hide() self.shown=false end
                return f
            end
        ''')
        execute(lua, ROOT/'ForeverTools/Core.lua')
        execute(lua, ROOT/'ForeverTools/Embedded.lua')
        if registry:
            for feature in ('BigWigs', 'NovaInstanceTracker'):
                execute(lua, FEATURES/feature/'Registry.lua')
        return lua

    def register_applications(self, lua, feature):
        manifest = FEATURES/feature/'Manifest.xml'
        for node in ET.parse(manifest).getroot():
            path = node.attrib.get('file', '')
            if path.endswith('.lua') and path != 'Registry.lua':
                execute(lua, manifest.parent/path)

    def test_complete_sources_compile_and_all_runtime_references_are_bundled(self):
        lua = LuaRuntime()
        for feature in ('BigWigs', 'NovaInstanceTracker'):
            root = FEATURES/feature
            for path in root.rglob('*.lua'):
                lua.execute('assert(loadstring(...))', path.read_text(encoding='utf-8-sig'))
            visited = set()

            def check(path):
                if path in visited:
                    return
                visited.add(path)
                self.assertTrue(path.is_file(), path)
                if path.suffix == '.xml':
                    text = re.sub(r'\s+xsi:schemaLocation="[^"]*"', '', path.read_text(encoding='utf-8-sig'))
                    for node in ET.fromstring(text).iter():
                        if node.tag.rsplit('}', 1)[-1] in ('Script', 'Include') and 'file' in node.attrib:
                            check(path.parent/node.attrib['file'].replace('\\', '/'))
            check(root/'Manifest.xml')
            self.assertGreater(len(visited), 40)

    def test_real_application_chunks_register_without_starting_or_requiring_originals(self):
        lua = self.runtime()
        for feature in ('BigWigs', 'NovaInstanceTracker'):
            self.register_applications(lua, feature)
        lua.execute('''
            local bw=namespace.embedded.BigWigs
            assert(#bw.order==5 and #bw.packages.BigWigs.chunks>10)
            assert(bw.packages.BigWigs_Forever.lod and #bw.packages.BigWigs_Forever.chunks==33)
            assert(not bw.packages.BigWigs_TheVenomousAbyss)
            assert(#namespace.embedded.NovaInstanceTracker.packages.NovaInstanceTracker.chunks==20)
            assert(BigWigs==nil and BigWigsLoader==nil and NIT==nil)
            assert(not next(SlashCmdList))
            assert(#nativeLoads==0)
        ''')

    def test_actual_bigwigs_loader_core_plugins_and_options_start_in_private_environment(self):
        lua = self.runtime()
        lua.execute((ROOT/'tests/encounter_mock.lua').read_text())
        self.register_applications(lua, 'BigWigs')
        lua.execute('''
            local r=namespace.embedded.BigWigs
            r.running=true
            assert(r:Load('BigWigs'))
            assert(not r.packages.BigWigs_Core.loaded)
            assert(r:Load('BigWigs_Core'))
            assert(r:Load('BigWigs_Plugins'))
            assert(r:Load('BigWigs_Options'))
            assert(r.env.BigWigs and r.env.BigWigsOptions and r.env.BigWigsLoader)
            assert(r.env.BigWigs:GetPlugin('Bars'))
            assert(r.env.BigWigs:GetPlugin('Messages'))
            assert(r.env.BigWigs:GetPlugin('Auras'))
            assert(not r.env.BigWigs:GetPlugin('Nameplates',true))
            assert(ForeverToolsBigWigsDB and ForeverToolsBigWigsIconDB)
            assert(BigWigs==nil and BigWigs3DB==nil)
            assert(#nativeLoads==0 and #messages==0)
            assert(SLASH_FTEMBED_BigWigsBigWigs1=='/bw')
        ''')

    def test_forever_raid_pack_loads_privately_on_demand_with_actual_coverage(self):
        lua = self.runtime()
        lua.execute((ROOT/'tests/encounter_mock.lua').read_text())
        self.register_applications(lua, 'BigWigs')
        lua.execute('''
            local r=namespace.embedded.BigWigs; r.running=true
            assert(r:Load('BigWigs') and r:Load('BigWigs_Core'))
            assert(not r.packages.BigWigs_Forever.loaded)
            assert(r:Load('BigWigs_Forever'))
            local boss=r.env.BigWigs:GetBossModule('Onyxia',true)
            assert(boss and boss:GetStage()==1)
            assert(#boss.toggleOptions==1 and boss.toggleOptions[1]=='stages')
            for _,name in ipairs({'Chillhowl','Khalith the Dreadspinner','Amethrax','Elder Tangleclaw',
                'Well of Sorrow','Ravus and Darlissa',"Del'lynar Songwood",'Sonya Darkhollow'}) do
                assert(r.env.BigWigs:GetBossModule(name,true),name)
            end
            assert(#r.env.BigWigs:GetBossModulesForInstanceID(3052)==8)
            assert(#r.env.BigWigs:GetBossModulesForInstanceID(2981)==13)
            assert(not r.packages.BigWigs_TheWorldcore)
            assert(#nativeLoads==0 and BigWigs==nil)
        ''')

    def test_forever_boss_locales_load_only_for_current_client_locale(self):
        lua = self.runtime()
        lua.execute((ROOT/'tests/encounter_mock.lua').read_text())
        lua.execute("function GetLocale() return 'deDE' end")
        self.register_applications(lua, 'BigWigs')
        lua.execute('''
            local r=namespace.embedded.BigWigs; r.running=true
            assert(r:Load('BigWigs') and r:Load('BigWigs_Core'))
            assert(r:Load('BigWigs_Plugins') and r:Load('BigWigs_Forever'))
            assert(#r.env.BigWigs:GetBossModulesForInstanceID(3052)==8)
            assert(#messages==0 and #nativeLoads==0)
        ''')

    def test_bigwigs_nameplates_ignore_secret_guids_and_keep_target_cleanup(self):
        lua = self.runtime()
        lua.execute((ROOT/'tests/encounter_mock.lua').read_text())
        lua.execute('''
            secretGUID={}; currentGUID=nil
            function issecretvalue(value) return rawequal(value,secretGUID) end
            function UnitGUID() return currentGUID end
            function UnitTokenFromGUID() return nil end
        ''')
        self.register_applications(lua, 'BigWigs')
        # Retain regression coverage for the dormant Classic source; Forever's
        # live manifest now correctly excludes this Classic-only plugin.
        lua.globals().classicNameplates = (FEATURES/'BigWigs/BigWigs_Plugins/Nameplates.lua').read_text(encoding='utf-8-sig')
        lua.execute("namespace.embedded.BigWigs:Add('BigWigs_Plugins',assert(loadstring(classicNameplates)),'classic-regression.lua')")
        lua.execute('''
            local r=namespace.embedded.BigWigs; r.running=true
            assert(r:Load('BigWigs')); assert(r:Load('BigWigs_Core'))
            assert(r:Load('BigWigs_Plugins'))
            local function upvalue(fn,key)
                for i=1,100 do
                    local name,value=debug.getupvalue(fn,i)
                    if not name then break end
                    if name==key then return value,i end
                end
                error('Missing upvalue '..key)
            end
            local plugin=upvalue(r.env.BigWigs.GetPlugin,'plugins')['Nameplates']
            -- Lua 5.1 has no secret values: reject a sentinel at table access.
            local icons=upvalue(plugin.NAME_PLATE_UNIT_REMOVED,'nameplateIcons')
            local texts=upvalue(plugin.NAME_PLATE_UNIT_REMOVED,'nameplateTexts')
            local reject={__index=function(_,key)
                assert(not issecretvalue(key),'secret table key')
            end}
            setmetatable(icons,reject); setmetatable(texts,reject)
            for _,value in ipairs({secretGUID,false,'Creature-test'}) do
                currentGUID=value or nil
                plugin:NAME_PLATE_UNIT_ADDED(nil,'nameplate1')
                plugin:NAME_PLATE_UNIT_REMOVED(nil,'nameplate1')
                plugin:PLAYER_TARGET_CHANGED()
                assert(not issecretvalue(upvalue(plugin.PLAYER_TARGET_CHANGED,'prevTarget')))
            end
            currentGUID=secretGUID
            plugin:StartNameplate(nil,{},secretGUID,123,10)
            plugin:StopNameplate(nil,{},secretGUID,123)
            plugin:StopUnitNameplate(nil,nil,secretGUID)
            assert(next(icons)==nil and next(texts)==nil)

            -- A hidden new target must still reset the previous public target.
            local _,index=upvalue(plugin.PLAYER_TARGET_CHANGED,'db')
            debug.setupvalue(plugin.PLAYER_TARGET_CHANGED,index,{iconWidthOthers=20,iconHeightOthers=15})
            local resized,level,hidden
            local frame={SetSize=function(_,w,h) resized={w,h} end,
                SetFrameLevel=function(_,v) level=v end,
                HideFrame=function() hidden=true end}
            icons['Creature-old']={{nameplateFrame=frame}}
            local _,prevIndex=upvalue(plugin.PLAYER_TARGET_CHANGED,'prevTarget')
            debug.setupvalue(plugin.PLAYER_TARGET_CHANGED,prevIndex,'Creature-old')
            plugin:PLAYER_TARGET_CHANGED()
            assert(resized[1]==20 and resized[2]==15 and level==6000)
            currentGUID='Creature-old'
            plugin:NAME_PLATE_UNIT_REMOVED(nil,'nameplate1')
            assert(hidden and icons['Creature-old'][1].nameplateFrame==nil)
        ''')

    def test_actual_nova_sources_start_with_forever_detection_and_separate_identity(self):
        lua = self.runtime()
        lua.execute((ROOT/'tests/encounter_mock.lua').read_text())
        self.register_applications(lua, 'NovaInstanceTracker')
        lua.execute('''
            local r=namespace.embedded.NovaInstanceTracker
            r.running=true
            assert(r:Load('NovaInstanceTracker'))
            local app=r.env.NIT
            assert(app.isForever and app.hourlyLimit==5)
            assert(app.version==2.38 and app.name=='FTNovaInstanceTracker')
            assert(type(app.FTInitialize)=='function' and type(app.enteredInstance)=='function')
            assert(type(app.getInstanceLockoutInfo)=='function')
            assert(type(app.openInstanceLogFrame)=='function')
            assert(NIT==nil and NITdatabase==nil)
            assert(#nativeLoads==0 and #messages==0)
            assert(SLASH_FTEMBED_NovaInstanceTrackerNITCMD1=='/nit')
        ''')

    def test_virtual_loading_preserves_namespaces_dependencies_and_addon_events(self):
        lua = self.runtime(False)
        lua.execute('''
            r=namespace:NewEmbeddedRuntime('Example', {
                {name='Core',meta={Version='2.0'},deps={},lod=false},
                {name='Bosses',meta={['X-BigWigs-LoadOn-InstanceId']='123'},deps={'Core'},lod=true}})
            r:Add('Core',function(name,t)
                assert(name=='Core'); t.loaded=1; privateValue=123
                f=CreateFrame('Frame'); f:RegisterEvent('ADDON_LOADED')
                f:SetScript('OnEvent',function(_,_,loaded) t.last=loaded end)
                SLASH_EXAMPLE1='/example'; SlashCmdList.EXAMPLE=function() used=privateValue end
                assert(C_AddOns.GetNumAddOns()==2)
                assert(C_AddOns.GetAddOnInfo(2)=='Bosses')
                assert(C_AddOns.GetAddOnMetadata('Core','Version')=='2.0')
                assert(C_AddOns.IsAddOnLoadOnDemand('Bosses'))
            end,'Core.lua')
            r:Add('Bosses',function(name,t)
                assert(name=='Bosses' and t.loaded==nil)
                assert(C_AddOns.IsAddOnLoaded('Core')); bossCount=(bossCount or 0)+1
            end,'Bosses.lua')
            assert(not r:Load('Core'))
            r.running=true
            assert(r:Load('Bosses'))
            assert(r.packages.Core.namespace.last=='Bosses')
            assert(r:Load('Bosses') and r.env.bossCount==1)
            assert(privateValue==nil and r.env.privateValue==123)
            SlashCmdList.FTEMBED_ExampleEXAMPLE()
            assert(r.env.used==123 and SLASH_FTEMBED_ExampleEXAMPLE1=='/example')
            assert(#nativeLoads==0)
            assert(r.env.C_AddOns.LoadAddOn('Blizzard_DebugTools'))
            assert(nativeLoads[1]=='Blizzard_DebugTools')
            assert(C_AddOns.GetNumAddOns==nil)
        ''')

    def test_error_is_reported_once_and_broken_package_is_not_retried(self):
        lua = self.runtime(False)
        lua.execute('''
            r=namespace:NewEmbeddedRuntime('Broken',{{name='Core',meta={},deps={}}})
            r:Add('Core',function() count=(count or 0)+1; error('bad source') end,'broken.lua')
            r.running=true
            assert(not r:Load('Core')); assert(not r:Load('Core'))
            assert(r.env.count==1 and r.packages.Core.failed and not r.packages.Core.loaded)
            assert(#messages==1 and messages[1]:find('broken.lua',1,true))
        ''')

    def test_failed_nova_initialization_stops_events_and_reports_failure(self):
        lua = self.runtime()
        lua.execute('''
            namespace.embedded.NovaInstanceTracker:Add('NovaInstanceTracker',function()
                f=CreateFrame('Frame'); f:RegisterEvent('TEST')
                f:SetScript('OnEvent',function() eventRan=true end)
                NIT={FTInitialize=function() error('broken initialization') end}
            end,'fixture')
        ''')
        execute(lua, ROOT/'ForeverTools/Modules/EncounterAddons.lua')
        lua.execute('''
            Fire('ADDON_LOADED','ForeverTools')
            local r=namespace.embedded.NovaInstanceTracker
            assert(not r.running and not namespace.modules.novainstancetracker.ready)
            r:Dispatch('TEST'); assert(not r.env.eventRan)
            assert(not r.env.f:IsShown())
        ''')

    def test_legacy_migration_copies_data_and_blocks_duplicate_engines(self):
        lua = self.runtime()
        lua.execute('''
            legacy=true
            BigWigs3DB={profiles={Default={test=42}}}; BigWigsIconDB={hide=true}
            BigWigsStatsDB={kills=3}; NITdatabase={global={instances={a=5}}}
        ''')
        execute(lua, ROOT/'ForeverTools/Modules/EncounterAddons.lua')
        lua.execute('''
            Fire('ADDON_LOADED','ForeverTools')
            assert(disabled.BigWigs and disabled.BigWigs_Core and disabled.BigWigs_Forever)
            assert(disabled.NovaInstanceTracker)
            assert(ForeverToolsBigWigsDB.profiles.Default.test==42)
            assert(ForeverToolsBigWigsIconDB.hide and ForeverToolsBigWigsStatsDB.kills==3)
            assert(ForeverToolsNovaDB.global.instances.a==5)
            ForeverToolsNovaDB.global.instances.a=9
            assert(NITdatabase.global.instances.a==5)
            assert(not namespace.embedded.BigWigs.running and not namespace.embedded.NovaInstanceTracker.running)
            SlashCmdList.FOREVERTOOLSBIGWIGS()
            assert(messages[#messages]:find('/reload',1,true))
        ''')

    def test_existing_integrated_data_is_never_replaced_by_legacy_data(self):
        lua = self.runtime()
        lua.execute('legacy=true; NITdatabase={old=true}; ForeverToolsNovaDB={new=true}')
        execute(lua, ROOT/'ForeverTools/Modules/EncounterAddons.lua')
        lua.execute("Fire('ADDON_LOADED','ForeverTools'); assert(ForeverToolsNovaDB.new and not ForeverToolsNovaDB.old)")

    def test_off_at_login_does_not_start_engines_and_enable_requests_reload(self):
        lua = self.runtime()
        lua.execute('ForeverToolsDB={modules={bigwigs={enabled=false},novainstancetracker={enabled=false}}}')
        execute(lua, ROOT/'ForeverTools/Modules/EncounterAddons.lua')
        lua.execute('''
            Fire('ADDON_LOADED','ForeverTools')
            assert(not namespace.embedded.BigWigs.running and not namespace.embedded.NovaInstanceTracker.running)
            ForeverTools:SetEnabled('bigwigs',true)
            assert(not namespace.embedded.BigWigs.running)
            assert(messages[#messages]:find('/reload',1,true))
        ''')

    def test_module_start_and_commands_use_private_applications_once(self):
        lua = self.runtime()
        lua.execute('''
            namespace.embedded.BigWigs:Add('BigWigs',function()
                SlashCmdList.BigWigs=function() bwOpened=(bwOpened or 0)+1 end
            end,'fixture')
            namespace.embedded.NovaInstanceTracker:Add('NovaInstanceTracker',function()
                NIT={FTInitialize=function(self) self.started=(self.started or 0)+1 end}
                SlashCmdList.NITCMD=function(cmd) novaCommand=cmd end
            end,'fixture')
        ''')
        execute(lua, ROOT/'ForeverTools/Modules/EncounterAddons.lua')
        lua.execute('''
            Fire('ADDON_LOADED','ForeverTools')
            assert(namespace.embedded.NovaInstanceTracker.env.NIT.started==1)
            SlashCmdList.FOREVERTOOLSBIGWIGS()
            SlashCmdList.FOREVERTOOLSNOVA('options')
            assert(namespace.embedded.BigWigs.env.bwOpened==1)
            assert(namespace.embedded.NovaInstanceTracker.env.novaCommand=='options')
            ForeverTools:SetEnabled('bigwigs',false)
            SlashCmdList.FOREVERTOOLSBIGWIGS()
            assert(namespace.embedded.BigWigs.env.bwOpened==1)
            assert(NIT==nil and BigWigs==nil)
        ''')


if __name__ == '__main__':
    unittest.main()
