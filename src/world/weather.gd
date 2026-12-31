class_name Weather
extends RefCounted
## What the rain does, besides fall: tyres let go, people can't see as far, gardens empty, and nobody sleeps on a bench in it.
const INDOORS := ["dig", "water", "harvest", "yoga", "detect", "sit", "lounge", "swing", "waltz", "paint", "preach", "guitar", "read", "sing"]
static var _t := 0.0
## By the month, January first: how often it rains here, and out of that how much is light and how much is heavy. The rest is in between.
const WET := [[.46, .32, .28], [.40, .36, .24], [.34, .44, .18], [.30, .56, .12], [.24, .56, .14], [.18, .50, .26], [.15, .40, .36], [.18, .40, .36], [.28, .42, .26], [.42, .32, .32], [.48, .28, .36], [.48, .30, .32]]
const LIGHT := .5; const MEDIUM := .74; const HEAVY := 1.0
static func month() -> int: return G.MONTHS.find(G.date()[1])
static func next() -> float: ## what the sky does for the next couple of minutes. 0 is dry
	var m: Array = WET[month()]; if randf() >= m[0]: return 0.0
	var a := randf(); return LIGHT if a < m[1] else HEAVY if a > 1.0 - m[2] else MEDIUM
static func how(r: float) -> String: return "" if r < .3 else "light" if r < .62 else "medium" if r < .87 else "heavy"
static func raining(w: World) -> bool: return w != null and w.dn != null and w.dn.rainy > .45
## How far anybody can make somebody out, next to a clear day
static func sight(w: World) -> float: return 1.0 - .36 * w.dn.rainy if w.inside == null else 1.0

# ------------------------------------------------------------ two wheels
const LIMIT := {scoot = .50, wreck = .52, bike = .60, bike2 = .55} # thin racing tyres and small hard wheels go first
const SKID := 5.6 # about 13 mph. Below that a wet corner is just a wet corner
static func grip(w: World, kind: String) -> float: ## how hard a bend can be taken, in g. Dry roads never run out
	var g: float = LIMIT.get(kind, .45) + G.lvl("fitness") * .0012
	return lerpf(1.4, g, smoothstep(.30, .75, w.dn.wet))
## Called every step with how hard he's cornering. slip fills up while he asks for too much and drains when he eases off. True = it has gone.
static func slide(w: World, rd: Rides, dt: float, turn: float, stop: bool) -> bool:
	var pull := rd.v * absf(turn) / 9.8; var lim := grip(w, rd.kind) * (.82 if stop else 1.0); var was := rd.slip
	if rd.v < SKID or pull < lim: rd.slip = maxf(0.0, rd.slip - dt * 1.6); return false
	rd.slip += dt * (.45 + (pull - lim) * 2.6); rd.v = maxf(0.0, rd.v - dt * 1.2) # it slides a while first, and easing off saves it
	if was < .22 and rd.slip >= .22:
		Au.play("slide", 1.5, -7); rd.jolt(.35)
		if int(G.s.flags.get("tip_wet", 0)) < 3: G.s.flags.tip_wet = int(G.s.flags.get("tip_wet", 0)) + 1; UI.pad.tip("Wet road. Brake before the bend, not in it", 4.0)
	return rd.slip >= 1.0

# ------------------------------------------------------------ everybody else
## Every second or so one more person has had enough of getting wet. If he can see them they hurry to the nearest door first.
static func tick(w: World, dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = .5; if not raining(w) or w.inside: return
	var near: Array = w.life.folk.filter(func(q): return q.visible and q.state == "spot" and q.doing in INDOORS and not covered(w, q.at)); if near.is_empty(): return
	var p: Ped = near.pick_random(); if not w.on_screen(p.global_position) or p.global_position.distance_to(w.cam.global_position) > 50.0: w.life._free(p); return
	var to := door(w, p.global_position); if to == Vector3.INF: return
	p.h.hold(""); p.h.position = Vector3.ZERO; Seat.off(p.h); p.away = to; p.state = "dash"; p.st = 0.0
	if p.global_position.distance_to(w.player.global_position) < 12.0: p.bark(["That's me done.", "Typical.", "In! Everybody in!", "I've got washing out!", "It wasn't forecast."])
static func sheltered(w: World) -> bool: ## the player, from a roof, a porch, a bridge or a bus stop
	var p := w.player.global_position; if covered(w, p): return true
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.9, 0), p + Vector3(0, 9.0, 0), 1, [w.player.get_rid()]); q.hit_from_inside = true; return not w.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
static func covered(w: World, p: Vector3) -> bool: ## under something
	return w.town.stops.any(func(s): return (s[0] as Vector3).distance_to(p) < 2.6)
static func door(w: World, p: Vector3) -> Vector3: ## somewhere to go in, with nothing in the way
	var best := Vector3.INF; var bd := 26.0
	for b in w.town.buildings:
		if absf(b.pos.x - p.x) > 32.0 or absf(b.pos.z - p.z) > 32.0: continue
		for q: Vector3 in [b.door + b.out * .5, b.pos - b.out * (b.d * .5 + .7)]:
			var d := Vector2(q.x - p.x, q.z - p.z).length()
			if d < bd and d > .5 and not w.wall_between(p + Vector3(0, 1.0, 0), Vector3(q.x, Town.height(q.x, q.z) + 1.0, q.z)): bd = d; best = q
	return best

# ------------------------------------------------------------ a night outdoors
static func dry_spot(w: World, p: Vector3) -> Vector3: ## the nearest bus shelter
	var b := Vector3.INF
	for s in w.town.stops: if b == Vector3.INF or (s[0] as Vector3).distance_squared_to(p) < b.distance_squared_to(p): b = s[0]
	return b
static func soaked(k := .7) -> void: G.s.hair.wet = minf(1.0, float(G.s.hair.get("wet", 0.0)) + k)
