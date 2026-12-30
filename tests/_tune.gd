extends SceneTree
func _init() -> void:
	for k in OS.get_environment("K").split(","):
		var s := Slot.new(k); Slot.tuned[k] = 1.0; var N := int(OS.get_environment("N")); var x := 0.0; var hit := 0; var L := [50.0, 106.0, 224.0, 473.0, 1000.0]; var a := []; var top := 0.0; s.base = 0.0; var bonus := 0
		var t0 := Time.get_ticks_msec(); var all := PackedFloat32Array(); for i in N: var b0 := s.base; var v := s.auto(); all.append(v); x += v; top = maxf(top, v); if v > 0: hit += 1
		print("LOG %s raw %.3f base %.3f hits %.3f top %.0f ms %d" % [k, x / N, s.base / N, float(hit) / N, top, Time.get_ticks_msec() - t0])
		var goal: float = Slot.M[k].back; var T := goal / (x / N); print("LOG tune %.3f" % T)
		var lids := []; for q in L:
			var lo := .5; var hi := 6.0
			for i in 22:
				var md := (lo + hi) * .5; var y := 0.0; for v in all: y += minf(q, v * T * md)
				if y / N < goal: lo = md
				else: hi = md
			lids.append(snappedf(lo, .01))
		print("LOG boost ", lids)
	quit()
