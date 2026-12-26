class_name Ped
extends Node3D
## Townsperson or officer. Pooled and recycled around the player.

var h: Human; var look := {}; var w: World
var cop := false; var armed := false; var state := "walk"; var hp := 60.0; var nerve := .5; var wealth := .4; var power := 5.0
var loop: Town.Walk; var side := 0.0; var along := 0.0; var sgn := 1.0; var pace := 1.4; var cd := 0.0; var st := 0.0; var robbed := false; var buyer := false; var under := false; var chatted := false; var fdir := Vector3.FORWARD; var home_anim := ""; var fid := ""; var stun := 0.0; var vel := Vector3.ZERO; var bump_t := 0.0; var off := Vector3.ZERO; var gait := "walk"; var look_t := 0.0; var stare := 0.0; var fid_t := 4.0; var said := 0.0; var fall_f := false; var turn_to: Node3D; var wary := 0.0; var seen_t := 0.0; var dodge := 0.0; var dodge_to := 0.0
const BUMP := ["Oi, watch it.", "Eyes front, mate.", "Excuse you.", "You blind or what?", "Mind out.", "Do you mind?", "Careful!", "Bloody hell.", "Knobhead.", "Sorry. Wait, no, that was you.", "I'm walking here. Allegedly.", "Manners cost nothing.", "Tourists. Honestly.", "Watch the coat!"]
const FELL := ["What the fuck!", "You absolute prick!", "My bloody hip!", "Are you mental?", "I just had this cleaned!", "Ow. Ow. Ow.", "Somebody saw that, right?"]
const SHY := ["Oh! Sorry, love.", "Whoops, my fault.", "Sorry, miles away.", "Pardon me."]

# people with something to do: which spot, where exactly, what they are doing, who they are with
var resident := false; var spot := -1; var at := Vector3.ZERO; var facing := Vector3.FORWARD; var doing := ""; var mate: Ped; var turn_t := 0.0; var dog = null; var wait := 0.0; var minding: Node3D; var vis_speed := 0.0
const DOING := {phone = ["phone", "phone"], smoke = ["smoke", "cig"], dig = ["dig", "spade"], water = ["water", "can"], harvest = ["harvest", ""], chop = ["chop", "axe"], use = ["kneel", ""], idle = ["foldarms", ""], sit = ["sit", ""], lounge = ["lounge", ""], swing = ["sit", ""], walk_carry = ["walk_carry", "crate"], yoga = ["yoga", ""], detect = ["walk_detect", "detector"], serve = ["foldarms", ""], read = ["read", "book"], sing = ["talk", ""], paint = ["paint", "brush"], fish = ["fish", "rod"], push = ["walk_push", ""], listen = ["listen", ""], guitar = ["guitar", ""], preach = ["preach", ""], tea = ["tea", ""]}
func take_spot(i: int, p: Vector3, f: Vector3, act: String) -> void:
	reset(); spot = i; at = Vector3(p.x, maxf(p.y, Town.height(p.x, p.z)), p.z); facing = f; doing = act; mate = null; state = "spot"; visible = true; st = randf() * 4.0; turn_t = randf_range(1, 5); global_position = at; rotation.y = atan2(-f.x, -f.z); h.position = Vector3.ZERO; along = 0.0; sgn = 1.0; var d: Array = DOING.get(act, ["idle", ""]); h.hold(d[1]); h.wear("guitar" if act == "guitar" else "")
	if act in ["dig", "water", "harvest", "yoga"]: nerve = minf(nerve, .7)
# out with somebody: the second of the pair keeps step with the first
var lead: Ped; var together := false; var slow := false; var owed := 0.0
func join() -> void:
	loop = lead.loop; sgn = lead.sgn; along = lead.along - sgn * .15; lead.side = -.37; side = .37; pace = lead.pace; if look.get("old", false) or lead.look.get("old", false): pace = minf(pace, 1.05); lead.pace = pace
	if lead.gait == "walk_phone": lead.gait = "walk"
	global_position = lp(along); state = "walk"; together = true; turn_t = randf_range(3, 14); if gait == "walk_phone": gait = "walk"
## Returns true while the pair is standing still.
func _paired(dt: float, d: float) -> bool:
	if not is_instance_valid(lead) or not lead.visible or lead.state in ["off", "spot"] or lead.loop != loop: together = false; return false
	if lead.state in ["fight", "flee", "tumble", "down", "dead", "hands"]: # whatever has happened to them, it is your problem too
		together = false; h.play("idle")
		if lead.state == "fight" or (lead.state in ["down", "dead"] and nerve > .7): state = "fight" if nerve > .55 else "flee"; st = 1.0; bark(["Leave them alone!", "Get off!", "Oi! Oi!", "Somebody ring the police!"], 2.2)
		elif lead.state == "tumble": wait = 4.5; minding = lead; bark(["You alright? Oh my God.", "Did you see that? Did you SEE that?", "Watch where you're going, mate!"], 2.4)
		elif lead.state in ["down", "dead"]: state = "flee"; st = 1.0; bark(["Help! Somebody help!", "Oh my God. Oh my God."], 2.4)
		return false
	pace = lead.pace * (1.0 + clampf(((lead.along - along) * lead.sgn - .15) * .8, -.35, .35)); sgn = lead.sgn; turn_t -= dt
	if h.flex and h.flex.active and look_t > .5: h.flex.aim = lead if fmod(st, 5.0) < 2.2 else null
	if turn_t < 0.0:
		turn_t = randf_range(9, 20); if d < 10.0: _natter()
	if lead.vis_speed < .1 and lead.st > .2:
		vis_speed = 0.0; h.play("idle"); face(lead.global_position - global_position, 4, dt); if lead.bump_t > .3 and said <= 0.0: bark(["You alright?", "What was that about?", "Some people.", "Leave it. Not worth it."], 2.0)
		return true
	return false
func _natter() -> void:
	var n: Array = Life.NATTER.pick_random(); lead.said = 0.0; lead.bark([n[0]], 2.6); if lead.h.flex: lead.h.flex.aim = self
	await get_tree().create_timer(2.9).timeout
	if is_instance_valid(self) and together and state == "walk": said = 0.0; bark([n[1]], 2.6); if h.flex and h.flex.active: h.flex.act(["nod", "shrug", "shake"].pick_random())
## Getting on with it, with a glance at anyone who comes near and a chat with whoever they are with.
func _busy(dt: float, pl: Player, to: Vector3, d: float) -> void:
	var gap := at - global_position; gap.y = 0
	if stun > 0.0: global_position += h.flex.carry(dt) if h.flex else Vector3.ZERO; h.play("idle"); if turn_to and is_instance_valid(turn_to) and bump_t < .7: face(turn_to.global_position - global_position, 5, dt)
	if stun > 0.0: return
	turn_to = null
	if doing in ["walk_carry", "detect"]: # there and back, all day
		var len_ := 7.0 if doing == "walk_carry" else 12.0; var side_ := facing.cross(Vector3.UP) * (.0 if doing == "walk_carry" else sin(along * .7) * 1.4); along += sgn * dt * (1.15 if doing == "walk_carry" else .42)
		if along > len_: sgn = -1.0
		elif along < 0.0: sgn = 1.0
		var np := at + facing * along + side_; np.y = Town.height(np.x, np.z); var mv := np - global_position; mv.y = 0
		if d < 1.0 and mv.dot(to) > 0: h.play("idle"); along -= sgn * dt * .8; return
		if not h.held: h.hold(DOING[doing][1])
		if mv.length() > .6: step(mv, 1.4, dt); h.go(1.4)
		else: global_position = np; face(mv, 5, dt); h.play(DOING[doing][0], 1.0 if doing == "walk_carry" else .55)
		return
	if gap.length() > .35 and not doing in ["sit", "swing", "lounge"]: h.position = Vector3.ZERO; step(gap, 1.35, dt); h.go(1.35); return
	if gap.length() > .02: global_position = global_position.move_toward(at, dt * .8)
	if doing in ["sit", "swing"]: h.position.y = .0; h.position.z = 0.0
	face(facing, 5, dt)
	if doing in ["talk", "listen"]:
		turn_t -= dt; var mine := (doing == "talk") == (fmod(st, 9.0) < 4.5); h.play("talk" if mine else ("foldarms" if voice_ % 2 == 0 else "idle2")); if h.flex and h.flex.active and mate and is_instance_valid(mate): h.flex.aim = mate if d > 2.2 else pl
		if turn_t < 0.0 and doing == "talk" and d < 9.0 and mate and is_instance_valid(mate) and mate.state == "spot":
			turn_t = randf_range(9, 16); st = 0.0; mate.st = 0.0; var n: Array = Life.NATTER.pick_random(); said = 0.0; bark([n[0]], 2.6); await get_tree().create_timer(2.9).timeout
			if is_instance_valid(mate) and mate and mate.state == "spot": mate.st = 5.0; st = 5.0; mate.said = 0.0; mate.bark([n[1]], 2.6)
		elif randf() < dt * .18 and h.flex and h.flex.active: h.flex.act(["nod", "shake", "shrug", "nod"].pick_random())
		return
	var a: String = DOING.get(doing, ["idle", ""])[0]
	if doing in ["yoga", "tea"]: # everybody in time with everybody else
		if h.cur != doing: h.play(doing)
		var L := h.ap.current_animation_length; var want_ := fposmod(w.t, L); var df := wrapf(want_ - h.ap.current_animation_position, -L * .5, L * .5); h.ap.speed_scale = clampf(1.0 + df * .5, .6, 1.5)
		if d < 2.4 and said <= 0.0 and turn_t < 0.0: turn_t = 40.0; bark(REMARK[doing], 2.2)
		turn_t -= dt; return
	if doing in ["preach", "guitar"] and turn_t < 0.0 and said <= 0.0 and d < 11.0: turn_t = randf_range(7, 13); bark(REMARK[doing], 2.6)
	h.play(a); if doing in ["idle", "serve"]: _fidget(dt)
	if d < 2.6 and d > .1 and chatted == false and h.flex: h.flex.aim = pl
	if d < 2.2 and said <= 0.0 and turn_t < 0.0: turn_t = 40.0; bark(REMARK.get(doing, ["Afternoon.", "Alright?", "You lost?"]), 2.2)
	turn_t -= dt
var voice_ := randi()
const REMARK := {preach = ["It's been underneath us the whole time!", "They built it so you'd stop looking up!", "Ask Southampton what the bottom plate smells like!", "The end is nigh! Or Tuesday!"], guitar = ["Cheers. Any requests? Not that one.", "This next one's about a seagull."], listen = ["He's here every week.", "I only came out for milk."], tea = ["Do you know the foxtrot, dear?", "Two, three, and turn."], dig = ["Mind the bulbs.", "Good for the back, this.", "Clay. All of it. Clay.", "You wouldn't believe what I've dug up."], water = ["Hosepipe ban next, you watch.", "They only droop to spite me.", "Tomatoes. Hopefully."], harvest = ["First ones of the year.", "Slugs have had the rest.", "Take a carrot. Go on."], use = ["Nearly got it.", "Righty tighty. Bastard thing.", "Pass us that spanner."], smoke = ["Don't tell her indoors.", "Got a light? Joke. Got one.", "Quitting tomorrow."], phone = ["Yeah, no. Yeah. No.", "Hold on, someone's here."], sit = ["Lovely out.", "Seat's taken. Joke. Sit."], swing = ["What? Swings are for everyone.", "Go on, push us."], detect = ["Ring pull. Another ring pull.", "Found a Roman one last year. Ish.", "Shh. She's singing."], serve = ["What can I get you, my love?", "Pound a bowl!", "Fresh this morning, all of it."], yoga = ["Breathe in, Maureen.", "You're welcome to join, dear.", "And hold."], fish = ["Two hours. One crab.", "They're laughing at me down there."], paint = ["Does that look like a boat to you?", "It's the light. The light's all wrong."], read = ["Don't tell me how it ends."]}

static func make(ww: World, l: Dictionary, is_cop := false) -> Ped:
	var p := Ped.new(); p.w = ww; p.look = l; p.cop = is_cop; p.h = Human.make(l, 1); p.add_child(p.h); return p

func reset() -> void:
	together = false; hp = 60.0 if not cop else 95.0; state = "walk"; robbed = false; chatted = false; stun = 0.0; vel = Vector3.ZERO; nerve = randf(); wealth = randf(); power = randf_range(4, 8) + (4.0 if cop else 0.0); pace = randf_range(1.15, 1.7)
	h.rotation = Vector3.ZERO; h.position = Vector3.ZERO; h.hold(""); wait = 0.0; minding = null; if dog and dog.own == self: dog.own = null; dog.st = "off"
	dog = null; off = Vector3.ZERO; dodge = 0.0; dodge_to = 0.0; stare = randf(); _pick_gait(); buyer = not cop and randf() < (.34 if G.is_night() else .14); under = buyer and randf() < .08

func _pick_gait() -> void: # how this person carries themselves
	var c: Array = ["walk", "walk", "walk_cold", "walk_phone", "walk_bag"] if look.get("sex", 0) == 0 else ["walk_f", "walk_f", "walk_f", "walk_cold", "walk_phone", "walk_bag"]
	if look.get("old", false): c = ["walk_old"]; pace = minf(pace, 1.05)
	gait = "walk" if cop else c.pick_random()
func bark(l: Array, t := 1.9) -> void:
	if said > 0.0: return
	said = 3.0; w.bark(self, l.pick_random(), t)
func nudge(m: Vector3) -> void: off += m
## Somebody walked into us. dir points away from them, k is how fast. What happens depends on which side it came from.
func bumped(dir: Vector3, k: float, by: Player) -> void:
	bump_t = 1.2; var f := h.loosen(); f.active = true; stare = 1.0; look_t = 0.0; var ahead := (-global_basis.z).dot(-dir); var right := global_basis.x.dot(-dir) > 0.0
	if k > 4.4 and state in ["walk", "chat", "static", "spot"]: # off their feet
		state = "tumble"; st = 0.0; fall_f = ahead < -.45; f.stop(); f.st = {}; vel = dir * 1.6; Au.play("fall", 1.1); bark(FELL, 2.4)
		if fall_f: h.play("trip", 1.15, true)
		else: rotation.y = atan2(dir.x, dir.z); h.play("down", 1.5, true); h.ap.seek(.52, true)
		return
	f.shove(dir, clampf(k * .42, .5, 1.7))
	if k > 1.1: f.stagger(dir, remap(clampf(k, 1.1, 4.4), 1.1, 4.4, .16, .78), .34 + k * .055); stun = maxf(stun, .45 + k * .10)
	if ahead > .55: f.act("clutch", .9 if k > 2.2 else .5) # square in the chest
	elif ahead < -.55: f.act("stumble", clampf(k / 3.0, .4, 1.0)); f.act("back_look")
	else: f.act("barge_r" if right else "barge_l", clampf(k / 2.2, .6, 1.0))
	if k > 1.1: h.play("idle")
	bark(SHY if nerve < .35 else BUMP); await get_tree().create_timer(.60 + k * .06).timeout
	if not state in ["walk", "chat", "static", "spot"]: return
	if k > 1.8: stun = maxf(stun, 1.5); turn_to = by # stop and have it out
	f.act("sorry" if nerve < .35 else (["shrug", "shake", "dust"].pick_random() if nerve < .75 else "rant"))
	if nerve > .93 and k > 3.0 and not cop and fid == "" and state == "walk": state = "fight"; bark(["Right. Come on then."])

## Hit by a car: thrown the way it was going.
func tossed(dir: Vector3, v: float) -> void:
	dir.y = 0; dir = dir.normalized(); rotation.y = atan2(dir.x, dir.z); vel = dir * clampf(v * .55, 1.5, 8.0); h.loosen().stop(); h.play("knock_b", 1.15, true); st = 0.0; fall_f = false
	if state in ["fight", "flee", "walk", "chat", "static", "spot"]: state = "tumble"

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
	if state in ["walk", "chat", "static", "hands", "spot"]: _flex(dt, d)
	match state:
		"off": return
		"down", "dead":
			if vel != Vector3.ZERO: global_position += vel * dt; vel = vel.move_toward(Vector3.ZERO, dt * 7.0); global_position.y = Town.height(global_position.x, global_position.z)
			if st > 2.7 and h.cur == "down": h.play("dead")
		"tumble": # off their feet, then up again and dusting off
			global_position += vel * dt; vel = vel.move_toward(Vector3.ZERO, dt * 5.0); global_position.y = Town.height(global_position.x, global_position.z)
			if h.cur == "trip" and st > 1.25: h.play("trip_up", 1.0, true)
			elif h.cur in ["down", "knock_b"] and st > (1.7 if h.cur == "down" else 2.3): h.play("getup", 1.1, true); st = 1.7
			elif (h.cur == "trip_up" and st > 2.35) or (h.cur == "getup" and st > 3.1):
				state = "walk"; h.play("idle"); h.loosen().act("dust"); stun = 1.9; turn_to = pl
				if nerve > .72 and not cop and fid == "" and d < 8: state = "fight"; bark(["Right. You're having it.", "Come here, you little shit."])
			_flex(dt, d); return
		"spot": _busy(dt, pl, to, d)
		"static":
			if d < 4.0: face(to, 4, dt)
			_fidget(dt)
		"walk":
			if spot >= 0: state = "spot"; h.hold(DOING.get(doing, ["", ""])[1]); return
			if resident: state = "off"; visible = false; global_position = Vector3(0, -500, 0); return
			if together and stun <= 0.0 and wait <= 0.0 and _paired(dt, d): return
			vis_speed = 0.0
			if wait > 0.0 and stun <= 0.0: # the dog has stopped
				wait -= dt; h.play("idle"); if minding and is_instance_valid(minding) and d > 2.4: face(minding.global_position - global_position, 3, dt)
				if h.flex: h.flex.aim = minding if d > 2.4 else pl
				return
			var n := lp(along + sgn * pace * dt); var ahead := lp(along + sgn * 1.2)
			if stun > 0.0: # still brushing themselves down, or facing up to whoever did it
				global_position += h.flex.carry(dt) if h.flex else Vector3.ZERO; h.play("idle"); off = global_position - lp(along); off.y = 0
				if turn_to and is_instance_valid(turn_to) and bump_t < .7: face(turn_to.global_position - global_position, 5, dt)
				return
			turn_to = null
			if _notice(dt, pl, to, d): return
			var hd := (ahead - global_position); hd.y = 0; hd = hd.normalized(); var rt := hd.cross(Vector3.UP); var on := pl.car == null and d < 3.4 and hd.dot(to) > 0.0; var lat := rt.dot(to)
			dodge_to = (-signf(lat) if absf(lat) > .02 else 1.0) * (1.0 - smoothstep(.55, 1.1, absf(lat))) * .75 if on else 0.0 # give way, British style
			if on and d < 2.4 and pl.velocity.length() > 4.8 and pl.velocity.dot(-to) > 0 and bump_t <= 0.0 and randf() < dt * 6.0: h.loosen().act("flinch")
			if on and d < .95 and absf(lat) < .30: h.play("idle"); face(to, 3, dt); return
			vis_speed = pace; dodge = lerpf(dodge, dodge_to, 1.0 - exp(-dt * 3.2)); off = off.lerp(Vector3.ZERO, 1.0 - exp(-dt * 1.1)); along += sgn * pace * dt; var np := n + rt * dodge + off; np.y = Town.height(np.x, np.z); global_position = np; face(lp(along + sgn * .4) - n + rt * (dodge_to - dodge) * .5, 6, dt); h.go(pace, gait) if Anims.GAITS.has(gait) else h.play(gait, pace / 1.5)
		"chat":
			h.play("talk"); face(to, 6, dt)
			if d > 3.5: state = "walk"
		"hands":
			h.play("handsup"); face(to, 6, dt)
			if st > 9.0: state = "flee"
		"flee":
			if st > .2: st = 0; fdir = (-to.normalized()).rotated(Vector3.UP, randf_range(-.5, .5))
			h.go(5.0); step(fdir, 5.0, dt)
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
			if d > 1.55: h.go((5.7 if cop else 4.6) * (.9 if d < 4 else 1.0)); step(to, (5.7 if cop else 4.6) * (.9 if d < 4 else 1.0) * (.93 if G.lvl("fitness") >= 40 else 1.0), dt)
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
## People take in what the player is up to. Returns true while it has stopped them in their tracks.
func _notice(dt: float, pl: Player, to: Vector3, d: float) -> bool:
	seen_t -= dt; wary = maxf(0.0, wary - dt)
	if pl.car or d > 9.0 or cop: return false
	var f := h.loosen(); var facing := (-global_basis.z).dot(to / maxf(d, .01)); var v := pl.velocity; var closing := -v.dot(to / maxf(d, .01))
	if wary > 0.0: h.play("idle"); face(to, 5, dt); return true
	if seen_t > 0.0: return false
	if G.s.weapon != "" and d < 6.5 and facing > -.2: # a weapon in plain sight
		seen_t = 14.0; f.aim = pl; bark(WEAPON, 2.2)
		if G.s.weapon == "pistol" or nerve < .55: state = "flee"; st = 1.0
		else: wary = 1.6; f.act("flinch")
		return true
	if closing > 4.4 and d < 3.0 and facing > -.1: seen_t = 5.0; f.act("flinch", .9); f.shove(to.normalized() * -1.0, .7); bark(["Whoa, whoa!", "Steady on!", "Slow down!", "Jesus!"]); return false
	if G.s.hp < 35 and d < 4.5 and facing > .2: seen_t = 40.0; wary = 1.8; f.aim = pl; bark(["Mate, you're bleeding.", "You alright? You look awful.", "Want me to ring someone?"], 2.4); return true
	if pl.sneaking and d < 5.0 and facing > .1: seen_t = 22.0; wary = 1.5; f.aim = pl; bark(["What are you creeping about for?", "I can see you, you know.", "Lost something?"], 2.2); f.act("shake"); return true
	if d < 1.6 and facing < -.5 and v.length() > .8: # right behind them
		wary = 0.0; seen_t = 3.0; stare += .35
		if stare > 1.6: stare = 0.0; seen_t = 25.0; wary = 1.9; f.act("back_look"); bark(["Are you following me?", "Can I help you?", "Give us some room, mate."], 2.2); return true
	return false
const WEAPON := ["He's got a weapon!", "Put that away, mate.", "Oh my God.", "I don't want any trouble.", "Whatever you want, just take it."]

func _fidget(dt: float) -> void:
	fid_t -= dt
	if fid_t < 0.0 and h.flex and h.flex.active: fid_t = randf_range(4.0, 10.0); h.flex.act(["watch", "scratch", "around", "peek", "tap", "roll", "yawn", "stretch"].pick_random())
func _rejoin() -> void: # back onto the nearest pavement loop
	var b: Town.Walk = w.town.blocks[0]; var bd := 1e9; var g := Vector2(global_position.x, global_position.z)
	for r: Town.Walk in w.town.blocks: var q := g.distance_to(g.clamp(r.rect.position, r.rect.end)); if q < bd: bd = q; b = r
	loop = b; var best := 0.0; bd = 1e9
	for i in 60: var a := b.total * i / 60.0; var q := lp(a).distance_to(global_position); if q < bd: bd = q; best = a
	along = best; h.hold("")
