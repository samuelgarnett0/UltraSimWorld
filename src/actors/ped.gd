class_name Ped
extends Node3D
## Townsperson or officer. Pooled and recycled around the player.

var h: Human; var look := {}; var w: World
var cop := false; var armed := false; var state := "walk"; var hp := 60.0; var nerve := .5; var wealth := .4; var power := 5.0
var loop: Rect2; var along := 0.0; var sgn := 1.0; var pace := 1.4; var cd := 0.0; var st := 0.0; var robbed := false; var buyer := false; var under := false; var chatted := false; var fdir := Vector3.FORWARD; var home_anim := ""; var fid := ""; var stun := 0.0; var vel := Vector3.ZERO

static func make(ww: World, l: Dictionary, is_cop := false) -> Ped:
	var p := Ped.new(); p.w = ww; p.look = l; p.cop = is_cop; p.h = Human.make(l, 1); p.add_child(p.h); return p

func reset() -> void:
	hp = 60.0 if not cop else 95.0; state = "walk"; robbed = false; chatted = false; stun = 0.0; vel = Vector3.ZERO; nerve = randf(); wealth = randf(); power = randf_range(4, 8) + (4.0 if cop else 0.0); pace = randf_range(1.15, 1.7)
	h.rotation = Vector3.ZERO; h.position = Vector3.ZERO; h.hold(""); buyer = not cop and randf() < (.34 if G.is_night() else .14); under = buyer and randf() < .08

func on_loop(r: Rect2, a: float) -> void: loop = r; along = a; sgn = 1.0 if randf() < .5 else -1.0; global_position = lp(along); state = "walk"
func lp(a: float) -> Vector3:
	var W := loop.size.x; var D := loop.size.y; var q := fposmod(a, 2 * (W + D)); var p := loop.position
	if q < W: p += Vector2(q, 0)
	elif q < W + D: p += Vector2(W, q - W)
	elif q < 2 * W + D: p += Vector2(W - (q - W - D), D)
	else: p += Vector2(0, D - (q - 2 * W - D))
	return Vector3(p.x, Town.height(p.x, p.y), p.y)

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
	var m := h.face
	if m: m.set_shader_parameter("bruise", 1.0)

func tick(dt: float) -> void:
	st += dt; cd -= dt; stun -= dt; var pl: Player = w.player; var pp := pl.global_position; var to := pp - global_position; to.y = 0; var d := to.length()
	match state:
		"off": return
		"down": if st > 1.0 and h.cur == "down": h.play("dead")
		"dead": if st > 1.0 and h.cur == "down": h.play("dead")
		"static": if d < 4.0: face(to, 4, dt)
		"walk":
			var n := lp(along + sgn * pace * dt); var ahead := lp(along + sgn * 1.2)
			if d < 1.3 and (ahead - global_position).dot(to) > 0 and not pl.car: h.play("idle"); face(to, 3, dt); return
			along += sgn * pace * dt; global_position = n; face(lp(along + sgn * .4) - n, 6, dt); h.play("walk", pace / 1.45)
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
func _rejoin() -> void: # back onto the nearest pavement loop
	var b: Rect2 = w.town.blocks[0]; var bd := 1e9; var g := Vector2(global_position.x, global_position.z)
	for r in w.town.blocks: var q := g.distance_to(r.get_center()); if q < bd: bd = q; b = r
	loop = b; var best := 0.0; var L := 2 * (b.size.x + b.size.y); bd = 1e9
	for i in 60: var a := L * i / 60.0; var q := lp(a).distance_to(global_position); if q < bd: bd = q; best = a
	along = best; h.hold("")
