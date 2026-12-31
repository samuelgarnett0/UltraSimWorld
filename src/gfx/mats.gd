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

## The same material for things only seen up to this far off (src/gfx/grow.gdshaderinc)
static func upto(m: ShaderMaterial, reach: float, wall := false) -> ShaderMaterial:
	var k := "%d/%d/%s" % [m.get_instance_id(), int(reach), wall]
	if not _c.has(k): var q: ShaderMaterial = m.duplicate(); q.set_shader_parameter("reach", reach); q.set_shader_parameter("flat_", 1.0 if wall else 0.0); _c[k] = q
	return _c[k]
static func named(n: String) -> ShaderMaterial:
	if not _c.has(n):
		var m := ShaderMaterial.new()
		m.shader = shader({"street_shop": "street", "street_shopshut": "street_shut"}.get(n, n)); if n == "street_shopshut": m.set_shader_parameter("shut", 2.0)
		if n.begins_with("street"): m.set_shader_parameter("signs", load("res://assets/street/%s.png" % ("signs" if not n.begins_with("street_shop") else "boards"))); m.set_shader_parameter("foot", 7168.0 / 11264.0 if not n.begins_with("street_shop") else 1.0)
		if n in ["facade", "ground", "room", "soil"] or n.begins_with("street"): m.set_shader_parameter("surf", load("res://assets/town/surf.png"))
		if n in ["kit", "street_leaf", "street_leaf_fade", "street_in"]: m.set_shader_parameter("leaf", load("res://assets/town/leaf.png"))
		_c[n] = m
	return _c[n]
