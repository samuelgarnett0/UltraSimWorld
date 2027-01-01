class_name Dates
extends Node3D
## Plans with people: what, where and when, chosen by him or by them. They turn up, and they notice if he doesn't. Also the phone ringing out of the blue.
const PLAN := { # what, place, needs opening hours, cost, minutes, needs, what he gets better at
	coffee = ["Coffee", "cafe", 6.4, 45, {social = 16.0, hunger = 8.0, energy = 6.0}, {charisma = 20}], chips = ["Fish and chips", "chippy", 17.0, 60, {social = 16.0, hunger = 50.0}, {charisma = 18}], pint = ["A pint", "pub", 9.6, 90, {social = 22.0, energy = -6.0}, {charisma = 24}],
	club = ["A night out", "club", 24.0, 150, {social = 30.0, energy = -24.0, hygiene = -12.0}, {charisma = 40, fitness = 15}], shop = ["Clothes shopping", "clothes", 0.0, 70, {social = 16.0, energy = -5.0}, {charisma = 26}], gym = ["The gym", "gym", 5.0, 70, {social = 12.0, energy = -16.0, hygiene = -18.0}, {fitness = 60, strength = 60}],
	games = ["The arcade", "arcade", 0.0, 100, {social = 20.0, energy = -6.0}, {charisma = 26}], books = ["Studying together", "library", 0.0, 90, {social = 12.0, energy = -8.0}, {academics = 80}], walk = ["A walk in the park", "park", 0.0, 50, {social = 15.0, energy = -3.0}, {fitness = 14}]}
const ASKS := {games = "Arcade. I've got a pocket full of change and a score to settle.", coffee = "Coffee? My treat if you can prove you've had a worse week.", chips = "I need chips. I need somebody to stop me having two portions.", pint = "Pub. I've got a story and it needs an audience.", club = "We're going out. No arguing. Wear something that isn't that.", shop = "I've got a thing on Saturday and nothing to wear. Come and be honest with me.", gym = "I've signed up for the gym and I'm frightened. Come with me?", books = "I've got an exam and no willpower. Library?", walk = "It's not raining. Quick, before it notices."}
const PARCEL := [["a cake box", "Whatever you do, don't tilt it."], ["my nan's glasses", "She's been watching the radio."], ["a set of keys", "I've been sat on the step since dinner."], ["a birthday present", "Don't shake it. It's fragile. It might be alive."], ["some paperwork", "It's dull and it's urgent. The worst kind."]]
var w: World; var man: Human; var man_of := ""; var _t := 0.0; var next_call := -1.0
static var on := false # it is a proper date, and it has started
func setup(world: World) -> void:
	on = false; w = world; var a: Array = w.town.shops.filter(func(x): return x.k == "arcade"); if not a.is_empty(): w.town.places["arcade"] = {name = a[0].name, pos = a[0].pos, out = a[0].out, kind = "arcade", b = int(a[0].b)}
static func all() -> Array:
	if not G.s.has("dates"): G.s.dates = []
	return G.s.dates
static func now() -> float: return float(G.s.day) * 1440.0 + float(G.s.min)
static func who(id: String) -> Dictionary: return Cabs.mate(id)
static func first(id: String) -> String: return str(who(id).get("name", "?")).split(" ")[0]
static func like(id: String, pts: float) -> void:
	if id.begins_with("f:"): G.bond(id.substr(2), pts * .16)
	elif G.s.known.has(id): Folk.like(G.s.known[id], pts)
static func when(at: float) -> String:
	var d := int(at / 1440.0) - int(G.s.day); var m := int(fmod(at, 1440.0)); return "%s at %02d:%02d" % ["today" if d == 0 else ("tomorrow" if d == 1 else ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][G.weekday(int(at / 1440.0))]), m / 60, m % 60]
static func has(id: String) -> bool: return all().any(func(q): return q.who == id)

## Half hours when the place is open and he could get there
static func slots(plan: String, from: float) -> Array:
	var o := []; var t := ceilf((from + 50.0) / 30.0) * 30.0
	while o.size() < 60 and t < from + 1440.0 * 3:
		var hh := fmod(t, 1440.0) / 60.0; var kk: String = PLAN[plan][1]; var h: Array = Hours.on(kk, {}, int(t / 1440.0)) if Hours.keeps(kk) else [8.0, 20.0]
		if h.is_empty(): t += 30.0; continue
		var lo: float = h[0]; var hi: float = minf(h[1], 25.0) - float(PLAN[plan][3]) / 60.0
		if plan == "club": hi = 24.0
		if hh >= maxf(lo, 8.0) and hh <= hi and not all().any(func(q): return absf(q.at - t) < 75.0): o.append(t)
		t += 30.0
	return o
static func add(id: String, plan: String, at: float, by_me: bool, app := false) -> Dictionary:
	var q := {who = id, plan = plan, at = at, place = PLAN[plan][1], by = by_me, app = app, st = 0}; all().append(q); all().sort_custom(func(a, b): return a.at < b.at); return q
## He asks. True once it's arranged
static func arrange(ww: World, id: String, app := false) -> bool:
	if has(id): UI.toast("You've already got something arranged.", UI.MUTE); return false
	var m := who(id); var f := first(id); var ks := PLAN.keys().filter(func(k): return ww.town.places.has(PLAN[k][1])); var it := []
	for k in ks: it.append({t = (PLAN[k][0] as String).to_upper(), sub = ww.town.places[PLAN[k][1]].name, right = "about " + G.gbp(PLAN[k][2]) if PLAN[k][2] > 0 else "FREE"})
	it.append({t = "LET THEM CHOOSE", col = UI.ACID}); var i := await UI.menu("What do you fancy?", it, {look = m.look, hue = UI.BLUE, sub = f}); if i < 0: return false
	if i == ks.size(): return await _offer(ww, id, ks.pick_random(), "\"Hm. How about this, then?\"", app)
	var k: String = ks[i]; var s := slots(k, now()); if s.is_empty(): return false
	var pick := []; for j in [0, 2, 5, 10, 18, 26]: if j < s.size(): pick.append(s[j])
	it = []; for t in pick: it.append({t = when(t).to_upper()}); it.append({t = "WHENEVER SUITS THEM", col = UI.ACID})
	var j := await UI.menu("When?", it, {look = m.look, hue = UI.BLUE, sub = "%s, %s" % [PLAN[k][0], ww.town.places[PLAN[k][1]].name]}); if j < 0: return false
	if j == pick.size(): return await _offer(ww, id, k, "\"Let me look.\"", app)
	if randf() < .16 and m.rel < 60: # that time's no good
		var t2: float = s[mini(s.size() - 1, s.find(pick[j]) + 3 + randi() % 6)]; if await UI.talk(f.to_upper(), ["I can't do then. What about %s?" % when(t2)], {look = m.look, col = UI.BLUE, choices = ["That works", "Leave it, then"]}) != 0: return false
		pick[j] = t2
	add(id, k, pick[j], true, app); _said(ww, id, k, pick[j]); return true
static func _said(ww: World, id: String, k: String, at: float) -> void: Au.play("good"); UI.toast("%s, %s, %s." % [first(id), ww.town.places[PLAN[k][1]].name, when(at)], UI.TEAL)
static func _offer(ww: World, id: String, k: String, line: String, app := false) -> bool: ## their idea of a place and a time
	var s := slots(k, now()); if s.is_empty(): return false
	var at: float = s[mini(s.size() - 1, 1 + randi() % 8)]; var m := who(id)
	while true:
		var c := await UI.talk(first(id).to_upper(), [line, "%s, %s. %s?" % [PLAN[k][0], ww.town.places[PLAN[k][1]].name, when(at).capitalize()]], {look = m.look, anim = "phone", col = UI.BLUE, choices = ["See you there", "Could we make it later?", "I can't, sorry"]})
		if c == 0: add(id, k, at, false, app); _said(ww, id, k, at); return true
		if c != 1: UI.toast("%s: \"No worries. Another time.\"" % first(id), UI.MUTE); return false
		at = s[mini(s.size() - 1, s.find(at) + 5)]; line = "\"Alright. Later's fine.\""
	return false

# ------------------------------------------------------------ the day itself
static func soon() -> Dictionary: ## the one he should be on his way to
	for q in all(): if q.at - now() < 75.0 or q.plan == "errand": return q
	return {}
static func mark(ww: World) -> Vector3: var q := soon(); return Vector3.INF if q.is_empty() else ww.town.places[q.place if q.get("st", 0) != 0 or not q.has("from") else q.from].pos
static func title() -> Array: var q := soon(); return [] if q.is_empty() else ["%s: %s" % [first(q.who), what(q)], when(q.at)]
static func what(q: Dictionary) -> String: return PLAN[q.plan][0] if q.plan != "errand" else "an errand"
func spot(q: Dictionary) -> Transform3D:
	var p: Dictionary = w.town.places[q.place]; var out: Vector3 = p.out; var s := Vector3(out.z, 0, -out.x); var at: Vector3 = p.pos + out * 1.5 + s * 2.1; at.y = Town.height(at.x, at.z); return Transform3D(Basis(Vector3.UP, atan2(-out.x, -out.z)), at)
func tick(dt: float) -> void:
	_t += dt; if _t < .4: return
	_t = 0.0; var t := now(); var me := w.outside_pos()
	for q in all().duplicate():
		if q.at - t < 60.0 and not q.has("told"):
			q.told = true; G.s.flags.gps = "goal"; Au.play("beep"); UI.toast("%s, %s, %s. It's on your map." % [first(q.who), w.town.places[q.place].name, when(q.at)], UI.TEAL)
		if t > q.at + 40.0:
			all().erase(q); if q.plan == "errand": like(q.who, -4.0); UI.toast("%s: \"Never mind. I sorted it.\"" % first(q.who), UI.MUTE)
			else: like(q.who, -9.0); UI.toast("%s: \"%s\"" % [first(q.who), ["I waited forty minutes.", "Are you alright? I've gone home.", "Right. Noted."].pick_random()], UI.CORAL)
	var q := soon(); var need: bool = not q.is_empty() and q.at - t < 25.0 and (q.plan != "errand" or q.st == 1) and w.inside == null; if not q.is_empty() and q.plan == "errand" and q.st == 1 and w.inside == null: need = true
	var x := spot(q) if need else Transform3D(); if need and x.origin.distance_to(me) > 80.0: need = false
	if man and (not need or man_of != q.who): man.queue_free(); man = null; man_of = ""
	if need and man == null: man = Human.make(who(q.who).look, 1); add_child(man); man.global_transform = x; man.play(["idle", "phone", "idle2"].pick_random()); man_of = q.who
	_rings(t)
func ctx(pp: Vector3) -> Array:
	var q := soon(); if q.is_empty(): return []
	if man and man.global_position.distance_to(pp) < 2.8: return [["MEET " + first(q.who).to_upper(), "date", null, UI.ACID, what(q)]]
	if q.plan == "errand" and q.st == 0 and (w.town.places[q.from].pos as Vector3).distance_to(pp) < 4.0: return [["PICK IT UP", "date", null, UI.ACID, str(q.thing).capitalize()]]
	return []
func meet() -> void:
	var q := soon(); if q.is_empty(): return
	var m := who(q.who); var f := first(q.who); var o := {look = m.look, col = UI.BLUE}
	if q.plan == "errand":
		if q.st == 0: q.st = 1; w.player.h.play("pick", 1.0, true); Au.play("paper"); UI.toast("Got it. Now to %s." % w.town.places[q.place].name, UI.TEAL); return
		man.play("talk"); await UI.talk(f.to_upper(), [["You absolute star. Here, for your trouble.", "I owe you. Well, I did. Here."].pick_random()], o); all().erase(q); G.earn(q.pay, q.get("bent", false)); like(q.who, 8.0); G.add_xp("charisma", 20)
		if q.get("bent", false) and randf() < .08: w.report("Supplying controlled drugs", 1.0, 10.0)
		return
	man.play("wave" if man.ap.has_animation("wave") else "talk"); var late := now() - float(q.at); var P: Array = PLAN[q.plan]; all().erase(q)
	on = bool(q.get("app", false)) or int(G.s.known.get(q.who, {}).get("ro", 0)) > 0
	if on: Au.music("date")
	var hi := "You came!" if late < 5.0 else ("There you are. I was about to ring." if late < 20.0 else "I'd nearly given up on you.")
	if q.app: hi = "Oh, good. You look like your photo."
	await UI.talk(f.to_upper(), [hi], o); var pts := 10.0 - clampf(late * .2, 0, 6); var cost: float = P[2]; var skint := false
	if cost > 0.0:
		if not G.can_pay(cost): # nothing gets done for free
			skint = true
			if m.rel >= 30.0: await UI.talk(f.to_upper(), ["You've come out with no money? Put it away. I'll get these.", "You're getting the next one."], o); pts -= 3.0; skint = false
			else: await UI.talk(f.to_upper(), ["You haven't got any money.", "Right. We'll have a walk, then."], o); pts -= 6.0
		else:
			var c := await UI.talk(f.to_upper(), ["Shall we go in?"], o.merged({choices = (["I'll get these (%s)" % G.gbp(cost * 1.6)] if G.can_pay(cost * 1.6) else []) + ["Go halves (%s)" % G.gbp(cost)]})); if not G.can_pay(cost * 1.6): c = 1
			G.pay(cost * 1.6 if c == 0 else cost); if c == 0: pts += 3.0
	if q.plan == "games": await _arcade(q, m, f, pts); return
	var K: Dictionary = PLAN.walk[4] if skint else P[4]
	if not str(q.who).begins_with("f:"): var p: Dictionary = G.s.known[q.who]; if int(p.st) < Folk.kd_of(p).story.size() and p.rel >= 20: await Folk.chapter(p, o)
	await UI.pass_time("With %s" % f, 40 if skint else P[3], K); for s in (P[5] if not skint else {}): G.add_xp(s, P[5][s])
	await UI.talk(f.to_upper(), [["I needed this. It's been a week.", "You're easy company, you know that?", "Same again soon?", "I haven't laughed like that since the regatta.", "Right. I've got to go and be sensible."].pick_random()], o); like(q.who, pts)
	if not str(q.who).begins_with("f:"): var p: Dictionary = G.s.known[q.who]; p.last = int(G.s.day); if q.app and p.ro == 0: p.ro = 1
	if man: man.queue_free(); man = null; man_of = ""
	on = false

# ------------------------------------------------------------ the arcade, properly: they come in with him and play whatever he plays
var with := {}; var trail := []; var talk_at := 0.0
func _arcade(q: Dictionary, m: Dictionary, f: String, pts: float) -> void:
	await UI.talk(f.to_upper(), ["Loser buys the chips. That's the law."], {look = m.look, col = UI.BLUE})
	if man: man.queue_free(); man = null; man_of = ""
	var P: Dictionary = w.town.places[q.place]; var sh: Array = w.town.shops.filter(func(x): return x.k == "arcade" and x.pos.distance_to(P.pos) < 3.0)
	Booth.mate = {id = q.who, name = f, look = m.look, tally = [0, 0], goes = 0, toys = 0}; with = {q = q, m = m, f = f, pts = pts, t0 = now(), app = q.app}
	await w.go_in("arcade", sh[0] if not sh.is_empty() else P); _join(); UI.toast("Pick a machine. %s plays too." % f, UI.TEAL)
func _join() -> void:
	if w.inside == null or with.is_empty(): return
	var h := Human.make(with.m.look, 1); w.inside.add_child(h); h.global_position = w.player.global_position + Vector3(.75, 0, .1); h.rotation.y = w.player.rotation.y; h.play("idle"); with.h = h; trail = [h.global_position]; talk_at = 9.0
func beside(dt: float) -> void: ## walks where he walked, so never through anything
	if not with.has("h"): return
	if w.inside == null or w.in_key != "arcade": _bye(); return
	var h: Human = with.get("h"); if h == null or not is_instance_valid(h): return
	var me := w.player.global_position; if trail.is_empty() or me.distance_to(trail[-1]) > .22: trail.append(me)
	var far := h.global_position.distance_to(me); var go := far > (1.25 if with.get("on", false) else 1.7); with.on = go
	if go and not trail.is_empty():
		var to: Vector3 = trail[0]; to.y = h.global_position.y; var v := clampf(maxf(w.player.velocity.length() + .6, far * .95), 1.6, 4.8); h.global_position = h.global_position.move_toward(to, v * dt); var d := to - h.global_position
		if d.length() < .12: trail.pop_front()
		else: h.rotation.y = lerp_angle(h.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 9.0))
		h.play("run" if v > 3.0 else "walk")
	else:
		var d := me - h.global_position; if d.length() > .1: h.rotation.y = lerp_angle(h.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 4.0))
		h.play("idle"); talk_at -= dt
		if talk_at < 0.0 and UI.depth == 0: talk_at = randf_range(22.0, 40.0); h.talk(2.0); UI.toast("%s: \"%s\"" % [with.f, ["That one. The one with the crabs.", "I was the best in my year at this. It was a small year.", "Have you got any two pees?", "I'm not leaving until I win something hideous.", "Dance machine. Don't look at me like that.", "My dad lost a wedding ring in that pusher."].pick_random()], UI.BLUE)
func _bye() -> void: ## out of the door and that's the date
	on = false; var a: Dictionary = with; var B: Dictionary = Booth.mate; with = {}; Booth.mate = {}; trail = []; var goes: int = B.get("goes", 0); var toys: int = B.get("toys", 0); var q: Dictionary = a.q; var P: Array = PLAN.games
	var pts: float = a.pts + minf(goes, 6) * 1.5 + toys * 4.0 - (6.0 if goes + toys == 0 and now() - a.t0 < 15.0 else 0.0); for k in P[4]: G.s.needs[k] = clampf(float(G.s.needs.get(k, 50.0)) + P[4][k], 0, 100)
	G.add_xp("charisma", 10 + mini(goes, 8) * 4); like(q.who, pts); if G.s.known.has(q.who): var p: Dictionary = G.s.known[q.who]; p.last = int(G.s.day); if q.app and p.ro == 0: p.ro = 1
	var l := "We came in, we looked at it, we left. Alright." if goes + toys == 0 else ("%d to %d. I'm telling everybody." % [B.tally[1], B.tally[0]] if B.tally[1] > B.tally[0] else ("%d to %d. You're buying the chips anyway." % [B.tally[0], B.tally[1]] if B.tally[0] > B.tally[1] else "All square. We'll have to come back."))
	w.acts.run("datebye", [a.m.look, a.f, l])
func bye_line(d: Array) -> void: await UI.talk(str(d[1]).to_upper(), [d[2]], {look = d[0], col = UI.BLUE})

# ------------------------------------------------------------ the phone rings
func _rings(t: float) -> void:
	if next_call < 0.0: next_call = t + randf_range(150.0, 420.0); return
	if t < next_call: return
	if t > next_call + 300.0: next_call = -1.0; return
	if G.h() < 9.0 or G.h() > 21.5 or w.blocked() or not w.burgle.is_empty() or G.stars() > 0 or w.player.car or w.rides.on or (w.inside and w.in_home < -1) or all().size() >= 3 or not UI.auto.is_empty(): return
	var l := []; for k in G.s.known: var p: Dictionary = G.s.known[k]; if p.num and p.rel >= 8 and p.look != "" and not has(k): l.append(k)
	for k in G.s.friends: if G.s.friends[k][0] >= 1 and not has("f:" + k): l.append("f:" + k)
	next_call = t + randf_range(300.0, 800.0); var deal := Famous.offer(); if deal != "" and randf() < .5: w.acts.run("sponsor", deal); return
	if not l.is_empty(): w.acts.run("ringing", l.pick_random())
func ringing(id: String) -> void:
	var m := who(id); if m.is_empty(): return
	for i in 2: Au.play("beep", 1.1); await get_tree().create_timer(.35).timeout
	if await UI.menu("%s is ringing" % str(m.name), [{t = "ANSWER"}, {t = "LET IT RING"}], {look = m.look, anim = "phone", hue = UI.BLUE}) != 0: return
	if randf() < .38: await _errand(id); return
	var ks := PLAN.keys().filter(func(k): return w.town.places.has(PLAN[k][1]) and (k != "club" or G.weekday() >= 4) and (k != "walk" or w.dn.wet < .2)); var k: String = ks.pick_random(); await _offer(w, id, k, ASKS[k])
func _errand(id: String) -> void:
	var m := who(id); var P := w.town.places; var ks := ["cafe", "chippy", "library", "costless", "pub", "clothes", "hardware", "park", "gym", "launderette", "college"].filter(func(k): return P.has(k)); ks.shuffle(); var a: String = ks[0]; var b: String = ks[1]; var g: Array = PARCEL.pick_random(); var bent: bool = id == "f:dazza"; if bent: g = ["a sealed envelope", "Don't open it. Don't bend it. Don't be weird about it."]
	var pay := snappedf(8.0 + (P[a].pos as Vector3).distance_to(P[b].pos) * .035, 1) * (3.0 if bent else 1.0)
	if await UI.talk(first(id).to_upper(), ["Are you busy? I need somebody to fetch %s from %s and bring it to me at %s." % [g[0], P[a].name, P[b].name], "%s I'll give you %s." % [g[1], G.gbp(pay)]], {look = m.look, anim = "phone", col = UI.BLUE, choices = ["On my way", "I can't, sorry"]}) != 0: return
	all().append({who = id, plan = "errand", at = now() + 100.0, place = b, from = a, thing = g[0], pay = pay, bent = bent, by = false, app = false, st = 0}); all().sort_custom(func(x, y): return x.at < y.at)

## What's in the diary
static func diary(ww: World) -> void:
	while not all().is_empty():
		var it := []; for q in all(): it.append({t = "%s, %s" % [first(q.who).to_upper(), what(q)], sub = "%s, %s" % [ww.town.places[q.place].name, when(q.at)]})
		var i := await UI.menu("Plans", it, {hue = UI.BLUE, sub = "Tap one to call it off"}); if i < 0: return
		var q: Dictionary = all()[i]; if await UI.yes("Call it off?", "%s was looking forward to it." % first(q.who), "CANCEL IT", "KEEP IT"): all().erase(q); like(q.who, -3.0)

# ------------------------------------------------------------ Two's Company: the dating app
const LINES := ["Looking for somebody to disagree about films with.", "I own four plants and I've named them all Steve.", "Swims in the sea all year. Won't make you.", "Good at quizzes, bad at parking.", "I can cook exactly one thing, and it's excellent.", "My dog has final say.", "Just moved back. Show me what's changed. Nothing, is it?", "Tall in photos.", "I'll share my chips. That's the whole pitch.", "Works nights, awake at odd hours, brings good snacks."]
static func company(ww: World) -> void:
	var F: Dictionary = G.s.flags
	while true:
		if int(F.get("two_day", -1)) != int(G.s.day): F.two_day = int(G.s.day); F.two_n = 0
		var n: int = F.two_n; var sw: int = F.get("two_sex", 2); if n >= 6: await UI.note("Two's Company", "That's everybody nearby for today. New faces tomorrow.", UI.TEAL); return
		var r := RandomNumberGenerator.new(); r.seed = hash([G.s.day, n, "two"]); var l := Look.random(r); while sw < 2 and int(l.sex) != sw or l.get("old", false): l = Look.random(r)
		var nm: String = Folk.FIRST[int(l.sex)][r.randi() % Folk.FIRST[int(l.sex)].size()]; var kd: String = Folk.KINDS.keys().filter(func(k): return k != "retired")[r.randi() % (Folk.KINDS.size() - 1)]
		var i := await UI.menu("%s, %d" % [nm, 21 + r.randi() % 14], [{t = "SAY HELLO", col = UI.ACID}, {t = "NOT FOR ME"}, {t = "SHOWING: " + ["MEN", "WOMEN", "EVERYONE"][sw], sub = "Tap to change"}], {look = l, hue = Color("8a3f62"), sub = "%s. \"%s\"" % [Folk.KINDS[kd].job, LINES[r.randi() % LINES.size()]]}); if i < 0: return
		if i == 2: F.two_sex = (sw + 1) % 3; continue
		F.two_n = n + 1; if i == 1: continue
		if r.randf() > .34 + G.lvl("charisma") * .008: UI.toast("No answer. Their loss.", UI.MUTE); continue
		var id := "h%d" % hash(var_to_str(l)); var p := Folk.fresh(int(l.sex), kd); p.name = "%s %s" % [nm, (p.name as String).split(" ")[-1]]; p.look = var_to_str(l); p.id = id; p.met = int(G.s.day); p.num = true; p.rel = 12.0; p.named = true; G.s.known[id] = p; Au.play("good")
		if await UI.yes("%s said hello back" % nm, "Ask them out while you're feeling brave?", "ASK THEM OUT", "MAYBE LATER"): await arrange(ww, id, true)
