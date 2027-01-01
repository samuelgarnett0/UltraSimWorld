class_name Interior
extends Node3D
## The inside of everywhere. Homes come from Plan (drawn up from the house's number), shops from the lists below.
## A wall that gets between you and the camera drops to your ankles, and comes back up behind you.

## key: size, (old wall, floor), furniture, people [x,z,rot,anim,role], points [x,z,label,act]
const SETS := {
	costless = [[22, 15], "f2efe6", "12:dfe7ea", [["aisle", -7, -3, 0], ["aisle", -3.4, -3, 0], ["aisle", .2, -3, 0], ["aisle", 3.8, -3, 0], ["fridge", 9.6, -4, 270], ["fridge", 9.6, -1, 270], ["till", -6, 3.4, 0], ["till", -2.2, 3.35, 90], ["till", 1.2, 3.4, 0], ["till", 4.8, 3.4, 0], ["stand", 8.4, 4, 0]], [[-5.25, 3.0, 90, "scan", ""], [5.55, 3.0, 90, "scan", "priya"], [-3.2, .8, 90, "idle", ""], [2.2, -1.5, 30, "phone", ""]], [[-2.3, 4.5, "WORK YOUR SHIFT", "work:retail"], [9.0, -3.2, "MILK, CHEESE AND EGGS", "aisle:dairy"], [-4.6, -5.9, "BREAD AND CAKES", "aisle:bread"], [-1.0, -5.9, "DRINKS", "aisle:drinks"], [7.9, 2.9, "FRUIT AND VEG", "aisle:veg"], [6.9, -5.9, "MEAT AND FISH", "aisle:meat"], [6.4, 6.2, "FREEZER", "aisle:frozen"], [-8.6, -5.9, "READY TO EAT", "aisle:ready"], [-5.2, -2.8, "TINS, PASTA AND RICE", "aisle:tins"], [-1.6, -2.8, "BAKING", "aisle:baking"], [2.0, -2.8, "CRISPS AND SWEETS", "aisle:snacks"], [-9.4, -1.6, "HOMEWARE", "aisle:home"], [5.5, -2.8, "HOMEWARE", "aisle:home"], [-8.0, 5.6, "SELF-CHECKOUT", "till"], [1.2, 4.7, "PAY AT THE TILL", "till"], [4.9, 4.5, "TALK TO PRIYA", "friend:priya"]]],
	counter = [[8, 7], "d9e4e0", "12:d8cdbb", [["counter", 0, -1.6, 0], ["shelfr", -2.65, -3.2, 0], ["shelfr", 0, -3.2, 0], ["shelfr", 2.65, -3.2, 0], ["stand", -3, 1.2, 0], ["plant", 3.4, 2.6, 0]], [[0, -2.4, 180, "idle", "clerk"]], []],
	eatery = [[9, 8], "ffe9c9", "12:e7c9a0", [["counter", 0, -2.2, 0], ["fryer", -2.6, -3.5, 0], ["fryer", 1.6, -3.5, 0], ["diner", -3, 1, 0], ["diner", 3, 1, 0], ["poster", 0, -3.9, 0]], [[0, -3.0, 180, "idle", "clerk"], [-3.6, 1, 270, "sit", ""]], []],
	office = [[9, 8], "dfe3ea", "10:59648c", [["deskpc", -2.4, -1.2, 0], ["deskpc", 2.4, -1.2, 0], ["plant", -3.9, 2.9, 0], ["plant", 3.9, 2.9, 0], ["board", 0, -3.9, 0], ["shelf", 4.1, -2.4, 270]], [[-2.4, -2.0, 180, "type", "clerk"], [2.4, -2.0, 180, "type", ""]], []],
	college = [[18, 12], "e8dcc0", "11:b08458", [["board", 0, -5.9, 0], ["lectern", 0, -4.2, 0], ["pupil", -5, -1.6, 0], ["pupil", -1.8, -1.6, 0], ["pupil", 1.8, -1.6, 0], ["pupil", 5, -1.6, 0], ["pupil", -5, 1, 0], ["pupil", -1.8, 1, 0], ["pupil", 1.8, 1, 0], ["pupil", 5, 1, 0], ["shelf", -8.7, -2, 90], ["shelf", -8.7, 0, 90], ["noticeb", 8.8, 1.5, 270], ["plant", 8, -5, 0]], [[0, -4.9, 180, "talk", ""], [-5, -.9, 0, "sit", ""], [1.8, -.9, 0, "sit", ""], [5, 1.7, 0, "sit", ""]], [[-1.8, 2.6, "GO TO CLASS", "class"], [2.4, -4.2, "ENROL / COURSES", "enrol"], [5.4, 2.6, "SIT THE EXAM", "exam"], [7.9, 1.5, "RANKINGS BOARD", "board"], [-3.2, -4.2, "WORK YOUR SHIFT", "work:school"]]],
	library = [[17, 12], "cdb48c", "11:7a5230", [["bookw", -6, -5.5, 0], ["bookw", -2.6, -5.5, 0], ["bookw", .8, -5.5, 0], ["bookw", 4.2, -5.5, 0], ["bookw", -8.2, -2, 90], ["bookw", -8.2, 1.6, 90], ["ltable", -3.6, -1, 0], ["ltable", 1.2, -1, 0], ["ltable", -3.6, 2.2, 0], ["counter", 6.2, .4, 270], ["rug", -1.2, 3.6, 0], ["plant", 7.4, 4.8, 0], ["lamp", 7.4, -4.6, 0]], [[7.1, .4, 90, "read", "mags"], [-3.6, -1.9, 180, "read", ""], [1.8, .1, 0, "read", ""]], [[1.2, 1.4, "STUDY", "library"], [-2.6, -4.2, "THE MUSEUM", "museum"], [4.9, .4, "TALK TO MAGS", "friend:mags"]]],
	casino = [[26, 18], "5a1226", "10:7d1830", [["slotm", -8.6, -5.6, 0], ["slotm", -7.2, -5.6, 0], ["slotm", -5.8, -5.6, 0], ["slotm", -4.4, -5.6, 0], ["slotm", -3.0, -5.6, 0], ["slotm", 9.3, 1.2, 270], ["slotm", 9.3, 2.6, 270], ["slotm", 9.3, 4.0, 270], ["pillar", -2.6, -1.8, 0], ["pillar", 4.2, 3.6, 0], ["pillar", -7.6, .8, 0], ["pillar", 4.4, -5.8, 0], ["rug", 1.6, 5.4, 0], ["roul", 1.6, -2.4, 0], ["bjt", -4.6, .8, 0], ["bjt", 6.6, .8, 0], ["bar", 7.6, -5.2, 0], ["cage", -9.4, 3, 90], ["plant", -9, 6.5, 0], ["plant", 9, 6.5, 0], ["chand", 0, 0, 0]], [[1.6, -3.9, 180, "idle", ""], [-4.6, -.4, 180, "idle", ""], [6.6, -.4, 180, "idle", ""], [2.9, -1.1, 330, "cheer", ""], [7.6, -6.2, 180, "idle", ""], [-1.6, 3.6, 200, "idle", "vinny"]], [[-.8, -3.0, "ROULETTE", "casino:roulette"], [4.4, -.2, "CRAPS", "casino:craps"], [-5.6, .5, "BLACKJACK", "casino:blackjack"], [-.6, 2.3, "BLACKJACK", "casino:blackjack"], [-5.4, 4.7, "BACCARAT", "casino:baccarat"], [4.2, 4.6, "HOLD'EM", "casino:poker"], [10.4, 8.2, "VIP TABLE", "vip"], [-10.6, 4.4, "THE CAGE", "cage"], [2.6, 7.4, "WORK YOUR SHIFT", "work:casino"], [-1.6, 6.4, "TALK TO VINNY", "friend:vinny"]]],
	pub = [[12, 9], "4a2f28", "11:5e3a22", [["bar", 0, -3.0, 0], ["diner", -4.2, 1.2, 0], ["diner", 4.2, 1.2, 0], ["pool", -.2, 1.6, 0], ["poster", 0, -4.4, 0], ["lamp", 5.4, -3.8, 0]], [[0, -4.0, 180, "idle", "clerk"], [-4.9, 1.2, 270, "sit", ""], [1.8, -1.7, 0, "talk", ""], [2.6, -1.6, 60, "smoke", ""]], [[0, -1.6, "ORDER", "shop:pub"], [-4.55, -2.2, "THE CORNER BY THE FIRE", "gigpub"], [-.2, 3.0, "PLAY POOL", "poolbet"], [2.4, -.6, "PICK A FIGHT", "barfight"]]],
	club = [[14, 11], "2a1050", "12:4a2a8a", [["bar", -3.6, -4.2, 0], ["dj", 3.6, -4.4, 0], ["plant", -6.2, 4.4, 0]], [[3.6, -5.2, 180, "dance", ""], [1.0, .4, 40, "dance", ""], [2.4, 1.4, 200, "dance", ""], [-.4, 1.8, 120, "dance", ""], [3.8, -.4, 260, "dance", ""], [-3.6, -5.1, 180, "idle", "clerk"]], [[1.6, 2.8, "DANCE", "dance"], [2.0, -1.9, "THE STAGE", "gigneon"]]],
	gym = [[12, 9], "3a3f55", "10:23263a", [["weights", -3.8, -2, 0], ["weights", -1.2, -2, 0], ["tread", 2.0, -2.4, 0], ["tread", 3.8, -2.4, 0], ["bagp", 4.6, 1.6, 0], ["poster", 0, -4.4, 0]], [[-1.2, -1.2, 180, "lift", ""], [3.8, -2.4, 0, "run", ""], [4.6, 2.8, 0, "guard", ""], [-5, 3, 120, "idle", "clerk"]], [[-3.8, -.4, "LIFT WEIGHTS", "train:strength"], [2.0, -.9, "TREADMILL", "train:fitness"], [3.4, 1.6, "HEAVY BAG", "train:brawling"], [-1.6, 3.4, "WORK YOUR SHIFT", "work:pt"]]],
	police = [[10, 8], "a9b4c6", "12:8d98b0", [["counter", 0, -1.6, 0], ["noticeb", 0, -3.9, 0], ["bench", -3.8, 2, 90], ["bench", 3.8, 2, 270]], [[0, -2.5, 180, "idle", "okafor"], [-3.8, 2, 270, "sad", ""]], [[0, -.4, "TALK TO SGT. OKAFOR", "friend:okafor"], [2.2, -.6, "PAY OFF CAUTION", "caution"]]],
	hospital = [[14, 10], "e6f2f2", "12:cfe0e2", [["ward", -5, -3.4, 0], ["ward", -2, -3.4, 0], ["ward", 1, -3.4, 0], ["ward", 4, -3.4, 0], ["counter", 4.4, 1.6, 270], ["bench", -6.4, 2.2, 90]], [[-3.4, -2.6, 250, "talk", ""], [5.4, 1.6, 90, "type", ""], [-6.4, 2.2, 270, "sad", ""]], [[3.2, 1.6, "WORK YOUR SHIFT", "work:health"], [-1.4, 1.6, "GET PATCHED UP", "heal"]]],
	docks = [[18, 13], "6d7a8c", "2:9aa3b0", [["crate", -6, -4, 0], ["crate", -3.6, -4.2, 20], ["crate", -5, -1.8, 10], ["crate", 5, -4, 0], ["crate", 6.8, -2, 30], ["crate", 3, 3.6, 0]], [[-1, -2, 180, "lift", ""], [3, 0, 90, "phone", ""]], [[0, 1, "WORK YOUR SHIFT", "work:docks"]]],
	dealer = [[16, 10], "e4e9f0", "12:c4ccd8", [["deskpc", 5.4, -2.6, 0], ["plant", 7.2, -4.2, 0], ["plant", -7.2, -4.2, 0]], [[5.4, -3.5, 180, "type", "clerk"]], [[5.4, -1.2, "BUY A CAR", "cars"], [-1.5, -3.4, "WORKSHOP", "workshop"], [-4.4, -3.4, "WORK YOUR SHIFT", "work:garage"]]]}

const SHOPS := { # place -> [set, wall override, points]
	chippy = ["eatery", "bfe6e2", [[0, -.9, "ORDER FOOD", "shop:chippy"], [2.6, -1.0, "WORK YOUR SHIFT", "work:kitchen"], [-2.6, -1.0, "SELL YOUR CATCH", "catch"]]], cafe = ["eatery", "e2c7a4", [[0, -.9, "ORDER", "shop:cafe"], [2.6, -1, "BUSINESS", "biz:cafe"]]], kebab = ["eatery", "ffd9b0", [[0, -.9, "ORDER FOOD", "shop:kebab"], [2.6, -1, "BUSINESS", "biz:kebab"]]],
	offie = ["counter", "f3d9d9", [[0, -.4, "BUY DRINKS", "shop:offie"]]], hardware = ["counter", "cfe3cf", [[0, -.4, "BUY TOOLS", "shop:hardware"]]], pawn = ["counter", "fff0c0", [[0, -.4, "SELL GOODS", "pawn"]]], vape = ["counter", "d9c4f0", [[0, -.4, "BUY SOMETHING", "shop:vape"], [2.4, 1, "BUSINESS", "biz:vape"]]], phones = ["counter", "cfe0f0", [[0, -.4, "LOOK AT PHONES", "phoneshop"]]], cycles = ["counter", "d0e4da", [[0, -.4, "BIKES AND SCOOTERS", "bikeshop"]]], news = ["counter", "f0e6cf", [[0, -.4, "BUY SOMETHING", "shop:news"], [2.4, .6, "BUY A NEWSPAPER", "paper"]]], launderette = ["counter", "cfe0ff", [[0, -.4, "BUSINESS", "biz:launderette"], [2.4, 1, "WASH CLOTHES", "wash"]]],
	barber = ["counter", "ffd6d6", [[1.5, -.5, "HAIR & BEARD", "style:hair"], [2.4, 1, "BUSINESS", "biz:barber"]]], clothes = ["counter", "f0e2f4", [[0, -.4, "NEW OUTFIT", "style:clothes"]]], furniture = ["counter", "ffe6cf", [[0, -.4, "ABOUT FURNITURE", "furnhelp"]]],
	estate = ["office", "dcebdc", [[-2.4, .2, "HOMES FOR SALE", "estate"], [2.4, .2, "TALK TO TOBIAS", "friend:tobias"], [0, 2, "MY PORTFOLIO", "portfolio"], [-3.0, 2.2, "WORK YOUR SHIFT", "work:homes"]]], bank = ["office", "d4dcf2", [[-2.4, .2, "BANKING", "bank"], [2.4, .2, "BUSINESSES FOR SALE", "bizlist"], [-1.2, 1.4, "WORK YOUR SHIFT", "work:bank"]]], jobs = ["office", "d0ecea", [[-2.4, .2, "FIND A JOB", "jobs"]]],
	law = ["office", "ddd0c2", [[-2.4, .2, "WORK YOUR SHIFT", "work:law"]]], tech = ["office", "23264a", [[-2.4, .2, "WORK YOUR SHIFT", "work:tech"]]]}


## how each place is dressed: [wall pattern, colour, colour 2], [floor pattern, colour, colour 2], [fabric, fabric 2, wood, cabinets, accent, dark], light, extra furniture (or a full list after "=")
const DRESS := {
	costless = [[0, "dfe8ec", "000000"], [22, "cdd5d8", "bcc8cd"], ["3f86ae", "e9e6dc", "b9c2c8", "3a4d60", "c9484f", "34383e"], "striplight", [["stand", 8.4, 1.6, 0], ["stand", 6.9, 2.8, 0], ["boxes", 9.9, 6.4, 0], ["boxes", -10.2, 6.6, 0], ["fridge", -9.2, -7.05, 0], ["fridge", 7.6, -7.05, 0], ["shelfr", -10.7, -4.6, 90], ["shelfr", -10.7, -1.9, 90], ["shelfr", -10.7, .8, 90], ["stand", -10.3, 3.0, 90], ["shelfr", 10.65, 1.6, 270], ["noticeb", -5.6, 7.43, 180], ["flowers", 3.0, 6.8, 180], ["crate", -9.6, 5.0, 12]]],
	counter = [[0, "c9d6da", "000000"], [23, "d8cdbb", "b9ab94"], ["4f7f94", "d8c8a8", "b98a58", "dfe4e2", "e0a94a", "4a3a30"], "striplight", []],
	eatery = [[4, "e2c7a4", "eef0ea"], [22, "e9dcc4", "7f9a9c"], ["b5504a", "e4d3b0", "a87a4a", "dfe4e2", "e0a94a", "3a2f28"], "pendant", [["plant_m", -4.1, 3.2, 0], ["plant_m", 4.1, 3.2, 0], ["noticeb", -4.45, -1.4, 90], ["fridge", 4.1, -2.2, 270]]],
	office = [[0, "cfdbe2", "000000"], [21, "5f7486", "000000"], ["3f6f8f", "cfd6da", "b08a5e", "e9ecee", "e0a94a", "2f343a"], "striplight", [["bench", 0, 2.6, 180], ["plant_m", 0, -3.2, 0], ["shelf_cu", -4.2, .8, 90], ["noticeb", 4.45, .8, 270], ["shelf", -3.0, -3.7, 0], ["clock", 3, -3.95, 0], ["arm", 3.8, 1.7, 270]]],
	college = [[3, "a9bfc4", "000000"], [20, "b58a5a", "000000"], ["4f7f94", "d98a4a", "b98a58", "dfe4e2", "e0a94a", "4a3a30"], "striplight", [["shelf_cu", -8.7, 2.4, 90], ["lamp_a", 7.9, 4.6, 0], ["pupil", -5, 3.4, 0], ["pupil", 5, 3.4, 0], ["shelf_cu", 8.7, -1.6, 270], ["shelf", 8.6, -3.4, 270], ["tank", -7.6, -5.6, 0], ["cabinet_g", 5.4, -5.65, 0], ["pic_3", -5, -5.95, 0], ["clock", 3.2, -5.95, 0], ["plant_m", -8.3, 5.2, 0]]],
	library = [[3, "2f5058", "000001"], [24, "8a5a34", "000000"], ["2f5a5f", "d9c9a4", "7a4e2e", "dfe4e2", "c0a060", "2a1d15"], "pendant", [["arm_w", -1.9, 4.3, 90], ["arm_w", -.2, 4.6, 180], ["plant", -7.6, 4.9, 0]]],
	casino = [[6, "3a2038", "000001"], [27, "38203f", "6f5034"], ["7a2f4a", "c0a060", "4a2c1e", "2a1a30", "c0a060", "1d1614"], "chand", [["sofa_ch", -4.0, 6.6, 180], ["sofa_ch", 4.4, 6.6, 180], ["coffee_g", -4.0, 5.3, 0], ["slotm", 9.3, -.4, 270], ["slotm", -9.3, -.6, 90], ["slotm", -9.3, -1.9, 90], ["pic_por", -1.2, -7.4, 0], ["pic_abs", 1.6, -7.4, 0], ["pic_por", 4.4, -7.4, 0], ["backbar", 7.6, -7.2, 0], ["lamp_a", 9.2, -2.2, 270], ["arm_w", 8.9, -3.3, 270]]],
	pub = [[3, "5a2f34", "000001"], [27, "5f2c30", "8f6238"], ["6a2f3a", "c9a86a", "6b4326", "4a5f58", "c0a060", "2a1a12"], "pendant", [["backbar", 0, -4.24, 0], ["fire_s", -4.6, -4.0, 0], ["diner", -4.2, 3.2, 0], ["diner", 4.2, 3.2, 0], ["dartb", 4.9, -1.2, 270], ["pic_por", -5.8, 1.0, 90]]],
	club = [[10, "23203f", "000001"], [22, "2a2a4a", "1d1d36"], ["4a2f8a", "2f2f4a", "2a2a3a", "2a2a4a", "4ac0cf", "15151f"], "", [["sofa_ch", -6.4, 1.4, 90], ["sofa_ch", -6.4, -1.2, 90], ["sofa_ch", 6.4, 1.4, 270], ["sofa_ch", 6.4, 3.8, 270], ["coffee_g", -5.2, 1.4, 90], ["coffee_g", 5.2, 1.4, 90], ["coffee_g", -5.2, -1.2, 90], ["backbar", -3.6, -5.24, 0], ["poster", 0.4, -5.4, 0], ["pillar", -2.6, 3.4, 0], ["pillar", 2.8, 3.4, 0], ["plant", 6.2, -4.6, 0]]],
	gym = [[9, "5f6c78", "000000"], [26, "6a727a", "000000"], ["b5404a", "3a3f48", "8a8f98", "3a3f48", "4ac0cf", "23252b"], "striplight", [["bike_x", 5.4, -2.4, 0], ["bike_x", 5.4, -.7, 270], ["mirror_3", -4.9, -4.0, 0], ["mirror_3", 1.9, -4.1, 0], ["bench", -5.6, .6, 90], ["weights", -3.6, 2.2, 90], ["counter", -4.0, 3.9, 180], ["shelf_cu", -5.7, -2.2, 90], ["bagp", 2.4, 3.4, 0], ["plant_m", 5.4, 3.9, 0]]],
	police = [[4, "a9bccb", "c4d0d8"], [22, "bcc6ce", "a4b0ba"], ["3f5f8a", "8fa0ae", "8a8f98", "4a5f7a", "e0c24a", "2f343a"], "striplight", [["noticeb", -4.9, -.4, 90], ["plant_x", 4.4, 3.4, 0], ["shelf_cu", 3.9, -3.75, 0], ["deskpc", -3.4, -2.6, 0], ["shelf", 2.4, -3.7, 0], ["poster_b", 4.9, .4, 270], ["coffee_w", 0, 2.1, 0], ["boxes", -4.4, -3.6, 0], ["clock", 2.2, -3.95, 0]]],
	hospital = [[4, "d5e6ea", "e9f2f3"], [23, "cfe0e2", "a9c8cc"], ["5fa8b4", "9fd0d8", "c9d2d4", "eef2f2", "4ab0b8", "4a555c"], "striplight", [["plant_m", 6.4, 4.2, 0], ["noticeb", 5.4, -4.9, 0], ["basin", 6.4, -2.4, 270], ["bench", -1.6, 4.4, 180], ["bench", 3.2, 4.4, 180], ["coffee_w", -4.8, 2.2, 90], ["ward", -5, .4, 0], ["ward", -2.2, .4, 0], ["shelf_cu", 6.75, -.6, 270], ["plant_m", -6.4, 4.2, 0], ["poster_b", -6.95, .4, 90], ["clock", -.5, -4.95, 0]]],
	docks = [[9, "6f7f8a", "000000"], [26, "8a939a", "000000"], ["3f5f7a", "b9ab90", "a5804f", "5a6a74", "d97a4a", "34383e"], "striplight", [["crate", -7.9, 1.6, 0], ["crate", -7.7, 3.4, 8], ["crate", 7.4, 3.8, 15], ["crate", 7.9, 1.6, 0], ["boxes", -4.2, 4.4, 0], ["boxes", 1.2, -5.6, 0], ["toolwall", 1.0, -6.4, 0], ["shelfr", -7.2, -6.2, 0], ["shelfr", -4.5, -6.2, 0], ["shelfr", 5.4, -6.2, 0], ["shelfr", 8.0, -6.2, 0], ["deskpc", -6.8, 5.0, 180], ["noticeb", -8.9, -1.6, 90], ["bike_x", 8.2, 5.6, 270], ["crate", 4.6, 3.9, 95], ["shoes", -3.4, 6.2, 180], ["hooks", -3.4, 6.4, 180], ["bench", 5.2, 5.8, 180]]],
	dealer = [[0, "d4dde2", "000000"], [25, "e4e8ea", "aab6bc"], ["3f6f8f", "cfd6da", "8a8f98", "e9ecee", "e0a94a", "2f343a"], "striplight", [["sofa_3", -6.9, 2.2, 90], ["coffee_g", -5.6, 2.2, 90], ["lamp_a", -7.1, 4.0, 90], ["poster_b", 0, -4.95, 0], ["poster_a", -3, -4.95, 0], ["shelf_cu", 7.75, .6, 270], ["bench", 7.6, 3.0, 270], ["plant_m", 7.3, 4.4, 0], ["cabinet_g", 3.0, -4.65, 0]]],
	chippy = [[8, "9fd0cc", "bfe0dc"], [22, "e9efec", "4f8f94"], ["3f8f94", "f0e6cc", "b98a58", "dfe4e2", "e0a94a", "3a4a50"], "pendant", []],
	cafe = [[3, "c98f5f", "000001"], [20, "9a6c42", "000000"], ["7a4f34", "e4d3b0", "8a5a34", "dfe4e2", "5f9a7a", "33241a"], "pendant", ["=", ["counter", 0, -2.2, 0], ["k_open", -3.2, -3.66, 0], ["k_open", -2.6, -3.66, 0], ["k_sink", -1.8, -3.66, 0], ["k_open", 1.2, -3.66, 0], ["k_open", 1.8, -3.66, 0], ["k_unit2", 2.4, -3.66, 0], ["diner", -3, 1, 0], ["diner", 3, 1, 0], ["table_s", 0, 1.4, 0], ["plant_m", 4.0, 3.2, 0], ["shelf", 4.2, -1.4, 270], ["arm_w", -3.7, 3.0, 90], ["record", 3.9, -3.2, 270]]],
	kebab = [[8, "e0a45a", "ecd0a0"], [22, "e4d6b8", "b5504a"], ["b5404a", "e4d3b0", "a87a4a", "dfe4e2", "e0a94a", "3a2f28"], "striplight", []],
	offie = [[0, "a9b8c4", "000000"], [23, "bdb8ac", "9a958a"], ["3f6f8f", "d8c8a8", "8f979d", "5a6a74", "c9484f", "34383e"], "striplight", ["=", ["counter", 0, -1.6, 0], ["shelfr", -2.65, -3.2, 0], ["shelfr", 0, -3.2, 0], ["shelfr", 2.65, -3.2, 0], ["fridge", -3.6, .8, 90], ["shelfr", 3.7, .8, 270], ["boxes", 3.4, 2.9, 180], ["stand", -3.2, 2.8, 0]]],
	hardware = [[10, "7a6a52", "000000"], [20, "8f7452", "000000"], ["3f6f5a", "d8c8a8", "a5804f", "5a6a5f", "d97a4a", "3a332a"], "striplight", ["=", ["counter", 0, -1.6, 0], ["toolwall", -2.5, -3.35, 0], ["toolwall", 0, -3.35, 0], ["toolwall", 2.5, -3.35, 0], ["shelfr", -3.7, .4, 90], ["shelfr", 3.7, .4, 270], ["boxes", -3.2, 2.7, 0], ["crate", 3.0, 2.6, 8]]],
	pawn = [[1, "a9905a", "9a8350"], [27, "4f3f34", "8a7040"], ["6a2f3a", "d8c8a8", "7a5232", "4a5f58", "c0a060", "2a1f16"], "lamp_c", ["=", ["counter", 0, -1.6, 0], ["shelfr", -2.65, -3.2, 0], ["cabinet_g", 0, -3.2, 0], ["shelfr", 2.65, -3.2, 0], ["pawncase", -3.6, .3, 90], ["pawncase", 3.6, .3, 270], ["console", 3.4, 2.4, 270], ["guitar", -2.6, 2.7, 60], ["tv_unit", -.6, .9, 180], ["bike_x", -3.5, 2.4, 0]]],
	phones = [[0, "d4dfe8", "000000"], [25, "e4e8ea", "aab6bc"], ["3f7fa8", "cfd6da", "8a8f98", "e9ecee", "4ac0cf", "2f343a"], "striplight", ["=", ["counter", 0, -1.6, 0], ["shelf_cu", -2.6, -3.25, 0], ["cabinet_g", 0, -3.2, 0], ["shelf_cu", 2.6, -3.25, 0], ["plinth", -3.0, 1.0, 0], ["pawncase", 3.6, .3, 270], ["poster_b", -3.95, .4, 90], ["plant_m", 3.4, 2.7, 0], ["poster_a", 3.95, 2.0, 270]]],
	cycles = [[9, "7d8f8a", "000000"], [20, "8f7452", "000000"], ["3f6f5a", "d8c8a8", "a5804f", "5a6a5f", "d97a4a", "33302a"], "striplight", ["=", ["counter", 0, -1.6, 0], ["toolwall", -2.5, -3.35, 0], ["toolwall", 0, -3.35, 0], ["toolwall", 2.5, -3.35, 0], ["shelfr", 3.7, .4, 270], ["boxes", 3.0, 2.7, 0], ["ride:bike", -3.0, 1.6, 0], ["ride:bike2", -2.2, 1.6, 0], ["ride:scoot", -1.4, 1.7, 0]]],
	news = [[0, "d9d2c0", "000000"], [22, "d6cfbe", "b9ab94"], ["3f6f9e", "e4d8bc", "a5804f", "dfe4e2", "c9484f", "34383e"], "striplight", ["=", ["counter", 0, -1.6, 0], ["shelfr", -2.65, -3.2, 0], ["shelfr", 0, -3.2, 0], ["shelfr", 2.65, -3.2, 0], ["stand", -3.2, .4, 90], ["stand", 3.3, 1.9, 270], ["fridge", -3.6, 2.6, 90], ["shelfr", 3.7, -.4, 270]]],
	vape = [[10, "3a4a5f", "000001"], [26, "8a93a0", "000000"], ["8f6be0", "4ac0cf", "8a8f98", "2f3a4a", "e07ab0", "1d2028"], "pendant", ["=", ["counter", 0, -1.6, 0], ["vapecab", -2.6, -3.15, 0], ["vapecab", 0, -3.15, 0], ["vapecab", 2.6, -3.15, 0], ["sofa_3", -3.3, 1.2, 90], ["coffee_g", -2.0, 1.2, 90], ["console", 3.4, .6, 270], ["plant_m", 3.4, 2.7, 0], ["poster", 3.9, 1.8, 270]]],
	launderette = [[4, "b9d6da", "e4eeee"], [22, "e6ecec", "8fb0b8"], ["3f8fa4", "e0a94a", "b9c2c8", "dfe4e2", "e08a5a", "4a5a64"], "striplight", ["=", ["counter", 0, -1.6, 0], ["washer", -3.6, -3.1, 0], ["washer", -2.8, -3.1, 0], ["washer", 3.6, -3.1, 0], ["washer", 2.8, -3.1, 0], ["washer", 3.6, -.6, 270], ["washer", 3.6, .2, 270], ["washer", 3.6, 1.0, 270], ["washer", 3.6, 1.8, 270], ["washer", -3.6, .2, 90], ["washer", -3.6, 1.0, 90], ["washer", -3.6, 1.8, 90], ["bench", 0, 1.2, 0], ["laundry", 1.5, 1.3, 0], ["laundry", -2.6, 2.7, 0]]],
	barber = [[4, "2f4f66", "dfe6e8"], [22, "e9ecea", "2f3a44"], ["b5404a", "e9e4d6", "6b4326", "dfe4e2", "c0a060", "1f2226"], "pendant", ["=", ["counter", 1.5, -1.6, 0], ["shelfr", 1.6, -3.2, 0], ["barberm", -3.7, -2.0, 90], ["barberm", -3.7, 0, 90], ["barberm", -3.7, 2.0, 90], ["barberc", -2.3, -2.0, 270], ["barberc", -2.3, 0, 270], ["barberc", -2.3, 2.0, 270], ["bench", 3.6, 1.0, 270], ["plant", 3.4, 2.9, 0], ["coffee_w", 2.4, 1.0, 90]]],
	clothes = [[6, "c9d9de", "000000"], [24, "b98a58", "000000"], ["2f5f7a", "d9c9a4", "b98a58", "e9ecee", "d98a6a", "2f343a"], "pendant", ["=", ["counter", -1.9, -1.8, 0], ["rail", -3.0, -3.2, 0], ["rail", -1.6, -3.2, 0], ["rail", -.2, -3.2, 0], ["rail", -3.6, .4, 90], ["rail", -3.6, 1.8, 90], ["shelf_t", -1.6, 1.4, 0], ["dummy", -.3, 2.6, 180], ["dummy", -2.6, 2.7, 160], ["mirror_3", 2.5, -3.0, 0], ["plinth", 2.5, -.7, 0], ["rug_r", 2.5, -.7, 0], ["plant", 3.5, 2.8, 0], ["arm", 3.4, 1.5, 270], ["lamp_a", 3.6, -2.0, 270]]],
	furniture = [[0, "dfe6e6", "000000"], [20, "c49a68", "000000"], ["2f6f80", "d9c9a4", "b98a58", "dfe4e2", "e0a94a", "3a3028"], "pendant", ["=", ["counter", 0, -1.6, 0], ["shelf_cu", -3.0, -3.25, 0], ["shelf", -1.4, -3.3, 0], ["cabinet_g", 1.4, -3.2, 0], ["wardrobe", 3.0, -3.1, 0], ["sofa_3", -3.4, .9, 90], ["coffee_w", -2.1, .9, 90], ["lamp_a", -3.5, 2.7, 90], ["bed2", 3.0, 1.0, 270], ["lamp_n", 3.7, -.2, 270], ["plant_m", -3.5, -1.0, 0]]],
	estate = [[0, "cfe0d8", "000000"], [21, "5f7a74", "000000"], ["3f7f74", "cfd6da", "b98a58", "e9ecee", "d98a4a", "2f343a"], "pendant", [["noticeb", -4.4, .6, 90], ["sofa", 3.7, 1.0, 270], ["plant_m", 0, -2.9, 0]]],
	bank = [[3, "8fa6b8", "000001"], [25, "e2e6e8", "9fb0ba"], ["2f4a6a", "c0a060", "6b4326", "e9ecee", "c0a060", "2a1d15"], "chand", ["=", ["cage", 0, -3.4, 0], ["deskpc", -2.7, -1.2, 0], ["deskpc", 2.7, -1.2, 0], ["bench", 0, 2.6, 180], ["safe", 4.0, -3.5, 0], ["safe", 3.2, -3.5, 0], ["plant", -3.9, 2.9, 0], ["plant", 3.9, 2.9, 0], ["shelf", 4.2, -2.0, 270], ["arm_w", -3.9, .9, 90], ["arm_w", 3.9, .9, 270], ["clock", 2.6, -3.95, 0], ["pic_por", -4.45, 2.0, 90], ["rug", 0, .7, 0], ["cabinet_g", -4.15, -2.4, 90]]],
	law = [[3, "4a5f5a", "000001"], [24, "7a4e2e", "000000"], ["4a2f2a", "c9b48c", "6b4326", "dfe4e2", "c0a060", "2a1d15"], "pendant", [["bookw", -2.7, -3.6, 0], ["arm_w", 0, 2.6, 180], ["cabinet_g", 4.2, .8, 270]]],
	tech = [[10, "3a4656", "000001"], [21, "3a4454", "000000"], ["4ac0cf", "2f3a4a", "8a8f98", "2a303a", "e07ab0", "1d2028"], "striplight", [["bean", -1.0, 2.4, 160], ["bean", 1.0, 2.6, 200], ["console", 4.0, 1.0, 270], ["poster", 0, -3.9, 0], ["shelf_cu", -4.1, 1.0, 90]]]}
## the people who stand somewhere else once a shop has its own layout
const MOVE := {pub = [[0.4, -3.68, 180, "idle", "clerk"], [-4.9, 1.2, 270, "sit", ""], [1.8, -1.7, 0, "talk", ""], [2.6, -1.6, 60, "smoke", ""]], clothes = [[-1.9, -2.55, 180, "idle", "clerk"]], barber = [[1.5, -2.4, 180, "idle", "clerk"], [-1.6, -2.0, 90, "use", ""]]}
const SPOT := {clothes = [[-1.9, -.7, "NEW OUTFIT", "style:clothes"], [2.5, .5, "TRY SOMETHING ON", "style:clothes"]]}
const STAGE := {clothes = Vector3(2.5, .16, -.7), barber = Vector3(-.6, 0, .6)}

const COIN := {slotm = ["FRUIT MACHINE", "fruit"], claw = ["GRABBER", "claw"], arcade = ["ARCADE MACHINE", "retro"], console = ["ARCADE MACHINE", "video"], pinball = ["PINBALL", "pin"], pusher = ["COIN PUSHER", "pusher"], pusher10 = ["10P PUSHER", "pusher10"], hoops = ["HOOPS", "hoops"], skee = ["LANE ROLLER", "skee"], punchb = ["PUNCH BAG", "punch"], airh = ["AIR HOCKEY", "airh"], dancem = ["DANCE MACHINE", "dance"], guitarc = ["GUITAR GAME", "guitar"], vrpod = ["VR POD", "vr"], dartb = ["DARTS", "darts"], shootr = ["LAST BUS TO WYKE", "shoot"], racer = ["NIGHT COAST", "race"], whack = ["WHACK-A-CRAB", "whack"], quizm = ["QUIZ MACHINE", "quiz"], changem = ["CHANGE MACHINE", "change"]}
var pts := []       # {pos, label, act, r, room}
var folk := {}      # role -> Human
var size := Vector2(6, 6)
var key := ""
var style := ""     # what sort of person lives here
var body: StaticBody3D
var spawn := Vector3.ZERO
var people := []
var layout := []; var quilts := []; var guitar: MeshInstance3D
var plan: Plan
var sides := []     # {n, at, v, nodes, cut}: one side of one room, which can drop out of the way
var mat: ShaderMaterial
var hi := 2.7
var own := -1 # whose own home this is, if it is his
var stage = null; var whose := -1; var robbing := false
var front: MeshInstance3D # the front door's leaf, which swings
var lid: MeshInstance3D # the ceiling: only there when the camera is under it
var shades := []    # ceiling lights, put away when they would hang in front of the camera

static func has(k: String) -> bool: return SETS.has(k) or SHOPS.has(k) or Trades.has(k) or Grand.has(k)
var way := Vector3(0, 0, 1) # from where he stands once in, back towards the door he came by
var at := 0         # which one of its kind: the second bakery is not the first bakery
static func friend_look(k: String) -> Dictionary: var l := Look.default(); l.detail = 0; l.top_col2 = 7; l.merge(DB.FRIENDS[k].look, true); return l
static func foot(k: String) -> Vector2: return Plan.foot(k)

func build(k: String, tier := 0, lay := [], burgle := false, who := -1) -> void:
	key = k; robbing = burgle; body = StaticBody3D.new(); body.collision_layer = 1; add_child(body); mat = Mats.named("street_in").duplicate(); mat.set_shader_parameter("signs", load("res://assets/street/boards.png")); mat.set_shader_parameter("foot", 1.0)
	whose = who
	if k == "home": _home(tier, lay, burgle, who)
	elif Grand.has(k): _grand(k); crowd = Crowd.make(self)
	else: _shop(k); crowd = Crowd.make(self)
	spawn = Vector3(0, 0, size.y / 2 - 1.2); pts.append({pos = Vector3(0, 0, size.y / 2 - .6), label = "LEAVE", act = "exit", r = 1.0}); see(World.IN + Vector3(0, 6, size.y), World.IN + spawn, 9.0)

func _pal(c: Array) -> void: var o := []; for q in c: o.append(Color(q)); mat.set_shader_parameter("pal", o)
func _home(tier: int, lay: Array, burg: bool, who: int) -> void:
	if who == -3: hi = 2.15
	plan = Plan.home(tier, who, style); size = plan.size; if who == -2: plan.hang = plan.hang.filter(func(q): return not (q[2] as String).begins_with("poster") and q[2] != "clock")
	if lay.is_empty() and who >= 0: plan.ease()
	_pal(plan.pal.c); layout = (lay if lay.size() > 0 else plan.lay).duplicate(true); if lay.size() > 0: plan._walkable(layout) # his own things, wherever he has put them
	var night := G.is_night()
	for i in plan.rooms.size():
		var R: Dictionary = plan.rooms[i]; var kd: String = {bed2 = "bed", kitchen = "kitchen", bath = "bath", bed = "bed"}.get(R.k, "living"); var wl: Array = plan.pal[kd]; var fl: Array = plan.pal["f_" + kd]; if R.k == "study": wl = plan.pal.bed
		_floor(R.r, fl, R.hole)
		for s in 4: if R.k != "studio" or R.ext[s]: _side(i, R, s, wl)
	if tier == 0 and who != -3: _carve()
	robbing = burg; _boxes(); _things(burg); _hangings(night)
	if not burg and own != -1: Hung.dress(self, own); Charger.near_bed(self)
	if burg: _loot(tier)

var fronts_ := []; var spin_: MeshInstance3D ## shopfronts standing indoors, and the big wheel
func _grand(k: String) -> void: ## one of the city's big ones, several rooms of it
	var g := Grand.lay(k, at); size = g.size; hi = g.hi; plan = Plan.new(); plan.size = size; _pal(g.pal); Grand.rooms(self, g); layout = g.f + g.lamps.map(func(q): return [q[0], q[1], q[2], 0]); _boxes(); _things(false); _hangings(false)
	for p in g.pts: pts.append({pos = Vector3(p[0], 0, p[1]), label = p[2], act = p[3], r = float(p[4]) if p.size() > 4 else 1.5})
	_lamps(); _coins(k); Grand.dress(self, g); var f := clampf(Trades.full(k) * 1.2, .25, 1.0); var r := RandomNumberGenerator.new(); r.seed = hash([k, at, G.s.day, int(G.h() / 1.5)]); _cast(Grand.like(k), g.p.filter(func(p): return p[4] != "" or r.randf() < f), g.f)
func _shop(k: String) -> void:
	if Trades.has(k): _trade(k); return
	var st: Array = SETS[SHOPS[k][0]] if SHOPS.has(k) else SETS[k]; size = Vector2(st[0][0], st[0][1]); hi = 3.5; var D: Array = DRESS.get(k, DRESS.get(SHOPS[k][0] if SHOPS.has(k) else k)); _pal(D[2]); stage = STAGE.get(k)
	var fur: Array = st[3].duplicate(true); var ex: Array = D[4].duplicate(true)
	if ex.size() > 0 and ex[0] is String: ex.pop_front(); fur = ex
	else: fur.append_array(ex)
	var hw0 := size * .5; var FO: Dictionary = Fitout.OF.get(k, {}); if FO.has("f"): fur = FO.f.duplicate(true)
	for it in fur: # nothing pokes into a wall
		if (it[0] as String).begins_with("car:"): continue
		var q := Plan.rect_of(it[0], it[1], it[2], it[3]); var lim := hw0 - Vector2.ONE * .08; it[1] += maxf(0.0, -lim.x - q.position.x) - maxf(0.0, q.end.x - lim.x); it[2] += maxf(0.0, -lim.y - q.position.y) - maxf(0.0, q.end.y - lim.y)
	var ppl: Array = _regulars(k, FO.get("p", MOVE.get(k, st[4]))); _fit(k, D, fur, ppl, SPOT.get(k, SHOPS[k][2] if SHOPS.has(k) else st[5]), FO.get("win", []), FO.get("w", []))
## One of the many other shops (src/world/trades.gd): laid out from its list, with whoever is in at this hour.
func _trade(k: String) -> void:
	var t: Dictionary = Trades.T[k]; var q := Trades.lay(k, at); size = q.size; hi = t.get("hi", 3.5 if size.x < 13 else 4.2); if k == "lighthouse": hi = 4.3
	var D := Trades.look(k, at); _pal(D[2]); if t.has("stage"): stage = Vector3(t.stage[0] * (-1 if at % 2 else 1), 0, t.stage[1])
	var ppl: Array = q.p.duplicate(true); var r := RandomNumberGenerator.new(); r.seed = hash([k, at, G.s.day, int(G.h() / 1.5)]); var free: Array = q.spots + q.seats; var n := int(round(t.get("n", 0) * Trades.full(k) * r.randf_range(.65, 1.15)))
	for i in free.size(): var j := r.randi_range(i, free.size() - 1); var x = free[i]; free[i] = free[j]; free[j] = x
	var got := []
	for p in free:
		if got.size() >= n: break
		if got.any(func(e): return Vector2(e[0] - p[0], e[1] - p[1]).length() < .75) or (absf(p[0]) < .75 and p[1] > size.y * .5 - 2.0) or absf(p[0]) > size.x * .5 - .3 or p[1] > size.y * .5 - .3: continue
		if p[3] in ["browse", "idle", "phone"]:
			var bad := false; for it in q.f: if Plan.box_has(it[0]) and not Plan.flat(it[0]) and Plan.rect_of(it[0], it[1], it[2], it[3]).grow(.16).has_point(Vector2(p[0], p[1])): bad = true; break
			if bad: continue
		got.append([p[0], p[1], p[2], p[3] if r.randf() < .8 or not p[3] in ["browse", "idle"] else "phone", ""])
	_fit(k, D, q.f, ppl + got, q.pts, [], q.w)
## The first shops have their people by hand; how many of the customers are in depends on the hour.
func _regulars(k: String, l: Array) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = hash([k, at, G.s.day, int(G.h() / 1.5)]); var f := clampf(Trades.full(k) * 1.15, .12, 1.0); return l.filter(func(p): return p[4] != "" or p[3] in ["scan", "type"] or r.randf() < f)

func _fit(k: String, D: Array, fur: Array, ppl: Array, points: Array, wins: Array, hang: Array) -> void:
	var hw := size * .5; plan = Plan.new(); plan.size = size; var R := plan._room(k, Rect2(-hw, size)); R.ext = [true, true, true, true]; plan.rooms = [R]; R.gaps[2].append([-.62, .62]); _floor(R.r, D[1])
	if robbing: ppl.clear()
	wins = wins.duplicate(); hang = hang.duplicate() # the back room takes out what is in the way of its door, and the lists the shops are made from are not to be written on
	var bs := Backroom.site(self, k, fur, points, wins, hang); var bh := []
	if not bs.is_empty():
		var B := plan._room("back", bs.r); B.ext = [true, true, false, true]; plan.rooms.append(B); plan._door(0, 1, Plan.N, bs.t, -hw.y); R.ext[0] = false; _floor(B.r, [25, "8d9298", "7c8187"]); var bd := Backroom.dress(k, bs, hash([k, at])); fur.append_array(bd[0]); bh = bd[1]
		for s in 4: _side(1, B, s, [0, "c9cdc6", "000000"])
	for s in 4: _side(0, R, s, D[0])
	for s: float in [-1.0, 1.0]: if hw.x > 3.4: plan.win.append([0, 2, "shopwin", s * minf(hw.x * .5 + .5, 4.4)])
	for q in wins: plan.win.append([0, q[0], "window_f" if k in ["library", "bank", "law"] else "window_b", float(q[1])])
	for q in hang: plan.hang.append([0, q[0], q[2], float(q[1])])
	if k in RETAIL: _stock(k, fur, ppl, points, wins, hang, bs)
	var nx := maxi(1, int(size.x / 4.2)); var nz := maxi(1, int(size.y / 4.2))
	if D[3] != "": for i in nx: for j in nz: fur.append([D[3], -hw.x + (i + .5) * size.x / nx, -hw.y + (j + .5) * size.y / nz, 0])
	for q in bh: plan.hang.append([1, q[1], q[0], bs.r.position.y + 1.7])
	layout = fur; _boxes(); _things(false); _hangings(G.is_night()); Round.dress(self)
	if not bs.is_empty(): back = Backroom.new(); back.setup(self, k, bs); add_child(back)
	for p in points: pts.append({pos = Vector3(p[0], 0, p[1]), label = p[2], act = p[3], r = 1.5})
	if k == "costless" and at > 0: pts = pts.filter(func(q): return q.act != "work:retail") # his job is at the other one
	if k == "costless": _aisles()
	if not robbing and k in Trading.SELF: _racks(k)
	if k in ["offie", "news"]: pts.append({pos = Vector3(-1.6, 0, -.4), label = "TOP UP GAS OR ELECTRIC", act = "topup", r = .9})
	if k in ["offie", "news"]: pts.append({pos = Vector3(1.55, 0, -.4), label = "LOTTO AND SCRATCH CARDS", act = "lotto", r = .9})
	if k in ["forecourt", "costless"]: _lotto_by_till()
	_lotto_stand()
	if k in SOCKET: _fixture("socket")
	_coins(k); _cast(k, ppl, fur)
func _lotto_by_till() -> void: ## wherever there is room to stand near the way out, and nothing else to press
	plan._walkable(layout); var b := Vector3.INF; var bd := 99.0
	for x in range(-24, 25): for z in range(-8, 20): var p := Vector3(x * .4, 0, z * .4); var d := Vector2(p.x - 2.6, p.z - size.y * .5 + 2.2).length(); if d < bd and plan.can_stand(Vector2(p.x, p.z)) and absf(p.x) > 1.3 and pts.all(func(q): return (q.pos as Vector3).distance_to(p) > 2.0): b = p; bd = d
	if b.is_finite(): pts.append({pos = b, label = "LOTTO AND SCRATCH CARDS", act = "lotto", r = 1.0})
func _lotto_stand() -> void: ## the thing itself: a post with four rolls of cards in it, and a ball on top
	for q in pts:
		if q.act != "lotto" or k_mall(): continue
		plan._walkable(layout); var at_ := Vector3.INF; var P: Vector3 = q.pos
		for d: float in [.62, .74]: for i in 8: var v := P + Vector3(sin(TAU * i / 8.0), 0, cos(TAU * i / 8.0)) * d; if (not at_.is_finite() or absf(v.x) > absf(at_.x) + .01) and plan.can_stand(Vector2(v.x, v.z)) and pts.all(func(e): return e == q or (e.pos as Vector3).distance_to(v) > .9) and absf(v.x) > 1.0: at_ = v
		if not at_.is_finite(): continue
		var m := MK.new(); var f := (P - at_).normalized(); m.cyl(Vector3.ZERO, Vector3(0, .03, 0), .22, .22, 20, Color("26324a")); m.cyl(Vector3(0, .03, 0), Vector3(0, .78, 0), .03, .03, 10, Color("9aa4b2")); m.box(Vector3(0, 1.08, 0), Vector3(.46, .60, .12), Color("2456a8")); var ks := Lotto.CARDS.keys()
		for i in 4:
			var c: Array = Lotto.CARDS[ks[i]][2]; var x := -.105 + (i % 2) * .21; var y := 1.20 - (i / 2) * .25; for z: float in [-1.0, 1.0]: m.box(Vector3(x, y, .066 * z), Vector3(.18, .21, .012), Color(c[0])); m.box(Vector3(x, y - .03, .074 * z), Vector3(.14, .09, .008), Color(c[1])); m.box(Vector3(x, y + .065, .074 * z), Vector3(.14, .035, .008), Color(c[2]))
		m.cyl(Vector3(0, 1.38, 0), Vector3(0, 1.42, 0), .05, .05, 12, Color("9aa4b2")); m.ball(Vector3(0, 1.55, 0), Vector3.ONE * .14, Color("ffc83a"), 20, 12)
		var n := Node3D.new(); n.position = at_; n.rotation.y = atan2(f.x, f.z); add_child(n); var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.004)); n.add_child(mi)
		for z: float in [-1.0, 1.0]: var l := Label3D.new(); l.text = "LOTTO"; l.font = UI.F_TITLE; l.font_size = 64; l.outline_size = 0; l.pixel_size = .0011; l.modulate = Color("1c2a4a"); l.shaded = false; l.double_sided = false; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD; l.position = Vector3(0, 1.55, .146 * z); l.rotation.y = 0.0 if z > 0.0 else PI; n.add_child(l)
		_col(at_ + Vector3(0, .8, 0), Vector3(.30, 1.6, .30))
func k_mall() -> bool: return Grand.has(key) # the stall there is the stand
## Bare walls are for empty shops. Whatever it already sells goes along the rest of its walls, something stands out on the floor, and there are posters in what gaps are left
const RETAIL := ["antiques", "bakery", "bookies", "books", "brown", "butcher", "camping", "cards", "chandler", "charity", "chemist", "clothes", "cycles", "flowers", "forecourt", "gallery", "grocer", "hair", "hardware", "icecream", "music", "nails", "news", "offie", "optician", "pawn", "pets", "phones", "pizza", "secondhand", "shoes", "surf", "sweets", "tattoo", "toys", "travel", "vape", "white"]
const WALLY := ["shelfr", "shelf_t", "shelf_cu", "shelf_bk", "bookw", "cabinet_g", "vapecab", "fridge", "drinkf", "rail", "magrack", "pawncase", "paintst", "shoewall", "specwall", "sweetwall", "pharmwall", "curios", "recbin", "crates_b", "flowers", "bakery", "cardcat", "newsr", "rockstand", "wm_new", "ck_new", "dw_new", "ff_new", "td_new", "gclock", "wardrobe", "surfrack", "tank", "breadrack", "meatcab", "hoodry", "shoes", "tvstage", "sofa_ch", "sofa_2", "drinkst"]
const MIDDLE := ["gond", "stand", "dumpbin", "salebin", "rail", "recbin", "rockstand", "curios", "crates_b", "tvstage", "shoes", "flowers", "magrack", "cardcat", "vegstall", "diner", "bistro", "globe"]
const SPARE := {phones = ["cabinet_g", "cardcat"], gallery = ["curios"], travel = ["magrack", "newsr"], cycles = ["shelf_cu", "rail"], butcher = ["shelfr", "fridge"], bookies = ["newsr"], books = ["shelf_bk", "magrack"], icecream = ["sofa_2", "drinkf"], pizza = ["drinkf"], tattoo = ["sofa_2"], optician = ["cabinet_g"], music = ["recbin"], toys = ["shelf_cu"], sweets = ["rockstand"], news = ["magrack", "newsr"], bakery = ["breadrack", "shelfr"], forecourt = ["shelfr", "drinkf"]}
const PAPERS := ["poster_a", "w_o_sale", "poster_b", "w_o_two", "poster", "w_o_half"]; const PLAINER := {gallery = ["pic_abs", "pic_sea", "pic_por"], antiques = ["pic_sea", "pic_por", "clock"], tattoo = ["flash", "pic_abs"], hair = ["pic_abs", "poster_a"], nails = ["pic_abs", "poster_b"], travel = ["pic_sea", "poster_a"], pizza = ["pic_3", "poster"], icecream = ["pic_sea", "poster"]}
func _stock(k: String, fur: Array, ppl: Array, points: Array, wins: Array, hang: Array, bs: Dictionary) -> void:
	var hw := size * .5; var r := RandomNumberGenerator.new(); r.seed = hash([k, at, "stock"]); var full := []; var own := []; var mid := []; var made := []
	for it in fur:
		var nm: String = it[0]; if nm.begins_with("car:"): continue
		if not Plan.flat(nm) or nm in ONWALL: full.append(Plan.rect_of(nm, it[1], it[2], it[3]))
		if nm in WALLY and not nm in own: own.append(nm)
		if nm in MIDDLE and not nm in mid: mid.append(nm)
	for q in SPARE.get(k, []): if not q in own: own.append(q)
	if k in ["butcher", "chemist", "bookies", "forecourt", "pizza"]: mid = mid if not mid.is_empty() else ["crates_b", "newsr"]
	if mid.is_empty(): mid = ["dumpbin", "curios"] if not k in ["tattoo", "hair", "nails", "optician", "gallery"] else ["curios"]
	var way := Rect2(0, 0, 0, 0) # the staff door wants a clear run at it, whatever corner it's in
	if not bs.is_empty(): way = Rect2(bs.t - .62, bs.r.end.y - .1, 1.24, 1.6); points = points + [[bs.t, bs.r.end.y + .7]]
	var clear := func(q: Rect2, room: float) -> bool: return not (way.has_area() and way.intersects(q)) and not full.any(func(e): return e.grow(room).intersects(q)) and not ppl.any(func(p): return q.grow(.30).has_point(Vector2(p[0], p[1]))) and not points.any(func(p): return q.grow(.34).has_point(Vector2(p[0], p[1]))) and not q.intersects(Rect2(-.95, hw.y - 2.3, 1.9, 2.4))
	if not own.is_empty():
		for s in [0, 1, 3]: # back, right, left
			var rot: int = Plan.ROT[s]; var L := hw.x if s == 0 else hw.y; var t := -L + .12; var n := r.randi_range(0, 9); var miss := 0
			while t < L - (.3 if s == 0 else 1.5): # the last stretch is the shop window's
				var nm: String = own[n % own.size()]; var b := Plan.rect_of(nm, 0, 0, rot); var wide := b.size.x if s == 0 else b.size.y; var c := t + wide * .5
				var p := Vector2(c - b.get_center().x, -hw.y + .09 - b.position.y) if s == 0 else Vector2(hw.x - .09 - b.end.x if s == 1 else -hw.x + .09 - b.position.x, c - b.get_center().y); var q := Rect2(b.position + p, b.size)
				var good: bool = c + wide * .5 < L - (.1 if s == 0 else 1.3) and clear.call(q, .05) and not wins.any(func(e): return int(e[0]) == s and absf(float(e[1]) - c) < wide * .5 + .75) and not hang.any(func(e): return int(e[0]) == s and absf(float(e[1]) - c) < wide * .5 + .5) and not (s == 0 and not bs.is_empty() and absf(float(bs.t) - c) < wide * .5 + .7)
				if good: # and somebody can get to the front of it
					var f := q.get_center() + Vector2(0, 1).rotated(0.0 if s == 0 else (PI * .5 if s == 1 else -PI * .5)) * ((q.size.y if s == 0 else q.size.x) * .5 + .45); good = not full.any(func(e): return e.grow(.12).has_point(f))
					if good: full.append(q); fur.append([nm, p.x, p.y, rot]); made.append([fur[-1], Vector3(f.x, 0, f.y), rot]); t += wide + .06; n += 1; miss = 0; continue
				miss += 1; n += 1
				if miss >= own.size(): miss = 0; t += .25
	var mids := 0
	for go in 40:
		if mids >= clampi(int(size.x * size.y / 30.0), 1, 4): break
		var nm: String = mid[r.randi() % mid.size()]; var rot := 0 if r.randf() < .5 else 180; var x := snappedf(r.randf_range(-hw.x + 1.4, hw.x - 1.4), .1); var z := snappedf(r.randf_range(-hw.y * .15, hw.y - 1.7), .1); var q := Plan.rect_of(nm, x, z, rot)
		if not clear.call(q, .78) or points.any(func(p): return q.grow(.62).has_point(Vector2(p[0], p[1]))): continue
		fur.append([nm, x, z, rot]); full.append(q); made.append([fur[-1], Vector3(x, 0, q.end.y + .45), 0]); mids += 1
	var was := plan.girth; plan.girth = .33
	while not made.is_empty(): # everywhere anybody needs to get to can still be got to
		if plan._walkable(fur) and points.all(func(p): return range(5).any(func(i): return plan.can_stand(Vector2(p[0], p[1]) + [Vector2.ZERO, Vector2(.4, 0), Vector2(-.4, 0), Vector2(0, .4), Vector2(0, -.4)][i]))): break
		fur.erase(made.pop_back()[0])
	plan.girth = was
	var papers: Array = PLAINER.get(k, PAPERS); var pn := r.randi_range(0, 5)
	for s in [1, 3, 0]:
		var L := hw.x if s == 0 else hw.y; var t := -L + .7
		while t < L - 1.6:
			var nm: String = papers[pn % papers.size()]; var q := Rect2(t - .5, -hw.y, 1.0, .5) if s == 0 else Rect2(hw.x - .5 if s == 1 else -hw.x, t - .5, .5, 1.0)
			if not full.any(func(e): return e.intersects(q)) and not wins.any(func(e): return int(e[0]) == s and absf(float(e[1]) - t) < 1.3) and not hang.any(func(e): return int(e[0]) == s and absf(float(e[1]) - t) < 1.15) and not (s == 0 and not bs.is_empty() and absf(float(bs.t) - t) < 1.3): hang.append([s, t, nm]); plan.hang.append([0, s, nm, t]); pn += 1; t += 1.7
			else: t += .3
	if robbing or ppl.is_empty(): return
	var want := int(round(clampf(Trades.full(k), .3, 1.0) * size.x * size.y / 13.0)) - ppl.filter(func(p): return p[4] == "").size() # and customers to go with it
	for i in range(made.size() - 1, 0, -1): var j := r.randi_range(0, i); var x = made[i]; made[i] = made[j]; made[j] = x
	for e in made:
		if want <= 0: break
		var p: Vector3 = e[1]; if ppl.any(func(q): return Vector2(q[0], q[1]).distance_to(Vector2(p.x, p.z)) < .85) or not plan.can_stand(Vector2(p.x, p.z)): continue
		ppl.append([p.x, p.z, e[2], "browse", ""]); want -= 1
func _coins(k: String) -> void: # anything with a coin slot can be played
	if true:
		var nth := 0; var nr := 0; var pn := 0
		for it in layout:
			if COIN.has(it[0]): var xx := Plan.xf(it[1], it[2], it[3]); var at2 := xx * Vector3(0, 0, float(Plan.bb(it[0])[3]) - .62); pts.append({pos = Vector3(at2.x, 0, at2.z), label = COIN[it[0]][0], act = "cab:" + COIN[it[0]][1], r = .85})
			Fronts.over(self, it, pts.size())
			if it[0] == "arcade": var rg: String = Retro.ALL[(posmod(hash([k, at]), 6) + nr) % 6]; nr += 1; Fronts.put(self, it, rg, nr); pts[-1].act += ":" + rg; pts[-1].label = Booth.INFO[rg][0]
			if it[0] == "pinball":
				if pn % 2 == 1: pts[-1].act = "cab:pin2"
				pts[-1].label = Booth.INFO["pin2" if pn % 2 == 1 else "pin"][0]; pn += 1
			if it[0] == "slotm": var gm := Fruity.fit(k, hash([k, at]), nth); nth += 1; Fronts.put(self, it, gm[nth % gm.size()], nth); pts[-1].act = ("highm:" if k == "meridian" and it[2] < -4.0 and absf(it[1]) < 11.0 else "cab:fruit:") + "+".join(gm); var gi: Dictionary = Digi.GAME[gm[0]] if Digi.GAME.has(gm[0]) else Slot.M[gm[0]]; pts[-1].label = gi.name if gm.size() == 1 else gi.maker
func _cast(k: String, ppl: Array, fur: Array) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash([k, at, G.s.day, int(G.h() / 1.5), 7]); var crew := Trades.staff(k, at).duplicate(); var steady := RandomNumberGenerator.new(); steady.seed = hash([k, at])
	if k == "hospital": # somebody asleep in most of the beds
		var bn := 0
		for it in fur:
			if it[0] != "ward": continue
			bn += 1; if bn % 3 == 2: continue
			var bp: Vector3 = Plan.xf(it[1], it[2], it[3]) * Vector3(0, 0, .02); ppl.append([bp.x, bp.z, it[3] + 180.0, "sleep", "", .56])
	for p in ppl:
		var who := ""; var on: bool = p[4] in ["clerk", "staff", "guard"] or (k == "costless" and p[3] == "scan" and p[4] == ""); if on and p[4] != "guard" and not crew.is_empty(): who = crew.pop_front()
		var full := Look.default(); full.merge(DB.FRIENDS[p[4]].look if DB.FRIENDS.has(p[4]) else (CastLooks.of(who) if who != "" else Look.random(steady if on else r)), true)
		if on: _uniform(k, p[4], full)
		if p[4] != "" and DB.FRIENDS.has(p[4]): full = friend_look(p[4])
		var hm := Human.make(full, 0 if p[4] == "clerk" or DB.FRIENDS.has(p[4]) else 1); add_child(hm); hm.position = Vector3(p[0], p[5] if p.size() > 5 else 0.0, p[1])
		if p[3] == "lean": var rr: Rect2 = plan.rooms[0].r; hm.position.x = clampf(hm.position.x, rr.position.x + .30, rr.end.x - .30); hm.position.z = clampf(hm.position.z, rr.position.y + .30, rr.end.y - .30) # against the wall, not near it
		hm.rotation.y = deg_to_rad(p[2]); hm.play(p[3]); if p[3] == "tea": hm.hold("mug")
		hm.ap.seek(r.randf() * 2.0); people.append(hm)
		if p[3] in Seat.SAT: Seat.fit(self, hm)
		hm.set_meta("who", {look = full, cast = who, chatted = false, nerve = .2, on = on, friend = p[4] if DB.FRIENDS.has(p[4]) else "", k = k})
		if p[3] == "sleep": # let them rest, tucked in to the chest
			hm.remove_meta("who"); var bk := MK.new(); bk.box(Vector3(0, .775, .42), Vector3(.98, .33, 1.18), Color("8fc4cc"), Vector2(.80, .94)); bk.box(Vector3(0, .81, -.18), Vector3(.93, .27, .13), Color("eef4f5"), Vector2(.82, .9)); var bi := MeshInstance3D.new(); bi.mesh = bk.commit(Mats.toon(.004)); add_child(bi); bi.position = Vector3(p[0], 0, p[1]); bi.rotation.y = deg_to_rad(p[2] - 180.0)
		if p[4] != "" and not p[4] in ["staff", "guard"]: folk[p[4]] = hm
		if p[3] == "scan": Checkout.at(self, hm, people.size() * 2)
		if p[3] in ["scan", "idle", "serve", "browse", "talk", "phone", "tea", "use", "lift", "lean", "foldarms", "guard", "cheer", "smoke", "sad", "read", "dance"]: hm.set_meta("box", _col(hm.position + Vector3(0, .9, 0), Vector3(.42, 1.8, .42)))
func _uniform(k: String, role: String, full: Dictionary) -> void:
	if Trades.has(k): var c: Array = Trades.T[k].wear; full.merge(Fitout.PLAIN, true); full.merge({top = 11, top_col = c[0], top_col2 = c[1], hat = 0}, true); return
	full.merge(Fitout.PLAIN, true); full.merge(Fitout.UNIFORM.get("guard" if role == "guard" else k, {}), true); full.hat = Fitout.UNIFORM.get(k, {}).get("hat", 0)

# ---------------------------------------------------------------- walls and floors
class Shell: # quads with a painter's notes on them
	var V := PackedVector3Array(); var N_ := PackedVector3Array(); var U := PackedVector2Array(); var S := PackedVector2Array(); var C := PackedColorArray(); var C2 := PackedByteArray(); var K := PackedByteArray(); var I := PackedInt32Array()
	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua: Vector2, uc: Vector2, sz: Vector2, look: Array) -> void: # a low left, b low right, c up right, d up left, as you look at it
		var o := V.size(); var n := (d - a).cross(b - a).normalized() * -1.0; V.append_array([a, b, c, d]); U.append_array([ua, Vector2(uc.x, ua.y), uc, Vector2(ua.x, uc.y)]); var q := Color(look[2])
		for i in 4: N_.append(n); S.append(sz); C.append(Color(look[1])); C2.append_array([q.r8, q.g8, q.b8, 255]); K.append_array([int(look[0]), 255 if look[2] == "000001" else 0, 0, 0])
		I.append_array([o, o + 3, o + 2, o, o + 2, o + 1])
	func node() -> MeshInstance3D:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N_; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = S; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_CUSTOM0] = C2; a[Mesh.ARRAY_CUSTOM1] = K; a[Mesh.ARRAY_INDEX] = I
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); m.surface_set_material(0, Mats.named("room")); var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi

func _floor(r: Rect2, look: Array, hole = null) -> void:
	var f := Shell.new(); var parts := [r]
	if hole != null: var h: Rect2 = hole; parts = [Rect2(r.position.x, h.end.y, r.size.x, r.end.y - h.end.y), Rect2(r.position.x if h.end.x > r.end.x - .1 else h.end.x, r.position.y, r.size.x - h.size.x, h.size.y)]
	for q: Rect2 in parts: var a := q.position - r.position; var b := q.end - r.position; f.quad(Vector3(q.position.x, 0, q.end.y), Vector3(q.end.x, 0, q.end.y), Vector3(q.end.x, 0, q.position.y), Vector3(q.position.x, 0, q.position.y), Vector2(a.x, b.y), Vector2(b.x, a.y), r.size, look)
	add_child(f.node())

const INW := [Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(1, 0, 0)]
func _side(i: int, R: Dictionary, s: int, look: Array) -> void:
	var r: Rect2 = R.r; var T := Plan.T; var v := s == 1 or s == 3; var at: float = [r.position.y, r.end.x, r.end.y, r.position.x][s]; var sp := plan._span(R, s); var n: Vector3 = INW[s]; var L := sp.y - sp.x; var left := sp.x if s < 2 else sp.y; var sg := 1.0 if s < 2 else -1.0
	var P := func(t: float, y: float, off: float) -> Vector3: return Vector3(at, y, t) + n * off if v else Vector3(t, y, at) + n * off
	var f := Shell.new(); var cuts: Array = R.gaps[s].duplicate(); cuts.sort(); var a := sp.x; var cap := [11, "e9e6de" if look[2] != "000001" else "3a2f28", "000000"]
	var piece := func(t0: float, t1: float, y0: float, y1: float, lo: bool) -> void:
		var l := t0 if s < 2 else t1; var rr := t1 if s < 2 else t0; f.quad(P.call(l, y0, T), P.call(rr, y0, T), P.call(rr, y1, T), P.call(l, y1, T), Vector2((l - left) * sg, y0), Vector2((rr - left) * sg, y1), Vector2(L, hi), look)
		var back: float = -T if R.ext[s] else 0.0
		for y in ([.22, hi] if lo else [hi]): f.quad(P.call(l, y, T), P.call(rr, y, T), P.call(rr, y, back), P.call(l, y, back), Vector2(0, 0), Vector2(1, 1), Vector2(9, 9), cap)
		if R.ext[s] and lo: f.quad(P.call(rr, 0, -T), P.call(l, 0, -T), P.call(l, .22, -T), P.call(rr, .22, -T), Vector2(0, 0), Vector2(1, 1), Vector2(9, 9), cap)
	for q in cuts + [[sp.y, sp.y]]:
		if q[0] - a > .01: piece.call(a, q[0], 0.0, hi, true); _wall(s, at, a, q[0], v)
		if q[1] - q[0] > .01 and (q.size() < 3 or q[2] < hi - .05): piece.call(q[0], q[1], q[2] if q.size() > 2 else 2.06, hi, false)
		a = q[1]
	var mi := f.node(); add_child(mi); sides.append({n = n, at = P.call(0.0, 0.0, 0.0), room = i, s = s, nodes = [mi], cut = 0.0, list = []})
func _wall(_s: int, at: float, a: float, b: float, v: bool) -> void:
	var q := (int(round(at * 100)) * 10 + int(v)) * 100000 + int(round(a * 100))
	if _done.has(q): return
	_done[q] = true; var c := Vector3((a + b) * .5, 1.5, at) if not v else Vector3(at, 1.5, (a + b) * .5); var z := Vector3(b - a, 3.6, .14) if not v else Vector3(.14, 3.6, b - a); _col(c, z)
	var sh := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(z.x, hi, z.z); sh.mesh = bm; sh.position = Vector3(c.x, hi * .5, c.z); sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(sh)
var _done := {}
func _carve() -> void: # the bedsit's bathroom is boxed off in a corner: paint the main room's side of it
	var h: Rect2 = plan.rooms[0].hole; var R := plan._room("nook", h); R.ext = [true, true, true, true]; var T := Plan.T; var at := h.end.y; var g: Array = plan.rooms[1].gaps[2][0]; var right := h.end.x > size.x * .5 - .1; var look: Array = plan.pal.living
	for e in [[2, at, h.position.x if right else h.position.x, h.end.x], [3 if right else 1, h.position.x if right else h.end.x, h.position.y, h.end.y]]:
		var s: int = e[0]; var v := s != 2; var n: Vector3 = -INW[s]; var f := Shell.new(); var sp := Vector2(e[2] - (T if not v and right else 0.0), e[3] + (T if v or not right else 0.0)); var cuts := [g] if not v else []; var a := sp.x; var flipd := s == 1
		for q in cuts + [[sp.y, sp.y]]:
			for z in [[a, q[0], 0.0], [q[0], q[1], 2.06]]:
				if z[1] - z[0] < .01: continue
				var l: float = z[0]; var rr: float = z[1]
				if s == 3: pass
				elif s == 1: l = z[1]; rr = z[0]
				var P := func(t: float, y: float) -> Vector3: return Vector3(e[1], y, t) + n * T if v else Vector3(t, y, e[1]) + n * T
				f.quad(P.call(l, z[2]), P.call(rr, z[2]), P.call(rr, hi), P.call(l, hi), Vector2(absf(l - (sp.y if flipd else sp.x)), z[2]), Vector2(absf(rr - (sp.y if flipd else sp.x)), hi), Vector2(sp.y - sp.x, hi), look)
				for y in [.22, hi]: if y > z[2]: f.quad(P.call(l, y), P.call(rr, y), P.call(rr, y) - n * T, P.call(l, y) - n * T, Vector2.ZERO, Vector2.ONE, Vector2(9, 9), [11, "e9e6de", "000000"])
			a = q[1]
		var mi := f.node(); add_child(mi); sides.append({n = n, at = Vector3(e[1], 0, 0) if v else Vector3(0, 0, e[1]), room = -1, s = -1, nodes = [mi], cut = 0.0, list = []})
## The front door, opening outwards. Returns when it has finished moving.
func swing(open: bool, secs := .34) -> void:
	if front == null: return
	var tw := front.create_tween(); tw.tween_property(front, "rotation:y", -1.45 if open else 0.0, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN); await tw.finished
	if not open and is_inside_tree(): Au.play("dooropen", .95, -3)
var crowd: Crowd
var back: Backroom ## the staff room behind the shop, if there is one
var shut := false # came in by the window: the front door stays shut
## The window he can get in and out by, and the floor under it: {p, n, stand, room}. Looks out of the back if there is a choice.
func sill() -> Dictionary:
	var o := {}; var bs := 1e9
	for q in plan.win:
		if q[2] == "shopwin": continue
		var s := _side_of(q[0], q[1]); var p: Vector3 = s.at; p.y = 0.0; var n: Vector3 = s.n
		if absf(n.z) > .5: p.x = q[3]
		else: p.z = q[3]
		for i in 10:
			var c := p + n * (.42 + i * .16); if not plan.can_stand(Vector2(c.x, c.z)): continue
			var sc: float = i * .5 + (0.0 if q[1] == 0 else .6) + (1.2 if plan.rooms[q[0]].k in ["bath", "bed"] else 0.0); if sc < bs: bs = sc; o = {p = p, n = n, stand = c, room = room_at(c)}
			break
	if not o.is_empty(): return o
	for q in plan.win: # something is in the way under all of them: the nearest bit of floor beside it will do
		if q[2] == "shopwin": continue
		var s := _side_of(q[0], q[1]); var p: Vector3 = s.at; p.y = 0.0; var n: Vector3 = s.n
		if absf(n.z) > .5: p.x = q[3]
		else: p.z = q[3]
		for i in range(-9, 10): for j in range(2, 13):
			var c := p + n * (j * .18) + n.cross(Vector3.UP) * (i * .18); if room_at(c) != q[0] or not plan.can_stand(Vector2(c.x, c.z)): continue
			var sc := c.distance_to(p); if sc < bs: bs = sc; o = {p = p, n = n, stand = c, room = q[0]}
	return o
## Up to three shelves he can walk up to and help himself from
func _racks(k: String) -> void:
	plan._walkable(layout); var l := []
	for it in layout:
		if not it[0] in Crowd.SHELF or it[2] < -size.y * .5: continue
		var rc := Plan.rect_of(it[0], it[1], it[2], it[3]); var f := -Plan.xf(it[1], it[2], it[3]).basis.z; var c := rc.get_center(); var p := Vector3(c.x, 0, c.y) + f * ((rc.size.x if absf(f.x) > .5 else rc.size.y) * .5 + .38)
		if not plan.can_stand(Vector2(p.x, p.z)) or pts.any(func(q): return (q.pos as Vector3).distance_to(p) < 1.0) or l.any(func(q): return (q as Vector3).distance_to(p) < 1.7): continue
		l.append(p)
	l.sort_custom(func(a, b): return a.z > b.z); l = l.slice(0, mini(3, ceili(G.world.acts.trade.rows(k).size() / 4.0)))
	for i in l.size(): pts.append({pos = l[i], label = "LOOK ALONG THE SHELF", act = "rack:%d/%d" % [i, l.size()], r = 1.0})
## However hard he's pushed, he stays inside the walls: the shop's, or the back room's, or the doorway between them
func keep(p: Vector3) -> Vector3:
	var h := size * .5 - Vector2.ONE * .2
	if back and p.z < -h.y:
		if absf(p.x - back.t) < .36 and p.z > back.r.end.y - .3: return p
		if p.z < back.r.end.y - .02: return Vector3(clampf(p.x, back.r.position.x + .2, back.r.end.x - .2), p.y, clampf(p.z, back.r.position.y + .2, back.r.end.y - .2))
	return Vector3(clampf(p.x, -h.x, h.x), p.y, clampf(p.z, -h.y, h.y))
func flight(_p: Vector3) -> Dictionary: return {} ## stairs, where there are any
func at_door(p: Vector3, v: Vector3) -> bool: return not shut and absf(p.x) < .62 and p.z > size.y * .5 - .60 and v.z > .25 # walking into it

func _boxes() -> void:
	_col(Vector3(0, -.1, 0), Vector3(size.x + 8.0, .2, size.y + 8.0)); _col(Vector3(0, 1.5, size.y * .5 + .02), Vector3(1.5, 3.6, .14)) # the doorway itself is only passed through on purpose, and the ground goes on outside it
	var f := Shell.new(); var s := size * .5; f.quad(Vector3(-s.x, hi, -s.y), Vector3(s.x, hi, -s.y), Vector3(s.x, hi, s.y), Vector3(-s.x, hi, s.y), Vector2.ZERO, size, Vector2(99, 99), [0, "e6e8e8" if not key in ["casino", "club", "meridian"] else "2a2036", "000000"]); lid = f.node(); lid.visible = false; add_child(lid)
func _col(p: Vector3, s: Vector3, rot := 0.0) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s; c.shape = b; c.position = p; c.rotation.y = rot; body.add_child(c); return c

# ---------------------------------------------------------------- furniture and what hangs on the walls
static func bits(k: String, x: Transform3D) -> Array: # a piece, or all the units of a kitchen
	var m := Plan.mesh_of(k)
	if m[0] != "*": return [[Street.raw("rooms", m), x]]
	return Plan.KITS[m.substr(1)].map(func(q): return [Street.raw("rooms", q[0]), x * Transform3D(Basis.IDENTITY, Vector3(q[1], 0, 0))])
func _mesh(l: Array) -> MeshInstance3D:
	var j := Backs._join(l, Vector3.ZERO); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, j[0], [], j[1], (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); m.surface_set_material(0, mat); var mi := MeshInstance3D.new(); mi.mesh = m; add_child(mi); return mi
const USE := {energy = ["SLEEP", "sleep"], fun = ["RELAX", "relax"], hygiene = ["WASH", "washself"], cook = ["COOK", "cook"], study = ["STUDY", "homestudy"], gym = ["WORK OUT", "homegym"], safe = ["SAFE", "safe"], wash = ["DO THE WASHING", "laundry"]}
const ONWALL := ["fairy", "gall", "trophy", "bunt", "shelfw", "hplant", "noticeb", "board", "clock", "pic_abs", "pic_por", "pic_sea", "pic_3", "poster_a", "poster_b", "poster", "toolwall", "hooks", "hangrail", "eyechart", "flash", "shipwheel", "depboard", "gtrs", "neonfish"]
const SOFT := ["pic_abs", "pic_3", "clock", "poster_a", "poster_b", "hooks", "rug", "poster", "board", "noticeb", "chand", "heap", "l_art", "pic_sea", "pic_por", "toolwall"]
func room_at(p: Vector3): # the room a point is in
	for i in range(plan.rooms.size() - 1, -1, -1): if (plan.rooms[i].r as Rect2).has_point(Vector2(p.x, p.z)): return i
	return -1
## The boards over the aisles are lettered from the shelves themselves, so what it says is what is there
const AISLE := {tins = ["TINS, PASTA & RICE", "Beans  Sauces  Soup", 0], baking = ["BAKING", "Flour  Sugar  Oil  Spices", 0], snacks = ["CRISPS & SWEETS", "Nuts  Chocolate  Guilt", 0], home = ["HOMEWARE", "Soap  Pans  Plasters", 0], bread = ["BREAD & CAKES", "", 1], drinks = ["DRINKS", "", 1], meat = ["MEAT & FISH", "", 1], ready = ["READY TO EAT", "", 1], dairy = ["MILK, CHEESE & EGGS", "", 2], veg = ["FRUIT & VEG", "", 3], frozen = ["FROZEN", "", 3]}
func _aisles() -> void:
	var n := 0; var mid := pts.filter(func(q): return (q.act as String).begins_with("aisle:") and AISLE[q.act.get_slice(":", 1)][2] == 0); mid.sort_custom(func(a, b): return a.pos.x < b.pos.x)
	for q in pts:
		if not (q.act as String).begins_with("aisle:"): continue
		var m := MK.new(); var hold := Node3D.new(); add_child(hold); var a: Array = AISLE[q.act.get_slice(":", 1)]; var big: bool = a[2] == 0; var p: Vector3 = q.pos; var tall := .50 if big else .36
		var wide: float = maxf(1.0, UI.F_TITLE.get_string_size(a[0], 0, -1, 100).x / 100.0 * (.17 if big else .20)) + (.60 if big else .24)
		match a[2]:
			0: p = Vector3(p.x, 2.62, .30)
			1: p = Vector3(p.x, 2.66, -6.70)
			2: p = Vector3(minf(p.x, size.x * .5 - wide * .5 - .3), 2.66, p.z - 1.0)
			3: p = Vector3(minf(p.x, size.x * .5 - wide * .5 - .3), 2.52, p.z - 1.0)
		m.box(p, Vector3(wide, tall, .035), Color("2c4256")); m.box(p + Vector3(0, -tall * .5 + .012, .019), Vector3(wide, .024, .004), Color("a9c94d")); var x := 0.0
		for s: float in [-1.0, 1.0]: m.cyl(p + Vector3(s * wide * .42, tall * .5, 0), p + Vector3(s * wide * .42, tall * .5 + .75, 0), .008, .008, 6, Color("8f9aa4"))
		if big: n = mid.find(q) + 1; m.box(p + Vector3(-wide * .5 + .21, 0, .012), Vector3(.42, tall, .030), Color("a9c94d")); _letters(hold, str(n), p + Vector3(-wide * .5 + .21, 0, .030), .36, Color("22303e")); x = .21
		_letters(hold, a[0], p + Vector3(x, .07 if big else .005, .022), .17 if big else .20, Color("f6f9fb")); if a[1] != "": _letters(hold, a[1], p + Vector3(x, -.13, .022), .092, Color("c9d5dd"))
		var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.006)); hold.add_child(mi); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; shades.append([hold, p, 1.9])
const SOCKET := ["cafe", "kebab", "library", "station", "launderette", "pub", "kipper", "hosp", "college"]
## A small thing on a clear bit of outside wall, somewhere he can stand in front of it: a pair of sockets, or the meters
func _fixture(what: String) -> void:
	if plan.reach.is_empty(): plan._walkable(layout)
	var best := []; var from := spawn if spawn != Vector3.ZERO else Vector3(0, 0, size.y * .5 - 1.2); var bd := 1e9
	for s: float in [-1.0, 1.0]:
		for i in 60:
			var z := -size.y * .5 + .5 + i * (size.y - 1.0) / 59.0; var p := Vector3(s * (size.x * .5 - .42), 0, z); if not plan.can_stand(Vector2(p.x, p.z)) or not plan.can_stand(Vector2(p.x - s * .3, z)): continue
			var wide := true
			for it in layout: # nothing standing against that bit of wall, and nothing hung on it
				if Plan.flat(it[0]) or not Plan.box.has(Plan.mesh_of(it[0])): continue
				if Plan.rect_of(it[0], it[1], it[2], it[3]).grow(.22).has_point(Vector2(s * (size.x * .5 - .12), z)): wide = false; break
			for q in plan.hang: if wide and int(q[1]) == (3 if s > 0 else 1) and absf(float(q[2]) - z) < .9: wide = false
			var d := absf(p.distance_to(from) - (3.0 if what == "socket" else 1.4)); if wide and d < bd: bd = d; best = [s, z, p]
	if best.is_empty(): return
	var m := MK.new(); var sx: float = best[0]; var x0 := sx * (size.x * .5 - Plan.T); var z0: float = best[1]
	if what == "socket":
		m.box(Vector3(x0 - sx * .010, .44, z0), Vector3(.020, .090, .150), Color("f2f1ea"))
		for e: float in [-.035, .035]: for h in [[0, .018], [-.011, -.004], [.011, -.004]]: m.box(Vector3(x0 - sx * .021, .44 + h[1], z0 + e + h[0]), Vector3(.002, .010, .004), Color("2a2d33"))
		m.box(Vector3(x0 - sx * .012, .60, z0), Vector3(.004, .10, .10), Color("3f93bd")); m.box(Vector3(x0 - sx * .015, .60, z0), Vector3(.004, .060, .034), Color("f6f9fb"))
	else:
		for e in [[-.17, Color("5c666f"), Color("d8403c")], [.17, Color("7d766a"), Color("e0a93a")]]:
			m.box(Vector3(x0 - sx * .06, 1.42, z0 + e[0]), Vector3(.12, .34, .27), e[1]); m.box(Vector3(x0 - sx * .122, 1.47, z0 + e[0]), Vector3(.006, .085, .17), Color("20262c")); m.box(Vector3(x0 - sx * .126, 1.47, z0 + e[0]), Vector3(.003, .045, .13), Color("a8c06a")); m.box(Vector3(x0 - sx * .124, 1.35, z0 + e[0] - .05), Vector3(.008, .035, .055), e[2])
			m.cyl(Vector3(x0 - sx * .05, 1.25, z0 + e[0]), Vector3(x0 - sx * .05, 0, z0 + e[0]), .012, .012, 8, e[1].lightened(.15))
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.0022)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	pts.append({pos = best[2], label = "CHARGE YOUR PHONE" if what == "socket" else "THE METERS", act = "socket" if what == "socket" else "meter", r = .85, room = room_at(best[2])})
func _letters(on: Node3D, s: String, p: Vector3, tall: float, c: Color) -> void: var l := Label3D.new(); l.text = s; l.font = UI.F_TITLE; l.font_size = 72; l.outline_size = 0; l.pixel_size = tall / 72.0; l.modulate = c; l.position = p; l.double_sided = false; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD; on.add_child(l)
func quilt(at: Vector3) -> Quilt: ## the covers on the bed nearest to here
	var o: Quilt = null; for q: Quilt in quilts: if o == null or q.position.distance_squared_to(at) < o.position.distance_squared_to(at): o = q
	return o
func _things(burg: bool) -> void:
	var l := []
	for it in layout:
		var k: String = it[0]
		if Plan.mesh_of(k) in ONWALL:
			var q0: Dictionary = sides[0]; for q in sides: if absf((Vector3(it[1], 0, it[2]) - q.at).dot(q.n)) < absf((Vector3(it[1], 0, it[2]) - q0.at).dot(q0.n)): q0 = q
			q0.list.append_array(bits(k, Plan.xf(it[1], it[2], it[3]))); continue
		if k.begins_with("ride:"): var rd := Rides.new(); add_child(rd); rd.make(k.substr(5)); rd.position = Vector3(it[1], .0, it[2]); rd.rotation = Vector3(0, .5, .14); rd.set_process(false); _col(Vector3(it[1], .5, it[2]), Vector3(.5, 1.0, 1.2)); continue
		if k == "tent": var tn := MeshInstance3D.new(); tn.mesh = Camp.mesh(); add_child(tn); tn.position = Vector3(it[1], 0, it[2]); tn.rotation.y = deg_to_rad(it[3]); _col(Vector3(it[1], .5, it[2]), Vector3(1.6, 1.0, 2.2)); continue
		if k.begins_with("car:"):
			var cq := k.split(":"); var car := Car.make(cq[1], cq[2]); add_child(car); car.position = Vector3(it[1], .02, it[2]); car.rotation.y = deg_to_rad(it[3]); car.process_mode = Node.PROCESS_MODE_DISABLED; continue
		if Plan.mesh_of(k) in ["lamp_c", "chand", "pendant", "striplight", "dball", "hang_a1", "hang_a2", "hang_a3", "hang_a4"]: var mi := _mesh(bits(k, Plan.xf(it[1], it[2], it[3]))); shades.append([mi, Vector3(it[1], 2.3, it[2])]); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; continue
		if not Plan.box.has(Plan.mesh_of(k)) and Plan.bb(k) == [-.5, .5, 1.0, -.5, .5] and not Plan.box.has(Plan.mesh_of(k)): continue
		if key == "home" and Settle.bed(k): var bq := Plan.xf(it[1], it[2], it[3]); l.append([Street.raw("rooms", Plan.mesh_of(k) + "_n"), bq]); var qu := Quilt.make(k, bq, Color(plan.pal.c[0]), Color(plan.pal.c[1])); add_child(qu); quilts.append(qu); Bedding.add(self, k, bq)
		elif k == "guitar" and key == "home": guitar = _mesh(bits(k, Plan.xf(it[1], it[2], it[3]))) # its own piece, so it can be picked up
		elif k.begins_with("l_"): l.append_array(bits(k, Plan.xf(it[1], it[2], it[3], _rest(k, it)))); continue # goes on top of whatever it's over, and nobody trips on it
		else: l.append_array(bits(k, Plan.xf(it[1], it[2], it[3])))
		if not Plan.flat(k) and k not in SOFT: var q := Plan.rect_of(k, it[1], it[2], it[3]) if int(it[3]) % 90 == 0 else Rect2(Vector2(it[1], it[2]) - Vector2.ONE * foot(k).x * .5, Vector2.ONE * foot(k).x); var hh: float = clampf(Plan.bb(k)[2], .6, 1.4); _col(Vector3(q.get_center().x, hh * .5, q.get_center().y), Vector3(q.size.x, hh, q.size.y))
		if key == "home" and not burg and DB.FURN.has(k) and USE.has(DB.FURN[k][4]):
			var u: Array = USE[DB.FURN[k][4]]
			if whose == -2 and k == "tv1" and not G.s.flags.has("telly"):
				u = ["BROKEN TELLY", "telly"]
				for sz: float in [-.187, .187]: # a dead screen
					var bm := BoxMesh.new(); bm.size = Vector3(.49, .39, .006); var mi := MeshInstance3D.new(); mi.mesh = bm; mi.material_override = Rides._m("15181e"); add_child(mi); mi.transform = Plan.xf(it[1], it[2], it[3]) * Transform3D(Basis(), Vector3(-.05, .76, sz))
			if k == "easel": u = ["PAINT", "relax"]
			if Rigs.BOX.has(k): u = ["USE THE PC" if k == "gb_loom" else "PLAY THE " + str(Rigs.BOX[k].n), "relax"]
			if whose != -1 and DB.FURN[k][4] == "cook": var fr := Plan.xf(it[1], it[2], it[3]) * Vector3(-.24 if k == "kitchen_c" else -.81 if k in ["kitchen_s", "kitchen_f"] else -1.12, 0, 0); pts.append({pos = Vector3(fr.x, 0, fr.z), label = "OPEN THE FRIDGE", act = "fridge", r = .95, room = room_at(fr), first = true})
			var s := foot(k); var c := Plan.rect_of(k, it[1], it[2], it[3]).get_center(); var p := Vector3(c.x, 0, c.y); pts.append({pos = p, label = u[0] + (" (" + DB.FURN[k][0].to_upper() + ")" if u[0] in ["RELAX", "STUDY"] else ""), act = u[1] + ":" + k, r = maxf(s.x, s.y) * .5 + .8, room = room_at(p), rot = it[3]})
		if key == "home" and not burg and k in ["wardrobe", "wardrobe_b", "rail"]: var c := Plan.rect_of(k, it[1], it[2], it[3]).get_center(); var p := Vector3(c.x, 0, c.y); pts.append({pos = p, label = "GET CHANGED", act = "style:home", r = foot(k).x * .5 + .8, room = room_at(p)})
	if key == "home" and not burg and whose != -1 and whose != -3 and not style in Plan.INNS: _fixture("meter")
	if key == "home": for q in plan.clutter(layout): l.append([Street.raw("rooms", q[0]), q[1]])
	if not l.is_empty(): _mesh(l)
func _side_of(i: int, s: int) -> Dictionary:
	for q in sides: if q.room == i and q.s == s: return q
	return sides[0]
func _on(q: Dictionary, k: String, t: float, off := 0.0) -> Transform3D: # on that side of the room, facing in
	var b := Plan.bb(k); var n: Vector3 = q.n; var p: Vector3 = q.at + n * (Plan.T + b[4] + off)
	if absf(n.z) > .5: p.x = t
	else: p.z = t
	return Plan.xf(p.x, p.z, Plan.ROT[q.s])
func _hangings(night: bool) -> void:
	var views := {}
	for w in plan.win:
		var q := _side_of(w[0], w[1]); q.list.append([Street.raw("rooms", w[2]), _on(q, w[2], w[3], .012)]); var o: Array = {window_f = [.80, 1.32, 1.20], shopwin = [1.48, 1.50, 1.12]}.get(w[2], [.64, 1.55, .63]); var x := _on(q, w[2], w[3]); x.origin = q.at + q.n * (Plan.T + .008) + (Vector3(w[3], 0, 0) if absf(q.n.z) > .5 else Vector3(0, 0, w[3]))
		if not views.has(q): views[q] = []
		views[q].append([x, o]); if not night and w[2] != "shopwin" and w[1] != 1 and w[1] != 2: _patch(q, w[3], o, plan.rooms[w[0]].r)
	for q in views:
		var V := PackedVector3Array(); var N_ := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
		for e in views[q]:
			var o: Array = e[1]; var b := V.size()
			for c in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]: V.append(e[0] * Vector3(c.x * o[0], o[1] + c.y * o[2], 0)); N_.append(q.n); U.append(Vector2(-c.x, c.y))
			I.append_array([b, b + 2, b + 1, b, b + 3, b + 2])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N_; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var vm := Mats.named("view"); m.surface_set_material(0, vm); var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_instance_shader_parameter("who", float(hash([q.at, q.s]) % 97) / 9.7); add_child(mi); q.nodes.append(mi)
	for h in plan.hang: var q := _side_of(h[0], h[1]); q.list.append([Street.raw("rooms", Plan.mesh_of(h[2])), _on(q, h[2], h[3])])
	for d in plan.doors:
		var q := _side_of(d.a, d.side); var c := Vector3(d.at, 0, d.t) if d.v else Vector3(d.t, 0, d.at); q.list.append([Street.raw("rooms", "trim_d"), Transform3D(Basis(Vector3.UP, PI * .5 if d.v else 0.0), c)])
		if plan.rooms[d.b].k in ["bed", "bath", "bed2", "study"]:
			var o := _side_of(d.b, (int(d.side) + 2) % 4) if not d.has("own") else q; var rr: Rect2 = plan.rooms[d.b].r; var mid := rr.get_center().y if d.v else rr.get_center().x; var e := .47 if d.t > mid else -.47; var out: Vector3 = o.n; var ang := atan2(-out.z, out.x) + (.16 if (e > 0) == (out.x + out.z < 0) else -.16) * (-1.0 if d.v else 1.0); o.list.append([Street.raw("rooms", "door_in"), Transform3D(Basis(Vector3.UP, ang), c + (Vector3(0, 0, e) if d.v else Vector3(e, 0, 0)) + out * .09)])
	var fr := {}
	for q in sides: if q.s == 2 and q.room >= 0 and plan.rooms[q.room].ext[2] and (plan.rooms[q.room].r as Rect2).grow(.01).has_point(Vector2(0, size.y * .5)): fr = q
	if not fr.is_empty(): fr.list.append([Street.raw("rooms", "door_f"), Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0, size.y * .5 - Plan.T - .03))]); front = _mesh([[Street.raw("rooms", "door_fl"), Transform3D.IDENTITY]]); front.position = Vector3(-.5, 0, size.y * .5 - Plan.T - .03); front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fr.nodes.append(front)
	for q in sides: if not q.list.is_empty(): var mi := _mesh(q.list); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.nodes.append(mi); q.list = []
	if night: _lamps()
func _patch(q: Dictionary, t: float, o: Array, r: Rect2) -> void: # daylight on the floorboards
	var n: Vector3 = q.n; var v := absf(n.x) > .5; var d := minf(2.1, (r.size.x if v else r.size.y) - .7)
	if d < .6: return
	var s := Vector3(0, 0, .4) if v else Vector3(.55, 0, 0); var u := Vector3(0, 0, -1) if v else Vector3(1, 0, 0); var a: Vector3 = q.at + n * .42 + (Vector3(0, 0, t) if v else Vector3(t, 0, 0)) + Vector3(0, .036, 0); var hw: float = o[0] * .95
	var V := PackedVector3Array([a - u * hw, a + u * hw, a + u * hw * 1.05 + n * d + s, a - u * hw * 1.05 + n * d + s]); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = V; ar[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]); ar[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); m.surface_set_material(0, Mats.named("sunpatch")); var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
var dark := false
func _lamps() -> void:
	if dark: return
	var n := 0
	for R in plan.rooms: if n < 5 and R.k != "nook": var o := OmniLight3D.new(); var c: Vector2 = (R.r as Rect2).get_center(); o.position = Vector3(c.x, 2.0, c.y + (1.6 if R.k == "studio" else 0.0)); o.omni_range = 3.2 + maxf(R.r.size.x, R.r.size.y) * .55; o.light_energy = .62 if hi < 3 else .5; o.light_color = Color("ffcf94") if key == "home" or hi < 3 else Color("fff0da"); o.omni_attenuation = 1.1; add_child(o); lamps.append(o); n += 1
	if key == "home" and whose != -1 and not robbing and not Bills.power(): mains(false)
var lamps := []
## The electric: lamps out, and the room goes blue and dim
func mains(on: bool) -> void:
	for o in lamps: if is_instance_valid(o): o.light_energy = (.62 if hi < 3 else .5) if on else .10; o.light_color = Color("ffcf94") if on else Color("7fa2d8")

## Every frame: walls between the camera and the player go down, and nothing tall hides him.
func see(cam: Vector3, who: Vector3, dt: float) -> void:
	var c := cam - World.IN; var p := who - World.IN; var over := c.y > 7.0; mat.set_shader_parameter("eye", cam); mat.set_shader_parameter("hero", Vector4(who.x, who.y + 1.0, who.z, 0.0 if over or dark_peek else 1.0))
	lid.visible = c.y < hi - .12
	for l in shades: l[0].visible = not over and (l[1] as Vector3).distance_to(c) > (float(l[2]) if l.size() > 2 else (4.6 if hi < 3 else 5.6))
	for q in sides:
		var a: float = (c - q.at).dot(q.n); var b: float = (p - q.at).dot(q.n); var down: bool = over or (a < -.02) != (b < 0.0)
		if down and not over and q.room >= 0 and q.s >= 0 and absf(a - b) > .01: # and it is this bit of wall that is in the way, not the line it stands on
			var x := c.lerp(p, a / (a - b)); var wr: Rect2 = plan.rooms[q.room].r; var t: float = x.x if q.s % 2 == 0 else x.z; var lo: float = wr.position.x if q.s % 2 == 0 else wr.position.y; var up: float = wr.end.x if q.s % 2 == 0 else wr.end.y; down = t > lo - 2.2 and t < up + 2.2
		q.cut = move_toward(q.cut, 1.0 if down else 0.0, dt * 4.2); var h := lerpf(hi + .3, .222, smoothstep(0.0, 1.0, q.cut)); if h != q.get("h", -1.0): q.h = h; for n in q.nodes: n.set_instance_shader_parameter("lop", World.IN.y + h)
	for q in fronts_: q.n.visible = not over and (c - q.at).dot(q.out) > -.02
var dark_peek := false

## Free places to stand, for looking round.
func nooks(r: RandomNumberGenerator) -> Array:
	var o := []
	for i in 400:
		if o.size() >= 9: break
		var c := Vector3(r.randf_range(-size.x * .5 + .5, size.x * .5 - .5), 0, r.randf_range(-size.y * .5 + .5, size.y * .5 - 1.4))
		if plan.can_stand(Vector2(c.x, c.z)) and o.all(func(q): return q.distance_to(c) > 1.7) and c.distance_to(spawn) > 1.6: o.append(c)
	return o

## Surfaces things get left on: height and where
const TOPS := {trunk = [.60, -.25, 0], sewing = [.76, -.05, -.14], dressing = [.745, .1, -.05], hallt = [.82, .18, 0], jigsaw = [.73, .38, -.1], drawers = [.835, 0, 0], drawers_t = [1.115, 0, 0], sideboard = [.765, .30, 0], coffee_w = [.44, .02, -.06], coffee_g = [.405, .42, .18], coffee_c = [.375, .28, -.02], desk = [.765, .28, -.1], table = [.775, .40, -.24], table_s = [.775, -.16, -.12], island = [.955, .15, -.2], piano = [1.28, -.3, .12], bed1 = [.62, .1, -.5], bed2 = [.66, -.2, -.3], bed3 = [.70, .4, -.3], bed_mat = [.36, .1, -.4], bed_iron = [.62, .2, -.5], bed_four = [.70, .3, -.3], boxes = [.67, .05, .02], record = [.69, .2, -.1], table_l = [.78, .1, .2], fire_t = [1.2, .25, .0], fire_s = [1.33, .1, 0], fire_m = [1.22, .2, 0]}
const RUMMAGE := {trunk = "SEARCH THE TRUNK", dressing = "SEARCH THE DRESSING TABLE", dresser = "SEARCH THE DRESSER", hallt = "CHECK THE HALL TABLE", coats = "CHECK THE COAT POCKETS", sewing = "SEARCH THE SEWING BOX", drawers = "SEARCH THE DRAWERS", drawers_t = "SEARCH THE DRAWERS", wardrobe = "SEARCH THE WARDROBE", wardrobe_b = "SEARCH THE WARDROBE", lamp_n = "SEARCH THE BEDSIDE", sideboard = "SEARCH THE SIDEBOARD", cabinet_g = "SEARCH THE CABINET", desk = "SEARCH THE DESK", kitchen = "CHECK THE BISCUIT TIN", kitchen_s = "CHECK THE BISCUIT TIN", kitchen_m = "CHECK THE BISCUIT TIN", kitchen2 = "CHECK THE BISCUIT TIN"}
## How near to it can he stand, without leaving the room it is in? Tables in the way and beds against walls all count
func _get_at(p: Vector3, room) -> float:
	var bd := 99.0; var c := .2
	for z in range(int((p.z + size.y * .5 - 2.2) / c), int((p.z + size.y * .5 + 2.2) / c) + 1):
		for x in range(int((p.x + size.x * .5 - 2.2) / c), int((p.x + size.x * .5 + 2.2) / c) + 1):
			var i: int = z * plan.gx + x; if x < 0 or z < 0 or x >= plan.gx or i >= plan.reach.size() or plan.reach[i] != 2: continue
			var at := Vector3((x + .5) * c - size.x * .5, 0, (z + .5) * c - size.y * .5); var d := Vector2(at.x - p.x, at.z - p.z).length(); if d < bd and room_at(at) == room: bd = d
	return bd
func _loot(tier: int) -> void:
	plan._walkable(layout)
	var tops := []; var n := 4 + mini(tier, 4)
	for it in layout:
		if not TOPS.has(it[0]): continue
		var t: Array = TOPS[it[0]]; var x := Plan.xf(it[1], it[2], it[3]); var q := x * Vector3(t[1], 0, t[2]); if _get_at(Vector3(q.x, 0, q.z), room_at(q + x.basis.z * -.3)) < 1.2: tops.append(it)
	tops.shuffle()
	for it in tops:
		if n <= 0: break
		var k: String = DB.HOUSE_LOOT[tier].pick_random(); if k == "tv" and not it[0] in ["sideboard", "drawers", "drawers_t"]: k = "tablet"
		if k == "art": continue
		var q: Array = TOPS[it[0]]; var x := Plan.xf(it[1], it[2], it[3]) * Transform3D(Basis(Vector3.UP, randf_range(-.4, .4) if k != "tv" else 0.0), Vector3(q[1] if k != "tv" else 0.0, q[0], q[2])); n -= 1; _take(k, x)
	for h in plan.hang: # pictures worth having hang where the pictures hang
		if tier >= 3 and h[2] in ["pic_abs", "pic_por"] and randf() < .6: var q := _side_of(h[0], h[1]); var x := _on(q, "l_art", h[3], .02); if _get_at(Vector3(x.origin.x, 0, x.origin.z), room_at(x.origin + x.basis.z * -.3)) < 1.2: _take("art", x)
	for it in layout:
		if not RUMMAGE.has(it[0]): continue
		var c := Plan.rect_of(it[0], it[1], it[2], it[3]).get_center(); var p := Vector3(c.x, 0, c.y); if _get_at(p, room_at(p)) > maxf(foot(it[0]).x * .4, .3) + .62: continue
		pts.append({pos = p, label = RUMMAGE[it[0]], act = "rummage", r = maxf(foot(it[0]).x * .4, .3) + .75, room = room_at(p)})
	var rr := RandomNumberGenerator.new(); rr.seed = hash([plan.size, layout.size(), tier]); var had := pts.filter(func(p): return p.act.begins_with("loot") or p.act == "rummage").size() # a bare house still has something left lying about
	for p: Vector3 in nooks(rr):
		if had >= 5: break
		had += 1; _take(["trainers", "drill", "vinyl"][had % 3], Transform3D(Basis(Vector3.UP, rr.randf() * TAU), p))
func _take(k: String, x: Transform3D) -> void:
	var mi := _mesh([[Street.raw("rooms", "l_" + k), x]]); mi.set_instance_shader_parameter("glint", 1.0); var p := x.origin; p.y = 0; pts.append({pos = p, label = "TAKE " + (DB.LOOT[k][0] as String).to_upper(), act = "loot:" + k, r = 1.35, node = mi, room = room_at(p + x.basis.z * -.3), first = true})
func _rest(k: String, it: Array) -> float: ## how high up the thing under it is
	var y := 0.0; var c := Plan.rect_of(k, it[1], it[2], it[3]).get_center()
	for q in layout:
		if (q[0] as String).begins_with("l_") or not Plan.box_has(q[0]) or Plan.flat(q[0]): continue
		var h: float = Plan.bb(q[0])[2]; if h < 1.15 and Plan.rect_of(q[0], q[1], q[2], q[3]).grow(-.04).has_point(c): y = maxf(y, TOPS[q[0]][0] if TOPS.has(q[0]) else h)
	return y
