class_name Player
extends CharacterBody3D
var h: Human; var w: World; var car: Car; var sneaking := false; var busy := 0.0; var dead := false; var combo := 0; var combo_t := 0.0; var inv_t := 0.0; var vy := 0.0; var grounded := true; var step_t := 0.0; var hits := 0; var bump_t := 0.0; var idle_t := 0.0; var push_t := 0.0; var fid_t := 6.0; var look_t := 0.0; var was_run := 0.0

func _init() -> void:
	collision_layer = 2; collision_mask = 3; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .28; s.height = 1.7; c.shape = s; c.position.y = .853; add_child(c); floor_snap_length = .4; floor_max_angle = .9; motion_mode = MOTION_MODE_GROUNDED
func dress() -> void:
	if h and int(h.look.get("sex", 0)) != int(G.s.look.get("sex", 0)): remove_child(h); h.queue_free(); h = null
	if h: h.build(G.s.look)
	else: h = Human.make(G.s.look); add_child(h)
	h.loosen(); (h as Hero).mask(masked()) if h is Hero else null; if h is Hero: (h as Hero).hood(Coat.hood())
	arm()
static func masked() -> bool: return bool(G.s.flags.get("masked", false)) and G.s.inv.has("balaclava")
## Bandana up, or down. Coming down out of everybody's sight, half of what they are looking for goes with it.
func mask() -> void:
	var on := not masked(); if on and not G.s.inv.has("balaclava"): return
	busy = maxf(busy, .75); h.flex.act("cover", 1.0); Au.play("cloth", 1.1, -2); await get_tree().create_timer(.42).timeout; if not is_inside_tree(): return
	G.s.flags.masked = on; if h is Hero: (h as Hero).mask(on)
	if on or G.stars() == 0: return
	if w.police_near() or w.reports.any(func(q): return q.by != null): UI.toast("They watched you take it off.", UI.CORAL)
	elif G.s.flags.get("masked_for", false): G.s.flags.masked_for = false; G.set_wanted(G.wanted * .45); UI.toast("They're looking for somebody in a bandana. That isn't you.", UI.ACID)
func arm() -> void: h.hold(G.s.weapon)

var hair_t := 0.0
func tick(dt: float, mv: Vector2, yaw: float) -> void:
	busy -= dt; hit_buf -= dt; dodge_t -= dt; open_t -= dt; combo_t -= dt; inv_t -= dt; bump_t -= dt; hair_t -= dt
	if hair_t <= 0.0: hair_t = .5; Groom.live(w, self); Carry.on(h).show_(Carry.want(self))
	if not Settle.on.is_empty(): Settle.tick(w, mv, dt); return
	if not over.is_empty(): _over(dt); return
	if combo_t <= 0: combo = 0; hits = 0
	if dead: return
	var pad := UI.pad; var inside: bool = w.inside != null; var dir := Vector3(mv.x, 0, mv.y).rotated(Vector3.UP, yaw); var run: bool = pad.held.has("run") and not blown and mv.length() > .2 and Harm.can_run()
	if w.rides.on: _wheels(dt, mv); return
	if pad.take("sneak"): sneaking = not sneaking; Au.play("tick")
	var sp := 0.0
	if mv.length() > .05: sp = lerpf(.95, 2.55, smoothstep(.50, .96, mv.length())) if sneaking else ((4.5 if inside else 6.3) if run else lerpf(1.35, 3.25, smoothstep(.45, .97, mv.length())))  * (.8 if inside and not run else 1.0) # a slow push creeps without a sound, a full one is a quick crawl
	if G.s.needs.energy < 8 or G.s.hp < 20: sp *= .75
	sp *= Harm.speed() * (Perk.w("fi_legs", 1.05) * Perk.fx("run") if run and not sneaking else 1.0)
	var jog: bool = blown and pad.held.has("run") and mv.length() > .2 and not inside and not sneaking and Harm.can_run()
	if jog and busy <= 0: sp = maxf(sp, 3.9 * (.75 if G.s.needs.energy < 8 or G.s.hp < 20 else 1.0) * Harm.speed()) # nothing left: a heavy jog, till there is
	slope = Hill.tilt(global_position.x, global_position.z).dot(Vector2(dir.x, dir.z).normalized()) if sp > .1 and grounded and not inside else 0.0
	sp *= clampf(1.0 - slope * (1.7 if slope > 0.0 else .55), .6, 1.10)
	if run and not sneaking: breathe(dt, drain()); step_t += dt * (1.0 + maxf(slope, 0.0) * 6.0)
	else: breathe(dt, -(5.0 if jog else (13.0 if sp < .1 else 10.0)))
	if step_t > 12: step_t = 0; G.add_xp("fitness", 9)
	if sights: sp = minf(sp, 2.1)
	if busy > 0: sp *= .18
	var tv := dir.normalized() * sp if sp > 0 else Vector3.ZERO
	if reach_t > 0.0 and grounded and not goal_w.is_empty(): tv = -(goal_w.n as Vector3) * maxf(4.2, gone) # he has made his mind up: straight at the wall
	var gr := 1.0 - exp(-dt * ((13.0 if sp < .1 else 8.5) if grounded else (.35 if sp < .1 else 1.9))); # little to push against in the air
	velocity.x = lerpf(velocity.x, tv.x, gr); velocity.z = lerpf(velocity.z, tv.z, gr)
	var cr := h.flex.carry(dt); if cr != Vector3.ZERO: velocity.x = cr.x / dt; velocity.z = cr.z / dt # stepping to keep our balance
	if sp > .1 and busy <= 0: rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-dt * (11.0 if grounded else 3.0)))
	if _spring(dt, pad): return
	vy -= (17.0 if vy > 0.0 else 23.0) * dt # quicker down than up
	var pre := Vector3(velocity.x, 0, velocity.z); var fell := -vy; var air := not grounded
	var fl: Dictionary = w.inside.flight(global_position - w.IN) if inside and grounded and vy <= 0.0 and not sneaking else {}
	if not fl.is_empty(): # the stairs carry him up at the pace his feet go. Two at a time at a push, never more than legs can do
		var top := (2.55 if run else 1.75) if h.flex.climb.way > 0.0 else (2.7 if run else 1.5); var al := velocity.dot(fl.up); velocity -= fl.up * (al - clampf(al, -top, top)); var d: float = (global_position - fl.at).dot(fl.up); var L: float = fl.n * fl.run
		vy = velocity.dot(fl.up) * fl.rise / fl.run - .25 if d > -.05 and d < L + .02 else -1.0
	h.flex.stair = fl
	if not go_.is_empty(): # the last step in
		go_.t -= dt; var gq: Ped = go_.q if is_instance_valid(go_.q) else null
		if gq == null or go_.t <= 0.0: go_ = {}; velocity.x *= .12; velocity.z *= .12
		else:
			var gd := gq.global_position - global_position; gd.y = 0.0; var gl := gd.length(); var gv := gd / maxf(gl, .01) * (float(go_.v) if gl > 1.15 else 0.0); velocity = Vector3(gv.x, velocity.y, gv.z)
	velocity.y = vy; velocity *= World.sk; move_and_slide(); velocity /= World.sk; grounded = is_on_floor()
	if grounded: vy = -1.0
	if not inside:
		var g := Town.height(global_position.x, global_position.z)
		if global_position.y <= g + (.12 if vy <= 0 else 0.0): global_position.y = lerpf(global_position.y, g, 1.0 - exp(-dt * 22)) if global_position.y > g - .4 else g; grounded = true; vy = 0.0
	else: # whatever happens, he stays in the room
		var was := global_position; global_position = w.IN + w.inside.keep(was - w.IN)
		if global_position.y < w.IN.y - .3: global_position.y = w.IN.y; vy = 0.0
		if global_position.distance_to(was) > .02: caught += 1; if caught < 3 and OS.has_environment("DBG"): print("LOG caught ", w.in_key, " ", was - w.IN, " -> ", global_position - w.IN, " half ", w.inside.size * .5, " busy ", w.busyact)
	if air and grounded and fell > 3.0: h.flex.land(fell); Au.play("step", .7, -4 + fell)
	_touch(dt, pre, sp)
	if pad.take("dodge") and (busy <= .1 or hit_buf > 0.0 or not go_.is_empty() or combo_t > .2) and dodge_t <= .05 and G.s.stam > 6: swing_id += 1; go_ = {}; hit_buf = 0.0; h.play("dodge", 1.25, true); busy = .30; inv_t = .40; dodge_t = .40; G.s.stam -= 6; velocity += (dir.normalized() if sp > 0 else global_basis.z) * 9.0; w.bust = maxf(0, w.bust - .35); Au.play("whoosh")
	if pad.take("aim"): sights = not sights and G.s.weapon == "pistol" and not inside; Au.play("tick", 1.3 if sights else .9)
	if sights:
		if G.s.weapon != "pistol" or inside or car or dead: sights = false
		elif busy <= 0.0 or h.cur in ["aim", "fire"]: rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-dt * 20.0))
	if pad.take("attack"): hit_buf = .32; lift_t = 0.0
	elif pad.held.has("attack") and G.s.weapon != "pistol" and lift_t >= 0.0 and w.fighting():
		lift_t += dt
		if lift_t > .24 and busy <= .12: lift_t = -1.0; hit_buf = 0.0; _attack("lift")
	if hit_buf > 0.0 and busy <= .06 and not inside: hit_buf = 0.0; _attack()
	var v := Vector2(velocity.x, velocity.z).length(); var steady: bool = h.flex.st.is_empty()
	if not steady and h.cur != "idle" and grounded and Human.stride(h.cur): h.play("idle")
	if busy > 0: return
	h.flex.feet = grounded; h.flex.floor_y = global_position.y if inside else NAN; h.flex.puff = move_toward(h.flex.puff, 1.0 - G.s.stam / 60.0 if G.s.stam < 60 else 0.0, dt * .5); was_run = maxf(0.0, was_run - dt) if v < 4.6 else 1.5
	gone = lerpf(gone, v, 1.0 - exp(-dt * 12.0)); still = 0.0 if v > .30 else still + dt; walking = still < .22 if walking else v > .55 # legs settle on a pace, they do not twitch at every knock
	if walking or not grounded: idle_t = 0.0
	if not grounded:
		if air_t > .06 and not h.cur in ["leap", "hop"]: h.play("leap" if gone > 2.4 else "hop"); h.ap.seek(.30, true) # walked off an edge
	elif not walking or not steady:
		var hot := w.fighting(); idle_t += dt; if sights: h.play("aim"); return
		if sneaking and not hot: h.play("sneak", .04); idle_t = 0.0 # stays down, barely moving
		else: h.play("guard" if combo_t > -2.0 and hot else ("aim" if G.s.weapon == "pistol" and hot else ("idle" if fmod(idle_t, 17.0) < 9.0 else "idle2")))
		if not hot and not sneaking: _fidget(dt)
	elif sneaking: h.play("sneak", maxf(gone, .4) / 1.19)
	elif Harm.limp(): h.play("walk_limp", maxf(gone, .6) / 1.15)
	elif h.flex.climb.w > .3 and not h.flex.stair.is_empty(): # the clip only does the arms and the back; the legs are put on the treads
		h.play("jog" if gone > 1.9 else "walk", 1.0); var c := h.flex.climb; var len := h.ap.current_animation_length; var off := wrapf(c.phase - h.ap.current_animation_position / len, -.5, .5); h.ap.speed_scale = clampf(1.0 + off * 6.0, .0, 3.4) * len / 1.0
	else: h.go(maxf(gone, .7))
	_glance(dt)

## Up and over. The path is worked out from the real wall, so hands meet the top and feet clear it.
static var caught := 0 # how often that was needed: tests want none
var over := {}; var walking := false; var gone := 0.0; var still := 9.0
## One button. A wall in front: over it, even if you press a moment early or a moment after leaving the ground. Otherwise a jump.
var ahead := {}; var goal_w := {}; var press_t := 0.0; var reach_t := 0.0; var air_t := 0.0; var wind := 0.0
func _spring(dt: float, pad: Pad) -> bool:
	air_t = 0.0 if grounded else air_t + dt; press_t -= dt; reach_t -= dt; if pad.take("jump"): press_t = .18
	if w.inside: # a hop on the spot, nothing to climb
		if press_t > 0.0 and grounded and busy <= 0.0: _leap(0.0)
		return false
	if wind > 0.0: # knees bent, about to go
		wind -= dt; if wind <= 0.0: _launch(4.9)
		return false
	if press_t > 0.0 or reach_t > 0.0:
		var v := Vector2(velocity.x, velocity.z).length()
		if busy <= .05:
			var c := w.acts.doors.climbable(.95 + v * .045)
			if not c.is_empty(): press_t = 0.0; reach_t = 0.0; sneaking = false; climb(c); return true
		if press_t > 0.0 and air_t < .11 and vy <= .5 and busy <= .05:
			var far := w.acts.doors.climbable(.95 + v * .42) if v > 1.6 and grounded else {}
			if not far.is_empty(): goal_w = far; reach_t = .50; press_t = 0.0; sneaking = false
			else: _leap(v)
		elif reach_t > 0.0 and reach_t <= dt and grounded: _leap(v)
	else: goal_w = {}
	return false
func _leap(v: float) -> void:
	press_t = 0.0; goal_w = {}; sneaking = false
	if v > 2.2: _launch(5.2 + minf(v, 6.3) * .06); reach_t = .55; return
	wind = .085; h.flex.dip_v -= 1.5; h.flex.feet = true # standing: down first, then up
func _launch(up: float) -> void:
	wind = 0.0; vy = up; grounded = false; air_t = .12; var fast := Vector2(velocity.x, velocity.z).length() > 2.2; h.flex.feet = false; h.play("leap" if fast else "hop", 1.0, true); G.s.stam = maxf(0.0, G.s.stam - 4.0 * Perk.fx("stam") * (.5 if G.lvl("agility") >= 25 else 1.0)); if fast: G.add_xp("agility", 1)
	Au.play("jump", 1.05, -5)
	if fast: var k := -global_basis.z * .7; velocity.x += k.x; velocity.z += k.z
func climb(c: Dictionary) -> void:
	var n: Vector3 = c.n; var D := absf((c.over - c.wall).dot(n)); var fy: float = c.get("y", global_position.y); var m := Act.hop(c.top, c.over.y - fy, D); over = c.duplicate(); over.m = m; over.t = 0.0; over.tall = c.top > 1.15; over.dur = m.len; over.o = Vector3(c.wall.x, fy, c.wall.z); over.yaw = rotation.y
	var b := Basis(Vector3.UP, atan2(n.x, n.z)); over.b = b; over.d = global_position - (over.o + b * (m.root[0] as Vector3)) # where we really are when it starts, eased away in the first strides
	velocity = Vector3.ZERO; vy = 0.0; h.flex.stop(); h.flex.feet = false; h.once("over", m.anim); G.s.stam = maxf(0, G.s.stam - (14 if over.tall else 6)); G.add_xp("agility", 14 if over.tall else 6); Au.play("thud", 1.2, -4); collision_mask = 0
func letgo() -> void: # whatever moved him, he's no longer on the wall
	if over.is_empty(): return
	over = {}; collision_mask = 3; h.flex.feet = true
func _over(dt: float) -> void:
	var c := over; c.t += dt * Perk.fx("climb") * (1.0 + minf(.2, G.lvl("agility") * .005)); var m: Dictionary = c.m; var f: float = clampf(c.t * 30.0, 0.0, m.root.size() - 1.001); var i := int(f); var r: Vector3 = (m.root[i] as Vector3).lerp(m.root[i + 1], f - i); var e := smoothstep(0.0, .26, c.t)
	rotation.y = lerp_angle(c.yaw, (c.b as Basis).get_euler().y, e); global_position = c.o + (c.b as Basis) * r + c.d * (1.0 - e)
	if c.t > (.32 if c.tall else .18) and not c.has("s1"): c.s1 = true; Au.play("wood", 1.15, -8)
	if c.t > m.land and not c.has("s2"): c.s2 = true; Au.play("step", .75, -1); Au.play("fall", 1.5, -14); w.birds.startle(global_position, 6)
	if c.t >= m.len or (c.t > m.land + .15 and UI.pad.move.length() > .3): letgo(); grounded = true; h.play("idle") # push the stick to run straight out of the landing

## Breath. Once it has all gone it stays gone until there is a proper lungful back, so nobody stops and starts
const BACK := 30.0
var blown := false; var slope := 0.0
func breathe(dt: float, k: float) -> void: ## k: how much goes a second. Less than nothing gives it back
	G.s.stam = clampf(G.s.stam - dt * (k if k > 0.0 else k * Perk.w("fi_back", 1.25)), 0.0, 100.0)
	if G.s.stam <= 0.0: blown = true
	elif blown and G.s.stam >= BACK: blown = false
static func lungs() -> float: return 1.0 + G.lvl("fitness") * .025 ## how much longer he lasts for being fit: half as long again at 20, over three times at 99
func drain(k := 4.4) -> float: ## what flat out costs him here. 23 seconds on the level to begin with
	return k * (.6 if G.wanted > 0.0 and w.hunt.ago < 6.0 else 1.0) * (.75 if G.s.flags.has("edge_lungs") else 1.0) * Feats.with("runner", .85) * Perk.w("fi_wind", .85) * Perk.fx("stam") / lungs() * clampf(1.0 + slope * (9.0 if slope > 0.0 else 5.0), .5, 2.6)

## On two wheels: pedal, brake, lean into the bend. The stick steers, the camera falls in behind.
func _wheels(dt: float, mv: Vector2) -> void:
	var rd := w.rides; var pad := UI.pad; for x in ["sneak", "dodge", "attack", "gas", "brake", "run"]: pad.take(x)
	if pad.take("horn"): Au.play("chime" if rd.kind != "scoot" else "beep", 2.0, -4); w.birds.startle(global_position, 9); for q: Ped in w.peds: if q.visible and q.state == "walk" and q.global_position.distance_to(global_position) < 9.0: q.minding = self; q.wait = maxf(q.wait, .5)
	if pad.take("exit"): w.acts.run("getoff", null); return
	var tired: bool = G.s.needs.energy < 8 or G.s.hp < 20; slope = Hill.tilt(global_position.x, global_position.z).dot(Vector2(-global_basis.z.x, -global_basis.z.z)) if grounded else 0.0; rd.slope = slope; var sprint: bool = pad.held.has("run") and rd.kind != "scoot" and not blown; rd.stood = sprint; var go: bool = pad.held.has("gas") or pad.held.has("run") or mv.y < -.45; var stop: bool = pad.held.has("brake") or mv.y > .7
	var was_y := rotation.y; var r := rd.push(dt, mv.x, go, stop, sprint, tired); rotation.y += r
	if grounded and Weather.slide(w, rd, dt, r / maxf(dt, .001), stop): # the tyres went before he did
		var out := global_basis.x * signf(r); rd.wear(60.0); Au.play("crash", 1.9, -14); rd.hop_off(); struck(out, 2.3 * (.6 if G.s.inv.has("helmet") else 1.0)); G.s.hp = maxf(8.0, G.s.hp); return
	if go and rd.kind != "scoot": breathe(dt, drain(4.0) * Perk.fx("puff") * (1.0 - minf(.3, G.lvl("cycling") * .006)) if sprint else (3.0 * (slope - .055) / .06 / lungs() if slope > .055 else -4.0)); step_t += dt * ((1.0 if sprint else .4) + maxf(slope, 0.0) * 6.0) # a steep one takes it out of you even sitting down
	else: breathe(dt, -13.0)
	if step_t > 12.0: step_t = 0.0; G.add_xp("cycling", 11); G.add_xp("fitness", 2)
	var f := -global_basis.z; velocity.x = f.x * rd.v; velocity.z = f.z * rd.v; vy -= 19.0 * dt
	if pad.take("jump") and grounded and rd.v > 1.5: vy = 3.5; grounded = false; Au.play("jump", 1.3, -8)
	var pre := Vector3(velocity.x, 0, velocity.z); var air := not grounded; var fell := -vy; velocity.y = vy; velocity *= World.sk; move_and_slide(); velocity /= World.sk; grounded = is_on_floor(); if grounded: vy = -1.0
	var g := Town.height(global_position.x, global_position.z)
	if global_position.y <= g + (.12 if vy <= 0 else 0.0): var up_ := g - global_position.y; global_position.y = lerpf(global_position.y, g, 1.0 - exp(-dt * 22)) if global_position.y > g - .4 else g; grounded = true; vy = 0.0; if up_ > .04 and rd.v > 2.0: rd.jolt(up_ * 9.0)
	if air and grounded and fell > 1.0: rd.jolt(fell * .4); Au.play("step", .9, -8)
	if is_on_wall():
		var n := get_wall_normal(); n.y = 0; n = n.normalized(); var into := -pre.dot(n)
		if into > 6.2 and bump_t <= 0.0: # over the bars
			var hel: float = .45 if G.s.inv.has("helmet") else 1.0; rd.v = 0.0; rd.wear(120.0); Au.play("crash", 1.7, -10); w.rides.hop_off(); struck(n, 2.4 + into * .5 * hel); G.s.hp = maxf(5.0, G.s.hp); return
		rd.v = maxf(0.0, Vector2(velocity.x, velocity.z).length() if into < 2.0 else rd.v * .25)
	if air_t < .2: _touch(dt, pre, minf(rd.v, .05))
	var v := Vector2(velocity.x, velocity.z).length(); h.flex.feet = false; gone = v; rd.ride(dt, v, wrapf(rotation.y - was_y, -PI, PI) / maxf(dt, .001))

## Walls, cars and people answer back. What the body does depends on what was hit, how fast, and on which side.
func _touch(_dt: float, pre: Vector3, sp: float) -> void:
	var f := h.flex; var fast := pre.length(); var fw := -global_basis.z
	if w.clatter: var kp := w.clatter.feet(global_position, pre); if kp < 1.0: velocity.x *= kp; velocity.z *= kp
	if is_on_wall() and sp > .1 and bump_t <= 0.0 and f.st.is_empty():
		var n := get_wall_normal(); n.y = 0; n = n.normalized(); var imp := -pre.dot(n); var ang := rad_to_deg(acos(clampf(fw.dot(-n), -1.0, 1.0))); var lat := global_basis.x.dot(-n); var r := lat > 0.0 if absf(lat) > .08 else randf() < .5
		var c: PhysicsBody3D = null
		for i in get_slide_collision_count(): if get_slide_collision(i).get_collider() is Car or get_slide_collision(i).get_collider() is Parking.Stood: c = get_slide_collision(i).get_collider()
		var hp := global_position - n * .30; for i in get_slide_collision_count(): if absf(get_slide_collision(i).get_normal().y) < .5: hp = get_slide_collision(i).get_position()
		var made := ""; if imp > .9 and c == null and w.clatter: made = w.clatter.indoor(hp, n, imp) if w.inside else w.clatter.hit(hp, -n, imp)
		var thud := 0.0 if made == "" else -9.0 # the thing itself makes the noise
		if imp > 2.2 and ang < 36.0: # square on: a hand and the shoulder meet it, then a step or two back
			var hard := imp > 4.4; bump_t = 1.0; busy = maxf(busy, .46 if hard else .30); f.act("fend_r" if r else "fend_l", 1.0 if hard else .8); f.shove(n, 1.5 if hard else .8); f.stagger(n, .62 if hard else .24, .56 if hard else .38); Au.play("fall", 1.25, (-5 if hard else -11) + thud); w.kick(.07 if hard else .02)
			if hard:
				G.s.stam = maxf(0, G.s.stam - 4)
				if h is Hero: (h as Hero).wince(.7)
				get_tree().create_timer(.75).timeout.connect(func(): if is_instance_valid(self) and velocity.length() < 1.0: h.flex.act(["dust", "roll", "clutch"].pick_random()))
		elif imp > 1.3 and ang < 70.0: # at an angle: that shoulder takes it and we slide off along the wall
			var tg := (pre + n * imp).normalized(); bump_t = .7; f.act("barge_r" if r else "barge_l", clampf(imp / 3.0, .5, 1.0)); f.shove((n * .85 + tg * .3).normalized(), clampf(imp * .32, .6, 1.4)); velocity = tg * fast * .55 + Vector3(0, velocity.y, 0); Au.play("thud", 1.3, thud)
		elif imp > .3 and fast > 2.6: # brushing past
			bump_t = .6; f.act("graze_r" if r else "graze_l"); f.shove(n, .35); Au.play("cloth", .9, -5)
		if c and imp > 1.0: c.rock(-n, imp)
	if w.inside: return
	for q: Ped in w.peds + w.cops + [w.dazza]:
		if not q.visible or q.state in ["down", "dead", "off", "tumble"]: continue
		var to := q.global_position - global_position
		if absf(to.y) > 1.2 or absf(to.x) > 1.6 or absf(to.z) > 1.6: continue
		to.y = 0; var d := to.length()
		if d < .62 and d > .01:
			var dir := to / d; var into := pre.dot(dir)
			if into > .9 and into < 3.6 and q.bump_t <= 0.0 and q.state != "fight": _brush(q, dir, into, fw)
			elif into > .9 and q.bump_t <= 0.0 and q.state != "fight":
				var lat := global_basis.x.dot(dir); var ahead := fw.dot(dir); q.bumped(dir, into, self); Au.play("thud", 1.15, -4.0)
				if ahead > .80: # face to face
					f.shove(-dir, clampf(into * .30, .4, 1.5)); f.act("fend_r" if lat > 0 else "fend_l", clampf(into / 4.0, .35, .8))
					if into > 2.2: f.stagger(-dir if into < 4.4 else dir, .20 if into < 4.4 else .55, .36 if into < 4.4 else .55); busy = maxf(busy, .26 if into < 4.4 else .44)
				else: f.shove(-dir, clampf(into * .28, .4, 1.4)); f.act("barge_r" if lat > 0 else "barge_l", clampf(into / 2.5, .5, 1.0)); velocity *= .8 # shoulder to shoulder
				if into > 4.4: _over_he_goes(-dir, into, ahead > .55)
			elif into > .12: q.pressed(dir, _dt, self)
			var vi := velocity.dot(dir); if vi > 0.0 and q.state != "tumble": velocity -= dir * vi # solid: we slide round them rather than sink in and get thrown back out
			var pen := minf(.62 - d, .9 * _dt + (.62 - d) * (1.0 - exp(-_dt * 9.0))); global_position -= dir * pen * .75; q.shift(dir * pen * .25)

## Walking past somebody a bit close: shoulders turn, both carry on.
func _brush(q: Ped, dir: Vector3, k: float, fw: Vector3) -> void:
	var r := global_basis.x.dot(dir) > 0.0; h.flex.act("graze_r" if r else "graze_l", .8); q.brushed(dir, k, self); var sd := dir.cross(Vector3.UP); if sd.dot(fw) < 0.0: sd = -sd
	velocity = velocity.lerp(sd * velocity.length(), .35); Au.play("cloth", .9, -8)
## Ran flat into somebody: both of them go over.
func _over_he_goes(dir: Vector3, k: float, square: bool) -> void:
	Au.play("hit", .8, -4); w.kick(.12); if not square: h.flex.act("stumble", 1.0); return
	busy = 1.75; inv_t = 1.2; bump_t = 2.0; sneaking = false; h.flex.stop(); rotation.y = atan2(-dir.x, -dir.z) + PI; velocity = dir * 1.2; h.play("down", 1.5, true); h.ap.seek(.52, true); Au.play("fall", 1.05); if k > 5.5 and randf() < .04: w.harm.add(["ankle", "arm"].pick_random(), 1)
	await get_tree().create_timer(.85).timeout
	if not dead and car == null and h.cur == "down": h.play("getup", 1.5, true); await get_tree().create_timer(.9).timeout; if not dead and h.cur == "getup": h.play("idle")

## Knocked over by a car.
func struck(dir: Vector3, k: float) -> void:
	if dead or inv_t > 0.0: return
	inv_t = 2.6; busy = 2.5; bump_t = 2.6; G.s.hp -= clampf((k - .8) * 2.7, 3, 70); Au.play("fall", .9); Au.play("hurt"); w.kick(.22); w.hurt_flash = 1.0; w.harm.car(k); h.flex.stop(); rotation.y = atan2(dir.x, dir.z); velocity = dir * k * .9; Handset.drop(clampf(k * .09, .2, .8))
	if G.s.hp <= 0: G.s.hp = 0; dead = true; h.play("knock_b", 1.2, true); w.on_player_down(); return
	h.play("knock_b", 1.15, true); await get_tree().create_timer(1.35).timeout
	if not dead and car == null: h.play("getup", 1.35, true)

func _fidget(dt: float) -> void: # nobody stands perfectly still
	if was_run > 0.0 and G.s.stam < 35 and idle_t > .2: was_run = 0.0; h.flex.act("pant"); return
	fid_t -= dt
	if fid_t > 0.0 or idle_t < 3.0 or h.flex.busy() or h.held: return
	fid_t = randf_range(5.0, 11.0); var n: Dictionary = G.s.needs; var c := ["watch", "scratch", "roll", "around", "peek", "tap", "sigh"]
	if Coat.now() < 34.0: c += ["shiver", "shiver", "shiver"]
	if n.get("energy", 100) < 40: c += ["yawn", "yawn", "yawn", "stretch"]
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

## Fighting. A tap during a swing is kept and used the moment the swing is done, the stick picks who, and he closes the gap himself.
var sights := false; var lift_t := 0.0; var hit_buf := 0.0; var dodge_t := 0.0; var open_t := 0.0; var go_ := {}; var swing_id := 0
func _pick(r: float) -> Ped: ## whoever he's pushing towards, or else whoever is nearest in front
	var st: Vector2 = UI.pad.move; if st.length() < .35: return w.nearest_foe(r, false)
	var d := Vector3(st.x, 0, -st.y).rotated(Vector3.UP, w.cam_yaw).normalized(); var b: Ped = null; var bs := 1e9
	for q: Ped in w.peds + w.cops:
		if not q.visible or q.state in ["down", "dead", "off"]: continue
		var to := q.global_position - global_position; to.y = 0.0; var L := to.length(); if L > r or L > 1.2 and q.state != "fight" and L > 2.4: continue
		if L > 1.4 and w.wall_between(global_position + Vector3(0, 1.2, 0), q.global_position + Vector3(0, 1.2, 0)): continue
		var s := L * (1.9 - d.dot(to.normalized())) - (2.0 if q.state == "fight" else 0.0); if s < bs: bs = s; b = q
	return b
func _attack(how := "") -> void:
	var wp: String = G.s.weapon; var gun := wp == "pistol"; var fast := velocity.length() > 4.3 and how == ""; var t := w.nearest_foe(36.0, true) if gun else _pick((6.5 if fast else 4.4) if w.fighting() else 2.6)
	if gun and sights: _aimed(); return
	if t: var d := t.global_position - global_position; rotation.y = atan2(-d.x, -d.z)
	swing_id += 1; var id := swing_id
	if gun:
		h.play("fire", 1.0, true); busy = .24 * Perk.fx("rate"); Au.play("shot"); w.muzzle(global_position + -global_basis.z * .8 + Vector3(0, 1.42, 0)); w.kick(.11); if t: Flair.add("shot", 11.0)
		w.cam_pitch = minf(w.cam_pitch + .006, .32); w.panic(global_position, 45); w.crime("Discharging a firearm", 3.0, 60.0 * Perk.w("we_quiet", .8))
		if t == null: return
		var far := clampf((t.global_position.distance_to(global_position) - 8.0) / 28.0, 0.0, 1.0)
		if randf() < (lerpf(.92, .60, far) + G.lvl("guns") * .006 + Perk.p("we_aim", .12)) * Perk.fx("aim"):
			var head := randf() < .10 + G.lvl("guns") * .003; w.tracer(global_position - global_basis.z * .8 + Vector3(0, 1.42, 0), t.global_position + Vector3(0, 1.62 if head else 1.25, 0))
			t.hurt(DB.GEAR.pistol[4] * (1.8 if head else 1.0) * (1.0 + G.lvl("guns") * .006) * Perk.fx("gun"), global_position, true); G.add_xp("guns", 34); w.on_hit(t, true); w.stop_(.035)
			if head: w.smack(t.global_position + Vector3(0, 1.9, 0), true)
		else: w.tracer(global_position - global_basis.z * .8 + Vector3(0, 1.42, 0), t.global_position + Vector3(randf_range(-.6, .6), 1.9, randf_range(-.6, .6)))
		return
	combo = combo + 1 if combo_t > 0 else 1; combo_t = 1.15; var blunt := wp in ["bat", "crowbar"]; var fin := combo % (3 if blunt else 4) == 0 or how == "lift"; var stinger: bool = fast and t != null and t.global_position.distance_to(global_position) > 2.4 and wp != "knife"; fin = fin or stinger; var big := fin or open_t > 0.0
	var a: String = (["jab", "cross", "hook", "kick" if G.lvl("brawling") >= 5 else "cross"][(combo - 1) % 4]) if wp == "" else ("stab" if wp == "knife" else "swing")
	if stinger and wp == "": a = "kick"
	elif how == "lift" and wp == "": a = "hook"
	var wind_: float = {jab = .10, cross = .12, hook = .15, kick = .20, stab = .12}.get(a, .21); busy = {jab = .23, cross = .27, hook = .31, kick = .44, stab = .30}.get(a, .40) * (Perk.w("we_quick", .88) if wp != "" else 1.0)
	h.play(a, 1.3, true); Au.play("whoosh", randf_range(.92, 1.1)); var gap_ := t.global_position.distance_to(global_position) if t else 0.0
	if t: go_ = {q = t, t = wind_ + .05, v = clampf((gap_ - 1.15) / maxf(wind_, .08), 0.0, 17.0)}; wind_ += clampf((gap_ - 2.6) * .05, 0.0, .1)
	else: velocity += -global_basis.z * 1.6
	await get_tree().create_timer(wind_).timeout
	if id != swing_id or dead or not is_instance_valid(t): return
	var all := [t]
	if blunt or a == "kick": for q: Ped in w.peds + w.cops: if q != t and q.visible and q.state == "fight" and q.global_position.distance_to(global_position) < 2.3 and (-global_basis.z).dot((q.global_position - global_position).normalized()) > .15: all.append(q) # a wide swing catches whoever's in it
	for q: Ped in all:
		if Vector2(q.global_position.x - global_position.x, q.global_position.z - global_position.z).length() > 2.6 or q.state in ["down", "dead"]: continue
		var sm := 1.5 if G.lvl("strength") >= 50 else (1.3 if G.lvl("strength") >= 30 else (1.1 if G.lvl("strength") >= 10 else 1.0)); var dmg := (10.0 + G.lvl("brawling") * .22) if wp == "" else float(DB.GEAR[wp][4]) * (1.0 + G.lvl("weapons") * .008) * Perk.w("we_grip", 1.08)
		dmg *= (Perk.fx("fists") if wp == "" else Perk.fx("melee")) * Harm.punch() * sm * (1.6 if fin else 1.0) * (1.7 if open_t > 0.0 else 1.0) * (1.0 if q == t else .6) * Flair.bonus() * (1.15 if q.up > 0.0 else 1.0) * Perk.w("sg_heavy", 1.08) * (Perk.w("br_combo", 1.2) if fin and wp == "" else 1.0)
		q.took = "hit2" if a in ["hook", "stab", "kick", "swing"] and randf() < .6 else "hit"; q.hurt(dmg, global_position, wp == "knife"); q.reel(global_position, (.6 if how == "lift" or q.up > 0.0 else (7.0 if stinger else (4.6 if big else 1.5))), .85 if big else .42); _style(q, a, how, stinger, big); hits += 1; Au.play("hit" if wp != "knife" else "stab", randf_range(.9, 1.1)); w.on_hit(q, wp == "knife")
		G.add_xp("brawling" if wp == "" else "weapons", 7 + (6 if fin else 0)); G.add_xp("strength", 2); w.kick(.16 if big else .07); w.stop_(.085 if big else .045)
		if big or hits % 3 == 1: w.smack(q.global_position + Vector3(0, 1.75, 0), false)
	open_t = 0.0
func _style(q: Ped, a: String, how: String, sting: bool, big: bool) -> void: ## up in the air, kept there, or sent down the road
	if q.state in ["down", "dead"]: Flair.add("finish", 26.0); return
	if how == "lift": q.toss(5.2); Flair.add("lift", 24.0); Flair.say("UP YOU GO")
	elif q.up > 0.0:
		if q.juggled < 7: q.toss(2.9 - q.juggled * .28)
		Flair.add("air " + a, 20.0)
	elif open_t > 0.0: Flair.add("counter", 30.0); Flair.say("COUNTER")
	elif sting: Flair.add("charge", 20.0); Flair.say("COMING THROUGH")
	else: Flair.add(a + G.s.weapon + str(big), 16.0 if big else 10.0)
func _aimed() -> void: ## where he's pointing, and nowhere else
	h.play("fire", 1.0, true); busy = .24 * Perk.fx("rate"); Au.play("shot"); var mz := global_position - global_basis.z * .8 + Vector3(0, 1.42, 0); var on := Flair.sights(w); w.muzzle(mz); w.kick(.09); w.cam_pitch = minf(w.cam_pitch + .016 * (1.0 - minf(.6, G.lvl("guns") * .008)), .32); w.cam_yaw += randf_range(-.006, .006)
	w.panic(global_position, 45); w.crime("Discharging a firearm", 3.0, 60.0 * Perk.w("we_quiet", .8)); w.tracer(mz, on.p if not on.is_empty() else w.cam.global_position - w.cam.global_basis.z * 60.0)
	if on.is_empty(): return
	var q: Ped = on.q; q.hurt(DB.GEAR.pistol[4] * (2.4 if on.head else 1.1) * (1.0 + G.lvl("guns") * .006) * Perk.fx("gun") * Flair.bonus(), global_position, true); G.add_xp("guns", 52 if on.head else 38); w.on_hit(q, true); w.stop_(.06 if on.head else .035); Flair.add("head" if on.head else "shot", 30.0 if on.head else 13.0)
	if on.head: Flair.say("HEADSHOT"); Au.play("good", 1.5, -6)
func hurt(d: float, from: Vector3) -> void:
	if dead: return
	if dodge_t > 0.0: # let them swing, be somewhere else
		dodge_t = 0.0; open_t = 1.6; inv_t = maxf(inv_t, .5); busy = minf(busy, .08); Flair.add("slip", 24.0); w.slow = .30; G.s.stam = minf(100.0, G.s.stam + 14.0); G.add_xp("agility", 9); Au.play("whoosh", 1.5); var f := w.nearest_foe(2.8, false)
		if G.lvl("brawling") >= 30 and f: combo_t = 1.2; f.hurt(18, global_position); UI.toast("COUNTER!", UI.TEAL)
		else: UI.toast("SLIPPED IT. HIT BACK!", UI.TEAL)
		return
	if inv_t > 0: return
	inv_t = .42; go_ = {}; d *= .85; Flair.hurt()
	Outfit.soil(d * .3); G.s.hp -= d * Feats.with("champ", .85) * Perk.w("sg_hide", .92) * Perk.w("br_roll", .92) * Perk.fx("hurt") * (1.0 - minf(.3, G.lvl("strength") * .004)); Au.play("hurt"); w.kick(.14); w.hurt_flash = 1.0; w.harm.blow(d); w.row.theirs(from)
	if car == null: h.play(["hit", "hit", "hit2"].pick_random(), 1.25, true); busy = .24; var k := global_position - from; k.y = 0; velocity += k.normalized() * 3; h.flex.shove(k, 2.0)
	if G.s.hp <= 0: G.s.hp = 0; dead = true; h.play("down", 1.0, true); w.on_player_down()

var _soft: MeshInstance3D
func _process(_d: float) -> void: ## the shade he stands in, while he is on his own two feet
	if _soft == null: _soft = Human.footshade(self)
	_soft.visible = h != null and h.visible and car == null and grounded and over.is_empty() and Settle.on.is_empty() and not (w and w.rides and w.rides.on) and absf(h.position.y) < .05
