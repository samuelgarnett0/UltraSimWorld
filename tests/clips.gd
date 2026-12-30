extends SceneTree
func _init():
	for f in ["h_knight","s_zombie"]:
		var s = load("res://assets/games/m/%s.glb" % f)
		if s: 
			var n = s.instantiate(); for a in n.find_children("*","AnimationPlayer",true,false): print(f, a.get_animation_list())
	quit()
