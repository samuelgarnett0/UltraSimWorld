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
const FIT := { # what the shops will change on him: part -> [[name, colours for the numbered cloth slots]]
	jacket = [["Midnight", {}], ["Black", {0: "26272d", 1: "1b1c21"}], ["Slate", {0: "566173", 1: "363f4e"}], ["Deep plum", {0: "4a3650", 1: "33253a"}], ["Bottle green", {0: "2f4a43", 1: "21342f"}], ["Storm grey", {0: "7a828e", 1: "4d535e"}]],
	trim = [["Cyan", {}], ["Ice", {2: "cfe8f2"}], ["Electric blue", {2: "3f7fe0"}], ["Violet", {2: "8f6be0"}], ["Mint", {2: "58cfa0"}], ["Signal red", {2: "d8485a"}]],
	tee = [["White", {}], ["Black", {3: "2a2b31"}], ["Sky", {3: "a9cfe2"}], ["Grey marl", {3: "b3b8c0"}]],
	trousers = [["Charcoal", {}], ["Navy", {4: "2a3348"}], ["Stone", {4: "a39a8a"}], ["Washed denim", {4: "566f8c"}]],
	trainers = [["White", {}], ["Black", {5: "33353c", 6: "e4e7ec"}], ["Blue", {5: "3f6fa8"}], ["Teal", {5: "3fa0a8"}]],
	hair = [["Blue-black", []], ["Black", ["1e2027", "59616f"]], ["Dark brown", ["4a372f", "a08370"]], ["Silver", ["b9c0ca", "f2f6fa"]], ["Royal blue", ["2f4f93", "7fb2ee"]], ["Violet", ["54407f", "b79be6"]]]}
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
	var warm := [18, 15, 14, 1, 2, 17, 5, 10, 16, 3, 8, 11, 19, 4]
	l.top_col = warm[r.randi() % (9 if age > .5 else 14)]; l.top_col2 = [0, 19, 1, 16, 9, 3][r.randi() % 6]
	l.legs = [0, 0, 0, 4, 4, 2, 1][r.randi() % 7]
	if l.sex == 1 and r.randf() < .30: l.legs = [6, 8, 8][r.randi() % 3]
	l.legs_col = [1, 2, 3, 3, 17, 14, 2][r.randi() % 7]
	l.shoes = [0, 0, 2, 3, 1][r.randi() % 5]; l.shoes_col = [1, 14, 1, 0, 17][r.randi() % 5]
	l.hat = [0, 0, 0, 0, 0, 0, 0, 1, 2, 3][r.randi() % 10]; l.hat_col = warm[r.randi() % 9]
	l.glasses = [0, 0, 0, 0, 0, 1, 2][r.randi() % 7]
	l.voice = r.randi() % 4
	return l
