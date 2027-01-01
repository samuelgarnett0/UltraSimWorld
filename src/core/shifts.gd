class_name Shifts
extends RefCounted
## The job board on the phone: proper jobs to apply for, and three odd shifts a day that somebody needs covering. One a day, paid the same night.
const A := [["Flyers on the seafront", "The Harbour Arcade", 3, 11.44, "charisma", "flick", "You give out four hundred. Three hundred and ninety are in the bin by the clock tower."], ["Stockroom, late delivery", "Fresh & Save", 4, 12.6, "strength", "stack:stock", "Forty cages of tins, and a man called Clive who watches."],
	["Pot wash", "The Salty Plaice", 4, 11.9, "cooking", "scrub:plates", "Your hands look ninety. The extractor sings one note."], ["Envelope stuffing", "Pike & Daughters", 3, 12.1, "law", "post", "Nine hundred letters about a hedge."], ["Car park marshal", "Weymouth Pavilion", 5, 12.0, "charisma", "routes:cars", "You wave. They ignore it. You wave."],
	["Invigilator", "The college", 3, 13.4, "academics", "klass:exam", "Two hours of silence and one dropped pencil."], ["Porter, one down", "Weymouth General", 5, 13.2, "medicine", "bed", "Miles of corridor, and one very long chat about a hip."], ["Till cover", "The garden centre", 4, 12.0, "retail", "till", "Everybody buys one plant and a scone."],
	["Bike courier, one day", "Tailwind Deliveries", 4, 13.0, "fitness", "courier", "Eleven miles, four dogs, no tips."], ["Bar back", "The Black Dog", 5, 12.2, "charisma", "pour", "You carry ice until you are ice."], ["Fence painting", "Weymouth council", 4, 12.4, "art", "scrub:fence", "Green. All of it green. You dream in green."], ["Software tester", "Saltwire", 3, 15.5, "tech", "debug", "You press the button nine hundred times. On the nine hundred and first it breaks."],
	["Scorer", "The recreation ground", 4, 11.8, "ball", "score", "Somebody shouts 'leg bye' and you write down 'lay-by'."], ["Fish market, early", "The harbour", 4, 14.2, "fishing", "sorting:fish", "You'll smell of it until Thursday."]]
static func today() -> Array: ## the same three all day
	var r := RandomNumberGenerator.new(); r.seed = hash([int(G.s.day), "shifts"]); var l := range(A.size()); var o := []
	for i in 3: o.append(l.pop_at(r.randi() % l.size()))
	return o
static func open(a: Acts) -> void:
	while true:
		var did: bool = int(G.s.flags.get("agency", -1)) == int(G.s.day); var it := [{t = "JOBS GOING", sub = "Proper ones, with a uniform. Apply from here" if G.s.job.id == "" else "You're at %s" % DB.CAREERS[G.s.job.id].name}]
		for i in today(): var q: Array = A[i]; it.append({t = (q[0] as String).to_upper(), right = G.gbp(q[2] * q[3]), sub = "%s. %d hours. %s" % [q[1], q[2], DB.SKILLS[q[4]][0]], off = did})
		var j := await UI.menu("Shiftwork", it, {hue = Color("c9793c"), sub = "You've done one today. More tomorrow" if did else "One a day. Paid tonight, straight to the bank"}); if j < 0: return
		if j == 0: await a.jobs("Jobs going"); continue
		await cover(a.w, today()[j - 1])
static func cover(w: World, i: int) -> void:
	var q: Array = A[i]; var h := G.h()
	if h < 6.0 or h + q[2] > 23.0: await UI.note("Not now", "They want somebody between six in the morning and eleven at night."); return
	if float(G.s.needs.energy) < 15.0: await UI.note("Dead on your feet", "You'd be no use to anybody. Sleep first."); return
	var J: Dictionary = G.s.job
	if J.id != "" and int(J.worked) != int(G.s.day) and G.weekday() < 5:
		var c: Dictionary = DB.CAREERS[J.id]
		if h < c.start + c.hours - 1.5 and h + q[2] + .5 > c.start and not await UI.yes("You've got work", "Your own shift starts at %d:00. This would run into it." % c.start, "DO IT ANYWAY", "LEAVE IT", UI.CORAL): return
	G.s.flags.agency = int(G.s.day); await UI.splash(q[0], q[1], Color("c9793c"), 1.2); var sc := await Mini.play((q[5] as String).get_slice(":", 0), {title = q[0], who = (q[5] as String).get_slice(":", 1) if ":" in q[5] else "", level = mini(4, int(G.lvl(q[4]) / 20.0)), slack = Job.knack(q[4])})
	await UI.pass_time(q[0], q[2] * 60 + 30, {energy = -6.0, fun = -3.0, social = 2.0}); var pay := snappedf(q[2] * q[3] * (.9 + sc * .25), .01); G.earn(pay, false, true); G.add_xp(q[4], 35 + sc * 60); Outfit.soil(9.0)
	await UI.report("Shift done", [["Hours", "%d" % q[2]], ["Pay (into bank)", pay], ["Quality", "%d%%" % int(sc * 100)]], Color("c9793c"), q[6])
