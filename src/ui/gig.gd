class_name Gig
extends Control
## Getting up in front of people: a tune on the guitar, a song, or five minutes of jokes. The room is the real one, with whoever is really in it.
## `await Gig.play(w, act, where)` gives back 0 to 1. `await Gig.night(w)` is the clubhouse: who is on, what you are booked for, and the walk up.
signal done(v: float)
const SKILL := {tune = "music", song = "singing", joke = "comedy"}
const NAME := {tune = "GUITAR", song = "SINGING", joke = "STAND-UP"}
const HUE := {tune = Color("3f8fd0"), song = Color("c2508a"), joke = Color("e0a030")}
## Old tunes nobody owns, and one of the town's own. [title, beats a minute, level needed, [note, beats, syllable]...]. 0 is a rest.
const TUNES := [
	["Drunken Sailor", 138.0, 1, [[69, 1, "What"], [69, .5, "shall"], [69, .5, "we"], [69, 1, "do"], [69, .5, "with"], [69, .5, "the"], [69, 1, "drun"], [62, 1, "ken"], [65, 1, "sai"], [69, 1, "lor,"], [67, 1, "what"], [67, .5, "shall"], [67, .5, "we"], [67, 1, "do"], [67, .5, "with"], [67, .5, "the"], [67, 1, "drun"], [60, 1, "ken"], [64, 1, "sai"], [67, 1, "lor,"], [69, 1, "what"], [69, .5, "shall"], [69, .5, "we"], [69, 1, "do"], [69, .5, "with"], [69, .5, "the"], [69, 1, "drun"], [71, 1, "ken"], [72, 1, "sai"], [74, 1, "lor"], [72, 1, "ear"], [69, 1, "ly"], [67, 1, "in"], [64, 1, "the"], [62, 2, "mor"], [62, 2, "ning?"]]],
	["Scarborough Fair", 126.0, 1, [[62, 2, "Are"], [62, 1, "you"], [69, 2, "go"], [69, 1, "ing"], [64, 1.5, "to"], [65, .5, "Scar"], [64, 1, "borough"], [62, 3, "Fair?"], [0, 1, ""], [69, 1, "Pars"], [72, 1, "ley,"], [74, 2, "sage,"], [72, 1, "rose"], [69, 1, "ma"], [71, 1, "ry"], [67, 1, "and"], [69, 3, "thyme."], [0, 2, ""], [74, 1, "Re"], [74, 2, "mem"], [74, 1, "ber"], [72, 2, "me"], [69, 1, "to"], [69, 1, "one"], [67, 1, "who"], [65, 1, "lives"], [64, 1, "there,"], [60, 2, ""], [62, 2, "she"], [69, 1, "once"], [67, 2, "was"], [65, 1, "a"], [64, 1, "true"], [62, 1, "love"], [60, 1, "of"], [62, 3, "mine."]]],
	["Amazing Grace", 104.0, 3, [[62, 1, "A"], [67, 2, "ma"], [71, .5, "zi"], [67, .5, "ing"], [71, 2, "grace,"], [69, 1, "how"], [67, 2, "sweet"], [64, 1, "the"], [62, 2, "sound,"], [62, 1, "that"], [67, 2, "saved"], [71, .5, "a"], [67, .5, ""], [71, 2, "wretch"], [69, 1, "like"], [74, 5, "me."], [71, 1, "I"], [74, 2, "once"], [71, .5, "was"], [67, .5, ""], [71, 2, "lost,"], [69, 1, "but"], [67, 2, "now"], [64, 1, "am"], [62, 2, "found,"], [62, 1, "was"], [67, 2, "blind,"], [71, .5, "but"], [67, .5, ""], [71, 2, "now"], [69, 1, "I"], [67, 4, "see."]]],
	["Greensleeves", 132.0, 6, [[69, 1, "A"], [72, 2, "las,"], [74, 1, "my"], [76, 1.5, "love,"], [77, .5, "you"], [76, 1, "do"], [74, 2, "me"], [71, 1, "wrong"], [67, 1.5, "to"], [69, .5, "cast"], [71, 1, "me"], [72, 2, "off"], [69, 1, "dis"], [69, 1.5, "cour"], [68, .5, "teous"], [69, 1, "ly,"], [71, 2, "and"], [68, 1, "I"], [64, 2, "have"], [69, 1, "loved"], [72, 2, "you"], [74, 1, "for"], [76, 1.5, "so"], [77, .5, "long,"], [76, 1, "de"], [74, 2, "light"], [71, 1, "ing"], [67, 1.5, "in"], [69, .5, "your"], [71, 1, "com"], [72, 1.5, "pa"], [71, .5, ""], [69, 1, "ny."], [68, 1.5, ""], [66, .5, ""], [68, 1, ""], [69, 3, ""]]],
	["Last Bus Home", 116.0, 10, [[64, .5, "There's"], [67, .5, "a"], [67, 1, "light"], [67, .5, "on"], [69, .5, "in"], [72, 1, "East"], [69, 1, "on"], [67, 2, "and"], [64, .5, "it"], [65, .5, "is"], [65, 1, "not"], [65, .5, "for"], [64, .5, "me,"], [62, 2, ""], [64, .5, "just"], [67, .5, "the"], [67, 1, "last"], [67, .5, "bus"], [69, .5, "go"], [72, 1, "ing"], [74, 1, "slow"], [76, 2, "ly"], [74, 1, "past"], [72, 1, "the"], [74, 3, "sea."], [76, .5, "And"], [76, .5, "the"], [77, 1, "dri"], [76, .5, "ver's"], [74, .5, "sing"], [72, 1, "ing"], [69, 1, "some"], [72, 2, "thing"], [69, .5, "that"], [72, .5, "my"], [74, 1, "mo"], [72, .5, "ther"], [69, .5, "used"], [67, 1, "to"], [64, 1, "know."], [67, .5, "It's"], [69, .5, "a"], [72, 1, "long"], [72, .5, "way"], [71, .5, "to"], [69, 1, "the"], [71, 1, "is"], [72, 4, "land."]]]]
## [set-up, the one that lands, two that do not]
const JOKES := [
	["I work at Fresh & Save. They put self-checkouts in, to free us up.", "I've never been so free. I'm here, for a start.", "They beep quite a lot, actually.", "There's six of them. By the door."],
	["My flat's got a sea view.", "If you stand on the toilet, the tide's in, and you lie.", "It's on the second floor.", "You can see the sea from it."],
	["My nan says the secret of a long marriage is space.", "He's in Portugal.", "She's very wise, my nan.", "About two metres, she reckons."],
	["My mate's opened an escape room in Weymouth.", "It's just Weymouth.", "It's got a padlock and everything.", "It's twenty quid each."],
	["The leaflet says this holiday park's got five stars.", "You can see all of them. Through the roof.", "It's out of five, I think.", "So that's good, isn't it?"],
	["The bus to Portland's every twenty minutes.", "I've read that timetable. It's fiction. It's up for a prize.", "Sometimes it's twenty-five.", "It's a number one, usually."],
	["I tried meditation. He said, 'Empty your mind.'", "Took me four seconds, and he looked worried.", "It was in the church hall.", "I found it quite relaxing."],
	["I did an online course in confidence.", "I think I passed. Did I? I can do it again.", "It was eight weeks.", "There was a certificate at the end."],
	["My landlord says the damp's got character.", "The character's called Keith and he's in the bathroom.", "I've got a dehumidifier now.", "It's mainly on the one wall."],
	["I've started growing my own veg.", "Sixty quid on compost, and I've got a carrot. We've named him.", "Potatoes are the easiest.", "It's good for you, vegetables."],
	["I went to see a psychic on the pier.", "She didn't know her card machine was down.", "She had a scarf on.", "It was eleven pounds."],
	["I'm on one of the dating apps.", "Nearest match: four miles. That's out to sea.", "I've put six photos up.", "You swipe on it."],
	["The council's finally been out about the potholes on our road.", "They've put a sign up. It says 'Potholes'.", "There were five or six of them.", "They came in a van."],
	["The dog's scared of fireworks, so I got him headphones.", "Now he won't come when I call. He's on episode six.", "They're the big sort, for ears.", "He's a spaniel."],
	["I gave up drinking for a month.", "I'd like to apologise to everybody I was honest with.", "I had a lot of squash.", "It was January."],
	["I'm saving up for a house.", "At this rate I can have the letterbox by spring.", "It's a good time to buy, they say.", "I've got a separate account."],
	["You should dress for the job you want.", "Anyway, that's how I got thrown out of the hospital.", "I bought a shirt.", "So I ironed something."],
	["I joined a gym in January.", "I think of it as a standing order to a stranger.", "They've got rowing machines.", "I go on Tuesdays."],
	["My brother-in-law says he's a self-made man.", "You can see where he lost the instructions.", "He sells conservatories.", "He's got his own van."],
	["My electric's on a card meter now.", "It took mine in October and I've not seen it since.", "You top it up at the shop.", "It's in the cupboard."]]
const HECKLES := [["\"GET OFF!\"", "I can't. They've lent me the shoes.", "Please don't shout.", "You get off."], ["\"MY NAN'S FUNNIER THAN YOU!\"", "She is. She writes these. She wants her money.", "Is she here?", "That's not very nice."], ["\"TELL US A JOKE!\"", "They're in here somewhere. Bear with me, I had one in March.", "That was one.", "I am telling jokes."], ["\"WHEN'S THE BINGO ON?\"", "After me. So we're all praying.", "Half past nine.", "I don't work here."], ["\"BORING!\"", "Sir, you've come to a caravan park in the rain. Whose fault's that?", "Sorry.", "Shall I do a different one?"]]
var w: World; var act := "tune"; var where := "club"; var t := -2.6; var score := 0.0; var most := 0.0; var over := false; var mood := .5; var msg := ""; var msg_t := 0.0; var msg_c := UI.TEAL
var notes := []; var bpm := 120.0; var title := ""; var end_t := 0.0; var streak := 0; var best := 0; var flash := [0.0, 0.0, 0.0, 0.0]; var easy := 1.0
var hold := false; var voice := 65.0; var aim := 65.0; var sung := -1; var lo := 58.0; var hi := 80.0
var bits := []; var at := -1; var phase := "in"; var pt := 0.0; var opts := []; var pick := -1; var sweet := .6; var typed := 0; var heckle := false
var spot := Vector3.ZERO; var home := Vector3.ZERO; var turned := 0.0; var folk := []; var lens := 0.0

static func state() -> Dictionary:
	if not G.s.has("show"): G.s.show = {n = 0, good = 0, fame = 0.0, night = -1, rung = 0, busk = {}, best = {}}
	return G.s.show
static func fame() -> float: return float(state().fame)
static func _known(k: String) -> float: return Perk.w({tune = "mu_fame", song = "si_fame", joke = "co_fame"}.get(k, ""), 1.25)
static func famed(n: float) -> void: ## how many people know the name. The more there are, the harder the next few come
	var s := state(); var was := rank(); s.fame = clampf(float(s.fame) + n * (1.0 if n < 0 else Perk.fx("fame") / (1.0 + float(s.fame) * .02)), 0.0, 100.0)
	if rank() > was: UI.toast("WORD'S GETTING ROUND: " + (RANK[rank()][1] as String).to_upper(), UI.ACID)
const RANK := [[0, "Nobody in particular"], [4, "That one from the open mic"], [12, "A bit of a turn"], [25, "Known on Portland"], [42, "Known in Weymouth"], [65, "On the posters"], [88, "Stopped in the street"]]
const KNOWN := {tune = ["Hang on. You're the one with the guitar.", "You played that thing. I've had it in my head for a week.", "I know you. You're off the pavement. The good one."], song = ["Wait, I've heard you sing. My mum cried.", "You're the voice from the Seaspray, aren't you?", "Go on, do a bit. No? Fair enough."],
	joke = ["You're the comedian! Say something funny. No, sorry, you must hate that.", "I was at table four. We're still talking about it.", "I told my boss your van joke. He didn't get it. I've resigned."],
	esp = ["You play Towerline! You're on that team! My brother's got you as his wallpaper.", "I watched your match on my break. Then I watched it on not my break.", "Are you who I think you are? Say 'group up'. Say it."], foot = ["You're the one who plays for the Anchors! Up the Anchors!", "I was behind the goal on Saturday. You looked at me. Sort of.", "My lad's got your name on his back. In marker pen."]}
static func known(p: Dictionary) -> String: ## a stranger who has seen him do it. "" if they haven't
	if fame() < 6.0 or p.get("fan", 0) != 0: return ""
	p.fan = 1 if randf() < fame() / 130.0 else -1
	if p.fan < 0: return ""
	var b := "song"; for k in KNOWN: if float(state().get("by", {}).get(k, 0)) > float(state().get("by", {}).get(b, 0)): b = k
	return KNOWN[b].pick_random()
static func rank() -> int:
	var o := 0
	for i in RANK.size(): if fame() >= RANK[i][0]: o = i
	return o
static func tunes(k: String) -> Array: var l: int = G.lvl(SKILL[k]); return TUNES.filter(func(q): return l >= q[2])

# ------------------------------------------------------------------ the evening
## The clubhouse stage. The open mic is every night; Des only pays people he has seen do it properly.
static func night(world: World) -> void:
	var s := state(); var h := G.h(); var hue := Color("2f6fa8")
	if h < 18.5 and h > 2.0 or h >= 23.0:
		var j := await UI.menu("The stage", [{t = "TRY IT OUT", sub = "An empty chair or two. Nobody's judging. Forty minutes"}], {hue = hue, sub = "Open mic is half past six till eleven, every night. Des runs it."})
		if j == 0: await _practise(world, "club")
		return
	if int(s.night) == int(G.s.day): await UI.talk("DES", [["You've been up, superstar.", "One a night. Leave them wondering. It's worked for me, they've been wondering since 1988."], ["Tomorrow, yeah?", "Let somebody else have the bad microphone."]].pick_random()); return
	var paid: float = [0.0, 35.0, 120.0][int(s.rung)]; var lead := int(s.rung) == 2 and G.weekday() in [4, 5]
	if int(s.rung) == 2 and not lead: paid = 60.0
	paid *= Perk.w("st_fee", 1.15)
	var it := []
	for k in ["tune", "song", "joke"]: it.append({t = NAME[k], sub = "Level %d. %s" % [G.lvl(SKILL[k]), {tune = "The house guitar's got five good strings" if not G.s.inv.has("guitar") else "Your own guitar", song = "Hold the screen and follow the tune with your finger", joke = "Pick the line, then wait for it"}[k]], right = G.gbp(paid) if paid > 0 else "Unpaid"})
	var i := await UI.menu("Top of the bill" if lead else ("Your slot" if int(s.rung) > 0 else "Open mic"), it, {hue = hue, sub = "%s. %d gigs so far" % [RANK[rank()][1], s.n]}); if i < 0: return
	var k: String = ["tune", "song", "joke"][i]; var pick_ := await _what(k); if pick_ == -9: return
	s.night = int(G.s.day); if UI.auto.is_empty(): await UI.talk("DES", [[["Ladies, gentlemen, and table four.", "Please welcome, for the first time anywhere, and possibly the last..."] if int(s.n) == 0 else ["Settle down. SETTLE down. Thank you.", "You've seen them before. You came back anyway. Please welcome..."]][0]][0])
	var v := await play(world, k, "club", pick_); await _after(world, k, v, paid, "club")
## Two more rooms that pay. days 0 is Monday. at: where to stand. need: [how known, stage level]
const ROOMS := {
	pub = {n = "The Harbour Inn", days = [3, 6], from = 19.0, till = 22.5, at = Vector3(-4.55, 0, -2.75), need = [0.0, 1], fee = [20.0, 1.1], fame = 5.0, who = "PAT", when = "Thursdays and Sundays, seven till half ten",
		ask = ["That corner by the fire's yours if you want it. Thirty people and a dog.", "The dog's the one to win over."], no = "", hue = Color("c9853a"),
		bad = "Pat turned the telly up. Kindly.", good = "Somebody bought you a pint and wouldn't say who. Pat says it was the dog."},
	neon = {n = "The Neon Herring", days = [4, 5], from = 21.0, till = 27.0, at = Vector3(2.0, .02, -2.15), need = [18.0, 8], fee = [140.0, 6.0], fame = 9.0, who = "ROMAN VASS", when = "Fridays and Saturdays, nine till late",
		ask = ["Four hundred people. They have paid eleven pounds, and they are not here for you.", "Change that."], no = "\"I don't know your name. When I know your name, we will talk.\"", hue = Color("b03fd0"),
		bad = "Four hundred people went to the bar at once. Roman watched the till, not you.", good = "They had their phones up. All of them. Roman nodded, once. Imran says that's never happened."}}
static func room(world: World, k: String) -> void:
	var R: Dictionary = ROOMS[k]; var s := state(); var h := G.h(); if h < 6.0: h += 24.0
	var day := (G.weekday() + (6 if h >= 24.0 else 0)) % 7; var on: bool = day in R.days and h >= R.from and h < R.till; var booked: Dictionary = s.get_or_add("rooms", {})
	if fame() < R.need[0] or G.lvl("stage") < R.need[1]: await UI.note(R.who.capitalize(), "%s\n\nLive on %s. You need Stage level %d, and to be \"%s\" or better." % [R.no, R.when, R.need[1], RANK[_rank_at(R.need[0])][1]]); return
	if not on: await UI.note(R.n, "Live music and comedy, %s. Turn up and ask." % R.when); return
	if int(booked.get(k, -1)) == int(G.s.day) or h >= 24.0 and int(booked.get(k, -1)) == int(G.s.day) - 1: UI.toast("You've done your bit tonight.", UI.TEAL); return
	var paid := snappedf((float(R.fee[0]) + fame() * float(R.fee[1])) * Perk.w("st_fee", 1.15), 5.0); await UI.talk(R.who, R.ask)
	var i := await UI.menu("Live at %s" % R.n, ["tune", "song", "joke"].map(func(q): return {t = NAME[q], sub = "Level %d" % G.lvl(SKILL[q]), right = G.gbp(paid)}), {hue = R.hue, sub = RANK[rank()][1]}); if i < 0: return
	var a: String = ["tune", "song", "joke"][i]; var p := await _what(a); if p == -9: return
	booked[k] = int(G.s.day); var v := await play(world, a, k, p); if v < .3: paid = snappedf(paid * .5, 1.0)
	var tips := snappedf(maxf(0.0, v - .5) * randf_range(10, 30) * (1.0 + fame() * .02) * Perk.w("st_tip", 1.2), .5); s.n = int(s.n) + 1; var by: Dictionary = s.get_or_add("by", {}); by[a] = float(by.get(a, 0)) + v; famed((v - .4) * float(R.fame) * (_known(a) if v > .4 else 1.0))
	G.add_xp(SKILL[a], 50 + v * 110); G.add_xp("stage", 40 + v * 80); G.s.needs.social = minf(100, G.s.needs.social + 14); G.s.needs.energy = maxf(0, G.s.needs.energy - 8); G.earn(paid + tips); G.advance(35)
	await UI.report("Live at %s" % R.n, [["Went down", "%d%%" % int(v * 100)], ["Fee" if v >= .3 else "Fee, less his sympathy", paid], ["Tips", tips], ["Known as", RANK[rank()][1]]], R.hue, R.good if v > .7 else (R.bad if v < .3 else _said(v)))
static func _rank_at(f: float) -> int:
	var o := 0
	for i in RANK.size(): if f >= RANK[i][0]: o = i
	return o
static func _what(k: String) -> int: ## which tune
	if k == "joke": return 0
	var l := tunes(k); if l.size() < 2: return 0
	var i := await UI.menu("What'll it be?", l.map(func(q): return {t = (q[0] as String).to_upper(), sub = "Best %d%%" % int(float(state().best.get(k + q[0], 0.0)) * 100.0) if state().best.has(k + q[0]) else "Never done it out loud", right = ["EASY", "", "", "", "", "", "HARD"][mini(6, int(q[2]))]}), {hue = HUE[k]}); return i if i >= 0 else -9
static func _after(world: World, k: String, v: float, paid: float, place: String) -> void:
	var s := state(); s.n = int(s.n) + 1; var by: Dictionary = s.get_or_add("by", {}); by[k] = float(by.get(k, 0)) + v; G.add_xp(SKILL[k], 40 + v * 90); G.add_xp("stage", 30 + v * 60); G.s.needs.social = minf(100, G.s.needs.social + 10); G.s.needs.energy = maxf(0, G.s.needs.energy - 6); G.advance(25)
	var tips := 0.0
	if place == "club":
		tips = snappedf(maxf(0.0, v - .45) * randf_range(8, 26) * (1.0 + fame() * .02) * (Perk.w("co_tip", 1.3) if k == "joke" else 1.0) * Perk.w("st_tip", 1.2), .5); famed(maxf(-.6, (v - .35) * (4.0 + int(s.rung) * 2.5)) * (_known(k) if v > .35 else 1.0))
		if v >= .62: s.good = int(s.good) + 1
		if paid + tips > 0.0: G.earn(paid + tips)
		await UI.report("That was you", [["Went down", "%d%%" % int(v * 100)], ["Fee", paid], ["In the pint glass", tips], ["Known as", RANK[rank()][1]]], HUE[k], _said(v))
		if int(s.rung) == 0 and int(s.good) >= 3: s.rung = 1; s.good = 0; await UI.talk("DES", ["You've got something. Don't ask me what, I'd only name the wrong thing.", "Thirty-five quid a night to open for the act. And a sandwich."])
		elif int(s.rung) == 1 and int(s.good) >= 5 and G.lvl("stage") >= 6: s.rung = 2; s.good = 0; await UI.talk("DES", ["I've put your name at the top. In the big pen.", "Hundred and twenty, Fridays and Saturdays. Don't die up there. I mean that nicely."])
static func _said(v: float) -> String:
	return ["Somebody's chair scraped, and it was the loudest thing in the room.", "Polite. Terribly, terribly polite.", "They liked it. Table four put their crisps down.", "They'd have had another one. Des is pretending he always knew."][0 if v < .3 else (1 if v < .55 else (2 if v < .8 else 3))]
static func _practise(world: World, place: String) -> void:
	var i := await UI.menu("Practise", ["tune", "song", "joke"].map(func(k): return {t = NAME[k], sub = "Level %d" % G.lvl(SKILL[k])}), {hue = UI.BLUE}); if i < 0: return
	var k: String = ["tune", "song", "joke"][i]; var p := await _what(k); if p == -9: return
	var v := await play(world, k, place, p); G.advance(40); G.add_xp(SKILL[k], 25 + v * 45); G.s.needs.energy = maxf(0, G.s.needs.energy - 4); UI.toast(["Best nobody heard that.", "Getting there.", "That's nearly it.", "That was properly good."][clampi(int(v * 4.0), 0, 3)], UI.TEAL)

# ------------------------------------------------------------------ busking
const PITCH := [["St Mary Street", "clock", 1.0], ["The Esplanade", "beach", 1.15]]
static func busk(world: World) -> void: ## out on the pavement, with the case open
	var s := state(); var day: Array = s.busk.get("d", [-1, 0]); var n: int = int(day[1]) if int(day[0]) == int(G.s.day) else 0; var h := G.h()
	if h < 8.0 or h > 21.0: UI.toast("People are asleep. Eight till nine at night."); return
	if world.dn.wet > .3: UI.toast("Not in this. The guitar would never forgive you."); return
	if n >= 3: UI.toast("Your fingers have had enough for one day.", UI.CORAL); return
	var i := await UI.menu("Busk here", [{t = "PLAY THE GUITAR", sub = "Level %d" % G.lvl("music")}, {t = "SING", sub = "Level %d" % G.lvl("singing")}], {hue = HUE.tune, sub = "The case goes on the floor, open. %s" % RANK[rank()][1]}); if i < 0: return
	var k: String = ["tune", "song"][i]; var p := await _what(k); if p == -9: return
	s.busk.d = [int(G.s.day), n + 1]; var v := await play(world, k, "street", p); var busy := .5 + Bustle.now() * .8; var c := snappedf(maxf(.2, v * v * randf_range(9, 19) * busy * (1.0 + fame() * .025) * Perk.w({tune = "mu_case", song = "si_case"}.get(k, ""), 1.25)), .1)
	await UI.pass_time("Busking", 50, {energy = -3.0 * Perk.w("st_easy", .5), social = 5.0}); G.earn(c); G.add_xp(SKILL[k], 25 + v * 55); G.add_xp("stage", 12 + v * 28); famed((v - .4) * 1.4 * (_known(k) if v > .4 else 1.0)); UI.toast("%s in the case, and %s." % [G.gbp(c), ["a button", "half a sausage roll", "somebody's phone number", "a foreign coin", "a drawing of you", "nothing strange at all"].pick_random()], UI.TEAL)

# ------------------------------------------------------------------ the performance
static func play(world: World, k: String, place := "club", which := 0) -> float:
	if not UI.auto.is_empty():
		var a = UI.auto.pop_front(); await UI.get_tree().process_frame; return a if a is float else .75
	var g := Gig.new(); g.w = world; g.act = k; g.where = place; UI._open(g); g._start(which); var r: float = await g.done; g._leave(); return r
func _start(which: int) -> void:
	size = UI.size(); mouse_filter = Control.MOUSE_FILTER_STOP; easy = 1.0 + minf(.6, G.lvl(SKILL[act]) * .018 + G.lvl("stage") * .008) + Perk.p({tune = "mu_hands", song = "si_breath", joke = "co_beat"}.get(act, ""), .12) + Perk.p("st_calm", .08); var p := w.player; home = p.global_position; turned = p.rotation.y
	if act != "joke":
		var q: Array = tunes(act)[clampi(which, 0, tunes(act).size() - 1)]; title = q[0]; bpm = q[1]; var b := 0.0; var vs := []
		for n in q[3]:
			if n[0] > 0: notes.append({m = float(n[0]), a = b * 60.0 / bpm, l = n[1] * 60.0 / bpm, s = n[2], hit = 0, got = 0.0}); vs.append(float(n[0]))
			b += n[1]
		end_t = b * 60.0 / bpm + .8; lo = vs.min() - 3.5; hi = vs.max() + 3.5; most = notes.size(); voice = notes[0].m; aim = voice; var ord := vs.duplicate(); ord.sort()
		for n in notes: n.lane = clampi(int(ord.find(n.m) * 4.0 / ord.size()), 0, 3)
		var last := -1.0; notes = notes.filter(func(n): var ok: bool = act == "song" or n.a - last > .27 or n.a == 0.0; last = n.a if ok else last; return ok); most = notes.size()
	else:
		title = "FIVE MINUTES"; bits = JOKES.duplicate(); bits.shuffle(); bits = bits.slice(0, 5); bits.insert(randi_range(1, 3), HECKLES.pick_random() + ["h"]); most = bits.size(); t = 0.0
	_place(); w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]; Au.play("claplet" if where != "home" else "open"); if where == "club": Au.play("cough", 1.0, -9)
func _place() -> void: ## him on the left, whatever he has to do on the right
	var p := w.player; var out := Vector3.BACK
	if where == "club" and w.inside:
		var s := Vector3(-3.2, 0, -5.0)
		for q in w.inside.layout: if q[0] == "cstage": s = Vector3(q[1], 0, q[2])
		spot = World.IN + s + Vector3(0, .34, .06)
	elif ROOMS.has(where) and w.inside:
		spot = World.IN + ROOMS[where].at; _rig()
	else: spot = home; out = -p.global_basis.z; out.y = 0; out = out.normalized()
	if _layer == 0: _layer = p.collision_layer; _mask = p.collision_mask
	p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.global_position = spot; p.rotation.y = atan2(-out.x, -out.z); if p.h.flex: p.h.flex.stop(); p.h.flex.feet = false
	p.h.wear("guitar" if act == "tune" else ""); p.h.play("guitar" if act == "tune" else "talk"); _cam(0.0); _grip(1.0)
	folk = []
	if w.inside and (where == "club" or ROOMS.has(where)):
		for h: Human in w.inside.people:
			if not is_instance_valid(h) or h == w.inside.folk.get("clerk"): continue
			folk.append([h, h.cur, h.rotation.y]); var d := spot - h.global_position; if not h.cur in Seat.SAT and not h.cur in ["use"]: h.rotation.y = atan2(-d.x, -d.z)
func _cam(dt: float) -> void:
	if ROOMS.has(where): _clear()
	if over and (where == "club" or ROOMS.has(where)): # from behind the curtain's edge: what he sees
		lens += dt; w.cam_over = [Transform3D(Basis(), spot + Vector3(1.35 - lens * .0, 1.72, -.72)).looking_at(spot + Vector3(-.75, .55, 3.4)), 58.0]; return
	lens += dt; var o := -w.player.global_basis.z; var side := o.cross(Vector3.UP); var wide := size.x / maxf(1.0, size.y) > 1.35; var far := (3.5 if where == "club" else 3.2) + .18 * sin(lens * .16); var c := spot + o * far + side * (.55 * sin(lens * .11)) + Vector3(0, 1.28, 0)
	var look := spot + Vector3(0, 1.12 if wide else .55, 0) + (Basis(Vector3.UP, atan2(o.x, o.z)) * Vector3(.92 if wide else 0.0, 0, 0)); w.cam_over = [Transform3D(Basis(), c).looking_at(look), 46.0]
func _leave() -> void:
	var p := w.player; _grip(0.0); w.cam_over = null; p.h.wear(""); p.h.play("idle"); p.global_position = home; p.rotation.y = turned; p.collision_layer = _layer; p.collision_mask = _mask
	if is_instance_valid(kit): kit.queue_free()
	for q in folk:
		if is_instance_valid(q[0]):
			q[0].visible = true; q[0].rotation.y = q[2]; if q[0].cur != q[1]: q[0].play(q[1])
	UI._close(self)
func _grip(k: float) -> void: ## one hand up on the stand when he sings
	if (where == "club" or kit) and act == "song" and stand == null and k > 0.0: stand = Node3D.new(); w.add_child(stand); stand.global_position = spot + Vector3(0, 1.16, .49)
	if stand: # the palm on the near side of the pole and the fingers round it
		w.player.h.grasp(0, stand, Vector3.ZERO, w.player.global_basis.x * .92 + w.player.global_basis.z * .38, k)
		if w.player.h.fing: w.player.h.fing.grip = "bat" if k > 0.0 else ""
	if stand and k <= 0.0: stand.queue_free(); stand = null
var stand: Node3D; var kit: Node3D
func _rig() -> void: ## a microphone, an amp and a coloured light, wherever there isn't a stage
	if kit: return
	kit = Node3D.new(); w.add_child(kit); kit.global_position = spot; var m := MK.new(); var d := Color("22242c"); var z := .49 # the stand
	m.cyl(Vector3(0, 0, z), Vector3(0, .025, z), .13, .12, 16, d); m.cyl(Vector3(0, .02, z), Vector3(0, 1.44, z), .011, .011, 8, Color("8f98a6")); m.cyl(Vector3(0, 1.43, z), Vector3(0, 1.50, z - .10), .016, .021, 10, d); m.ball(Vector3(0, 1.515, z - .125), Vector3(.030, .030, .034), Color("aab3c0"), 10, 8)
	m.box(Vector3(-.95, .27, -.12), Vector3(.62, .50, .28), d); m.box(Vector3(-.95, .24, .024), Vector3(.55, .34, .012), Color("4a5160")); m.box(Vector3(-.95, .455, .024), Vector3(.55, .055, .014), Color("c9ced8")); m.box(Vector3(-.95, .54, -.12), Vector3(.18, .03, .04), Color("3a3f4c"))
	for i in 5: m.cyl(Vector3(-1.15 + i * .1, .455, .03), Vector3(-1.15 + i * .1, .455, .048), .014, .012, 8, d)
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.0035)); kit.add_child(mi); var l := OmniLight3D.new(); l.light_color = (ROOMS[where].hue as Color).lerp(Color.WHITE, .35); l.light_energy = 1.1; l.omni_range = 4.0; l.position = Vector3(.9, 2.3, 1.2); kit.add_child(l)
func _clear() -> void: ## nobody's head in front of him
	if w.cam_over == null: return
	var a: Vector3 = w.cam_over[0].origin
	for q in folk:
		if not is_instance_valid(q[0]): continue
		var p2: Vector3 = q[0].global_position; var c := Geometry2D.get_closest_point_to_segment(Vector2(p2.x, p2.z), Vector2(a.x, a.z), Vector2(spot.x, spot.z)); q[0].visible = over or c.distance_to(Vector2(p2.x, p2.z)) > .62
var _mask := 0; var _layer := 0
func say(m: String, c := UI.TEAL, s := .8) -> void: msg = m; msg_c = c; msg_t = s
func finish() -> void:
	if over: return
	over = true; var v := clampf(score / maxf(1.0, most), 0.0, 1.0); if act != "joke": var bs: Dictionary = state().best; bs[act + title] = maxf(float(bs.get(act + title, 0.0)), v)
	if where != "home": Au.play("clap" if v > .5 else ("claplet" if v > .25 else "cough"), 1.0, -2.0 if v > .75 else -8.0)
	say("THEY LOVED IT" if v > .8 else ("GOOD SET" if v > .55 else ("IT'S OVER" if v > .3 else "TUMBLEWEED")), UI.ACID if v > .55 else UI.CORAL, 3.0); _grip(0.0); w.player.h.play("cheer" if v > .55 else "sad")
	if v > .55: for q in folk: if is_instance_valid(q[0]) and not q[0].cur in Seat.SAT: q[0].play("cheer")
	await get_tree().create_timer(2.2).timeout; done.emit(v)

func board() -> Rect2: var wide := size.x > size.y * 1.35; return Rect2(size.x * .50, 96, size.x * .50 - UI.margin(), size.y - 150) if wide else Rect2(UI.margin(), size.y * .52, size.x - UI.margin() * 2, size.y * .44)
func _process(dt: float) -> void:
	if w == null: return
	dt = minf(dt, .05); t += dt; msg_t -= dt; _cam(dt); queue_redraw(); w.player.velocity = Vector3.ZERO; w.player.global_position = spot
	for i in 4: flash[i] = maxf(0.0, flash[i] - dt * 5.0)
	if over: return
	match act:
		"tune":
			for n in notes:
				if n.hit == 0 and t > n.a + .17 * easy: n.hit = -1; streak = 0; mood = maxf(0, mood - .05); Au.play("pluck", pow(2.0, (n.m - 57 - 12) / 12.0) * .5, -20)
			if t > end_t: finish()
		"song": _sing(dt); if t > end_t: finish()
		"joke": _joke(dt)
func _tap(i: int) -> void: ## a finger on one of the four strings
	if over: return
	flash[i] = 1.0; var hit = null
	for n in notes: if n.hit == 0 and n.lane == i and absf(n.a - t) < .17 * easy and (hit == null or absf(n.a - t) < absf(hit.a - t)): hit = n
	if hit == null:
		Au.play("pluck", pow(2.0, ([57, 62, 65, 69][i] - 57 + .6) / 12.0), -16); streak = 0
		if t > -.3: score -= .12
	else:
		var d := absf(hit.a - t); hit.hit = 2 if d < .075 * easy else 1; score += 1.0 if hit.hit == 2 else .72; streak += 1; best = maxi(best, streak); mood = minf(1, mood + .03); Au.play("pluck", pow(2.0, (hit.m - 57) / 12.0), -3); Au.play("pluck", pow(2.0, (hit.m - 57 - 12) / 12.0), -13)
		if hit.hit == 2: say("CLEAN", UI.TEAL, .35)
		if streak > 0 and streak % 12 == 0: say("%d IN A ROW" % streak, UI.ACID, .9); Au.play("claplet", 1.0, -14)
func _sing(dt: float) -> void:
	voice = lerpf(voice, aim, 1.0 - exp(-dt * 13.0)); var n = null; var k := -1
	for i in notes.size(): if t >= notes[i].a and t < notes[i].a + notes[i].l: n = notes[i]; k = i; break
	if n == null: return
	var off := absf(voice - n.m); var good: float = 1.0 if off < .95 * easy else (.5 if off < 1.9 * easy else 0.0)
	if hold: n.got += good * dt / n.l; score += good * dt / n.l; mood = clampf(mood + (good - .35) * dt * .3, 0, 1)
	else: mood = maxf(0, mood - dt * .10)
	if hold and sung != k: sung = k; var m: float = n.m if off < .95 * easy else (n.m + signf(voice - n.m) * minf(off, 4.0) * .5); Au.play("aah", pow(2.0, (m - 57) / 12.0) if G.s.get("sex", 0) == 1 else pow(2.0, (m - 57 - 12) / 12.0), -4)
func _joke(dt: float) -> void:
	pt += dt
	match phase:
		"in": if pt > .8: _next()
		"set":
			var full: String = bits[at][0]; var was := typed; typed = mini(full.length(), int(pt * 34.0)); if typed / 4 != was / 4: Au.play("blip", .55 + randf() * .1, -22)
			if typed >= full.length() and pt > full.length() / 34.0 + .35: phase = "pick"; pt = 0.0; opts = [1, 2, 3]; opts.shuffle()
		"pick": if pt > 9.0: _land(0.0, "DEAD AIR")
		"wait": if pt > 1.9: _land(.25 if pick == 1 else 0.0, "TOO LATE")
		"after": if pt > 1.5: _next()
func _next() -> void:
	at += 1; pt = 0.0; typed = 0; pick = -1
	if at >= bits.size(): finish(); return
	heckle = bits[at].size() > 4; phase = "set"; sweet = randf_range(.62, 1.15); if heckle: Au.play("groan", 1.1, -8)
func _choose(i: int) -> void: pick = opts[i]; phase = "wait"; pt = 0.0; Au.play("tick")
func _land(v: float, m: String) -> void:
	score += v; mood = clampf(mood + (v - .45) * .4, 0, 1); phase = "after"; pt = 0.0; say(m, UI.ACID if v > .6 else UI.CORAL, 1.3)
	if v > .85: Au.play("laugh", 1.0, -1)
	elif v > .45: Au.play("titter", 1.0, -3)
	else: Au.play("cough" if randf() < .6 else "groan", 1.0, -6)
	if v > .85: for q in folk: if is_instance_valid(q[0]) and not q[0].cur in Seat.SAT and randf() < .5: q[0].play("cheer")
func _line(i: int) -> Rect2: var b := board(); var h := minf(84.0, (b.size.y - 190) / 3.0 - 10); return Rect2(b.position.x + 14, b.position.y + 176 + i * (h + 10), b.size.x - 28, h)
func _gui_input(e: InputEvent) -> void:
	var b := board()
	if act == "tune" and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
		if e is InputEventMouseButton and e.device == -1 and DisplayServer.is_touchscreen_available(): return # the same finger, twice
		if e.position.x > b.position.x: _tap(clampi(int((e.position.x - b.position.x) / b.size.x * 4.0), 0, 3))
	elif act == "song":
		if e is InputEventMouseButton: hold = e.pressed
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and hold): aim = lerpf(hi, lo, clampf((e.position.y - b.position.y - 20) / (b.size.y - 70), 0, 1))
	elif act == "joke" and e is InputEventMouseButton and e.pressed:
		if phase == "pick":
			for i in 3: if _line(i).has_point(e.position): _choose(i); return
		elif phase == "wait":
			var d := absf(pt - sweet); var good := 1.0 if d < .16 * easy else (.6 if d < .34 * easy else .2); _land(good if pick == 1 else good * .22, ("TIMING!" if good > .9 else ("NOT BAD" if good > .5 else "RUSHED IT" if pt < sweet else "TOO LATE")) if pick == 1 else ["WRONG LINE", "SILENCE", "OH DEAR"].pick_random())
		elif phase == "set" and pt > .3: pt = maxf(pt, bits[at][0].length() / 34.0)
func _unhandled_key_input(e: InputEvent) -> void: if e.pressed and not e.echo and act == "tune": var i := [KEY_D, KEY_F, KEY_J, KEY_K].find(e.keycode); if i >= 0: _tap(i)

func _draw() -> void:
	var s := size; var b := board(); var hue: Color = HUE[act]; var wide := s.x > s.y * 1.35; var ink := Color("0b1220")
	if over and where == "club": wide = false
	elif wide: draw_colored_polygon(PackedVector2Array([Vector2(b.position.x - 8, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(b.position.x - 74, s.y)]), Color(ink, .90)); draw_colored_polygon(PackedVector2Array([Vector2(b.position.x - 14, 0), Vector2(b.position.x - 7, 0), Vector2(b.position.x - 73, s.y), Vector2(b.position.x - 80, s.y)]), hue)
	else: draw_rect(Rect2(0, b.position.y - 14, s.x, s.y), Color(ink, .90)); draw_rect(Rect2(0, b.position.y - 18, s.x, 5), hue)
	var m := UI.margin(); UI.slab(self, Rect2(m - 14, 26, UI.F_TITLE.get_string_size(title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 46, 56), Color.BLACK, 10); draw_string(UI.F_TITLE, Vector2(m + 6, 68), title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, UI.PAPER)
	UI.slab(self, Rect2(m - 14, 92, 230, 20), Color.BLACK, 5); UI.slab(self, Rect2(m - 11, 95, 224 * mood, 14), UI.TEAL.lerp(UI.ACID, mood) if mood > .3 else UI.CORAL, 4); draw_string(UI.F_BOLD, Vector2(m - 8, 132), "THE ROOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UI.PAPER)
	match act if not (over and where == "club") else "":
		"tune": _strings(b, hue)
		"song": _ribbon(b, hue)
		"joke": _mic(b, hue)
	if t < 0.0 and act != "joke": var n := ceili(-t / .8); if n <= 3: draw_string(UI.F_TITLE, Vector2(b.position.x, b.get_center().y), str(n), HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 110, UI.PAPER)
	if msg_t > 0.0: var a := clampf(msg_t * 3.0, 0, 1); var tw := UI.F_TITLE.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x; var c := Vector2(s.x * .25 if wide else s.x * .5, s.y * (.80 if wide else .44)); UI.slab(self, Rect2(c.x - tw * .5 - 24, c.y - 40, tw + 48, 60), Color(0, 0, 0, a), 12); draw_string(UI.F_TITLE, Vector2(c.x - tw * .5, c.y + 6), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(msg_c, a))
func _strings(b: Rect2, hue: Color) -> void: # four strings running away from you
	var y1 := b.end.y - 66; var cols := [Color("4fb3d9"), Color("6fd0a0"), Color("f0c64a"), Color("ef7a5a")]; var cx := b.get_center().x
	var px := func(l: float, k: float) -> Vector2: var sq := lerpf(.44, 1.0, k); return Vector2(cx + (l - 2.0) * b.size.x * .25 * sq, lerpf(b.position.y, y1, k)) # k 0 far, 1 at the line
	draw_colored_polygon(PackedVector2Array([px.call(0.0, 0.0), px.call(4.0, 0.0), px.call(4.0, 1.12), px.call(0.0, 1.12)]), Color("16263c"))
	for i in 4: draw_colored_polygon(PackedVector2Array([px.call(i + .04, 0.0), px.call(i + .96, 0.0), px.call(i + .96, 1.12), px.call(i + .04, 1.12)]), Color(cols[i], .07 + flash[i] * .30)); draw_line(px.call(i + .5, 0.0), px.call(i + .5, 1.12), Color(cols[i], .55), 2.0 + flash[i] * 5.0, true)
	var bt := 60.0 / bpm; for j in 12: var q := (ceilf(t / bt) + j) * bt - t; if q < 2.0: draw_line(px.call(0.0, 1.0 - q / 2.0), px.call(4.0, 1.0 - q / 2.0), Color(1, 1, 1, .08), 2.0)
	for i in 4: var c: Vector2 = px.call(i + .5, 1.0); draw_circle(c, b.size.x * .072 + flash[i] * 7.0, Color.BLACK); draw_arc(c, b.size.x * .072 + flash[i] * 7.0, 0, TAU, 40, cols[i], 5.0, true)
	for n in notes:
		var q: float = (n.a - t) / 2.0; if q > 1.0 or n.hit > 0 or q < -.12: continue
		var c: Vector2 = px.call(n.lane + .5, 1.0 - q); var r := b.size.x * .062 * lerpf(.44, 1.0, 1.0 - q); draw_circle(c, r + 3, Color.BLACK); draw_circle(c, r, cols[n.lane] if n.hit == 0 else Color("56606c")); draw_circle(c, r * .45, Color(1, 1, 1, .85) if n.hit == 0 else Color("6a7480"))
	draw_string(UI.F_BOLD, Vector2(b.position.x, 58), "TAP EACH STRING AS THE NOTE REACHES THE RING", HORIZONTAL_ALIGNMENT_RIGHT, b.size.x, 18, Color(UI.PAPER, .8)); if streak > 3: draw_string(UI.F_TITLE, Vector2(b.position.x, 90), "x%d" % streak, HORIZONTAL_ALIGNMENT_RIGHT, b.size.x, 30, UI.ACID)
func _ribbon(b: Rect2, hue: Color) -> void: # the tune goes past; keep your finger on it
	var x0 := b.position.x + b.size.x * .22; var sp := b.size.x * .26; var yy := func(m: float) -> float: return lerpf(b.position.y + 20, b.end.y - 50, (hi - m) / (hi - lo))
	var th := (b.size.y - 70) / (hi - lo)
	for i in range(int(lo), int(hi) + 1): if i % 12 in [0, 2, 4, 5, 7, 9, 11]: draw_line(Vector2(b.position.x, yy.call(float(i))), Vector2(b.end.x, yy.call(float(i))), Color(1, 1, 1, .06), 1.0)
	var used := -1e9; var low := false # words that would run into each other step down a line
	for i in notes.size():
		var n = notes[i]; var a: float = x0 + (n.a - t) * sp; var z: float = a + n.l * sp - 4; if z < b.position.x or a > b.end.x: continue
		var y: float = yy.call(n.m); var r := Rect2(maxf(a, b.position.x), y - th * .95, minf(z, b.end.x) - maxf(a, b.position.x), th * 1.9); draw_rect(r, Color(hue, .85) if z > x0 else Color(hue.lerp(Color("30384a"), 1.0 - clampf(n.got, 0, 1)), .8)); draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), hue.lightened(.35))
		if n.s != "" and a > b.position.x - 4:
			low = a + 6 < used + 8 and not low; used = a + 6 + UI.F_BOLD.get_string_size(n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			draw_string(UI.F_BOLD, Vector2(a + 6, y + th * .95 + 24 + (24 if low else 0)), n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.PAPER if z > x0 else Color(UI.PAPER, .4))
	draw_line(Vector2(x0, b.position.y), Vector2(x0, b.end.y - 20), Color(1, 1, 1, .35), 3.0); var v := Vector2(x0, yy.call(voice)); draw_circle(v, 17, Color.BLACK); draw_circle(v, 13, UI.ACID if hold else Color("8a94a0"))
	if hold: for j in 3: draw_arc(v, 22 + j * 9 + 3 * sin(t * 12 + j), -.7, .7, 12, Color(UI.ACID, .7 - j * .2), 3.0, true)
	draw_string(UI.F_BOLD, Vector2(b.position.x, 58), "HOLD, AND FOLLOW THE TUNE UP AND DOWN", HORIZONTAL_ALIGNMENT_RIGHT, b.size.x, 18, Color(UI.PAPER, .8))
func _mic(b: Rect2, hue: Color) -> void:
	if at < 0 or at >= bits.size(): return
	draw_string(UI.F_BOLD, Vector2(b.position.x, 58), "%d OF %d" % [at + 1, bits.size()], HORIZONTAL_ALIGNMENT_RIGHT, b.size.x, 18, Color(UI.PAPER, .8)); var q: Array = bits[at]
	if heckle: draw_string(UI.F_TITLE, Vector2(b.position.x + 14, b.position.y + 26), "FROM THE BACK", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UI.CORAL)
	draw_multiline_string(UI.F_TITLE if heckle else UI.F_BOLD, Vector2(b.position.x + 14, b.position.y + (64 if heckle else 34)), (q[0] as String).left(typed), HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 28, 30, 4, UI.PAPER)
	if phase == "pick" or phase in ["wait", "after"]:
		for i in 3:
			var r := _line(i); var on: bool = opts[i] == pick; if phase != "pick" and not on: continue
			UI.slab(self, r, Color("1c2f49") if phase == "pick" else hue, 10); UI.slab(self, Rect2(r.position, Vector2(8, r.size.y)), hue, 3); var sz := 23; while sz > 15 and UI.F_BOLD.get_multiline_string_size(q[opts[i]], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 44, sz).y > r.size.y - 12: sz -= 1
			var hh := UI.F_BOLD.get_multiline_string_size(q[opts[i]], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 44, sz).y; draw_multiline_string(UI.F_BOLD, Vector2(r.position.x + 26, r.get_center().y - hh * .5 + UI.F_BOLD.get_ascent(sz)), q[opts[i]], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 44, sz, -1, UI.PAPER if phase == "pick" else Color("0b1220"))
	if phase == "wait": # the pause before it: tap when the ring closes on the gold
		var c := Vector2(b.get_center().x, b.end.y - 64); var gold := 34.0; var r := gold + (sweet - pt) * 88.0; draw_circle(c, 52, Color.BLACK); draw_arc(c, gold, 0, TAU, 44, UI.ACID, 9.0, true); if r > 2.0: draw_arc(c, r, 0, TAU, 44, UI.PAPER, 4.0, true)
		draw_string(UI.F_BOLD, Vector2(b.position.x, c.y - 74), "WAIT FOR IT. TAP WHEN THE RINGS MEET", HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 18, Color(UI.PAPER, .85))
	if phase == "pick": draw_rect(Rect2(b.position.x + 14, b.position.y + 160, (b.size.x - 28) * clampf(1.0 - pt / 9.0, 0, 1), 5), hue)
