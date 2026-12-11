"""Per-character module settings, migration, login order and offline menu edits."""
import unittest
from test_forevertools import ROOT, MOCK, LuaRuntime
import test_bundle

def runtime():
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.execute(MOCK)
    lua.globals().coreCode=(ROOT/'ForeverTools/Core.lua').read_text(encoding='utf-8')
    lua.execute('''
        callbacks=0
        function Login(name,realm)
            function UnitName() return name end
            function GetRealmName() return realm end
            namespace={}
            assert(loadstring(coreCode))('ForeverTools',namespace)
            namespace:RegisterModule('one',{title='Eins',defaults={detail=true,nested={value=1}},
                OnSettingsChanged=function() callbacks=callbacks+1 end,
                Initialize=function(self) self.enabledAtStartup=namespace:IsEnabled('one') end})
            namespace:RegisterModule('two',{title='Zwei'})
            namespace:Initialize()
            F=namespace
        end
    ''')
    return lua

class CharacterProfilesTest(unittest.TestCase):
    def test_hidden_realms_use_guid_and_full_name_without_mixing_characters(self):
        runtime().execute('''
            function UnitGUID() return playerGUID end
            function GetUnitName() return fullName end
            playerGUID='Player-1-123';fullName='Anna Sonnenlicht'
            Login('Anna','')
            assert(F.activeCharacterKey==playerGUID and F:SelectedCharacterLabel()=='Anna Sonnenlicht')
            F:SetEnabled('one',false)
            playerGUID='Player-1-456';fullName='Anna Mondlicht'
            Login('Anna','')
            assert(F:IsEnabled('one') and #F:GetCharacterProfiles()==2)
            playerGUID='Player-1-123';fullName='Anna Sonnenlicht'
            Login('Anna','Anderer sichtbarer Layer')
            assert(not F:IsEnabled('one') and #F:GetCharacterProfiles()==2)
            Login('Anna','')
            assert(not F:IsEnabled('one') and F.modules.one.settings==F.db.characterProfiles[playerGUID].modules.one)
        ''')

    def test_hidden_realm_without_guid_does_not_leave_character_list_empty(self):
        runtime().execute('''
            Login('Paladin','')
            assert(F.activeCharacterKey=='Paladin' and #F:GetCharacterProfiles()==1)
            assert(F:SelectedCharacterLabel()=='Paladin')
        ''')

    def test_missing_identity_never_opens_empty_dropdown(self):
        fixture=test_bundle.BundleTest()
        lua=fixture.runtime(full=True)
        fixture.load_bundle(lua,full=True)
        lua.execute('''
            F=ForeverTools;F:ToggleMenu();local menu=F.menu
            F.activeCharacterKey=nil;F.selectedCharacterKey=nil;F.db.characterProfiles={}
            menu:Refresh()
            assert(not menu.characterDropdown.enabled)
            menu.characterDropdown.scripts.OnClick()
            assert(not menu.characterPicker:IsShown())
        ''')

    def test_previous_name_realm_profile_migrates_to_guid_with_all_switches(self):
        runtime().execute('''
            ForeverToolsDB={characterProfiles={['Paladin-Realm']={name='Paladin',realm='Realm',
                modules={one={enabled=false,detail=false}}}}}
            function UnitGUID() return 'Player-1-123' end
            Login('Paladin','Realm')
            assert(not F.profileIsNew and not F:IsEnabled('one') and not F.modules.one.settings.detail)
            assert(F.activeCharacterKey=='Player-1-123')
            assert(not F.db.characterProfiles['Paladin-Realm'] and #F:GetCharacterProfiles()==1)
        ''')

    def test_startup_waits_for_player_identity_before_initializing_modules(self):
        lua=LuaRuntime(unpack_returned_tuples=True)
        lua.execute(MOCK+'''
            function UnitName() return playerName end
            namespace={};starts=0
        ''')
        lua.execute('assert(loadstring(...))("ForeverTools",namespace)',(ROOT/'ForeverTools/Core.lua').read_text(encoding='utf-8'))
        lua.execute('''
            namespace:RegisterModule('one',{Initialize=function() starts=starts+1 end})
            Fire('ADDON_LOADED','ForeverTools')
            assert(starts==0)
            playerName='Paladin';Fire('PLAYER_LOGIN')
            assert(starts==1 and namespace.activeCharacterKey=='Paladin-TestRealm')
            Fire('PLAYER_LOGIN');assert(starts==1)
        ''')

    def test_paladin_and_mage_login_restore_independent_switches_and_options(self):
        runtime().execute('''
            ForeverToolsDB={modules={one={enabled=true,detail=false}},updateRequest=123}
            Login('Paladin','Test Realm')
            assert(F.activeCharacterKey=='Paladin-TestRealm')
            assert(F:IsEnabled('one') and F.modules.one.enabledAtStartup)
            F:SetEnabled('two',false)
            F:SetSelectedOption('one','detail',true)
            F.modules.one.settings.nested.value=7
            Login('Magier','Test Realm')
            assert(F:IsEnabled('one') and F:IsEnabled('two'))
            assert(not F.modules.one.settings.detail and F.modules.one.settings.nested.value==1)
            F:SetEnabled('one',false)
            Login('Paladin','Test Realm')
            assert(F:IsEnabled('one') and not F:IsEnabled('two'))
            assert(F.modules.one.settings.detail and F.modules.one.settings.nested.value==7)
            Login('Magier','Test Realm')
            assert(not F:IsEnabled('one') and not F.modules.one.enabledAtStartup)
            assert(F.db.modules==F.db.characterProfiles['Magier-TestRealm'].modules)
            assert(F.db.updateRequest==123)
        ''')

    def test_new_alts_inherit_frozen_legacy_settings_not_last_characters_edits(self):
        runtime().execute('''
            ForeverToolsDB={modules={one={enabled=false,nested={value=9}}}}
            Login('Erster','Realm')
            F:SetEnabled('one',true);F.modules.one.settings.nested.value=42
            Login('Zweiter','Realm')
            assert(not F:IsEnabled('one') and F.modules.one.settings.nested.value==9)
            F.modules.one.settings.nested.value=11
            assert(F.db.characterProfiles['Erster-Realm'].modules.one.nested.value==42)
            assert(F.db.characterProfileDefaults.one.nested.value==9)
        ''')

    def test_same_name_on_different_realms_never_shares_profile(self):
        runtime().execute('''
            Login('Tester','Realm Eins');F:SetEnabled('one',false)
            Login('Tester','Realm Zwei');assert(F:IsEnabled('one'))
            assert(F:SelectedCharacterLabel()=='Tester - Realm Zwei')
            Login('Tester','Realm Eins');assert(not F:IsEnabled('one'))
            assert(#F:GetCharacterProfiles()==2)
            assert(not F:SelectCharacterProfile('nicht vorhanden'))
        ''')

    def test_offline_profile_edits_do_not_change_live_settings_or_run_callbacks(self):
        runtime().execute('''
            Login('Paladin','Realm');Login('Magier','Realm')
            local live=F.modules.one.settings
            local before=callbacks
            assert(F:SelectCharacterProfile('Paladin-Realm'))
            F:SetSelectedEnabled('one',false)
            F:SetSelectedOption('one','detail',false)
            assert(F:IsEnabled('one') and live.detail and F.modules.one.settings==live)
            assert(not F:IsSelectedEnabled('one') and callbacks==before)
            Login('Paladin','Realm')
            assert(not F:IsEnabled('one') and not F.modules.one.settings.detail)
        ''')

    def test_visibility_backups_are_not_copied_to_unrelated_characters(self):
        runtime().execute('''
            ForeverToolsDB={modules={questmarkers={enabled=true,visibilityBackup={Outline={previous='2',applied='0'}}}}}
            Login('Paladin','Realm')
            assert(F.db.modules.questmarkers.visibilityBackup.Outline.previous=='2')
            Login('Magier','Realm')
            assert(not F.db.modules.questmarkers.visibilityBackup)
        ''')

    def test_dropdown_selects_known_characters_and_opens_on_logged_in_character(self):
        fixture=test_bundle.BundleTest()
        lua=fixture.runtime(full=True)
        fixture.load_bundle(lua,full=True)
        lua.execute('''
            F=ForeverTools
            F.db.characterProfiles['Paladin-Realm']={name='Paladin',realm='Realm',modules={quests={enabled=true}}}
            F:ToggleMenu();local menu=F.menu
            assert(menu.characterDropdown.text:find('Tester',1,true))
            menu.characterDropdown.scripts.OnClick()
            assert(menu.characterPicker:IsShown())
            local choice
            for _,button in ipairs(menu.characterPicker.buttons) do
                if button.characterKey=='Paladin-Realm' then choice=button end
            end
            assert(choice);choice.scripts.OnClick()
            assert(not menu.characterPicker:IsShown() and menu.characterDropdown.text:find('Paladin',1,true))
            local section=menu.byModule.quests
            section.master.box:SetChecked(false);section.master.box.scripts.OnClick(section.master.box)
            assert(not F.db.characterProfiles['Paladin-Realm'].modules.quests.enabled)
            assert(F:IsEnabled('quests') and section.status.text=='Gespeichert: ausgeschaltet')
            -- The dropdown edits the saved profile; live actions stay on the logged-in character.
            local action=menu.byModule.autorank.actions[1]
            assert(not action.enabled)
            F:ToggleMenu();F:ToggleMenu()
            assert(F:IsEditingCurrentCharacter() and menu.characterDropdown.text:find('Tester',1,true))
        ''')

    def test_saved_aff_and_autorank_profile_override_older_native_enabled_values(self):
        fixture=test_bundle.BundleTest()
        lua=fixture.runtime()
        lua.execute('''
            ForeverToolsAntiFettFingerDB={enabled=true}
            ForeverToolsAutoRankDB={enabled=true,seen={},waiting={}}
            ForeverToolsDB={characterProfiles={['Tester-TestRealm']={name='Tester',realm='TestRealm',
                modules={antifettfinger={enabled=false},autorank={enabled=false}}}}}
        ''')
        fixture.load_bundle(lua)
        lua.execute('''
            assert(not ForeverTools:IsEnabled('antifettfinger') and not ForeverTools:IsEnabled('autorank'))
            assert(not AntiFettFinger:IsEnabled() and not AutoRank:IsEnabled())
        ''')

if __name__=='__main__':unittest.main()
