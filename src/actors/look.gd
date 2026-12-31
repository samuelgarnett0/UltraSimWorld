class_name Look
extends RefCounted
## Every customisable option for a person, plus randomisation for the townsfolk.

const SKINS := ["fbe5d6", "f8d9c2", "f2cbac", "e9bb97", "dba678", "c68c62", "ae734d", "935d3f", "7a4a33", "623829", "f6dfcd", "d3a481", "86b8a4"]
const HAIRS := ["1a1b22", "2b211e", "4a3226", "6e4a33", "93643f", "b8935a", "d2bb88", "9a4a33", "6b2a28", "84878d", "d5d6d6", "b8606a", "3a8a90", "5f5290", "3f6fae", "7f9a58"]
const EYES := ["6e4326", "9c6430", "4f9464", "3d84c8", "6bb4d2", "8c9fbc", "8a72c4", "c08c34", "a65638", "463428"]
const CLOTH := ["e6e2d8", "23262e", "2c3a52", "46617f", "3f7f86", "44664f", "7f8a58", "c9a857", "b57a4c", "a4574c", "7d3230", "5a3148", "75628f", "c4a0a4", "6d5340", "b3966c", "868b91", "4a4f58", "575f42", "cfc6b2", "d8b23a", "c6d83c", "dd7a35", "9fbace", "b9a9c9", "c86b62", "8fae98", "323a3c"]
const HAIR_N := ["Bald", "Buzz cut", "Messy", "Quiff", "Curtains", "Afro", "Dreads", "Long straight", "Bob", "Ponytail", "Bun", "Twin braids", "Big curls", "Mohawk", "Broccoli", "Slick back", "Mullet", "Side shave", "Side parting", "Loose waves", "Pixie", "Shaggy layers", "Thinning", "Set perm"]
const TOP_N := ["T-shirt", "Hoodie", "Tracksuit top", "Shirt & tie", "Bomber jacket", "Tank top", "Jumper", "Long coat", "Polo", "Blazer", "Football shirt", "Work tabard", "Crop top", "Puffer", "Denim jacket", "Biker jacket", "Flannel overshirt", "Trench coat", "Raincoat", "Gilet", "Cardigan", "Blouse", "Hi-vis", "Fleece", "Parka", "Rollneck", "Stab vest", "Zip hoodie", "Open-neck shirt"]
const LEG_N := ["Skinny jeans", "Joggers", "Cargo trousers", "Shorts", "Suit trousers", "Mini skirt", "Long skirt", "Ripped jeans", "Leggings", "Straight jeans", "Chinos", "Wide trousers", "Pleated skirt", "Pencil skirt", "Midi skirt"]
const SHOE_N := ["Trainers", "High tops", "Boots", "Smart shoes", "Sliders"]
const HAT_N := ["None", "Beanie", "Flat cap", "Baseball cap", "Bucket hat", "Headphones", "Hood up", "Police hat"]
const GLASS_N := ["None", "Round", "Square", "Shades", "Visor"]
const BEARD_N := ["Clean", "Stubble", "Goatee", "Full beard", "Moustache"]
const EYE_N := ["Bright", "Sharp", "Sleepy", "Fierce", "Soft", "Hooded"]
const BROW_N := ["Natural", "Thick", "Thin", "Angry", "Worried"]
const DETAIL_N := ["None", "Freckles", "Eye scar", "Tired", "Bruised"]
const MAKEUP_N := ["None", "Lips", "Eyes", "Full glam", "Goth"]
const VOICE_N := ["Low", "Mid", "High", "Gravelly"]
const EYE_P := [[0.0235, 0.0172, 0.12, 1.0], [0.0245, 0.0132, 0.34, 1.0], [0.0235, 0.0118, -0.06, 0.6], [0.0250, 0.0145, 0.5, 1.5], [0.0230, 0.0182, -0.1, 1.2], [0.0235, 0.0125, 0.15, 0.9]]

## Things cut only for her.
static func hers(k: String, i: int) -> bool: var e: Array = FIT[k][i]; return e.size() > 4 and not (e[4] as Dictionary).has("both")
## The lead has one face: his own.
const FIT := { # what the shops will change on him: part -> [[name, colours for the numbered cloth slots, price, pattern [kind, size, colour]]]
	# patterns: 1 check, 2 hoops, 3 pinstripe, 4 camouflage, 5 split panels, 6 speckle, 7 denim, 8 flannel
	jacket = [["Midnight", {}, 0], ["Black", {0: "26272d", 1: "1b1c21"}, 60], ["Slate", {0: "566173", 1: "363f4e"}, 60], ["Deep plum", {0: "4a3650", 1: "33253a"}, 70], ["Bottle green", {0: "2f4a43", 1: "21342f"}, 70], ["Storm grey", {0: "7a828e", 1: "4d535e"}, 65],
		["Harbour check", {0: "2d3f55", 1: "1e2a3a"}, 120, [8, 9.0, "6f8fae"]], ["Red flannel", {0: "7c2f33", 1: "3a1a1e"}, 110, [8, 9.0, "2a1a20"]], ["Camo", {0: "5a6350", 1: "363c30"}, 130, [4, 7.0, "33392e"]], ["Raw denim", {0: "3b5272", 1: "26364d"}, 95, [7, 1.0, "8fa8c4"]],
		["Pinstripe", {0: "2b2f3a", 1: "1c1f27"}, 220, [3, 34.0, "8d97a8"]], ["Bone", {0: "ddd6c8", 1: "a89f8d"}, 140], ["Two-tone", {0: "2f5f86", 1: "1c2f44"}, 150, [5, 1.0, "e6ebf0"]], ["Oxblood", {0: "5c2430", 1: "34151c"}, 160], ["Static", {0: "3a4152", 1: "242936"}, 180, [6, 60.0, "9fd3dc"]],
		["High Roller", {0: "b58a34", 1: "3a2a10"}, -1, [3, 26.0, "f4e2a0"]], ["Employee of the Month", {0: "2f6b5a", 1: "e9edf2"}, -1, [5, 1.0, "f2f4f5"]], ["First Class", {0: "2a3560", 1: "8f2f3a"}, -1, [3, 20.0, "c9a24a"]], ["Bay Champion", {0: "8f1f2b", 1: "e0b04a"}, -1, [5, 1.0, "e0b04a"]], ["Soft Shoes", {0: "17181d", 1: "0e0f13"}, -1, [6, 90.0, "2b3040"]],
		["Night Market", {0: "2d1f4a", 1: "e07ab0"}, -1, [1, 9.0, "5b3f8f"]], ["Everybody's Mate", {0: "d88f45", 1: "7a4a22"}, -1, [8, 8.0, "f6e0b8"]], ["Landed Gentry", {0: "6a6242", 1: "8a3f2e"}, -1, [1, 14.0, "4a4630"]], ["Six Figures", {0: "e6e8ec", 1: "20242e"}, -1, [3, 40.0, "9aa6b8"]], ["Ten Miles", {0: "58cfa0", 1: "1f3a3a"}, -1, [5, 1.0, "1f3a3a"]],
		["Full Binder", {0: "3f63c9", 1: "ff9ecb"}, -1, [4, 9.0, "8f6be0"]], ["Well Travelled", {0: "b79a6a", 1: "5a4228"}, -1, [6, 30.0, "8a6f45"]], ["Time Served", {0: "8d939c", 1: "5d636c"}, -1, [2, 9.0, "6f757f"]], ["Sunday Best", {0: "f3f1ea", 1: "2c4a72"}, -1, [1, 26.0, "b9c8da"]],
		# worn instead of the jacket and T-shirt: [.., [], {both, top which garment, a and b its colours, print}]
		["Work tabard", {}, 0, [], {both = 1, top = 11, a = "a4574c", b = "c9a857"}], ["Pyjama top", {}, 0, [], {both = 1, top = 0, a = "8fa6c4", b = "e6ebf2", print = [1, 11.0, "e6ebf2"]}],
		["Chip shop polo", {}, 0, [], {both = 1, top = 8, a = "a4443c", b = "e6e0d2"}], ["Hospital polo", {}, 0, [], {both = 1, top = 8, a = "4f97a0", b = "e6ebf0"}], ["Dockers' hi-vis", {}, 0, [], {both = 1, top = 22, a = "d9d23a", b = "b9c0c4"}], ["Office blazer", {}, 0, [], {both = 1, top = 9, a = "2f3a52", b = "e9edf2"}], ["Garage overalls", {}, 0, [], {both = 1, top = 8, a = "39536f", b = "c9503f"}], ["Gym polo", {}, 0, [], {both = 1, top = 8, a = "22252c", b = "4ac0cf"}], ["Croupier's waistcoat", {}, 0, [], {both = 1, top = 9, a = "4a1626", b = "f2f4f6"}],
		["Anchors shirt", {}, 0, [], {both = 1, top = 10, a = "1f8f9c", b = "f2f5f7"}], ["Breakers shirt", {}, 0, [], {both = 1, top = 8, a = "23305c", b = "f2f5f7", print = [2, 9.0, "d9a23a"]}], ["Cricket whites", {}, 0, [], {both = 1, top = 8, a = "f3f0e4", b = "2f6650"}], ["Golf polo", {}, 0, [], {both = 1, top = 8, a = "e2705f", b = "f4f1ea"}], ["Gym top", {}, 0, [], {both = 1, top = 0, a = "3a9fb0", b = "20303f"}]],
	trim = [["Cyan", {}, 0], ["Ice", {2: "cfe8f2"}, 15], ["Electric blue", {2: "3f7fe0"}, 15], ["Violet", {2: "8f6be0"}, 15], ["Mint", {2: "58cfa0"}, 15], ["Signal red", {2: "d8485a"}, 15], ["Gold", {2: "e0b04a"}, 30], ["Blackout", {2: "15171c"}, 15]],
	tee = [["White", {}, 0], ["Black", {3: "2a2b31"}, 12], ["Sky", {3: "a9cfe2"}, 12], ["Grey marl", {3: "b3b8c0"}, 12, [6, 90.0, "8d949e"]], ["Deckhand stripe", {3: "eef1f4"}, 18, [2, 26.0, "2c4a72"]], ["Mustard", {3: "d8a83c"}, 12], ["Coral", {3: "dc7a72"}, 12], ["Forest", {3: "3f6650"}, 12], ["Lilac", {3: "bba9d8"}, 12]],
	trousers = [["Charcoal", {}, 0], ["Navy", {4: "2a3348"}, 35], ["Stone", {4: "a39a8a"}, 35], ["Washed denim", {4: "566f8c"}, 45, [7, 1.0, "9db4cc"]], ["Black denim", {4: "24262c"}, 45, [7, 1.0, "4d525d"]], ["Combat green", {4: "4c5644"}, 40], ["Camo", {4: "5f6652"}, 55, [4, 7.0, "363c30"]], ["Tartan", {4: "33404f"}, 70, [1, 11.0, "a8433f"]], ["Pinstripe", {4: "2b2f3a"}, 120, [3, 34.0, "8d97a8"]], ["Rust cord", {4: "7a4a32"}, 60, [3, 90.0, "93603f"]],
		# hers: [.., [], {legs which garment, tights, print}]
		["Black shorts", {4: "26272d"}, 0, [], {legs = 3}], ["Denim shorts", {4: "4f6f95"}, 32, [], {legs = 3, print = [7, 1.0, "9db4cc"]}], ["Navy mini skirt", {4: "2b3450"}, 0, [], {legs = 12}], ["Denim skirt", {4: "566f8c"}, 40, [], {legs = 5, print = [7, 1.0, "9db4cc"]}], ["Check skirt", {4: "33404f"}, 55, [], {legs = 5, print = [1, 11.0, "a8433f"]}],
		["Pencil skirt", {4: "2a3348"}, 48, [], {legs = 13}], ["Midi skirt", {4: "7a3d46"}, 52, [], {legs = 14}], ["Long skirt", {4: "3f5a52"}, 50, [], {legs = 6}], ["Leggings", {4: "24252b"}, 24, [], {legs = 8}], ["Wide trousers", {4: "a39a8a"}, 58, [], {legs = 11}],
		["Pyjama bottoms", {4: "8fa6c4"}, 0, [], {both = 1, legs = 1, print = [1, 11.0, "e6ebf2"]}],
		["Anchors shorts", {4: "f2f5f7"}, 0, [], {both = 1, legs = 3, sock = ["1f8f9c", "f2f5f7"]}], ["Breakers shorts", {4: "23305c"}, 0, [], {both = 1, legs = 3, sock = ["23305c", "d9a23a"]}], ["Cricket trousers", {4: "f3f0e4"}, 0, [], {both = 1, legs = 10}], ["Gym shorts", {4: "2b3344"}, 0, [], {both = 1, legs = 3, sock = ["f1f3f6", "f1f3f6"]}]],
	trainers = [["White", {}, 0], ["Black", {5: "33353c", 6: "e4e7ec"}, 55], ["Blue", {5: "3f6fa8"}, 55], ["Teal", {5: "3fa0a8"}, 55], ["All black", {5: "24262c", 6: "2c2e35", 8: "3a3d45"}, 70], ["Red", {5: "b8404a"}, 65], ["Gum sole", {5: "e9e4d8", 6: "b98350"}, 80], ["Forest", {5: "3a5a48", 6: "e9e4d8"}, 65], ["Gold lace", {5: "2a2c33", 8: "e0b04a"}, 110],
		["Heeled boots", {5: "26272d"}, 0, [], {shoes = "heelboots"}], ["Tan heeled boots", {5: "96653f"}, 75, [], {shoes = "heelboots"}], ["Oxblood heeled boots", {5: "6a2832"}, 85, [], {shoes = "heelboots"}], ["Black heels", {5: "222329"}, 60, [], {shoes = "court"}], ["Red heels", {5: "b03540"}, 65, [], {shoes = "court"}], ["Nude heels", {5: "c79a7c"}, 60, [], {shoes = "court"}], ["Flat ankle boots", {5: "4a372f"}, 60, [], {shoes = "boots"}], ["Smart flats", {5: "26272d"}, 45, [], {shoes = "smart"}], ["Strappy heels", {5: "222329"}, 0, [], {shoes = "strappy"}], ["Red strappy heels", {5: "b5303c"}, 68, [], {shoes = "strappy"}], ["Gold strappy heels", {5: "c79b45"}, 85, [], {shoes = "strappy"}], ["White strappy heels", {5: "ece8e0"}, 68, [], {shoes = "strappy"}], ["Flip-flops", {5: "2f9a98"}, 0, [], {shoes = "flipflop"}], ["Pink flip-flops", {5: "e07a98"}, 8, [], {shoes = "flipflop"}], ["Barefoot", {5: "f3cfae"}, 0, [], {shoes = "barefoot"}], ["Sliders and socks", {5: "2c3a52"}, 12, [], {both = 1, shoes = "sliders"}]],
	bag = [["School satchel", {}, 0], ["No bag", {10: "", 11: ""}, 0], ["Black", {10: "2a2c33", 11: "4b4f58"}, 25], ["Tan leather", {10: "8a5a38", 11: "5f3d26"}, 90], ["Olive", {10: "55604a", 11: "3a4233"}, 40], ["Red", {10: "9c3a42", 11: "5a2228"}, 40]],
	# make-up and nails: [.., [], {c colour, a how strong, f freckles}]
	lips = [["Bare lips", {}, 0, [], {}], ["Soft red", {}, 0, [], {c = "c23a45", a = 0.78}], ["Classic red", {}, 14, [], {c = "c4142b", a = 0.95}], ["Rose", {}, 14, [], {c = "c9637a", a = 0.8}], ["Coral", {}, 14, [], {c = "e2684e", a = 0.85}], ["Nude gloss", {}, 12, [], {c = "b9776a", a = 0.7}], ["Berry", {}, 16, [], {c = "8f2350", a = 0.92}], ["Plum", {}, 16, [], {c = "6e2a5a", a = 0.92}], ["Black cherry", {}, 18, [], {c = "4a1524", a = 0.95}], ["Peach gloss", {}, 12, [], {c = "ee9a7c", a = 0.7}], ["Electric blue", {}, 22, [], {c = "3458c9", a = 0.92}]],
	lids = [["Bare lids", {}, 0, [], {}], ["Soft brown", {}, 0, [], {c = "a8705c", a = 0.55}], ["Rose gold", {}, 16, [], {c = "d58a7c", a = 0.7}], ["Smoky grey", {}, 18, [], {c = "4a4650", a = 0.8}], ["Sea teal", {}, 18, [], {c = "2f9a98", a = 0.75}], ["Midnight blue", {}, 18, [], {c = "2c3f86", a = 0.8}], ["Plum", {}, 18, [], {c = "76407e", a = 0.75}], ["Copper", {}, 18, [], {c = "b8622f", a = 0.75}], ["Gold", {}, 22, [], {c = "d9a83c", a = 0.8}]],
	cheeks = [["Freckles", {}, 0, [], {f = .8}], ["Clear skin", {}, 0, [], {}], ["Freckles and a little blush", {}, 10, [], {f = .8, c = "ff9a90", a = .35}], ["Soft blush", {}, 10, [], {c = "ff9a90", a = .45}], ["Sun-kissed", {}, 14, [], {f = 1.0, c = "f0a070", a = .5}], ["Rosy", {}, 10, [], {c = "f47f80", a = .75}]],
	nails = [["Bare", {}, 0, [], {}], ["Classic red", {}, 12, [], {c = "c4142b", a = 1.0}], ["Soft pink", {}, 12, [], {c = "eaa3ae", a = 1.0}], ["Coral", {}, 12, [], {c = "ee6b55", a = 1.0}], ["Cherry", {}, 12, [], {c = "7a1428", a = 1.0}], ["Teal", {}, 14, [], {c = "2a9da3", a = 1.0}], ["Midnight", {}, 14, [], {c = "1f2c57", a = 1.0}], ["Lilac", {}, 14, [], {c = "a98fd6", a = 1.0}], ["Mint", {}, 14, [], {c = "86d3b4", a = 1.0}], ["Buttermilk", {}, 14, [], {c = "f0dc98", a = 1.0}], ["White", {}, 12, [], {c = "f3f1ee", a = 1.0}], ["Black", {}, 12, [], {c = "1b1b20", a = 1.0}], ["Gold", {}, 20, [], {c = "d4a437", a = 1.0}], ["Silver", {}, 20, [], {c = "b9c1cc", a = 1.0}], ["Acid green", {}, 16, [], {c = "a8dc3a", a = 1.0}]],
	toes = [["Bare", {}, 0, [], {}], ["Classic red", {}, 12, [], {c = "c4142b", a = 1.0}], ["Soft pink", {}, 12, [], {c = "eaa3ae", a = 1.0}], ["Coral", {}, 12, [], {c = "ee6b55", a = 1.0}], ["Cherry", {}, 12, [], {c = "7a1428", a = 1.0}], ["Teal", {}, 14, [], {c = "2a9da3", a = 1.0}], ["Midnight", {}, 14, [], {c = "1f2c57", a = 1.0}], ["Lilac", {}, 14, [], {c = "a98fd6", a = 1.0}], ["Mint", {}, 14, [], {c = "86d3b4", a = 1.0}], ["Buttermilk", {}, 14, [], {c = "f0dc98", a = 1.0}], ["White", {}, 12, [], {c = "f3f1ee", a = 1.0}], ["Black", {}, 12, [], {c = "1b1b20", a = 1.0}], ["Gold", {}, 20, [], {c = "d4a437", a = 1.0}], ["Silver", {}, 20, [], {c = "b9c1cc", a = 1.0}], ["Acid green", {}, 16, [], {c = "a8dc3a", a = 1.0}]],
	hair = [["Blue-black", [], 0], ["Black", ["1e2027", "59616f"], 18], ["Dark brown", ["4a372f", "a08370"], 18], ["Silver", ["b9c0ca", "f2f6fa"], 40], ["Royal blue", ["2f4f93", "7fb2ee"], 40], ["Violet", ["54407f", "b79be6"], 40], ["Honey blond", ["b88a4c", "f0d6a0"], 40], ["Copper", ["8c4326", "e09a68"], 40], ["Sea green", ["2f7a70", "8fe0cc"], 45], ["Ash", ["6a6f7a", "b8bec8"], 40]]}
const OUTFITS := [ # name, what the assistant says about it, {part: which}
	["School gate", "It's what you walked in wearing. It's a look. It's a look.", {jacket = 0, trim = 0, tee = 0, trousers = 0, trainers = 0, bag = 0}],
	["Night shift", "Black on black on black. Very hard to describe to police.", {jacket = 1, trim = 7, tee = 1, trousers = 4, trainers = 4, bag = 1}],
	["Harbour lad", "Smells of the sea before you've been near it.", {jacket = 6, trim = 1, tee = 4, trousers = 1, trainers = 6, bag = 1}],
	["Allotment king", "Your nan will cry. Happy crying.", {jacket = 7, trim = 6, tee = 3, trousers = 3, trainers = 6, bag = 3}],
	["Court date", "Pinstripe. For looking innocent in.", {jacket = 10, trim = 1, tee = 0, trousers = 8, trainers = 1, bag = 1}],
	["Double denim", "Brave. I mean that as a warning.", {jacket = 9, trim = 1, tee = 0, trousers = 3, trainers = 0, bag = 2}],
	["Ranger", "Nobody will see you. That's the joke. And the point.", {jacket = 8, trim = 4, tee = 7, trousers = 5, trainers = 7, bag = 4}],
	["Ice cream weather", "It's eleven degrees, but go on.", {jacket = 11, trim = 5, tee = 6, trousers = 2, trainers = 0, bag = 1}],
	["Signal lost", "Came in from Southampton. Don't ask which level.", {jacket = 14, trim = 0, tee = 1, trousers = 4, trainers = 3, bag = 2}],
	["Third violin", "Plum. It says culture. Quietly.", {jacket = 3, trim = 3, tee = 8, trousers = 0, trainers = 1, bag = 1}],
	["Regatta", "For standing near boats you don't own.", {jacket = 12, trim = 2, tee = 0, trousers = 2, trainers = 2, bag = 1}],
	["Bad influence", "Oxblood and gold. Lock up your fruit machines.", {jacket = 13, trim = 6, tee = 1, trousers = 8, trainers = 8, bag = 1}]]
static func lead(sex := 0) -> Dictionary: ## 0 him, 1 her
	var l := default(); l.hero = true; l.sex = sex; l.height = .62
	if sex == 1: l.height = .34; l.cut = "15_2"; l.voice = 2; l.fit = {trousers = 10, trainers = 9, lips = 1, lids = 1, cheeks = 0, nails = 1, toes = 1}
	return l
static func cloth(v) -> Color: return Color(v) if v is String else Color(CLOTH[int(v)])
static func default() -> Dictionary:
	return {sex = 0, height = 0.5, weight = 0.35, muscle = 0.35, skin = 1, jaw = 0.45, eyes = 0, eye_col = 3, brow = 0, mouth = 0.5,
		hair = 2, hair_col = 1, beard = 0, detail = 3, makeup = 0, top = 11, top_col = 9, top_col2 = 7, legs = 0, legs_col = 1,
		shoes = 0, shoes_col = 0, hat = 0, hat_col = 1, glasses = 0, voice = 1}

## Nobody is quite the same shade as anyone else.
static func skin_of(l: Dictionary) -> Color: var c := Color(SKINS[l.skin]); var k: Array = l.get("tone", [0.0, 0.0, 0.0, 0.0]); return Color.from_hsv(fposmod(c.h + k[0] * .010, 1.0), clampf(c.s * (1.0 + k[1] * .13), 0, 1), clampf(c.v * (1.0 + k[0] * .025), 0, 1))
static func hair_of(l: Dictionary) -> Color: var c := Color(HAIRS[l.hair_col]); var k: Array = l.get("tone", [0.0, 0.0, 0.0, 0.0]); return Color.from_hsv(fposmod(c.h + k[2] * .018, 1.0), clampf(c.s * (1.0 + k[2] * .20), 0, 1), clampf(c.v * (1.0 + k[3] * .22), 0, 1))
static var _seen := [] # the last few dozen people sent out
## Somebody who doesn't look like anyone who has been out lately.
static func fresh(r: RandomNumberGenerator) -> Dictionary:
	var best := {}; var bs := INF
	for i in 7:
		var l := random(r); var s := 0.0
		for q: Dictionary in _seen: var k := (3.0 if q.hair == l.hair and q.sex == l.sex else 0.0) + (1.0 if q.hair_col == l.hair_col else 0.0) + (3.0 if q.top == l.top else 0.0) + (2.0 if q.top_col == l.top_col else 0.0) + (1.0 if q.legs == l.legs else 0.0) + (1.0 if q.legs_col == l.legs_col else 0.0) + (1.0 if q.bag == l.bag and l.bag != "" else 0.0); s += k * k * k
		if s < bs: bs = s; best = l
	_seen.append(best); if _seen.size() > 46: _seen.pop_front()
	return best

## Who you see on a south coast high street in April. Everything a kind of person might own goes with everything else on their row.
const RAIL := [ # weight, 0 men 1 women 2 either, ages, tops, colours, second colours, legs, leg colours, shoes, shoe colours, hats
	[10, 0, [0, 1], [1, 2, 27, 13, 10], [1, 17, 2, 16, 5, 3], [0, 4, 9, 7], [1, 1, 0, 2], [1, 17, 16, 2], [0, 0, 1], [0, 0, 1, 23], [0, 0, 0, 1, 3]], # lads
	[9, 2, [0], [14, 16, 27, 24, 1, 15, 0], [3, 2, 10, 5, 18, 13, 7], [0, 19, 1, 23], [0, 9, 9, 7, 11], [2, 3, 1, 1, 19], [1, 1, 0, 2], [1, 0, 10, 4], [0, 0, 0, 1, 4]], # students
	[7, 2, [1], [17, 9, 7, 28, 25], [2, 17, 15, 1, 16, 3], [0, 23, 19, 1], [4, 4, 10], [1, 17, 2, 19], [3, 3], [1, 14, 14], [0]], # office
	[8, 0, [1, 2], [19, 6, 23, 24, 7, 16, 25], [2, 5, 18, 14, 3, 17, 10], [0, 19, 23, 16], [9, 10, 2, 9], [2, 3, 15, 19, 18, 14], [2, 0, 3], [14, 1, 17], [0, 0, 0, 1, 2]], # dads and dog walkers
	[9, 1, [1], [7, 17, 24, 20, 6, 13, 19, 14], [15, 2, 4, 25, 5, 10, 16, 13, 19], [0, 19, 1, 23], [0, 9, 11, 8, 14, 10], [2, 3, 1, 1, 17, 19], [2, 0, 3], [1, 14, 0], [0, 0, 0, 0, 1]], # mums, sisters, shoppers
	[7, 1, [0], [14, 1, 21, 6, 15, 12, 4], [13, 0, 4, 24, 5, 3, 25, 1], [1, 0, 13, 19], [11, 12, 0, 5, 9, 7], [2, 1, 19, 3, 15], [1, 2, 0], [0, 1, 10], [0, 0, 0, 4]], # out with friends
	[8, 1, [2], [20, 7, 18, 23, 6], [24, 13, 4, 10, 2, 23, 26, 15], [0, 19, 13], [14, 6, 4, 10], [2, 17, 14, 11, 16], [3, 0], [14, 1, 16], [0, 0, 0, 1]], # nans
	[8, 0, [2], [7, 20, 19, 9, 18, 6], [15, 14, 5, 2, 17, 18], [0, 19, 23], [4, 10, 9], [17, 14, 19, 2], [3, 3, 0], [14, 1], [0, 2, 2, 2]], # grandads
	[4, 0, [0, 1], [22], [21, 22], [1, 2, 17], [2], [2, 1, 17], [2], [14, 15], [0, 0, 1, 3]], # builders
	[4, 0, [1, 2], [25, 6, 18], [2, 1, 20, 0], [0, 1], [2, 9], [2, 18, 1], [2], [1, 5], [1, 1, 2]], # off the boats
	[4, 2, [0, 1], [18], [20, 20, 4, 9, 2], [1, 2], [0, 8, 9], [2, 1, 3], [2], [1, 5, 10], [0, 0, 4]], # caught in the rain before
	[4, 2, [0], [15, 24, 27], [1, 11, 10], [1, 16, 11], [7, 12, 0, 2], [1, 1, 17], [2, 1], [1, 1, 11], [0, 0, 1]], # goths and band T-shirts
	[4, 2, [1, 2], [0, 8, 28, 3], [23, 0, 25, 4, 20], [0, 2, 9], [3, 3, 10], [19, 15, 3], [0, 4], [0, 19], [4, 3, 0]]] # tourists who believed the forecast
## Colours that go together: top, second colour, trousers, shoes. Whatever someone owns, they match it before leaving the house.
const SETS := [[2, 0, 19, 0], [2, 0, 3, 14], [2, 7, 17, 0], [4, 0, 1, 0], [4, 19, 2, 0], [15, 0, 2, 14], [15, 1, 1, 1], [5, 19, 15, 14], [5, 0, 17, 0], [10, 0, 1, 1], [10, 19, 2, 14], [19, 2, 2, 0], [19, 14, 14, 14], [0, 2, 2, 0], [0, 5, 18, 14], [0, 9, 3, 0], [16, 1, 1, 0], [16, 0, 2, 0], [18, 0, 15, 14], [18, 8, 1, 14], [23, 0, 2, 0], [23, 2, 19, 0], [13, 0, 17, 0], [13, 11, 11, 1], [24, 0, 1, 0], [24, 12, 17, 0], [9, 0, 2, 0], [9, 19, 15, 14], [7, 2, 2, 0], [7, 0, 14, 14], [26, 0, 19, 0], [26, 5, 14, 14], [11, 13, 1, 1], [1, 4, 17, 0], [1, 16, 16, 0], [1, 0, 18, 1], [17, 23, 1, 0], [17, 0, 3, 0], [27, 7, 1, 8], [14, 0, 19, 14], [14, 15, 2, 14], [3, 0, 15, 14], [3, 19, 1, 0], [12, 0, 1, 0], [25, 0, 2, 0], [25, 19, 17, 0], [20, 2, 2, 1], [21, 16, 2, 14], [22, 16, 2, 14]]
const WOVEN := { # garment -> patterns it comes in: [kind, size, colour, how often]. 1 tartan 2 hoops 3 stripe or cord 4 camouflage 5 flowers 6 marl 7 denim 8 check 9 spots 10 herringbone
	overshirt = [[8, 9.0, "1d2028", 1.0], [8, 12.0, "e4ddcc", 1.0], [1, 9.0, "2a2430", 1.0]], coat = [[10, 60.0, "2a2c33", .5], [8, 14.0, "3a3036", .4], [0, 1.0, "ffffff", 1.6]], openshirt = [[3, 34.0, "46617f", .8], [8, 26.0, "46617f", .6], [5, 16.0, "44664f", .5]], shirt = [[3, 40.0, "7d93ab", .7], [0, 1.0, "ffffff", 1.0]],
	blouse = [[5, 17.0, "f1e6d8", 1.0], [9, 34.0, "f4efe6", .8], [3, 30.0, "e9e4d8", .5]], tee = [[2, 26.0, "2c4a72", .8], [6, 90.0, "8d949e", .6], [0, 1.0, "ffffff", .8]], jumper = [[6, 120.0, "e8e4da", .7], [0, 1.0, "ffffff", 1.0]], rollneck = [[6, 130.0, "d8d4ca", .6], [2, 22.0, "2c3a52", .5], [0, 1.0, "ffffff", .8]], cardigan = [[6, 110.0, "efe9dc", .7], [0, 1.0, "ffffff", .7]],
	denim = [[7, 1.0, "9db4cc", 1.0]], blazer = [[3, 34.0, "8d97a8", .5], [10, 70.0, "3a3c44", .6], [0, 1.0, "ffffff", 1.2]], hoodie = [[6, 100.0, "e4e4e4", .5], [0, 1.0, "ffffff", 1.4]], ziphood = [[6, 100.0, "e4e4e4", .5], [0, 1.0, "ffffff", 1.0]], gilet = [[0, 1.0, "ffffff", 1.0]], bomber = [[4, 7.0, "33392e", .25], [0, 1.0, "ffffff", 1.0]],
	jeans = [[7, 1.0, "9db4cc", 1.0]], straight = [[7, 1.0, "a6bcd2", 1.0]], ripped = [[7, 1.0, "b4c6d8", 1.0]], suit = [[3, 34.0, "8d97a8", .4], [0, 1.0, "ffffff", 1.0]], pleat = [[1, 11.0, "a8433f", 1.0], [1, 9.0, "44664f", .8], [0, 1.0, "ffffff", .5]], mini = [[3, 90.0, "1d2028", .8], [1, 13.0, "b3966c", .5]], midi = [[5, 30.0, "e9d8c6", .7], [9, 64.0, "efe9dc", .5], [0, 1.0, "ffffff", 1.2]], long = [[5, 30.0, "d8b8a8", .6], [0, 1.0, "ffffff", 1.2]], chinos = [[3, 90.0, "2a2620", .3], [0, 1.0, "ffffff", 1.0]], cargo = [[4, 7.0, "363c30", .2], [0, 1.0, "ffffff", 1.0]], wide = [[3, 90.0, "2a2620", .5], [0, 1.0, "ffffff", .8]]}
static func _of(r: RandomNumberGenerator, a: Array) -> Variant: return a[r.randi() % a.size()]
static func woven(r: RandomNumberGenerator, garment: String) -> Array:
	var t := 0.0; var a: Array = WOVEN.get(garment, []); for q in a: t += q[3]
	var x := r.randf() * t
	for q in a: x -= q[3]; if x <= 0.0: return [q[0], q[1], q[2]]
	return [0, 1.0, "ffffff"]
static func dress(l: Dictionary, r: RandomNumberGenerator, age: int) -> void:
	var t := 0.0; var fit := RAIL.filter(func(q): return (q[1] == 2 or q[1] == l.sex) and age in q[2]); for q in fit: t += q[0]
	var x := r.randf() * t; var row: Array = fit[0]
	for q in fit: x -= q[0]; if x <= 0.0: row = q; break
	l.top = _of(r, row[3]); l.top_col = _of(r, row[4]); l.top_col2 = _of(r, row[5]); l.legs = _of(r, row[6]); l.legs_col = _of(r, row[7]); l.shoes = _of(r, row[8]); l.shoes_col = _of(r, row[9]); l.hat = _of(r, row[10]) if r.randf() < .55 else 0; l.hat_col = _of(r, [1, 2, 17, 18, 10, 14, 16])
	var go := SETS.filter(func(q): return q[0] in row[4]); if not go.is_empty() and r.randf() < .92: var q: Array = _of(r, go); l.top_col = q[0]; l.top_col2 = q[1]; l.legs_col = q[2]; l.shoes_col = q[3]
	if l.sex == 0 and l.legs in [5, 6, 8, 12, 13, 14]: l.legs = 9
	if l.top in [7, 17, 18, 24] and l.legs in [5, 6, 12, 14]: l.legs = [9, 13, 8, 10][r.randi() % 4] # a full skirt never sits right under a long coat
	var skin := Color(SKINS[l.skin]); var tries := [2, 17, 1, 18, 14, 5]
	for i in 6: # never a top the colour of the person in it, never top and trousers the same
		var c := Color(CLOTH[l.top_col]); if l.top != 22 and (absf(c.h - skin.h) < .09 and c.s > .2 and absf(c.v - skin.v) < .30) or (l.top_col == l.legs_col and l.top_col != 1 and l.top != 22): l.top_col = tries[i]
		else: break
	if l.top_col2 == l.top_col: l.top_col2 = 0 if l.top_col != 0 else 2
	if People.LEGS[l.legs] in ["jeans", "straight", "ripped"]: l.legs_col = _of(r, [2, 3, 3, 1, 27, 23]) # denim is denim
	l.top_pat = woven(r, People.TOPS[l.top]); l.leg_pat = woven(r, People.LEGS[l.legs])

static func random(r: RandomNumberGenerator) -> Dictionary:
	var l := default()
	l.sex = r.randi() % 2
	l.height = r.randf(); l.weight = pow(r.randf(), 1.25); l.muscle = r.randf() * 0.8
	l.skin = [0, 0, 0, 1, 1, 1, 1, 10, 10, 10, 2, 2, 3, 11, 4, 5, 6, 7, 8, 9][r.randi() % 20]; l.jaw = r.randf()
	l.eyes = r.randi() % EYE_N.size(); l.eye_col = r.randi() % 8; l.brow = r.randi() % 5; l.mouth = r.randf()
	var age := r.randf() # students, workers, pensioners
	l.hair = _of(r, [1, 2, 2, 3, 3, 4, 5, 6, 13, 14, 14, 15, 16, 18, 18, 21] if l.sex == 0 else [5, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 12, 17, 19, 19, 20, 21])
	l.hair_col = [0, 0, 1, 1, 2, 2, 3, 4, 5, 7][r.randi() % 10] if r.randf() < .93 else 11 + r.randi() % 5
	if age > .84: l.old = true
	if age > .5: l.years = clampf((age - .5) / .4, .15, 1.0)
	if age > .74: l.hair_col = 9 + r.randi() % 2; l.hair = _of(r, [0, 1, 15, 18, 22, 22] if l.sex == 0 else [8, 10, 20, 23, 23, 23])
	l.beard = [0, 0, 0, 0, 1, 1, 1, 2, 3, 3, 4][r.randi() % 11] if l.sex == 0 else 0
	l.detail = [0, 0, 0, 1, 3][r.randi() % 5]
	l.makeup = 0 if l.sex == 0 else [0, 1, 1, 2, 0, 0][r.randi() % 6]
	dress(l, r, 0 if age < .42 else (1 if age < .74 else 2))
	l.glasses = [0, 0, 0, 0, 0, 1, 2][r.randi() % 7]
	l.voice = r.randi() % 4
	l.flip = r.randf() < .5; l.tone = [r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)]
	if not People.LEGS[l.legs] in ["jeans", "straight", "ripped"] and l.top != 22 and r.randf() < .5: var c: int = _of(r, [15, 16, 19, 14, 18, 6, 10, 25, 9]); if c != l.top_col: l.legs_col = c # not everyone owns only dark trousers
	l.bag = Bags.pick(r, l, 0 if age < .42 else (1 if age < .74 else 2)); if l.hat == 0: l.hat_col = _of(r, [1, 14, 10, 15, 4, 5, 9, 7, 16, 2, 13]) # with no hat on, that is the colour of the bag
	return l
