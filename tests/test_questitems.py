"""Only sell confirmed leftovers of handed-in, non-repeatable quests."""
import unittest
import test_forevertools


class QuestItemsTest(unittest.TestCase):
    def setUp(self):
        fixture = test_forevertools.ForeverToolsTest()
        fixture.setUp()
        self.lua = fixture.lua
        self.lua.execute('''
            Q=ForeverTools.questItems; M=ForeverTools.modules.merchant
            items={}; quests={}; completed={}; log={}; saleCalls=0
            C_QuestLog={
                GetNumQuestLogEntries=function() return #log end,
                GetInfo=function(index) return log[index] end,
                IsQuestFlaggedCompleted=function(id) return completed[id] or false end,
            }
            database={
                QueryItemSingle=function(id,key) return items[id] and items[id][key] end,
                QueryQuestSingle=function(id,key) return quests[id] and quests[id][key] end,
            }
            QuestieLoader={ImportModule=function(_,name) assert(name=='QuestieDB'); return database end}
            function C_Container.GetContainerItemQuestInfo(bag,slot)
                return inventory[bag][slot].questInfo or {}
            end
            function QuestItem(slot,id,related)
                Put(0,slot,id,1,2); inventory[0][slot].classID=12
                items[id]={class=12,relatedQuests=related}
                for _,qid in ipairs(related or {}) do
                    quests[qid]={name='Quest '..qid}; completed[qid]=true
                end
            end
            function C_Container.UseContainerItem(bag,slot)
                assert(M.merchantOpen and not combat and not CursorHasItem())
                local item=inventory[bag][slot]
                assert(not item.isLocked and item.price>0)
                saleCalls=saleCalls+1
                if rejectSales then return end
                if deferSales then queuedSale={bag=bag,slot=slot}; return end
                money=money+item.price*item.stackCount; inventory[bag][slot]=nil
            end
            M.settings.repair=false; M.settings.ammo=false; M.settings.sort=false
        ''')

    def test_sells_only_handed_in_quest_items_and_reports_confirmed_sale(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); Put(0,2,200,0,1); Put(0,3,300,2,1)
            Fire('MERCHANT_SHOW'); Advance(80)
            assert(not inventory[0][1] and not inventory[0][2] and inventory[0][3])
            assert(saleCalls==2 and money==10060)
            local report=false
            for _,message in ipairs(messages) do
                if message:find('Questrest verkauft: item:100',1,true) then report=true end
            end
            assert(report)
        ''')

    def test_preserves_active_ready_to_turn_in_and_unfinished_shared_quests(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); QuestItem(2,200,{20,21}); QuestItem(3,300,{30})
            log={{isHeader=true},{questID=10}}; completed[21]=false; completed[30]=false
            function C_QuestLog.IsComplete() return true end
            Fire('MERCHANT_SHOW'); Advance(80)
            assert(inventory[0][1] and inventory[0][2] and inventory[0][3] and saleCalls==0)
        ''')

    def test_preserves_starters_repeatables_and_nonquest_materials(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); items[100].startQuest=10
            QuestItem(2,200,{20}); quests[20].specialFlags=1
            QuestItem(3,300,{30}); quests[30].questFlags=4096
            QuestItem(4,400,{40}); quests[40].questFlags=32768
            QuestItem(5,500,{50}); quests[50].questFlags=65536
            QuestItem(6,600,{60}); inventory[0][6].classID=7; items[600].class=7
            QuestItem(7,700,{70}); inventory[0][7].questInfo={questID=70}
            QuestItem(8,800,{80}); inventory[0][8].questInfo={isActive=true}
            Fire('MERCHANT_SHOW'); Advance(80); assert(saleCalls==0)
        ''')

    def test_missing_or_invalid_data_never_authorizes_sale(self):
        self.lua.execute('''
            QuestItem(1,100,{}); QuestItem(2,200,{20}); quests[20]=nil
            QuestItem(3,300,{30}); items[300].class=nil
            QuestItem(4,400,{40}); quests[40].specialFlags='bad'
            Fire('MERCHANT_SHOW'); Advance(80); assert(saleCalls==0)
            QuestItem(1,100,{10}); QuestieLoader=nil
            Fire('MERCHANT_CLOSED'); Fire('MERCHANT_SHOW'); Advance(80); assert(saleCalls==0)
            Q:Preview(); assert(messages[#messages]:find('Questie',1,true))
        ''')

    def test_failed_or_secret_reads_and_incomplete_quest_log_keep_items(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); secret={}
            function issecretvalue(v) return rawequal(v,secret) end
            local completedAPI=C_QuestLog.IsQuestFlaggedCompleted
            for _,fn in ipairs({function() error('unavailable') end,function() return secret end}) do
                C_QuestLog.IsQuestFlaggedCompleted=fn
                assert(Q:Classify(0,1,inventory[0][1],Q:Context())=='keep')
            end
            C_QuestLog.IsQuestFlaggedCompleted=completedAPI
            log={{isHeader=false}}
            assert(Q:Context()==nil)
            log={}; items[100].startQuest=secret
            assert(Q:Classify(0,1,inventory[0][1],Q:Context())=='keep')
            items[100].startQuest=nil; C_Container.GetContainerItemQuestInfo=nil
            assert(Q:Classify(0,1,inventory[0][1],Q:Context())=='keep')
        ''')

    def test_rechecks_quest_log_before_each_sale(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); QuestItem(2,200,{20})
            Fire('MERCHANT_SHOW'); Advance(2); assert(not inventory[0][1])
            log={{questID=20}}
            Advance(80); assert(inventory[0][2] and saleCalls==1)
        ''')

    def test_independent_switch_and_protected_grey_quest_items(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); Put(0,2,200,0,1)
            M.settings.sell=false
            Fire('MERCHANT_SHOW'); Advance(80)
            assert(not inventory[0][1] and inventory[0][2])
            Fire('MERCHANT_CLOSED'); QuestItem(1,100,{10})
            inventory[0][1].quality=0; M.settings.sell=true; M.settings.sellQuest=false
            Fire('MERCHANT_SHOW'); Advance(80)
            assert(inventory[0][1] and not inventory[0][2])
        ''')

    def test_no_sale_without_merchant_in_combat_or_while_locked(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); Advance(10); assert(saleCalls==0)
            combat=true; Fire('MERCHANT_SHOW'); Advance(10); assert(saleCalls==0)
            combat=false; inventory[0][1].isLocked=true; Advance(10); assert(saleCalls==0)
            inventory[0][1].isLocked=false; Fire('MERCHANT_CLOSED'); Advance(10)
            assert(saleCalls==0 and inventory[0][1])
        ''')

    def test_failed_and_pending_sales_are_not_reported_as_success(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); rejectSales=true
            Fire('MERCHANT_SHOW'); Advance(80); assert(inventory[0][1] and saleCalls==1)
            for _,message in ipairs(messages) do assert(not message:find('Questrest verkauft:',1,true)) end
            Fire('MERCHANT_CLOSED'); rejectSales=false; deferSales=true
            Fire('MERCHANT_SHOW'); Advance(2); assert(queuedSale and M.run.sold==0)
            M.settings.sellQuest=false; ConfirmSale(); Advance(80)
            assert(not inventory[0][1] and saleCalls==2)
        ''')

    def test_preview_does_not_sell_or_include_items_without_vendor_value(self):
        self.lua.execute('''
            QuestItem(1,100,{10}); QuestItem(2,200,{20})
            inventory[0][2].hasNoValue=true
            Q:Preview(); assert(saleCalls==0 and inventory[0][1])
            assert(messages[#messages]:find('1 verkaufbare Stapel',1,true))
        ''')

    def test_native_active_check_blocks_sale_even_before_log_snapshot_updates(self):
        self.lua.execute('''
            QuestItem(1,100,{10})
            function C_QuestLog.IsOnQuest() return true end
            assert(Q:Classify(0,1,inventory[0][1],Q:Context())=='keep')
            function C_QuestLog.IsOnQuest() error('not ready') end
            assert(Q:Classify(0,1,inventory[0][1],Q:Context())=='keep')
            function C_QuestLog.IsOnQuest() return false end
            assert(Q:Classify(0,1,inventory[0][1],Q:Context())=='sell')
        ''')

    def test_quest_flagged_grey_trade_item_is_protected_from_junk_sales(self):
        self.lua.execute('''
            Put(0,1,100,0); inventory[0][1].questInfo={isQuestItem=true}
            Fire('MERCHANT_SHOW'); Advance(80)
            assert(inventory[0][1] and saleCalls==0)
        ''')


if __name__ == '__main__':
    unittest.main()
