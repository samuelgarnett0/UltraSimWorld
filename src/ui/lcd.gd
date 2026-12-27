class_name Lcd
extends RefCounted
## Blocky letters for the brick phone: five dots across, seven down, one dot between.
const LET := "!\"#%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ^_abcdefghijklmnopqrstuvwxyz|~£é"
const DOTS := "040404040400040a0a0a000000000a0a1f0a1f0a0a191902040813130c12140815120d0404080000000002040808080402080402020204080004150e1504000004041f040400000000000404080000001f00000000000000000c0c010102040810100e11131519110e040c040404040e0e11010204081f1f02040201110e02060a121f02021f101e0101110e0608101e11110e1f0102040808080e11110e11110e0e11110f01020c000c0c000c0c00000404000404080204081008040200001f001f0000080402010204080e1101020400041f1f1f1f1f1f1f0e11111f1111111e11111e11111e0e11101010110e1e11111111111e1f10101e10101f1f10101e1010100e11101711110e1111111f1111110e04040404040e0702020202120c111214181412111010101010101f111b1515111111111915151311110e11111111110e1e11111e1010100e11111115120d1e11111e1412110f10100e01011e1f0404040404041111111111110e11111111110a0411111115151b1111110a040a111111110a040404041f01020408101f040e1f000000000000000000001f00000e010f110f10101e1111111e00000f1010100f01010f1111110f00000e111f100e0609081c080808000f11110f010e1010161911111104000c0404040e0200060202120c101012141814120c04040404040e00001a151515110000161911111100000e1111110e001e11111e1010000f11110f01010000161910101000000f100e011e08081c080809060000111111130d00001111110a040000111115150a0000110a040a11001111110f010e00001f0204081f040404040404040000001f0e04000609081c08081f02040e111f100e"
static var tex: ImageTexture; static var at := {}
static func _make() -> void:
	var im := Image.create(LET.length() * 6, 8, false, Image.FORMAT_LA8); im.fill(Color(1, 1, 1, 0))
	for i in LET.length():
		at[LET[i]] = i
		for y in 7:
			var r := DOTS.substr((i * 7 + y) * 2, 2).hex_to_int()
			for x in 5: if r & (16 >> x): im.set_pixel(i * 6 + x, y, Color.WHITE)
	tex = ImageTexture.create_from_image(im)
static func put(ci: CanvasItem, p: Vector2, s: String, k: float, col: Color) -> void: ## p is the top left, k the size of one dot
	if tex == null: _make()
	ci.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; s = s.replace("’", "'").replace("–", "-").replace("·", "-")
	for i in s.length():
		var g: int = at.get(s[i], -1)
		if g >= 0: ci.draw_texture_rect_region(tex, Rect2(p + Vector2(i * 6 * k, 0), Vector2(5, 7) * k), Rect2(g * 6, 0, 5, 7), col)
static func fit(s: String, n: int) -> String: return s if s.length() <= n else s.substr(0, n - 1) + "."
static func wrap(s: String, n: int) -> PackedStringArray: ## broken at spaces into lines of n letters
	var o := PackedStringArray()
	for para in s.split("\n"):
		var l := ""
		for w in para.split(" ", false):
			if w.length() > n and l != "": o.append(l); l = ""
			while w.length() > n: o.append(w.substr(0, n)); w = w.substr(n)
			if l.length() + w.length() + 1 > n and l != "": o.append(l); l = w
			else: l = w if l == "" else l + " " + w
		o.append(l)
	return o
