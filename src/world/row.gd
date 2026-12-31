class_name Row
extends Node3D
## Fights that have a beginning: who started it, who saw, what the police make of it, court, payoffs and claims for injury.
var w: World; var on := {}; var due := {}; var t := 0.0; var struck_t := -99.0
func setup(ww: World) -> void: w = ww
static func cases() -> Array: return G.s.get("cases", [])
static func day() -> int: return int(G.s.day)
## who: "them" they threw the first one, "me" he did, "mug" they wanted his wallet
func start(q: Ped, who: String) -> void:
	if q.cop or q.fid != "": return
	if on.get("q") == q: return
	if not on.is_empty(): over()
	on = {q = q, who = who, my = 0, their = 0, t = 0.0, wit = 0, cam = w.town.shops.any(func(s): return (s.pos as Vector3).distance_to(q.global_position) < 11.0) if not w.town.shops.is_empty() and w.town.shops[0] is Dictionary and w.town.shops[0].has("pos") else false}
func mine(q: Ped) -> bool: ## he hit somebody. True if it was fair: they came at him
	if on.get("q") != q: start(q, "me")
	if on.is_empty(): return false
	on.my += 1; on.t = 0.0; _count(); return on.who != "me" and on.my <= on.their + 7
func theirs(from: Vector3) -> void:
	if on.is_empty():
		for q in w.peds: if q.state == "fight" and q.global_position.distance_to(from) < .3: start(q, "them")
	if not on.is_empty(): on.their += 1; on.t = 0.0; _count()
func _count() -> void:
	var n := 0
	for q in w.peds: if q != on.q and q.visible and not q.state in ["down", "dead", "off"] and q.global_position.distance_to(w.player.global_position) < 18.0: n += 1
	on.wit = maxi(on.wit, n)
func over() -> void:
	if on.is_empty(): return
	var o := on; on = {}; if o.my + o.their < 2 or not is_instance_valid(o.q) or o.q.state == "dead" or not due.is_empty(): return
	if not (o.cam or o.wit > 0): return
	if randf() < (.75 if o.q.state == "down" or w.player.dead else .45): var r := RandomNumberGenerator.new(); r.randomize(); var nm: String = Folk.fresh(int(o.q.look.get("sex", 0)), "office").name; due = {nm = nm, look = o.q.look.duplicate(true), who = o.who, my = o.my, their = o.their, wit = o.wit, cam = o.cam, down = o.q.state == "down", wait = randf_range(25, 60), day = day()}
func tick(dt: float) -> void:
	if not on.is_empty():
		on.t += dt; if not is_instance_valid(on.q) or on.q.state in ["down", "dead"] and on.t > 1.5 or on.t > 14.0 or on.q.state in ["walk", "off"] and on.t > 3.0: over()
	if not due.is_empty() and not w.fighting() and G.stars() == 0 and w.inside == null and w.player.car == null and not w.rides.on:
		due.wait -= dt; if due.wait <= 0.0 and w.player.velocity.length() < 3.4 and not w.player.dead: w.acts.run("statement", null)
	t -= dt; if t <= 0.0: t = 2.0; Harm.mend(); _daily()
# ------------------------------------------------------------ the officer
func statement() -> void:
	var d := due; due = {}; if d.is_empty(): return
	var P := w.player; var cl: Dictionary = w.cops[0].look if not w.cops.is_empty() else Harm.medic(3); var c := Human.make(cl, 1); w.add_child(c); c.close_ok = true; var f := -P.global_basis.z; var a := P.global_position + f.rotated(Vector3.UP, .5) * 7.0; var z := P.global_position + f * 1.35
	if w.wall_between(P.global_position + Vector3(0, 1.2, 0), a + Vector3(0, 1.2, 0)): a = z + f * .4
	P.velocity = Vector3.ZERO; P.h.play("idle"); var L := a.distance_to(z); c.look_at_from_position(a, Vector3(z.x, a.y, z.z) if L > .1 else P.global_position, Vector3.UP); w.bark(c, "Excuse me. Have you got a minute?", 2.0)
	await CarDoor.over(w, L / 1.6 if UI.auto.is_empty() else .05, func(k): var p := a.lerp(z, k); p.y = Town.height(p.x, p.z); c.global_position = p; c.go(1.6))
	c.play("idle"); c.rotation.y = atan2(f.x, f.z); var bad: bool = d.who == "me"; var ev := clampf(.15 + d.wit * .10 + (.45 if d.cam else 0.0), 0, .95); var proof := "There's a camera over that shop." if d.cam else ("%d people saw it." % d.wit if d.wit > 1 else "Somebody saw it.")
	await UI.talk("POLICE OFFICER", ["It's about the fight with %s. %s" % [d.nm, proof], "You're not under arrest. I'd just like to hear it from you."], {look = cl, col = UI.BLUE, anim = "talk"})
	var it := [{t = "PRESS CHARGES", sub = "It goes to court"}, {t = "LEAVE IT", sub = "Shake hands, move on"}, {t = "SAY NOTHING", sub = "You've somewhere to be"}] if not bad else [{t = "OWN UP", sub = "A caution, and a mark on your record"}, {t = "SAY THEY STARTED IT", sub = "If nobody can prove otherwise"}, {t = "NO COMMENT", sub = "Let them build the case"}]
	var i := await UI.menu("Your side of it", it, {back = false, hue = UI.BLUE, look = cl, anim = "read"}); var say := ""
	if not bad:
		if i == 0: _add({kind = "for", nm = d.nm, look = d.look, ev = ev, over = d.my > d.their + 4, day = day() + randi_range(3, 6), rich = randf() < .35}); say = "Right. You'll get a date in court. Turn up, or it goes nowhere."
		elif i == 1: say = "Fair enough. Look after yourself."; G.s.record = maxf(0.0, G.s.record - .1)
		else: say = "Suit yourself. You know where we are."
	else:
		if i == 0: G.s.record += .4; say = "I appreciate that. It's a caution. It stays on your record, so don't make a habit of it."
		elif i == 1 and randf() > ev - G.lvl("charisma") * .005: G.add_xp("charisma", 60); say = "That's not quite what they said. But I can't prove it. On your way."
		elif i == 1: say = "I've seen the pictures. You've just made this worse."; _add({kind = "me", nm = d.nm, look = d.look, ev = ev, ch = [["Assault", 1.2], ["Lying to the police", .8]], day = day() + randi_range(3, 6), rich = false})
		elif randf() < ev: say = "Then you can say it to a judge. You'll get a letter."; _add({kind = "me", nm = d.nm, look = d.look, ev = ev, ch = [["Assault", 1.2]], day = day() + randi_range(3, 6), rich = false})
		else: say = "Alright. There's not enough here to go on. This time."
	await UI.talk("POLICE OFFICER", [say], {look = cl, col = UI.BLUE, anim = "talk"}); var b := c.global_position; c.rotation.y += PI; await CarDoor.over(w, 1.2 if UI.auto.is_empty() else .05, func(k): c.global_position = b.lerp(b + f * 2.0, k); c.go(1.6)); c.queue_free()
func _add(c: Dictionary) -> void: var l := cases().duplicate(); l.append(c); G.s.cases = l
static func drop(c: Dictionary) -> void: var l := cases().duplicate(); l.erase(c); G.s.cases = l
func _daily() -> void:
	for c in cases():
		if c.kind == "for" and c.rich and not c.has("asked") and day() >= int(c.day) - 1 and G.h() > 10.0 and not w.player.car and not w.fighting(): c.asked = true; w.acts.run("payoff", c); return
		if day() > int(c.day) or (day() == int(c.day) and G.h() >= 17.0):
			drop(c)
			if c.kind == "for": UI.toast("You missed court. The case against %s is dropped." % c.nm, UI.MUTE)
			else:
				for x in c.ch: G.commit(x[0], x[1])
				G.commit("Failing to turn up at court", .8); UI.toast("You missed court. There's a warrant out.", UI.CORAL)
			return
	var k: Dictionary = G.s.get("claim", {})
	if not k.is_empty() and k.get("sent", false) and day() >= int(k.back) and G.h() > 9.0 and w.player.car == null: w.acts.run("claimback", null)
func payoff(c: Dictionary) -> void:
	var m := snappedf(randf_range(300, 1400) * (1.0 + c.ev), 10.0); for i in 2: Au.play("beep", 1.1); await get_tree().create_timer(.35).timeout
	if await UI.menu("Unknown number", [{t = "ANSWER"}, {t = "LET IT RING"}], {look = c.look, anim = "phone", hue = UI.BLUE}) != 0: return
	await UI.talk(str(c.nm).to_upper(), ["It's %s. From the other day. I've got a job, and a lot to lose." % c.nm, "Say you made a mistake, and there's %s in it for you. Today. What do you think?" % G.gbp(m)], {look = c.look, col = UI.BLUE, anim = "phone"})
	if await UI.yes("Take the money?", "%s, and the case goes away. Or see it through and take what the court gives you." % G.gbp(m), "TAKE IT", "SEE YOU IN COURT", UI.BLUE): drop(c); G.earn(m, false, true); UI.toast("%s in the bank. Case dropped." % G.gbp(m), UI.TEAL)
# ------------------------------------------------------------ court
static func today() -> Dictionary:
	for c in cases(): if int(c.day) == day() and G.h() < 17.0: return c
	return {}
static func when(c: Dictionary) -> String: var n := int(c.day) - day(); return "Today, 9:00 to 17:00" if n <= 0 else ("Tomorrow" if n == 1 else "In %d days" % n)
func ctx(pp: Vector3) -> Array:
	var o := []; var c := today(); if not c.is_empty() and G.h() >= 9.0 and w.town.places.has("law") and (w.town.places.law.pos as Vector3).distance_to(pp) < 6.0: o.append(["GO INTO COURT", "hearing", c, UI.ACID, "You and " + c.nm])
	return o
func hearing(c: Dictionary) -> void:
	drop(c); await UI.splash("Weymouth Magistrates", "All rise.", UI.BLUE, 1.8); G.advance(120)
	if c.kind == "me": G.charges = c.ch.duplicate(true); await w.acts.court(); G.charges.clear(); return
	if randf() < .28: G.add_xp("law", 60); var m := snappedf(150 + 300 * c.ev, 10); G.earn(m, false, true); await UI.note("They didn't show", "%s's chair stays empty for an hour. The magistrate finds for you, and awards %s." % [c.nm, G.gbp(m)], UI.TEAL); return
	var i := await UI.menu("What do you tell them?", [{t = "THE PLAIN TRUTH", sub = "Slow, dull, hard to argue with"}, {t = "LAY IT ON THICK", sub = "Charisma level %d" % G.lvl("charisma")}, {t = "QUOTE THE LAW", sub = "Law level %d" % G.lvl("law")}], {back = false, hue = UI.BLUE, look = c.look, sub = "%s says you started it" % c.nm})
	var k: float = c.ev * .6 + [.25, .10 + G.lvl("charisma") * .012, .05 + Perk.p("la_rights", .2) + G.lvl("law") * .016][i] - (.55 if c.over else 0.0); G.add_xp("law", 80)
	if randf() < k: var m := snappedf(200 + 900 * c.ev, 10); G.earn(m, false, true); await UI.splash("Guilty", "%s, not you." % c.nm, UI.TEAL, 2.0); await UI.note("Compensation", "%s to pay you %s. They look at the floor the whole time." % [c.nm, G.gbp(m)], UI.TEAL)
	elif c.over: await UI.note("It turns round", "They play the footage. All of it. You carried on long after it was over, and the magistrate says so.", UI.CORAL); G.charges = [["Assault", 1.2]]; await w.acts.court(); G.charges.clear()
	else: await UI.note("Not proven", "Your word against theirs. Everybody goes home.", UI.MUTE)
# ------------------------------------------------------------ claims
## Knocked down by a car. Whether he walked into it is something only he knows, unless there was a camera.
func knocked(k: float, own: bool) -> void:
	var cam: bool = randf() < .4; G.s.claim = {day = day(), sev = clampi(1 + int(k > 5.0) + int(k > 9.5), 1, 3), own = own, cam = cam, sent = false}
	UI.pad.tip("You can claim for that. INJURY LINE, on your phone.", 6)
static func can_claim() -> bool: var c: Dictionary = G.s.get("claim", {}); return not c.is_empty() and not c.sent and day() - int(c.day) <= 10
func claim() -> void:
	var c: Dictionary = G.s.claim; await UI.talk("INJURY LINE", ["Harbour Injury Line. Was it an accident that wasn't your fault?", "Tell me what happened. Take your time. Not too much time."], {col = UI.TEAL, anim = "phone"})
	var i := await UI.menu("What happened?", [{t = "THE CAR HIT ME", sub = "Just that"}, {t = "THE CAR HIT ME, AND MY NECK'S GONE", sub = "Worth about double. They do check."}, {t = "NEVER MIND"}], {hue = UI.TEAL, sub = "%s" % (Harm.words() if Harm.words() != "" else "a few bruises")}); if i < 0 or i == 2: return
	c.big = i == 1; c.sent = true; c.back = day() + randi_range(2, 4); G.s.claim = c; await UI.note("Claim sent", "They'll look at the reports, and any cameras. You'll hear in a few days.", UI.TEAL)
static func risk(c: Dictionary) -> float: return clampf((.34 if c.own else .02) + (.22 if c.big else 0.0) + (.26 if c.cam and c.own else 0.0) + .16 * int(G.s.get("claims", 0)), 0.0, .95)
func claimback() -> void:
	var c: Dictionary = G.s.claim; G.s.claim = {}; var n := int(G.s.get("claims", 0)); var r := risk(c); G.s.claims = n + 1
	if randf() < r:
		await UI.note("Claim refused", "They've got the car's own camera, and %s. It's been passed to the police as fraud." % ("you're looking right at it as you step out" if c.own else "you're seen carrying a sofa the next day"), UI.CORAL); _add({kind = "me", nm = "the insurers", look = Harm.medic(9), ev = .7, ch = [["Insurance fraud", 1.3]], day = day() + randi_range(3, 6), rich = false}); return
	var m := snappedf([240.0, 900.0, 2800.0][int(c.sev) - 1] * (1.9 if c.big else 1.0) * randf_range(.85, 1.2), 10); G.earn(m, false, true); G.add_xp("law", 40); await UI.note("Claim settled", "%s, paid into your bank. No blame admitted by anybody." % G.gbp(m), UI.TEAL)
