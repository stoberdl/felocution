-- Felocution autocorrect. Runs before the cat puns, so they see real words.
--
-- A word is left alone if it is in the dictionary (Dictionary.lua: 30,000
-- common English words, game and chat terms, and anything you /meow learn).
-- Otherwise:
--   1. a known misspelling is fixed outright (teh, recieve, dont -> don't);
--   2. else the closest dictionary word wins, measured in typing mistakes:
--      a wrong key next to the right one, a doubled or dropped letter, or two
--      letters swapped count as half or most of a mistake; anything else as
--      one. Ties go to the more common word. Long words may be further off
--      than short ones, because there is more of them to recognise.
-- Words with digits, very short words, ALL-CAPS abbreviations and names
-- typed with a capital mid-sentence are never touched.
local _, F = ...

local RANK, BUCKET, LEN, RARE, NAMES = {}, {}, {}, {}, {}
local nameCount = 0
local ready = false

local function addWord(w, rank)
  if RANK[w] then return end
  RANK[w] = rank
  local b = BUCKET[w:sub(1, 1)]
  if not b then b = {}; BUCKET[w:sub(1, 1)] = b end
  b[#b + 1] = w
  LEN[w] = #w
end

function F.LoadDictionary(learned)
  if ready then return end
  local n = 0
  for w in F.DICT:gmatch("%S+") do n = n + 1; addWord(w, n) end
  -- Game and chat words rank as very common: in WoW chat "healr" is a healer.
  for w in F.DICT_EXTRA:gmatch("%S+") do addWord(w, 100); if RANK[w] > 100 then RANK[w] = 100 end end
  for k in pairs(F.PUNS or {}) do addWord(k, 2000) end
  for w in (F.DICT_RARE or ""):gmatch("%S+") do if not RANK[w] then RARE[w] = true end end
  for w in pairs(learned or {}) do addWord(w, 500) end
  F.DICT, F.DICT_EXTRA, F.DICT_RARE = nil, nil, nil                -- the tables hold them now
  ready = true
end
function F.Learn(w) w = w:lower(); if not RANK[w] then addWord(w, 500) end end
function F.Known(w) return RANK[w:lower()] ~= nil end

-- Names seen in the game: the group, the target, the guild, whoever just spoke.
-- They are never corrected or punned, whatever the case they are typed in. Kept
-- apart from the dictionary so a typo is never "corrected" into someone's name.
function F.AddName(name)
  if nameCount > 8000 then NAMES, nameCount = {}, 0 end
  for w in name:gmatch("[^%s%-]+") do
    w = w:lower()
    if #w >= 3 and not NAMES[w] then NAMES[w] = true; nameCount = nameCount + 1 end
  end
end
function F.IsName(w) return NAMES[w:lower()] == true end

-- Typed that way on purpose: hahaha, lolol, nooo, sooo, pleaseee. A run of three
-- or more of a letter is a stretch if the word underneath it is real.
local function isLaugh(w)
  return w:gsub("h[aeiou]", ""):gsub("^h$", "") == "" or w:gsub("lo", ""):gsub("^l$", "") == ""
      or w:match("^lmf?a+o+$") ~= nil or w:match("^b?w?a+h+a+[ha]*$") ~= nil
end
local function collapse(w, keep)
  local out, last, run = {}, nil, 0
  for i = 1, #w do
    local c = w:sub(i, i)
    if c == last then run = run + 1 else last, run = c, 1 end
    if run <= keep then out[#out + 1] = c end
  end
  return table.concat(out)
end
local function isStretched(w)
  if not w:find("(%a)%1%1") then return false end
  for keep = 1, 2 do
    local base = collapse(w, keep)
    if RANK[base] or RARE[base] or F.FIXES[base] then return true end
  end
  return false
end

-- A known word with an ending added: flasks, kited, sheeped, gemmed, ganking.
local ENDINGS = { "'s", "'d", "s", "es", "ed", "d", "ing", "er", "ers", "ly", "y" }
local function knownStem(w)
  for _, e in ipairs(ENDINGS) do
    if #w > #e + 2 and w:sub(-#e) == e then
      local stem = w:sub(1, -#e - 1)
      -- "d" only follows an e (kite -> kited), and a plain s never doubles
      -- one (so diedd and bagss are typos, not words)
      local ok = not ((e == "d" and stem:sub(-1) ~= "e") or (e == "s" and stem:sub(-1) == "s"))
      if ok then
        -- A rare stem only counts for a plain plural: preet + y is not a word.
        local plural = (e == "s" or e == "es" or e == "'s" or e == "'d")
        if RANK[stem] or (plural and RARE[stem]) or RANK[stem .. "e"] then return true end
        -- doubled consonant before the ending: gemmed -> gem, sapped -> sap
        if #stem > 2 and stem:byte(-1) == stem:byte(-2) and RANK[stem:sub(1, -2)] then return true end
      end
    end
  end
  return false
end

-- ------------------------------------------------------- keyboard distance
local ROWS = { "qwertyuiop", "asdfghjkl", "zxcvbnm" }
local POS = {}
for r, row in ipairs(ROWS) do for c = 1, #row do POS[row:byte(c)] = { r, c + (r - 1) * 0.5 } end end
local NEAR = {}
local function near(a, b)
  local k = a * 256 + b
  local v = NEAR[k]
  if v == nil then
    local p, q = POS[a], POS[b]
    v = p and q and math.abs(p[1] - q[1]) <= 1 and math.abs(p[2] - q[2]) <= 1.01 or false
    NEAR[k] = v
  end
  return v
end

-- Weighted Damerau-Levenshtein, giving up once every path is over max.
local function cost(a, b, max)
  local la, lb = #a, #b
  if math.abs(la - lb) > max * 2 then return max + 1 end
  local prev2, prev = nil, {}
  prev[0] = 0
  for j = 1, lb do
    -- a doubled letter typed once costs half
    prev[j] = prev[j - 1] + ((j > 1 and b:byte(j) == b:byte(j - 1)) and 0.4 or 0.8)
  end
  for i = 1, la do
    local ai = a:byte(i)
    local cur = { [0] = prev[0] + ((i > 1 and ai == a:byte(i - 1)) and 0.4 or 1) }
    local best = cur[0]
    for j = 1, lb do
      local bj = b:byte(j)
      local sub = (ai == bj) and 0 or (near(ai, bj) and 0.6 or 1)
      -- An extra key (typed letter not in the word) costs 1, or 0.4 if it
      -- only doubled a letter; a missed key is the commonest slip, 0.8, or
      -- 0.4 if the missed one was half of a double.
      local del = (i > 1 and ai == a:byte(i - 1)) and 0.4 or 1
      local ins = (j > 1 and bj == b:byte(j - 1)) and 0.4 or 0.8
      local v = prev[j - 1] + sub
      if prev[j] + del < v then v = prev[j] + del end
      if cur[j - 1] + ins < v then v = cur[j - 1] + ins end
      if prev2 and i > 1 and j > 1 and ai == b:byte(j - 1) and a:byte(i - 1) == bj then
        local t = prev2[j - 2] + 0.7
        if t < v then v = t end
      end
      cur[j] = v
      if v < best then best = v end
    end
    if best > max then return max + 1 end
    prev2, prev = prev, cur
  end
  return prev[lb]
end
F.TypoCost = cost

local CACHE = {}
-- Tight on purpose. A word left as typed is a small miss; a real word or name
-- turned into a different one (mirelle -> middle, tonite -> finite) is not.
local function budget(n) return n <= 3 and 1 or n <= 5 and 1.2 or n <= 8 and 1.4 or 2.4 end

-- The best dictionary word for a lowercase typo, or nil.
local function suggest(w, limit)
  local hit = CACHE[w]
  if hit ~= nil then return hit or nil end
  local max = limit or budget(#w)
  local bestW, bestS = nil, math.huge
  local first = w:byte(1)
  local function scan(bucket, penalty)
    if not bucket then return end
    for i = 1, #bucket do
      local cand = bucket[i]
      local lc = LEN[cand]
      if lc >= #w - 2 and lc <= #w + 2 and lc > 2 then
        local d = cost(w, cand, max)
        if d <= max then
          -- Frequency breaks near-ties: log10(rank) / 6 runs from 0 for the
          -- commonest word to 0.75 for the 30,000th.
          local s = d + penalty + math.log10(RANK[cand]) / 6
          if s < bestS then bestS, bestW = s, cand end
        end
      end
    end
  end
  scan(BUCKET[string.char(first)], 0)
  -- The first letter is rarely the typo. Only when nothing close starts with
  -- it, try words starting with a neighbouring key.
  if bestS > 1.6 then
    for c = 97, 122 do
      if c ~= first and near(first, c) then scan(BUCKET[string.char(c)], 0.6) end
    end
  end
  CACHE[w] = bestW or false
  return bestW
end

local function matchCase(src, out)
  if #src > 1 and src == src:upper() then return out:upper() end
  if src:sub(1, 1):match("%u") then return out:sub(1, 1):upper() .. out:sub(2) end
  return out
end

-- Correct one word as typed. midSentence: a capital here means a name.
local function leave(w)
  local h = 5381
  for i = 1, #w do h = (h * 33 + w:byte(i)) % 4294967296 end
  return F.LEAVE and F.LEAVE[h]
end

function F.CorrectWord(word, midSentence)
  if not ready then F.LoadDictionary() end
  local lower = word:lower()
  if #word > 18 or word:find("[\128-\255]") then return word end   -- keysmash, accented names
  if NAMES[lower] then return word end
  -- Two and three letter words are too alike to guess at; only the known
  -- typos list fixes them (teh, ned, kil).
  if #word <= 3 and not F.FIXES[lower] then return word end
  local fix = F.FIXES[lower]
  if fix then
    -- I'm, I'll and I'd keep their capital I whatever the case typed
    if fix:sub(1, 2) == "I'" then return fix end
    return matchCase(word, fix)
  end
  if RANK[lower] then return word end
  if isLaugh(lower) or isStretched(lower) then return word end
  if #word <= 5 and word == word:upper() then return word end      -- LFG, ZG, BRD
  if midSentence and word:sub(1, 1):match("%u") then return word end -- a name
  if leave(lower) then return word end
  if knownStem(lower) then return word end
  -- A rarer real word is left exactly as typed. Even "one slip from a common
  -- word" wrecked real words in testing (brutish -> british, froth -> forth).
  if RARE[lower] then return word end
  local s = suggest(lower)
  return s and matchCase(word, s) or word
end

-- Correct a whole message; links and icons must already be protected.
function F.Correct(text)
  return (text:gsub("()([%a\128-\255][%a'\128-\255]*)()", function(s, w, e)
    local before = text:sub(1, s - 1)
    local mid = not before:match("^%s*$") and not before:match("[%.!%?]%s*$")
    return F.CorrectWord(w, mid)
  end))
end
