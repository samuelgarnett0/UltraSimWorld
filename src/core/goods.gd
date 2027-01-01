class_name Goods
extends RefCounted
## Things that weren't his, and who will take them. Ordinary goods go over a proper counter for clean money, if they aren't on the police list yet.
## Locked phones, drugs and dirty notes only go to somebody who doesn't ask.
static func name_of(k: String) -> String: return DB.LOOT[k][0]
static func locked(k: String) -> bool: return k == "phone"
static func take(k: String, n := 1) -> void:
	G.s.loot[k] = int(G.s.loot.get(k, 0)) + n; var d: Dictionary = G.s.get("loot_day", {}); d[k] = int(G.s.day); G.s.loot_day = d
static func age(k: String) -> int: return int(G.s.day) - int(G.s.get("loot_day", {}).get(k, -9))
static func risk(k: String) -> float: ## the chance the till says no: worse while it's fresh, worse with a pile of them
	var a := age(k); if a >= 5: return 0.0
	return clampf([.34, .26, .16, .09, .04][maxi(a, 0)] + .05 * (int(G.s.loot[k]) - 1) - G.lvl("charisma") * .002, .02, .6)
static func warm(k: String) -> String: var r := risk(k); return "Off the list by now" if r <= 0.0 else ("Might still be on the police list" if r < .14 else "Fresh. Likely on the police list")

## A proper counter. rate = what they pay, loan = will lend against it too
static func counter(w: World, title: String, rate: float, loan: bool, col: Color) -> void:
	while true:
		var it := []; var ids := []; var pl: Array = G.s.get("pledged", [])
		for k in G.s.loot: if G.s.loot[k] > 0: ids.append(k); it.append({t = "%d x %s" % [G.s.loot[k], name_of(k).to_upper()], right = "" if locked(k) else G.gbp(worth(k, rate)), sub = "\"Not with a lock on it.\"" if locked(k) else warm(k), off = locked(k)})
		var a0 := ids.size()
		if loan: for q in pl: it.append({t = "BUY BACK: " + name_of(q[0]).to_upper(), right = G.gbp(q[1] * 1.2), sub = "%d days left on the ticket" % (int(q[2]) - int(G.s.day)), off = not G.can_pay(q[1] * 1.2), col = UI.ACID})
		var fl := not (G.s.flips as Array).is_empty(); if fl: it.append({t = "THINGS YOU BOUGHT TO SELL ON", sub = "%d to show them" % (G.s.flips as Array).size(), col = UI.ACID})
		if it.is_empty(): await UI.note(title, "\"Bring us something with a plug or a sparkle and we'll talk.\"", col); return
		var i := await UI.menu(title, it, {hue = col, sub = "Clean money, paid over the counter. They check serial numbers."}); if i < 0: return
		if i >= a0 + (pl.size() if loan else 0): await Ads.sell(.8); continue
		if i >= a0:
			var q: Array = pl[i - a0]; if G.pay(q[1] * 1.2): pl.erase(q); G.s.loot[q[0]] = int(G.s.loot.get(q[0], 0)) + 1; UI.toast("Yours again.", UI.TEAL)
			continue
		var k: String = ids[i]; var n: int = G.s.loot[k]; var j := 0
		if loan or n > 1:
			var op := [{t = "SELL ONE", right = G.gbp(worth(k, rate) / n)}, {t = "SELL ALL %d" % n, right = G.gbp(worth(k, rate)), off = n < 2}]
			if loan: op.append({t = "BORROW AGAINST ONE", right = G.gbp(worth(k, rate) / n * .7), sub = "Two weeks to buy it back, for a fifth more"})
			j = await UI.menu(name_of(k), op, {hue = col}); if j < 0: continue
		var m := n if j == 1 else 1; var got := worth(k, rate) / n * m
		if randf() < risk(k):
			var c := await UI.talk("COUNTER", [["This serial number's come up, I'm afraid.", "I've got to ask where you got it."], ["Funny. The computer's gone red.", "It never does that. Where's this from?"]].pick_random(), {col = UI.CORAL, choices = ["Leave it and walk out", "\"Bought it online. Check again.\""]})
			G.s.loot[k] = n - m if c != 1 else n
			if c == 1:
				if randf() < .22 + G.lvl("charisma") * .012: UI.toast("\"Must be a typo. Try us another day.\"", UI.TEAL); G.add_xp("charisma", 30)
				else: G.s.loot[k] = n - m; w.report("Handling stolen goods", 1.0, 12.0); UI.toast("They've kept it, and they're on the phone.", UI.CORAL)
			else: UI.toast("You leave it on the counter.", UI.MUTE)
			_tidy(k); return
		G.s.loot[k] = n - m; _tidy(k)
		if j == 2: got *= .7; pl.append([k, got, int(G.s.day) + 14]); G.s.pledged = pl; G.earn(got); UI.toast("Here's your ticket. Don't lose it.", UI.TEAL)
		else: G.earn(got); G.add_xp("business", 6 + got * .06)
static func _tidy(k: String) -> void: if int(G.s.loot.get(k, 0)) <= 0: G.s.loot.erase(k)
static func worth(k: String, rate: float) -> float: return snappedf(float(DB.LOOT[k][1]) * int(G.s.loot[k]) * rate * Perk.w("bg_fence", 1.1) * Perk.fx("sell", "loot") * (1.0 + G.lvl("charisma") * .002), 1.0)
static func expire() -> void: ## tickets that have run out
	var pl: Array = G.s.get("pledged", []); G.s.pledged = pl.filter(func(q): return int(q[2]) >= int(G.s.day))

## Somebody who doesn't ask: takes anything, pays less, and pays in the wrong sort of money. Changes dirty notes for clean ones too
static func fence(who: String, o: Dictionary, fr: int) -> void:
	var rate := .52 + .03 * fr
	while true:
		var it := []; var ids := []
		for k in G.s.loot: if G.s.loot[k] > 0: ids.append(k); it.append({t = "%d x %s" % [G.s.loot[k], name_of(k).to_upper()], right = G.gbp(worth(k, rate)), sub = "Lock and all" if locked(k) else "No questions"})
		var cap := swap_left(fr); var a := minf(G.s.dirty, cap); it.append({t = "CHANGE DIRTY CASH", right = "%s for %s" % [G.gbp(a), G.gbp(floorf(a * (.70 + .02 * fr)))], sub = "He'll do %s more today" % G.gbp(cap) if cap > 0 else "Not till tomorrow", off = a < 5.0, col = UI.ACID})
		var i := await UI.menu("What have you got?", it, o.merged({sub = "%s pays in dirty cash" % who, anim = "smoke"})); if i < 0: return
		if i == ids.size(): G.s.dirty -= a; G.s.flags.swap_day = int(G.s.day); G.s.flags.swapped = swap_max(fr) - cap + a; var c := floorf(a * (.70 + .02 * fr)); G.earn(c); G.s.stats.laundered += c; continue
		var k: String = ids[i]; var v := worth(k, rate); G.earn(v, true); G.add_xp("dealing", v * .1); G.s.loot.erase(k)
static func swap_max(fr: int) -> float: return 200.0 + 100.0 * fr
static func swap_left(fr: int) -> float: return swap_max(fr) - (float(G.s.flags.get("swapped", 0.0)) if int(G.s.flags.get("swap_day", -1)) == int(G.s.day) else 0.0)

## Getting a lock taken off
static func opened() -> void:
	G.s.loot.phone = int(G.s.loot.phone) - 1; _tidy("phone"); var d := age("phone"); G.s.loot.phone_u = int(G.s.loot.get("phone_u", 0)) + 1; var q: Dictionary = G.s.get("loot_day", {}); q.phone_u = int(G.s.day) - d; G.s.loot_day = q
static func keep() -> void: ## one for himself, if he's still on the brick
	if int(G.s.phone) > 0 or int(G.s.loot.get("phone_u", 0)) <= 0: return
	if await UI.yes("Keep this one?", "It's a proper smartphone with a cracked corner. Better than the brick.", "KEEP IT", "SELL IT LATER"): G.s.loot.phone_u -= 1; _tidy("phone_u"); G.s.phone = 1; G.s.crack = 1; G.s.crack_at = randi() % 1000; Au.play("cloth"); Au.play("good", 1.0, -4); UI.toast("New phone. Somebody else's wallpaper.", UI.TEAL)
