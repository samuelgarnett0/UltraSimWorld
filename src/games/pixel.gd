class_name Pixel
extends RefCounted
## Five dots by seven: the lettering burned into every cabinet of a certain age. One byte a column, lowest bit at the top.
const G5 := "0000000000|00005f0000|0007000700|147f147f14|242a7f2a12|2313086462|3649552250|0005030000|001c224100|0041221c00|14083e0814|08083e0808|0050300000|0808080808|0060600000|2010080402|3e5149453e|00427f4000|4261514946|2141454b31|1814127f10|2745454539|3c4a494930|0171090503|3649494936|064949291e|0036360000|0056360000|0814224100|1414141414|0041221408|0201510906|324979413e|7e1111117e|7f49494936|3e41414122|7f4141221c|7f49494941|7f09090901|3e4149497a|7f0808087f|00417f4100|2040413f01|7f08142241|7f40404040|7f020c027f|7f0408107f|3e4141413e|7f09090906|3e4151215e|7f09192946|4649494931|01017f0101|3f4040403f|1f2040201f|3f4038403f|6314081463|0708700807|6151494543"
static var sheet: ImageTexture
static func _sheet() -> ImageTexture:
	if sheet: return sheet
	var l := G5.split("|"); var im := Image.create(l.size() * 6, 8, false, Image.FORMAT_RGBA8)
	for i in l.size():
		for x in 5:
			var v := l[i].substr(x * 2, 2).hex_to_int()
			for y in 7: if v >> y & 1: im.set_pixel(i * 6 + x, y, Color.WHITE)
	sheet = ImageTexture.create_from_image(im); return sheet
static func long(s: String, z := 1) -> int: return (s.length() * 6 - 1) * z
static func put(c: Control, s: String, p: Vector2, col := Color.WHITE, z := 1) -> void: ## p is the top left corner
	var t := _sheet(); var x := roundf(p.x)
	for ch in s.to_upper():
		var i := ch.unicode_at(0) - 32; if i > 0 and i < 59: c.draw_texture_rect_region(t, Rect2(x, roundf(p.y), 5 * z, 7 * z), Rect2(i * 6, 0, 5, 7), col)
		x += 6 * z
static func mid(c: Control, s: String, y: float, col := Color.WHITE, z := 1, w := 224.0) -> void: put(c, s, Vector2((w - long(s, z)) * .5, y), col, z)
## Big letters built out of blocks: every dot shaded from the top colour to the bottom one, with an edge and a drop
static func block(c: Control, ch: String, p: Vector2, z: int, a: Color, b: Color, drop: Color) -> void:
	var i := ch.unicode_at(0) - 32; if i <= 0 or i >= 59: return
	var l := G5.split("|")[i]; p = p.round()
	for pass_ in 3:
		for x in 5:
			var v := l.substr(x * 2, 2).hex_to_int()
			for y in 7:
				if not (v >> y & 1): continue
				var q := p + Vector2(x, y) * z
				if pass_ == 0: c.draw_rect(Rect2(q + Vector2(2, 3), Vector2.ONE * z), drop)
				elif pass_ == 1: c.draw_rect(Rect2(q - Vector2.ONE, Vector2.ONE * (z + 2)), Color("05060c"))
				else:
					c.draw_rect(Rect2(q, Vector2.ONE * z), a.lerp(b, y / 6.0)); if y == 0 or not (v >> (y - 1) & 1): c.draw_rect(Rect2(q, Vector2(z, 1)), Color.WHITE)
