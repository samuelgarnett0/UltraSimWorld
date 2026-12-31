class_name Toil
extends RefCounted
## How hard the phone is really working: processor time actually spent (not time spent waiting for the screen), and what is being drawn from the battery.
var _main := 0.0; var _all := 0.0; var _bat: Variant = null
static var _clock: Variant = null; static var _proc: Variant = null; static var _asked := false # Android keeps /proc to itself, but will say if asked
static func _java() -> bool:
	if not _asked:
		_asked = true
		if OS.get_name() == "Android" and Engine.has_singleton("JavaClassWrapper"): var j: Object = Engine.get_singleton("JavaClassWrapper"); _clock = j.wrap("android.os.SystemClock"); _proc = j.wrap("android.os.Process")
	return _clock != null and _proc != null
static func _ms(v: Variant) -> float: return float(v) if v is int or v is float else 0.0

func _init() -> void:
	_main = main_ms(); _all = all_ms()
	if OS.get_name() == "Android" and Engine.has_singleton("AndroidRuntime"):
		var ctx: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext(); if ctx: _bat = ctx.getSystemService("batterymanager")
static func _line(p: String) -> String: var f := FileAccess.open(p, FileAccess.READ); return f.get_line() if f else ""
static func _ticks(s: String) -> float:
	var i := s.rfind(") "); if i < 0: return 0.0
	var a := s.substr(i + 2).split(" "); return (float(a[11]) + float(a[12])) * 10.0 if a.size() > 12 else 0.0
## Milliseconds the game's own thread has worked since it started.
static func main_ms() -> float:
	if _java(): return _ms(_clock.currentThreadTimeMillis())
	var s := _line("/proc/thread-self/schedstat").split(" "); return float(s[0]) / 1e6 if s.size() > 1 and float(s[0]) > 0.0 else _ticks(_line("/proc/thread-self/stat"))
## The same for every thread together.
static func all_ms() -> float: return _ms(_proc.getElapsedCpuTime()) if _java() else _ticks(_line("/proc/self/stat"))
## Since the last time this was asked: [main thread, every thread], in milliseconds.
func since() -> Array: var m := main_ms(); var a := all_ms(); var r := [m - _main, a - _all]; _main = m; _all = a; return r
## Milliamps leaving the battery now; 0 if the phone will not say. Some phones answer in microamps and some in milliamps.
func milliamps() -> float:
	if _bat == null: return 0.0
	var v: Variant = _bat.getIntProperty(2); if not (v is int or v is float) or absf(float(v)) > 2.0e9: return 0.0
	var a := absf(float(v)); return a / 1000.0 if a > 20000.0 else a
func charging() -> bool:
	if _bat == null: return false
	var v: Variant = _bat.isCharging(); return v is bool and v
