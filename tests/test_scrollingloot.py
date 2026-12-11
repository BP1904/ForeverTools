"""Embedded loot engine: localized events, migration, shared switch and async shutdown."""
import unittest
import test_bundle

class ScrollingLootTest(unittest.TestCase):
    def runtime(self, setup=''):
        fixture=test_bundle.BundleTest()
        lua=fixture.runtime(full=True)
        lua.execute(setup)
        fixture.load_bundle(lua,full=True)
        lua.execute('''
            M=ForeverTools.modules.scrollingloot; S=ForeverTools.scrollingLoot
            assert(not M.initError, M.initError)
            received={}
            S.NotificationManager.AddNotification=function(record) received[#received+1]=record end
        ''')
        return lua

    def test_localized_own_loot_and_shared_master_switch(self):
        self.runtime().execute('''
            assert(S.Core.IsOperational())
            function C_Item.GetItemInfo(link) return 'Runenstoff',link,1,nil,nil,nil,nil,nil,nil,134400,250 end
            local item='|cffffffff|Hitem:14047:0|h[Runenstoff]|h|r'
            Fire('CHAT_MSG_LOOT','Kollege erhält Beute: '..item..'.')
            assert(#received==0)
            Fire('CHAT_MSG_LOOT','Ihr erhaltet Beute: '..item..'x5.')
            assert(#received==1 and received[1].quantity==5)
            ForeverTools:SetEnabled('scrollingloot',false)
            Fire('CHAT_MSG_LOOT','Ihr erhaltet Beute: '..item..'.')
            assert(#received==1 and not S.Core.IsOperational())
            S.Database.Set('enabled',true)
            assert(ForeverTools:IsEnabled('scrollingloot') and S.Core.IsOperational())
        ''')

    def test_pending_item_is_discarded_on_disable_even_after_reenable(self):
        self.runtime().execute('''
            C_Item.GetItemInfo=function() end
            Fire('CHAT_MSG_LOOT','Ihr erhaltet Beute: |cffffffff|Hitem:14047:0|h[Runenstoff]|h|r.')
            assert(S.ItemResolver.GetPendingCount()==1)
            ForeverTools:SetEnabled('scrollingloot',false)
            ForeverTools:SetEnabled('scrollingloot',true)
            S.ItemResolver.ProcessPending(GetTime()+10)
            assert(S.ItemResolver.GetPendingCount()==0 and #received==0)
        ''')

    def test_migration_copies_without_modifying_legacy_and_waits_for_reload(self):
        self.runtime('''
            SimpleScrollingLootDB={enabled=false,fontSize=25,anchor={point='CENTER',relativePoint='CENTER',x=35,y=70}}
            C_AddOns.IsAddOnLoaded=function(name) return name=='SimpleScrollingLoot' end
        ''').execute('''
            assert(M.legacyBlocked and not M.started and disabled.SimpleScrollingLoot)
            assert(ForeverToolsScrollingLootDB.anchor.x==35 and not ForeverTools:IsEnabled('scrollingloot'))
            ForeverToolsScrollingLootDB.anchor.x=100
            assert(SimpleScrollingLootDB.anchor.x==35)
        ''')

    def test_existing_forevertools_settings_win_over_legacy(self):
        self.runtime('''
            ForeverToolsScrollingLootDB={enabled=true,fontSize=27}
            SimpleScrollingLootDB={enabled=false,fontSize=10}
            ForeverToolsDB={modules={scrollingloot={enabled=false}}}
        ''').execute('''
            assert(S.Database.Get('fontSize')==27 and not S.Core.IsOperational())
            assert(not ForeverToolsScrollingLootDB.enabled)
            SlashCmdList.FOREVERTOOLSLOOT('on')
            assert(S.Core.IsOperational() and ForeverTools:IsEnabled('scrollingloot'))
        ''')

    def test_forever_gtfo_rules_respect_instance_encounter_and_tank(self):
        self.runtime().execute('''
            G=ForeverTools.modules.gtfo
            G:BuildRules()
            assert(G.rules[10341] and G.rules[1294260] and not G.rules[5857])
            function GetInstanceInfo() return '', 'party', 1, '', 5, false, false, 90 end
            assert(G:Level(G.rules[10341])==1)
            assert(not G:Level(G.rules[1294260]))
            function GetInstanceInfo() return '', 'party', 1, '', 5, false, false, 229 end
            assert(not G:Level(G.rules[16805]))
            G.encounter=3069
            assert(G:Level(G.rules[16805])==4)
        ''')

if __name__=='__main__':unittest.main()
