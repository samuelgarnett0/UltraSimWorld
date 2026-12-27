class_name Feats
extends RefCounted
## Outfits nobody can buy. Each is given for something he has done, hangs in the wardrobe at home, and does him a small favour for as long as he has it on.
## id, name, how it is earned, what it does while worn, when (an expression on G), what it is made of. The jacket is the part that cannot be bought and the part that does the favour.
const LIST := [
	["gold", "High Roller", "Hit a jackpot on any machine", "The reels are kinder to you", "s.flags.has('jackpot')", {jacket = 15, trim = 6, tee = 1, trousers = 4, trainers = 8, bag = 1}],
	["shift", "Employee of the Month", "Work 20 shifts", "10% more in every pay packet", "s.stats.shifts >= 20", {jacket = 16, trim = 1, tee = 0, trousers = 1, trainers = 1, bag = 1}],
	["scholar", "First Class", "Pass your first qualification", "You learn 15% faster at any desk", "s.quals.size() >= 1", {jacket = 17, trim = 2, tee = 0, trousers = 2, trainers = 6, bag = 3}],
	["champ", "Bay Champion", "Win 10 fights", "Knocks hurt 15% less", "s.stats.fights >= 10", {jacket = 18, trim = 6, tee = 1, trousers = 4, trainers = 5, bag = 1}],
	["ghost", "Soft Shoes", "Get away with 10 burglaries", "You make a fifth less noise indoors", "s.stats.burgles >= 10", {jacket = 19, trim = 7, tee = 1, trousers = 4, trainers = 4, bag = 1}],
	["dealer", "Night Market", "Make 25 deals", "Your customers pay 10% more", "s.stats.deals >= 25", {jacket = 20, trim = 3, tee = 1, trousers = 8, trainers = 1, bag = 1}],
	["friend", "Everybody's Mate", "Get close to five people in town", "People warm to you 15% faster", "friends_close() >= 5", {jacket = 21, trim = 6, tee = 5, trousers = 3, trainers = 6, bag = 3}],
	["owner", "Landed Gentry", "Own three homes", "Tenants pay 10% more", "s.props.size() >= 3", {jacket = 22, trim = 6, tee = 0, trousers = 7, trainers = 6, bag = 3}],
	["rich", "Six Figures", "Earn £100,000 altogether", "5% off everything with a price on it", "s.stats.earned >= 100000", {jacket = 23, trim = 1, tee = 0, trousers = 8, trainers = 1, bag = 1}],
	["runner", "Ten Miles", "Reach fitness 40", "You tire more slowly", "lvl('fitness') >= 40", {jacket = 24, trim = 4, tee = 0, trousers = 1, trainers = 2, bag = 1}],
	["cards", "Full Binder", "Own 40 different cards", "More rares in every pack", "cards_owned() >= 40", {jacket = 25, trim = 0, tee = 8, trousers = 0, trainers = 3, bag = 2}],
	["away", "Well Travelled", "Visit six towns", "A fifth off taxis", "s.been.size() >= 6", {jacket = 26, trim = 1, tee = 2, trousers = 2, trainers = 7, bag = 4}],
	["served", "Time Served", "Serve a sentence", "The police lose interest sooner", "s.stats.days_inside >= 1", {jacket = 27, trim = 7, tee = 3, trousers = 0, trainers = 0, bag = 1}],
	["chef", "Sunday Best", "Reach cooking 30", "You get hungry more slowly", "lvl('cooking') >= 30", {jacket = 28, trim = 5, tee = 4, trousers = 4, trainers = 1, bag = 1}]]
static func got(id: String) -> bool: return (G.s.get("feats", []) as Array).has(id)
## Is he wearing it, and is it his?
static func on(id: String) -> bool:
	if not got(id): return false
	var j := int(G.s.look.get("fit", {}).get("jacket", 0))
	if j < 15: return false
	for f in LIST: if f[0] == id: return int(f[5].jacket) == j
	return false
static func with(id: String, k: float) -> float: return k if on(id) else 1.0 ## a multiplier that only counts while it is on
static func check() -> void:
	for f in LIST:
		if got(f[0]): continue
		var e := Expression.new()
		if e.parse(f[4]) != OK: continue
		var yes = e.execute([], G)
		if not (yes is bool and yes): continue
		if not G.s.has("feats"): G.s.feats = []
		if not G.s.has("own"): G.s.own = []
		G.s.feats.append(f[0])
		for k in f[5]: var id := "%s%d" % [k, int(f[5][k])]; if not G.s.own.has(id): G.s.own.append(id)
		G.say("NEW OUTFIT: %s. It's in your wardrobe" % str(f[1]).to_upper(), Color("ffd23f")); Au.play("goal")
