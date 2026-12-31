class_name Harm
extends Node3D
## What a knock does to him: which part, how badly, how long it takes to mend, and what happens when he does not get up.
const PART := {head = ["a bump on the head", "concussion", "a fractured skull"], ribs = ["bruised ribs", "cracked ribs", "broken ribs"], arm = ["a bruised arm", "a sprained wrist", "a broken arm"], leg = ["a dead leg", "a twisted knee", "a broken leg"], ankle = ["a sore ankle", "a sprained ankle", "a broken ankle"], back = ["a stiff back", "a bad back", "a cracked vertebra"]}
const DAYS := [.125, .25, .75] # three hours, six, eighteen. Half that again for each step down
var w: World; var cause := {}; var lids: Lids
func setup(ww: World) -> void: w = ww
static func now() -> float: return float(G.s.day) * 1440.0 + G.s.min
static func all() -> Array: return G.s.get("hurts", [])
static func lv(p: String) -> int:
	var m := 0
	for h in all(): if h.p == p: m = maxi(m, int(h.sev))
	return m
static func add(p: String, sev: int) -> String: ## the same place twice is worse, not two of them
	sev = clampi(sev, 1, 3); var l: Array = all().duplicate(); var t: float = now() + DAYS[sev - 1] * 1440.0
	for h in l: if h.p == p: h.sev = clampi(maxi(h.sev, sev), 1, 3); h.t = maxf(h.t, t); G.s.hurts = l; hint(); return PART[p][h.sev - 1]
	l.append({p = p, sev = sev, t = t}); G.s.hurts = l; hint(); return PART[p][sev - 1]
const LIMP := 480.0 # minutes. However it happened, nobody limps longer than this
static func mend() -> void: ## bad ones ease off to milder ones on the way
	if G.s.has("hurts") and not (G.s.hurts is Array and G.s.hurts.all(func(h): return h is Dictionary and PART.has(h.get("p")) and (h.get("sev") is float or h.get("sev") is int) and (h.get("t") is float or h.get("t") is int))): G.s.hurts = [] # a record that can't be read can't mend either
	if limp():
		var a = G.s.get("lame", -1.0); if not (a is float or a is int) or a < 0.0 or a > now(): G.s.lame = now()
		elif now() - a > LIMP: treat()
	else: G.s.erase("lame")
	for h in all(): h.t = minf(h.t, now() + DAYS[int(h.sev) - 1] * 1440.0) # ones from an older save, when they took days
	var l := []; if all().is_empty(): return
	for h in all():
		if h.t > now(): l.append(h)
		elif h.sev > 1: h.sev -= 1; h.t = now() + DAYS[h.sev - 1] * 720.0; l.append(h)
	G.s.hurts = l
## Strapped up, seen to, or slept off: mended, all of it, straight away
static func treat() -> void: G.s.hurts = []; G.s.erase("lame")
static func rest(hr: float) -> void: ## asleep or put to bed: it mends four times as fast
	for h in all(): h.t -= hr * 180.0
	mend()
static func hint() -> void: if limp(): UI.pad.tip("You're limping. Any sleep or the hospital cures it, and so does a support from the chemist", 8.0)
static func bad() -> int: return maxi(maxi(lv("leg"), lv("ankle")), lv("back") - 1)
static func speed() -> float: return [1.0, .96, .80, .58][maxi(0, bad())]
static func can_run() -> bool: return bad() < 2 and lv("ribs") < 3
static func punch() -> float: return [1.0, .92, .72, .5][lv("arm")] * [1.0, .97, .88, .75][lv("ribs")]
static func limp() -> bool: return bad() >= 2
static func words() -> String: var l := all().map(func(h): return PART[h.p][h.sev - 1]); return "" if l.is_empty() else (l[0] if l.size() == 1 else ", ".join(l.slice(0, -1)) + " and " + l[-1])
static func left(h: Dictionary) -> String:
	var m: float = maxf(0.0, h.t - now())
	for q in range(1, int(h.sev)): m += DAYS[q - 1] * 720.0
	var hr := ceili(m / 60.0); return "Better in %d hour%s. Sooner with sleep, or a support from the chemist" % [hr, "" if hr == 1 else "s"]
## Hit by something doing k metres a second. Under ten miles an hour he gets up and swears. Sprains start at about twenty-five, broken bones at forty.
func car(k: float) -> void:
	cause = {k = "car", v = k, at = w.player.global_position}; var c := clampf((k - 4.5) / 5.0, 0.0, 1.0); if randf() >= c: return
	var ps := ["leg", "leg", "ankle", "ribs", "arm", "back", "head"]; var s := 1
	if k > 11.0: s = 2
	if k > 18.0 and randf() < .6: s = 3
	var got := [add(ps.pick_random(), s)]
	if k > 14.0: got.append(add(ps.pick_random(), 1))
	UI.toast(("%s." % got[0]).capitalize().replace(" A ", " a "), UI.CORAL)
func blow(d: float) -> void:
	cause = {k = "fight", at = w.player.global_position}; if d >= 14.0 and randf() < .05: UI.toast(add(["ribs", "head", "arm"].pick_random(), 1).capitalize() + ".", UI.CORAL)

# ------------------------------------------------------------ out cold
## His own eyelids.
class Lids extends Control:
	var k := 0.0; var to := 0.0; var sp := 1.0; var hurt := 0.0; var t := 0.0
	func _process(d: float) -> void: t += d; k = move_toward(k, to, d * sp); queue_redraw()
	func _draw() -> void:
		var s := size; var o := smoothstep(0.0, 1.0, k); var N := 28
		if o < .995:
			for sd in 2:
				for ring in 9: # soft edge: nine sheets, each a little further back
					var P := PackedVector2Array(); var e := -1.0 if sd == 0 else 1.0; var h := s.y * (.72 * o - .016 * ring)
					for i in N + 1: var x := float(i) / N; P.append(Vector2(x * s.x, s.y * .5 + e * h * (1.0 - .62 * pow(absf(x * 2.0 - 1.0), 2.0)) - e * 2.0))
					P.append(Vector2(s.x, s.y * .5 + e * s.y)); P.append(Vector2(0, s.y * .5 + e * s.y)); draw_colored_polygon(P, Color(.01, .015, .03, 1.0 if ring == 8 else .20))
		if hurt > 0.0: draw_rect(Rect2(Vector2.ZERO, s), Color(.55, .75, .85, hurt * (.10 + .05 * sin(t * 2.0))))
func _shut() -> void: lids = Lids.new(); lids.set_meta("film", true); UI._open(lids)
func _look(to: float, secs: float) -> void: lids.to = to; lids.sp = absf(to - lids.k) / maxf(secs, .01); await _wait(secs)
func _blink() -> void: await _look(.12, .16); await _look(.85, .30)
func _lids_off() -> void: if lids: UI._close(lids); lids = null
func _wait(s: float) -> void:
	var t := 0.0; if not UI.auto.is_empty(): s = minf(s, .05)
	while t < s: await get_tree().process_frame; var dt := minf(get_process_delta_time(), .05); t += dt; w._camera(dt)
func _passer() -> Ped: ## somebody near enough to see him lying there
	var b: Ped = null; var bd := 34.0; if w.inside: return null
	for q in w.peds: var d: float = q.global_position.distance_to(w.player.global_position); if q.visible and q.fid == "" and q.state in ["walk", "chat", "static", "flee"] and d < bd: bd = d; b = q
	return b
func out() -> void: ## nobody is arresting him and he is not getting up
	w.busyact = true; if w.player.car: w.leave_car(); w.player.dead = true
	var c := cause; cause = {}; var P := w.player; var kind: String = c.get("k", ""); var v: float = c.get("v", 6.0); w.row.over()
	if kind != "car": add("head", 1 + int(randf() < .4))
	var indoors: bool = w.inside != null; var by := _passer(); P.h.flex.stop()
	if by == null and not indoors and (kind != "car" and randf() < (.75 if G.is_night() else .4) or c.has("robbed")): await _robbed(); return
	if by: await _found(by)
	else: await _wait(1.2)
	_shut(); await _wait(.4); w.cam_hard = Callable()
	var coma := kind == "car" and v > 11.0 and randf() < .30 or c.has("coma")
	if not coma or randf() < .5: await _ambulance()
	await _ward(coma)
func _found(by: Ped) -> void:
	UI.hud.visible = false; var P := w.player; var a := P.global_position; var d := a - by.global_position; d.y = 0; var side := -d.normalized() * 1.15; if d.length() < .5: side = Vector3(1.1, 0, 0)
	var eye := a + side.cross(Vector3.UP).normalized() * 3.6 + Vector3(0, 1.9, 0); w.cam_hard = func(): return [Transform3D(Basis(), eye).looking_at(a + side * .4 + Vector3(0, .55, 0), Vector3.UP), 46.0]
	var from := by.global_position; var to := a + side; var L := from.distance_to(to); if L > 7.0: from = to - (to - from).normalized() * 7.0; L = 7.0
	by.rotation.y = atan2(-(to.x - from.x), -(to.z - from.z)); var t := 0.0; w.bark(by, ["Oh my God. Are you alright?", "Hello? Can you hear me?", "Somebody's down over here!"].pick_random(), 2.2); by.h.go(4.2)
	while t < 1.0: await get_tree().process_frame; var dt := minf(get_process_delta_time(), .05); t = minf(1.0, t + dt * 4.2 / maxf(L, .5)) if UI.auto.is_empty() else 1.0; var p := from.lerp(to, t); p.y = Town.height(p.x, p.z); by.global_position = p; w._camera(dt)
	by.h.play("kneel"); await _wait(1.5); by.h.hold("handset"); by.h.play("call"); w.bark(by, ["Ambulance, please. Breathing, but not answering me.", "Yeah, ambulance. Quick as you can. Out cold."].pick_random(), 3.0); await _wait(2.8); by.h.hold(""); by.h.play("idle"); by.state = "walk"
const MEDIC := {leg_pat = [0, 1.0, "ffffff"], top_pat = [0, 1.0, "ffffff"], top = 26, top_col = 5, top_col2 = 5, legs = 4, legs_col = 5, shoes = 2, shoes_col = 1, hat = 0, beard = 0, glasses = 0}
static func medic(sd: int) -> Dictionary: var r := RandomNumberGenerator.new(); r.seed = sd; var l := Look.random(r); l.merge(MEDIC, true); return l
func _box(p: Node3D, at: Vector3, s: Vector3, c: String, glow := 0.0) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = s; var m := MeshInstance3D.new(); m.mesh = b; var k := Rides._m(c); m.material_override = k; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; if glow > 0.0: k.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p.add_child(m); m.position = at; return m
func _ambulance() -> void: ## on his back, looking at the ceiling, somebody leaning over
	var R := Node3D.new(); w.add_child(R); R.global_position = World.IN + Vector3(0, 60, 0); var blue := []
	_box(R, Vector3(0, 2.05, 0), Vector3(2.3, .1, 4.2), "e9eef0"); _box(R, Vector3(0, -.05, 0), Vector3(2.3, .1, 4.2), "5b6a72"); _box(R, Vector3(-1.15, 1, 0), Vector3(.1, 2.1, 4.2), "dfe7ea"); _box(R, Vector3(1.15, 1, 0), Vector3(.1, 2.1, 4.2), "dfe7ea"); _box(R, Vector3(0, 1, -2.1), Vector3(2.3, 2.1, .1), "cfdade"); _box(R, Vector3(0, 1, 2.1), Vector3(2.3, 2.1, .1), "cfdade")
	for x: float in [-.42, .42]: _box(R, Vector3(x, 1.99, -.2), Vector3(.16, .03, 2.8), "ffffff", 1.0); blue.append(_box(R, Vector3(x * 1.2, 1.35, -2.04), Vector3(.62, .62, .02), "bcd6e6", 1.0))
	for i in 3: _box(R, Vector3(-1.0, 1.66, -1.4 + i * 1.0), Vector3(.24, .46, .92), "f3f6f7"); _box(R, Vector3(-.87, 1.50, -1.4 + i * 1.0), Vector3(.02, .03, .34), "7d8a92"); _box(R, Vector3(1.0, 1.72, -1.2 + i * .9), Vector3(.22, .34, .66), ["f0c64a", "f3f6f7", "3f9f8c"][i])
	_box(R, Vector3(.55, 1.93, 0), Vector3(.025, .03, 3.2), "8d97a0"); _box(R, Vector3(.55, 1.68, -.5), Vector3(.16, .28, .05), "dff0f4"); _box(R, Vector3(0, .46, -.35), Vector3(.62, .10, 1.9), "3f6f8f"); _box(R, Vector3(0, .54, -.75), Vector3(.60, .10, 1.2), "a9c8d8")
	var m := Human.make(medic(41), 1); R.add_child(m); m.close_ok = false; m.position = Vector3(-.66, 0, -.62); m.rotation.y = -PI * .5 - .42; m.play("use"); m.express("rest"); if m.flex: m.flex.feet = false
	var t0 := Time.get_ticks_msec(); w.cam_hard = func():
		var t := (Time.get_ticks_msec() - t0) * .001; for i in 2: (blue[i].material_override as StandardMaterial3D).albedo_color = Color("3f78ff") if fmod(t * 2.2 + i * .5, 1.0) < .45 else Color("a9c4d6")
		var at := R.global_position + Vector3(.02 + sin(t * 2.1) * .012, .80 + sin(t * 5.3) * .006, .52); return [Transform3D(Basis(), at).looking_at(at + Vector3(-.40 + sin(t * .6) * .10, .50 + sin(t * .9) * .05, -1.0), Vector3.UP).rotated_local(Vector3.BACK, .10 + sin(t * 1.3) * .03), 66.0]
	w._camera(.02); Au.play("chime", .8, -14); lids.hurt = 1.0; await _look(.55, 1.6); await _look(.10, .7); await _look(.80, .9); m.play("talk"); m.talk(6.0)
	await UI.talk("PARAMEDIC", [["Hello. No, don't sit up. You're in an ambulance. You've been out for a bit.", "Can you tell me what day it is? No? That's alright, I had to check myself."], ["There you are. Stay flat for me. Do you know your name?", "Close enough. Four minutes to the General. Try and stay awake."]].pick_random(), {look = m.look, col = UI.TEAL, anim = "talk"})
	await _blink(); await _look(0.0, 1.3); w.cam_hard = Callable(); R.queue_free()
func _ward(coma: bool) -> void:
	var P := w.player; var weeks := randi_range(4, 13) if coma else 0; var lost := 0.0; var job := ""
	w.clear_heat(); w.burgle = {}; if w.inside: w._drop_inside()
	if coma: # the days go by without him
		G.serve(weeks * 7); G.s.stats.days_inside -= weeks * 7; mend(); if G.s.job.id != "": job = DB.CAREERS[G.s.job.id].name; G.s.job = {id = "", rank = 0, perf = 0.0, worked = -1, missed = 0}
	else: G.advance([5.0, 9.0, 19.0][clampi(all().reduce(func(a, h): return maxi(a, h.sev), 1) - 1, 0, 2)] * 60.0, false, {hunger = -1.0, energy = 1.5, hygiene = -1.0, social = -.5}); lost = snappedf(G.s.cash * .1, .01) if randf() < .35 else 0.0; G.s.cash -= lost
	treat(); G.s.hp = 60.0; P.dead = false; P.h.hold("");
	await w.go_in("hospital", w.town.places.hospital, 0, -1, false, false); w.busyact = true; var bed := []; for e in w.inside.layout: if e[0] == "ward": bed = e; break
	var x := Plan.xf(bed[1], bed[2], bed[3]) if not bed.is_empty() else Transform3D(); var bb := Plan.bb("ward"); var hd := World.IN + x * Vector3(0, .98, (float(bb[3]) + float(bb[4])) * .5 + .62); var fwd := -(x.basis.z).normalized(); P.visible = false; P.global_position = World.IN + x * Vector3(float(bb[1]) + .4, 0, -.2); P.rotation.y = x.basis.get_euler().y
	var nm := medic(77); nm.top_col = 4; nm.top_col2 = 4; nm.legs_col = 4; var n := Human.make(nm, 1); w.add_child(n); n.close_ok = false; if n.flex: n.flex.feet = false
	n.global_position = World.IN + x * Vector3(-.52, 0, float(bb[3]) - .30); n.look_at(Vector3(hd.x, n.global_position.y, hd.z), Vector3.UP); n.play("read"); var t0 := Time.get_ticks_msec()
	w.cam_hard = func(): var t := (Time.get_ticks_msec() - t0) * .001; return [Transform3D(Basis(), hd).looking_at(hd + fwd + Vector3(sin(t * .5) * .04, .02 + sin(t * .8) * .015, 0), Vector3.UP), 62.0]
	w._camera(.02); if lids == null: _shut()
	lids.hurt = .7; await _look(.45, 1.4); await _blink(); n.play("talk"); n.talk(6.0); var wd := words(); var l := []
	if coma:
		l = ["You're awake. Oh, you're awake. Don't try to move. I'll get the doctor.", "It's %s. You've been here %d weeks." % [str(G.date()[1]), weeks]]; if job != "": l.append("Your work rang. In the first week. They've had to fill your place at %s. I'm sorry." % job)
	else: l = ["Morning. Or whatever it is. You're at Weymouth General. You came in by ambulance.", ("It's %s. Nothing that won't mend, if you let it." % wd) if wd != "" else "Nothing broken. You were lucky."]
	if limp(): l.append("You'll be limping for a while. No running. I mean that.")
	if lost > 0.0: l.append("One more thing. Somebody's been through your coat. %s gone, by the look of it. We've told security." % G.gbp(lost))
	await UI.talk("NURSE", l, {look = nm, col = UI.TEAL, anim = "talk"}); await _look(0.0, .5); w.cam_hard = Callable(); n.queue_free(); P.visible = true; P.h.play("idle"); P.collision_layer = 2; P.collision_mask = 3; var fr: Vector2 = Vector2(P.position.x - World.IN.x, P.position.z - World.IN.z)
	if not w.inside.plan.can_stand(fr): P.global_position = Settle._near(w, P.global_position); P.global_position.y = World.IN.y
	w._camera(.02); await _look(1.0, .6); _lids_off(); w.busyact = false; G.save()
func _robbed() -> void: ## comes round to somebody going through his pockets
	var P := w.player; _shut(); await _wait(.3); G.advance(randf_range(25, 80)); P.dead = false; G.s.hp = 18.0; var r := RandomNumberGenerator.new(); r.randomize(); var l := Look.random(r); l.hat = 0; var m := Human.make(l, 1); w.add_child(m); m.close_ok = false; if m.flex: m.flex.feet = false
	var a := P.global_position; var f := -P.global_basis.z; var sd := f.cross(Vector3.UP); m.global_position = a + sd * .72 + f * .25; m.look_at(Vector3(a.x, a.y, a.z), Vector3.UP); m.play("kneel"); var hd := a + Vector3(0, .24, 0) - f * .5; w.cam_hard = func(): return [Transform3D(Basis(), hd).looking_at(m.global_position + Vector3(0, .78, 0), Vector3.UP).rotated_local(Vector3.BACK, .22), 68.0]
	w._camera(.02); lids.hurt = 1.0; await _look(.5, 1.5); await _blink(); var take := snappedf(G.s.cash * .6, .01); m.talk(3.0)
	var i := await UI.menu("Somebody's in your pockets", [{t = "GRAB HIS WRIST" if l.get("sex", 0) == 0 else "GRAB HER WRIST", sub = "Brawling level %d" % G.lvl("brawling")}, {t = "KEEP STILL", sub = "Money comes back. Teeth don't."}], {hue = UI.CORAL, back = false}); var ok := false
	if i == 0: ok = await Mini.play("lift", {rounds = 4, title = "Hold on", sub = "Tap in the zone", zone = .15 + G.lvl("brawling") * .003}) >= .5
	if ok: G.add_xp("brawling", 60); await UI.talk("THIEF", ["Alright! Alright. I thought you were dead. Have it. Have it back."], {look = l, col = UI.CORAL, mood = -.5}); G.s.needs.social = G.s.needs.social
	else:
		G.s.cash -= take; if i == 0: G.s.hp = 8.0; add("arm", 1); Au.play("hit")
		if randf() < .5: Handset.drop(.6)
		var bg := Carry.take_back(); if bg != "": UI.toast("And %s." % bg, UI.CORAL)
	await _look(0.0, .4); w.cam_hard = Callable(); m.queue_free(); _lids_off(); P.dead = false; P.h.play("getup", 1.0, true); await _wait(1.4); P.h.play("idle"); w.busyact = false
	UI.toast("They ran for it. You've still got your money." if ok else "%s gone. You need patching up." % G.gbp(take), UI.TEAL if ok else UI.CORAL)
