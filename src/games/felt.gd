class_name Felt
extends Control
## Sat at a table in the Gilded Gull: cloth you can touch, cards that land on it, chips you put down yourself, and somebody across from you.
signal left
signal chose(what)
const REDS := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
const WHEEL := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const CHIP := [1, 5, 10, 25, 100, 500, 1000, 5000, 25000]; const CC := ["dfe6ee", "d8323c", "2f6fc4", "2f9c5a", "2a2f44", "7a3fb0", "f0b020", "e8f4f0", "101420"]
const FW := 2.9; const FD := 1.5; const PX := 640.0; const GOLD := Color("ffd23c"); const CREAM := Color("fff6e4")
const NAME := {blackjack = "BLACKJACK", roulette = "ROULETTE", baccarat = "BACCARAT", craps = "CRAPS", poker = "HOLD'EM", brag = "THREE CARD BRAG", sicbo = "SIC BO", bigwheel = "THE BIG WHEEL", war = "HIGH CARD"}
const CLOTH := {blackjack = "1c7a5a", roulette = "17705a", baccarat = "7a1f3c", craps = "1f4f8a", poker = "4a2468", brag = "214a7a", sicbo = "7a1f2c", bigwheel = "2a2450", war = "3a5a2a"}
## who deals what. [name, look, how they talk: start, win, lose, big]
const DEALER := {
	blackjack = ["SORAYA", {sex = 1, skin = 3, hair = 9, hair_col = 1, eyes = 1, eye_col = 1, brow = 1, top = 9, top_col = "3a1a34", top_col2 = "ffffff", legs = 4, legs_col = "1a1a26", height = .5, makeup = 1, seed = 12}, ["Place your bets, love.", "In your own time.", "Lucky or good? We'll see."], ["Very nice.", "He's awake, then.", "Don't tell the boss."], ["House wins. It does that.", "Unlucky.", "Better out than in."], ["Security, stand down. He's just good."]],
	roulette = ["DES POCOCK", {sex = 0, skin = 1, hair = 3, hair_col = 6, eyes = 0, eye_col = 2, brow = 0, top = 3, top_col = "f2f2ee", top_col2 = "8a1c34", legs = 4, legs_col = "1a1a26", height = .6, weight = .6, old = true, beard = 3, seed = 31}, ["Any more for any more?", "Eleven years I've spun this.", "Place your bets, please."], ["Paid. Try not to look surprised.", "There it is.", "She likes you."], ["Not this time, sir.", "The wheel has no memory. I do.", "Round again?"], ["Straight up! Thirty-five to one!"]],
	baccarat = ["MISS ABARA", {sex = 1, skin = 5, hair = 12, hair_col = 0, eyes = 1, eye_col = 1, brow = 2, top = 9, top_col = "1c2a52", top_col2 = "ffffff", legs = 4, legs_col = "1a1a26", height = .7, makeup = 2, seed = 8}, ["Player, banker or tie.", "Whenever you're ready.", "The shoe is fresh."], ["Beautifully judged.", "Paid.", "As you said."], ["The other side has it.", "Not tonight.", "Close."], ["A tie. You called a tie."]],
	craps = ["LENNY", {sex = 0, skin = 2, hair = 5, hair_col = 3, eyes = 0, eye_col = 0, brow = 3, beard = 3, top = 3, top_col = "f2f2ee", top_col2 = "1f4f8a", legs = 4, legs_col = "1a1a26", height = .8, weight = .7, seed = 77}, ["New shooter! That's you!", "Give 'em a rattle!", "Dice are out!"], ["Winner! Front line winner!", "Get in!", "Hot hand, hot hand!"], ["Seven out. Ouch.", "Line away.", "Happens to my nan."], ["Boxcars! Look at that!"]],
	brag = ["VESPER LANE", {sex = 1, skin = 1, hair = 12, hair_col = 5, eyes = 1, eye_col = 2, brow = 1, top = 9, top_col = "14304a", top_col2 = "ffffff", legs = 4, legs_col = "1a1a26", height = .65, makeup = 2, seed = 41}, ["Ante up when you're ready.", "Three cards. No excuses.", "Pair or better pays, whatever I've got."], ["Nicely held.", "Paid in full.", "You kept your nerve."], ["The house has it.", "Better to fold those, darling.", "Next hand."], ["Well now. The room's gone quiet."]],
	sicbo = ["MR. OKONJO", {sex = 0, skin = 5, hair = 2, hair_col = 0, eyes = 0, eye_col = 0, brow = 2, beard = 2, top = 3, top_col = "f2f2ee", top_col2 = "7a1f2c", legs = 4, legs_col = "1a1a26", height = .75, weight = .5, seed = 19}, ["Three dice, one glass.", "Big or small?", "Listen to them rattle."], ["Called it.", "The dice like you.", "Paid."], ["Not under that glass.", "They fall how they fall.", "Again?"], ["He called the three! He called it!"]],
	bigwheel = ["CANDICE", {sex = 1, skin = 2, hair = 9, hair_col = 7, eyes = 1, eye_col = 3, brow = 1, top = 9, top_col = "b8842a", top_col2 = "2a2450", legs = 4, legs_col = "1a1a26", height = .6, makeup = 2, seed = 63}, ["Where's she going to stop?", "Round and round she goes!", "Pick a number, any number!"], ["There she is!", "We have a winner!", "Told you she liked you!"], ["Oh, so close!", "She's stubborn tonight.", "One more push?"], ["Ring the bell! RING THE BELL!"]],
	war = ["OLD TOMASZ", {sex = 0, skin = 1, hair = 3, hair_col = 6, eyes = 0, eye_col = 2, brow = 0, top = 3, top_col = "f2f2ee", top_col2 = "3a5a2a", legs = 4, legs_col = "1a1a26", height = .5, weight = .5, old = true, beard = 1, seed = 88}, ["One card each. That's all.", "My granddaughter plays this.", "Simple is best."], ["Yours is higher.", "Good card.", "So."], ["Mine is higher.", "It happens.", "Again?"], ["Same card. You said so."]]}
const LOUD := {poker = ["tony", "dot", "roman", "ricky", "inka", "clement", "ruth", "mags", "col"]}
var kind := "blackjack"; var w: World; var vp: SubViewport; var cam: Camera3D; var cloth: Cab.Glass; var dealer: Human; var folk := []; var shown: TextureRect; var hud: Control
var R := RandomNumberGenerator.new(); var deck := []; var stage := "bet"; var busy := false; var gone := false; var msg := ""; var line := ""; var line_t := 0.0; var clock := 0.0; var chip := 1; var chips := [1, 5, 25, 100]; var btns := {}
var bets := {}; var last := {}; var piles := {}; var cards := []; var hits := []; var hot := ""; var win := 0.0; var night := 0.0; var quick := false; var banner := []; var past := []
static var cardart: Texture2D; static var chipart: Texture2D; static var wheelart: Texture2D; static var _cm := {}

## vip: 0 out on the floor, 1 the members' table, 2 the back room, where the cloth is black and nobody talks
var vip := 0; const LIMIT := [1000.0, 10000.0, 250000.0]
static func play(k: String, world: World = null, vip := 0) -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return
	var f: Felt = Salon.new() if k in Salon.KINDS else Felt.new(); f.kind = k; f.w = world
	if G.lvl("gambling") >= (15 if Perk.on("ga_rope") else 25) or G.s.friends.vinny[0] >= 3: f.chips = [5, 25, 100, 500]
	f.vip = vip; if vip > 0: f.chips = [[25, 100, 500, 1000], [500, 1000, 5000, 25000]][vip - 1]
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw; var im := UI.get_viewport().get_texture().get_image(); if im and im.get_width() > 8: Store.last = Store.soft(im)
	UI._open(f); f._setup(); await f.left; f.gone = true; f._out(); UI._close(f)
func _out() -> void:
	if due > 0.0: paid(due); due = 0.0 # already won, just not pushed across yet
	elif not busy: # nothing in play: the chips come back. walk out in the middle and they stay on the cloth
		for h in hits: if not (kind == "craps" and point > 0 and h[0] == "pass"): _give(h)
	bets = {}; hits = []
	if night != 0.0: UI.toast(("Up %s at the table" if night > 0 else "Down %s at the table") % G.gbp(absf(night)), UI.TEAL if night > 0 else UI.CORAL)
static func art() -> void: if cardart == null: cardart = load("res://assets/slots/cards.webp"); chipart = load("res://assets/slots/chips.webp"); wheelart = load("res://assets/slots/wheel.webp")

func _setup() -> void:
	R.randomize(); art(); mouse_filter = Control.MOUSE_FILTER_STOP; set_meta("covers", true); var bk := TextureRect.new(); bk.texture = Store.last; bk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bk.modulate = Color(.50, .42, .58); bk.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bk); bk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vp = SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_2X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.size = Vector2i(size * _sharp()); add_child(vp); cam = Camera3D.new(); vp.add_child(cam)
	var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("aeb2cf"); e.ambient_light_energy = .95; cam.environment = e; var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-62, 18, 0); s.light_energy = .85; s.light_color = Color("fff0d8"); vp.add_child(s); _ink()
	cloth = Cab.Glass.new(Vector2i(int(FW * PX), int(FD * PX)), _cloth); cloth.transparent_bg = false; cloth.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.add_child(cloth); _table(); _people()
	shown = TextureRect.new(); shown.texture = vp.get_texture(); shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shown.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(shown); shown.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.draw.connect(_hud); add_child(hud); hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); chip = chips[1] if G.s.cash >= chips[1] * 4 else chips[0]
	UI._back(self, func(): if not busy: left.emit()); Au.play("chips" if kind in ["roulette", "craps", "sicbo", "bigwheel"] else "shuffle", 1.0, -2); _aim(); _say(0); msg = {blackjack = "TAP THE CLOTH TO BET", roulette = "TAP THE CLOTH TO BET", baccarat = "PLAYER, BANKER OR TIE", craps = "PASS LINE TO START", poker = "SIT DOWN AND ANTE UP", brag = "TAP THE ANTE TO PLAY", sicbo = "BIG OR SMALL?", bigwheel = "TAP WHERE SHE'LL STOP", war = "TAP THE CLOTH TO BET"}[kind]; _buttons()
	if kind == "poker": _seats()
func _ink() -> void: # the same drawn lines the rest of the game has
	var ink := MeshInstance3D.new(); ink.mesh = QuadMesh.new(); var last_: ShaderMaterial = null
	for k in ["ink", "ink_hair", "ink_skin"]:
		var m := ShaderMaterial.new(); m.shader = Mats.shader(k); m.render_priority = 100
		if last_: last_.next_pass = m
		else: ink.material_override = m
		last_ = m
	ink.extra_cull_margin = 16000.0; vp.add_child(ink)
func _sharp() -> float: return clampf((1700.0 if G.settings.quality > 0 else 1200.0) / maxf(size.x, 1.0), .5, 1.0)
func _aim() -> void: ## as much of the table as the screen is wide enough for
	var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.71 / a)), 43.0, 62.0); cam.look_at_from_position(Vector3(0, 1.34, 1.52), Vector3(0, .075, -.27)); vp.size = Vector2i(size * _sharp())
func _table() -> void:
	var m := MK.new(); var wood := Color("5a2f1c"); var x := FW * .5; var z := FD * .5; m.box(Vector3(0, -.10, 0), Vector3(FW + .04, .16, FD + .04), wood.darkened(.3))
	for q: Array in [[Vector3(-x - .06, .012, z + .06), Vector3(x + .06, .012, z + .06)], [Vector3(-x - .06, .012, -z - .02), Vector3(-x - .06, .012, z + .06)], [Vector3(x + .06, .012, -z - .02), Vector3(x + .06, .012, z + .06)]]: m.cyl(q[0], q[1], .075, .075, 14, Color("2a1c2c")); m.cyl(q[0] + Vector3(0, .052, 0) * .0, q[1], .076, .076, 14, Color("35243a"))
	m.box(Vector3(0, .004, -z - .03), Vector3(FW + .1, .03, .06), Color("b8842a")); var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(.004)); vp.add_child(n)
	var p := PlaneMesh.new(); p.size = Vector2(FW, FD); var c := MeshInstance3D.new(); c.mesh = p; c.material_override = Cab.flat(Color.WHITE, cloth.get_texture()); (c.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_DISABLED; vp.add_child(c)
	if kind in ["blackjack", "baccarat"]: # the tray and the shoe
		var t := MK.new(); t.box(Vector3(0, .015, -.655), Vector3(.92, .03, .13), Color("1a1420")); for i in 9: t.cyl(Vector3(-.40 + i * .1, .038, -.71), Vector3(-.40 + i * .1, .038, -.60), .042, .042, 12, Color(CC[[1, 1, 2, 3, 3, 4, 4, 5, 6][i]]))
		t.box(Vector3(1.05, .07, -.60), Vector3(.24, .14, .30), Color("20182c"), Vector2(1, .8)); t.box(Vector3(.99, .05, -.42), Vector3(.18, .05, .08), Color("f7f0e0")); var tn := MeshInstance3D.new(); tn.mesh = t.commit(Mats.toon(.004)); tn.position.x = .15; vp.add_child(tn)
	if kind == "roulette": _wheel3d()
	if kind == "craps": _dice3d()
func _person(l: Dictionary, at: Vector3, act: String) -> Human: var h := Human.make(l); vp.add_child(h); h.position = at; h.rotation.y = PI + atan2(-at.x, 1.4 - at.z) * .6; h.play(act); h.studio(Vector3(-.5, .7, .52)); return h
func _people() -> void:
	if kind != "poker": var d: Array = DEALER[kind]; var l := Look.default(); l.merge(d[1], true); dealer = _person(l, Vector3(.0, -1.10, -1.06), "idle"); return
	var pool := []; for id in Cast.P: if Cast.P[id][2] >= 21 and Cast.P[id][3] != "" : pool.append(id)
	var r := RandomNumberGenerator.new(); r.seed = hash([G.s.day, int(G.s.min / 240), "cards"])
	for i in 3: var id: String = pool[r.randi() % pool.size()]; pool.erase(id); var h := _person(CastLooks.of(id), Vector3([-.98, 0.0, .98][i], -1.12, [-1.0, -1.10, -1.0][i]), "idle"); folk.append({id = id, name = Cast.first(id), h = h, loose = r.randf_range(.25, .8), bluff = r.randf_range(.05, .3), tell = r.randi() % 3})
func _say(i: int) -> void: ## 0 start, 1 paid, 2 lost, 3 something special
	if kind == "poker": return
	line = (DEALER[kind][2 + i] as Array).pick_random(); line_t = 3.4; if dealer: dealer.talk(1.5); dealer.emote([.3, .7, -.1, 1.0][i])
func W(t: float) -> bool:
	var e := clock + t * (.35 if quick else 1.0); while clock < e and not gone and is_inside_tree(): await get_tree().process_frame
	return not gone

# ------------------------------------------------------------ cards and chips on the cloth
static func _face(c: int, r: int) -> StandardMaterial3D:
	var k := c * 10 + r
	if not _cm.has(k): var m := Cab.flat(Color.WHITE, cardart); m.uv1_scale = Vector3(1.0 / 14.0, .25, 1); m.uv1_offset = Vector3(c / 14.0, r * .25, 0); m.texture_repeat = false; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = .5; _cm[k] = m
	return _cm[k]
const CW := .205
func card(c: Array, to: Vector3, up := true, k := 1.0, yaw := 0.0) -> Node3D: ## out of the shoe, across the cloth, over
	var n := Node3D.new(); vp.add_child(n); cards.append(n); n.set_meta("c", c); n.scale = Vector3.ONE * k
	for side in 2: var q := QuadMesh.new(); q.size = Vector2(CW, CW * 1.4); var m := MeshInstance3D.new(); m.mesh = q; m.material_override = _face(c[0] - 1, c[1]) if side == 0 else _face(13, 0 if kind != "poker" else 1); m.rotation = Vector3(-PI * .5 if side == 0 else PI * .5, 0, 0); m.position.y = .0012 if side == 0 else -.0012; n.add_child(m)
	n.position = Vector3(1.14, .05, -.42) if kind != "poker" else Vector3(0, .05, -.55); n.rotation = Vector3(0, .8, PI); to.y = .004 + cards.size() * .0016; Au.play("card", 1.0, -3); var d := .30 * (.4 if quick else 1.0); var tw := create_tween().set_parallel()
	tw.tween_property(n, "position:x", to.x, d).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.tween_property(n, "position:z", to.z, d).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.tween_property(n, "position:y", to.y, d); tw.tween_property(n, "rotation:y", yaw + R.randf_range(-.02, .02), d)
	if up: _turn(n, d * .7)
	if dealer: dealer.play("serve", 1.6)
	return n
func _turn(n: Node3D, after := 0.0) -> void: ## face up
	var y := n.position.y if after <= 0.0 else .004 + cards.size() * .0016; var tw := create_tween(); if after > 0.0: tw.tween_interval(after)
	tw.tween_callback(func(): Au.play("cardflip", 1.1, -4)); tw.tween_property(n, "rotation:z", 0.0, .20).set_trans(Tween.TRANS_SINE); tw.parallel().tween_method(func(v: float): if is_instance_valid(n): n.position.y = y + sin(v * PI) * .11, 0.0, 1.0, .20)
func _slide(n: Node3D, to: Vector3, d := .22) -> void: var tw := create_tween().set_parallel(); tw.tween_property(n, "position:x", to.x, d); tw.tween_property(n, "position:z", to.z, d)
func clear_cards() -> void:
	for n: Node3D in cards: var tw := create_tween(); tw.tween_property(n, "position", Vector3(-1.5, .04, -.6), .24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); tw.tween_callback(n.queue_free)
	cards.clear()
static func split(v: float) -> Array: ## which chips make that much
	var o := []; for i in range(CHIP.size() - 1, -1, -1): while v >= CHIP[i] - .001 and o.size() < 14: o.append(i); v -= CHIP[i]
	return o
func pile(k: String, v: float, at: Vector3, r := .058) -> void: ## a stack of chips worth that, by name; nothing left takes it away
	if piles.has(k): piles[k].queue_free(); piles.erase(k)
	if v <= 0.0: return
	var n := Node3D.new(); vp.add_child(n); n.position = Vector3(at.x, .003, at.z); piles[k] = n; var l := split(v); var m := MK.new(); var h := .015
	for i in l.size(): var o := Vector3(sin(i * 2.7) * .003, i * h, cos(i * 1.9) * .003); var c := Color(CC[l[i]]).darkened(.18); m.cyl(o, o + Vector3(0, h * .92, 0), r, r, 20, c); for q in 6: var a := TAU * q / 6.0 + i; m.box(o + Vector3(cos(a) * r * .97, h * .46, sin(a) * r * .97), Vector3(.014, h * .9, .014), CREAM)
	var b := MeshInstance3D.new(); b.mesh = m.commit(Mats.toon()); n.add_child(b); var t := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * r * 2.02; t.mesh = q; t.rotation.x = -PI * .5; t.position.y = l.size() * h + .001; var mt := Cab.flat(Color.WHITE, chipart); mt.uv1_scale = Vector3(1.0 / CHIP.size(), 1, 1); mt.uv1_offset.x = l[-1] / float(CHIP.size()); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; t.material_override = mt; n.add_child(t)
	n.scale = Vector3(1, .3, 1); create_tween().tween_property(n, "scale", Vector3.ONE, .14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func sweep(k: String, to: Vector3) -> void:
	if not piles.has(k): return
	var n: Node3D = piles[k]; piles.erase(k); var tw := create_tween(); tw.tween_property(n, "position", to, .34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); tw.tween_callback(n.queue_free)
const MINE := Vector3(.0, .0, .95); const HOUSE := Vector3(0, .02, -.62)
func spend(v: float) -> bool:
	if G.s.flags.get("chips", 0) >= v: G.s.flags.chips -= v; msg = "VINNY'S CHIPS, NOT YOURS"; return true
	if G.s.cash < v: msg = "NOT ENOUGH CASH"; Au.play("no"); return false
	G.s.cash -= v; night -= v; G.s.stats.casino -= v; return true
func _give(h: Array) -> void: # a chip back in the hand; Vinny's go back as Vinny's
	if h[3]: G.s.flags.chips = G.s.flags.get("chips", 0) + h[1]
	else: paid(h[1])
func paid(v: float) -> void: if v > 0.0: G.s.cash += v; night += v; G.s.stats.casino += v
func bet(k: String, at: Vector3) -> void: ## put the chosen chip there
	var own: float = G.s.cash; if busy or stage != "bet": return
	if bets.get(k, 0.0) + chip > LIMIT[vip]: msg = "THE LIMIT'S %s ON THIS TABLE" % G.gbp(LIMIT[vip]); Au.play("no"); return
	if not spend(chip): return
	bets[k] = bets.get(k, 0.0) + chip; hits.append([k, float(chip), at, G.s.cash == own]); pile(k, bets[k], at); Au.play("chip", 1.0, 0); msg = "%s ON THE TABLE" % G.gbp(_all()); _buttons()
func _all() -> float:
	var t := 0.0; for k in bets: t += bets[k]
	return t
func undo() -> void:
	if hits.is_empty() or busy: return
	var h: Array = hits.pop_back(); bets[h[0]] -= h[1]; _give(h); pile(h[0], bets[h[0]], h[2]); if bets[h[0]] <= 0.0: bets.erase(h[0])
	Au.play("rake", 1.0, -2); _buttons()
func again() -> void: ## the same as last time
	if busy or not bets.is_empty(): return
	var c := chip; for h in last.get("hits", []): chip = int(h[1]); bet(h[0], h[2])
	chip = c; _buttons()
func finish(back: Dictionary, special := false) -> void: ## back: what each bet returns, stake included
	var got := 0.0; var put := _all(); for k in back: got += back[k]
	due = got; bets = bets.duplicate()
	last = {hits = hits.duplicate()}
	for k in bets: if back.get(k, 0.0) <= 0.0: sweep(k, HOUSE)
	if not await W(.35): return
	for k in back: if back[k] > 0.0: var h := hits.filter(func(q): return q[0] == k); pile(k, back[k], h[0][2] if not h.is_empty() else MINE)
	if got > put:
		_say(3 if special else 1); banner = [G.gbp(got), clock, got >= put * 8.0]; Au.play("rake")
		if got >= put * 8.0: Au.play("level", 1.0, -3)
		else: Au.play("good", 1.0, -5)
		if got >= put * 15.0: G.s.flags.jackpot = 1; Feats.check()
	elif got < put: _say(2); Au.play("rake", .85, -5)
	win = got; due = 0.0; paid(got); bets = {}; hits = []; G.add_xp("gambling", 6 + int(minf(60, put * .5))); G.s.needs.fun = clampf(G.s.needs.fun + (4 if got > put else 1), 0, 100); G.advance(2)
	if not await W(1.0): return
	for k in piles.keys(): sweep(k, MINE)

# ------------------------------------------------------------ the cloth
func P(x: float, z: float) -> Vector2: return Vector2((x + FW * .5) * PX, (z + FD * .5) * PX)
func T(c: Control, tx: String, p: Vector2, z: int, col := CREAM, rot := 0.0) -> void: var l := UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; c.draw_set_transform(p, rot); c.draw_string(UI.F_TITLE, Vector2(-l * .5, z * .36), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col); c.draw_set_transform(Vector2.ZERO)
func _arc(c: Control, o: Vector2, r: float, a: float, b: float, tx: String, z: int, col: Color) -> void: ## lettering round a curve
	var l := UI.F_TITLE.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var x := -l * .5
	for ch in tx: var cw := UI.F_TITLE.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var t := (a + b) * .5 - (x + cw * .5) / r; c.draw_set_transform(o + Vector2.from_angle(t) * r, t - PI * .5); c.draw_string(UI.F_TITLE, Vector2(-cw * .5, z * .36), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col); x += cw
	c.draw_set_transform(Vector2.ZERO)
func zone(c: Control, k: String, r: Rect2, col := Color(1, 1, 1, .85), fill := Color(0, 0, 0, 0)) -> void:
	c.draw_rect(r, fill); c.draw_rect(r, col, false, 5.0); if hot == k: c.draw_rect(r.grow(-3), Color(1, .9, .4, .28))
func _cloth(c: Control) -> void:
	var b := Color(CLOTH[kind]) if vip == 0 else (Color(CLOTH[kind]).darkened(.35) if vip == 1 else Color("15161f")); var sz := Vector2(FW, FD) * PX; c.draw_rect(Rect2(Vector2.ZERO, sz), b.darkened(.12))
	for i in 7: var k := 1.0 - i / 7.0; c.draw_set_transform(sz * Vector2(.5, .56), 0.0, Vector2(1.0, .62)); c.draw_circle(Vector2.ZERO, 1150.0 * k, b.darkened(.12).lerp(b.lightened(.10), (i + 1) / 7.0), true, -1, true); c.draw_set_transform(Vector2.ZERO)
	for y in 26: for x in 48: c.draw_circle(Vector2(x * 40.0 + (y % 2) * 20.0, y * 40.0), 2.0, Color(0, 0, 0, .10))
	c.draw_rect(Rect2(Vector2(16, 16), sz - Vector2(32, 32)), Color(GOLD, .75), false, 5.0); c.draw_rect(Rect2(Vector2(27, 27), sz - Vector2(54, 54)), Color(GOLD, .35), false, 2.0)
	match kind:
		"blackjack":
			var o := P(0, -1.10); for r in [592.0, 682.0]: c.draw_arc(o, r, .32, PI - .32, 64, Color(GOLD, .8), 4.0, true)
			_arc(c, o, 637, 0.0, PI, "BLACKJACK PAYS THREE TO TWO", 52, GOLD); _arc(c, o, 552, 0.0, PI, "THE HOUSE STANDS ON SEVENTEEN", 30, Color(CREAM, .75)); var p := P(0, .43); c.draw_circle(p, 74, Color(0, 0, 0, .16), true, -1, true); c.draw_arc(p, 74, 0, TAU, 48, GOLD, 6.0, true); c.draw_arc(p, 62, 0, TAU, 48, Color(GOLD, .5), 2.0, true); if bets.is_empty(): T(c, "BET", p, 40, Color(CREAM, .8))
		"baccarat":
			for q in _bz(): zone(c, q[0], q[1], GOLD, Color(q[3], .55)); T(c, q[0].to_upper(), q[1].get_center() - Vector2(0, 26), 66 if q[0] != "tie" else 56); T(c, q[2], q[1].get_center() + Vector2(0, 40), 28, Color(CREAM, .75))
			T(c, "PLAYER", P(-.62, -.44), 30, Color(CREAM, .5)); T(c, "BANKER", P(.48, -.44), 30, Color(CREAM, .5))
			for i in past.size(): var q := P(-1.30 + (i % 12) * .062, -.66 + (i / 12) * .07); c.draw_circle(q, 16, {"p": Color("3f7ad6"), "b": Color("e0404a"), "t": Color("3fae6a")}[past[i]], true, -1, true)
		"roulette": _rcloth(c)
		"craps": _ccloth(c)
		"poker":
			var o := P(0, -.08); c.draw_set_transform(o, 0, Vector2(1, .52)); c.draw_arc(Vector2.ZERO, 700, 0, TAU, 90, Color(GOLD, .7), 7.0, true); c.draw_set_transform(Vector2.ZERO); for i in 5: var q := P(-.50 + i * .25, -.13); c.draw_rect(Rect2(q - Vector2(70, 98), Vector2(140, 196)), Color(CREAM, .16), false, 4.0)
func redraw() -> void: cloth.again(); cloth.render_target_update_mode = SubViewport.UPDATE_ONCE
func touch(p: Vector2) -> Vector3: ## where on the cloth a finger is
	var q := p * Vector2(vp.size) / size; var o := cam.project_ray_origin(q); var d := cam.project_ray_normal(q); return o - d * (o.y / d.y)
func _gui_input(e: InputEvent) -> void:
	var p := Vector2.INF
	if e is InputEventScreenTouch and e.pressed: p = e.position
	elif e is InputEventMouseButton and e.button_index == 1 and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION: p = e.position
	if p == Vector2.INF: return
	for i in 4: if p.distance_to(_chip_at(i)) < 48.0 and stage == "bet" and kind != "poker": chip = chips[i]; Au.play("chips", 1.0 + i * .05, -2); return
	if busy: quick = true; return
	var v := touch(p); if absf(v.x) < FW * .5 and absf(v.z) < FD * .5: tapped(v)
func tapped(v: Vector3) -> void:
	match kind:
		"blackjack": if stage == "bet": bet("main", Vector3(0, 0, .43))
		"baccarat": for q in _bz(): if q[1].has_point(P(v.x, v.z)): var c: Vector2 = q[1].get_center() / PX - Vector2(FW, FD) * .5; bet(q[0], Vector3(c.x, 0, c.y + .10))
		"roulette": _rtap(v)
		"craps": for q in _cz(): if q[1].has_point(P(v.x, v.z)): _cbet(q)

# ------------------------------------------------------------ buttons and words
func _chip_at(i: int) -> Vector2: return Vector2(UI.margin() + 56 + i * 104, size.y - 66)
func _b(k: String, tx: String, slot: int, f: Callable, col := UI.PAPER, wd := 190.0) -> void:
	var b := UI.Btn.new(tx); b.size = Vector2(wd, 82); b.position = Vector2(size.x - UI.margin() - wd - slot * (wd + 8), size.y - 102); b.col = col; b.big = 32; b.pressed.connect(f); add_child(b); btns[k] = b
func _buttons() -> void:
	for k in btns: btns[k].queue_free()
	btns.clear(); redraw(); if stage == "bet" and not busy and kind != "poker":
		if not bets.is_empty() or (kind == "craps" and point > 0): _b("go", {blackjack = "DEAL", roulette = "SPIN", baccarat = "DEAL", craps = "THROW", brag = "DEAL", sicbo = "SHAKE", bigwheel = "SPIN", war = "DEAL"}[kind], 0, go, UI.CORAL)
		if not hits.is_empty(): _b("undo", "UNDO", 1, undo)
		elif not last.is_empty() and bets.is_empty(): _b("again", "SAME AGAIN", 0, again)
	elif stage == "play": _choices()
func _choices() -> void:
	if kind == "blackjack":
		var h: Array = hands[cur]; _b("hit", "HIT", 1, func(): chose.emit("hit"), UI.TEAL, 170.0); _b("stand", "STAND", 0, func(): chose.emit("stand"), UI.CORAL, 170.0)
		if h.size() == 2 and G.s.cash >= bets.main: _b("double", "DOUBLE", 2, func(): chose.emit("double"), UI.PAPER, 170.0); if hands.size() == 1 and mini(h[0][0], 10) == mini(h[1][0], 10): _b("split", "SPLIT", 3, func(): chose.emit("split"), UI.PAPER, 170.0)
	elif kind == "poker": _pbuttons()
func go() -> void:
	if busy: return
	quick = false; busy = true; win = 0.0; banner = []; _buttons(); Au.play("ok")
	match kind:
		"blackjack": await _blackjack()
		"roulette": await _roulette()
		"baccarat": await _baccarat()
		"craps": await _craps()
		_: await _more()
	if gone: return
	busy = false; stage = "bet"; quick = false; _buttons()
func _process(d: float) -> void:
	clock += d; line_t -= d; if hud == null: return
	hud.queue_redraw(); if vp.size != Vector2i(size * _sharp()) and size.x > 10: _aim(); _buttons()
	if wheel: _wspin(d)
func _hud() -> void:
	var m := UI.margin(); var s := size; var c := hud; var tx := func(t: String, p: Vector2, z: int, col: Color, mid := false) -> void: var l := UI.F_TITLE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var q := p - Vector2(l * .5 if mid else 0.0, 0); c.draw_string_outline(UI.F_TITLE, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 10, UI.INK); c.draw_string(UI.F_TITLE, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
	if kind != "poker" or stage == "sit": tx.call(NAME[kind], Vector2(m, 62), 50, CREAM)
	tx.call("%s%s" % [G.gbp(G.s.cash), "   TONIGHT %s%s" % ["+" if night > 0 else "-", G.gbp(absf(night))] if night != 0.0 else ""], Vector2(m, 98 if kind != "poker" or stage == "sit" else 48), 28, GOLD)
	var fr: float = G.s.flags.get("chips", 0); if fr > 0.0 and kind != "poker": tx.call("+ %s OF FREE CHIPS FROM VINNY, USED FIRST" % G.gbp(fr), Vector2(m, 128), 20, CREAM)
	if stage == "bet" and kind != "poker":
		for i in 4:
			var p := _chip_at(i); var on: bool = chips[i] == chip; var r := 50.0 if on else 40.0; c.draw_circle(p + Vector2(3, 5), r, Color(0, 0, 0, .4), true, -1, true); if on: c.draw_circle(p, r + 5, GOLD, true, -1, true)
			c.draw_texture_rect_region(chipart, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), Rect2(CHIP.find(chips[i]) * 160, 0, 160, 160), Color.WHITE if maxf(G.s.cash, G.s.flags.get("chips", 0)) >= chips[i] else Color(.5, .5, .5))
	if msg != "" and banner.is_empty():
		var l := UI.F_TITLE.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x; var x := s.x - m - l - 46; var y := s.y - 166.0; UI.bar(c, Rect2(x, y, l + 46, 48), Color(0, 0, 0, .86), 1, Color(GOLD, .9), .26); c.draw_string(UI.F_TITLE, Vector2(x + 20, y + 36), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, CREAM)
	if line_t > 0.0 and line != "":
		var a := clampf(line_t * 3.0, 0, 1); var l := UI.F_BOLD.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; var o := Vector2(s.x * .5 + 104, s.y * .20); c.draw_colored_polygon(PackedVector2Array([o + Vector2(-26, 34), o + Vector2(6, 14), o + Vector2(6, 36)]), Color(CREAM, a)); UI.bar(c, Rect2(o, Vector2(l + 44, 50)), Color(CREAM, a), 1, Color(CREAM, 0), .26); c.draw_string(UI.F_BOLD, o + Vector2(20, 35), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(UI.INK, a))
	for t in tags: var v: Vector3 = t[1]; var p := cam.unproject_position(v) * size / Vector2(vp.size); tx.call(t[0], p, t[2] if t.size() > 2 else 34, t[3] if t.size() > 3 else CREAM, true)
	if not banner.is_empty() and clock - banner[1] < 1.7: var k := clampf((clock - banner[1]) * 6.0, 0, 1); var z := int(lerpf(150, 96, k)); tx.call(banner[0], Vector2(s.x * .5, s.y * .5), z, GOLD, true)
	elif not banner.is_empty(): banner = []
var tags := [] # words hung over the table: [text, where, size, colour]

# ------------------------------------------------------------ blackjack
var hands := []; var them := []; var cur := 0; var nodes := []; var tn := []
func draw_() -> Array:
	if deck.size() < 40: deck = Pack.shoe(6, R)
	return deck.pop_back()
func _hx(h: int, i: int) -> Vector3: var n: int = hands[h].size(); var x0: float = 0.0 if hands.size() == 1 else [-.42, .42][h]; return Vector3(x0 + (i - (n - 1) * .5) * .125, 0, .155 + i * .004)
func _put(h: int) -> void:
	hands[h].append(draw_()); for i in nodes[h].size(): _slide(nodes[h][i], _hx(h, i))
	nodes[h].append(card(hands[h][-1], _hx(h, hands[h].size() - 1)))
func _btags(all := false) -> void:
	tags = []; for i in hands.size(): if not hands[i].is_empty(): var t := Pack.total(hands[i]); tags.append(["%d%s" % [t, " BUST" if t > 21 else ""], _hx(i, 0) + Vector3(-.21, 0, .02), 44, GOLD if i == cur and stage == "play" else CREAM])
	if not them.is_empty(): tags.append([str(Pack.total(them if all else them.slice(0, 1))), Vector3(-.30, 0, -.36), 44, CREAM])
func _blackjack() -> void:
	clear_cards(); hands = [[]]; nodes = [[]]; them = []; tn = []; cur = 0; msg = ""; tags = []
	for i in 2:
		_put(0); if not await W(.26): return
		them.append(draw_()); tn.append(card(them[i], Vector3(-.09 + i * .22, 0, -.36), i == 0)); if not await W(.26): return
	if not await W(.25): return
	_btags(); var nat := Pack.total(hands[0]) == 21
	if not nat:
		stage = "play"
		while cur < hands.size():
			if hands[cur].size() == 1: _put(cur); if not await W(.4): return
			_btags(); msg = "" if hands.size() == 1 else ["FIRST HAND", "SECOND HAND"][cur]
			if Pack.total(hands[cur]) >= 21: cur += 1; continue
			busy = false; _buttons(); busy = true; var a: String = await chose; if gone: return
			for k in btns: btns[k].visible = false
			match a:
				"hit": _put(cur); if not await W(.5): return
				"stand": cur += 1
				"double": if spend(bets.main): dbl[cur] = true; _put(cur); pile("dbl%d" % cur, bets.main, Vector3(.16 + cur * .13, 0, .43)); cur += 1; if not await W(.6): return
				"split":
					if spend(bets.main): hands = [[hands[0][0]], [hands[0][1]]]; nodes = [[nodes[0][0]], [nodes[0][1]]]; _slide(nodes[0][0], _hx(0, 0)); _slide(nodes[1][0], _hx(1, 0)); pile("split", bets.main, Vector3(.16, 0, .43)); if not await W(.4): return
			_btags()
	stage = "deal"; _buttons(); _turn(tn[1]); if not await W(.45): return
	_btags(true)
	if hands.any(func(h): return Pack.total(h) <= 21) and not nat:
		while Pack.total(them) < 17:
			them.append(draw_()); for i in tn.size(): _slide(tn[i], Vector3(-.09 + i * .22 - (them.size() - 2) * .07, 0, -.36))
			tn.append(card(them[-1], Vector3(-.09 + (them.size() - 1) * .22 - (them.size() - 2) * .07, 0, -.36))); if not await W(.6): return
			_btags(true)
	var b := Pack.total(them); var back := 0.0; var dn := them.size() == 2 and b == 21
	for i in hands.size():
		var a := Pack.total(hands[i]); var st: float = bets.main * (2.0 if dbl.has(i) else 1.0)
		if a > 21: msg = "BUST ON %d" % a
		elif nat: back += st if dn else st * 2.5; msg = "BLACKJACK EACH. PUSH" if dn else "BLACKJACK"
		elif dn: msg = "THE HOUSE HAS BLACKJACK"
		elif b > 21 or a > b: back += st * 2.0; msg = "HOUSE BUSTS" if b > 21 else "%d BEATS %d" % [a, b]
		elif a == b: back += st; msg = "PUSH"
		else: msg = "%d BEATS %d" % [b, a]
	var base: float = bets.main; if hands.size() > 1: bets.main *= 2.0
	for i in dbl: sweep("dbl%d" % i, HOUSE if back <= 0.0 else MINE); bets.main += base
	sweep("split", HOUSE if back <= 0.0 else MINE); dbl = {}; await finish({main = back}, nat and back > 0.0); tags = []; clear_cards(); hands = []; them = []
var dbl := {}; var due := 0.0

# ------------------------------------------------------------ baccarat
func _bz() -> Array: return [["player", Rect2(P(-1.05, .02), Vector2(.66, .42) * PX), "EVENS", Color("2f5fb0")], ["tie", Rect2(P(-.33, .02), Vector2(.66, .42) * PX), "8 TO 1", Color("2f8a5a")], ["banker", Rect2(P(.39, .02), Vector2(.66, .42) * PX), "19 TO 20", Color("c02a3a")]]
static func third(p: Array, b: Array, c = null) -> bool: ## whether the banker takes another
	var v := Pack.bac(b); if c == null: return v <= 5
	var t: int = c[0] if c[0] < 10 else 0
	return v <= 2 or (v == 3 and t != 8) or (v == 4 and t in [2, 3, 4, 5, 6, 7]) or (v == 5 and t in [4, 5, 6, 7]) or (v == 6 and t in [6, 7])
func _baccarat() -> void:
	clear_cards(); var p := []; var b := []; msg = ""; tags = []; var at := func(s: int, i: int) -> Vector3: return Vector3((-.86 if s == 0 else .24) + i * .235, 0, -.24)
	var show := func(): tags = [[str(Pack.bac(p)), Vector3(-1.10, 0, -.22), 60], [str(Pack.bac(b)), Vector3(.90, 0, -.22), 60]]
	for i in 2:
		p.append(draw_()); card(p[-1], at.call(0, i)); if not await W(.42): return
		b.append(draw_()); card(b[-1], at.call(1, i)); if not await W(.42): return
	show.call(); if not await W(.5): return
	if Pack.bac(p) < 8 and Pack.bac(b) < 8:
		var c = null
		if Pack.bac(p) <= 5: c = draw_(); p.append(c); card(c, at.call(0, 2), true, 1.0, .0); if not await W(.6): return
		show.call()
		if third(p, b, c): b.append(draw_()); card(b[-1], at.call(1, 2)); if not await W(.6): return
		show.call()
	var x := Pack.bac(p); var y := Pack.bac(b); var who := "player" if x > y else ("banker" if y > x else "tie"); msg = "%s   %d TO %d" % [who.to_upper(), maxi(x, y), mini(x, y)]; past.append(who[0]); if past.size() > 36: past.pop_front()
	var back := {}
	for k in bets:
		if k == who: back[k] = bets[k] * {player = 2.0, banker = 1.95, tie = 9.0}[k]
		elif who == "tie": back[k] = bets[k]
	hot = who; redraw(); await finish(back, who == "tie" and bets.has("tie")); hot = ""; tags = []; clear_cards()

# ------------------------------------------------------------ roulette
var wheel: Node3D; var ball: MeshInstance3D; var wa := 0.0; var wv := .5; var bt := -1.0; var bto := 0.0; var num := 0
const WX := -.97; const WZ := -.17; const GX := -.33; const GW := .118; const GH := .145; const GZ := -.40
func _wheel3d() -> void:
	var m := MK.new(); m.cyl(Vector3(0, 0, 0), Vector3(0, .055, 0), .475, .46, 48, Color("6b3418")); m.cyl(Vector3(0, .055, 0), Vector3(0, .062, 0), .46, .41, 48, Color("a8622c")); var b := MeshInstance3D.new(); b.mesh = m.commit(Mats.toon(.004)); b.position = Vector3(WX, 0, WZ); vp.add_child(b)
	wheel = Node3D.new(); wheel.position = Vector3(WX, .064, WZ); vp.add_child(wheel); var q := QuadMesh.new(); q.size = Vector2(.80, .80); var d := MeshInstance3D.new(); d.mesh = q; d.material_override = Cab.flat(Color.WHITE, wheelart); (d.material_override as StandardMaterial3D).texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; d.rotation.x = -PI * .5; wheel.add_child(d)
	var t := MK.new(); t.cyl(Vector3.ZERO, Vector3(0, .05, 0), .085, .03, 20, Color("d8a03a")); t.cyl(Vector3(0, .05, 0), Vector3(0, .10, 0), .014, .014, 10, Color("f0c050")); t.ball(Vector3(0, .11, 0), Vector3.ONE * .024, Color("ffe08a"), 12, 8); for i in 4: var a := TAU * i / 4.0; t.cyl(Vector3(0, .075, 0), Vector3(cos(a) * .075, .080, sin(a) * .075), .008, .008, 8, Color("f0c050")); t.ball(Vector3(cos(a) * .08, .081, sin(a) * .08), Vector3.ONE * .013, Color("ffe08a"), 8, 6)
	var tn_ := MeshInstance3D.new(); tn_.mesh = t.commit(Mats.toon(.003)); wheel.add_child(tn_); var bm := SphereMesh.new(); bm.radius = .0185; bm.height = .037; ball = MeshInstance3D.new(); ball.mesh = bm; ball.material_override = Cab.flat(Color("ffffff")); (ball.material_override as StandardMaterial3D).next_pass = Mats.ink(.004); vp.add_child(ball)
func _wspin(d: float) -> void:
	wa += wv * d; wheel.rotation.y = wa; var pocket := wa - TAU * WHEEL.find(num) / 37.0; var r := .255; var a := pocket; var y := .078 # a pocket's angle, seen from above, clockwise from the top
	if bt >= 0.0:
		bt += d * (2.5 if quick else 1.0); var k := clampf(bt / bto, 0, 1); var left_ := 1.0 - k; a = pocket + left_ * left_ * 26.0 + left_ * 5.0; var fall := smoothstep(.66, .92, k); r = lerpf(.435, .255, fall); y = lerpf(.092, .078, fall) + absf(sin(k * 60.0)) * .030 * (1.0 - smoothstep(.8, 1.0, k)) * smoothstep(.66, .74, k)
		if k >= 1.0: bt = -1.0
	ball.position = Vector3(WX - sin(a) * r, y, WZ - cos(a) * r)
func _cell(n: int) -> Rect2: ## a number's own box, in metres
	if n == 0: return Rect2(GX - .10, GZ, .10, GH * 3)
	return Rect2(GX + ((n - 1) / 3) * GW, GZ + (2 - (n - 1) % 3) * GH, GW, GH)
func _outside() -> Array:
	var o := []; for i in 3: o.append(["col%d" % (3 - i), Rect2(GX + 12 * GW, GZ + i * GH, .115, GH), "2:1"]); o.append(["doz%d" % (i + 1), Rect2(GX + i * 4 * GW, GZ + 3 * GH, 4 * GW, .125), ["1ST 12", "2ND 12", "3RD 12"][i]])
	for i in 6: o.append([["low", "even", "red", "black", "odd", "high"][i], Rect2(GX + i * 2 * GW, GZ + 3 * GH + .125, 2 * GW, .145), ["1 TO 18", "EVEN", "", "", "ODD", "19 TO 36"][i]])
	return o
func _rcloth(c: Control) -> void:
	var px := func(r: Rect2) -> Rect2: return Rect2(P(r.position.x, r.position.y), r.size * PX)
	for n in 37: var r: Rect2 = px.call(_cell(n)); var col := Color("1f9a55") if n == 0 else (Color("cf2438") if n in REDS else Color("15172a")); zone(c, "n%d" % n, r, CREAM, col); T(c, str(n), r.get_center(), 46, CREAM)
	for z in _outside():
		var r: Rect2 = px.call(z[1]); zone(c, z[0], r, CREAM, Color(0, 0, 0, .12)); var o := r.get_center()
		if z[2] != "": T(c, z[2], o, 34, CREAM)
		else: var w_ := Vector2(56, 32); c.draw_colored_polygon(PackedVector2Array([o - Vector2(w_.x, 0), o - Vector2(0, w_.y), o + Vector2(w_.x, 0), o + Vector2(0, w_.y)]), Color("cf2438") if z[0] == "red" else Color("15172a")); c.draw_polyline(PackedVector2Array([o - Vector2(w_.x, 0), o - Vector2(0, w_.y), o + Vector2(w_.x, 0), o + Vector2(0, w_.y), o - Vector2(w_.x, 0)]), CREAM, 4.0, true)
	for i in past.size(): var n: int = past[i]; var q := P(-1.34 + i * .088, .50); c.draw_circle(q, 25, CREAM, true, -1, true); c.draw_circle(q, 22, Color("1f9a55") if n == 0 else (Color("cf2438") if n in REDS else Color("15172a")), true, -1, true); T(c, str(n), q, 26)
func _rtap(v: Vector3) -> void:
	for z in _outside(): if z[1].has_point(Vector2(v.x, v.z)): var c: Vector2 = z[1].get_center(); bet(z[0], Vector3(c.x, 0, c.y)); return
	for n in 37:
		var r := _cell(n); if not r.has_point(Vector2(v.x, v.z)): continue
		var c := r.get_center(); if n == 0: bet("n0", Vector3(c.x, 0, c.y)); return
		var g := Vector2(v.x, v.z) - r.position; var col := (n - 1) / 3; var row := (n - 1) % 3; var dx := -1 if g.x < GW * .17 and col > 0 else (1 if g.x > GW * .83 and col < 11 else 0); var dz := 1 if g.y < GH * .17 and row < 2 else (-1 if g.y > GH * .83 and row > 0 else 0)
		var l := [n]; if dx != 0: l.append(n + dx * 3)
		if dz != 0: l.append(n + dz)
		if dx != 0 and dz != 0: l.append(n + dx * 3 + dz)
		l.sort(); bet("n" + "-".join(l.map(func(q): return str(q))), Vector3(c.x + dx * GW * .5, 0, c.y - dz * GH * .5)); return
static func rpays(k: String, n: int) -> float: ## what comes back for one, stake included
	if k.begins_with("n"): var l := Array(k.substr(1).split("-")); return 36.0 / l.size() if str(n) in l else 0.0
	if n == 0: return 0.0
	match k.substr(0, 3):
		"col": return 3.0 if (n - 1) % 3 + 1 == int(k.substr(3)) else 0.0
		"doz": return 3.0 if (n - 1) / 12 + 1 == int(k.substr(3)) else 0.0
	return 2.0 if {red = n in REDS, black = not n in REDS, even = n % 2 == 0, odd = n % 2 == 1, low = n < 19, high = n > 18}[k] else 0.0
func _roulette() -> void:
	msg = "NO MORE BETS"; num = R.randi() % 37; bt = 0.0; bto = 5.6; Au.play("ballroll", 1.0, -2); if dealer: dealer.play("serve", 1.2)
	var tk := 0.0
	while bt >= 0.0 and not gone: await get_tree().process_frame; tk -= get_process_delta_time(); var k := bt / bto; if tk <= 0.0 and k > .64: tk = .05 + k * .11; Au.play("die", randf_range(1.5, 2.0), -7)
	if gone: return
	past.append(num); if past.size() > 9: past.pop_front()
	msg = "%d %s" % [num, "GREEN" if num == 0 else ("RED" if num in REDS else "BLACK")]; hot = "n%d" % num; redraw(); var c := _cell(num).get_center(); tags = [[str(num), Vector3(WX, .1, WZ), 96, GOLD]]; if not await W(.6): return
	var back := {}; var st := false; for k in bets: var x := rpays(k, num); if x > 0.0: back[k] = bets[k] * x; st = st or x >= 36.0
	await finish(back, st); tags = []; hot = ""

# ------------------------------------------------------------ craps
var point := 0; var dice := []; var hold_ := {}
const BOX := [4, 5, 6, 8, 9, 10]; const PAY := {4: 1.8, 5: 1.4, 6: 1.166, 8: 1.166, 9: 1.4, 10: 1.8}; const TRUE_ := {4: 2.0, 5: 1.5, 6: 1.2, 8: 1.2, 9: 1.5, 10: 2.0}
func _more() -> void: pass ## the city's tables: src/games/salon.gd
func _dice3d(many := 2) -> void:
	for q in many:
		var m := MK.new(); var h := .040; m.box(Vector3.ZERO, Vector3.ONE * h * 2, Color("e8323c")); var face := [[Vector3.UP, 1], [Vector3.DOWN, 6], [Vector3.RIGHT, 3], [Vector3.LEFT, 4], [Vector3.BACK, 2], [Vector3.FORWARD, 5]]
		for f in face: var n: Vector3 = f[0]; var u := Vector3.RIGHT if absf(n.y) > .5 else Vector3.UP; var v := n.cross(u); for p in [[[0, 0]], [[-1, -1], [1, 1]], [[-1, -1], [0, 0], [1, 1]], [[-1, -1], [1, 1], [-1, 1], [1, -1]], [[-1, -1], [1, 1], [-1, 1], [1, -1], [0, 0]], [[-1, -1], [1, 1], [-1, 1], [1, -1], [-1, 0], [1, 0]]][f[1] - 1]: var o: Vector3 = n * h + u * p[0] * h * .5 + v * p[1] * h * .5; m.cyl(o, o + n * .0015, .0092, .0092, 12, Color.WHITE)
		var d := MeshInstance3D.new(); d.mesh = m.commit(Mats.toon(.003)); vp.add_child(d); d.position = Vector3(.95 + q * .11, .041, .50); d.rotation.y = q * .5; dice.append(d)
static func top(n: int, yaw: float) -> Basis: ## a die with that many on top
	var b: Basis = [Basis(), Basis(Vector3.RIGHT, -PI * .5), Basis(Vector3.BACK, PI * .5), Basis(Vector3.BACK, -PI * .5), Basis(Vector3.RIGHT, PI * .5), Basis(Vector3.RIGHT, PI)][n - 1]; return Basis(Vector3.UP, yaw) * b
func _cz() -> Array:
	var o := [["pass", Rect2(P(-1.30, .27), Vector2(1.60, .17) * PX), "PASS LINE", "EVENS"], ["dont", Rect2(P(-1.30, .10), Vector2(1.60, .15) * PX), "DON'T PASS", "EVENS, 12 PUSHES"], ["field", Rect2(P(-1.30, -.16), Vector2(1.60, .24) * PX), "FIELD", "3 4 9 10 11   2 AND 12 PAY DOUBLE"], ["seven", Rect2(P(.36, .10), Vector2(.40, .24) * PX), "ANY 7", "4 TO 1"], ["eleven", Rect2(P(.78, .10), Vector2(.40, .24) * PX), "YO 11", "15 TO 1"]]
	for i in 6: o.append(["p%d" % BOX[i], Rect2(P(-1.30 + i * .275, -.52), Vector2(.26, .34) * PX), str(BOX[i]), {4: "9 TO 5", 5: "7 TO 5", 6: "7 TO 6"}[BOX[i] if BOX[i] < 7 else 14 - BOX[i]]])
	return o
func _ccloth(c: Control) -> void:
	for z in _cz(): var r: Rect2 = z[1]; var small: bool = z[0] in ["seven", "eleven"] or z[0].begins_with("p") and z[0] != "pass"; zone(c, z[0], r, CREAM, Color("c02a3a", .5) if z[0] in ["pass", "field"] else Color(0, 0, 0, .15)); T(c, z[2], Vector2(r.get_center().x, r.get_center().y - (16 if not small else 30)), (52 if z[0] != "dont" else 42) if not small else (92 if z[0].begins_with("p") else 44), GOLD if z[0].begins_with("p") and z[0] != "pass" else CREAM); T(c, z[3], Vector2(r.get_center().x, r.end.y - 20), 24, Color(CREAM, .75))
	if point > 0: var r: Rect2 = _cz()[5 + BOX.find(point)][1]; var q := Vector2(r.get_center().x, r.position.y - 26); c.draw_circle(q, 34, CREAM, true, -1, true); T(c, "ON", q, 32, UI.INK)
	else: var q := P(.62, -.42); c.draw_circle(q, 34, UI.INK, true, -1, true); T(c, "OFF", q, 28)
func _cbet(z: Array) -> void:
	if z[0] in ["pass", "dont"] and point > 0: msg = "THE LINE IS SHUT UNTIL THE POINT'S DECIDED"; Au.play("no"); return
	if z[0].begins_with("p") and z[0] != "pass" and point == 0: msg = "NUMBERS OPEN ONCE THERE'S A POINT"; Au.play("no"); return
	var c: Vector2 = z[1].get_center() / PX - Vector2(FW, FD) * .5; bet(z[0], Vector3(c.x + (.0 if z[1].size.x < 300 else .55), 0, c.y))
static func cpays(k: String, a: int, b: int, pt: int): ## what one bet does on this throw: null, it stays where it is; otherwise what comes back for one
	var t := a + b
	match k:
		"seven": return 5.0 if t == 7 else 0.0
		"eleven": return 16.0 if t == 11 else 0.0
		"field": return 3.0 if t in [2, 12] else (2.0 if t in [3, 4, 9, 10, 11] else 0.0)
		"pass":
			if pt == 0: return 2.0 if t in [7, 11] else (0.0 if t in [2, 3, 12] else null)
			else: return 2.0 if t == pt else (0.0 if t == 7 else null)
		"dont":
			if pt == 0: return 0.0 if t in [7, 11] else (1.0 if t == 12 else (2.0 if t in [2, 3] else null))
			else: return 0.0 if t == pt else (2.0 if t == 7 else null)
	var n := int(k.substr(1)); return 0.0 if t == 7 else (1.0 + PAY[n] if t == n else null)
func _craps() -> void:
	var a := R.randi_range(1, 6); var b := R.randi_range(1, 6); msg = ""; var t := 0.0; var from := [Vector3(.35, .35, .95), Vector3(.45, .30, .98)]; var to := [Vector3(.62 + R.randf_range(-.08, .08), .041, -.22 + R.randf_range(-.06, .06)), Vector3(.86 + R.randf_range(-.06, .1), .041, -.30 + R.randf_range(-.08, .08))]; var ax := [Vector3(1, .3, .4).normalized(), Vector3(.8, -.5, .6).normalized()]; var end := [top(a, R.randf() * TAU), top(b, R.randf() * TAU)]; Au.play("whoosh", 1.1, -8); var bn := 0
	while t < 1.0 and not gone: # thrown, off the back wall, rolls to a stop
		await get_tree().process_frame; t = minf(1.0, t + get_process_delta_time() / 1.35 * (2.0 if quick else 1.0))
		for i in 2: var k := 1.0 - pow(1.0 - t, 2.2); var q: Vector3 = from[i].lerp(to[i], k); q.z -= sin(clampf(k * 1.15, 0, 1) * PI) * .34; q.y = maxf(.041, lerpf(from[i].y, .041, minf(1.0, t * 3.0))) + absf(sin(t * PI * 3.4 + i)) * .16 * pow(1.0 - t, 1.6); dice[i].position = q; dice[i].basis = end[i] * Basis(ax[i], pow(1.0 - t, 1.7) * 21.0)
		if int(t * 5.0) > bn: bn = int(t * 5.0); Au.play("die", 1.0 + randf() * .3, -2 - bn * 2)
	if gone: return
	var tot := a + b; tags = [[str(tot), Vector3(.74, .1, -.42), 96, GOLD]]; msg = {2: "SNAKE EYES", 3: "ACE DEUCE", 7: "SEVEN", 11: "YO ELEVEN", 12: "BOXCARS"}.get(tot, "%d%s" % [tot, " THE HARD WAY" if a == b else ""]); if not await W(.6): return
	var back := {}; var keep := {}; var kh := []
	for k in bets:
		var x = cpays(k, a, b, point); if x == null: keep[k] = bets[k]
		else: back[k] = bets[k] * x
	for h in hits: if keep.has(h[0]): kh.append(h)
	var was := point
	if point == 0 and tot in BOX: point = tot; msg = "THE POINT IS %d" % tot; line = "Point is %d. Make it again before a seven." % tot; line_t = 3.0
	elif point > 0 and tot == point: point = 0; msg = "%d. MADE THE POINT" % tot
	elif point > 0 and tot == 7: point = 0; msg = "SEVEN OUT"
	hits = hits.filter(func(h): return not keep.has(h[0])); var all := bets; bets = {}; for k in all: if not keep.has(k): bets[k] = all[k]
	redraw(); if not bets.is_empty():
		var held := {}; for k in keep: held[k] = piles.get(k); piles.erase(k)
		await finish(back, back.values().any(func(v): return v > 0.0) and tot in [2, 12, 11]); for k in held: if held[k]: piles[k] = held[k]
	bets = keep; hits = kh; tags = []; if was == 0 and point > 0 or not keep.is_empty(): last = {}

# ------------------------------------------------------------ hold'em, against whoever is in tonight
var seat := []; var board := []; var pot := 0.0; var bb := 2.0; var me := {}; var turn := -1; var toact := 0.0; var btn_ := 0; var buy := 0.0; var bn_ := []
func _seats() -> void:
	bb = [2.0, 10.0, 50.0, 1000.0][0 if chips[0] == 1 else (1 if chips[0] == 5 else (2 if vip < 2 else 3))]; stage = "sit"; msg = "%s TO SIT DOWN. BLINDS %s AND %s" % [G.gbp(bb * 40), G.gbp(bb * .5), G.gbp(bb)]; _b("go", "SIT DOWN", 0, _sit, UI.CORAL, 230.0)
	for f in folk: tags.append([f.name.to_upper(), f.h.position + Vector3(0, 1.02, .30), 26, CREAM])
func _sit() -> void:
	var b := minf(bb * 40, floorf(G.s.cash)); if b < bb * 10: msg = "YOU NEED AT LEAST %s" % G.gbp(bb * 10); Au.play("no"); return
	G.s.cash -= b; night -= b; buy = b; me = {me = true, name = "YOU", stack = b}; seat = [me]; for f in folk: seat.append({name = f.name, stack = bb * R.randi_range(25, 60), f = f, h = f.h}) 
	stage = "hand"; tags = []; while not gone and me.stack >= bb and seat.size() > 1: await _hand(); if gone: break
	if not gone: _cash_out(); stage = "sit"; seat = []; tags = []; _buttons(); msg = "CLEANED OUT" if me.stack < bb else "TABLE'S YOURS"; await W(1.6); left.emit()
func _cash_out() -> void: if not me.is_empty() and me.get("stack", 0.0) > 0.0: paid(me.stack); me.stack = 0.0
func _exit_tree() -> void: if kind == "poker": _cash_out()
func _sx(i: int) -> Vector3: return Vector3(0, 0, .20) if seat[i].has("me") else Vector3([-.95, 0.0, .95][folk.find(seat[i].f)], 0, [-.30, -.50, -.30][folk.find(seat[i].f)])
func _ptags(show := false) -> void:
	tags = []
	for i in seat.size():
		var s: Dictionary = seat[i]; var v := _sx(i); tags.append(["%s  %s" % [s.name.to_upper(), G.gbp(s.stack)], v + (Vector3(-.62, 0, .06) if s.has("me") else Vector3(0, .0, -.19)), 26, (GOLD if turn == i else CREAM) if not s.get("out", false) else Color(CREAM, .4)])
		if s.get("said", "") != "": tags.append([s.said, v + (Vector3(-.62, 0, -.04) if s.has("me") else Vector3(0, 0, .24)), 30, GOLD])
		if show and not s.get("out", false) and s.has("best"): tags.append([Pack.call_(s.best), v + (Vector3(.60, 0, .10) if s.has("me") else Vector3(0, 0, .33)), 26, CREAM])
	if pot > 0.0: tags.append(["POT  " + G.gbp(pot), Vector3(-.80, 0, -.13), 38, GOLD])
	if me.get("cards", []).size() == 2 and not me.get("out", false) and not show: var h := Pack.best(me.cards + board) if board.size() >= 3 else []; tags.append([Pack.call_(h) if not h.is_empty() else "", Vector3(.60, 0, .30), 28, CREAM])
func _bet(i: int, v: float) -> void: ## in goes the money
	var s: Dictionary = seat[i]; v = minf(v, s.stack); s.stack -= v; s.put = s.get("put", 0.0) + v; s.all = s.get("all", 0.0) + v; pot += v; pile("s%d" % i, s.put, _sx(i) + (Vector3(-.30, 0, -.02) if s.has("me") else Vector3(.17, 0, .10)), .046); Au.play("chips", 1.0, -3)
func _live() -> Array: return range(seat.size()).filter(func(i): return not seat[i].get("out", false))
func _hand() -> void:
	clear_cards(); for k in piles.keys(): sweep(k, HOUSE)
	seat = seat.filter(func(s): return s.stack >= bb); if seat.size() < 2 or not me in seat: return
	board = []; bn_ = []; pot = 0.0; deck = Pack.shoe(1, R); btn_ = (btn_ + 1) % seat.size(); var n := seat.size(); for s in seat: s.put = 0.0; s.all = 0.0; s.out = false; s.said = ""; s.erase("best"); s.cards = []; s.nodes = []
	busy = true; quick = false; _buttons(); msg = ""; _bet((btn_ + 1) % n, bb * .5); _bet((btn_ + 2) % n, bb); toact = bb
	for q in 2: for j in n: var i := (btn_ + 1 + j) % n; var s: Dictionary = seat[i]; s.cards.append(deck.pop_back()); s.nodes.append(card(s.cards[q], _sx(i) + Vector3((q - .5) * (.215 if s.has("me") else .09), 0, .06 if s.has("me") else 0.0), s.has("me"), 1.12 if s.has("me") else .62)); await W(.10)
	for street in 4:
		if gone: return
		if street > 0:
			for i in n: seat[i].put = 0.0; seat[i].said = ""; sweep("s%d" % i, Vector3(-.80, .02, -.02))
			toact = 0.0; if not await W(.3): return
			pile("pot", pot, Vector3(-.80, 0, -.02)); for q in [0, 3, 1, 1][street]: board.append(deck.pop_back()); bn_.append(card(board[-1], Vector3(-.50 + (board.size() - 1) * .25, 0, -.13))); if not await W(.24): return
		_ptags(); if _live().filter(func(i): return seat[i].stack > 0.0).size() > 1: await _round(street, (btn_ + (3 if street == 0 else 1)) % n)
		if gone: return
		if _live().size() == 1: break
	turn = -1; var l := _live(); if l.size() > 1:
		for i in l: seat[i].best = Pack.best(seat[i].cards + board); if not seat[i].has("me"): for c in seat[i].nodes: _turn(c); c.scale = Vector3.ONE * .8
		_ptags(true); if not await W(1.0): return
	var top_ := []
	for i in l:
		if top_.is_empty(): top_ = [i]
		elif l.size() > 1:
			var c := Pack.beats(seat[i].best, seat[top_[0]].best); if c > 0: top_ = [i]
			elif c == 0: top_.append(i)
	for i in seat.size(): sweep("s%d" % i, Vector3(-.80, .02, -.02))
	# nobody wins more off anyone than they put in themselves; what is over goes back
	var lim: float = top_.map(func(i): return seat[i].all).max(); for s in seat: if s.all > lim: s.stack += s.all - lim; pot -= s.all - lim
	for i in top_: seat[i].stack += pot / top_.size()
	var mine: bool = top_.any(func(i): return seat[i].has("me")); var nm: String = "YOU" if mine else (seat[top_[0]].name as String).to_upper(); msg = "%s %s %s" % [nm, "TAKE" if mine else "TAKES", G.gbp(pot / top_.size())] + (" WITH " + Pack.call_(seat[top_[0]].best) if l.size() > 1 else "")
	for s in seat: if s.has("h"): s.h.emote(.8 if seat[top_[0]] == s else (-.6 if s.all > bb * 6 else 0.0)); if seat[top_[0]] == s: s.h.play("cheer" if pot > bb * 20 else "idle")
	sweep("pot", _sx(top_[0])); Au.play("rake"); if mine: Au.play("good", 1.0, -5); banner = [G.gbp(pot / top_.size()), clock, false]
	G.add_xp("gambling", 8 + int(minf(40, me.all * .4))); G.advance(3); pot = 0.0; _ptags(l.size() > 1); if not await W(2.2): return
	for s in seat: if s.has("h"): s.h.play("idle"); s.h.emote(0.0)
	busy = false; stage = "play"; between = true; _buttons(); var a: String = await chose; between = false; busy = true; stage = "hand"; if a == "leave": _cash_out(); left.emit(); gone = true
var between := false
func _round(street: int, from: int) -> void:
	var n := seat.size(); var i := from; var left_ := _live().size(); var raises := 0
	while left_ > 0 and not gone:
		var s: Dictionary = seat[i]
		if not s.out and s.stack > 0.0:
			turn = i; s.said = ""; _ptags(); var owe: float = toact - s.put; var a := ["call"]
			if s.has("me"):
				stage = "play"; busy = false; msg = "%s TO CALL" % G.gbp(minf(owe, s.stack)) if owe > 0.0 else "YOUR TURN"; _buttons(); busy = true; var q = await chose; if gone: return
				a = q if q is Array else [q]; stage = "hand"; msg = ""; _buttons()
			else:
				if not await W(R.randf_range(.5, 1.1)): return
				a = _think(s, street, owe, raises)
			match a[0]:
				"fold": s.out = true; s.said = "FOLDS"; for c in s.nodes: _slide(c, Vector3(0, 0, -.62)); Au.play("cardput", .9, -4)
				"raise":
					var to: float = minf(toact + maxf(a[1], bb), s.put + s.stack); _bet(i, to - s.put); if s.put > toact: left_ = _live().size(); raises += 1
					toact = maxf(toact, s.put); s.said = "ALL IN" if s.stack <= 0.0 else ("RAISES TO " if owe > 0.0 or street == 0 else "BETS ") + G.gbp(s.put)
				_:
					if owe > 0.0: _bet(i, owe); s.said = "ALL IN" if s.stack <= 0.0 else "CALLS"
					else: s.said = "CHECKS"; Au.play("knock", 1.4, -14)
			_ptags(); if _live().size() == 1: turn = -1; return
		left_ -= 1; i = (i + 1) % n
	turn = -1
func _think(s: Dictionary, street: int, owe: float, raises: int) -> Array: ## what somebody does, and what their face does about it
	var f: Dictionary = s.f; var o := Pack.odds(s.cards, board, maxi(1, _live().size() - 1), R, 34); var price: float = owe / (pot + owe) if owe > 0.0 else 0.0; var bl: bool = R.randf() < f.bluff * (.5 if street == 0 else 1.0); var fair := 1.0 / _live().size()
	s.h.emote([[.0, .7, -.6], [.0, -.5, .5], [.0, .15, .8]][f.tell][1 if o > fair * 1.55 else (2 if bl and raises < 2 else 0)]); s.h.talk(.5)
	if raises < 3 and (o > fair * 1.6 or bl) and R.randf() < .75: return ["raise", snappedf(maxf(bb, pot * R.randf_range(.35, .8)), bb * .5)]
	if owe <= 0.0: return ["call"]
	return ["call"] if o > price * (1.25 - f.loose * .5) or (street == 0 and owe <= bb and R.randf() < f.loose + .35) else ["fold"]
func _pbuttons() -> void:
	if between: _b("next", "NEXT HAND", 0, func(): chose.emit("next"), UI.CORAL, 220.0); _b("leave", "CASH OUT", 1, func(): chose.emit("leave"), UI.PAPER, 220.0); return
	var owe: float = toact - me.put; var W_ := 172.0; _b("call", ("CALL " + G.gbp(minf(owe, me.stack))) if owe > 0.0 else "CHECK", 0, func(): chose.emit("call"), UI.TEAL, W_); if owe > 0.0: _b("fold", "FOLD", 1, func(): chose.emit("fold"), UI.CORAL, W_)
	if me.stack > owe: var h := snappedf(maxf(bb, pot * .5), bb * .5); _b("half", "HALF POT", 2, func(): chose.emit(["raise", h]), UI.PAPER, W_); _b("pot", "POT", 3, func(): chose.emit(["raise", maxf(bb, pot)]), UI.PAPER, W_); _b("all", "ALL IN", 4, func(): chose.emit(["raise", me.stack + 1.0]), UI.PAPER, W_)
