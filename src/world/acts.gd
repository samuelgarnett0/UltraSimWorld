class_name Acts
extends Node
## What every context button does: work, study, shopping, crime, property, business, court and the phone.

const BURG_LVL := [1, 1, 12, 25, 40, 60, 60]
const CHAT := [["Seagull had my entire battered sausage. Eye contact the whole time.", "Forty years I've lived here. It's always been about to get better."], ["You're from Gull Court? Christ. Is the lift still a toilet?"], ["Hopkins still teaching up the college? He told my brother he'd be dead by thirty. He's a dentist."], ["Don't go down Gallows Lane after dark. Actually, don't go down it before dark either."], ["They've put the parking up to four quid an hour. FOUR. For Weymouth."], ["My nan won eight grand at the Gilded Gull. Then she lost eleven."], ["Is it raining? I can't tell any more. I think it's just the air."], ["Everyone's skint. Everyone. Except whoever's buying all those bloody villas."], ["You've got a kind face. Tired as fuck, but kind."], ["Second home, that one. And that one. And that one. Lights off till August."], ["I did a degree at forty-six. Best thing I ever did. Apart from leaving Keith."], ["If you see Clive the copper, tell him the mannequin sends its regards."]]
const HOUSES := {"terrace": "Two up, two down, one drain", "semi": "Room to swing a medium cat"}
var w: World; var doors: Doors; var views: Viewings; var trade: Trading
func _ready() -> void: trade = Trading.new(); trade.w = w; trade.acts = self; doors = Doors.new(); doors.w = w; doors.acts = self; w.add_child.call_deferred(doors); views = Viewings.new(); views.w = w; w.add_child.call_deferred(views)

func run(act: String, d) -> void:
	if w.busyact: return
	w.busyact = true; await _do(act, d); w.busyact = false; G.check_goals(); UI.pad.reset(); w.refresh()

func _do(act: String, d) -> void:
	var p := act.split(":"); var a := p[1] if p.size() > 1 else ""
	match p[0]:
		"touch": await Touch.run(w, a, d)
		"coat": Coat.swap(w)
		"hood": Coat.flip(w)
		"missions": await Phone.missions(w)
		"free":
			UI.pad.free_t = 0.0; if not Unstick.go(w): UI.toast("Nowhere clear close by. Try once more in a second.", UI.CORAL)
		"lobby": await Lobby.run(w, a)
		"turf": await w.turf.run(a)
		"fish": await Angling.go(w)
		"exit":
			if w.in_key == "home" and w.in_home != -1 and w.burgle.is_empty() and not await Outfit.leaving(w): return
			await w.go_out(); views.left()
		"exitwin": await w.go_out(true)
		"enter": await w.go_in(a, d)
		"shut": UI.toast("It's shut. Come back in opening hours."); Au.play("no")
		"flat":
			if Bills.homeless():
				if await Bills.locked_out(): await w.go_home(); await Outfit.came_home(w)
			elif G.s.home < 0: await w.go_home(); await Outfit.came_home(w)
			else: await UI.note("Not yours any more", "Somebody else is crying in Flat 2B now. The circle of life.")
		"myhouse":
			if G.s.props.has(str(d.id)) and G.s.props[str(d.id)].let: await UI.note("Tenants in", "You're letting this one out. Evict them from the phone under Property if you want it back.")
			else: await w.go_in("home", {pos = d.door, out = d.out, name = d.addr}, d.tier, d.id); await Outfit.came_home(w)
		"knock": await doors.knock(d)
		"viewing": await views.enter(d)
		"viewtalk": await views.talk()
		"viewlook": await views.look(int(a), d)
		"viewwin": await views.window(d)
		"backwin": await doors.window(d)
		"backdoor": await doors.backdoor(d)
		"openhouse": await doors.enter(d, "force")
		"usekey": await doors.enter(d, "key")
		"climb": w.player.climb(d)
		"burgle": await burgle(d)
		"back": if w.inside and w.inside.back: await w.inside.back.act(a, d if d is Dictionary else {})
		"shopbreak": await Backroom.force(w, a, d)
		"boards": await boards(d)
		"loot": loot(a, d)
		"rummage": rummage(d)
		"snatch": await w.raid.snatch(d)
		"car": await car(d)
		"stall": await Hung.stall(w)
		"camper": await Seaspray.aboard(w, d)
		"pick": await pick(d)
		"rob": rob(d)
		"mug": mug(d)
		"deal": await deal(d)
		"chat": await chat(d)
		"chatin": await chatin(d)
		"broken": await broken()
		"railgo": await w.rail.tickets(d)
		"busstop": await w.buses.stop_menu(d)
		"busboard": await w.buses.board()
		"cabin": await w.cabs.board()
		"fixer": await w.fixer.talk()
		"date": await w.dates.meet()
		"tale": await w.tales.act(d)
		"outwork": await w.outwork.work(d)
		"dig": await w.outwork.dig(d)
		"drill": await w.outwork.drill(d)
		"swim": await w.outwork.swim()
		"museum": await Outwork.museum(w)
		"bonnet": await Motors.bonnet(w)
		"datebye": await w.dates.bye_line(d)
		"statement": await w.row.statement()
		"payoff": await w.row.payoff(d)
		"hearing": await w.row.hearing(d)
		"claimback": await w.row.claimback()
		"ringing": await w.dates.ringing(d)
		"sponsor": await Famous.ringing(w, d)
		"selfie": await Famous.pose(w, d)
		"noselfie": Famous.no(d)
		"lostkeys": await Motors.pick_up(w)
		"carboot": await Motors.boot(w, d)
		"carwindow": await Motors.window(w, d)
		"bootown": await UI.note("The boot", "A spare wheel, a blanket and half a roll of kitchen paper. Everything you own could fit in here.")
		"chop": await Motors.chop(w)
		"biketake", "bikecut", "bikepick", "bikelook", "bikeback": await w.chained.take(a, d)
		"bikelenny": await w.chained.lenny()
		"pet": await pet(d)
		"friend": await friend(a, d)
		"supplier": await supplier()
		"holdup": await holdup(a)
		"work": await work(a)
		"shiftend": await shiftend()
		"shiftlog": await shiftlog()
		"bedsits": await bedsits()
		"class": await class_()
		"enrol": await enrol()
		"exam": await exam()
		"board": await board()
		"library": await study("library")
		"homestudy": await study("home", a)
		"casino": G.save(); await Felt.play(a, w)
		"vip": await vip()
		"lotto": await Lotto.stand()
		"unit", "high", "highm", "members", "raffle", "frontdesk", "lift", "postbox", "porter", "council", "gloves": await Grand.act(w, p[0], a, d)
		"cab": await coin(a, p[2] if p.size() > 2 else "")
		"sight": await Sights.go(w, a)
		"prizes": await Booth.desk()
		"cage": await cage()
		"train": await train(a, true)
		"homegym": await train("strength", false)
		"poolbet": await poolbet()
		"barfight": await barfight()
		"dance": await dance()
		"caution": await caution()
		"heal": await heal()
		"cars": await Dealers.office(w)
		"lotcar": await Dealers.look(w, d)
		"swapcar": await Dealers.swap(w)
		"workshop": await Motors.workshop(w)
		"stay": await Stays.desk(w, d)
		"stayin": await Stays.enter(w, d)
		"plug": await Motors.plug(w)
		"petrol": await Motors.fill(w)
		"stranded": await Motors.stranded(w)
		"biz": await biz(a)
		"bizlist": await bizlist()
		"pawn": await pawn()
		"wash": await Outfit.launderette(w)
		"laundry": await Outfit.machine()
		"style": await style(a)
		"estate": await estate()
		"portfolio": await portfolio()
		"bank": await bank()
		"jobs": await jobs()
		"sleep":
			if not await Settle.to(w, a, d, ""): await sleep(a)
		"relax":
			if a == "easel": await Easel.home(w); return
			if (a in Settle.SOFAS or a == "guitar") and await Settle.to(w, a, d, ""): return
			await relax(a)
		"getup": await Settle.up(w)
		"dolie": await Settle.lie(w)
		"dosit": await Settle.sit(w)
		"dosleep":
			await sleep(Settle.on.item); await Settle.up(w)
		"practise": Settle.drop(w); await Gig._practise(w, "home")
		"dotune":
			G.add_xp("music", 45); G.s.needs.fun = minf(100, G.s.needs.fun + 10); await UI.pass_time("Practising the same four chords", 60, {fun = 7.0})
		"dorelax": await feet_up(str(d))
		"getout": await CarDoor.get_out(w)
		"washself":
			if UI.auto.is_empty():
				var o := [{t = "HAVE A WASH", sub = "Head to toe, with soap" if bathroom("wash") > 0 else "Water only. You're out of soap. Fresh & Save has it"}]; var k := ["wash"]
				if Groom.untidy(G.s.hair): o.append({t = "DO YOUR HAIR", sub = "Dry it, comb it, get it how you like it. 8 minutes"}); k.append("hair")
				if bathroom("plasters") > 0: o.append({t = "PATCH YOURSELF UP", sub = "Plasters and antiseptic", right = "%d left" % bathroom("plasters"), off = G.s.hp > 98}); k.append("patch")
				o.append({t = "LOOK IN THE CABINET", sub = "Soap %d   Shampoo %d   Plasters %d" % [bathroom("wash"), bathroom("shampoo"), bathroom("plasters")]}); k.append("look")
				var hi := await UI.menu("The bathroom", o, {sub = "Your hair is " + Groom.word(G.s.hair) + "."})
				if hi < 0: return
				match k[hi]:
					"hair": await UI.pass_time("Doing your hair", 8); Groom.comb(G.s.hair); Au.play("good"); w.player.h.flex.act("dust", .9); return
					"patch": use_up("plasters"); G.s.hp = minf(100, G.s.hp + 18); Au.play("good"); await UI.pass_time("Dabbing, wincing", 5); return
					"look": await UI.note("The cabinet", "Soap and toothpaste: %d washes left.\nShampoo: %d washes left.\nPlasters: %d goes left.\nOne sachet of something, expired 2011." % [bathroom("wash"), bathroom("shampoo"), bathroom("plasters")]); return
			if not Bills.gas(): G.s.needs.energy = maxf(0.0, G.s.needs.energy - 6.0); G.s.needs.fun = maxf(0.0, G.s.needs.fun - 8.0); UI.toast("Cold. So cold. The gas is off.", UI.CORAL)
			else: Bills.use("gas", .22)
			var fine: float = DB.FURN[a][5]; Groom.soak(G.s.hair); G.s.needs.hygiene = 100.0 if use_up("wash") else maxf(G.s.needs.hygiene, 78.0); if use_up("shampoo"): G.s.needs.fun = minf(100, G.s.needs.fun + 5); UI.toast("Hair like an advert", UI.TEAL)
			G.s.needs.fun = minf(100, G.s.needs.fun + fine * .4); Au.play("good"); await UI.pass_time("Having a wash" if fine < 10 else "A long, smug bath", 20 + fine * .6, {hygiene = 0.0})
			if Outfit.asks(): await Outfit.change(w, "Clean", "Dry, more or less. What are you putting on?")
		"safe": await safe()
		"camp": await w.camp.run(a)
		"meter": await Bills.open(true)
		"topup": await topup()
		"socket": await Bills.socket()
		"charger": await Charger.use(w, d)
		"roughsleep": await Bills.rough(w, "bench"); await Settle.up(w)
		"boot": await w.boot.buy(d)
		"bootsell": await w.boot.sell()
		"shelter": await Bills.rough(w, "shelter")
		"decorate": await Deco.open(w)
		"map": await MapView.open(w)
		"telly": await telly()
		"paper": if G.s.flags.get("paper", -1) == int(G.s.day) or G.pay(1.2): G.s.flags.paper = int(G.s.day); await Ads.open(w, false)
		"geton":
			await w.rides.mount()
			if not G.s.flags.has("rode"): G.s.flags.rode = 1; UI.pad.tip("Hold PEDAL. Steer with your left thumb", 5)
		"getoff": await w.rides.dismount()
		"phone": await Phone.open(self)
		"aboutbiz": await biz(a if DB.BIZ.has(a) else str(w.in_place.get("uid", a)))
		_: await trade.run(p[0], a, d)

## What's left in the bathroom cabinet: each thing you buy is good for so many goes
const GOES := {wash = 10, shampoo = 8, plasters = 4}
static func bathroom(k: String) -> int: return int(G.s.get("snacks", {}).get(k, 0)) * int(GOES[k]) - int(G.s.flags.get("used_" + k, 0))
static func use_up(k: String) -> bool:
	if bathroom(k) <= 0: return false
	var u := int(G.s.flags.get("used_" + k, 0)) + 1
	if u >= int(GOES[k]): u = 0; G.s.snacks[k] = int(G.s.snacks[k]) - 1; if bathroom(k) <= 0: UI.toast("That's the last of the %s" % {wash = "soap", shampoo = "shampoo", plasters = "plasters"}[k], UI.CORAL)
	G.s.flags["used_" + k] = u; return true

func swap() -> void:
	var o := [""]
	for g in ["bat", "crowbar", "knife", "pistol"]: if G.s.inv.has(g) and G.lvl("guns" if g == "pistol" else "weapons") >= DB.GEAR[g][3]: o.append(g)
	G.s.weapon = o[(o.find(G.s.weapon) + 1) % o.size()]; w.player.arm(); Au.play("clank", 1.2, -4); UI.toast(DB.GEAR[G.s.weapon][0] if G.s.weapon != "" else "Fists")

# ---------------------------------------------------------------- work
func shiftend() -> void: ## the last hour of the first shift, three ways to play it
	var i := await UI.menu("Fresh & Save", [{t = "STOCK THE PRODUCE AISLE", sub = "The last job of the day. Full pay, and somebody might even notice."}, {t = "CLOCK OUT AT THE TILL", sub = "Badge, beep, gone. Paid up to now."}, {t = "FILL YOUR POCKETS ON THE WAY", sub = "That camera's been broken since March."}], {sub = "17:15. Forty-five minutes left on the clock.", hue = UI.TEAL})
	if i < 0: return
	var c: Dictionary = DB.CAREERS.retail; var j: Dictionary = G.s.job; var rate: float = c.ranks[j.rank][1]; var pay := rate * 8.0; var log := []
	Outfit.put("work"); await w.go_in("costless", w.town.places.costless)
	match i:
		0: var sc := await Mini.play("shelf", {title = "The produce aisle", slack = .2}); pay = rate * 9.0 + 4.0 * sc; j.perf = clampf(j.perf + 8.0 + sc * 12.0, 0, 100); G.add_xp("retail", 40 + 60 * sc); await UI.pass_time("Stacking the last of the apples", 45, {energy = -4.0}); log.append(["Produce aisle", "%d%% tidy" % int(sc * 100)])
		1: await UI.pass_time("Clocking out", 5)
		2:
			var sc := await Mini.play("pick", {title = "Look natural"}); G.add_xp("stealth", 30 + 40 * sc); await UI.pass_time("Clocking out, slowly", 10)
			if sc > .45: Pantry.give({bread = 8, cheese = 5, eggs = 6}); G.earn(14.0, true); log.append(["In your coat", "Bread, cheese, eggs and £14"]); log.append(["Anyone notice?", "No"])
			else: j.perf = maxf(0, j.perf - 20); log.append(["In your coat", "One bruised pear"]); log.append(["Anyone notice?", "Your manager"])
	G.earn(snappedf(pay, .01), false, true); j.worked = G.s.day; G.s.flags.clocked = true; log.push_front(["Pay (into bank)", snappedf(pay, .01)]); log.append(["Boss's opinion", "%d%%" % int(j.perf)])
	await UI.report("Shift done", log, UI.TEAL, "Monday, done. The next one starts at nine tomorrow."); await Outfit.swap(w, "own"); G.check_goals(); await w.go_out()
	UI.pad.tip("The evening's yours. The marker shows the next step of the optional tutorial. Change or hide it under GOALS on your phone.", 6)
func shiftlog() -> void:
	var j: Dictionary = G.s.job; var c: Dictionary = DB.CAREERS.retail; var rt: float = c.ranks[j.rank][1]
	await UI.report("Shift log", [["This week", "Monday to Friday"], ["Today", "9:00 to 18:00"], ["Rate", G.gbp(rt) + " an hour"], ["Breaks taken", "1 of 10"], ["Boss's opinion", "%d%%" % int(j.perf)], ["Next shift", "Tomorrow, 9:00"]], UI.TEAL, "%s, badge 0417" % G.s.name.to_upper())
func bedsits() -> void: ## the cheapest rooms in town, from the window
	var L: Array = w.town.buildings.filter(func(b): return b.price > 0 and b.kind != "flat" and b.tier > 0 and not G.s.props.has(str(b.id))); L.sort_custom(func(a, b): return a.price < b.price); L = L.slice(0, 12); var it := []
	for b in L: it.append({t = b.addr.to_upper(), sub = "Rough end of town" if b.get("dodgy", false) else "Nice street", right = G.gbp(G.prop_price(b))})
	var i := await UI.menu("Bedsits and studios", it, {hue = UI.TEAL, sub = "The cheapest dozen in Weymouth. Viewings through Hartley & Crumb.", w = .6})
	if i >= 0: await views.book(L[i])
func work(id: String) -> void:
	var c: Dictionary = DB.CAREERS[id]
	if G.s.job.id != id:
		var r: Array = c.ranks[0]; await UI.note(c.name, "You don't work here. They're after a %s at %s an hour%s. Apply at the Job Centre." % [r[0], G.gbp(r[1]), "" if r[3] == "" else ", " + Career.paper(r[3]) + " needed"]); return
	if G.s.job.worked == G.s.day: await UI.note("Go home", "You've done today's shift. Legally they can't make you do another. Spiritually they'd love to."); return
	if G.weekday() > 4: await UI.note("Weekend", "You're not on the rota at weekends. The town's all yours."); return
	if G.h() < c.start - 1.0: await UI.note("Too early", "Your shift starts at %d:00. The doors aren't even unlocked properly." % c.start); return
	if G.h() > c.start + c.hours - 1.5: await UI.note("Missed it", "Your shift was %d:00 to %d:00. The manager is pretending not to see you." % [c.start, c.start + c.hours]); return
	if int(G.s.job.get("off", -1)) == int(G.s.day) and not await UI.yes("It's your day off", "You booked it. You could just go home.", "WORK ANYWAY", "ENJOY IT"): return
	if G.s.needs.energy < 10: await UI.note("Dead on your feet", "You'd fall asleep in the machinery. Get some kip first."); return
	var j: Dictionary = G.s.job; var rank: Array = c.ranks[j.rank]; var late: float = maxf(0, G.h() - c.start)
	Outfit.put("work"); var stale := Outfit.smelly(); var wet := Outfit.damp("work") and Outfit.on() == "work"; await UI.splash(Career.title(), c.name, Color(DB.SKILLS[c.skill][2]), 1.2)
	var sc := await Career.task(); if int(j.get("off", -1)) == int(G.s.day): j.erase("off"); j.left = int(j.get("left", 0)) + 1
	var ev := await Career.trouble(EVENTS)
	var hrs: float = maxf(1.5, Career.hours() - late); var pay := snappedf(maxf(1.5, c.hours - late) * Career.rate() * (.85 + sc * .35) * Feats.with("shift", 1.1) * _shift_perk(id) * Perk.fx("pay", c.skill), .01); var perf := 6.0 + sc * 16.0 - (0.0 if late < .4 or G.s.friends.priya[0] >= 2 else 7.0) + ev
	var hd := Groom.scruff(G.s.hair) # turning up looking like that
	if hd > .45: perf -= 5.0; UI.toast("Your boss has a look at your hair and writes something down.", UI.CORAL)
	elif Groom.neat(G.s.hair): perf += 2.0
	if stale: perf -= 5.0; UI.toast("Somebody opens a window near you. It's your clothes.", UI.CORAL)
	elif wet: perf -= 2.0; UI.toast("Your uniform is still wet. You squeak when you move.", UI.CORAL)
	await UI.pass_time("%s: the shift" % c.name, hrs * 60, {energy = -7.0 * (Perk.w("me_calm", .7) if id == "health" else (Perk.w("rt_feet", .7) if id == "retail" else 1.0)) * (.5 if Career.spec("ease") else 1.0) * Perk.fx("tire", c.skill), fun = -4.5, social = 1.5})
	G.earn(pay, false, true); j.worked = G.s.day; j.missed = 0; j.perf = clampf(j.perf + (perf * (Perk.w("rt_boss", 1.25) if id == "retail" and perf > 0.0 else 1.0) * (1.35 if perf > 0.0 and Career.spec("perf") else 1.0)), 0, 100); G.s.stats.shifts += 1; G.add_xp(c.skill, (45 + sc * 75 + j.rank * 25) * (1.33 if Career.spec("xp") else 1.0)); j.n = int(j.get("n", 0)) + 1; if j.n % 6 == 0: j.left = mini(5, int(j.get("left", 3)) + 1)
	G.add_xp("charisma", 8)
	var slip := [["Hours worked", "%.1f" % hrs], ["Pay (into bank)", pay], ["Quality", "%d%%" % int(sc * 100)], ["Boss's opinion", "%d%%" % int(j.perf)]]; var ex := Career.extra(sc); if not ex.is_empty(): slip.append(ex)
	await UI.report("Shift done", slip, Color(DB.SKILLS[c.skill][2]), Career.title())
	Outfit.soil(10.0); await Outfit.swap(w, "own")
	var no := Career.why_not(); if no == "": await Career.interview()
	elif int(j.rank) + 1 < c.ranks.size() and j.perf >= 70 and int(j.get("turn", -9)) < int(G.s.day) - 2: UI.toast("They'd move you up, but: " + no)
func _shift_perk(id: String) -> float: return Perk.w({health = "me_ward", docks = "sg_dock", retail = "rt_pay"}.get(id, ""), {health = 1.1, docks = 1.12, retail = 1.08}.get(id, 1.0))
const EVENTS := [
	[["A customer is shouting that the self-checkout 'looked at him funny'."], ["Apologise to him", 2.0], ["Apologise to the machine", 4.0], ["Tell him to fuck off", -9.0]],
	[["Your manager asks if you can stay twenty minutes. Unpaid. 'For the team.'"], ["Fine", 5.0], ["What team?", -2.0], ["Quote employment law", 3.0]],
	[["Somebody has left a till drawer open. Nobody is looking."], ["Shut it", 4.0], ["Take forty quid", -1.0]],
	[["A colleague is crying in the stockroom."], ["Sit with them", 3.0], ["Cover their work", 4.0], ["Quietly leave", -1.0]],
	[["The area manager is visiting. They've asked your name twice."], ["Say it a third time", 2.0], ["Give a different one", 0.0], ["Tell them how to fix the rota", 5.0]]]
func jobs(title := "Job Centre") -> void:
	while true:
		var it := []; var ks := DB.CAREERS.keys()
		for k in ks:
			var c: Dictionary = DB.CAREERS[k]; var r: Array = c.ranks[0]; var no := _job_no(k)
			it.append({t = r[0].to_upper(), sub = "%s   %d:00, %dh%s" % [c.name, c.start, c.hours, "" if no == "" else "   " + no], right = G.gbp(r[1]) + "/h", off = no != "", tick = G.s.job.id == k})
		var i := await UI.menu(title, it, {sub = "Mon to Fri. Miss three shifts and you're out.", hue = UI.TEAL, w = .62})
		if i < 0: return
		var k: String = ks[i]
		if G.s.job.id == k: await Career.ladder(); continue
		var info := "From %s an hour up to %s as %s. Trains %s. Staff get: %s." % [G.gbp(DB.CAREERS[k].ranks[0][1]), G.gbp(DB.CAREERS[k].ranks[-1][1]), DB.CAREERS[k].ranks[-1][0], DB.SKILLS[DB.CAREERS[k].skill][0], (Career.J[k].got as String).left(1).to_lower() + (Career.J[k].got as String).substr(1)]
		if G.s.job.id != "": info += "\n\nYou'll walk out on %s and lose your rank there." % DB.CAREERS[G.s.job.id].name
		if Groom.scruff(G.s.hair) > .45 and UI.auto.is_empty(): await UI.note("Not like that", "\"They want somebody today, and they will want to see you first. Go home, have a wash, do something about the hair, and come straight back.\""); continue
		if await UI.yes(DB.CAREERS[k].name, info, "TAKE THE JOB", "NOT TODAY", UI.TEAL):
			G.s.job = {id = k, rank = 0, perf = 35.0, worked = -1, missed = 0}; G.s.track = G.s.track if G.s.track != "" else "promo"; await UI.splash("You're hired", DB.CAREERS[k].name, UI.TEAL, 1.5); return
func _job_no(k: String) -> String:
	var c: Dictionary = DB.CAREERS[k]; var r: Array = c.ranks[0]
	if G.lvl(c.skill) < r[2]: return "Needs %s %d" % [DB.SKILLS[c.skill][0], r[2]]
	if not Career.has(r[3]): return "Needs " + Career.paper(r[3])
	if c.get("clean", false) and G.s.record >= 6: return "Criminal record check failed"
	return ""

# ---------------------------------------------------------------- study
func study(where: String, item := "") -> void:
	var subs := ["academics", "tech", "business", "law", "medicine", "charisma"]; var it := []
	for k in subs: it.append({t = DB.SKILLS[k][0].to_upper(), right = "LV %d" % G.lvl(k), sub = "Next: %d xp" % maxi(0, int(G.xp_for(G.lvl(k) + 1) - G.s.xp.get(k, 0.0))), bar = _prog(k), hot = Color(DB.SKILLS[k][2])})
	var i := await UI.menu("Study", it, {hue = UI.TEAL, sub = "Two hours. Your mood changes how much sinks in: %s" % G.mood_word()})
	if i < 0: return
	if G.s.needs.energy < 8: await UI.note("Nope", "You've read the same line nine times. Sleep first."); return
	var k: String = subs[i]; var sc := await Mini.play("quiz", {cat = k, n = 4}); var m := 1.0
	if where == "library": m = 1.15 * (1.1 if G.s.friends.mags[0] >= 2 else 1.0) * (1.2 if G.s.friends.mags[0] >= 4 else 1.0)
	elif item != "": m = 1.0 + DB.FURN[item][5] * .01
	await UI.pass_time("Head down, books open", (120 if G.lvl("academics") < 50 else 60) - Perk.p("ac_read", 30), {fun = -5.0, energy = -5.0, social = -2.0})
	G.add_xp(k, (55 + 90 * sc) * m); G.s.study += (2.0 + sc * 4.0) * m; G.s.stats.study += 1; Au.play("good")
func _prog(k: String) -> float:
	return G.xp_part(k)
func enrol() -> void:
	while true:
		var it := []; var ks := DB.COURSES.keys()
		for k in ks:
			var c: Dictionary = DB.COURSES[k]; var done: bool = k in G.s.quals; var why := ""
			if done: why = "PASSED"
			elif c.need != "" and not (c.need in G.s.quals): why = "Needs " + DB.COURSES[c.need].name
			elif G.lvl(c.subj) < c.lvl: why = "Needs %s %d" % [DB.SKILLS[c.subj][0], c.lvl]
			it.append({t = c.name.to_upper(), sub = why if why != "" else "%d classes, then an exam. %s" % [c.classes, c.blurb], right = "FREE" if c.fee == 0 else G.gbp(_fee(k)), off = why != "", tick = done or G.s.course.id == k})
		var i := await UI.menu("Weymouth College", it, {hue = UI.TEAL, sub = "Mr Hopkins looks up. 'Oh. You.'", w = .70})
		if i < 0: return
		var k: String = ks[i]; var c: Dictionary = DB.COURSES[k]
		if G.s.course.id == k: UI.toast("Already enrolled: %d of %d classes done" % [G.s.course.done, c.classes]); continue
		if G.s.course.id != "" and not await UI.yes("Switch course?", "You'll drop %s and lose the classes you've done." % DB.COURSES[G.s.course.id].name): continue
		if _fee(k) > 0 and not G.pay(_fee(k)): continue
		G.s.course = {id = k, done = 0, score = 0.0}; G.ensure_rivals(); await UI.splash("Enrolled", c.name, UI.TEAL, 1.6); return
func _fee(k: String) -> float: return DB.COURSES[k].fee * (.5 if G.s.friends.mags[0] >= 5 or Career.of("school") else 1.0)
func class_() -> void:
	if G.s.course.id == "": await UI.note("No course", "You're not on a course yet. The enrolment desk is at the front of the room."); return
	var c: Dictionary = DB.COURSES[G.s.course.id]
	if G.s.flags.get("class_day", -1) == G.s.day: 
		var it := [{t = "GO BACK OVER YOUR NOTES", sub = "An hour. Not a class, but some of it sticks"}, {t = "HELP SOMEBODY WHO'S STUCK", sub = "An hour. Good for you both"}]; var j := await UI.menu("Class is over", it, {hue = UI.TEAL, sub = "One class a day. Even Mr Hopkins has limits"}); if j < 0: return
		if G.s.needs.energy < 8: UI.toast("You've read the same line nine times. Sleep first.", UI.CORAL); return
		await UI.pass_time("Going back over it" if j == 0 else "\"No, carry the ONE\"", 60, {energy = -3.0, social = 6.0 if j == 1 else -1.0}); G.add_xp(c.subj, 28 if j == 0 else 14); G.add_xp("academics" if j == 0 else "charisma", 14); G.s.study += .8; return
	if G.h() > 17: await UI.note("Too late", "Last class starts at five."); return
	var sc := await Mini.play("quiz", {cat = c.subj, n = 5}); await UI.pass_time("Class: " + c.name, 150, {fun = -3.5, energy = -5.0, social = 3.0})
	G.s.flags.class_day = G.s.day; G.s.course.done += 1; G.s.course.score += sc; G.add_xp(c.subj, 80 + 110 * sc); G.add_xp("academics", 25); var before := G.college_rank(); G.s.study += 6 + sc * 10; var after := G.college_rank()
	await UI.report("Class dismissed", [["Classes done", "%d of %d" % [mini(G.s.course.done, c.classes), c.classes]], ["Marks today", "%d%%" % int(sc * 100)], ["College ranking", "#%d%s" % [after, "  UP %d" % (before - after) if after < before else ""]]], UI.TEAL)
func exam() -> void:
	if G.s.course.id == "": await UI.note("No course", "You need to be on a course before you can fail it."); return
	var c: Dictionary = DB.COURSES[G.s.course.id]
	if G.s.course.done < c.classes: await UI.note("Not ready", "%d of %d classes done. Hopkins won't let you sit it yet." % [G.s.course.done, c.classes]); return
	if G.s.flags.get("exam_day", -9) == G.s.day: await UI.note("Tomorrow", "One attempt a day."); return
	if not await UI.yes("The exam", "%s. Eight questions, 60%% to pass. You lose half a day either way." % c.name, "SIT DOWN", "NOT YET", UI.TEAL): return
	G.s.flags.exam_day = G.s.day; var sc := await Mini.play("quiz", {cat = c.subj, n = 8, free = (1 if G.s.friends.mags[0] >= 3 else 0) + int(Perk.on("ac_past")), time = 11}); await UI.pass_time("Three hours in a cold sports hall", 180, {energy = -8.0, fun = -5.0})
	if sc >= .6:
		G.s.quals.append(G.s.course.id); G.s.course = {id = "", done = 0, score = 0.0}; G.add_xp(c.subj, 420); G.s.needs.fun = 100.0; await UI.splash("You passed", "%s: %d%%. Get in." % [c.name, int(sc * 100)], UI.ACID, 2.6)
		if G.s.quals.size() == 1: await UI.talk("MR HOPKINS", ["Well. I owe somebody a tenner.", "...I owe YOU a tenner. I bet against you in the staff room.", "Don't make me regret being wrong."], {col = UI.TEAL, look = {top = 6, hair = 0, beard = 3, hair_col = 9, glasses = 2, voice = 3}.merged(Look.default())}); G.earn(10)
	else: await UI.splash("Failed", "%d%%. Needed 60." % int(sc * 100), UI.CORAL, 2.0); G.add_xp(c.subj, 90)
func board() -> void:
	G.ensure_rivals(); var all := [[G.s.name, G.college_score(), true]]
	for i in G.s.rivals.size(): all.append([DB.RIVALS[i], G.s.rivals[i], false])
	all.sort_custom(func(a, b): return a[1] > b[1]); var it := []; var n := 1
	for r in all: it.append({t = "%d.  %s" % [n, r[0]], right = str(int(r[1])), col = UI.ACID if r[2] else UI.PAPER, tick = n <= 3}); n += 1
	await UI.menu("Rankings", it, {hue = UI.TEAL, sub = "Study, classes and passed exams all score. Everyone else is trying too."})

# ---------------------------------------------------------------- shops and food
func telly() -> void:
	var free := Folk.perk("builder"); var i := await UI.menu("Broken telly", [{t = "MEND IT YOURSELF", sub = "Fiddly. You'll want Repair level 4", right = "LV 4", off = G.lvl("repair") < 4}, {t = "TAKE IT APART AND LEARN", sub = "Teaches you Repair. Once a day", off = G.s.flags.get("tinker", -1) == int(G.s.day)}, {t = "RING A HANDYMAN", sub = "A mate's doing it for nothing" if free else "Costs more than the telly did", right = "FREE" if free else "£65"}, {t = "WATCH IT ANYWAY", sub = "It's a black screen. There's a face in it. It's yours."}], {hue = UI.NAVY.lightened(.2), w = .6, sub = "Twenty-four inches, bought for £15, dead by Tuesday"})
	match i:
		0:
			var sc := await Mini.play("mend", {title = "The telly", who = "telly", level = 1, slack = Job.knack("repair")}); G.add_xp("repair", 60 + 80 * sc); await UI.pass_time("Mending the telly", 60, {fun = -1.0})
			if sc > .4: await _telly_on()
			else: UI.toast("It hummed, then it stopped humming. Try again.")
		1: var sc := await Mini.play("mend", {title = "Which screw goes where", who = "telly", slack = .4}); G.s.flags.tinker = int(G.s.day); G.add_xp("repair", 120 + 160 * sc); await UI.pass_time("Learning how a telly works", 60, {fun = 1.0})
		2: if free or G.pay(65): await UI.pass_time("A man called Keith, and his van", 90); await _telly_on()
		3: G.s.needs.fun = minf(100, G.s.needs.fun + 2); G.advance(15); UI.toast("Not much on tonight.")
func _telly_on() -> void: G.s.flags.telly = 1; Au.play("good"); await UI.splash("It works", "Four channels and a slight hum", UI.TEAL, 1.8); await w.rebuild_home()
func style(kind: String) -> void: await Wardrobe.open(w, kind != "home", kind in ["hair", "salon", "nails"], kind)
func pawn() -> void: await Goods.counter(w, "Pawnbroker", .55, true, UI.ACID)

# ---------------------------------------------------------------- home
func sleep(item: String) -> void:
	var i := await UI.menu("Sleep", [{t = "UNTIL 7:00", sub = Career.shift_note()}, {t = "UNTIL 21:00", sub = "Night work"}, {t = "TWO-HOUR NAP"}], {hue = UI.NAVY.lightened(.25), sub = "Bed, blackout curtains, denial"})
	if i < 0: return
	if G.stars() > 0: UI.toast("Can't sleep with sirens outside.", UI.CORAL); return
	var tgt: float = [420.0, 1260.0, 0.0][i]; var m := 120.0 if i == 2 else fposmod(tgt - G.s.min, 1440.0); var cosy := 0.0
	if i != 2 and m < 60: m += 1440.0
	m = minf(m, 1080.0)
	cosy += Hung.cosy(w.in_home)
	for f in w.inside.get("layout"): if DB.FURN.has(f[0]): cosy += DB.FURN[f[0]][5]
	if not Bills.power() and Bills.cold(): cosy *= .4
	if not Settle.on.is_empty() and Settle.on.get("kind", "") == "bed": await Settle.nod_off(w)
	var b0 := Bills.batt(); G.s.plug = Bills.power(); Bills.asleep = true
	if i != 2: Bills.night()
	await UI.pass_time("Sleeping" if cosy > 60 else "Sleeping, badly", m, {energy = 11.0 + DB.FURN[item][5] * .06, hunger = -2.2, hygiene = -1.5, fun = -1.0 + minf(4.0, cosy * .018), social = -1.0}); G.s.hp = minf(100, G.s.hp + m * .08); Groom.slept(G.s.hair, m); Bills.asleep = false; G.s.plug = false; if m >= 180.0: Harm.treat()
	G.save(); UI.toast("%s   Mood: %s   Phone: %s" % [G.clock(), G.mood_word(), Bills.charge_note() if Bills.batt() < 99.5 else ("full" if b0 > 99.0 else "charged")]); await evicted(); await Seaspray.warden(w, m); await Stays.woke(w, m)
## The morning the locks get changed
func evicted() -> void:
	if not Bills.homeless() or w.inside == null or w.in_key != "home" or w.in_home != -2: return
	if not Settle.on.is_empty(): await Settle.up(w)
	await UI.talk("LANDLORD", ["Four weeks. I sent letters. I knocked. I even did the friendly one with the smiley face.", "I've got a man here with a drill and a lock. Get your coat.", "Your things'll be in my garage. Pay what you owe and a deposit, and you can have them back."], {col = UI.CORAL}); await w.go_out(); UI.toast("You've been evicted. Benches, a tent, or find the money.", UI.CORAL)
func topup() -> void: ## over a shop counter
	var i := await UI.menu("Top up", [{t = "ELECTRIC KEY", right = G.gbp(Bills.util().e)}, {t = "GAS CARD", right = G.gbp(Bills.util().g)}], {hue = UI.TEAL, sub = "\"Which one, love?\""}); if i >= 0: await Bills.top_up("electric" if i == 0 else "gas")
func feet_up(what: String) -> void:
	var f: Array = DB.FURN.get(Settle.on.get("item", ""), DB.FURN.sofa)
	if what == "nap": await UI.pass_time("Twenty minutes. Honest", 60, {energy = 9.0}); return
	G.s.needs.fun = minf(100, G.s.needs.fun + 14 + f[5] * .7); await UI.pass_time("Whatever's on" if what == "telly" else "Doing nothing, beautifully", 60, {fun = 9.0 if what == "telly" else 6.0, energy = 1.5})
func vip() -> void: ## behind the rope
	if G.lvl("gambling") < (15 if Perk.on("ga_rope") else 25) and G.s.friends.vinny[0] < 3: UI.toast("\"Members, sir.\" Get Gambling to 25, or get in with Vinny.", UI.CORAL); return
	var i := await UI.menu("Behind the rope", [{t = "THE MEMBERS' TABLES", sub = "Chips from £25 to £1,000. Limit £10,000 a bet"}, {t = "THE HIGH-ROLLER ROOM", sub = "Black cloth. Chips from £500 to £25,000. Limit £250,000 a bet", col = UI.CORAL, off = G.s.cash < 5000.0}, {t = "HIGH-LIMIT MACHINES", sub = "£10 to £1,000 a go, and every go could open the pots"}], {sub = "Vinny wants to see £5,000 before he opens the back room" if G.s.cash < 5000.0 else "\"Evening, sir. The usual?\""}); if i < 0: return
	G.save(); if i == 2: await Fruity.play(Fruity.fit("vip", 0, 0), w, "vip"); return
	var k := ["blackjack", "baccarat", "roulette", "craps", "poker"]; var j := await UI.menu("The members' tables" if i == 0 else "The high-roller room", [{t = "BLACKJACK", sub = "Pays three to two"}, {t = "BACCARAT", sub = "Player, banker or tie"}, {t = "ROULETTE", sub = "A private wheel. One zero"}, {t = "CRAPS", sub = "Your dice, your throw"}, {t = "HOLD'EM", sub = "%s to sit down" % ["£2,000", "£40,000"][i]}]); if j >= 0: await Felt.play(k[j], w, i + 1)
func change() -> void: ## notes in, coins out. It does not ask, but it does count
	var left_ := 60.0 - (float(G.s.flags.changed[1]) if G.s.flags.get("changed", [-1, 0])[0] == G.s.day else 0.0); var o := []; for v: float in [10.0, 20.0]: o.append({t = "%s OF DIRTY MONEY" % G.gbp(v), sub = "Comes back as clean coins, less a tenth for the machine", col = UI.CORAL, off = G.s.dirty < v or left_ < v})
	o.append({t = "HAVE A FEEL IN THE TRAY", sub = "Somebody always leaves one"}); var i := await UI.menu("Change machine", o, {sub = "It'll take %s more off you today" % G.gbp(left_)}); if i < 0: return
	if i == 2:
		if G.s.flags.get("tray", -1) == G.s.day: UI.toast("Nothing. You've already looked.", UI.MUTE); return
		G.s.flags.tray = G.s.day; var f: float = [0.0, 0.0, .1, .2, 1.0].pick_random(); G.s.cash += f; UI.toast("%s in the tray." % G.gbp(f) if f > 0.0 else "Fluff, and a button.", UI.TEAL if f > 0.0 else UI.MUTE); Au.play("coin" if f > 0.0 else "cloth"); return
	var v: float = [10.0, 20.0][i]; G.s.dirty -= v; G.s.cash += v * .9; G.s.stats.laundered += v * .9; G.s.flags.changed = [G.s.day, 60.0 - left_ + v]; Au.play("coins"); UI.toast("%s in coins. Your pocket weighs as much as a cat." % G.gbp(v * .9), UI.TEAL); G.advance(2)
	if randf() < .05 + .10 * (60.0 - left_) / 20.0 and w.inside and Grand.like(w.in_key) == "casino": UI.toast("A man in an earpiece has started counting along with you.", UI.CORAL); w.report("Money laundering", 1.2, 30.0)
func coin(k: String, games := "") -> void: ## stands at it properly, then the screen fills with it
	var p := w.player; if k == "video": k = "retro"
	p.h.play("use"); if w.in_home == -1: G.save()
	if k == "change": await change()
	elif k == "quiz": await Fruity.play(["quiz"], w)
	elif k == "fruit": await Fruity.play(Array(games.split("+")) if games != "" else ["mackerel"], w)
	elif k == "retro":
		if games == "": var i := await UI.menu("Six old games", Retro.ALL.map(func(q): return {t = Booth.INFO[q][0], sub = Booth.INFO[q][3]}), {hue = UI.TEAL}); games = Retro.ALL[i] if i >= 0 else ""
		if games != "": await Booth.play(games, w, w.in_home != -1)
	elif k == "vr":
		var i := await UI.menu("The VR pod", [{t = "BLADE ROOM", sub = "Shapes come at you. Cut them", right = "£2"}, {t = "MOON DARTS", sub = "Like darts, with less gravity and less pub", right = "£2"}], {hue = UI.TEAL}); if i >= 0: await Booth.play(["vrsword", "vrdarts"][i], w)
	elif k in Booth.HAVE: await Booth.play(k, w, w.in_home != -1)
	else: await Cabinet.play(k, w.in_home != -1)
	p.h.play("idle")
func relax(item: String) -> void:
	if item == "desk_pc": await Rigs.play(w, "gb_loom"); return
	if Rigs.BOX.has(item): await Rigs.play(w, item); return
	if item in ["console", "pinball", "tv1", "tv2", "tvstage", "tv_unit", "hifi", "record"] and not Bills.power(): UI.toast("The electric's off.", UI.CORAL); return
	var f: Array = DB.FURN[item]; if Folk.perk("artist"): G.s.needs.fun = minf(100, G.s.needs.fun + 6)
	if item in ["console", "pinball"]: await coin("pin" if item == "pinball" else "video"); return
	if item == "pool": await coin("pool"); return
	G.s.needs.fun = minf(100, G.s.needs.fun + 14 + f[5] * .7); await UI.pass_time("Doing nothing, beautifully", 60, {fun = 6.0, energy = 1.0})
func safe() -> void:
	var st: float = G.s.flags.get("safe", 0.0); var i := await UI.menu("Floor safe", [{t = "STASH ALL DIRTY CASH", right = G.gbp(G.s.dirty), off = G.s.dirty <= 0}, {t = "TAKE IT ALL OUT", right = G.gbp(st), off = st <= 0}], {info = "The police take every penny you're carrying. They can't take what they don't find."})
	if i == 0: G.s.flags.safe = st + G.s.dirty; G.s.dirty = 0.0; Au.play("clang", .7, -4)
	elif i == 1: G.s.dirty += st; G.s.flags.safe = 0.0; Au.play("notes")
func train(k: String, gym: bool) -> void:
	if G.s.needs.energy < 12: await UI.note("Knackered", "You'd drop it on your own face. Rest first."); return
	if gym and not G.s.get("biz", {}).has("gym") and not G.can_pay(3.5): UI.toast("It's £3.50 a session.", UI.CORAL); return
	var sc := await Gym.session({strength = "bar", fitness = "run", brawling = "bag"}[k], w); if sc < 0.0: return
	if gym and not G.s.get("biz", {}).has("gym"): G.pay(3.5)
	await UI.pass_time("Training: " + DB.SKILLS[k][0], 60, {energy = -11.0, hunger = -8.0, hygiene = -14.0, fun = 1.0}); G.add_xp(k, 60 + 95 * sc)
func dance() -> void: var sc := await Mini.play("memory", {title = "Dance floor", sub = "Copy the steps"}); G.s.needs.fun = minf(100, G.s.needs.fun + 20 + sc * 30); G.s.needs.social = minf(100, G.s.needs.social + 22); await UI.pass_time("Losing it to a remix", 90, {energy = -9.0, fun = 6.0, social = 8.0}); G.add_xp("charisma", 20 + sc * 40)
func poolbet() -> void: await coin("pool") ## the bet is made at the table
func barfight() -> void:
	if not await UI.yes("Pick a fight?", "The big one by the bar has been staring. Loser buys a round. Winner gets barred till tomorrow.", "\"WHAT YOU LOOKING AT?\"", "DRINK UP", UI.CORAL): return
	await UI.splash("Oi", "What you looking at?", UI.CORAL, 1.0); var sc := await Mini.play("lift", {rounds = 6, title = "Brawl", sub = "Hit the zone, hit his face", zone = .13 + G.lvl("brawling") * .003}); G.advance(15); G.add_xp("brawling", 70 + sc * 120)
	if sc >= .5: G.s.stats.fights += 1; G.s.hp = maxf(5, G.s.hp - 12); UI.toast("He's asleep under the fruit machine.", UI.TEAL); G.earn(20)
	else: G.s.hp = maxf(5, G.s.hp - 38); G.s.cash = maxf(0, G.s.cash - 15); UI.toast("You bought a round. With your teeth.", UI.CORAL)
	G.commit("Affray", 1.2, randf() < .4); await w.go_out()
func heal() -> void:
	G.s.hp = 100.0; Harm.treat(); if Career.of("health"): await UI.pass_time("In through the staff door", 35); await UI.note("Good as new", "\"Oh, it's you. Sit there. Don't bleed on my chair.\" Perks of the job."); return
	await UI.pass_time("A&E waiting room", 240, {fun = -8.0}); await UI.note("Good as new", "Four hours, one stitch, no bill. Whatever else is broken in this country, that isn't. Yet.")
func caution() -> void:
	if G.s.record < .5: await UI.note("Clean", "\"Nothing on file for you. Keep it that way.\""); return
	var c: float = 80 + G.s.record * 45
	if await UI.yes("Pay it down", "A community resolution costs %s and takes a chunk off your record (now %.1f)." % [G.gbp(c), G.s.record], "PAY", "LEAVE IT", Color("3f7bff")) and G.pay(c): G.s.record = maxf(0, G.s.record - 3.0); UI.toast("Record: %.1f" % G.s.record, UI.TEAL)
# ---------------------------------------------------------------- crime
func pick(q: Ped) -> void:
	var l := G.lvl("pickpocket"); var sc := await Mini.play("pick", {rounds = 2, zone = .11 + l * .003 + Perk.p("pi_feel", .04), title = "Light fingers", sub = "Stop inside the pocket"})
	if sc >= .5:
		var tiers := [[1, "", 3 + q.wealth * 9], [8, "", 14 + q.wealth * 40], [14, "shades", 5.0], [18, "phone", 10.0], [32, "watch", 10.0], [50, "ring", 10.0]].filter(func(x): return l >= x[0]); var g: Array = tiers.pick_random() if randf() < .5 else tiers[-1]
		G.earn(snappedf(g[2] * Perk.w("pi_fold", 1.25), .01), true)
		if g[1] != "": G.s.loot[g[1]] = G.s.loot.get(g[1], 0) + 1; UI.toast("Lifted: " + DB.LOOT[g[1]][0])
		if randf() < (.14 + l * .002) * Perk.w("pi_keys", 2.0): Motors.find_key(w, q.global_position)
		G.s.stats.picks += 1; G.add_xp("pickpocket", 34 + l * 1.6); G.add_xp("stealth", 10); q.robbed = true; q.state = "walk"
	else: q.state = "fight" if q.nerve > .5 else "flee"; q.st = 1.0; w.crime("Theft from the person", 1.0, 26); UI.toast("\"OI! THIEF!\"", UI.CORAL); G.add_xp("pickpocket", 8); Au.play("no")
func rob(q: Ped) -> void:
	q.robbed = true; w.player.h.play("pick", 1.0, true); w.player.busy = .6; var c := snappedf(6 + q.wealth * 70, .01); G.earn(c, true)
	if randf() < .22: Motors.find_key(w, q.global_position)
	elif randf() < .25: G.s.loot.phone = G.s.loot.get("phone", 0) + 1; UI.toast("And their phone")
	w.crime("Robbery", 1.4, 24); G.add_xp("holdups", 22)
	if q.state == "hands": q.state = "flee"; q.st = 1
func mug(q: Ped) -> void:
	q.chatted = true; var scare: float = {bat = .55, crowbar = .6, knife = .75, pistol = .97}.get(G.s.weapon, .3); w.crime("Attempted robbery", 1.0, 22); G.add_xp("holdups", 14)
	if q.nerve < scare: q.state = "hands"; q.st = 0; UI.toast("\"Alright! Alright. Take it.\"")
	else: q.state = "fight"; UI.toast("\"You picked the wrong pensioner.\"", UI.CORAL)
func deal(q: Ped) -> void:
	var ks := DB.DRUGS.keys(); var it := []
	for k in ks: it.append({t = DB.DRUGS[k][0].to_upper(), sub = "You're holding %d" % G.s.stash[k], right = G.gbp(_sell(k)), off = G.s.stash[k] <= 0 or G.lvl("dealing") < DB.DRUGS[k][3]})
	if q.under and G.s.friends.dazza[0] >= 4: UI.toast("Dazza's text: \"that ones a copper u muppet\"", UI.CORAL); q.buyer = false; return
	var i := await UI.menu("\"You holding?\"", it, {hue = Color("3aa84a"), look = q.look, anim = "idle", sub = "Shoes a bit clean, mind." if q.under and G.lvl("dealing") > 10 else ""})
	q.buyer = false
	if i < 0: return
	var k: String = ks[i]; var n := mini(G.s.stash[k], 1 + randi() % 3)
	if q.under: await UI.splash("Undercover", "\"You're nicked, sunshine.\"", Color("3f7bff"), 1.4); G.commit("Supplying controlled drugs", 3.0); q.state = "flee"; return
	G.s.stash[k] -= n; G.earn(snappedf(_sell(k) * n * randf_range(.9, 1.15), 1), true); G.s.stats.deals += 1; G.add_xp("dealing", (16 + DB.DRUGS[k][2] * .35) * n); G.add_xp("charisma", 5); w.crime("Supplying controlled drugs", 1.4, 12.0 * Perk.w("de_seat", .75))
func _sell(k: String) -> float: return snappedf(DB.DRUGS[k][2] * (1.0 + G.lvl("dealing") * .006) * Feats.with("dealer", 1.1) * Perk.w("de_price", 1.08) * Perk.fx("sell", "drug"), 1)
func supplier() -> void:
	while true:
		var ks := DB.DRUGS.keys(); var it := []; var cut := (.92 if G.s.friends.dazza[0] >= 2 else 1.0) * (.85 if G.lvl("dealing") >= 50 else 1.0) * Perk.w("de_bulk", .92); var fr: int = G.s.friends.dazza[0]
		for k in ks: it.append({t = "5 x " + DB.DRUGS[k][0].to_upper(), sub = "Holding %d. Goes for about %s each" % [G.s.stash[k], G.gbp(_sell(k))] if G.lvl("dealing") >= DB.DRUGS[k][3] else "Needs Dealing level %d" % DB.DRUGS[k][3], right = G.gbp(DB.DRUGS[k][1] * 5 * cut), off = G.lvl("dealing") < DB.DRUGS[k][3]})
		it.append({t = "LOCKPICK SET", sub = "For doors that aren't yours", right = G.gbp(20 if fr >= 3 else 35), off = G.s.inv.has("lockpick"), tick = G.s.inv.has("lockpick")}); it.append({t = "KNIFE", sub = "Weapons level 12 to use it", right = G.gbp(40), off = G.s.inv.has("knife")}); it.append({t = "PISTOL", sub = "Weapons level 25 to use it" if fr >= 5 else "\"Don't know you well enough for that.\"", right = G.gbp(1450), off = G.s.inv.has("pistol") or fr < 5})
		it.append({t = "SELL HIM SOMETHING", sub = "Goods, locked phones, dirty notes", col = UI.ACID})
		var i := await UI.menu("Dazza's logistics", it, {hue = Color("3aa84a"), look = w.dazza.look, anim = "smoke", sub = "On you: %s" % G.gbp(G.s.cash + G.s.dirty)})
		if i < 0: return
		if i == it.size() - 1: await Goods.fence("Dazza", {hue = Color("3aa84a"), look = w.dazza.look}, fr); continue
		if i < 3:
			if not G.pay_street(DB.DRUGS[ks[i]][1] * 5 * cut): continue
			G.s.stash[ks[i]] += 5
			if not G.s.flags.has("tip_deal"): G.s.flags.tip_deal = true; UI.toast("Buyers show a green SELL button. After dark is best.")
		else:
			var g: String = ["lockpick", "knife", "pistol"][i - 3]
			if G.pay_street([20.0 if fr >= 3 else 35.0, 40.0, 1450.0][i - 3]): G.s.inv[g] = 1; UI.toast("Got: " + DB.GEAR[g][0])
const FOUND := ["Socks. So many socks.", "A drawer of takeaway menus and one single glove.", "Batteries. All dead. Kept anyway.", "Love letters. You read one. You feel worse.", "A birthday card that says 'To Grandad'. You put it back.", "Three sets of keys to nothing.", "Somebody's teeth.", "A half-finished jigsaw of this exact street.", "A diary. Tuesday: 'mince'. That's all it says.", "Custard creams, 2019."]
func rummage(d: Dictionary) -> void:
	w.inside.pts.erase(d); if w.raid: w.raid.touch(); w.raid.noise(w.player.global_position - World.IN, 2.4 if w.player.sneaking else 4.2)
	w.player.busy = 1.0; var p: Vector3 = d.pos + World.IN; w.player.rotation.y = atan2(-(p.x - w.player.global_position.x), -(p.z - w.player.global_position.z)); w.player.h.play("kneel" if randf() < .4 else "use"); Au.play("cloth"); await get_tree().create_timer(.95).timeout
	if not is_instance_valid(w.inside) or w.burgle.is_empty(): return
	w.player.h.play("idle"); var r := randf(); var t: int = w.burgle.tier; G.add_xp("burglary", 14 + t * 6)
	if r < .34: var c := 5 + randi() % (20 + 25 * (t + 1)); G.earn(c, true); Au.play("notes"); UI.toast("%s, folded very small." % G.gbp(c), UI.ACID)
	elif r < .48:
		var k: String = ["shades", "phone", "perfume", "watch", "ring", "coins", "jewels"][mini(6, randi() % (3 + t))]
		Goods.take(k); w.burgle.got += 1; Au.play("drop"); Au.play("good", 1.1, -8); UI.toast("Found: " + DB.LOOT[k][0], UI.ACID)
	else: UI.toast(FOUND.pick_random())

## A sealed-up council house: an evening's noise for whatever got left behind.
func boards(b: Dictionary) -> void:
	if G.s.flags.get("b%d" % b.id, -99) > G.s.day - 21: await UI.note(b.addr, "You've already been through it. Damp, a dead pigeon and somebody's gas bill from 2019."); return
	var i := await UI.menu(b.addr, [{t = "PRISE A BOARD OFF", sub = "Loud. Quieter with Strength and Burglary.", col = UI.CORAL}, {t = "LEAVE IT", sub = "It's boarded up for a reason."}], {sub = "Empty since the last tenants went"})
	if i != 0: return
	G.s.flags["b%d" % b.id] = G.s.day; w.player.h.play("pick", .8, true); Au.play("jiggle"); await UI.pass_time("Working the nails out", 25, {energy = 14}); G.add_xp("strength", 45); G.add_xp("burglary", 35)
	if randf() < .42 - G.lvl("strength") * .003 - G.lvl("burglary") * .003 - (.2 if G.is_night() else 0.0): w.crime("Breaking and entering", .7, 24)
	match randi() % 6:
		0: await UI.note("Nobody's been in for years", "Peeling paper, a sink full of leaves. You come out with wet socks and nothing else.")
		1: var c := 12 + randi() % 24; G.earn(c, true); await UI.note("Behind the skirting", "A tobacco tin with %s in it. Somebody's rainy day." % G.gbp(c), UI.TEAL)
		2: Goods.take("copper"); await UI.note("The pipes are still in", "You come out with an armful of copper. A fence will take it.", UI.TEAL)
		3: Goods.take("watch"); await UI.note("Left on a nail", "An old wristwatch, still ticking. How is it still ticking?", UI.TEAL)
		4: await UI.talk("A VOICE IN THE DARK", ["Oi. This one's taken.", "I've got a kettle and a camp bed in here. Go and find your own."], {look = Look.random(RandomNumberGenerator.new()), mood = "angry"}); UI.toast("You put the board back.", UI.MUTE)
		5: G.s.hp = maxf(5.0, G.s.hp - 9.0); Au.play("hurt"); await UI.note("The stairs gave way", "Only the bottom three, luckily. You limp back out with dust in your hair.", UI.CORAL)

func burgle(b: Dictionary) -> void:
	var need: int = BURG_LVL[b.tier]
	if G.lvl("burglary") < need: await UI.note("Out of your league", "Proper locks, cameras, a dog called Kaiser. You need Burglary level %d for this one." % need, UI.CORAL); return
	if G.s.flags.get("b%d" % b.id, -9) > G.s.day - 7: await UI.note("Too hot", "You've already done this one. They've changed the locks and bought a camera. Give it a week.", UI.CORAL); return
	var sc := await Mini.play("lock", {rounds = 3, zone = .12 + G.lvl("burglary") * .002 + Perk.p("bg_pins", .03), title = "Pick the lock"})
	if sc < .6: G.add_xp("burglary", 10); UI.toast("The lock screamed.", UI.CORAL); w.crime("Attempted burglary", 1.0, 26); return
	await doors.enter(b, "pick")
func loot(it: String, d: Dictionary) -> void:
	if not w.inside.pts.has(d): return
	w.inside.pts.erase(d); d.node.queue_free(); w.player.h.play("pick", 1.3, true); w.player.busy = .5; w.burgle.got += 1; Au.play("cloth"); if w.raid: w.raid.touch(); w.raid.noise(w.player.global_position - World.IN, 1.8 if w.player.sneaking else 3.6)
	if it == "cash": G.earn(20 + randi() % 60 * (1 + w.burgle.tier), true)
	else: Goods.take(it); UI.toast("Bagged: " + DB.LOOT[it][0])
	G.add_xp("burglary", 40 + w.burgle.tier * 38)
	if w.burgle.got == 1: G.s.stats.burgles += 1
func car(it: Node3D) -> void:
	var inf := Motors.info(w, it); if inf.fob and not inf.held and not inf.mine and not (it is Car and it.mode != "parked"): UI.toast("Keyless. Without its fob it isn't going anywhere.", UI.MUTE); return
	var c: Car = w.parking.real(it) if it is Parking.Stood else it
	if c.owned or c == w.my_car: await CarDoor.get_in(w, c); return
	if inf.held: Au.play("beep", 1.4, -6); Motors.used(inf.k); await CarDoor.get_in(w, c); G.commit("Vehicle theft", .4, false); return
	if c.mode == "parked":
		if not await CarDoor.get_in(w, c, {zone = .19 + G.lvl("driving") * .0025 + Perk.p("dr_wire", .05), lock = inf.lock}): UI.toast("The alarm's going.", UI.CORAL); w.crime("Attempted vehicle theft", .8, 30); Au.play("alarm"); return
		w.crime("Vehicle theft", 1.4, 22); G.add_xp("driving", 20); return
	else: w.crime("Carjacking", 2.4, 34); w.panic(c.global_position, 20)
	c.owned = c == w.my_car; await CarDoor.get_in(w, c); G.add_xp("driving", 20)
func holdup(k: String) -> void:
	var hd := Trades.hold(k); if hd.is_empty(): UI.toast("Nothing in the till worth having.", UI.MUTE); return
	var uid := str(w.in_place.get("uid", k)); var need: int = hd[0]
	if G.lvl("holdups") < need: await UI.note("Bit ambitious", "You need Hold-ups level %d for this place. Muggings and corner shops first." % need, UI.CORAL); return
	if G.s.weapon == "": await UI.note("With what?", "You'd be robbing them with your personality. Equip a weapon first.", UI.CORAL); return
	if G.s.flags.get("h_" + uid, -9) > G.s.day - 5: await UI.note("Already done", "They've got a baseball bat under the counter now and it's got your name on it.", UI.CORAL); return
	if not await UI.yes("Hold-up", "Fear opens the till. Too little and they hit the alarm, too much and they freeze. The police WILL come.", "HANDS UP", "BACK OUT", UI.CORAL): return
	G.s.flags["h_" + uid] = G.s.day
	if w.inside.people.size() > 0: for p in w.inside.people: p.play("handsup")
	await UI.splash("Nobody move", "Till. Bag. Now.", UI.CORAL, 1.0); var sc := await Mini.play("till", {secs = 9.0 + G.lvl("holdups") * .05 + Perk.p("ho_time", 3.0), zone = .24 + G.lvl("holdups") * .002 + Perk.p("ho_nerve", .05)}); var base: float = hd[1] * Perk.w("ho_safe", 1.15)
	G.earn(snappedf(base * (.2 + sc * 1.1), 1), true); G.s.stats.holdups += 1; G.add_xp("holdups", 90 + base * .10); G.commit("Armed robbery", hd[2]); await w.go_out(); UI.pad.tip("RUN. Lose them, then lie low.", 5); w.hunt.eta = 2.0 + Perk.p("ho_gone", 4.0)

# ---------------------------------------------------------------- court and prison
func court() -> void:
	Au.play("clang", .6); await UI.splash("Nicked", "\"You do not have to say anything...\"", Color("3f7bff"), 2.0)
	if G.lvl("charisma") >= 40 and G.stars() <= 1: await UI.note("Talked your way out", "Twenty minutes on the kerb, one very good story. \"Go home. Don't let me see you again.\"", UI.TEAL); return
	var v := G.sentence(); var ch := []
	for k in v.names: ch.append({t = k.to_upper(), right = "x%d" % v.names[k] if v.names[k] > 1 else ""})
	ch.append({t = "PLEAD GUILTY", sub = "A quarter off", col = UI.ACID}); ch.append({t = "FIGHT IT", sub = "Law level %d. Win and you walk. Lose and it's a third more." % G.lvl("law"), col = UI.TEAL})
	var i := -1
	while i < v.names.size(): i = await UI.menu("Weymouth Crown Court", ch, {back = false, hue = Color("3f7bff"), sub = "The charges against %s" % G.s.name})
	var k := .75
	if i == v.names.size() + 1:
		var sc := await Mini.play("quiz", {cat = "law", n = 5, time = 10})
		if sc >= clampf(1.05 - G.lvl("law") * .008 - Perk.p("la_doubt", .2), .4, 1.0): await UI.splash("Not guilty", "The jury took eleven minutes.", UI.ACID, 2.2); G.add_xp("law", 260); G.charges.clear(); await _release("You walk out into the rain a free person."); return
		k = 1.33; G.add_xp("law", 60)
	k *= Perk.w("la_mit", .88); v.days = int(v.days * k); v.fine = snappedf(v.fine * k, 1); var lost := G.jail(v)
	if v.days <= 0: await UI.splash("Community order", "And a fine. And a stern look.", Color("3f7bff"), 2.0); await _lost(lost); await _release(""); return
	await UI.splash("%d days" % v.days, "\"Take them down.\"", UI.NAVY.lightened(.15), 2.4); await _lost(lost); await UI.close_wipe(); await UI.open_wipe(); var left: int = v.days; var wk := 1
	while left > 0:
		var it := [{t = "HIT THE WEIGHTS", sub = "Strength and brawling"}, {t = "PRISON LIBRARY", sub = "Law and academics"}, {t = "KITCHEN DUTY", sub = "Cooking, and first pick of the custard"}, {t = "LEARN THE TRADE", sub = "Your cellmate did forty burglaries"}, {t = "RUN THE WING", sub = "Dealing and brawling. Risky."}]
		var span := mini(left, maxi(7, int(v.days / 6.0))); var c := await UI.menu("HMP Portholme", it, {back = false, hue = Color("5d6a8a"), look = G.s.look, anim = "sad", sub = "%d days left. How do you spend the next %d?" % [left, span], plain = true}); var xp := span * 26.0
		match c:
			0: G.add_xp("strength", xp); G.add_xp("brawling", xp * .6)
			1: G.add_xp("law", xp); G.add_xp("academics", xp * .7); G.s.study += span
			2: G.add_xp("cooking", xp * 1.3)
			3: G.add_xp("burglary", xp); G.add_xp("stealth", xp * .6)
			_:
				G.add_xp("dealing", xp); G.add_xp("brawling", xp * .7)
				if randf() < .35: left += 14; await UI.note("Shakedown", "They found the phone. In the custard. Fourteen days added.", UI.CORAL)
		if randf() < .5: await UI.talk(["CELLMATE", "THE SCREW", "LETTER FROM PRIYA"][wk % 3], [["You snore. You also talk. Who's 'unexpected item'?", "Exercise yard's closed. Reason: weather. It's always weather.", "They gave your till to a nineteen-year-old called Jaxxon. He can't do coins. Come home."][wk % 3]], {col = Color("5d6a8a")})
		G.serve(span); left -= span; wk += 1
	await _release("%d days. The gate shuts behind you. Same rain, new date." % v.days)
func _lost(l: Array) -> void:
	var it := []
	for x in l: it.append([(x as String).left(1).to_upper() + (x as String).substr(1), ""])
	if it.size() > 0: await UI.report("What it cost you", it, UI.CORAL)
func _release(tx: String) -> void:
	if tx != "": await UI.splash("Released", tx, UI.TEAL, 2.2)
	await UI.close_wipe(); w.clear_heat(); w.clear_pcars(); w._drop_inside(); w.burgle = {}; var pl: Dictionary = w.town.places.police; w.place(pl.pos + pl.out * 1.0); w.cam_yaw = atan2(-pl.out.x, -pl.out.z); w.player.arm(); w.player.dead = false; G.s.hp = maxf(G.s.hp, 50); w.refresh_car(); w.refresh(); await UI.open_wipe(); G.save()

# ---------------------------------------------------------------- people
## A proper fuss for a dog or a cat.
func pet(a: Dictionary) -> void:
	var p := w.player; var to: Vector3 = a.p - p.global_position; to.y = 0; p.rotation.y = atan2(-to.x, -to.z); var is_cat: bool = a.b.cat; if a.has("own") and a.own: a.own.wait = 4.5; a.own.minding = a.b
	a["pet"] = 3.4; if is_cat: a.st = "rest"; a.mood = "sit"; a.t = 9.0
	p.busy = 3.2; p.h.play("pet"); await get_tree().create_timer(.5).timeout; Au.play("purr" if is_cat else "pant", 1.0, -5.0); if is_cat: Larks.cat(); await get_tree().create_timer(2.1).timeout; p.h.play("idle")
	var k := "fuss" + str(a.name); var first: bool = int(G.s.flags.get(k, -9)) != G.s.day; G.s.flags[k] = G.s.day
	if first: G.s.needs.fun = minf(100, G.s.needs.fun + (7 if not is_cat else 6)); UI.toast(("%s likes you. " % a.name) + (["Good judge of character, supposedly.", "First nice thing all day.", "You needed that more than they did."].pick_random()), UI.TEAL)
	if a.has("own") and a.own and is_instance_valid(a.own) and randf() < .7: a.own.said = 0.0; a.own.bark(["That's %s. He's a softie." % a.name, "She never does that. %s likes you." % a.name, "Careful, %s will have your chips." % a.name, "Don't stop, you'll never hear the end of it."], 2.6)
func chat(q: Ped) -> void:
	q.state = "chat"; w.look_at_them(q.h); var r := await Folk.chat(q, w); w.look_away(); if is_instance_valid(q): q.state = r
	if r == "fight": UI.toast("They've had enough. They're squaring up.", UI.CORAL)
func chatin(q: Human) -> void: ## somebody in a shop, on whichever side of the counter
	var m: Dictionary = q.get_meta("who", {}); if m.is_empty(): return
	var was := q.rotation.y; var to := w.player.global_position - q.global_position; if q.flex: q.flex.aim = w.player
	if not m.get("on", false): q.create_tween().tween_property(q, "rotation:y", lerp_angle(was, atan2(-to.x, -to.z), 1.0), .3)
	w.player.rotation.y = atan2(to.x, to.z); w.look_at_them(q); await Folk.chat(m, w); w.look_away(); q.set_meta("who", m)
	if is_instance_valid(q) and not m.get("on", false): q.create_tween().tween_property(q, "rotation:y", was, .5)
func broken() -> void: ## standing over what's left of the bike
	var r: Dictionary = G.s.ride; var k: String = r.get("k", "")
	if k == "wreck":
		await UI.note("That's that, then", "The back wheel has folded and the chain is in two pieces. It isn't worth mending.\n\nPeople sell bikes in the small ads of the Weymouth Echo. Any corner shop has the paper.", UI.TEAL); G.s.ride = {}; w.rides.kind = ""; w.rides.refresh()
		if not "wheels" in G.s.goals: G.s.track = "wheels"
		UI.pad.peek("goal", 12.0); return
	var cost: float = {bike = 22.0, bike2 = 38.0, scoot = 55.0}.get(k, 25.0); var i := await UI.menu("Bike trouble", [{t = "FIX IT HERE", sub = "Repair level 8, and a fair bit of swearing", off = G.lvl("repair") < 8}, {t = "RING THE BIKE SHOP", sub = "They'll come out to you and mend it", right = G.gbp(cost), off = not G.can_pay(cost)}], {hue = UI.TEAL, sub = "Flat tyre and a slipped chain" if k != "scoot" else "The battery's cooked"})
	if i == 0:
		if k != "scoot" and await Mini.play("chain", {slack = Job.knack("repair")}) < .4: UI.toast("It's off again before you've stood up. Have another go.", UI.CORAL); await UI.pass_time("Swearing at a chain", 15, {hygiene = -6.0}); return
		await UI.pass_time("On your knees with a spanner", 40, {hygiene = -14.0}); G.add_xp("repair", 90)
	elif i == 1 and G.pay(cost): await UI.pass_time("Waiting for the van", 50)
	else: return
	r.erase("broke"); r.m = w.rides.lasts() * (.55 if i == 0 else 0.0); r.st = 0; w.rides.refresh(); UI.toast("Rides like it used to.", UI.TEAL)
func friend(k: String, d) -> void:
	var f: Array = G.s.friends[k]; var F: Dictionary = DB.FRIENDS[k]; var lk := Interior.friend_look(k); var opt := {look = lk, col = Color(F.col).darkened(.15)}; var nm: String = (F.name as String).to_upper()
	if f[1] >= 3.0 + f[0] * 3.0 and f[0] >= 1 and f[0] < 5 or f[0] == 0: # rank scene ready
		var sc: Array = DB.SCENES[k][mini(f[0], 3)]
		if f[0] == 0 or f[2] != G.s.day:
			var ch := []
			for c in sc[1]: ch.append(c[0])
			opt.choices = ch; var i: int = clampi(await UI.talk(nm, sc[0], opt), 0, ch.size() - 1); opt.erase("choices"); await UI.talk(nm, [sc[1][i][2]], opt)
			f[0] += 1; f[1] = float(sc[1][i][1]); f[2] = G.s.day; G.s.needs.social = minf(100, G.s.needs.social + 25); G.add_xp("charisma", 45 + f[0] * 20); await UI.splash("Rank %d" % f[0], "%s   %s%s" % [F.arc, F.name, "" if F.perk[mini(f[0], F.perk.size()) - 1] == "" else ":  " + F.perk[mini(f[0], F.perk.size()) - 1]], Color(F.col).darkened(.1), 2.2); G.advance(20); return
	var it := [{t = "HANG OUT", sub = "An hour together. Builds the bond.", off = f[2] == G.s.day}, {t = "BUY THEM SOMETHING", sub = "A tenner goes a long way", right = "£10", off = f[2] == G.s.day}, {t = "JUST A QUICK WORD"}]
	var r := await UI.menu(F.name, it, {look = lk, hue = Color(F.col).darkened(.15), sub = "%s   Rank %d   %s" % [F.arc, f[0], "MAX" if f[0] >= 5 else ("Ready to talk tomorrow" if f[1] >= 3.0 + f[0] * 3.0 else "Bond %d of %d" % [int(f[1]), 3 + int(f[0]) * 3])], bar = 0})
	if r < 0: return
	if r == 2: await UI.talk(nm, [["You look like shit. Affectionately.", "Can't stop. Well, I can. I just don't want to.", "Tell me one good thing that happened today. Make it up if you have to."].pick_random()], opt); G.s.needs.social = minf(100, G.s.needs.social + 4); return
	if r == 1 and not G.pay(10): return
	await UI.pass_time("With " + F.name, 60, {social = 12.0, fun = 9.0}); G.bond(k, 3.0 if r == 0 else 4.5); G.add_xp("charisma", 24); UI.toast("%s: bond up" % F.name, Color(F.col))

# ---------------------------------------------------------------- property, business, bank
func estate() -> void:
	if not G.s.flags.has("met_t"): G.s.flags.met_t = true; await UI.talk("TOBIAS HARTLEY", ["Welcome to Hartley & Crumb! If it's got a front door and a sad story, I can sell it to you.", "Here's the map. Tap an area, tap a house, book a viewing. Book six! Make a day of it. I'll meet you outside."], {look = Interior.friend_look("tobias"), col = Color("2f6f96")})
	await EstateMap.open(w)
func portfolio() -> void:
	while true:
		var ids: Array = G.s.props.keys(); var it := []
		for id in ids: var p: Dictionary = G.s.props[id]; it.append({t = p.addr.to_upper(), sub = ("Home" if str(G.s.home) == str(id) else ("Let out" if p.let else "Empty")) + ("   Mortgage left: " + G.gbp(p.mort) if p.mort > 0 else "   Owned outright"), right = G.gbp(p.price), tick = str(G.s.home) == str(id)})
		if it.is_empty():
			var rents := "You rent Flat 2B, Gull Court. %s a week, damp included. Hartley & Crumb on the St. Mary Street will sell you any house in town." % G.gbp(G.s.rent_due)
			await UI.note("Property", "You haven't got one. The locks on Flat 2B have been changed." if Bills.homeless() else rents); return
		var i := await UI.menu("Property", it, {hue = UI.TEAL, w = .62})
		if i < 0: return
		var id: String = ids[i]; var p: Dictionary = G.s.props[id]; var here: bool = str(G.s.home) == str(id)
		var j := await UI.menu(p.addr, [{t = "LIVE HERE", off = here or p.let}, {t = "EVICT TENANTS" if p.let else "LET IT OUT", right = "" if p.let else G.gbp(p.price * .015) + "/wk", off = here}, {t = "PAY OFF MORTGAGE", right = G.gbp(p.mort), off = p.mort <= 0}, {t = "SELL", right = G.gbp(p.price * .97 - p.mort), sub = "After fees and mortgage"}, {t = "SHOW ON MAP"}], {hue = UI.TEAL})
		match j:
			0:
				G.s.home = int(id); w.refresh_car(); UI.toast("Home is now " + p.addr)
				if w.inside and w.my_car: w.my_car.visible = false
			1: p.let = not p.let
			2: if G.pay(p.mort): p.mort = 0.0
			3:
				if await UI.yes("Sell up?", "Sell %s for %s after fees and mortgage?" % [p.addr, G.gbp(p.price * .97 - p.mort)], "SELL", "KEEP IT"):
					G.earn(p.price * .97 - p.mort, false, true); G.s.props.erase(id)
					if here: G.s.home = -1; UI.toast("Back to Flat 2B, then.")
			4: var b: Dictionary = w.town.buildings[int(id)]; G.s.flags.wp = [b.door.x, b.door.z]; G.s.flags.gps = "own"; UI.toast("Marked on your map")
func bizlist() -> void:
	while true:
		var ks := DB.BIZ.keys(); var it := []
		for q in w.town.shops: if not q.k in ["empty", "station", "lighthouse"] and not Trades.deal(q.uid).is_empty() and not DB.BIZ.has(q.k): ks.append(q.uid)
		ks.sort_custom(func(x, y): return G.biz_price(x) < G.biz_price(y))
		for k in ks: var b := Trades.deal(k); it.append({t = b.name.to_upper(), sub = b.blurb if G.lvl("business") >= b.lvl else "Needs Business level %d" % b.lvl, right = "YOURS" if G.s.biz.has(k) else G.gbp(G.biz_price(k)), off = G.lvl("business") < b.lvl, tick = G.s.biz.has(k)})
		var i := await UI.menu("Businesses", it, {hue = UI.ACID, w = .66, sub = "Profit lands in the bank every midnight."})
		if i < 0: return
		await biz(ks[i])
func biz(k: String) -> void:
	var d := Trades.deal(k); if d.is_empty(): await UI.note("Not for sale", "This one isn't going anywhere.", UI.BLUE); return
	if not G.s.biz.has(k):
		if G.lvl("business") < d.lvl: await UI.note(d.name, "Needs Business level %d. The library has books on it." % d.lvl); return
		if await UI.yes(d.name, "%s\n\n%s buys it. Typical takings about %s a day before costs." % [d.blurb, G.gbp(G.biz_price(k)), G.gbp(d.base)], "BUY IT", "NOT YET", UI.ACID) and G.pay(G.biz_price(k)):
			G.s.biz[k] = {price = 1.0, staff = 1, ads = 0, upg = 0, launder = false, last = 0.0, total = 0.0}; G.add_xp("business", 150); await UI.splash("Open for business", d.name, UI.ACID, 2.0)
		else: return
	while true:
		var b: Dictionary = G.s.biz[k]; var up := snappedf(d.price * .22 * (b.upg + 1), 10)
		var i := await UI.menu(d.name, [{t = "PRICES: " + {0.8: "CHEAP", 1.0: "FAIR", 1.2: "DEAR", 1.4: "DAYLIGHT ROBBERY"}.get(snappedf(b.price, .1), "FAIR"), sub = "Dearer prices thin the crowd"}, {t = "STAFF: %d" % b.staff, sub = "Better service, bigger wage bill"}, {t = "ADVERTISING: %d" % b.ads, sub = "Pulls in more punters"}, {t = "UPGRADE THE PLACE", sub = "Level %d of 5" % b.upg, right = G.gbp(up), off = b.upg >= 5}, {t = "WORK A SHIFT YOURSELF", sub = "Business and charisma xp, plus a little cash"}, {t = "LAUNDER CASH: " + ("ON" if b.launder else "OFF"), sub = "Cleans up to %s a day" % G.gbp(d.launder), col = UI.CORAL if b.launder else UI.PAPER}, {t = "SELL THE BUSINESS", right = G.gbp(d.price * (.75 + b.upg * .12))}], {hue = UI.ACID, w = .56, sub = "Yesterday %s   All time %s" % [G.gbp(b.last), G.gbp(b.get("total", 0.0))]})
		match i:
			-1: return
			0: b.price = .8 if b.price > 1.35 else b.price + .2
			1: b.staff = (b.staff + 1) % 4
			2: b.ads = (b.ads + 1) % 4
			3: if G.pay(up): b.upg += 1; G.add_xp("business", 60)
			4:
				if G.s.flags.get("biz_day", -1) == G.s.day: UI.toast("You've already grafted today."); continue
				G.s.flags.biz_day = G.s.day; var sc := await Mini.play(({van = "fryer", kebab = "fryer", cafe = "coffee", launderette = "sorting", barber = "haircut", vape = "till", club = "pour", hotel = "filing"} as Dictionary).get(k, "till"), {title = d.name, who = ({launderette = "wash"} as Dictionary).get(k, k), level = mini(4, int(b.upg)), slack = Job.knack("business")}); await UI.pass_time("Minding the shop", 240, {energy = -6.0, social = 3.0}); G.earn(snappedf(d.base * (.25 + sc * .4), .01)); G.add_xp("business", 70 + sc * 80); G.add_xp("charisma", 20)
			5: b.launder = not b.launder
			6: if await UI.yes("Sell " + d.name + "?", "You'll get %s." % G.gbp(d.price * (.75 + b.upg * .12)), "SELL", "KEEP IT"): G.earn(d.price * (.75 + b.upg * .12), false, true); G.s.biz.erase(k); return
func bank() -> void:
	while true:
		var i := await UI.menu("Weymouth Savings", [{t = "PAY IN ALL CASH", right = G.gbp(G.s.cash), off = G.s.cash <= 0}, {t = "WITHDRAW £50", off = G.s.bank < 50}, {t = "WITHDRAW £500", off = G.s.bank < 500}, {t = "PAY IN DIRTY CASH", sub = "They count it. They look at you. They count it again.", right = G.gbp(G.s.dirty), off = G.s.dirty <= 0, col = Color("ffc4d8")}], {hue = UI.TEAL, sub = "Balance " + G.gbp(G.s.bank)})
		match i:
			-1: return
			0: G.s.bank += G.s.cash; G.s.cash = 0.0; Au.play("notes")
			1: G.s.bank -= 50; G.s.cash += 50; Au.play("whirr"); Au.play("notes")
			2: G.s.bank -= 500; G.s.cash += 500; Au.play("whirr"); Au.play("notes")
			3:
				if await UI.yes("Really?", "Under £300 usually goes unnoticed. More than that and somebody rings somebody."):
					var a: float = G.s.dirty; G.s.dirty = 0.0
					if a > 300 and randf() < clampf(a / 3000.0, .25, .95): await UI.splash("Account frozen", "%s seized. The police are on their way." % G.gbp(a), UI.CORAL, 2.0); G.commit("Money laundering", 2.5); await w.go_out(); return
					G.s.bank += a; Au.play("notes")
func cage() -> void:
	var amt := minf(G.s.dirty, 600.0); var chips: int = G.s.flags.get("chips", 0)
	var i := await UI.menu("The cage", [{t = "WASH DIRTY CASH", sub = "Up to £600 a day. The house keeps %d%%." % (20 if G.s.friends.vinny[0] >= 4 else 30), right = G.gbp(amt), off = amt <= 0 or G.s.flags.get("cage_day", -1) == G.s.day}, {t = "FREE CHIPS", sub = "Vinny's regards", right = G.gbp(chips), off = chips <= 0}], {hue = UI.ACID, info = "Dirty notes in, chips out, chips in, clean notes out. Everybody involved is looking at the ceiling."})
	if i == 0: G.s.flags.cage_day = G.s.day; G.s.dirty -= amt; var c := amt * (.8 if G.s.friends.vinny[0] >= 4 else .7); G.earn(c); G.s.stats.laundered += c; G.add_xp("business", 20)
	elif i == 1: G.s.flags.chips = 0; G.earn(chips)
