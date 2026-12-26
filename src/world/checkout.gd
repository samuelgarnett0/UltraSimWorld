class_name Checkout
extends Node3D
## The shopping on a supermarket belt, moved by whoever is on the till. Sits exactly where the cashier stands (they face -Z), and takes its
## timing from their "scan" clip, so the things in their hands are really in their hands.
const KINDS := [["it_tin", 0.0], ["it_cereal", .12], ["it_milk", .0], ["it_loaf", PI * .5], ["it_sauce", 0.0], ["it_eggs", PI * .5]]
const TOP := .896; const PICK := Vector3(-.36, TOP, -.45); const GAP := .235; const BAG := Vector3(.23, .606, -.53); const CYCLE := 2.8
var who: Human; var things: Array[MeshInstance3D] = []; var c0 := 0.0; var from := Vector3.ZERO; var hand0 := Vector3.ZERO; var stage := -1; var loud := -16.0; var beeps := 0

static func at(rm: Interior, h: Human, first := 0) -> Checkout:
	var c := Checkout.new(); c.who = h; rm.add_child(c); c.transform = h.transform; c.position.y = 0.0
	for i in KINDS.size(): var k: Array = KINDS[(i + first) % KINDS.size()]; var m := rm._mesh([[Street.raw("rooms", k[0]), Transform3D(Basis(Vector3.UP, k[1]), Vector3.ZERO)]]); c._add(rm, m); c.things.append(m)
	var b := rm._mesh([[Street.raw("rooms", "it_bag"), Transform3D.IDENTITY]]); c._add(rm, b); b.position = BAG; return c
func _add(rm: Node, m: Node3D) -> void:
	if m.get_parent(): m.get_parent().remove_child(m)
	add_child(m)
func _wrist(l: bool) -> Vector3: return to_local(who.skel.global_transform * who.skel.get_bone_global_pose(10 if l else 7).origin)
func _process(_d: float) -> void:
	if not is_instance_valid(who) or not is_visible_in_tree(): return
	var on := str(who.ap.current_animation).get_file() == "scan"; var c := fposmod(who.ap.current_animation_position, CYCLE) if on else 0.0
	if on and c < c0 - 1.0: _next()
	if on: c0 = c
	var a := things[0]; var roll := smoothstep(.62, 1.62, c)
	for i in range(1, things.size()): var x := PICK + Vector3(-GAP * (i - roll), 0, 0); things[i].position = x; things[i].visible = x.x > -1.06
	if c < .50: a.position = PICK; a.visible = true; stage = 0
	elif c < 1.14:
		if stage < 1: stage = 1; from = a.position; hand0 = _wrist(true)
		a.position = from + _wrist(true) - hand0
		if stage == 1 and c > 1.0: stage = 2; beeps += 1; Au.play("beep", 1.0, loud)
	elif c < 1.82:
		if stage < 3: stage = 3; from = a.position; hand0 = _wrist(false)
		a.position = from + _wrist(false) - hand0
	else:
		if stage < 4: stage = 4; from = a.position
		var f := (c - 1.82) / .20; a.position = from + Vector3(0, -.34 * f * f, 0); a.visible = f < 1.0
func _next() -> void: things.append(things.pop_front()); stage = 0
