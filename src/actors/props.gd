class_name Props
extends RefCounted
## Small hand-held and world props.

static func held(k: String) -> MeshInstance3D:
	var m := MK.new()
	match k:
		"phone":
			m.box(Vector3(0, 0, -.03), Vector3(.012, .14, .068), Color("15151f"))
			m.kind = 5; m.box(Vector3(-.007, 0, -.03), Vector3(.002, .125, .058), Color("7fd8ff"))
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
			m.cyl(Vector3(0, -.03, -.03), Vector3(0, -.03, -.09), .004, .004, 5, Color("f4f1ea"))
			m.kind = 5; m.cyl(Vector3(0, -.03, -.09), Vector3(0, -.03, -.097), .0045, .003, 5, Color("ff7a2f"))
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
		"detector":
			m.cyl(Vector3(0, .10, .22), Vector3(0, -.06, -.95), .012, .012, 7, Color("2b3038")); m.cyl(Vector3(0, -.075, -.98), Vector3(0, -.050, -.98), .115, .105, 16, Color("1d2430")); m.box(Vector3(0, .055, -.08), Vector3(.075, .05, .12), Color("d9b23a")); m.box(Vector3(0, .13, .22), Vector3(.09, .03, .12), Color("2b3038"))
		"brush":
			m.cyl(Vector3(0, 0, .08), Vector3(0, .01, -.13), .005, .007, 6, Color("c79a62")); m.cyl(Vector3(0, .01, -.13), Vector3(0, .012, -.17), .009, .002, 6, Color("3f78a8"))
		"rod":
			m.cyl(Vector3(0, -.03, .22), Vector3(0, .10, -.25), .013, .011, 7, Color("2b2622")); m.cyl(Vector3(0, .10, -.25), Vector3(0, 1.05, -2.35), .008, .002, 6, Color("2f4a66")); m.box(Vector3(0, -.04, -.03), Vector3(.05, .06, .06), Color("8d97a3")); m.cyl(Vector3(0, 1.05, -2.35), Vector3(0, -1.6, -2.75), .0012, .0012, 3, Color("d9e2ea"))
		"baton": m.cyl(Vector3(0, 0, .08), Vector3(0, 0, -.42), .014, .012, 8, Color("15151f"))
		"pint":
			m.cyl(Vector3(0, .0, -.04), Vector3(0, .12, -.04), .032, .040, 10, Color("e0912a"))
			m.cyl(Vector3(0, .12, -.04), Vector3(0, .14, -.04), .040, .041, 10, Color("f7efdc"))
	var mi := MeshInstance3D.new()
	mi.mesh = m.commit(Mats.toon(0.0035))
	return mi
