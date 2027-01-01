class_name Side
extends RefCounted
## Businesses run from a kitchen table. No lease and no staff: people ring up, you say when, you do the work at home, and word gets round.
## G.s.sides = {kind: {rep 0..100, jobs [{who, what, pay, day, mins, lv}], done, total, helper}}
## name, what it costs to start, skill it leans on, level wanted, usual pay, usual minutes, how it is played, what it is, [what people ask for: words, pay x, minutes x, extra level]
const K := {
	cakes = ["Celebration cakes", 60, "cooking", 1, 26, 90, "icing", "Birthdays, weddings, apologies. The smell sells it.", [["a birthday cake shaped like a tractor", 1.0, 1.0, 0], ["two dozen cupcakes for the school fair", .9, .9, 0], ["a wedding cake, three tiers", 3.4, 2.6, 18], ["a cake that says sorry", .8, .7, 0], ["a retirement cake with a boat on it", 1.3, 1.2, 6]]],
	fixing = ["Mending things", 45, "repair", 1, 24, 75, "mend", "Kettles, lamps, clocks, the odd rocking horse.", [["a toaster that only does one side", .8, .8, 0], ["their nan's radio", 1.2, 1.2, 5], ["a lamp that hums", .8, .7, 0], ["a sewing machine from 1961", 1.9, 1.7, 14], ["a kettle with sentimental value", .9, .8, 0]]],
	tutor = ["Tutoring", 20, "academics", 8, 30, 60, "marking", "An hour at the table with somebody who has an exam coming.", [["fractions, from the beginning", .9, 1.0, 0], ["an essay plan that isn't just the title", 1.0, 1.0, 4], ["a mock maths paper", 1.3, 1.3, 10], ["help reading a contract", 1.6, 1.0, 16]]],
	web = ["Websites", 120, "tech", 10, 60, 150, "debug", "Every shop in town wants one and none of them know why.", [["a page with opening times on it", .7, .7, 0], ["a website for a dog groomer", 1.0, 1.0, 2], ["an online shop for candles", 1.8, 1.8, 12], ["a booking page for a B&B", 1.5, 1.4, 8]]],
	sewing = ["Alterations", 55, "repair", 4, 20, 60, "sew", "Hems, zips and the things people have grown out of.", [["trousers taken up two inches", .7, .6, 0], ["a zip that gave out at a christening", .9, .9, 0], ["a wedding dress let out, quietly", 2.6, 2.2, 14], ["a carnival costume, half a lobster", 1.6, 1.6, 8]]],
	hair = ["Kitchen haircuts", 40, "charisma", 6, 16, 40, "haircut", "A chair, a towel, and all the news in the street.", [["a trim before an interview", 1.0, 1.0, 0], ["a fringe rescued", 1.2, 1.1, 4], ["three brothers, one after another", 2.4, 2.4, 6], ["a colour that has to be undone", 2.2, 2.0, 14]]],
	flipping = ["Buying and selling", 80, "retail", 3, 28, 60, "sorting", "Boxes in the hall, parcels by the door.", [["a job lot of picture frames", 1.0, 1.0, 0], ["a box of old football programmes", 1.3, 1.0, 5], ["somebody's entire loft", 2.4, 2.2, 10], ["forty identical teapots", 1.1, 1.0, 0]]],
	cards = ["Trading card dealer", 100, "retail", 6, 34, 50, "grade", "Sleeves, sorting, and knowing what things are worth.", [["a collection to be sorted and priced", 1.0, 1.2, 0], ["a rare one found for a birthday", 1.6, 1.0, 6], ["a shoebox from an attic to go through", 1.3, 1.3, 4], ["a whole set, sleeved and in order", 2.0, 1.8, 12]]],
	books = ["Bookkeeping", 35, "business", 10, 42, 90, "ledger", "Other people's receipts, in other people's carrier bags.", [["a carrier bag of receipts", 1.0, 1.0, 0], ["a tax return due yesterday", 1.6, 1.3, 6], ["a year of a pub's books", 2.6, 2.4, 16]]]}
const NAMES := ["Mrs Okoro", "Mr Penhale", "Dilys", "Big Sue", "a nurse called Femi", "Mr Bagshaw", "the vicar", "Tamsin from the chandler's", "a man called Clive", "Mrs Hallett", "Jules at the bakery", "the scout leader", "a couple from Rodwell", "Grigor", "Miss Achebe", "somebody's uncle"]
static func all() -> Dictionary:
	if not G.s.has("sides"): G.s.sides = {}
	return G.s.sides
static func jobs() -> Array: ## [[kind, job]] soonest first
	var o := []; for k in all(): for j in all()[k].jobs: o.append([k, j])
	o.sort_custom(func(a, b): return int(a[1].day) < int(b[1].day)); return o
static func word(rep: float) -> String: return "Nobody has heard of you yet" if rep < 12 else ("People are starting to mention you" if rep < 35 else ("Known for it round here" if rep < 65 else ("Booked up and recommended" if rep < 90 else "The one everybody rings")))
static func home(w: World) -> bool: return w != null and w.inside != null and w.in_key == "home" and w.in_home == (-2 if int(G.s.home) < 0 else int(G.s.home)) and w.burgle.is_empty()
static func ring(k: String) -> void: ## somebody asks for something
	var b: Dictionary = all()[k]; var q: Array = K[k]; var ok: Array = (q[8] as Array).filter(func(x): return int(x[3]) <= int(float(b.rep) * .35)); if ok.is_empty(): ok = [q[8][0]]
	var x: Array = ok.pick_random(); b.jobs.append({who = NAMES.pick_random(), what = x[0], pay = snappedf(float(q[4]) * float(x[1]) * (1.0 + float(b.rep) * .008) * randf_range(.9, 1.15), .5), day = int(G.s.day) + randi_range(1, 3), mins = roundi(float(q[5]) * float(x[2])), lv = int(q[3]) + int(x[3])})
static func day(rep: Dictionary) -> void: ## at midnight: late ones are gone, the helper has done one, the phone rings
	for k in all():
		var b: Dictionary = all()[k]
		if b.get("helper", false) and not b.jobs.is_empty(): var j: Dictionary = b.jobs.pop_front(); var got := snappedf(float(j.pay) * .55, .01); G.s.bank += got; b.total += got; b.done += 1; rep.lines.append(["%s, done by your helper" % K[k][0], got])
		var late: Array = b.jobs.filter(func(j): return int(j.day) < int(G.s.day))
		if not late.is_empty(): b.jobs = b.jobs.filter(func(j): return int(j.day) >= int(G.s.day)); b.rep = maxf(0.0, float(b.rep) - 7.0 * late.size()); rep.lines.append(["%s: %d let down" % [K[k][0], late.size()], 0.0])
		for i in (1 if randf() < .55 + float(b.rep) * .006 else 0) + (1 if randf() < float(b.rep) * .008 else 0): if b.jobs.size() < 5: ring(k)

static func open(w: World) -> void: ## the list on the phone
	while true:
		var it := []; var ks := []
		for q in jobs(): var j: Dictionary = q[1]; var left := int(j.day) - int(G.s.day); it.append({t = str(j.what).left(1).to_upper() + str(j.what).substr(1), sub = "%s, for %s. About %s" % [K[q[0]][0], j.who, _long(j.mins)], right = "%s, %s" % [G.gbp(j.pay), "TODAY" if left <= 0 else ("TOMORROW" if left == 1 else str(G.date(int(j.day))[2]))], hot = UI.CORAL if left <= 0 else UI.TEAL, col = Color("fff0c0") if left <= 0 else UI.PAPER}); ks.append(q)
		for k in all(): it.append({t = str(K[k][0]).to_upper(), sub = word(float(all()[k].rep)), right = "%d done" % int(all()[k].done), bar = float(all()[k].rep) / 100.0}); ks.append(k)
		it.append({t = "START SOMETHING NEW", sub = "Anything you can do at a kitchen table", col = Color("bfeaf2")}); ks.append("")
		var i := await UI.menu("From home", it, {hue = UI.ACID, w = .66, sub = "Work is done at your place. Late jobs are lost, and so is some of your name."})
		if i < 0: return
		if ks[i] is Array: await work(w, ks[i][0], ks[i][1])
		elif ks[i] == "": await start()
		else: await manage(ks[i])
static func _long(m: float) -> String: return "%d minutes" % roundi(m) if m < 75 else ("%.1f hours" % (m / 60.0)).replace(".0 ", " ")
static func start() -> void:
	var ks: Array = K.keys().filter(func(k): return not all().has(k)); if ks.is_empty(): await UI.note("From home", "You already do everything a person can do at one table."); return
	var i := await UI.menu("What will it be?", ks.map(func(k): var q: Array = K[k]; var ok: bool = G.lvl(q[2]) >= q[3]; return {t = str(q[0]).to_upper(), sub = q[7] if ok else "Needs %s %d" % [DB.SKILLS[q[2]][0], q[3]], right = G.gbp(q[1]), off = not ok or not G.can_pay(q[1])}), {hue = UI.TEAL, w = .62, sub = "The price is what you need to get going."})
	if i < 0 or not G.pay(K[ks[i]][1]): return
	all()[ks[i]] = {rep = 0.0, jobs = [], done = 0, total = 0.0, helper = false}; ring(ks[i]); Au.play("goal"); await UI.splash("Open for orders", K[ks[i]][0], UI.ACID, 1.6)
static func manage(k: String) -> void:
	while all().has(k):
		var b: Dictionary = all()[k]; var can: bool = float(b.rep) >= 50.0
		var i := await UI.menu(K[k][0], [{t = "HELPER: " + ("YES" if b.helper else "NO"), sub = "Does one job a night and keeps nearly half" if can else "Nobody will work for you until more people know your name", off = not can}, {t = "PUT A CARD IN THE SHOP WINDOW", sub = "Brings somebody in today", right = G.gbp(6), off = b.jobs.size() >= 5 or not G.can_pay(6)}, {t = "PACK IT IN", sub = "Give up this one"}], {hue = UI.ACID, w = .58, sub = "%s. Earned %s so far." % [word(float(b.rep)), G.gbp(b.total)]})
		match i:
			-1: return
			0: b.helper = not b.helper
			1: if G.pay(6): ring(k); UI.toast("Somebody rang within the hour", UI.TEAL)
			2: if await UI.yes("Pack it in?", "Anybody still waiting will have to go elsewhere.", "PACK IT IN", "CARRY ON"): all().erase(k)
static func work(w: World, k: String, j: Dictionary) -> void:
	var q: Array = K[k]; var b: Dictionary = all()[k]
	if not home(w): await UI.note(q[0], "%s, for %s.\n\nYou need to be at home to do this one." % [str(j.what).left(1).to_upper() + str(j.what).substr(1), j.who]); return
	if G.s.needs.energy < 8: UI.toast("Too tired to do it properly.", UI.CORAL); return
	if not await UI.yes(q[0], "%s, for %s. It'll take about %s and pays %s." % [str(j.what).left(1).to_upper() + str(j.what).substr(1), j.who, _long(j.mins), G.gbp(j.pay)], "GET ON WITH IT", "LATER", UI.TEAL): return
	var sc := await Mini.play(q[6], {title = q[0], who = {flipping = "flip"}.get(k, ""), level = clampi(int(float(j.lv) / 7.0), 0, 4), slack = Job.knack(q[2])} if q[6] != "mend" else {title = q[0], level = clampi(int(float(j.lv) / 7.0), 0, 4), slack = Job.knack(q[2])}); await UI.pass_time("%s: %s" % [q[0], j.what], float(j.mins) * (1.0 - minf(.3, G.lvl(q[2]) * .004)), {energy = -5.0 * Perk.fx("tire", q[2])})
	var good := clampf(sc * .7 + (G.lvl(q[2]) - float(j.lv)) * .012 + .22, 0.0, 1.0); var tip := snappedf(float(j.pay) * (.25 if good > .85 else 0.0), .5); var pay := snappedf(Perk.fx("pay", q[2]) * float(j.pay) * (1.0 if good > .4 else .5) + tip, .5)
	b.jobs.erase(j); b.done += 1; b.total += pay; b.rep = clampf(float(b.rep) + lerpf(-5.0, 9.0, good), 0.0, 100.0); G.earn(pay); G.add_xp(q[2], 25 + float(j.mins) * .4); G.add_xp("business", 12); G.s.needs.social = minf(100, G.s.needs.social + 4)
	await UI.talk(str(j.who).trim_prefix("a ").trim_prefix("the ").to_upper(), [["Oh, that's lovely. That's better than I asked for.", "I'm telling everybody. Here, keep the change."] if good > .85 else (["That's just the job. Thank you."] if good > .4 else ["Right. Well. It's nearly what I asked for.", "I'll give you half and we'll say no more about it."])]); Au.play("notes")
