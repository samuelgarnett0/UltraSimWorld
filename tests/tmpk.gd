extends Node
func _ready() -> void:
	Land.open(); var d := Land._packed(); var n := {}
	for k in d.cells:
		var e := Land._open(k)
		for nm in e.kit: n[nm] = int(n.get(nm, 0)) + e.kit[nm].size() / 16
	for q in n: printraw(q, " ", n[q], "  ")
	get_tree().quit()
