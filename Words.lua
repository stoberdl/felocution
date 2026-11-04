-- Felocution word lists. Edit freely.
--
-- The rule for every entry: the cat version must still say the same thing.
-- Either it sounds like the word (perfect -> purrfect, now -> meow) or it is
-- the cat's way of saying exactly that (died -> lost one of my nine lives).
-- Nothing that changes meaning (boss -> big cat, money -> catnip).
--
-- Each entry lists choices; one is drawn at random, so repeat a choice to make
-- it likelier. Keys are lowercase. A choice starting with $ is only used when
-- the word ends a sentence ("wait" -> "paws a moment" works for "wait!" but
-- not for "wait for me").
local _, F = ...

-- Whole phrases, tried before single words. Lowercase, plain words.
F.PHRASES = {
  { "right now",        { "right meow" } },
  { "for sure",         { "fur sure" } },
  { "for real",         { "fur real" } },
  { "of course",        { "of claws", "of claws", "of course, mew" } },
  { "you're kidding",   { "you're kitten" } },
  { "kidding me",       { "kitten me" } },
  { "just kidding",     { "just kitten" } },
  { "thank you",        { "thank mew", "thank you kindly, mew" } },
  { "thanks a lot",     { "many purrs", "thanks a lot, purr" } },
  { "no problem",       { "no purroblem", "no problem, mew" } },
  { "my pleasure",      { "my purrleasure" } },
  { "feeling good",     { "feline good" } },
  { "feeling great",    { "feline grrreat" } },
  { "feeling fine",     { "feline fine" } },
  { "hurry up",         { "furry up", "pounce to it" } },
  { "very sorry",       { "furry sorry" } },
  { "so sorry",         { "so furry sorry" } },
  { "what's new",       { "what's mew" } },
  { "any news",         { "any mews" } },
  { "good morning",     { "good mew-rning", "good morning, mew" } },
  { "good night",       { "good night, mew", "good night *curls up*" } },
  { "good game",        { "good game, well hunted" } },
  { "well played",      { "well pounced", "well played, mew" } },
  { "let's go",         { "let's prowl", "let's go, mew" } },
  { "come on",          { "come on, kitten" } },
  { "that's cool",      { "that's the cat's whiskers" } },
  { "i'm scared",       { "I'm a scaredy-cat" } },
  { "join us",          { "prowl with us" } },
  { "join you",         { "prowl with you" } },
  { "inv me",           { "inv mew" } },
  { "invite me",        { "invite mew" } },
  { "oh my god",        { "oh my cat", "oh my cod" } },
  { "oh my gosh",       { "oh my cat" } },
  { "omg",              { "oh my cat", "omcat" } },
  { "what the hell",    { "what the hiss" } },
  { "excuse me",        { "excuse mew", "purrdon me" } },
  { "pardon me",        { "purrdon me" } },
  { "how are you",      { "how are mew", "how are you, mew" } },
  { "let me know",      { "let mew know" } },
  { "on my way",        { "on my paws", "pawing over" } },
  { "i will be right back", { "I'll be back in a whisker" } },
  { "i'll be right back", { "I'll be back in a whisker" } },
  { "be right back",    { "be back in a whisker" } },
  { "one moment",       { "one meowment" } },
  { "one sec",          { "one meowment", "one whisker" } },
  { "in a moment",      { "in a meowment" } },
  { "at the moment",    { "at the meowment" } },
  { "what a mess",      { "what a cat-astrophe" } },
  { "not bad",          { "not bad at all, purr" } },
  { "no way",           { "*ears flatten* no way" } },
  { "too bad",          { "too bad, mew" } },
  { "i love it",        { "I love it *purrs*" } },
  { "i'm tired",        { "I need a catnap" } },
  { "i'm bored",        { "I'm bored... *bats at nothing*" } },
  { "i'm hungry",       { "I'm hungry... *eyes the fish*" } },
  { "piece of cake",    { "easy as a catnap" } },
  { "easy peasy",       { "easy purrsy" } },
  { "who cares",        { "who cares *licks paw*" } },
}

-- Single words. Sound-alikes first, then words the cat says its own way.
F.PUNS = {
  -- per-, pur-, pre- become purr-
  perfect = {"purrfect", "purr-fect"}, perfectly = {"purrfectly"}, perfection = {"purrfection"},
  perhaps = {"purrhaps"}, person = {"purrson"}, persons = {"purrsons"}, personal = {"purrsonal"},
  personally = {"purrsonally"}, personality = {"purrsonality"}, perspective = {"purrspective"},
  persuade = {"purrsuade"}, persuasive = {"purrsuasive"}, persist = {"purrsist"}, persistent = {"purrsistent"},
  permission = {"purrmission"}, permanent = {"purrmanent"}, permanently = {"purrmanently"},
  percent = {"purrcent"}, period = {"purriod"}, peril = {"purril"}, perk = {"purrk"},
  perform = {"purrform"}, performance = {"purrformance"}, per = {"purr"},
  purpose = {"purrpose"}, purple = {"purrple"}, purse = {"purrse"}, pursue = {"purrsue"},
  purchase = {"purrchase"}, purchased = {"purrchased"},
  pretty = {"purrty", "purr-ty"}, prefer = {"purrfer"}, preferred = {"purrferred"},
  pretend = {"purrtend"}, prepare = {"purrpare"}, prepared = {"purrpared"}, preparing = {"purrparing"},
  present = {"purrsent"}, presence = {"purrsence"}, pressure = {"purrssure"}, precious = {"purrcious"},
  precise = {"purrcise"}, precisely = {"purrcisely"}, previous = {"purrvious"}, previously = {"purrviously"},
  prevent = {"purrvent"}, predict = {"purrdict"}, premium = {"purrmium"}, preserve = {"purrserve"},
  pardon = {"purrdon"}, super = {"supurr", "super"}, superb = {"supurrb"}, temper = {"tempurr"},
  proper = {"propurr"}, properly = {"propurrly"}, experience = {"expurrience"},
  experienced = {"expurrienced"}, expert = {"expurrt"},
  please = {"purrlease", "purr-lease", "please"}, pleasure = {"purrleasure"}, pleased = {"purrleased"},
  -- paw-
  pause = {"paws"}, possible = {"pawsible"}, impossible = {"impawsible"}, possibly = {"pawsibly"},
  possibility = {"pawsibility"}, positive = {"pawsitive"}, positively = {"pawsitively"},
  position = {"pawsition"}, possess = {"pawssess"}, polite = {"pawlite"}, policy = {"pawlicy"},
  potential = {"pawtential"}, partner = {"pawtner", "paw-tner"}, partners = {"pawtners"},
  party = {"pawty", "party"}, particular = {"pawticular"}, particularly = {"pawticularly"},
  password = {"pawsword"}, awesome = {"pawsome", "clawsome"}, applause = {"applaws"},
  -- claw-
  because = {"be-claws", "beclaws", "because"}, cause = {"claws"}, clause = {"claws"},
  claustrophobic = {"clawstrophobic"},
  -- fur-
  forever = {"furever"}, further = {"furrther"}, furthermore = {"furrthermore"},
  fortunate = {"furtunate"}, fortunately = {"furtunately"}, unfortunately = {"unfurtunately"},
  fortune = {"furtune"}, furious = {"furrious"}, first = {"furst", "first", "first"},
  effort = {"effurt"}, comfort = {"comfurt"}, comfortable = {"comfurtable"},
  offer = {"offur"}, different = {"diffurent"}, difference = {"diffurence"}, suffer = {"suffur"},
  transfer = {"transfur"}, therefore = {"therefur"}, information = {"infurmation"},
  formidable = {"furmidable"}, formal = {"furmal"}, ferocious = {"furocious"}, very = {"furry", "very", "very"},
  ["for"] = {"fur", "for", "for", "for"}, before = {"befur", "before"},
  -- mew / meow
  now = {"meow", "meow", "now"}, wow = {"$meow", "$mrrow"}, new = {"mew", "new"}, news = {"mews"},
  music = {"mewsic"}, musical = {"mewsical"}, museum = {"mewseum"}, amuse = {"amews"},
  amused = {"amewsed"}, amusing = {"amewsing"}, mutual = {"mewtual"}, mountain = {"meowntain"},
  mountains = {"meowntains"}, mount = {"meownt"}, mounts = {"meownts"}, amount = {"ameownt"},
  moment = {"meowment"}, meanwhile = {"meownwhile"}, magic = {"meowgic"}, magical = {"meowgical"},
  amazing = {"a-meow-zing", "ameowzing"}, myself = {"mewself"}, me = {"mew", "me", "me"},
  -- cat- and -cat- (the cat hiding in the word)
  catastrophe = {"CATastrophe"}, category = {"CATegory"}, catalog = {"CATalog"}, cataclysm = {"CATaclysm"},
  education = {"eduCATion"}, location = {"loCATion"}, vacation = {"vaCATion"}, indicate = {"indiCATe"},
  complicated = {"compliCATed"}, dedicated = {"dediCATed"}, delicate = {"deliCATe"},
  sophisticated = {"sophistiCATed"}, communicate = {"communiCATe"}, certificate = {"certifiCATe"},
  fantastic = {"fan-CAT-stic"}, attitude = {"cattitude"}, scatter = {"sCATter"},
  -- the rest of the cat's sounds
  history = {"hisstory"}, hysterical = {"hissterical"}, this = {"thisss", "this", "this"},
  terrible = {"terrrible", "tur-rrible"}, great = {"grrreat"}, grand = {"grrrand"}, grr = {"grrrr"},
  feeling = {"feline"}, literally = {"litter-ally", "litterally"}, literature = {"litterature"},
  kidding = {"kitten"}, tale = {"tail"}, tales = {"tails"}, detail = {"de-tail"}, details = {"de-tails"},
  quickly = {"lickety-split"},
  -- hellos and goodbyes
  hello = {"mrrrello", "meowllo"}, hi = {"mrrp, hi", "hai"}, hey = {"mrrrey", "hey, mew"},
  hiya = {"hi-meow-ya", "mrrp, hiya"}, heya = {"heya, mew", "mrrp, heya"}, howdy = {"meowdy"},
  yo = {"mrrow", "yo, mrrp"}, sup = {"mrrp, sup", "sup, kitten"}, greetings = {"mrrp, greetings", "greetings, mew"},
  morning = {"mew-rning", "morning, mew"}, evening = {"$evening, mew"}, welcome = {"welcome, mew"},
  goodbye = {"good-bye, mew", "fur-well"}, bye = {"mew-bye", "bye-bye, mrrp"}, farewell = {"furrwell", "furewell"},
  guys = {"kittens", "guys"},
  -- yes, no and reactions
  yes = {"mrrp, yes", "$yesss"}, no = {"$*hiss* no", "no"}, oh = {"mrrp", "oh"},
  ok = {"mrrp, ok", "ok"}, okay = {"mrrp, okay", "okay"}, ugh = {"*hiss*", "hhhff"},
  lol = {"*amused purr*", "lol, mrrp"}, lmao = {"*amused purr*"}, haha = {"*amused purr*", "haha, mrrp"},
  nice = {"nice, purr", "purrfectly nice"}, 
  sweet = {"sweet, mew"}, confused = {"confurzled"},
  sorry = {"furry sorry", "$sorry, mew"}, thanks = {"thank mew", "mrrp, thanks", "many purrs"},
  -- classes: only where the cat version is a real pun, not forced
  paladin = {"paw-ladin", "pawladin"}, paladins = {"paw-ladins"}, pally = {"paw-lly"},
  priest = {"purr-iest", "purriest"}, priests = {"purr-iests"},
  mage = {"meowge"}, mages = {"meowges"}, warlock = {"furlock"}, warlocks = {"furlocks"},
  shaman = {"sha-meow-n"}, shamans = {"sha-meow-ns"},
  -- groups, dungeons, quests: the cat words that still mean the same thing
  inv = {"$inv, mew"}, ready = {"$ready, whiskers primed", "ready"}, pull = {"pounce", "pull"},
  pulling = {"pouncing"}, attack = {"pounce", "attack"}, fight = {"scrap", "fight"},
  died = {"lost a life", "lost one of nine lives"}, dead = {"down a life", "dead"},
  die = {"lose a life", "die"}, gg = {"$gg, well hunted", "well hunted"},
  -- rest, food, mood
  sleep = {"catnap"}, nap = {"catnap"}, eat = {"nom"},
  hungry = {"hungry for fish", "hungry"}, wait = {"$paws a moment", "wait"}, stop = {"$paws!", "stop"},
  curious = {"curious as a cat"},
  -- chat shorthand
  ty = {"thank mew", "ty, mew"}, tyvm = {"many purrs"}, thx = {"thank mew", "thx, mew"},
  pls = {"purrlease", "pls, mew"}, plz = {"purrlease"}, sry = {"furry sorry", "$sry, mew"},
  omw = {"on my paws", "pawing over"}, brb = {"back in a whisker", "brb, grooming"},
  afk = {"afk, grooming"}, np = {"no purroblem", "np, mew"},
  -- trade and professions
  selling = {"purrveying", "selling"}, sell = {"purrvey", "sell"}, buying = {"acquiring", "buying"},
  cheap = {"cheap as catnip", "cheap, mew"}, potion = {"purrtion"}, potions = {"purrtions"},
  portion = {"purrtion"}, blacksmith = {"black-catsmith"}, tailor = {"tail-or"},
  definitely = {"defurnitely"}, probably = {"purrobably"},
  -- added for 2.0
  friend = {"furriend"}, friends = {"furriends"}, awful = {"clawful"}, exactly = {"exacatly"},
  problem = {"purroblem"}, problems = {"purroblems"}, promise = {"purromise"}, proud = {"purroud"},
  progress = {"purrogress"}, protect = {"purrtect"}, impressive = {"impurressive"}, impress = {"impurress"},
  appreciate = {"apurrciate"}, appreciated = {"apurrciated"}, paradise = {"purradise"},
  surprise = {"surpurrise"}, surprised = {"surpurrised"}, whatever = {"whatevurr"}, never = {"nevurr", "never"},
  ever = {"evurr", "ever"}, later = {"latur", "later"}, better = {"bettur", "better"}, together = {"togethurr"},
  another = {"anothurr", "another"}, monster = {"monstur"}, leader = {"leadurr"}, power = {"powurr"},
}

-- Shorthand pointed at a word above. (Typos are fixed by Correct.lua first.)
F.ALIASES = {
  thnx = "thanks", thanx = "thanks", tnx = "thanks", tx = "thanks", plss = "pls",
  srry = "sorry", soz = "sorry", defo = "definitely", prolly = "probably",
  gratz = "gg", grats = "gg",
}

-- Pieces inside words that have no entry above. Lua patterns on the lowercase
-- word; each turns a sound into the cat's sound, keeping the word readable.
F.FRAGMENTS = {
  {"^per(%a%a%a+)$", "purr%1"},           -- perimeter -> purrimeter
  {"^pur([^r]%a%a+)$", "purr%1"},         -- purify -> purrify
  {"^pre(%a%a%a%a+)$", "purr%1"},         -- prescription -> purrscription
  {"^pos(%a%a%a+)$", "paws%1"},           -- postpone -> pawstpone
  {"^(%a*)for([^e]%a*)$", "%1fur%2"},     -- platform -> platfurm (not before)
  {"^(%a+)cat(%a+)$", "%1CAT%2"},         -- allocate -> alloCATe
}

-- Words so common they only change by chance, never as a message's one
-- guaranteed change.
F.WEAK = { ["for"] = true, this = true, me = true, oh = true, yes = true, no = true, very = true,
  ok = true, okay = true, guys = true, ready = true, nice = true, first = true, now = true,
  fight = true, before = true, new = true, never = true, ever = true, later = true, better = true,
  another = true }

-- Said once at the start, sometimes.
F.OPENERS = {
  "Mrrrow.", "Mrrp.", "Ahem. *purrs*", "Mrrrrr...", "*slow blink*", "*stretches languidly*",
  "Mew.", "*ears perk*", "*tail flicks*", "*settles onto haunches*", "*yawns delicately*",
}
-- Said once at the end, sometimes.
F.CLOSERS = {
  "*purrs*", "*slow blink*", "*tail swishes*", "*flicks an ear*", "*grooms a paw*", "*kneads*",
  "...meow.", "Mrrp.", "*tail curls*", "*whiskers twitch*", "*purrs elegantly*",
  "*licks paw thoughtfully*", "*blinks slowly, approvingly*", "*sits very upright*",
  "*sharpens claws*", "*crouches low*",
}

-- Girly mode: the same feral cat, typed by a bubbly girl. Everything here stays
-- PG on purpose, and only uses characters the game's chat fonts can draw (no
-- hearts or sparkles, they show up as boxes). Light touch: at most three word
-- swaps a message, so it still reads as a person.
F.GIRLY = {
  PHRASES = {
    { "thank you",     { "thank youuu", "tysm" } },
    { "no problem",    { "no worries!!", "np np" } },
    { "of course",     { "ofc ofc", "of claws~" } },
    { "oh my god",     { "omg omg", "oh my gosh" } },
    { "i don't know",  { "idkkk", "i dunno" } },
    { "i'm sorry",     { "omg i'm sorry", "i'm so sorry" } },
    { "good job",      { "yayyy good job", "good job!!" } },
    { "well played",   { "omg so good", "sooo good" } },
    { "let's go",      { "let's gooo", "yayyy let's go" } },
    { "hurry up",      { "hurry hurryyy" } },
    { "be right back", { "be right baaack", "be back sooo soon" } },
    { "best friend",   { "bestie" } },
    { "you're welcome", { "ofc!!", "yw yw" } },
    { "i love it",     { "omg i love it", "i loveee it" } },
    { "what the hell", { "what the heck" } },
    { "good morning",  { "morninggg" } },
    { "good night",    { "nighty night", "gn gn" } },
    { "i'm tired",     { "i'm sooo sleepyyy" } },
    { "i'm hungry",    { "i'm sooo hungry" } },
    { "right now",     { "right meowww" } },
  },
  WORDS = {
    hi = {"hiii", "hiiii", "hi hi"}, hello = {"hiii", "hellooo"}, hey = {"heyyy", "heyy"},
    hiya = {"hiyaaa"}, heya = {"heyaaa"}, bye = {"byeee", "bye byeee"}, goodbye = {"byeee"},
    cya = {"cyaaa"}, yes = {"yesss", "yess"}, yeah = {"yeahh", "yeahhh"}, yep = {"yepp", "yup yup"},
    sure = {"suree", "sure sure"}, ok = {"okayyy", "okiee", "kk"}, okay = {"okayyy", "okiee"},
    no = {"nooo", "nope nope"}, nope = {"nopee"},
    thanks = {"thankss", "tysm", "thank youuu"}, thx = {"tyy", "tysm"}, ty = {"tyy", "tysm", "tyty"},
    sorry = {"sorryyy", "omg sorry"}, sry = {"sryyy"}, please = {"pleaseee", "pretty please"},
    pls = {"plsss", "pleasee"}, plz = {"plsss", "pleasee"},
    lol = {"lolol", "hehe"}, lmao = {"lmaooo"}, haha = {"hehe", "hahaha", "hehehe"}, rofl = {"hehehe"},
    omg = {"omggg", "omg omg"}, wow = {"$woahh", "$omg wow"}, what = {"wait what", "omg what"},
    so = {"sooo"}, very = {"sooo", "super"}, really = {"reallyyy"}, too = {"tooo"},
    good = {"goood", "sooo good"}, great = {"sooo good", "amazing"}, nice = {"nicee", "yayy nice"},
    cool = {"sooo cool", "cooool"}, awesome = {"amazing", "sooo amazing"},
    gg = {"ggsss", "yayyy gg"}, gz = {"yayyy gz", "omg gz"}, grats = {"yayyy grats", "omg grats"},
    gratz = {"yayyy gratz", "omg gratz"}, wait = {"waittt", "wait wait"}, stop = {"stoppp"},
    help = {"helppp"}, what = {"$whaaat"}, why = {"$whyyy"}, idk = {"idkkk"},
    tired = {"sleepyyy"}, cute = {"cuteee", "sooo cute"}, love = {"loveee"},
    dude = {"girl", "bestie"}, bro = {"bestie", "girl"}, guys = {"guysss"},
    friend = {"bestie"}, friends = {"besties"}, brb = {"brb!!", "brbbb"}, omw = {"omw omw", "on my wayyy"},
    ow = {"owie", "owww"}, ouch = {"owie"}, oops = {"oopsie", "oopsies"}, yay = {"yayyy"},
    definitely = {"totally", "omg totally"}, absolutely = {"totally"}, maybe = {"maybeee"},
    probably = {"prolly"}, because = {"cuz", "bc"}, little = {"lil"},
  },
  OPENERS = { "omg", "hiii", "mrrp~", "eep!", "wait wait", "hehe", "*bounces*", "*ears perk up*" },
  CLOSERS = {
    "hehe", "hehe~", "teehee", ":3", "^^", "<3", "mrrp~", "mew~", "nya~", "*happy purr*", "*wiggles*",
    "*tail swish*", "*little tail flick*", "*kneads paws*", "*purrs happily*", "*tilts head*",
    "*sharpens claws cutely*", "*tiny mew*", "*whiskers twitch*", "*pounces*",
  },
}
