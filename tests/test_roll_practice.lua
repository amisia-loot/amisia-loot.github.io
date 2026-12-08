-- The practice round of the loot lead (F-279, RollPractice.lua): only on this client, six made-up raiders
-- roll over the round's time, the lines go to the own chat with "[Probe]", the own roll is drawn here, the
-- hand-out only says who would have got it. Nothing reaches the raid chat or the addon channel, no award,
-- rule, saved round or round list (ns.RoundsOf) sees it; the three cases come in turn; a real round goes first.
STUB.roster = { { name = "Vuloo", class = "PRIEST" }, { name = "Fraktur", class = "SHAMAN" } }
STUB.fire("PLAYER_ENTERING_WORLD"); STUB.tick(2)
local link = STUB.item(32235, "Cursed Vision of Sargeras", 4)
local rolled = 0
RandomRoll = function() rolled = rolled + 1 end
local function has(t, part) return type(t) == "string" and t:find(part, 1, true) ~= nil end
local function said(part)
    for _, m in ipairs(STUB.messages) do
        if has(m, part) then return m end
    end
    return nil
end
local chatBefore = #STUB.chat
-- the round's messages (WS start, WE end, WA answer, WF full bags); a version hello may go on its own
local function roundMsgs()
    local n = 0
    for _, m in ipairs(STUB.addon) do
        if type(m.text) == "string" and m.text:match("^%dW[SEAF]") then n = n + 1 end
    end
    return n
end

---------------------------------------------------------------------------
-- case 1: a plain round, Kaelen wins with full bags
---------------------------------------------------------------------------
local r = NS.StartPracticeRoll(link)
assert(r and r.practice == 1 and NS.CurrentRoll() == r, "the practice round runs")
assert(said("Fall 1 von 3"), "the case is told")
assert(said("[Probe] Roll auf"), "the announcement goes to the own chat")
assert(#r.roster == 7 and r.roster[7] == STUB.player, "six practice raiders and the player")
assert(#NS.RoundsOf(32235) == 0, "no award, rule or dialog sees a practice round")
-- the own window: rolling draws the number here, no /roll
local win = NS._rollWindow.rounds()[1]
assert(win and win.practice and win.own, "the own roll window shows the round")
STUB.tick(1)
AmisiaRollWindow.rows[1].ms:Click()
assert(rolled == 0, "no /roll in a practice round")
assert(r.rolls[STUB.player] and r.rolls[STUB.player].kind == "MS", "the own roll is in the round")
STUB.tick(25)
assert(r.done, "the round ended after its time")
assert(r.rolls["Kaelen Dorn"] and r.rolls["Brenna Hain"] and r.rolls["Ilsa Wind"] and r.rolls["Torvald Stein"], "four rolled")
assert(not r.rolls["Mira Feld"] and r.passed["Mira Feld"], "Mira passed")
assert(not r.rolls["Odo Fels"], "Odo never answered")
assert(said("[Probe] Stopp!"), "the result goes to the own chat")
assert(#STUB.chat == chatBefore, "nothing in the raid chat")
assert(roundMsgs() == 0, "nothing on the addon channel")
assert(has(NS.RollWindowTally(r), "passt: 1") and has(NS.RollWindowTally(r), "ohne Antwort: 1"), NS.RollWindowTally(r))
-- the winner (Kaelen 90-99, unless the player's own roll beat him) and the practice hand-out
NS.ShowRollFrame()
assert(has(NS.RollFrame.header:GetText(), "Probe: "), NS.RollFrame.header:GetText())
local winner = r.winner
assert(winner, "a winner")
-- the winner's name shows whole in the top right corner (it was cut off at "Gewinner: Ka...")
local tm = NS.RollFrame.timer
assert(has(tm:GetText(), winner), tostring(tm:GetText()))
assert(tm:GetStringWidth() <= tm:GetWidth(), ("%s: %d > %d"):format(tm:GetText(), tm:GetStringWidth(), tm:GetWidth()))
assert(has(NS.RollFrame.upLine:GetText() or "", "In der Probe wird niemand gefragt") or not NS.RollFrame.upLine:IsShown())
-- the entry row's names are the practice raiders
local names = {}
for _, v in ipairs(NS.RollFrame.namePick.values) do names[#names + 1] = v.value end
assert(#names == 7 and table.concat(names, ","):find("Kaelen Dorn", 1, true), table.concat(names, ","))
local before = #(NS.Active() and NS.Active().awards or {})
StaticPopupDialogs["AMISIA_GIVE_PRACTICE"].OnAccept(nil, { name = winner, item = r.item, link = r.link })
assert(said("wäre an " .. winner .. " gegangen"), "the hand-out is only told")
assert(#(NS.Active() and NS.Active().awards or {}) == before, "nothing recorded")
-- no save of a practice round
STUB.fire("PLAYER_LOGOUT")
assert(AmisiaDB.rollSave == nil, "a practice round is never saved")

---------------------------------------------------------------------------
-- case 2: a tie, then the tie-break of the practice raiders
---------------------------------------------------------------------------
local r2 = NS.StartPracticeRoll(link)
assert(r2.practice == 2 and said("Fall 2 von 3"))
STUB.tick(25)
assert(r2.done and r2.tie and #r2.tie == 2, "a tie of two")
assert(NS.RerollTie())
local tb = NS.CurrentRoll()
assert(tb.practice and tb.only and tb ~= r2, "the tie-break is a practice round too")
STUB.tick(12)
assert(tb.done and tb.winner and not tb.tie, "the tie-break decides")
assert(#STUB.chat == chatBefore and roundMsgs() == 0, "still nothing sent")

---------------------------------------------------------------------------
-- case 3: the reservation goes first
---------------------------------------------------------------------------
local r3 = NS.StartPracticeRoll(link)
assert(r3.practice == 3 and r3.reserved[1] == "Brenna Hain")
STUB.tick(25)
assert(r3.winner == "Brenna Hain", "the reservation wins: " .. tostring(r3.winner))

---------------------------------------------------------------------------
-- a real round goes first; the practice waits for it
---------------------------------------------------------------------------
assert(NS.StartRoll(link, 20))
assert(NS.StartPracticeRoll(link) == nil and said("Eine echte Runde läuft"), "no practice during a real round")
assert(not NS.CurrentRoll().practice)
NS.StopRoll()
-- the command
assert(NS.StartPracticeRoll("") ~= nil, "without an item: the best equipped one, else the hearthstone")
