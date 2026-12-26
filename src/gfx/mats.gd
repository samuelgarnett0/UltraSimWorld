class_name Mats
extends RefCounted
static var _c := {}

static func shader(n: String) -> Shader:
	return load("res://src/gfx/%s.gdshader" % n)

static func toon(outline := 0.0) -> ShaderMaterial:
	var k := "toon%s" % outline
	if not _c.has(k):
		var m := ShaderMaterial.new()
		m.shader = shader("toon")
		if outline > 0.0: m.next_pass = ink(outline)
		_c[k] = m
	return _c[k]

static func ink(w: float) -> ShaderMaterial:
	var k := "ink%s" % w
	if not _c.has(k):
		var m := ShaderMaterial.new()
		m.shader = shader("outline")
		m.set_shader_parameter("width", w)
		_c[k] = m
	return _c[k]

static func line(w: float) -> ShaderMaterial:
	var k := "line%s" % w
	if not _c.has(k):
		var m := ShaderMaterial.new()
		m.shader = shader("line")
		m.set_shader_parameter("width", w)
		_c[k] = m
	return _c[k]

static func named(n: String) -> ShaderMaterial:
	if not _c.has(n):
		var m := ShaderMaterial.new()
		m.shader = shader(n if n != "street_shop" else "street")
		if n.begins_with("street"): m.set_shader_parameter("signs", load("res://assets/street/%s.png" % ("signs" if n != "street_shop" else "boards")))
		if n in ["facade", "ground", "room"] or n.begins_with("street"): m.set_shader_parameter("surf", load("res://assets/town/surf.png"))
		if n in ["kit", "street_leaf", "street_in"]: m.set_shader_parameter("leaf", load("res://assets/town/leaf.png"))
		_c[n] = m
	return _c[n]
