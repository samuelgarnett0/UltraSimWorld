class_name Bite
extends Node3D
## Eating and drinking, acted out: he turns away from the counter with the real thing in his hand and has some of it, filmed close.
const DRINKS := ["mug", "teago", "coffeego", "energy", "pop", "cola", "cherry", "gbeer", "pint", "half", "stout", "colag", "lassi", "wine", "flat", "smoothie", "affogato", "cans4"]
const PLATES := ["chips", "chipss", "scampi", "bsausage", "fishcake", "doner", "falafel", "cchips", "english", "piemash", "mackerel", "chipbowl", "pizza", "pizza2", "pslice", "garlicb", "spagb", "tiramisu", "curry1", "curry2", "curry3", "thali", "bhaji", "creamtea", "takeaway", "sundae", "tub", "beanstoast", "jacket", "scrambled", "omelette", "pancakes", "friedrice", "stirfry", "chilli", "bangers", "steakchips", "risotto", "pastypl", "roastch", "roast", "cottage", "bakedfish", "toad", "lasagne", "welling", "salad", "fruitsal", "strawcream", "sponge", "scones", "brownies", "crumble", "drizzle", "stew", "homechips", "tomsoup", "vegsoup", "soupb", "mess", "noodles", "peas", "currypot", "cakeslice", "tuna", "beans", "soup"]
const PUFFS := ["vapem", "vapeb", "vapek"]
var w: World; var m: Node3D; var mode := ""; var size := 1.0; var low := 0.0; var fork: Node3D; var t := 0.0; var long := 0.0

static func mode_of(k: String) -> String: return "sip" if k in DRINKS else ("puff" if k in PUFFS else ("fork" if k in PLATES else "bite"))
## secs long; returns when he has finished
static func play(world: World, model: String, secs := 4.4) -> void:
	if not UI.auto.is_empty() or world.player.car or world.player.dead or DisplayServer.get_name() == "headless": return
	var b := Bite.new(); b.w = world; world.add_child(b); await b._go(model, secs); b.queue_free()
var armed := true; var last_near := 9.0
func _go(model: String, secs: float) -> void:
	mode = mode_of(model); var p := w.player; var h := p.h; m = Turn.build(model); add_child(m); var bb := Turn.box(m); var big := maxf(bb.size.x, bb.size.z); low = bb.position.y; long = 1.25 if bb.size.x > bb.size.z * 1.5 else 0.0
	size = 1.0 if mode != "bite" else minf(1.0, .15 / maxf(big, .01)); if mode == "fork": size = minf(1.0, .235 / maxf(big, .01))
	for i: Node in m.find_children("*", "GeometryInstance3D", true, false): (i as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mode == "fork": fork = Node3D.new(); add_child(fork); var mk := MK.new(); mk.kind = 3; mk.cyl(Vector3(0, 0, .055), Vector3(0, 0, -.060), .0035, .0030, 6, Color("d4dade")); mk.box(Vector3(0, 0, -.082), Vector3(.020, .003, .044), Color("d4dade")); var fm := MeshInstance3D.new(); fm.mesh = mk.commit(Mats.toon(.002)); fork.add_child(fm)
	var held: String = G.s.weapon if h.held else ""; h.hold(""); var y0 := p.rotation.y; var spot := _clear(); var vis := UI.hud.visible; UI.hud.visible = false
	h.flex.stop(); h.play({sip = "sip", puff = "smoke"}.get(mode, mode), 1.0, true); var c0 = w.cam_over
	var a := spot.y; var fw := Vector3(-sin(a), 0, -cos(a)); var rt := Vector3(cos(a), 0, -sin(a)); var o := p.global_position; var eye := o + fw * spot.x + rt * .34 * spot.z + Vector3(0, 1.52, 0); var look := o + Vector3(0, 1.36, 0) + fw * .10
	while t < secs:
		var d := get_process_delta_time(); t += d; p.rotation.y = lerp_angle(y0, a, smoothstep(0, .35, t)); var e := t / secs; w.cam_over = [Transform3D(Basis.IDENTITY, eye - fw * .16 * e).looking_at(look, Vector3.UP), 34.0]
		if t < d * 2.0: w.cam.global_transform = w.cam_over[0]; w.cam.fov = 34.0
		_follow(); var near := _bone(7).origin.distance_to(_bone(4).origin) if mode != "fork" else (fork.global_position.distance_to(_bone(4).origin) if fork else 9.0)
		if near < .34 and near > last_near and armed: armed = false; Au.play({sip = "gulp", puff = "puff"}.get(mode, "bite"), 1.0, -2.0) # the moment it stops coming up is the moment of the bite
		if near > .40 and not armed: armed = true; if mode == "fork": Au.play("plate", 1.1, -9.0)
		last_near = near; await get_tree().process_frame
		if not is_instance_valid(p) or w.inside == null and p.global_position.distance_to(o) > 1.0: break
	w.cam_over = c0; UI.hud.visible = vis; h.play("idle"); if held != "": h.hold(held)
## A way to face with room for the camera in front: x how far off, y which way, z which side. Towards the street first, so the shop is behind him.
func _clear() -> Vector3:
	var o := w.player.global_position + Vector3(0, 1.45, 0); var best := Vector3(.8, w.player.rotation.y, 1); var bs := 0.0
	for i in 8:
		var a := PI + i * PI * .25 * (1 if i % 2 else -1) if w.inside else w.player.rotation.y + i * PI * .25; var f := Vector3(-sin(a), 0, -cos(a)); var rt := Vector3(cos(a), 0, -sin(a))
		for s: float in [1.0, -1.0]:
			var to := o + f * 1.75 + rt * .4 * s; var r := w.ray(o, to); var far: float = 1.75 if r.is_empty() else o.distance_to(r.position) - .25
			if w.inside: var hs := w.inside.size * .5; var q := to - World.IN; if absf(q.x) > hs.x - .15 or absf(q.z) > hs.y - .15: far = minf(far, .9)
			if far > bs + .05: bs = far; best = Vector3(clampf(far, .75, 1.55), a, s)
		if bs > 1.6: break
	return best
func _bone(i: int) -> Transform3D: var sk := w.player.h.skel; return sk.global_transform * sk.get_bone_global_pose(i)
func _follow() -> void:
	var r := _bone(7); var l := _bone(10); var yaw := Basis(Vector3.UP, w.player.rotation.y); var palm := r.origin - r.basis.y.normalized() * .085; var ph: float = fposmod(w.player.h.ap.current_animation_position, 5.6)
	match mode:
		"sip", "puff":
			var tip := smoothstep(.55, 1.3, ph) * (1.0 - smoothstep(2.05, 2.7, ph)) if mode == "sip" else 0.0
			m.global_transform = Transform3D((yaw * Basis(Vector3.RIGHT, tip * 1.05)).scaled(Vector3.ONE * size), palm + yaw * Vector3(-.045, -.055 + tip * .02, -.012)); if mode == "puff": m.position = palm + yaw * Vector3(-.03, -.03, -.03)
		"bite": m.global_transform = Transform3D((yaw * Basis(Vector3.RIGHT, .30) * Basis(Vector3.UP, long * smoothstep(.25, .75, ph) * (1.0 - smoothstep(1.25, 1.75, ph)))).scaled(Vector3.ONE * size), palm + yaw * Vector3(-.045, -.012, -.02) - Vector3(0, low * size, 0))
		"fork":
			var lp := l.origin - l.basis.y.normalized() * .095; m.global_transform = Transform3D(yaw.scaled(Vector3.ONE * size), lp + yaw * Vector3(.015, .022, -.03) - Vector3(0, low * size, 0)); fork.global_transform = Transform3D(Basis.looking_at((_bone(4).origin + yaw * Vector3(0, .05, -.10) - palm).normalized() if ph < 1.6 and ph > .7 else (lp + Vector3(0, .05, 0) - palm).normalized()), palm)
