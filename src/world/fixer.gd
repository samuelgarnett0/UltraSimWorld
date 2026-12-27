class_name Fixer
extends Node3D
## A man with a van, a soldering iron and no sign. Unlocks phones for the price of a takeaway. In a different street each evening.
## Some days it isn't him.
const FROM := 17.0; const TILL := 23.5; const FEE := 15.0; const SPOTS := ["pawn", "docks", "kebab", "vape", "gym", "college", "storage", "station"]
var w: World; var van: Car; var man: Human; var day := -1; var pos := Vector3.ZERO; var law := false; var away := false

func setup(world: World) -> void: w = world
static func out_now() -> bool: return G.h() >= FROM and G.h() < TILL
func spot() -> Vector3: _pick(); return pos
func _pick() -> void:
	if day == int(G.s.day): return
	day = int(G.s.day); away = false; var r := RandomNumberGenerator.new(); r.seed = hash(["fixer", day]); law = r.randf() < .16; var l := SPOTS.filter(func(k): return w.town.places.has(k)); var k := {}
	for i in 6: # a gap in the parked cars, off the main road if he can
		k = w.cabs.kerb(w.town.places[l[r.randi() % l.size()]].pos + Vector3(r.randf_range(-30, 30), 0, r.randf_range(-30, 30)), ""); if not k.is_empty() and w.cabs._gap(k.bay - k.out * 2.38): break
	_clear(); pos = k.bay - k.out * 2.38; pos.y = Town.height(pos.x, pos.z); set_meta("d", k.d); set_meta("out", k.out)
func _clear() -> void: if van: van.queue_free(); man.queue_free(); van = null; man = null
func tick(p: Vector3) -> void:
	if not out_now() or away: if van and pos.distance_to(p) > 50.0 or van and w.inside: _clear()
	if not out_now() or away: return
	_pick(); var near := pos.distance_to(p) < 85.0
	if van and not near: _clear()
	elif near and van == null and (pos.distance_to(p) > 40.0 or not w.on_screen(pos)): _build()
func _build() -> void:
	var d: Vector3 = get_meta("d"); var out: Vector3 = get_meta("out"); van = Car.make("van", "e9ebe6"); add_child(van); van.process_mode = Node.PROCESS_MODE_DISABLED; van.global_position = pos; van.rotation.y = atan2(-d.x, -d.z)
	man = Human.make(face(), 1); add_child(man); var m := pos - d * (float(van.spec[0]) * .5 + .75) - out * .9; m.y = Town.height(m.x, m.z); man.global_position = m; man.rotation.y = atan2(out.x * .3 + d.x, out.z * .3 + d.z); man.play("browse")
func face() -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = 4417 if not law else hash(["law", day])
	var l := Look.random(r); while int(l.sex) != 0: l = Look.random(r)
	return l
func near(p: Vector3) -> bool: return van != null and not away and man.global_position.distance_to(p) < 2.6
func talk() -> void:
	var o := {look = face(), hue = UI.NAVY.lightened(.2), anim = "browse"}; man.play("talk"); man.rotation.y = atan2(man.global_position.x - w.player.global_position.x, man.global_position.z - w.player.global_position.z)
	if not G.s.flags.has("fixer"): G.s.flags.fixer = true; await UI.talk("MAN WITH A VAN", ["Phones? Fifteen quid, ten minutes. In the phone shop they'll have you for sixty.", "I'm somewhere round here most evenings. Never the same street twice."], {look = face()})
	if law and int(G.s.flags.get("lawhint", -1)) != day: G.s.flags.lawhint = day; await UI.talk("MAN WITH A VAN", ["Evening. Phone, is it? And would you say that this phone is STOLEN, at all?", "Just for my own interest. Speak up a bit."], {look = face()}) # there is always a clue
	while true:
		var n := int(G.s.loot.get("phone", 0)); var i := await UI.menu("Any phone, any lock", [{t = "UNLOCK A PHONE", sub = "%d on you with a lock" % n, right = G.gbp(FEE), off = n < 1}, {t = "SELL HIM ONE AS IT IS", sub = "Lock and all", right = G.gbp(18), off = n < 1}, {t = "NEVER MIND"}], o)
		if i < 0 or i == 2: break
		if law: away = true; await UI.splash("Undercover", "\"You're nicked.\"", Color("3f7bff"), 1.4); G.commit("Handling stolen goods", 2.0); _clear(); return
		if i == 1: G.s.loot.phone = n - 1; Goods._tidy("phone"); G.earn(18, true); continue
		if not G.pay_street(FEE): continue
		await UI.pass_time("Ten minutes and a smell of solder", 10); Goods.opened(); G.add_xp("tech", 12)
		if randf() < .13: Au.play("beep", 1.4); w.report("Handling stolen goods", 1.2, 14.0); UI.toast("It's switched itself on and it's telling somebody where it is. Get out of here.", UI.CORAL); away = true; break
		Au.play("good"); UI.toast("Unlocked. Sells over any counter now.", UI.TEAL); await Goods.keep()
	if man: man.play("browse")
