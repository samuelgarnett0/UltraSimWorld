class_name Hours
extends RefCounted
## When things are open, day by day, the way it goes in England: big shops get six hours on a Sunday, offices get none, pubs start at noon.
## Hours run past 24 for places that shut after midnight. [] = shut all day. ALL = never shuts.
const ALL := [0, 24]
const WEEK := {costless = [7, 23], college = [8, 20], library = [8, 21], estate = [9, 18], bank = [9, 17], jobs = [9, 17], clothes = [9, 18], barber = [9, 19], furniture = [9, 18], law = [8, 18], tech = [8, 19], chippy = [11, 23], cafe = [7, 18], pawn = [9, 18], vape = [9, 21], offie = [9, 24], hardware = [8, 18], kebab = [11, 28], launderette = [6, 24], pub = [11, 25], club = [21, 28], gym = [5, 24], docks = [5, 20], dealer = [9, 18], phones = [9, 19], cycles = [9, 18], news = [6, 21]}
const SAT := {bank = [9, 13], library = [9, 17], jobs = [], college = [], law = [], estate = [9, 16], haulage = [6, 13], optician = [9, 17], docks = [5, 13]}
const SUN := {bank = [], jobs = [], college = [], law = [], library = [], estate = [], haulage = [], docks = [], butcher = [], barber = [], optician = [], tech = [], tattoo = [], pawn = [], shoes = [], antiques = [11, 16],
	news = [7, 15], bakery = [8, 13], cafe = [9, 16], pub = [12, 23], kipper = [12, 23], chippy = [12, 21], pizza = [12, 22], curry = [17, 23], kebab = [12, 25], club = [], gym = [8, 18], launderette = [8, 20], offie = [11, 22], vape = [11, 18],
	arcade = [10, 21], icecream = [11, 20], station = [7, 23], storage = [9, 16], lighthouse = [10, 17], bookies = [11, 18], flowers = [9, 14], cards = [11, 17]}
## Anything with the floor space of a supermarket: six hours and no more on a Sunday, by law. The rest of the high street does the same out of habit.
const LAW := [10, 16]
static func keeps(k: String) -> bool: return Grand.HRS.has(Grand.base(k)) or WEEK.has(k) or (Trades.has(k) and not (Trades.T[k].hrs as Array).is_empty())
static func always(k: String, pl := {}) -> bool: return not keeps(k) or k == "kebab" or (k == "costless" and int(pl.get("n", 0)) == 1)
static func on(k: String, pl := {}, day := -1) -> Array:
	if pl.has("hall") and not pl.has("stay"): return Grand.hours(pl.hall, G.weekday(day)) # a shop in the mall keeps the mall's hours
	if Grand.has(k): return Grand.hours(k, G.weekday(day))
	if always(k, pl): return ALL
	var wd := G.weekday(day); var a: Array = WEEK[k] if WEEK.has(k) else Trades.T[k].hrs
	return SUN.get(k, LAW) if wd == 6 else (SAT.get(k, a) if wd == 5 else a)
## The stretch it is open for right now, in hours since midnight today, or [] if it is shut.
static func now(k: String, pl := {}) -> Array:
	if always(k, pl): return ALL
	var h := G.h(); var a := on(k, pl); var y := on(k, pl, int(G.s.day) + 6)
	if not a.is_empty() and h >= a[0] and h < a[1]: return a
	return [y[0] - 24, y[1] - 24] if not y.is_empty() and h + 24 < y[1] else []
static func open(k: String, pl := {}) -> bool: return not now(k, pl).is_empty()
static func at(x: float) -> String: x = fmod(x, 24.0); return "midnight" if x == 0.0 else "%d:%02d" % [int(x), int(x * 60) % 60]
## Opening times the way a person would say them.
static func say(k: String, pl := {}) -> String:
	if always(k, pl): return "Open all hours"
	var a := now(k, pl); var h := G.h()
	if not a.is_empty(): var left: float = a[1] - h; return ("Shuts in %d min" % maxi(1, int(left * 60))) if left < 1.0 else "Open till " + at(a[1])
	for d in 8:
		var q := on(k, pl, int(G.s.day) + d)
		if not q.is_empty() and (d > 0 or h < q[0]): return "Shut. Opens %s%s" % ["" if d == 0 else ("tomorrow " if d == 1 else ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][G.weekday(int(G.s.day) + d)] + " "), at(q[0])]
	return "Shut"
## Minutes until they want him out of the door, for whoever is standing in there.
static func left(k: String, pl := {}) -> float: var a := now(k, pl); return 0.0 if a.is_empty() else (9999.0 if always(k, pl) else (a[1] - G.h()) * 60.0)

# ------------------------------------------------------------ what it looks like from the street: lights out, card turned round
static var cards: ShaderMaterial; static var card: ArrayMesh; static var glass := {}
static func hang(T: Town, id: String, xf: Transform3D, sx: float) -> MeshInstance3D:
	if glass.is_empty(): glass = JSON.parse_string(FileAccess.get_file_as_string("res://assets/street/doorglass.json"))
	if not is_instance_valid(cards): cards = ShaderMaterial.new(); cards.shader = Mats.shader("doorsign"); cards.set_shader_parameter("pic", load("res://assets/street/doorsign.png"))
	if card == null:
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var w := .17; var h := .17
		for q: Array in [[Vector3(-w, 0, 0), Vector3(w, h, 0), 0.0], [Vector3(-.10, h, .004), Vector3(.10, h + .11, .004), 2.0]]: # the card, and the string it hangs from
			var a: Vector3 = q[0]; var b: Vector3 = q[1]; var c := [Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z)]; var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
			for i in [0, 1, 2, 0, 2, 3]: s.set_uv(uv[i] + Vector2(q[2], 0)); s.set_normal(Vector3(0, 0, -1)); s.add_vertex(c[i])
		card = s.commit()
	var x: float = Street.info[id].door * sx + (.27 if id == "super" else 0.0); var m := MeshInstance3D.new(); m.mesh = card; m.material_override = cards; m.transform = Hill.lift(xf * Transform3D(Basis(), Vector3(x, 1.38, float(glass.get(id, .1)) - .022))); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 45.0; T.add_child(m); return m
static func fascia(T: Town, xf: Transform3D, sx: float) -> void: ## the second supermarket's own board, over the first one's
	if glass.is_empty(): glass = JSON.parse_string(FileAccess.get_file_as_string("res://assets/street/doorglass.json"))
	var f: Array = glass.fascia; var q := QuadMesh.new(); q.size = Vector2((f[3] - f[0]) * sx, f[4] - f[1]); var mt := StandardMaterial3D.new(); mt.albedo_texture = load("res://assets/street/nightowl.png"); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(.95, .95, .95)
	var m := MeshInstance3D.new(); m.mesh = q; m.material_override = mt; m.transform = Hill.lift(xf * Transform3D(Basis(Vector3.UP, PI), Vector3((f[0] + f[3]) * .5 * sx, (f[1] + f[4]) * .5, f[2] - .03))); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; T.add_child(m)
	var g: Array = glass.hang; var wd: float = g[5] - g[2]; var ht: float = g[4] - g[1] # and the one sticking out over the pavement, both sides of it
	for s: float in [-1.0, 1.0]:
		var e := MeshInstance3D.new(); var eq := QuadMesh.new(); eq.size = Vector2(wd, ht); e.mesh = eq; var em := mt.duplicate(); em.uv1_scale = Vector3(.112, 1.0, 1); em.uv1_offset = Vector3(.152, 0, 0); e.material_override = em
		e.transform = Hill.lift(xf * Transform3D(Basis(Vector3.UP, PI * .5 * s), Vector3((g[3] if s > 0.0 else g[0]) + s * .012, (g[1] + g[4]) * .5, (g[2] + g[5]) * .5))); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.visibility_range_end = 70.0; T.add_child(e)
## Every few minutes: anything that has opened or shut since last time.
static func turn(T: Town) -> void:
	for f in T.fronts:
		var a: Array = now(f.k, f); var c := (2.0 if always(f.k, f) else 0.0) if not a.is_empty() else (3.0 if G.weekday() == 6 and on(f.k, f).is_empty() else 1.0)
		if f.k == "empty": c = 1.0
		if c == f.c: continue
		f.c = c; f.card.set_instance_shader_parameter("row", c); var dark := fmod(c, 2.0) == 1.0
		for m: MeshInstance3D in f.nodes:
			for i in m.mesh.get_surface_count():
				var o := m.mesh.surface_get_material(i); if o == Mats.named("street") or o == Mats.named("street_shop"): m.set_surface_override_material(i, Mats.named("street_shut" if o == Mats.named("street") else "street_shopshut") if dark else null)
