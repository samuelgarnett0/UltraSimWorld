class_name Doors
extends Node3D
## Front doors, back windows and garden fences. Somebody lives behind every one of them: knock, chat, deal, graft, lie or help yourself.

var w: World; var acts: Acts; var who_c := {}; var at_door := {} # {b, ped, hall}

# ---------------------------------------------------------------- who lives there
const FIRST := [["Alan", "Derek", "Gary", "Clive", "Tariq", "Ronnie", "Callum", "Marek", "Winston", "Nigel", "Dev", "Terry", "Liam", "Colin", "Ade", "Hugo", "Barry", "Kwame"], ["Maureen", "Sandra", "Precious", "Donna", "Agnieszka", "Bev", "Shanice", "Margaret", "Fatima", "Kerry", "Linda", "Jas", "Pauline", "Chloe", "Wendy", "Philippa", "Tina", "Mei"]]
const LAST := ["Pascoe", "Whitlock", "Adeyemi", "Boyle", "Hargreaves", "Kowalski", "Dench", "Rahman", "Tupper", "Cobb", "Loveday", "Sharma", "Pidgeon", "Fry", "Marsh", "Okonkwo", "Bagshaw", "Stubbs", "Legg", "Quick"]
## buys: what they would take off you. nerve: how likely they are to swing back. soft: how easily talked round. home: how likely to be in during a weekday.
const FOLK := {
	pensioner = {home = .92, nerve = .30, soft = .75, buys = "", money = .8, greet = ["If it's about the drains, I've already told them.", "You're not the usual meals lad.", "Is it raining? My knee says rain.", "I don't buy at the door, love. But you can stay and talk."], chat = ["She tells you about 1974 in full. It was, apparently, better.", "You see photographs of nine grandchildren. You are tested on their names.", "A biscuit is produced. Then a second biscuit."]},
	student = {home = .6, nerve = .35, soft = .45, buys = "green", money = .5, greet = ["Is it about the noise? We've stopped. Mostly.", "You the Deliveroo?", "Rent's Friday, mate, I swear.", "Shit. What time is it?"], chat = ["He's writing two thousand words on capitalism. Due yesterday.", "You agree the landlord is a prick. A bond forms.", "She asks if you think fish know they're wet. You talk for a while."]},
	grafter = {home = .25, nerve = .70, soft = .25, buys = "pills", money = .9, greet = ["What? I'm on nights.", "If you're selling, I'm not. If you're not, who are you?", "Make it quick, my tea's going cold.", "Yeah?"], chat = ["You get the full history of his van. It is a love story.", "Overtime's been cut. Knees are gone. Kids are alright, though.", "He's quietly funny, once he stops holding the door like a riot shield."]},
	tired = {home = .55, nerve = .50, soft = .50, buys = "pills", money = .7, greet = ["Shh. I've only just got them to sleep.", "Whatever it is, can it be Thursday?", "Oh god, is it bin day?", "Sorry about the state of me."], chat = ["Two under three. You hold the door while she drinks a whole hot tea. First since March.", "She laughs at something you said, then looks surprised that she did.", "You're told, at length, what is wrong with the school WhatsApp."]},
	hard = {home = .6, nerve = .92, soft = .10, buys = "powder", money = 1.1, greet = ["Who sent you?", "You've got three seconds, and I count quick.", "You lost, or stupid?", "I know your face. Why do I know your face?"], chat = ["He tells you about a man called Little Kev. You don't ask what happened to Little Kev.", "Turns out he breeds budgies. Forty of them. He's very gentle about it.", "He nods once. From him, that's a speech."]},
	posh = {home = .45, nerve = .25, soft = .40, buys = "powder", money = 2.2, greet = ["Tradesmen usually use the side.", "Is this about the planning objection?", "Oh. You're not Ocado.", "Yes? We're members of a scheme."], chat = ["You learn what a boot room is for. It's for boots.", "He's bored to death in there. You're the most interesting thing since the hedge.", "She says 'one' instead of 'I'. You start doing it too."]},
	copper = {home = .5, nerve = .85, soft = .05, buys = "", money = .9, greet = ["Twenty-six years on the force, and nobody ever knocks with good news.", "I'm retired. I'm not blind.", "Go on. Say it. I've heard them all."], chat = ["Ex-CID. He tells you which alarm boxes are fake. You nod like it's just interesting.", "He clocks your hands, your shoes and your pockets, then offers you a brew."]},
	odd = {home = .8, nerve = .40, soft = .55, buys = "green", money = .8, greet = ["You're early. The voices said four.", "Don't step on the mat. Step over the mat.", "Did the plates send you?", "Come closer. No. Too close."], chat = ["He has a map of Southampton with string on it. Some of the string makes sense.", "A mug on the shelf behind her turns, slowly, by itself. She shuts the door a bit.", "He swears the lighthouse blinks in Morse. You check later. It nearly does."]}}
const JOBS := [
	["Shift this sofa up two flights, would you?", "strength", 1, 26, 50, 40, "It didn't fit. Then it did. Nobody will ever move it again."], ["My lawn's a disgrace. Twenty quid says otherwise.", "fitness", 1, 22, 60, 34, "Stripes and everything. Next door are watching, furious."], ["The internet's gone. It's just gone.", "tech", 4, 30, 30, 46, "You turned it off and on again. You are now a wizard."], ["Can you get our Tyler through maths? He's no idea what a fraction is.", "academics", 6, 34, 60, 60, "Tyler gets it. Tyler nearly smiles. Tyler goes back to his phone."],
	["Could you walk him round the block? My hip's gone.", "fitness", 1, 14, 40, 26, "He pulled you into a hedge, a puddle and a stranger. Good boy."], ["I've a letter here from the council and I can't make head nor tail.", "law", 3, 24, 30, 44, "They'd overcharged her by four hundred pounds. Not any more."], ["Do me a tray bake for the church, I've run out of time and patience.", "cooking", 4, 24, 70, 48, "Lemon drizzle. There was a small fight over the corner piece."], ["Gutter's blocked. Mind the ladder, it's a bastard.", "fitness", 3, 28, 45, 36, "One tennis ball, two pounds of leaves and a gull that hates you."], ["I need somebody to sit with me while I ring my sister.", "charisma", 1, 15, 45, 50, "They hadn't spoken since 2009. They're having lunch Sunday."], ["Put these shelves up. The last bloke cried.", "strength", 2, 24, 50, 32, "Level. Actually level. She checks twice."]]
const KNOCKBACK := ["Not today, thank you.", "We're fine, thanks.", "No. Ta.", "I'm in the bath. I'm not. But no."]

func who(b: Dictionary) -> Dictionary:
	var id := int(b.id)
	if not who_c.has(id):
		var r := RandomNumberGenerator.new(); r.seed = hash(id * 131 + 7); var l := Look.random(r); var ks: Array = ["pensioner", "student", "grafter", "tired", "hard", "odd", "grafter", "tired"] if b.get("dodgy", false) or b.tier <= 1 else (["pensioner", "tired", "grafter", "posh", "copper", "odd", "tired", "pensioner"] if b.tier <= 3 else ["posh", "posh", "copper", "pensioner", "odd", "posh"])
		var k: String = ks[r.randi() % ks.size()]; if k == "pensioner": l.old = true; l.hair_col = 9 + r.randi() % 2
		elif l.get("old", false) and k in ["student", "tired"]: l.erase("old"); l.hair_col = r.randi() % 5
		var f: Array = FIRST[l.sex]; who_c[id] = {k = k, look = l, name = "%s %s" % [f[r.randi() % f.size()], LAST[r.randi() % LAST.size()]], dog = r.randf() < .24, sel = r.randi()}
	return who_c[id]
## Is anyone in right now, and are they awake? Settled for the day in four-hour stretches, so watching a house pays off.
func state(b: Dictionary) -> Dictionary:
	var p := who(b); var r := RandomNumberGenerator.new(); var h := G.h(); r.seed = hash([int(b.id), int(G.s.day), int(h / 4.0)]); var F: Dictionary = FOLK[p.k]; var night := h >= 22.5 or h < 6.0; var c: float = .93 if night else (F.home if h >= 9 and h < 17 and G.weekday() < 5 else .74)
	if G.s.flags.get("away%d" % b.id, -9) == G.s.day: c = 0.0
	var o := {home = r.randf() < c, asleep = night and r.randf() < .86, night = night}
	if w.turf.out(b) != null: o.home = Turf.two(b); o.asleep = false; o.back = true # one of them is out in the garden, and nobody is in two places at once
	return o
func like(b: Dictionary) -> float: return float(G.s.flags.get("k%d" % b.id, 0.0))
func warm(b: Dictionary, d: float) -> void: G.s.flags["k%d" % b.id] = clampf(like(b) + d, -5.0, 8.0)
func _today(b: Dictionary, k: String) -> bool: return int(G.s.flags.get("%s%d" % [k, b.id], -9)) == int(G.s.day)
func _mark(b: Dictionary, k: String) -> void: G.s.flags["%s%d" % [k, b.id]] = int(G.s.day)

# ---------------------------------------------------------------- at the front door
## Turns to the door, knocks, waits. The door opens onto a lit hallway with a real person standing in it.
func knock(b: Dictionary) -> void:
	var pl := w.player; var out: Vector3 = b.out; w.busyact = true; pl.velocity = Vector3.ZERO; pl.rotation.y = atan2(out.x, out.z); pl.h.play("knock", 1.0, true); await _t(.30); Au.play("knock", randf_range(.94, 1.06), -2); await _t(.95); pl.h.play("idle"); var p := who(b); var s := state(b)
	if p.dog and s.home: for i in 2: Au.play("bark", 1.0 + float(int(p.sel) % 5) * .12, -9); await _t(.42)
	else: await _t(.7)
	if not s.home or _today(b, "gone"):
		w.busyact = false; UI.toast("No answer. There's somebody out the back, by the sound of it." if s.get("back", false) else "Nobody in." if not p.dog else "Nobody in. No dog either.", UI.MUTE); G.s.flags["seen%d" % b.id] = int(G.s.day); return
	if s.asleep:
		w.busyact = false; UI.toast(["A light goes on upstairs. \"Do you know what TIME it is?\"", "\"Fuck off!\" says the letterbox.", "Somebody rolls over. Nobody comes down."].pick_random(), UI.CORAL); warm(b, -.5); return
	if like(b) <= -3.0: w.busyact = false; UI.toast("The chain goes on. \"I've told the police about you.\"", UI.CORAL); return
	await _open(b); w.busyact = false; await _greet(b); await _shut()
func _t(s: float) -> void: await get_tree().create_timer(s).timeout
func _open(b: Dictionary) -> void:
	var out: Vector3 = b.out; var dp: Vector3 = b.pos + out * (b.d * .5); var dx: Vector3 = b.door - dp; var side := Vector3(-out.z, 0, out.x); var face: Vector3 = dp + side * dx.dot(side); face.y = b.door.y
	var hall := Node3D.new(); add_child(hall); hall.global_transform = w.town.out_xf(face + out * .10, out); var pn := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.16, 2.24); qm.center_offset = Vector3(0, 1.12, 0); pn.mesh = qm; qm.orientation = PlaneMesh.FACE_Z; qm.flip_faces = true; var sm := ShaderMaterial.new(); sm.shader = Mats.shader("doorway"); pn.material_override = sm; hall.add_child(pn)
	var tone := RandomNumberGenerator.new(); tone.seed = int(b.id) * 37; sm.set_shader_parameter("paper", Color(["b9c9c2", "d9c9a8", "a9bccb", "c9b2a6", "cfd4c0", "b8a9bf"][tone.randi() % 6])); sm.set_shader_parameter("seed", tone.randf() * 9.0); sm.set_shader_parameter("lamp", 1.0 if G.h() > 16.5 or G.h() < 8.0 else .55)
	sm.set_shader_parameter("leaf", b.get("dc", Color("3f6f8a")))
	var q := Ped.make(w, who(b).look); w.add_child(q); q.reset(); q.state = "door"; q.fid = "door"; q.global_position = Vector3(face.x, Town.height(face.x, face.z) + .235, face.z) + out * .16; q.rotation.y = atan2(-out.x, -out.z); q.h.play("idle"); q.h.loosen().aim = w.player; q.h.flex.active = true; q.h.flex.feet = false
	at_door = {b = b, ped = q, hall = hall}; Au.play("unlock"); Au.play("dooropen", 1.0, -2); w.player.h.flex.aim = q; await _t(.45); q.h.flex.act("nod")
func _shut() -> void:
	if at_door.is_empty(): return
	var d := at_door; at_door = {}; if is_instance_valid(d.hall): d.hall.queue_free(); Au.play("door", .95)
	if is_instance_valid(d.ped) and d.ped.state == "door": d.ped.queue_free()
	w.player.h.flex.aim = null

func _greet(b: Dictionary) -> void:
	var p := who(b); var F: Dictionary = FOLK[p.k]; var nm: String = p.name.to_upper(); var o := {look = p.look, col = Color("2f6f96")}; var lk := like(b); var first: bool = not G.s.flags.has("met%d" % b.id); G.s.flags["met%d" % b.id] = true
	var hello: String = F.greet[randi() % F.greet.size()] if lk < 1.5 else ["You again! Good.", "%s! Shoes off." % ("Aethel" if randf() < .5 else "Trouble"), "Kettle's on. Coming in?", "I was just talking about you. Nicely."].pick_random()
	if randf() < .16 and not _today(b, "ev"): _mark(b, "ev"); if await _happening(b, p, o): return
	var holding: bool = G.s.stash.values().any(func(v): return v > 0); var ch := ["Just wanted a chat.", "Any odd jobs going?", "I've got something you might like." if holding else "I'm from the council. Routine check.", "Something worse..."]
	if lk >= 3.0: ch[0] = "Go in for a cuppa"
	o.choices = ch; var i := await UI.talk(nm, [hello], o); o.erase("choices")
	match i:
		0:
			if lk >= 3.0: G.s.needs.social = minf(100, G.s.needs.social + 26); G.s.needs.hunger = minf(100, G.s.needs.hunger + 18); await UI.pass_time("Tea, biscuits, gossip", 40, {social = 10.0}); warm(b, .5); UI.toast("%s would do anything for you." % p.name.split(" ")[0] if like(b) > 5 else "That was nice, actually.", UI.TEAL); G.add_xp("charisma", 26); await _favour(b, p, o); return
			if _today(b, "ch"): await UI.talk(nm, ["You've been. I've got things on the hob."], o); return
			_mark(b, "ch"); var good: bool = randf() < .42 + G.lvl("charisma") * .012 + F.soft * .3; await UI.talk(nm, [(F.chat as Array).pick_random() if good else KNOCKBACK.pick_random()], o); warm(b, 1.0 if good else -.1); G.s.needs.social = minf(100, G.s.needs.social + (12 if good else 3)); G.add_xp("charisma", 24 if good else 9); G.advance(12 if good else 3)
			if good: UI.toast("%s %s" % [p.name.split(" ")[0], "likes you" if like(b) < 3 else "counts you as a friend"], UI.TEAL)
		1: await _job(b, p, o)
		2:
			if holding: await _sell(b, p, o)
			else: await _con(b, p, o)
		3: await _worse(b, p, o)

## A friend gives you things to do with trust: a spare key, a tip, a hot meal.
func _favour(b: Dictionary, p: Dictionary, o: Dictionary) -> void:
	if like(b) < 5.0 or G.s.flags.has("key%d" % b.id): return
	G.s.flags["key%d" % b.id] = true; await UI.talk(p.name.to_upper(), ["Here. Spare key. In case I lock myself out, or die.", "Don't make me regret it."], o); UI.toast("You have a key to %s" % b.addr, UI.ACID)

func _job(b: Dictionary, p: Dictionary, o: Dictionary) -> void:
	var nm: String = p.name.to_upper()
	if _today(b, "job") or p.k == "hard" and like(b) < 1.0 or randf() < .22 - like(b) * .1: await UI.talk(nm, ["Nothing today. Try next week." if p.k != "hard" else "I've got people for that. They don't knock."], o); _mark(b, "job"); return
	_mark(b, "job"); var j: Array = JOBS[int(p.sel + G.s.day) % JOBS.size()]; if p.k == "student" and j[1] == "cooking": j = JOBS[0]
	var pay: float = snappedf(j[3] * (.8 + FOLK[p.k].money * .35) * randf_range(.9, 1.15), 1); o.choices = ["Go on then. %s." % G.gbp(pay), "Another time."]; var i := await UI.talk(nm, [j[0]], o); o.erase("choices")
	if i != 0: return
	if G.lvl(j[1]) < j[2]: await UI.talk(nm, ["You've no idea what you're doing, have you, love?", "Come back when you've practised."], o); UI.toast("Needs %s level %d" % [DB.SKILLS[j[1]][0], j[2]], UI.MUTE); return
	await UI.pass_time("Odd job: " + b.addr, j[4], {fun = -2.0}); G.earn(pay); G.add_xp(j[1], j[5]); warm(b, 1.2); UI.toast(j[6], UI.TEAL); G.s.stats["odd"] = G.s.stats.get("odd", 0) + 1

func _sell(b: Dictionary, p: Dictionary, o: Dictionary) -> void:
	var nm: String = p.name.to_upper(); var F: Dictionary = FOLK[p.k]; var ks := DB.DRUGS.keys(); var it := []
	if p.k == "copper": await UI.talk(nm, ["Son. I did twenty-six years in CID."], o); G.commit("Supplying controlled drugs", 2.4); warm(b, -4); UI.toast("He's already dialling.", UI.CORAL); return
	if p.k == "pensioner" and randf() < .6: await UI.talk(nm, ["Is it for arthritis?", "Oh. OH. Well. Go on then, just the once."] if randf() < .4 else ["I'll have you know I was at Woodstock.", "This is dreadful. No thank you."], o)
	for k in ks: it.append({t = DB.DRUGS[k][0].to_upper(), sub = "You're holding %d%s" % [G.s.stash[k], "   They want this" if F.buys == k else ""], right = G.gbp(acts._sell(k) * (1.18 if F.buys == k else .95)), off = G.s.stash[k] <= 0 or G.lvl("dealing") < DB.DRUGS[k][3]})
	var i := await UI.menu("On the doorstep", it, {hue = Color("3aa84a"), look = p.look, anim = "idle", sub = p.name}); if i < 0: return
	var k: String = ks[i]; var keen: bool = F.buys == k
	if not keen and randf() < .55 - like(b) * .06: await UI.talk(nm, [["You WHAT?", "At my front DOOR?", "I've got kids in here!"].pick_random()], o); warm(b, -2.0); if randf() < .5: w.crime("Supplying controlled drugs", 1.2, 20); return
	if _today(b, "deal"): await UI.talk(nm, ["I've still got some from earlier. Steady on."], o); return
	_mark(b, "deal"); var n := mini(G.s.stash[k], 1 + randi() % (4 if keen else 2)); G.s.stash[k] -= n; G.earn(snappedf(acts._sell(k) * n * (1.18 if keen else .95), 1), true); G.s.stats.deals += 1; G.add_xp("dealing", (18 + DB.DRUGS[k][2] * .35) * n); warm(b, .8); UI.toast(["\"Same time next week?\"", "\"You never saw me.\"", "\"Text first next time. The curtains twitch.\""].pick_random(), Color("5fd35f")); if randf() < .08: w.crime("Supplying controlled drugs", 1.0, 16)

func _con(b: Dictionary, p: Dictionary, o: Dictionary) -> void:
	var nm: String = p.name.to_upper(); var F: Dictionary = FOLK[p.k]; o.choices = ["Meter reading. Two minutes.", "There's been a gas leak.", "You've won something. Ish.", "Actually, forget it."]; var i := await UI.talk(nm, ["Council? At this hour?" if G.h() > 18 else "Council? Where's your badge?"], o); o.erase("choices"); if i == 3: return
	var c: float = .18 + F.soft * .42 + G.lvl("charisma") * .011 + [.05, .0, -.08][i] + (.12 if G.s.flags.has("edge_cheer") else 0.0)
	if p.k == "copper": c = .03
	G.add_xp("charisma", 14)
	if randf() > c: await UI.talk(nm, [["Funny. You wrote 'council' on your hand.", "I'll ring them, then, shall I? Shall I?", "Nice try, sunshine."].pick_random()], o); warm(b, -2.5); if randf() < .4: w.crime("Fraud by false representation", 1.0, 40); return
	await UI.talk(nm, ["Oh. Right. You'd better come in, then. I'll put the kettle on."], o); await _shut(); G.add_xp("charisma", 40); await enter(b, "con")

func _worse(b: Dictionary, p: Dictionary, o: Dictionary) -> void:
	var nm: String = p.name.to_upper(); var F: Dictionary = FOLK[p.k]; var armed: bool = G.s.weapon != ""; o.choices = ["Wallet. Now." if armed else "Give me what you've got.", "Shove past them", "Hit them", "Nothing. Have a nice day."]; var i := await UI.talk(nm, ["Something... what?"], o); o.erase("choices"); if i == 3: warm(b, -.3); return
	warm(b, -5.0); var q: Ped = at_door.ped; var scare: float = .32 + (.34 if armed else 0.0) + (.16 if Player.masked() else 0.0) + G.lvl("brawling") * .008 + Perk.p("br_name", .12) - F.nerve * .42
	match i:
		0:
			if randf() < scare: q.h.play("handsup"); await UI.talk(nm, [["Take it. Take it. Just go.", "Please. My kids are upstairs.", "There's not much. Please."].pick_random()], o); G.earn(snappedf(randf_range(18, 85) * F.money * (1.0 + b.tier * .25), 1), true); G.add_xp("holdups", 46 + b.tier * 14); G.s.stats.holdups += 1; _mark(b, "gone"); w.crime("Robbery", 2.4, 30); await _shut()
			else: await UI.talk(nm, [["On MY doorstep?", "Do you know who I AM?", "Right. RIGHT."].pick_random()], o); _loose(b, q); w.crime("Attempted robbery", 1.4, 24)
		1:
			if randf() < scare + .12: Au.play("slam"); w.player.h.play("push"); await _t(.4); G.add_xp("brawling", 24); await _shut(); await enter(b, "force")
			else: Au.play("slam"); w.player.h.flex.stagger(b.out, .5, .5); w.player.h.flex.act("clutch"); G.s.hp -= 6; UI.toast("The door wins.", UI.CORAL); w.crime("Attempted burglary", 1.2, 26)
		2: w.player.h.play("hook", 1.0, true); await _t(.18); Au.play("hit"); _loose(b, q); q.hurt(18 + G.lvl("brawling") * .3, w.player.global_position); q.state = "fight" if F.nerve > .45 else "flee"; w.crime("Assault", 1.4, 24)
## The person at the door comes out into the street, and leaves the door open behind them.
func _loose(b: Dictionary, q: Ped) -> void:
	q.fid = ""; q.nerve = 1.0; q.hp = 45.0 + FOLK[who(b).k].nerve * 30.0; q.state = "fight"; q.resident = true; w.peds.append(q); at_door.ped = null; G.s.flags["open%d" % b.id] = int(G.s.day); _mark(b, "gone"); var h: Node3D = at_door.hall; at_door = {}
	await get_tree().create_timer(60.0).timeout; if is_instance_valid(h): h.queue_free()
	if is_instance_valid(q) and q.global_position.distance_to(w.player.global_position) > 30.0: w.peds.erase(q); q.queue_free()

## Something is already going on when the door opens. Returns true if that was the whole visit.
func _happening(b: Dictionary, p: Dictionary, o: Dictionary) -> bool:
	var nm: String = p.name.to_upper(); var ev := randi() % 8; var pick := -1
	match ev:
		0:
			o.choices = ["That's me. (It isn't.)", "Wrong lad. Sorry."]; pick = await UI.talk(nm, ["About time. You're here for the parcel?"], o); o.erase("choices")
			if pick == 0: var it: String = ["phone", "tablet", "watch", "console"].pick_random(); Goods.take(it); UI.toast("You sign as 'Dave'. It's a %s." % (DB.LOOT[it][0] as String).to_lower(), UI.CORAL); G.add_xp("burglary", 20); warm(b, -1.0)
			else: warm(b, 1.0); UI.toast("\"An honest one. Blimey.\"", UI.TEAL); G.add_xp("charisma", 18)
		1:
			o.choices = ["Go on, five minutes.", "I've got work."]; pick = await UI.talk(nm, ["You! You look tall enough. It's our Sharon's fiftieth and we need somebody for the conga."], o); o.erase("choices")
			if pick == 0: await UI.pass_time("Sharon's fiftieth", 90, {fun = 30.0, social = 24.0, hunger = 26.0}); warm(b, 2.0); UI.toast("You were a very good back half of the conga.", UI.TEAL)
		2:
			o.choices = ["Change the bulb", "Tell them to ring someone"]; pick = await UI.talk(nm, ["Oh, thank heavens. I've been sat in the dark since Tuesday. It's just the one bulb."], o); o.erase("choices")
			if pick == 0: await UI.pass_time("One lightbulb", 10, {}); warm(b, 2.0); G.earn(5.0); UI.toast("She presses a fiver into your hand. You try to give it back. You fail.", UI.TEAL)
			else: warm(b, -1.0)
		3: await UI.talk(nm, ["Shh. Listen.", "Hear that hum? Everyone says it's the pier. It isn't the pier.", "It started the same week those lads in Southampton started lifting cars."], o); UI.toast("The door closes. The hum doesn't.", UI.ACID); G.s.flags.hum = int(G.s.flags.get("hum", 0)) + 1
		4:
			o.choices = ["Buy one (£6)", "Absolutely not."]; pick = await UI.talk(nm, ["Before you start, let ME ask YOU something. Have you ever thought about being your own boss?", "It's scented candles. But it's not ABOUT the candles."], o); o.erase("choices")
			if pick == 0 and G.can_pay(6): G.pay(6); warm(b, 1.5); UI.toast("It smells of regret and vanilla.", UI.MUTE)
		5:
			o.choices = ["Help look for the cat", "Haven't seen it."]; pick = await UI.talk(nm, ["You haven't seen a cat? Ginger. Judgemental."], o); o.erase("choices")
			if pick == 0: await UI.pass_time("Here, puss", 25, {fun = 4.0}); warm(b, 2.0); G.earn(10.0); UI.toast("He was in the airing cupboard. He'd been in there the whole time.", UI.TEAL)
		6: await UI.talk(nm, ["I'm not being funny, but did you know next door leave their back window on the latch?", "All day. All NIGHT. Asking for it, I said."], o); UI.toast("Useful.", UI.CORAL); G.add_xp("burglary", 15); return false
		7:
			o.choices = ["Tell him to leave", "Not my business"]; pick = await UI.talk(nm, ["(Behind them, a man is shouting about money. They're trying to smile.)", "Now's not a good time."], o); o.erase("choices")
			if pick == 0:
				if G.lvl("brawling") >= 6 or G.lvl("charisma") >= 10: warm(b, 4.0); G.add_xp("charisma", 50); UI.toast("He looks at you, then at his shoes, then at the door. He goes.", UI.TEAL)
				else: G.s.hp -= 14; warm(b, 3.0); Au.play("hit"); UI.toast("He doesn't take it well. But he does go.", UI.CORAL)
			else: warm(b, -.5)
	G.advance(4); return true

# ---------------------------------------------------------------- round the back
func near_back(p: Vector3) -> Array: ## [house, "win" | "bdoor"] when standing at the back of one
	for b in w.town.near(p):
		if not b.has("back") or G.s.props.has(str(b.id)): continue
		var k: Dictionary = b.back; if Vector2(k.win.x - p.x, k.win.z - p.z).length() < 1.05: return [b, "win"]
		if Vector2(k.door.x - p.x, k.door.z - p.z).length() < 1.15: return [b, "bdoor"]
	return []
func _bell(b: Dictionary) -> String: # what you can tell from down here
	var a: int = b.back.alarm; if a == 0: return "No alarm box that you can see."
	if _today(b, "al"): return "The alarm's dead. You saw to that."
	if G.lvl("burglary") >= 8 or G.lvl("tech") >= 12 or G.s.flags.has("bells"): return "The alarm box is live: there's a wire, and a light." if a == 2 else "The alarm box is a dummy. No wire, no light, sun-bleached."
	return "There's an alarm box. Might be real. Might be from a catalogue."
func _in(b: Dictionary) -> String: # is anybody about
	var s := state(b); if int(G.s.flags.get("seen%d" % b.id, -9)) == int(G.s.day): return "You knocked earlier. Nobody came." if not s.home else "Somebody's come back since you knocked."
	if G.lvl("stealth") >= 6 or G.lvl("burglary") >= 5: return "Curtains drawn. Slow breathing upstairs." if s.home and s.asleep else ("Telly on. Somebody moving about." if s.home else "Dark. Post on the mat. Nobody home.")
	return "Hard to tell if anyone's in."
func window(b: Dictionary) -> void:
	var k: Dictionary = b.back; var it := []; var known: bool = _today(b, "tr") or k.open
	if G.s.flags.get("b%d" % b.id, -9) > G.s.day - 7: await UI.note("Too hot", "You've already done this one. New locks, new camera, new hatred of you. Give it a week.", UI.CORAL); return
	if k.open: it.append({t = "CLIMB IN", sub = "It's wide open", col = UI.ACID, a = "in"})
	elif known and k.unlocked: it.append({t = "CLIMB IN", sub = "It swings right out", col = UI.ACID, a = "in"})
	elif not known: it.append({t = "TRY IT", sub = "People forget", a = "try"})
	if not k.open and (not known or not k.unlocked): it.append({t = "JEMMY IT OPEN", sub = "Quiet, if you're good" if G.s.inv.has("crowbar") or G.s.inv.has("lockpick") else "Needs a crowbar or lockpicks", off = not (G.s.inv.has("crowbar") or G.s.inv.has("lockpick")), a = "jemmy"}); it.append({t = "PUT IT IN", sub = "Fast and very, very loud", a = "smash"})
	if k.alarm > 0 and not _today(b, "al"): it.append({t = "SEE TO THE ALARM", sub = "Tech and a steady hand", a = "bell"})
	it.append({t = "PEER IN", sub = "Take a proper look first", a = "peer"}); var i := await UI.menu("Back window", it, {hue = Color("5a4a96"), sub = b.addr, info = _bell(b) + "\n\n" + _in(b)}); if i < 0: return
	match it[i].a:
		"in": await enter(b, "window")
		"try":
			_mark(b, "tr"); w.player.h.play("push", .8); Au.play("slide" if k.unlocked else "jiggle", 1.0, -4); await _t(.7); w.player.h.play("idle")
			if k.unlocked: _ease(b, 14.0); UI.toast("It gives. Of course it does.", UI.ACID); G.add_xp("burglary", 14); await window(b)
			else: UI.toast("Locked.", UI.MUTE)
		"jemmy":
			if not _able(b): return
			var sc := await Mini.play("lock", {rounds = 2, zone = .15 + G.lvl("burglary") * .002 + Perk.p("bg_pins", .03), title = "Jemmy the window"})
			if sc < .55: Au.play("pickpin", .9); G.add_xp("burglary", 10); UI.toast("It shrieks like a gull. Somebody heard that.", UI.CORAL); w.crime("Attempted burglary", 1.0, 26); return
			Au.play("unlock", .9, -2); Au.play("slide", .9, -5); k.unlocked = true; _ease(b, 10.0, .3); await _t(.3); await enter(b, "window")
		"smash": if not _able(b): return
		"bell": await _kill(b)
		"peer": w.player.h.flex.act("peek"); await _t(1.6); var s := state(b); G.s.flags["seen%d" % b.id] = int(G.s.day); G.add_xp("stealth", 8); UI.toast(("Somebody's asleep in there." if s.asleep else "Somebody's in. They nearly saw you.") if s.home else "Nobody home. Nice telly.", UI.CORAL if s.home else UI.ACID); if s.home and not s.asleep and randf() < .18: w.crime("Trespass", .6, 14)
	if it[i].a == "smash" and G.lvl("burglary") >= _need(b): w.player.h.play("hook", 1.0, true); await _t(.16); Au.play("glass"); w.birds.startle(w.player.global_position, 20); k.unlocked = true; if not w.crime("Burglary", 1.0, 22): UI.toast("Every dog in the street goes off.", UI.CORAL)
	if it[i].a == "smash" and G.lvl("burglary") >= _need(b): await enter(b, "smash")
func _need(b: Dictionary) -> int: return maxi(1, int(Acts.BURG_LVL[b.tier] * .6))
func _able(b: Dictionary) -> bool:
	if G.lvl("burglary") >= _need(b): return true
	UI.toast("Proper locks. You need Burglary level %d." % _need(b), UI.CORAL); return false
func _kill(b: Dictionary) -> void:
	var a: int = b.back.alarm; var sc := await Mini.play("lock", {rounds = 2, zone = .10 + G.lvl("tech") * .004 + Perk.p("te_alarm", .05), title = "Kill the alarm"})
	if sc >= .55: _mark(b, "al"); G.add_xp("tech", 32); UI.toast("Dead." if a == 2 else "It was empty. A box with nothing in it. Four quid off the internet.", UI.ACID)
	elif a == 2: Au.play("alarm"); w.crime("Attempted burglary", 1.4, 40); UI.toast("It was very much alive.", UI.CORAL); G.add_xp("tech", 10)
	else: _mark(b, "al"); UI.toast("You've broken a plastic box. Nothing happens. It was a dummy.", UI.MUTE)
func backdoor(b: Dictionary) -> void:
	if G.s.flags.get("b%d" % b.id, -9) > G.s.day - 7: await UI.note("Too hot", "They've screwed a plank across it with your name on. Give it a week.", UI.CORAL); return
	var key: bool = G.s.flags.has("key%d" % b.id); var it := [{t = "USE THE KEY" if key else "TRY THE HANDLE", a = "try"}, {t = "PICK THE LOCK", sub = "" if G.s.inv.has("lockpick") else "Needs a lockpick set", off = not G.s.inv.has("lockpick"), a = "pick"}, {t = "KICK IT IN", sub = "Strength level 5. Everybody hears", off = G.lvl("strength") < 5, a = "kick"}]
	if b.back.alarm > 0 and not _today(b, "al"): it.append({t = "SEE TO THE ALARM", a = "bell"})
	var i := await UI.menu("Back door", it, {hue = Color("5a4a96"), sub = b.addr, info = _bell(b) + "\n\n" + _in(b)}); if i < 0: return
	match it[i].a:
		"try":
			if key: await enter(b, "backkey"); return
			w.player.h.play("use"); Au.play("jiggle", 1.0, -3); await _t(.6)
			if hash(int(b.id) * 17 + int(G.s.day)) % 100 < 14: UI.toast("It's open. It's actually open.", UI.ACID); await enter(b, "back")
			else: UI.toast("Locked. Worth a try.", UI.MUTE)
		"pick":
			if not _able(b): return
			var sc := await Mini.play("lock", {rounds = 3, zone = .13 + G.lvl("burglary") * .002 + Perk.p("bg_pins", .03), title = "Pick the lock"})
			if sc < .6: G.add_xp("burglary", 10); UI.toast("The lock screamed.", UI.CORAL); w.crime("Attempted burglary", 1.0, 22)
			else: await enter(b, "back")
		"kick": if _able(b): w.player.h.play("kick", 1.0, true); await _t(.24); Au.play("slam"); Au.play("wood", .7); w.crime("Burglary", 1.2, 26); await enter(b, "kick")
		"bell": await _kill(b)

## Over the threshold, one way or another. How you got in decides how long you have.
func enter(b: Dictionary, how: String) -> void:
	if G.stars() == 0: G.save() # whatever happens in there, this much is safe
	var s := state(b); var live: bool = b.back.alarm == 2 and not _today(b, "al") if b.has("back") else false; G.s.flags["b%d" % b.id] = int(G.s.day); _mark(b, "away" if false else "job")
	if how in ["con", "key", "backkey", "force"]: live = false
	var from: Vector3 = b.door; var o: Vector3 = b.out; var via := "door"
	if b.has("back"):
		if how in ["window", "smash"]:
			from = b.back.win; o = -b.out; via = "window"
			await _through(b)
		elif how in ["back", "kick", "backkey"]: from = b.back.door; o = -b.out
	var loud: bool = how in ["smash", "kick"]; await w.go_in("home", {pos = from, out = o, name = b.addr, via = via}, b.tier, -1, true, true, b.id); if is_instance_valid(gap): gap.queue_free(); b.back.leaf.get_meta("dark").visible = true
	if w.inside == null: return
	# an empty house is an empty house until somebody comes home. A live alarm, or a door going in, is another matter
	var home: bool = s.home or how in ["con", "force"]; var why := "alarm" if live else ("heard" if how == "force" or (loud and randf() < .6) else "back"); var secs := Perk.p("te_loop", 20.0) + Perk.p("bg_time", 15.0) + (32.0 + G.lvl("tech") * .3 if live else (48.0 if how == "force" else (85.0 if why == "heard" else (INF if home else randf_range(230.0, 340.0) + G.lvl("burglary")))))
	w.burgle = {t = secs, max = secs, tier = b.tier, got = 0, alarm = live, id = b.id, why = why}; w.raid = Raid.make(w, b, s, how); w.player.sneaking = not how in ["force", "con"]
	if loud: w.raid.noise(w.player.global_position - World.IN, 9.0)
	UI.pad.tip({con = "\"Two sugars?\" shouts the kitchen. Don't let them see you touch anything.", force = "They're terrified, and next door heard all of it. Be quick.", key = "You have a key. That almost makes it worse.", backkey = "You have a key. That almost makes it worse."}.get(how, "The alarm box was real. Grab something and go." if live else ("Somebody's asleep. Go slowly: a fast crawl makes noise." if s.home and s.asleep else ("Somebody's home. Stay out of their sight, and go slowly past them." if s.home else "Nobody home. Take your time, but not all night."))), 5.0)
const SILL := 1.105
func _through(b: Dictionary) -> void: # round to the handle side, a hand on the frame, swing it right back, then up on the sill and in
	var pl := w.player; w.busyact = true; pl.velocity = Vector3.ZERO; var f: Vector3 = b.out; var a: Vector3 = pl.global_position; var m := Act.window_in(SILL, .15); var y0 := pl.rotation.y; var y1 := atan2(-f.x, -f.z); var bs := Basis(Vector3.UP, y1); var hs: float = b.back.hs
	var o := Vector3(b.back.sill.x, a.y, b.back.sill.z) - f * .075 + bs * Vector3(-.24 * hs, 0, 0); var at: Vector3 = o + bs * (m.root[0] as Vector3); at.y = a.y; var lf: MeshInstance3D = b.back.leaf; var d0: float = lf.get_meta("deg"); var t := 0.0; var sc: float = lf.get_meta("s"); var hd := 0 if hs > 0.0 else 1
	if d0 < 90.0:
		var by: Vector3 = Vector3(b.back.sill.x, a.y, b.back.sill.z) + bs * Vector3(-.92 * hs, 0, .60); var far := Vector2(by.x - a.x, by.z - a.z).length(); var T := clampf(far / 1.5, .15, 1.1); pl.h.play("walk", clampf(far / T / 1.4, .5, 1.2)); var yw := atan2(-(by.x - a.x), -(by.z - a.z))
		while t < T: t += get_process_delta_time(); pl.global_position = a.lerp(by, smoothstep(0, T, t)); pl.rotation.y = lerp_angle(lerp_angle(y0, yw, smoothstep(0, .2, t)), y1 - .35 * hs, smoothstep(T - .25, T, t)); await get_tree().process_frame
		pl.h.play("idle"); t = 0.0; var rang := false; var gone := false
		while t < 1.45: # the hand goes out, the frame sticks for a moment, then it comes, and he leans back out of its way
			t += get_process_delta_time(); var dg := lerpf(d0, d0 + 7.0, smoothstep(.34, .48, t)) if t < .58 else lerpf(d0 + 7.0, 104.0, smoothstep(.56, 1.30, t)) + sin(clampf((t - 1.18) / .24, 0, 1) * PI) * 3.0
			Backs.swing(lf, dg); pl.h.grasp(hd, lf, Vector3(.945 * sc, -.12, -.01), Vector3(0, 0, -1) if dg < 40.0 else Vector3(sc, 0, -.4).normalized(), smoothstep(0, .30, t) * (1.0 - smoothstep(52.0, 84.0, dg)))
			var lean := sin(clampf((t - .5) / .9, 0, 1) * PI); pl.global_position = by + bs * Vector3(-.10 * hs, 0, .16) * lean; pl.rotation.y = y1 - .35 * hs + .5 * hs * lean
			if t > .36 and not rang: rang = true; Au.play("wood", 1.35, -14); Au.play("slide", 1.15, -7)
			if dg > 20.0 and not gone: gone = true; _gap(b, y1, hs)
			await get_tree().process_frame
		pl.h.grasp(hd, lf, Vector3.ZERO, Vector3.FORWARD, 0.0); pl.h.play("walk", .8); t = 0.0; a = pl.global_position; y0 = pl.rotation.y
		while t < .55: t += get_process_delta_time(); var g := smoothstep(0, .55, t); pl.global_position = a.lerp(at, g) + bs * Vector3(0, 0, .16) * sin(g * PI); pl.rotation.y = lerp_angle(y0, y1, g); await get_tree().process_frame
	else:
		_gap(b, y1, hs)
		while t < .3: t += get_process_delta_time(); pl.rotation.y = lerp_angle(y0, y1, smoothstep(0, .3, t)); await get_tree().process_frame
	a = pl.global_position; pl.h.flex.stop(); pl.h.flex.feet = false; pl.h.once("over", m.anim); t = 0.0; var d: Vector3 = a - (o + bs * (m.root[0] as Vector3)); var up := false
	while t < 1.80:
		t += get_process_delta_time(); var g: float = t * 30.0; var i := mini(int(g), m.root.size() - 2); pl.global_position = o + bs * (m.root[i] as Vector3).lerp(m.root[i + 1], g - i) + d * (1.0 - smoothstep(0, .26, t))
		if t > .30 and not up: up = true; Au.play("step", .8, -8)
		await get_tree().process_frame
	Au.play("step", .8, -6); pl.h.flex.feet = true
	w.busyact = false
var gap: Gap
func _gap(b: Dictionary, y1: float, hs: float) -> void:
	if is_instance_valid(gap): gap.queue_free()
	var bs := Basis(Vector3.UP, y1 + PI); gap = Gap.open(w, Transform3D(bs, b.back.sill + Vector3(0, b.back.leaf.global_position.y - b.back.sill.y, 0) + bs * Vector3(.24 * hs, 0, -.074)), Vector2(.92, 1.03), SILL - .15, int(b.id)); b.back.leaf.get_meta("dark").visible = false
func _ease(b: Dictionary, deg: float, secs := .6) -> void: ## the window gives a little when it turns out to be open
	var lf: MeshInstance3D = b.back.leaf; var d0: float = lf.get_meta("deg"); var tw := lf.create_tween(); tw.tween_method(func(v: float): Backs.swing(lf, v), d0, deg, secs).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ---------------------------------------------------------------- over the fence
## A wall or fence straight ahead that a fit adult could get over: {top, over, h}
func climbable(far := .95) -> Dictionary: ## a wall or fence in front that can be got over, looking this far ahead
	var p := w.player; if p.busy > 0.05 or w.inside != null: return {}
	var o := p.global_position; if not p.grounded: o.y = minf(o.y, maxf(Town.height(o.x, o.z), o.y - 1.1)) # already in the air: measured from the ground he left
	return climb_at(o, -p.global_basis.z, far)
func climb_at(o: Vector3, f: Vector3, far: float) -> Dictionary: ## the same for anybody, standing at o and facing f
	var a := w.ray(o + Vector3(0, .62, 0), o + Vector3(0, .62, 0) + f * far); if a.is_empty(): return {}
	var n: Vector3 = a.normal; n.y = 0; if n.length() < .5 or f.dot(-n.normalized()) < .45: return {}
	n = n.normalized(); if not w.ray(o + Vector3(0, 2.42, 0), o + Vector3(0, 2.42, 0) - n * 1.5).is_empty(): return {} # too tall
	var hp: Vector3 = a.position; var t := w.ray(Vector3(hp.x, o.y + 2.42, hp.z) - n * .06, Vector3(hp.x, o.y + .3, hp.z) - n * .06); if t.is_empty(): return {}
	var top: float = t.position.y - o.y; if top < .55: return {}
	for reach: float in [.85, 1.15, 1.5]: # somewhere to come down
		var q: Vector3 = Vector3(hp.x, o.y, hp.z) - n * reach; var g := w.ray(q + Vector3(0, 2.42, 0), q - Vector3(0, 1.2, 0)); var gy: float = g.position.y if not g.is_empty() else Town.height(q.x, q.z)
		if gy - o.y < top - .25 and gy - o.y > -1.6 and not w.wall_between(Vector3(q.x, gy + .5, q.z), Vector3(q.x, gy + 1.5, q.z)): q.y = gy; Act.prepare(top, q.y - o.y, reach); return {top = top, over = q, h = top, wall = Vector3(hp.x, o.y, hp.z), n = n, y = o.y, d = Vector2(hp.x - o.x, hp.z - o.z).length()}
	return {}
