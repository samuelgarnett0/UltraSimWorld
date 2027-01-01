extends Node
## Pictures of the fruit machines with no town loaded. KEY=game:state,game:state  SUF= : shots/slot_0.png ...
func _ready() -> void:
	for i in 3: await get_tree().process_frame
	G.s.cash = 1240.0; G.s.dirty = 300.0; var i := 0
	for k in OS.get_environment("KEY").split(","):
		RenderingServer.render_loop_enabled = false; var f = await call("table" if k.begins_with("@") else ("booth" if k.begins_with("+") else ("job" if k.begins_with("=") else "one")), k); RenderingServer.render_loop_enabled = true; for j in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://shots/slot%s_%d.jpg" % [OS.get_environment("SUF"), i], .92); print("LOG ", k); UI._close(f); i += 1
	get_tree().quit()
## KEY=@blackjack:play  : the tables. States: bet, play, spin, end
func table(k: String) -> Felt:
	var q := k.substr(1).split(":"); var f: Felt = Salon.new() if q[0] in Salon.KINDS else Felt.new(); f.kind = q[0]; f.R.seed = 3; if q.size() > 3: f.vip = 2; f.chips = [500, 1000, 5000, 25000]; G.s.cash = 400000.0
	UI._open(f); f._setup(); f.R.seed = int(q[2]) if q.size() > 2 else 3
	for i in 20: await get_tree().process_frame
	var st: String = q[1] if q.size() > 1 else "bet"; var put: Array = {blackjack = [Vector3(0, 0, .4)], baccarat = [Vector3(.7, 0, .4), Vector3(0, 0, .4)], roulette = [Vector3(.2, 0, -.2), Vector3(.44, 0, -.25), Vector3(.1, 0, .24), Vector3(.5, 0, .1)], craps = [Vector3(-.5, 0, .48), Vector3(-.5, 0, .05)], poker = [], brag = [Vector3(.3, 0, .45), Vector3(-.4, 0, .45)], sicbo = [Vector3(-1.1, 0, .1), Vector3(.3, 0, .15), Vector3(-1.2, 0, .5)], bigwheel = [Vector3(-1.2, 0, .3), Vector3(.7, 0, .3)], war = [Vector3(-.4, 0, .45)]}[f.kind]
	for v in put: for z in 3: f.tapped(v)
	if st != "bet":
		if f.kind == "poker": f._sit()
		else: f.go()
	var n: int = {play = 190, spin = 90, end = 330}.get(st, 20); for i in n: await get_tree().process_frame
	if OS.has_environment("WHEEL"): (f as Salon).disc.get_texture().get_image().save_webp("res://assets/slots/bigwheel.webp", true, .9)
	return f
func one(key: String) -> Fruity: # stood at a fruit machine. KEY=game[+game]|state : idle, spin, win, held, ladder, board, hilo, wheel, tins, offer, lobby, info, free
	var q := key.split(":"); var l := Array(q[0].split("+")); var f: Fruity = Digi.new() if Digi.GAME.has(l[0]) else Reels.new(); f.list = l; f.place = q[2] if q.size() > 2 else ""; f.high = f.place in ["casino", "vip"]; if f.high: G.s.pots = Slot.pots(30.0, {})
	UI._open(f); f._setup(); for i in 4: await get_tree().process_frame
	if q.size() > 1 and q[1] == "title": f._marquee(); for i in 110: await get_tree().process_frame
	if q.size() > 1 and q[1] == "title": return f
	if f.ttl and is_instance_valid(f.ttl): f.ttl.queue_free()
	f.lobby = q.size() > 1 and q[1] == "lobby"; f.s.R.seed = 5; f.credit = 12.4; f._lights(); var st: String = q[1] if q.size() > 1 else "idle"
	if f is Digi: await digi(f, st); return f
	if f.has_method("_" + st) or st in ["duel", "shot", "stick", "choose", "boxes", "crawl", "hold", "patch", "creel", "fill", "pots"]: await _new(f, st); return f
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
		"tall", "dome", "reelbin":
			f.fs = {left = 6, all = 10, mult = 7, on = true}; f.s.grow = 3; if st == "reelbin": f.fs = {}; f.s.grow = 0
			var g := f.s.fresh(true); while f.s.count(g, {tall = "sauce", dome = "cloche", reelbin = "wheelie"}[st] if f.id == "fryup" or st == "reelbin" else "wheelie") < 1 or st != "dome" and f.s.wins(g).is_empty(): g = f.s.fresh(true)
			f.grid = g; for i in 30: await get_tree().process_frame
			if st == "tall": f._show(f.s.wins(g), 1.0, 90.0); for i in 24: await get_tree().process_frame
			if st == "reelbin": f._wheel_out(); for i in 18: await get_tree().process_frame
			return f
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
	var q := k.substr(1).split(":"); var f := Booth.make(q[0]); G.s.tix = 120
	if q.size() > 3: Booth.mate = {id = "tt", name = "Maya", look = CastLooks.of(Cast.P.keys()[int(q[3])]), tally = [0, 0], goes = 0, toys = 0}
	UI._open(f); f.setup(); f._pal(); f.R.seed = 4; var n := int(q[2]) if q.size() > 2 else 120
	if q.size() > 1 and q[1] != "idle": f._go()
	for i in n:
		if f.has_method("demo") and q.size() > 1 and not q[1] in ["idle", "watch"]: f.call("demo", i)
		await get_tree().process_frame
	if OS.has_environment("TUBE"): RenderingServer.render_loop_enabled = true; for i in 3: await get_tree().process_frame
	if OS.has_environment("TUBE"): await RenderingServer.frame_post_draw; DirAccess.make_dir_absolute("res://assets/retro"); f.tube.get_texture().get_image().save_png("res://assets/retro/%s_%s.png" % [f.kind, "a" if n < 400 else "b"])
	if q.size() > 4: f.score = 700; f.on = false; f._their_go(); for i in int(q[4]): await get_tree().process_frame
	return f

## the second lot: caught in the middle of what they do
func _new(f: Reels, st: String) -> void:
	var s := f.s; match st:
		"duel": f._duel({c = 2, a = 8, b = 25, w = 1}); while f.du.t < 1.5: await get_tree().process_frame
		"shot": f._duel({c = 2, a = 8, b = 25, w = 1}); while f.du.t < 2.5: await get_tree().process_frame
		"choose": f.pick = "coffin"; f.mode = "choose"; f.anim = {t = 2.8, k = "coffin"}
		"boxes": f.mode = "boxes"; f.trip_ = {mods = ["fish", "big"]}; f.anim = {open = 1}
		"crawl": f.mode = "crawl"; f.walk = {i = 4, k = 1.0, bad = -1, ask = true}
		"hold":
			f.hv = {at = {Vector2i(0, 0): [2.0, ""], Vector2i(1, 2): [1.0, ""], Vector2i(2, 1): [10.0, "MINI"], Vector2i(3, 0): [5.0, ""], Vector2i(4, 1): [1.5, ""], Vector2i(4, 2): [25.0, "MINOR"]}}; for v in f.hv.at: f.grid[v.x][v.y] = "coin"; f.vals[v] = f.hv.at[v][0]
			f.fs = {left = 3, lock = true, mult = 1}; f.msg = "3 GOES LEFT"; f.mode = "respin"; f.fat = {coinr = 0, coinb = 14, coing = 6}
		"patch": f.fs = {left = 6, all = 8, mult = 1, on = true}; for i in 26: f.spots[Vector2i((i * 5) % 7, (i * 3 + i / 7) % 7)] = 1 + i % 6
		"creel": f.trip_ = {sk = 6, left = 7}; f.fs = {left = 7, all = 10, mult = 1, on = true}; f.grid[2][1] = "marge"; f.grid[0][0] = "whopper"; f.grid[4][2] = "fish"; f.vals = {Vector2i(0, 0): 12.0, Vector2i(4, 2): 1.6}
		"stick": f.fs = {left = 5, all = 8, mult = 1, on = true, stuck = {Vector2i(1, 0): 3, Vector2i(3, 2): 5, Vector2i(2, 1): 2}}; for v in f.fs.stuck: f.grid[v.x][v.y] = "lawstar"; f.vals[v] = f.fs.stuck[v]
		"fill": f.pick = "coffin"; for c in [0, 2, 3]: for r in 3: f.grid[c][r] = "coffin"
		"pots": f.mode = "pots"; f.pk = {open = {0: 0, 3: 1, 5: 3, 6: 3, 10: 0}, i = 3, seq = range(8), tap = -1}
	if f.id == "barry" and st == "fill": f.fs = {left = 5, all = 10, mult = 1, on = true}; f._show([{s = "coffin", n = 3, x = 8.0, at = [[0, 0], [0, 1], [0, 2], [2, 0], [2, 1], [2, 2], [3, 0], [3, 1], [3, 2]], line = -1}], 1.0, 90.0)
	for i in 14: await get_tree().process_frame

## KEY==till:3.5[:level[:who]]  : a job, that many seconds into a shift with the pretend hands at work
func job(k: String) -> Job:
	var q := k.substr(1).split(":"); var f := Job.make_(q[0]); f.kind = q[0]; f.o = {level = int(q[2]) if q.size() > 2 else 0}; if q.size() > 3: f.o.who = q[3]
	UI._open(f); f.R.seed = 4; f.setup(); var z := float(q[1]) if q.size() > 1 else 3.0; var n := 0
	while z > 0.0:
		f._process(.033); z -= .033; n += 1
		if n % 14 == 0 and z > .7 and not OS.has_environment("IDLE"): f.bot(.033)
		if OS.has_environment("IDLE"): f.ready_ = true
		if n % 6 == 0: await get_tree().process_frame
	return f
