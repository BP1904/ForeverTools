"""Vote counts decorate Blizzard's existing buttons without changing their actions."""
import unittest
from test_forevertools import ROOT, MOCK, LuaRuntime

def runtime(legacy=False):
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.execute(MOCK+'''
        local create=CreateFrame
        function CreateFrame(...)
            local f=create(...)
            function f:SetPoint(...) self.anchor={...} end
            function f:Hide() self.shown=false end
            function f:Show() self.shown=true end
            return f
        end
        namespace={}; history={}; drops={}; historyClock=10; links={}
        function GetLootRollItemLink(id) return links[id] end
        function GroupLootFrame_OnShow(frame) frame:Show() end
        function hooksecurefunc(name,callback)
            local original=_G[name]
            _G[name]=function(...) original(...);callback(...) end
        end
        originalClick=function() error('Addon must not roll') end
        function MakeRoll(id,link)
            local frame=CreateFrame('Frame')
            frame.rollID=id;links[id]=link
            local buttons={NeedButton=CreateFrame('Button'),GreedButton=CreateFrame('Button')}
            buttons.NeedButton:SetScript('OnClick',originalClick)
            frame.LootButtonContainer=buttons
            return frame
        end
        GroupLootFrame1=MakeRoll(11,'[Testbeute]')
        C_LootHistory={
            GetSortedInfoForDrop=function(encounter,key) return history[encounter..':'..key] end,
            GetSortedDropsForEncounter=function(encounter) return drops[encounter] end,
            GetLootHistoryTime=function() return historyClock end,
        }
        function PutDrop(encounter,key,states,link)
            local rolls={}
            for i,state in ipairs(states) do rolls[i]={state=state,playerName='Spieler'..i} end
            history[encounter..':'..key]={lootListKey=key,itemHyperlink=link or '[Testbeute]',
                rollInfos=rolls,startTime=10,duration=60}
        end
    ''')
    if legacy:
        lua.execute('''
            C_LootHistory={GetItem=function(i) return i,'[Testbeute]',#legacyChoices,legacyDone end,
                GetPlayerInfo=function(i,p) return 'Spieler'..p,'MAGE',legacyChoices[p] end}
            legacyChoices={1,2,2,0,3}
        ''')
    for path in ['Core.lua','Modules/Rolls.lua']:
        lua.execute('assert(loadstring(...))("ForeverTools",namespace)',(ROOT/'ForeverTools'/path).read_text(encoding='utf-8'))
    lua.execute('Fire("ADDON_LOADED","ForeverTools"); M=namespace.modules.rolls')
    return lua

class RollsTest(unittest.TestCase):
    def test_native_labels_repeated_events_and_changed_choices(self):
        runtime().execute('''
            PutDrop(1,7,{0,1,3,3,4,5,2})
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            local labels=M.labels[GroupLootFrame1]
            assert(labels.need.text.text=='2' and labels.greed.text.text=='2')
            assert(labels.need.text.anchor[2]==GroupLootFrame1.LootButtonContainer.NeedButton)
            assert(labels.need.text.anchor[3]=='LEFT')
            assert(not M.window and not ForeverToolsRolls)
            assert(GroupLootFrame1.LootButtonContainer.NeedButton.scripts.OnClick==originalClick)
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            assert(labels.need.text.text=='2')
            history['1:7'].rollInfos[5].state=3
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            assert(labels.greed.text.text=='3')
        ''')

    def test_identical_items_are_ambiguous_instead_of_mixing_votes(self):
        runtime().execute('''
            GroupLootFrame2=MakeRoll(12,'[Testbeute]')
            PutDrop(1,7,{0});PutDrop(1,8,{3,3})
            drops[1]={history['1:7'],history['1:8']}
            Fire('LOOT_HISTORY_UPDATE_ENCOUNTER',1)
            assert(M.labels[GroupLootFrame1].need.text.text=='?')
            assert(M.labels[GroupLootFrame2].greed.text.text=='?')
            assert(M.records['drop:1:7'].need==1 and M.records['drop:1:8'].greed==2)
        ''')

    def test_distinct_links_display_raid_counts_and_frames_reset_when_reused(self):
        runtime().execute('''
            GroupLootFrame2=MakeRoll(12,'[Andere Beute]')
            local choices={};for i=1,40 do choices[i]=i<=30 and 0 or 3 end
            PutDrop(1,7,choices);PutDrop(1,8,{3,3},'[Andere Beute]')
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7);Fire('LOOT_HISTORY_UPDATE_DROP',1,8)
            assert(M.labels[GroupLootFrame1].need.text.text=='30')
            assert(M.labels[GroupLootFrame1].greed.text.text=='10')
            assert(M.labels[GroupLootFrame2].greed.text.text=='2')
            GroupLootFrame1:Hide();M:Render()
            assert(M.labels[GroupLootFrame1].need.text.text=='')
            GroupLootFrame1.rollID=13;links[13]='[Neues Item]'
            GroupLootFrame_OnShow(GroupLootFrame1)
            assert(M.labels[GroupLootFrame1].need.text.text=='?')
        ''')

    def test_disabled_module_clears_labels_and_ignores_events(self):
        runtime().execute('''
            PutDrop(1,7,{0});Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            namespace:SetEnabled('rolls',false)
            assert(M.labels[GroupLootFrame1].need.text.text=='')
            PutDrop(1,7,{3});Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            assert(M.labels[GroupLootFrame1].greed.text.text=='')
            namespace:SetEnabled('rolls',true)
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            assert(M.labels[GroupLootFrame1].greed.text.text=='1')
            Fire('LOOT_HISTORY_CLEAR_HISTORY')
            assert(not next(M.records) and M.labels[GroupLootFrame1].need.text.text=='?')
        ''')

    def test_secret_values_show_unknown_and_forbidden_frames_are_skipped(self):
        runtime().execute('''
            local hidden={}
            function issecretvalue(v) return rawequal(v,hidden) end
            PutDrop(1,7,{0});history['1:7'].rollInfos[1].state=hidden
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            assert(M.labels[GroupLootFrame1].need.text.text=='?')
            Fire('LOOT_HISTORY_UPDATE_DROP',hidden,7)
            GroupLootFrame2=MakeRoll(12,'[Andere Beute]')
            function GroupLootFrame2:IsForbidden() return true end
            M:Render();assert(not M.labels[GroupLootFrame2])
        ''')

    def test_legacy_roll_id_distinguishes_identical_drops(self):
        runtime(legacy=True).execute('''
            GroupLootFrame2=MakeRoll(12,'[Testbeute]')
            Fire('LOOT_HISTORY_ROLL_CHANGED',11,1)
            local labels=M.labels[GroupLootFrame1]
            assert(labels.need.text.text=='1' and labels.greed.text.text=='2')
            assert(M.labels[GroupLootFrame2].need.text.text=='?')
            legacyChoices[2]=1
            Fire('LOOT_HISTORY_ROLL_CHANGED',11,2)
            assert(labels.need.text.text=='2' and labels.greed.text.text=='1')
        ''')

    def test_expired_data_and_status_command_never_create_a_window(self):
        runtime().execute('''
            PutDrop(1,7,{0});history['1:7'].winner={playerName='Spieler1'}
            Fire('LOOT_HISTORY_UPDATE_DROP',1,7)
            now=31;M.events.scripts.OnUpdate(M.events,1)
            assert(not next(M.records) and M.labels[GroupLootFrame1].need.text.text=='?')
            SlashCmdList.FOREVERTOOLSROLLS('test')
            assert(not M.window and not ForeverToolsRolls)
        ''')

if __name__=='__main__':unittest.main()
