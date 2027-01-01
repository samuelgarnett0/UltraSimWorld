class_name Office
extends RefCounted
## Work that happens in the head: code, cables, courtrooms, other people's houses, other people's money.

## ------------------------------------------------------------ one of these lines is lying
class Debug extends Job:
	const P := [["Add up the basket", ["total = 0", "for item in basket:", "    total = item.price", "print(total)"], 2, "IT FORGETS THE LAST ONE"], ["Let adults in", ["age = ask('How old?')", "if age < 18:", "    open_door()", "else: turn_away()"], 1, "THAT LETS THE KIDS IN"], ["Count down from ten", ["n = 10", "while n > 0:", "    print(n)", "    n = n + 1"], 3, "IT NEVER GETS TO NOUGHT"], ["Find the dearest house", ["best = houses[0]", "for h in houses:", "    if h.price < best.price:", "        best = h"], 2, "THAT'S THE CHEAPEST"],
		["Lock after three tries", ["tries = 0", "while tries < 3:", "    check(password)", "lock_account()"], 2, "NOBODY'S COUNTING THE TRIES"], ["Ten per cent off", ["price = 50.00", "off = price * 0.01", "price = price - off", "print(price)"], 1, "THAT'S ONE PER CENT"], ["Say hello by name", ["name = ask('Name?')", "msg = 'Hello ' + nmae", "print(msg)", "wave()"], 1, "NMAE?"], ["Average of three", ["a, b, c = 4, 6, 8", "sum = a + b + c", "mean = sum / 2", "print(mean)"], 2, "THREE OF THEM"],
		["Is it a weekend?", ["d = today()", "if d == SAT and d == SUN:", "    lie_in()", "else: get_up()"], 1, "IT CAN'T BE BOTH"], ["Send one email each", ["for p in people:", "    for q in people:", "        send(p)", "print('done')"], 1, "EVERYBODY GETS FORTY"], ["Take payment, then ship", ["ship(order)", "ok = charge(card)", "if not ok: say('No')", "thank(customer)"], 0, "IT'S GONE BEFORE THEY'VE PAID"], ["Turn the heating on", ["t = read_temp()", "if t > 18:", "    heating.on()", "else: heating.off()"], 1, "IT HEATS A WARM HOUSE"],
		["Keep the last message", ["msgs = inbox()", "n = len(msgs)", "last = msgs[n]", "show(last)"], 2, "COUNTING STARTS AT NOUGHT"], ["Delete old backups", ["for f in backups:", "    if f.age > 30:", "        delete(backups)", "log('tidy')"], 2, "THAT'S ALL OF THEM"], ["Split the bill", ["bill = 84.00", "each = people / bill", "for p in people_list:", "    ask(p, each)"], 1, "UPSIDE DOWN"], ["Hide the password", ["pw = ask('Password?')", "print(pw)", "h = hash(pw)", "save(h)"], 1, "ON THE SCREEN, FOR EVERYONE"],
		["Stop at the red light", ["c = light.colour", "if c = 'red':", "    brake()", "else: carry_on()"], 1, "ONE EQUALS SIGN SETS IT"], ["Sell while there's stock", ["while stock >= 0:", "    sell_one()", "    stock = stock - 1", "say('Sold out')"], 0, "SELLS ONE YOU HAVEN'T GOT"]]
	var l := []; var cur := []; var n_ := 0; var need := 8; var lab := []; var goal: Label3D; var busy_ := 0.0; var bars := []
	func view() -> void: look(Vector3(0, .62, 1.45), Vector3(0, .46, 0), 1.75, .98)
	func build() -> void:
		wall(Color("2b3350"), -1.6, 3.2)
		top(Color("4a3a34"), 3.6, 1.4)
		var m := MK.new()
		m.box(Vector3(0, .50, -.06), Vector3(1.36, .80, .06), Color("1a1e28"))
		m.box(Vector3(0, .50, -.028), Vector3(1.30, .74, .004), Color("0d1f2e"))
		m.box(Vector3(0, .845, -.024), Vector3(1.30, .05, .004), Color("21506a"))
		m.cyl(Vector3(0, 0, -.10), Vector3(0, .12, -.10), .05, .04, 14, Color("1a1e28"))
		m.box(Vector3(0, .01, .34), Vector3(.80, .025, .26), Color("23283a"))
		for r in 4:
			for c in 14:
				m.box(Vector3(-.36 + c * .055, .026, .25 + r * .055), Vector3(.045, .012, .044), Color("3a4260"))
		for i in 3:
			m.ball(Vector3(-.62 + i * .03, .846, -.020), Vector3(.009, .009, .003), [UI.CORAL, GOLD, Color("7ae07a")][i])
		put(m); prod("mug", Vector3(.72, 0, .26), .11); prod("cola", Vector3(-.74, 0, .22), .13); bit("plant_s", Vector3(1.05, 0, -.30), 0.0, .7); goal = words("", Vector3(0, .765, -.022), .060, Color("8af0d8")); goal.outline_size = 0
		for i in 4:
			bars.append(glow(Vector3(1.26, .115, .002), Vector3(0, .655 - i * .135, -.0255), Color("142c40")))
			var q := words("", Vector3(-.52, .655 - i * .135, -.021), .062, CREAM)
			q.outline_size = 0
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			q.position.x = -.52
			lab.append(q)
			var nr := words(str(i + 1), Vector3(-.585, .655 - i * .135, -.021), .045, Color("4f7a94"))
			nr.outline_size = 0
	func start() -> void: l = P.duplicate(); l.shuffle(); need = 7 + level; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need or l.is_empty():
			finish()
			return
		cur = l.pop_front()
		goal.text = "# " + cur[0]
		for i in 4:
			lab[i].text = cur[1][i]
			lab[i].modulate = CREAM
			lab[i].pixel_size = .062 / lab[i].font_size
			fit(lab[i], 1.12)
			(bars[i].material_override as StandardMaterial3D).albedo_color = Color("142c40")
		Au.play("tick", 1.4, -4)
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		for i in 4:
			if absf(at(bars[i].position).y - p.y) > 42.0:
				continue
			busy_ = .9
			var hit_: bool = i == cur[2]
			(bars[cur[2]].material_override as StandardMaterial3D).albedo_color = Color("1f6f58") if hit_ else Color("8a3a3a")
			if hit_:
				yes_(cur[3])
			else:
				no_("LINE %d. %s" % [cur[2] + 1, cur[3]])
				busy_ = 1.6
			return
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and not cur.is_empty():
			poke(bars[cur[2]].position)

## ------------------------------------------------------------ turn the pieces until the lights come on
class Pipes extends Job:
	const DX := [0, 1, 0, -1]; const DY := [-1, 0, 1, 0]
	var W_ := 6; var H_ := 4; var g := []; var src := Vector2i.ZERO; var n_ := 0; var need := 2; var busy_ := 0.0; var lit := 0; var ends := 0; var root: Node3D; var sz := .22
	func view() -> void: look(Vector3(0, .06, 2.0), Vector3(0, .07, 0), 2.1, 1.44)
	func build() -> void:
		wall(Color("232a44"), -.5, 3.0)
		var m := MK.new()
		m.box(Vector3(0, 0, -.06), Vector3(1.62, 1.12, .08), Color("3a4260"))
		m.box(Vector3(0, 0, -.018), Vector3(1.54, 1.04, .01), Color("10182a"))
		for e: float in [-1.0, 1.0]:
			m.box(Vector3(e * 1.05, 0, -.10), Vector3(.34, 1.3, .10), Color("2a3048"))
			for i in 9:
				m.box(Vector3(e * 1.05, -.5 + i * .125, -.045), Vector3(.28, .08, .01), Color("171c2e"))
				glow(Vector3(.02, .02, .01), Vector3(e * 1.05 + .10, -.5 + i * .125, -.038), [Color("7ae07a"), Color("5ab4ff"), GOLD][i % 3])
		put(m)
	func start() -> void: need = 2 if level < 3 else 3; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if root:
			root.queue_free()
		root = Node3D.new()
		vp.add_child(root)
		W_ = 6
		H_ = 4
		g.clear()
		for i in W_ * H_:
			g.append({m = 0, r = 0, n = null, rot = 0.0})
		src = Vector2i(R.randi() % W_, R.randi() % H_); var seen := {src: true}; var front := [src] # a tree that reaches every square
		while seen.size() < W_ * H_:
			var c: Vector2i = front.pick_random() if R.randf() < .35 else front[-1]
			var o_ := []
			for d in 4:
				var q := c + Vector2i(DX[d], DY[d])
				if q.x >= 0 and q.y >= 0 and q.x < W_ and q.y < H_ and not seen.has(q):
					o_.append(d)
			if o_.is_empty():
				front.erase(c)
				continue
			var d2: int = o_.pick_random(); var q2 := c + Vector2i(DX[d2], DY[d2]); g[c.y * W_ + c.x].m |= 1 << d2; g[q2.y * W_ + q2.x].m |= 1 << ((d2 + 2) % 4); seen[q2] = true; front.append(q2)
		ends = 0
		for i in g.size():
			var c: Dictionary = g[i]; c.r = R.randi_range(1, 3) if c.m != 15 else 0; c.rot = c.r; var n := Node3D.new(); n.position = Vector3((i % W_ - (W_ - 1) * .5) * .245, ((H_ - 1) * .5 - i / W_) * .245, 0); root.add_child(n); var m := MK.new(); m.box(Vector3(0, 0, -.006), Vector3(.232, .232, .012), Color("26304a")); put(m, Vector3.ZERO, .002, n); var k := Node3D.new(); n.add_child(k); c.n = k; c.p = n.position; c.glow = []; var deg := 0
			for d in 4:
				if c.m & (1 << d):
					deg += 1
					c.glow.append(glow(Vector3(.045 if d % 2 == 0 else .122, .122 if d % 2 == 0 else .045, .016), Vector3(DX[d] * .061, -DY[d] * .061, .010), Color("4a5674"), k))
			c.end = deg == 1 and i != src.y * W_ + src.x
			if c.end:
				ends += 1
				var s := MK.new()
				s.box(Vector3(0, .006, .022), Vector3(.13, .095, .03), Color("dfe6ec"))
				s.box(Vector3(0, -.052, .022), Vector3(.05, .02, .02), Color("8a94a0"))
				put(s, Vector3.ZERO, .003, n)
				c.scr = glow(Vector3(.108, .072, .004), Vector3(0, .007, .039), Color("16202e"), n)
			elif i == src.y * W_ + src.x:
				glow(Vector3(.12, .12, .05), Vector3(0, 0, .02), UI.ACID, n)
				var w_ := words("IN", Vector3(0, 0, .05), .07, UI.INK, Vector3.ZERO, n)
				w_.outline_size = 0
			else:
				c.glow.append(glow(Vector3(.052, .052, .018), Vector3(0, 0, .010), Color("4a5674"), k))
		_flow()
	func _m(c: Dictionary) -> int:
		var v := 0
		for d in 4:
			if c.m & (1 << d):
				v |= 1 << ((d + c.r) % 4)
		return v
	func _flow() -> void:
		var on_ := {src: true}; var q := [src]
		while not q.is_empty():
			var c: Vector2i = q.pop_back(); var m := _m(g[c.y * W_ + c.x])
			for d in 4:
				if not m & (1 << d):
					continue
				var e := c + Vector2i(DX[d], DY[d])
				if e.x < 0 or e.y < 0 or e.x >= W_ or e.y >= H_ or on_.has(e):
					continue
				if _m(g[e.y * W_ + e.x]) & (1 << ((d + 2) % 4)):
					on_[e] = true
					q.append(e)
		lit = 0
		for i in g.size():
			var l_ := on_.has(Vector2i(i % W_, i / W_))
			for z in g[i].glow:
				(z.material_override as StandardMaterial3D).albedo_color = UI.TEAL if l_ else Color("4a5674")
			if g[i].end:
				(g[i].scr.material_override as StandardMaterial3D).albedo_color = Color("7dffcf") if l_ else Color("16202e")
				if l_:
					lit += 1
		if lit >= ends and busy_ <= 0.0:
			busy_ = 1.1
			yes_("ALL UP")
			Au.play("good")
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		for c in g:
			if at(c.p).distance_to(p) < at(c.p).distance_to(at(c.p + Vector3(.13, 0, 0))):
				c.r = (c.r + 1) % 4
				var tw := create_tween()
				c.rot += 1.0
				tw.tween_property(c.n, "rotation:z", -c.rot * PI * .5, .09)
				Au.play("switch", 1.2, -6)
				_flow()
				return
	func timeup() -> void: good += .85 * lit / maxf(ends, 1); finish()
	func tick(d: float) -> void:
		for c in g:
			if is_instance_valid(c.n) and c.n.rotation.z == 0.0 and c.rot != 0.0:
				c.n.rotation.z = -c.rot * PI * .5
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func note_() -> String: return "%d OF %d MACHINES UP   BOARD %d OF %d" % [lit, ends, mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0:
			return
		for c in g:
			if c.r % 4 != 0:
				poke(c.p)
				return

## ------------------------------------------------------------ say it again, but slowly
class Evidence extends Job:
	const P := [["\"I was home all night. I never left the sofa.\"", [["BUS TICKET", "23:12, Kings Statue"], ["PIZZA BOX", "Ham and pineapple"], ["TV LICENCE", "Paid to March"], ["SLIPPERS", "Left one chewed"]], 0, "HE WAS ON THE 23:12"], ["\"It was pitch black. I saw his face clearly.\"", [["A TORCH", "No batteries in it"], ["A SKETCH", "Two eyes, one nose"], ["THE LAMP", "Broken since June"], ["A COAT", "Brown"]], 2, "THE LAMP'S BEEN OUT SINCE JUNE"], ["\"I can't drive, Your Honour. Never learned.\"", [["A BIKE PUMP", "Rusty"], ["SPEEDING FINE", "In his name, 2031"], ["A MAP", "Coffee on it"], ["BUS PASS", "Out of date"]], 1, "FIFTY-ONE IN A THIRTY"], ["\"I'd never been in that shop before.\"", [["A RECEIPT", "Cash, no name"], ["SHOPPING BAG", "Ten pence"], ["LOYALTY CARD", "He's got gold status"], ["A TROLLEY", "Bad wheel"]], 2, "GOLD STATUS"],
		["\"The dog did it. He's vicious.\"", [["THE DOG", "Eleven, no teeth"], ["A LEAD", "Blue"], ["A BOWL", "Says PRINCESS"], ["TORN SLEEVE", "Clean cut"]], 0, "WHAT WITH?"], ["\"I was at sea that weekend. Fishing.\"", [["A NET", "Mended twice"], ["HARBOUR LOG", "Boat never left"], ["A MACKEREL", "Fresh enough"], ["OILSKINS", "Yellow"]], 1, "THE BOAT NEVER LEFT"], ["\"I've a bad back. I couldn't lift a kettle.\"", [["DOCTOR'S NOTE", "Spelled 'bak'"], ["A KETTLE", "Limescale"], ["A CUSHION", "Floral"], ["A TROPHY", "Strongman, last month"]], 3, "FIRST PLACE"], ["\"That money's from my nan.\"", [["A BIRTHDAY CARD", "Signed 'Nan'"], ["DEATH NOTICE", "Nan, 1998"], ["AN ENVELOPE", "Brown"], ["A PHOTO", "Nan, smiling"]], 1, "NAN'S BEEN GONE A WHILE"],
		["\"I left at nine. The fire was at ten.\"", [["A MATCHBOX", "Three left"], ["CAR PARK CAMERA", "He leaves 22:04"], ["A SINGED HAT", "Not his size"], ["A PINT GLASS", "Empty"]], 1, "TEN OH FOUR"], ["\"I don't know her. Never met the woman.\"", [["A SCARF", "Hers"], ["A PHONE", "No signal"], ["WEDDING PHOTO", "Both of them"], ["A TEACUP", "Lipstick on it"]], 2, "LOVELY CAKE"], ["\"The painting was already gone when I got in.\"", [["ALARM LOG", "Off at 02:10, his code"], ["A LADDER", "Six rungs"], ["A NAIL", "Bent"], ["PAINT FLAKE", "Blue"]], 0, "HIS CODE. TEN PAST TWO"], ["\"I'm allergic to fish. I'd not go near it.\"", [["AN APRON", "Clean"], ["A CHIP FORK", "Wooden"], ["HIS LUNCHES", "Tuna, tuna, tuna"], ["A LEMON", "Half"]], 2, "TUNA, TUNA, TUNA"],
		["\"It was raining so hard I couldn't see.\"", [["AN UMBRELLA", "Bone dry"], ["WEATHER REPORT", "Driest day of the year"], ["A RAINCOAT", "Borrowed"], ["A PUDDLE", "Photographed"]], 1, "NOT A DROP"], ["\"I can't read, so I never saw the sign.\"", [["THE SIGN", "KEEP OUT"], ["A FENCE", "Climbed"], ["A PENCIL", "Chewed"], ["LIBRARY CARD", "Book of the month club"]], 3, "BOOK OF THE MONTH"]]
	var l := []; var cur := []; var n_ := 0; var need := 7; var ex := []; var sus: Human; var busy_ := 0.0; var mal := 0.0
	func view() -> void: look(Vector3(0, 2.05, 2.35), Vector3(0, 1.06, -.10), 2.9, 2.0)
	func build() -> void:
		wall(Color("6a4028"), -2.2, 4.4, Color("4a2a1c"))
		ground(Color("7a3038"), 0.0, Vector2(9, 9))
		var m := MK.new()
		m.box(Vector3(0, .62, .62), Vector3(2.7, .06, .86), Color("7a4a2c"))
		m.box(Vector3(0, .32, .98), Vector3(2.6, .6, .06), Color("5a3420"))
		m.box(Vector3(0, .55, -.52), Vector3(1.3, 1.1, .07), Color("7a4a2c"))
		m.box(Vector3(0, 1.12, -.52), Vector3(1.4, .05, .14), Color("9a6a42"))
		for e: float in [-1.0, 1.0]:
			m.box(Vector3(e * .68, .55, -.85), Vector3(.07, 1.1, .66), Color("7a4a2c"))
			m.cyl(Vector3(e * 1.7, -.0, -2.0), Vector3(e * 1.7, 3.2, -2.0), .14, .14, 18, Color("e4d8c4"))
		m.box(Vector3(0, 2.3, -2.12), Vector3(.9, .9, .05), Color("d8b04a")); put(m); words("DORSET CROWN COURT", Vector3(0, 2.3, -2.08), .11, Color("3a2018"))
	func start() -> void: l = P.duplicate(); l.shuffle(); need = 6 + level; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need or l.is_empty():
			finish()
			return
		for q in ex:
			q.queue_free()
		ex.clear()
		cur = l.pop_front()
		var lk := Look.fresh(R).duplicate(true)
		if not "his" in str(cur) and false:
			lk.sex = 1
		if sus:
			sus.queue_free()
		sus = who(lk, Vector3(0, .22, -.95), "idle", PI)
		sus.talk(2.5)
		sus.express("smug" if n_ % 2 else "rest")
		for i in 4:
			var n := sheet(.56, .40, Color("fdf6e0"), Vector3(-.96 + i * .64, .655, 1.5)); n.rotation.y = R.randf_range(-.05, .05); write("EXHIBIT %s" % "ABCD"[i], n, Vector3(0, 0, -.145), .040, Color("c8443c")); fit(write(cur[1][i][0], n, Vector3(0, 0, -.045), .062, Color("23406a")), .50); write(cur[1][i][1], n, Vector3(0, 0, .085), .044, Color("2a2230"), .50); ex.append(n); create_tween().tween_property(n, "position:z", .62, .2 + i * .05).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Au.play("paper")
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0 or cur.is_empty():
			return
		var i := which(ex, p, 130.0)
		if i < 0:
			return
		busy_ = 1.5; var n: Node3D = ex[i]; create_tween().tween_property(n, "position", Vector3(0, 1.0, .9), .16); create_tween().tween_property(n, "rotation:x", .7, .16); Au.play("slam", 1.4, -5)
		if i == cur[2]:
			yes_(cur[3])
			sus.express("sad")
		else:
			no_("SO? HE'S STILL SMILING")
			sus.express("joy")
			create_tween().tween_property(ex[cur[2]], "position:y", .76, .2)
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func draw_(_c: Control) -> void:
		if not cur.is_empty():
			say_bar(cur[0], at(Vector3(0, .78, -.48)).y, 36)
	func note_() -> String: return "WITNESS %d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and not ex.is_empty():
			tap(at(ex[cur[2]].global_position), 0)

## ------------------------------------------------------------ five houses, and somebody who knows exactly what they want
class Match_ extends Job:
	var hs := []; var ask := {}; var n_ := 0; var need := 8; var key_: Node3D; var held_ := false; var guest: Human; var busy_ := 0.0; var say := ""
	const T_ := ["a garden", "a garage", "a sea view", "a bath, not a shower"]; const S_ := ["GARDEN", "GARAGE", "SEA VIEW", "BATH"]
	func view() -> void: look(Vector3(0, 1.62, 2.10), Vector3(0, .24, -.10), 3.2, 1.96)
	func build() -> void:
		top(Color("e8dcc8"), 4.2, 2.0)
		wall(Color("3f7f8a"), -2.0, 3.6)
		var m := MK.new()
		m.box(Vector3(0, .006, -.10), Vector3(3.3, .012, 1.0), Color("7ab05a"))
		m.box(Vector3(0, .014, .22), Vector3(3.3, .008, .20), Color("6a7078"))
		for i in 11:
			m.box(Vector3(-1.5 + i * .3, .019, .22), Vector3(.12, .003, .014), Color("f4f6f8"))
		put(m)
		key_ = Node3D.new()
		key_.position = Vector3(0, .05, .74)
		vp.add_child(key_)
		var k := MK.new()
		k.cyl(Vector3(-.09, 0, 0), Vector3(-.09, .016, 0), .055, .055, 22, Color("d8b04a"))
		k.box(Vector3(.05, .008, 0), Vector3(.20, .016, .026), Color("d8b04a"))
		k.box(Vector3(.12, .008, .026), Vector3(.022, .016, .04), Color("d8b04a"))
		k.box(Vector3(.08, .008, .022), Vector3(.022, .016, .03), Color("d8b04a"))
		k.box(Vector3(-.22, .004, .03), Vector3(.16, .010, .09), Color("c8443c"))
		put(k, Vector3.ZERO, .004, key_)
	func start() -> void:
		need = 8 + level
		total = need
		for i in 5:
			var h := {beds = R.randi_range(1, 5), price = R.randi_range(9, 46) * 10, has = []}
			for z in 4:
				if R.randf() < .45:
					h.has.append(z)
			while hs.any(func(q): return q.beds == h.beds and q.has == h.has):
				h.beds = h.beds % 5 + 1
			h.price = h.beds * 55 + h.has.size() * 28 + R.randi_range(0, 5) * 10 + 40
			hs.append(h)
			var n := Node3D.new()
			n.position = Vector3(-1.28 + i * .64, .012, -.14)
			vp.add_child(n)
			h.n = n
			var c := Color(["e8c8a0", "c87a5a", "f0ece0", "a8c4d0", "d8a8b0"][i])
			var w_: float = .20 + h.beds * .035
			var ht: float = .16 + (h.beds + 1) / 2 * .05
			var m := MK.new()
			m.box(Vector3(0, ht * .5, 0), Vector3(w_, ht, .26), c)
			for s in 7:
				var u := s / 7.0
				m.box(Vector3(0, ht + .012 + s * .016, 0), Vector3(w_ + .05, .018, .32 * (1.0 - u)), Color("8a4a3a").darkened(s % 2 * .06))
			m.box(Vector3(w_ * .25, ht + .10, -.04), Vector3(.035, .12, .035), Color("a8604a"))
			m.box(Vector3(0, .05, .132), Vector3(.05, .10, .008), Color(["2f6fa8", "c8443c", "2f6a4a", "e8b83c", "3a3050"][i]))
			for e: float in [-1.0, 1.0]:
				for fl in 2:
					if ht > .24 or fl == 0:
						m.box(Vector3(e * w_ * .32, .075 + fl * .11, .131), Vector3(.05, .055, .006), Color("fbf8ee"))
						m.box(Vector3(e * w_ * .32, .075 + fl * .11, .134), Vector3(.038, .043, .006), Color("7fb8d8"))
			if 0 in h.has:
				for z in 5:
					m.ball(Vector3(-w_ * .5 + z * w_ * .25, .025, -.24), Vector3(.030, .030, .030), Color("3f8a4a") if z % 2 else Color("e86a8a"))
				m.box(Vector3(0, .025, -.31), Vector3(w_ + .1, .05, .01), Color("b8905a"))
			if 1 in h.has:
				m.box(Vector3(w_ * .5 + .07, .05, .03), Vector3(.12, .10, .18), c.darkened(.08))
				m.box(Vector3(w_ * .5 + .07, .045, .122), Vector3(.10, .08, .006), Color("dfe6ec"))
			if 2 in h.has:
				m.box(Vector3(0, .012, -.40), Vector3(.56, .006, .14), Color("3f9fc8"))
			put(m, Vector3.ZERO, .004, n); var ca := sheet(.58, .40, Color("fdf9ec"), Vector3(0, .01, .50), n); write("%d BED%s" % [h.beds, "" if h.beds == 1 else "S"], ca, Vector3(0, 0, -.13), .070, Color("23406a")); write("£%d,000" % h.price, ca, Vector3(0, 0, -.045), .062, Color("c8443c")); fit(write(", ".join(h.has.map(func(z): return S_[z])) if not h.has.is_empty() else "WALLS, A ROOF", ca, Vector3(0, 0, .06), .046, Color("2a2230"), .54), 2.0)
		_next()
	func _ok(h: Dictionary) -> bool: return h.beds >= ask.beds and h.price <= ask.top and ask.has.all(func(z): return z in h.has)
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		for tr in 60: # somebody only one or two of these houses would do for
			var h: Dictionary = hs.pick_random()
			ask = {beds = maxi(1, h.beds - R.randi() % 2), top = h.price + R.randi_range(0, 3) * 10, has = []}
			if not h.has.is_empty():
				ask.has = [h.has.pick_random()]
				if h.has.size() > 1 and R.randf() < .5:
					var z: int = h.has.pick_random()
					if not z in ask.has:
						ask.has.append(z)
			if hs.filter(_ok).size() == 1:
				break
		say = "\"%s bedroom%s%s. %s\"" % [["", "One", "Two", "Three", "Four", "Five"][ask.beds], "" if ask.beds == 1 else "s", "".join(ask.has.map(func(z): return ", " + T_[z])), "Nothing over £%d,000" % ask.top]
		if guest:
			guest.queue_free()
		guest = who(Look.fresh(R).duplicate(true), Vector3(0, -.92, -1.35), "idle", PI); guest.talk(2.2); key_.position = Vector3(0, .05, .74); held_ = false
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		if at(key_.position).distance_to(p) < 130.0:
			held_ = true
			Au.play("keys" if Au.has("keys") else "clink", 1.2, -4)
		else:
			for h in hs:
				if at(h.n.position).distance_to(p) < 90.0 or at(h.n.position + Vector3(0, 0, .5)).distance_to(p) < 90.0:
					_give(h)
					return
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if held_:
			var g := ray(p, .2)
			key_.position = key_.position.lerp(Vector3(g.x, .22, g.z), .6)
	func lift(p: Vector2, _i: int) -> void:
		if not held_:
			return
		held_ = false
		for h in hs:
			if absf(at(h.n.position).x - p.x) < 105.0 and p.y < at(Vector3(0, 0, .62)).y + 30.0:
				_give(h)
				return
		create_tween().tween_property(key_, "position", Vector3(0, .05, .74), .15)
	func _give(h: Dictionary) -> void:
		busy_ = 1.1; create_tween().tween_property(key_, "position", h.n.position + Vector3(0, .05, .22), .12)
		if _ok(h):
			yes_(["SOLD", "THEY LOVE IT", "OFFER IN BY TEA"].pick_random())
			guest.express("joy")
			Au.play("coin")
		else:
			no_("NOT ENOUGH BEDROOMS" if h.beds < ask.beds else ("TOO DEAR" if h.price > ask.top else "WHERE'S THE %s?" % S_[ask.has.filter(func(z): return not z in h.has)[0]]))
			guest.express("sad")
			busy_ = 1.5
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func draw_(_c: Control) -> void:
		if n_ > 0:
			say_bar(say, at(Vector3(0, .0, -.62)).y - 44.0)
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0:
			for h in hs:
				if _ok(h):
					_give(h)
					return

## ------------------------------------------------------------ three sold down the road, and this one
class Value extends Job:
	var n_ := 0; var need := 5; var fair := 0.0; var guess := 200.0; var root: Node3D; var board: Node3D; var knob: Node3D; var lab: Label3D; var busy_ := 0.0; var on_ := false; const LO := 80.0; const HI := 560.0
	func view() -> void: look(Vector3(0, 1.72, 1.40), Vector3(0, .03, .08), 2.75, 1.50)
	func build() -> void:
		top(Color("8a5a3a"), 4.2, 2.0)
		wall(Color("c8b8a0"), -1.7, 3.0)
		var m := MK.new()
		m.box(Vector3(0, .02, .62), Vector3(2.3, .03, .07), Color("3a3f4a"))
		for i in 25:
			m.box(Vector3(-1.1 + i * 2.2 / 24.0, .037, .62), Vector3(.006, .004, .05 if i % 5 else .09), CREAM)
		put(m)
		knob = Node3D.new()
		knob.position = Vector3(0, .03, .62)
		vp.add_child(knob)
		var k := MK.new()
		k.cyl(Vector3.ZERO, Vector3(0, .05, 0), .085, .075, 26, Color("c8443c"))
		k.cyl(Vector3(0, .05, 0), Vector3(0, .056, 0), .055, .055, 26, CREAM)
		put(k, Vector3.ZERO, .005, knob)
		lab = words("", Vector3(0, .12, .44), .13, Color("fff3c8"), Vector3(-.7, 0, 0))
	func extra() -> void: b("go", "THAT'S THE PRICE", 0, _done, UI.ACID, 320.0)
	func start() -> void: need = 5; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if root:
			root.queue_free()
		root = Node3D.new()
		vp.add_child(root)
		var rate := R.randf_range(2.1, 3.6)
		var st: String = ["SPA ROAD", "HIGH WEST ST", "ABBOTSBURY RD", "WYKE RD", "CASTLE HILL"][n_ % 5]
		for i in 3:
			var sq := R.randi_range(45, 125)
			var sold := roundi(sq * rate * R.randf_range(.97, 1.03))
			_sold("%d %s" % [R.randi_range(2, 90), st], sq, "SOLD £%d,000" % sold, "last month", Vector3(-1.02 + i * .64, .004, -.28), Color("f4ecd8"), 1.18)
		var sz := R.randi_range(45, 125); var ex: Array = [["As it stands", 0], ["New roof, adds £15,000", 15], ["Damp, knock off £20,000", -20], ["Garage, adds £10,000", 10], ["No kitchen, knock off £25,000", -25]].pick_random(); fair = sz * rate + ex[1]; _sold("THIS ONE", sz, "£ ?", ex[0], Vector3(.98, .006, -.26), Color("fff6b0"), 1.38); guess = 300.0; _show()
	func _sold(a: String, sq: int, c: String, e: String, p: Vector3, col: Color, k := 1.0) -> void:
		var n := sheet(.52 * k, .58 * k, col, Vector3(p.x, p.y, -1.6), root); create_tween().tween_property(n, "position:z", p.z, .25); n.rotation.y = R.randf_range(-.03, .03); fit(write(a, n, Vector3(0, 0, -.235 * k), .048 * k, Color("23406a")), .46 * k); fit(write("%d sq metres" % sq, n, Vector3(0, 0, .085 * k), .050 * k, Color("2a2230")), .46 * k); fit(write(c, n, Vector3(0, 0, .155 * k), .056 * k, Color("c8443c")), .46 * k); fit(write(e, n, Vector3(0, 0, .225 * k), .036 * k, Color("5a6070")), .48 * k)
		var m := MK.new()
		var w_ := (.10 + sq * .0016) * k
		m.box(Vector3(0, .003, -.06 * k), Vector3(.44 * k, .003, .20 * k), Color("a8d4ea"))
		m.box(Vector3(0, .006, -.01 * k), Vector3(w_, .004, .10 * k), Color("e0a07a"))
		for i in 6:
			m.box(Vector3(0, .006, (-.065 - i * .009) * k), Vector3((w_ + .03) * (1.0 - i / 7.0), .004, .010 * k), Color("8a4a3a"))
		m.box(Vector3(0, .009, .015 * k), Vector3(.028 * k, .003, .05 * k), Color("2f6fa8"))
		for z: float in [-1.0, 1.0]:
			m.box(Vector3(z * w_ * .32, .009, -.01 * k), Vector3(.032 * k, .003, .034 * k), Color("fbf8ee"))
		put(m, Vector3.ZERO, .001, n)
	func _show() -> void: knob.position.x = lerpf(-1.1, 1.1, (guess - LO) / (HI - LO)); lab.text = "£%d,000" % int(guess); lab.position.x = knob.position.x
	func _slide(p: Vector2) -> void:
		var v := snappedf(lerpf(LO, HI, clampf((ray(p, .05).x + 1.1) / 2.2, 0.0, 1.0)), 5.0)
		if v != guess:
			guess = v
			Au.play("tick", .8 + guess * .001, -10)
			_show()
	func tap(p: Vector2, _i: int) -> void:
		on_ = busy_ <= 0.0 and absf(at(Vector3(0, .05, .62)).y - p.y) < 110.0
		if on_:
			_slide(p)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if on_:
			_slide(p)
	func _done() -> void:
		if busy_ > 0.0 or n_ < 1:
			return
		ready_ = true; on_ = false; busy_ = 1.5; var e := absf(guess - fair) / fair; var m := 1.0 if e < .05 else (.8 if e < .10 else (.45 if e < .20 else 0.0)); good += m; Au.play("stamp"); pop("SPOT ON" if m == 1.0 else "WORTH £%d,000" % int(roundf(fair / 5.0) * 5.0), size * Vector2(.5, .36), Color("6af0d8") if m >= .8 else Color("ff6a5a"), 52); Au.play("ok" if m >= .8 else "no", 1.0, -3)
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func note_() -> String: return "%d OF %d   BIGGER COSTS MORE. SAME STREET, SAME RATE" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and n_ > 0:
			guess = snappedf(fair, 5.0)
			_show()
			_done()

## ------------------------------------------------------------ red pen
class Marking extends Job:
	var l := []; var cur := []; var right := true; var n_ := 0; var need := 14; var page: Node3D; var busy_ := 0.0; var pl := []; var pile_: Node3D; var run := 0
	func view() -> void: look(Vector3(0, 1.38, .92), Vector3(0, .0, .09), 1.9, 1.24)
	func build() -> void:
		top(Color("b8865a"), 3.6, 1.8)
		wall(Color("4a6a5a"), -1.6)
		prod("apples", Vector3(-1.0, 0, -.40), .14)
		prod("mug", Vector3(1.02, 0, -.42), .12)
		var m := MK.new()
		for i in 16:
			m.box(Vector3(.92 + sin(i * 2.1) * .012, .006 + i * .007, .12), Vector3(.42, .006, .54), [Color("fbf8ee"), Color("e9f0f8")][i % 2])
		put(m, Vector3.ZERO, .002)
		pl = plates(["X", "✓"] if false else ["WRONG", "RIGHT"], [Color("c8443c"), Color("2f9f6a")], Vector3(0, .02, .58), .74, Vector2(.52, .19), true)
	func start() -> void:
		var ks: Array = o.get("subjects", ["academics", "tech", "law", "medicine", "business"])
		for k in ks:
			for q in DB.QUIZ.get(k, []):
				l.append(q)
		l.shuffle(); need = mini(13 + level, l.size()); total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need or l.is_empty():
			finish()
			return
		cur = l.pop_front()
		right = R.randf() < .5
		page = sheet(.92, .66, Color("fbf8ee"), Vector3(1.5, .012, .08))
		var m := MK.new()
		for i in 7:
			m.box(Vector3(0, .0025, -.17 + i * .075), Vector3(.86, .001, .002), Color("b8d0e8"))
		m.box(Vector3(-.36, .0026, 0), Vector3(.002, .001, .64), Color("f0a0a0"))
		put(m, Vector3.ZERO, .0, page)
		write(["Alfie M.", "Jaydn, 8B", "Priya K.", "Ollie", "Shanice", "Kai (late)", "Beth W.", "Tomasz"].pick_random(), page, Vector3(.28, 0, -.27), .036, Color("6a7080")); write(cur[0], page, Vector3(.03, 0, -.10), .050, Color("23406a"), .76); var a := write(cur[1] if right else cur[2 + R.randi() % (cur.size() - 2)], page, Vector3(.04, 0, .15), .072, Color("2a4fc8")); a.rotation.y = .05; fit(a, .74); page.rotation.y = R.randf_range(-.03, .03); create_tween().tween_property(page, "position:x", 0.0, .18); Au.play("paper", 1.2, -4)
	func _mark(y: bool) -> void:
		if busy_ > 0.0 or page == null:
			return
		busy_ = .55
		press_(pl[1 if y else 0])
		var m := MK.new()
		var c := Color("e8303c")
		if y:
			m.cyl(Vector3(-.07, 0, .01), Vector3(-.02, 0, .07), .009, .009, 6, c)
			m.cyl(Vector3(-.02, 0, .07), Vector3(.10, 0, -.09), .009, .006, 6, c)
		else:
			m.cyl(Vector3(-.07, 0, -.07), Vector3(.07, 0, .07), .009, .008, 6, c)
			m.cyl(Vector3(.07, 0, -.07), Vector3(-.07, 0, .07), .009, .008, 6, c)
		put(m, Vector3(.34, .006, .15), .0, page); Au.play("scratch" if Au.has("scratch") else "paper", 1.3, -4)
		if y == right:
			run += 1
			yes_("" if run < 3 else "%d IN A ROW" % run)
		else:
			run = 0
			no_("IT'S " + str(cur[1]).to_upper() if y else "THAT WAS RIGHT")
			busy_ = 1.3
		var p := page; page = null; var tw := create_tween(); tw.tween_interval(busy_ - .25); tw.tween_property(p, "position", Vector3(-1.9, .02, .1), .2); tw.tween_callback(p.queue_free)
	func tap(p: Vector2, _i: int) -> void:
		var i := which(pl, p, 130.0)
		if i >= 0:
			_mark(i == 1)
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and page:
			poke(pl[1 if right else 0].position)

## ------------------------------------------------------------ exactly what they're owed
class Payout extends Job:
	const CH := [[5, "c8303c"], [25, "2f8f5a"], [100, "23262e"]]
	const B_ := [["BLACKJACK", 1.5, "THREE TO TWO"], ["BEATS THE DEALER", 1.0, "EVENS"], ["RED, AND IT'S RED", 1.0, "EVENS"], ["SECOND DOZEN", 2.0, "TWO TO ONE"], ["A CORNER", 8.0, "EIGHT TO ONE"], ["A STREET", 11.0, "ELEVEN TO ONE"], ["A SPLIT", 17.0, "SEVENTEEN TO ONE"], ["INSURANCE", 2.0, "TWO TO ONE"]]
	var n_ := 0; var need := 8; var bet := 0; var owe := 0; var put_ := 0; var cur := []; var piles := {}; var guest: Human; var busy_ := 0.0; var tray := []; var hist := []
	func view() -> void: look(Vector3(0, 1.20, 1.45), Vector3(0, .29, -.12), 2.3, 1.64)
	func build() -> void:
		wall(Color("3a1a34"), -2.2, 3.4, Color("5a2a3c"))
		top(Color("1f6f4f"), 3.4, 1.5, 0.0, Color("5a3420"))
		var m := MK.new()
		m.box(Vector3(0, .006, .50), Vector3(1.0, .03, .28), Color("3a2418"))
		for i in 40:
			var a := PI * i / 40.0
			m.box(Vector3(cos(a) * .96, .002, -.48 + sin(a) * .62), Vector3(.035, .002, .008), Color("e8d08a"))
		put(m, Vector3.ZERO, .003)
		for z: float in [-1.0, 1.0]:
			var r := TorusMesh.new()
			r.inner_radius = .115
			r.outer_radius = .128
			r.rings = 30
			r.ring_segments = 4
			var q := MeshInstance3D.new()
			q.mesh = r
			q.material_override = Cab.flat(Color("e8d08a"))
			q.position = Vector3(z * .34, .001, -.02)
			q.scale.y = .1
			vp.add_child(q)
		write("THEIR BET", self_(), Vector3(-.34, 0, .15), .040, Color("e8d08a"))
		write("YOU PAY", self_(), Vector3(.34, 0, .15), .040, Color("e8d08a"))
		for i in 3:
			_pile("t%d" % i, CH[i][0] * 6, Vector3(-.32 + i * .32, .024, .50), i)
			tray.append(Vector3(-.32 + i * .32, .10, .50))
	func self_() -> Node3D: var n := Node3D.new(); vp.add_child(n); return n
	func _pile(k: String, v: int, p: Vector3, only := -1) -> void:
		if piles.has(k):
			piles[k].queue_free()
			piles.erase(k)
		if v <= 0:
			return
		var l := []
		for i in range(2, -1, -1):
			while v >= CH[i][0] and (only < 0 or i == only) and l.size() < 40:
				l.append(i)
				v -= CH[i][0]
		var n := Node3D.new()
		n.position = p
		vp.add_child(n)
		piles[k] = n
		var m := MK.new()
		for i in l.size():
			var col := i / 8
			var q := Vector3((col % 3) * .125 - (minf(ceili(l.size() / 8.0), 3) - 1) * .0625, (i % 8) * .0165, (col / 3) * -.125)
			var c := Color(CH[l[i]][1])
			m.cyl(q, q + Vector3(0, .0152, 0), .056, .056, 22, c)
			for z in 6:
				var a := z * TAU / 6.0 + i
				m.box(q + Vector3(cos(a) * .0545, .0076, sin(a) * .0545), Vector3(.012, .0145, .012), CREAM)
			if i % 8 == 7 or i == l.size() - 1:
				m.cyl(q + Vector3(0, .0153, 0), q + Vector3(0, .016, 0), .038, .038, 20, CREAM)
				var w_ := words(str(CH[l[i]][0]), q + Vector3(0, .019, 0), .042, c, Vector3(-PI * .5, 0, 0), n)
				w_.outline_size = 0
		put(m, Vector3.ZERO, .003, n)
	func extra() -> void: b("go", "PAY", 0, _pay, UI.ACID, 170.0); b("back", "BACK", 1, _undo, UI.PAPER, 170.0)
	func start() -> void: need = 8; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		cur = B_[R.randi() % (4 if level < 1 else B_.size())]
		bet = [10, 20, 30, 50, 70, 100, 15, 25].pick_random() if cur[1] != 1.5 else [10, 20, 30, 50, 70, 90].pick_random()
		if cur[1] > 4.0:
			bet = [5, 10, 15, 20].pick_random()
		owe = int(bet * cur[1])
		put_ = 0
		hist.clear()
		_pile("bet", bet, Vector3(-.34, .002, -.02))
		_pile("pay", 0, Vector3.ZERO)
		if guest:
			guest.queue_free()
		guest = who(Look.fresh(R).duplicate(true), Vector3(-.34, -.86, -1.0), "idle", PI); guest.express("joy"); Au.play("chips")
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		for i in 3:
			if at(tray[i]).distance_to(p) < 105.0:
				put_ += CH[i][0]
				hist.append(CH[i][0])
				_pile("pay", put_, Vector3(.34, .002, -.02))
				Au.play("chip", 1.0 + i * .1, 0)
				return
	func _undo() -> void:
		if not hist.is_empty() and busy_ <= 0.0:
			put_ -= hist.pop_back()
			_pile("pay", put_, Vector3(.34, .002, -.02))
			Au.play("chip", .8, -4)
	func _pay() -> void:
		if busy_ > 0.0 or n_ < 1:
			return
		ready_ = true
		busy_ = 1.0
		if put_ == owe:
			yes_(["CORRECT", "SMOOTH", "THANK YOU, SIR"].pick_random())
			Au.play("chips")
			if piles.has("pay"):
				create_tween().tween_property(piles.pay, "position", Vector3(-.2, .002, -.5), .3)
		else:
			no_("IT WAS %s. %s" % [G.gbp(owe), "TIGHT" if put_ < owe else "THAT'S COMING OUT OF YOUR WAGES"])
			busy_ = 1.7
			guest.express("angry" if put_ < owe else "smug")
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func draw_(_c: Control) -> void:
		if n_ > 0:
			slab("%s: %s" % [cur[0], cur[2]], Vector2(size.x * .5 - UI.F_TITLE.get_string_size("%s: %s" % [cur[0], cur[2]], HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x * .5, at(Vector3(0, .0, -.40)).y), 34)
			slab("%s ON IT" % G.gbp(bet), at(Vector3(-.34, .0, .22)) - Vector2(56, -10), 24)
			slab(G.gbp(put_), at(Vector3(.34, .0, .22)) - Vector2(30, -10), 24, CREAM)
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0 or n_ < 1:
			return
		var v := owe - put_
		if v <= 0:
			_pay()
			return
		for i in range(2, -1, -1):
			if v >= CH[i][0]:
				tap(at(tray[i]), 0)
				return

## ------------------------------------------------------------ no more bets, sir
class Eyes extends Job:
	var ppl := []; var ph := 0; var pt := 0.0; var n_ := 0; var need := 7; var cheat := -1; var moved := false; var when_ := 0.0; var fid := 0.0; var busy_ := 0.0; var bell := 0.0
	func view() -> void: look(Vector3(0, 1.72, 2.05), Vector3(0, 1.16, -.42), 3.1, 1.95)
	func build() -> void:
		ground(Color("5a1f34"), 0.0, Vector2(9, 9))
		wall(Color("3a1a34"), -2.4, 4.4, Color("6a2a3c"))
		var m := MK.new()
		m.box(Vector3(0, .76, .18), Vector3(2.9, .06, 1.25), Color("1f6f4f"))
		m.box(Vector3(0, .74, .18), Vector3(3.04, .08, 1.39), Color("5a3420"))
		m.box(Vector3(0, .36, .18), Vector3(2.3, .72, .8), Color("3a2018"))
		for i in 4:
			for z in 12:
				var a := z * TAU / 12.0
				m.box(Vector3(-1.05 + i * .70 + cos(a) * .13, .792, .02 + sin(a) * .13), Vector3(.03, .002, .010), Color("e8d08a"))
		put(m, Vector3.ZERO, .004)
		for i in 3:
			bit("slotm", Vector3(-1.5 + i * 1.5, 0, -2.1))
		for i in 4:
			var h := who(Look.fresh(R).duplicate(true), Vector3(-1.05 + i * .70, 0, -.72), "idle", PI)
			ppl.append({h = h, v = 0, n = null, x = -1.05 + i * .70, arm = 0.0, aim = 0.0})
	func start() -> void: need = 7 + level / 2; total = need; _round()
	func _round() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		ph = 0
		pt = 0.0
		moved = false
		cheat = R.randi() % 4 if R.randf() < .82 else -1
		when_ = R.randf_range(1.0, 2.6)
		for i in 4:
			ppl[i].v = 0
			_stack(i)
	func _stack(i: int) -> void:
		var q: Dictionary = ppl[i]
		if q.n:
			q.n.queue_free()
			q.n = null
		if q.v <= 0:
			return
		var n := Node3D.new()
		n.position = Vector3(q.x, .792, .02)
		vp.add_child(n)
		q.n = n
		var m := MK.new()
		for z in q.v:
			var c: Color = [Color("c8303c"), Color("2f8f5a"), Color("2f5fc8"), Color("e8a83c")][i]
			m.cyl(Vector3(0, z * .020, 0), Vector3(0, z * .020 + .018, 0), .062, .062, 20, c)
			for k in 5:
				var a: float = k * TAU / 5.0 + z
				m.box(Vector3(cos(a) * .060, z * .020 + .009, sin(a) * .060), Vector3(.013, .017, .013), CREAM)
		put(m, Vector3.ZERO, .003, n)
	func late(_d: float) -> void:
		for q in ppl:
			if q.arm > .01 and is_instance_valid(q.h):
				var k := smoothstep(0.0, 1.0, q.arm)
				Job.reach(q.h, false, Vector3(q.x + .05, lerpf(.95, .86 + q.v * .02, k), lerpf(-.50, -.03, k)), Vector3(0, -.3, -.5))
	func tick(d: float) -> void:
		for q in ppl:
			q.arm = move_toward(q.arm, q.aim, d * 4.5)
			if q.arm >= 1.0:
				q.aim = 0.0
			if q.arm > .01:
				pass
		if not ready_ or ended:
			return
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0:
				_round()
			return
		pt += d; bell = maxf(0.0, bell - d)
		if ph == 0:
			if int(pt / .28) != int((pt - d) / .28):
				var i := R.randi() % 4
				var q: Dictionary = ppl[i]
				if q.aim == 0.0 and q.v < 6:
					q.aim = 1.0
					q.v += 1 + R.randi() % 2
					_stack(i)
					Au.play("chip", R.randf_range(.9, 1.2), -4)
			if pt > 2.2:
				for i in 4:
					if ppl[i].v == 0:
						ppl[i].v = 2
						_stack(i)
				ph = 1; pt = 0.0; bell = 1.0; fid = .4; Au.play("ding", .9, 0)
		elif ph == 1:
			fid -= d
			if fid <= 0.0:
				fid = R.randf_range(.5, .9)
				var q: Dictionary = ppl[R.randi() % 4]
				if q.h != ppl[maxi(cheat, 0)].h or cheat < 0 or moved:
					q.h.play(["use", "talk", "scratch", "drink"].filter(func(z): return q.h.ap.has_animation(z)).pick_random(), 1.0, true)
					q.h.express(["rest", "smug", "joy"].pick_random())
			if not moved and cheat >= 0 and pt > when_:
				moved = true
				ppl[cheat].aim = 1.0
				ppl[cheat].v += 2 if level < 3 else 1
				var c := cheat
				get_tree().create_timer(.2).timeout.connect(func(): if not gone: _stack(c))
			if pt > 5.4:
				busy_ = 1.1
				if cheat < 0:
					yes_("ALL STRAIGHT")
				else:
					no_("SEAT %d TOPPED UP" % (cheat + 1), at(Vector3(ppl[cheat].x, 1.85, -.7)))
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		for i in 4:
			var a := at(Vector3(ppl[i].x, 1.35, -.72))
			if absf(a.x - p.x) > 90.0 or p.y < a.y - 190.0:
				continue
			if ph == 0:
				pop("BETS ARE STILL OPEN", p, CREAM, 30)
				return
			busy_ = 1.3
			var q: Dictionary = ppl[i]
			if i == cheat and moved:
				yes_("GOT HIM" if false else "I SAW THAT", at(Vector3(q.x, 1.9, -.7)))
				q.h.express("sad")
			else:
				no_("IT WASN'T THEM", at(Vector3(q.x, 1.9, -.7)), .3)
				q.h.express("angry")
			return
	func draw_(_c: Control) -> void:
		if bell > 0.0:
			tx("NO MORE BETS", size * Vector2(.5, .34), 70, Color(GOLD, minf(1.0, bell * 2.0)), true)
	func note_() -> String: return "%s   ROUND %d OF %d" % ["PLACE YOUR BETS" if ph == 0 else "HANDS OFF. WATCH", mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and ph == 1 and moved:
			poke(Vector3(ppl[cheat].x, 1.35, -.72))

## ------------------------------------------------------------ every mark takes one off ten
class Grade extends Job:
	var n_ := 0; var need := 5; var card: Node3D; var flaws := []; var found := 0; var pl := []; var busy_ := 0.0; var lens := Vector2(-999, 0); var glass: Node3D; const K := 9.0
	func view() -> void: look(Vector3(0, 1.42, .58), Vector3(0, .0, .10), 1.9, 1.28)
	func build() -> void:
		top(Color("3a4a5a"), 3.6, 1.8)
		wall(Color("2a3040"), -1.5)
		var m := MK.new()
		m.box(Vector3(0, .004, -.02), Vector3(.84, .008, .92), Color("23262e"))
		m.cyl(Vector3(-1.0, 0, -.5), Vector3(-1.0, .04, -.5), .13, .13, 24, Color("c8443c"))
		m.cyl(Vector3(-1.0, .04, -.5), Vector3(-.86, .44, -.44), .014, .014, 8, Color("dfe6ec"))
		m.cyl(Vector3(-.86, .44, -.44), Vector3(-.72, .38, -.38), .05, .11, 20, Color("c8443c"))
		put(m, Vector3.ZERO, .005)
		for i in 5:
			var n := _slabbed(Vector3(.98, .012 + i * .022, -.34))
			n.rotation.y = R.randf_range(-.1, .1)
		pl = plates(["10", "9", "8", "7", "6"], [Color("d8a83c"), Color("2f9f8a"), Color("2f7fb0"), Color("6a5ab0"), Color("8a4a6a")], Vector3(0, .02, .60), .29, Vector2(.26, .18), true)
		glass = Node3D.new()
		vp.add_child(glass)
		var g := MK.new()
		g.cyl(Vector3(.10, 0, .10), Vector3(.24, 0, .24), .014, .018, 10, Color("3a2018"))
		for i in 28:
			var a := i * TAU / 28.0
			var b_ := (i + 1) * TAU / 28.0
			g.cyl(Vector3(cos(a), 0, sin(a)) * .12, Vector3(cos(b_), 0, sin(b_)) * .12, .010, .010, 6, Color("d8b04a"))
		put(g, Vector3.ZERO, .003, glass)
		glass.position = Vector3(.66, .03, .18)
	func _slabbed(p: Vector3) -> Node3D: var n := Node3D.new(); n.position = p; vp.add_child(n); var m := MK.new(); m.box(Vector3.ZERO, Vector3(.30, .018, .42), Color("dff0f4")); m.box(Vector3(0, .010, .03), Vector3(.22, .002, .30), Color("c87ae0")); m.box(Vector3(0, .010, -.165), Vector3(.24, .002, .06), Color("c8443c")); put(m, Vector3.ZERO, .003, n); return n
	func start() -> void: need = 5 + level / 2; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		card = Node3D.new()
		card.position = Vector3(-1.9, .012, -.02)
		vp.add_child(card)
		var q := [R.randi() % Cards.ALL.size(), 9.0, false, 0]
		var mine := Cards.mine()
		if not mine.is_empty():
			q = mine[0].duplicate()
			q[0] = R.randi() % Cards.ALL.size()
		var c := Album.model(q); c.basis = (Basis(Vector3.RIGHT, -PI * .5) * Basis(Vector3.UP, PI)).scaled(Vector3.ONE * K); (c.get_child(1) as Node3D).visible = false; c.position = Vector3(0, .004, .40); card.add_child(c); flaws.clear(); found = 0; var n := R.randi_range(0, 4)
		for i in n:
			var k := R.randi() % 4
			var p := Vector3(R.randf_range(-.22, .22), .007, R.randf_range(-.30, .30))
			if k == 1:
				p = Vector3((-1 if R.randf() < .5 else 1) * .262, .007, (-1 if R.randf() < .5 else 1) * .375)
			if flaws.any(func(f): return f.p.distance_to(p) < .16):
				k = 2
				p = Vector3(0, .007, 0)
				for tr in 20:
					p = Vector3(R.randf_range(-.22, .22), .007, R.randf_range(-.30, .30))
					if not flaws.any(func(f): return f.p.distance_to(p) < .16):
						break
			var m := MK.new(); var f_ := 1.0 - level * .08
			match k:
				0:
					var a := R.randf() * PI
					for z in 3:
						m.box(Vector3(z * .008, 0, z * .004), Vector3(.0035, .001, .11 * f_) , Color(1, 1, 1))
					var nn := put(m, p, .0, card)
					nn.rotation.y = a
				1:
					m.box(Vector3.ZERO, Vector3(.040, .002, .040), Color("f4f0e6"))
					m.box(Vector3(signf(p.x) * -.010, .001, signf(p.z) * -.010), Vector3(.030, .002, .006), Color("8a8478"))
					put(m, p, .0, card).rotation.y = PI * .25
				2:
					m.cyl(Vector3.ZERO, Vector3(0, .001, 0), .020 * f_, .020 * f_, 16, Color("6a4a2a"))
					m.cyl(Vector3(.018, 0, .012), Vector3(.018, .001, .012), .008, .008, 10, Color("6a4a2a"))
					put(m, p, .0, card)
				3:
					m.box(Vector3.ZERO, Vector3(.10 * f_, .001, .0045), Color("2a2430"))
					m.box(Vector3(0, 0, .005), Vector3(.10 * f_, .001, .0035), Color("ffffff"))
					put(m, p, .0, card).rotation.y = R.randf() * PI
			flaws.append({p = p, got = false})
		create_tween().tween_property(card, "position:x", 0.0, .25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Au.play("cardflip")
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		var g := which(pl, p, 62.0)
		if g >= 0:
			_say(10 - g)
			return
		lens = p
		for f in flaws:
			if not f.got and at(card.position + f.p).distance_to(p) < 48.0:
				f.got = true
				found += 1
				Au.play("ok", 1.0 + found * .1, -4)
				var r := TorusMesh.new()
				r.inner_radius = .042
				r.outer_radius = .050
				r.rings = 24
				r.ring_segments = 4
				var q := MeshInstance3D.new()
				q.mesh = r
				q.material_override = Cab.flat(Color("e8303c"))
				q.position = f.p + Vector3(0, .003, 0)
				q.scale.y = .2
				card.add_child(q)
				return
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: lens = p
	func lift(_p: Vector2, _i: int) -> void: lens = Vector2(-999, 0)
	func _say(v: int) -> void:
		busy_ = 1.3
		press_(pl[10 - v])
		Au.play("stamp")
		var real := 10 - flaws.size()
		var e := absi(real - v)
		if e == 0:
			yes_("IT'S A %d" % real)
		else:
			good += .35 if e == 1 else 0.0
			no_("IT'S A %d. %d MARK%s" % [real, flaws.size(), "" if flaws.size() == 1 else "S"])
		var c := card; var tw := create_tween(); tw.tween_interval(.9); tw.tween_property(c, "position:x", 2.2, .25); tw.tween_callback(c.queue_free)
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
		var to := Vector3(.66, .03, .18)
		if lens.x > -900.0:
			to = ray(lens, .05)
			to.y = .05
		glass.position = glass.position.lerp(to, 1.0 - exp(-d * 20.0))
	func note_() -> String: return "%d OF %d   FOUND %d. EACH ONE TAKES ONE OFF TEN" % [mini(n_, need), need, found]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0 or card.position.x != 0.0:
			return
		for f in flaws:
			if not f.got:
				poke(card.position + f.p)
				return
		poke(pl[flaws.size()].position)

## ------------------------------------------------------------ fold, in, seal, stamp
class Post extends Job:
	const V := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]; const ACT := ["FOLD", "IN IT GOES", "SEAL IT", "OUT"]
	var n_ := 0; var need := 16; var ph := 0; var ways := []; var from := Vector2.ZERO; var sw := false; var env: Node3D; var pap: Node3D; var flap: Node3D; var half: Node3D; var busy_ := 0.0; var bad := 0; var sack: Node3D; var run := 0
	func view() -> void: look(Vector3(0, 1.20, .96), Vector3(0, .0, .02), 1.85, 1.10)
	func build() -> void:
		top(Color("c89a6a"), 3.6, 1.8)
		wall(Color("5a6a7a"), -1.6)
		var m := MK.new()
		for i in 22:
			m.box(Vector3(-.98 + sin(i * 1.7) * .010, .005 + i * .008, -.14), Vector3(.40, .006, .52), Color("fbf8ee") if i % 2 else Color("e9eef4"))
		for i in 14:
			m.box(Vector3(-.96, .006 + i * .010, .46), Vector3(.46, .008, .24), Color("d8b88a").darkened(i % 2 * .05))
		m.box(Vector3(1.0, .10, .05), Vector3(.56, .20, .72), Color("8a94a8"))
		m.box(Vector3(1.0, .205, .05), Vector3(.50, .004, .66), Color("3a4050"))
		put(m)
		words("SECOND CLASS", Vector3(1.0, .11, .415), .07, CREAM)
	func start() -> void: need = 15 + level * 2; total = need * 4; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		ph = 0
		ways.clear()
		for i in 4:
			ways.append([0, 1, 2, 1][i] if level < 1 and n_ < 4 else R.randi() % 4)
		env = Node3D.new(); env.position = Vector3(.22, .005, -1.3); vp.add_child(env); var m := MK.new(); m.box(Vector3.ZERO, Vector3(.58, .004, .32), Color("d8b88a")); m.box(Vector3(.0, .0025, .02), Vector3(.56, .001, .26), Color("c8a474")); put(m, Vector3.ZERO, .002, env); flap = Node3D.new(); flap.position = Vector3(0, .003, -.16); env.add_child(flap); var f := MK.new(); f.box(Vector3(0, 0, -.06), Vector3(.56, .003, .12), Color("e4c89a")); put(f, Vector3.ZERO, .002, flap)
		pap = Node3D.new()
		pap.position = Vector3(-.42, .006, -1.3)
		vp.add_child(pap)
		var p := MK.new()
		p.box(Vector3(0, 0, .10), Vector3(.44, .003, .20), Color("fbf8ee"))
		for i in 3:
			p.box(Vector3(-.02, .002, .05 + i * .05), Vector3(.34, .001, .008), Color("8a94a8"))
		put(p, Vector3.ZERO, .002, pap)
		half = Node3D.new()
		pap.add_child(half)
		var h := MK.new()
		h.box(Vector3(0, 0, -.10), Vector3(.44, .003, .20), Color("fbf8ee"))
		h.box(Vector3(-.10, .002, -.16), Vector3(.16, .001, .03), Color("c8443c"))
		for i in 2:
			h.box(Vector3(-.02, .002, -.10 + i * .05), Vector3(.34, .001, .008), Color("8a94a8"))
		put(h, Vector3.ZERO, .002, half)
		create_tween().tween_property(env, "position:z", .02, .10); create_tween().tween_property(pap, "position:z", .02, .10)
	func _do(k: int) -> void:
		if busy_ > 0.0 or ph > 3 or n_ < 1:
			return
		if k != ways[ph]:
			run = 0
			no_("CREASED IT", Vector2.INF, 1.0)
			busy_ = .25
			return
		good += 1.0
		run += 1
		if run % 12 == 0:
			pop("%d SWIPES CLEAN" % run, size * Vector2(.5, .26), GOLD)
		match ph:
			0:
				create_tween().tween_property(half, "rotation:x", -3.05, .10)
				Au.play("paper", 1.4, -3)
			1:
				create_tween().tween_property(pap, "position", Vector3(.22, .008, -.09), .10)
				create_tween().tween_property(pap, "scale", Vector3(.95, 1, .7), .10)
				Au.play("whoosh", 1.7, -12)
			2:
				create_tween().tween_property(flap, "rotation:x", -3.10, .09)
				Au.play("paper", .9, -3)
				pap.visible = false
				var m := MK.new()
				m.box(Vector3(.21, .009, -.04), Vector3(.075, .002, .09), Color("c8303c"))
				m.box(Vector3(.21, .0105, -.04), Vector3(.055, .001, .07), Color("e86a5a"))
				put(m, Vector3.ZERO, .0, env)
			3:
				var e := env
				var q := pap
				var tw := create_tween()
				tw.tween_property(e, "position", Vector3(1.0, .22, .05), .12)
				tw.tween_callback(e.queue_free)
				q.queue_free()
				Au.play("stamp", 1.3, -4)
				busy_ = .10
		ph += 1
	func tap(p: Vector2, _i: int) -> void: from = p; sw = false
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if not sw and p.distance_to(from) > 42.0:
			sw = true
			var v := p - from
			_do((1 if v.x > 0 else 3) if absf(v.x) > absf(v.y) else (2 if v.y > 0 else 0))
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and ph > 3 and not ended:
				_next()
	func draw_(_c: Control) -> void:
		if n_ < 1 or ph > 3:
			return
		for i in range(ph, 4):
			var on_ := i == ph
			var c := Vector2(size.x * .5 + (i - ph) * 130.0 - 60.0, size.y * .82)
			var z := 54.0 + 5.0 * sin(t * 9.0) if on_ else 34.0
			var v: Vector2 = V[ways[i]]
			var n := Vector2(-v.y, v.x)
			hud.draw_circle(c, z + 4, UI.INK)
			hud.draw_circle(c, z, UI.ACID if on_ else Color(CREAM, .6))
			var k := z / 40.0
			hud.draw_colored_polygon(PackedVector2Array([c + v * 26 * k, c - v * 2 * k + n * 22 * k, c - v * 2 * k + n * 9 * k, c - v * 24 * k + n * 9 * k, c - v * 24 * k - n * 9 * k, c - v * 2 * k - n * 9 * k, c - v * 2 * k - n * 22 * k]), UI.INK)
	func note_() -> String: return "%d OF %d   %s" % [mini(n_, need), need, ACT[mini(ph, 3)]]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and ph < 4 and n_ > 0:
			_do(ways[ph])

## ------------------------------------------------------------ what's he waving about?
class Score extends Job:
	const S := [["FOUR", 1], ["SIX", 1], ["OUT", 1], ["WIDE", 1], ["NO BALL", 1], ["BYES", 1]]
	var ump: Human; var pl := []; var cur := -1; var n_ := 0; var need := 14; var pt := 0.0; var busy_ := 0.0; var bd_: Label3D; var runs := 0; var wk := 0; var hl := Vector3.ZERO; var hr := Vector3.ZERO; var bat: Human
	func view() -> void: look(Vector3(0, 1.5, 3.1), Vector3(0, 1.14, 0), 3.7, 2.2)
	func build() -> void:
		ground(Color("6aa84a"), 0.0, Vector2(24, 24), -6.0)
		wall(Color("9fd0ec"), -14.0, 14.0)
		var m := MK.new()
		m.box(Vector3(0, .004, -2), Vector3(1.7, .008, 9), Color("c8b47a"))
		for i in 14:
			m.ball(Vector3(-9.0 + i * 1.4, 1.0, -12.5), Vector3(1.0, 1.3 + .3 * sin(i * 2.0), .8), Color("3f7f3f").darkened(.05 * (i % 3)))
		m.box(Vector3(3.4, 1.0, -9.5), Vector3(3.2, 2.0, 1.2), Color("fbf8ee"))
		m.box(Vector3(3.4, 2.2, -9.4), Vector3(3.6, .5, 1.6), Color("3f7f6a"))
		for i in 3:
			m.cyl(Vector3(-.12 + i * .12, 0, -.55), Vector3(-.12 + i * .12, .72, -.55), .018, .018, 8, Color("e4c88a"))
			put(m, Vector3.ZERO, .008)
		var b_ := MK.new(); b_.box(Vector3(-1.75, 1.5, -1.6), Vector3(1.3, .9, .08), Color("1f3a2f")); b_.box(Vector3(-2.3, .5, -1.65), Vector3(.06, 1.2, .06), Color("8a5a34")); b_.box(Vector3(-1.2, .5, -1.65), Vector3(.06, 1.2, .06), Color("8a5a34")); put(b_, Vector3.ZERO, .006); bd_ = words("0 for 0", Vector3(-1.75, 1.5, -1.54), .26, CREAM)
		var l := Look.fresh(R).duplicate(true); l.sex = 0; l.hat = 0; ump = who(l, Vector3.ZERO, "idle", PI); var ct := MK.new(); ct.cyl(Vector3.ZERO, Vector3(0, .02, 0), .20, .20, 26, CREAM); ct.cyl(Vector3(0, .02, 0), Vector3(0, .11, 0), .105, .095, 22, CREAM); ct.cyl(Vector3(0, .02, 0), Vector3(0, .045, 0), .107, .106, 22, Color("23406a")); var hd := ump.skel.global_transform * ump.skel.get_bone_global_pose(4).origin; put(ct, Vector3(0, hd.y + .20, .01), .005)
		pl = plates(S.map(func(q): return q[0]), [Color("2f7fb0"), Color("2f9f6a"), Color("c8443c"), Color("8a5ab0"), Color("d88a3c"), Color("5a6a7a")], Vector3(0, .40, 1.05), .44, Vector2(.41, .17)); hl = Vector3(-.3, .9, .1); hr = Vector3(.3, .9, .1)
	func start() -> void: need = 14 + level * 2; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		var was := cur
		while cur == was:
			cur = R.randi() % 6
		pt = 0.0; Au.play("bat" if Au.has("bat") else "wood", 1.1, -5)
	func _hands() -> Array: ## where his hands go, on the screen's left and right
		if busy_ > .3 or cur < 0 or not ready_:
			return [Vector3(-.28, .88, .12), Vector3(.28, .88, .12)]
		match cur:
			0:
				return [Vector3(-.28, .88, .12), Vector3(.05 + sin(t * 7.0) * .42, 1.28, .46)] # waved across his chest
			1:
				return [Vector3(-.26, 2.15, .05), Vector3(.26, 2.15, .05)] # both straight up
			2:
				return [Vector3(-.28, .88, .12), Vector3(.14, 1.78, .32)] # one finger, slowly
			3:
				return [Vector3(-.85, 1.46, .05), Vector3(.85, 1.46, .05)] # both out wide
			4:
				return [Vector3(-.28, .88, .12), Vector3(.85, 1.46, .05)] # one out
		return [Vector3(-.28, .88, .12), Vector3(.30, 2.15, .05)] # one open hand, up
	func late(_d: float) -> void:
		if not is_instance_valid(ump):
			return
		Job.reach(ump, ump.global_basis.x.x < 0, hl, Vector3(0, -.5, -.3)); Job.reach(ump, ump.global_basis.x.x > 0, hr, Vector3(0, -.5, -.3))
	func tick(d: float) -> void:
		pt += d; var h := _hands(); var k := 1.0 - exp(-d * 10.0); hl = hl.lerp(h[0], k); hr = hr.lerp(h[1], k)
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
	func _pick(i: int) -> void:
		if busy_ > 0.0 or cur < 0:
			return
		press_(pl[i])
		busy_ = .65
		if i == cur:
			yes_("" if pt > 1.2 else "QUICK")
			match i:
				0:
					runs += 4
				1:
					runs += 6
				2:
					wk += 1
				_:
					runs += 1
			bd_.text = "%d for %d" % [runs, wk]
		else:
			no_("THAT'S " + S[cur][0])
			busy_ = 1.3
	func tap(p: Vector2, _i: int) -> void:
		var i := which(pl, p, 90.0)
		if i >= 0:
			_pick(i)
	func draw_(_c: Control) -> void:
		if n_ < 4 and cur >= 0 and busy_ <= 0.0:
			tx(["WAVED ACROSS: FOUR", "BOTH UP: SIX", "ONE FINGER: OUT", "BOTH OUT: WIDE", "ONE OUT: NO BALL", "ONE HAND UP: BYES"][cur], size * Vector2(.5, .22), 34, CREAM, true)
	func note_() -> String: return "BALL %d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and cur >= 0:
			_pick(cur)
