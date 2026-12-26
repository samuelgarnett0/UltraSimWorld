class_name Look
extends RefCounted
## Every customisable option for a person, plus randomisation for the townsfolk.

const SKINS := ["f7dccb", "f2c9ae", "e6b08d", "d99e78", "c68a5f", "ad7148", "8f5735", "744327", "5a321d", "422416", "efd0b8", "b98a6a"]
const HAIRS := ["1a1b22", "2b211e", "4a3226", "6e4a33", "93643f", "b8935a", "d2bb88", "9a4a33", "6b2a28", "84878d", "d5d6d6", "b8606a", "3a8a90", "5f5290", "3f6fae", "7f9a58"]
const EYES := ["4a3222", "6b4a2e", "55704e", "4d6f8a", "6d8b9a", "7d8794", "6e6184", "8f6a35", "7a4438", "2a2420"]
const CLOTH := ["e6e2d8", "23262e", "2c3a52", "46617f", "3f7f86", "44664f", "7f8a58", "c9a857", "b57a4c", "a4574c", "7d3230", "5a3148", "75628f", "c4a0a4", "6d5340", "b3966c", "868b91", "4a4f58", "575f42", "cfc6b2"]
const HAIR_N := ["Bald", "Buzz cut", "Messy", "Quiff", "Curtains", "Afro", "Dreads", "Long straight", "Bob", "Ponytail", "Bun", "Twin braids", "Big curls", "Mohawk", "Broccoli", "Slick back", "Mullet", "Side shave"]
const TOP_N := ["T-shirt", "Hoodie", "Tracksuit top", "Shirt & tie", "Bomber jacket", "Tank top", "Jumper", "Long coat", "Polo", "Blazer", "Football shirt", "Work tabard", "Crop top", "Puffer"]
const LEG_N := ["Skinny jeans", "Joggers", "Cargo trousers", "Shorts", "Suit trousers", "Mini skirt", "Long skirt", "Ripped jeans", "Leggings"]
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

## The lead has one face: his own.
const FIT := { # what the shops will change on him: part -> [[name, colours for the numbered cloth slots, price, pattern [kind, size, colour]]]
	# patterns: 1 check, 2 hoops, 3 pinstripe, 4 camouflage, 5 split panels, 6 speckle, 7 denim, 8 flannel
	jacket = [["Midnight", {}, 0], ["Black", {0: "26272d", 1: "1b1c21"}, 60], ["Slate", {0: "566173", 1: "363f4e"}, 60], ["Deep plum", {0: "4a3650", 1: "33253a"}, 70], ["Bottle green", {0: "2f4a43", 1: "21342f"}, 70], ["Storm grey", {0: "7a828e", 1: "4d535e"}, 65],
		["Harbour check", {0: "2d3f55", 1: "1e2a3a"}, 120, [8, 9.0, "6f8fae"]], ["Red flannel", {0: "7c2f33", 1: "3a1a1e"}, 110, [8, 9.0, "2a1a20"]], ["Camo", {0: "5a6350", 1: "363c30"}, 130, [4, 7.0, "33392e"]], ["Raw denim", {0: "3b5272", 1: "26364d"}, 95, [7, 1.0, "8fa8c4"]],
		["Pinstripe", {0: "2b2f3a", 1: "1c1f27"}, 220, [3, 34.0, "8d97a8"]], ["Bone", {0: "ddd6c8", 1: "a89f8d"}, 140], ["Two-tone", {0: "2f5f86", 1: "1c2f44"}, 150, [5, 1.0, "e6ebf0"]], ["Oxblood", {0: "5c2430", 1: "34151c"}, 160], ["Static", {0: "3a4152", 1: "242936"}, 180, [6, 60.0, "9fd3dc"]]],
	trim = [["Cyan", {}, 0], ["Ice", {2: "cfe8f2"}, 15], ["Electric blue", {2: "3f7fe0"}, 15], ["Violet", {2: "8f6be0"}, 15], ["Mint", {2: "58cfa0"}, 15], ["Signal red", {2: "d8485a"}, 15], ["Gold", {2: "e0b04a"}, 30], ["Blackout", {2: "15171c"}, 15]],
	tee = [["White", {}, 0], ["Black", {3: "2a2b31"}, 12], ["Sky", {3: "a9cfe2"}, 12], ["Grey marl", {3: "b3b8c0"}, 12, [6, 90.0, "8d949e"]], ["Deckhand stripe", {3: "eef1f4"}, 18, [2, 26.0, "2c4a72"]], ["Mustard", {3: "d8a83c"}, 12], ["Coral", {3: "dc7a72"}, 12], ["Forest", {3: "3f6650"}, 12], ["Lilac", {3: "bba9d8"}, 12]],
	trousers = [["Charcoal", {}, 0], ["Navy", {4: "2a3348"}, 35], ["Stone", {4: "a39a8a"}, 35], ["Washed denim", {4: "566f8c"}, 45, [7, 1.0, "9db4cc"]], ["Black denim", {4: "24262c"}, 45, [7, 1.0, "4d525d"]], ["Combat green", {4: "4c5644"}, 40], ["Camo", {4: "5f6652"}, 55, [4, 7.0, "363c30"]], ["Tartan", {4: "33404f"}, 70, [1, 11.0, "a8433f"]], ["Pinstripe", {4: "2b2f3a"}, 120, [3, 34.0, "8d97a8"]], ["Rust cord", {4: "7a4a32"}, 60, [3, 90.0, "93603f"]]],
	trainers = [["White", {}, 0], ["Black", {5: "33353c", 6: "e4e7ec"}, 55], ["Blue", {5: "3f6fa8"}, 55], ["Teal", {5: "3fa0a8"}, 55], ["All black", {5: "24262c", 6: "2c2e35", 8: "3a3d45"}, 70], ["Red", {5: "b8404a"}, 65], ["Gum sole", {5: "e9e4d8", 6: "b98350"}, 80], ["Forest", {5: "3a5a48", 6: "e9e4d8"}, 65], ["Gold lace", {5: "2a2c33", 8: "e0b04a"}, 110]],
	bag = [["School satchel", {}, 0], ["No bag", {10: "", 11: ""}, 0], ["Black", {10: "2a2c33", 11: "4b4f58"}, 25], ["Tan leather", {10: "8a5a38", 11: "5f3d26"}, 90], ["Olive", {10: "55604a", 11: "3a4233"}, 40], ["Red", {10: "9c3a42", 11: "5a2228"}, 40]],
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
static func lead() -> Dictionary: var l := default(); l.hero = true; l.sex = 0; l.height = .62; return l
static func default() -> Dictionary:
	return {sex = 0, height = 0.5, weight = 0.35, muscle = 0.35, skin = 1, jaw = 0.45, eyes = 0, eye_col = 3, brow = 0, mouth = 0.5,
		hair = 2, hair_col = 1, beard = 0, detail = 3, makeup = 0, top = 11, top_col = 9, top_col2 = 7, legs = 0, legs_col = 1,
		shoes = 0, shoes_col = 0, hat = 0, hat_col = 1, glasses = 0, voice = 1}

static func random(r: RandomNumberGenerator) -> Dictionary:
	var l := default()
	l.sex = r.randi() % 2
	l.height = r.randf(); l.weight = pow(r.randf(), 1.4); l.muscle = r.randf() * 0.8
	l.skin = r.randi() % SKINS.size(); l.jaw = r.randf()
	l.eyes = r.randi() % EYE_N.size(); l.eye_col = r.randi() % 8; l.brow = r.randi() % 5; l.mouth = r.randf()
	var age := r.randf() # students, workers, pensioners
	l.hair = ([1, 2, 3, 4, 5, 6, 13, 14, 15, 16, 17] if l.sex == 0 else [2, 4, 5, 6, 7, 7, 8, 8, 9, 10, 11, 12])[r.randi() % (11 if l.sex == 0 else 12)]
	l.hair_col = [0, 0, 1, 1, 2, 2, 3, 4, 5, 7][r.randi() % 10] if r.randf() < .93 else 11 + r.randi() % 5
	if age > .84: l.old = true
	if age > .74: l.hair_col = 9 + r.randi() % 2; l.hair = ([0, 1, 15, 3] if l.sex == 0 else [8, 8, 10, 12])[r.randi() % 4]
	l.beard = [0, 0, 1, 1, 2, 3, 4][r.randi() % 7] if l.sex == 0 else 0
	l.detail = [0, 0, 0, 1, 3][r.randi() % 5]
	l.makeup = 0 if l.sex == 0 else [0, 1, 1, 2, 0, 0][r.randi() % 6]
	# it is April on the south coast: coats, jumpers, sensible shoes
	l.top = [7, 7, 7, 13, 13, 4, 6, 6, 9, 1, 1, 2, 8][r.randi() % 13]
	var warm := [18, 5, 12, 1, 2, 17, 5, 10, 16, 3, 8, 11, 19, 4]
	l.top_col = warm[r.randi() % (9 if age > .5 else 14)]
	for i in 6: # never a top the colour of the person in it
		var c := Color(CLOTH[l.top_col]); var k := Color(SKINS[l.skin]); if absf(c.h - k.h) < .09 and c.s > .2 and absf(c.v - k.v) < .45: l.top_col = [2, 17, 1, 18, 14, 5][i]
		else: break
	l.top_col2 = [0, 19, 1, 16, 9, 3][r.randi() % 6]
	l.legs = [0, 0, 0, 4, 4, 2, 1][r.randi() % 7]
	if l.sex == 1 and r.randf() < .30: l.legs = [6, 8, 8][r.randi() % 3]
	l.legs_col = [1, 2, 3, 3, 17, 14, 2][r.randi() % 7]
	l.shoes = [0, 0, 2, 3, 1][r.randi() % 5]; l.shoes_col = [1, 14, 1, 0, 17][r.randi() % 5]
	l.hat = [0, 0, 0, 0, 0, 0, 0, 1, 2, 3][r.randi() % 10]; l.hat_col = warm[r.randi() % 9]
	l.glasses = [0, 0, 0, 0, 0, 1, 2][r.randi() % 7]
	l.voice = r.randi() % 4
	return l
