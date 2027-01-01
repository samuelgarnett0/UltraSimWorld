class_name Fruity
extends Control
## Stood at a fruit machine. The cabinet is solid (Cab), the odds are honest (Slot), and this is everything in between: money in, reels round, features, money out.
signal left
const FW := 1280.0; const FH := 800.0; const GOLD := Color("ffd23c"); const DKB := Color("0b1226"); const CREAM := Color("fff6e4"); const COR := Color("ff5a4c"); const TEALY := Color("4fd6c6")
var list := []; var id := ""; var s: Slot; var cab: Cab; var w: World; var shown: TextureRect; var bg := {}; var logo := {}
var place := "":
	set(v): place = v; ven = Slot.venue(v)
var ven: Dictionary = Slot.venue(""); var pk := {} ## the pots, when he has got at them
var win := 0.0:
	set(v): win = minf(v, ven.jack) if ven.jack > 0.0 and s and s.m.kind == "vid" else v
var credit := 0.0; var si := 0; var tally := 0.0; var msg := ""; var clock := 0.0; var busy := false; var skip := false; var auto_ := 0; var gone := false; var lobby := false; var info := false; var high := false
var dirty_in := 0.0; var notes := 0; var staked := 0.0
var grid := []; var old := []; var cs := []; var won := []; var won_t := 0.0; var fly := []; var sparks := []; var banner := []; var fall := []; var fall_t := 1.0; var vals := {}; var fs := {}; var glow := {}
var dpos := [0.0, 5.0, 9.0]; var held := [false, false, false]; var can_hold := false; var nudges := 0; var mode := "";
var pot := 0.0:
	set(v): pot = minf(v, _jack())
var hl := 6; var hl_roll := 0.0; var rung := 0; var spot := 0; var chase := 0.0; var trail := 0; var safe := false
var tins := []; var mine := -1; var open_ := []; var opening := {}; var offer := -1.0; var pickn := 0; var answer := ""; var wheel_a := 0.0; var press_id := ""

static func play(games: Array, world: World = null, where := "") -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return
	var f: Fruity = Digi.new() if Digi.GAME.has(games[0]) else Reels.new(); f.list = games; f.w = world; f.place = where if where != "" else (Grand.like(world.in_key) if world else ""); f.high = f.place in ["casino", "vip"]; var im: Image
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; im = UI.get_viewport().get_texture().get_image()
	if im and im.get_width() > 8: Store.last = Store.soft(im)
	UI._open(f); f._setup(); await f.left; f.gone = true; f._out(); UI._close(f)
## what stands against which wall. Every place has its own, and it stays the same every time he goes in
static func fit(place: String, seed_: int, nth: int) -> Array:
	var one := ["mackerel", "binday", "orders", "rat", "geezer", "pigs", "tins", "fryup"]; var o := absi(seed_) % 11 + nth; var B := Slot.BRAND; var tide: Array = B["TIDEWATER GAMING"]; var salt: Array = B["SALT & SIX"]
	place = Grand.like(place)
	match place:
		"casino": return [["pigs"], tide, ["noon"], ["fryup"], ["rock", "temple", "smuggler"], ["marge"], ["barry"], ["gull"], ["fryup", "locker"], ["binday", "orders", "geezer"], ["rock"], ["trawl"], salt, ["smuggler"], ["temple"], ["vpoker"], ["vroul", "vbj"], ["keno", "bingo"], ["vbj", "vpoker", "vroul"]][o % 19]
		"vip": return ["fryup", "noon", "barry", "pigs", "marge", "rock", "gull", "trawl", "temple", "smuggler", "locker"]
		"bookies": return [["vroul", "vbj"], salt, ["fryup", "marge", "pigs", "trawl"], ["vroul", "vbj", "vpoker"], ["rock", "temple"]][o % 5]
		"clubhouse": return [["bingo"], ["keno"], ["pigs"], ["mackerel"], ["bingo"], ["fryup"], ["marge", "gull"], ["orders"]][nth % 8]
		"arcade": return [["mackerel"], ["pigs"], ["fryup"], ["binday"], ["rat"], ["orders"], ["marge", "gull", "trawl"], ["handbag"], ["noon"], ["bingo", "keno"], ["rock"], ["tins"], ["geezer"], ["barry"], ["locker"]][o % 15]
		"pub", "club", "bar": return [["orders"], ["quiz"], ["handbag"], ["marge", "pigs"], ["mackerel"], ["quiz"], ["fryup", "noon", "barry"], ["binday", "geezer", "tins"]][o % 8]
	return [one[o % 8]]
func _jack() -> float: return ven.jack if ven.jack > 0.0 else 500.0 ## what three of the best pays on real reels
func stakes() -> Array: ## what this place lets one go cost
	if place == "vip" and s.m.kind == "vid": return ven.more
	var o: Array = s.m.stakes.filter(func(v): return v <= ven.most); if o.is_empty(): o = [s.m.stakes[0]]
	return o + (ven.more.filter(func(v): return v > o[-1]) if s.m.kind == "vid" else [])
func _lid() -> void: ## the machine is told what it may pay
	if ven.jack > 0.0: s.capx = ven.jack / stake()
	else: s.capx = 0.0
	if s.m.kind == "awp": s.top = _jack() / stake()
func full() -> bool: return ven.jack > 0.0 and win >= ven.jack - .001
func stake() -> float: return stakes()[mini(si, stakes().size() - 1)]
func _setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; set_meta("covers", true); Cab.art(); var bk := TextureRect.new(); bk.texture = Store.last; bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bk.modulate = Color(.42, .44, .62); bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bk); bk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI._back(self, func(): if not busy or auto_ > 0: left.emit()); Au.play("open"); lobby = list.size() > 1; _load(list[0]); if place == "online": credit = snappedf(G.s.cash, .01); G.s.cash = 0.0; _lights()
	if not lobby: _marquee()
var ttl: Marquee ## its front, over everything until he touches it
func _marquee() -> void:
	if ttl and is_instance_valid(ttl): ttl.queue_free()
	ttl = Marquee.screen(self)
func _load(k: String) -> void:
	id = k; Au.warm(k); s = Slot.new(k); var mem: Dictionary = G.s.get("slots", {}).get(k, {}); s.bank = {i = float(mem.get("i", 0.0)), o = float(mem.get("o", 0.0)), s = float(mem.get("s", .2))}; trail = int(mem.get("t", 0)); si = clampi(1, 0, stakes().size() - 1); _lid(); bg[k] = load("res://assets/slots/bg_%s.webp" % k)
	for q in list: logo[q] = load("res://assets/slots/logo_%s.webp" % q)
	if cab: cab.queue_free()
	if shown: shown.queue_free()
	Cab.made = s.m.maker; cab = _cab(s.m.get("skin", "video"), Color(s.m.hue), bg[k]); if s.m.kind == "vid": cab.face.over(_d_vid, _well().grow(-5))
	cab.face.over(_front); cab.size = Vector2i(size * _sharp()); add_child(cab); shown = TextureRect.new(); shown.texture = cab.get_texture(); shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shown.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(shown); shown.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); move_child(shown, 1)
	msg = s.m.blurb; won = []; fs = {}; mode = ""; vals = {}; banner = []; _deck()
	if s.m.kind == "vid": grid = s.fresh(); while not s.wins(grid).is_empty(): grid = s.fresh()
	if s.m.kind == "vid": old = grid; cs = []
	if s.m.kind == "awp":
		dpos = [0.0, 5.0, 9.0]; s.stop = [0, 5, 9]
		if s.m.skin != "dot": cab.reels(s.m.strip, [-.30625, 0.0, .30625], .27, .185); for i in 3: cab.turn(i, dpos[i])
	if s.m.kind == "box": tins = []; mine = -1; open_ = []; offer = -1.0
func _sharp() -> float: return clampf(1500.0 / maxf(size.x, 1.0), .6, 1.0) if G.settings.quality > 0 else clampf(1100.0 / maxf(size.x, 1.0), .5, 1.0)
func _cab(sk: String, c: Color, pic: Texture2D) -> Cab:
	if place != "online": return Cab.new(sk, c, _face, _sign)
	var o := WebCab.new("video", c, _face, _sign); o.own = self; o.back(pic); return o
func _web_deck() -> void:
	if cab is WebCab and cab.btn.has("stake"): for k in ["less", "more"]: cab.button(k, "", 0, 0, Color.WHITE)
func _step(d: int) -> void: ## minus or plus by the stake
	var n := clampi(mini(si, stakes().size() - 1) + d, 0, stakes().size() - 1); if n == si: Au.play("no", 1.0, -8); return
	si = n; _lid(); msg = "STAKE %s" % G.gbp(stake()); Au.play("beep", 1.0 + si * .08, -8); _lights()
func _deck() -> void:
	for k in cab.btn: cab.btn[k].node.queue_free()
	cab.btn.clear(); var red := Color("e8323c"); var yel := Color("f2b51c"); var blu := Color("2f7fd6"); var grn := Color("2fae6a"); var gry := Color("7d8aa0")
	if s.m.kind == "awp": for e in [["collect", "COLLECT", .078, .155, blu], ["note", "NOTE", .215, .10, gry], ["h0", "HOLD", .345, .135, yel], ["h1", "HOLD", .495, .135, yel], ["h2", "HOLD", .645, .135, yel], ["gamble", "GAMBLE", .785, .12, grn]]: cab.button(e[0], e[1], e[2], e[3], e[4])
	elif s.m.kind == "box": for e in [["collect", "COLLECT", .08, .155, blu], ["note", "NOTE", .225, .12, gry], ["stake", "STAKE", .37, .13, gry], ["info", "RULES", .52, .13, gry], ["take", "TAKE IT", .69, .17, grn]]: cab.button(e[0], e[1], e[2], e[3], e[4])
	else: for e in [["collect", "COLLECT", .08, .155, blu], ["note", "NOTE", .225, .12, gry], ["info", "PAYS", .365, .13, gry], ["stake", "STAKE", .515, .14, yel], ["auto", "AUTO", .665, .13, grn]]: cab.button(e[0], e[1], e[2], e[3], e[4])
	if list.size() > 1 and s.m.kind != "awp" and s.m.kind != "box": cab.button("games", "GAMES", .792, .095, gry)
	cab.button("go", "START", .915, .185, red, true); _web_deck(); _lights()
func _lights() -> void:
	if cab == null: return
	for k in ["less", "more"]: cab.lit(k, not busy and mode == "" and (si > 0 if k == "less" else si < stakes().size() - 1))
	var idle := not busy; cab.lit("collect", credit > 0.0 and idle or mode in ["win", "board", "hilo", "ladder"], mode != ""); cab.lit("note", idle); cab.lit("info", true); cab.lit("stake", idle); cab.lit("auto", s.m.kind == "vid" and (idle or auto_ > 0), auto_ > 0); cab.lit("games", idle)
	cab.lit("go", true, mode in ["board"] or offer >= 0.0)
	if s.m.kind == "awp":
		for i in 3:
			var k := "h%d" % i; var hi := mode == "hilo"; cab.label(k, ["LOW", "", "HIGH"][i] if hi else ("NUDGE" if nudges > 0 else ("HELD" if held[i] else "HOLD"))); cab.lit(k, (hi and i != 1) or nudges > 0 or can_hold, hi or nudges > 0 or (can_hold and not held[i]))
		cab.lit("gamble", mode == "win", true); cab.label("go", {board = "ROLL", ladder = "CLIMB"}.get(mode, "START"))
	if s.m.kind == "box": cab.lit("take", offer >= 0.0, true); cab.label("go", "NOT YET" if offer >= 0.0 else ("OPEN" if mine >= 0 else "START"))
func W(t: float) -> bool: # wait, unless he has gone
	var e := clock + t; while clock < e and not gone and is_inside_tree(): await get_tree().process_frame
	return not gone
# ------------------------------------------------------------ money
func _pay() -> bool:
	if credit < stake() - .001: _short(stake()); return false
	credit = snappedf(credit - stake(), .01); staked += stake(); G.s.stats.casino -= stake(); G.add_xp("gambling", 3 + int(minf(stake(), 5.0) * 2)); return true
## It only ever plays with what has been put in it. Nothing comes out of his pocket or his bank by itself.
func _short(v: float) -> void:
	if place == "online": auto_ = 0; Au.play("no"); msg = "NOT ENOUGH IN YOUR BALANCE FOR %s" % G.gbp(v); return
	auto_ = 0; Au.play("no"); msg = "%s A GO. PUT SOME MONEY IN" % G.gbp(v) if credit < .01 else "NOT ENOUGH IN FOR %s" % G.gbp(v)
	if G.s.cash < minf(v, 1.0) and credit < .01: msg = "YOU'VE NO CASH ON YOU"
	if not busy and mode == "": _note.call_deferred()
func _credit(v: float) -> void: credit = snappedf(credit + v, .01); G.s.stats.casino += v
func _note() -> void:
	if busy: return
	var o := [{t = "ANY AMOUNT", sub = "All in one go. Type it in", col = UI.ACID, off = G.s.cash < .1}]; var v := [[-1.0, false]]; var big := place == "vip"
	for q: float in ([50.0, 250.0, 1000.0, 5000.0] if big else ([10.0, 20.0, 50.0, 100.0, 500.0] if place == "online" else [1.0, 5.0, 10.0, 20.0, 50.0])): o.append({t = G.gbp(q) + (" IN COINS" if q < 5.0 else (("" if place == "online" else (" NOTE" if q <= 50.0 else " IN NOTES")))), sub = "From your balance" if place == "online" else "From your pocket", off = G.s.cash < q}); v.append([q, false])
	for q: float in [20.0, 100.0]: if G.s.dirty >= q: o.append({t = "%s OF DIRTY MONEY" % G.gbp(q), sub = "In dirty, out clean. The machine counts notes, and somebody reads the count", col = UI.CORAL}); v.append([q, true])
	if place in ["casino", "vip"]: o.append({t = "THE CASH MACHINE BY THE DOOR", sub = "It charges £1.99, because of course it does", right = "Bank " + G.gbp(G.s.bank), off = G.s.bank < 11.99, col = UI.TEAL}); v.append([0.0, false])
	busy = true; var i := await UI.menu("Put money in", o, {sub = ("Your balance: %s%s" if place == "online" else "In your pocket: %s%s") % [G.gbp(G.s.cash), "   Dirty: " + G.gbp(G.s.dirty) if G.s.dirty > 0.0 else ""]}); busy = false
	if i == 0 and not gone: busy = true; var a := await Amount.ask("Put money in", G.s.cash, .1, "%s %s" % ["Your balance:" if place == "online" else "In your pocket:", G.gbp(G.s.cash)]); busy = false; v[0][0] = a; if a <= 0.0: i = -1
	if i < 0 or gone or i >= v.size(): _lights(); return
	if v[i][0] == 0.0: await draw_out(); _lights(); return
	if v[i][1]: G.s.dirty -= v[i][0]; dirty_in += v[i][0]; notes += maxi(1, int(v[i][0] / 20.0))
	else: G.s.cash -= v[i][0]
	Au.play("notes"); await W(.25); Au.play("whirr", 1.2, -2); _credit(v[i][0]); G.s.stats.casino -= v[i][0]; msg = "%s IN" % G.gbp(v[i][0]); _lights()
## Money out of the bank and into his pocket
static func draw_out() -> void:
	var a := [10.0, 20.0, 50.0, 100.0, 500.0]; var j := await UI.menu("Cash machine", a.map(func(q): return {t = G.gbp(q), off = G.s.bank < q + 1.99}) + [{t = "ANOTHER AMOUNT", off = G.s.bank < 6.99}], {hue = UI.TEAL, w = .5, sub = "In the bank: %s" % G.gbp(G.s.bank)})
	if j == a.size(): a.append(await Amount.ask("Cash machine", G.s.bank - 1.99, 5.0, "In the bank: %s" % G.gbp(G.s.bank)))
	if j >= 0 and a[j] > 0.0: G.s.bank -= a[j] + 1.99; G.s.cash += a[j]; Au.play("cash"); UI.toast("%s in your pocket. £1.99 to the machine" % G.gbp(a[j]), UI.TEAL)
## What the machine tells the office about somebody who feeds it and leaves
static func alarm(fed: float, count: int, played: float, luck: float) -> float: ## the chance that anybody looks up
	if fed <= 0.0: return 0.0
	return clampf(.04 + .035 * maxi(0, count - 2) + .55 * clampf(1.0 - played / (fed * .6), 0.0, 1.0) * clampf(fed / 60.0, .3, 1.0), 0.0, .95) * clampf(1.0 - luck, .25, 1.0)
func _out() -> void:
	if pot > 0.0: _credit(pot); s.paid(pot); pot = 0.0
	if credit > 0.0: G.s.cash += credit; if place != "online": Au.play("coins"); UI.toast("%s out of the machine" % G.gbp(credit), UI.TEAL)
	G.s.flags.erase("onl_in")
	var all: Dictionary = G.s.get("slots", {}); all[id] = {i = s.bank.i, o = s.bank.o, s = s.bank.get("s", .2), t = trail}; G.s.slots = all; G.s.needs.fun = clampf(G.s.needs.fun + minf(8.0, staked * .8), 0, 100); G.advance(4)
	if dirty_in > 0.0:
		G.s.stats.laundered += minf(credit, dirty_in); G.add_xp("business", int(minf(60.0, dirty_in * .3)))
		if randf() < alarm(dirty_in, notes, staked, G.lvl("tech") * .008 + Perk.p("ga_quiet", .15)): 
			UI.toast("The machine's screen says ATTENDANT CALLED. Somebody at the desk is reading it, then looking at you.", UI.CORAL)
			if w and is_instance_valid(w): w.report("Money laundering", 1.7, randf_range(14.0, 26.0))
	credit = 0.0
# ------------------------------------------------------------ hands on it
func _gui_input(e: InputEvent) -> void:
	var p := Vector2.INF; if ttl and is_instance_valid(ttl) and ttl.out < 0.0:
		if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.button_index == 1 and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION): ttl.leave(); Au.play("ok")
		return
	if e is InputEventScreenTouch and e.pressed: p = e.position
	elif e is InputEventMouseButton and e.button_index == 1 and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION: p = e.position
	if p == Vector2.INF or cab == null: return
	p *= Vector2(cab.size) / size
	if lobby or info: var q := cab.on_face(p); if info: info = false; Au.play("back"); return
	if lobby: _pick_game(cab.on_face(p)); return
	var k := cab.hit(p)
	if k != "": cab.press(k); Au.play("switch", .8 if k == "go" else 1.1, -2); push(k); return
	_touch(cab.on_face(p))
func push(k: String) -> void:
	if not cab.btn[k].on and k != "go": return
	match k:
		"collect": _collect()
		"note": if not busy: _note()
		"info": info = true
		"less": _step(-1)
		"more": _step(1)
		"go" when place == "online" and auto_ > 0: auto_ = 0; _lights()
		"stake" when place == "online": if not busy and mode == "": _pick()
		"stake": if not busy and mode == "": si = (si + 1) % stakes().size(); _lid(); msg = "STAKE %s" % G.gbp(stake()); Au.play("beep", 1.0 + si * .12, -8)
		"auto": auto_ = 0 if auto_ > 0 else 25; if auto_ > 0 and not busy: go()
		"games": if not busy: lobby = true; auto_ = 0; Au.play("open")
		"go": go()
		"gamble": if mode == "win": _gamble()
		"take": if offer >= 0.0: answer = "take"
		_: if k.begins_with("h"): _hold(int(k.substr(1)))
	_lights()
func go() -> void:
	if s.m.kind == "box": _tin_go(); return
	if s.m.kind == "awp":
		if mode == "board": _roll_board(); return
		if mode == "ladder": _climb(); return
		if mode == "win": _collect()
	if busy: skip = true; return
	if not _pay(): _lights(); return
	busy = true; skip = false; won = []; win = 0.0; tally = 0.0; banner = []; vals = {}; _lights()
	if s.m.kind == "awp": await _awp_spin()
	else:
		await _vid_spin(); if ven.pots and not gone: await _pots()
	if gone: return
	busy = false; _save(); _lights()
	if auto_ > 0: auto_ -= 1; if win >= stake() * 15.0 or credit < stake() or full(): auto_ = 0
	if auto_ > 0 and await W(.35): if auto_ > 0 and not busy and not lobby: go()
	_lights()
func _save() -> void: G.advance(.35)
## A casino's four pots. Any go can open the door to them, and a dearer go is likelier to
func _pots() -> void:
	G.s.pots = Slot.pots(G.s.day * 24.0 + G.h(), G.s.get("pots", {})); var v: Array = G.s.pots.v; for i in 4: v[i] = snappedf(v[i] + stake() * float(Slot.POTS[i].c) * .5, .01)
	var i := s.pot_drop(stake(), v); if i >= 0: await _pot_win(i)
func _pot_win(i: int) -> void:
	won = []; await _shout("THE POTS", "THREE OF A KIND TAKES IT", GOLD, 2.2); if gone: return
	var l := [i, i]; for k in 4: if k != i: for q in s.R.randi_range(0, 2): l.append(k)
	for a in range(l.size() - 1, 0, -1): var b := s.R.randi() % (a + 1); var t: int = l[a]; l[a] = l[b]; l[b] = t
	l.append(i); pk = {seq = l, open = {}, i = i, tap = -1}; mode = "pots"
	while l.size() > pk.open.size() and not gone:
		var e := clock + (.5 if auto_ > 0 or skip else 6.0); pk.tap = -1; while pk.tap < 0 and clock < e and not skip and not gone: await get_tree().process_frame
		if pk.tap < 0: var free := range(12).filter(func(q): return not pk.open.has(q)); pk.tap = free[s.R.randi() % free.size()]
		pk.open[pk.tap] = l[pk.open.size()]; Au.play("chime", 1.0 + .15 * pk.open.values().count(pk.open[pk.tap]), -4); cab.shake = .3; if not await W(.12 if skip else .35): return
	var v: float = G.s.pots.v[i]; if not await W(.5): return
	mode = ""; pk = {}; G.s.pots.v[i] = Slot.POTS[i].from; _credit(v); win += v; G.s.flags.jackpot = 1; if i == 3: G.s.flags.highwater = v
	Feats.check(); _coins([14, 30, 60, 90][i]); cab.win_lit = 4.0; await _shout(Slot.POTS[i].k + " POT", G.gbp(v), Color(Slot.POTS[i].col), [2.2, 2.8, 4.0, 7.0][i])
func _pot_rect(i: int) -> Rect2: return Rect2(260 + (i % 4) * 196, 130 + (i / 4) * 184, 172, 172)
func _d_pots(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, FH), Color(DKB, .88)); T(c, "TURN THEM OVER", Vector2(640, 84), 56, GOLD); var n := [0, 0, 0, 0]; for q in pk.open.values(): n[q] += 1
	for i in 12:
		var r := _pot_rect(i); var o := r.get_center() + Vector2(0, sin(clock * 3.0 + i) * 4.0)
		if not pk.open.has(i): c.draw_circle(o, 82, DKB, true, -1, true); c.draw_circle(o, 76, Color("2a4a8a"), true, -1, true); c.draw_circle(o, 64, Color("1c3468"), true, -1, true); T(c, "?", o + Vector2(0, 34), 96, Color("7fb0ff")); continue
		var p: Dictionary = Slot.POTS[pk.open[i]]; var col := Color(p.col); c.draw_circle(o, 84, CREAM if n[pk.open[i]] == 3 and fmod(clock, .3) < .15 else DKB, true, -1, true); c.draw_circle(o, 76, col.darkened(.25), true, -1, true); c.draw_circle(o, 66, col, true, -1, true); T(c, p.k, o + Vector2(0, 12), 38, CREAM, true, 9, null, 126.0)
	for i in 4: var p: Dictionary = Slot.POTS[i]; var x := 200.0 + i * 294.0; T(c, "%s %s" % [p.k, G.gbp(G.s.pots.v[i])], Vector2(x, 734), 30, Color(p.col), true, 8, null, 270.0); for q in 3: c.draw_circle(Vector2(x - 40 + q * 40, 764), 14, Color(p.col) if q < n[i] else Color(1, 1, 1, .16), true, -1, true)
func _collect() -> void:
	if mode in ["win", "hilo", "ladder", "board"]:
		if mode == "board" and busy: return
		var p := pot; pot = 0.0; mode = ""; if p > 0.0: _credit(p); s.paid(p); win = p; msg = "%s BANKED" % G.gbp(p); Au.play("coins"); Au.reel(id, "big", 1.0, -6); cab.win_lit = 1.2; _coins(int(clampf(p / stake(), 4, 40)))
		busy = false; _lights(); return
	if busy or credit <= 0.0: return
	left.emit()
func _touch(q: Vector2) -> void:
	if mode == "pots":
		for i in 12: if _pot_rect(i).has_point(q) and not pk.open.has(i): pk.tap = i
		return
	if q.x > 850 and q.x < 1180 and q.y > 700 and q.y < 800:
		if not busy and mode == "": push("stake") if cab.btn.has("stake") else _restake()
	elif s.m.kind == "box": _tin_tap(q)
	elif s.m.kind == "awp" and q.y > 150 and q.y < 640: for i in 3: if absf(q.x - (395.0 + 245.0 * i)) < 115.0: var k := "h%d" % i; if cab.btn[k].on: cab.press(k); push(k)
func _pick() -> void: ## online there are too many to go round one at a time
	busy = true; var o := []; var l := stakes(); for v: float in l: o.append({t = G.gbp(v), sub = "What you're on now" if v == stake() else ""})
	var i := await UI.menu("Stake a go", o, {sub = "Your balance: %s" % G.gbp(credit)}); busy = false
	if gone or i < 0 or i >= l.size(): return
	si = i; _lid(); msg = "STAKE %s" % G.gbp(stake()); Au.play("beep", 1.0 + si * .08, -8)
func _restake() -> void:
	if place == "online": _pick(); return
	si = (si + 1) % stakes().size(); _lid(); msg = "STAKE %s" % G.gbp(stake()); Au.play("beep", 1.0 + si * .12, -8)
func _pick_game(q: Vector2) -> void:
	for i in list.size(): if _tile(i).has_point(q): lobby = false; Au.play("ok"); if list[i] != id: var c := credit; _keep(); credit = 0.0; _load(list[i]); credit = c; _lights(); _marquee()
func _keep() -> void: var all: Dictionary = G.s.get("slots", {}); all[id] = {i = s.bank.i, o = s.bank.o, s = s.bank.get("s", .2), t = trail}; G.s.slots = all
func _tile(i: int) -> Rect2:
	if list.size() > 5: var hh := minf(108.0, 580.0 / ceilf(list.size() / 2.0) - 12.0); return Rect2(60 + (i % 2) * 590, 156 + (i / 2) * (hh + 12), 570, hh)
	var h := minf(170.0, 560.0 / list.size()); return Rect2(190, 150 + i * (h + 14), 900, h)

# ------------------------------------------------------------ the video reels
func _well() -> Rect2: return Rect2(330, 62, 620, 632) if id == "geezer" else Rect2(100, 62, 1080, 632)
func cell(c: int, r: float, n: int) -> Rect2: var q := _well().grow(-10); var cw := q.size.x / grid.size(); var ch := q.size.y / n; return Rect2(q.position.x + cw * c, q.position.y + ch * r, cw, ch)
func _spinning() -> bool: return cs.any(func(q): return not q.done)
func _roll(g: Array, quick := 1.0) -> void:
	old = grid; grid = g; cs = []; won = []; vals = {}; glow = {}; var sc := 0; var scat: String = s.m.get("scat", s.m.get("coin", "")); var need := 4 if id in ["temple", "fryup"] else 3; if id == "locker": need = 6
	var late := 0.0
	for c in g.size():
		var tease: bool = sc >= need - 1 and scat != "" and c > 0 and id != "geezer" or (id == "geezer" and sc >= 2); if tease: late += 1.15; glow[c] = true
		cs.append({t = 0.0, T = (.62 + c * .17) * quick + late, D = 14 + c * 5 + int(late * 16), done = false, hot = tease}); sc += g[c].count(scat)
	Au.reel(id, "go", 1.0, -5)
	while _spinning() and not gone:
		await get_tree().process_frame; var d := get_process_delta_time()
		for c in cs.size():
			var q: Dictionary = cs[c]; if q.done: continue
			q.t += d * (3.2 if skip else 1.0)
			if q.t >= q.T: q.done = true; Au.reel(id, "stop", 1.0 + c * .04, -5); var here: int = grid[c].count(scat); if here > 0 and scat != "": Au.reel(id, "tease", 1.0 + .12 * (_landed(scat, c) - 1), -2); cab.shake = maxf(cab.shake, .4)
	cs = []
func _landed(k: String, upto: int) -> int:
	var n := 0; for c in upto + 1: n += grid[c].count(k)
	return n
func _tot(ws: Array) -> float:
	var x := 0.0; for e in ws: x += e.x
	return x
func _show(ws: Array, mult := 1.0, hold := 1.0) -> void: ## light them up, count it in
	if ws.is_empty(): return
	won = ws; won_t = 0.0; var x := _tot(ws) * mult * stake(); win = snappedf(win + x, .01); var k := x / stake(); cab.win_lit = .8 + minf(2.0, k * .1); msg = "%s%s" % [G.gbp(x), "   x%d" % int(mult) if mult > 1.0 else ""]
	for i in clampi(2 + int(k / 2.0), 2, 7): _later(i * .075, func(): Au.tone(id, i, -5))
	if k >= 3.0: _coins(int(minf(46.0, k * 2.0)))
	skip = false; var t := 0.0; while t < hold * (1.0 if k < 8.0 else 1.6) and not skip and not gone: await get_tree().process_frame; t += get_process_delta_time()
	skip = false
func _later(t: float, f: Callable) -> void: await get_tree().create_timer(t).timeout; if not gone and is_inside_tree(): f.call()
func _coins(n: int) -> void: for i in n: sparks.append([Vector2(640 + randf_range(-300, 300), 800 + randf_range(0, 200)), Vector2(randf_range(-240, 240), randf_range(-1250, -760)), randf() * TAU, randf_range(26, 46)])
func _shout(a: String, b: String, c: Color, t := 1.6) -> void:
	banner = [a, b, c, clock]; Au.reel(id, "big" if "£" in a + b else "bonus"); cab.win_lit = t; skip = false; var e := clock + t; while clock < e and not skip and not gone: await get_tree().process_frame
	banner = []; skip = false
func _vid_spin() -> void:
	msg = ["GOOD LUCK", "ROUND THEY GO", "HERE WE GO", ""].pick_random(); await _roll(s.fresh()); if gone: return
	if s.m.has("any"): await _tumbles(0)
	else: await _show(s.wins(grid))
	if gone: return
	var n: int = s.count(grid, s.m.get("scat", "~"))
	if id == "geezer" and n >= 3: await _wheel()
	elif id == "locker":
		if s.count(grid, "chest") >= 6: await _hold_spin()
	elif s.m.has("frees") and n >= s.m.frees.keys().min(): await _free(s.m.frees[mini(n, s.m.frees.keys().max())])
	if gone: return
	await _cheer()
func _cheer() -> void:
	if win > 0.0:
		_credit(win); var k := win / stake(); if full(): G.s.flags.jackpot = 1; Feats.check(); _coins(60); await _shout("JACKPOT", G.gbp(win), GOLD, 3.4); return
		if k >= 100.0: await _shout("ABSOLUTE SCENES", G.gbp(win), COR, 3.2)
		elif k >= 40.0: await _shout("MASSIVE", G.gbp(win), GOLD, 2.6)
		elif k >= 15.0: await _shout("GET IN", G.gbp(win), TEALY, 2.0)
		if k >= 100.0: G.s.flags.jackpot = 1; Feats.check()
	else: msg = ["NOT THAT TIME", "NEARLY", "GO ON THEN", "ONE MORE", ""].pick_random()
func _free(n: int) -> void:
	var nm: String = {gull = "THE INVASION", trawl = "GONE FISHING", temple = "HIGH TIDE", smuggler = "UNDER THE MOON"}[id]; won = []; await _shout(nm, "%d FREE SPINS" % n, GOLD, 2.2); fs = {left = n, all = n, mult = 1, sk = 0, stuck = s.two_nests() if id == "gull" else {}, on = true, carry = 0}
	while fs.left > 0 and not gone and not full():
		fs.left -= 1; var g := s.fresh(true); for q: Vector2i in fs.stuck: g[q.x][q.y] = "gullboss"
		msg = "%d LEFT" % fs.left; await _roll(g, .8); if gone: return
		match id:
			"gull":
				for c in 5: for r in 3: if grid[c][r] == "gullboss": fs.stuck[Vector2i(c, r)] = true
				await _show(s.wins(grid), 1.0, .8); if s.count(grid, "egg") >= 3: fs.left += 5; await _shout("MORE GULLS", "+5 SPINS", GOLD, 1.2)
			"trawl": await _trawl()
			"smuggler":
				var ws := s.wins(grid); await _show(ws, fs.mult, .8); if not ws.is_empty(): fs.mult += 1; Au.play("beep", 1.0 + fs.mult * .06)
				if s.count(grid, "moon") >= 3: fs.left += 4; await _shout("THE TIDE'S WITH YOU", "+4 SPINS", GOLD, 1.2)
			"temple": await _tumbles(fs.carry); if s.count(grid, "shell") >= 3: fs.left += 5; await _shout("DEEPER", "+5 SPINS", GOLD, 1.2)
		if not await W(.15): return
	await _shout("THAT'S YOUR LOT", G.gbp(win), GOLD, 2.0); fs = {}
func _trawl() -> void:
	for c in 5: for r in 3: if s.m.worth.has(grid[c][r]): vals[Vector2i(c, r)] = s.worth(grid[c][r]) * s.fish_k()
	await _show(s.wins(grid), 1.0, .7); var sk := []; for c in 5: for r in 3: if grid[c][r] == "skipper": sk.append(Vector2i(c, r))
	if sk.is_empty() or gone: return
	won = []
	for q: Vector2i in sk:
		for v: Vector2i in vals:
			var x: float = snappedf(vals[v] * fs.mult * stake(), .01); fly.append({a = cell(v.x, v.y, 3).get_center(), b = cell(q.x, q.y, 3).get_center(), t = 0.0, tx = G.gbp(x), k = grid[v.x][v.y]}); win = snappedf(win + x, .01); Au.tone(id, randi() % 7, -7); if not await W(.13): return
	await W(.55); cab.win_lit = 1.0; var b: int = fs.sk / 4; fs.sk += sk.size()
	if fs.sk / 4 > b and fs.sk / 4 <= 3: fs.left += 10; fs.mult = [1, 2, 3, 10][fs.sk / 4]; await _shout("FULL NET", "+10 SPINS, FISH x%d" % fs.mult, TEALY, 1.8)
func _tumbles(carry: int) -> void:
	var sum := 0.0; var o := s.orbs(grid); var add := 0; for q in o: vals[Vector2i(q[0], q[1])] = q[2]
	while not gone:
		var ws := s.wins(grid); if ws.is_empty(): break
		await _show(ws, 1.0, .75); sum += _tot(ws) * stake(); var t := s.tumble(grid, ws); var keep := {}; var fl: Array = t[1]
		for v: Vector2i in vals: # the orbs drop with everything else
			var hit := false; for e in ws: for q in e.at: if Vector2i(q[0], q[1]) == v: hit = true
			if hit: continue
			var below := 0; for e in ws: for q in e.at: if q[0] == v.x and q[1] > v.y: below += 1
			keep[Vector2i(v.x, v.y + below)] = vals[v]
		var nold := s.count(grid, "relic"); grid = t[0]; vals = keep; for q in s.orbs(grid): var v := Vector2i(q[0], q[1]); if not vals.has(v): vals[v] = q[2]
		won = []; fall = fl; fall_t = 0.0; Au.play("blip", .7, -8); if not await W(.42): return
	if sum > 0.0 and not vals.is_empty():
		for v in vals: add += int(vals[v])
		for v: Vector2i in vals: fly.append({a = cell(v.x, v.y, 5).get_center(), b = Vector2(640, 752), t = 0.0, tx = "x%d" % vals[v], k = "relic"}); Au.tone(id, 6, -6); if not await W(.16): return
		if fs.has("on"): fs.carry = carry + add; fs.mult = fs.carry
		if not await W(.5): return
		var m := add + carry; win = snappedf(win + sum * (m - 1), .01); msg = "x%d" % m; cab.shake = .8; _coins(16); Au.reel(id, "big"); await W(.6)
func _wheel() -> void:
	await _shout("SPIN THE WHEEL", "HE'LL HOLD YOUR COAT", GOLD, 1.8); mode = "wheel"; var i := s.wheel(); var n := Slot.WHEEL.size(); var a0 := wheel_a; var a1 := -TAU * i / n - TAU * 6.0; var t := 0.0; var last := 0
	while t < 1.0 and not gone:
		await get_tree().process_frame; t += get_process_delta_time() / 5.2; wheel_a = lerpf(a0, a1, 1.0 - pow(1.0 - minf(t, 1.0), 3.2)); var q := int(-wheel_a / TAU * n); if q != last: last = q; Au.play("tick", 1.4, -6)
	if gone: return
	var x: float = Slot.WHEEL[i] * s.wheel_k() * stake(); win += x; cab.win_lit = 2.0; _coins(int(minf(60, Slot.WHEEL[i] * 2))); await _shout("x%d" % Slot.WHEEL[i], G.gbp(x), GOLD, 2.0); wheel_a = fposmod(wheel_a, TAU); mode = ""
func _hold_spin() -> void:
	won = []; for c in 5: for r in 3: if grid[c][r] == "chest": vals[Vector2i(c, r)] = s.worth("chest") * s.chest_k()
	await _shout("LOCK THE LID", "THREE GOES. NEW CHESTS RESET IT", GOLD, 2.0); fs = {left = 3, lock = true, mult = 1}
	while fs.left > 0 and vals.size() < 15 and not gone:
		fs.left -= 1; msg = "%d LEFT" % fs.left; Au.play("whoosh", .9, -10); mode = "respin"; if not await W(.7): return
		mode = ""; var got := 0
		for i in 15:
			var c := i / 3; var r := i % 3; var v := Vector2i(c, r); if not vals.has(v) and s.R.randf() < .055: vals[v] = s.worth("chest") * s.chest_k(); grid[c][r] = "chest"; got += 1; Au.tone(id, vals.size() % 14, -2); cab.shake = .5; if not await W(.22): return
		if got > 0: fs.left = 3
		if not await W(.25): return
	for v: Vector2i in vals.keys(): var x: float = snappedf(vals[v] * stake(), .01); win = snappedf(win + x, .01); fly.append({a = cell(v.x, v.y, 3).get_center(), b = Vector2(640, 752), t = 0.0, tx = G.gbp(x), k = "chest"}); Au.tone(id, 4, -6); if not await W(.12): return
	if vals.size() >= 15: win += float(s.m.grand) * stake(); await _shout("THE WHOLE LOCKER", G.gbp(s.m.grand * stake()), COR, 3.4)
	fs = {}; await W(.4)

# ------------------------------------------------------------ the real reels
func _hold(i: int) -> void:
	if mode == "hilo":
		if i != 1: _hilo(i == 2)
	elif nudges > 0 and not busy: _nudge(i)
	elif can_hold and not busy: held[i] = not held[i]; Au.play("tick", 1.3 if held[i] else .9); if held.all(func(h): return h): held[i] = false
func _awp_spin() -> void:
	nudges = 0; can_hold = false; cab.pull_ = 1.0; Au.reel(id, "go", 1.0, -4)
	if cab.lever: Au.play("ratchet", .9, -4)
	var from := s.stop.duplicate(); var o := s.pull(held, stake()); var tgt := []; var T := []; var a := dpos.duplicate(); msg = ""
	for i in 3: var n: int = s.m.strip[i].size(); var go_: bool = not held[i]; tgt.append(a[i] - fposmod(a[i] - s.stop[i], n) - n * (2 + i) if go_ else a[i]); T.append(.75 + i * .42 if go_ else 0.0)
	held = [false, false, false]; var t := 0.0; var done := [false, false, false]
	while not done.all(func(q): return q) and not gone:
		await get_tree().process_frame; t += get_process_delta_time() * (2.6 if skip else 1.0)
		for i in 3:
			if done[i]: continue
			var k := clampf(t / maxf(T[i], .001), 0.0, 1.0); var e := k * 1.06 - .06 * smoothstep(.86, 1.0, k); dpos[i] = lerpf(a[i], tgt[i], minf(e, 1.012)) # they thump into place and rock back
			if k >= 1.0: done[i] = true; dpos[i] = float(s.stop[i]); if T[i] > 0.0: Au.reel(id, "stop", .94 + i * .06, -3); cab.shake = maxf(cab.shake, .22)
	if gone: return
	if o.trail > 0: for q in o.trail: trail = mini(12, trail + 1); Au.play("beep", .9 + trail * .06, -10); if not await W(.12): return
	if trail >= 12 and s.m.feat == "board": trail = 0; mode = "board"; pot = 0.0; spot = 0; safe = false; busy = false; msg = "HAVE A RUMMAGE"; await _shout("NAN'S NOT LOOKING", "HAVE A RUMMAGE", GOLD, 1.6); mode = "board"; return
	_after(o)
func _after(o: Dictionary) -> void:
	var p := s.pays(s.line())
	if p > 0: _won_awp(p); return
	if o.get("nudges", 0) > 0:
		nudges = o.nudges + int(Perk.p("ga_nudge", 1.0)); msg = "%d NUDGE%s" % [nudges, "S" if nudges > 1 else ""]; Au.play("beep", 1.4); var b := s.best_nudge(nudges); if b[0] >= 0 and G.lvl("gambling") >= 8: msg += "   TRY REEL %d" % (int(b[0]) + 1)
	elif o.get("holds", false): can_hold = true; msg = "HOLD ANY"; Au.play("beep", 1.1)
	else: msg = ["", "GO AGAIN", "NOT TODAY", "NEARLY"].pick_random()
func _won_awp(p: int) -> void:
	pot = snappedf(p * stake(), .01); win = pot; won_t = 0.0; won = [1]; mode = "win"; nudges = 0; can_hold = false; cab.win_lit = 1.6; msg = "%s   COLLECT OR GAMBLE" % G.gbp(pot); for i in 4: _later(i * .09, func(): Au.tone(id, i, -4))
	if p >= s.top - .5: G.s.flags.jackpot = 1; Feats.check(); _coins(50); _shout("JACKPOT", G.gbp(pot), GOLD, 2.4)
func _nudge(i: int) -> void:
	busy = true; nudges -= 1; var n: int = s.m.strip[i].size(); s.stop[i] = posmod(s.stop[i] - 1, n); var a: float = dpos[i]; var t := 0.0; Au.reel(id, "stop", 1.15, -5)
	while t < 1.0 and not gone: await get_tree().process_frame; t = minf(1.0, t + get_process_delta_time() / .13); dpos[i] = a - smoothstep(0, 1, t)
	dpos[i] = float(s.stop[i]); busy = false; var p := s.pays(s.line())
	if p > 0: _won_awp(p)
	elif nudges > 0: msg = "%d LEFT" % nudges
	else: msg = "OUT OF NUDGES"
	_lights()
func _gamble() -> void:
	if s.m.feat == "ladder":
		mode = "ladder"; rung = 0; for i in Slot.LADDER.size(): if Slot.LADDER[i] * stake() <= pot + .001: rung = i
		msg = "STOP THE LIGHT ON THE CHEESE"
	else: mode = "hilo"; hl = s.R.randi_range(3, 10); msg = "HIGHER OR LOWER?"
	busy = false; Au.play("open"); _lights()
func _hilo(up: bool) -> void:
	if busy: return
	busy = true; var was := hl; hl_roll = 1.0; var t := 0.0; while t < .8 and not gone: await get_tree().process_frame; t += get_process_delta_time(); if int(t * 22) != int((t - get_process_delta_time()) * 22): hl = randi_range(1, 12); Au.play("tick", 1.5, -10)
	var good := s.R.randf() < (float(12 - was) if up else float(was - 1)) / 11.0; var o := []; for q in range(1, 13): if q != was and (q > was) == (up == good): o.append(q)
	if o.is_empty(): good = not good; for q in range(1, 13): if q != was: o.append(q)
	hl = o.pick_random(); hl_roll = 0.0; busy = false
	if good:
		pot = snappedf(pot * 2.0, .01); win = pot; msg = "%s   AGAIN?" % G.gbp(pot); Au.play("good"); cab.win_lit = 1.0; if pot >= _jack() - .001: _collect()
	else: pot = 0.0; win = 0.0; mode = ""; msg = "GONE. THE %s ONE" % ("LOWER" if up else "HIGHER"); Au.play("no"); cab.shake = .5
	_lights()
func _climb() -> void:
	if busy: return
	busy = true; var ok := s.R.randf() < .5 * clampf(s.mood(), .85, 1.1); var t := 0.0; while t < .7 and not gone: await get_tree().process_frame; t += get_process_delta_time()
	busy = false; chase = clock
	if ok:
		rung = mini(rung + 1, Slot.LADDER.size() - 1); pot = snappedf(Slot.LADDER[rung] * stake(), .01); win = pot; msg = "%s   CLIMB OR COLLECT" % G.gbp(pot); Au.play("beep", 1.0 + rung * .15); if rung == Slot.LADDER.size() - 1: _collect()
	else: pot = 0.0; win = 0.0; mode = ""; msg = "THE CAT GOT YOU"; Au.play("no")
	_lights()
func _roll_board() -> void:
	if busy: return
	busy = true; var n := s.R.randi_range(1, 6); msg = "%d" % n; Au.play("tick", 1.6)
	for i in n: spot = (spot + 1) % 12; Au.play("beep", 1.0 + i * .08, -8); if not await W(.17): return
	var b: Array = Slot.BOARD[spot]; busy = false
	match b[0]:
		"cash": pot = snappedf(pot + b[1] * stake(), .01); msg = "%s IN THE LINING   %s" % [G.gbp(b[1] * stake()), G.gbp(pot)]; Au.play("cash")
		"x2": pot = snappedf(pot * 2.0, .01); msg = "HER PURSE. DOUBLE!"; Au.play("good")
		"safe": safe = true; msg = "A MINT. ONE FREE PASS"; Au.play("ok")
		"nudge": pot = snappedf(pot + stake(), .01); msg = "TISSUES. AND A POUND" if stake() >= 1.0 else "TISSUES. AND SOME CHANGE"; Au.play("blip")
		"lose":
			if safe: safe = false; msg = "SHE LOOKED UP. THE MINT SAVED YOU"; Au.play("beep", .7)
			else: pot = 0.0; mode = ""; msg = "\"WHAT ARE YOU DOING IN MY BAG?\""; Au.play("no"); cab.shake = .8
	if pot >= _jack() - .001: _collect()
	win = pot; _lights()

# ------------------------------------------------------------ Take the Tin
const ROUNDS := [5, 4, 3, 1, 1]
func _tin_go() -> void:
	if offer >= 0.0: answer = "no"; return
	if busy or mine >= 0: return
	if not _pay(): return
	tins = s.shuffle(); open_ = []; mine = -1; win = 0.0; pickn = 0; msg = "PICK A TIN. THAT ONE'S YOURS"; Au.play("ok"); mode = "tins"; _lights()
func _tin_rect(i: int) -> Rect2: return Rect2(286 + (i % 6) * 120, 268 + (i / 6) * 122, 112, 112)
func _tin_tap(q: Vector2) -> void:
	if mode != "tins" or busy or offer >= 0.0: return
	for i in 16:
		if not _tin_rect(i).has_point(q) or i in open_ or i == mine: continue
		if mine < 0: mine = i; pickn = ROUNDS[0]; msg = "NOW OPEN %d" % pickn; Au.play("ok"); _lights(); return
		_open_tin(i); return
func _open_tin(i: int) -> void:
	busy = true; opening = {i = i, t = 0.0}; Au.reel(id, "go"); if not await W(.55): return
	open_.append(i); var v: float = tins[i]; Au.play("good" if v < .5 else ("no" if v > 1.0 else "blip"), 1.0, -4); cab.shake = .7 if v > 1.0 else .1; msg = "%s.  %s" % [G.gbp(v * stake()), "LOVELY" if v < .3 else ("OUCH" if v > 1.0 else "COULD BE WORSE")]; opening = {}; pickn -= 1; if not await W(.35): return
	var rest := []; for q in 16: if not q in open_: rest.append(tins[q])
	if rest.size() == 1: await _tin_end(tins[mine] * stake(), "YOUR TIN"); return
	if pickn <= 0:
		var rd := _round(); Au.play("beep", .8); if not await W(.2): return
		Au.play("beep", .8); if not await W(.4): return
		offer = snappedf(s.offer(rest, rd) * stake(), .01); answer = ""; msg = "THE HAT OFFERS %s" % G.gbp(offer); _lights()
		while answer == "" and not gone: await get_tree().process_frame
		if gone: return
		var of := offer; offer = -1.0
		if answer == "take": await _tin_end(of, "SOLD"); return
		pickn = ROUNDS[mini(rd + 1, ROUNDS.size() - 1)]; msg = "OPEN %d" % pickn
	else: msg += "   %d TO GO" % pickn
	busy = false; _lights()
func _round() -> int:
	var n := open_.size(); var t := 0; for i in ROUNDS.size(): t += ROUNDS[i]; if n <= t: return i
	return ROUNDS.size() - 1
func _tin_end(v: float, why: String) -> void:
	win = v; _credit(v); var had: float = tins[mine] * stake(); for i in 16: if not i in open_: open_.append(i)
	await _shout(why, G.gbp(v), GOLD if v >= stake() else CREAM, 2.0); msg = "YOUR TIN HAD %s IN IT" % G.gbp(had); mode = ""; mine = -1; busy = false; G.advance(3); _lights()

# ------------------------------------------------------------ drawing
func _process(d: float) -> void:
	clock += d; won_t += d; fall_t = minf(1.0, fall_t + d / .40); tally = move_toward(tally, win, maxf(d * 1.5, absf(win - tally) * d * 5.0)); if opening.has("t"): opening.t += d
	for p in sparks: p[0] += p[1] * d; p[1].y += 1500.0 * d; p[2] += d * 7.0
	sparks = sparks.filter(func(p): return p[0].y < 960.0 or p[1].y < 0.0)
	for f in fly: f.t += d / .5
	fly = fly.filter(func(f): return f.t < 1.0)
	if place == "online" and not gone: G.s.flags.onl_in = credit + pot # shut halfway through, it is still his
	if cab == null: return
	if s.m.kind == "awp" and not cab.drums.is_empty(): for i in 3: cab.turn(i, dpos[i])
	cab.face.again(); if Engine.get_process_frames() % 8 == 0: cab.sign_.again()
	if cab.size != Vector2i(size * _sharp()) and size.x > 10: cab.size = Vector2i(size * _sharp())
func T(c: Control, tx: String, p: Vector2, z: int, col := CREAM, mid := true, out := 8, f: Font = null, wide := 0.0) -> void:
	if f == null: f = UI.F_TITLE
	var l := f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; if wide > 0.0 and l > wide: z = int(z * wide / l); l = wide
	if mid: p.x -= l * .5
	if out > 0: c.draw_string_outline(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z, out, Color(DKB, col.a))
	c.draw_string(f, p, tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
func _sign(c: Control) -> void:
	if ven.pots and s.m.kind == "vid": # the name one side, the four pots the other
		c.draw_texture_rect_region(logo[id], Rect2(0, 0, 620, 200), Rect2(190, 0, 900, 200)); c.draw_rect(Rect2(620, 0, 660, 200), DKB); var v: Array = G.s.get("pots", {}).get("v", [0, 0, 0, 0])
		for i in 4:
			var p: Dictionary = Slot.POTS[i]; var r := Rect2(630 + (i % 2) * 324, 104 - (i / 2) * 98, 316, 90) if i < 2 else Rect2(630 + (i % 2) * 324, 6, 316, 90); var col := Color(p.col); c.draw_rect(r, col.darkened(.72)); c.draw_rect(r, col.lerp(Color.WHITE, maxf(0.0, sin(clock * 3.0 - i)) * .5), false, 5.0)
			T(c, p.k, Vector2(r.get_center().x, r.position.y + 30), 25, col, true, 0); T(c, G.gbp(snappedf(v[i] + fposmod(clock, 60.0) * p.hour * .004, .01)), Vector2(r.get_center().x, r.position.y + 78), 48, CREAM, true, 8, null, 296.0)
	else:
		c.draw_texture_rect(logo[id], Rect2(0, 0, 1280, 200), false); if ven.jack > 0.0 and s.m.kind != "box" and not Digi.GAME.has(id): _burst(c, Vector2(1172, 100), G.gbp(ven.jack))
	var x := fposmod(clock * 420.0, 4200.0) - 200.0; c.draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 90, 0), Vector2(x + 10, 200), Vector2(x - 80, 200)]), Color(1, 1, 1, .20))
func _burst(c: Control, o: Vector2, tx: String) -> void: ## the sticker with the jackpot on it
	var z := 1.0 + .03 * sin(clock * 4.0); for q: Array in [[104.0, DKB], [96.0, Color("e2342e")], [84.0, Color("ff5a3c")]]:
		var p := PackedVector2Array(); for i in 32: p.append(o + Vector2.from_angle(TAU * i / 32.0 + clock * .12) * (q[0] if i % 2 == 0 else q[0] * .86) * z * Vector2(1.08, .94))
		c.draw_colored_polygon(p, q[1])
	T(c, tx, o + Vector2(0, 14), 70, GOLD, true, 12, null, 150.0); T(c, "JACKPOT", o + Vector2(0, 50), 32, CREAM, true, 8)
func _face(c: Control) -> void:
	if s == null: return
	c.draw_texture_rect(bg[id], Rect2(0, 0, FW, FH), false)
	match s.m.kind:
		"vid": pass # on its own sheet, cut to the frame
		"awp": _d_awp(c)
		"box": _d_box(c)
func _front(c: Control) -> void:
	if s == null: return
	if s.m.kind == "vid": _d_side(c)
	_meters(c)
	for f in fly: var k := smoothstep(0.0, 1.0, f.t); var p: Vector2 = (f.a as Vector2).lerp(f.b, k) - Vector2(0, sin(k * PI) * 90.0); Cab.sym(c, f.k, Rect2(p - Vector2.ONE * 40.0, Vector2.ONE * 80.0)); T(c, f.tx, p + Vector2(0, 50), 34, GOLD)
	for p in sparks: var r: float = p[3]; var k := absf(cos(p[2])); c.draw_set_transform(p[0], 0.0, Vector2(maxf(.12, k), 1)); c.draw_circle(Vector2.ZERO, r, DKB, true, -1, true); c.draw_circle(Vector2.ZERO, r - 4, Color("f0a01c"), true, -1, true); c.draw_circle(Vector2(-2, -2), r - 8, GOLD, true, -1, true); c.draw_set_transform(Vector2.ZERO)
	if mode == "pots": _d_pots(c)
	if not banner.is_empty(): _d_banner(c)
	if info: _d_info(c)
	if lobby: _d_lobby(c)
func _meters(c: Control) -> void:
	for e in [[265, "BALANCE" if place == "online" else "CREDIT", G.gbp(credit), 330], [640, "WIN", G.gbp(tally), 356], [1015, "STAKE", G.gbp(stake()), 330]]: T(c, e[1], Vector2(e[0] - e[3] * .5 + 16, 763), 22, Color("8fb0d6"), false, 0, UI.F_BOLD); T(c, e[2], Vector2(e[0] + e[3] * .10, 768), 44, GOLD if e[1] == "WIN" and win > 0.0 else CREAM, true, 0)
func _msg(c: Control, y: float, z := 40) -> void:
	var t := msg; if fs.has("on"): t = "FREE SPINS %d%s   %s" % [fs.left, "   x%d" % fs.mult if fs.mult > 1 else "", ""]
	if t != "": T(c, t, Vector2(640, y), z, GOLD if win > 0.0 or fs.has("on") else CREAM, true, 10, null, 1040.0)
func _fill(c: int, k: int) -> String: var b: Array = s.bag[c]; return b[posmod(hash(Vector3i(c, k, int(cs[c].D))), b.size())] ## whatever goes by
func _d_vid(c: Control) -> void:
	var q := _well(); if fs.has("on"): c.draw_rect(q.grow(-6), Color({gull = Color("b8202c"), trawl = Color("0f5a86"), temple = Color("0a3f58"), smuggler = Color("5a2a86")}.get(id, Color(s.m.hue)), .42)); 
	_under(c); var lit_ := {}; for e in won: for a in e.at: lit_[Vector2i(a[0], a[1])] = true
	for i in range(1, grid.size()): c.draw_line(Vector2(cell(i, 0, 1).position.x, q.position.y + 10), Vector2(cell(i, 0, 1).position.x, q.end.y - 10), Color(1, 1, 1, .12), 3.0)
	for i in glow: if not cs.is_empty() and not cs[i].done: c.draw_rect(cell(i, 0, 1), Color(1.0, .82, .3, .16 + .12 * sin(clock * 14.0)))
	for i in grid.size():
		var n: int = grid[i].size()
		if not cs.is_empty() and not cs[i].done:
			var z: Dictionary = cs[i]; var x: float = z.t / z.T; var D := float(z.D); var e := x * 1.12 if x < .78 else lerpf(.8736, 1.0, 1.0 - pow(1.0 - (x - .78) / .22, 2.0)) + sin((x - .78) / .22 * PI) * .012; var d := D * (1.0 - e); var fast := clampf((1.0 - x) * 2.2, 0.0, 1.0); var no: int = old[i].size() if i < old.size() else n
			var ch := cell(i, 0, n).size.y; var k0 := floori(d) - 1
			for k in range(k0, k0 + n + 2):
				var y := float(k) - d; if y < -.98 or y > n - .02: continue
				var sy: String = grid[i][k] if k >= 0 and k < n else (old[i][k - z.D] if k >= z.D and k - z.D < no else _fill(i, k)); var r := cell(i, y, n); var a := clampf(minf(y + 1.0, n - y), 0.0, 1.0)
				if fast > .1: for g in [-.30, .30]: _sym(c, sy, Rect2(r.position + Vector2(0, g * ch * fast), r.size), Color(1, 1, 1, .32 * a), 1.0)
				_sym(c, sy, r, Color(1, 1, 1, a * lerpf(1.0, .62, fast)), 1.0)
		else:
			for r in n:
				var v := Vector2i(i, r); var y := float(r); if fall_t < 1.0 and i < fall.size() and r < fall[i].size(): var f := float(fall[i][r]); y -= f * (1.0 - fall_t * fall_t) - sin(fall_t * PI) * .0; if y < -.9: continue
				var on: bool = lit_.has(v); var R := cell(i, y, n); var m := Color.WHITE if won.is_empty() or on else Color(.42, .44, .56); var z := 1.0 + (.09 * absf(sin(won_t * 6.0)) if on else 0.0)
				if mode == "respin" and not vals.has(v): var rr := cell(i, r + fposmod(clock * 9.0 + i * .3, 1.0) - .5, n); _sym(c, s.bag[i][int(clock * 9.0 + i * 7 + r * 3) % s.bag[i].size()], rr.intersection(cell(i, r, n)) if false else rr, Color(1, 1, 1, .35), .8); continue
				if fs.has("lock") and not vals.has(v): m = Color(.25, .27, .4)
				if on: c.draw_rect(R.grow(-3), Color(1.0, .85, .35, .22 + .12 * sin(won_t * 9.0)))
				if fs.has("stuck") and (fs.stuck as Dictionary).has(v): c.draw_rect(R.grow(-4), Color("ffd23c", .28)); c.draw_rect(R.grow(-4), GOLD, false, 4.0)
				_sym(c, grid[i][r], R, m, z)
				if vals.has(v): var tx := _vt(v); var mid_: bool = grid[i][r] in ["coin", "lawstar"]; T(c, tx, Vector2(R.get_center().x, R.get_center().y + (R.size.y * .13 if grid[i][r] == "coin" else R.size.y * .02) if mid_ else R.end.y - R.size.y * .10), int(minf(R.size.y * .30, 58.0 if mid_ else 46.0)), GOLD if not mid_ else CREAM, true, 12, null, R.size.x * (.62 if grid[i][r] == "coin" else .92))
	if not s.m.has("any") and not s.m.has("ways") and not won.is_empty(): # the line itself, one at a time
		var e: Dictionary = won[int(won_t / .55) % won.size()]; var pts := PackedVector2Array(); for i in grid.size(): pts.append(cell(i, Slot.LINES[e.line][i], 3).get_center())
		if int(e.line) < 0: return # it paid without a line
		c.draw_polyline(pts, Color(DKB, .8), 15.0, true); c.draw_polyline(pts, [COR, GOLD, TEALY, Color("b78aff"), Color("7fd0ff")][int(e.line) % 5], 7.0, true); T(c, G.gbp(e.x * stake()), Vector2(maxf(pts[0].x, _well().position.x + 70), pts[0].y + 14), 38, CREAM)
func _vt(v: Vector2i) -> String: return "x%d" % int(vals[v]) if id == "temple" else G.gbp(vals[v] * stake())
func _under(_c: Control) -> void: pass
func _rules() -> Array: return ["", ""]
func _d_side(c: Control) -> void:
	if id == "geezer":
		if mode == "wheel": _d_wheel(c)
		for i in 8: var k: String = ["diamond", "geezer", "seven", "bar", "bell", "horseshoe", "clover", "cherry"][i]; var x := 58.0 if i < 4 else 1000.0; var y := 78.0 + (i % 4) * 146.0; Cab.sym(c, k, Rect2(x - 14, y, 106, 106)); T(c, G.gbp(s.m.pays[k][0] * s.scale() * stake()), Vector2(x + 100, y + 66), 36, CREAM, false)
	_msg(c, 45, 34)
func _sym(c: Control, k: String, r: Rect2, m: Color, z: float) -> void:
	if k == "": return
	var a := minf(r.size.x, r.size.y) * .97 * z; if s.m.has("ways"): a = minf(r.size.x * .92, r.size.y * 1.02) * z
	Cab.sym(c, k, Rect2(r.get_center() - Vector2.ONE * a * .5, Vector2.ONE * a), m)
func _d_wheel(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, 700), Color(DKB, .72)); var o := Vector2(640, 372); var n := Slot.WHEEL.size(); var R := 300.0; c.draw_circle(o, R + 26, DKB, true, -1, true); c.draw_circle(o, R + 18, GOLD, true, -1, true)
	for i in n:
		var a := wheel_a + TAU * (i - .5) / n - PI * .5; var p := PackedVector2Array([o]); for k in 7: p.append(o + Vector2.from_angle(a + TAU / n * k / 6.0) * R)
		c.draw_colored_polygon(p, Color("ffd23c") if Slot.WHEEL[i] >= 50 else [Color("d8323c"), Color("1f4f9c"), Color("f4efe2"), Color("2f9c78")][i % 4]); c.draw_set_transform(o, a + PI / n + PI * .5); T(c, "x%d" % Slot.WHEEL[i], Vector2(0, -R + 62), 42, CREAM if Slot.WHEEL[i] < 50 else COR, true, 8); c.draw_set_transform(Vector2.ZERO)
	for i in 24: c.draw_circle(o + Vector2.from_angle(TAU * i / 24.0) * (R + 11), 6, CREAM if (i + int(clock * 8.0)) % 2 == 0 else Color("a8620e"), true, -1, true)
	Cab.sym(c, "geezer", Rect2(o - Vector2(74, 74), Vector2(148, 148))); c.draw_colored_polygon(PackedVector2Array([o + Vector2(-32, -R - 44), o + Vector2(32, -R - 44), o + Vector2(0, -R + 22)]), DKB); c.draw_colored_polygon(PackedVector2Array([o + Vector2(-23, -R - 38), o + Vector2(23, -R - 38), o + Vector2(0, -R + 8)]), COR)
func _d_awp(c: Control) -> void:
	var dot: bool = s.m.skin == "dot"; var ks: Array = s.m.pays.keys(); ks.reverse()
	if dot: _d_dot(c)
	else:
		for i in 3: # the drums fall away into the dark at the top and bottom, with the win line across
			var x := 282.0 + 245.0 * i; for q in 10: var h := 13.0; c.draw_rect(Rect2(x, 180 + q * h, 226, h), Color(.05, .04, .12, .62 - q * .062)); c.draw_rect(Rect2(x, 620 - (q + 1) * h, 226, h), Color(.05, .04, .12, .62 - q * .062))
			if held[i]: c.draw_rect(Rect2(x, 180, 226, 440), Color(1.0, .8, .2, .16)); T(c, "HELD", Vector2(x + 113, 612), 40, GOLD)
			if mode == "win" and fmod(won_t, .4) < .24: c.draw_rect(Rect2(x + 4, 328, 218, 144), GOLD, false, 7.0)
		for q in [[[268, 380], [288, 400], [268, 420]], [[1012, 380], [992, 400], [1012, 420]]]: c.draw_colored_polygon(PackedVector2Array(q.map(func(v): return Vector2(v[0], v[1]))), COR)
		for i in ks.size():
			var y := 184.0 + i * 444.0 / ks.size(); var h := 444.0 / ks.size(); Cab.sym(c, ks[i], Rect2(38, y, h, h)); T(c, G.gbp(s.worth_of(ks[i]) * stake()), Vector2(48 + h, y + h * .74), int(h * .66), GOLD if i == 0 else CREAM, false, 6, null, 180.0 - h)
		if s.m.feat == "board": _d_trail(c)
		else: _d_hilo(c)
		if mode == "board": _d_board(c)
	T(c, msg, Vector2(640, 96 if not dot else 636), 46, (CREAM if mode == "" else GOLD) if not dot else Color("9dff8a"), true, 8, null, 670.0)
func _d_hilo(c: Control) -> void:
	var on := mode == "hilo"; T(c, "HI LO", Vector2(1150, 222), 44, GOLD if on else Color(CREAM, .35)); c.draw_rect(Rect2(1072, 244, 156, 150), Color("180a0c")); c.draw_rect(Rect2(1072, 244, 156, 150), Color(GOLD, .8), false, 4.0); T(c, str(hl) if on else "-", Vector2(1150, 366), 122, Color("ff4a3a") if on else Color("5a1a18"), true, 0)
	for i in 6: var k := 5 - i; var v := pow(2.0, k); var y := 424.0 + i * 34.0; var now: bool = mode in ["hilo", "win"] and pot > 0.0; T(c, G.gbp((pot if now else 4.0 * stake()) * v), Vector2(1150, y + 24), 30 if k > 0 else 34, GOLD if now and k == 0 else Color(CREAM, .7 if now else .28), true, 0)
func _d_trail(c: Control) -> void:
	T(c, "RUMMAGE", Vector2(1150, 214), 34, GOLD); for i in 12: var y := 598.0 - i * 32.0; var on := i < trail; c.draw_rect(Rect2(1066, y, 168, 26), Color("ff6a9a") if on else Color("3a1a30")); T(c, ["R", "U", "M", "M", "A", "G", "E", "!", "!", "!", "!", "GO"][i], Vector2(1150, y + 22), 22, CREAM if on else Color(CREAM, .3), true, 0)
func _d_board(c: Control) -> void:
	var r := Rect2(262, 156, 756, 488); c.draw_rect(r, Color("2a0f26", .97)); c.draw_rect(r, GOLD, false, 6.0); Cab.sym(c, "handbag", Rect2(520, 270, 240, 240)); T(c, G.gbp(pot), Vector2(640, 548), 60, GOLD)
	for i in 12:
		var p := Vector2(262 + 94.5 + (i % 4) * 189.0, 156 + 54) if i < 4 else (Vector2(923, 156 + 54 + 126.0 * (i - 3)) if i < 6 else (Vector2(923 - (i - 6) * 189.0, 590) if i < 10 else Vector2(356, 590 - 126.0 * (i - 9)))); var b: Array = Slot.BOARD[i]; var on := i == spot
		var q := Rect2(p - Vector2(84, 46), Vector2(168, 92)); c.draw_rect(q, COR if b[0] == "lose" else (Color("2f9c78") if b[0] in ["safe", "x2"] else Color("7a2a5c"))); c.draw_rect(q, GOLD if on else Color(1, 1, 1, .25), false, 8.0 if on else 3.0)
		T(c, {cash = G.gbp(b[1] * stake()), lose = "CAUGHT", x2 = "DOUBLE", safe = "A MINT", nudge = "TISSUES"}[b[0]], p + Vector2(0, 14), 36, CREAM if not on or fmod(clock, .4) < .26 else GOLD, true, 6, null, 150.0)
	if safe: T(c, "MINT", Vector2(640, 262), 30, TEALY)
func _d_dot(c: Control) -> void: # sixteen colours and a tube
	for i in 4: Cab.sym(c, ["px_rat", "px_cheese"][i % 2], Rect2(172 + i * 8 + fposmod(clock * 40.0 + i * 240.0, 900.0), 82, 40, 40), Color(1, 1, 1, .85))
	for i in 3:
		var r := Rect2(420 + i * 156, 150, 146, 420); c.draw_rect(r, Color("06120e")); c.draw_rect(r, Color("3fc06a") if not held[i] else Color("ffd93c"), false, 6.0); var n: int = s.m.strip[i].size(); var o: float = dpos[i]; var f := o - floorf(o)
		for q in range(-2, 3): var y := 360.0 + (q - f) * 136.0; var k: String = s.m.strip[i][posmod(int(floorf(o)) + q, n)]; if y > 128.0 and y < 592.0: var z := Rect2(r.position.x + 9, snappedf(y - 64.0, 8.0), 128, 128); var cl := z.intersection(r.grow(-6)); if cl.size.y > 4.0: var rg := Cab.reg(k); c.draw_texture_rect_region(Cab.sheet, cl, Rect2(rg.position + (cl.position - z.position) * 1.5, cl.size * 1.5), Color.WHITE if q == 0 or f > .01 else Color(.55, .6, .6))
	c.draw_rect(Rect2(412, 290, 474, 140), Color("ff4456"), false, 6.0 if mode != "win" or fmod(won_t, .3) < .18 else 14.0)
	var g := Color("9dff8a"); var ks: Array = s.m.pays.keys(); ks.reverse(); for i in ks.size(): Cab.sym(c, ks[i], Rect2(172, 146 + i * 68, 58, 58)); T(c, G.gbp(s.worth_of(ks[i]) * stake()), Vector2(240, 190 + i * 68), 34, g, false, 0)
	for i in Slot.LADDER.size(): var y := 546.0 - i * 52.0; var on: bool = mode in ["ladder", "win"] and Slot.LADDER[i] * stake() <= pot + .001; var next := mode == "ladder" and i == rung + 1; var lit_: bool = on or (next and fmod(clock, .24) < .12); c.draw_rect(Rect2(930, y, 180, 44), Color("3fc06a") if lit_ else Color("0c2c22")); c.draw_rect(Rect2(930, y, 180, 44), Color("3fc06a"), false, 3.0); T(c, G.gbp(Slot.LADDER[i] * stake()), Vector2(1020, y + 34), 32, DKB if lit_ else g, true, 0)
	if mode == "ladder" and fmod(clock, .24) >= .12: T(c, "CAT!", Vector2(1020, 168), 34, Color("ff4456"), true, 0)
	for y in range(66, 660, 6): c.draw_rect(Rect2(140, y, 1000, 2), Color(0, 0, 0, .22)) # lines on the tube
	var yy := fposmod(clock * 130.0, 900.0); c.draw_rect(Rect2(140, clampf(yy, 66, 640), 1000, 20), Color(.6, 1.0, .7, .05))
func _d_box(c: Control) -> void:
	var v: Array = s.m.tins; var left_ := []; if not tins.is_empty(): for i in 16: if not i in open_ or mode == "": left_.append(tins[i])
	var used := left_.duplicate()
	for i in 16:
		var x := 62.0 if i < 8 else 1030.0; var y := 104.0 + (i % 8) * 64.0; var live := mode == "" or used.has(v[i]); if mode != "": used.erase(v[i])
		var r := Rect2(x, y, 190, 54); c.draw_rect(r, DKB); c.draw_rect(r.grow(-4), (Color("2f6fc4") if i < 8 else (Color("e0901a") if i > 13 else Color("d8323c"))) if live else Color("26202c")); T(c, G.gbp(v[i] * stake()), r.get_center() + Vector2(0, 15), 38, CREAM if live else Color(CREAM, .18), true, 0)
	for i in 16:
		var r := _tin_rect(i); if i in open_ and mode != "": T(c, G.gbp(tins[i] * stake()), r.get_center() + Vector2(0, 14), 32, Color(CREAM, .45)); continue
		var k := 0.0; if opening.get("i", -1) == i: k = clampf(opening.t / .5, 0, 1)
		var y := -absf(sin(clock * 2.0 + i)) * 3.0 - k * 30.0; if mode == "tins" and i != mine and not busy: y -= 2.0
		if i == mine: c.draw_rect(r.grow(4), Color(GOLD, .30 + .14 * sin(clock * 5.0)))
		Cab.sym(c, "tin", Rect2(r.position + Vector2(-k * 10, y), r.size + Vector2.ONE * k * 20), Color.WHITE.lerp(Color(1, 1, 1, 0), smoothstep(.7, 1.0, k))); T(c, str(i + 1), r.get_center() + Vector2(0, 24 + y), 34, Color("8a1c28"), true, 0)
		if i == mine: T(c, "YOURS", Vector2(r.get_center().x, r.position.y + 14), 24, GOLD)
	var p := Vector2(640, 178); if offer >= 0.0: Cab.sym(c, "blackhat", Rect2(300, 88 + sin(clock * 3.0) * 4.0, 150, 150)); c.draw_rect(Rect2(470, 122, 420, 112), DKB); c.draw_rect(Rect2(470, 122, 420, 112), GOLD, false, 6.0); T(c, G.gbp(offer), Vector2(680, 206), 82, GOLD)
	else: T(c, "BASED ON NOTHING ON TELLY" if mode == "" else "", p, 28, Color(CREAM, .5))
	T(c, msg, Vector2(640, 72), 46, GOLD if offer >= 0.0 else CREAM, true, 10, null, 1040.0)
func _d_banner(c: Control) -> void:
	var k := clampf((clock - banner[3]) * 5.0, 0.0, 1.0); var z := 1.0 + pow(1.0 - k, 2.0) * 1.4; c.draw_rect(Rect2(0, 0, FW, FH), Color(DKB, .55 * k)); var o := Vector2(640, 380); for i in 18: var a := clock * .5 + TAU * i / 18.0; c.draw_colored_polygon(PackedVector2Array([o, o + Vector2.from_angle(a) * 900.0, o + Vector2.from_angle(a + TAU / 36.0) * 900.0]), Color(banner[2], .16 * k))
	c.draw_set_transform(o, -.05, Vector2.ONE * z); var wd := 1000.0; T(c, banner[0], Vector2(0, 0), 150, banner[2], true, 34, null, wd); T(c, banner[1], Vector2(0, 118), 84, CREAM, true, 24, null, wd); c.draw_set_transform(Vector2.ZERO)
func _d_info(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, FH), Color(DKB, .95)); T(c, s.m.name, Vector2(640, 70), 56, GOLD); var tx: Array = {geezer = ["Five lines. Diamonds stand in for anything and double the line, each.", "Three BONUS anywhere spins the wheel, up to 100 times your stake."], gull = ["Twenty lines, left to right. The gull is wild.", "Three eggs start free spins. Every gull that lands then stays put to the end."], trawl = ["Twenty lines, left to right. The skipper is wild.", "Three boats start free spins, when the fish have prices on. Each skipper nets every price on the screen. Four skippers: ten more spins, and bigger prices."], temple = ["Eight or more of anything, anywhere on the screen. Winners vanish and more fall in.", "Discs carry a number. When the falling stops they add up and multiply the lot. Four shells start free spins, where the number never goes back down."],
		smuggler = ["Three or more side by side from the left. Every reel is two to six deep, so the ways change every spin. The lantern is wild.", "Three moons start free spins. Every win adds one to the multiplier, and it never comes down."], locker = ["Twenty lines, left to right. The disc is wild.", "Six chests lock the lid: three goes to land more, and each new one sets it back to three. Fill all fifteen for 500 times your stake."], tins = ["Sixteen tins, sixteen prizes. One's yours. Open the others and watch what's gone.", "The man in the hat makes offers. Take one, or keep opening."]}.get(id, _rules())
	for i in 2: c.draw_multiline_string(UI.F_BOLD, Vector2(120, 118 + i * 74), tx[i], HORIZONTAL_ALIGNMENT_CENTER, 1040, 28, 3, CREAM)
	if s.m.kind == "vid":
		var ks: Array = s.m.pays.keys(); var gr: bool = s.m.has("group"); var cols := 2 if gr else 3; var rh := minf(112.0, 470.0 / ceilf(ks.size() / float(cols)))
		for i in ks.size(): var p := Vector2(110 + (i % cols) * (560 if gr else 370), 292 + (i / cols) * rh); Cab.sym(c, ks[i], Rect2(p, Vector2(rh - 14, rh - 14))); var l: Array = s.m.pays[ks[i]]; for q in l.size(): var n: String = str(q + 3) if not s.m.has("any") else (["5+", "7+", "9+", "12+", "15+"] if gr else ["8+", "10+", "12+"])[q]; T(c, "%s   %s" % [n, G.gbp(l[l.size() - 1 - q] * s.scale() * stake())] if false else "%s  %s" % [n if not s.m.has("any") else n, G.gbp(l[q] * s.scale() * stake())], Vector2(p.x + 108 + (q / 2) * 128, p.y + rh * .37 + (q % 2) * rh * .34), 25, CREAM, false, 0, UI.F_BOLD)
	T(c, "GIVES BACK %d%% OVER TIME   TAP TO CLOSE" % roundi(s.m.back * 100.0), Vector2(640, 780), 26, Color("8fb0d6"), true, 0, UI.F_BOLD)
func _d_lobby(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, FW, FH), Color(DKB, .90)); for i in 14: var y := fposmod(i * 70.0 + clock * 26.0, 980.0) - 90.0; c.draw_colored_polygon(PackedVector2Array([Vector2(0, y + 90), Vector2(FW, y - 60), Vector2(FW, y - 30), Vector2(0, y + 120)]), Color(Color(s.m.hue), .10))
	T(c, s.m.maker if list.size() < 6 else "HIGH LIMIT", Vector2(640, 92), 58, CREAM); T(c, "PICK A GAME", Vector2(640, 132), 26, GOLD, true, 0, UI.F_BOLD)
	for i in list.size(): var r := _tile(i); c.draw_rect(r.grow(6), GOLD if fmod(clock * .8, float(list.size())) >= i and fmod(clock * .8, float(list.size())) < i + 1 else Color(1, 1, 1, .25)); c.draw_texture_rect(logo[list[i]], Rect2(r.position, Vector2(r.size.x, r.size.y)), false)
