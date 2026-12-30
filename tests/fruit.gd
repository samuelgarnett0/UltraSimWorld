extends Node
## Pictures of the fruit machines with no town loaded. KEY=game:state,game:state  SUF= : shots/slot_0.png ...
func _ready() -> void:
	for i in 3: await get_tree().process_frame
	G.s.cash = 1240.0; G.s.dirty = 300.0; var i := 0
	for k in OS.get_environment("KEY").split(","):
		RenderingServer.render_loop_enabled = false; var f = await call("table" if k.begins_with("@") else ("booth" if k.begins_with("+") else "one"), k); RenderingServer.render_loop_enabled = true; for j in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://shots/slot%s_%d.jpg" % [OS.get_environment("SUF"), i], .92); print("LOG ", k); UI._close(f); i += 1
	get_tree().quit()
## KEY=@blackjack:play  : the tables. States: bet, play, spin, end
func table(k: String) -> Felt:
	var q := k.substr(1).split(":"); var f := Felt.new(); f.kind = q[0]; f.R.seed = 3; UI._open(f); f._setup(); f.R.seed = int(q[2]) if q.size() > 2 else 3
	for i in 20: await get_tree().process_frame
	var st: String = q[1] if q.size() > 1 else "bet"; var put: Array = {blackjack = [Vector3(0, 0, .4)], baccarat = [Vector3(.7, 0, .4), Vector3(0, 0, .4)], roulette = [Vector3(.2, 0, -.2), Vector3(.44, 0, -.25), Vector3(.1, 0, .24), Vector3(.5, 0, .1)], craps = [Vector3(-.5, 0, .48), Vector3(-.5, 0, .05)], poker = []}[f.kind]
	for v in put: for z in 3: f.tapped(v)
	if st != "bet":
		if f.kind == "poker": f._sit()
		else: f.go()
	var n: int = {play = 190, spin = 90, end = 330}.get(st, 20); for i in n: await get_tree().process_frame
	return f
func one(key: String) -> Fruity: # stood at a fruit machine. KEY=game[+game]|state : idle, spin, win, held, ladder, board, hilo, wheel, tins, offer, lobby, info, free
	var q := key.split(":"); var l := Array(q[0].split("+")); var f: Fruity = Digi.new() if Digi.GAME.has(l[0]) else Fruity.new(); f.list = l; UI._open(f); f._setup(); for i in 4: await get_tree().process_frame
	f.lobby = q.size() > 1 and q[1] == "lobby"; f.s.R.seed = 5; f.credit = 12.4; f._lights(); var st: String = q[1] if q.size() > 1 else "idle"
	if f is Digi: await digi(f, st); return f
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

func digi(f: Digi, st: String) -> void:
	match f.id:
		"vpoker":
			f.go(); for i in 60: await get_tree().process_frame
			f.hand = [[11, 0], [11, 2], [4, 1], [11, 3], [9, 1]]; f.line_ = 6; f.msg = "THREE OF A KIND"; for i in [0, 1, 3]: f.keep[i] = true
			if st == "double": f.pot = 3.0; f.mode = "won"; f._double()
			f._lights()
		"vroul": for v in [Vector2(640, 420), Vector2(700, 480), Vector2(640, 230), Vector2(640, 230), Vector2(980, 130)]: f._touch(v)
		"vbj": f.go(); for i in 60: await get_tree().process_frame
		"keno": f.push("lucky"); f.go(); for i in 150: await get_tree().process_frame
		"bingo": f.go(); for i in 330: await get_tree().process_frame
		"quiz": if st == "play": f.go(); for i in 8: await get_tree().process_frame
	if f.id == "vroul": f.past = [7, 0, 26, 32, 5, 11, 30]; f.go(); for i in 330: await get_tree().process_frame
	for i in 12: await get_tree().process_frame

## KEY=+pusher:play:200  : stood at a machine in the amusements, that many frames into a go
func booth(k: String) -> Booth:
	var q := k.substr(1).split(":"); var f := Booth.make(q[0]); G.s.tix = 120; UI._open(f); f.setup(); f.R.seed = 4; var n := int(q[2]) if q.size() > 2 else 120
	if q.size() > 1 and q[1] != "idle": f._go()
	for i in n:
		if f.has_method("demo") and q.size() > 1 and q[1] != "idle": f.call("demo", i)
		await get_tree().process_frame
	return f
