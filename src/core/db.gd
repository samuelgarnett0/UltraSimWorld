class_name DB
extends RefCounted
## Static game data. Mechanics read these tables directly, so the skill guide can never disagree with the game.

const SKILLS := {
	academics = ["Academics", "mind", "19d3c5"], tech = ["Tech", "mind", "3f9bff"], business = ["Business", "mind", "ffe11a"], law = ["Law", "mind", "c9a0ff"], charisma = ["Charisma", "mind", "ff9ecb"], medicine = ["Medicine", "mind", "7bffd0"],
	fitness = ["Fitness", "body", "8fe04a"], strength = ["Strength", "body", "ff8a3c"], cooking = ["Cooking", "body", "ffc04a"], driving = ["Driving", "body", "a9b4ff"], retail = ["Retail", "body", "f7f1e3"], gambling = ["Gambling", "body", "ffd23f"],
	brawling = ["Brawling", "street", "ff4f5e"], weapons = ["Weapons", "street", "ff2f6d"], pickpocket = ["Pickpocketing", "street", "ff7ab0"], burglary = ["Burglary", "street", "9a6bff"], dealing = ["Dealing", "street", "5fd35f"], holdups = ["Hold-ups", "street", "ff3b3b"], stealth = ["Stealth", "street", "7a86c8"]}

const UNLOCKS := {
	academics = [[1, "Library study"], [5, "Resits exam entry"], [15, "A-level exams"], [30, "Degree exams"], [50, "Study sessions take 1h less"]],
	tech = [[1, "Basic computing"], [10, "Junior jobs at Saltwire"], [20, "Freelance gigs on your phone"], [35, "Hacked alarms: +10s on burglaries"], [55, "Senior developer posts"]],
	business = [[1, "Buy a burger van"], [8, "Shops and cafes"], [18, "Vape shop and barbers"], [30, "Nightclub"], [45, "Hotel"]],
	law = [[1, "Know your rights: 1% shorter sentences per level"], [15, "Clerk jobs at Pike & Daughters"], [40, "Solicitor"], [60, "Partner"]],
	charisma = [[1, "Chat to anyone"], [10, "Haggle: 5% better prices"], [25, "Haggle: 10% better prices"], [40, "Talk your way out of 1-star trouble"]],
	medicine = [[1, "Porter at Weymouth General"], [15, "Nurse"], [40, "Doctor"], [65, "Consultant"]],
	fitness = [[1, "Sprint"], [10, "+20% stamina"], [25, "+40% stamina"], [40, "Outrun most coppers"]],
	strength = [[1, "Lift weights"], [10, "+10% melee damage"], [30, "+30% melee damage"], [50, "+50% melee damage"]],
	cooking = [[1, "Beans on toast"], [8, "Spag bol"], [18, "Full English"], [30, "Sunday roast"], [45, "Beef wellington"]],
	driving = [[1, "Drive anything"], [10, "Better grip"], [20, "Hot-wire faster"], [35, "+10% top speed"]],
	retail = [[1, "Cashier"], [8, "Supervisor"], [20, "Assistant manager"], [35, "Store manager"], [55, "Regional manager"]],
	gambling = [[1, "Slots"], [5, "Roulette"], [10, "Blackjack"], [25, "High-roller stakes"]],
	brawling = [[1, "Jab, cross, hook"], [5, "Kick finisher"], [15, "Showtime attack"], [30, "Perfect-dodge counters"]],
	weapons = [[1, "Cricket bat"], [5, "Crowbar"], [12, "Knife"], [25, "Pistol"]],
	pickpocket = [[1, "Loose change"], [8, "Wallets"], [18, "Phones"], [32, "Watches"], [50, "Jewellery"]],
	burglary = [[1, "Terraces and flats"], [12, "Semis"], [25, "Harbour cottages"], [40, "Seafront townhouses"], [60, "Villas"]],
	dealing = [[1, "Green"], [15, "Pills"], [35, "Powder"], [50, "Bulk supplier: 15% off"]],
	holdups = [[1, "Corner shops"], [15, "Chippies and cafes"], [30, "Bookies-style pawn shop"], [50, "Weymouth Savings"]],
	stealth = [[1, "Sneak"], [10, "Quieter footsteps"], [25, "Harder to spot"], [45, "Wanted level drops twice as fast"]]}

const CAREERS := {
	retail = {name = "Fresh & Save Supermarket", place = "costless", skill = "retail", game = "scan", start = 9, hours = 6, ranks = [["Cashier", 10.42, 1, ""], ["Supervisor", 14, 8, ""], ["Assistant Manager", 19, 20, ""], ["Store Manager", 29, 35, ""], ["Regional Manager", 48, 55, "alevel"]]},
	kitchen = {name = "The Salty Plaice", place = "chippy", skill = "cooking", game = "fry", start = 16, hours = 5, ranks = [["Chip Fryer", 11.5, 1, ""], ["Line Cook", 14.5, 10, ""], ["Head Chef", 24, 25, ""], ["Executive Chef", 42, 45, ""]]},
	health = {name = "Weymouth General", place = "hospital", skill = "medicine", game = "triage", start = 8, hours = 7, clean = true, ranks = [["Porter", 12.5, 1, ""], ["Nurse", 20, 15, "gcse"], ["Doctor", 46, 40, "deg_med"], ["Consultant", 88, 65, "deg_med"]]},
	tech = {name = "Saltwire Digital", place = "tech", skill = "tech", game = "memory", start = 9, hours = 7, ranks = [["Junior Developer", 18, 10, "gcse"], ["Developer", 30, 25, "alevel"], ["Senior Developer", 52, 55, "deg_cs"], ["CTO", 98, 75, "deg_cs"]]},
	law = {name = "Pike & Daughters", place = "law", skill = "law", game = "quiz", start = 9, hours = 7, clean = true, ranks = [["Legal Clerk", 17, 15, "alevel"], ["Solicitor", 55, 40, "deg_law"], ["Partner", 115, 60, "deg_law"]]},
	docks = {name = "Weymouth Docks", place = "docks", skill = "strength", game = "lift", start = 6, hours = 6, ranks = [["Dock Labourer", 13.5, 1, ""], ["Crane Operator", 22, 18, ""], ["Harbour Master", 45, 45, ""]]}}

const COURSES := {
	gcse = {name = "Maths & English Resits", fee = 0, need = "", lvl = 1, classes = 4, subj = "academics", blurb = "Prove Mr Hopkins wrong. Opens nursing and junior tech jobs."},
	alevel = {name = "A-Levels", fee = 150, need = "gcse", lvl = 8, classes = 6, subj = "academics", blurb = "The gateway to proper money, and every degree."},
	deg_cs = {name = "BSc Computer Science", fee = 1800, need = "alevel", lvl = 22, classes = 10, subj = "tech", blurb = "Senior posts at Saltwire Digital."},
	deg_law = {name = "LLB Law", fee = 2200, need = "alevel", lvl = 22, classes = 10, subj = "law", blurb = "Become a solicitor. Or your own best defence."},
	deg_med = {name = "Medicine", fee = 2800, need = "alevel", lvl = 26, classes = 12, subj = "medicine", blurb = "Long, brutal, worth it. Doctors never go hungry."},
	deg_bus = {name = "BSc Business", fee = 1600, need = "alevel", lvl = 20, classes = 9, subj = "business", blurb = "Every business you own earns 25% more."}}

const BIZ := {
	van = {name = "Burger Van", place = "clock", price = 2400, lvl = 1, base = 130, launder = 80, blurb = "A fryer, a hatch and the Esplanade at chucking-out time."},
	kebab = {name = "Kebabylon", place = "kebab", price = 9500, lvl = 8, base = 400, launder = 220, blurb = "Nobody remembers visiting. Everybody comes back."},
	cafe = {name = "Bean Machine", place = "cafe", price = 12500, lvl = 8, base = 510, launder = 240, blurb = "Oat milk is eighty pence extra. Pure profit."},
	launderette = {name = "Spin Cycle Launderette", place = "launderette", price = 14000, lvl = 8, base = 430, launder = 700, blurb = "Coins in, coins out. Nobody audits a launderette."},
	barber = {name = "Fade Away Barbers", place = "barber", price = 19000, lvl = 18, base = 640, launder = 600, blurb = "Eleven barbers on one street. How do they all survive?"},
	vape = {name = "Vape Escape", place = "vape", price = 24000, lvl = 18, base = 800, launder = 500, blurb = "Blue Razz Lemonade paid for somebody's Audi."},
	club = {name = "Neon Herring", place = "club", price = 85000, lvl = 30, base = 2700, launder = 1800, blurb = "Sticky floors, loud speakers, enormous margins."},
	hotel = {name = "Grand Pavilion Hotel", place = "lighthouse", price = 240000, lvl = 45, base = 7400, launder = 3000, blurb = "Faded glamour, sea views, two hundred quid a night."}}

const DRUGS := {green = ["Green", 14, 26, 1], pills = ["Pills", 30, 58, 15], powder = ["Powder", 70, 138, 35]} # name, buy, sell, level

const LOOT := {phone = ["Nicked phone", 55], watch = ["Watch", 120], jewels = ["Jewellery", 260], tablet = ["Tablet", 95], console = ["Games console", 140], tv = ["Flat-screen", 180], silver = ["Silverware", 210], art = ["Painting", 640], laptop = ["Laptop", 230], cash = ["Cash", 0]}
const HOUSE_LOOT := [["cash", "phone", "tablet"], ["cash", "phone", "tablet", "tv"], ["console", "tablet", "laptop", "tv"], ["laptop", "silver", "watch", "tv"], ["silver", "jewels", "watch", "art"], ["art", "jewels", "jewels", "watch", "silver"], ["art", "jewels"]]

const FOOD := {meal = ["Meal deal", 3.5, 28, 5, "costless"], pasty = ["Pasty", 2.8, 24, 2, "costless"], shop = ["Weekly shop (5 cooked meals)", 18, 0, 0, "costless"], chips = ["Fish & chips", 8.5, 55, 12, "chippy"], kebab = ["Large doner", 7.5, 60, 10, "kebab"], coffee = ["Flat white", 3.2, 4, 6, "cafe"], brekkie = ["Full English", 7, 50, 12, "cafe"], pint = ["Pint of Old Barnacle", 4.8, 6, 16, "pub"], energy = ["Energy drink", 1.8, 2, 2, "offie"]}
const GEAR := {bat = ["Cricket bat", 24, "hardware", 1, 16], crowbar = ["Crowbar", 18, "hardware", 5, 19], knife = ["Knife", 40, "street", 12, 26], pistol = ["Pistol", 1450, "street", 25, 45], lockpick = ["Lockpick set", 35, "street", 1, 0], balaclava = ["Balaclava", 9, "hardware", 1, 0]}
const COOK := [["Beans on toast", 1, 34, 6], ["Spag bol", 8, 48, 12], ["Full English", 18, 60, 16], ["Sunday roast", 30, 76, 24], ["Beef wellington", 45, 100, 40]]

const FURN := { # name, price, footprint w,d, comfort need, amount
	bed1 = ["Single bed", 90, 1.1, 2.1, "energy", 0], bed2 = ["Double bed", 420, 1.7, 2.1, "energy", 25], bed3 = ["King bed", 1600, 2.1, 2.2, "energy", 60], sofa = ["Two-seat sofa", 260, 1.9, .9, "fun", 10], sofa2 = ["Corner sofa", 1100, 2.6, 1.6, "fun", 25],
	tv1 = ["Old telly", 60, 1.2, .5, "fun", 10], tv2 = ["85-inch telly", 1400, 2.1, .5, "fun", 40], console = ["Arcade cabinet", 900, .9, .9, "fun", 45], desk = ["Desk & laptop", 340, 1.4, .8, "study", 10], shelf = ["Bookshelf", 120, 1.2, .4, "study", 5],
	kitchen = ["Basic kitchen", 200, 2.4, .7, "cook", 0], kitchen2 = ["Chef's kitchen", 2600, 3.4, .7, "cook", 30], shower = ["Shower", 150, 1.0, 1.0, "hygiene", 0], bath = ["Roll-top bath", 1300, 1.7, .9, "hygiene", 40], weights = ["Weights bench", 380, 1.4, 1.6, "gym", 10],
	plant = ["Big plant", 35, .6, .6, "", 2], lamp = ["Floor lamp", 45, .5, .5, "", 2], rug = ["Rug", 70, 2.4, 1.6, "", 3], table = ["Dining table", 210, 1.6, 1.0, "", 4], poster = ["Neon sign", 160, 1.4, .2, "", 6], pool = ["Pool table", 1800, 2.4, 1.4, "fun", 35], safe = ["Floor safe", 800, .7, .7, "safe", 0],
	bed_mat = ["Mattress on the floor", 25, 1, 2, "energy", 0], bed_iron = ["Brass bed & patchwork", 560, 1.6, 2, "energy", 30], bed_four = ["Four-poster bed", 3200, 1.9, 2.1, "energy", 75],
	sofa_tat = ["Sofa off the kerb", 20, 1.8, .9, "fun", 4], sofa_3 = ["Three-seat sofa", 620, 2.2, .9, "fun", 18], sofa_ch = ["Leather chesterfield", 1900, 2.1, .9, "fun", 34], arm = ["Armchair", 180, .9, .9, "", 4], arm_w = ["Wingback chair", 480, .8, .8, "", 8], bean = ["Beanbag", 40, .9, .9, "", 3],
	tv_unit = ["Flat-screen & unit", 480, 1.5, .5, "fun", 22], record = ["Record player", 260, .8, .5, "fun", 16], tank = ["Fish tank", 220, 1, .4, "fun", 12], guitar = ["Acoustic guitar", 150, .5, .5, "fun", 12], piano = ["Upright piano", 1300, 1.6, .9, "fun", 34],
	coffee_c = ["Crate table", 10, 1, .5, "", 1], coffee_w = ["Coffee table", 120, 1.1, .6, "", 3], coffee_g = ["Glass coffee table", 420, 1.2, .7, "", 6], table_s = ["Table for two", 130, 1.7, .9, "", 3], table_l = ["Dining table for six", 1450, 2.3, 2.1, "", 14], island = ["Kitchen island", 1800, 2.1, 1.4, "", 12],
	desk_pc = ["Three-screen setup", 1650, 1.8, 1.4, "study", 30], shelf_cu = ["Cube shelves", 90, 1.5, .4, "study", 4], drawers = ["Chest of drawers", 140, 1, .5, "", 2], drawers_t = ["Drawers, one missing", 15, .7, .5, "", 1], wardrobe = ["Oak wardrobe", 320, 1.3, .6, "", 3], wardrobe_b = ["Mirrored wardrobe", 940, 2.2, .7, "", 8], rail = ["Clothes rail", 30, 1.2, .5, "", 1], sideboard = ["Sideboard", 380, 1.6, .5, "", 5], cabinet_g = ["China cabinet", 650, 1.2, .5, "", 7],
	kitchen_s = ["Kitchenette", 90, 2.3, .7, "cook", 0], kitchen_m = ["Fitted kitchen", 1100, 4.1, .7, "cook", 14], bath_p = ["Bath & shower curtain", 340, 1.7, .8, "hygiene", 14], basin = ["Basin & mirror", 70, .6, .5, "", 1], vanity = ["Twin basins", 880, 1.3, .5, "", 9], toilet = ["Toilet", 90, .5, .7, "", 1], towels = ["Towel rail", 40, .6, .2, "", 1], laundry = ["Laundry basket", 15, .5, .5, "", 1],
	lamp_a = ["Arc lamp", 290, .5, 1.5, "", 6], lamp_n = ["Bedside table & lamp", 65, .5, .5, "", 2], lamp_c = ["Ceiling shade", 18, .5, .5, "", 1], pendant = ["Copper pendant", 120, .5, .5, "", 3], chand = ["Chandelier", 1500, .9, .9, "", 14],
	plant_m = ["Trailing plant", 28, .5, .5, "", 2], plant_x = ["Dead plant", 1, .5, .5, "", 0], plant_s = ["Little plant", 8, .3, .3, "", 1], rug_r = ["Round rug", 55, 2, 2, "", 2], rug_s = ["Sheepskin rug", 180, 1.7, 1.1, "", 5],
	fire_t = ["Gas fire & surround", 240, 1.5, .7, "", 6], fire_s = ["Log burner", 1350, 1.8, .9, "", 14], fire_m = ["Marble fireplace", 3400, 1.8, .8, "", 24], bike_x = ["Exercise bike", 160, .6, 1.1, "gym", 6], shoes = ["Shoe rack", 25, .7, .3, "", 1], dogbed = ["Dog bed", 30, .9, .8, "", 2], boxes = ["Moving boxes", 0, .9, .5, "", 0], heap = ["Clothes on the floor", 0, .7, .5, "", 0], rubbish = ["Bin bag & cans", 0, .8, .7, "", 0]}

const FRIENDS := {
	priya = {name = "Priya Nair", role = "Till 4, future barrister", arc = "JUSTICE", col = "19d3c5", look = {sex = 1, skin = 5, hair = 9, hair_col = 0, eyes = 0, eye_col = 0, top = 11, top_col = 9, top_col2 = 7, legs = 0, legs_col = 1, glasses = 1, makeup = 1, height = .35, detail = 0, brow = 0},
		perk = ["", "Swaps shifts: being late no longer costs you", "Teaches you: +10% Law & Academics XP", "Covers the fire door: Fresh & Save staff discount 25%", "Your barrister: sentences cut by a third"], place = "costless"},
	dazza = {name = "Dazza Pike", role = "Flat 1B, 'import-export'", arc = "DEVIL", col = "5fd35f", look = {sex = 0, skin = 1, hair = 1, hair_col = 5, eyes = 1, eye_col = 3, top = 2, top_col = 1, top_col2 = 6, legs = 1, legs_col = 1, hat = 3, hat_col = 1, beard = 1, detail = 2, height = .6, weight = .2, brow = 3},
		perk = ["Sells you Green", "Better cut: 8% off supply", "Lockpicks at mates' rates", "Tip-offs: undercover police flagged", "Knows a man: pistol for sale"], place = "flat"},
	mags = {name = "Mags Orchard", role = "Head librarian, ex-professor", arc = "HERMIT", col = "c9a0ff", look = {sex = 1, skin = 0, hair = 10, hair_col = 10, eyes = 4, eye_col = 5, top = 6, top_col = 11, legs = 6, legs_col = 14, glasses = 2, makeup = 0, height = .2, weight = .5, detail = 0},
		perk = ["", "Reserved desk: +10% library XP", "Exam technique: one free wrong answer", "Rare books: +20% library XP", "Reference letter: courses half price"], place = "library"},
	vinny = {name = "Vinny Castellane", role = "Floor manager, Gilded Gull", arc = "FORTUNE", col = "ffe11a", look = {sex = 0, skin = 3, hair = 15, hair_col = 0, eyes = 5, eye_col = 1, top = 9, top_col = 10, top_col2 = 1, legs = 4, legs_col = 1, shoes = 3, beard = 4, height = .7, weight = .45, detail = 0},
		perk = ["", "£20 free chips every day", "High-roller stakes unlocked early", "Cleans 20% more at the cage", "Silent partner: club costs 15% less"], place = "casino"},
	okafor = {name = "Sgt. Grace Okafor", role = "Weymouth Police", arc = "TOWER", col = "3f9bff", look = {sex = 1, skin = 8, hair = 10, hair_col = 0, eyes = 3, eye_col = 0, top = 4, top_col = 1, top_col2 = 1, legs = 4, legs_col = 1, shoes = 2, hat = 0, makeup = 0, height = .6, muscle = .6, detail = 0},
		perk = ["", "A quiet word: first star fades faster", "Vouches for you: record fades twice as fast", "Off the books: fines halved", "Turns a blind eye, once a month"], place = "police"},
	tobias = {name = "Tobias Hartley", role = "Hartley & Crumb Estates", arc = "EMPEROR", col = "ff8a3c", look = {sex = 0, skin = 0, hair = 3, hair_col = 6, eyes = 2, eye_col = 4, top = 9, top_col = 4, top_col2 = 7, legs = 4, legs_col = 15, shoes = 3, height = .75, weight = .15, detail = 0},
		perk = ["", "Off-market tips: 5% off homes", "Skips credit checks: 5% deposits", "Better tenants: +20% rent", "Old boys' network: 12% off homes"], place = "estate"}}

const SCENES := { # friend -> rank scenes: [lines], [choice, points, reply]
	priya = [
		[["Four hundred and twelve.", "That's how many times I've said 'do you need a bag' today. I counted. For evidence."], [["Evidence for what?", 3, "The insanity plea, obviously."], ["I'm on six hundred.", 2, "Amateur. Wait, seriously? Bloody hell."]]],
		[["I got into law school, you know. Deferred it twice.", "Mum's not well. And someone has to buy the Wednesday shopping."], [["You'll get there. I'll nag you.", 3, "Christ. I believe you, that's the worst part."], ["Law's a mug's game anyway.", 1, "Says the person who eats pasties in the stockroom."]]],
		[["Caught Trevor docking people's breaks. Forty minutes a week, every week, for years.", "That's theft. In a tie."], [["Let's take him down properly.", 3, "Tribunal claim. Joint. My first case. I feel sick, it's brilliant."], ["I could just hit him.", 2, "Tempting. Tuesday, then. Legal route first."]]],
		[["We won. We actually fucking won. Eleven grand between nine of us.", "I'm going back. September. For real this time."], [["Never doubted it, counsel.", 3, "When you do something catastrophically stupid, call me first. Not Dazza. Me."], ["Drinks are on you.", 2, "One drink. Then you're telling me what YOUR plan is."]]]],
	dazza = [
		[["You're upstairs, yeah? 2B. Heard you crying through the ceiling.", "No judgement. Everyone cries in this building. It's the damp."], [["It was the telly.", 2, "Course it was. Listen, if you need a few quid, I do... logistics."], ["What do you actually do?", 3, "Import, export. Mostly just port. Come see me when you're skint."]]],
		[["My old man ran the arcade on the pier. Proper king of the seafront.", "Then the casino turned up. Now he runs his mouth."], [["So you're winning it back?", 3, "Never said that out loud before. But yeah. Yeah, I am."], ["Sounds like an excuse.", 2, "Fuck me, straight in. Fair, though."]]],
		[["Lad from Hope Road got six years last night. Six. He's nineteen.", "I sold him his first bag. That's a thing I get to know, now."], [["You could stop.", 3, "Could I? Say it again tomorrow. Might take."], ["He knew the risks.", 1, "Did he? Did I? Did you?"]]],
		[["If I go down, there's a tin behind the boiler. Give it to me mum.", "Don't count it. You'll count it. Just give her most of it."], [["You're not going down.", 3, "Best liar in the building. Love you for it, you soft git."], ["How much is in the tin?", 2, "HA. There it is. That's why I trust you."]]]],
	mags = [
		[["You've been staring at that page for eleven minutes, dear.", "It's upside down."], [["I left school at sixteen. I'm rusty.", 3, "Rust is only iron that's been left out. Sit. We'll start with fractions."], ["I'm just here for the heating.", 2, "So was Dickens, probably. Stay as long as you like."]]],
		[["I taught at a rather grand university for thirty years.", "Then I told the Vice-Chancellor what he could do with his 'efficiencies'."], [["What did he do?", 3, "Physically impossible, what I suggested. But he did look it up."], ["Do you regret it?", 3, "Every winter. Never in the spring."]]],
		[["The council want to turn us into flats. 'Luxury reading-themed apartments'.", "They're keeping one shelf. For ambience."], [["Over my dead body.", 3, "Let's keep it to a petition for now. But I admire the spirit."], ["Can they do that?", 2, "They can do anything nobody turns up to stop."]]],
		[["Your results came through my old department. They rang to ask who'd been teaching you.", "I said nobody. I said you did it yourself. It was the truest thing I've said in years."], [["You taught me.", 3, "Hush. I've got something in my eye. It's a century of dust."], ["So I'm clever now?", 2, "You always were. Now you've got paperwork."]]]],
	vinny = [
		[["First rule of the Gull: the house doesn't cheat. The house doesn't have to.", "Second rule: tip your dealer."], [["Then why do people play?", 3, "Because for one second, before the ball drops, everybody's rich."], ["I've got a system.", 1, "Ha! I'll have the chef name a sandwich after you."]]],
		[["See that bloke, table two? Sold his van on Monday.", "I've comped his dinner. It's the only decent thing I'm allowed to do."], [["You could bar him.", 3, "...I could, couldn't I. Give me a minute."], ["His choice.", 1, "That's what it says on the leaflet."]]],
		[["Thirty years I've counted other people's money.", "You know what I've got? Good shoes. That's the full list."], [["So open your own place.", 3, "With what? With who? ...Why are you looking at me like that."], ["They are good shoes.", 2, "Italian. Nicked, but Italian."]]],
		[["I'm in. Whatever you're building in this town, I'm in.", "Quietly. My wife thinks I'm at choir."], [["Partners.", 3, "Partners. God help the neighbours."], ["Do you even sing?", 3, "Like a wounded seal. Been going eight years."]]]],
	okafor = [
		[["Not in trouble. Yet. I'm just being visible. It's a policing strategy.", "Mostly it means I get rained on."], [["Quiet town?", 2, "It's never quiet. It's just polite about it."], ["Do you want a brew?", 3, "First person to ask since August. Milk, three sugars, no comment."]]],
		[["Know how many officers cover this town on a Friday night? Four.", "One's Clive. So, three."], [["What's wrong with Clive?", 3, "Clive arrested a mannequin. It went to trial."], ["Good to know...", 1, "I'm going to pretend you didn't say that out loud."]]],
		[["I grew up in Gull Court. Third floor. Lift was broken then and all.", "Half my class are inside. I put two of them there myself."], [["That must be hard.", 3, "You get used to it. That's the hard bit."], ["Someone had to.", 2, "That's what I say. Around four in the morning, mainly."]]],
		[["Everyone in this town gets one second chance from me. One.", "I don't write it down. I just remember."], [["I won't waste it.", 3, "Then we'll never have to talk about it again. Good."], ["Have I used mine?", 2, "Do you feel lucky? That's a joke. I'm allowed one a year."]]]],
	tobias = [
		[["Bijou! Characterful! Deceptively spacious!", "Sorry. Reflex. It's a cupboard. I'm selling a cupboard for nineteen grand."], [["At least you're honest.", 3, "Please don't tell Mr Crumb. He thinks I'm good at this."], ["I'll take it.", 2, "Really? No. Don't. It's got a drain in it."]]],
		[["Father bought me this job. He bought me most things, actually.", "I've never once been hungry. Isn't that awful to say aloud?"], [["Awful would be not noticing.", 3, "Gosh. I'm going to be thinking about that in the bath."], ["Buy me something, then.", 2, "Ha! Lunch? I'd genuinely love to have lunch."]]],
		[["I found the file. Gull Court. The damp reports go back to 1996.", "We own it. My family. We're the landlord."], [["Then fix it, Tobias.", 3, "I... yes. Yes. I think I'm about to have a row with my father."], ["I LIVE there, you prick.", 3, "I know. I know. I'm so sorry. I'm going to do something about it."]]],
		[["Boiler's in. New windows by spring. Father isn't speaking to me.", "Best week of my life. Is that mad?"], [["That's called a spine.", 3, "Is it? It's marvellous. Does it always ache?"], ["The flat's still a shithole.", 2, "But a warm one! I'm putting that in the brochure."]]]]}

const QUIZ := {
	academics = [["7 x 8 = ?", "56", "54", "63"], ["What is 15% of 200?", "30", "20", "35"], ["'Their', 'there' or 'they're': '___ late again.'", "They're", "Their", "There"], ["Square root of 144?", "12", "14", "11"], ["Who wrote 'Macbeth'?", "Shakespeare", "Dickens", "Marlowe"], ["Year of the Battle of Hastings?", "1066", "1166", "1215"], ["If 3x + 4 = 19, x = ?", "5", "6", "4"], ["Which planet is closest to the Sun?", "Mercury", "Venus", "Mars"], ["Chemical symbol for sodium?", "Na", "So", "S"], ["A word that describes a noun?", "Adjective", "Adverb", "Pronoun"], ["Angles in a triangle add up to?", "180 degrees", "360 degrees", "90 degrees"], ["3/4 as a percentage?", "75%", "34%", "70%"], ["Which gas do plants take in to photosynthesise?", "Carbon dioxide", "Oxygen", "Nitrogen"], ["Magna Carta was sealed in?", "1215", "1415", "1066"], ["2 to the power of 6?", "64", "32", "12"], ["Capital of Australia?", "Canberra", "Sydney", "Melbourne"], ["Mean of 4, 8 and 12?", "8", "6", "12"], ["Force = mass x ?", "Acceleration", "Velocity", "Energy"]],
	tech = [["Binary 101 in decimal?", "5", "3", "6"], ["What does CPU stand for?", "Central Processing Unit", "Core Power Unit", "Computer Primary User"], ["Which structure is last in, first out?", "Stack", "Queue", "Array"], ["HTML is used to...", "Structure web pages", "Compile programs", "Query databases"], ["How many bits in a byte?", "8", "4", "16"], ["Binary search needs the data to be...", "Sorted", "Encrypted", "Unique"], ["Which port does HTTPS normally use?", "443", "80", "22"], ["SELECT * FROM users is written in?", "SQL", "CSS", "Python"], ["Git is a tool for...", "Version control", "Image editing", "Web hosting"], ["True AND False = ?", "False", "True", "Neither"]],
	law = [["Which court mostly hears serious criminal trials in England?", "Crown Court", "County Court", "Family Court"], ["How many people sit on a Crown Court jury?", "12", "10", "15"], ["Criminal cases must be proved...", "Beyond reasonable doubt", "On the balance of probabilities", "By majority of police"], ["'Actus reus' means the guilty...", "Act", "Mind", "Party"], ["'Mens rea' means the guilty...", "Mind", "Act", "Verdict"], ["Highest court in the UK?", "Supreme Court", "High Court", "Old Bailey"], ["A contract needs offer, acceptance and...", "Consideration", "Confession", "Compensation"], ["PACE 1984 mainly governs...", "Police powers", "Parking", "Planning"], ["Who usually brings criminal cases in England?", "Crown Prosecution Service", "The victim", "The judge"], ["A tort is a type of...", "Civil wrong", "Criminal offence", "Cake"]],
	medicine = [["Which organ makes insulin?", "Pancreas", "Liver", "Kidney"], ["Roughly normal resting adult heart rate?", "60 to 100 bpm", "20 to 40 bpm", "120 to 160 bpm"], ["Largest organ of the body?", "Skin", "Liver", "Lung"], ["Bone in the thigh?", "Femur", "Tibia", "Humerus"], ["Which cells carry oxygen?", "Red blood cells", "Platelets", "White blood cells"], ["Antibiotics work against...", "Bacteria", "Viruses", "Both equally"], ["Triage means sorting patients by...", "Urgency", "Age", "Arrival time"], ["How many chambers in the human heart?", "4", "2", "3"], ["Scurvy is a lack of vitamin...", "C", "D", "A"], ["Normal body temperature is about...", "37C", "34C", "40C"]],
	business = [["Profit = revenue minus...", "Costs", "Sales", "Assets"], ["VAT stands for?", "Value Added Tax", "Variable Asset Total", "Vendor Account Tax"], ["If price rises, demand usually...", "Falls", "Rises", "Stays the same"], ["A company's debts are its...", "Liabilities", "Assets", "Dividends"], ["USP stands for unique...", "Selling point", "Sales price", "Service plan"], ["Break-even is when revenue equals...", "Total costs", "Gross profit", "Fixed costs"], ["Money paid to shareholders?", "Dividends", "Wages", "Royalties"], ["Cost £4, sell £6. Mark-up?", "50%", "33%", "20%"], ["Cash flow is about...", "Timing of money in and out", "Counting coins", "Share price"]],
	charisma = [["Someone vents about their day. Best first move?", "Listen, then ask a question", "Offer five solutions", "Top their story"], ["An open question usually starts with...", "How or what", "Is or are", "Did"], ["Mirroring means subtly matching someone's...", "Body language", "Outfit", "Star sign"], ["Best way to give criticism?", "Specific and private", "Vague and public", "By group chat"], ["You forgot their name. Do you...", "Own up and ask", "Guess", "Fake a seizure"]]}

const RIVALS := ["Beatrix Holloway", "Kwame Mensah", "Imogen Thistlewood", "Rhys Prosser", "Zainab Siddiqui", "Oscar Finch-Baines", "Chantelle Dodd", "Marek Nowak", "Lottie Pemberton", "Femi Adeyemi", "Gareth 'Gaz' Mudge", "Siobhan Kearney", "Tariq Aziz", "Poppy Winterbourne", "Darren Sprocket", "Mei-Ling Zhao", "Callum Tregenza", "Agnes Bickerstaff", "Kyle Buttery"]

const GOALS := [ # id, path, title, description, waypoint, reward cash, check expression
	["clockout", "STORY", "Finish Shift at Supermarket", "Stock final produce aisle or Clock Out at the Till", "costless", 0, "int(s.flags.get('onshift', -1)) != s.day or s.flags.has('clocked')"],
	["eat", "STORY", "Something hot", "Eat or cook a meal. You can't live on spite.", "chippy", 5, "s.stats.meals >= 1"],
	["friend", "STORY", "Somebody to talk to", "Rank up a friendship. Try Priya at Fresh & Save or Dazza outside Gull Court.", "flat", 25, "best_friend() >= 1"],
	["shift1", "STORY", "Clock in", "Work a weekday shift at Fresh & Save. Start 9am.", "costless", 20, "s.stats.shifts >= 1"],
	["study1", "MIND", "Crack a book", "Study at Weymouth Library.", "library", 15, "s.stats.study >= 1"],
	["enrol", "MIND", "Back to school", "Enrol on a course at Weymouth College.", "college", 25, "s.course.id != '' or s.quals.size() > 0"],
	["gcse", "MIND", "Prove Hopkins wrong", "Pass your Maths & English resits.", "college", 150, "'gcse' in s.quals"],
	["top3", "MIND", "Top of the board", "Reach the top 3 of the college rankings.", "college", 500, "college_rank() <= 3"],
	["degree", "MIND", "Cap and gown", "Finish a degree.", "college", 2500, "has_degree()"],
	["pick1", "STREET", "Light fingers", "Pick a pocket without being caught.", "", 10, "s.stats.picks >= 1"],
	["burgle1", "STREET", "Breaking and entering", "Burgle a house. You'll need lockpicks from Dazza.", "flat", 60, "s.stats.burgles >= 1"],
	["deal10", "STREET", "Logistics", "Make 10 sales.", "flat", 150, "s.stats.deals >= 10"],
	["hold1", "STREET", "Hands where I can see them", "Pull off a hold-up and get away.", "offie", 300, "s.stats.holdups >= 1 and wanted <= 0"],
	["clean", "STREET", "Spin cycle", "Launder £1,000.", "launderette", 200, "s.stats.laundered >= 1000"],
	["house1", "MONEY", "Get on the ladder", "Buy any home from Hartley & Crumb.", "estate", 500, "s.props.size() >= 1"],
	["biz1", "MONEY", "Be your own boss", "Buy a business.", "estate", 250, "s.biz.size() >= 1"],
	["promo", "MONEY", "Name badge upgrade", "Earn a promotion in any career.", "jobs", 100, "s.job.rank >= 1"],
	["ten", "MONEY", "Five figures", "Have £10,000 in clean money.", "bank", 500, "s.cash + s.bank >= 10000"],
	["villa", "MONEY", "King of Weymouth", "Own a villa, a seafront townhouse or the lighthouse.", "estate", 5000, "owns_tier(4)"]]
