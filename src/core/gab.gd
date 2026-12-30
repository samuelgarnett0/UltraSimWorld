class_name Gab
extends RefCounted
## How a chat between strangers starts, warms up or goes wrong. You talk about what is in front of you both; anything personal has to be earned.
## Tones: w warm, j joking, c curious, b blunt, f charming, r rude. How each goes down depends on who you say it to.
const TEMPER := {
	chatty = {w = 2, j = 2, c = 2, b = -1, f = 1, r = -3, pat = 5.0}, shy = {w = 2, j = 1, c = -1, b = -2, f = -1, r = -4, pat = 3.0}, grumpy = {w = 0, j = -1, c = -1, b = 2, f = -2, r = -3, pat = 2.4},
	joker = {w = 1, j = 3, c = 1, b = 0, f = 2, r = 1, pat = 4.0}, proper = {w = 2, j = -1, c = 1, b = -1, f = -2, r = -4, pat = 3.2}, nosy = {w = 1, j = 1, c = 3, b = -1, f = 1, r = -3, pat = 5.0}}
static func temper(p: Dictionary) -> String:
	if not p.has("temper"):
		var l: String = Folk.kd_of(p).likes; var r := RandomNumberGenerator.new(); r.seed = hash(str(p.get("id", p.name)) + "t")
		p.temper = {k = ["chatty", "shy", "proper"], j = ["joker", "chatty", "joker"], c = ["nosy", "chatty", "nosy"], s = ["proper", "grumpy", "grumpy"]}.get(l, ["chatty"])[r.randi() % 3]
	return p.temper
## 0 never met, 1 you know each other to nod to, 2 mates
static func stage(p: Dictionary) -> int: return 2 if p.rel >= 20 and p.last >= 0 else (1 if p.rel >= 5 and (p.get("named", false) or p.last >= 0) else 0)
static func patience(p: Dictionary, w: World) -> float: return float(TEMPER[temper(p)].pat) + stage(p) * 1.5 - (1.0 if w.dn.rainy > .5 and w.inside == null else 0.0)
## What a remark in this tone does to this person: [liking, face, body]
static func land(p: Dictionary, tone: String, s: int) -> Array:
	var v: int = TEMPER[temper(p)].get(tone, 1); if s > 0 and v < 0: v += 1 # people who know you let more go
	if tone == "f" and G.lvl("charisma") >= 15: v += 1
	if v >= 3 or (v == 2 and tone in ["j", "f"]): return [6.0, "joy", "nod" if tone != "j" else "sigh"]
	if v > 0: return [3.5, "smile", "nod"]
	if v == 0: return [.5, "rest", "shrug"]
	if v > -3: return [-3.0, "sad" if tone == "f" else "angry", "shake"]
	return [-8.0, "shock" if temper(p) == "shy" else "angry", "shake"]

# what you say, its tone, what a friendly answer is, what an unfriendly one is, then where it goes from there in the same shape
const SCENES := {
	rain = [
		["Mind if I squeeze under here as well?", "w", "Room for one more. Breathe in.", "It's a free country. Just don't drip on me.", [["It's coming in sideways.", "j", "It always does. I've stopped owning umbrellas. I just own regret.", "Yes. I can see that. I'm in it."], ["Thanks. I'm soaked.", "w", "You look it. There's a hand dryer in the library toilets. You didn't hear that from me.", "Mm."], ["How long do you give it?", "c", "Ten minutes. Or Thursday.", "I'm not the weather, am I?"]]],
		["Lovely day for it.", "j", "Ha! You're not wrong. I left washing out.", "Is it.", [["You can call it a second rinse.", "j", "I'm using that. I'm telling everybody that was mine.", "It's bedding. It's every bit of bedding I own."], ["Do you live close?", "c", "Five minutes. Four if I don't care how I look.", "Why would you ask me that?"], ["It'll dry.", "w", "It will. By spring.", "So people keep saying."]]],
		["Is there anywhere dry round here?", "c", "The library. Nobody bothers you if you hold a book.", "Inside. Anywhere that's inside.", [["Do they do coffee?", "c", "There's a machine. It does a brown one and a different brown one.", "It's a library."], ["You've saved my life.", "w", "Tell my husband. He thinks I'm no use in a crisis.", "Steady on."]]]],
	night = [
		["Is this road all right this time of night?", "c", "This bit is. Don't cut through the alley behind the offie. I wouldn't.", "It was till somebody came up to me in the dark.", [["What's wrong with the alley?", "c", "Nothing in the day. At night there's always two lads in it who aren't waiting for anybody.", "Go and find out, then."], ["Thanks for the warning.", "w", "You'd do the same. Get home safe, yeah?", "Right."]]],
		["Sorry, didn't mean to make you jump.", "w", "You're all right. I've got my keys in my fist, look. Habit.", "Then don't creep up on people.", [["Sensible. You heading far?", "c", "Not far, and I'm not telling you where. No offence.", "That's a weird thing to ask someone at night."], ["I'll cross over, give you some room.", "w", "That's decent of you. Honestly. Not many think of it.", "Do that."], ["What would you do, unlock me?", "j", "Ha! I'd have your front door open before you knew it.", "Don't be clever."]]],
		["Quiet tonight.", "b", "It's how I like it. You can hear the boats.", "It was.", [["That's the best bit of living here.", "w", "It is, isn't it? Costs nothing, either.", "If you say so."], ["Too quiet.", "j", "Don't! I've got to walk past the churchyard yet.", "Give it a rest."]]]],
	early = [
		["You're up early.", "c", "So are you. What's your excuse?", "Somebody has to be.", [["Couldn't sleep.", "w", "No. It's going round, that. Try not looking at your phone. I say, at my phone.", "Join the queue."], ["I haven't been to bed.", "j", "Oh, to be twenty. My knees hurt just hearing it.", "Well, that's your look-out."], ["Work.", "b", "Say no more. Solidarity.", "Same."]]],
		["Is anywhere open for a tea?", "c", "Bean Machine, from seven. Till then it's a flask or prayer.", "At this time?", [["I'll take prayer.", "j", "That'll be the first one said round here in years.", "Suit yourself."], ["Seven it is. Cheers.", "w", "Ask for a builder's. If you say 'flat white' you'll wait.", "Yep."]]]],
	garden = [
		["That's coming on nicely.", "w", "Is it? You're the first to say so. The slugs only ever take.", "It would be, if people didn't lean on the wall.", [["What do you do about slugs?", "c", "Beer in a saucer. They die happy. More than I can say for the rest of us.", "I kill them."], ["What is it you're growing?", "c", "Beans, onions, and one thing I've lost the label for. We'll find out together.", "Plants."], ["You could sell that.", "b", "I give it to next door. She gives me gossip. It's a fair trade.", "It isn't for sale."]]],
		["Need a hand with that?", "w", "I'd say yes, but you'd put your back out, and then I'd have two jobs. Kind of you, though.", "I've managed forty years.", [["I'm stronger than I look.", "j", "You'd have to be. Go on, you can admire it. That helps.", "I'm busy."], ["Fair enough. Shout if you change your mind.", "w", "I will. I'll shout 'you there', and hope.", "I won't."]]],
		["My mum used to plant those.", "w", "Did she? Then she'd good taste and bad knees, same as the rest of us.", "Lots of people do.", [["She swore by coffee grounds.", "w", "Coffee grounds! I've been throwing mine away. I'm going in for the caddy.", "Did she."], ["They always died.", "j", "Ha! They do that. It's their hobby.", "Overwatered. People overwater."]]]],
	phone = [
		["Sorry, are you in the middle of something?", "w", "No, no. Pretending to be. It's a video of a goose.", "Yes. Clearly.", [["Is it a good goose?", "j", "It's a TREMENDOUS goose. It's stolen a man's hat.", "It was, till you stood in the light."], ["I only wanted to say hello.", "w", "Did you? People don't, much. Hello, then.", "Hello. Goodbye."]]],
		["Any signal here? I've got nothing.", "c", "Half a bar, if you stand on the drain. I'm on the drain.", "Mine's fine.", [["I'll wait for my turn on the drain.", "j", "It's popular. There's usually a queue on a Sunday.", "It isn't a joke. I'm waiting on a call."], ["Who are you with?", "c", "Whoever was cheapest. It shows.", "Why do you want to know?"], ["No worries, cheers.", "w", "Try by the church. God's got four bars.", "Right."]]]],
	smoke = [
		["Have you got the time?", "c", "Time for one more, I reckon. It's just gone the hour.", "It's on your phone.", [["Long day?", "w", "They're all the same length. Some of them are just heavier.", "I came out here for a quiet one."], ["Those'll kill you.", "b", "Something's got to. This one at least gets me out of the house.", "Oh, WILL they? Nobody's ever said."], ["Much appreciated.", "w", "No bother.", "Mm."]]],
		["Nice spot, this.", "w", "It is if you don't look down. Don't look down.", "It was quiet.", [["I looked down.", "j", "They always do. It's a chip. It was a chip.", "Then don't stand there."], ["Been trying to pack it in?", "c", "Since New Year. I didn't say which one.", "That's none of your business."]]]],
	sit = [
		["Anyone sitting here?", "w", "Only my shopping, and it can budge up.", "There are other benches.", [["Thanks. My feet are killing me.", "w", "It's the hill. Nobody warns you about the hill.", "Mm-hm."], ["Good view from here.", "w", "I've been sat looking at it for years. Haven't got to the end yet.", "I was enjoying it."], ["Do you come here a lot?", "c", "Every day it's dry. So, that's twice.", "Is this a chat-up line?"]]],
		["You've found the best seat in town.", "f", "I got here at nine to get it. You have to be ruthless.", "And I'd like to keep it.", [["I respect that.", "j", "I've elbowed a vicar for this bench.", "Good."], ["What are we looking at?", "c", "That gull. He's planning something. I want to be here when it happens.", "Nothing. That was the idea."]]]],
	shop = [
		["Busy today?", "w", "It comes in waves. You're a small wave.", "Do I look busy?", [["I'll try not to be a nuisance.", "w", "You've said please and thank you. You're my favourite already.", "Just ask if you want something."], ["What time do you get off?", "c", "When it's dark. I don't mean today. I mean this time of year.", "That's not something I tell customers."], ["You could do with another pair of hands.", "b", "Tell THEM that. No, really, there's a card by the till.", "They'd only put them on nights."]]],
		["Have you worked here long?", "c", "Since it was a different shop. I came with the shelves.", "Longer than I meant to.", [["You must have seen some things.", "c", "A man came in once with a parrot and a voucher. The parrot had the voucher.", "Mostly I've seen that door."], ["What was it before?", "c", "A wool shop. We still get people in for wool. They cry.", "Something else."], ["They should name an aisle after you.", "j", "They can name the leak after me. We've known each other longer.", "They should pay me."]]],
		["Do you ever get a sit down?", "w", "There's a stool. It's for show.", "When it's quiet. So, no.", [["I'd write to somebody about that.", "j", "I'm the somebody. I haven't answered.", "Would you."], ["Put your feet up, I'll keep watch.", "w", "Don't tempt me. I'd be asleep by the count of four.", "I can't, can I?"]]],
		["Who picked the music?", "j", "Head office. We think it's a punishment.", "Not me.", [["How long's this one been on?", "c", "Since February.", "I've stopped hearing it."], ["I quite like it.", "w", "You've been in here four minutes. Come back to me in a year.", "You can have it."]]],
		["Is that a new sign?", "c", "It IS. Four months I've waited for somebody to say so.", "It's a sign.", [["It really pulls the place together.", "j", "Don't. I chose the lettering.", "Are you being funny?"], ["What did the old one say?", "c", "Same thing. Two letters fewer. You wouldn't want to know which two.", "I don't remember."]]],
		["It's freezing in here. Are you warm enough?", "w", "I've got a vest on, a thermal on, and a grudge. I'm lovely.", "It's always like this.", [["Can't they put the heating on?", "c", "They can. They've got a whole meeting about it in spring.", "Ask them."], ["I'll buy something quick, then, so you can hide.", "w", "Take your time. You're blocking the draught.", "All right."]]],
		["I'll be honest, I'm only in here to look.", "w", "Look all you like. Looking's the only thing that hasn't gone up.", "Everybody is.", [["Has everything gone up?", "b", "I put the labels on. Some mornings I apologise to them.", "It has, and it isn't me who does it."], ["If I had money, I'd spend it here.", "j", "If I had money, I wouldn't be here.", "That's a comfort."]]],
		["What's the daftest thing you've been asked today?", "j", "Whether the eggs were vegan. It's early yet, mind.", "That.", [["Are they?", "j", "Get OUT. Go on. No, stay, you've cheered me up.", "I'm going to serve somebody else now."], ["People, eh?", "w", "I like people. I like them best on the other side of the glass.", "Mm."]]],
		["What's good in here?", "c", "Honestly? Whatever's on offer. I didn't say that.", "It's all on the shelves.", [["What do you buy?", "c", "I get a discount and I still go up the road. Shh.", "I'm not on the shelves, mate."], ["An honest answer. I'm shocked.", "j", "It slipped out. It's been a long shift.", "Right. Anything else?"]]],
		["How's your day going?", "w", "You know, nobody's asked me that since I put this badge on. Not bad. Better now.", "It's going.", [["What's the worst thing you've had today?", "c", "Somebody tried to return a sandwich. Half a sandwich.", "Give it time."], ["Nearly over, eh?", "w", "Don't say that! The minute you say that, a coach turns up.", "It isn't even nearly."]]]],
	browse = [
		["Can you ever find anything in here?", "j", "Never. I came in for bulbs in March.", "I was just about to. Excuse me.", [["What have you got instead?", "c", "Three candles and a doormat. I couldn't tell you why.", "Does it matter?"], ["Good luck with the bulbs.", "w", "I need it. I've been getting dressed by the fridge.", "Thanks."]]],
		["Sorry, can I just reach past you?", "w", "You go on. I'm only pretending to choose.", "If you must.", [["What are you choosing between?", "c", "The nice one and the one I'll buy.", "Things."], ["Get the nice one.", "w", "You're a bad influence. I needed one of those.", "You're not paying for it."]]],
		["Is it always this busy on a weekday?", "c", "It's pension day. Keep your elbows in.", "I wouldn't know.", [["Any survival tips?", "j", "Never make eye contact by the reduced shelf.", "Shop faster."], ["I'll come back tomorrow, then.", "w", "Tomorrow's worse. Tomorrow there's a coach.", "Good."]]],
		["What did I come in for? I've gone blank.", "j", "Batteries. It's always batteries.", "How should I know?", [["You might be right.", "w", "I'm right about once a week. Write it down.", "Mm."], ["What did you come in for?", "c", "Peace and quiet. They'd run out.", "Shopping."]]],
		["Is it me, or have they moved everything?", "c", "They've moved EVERYTHING. I walked to where the biscuits were, on trust.", "It's you.", [["Where are the biscuits now?", "c", "By the bleach. I'm sure somebody had a reason.", "Look up. There's signs."], ["They do it so you'll buy more.", "b", "Well, it works. I came in for milk and I'm holding a colander.", "I expect they do."]]],
		["Have you tried those? Are they any good?", "c", "I've had two packets and I'm back. Draw your own conclusions.", "I haven't.", [["Sold.", "w", "Hide them when you get in. That's my advice. Even if you live on your own.", "OK."], ["What do they taste of?", "c", "Regret, about four o'clock. Up to then, cheese.", "Read the packet."]]],
		["That's a serious amount of cat food.", "j", "It's a serious cat.", "And?", [["What's the cat called?", "c", "Gerald. He came with the house, and I think it's in his name.", "Why?"], ["Does he share?", "j", "He's never shared a thing in his life. He once bit a vicar.", "It's a cat."]]],
		["You look like you know what you're doing. How do you cook one of these?", "c", "Hot oven, low expectations, forty minutes.", "With heat.", [["Any seasoning?", "c", "Salt, pepper, and don't tell anybody it was your first go.", "I'm trying to do my shopping."], ["You've done this before.", "w", "Every Thursday since nineteen-ninety-something. It still surprises me.", "Yes."]]],
		["Is there a queue, or are we all just standing?", "j", "I've been here five minutes. I daren't ask now.", "There's a queue. The end's behind you.", [["We could start one.", "j", "You go in front. Somebody's got to be the front.", "There IS one."], ["I'll keep your place if you've forgotten something.", "w", "Bread! See, you're a mind reader. Two ticks.", "I haven't."]]],
		["After you, I'm not in a hurry.", "w", "Oh, ta. There are some manners left, then.", "I'm still looking.", [["Somebody's got to keep it going.", "j", "It's down to you and me, that. We'll need badges.", "Mm."], ["Is the price on that right?", "c", "I KNOW. I thought it was the barcode.", "I don't work here."]]]],
	stairs = [
		["Hiya. I'm up in 2B.", "w", "Oh, you're the new one! I heard you moving about. I thought, that's either a person or the pipes.", "So you're the footsteps.", [["Sorry about the noise.", "w", "It's nothing. You want to hear Graham's trombone.", "Try slippers."], ["What are the neighbours like?", "c", "Nosy, skint, and they'll lend you anything. You'll fit in.", "They keep themselves to themselves. It's a good system."], ["Is the lift ever working?", "c", "It worked for the Jubilee. I couldn't tell you which one.", "Does it look like it's working?"]]],
		["Those stairs don't get any shorter.", "j", "I've counted them drunk and sober. There's more of them drunk.", "They're stairs.", [["Want a hand with your bags?", "w", "You're a good 'un. No, I'm nearly there, but I'll remember you asked.", "I can manage, thank you."], ["What's the story with the sofa?", "c", "Nobody knows how it got that far. Physics don't, either.", "It's a sofa."]]]],
	lunch = [
		["Where do you go for a bit of lunch round here?", "c", "Salty Plaice if you're hungry. Bean Machine if you want to feel good about yourself.", "I'm on mine. That's the point of it.", [["What's the best thing at the Plaice?", "c", "Scampi, and ask for scraps. They don't charge for scraps.", "Fish. It's a chippy."], ["I'll go for hungry, then.", "j", "Good lad, eat by a wall. The gulls come from behind.", "Fine."]]],
		["That gull's got his eye on you.", "j", "I KNOW. I'm not breaking eye contact. You go round the back.", "It's a seagull. They look at things.", [["I'll cover you. Run.", "j", "Ha! If I don't make it, tell my family I had the prawn.", "Are you all right?"], ["He got my chips last week.", "w", "Then you know. You KNOW. It's an organised thing, with them.", "That was your own fault, then."]]]],
	walk = [
		["Do you know if there's a cash machine near here?", "c", "Outside the bank, by the clock. The one in the arcade charges you, so don't.", "Up the road. It's got a big sign.", [["Which way's the clock?", "c", "Towards the sea, and look up. If your feet get wet, you've missed it.", "Towards the sea. Like everything."], ["You're a star, cheers.", "w", "It's my good deed. I can be horrible till teatime now.", "Yep."]]],
		["Sorry, you've dropped something.", "w", "Have I? Oh, it's only a receipt. That's kind, though. Most people would watch it go.", "It's a receipt. It's rubbish.", [["Could've been a winning ticket.", "j", "With my luck I'd have dropped it on the way to the shop.", "It wasn't."], ["Didn't want it blowing into the harbour.", "w", "No. There's enough in there. There's a trolley in there I went to school with.", "Well. It hasn't."]]],
		["Nice day, for once.", "w", "Isn't it? I've got my big coat on because I didn't believe it.", "It'll rain.", [["You could take it off.", "j", "And jinx it for everybody? I couldn't live with myself.", "I'm fine as I am."], ["Doing anything with it?", "c", "I'm going as far as the pier and then I'm coming back. That's the whole plan.", "Minding my own business."], ["Enjoy it while it's here.", "w", "I will. You as well.", "Mm."]]],
		["I like the jacket.", "f", "This? Oh. Well, now I'm glad I ironed it.", "It's a jacket.", [["Where's it from?", "c", "Second Wind. Don't go looking, I had the only good one.", "A shop."], ["It suits you.", "f", "Give over. ...Does it?", "OK. I'm going to keep walking."]]],
		["Is it always this quiet round here?", "c", "Out of season it is. In August you can't see the pavement for elbows.", "It is when people let it be.", [["Which do you like better?", "c", "This. You can hear yourself think. That's not always a treat, mind.", "I don't mind either way."], ["I'm new round here.", "w", "Are you? Right: don't feed the gulls, don't swim off the harbour, don't get the number eight. You're a local now.", "I guessed."]]],
		["You wouldn't have a pound for the bus, would you?", "b", "I've got... seventy, eighty... go on, call it a pound. I've been there.", "No.", [["I'll pay you back.", "w", "You won't, and it's fine. Do it for somebody else.", "I said no."], ["Lifesaver. Thank you.", "w", "Mind how you go.", "I didn't give you anything."]]]]}
const RUDE := [["What are you looking at?", "Nothing much, by the look of it."], ["Out of my way.", "Say please, and I might."], ["Do you always look that miserable?", "Only when I'm spoken to."], ["You stink of chip fat.", "And you've got a face like a dropped pie. Off you go."]]
const GLANCE := {chatty = ["Hiya. You all right?", "Hello!", "Afternoon. Well, whatever it is.", "Hello, you. Do I know you? I do now.", "Oh, good, somebody to talk to.", "Hiya, love."], shy = ["Oh. Um. Hello.", "Sorry, did you... were you talking to me?", "Hi.", "Oh! Hello. I was miles away.", "Me?", "Um. Yes?"], grumpy = ["What?", "Yes?", "If you're selling something, no.", "Go on, then. What?", "I'm listening. Barely.", "Mm?"], joker = ["Whatever it is, I didn't do it.", "If this is about the pigeon, I've got an alibi.", "All right? You look like you want something.", "I've paid for it, honest.", "If it's money, I've got four pence and a button.", "You've caught me on a good day. There's only three a year."], proper = ["Yes, hello?", "Can I help you?", "Good day.", "Yes? Hello there.", "I beg your pardon, were you speaking to me?", "Hello. How do you do."], nosy = ["Hello. I haven't seen you before.", "Ooh, hello. Who are you, then?", "You're not from this street, are you?", "I was just wondering who you were.", "Hello! Is something going on?", "I saw you coming. I see everybody coming."]}
const AGAIN := {rain = ["You dried out, then.", "It's you! No rain this time. Don't look up."], night = ["You got home all right, then?", "Daylight. We're allowed to be friendly in daylight."], early = ["Did you ever get that tea?"], garden = ["The beans are up. I thought of you.", "You've come to look at the slugs."], phone = ["I've got a full bar today. I'm keeping still.", "There's a new goose video. You'd like it."], smoke = ["Don't tell me what time it is."], sit = ["I've saved you half a bench.", "The gull's back. He's brought a friend."], shop = ["Oh, my small wave.", "You again! Same as last time?"], browse = ["Found the bulbs. Third time lucky."], stairs = ["How are the stairs treating you?", "Evening, 2B. Pipes behaving?"], lunch = ["I had the scampi. You were right to ask."], walk = ["Oh, hello. We've met. I never forget a hello.", "I thought that was you."]}
const SOUR := ["Oh. It's you.", "I remember you. I'm not in the mood for it.", "Come to have another go, have you?"]
const DONE := ["Anyway. This is me. Ta-ra.", "Right, I'm off. Nice to have a chat.", "I'd better crack on. See you around, maybe.", "I'll be late if I stand here. Bye, then.", "Well. This won't get the tea on.", "I'll let you get on.", "Nice to meet you. Mind how you go.", "Right. Things to do, none of them good.", "I've got to be somewhere five minutes ago.", "Go on, off you go. I've enjoyed that.", "That's my break over, that is.", "Anyway! Lovely. Bye."]
const COLD := ["I'm going to go now.", "Right. Bye.", "I haven't got time for this.", "I think we're done here.", "Excuse me.", "OK, bye now.", "I'd like to be left alone, please."]
const BACK := ["Back already?", "You again! Go on, what did you forget?", "Did I leave something out?", "Twice in one day. People will talk.", "Hello again. I haven't moved, as you can see.", "Oh, you're still here. Good.", "Was it something I said?", "Go on, then. One more."]
const OKBYE := ["No bother.", "All right. Bye, then.", "OK. Take care.", "Oh. Right you are.", "Suit yourself, love.", "Fair enough.", "Bye, then. That was quick.", "No harm done.", "See you.", "Cheerio."]
const HURT := ["Who raised you?", "There was no need for that. None.", "Wow. OK. Lovely to meet you, too.", "Do you feel better now? Has that helped?"]

## Which scene are the two of you in?
static func _indoors(works: bool) -> String:
	var k := Setting.kind(); if works: return k + "_on" if Setting.PLACE.has(k + "_on") else ("shop" if k in ["browse", "look"] else "work")
	return k if k == "browse" or Setting.PLACE.has(k) else "look"
static func pool_of(sc: String) -> Array:
	if Setting.PLACE.has(sc): return Setting.PLACE[sc]
	if sc == "look": return SCENES.browse.filter(func(e): return not GROCERY.any(func(g): return str(e).contains(g))) + Smalls.LOOK
	if sc == "work": return SCENES.shop.filter(func(e): return not SHELF.any(func(g): return str(e).contains(g))) + Smalls.WORK
	return SCENES[sc]
const GROCERY := ["biscuit", "cat food", "packets", "queue", "cook one", "pension", "bulbs", "Batteries"]; const SHELF := ["shelves", "eggs", "offer", "look all you like", "Look all you like", "small wave", "sign", "What's good in here"]
static func scene(q, w: World) -> String:
	var ind: bool = w.inside != null; var h := G.h()
	if q is Dictionary: return "stairs" if q.get("k", "") == "lobby" else _indoors(q.get("on", false))
	if ind:
		var k := Setting.kind(); return k if k == "browse" or Setting.PLACE.has(k) else "look"
	var d: String = q.doing if q.state == "spot" or q.spot >= 0 else ""
	if d in ["dig", "water", "harvest", "chop"]: return "garden"
	if w.dn.rainy > .5: return "rain"
	if d in ["phone", "call"] or q.gait == "walk_phone": return "phone"
	if d == "smoke": return "smoke"
	if d == "sit": return "sit"
	if h < 7.5 and h > 4.5: return "early"
	if h > 21.0 or h <= 4.5: return "night"
	return "lunch" if h > 11.7 and h < 14.0 and randf() < .5 else "walk"

static var tried := [] # openers you have used lately, so you are offered ones you haven't
## The first minute with somebody you've never met. Gives back [what they say next, how much patience is left], or patience below zero if they've had enough.
static func ice(q, p: Dictionary, o: Dictionary, nm: Callable, w: World) -> Array:
	var sc := scene(q, w); var pool: Array = pool_of(sc).filter(func(e): return Setting.fits(e[0]) and Setting.fits(e[2]))
	if pool.size() < 3: pool = pool_of(sc).duplicate()
	pool.shuffle(); pool.sort_custom(func(x, y): return tried.find(x[0]) < tried.find(y[0])); pool = pool.slice(0, 3); pool.shuffle(); var pat := patience(p, w); var T := temper(p); p.scene = sc
	var rude: Array = RUDE.pick_random(); var ch := pool.map(func(e): return e[0]); ch.append(rude[0]); ch.append("Never mind. Sorry."); o.feel = "rest"; o.choices = ch
	var fan := Gig.known(p); if fan != "": Folk.like(p, 6.0); pat += 1.0; o.feel = "smile"
	var i := clampi(await UI.talk(nm.call(), [fan if fan != "" else SmallTalk.pick(GLANCE[T], "gl" + T)], o), 0, ch.size() - 1); o.erase("choices")
	if i == ch.size() - 1: return ["", -1.0]
	if i == ch.size() - 2:
		var r := land(p, "r", 0); _face(o, r); Folk.like(p, r[0]); if r[0] > 0.0: return ["Ha! " + rude[1] + " I like you.", pat]
		p.sour = int(G.s.day); return [rude[1], -2.0]
	var e: Array = pool[i]; tried.erase(e[0]); tried.append(e[0]); if tried.size() > 40: tried.pop_front()
	var a := land(p, e[1], 0); _face(o, a); Folk.like(p, a[0]); pat += a[0] * .25 - 1.0; if a[0] < 0.0 and pat <= 0.0: return [e[3], -1.5]
	var nx: Array = e[4]; ch = nx.map(func(x): return x[0]); ch.append("Anyway. See you."); o.choices = ch
	i = clampi(await UI.talk(nm.call(), [e[2] if a[0] > 0.0 else e[3]], o), 0, ch.size() - 1); o.erase("choices"); if i == ch.size() - 1: return ["", -1.0]
	var x: Array = nx[i]; a = land(p, x[1], 0); _face(o, a); Folk.like(p, a[0]); G.add_xp("charisma", 12 if a[0] > 0.0 else 5); pat += a[0] * .25 - 1.0
	return [x[2] if a[0] > 0.0 else x[3], pat if a[0] > 0.0 else minf(pat, 1.0 if pat > .5 else -1.5)]
static func _face(o: Dictionary, r: Array) -> void: o.feel = r[1]; o.body = r[2]

# ---- questions people don't mind from somebody they've only just met, and ones you only ask a mate
const FINE := ["Is it always this windy?", "Where's the best bit of town?", "Have the seagulls ever got you?", "What do you make of the new council plans?", "Did you hear the foghorn last night?", "Do you know anywhere cheap to eat?", "What do you reckon to the pier?", "What do you think of the tourists?", "What are they building up in Southampton?", "Lived here long?", "What would make this town better?", "Do you like living by the sea?", "Heard any news?", "What's the strangest thing you've seen today?"]
const CLOSE := ["What keeps you awake at night?", "Do you ever think about packing it all in?", "Have you ever been in trouble with the police?", "Are you any good at keeping secrets?", "What did your nan used to say?", "You look like you've got a lot on your mind.", "What would you put on a plaque about yourself?", "What time do you get up?", "What's the secret to a happy life?"]
static func skip(p: Dictionary, s: int, used: Dictionary, old: bool) -> Dictionary:
	var o := used.duplicate(); var l := SmallTalk.all()
	for i in l.size(): var t: String = l[i][0]; if not Setting.fits(t) or (s == 0 and not t in FINE) or (s == 1 and t in CLOSE) or (not old and t.contains("when you were young")): o[i] = 1
	return o
## Somebody they have told you about, who you can now ask after
static func spoken(p: Dictionary) -> Array: return p.get("spoke", [])
static func speak(p: Dictionary, id: String) -> void: var l: Array = p.get("spoke", []); if not id in l: l.append(id); p.spoke = l
const KINLINE := ["There's %s, my %s. You'd know if you'd met them. You'd have a headache.", "Only %s, my %s, that I'd admit to.", "%s, my %s, is about somewhere. Usually where there's food.", "Loads. %s is the one I'd save from a fire. That's my %s."]
static func kinfolk(p: Dictionary) -> String: ## asked whether they've family here: they name one, and now you know
	var kd := Folk.kd_of(p)
	for id in kd.get("ties", {}): if Cast.P.has(id) and kd.ties[id] in SmallTalk.FAMILY and not id in spoken(p): speak(p, id); Folk._heard(id); return SmallTalk.pick(KINLINE, "kin") % [Cast.first(id), kd.ties[id]]
	if p.kind == "cast": return ["Not here. I've got people, though. Family's who lends you a ladder.", "None that would own up to it."].pick_random()
	var r := Folk.relative(p.id); if r == "": return "You know about all of them now. That's the full set."
	var two := r.split(", my "); return SmallTalk.pick(KINLINE, "kin") % [two[0], two[1]]
