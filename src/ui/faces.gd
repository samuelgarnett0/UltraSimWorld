class_name Faces
extends Node
## Little head-and-shoulders pictures of people, taken once each in a tiny studio and kept. Ask with of(); it returns null until the picture is ready.
static var got := {}; static var q := []; static var me: Faces; static var busy := false
const PX := 320
static func of(look: Dictionary, mood := "") -> Texture2D:
	var k := str(hash(look), mood); if got.has(k): return got[k]
	if DisplayServer.get_name() == "headless": return null
	got[k] = null; q.append([k, look, mood]); if me == null or not is_instance_valid(me): me = Faces.new(); UI.add_child(me); me._go()
	return null
func _go() -> void:
	while true:
		if q.is_empty(): busy = false; await get_tree().process_frame; continue
		busy = true; var j: Array = q.pop_front(); if got.size() > 90: for k in got.keys().slice(0, 30): got.erase(k)
		var st := UI.Stage.new(j[1]); st.vp.size = Vector2i(PX, PX); st.visible = false; add_child(st); st.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var s: float = st.h.scale.y; st.cam.fov = 17.5; st.cam.look_at_from_position(Vector3(-.40, 1.58 * s, -1.22), Vector3(0, 1.555 * s, 0)); if j[2] != "": st.h.express(j[2])
		for i in 5: await get_tree().process_frame
		var im := st.vp.get_texture().get_image(); if im: im.generate_mipmaps(); got[j[0]] = ImageTexture.create_from_image(im)
		st.queue_free(); await get_tree().process_frame
## Draws one in a circle, or their initials until it is ready
static func disc(ci: CanvasItem, p: Vector2, r: float, look: Dictionary, nm: String, col: Color, a := 1.0, mood := "") -> void:
	ci.draw_circle(p, r + 4.0, Color(col, maxf(a, .4)), true, -1, true); ci.draw_circle(p, r, UI.INK.lerp(col, .28), true, -1, true); var t: Texture2D = of(look, mood) if not look.is_empty() else null
	if t:
		var pt := PackedVector2Array(); var uv := PackedVector2Array(); for i in 40: var d := Vector2.from_angle(TAU * i / 40.0); pt.append(p + d * r); uv.append(Vector2(.5, .5) + d * .5)
		ci.draw_colored_polygon(pt, Color(1, 1, 1, a), uv, t); ci.draw_arc(p, r + 1.5, 0, TAU, 48, Color(col, maxf(a, .4)), 4.0, true); return
	var ini := ""; for w in nm.split(" ").slice(0, 2): ini += w.left(1)
	ci.draw_string(UI.F_TITLE, p + Vector2(-r, r * .36), ini, HORIZONTAL_ALIGNMENT_CENTER, r * 2, int(r * .95), Color(UI.PAPER, .3 + a * .7))
