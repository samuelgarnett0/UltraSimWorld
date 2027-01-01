class_name Crumbs
## If the game shuts itself, this remembers what was going on and what Android said about it, and tells you next time it opens.
## The last few times are kept, newest first, and one where he had simply gone off to do something else never pushes out a real one.
const F := "user://crumb.json"; const L := "user://crashes.json"; const KEEP := 6
static var at := ""; static var said := ""; static var _t := 0.0; static var trail := [] # the last few things that happened
static func drop(what: String) -> void: # called at each big step: cheap, a few times a minute at most
	at = what; trail.append("%s %s" % [G.clock() if G.s else "--", what]); if trail.size() > 7: trail.pop_front()
	_put(what)
static func _put(what: String) -> void:
	_t = 0.0; var w: World = G.world if is_instance_valid(G.world) else null; var p := Vector3.ZERO; if w and is_instance_valid(w.player): p = w.player.global_position
	var f := FileAccess.open(F, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({at = what, trail = trail, day = int(G.s.get("day", 0)) if G.s else 0, h = snappedf(G.h(), .1) if G.s else 0.0, up = int(Time.get_ticks_msec() / 60000.0), x = int(p.x), z = int(p.z), inn = w.in_key if w and w.inside else "", mem = held(), gfx = int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576), n = int(Performance.get_monitor(Performance.OBJECT_COUNT)), nn = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), warm = Pace.me.warm if Pace.me else 0, fps = int(Engine.get_frames_per_second()), v = ProjectSettings.get_setting("application/config/version", "?")}))
## What the whole game is holding, as the phone itself counts it
static func held() -> int:
	var f := FileAccess.open("/proc/self/statm", FileAccess.READ); if f == null: return int(OS.get_static_memory_usage() / 1048576)
	var a := f.get_line().split(" "); return int(a[1].to_int() / 256.0) if a.size() > 1 else 0
static func tick(dt: float) -> void: ## every so often, so that whatever happens the note is never more than a few seconds old
	_t += dt; if _t > 12.0 and at != "": _put(at)
static func away() -> void: ## gone to the background, or the screen is being folded: Android may close it now, and that is only worth mentioning if it says something broke
	_put(at + " (away)")
static func bye() -> void: # left properly
	at = ""; if FileAccess.file_exists(F): DirAccess.remove_absolute(F)
static func wake() -> String: ## once, at the start: what happened last time, or nothing
	if not FileAccess.file_exists(F): return ""
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(F)); bye(); if not d is Dictionary: return ""
	var what: String = str(d.get("at", "?")); var off := what.ends_with("(away)")
	said = "It closed itself while: %s.\nDay %d, %s o'clock, open for %d minutes, at %d, %d%s. Holding %d MB, pictures %d MB, %d things (%d in the scene), warmth %d, %d FPS, version %s." % [what, int(d.get("day", 0)), str(d.get("h", 0)), int(d.get("up", 0)), int(d.get("x", 0)), int(d.get("z", 0)), " inside " + str(d.inn) if str(d.get("inn", "")) != "" else "", int(d.get("mem", 0)), int(d.get("gfx", 0)), int(d.get("n", 0)), int(d.get("nn", 0)), int(d.get("warm", 0)), int(d.get("fps", 0)), d.get("v", "?")]
	if d.get("trail") is Array: said += "\nBefore that: " + "; ".join(d.trail)
	var e := _grumbles(); if e != "": said += "\nThe game's own last complaints: " + e
	why = 0; if not off: _note(said, true) # written down before Android is asked, in case the asking goes wrong
	var more := _android(); if more != "": said += "\n" + more
	if off and not why in [4, 5, 6, 7]: said = ""; return "" # closed while he was doing something else: that is Android's right
	_note(said, off); opening = what.begins_with("opening"); return said
static var why := 0; static var opening := false # it went while a save was being opened
static func list() -> Array: var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(L)) if FileAccess.file_exists(L) else []; return v if v is Array else []
static func _note(t: String, fresh: bool) -> void: ## fresh: a new one at the top. Otherwise the top one now knows more
	var l := list(); if fresh or l.is_empty(): l.push_front(t)
	else: l[0] = t
	l = l.slice(0, KEEP); var f := FileAccess.open(L, FileAccess.WRITE); if f: f.store_string(JSON.stringify(l))
static func _grumbles() -> String: ## the last errors in the log of the time before this one
	var d := DirAccess.open("user://logs"); if d == null: return ""
	var l := Array(d.get_files()).filter(func(n): return n.begins_with("godot2") or n.begins_with("godot-") or n.begins_with("godot_")); if l.is_empty(): return ""
	l.sort(); var f := FileAccess.open("user://logs/" + l[-1], FileAccess.READ); if f == null: return ""
	f.seek(maxi(0, f.get_length() - 16000)); var o := []
	for s in f.get_as_text().split("\n"): if s.contains("ERROR") or s.strip_edges().begins_with("at:"): o.append(s.strip_edges().left(150))
	return " | ".join(o.slice(-6))
const WHY := {1: "closed itself", 2: "stopped by a signal", 3: "phone ran short of memory", 4: "a fault in the game code", 5: "a fault in the engine or graphics", 6: "stopped answering", 7: "failed to start", 9: "used too much of the phone", 10: "closed by you", 11: "phone restarted it", 13: "other"}
static func _android() -> String:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"): return ""
	var ctx: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext(); if ctx == null: return ""
	var am: Variant = ctx.getSystemService("activity"); if am == null: return ""
	var l: Variant = am.getHistoricalProcessExitReasons(ctx.getPackageName(), 0, 3); if l == null or int(l.size()) < 1: return "Android gave no reason."
	var o := ""
	for k in mini(3, int(l.size())):
		var i: Variant = l.get(k); var r := int(i.getReason()); if k == 0: why = r
		o += "%s %s (%d, %d, importance %d, %d MB). %s" % ["Android says:" if k == 0 else "\nThe time before:", WHY.get(r, "unknown"), r, int(i.getStatus()), int(i.getImportance()), int(int(i.getPss()) / 1024.0), str(i.getDescription()).left(200).replace("<null>", "")]
	return o
