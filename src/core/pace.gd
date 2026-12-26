class_name Pace
extends Node
## Keeps the picture moving smoothly. The town is always drawn at the sharpest size this phone can manage without dropping frames:
## it starts from a sensible cap, gives ground quickly when frames run late and takes it back slowly when there is room to spare.
const CAP := [0.95e6, 1.6e6, 2.5e6]                  # the most dots the 3D picture is drawn with, by graphics setting
const STEPS := [1.0, .88, .77, .67, .58, .50]        # and the notches below that
static var me: Pace
var notch := 0; var worst := 0; var stable := 0.0; var bad := 0.0; var hold := 0.0; var ms := 16.7; var gpu := 0.0; var cpu := 0.0; var again := 6.0
var _n := 0; var _t := 0.0; var _g := 0.0; var _c := 0.0; var _rid: RID; var label: Label; var size0 := Vector2i.ZERO

func _ready() -> void:
	me = self; process_mode = Node.PROCESS_MODE_ALWAYS; _rid = get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(_rid, true)
	get_tree().root.size_changed.connect(fit); fit()
static func target() -> float: return 1000.0 / float(G.settings.get("fps", 60))

## Works out the drawing size again: after folding, unfolding, or a change of settings.
func fit() -> void:
	var q: int = G.settings.quality; var v := get_viewport(); var s := Vector2(DisplayServer.window_get_size()); if s.x < 8 or s.y < 8: return
	var sc := minf(1.0, sqrt(float(CAP[q]) / (s.x * s.y))) * float(STEPS[notch])
	sc = clampf(snappedf(sc, .01), .30, 1.0); if absf(v.scaling_3d_scale - sc) > .004: v.scaling_3d_scale = sc
	if DisplayServer.get_name() != "headless": Engine.max_fps = int(G.settings.get("fps", 60))
	if Vector2i(s) != size0: size0 = Vector2i(s); hold = 2.0; stable = 0.0; bad = 0.0

func fresh() -> void: notch = 0; again = 6.0; hold = 2.0; stable = 0.0; bad = 0.0; fit()

func _process(d: float) -> void:
	d /= maxf(Engine.time_scale, .001); _n += 1; _t += d; _g += RenderingServer.viewport_get_measured_render_time_gpu(_rid); _c += RenderingServer.viewport_get_measured_render_time_cpu(_rid) + RenderingServer.get_frame_setup_time_cpu() + Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	if _t < .5: return
	ms = _t / _n * 1000.0; gpu = _g / _n; cpu = _c / _n; _n = 0; _t = 0.0; _g = 0.0; _c = 0.0
	if label: label.text = "%d FPS   %.1f ms   picture %.1f   game %.1f   %d%%" % [roundi(1000.0 / ms), ms, gpu, cpu, roundi(get_viewport().scaling_3d_scale * 100)]
	if hold > 0.0: hold -= .5; return
	if G.world == null or not G.world.live or UI.depth > 0 or DisplayServer.get_name() == "headless": return
	var want := target(); var late := ms > want * 1.10; var drawing := gpu > want * .80 if gpu > .5 else cpu < ms * .75 # is it the picture that is slow, or the sums?
	if late and drawing: bad += .5; stable = 0.0
	else: bad = maxf(0.0, bad - .25); stable = stable + .5 if not late else 0.0
	if bad >= 1.0 and notch < STEPS.size() - 1:
		if stable < again and worst == notch: again = minf(again * 2.0, 120.0) # it did not hold last time either, so wait longer before trying again
		notch += 2 if gpu > want * 1.5 and notch < STEPS.size() - 2 else 1; worst = notch - 1; bad = 0.0; hold = 1.0; fit()
	elif stable >= again and notch > 0 and (gpu < want * .62 if gpu > .5 else true): notch -= 1; stable = 0.0; hold = 1.0; fit()

func show_rate(on: bool) -> void:
	if on and label == null:
		var l := CanvasLayer.new(); l.layer = 120; add_child(l); label = Label.new(); l.add_child(label); label.position = Vector2(14, 4); label.add_theme_font_size_override("font_size", 15); label.add_theme_color_override("font_outline_color", Color.BLACK); label.add_theme_constant_override("outline_size", 5)
	elif not on and label: label.get_parent().queue_free(); label = null
