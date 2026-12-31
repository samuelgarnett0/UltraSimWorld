class_name Wardrobe
extends Control
## The changing room. Aethel stands in the shop (or at home) and every tap goes straight onto him: turn him with a finger, buy what you like, save whole outfits.
signal done
const PARTS := [["OUTFITS", ""], ["SAVED", ""], ["JACKET", "jacket"], ["PIPING", "trim"], ["T-SHIRT", "tee"], ["TROUSERS", "trousers"], ["TRAINERS", "trainers"], ["BAG", "bag"]]
const HAIR := [["CUT", "cut"], ["BEARD", "beard"], ["COLOUR", "hair"]]
const SALON := [["CUT", "cut"], ["COLOUR", "hair"], ["LIPS", "lips"], ["EYES", "lids"], ["CHEEKS", "cheeks"]]; const NAILS := [["HANDS", "nails"], ["FEET", "toes"]]; const FACE := ["lips", "lids", "cheeks"]; const VARNISH := ["nails", "toes"]
static var deal := [1.0, "", ""] # this salon's prices against the usual, and what it does cheaper
var kind := ""
var g := {}; var g0 := {}; var len_ := 1; var lens := []
var w: World; var shop := true; var hairdo := false; var was := {}; var fit := {}; var tab := 0; var tabs := []; var tiles := []; var scroll: ScrollContainer; var grid: GridContainer; var buy: UI.Btn; var keep: UI.Btn; var t := 0.0; var yaw := 0.0; var spin := 0.0; var over: Control; var quip := ""; var quip_t := 0.0; var drag := false; var origin := Vector3.ZERO; var back_to := Vector3.ZERO; var base_yaw := 0.0; var pop := 0.0

static func open(ww: World, in_shop := true, hair := false, kd := "") -> void:
	if not UI.auto.is_empty(): return
	if not hair: Outfit.put("own")
	deal = Trades.salon(ww) if hair and in_shop else [1.0, "", ""]; var m := Wardrobe.new(); m.w = ww; m.kind = kd; m.shop = in_shop; m.hairdo = hair; UI._open(m); Au.play("open"); await m.done; deal = [1.0, "", ""]; ww.cam_over = null; UI._close(m)
var coat0 := 0
static func owned(k: String, i: int) -> bool: return i == 0 or k in VARNISH and int(G.s.look.get("fit", {}).get(k, 0)) == i or not k in VARNISH and had(k, i)
static func had(k: String, i: int) -> bool: return int(G.s.look.get("fit", {}).get(k, 0)) == i or (G.s.get("own", []) as Array).has("%s%d" % [k, i]) or Look.FIT[k][i][2] == 0
static func cost(f: Dictionary) -> float: # only what is not already yours
	var c := 0.0
	for k in f: if not owned(k, int(f[k])): c += maxf(0.0, Look.FIT[k][int(f[k])][2]) * rate(k)
	return snappedf(G.haggle(c), 1)
static func rate(k: String) -> float: return float(deal[0]) * (.6 if k == deal[1] else 1.0)
static func unearned(f: Dictionary) -> bool: return f.keys().any(func(k): return Look.FIT[k][int(f[k])][2] < 0 and not owned(k, int(f[k]))) # a part that is not for sale

func _ready() -> void:
	if not UI.hush: UI.shush(); set_meta("held", true)
	mouse_filter = Control.MOUSE_FILTER_STOP; was = G.s.look.get("fit", {}).duplicate(); coat0 = int(was.get("jacket", 0)); fit = was.duplicate(); var p := w.player; back_to = p.global_position; if shop and w.inside and w.inside.stage != null: p.global_position = World.IN + w.inside.stage
	if w.inside: # stood on top of whatever is there, a box in a changing room or a rug, not in it
		var top := Seat.top(Seat.near(w.inside, Transform3D(Basis(), p.global_position - World.IN)), 0.0, 0.0, .34); if top > .004: p.global_position.y = World.IN.y + top
	p.h.flex.floor_y = p.global_position.y; p.h.flex.stair = {}; origin = p.global_position; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.hold(""); p.h.play("idle"); base_yaw = p.rotation.y; yaw = 0.0
	over = Control.new(); over.set_anchors_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.draw.connect(_paint); add_child(over)
	scroll = ScrollContainer.new(); scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scroll.scroll_deadzone = 14; scroll.get_v_scroll_bar().modulate.a = 0; add_child(scroll); grid = GridContainer.new(); grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 8); scroll.add_child(grid)
	g0 = G.s.hair.duplicate(); g = g0.duplicate(); len_ = maxi(0, Groom.level(int(g.c), g.cm)); var she: bool = int(G.s.look.get("sex", 0)) == 1
	if kind == "nails": parts = NAILS if she else NAILS.slice(0, 1)
	elif kind == "salon": parts = SALON if she else SALON.slice(0, 2)
	elif hairdo: parts = [HAIR[0], HAIR[2]] if she else HAIR
	elif shop: parts = PARTS
	else: parts = PARTS + (SALON.slice(2) if she else [["SHAVE", "beard"]])
	for i in parts.size(): var b := UI.Btn.new(parts[i][0]); b.big = 19; b.pressed.connect(_tab.bind(i)); add_child(b); tabs.append(b)
	if hairdo: for i in 3: var b := UI.Btn.new(Groom.LONG[i]); b.big = 17; b.pressed.connect(func(): len_ = i; Au.play("tick"); if int(g.c) != 12 and picked: _pick("cut", int(g.c)); _fill()); add_child(b); lens.append(b)
	buy = UI.Btn.new("WEAR IT"); buy.big = 25; buy.col = UI.ACID; buy.pressed.connect(_buy); add_child(buy); keep = UI.Btn.new("SAVE OUTFIT"); keep.big = 21; keep.pressed.connect(_keep); keep.visible = not hairdo; add_child(keep)
	UI._back(self, _leave); _cam(); _tab(0); _say((deal[2] if deal[2] != "" else "Have a seat. What are we doing?") if hairdo else "Mirror's there. Take your time. We shut at six." if shop else "Your own clothes. Mostly your own.")
func _say(s: String) -> void: quip = s; quip_t = 0.0
func _leave() -> void:
	G.s.look.fit = was
	if int(was.get("jacket", 0)) != coat0: G.s.look.bare = false # he walks out in it
	w.player.dress(); w.player.rotation.y = base_yaw; w.player.global_position = back_to; w.player.arm(); done.emit()
## Which bit of him the glass is on: "", "head", "hand" or "foot"
func near() -> String: var k: String = parts[tab][1]; return "hand" if k == "nails" else "foot" if k == "toes" else "head" if hairdo or k in FACE or k == "beard" else ""
func _cam() -> void: # look for the side with the most room, then stand him left of the panel
	var p := origin; var best := 0.0; var dir := Vector3.BACK
	for i in 12: var d := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 12.0); var hit := w.ray(p + Vector3(0, 1.2, 0), p + Vector3(0, 1.2, 0) + d * 5.0); var L: float = 5.0 if hit.is_empty() else (hit.position - p).length(); if L + d.z * .4 > best: best = L + d.z * .4; dir = d
	if shop and w.inside and w.inside.stage != null: dir = Vector3(-.12, 0, 1).normalized() if near() == "" else Vector3(.1, 0, 1).normalized(); best = 4.0
	var nr := near(); var dist: float = clampf(best - .35, 1.9, 3.7) if nr == "" else {head = 1.25, hand = 1.0, foot = .95}[nr]; var side := dir.cross(Vector3.UP); var tgt := p + Vector3(0, {head = 1.58, hand = 1.325, foot = .07}.get(nr, .92), 0) + (dir * .32 if nr == "hand" else Vector3.ZERO); var fv := 34.0 if dist > 3.0 else 44.0; if nr != "": fv = {head = 30.0, hand = 24.0, foot = 19.0}[nr]
	var hw := tan(deg_to_rad(fv * .5)) * dist * (size.x / maxf(1.0, size.y)); var sh := side * hw * (.38 if size.x > size.y * 1.15 else .30); var e := p + dir * dist + Vector3(0, {head = 1.62, hand = 1.37, foot = .42}.get(nr, 1.12), 0); w.cam_over = [Transform3D(Basis(), e - sh).looking_at(tgt - sh), fv]; base_yaw = atan2(-dir.x, -dir.z); w.player.rotation.y = base_yaw

func _tab(i: int) -> void:
	var was_feet: bool = parts[tab][1] == "toes"; tab = i; Au.play("tick"); _fill(); _cam(); w.player.h.play("nails" if near() in ["hand", "foot"] else "idle")
	if was_feet or parts[tab][1] in ["toes", "", "jacket", "trim", "tee"]: _show()
## What is in the mirror. For the feet, the shoes come off.
func _show() -> void:
	var l: Dictionary = G.s.look.duplicate(true); l.fit = fit.duplicate(); var pk: String = parts[tab][1]; if pk in ["", "jacket", "trim", "tee"] and not hairdo: l.bare = pk == "tee"; l.hood = false # T-shirts are seen with the coat off, coats with it on
	if parts[tab][1] == "toes": for i in Look.FIT.trainers.size(): if Look.FIT.trainers[i][0] == "Barefoot": l.fit.trainers = i
	w.player.h.build(Groom.wear(l, g))
func _fill() -> void:
	for c in grid.get_children(): c.queue_free()
	tiles = []; scroll.scroll_vertical = 0
	var pk: String = parts[tab][1]
	if pk == "cut": for i in ([14, 15] if int(G.s.look.get("sex", 0)) == 1 else []) + [0, 13, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]: _tile("cut", i)
	elif pk == "beard": for i in Groom.BEARDS.size(): _tile("beard", i)
	elif hairdo: for i in Look.FIT[pk].size(): _tile(pk, i)
	elif tab == 0: # the shop sells; the wardrobe at home holds what is his, and what he could still earn
		for i in Look.OUTFITS.size(): if shop or cost(Look.OUTFITS[i][2]) <= 0: _tile("*", i)
		if not shop: for i in Feats.LIST.size(): _tile("!", i)
	elif tab == 1:
		var S: Array = G.s.get("outfits", [])
		for i in S.size(): _tile("+", i)
	else: for i in Look.FIT[pk].size(): if not (Look.FIT[pk][i].size() > 4 and Look.FIT[pk][i][4].has("both") and Look.FIT[pk][i][2] == 0) and (int(G.s.look.get("sex", 0)) == 1 or not Look.hers(pk, i)) and (owned(pk, i) or (shop and Look.FIT[pk][i][2] > 0)): _tile(pk, i)
	for i in lens.size(): lens[i].visible = pk == "cut"; lens[i].col = UI.ACID if i == len_ else UI.PAPER; lens[i].queue_redraw()
	for i in tabs.size(): tabs[i].col = UI.ACID if i == tab else UI.PAPER; tabs[i].queue_redraw()
func _tile(k: String, i: int) -> void:
	var b := Tile.new(); b.k = k; b.i = i; b.own = self; b.flat = true; b.focus_mode = Control.FOCUS_NONE; b.mouse_filter = Control.MOUSE_FILTER_PASS; b.custom_minimum_size = Vector2(150, 92 if not k in ["cut", "beard"] else 178); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for n in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: b.add_theme_stylebox_override(n, StyleBoxEmpty.new())
	b.pressed.connect(_pick.bind(k, i)); grid.add_child(b); tiles.append(b)
func set_of(k: String, i: int) -> Dictionary:
	if k == "cut" or k == "beard": return {}
	if k == "*": return Look.OUTFITS[i][2]
	if k == "+": return G.s.outfits[i][1]
	if k == "!": return Feats.LIST[i][5]
	return {k: i}
func _pick(k: String, i: int) -> void:
	var f := set_of(k, i); for q in f: fit[q] = int(f[q])
	if k == "cut": picked = true; g.c = i; g.cm = Groom.CUTS[i][3][len_] # shown on him either way; whether it can be done today is another matter
	if k == "beard": shaved = i != int(g0.b) or g0.rest >= 1.0; g.mm = maxf(g0.mm, Groom.BEARDS[i][3]); g.rest = maxf(g0.rest, g.mm); Groom.shave(g, i)
	Au.play("whoosh", 1.25, -6); Au.play("ok"); pop = 1.0; spin = TAU; _show()
	if k in VARNISH or k in FACE: _say(["Oh, that's you.", "Suits you, that.", "Bit of colour. There we are.", "Hold still. ...Lovely.", "I'd wear that. I might."].pick_random()); w.player.h.express(["smirk", "smile"].pick_random()); spin = 0.0; return
	if k == "cut" or k == "beard":
		var dy := Groom.days(g0, i, len_) if k == "cut" else Groom.beard_days(g0, i); _say((Groom.CUTS if k == "cut" else Groom.BEARDS)[i][1] if dy == 0 else "That's how it would look. You need about %d more day%s of growth first." % [dy, "" if dy == 1 else "s"]); w.player.h.express(["smirk", "smile", "think"].pick_random()); return
	if k == "*": _say(Look.OUTFITS[i][1])
	elif k == "+": _say("An old favourite.")
	elif k == "!": _say(("%s, as long as you're wearing it." % Feats.LIST[i][3]) if Feats.got(Feats.LIST[i][0]) else ("%s to earn this one. %s while it's on." % [Feats.LIST[i][2], Feats.LIST[i][3]]))
	else: _say([["That's you, that is.", "Ooh. Bold.", "My ex had that. No, it's nice."], ["Hm. Turn round. ... Hm.", "Goes with your face.", "Very now. Whenever now is."]][randi() % 2].pick_random())
	w.player.h.flex.act(["dust", "roll", "nod", "stretch"].pick_random(), .8); w.player.h.express(["smirk", "smile", "think"].pick_random())
func _buy() -> void:
	if unearned(fit): UI.toast("You haven't earned that one yet.", UI.CORAL); Au.play("no"); return
	if wait() > 0: UI.toast("Not long enough yet. %d more day%s." % [wait(), "" if wait() == 1 else "s"], UI.CORAL); Au.play("no"); return
	var c := bill(); if c > 0 and not G.can_pay(c): UI.toast("You need " + G.gbp(c), UI.CORAL); Au.play("no"); return
	if c > 0: G.pay(c); G.add_xp("charisma", 15); G.s.needs.fun = minf(100, G.s.needs.fun + 12); Au.play("cash")
	if not G.s.has("own"): G.s.own = []
	for k in fit: var id := "%s%d" % [k, int(fit[k])]; if not k in VARNISH and not G.s.own.has(id): G.s.own.append(id) # varnish is paid for each time
	was = fit.duplicate()
	if c > 0 and shop and not hairdo: Outfit.kit().dirt.own = minf(Outfit.dirt("own"), 20.0) # some of it is new
	if picked or shaved or hairdo and shop and c > 0: # a cape, a pair of clippers and half an hour
		buy.off = true; mouse_filter = Control.MOUSE_FILTER_STOP; await UI.close_wipe(); var h := G.s.hair as Dictionary
		if picked: Groom.cut(h, int(g.c), len_, int(G.s.day))
		if shaved: Groom.shave(h, int(g.b))
		Groom.wear(G.s.look, h); g0 = h.duplicate(); G.s.look.fit = was; w.player.h.build(G.s.look); G.advance((25.0 if picked else 0.0) + (10.0 if shaved else 0.0) + (0.0 if picked or shaved else 35.0)); G.s.needs.hygiene = minf(100, G.s.needs.hygiene + 10)
		for i in 7: Au.play("tick", randf_range(1.5, 2.1), -4); await get_tree().create_timer(.13).timeout
		await UI.open_wipe(); w.player.h.flex.act("dust", .9); w.player.h.express("smile"); UI.toast("All done." if shop else "Shaved.", UI.ACID); G.save(); _leave(); return
	UI.toast("New threads." if c > 0 else "Changed.", UI.ACID); w.player.h.express("grin"); G.save(); _leave()
func _keep() -> void:
	if unearned(fit): UI.toast("You haven't earned that one yet.", UI.CORAL); Au.play("no"); return
	if cost(fit) > 0: UI.toast("Buy it first, then save it.", UI.CORAL); Au.play("no"); return
	if not G.s.has("outfits"): G.s.outfits = []
	for o in G.s.outfits: if o[1].keys().all(func(q): return int(o[1][q]) == int(fit.get(q, 0))): UI.toast("Already saved."); return
	if G.s.outfits.size() >= 12: G.s.outfits.pop_front()
	var ft := fit.duplicate(); for q in FACE + VARNISH + ["hair"]: ft.erase(q) # clothes only
	var nm := "Outfit %d" % (G.s.outfits.size() + 1)
	for o in Look.OUTFITS: if o[2].keys().all(func(q): return int(o[2][q]) == int(fit.get(q, 0))): nm = o[0]
	G.s.outfits.append([nm, ft]); UI.toast("Saved: " + nm, UI.ACID); G.save(); if tab == 1: _fill()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton: drag = e.pressed
	elif e is InputEventMouseMotion and drag: yaw += e.relative.x * .011; spin = 0.0
func _panel() -> Rect2: var pw := clampf(size.x * .44, 430, 760); return Rect2(size.x - pw, 0, pw, size.y)
func _process(d: float) -> void:
	t += d; quip_t += d; pop = maxf(0.0, pop - d * 2.6); var st := minf(absf(spin), d * 8.5 * clampf(absf(spin) / 1.6, .25, 1.0)); spin -= st; if spin > 0.0 or st > 0.0: yaw += st
	w.player.rotation.y = base_yaw + yaw; w.player.global_position = origin; w.player.h.flex.aim = null
	var P := _panel(); var m := UI.margin(); var x := P.position.x + 26; var wd := P.size.x - 26 - m * .6; var y := 96.0
	if hairdo:
		for i in tabs.size(): var b: UI.Btn = tabs[i]; b.size = Vector2(wd / 3 + 8, 46); b.position = Vector2(x + (i % 3) * wd / 3, y + (i / 3) * 46)
		y += 4.0 + 46.0 * ceilf(tabs.size() / 3.0)
		if parts[tab][1] == "cut":
			for i in 3: var b: UI.Btn = lens[i]; b.size = Vector2(wd / 3 + 8, 42); b.position = Vector2(x + i * wd / 3, y)
			y += 48.0
	else:
		var n := 5 if parts.size() > 8 else 4; for i in tabs.size(): var b: UI.Btn = tabs[i]; b.size = Vector2(wd / n + 8, 44); b.position = Vector2(x + (i % n) * wd / n, y + (i / n) * 44)
		y += 8.0 + 44.0 * ceilf(tabs.size() / float(n))
	scroll.position = Vector2(x, y); scroll.size = Vector2(wd, size.y - y - 84); grid.columns = 2 if wd < 520 or tab == 0 and wd < 660 else 3; var c := bill(); var dy := wait(); buy.t = ("NEEDS %d MORE DAY%s" % [dy, "" if dy == 1 else "S"]) if dy > 0 else (("WEAR IT" if not picked and not shaved else "DO IT") if c <= 0 else ("BUY " if not hairdo else "SIT DOWN  ") + G.gbp(c)); buy.off = dy > 0 or c > 0 and not G.can_pay(c)
	if unearned(fit): buy.t = "NOT EARNED YET"; buy.off = true
	buy.size = Vector2(wd * .54, 62); buy.position = Vector2(x + wd * .46, size.y - 74); keep.size = Vector2(wd * .46, 62); keep.position = Vector2(x, size.y - 74); buy.queue_redraw(); over.queue_redraw()
	if near() == "hand" and w.cam_over != null: # keep the glass on the fingers, however they breathe
		var sk: Skeleton3D = w.player.h.skel; var X := sk.global_transform; var hp := (X * sk.get_bone_global_pose(sk.find_bone("ha_l")).origin + X * sk.get_bone_global_pose(sk.find_bone("ha_r")).origin) * .5 + Vector3(0, .075, 0); var fw := Vector3(-sin(base_yaw), 0, -cos(base_yaw)); var eye := hp + fw * .80 + Vector3(0, .05, 0); var side := (hp - eye).cross(Vector3.UP).normalized(); var off := side * tan(deg_to_rad(12.0)) * .80 * (size.x / maxf(1.0, size.y)) * .40; w.cam_over = [Transform3D(Basis(), eye + off).looking_at(hp + off), 24.0]
	if size != _ls: _ls = size; _cam()
var _ls := Vector2.ZERO; var parts := []; var picked := false
## What the barber wants for what is in the mirror, and how many days he would rather you came back in.
func wait() -> int:
	var d := 0
	if picked and int(g.c) != 12: d = Groom.days(g0, int(g.c), len_)
	if int(g.b) != int(g0.b): d = maxi(d, Groom.beard_days(g0, int(g.b)))
	return d
func bill() -> float:
	var c := cost(fit)
	if picked: c += G.haggle(Groom.CUTS[int(g.c)][2] * rate("cut"))
	if shaved and shop: c += G.haggle(Groom.BEARDS[int(g.b)][2])
	return snappedf(c, 1)
var shaved := false
func _paint() -> void:
	var o := over; var P := _panel(); var e := 1.0 - pow(1.0 - clampf(t * 3.4, 0, 1), 3); var x := size.x - P.size.x * e; var m := UI.margin()
	if P.size.x * e < 48.0: return # not in yet
	o.draw_colored_polygon(PackedVector2Array([Vector2(x + 34, 0), Vector2(size.x + 2, 0), Vector2(size.x + 2, size.y), Vector2(x - 6, size.y)]), Color(0, 0, 0, .93)); o.draw_colored_polygon(PackedVector2Array([Vector2(x + 27, 0), Vector2(x + 34, 0), Vector2(x - 6, size.y), Vector2(x - 13, size.y)]), UI.ACID); UI.dots(o, Rect2(x + 60, size.y * .62, P.size.x, size.y * .4), Color(UI.TEAL, .16), 15)
	var ti := "THE NAIL BAR" if kind == "nails" else ("THE SALON CHAIR" if int(G.s.look.get("sex", 0)) == 1 else "THE BARBER'S CHAIR") if hairdo else ("CHANGING ROOM" if shop else "WARDROBE"); UI.bar(o, Rect2(0, 24, (m + UI.F_TITLE.get_string_size(ti, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x + 44) * e, 58), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(o, ti, Vector2(m, 67), 38, 5, [UI.PAPER], clampf(t * 3.0, 0, 1))
	if quip_t < 5.0: # what the assistant makes of it
		var a := clampf(quip_t * 6, 0, 1) * clampf((5.0 - quip_t) * 3, 0, 1); var s := quip.substr(0, int(quip_t * 46)); var qw := UI.F_BODY.get_string_size(quip, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 44; UI.bar(o, Rect2(0, size.y - 66, minf(m + qw, x - 30), 40), Color(0, 0, 0, .90 * a), 1, Color(UI.ACID, a)); o.draw_string(UI.F_BODY, Vector2(m, size.y - 39), s, HORIZONTAL_ALIGNMENT_LEFT, x - 60 - m, 20, Color(UI.PAPER, a))
	if pop > 0.0: var c := Vector2(x * .5, size.y * .52); for i in 9: var an := i * TAU / 9.0 + .3; var r0 := size.y * (.30 + (1.0 - pop) * .16); o.draw_line(c + Vector2(cos(an), sin(an)) * r0, c + Vector2(cos(an), sin(an)) * (r0 + size.y * .10 * pop), Color(UI.ACID, pop), 5.0, true)
	if tab == 1 and not hairdo and G.s.get("outfits", []).is_empty(): o.draw_string(UI.F_BODY, Vector2(scroll.position.x + 8, scroll.position.y + 34), "Nothing saved yet. Buy a look, then save it here.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UI.MUTE)

const HEADS := preload("res://assets/hero/cuts.webp"); const HERS := preload("res://assets/hero/cuts_g.webp");  const CHINS := preload("res://assets/hero/beards.webp")
class Tile extends Button:
	func _head() -> void: # a picture of the cut, its name, and whether there is enough hair for it
		var cut := k == "cut"; var on: bool = int(own.g.c) == i and own.picked if cut else int(own.g.b) == i; var dy := Groom.days(own.g0, i, own.len_) if cut else Groom.beard_days(own.g0, i); var e: Array = (Groom.CUTS if cut else Groom.BEARDS)[i]; var r := Rect2(Vector2(2, 2), size - Vector2(4, 4)); var ph := r.size.y - 50.0; var s := minf(r.size.x - 4.0, ph * 1.5)
		var src := Rect2(i * 144.0, own.len_ * 144.0, 144, 144) if cut else Rect2(i * 144.0, 0, 144, 144); var want := r.size.x / ph; var sh := 144.0 / maxf(1.0, want); var sw := 144.0 * minf(1.0, want); draw_texture_rect_region((Wardrobe.HERS if int(G.s.look.get("sex", 0)) == 1 else Wardrobe.HEADS) if cut else Wardrobe.CHINS, Rect2(r.position, Vector2(r.size.x, ph)), Rect2(src.position + Vector2((144.0 - sw) * .5, (144.0 - sh) * .30), Vector2(sw, sh)), Color(1, 1, 1) if dy == 0 else Color(.42, .48, .56))
		draw_rect(Rect2(r.position.x, r.position.y + ph, r.size.x, 50), Color("17414c") if on else Color("16222e")); draw_rect(r, UI.ACID if on else Color(1, 1, 1, .14), false, 3.0 if on else 1.5); var fs := 18
		while fs > 11 and UI.F_BOLD.get_string_size(e[0].to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 20: fs -= 1
		draw_string(UI.F_BOLD, Vector2(r.position.x + 10, r.end.y - 28), e[0].to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.PAPER); var free: bool = not own.shop; draw_string(UI.F_BOLD, Vector2(r.position.x + 10, r.end.y - 9), "NEEDS %d MORE DAY%s" % [dy, "" if dy == 1 else "S"] if dy > 0 else ("AT HOME" if free else G.gbp(G.haggle(e[2] * Wardrobe.rate(k)))), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UI.CORAL if dy > 0 else UI.ACID)
	var k := ""; var i := 0; var own: Wardrobe; var h := 0.0
	func _process(d: float) -> void: h = lerpf(h, 1.0 if button_pressed else 0.0, 1.0 - exp(-d * 20)); queue_redraw()
	func _draw() -> void:
		if size.x < 60.0: return
		if k == "cut" or k == "beard": _head(); return
		var f := own.set_of(k, i); var on: bool = f.keys().all(func(q): return int(own.fit.get(q, 0)) == int(f[q])); var nm: String = Look.OUTFITS[i][0] if k == "*" else (Feats.LIST[i][1] if k == "!" else G.s.outfits[i][0] if k == "+" else Look.FIT[k][i][0]); var c := Wardrobe.cost(f); var r := Rect2(Vector2(2, 2), size - Vector2(4, 4)); var sk := 12.0
		var q := PackedVector2Array([r.position + Vector2(sk, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(sk, 0), Vector2(r.position.x, r.end.y)]); draw_colored_polygon(q, Color("16222e").lerp(Color("1f4552"), h) if not on else Color("17414c")); var n := f.size(); var j := 0
		var cs := []
		for p in ["jacket", "trim", "tee", "trousers", "trainers", "bag", "hair", "lips", "lids", "cheeks", "nails", "toes"]: if f.has(p): cs.append(_col(p, int(f[p])))
		for col in cs: # swatches
			var a := r.position.x + sk + j * (r.size.x - sk) / cs.size(); var b := r.position.x + sk + (j + 1) * (r.size.x - sk) / cs.size(); var hh := r.size.y * .46; var dx := sk * .46
			if col[0].a > 0: draw_colored_polygon(PackedVector2Array([Vector2(a, r.position.y), Vector2(b, r.position.y), Vector2(b - dx, r.position.y + hh), Vector2(a - dx, r.position.y + hh)]), col[0])
			if col.size() > 1: for u in 4: var y := r.position.y + 5 + u * hh / 4.0; draw_line(Vector2(a - dx * u * .25 + 2, y), Vector2(b - dx * u * .25 - 2, y), col[1], 3.0 if n == 1 else 2.0)
			j += 1
		var pq := q.duplicate(); pq.append(q[0]); draw_polyline(pq, UI.ACID if on else Color(1, 1, 1, .14), 3.0 if on else 1.5, true); var fs := 18
		while fs > 11 and UI.F_BOLD.get_string_size(nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 26: fs -= 1
		draw_string(UI.F_BOLD, Vector2(r.position.x + 12, r.end.y - 28), nm.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.PAPER); draw_string(UI.F_BOLD, Vector2(r.position.x + 10, r.end.y - 9), ("EARNED" if Feats.got(Feats.LIST[i][0]) else str(Feats.LIST[i][2])) if k == "!" else ("YOURS" if c <= 0 else G.gbp(c)), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 18, 16 if k != "!" else 14, UI.ACID if k == "!" and Feats.got(Feats.LIST[i][0]) or k != "!" and c > 0 else UI.MUTE)
		if k == "!" and not Feats.got(Feats.LIST[i][0]): draw_colored_polygon(q, Color(.04, .07, .11, .42))
	func _col(p: String, n: int) -> Array:
		var e: Array = Look.FIT[p][n]
		if p in Wardrobe.FACE or p in Wardrobe.VARNISH: return [Color("f3cfae").lerp(Color(e[4].get("c", "f3cfae")), minf(1.0, float(e[4].get("a", 0.0)) + .1))]
		if p == "hair": return [Color(e[1][0]) if e[1].size() == 2 else Color("26304a"), Color(e[1][1]) if e[1].size() == 2 else Color("5b7ba8")]
		var sl: int = {jacket = 0, trim = 2, tee = 3, trousers = 4, trainers = 5, bag = 10}[p]; var c := Color(0, 0, 0, 0) if e[1].get(sl, "x") == "" else Color(e[1].get(sl, Hero.colours()[sl])); return [c, Color(e[3][2], .8)] if e.size() > 3 and e[3].size() > 2 else [c]
