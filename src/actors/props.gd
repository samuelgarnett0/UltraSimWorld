class_name Props
extends RefCounted
## Small hand-held and world props.

static func held(k: String) -> MeshInstance3D:
	var m := MK.new()
	match k:
		"phone":
			# lies slantwise across the palm, screen outwards; Human.hold() gives it the slant
			m.box(Vector3(-.026, -.022, .0), Vector3(.009, .146, .070), Color("15151f")); m.box(Vector3(-.0205, -.072, -.016), Vector3(.004, .030, .022), Color("2b3038"))
			m.kind = 5; m.box(Vector3(-.0312, -.022, .0), Vector3(.001, .134, .063), Color("7fd8ff"))
		"handset": # the same phone at an ear, screen dark
			m.box(Vector3(-.026, -.022, .0), Vector3(.009, .146, .070), Color("15151f")); m.box(Vector3(-.0205, -.072, -.016), Vector3(.004, .030, .022), Color("2b3038"))
		"bat":
			m.cyl(Vector3(0, 0, .08), Vector3(0, 0, -.16), .016, .016, 8, Color("1a1c2c"))
			m.box(Vector3(0, 0, -.44), Vector3(.038, .10, .56), Color("d8b47a"))
		"crowbar":
			m.cyl(Vector3(0, 0, .1), Vector3(0, 0, -.45), .012, .012, 6, Color("b3202f"))
			m.cyl(Vector3(0, 0, -.45), Vector3(0, .07, -.52), .012, .008, 6, Color("b3202f"))
		"knife":
			m.cyl(Vector3(0, 0, .06), Vector3(0, 0, -.05), .012, .012, 6, Color("15151f"))
			m.kind = 3; m.box(Vector3(0, .004, -.13), Vector3(.005, .030, .16), Color("cfd6e4"), Vector2(1, .85))
		"pistol":
			m.box(Vector3(0, .035, -.07), Vector3(.026, .036, .18), Color("23252f"))
			m.box(Vector3(0, -.02, .0), Vector3(.024, .09, .042), Color("15151f"))
		"cig":
			# between the first two fingers, sticking out past the back of the hand
			m.cyl(Vector3(-.036, -.018, -.008), Vector3(-.018, -.027, -.008), .0042, .0042, 7, Color("d9a35c")); m.cyl(Vector3(-.018, -.027, -.008), Vector3(.034, -.054, -.008), .0042, .0042, 7, Color("f4f1ea"))
			m.kind = 5; m.cyl(Vector3(.034, -.054, -.008), Vector3(.039, -.0566, -.008), .0044, .003, 7, Color("ff7a2f"))
		"book":
			m.box(Vector3(-.02, -.02, -.08), Vector3(.03, .20, .15), Color("3f63c9"))
			m.box(Vector3(-.02, -.02, -.083), Vector3(.022, .19, .15), Color("f4f1ea"))
		"bag":
			m.box(Vector3(0, -.24, 0), Vector3(.10, .28, .22), Color("ff8a3c"), Vector2(.8, .9))
		"spade":
			m.cyl(Vector3(0, .05, .28), Vector3(0, -.05, -.62), .014, .014, 7, Color("b98a55")); m.cyl(Vector3(-.055, .055, .30), Vector3(.055, .055, .30), .012, .012, 6, Color("2b3038")); m.kind = 3; m.box(Vector3(0, -.068, -.76), Vector3(.165, .012, .27), Color("8d97a3"), Vector2(1, .8))
		"axe":
			m.cyl(Vector3(0, .05, .1), Vector3(0, 0, -.58), .015, .013, 7, Color("c79a62")); m.kind = 3; m.box(Vector3(0, -.05, -.55), Vector3(.022, .15, .075), Color("8d97a3"), Vector2(1, .8))
		"can":
			m.cyl(Vector3(0, -.30, -.02), Vector3(0, -.09, -.02), .085, .080, 12, Color("4f8a6a")); m.cyl(Vector3(0, -.26, -.08), Vector3(0, -.07, -.33), .016, .012, 7, Color("4f8a6a")); m.cyl(Vector3(0, -.075, -.32), Vector3(0, -.055, -.37), .036, .040, 10, Color("d8d4c6")); m.cyl(Vector3(0, -.10, .06), Vector3(0, 0, .02), .008, .008, 6, Color("3d6b52")); m.cyl(Vector3(0, 0, .02), Vector3(0, -.01, -.07), .008, .008, 6, Color("3d6b52"))
		"crate":
			m.box(Vector3(-.27, .02, -.14), Vector3(.42, .24, .30), Color("b58a58")); m.box(Vector3(-.27, .145, -.14), Vector3(.44, .02, .32), Color("9c7446"))
		"detector": # the arm is bent, so the pole runs down and away from the hand
			var D := Vector3(0, -.956, .29); m.cyl(-D * .30, D * 1.02, .012, .012, 7, Color("2b3038")); m.box(-D * .30, Vector3(.09, .10, .04), Color("2b3038")); m.box(-D * .06, Vector3(.070, .13, .055), Color("d9b23a")); var H := D * 1.05; var U := Vector3(0, .80, .60).rotated(Vector3.RIGHT, -.94); m.cyl(H - U * .015, H + U * .015, .125, .115, 16, Color("1d2430"))
		"brush":
			m.cyl(Vector3(0, .08, 0), Vector3(0, -.13, .01), .005, .007, 6, Color("c79a62")); m.cyl(Vector3(0, -.13, .01), Vector3(0, -.17, .012), .009, .002, 6, Color("3f78a8"))
		"rod":
			var R := Vector3(0, -.87, -.50); m.cyl(-R * .22, R * .30, .013, .011, 7, Color("2b2622")); m.cyl(R * .30, R * 2.5, .008, .002, 6, Color("2f4a66")); m.box(R * .05 + Vector3(0, .02, .05), Vector3(.05, .06, .06), Color("8d97a3")); m.cyl(R * 2.5, R * 2.5 + Vector3(0, -.10, 2.9), .0016, .0016, 3, Color("d9e2ea"))
		"guitar": # across the stomach, neck to the player's left
			var B := Vector3(.10, .02, -.185); var Wd := Color("d2954d"); var Ed := Color("8f5a2c"); var F := Vector3(0, 0, .044)
			for q: Array in [[.115, .172], [.02, .118], [-.105, .134]]: m.cyl(B + Vector3(q[0], 0, 0) - F, B + Vector3(q[0], 0, 0) + F, q[1], q[1], 26, Wd); m.cyl(B + Vector3(q[0], 0, 0) - F * .82, B + Vector3(q[0], 0, 0) + F * .82, q[1] + .004, q[1] + .004, 26, Ed)
			m.cyl(B + Vector3(-.035, 0, -.0445), B + Vector3(-.035, 0, -.0475), .062, .062, 20, Color("5e3d22")); m.cyl(B + Vector3(-.035, 0, -.0475), B + Vector3(-.035, 0, -.0490), .048, .048, 20, Color("1f1712")); m.box(B + Vector3(.145, 0, -.050), Vector3(.022, .13, .012), Color("2b2018"))
			for q in 6: m.cyl(B + Vector3(.145, -.022 + q * .009, -.058), B + Vector3(-.62, .088 + q * .006, -.050), .0011, .0011, 3, Color("e9e2d0"))
			m.box(B + Vector3(-.42, .075, -.030), Vector3(.52, .045, .028), Color("4a3526")); m.box(B + Vector3(-.72, .125, -.026), Vector3(.13, .07, .022), Color("2b2018")); m.cyl(B + Vector3(.18, .12, .04), Vector3(.16, .40, .02), .010, .010, 5, Color("2b3038")); m.cyl(B + Vector3(-.12, .10, .04), Vector3(-.12, .38, .06), .010, .010, 5, Color("2b3038"))
		"baton": m.cyl(Vector3(0, 0, .08), Vector3(0, 0, -.42), .014, .012, 8, Color("15151f"))
		"pint":
			m.cyl(Vector3(0, .0, -.04), Vector3(0, .12, -.04), .032, .040, 10, Color("e0912a"))
			m.cyl(Vector3(0, .12, -.04), Vector3(0, .14, -.04), .040, .041, 10, Color("f7efdc"))
	var mi := MeshInstance3D.new()
	mi.mesh = m.commit(Mats.toon(0.0035))
	return mi
