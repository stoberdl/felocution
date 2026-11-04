-- Felocution: speak as an elegant cat.
--
-- What you type in the chosen channels is rewritten on the way out, in four
-- passes:
--   1. autocorrect (Correct.lua): typos become the words you meant;
--   2. phrases (Words.lua F.PHRASES): "of course" -> "of claws";
--   3. words (F.PUNS, F.FRAGMENTS): "perfect" -> "purrfect";
--   4. now and then a flourish at the start or end (*slow blink*).
-- Only part of each message changes, picked at random, so it reads as a cat
-- with a vocabulary rather than one joke on repeat.
--
-- Nothing is needed on the other end: everyone sees the cat.
--
-- Girly mode adds a pass on top: the same cat, typed by a bubbly girl.
--
-- Rules that keep this safe on Forever (Midnight's addon limits apply there):
--   * It only ever edits a message you just sent with Enter, through the hook
--     Blizzard provides for that. It never sends anything by itself.
--   * In combat or chat lockdown it does nothing, so the message goes out as
--     typed. Editing it there gets the whole message blocked.
local _, F = ...

local DEFAULTS = {
  enabled   = true,
  catOnly   = false,   -- only while in Cat Form
  level     = 0.45,    -- chance each known word turns into a pun
  flair     = 0.25,    -- chance of an opening or closing flourish
  girly     = false,   -- girly mode
  button    = { angle = 215, hide = false },   -- the minimap button
  fix       = true,    -- autocorrect messages that get the cat treatment
  fixAll    = false,   -- ...and autocorrect every other channel too
  learned   = {},      -- words /meow learn added to the dictionary
  channels  = { SAY = true, YELL = false, PARTY = true, RAID = false, GUILD = false,
                WHISPER = false, EMOTE = false, INSTANCE_CHAT = false, CHANNEL = false },
}
local LEVELS = { light = 0.25, medium = 0.45, full = 0.8 }
local RAW_PREFIX = "!!"            -- start a message with !! to send it untouched
local MAX = 255                    -- the game's chat limit, not counting link codes
local GIRLY_SWAP_RATE = 0.6        -- chance a girly word gets its girly spelling
local GIRLY_SWAP_MAX = 3           -- most girly word swaps in one message
local AD_WORDS = { lfm = true, lfg = true, lf = true, wts = true, wtb = true, wtt = true,
                   lf1m = true, lf2m = true, lf3m = true, lf4m = true }  -- needs to stay readable

local db
local rand = math.random

-- ------------------------------------------------------------- converting
local function pick(list, avoid)
  if #list == 1 then return list[1] end
  for _ = 1, 4 do
    local c = list[rand(#list)]
    if c ~= avoid then return c end
  end
  return list[1]
end

local function matchCase(src, out)
  if #src > 1 and src == src:upper() and src ~= src:lower() then return out:upper() end
  if src:sub(1, 1):match("%u") then return out:sub(1, 1):upper() .. out:sub(2) end
  return out
end

local function lookup(lower)
  return F.PUNS[lower] or (F.ALIASES[lower] and F.PUNS[F.ALIASES[lower]])
end
F.Lookup = lookup

-- Whether a choice reads right here. "$..." choices are for the end of a
-- sentence only. So is the word plus a tag ("sorry, mew", "gg, well hunted"):
-- mid-sentence the tag would cut the sentence in two. A lead-in ("mrrp, hi")
-- fits anywhere.
local TAGS = { mew = true, purr = true, mrrp = true, kitten = true, grooming = true }
-- "mrrp, ok" only opens a sentence: "is that mrrp, ok?" is nothing.
local curMid = false
local function fits(choice, word, atEnd)
  if choice:sub(1, 1) == "$" then return atEnd end
  local c = choice:lower()
  if curMid and c:sub(1, 5) == "mrrp," then return false end
  if atEnd then return true end
  local last = c:match(",%s*(%a+)$")
  return not (last and TAGS[last]) and c:sub(1, #word + 1) ~= word:lower() .. ","
end
-- What this message has already said, so one message never says "catnap"
-- or ", mew" twice ("invite mew pls, mew"). Reset by F.Convert.
local used = {}
local function seen(plain)
  local l = plain:lower()
  if used[l] then return true end
  for k in pairs(used) do
    if l:find(k, 1, true) or k:find(l, 1, true) then return true end
  end
  local tag = l:match(",%s*(%a+)$")
  return tag and used["," .. tag] or false
end
local function remember(plain)
  local l = plain:lower()
  used[l] = true
  for w in l:gmatch("%a+") do if TAGS[w] or w == "catnap" or w == "purrks" then used[w] = true end end
  local tag = l:match(",%s*(%a+)$"); if tag then used["," .. tag] = true end
end
local function choose(list, word, atEnd, mustChange)
  local ok = {}
  for _, c in ipairs(list) do
    local plain = c:gsub("^%$", "")
    if fits(c, word, atEnd) and not (mustChange and plain:lower() == word:lower())
       and (plain:lower() == word:lower() or not seen(plain)) then ok[#ok + 1] = plain end
  end
  if #ok == 0 then return nil end
  local out = pick(ok)
  if out:lower() ~= word:lower() then remember(out) end
  return matchCase(word, out)
end

-- A capital mid-sentence is a name or a place, and F.IsName covers names typed
-- in lowercase. Neither gets a pun: "Purrcival" is nobody.
local function leaveAlone(word, mid)
  if word:find("[\128-\255]") or (F.IsName and F.IsName(word)) then return true end
  return mid and word:sub(1, 1):match("%u") ~= nil
end

local girlyOn, girlySwaps = false, 0
local function convertWord(word, level, atEnd, mid)
  if leaveAlone(word, mid) then return word end
  curMid = mid
  local lower = word:lower()
  if girlyOn and girlySwaps < GIRLY_SWAP_MAX then
    local gl = F.GIRLY.WORDS[lower] or (F.ALIASES[lower] and F.GIRLY.WORDS[F.ALIASES[lower]])
    if gl and rand() < GIRLY_SWAP_RATE then
      local out = choose(gl, word, atEnd, true)
      if out then girlySwaps = girlySwaps + 1; return out end
    end
  end
  local list = lookup(lower)
  if list then
    if rand() < level then return choose(list, word, atEnd) or word end
    return word
  end
  -- Pieces of longer words, at a lower rate so they stay a surprise.
  -- Only on real words, so a name nobody has met yet stays as typed.
  if #word >= 6 and rand() < level * 0.5 and (not F.Known or F.Known(lower)) then
    for _, fr in ipairs(F.FRAGMENTS) do
      local out, n = lower:gsub(fr[1], fr[2], 1)
      if n > 0 then return matchCase(word, out) end
    end
  end
  return word
end

-- Whether the sentence ends at position e: the end of the message, or . ! ?
-- (A comma is not enough: "pls, mew, I'm at the stone" reads badly.)
local function endsAt(text, e)
  local rest = text:sub(e)
  return rest:match("^%s*$") ~= nil or rest:match("^%s*[%.!%?]") ~= nil
end

-- Whether position s starts a sentence.
local function startsSentence(text, s)
  local before = text:sub(1, s - 1)
  return before:match("^%s*$") ~= nil or before:match("[%.!%?]%s*$") ~= nil
end

-- Run fn(word, atEnd, mid) over every word. Accented bytes stay with their word.
local function eachWord(text, fn)
  return (text:gsub("()([%a\128-\255][%a'\128-\255]*)()", function(s, w, e)
    return fn(w, endsAt(text, e), not startsSentence(text, s))
  end))
end

-- Links, icons and colour codes are lifted out first and put back after, so
-- an item link or {star} never gets corrected or punned into something broken.
-- Phrase puns are stored the same way, so the word pass leaves them alone.
-- "|c[^|]*" covers both colour forms: |cffa335ee and the newer |cnIQ4: on Forever.
local PROTECT = { "|c[^|]*|H.-|h.-|h|r", "|H.-|h.-|h", "|T.-|t", "|A.-|a", "{.-}",
                  "%[.-%]", "%a+://%S+" }
local function protect(text, kept)
  for _, pat in ipairs(PROTECT) do
    text = text:gsub(pat, function(s) kept[#kept + 1] = s; return "\001" .. #kept .. "\002" end)
  end
  return text
end
local function restore(text, kept)
  return (text:gsub("\001(%d+)\002", function(i) return kept[tonumber(i)] end))
end

-- What counts against the 255 limit: what shows, not the codes inside a link.
local function visibleLength(text)
  return #(text:gsub("|c[^|]*", ""):gsub("|H.-|h", ""):gsub("|h", ""):gsub("|r", ""))
end

-- Phrase pass. Longest phrases first so "thanks a lot" beats "thanks".
local COMPILED = {}
local function compile(source)
  local out = COMPILED[source]
  if out then return out end
  out = {}
  for _, p in ipairs(source) do
    local pat = p[1]:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub(" ", "%%s+")
    out[#out + 1] = { pat = "%f[%w']" .. pat .. "%f[^%w']", len = #p[1], list = p[2] }
  end
  table.sort(out, function(a, b) return a.len > b.len end)
  COMPILED[source] = out
  return out
end

-- Girly mode types "i" and starts sentences in lowercase.
local function softCase(s)
  s = s:gsub("%f[%a]I%f[^%a]", "i")
  return (s:gsub("^%u%l", function(c) return c:lower() end))
end

local function phrasePass(text, kept, chance, changed, source)
  curMid = false
  for _, p in ipairs(compile(source or F.PHRASES)) do
    local from = 1
    while true do
      local s, e = text:lower():find(p.pat, from)
      if not s then break end
      local orig = text:sub(s, e)
      local out = (rand() < chance) and choose(p.list, orig, endsAt(text, e + 1)) or nil
      if out then
        if girlyOn then out = softCase(out) end
        kept[#kept + 1] = out
        local mark = "\001" .. #kept .. "\002"
        text = text:sub(1, s - 1) .. mark .. text:sub(e + 1)
        from = s + #mark
        changed.any = true
      else
        from = e + 1
      end
    end
  end
  return text
end

-- The girly pass, run on the finished words (links and phrases are lifted out).
-- Lowercase starts, no full stop at the end, sometimes a tilde or an extra "!".
-- ALL-CAPS words and names keep their capitals.
local function girlyStyle(text, emote)
  text = eachWord(text, function(w, _, mid)
    if w == "I" or w:match("^I'") then return "i" .. w:sub(2) end
    if #w > 1 and w == w:upper() then return w end
    if mid or leaveAlone(w, false) then return w end
    return w:sub(1, 1):lower() .. w:sub(2)
  end)
  if emote then return text end
  text = text:gsub("^(.-[^%.])%.%s*$", "%1")
  if text:match("[^!]!%s*$") and rand() < 0.4 then return text .. "!" end
  if text:match("%a%s*$") and rand() < 0.35 then return text .. "~" end
  return text
end

local lastOpen, lastClose

-- Autocorrect only (for channels that are not cat speak, with fixAll on).
function F.CorrectMessage(msg)
  if not (F.Correct and F.FIXES) then return msg end
  local kept = {}
  local out = restore(F.Correct(protect(msg, kept)), kept)
  return (visibleLength(out) <= MAX) and out or msg
end

function F.Convert(msg, opts)
  opts = opts or {}
  local level = opts.level or (db and db.level) or DEFAULTS.level
  local flair = opts.flair or (db and db.flair) or DEFAULTS.flair
  local fix = opts.fix; if fix == nil then fix = not db or db.fix end
  if opts.girly ~= nil then girlyOn = opts.girly else girlyOn = (db and db.girly) or false end
  girlySwaps = 0

  -- A group or trade ad has to stay readable: autocorrect only.
  local first = msg:match("^%s*(%S+)")
  if first and AD_WORDS[first:lower()] then
    return fix and F.CorrectMessage(msg) or msg
  end

  used = {}
  local kept = {}
  local text = protect(msg, kept)
  if fix and F.Correct then text = F.Correct(text) end
  local base = text

  local changed = { any = false }
  if girlyOn then text = phrasePass(text, kept, 0.7, changed, F.GIRLY.PHRASES) end
  text = phrasePass(text, kept, math.min(1, level * 1.6), changed)
  local out = eachWord(text, function(w, atEnd, mid) return convertWord(w, level, atEnd, mid) end)

  -- Every message gets at least a little cat: if the dice changed nothing,
  -- pun one known word, chosen at random (a phrase counts as a change).
  if out == text and not changed.any and level > 0 then
    local strong, weak = 0, 0
    eachWord(text, function(w, _, mid)
      local l = w:lower()
      if lookup(l) and not leaveAlone(w, mid) then
        if F.WEAK[l] then weak = weak + 1 else strong = strong + 1 end
      end
      return w
    end)
    local useWeak = strong == 0
    local known = useWeak and weak or strong
    if known > 0 then
      local target, i = rand(known), 0
      out = eachWord(text, function(w, atEnd, mid)
        local l = w:lower()
        if not lookup(l) or leaveAlone(w, mid) or ((F.WEAK[l] or false) ~= useWeak) then return w end
        i = i + 1
        if i ~= target then return w end
        curMid = mid
        return choose(lookup(l), w, atEnd, true) or w
      end)
    end
  end

  if girlyOn then out = girlyStyle(out, opts.emote) end

  if not opts.emote then
    local openers = girlyOn and F.GIRLY.OPENERS or F.OPENERS
    local closers = girlyOn and F.GIRLY.CLOSERS or F.CLOSERS
    if rand() < flair * 0.5 then
      lastOpen = pick(openers, lastOpen); out = lastOpen .. " " .. out
    end
    if rand() < flair then
      lastClose = pick(closers, lastClose); out = out .. " " .. lastClose
    end
  end

  out = restore(restore(out, kept), kept)     -- twice: a phrase may hold a link
  if visibleLength(out) > MAX then
    -- Too long with the extras: try once without flourishes, else send it
    -- corrected but otherwise as typed.
    if opts.retry then return restore(base, kept) end
    local plain = F.Convert(msg, { level = level, flair = 0, emote = true, retry = true, fix = fix, girly = girlyOn })
    return (visibleLength(plain) <= MAX) and plain or msg
  end
  return out
end

-- ----------------------------------------------------------------- in game
if not CreateFrame then return end      -- loaded outside WoW (tests)

local CAT_FORM_SPELL = 768
local function inCatForm()
  if GetShapeshiftFormID then return GetShapeshiftFormID() == 1 end     -- CAT_FORM
  if GetNumShapeshiftForms and GetShapeshiftFormInfo then
    for i = 1, GetNumShapeshiftForms() do
      local _, active, _, spellID = GetShapeshiftFormInfo(i)
      if active and spellID == CAT_FORM_SPELL then return true end
    end
  end
  return false
end

local function isSecret(v) return issecretvalue and issecretvalue(v) end

local function inLockdown()
  if InCombatLockdown and InCombatLockdown() then return true end
  return C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() or false
end

local function shouldConvert(msg, chatType)
  if not db.channels[chatType or "SAY"] then return false end
  if db.catOnly and not inCatForm() then return false end
  return true
end

-- What we last produced. Pressing Up recalls a sent message from history, and it
-- must not get catted a second time when it is sent again.
local produced, producedOrder = {}, {}
local function rememberProduced(text)
  produced[text] = true
  producedOrder[#producedOrder + 1] = text
  if #producedOrder > 40 then produced[table.remove(producedOrder, 1)] = nil end
end

-- Blizzard's own hook, called after Enter and just before the text is read for
-- sending ("for user addons to perform any final edits", in their source). The
-- old way, replacing SendChatMessage, taints the chat system on this client.
local function rewrite(editBox)
  local msg = editBox:GetText()
  if type(msg) ~= "string" or msg == "" or isSecret(msg) then return end
  if msg:sub(1, 1) == "/" or produced[msg] then return end
  if inLockdown() then return end         -- send it as typed: an edit here blocks it

  local out = msg
  if msg:sub(1, #RAW_PREFIX) == RAW_PREFIX then
    out = msg:sub(#RAW_PREFIX + 1)
  elseif db.enabled then
    local chatType = editBox:GetChatType()
    if shouldConvert(msg, chatType) then
      out = F.Convert(msg, { emote = (chatType == "EMOTE") })
      rememberProduced(out)
    elseif db.fix and db.fixAll then
      out = F.CorrectMessage(msg)
    end
  end
  if out ~= msg and out ~= "" then editBox:SetText(out) end
end

if EventRegistry and EventRegistry.RegisterCallback then
  -- Any bug in here must only ever mean the message goes out as typed.
  EventRegistry:RegisterCallback("ChatFrame.OnEditBoxPreSendText", function(_, editBox)
    if db then pcall(rewrite, editBox) end
  end, F)
end

local function say(s) print("|cffffb35cFelocution|r: " .. s) end

local function status()
  local on = {}
  for k, v in pairs(db.channels) do if v then on[#on + 1] = k:lower() end end
  table.sort(on)
  say(("%s · %s · %d%% puns · %d%% flourishes · %s · autocorrect %s · channels: %s"):format(
    db.enabled and "|cff7ee49aon|r" or "|cffff8a7aoff|r",
    db.girly and "|cffff9ad5girly|r" or "not girly",
    db.level * 100, db.flair * 100,
    db.catOnly and "Cat Form only" or "any form",
    not db.fix and "off" or db.fixAll and "everywhere" or "on",
    #on > 0 and table.concat(on, ", ") or "none"))
end

function F.GetDB() return db end
function F.ToggleEnabled()
  db.enabled = not db.enabled; status()
  if F.RefreshButton then F.RefreshButton() end
end
function F.ToggleGirly()
  db.girly = not db.girly; status()
  if F.RefreshButton then F.RefreshButton() end
end

SLASH_FELOCUTION1, SLASH_FELOCUTION2 = "/meow", "/felo"
SlashCmdList.FELOCUTION = function(input)
  local cmd, rest = (input or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = cmd:lower()
  if cmd == "" or cmd == "toggle" then
    F.ToggleEnabled()
  elseif cmd == "on" or cmd == "off" then
    db.enabled = (cmd == "on"); status()
    if F.RefreshButton then F.RefreshButton() end
  elseif cmd == "girly" then
    F.ToggleGirly()
  elseif cmd == "button" then
    say(F.ToggleButton() and "minimap button shown" or "minimap button hidden (/meow button brings it back)")
  elseif cmd == "test" then
    if rest == "" then rest = "helo partnr, of course we can do thsi quest, its perfct" end
    for _ = 1, 3 do say(F.Convert(rest)) end
  elseif cmd == "fixtest" then
    say(F.CorrectMessage(rest))
  elseif cmd == "level" then
    local v = LEVELS[rest:lower()] or (tonumber(rest) and tonumber(rest) / 100)
    if v then db.level = math.max(0, math.min(1, v)) end
    status()
  elseif cmd == "flair" then
    local v = tonumber(rest)
    if v then db.flair = math.max(0, math.min(1, v / 100)) end
    status()
  elseif cmd == "form" then
    db.catOnly = not db.catOnly; status()
  elseif cmd == "fix" then
    db.fix = not db.fix; status()
  elseif cmd == "fixall" then
    db.fixAll = not db.fixAll; if db.fixAll then db.fix = true end; status()
  elseif cmd == "learn" and rest ~= "" then
    for w in rest:gmatch("[%a']+") do db.learned[w:lower()] = true; F.Learn(w) end
    say("learned: " .. rest .. " (autocorrect leaves it alone now)")
  elseif cmd == "chan" or cmd == "channel" then
    local k = rest:upper()
    if k == "INSTANCE" then k = "INSTANCE_CHAT" end
    if db.channels[k] ~= nil then db.channels[k] = not db.channels[k] end
    status()
  elseif cmd == "status" then
    status()
  else
    say("/meow  on|off · girly · button · test <text> · fixtest <text> · level light|medium|full|0-100 · flair 0-100 · form · chan <name> · status")
    say("Autocorrect: /meow fix (on/off) · /meow fixall (every channel) · /meow learn <word> (never correct it)")
    say("Start a message with !! to send it exactly as typed. In combat, messages go out as typed.")
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")

-- Learn the names around us so autocorrect and puns leave them alone. Forever
-- can hide names as secret values, so anything secret is skipped.
local function learnName(n)
  if type(n) == "string" and not isSecret(n) and n ~= "" then F.AddName(n) end
end
local function learnUnit(unit)
  if UnitName and UnitExists then
    local exists = UnitExists(unit)
    if not isSecret(exists) and exists then learnName((UnitName(unit))) end
  end
end
local function learnGroup()
  learnUnit("player"); learnUnit("target")
  for i = 1, 4 do learnUnit("party" .. i) end
  if GetNumGroupMembers and IsInRaid and IsInRaid() then
    for i = 1, GetNumGroupMembers() do learnUnit("raid" .. i) end
  end
end
local lastGuildScan = 0
local function learnGuild()
  if not (GetNumGuildMembers and GetGuildRosterInfo and GetTime) then return end
  if GetTime() - lastGuildScan < 60 then return end
  lastGuildScan = GetTime()
  for i = 1, GetNumGuildMembers() do learnName((GetGuildRosterInfo(i))) end
end
local SPEECH = { "SAY", "YELL", "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "GUILD", "OFFICER",
                 "WHISPER", "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER", "CHANNEL" }
local SPEECH_EVENT = {}
for _, k in ipairs(SPEECH) do SPEECH_EVENT["CHAT_MSG_" .. k] = true end

ev:SetScript("OnEvent", function(self, event, name, sender)
  if SPEECH_EVENT[event] then
    pcall(learnName, sender)
  elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_TARGET_CHANGED" then
    pcall(learnGroup)
  elseif event == "GUILD_ROSTER_UPDATE" then
    pcall(learnGuild)
  elseif event == "ADDON_LOADED" then
    if name ~= "Felocution" then return end
    FelocutionDB = FelocutionDB or {}
    db = FelocutionDB
    for k, v in pairs(DEFAULTS) do
      if db[k] == nil then
        if type(v) == "table" then db[k] = {}; for a, b in pairs(v) do db[k][a] = b end
        else db[k] = v end
      end
    end
    for a, b in pairs(DEFAULTS.channels) do if db.channels[a] == nil then db.channels[a] = b end end
    if db.button.angle == nil then db.button.angle = DEFAULTS.button.angle end
    self:UnregisterEvent("ADDON_LOADED")
  elseif event == "PLAYER_LOGIN" then
    -- Built once, about a quarter of a second, behind the loading screen.
    if F.LoadDictionary then F.LoadDictionary(db and db.learned) end
    if F.BuildButton then F.BuildButton() end
    pcall(learnGroup)
    self:UnregisterEvent("PLAYER_LOGIN")
    self:RegisterEvent("GROUP_ROSTER_UPDATE")
    self:RegisterEvent("PLAYER_TARGET_CHANGED")
    self:RegisterEvent("GUILD_ROSTER_UPDATE")
    for e in pairs(SPEECH_EVENT) do self:RegisterEvent(e) end
  end
end)
