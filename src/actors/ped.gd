class_name Ped
extends Node3D
## Townsperson or officer. Pooled and recycled around the player.

var took := "hit" # which way the next blow folds them
var h: Human; var look := {}; var w: World; var cast := "" # who from the town this is, if anybody we have written
var cop := false; var armed := false; var state := "walk"; var hp := 60.0; var nerve := .5; var wealth := .4; var power := 5.0
var loop: Town.Walk; var side := 0.0; var along := 0.0; var sgn := 1.0; var pace := 1.4; var cd := 0.0; var st := 0.0; var robbed := false; var buyer := false; var under := false; var chatted := false; var fdir := Vector3.FORWARD; var home_anim := ""; var fid := ""; var stun := 0.0; var vel := Vector3.ZERO; var bump_t := 0.0; var gv := Vector3.ZERO; var press := 0.0; var held_up := 0.0; var go_round := 0.0; var weave := 0.0; var weave_t := 0.0; var moving := false; var closing_in := false; var gait := "walk"; var look_t := 0.0; var stare := 0.0; var fid_t := 4.0; var said := 0.0; var fall_f := false; var turn_to: Node3D; var wary := 0.0; var seen_t := 0.0; var dodge := 0.0; var dodge_to := 0.0
const BUMP := ["Oi, watch it.", "Eyes front, mate.", "Excuse you.", "You blind or what?", "Mind out.", "Do you mind?", "Careful!", "Bloody hell.", "Knobhead.", "Sorry. Wait, no, that was you.", "I'm walking here. Allegedly.", "Manners cost nothing.", "Tourists. Honestly.", "Watch the coat!"]
const FELL := ["What the fuck!", "You absolute prick!", "My bloody hip!", "Are you mental?", "I just had this cleaned!", "Ow. Ow. Ow.", "Somebody saw that, right?"]
const SHY := ["Oh! Sorry, love.", "Whoops, my fault.", "Sorry, miles away.", "Pardon me."]

# people with something to do: which spot, where exactly, what they are doing, who they are with
var away := Vector3.ZERO; var turn := Vector3.FORWARD; var resident := false; var spot := -1; var at := Vector3.ZERO; var facing := Vector3.FORWARD; var doing := ""; var mate: Ped; var turn_t := 0.0; var dog = null; var wait := 0.0; var minding: Node3D; var vis_speed := 0.0
const DOING := {phone = ["phone", "phone"], call = ["call", "handset"], smoke = ["smoke", "cig"], dig = ["dig", "spade"], water = ["water", "can"], harvest = ["harvest", ""], chop = ["chop", "axe"], use = ["kneel", ""], idle = ["foldarms", ""], sit = ["sit", ""], lounge = ["lounge", ""], swing = ["sit", ""], walk_carry = ["walk_carry", "crate"], yoga = ["yoga", ""], detect = ["walk_detect", "detector"], serve = ["foldarms", ""], read = ["read", "book"], sing = ["talk", ""], paint = ["paint", "brush"], fish = ["fish", "rod"], push = ["walk_push", ""], listen = ["listen", ""], guitar = ["guitar", ""], preach = ["preach", ""], waltz = ["waltz", ""]}
func take_spot(i: int, p: Vector3, f: Vector3, act: String) -> void:
	guard = 0; rest_t = 0.0; _home = 0.0; break_t = randf_range(3.0, 16.0); tempo = randf_range(.84, 1.14); reset(); act = "call" if act == "phone" and i % 3 == 0 else act; spot = i; at = Vector3(p.x, maxf(p.y, Town.height(p.x, p.z)), p.z); facing = f; doing = act; mate = null; state = "spot"; visible = true; st = randf() * 4.0; turn_t = randf_range(1, 5); global_position = at; rotation.y = atan2(-f.x, -f.z); h.position = Vector3.ZERO; along = 0.0; sgn = 1.0; var d: Array = DOING.get(act, ["idle", ""]); h.hold(d[1]); h.wear("guitar" if act == "guitar" else "")
	Seat.off(h); if act == "sit" and w and w.town and w.town.backs: _bench(i)
	if act in ["dig", "water", "harvest", "yoga"]: nerve = minf(nerve, .7)
# out with somebody: the second of the pair keeps step with the first
var lead: Ped; var together := false; var slow := false; var owed := 0.0; var late := 0.0
func join() -> void:
	loop = lead.loop; sgn = lead.sgn; along = lead.along - sgn * .15; lead.side = -.37; side = .37; pace = lead.pace; if look.get("old", false) or lead.look.get("old", false): pace = minf(pace, 1.05); lead.pace = pace
	if lead.gait == "walk_phone": lead.gait = "walk"
	lane = side; lane_t = 0.0; global_position = lp(along); state = "walk"; together = true; turn_t = randf_range(3, 14); if gait == "walk_phone": gait = "walk"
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
static var _seats := {} # what each seat in town is like, looked at once
static var _fits := {} # being worked out on another thread
static func benches_done() -> void: # the town is going away: let them finish first
	for i in _fits: WorkerThreadPool.wait_for_task_completion(_fits[i][0]); _seats[i] = _fits[i][1][0]
	_fits = {}
## Is it known yet how to sit there? Working it out takes a tenth of a second, so it is done out of the way and nobody goes till it is ready.
func bench_known(i: int, p: Vector3, f: Vector3) -> bool:
	if _seats.has(i): return true
	if not _fits.has(i):
		var q := Vector3(p.x, Town.height(p.x, p.z), p.z); var t := Seat.street(w.town.backs, Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.z)), q)); var hz := Seat.joint(h, "sit").z; var o := [{}]
		_fits[i] = [WorkerThreadPool.add_task(func(): o[0] = Seat.find(t, hz)), o]; return false
	if not WorkerThreadPool.is_task_completed(_fits[i][0]): return false
	WorkerThreadPool.wait_for_task_completion(_fits[i][0]); _seats[i] = _fits[i][1][0]; _fits.erase(i); return true
func _bench(i: int) -> void:
	at.y = Town.height(at.x, at.z); var x := Transform3D(Basis(Vector3.UP, atan2(-facing.x, -facing.z)), at)
	if not _seats.has(i): _seats[i] = Seat.find(Seat.street(w.town.backs, x), Seat.joint(h, "sit").z)
	if (_seats[i] as Dictionary).is_empty(): return
	at += x.basis * (Seat.solve(h, "sit", _seats[i]).by as Vector3); global_position = at; Seat.perch(h, _seats[i], 1.0)
func _busy(dt: float, pl: Player, to: Vector3, d: float) -> void:
	var gap := at - global_position; gap.y = 0
	if stun > 0.0:
		if not doing in ["sit", "swing", "lounge"]: h.play("idle"); if turn_to and is_instance_valid(turn_to) and bump_t < .7: face(turn_to.global_position - global_position, 5, dt)
		return
	turn_to = null
	if guard > 0: # somebody is on the lawn
		h.position = Vector3.ZERO; if h.held and doing in ["phone", "call", "tea", "smoke"]: h.hold("")
		if h.flex and h.flex.active: h.flex.aim = pl
		if guard >= 2 and d > 1.7: step(to, 1.7, dt); h.go(1.7)
		else: face(to, 6, dt); h.play("talk" if said > 0.0 else ("foldarms" if guard >= 2 else "idle"))
		return
	if spice(dt, d): return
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
	if gap.length() > .35 and not doing in ["sit", "swing", "lounge"]:
		if (pl.global_position - at).length() < 1.1 and d < 1.8: h.play("idle"); face(to, 4, dt); return # somebody is standing in our place
		h.position = Vector3.ZERO; step(gap, 1.35, dt); h.go(1.35); return
	if gap.length() > .02 and d > .75: global_position = global_position.move_toward(at, dt * .8)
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
	if doing in ["yoga", "waltz"]: # everybody in time with everybody else
		if h.cur != doing: h.play(doing)
		var L := h.ap.current_animation_length; var want_ := fposmod(w.t, L); var df := wrapf(want_ - h.ap.current_animation_position, -L * .5, L * .5); h.ap.speed_scale = clampf(1.0 + df * .5, .6, 1.5)
		if d < 2.4 and said <= 0.0 and turn_t < 0.0: turn_t = 40.0; bark(REMARK[doing], 2.2)
		turn_t -= dt; return
	if doing in ["preach", "guitar"] and turn_t < 0.0 and said <= 0.0 and d < 11.0: turn_t = randf_range(7, 13); bark(REMARK[doing], 2.6)
	h.play(a, tempo); if doing in ["idle", "serve"]: _fidget(dt)
	if d < 2.6 and d > .1 and chatted == false and h.flex: h.flex.aim = pl
	if d < 2.2 and said <= 0.0 and turn_t < 0.0: turn_t = 40.0; bark(REMARK.get(doing, ["Afternoon.", "Alright?", "You lost?"]), 2.2)
	turn_t -= dt
var voice_ := randi(); var guard := 0; var tempo := randf_range(.84, 1.14); var break_t := randf_range(4.0, 15.0); var rest_t := 0.0; var bed_ := 0
## No two gardeners alike: each at their own speed, and every so often they stop, straighten up, wipe their hands, look at it, and start on the next bit.
func spice(dt: float, d: float) -> bool:
	if not doing in ["dig", "water", "harvest", "chop", "use", "phone", "smoke", "idle", "tea"]: return false
	break_t -= dt
	if rest_t > 0.0:
		rest_t -= dt; h.play("idle2" if voice_ % 3 == 0 else "idle"); face(facing.rotated(Vector3.UP, sin(float(voice_ % 7)) * .9), 3, dt)
		if rest_t <= 0.0 and bed_ != 0 and doing in ["dig", "water", "harvest"]: at += facing.cross(Vector3.UP) * .55 * bed_; at.y = Town.height(at.x, at.z)
		return true
	if break_t <= 0.0:
		break_t = randf_range(9.0, 24.0); rest_t = randf_range(2.2, 4.6); bed_ = [1, 0, -1, 0][(voice_ + int(st)) % 4]; if at.distance_to(global_position) > .6: bed_ = 0
		if absf(_home) > 1.0 and signf(_home) == bed_: bed_ = -bed_
		_home += .55 * bed_; if w.wall_between(at + Vector3(0, .5, 0), at + Vector3(0, .5, 0) + facing.cross(Vector3.UP) * .95 * bed_) and bed_ != 0: _home -= .55 * bed_; bed_ = 0
		if d < 26.0 and h.flex and h.flex.active: h.flex.act(({dig = ["pant", "stretch", "dust", "back_look"], water = ["around", "scratch", "sigh"], harvest = ["dust", "stretch", "scratch", "sigh"], chop = ["pant", "roll", "stretch"], use = ["scratch", "back_look", "sigh"], idle = ["yawn", "stretch", "around", "scratch", "roll"], phone = ["sigh", "scratch", "around"], smoke = ["sigh", "roll", "around"], tea = ["sigh", "around", "roll"]}[doing] as Array).pick_random())
		return true
	return false
var _home := 0.0
const REMARK := {preach = ["It's been underneath us the whole time!", "They built it so you'd stop looking up!", "Ask Southampton what the bottom plate smells like!", "The end is nigh! Or Tuesday!"], guitar = ["Cheers. Any requests? Not that one.", "This next one's about a seagull."], listen = ["He's here every week.", "I only came out for milk."], tea = ["Do you know the foxtrot, dear?", "Two, three, and turn."], dig = ["Mind the bulbs.", "Good for the back, this.", "Clay. All of it. Clay.", "You wouldn't believe what I've dug up."], water = ["Hosepipe ban next, you watch.", "They only droop to spite me.", "Tomatoes. Hopefully."], harvest = ["First ones of the year.", "Slugs have had the rest.", "Take a carrot. Go on."], use = ["Nearly got it.", "Righty tighty. Bastard thing.", "Pass us that spanner."], smoke = ["Don't tell her indoors.", "Got a light? Joke. Got one.", "Quitting tomorrow."], phone = ["Yeah, no. Yeah. No.", "Hold on, someone's here."], sit = ["Lovely out.", "Seat's taken. Joke. Sit."], swing = ["What? Swings are for everyone.", "Go on, push us."], detect = ["Ring pull. Another ring pull.", "Found a Roman one last year. Ish.", "Shh. She's singing."], serve = ["What can I get you, my love?", "Pound a bowl!", "Fresh this morning, all of it."], yoga = ["Breathe in, Maureen.", "You're welcome to join, dear.", "And hold."], fish = ["Two hours. One crab.", "They're laughing at me down there."], paint = ["Does that look like a boat to you?", "It's the light. The light's all wrong."], read = ["Don't tell me how it ends."]}

static func make(ww: World, l: Dictionary, is_cop := false) -> Ped:
	var p := Ped.new(); p.w = ww; p.look = l; p.cop = is_cop; p.h = Human.make(l, 1); p.add_child(p.h); Human.footshade(p); return p

func tell() -> void: state = "tell"; st = 0.0; fdir = Vector3.ZERO; if h.flex: h.flex.stop()
func told() -> void: h.hold(""); state = "flee" if w.player.global_position.distance_to(global_position) < 14 else "walk"; st = 0.0; if state == "walk" and spot < 0 and not resident: _rejoin()
func reset() -> void:
	over = {}; up = 0.0; upv = 0.0; juggled = 0; slide = Vector3.ZERO; shows = 0.0; _mark(false); h.visible = true; together = false; hp = 60.0 if not cop else 95.0; state = "walk"; robbed = false; chatted = false; stun = 0.0; vel = Vector3.ZERO; nerve = randf(); wealth = randf(); power = randf_range(4, 8) + (4.0 if cop else 0.0); pace = randf_range(1.15, 1.7)
	h.rotation = Vector3.ZERO; h.position = Vector3.ZERO; h.hold(""); wait = 0.0; minding = null; if dog and dog.own == self: dog.own = null; dog.st = "off"
	dog = null; gv = Vector3.ZERO; press = 0.0; held_up = 0.0; go_round = 0.0; weave = 0.0; moving = false; bump_t = 0.0; dodge = 0.0; dodge_to = 0.0; stare = randf(); _pick_gait(); buyer = not cop and randf() < (.34 if G.is_night() else .14); under = buyer and randf() < .08

func _pick_gait() -> void: # how this person carries themselves
	var c: Array = ["walk", "walk", "walk_cold", "walk_phone", "walk_bag"] if look.get("sex", 0) == 0 else ["walk_f", "walk_f", "walk_f", "walk_cold", "walk_phone", "walk_bag"]
	if look.get("old", false): c = ["walk_old"]; pace = minf(pace, 1.05)
	gait = "walk" if cop else c.pick_random()
func bark(l: Array, t := 1.9) -> void:
	if said > 0.0: return
	said = 3.0; w.bark(self, l.pick_random(), t)
## Moves without ever passing through a wall.
func shift(m: Vector3) -> bool:
	m.y = 0.0; if m.length_squared() < .0000001: return true
	var q := global_position + Vector3(0, .8, 0)
	if m.length() > .004:
		var hit := w.ray(q, q + m + m.normalized() * .3)
		if not hit.is_empty(): # slide along it, if there is anywhere to slide to
			var n: Vector3 = hit.normal; n.y = 0.0; if n.length_squared() < .01: return false
			m = m.slide(n.normalized()); if m.length() < .001 or w.wall_between(q, q + m + m.normalized() * .3): return false
	global_position += m; global_position.y = Town.height(global_position.x, global_position.z); return true
## Somebody is leaning on us. People stand their ground for a moment, then take a proper step out of the way.
func pressed(dir: Vector3, dt: float, by: Player) -> void:
	press += dt * 2.0; if press < .5 or state not in ["walk", "chat", "static", "spot"] or doing in ["sit", "lounge", "swing"] and state == "spot": return
	var f := h.loosen(); f.active = true; if not f.st.is_empty(): return
	press = -.6; var rt := dir.cross(Vector3.UP); var mine := rt.dot(-by.global_basis.z); var sd := -signf(mine) if absf(mine) > .05 else (1.0 if voice_ % 2 == 0 else -1.0)
	f.stagger((dir * .45 + rt * sd).normalized(), .46, .52); f.shove(dir, .45); stun = maxf(stun, .55); turn_to = by; look_t = 0.0; go_round = 0.0; bark(SHY if nerve < .5 else BUMP)
## Slows to a stop where they are, and stands.
func _halt(dt: float) -> void:
	gv = gv.lerp(Vector3.ZERO, 1.0 - exp(-dt * 11.0)); if gv.length() > .05: shift(gv * dt)
	vis_speed = 0.0; moving = false; h.play("idle")
## Somebody walked into us. dir points away from them, k is how fast. What happens depends on which side it came from.
func bumped(dir: Vector3, k: float, by: Player) -> void:
	bump_t = 1.4; press = 0.0; gv = Vector3.ZERO; var f := h.loosen(); f.active = true; stare = 1.0; look_t = 0.0; var ahead := (-global_basis.z).dot(-dir); var right := global_basis.x.dot(-dir) > 0.0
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
	if nerve > .93 and k > 3.0 and not cop and fid == "" and state == "walk": state = "fight"; w.row.start(self, "them"); bark(["Right. Come on then."])

## A shoulder brushed in passing. Hardly anybody says a word.
func brushed(dir: Vector3, k: float, by: Player) -> void:
	bump_t = 1.0; press = 0.0; var f := h.loosen(); f.active = true; var right := global_basis.x.dot(-dir) > 0.0; f.act("graze_r" if right else "graze_l", clampf(k / 3.0, .5, 1.0)); f.shove(dir, .30)
	if randf() < .30: bark(["Sorry.", "Scuse me.", "Sorry, love.", "After you.", "Oops, sorry."] if nerve < .8 else ["Mind out.", "Plenty of room, mate."], 1.3)
	elif randf() < .2: turn_to = by; f.act("back_look")
## Hit by a car: thrown the way it was going.
func tossed(dir: Vector3, v: float) -> void:
	dir.y = 0; dir = dir.normalized(); rotation.y = atan2(dir.x, dir.z); vel = dir * clampf(v * .55, 1.5, 8.0); h.loosen().stop(); h.play("knock_b", 1.15, true); st = 0.0; fall_f = false
	if state in ["fight", "flee", "walk", "chat", "static", "spot"]: state = "tumble"

func on_loop(r: Town.Walk, a: float) -> void: loop = r; side = randf_range(-r.room, r.room); along = a; sgn = 1.0 if randf() < .5 else -1.0; lane = side; lane_t = 0.0; jam = 0.0; turned = 0; vis_was = 1.0; var ln := Town.Walk.pick(r.lanes(a, get_world_3d().direct_space_state), side); lane = ln if ln != INF else side; global_position = r.at(along, lane); state = "walk"
func lp(a: float) -> Vector3: return loop.at(a, side)

func face(d: Vector3, k := 10.0, dt := .016) -> void: if d.length_squared() > .0001: rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-dt * k))
func step(d: Vector3, sp: float, dt: float) -> void:
	d.y = 0
	if d.length_squared() < .001: return
	d = d.normalized()
	for a in [0.0, .8, -.8, 1.6, -1.6]:
		var dd := d.rotated(Vector3.UP, a)
		if not w.wall_between(global_position + Vector3(0, .8, 0), global_position + Vector3(0, .8, 0) + dd * .9): global_position += dd * sp * dt; face(dd, 10, dt); break
	if global_position.y < Hill.here(global_position.x, global_position.z) + 2.0 or state != "fight": global_position.y = Town.height(global_position.x, global_position.z)

var shows := 0.0; var mark: Label3D; var slide := Vector3.ZERO
func _mark(on_: bool) -> void: ## a flash over the head, just long enough to get out of the way
	if on_ and mark == null: mark = Label3D.new(); mark.text = "!"; mark.font = UI.F_TITLE; mark.font_size = 120; mark.pixel_size = .0026; mark.outline_size = 34; mark.modulate = UI.CORAL; mark.outline_modulate = UI.INK; mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; mark.no_depth_test = true; add_child(mark); mark.position = Vector3(0, 2.12, 0)
	if mark: mark.visible = on_
	if on_: Au.play("tick", 1.7, -8)
var glide := Vector3.ZERO; var at_tick := Vector3.INF; var up := 0.0; var upv := 0.0; var juggled := 0
func toss(v: float) -> void: juggled += 1; upv = maxf(v, 1.0); up = maxf(up, .05); shows = 0.0; h.play("knock_b", 1.1, true); h.ap.seek(.18, true)
func reel(from: Vector3, v: float, s: float) -> void: ## knocked back a step or two, and a moment to find his feet
	if state in ["down", "dead"]: return
	var k := global_position - from; k.y = 0.0; slide = k.normalized() * v; stun = maxf(stun, s); cd = maxf(cd, s + .35)
func hurt(dmg: float, from: Vector3, lethal := false) -> void:
	if state in ["down", "dead"]: return
	shows = 0.0; _mark(false); if has_meta("spar"): lethal = false
	hp -= dmg; stun = .35; h.play(took, 1.05, true); took = "hit"; _flash(); var k := (global_position - from); k.y = 0; global_position += k.normalized() * .22; w.blood(global_position + Vector3(0, 1.3, 0), 1.0 if lethal else .4)
	if hp <= 0: state = "dead" if lethal else "down"; st = 0; h.play("down", 1.0, true); Au.play("fall")
	elif state != "fight": state = "fight" if cop or nerve > .45 or fid != "" else "flee"
func _flash() -> void:
	h.loosen().shove(global_position - w.player.global_position, 2.6)
	var m := h.face
	if m: m.set_shader_parameter("bruise", 1.0)

func tick(dt: float) -> void:
	st += dt; cd -= dt; stun -= dt; bump_t -= dt; said -= dt; 
	if slide.length() > .1:
		if not w.wall_between(global_position + Vector3(0, .8, 0), global_position + Vector3(0, .8, 0) + slide.normalized() * .6): global_position += slide * dt
		if up <= 0.0: global_position.y = Town.height(global_position.x, global_position.z)
		slide *= exp(-dt * 7.0)
	if up > 0.0: # off the ground, and not by choice
		upv -= 11.0 * dt; up = maxf(0.0, up + upv * dt); global_position.y = Town.height(global_position.x, global_position.z) + up; stun = maxf(stun, .2); if state in ["down", "dead"]: upv = minf(upv, 0.0)
		if up <= 0.0: juggled = 0; Au.play("fall", 1.1); w.kick(.06); if not state in ["down", "dead"]: stun = 1.0; h.play("getup", 1.3, true)
		return
	if shows > 0.0 and state != "fight": shows = 0.0; _mark(false)
	var pl: Player = w.player; var pp := pl.global_position; var to := pp - global_position; to.y = 0; var d := to.length()
	press = maxf(minf(press, 0.0), press - dt) if press > 0.0 else minf(0.0, press + dt)
	if state in ["walk", "chat", "static", "hands", "spot"]:
		_flex(dt, d)
		if h.flex and not h.flex.st.is_empty(): # finding their feet again, one real step at a time
			shift(h.flex.carry(dt)); gv = Vector3.ZERO; vis_speed = 0.0; moving = false; if not (state == "spot" and doing in ["sit", "lounge", "swing"]): h.play("idle")
			if turn_to and is_instance_valid(turn_to) and bump_t < .9: face(turn_to.global_position - global_position, 4, dt)
			return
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
				if nerve > .72 and not cop and fid == "" and d < 8: state = "fight"; w.row.start(self, "them"); bark(["Right. You're having it.", "Come here, you little shit."])
			_flex(dt, d); return
		"spot": _busy(dt, pl, to, d)
		"dash": # in out of the rain
			var g := away - global_position; g.y = 0; if g.length() < .5 or st > 9.0: w.life._free(self); return
			h.go(3.6); face(g, 9, dt); step(g, 3.6, dt)
		"stroll": # over to that table there
			var g := away - global_position; g.y = 0; 
			if g.length() < .18 or st > 25.0:
				face(turn, 6, dt); h.play("idle")
				if -global_basis.z.dot(turn) > .96 or st > 27.0: state = "static"
			elif d < .7 and to.dot(g) > 0.0: h.play("idle")
			else: h.go(1.15); face(g, 6, dt); step(g, 1.15, dt)
		"static":
			if d < 4.0: face(to, 4, dt)
			_fidget(dt)
		"walk":
			if spot >= 0: state = "spot"; h.hold(DOING.get(doing, ["", ""])[1]); return
			if resident: state = "off"; visible = false; global_position = Vector3(0, -500, 0); return
			if together and stun <= 0.0 and wait <= 0.0 and _paired(dt, d): return
			vis_speed = 0.0
			if wait > 0.0 and stun <= 0.0: # the dog has stopped
				wait -= dt; _halt(dt); if minding and is_instance_valid(minding) and d > 2.4: face(minding.global_position - global_position, 3, dt)
				if h.flex: h.flex.aim = minding if d > 2.4 else pl
				return
			if stun > 0.0: # still brushing themselves down, or facing up to whoever did it
				_halt(dt); if turn_to and is_instance_valid(turn_to) and bump_t < .7: face(turn_to.global_position - global_position, 5, dt)
				return
			turn_to = null
			if _notice(dt, pl, to, d): gv = Vector3.ZERO; return
			_stroll(dt, pl, to, d)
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
		"tell": # away from him first, then the phone comes out, or an officer if there is one about
			var c: Ped = null; for q in w.cops: if q.visible and q.state == "walk" and q.global_position.distance_to(global_position) < 45: c = q
			if c:
				var cd_ := c.global_position - global_position; cd_.y = 0; if cd_.length() < 2.4: for q in w.reports: if q.by == self: q.t = 0.0
				h.go(4.8); step(cd_.normalized(), 4.8, dt)
			else:
				if fdir == Vector3.ZERO: fdir = (-to.normalized()).rotated(Vector3.UP, randf_range(-.4, .4))
				if d < 8.5 and st < 3.2: h.go(4.6); step(fdir, 4.6, dt)
				else: face(to, 5, dt); if h.cur != "call": h.hold("phone"); h.play("call"); bark(["Police, please.", "Yeah, police. Now.", "Hello? Police. It's happening right now."], 2.4)
		"fight":
			if stun > 0: return
			if pl.dead: h.play("idle"); return
			if not cop and d > 26: state = "walk"; _rejoin(); return
			if cop and G.wanted <= 0: state = "walk"; _rejoin(); return
			if cop and w.hunt.run(self, dt): return
			if cop and armed and d < 18 and d > 4.0 and not w.wall_between(global_position + Vector3(0, 1.4, 0), pp + Vector3(0, 1.3, 0)):
				h.play("aim"); face(to, 10, dt); h.hold("pistol") if h.held == null else null
				if cd <= 0:
					cd = randf_range(.9, 1.6); Au.play("shot"); w.muzzle(global_position + to.normalized() * .8 + Vector3(0, 1.45, 0))
					if randf() < (.55 if pl.car == null else .3) * clampf(1.4 - pl.velocity.length() * .12, .3, 1): pl.hurt(13, global_position)
				return
			if not cop and pl.car == null and d < 4.2 and w.front_of(self) != self: # not his go yet: round the edge, where he can be seen
				shows = 0.0; _mark(false); var cf := -w.cam.global_basis.z; cf.y = 0.0; cf = cf.normalized(); var me_ := -to / maxf(d, .01); var go_to := me_ * 2.7
				if me_.dot(cf) < .25: go_to = me_.rotated(Vector3.UP, .9 * (1.0 if me_.cross(cf).y > 0.0 else -1.0)) * 2.7
				var mv := go_to + to; if mv.length() > .45: h.go(2.2); step(mv, 2.2, dt); face(to, 14, dt)
				else:
					face(to, 12, dt); if h.cur != "guard": h.play("guard")
				return
			closing_in = d > (1.35 if closing_in else 1.95) + (.95 if pl.car else 0.0) # at the door of it, not in it
			if closing_in and shows > 0.0: shows = 0.0; _mark(false)
			if closing_in: h.go((5.7 if cop else 4.6) * (.9 if d < 4 else 1.0)); step(to, (5.7 if cop else 4.6) * (.9 if d < 4 else 1.0) * (.93 if G.lvl("fitness") >= 40 else 1.0), dt)
			else:
				face(to, 12, dt)
				if cop and (pl.car == null or not w.hunt.wheels()): w.bust += dt * (.40 if w.bust_by == null or w.bust_by == self else .10); w.bust_by = self if w.bust_by == null or w.bust_by.global_position.distance_to(pp) > d else w.bust_by; h.play("guard")
				if shows > 0.0: # he shows you it's coming, and then it comes
					shows -= dt; if h.cur != "guard": h.play("guard")
					if shows > 0.0: return
					_mark(false); h.play(["jab", "cross", "hook"].pick_random(), 1.1, true); cd = randf_range(1.0, 1.8) * (1.0 if cop else 1.25 - nerve * .4); w.turn = w.t
					await get_tree().create_timer(.16).timeout
					if is_instance_valid(self) and state == "fight" and stun <= 0 and pl.global_position.distance_to(global_position) < 1.9: pl.hurt(power, global_position)
				elif cd <= 0 and pl.car == null and absf(pp.y - global_position.y) < 1.4 and w.t - w.turn > .5 and pl.inv_t < .3: shows = .46; w.turn = w.t; _mark(true) # one at a time: the rest wait for a gap
				elif cd < .5 and h.cur != "guard": h.play("guard")
## Walking for real: they steer towards a point a little way along the pavement, so whatever knocks them off it they simply walk back on.
var lane := 0.0; var lane_t := 0.0; var lane_m := Town.Walk.ALL; var jam := 0.0; var turned := 0; var calm := 0.0; var vis_was := 0.0
func sgn_rt(rt: Vector3) -> float: # which way the pavement's own sideways runs, seen by somebody walking it
	var o := loop.flat(along, 1.0) - loop.flat(along, 0.0); return 1.0 if o.dot(rt) > 0.0 else -1.0
func lost() -> void: ## boxed in: start again somewhere clear, unseen if possible
	turned = 0; jam = 0.0
	if not w.on_screen(global_position) or global_position.distance_to(w.player.global_position) > 30.0: w._place_ped(self); return
	var sp := get_world_3d().direct_space_state
	for i in range(1, 24): for g: float in [1.0, -1.0]: if loop.ahead(along + g * i * .5, g, 6, sp) != 0: along += g * i * .5; sgn = g; return
## Over the road at a zebra: up to the kerb, a look, wait for the cars to stop, then across and on along the other side
var over := {}; var over_t := randf_range(0.0, 20.0)
func _cross(dt: float) -> void:
	var z: Array = w.town.zebras[over.i]; w.zlive[over.i] = .5; over.t += dt; var tgt: Vector3 = over.b if over.go else over.a; var g := tgt - global_position; g.y = 0.0
	if over.t > 26.0 or g.length() > 16.0: over = {}; over_t = 30.0; _rejoin(); return
	if not over.go and g.length() < .55:
		_halt(dt); face(over.b - over.a, 5, dt); over.w += dt
		if h.flex: h.flex.aim = null
		if over.w > .7 and _clear(z): over.go = true
		elif over.w > 12.0: over = {}; over_t = 30.0
		return
	if over.go and g.length() < .5: over = {}; over_t = randf_range(18.0, 50.0); sgn = 1.0 if randf() < .5 else -1.0; lane_t = 0.0; _rejoin(); return
	gv = gv.lerp(g.normalized() * maxf(pace, 1.35), 1.0 - exp(-dt * 6.0)); var p0 := global_position; shift(gv * dt); var got := p0.distance_to(global_position) / maxf(dt, .0001); vis_speed = lerpf(vis_speed, got, 1.0 - exp(-dt * 9.0))
	moving = vis_speed > .25
	if moving: face(gv, 7, dt); h.go(maxf(vis_speed, .7), gait) if Anims.GAITS.has(gait) else h.play(gait, maxf(vis_speed, .7) / 1.5)
	else: h.play("idle")
func _clear(z: Array) -> bool: # everything coming has stopped, or is far enough off
	var l: Array = w.cars.duplicate(); if w.player.car: l.append(w.player.car)
	for c: Car in l:
		if c.mode == "off" or not c.visible or absf(c.speed) < 1.0: continue
		var r: Vector3 = z[0] - c.global_position; r.y = 0.0; var f := -c.global_basis.z * signf(c.speed); var al := r.dot(f)
		if al > -3.0 and al < absf(c.speed) * 2.6 + 4.0 and absf(r.cross(f).y) < 7.0: return false
	return true
func _stroll(dt: float, pl: Player, to: Vector3, d: float) -> void:
	if not over.is_empty(): _cross(dt); return
	over_t -= dt
	if over_t <= 0.0 and d < 75.0 and lead == null and dog == null and not cop:
		over_t = .35; var zi: int = w.zebra_by(global_position, 2.6)
		if zi >= 0:
			over_t = randf_range(12.0, 30.0)
			if randf() < .45: var z: Array = w.town.zebras[zi]; var n: bool = z[1].distance_squared_to(global_position) < z[2].distance_squared_to(global_position); var sh: Vector3 = (z[1] - z[2]).normalized().cross(Vector3.UP) * randf_range(-.9, .9); over = {i = zi, a = (z[1] if n else z[2]) + sh, b = (z[2] if n else z[1]) + sh, go = false, t = 0.0, w = 0.0}; return
	var here := loop.flat(along, lane); var hd := loop.flat(along + sgn * .5, lane) - here; hd.y = 0; hd = hd.normalized(); var rel := global_position - here; rel.y = 0
	if rel.length_squared() > 9.0: _rejoin(); return
	var sp := get_world_3d().direct_space_state; lane_t -= dt
	if lane_t < 0.0: # a clear line for the next three metres, or failing that the next metre; if the pavement is blocked, turn back
		lane_t = .18; var m := loop.ahead(along, sgn, 6, sp); if m == 0: m = loop.ahead(along, sgn, 3, sp)
		if m == 0: m = loop.lanes(along + sgn * .5, sp)
		lane_m = m; var ln := Town.Walk.pick(m, side) if m != 0 else INF
		if ln == INF:
			turned += 1; calm = 0.0; sgn = -sgn; gv = Vector3.ZERO; lane_t = 1.2
			if turned > 3: lost()
		else: lane = ln
	along += sgn * clampf(rel.dot(hd) + dt * .1, 0.0, pace * dt * 3.0); var rt := hd.cross(Vector3.UP)
	# somebody in the way: give them room early, stop only if there is none, and go round if they will not move
	var on := pl.car == null and d < 3.4 and hd.dot(to) > -.1; var lat := rt.dot(to); var side_ := (-signf(lat) if absf(lat) > .04 else (1.0 if voice_ % 2 == 0 else -1.0)); go_round -= dt
	if go_round <= 0.0: dodge_to = side_ * (1.0 - smoothstep(.55, 1.15, absf(lat))) * .8 if on else 0.0 # give way, British style
	if on and d < 2.4 and pl.velocity.length() > 4.8 and pl.velocity.dot(-to) > 0 and bump_t <= 0.0 and randf() < dt * 6.0: h.loosen().act("flinch")
	if on and go_round <= 0.0 and d < (1.25 if held_up > 0.0 else .85) and absf(lat) < (.55 if held_up > 0.0 else .34) and hd.dot(to) > 0.0:
		held_up += dt; _halt(dt); face(to, 3, dt)
		if held_up > 1.1: go_round = 2.6; dodge_to = side_ * .95; held_up = 0.0; if said <= 0.0 and randf() < .5: bark(["Scuse me.", "Sorry, just...", "After you, then. No?", "Don't mind me."], 1.8)
		return
	held_up = 0.0; weave_t -= dt
	if weave_t < 0.0: # and round each other
		weave_t = .22; weave = 0.0
		if d < 34.0:
			for q: Ped in w.peds:
				if q == self or not q.visible or q == lead or q.lead == self: continue
				var g := q.global_position - global_position; if absf(g.x) > 2.3 or absf(g.z) > 2.3: continue
				var fw := hd.dot(g); var la := rt.dot(g); if fw > .1 and fw < 2.2 and absf(la) < .62: weave = (-signf(la) if absf(la) > .03 else 1.0) * (.66 - absf(la)) * 1.1; break
	dodge = lerpf(dodge, clampf(dodge_to + weave, -1.1, 1.1), 1.0 - exp(-dt * 3.0)); var want := lane + dodge * sgn_rt(rt); var ln2 := Town.Walk.pick(lane_m, want) if lane_m != 0 else want; var tgt := loop.flat(along + sgn * .95, ln2 if ln2 != INF else want) - global_position; tgt.y = 0.0
	gv = gv.lerp(tgt.normalized() * pace, 1.0 - exp(-dt * 5.5)); var p0 := global_position; shift(gv * dt); var got := Vector2(global_position.x - p0.x, global_position.z - p0.z).length() / maxf(dt, .0001); vis_speed = lerpf(vis_was, got, 1.0 - exp(-dt * 9.0)); vis_was = vis_speed # legs go at the speed the ground goes by
	if gv.length() > .5 and got < .15: jam += dt
	else:
		jam = maxf(0.0, jam - dt * 2.0); calm += dt
		if calm > 6.0: calm = 0.0; turned = 0 # a good few seconds of getting somewhere, so that one's behind them
	if jam > .7: jam = 0.0; calm = 0.0; turned += 1; sgn = -sgn; gv = Vector3.ZERO; lane_t = 0.0; if turned > 2: lost()
	moving = vis_speed > (.22 if moving else .42)
	if moving: face(gv, 6.5, dt); h.go(maxf(vis_speed, .7), gait) if Anims.GAITS.has(gait) else h.play(gait, maxf(vis_speed, .7) / 1.5)
	else: h.play("idle")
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
	var b: Town.Walk = w.town.blocks[0]; var bd := 1e9
	for r: Town.Walk in w.town.blocks: var q := r.gap(global_position); if q < bd: bd = q; b = r
	loop = b; var best := 0.0; bd = 1e9
	for i in 60: var a := b.total * i / 60.0; var q := lp(a).distance_to(global_position); if q < bd: bd = q; best = a
	along = best; gv = Vector3.ZERO; h.hold("")
