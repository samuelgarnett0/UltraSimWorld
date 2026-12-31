class_name Wares
extends RefCounted
## What everything on sale looks like on the turntable, and what buying it does for you, in a few words.
const M := {"Cricket tea": "cake", "Cheese and pickle sandwich": "sandwich", "Squash": "teago", "Bacon roll": "porkroll", "Orange quarters": "orange", "Pie and peas": "pie", "Guitar in a gig bag": "gigbag", "Two-man tent": "tentbag", "Sleeping bag": "sleepbag", "Power bank": "pbank", "Folding stool": "stoolf", "Crusty white loaf": "loaf", "Cheese straw": "cheesestraw", "Sausage roll": "sausroll", "Belgian bun": "bun", "Cream tea for one": "creamtea", "Celebration cake": "cake", "Running shoes": "trainers", "Smart black shoes": "brogues", "Gel insoles": "insoles", "Tin of polish": "polish", "Resole and heel": "boots",
	"Something for a rainy day": "lp1", "Pasty from the hot box": "pasty", "Machine coffee, large": "coffeego", "Can of Voltage": "energy", "Meal deal, sandwich and crisps": "sandwich", "Garage flowers": "posy", "Road map of the south": "map", "New car air freshener": "airf", "The Portland Wail, first pressing": "lp2", "Bargain bin, five for": "lp5", "Listen at the counter": "headphones", "Shampoo and conditioner": "shampoo", "Pot of matt clay": "clay", "Head massage": "comb", "Bag of marbles": "marbles", "Kite": "kite", "Tin robot, boxed": "robotb", "Stuffed gull": "gull", "Chess set": "chess", "Box of odds and ends": "odds",
	"Margherita": "pizza", "The Harbourmaster": "pizza2", "Garlic bread": "garlicb", "Slice to go": "pslice", "Spaghetti": "spagb", "Tiramisu": "tiramisu", "Reading glasses": "glasses", "Driving sunglasses": "shades", "Cleaning cloth and spray": "spray", "Stick of Weymouth rock": "rock", "Quarter of pear drops": "drops", "Clotted cream fudge": "fudge", "Aniseed balls": "aniseed", "Ribboned gift box": "giftbox", "Giant lolly": "lolly",
	"Small bunch, seasonal": "posy", "A dozen red roses": "roses", "Buttonhole": "buttonhole", "Winter wetsuit": "wetsuit", "Beach towel": "towel", "Board wax": "wax", "Waterproof poncho": "poncho", "Sausages, a pound": "sausages", "Sunday joint": "joint", "Meat box for the week": "meatbox", "Hot pork roll": "porkroll", "Scotch egg": "scotch", "Plasters and antiseptic": "plasters", "Painkillers": "pills", "Bandage and support": "bandage", "Vitamins": "vitamins", "Toothpaste, soap, deodorant": "toiletries", "Sleep tablets, herbal": "sleept",
	"One scoop": "scoop1", "Two scoops and a flake": "scoop2", "Sea-salt caramel tub": "tub", "Knickerbocker glory": "sundae", "Affogato": "affogato", "Lamb, the chef's way": "curry1", "Chicken bhuna and rice": "curry2", "Vegetable thali": "thali", "Vindaloo": "curry3", "Onion bhajis": "bhaji", "Mango lassi": "lassi", "Takeaway for tomorrow": "takeaway",
	"The Law and You": "book1", "Coding for the Curious": "book2", "Books That Balance": "book3", "First Aid at Sea": "book4", "Fix It Yourself": "book5", "How to Listen": "book6", "A thick crime novel": "book7", "Harbour, small, with boat": "paint1", "Harbour, large, no boat": "paint2", "Postcard of a painting": "postcard", "Fishing rod and reel": "rodreel", "Crab line and bucket": "crabline", "Coil of rope": "rope", "Oilskin jacket": "jacket", "Tide table": "tide", "Storm lantern": "lantern",
	"Pint of Drowned Rat": "pint", "Half of local cider": "half", "Smoked mackerel and toast": "mackerel", "Kipper pie": "pie", "Bowl of chips": "chipbowl", "Ginger beer": "gbeer", "Apple": "apple", "Punnet of strawberries": "strawb", "Veg box": "vegbox", "Bag of oranges": "orange", "Fruit basket": "fruitb", "Bag of dog treats": "treats", "Bird seed": "seed", "Large tea": "teago", "Bacon bap": "baconroll", "Flapjack": "flapjack", "Newspaper": "paper"}
const FOOD := {brekkie = "english", egg = "scotch", pop = "cola", meal = "wrap", pasty = "pasty", chips = "chips", kebab = "doner", coffee = "flat", energy = "energy", pint = "pint", fry = "english", vape = "vapem", soup = "soupb", fruit = "apples", cake = "cakeslice", chips_s = "chipss", sausage = "bsausage", fcake = "fishcake", scampi = "scampi", peas = "peas", curry = "currypot", wrap = "wrap", kchips = "cchips", falafel = "falafel", kpop = "cola", teac = "mug", toastie = "toastie", bun = "icedbun", bacon = "baconroll", half = "half", cola = "colag", crisps = "crispsv", pie = "piemash", cans = "cans4", wine = "wine", nuts = "nuts", v_mint = "vapem", v_blue = "vapeb", v_kit = "vapek", v_pop = "cherry", choc = "choc", mints = "mints", ncrisps = "crisps", ntea = "teago"}
const GEAR := {cutters = "fixit", bat = "bat", crowbar = "crowbar", balaclava = "balaclava", knife = "knife", lockpick = "fixit"}
## things that go in the kitchen cupboard rather than straight down the hatch
const PACK := {"Crusty white loaf": {bread = 8}, "Sausages, a pound": {sausages = 5}, "Sunday joint": {joint = 1}, "Meat box for the week": {mince = 2, chicken = 2, sausages = 3, bacon = 4, steak = 1}, "Veg box": {potato = 6, onion = 4, carrot = 5, lettuce = 2, pepper = 2}, "Punnet of strawberries": {strawb = 2}, "Bag of oranges": {orange = 5}}
## on the supermarket shelves but not something you cook with: name, price, model, effects, aisle
const EXTRA := {crisps = ["Bag of crisps", 1.0, "crisps", {h = 9}, "snacks"], nuts = ["Dry roasted nuts", 1.3, "nuts", {h = 11}, "snacks"], choc = ["Bar of chocolate", 1.1, "choc", {h = 10, e = 4}, "snacks"], mints = ["Packet of mints", .8, "mints", {h = 2, y = 2}, "snacks"], fudge = ["Clotted cream fudge", 3.2, "fudge", {h = 10}, "snacks"],
	pop = ["Can of fizzy orange", .9, "pop", {h = 3, e = 4}, "drinks"], energy = ["Energy drink", 1.5, "energy", {e = 16}, "drinks"], cola = ["Can of cola", .9, "cola", {h = 3, e = 5}, "drinks"], gbeer = ["Bottle of ginger beer", 1.4, "gbeer", {h = 4, e = 3}, "drinks"], lager = ["Four cans of lager", 5.2, "cans4", {h = 4, so = 6, e = -4}, "drinks"], red = ["Bottle of red", 7.5, "wine", {h = 3, so = 8, e = -5}, "drinks"],
	pasty = ["Pasty, from the hot cabinet", 2.8, "pasty", {h = 24}, "ready"], sroll = ["Sausage roll", 1.4, "sausroll", {h = 16}, "ready"], wrap = ["Chicken wrap, meal deal", 3.5, "wrap", {h = 30, e = 4}, "ready"], salad = ["Tub of salad", 2.9, "salad", {h = 20, hp = 5}, "ready"], tcurry = ["Curry for one", 3.4, "currypot", {h = 38}, "ready"], lemonc = ["Slice of lemon cake", 1.6, "cakeslice", {h = 14}, "bread"], buns = ["Iced bun", 1.1, "icedbun", {h = 14}, "bread"],
	wash = ["Toothpaste, soap, deodorant", 4.5, "toiletries", {y = 30}, "home"], shampoo = ["Shampoo", 3.2, "shampoo", {y = 14}, "home"], plasters = ["Plasters and antiseptic", 3.8, "plasters", {hp = 18}, "home"]}

static func model(nm: String, eff := {}) -> String: return "f:" + str(eff.furn) if eff.has("furn") else M.get(nm, "giftbox")
static func furn(k: String) -> String: return "f:" + k
## The little labels under the name
static func tags(e: Dictionary) -> Array:
	var o := []
	for q in [["h", "food"], ["e", "energy"], ["y", "clean"], ["hp", "health"], ["so", "company"]]: if e.has(q[0]): o.append("%s%d %s" % ["+" if e[q[0]] > 0 else "", int(e[q[0]]), q[1]])
	for k in e.get("xp", {}): o.append("+%d %s" % [int(e.xp[k]), (DB.SKILLS[k][0] as String).to_lower()])
	if e.has("mins"): o.append("%d min" % int(e.mins))
	if e.has("gift"): o.append("a present")
	if e.has("furn"): o.append_array(ftags(e.furn))
	if e.has("flip"): o.append("might be worth more")
	if e.has("flag") or e.has("inv"): o.append("to keep")
	return o
static func ftags(k: String) -> Array:
	var f: Array = DB.FURN[k]; var o := []; var w: String = {energy = "better sleep", study = "better study", cook = "for cooking", hygiene = "washing", gym = "training", safe = "hides cash", wash = "clean clothes at home"}.get(f[4], "")
	if k == "td_new": w = "dries it in an hour"
	if w != "": o.append(w)
	if Haul.big(k): o.append("needs delivering or carrying")
	return o
