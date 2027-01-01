class_name Famous
extends RefCounted
## What being known does to you: strangers want a photo, brands ring up, shops round it down, and a witness knows exactly who it was.
const SPOT := {tune = ["Oh my God. It's the guitar one. Sorry. Sorry! Can I get a photo?", "Play the one about the bus! No? A picture, then?"], song = ["You're the singer! My nan has you as her ringtone. Photo? For her?", "I cried at you. In a good way. Can we get a picture?"],
	joke = ["It's you! Table four! I was table five! Can I get a photo?", "Say the potholes one. Go on. All right, a picture then."], esp = ["You're off Towerline! My brother is going to be SICK. Photo?", "Group up! Ha. I said it to you. Can I have a picture?"],
	foot = ["That's the Anchors' number ten! Can I get a picture for the lad?", "You scored that. I was THERE. Photo?"], rug = ["You play for the Breakers! You're smaller up close. Photo?", "My shoulder hurt just watching you. Can we get a picture?"], cric = ["You're the one who hit it in the car park! Photo?"],
	"" = ["Are you off something? You're off something. Can I get a photo?", "I don't know who you are, but my mate's going mad over there. Picture?"]}
const HAPPY := ["That's my new profile picture. That's my whole personality now.", "My mum's going to frame that. She's going to frame it badly.", "You were actually nice! I'm telling everybody.", "I blinked. I'll say you blinked."]
const SAD := ["Oh. Right. No, that's fine. They said you were lovely.", "All right, superstar.", "Wow. OK."]
const DEALS := { # fame wanted, money, who rings, what for, what it costs you in time
	saus = [10.0, 60.0, "THE SALTY PLAICE", ["We want to name a battered sausage after you.", "It's the big one. It's an honour, is what it is. Sixty quid and all the scraps you can carry."], "Holding a sausage for a photograph", 40, 1.0],
	post = [22.0, 260.0, "FRESH & SAVE", ["We'd like your face on the trolleys. Just the handles. People will lean on you.", "Two hundred and sixty, and you smile like you mean it."], "Smiling next to some trolleys", 90, 2.0],
	fizz = [38.0, 900.0, "GULLSPRAY ENERGY", ["Hiiii! We love your whole thing. Drink this on camera and look like it worked.", "It's nine hundred. It's mostly pear. Don't have two."], "Drinking the same can eleven times", 150, 2.5],
	bets = [45.0, 1500.0, "DEAD CERT", ["Fifteen hundred to stand in front of a horse and say 'It's a dead cert'.", "Some people won't like you for it. Fifteen hundred, though."], "Standing in front of a horse", 90, -4.0],
	town = [60.0, 2600.0, "THE TOURIST BOARD", ["We want you on the big sign. 'WEYMOUTH: YOU KNOW, FROM THE THING.'", "It's a working title."], "Pointing at the sea, in different jumpers", 200, 4.0],
	lamp = [80.0, 6500.0, "THE MAYOR'S OFFICE", ["Would you turn the seafront lights on for us? Big button. It isn't wired to anything, there's a man called Colin.", "Six and a half thousand, and the sash is yours."], "Pressing a button that isn't wired to anything", 180, 6.0]}
static var fan: Ped; static var due := 60.0; static var left := 0.0
static func known() -> float: return 0.0 if Player.masked() else Gig.fame()
static func eyes() -> float: return 1.0 + maxf(0.0, known() - 10.0) * .005 ## how much further off a witness can swear it was him
static func shop() -> float: return 1.0 - minf(.12, maxf(0.0, Gig.fame() - 20.0) * .002) ## "go on, call it a tenner"
static func knock(t: float) -> void: ## a bit back off the bill
	var x := snappedf(t * (1.0 - shop()), .1); if x < .5 or randf() < .4: return
	G.s.cash += x; UI.toast("\"I've seen you! Go on, %s off.\"" % G.gbp(x), UI.TEAL)
static func forwhat() -> String:
	var by: Dictionary = Gig.state().get("by", {}); var k := ""; var m := 0.0
	for q in by: if float(by[q]) > m and SPOT.has(q): m = float(by[q]); k = q
	return k
static func tick(w: World, dt: float) -> void:
	if fan != null:
		left -= dt; if not is_instance_valid(fan): fan = null
		elif left <= 0.0 or not fan.state in ["stroll", "static"] or w.inside or w.outside_pos().distance_to(fan.global_position) > 14.0 or G.stars() > 0: _go(fan)
		elif fan.state == "stroll" and w.player.velocity.length() < .3: var to := w.player.global_position - fan.global_position; to.y = 0; if to.length() < 1.5: fan.away = fan.global_position; fan.turn = to.normalized()
		return
	due -= dt; if due > 0.0: return
	due = 6.0; if Gig.fame() < 10.0 or w.inside or w.player.car or w.rides.on or w.blocked() or G.stars() > 0 or Player.masked() or w.reports.size() > 0: return
	var pp := w.player.global_position
	for q in w.peds:
		if q.state != "walk" or q.cop or q.together or q == w.dazza or q.fid != "" or not q.visible: continue
		var d: float = q.global_position.distance_to(pp); if d < 3.0 or d > 11.0 or not w.eyes(q, pp, 12.0): continue
		come(w, q); return
static func come(w: World, q: Ped) -> void:
	var pp := w.player.global_position; var to := pp - q.global_position; to.y = 0; fan = q; left = 22.0; due = randf_range(150.0, 420.0) * clampf(1.6 - Gig.fame() * .012, .5, 1.5); q.away = pp - to.normalized() * 1.25; q.turn = to.normalized(); q.st = 0.0; q.state = "stroll"; q.h.express("joy"); q.said = 0.0; q.bark(SPOT[forwhat()], 4.0)
static func _go(q: Ped) -> void:
	fan = null; if q.state in ["stroll", "static", "chat"]: q.state = "walk"
static func ctx(q: Object) -> Array: return [["POSE FOR A PHOTO", "selfie", q, UI.ACID], ["NOT NOW", "noselfie", q, UI.PAPER]] if fan != null and q == fan else []
static func no(q: Ped) -> void: Gig.famed(-.5); q.said = 0.0; q.bark(SAD, 3.0); q.h.express("sad"); _go(q)
static func pose(w: World, q: Ped) -> void: ## shoulder to shoulder, one arm out, big smile
	var p := w.player; q.state = "chat"; left = 60.0; var f := -p.global_basis.z; f.y = 0; f = f.normalized(); var s := f.cross(Vector3.UP); var a := p.global_position + s * .52; var free := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.global_position + Vector3(0, .9, 0), p.global_position + Vector3(0, .9, 0) + f * 2.2, 1)).is_empty()
	if not free: f = -f; s = -s; p.rotation.y += PI; a = p.global_position + s * .52
	a.y = Town.height(a.x, a.z); q.global_position = a; q.rotation.y = atan2(-f.x, -f.z) + .22; p.rotation.y = atan2(-f.x, -f.z) - .12; p.velocity = Vector3.ZERO; p.h.play("idle"); q.h.play("idle"); p.h.emote(1.0); q.h.emote(1.0); q.h.express("joy"); p.h.express("smile"); UI.shush()
	var mid := (p.global_position + a) * .5; var c := mid + f * 1.45 + s * .12 + Vector3(0, 1.72, 0); w.cam_over = [Transform3D(Basis(), c).looking_at(mid + Vector3(0, 1.38, 0)), 44.0]
	if UI.auto.is_empty(): await w.get_tree().create_timer(.9).timeout
	Au.play("beep", 1.5, -8); if UI.auto.is_empty(): await w.get_tree().create_timer(.5).timeout
	Au.play("camera", 1.0, 2); var fl := ColorRect.new(); fl.color = Color.WHITE; fl.mouse_filter = Control.MOUSE_FILTER_IGNORE; fl.size = UI.size(); UI.add_child(fl); var tw := fl.create_tween(); tw.tween_property(fl, "modulate:a", 0.0, .55); tw.tween_callback(fl.queue_free)
	if UI.auto.is_empty(): await w.get_tree().create_timer(1.3).timeout
	w.cam_over = null; p.h.emote(0.0); p.h.express("rest"); if not is_instance_valid(q): fan = null; return
	Gig.famed(.6 * Perk.w("st_fee", 1.15)); G.add_xp("charisma", 8); G.s.needs.social = minf(100, G.s.needs.social + 5); q.said = 0.0; _go(q); q.bark(HAPPY, 3.4); q.h.express("smile")
# ------------------------------------------------------------ and the phone
static func offer() -> String: ## the best thing anybody would ring about today
	var F: Dictionary = G.s.flags.get_or_add("deals", {}); if int(F.get("last", -9)) > int(G.s.day) - 4: return ""
	var o := ""; for k in DEALS: if Gig.fame() >= DEALS[k][0] and int(F.get(k, -99)) <= int(G.s.day) - 35: o = k
	return o
static func ringing(w: World, k: String) -> void:
	var D: Array = DEALS[k]; G.s.flags.get_or_add("deals", {}).last = int(G.s.day)
	for i in 2: Au.play("beep", 1.1); await w.get_tree().create_timer(.35).timeout
	if await UI.menu("%s is ringing" % (D[2] as String).capitalize(), [{t = "ANSWER"}, {t = "LET IT RING"}], {hue = UI.BLUE}) != 0: return
	if await UI.talk(D[2], D[3], {col = UI.BLUE, choices = ["I'll do it", "Not for me"]}) != 0: return
	G.s.flags.deals[k] = int(G.s.day); await UI.pass_time(D[4], D[5], {energy = -6.0, fun = 3.0}); G.earn(D[1], false, true); Gig.famed(D[6]); G.add_xp("charisma", 40); await UI.report("That's a wrap", [["Paid into the bank", D[1]], ["Known as", Gig.RANK[Gig.rank()][1]]], UI.BLUE, "Your face is somewhere it wasn't this morning.")
