class_name Props
extends RefCounted
## Small hand-held and world props.

const GUITAR := Transform3D(Vector3(.9455, -.3256, 0), Vector3(.3256, .9455, 0), Vector3(0, 0, 1), Vector3(.075, .035, -.190))
static func held(k: String) -> MeshInstance3D:
	var m := MK.new()
	match k:
		# whatever sits in the hand is built round the point it is held at; Fingers knows where that is and how the fingers close on it
		"phone", "handset": _phone(m, k == "phone")
		"bat":
			m.cyl(Vector3(0, 0, .08), Vector3(0, 0, -.16), .016, .016, 8, Color("1a1c2c"))
			m.box(Vector3(0, 0, -.44), Vector3(.038, .10, .56), Color("d8b47a"))
		"crowbar":
			m.cyl(Vector3(0, 0, .1), Vector3(0, 0, -.45), .012, .012, 6, Color("b3202f"))
			m.cyl(Vector3(0, 0, -.45), Vector3(0, .07, -.52), .012, .008, 6, Color("b3202f"))
		"knife":
			m.cyl(Vector3(0, 0, .06), Vector3(0, 0, -.05), .012, .012, 6, Color("15151f"))
			m.kind = 3; m.box(Vector3(0, .004, -.13), Vector3(.005, .030, .16), Color("cfd6e4"), Vector2(1, .85))
		"pistol": # the grip runs across the palm, the barrel out along the pointing finger
			m.box(Vector3(0, 0, .004), Vector3(.024, .042, .092), Color("15151f")); m.box(Vector3(0, -.052, -.060), Vector3(.026, .190, .034), Color("23252f")); m.box(Vector3(0, -.050, -.040), Vector3(.020, .120, .012), Color("15151f")); m.box(Vector3(0, .030, -.0785), Vector3(.012, .008, .005), Color("8d97a3")); m.box(Vector3(0, -.138, -.0785), Vector3(.004, .008, .005), Color("8d97a3")); m.cyl(Vector3(0, -.146, -.062), Vector3(0, -.149, -.062), .007, .006, 10, Color("0b0d14")); m.box(Vector3(0, -.052, -.016), Vector3(.008, .062, .004), Color("15151f")); m.box(Vector3(0, -.082, -.026), Vector3(.008, .004, .022), Color("15151f"))
		"cig": # between the first two fingers, filter on the palm side
			m.cyl(Vector3(0, -.030, 0), Vector3(0, -.010, 0), .0040, .0040, 8, Color("d9a35c")); m.cyl(Vector3(0, -.010, 0), Vector3(0, .046, 0), .0040, .0040, 8, Color("f4f1ea")); m.kind = 5; m.cyl(Vector3(0, .046, 0), Vector3(0, .051, 0), .0041, .003, 8, Color("ff7a2f"))
		"book":
			m.box(Vector3(-.02, -.02, -.08), Vector3(.03, .20, .15), Color("3f63c9"))
			m.box(Vector3(-.02, -.02, -.083), Vector3(.022, .19, .15), Color("f4f1ea"))
		"bag":
			m.box(Vector3(0, -.24, 0), Vector3(.10, .28, .22), Color("ff8a3c"), Vector2(.8, .9))
		"basket": # a supermarket basket, a few things already in it
			var B := Color("d8483c"); for q: Array in [[Vector3(0, -.34, 0), Vector3(.24, .02, .36)], [Vector3(.12, -.25, 0), Vector3(.016, .18, .38)], [Vector3(-.12, -.25, 0), Vector3(.016, .18, .38)], [Vector3(0, -.25, .185), Vector3(.24, .18, .016)], [Vector3(0, -.25, -.185), Vector3(.24, .18, .016)]]: m.box(q[0], q[1], B)
			for s: float in [-1.0, 1.0]: m.cyl(Vector3(0, -.165, s * .18), Vector3(0, -.01, s * .055), .007, .007, 6, Color("2b3038"))
			m.cyl(Vector3(0, -.008, -.06), Vector3(0, -.008, .06), .012, .012, 8, Color("2b3038")); m.box(Vector3(.04, -.21, -.08), Vector3(.10, .20, .12), Color("e0b03a")); m.cyl(Vector3(-.04, -.33, .06), Vector3(-.04, -.15, .06), .045, .045, 10, Color("5fa0c8")); m.box(Vector3(.05, -.26, .10), Vector3(.09, .10, .10), Color("79b26a"))
		"spade":
			m.cyl(Vector3(0, .032, .28), Vector3(0, -.068, -.62), .014, .014, 7, Color("b98a55")); m.cyl(Vector3(-.055, .037, .30), Vector3(.055, .037, .30), .012, .012, 6, Color("2b3038")); m.kind = 3; m.box(Vector3(0, -.086, -.76), Vector3(.165, .012, .27), Color("8d97a3"), Vector2(1, .8))
		"axe":
			m.cyl(Vector3(0, .008, .1), Vector3(0, -.042, -.58), .015, .013, 7, Color("c79a62")); m.kind = 3; m.box(Vector3(0, -.092, -.55), Vector3(.022, .15, .075), Color("8d97a3"), Vector2(1, .8))
		"can":
			m.cyl(Vector3(0, -.30, -.02), Vector3(0, -.09, -.02), .085, .080, 12, Color("4f8a6a")); m.cyl(Vector3(0, -.26, -.08), Vector3(0, -.07, -.33), .016, .012, 7, Color("4f8a6a")); m.cyl(Vector3(0, -.075, -.32), Vector3(0, -.055, -.37), .036, .040, 10, Color("d8d4c6")); m.cyl(Vector3(0, -.10, .06), Vector3(0, 0, .02), .008, .008, 6, Color("3d6b52")); m.cyl(Vector3(0, 0, .02), Vector3(0, -.01, -.07), .008, .008, 6, Color("3d6b52"))
		"crate":
			m.box(Vector3(-.27, .02, -.14), Vector3(.42, .24, .30), Color("b58a58")); m.box(Vector3(-.27, .145, -.14), Vector3(.44, .02, .32), Color("9c7446"))
		"detector": # the arm is bent, so the pole runs down and away from the hand
			var D := Vector3(0, -.956, .29); m.cyl(-D * .30, D * 1.02, .012, .012, 7, Color("2b3038")); m.box(-D * .30, Vector3(.09, .10, .04), Color("2b3038")); m.box(-D * .06, Vector3(.070, .13, .055), Color("d9b23a")); var H := D * 1.05; var U := Vector3(0, .80, .60).rotated(Vector3.RIGHT, -.94); m.cyl(H - U * .015, H + U * .015, .125, .115, 16, Color("1d2430"))
		"brush":
			m.cyl(Vector3(0, .08, 0), Vector3(0, -.13, .01), .005, .007, 6, Color("c79a62")); m.cyl(Vector3(0, -.13, .01), Vector3(0, -.17, .012), .009, .002, 6, Color("3f78a8"))
		"rod_p": # the player's: the line is drawn separately, and it bends to the water
			var R := Vector3(0, -.463, -.887); m.cyl(-R * .22, R * .30, .013, .011, 7, Color("2b2622")); m.cyl(R * .30, R * 1.4, .008, .005, 6, Color("19808a")); m.cyl(R * 1.4, R * 2.5, .005, .002, 6, Color("2f4a66")); m.cyl(R * .05 + Vector3(-.035, .035, .05), R * .05 + Vector3(.035, .035, .05), .034, .034, 12, Color("8d97a3")); m.cyl(R * .05 + Vector3(-.075, .035, .05), R * .05 + Vector3(-.035, .035, .05), .006, .006, 6, Color("d9dee2")); m.ball(R * .05 + Vector3(-.08, .02, .05), Vector3.ONE * .013, Color("26282e"), 7, 5)
			for q in [.5, .9, 1.3, 1.7, 2.1, 2.48]: m.cyl(R * q + Vector3(0, .012, -.003), R * q + Vector3(0, .012, .003), .010 - q * .002, .010 - q * .002, 7, Color("d9dee2"))
		"rod":
			var R := Vector3(0, -.463, -.887); m.cyl(-R * .22, R * .30, .013, .011, 7, Color("2b2622")); m.cyl(R * .30, R * 2.5, .008, .002, 6, Color("2f4a66")); m.box(R * .05 + Vector3(0, .02, .05), Vector3(.05, .06, .06), Color("8d97a3")); m.cyl(R * 2.5, R * 2.5 + Vector3(0, -.10, 2.9), .0016, .0016, 3, Color("d9e2ea"))
		"guitar": # built along its own neck, then held across the stomach with the neck up to his left
			var Wd := Color("d2954d"); var Ed := Color("8f5a2c"); var F := Vector3(0, 0, .042); var Dk := Color("3f2d21")
			for q: Array in [[.135, .165], [.035, .118], [-.080, .130]]: var c := Vector3(q[0], 0, 0); m.cyl(c - F, c + F, q[1], q[1], 28, Wd); m.cyl(c - F * .84, c + F * .84, q[1] + .004, q[1] + .004, 28, Ed)
			m.cyl(Vector3(-.035, 0, -.0425), Vector3(-.035, 0, -.0450), .056, .056, 22, Color("5e3d22")); m.cyl(Vector3(-.035, 0, -.0450), Vector3(-.035, 0, -.0465), .044, .044, 22, Color("1f1712")); m.box(Vector3(.150, 0, -.047), Vector3(.022, .120, .012), Color("2b2018"))
			m.box(Vector3(-.345, 0, -.040), Vector3(.51, .046, .022), Dk); m.box(Vector3(-.360, 0, -.0525), Vector3(.44, .048, .005), Color("231913")); for q in 9: m.box(Vector3(-.200 - q * (.052 - q * .0012), 0, -.0555), Vector3(.0025, .046, .0015), Color("c9c4b4"))
			m.box(Vector3(-.655, 0, -.034), Vector3(.13, .072, .018), Dk); for q in 6: m.cyl(Vector3(-.615 - (q % 3) * .038, .036 if q < 3 else -.036, -.034), Vector3(-.615 - (q % 3) * .038, .058 if q < 3 else -.058, -.034), .006, .006, 6, Color("d9d4c4"))
			for q in 6: m.cyl(Vector3(.150, -.020 + q * .008, -.0555), Vector3(-.60, -.017 + q * .0068, -.0580), .0009, .0009, 3, Color("e9e2d0"))
		"baton": m.cyl(Vector3(0, 0, .08), Vector3(0, 0, -.42), .014, .012, 8, Color("15151f"))
		"pint":
			m.cyl(Vector3(0, .0, -.04), Vector3(0, .12, -.04), .032, .040, 10, Color("e0912a"))
			m.cyl(Vector3(0, .12, -.04), Vector3(0, .14, -.04), .040, .041, 10, Color("f7efdc"))
	var mi := MeshInstance3D.new()
	mi.mesh = m.commit(Mats.toon(0.0035)); if k == "guitar": mi.transform = GUITAR
	return mi

static func _pill(w: float, h: float, r: float, at := Vector2.ZERO) -> PackedVector2Array: # a rectangle with round corners
	var o := PackedVector2Array()
	for q in 4:
		for i in 5: var t := PI * .5 * (q + i / 4.0); o.append(at + Vector2([1, -1, -1, 1][q] * (w - r) + cos(t) * r, [1, 1, -1, -1][q] * (h - r) + sin(t) * r))
	return o
static func _face(m: MK, o: PackedVector2Array, z: float, c: Color, front := true) -> void:
	for i in range(1, o.size() - 1):
		var a := Vector3(o[0].x, o[0].y, z); var b := Vector3(o[i].x, o[i].y, z); var d := Vector3(o[i + 1].x, o[i + 1].y, z)
		if front: m.tri(a, b, d, c)
		else: m.tri(a, d, b, c)
static func _band(m: MK, o: PackedVector2Array, z0: float, p: PackedVector2Array, z1: float, c: Color) -> void:
	for i in o.size(): var j := (i + 1) % o.size(); m.quad(Vector3(o[i].x, o[i].y, z0), Vector3(o[j].x, o[j].y, z0), Vector3(p[j].x, p[j].y, z1), Vector3(p[i].x, p[i].y, z1), c)
## x across, y towards the top, z out of the screen.
static func _phone(m: MK, lit: bool) -> void:
	var O := _pill(.0355, .0735, .010); var N := _pill(.0343, .0723, .009); var E := Color("2a3142")
	_band(m, N, -.0044, O, -.0030, E); _band(m, O, -.0030, O, .0030, E); _band(m, O, .0030, N, .0044, E); _face(m, N, -.0044, Color("171b27"), false); _face(m, N, .0044, Color("0b0d14"))
	m.box(Vector3(-.018, .050, -.0056), Vector3(.026, .032, .0026), Color("232a3a"))
	for q: Vector2 in [Vector2(-.0245, .057), Vector2(-.0115, .057), Vector2(-.0245, .043)]: m.cyl(Vector3(q.x, q.y, -.0068), Vector3(q.x, q.y, -.0078), .0048, .0044, 12, Color("0b0d14"))
	if not lit: return
	m.kind = 5; _face(m, _pill(.0322, .0702, .007), .00455, Color("16324a")) # somebody's messages
	for q: Array in [[-.010, .046, .018, .0075, "4fb7c8"], [.012, .024, .015, .0075, "d6eef2"], [-.013, .003, .014, .0075, "4fb7c8"], [.008, -.018, .019, .0075, "d6eef2"], [0.0, -.056, .027, .006, "2a5a72"]]: _face(m, _pill(q[2], q[3], .005, Vector2(q[0], q[1])), .0047, Color(q[4]))
