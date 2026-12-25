extends SceneTree
func _process(_d: float) -> bool:
	_scan("res://src"); _scan("res://tools"); _scan("res://tests"); quit(); return true
func _scan(p: String) -> void:
	for f in DirAccess.get_files_at(p):
		if f.ends_with(".gd") and f != "lint.gd":
			var s = ResourceLoader.load(p + "/" + f, "", ResourceLoader.CACHE_MODE_REUSE)
			if s == null or not s.can_instantiate(): print("BAD ", p + "/" + f)
	for d in DirAccess.get_directories_at(p): _scan(p + "/" + d)
