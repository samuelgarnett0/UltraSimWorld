class_name Origin
extends RefCounted
## Who were you before the till? A handful of questions, and a start written from the answers.
## Every start is worth the same: five skills at the same five levels, one edge, one thing worth about 35 pounds, one person who picks up the phone.

const SHAPE := [6, 5, 4, 3, 3]
## question, [answer, main skill, second skill, what it says about you]
const ASK := [
	["School report, Year 11. What did it say?", [["\"Bright. Argues with everyone.\"", "academics", "law", "argued with every teacher you had, and won most of them"], ["\"Never here. Never caught.\"", "stealth", "burglary", "were marked present for a whole year you never attended"], ["\"Carries the whole team.\"", "strength", "fitness", "carried the school team, once literally"], ["\"Could sell us our own cars.\"", "charisma", "business", "sold the head of year his own car"]]],
	["A tenner on the pavement. A bloke ahead of you is patting his pockets.", [["\"Oi, mate. You dropped this.\"", "charisma", "medicine", "still can't walk past somebody in trouble"], ["It's mine now. So is his wallet.", "pickpocket", "stealth", "learned that pockets are only a suggestion"], ["Straight on a horse.", "gambling", "business", "turned a found tenner into ninety quid, and then into nothing"], ["Give it back. He owns a cafe. Get his number.", "business", "retail", "never gave anything away without getting a phone number back"]]],
	["Saturday night, sixteen years old. Where were you?", [["In my room, taking the computer apart.", "tech", "academics", "took the family computer apart, and mostly put it back"], ["In a car park, learning handbrake turns.", "driving", "stealth", "learned to drive in a car park with the lights off"], ["Washing up at the Golden Dragon, watching the chef.", "cooking", "retail", "learned to cook over a sink in the Golden Dragon"], ["Behind the arcade. Somebody had to hold the bag.", "dealing", "charisma", "held bags behind the arcade and never asked what was in them"]]],
	["Somebody shoves you outside the chippy.", [["Shove back. Harder.", "brawling", "strength", "have never once let a shove go"], ["Pick up whatever's nearest.", "weapons", "brawling", "once won a fight with a wet floor sign"], ["Talk him down. Buy him chips.", "charisma", "cooking", "have talked more people out of fights than into them"], ["Already round the corner.", "fitness", "stealth", "can be round a corner before the second punch"]]],
	["Your nan slips on the front step.", [["Check her wrist, keep her talking, ring it in.", "medicine", "charisma", "knew what to do when your nan fell"], ["Carry her in. Kettle on. Cook her tea.", "strength", "cooking", "looked after your nan, right to the end"], ["Write to the council. Then write again.", "law", "academics", "have written forty-one letters to the council and had one reply"], ["Borrow a van, fetch cement, fix the step.", "driving", "tech", "fix things yourself, because nobody else was going to"]]],
	["Two hundred quid by Friday. How?", [["Double shifts.", "retail", "fitness", "have worked more double shifts than birthdays"], ["Somebody left a window open on Hope Road.", "burglary", "stealth", "notice open windows the way other people notice the weather"], ["Walk in, be loud, walk out.", "holdups", "weapons", "found out early how far a loud voice gets you"], ["Buy it for fifty. Sell it for two-fifty.", "business", "dealing", "could always find somebody who wanted what somebody else didn't"]]],
	["The last thing you were really, properly good at?", [["Cards. I count without meaning to.", "gambling", "academics", "count cards without meaning to"], ["Getting in without a key.", "burglary", "pickpocket", "have not carried a door key since you were twelve"], ["Patching people up after football.", "medicine", "fitness", "strapped up half the Sunday league"], ["Fixing phones on the market.", "tech", "retail", "fixed half the phones in Weymouth for a fiver each"]]],
	["What does rich look like?", [["My name on the door.", "law", "business", "want your name on a door, in brass"], ["Nobody telling me what to do. Ever.", "holdups", "brawling", "don't take orders well"], ["A full fridge and a quiet house.", "cooking", "retail", "want a full fridge and a quiet house, and that's all"], ["Everyone in the room owing me one.", "dealing", "gambling", "like it when people owe you"]]],
	["The bus breaks down on the relief road. In the rain.", [["Walk. It's only five miles.", "fitness", "strength", "walk everywhere, whatever the weather's doing"], ["Bonnet up. How hard can it be?", "driving", "tech", "got a broken-down bus going again with a pair of tights"], ["Sell umbrellas.", "retail", "business", "sold umbrellas on a broken-down bus"], ["Everyone's asleep. Look at all those coats.", "pickpocket", "charisma", "got off a broken-down bus better off than you got on"]]]]
const EDGE := ["What keeps you going?", [["I can run for days on crisps.", "belly", "Iron stomach", "You get hungry a quarter slower."], ["Four hours' sleep and I'm fine.", "sleep", "Light sleeper", "You tire a quarter slower."], ["I make my own fun.", "cheer", "Own best company", "Fun and social drop a quarter slower."], ["Good lungs. Bad attitude.", "lungs", "Good lungs", "Sprinting costs a quarter less stamina."]]]
const ITEM := ["What's in the drawer by your bed?", [["Nan's emergency envelope.", "nan", "£35 in an envelope", "Nan's writing on the front: 'Not for beer.'"], ["A set of picks. Long story.", "picks", "Lockpick set", "Worth £35 to the right person."], ["A balaclava. The cricket bat's under the bed.", "bat", "Cricket bat and balaclava", "It was a cold summer. Worth £33."], ["Nothing. The freezer's full, though.", "meals", "Eight home-cooked meals", "About £35 of shopping, already done."]]]
const PAL := ["Three in the morning and it's all gone wrong. Who picks up?", [["Priya. She'd shout first, then help.", "priya", "Priya Nair", "She already likes you more than she lets on."], ["Dazza. He's up anyway.", "dazza", "Dazza Pike", "He reckons you're all right."], ["Mags. She'd bring a flask.", "mags", "Mags Orchard", "She's been saving you a desk."], ["Vinny. He owes me one.", "vinny", "Vinny Castellane", "He never forgets a favour."]]]
const NOUN := {academics = "SCHOLAR", tech = "TINKERER", business = "HUSTLER", law = "ADVOCATE", charisma = "CHARMER", medicine = "MEDIC", fitness = "RUNNER", strength = "GRAFTER", cooking = "COOK", driving = "DRIVER", retail = "SHOPKEEPER", gambling = "CARD SHARP", brawling = "SCRAPPER", weapons = "HEAVY", pickpocket = "DIP", burglary = "BURGLAR", dealing = "FIXER", holdups = "CHANCER", stealth = "SHADOW"}
const ADJ := {academics = "BOOKISH", tech = "WIRED", business = "SHREWD", law = "STUBBORN", charisma = "SMOOTH", medicine = "KIND", fitness = "RESTLESS", strength = "SOLID", cooking = "WELL-FED", driving = "FAST", retail = "PATIENT", gambling = "LUCKY", brawling = "BRUISED", weapons = "DANGEROUS", pickpocket = "LIGHT-FINGERED", burglary = "NOSY", dealing = "CONNECTED", holdups = "RECKLESS", stealth = "QUIET"}
const LOOK := [["idle", "rest"], ["phone", "smirk"], ["foldarms", "rest"], ["idle2", "smile"], ["talk", "smirk"], ["foldarms", "sad"], ["idle", "smile"], ["phone", "rest"], ["talk", "rest"]]

static func xp_for(l: int) -> float: return ceilf(30.0 * pow(float(l - 1), 1.9)) + 1.0

## Works out a start from the answers given. ans: [[question, answer], ...] into ASK, then edge, item and friend.
static func write(ans: Array, e: int, i: int, p: int) -> Dictionary:
	var pts := {}; var said := []; var n := 0
	for a in ans: var o: Array = ASK[a[0]][1][a[1]]; pts[o[1]] = float(pts.get(o[1], 0.0)) + 3.0 - n * .01; pts[o[2]] = float(pts.get(o[2], 0.0)) + 2.0 - n * .01; said.append([pts[o[1]], o[3]]); n += 1
	var ks := pts.keys(); ks.sort_custom(func(x, y): return pts[x] > pts[y]); var xp := {}; for k in SHAPE.size(): xp[ks[k]] = xp_for(SHAPE[k])
	var own := []; for a in ans: var o: Array = ASK[a[0]][1][a[1]]; own.append([ks.find(o[1]), o[3]])
	own.sort_custom(func(x, y): return x[0] < y[0])
	return {title = "THE %s %s" % [ADJ[ks[1]], NOUN[ks[0]]], top = ks.slice(0, SHAPE.size()), xp = xp, edge = EDGE[1][e], item = ITEM[1][i], pal = PAL[1][p], story = "You %s. You %s. And you %s." % [own[0][1], own[1][1], own[2][1]]}

static func give(r: Dictionary) -> void:
	G.s.origin = r.title; for k in r.xp: G.s.xp[k] = r.xp[k]
	G.s.flags["edge_" + str(r.edge[1])] = true; G.s.friends[r.pal[1]][1] = float(G.s.friends[r.pal[1]][1]) + 2.0
	match r.item[1]:
		"nan": G.s.flags.nan = 35
		"picks": G.s.inv.lockpick = 1
		"bat": G.s.inv.bat = 1; G.s.inv.balaclava = 1
		"meals": Pantry.basics(2); Pantry.give({tea = 10})

class Card extends Control: ## the page behind each question
	var n := 0; var of := 1; var q := ""; var t := 0.0; var res := {}
	func _process(d: float) -> void: t += d; queue_redraw()
	func _draw() -> void:
		var s := size; var m := UI.margin(); var e := 1.0 - pow(1.0 - clampf(t * 3.4, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY)
		draw_colored_polygon(PackedVector2Array([Vector2(s.x * .50, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(s.x * .66, s.y)]), Color(UI.BLUE, .34)); draw_colored_polygon(PackedVector2Array([Vector2(s.x * .50 - 9, 0), Vector2(s.x * .50, 0), Vector2(s.x * .66, s.y), Vector2(s.x * .66 - 9, s.y)]), UI.ACID); UI.dots(self, Rect2(s.x * .60, s.y * .55, s.x * .40, s.y * .45), Color(UI.INK, .30), 22)
		if res.is_empty():
			var big := "%d" % (n + 1); draw_string(UI.F_TITLE, Vector2(m - 14 - (1 - e) * 90, s.y * .97), big, HORIZONTAL_ALIGNMENT_LEFT, -1, int(s.y * .72), Color(UI.BLUE, .30))
			for i in of: UI.slab(self, Rect2(m + i * 34, 30, 26, 9), UI.ACID if i <= n else Color(UI.PAPER, .22), 4)
			var w := s.x * (.56 if s.x > s.y * 1.3 else .72); var fs := 42 if s.x > 1100 else 36; var h := UI.F_TITLE.get_multiline_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, w - m - 40, fs).y; UI.bar(self, Rect2(-20, 62, (w + 20) * e, h + 40), Color(0, 0, 0, .97), 1, UI.ACID); draw_multiline_string(UI.F_TITLE, Vector2(m - (1 - e) * 60, 62 + fs + 10), q, HORIZONTAL_ALIGNMENT_LEFT, w - m - 40, fs, -1, Color(UI.PAPER, e))
			return
		var y := s.y * .045; var fs := 74
		while fs > 34 and UI.F_TITLE.get_string_size(res.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > s.x * .60: fs -= 3
		var tw := UI.F_TITLE.get_string_size(res.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; UI.bar(self, Rect2(-20, y, (tw + m + 60) * e, fs * 1.22), Color(0, 0, 0, .97), 1, UI.ACID); draw_string(UI.F_TITLE, Vector2(m, y + fs), res.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.ACID); y += fs * 1.22 + 22
		var w2 := s.x * (.52 if s.x > s.y * 1.3 else .62) - m; draw_multiline_string(UI.F_BODY, Vector2(m, y + 20), res.story, HORIZONTAL_ALIGNMENT_LEFT, w2, 22, 4, UI.PAPER); y += UI.F_BODY.get_multiline_string_size(res.story, HORIZONTAL_ALIGNMENT_LEFT, w2, 22, 4).y + 18; var i := 0
		for k in res.top: # skills: always the same five levels
			var a := clampf(t * 3 - .35 - i * .12, 0, 1); var lv: int = Origin.SHAPE[i]; draw_string(UI.F_BOLD, Vector2(m, y + 20), DB.SKILLS[k][0].to_upper(), HORIZONTAL_ALIGNMENT_LEFT, w2 * .42, 20, Color(UI.PAPER, a))
			for j in 6: UI.slab(self, Rect2(m + w2 * .42 + j * w2 * .068, y + 5, w2 * .060, 15), UI.ACID if j < lv and a > j / 6.0 else Color(UI.PAPER, .14), 5)
			draw_string(UI.F_BOLD, Vector2(m + w2 * .85, y + 20), "LEVEL %d" % lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(UI.PAPER, a * .8)); y += 27; i += 1
		y += 10
		for r in [["EDGE", res.edge], ["IN THE DRAWER", res.item], ["PICKS UP", res.pal]]:
			var a := clampf(t * 3 - 1.0 - i * .08, 0, 1); draw_string(UI.F_BOLD, Vector2(m, y + 18), r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(UI.ACID, a)); draw_string(UI.F_BOLD, Vector2(m + 148, y + 18), r[1][2], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(UI.PAPER, a)); draw_string(UI.F_BODY, Vector2(m + 148, y + 39), r[1][3], HORIZONTAL_ALIGNMENT_LEFT, w2 - 148, 17, Color(UI.PAPER, a * .72)); y += 48; i += 1

## Him or her: the first thing asked. The two stand side by side; tap one to look closer, then say so.
class Two extends Control:
	var t := 0.0; var on := 0; var k := [1.0, 0.0]; var st := []; var done := -1; var go: UI.Btn
	func _ready() -> void:
		for i in 2: var g := UI.Stage.new(Look.lead(i)); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(g); st.append(g)
		go = UI.Btn.new("PLAY AS HIM"); go.big = 30; go.size = Vector2(330, 70); go.col = UI.ACID; go.pressed.connect(func(): if done < 0 and t > .4: Au.play("ok"); done = on); add_child(go); st[0].h.express("smirk"); st[1].h.express("smile")
	func pick(i: int) -> void:
		if i == on or done >= 0: return
		on = i; Au.play("whoosh", 1.2, -6); go.t = ["PLAY AS HIM", "PLAY AS HER"][i]; go.queue_redraw(); st[i].h.play("idle2"); st[i].h.express(["smirk", "smile"][i])
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: pick(0 if e.position.x < size.x * .5 else 1); accept_event()
	func _process(d: float) -> void:
		t += d; var s := size; var w := minf(s.x * .50, s.y * .80); if Input.is_action_just_pressed("ui_left"): pick(0)
		if Input.is_action_just_pressed("ui_right"): pick(1)
		for i in 2: k[i] = lerpf(k[i], 1.0 if i == on else 0.0, 1.0 - exp(-d * 9.0)); var z: float = lerpf(.90, 1.0, k[i]); var g: Control = st[i]; g.size = Vector2(w, w * 1.25) * z; g.position = Vector2(s.x * (.27 + .46 * i) - g.size.x * .5, s.y - g.size.y - 6.0); g.modulate = Color.WHITE.lerp(Color(.40, .48, .60), 1.0 - k[i])
		go.position = Vector2(s.x * .5 - 165, s.y - 88); queue_redraw()
	func _draw() -> void:
		var s := size; var e := 1.0 - pow(1.0 - clampf(t * 3.0, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY); var m := lerpf(.44, .56, k[0]) * s.x
		var L := PackedVector2Array([Vector2(0, 0), Vector2(m + 60, 0), Vector2(m - 60, s.y), Vector2(0, s.y)]); var R := PackedVector2Array([Vector2(m + 60, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(m - 60, s.y)])
		draw_colored_polygon(L, Color(UI.BLUE, .12 + .30 * k[0])); draw_colored_polygon(R, Color(UI.BLUE, .12 + .30 * k[1])); draw_colored_polygon(PackedVector2Array([Vector2(m + 55, 0), Vector2(m + 65, 0), Vector2(m - 55, s.y), Vector2(m - 65, s.y)]), UI.ACID)
		UI.dots(self, Rect2(0 if on == 0 else s.x * .62, s.y * .60, s.x * .38, s.y * .40), Color(UI.INK, .30), 22); var q := "WHO ARE YOU?"; UI.bar(self, Rect2(-20, 26, (UI.margin() + UI.F_TITLE.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x + 64) * e, 66), Color(0, 0, 0, .97), 1, UI.ACID); draw_string(UI.F_TITLE, Vector2(UI.margin(), 74), q, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(UI.PAPER, e))
static func who() -> int:
	if not UI.auto.is_empty(): return 0
	var root := Control.new(); UI._open(root); var c := Two.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(c)
	while c.done < 0: await UI.get_tree().process_frame
	var g: int = c.done; await UI.get_tree().create_timer(.18).timeout; UI._close(root); return g

## The whole thing. Returns the finished start.
static func run() -> Dictionary:
	if not UI.auto.is_empty(): return write([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0], [5, 0]], 0, 0, 0)
	while true:
		var pool := range(ASK.size()); pool.shuffle(); var qs := []; for k in 6: qs.append(ASK[pool[k]])
		qs.append_array([EDGE, ITEM, PAL]); var got := []; var root := Control.new(); UI._open(root); var c := Card.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.of = qs.size(); root.add_child(c); var sz := UI.size()
		var st := UI.Stage.new(G.s.look, true); root.add_child(st); st.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sw := minf(sz.x * .46, sz.y * .92); st.size = Vector2(sw, minf(sz.y, sw * 1.1)); st.position = Vector2(sz.x - sw * .98 + 260, sz.y - st.size.y); st.create_tween().tween_property(st, "position:x", sz.x - sw * .98, .45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		for n in qs.size():
			c.n = n; c.q = qs[n][0]; c.t = 0.0; st.h.play(LOOK[n][0]); st.h.express(LOOK[n][1]); Au.play("open"); got.append(await _pick(root, qs[n][1].map(func(o): return o[0]), sz))
		var ans := []; for k in 6: ans.append([pool[k], got[k]])
		var r := write(ans, got[6], got[7], got[8]); Au.play("slam"); c.res = r; c.t = 0.0; st.h.play("idle"); st.h.express("smirk"); await UI.get_tree().create_timer(.9).timeout; var k := await _pick(root, ["THAT'S ME", "ASK ME AGAIN"], sz, true); UI._close(root)
		if k == 0: return r
	return {}

static func _pick(root: Control, opts: Array, sz: Vector2, end := false) -> int:
	var done := [-1]; var bs := []; var w := sz.x * (.50 if sz.x > sz.y * 1.3 else .64)
	for i in opts.size():
		var b := UI.Btn.new(opts[i]); b.big = 26 if sz.x > 1100 else 23; b.size = Vector2(w if not end else 230.0, 62); b.col = UI.ACID if end and i == 0 else UI.PAPER; root.add_child(b); bs.append(b)
		b.position = Vector2(UI.margin() + i * 14 - 40, sz.y - 26 - (opts.size() - i) * 72) if not end else Vector2(UI.margin() + i * 250, sz.y - 80); b.modulate.a = 0.0; var tw := b.create_tween(); tw.tween_interval(.16 + i * .06); tw.set_parallel(true); tw.tween_property(b, "modulate:a", 1.0, .16); tw.tween_property(b, "position:x", b.position.x + (40 if not end else 0), .24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		b.pressed.connect(func(): if done[0] < 0: Au.play("ok"); done[0] = i)
	while done[0] < 0: await UI.get_tree().process_frame
	for b in bs: b.create_tween().tween_property(b, "position:x", b.position.x - 140, .12); b.create_tween().tween_property(b, "modulate:a", 0.0, .12)
	await UI.get_tree().create_timer(.13).timeout; for b in bs: b.queue_free()
	return done[0]
