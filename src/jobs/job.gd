class_name Job
extends Booth
## Work you do with your own hands. Every job has its own bench, and its own thing to get right or wrong.
## `await Job.shift(kind, opts)` gives 0..1, the same as Mini. This is the stage, the clock, the picking up and putting down; each job is its own small class.
signal over(score: float)
const J := { # title, how it's done, how long he's got
	pads = ["On the pads", "Hit the lit pad. Swipe down when the blue stick comes round", 60], range = ["The range", "Tap a target to shoot it. Not the lady with the cake", 70],
	weeds = ["Weeding", "Press a weed and pull it up. Leave the flowers where they are", 55], mow = ["The lawn", "Drag the mower over all of it. Go round anything with a face", 64], dig = ["Out of the ground", "Rub the earth away. Go slowly once you can see something", 60], torque = ["Head bolts", "Hold to tighten the lit one. Let go in the green", 60],
	till = ["On the tills", "Drag everything over the glass and into the bags. Anything marked 18 wants ID first", 48], shelf = ["Filling up", "Find the gap each one goes in before the doors open", 42], desk = ["The paperwork", "Read the rule, read the page, stamp it", 60],
	fryer = ["Six pans at once", "Drop it in the oil, lift it out golden, put it on the right order", 62], bed = ["Beds and corridors", "Slide your thumb to steer. Don't hit anybody who isn't already in a bed", 45], triage = ["The waiting room", "Red now, amber soon, green can wait", 50],
	theatre = ["Steady hands", "Wipe it clean, lift out the splinters slowly, then close him up", 70], debug = ["Read the code", "One line in each is wrong. Tap it", 62], pipes = ["The whole system", "Turn the pieces until every machine is lit", 70], filing = ["The filing room", "Drag each one to the right drawer", 45], evidence = ["In front of the judge", "He's lying about something. Put your finger on the thing that proves it", 90],
	stack = ["Put your back into it", "Tap to let go. Keep the pile straight", 60], crane = ["Forty tonnes on a string", "Slide to move the crane, tap LOWER over the mark. It swings", 95], routes = ["Everything that floats", "Draw each one a way in. Don't let them meet", 75], scrub = ["Elbow grease", "Rub until it shines", 45], wheel = ["Wheels off, wheels on", "Circle each nut to undo it, swap the wheel, do them up again", 60],
	match_ = ["The right house", "Drag the key to the house they're describing", 60], value = ["What's it worth?", "Slide the board to the price you'd put on it", 60], change = ["Counting out", "Give them exactly that much. The duds go in the tin", 60], klass = ["Thirty of them", "Tap whoever's up to something before it spreads", 42], marking = ["A pile of marking", "Tick it or cross it", 50], beat = ["Forty minutes, no stopping", "Swipe the way she's about to go, on the beat", 50],
	spotter = ["One to one", "Tap the low side to keep the bar level. Shout when he sticks", 45], tray = ["Chips, ashtrays, smiles", "Lean against the tilt. It's a long way to table nine", 40], payout = ["Dealing", "Pay the winners exactly what they're owed", 60], eyes = ["Watching hands", "One of them's touching chips after the bell. Point at them", 60], icing = ["Piping", "Follow the line, not too quick", 62], mend = ["On the bench", "Screws out, find what's burnt, swap it, screws back", 60],
	sew = ["Alterations", "Keep the chalk line under the needle", 45], haircut = ["Kitchen haircuts", "Snip down to the line. Not past it", 50], sorting = ["Sort it out", "Drag each one where it belongs", 45], grade = ["Under the lamp", "Find every mark on the card, then say what it is", 55], ledger = ["Receipts", "Which ones add up to what the bank says?", 75], flick = ["Flyers", "Flick one at whoever's walking past", 45],
	post = ["Nine hundred letters", "Fold, in, seal, stamp. Swipe the way it shows", 45], pour = ["Behind the bar", "Hold to pour. Stop at the line", 50], score = ["The scorebook", "Watch the umpire and write it down", 50], courier = ["Eleven miles, four dogs", "Slide to steer. Chuck it at the blue doors", 50], coffee = ["The morning rush", "Hold to pull the shot, steam the milk, don't scald it", 55], chain = ["Chain's off", "Hook it on and walk it round", 40]}
var o := {}; var limit := 50.0; var left_ := 0.0; var ready_ := false; var ended := false; var good := 0.0; var total := 0.0; var things := []; var carry := {}; var say_ := []; var hint := 0.0; var level := 0; var bot_t := 0.0
static func make_(k: String) -> Job:
	match k:
		"till": return Shopfloor.Till.new()
		"shelf": return Shopfloor.Shelf.new()
		"desk": return Shopfloor.Desk.new()
		"change": return Shopfloor.Change.new()
		"filing": return Shopfloor.Filing.new()
		"sorting": return Shopfloor.Sorting.new()
		"ledger": return Shopfloor.Ledger.new()
		"fryer": return Galley.Fryer.new()
		"pour": return Galley.Pour.new()
		"coffee": return Galley.Coffee.new()
		"icing": return Galley.Icing.new()
		"scrub": return Galley.Scrub.new()
		"tray": return Galley.Tray.new()
		"bed": return Rounds.Bed.new()
		"courier": return Rounds.Courier.new()
		"triage": return Rounds.Triage.new()
		"theatre": return Rounds.Theatre.new()
		"beat": return Rounds.Beat_.new()
		"spotter": return Rounds.Spotter.new()
		"flick": return Rounds.Flick.new()
		"klass": return Rounds.Klass.new()
		"stack": return Yard.Stack.new()
		"crane": return Yard.Crane.new()
		"routes": return Yard.Routes.new()
		"wheel": return Yard.Wheel.new()
		"mend": return Yard.Mend.new()
		"chain": return Yard.Chain.new()
		"sew": return Yard.Sew.new()
		"haircut": return Yard.Haircut.new()
		"debug": return Office.Debug.new()
		"pipes": return Office.Pipes.new()
		"evidence": return Office.Evidence.new()
		"match_": return Office.Match_.new()
		"value": return Office.Value.new()
		"marking": return Office.Marking.new()
		"payout": return Office.Payout.new()
		"eyes": return Office.Eyes.new()
		"grade": return Office.Grade.new()
		"post": return Office.Post.new()
		"score": return Office.Score.new()
		"pads": return Training.Pads.new()
		"range": return Training.Targets.new()
		"weeds": return Outdoors.Weeds.new()
		"mow": return Outdoors.Mow.new()
		"dig": return Outdoors.Dig.new()
		"torque": return Outdoors.Torque.new()
	return null
static func shift(k: String, op := {}) -> float:
	var b := make_(k); b.kind = k; b.o = op; b.w = G.world
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw; var im := UI.get_viewport().get_texture().get_image(); if im and im.get_width() > 8: Store.last = Store.soft(im)
	UI._open(b); b.setup(); var r: float = await b.over; b.gone = true; b.leave(); UI._close(b); return clampf(r, 0.0, 1.0)
static func knack(k: String) -> float: return minf(.35, G.lvl(k) * .005 + Perk.plus("room", k)) ## the better he is at it, the longer he has
const ALSO := {"scrub:car" = "Car wash", "scrub:fence" = "Painting a fence", "scrub:gym" = "Wiping down the machines", "routes:cars" = "The overflow car park", "klass:exam" = "No talking", "stack:stock" = "The stockroom"}
func info() -> Array: return [str(o.get("title", ALSO.get("%s:%s" % [kind, o.get("who", "")], J[kind][0]))).to_upper(), 0.0, 0, str(o.get("sub", ""))]
func buttons() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear(); extra()
func has_go() -> bool: return true
func _title() -> void: intro = false; on = true; limit = float(J[kind][2]) * (1.0 + float(o.get("slack", 0.0))); left_ = limit; level = int(o.get("level", 0)); start(); since = t
func _go() -> void: pass
class Late extends Node: ## after everybody's moved for this frame
	var j: Job
	func _process(d: float) -> void: if not j.gone: j.late(d)
func late(_d: float) -> void: pass
func setup() -> void:
	super(); var lt := Late.new(); lt.j = self; lt.process_priority = 90; add_child(lt); for c in get_children(): if c is UI.Btn and not btns.values().has(c): c.queue_free() # there's no walking off in the middle of a shift
func _unhandled_input(_e: InputEvent) -> void: pass
func _process(d: float) -> void:
	d = minf(d, .05); t += d; hint += d
	if ready_ and not ended: left_ -= d; if left_ <= 0.0: left_ = 0.0; timeup()
	tick(d); for p in pops: p[2] += d
	pops = pops.filter(func(p): return p[2] < 1.0); hud.queue_redraw()
func timeup() -> void: finish()
func finish(v := -1.0) -> void:
	if ended: return
	ended = true; var r := v if v >= 0.0 else (good / maxf(total, 1.0)); r = clampf(r, 0.0, 1.0); banner = [["SACK-WORTHY", "SCRAPED IT", "NOT BAD", "GOOD WORK", "FLAWLESS"][clampi(int(r * 4.99), 0, 4) if r < .97 else 4], t, r]
	Au.play("level" if r > .85 else ("good" if r > .4 else "no")); await get_tree().create_timer(1.5 if UI.auto.is_empty() else .05).timeout; over.emit(r)
func yes_(s := "", at_ := Vector2.INF, v := 1.0) -> void: good += v; Au.play("ok", 1.0, -3); if s != "": pop(s, at_ if at_ != Vector2.INF else size * Vector2(.5, .30), Color("6af0d8"), 46)
func no_(s := "", at_ := Vector2.INF, v := 0.0) -> void: good = maxf(0.0, good - v); Au.play("no", 1.0, -2); if s != "": pop(s, at_ if at_ != Vector2.INF else size * Vector2(.5, .30), Color("ff6a5a"), 46)
# ------------------------------------------------------------ fingers: the first touch starts the clock
func _gui_input(e: InputEvent) -> void:
	if ended: return
	if not ready_ and ((e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed)): ready_ = true; since = t
	super(e)
## things that can be picked up: [n = node, r = how near a finger must be, y = resting height]
func thing(n: Node3D, r := .09, more := {}) -> Dictionary: var q := {n = n, r = r, y = n.position.y, home = n.position, live = true}; q.merge(more); things.append(q); return q
func grab(p: Vector2, plane := 0.0) -> Dictionary: ## whichever thing is nearest to the finger
	var best_ := {}; var bd := 9.0
	for q in things:
		if not q.live: continue
		var d := at(q.n.global_position).distance_to(p) / maxf(60.0, at(q.n.global_position + cam.global_basis.x * float(q.r)).distance_to(at(q.n.global_position))); if d < 1.5 and d < bd: bd = d; best_ = q
	if not best_.is_empty(): carry = best_; best_.plane = plane; best_.v = Vector3.ZERO; Au.play(str(best_.get("snd", "drop")), 1.1, -6)
	return best_
func haul(p: Vector2, up := .10) -> void: if not carry.is_empty(): var g := ray(p, float(carry.plane) + up); carry.to = Vector3(g.x, float(carry.plane) + up, g.z)
func ease_(d: float) -> void: ## whatever is held comes to the finger, whatever isn't settles where it should be
	for q in things: if q.has("to") and is_instance_valid(q.n): q.n.position = q.n.position.lerp(q.to, 1.0 - exp(-d * 18.0))
func goes(q: Dictionary, p: Vector3) -> void: q.to = p
# ------------------------------------------------------------ furniture for the stage
func prod(nm: String, p := Vector3.ZERO, big := .16, yaw := 0.0, to: Node = null) -> Node3D: ## something out of the shops, made to fit, standing on the spot
	var h := Node3D.new(); var b := Turn.build(nm); var bb := Turn.box(b); var k := big / maxf(.001, maxf(bb.size.y, Vector2(bb.size.x, bb.size.z).length() * .8)); b.scale = Vector3.ONE * k; var c := bb.get_center(); b.position = Vector3(-c.x, -bb.position.y, -c.z) * k; var s := Node3D.new(); s.rotation.y = PI + yaw; s.add_child(b); h.add_child(s); h.position = p; (to if to else vp).add_child(h); return h
func bit(nm: String, p := Vector3.ZERO, yaw := 0.0, k := 1.0, to: Node = null) -> Node3D: var b := Turn.build(nm if ":" in nm else "r:" + nm); b.position = p; b.rotation.y = PI + yaw; b.scale = Vector3.ONE * k; (to if to else vp).add_child(b); return b ## a piece of a room at its real size, front to the camera
func who(look_ = null, p := Vector3.ZERO, act := "idle", yaw := PI) -> Human:
	var l: Dictionary = look_ if look_ is Dictionary else (CastLooks.of(look_) if look_ is String else Look.fresh(R)); var h := Human.make(l); vp.add_child(h); h.position = p; h.rotation.y = yaw; h.play(act); h.studio(Vector3(-.5, .7, .52)); return h
func top(c: Color, wd := 3.4, dp := 1.5, z := 0.0, edge := Color(0, 0, 0, 0)) -> void: ## a worktop under everything
	var m := MK.new(); m.box(Vector3(0, -.03, z), Vector3(wd, .06, dp), c); m.box(Vector3(0, -.42, z + dp * .5 - .05), Vector3(wd - .06, .74, .06), edge if edge.a > 0.0 else c.darkened(.35)); put(m, Vector3.ZERO, .003)
func wall(c: Color, z := -1.3, h := 2.6, low_ := Color(0, 0, 0, 0)) -> void:
	var m := MK.new(); m.box(Vector3(0, (h - .8 - 4.0) * .5, z), Vector3(maxf(16.0, -z * 6.0), h - .8 + 4.0, .08), c)
	if low_.a > 0.0: m.box(Vector3(0, -1.95, z + .03), Vector3(16.0, 4.1, .08), low_); m.box(Vector3(0, .11, z + .05), Vector3(16.0, .05, .08), low_.darkened(.25))
	put(m, Vector3.ZERO, .002)
func ground(c: Color, y := 0.0, sz := Vector2(9, 9), z := 0.0) -> void: var m := MK.new(); m.box(Vector3(0, y - .05, z), Vector3(sz.x, .1, sz.y), c); put(m, Vector3.ZERO, .002)
func sheet(wd: float, dp: float, c := Color("fbf8ee"), p := Vector3.ZERO, to: Node = null) -> Node3D: ## a piece of paper lying flat, to write on
	var n := Node3D.new(); n.position = p; (to if to else vp).add_child(n); var m := MK.new(); m.box(Vector3.ZERO, Vector3(wd, .004, dp), c); put(m, Vector3.ZERO, .002, n); return n
func write(tx_: String, n: Node3D, p: Vector3, z: float, c := Color("1b2230"), wide := 0.0, mid := true) -> Label3D: ## words lying flat on it
	var l := words(tx_, p + Vector3(0, .006, 0), z, c, Vector3(-PI * .5, 0, 0), n); l.outline_size = 0; l.double_sided = false
	if wide > 0.0: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.width = wide / l.pixel_size
	if not mid: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP; l.offset = Vector2(0, 0)
	return l
func fit(l: Label3D, wide: float) -> void: var x := UI.F_TITLE.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x * l.pixel_size; if x > wide: l.pixel_size *= wide / x
func look(from: Vector3, to: Vector3, wide: float, tall := 0.0) -> void: ## stand there, and see at least this much across whatever the shape of the screen
	var a := size.x / maxf(1.0, size.y); if a < 1.7: wide *= lerpf(1.24, 1.0, clampf((a - 1.1) / .6, 0.0, 1.0)) # the phone opened out: things near the front would run off the sides
	var d := from.distance_to(to); var f := rad_to_deg(2.0 * atan(wide * .5 / d / a)); if tall > 0.0: f = maxf(f, rad_to_deg(2.0 * atan(tall * .5 / d)))
	cam.fov = clampf(f, 12.0, 74.0); cam.look_at_from_position(from, to)
# ------------------------------------------------------------ over the top of it
func note_() -> String: return "" # what a job wants to say under its name
func _hud() -> void:
	var m := UI.margin(); var nm: String = info()[0]; UI.bar(hud, Rect2(Vector2(m - 8, 18), Vector2(UI.F_TITLE.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 50, 56)), Color(0, 0, 0, .88), 1, Color(UI.TEAL, .9), .26); hud.draw_string(UI.F_TITLE, Vector2(m + 12, 60), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, CREAM)
	var n := note_(); if n != "": tx(n, Vector2(m + 4, 110), 28, GOLD)
	var wd := 250.0; var r := Rect2(size.x - m - wd, 30, wd, 22); var k := clampf(left_ / maxf(limit, 1.0), 0.0, 1.0); UI.slab(hud, r, UI.INK, 7); UI.slab(hud, Rect2(r.position + Vector2(3, 3), Vector2((wd - 6) * k, 16)), UI.TEAL if k > .25 else (UI.CORAL if fmod(t, .5) < .3 else UI.ACID), 5); tx(str(ceili(left_)), Vector2(r.position.x - 40, 54), 32)
	draw_(hud); for p in pops: var q: float = p[2]; tx(p[0], p[1] - Vector2(0, q * 60), int(p[4] * (1.0 + .35 * sin(minf(q * 6.0, 1.0) * PI))), Color(p[3], 1.0 - smoothstep(.6, 1.0, q)), true)
	if not ready_ or t - since < 3.5:
		var a := 1.0 if not ready_ else 1.0 - smoothstep(2.5, 3.5, t - since); var h: String = J[kind][1]; var l := UI.F_BOLD.get_string_size(h, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x; var s := minf(1.0, (size.x - m * 2.0 - 60.0) / l); l *= s; UI.bar(hud, Rect2(Vector2(size.x * .5 - l * .5 - 30, size.y - 86), Vector2(l + 60, 54)), Color(0, 0, 0, .88 * a), 1, Color(GOLD, .9 * a), .26); hud.draw_string(UI.F_BOLD, Vector2(size.x * .5 - l * .5, size.y - 49), h, HORIZONTAL_ALIGNMENT_LEFT, -1, int(30 * s), Color(CREAM, a))
	if not banner.is_empty(): var k2 := clampf((t - banner[1]) * 6.0, 0, 1); hud.draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, .45 * k2)); tx(banner[0], Vector2(size.x * .5, size.y * .5), int(lerpf(170, 104, k2)), GOLD if banner[2] > .4 else UI.CORAL, true, 16); tx("%d%%" % roundi(banner[2] * 100.0), Vector2(size.x * .5, size.y * .5 + 70), 54, CREAM, true)
## ------------------------------------------------------------ a pretend pair of hands, for the tests: each job knows how it's done
func bot(_d: float) -> void: pass
func poke(a: Vector3) -> void: ready_ = true; tap(at(a), 0); lift(at(a), 0)
func move_(a: Vector3, b_: Vector3, n := 8) -> void: ready_ = true; tap(at(a), 0); for i in n: var p := at(a.lerp(b_, (i + 1.0) / n)); drag(p, p - at(a.lerp(b_, i / float(n))), 0); tick(.016)
## ------------------------------------------------------------ a row of plates to choose from, along the front of the stage
func plates(l: Array, cols: Array, p: Vector3, gap: float, sz := Vector2(.5, .17), flat := false) -> Array:
	var out := []
	for i in l.size():
		var n := Node3D.new(); n.position = p + Vector3((i - (l.size() - 1) * .5) * gap, 0, 0); if flat: n.rotation.x = -PI * .5
		vp.add_child(n); var m := MK.new(); var c: Color = cols[i % cols.size()]; m.box(Vector3.ZERO, Vector3(sz.x, sz.y, .03), c.darkened(.2)); m.box(Vector3(0, 0, .016), Vector3(sz.x - .03, sz.y - .03, .006), c); put(m, Vector3.ZERO, .005, n); var w_ := words(l[i], Vector3(0, 0, .024), sz.y * .52, CREAM, Vector3.ZERO, n); w_.outline_size = 14; fit(w_, sz.x * .84); out.append(n)
	return out
func which(l: Array, p: Vector2, r := 100.0) -> int:
	var b_ := -1; var bd := r
	for i in l.size():
		var d := at(l[i].global_position).distance_to(p); if d < bd: bd = d; b_ = i
	return b_
func press_(n: Node3D) -> void: var tw := create_tween(); tw.tween_property(n, "scale", Vector3.ONE * .88, .06); tw.tween_property(n, "scale", Vector3.ONE, .12)
## ------------------------------------------------------------ a hand put where it's wanted
static func reach(h: Human, left: bool, to: Vector3, pole := Vector3(0, -.6, .5)) -> void:
	var s := h.skel; var e := (-1.0 if left else 1.0); var L := [5, 6, 7] if left else [8, 9, 10]; var gx := s.global_transform; var k := gx.basis.get_scale().x; pole += Vector3(e * .9, 0, 0) * -signf(h.global_basis.x.x + .001)
	var a := (gx * s.get_bone_global_pose(L[0])).origin; var l0 := (s.get_bone_global_rest(L[1]).origin - s.get_bone_global_rest(L[0]).origin).length() * k; var l1 := (s.get_bone_global_rest(L[2]).origin - s.get_bone_global_rest(L[1]).origin).length() * k
	var dv := to - a; var dd := clampf(dv.length(), .05, (l0 + l1) * .995); var n := dv.normalized(); var ca := clampf((l0 * l0 + dd * dd - l1 * l1) / (2.0 * l0 * dd), -1, 1); var q := (pole - n * pole.dot(n)).normalized(); var el := a + n * ca * l0 + q * sqrt(maxf(0.0, 1.0 - ca * ca)) * l0
	_aim(s, L[0], L[1], el); _aim(s, L[1], L[2], to)
static func _aim(s: Skeleton3D, b_: int, c: int, to: Vector3) -> void:
	var g := s.get_bone_global_pose(b_); var cur := (s.get_bone_global_pose(c).origin - g.origin).normalized(); var want := (s.global_transform.affine_inverse() * to - g.origin).normalized(); var ax := cur.cross(want); if ax.length() < .0001: return
	var q := Basis(ax.normalized(), cur.angle_to(want)) * g.basis; var par := s.get_bone_parent(b_); var pb := s.get_bone_global_pose(par).basis if par >= 0 else Basis.IDENTITY; s.set_bone_pose_rotation(b_, (pb.inverse() * q).orthonormalized().get_rotation_quaternion())

## ------------------------------------------------------------ where a finger lands on a real shape: [where, which way it faces], or nothing
var _tri := {}
func touch_(root: Node3D, o_: Vector3, dr: Vector3) -> Array:
	var best_ := []; var bd := INF
	for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if n.mesh == null or not n.visible or n.has_meta("mark"): continue
		if not _tri.has(n.mesh): _tri[n.mesh] = n.mesh.generate_triangle_mesh()
		if _tri[n.mesh] == null: continue
		var iv := n.global_transform.affine_inverse(); var h: Dictionary = _tri[n.mesh].intersect_ray(iv * o_, (iv.basis * dr).normalized()); if h.is_empty(): continue
		var p: Vector3 = n.global_transform * h.position; var d := p.distance_to(o_); if d < bd: bd = d; best_ = [p, (n.global_basis * h.normal).normalized()]
	if not best_.is_empty() and best_[1].dot(dr) > 0.0: best_[1] = -best_[1]
	return best_
func face_(n: Node3D, nrm: Vector3) -> void: n.global_basis = Basis(Quaternion(Vector3.BACK, nrm) if nrm.dot(Vector3.BACK) > -.999 else Quaternion(Vector3.UP, PI))
func say_bar(s: String, y: float, z := 34) -> void: ## what somebody's just said, on a strip of its own
	var lw := UI.F_BOLD.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var k := minf(1.0, (size.x - 120.0) / (lw + 60.0)); lw *= k; var p := Vector2(size.x * .5 - lw * .5 - 30, y - 30); UI.bar(hud, Rect2(p, Vector2(lw + 60, 60)), Color("fbf8ee"), 1, Color(UI.TEAL, .9), .2); hud.draw_string(UI.F_BOLD, p + Vector2(30, 42), s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k), UI.INK)
