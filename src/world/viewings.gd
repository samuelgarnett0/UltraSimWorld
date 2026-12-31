class_name Viewings
extends Node3D
## Homes on the market this week, viewings in the diary, and what happens when you turn up to one.

const AREAS := { # block -> area
	Vector2i(0, 0): "Westham", Vector2i(1, 0): "Westham", Vector2i(0, 1): "Westham", Vector2i(1, 1): "Westham", Vector2i(2, 0): "Radipole", Vector2i(3, 0): "Radipole", Vector2i(2, 1): "Radipole", Vector2i(3, 1): "Radipole", Vector2i(4, 0): "Greenhill", Vector2i(4, 1): "Greenhill",
	Vector2i(0, 2): "Southill", Vector2i(1, 2): "Southill", Vector2i(0, 3): "Southill", Vector2i(1, 3): "Southill", Vector2i(0, 4): "Rodwell", Vector2i(1, 4): "Rodwell", Vector2i(2, 2): "Melcombe Regis", Vector2i(3, 2): "Melcombe Regis", Vector2i(2, 3): "Melcombe Regis", Vector2i(3, 3): "Melcombe Regis",
	Vector2i(4, 2): "The Esplanade", Vector2i(4, 3): "The Esplanade", Vector2i(4, 4): "The Esplanade", Vector2i(2, 4): "The Harbour", Vector2i(3, 4): "The Harbour"}
const ABOUT := {"Westham": "Cheap, loud, loyal. Keep your bike indoors.", "Radipole": "Hedges, hatchbacks and people who know your bin day.", "Greenhill": "Sea air and money. Mostly money.", "Southill": "Built in the fifties and proud of it.", "Rodwell": "Steep streets, big views, bigger parking rows.", "Melcombe Regis": "The old town. Pubs under your feet, gulls over your head.", "The Esplanade": "Front row for the bay. Priced like it.", "The Harbour": "Crooked cottages, straight prices.", "The Nothe": "Across the water, where it goes quiet."}
const HOURS := [10, 12, 14, 16, 18]
const FINDS := [ # what you do, what you find, how much it knocks off, xp skill
	["LIFT THE RUG", "Boards are soft. That's not a rug, it's a bandage.", 3.0], ["KNOCK ON THE WALL", "Hollow. Then wet. Walls shouldn't be wet.", 3.0], ["RUN THE TAPS", "Brown, then a cough, then nothing.", 2.0], ["OPEN THE CUPBOARD", "A smell older than you are.", 1.5],
	["LOOK AT THE BOILER", "It was serviced in 1998 by somebody called Nobby.", 3.5], ["CHECK THE FUSES", "Wire. They've used garden wire.", 3.0], ["SNIFF THE CORNER", "Fresh paint over an old problem.", 2.5], ["LOOK OUT THE BACK", "Next door has a drum kit. In the garden.", 1.5],
	["LIFT THE RUG", "Original boards, perfect underneath. Say nothing.", 0.0], ["KNOCK ON THE WALL", "Solid as a judge.", 0.0], ["LOOK AT THE BOILER", "Brand new. Still has the sticker on.", 0.0], ["LOOK OUT THE BACK", "You can see the sea if you lean. So lean.", 0.0]]
var w: World; var tob: Ped; var now := {} # the viewing you are standing in: {b, found, off}
var tk := 0.0

static func area_of(town: Town, b: Dictionary) -> String:
	if not b.has("area"):
		b.area = "The Nothe"; var bd := 1e9; var p := Bend.back(b.pos.x, b.pos.z)
		if p.y < 190.0:
			for k in AREAS: var r: Rect2 = town.lots[k]; var d := p.distance_to(p.clamp(r.position, r.end)); if d < bd: bd = d; b.area = AREAS[k]
	return b.area
## About sixty homes are for sale in any one week. Ones you have booked or offered on stay put.
func market() -> Array:
	var wk := int((G.s.day) / 7); var o := []
	for b in w.town.buildings:
		if b.price <= 0 or b.tier <= 0 or b.pos.z < TownMap.SEAM or b.kind == "flat" or G.s.props.has(str(b.id)): continue
		if hash([int(b.id), wk]) % 100 < (17 if b.tier < 5 else 40) or booked(b.id) or G.s.flags.has("deal%d" % b.id): o.append(b)
	return o
func diary() -> Array:
	if not G.s.has("views"): G.s.views = []
	return G.s.views
func booked(id: int) -> bool: return G.s.get("views", []).any(func(v): return int(v[0]) == id)
func clock() -> float: return G.s.day * 1440.0 + G.s.min
func when(v: Array) -> float: return int(v[1]) * 1440.0 + int(v[2]) * 60.0
static func day_name(d: int) -> String: return "TODAY" if d == int(G.s.day) else ("TOMORROW" if d == int(G.s.day) + 1 else ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"][G.weekday(d)])
func at_door(b: Dictionary) -> Array: # is there a viewing on at this house now?
	for v in G.s.get("views", []): if int(v[0]) == int(b.id) and clock() > when(v) - 30.0 and clock() < when(v) + 75.0: return v
	return []

func book(b: Dictionary) -> void:
	var it := []; var sl := []
	for d in 4:
		for hr: int in HOURS:
			var day := int(G.s.day) + d; if d == 0 and hr * 60 < G.s.min + 30: continue
			var cl := ""
			for v in diary(): if int(v[1]) == day and int(v[2]) == hr: cl = w.town.buildings[int(v[0])].addr
			sl.append([day, hr]); it.append({t = "%s  %d:00" % [day_name(day), hr], sub = "Clashes with " + cl if cl != "" else "Tobias is free", off = cl != ""})
	var i := await UI.menu("Book a viewing", it, {hue = UI.TEAL, sub = b.addr, cols = 2, w = .66}); if i < 0: return
	diary().append([int(b.id), sl[i][0], sl[i][1], false]); G.s.views.sort_custom(func(p, q): return when(p) < when(q)); Au.play("cash", 1.3); UI.toast("%s, %s %d:00" % [b.addr, day_name(sl[i][0]).capitalize(), sl[i][1]], UI.ACID); G.save()

func _process(dt: float) -> void:
	tk -= dt; if tk > 0.0 or not w or not w.live: return
	tk = .8; if G.s.get("views", []).is_empty(): _bye(); return
	var c := clock(); var near := {}
	for v in G.s.views.duplicate():
		var b: Dictionary = w.town.buildings[int(v[0])]; var t := when(v)
		if c > t + 75.0 and now.get("b", {}) != b: G.s.views.erase(v); G.s.flags.stood = int(G.s.flags.get("stood", 0)) + 1; UI.toast("Missed: %s. Tobias has sent a thumbs up. A cold one." % b.addr, UI.CORAL); continue
		if c > t - 60.0 and not v[3]: v[3] = true; G.s.flags.wp = [b.door.x, b.door.z]; G.s.flags.gps = "own"; UI.toast("Viewing at %d:00: %s. On your map." % [v[2], b.addr], UI.ACID); Au.play("ding")
		if c > t - 30.0 and c < t + 75.0: near = b
	if near.is_empty() or w.inside: _bye(); return
	if near.door.distance_to(w.player.global_position) < 70.0 and tob == null:
		tob = Ped.make(w, Interior.friend_look("tobias")); w.add_child(tob); tob.reset(); tob.state = "door"; var o: Vector3 = near.out; var sd := Vector3(-o.z, 0, o.x); var p: Vector3 = near.door + o * .5 + sd * 1.1; tob.global_position = Vector3(p.x, Town.height(p.x, p.z), p.z); tob.rotation.y = atan2(-o.x, -o.z); tob.h.play("phone"); tob.h.hold("phone"); tob.h.loosen().aim = w.player
	elif tob and near.door.distance_to(tob.global_position) > 5.0: _bye()
func _bye() -> void: if tob: tob.queue_free(); tob = null

# ---------------------------------------------------------------- inside
func enter(b: Dictionary) -> void:
	await UI.talk("TOBIAS HARTLEY", [["You came! Half of them don't.", "Mind the step. And the other step."], ["Shoes on is fine. Frankly, shoes on is wise.", "Have a wander. Open things. Everybody does."], ["Vendor's out. Keen to sell. I'd say very keen, but I'm a professional.", "Take your time. Not too much time."]].pick_random(), {look = Interior.friend_look("tobias"), col = Color("2f6f96")})
	_bye(); await w.go_in("home", {pos = b.door, out = b.out, name = b.addr}, b.tier, -1, false, true, b.id); var r := RandomNumberGenerator.new(); r.seed = hash([int(b.id), 77]); now = {b = b, off = 0.0, n = 0}
	var h := Human.make(Interior.friend_look("tobias"), 0); w.inside.add_child(h); h.position = w.inside.spawn + Vector3(1.5, 0, -.9); h.rotation.y = PI * .75; h.play("idle"); w.inside.people.append(h); h.loosen().aim = w.player
	w.inside.pts = w.inside.pts.filter(func(p): return p.act == "exit"); w.inside.pts.append({pos = h.position, label = "TALK TO TOBIAS", act = "viewtalk", r = 1.5})
	var bag := range(FINDS.size())
	for i in range(bag.size() - 1, 0, -1): var j := r.randi() % (i + 1); var q = bag[i]; bag[i] = bag[j]; bag[j] = q
	var used := []; var spots := w.inside.nooks(r)
	for i in bag:
		if used.size() >= 5 or spots.is_empty(): break
		if used.has(FINDS[i][0]): continue
		used.append(FINDS[i][0]); w.inside.pts.append({pos = spots.pop_front(), label = FINDS[i][0], act = "viewlook:%d" % i, r = 1.1})
	if b.has("back"): var sp: Vector3 = spots.pop_front() if not spots.is_empty() else Vector3(-w.inside.size.x * .3, 0, -w.inside.size.y * .4); w.inside.pts.append({pos = sp, label = "THE BACK WINDOW", act = "viewwin", r = 1.1})
	UI.pad.tip("Look round. Every fault you find is money off.", 5)
func look(i: int, d: Dictionary) -> void:
	var f: Array = FINDS[i]; w.inside.pts.erase(d); w.player.h.play("kneel" if i in [0, 4, 8, 10] else "use"); await get_tree().create_timer(.9).timeout; w.player.h.play("idle"); now.off += f[2]; now.n += 1; G.add_xp("business", 18); UI.toast(f[1] + ("  (-%.1f%%)" % f[2] if f[2] > 0 else ""), UI.CORAL if f[2] > 0 else UI.ACID)
func window(d: Dictionary) -> void:
	var b: Dictionary = now.b; var a: int = b.back.alarm; var i := await UI.menu("Back window", [{t = "LEAVE IT ON THE LATCH", sub = "Nobody will notice. Until they do", col = UI.CORAL}, {t = "JUST LOOKING"}], {hue = Color("5a4a96"), info = ["No alarm at all. Tobias calls it 'a blank canvas'.", "There's an alarm box outside. There is nothing in it. You check twice.", "The alarm's real, and it's on. The code's on a sticky note: 1-2-3-4."][a]})
	w.inside.pts.erase(d); if a == 2: G.s.flags.bells = true
	if i == 0: b.back.unlocked = true; G.s.flags["tr%d" % b.id] = int(G.s.day); G.add_xp("burglary", 30); UI.toast("Click.", UI.CORAL)
func talk() -> void:
	var b: Dictionary = now.b; var o := {look = Interior.friend_look("tobias"), col = Color("2f6f96"), choices = ["What's the area like?", "Why are they selling?", "Make an offer", "Not for me"]}; var i := await UI.talk("TOBIAS HARTLEY", ["So? Can you see yourself here? Can you see yourself being sick here? That's how you know."], o); o.erase("choices")
	match i:
		0: await UI.talk("TOBIAS HARTLEY", [ABOUT.get(area_of(w.town, b), "It's up and coming. It's been coming since 1986."), "Rough end, but it's got spirit." if b.dodgy else "Very low crime. Statistically. Since the statistics changed."], o)
		1: await UI.talk("TOBIAS HARTLEY", [["Divorce. She got the dog, he got the drains.", "They're moving to be near the grandchildren. Or away. One of them.", "Relocating to Southampton. Upper level, if you please. Got the letter and everything.", "He passed. Not here! Well. Not in this room."][int(b.id) % 4]], o); G.add_xp("charisma", 10)
		2: await offer(b)
		3: UI.toast("\"No problem. There's always another one.\"", UI.MUTE)
func offer(b: Dictionary) -> void:
	var p := G.prop_price(b); var tried: float = G.s.flags.get("low%d" % b.id, 0.0); var lim: float = 2.0 + float(hash([int(b.id), "lim"]) % 70) / 10.0 + float(now.get("off", 0.0)) + G.lvl("charisma") * .08 + G.lvl("business") * .08; var it := [{t = "THE ASKING PRICE", right = G.gbp(p)}]; var cuts := [0, 5, 10, 15, 20]
	for c: int in cuts.slice(1): it.append({t = "%d%% UNDER" % c, sub = ["", "Polite", "Cheeky", "Insulting", "They'd have to be desperate"][c / 5], right = G.gbp(snappedf(p * (1.0 - c / 100.0), 10)), off = tried > 0.0 and c >= tried})
	var i := await UI.menu("Your offer", it, {hue = UI.TEAL, sub = b.addr, look = Interior.friend_look("tobias"), info = "Faults found: %d. That gives you about %.0f%% to argue with." % [now.get("n", 0), now.get("off", 0.0)]}); if i < 0: return
	var cut: float = cuts[i]
	if cut > lim: G.s.flags["low%d" % b.id] = cut; G.add_xp("charisma", 14); await UI.talk("TOBIAS HARTLEY", ["(He makes a call. You hear laughing. It isn't his.)", "They say no. They said some other things as well."], {look = Interior.friend_look("tobias"), col = Color("2f6f96")}); return
	if cut > 0: G.add_xp("business", 30 + cut * 4); G.add_xp("charisma", 20 + cut * 2)
	G.s.flags["deal%d" % b.id] = p * (1.0 - cut / 100.0); await UI.splash("Offer accepted", "%s for %s" % [b.addr, G.gbp(G.prop_price(b))], UI.ACID, 1.8); await sign_(b)
func sign_(b: Dictionary) -> void:
	var p := G.prop_price(b); var dep := p * G.deposit(); var i := await UI.menu(b.addr, [{t = "BUY OUTRIGHT", right = G.gbp(p), off = not G.can_pay(p)}, {t = "MORTGAGE", sub = "Deposit now, about %s a week" % G.gbp(p * .011), right = G.gbp(dep), off = not G.can_pay(dep)}, {t = "SLEEP ON IT", sub = "The price holds until somebody else wants it"}], {hue = UI.TEAL, info = "Clean money only: %s available.\n\nLive in it, or let it for around %s a week. Council tax every Monday." % [G.gbp(G.s.cash + maxf(0, G.s.bank)), G.gbp(p * .015)]})
	if i < 0 or i == 2: return
	var first: bool = G.s.home < 0
	if G.buy_home(b, i == 1):
		G.s.views = diary().filter(func(v): return int(v[0]) != int(b.id)); w.refresh_car()
		if w.my_car: w.my_car.visible = false
		await UI.splash("Sold", b.addr + (". Goodbye, damp." if first else ""), UI.ACID, 2.4)
func left() -> void: # walked out of a viewing
	if now.is_empty(): return
	var id: int = now.b.id; now = {}; G.s.views = diary().filter(func(v): return int(v[0]) != id); G.advance(20)
