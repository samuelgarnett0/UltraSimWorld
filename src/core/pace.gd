class_name Pace
extends Node
## Keeps the picture sharp, the movement smooth and the phone cool, in that order of what is given up last.
##  - the town is drawn at the screen's own resolution. If the phone cannot keep up, first go things nobody looks at (how far off
##    shadows reach, how fine distant models are), then a little size, and never below FLOOR: past that it draws fewer pictures instead;
##  - it draws fewer pictures a second when nobody would notice: a menu that has settled, the title, or the phone lying untouched;
##  - it asks Android how close the phone is to getting hot and eases off early, a step at a time, then comes back when it has cooled.
## Behind a menu that covers the screen the town is not drawn at all, and the people in it hold still.
const CAP := [1.15e6, 2.6e6, 4.6e6]                   # the most dots the 3D picture is drawn with, by graphics setting (the Fold's inner screen has 4.3 million)
const FLOOR := [.42, .60, .80]                       # never drawn smaller than this much of the screen, each way
const WARM := [[1.0, 120], [1.0, 60], [.86, 45], [.72, 30]] # by how warm the phone is: size of the picture, most pictures a second
const EASE := [[1.0, 1.0], [.72, 1.6], [.50, 2.2]]   # what goes first: how far shadows reach, how many dots a distant model may stray
const SHED := [[0, 1.0], [0, 1.0], [1, .85], [2, .70]]  # and by the same: the least of EASE, and how many of the people and cars stay out
const FPS := [30, 40, 60]                            # what each setting starts you on; 40 sits evenly on a 120 Hz screen
const BUSY := [.50, .75, 1.0]                        # how many people and cars are about
static var me: Pace
static func busy() -> float: return BUSY[int(G.settings.quality)] * (float(SHED[me.warm][1]) if me and not me.trial else 1.0)
var trim := 0         # how far along EASE
var size := 1.0       # of the picture, each way, on top of the cap
var slow := false     # as small as allowed and still late: fewer pictures
var worst := 0.0; var stable := 0.0; var bad := 0.0; var hold := 0.0; var ms := 16.7; var gpu := 0.0; var cpu := 0.0; var again := 6.0
var still := 0.0      # seconds since the screen was last touched
var trial := false     # the phone test is running: leave everything alone
var covered := false  # a menu hides the town
var warm := 0         # 0 cool .. 3 hot
var room := 0.0       # Android's own figure: 1.0 is where the phone starts slowing itself down
var cores := 0.0; var toil := Toil.new()
var _n := 0; var _t := 0.0; var _g := 0.0; var _rid: RID; var label: Label; var size0 := Vector2i.ZERO; var _pm: Variant = null; var _ask := 4.0; var _cool := 0.0; var _fps := 0

func _ready() -> void:
	me = self; process_mode = Node.PROCESS_MODE_ALWAYS; _rid = get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(_rid, true)
	get_tree().root.size_changed.connect(fit); fit()
	if OS.get_name() == "Android" and Engine.has_singleton("AndroidRuntime"):
		var ctx: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext(); if ctx: _pm = ctx.getSystemService("power")
func _exit_tree() -> void:
	if covered: get_viewport().disable_3d = false
	if me == self: me = null
static func target() -> float: return 1000.0 / maxf(1.0, float(me._fps if me and me._fps > 0 else int(G.settings.get("fps", 60))))

## Works out the drawing size again: after folding, unfolding, or a change of settings.
func fit() -> void:
	var e := maxi(trim, int(SHED[warm][0])) if not trial else trim
	var q: int = G.settings.quality; var v := get_viewport(); var s := Vector2(DisplayServer.window_get_size()); if s.x < 8 or s.y < 8: return
	var sc := clampf(snappedf(maxf(minf(1.0, sqrt(float(CAP[q]) / (s.x * s.y))) * float(WARM[warm][0]) * size, FLOOR[q]), .01), .30, 1.0)
	if absf(v.scaling_3d_scale - sc) > .004: v.scaling_3d_scale = sc
	v.mesh_lod_threshold = 1.4 * float(EASE[e][1]) / sc # models may stray by a dot and a bit of the picture as drawn, not of the screen
	if G.world and G.world.dn and G.world.dn.sun: G.world.dn.sun.directional_shadow_max_distance = float([24.0, 44.0, 72.0][q]) * float(EASE[e][0])
	if Vector2i(s) != size0: size0 = Vector2i(s); hold = 2.0; stable = 0.0; bad = 0.0; still = 0.0

func fresh() -> void: trim = 0; size = 1.0; slow = false; worst = 0.0; again = 6.0; hold = 2.0; stable = 0.0; bad = 0.0; fit()

func _input(e: InputEvent) -> void: if not e is InputEventMouseMotion: still = 0.0

## How many pictures a second are worth drawing right now.
func rate() -> int:
	var f := mini(int(G.settings.get("fps", 60)), int(WARM[warm][1]) if G.settings.get("cool", true) else 120); var w: World = G.world; if slow: f = mini(f, 40)
	if Vg.on: return mini(f, 60)
	if UI.depth > 0 or w == null or not w.live:
		if UI.depth > 0 and UI.menus.get_child_count() > 0 and UI.menus.get_child(-1).has_meta("film"): return mini(f, 60)
		return mini(f, 60) if still < 1.6 or (UI.depth == 0 and not (Main.me and Main.me.title_on)) else (30 if covered or UI.depth == 0 else mini(f, 40)) # a menu that has finished sliding in, somebody talking, the title
	var p := UI.pad; if p.stick_id >= 0 or p.look_id >= 0 or p.move != Vector2.ZERO or not p.held.is_empty() or w.busyact or G.stars() > 0 or (w.player.car and absf(w.player.car.speed) > .5): still = minf(still, 1.0)
	return f if still < 8.0 else mini(f, 30)

func _hidden() -> bool:
	if UI.depth <= 0: return false
	for n in UI.menus.get_children():
		if n.is_queued_for_deletion(): continue
		if n.has_meta("covers"): return true
		for c in n.get_children(): if c is UI.Backdrop and c.solid(): return true
	return false

func _process(d: float) -> void:
	d /= maxf(Engine.time_scale, .001); still += d; var hid := _hidden()
	if hid != covered: covered = hid; get_viewport().disable_3d = hid; hold = maxf(hold, 1.0); if G.world: G.world.hush(hid)
	if trial: return
	var f := rate(); if f != _fps: _fps = f; hold = maxf(hold, 1.0); if DisplayServer.get_name() != "headless": Engine.max_fps = f
	_ask -= d; if _ask <= 0.0: _ask = 10.0; _feel()
	_n += 1; _t += d; _g += RenderingServer.viewport_get_measured_render_time_gpu(_rid)
	if _t < .5: return
	ms = _t / _n * 1000.0; gpu = _g / _n; var w := toil.since(); cpu = w[0] / _n; cores = w[1] / _n; _n = 0; _t = 0.0; _g = 0.0
	if label: label.text = "%d FPS of %d   picture %.1f ms   game %.1f ms   all cores %.1f ms   %d%%%s" % [roundi(1000.0 / ms), _fps, gpu, cpu, cores, roundi(get_viewport().scaling_3d_scale * 100), "" if _pm == null else "   heat %d (%.2f)   %d mA" % [warm, room, roundi(toil.milliamps())]]
	if hold > 0.0: hold -= .5; return
	if G.world == null or not G.world.live or UI.depth > 0 or DisplayServer.get_name() == "headless": return
	judge(ms, gpu, cpu, target())

## Half a second has gone by: is the picture late, or is there room to spare?
func judge(ms: float, gpu: float, cpu: float, want: float) -> void:
	var late := ms > want * 1.10; var drawing := gpu > want * .80 if gpu > .5 else cpu < ms * .75 # is it the picture that is slow, or the sums?
	var q: int = G.settings.quality; var load := gpu / want if gpu > .5 else (ms / want if late else .55) # how much of the time a picture may take is used up
	if late and drawing: bad += .5; stable = 0.0
	else: bad = maxf(0.0, bad - .25); stable = stable + .5 if not late else 0.0
	if bad >= 1.0:
		var before := level(); if stable == 0.0 and worst > 0.0 and before >= worst - .01: again = minf(again * 2.0, 120.0) # it did not hold last time either, so wait longer before trying again
		worst = before; bad = 0.0; hold = 1.0
		if trim < EASE.size() - 1: trim += 1
		elif size > FLOOR[q] + .005 and get_viewport().scaling_3d_scale > FLOOR[q] + .005: size = clampf(size * clampf(sqrt(.82 / load), .80, .95), FLOOR[q], 1.0)
		elif not slow and want < 24.0: slow = true
		else: return
		fit()
	elif stable >= again and load < .60 and level() < 3.0:
		stable = 0.0; hold = 1.0
		if slow: slow = false
		elif size < 1.0: size = minf(1.0, size * clampf(sqrt(.74 / load), 1.02, 1.12))
		else: trim -= 1
		fit()
func level() -> float: return size + float(EASE.size() - 1 - trim) + (0.0 if not slow else -1.0) # 3 is everything

## Every ten seconds, how warm is it? Up a step at once, down a step only after a cool minute.
func _feel() -> void:
	if _pm == null or not G.settings.get("cool", true): set_warm(0); return
	var a: Variant = _pm.getThermalHeadroom(10); var b: Variant = _pm.getCurrentThermalStatus(); room = float(a) if a is float and is_finite(a) else 0.0
	feel(room, int(b) if b is int else 0)
func feel(r: float, status: int) -> void:
	var now := 3 if r > .92 or status >= 2 else (2 if r > .82 or status >= 1 else (1 if r > .70 else 0))
	if now >= warm: _cool = 0.0; set_warm(now)
	else: _cool += 10.0; if _cool >= 60.0: _cool = 0.0; set_warm(warm - 1)
func set_warm(k: int) -> void: if k != warm: warm = k; fit()

func show_rate(on: bool) -> void:
	if on and label == null:
		var l := CanvasLayer.new(); l.layer = 120; add_child(l); label = Label.new(); l.add_child(label); label.position = Vector2(14, 4); label.add_theme_font_size_override("font_size", 15); label.add_theme_color_override("font_outline_color", Color.BLACK); label.add_theme_constant_override("outline_size", 5)
	elif not on and label: label.get_parent().queue_free(); label = null
