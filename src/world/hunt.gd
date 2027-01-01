class_name Hunt
extends RefCounted
## The police after somebody. They come from somewhere, by car, along the streets. They know only what one of them can see, or saw last. They get over fences, they get out of breath,
## they look round for a while where he was last seen, and then they give up. Going indoors while they are watching brings one in after him.
const PUFF := ["Stop! ...Oh, God. Stop.", "I'm not... built for this.", "Two seconds. Just... two seconds."]
const LOOK := ["He can't have got far.", "Check the bins.", "Did you see which way he went?", "Come out, mate. It's freezing.", "Anything your end?", "I had him. I HAD him."]
const GIVE := ["He's gone. Your turn for the paperwork.", "Leave it. We know his face.", "I'm not climbing another fence."]
const YELL := ["Oi! Police! Stop there!", "Stay where you are!", "You! Stop running!"]
var w: World; var at := Vector3.ZERO; var ago := 99.0; var was := 0; var eta := 0.0; var U := {}; var crew := {}; var chase_t := 0.0
var follow := -1.0; var guest: Human; var way := PackedVector2Array(); var grid: Raid; var guest_t := 0.0; var from_front := true

func _init(ww: World) -> void: w = ww
var quiet := false # for tests: nobody is sent
func clear() -> void: U.clear(); crew.clear(); ago = 99.0; was = 0; _shed(); follow = -1.0; chase_t = 0.0
func _shed() -> void:
	guest = null; way.clear(); if grid: grid.free(); grid = null
## How fast the stars fade: slowly while they are still sure where he is, quickly once they are only guessing
func fade() -> float: return clampf(.6 + ago * .14, .6, 4.0) * (1.35 if Coat.hood() and ago > 1.5 else 1.0)
var parked_t := 0.0
## Is he driving off, or only sat there? Somebody sat in a stopped car gets a tap on the window
func wheels() -> bool: return w.player.car != null and parked_t < 2.5
func tick(dt: float) -> void:
	parked_t = parked_t + dt if w.player.car and absf(w.player.car.speed) < 1.5 else 0.0
	var st := G.stars(); var pp := w.player.global_position; ago += dt
	if st > was and was == 0: at = pp; ago = minf(ago, 3.0); eta = randf_range(3.0, 6.0); chase_t = 0.0
	was = st; if st == 0: Coat.wore = ""; return
	if ago < .1: Coat.seen()
	chase_t += dt
	for c: Ped in w.cops: if c.visible and c.state == "fight" and sight(c.global_position, -c.global_basis.z, pp, 32.0): _spot(c, pp)
	for c: Car in w.pcars: if c.visible and not crew.has(c) and sight(c.global_position + Vector3(0, .2, 0), Vector3.ZERO, pp, 38.0): at = pp; ago = 0.0
	_cars(dt, st, pp)
func _spot(c: Ped, pp: Vector3) -> void:
	if ago > 4.0: c.bark(YELL, 2.0)
	at = pp; ago = 0.0
func sight(a: Vector3, f: Vector3, pp: Vector3, r: float) -> bool:
	var to := pp - a; to.y = 0.0; var d := to.length(); if d > r * (.8 if w.player.sneaking else 1.0) * (Coat.veil() if ago > 2.0 else 1.0): return false # once they are on to him a hood hides nothing
	if d > 5.0 and f != Vector3.ZERO and f.dot(to / d) < .10: return false
	return not w.wall_between(a + Vector3(0, 1.55, 0), pp + Vector3(0, .75 if w.player.sneaking else 1.35, 0))

# ------------------------------------------------------------------ cars
func _cars(dt: float, st: int, pp: Vector3) -> void:
	eta -= dt; var want := clampi(1 + int(st >= 3) + int(st >= 5), 1, 3); var out := w.pcars.filter(func(c): return c.visible).size()
	if not quiet and out < want and eta <= 0.0 and _send(at): eta = randf_range(9.0, 15.0) / maxf(1.0, st * .5)
	for c: Car in w.pcars:
		if not c.visible: continue
		c.flash(true); var d := c.global_position.distance_to(at)
		if crew.has(c):
			c.speed = 0.0; var mates: Array = crew[c].filter(func(q): return is_instance_valid(q) and q.visible and not q.state in ["down", "dead"])
			if mates.is_empty() and c.global_position.distance_to(pp) > 60.0 and not w.on_screen(c.global_position): c.visible = false; c.global_position.y = -160; crew.erase(c)
			elif wheels() and ago < 6.0: # back in: he has got wheels
				for q: Ped in mates: if q.global_position.distance_to(c.global_position) < 3.2: q.visible = false; q.state = "off"; U.erase(q)
				if crew[c].all(func(q): return not q.visible or q.state in ["down", "dead"] or q.global_position.distance_to(c.global_position) > 60.0): crew.erase(c)
			continue
		var near: float = minf(d, float(c.get_meta("near", 999.0))); c.set_meta("near", near); var foot := not wheels()
		# as near as the road goes, or in plain sight of him: pull up, and the rest is on foot
		if foot and near < 75.0 and (d < 20.0 or d > near + 5.0 or (ago < .5 and d < 34.0) or c.stuck > .8) or c.has_meta("park"):
			c.set_meta("park", true); c.speed = move_toward(c.speed, 0.0, 15.0 * dt); c.global_position += -c.global_basis.z * c.speed * dt; c.global_position.y = Town.height(c.global_position.x, c.global_position.z); c._spin(dt, 0)
			if c.speed < .5: _get_out(c, st)
			continue
		w._chase(c, dt)
## A car leaves the station, or comes off patrol: it starts a good way off, out of sight, on a road
func _send(to: Vector3) -> bool:
	var c: Car = null; for q: Car in w.pcars: if not q.visible: c = q; break
	if c == null: return false
	var base: Vector3 = w.town.places.police.pos if w.town.places.has("police") else to; var best := Vector3.INF; var bs := 1e9
	var near := w.town.nodes.filter(func(n): return n.distance_to(to) > 95.0 and n.distance_to(to) < 230.0 and n.distance_to(w.player.global_position) > 90.0); near.shuffle()
	for n: Vector3 in near.slice(0, 24): # near as the crow flies is no good if it is the wrong side of the harbour, so it is the drive that counts
		if w.on_screen(n): continue
		var s := w.road_far(n, to) + minf(n.distance_to(base), 400.0) * .25 + randf() * 60.0; if s < bs: bs = s; best = n
	if best == Vector3.INF: return false
	c.global_position = best; c.visible = true; c.mode = "police"; c.hp = 100; c.speed = 0; c.path = []; c.replan = 0.0; c.set_meta("near", 999.0); if c.has_meta("park"): c.remove_meta("park")
	return true
func _get_out(c: Car, st: int) -> void:
	var two := []; c.speed = 0.0; c.throttle = 0.0; Au.play("door", 1.1, -4)
	for i in 2:
		var o: Ped = null; for q: Ped in w.cops: if not q.visible and not q in two: o = q; break
		if o == null: break
		var side := c.global_basis.x * (1.25 if i == 0 else -1.25) + c.global_basis.z * -.2; var p := c.global_position + side; if w.wall_between(c.global_position + Vector3(0, .9, 0), p + Vector3(0, .9, 0) + side.normalized() * .3): p = c.global_position - side
		p.y = Town.height(p.x, p.z); o.reset(); o.armed = st >= 4; o.hp = 95; o.global_position = p; o.rotation.y = atan2(-side.x, -side.z); o.visible = true; o.state = "fight"; U[o] = unit(); U[o].hold = .35 + i * .3; two.append(o)
	crew[c] = two; for k in ["near", "park"]: if c.has_meta(k): c.remove_meta(k)
func unit() -> Dictionary: return {path = PackedVector3Array(), think = 0.0, puff = 1.0, rest = 0.0, off = 0.0, from = Vector3.INF, still = 0.0, hold = 0.0, over = {}, spot = Vector3.INF, say = 3.0, flip = 1.0}

# ------------------------------------------------------------------ on foot: true if it has decided what this officer does this moment
func run(o: Ped, dt: float) -> bool:
	if not U.has(o): U[o] = unit(); U[o].puff = randf_range(.8, 1.0)
	var u: Dictionary = U[o]; var pp := w.player.global_position
	if not u.over.is_empty(): _over(o, u, dt); return true
	u.hold -= dt; if u.hold > 0.0: o.h.play("idle"); return true
	if u.rest > 0.0: # hands on knees
		u.rest -= dt; u.puff = minf(1.0, u.puff + dt * .22); o.h.play("idle"); if o.h.flex and not o.h.flex.busy(): o.h.flex.act("pant", 1.0)
		return true
	var sure := ago < .6; var goal := pp if sure else at; var car: Car = null
	if wheels() and ago < 6.0: for c in crew: if o in crew[c] and c.global_position.distance_to(o.global_position) < 50.0: car = c
	if car: goal = car.global_position; sure = true
	var to := goal - o.global_position; to.y = 0.0; var d := to.length()
	if sure and car == null and d < (2.9 if w.player.car else 2.0) and absf(pp.y - o.global_position.y) < 1.6: return false # hands on: the usual scuffle
	if not sure and ago > 1.5 and (d < 2.4 or u.spot != Vector3.INF): return _search(o, u, dt)
	u.spot = Vector3.INF; u.puff -= dt * (.062 if d > 4.0 else .02)
	if u.puff <= 0.0: u.puff = .05; u.rest = randf_range(2.2, 3.4); o.bark(PUFF, 2.2); return true
	_go(o, u, goal, (5.75 if u.puff > .35 else 4.7) * (.93 if G.lvl("fitness") >= 40 else 1.0), dt); return true
func _search(o: Ped, u: Dictionary, dt: float) -> bool:
	u.puff = minf(1.0, u.puff + dt * .05); u.say -= dt; if u.say <= 0.0: u.say = randf_range(6.0, 12.0); o.bark(LOOK, 2.6)
	if ago > 30.0: o.state = "walk"; o._rejoin(); U.erase(o); o.bark(GIVE, 2.6); return true
	if u.spot == Vector3.INF:
		for i in 12:
			var a := randf() * TAU; var p := at + Vector3(cos(a), 0, sin(a)) * randf_range(5.0, 9.0 + ago * .6); p.y = Town.height(p.x, p.z)
			if not w.wall_between(p + Vector3(0, .5, 0), p + Vector3(0, 1.8, 0)): u.spot = p; break
	var to: Vector3 = u.spot - o.global_position; to.y = 0.0
	if u.spot == Vector3.INF or to.length() < 1.2:
		u.off += dt; o.h.play("idle"); o.rotation.y += sin(u.off * 2.2) * dt * 1.6; if u.off > 1.8: u.off = 0.0; u.spot = Vector3.INF
		return true
	_go(o, u, u.spot, 2.9, dt); return true
## Straight there if nothing is in the way, over it if it can be climbed, round by the streets if not
func _go(o: Ped, u: Dictionary, goal: Vector3, sp: float, dt: float) -> void:
	var me := o.global_position; u.think -= dt; u.off -= dt
	if u.think <= 0.0:
		u.think = .3; var fl := goal - me; fl.y = 0.0; var clear := not w.wall_between(me + Vector3(0, .55, 0), goal + Vector3(0, .55, 0))
		if u.from != Vector3.INF and me.distance_to(u.from) < sp * .08: u.still += .3
		else: u.still = maxf(0.0, u.still - .3)
		u.from = me
		if clear: u.path.clear()
		elif not u.path.is_empty() and u.path.size() > 1 and not w.wall_between(me + Vector3(0, .55, 0), u.path[1] + Vector3(0, .55, 0)): u.path.remove_at(0)
		if not clear:
			var f := fl.normalized() if u.path.is_empty() else Vector3(u.path[0].x - me.x, 0, u.path[0].z - me.z).normalized(); var c: Dictionary = w.acts.doors.climb_at(me, f, 1.15)
			if not c.is_empty() and c.top < 2.3: _climb(o, u, c); return
			if fl.length() < 16.0: # close enough to want to go over whatever it is, even if he has come at it askew
				for g: float in [0.0, .6, -.6, 1.15, -1.15]:
					c = w.acts.doors.climb_at(me, fl.normalized().rotated(Vector3.UP, g), 1.15)
					if not c.is_empty() and c.top < 2.3 and (c.n as Vector3).dot(-fl.normalized()) > .3: _climb(o, u, c); return
			if u.path.is_empty() and (fl.length() > 26.0 or u.still > .25): # somebody's house: round by the road
				u.path = Gps.find(w.town, me, goal); if not u.path.is_empty() and u.path[0].distance_to(me) < 1.0: u.path.remove_at(0)
		if u.still > 1.5: # going nowhere: try the other shoulder, then let it go
			u.still = 0.0; u.flip = -u.flip; u.off = 1.1; u.path.clear(); if ago > 2.0: u.spot = Vector3.INF
	var t: Vector3 = goal if u.path.is_empty() else u.path[0]; var to := t - me; to.y = 0.0
	if not u.path.is_empty() and to.length() < 1.4: u.path.remove_at(0)
	if u.off > 0.0: to = to.rotated(Vector3.UP, 1.35 * u.flip)
	o.h.go(sp); o.step(to, sp, dt)
func _climb(o: Ped, u: Dictionary, c: Dictionary) -> void:
	var n: Vector3 = c.n; var m := Act.hop(c.top, c.over.y - c.y, absf((c.over - c.wall).dot(n))); var b := Basis(Vector3.UP, atan2(n.x, n.z)); var org := Vector3(c.wall.x, c.y, c.wall.z)
	u.over = {m = m, t = 0.0, o = org, b = b, yaw = o.rotation.y, d = o.global_position - (org + b * (m.root[0] as Vector3)), y = c.over.y}; if o.h.flex: o.h.flex.stop()
	o.h.once("over", m.anim); Au.play("thud", 1.1, -8); u.puff -= .10
func _over(o: Ped, u: Dictionary, dt: float) -> void:
	var c: Dictionary = u.over; c.t += dt * .86; var m: Dictionary = c.m; var f: float = clampf(c.t * 30.0, 0.0, m.root.size() - 1.001); var i := int(f); var r: Vector3 = (m.root[i] as Vector3).lerp(m.root[i + 1], f - i); var e := smoothstep(0.0, .26, c.t); o.h.ap.speed_scale = .86
	o.rotation.y = lerp_angle(c.yaw, (c.b as Basis).get_euler().y, e); o.global_position = c.o + (c.b as Basis) * r + c.d * (1.0 - e)
	if c.t >= m.len: u.over = {}; u.think = 0.0; u.path.clear(); o.h.ap.speed_scale = 1.0; o.global_position.y = Town.height(o.global_position.x, o.global_position.z); o.h.play("idle"); Au.play("step", .8, -8)

# ------------------------------------------------------------------ indoors
## He has just gone through a door. Was anybody watching?
func went_in(pp: Vector3) -> void:
	follow = -1.0; _shed(); if G.stars() == 0 or w.in_key in ["lobby", "police"]: return
	var bd := 1e9; for c: Ped in w.cops: if c.state == "fight": bd = minf(bd, c.global_position.distance_to(pp))
	for c: Car in w.pcars: if c.global_position.y > -100.0: bd = minf(bd, c.global_position.distance_to(pp) + 6.0)
	if ago < 2.5 and bd < 45.0: follow = bd / 5.0 + 3.5; UI.pad.tip("They saw you go in. There's more than one way out.", 4.0)
func indoors(dt: float) -> void:
	ago += dt; if follow < 0.0 or w.inside == null or G.stars() == 0: return
	var I := w.inside; var p := w.player.global_position - World.IN
	if guest == null:
		follow -= dt; if follow > 0.0: return
		follow = 0.0; var l: Dictionary = w.cops[0].look; guest = Human.make(l, 1); I.add_child(guest); guest.position = Vector3(0, 0, I.size.y * .5 - .7); guest.rotation.y = 0.0; grid = Raid.new(); grid.w = w; grid.I = I; grid._grid(); guest_t = 0.0; Au.play("dooropen"); I.swing(true, .2)
		UI.toast("\"Police! Stay where you are!\"", UI.CORAL); get_tree_timer(1.2, func(): if is_instance_valid(I): I.swing(false, .4)); return
	guest_t -= dt; var g := Vector2(guest.position.x, guest.position.z); var to := Vector2(p.x, p.z) - g; ago = 0.0; at = w.outside_pos()
	if guest_t <= 0.0: guest_t = .4; way = grid.way(guest.position, p)
	if to.length() < 1.25:
		guest.rotation.y = lerp_angle(guest.rotation.y, atan2(-to.x, -to.y), 1.0 - exp(-dt * 9.0)); guest.play("guard"); w.bust += dt * .5; UI.pad.boss = w.bust
		if w.bust >= 1.0 and not w.busyact: w.arrest()
		return
	w.bust = maxf(0.0, w.bust - dt * .3); UI.pad.boss = w.bust
	while way.size() > 1 and g.distance_to(way[0]) < .16: way.remove_at(0)
	var t := way[0] if way.size() > 0 else Vector2(p.x, p.z); var v := t - g; var s := 2.9; if v.length() > .02: g += v.normalized() * minf(v.length(), s * dt); guest.rotation.y = lerp_angle(guest.rotation.y, atan2(-v.x, -v.y), 1.0 - exp(-dt * 8.0))
	guest.position = Vector3(g.x, 0, g.y); guest.go(s)
func get_tree_timer(s: float, f: Callable) -> void: w.get_tree().create_timer(s).timeout.connect(f)
## Back outside. Whoever came in has to come back out again, and the rest are round the front
func came_out(p: Vector3, front: Vector3, out: Vector3, win: bool) -> void:
	_shed(); if G.stars() == 0: follow = -1.0; return
	var were := follow >= 0.0; var inside_ := follow == 0.0; follow = -1.0; var n := 0
	for c: Ped in w.cops:
		if c.state != "fight": continue
		if not were: c.state = "off"; c.visible = false; U.erase(c); continue
		var side := Vector3(-out.z, 0, out.x); c.global_position = front + out * (7.0 + n * 1.6) + side * (3.0 if n % 2 == 0 else -3.0); c.global_position.y = Town.height(c.global_position.x, c.global_position.z); c.visible = true; U[c] = unit(); U[c].hold = (3.2 if inside_ and n == 0 else 1.4) + (1.6 if win else 0.0); n += 1
	if were: at = p if not win else front; ago = .7 if not win else 1.6
	else: ago = maxf(ago, 10.0)
	for c: Car in w.pcars: if c.mode == "police" and c.global_position.y > -100.0: c.visible = true
