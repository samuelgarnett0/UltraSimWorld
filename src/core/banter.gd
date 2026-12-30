class_name Banter
extends RefCounted
## Things you can only say because you know how, or because people have started to believe you.
## [skill, level, what you say, what they say back, how much they like it, extra: "cash:n", "xp:skill:n", "num", "calm"]. Each one works once on each person.
const L := [
	["charisma", 5, "You look like you've got a story. Go on.", "I have, as it happens. Nobody ever asks. Right. Sit down, metaphorically.", 6, ""],
	["charisma", 12, "Tell me what you'd do if nobody was watching.", "I'd dance in the fountain. Fully clothed. There. I've never said that out loud.", 8, ""],
	["charisma", 20, "I'd like to know you better. Swap numbers?", "You just come out and say it, don't you? Go on, then. Here.", 7, "num"],
	["charisma", 30, "You're the only person here who isn't pretending.", "Stop it. No, really, stop, I'm going to well up outside a shoe shop.", 12, ""],
	["charisma", 45, "Lend me a tenner and I'll make you laugh by Friday.", "I'm laughing now, and I don't know why I'm getting my purse out. Here.", 5, "cash:10"],
	["charisma", 60, "Everybody in this town listens to you. You know that?", "Do they? They do, a bit. Nobody's ever noticed that I've noticed.", 16, ""],
	["charisma", 80, "Let's change this place, you and me.", "A minute ago I was buying milk. Now I'd follow you off the end of the pier.", 22, ""],
	["academics", 8, "Did you know this street is older than the harbour wall?", "Is it? I've walked down here for years and never once wondered.", 5, "xp:academics:20"],
	["academics", 22, "There's a plague pit under the car park. It's in the parish records.", "Under level one or level two? I've got a permit for level one.", 8, "xp:academics:35"],
	["academics", 45, "Ask me anything. Any subject.", "Why is the sea salty? ...That was a really good answer. I'm telling my kids that.", 11, "xp:academics:60"],
	["tech", 6, "Your phone's on forty per cent bright and location's on. That's your battery gone.", "Is THAT why? I've been carrying a charger round like a handbag.", 6, "xp:tech:20"],
	["tech", 20, "That text about a parcel is a scam. Don't click it.", "I was going to click it. I had my card out. You've just saved me a fortune. Here, get yourself a coffee.", 9, "cash:5"],
	["tech", 42, "Give me two minutes and I'll get your photos back.", "My mum's birthday. They're all there. I don't know what to say. Take this, please.", 14, "cash:25"],
	["medicine", 6, "You're limping. Ankle or knee?", "Ankle. You're the first person to notice, and I live with four people.", 6, "xp:medicine:20"],
	["medicine", 18, "That cough's gone on too long. Get it looked at.", "You sound like my doctor. If I could get to see my doctor. All right, I'll ring.", 9, "xp:medicine:35"],
	["medicine", 40, "Those tablets don't mix. Which one did they give you first?", "The blue ones. Oh. OH. I'm going straight to the chemist. Thank you.", 15, "xp:medicine:70"],
	["law", 6, "They can't keep your deposit for that. Ask for the certificate.", "What certificate? ...There's meant to be a certificate? Right. RIGHT.", 7, "xp:law:20"],
	["law", 20, "That parking ticket's got the wrong date on it. It's void.", "Seventy pounds! You've just saved me seventy pounds! Take a tenner. I insist.", 9, "cash:10"],
	["law", 45, "If your boss does it again, write it down and ring me.", "Nobody's ever said that to me. I've got a drawer full of it. I'll ring you.", 15, "num"],
	["business", 6, "You're underselling yourself. What do you charge?", "Whatever they'll give me. ...That's what's wrong, isn't it?", 6, "xp:business:20"],
	["business", 18, "Buy it in the sales, sell it in December.", "That's so obvious I'm angry. Here's a fiver for the consultancy.", 7, "cash:5"],
	["business", 40, "I'm always looking for somebody I can trust with a shop.", "Are you offering, or just thinking out loud? Either way, here's my number.", 12, "num"],
	["cooking", 6, "A bit of vinegar in the gravy. Trust me.", "Vinegar? In gravy? If this goes wrong I'll find you. If it goes right I'll also find you.", 6, "xp:cooking:20"],
	["cooking", 20, "Bring a dish round. I'll fill it.", "People don't say things like that any more. I'll bring the big one.", 10, "xp:cooking:30"],
	["cooking", 40, "I can smell you've had mint and lamb. Too much mint.", "That's witchcraft. My wife said the same. She'll be unbearable.", 12, "xp:cooking:50"],
	["fishing", 6, "Bass are in after dark, off the end of the Stone Pier.", "You didn't have to tell me that. People round here take that to the grave.", 8, "xp:fishing:20"],
	["fishing", 25, "I had a conger out last week as long as you are.", "I'm five foot four! ...All right, show me with your hands. No. No!", 10, "xp:fishing:35"],
	["fitness", 8, "Race you to that lamp post.", "I'm in my good shoes! ...Best of three. My lungs are over there somewhere.", 7, "xp:fitness:25"],
	["fitness", 28, "I run the Esplanade at six. Come with me.", "In the morning? There's one in the morning? Go on. Once.", 10, "xp:fitness:40"],
	["strength", 8, "Give me that bag. Where are you parked?", "Miles away. Oh, you've just picked it up. With one arm. Well, then.", 8, "xp:strength:25"],
	["strength", 30, "Want your sofa shifting? I'll do it on my own.", "Up three flights? I've had two men and a cousin say no. Here's twenty quid. I'm not even watching.", 10, "cash:20"],
	["repair", 5, "Your watch has stopped. Hand it here a second.", "It's been five past two since March. ...It's ticking! You've given me my afternoons back.", 9, "cash:5"],
	["repair", 20, "That noise your car makes is the heat shield. Two-pound clip.", "The garage said four hundred. FOUR HUNDRED. Have this, and have my thanks.", 12, "cash:15"],
	["driving", 10, "You're riding your clutch. I heard you pull in.", "You HEARD that? My instructor said the same in 1994.", 6, "xp:driving:25"],
	["driving", 30, "I can park anything, anywhere. Name it.", "Tuesdays, outside the school. If you can do that, you're a god.", 9, "xp:driving:40"],
	["gambling", 8, "Heads or tails? Loser buys a tea.", "Tails. ...It's heads. How is it always heads? Here.", 6, "cash:3"],
	["gambling", 28, "You touch your ear when you're bluffing.", "I do not. ...I do. I've been playing cards with my brother for thirty years. Oh, he KNOWS.", 11, "xp:gambling:40"],
	["retail", 6, "The good bread goes half price at five to six.", "You're one of us. I could kiss you. I won't. Five to six.", 7, "xp:retail:20"],
	["retail", 28, "That's the wrong size. You're a twelve in that brand.", "I've been cutting labels out for ten years. A TWELVE.", 11, "xp:retail:40"],
	["brawling", 10, "If anybody bothers you round here, say my name.", "Do I need to? Actually, there's a lad on Gallows Lane. I'll say it to him.", 8, ""],
	["brawling", 35, "I've had better fights than you've had dinners.", "I believe you. I'm going to be extremely polite for the rest of this.", 7, "xp:brawling:40"],
	["stealth", 12, "You've been followed since the clock. Don't look round.", "What? ...He's gone. How did you see him? I didn't even see YOU.", 9, "xp:stealth:30"],
	["stealth", 35, "I've been standing here for ten minutes, you know.", "You have NOT. I was talking to myself. Did you hear the bit about Kevin?", 7, "xp:stealth:45"],
	["pickpocket", 10, "Here's your purse. You want to zip that pocket.", "It was in my... How did you... Thank you. I think. Thank you?", 10, "xp:pickpocket:30"],
	["pickpocket", 32, "Check your left pocket.", "That's my watch. That was on my WRIST. Do it again. Do my husband.", 12, "xp:pickpocket:45"],
	["burglary", 12, "That lock on your back door wouldn't stop a child.", "How do you know what's on my back door? ...I'll get it changed. Tonight.", 5, "xp:burglary:30"],
	["dealing", 14, "You look like somebody who knows somebody.", "I might be. You didn't get this from me, but don't buy off the lad in the yellow hat.", 7, "xp:dealing:30"],
	["weapons", 15, "He's got a blade in his sock. That one, by the bins. Walk with me.", "I'd have gone right past him. My legs have gone. Stay till the corner.", 13, "xp:weapons:35"],
	["holdups", 15, "Never keep the takings in the till after dark.", "You've thought about this a lot. I'm not going to ask why. I'm moving the till.", 5, "xp:holdups:30"]]

## The one skilled thing worth saying to this person next, and one just out of reach. [index into L, can he say it]
static func offer(p: Dictionary, used: Dictionary) -> Array:
	var said: Array = p.get("banter", []); var can := []; var near := []
	for i in L.size():
		if i in said or used.has("b%d" % i) or (str(L[i][5]) == "num" and p.get("num", false)): continue
		if not Setting.fits(str(L[i][2]) + str(L[i][3])): continue
		var gap: int = int(L[i][1]) - G.lvl(L[i][0])
		if gap <= 0: can.append(i)
		elif gap <= 12: near.append(i)
	var o := []
	if not can.is_empty(): # his better skills come up more often
		can.shuffle(); can.sort_custom(func(a, b): return int(L[a][1]) + a % 5 * 4 > int(L[b][1]) + b % 5 * 4) if randf() < .5 else null
		o.append([can[0], true])
	if not near.is_empty(): o.append([near.pick_random(), false])
	return o
static func choice(i: int, open: bool) -> Dictionary: return {t = L[i][2], tag = "%s %d" % [DB.SKILLS[L[i][0]][0].to_upper(), L[i][1]], hue = Color(DB.SKILLS[L[i][0]][2]), off = not open}
static func say(p: Dictionary, i: int) -> String:
	var b: Array = L[i]; var s: Array = p.get("banter", []); s.append(i); p.banter = s; Folk.like(p, float(b[4])); G.add_xp("charisma", 16 + int(b[1]))
	var x := str(b[5]).split(":")
	match x[0]:
		"cash": G.s.cash += float(x[1]); UI.toast("+%s" % G.gbp(float(x[1])), UI.ACID)
		"xp": G.add_xp(x[1], float(x[2]))
		"num": p.num = true; p.named = true; UI.toast("%s added to your contacts" % Folk.call_me(p), UI.TEAL)
	return b[3]

## What people come out with first, when the day itself is worth mentioning.
static func hello(w: World) -> String:
	var h := G.h(); var o := []
	if w.inside: o = ["Oh! I thought you were somebody else. You're better.", "I was miles away. Somewhere warm.", "You're not from the council, are you?", "Hello, you.", "You look how I feel."]
	elif w.dn.rainy > .5: o = ["Get under something, you'll catch your death.", "It's coming down sideways. It always comes down sideways.", "I only did my hair an hour ago. Look at it. LOOK at it.", "Lovely weather for cod.", "My umbrella's gone inside out and so have I."]
	elif G.wanted > 0: o = ["There's police all over the place. You wouldn't know anything about that?", "You're sweating. Why are you sweating?", "I didn't see you. That's what I'll say, all right? I didn't see you."]
	elif h < 7.5: o = ["You're either up early or up late. Which is it?", "Nobody's out at this hour but us and the bin men.", "Shh. I'm not awake yet. I'm just walking."]
	elif h > 21.5: o = ["You want to be careful out here this late.", "Last bus has gone. I watched it go. It watched me.", "Is that a kebab van I can smell, or am I just hopeful?", "Everything looks better at night. Even us."]
	elif h > 11.8 and h < 13.8: o = ["Quick, I'm on my lunch.", "Don't let me near the chippy. I've promised.", "I've got a sandwich in here and a seagull on my case."]
	else: o = ["You're not from the council, are you?", "Mind that step. It's had three people this week.", "Oh! I thought you were somebody else. You're better.", "I was miles away. Somewhere warm.", "Have you seen a small brown dog? No? Not mine. I just like him."]
	if G.s.hp < 45: o = ["Your face! Who did that to you?", "Should you be standing up?", "You're bleeding. You do know you're bleeding?"]
	return SmallTalk.pick(o, "day%d" % (hash(o[0]) % 997))

## More to ask. Same shape as SmallTalk.Q.
const Q := [
	["What's the strangest thing you've seen today?", ["A man walking a cat. The cat was walking him, to be fair.", "Somebody's put a traffic cone on the king again. He suits it.", "A swan in the bookies. Nobody would serve it."], [["What did you do?", "c", "I held the door. You don't argue with that."], ["That's a slow day, for here.", "j", "It isn't lunchtime yet."]]],
	["If you could live anywhere, where would you go?", ["Same house, but turned round, so the kitchen gets the sun.", "Up a mountain. Somewhere the wheelie bins can't get me.", "Here, but in 1975. I'd buy the lot."], [["So go.", "s", "People say that. Then it's Monday."], ["Can I come?", "j", "You can do the bins."], ["What would you miss?", "c", "The noise the boats make. The masts. That tinkling."]]],
	["Are you any good at keeping secrets?", ["I've kept one for nineteen years. It's about a trifle.", "No. Don't tell me anything. I'm serious.", "I forget them. It comes to the same thing."], [["What's the trifle one?", "c", "Nineteen years! I'm not going to crack for you."], ["I'll tell you mine if you tell me yours.", "j", "That's how my cousin got married."]]],
	["What's the best thing about your street?", ["The lady at number nine sings with the window open.", "We've all got the same bin day. It's the closest we'll get to peace.", "It's got two ends, so you can always leave."], [["And the worst?", "c", "The man at number eleven, who sings back."], ["It sounds nice.", "k", "It is. I forget to say so."]]],
	["When did you last do something for the first time?", ["Last week. An oyster. It was the last time, as well.", "I went to the pictures on my own. I'd always thought people would stare. Nobody stared.", "I shouted at a pigeon. I felt terrific."], [["You should do it more.", "k", "I should, shouldn't I? Not the oyster."], ["What's next?", "c", "A tattoo. Or a new kettle. I'm keeping it loose."]]],
	["Who's the most famous person you've met?", ["The weatherman. He was very wet.", "A man who was nearly in a band.", "My auntie was on the front of the Echo once. She'd found a big potato."], [["I'd have asked for a photo.", "j", "I did. I had my thumb over it."], ["What were they like?", "c", "Shorter. They're always shorter."]]],
	["What keeps you awake at night?", ["The fridge. It's started clicking. Like it's counting.", "Something I said to a teacher in 1998.", "Money. Then whether I locked the door. Then money."], [["Me too.", "k", "Is it? Well. That's oddly nice to hear."], ["Get up and write it down.", "s", "That's good, that. I'll get a pad."], ["Counting to what?", "j", "That's what keeps me awake!"]]],
	["Have you ever been in trouble with the police?", ["I was once told off for feeding a chip to a horse.", "Define trouble. Actually, don't.", "I found a wallet and handed it in, and I've never felt so guilty in my life."], [["Whose horse?", "c", "THEIRS. He was on duty."], ["Your secret's safe.", "j", "It's in the Echo. Page nine."]]],
	["What would you put on a plaque about yourself?", ["'She meant to.'", "'Here stood a man who always had a pen.'", "'Not dead. Just gone to the shop.'"], [["I'd read that.", "k", "You're a kind person, or you're very bored."], ["What goes on mine?", "c", "'Asked a lot of questions.' No offence."]]],
	["Do you ever think about packing it all in?", ["Every Sunday, about six o'clock.", "I did it once. I packed it in on a Friday and I was back by Tuesday.", "And do what? I'd only have to get up and do something else."], [["What stops you?", "c", "The dog. And the mortgage. Mostly the dog."], ["Life's short.", "s", "It is. It's the afternoons that are long."]]],
	["What did your nan used to say?", ["'If you can't be good, be home by ten.'", "'Never trust a man with a clean van.'", "'Eat it. There's people who'd be glad of it.' There weren't. It was tripe."], [["She sounds wise.", "k", "She was. She was also banned from two bingo halls."], ["Was she right?", "c", "About the van? Every time."]]],
	["Have you heard the humming at night?", ["I thought it was only me. It comes up through the floor.", "It's the pipes. That's what they told us. We haven't got pipes there.", "My dog won't go near the cliff path after dark. He used to love the cliff path."], [["What do you think it is?", "c", "I think it's big, and I think somebody knows. That's all I'll say."], ["It's probably the boats.", "s", "Probably. That's what I tell the dog."]]],
	["What are they building up in Southampton?", ["Another floor. On top of the other floors. My cousin hasn't seen the sun since March.", "Whatever it is, they don't want photos of it.", "Something for people with money. It always is. It casts a shadow, I know that."], [["Would you live up there?", "c", "On top? Like a shot. Underneath? I'd rather have the seagulls."], ["Somebody should do something.", "s", "Somebody always should. You've got the look of a somebody."]]],
	["What's the best present you've ever had?", ["A spanner. I know how that sounds. It was the right spanner.", "My daughter gave me a drawing of myself. I had three legs. I've got it on the wall.", "A day off. She just rang my work and told them."], [["That's lovely.", "k", "It is, isn't it? Don't look at me, I'll go."], ["Three legs?", "j", "She said one was for luck."]]]]
