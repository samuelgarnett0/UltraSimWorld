extends Node
## Game state, clock, needs, money, skills, law and saving. Everything persistent lives in `s`.

signal toast(text: String, col: Color)
signal xp_gain(skill: String, amt: int, up: bool)
signal money(delta: float, dirty: bool)
signal day_started(report: Dictionary)
signal wanted_change()
signal hour(h: int)

const SAVE := "user://save.json"
const SAVE_V := 4
const MONTHS := ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
const DAYS := ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
var s := {}
var wanted := 0.0       # 0..5 stars
var charges := []       # crimes since last cleared
var running := false    # the clock ticks only while roaming
var town: Town
var world: Node
var settings := {music = .7, sfx = .9, sens = 1.0, quality = 1, shake = true, fps = 40, cool = true, meter = false, pv = 2}
var _last_h := -1

func fresh() -> Dictionary:
	return {v = SAVE_V, streets = 2, xpv = 2, phonev = 1, crack = 0, crack_at = 0, name = "Aethel", look = Look.lead(), origin = "grafter", day = 0, min = 8.0 * 60, cash = 43.17, dirty = 0.0, bank = 0.0, hp = 100.0, stam = 100.0,
		needs = {hunger = 62.0, energy = 74.0, hygiene = 70.0, fun = 70.0, social = 38.0}, xp = {}, quals = [], course = {id = "", done = 0, score = 0.0}, study = 0.0, rivals = [],
		job = {id = "retail", rank = 0, perf = 40.0, worked = -1, missed = 0}, props = {}, home = -1, furn = {}, rent_due = 85.0, biz = {}, stash = {green = 0, pills = 0, powder = 0}, inv = {}, loot = {}, food = 0, beer = 1, snacks = {wash = 1}, feats = [], phone = 0, batt = 100.0, apps = [], ride = {}, known = {}, boxed = {}, flips = [], ads_app = {}, ads_paper = {}, weapon = "",
		record = 0.0, friends = {priya = [0, 0.0, -1], dazza = [0, 0.0, -1], mags = [0, 0.0, -1], vinny = [0, 0.0, -1], okafor = [0, 0.0, -1], tobias = [0, 0.0, -1]}, goals = [], track = "shift1", flags = {}, pos = [0, 0, 0], car = {},
		stats = {shifts = 0, meals = 0, study = 0, picks = 0, burgles = 0, deals = 0, holdups = 0, laundered = 0.0, fights = 0, arrests = 0, earned = 0.0, casino = 0.0, days_inside = 0}, path = "", ledger = [], seen = "", been = {}, trips = {}, town = "weymouth", views = [], outfits = [], hair = Groom.fresh()}

## A new life as him (0) or her (1).
func become(sex: int) -> void: s.look = Look.lead(sex); s.hair = Groom.fresh(sex); Groom.wear(s.look, s.hair); if world and world.player: world.player.dress()
## Who the title screen shows: whoever was being played.
func save_look() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE)) if has_save() else null; var l := Look.lead()
	if d is Dictionary and d.get("look") is Dictionary and int(d.look.get("sex", 0)) == 1: l = Look.lead(1); if d.look.get("fit") is Dictionary: l.fit = d.look.fit; for k in l.fit: l.fit[k] = int(l.fit[k])
	return l
func _ready() -> void:
	s = fresh()
	process_mode = Node.PROCESS_MODE_ALWAYS
	if FileAccess.file_exists("user://settings.json"):
		var d = JSON.parse_string(FileAccess.get_file_as_string("user://settings.json"))
		if d is Dictionary: settings.merge(d, true); settings.quality = clampi(int(settings.quality), 0, 2); settings.fps = int(settings.fps); if not d.has("pv"): settings.fps = Pace.FPS[int(settings.quality)]

func save_settings() -> void:
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(settings))

func say(t: String, c := Color("ffe11a")) -> void: toast.emit(t, c)

# ---------------------------------------------------------------- time
func _process(d: float) -> void:
	Crumbs.tick(d / maxf(Engine.time_scale, .001))
	if running: advance(d, true)

func h() -> float: return s.min / 60.0
func is_night() -> bool: return h() >= 20.5 or h() < 5.5
func clock() -> String: return "%02d:%02d" % [int(s.min / 60) % 24, int(s.min) % 60]
func weekday(day := -1) -> int: return (int(s.day) if day < 0 else day) % 7
func date(day := -1) -> Array: # starts Monday 17 April
	var d := (int(s.day) if day < 0 else day) + 16; var m := 3; var len := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	while d >= len[m]: d -= len[m]; m = (m + 1) % 12
	return [d + 1, MONTHS[m], DAYS[weekday(day)]]

func advance(mins: float, live := false, rest := {}) -> void:
	## Moves the clock and decays needs. `rest` holds per-hour gains that replace the decay.
	var left := mins
	while left > 0.0:
		var st := minf(left, 30.0); left -= st; s.min += st
		var hr := st / 60.0; if s.has("units"): s.units = maxf(0.0, float(s.units) - hr) # a unit an hour
		var rate := {hunger = -4.2, energy = -3.9, hygiene = -2.6, social = -2.2}; Outfit.worn(hr); rate.hygiene *= 1.0 + Outfit.dirt() * .008
		for e: Array in [["belly", ["hunger"]], ["sleep", ["energy"]], ["cheer", ["social"]]]: if s.flags.has("edge_" + e[0]): for k in e[1]: rate[k] *= .75
		rate.hunger *= Feats.with("chef", .85) * Perk.w("ck_slow", .9); rate.energy *= Perk.w("fi_day", .88); for q in rate: rate[q] *= Perk.fx("need", q)
		Groom.pass_(s.hair, st); Bills.passed(hr); Coat.passed(hr)
		for k in rate: s.needs[k] = clampf(s.needs[k] + float(rest.get(k, rate[k])) * hr, 0, 100)
		if s.needs.hunger <= 0.0: s.hp = maxf(5.0, s.hp - 5.0 * Perk.w("me_gut", .5) * hr)
		elif s.hp < 100.0: s.hp = minf(100.0, s.hp + 7.0 * Perk.w("me_mend", 1.5) * Perk.fx("heal") * hr)
		if s.min >= 1440.0: s.min -= 1440.0; _new_day()
	var hh := int(h())
	if hh != _last_h: _last_h = hh; hour.emit(hh); Pro.hour(); check_goals()
	if live and wanted > 0.0 and world and not world.police_near():
		var r: float = .035 * (2.0 if lvl("stealth") >= 45 else 1.0) * (1.6 if wanted <= 1.0 and s.friends.okafor[0] >= 2 else 1.0) * Feats.with("served", 1.3) * Perk.w("sh_gone", 1.25) * Perk.fx("fade") * world.hunt.fade()
		set_wanted(wanted - mins * r)

func _new_day() -> void:
	Goods.expire(); s.bins = {}
	if not Bills.power() and not Bills.homeless(): Pantry.spoil()
	s.day += 1
	if int(s.day) % 3 == 0 and Folk.perk("fisher"): Pantry.give({fish = 1}); say("Fresh fish left on your doorstep")
	Groom.grow(s.hair); Groom.wear(s.look, s.hair)
	var rep := {lines = []}
	var yesterday := weekday(s.day - 1)
	var paid_off := Career.was_off(int(s.day) - 1) if s.job.id != "" and yesterday < 5 and s.job.worked != s.day - 1 else -1.0
	if paid_off >= 0.0: s.bank += paid_off; rep.lines.append(["Holiday pay", paid_off])
	elif s.job.id != "" and yesterday < 5 and s.job.worked != s.day - 1 and s.day > 1:
		s.job.missed += 1; s.job.perf = maxf(0, s.job.perf - 12)
		rep.lines.append(["Missed your shift at %s" % DB.CAREERS[s.job.id].name, 0.0])
		if s.job.missed >= 3: rep.lines.append(["SACKED from %s" % DB.CAREERS[s.job.id].name, 0.0]); s.job = {id = "", rank = 0, perf = 0.0, worked = -1, missed = 0}
	for k in s.biz:
		var r := biz_day(k); rep.lines.append([Trades.deal(k).get("name", k), r.profit]); s.bank += r.profit
		if r.clean > 0: rep.lines.append(["Laundered through " + Trades.deal(k).get("name", k), r.clean]); s.bank += r.clean; s.dirty -= r.clean; s.stats.laundered += r.clean
	Side.day(rep); Outwork.day(); Nosy.day(); Easel.day(rep); League.settle_calls()
	if weekday() == 0: # weekly bills on Monday
		if s.home < 0: Bills.rent(rep)
		Bills.run(rep)
		for id in s.props:
			var p: Dictionary = s.props[id]
			if p.let: var inc: float = snappedf(p.price * .015 * (1.2 if s.friends.tobias[0] >= 4 else 1.0) * Feats.with("owner", 1.1), 1); s.bank += inc; rep.lines.append(["Rent in: " + p.addr, inc])
			if p.mort > 0.0:
				var pay: float = minf(p.mort, snappedf(p.price * .011, 1)); p.mort -= pay * .7; _bill(rep, "Mortgage: " + p.addr, pay)
				if p.mort < 1.0: p.mort = 0.0
			_bill(rep, "Council tax: " + p.addr, snappedf(8.0 + p.price * .0004, 1))
	if s.friends.vinny[0] >= 2 or Perk.on("ga_back"): s.flags.chips = (20 if s.friends.vinny[0] >= 2 else 0) + int(Perk.p("ga_back", 10))
	s.record = maxf(0.0, s.record - (.5 if s.friends.okafor[0] >= 3 else .25))
	for i in s.rivals.size(): s.rivals[i] += randf_range(.5, 4.0) * (1.4 - i * .045)
	check_goals(); day_started.emit(rep); save()

func _bill(rep: Dictionary, name: String, amt: float) -> void:
	rep.lines.append([name, -amt])
	if s.bank >= amt: s.bank -= amt
	elif s.bank + s.cash >= amt: s.cash -= amt - s.bank; s.bank = 0.0
	else: # sinking into debt has teeth
		s.bank -= amt; s.flags.debt = int(s.flags.get("debt", 0)) + 1; rep.lines.append(["OVERDRAWN: pay it off or the bailiffs come", 0.0])
		if s.flags.debt >= 3 and s.props.size() > 0:
			var id = s.props.keys()[-1]; rep.lines.append(["REPOSSESSED: " + s.props[id].addr, 0.0]); s.bank += maxf(0, s.props[id].price * .6 - s.props[id].mort); s.props.erase(id); s.flags.debt = 0
			if str(s.home) == str(id): s.home = -1
	if s.bank >= 0: s.flags.debt = 0

# ---------------------------------------------------------------- money
func earn(a: float, dirty := false, bank := false) -> void:
	if dirty: s.dirty += a
	elif bank: s.bank += a
	else: s.cash += a
	s.stats.earned += maxf(a, 0); money.emit(a, dirty); if a > 0: Au.play("cash")

func can_pay(a: float) -> bool: return s.cash + maxf(0, s.bank) >= a - .001
func pay(a: float) -> bool:
	## Clean money only: pocket first, then card.
	if not can_pay(a): say("You can't afford that.", Color("ff4f5e")); Au.play("no"); return false
	var c := clampf(s.cash, 0.0, a); s.cash -= c; s.bank -= a - c; money.emit(-a, false); Au.play("till")
	if a - c > .004: say(("%s on your card" % gbp(a - c)) if c < .01 else "%s in cash and %s on your card" % [gbp(c), gbp(a - c)], Color("a9dbe3"))
	return true
func fine(a: float) -> void: ## has to be paid, money or no money: what he hasn't got is owed to the bank
	var c := clampf(s.cash, 0.0, a); s.cash -= c; s.bank -= a - c; money.emit(-a, false); Au.play("till"); if s.bank < 0.0: say("You're %s overdrawn." % gbp(-s.bank), Color("ff4f5e"))
func pay_street(a: float) -> bool:
	if s.dirty + s.cash < a: say("Not enough cash on you.", Color("ff4f5e")); Au.play("no"); return false
	var d := minf(s.dirty, a); s.dirty -= d; s.cash -= a - d; money.emit(-a, d > 0); Au.play("till"); return true
func haggle(p: float) -> float: return p * (.95 if Groom.sharp(s.hair, s.day) else (1.05 if Groom.scruff(s.hair) > .5 else 1.0)) * (.90 if lvl("charisma") >= 25 else (.95 if lvl("charisma") >= 10 else 1.0)) * Feats.with("rich", .95) * Perk.w("ch_haggle", .96) * Perk.w("rt_disc", .96) * Perk.fx("buy")
static func gbp(a: float) -> String:
	var neg := a < 0; a = absf(a); var whole := int(a); var t := str(whole); var o := ""
	while t.length() > 3: o = "," + t.right(3) + o; t = t.left(t.length() - 3)
	var p := int(round((a - whole) * 100)); if p >= 100: p = 99
	return ("-£" if neg else "£") + t + o + ("" if a >= 1000 or p == 0 else ".%02d" % p)

# ---------------------------------------------------------------- skills
## Each level asks for more than the last, and from 30 on it climbs much faster. 99 is the top.
const TOP := 99
static func xp_for(l: int) -> float: return 30.0 * pow(l - 1, 1.9) * pow(2.0, maxf(0.0, l - 30) / 20.0)
static func lvl_at(x: float) -> int:
	var a := 1; var b := TOP
	while a < b:
		var m := (a + b + 1) / 2
		if x + .01 >= xp_for(m): a = m
		else: b = m - 1
	return a
func lvl(k: String) -> int: return lvl_at(s.xp.get(k, 0.0))
func xp_part(k: String) -> float: ## how far through this level
	var l := lvl(k); if l >= TOP: return 1.0
	return clampf((s.xp.get(k, 0.0) - xp_for(l)) / (xp_for(l + 1) - xp_for(l)), 0.0, 1.0)
func total_level() -> int:
	var t := 0
	for k in DB.SKILLS: t += lvl(k)
	return t
func mood() -> float:
	var n: Dictionary = s.needs; return clampf((n.hunger + n.energy + n.hygiene * .7 + n.social * .7) / 340.0, 0, 1)
func mood_word() -> String: return ["ROCK BOTTOM", "MISERABLE", "MEH", "ALRIGHT", "BUZZING", "ON TOP"][clampi(int(mood() * 6.0), 0, 5)]
func add_xp(k: String, a: float) -> void:
	var m := lerpf(.6, 1.35, mood())
	if k in ["law", "academics"] and s.friends.priya[0] >= 3: m *= 1.1
	if Folk.PERK_XP.has(k) and Folk.perk(Folk.PERK_XP[k]): m *= 1.1
	if k in ["academics", "tech", "business", "law", "medicine"]: m *= Feats.with("scholar", 1.15) * Perk.w("ac_photo", 1.1)
	m *= Perk.w({music = "mu_learn", singing = "si_learn", comedy = "co_learn", dealing = "de_tip"}.get(k, ""), 1.15); if k == "ball": m *= Perk.w("ba_study", 1.5)
	m *= Perk.fx("xp", k); var b := lvl(k); m *= 1.0 + b * .025; var amt := int(a * m); s.xp[k] = s.xp.get(k, 0.0) + amt; var n := lvl(k)
	xp_gain.emit(k, amt, n > b)

# ---------------------------------------------------------------- crime and punishment
func commit(name: String, sev: float, seen := true) -> void:
	if not seen: return
	sev *= Perk.w("la_minor", .88) * Perk.fx("crime"); charges.append([name, sev]); set_wanted(wanted + sev * .55)
func set_wanted(w: float) -> void:
	var a := stars(); var hot := wanted > 0.0; wanted = clampf(w, 0, 5) if w > .002 else 0.0
	if wanted <= 0.0 and not charges.is_empty() and hot: charges.clear(); say("You lost them.", Color("19d3c5"))
	if stars() != a: wanted_change.emit()
func stars() -> int: return int(ceil(wanted - .001))

func sentence() -> Dictionary:
	## Brutal by design: everything dirty goes, and big sentences cost homes and careers.
	var sev := 0.0; var names := {}
	for c in charges: sev += c[1]; names[c[0]] = names.get(c[0], 0) + 1
	sev = maxf(sev, wanted * .8)
	var cut := 1.0 - minf(.5, lvl("law") * .01); if s.friends.priya[0] >= 5: cut *= .67
	var days := int(round(sev * 7.0 * (1.0 + s.record * .12) * cut)); if sev < 1.5 and s.record < 1.0: days = 0
	var fine := snappedf((60 + sev * 95) * (.5 if s.friends.okafor[0] >= 4 else 1.0), 1)
	return {sev = sev, names = names, days = mini(days, 365), fine = fine}

func jail(v: Dictionary) -> Array:
	var lost := []
	if s.dirty > 0: lost.append(gbp(s.dirty) + " in dirty cash")
	s.dirty = 0.0
	for k in s.stash: if s.stash[k] > 0: lost.append("%d %s" % [s.stash[k], DB.DRUGS[k][0]]); s.stash[k] = 0
	if s.loot.size() > 0: lost.append("your stolen goods"); s.loot = {}
	for g in ["bat", "crowbar", "knife", "pistol", "lockpick", "balaclava"]: if s.inv.has(g): lost.append(DB.GEAR[g][0]); s.inv.erase(g)
	s.weapon = ""; var f: float = v.fine; var c := minf(s.cash, f); s.cash -= c; s.bank -= f - c; lost.append("fined " + gbp(f))
	if v.days > 0 and s.job.id != "": lost.append("your job at " + DB.CAREERS[s.job.id].name); s.job = {id = "", rank = 0, perf = 0.0, worked = -1, missed = 0}
	if v.days >= 20 and s.course.id != "": lost.append("your place at college"); s.course = {id = "", done = 0, score = 0.0}
	if v.days >= 25 and s.stats.laundered > 500:
		if s.biz.size() > 0: var k = s.biz.keys()[-1]; lost.append(Trades.deal(k).get("name", k) + " (proceeds of crime)"); s.biz.erase(k)
		elif s.props.size() > 0:
			var id = s.props.keys()[-1]; lost.append(s.props[id].addr + " (proceeds of crime)"); s.props.erase(id); if str(s.home) == str(id): s.home = -1
	s.record += v.sev; s.stats.arrests += 1; charges.clear(); wanted = 0.0; wanted_change.emit()
	return lost

func serve(days: int) -> void:
	for i in days:
		s.day += 1; s.stats.days_inside += 1
		for k in s.biz: s.bank += biz_day(k).profit * .5
		if weekday() == 0:
			var r := {lines = []}; if s.home < 0: Bills.rent(r)
			for id in s.props: if s.props[id].mort > 0: _bill(r, "", s.props[id].price * .011)
		for j in s.rivals.size(): s.rivals[j] += randf_range(.5, 3.0)
	s.needs = {hunger = 60.0, energy = 70.0, hygiene = 45.0, fun = 70.0, social = 20.0}; s.min = 9 * 60.0

# ---------------------------------------------------------------- property and business
func prop_price(b: Dictionary) -> float: return snappedf(float(s.flags["deal%d" % b.id]) if s.flags.has("deal%d" % b.id) else b.price * (.88 if s.friends.tobias[0] >= 5 else (.95 if s.friends.tobias[0] >= 2 else 1.0)), 10)
func deposit() -> float: return .05 if s.friends.tobias[0] >= 3 else .10
func buy_home(b: Dictionary, mortgage: bool) -> bool:
	var p := prop_price(b); var up := p * deposit() if mortgage else p
	if mortgage and s.bank < -50: say("The lender laughed. Clear your overdraft first.", Color("ff4f5e")); return false
	if mortgage and s.record >= 6: say("Mortgage refused: criminal record.", Color("ff4f5e")); return false
	if not pay(up): return false
	s.props[str(b.id)] = {addr = b.addr, price = p, mort = p - up, let = false, tier = b.tier, kind = b.kind}
	if s.home < 0: s.home = b.id
	check_goals(); save(); return true
func biz_price(k: String) -> float: return float(Trades.deal(k).get("price", 0.0)) * (.85 if k == "club" and s.friends.vinny[0] >= 5 else 1.0) * Perk.w("bu_deal", .92)
func biz_day(k: String) -> Dictionary:
	var d := Trades.deal(k); var b: Dictionary = s.biz[k]
	var want := clampf(1.35 - (b.price - 1.0) * 1.1, .15, 1.6) # dearer prices thin the crowd
	var q: float = .55 + b.staff * .22 + b.upg * .2 + lvl("business") * .006 + (.25 if "deg_bus" in s.quals else 0.0)
	var rev: float = d.base * want * b.price * q * randf_range(.8, 1.2) * (1.25 if weekday(s.day - 1) >= 4 else 1.0) * (1.0 + b.ads * .22) * Perk.w("bu_busy", 1.08)
	var cost: float = d.base * (.18 + b.staff * .14 + b.ads * .10) * Perk.w("bu_supply", .85)
	var clean := 0.0; if b.launder: clean = minf(s.dirty, d.launder * (1.2 if s.friends.vinny[0] >= 4 else 1.0) * Perk.w("bu_books", 1.25))
	b.last = snappedf(rev - cost, .01); b.total = b.get("total", 0.0) + b.last
	return {profit = b.last, clean = snappedf(clean, .01)}

func owns_tier(t: int) -> bool:
	for id in s.props: if s.props[id].tier >= t: return true
	return false

# ---------------------------------------------------------------- study
func college_score() -> float: return s.study + s.quals.size() * 40.0
func ensure_rivals() -> void:
	if s.rivals.is_empty(): for i in DB.RIVALS.size(): s.rivals.append(maxf(4.0, 150.0 - i * 8.0 + randf_range(-5, 5)))
func college_rank() -> int:
	if s.rivals.is_empty(): return 20
	var r := 1; var m := college_score()
	for x in s.rivals: if x > m: r += 1
	return r
func has_degree() -> bool:
	for q in s.quals: if q.begins_with("deg"): return true
	return false

# ---------------------------------------------------------------- friends and goals
func best_friend() -> int:
	var b := 0
	for k in s.friends: b = maxi(b, int(s.friends[k][0]))
	return b
func bond(k: String, pts: float) -> bool:
	var f: Array = s.friends[k]; f[1] += pts * Feats.with("friend", 1.15); f[2] = s.day; s.needs.social = minf(100, s.needs.social + 14)
	return f[0] < 5 and f[1] >= 3.0 + f[0] * 3.0

func friends_close() -> int: # people in town who count him as a friend
	var n := 0; for k in s.known: if float(s.known[k].get("rel", 0)) >= 45.0: n += 1
	for k in s.friends: if int(s.friends[k][0]) >= 3: n += 1
	return n
func cards_owned() -> int: return Cards.kinds_owned()
func check_goals() -> void:
	Feats.check()
	for g in DB.GOALS:
		if g[0] in s.goals: continue
		var e := Expression.new()
		if e.parse(g[6], ["wanted"]) != OK: continue
		var ok = e.execute([wanted], self)
		if ok is bool and ok:
			s.goals.append(g[0]); s.bank += g[5]
			if g[5] > 0: say("GOAL: %s  +%s" % [g[2], gbp(g[5])], Color("19d3c5")); Au.play("goal")
			if s.track == g[0]: _next_track(g[1])
func _next_track(path: String) -> void:
	for pass_n in 2:
		for g in DB.GOALS:
			if not (g[0] in s.goals) and (pass_n == 1 or g[1] == path or (path == "STORY" and g[1] == s.path)): s.track = g[0]; return
	s.track = ""
func goal(id: String) -> Array:
	if id == "shift1" and s.job.id != "": var c := Career.c(); return ["shift1", "STORY", "Clock in", "Work a weekday shift at %s. It starts at %d:00." % [c.name, c.start], c.place, 20, "s.stats.shifts >= 1"]
	if id.begins_with("@"): return Tales.goal(id.substr(1))
	for g in DB.GOALS: if g[0] == id: return g
	return []

# ---------------------------------------------------------------- saves
static func somewhere(p: Vector3) -> bool: return p.is_finite() and p.length() < 6000.0
static func whole(d: Dictionary) -> void: ## a number that went wrong in an old save goes back to what a new life starts with
	var b: Dictionary = G.fresh(); var good := func(v) -> bool: return (v is float or v is int) and is_finite(v)
	for k in b:
		if (b[k] is float or b[k] is int) and d.has(k) and not good.call(d[k]): d[k] = b[k]
		if k in ["needs", "stats"] and d.get(k) is Dictionary: for q in d[k].keys(): if not good.call(d[k][q]): d[k][q] = b[k].get(q, 0.0)
	if not (d.get("pos") is Array and d.pos.size() == 3 and d.pos.all(good) and somewhere(Vector3(d.pos[0], d.pos[1], d.pos[2]))): d.pos = [0, 0, 0]
var _kept := -1
func save() -> void:
	TownMap.store_seen()
	if world and world.player: var p: Vector3 = world.outside_pos(); if somewhere(p): s.pos = [p.x, p.y, p.z]
	s.doors = {}
	if world and world.town: for id in s.props: var bd: Dictionary = world.town.buildings[int(id)]; s.doors[id] = [snappedf(bd.door.x, .1), snappedf(bd.door.z, .1)] # where each home really is, in case the streets are numbered differently one day
	var f := FileAccess.open(SAVE + ".tmp", FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify(s)); f.close()
	if int(s.day) != _kept and FileAccess.file_exists(SAVE): _kept = int(s.day); DirAccess.copy_absolute(SAVE, SAVE + ".old") # one from the day before
	DirAccess.rename_absolute(SAVE + ".tmp", SAVE)
func _renumber(b: Dictionary, doors: Dictionary) -> void: ## homes are found again by where their front doors are
	var props := {}; var furn := {}; var home: int = b.home
	for id in b.furn: if not doors.has(id): furn[id] = b.furn[id]
	for id in doors:
		var at := Vector2(doors[id][0], doors[id][1]); var best := int(id); var bd := 1e9
		for q in world.town.buildings: if q.get("tier", 0) > 0 and q.kind != "flat": var e: float = Vector2(q.door.x, q.door.z).distance_squared_to(at); if e < bd: bd = e; best = q.id
		if b.props.has(id): props[str(best)] = b.props[id]
		if b.furn.has(id): furn[str(best)] = b.furn[id]
		if int(b.home) == int(id): home = best
	b.props = props; b.furn = furn; b.home = home
func has_save() -> bool: return FileAccess.file_exists(SAVE)
func load_save() -> bool:
	if not has_save(): return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not (d is Dictionary) or not d.has("needs"): # half a file: yesterday's is kept beside it
		d = JSON.parse_string(FileAccess.get_file_as_string(SAVE + ".old")) if FileAccess.file_exists(SAVE + ".old") else null
	if not (d is Dictionary) or not d.has("needs"): return false
	whole(d); var b := fresh()
	for k in b: # keep new fields from newer versions
		if d.has(k):
			if b[k] is Dictionary and d[k] is Dictionary and k in ["needs", "stats", "stash", "job", "course", "friends"]: b[k].merge(d[k], true)
			else: b[k] = d[k]
	for k in d: if not b.has(k): b[k] = d[k]
	var fit: Dictionary = d.look.get("fit", {}) if d.get("look") is Dictionary else {}; var sex := int(d.look.get("sex", 0)) if d.get("look") is Dictionary else 0; b.look = Look.lead(sex); if not fit.is_empty(): b.look.fit = fit
	b.hair = Groom.fresh(sex).merged(d.hair, true) if d.get("hair") is Dictionary else Groom.fresh(sex); Groom.wear(b.look, b.hair)
	b.name = "Aethel" # the same name, him or her
	if int(b.get("phonev", 0)) < 1: b.phone = int(Bills.OLD.get(int(b.phone), int(b.phone))) # three more phones went on sale
	b.phonev = 1
	for k in ["day", "home", "food"]: b[k] = int(b[k])
	if b.has("worn"): for k in b.worn.own: b.worn.own[k] = int(b.worn.own[k])
	for k in b.stash: b.stash[k] = int(b.stash[k])
	for k in b.friends: b.friends[k][0] = int(b.friends[k][0]); b.friends[k][2] = int(b.friends[k][2])
	for k in ["rank", "worked", "missed"]: b.job[k] = int(b.job[k])
	b.course.done = int(b.course.done)
	if not d.has("xpv"): # the climb got steeper: everyone keeps the levels they had
		for k in b.xp: var lo: float = pow(maxf(0.0, b.xp[k]) / 30.0, 1.0 / 1.9) + 1.0; var l0 := clampi(int(lo + .00001), 1, TOP); b.xp[k] = lerpf(xp_for(l0), xp_for(mini(l0 + 1, TOP)), clampf(lo - l0, 0.0, .999))
	b.xpv = 2
	for k in [["mechanics", "repair", .6], ["guns", "weapons", .5], ["cycling", "fitness", .4], ["agility", "fitness", .3]]: # skills that came out of older ones
		if not b.xp.has(k[0]) and float(b.xp.get(k[1], 0.0)) > 0.0: b.xp[k[0]] = float(b.xp[k[1]]) * k[2]
	if int(d.get("v", 1)) < 2: # the streets were rebuilt: old front doors no longer exist, so every home is bought back at full price
		for id in b.props: b.bank += maxf(0.0, float(b.props[id].price) - float(b.props[id].mort))
		b.props = {}; b.home = -1; b.furn = {}; b.pos = [0, 0, 0]; b.flags.erase("short"); b.flags.erase("wp"); b.seen = ""
		for k in b.flags.keys(): if str(k).length() > 1 and str(k)[0] == "b" and str(k).substr(1).is_valid_int(): b.flags.erase(k)
	if int(d.get("v", 1)) < 3 and not b.furn.is_empty(): # homes were redrawn: old furniture is refunded and the place comes furnished
		for id in b.furn: for it in b.furn[id]: if DB.FURN.has(it[0]): b.bank += float(DB.FURN[it[0]][1])
		b.furn = {}
	if int(d.get("v", 1)) == 3: # shops were added in between the houses, so the numbers no longer match: homes are bought back at full price, furniture and all
		for id in b.props: b.bank += maxf(0.0, float(b.props[id].price) - float(b.props[id].mort))
		for id in b.furn.keys(): if id != "-2": for it in b.furn[id]: if DB.FURN.has(it[0]): b.bank += float(DB.FURN[it[0]][1])
		for id in b.furn.keys(): if id != "-2": b.furn.erase(id)
		b.props = {}; b.home = -1
	elif d.get("doors") is Dictionary and world and world.town:
		if int(d.get("streets", 1)) < 2: for id in d.doors: var q := Bend.at(Vector3(d.doors[id][0], 0, d.doors[id][1])); d.doors[id] = [q.x, q.z] # saved when the streets were straight
		_renumber(b, d.doors)
	if int(d.get("streets", 1)) < 2 and world and world.town: # everything else that was somewhere is carried round the bends with the town
		if b.pos is Array and b.pos.size() == 3 and Vector3(b.pos[0], 0, b.pos[2]) != Vector3.ZERO and b.pos[2] < Bend.END: var q := Bend.at(Vector3(b.pos[0], 0, b.pos[2])); b.pos = [q.x, Town.height(q.x, q.z) + .1, q.z]
		var wp = b.flags.get("wp"); if wp is Array and wp.size() == 2: var q := Bend.at(Vector3(wp[0], 0, wp[1])); b.flags.wp = [q.x, q.z]
		b.views = []; if b.get("van") is Dictionary and b.van.has("id"): b.van.id = Seaspray.empty(world)
		for k in b.flags.keys(): if str(k).length() > 1 and str(k)[0] == "b" and str(k).substr(1).is_valid_int(): b.flags.erase(k)
	b.streets = 2
	if d.has("food") and int(d.food) > 0 and not d.has("larder"): b.larder = {}; b.larder_from = int(d.food); b.food = 0
	for k in ["larder", "tubs", "snacks", "gifts"]: if b.get(k) is Dictionary: for q in b[k]: b[k][q] = int(b[k][q])
	if b.furn.get("-2") is Array: for it in b.furn["-2"]: if it[0] == "kitchen_s": it[0] = "kitchen_f"
	b.v = SAVE_V
	if b.has("flags") and b.flags.has("onl_held"): Rigs.home_again(b)
	if b.get("van") is Array: b.drops = b.van; b.erase("van") # 0.0.32 kept the food deliveries where the holiday caravan is kept
	s = b; wanted = 0.0; charges.clear()
	if int(s.get("larder_from", 0)) > 0: Pantry.basics(int(s.larder_from)); s.erase("larder_from")
	return true
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED:
		_was = Crumbs.at; Crumbs.away()
		if running: save()
	elif w == NOTIFICATION_APPLICATION_RESUMED and _was != "": Crumbs.drop(_was)
	elif w == NOTIFICATION_WM_CLOSE_REQUEST: Crumbs.bye()
var _was := ""
