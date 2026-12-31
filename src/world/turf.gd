class_name Turf
extends RefCounted
## Somebody's back garden is somebody's. Whoever is out in it, or stood at the kitchen window, has something to say about a stranger on the lawn.
## First a question, then a warning on foot, then the phone or a fist, depending on who they are and how well they know him.
var w: World; var b := {}; var sus := 0.0; var step := 0; var by: Ped = null; var pal := false; var calm := 0.0; var t := 0.0; var saw := false; var moan := 0.0; var quiet := false
func _init(ww: World) -> void: w = ww

const ASK := ["Can I help you?", "Hello? Who are you?", "Er. That's my lawn you're on.", "You lost, love?", "You from the water board?", "Did you just climb my fence?"]
const PAL := ["Oh, it's you. Front door not working?", "You could have knocked, you daft sod.", "Mind the beans. You alright?", "Kettle's on in a bit, if you're stopping."]
const WARN := ["Right. Out. The gate's there.", "I'm not asking again. Off my property.", "This isn't a shortcut. Go on, hop it.", "I've got your face, you know. Out."]
const LAST := {fist = ["You were told.", "Right, that's it.", "Come here, you little sod."], ring = ["I'm ringing them. I am. Look, I'm ringing them.", "Police it is, then.", "Fine. Explain it to them."]}
const PANE := ["OI! I can see you!", "What are you doing out there?", "I'm calling the police!"]
const BYE := ["And stay out.", "Yeah, keep walking.", "Honestly. The cheek of it.", "Next time use the bloody road."]
const SORRY := [["\"Wrong garden. Sorry. They all look the same from the back.\"", "Do they? Mine's got a pond. Go on, off you pop."], ["\"Sorry. I'm so sorry. I'm going.\"", "Well. Alright. Mind the step."], ["\"I was after a cat.\"", "Ginger? He's a menace. Gate's on the left."]]

func garden(p: Vector3) -> Dictionary:
	for q in w.town.buildings: if q.has("yard") and absf(q.pos.x - p.x) < 40.0 and absf(q.pos.z - p.z) < 40.0 and (q.yard as Rect2).has_point(Bend.back(p.x, p.z)): return q
	return {}
func mine(q: Dictionary) -> bool: return G.s.props.has(q.id) or int(G.s.home) == int(q.id)
## Whoever of that house is out the back just now
func out(q: Dictionary) -> Ped:
	if q.has("yard"): for p: Ped in w.life.folk: if p.spot >= 0 and p.visible and p.state == "spot" and (q.yard as Rect2).has_point(Bend.back(p.at.x, p.at.z)): return p
	return null
static func two(q: Dictionary) -> bool: var r := RandomNumberGenerator.new(); r.seed = hash([int(q.id), 5]); return int(q.tier) >= 1 and r.randf() < .36 ## does anybody else live there

func tick(dt: float) -> void:
	t -= dt; calm -= dt; moan -= dt
	if t <= 0.0: t = .2; _look()
	if b.is_empty() or step == 0 or by == null: return
	if not is_instance_valid(by) or by.state != "spot": by = null; return
	by.guard = step
	if step == 2 and by.global_position.distance_to(w.player.global_position) < 2.0: sus += dt * .25 # stood nose to nose with them
func _look() -> void:
	var p := w.player; var here := garden(p.global_position) if w.inside == null and p.car == null and not p.dead and not quiet else {}
	if not here.is_empty() and mine(here): here = {}
	if here.is_empty() or (not b.is_empty() and here.id != b.id): _left()
	if here.is_empty(): return
	if b.is_empty(): b = here; sus = 0.0; step = 0; calm = 0.0; saw = false; by = out(b); pal = w.acts.doors.like(b) >= 1.5; moan = randf_range(3.0, 6.0)
	if by == null: by = out(b)
	if G.stars() > 0 or calm > 0.0: return
	var pp := p.global_position; var low := p.sneaking; var v := Vector2(p.velocity.x, p.velocity.z).length()
	if by and is_instance_valid(by) and by.state == "spot":
		var d := by.global_position.distance_to(pp); var see: bool = w.eyes(by, pp, 16.0 if not low else 9.0) or d < 1.5 or step > 0 and d < 14.0
		if see: sus += .2 * (.55 if not low else .30) * (1.5 if d < 4.0 else 1.0); saw = true
		elif v > 3.4 and d < 9.0: sus += .2 * .28; by.wait = maxf(by.wait, .4) # somebody running about behind them
		else: sus = maxf(0.0 if step == 0 else sus, sus - .2 * .05)
	else: # nobody out here. There may be somebody at the window
		var s: Dictionary = w.acts.doors.state(b); if not s.home or s.asleep: return
		sus += .2 * ((.10 if not low else .025) * (.45 if s.night else 1.0) + (.08 if v > 3.4 else 0.0))
	if step == 0 and sus > .45:
		step = 1; if by: _say(PAL if pal else ASK); by.h.flex.act("wave" if pal else "around")
		else: Au.play("tick", .7, -8); UI.pad.tip("A curtain moves. Somebody's in.", 4.0)
		if pal: step = 0; calm = 60.0
	elif step == 1 and sus > (1.75 if by else 1.1):
		step = 2; w.acts.doors.warm(b, -.5)
		if by: _say(WARN); by.h.flex.act("point")
		else: Au.play("knock", 1.5, -4); UI.toast("\"%s\" It came through the glass." % PANE.pick_random(), UI.CORAL)
	elif step == 2 and sus > (3.4 if by else 2.0):
		step = 3; w.acts.doors.warm(b, -1.5)
		if by == null: w.report("Trespass", .9, randf_range(9.0, 16.0)); UI.toast("They're on the phone, and they're looking right at you.", UI.CORAL)
		elif by.nerve > .55 and not by.look.get("old", false): _say(LAST.fist); by.guard = 0; by.state = "fight"; by.st = 0.0; by.h.hold("")
		else: _say(LAST.ring); by.guard = 0; w.report("Trespass", .9, 8.0); w.reports[-1].by = by; by.tell()
func _say(l: Array) -> void: by.said = 0.0; by.bark(l, 2.6)
func _left() -> void:
	if not b.is_empty() and by and is_instance_valid(by):
		by.guard = 0
		if by.state == "spot":
			if step >= 2: _say(BYE)
			by.h.hold(Ped.DOING.get(by.doing, ["", ""])[1])
	b = {}; step = 0; sus = 0.0; by = null
func hot() -> bool: return not b.is_empty() and step in [1, 2] and by != null
func ctx() -> Array: return [["SAY SORRY AND GO", "turf:sorry", null, UI.ACID, "Buys you a moment to leave"], ["TALK YOUR WAY OUT OF IT", "turf:lie", null, UI.PAPER, "Charisma"]]
func run(k: String) -> void:
	if not hot(): return
	var q := by
	if k == "sorry": var s: Array = SORRY.pick_random(); UI.toast(s[0], UI.PAPER); w.player.h.flex.act("sorry"); await w.get_tree().create_timer(1.1).timeout; if is_instance_valid(q): q.said = 0.0; q.bark([s[1]], 2.8); q.h.flex.act("nod"); step = 1; sus = .5; calm = 12.0; return
	var good := randf() < .32 + G.lvl("charisma") * .011 + (.2 if q.look.get("old", false) else 0.0); w.player.h.flex.act("shrug"); UI.toast(["\"I'm reading the meters. All of them.\"", "\"Council. We're counting hedgehogs.\"", "\"My drone's in your apple tree.\"", "\"I'm from next door. The other next door.\""].pick_random(), UI.PAPER)
	await w.get_tree().create_timer(1.2).timeout; if not is_instance_valid(q): return
	q.said = 0.0; G.add_xp("charisma", 24 if good else 8)
	if good: q.bark(["Oh. Right. Well, carry on, I suppose.", "Nobody told me. Nobody ever tells me.", "Is that so? Do you want a squash?"], 2.8); q.h.flex.act("nod"); step = 0; sus = 0.0; calm = 90.0; q.guard = 0
	else: q.bark(["Do I look like I was born yesterday?", "Pull the other one.", "No you're bloody not."], 2.6); q.h.flex.act("shake"); step = 2; sus = maxf(sus, 2.4)
