class_name Perk
## A little tree for every skill: two paths, two things on each, the second only after the first. A point comes at each of AT.
## Nothing here is a number for its own sake: each id is asked for somewhere in the game by on(), w() or p(), and the perks test checks that it is.
const AT := [5, 15, 30, 50]
const T := { # skill: [path, [id, name, what it does], [..]], [path, [..], [..]]
	academics = [["The books", ["ac_read", "Speed reader", "Studying takes half an hour less"], ["ac_photo", "Photographic memory", "You learn every subject 10% faster"]], ["The exam", ["ac_past", "Past papers", "One wrong answer forgiven in any exam"], ["ac_quiz", "Pub quiz champion", "Five more seconds a question on quiz machines"]]],
	tech = [["Honest work", ["te_clean", "Clean code", "Freelance jobs pay 15% more"], ["te_fast", "Seen this one before", "Freelance jobs take an hour less"]], ["Other work", ["te_alarm", "Alarm whisperer", "Alarms are easier to kill"], ["te_loop", "Loop the camera", "Twenty more seconds before anyone comes"]]],
	business = [["The shop floor", ["bu_supply", "Good suppliers", "Running costs are 15% lower"], ["bu_busy", "Word gets round", "Everything you own takes 8% more"]], ["The back office", ["bu_deal", "Hard bargain", "Businesses cost you 8% less"], ["bu_books", "Creative accounts", "Launder 25% more a day"]]],
	law = [["In court", ["la_mit", "Mitigating factors", "Sentences and fines are 12% lighter"], ["la_doubt", "Reasonable doubt", "Winning a case takes fewer right answers"]], ["On the street", ["la_rights", "Am I being detained?", "Quoting the law works far more often"], ["la_minor", "Barely an offence", "Everything goes down as 12% less serious"]]],
	charisma = [["Making friends", ["ch_warm", "Good first impression", "People warm to you 15% faster"], ["ch_number", "Number on a napkin", "You're far likelier to get a number"]], ["Making money", ["ch_haggle", "Never pay the sticker", "Another 4% off anything you haggle for"], ["ch_seller", "Sell sand to the beach", "Your own goods fetch 10% more"]]],
	medicine = [["Yourself", ["me_mend", "Clean dressing", "You heal half as fast again"], ["me_gut", "Iron stomach", "Going hungry hurts half as much"]], ["The ward", ["me_ward", "Bedside manner", "Shifts at the hospital pay 10% more"], ["me_calm", "Seen worse", "Hospital shifts tire you 30% less"]]],
	art = [["At the easel", ["ar_light", "Quick hand", "The light lasts longer while you paint"], ["ar_shop", "Room on the wall", "Three more places in your online shop"]], ["Selling", ["ar_eye", "A good eye", "Your pictures are worth 12% more"], ["ar_name", "A name people know", "Buyers in the street go 15% higher"]]],
	ball = [["The dugout", ["ba_shape", "Knows a shape", "Your teams start with a better plan"], ["ba_talk", "The team talk", "Your calls in a match come off more often"]], ["The bookies", ["ba_odds", "A friend at the counter", "Odds 5% better on every bet"], ["ba_study", "Watches the tape", "Watching sport teaches you half as much again"]]],
	music = [["The playing", ["mu_hands", "Relaxed hands", "More room for error on every note"], ["mu_learn", "Practises properly", "Instruments go up 15% faster"]], ["The crowd", ["mu_case", "Open case", "Busking with an instrument earns 25% more"], ["mu_fame", "That tune", "Playing well makes you known 25% faster"]]],
	singing = [["The voice", ["si_breath", "Breath control", "More room for error on every line"], ["si_learn", "Sings in the shower", "Singing goes up 15% faster"]], ["The crowd", ["si_case", "Heard you from the station", "Singing in the street earns 25% more"], ["si_fame", "Goosebumps", "Singing well makes you known 25% faster"]]],
	comedy = [["The timing", ["co_beat", "The pause", "More room for error on every punchline"], ["co_learn", "Writes it all down", "Comedy goes up 15% faster"]], ["The room", ["co_tip", "Passes the hat", "Tips after a set are 30% bigger"], ["co_fame", "Quoted at work", "A good set makes you known 25% faster"]]],
	stage = [["Nerves", ["st_calm", "Been up there before", "Everything on stage is a bit more forgiving"], ["st_easy", "Makes it look easy", "Busking tires you half as much"]], ["The bill", ["st_fee", "Knows their worth", "Paid gigs pay 15% more"], ["st_tip", "One for the road", "Tips after a gig are 20% bigger"]]],
	esports = [["The ladder", ["es_climb", "Grinder", "Winning ranked moves you up 20% further"], ["es_tilt", "Never tilts", "Losing ranked costs you 20% less"]], ["The scene", ["es_prize", "Reads the contract", "Prize money is 20% bigger"], ["es_fame", "Clip machine", "Winning a cup makes you known 50% faster"]]],
	football = [["On the ball", ["fo_touch", "First touch", "Better passing and dribbling"], ["fo_boot", "Top corner", "Better shooting"]], ["Off the ball", ["fo_engine", "Engine", "Quicker over the ground, all game"], ["fo_bonus", "Good agent", "Match fees and win bonuses are 15% bigger"]]],
	cricket = [["Batting", ["cr_eye", "Watches it early", "A wider middle to your bat"], ["cr_long", "Long handle", "The ball goes 6% further"]], ["Bowling", ["cr_line", "Metronome", "The ball lands nearer where you meant"], ["cr_pace", "Extra yard", "Half a yard quicker, and they notice"]]],
	rugby = [["With the ball", ["ru_low", "Low to the ground", "Harder to bring down"], ["ru_arm", "Straight arm", "Your hand-off works more often"]], ["The hard yards", ["ru_lungs", "Eighty-minute lungs", "Sprinting tires you 20% less"], ["ru_ruck", "Lives in the ruck", "You win the ball on the floor 25% faster"]]],
	golf = [["The long game", ["go_drive", "Through the hips", "Six more yards on every full shot"], ["go_wind", "Under the wind", "The wind moves your ball 25% less"]], ["The short game", ["go_putt", "Dies at the hole", "Putts drop from a little further out"], ["go_rough", "Seen worse lies", "Rough and sand cost you half as much"]]],
	repair = [["The bench", ["re_hands", "Steady fingers", "Mending things goes right more often"], ["re_time", "Knows which screw", "Mending takes a quarter less time"]], ["The road", ["re_car", "Own mechanic", "Your car wears 25% slower"], ["re_bike", "Oils the chain", "Your bike lasts 30% longer"]]],
	fitness = [["Speed", ["fi_wind", "Second wind", "Sprinting costs 15% less stamina"], ["fi_legs", "Long stride", "You run 5% faster"]], ["The long haul", ["fi_day", "Up with the gulls", "You tire 12% slower through the day"], ["fi_back", "Quick breather", "Stamina comes back 25% faster"]]],
	strength = [["The fight", ["sg_heavy", "Heavy hands", "Everything you swing hits 8% harder"], ["sg_hide", "Thick skin", "You take 8% less damage"]], ["The lifting", ["sg_lift", "Bends the knees", "Heavy things count as ten levels lighter"], ["sg_dock", "Worth two men", "Shifts at the docks pay 12% more"]]],
	cooking = [["The food", ["ck_big", "Proper portions", "Your own meals fill you 20% more"], ["ck_batch", "One for tomorrow", "One extra portion whenever there are leftovers"]], ["The kitchen", ["ck_heat", "Knows the pan", "Easier to get right on the heat"], ["ck_slow", "Eats sensibly", "You get hungry 10% slower"]]],
	fishing = [["The water", ["fs_still", "Sits still", "Bites come 15% sooner"], ["fs_strike", "Feels the nibble", "Longer to strike when one takes"]], ["The catch", ["fs_line", "Lets it run", "Easier to land once it's on"], ["fs_trade", "Knows the fishmonger", "Your catch sells for 15% more"]]],
	driving = [["At the wheel", ["dr_eco", "Light right foot", "You use 20% less petrol"], ["dr_fast", "Heavy right foot", "5% more top speed"]], ["Under it", ["dr_wire", "Knows the loom", "Hot-wiring gives you more room"], ["dr_knock", "Gentle crashes", "Knocks do 25% less damage"]]],
	retail = [["The till", ["rt_pay", "Fastest on the belt", "Shifts at Fresh & Save pay 8% more"], ["rt_boss", "Employee of the month", "Your boss warms to you faster"]], ["The shop", ["rt_feet", "Comfy shoes", "Shifts there tire you 30% less"], ["rt_disc", "Staff discount", "4% off whenever you haggle, in uniform or not"]]],
	gambling = [["The floor", ["ga_back", "Loyalty card", "£10 of free chips every day"], ["ga_rope", "Friend of the house", "Behind the rope from level 15"]], ["The machines", ["ga_nudge", "Knows the reels", "One extra nudge whenever you get any"], ["ga_quiet", "Quiet hands", "Machines are slower to notice dirty notes"]]],
	brawling = [["Hitting", ["br_combo", "Combination", "Finishers with bare hands hit 20% harder"], ["br_show", "Crowd pleaser", "Showtime comes a hit sooner"]], ["Not being hit", ["br_roll", "Rolls with it", "Punches do 8% less to you"], ["br_name", "A reputation", "People back down from you more often"]]],
	weapons = [["Up close", ["we_grip", "Good grip", "Bats, bars and blades hit 8% harder"], ["we_quick", "Quick hands", "You swing 12% faster"]], ["Far off", ["we_aim", "Breathes out first", "You hit what you aim at more often"], ["we_quiet", "Out of sight", "A shot carries 20% less far"]]],
	pickpocket = [["The lift", ["pi_feel", "Feels the lining", "A bigger pocket to stop inside"], ["pi_fold", "Leaves the wallet, takes the fold", "Pockets hold 25% more"]], ["The sleeve", ["pi_sleeve", "Up the sleeve", "Shoplifting gets noticed less"], ["pi_keys", "Jingles", "You find car keys twice as often"]]],
	burglary = [["The way in", ["bg_pins", "Counts the pins", "Every lock gives you more room"], ["bg_time", "In and out", "Fifteen more seconds in the house"]], ["The haul", ["bg_soft", "Socks over shoes", "You make 12% less noise indoors"], ["bg_fence", "The fence likes you", "Stolen goods sell for 10% more"]]],
	dealing = [["Buying", ["de_bulk", "Buys the box", "Supply costs 8% less"], ["de_seat", "Never carries it all", "Deals draw attention from 25% less far away"]], ["Selling", ["de_price", "Knows what it's worth", "Everything sells for 8% more"], ["de_tip", "Regulars", "You learn the trade 15% faster"]]],
	holdups = [["The counter", ["ho_time", "Nobody's a hero", "Three more seconds at the till"], ["ho_nerve", "Steady voice", "Easier to keep them just frightened enough"]], ["The door", ["ho_safe", "And the float", "Tills give up 15% more"], ["ho_gone", "Gone before the siren", "Four more seconds before anyone sets off after you"]]],
	stealth = [["Unheard", ["sh_feet", "Rolls the foot", "You make 12% less noise indoors"], ["sh_shadow", "Keeps to the edge", "People take 12% longer to notice you"]], ["Unseen", ["sh_nobody", "Nobody special", "Crimes are seen from 15% less far away"], ["sh_gone", "Lies low", "Being wanted wears off 25% faster"]]]}
static func got() -> Array:
	if not G.s.has("perks"): G.s.perks = []
	return G.s.perks
static func on(id: String) -> bool: return id in G.s.get("perks", [])
static func w(id: String, k: float) -> float: return k if on(id) else 1.0 ## a multiplier that only counts once he has it
static func p(id: String, k: float) -> float: return k if on(id) else 0.0 ## and something added on
static func earned(k: String) -> int: var l := G.lvl(k); return AT.filter(func(a): return l >= a).size()
static func spent(k: String) -> int:
	var n := 0
	for path in T[k]: for i in [1, 2]: n += int(on(path[i][0]))
	return n
static func points(k: String) -> int: return maxi(0, earned(k) - spent(k)) if T.has(k) else 0
static func spare() -> int:
	var n := 0
	for k in T: n += points(k)
	return n
static func open(k: String, a: int, i: int) -> bool: ## a: which path. i: 1 or 2. Could he have it now?
	return points(k) > 0 and not on(T[k][a][i][0]) and (i == 1 or on(T[k][a][1][0]))
static func take(k: String, a: int, i: int) -> bool:
	if not open(k, a, i): return false
	got().append(T[k][a][i][0]); return true
static func next_at(k: String) -> int: var n := earned(k); return AT[n] if n < AT.size() else 0
