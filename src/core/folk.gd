class_name Folk
extends RefCounted
## Everybody you can talk to: who they are, what they think of you, who they are related to. People you get to know are kept in G.s.known:
## {name, sex, kind, look (text), rel -100..100, met, last, st (how far their story has got), num (you have their number), ro (romance), tie (what they are to you), kin = {other id: what they are to them}}
const FIRST := [["Alan", "Derek", "Gary", "Tariq", "Callum", "Marek", "Winston", "Dev", "Liam", "Colin", "Ade", "Hugo", "Kwame", "Josh", "Reece", "Imran", "Pete", "Luca", "Theo", "Sanjay"], ["Maureen", "Sandra", "Precious", "Donna", "Agnieszka", "Shanice", "Margaret", "Fatima", "Kerry", "Ellie", "Zara", "Beth", "Mei", "Carys", "Naomi", "Aisha", "Jodie", "Ruth", "Tanya", "Isla"]]
const LAST := ["Loveridge", "Okoro", "Hussain", "Bartlett", "Nowicki", "Pascoe", "Whitlock", "Begum", "Stone", "Trevett", "Legg", "Chowdhury", "Samways", "Dunne", "Farrow", "Adeyemi", "Critchell", "Marsh", "Bishop", "Vance"]
const RANKS := [[75, "CLOSE FRIEND"], [45, "GOOD MATE"], [20, "MATE"], [5, "ACQUAINTANCE"], [-14, "STRANGER"], [-40, "BAD BLOOD"], [-101, "ENEMY"]]
## kind -> job, what sort of person, what they value in a reply (k kind, j joke, s straight, c curious), opening lines, topics [what you ask, answer, [[your reply, style, their answer]...]], story chapters [lines, [[reply, points, answer]...]]
const KINDS := {
	nurse = {job = "Nurse, Weymouth General", nature = "Kind and worn out", likes = "k", open = ["Sorry, I'm half asleep. Just off a night shift.", "If I sit down, I won't get up again.", "Don't suppose you know anywhere still doing breakfast?"],
		topics = [["What's the hospital like?", "Short on beds, short on staff, long on people who fell off a paddleboard.", [["You're doing a proper job, though.", "k", "Thank you. Nobody says that. I'm going to think about that all day."], ["Worst thing you've seen?", "c", "A man with a crab. I won't say where."], ["Sounds like you need a pay rise.", "s", "Sounds like I need a lie-down and a pay rise."]]], ["How do you switch off?", "I swim. Off the beach, before the town wakes up. Best twenty minutes of the week.", [["Isn't it freezing?", "c", "Horribly. That's the point. You can't worry about anything else."], ["I'd need a wetsuit and a priest.", "j", "Ha! Bring both. You'd fit right in."]]]],
		story = [[["Can I tell you something? I've been offered a job in Bristol. Better money, better everything.", "I haven't told my mum."], [["Tell her tonight.", 6, "You're right. Tonight. Before I lose my nerve."], ["What do you want to do?", 9, "Nobody's asked me that. I want to stay, I think. I just want it to be easier."], ["Take the money.", 4, "That's what my brother said."]]], [["I told her. She cried, then she made a roast.", "She said she'd come and visit every weekend, which is a threat."], [["So are you going?", 7, "I'm staying. They've made me a sister on the ward. I start Monday."], ["She'll be alright.", 8, "She will. So will I. Thanks for listening to all this."]]], [["First week in charge. I had to send someone home for crying, then I went and cried in the linen cupboard."], [["That means you care.", 10, "If you ever end up in A&E, ask for me. You won't wait."], ["Bring biscuits next time.", 8, "Management by biscuits. That might actually work."]]]], perk = "Teaches you first aid: +10% Medicine XP"},
	student = {job = "Student, Weymouth College", nature = "Clever, skint, always late", likes = "j", open = ["I've got an essay due in four hours and I'm out here buying crisps.", "Do I look like someone who understands statistics?", "Have you got the time? Actually, don't tell me."],
		topics = [["What are you studying?", "Marine biology. It's mostly mud. Nobody warns you about the mud.", [["What's the best fish?", "c", "The lumpsucker. Look it up. It's a grape with a face."], ["So you're a mud scientist.", "j", "I'm putting that on my CV."], ["Will it get you a job?", "s", "You sound like my dad. Maybe. Hopefully."]]], ["What's the house like?", "Five of us, one bathroom, a mushroom growing in the hall. We've named it Keith.", [["Does Keith pay rent?", "j", "More reliably than Josh does."], ["Tell the landlord.", "s", "We did. He said Keith was there first."]]]],
		story = [[["I think I'm failing. Properly failing, not joking failing.", "I've not told anyone at home."], [["Come to the library with me.", 10, "Would you? I work better if someone's there."], ["What went wrong?", 8, "I got behind, then I was embarrassed about being behind. That's all it was."], ["Just cheat.", 2, "I thought about it. I'd be terrible at it."]]], [["I asked for an extension. She just said yes. Months of panic and she just said yes."], [["Told you it'd be fine.", 5, "You did not. But I'll let you have it."], ["Proud of you.", 10, "That's embarrassing. Say it again."]]], [["I passed. Sixty-four per cent. I'm going to frame it."], [["Drinks are on me.", 9, "Drinks are absolutely on you."], ["Keith will be thrilled.", 10, "Keith's coming to graduation."]]]], perk = "Study partner: +10% Academics XP"},
	fisher = {job = "Runs a crab boat", nature = "Few words, all of them true", likes = "s", open = ["Wind's going round. Be wet by teatime.", "Morning. Or whatever it is.", "You're stood where I put my pots."],
		topics = [["Good catch today?", "Fair. Better than last year, worse than my father's day. That's always the answer.", [["Can you still make a living at it?", "s", "Just about. If the engine holds and nobody in Westminster has an idea."], ["Ever see anything strange out there?", "c", "Lights, off Portland. Not boats. I don't go that way after dark."], ["Any mermaids?", "j", "One. She wanted paying in cash."]]], ["Been here long?", "Born in Hope Square. I'll be carried out of it.", [["It's changed a bit.", "s", "The paint has. The people are the same underneath."], ["Never wanted to leave?", "c", "Went to Poole once. Didn't take to it."]]]],
		story = [[["Boat's engine's gone. Two thousand to put right.", "I'm not asking. I'm just saying it out loud."], [["Is there a cheaper way?", 9, "There's a man in Portland with parts. I hadn't thought of him."], ["I'm sorry. That's rough.", 6, "It's a Tuesday. That's all it is."], ["Sell up?", 1, "No."]]], [["Engine's in. Held together with a bracket and bad language.", "Went out Thursday. Full pots."], [["Knew you'd sort it.", 7, "You did, actually. Nobody else did."], ["Can I come out some time?", 10, "Four in the morning. Bring a coat. Don't talk."]]], [["My father had a saying. You find out who people are in weather.", "You've been alright."], [["That means a lot.", 10, "Don't go on about it."], ["So have you.", 10, "Hm."]]]], perk = "Fresh fish: a meal in the cupboard every few days"},
	builder = {job = "Roofer, self-employed", nature = "Loud, generous, sunburnt", likes = "j", open = ["You wouldn't believe what I've just found in a loft.", "Alright, mate! Do I know you? I feel like I know you.", "Never get into roofing. Knees like gravel."],
		topics = [["What did you find in the loft?", "Forty years of parish newsletters and one single ski.", [["Just one?", "j", "Just one! Where's the other one? It keeps me up at night."], ["Did you keep it?", "c", "It's on my wall. It's art now."]]], ["Any work going?", "Always need someone to carry things and not fall off.", [["I can do one of those.", "j", "Ha! Which one? Actually, don't tell me until you're up there."], ["What's the pay like?", "s", "Cash on the day, bacon roll included. Honest money."]]]],
		story = [[["My lad's not talking to me. Three weeks now.", "I missed his match. Said I'd be there and I was on a roof in Dorchester."], [["Say sorry, and don't explain.", 10, "Don't explain. Yeah. I always explain."], ["He'll come round.", 5, "Maybe. I'd rather not just wait."], ["Buy him something.", 3, "Tried that. He gave it back."]]], [["I went to the next one. Stood there in the rain like a lemon.", "He saw me. He didn't say anything, but he saw me."], [["That's how it starts.", 9, "Same time next Saturday, then."], ["Did he win?", 7, "Lost six-nil. Best match I've ever seen."]]], [["He came up on the roof with me yesterday. Passed me tiles all day.", "Didn't stop talking."], [["Brilliant. Well done.", 10, "If you ever need anything fixing, you ring me. No charge."], ["Like father, like son.", 10, "Poor lad."]]]], perk = "Mates' rates: mends your telly for nothing"},
	artist = {job = "Paints the harbour, sells three a month", nature = "Dreamy, sharp underneath", likes = "c", open = ["Hold still. No, sorry, it's gone. The light was doing something on your jacket.", "I've been looking at that wall for an hour. It's a very good wall.", "Do you ever think the sea looks tired?"],
		topics = [["What do you paint?", "The same harbour, over and over. It's never the same harbour.", [["What are you looking for?", "c", "Oh, that's a good question. I'll know when I find it."], ["Do people buy them?", "s", "Tourists do. They want boats. I put a boat in, and I pay the rent."], ["Could you paint me?", "j", "I already have. You were a smudge near the fish shop."]]], ["How did you end up here?", "I got off the train at the wrong stop, eleven years ago.", [["And you just stayed?", "c", "The next train wasn't until morning. By then I'd seen the sunrise."], ["That's a mad way to live.", "s", "It's the only sensible thing I've ever done."]]]],
		story = [[["A gallery in London wants twelve paintings by the end of the month.", "I've got two, and one of them is of a bin."], [["What's stopping you?", 9, "I'm afraid they'll be good, and then I'll have to keep doing it."], ["Send them the bin.", 8, "It is a very good bin."], ["Turn them down.", 3, "That would be easier. That's how I know I shouldn't."]]], [["Nine done. I haven't slept. Everything smells of turpentine."], [["Eat something.", 8, "You're right. When did I last eat?"], ["Can I see them?", 10, "You'd be the first. Alright. Come round."]]], [["They sold. All twelve. The bin went first."], [["You earned this.", 10, "I kept one back. It's you, by the fish shop. Not a smudge this time."], ["Told you about the bin.", 10, "I'll never doubt you again."]]]], perk = "Your portrait on the wall: relaxing at home cheers you up more"},
	dealer = {job = "'Bits and pieces'", nature = "Charming, watchful", likes = "s", open = ["Depends who's asking.", "Nice jacket. Bit clean for round here.", "I'm waiting for someone. You're not them."],
		topics = [["What do you do for work?", "Bits and pieces. I move things from where they are to where they're wanted.", [["Fair enough.", "s", "See, that's the right answer. Most people ask a second question."], ["What sort of things?", "c", "That's the second question."], ["So, a postman.", "j", "Ha. Yeah. Postman. I like you."]]], ["Anywhere I should avoid?", "Gallows Lane after ten. And anyone who tells you they're your friend in the first minute.", [["You've been talking to me for a minute.", "j", "Exactly. You're learning."], ["Who runs it?", "c", "Nobody you want to meet. Yet."]]]],
		story = [[["Someone's been watching my flat. Grey car, two nights running."], [["Police, or someone worse?", 8, "That's just it. I'd sleep better if I knew."], ["I'll keep an eye out.", 10, "You'd do that? Alright. I won't forget it."], ["Not my problem.", 0, "No. Fair enough. It isn't."]]], [["It was my ex's cousin. He thinks I owe him money.", "I do owe him money."], [["Pay him.", 8, "Yeah. I know. It's cheaper than looking over my shoulder."], ["How much?", 6, "Enough that I'm not telling you."]]], [["All squared up. First quiet night in months.", "I'm thinking of packing it in, you know. Opening a cafe or something."], [["You'd be good at that.", 10, "You think so? I do make a decent coffee."], ["You'd be bored in a week.", 9, "Two weeks. Give me some credit."]]]], perk = "Shows you the ropes: +10% Dealing XP"},
	office = {job = "Works at the council", nature = "Dry, precise, secretly wild", likes = "j", open = ["I'm on my lunch. I have thirty-one minutes left.", "If it's about the potholes, I've heard.", "I've just come from a meeting about meetings."],
		topics = [["What do you do at the council?", "Bins. I'm the person who decides which day.", [["That's real power.", "j", "You have no idea. I once moved a whole street to Thursdays."], ["Why does it keep changing?", "s", "It doesn't. People keep forgetting. We send a leaflet."]]], ["What do you do for fun?", "Roller derby. My name on the track is Bin Diesel.", [["That's the best thing I've ever heard.", "j", "I know. I peaked."], ["Do you ever get hurt?", "c", "Two ribs and a wrist. It's very freeing."]]]],
		story = [[["There's something wrong with the numbers at work. Money going out to a company that doesn't exist."], [["Write everything down.", 10, "I have. Copies, too. I'm very good at copies."], ["Who signs it off?", 8, "My boss. That's the problem."], ["Keep your head down.", 3, "That's what everyone does. That's why it works."]]], [["I sent it. All of it, to the paper. My hands are still shaking."], [["That was brave.", 10, "It doesn't feel brave. It feels like I've left the oven on."], ["Will they know it was you?", 7, "Probably. I used the good stapler."]]], [["He's gone. Escorted out by security with a box and a plant.", "They've offered me his job."], [["Take it.", 9, "I already have. I start with the potholes."], ["Bin Diesel for mayor.", 10, "Don't give me ideas."]]]], perk = "Puts in a good word: +10% Charisma XP"},
	retired = {job = "Retired bus driver", nature = "Nosy, warm, unstoppable", likes = "k", open = ["Ooh, hello, love. You look like you could do with feeding.", "I've been on my feet since six and I've done nothing.", "Don't mind me, I talk to everybody."],
		topics = [["What was it like, driving a bus?", "Thirty-four years on the Portland run. I've seen three births and a wedding on that bus.", [["You must miss it.", "k", "Every day, my love. Not the hills, mind. The people."], ["On the bus?", "c", "On the bus! I pulled over for the vows."]]], ["What's changed the most?", "People used to talk. Now they've all got their faces in their phones.", [["I'm talking to you.", "k", "So you are. You were brought up properly."], ["Phones are useful, though.", "s", "So's a hammer. You don't stare at it over dinner."]]]],
		story = [[["It'd be my wedding anniversary today. Forty years.", "I still buy the flowers. Silly, really."], [["It's not silly at all.", 10, "Bless you. No. I don't suppose it is."], ["What were they like?", 10, "Terrible singer. Sang all the time. I'd give anything."], ["I'm sorry.", 6, "Don't be. I had the best of it."]]], [["The community centre asked me to run a tea on Wednesdays. For people on their own.", "I said I'm not on my own. Then I got home and thought, well."], [["You should do it.", 9, "I've already bought the urn."], ["Can I come?", 10, "You'd better. I've put you down for sandwiches."]]], [["Twenty-three people came. Twenty-three! We ran out of cups."], [["That's down to you.", 10, "It's down to all of us. Here, take some cake."], ["What about the singing?", 10, "Oh, there's singing now. It's terrible. It's wonderful."]]]], perk = "Always feeding you: a cooked meal when you visit"},
	fitness = {job = "Trainer at The Iron Kipper", nature = "Cheerful, relentless", likes = "s", open = ["You've got good posture. Nobody's got good posture.", "Just did ten miles. Going again in a minute.", "Do you lift? You could lift."],
		topics = [["Any tips for getting fitter?", "Sleep, walk, eat something green. That's it. That's the whole industry.", [["That's refreshingly honest.", "s", "Don't tell my clients, I'd be out of a job."], ["Do chips count as green?", "j", "Mushy peas do. Barely."]]], ["Did you always do this?", "I boxed. Semi-pro. Then my shoulder decided I didn't.", [["Do you miss it?", "c", "I miss the quiet, just before the bell. Nothing else is that quiet."], ["Could you still win?", "s", "One round. After that I'd need a chair."]]]],
		story = [[["A kid came in yesterday. Sixteen, angry, two black eyes. Wants to learn to fight."], [["Teach him not to need to.", 10, "That's it. That's exactly it."], ["Find out who did it.", 6, "I did. It's his stepdad. I've rung someone."], ["Send him home.", 0, "Home's where it happened, mate."]]], [["He's coming every day now. He's quick. He holds the door for people."], [["You're changing his life.", 9, "He's doing it. I'm just holding the pads."], ["Put him in a fight.", 6, "Not yet. When he's not angry."]]], [["He won. First bout, on points. Then he hugged the other lad.", "I had something in my eye for an hour."], [["You should be proud.", 10, "I am. Come and train. No charge for you."], ["Both eyes?", 10, "Both eyes. Dusty place, that gym."]]]], perk = "Free training: +10% Fitness and Strength XP"},
	busker = {job = "Busker, sometimes barman", nature = "Easy company, bad with money", likes = "j", open = ["I've left the guitar at home. You've had a lucky escape.", "I made six pounds and a button yesterday. An actual button.", "I play outside the bank on Saturdays. You'll have crossed the road."],
		topics = [["What are the four songs?", "Two are the same song at different speeds.", [["Which one's the fast one?", "j", "The one where people walk away quicker."], ["Do you write your own?", "c", "I do, actually. I don't play those out here. Those are for me."]]], ["Is there money in it?", "On a sunny Saturday, yes. On a wet Tuesday I'm paying them.", [["You should play the pub.", "s", "I should. I keep not asking."], ["At least there's the button.", "j", "I'm saving up for a shirt."]]]],
		story = [[["I had a band. We were nearly something. Then we argued about a van."], [["Ring them.", 9, "Seven years on? What would I say?"], ["What was wrong with the van?", 8, "It was orange. I said it was brown. We never spoke again."], ["Their loss.", 5, "Kind of you. It was mine."]]], [["I rang the drummer. She still has the van."], [["Is it orange?", 10, "It's so orange. I was so wrong."], ["Get the band back together.", 9, "We're having a pint on Friday. Just a pint."]]], [["We're playing the pub. First Saturday of the month. Four people who can barely stand each other."], [["I'll be at the front.", 10, "Then we've got an audience. Name's on the door."], ["Play the slow one.", 9, "They're all the slow one now. We're older."]]]], perk = "Cheers you up: seeing them is twice the fun"}}
## Small talk anybody can have.
const SMALL := [["Weather, eh?", ["It'll be raining by four. It always is.", "This is the good bit. Savour it.", "My washing's out. That's all but guaranteed rain."], [["You're an optimist.", "j", "I've been hurt before."], ["It's not so bad.", "k", "No. You're right. It's rather nice, actually."]]],
	["Lived here long?", ["All my life, apart from one weekend.", "Six years. They still call me new.", "Just moved. I don't know where anything is."], [["Do you like it?", "c", "I complain about it constantly. So yes."], ["Know anywhere good to eat?", "s", "The Salty Plaice. Get the large. Don't ask questions."]]],
	["Heard any news?", ["Somebody drove into the clock again.", "They say the harbour bridge is stuck. Again.", "The seagulls have started working in pairs."], [["Never a dull day.", "j", "I'd love a dull day."], ["Who told you that?", "c", "Everyone. It's a small town."]]],
	["What are you up to today?", ["Errands. Then more errands. Then a sit-down.", "Avoiding my sister, mainly.", "I had a plan. Then I saw the sea."], [["Good plan.", "k", "It's the best I've had all week."], ["Need a hand?", "k", "That's sweet of you. I'll manage. But that's sweet."], ["Sounds thrilling.", "j", "Try to contain yourself."]]],
	["Any advice for me?", ["Never buy a boat.", "Ring your mum.", "Eat before you go shopping. You'll save a fortune."], [["I'll remember that.", "k", "You won't. But thank you for saying so."], ["Learnt that the hard way?", "c", "Three times."]]]]
const PERK_XP := {academics = "student", fitness = "fitness", strength = "fitness", medicine = "nurse", charisma = "office", dealing = "dealer"}
const PRAISE := [["I like your style.", "Oh! Thank you. It was on sale."], ["You've got a great laugh.", "You haven't heard me snort yet."], ["You seem like good company.", "That's a lovely thing to say."]]
const TIES := [["sister", "brother"], ["mum", "dad"], ["wife", "husband"], ["girlfriend", "boyfriend"], ["cousin", "cousin"], ["aunt", "uncle"], ["best friend", "best friend"], ["old boss", "old boss"], ["ex", "ex"], ["flatmate", "flatmate"]]
const BACK := {sister = ["sister", "brother"], brother = ["sister", "brother"], mum = ["daughter", "son"], dad = ["daughter", "son"], wife = ["wife", "husband"], husband = ["wife", "husband"], girlfriend = ["girlfriend", "boyfriend"], boyfriend = ["girlfriend", "boyfriend"], aunt = ["niece", "nephew"], uncle = ["niece", "nephew"]}

static func K() -> Dictionary: return G.s.known
static func rank(p: Dictionary) -> String:
	if p.get("ro", 0) >= 2: return "PARTNER"
	for r in RANKS: if p.rel >= r[0]: return ("SEEING EACH OTHER" if p.get("ro", 0) == 1 and p.rel >= 20 else r[1])
	return "ENEMY"
static func col(p: Dictionary) -> Color: return Color("ff7fa8") if p.get("ro", 0) > 0 and p.rel > 0 else (Color("e5484d") if p.rel < -14 else (Color("5fe0b0") if p.rel >= 45 else (Color("4ac0ff") if p.rel >= 5 else Color("9aa6b5"))))
static func looks(p: Dictionary) -> Dictionary: var l = str_to_var(p.look) if p.get("look", "") != "" else null; return l if l is Dictionary else Look.default()
static func perk(kind: String) -> bool: ## somebody of that sort is a good mate
	for id in K(): if K()[id].kind == kind and K()[id].rel >= 45: return true
	return false
## The town's own people carry their trade, stories and family with them; everybody else gets one of the sorts above.
static var _kd := {}
static func kd_of(p: Dictionary) -> Dictionary:
	var id: String = p.get("cast", ""); if id == "" or not Cast.P.has(id): return KINDS.get(p.kind, KINDS.office)
	if not _kd.has(id):
		var c: Array = Cast.P[id]; _kd[id] = {job = c[3], nature = c[5], likes = c[6], open = c[8], topics = c[9], story = [c[11]] if c.size() > 11 and not (c[11] as Array).is_empty() else [], gossip = c[10], ties = c[7], perk = "%s thinks of you as a friend now." % Cast.first(id)}
	return _kd[id]
static func call_me(p: Dictionary) -> String: return Cast.first(p.cast) if p.get("cast", "") != "" else (p.name as String).split(" ")[0]
## Somebody from the written cast
static func known(id: String) -> Dictionary:
	var k := "c_" + id; var c: Array = Cast.P[id]
	if not K().has(k): K()[k] = {name = c[0], sex = int(c[1]), kind = "cast", cast = id, look = var_to_str(CastLooks.of(id)), rel = 0.0, met = int(G.s.day), last = -1, st = 0, num = false, ro = 0, kin = {}, asked = [], id = k, told = 0, tied = []}
	var me: Dictionary = K()[k]
	for o in c[7]: if K().has("c_" + str(o)): me.kin["c_" + str(o)] = c[7][o]; var ot: Dictionary = Cast.P[o][7]; if ot.has(id): K()["c_" + str(o)].kin[k] = ot[id]
	return me
## Works out who somebody is, the first time you speak. One in three turns out to belong to somebody you already know.
static func meet(q) -> Dictionary:
	if q.cast != "" and Cast.P.has(q.cast): return known(q.cast)
	var id := "h%d" % hash(var_to_str(q.look)); if K().has(id): return K()[id]
	var sex := int(q.look.get("sex", 0)); var old: bool = q.look.get("old", false)
	for k in K().keys(): # a relative you have only heard about
		var p: Dictionary = K()[k]
		if p.look == "" and p.sex == sex and (p.kind == "retired") == old and randf() < .34:
			K()[id] = p; K().erase(k)
			for o in p.kin: if K().has(o): K()[o].kin[id] = K()[o].kin.get(k, "friend"); K()[o].kin.erase(k)
			break
	if not K().has(id):
		K()[id] = fresh(sex, "retired" if old else (KINDS.keys().filter(func(k): return k != "retired")).pick_random())
	var me: Dictionary = K()[id]; me.look = var_to_str(q.look); me.met = int(G.s.day); me.id = id
	if K().size() > 60:
		for k in K().keys(): if K()[k].rel < 5 and K()[k].rel > -14 and not K()[k].num and k != id and K()[k].kin.is_empty() and K()[k].kind != "cast": K().erase(k); break
	return me
static func fresh(sex: int, kind: String, last := "") -> Dictionary: return {name = "%s %s" % [(FIRST[sex] as Array).pick_random(), last if last != "" else LAST.pick_random()], sex = sex, kind = kind, look = "", rel = 0.0, met = -1, last = -1, st = 0, num = false, ro = 0, kin = {}, asked = []}
static func relative(id: String) -> String: ## mentions somebody in their life, who may turn up later
	var p: Dictionary = K()[id]; if p.kin.size() >= 2: return ""
	var t: Array = TIES.pick_random(); var sx := randi() % 2
	if t[0] in ["wife", "girlfriend"] and (p.ro > 0 or p.kin.values().any(func(v): return v in ["wife", "husband", "girlfriend", "boyfriend"])): t = TIES[0]
	var oid := "p%d" % (int(G.s.flags.get("folk_n", 0)) + 1); G.s.flags.folk_n = int(G.s.flags.get("folk_n", 0)) + 1; var tie: String = t[sx if t[0] != t[1] else 0]
	if t[0] in ["wife", "girlfriend"] and randf() < .85: sx = 1 - int(p.sex); tie = t[1 - sx]
	elif t[0] != t[1]: tie = t[1 - sx]
	var o := fresh(sx, "retired" if t[0] in ["mum", "aunt"] else (KINDS.keys().filter(func(k): return k != "retired")).pick_random(), (p.name as String).split(" ")[-1] if t[0] in ["sister", "mum", "wife", "aunt"] else ""); K()[oid] = o; o.id = oid
	p.kin[oid] = tie; o.kin[id] = (BACK[tie][1 - int(p.sex)] if BACK.has(tie) else tie); return "%s, my %s" % [(o.name as String).split(" ")[0], tie]
static func like(p: Dictionary, pts: float) -> void:
	var a := rank(p); p.rel = clampf(p.rel + pts * ((1.0 + G.lvl("charisma") * .01) * Feats.with("friend", 1.15) * Perk.w("ch_warm", 1.15) if pts > 0 else 1.0), -100, 100); var b := rank(p); var f: String = (p.name as String).split(" ")[0]
	if not p.get("named", false) and p.last < 0 and not p.num: f = "They"
	if absf(pts) >= 5.0: UI.toast("%s %s" % [f, "liked that" if pts >= 6 else ("smiled" if pts > 0 else "didn't like that")], UI.TEAL if pts > 0 else UI.CORAL)
	if a != b and p.rel >= 5: UI.toast("%s is now: %s" % [f, b], col(p))

## A conversation in the street. Returns "walk", "fight" or "flee".
static func chat(q, w: World) -> String: ## q is somebody in the street, or the card a person indoors carries
	var p := meet(q); var kd := kd_of(p); var o := {look = q.look, col = UI.BLUE}; var known_: bool = p.met < int(G.s.day) or p.last >= 0; var f := call_me(p); var cast: bool = p.kind == "cast"; if cast and q is Dictionary and q.get("on", false): p.named = true # it's on the badge
	var nm := func() -> String: return f.to_upper() if p.last >= 0 or p.num or p.get("named", false) else "STRANGER"
	var now: float = G.s.day * 1440.0 + G.s.min; var again := 0 # talk to the same person as often as you like: they just have less left in them each time, and it wears off within the hour
	if q.chatted:
		if now - float(p.get("chat_at", -999.0)) < 60.0: again = int(p.get("chat_n", 0)); if again >= 3: await UI.talk(nm.call(), [SmallTalk.pick(SmallTalk.BUSY, "busy")], o); G.advance(1); return "walk"
	p.chat_n = again + 1; p.chat_at = now
	if p.rel < -14:
		o.mood = -1.0; await UI.talk(nm.call(), [["I've got nothing to say to you.", "You've got a nerve.", "Keep walking."].pick_random()], o); return "fight" if p.rel < -40 and randf() < .5 else "walk"
	var hello: String = SmallTalk.pick(SmallTalk.AGAIN, "again") if known_ and p.rel >= 5 and randf() < .6 else SmallTalk.pick(kd.open, "open" + str(p.get("cast", p.kind))); if known_ and randf() < .2 and not cast: hello = Banter.hello(w)
	var nw := Tales.news(); if not nw.is_empty() and randf() < .22: hello = SmallTalk.pick(nw, "tales")
	if known_ and p.has("scene") and Gab.AGAIN.has(p.scene) and randf() < .6: hello = SmallTalk.pick(Gab.AGAIN[p.scene], "ag" + str(p.scene)); p.erase("scene")
	if int(p.get("sour", -99)) > int(G.s.day) - 4 and int(p.get("sour", -99)) < int(G.s.day) and p.rel < 5: hello = Gab.SOUR.pick_random(); p.erase("sour"); o.feel = "angry"
	if again > 0: hello = SmallTalk.pick(Gab.BACK if p.rel >= 0 else Gab.SOUR, "back"); p.last = maxi(int(p.last), 0) if p.last < 0 and p.rel >= 5 else p.last
	q.chatted = true; var used := {}; var res := "walk"
	if p.rel >= (9 if cast else 20) and p.st < kd.story.size() and p.last != int(G.s.day): await chapter(p, o); p.last = int(G.s.day); return "walk"
	var pat := Gab.patience(p, w); var old: bool = q.look.get("old", false); var fresh_: bool = Gab.stage(p) == 0; pat -= again * 1.5
	if fresh_ and not (p.last >= 0) and again == 0:
		var ic := await Gab.ice(q, p, o, nm, w); hello = ic[0]; pat = ic[1]
		if pat < 0.0: # they've had enough of you, or you've had enough of them
			var bye_ := [hello] if hello != "" else []; if pat <= -2.0: bye_.append(Gab.HURT.pick_random())
			elif pat < -1.2: bye_.append(Gab.COLD.pick_random())
			else: bye_ = [SmallTalk.pick(Gab.OKBYE, "okbye")]
			await UI.talk(nm.call(), bye_, o); if hello != "": p.last = int(G.s.day); G.advance(2)
			return "fight" if pat <= -2.0 and q.nerve > .8 else "walk"
		var job := SmallTalk.pick(kd.open, "open" + str(p.get("cast", p.kind))); if pat > 1.0: hello += " " + job if hello.length() + job.length() < 150 else "" # and then something of their own, so there's something to ask about
	for turn in 7:
		if pat <= 0.0: break
		pat -= 1.0; var S := Gab.stage(p)
		var ch := []; var act := []; var tp: Array = kd.topics.filter(func(t): return not (t[0] in p.asked) and not used.has(t[0]) and (S > 0 or t == kd.topics[0]))
		if tp.size() > 0: ch.append(tp[0][0]); act.append(["ask", tp[0]])
		var tied := []
		if cast: for id in kd.ties: if Cast.P.has(id) and not (id in p.get("tied", [])) and id in Gab.spoken(p): tied.append(id)
		if cast and S > 0 and p.get("told", 0) < kd.gossip.size(): ch.append("Heard any gossip?" if int(p.get("told", 0)) == 0 else "What else have you heard?"); act.append(["gossip"])
		elif tied.size() > 0: ch.append("How's your %s getting on?" % kd.ties[tied[0]] if kd.ties[tied[0]] in SmallTalk.FAMILY else "How's %s these days?" % Cast.first(tied[0])); act.append(["tie", tied[0]])
		elif S > 0 and not used.has("kin") and p.kin.size() < 2: ch.append("Have you got family round here?"); act.append(["kin"])
		var si := SmallTalk.question(Gab.skip(p, S, used, old)); if ch.size() < 3: ch.append(SmallTalk.all()[si][0]); act.append(["small", si])
		var gf := gift()
		if gf != "" and S > 0 and p.get("named", false) and not used.has("gift") and int(p.get("gift_day", -9)) != int(G.s.day): ch.append(gift_line(gf)); act.append(["gift", gf]); used["gift"] = 1
		if not p.get("named", false): ch.append("I'm %s, by the way." % G.s.name); act.append(["name"])
		elif not p.num and p.rel >= 8 and ch.size() < 4: ch.append("Can I get your number?"); act.append(["num"])
		elif p.rel >= 14 and ch.size() < 4 and not (q.look.get("old", false)) and p.kin.values().filter(func(v): return v in ["wife", "husband", "girlfriend", "boyfriend"]).is_empty() and (not cast or kd.ties.values().filter(func(v): return v in SmallTalk.LOVE).is_empty()): ch.append("Flirt a little"); act.append(["flirt"])
		elif ch.size() < 3 and (S > 0 or turn > 0): var pr: Array = PRAISE.pick_random(); ch.append(pr[0]); act.append(["praise", pr])
		for b in Banter.offer(p, used): if ch.size() < 5 and (S > 0 or (b[1] and int(Banter.L[b[0]][4]) < 9)) and (S > 1 or int(Banter.L[b[0]][4]) < 15): ch.append(Banter.choice(b[0], b[1])); act.append(["banter", b[0]] if b[1] else ["locked"]); used["b%d" % b[0]] = 1
		ch.append("Pick an argument" if turn == 0 and G.s.get("path", "") == "STREET" else ("I'll let you get on." if turn == 0 else "See you around.")); act.append(["row"] if turn == 0 and G.s.get("path", "") == "STREET" else ["bye"])
		o.choices = ch; var i := clampi(await UI.talk(nm.call(), [hello], o), 0, ch.size() - 1); o.erase("choices"); var a: Array = act[i]; hello = ""; o.erase("mood"); o.erase("feel"); o.erase("body")
		match a[0]:
			"ask", "small":
				var t: Array = a[1] if a[0] == "ask" else SmallTalk.all()[a[1]]; used[t[0] if a[0] == "ask" else a[1]] = 1; var said: String = t[1] if t[1] is String else ""
				if a[0] == "ask": p.asked.append(t[0])
				else: SmallTalk.asked(a[1]); said = SmallTalk.answer(a[1])
				if said == "": said = (t[1] as Array).pick_random()
				var ops := []; for r in t[2]: ops.append(r[0])
				o.choices = ops; var j := clampi(await UI.talk(nm.call(), [said], o), 0, ops.size() - 1); o.erase("choices"); var r: Array = t[2][j]; var la := Gab.land(p, {k = "w", j = "j", c = "c", s = "b"}.get(r[1], "w"), maxi(1, S)); Gab._face(o, [0, la[1] if la[0] > 0 else "rest", la[2]])
				hello = r[2]; like(p, (7.0 if r[1] == kd.likes else 3.5) * (1.0 if a[0] == "ask" else .7) * (1.0 if la[0] > 0 else .4)); pat += .7 if la[0] >= 5.0 else (.35 if la[0] > 0 else -.6); G.add_xp("charisma", 14)
				if a[0] == "ask" and S > 0 and not cast and randf() < .3: var rl := relative(p.id); if rl != "": hello += " " + ["You'd get on with %s.", "I was saying the same to %s, only yesterday."].pick_random() % rl
				if hello == r[2] and S > 0 and randf() < .3: hello += " " + SmallTalk.pick(SmallTalk.ON, "on")
			"gossip":
				var gs: Array = kd.gossip[int(p.get("told", 0))]; p.told = int(p.get("told", 0)) + 1; o.mood = .4; hello = gs[1]; like(p, 2.5); G.add_xp("charisma", 10)
				if Cast.P.has(gs[0]): _heard(gs[0]); Gab.speak(p, gs[0])
				if randf() < .35: hello += " " + SmallTalk.pick(["You didn't hear it from me.", "Don't go repeating that. Well. Not with my name on it.", "That's as much as anybody knows.", "I'm not one to gossip. I just remember things out loud.", "Ask them yourself, if you see them.", "I might have a detail wrong. Not the good one, though.", "And that's the short version."], "gsp")
			"tie":
				var id: String = a[1]; var td: Array = p.get("tied", []); td.append(id); p.tied = td; hello = SmallTalk.tie(kd.ties[id], Cast.first(id)); like(p, 4.0); _heard(id)
			"kin": used["kin"] = 1; hello = Gab.kinfolk(p); o.feel = "smile"; like(p, 2.0)
			"name": p.named = true; o.feel = "smile"; pat += .5; like(p, 3); hello = "%s. Nice to meet you. I'm %s. %s." % [G.s.name, p.name if cast else f, (kd.job as String) if randf() < .8 or cast else "Lived here years"]
			"num":
				if p.rel >= 8 and randf() < .65 + Perk.p("ch_number", .2) + G.lvl("charisma") * .01 + p.rel * .006: p.num = true; hello = SmallTalk.pick(["Go on, then. Text me.", "Here. Put it in yourself, I can never find the button.", "It ends in four sevens. You'll remember that.", "I don't always pick up. Keep trying.", "Ring it now, so I've got yours.", "There you go. No calls before nine."], "numb"); UI.toast("%s added to your contacts" % f, UI.ACID); Au.play("good")
				else: hello = "Maybe when I know you a bit better."
			"flirt":
				if randf() < .35 + p.rel * .008 + G.lvl("charisma") * .012: like(p, 8); p.ro = maxi(int(p.ro), 1 if p.rel >= 20 else 0); hello = ["Are you always this smooth?", "Oh, stop it. No, actually, carry on.", "You're trouble. I can tell."].pick_random()
				else: like(p, -4); hello = ["Ha. No. Sweet of you, though.", "I think we'd better stay friends."].pick_random()
			"gift": pat += 1.0; o.feel = "smile"; hello = give(p, a[1])
			"banter": hello = Banter.say(p, a[1]); o.mood = .7
			"locked": hello = "Sorry, were you going to say something?"
			"praise": var pl := Gab.land(p, "f" if S == 0 else "w", S); Gab._face(o, pl); like(p, pl[0]); hello = a[1][1] if pl[0] > 0.0 else ["Mm. Thanks.", "You don't know me.", "That's a bit much."].pick_random(); pat += .4 if pl[0] > 0.0 else -1.0
			"row":
				o.mood = -1.0; o.choices = ["Actually, sorry. Long day.", "You heard me."]; var j := await UI.talk(nm.call(), [["Excuse me?", "What did you just say to me?", "Is there a problem?"].pick_random()], o); o.erase("choices")
				if j == 0: like(p, -3); hello = "Right. Well. We all have them."
				else: like(p, -28); p.last = int(G.s.day); return "fight" if q.nerve > .45 else "flee"
			"bye": break
	o.mood = .3; var last := [hello] if hello != "" else []; last.append((SmallTalk.bye() if not fresh_ else SmallTalk.pick(Gab.DONE, "done")) if p.rel >= 0 else "I'm off."); await UI.talk(nm.call(), last, o)
	p.last = int(G.s.day); G.s.needs.social = minf(100, G.s.needs.social + 14); G.add_xp("charisma", 18); G.advance(10); return res
static func _heard(id: String) -> void: ## you know the name now: they turn up in your people, waiting to be met
	var n: Array = G.s.get("heard", []); if not id in n and not K().has("c_" + id): n.append(id); G.s.heard = n
## Something soft with a face, won fair and square, or something from a shop, for somebody you like
const GIFT := {posy = ["a bunch of flowers", 7.0, ["Tulips. Nobody's bought me tulips since school.", "Oh, those are lovely. I haven't got a vase. I'll buy a vase."]], roses = ["a dozen roses", 11.0, ["Roses. An actual dozen. People are looking. Let them.", "You didn't. You did. Look at them."]], cake = ["a cake", 7.0, ["Is that whole cake for me? Don't answer. It is now.", "You can stay as long as you like, and so can the cake."]], sweets = ["a box of sweets", 5.0, ["I'll share these. I won't, but I'll think about it.", "The good ones, too. Not the ones from the petrol station."]], fruit = ["a basket of fruit", 5.0, ["Am I ill? Do I look ill? No, that's kind. Thank you.", "A pineapple. I feel like a duchess."]], gull = ["a carved gull", 6.0, ["He looks like he wants my chips. I love him.", "That's going above the fireplace, where he can judge people."]]}
static func gift() -> String:
	for k in G.s.get("gifts", {}): if int(G.s.gifts[k]) > 0 and ((k as String).ends_with("_toy") or GIFT.has(k)): return k
	return ""
static func gift_line(k: String) -> String: return "I won you this. It's %s." % (Stalls.NAMES[k.trim_suffix("_toy")][0] as String).capitalize() if k.ends_with("_toy") else "I got you %s." % GIFT[k][0]
static func give(p: Dictionary, k: String) -> String:
	G.s.gifts[k] = int(G.s.gifts[k]) - 1; if G.s.gifts[k] <= 0: G.s.gifts.erase(k)
	p.gift_day = int(G.s.day); G.s.needs.social = minf(100, G.s.needs.social + 8)
	if GIFT.has(k): like(p, GIFT[k][1]); return SmallTalk.pick(GIFT[k][2], "gift" + k)
	var had: int = p.get("toys", 0); p.toys = had + 1; var ks := Stalls.NAMES.keys(); var fav: bool = ks[posmod(hash(str(p.name) + "toy"), ks.size())] + "_toy" == k; var n: String = (Stalls.NAMES[k.trim_suffix("_toy")][0] as String).capitalize()
	like(p, (14.0 if fav else 7.0) / (1.0 + had * .5)); if fav: return "No. NO. %s? This is my favourite. How did you know? You can't have known." % n
	return SmallTalk.pick(["For me? You won it, and you're giving it to me?", "%s. That's a proper name. %s is going on the windowsill." % [n, n], "I'm a grown adult. Give it here.", "That's the softest thing anybody's done all week. I mean the toy. And you."] if had == 0 else ["Another one. There's a shelf now. You've made a shelf happen.", "%s can go next to the other one. They'll have things to talk about." % n], "toy")
static func chapter(p: Dictionary, o: Dictionary) -> void: ## the next part of their own story
	var kd := kd_of(p); var c: Array = kd.story[int(p.st)]; var f := call_me(p); var ops := []; for r in c[1]: ops.append(r[0])
	o.choices = ops; var i := clampi(await UI.talk(f.to_upper(), c[0], o), 0, ops.size() - 1); o.erase("choices"); await UI.talk(f.to_upper(), [c[1][i][2]], o); p.st = int(p.st) + 1; like(p, c[1][i][1] + 4.0); G.s.needs.social = minf(100, G.s.needs.social + 20); G.add_xp("charisma", 40); G.advance(20)
	if int(p.st) >= kd.story.size(): await UI.splash(f, kd.perk, UI.TEAL, 2.4); like(p, 12)
## Ring somebody up: meet, ask a favour, take things further.
static func call_up(id: String, w: World) -> bool:
	while true:
		var p: Dictionary = K()[id]; var f := call_me(p); var kd := kd_of(p); var o := {look = looks(p), col = UI.BLUE}; var again: bool = p.last == int(G.s.day)
		var kin := ", ".join(p.kin.keys().filter(func(k): return K().has(k)).map(func(k): return "%s: %s" % [(p.kin[k] as String).capitalize(), K()[k].name]))
		var busy_ := Dates.has(id)
		var it := [{t = "ARRANGE TO MEET", sub = "It's in the diary" if busy_ else ("They want to tell you something" if p.st < kd.story.size() and p.rel >= 20 else "Pick a place and a time"), off = busy_ or not p.num}, {t = "SEND A TEXT", sub = "Keeps you in touch", off = int(p.get("txt", -1)) == int(G.s.day) or not p.num}]
		if p.ro == 1 and p.rel >= 60: it.append({t = "ASK TO MAKE IT OFFICIAL", col = Color("ffd0dd")})
		if p.num and p.rel >= 22: it.append({t = "ASK FOR A LIFT", sub = "To anywhere in town"})
		if p.num and p.rel >= 22 and Cabs.works_with(id): it.append({t = "SHARE LIFTS TO WORK", sub = "They pick you up on work days", tick = G.s.flags.get("pool", "") == id})
		if p.rel >= 45: it.append({t = "BORROW £20", sub = "Costs a bit of goodwill", off = int(p.get("lent", -99)) > int(G.s.day) - 7})
		var i := await UI.menu(p.name, it, {look = o.look, hue = col(p).darkened(.35), sub = "%s   %s   %s" % [kd.job, rank(p), kd.nature], info = kin if kin != "" else "", w = .56})
		if i < 0: return false
		match it[i].t:
			"ARRANGE TO MEET": if await Dates.arrange(w, id): return false
			"ASK FOR A LIFT": if await w.cabs.ask(id): return true
			"SHARE LIFTS TO WORK": w.cabs.pool(id)
			"SEND A TEXT": p.txt = int(G.s.day); like(p, 2.5); UI.toast("%s: \"%s\"" % [f, ["Ha! That made my day.", "Busy, but alright. You?", "Pint soon?", "You'll never guess who I just saw."].pick_random()], UI.TEAL)
			"ASK TO MAKE IT OFFICIAL": p.ro = 2; await UI.talk(f.to_upper(), ["I was wondering when you'd ask.", "Yes. Obviously, yes."], o); await UI.splash("Together", "%s and %s" % [G.s.name, p.name], Color("c04a78"), 2.4); like(p, 10)
			"BORROW £20": p.lent = int(G.s.day); G.earn(20); like(p, -6)
	return false
