class_name Ped
extends Node3D
## Townsperson or officer. Pooled and recycled around the player.

var h: Human; var look := {}; var w: World
var cop := false; var armed := false; var state := "walk"; var hp := 60.0; var nerve := .5; var wealth := .4; var power := 5.0
var loop: Town.Walk; var side := 0.0; var along := 0.0; var sgn := 1.0; var pace := 1.4; var cd := 0.0; var st := 0.0; var robbed := false; var buyer := false; var under := false; var chatted := false; var fdir := Vector3.FORWARD; var home_anim := ""; var fid := ""; var stun := 0.0; var vel := Vector3.ZERO; var bump_t := 0.0; var off := Vector3.ZERO; var gait := "walk"; var look_t := 0.0; var stare := 0.0; var fid_t := 4.0; var said := 0.0; var dodge := 0.0; var dodge_to := 0.0
const BUMP := ["Oi, watch it.", "Eyes front, mate.", "Excuse you.", "You blind or what?", "Mind out.", "Do you mind?", "Careful!", "Bloody hell.", "Knobhead.", "Sorry. Wait, no, that was you.", "I'm walking here. Allegedly.", "Manners cost nothing.", "Tourists. Honestly.", "Watch the coat!"]
const FELL := ["What the fuck!", "You absolute prick!", "My bloody hip!", "Are you mental?", "I just had this cleaned!", "Ow. Ow. Ow.", "Somebody saw that, right?"]
const SHY := ["Oh! Sorry, love.", "Whoops, my fault.", "Sorry, miles away.", "Pardon me."]

static func make(ww: World, l: Dictionary, is_cop := false) -> Ped:
	var p := Ped.new(); p.w = ww; p.look = l; p.cop = is_cop; p.h = Human.make(l, 1); p.add_child(p.h); return p

func reset() -> void:
	hp = 60.0 if not cop else 95.0; state = "walk"; robbed = false; chatted = false; stun = 0.0; vel = Vector3.ZERO; nerve = randf(); wealth = randf(); power = randf_range(4, 8) + (4.0 if cop else 0.0); pace = randf_range(1.15, 1.7)
	h.rotation = Vector3.ZERO; h.position = Vector3.ZERO; h.hold(""); off = Vector3.ZERO; dodge = 0.0; dodge_to = 0.0; stare = randf(); _pick_gait(); buyer = not cop and randf() < (.34 if G.is_night() else .14); under = buyer and randf() < .08

func _pick_gait() -> void: # how this person carries themselves
	var c: Array = ["walk", "walk", "walk_cold", "walk_phone", "walk_bag"] if look.get("sex", 0) == 0 else ["walk_f", "walk_f", "walk_f", "walk_cold", "walk_phone", "walk_bag"]
	if look.get("old", false): c = ["walk_old"]; pace = minf(pace, 1.05)
	gait = "walk" if cop else c.pick_random()
func bark(l: Array, t := 1.9) -> void:
	if said > 0.0: return
	said = 3.0; w.bark(self, l.pick_random(), t)
func nudge(m: Vector3) -> void: off += m
## Somebody walked into us. dir points away from them, k is how fast.
func bumped(dir: Vector3, k: float, by: Player) -> void:
	bump_t = 1.1; var f := h.loosen(); f.active = true; f.shove(dir, clampf(k * .5, .8, 3.0)); stare = 1.0; look_t = 0.0
	if k > 4.8 and state in ["walk", "chat", "static"]: # flattened
		off += dir * .5; h.play("down", 1.35, true); state = "tumble"; st = 0.0; Au.play("fall", 1.1); bark(FELL, 2.4); return
	off += dir * .12; var side := global_basis.x.dot(-dir); f.act("barge_r" if side > 0 else "barge_l", clampf(k / 2.2, .6, 1.0))
	if k > 2.4: f.act("stumble", .7)
	bark(SHY if nerve < .35 else BUMP)
	await get_tree().create_timer(.55).timeout
	if state in ["walk", "chat", "static"]: f.act("sorry" if nerve < .35 else (["shrug", "shake", "dust"].pick_random() if nerve < .75 else "rant"))
	if nerve > .93 and k > 3.0 and not cop and fid == "" and state == "walk": state = "fight"; bark(["Right. Come on then."])

func on_loop(r: Town.Walk, a: float) -> void: loop = r; side = randf_range(-r.room, r.room); along = a; sgn = 1.0 if randf() < .5 else -1.0; global_position = lp(along); state = "walk"
func lp(a: float) -> Vector3: return loop.at(a, side)

func face(d: Vector3, k := 10.0, dt := .016) -> void: if d.length_squared() > .0001: rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-dt * k))
func step(d: Vector3, sp: float, dt: float) -> void:
	d.y = 0
	if d.length_squared() < .001: return
	d = d.normalized()
	for a in [0.0, .8, -.8, 1.6, -1.6]:
		var dd := d.rotated(Vector3.UP, a)
		if not w.wall_between(global_position + Vector3(0, .8, 0), global_position + Vector3(0, .8, 0) + dd * .9): global_position += dd * sp * dt; face(dd, 10, dt); break
	if global_position.y < 2.0 or state != "fight": global_position.y = Town.height(global_position.x, global_position.z)

func hurt(dmg: float, from: Vector3, lethal := false) -> void:
	if state in ["down", "dead"]: return
	hp -= dmg; stun = .35; h.play("hit", 1.0, true); _flash(); var k := (global_position - from); k.y = 0; global_position += k.normalized() * .22; w.blood(global_position + Vector3(0, 1.3, 0), 1.0 if lethal else .4)
	if hp <= 0: state = "dead" if lethal else "down"; st = 0; h.play("down", 1.0, true); Au.play("fall")
	elif state != "fight": state = "fight" if cop or nerve > .45 or fid != "" else "flee"
func _flash() -> void:
	h.loosen().shove(global_position - w.player.global_position, 2.6)
	var m := h.face
	if m: m.set_shader_parameter("bruise", 1.0)

func tick(dt: float) -> void:
	st += dt; cd -= dt; stun -= dt; bump_t -= dt; said -= dt; var pl: Player = w.player; var pp := pl.global_position; var to := pp - global_position; to.y = 0; var d := to.length()
	if state in ["walk", "chat", "static", "hands"]: _flex(dt, d)
	match state:
		"off": return
		"down": if st > 1.0 and h.cur == "down": h.play("dead")
		"dead": if st > 1.0 and h.cur == "down": h.play("dead")
		"tumble": # knocked flat, then up and dusting off
			if st < .1: pass
			elif st > 1.5 and h.cur == "down": h.play("getup", 1.0, true)
			elif st > 2.4:
				state = "walk"; h.play("idle"); h.loosen().act("dust"); global_position = global_position; stun = 1.4
				if nerve > .72 and not cop and fid == "" and d < 8: state = "fight"; bark(["Right. You're having it.", "Come here, you little shit."])
			_flex(dt, d); return
		"static":
			if d < 4.0: face(to, 4, dt)
			_fidget(dt)
		"walk":
			var n := lp(along + sgn * pace * dt); var ahead := lp(along + sgn * 1.2)
			if stun > 0.0: return # still brushing themselves down
			var hd := (ahead - global_position); hd.y = 0; hd = hd.normalized(); var rt := hd.cross(Vector3.UP); var on := pl.car == null and d < 3.4 and hd.dot(to) > 0.0; var lat := rt.dot(to)
			dodge_to = (-signf(lat) if absf(lat) > .02 else 1.0) * (1.0 - smoothstep(.55, 1.1, absf(lat))) * .75 if on else 0.0 # give way, British style
			if on and d < 2.4 and pl.velocity.length() > 4.8 and pl.velocity.dot(-to) > 0 and bump_t <= 0.0 and randf() < dt * 6.0: h.loosen().act("flinch")
			if on and d < .95 and absf(lat) < .30: h.play("idle"); face(to, 3, dt); return
			dodge = lerpf(dodge, dodge_to, 1.0 - exp(-dt * 3.2)); off = off.lerp(Vector3.ZERO, 1.0 - exp(-dt * 1.1)); along += sgn * pace * dt; var np := n + rt * dodge + off; np.y = Town.height(np.x, np.z); global_position = np; face(lp(along + sgn * .4) - n + rt * (dodge_to - dodge) * .5, 6, dt); h.play(gait, pace / (Anims.GAITS[gait].d / .98 if Anims.GAITS.has(gait) else 1.5))
		"chat":
			h.play("talk"); face(to, 6, dt)
			if d > 3.5: state = "walk"
		"hands":
			h.play("handsup"); face(to, 6, dt)
			if st > 9.0: state = "flee"
		"flee":
			if st > .2: st = 0; fdir = (-to.normalized()).rotated(Vector3.UP, randf_range(-.5, .5))
			h.play("sprint"); step(fdir, 5.0, dt)
			if d > 45: state = "walk"; _rejoin()
		"fight":
			if stun > 0: return
			if pl.dead: h.play("idle"); return
			if not cop and d > 26: state = "walk"; _rejoin(); return
			if cop and G.wanted <= 0: state = "walk"; _rejoin(); return
			if cop and armed and d < 18 and d > 4.0 and not w.wall_between(global_position + Vector3(0, 1.4, 0), pp + Vector3(0, 1.3, 0)):
				h.play("aim"); face(to, 10, dt); h.hold("pistol") if h.held == null else null
				if cd <= 0:
					cd = randf_range(.9, 1.6); Au.play("shot"); w.muzzle(global_position + to.normalized() * .8 + Vector3(0, 1.45, 0))
					if randf() < (.55 if pl.car == null else .3) * clampf(1.4 - pl.velocity.length() * .12, .3, 1): pl.hurt(13, global_position)
				return
			if d > 1.55: h.play("sprint" if d > 4 else "run"); step(to, (5.7 if cop else 4.6) * (.9 if d < 4 else 1.0) * (.93 if G.lvl("fitness") >= 40 else 1.0), dt)
			else:
				face(to, 12, dt)
				if cop and pl.car == null: w.bust += dt * .42; h.play("guard")
				if cd <= 0 and absf(pp.y - global_position.y) < 1.4:
					cd = randf_range(.9, 1.7) * (1.0 if cop else 1.25 - nerve * .4); h.play(["jab", "cross", "hook"].pick_random(), 1.0, true)
					await get_tree().create_timer(.16).timeout
					if is_instance_valid(self) and state == "fight" and stun <= 0 and pl.global_position.distance_to(global_position) < 1.9: pl.hurt(power, global_position)
				elif cd < .5 and h.cur != "guard": h.play("guard")
func _flex(dt: float, d: float) -> void: # only people close enough to notice get the fine detail
	var near := d < 13.0
	if h.flex == null and not near: return
	var f := h.loosen(); f.active = near or f.busy()
	if not near: return
	look_t -= dt
	if look_t <= 0.0: look_t = randf_range(.6, 2.4); f.aim = w.player if d < 5.5 and (stare > .45 or bump_t > 0 or state != "walk") else null
func _fidget(dt: float) -> void:
	fid_t -= dt
	if fid_t < 0.0 and h.flex and h.flex.active: fid_t = randf_range(4.0, 10.0); h.flex.act(["watch", "scratch", "around", "peek", "tap", "roll", "yawn", "stretch"].pick_random())
func _rejoin() -> void: # back onto the nearest pavement loop
	var b: Town.Walk = w.town.blocks[0]; var bd := 1e9; var g := Vector2(global_position.x, global_position.z)
	for r: Town.Walk in w.town.blocks: var q := g.distance_to(g.clamp(r.rect.position, r.rect.end)); if q < bd: bd = q; b = r
	loop = b; var best := 0.0; bd = 1e9
	for i in 60: var a := b.total * i / 60.0; var q := lp(a).distance_to(global_position); if q < bd: bd = q; best = a
	along = best; h.hold("")
