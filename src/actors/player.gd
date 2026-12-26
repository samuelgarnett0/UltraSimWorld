class_name Player
extends CharacterBody3D
var h: Human; var w: World; var car: Car; var sneaking := false; var busy := 0.0; var dead := false; var combo := 0; var combo_t := 0.0; var inv_t := 0.0; var vy := 0.0; var grounded := true; var step_t := 0.0; var hits := 0; var bump_t := 0.0; var idle_t := 0.0; var push_t := 0.0; var fid_t := 6.0; var look_t := 0.0; var was_run := 0.0

func _init() -> void:
	collision_layer = 2; collision_mask = 1; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .28; s.height = 1.7; c.shape = s; c.position.y = .87; add_child(c); floor_snap_length = .4; floor_max_angle = .9; motion_mode = MOTION_MODE_GROUNDED
func dress() -> void:
	if h: h.build(G.s.look)
	else: h = Human.make(G.s.look); add_child(h)
	h.loosen()
	arm()
func arm() -> void: h.hold(G.s.weapon)

func tick(dt: float, mv: Vector2, yaw: float) -> void:
	busy -= dt; combo_t -= dt; inv_t -= dt; bump_t -= dt
	if combo_t <= 0: combo = 0; hits = 0
	if dead: return
	var pad := UI.pad; var inside: bool = w.inside != null; var dir := Vector3(mv.x, 0, mv.y).rotated(Vector3.UP, yaw); var run: bool = pad.held.has("run") and G.s.stam > 1 and mv.length() > .2 and not inside
	if pad.take("sneak"): sneaking = not sneaking; Au.play("tick")
	var sp := 0.0
	if mv.length() > .05: sp = (1.7 if sneaking else (6.6 if run else lerpf(1.6, 4.1, smoothstep(.3, .95, mv.length())))) * (.75 if inside else 1.0)
	if G.s.needs.energy < 8 or G.s.hp < 20: sp *= .75
	if run and not sneaking: G.s.stam = maxf(0, G.s.stam - dt * 11.0 / (1.4 if G.lvl("fitness") >= 25 else (1.2 if G.lvl("fitness") >= 10 else 1.0))); step_t += dt
	else: G.s.stam = minf(100, G.s.stam + dt * 13)
	if step_t > 12: step_t = 0; G.add_xp("fitness", 9)
	if busy > 0: sp *= .18
	var tv := dir.normalized() * sp if sp > 0 else Vector3.ZERO
	velocity.x = lerpf(velocity.x, tv.x, 1.0 - exp(-dt * 12)); velocity.z = lerpf(velocity.z, tv.z, 1.0 - exp(-dt * 12))
	if sp > .1 and busy <= 0: rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-dt * 11))
	vy -= 19.0 * dt
	if grounded and pad.take("jump") and not sneaking: vy = 6.2; grounded = false; Au.play("jump")
	var pre := Vector3(velocity.x, 0, velocity.z); var fell := -vy; var air := not grounded
	velocity.y = vy; move_and_slide(); grounded = is_on_floor()
	if grounded: vy = -1.0
	if not inside:
		var g := Town.height(global_position.x, global_position.z)
		if global_position.y <= g + (.12 if vy <= 0 else 0.0): global_position.y = lerpf(global_position.y, g, 1.0 - exp(-dt * 22)) if global_position.y > g - .4 else g; grounded = true; vy = 0.0
	elif global_position.y < w.IN.y - 1: global_position.y = w.IN.y; vy = 0
	if air and grounded and fell > 3.0: h.flex.land(fell); Au.play("step", .7, -4 + fell)
	_touch(dt, pre, sp)
	if pad.take("dodge") and busy <= .1 and G.s.stam > 8: h.play("dodge", 1.2, true); busy = .34; inv_t = .36; G.s.stam -= 8; velocity += (dir.normalized() if sp > 0 else global_basis.z) * 9.0; w.bust = maxf(0, w.bust - .35); Au.play("whoosh")
	if pad.take("attack") and busy <= .06 and not inside: _attack()
	if busy > 0: return
	var v := Vector2(velocity.x, velocity.z).length()
	h.flex.feet = grounded; h.flex.floor_y = global_position.y if inside else NAN; h.flex.puff = move_toward(h.flex.puff, 1.0 - G.s.stam / 60.0 if G.s.stam < 60 else 0.0, dt * .5); was_run = maxf(0.0, was_run - dt) if v < 5.2 else 1.5
	if v >= .35 or not grounded: idle_t = 0.0
	if not grounded: h.play("jump")
	elif v < .35:
		var hot := w.fighting(); idle_t += dt; h.play("guard" if combo_t > -2.0 and hot else ("aim" if G.s.weapon == "pistol" and hot else ("idle" if fmod(idle_t, 17.0) < 9.0 else "idle2")))
		if not hot: _fidget(dt)
	elif sneaking: h.play("sneak", v / 1.2)
	elif v > 5.2: h.play("sprint", v / 6.6)
	elif v > 2.5: h.play("run", v / 4.2)
	else: h.play("walk", v / 1.5)
	_glance(dt)

## Walls, people and street furniture answer back.
func _touch(dt: float, pre: Vector3, sp: float) -> void:
	var f := h.flex; var hold := 0.0
	if is_on_wall() and sp > .1:
		var n := get_wall_normal(); n.y = 0; n = n.normalized(); var imp := -pre.dot(n)
		if imp > 3.0 and bump_t <= 0.0: # ran straight into it
			bump_t = .9; busy = maxf(busy, .22); f.act("brace"); f.shove(n, clampf(imp * .42, 1.2, 2.8)); velocity += n * imp * .55; Au.play("fall", 1.25, -5); w.kick(.05 + imp * .012); G.s.stam = maxf(0, G.s.stam - 4)
			if h is Hero: (h as Hero).wince(.7)
		elif imp > .5: push_t += dt
		if imp > .5 and -h.global_basis.z.dot(-n) > .75 and push_t > .12: hold = 1.0 # hands up against it
	else: push_t = 0.0
	f.wall_to = hold
	if w.inside: return
	var fl := Vector3(velocity.x, 0, velocity.z); var fs := fl.length()
	for q: Ped in w.peds:
		if not q.visible or q.state in ["down", "dead", "off", "tumble"]: continue
		var to := q.global_position - global_position
		if absf(to.y) > 1.2 or absf(to.x) > 1.6 or absf(to.z) > 1.6: continue
		to.y = 0; var d := to.length()
		if d < .62 and d > .01:
			var dir := to / d; var into := pre.dot(dir)
			if into > .5 and q.bump_t <= 0.0:
				q.bumped(dir, into, self); var side := global_basis.x.dot(dir); f.act("barge_r" if side > 0 else "barge_l", clampf(into / 2.5, .5, 1.0)); f.shove(-dir, clampf(into * .32, .5, 2.0)); velocity -= dir * into * (.35 if into < 4.8 else .6); Au.play("step", .6, 2.0)
				if into > 4.8: f.act("stumble", .8); busy = maxf(busy, .20); w.kick(.09); Au.play("hit", .8, -6)
			global_position -= dir * (.62 - d) * .55; q.nudge(dir * (.62 - d) * .45)

func _fidget(dt: float) -> void: # nobody stands perfectly still
	if was_run > 0.0 and G.s.stam < 35 and idle_t > .2: was_run = 0.0; h.flex.act("pant"); return
	fid_t -= dt
	if fid_t > 0.0 or idle_t < 3.0 or h.flex.busy() or h.held: return
	fid_t = randf_range(5.0, 11.0); var n: Dictionary = G.s.needs; var c := ["watch", "scratch", "roll", "around", "peek", "tap", "sigh"]
	if w.inside == null and (w.dn.rainy > .4 or G.h() < 7 or G.h() > 21): c += ["shiver", "shiver", "shiver"]
	if n.get("energy", 100) < 40: c += ["yawn", "yawn", "yawn", "stretch"]
	if n.get("fun", 100) < 35: c += ["sigh", "sigh"]
	h.flex.act(c.pick_random())

func _glance(dt: float) -> void: # look at whoever is close and in front
	look_t -= dt
	if look_t > 0.0: return
	look_t = .35; var b: Node3D = null; var bs := 4.6; var fw := -global_basis.z
	if w.inside == null:
		for q in w.peds + [w.dazza]:
			if not q.visible: continue
			var to: Vector3 = q.global_position - global_position; var d := to.length()
			if d < bs and d > .5 and fw.dot(to / d) > .30: bs = d; b = q
	h.flex.aim = b

func _attack() -> void:
	var wp: String = G.s.weapon; var t := w.nearest_foe(2.6 if wp != "pistol" else 32.0, wp == "pistol")
	if t: var d := t.global_position - global_position; rotation.y = atan2(-d.x, -d.z)
	if wp == "pistol":
		h.play("fire", 1.0, true); busy = .32; Au.play("shot"); w.muzzle(global_position + -global_basis.z * .8 + Vector3(0, 1.42, 0)); w.kick(.16); w.panic(global_position, 45); w.crime("Discharging a firearm", 3.0, 60)
		if t and randf() < .55 + G.lvl("weapons") * .008: t.hurt(DB.GEAR.pistol[4] * (1.0 + G.lvl("weapons") * .006), global_position, true); G.add_xp("weapons", 34); w.on_hit(t, true)
		return
	combo = combo + 1 if combo_t > 0 else 1; combo_t = .9; var fin := combo % 4 == 0
	var a: String = (["jab", "cross", "hook", "kick" if G.lvl("brawling") >= 5 else "cross"][(combo - 1) % 4]) if wp == "" else ("stab" if wp == "knife" else "swing")
	h.play(a, 1.15, true); busy = .30 if wp == "" else .44; Au.play("whoosh"); velocity += -global_basis.z * (2.6 if t and t.global_position.distance_to(global_position) > 1.2 else .8)
	await get_tree().create_timer(.13 if wp == "" else .24).timeout
	if t and is_instance_valid(t) and t.global_position.distance_to(global_position) < 2.2 and not (t.state in ["down", "dead"]):
		var sm := 1.5 if G.lvl("strength") >= 50 else (1.3 if G.lvl("strength") >= 30 else (1.1 if G.lvl("strength") >= 10 else 1.0)); var dmg := (8.0 + G.lvl("brawling") * .22) if wp == "" else float(DB.GEAR[wp][4]) * (1.0 + G.lvl("weapons") * .008)
		dmg *= sm * (1.6 if fin else 1.0); t.hurt(dmg, global_position, wp == "knife"); hits += 1; Au.play("hit" if wp != "knife" else "stab"); w.kick(.10 if not fin else .2); w.smack(t.global_position + Vector3(0, 1.45, 0), fin)
		G.add_xp("brawling" if wp == "" else "weapons", 7 + (6 if fin else 0)); G.add_xp("strength", 2); w.on_hit(t, wp == "knife")

func hurt(d: float, from: Vector3) -> void:
	if dead: return
	if inv_t > 0:
		if G.lvl("brawling") >= 30: combo_t = 1.2; var f := w.nearest_foe(2.6, false); if f: f.hurt(18, global_position); UI.toast("COUNTER!", UI.TEAL)
		return
	G.s.hp -= d * (1.0 - minf(.3, G.lvl("strength") * .004)); Au.play("hurt"); w.kick(.14); w.hurt_flash = 1.0
	if car == null: h.play("hit", 1.2, true); busy = .22; var k := global_position - from; k.y = 0; velocity += k.normalized() * 3; h.flex.shove(k, 2.0)
	if G.s.hp <= 0: G.s.hp = 0; dead = true; h.play("down", 1.0, true); w.on_player_down()
