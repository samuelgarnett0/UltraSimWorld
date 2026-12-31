class_name Crumbs
## If the game shuts itself, this remembers what was going on and what Android said about it, and tells you next time it opens.
const F := "user://crumb.json"
static var at := ""; static var said := ""
static func drop(what: String) -> void: # called at each big step: cheap, a few times a minute at most
	at = what; var f := FileAccess.open(F, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({at = what, day = int(G.s.get("day", 0)) if G.s else 0, h = snappedf(G.h(), .1) if G.s else 0.0, mem = int(OS.get_static_memory_usage() / 1048576), gfx = int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576), warm = Pace.me.warm if Pace.me else 0, v = ProjectSettings.get_setting("application/config/version", "")}))
static func away() -> void: ## gone to the background, or the screen is being folded: Android may close it now, and that is only worth mentioning if it says something broke
	var was := at; drop(was + " (away)"); at = was
static func bye() -> void: # left properly
	at = ""; if FileAccess.file_exists(F): DirAccess.remove_absolute(F)
static func wake() -> String: ## once, at the start: what happened last time, or nothing
	if not FileAccess.file_exists(F): return ""
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(F)); bye(); if not d is Dictionary: return ""
	var what: String = str(d.get("at", "?")); said = "It closed itself while: %s.\nDay %d, %s o'clock. Memory %d MB, pictures %d MB, warmth %d, version %s." % [what, int(d.get("day", 0)), str(d.get("h", 0)), int(d.get("mem", 0)), int(d.get("gfx", 0)), int(d.get("warm", 0)), d.get("v", "?")]
	why = 0; _note(said) # written down before Android is asked, in case the asking goes wrong
	var more := _android(); if more != "": said += "\n" + more; _note(said)
	if what.ends_with("(away)") and not why in [4, 5, 6, 7]: said = ""; return "" # closed while he was doing something else: that is Android's right
	opening = what.begins_with("opening"); return said
static var why := 0; static var opening := false # it went while a save was being opened
static func _note(t: String) -> void: var f := FileAccess.open("user://lastcrash.txt", FileAccess.WRITE); if f: f.store_string(t)
const WHY := {1: "closed itself", 2: "stopped by a signal", 3: "phone ran short of memory", 4: "a fault in the game code", 5: "a fault in the engine or graphics", 6: "stopped answering", 7: "failed to start", 9: "used too much of the phone", 10: "closed by you", 11: "phone restarted it", 13: "other"}
static func _android() -> String:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"): return ""
	var ctx: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext(); if ctx == null: return ""
	var am: Variant = ctx.getSystemService("activity"); if am == null: return ""
	var l: Variant = am.getHistoricalProcessExitReasons(ctx.getPackageName(), 0, 1); if l == null or int(l.size()) < 1: return "Android gave no reason."
	var i: Variant = l.get(0); var r := int(i.getReason()); why = r; return "Android says: %s (%d, %d). %s" % [WHY.get(r, "unknown"), r, int(i.getStatus()), str(i.getDescription()).left(160)]
