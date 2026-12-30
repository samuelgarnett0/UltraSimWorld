extends Node
## Pictures of the fruit machines with no town loaded. KEY=game:state,game:state  SUF= : shots/slot_0.png ...
func _ready() -> void:
	for i in 3: await get_tree().process_frame
	G.s.cash = 1240.0; G.s.dirty = 300.0; var i := 0
	for k in OS.get_environment("KEY").split(","):
		RenderingServer.render_loop_enabled = false; var f := await one(k); RenderingServer.render_loop_enabled = true; for j in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://shots/slot%s_%d.jpg" % [OS.get_environment("SUF"), i], .92); print("LOG ", k); UI._close(f); i += 1
	get_tree().quit()
func one(key: String) -> Fruity: # stood at a fruit machine. KEY=game[+game]|state : idle, spin, win, held, ladder, board, hilo, wheel, tins, offer, lobby, info, free
	var q := key.split(":"); var l := Array(q[0].split("+")); var f := Fruity.new(); f.list = l; UI._open(f); f._setup(); for i in 4: await get_tree().process_frame
	f.lobby = q.size() > 1 and q[1] == "lobby"; f.s.R.seed = 5; f.credit = 12.4; f._lights(); var st: String = q[1] if q.size() > 1 else "idle"
	match st:
		"spin": f.go(); for i in 26: await get_tree().process_frame
		"win":
			if f.s.m.kind == "vid":
				var g := f.s.fresh(); while f._tot(f.s.wins(g)) < 3.0: g = f.s.fresh()
				f.grid = g; f._show(f.s.wins(g), 1.0, 90.0); for i in 24: await get_tree().process_frame
			else: f.s.stop = [f.s.m.strip[0].find("cherry"), f.s.m.strip[1].find("cherry"), f.s.m.strip[2].find("cherry")]; f.dpos = f.s.stop.map(func(v): return float(v)); f._won_awp(20); f._lights()
		"held": f.can_hold = true; f.held[1] = true; f.msg = "HOLD ANY"; f._lights()
		"hilo", "ladder": f._won_awp(8); f._gamble(); f._lights()
		"board": f.mode = "board"; f.pot = 7.5; f.spot = 3; f.msg = "HER PURSE. DOUBLE!"; f._lights()
		"wheel": f.mode = "wheel"; f.wheel_a = .4
		"tins", "offer":
			f._tin_go(); f.mine = 6; f.open_ = [0, 3, 9, 12, 14]; f.pickn = 4; f.msg = "NOW OPEN 4"; if st == "offer": f.offer = 1.35; f.msg = "THE HAT OFFERS"; f._lights()
		"info": f.info = true
		"free": f.fs = {left = 6, all = 10, mult = 2, sk = 0, stuck = {Vector2i(1, 0): true, Vector2i(3, 2): true}, on = true, carry = 0}; for v in f.fs.stuck: f.grid[v.x][v.y] = "gullboss" if f.id == "gull" else f.grid[v.x][v.y]
	for i in 12: await get_tree().process_frame
	return f
