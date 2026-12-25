class_name Look
extends RefCounted
## Every customisable option for a person, plus randomisation for the townsfolk.

const SKINS := ["f7dccb", "f2c9ae", "e6b08d", "d99e78", "c68a5f", "ad7148", "8f5735", "744327", "5a321d", "422416", "efd0b8", "b98a6a"]
const HAIRS := ["14121a", "2b1c17", "4a2c1c", "74462a", "a56a35", "d3a052", "ecd08a", "b8432a", "7d1f22", "8b8f9c", "dfe3ea", "ff5f6d", "19c3c9", "6a4bd8", "3a7bff", "7bd14a"]
const EYES := ["4a2c18", "7a4a22", "3f7d4a", "2f6fb5", "55a7c9", "7d8794", "8a5fc7", "c98a2a", "b03a3a", "14121a"]
const CLOTH := ["f4f1ea", "1a1c2c", "2a3560", "3f63c9", "19b3b8", "2d8f5a", "8fc63f", "ffd23f", "ff8a3c", "ff4f5e", "b3202f", "6b2350", "8e5bd0", "ff9ecb", "7a5a42", "c9b08a", "8d929f", "4c5160", "566b3a", "e9e4d2"]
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
	l.hair = ([0, 1, 2, 3, 4, 5, 6, 13, 14, 15, 16, 17] if l.sex == 0 else [2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 17]).pick_random()
	l.hair_col = r.randi() % (11 if r.randf() < 0.85 else HAIRS.size())
	l.beard = [0, 0, 1, 1, 2, 3, 4][r.randi() % 7] if l.sex == 0 else 0
	l.detail = [0, 0, 0, 1, 3][r.randi() % 5]
	l.makeup = 0 if l.sex == 0 else [0, 1, 1, 2, 3, 4][r.randi() % 6]
	l.top = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 13][r.randi() % 11]
	if l.sex == 1 and r.randf() < 0.2: l.top = 12 if r.randf() < 0.4 else 5
	l.top_col = r.randi() % CLOTH.size(); l.top_col2 = r.randi() % CLOTH.size()
	l.legs = [0, 0, 1, 2, 4, 7, 3][r.randi() % 7]
	if l.sex == 1 and r.randf() < 0.35: l.legs = [5, 6, 8][r.randi() % 3]
	l.legs_col = [1, 2, 17, 14, 18, 16, 15][r.randi() % 7]
	l.shoes = r.randi() % 4; l.shoes_col = [0, 1, 14, 9, 16][r.randi() % 5]
	l.hat = [0, 0, 0, 0, 0, 1, 2, 3, 4, 5][r.randi() % 10]; l.hat_col = r.randi() % CLOTH.size()
	l.glasses = [0, 0, 0, 0, 1, 2, 3][r.randi() % 7]
	l.voice = r.randi() % 4
	return l
