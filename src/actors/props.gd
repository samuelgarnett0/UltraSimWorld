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
		"baton": m.cyl(Vector3(0, 0, .08), Vector3(0, 0, -.42), .014, .012, 8, Color("15151f"))
		"pint":
			m.cyl(Vector3(0, .0, -.04), Vector3(0, .12, -.04), .032, .040, 10, Color("e0912a"))
			m.cyl(Vector3(0, .12, -.04), Vector3(0, .14, -.04), .040, .041, 10, Color("f7efdc"))
	var mi := MeshInstance3D.new()
	mi.mesh = m.commit(Mats.toon(0.0035))
	return mi
