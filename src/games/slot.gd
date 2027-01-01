class_name Slot
extends RefCounted
## The works inside every fruit machine: what is on the reels, what it pays, and what else it does. No drawing in here, so it can be run a hundred thousand times to check the odds.
## pays: for 3, 4, 5 (6) in a row, in whole stakes. Every machine says what it gives back over time, and tests hold it to that.
const LINES := [[1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [2, 2, 2, 2, 2], [0, 1, 2, 1, 0], [2, 1, 0, 1, 2], [0, 0, 1, 2, 2], [2, 2, 1, 0, 0], [1, 0, 0, 0, 1], [1, 2, 2, 2, 1], [0, 1, 1, 1, 0], [2, 1, 1, 1, 2], [1, 0, 1, 0, 1], [1, 2, 1, 2, 1], [0, 1, 0, 1, 0], [2, 1, 2, 1, 2], [1, 1, 0, 1, 1], [1, 1, 2, 1, 1], [0, 2, 0, 2, 0], [2, 0, 2, 0, 2], [0, 2, 2, 2, 0]]
const M := {
	mackerel = {name = "REEL MACKEREL", maker = "PIKE & SON", kind = "awp", skin = "mech", stakes = [.1, .2, .5, 1.0], back = .86, feat = "hilo", blurb = "Built in Portland in 1986. Never been serviced, never been wrong.", hue = "b8242f",
		strip = [["cherry", "lemon", "plum", "cherry", "bell", "orange", "cherry", "fish", "lemon", "grape", "plum", "bar", "orange", "seven", "cherry", "melon"], ["lemon", "cherry", "orange", "plum", "cherry", "bar", "lemon", "grape", "bell", "cherry", "fish", "orange", "melon", "plum", "seven", "lemon"], ["orange", "cherry", "plum", "lemon", "grape", "cherry", "bell", "orange", "melon", "lemon", "seven", "plum", "cherry", "fish", "bar", "lemon"]],
		pays = {cherry = 4, lemon = 6, orange = 8, plum = 10, grape = 14, melon = 20, bell = 30, bar = 50, seven = 100, fish = 250}},
	handbag = {name = "NAN'S HANDBAG", maker = "BALDWIN", kind = "awp", skin = "glass", stakes = [.2, .5, 1.0], back = .88, feat = "board", blurb = "Get to the end of the trail and have a rummage.", hue = "a82a6a",
		strip = [["plum", "teacup", "cherry", "slipper", "ball", "lemon", "teeth", "cherry", "moggy", "plum", "teacup", "handbag", "lemon", "slipper", "cherry", "ball"], ["cherry", "ball", "lemon", "teacup", "plum", "moggy", "slipper", "cherry", "teeth", "lemon", "ball", "plum", "handbag", "teacup", "cherry", "slipper"], ["lemon", "slipper", "cherry", "plum", "teeth", "teacup", "ball", "cherry", "handbag", "slipper", "lemon", "moggy", "plum", "teacup", "ball", "cherry"]],
		pays = {cherry = 2, lemon = 4, plum = 6, ball = 10, slipper = 14, teacup = 20, teeth = 30, moggy = 60, handbag = 150}},
	rat = {name = "RAT RUN", maker = "KOBO ELECTRONICS", kind = "awp", skin = "dot", stakes = [.1, .2, .5, 1.0], back = .87, feat = "ladder", blurb = "Sixteen colours. All of them loud.", hue = "1f7a5a",
		strip = [["px_dice", "px_bin", "px_cheese", "px_heart", "px_dice", "px_bolt", "px_bin", "px_rat", "px_heart", "px_dice", "px_cheese", "px_bin"], ["px_bin", "px_dice", "px_heart", "px_cheese", "px_bin", "px_rat", "px_dice", "px_bolt", "px_heart", "px_bin", "px_dice", "px_cheese"], ["px_heart", "px_dice", "px_bin", "px_bolt", "px_cheese", "px_dice", "px_heart", "px_bin", "px_rat", "px_cheese", "px_bin", "px_dice"]],
		pays = {px_dice = 4, px_bin = 6, px_heart = 10, px_cheese = 20, px_bolt = 50, px_rat = 120}},
	geezer = {name = "DIAMOND GEEZER", maker = "BALDWIN", kind = "vid", cols = 3, rows = 3, lines = 5, stakes = [.2, .5, 1.0, 2.0, 5.0], back = .94, k = 1.0, hue = "1d4f9c", blurb = "Three reels, five lines, one very big wheel.", wild = "diamond", scat = "bonus", wildx = 2,
		w = {diamond = 2, geezer = 3, seven = 4, bar = 6, bell = 7, horseshoe = 8, clover = 9, cherry = 13, bonus = 5.7}, pays = {diamond = [100], geezer = [25], seven = [12], bar = [6], bell = [4], horseshoe = [3], clover = [2], cherry = [1]}},
	gull = {name = "GULLAGEDDON", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "2f7fb8", blurb = "They came for the chips. Three eggs start the invasion.", wild = "gullboss", scat = "egg",
		w = {gullboss = 3, egg = 4, chipsbag = 4, cone = 5, bucket = 6, parasol = 7, la = 13, lk = 14, lq = 17, lj = 19, lt = 21}, pays = {gullboss = [2, 10, 50], chipsbag = [1.5, 6, 25], cone = [1, 4, 15], bucket = [.8, 3, 10], parasol = [.8, 3, 10], la = [.4, 1.5, 5], lk = [.4, 1.5, 5], lq = [.3, 1, 4], lj = [.3, 1, 4], lt = [.25, .8, 3]}, frees = {3: 8, 4: 12, 5: 20}},
	trawl = {name = "NIGHT TRAWL", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .5, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "1c4a6a", blurb = "The fish have prices on. The skipper has a net.", wild = "skipper", scat = "boat",
		w = {skipper = 2, boat = 3, whopper = 2, fish = 5, cod = 7, tiddler = 12, ring = 4, net = 6, la = 12, lk = 13, lq = 16, lj = 18, lt = 20}, pays = {ring = [2, 10, 60], net = [1.5, 7, 35], whopper = [2, 15, 100], fish = [1, 4, 20], cod = [1, 4, 20], tiddler = [.5, 2, 10], la = [.5, 2, 8], lk = [.5, 2, 8], lq = [.4, 1.5, 6], lj = [.4, 1.5, 6], lt = [.4, 1.5, 6]}, frees = {3: 10, 4: 15, 5: 20}, worth = {tiddler = [1, 2, 3], cod = [2, 4, 5], fish = [5, 8, 10, 15], whopper = [25, 50, 100]}},
	temple = {name = "TEMPLE OF THE TIDES", maker = "KOBO ELECTRONICS", kind = "vid", cols = 6, rows = 5, any = true, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "0f6a78", blurb = "Eight of anything, anywhere. Then it all falls down.", scat = "shell", orb = "relic",
		w = {shell = 3, relic = 1, mask = 5, trident = 7, ruby = 9, emerald = 10, sapphire = 11, topaz = 12, lj = 13, lt = 13}, pays = {mask = [8, 20, 40], trident = [2.5, 8, 20], ruby = [1.5, 5, 12], emerald = [1, 3, 10], sapphire = [.8, 1.5, 8], topaz = [.5, 1.2, 6], lj = [.4, 1, 4], lt = [.25, .8, 3]}, frees = {4: 10, 5: 12, 6: 15}},
	smuggler = {name = "SMUGGLERS' RUN", maker = "KOBO ELECTRONICS", kind = "vid", cols = 6, rows = 6, ways = true, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "4a2a5c", blurb = "The reels change size every spin. Up to 46,656 ways ashore.", wild = "lantern", scat = "moon",
		w = {lantern = 2, moon = 2.7, captain = 5, chest = 6, pistol = 7, barrel = 8, map = 8, la = 11, lk = 11, lq = 12, lj = 12, lt = 12}, pays = {captain = [.5, 1, 2.5, 10], chest = [.3, .6, 1.2, 4], pistol = [.2, .4, .8, 2], barrel = [.15, .3, .6, 1.5], map = [.15, .3, .6, 1.5], la = [.1, .2, .3, .8], lk = [.1, .2, .3, .8], lq = [.08, .15, .25, .6], lj = [.08, .15, .25, .6], lt = [.08, .15, .25, .6]}, frees = {3: 14, 4: 18, 5: 22, 6: 28}},
	locker = {name = "DAVY'S LOCKER", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, k = 1.0, hue = "16405c", blurb = "Six chests lock the lid. Fill it for the lot.", wild = "relic", coin = "chest",
		w = {relic = 3, chest = 13, trident = 4, mask = 5, ring = 6, barrel = 7, la = 13, lk = 14, lq = 17, lj = 19, lt = 21}, pays = {relic = [2, 10, 50], trident = [1.2, 5, 20], mask = [1.2, 5, 20], ring = [.8, 3, 12], barrel = [.6, 2.5, 10], la = [.4, 1.5, 5], lk = [.4, 1.5, 5], lq = [.3, 1, 4], lj = [.3, 1, 4], lt = [.25, .8, 3]}, worth = {chest = [1, 1, 1, 2, 2, 3, 4, 5, 8, 10, 15, 25]}, grand = 500},
	noon = {name = "HIGH NOON AT WYKE", maker = "SALT & SIX", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.1, .2, .5, 1.0, 2.0, 5.0], back = .95, hue = "a8421e", blurb = "Every badge carries a number. Two of them don't get on.", wild = "lawstar", scat = "highnoon",
		w = {lawstar = 3, highnoon = 4.7, gunman = 4, cowgirl = 5, moneybag = 6, boot = 7, whisky = 7, la = 13, lk = 14, lq = 16, lj = 18, lt = 20}, pays = {gunman = [1.5, 6, 25], cowgirl = [1.2, 4, 15], moneybag = [1, 3, 10], boot = [.8, 2.5, 8], whisky = [.8, 2.5, 8], la = [.4, 1.2, 4], lk = [.4, 1.2, 4], lq = [.3, .8, 3], lj = [.3, .8, 3], lt = [.2, .6, 2]}, frees = {3: 8, 4: 12, 5: 16}},
	barry = {name = "THE BOOK OF BARRY", maker = "SALT & SIX", kind = "vid", cols = 5, rows = 3, lines = 10, stakes = [.1, .2, .5, 1.0, 2.0, 5.0], back = .95, hue = "8a5a1c", blurb = "Barry found a tomb behind the bowls club. Three books open it.", wild = "book", scat = "book",
		w = {book = 3.8, barry = 4, coffin = 5, idol = 6, scarab = 6, la = 12, lk = 12, lq = 14, lj = 15, lt = 16}, pays = {barry = [6, 40, 200], coffin = [4, 20, 80], idol = [3, 10, 40], scarab = [3, 10, 40], la = [.6, 3, 12], lk = [.6, 3, 12], lq = [.5, 2, 8], lj = [.5, 2, 8], lt = [.5, 2, 8]}, frees = {3: 10, 4: 12, 5: 15}},
	pigs = {name = "BANK HOLIDAY", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .5, 1.0, 2.0, 5.0], back = .95, hue = "2a6a5a", blurb = "Three pigs. Feed them until one goes bang.", wild = "vault", coin = "coin",
		w = {vault = 3, coin = 4, coinr = 1.2, coinb = 1.2, coing = 1.2, goldbar = 5, notes = 6, moneybag = 7, bell = 8, la = 13, lk = 14, lq = 16, lj = 17, lt = 18}, pays = {vault = [2, 10, 50], goldbar = [1.5, 6, 25], notes = [1, 4, 15], moneybag = [.8, 3, 10], bell = [.8, 3, 10], la = [.4, 1.2, 4], lk = [.4, 1.2, 4], lq = [.3, 1, 3], lj = [.3, 1, 3], lt = [.2, .8, 2.5]}, grand = 1000},
	rock = {name = "ROCK SHOP", maker = "KOBO ELECTRONICS", kind = "vid", cols = 7, rows = 7, any = true, group = true, stakes = [.2, .5, 1.0, 2.0, 5.0], back = .95, hue = "b0307a", blurb = "Five or more touching. The sticky patches multiply.", scat = "floss",
		w = {floss = .85, sw_rock = 9, sw_heart = 10, sw_humbug = 11, sw_star = 12, sw_gem = 13, sw_drop = 14, sw_bean = 15}, pays = {sw_rock = [1, 2, 5, 20, 100], sw_heart = [.8, 1.6, 4, 14, 70], sw_humbug = [.6, 1.2, 3, 10, 50], sw_star = [.5, 1, 2.4, 8, 35], sw_gem = [.4, .8, 2, 6, 25], sw_drop = [.3, .7, 1.6, 5, 18], sw_bean = [.25, .6, 1.4, 4, 15]}, frees = {3: 8, 4: 11, 5: 14, 6: 17, 7: 20}},
	marge = {name = "CATCH OF THE DAY", maker = "TIDEWATER GAMING", kind = "vid", cols = 5, rows = 3, lines = 10, stakes = [.1, .2, .5, 1.0, 2.0, 5.0], back = .95, hue = "1f8a9a", blurb = "Marge holds the record. Three pelicans and she'll show you how.", wild = "marge", scat = "pelican",
		w = {marge = 0, pelican = 4.7, whopper = .7, fish = 4, cod = 6, tiddler = 9, rod = 5, tackle = 6, bucket = 7, la = 12, lk = 13, lq = 15, lj = 16, lt = 17}, pays = {marge = [5, 25, 200], rod = [3, 15, 80], tackle = [2, 10, 50], bucket = [1.5, 8, 40], whopper = [2, 10, 60], fish = [1, 5, 20], cod = [1, 5, 20], tiddler = [.8, 3, 12], la = [.5, 2, 8], lk = [.5, 2, 8], lq = [.4, 1.5, 6], lj = [.4, 1.5, 6], lt = [.4, 1.5, 6]}, frees = {3: 10, 4: 13, 5: 18}, worth = {tiddler = [1, 2, 2, 3], cod = [3, 4, 5, 5], fish = [8, 10, 15, 20], whopper = [50, 100, 200, 1000]}},
	orders = {name = "LAST ORDERS", maker = "BALDWIN", kind = "vid", cols = 5, rows = 3, lines = 20, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .94, hue = "7a3a16", blurb = "Three bells and it's a pub crawl. Mind the dog.", wild = "pint", scat = "lastbell",
		w = {pint = 3, lastbell = 4.8, dog = 4, dart = 5, pie = 6, crisps = 7, ball = 7, la = 13, lk = 14, lq = 16, lj = 18, lt = 20}, pays = {pint = [2, 10, 50], dog = [1.5, 6, 25], dart = [1.2, 4, 15], pie = [.8, 3, 10], crisps = [.8, 3, 10], ball = [.8, 3, 10], la = [.4, 1.2, 4], lk = [.4, 1.2, 4], lq = [.3, 1, 3], lj = [.3, 1, 3], lt = [.2, .8, 2.5]}},
	fryup = {name = "THE FULL ENGLISH", maker = "KOBO ELECTRONICS", kind = "vid", cols = 6, rows = 7, ways = true, tray = true, stakes = [.2, .4, 1.0, 2.0, 5.0], back = .95, hue = "c8402c", blurb = "Two to seven deep, and a toast rack on top. Up to 117,649 ways to win.", wild = "sauce", scat = "ding",
		w = {sauce = 0, ding = 5.5, bacon = 7, sausage = 8, friedegg = 9, beans = 10, toast = 11, mushroom = 12, tomato = 12, la = 13, lk = 13, lq = 14, lj = 14}, pays = {bacon = [1, 2, 5, 25], sausage = [.5, 1.2, 2.5, 8], friedegg = [.4, .8, 1.6, 5], beans = [.3, .6, 1.2, 3], toast = [.2, .4, .9, 2], mushroom = [.2, .4, .8, 1.8], tomato = [.15, .3, .7, 1.5], la = [.12, .25, .5, 1.1], lk = [.12, .25, .5, 1.1], lq = [.1, .2, .4, .9], lj = [.1, .2, .4, .9]}, frees = {4: 10, 5: 14, 6: 20}},
	binday = {name = "BIN DAY", maker = "BALDWIN", kind = "vid", cols = 5, rows = 5, ways = true, shape = [3, 4, 5, 4, 3], stakes = [.1, .2, .5, 1.0, 2.0, 5.0], back = .95, hue = "2f8a4a", blurb = "720 ways, till the lorry comes. Then every win makes it taller.", wild = "wheelie", scat = "lorry",
		w = {wheelie = 1.6, lorry = 4, fox = 6, binbag = 7, recyc = 8, fishbone = 9, milk = 10, la = 13, lk = 14, lq = 15, lj = 16, lt = 17}, pays = {fox = [1, 4, 15], binbag = [.7, 2, 7], recyc = [.5, 1.5, 5], fishbone = [.4, 1.2, 4], milk = [.4, 1, 3], la = [.2, .6, 1.8], lk = [.2, .6, 1.8], lq = [.15, .4, 1.2], lj = [.15, .4, 1.2], lt = [.1, .3, 1]}, frees = {3: 8, 4: 12, 5: 18}},
	tins = {name = "TAKE THE TIN", maker = "BALDWIN", kind = "box", stakes = [.5, 1.0, 2.0, 5.0], back = .92, k = 1.0, hue = "8a1c28", blurb = "As seen on Channel Six. Sixteen tins and a man in a hat.", tins = [.01, .02, .05, .05, .1, .1, .1, .2, .2, .25, .3, .4, .5, .75, 1.7, 10.0]}}
## Whose cabinets carry which games
const BRAND := {"TIDEWATER GAMING": ["marge", "pigs", "gull", "trawl", "locker"], "KOBO ELECTRONICS": ["fryup", "rock", "temple", "smuggler", "rat"], "SALT & SIX": ["noon", "barry"], "BALDWIN": ["binday", "orders", "geezer", "handbag", "tins"], "PIKE & SON": ["mackerel"]}
static var tuned := {}
var id := ""; var m := {}; var R := RandomNumberGenerator.new(); var bag := []; var bank := {i = 0.0, o = 0.0}; var stop := [0, 5, 9]; var trail := 0; var base := 0.0; var top := 0.0
func _init(k: String) -> void:
	id = k; m = M[k]; R.randomize(); top = float(m.pays[m.pays.keys()[-1]]) if m.kind == "awp" else 0.0
	if m.kind == "vid":
		for c in m.cols:
			var l := []
			for s in m.w:
				if s == m.get("wild", "") and c == 0 and not id in ["geezer", "barry"]: continue # nothing wild on the first reel
				for i in roundi(m.w[s] * (10 if m.w.values().any(func(v): return v is float) else 1)): l.append(s)
			bag.append(l)
var capx := 0.0 ## the most one go can pay, in stakes. Nought: no limit
func scale() -> float: return tuned.get(id, TUNE.get(id, 1.0) * share())
static var flat := false ## tuning: everything at full size
## Bonuses come round once in 90 to 150 goes. What everything pays is trimmed to suit, so the machine gives back what the plate says.
## A machine that stops at a hundred pounds is less mean on the way there. At 50, 106, 224, 473 and 1000 stakes, then with no limit
const LIFT := {geezer = [1.02, .96, .96, .96, .96, .96], smuggler = [1.21, 1.07, 1.03, 1.01, 1.0, .98], pigs = [1.13, 1.06, 1.03, 0.99, 0.93, 0.93], fryup = [1.23, 1.05, 0.96, 0.9, 0.85, 0.83], gull = [.92, .83, .80, .79, .79, .79], locker = [0.94, 0.7, 0.67, 0.67, 0.67, 0.67], rock = [1.08, 0.98, 0.94, 0.92, 0.91, 0.91], binday = [1.43, 1.18, 1.03, 0.96, 0.92, 0.85], trawl = [1.21, 0.9, 0.72, 0.7, 0.7, 0.7], noon = [1.33, 1.11, 1.04, 1.01, 1.0, 0.99], marge = [1.65, 1.18, 1.01, 0.95, 0.95, 0.95], temple = [1.05, 0.97, 0.93, 0.91, 0.91, 0.91], barry = [1.12, 1.02, 0.99, 0.98, 0.98, 0.98], orders = [1.19, 1.07, 1.02, 1.01, 1.0, 1.0]}
func share() -> float:
	var b: Array = LIFT.get(id, []); if b.is_empty() or flat: return 1.0
	if capx <= 0.0: return b[5]
	var l := log(clampf(capx, 50.0, 1000.0) / 50.0) / log(20.0) * 4.0; var i := mini(int(l), 3); return lerpf(b[i], b[i + 1], l - i)
## How often, on top of what the reels do by themselves, the bonus is simply given
const GIVE := {gull = .0049, trawl = .0046, temple = .0013, locker = .0051, noon = .0026, barry = .0010, rock = .0012, marge = .0007, orders = .0028, fryup = .0052, binday = .0031}
func give(g: Array) -> void:
	if R.randf() >= GIVE.get(id, 0.0): return
	var s: String = m.get("scat", m.get("coin", "")); var need := 6 if id == "locker" else int(m.frees.keys().min()) if m.has("frees") else 3
	var spots := []; for c in g.size(): for r in range(1 if m.has("tray") and not c in [0, 5] else 0, g[c].size()): spots.append([c, r])
	for z in 200:
		if count(g, s) >= need: return
		var q: Array = spots[R.randi() % spots.size()]; if g[q[0]][q[1]] == s or id != "locker" and s in g[q[0]]: continue
		g[q[0]][q[1]] = s
## found by running each one two hundred thousand times (tests: slots)
const TUNE := {fryup = .338, binday = .546, geezer = .895, gull = 2.52, trawl = 2.25, locker = 2.98, temple = .775, smuggler = 2.2, noon = 1.31, barry = 1.52, pigs = 3.0, marge = 4.4, rock = .98, orders = 1.16}

# ------------------------------------------------------------------ video
func draw(c: int, seen := {}) -> String:
	while true:
		var s: String = bag[c][R.randi() % bag[c].size()]
		if s == m.get("scat", "") and seen.get(c, false): continue
		if s == m.get("scat", ""): seen[c] = true
		return s
	return ""
func fresh(free := false) -> Array:
	var g := []; var seen := {}
	for c in m.cols:
		var col := []; var n := deep(c); var last := ""
		for r in n:
			var s: String = last if last != "" and last != m.get("scat", "") and last != m.get("wild", "") and last != m.get("coin", "") and (not m.has("any") and R.randf() < .30 or m.has("group") and R.randf() < .07) else draw(c, seen); if m.has("group") and c > 0 and s != "floss" and R.randf() < .07 and g[c - 1][r] != "floss": s = g[c - 1][r]
			col.append(s); last = s
		if free and id == "trawl" and c > 0 and R.randf() < .075: col[R.randi() % n] = "skipper"
		g.append(col)
	if m.has("tray"): rack(g)
	if not free: give(g)
	return g
var grow := 0 ## Bin Day: how much taller the free spins have made it
func deep(c: int) -> int: ## how many symbols this reel shows this time
	if m.has("shape"): return mini(int(m.shape[c]) + grow, 7)
	if m.has("tray"): return R.randi_range(2, 7) if c in [0, 5] else 1 + R.randi_range(2, 6) # the first of the middle four sits in the toast rack
	return R.randi_range(2, 6) if m.has("ways") else int(m.rows)
func ways(g: Array) -> int:
	var n := 1; for c in g: n *= c.size()
	return n
## Everything that pays on this screen: [{s, n, x: stakes, at: [[c, r]…], line}]
func wins(g: Array, wm := {}) -> Array: ## wm: what each wild multiplies by
	var o := []; var wild: String = m.get("wild", "~"); var k := scale(); if m.has("group"): return groups(g, wm)
	if m.has("any"):
		var at := {}
		for c in g.size(): for r in g[c].size(): var s: String = g[c][r]; if m.pays.has(s): (at.get_or_add(s, []) as Array).append([c, r])
		for s in at: var n: int = at[s].size(); if n >= 8: o.append({s = s, n = n, x = float(m.pays[s][0 if n < 10 else (1 if n < 12 else 2)]) * k, at = at[s], line = -1})
	elif m.has("ways"):
		var done := {}
		for r0 in g[0].size():
			var s: String = g[0][r0]; if done.has(s) or not m.pays.has(s): continue
			done[s] = true; var ways := 1; var at := []; var n := 0
			for c in g.size():
				var hit := []; for r in g[c].size(): if g[c][r] == s or g[c][r] == wild: hit.append([c, r])
				if hit.is_empty(): break
				ways *= hit.size(); at.append_array(hit); n += 1
			if n >= 3: o.append({s = s, n = n, x = float(m.pays[s][n - 3]) * ways * k, at = at, line = -1})
	else:
		for i in m.lines:
			var L: Array = LINES[i]; var s := ""; var n := 0; var at := []; var mult := 1.0; var add := 0
			for c in g.size():
				var q: String = g[c][L[c]]; if q != wild and s == "" and m.pays.has(q): s = q
				if q != wild and q != s: break
				if q == wild and m.has("wildx"): mult *= float(m.wildx)
				if q == wild and not wm.is_empty(): add += int(wm.get(Vector2i(c, L[c]), 0))
				n += 1; at.append([c, L[c]])
			if s == "": s = wild; mult = 1.0
			if add > 1: mult *= add
			if n >= 3 and m.pays.has(s): o.append({s = s, n = n, x = float(m.pays[s][n - 3]) * mult * k, at = at, line = i})
	return o
func count(g: Array, s: String) -> int:
	var n := 0; for c in g: n += c.count(s)
	return n
func worth(s: String) -> float: var l: Array = m.worth[s]; return float(l[R.randi() % l.size()])
## The next screen after the winners go: everything above drops. Says how far each piece fell.
func tumble(g: Array, w: Array) -> Array:
	var gone := {}; for e in w: for q in e.at: gone[Vector2i(q[0], q[1])] = true
	var o := []; var fall := []
	for c in g.size():
		var keep := []; var f := []; for r in g[c].size(): if not gone.has(Vector2i(c, r)): keep.append(g[c][r]); f.append(r)
		var n: int = g[c].size() - keep.size(); var col := []; var fl := []; for i in n: col.append(draw(c, {c: true})); fl.append(n)
		for i in keep.size(): col.append(keep[i]); fl.append(n + i - int(f[i]))
		o.append(col); fall.append(fl)
	return [o, fall]
func orbs(g: Array) -> Array: ## what each orb on the screen is worth
	var o := []; for c in g.size(): for r in g[c].size(): if g[c][r] == m.get("orb", ""): o.append([c, r, [2, 2, 3, 3, 4, 5, 6, 8, 10, 15, 25, 50][mini(R.randi() % 12, R.randi() % 12)]])
	return o
const WHEEL := [10, 15, 20, 50, 10, 25, 15, 100, 10, 20, 40, 15, 10, 250, 20, 30]
func wheel() -> int:
	var w := []; for i in WHEEL.size(): for q in maxi(1, roundi(100.0 / WHEEL[i])): w.append(i)
	return w[R.randi() % w.size()]
## One whole paid go with nobody watching, bonus and all, in stakes
func auto() -> float:
	var x := 0.0; var g := fresh()
	if NEW.has(id): return _auto2(g)
	if m.has("any"): x += _falls(g, 0)[0]
	else: for e in wins(g): x += e.x
	base += x
	if id == "geezer": return x + (WHEEL[wheel()] * wheel_k() if count(g, "bonus") >= 3 else 0.0)
	if id == "locker": return x + (hold_auto(count(g, "chest")) if count(g, "chest") >= 6 else 0.0)
	var n := count(g, m.scat); var left: int = m.frees.get(mini(n, m.frees.keys().max()), 0); var mult := 1; var sk := 0; var stuck := two_nests() if id == "gull" else {}; var tot := 0
	while left > 0 and tot < 200:
		left -= 1; tot += 1; g = fresh(true)
		match id:
			"gull":
				for q in stuck: g[q.x][q.y] = "gullboss"
				for c in g.size(): for r in 3: if g[c][r] == "gullboss": stuck[Vector2i(c, r)] = true
				for e in wins(g): x += e.x
				if count(g, "egg") >= 3: left += 5
			"trawl":
				for e in wins(g): x += e.x
				var s := count(g, "skipper"); if s > 0: for c in g: for q in c: if m.worth.has(q): x += worth(q) * s * mult * fish_k()
				var b := sk / 4; sk += s; if sk / 4 > b and sk / 4 <= 3: left += 10; mult = [1, 2, 3, 10][sk / 4]
			"smuggler":
				var ws := wins(g); for e in ws: x += e.x * mult
				if not ws.is_empty(): mult += 1
				if count(g, "moon") >= 3: left += 4
			"temple": var f := _falls(g, mult - 1); x += f[0]; mult = int(f[1]) + 1; if count(g, "shell") >= 3: left += 5
	return x
func two_nests() -> Dictionary: ## two gulls are already sat there when it starts
	var o := {}; while o.size() < 2: o[Vector2i(R.randi_range(1, 4), R.randi() % 3)] = true
	return o
func fish_k() -> float: return .060 * share()
func wheel_k() -> float: return 1.0
func _falls(g: Array, carry: int) -> Array: # drop after drop until nothing pays; the orbs add up and multiply the lot
	var x := 0.0; var o := orbs(g); var add := 0
	while true:
		var w := wins(g); if w.is_empty(): break
		for e in w: x += e.x
		var t := tumble(g, w); var old := count(g, "relic"); g = t[0]; var nw := orbs(g); if nw.size() > old: o.append_array(nw.slice(old))
	if x > 0.0: for q in o: add += int(q[2])
	return [x * maxi(1, add + (carry if add > 0 else 0)), carry + add]
func hold_auto(n: int) -> float:
	var x := 0.0; for i in n: x += worth("chest") * chest_k()
	var left := 3; while left > 0 and n < 15:
		left -= 1; var got := 0; for i in 15 - n: if R.randf() < .055: got += 1; x += worth("chest") * chest_k()
		if got > 0: n += got; left = 3
	return x + (float(m.grand) if n >= 15 else 0.0)
func chest_k() -> float: return 2.0 * share()
func retune(target: float, spins := 60000) -> float: ## try it out and say what the pays should be multiplied by
	tuned[id] = 1.0; var x := 0.0; for i in spins: x += auto() if capx <= 0.0 else minf(capx, auto())
	return x / spins

# ------------------------------------------------------------------ the second lot
const NEW := {fryup = 1, binday = 1, noon = 1, barry = 1, pigs = 1, rock = 1, marge = 1, orders = 1}
# The Full English: a rack across the top that slides, domes that all lift on the same thing, and a multiplier that never goes cold
func slice(c: int) -> String: return "sauce" if R.randf() < .07 else draw(c, {c: true})
func rack(g: Array) -> void:
	for c in range(1, 5): g[c][0] = slice(c)
	if R.randf() < .16: for c in 6: for r in range(0 if c in [0, 5] else 1, g[c].size()): if g[c][r] != "ding" and R.randf() < .20: g[c][r] = "cloche"
func lift(g: Array) -> String: ## every dome comes off, and it's the same breakfast under all of them
	if count(g, "cloche") == 0: return ""
	var s := draw(0, {0: true}); for c in g: for r in c.size(): if c[r] == "cloche": c[r] = s
	return s
func clear_plates(g: Array, w: Array) -> Array: ## the winners go. The reels drop; the rack slides along from the right
	var gone := {}; for e in w: for q in e.at: gone[Vector2i(q[0], q[1])] = true
	var o := []; var fall := []; var row := []; var from := []
	for c in range(1, 5):
		if not gone.has(Vector2i(c, 0)): row.append(g[c][0]); from.append(c)
	for i in 4 - row.size(): row.append(slice(1 + row.size())); from.append(5 + i)
	for c in g.size():
		var top_ := 0 if c in [0, 5] else 1; var keep := []; var f := []; for r in range(top_, g[c].size()): if not gone.has(Vector2i(c, r)): keep.append(g[c][r]); f.append(r - top_)
		var n: int = g[c].size() - top_ - keep.size(); var col := [] if top_ == 0 else [row[c - 1]]; var fl := [] if top_ == 0 else [from[c - 1] - c]
		for i in n: col.append(draw(c, {c: true})); fl.append(n)
		for i in keep.size(): col.append(keep[i]); fl.append(n + i - int(f[i]))
		o.append(col); fall.append(fl)
	return [o, fall]
func _plates(g: Array, mult: int, hot: bool) -> Array: # plate after plate until nothing pays: [stakes, what the multiplier got to]
	var x := 0.0; lift(g)
	while true:
		var ws := wins(g); if ws.is_empty(): return [x, mult]
		for e in ws: x += e.x * mult
		if hot: mult += 1
		g = clear_plates(g, ws)[0]
	return [x, mult]
# Bin Day: a wheelie bin fills whatever reel it lands on
func bins(g: Array) -> Array: ## which reels
	var o := []; for c in g.size(): if g[c].has("wheelie"): o.append(c); g[c].fill("wheelie")
	return o
func _auto2(g: Array) -> float:
	var x := 0.0; var n := count(g, m.get("scat", "~")); var tot := 0
	match id:
		"fryup":
			x += _plates(g, 1, false)[0]; base += x; if n < 4: return x
			var left: int = m.frees[mini(n, 6)]; var mu := 1
			while left > 0 and tot < 200:
				left -= 1; tot += 1; g = fresh(true); n = count(g, "ding"); if n >= 3: left += 5 if n == 3 else 10
				var q := _plates(g, mu, true); x += q[0]; mu = q[1]
		"binday":
			bins(g); for e in wins(g): x += e.x
			base += x; if n < 3: return x
			var left: int = m.frees[mini(n, 5)]; grow = 0
			while left > 0 and tot < 200:
				left -= 1; tot += 1; g = fresh(true); if count(g, "lorry") >= 3: left += 4
				bins(g); var y := 0.0; for e in wins(g): y += e.x
				x += y; if y > 0.0: grow = mini(grow + 1, 4)
			grow = 0
		"noon":
			var wm := stars(g); var d := duel(g, wm); if not d.is_empty(): _draw_guns(g, wm, d)
			for e in wins(g, wm): x += e.x
			base += x; if n < 3: return x
			var left: int = m.frees[mini(n, 5)]; var stuck := {}
			while left > 0 and tot < 200:
				left -= 1; tot += 1; g = fresh(true); posse(g, stuck); for e in wins(g, stuck): x += e.x
				if count(g, "highnoon") >= 3: left += 4
		"barry":
			for e in wins(g): x += e.x
			x += books(n); base += x; if n < 3: return x
			var left: int = m.frees[mini(n, 5)]; var sp := chosen()
			while left > 0 and tot < 200:
				left -= 1; tot += 1; g = fresh(true); for e in wins(g): x += e.x
				x += spread(g, sp).get("x", 0.0); n = count(g, "book"); x += books(n); if n >= 3: left += 10
		"pigs":
			for e in wins(g): x += e.x
			base += x; var b := bang(g); if b.is_empty(): return x
			var h := vault_open(g, b); while h.left > 0 and h.at.size() < 15: vault_go(h)
			x += vault_sum(h)
		"rock":
			var sp := {}; x += _melt(g, sp); base += x; if n < 3: return x
			var left: int = m.frees[mini(n, 7)]; sp = sticky()
			while left > 0 and tot < 200:
				left -= 1; tot += 1; g = fresh(true); if count(g, "floss") >= 3: left += 5
				x += _melt(g, sp)
		"marge":
			for e in wins(g): x += e.x
			base += x; if n < 3: return x
			var f := trip(mini(n, 5))
			while f.left > 0 and tot < 200:
				tot += 1; var o := cast_(f); for e in wins(o.g): x += e.x
				x += land(f, o)[0]
		"orders":
			var q := lark(g); if not q.is_empty(): g = q.g
			for e in wins(g): x += e.x
			base += x; if n < 3: return x
			var i := 0; while i < CRAWL.size() - 1 and R.randf() < crawl_p(i): i += 1
			x += CRAWL[i] * crawl_k() * (n - 2)
	return x
# High Noon: badges with numbers on, and now and then two of the regulars settle it in the street
func stars(g: Array) -> Dictionary:
	var o := {}; for c in g.size(): for r in g[c].size(): if g[c][r] == "lawstar": o[Vector2i(c, r)] = [2, 2, 2, 3, 3, 5][R.randi() % 6]
	return o
func duel(_g: Array, wm: Dictionary) -> Dictionary: ## {c: which reel, a, b: what they each bring, w: who's left}
	if wm.is_empty() or R.randf() > .13: return {}
	var l := [2, 3, 5, 5, 8, 10, 15, 25]; var a: int = l[R.randi() % 8]; var b: int = l[R.randi() % 8]; if a == b: b = 50 if R.randf() < .1 else (2 if a > 5 else 10)
	return {c = (wm.keys()[R.randi() % wm.size()] as Vector2i).x, a = a, b = b, w = 0 if R.randf() < .5 else 1}
func _draw_guns(g: Array, wm: Dictionary, d: Dictionary) -> void: # the winner's number goes on the whole reel
	for r in 3: g[d.c][r] = "lawstar"; wm[Vector2i(d.c, r)] = d.b if d.w else d.a
func posse(g: Array, stuck: Dictionary) -> Array: ## badges that land in free spins stay, with their numbers
	var fresh_ := stars(g); var o := []; for v in fresh_: if not stuck.has(v): stuck[v] = fresh_[v]; o.append(v)
	for v in stuck: g[v.x][v.y] = "lawstar"
	return o
# The Book of Barry: one thing is chosen, and it fills any reel it turns up on
func books(n: int) -> float: return [0.0, 0.0, 0.0, 2.0, 20.0, 200.0][mini(n, 5)]
func chosen() -> String: var l := ["barry", "coffin", "idol", "idol", "scarab", "scarab", "la", "la", "lk", "lk", "lq", "lq", "lq", "lj", "lj", "lj", "lt", "lt", "lt"]; return l[R.randi() % l.size()]
func spread(g: Array, sp: String) -> Dictionary: ## {reels, x, at}, or nothing
	var cs := []; for c in g.size(): if g[c].has(sp): cs.append(c)
	if cs.size() < 3: return {}
	var at := []; for c in cs: for r in 3: at.append([c, r])
	return {reels = cs, at = at, x = float(m.pays[sp][cs.size() - 3]) * 10.0 * scale()}
# Bank Holiday: a coloured coin goes in the pig that matches. Sooner or later he can't hold any more
const PIGS := ["coinr", "coinb", "coing"]; const MINIS := {MINI = 10.0, MINOR = 25.0, MAJOR = 100.0}
func bang(g: Array) -> Array: ## which pigs go off
	var o := []; for k: String in PIGS: if R.randf() < count(g, k) * .0186: o.append(k)
	if not o.is_empty(): for k: String in PIGS: if not k in o and R.randf() < .16: o.append(k)
	return o
func coin_worth() -> Array: ## [stakes, what it says on it]
	var q := R.randf(); if q < .0020: return [MINIS.MAJOR, "MAJOR"]
	if q < .014: return [MINIS.MINOR, "MINOR"]
	if q < .050: return [MINIS.MINI, "MINI"]
	return [[.5, .5, 1.0, 1.0, 1.0, 1.5, 2.0, 2.0, 3.0, 5.0][R.randi() % 10] * share(), ""]
func vault_open(g: Array, b: Array) -> Dictionary:
	var at := {}; for c in 5: for r in 3: if (g[c][r] as String).begins_with("coin"): at[Vector2i(c, r)] = coin_worth()
	while at.size() < 5: var v := Vector2i(R.randi() % 5, R.randi() % 3); if not at.has(v): at[v] = coin_worth()
	var life := 4 if "coinb" in b else 3; return {at = at, left = life, life = life, red = "coinr" in b, green = "coing" in b, blue = "coinb" in b}
func vault_go(h: Dictionary) -> Dictionary: ## one respin: {got: where new ones landed, up: which one doubled, all: which one gathered the lot}
	h.left -= 1; var o := {got = [], up = null, all = null}
	for i in 15: var v := Vector2i(i / 3, i % 3); if not h.at.has(v) and R.randf() < .062: o.got.append(v)
	for v in o.got: h.at[v] = coin_worth()
	if o.got.is_empty(): return o
	h.left = h.life; if h.red: var l: Array = h.at.keys().filter(func(q): return h.at[q][1] == "" and float(h.at[q][0]) < 40.0); if not l.is_empty(): o.up = l[R.randi() % l.size()]; h.at[o.up] = [h.at[o.up][0] * 2.0, ""]
	if h.green and R.randf() < .20:
		var v: Vector2i = o.got[0]; var t := 0.0; for q in h.at: if q != v: t += h.at[q][0]
		h.at[v] = [t, "ALL"]; o.all = v
	return o
func vault_sum(h: Dictionary) -> float:
	var t := float(m.grand) if h.at.size() >= 15 else 0.0
	for v in h.at: t += h.at[v][0]
	return t
# Rock Shop: things that touch. Every burst leaves a sticky patch, and patches double each time they go again
func groups(g: Array, spots := {}) -> Array:
	var o := []; var seen := {}; var k := scale(); var n0 := g.size()
	for c in n0: for r in n0:
		var v := Vector2i(c, r); var s: String = g[c][r]; if seen.has(v) or not m.pays.has(s): continue
		var q: Array[Vector2i] = [v]; seen[v] = true; var i := 0
		while i < q.size():
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var u := q[i] + d; if u.x >= 0 and u.y >= 0 and u.x < n0 and u.y < n0 and not seen.has(u) and g[u.x][u.y] == s: seen[u] = true; q.append(u)
			i += 1
		if q.size() < 5: continue
		var mult := 0; var at := []; for u in q: at.append([u.x, u.y]); mult += patch(spots, u)
		var n := q.size(); o.append({s = s, n = n, x = float(m.pays[s][0 if n < 7 else (1 if n < 9 else (2 if n < 12 else (3 if n < 15 else 4)))]) * maxi(1, mult) * k, mult = maxi(1, mult), at = at, line = -1})
	return o
func sticky() -> Dictionary: ## the shop floor was never clean
	var o := {}
	while o.size() < 9: o[Vector2i(R.randi() % 7, R.randi() % 7)] = 2
	return o
static func patch(spots: Dictionary, v: Vector2i) -> int: var n: int = spots.get(v, 0); return 0 if n < 2 else int(pow(2, mini(n - 1, 7)))
static func stick(spots: Dictionary, ws: Array) -> void: for e in ws: for q in e.at: var v := Vector2i(q[0], q[1]); spots[v] = spots.get(v, 0) + 1
func _melt(g: Array, sp: Dictionary) -> float:
	var x := 0.0
	while true:
		var w := groups(g, sp); if w.is_empty(): return x
		for e in w: x += e.x
		stick(sp, w); g = tumble(g, w)[0]
	return x
# Catch of the Day: what she packs before she goes, then every one she lands takes the lot
const TACKLE := ["fish", "marge", "spins", "start", "big"]
const TACKLE_T := {fish = "MORE FISH", marge = "MORE MARGE", spins = "+3 CASTS", start = "2 IN THE BAG", big = "BIGGER FISH"}
func trip(n: int) -> Dictionary:
	var l := TACKLE.duplicate(); var mods := []; for i in 1 + (1 if R.randf() < .4 else 0): mods.append(l.pop_at(R.randi() % l.size()))
	return {left = int(m.frees[n]) + (3 if "spins" in mods else 0), sk = 2 if "start" in mods else 0, up = 1 if "big" in mods else 0, mods = mods}
func cast_(f: Dictionary) -> Dictionary: ## one free spin, and whatever Marge does about it
	f.left -= 1; var g := fresh(true); var ks := ["tiddler", "cod", "fish", "whopper"]; var o := {hook = -1, chum = []}
	for c in 5:
		if R.randf() < (.110 if "marge" in f.mods else .075): g[c][R.randi() % 3] = "marge"
		if "fish" in f.mods and R.randf() < .22: var r := R.randi() % 3; if g[c][r] != "marge": g[c][r] = "tiddler" if R.randf() < .6 else "cod"
		for r in 3: var i := ks.find(g[c][r]); if i >= 0: g[c][r] = ks[mini(3 if i == 3 else 2, i + int(f.up))]
	var nf := 0; for k: String in ks: nf += count(g, k)
	var nm := count(g, "marge")
	if nm == 0 and nf >= 3 and R.randf() < .10: o.hook = R.randi() % 5; o.was = g[o.hook].duplicate(); g[o.hook][R.randi() % 3] = "marge" # she reaches in anyway
	elif nm > 0 and nf == 0 and R.randf() < .5:
		for i in R.randi_range(3, 5): var v := Vector2i(R.randi() % 5, R.randi() % 3); if not g[v.x][v.y] in ["marge", "pelican"]: g[v.x][v.y] = ks[mini(2, int(f.up) + (1 if R.randf() < .3 else 0))]; o.chum.append(v)
	o.g = g; o.vals = {}; for c in 5: for r in 3: if m.worth.has(g[c][r]): o.vals[Vector2i(c, r)] = worth(g[c][r]) * net_k()
	return o
func land(f: Dictionary, o: Dictionary) -> Array: ## [stakes, whether the fish just got bigger]
	var n := count(o.g, "marge"); var x := 0.0; for v in o.vals: x += o.vals[v] * n
	var b: int = f.sk / 4; f.sk += n; var up: bool = f.sk / 4 > b and f.sk / 4 <= 3; if up: f.left += 5; f.up += 1
	return [x, up]
func net_k() -> float: return .108 * share()
# Last Orders: things happen in a pub
const CRAWL := [3, 5, 8, 12, 20, 35, 60, 120, 250, 500]
func crawl_p(i: int) -> float: return [.86, .80, .74, .68, .62, .56, .50, .42, .34][i]
func crawl_k() -> float: return share()
func lark(g: Array) -> Dictionary: ## {k: dog, pour or dart, g: what's left behind, at}
	if R.randf() > .075: return {}
	var o := {k = ["dog", "pour", "dart"][R.randi() % 3], g = g.duplicate(true), at = []}
	match o.k:
		"dog": for i in R.randi_range(4, 7): var v := Vector2i(R.randi_range(1, 4), R.randi() % 3); if g[v.x][v.y] != "lastbell": o.g[v.x][v.y] = "pint"; o.at.append(v)
		"pour": var c := R.randi_range(1, 2); for q in [c, c + 1] if R.randf() < .35 else [c]: for r in 3: if g[q][r] != "lastbell": o.g[q][r] = "pint"; o.at.append(Vector2i(q, r))
		"dart": var to: String = ["dog", "dart", "pie", "crisps"][R.randi() % 4]; o.to = to; for c in 5: for r in 3: if g[c][r] in ["la", "lk", "lq"]: o.g[c][r] = to; o.at.append(Vector2i(c, r))
	return o

# ------------------------------------------------------------------ what the place is allowed to pay
## A hundred pounds in most places, five hundred in an arcade. A casino has no lid, and four pots that never stop growing
static func venue(place: String) -> Dictionary:
	match place:
		"casino": return {jack = 0.0, most = 50.0, more = [10.0, 25.0, 50.0], pots = true}
		"vip": return {jack = 0.0, most = 1000.0, more = [10.0, 25.0, 50.0, 100.0, 250.0, 500.0, 1000.0], pots = true}
		"online": return {jack = 0.0, most = 100.0, more = [10.0, 20.0, 50.0, 100.0], pots = false} # up to a hundred a go, and no lid on what it pays
		"arcade": return {jack = 500.0, most = 2.0, more = [], pots = false}
	return {jack = 100.0, most = 1.0, more = [], pots = false}
const POTS := [{k = "BRASS", col = "d98a4a", from = 10.0, hour = 3.0, lid = 60.0, c = .012}, {k = "SILVER", col = "c8d6e8", from = 100.0, hour = 12.0, lid = 500.0, c = .010}, {k = "GOLD", col = "ffd23c", from = 2500.0, hour = 60.0, lid = 12000.0, c = .008}, {k = "HIGH WATER", col = "4fd6c6", from = 50000.0, hour = 340.0, lid = 0.0, c = .008}]
## what's in the four pots now. Other people are playing too: they feed them, and sometimes they win them. Nobody but him ever wins the big one
static func pots(now: float, old: Dictionary) -> Dictionary: ## now: hours since the start
	var v: Array = old.get("v", [23.0, 260.0, 6400.0, 184000.0]); var t: float = old.get("t", now); var d := maxf(0.0, now - t); var o := []
	for i in 4:
		var p: Dictionary = POTS[i]; var x: float = v[i] + p.hour * d; if p.lid > 0.0 and x > p.lid: x = p.from + fmod(x - p.from, p.lid - p.from)
		o.append(snappedf(x, .01))
	return {v = o, t = now}
func pot_drop(stake: float, v: Array) -> int: ## which pot this go wins, or -1. The dearer the go, the better the chance
	var q := R.randf(); for i in 4: q -= stake * float(POTS[i].c) / float(v[i]); if q < 0.0: return i
	return -1

# ------------------------------------------------------------------ three real reels. These know what they have taken, and lean towards what the plate on the back says
func line() -> Array: return [m.strip[0][stop[0]], m.strip[1][stop[1]], m.strip[2][stop[2]]]
func at(reel: int, off: int) -> String: var s: Array = m.strip[reel]; return s[posmod(stop[reel] + off, s.size())]
func worth_of(k: String) -> int: return roundi(top) if k == m.pays.keys()[-1] else int(m.pays[k]) ## the best one pays the jackpot on the glass, whatever the stake
func pays(l: Array) -> int:
	if l[0] == l[1] and l[1] == l[2]: return worth_of(l[0])
	var f: String = m.pays.keys()[0]; return 1 if l[0] == f and l[1] == f else 0
func mood() -> float: return clampf(1.0 + (m.back * bank.i - bank.o) / maxf(1.0, 60.0 * bank.get("s", .2)), .30, 2.4) ## over one, and it owes somebody
func pull(held: Array, stake: float) -> Dictionary: ## {to: stops, x: stakes won, holds, nudges, trail}
	bank.i += stake; bank.s = stake; var k := mood(); var free := []; for i in 3: if not held[i]: free.append(i)
	var o := {nudges = 0, holds = false, trail = 0}; var want := ""
	if free.size() == 3 and R.randf() < .115 * k:
		var ks: Array = m.pays.keys(); var w := []; for s in ks: w.append(k * (1.0 if m.pays[s] < 40 else k) / pow(worth_of(s), 1.12))
		want = ks[_pick(w)]
	for i in free: var s: Array = m.strip[i]; stop[i] = s.find(want, R.randi() % s.size()) if want != "" else R.randi() % s.size(); if stop[i] < 0: stop[i] = s.find(want)
	if want == "" and free.size() == 3: # not this time, so don't land one by accident either
		var g := 0
		while pays(line()) > 1 and g < 9: stop[2] = (stop[2] + 1) % m.strip[2].size(); g += 1
	var x := pays(line()); o.x = x
	if x == 0:
		var l := line(); var pair: bool = l[0] == l[1] or l[1] == l[2] or l[0] == l[2]
		if free.size() == 3 and R.randf() < (.55 if pair else .10): o.holds = true
		elif R.randf() < .16 * minf(k, 1.4): o.nudges = [1, 1, 2, 2, 3, 4][R.randi() % 6]
	if m.feat == "board" and R.randf() < .5: o.trail = R.randi_range(1, 3)
	return o
func paid(v: float) -> void: bank.o += v
func _pick(w: Array) -> int:
	var t := 0.0; for v in w: t += v
	var q := R.randf() * t; for i in w.size(): q -= w[i]; if q <= 0.0: return i
	return w.size() - 1
func best_nudge(n: int) -> Array: ## the best that can be done with that many, for whoever can see it: [reel, times, pays]
	var b := [-1, 0, 0]
	for i in 3:
		for k in range(1, n + 1): var l := line(); l[i] = at(i, -k); var p := pays(l); if p > b[2]: b = [i, k, p]
	return b
## The rummage board: twelve pockets round the bag. Roll, walk, take it or go again
const BOARD := [["cash", 2], ["nudge", 0], ["cash", 5], ["lose", 0], ["cash", 3], ["x2", 0], ["cash", 10], ["lose", 0], ["cash", 4], ["safe", 0], ["cash", 25], ["lose", 0]]
const LADDER := [1, 2, 4, 8, 15, 30, 60, 120]

# ------------------------------------------------------------------ Take the Tin
func shuffle() -> Array:
	var l: Array = m.tins.duplicate(); for i in range(l.size() - 1, 0, -1): var j := R.randi() % (i + 1); var t = l[i]; l[i] = l[j]; l[j] = t
	return l
func offer(left: Array, round_: int) -> float: # the man in the hat never offers what it's worth. Not at first
	var s := 0.0; for v in left: s += v
	return snappedf(s / left.size() * [.55, .68, .80, .92, 1.0][mini(round_, 4)] * tin_k(), .01)
func tin_k() -> float: return 1.0
