extends SceneTree
## Football matches with nobody watching. N: how many  SK: skill of each side, a,b
static func squad(q: float, n := 11) -> Array:
	var o := []; for i in n: o.append({nm = "P%d" % i, num = i + 1, pac = q + randf_range(-8, 8), pas = q + randf_range(-8, 8), sho = q + randf_range(-8, 8), dri = q + randf_range(-8, 8), def = q + randf_range(-8, 8), kee = q if i == 0 else 10.0, id = str(i)})
	return o
func _init() -> void:
	var n := int(OS.get_environment("GAMES")) if OS.has_environment("GAMES") else 4; var sk := OS.get_environment("SK").split(",") if OS.has_environment("SK") else PackedStringArray([".6", ".6"]); var q := OS.get_environment("Q").split(",") if OS.has_environment("Q") else PackedStringArray(["70", "70"]); var tot := {}
	for i in n:
		var p := Pitch.new(); p.R.seed = 100 + i; if OS.has_environment("SMALL"): p.small(7)
		p.cup = i % 2 == 1; p.dur = 150.0; p.skill = [float(sk[0]), float(sk[1])]; var F: Array = Pitch.FORM.keys().filter(func(f): return Pitch.FORM[f].size() == p.each - 1); p.team(0, squad(float(q[0]), p.each), F[i % F.size()]); p.team(1, squad(float(q[1]), p.each), F[(i * 3 + 1) % F.size()]); p.start(i % 2); var c := {}; var t0 := Time.get_ticks_usec(); var st := 0; var stuck := 0.0; var wh := ""
		while not p.over and st < 60 * 900:
			p.tick(1.0 / 60.0); st += 1
			for e in p.ev: c[e[0]] = c.get(e[0], 0) + 1; c[e[0] + ":" + str(e[2])] = c.get(e[0] + ":" + str(e[2]), 0) + 1 if e[0] == "dead" else 0
			p.ev.clear(); if is_nan(p.bp.x): print("NAN"); break
		p.rates(); var out := {}; for k in c: if not k.ends_with(":" + "x") and c[k] > 0: out[k] = c[k]
		var pt := 0; var pc := 0; for x in p.all: pt += x.pt; pc += x.pc
		print("LOG ", p.form, " ", p.score, " ", p.stat, " passes ", pc, "/", pt, " has ", p.poss.map(func(v): return int(v)), " kicks ", p.kicked, " ", out, " over ", p.over, " secs ", st / 60, " ms ", snappedf((Time.get_ticks_usec() - t0) / 1000.0 / st, .001), " ", p.pens.get("g", ""))
		for k in ["goals", "shots", "on", "fouls", "corners", "off"]: tot[k] = tot.get(k, 0.0) + {goals = p.score[0] + p.score[1], shots = p.stat[0].sh + p.stat[1].sh, on = p.stat[0].on + p.stat[1].on, fouls = p.stat[0].foul + p.stat[1].foul, corners = p.stat[0].cor + p.stat[1].cor, off = p.stat[0].off + p.stat[1].off}[k] / float(n)
		tot["w%d" % p.winner()] = tot.get("w%d" % p.winner(), 0) + 1
	print("LOG each game ", tot); quit()
