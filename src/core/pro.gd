class_name Pro
extends RefCounted
## Making a living at a sport, as a player or as the one with the clipboard. Works off the same leagues as the paper and the bookies:
## what happens when he plays is what goes in the table. `Pro.open(w, "esp", true)` is the team room; `true` when he's sat where he can play from.
const J := { # what each sport needs, pays and calls things
	esp = {skill = "esports", mates = 4, squad = 7, pick = 5, need = 12, boss = 45, pay = [22.0, 120.0], win = [18.0, 110.0], play = "LOG ON FOR THE MATCH", room = "Team call", prize = 1800.0, fan = 1.0, early = 90,
		train = [["LANES", "Farming, trading blows, and not dying to the first thing you see"], ["FIGHTS", "Five against five, over and over, until it stops being a mess"], ["CALLS", "One voice at a time. It's harder than it sounds"]],
		style = [["Rush them", "End it before they've got going"], ["Slow squeeze", "Take everything that isn't nailed down, then the nails"], ["Bait and wait", "Look daft. Let them come. Don't be daft"]]},
	foot = {skill = "football", mates = 6, squad = 10, pick = 7, need = 6, boss = 45, pay = [15.0, 95.0], win = [15.0, 90.0], play = "KIT ON", room = "The dressing room", prize = 1200.0, fan = .8, early = 90,
		train = [["FINISHING", "Forty shots each. The hedge takes most of them"], ["SHAPE", "Standing in the right place. Duller than it sounds and it sounds dull"], ["FITNESS", "Laps. Then, as a treat, more laps"]],
		style = [["Press them", "In their faces from the whistle. Lungs permitting"], ["Keep the ball", "They can't score if they haven't got it"], ["Sit and break", "Everybody behind the ball, then run like you've left the oven on"]]},
	rug = {skill = "rugby", mates = 6, squad = 10, pick = 7, need = 6, boss = 45, pay = [18.0, 105.0], win = [16.0, 95.0], play = "BOOTS ON", room = "The changing room", prize = 1400.0, fan = .8, early = 90,
		train = [["CONTACT", "Hitting a bag. Then the bag's big brother"], ["HANDS", "Up and down the field in a line until nobody drops it"], ["FITNESS", "Hill sprints. The hill always wins"]],
		style = [["Up the middle", "Straight at them. Subtlety is for cricketers"], ["Out wide", "Quick hands, fast legs, find the grass"], ["Kick and chase", "Make them turn round. Nobody likes turning round"]]},
	golf = {skill = "golf", mates = 5, squad = 8, pick = 6, need = 6, boss = 45, pay = [22.0, 130.0], win = [20.0, 120.0], play = "ONTO THE FIRST TEE", room = "The locker room", prize = 1800.0, fan = .7, early = 90,
		train = [["LONG GAME", "A bucket of balls and a farmer who shouts"], ["SHORT GAME", "Chipping into an umbrella. It's harder than it sounds"], ["PUTTING", "Three feet, forty times, until it's boring. Boring is the point"]],
		style = [["Fire at the flag", "Fortune favours it. The pond also favours it"], ["Fairways and greens", "Dull golf. Dull golf wins"], ["Wind them up", "Slow walks, long looks, one cough"]]},
	cric = {skill = "cricket", mates = 10, squad = 14, pick = 11, need = 6, boss = 45, pay = [18.0, 105.0], win = [16.0, 95.0], play = "PAD UP", room = "The pavilion", prize = 1500.0, fan = .8, early = 90,
		train = [["NETS", "Batting till your hands sting"], ["LINE AND LENGTH", "One stump, one jumper laid on the pitch, two hours"], ["CATCHING", "High ones, low ones, and one in the nettles"]],
		style = [["Swing at it", "Boundaries or the pavilion. Usually both"], ["Ones and twos", "Run everything. They'll drop something eventually"], ["Bowl them out", "Fields up, bore them until they do something silly"]]}}
const NOUN := {esp = "MATCH"}
## Team-mates: [what they're like, what they say when you win, when you lose, when you were the reason]
const KIND := {
	calm = ["Never raises their voice. It's worse, somehow", ["That was tidy.", "We did the plan. The plan worked. Same again."], ["We'll watch it back. Not tonight.", "Two bad minutes in a good half hour. That's all it was."], ["That was the best I've seen you play. I don't say that. Ask the others."]],
	loud = ["Shouts. At everyone. Lovingly", ["GET IN! GET IN! My neighbour's banging on the wall and I DON'T CARE!", "WE'RE GOOD! WHEN DID WE GET GOOD?"], ["I'm not angry. I'm not. I've broken a chair, but I'm not angry.", "Right. RIGHT. We go again."], ["YOU ABSOLUTE WEAPON! I've told my mum about you!"]],
	dry = ["Says about nine words a week. They're usually funny", ["Well. That'll confuse people.", "I've had worse evenings."], ["On the bright side, it's over.", "My nan watched that. She's asked me to stop."], ["You were all right. Don't let it go to your head. It's a small head."]],
	keen = ["Has a spreadsheet. Would love to show you the spreadsheet", ["I've updated the spreadsheet! We're green! We've never been green!", "Statistically we should have lost that. I love that!"], ["I've found eleven things. Do you want them now, or in order?", "It's all in the numbers. The numbers are horrible."], ["Your numbers tonight broke a formula. I've had to add a column. You've got a column!"]],
	nerves = ["Brilliant. Sick in a bucket before every match", ["We won? Is it over? Can I look?", "I only felt faint twice!"], ["That was me. Was it me? It felt like me.", "I'm going to go and lie on the kitchen floor for a bit."], ["I stopped being scared about halfway in. That was you. Thanks."]]}
const FOLK := {esp = [["Priya", "Kestrel"], ["Owen", "Gravy"], ["Tunde", "Tundra"], ["Mei", "Lantern"], ["Callum", "Cal-Zone"], ["Sofia", "Saint"], ["Bartek", "Bartender"], ["Ines", "Inkwell"], ["Harvey", "HRV"], ["Zainab", "Zed"], ["Lowri", "Dragonfruit"], ["Femi", "Fathom"], ["Jools", "Joules"], ["Rosa", "Thorn"], ["Kit", "Caboodle"], ["Dougie", "Spanner"], ["Anya", "Nightbus"], ["Marcus", "Marquee"]],
	foot = [["Dean", "Deano"], ["Kwame", "The Postman"], ["Ollie", "Bins"], ["Yusuf", "Yuss"], ["Tommo", "Two Knees"], ["Carl", "Big Carl"], ["Nathan", "Not That Nathan"], ["Emeka", "Rocket"], ["Gareth", "Gaz"], ["Luca", "Prosecco"], ["Pawel", "The Wall"], ["Jamal", "Jambo"], ["Stu", "Stewpot"], ["Rhys", "Leeky"], ["Danny", "Late Danny"], ["Hari", "Curler"], ["Finn", "Fishfinger"], ["Bruno", "Pastry"]],
	rug = [["Owain", "Tractor"], ["Bryn", "Little Bryn"], ["Sione", "The Door"], ["Mack", "Ears"], ["Gethin", "Leek"], ["Dom", "Dominoes"], ["Rory", "Lamppost"], ["Tevita", "Tev"], ["Hamish", "Porridge"], ["Barnaby", "Barnstorm"], ["Fraser", "Freezer"], ["Ellis", "Greased Ellis"], ["Kurt", "Short Kurt"], ["Ned", "Head Down Ned"], ["Alfie", "Prop Forward Planning"], ["Zac", "Zigzag"]],
	golf = [["Clive", "Plus Fours"], ["Dermot", "Mulligan"], ["Priya", "Pin High"], ["Gordon", "Gordon's Alive"], ["Yusuf", "One Putt"], ["Maureen", "Mo the Pro"], ["Lachlan", "Shanks"], ["Kenji", "Quiet Ken"], ["Roz", "Sandbag"], ["Winston", "Win"], ["Percy", "Slow Play Percy"], ["Tilda", "Backspin"], ["Boyd", "The Banker"], ["Ola", "Long Ola"]],
	cric = [["Arthur", "Sir"], ["Imran", "Zip"], ["Colin", "Teapot"], ["Sanjay", "Sanj"], ["Barney", "Barn Door"], ["Neville", "Nev"], ["Tariq", "Metronome"], ["Hugo", "Third Helping"], ["Des", "Dessie"], ["Joel", "Windmill"], ["Mo", "Mo Knows"], ["Alec", "Smart Alec"], ["Perry", "Winkle"], ["Vik", "Vikram the Great"], ["Reg", "The Roller"], ["Toby", "Jug"], ["Kofi", "Safe Hands"], ["Will", "Wicket Will"]]}
## People who turn up for him: [name, who they are]
const FANS := [["Maureen", "seventy-one, Wyke Regis, never misses one"], ["Little Alfie", "nine, has made a banner"], ["Gaz from the chippy", "puts it on above the fryer"], ["Dr Osei", "listens in between patients"], ["Pearl and Dot", "twins, support opposite sides out of spite"], ["Night Bus Steve", "drives the last 10, honks when you win"]]
static var tests := {}
# ------------------------------------------------------------ what is kept
static func all_() -> Dictionary:
	if not G.s.has("pro"): G.s.pro = {}
	return G.s.pro
static func me(k: String) -> Dictionary: return all_().get(k, {}) ## his job in a sport, or empty
static func got(k: String) -> bool: return not me(k).is_empty()
static func rng(k: String, n: int, x := 0) -> RandomNumberGenerator: var r := RandomNumberGenerator.new(); r.seed = hash([League._seed(), k, n, x, "pro"]); return r
static func class_of(k: String, team: int) -> float: return clampf(.5 + League.form(k, League.next(k), team) * .28, .08, .95) ## how good a side is, 0 to 1
static func rating(k: String) -> float: return float(Rigs.lad("tl").e) if k == "esp" else 862.0 + G.lvl(J[k].skill) * 10.5
static func need(k: String, team: int) -> int: return int(snappedf(lerpf(900.0, 1480.0, class_of(k, team)), 10)) ## how good he has to be before they'll look at him
static func pay(k: String, team: int, role: int) -> Array: var c := class_of(k, team); var m: float = [1.0, 1.35, 1.8][role]; return [snappedf(lerpf(J[k].pay[0], J[k].pay[1], c) * m, 1), snappedf(lerpf(J[k].win[0], J[k].win[1], c) * m, 1)]
const ROLE := ["On trial", "First team", "Captain"]
static func side(k: String, i: int) -> String: return League.side(k, i)
static func people(k: String, team: int, n: int) -> Array: ## who else is there
	var r := rng(k, team); var l: Array = FOLK[k].duplicate(); var o := []; var c := class_of(k, team); var ks := KIND.keys()
	for i in n: var q: Array = l.pop_at(r.randi() % l.size()); o.append({n = q[0], tag = q[1], kind = ks[(i + team) % ks.size()], sk = clampf(c + r.randf_range(-.16, .16), .05, 1.0), bond = 30.0, legs = 100.0, mem = []})
	return o
static func fixture(k: String, r: int, team: int) -> Array: ## [which match of the round, who they've got, are we at home]
	var P := League.pairs(k, r)
	for i in P.size(): if int(P[i][0]) == team: return [i, int(P[i][1]), true]
	for i in P.size(): if int(P[i][1]) == team: return [i, int(P[i][0]), false]
	return [0, 0, true]
static func sign_(k: String, team: int, job := "player") -> void:
	var o: Dictionary = me(k) if got(k) else all_().get("old", {}).get(k, {}); all_()[k] = {team = team, job = job, role = 0, trust = 45.0, mates = people(k, team, J[k].mates if job == "player" else J[k].squad), n = 0, w = 0, best = 0, missed = 0, seen = League.next(k) - 1, fans = float(o.get("fans", 0.0)), sup = o.get("sup", []), drill = -1, lift = 0.0, sheet = o.get("sheet", []), since = int(G.s.day), last = {}, season = League.next(k) / League.rounds(k), here = 0, style = 0, earned = float(o.get("earned", 0.0))}
	var F: Dictionary = G.s.get("fan", {}); F[k] = team; G.s.fan = F
static func leave(k: String) -> void: var o := me(k); all_()[k] = {}; all_().get_or_add("old", {})[k] = {fans = o.get("fans", 0.0), sup = o.get("sup", []), sheet = o.get("sheet", []), earned = o.get("earned", 0.0)}; all_().erase(k)
# ------------------------------------------------------------ results that he had a hand in
static func over_key(k: String, r: int, i: int) -> String: return "%s:%d:%d" % [k, r, i]
static func write(k: String, r: int, i: int, a: int, b: int) -> void: G.s.get_or_add("wrote", {})[over_key(k, r, i)] = [a, b]
static func wrote(k: String, r: int, i: int) -> Array: return G.s.get("wrote", {}).get(over_key(k, r, i), [])
# ------------------------------------------------------------ the clock: reminders, and matches he didn't turn up for
static func hour() -> void:
	for k in J:
		var m := me(k); if m.is_empty(): continue
		var nx := League.next(k); var left := League.when(k, nx) - League.now(); var f := fixture(k, nx, int(m.team))
		if left <= 180 and left > 120: G.say("%s: %s at %s. Don't be late" % [side(k, int(m.team)), side(k, f[1]), Buses.hm(float(League.when(k, nx)))], UI.ACID)
		for r in range(int(m.seen) + 1, nx):
			if not League.over(k, r): break
			m.seen = r; _missed(k, m, r); if me(k).is_empty(): break
		if got(k): _season(k, m)
static func _missed(k: String, m: Dictionary, r: int) -> void:
	var f := fixture(k, r, int(m.team))
	if not wrote(k, r, f[0]).is_empty(): return
	m.missed = int(m.missed) + 1; m.trust = maxf(0.0, float(m.trust) - 18.0); for q in m.mates: q.bond = maxf(0.0, float(q.bond) - 5.0); q.mem.push_front({r = r, foe = f[1], t = "gone"}); if q.mem.size() > 5: q.mem.pop_back()
	if int(m.missed) >= 3:
		G.say("%s have let you go. Three matches, no sign of you" % side(k, int(m.team)), UI.CORAL); leave(k)
	else: G.say("You missed the match. %s have noticed" % side(k, int(m.team)), UI.CORAL)
static func _season(k: String, m: Dictionary) -> void: ## the end of a season, once
	var se := int((League.next(k) - 1) / League.rounds(k)); if not League.over(k, League.next(k) - 1): return
	if (League.next(k) - 1) % League.rounds(k) != League.rounds(k) - 1 or int(m.get("paid", -1)) == se: return
	m.paid = se; var t := League.table(k); var at := 0
	for i in t.size(): if int(t[i].i) == int(m.team): at = i
	var p: float = J[k].prize * [1.0, .45, .2][at] if at < 3 else 0.0; if int(m.here) < 4: p *= int(m.here) / 4.0
	m.here = 0; m.sheet.push_front([se, int(m.team), at + 1, m.job]); if p > 0.0: G.earn(snappedf(p, 1), false, true); m.earned = float(m.earned) + p
	if at == 0: Gig.famed(8.0); m.fans = float(m.fans) * 1.25 + 60.0
	G.say("Season over: %s finished %s%s" % [side(k, int(m.team)), League.nth(at + 1), ". Prize money %s" % G.gbp(snappedf(p, 1)) if p > 0.0 else ""], UI.ACID)
# ------------------------------------------------------------ the team room
static func open(w: World, k: String, here := false) -> void:
	hour()
	if not got(k): await _look(w, k); return
	while got(k):
		var m := me(k); var nx := League.next(k); var lv := League.live(k); var team := int(m.team); var late := lv >= 0 and int(m.seen) < lv and wrote(k, lv, fixture(k, lv, team)[0]).is_empty() and League.now() - League.when(k, lv) <= 25
		var r := lv if late else nx; var f := fixture(k, r, team); var left := League.when(k, r) - League.now(); var boss: bool = m.job == "boss"; var it := []; var ready: bool = left <= J[k].early; var when_ := "%s, %s" % [League.day_word(League.when(k, r)), Buses.hm(float(League.when(k, r)))]
		it.append({t = ("TAKE CHARGE" if boss else J[k].play) if ready else "NEXT: " + side(k, f[1]).to_upper(), id = "play", sub = ("They've started without you. Quick" if late else "%s v %s, %s" % ([side(k, team), side(k, f[1]), when_] if f[2] else [side(k, f[1]), side(k, team), when_])) if ready else when_, off = ready and not here and not boss, why = "You'd need to be sat at a machine" if k == "esp" else ("Get yourself down to the Rec" if k == "foot" else "Get yourself up to Hope Road"), col = UI.ACID if ready else UI.PAPER, right = "NOW" if ready else ""})
		it.append({t = "TRAINING" if boss else "PRACTISE WITH THEM", id = "drill", sub = "Done for today" if int(m.drill) == int(G.s.day) else "An hour and a half. Once a day. Makes the next one easier", off = int(m.drill) == int(G.s.day) or (not here and not boss)})
		it.append({t = "THE SQUAD" if boss else "THE TEAM", id = "mates", sub = ", ".join((m.mates as Array).map(func(q): return str(q.n)))})
		it.append({t = "WHO'S WATCHING", id = "fans", sub = _fans_word(float(m.fans)), right = str(int(m.fans))})
		it.append({t = "THE TABLE", id = "table", sub = "%s %s" % [side(k, team), League.nth(_place(k, team))]})
		it.append({t = "OTHER OFFERS", id = "offers", sub = "Who else might have you"}); it.append({t = "HAND IN YOUR NOTICE", id = "quit", sub = "They'll find somebody. They always do", col = UI.CORAL})
		var p := pay(k, team, int(m.role)); var j := await UI.menu(side(k, team), it, {hue = Color(League.S[k].col), sub = "%s   %s a match, %s for a win   %s" % ["In charge" if boss else ROLE[int(m.role)], G.gbp(p[0]), G.gbp(p[1]), _trust(float(m.trust))]}); if j < 0: return
		match it[j].id:
			"play":
				if not ready:
					if left > 300: await UI.note(side(k, f[1]), "%s. %s" % [when_, scout(k, r, f[1])]); continue
					if not await UI.yes("Wait for it?", "It starts at %s." % Buses.hm(float(League.when(k, r))), "WAIT", "NOT YET"): continue
					await UI.pass_time("Waiting for kick-off" if k != "esp" else "Waiting in the lobby", maxf(1.0, left - 5.0), {energy = -.5}); continue
				if boss: await take_charge(w, k, r)
				else: await play(w, k, r); if k != "esp" and w.inside == null: return # out on the grass now
			"drill": await _drill(k, m)
			"mates": await _mates(k, m)
			"fans": await _fans(k, m)
			"table": await _table(k)
			"offers": await _look(w, k)
			"quit": if await UI.yes("Walk away?", "You'd leave %s today. The fans you've made stay yours." % side(k, team), "I'M OFF", "STAY"): leave(k); return
static func _place(k: String, team: int) -> int:
	var t := League.table(k); for i in t.size(): if int(t[i].i) == team: return i + 1
	return 1
static func _table(k: String) -> void:
	var t := League.table(k); await UI.menu("The table", range(t.size()).map(func(i): var q: Dictionary = t[i]; return {t = "%d  %s" % [i + 1, side(k, q.i).to_upper()], sub = "Played %d   Won %d%s   Lost %d" % [q.p, q.w, "   Drew %d" % int(q.get("d", 0)) if League.S[k].draw else "", q.l], right = str(q.pts), tick = got(k) and int(me(k).team) == q.i}), {hue = Color(League.S[k].col), sub = League.S[k].lg})
static func _trust(t: float) -> String: return "On thin ice" if t < 20 else ("Finding your feet" if t < 50 else ("Trusted" if t < 80 else "First name on the sheet"))
static func _fans_word(n: float) -> String: return "Your mum, probably" if n < 10 else ("A few who know the name" if n < 100 else ("A corner of the internet" if n < 800 else ("They've got scarves" if n < 5000 else "You can't buy milk in peace")))
static func scout(k: String, r: int, foe: int) -> String: ## what he can tell about who they've got next
	var lv := G.lvl("ball"); var c := class_of(k, foe); var s := "They're %s." % ("in a bad way" if c < .3 else ("beatable" if c < .5 else ("decent" if c < .7 else "very good")))
	return s + (" Word is they like to %s." % (J[k].style[habit(k, r, foe)][0] as String).to_lower() if lv >= 12 else "")
static func habit(k: String, r: int, foe: int) -> int: return rng(k, foe, r / 4).randi() % 3 ## how they've been playing lately
# ------------------------------------------------------------ getting in
static func _look(w: World, k: String) -> void: ## who would have him
	var lv := G.lvl(J[k].skill); var e := rating(k); var boss_ok: bool = lv >= J[k].boss or (all_().get("old", {}).get(k, {}).get("sheet", []) as Array).size() >= 3
	if lv < J[k].need: await UI.note("Not yet", "Nobody signs a stranger. Get to %s level %d and they'll start answering your messages. You're on %d." % [DB.SKILLS[J[k].skill][0], J[k].need, lv]); return
	var job := "player"
	if boss_ok:
		var a := await UI.menu("What are you after?", [{t = "PLAY FOR THEM", sub = "You, on the team sheet"}, {t = "RUN THEM", sub = "Pick the side, pick the plan, take the blame"}], {hue = Color(League.S[k].col)}); if a < 0: return
		job = "player" if a == 0 else "boss"
	var order: Array = range(League.S[k].teams.size()); order.sort_custom(func(a, b): return class_of(k, a) < class_of(k, b)); var it := []; var now := int(me(k).get("team", -1)) if got(k) else -1; var tried: Dictionary = all_().get_or_add("tried", {})
	for i in order:
		var nd := need(k, i); var p := pay(k, i, 0); var key := "%s%d" % [k, i]; var wait := int(tried.get(key, -9)) + 4 - int(G.s.day); var why := "You're already there" if i == now else ("Try them again in %d day%s" % [wait, "" if wait == 1 else "s"] if wait > 0 else ("They want a rating of %d. You're on %d" % [nd, int(e)] if e < nd and job == "player" else ("They want level %d" % int(lerpf(J[k].boss, 85, class_of(k, i))) if job == "boss" and lv < int(lerpf(J[k].boss, 85, class_of(k, i))) and class_of(k, i) > .45 else "")))
		it.append({t = side(k, i).to_upper(), sub = why if why != "" else "%s. %s a match and %s for a win" % [League.nth(_place(k, i)), G.gbp(p[0]), G.gbp(p[1])], off = why != "", why = why, right = "" if why != "" else "TRY"})
	var j := await UI.menu("Who'll have you?", it, {hue = Color(League.S[k].col), sub = League.S[k].lg}); if j < 0: return
	var t: int = order[j]; tried["%s%d" % [k, t]] = int(G.s.day)
	if job == "boss":
		if await UI.yes(side(k, t), "They need somebody. You need a job. Nobody's asked for references.", "I'LL DO IT", "HANG ON"): sign_(k, t, "boss"); Au.play("level"); await UI.splash(side(k, t), "You're in charge. Good luck", UI.ACID, 2.0)
		return
	if not await UI.yes("A trial", "One match with %s, against people about as good as they are. Win, or lose looking good, and you're in." % side(k, t), "LET'S GO", "ANOTHER DAY"): return
	var res := await _match(w, k, class_of(k, t) * .85, people(k, t, J[k].mates), 0.0, "Trial for %s" % side(k, t), {us = t, foe = (t + 5) % League.S[k].teams.size(), gate = 6}); if res.get("early", false): tried.erase("%s%d" % [k, t]); return
	await UI.pass_time("On trial", 45, {energy = -5.0}); G.add_xp(J[k].skill, 40.0)
	if bool(res.get("win", false)) or shine(res) >= .5:
		sign_(k, t); Au.play("level"); await UI.splash("You're in", "%s. First match %s" % [side(k, t), League.day_word(League.when(k, League.next(k)))], UI.ACID, 2.2); var q: Dictionary = me(k).mates[0]; await UI.talk("%s \"%s\"" % [q.n, q.tag], ["So you're the new one.", KIND[q.kind][0] + ". That's what they'll tell you about me.", "Be on time. That's the whole secret."])
	else: await UI.note("Not this time", "They were nice about it, which is worse. Try them again in a few days.", UI.CORAL)
static func shine(r: Dictionary) -> float: ## how well he played, whatever the score
	if r.get("quit", false): return 0.0
	if r.has("rate"): return clampf((float(r.rate) - 5.6) / 3.4, 0.0, 1.0)
	var a := float(r.get("k", 0)) + .6 * float(r.get("a", 0)); var d := float(r.get("d", 0)); return clampf((.35 if r.get("mvp", false) else 0.0) + (a / maxf(1.0, d)) * .22, 0.0, 1.0)
# ------------------------------------------------------------ playing
static func _match(w: World, k: String, foe: float, mates: Array, lift: float, title: String, extra := {}) -> Dictionary:
	await UI.splash(title, "With %s" % ", ".join(mates.slice(0, 4).map(func(q): return str(q.tag))), Color(League.S[k].col), 1.8); var us := 0.0
	for q in mates: us += float(q.sk) + float(q.bond) * .0018
	us = us / maxf(1.0, mates.size()) + lift
	if k in ["foot", "cric", "rug", "golf"]:
		var op := {skill = clampf(foe, .08, .95), ours = clampf(us, .1, .95), mates = mates, gate = 30}.merged(extra, true).merged(tests, true); if k == "foot": return await Gameday.play(w, op)
		if k == "rug": return await Rugger.play(w, op)
		if k == "golf": return await Golf.play(w, op.merged({mode = "match"}, true))
		return await Wicket.play(w, op)
	return await Vg.boot(Towerline.new(), {ranked = true, skill = clampf(foe, .06, 1.0), ours = clampf(us, .1, 1.0), mates = mates.map(func(q): return str(q.tag))}.merged(tests, true))
static func play(w: World, k: String, r: int) -> void:
	var m := me(k); var team := int(m.team); var f := fixture(k, r, team); if not wrote(k, r, f[0]).is_empty(): return
	var left := League.when(k, r) - League.now(); if left > 0: await UI.pass_time("Warming up", left + 1.0, {energy = -1.0})
	if float(m.trust) < 12.0 and int(m.n) > 2: # left out
		await UI.note("You're on the bench", "Somebody else has your seat tonight. Practise with them and win it back.", UI.CORAL); m.seen = r; m.trust = float(m.trust) + 8.0; await UI.pass_time("Watching from the bench", J[k].early, {}); return
	var res := await _match(w, k, class_of(k, f[1]), m.mates, float(m.lift), "%s v %s" % [side(k, team), side(k, f[1])], {us = team, foe = f[1], gate = 20 + int(minf(100.0, float(m.fans) * .15))}); if res.get("early", false): res.quit = true
	var won: bool = res.get("win", false) and not res.get("quit", false); var sh := shine(res); var draw: bool = res.get("draw", false) and not res.get("quit", false); var close: bool = not won or absi(int(res.get("score", [0, 0])[0]) - int(res.get("score", [0, 0])[1])) < 9
	var us := 2 if won else (1 if sh > .4 else 0); var them := (1 if close else 0) if won else 2
	if k == "foot": us = int(res.score[0]) if res.has("score") and not res.get("quit", false) else 0; them = int(res.score[1]) if res.has("score") and not res.get("quit", false) else 3
	if k in ["cric", "rug", "golf"]:
		if res.get("quit", false): us = {cric = 74, rug = 0, golf = 1}[k]; them = {cric = 131, rug = 28, golf = 5}[k]
		else: us = int(res.score[0]); them = int(res.score[1])
	write(k, r, f[0], us if f[2] else them, them if f[2] else us); m.seen = maxi(int(m.seen), r); m.lift = 0.0
	await UI.pass_time("The rest of the night" if k == "esp" else "Showers, and the walk home", maxf(5.0, League.when(k, r) + int(League.S[k].len) - League.now() + 1.0), {energy = -3.0}); await after(k, m, r, f, won, sh, res)
static func after(k: String, m: Dictionary, r: int, f: Array, won: bool, sh: float, res: Dictionary) -> void: ## wages, who saw it and who'll remember it
	m.n = int(m.n) + 1; m.here = int(m.here) + 1; m.w = int(m.w) + int(won); m.missed = 0; var quit: bool = res.get("quit", false); var p := pay(k, int(m.team), int(m.role)); var cash: float = 0.0 if quit else (p[0] + (p[1] if won else 0.0)) * (Perk.w("fo_bonus", 1.15) if k == "foot" else 1.0); if cash > 0.0: G.earn(cash, false, true); m.earned = float(m.earned) + cash
	var star: bool = res.get("mvp", false); m.trust = clampf(float(m.trust) + (-30.0 if quit else (7.0 if won else (1.5 if res.get("draw", false) else -4.0)) + sh * 7.0), 0.0, 100.0); var up: float = J[k].fan * (3.0 + 9.0 * sh + (9.0 if won else 0.0) + (12.0 if star else 0.0)) * (.5 + 1.6 * class_of(k, f[1])) * (1.0 + float(m.fans) * .0016); if quit: up = -float(m.fans) * .08
	m.fans = maxf(0.0, float(m.fans) + up); Gig.famed(up * .02); G.add_xp(J[k].skill, (70.0 if won else 40.0) + sh * 50.0); G.add_xp("ball", 15.0); if Gig.state().has("n"): var by: Dictionary = Gig.state().get_or_add("by", {}); by[k] = float(by.get(k, 0)) + .5 + sh
	var note := {r = r, foe = f[1], t = "quit" if quit else ("star" if star else ("win" if won else ("carry" if sh > .5 else "loss"))), k = int(res.get("k", 0)), d = int(res.get("d", 0)), a = int(res.get("a", 0)), h = str(res.get("hero", ""))}; m.last = note
	for q in m.mates: q.bond = clampf(float(q.bond) + (-14.0 if quit else (3.0 if won else .5) + sh * 3.0), 0.0, 100.0); q.sk = clampf(float(q.sk) + .004, 0.0, 1.0); q.mem.push_front(note); if q.mem.size() > 5: q.mem.pop_back()
	await UI.report("Won it" if won else ("You walked out" if quit else ("Drew it" if res.get("draw", false) else "Lost it")), [["Against", side(k, f[1])], ["You", "%d kills, %d deaths, %d assists" % [note.k, note.d, note.a] if k == "esp" else str(res.get("line", ""))], ["Paid (into bank)", G.gbp(cash)], ["New followers", "%+d" % int(round(up))], ["%s now" % side(k, int(m.team)), League.nth(_place(k, int(m.team)))]], UI.TEAL if won else UI.CORAL, "Player of the match" if star else "")
	var q: Dictionary = m.mates[randi() % m.mates.size()]; var K_: Array = KIND[q.kind]; await UI.talk("%s \"%s\"" % [q.n, q.tag], [(K_[3] if star else (K_[1] if won else K_[2])).pick_random()] if not quit else ["You left. In the middle. We had to finish that %s." % ("with four" if k == "esp" else "one short")])
	if int(m.role) == 0 and int(m.n) >= 3 and float(m.trust) >= 50.0: m.role = 1; await _promo(k, m)
	elif int(m.role) == 1 and int(m.n) >= 12 and float(m.trust) >= 85.0: m.role = 2; await _promo(k, m)
	if not quit: await _fan_turns_up(k, m, note)
	G.save()
static func _promo(k: String, m: Dictionary) -> void: var p := pay(k, int(m.team), int(m.role)); Au.play("level"); await UI.splash(ROLE[int(m.role)], "%s a match now, %s for a win" % [G.gbp(p[0]), G.gbp(p[1])], UI.ACID, 2.2); Gig.famed(1.5 * int(m.role))
# ------------------------------------------------------------ the others
static func _drill(k: String, m: Dictionary) -> void:
	var T: Array = J[k].train; var j := await UI.menu("What do you work on?", T.map(func(q): return {t = q[0], sub = q[1]}), {hue = Color(League.S[k].col)}); if j < 0: return
	m.drill = int(G.s.day); await UI.pass_time("Practice", 90, {energy = -5.0}); m.lift = minf(.12, float(m.lift) + .035); m.trust = minf(100.0, float(m.trust) + 3.0); G.add_xp(J[k].skill if m.job == "player" else "ball", 45.0)
	for i in m.mates.size(): var q: Dictionary = m.mates[i]; q.sk = minf(1.0, float(q.sk) + (.012 if i % 3 == j else .005)); q.bond = minf(100.0, float(q.bond) + (4.0 if i % 3 == j else 1.5)); q.legs = maxf(20.0, float(q.legs) - 14.0)
	var b: Dictionary = m.mates[j % m.mates.size()]; UI.toast("%s got the most out of that." % b.n, UI.TEAL)
static func recall(k: String, q: Dictionary) -> String: ## what a team-mate brings up: the last few matches, as they happened
	for e in q.mem:
		var who := side(k, int(e.foe))
		match e.t:
			"star": return "I still think about you against %s.%s Nobody else %s was awake." % [who, " %d and %d." % [int(e.k), int(e.d)] if e.has("k") and k == "esp" else (" %d %s." % [int(e.k), (["goal", "goals"] if k == "foot" else (["try", "tries"] if k == "rug" else (["hole up", "holes up"] if k == "golf" else ["wicket", "wickets"])))[int(int(e.k) != 1)]] if int(e.get("k", 0)) > 0 else ""), "on that server" if k == "esp" else "on that pitch"]
			"carry": return "We lost to %s and it wasn't your fault. I want that written down somewhere." % who
			"gone": return "Where were you for %s? We had Dougie's cousin in. He's eleven. He was fine, actually." % who
			"quit": return "You walked out on us against %s. I'm not going to go on about it. I'm just going to mention it every time." % who
	if q.mem.is_empty(): return "We've not played together yet. I've %s." % ("watched your clips, though. All four" if k == "esp" else "seen you warm up, though. Brave")
	return "%s, eh. %s" % [side(k, int(q.mem[0].foe)), "I've had that on in the background all week. Us, winning." if q.mem[0].t == "win" else "I've not watched it back. I've thought about watching it back."]
static func _mates(k: String, m: Dictionary) -> void:
	while true:
		var M: Array = m.mates; var j := await UI.menu("The squad" if m.job == "boss" else "The team", M.map(func(q): return {t = "%s \"%s\"" % [q.n, q.tag], sub = KIND[q.kind][0], right = "%d" % int(float(q.sk) * 100.0)}), {hue = Color(League.S[k].col), sub = "The number is how good they are. They'd say it was higher"}); if j < 0: return
		var q: Dictionary = M[j]; var today := int(q.get("day", -1)) == int(G.s.day); var a := await UI.talk("%s \"%s\"" % [q.n, q.tag], ["We've done this today. Go outside."] if today else [recall(k, q)], {choices = ["See you on the night"] if today else ["We make a good pair, you and me", "What should I be doing better?", "You need to buck your ideas up"]}); if today or a < 0: continue
		q.day = int(G.s.day); var soft: bool = q.kind in ["nerves", "keen"]
		match a:
			0: q.bond = minf(100.0, float(q.bond) + 6.0); await UI.talk(q.n, ["Don't be weird about it." if q.kind == "dry" else ("I'M NOT CRYING. IT'S THE FAN. IT'S A DUSTY FAN." if q.kind == "loud" else "Yeah. We do, don't we?")])
			1: q.bond = minf(100.0, float(q.bond) + 3.0); G.add_xp(J[k].skill, 15.0); await UI.talk(q.n, ["Look at the map more. Everybody thinks they look at the map. Nobody looks at the map." if k == "esp" else "Watch it out of the hand. Not the bowler. The hand." if k == "cric" else "Read it from behind the hole as well. The grass lies one way and tells the truth the other." if k == "golf" else "Hit the line at pace or don't hit it. Nobody ever got tackled for going too fast." if k == "rug" else "Stop watching the ball. Watch where it's going to be."])
			2: q.bond = maxf(0.0, float(q.bond) - (12.0 if soft else 5.0)); q.sk = minf(1.0, float(q.sk) + (.0 if soft else .015)); await UI.talk(q.n, ["Oh. Right. Okay. Sorry." if soft else "Fair. Annoying. But fair."])
static func _fan_turns_up(k: String, m: Dictionary, e: Dictionary) -> void: ## a few of them become people he knows
	var S: Array = m.sup; var room := 1 if float(m.fans) >= 25 else 0; room += int(float(m.fans) >= 90) + int(float(m.fans) >= 250) + int(float(m.fans) >= 700) + int(float(m.fans) >= 1800) + int(float(m.fans) >= 4000)
	if S.size() < room: var l := FANS.filter(func(q): return not S.any(func(z): return z.n == q[0])); if not l.is_empty(): S.append({n = l[0][0], who = l[0][1], mem = []}); UI.toast("%s has started following you" % l[0][0], UI.TEAL)
	for z in S: z.mem.push_front(e); if z.mem.size() > 4: z.mem.pop_back()
static func _fans(k: String, m: Dictionary) -> void:
	while true:
		var S: Array = m.sup; if S.is_empty(): await UI.note("Nobody much", "Win a few. Play well in the ones you lose. They'll come."); return
		var j := await UI.menu("Who's watching", S.map(func(z): return {t = (z.n as String).to_upper(), sub = z.who}), {hue = Color(League.S[k].col), sub = "%d people know who you are. These ones write in" % int(m.fans)}); if j < 0: return
		var z: Dictionary = S[j]; var e: Dictionary = z.mem[0] if not z.mem.is_empty() else {}; var foe := side(k, int(e.foe)) if not e.is_empty() else ""; var l := "First time writing to anybody. Sorry. Keep going."
		match str(e.get("t", "")):
			"star": l = "I was THERE for %s. Well, I was on the sofa. But I was there. You were magic." % foe
			"win": l = "%s! Beaten! I've put it on the calendar, on the day it already happened." % foe
			"carry": l = "You deserved better than that against %s. I said so out loud. On a bus." % foe
			"loss": l = "Never mind about %s. I burnt a whole tray of chips watching it, so we've both had a night." % foe
			"boss": l = "Whatever you said to them before %s, say it again. Or don't. I can't tell if it helped." % foe
		var today := int(z.get("day", -1)) == int(G.s.day); var a := await UI.talk(z.n, [l], {choices = ["Leave it there"] if today else ["Write back properly", "Send them a signed photo", "Leave it"]}); if today or a < 0 or a == 2: continue
		z.day = int(G.s.day)
		if a == 0: G.s.needs.social = minf(100, G.s.needs.social + 8); m.fans = float(m.fans) + 2.0; G.add_xp("charisma", 12.0); UI.toast("%s has read it out to everybody they know." % z.n, UI.TEAL)
		elif G.pay(2.0): m.fans = float(m.fans) + 5.0 + float(m.fans) * .01; UI.toast("£2 on a stamp. It's going in a frame.", UI.TEAL)
# ------------------------------------------------------------ in charge
## Pick who plays, pick the plan, and make three decisions while it's going on. Each plan beats one and loses to another.
static func beats(a: int, b: int) -> int: return 0 if a == b else (1 if (a - b + 3) % 3 == 1 else -1)
const TURN := {esp = [
	["Ten minutes in. They've left the left side wide open.", ["Take it. All of you.", "It's a trap. Hold.", "Send one. See what happens."], [.5, .25, .4]], ["Your best player's just died doing something stupid. The call's gone quiet.", ["\"Next one. Heads up.\"", "Say nothing. Let it hang.", "\"What was THAT?\""], [.62, .35, .22]],
	["It's level. The big one's up in thirty seconds.", ["Fight for it", "Trade it for a tower", "Get behind them"], [.45, .55, .42]], ["You're ahead. They're all bored and brilliant.", ["Finish it now", "Take no chances", "Let them enjoy themselves"], [.52, .55, .25]], ["You're behind. There's eight minutes left in this.", ["Everything on one push", "Make it slow and horrible", "Split up, make them chase"], [.42, .5, .47]]],
	foot = [["Quarter of an hour gone. Their left back's got a stitch and he's hiding it badly.", ["Everything down that side", "Leave him. Save it for later", "Tell him you've noticed"], [.52, .42, .35]], ["Your striker's missed two you'd have scored in slippers.", ["\"Next one's yours.\"", "Say nothing. Look at the grass", "Warm somebody up, where they can see"], [.6, .36, .42]],
	["Level at half time. They're all looking at you. Somebody's peeling an orange.", ["Tell them they're better than this", "Change the shape", "Boot the bucket"], [.55, .5, .3]], ["One up, ten to go, and it's started to rain sideways.", ["Go and get another", "Bodies behind the ball", "Bring on the big one"], [.42, .56, .48]], ["One down. Your keeper's asking if he can come up for corners.", ["Let him", "Absolutely not", "Three up front and hope"], [.35, .48, .5]]],
	rug = [["Ten minutes in and their big lad's been through you twice.", ["Two on him, every time", "Go round him. He turns like a bus", "Send somebody bigger"], [.55, .54, .3]], ["You've a kick in front of the posts, or a run at the corner.", ["Take the points", "Go for the corner", "Ask who fancies it"], [.55, .42, .44]], ["Half time. Mud, steam, one missing boot.", ["Keep it simple. Hold the ball", "Throw it about. They're blowing", "Find the boot first"], [.54, .48, .5]], ["Your quickest is limping and says he isn't.", ["Off. Now", "Give him five minutes", "Move him inside"], [.58, .34, .48]], ["Two points down. Last scrum. Everybody's looking at you.", ["Straight over the top of them", "Wide, first time", "Drop goal"], [.5, .5, .34]]],
	golf = [["Your best player wants to go out last. So does your second best.", ["Best one last", "Best one first. Get a point up", "Let them toss for it"], [.55, .52, .4]], ["The wind's got up and your anchor's in two minds on the tee.", ["Iron. Keep it low", "Driver. Trust it", "Let them decide"], [.57, .44, .5]], ["Somebody's ball has moved in the rough. Only you saw.", ["Tell the referee", "Tell your player", "Look at a tree"], [.56, .52, .42]], ["All square with one match out there. Eight feet to win it.", ["Say nothing at all", "\"You've holed these all week\"", "Leave. You can't watch"], [.56, .5, .46]], ["Their captain's walking very, very slowly.", ["Walk slower", "Ask the referee for a clock", "Whistle"], [.5, .56, .46]]],
	cric = [["You've won the toss. It's cloudy. Everybody has an opinion.", ["Bowl. Look at that sky", "Bat. Runs on the board", "Ask the oldest person here"], [.55, .48, .52]], ["Ten overs gone and your opener has eleven. He's having a lovely time.", ["Send word: get on with it", "Leave him. Wickets in hand", "Send the drinks out with a look"], [.5, .44, .54]], ["Their big hitter's in and he's already lost a ball in the allotments.", ["Slow one, wide of him", "Fastest you've got", "Everybody on the rope"], [.56, .4, .5]], ["Tea. There's a lemon drizzle. Focus is slipping.", ["One slice each, then talk", "Tea after we've won", "Let them have it"], [.58, .32, .44]], ["Eight an over needed and two new batters at the crease.", ["Ones and twos. It'll come", "Swing from the hip", "Tell them it's only six"], [.5, .4, .54]]]}
static func take_charge(w: World, k: String, r: int) -> void:
	var m := me(k); var team := int(m.team); var f := fixture(k, r, team); var foe: int = f[1]; var hue := Color(League.S[k].col); if not wrote(k, r, f[0]).is_empty(): return
	var M: Array = m.mates; var sel: Array = range(M.size()); sel.sort_custom(func(a, b): return _fit(M[a]) > _fit(M[b])); sel = sel.slice(0, J[k].pick); var st := int(m.style)
	while true:
		var it := [{t = "SEND THEM OUT", sub = "%d picked of %d" % [sel.size(), J[k].pick], off = sel.size() != J[k].pick, col = UI.ACID}, {t = "THE PLAN: " + (J[k].style[st][0] as String).to_upper(), sub = J[k].style[st][1]}]
		for i in M.size(): it.append({t = "%s \"%s\"" % [M[i].n, M[i].tag], sub = "Skill %d   %s" % [int(float(M[i].sk) * 100), "Fresh" if float(M[i].legs) > 75 else ("Tired" if float(M[i].legs) > 45 else "Running on toast")], tick = i in sel, right = "IN" if i in sel else ""})
		var j := await UI.menu("Team sheet", it, {hue = hue, sub = "%s. %s" % [side(k, foe), scout(k, r, foe)]}); if j < 0: return
		if j == 0: break
		if j == 1: st = (st + 1) % 3
		elif (j - 2) in sel: sel.erase(j - 2)
		elif sel.size() < J[k].pick: sel.append(j - 2)
	m.style = st; var left := League.when(k, r) - League.now(); if left > 0: await UI.pass_time("The wait", left + 1.0, {energy = -.5})
	var us := 0.0; for i in sel: us += _fit(M[i])
	us /= sel.size(); var edge := (us - class_of(k, foe)) * 2.6 + beats(st, habit(k, r, foe)) * .55 + float(m.lift) * 4.0 + (float(m.trust) - 50.0) * .006 + (.15 if f[2] else 0.0) + G.lvl("ball") * .006 + Perk.p("ba_shape", .18)
	await UI.splash("%s v %s" % [side(k, team), side(k, foe)], J[k].style[st][0], hue, 1.8); var T: Array = TURN[k].duplicate(); T.shuffle()
	for q in T.slice(0, 3):
		var a := await UI.menu("What do you do?", (q[1] as Array).map(func(z): return {t = z}), {hue = hue, info = q[0], back = false, w = .56}); a = clampi(a, 0, 2); var ok := randf() < float(q[2][a]) + G.lvl("ball") * .003 + Perk.p("ba_talk", .12); edge += .42 if ok else -.3; UI.toast(["That worked. Look calm.", "They've listened. Good Lord."].pick_random() if ok else ["That's not worked.", "Nobody say anything."].pick_random(), UI.TEAL if ok else UI.CORAL)
	var won := randf() < 1.0 / (1.0 + exp(-1.25 * edge)); var them := (1 if randf() < .5 - edge * .12 else 0) if won else 2; var we := 2 if won else (1 if randf() < .5 + edge * .12 else 0); var level := false
	if League.S[k].draw: level = randf() < .24 * exp(-.3 * edge * edge); if level: won = false; we = [0, 1, 1, 2][randi() % 4]; them = we
	if k == "golf": them = 3 if level else [2, 2, 1, 1, 0][randi() % 5]; we = 6 - them; if not won and not level: var sw := we; we = them; them = sw
	if k == "rug": var lose := [0, 5, 7, 10, 12, 14, 17, 19][randi() % 8] as int; var more := [2, 3, 5, 7, 10, 12][randi() % 6] as int; we = lose + (more if won else 0); them = lose + (0 if won or level else more)
	if k == "cric": var lose := randi_range(96, 172); var more := [2, 5, 9, 14, 22, 37][randi() % 6] as int; we = lose + (more if won else 0); them = lose + (0 if won else more)
	write(k, r, f[0], we if f[2] else them, them if f[2] else we); m.seen = maxi(int(m.seen), r); m.lift = 0.0
	for i in M.size(): M[i].legs = clampf(float(M[i].legs) + (-22.0 if i in sel else 30.0), 10.0, 100.0); M[i].bond = clampf(float(M[i].bond) + ((3.0 if won else 0.0) if i in sel else -2.0), 0.0, 100.0)
	await UI.pass_time("The rest of the match", maxf(5.0, League.when(k, r) + int(League.S[k].len) - League.now() + 1.0), {energy = -2.0}); m.n = int(m.n) + 1; m.here = int(m.here) + 1; m.w = int(m.w) + int(won); m.missed = 0; var p := pay(k, team, 1); var cash: float = p[0] + (p[1] if won else 0.0); G.earn(cash, false, true); m.earned = float(m.earned) + cash
	m.trust = clampf(float(m.trust) + (8.0 if won else (0.0 if level else -7.0)), 0.0, 100.0); var up: float = J[k].fan * (14.0 if won else 3.0) * (.5 + class_of(k, foe)); m.fans = float(m.fans) + up; G.add_xp("ball", 60.0 if won else 35.0); G.add_xp(J[k].skill, 25.0); Gig.famed(up * .02); await _fan_turns_up(k, m, {r = r, foe = foe, t = "boss"})
	await UI.report("Won it" if won else ("Drew it" if level else "Lost it"), [["Score", "%d - %d" % [we, them]], ["Against", side(k, foe)], ["Their plan", J[k].style[habit(k, r, foe)][0]], ["Paid (into bank)", G.gbp(cash)], ["%s now" % side(k, team), League.nth(_place(k, team))]], UI.TEAL if won else UI.CORAL, "")
	if float(m.trust) <= 0.0: await UI.note("A quiet word", "They've asked for your %s back. You'll get another job. Everybody in this business does." % ("lanyard" if k == "esp" else "whistle"), UI.CORAL); leave(k)
	G.save()
static func _fit(q: Dictionary) -> float: return float(q.sk) * (.72 + .28 * float(q.legs) / 100.0) + float(q.bond) * .0008
