class_name Career
extends RefCounted
## What makes one job different from another: the work at each rung, what goes wrong on a shift, the interview for the next rung up, the side of the job he picks once he's good at it,
## what the staff get for nothing, and days off and pay rises. The rungs and the wages themselves are in DB.CAREERS.
## G.s.job may also have: spec (0 or 1), rise (extra pay, .04 = 4%), off (a day booked off), left (days off still to take), asked (when he last asked for a rise), n (shifts here), turn (when he was last turned down)
const J := {
	retail = {do = [["till", "On the tills", "Drag everything over the glass and into the bags. Anything marked 18 wants ID first"], ["shelf", "Filling up", "Find the gap each one goes in before the doors open"], ["desk", "The rota", "Eleven people, five days off each wants. Read the rule, read the page, stamp it"], ["desk", "Running the shop", "Everything is your problem now. Read the rule, stamp the page"], ["desk", "Nine shops", "And a car that smells of sandwiches. Read the rule, stamp the page"]],
		ev = [[["A woman has emptied her whole purse onto the belt. She's £1.20 short, and there's a baby's milk in the bag."], ["Put the £1.20 in yourself", 4.0, "She doesn't say thank you. She can't."], ["Take the milk off", -3.0, "The queue goes very quiet."], ["Call it damaged stock", 5.0, "\"Damaged?\" says your manager. \"Damaged,\" you say."]],
			[["Two lads are putting steaks down their joggers in aisle four."], ["Ask if they need a basket", 5.0, "They put back three out of four."], ["You didn't see anything", -2.0, "Head office did. It's in the figures by Friday."], ["Rugby tackle", -4.0, "Company policy has a page about this. It's now two pages."]],
			[["The freezer alarm's going, and it's four thousand pounds of fish fingers."], ["Move the lot by hand", 6.0, "You can't feel your fingers. Appropriately."], ["Ring the engineer, then have a tea", 2.0, "He comes. Eventually."], ["Silence the alarm", -8.0, "It was going for a reason."]]],
		ask = [["A cashier's till is £40 down, second time this month.", ["Count it again with them, privately", 2], ["Watch the camera first", 1], ["Say it in front of everyone", 0]], ["It's Christmas Eve and three people have rung in sick.", ["Ring round, and take a till yourself", 2], ["Shut half the tills", 1], ["Ring in sick", 0]]],
		spec = [["Fresh", "Bread, fruit, fish. Early starts, better money", "pay"], ["The people", "Rotas, training, tears in the stockroom. You'll be liked for it", "perf"]], got = "The reduced shelf before anybody else sees it"},
	kitchen = {do = [["fryer", "Chips up", "Drop it in the oil, lift it out golden, put it on the right order"], ["fryer", "Six pans at once", "The fat doesn't care about your feelings. In, out golden, right order"], ["fryer", "On the pass", "Table four, table nine, table four again. In, out golden, right order"], ["desk", "The menu and the margin", "A nice fish costs what? Read the rule, stamp the page"]],
		ev = [[["The food inspector's here, and there's a mouse on the prep table washing its face."], ["Say it's the chef's", 1.0, "One star off, for the hat."], ["Bin everything, start again", 6.0, "Four hours of work, gone. Five stars on the door, kept."], ["Stand in front of it", -5.0, "It climbs onto your shoulder."]],
			[["Someone's sent the cod back three times. The third time he hadn't tasted it."], ["Cook it a fourth time, perfectly", 4.0, "He eats it in silence. That's as good as it gets."], ["Take it out yourself and wait", 3.0, "He tastes it. \"Fine,\" he says. You keep standing there. \"Lovely,\" he says."], ["Send out the same one", -1.0, "\"Much better,\" he says. You'll never tell anybody."]],
			[["The new kid's burned his arm on the fryer and is trying to hide it."], ["Cold tap, twenty minutes, sit with him", 6.0, "He's fine. He'd have scarred."], ["Butter. My nan swore by it", -4.0, "Your nan was wrong about a lot."], ["Tell him to toughen up", -6.0, "He doesn't come back tomorrow."]]],
		ask = [["The fish man's late and there's a queue out the door.", ["Sell what's there and say so", 2], ["Buy some off the shop next door", 1], ["Frozen, and don't mention it", 0]], ["How do you know when the oil's done?", ["Smell it, look at it, change it on Fridays anyway", 2], ["When it's dark", 1], ["When somebody complains", 0]]],
		spec = [["The fish", "The best cod on the south coast, and they'll pay for it", "pay"], ["The kitchen", "You run a happy one, so everybody turns up. Even you", "ease"]], got = "Your tea, every shift"},
	health = {do = [["bed", "Beds and corridors", "Slide your thumb to steer. Don't hit anybody who isn't already in a bed"], ["triage", "The waiting room", "Who needs seeing first? Red now, amber soon, green can wait"], ["theatre", "Steady hands", "Wipe it clean, lift out the splinters slowly, then close him up"], ["theatre", "The hard ones", "They only send you the ones nobody else will touch. Slowly"]],
		ev = [[["An old man on the ward thinks you're his son. His son isn't coming."], ["Be his son for ten minutes", 5.0, "He tells you to mind the bike. You say you will."], ["Gently put him right", 1.0, "He cries, and then forgets why."], ["Find somebody else to do it", -2.0, "There isn't anybody else."]],
			[["The chart says ten milligrams. It has always been one."], ["Stop, and ring the doctor", 7.0, "\"Christ,\" says the doctor. That's the whole phone call."], ["Give what it says", -12.0, "He's all right, in the end. You're not, for a week."], ["Split the difference", -8.0, "That isn't how any of this works."]],
			[["Thirteen hours in, somebody's threatening to hit you over a vending machine."], ["Sit down next to him and ask who he's here with", 6.0, "It's his wife. It's not good. He eats the crisps you buy him."], ["Call security", 2.0, "Security is Derek. Derek's on his break."], ["Offer him the first swing", -6.0, "There's a form for that too."]]],
		ask = [["You've made a mistake, and nobody's noticed.", ["Tell the patient and write it down", 2], ["Tell a friend on the ward", 1], ["Nobody's noticed", 0]], ["Two crash calls at once. One of you.", ["Nearest one, and shout for help on the way", 2], ["Whoever's youngest", 1], ["Ring somebody and ask", 0]]],
		spec = [["Theatre", "Steady hands, long hours, better money", "pay"], ["The community", "Front rooms and biscuits, and you're home by four", "short"]], got = "Seen straight away at A&E"},
	tech = {do = [["debug", "Read the code", "One line in each is wrong. Tap it"], ["debug", "Somebody else's code", "It was written by a man called Keith, and Keith is dead. Tap the line that's wrong"], ["pipes", "The whole system", "It's on fire, and it's yours. Turn the pieces until every machine is lit"], ["desk", "The board", "Explain a server to a man with a yacht. Read the rule, stamp the page"]],
		ev = [[["You've deleted the live database. Only you know."], ["Say so, now, out loud", 7.0, "Forty minutes later it's back. People make you tea. Nobody forgets, but nobody shouts."], ["Restore it quietly", 1.0, "It works. You don't sleep."], ["Blame the interns", -9.0, "You haven't got any interns."]],
			[["The client wants a button that 'does what they're thinking'."], ["Ask what they were trying to do", 5.0, "They wanted to print something. They wanted to print one thing."], ["Build a button that does nothing", 2.0, "They love it."], ["Laugh", -4.0, "The microphone was on."]],
			[["There's a hole in the website anybody could read card numbers through. Launch is in an hour."], ["Stop the launch", 6.0, "It costs them a day. It would have cost them the company."], ["Launch, fix it after", -5.0, "Somebody in Belarus sends a thank you note."], ["Email yourself so there's proof", 1.0, "It launches. You've got your proof. It's a cold sort of comfort."]]],
		ask = [["It's five o'clock on Friday, and somebody wants to put a change live.", ["Monday", 2], ["If they stay and watch it", 1], ["Go on then", 0]], ["Your best developer's rude to everyone.", ["Then they're not your best developer", 2], ["Have a word, in private", 2], ["Put them in a room on their own", 0]]],
		spec = [["Security", "You break in for a living, with a letter that says you can", "pay"], ["From home", "Same money, no commute, and nobody sees the pyjamas", "short"]], got = "All the coffee you can stand"},
	law = {do = [["filing", "The filing room", "It's in there somewhere. Drag each one to the right drawer"], ["evidence", "In front of the judge", "He's lying about something. Put your finger on the thing that proves it"], ["evidence", "The big one", "Your name's on the door, so it's your neck. Find what proves the lie"]],
		ev = [[["Your client's just told you he did it. You're in court in nine minutes."], ["You can't say he didn't. Test their evidence", 6.0, "Their evidence isn't any good. It never had to be about him."], ["Tell the judge", -8.0, "There's a word for that, and it's 'struck off'."], ["Pretend you're deaf in that ear", 0.0, "He says it again, louder."]],
			[["A woman's being thrown out of her flat on Friday. She's got eleven pounds."], ["Take it for nothing", 5.0, "The notice has the wrong date on it. She's still there."], ["Give her the number for the council", 1.0, "It rings and rings."], ["Take the eleven pounds", -4.0, "You frame it. It was meant to be funny."]],
			[["The other side have sent you a bundle by mistake. All of it. Their whole case."], ["Send it back unread, and say so", 6.0, "Their solicitor owes you one for the rest of his life."], ["Read one page", -3.0, "It's always the one page."], ["Photocopy it", -9.0, "The photocopier keeps a log. Everything keeps a log."]]],
		ask = [["The firm's oldest client wants something that's nearly legal.", ["Tell them no, and what they can do", 2], ["Tell them no", 1], ["Nearly is fine", 0]], ["You're going to lose tomorrow. What do you tell the client?", ["That, today", 2], ["That it'll be difficult", 1], ["To wear a tie", 0]]],
		spec = [["Crime", "Police stations at three in the morning. You learn fast, and you know the ropes when it's you", "xp"], ["Property", "Hedges, drains, enormous fees", "pay"]], got = "Your own fines, argued down"},
	docks = {do = [["stack", "Put your back into it", "Tap to let go. Keep the pile straight"], ["crane", "Forty tonnes on a string", "Slide to move the crane, tap LOWER over the mark. Not over Bernie"], ["routes", "Everything that floats", "Nine boats, four berths, one tide. Draw each one a way in"]],
		ev = [[["A crate's split. It's all trainers, and nobody's looking."], ["Tape it up, log it", 4.0, "Bernie had counted them already. Bernie counts everything."], ["One pair. Your size", -3.0, "Two left feet."], ["Tell Bernie", 5.0, "He gives you a nod. You've seen him give two."]],
			[["The new lad's walking under a load, on his phone."], ["Shout, and stop the crane", 7.0, "He says he was fine. He's shaking, though."], ["He'll learn", -8.0, "He nearly doesn't."], ["Ring his phone", 3.0, "\"Who's this?\" \"LOOK UP.\""]],
			[["There's a noise from a container. It's knocking."], ["Open it, ring an ambulance", 8.0, "Six people, a day from dead. They all live. You don't talk about it at home."], ["Tell the foreman", 3.0, "He's already running."], ["It's the metal cooling", -9.0, "It isn't. Somebody else opens it."]]],
		ask = [["A gale's coming in, and the captain wants unloading now.", ["No. Not in that", 2], ["Half now, half after", 1], ["He's the captain", 0]], ["Somebody's drinking on shift.", ["Off the quay, and home in a taxi", 2], ["Coffee, and watch him", 1], ["Have one with him", 0]]],
		spec = [["Heavy lifts", "Turbine blades and other people's yachts. Big money", "pay"], ["The pilot boat", "Out at dawn to bring them in. You're finished by lunch", "short"]], got = "A box of fish off the last boat"},
	garage = {do = [["scrub", "Car wash", "Rub until it shines", "car"], ["wheel", "Wheels off, wheels on", "Circle each nut to undo it, swap the wheel, do them up again"], ["wheel", "The one that comes back every week", "Circle each nut to undo it, swap the wheel, do them up again"], ["desk", "Running the workshop", "Four ramps, nine cars, one kettle. Read the rule, stamp the page"]],
		ev = [[["The customer thinks she needs a new gearbox. She needs a two-quid clip."], ["Two quid", 7.0, "She sends you eleven friends."], ["Two quid, and forty for finding it", 3.0, "That's fair. She thinks so too, just about."], ["New gearbox", -5.0, "Her brother's a mechanic."]],
			[["You've finished the brakes, and there's a bolt left over."], ["Take it all apart again", 6.0, "It was from the last car. You'll sleep, though."], ["In the drawer with the others", -8.0, "There are a lot of others."], ["Ask who's missing one", 1.0, "Everybody looks at the floor."]],
			[["He's offering you two hundred to wind a clock back sixty thousand miles."], ["No, and he can take it elsewhere", 5.0, "He does. There's always an elsewhere."], ["Take it, don't do it", 0.0, "He can hardly complain to anybody.", 200], ["Take it, do it", -6.0, "The boss knows every car in this town by its cough.", 200]]],
		ask = [["A car's failed, and the owner's crying in reception.", ["Show them what's urgent and what can wait", 2], ["Knock a bit off", 1], ["Pass it", 0]], ["How do you find a noise that only happens on hills?", ["Go for a drive up a hill", 2], ["Plug the computer in", 1], ["Turn the radio up", 0]]],
		spec = [["Classics", "Old cars, rich owners, no computers", "pay"], ["Electric", "Nobody else here understands them. You'll learn twice as much", "xp"]], got = "Half price in the workshop"},
	homes = {do = [["filing", "Keys", "Forty hooks, forty keys, forty folders. Drag each one to the right drawer"], ["match_", "The viewing", "'Compact' means small. 'Lively' means sirens. Drag the key to the house they're describing"], ["value", "What's it worth?", "Slide the board to the price you'd put on it"], ["desk", "The whole branch", "Six people in gilets, all looking at you. Read the rule, stamp the page"]],
		ev = [[["They love it. They haven't noticed the damp behind the wardrobe."], ["Move the wardrobe", 5.0, "They knock four grand off, and they trust you with their own sale."], ["\"Lovely big wardrobe\"", -3.0, "They ring in November. They ring a lot in November."], ["Mention the 'natural cooling'", 0.0, "They laugh. They think you're joking."]],
			[["The landlord wants 'no benefits' on the advert."], ["Tell him it's against the law, and why", 6.0, "He grumbles, then lets it to a nurse with two kids."], ["Leave it off, tell people on the phone", -6.0, "One of them was recording."], ["Pretend you forgot", 2.0, "He never reads them anyway."]],
			[["You've got the wrong keys, and nine people are waiting on the pavement."], ["Own up, run back", 3.0, "Two leave. The one who buys it doesn't."], ["Do the viewing through the window", 4.0, "\"And there, if you jump, is the kitchen.\""], ["Shoulder the door", -5.0, "It was the wrong house, too."]]],
		ask = [["Two offers. The higher one's from somebody you don't like the look of.", ["Tell the seller everything, let them pick", 2], ["Take the higher one", 1], ["Take the nicer one", 0]], ["What's the first thing you do in an empty house?", ["Open the windows", 2], ["Turn every light on", 2], ["Check the loo works", 0]]],
		spec = [["Sea views", "Eleven houses a year, and a commission on each", "pay"], ["Lettings", "Everybody needs somewhere. You'll know half the town", "perf"]], got = "First look at what's coming up"},
	bank = {do = [["change", "Counting out", "Give them exactly that much. The duds go in the tin"], ["desk", "Good advice", "He wants to put it all on a restaurant. Read the rule, stamp the page"], ["desk", "Yes or no", "Somebody's whole life on two sides of paper. Read the rule, stamp it"], ["desk", "Head office", "The carpet is thicker here. Read the rule, stamp the page"]],
		ev = [[["An old lady's taking out six thousand in cash. There's a man on her phone telling her to hurry."], ["Take the phone, talk to him", 8.0, "He hangs up. She's got a nephew's wedding to pay for, and now she can."], ["It's her money", -7.0, "It was."], ["Say the computer's down", 6.0, "The computer's never down. She'll thank you on Thursday."]],
			[["He's been in every Friday for a year to pay in four thousand in fives. He 'has a hot tub'."], ["Fill in the form", 5.0, "There's a form for hot tubs."], ["Ask about the hot tub", 2.0, "He describes a bath."], ["Take an envelope", -8.0, "It's all fives.", 150]],
			[["The machine's given a lad ten times what he asked for, and he's brought it back."], ["Tell his mum, his school and the paper", 5.0, "He gets a biscuit tin and a photograph."], ["Say thanks", 2.0, "You can see him doing the sum all the way home."], ["\"What money?\"", -10.0, "There's a camera. It's a bank. There are nine cameras."]]],
		ask = [["The numbers say no. You think yes.", ["Say no, and tell them what would make it yes", 2], ["Send it upstairs", 1], ["Say yes", 0]], ["Your own mother wants a loan.", ["Somebody else has to look at it", 2], ["Same rules as everyone", 1], ["How much?", 0]]],
		spec = [["Business lending", "You decide who gets to open a shop. It pays", "pay"], ["The branch", "In at nine, out at three, like the old days", "short"]], got = "A word about your credit"},
	school = {do = [["klass", "Evening class", "Grown adults, and four of them are called Alfie. Tap whoever's up to something before it spreads"], ["marking", "A pile of marking", "Tick it or cross it"], ["marking", "The dissertations", "Two hundred people and one of them was awake. Tick it or cross it"], ["desk", "The whole college", "The roof leaks on a rota. Read the rule, stamp the page"]],
		ev = [[["One of them hasn't got lunch. That's three days."], ["\"I always make too much\"", 7.0, "You make too much for the rest of the year."], ["Tell the office", 4.0, "Somebody rings home. It's the right thing. It doesn't feel like it."], ["Not your business", -6.0, "He falls asleep in second lesson."]],
			[["\"When will we ever use this?\""], ["Work out what his phone's really costing him", 6.0, "The room goes silent. Then everybody gets their phone out, and for once that's fine."], ["\"In the exam\"", 0.0, "Honest, at least."], ["\"You won't. I haven't\"", 2.0, "They like you now. It isn't clear that's good."]],
			[["Two identical essays. One of them's hers."], ["Ask each of them what it means", 6.0, "She talks for ten minutes. He says it's about a man."], ["Nought for both", -4.0, "She doesn't put her hand up again."], ["Say nothing", -2.0, "He gets a B. It was a better essay than that."]]],
		ask = [["A bright one's stopped turning up.", ["Go and find out why", 2], ["Write home", 1], ["Mark them absent", 0]], ["Nobody passed the mock.", ["Then I taught it badly. Again, differently", 2], ["Extra lessons", 1], ["It was a hard paper", 0]]],
		spec = [["Exam classes", "You've written half the papers. They pay for that", "pay"], ["The ones nobody else will have", "You'll learn more than they do", "xp"]], got = "Half price on any course"},
	pt = {do = [["scrub", "Wiping down the machines", "Nobody wants the last one's puddle. Rub until it shines", "gym"], ["beat", "Forty minutes, no stopping", "Swipe the way the arrow points, on the beat"], ["spotter", "One to one", "Tap the low side to keep the bar level. Shout when they stick"], ["desk", "Running the place", "Everybody joins in January. Read the rule, stamp the page"]],
		ev = [[["Somebody's got a hundred and forty kilos over their neck, and no idea."], ["Step in, take the weight", 7.0, "He says he had it. You both know what he had."], ["Film it", -7.0, "It's a hard watch."], ["Shout advice from over here", -2.0, "He turns his head to listen. You run."]],
			[["She's here twice a day, every day, and there's less of her every week."], ["Sit her down. Not as a trainer", 7.0, "She's angry. She comes back in the spring, better, and finds you to say so."], ["Give her a lighter plan", 2.0, "She does it twice."], ["She's a good customer", -6.0, "Until she isn't."]],
			[["A man's selling something in a plain bottle in the changing room."], ["Out, and don't come back", 5.0, "He leaves a bottle behind. You pour it down the sink. The sink smokes."], ["Ask what's in it", 1.0, "\"Confidence,\" he says."], ["Take a cut", -5.0, "Fifty quid. Three people get very angry about parking that week.", 50]]],
		ask = [["He's paid for ten sessions and hates every one.", ["Find the thing he doesn't hate", 2], ["Be nicer", 1], ["He's paid", 0]], ["What's the hardest exercise there is?", ["Coming back the second time", 2], ["The one you're bad at", 1], ["Burpees", 0]]],
		spec = [["Private clients", "Big houses, personal gyms, silly money", "pay"], ["Rehab", "People learning to walk again. You'll learn a lot", "xp"]], got = "A workout with every shift"},
	casino = {do = [["tray", "Chips, ashtrays, smiles", "Lean against the tilt. It's a long way to table nine"], ["payout", "Dealing", "Pay the winners exactly what they're owed"], ["eyes", "Watching hands", "One of them's touching chips after the bell. Point at them"], ["desk", "The house", "It always wins. That's you. Read the rule, stamp the page"]],
		ev = [[["He's lost the lot. He's taking off his wedding ring."], ["Close his account, get him a taxi", 7.0, "He swears at you. In March there's a card, with no name in it."], ["\"We don't take jewellery, sir\"", 3.0, "He goes to the pawn shop. It's shut."], ["Fetch the scales", -7.0, "Even Vinny looks at you."]],
			[["You've paid a red bet on black, and she hasn't said a word."], ["Stop the table, put it right", 5.0, "She'd have told you. She says."], ["Let it go", -4.0, "The ceiling saw. The ceiling sees everything."], ["Wink", 1.0, "She tips you exactly half.", 40]],
			[["A regular slides you a hundred under a beer mat. He'd like to know what the next card 'feels' like."], ["Slide it back", 5.0, "He laughs. He works for the owner. That was a test."], ["Keep it, tell him nothing", -5.0, "He works for the owner. That was a test.", 100], ["\"Papery\"", 3.0, "He works for the owner. The owner's had it printed on a mug."]]],
		ask = [["Somebody's winning. A lot. For hours.", ["Watch, and bring them a sandwich", 2], ["Change the dealer", 1], ["Ask them to leave", 0]], ["Your friend walks in and sits at your table.", ["Swap tables, tell the pit boss", 2], ["Deal him the same as anyone", 1], ["Nod at the good ones", 0]]],
		spec = [["The high rollers' room", "Quiet voices, enormous tips", "pay"], ["The training school", "You make croupiers out of cleaners, and everyone's grateful", "perf"]], got = "Tips, in your hand, every night"}}
const ASK := [["Why should it be you?", ["Because I'm already doing half of it", 2], ["Because I want it", 1], ["Because it's more money", 0]], ["Tell me about something you got wrong.", ["A real one, and what you do differently now", 2], ["\"I work too hard\"", 0], ["A small one", 1]],
	["Someone who's been here twenty years wanted this job. They're under you now.", ["Ask them what I'm missing", 2], ["Leave them alone", 1], ["Show them who's boss", 0]], ["What would you change first?", ["Nothing for a month. I'd listen", 2], ["One thing: the thing everybody moans about", 2], ["Everything", 0]],
	["Where do you see yourself in five years?", ["Doing this well, and training the next one", 2], ["Your chair", 1], ["Not here", 0]], ["Can you do weekends?", ["If you do yours", 2], ["If I have to", 1], ["What's it to you?", 0]]]
const KIND := {pay = "12% more money", perf = "The boss thinks better of you, faster", short = "An hour and a half shorter, for the same pay", ease = "Half as tiring", xp = "A third more experience"}
static func j() -> Dictionary: return G.s.job
static func c() -> Dictionary: return DB.CAREERS[j().id]
static func of(id: String, r := 0) -> bool: return str(j().id) == id and int(j().rank) >= r
static func spec(k: String) -> bool: return str(j().id) != "" and j().has("spec") and J[j().id].spec[int(j().spec)][2] == k
static func has(q: String) -> bool: return q == "" or q in G.s.quals or (q == "deg" and G.s.quals.any(func(x): return (x as String).begins_with("deg_")))
static func paper(q: String) -> String: return "any degree" if q == "deg" else DB.COURSES[q].name
static func rate() -> float: return float(c().ranks[int(j().rank)][1]) * (1.0 + float(j().get("rise", 0.0))) * (1.12 if spec("pay") else 1.0)
static func hours() -> float: return c().hours - (1.5 if spec("short") else 0.0)
## The next time he is expected: [days from today, hour], or nothing. The one place that knows; the bed, the phone and the goal all ask here
static func shift(from_h := -1.0) -> Array:
	if str(j().id) == "": return []
	var h: float = G.h() if from_h < 0.0 else from_h; var today := int(G.s.day)
	for d in 9:
		if (G.weekday() + d) % 7 > 4 or int(j().get("off", -1)) == today + d: continue
		if d == 0 and (int(j().worked) == today or h > float(c().start) + float(c().hours) - 1.5): continue
		return [d, float(c().start)]
	return []
static func shift_note() -> String: ## for somebody about to go to bed: what tomorrow, or the rest of today, wants of him
	var s := shift(); if s.is_empty(): return "No job to get up for"
	var wakes := 0 if G.h() < 7.0 else 1; var d := int(s[0]); var t := "%d:00" % int(s[1])
	if d == 0 and wakes == 1: return "Your shift started at %s" % t if G.h() > s[1] else "Work starts at %s today" % t
	if d == wakes: return "Work starts at %s" % t
	return "Day off. Next shift %s at %s" % ["tomorrow" if d == 1 else str(["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][(G.weekday() + d) % 7]), t]
static func title() -> String: return c().ranks[int(j().rank)][0] + (", " + (J[j().id].spec[int(j().spec)][0] as String).to_lower() if j().has("spec") else "")
static func col() -> Color: return Color(DB.SKILLS[c().skill][2])

## the work itself, different at each rung
static func task() -> float:
	var L: Array = J[j().id].do; var r := mini(int(j().rank), L.size() - 1); var q: Array = L[r]
	return await Mini.play(q[0], {title = q[1], sub = q[2], who = q[3] if q.size() > 3 else str(j().id), level = clampi(int(j().rank), 0, 4), slack = Job.knack(c().skill)})
## something going wrong half way through. Gives how much the boss likes how he dealt with it
static func trouble(shared: Array) -> float:
	if randf() > .62: return 0.0
	var L: Array = J[j().id].ev; var e: Array = L[(int(j().get("n", 0)) + int(G.s.day)) % L.size()] if randf() < .75 else shared.pick_random()
	var o := []; for i in range(1, e.size()): o.append(e[i][0])
	var r: int = await UI.talk("MID-SHIFT", e[0], {choices = o, col = col()}); var x: Array = e[clampi(r, 0, o.size() - 1) + 1]
	if x[0] == "Take forty quid":
		G.earn(40, true); G.add_xp("stealth", 30)
		if randf() < .3: UI.toast("They checked the cameras. Written warning.", UI.CORAL); return -30.0
	if x.size() > 3: G.earn(float(x[3]), true)
	if x.size() > 2: UI.toast(x[2], UI.TEAL if float(x[1]) >= 0.0 else UI.CORAL)
	return x[1]
## what the staff get. Gives a line for the pay slip
static func extra(sc: float) -> Array:
	match str(j().id):
		"retail": Pantry.give({["bread", "cheese", "eggs", "fish", "beans"].pick_random(): 2}); return ["Off the reduced shelf", "Something for tea"]
		"kitchen": G.s.needs.hunger = minf(100.0, G.s.needs.hunger + 45.0); return ["Your tea", "Cod, chips, peas"]
		"docks":
			if randf() < .5: return []
			Pantry.give({fish = 2}); return ["Off the last boat", "Two fish in a carrier bag"]
		"pt": G.add_xp("strength", 25 + sc * 25); return ["On the weights after", "A free workout"]
		"casino": var t := snappedf((8.0 + int(j().rank) * 9.0) * (.4 + sc) * randf_range(.7, 1.5) * (1.4 if spec("pay") else 1.0), .5); G.earn(t); return ["Tips", t]
		"tech": G.s.needs.energy = minf(100.0, G.s.needs.energy + 6.0); return ["Coffees", str(3 + randi() % 5)]
	return []

## ---- going up
static func why_not() -> String: ## what stands between him and the next rung. "" if nothing does
	var R: Array = c().ranks; var r := int(j().rank) + 1; if r >= R.size(): return "Nobody above you but the owners"
	var n: Array = R[r]
	if G.lvl(c().skill) < n[2]: return "%s level %d" % [DB.SKILLS[c().skill][0], n[2]]
	if not has(n[3]): return "Needs " + paper(n[3])
	if c().get("clean", false) and G.s.record >= 6: return "Not with your criminal record"
	if j().perf < 70: return "Your boss needs to think more of you (%d%% of 70%%)" % int(j().perf)
	if int(G.s.day) - int(j().get("turn", -9)) < 3: return "They said to come back in a few days"
	return ""
static func interview() -> bool:
	var n: Array = c().ranks[int(j().rank) + 1]; var i := await UI.talk("THE OFFICE", ["\"Shut the door. Sit down.\"" if G.world and G.world.inside else "\"Hello? Good, you've picked up. Are you somewhere quiet?\"", "\"We need a %s. %s an hour. I've got you, and a man who spelled his own name wrong. Three questions.\"" % [(n[0] as String).to_lower(), G.gbp(n[1])]], {choices = ["Go on, then", "Not today"], col = col()}); if i == 1: return false
	var L: Array = ASK.duplicate(); L.shuffle(); var own: Array = J[j().id].ask; L = [L[0], own[randi() % own.size()], L[1]]; var got := 0
	for q in L:
		var a: Array = q.slice(1); a.shuffle(); var k: int = clampi(await UI.talk("THE OFFICE", ["\"%s\"" % q[0] if not (q[0] as String).begins_with("\"") else q[0]], {choices = a.map(func(x): return x[0]), col = col()}), 0, a.size() - 1); got += int(a[k][1]); Au.play("good" if a[k][1] == 2 else ("tick" if a[k][1] == 1 else "no"))
	G.add_xp("charisma", 20 + got * 10)
	if got + int(G.lvl("charisma") >= 30) < 4: j().turn = G.s.day; j().perf = maxf(50.0, float(j().perf) - 8.0); await UI.note("Not this time", "\"It was close. It was you or him, and he brought biscuits. Come back in a few days.\"", UI.CORAL); return false
	j().rank = int(j().rank) + 1; j().perf = 35.0; await UI.splash("Promoted", "%s. %s an hour." % [n[0], G.gbp(n[1])], UI.ACID, 2.0)
	if int(j().rank) >= 2 and not j().has("spec"): await choose()
	return true
static func choose() -> void:
	var S: Array = J[j().id].spec; var i := await UI.menu("Which way?", S.map(func(q): return {t = (q[0] as String).to_upper(), sub = q[1] + ". " + KIND[q[2]]}), {hue = col(), sub = "You're good enough to pick what you do now. You only get asked once.", w = .66})
	if i >= 0: j().spec = i; UI.toast((S[i][0] as String).to_upper() + ": " + KIND[S[i][2]], UI.ACID)

## ---- everything about the job, from the phone
static func ladder() -> void:
	while str(j().id) != "":
		var C := c(); var it := []; var at := int(j().rank); var left := int(j().get("left", 3)); var no := why_not(); var asked := int(G.s.day) - int(j().get("asked", -99)); var booked := int(j().get("off", -1)) >= int(G.s.day)
		it.append({t = "GO FOR PROMOTION", sub = no if no != "" else "They'll see you now", off = no != "", col = UI.ACID} if at + 1 < C.ranks.size() else {t = "TOP OF THE LADDER", sub = "Nobody above you but the owners", off = true})
		it.append({t = "ASK FOR A RISE", sub = "%d%% above the going rate so far" % int(round(float(j().get("rise", 0.0)) * 100.0)) if asked >= 10 else "Not again so soon. %d days" % (10 - asked), off = asked < 10 or float(j().get("rise", 0.0)) >= .2}); it.append({t = "BOOK A DAY OFF", sub = "Booked" if booked else ("%d left. Paid" % left if left > 0 else "None left. You earn one every six shifts"), off = booked or left <= 0})
		if at >= 2 and not j().has("spec"): it.append({t = "PICK A SIDE OF THE JOB", sub = "%s, or %s" % [J[j().id].spec[0][0], (J[j().id].spec[1][0] as String).to_lower()]})
		else: it.append({t = "STAFF GET", sub = J[j().id].got, off = true})
		it.append({t = "HAND YOUR NOTICE IN", sub = "Walk out, and lose your place on the ladder"})
		for r in C.ranks.size(): var q: Array = C.ranks[r]; it.append({t = (q[0] as String).to_upper(), right = G.gbp(q[1]) + "/h", tick = r == at, off = r > at, sub = "You are here" if r == at else ("Been there" if r < at else "%s %d%s" % [DB.SKILLS[C.skill][0], q[2], "" if q[3] == "" else ", " + paper(q[3])])})
		var i := await UI.menu("Your job", it, {hue = col(), sub = "%s, %s an hour. Boss's opinion %d%%" % [title(), G.gbp(rate()), int(j().perf)], w = .66})
		match i:
			0: if at + 1 < C.ranks.size() and no == "": await interview()
			1: if asked >= 10: await rise()
			2: if left > 0 and not booked: await day_off(left)
			3: if at >= 2 and not j().has("spec"): await choose()
			4: if await UI.yes("Walk out", "No more %s. If you come back, you start at the bottom." % C.name, "HAND IT IN", "THINK ABOUT IT", UI.CORAL): G.s.job = {id = "", rank = 0, perf = 0.0, worked = -1, missed = 0}; await UI.splash("Free", "Whatever that costs", UI.CORAL, 1.6); return
			-1: return
static func rise() -> void:
	var i := await UI.talk("THE OFFICE", ["\"A rise.\" They say it like it's a town they've never been to."], {choices = ["\"Look at what I've done\"", "\"I've had another offer\"", "\"Never mind\""], col = col()}); if i == 2 or i < 0: return
	j().asked = G.s.day; var k := float(j().perf) / 100.0 + G.lvl("charisma") * .008 - float(j().get("rise", 0.0)) * 2.0 - (.42 if i == 0 else .36)
	if randf() < k: j().rise = snappedf(float(j().get("rise", 0.0)) + (.04 if i == 0 else .06), .01); G.add_xp("charisma", 60); await UI.splash("Done", "%s an hour from today" % G.gbp(rate()), UI.ACID, 1.8)
	elif i == 1 and randf() < .5: j().perf = maxf(0.0, float(j().perf) - 20.0); await UI.note("They called it", "\"Then take it. No? Then I'll see you tomorrow.\"", UI.CORAL)
	else: G.add_xp("charisma", 25); await UI.note("Not now", "\"There's no money for it. There's never any money for it. Ask me again when there's none.\"")
static func day_off(left: int) -> void:
	var o := []; var ds := []; var d := int(G.s.day); if int(j().worked) == d or G.h() > c().start: d += 1
	while ds.size() < 5:
		if G.weekday(d) < 5: ds.append(d); o.append({t = "TODAY" if d == int(G.s.day) else ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY"][G.weekday(d)]})
		d += 1
	var i := await UI.menu("Which day?", o, {hue = col(), sub = "Paid, and nobody will ring you. Probably."}); if i < 0: return
	j().off = ds[i]; j().left = left - 1; UI.toast("Booked. The rota says you don't exist.", UI.TEAL)
## midnight: was yesterday booked off? Gives what he's paid for it, or -1
static func was_off(d: int) -> float: return snappedf(rate() * hours(), .01) if int(j().get("off", -1)) == d else -1.0
