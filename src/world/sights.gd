class_name Sights
## Things to do at the landmarks out on Portland.
const AT := {prison = ["VISITING", 10.0, 16.0], castle = ["LOOK ROUND", 10.0, 17.0], quarry = ["ASK FOR WORK", 7.0, 15.0], bill = ["CLIMB THE TOWER", 9.0, 18.0], halcyon = ["SEE THE CARS", 8.0, 19.0], banger = ["SEE THE CARS", 8.0, 19.0]}
const COL := [
	["You came. Nobody comes on a weekday. The tea is dreadful, don't let me forget to warn you.", "Thirty years I did houses, and I'll tell you what got me: a budgie. It said my name."],
	["Back again. The lads are talking. They think you're my solicitor.", "Kitchen window. It's always the kitchen window. People cook, they open it, they go to bed. Listen before you climb, mind."],
	["I've taken up pottery. That's an ashtray. That's also an ashtray.", "Never the same street twice in one week. People talk over fences. A street has a memory."],
	["Parole's in the spring. I've started folding my socks.", "Want the truth? I'd have made more as a locksmith. Same hands, better hours, and you're home for tea."],
	["The gulls here are worse than the officers, and I say that with respect to both.", "If someone's home, wait. An empty house gives you all the time in the world, and a full one gives you none."]]
static func when(k: String) -> String: return "Open until %d:00" % int(AT[k][2]) if G.h() >= AT[k][1] and G.h() < AT[k][2] else "Opens at %d:00" % int(AT[k][1])
static func go(w: World, k: String) -> void:
	if G.h() < AT[k][1] or G.h() >= AT[k][2]: await UI.note(str(w.town.places[k].name), "Nobody about. A board by the gate says %d:00 to %d:00." % [int(AT[k][1]), int(AT[k][2])]); return
	match k:
		"prison": await prison(w)
		"castle": await castle()
		"quarry": await quarry(w)
		"bill": await bill(w)
		"halcyon", "banger": await Dealers.office(w, k)
static func once(k: String) -> bool: ## true the first time today
	var key := "sight_" + k; if int(G.s.flags.get(key, -1)) == int(G.s.day): return false
	G.s.flags[key] = int(G.s.day); return true
static func prison(w: World) -> void:
	var n := int(G.s.flags.get("col_visits", 0)); var lift := bool(G.s.flags.get("col_job", false))
	var it := [{t = "Visit Colin Budge", sub = "Burglar, retired. Reads a lot"}, {t = "Leave a book for the library", sub = "£3 from the trolley by the door"}]
	if n >= 2 and not lift: it.append({t = "Ask what he meant about a favour", sub = "Something small, wrapped in a sock"})
	if lift: it.append({t = "Hand over the sock", sub = "£140 after. They do search people"})
	var i := await UI.menu("HMP Verne Point", it, {sub = "Visiting 10:00 to 16:00. Phones in the locker."})
	match i:
		0:
			if not once("prison"): await UI.note("One visit a day", "The officer points at the sign without looking up."); return
			var L: Array = COL[n % COL.size()]; await UI.talk("Colin", [L[0]]); await UI.talk("Colin", [L[1]]); G.s.flags.col_visits = n + 1; G.advance(45); G.add_xp("charisma", 14); G.add_xp("burglary", 16)
			if n == 1: await UI.talk("Colin", ["Listen. There's a small favour going, if you're ever short. Ask me next time."])
		1:
			if not G.can_pay(3.0): UI.toast("You haven't got £3 on you.", UI.CORAL); return
			G.pay(3.0); G.add_xp("academics", 6); UI.toast("One Westerns, slightly chewed. They'll be glad of it.", UI.TEAL)
		2:
			if it[2].t.begins_with("Ask"):
				await UI.talk("Colin", ["My sister's got a parcel. Phone, charger, nothing nasty. It'll be in your coat before you've left her step. Bring it here and there's £140 in it."])
				if await UI.yes("Carry the parcel?", "Getting caught with it means the police, straight away.", "Carry it", "Leave it"): G.s.flags.col_job = true; UI.toast("You've got a sock with something heavy in it.", UI.ACID)
				return
			G.s.flags.erase("col_job"); var sc := await Mini.play("pick", {rounds = 3, title = "Past the search", sub = "Stop it in the zone to keep a straight face"})
			if sc + G.lvl("stealth") * .012 > randf_range(.30, .80): G.earn(140.0, true); G.add_xp("stealth", 40); await UI.talk("Colin", ["Good as gold. It's in the usual place. The money, I mean."])
			else: UI.toast("\"Arms out, please.\" They found it.", UI.CORAL); w.crime("Smuggling into a prison", 2.4, 40.0)
static func castle() -> void:
	if not G.can_pay(6.0): UI.toast("It's £6 to go in.", UI.CORAL); return
	if not await UI.yes("Portland Castle, £6?", "About an hour, with a leaflet.", "Go in", "Not today"): return
	G.pay(6.0); var fresh := once("castle"); await UI.pass_time("Cannon, spiral stairs, a very keen volunteer", 60, {fun = 12.0}); G.add_xp("academics", 34 if fresh else 5)
	await UI.note("What the leaflet said", ["Henry VIII had it built in 1539, worried about a French fleet that never came. The walls are four metres thick on the sea side.", "In the Civil War it changed hands more than once. One side got in by dressing up as the other.", "It was handed over so many times that the volunteers keep a chart. The chart is in pencil."][int(G.s.day) % 3])
static func quarry(w: World) -> void:
	if not once("quarry"): await UI.note("Tout Quarry", "\"You've done your bit today. Come back tomorrow, and bring gloves.\""); return
	if G.s.needs.energy < 25: await UI.note("Tout Quarry", "The foreman looks you over. \"You're asleep on your feet. Not near a saw, you're not.\""); return
	if not await UI.yes("Four hours shifting stone?", "Cash in hand, more if you're strong. Hard on the back.", "Start", "Not today"): return
	var sc := await Mini.play("lift", {rounds = 3, title = "Shifting stone", sub = "Lift with your legs"}); await UI.pass_time("Half a tonne at a time", 240, {energy = -34.0, hunger = -14.0})
	var pay := roundf(46.0 + sc * 22.0 + G.lvl("strength") * .8); G.earn(pay); G.add_xp("strength", 50 + int(sc * 40)); await UI.note("Tout Quarry", "\"Not bad.\" The foreman counts out %s. It is still dusty.%s" % [G.gbp(pay), " \"St Paul's came out of this hole, you know.\"" if G.s.flags.get("quarry_first", true) else ""]); G.s.flags.quarry_first = false
static func bill(w: World) -> void:
	if not G.can_pay(4.0): UI.toast("It's £4 to go up.", UI.CORAL); return
	if not await UI.yes("Climb the lighthouse, £4?", "A hundred and fifty-three steps. You can see the whole coast.", "Climb it", "Not today"): return
	G.pay(4.0); await UI.pass_time("A hundred and fifty-three steps", 30, {fun = 10.0, energy = -6.0}); G.add_xp("fitness", 18)
	TownMap.mark(Vector3(0, 0, 780), 260.0); TownMap.mark(Vector3(-60, 0, 520), 150.0); UI.toast("You can see all of Portland from up here. It's on your map now.", UI.TEAL)
