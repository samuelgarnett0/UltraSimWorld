class_name Places
extends RefCounted
## The larger set pieces laid out by hand: the railway station, the car dealer's forecourt, the DIY store's car park, walls with something painted on them.
var B: Backs
var T: Town
const PLAT := "c2b8a8"

func lay(b: Backs) -> void: ## before the yards are filled in, so they keep clear
	B = b; T = b.T; B.r.seed = 7171; railway(T.lots[Vector2i(2, 1)]); dealer(T.lots[Vector2i(0, 1)]); diy(T.lots[Vector2i(1, 2)]); fuel(T.lots[Vector2i(1, 2)]); hospital(T.lots[Vector2i(0, 3)]); college(T.lots[Vector2i(2, 2)]); way_in(Town.MOUTHS[6], Vector3.BACK, 18.6, "P")
func finish() -> void: B.r.seed = 8118; walls(); stops()
func u(nm: String, p: Vector3, f := Vector3.FORWARD, sz := Vector3.ZERO, shade := 0.0) -> void: ## put it, make it solid, give it a soft shadow
	if nm == "s:tub" and T.doorway(p, .3): p += Vector3(f.z, 0, -f.x) * 2.0 # beside the door, not in it
	B.put(nm, p, f)
	if sz != Vector3.ZERO: B.solid(p, sz, f)
	if shade > 0.0: B.soft(p, shade)
func who(p: Vector3, f: Vector3, act: String) -> void: B.spots.append([p, f, act])
func area(x0: float, z0: float, x1: float, z1: float) -> Rect2: return Rect2(x0, z0, x1 - x0, z1 - z0)

# ------------------------------------------------------------------ Weymouth station
const LINE := [-173.7, -181.2]   # the middle of each track
const PORT := -86.0              # where they go into the tunnel
func railway(rc: Rect2) -> void:
	var W := rc.position.x; var E := rc.end.x; var N := rc.position.y; var S := rc.end.y; var P := Town.PIT; var x1: float = P[1]
	B.keep.append(area(W, -213.0, E, S))
	# the floor of everything
	B.ground(area(PORT, -172.0, x1, -167.2), .014, 9, PLAT); B.ground(area(PORT, -179.5, x1, -175.4), .014, 9, PLAT); B.ground(area(x1, -203.0, E, S), .012, 6, "b9ae9f"); B.ground(area(-73.0, -155.2, x1, S), .014, 6, "b3a99c"); B.ground(area(-27.0, -167.2, x1, -155.2), .014, 9, PLAT)
	B.ground(area(PORT, -203.0, x1, -182.9), .012, 4, "8f887d"); B.ground(area(W, -203.0, PORT, -186.4), .012, 0, "6f8f52"); B.ground(area(W, -213.0, E, -203.0), .012, 0, "6a9d50")
	for i in 2:
		var z: float = LINE[i]; B.ground(area(PORT - 5.6, z - 1.7, x1 - 3.0, z + 1.7), -1.19, 4, "7d766c"); var g: MK = T.c(Vector3(x1 - 1.5, 0, z)).g; g.kind = 4; g.noline = 1; g.quad(Vector3(x1 - 3.0, -1.19, z + 1.7), Vector3(x1, .012, z + 1.7), Vector3(x1, .012, z - 1.7), Vector3(x1 - 3.0, -1.19, z - 1.7), Color("8b8378"))
		for q in 14: B.put("r:track", Vector3(PORT - 1.6 + q * 4.0, -1.2, z))
		u("r:buffer", Vector3(-29.2, -1.0, z), Vector3.LEFT); B.solid(Vector3(-29.3, -1.2, z), Vector3(.9, 1.6, 1.7)); for q in 2: B.put("b:ironrail", Vector3(x1 + .06, 0, z - .85 + q * 1.7), Vector3.RIGHT, Vector3(.86, 1, 1))
		B.solid(Vector3(x1 + .06, 0, z), Vector3(.1, 1.15, 3.4))
	for q in 15: # platform edges, and the wall you would have to climb to get back up
		var x := PORT + 2.0 + q * 4.0; if x > x1 - 1.0: continue
		B.put("r:platform", Vector3(x, 0, -172.0), Vector3.FORWARD); B.put("r:platform", Vector3(x, 0, -175.4), Vector3.BACK); B.put("r:platform", Vector3(x, 0, -179.5), Vector3.FORWARD)
	for e: Array in [[-172.0, 1.0], [-175.4, -1.0], [-179.5, 1.0], [-182.9, -1.0]]: B.solid(Vector3((PORT + x1 - 3.4) * .5, -1.25, e[0] + e[1] * .2), Vector3(x1 - PORT - 3.4, 1.22, .4))
	for q in 14: B.put("b:wall_b", Vector3(PORT + 2.0 + q * 4.0, -1.86, -182.95), Vector3.BACK, Vector3(2.0, 1, 1))
	# the viaduct the trains come through, with workshops under it on the street side
	u("r:portal", Vector3(PORT, 0, -177.45), Vector3.RIGHT); B.solid(Vector3(PORT - .3, -1.2, -177.45), Vector3(.7, 7.6, 2.2)); for s: float in [-1.0, 1.0]: B.solid(Vector3(PORT - .3, -1.2, -177.45 + s * 7.65), Vector3(.7, 7.6, 2.6)); B.put("r:vside", Vector3(PORT - 3.4, 0, -177.45 + s * 9.0), Vector3(0, 0, s)); B.solid(Vector3(PORT - 3.4, 0, -177.45 + s * 8.8), Vector3(6.8, 6.4, .4))
	B.solid(Vector3(W + .5, -1.2, -177.45), Vector3(.9, 7.6, 18.0)); for q in 3: B.put("r:arch%d" % [0, 2, 1][q], Vector3(W + .02, 0, -183.45 + q * 6.0), Vector3.LEFT)
	who(Vector3(W - 1.0, 0, -177.4), Vector3.LEFT, "smoke"); u("b:tyres", Vector3(W - .8, 0, -180.6), Vector3.LEFT, Vector3(.9, .8, .9), 1.4)
	# platform one, against the station building; and the island between the lines
	for q in 7: var x := -67.0 + q * 6.0; u("r:canopy", Vector3(x, 0, -169.6), Vector3.FORWARD, Vector3(.4, 2.6, .4), .9); u("r:canopy", Vector3(x - 4.0, 0, -177.45), Vector3.FORWARD, Vector3(.4, 2.6, .4), .9)
	for e: Array in [[-168.4, [-70.0, -58.0, -46.0, -34.0], "r:plat1"], [-177.45, [-74.0, -62.0, -50.0, -38.0], "r:plat2"]]:
		var z: float = e[0]
		for i in 4: var p := Vector3(e[1][i], 0, z); u("r:railbench", p, Vector3.FORWARD, Vector3(2.4, .9, 1.0), 2.8); if i != 2: who(p + Vector3(B.r.randf_range(-.8, .8), 0, -.24), Vector3.FORWARD, "sit"); if i % 2 == 0: who(p + Vector3(.5, 0, .24), Vector3.BACK, "sit")
		u(e[2], Vector3(-28.6, 0, z), Vector3.RIGHT, Vector3(.2, 2.4, .2)); u(e[2], Vector3(-56.0, 0, z), Vector3.RIGHT, Vector3(.2, 2.4, .2))
		u("r:departures", Vector3(-40.8 if z < -170.0 else -52.0, 0, z + (.0 if z < -170.0 else .5)), Vector3.RIGHT if z < -170.0 else Vector3.FORWARD, Vector3(.2, 2.2, .2)); u("s:bin2", Vector3(-65.6, 0, z), Vector3.FORWARD, Vector3(.5, 1.0, .5), .9); u("r:vending", Vector3(-31.5, 0, z + .3), Vector3.FORWARD, Vector3(.92, 1.8, .78), 1.4)
		for x: float in [-80.0, -74.0 if z > -170.0 else -26.8]: u("r:platlamp", Vector3(x, 0, z), Vector3.FORWARD, Vector3(.2, 3, .2), .6)
	for p: Vector3 in [Vector3(-77.0, 0, -168.2), Vector3(-46.0, 0, -167.6), Vector3(-79.0, 0, -177.45)]: u("r:nameboard", p, Vector3.FORWARD, Vector3(2.4, 1.9, .1))
	for i in 9: B.put("r:poster_a" if i % 2 else "r:poster_b", Vector3(-70.0 + i * 5.0, 1.55, -167.26), Vector3.FORWARD) if i not in [4, 6] else B.put("b:backdoor", Vector3(-70.0 + i * 5.0, 0, -167.24), Vector3.FORWARD)
	for x in 8: B.put("b:backwin", Vector3(-69.4 + x * 5.6, 4.3, -167.24), Vector3.FORWARD)
	u("r:luggage", Vector3(-43.6, 0, -168.0), Vector3.FORWARD, Vector3(1.3, 1.0, .7), 1.7); u("r:clockpost", Vector3(-19.8, 0, -171.0), Vector3.RIGHT, Vector3(.4, 3, .4), 1.0)
	for e: Array in [[-60.4, -171.0, 0.0, "phone"], [-49.2, -171.1, 0.0, "idle"], [-36.4, -170.9, 0.0, "phone"], [-69.0, -176.2, 1.0, "idle"], [-56.6, -178.6, 0.0, "phone"], [-46.4, -176.3, 1.0, "smoke"], [-34.8, -178.5, 0.0, "talk"], [-34.6, -177.0, 1.0, "listen"]]: who(Vector3(e[0], 0, e[1]), Vector3(0, 0, -1.0 if e[2] == 0.0 else 1.0), e[3])
	for z: float in [-169.6, -177.45]: # ticket gates at the end of each platform
		B.put("r:gates", Vector3(-25.5, 0, z), Vector3.RIGHT, Vector3(.97 if z > -170.0 else .84, 1, 1)); for i in 5: B.solid(Vector3(-25.5, 0, z + (-2.1 + i * 1.05) * (.97 if z > -170.0 else .84)), Vector3(1.7, 1.05, .22))
	who(Vector3(-24.0, 0, -171.0), Vector3.RIGHT, "idle")
	# concourse, taxi rank and bikes
	for i in 2: u("r:ticketm", Vector3(-26.6, 0, -164.4 + i * 1.3), Vector3.RIGHT, Vector3(.8, 1.8, .6), 1.2)
	who(Vector3(-25.6, 0, -164.3), Vector3.LEFT, "use"); B.put("r:poster_a", Vector3(-26.94, 1.55, -160.6), Vector3.RIGHT); B.put("r:poster_b", Vector3(-26.94, 1.55, -159.4), Vector3.RIGHT); u("r:departures", Vector3(-21.4, 0, -165.0), Vector3.RIGHT, Vector3(.2, 2.2, .2)); who(Vector3(-19.2, 0, -165.4), Vector3.LEFT, "idle"); who(Vector3(-19.4, 0, -164.0), Vector3.LEFT, "phone")
	for z: float in [-157.0, -178.6, -187.6, -196.6]: u("r:planterb", Vector3(-15.8, 0, z), Vector3.FORWARD, Vector3(2.9, .55, 2.9), 4.0); B.tree(Vector3(-15.8, .4, z), 1.15); who(Vector3(-15.8, .12, z + 1.42), Vector3.BACK, "sit" if z < -160.0 else "idle") if int(z) % 2 == 0 else null
	for i in 2: var z := -170.6 - i * 7.2 - (1.0 if i else 0.0); u("r:bikeshed", Vector3(-9.0, 0, z), Vector3.LEFT, Vector3(4.0, 2.2, .3)); B.put("r:bikerow", Vector3(-9.4, 0, z), Vector3.LEFT); B.soft(Vector3(-9.2, 0, z), 3.0, 4.6)
	u("r:kiosk", Vector3(-20.4, 0, -152.0), Vector3.RIGHT, Vector3(2.4, 2.4, 2.4), 3.8); who(Vector3(-18.4, 0, -151.6), Vector3.LEFT, "use"); who(Vector3(-17.4, 0, -152.6), Vector3.LEFT, "phone")
	for i in 2: u("r:cafeset", Vector3(-22.6 + i * 3.2, 0, -156.6 - i * .6), Vector3.RIGHT, Vector3(.8, .8, .8), 2.6)
	u("r:taxisign", Vector3(E - .8, 0, -160.5), Vector3.LEFT, Vector3(.15, 2.4, .15)); for i in 3: B.parks.append([Vector3(-3.4, 0, -159.6 - i * 5.6), Vector3.BACK, "taxi", "2b3138"])
	who(Vector3(E + 1.0, 0, -161.4), Vector3.RIGHT, "smoke"); who(Vector3(E + .6, 0, -164.6), Vector3.BACK, "talk"); who(Vector3(E + .7, 0, -163.2), Vector3.FORWARD, "listen"); u("s:bin2", Vector3(-12.4, 0, -162.4), Vector3.RIGHT, Vector3(.5, 1, .5), .9)
	for i in 4: u("s:bollard", Vector3(E - 1.0, 0, S - 3.0 - i * 2.2), Vector3.RIGHT, Vector3(.24, 1, .24), .5)
	for i in 2: u("s:tub", Vector3(-70.0 + i * 40.0, 0, -153.6), Vector3.BACK, Vector3(.7, .8, .7), 1.2)
	# station car park, west of the building
	way_in(Town.MOUTHS[2], Vector3.LEFT, 9.0, "P"); B.run(Vector3(W + .15, 0, -167.6), Vector3(W + .15, 0, S - .2), "b:ironrail", 1.2, [[9.7, 7.6]]); B.run(Vector3(W + .15, 0, S - .2), Vector3(-74.4, 0, S - .2), "b:ironrail", 1.2, [[14.0, 1.6]])
	B.bays(area(W + .3, -167.4, -74.4, S - .4), true, .82); u("r:paym", Vector3(-73.9, 0, -150.4), Vector3.LEFT, Vector3(.5, 1.6, .5), .9); u("r:tariff", Vector3(-73.9, 0, -152.0), Vector3.LEFT)
	for i in 9: B.put("b:ironrail", Vector3(W + 19.4 + i * 2.0 - 18.0, 0, -167.9), Vector3.FORWARD)
	B.solid(Vector3(W + 9.4, 0, -167.9), Vector3(18.0, 1.1, .1))
	# the yard over the tracks: the old signal box, a siding with something worth photographing, stacks of sleepers
	for q in 12: B.put("r:track", Vector3(-82.0 + q * 4.0, -.20, -188.2))
	u("r:steam", Vector3(-57.0, -.20, -188.2), Vector3.FORWARD); B.solid(Vector3(-57.0, 0, -188.2), Vector3(7.4, 3.4, 2.3)); u("r:goodsvan", Vector3(-50.0, -.20, -188.2), Vector3.FORWARD); u("r:goodsvan", Vector3(-43.6, -.20, -188.2), Vector3.BACK); B.solid(Vector3(-46.8, 0, -188.2), Vector3(12.6, 3.4, 2.3)); B.soft(Vector3(-50.0, 0, -188.2), 22.0, 4.0)
	who(Vector3(-59.6, 0, -186.0), Vector3.FORWARD, "phone"); who(Vector3(-55.4, 0, -190.5), Vector3.BACK, "use"); who(Vector3(-52.6, 0, -186.1), Vector3.FORWARD, "idle")
	u("r:signalbox", Vector3(-74.0, 0, -194.6), Vector3.BACK, Vector3(5.0, 5.2, 3.4), 6.4); u("r:semaphore", Vector3(-81.0, 0, -184.4), Vector3.BACK, Vector3(.3, 5, .3), .7); u("r:semaphore", Vector3(-36.0, 0, -184.3), Vector3.BACK, Vector3(.3, 5, .3), .7)
	for i in 3: u("r:sleepers", Vector3(-66.0 + i * 4.4, 0, -199.6), Vector3.FORWARD if i % 2 else Vector3(.1, 0, -1).normalized(), Vector3(2.6, .7, 1.8), 3.2)
	for i in 3: u("r:drum", Vector3(-49.4 + i * 1.7, 0, -199.4 + (i % 2) * .8), Vector3.FORWARD, Vector3(1.2, 1.2, .8), 1.6)
	u("b:skip", Vector3(-38.0, 0, -199.0), Vector3.FORWARD, Vector3(3.4, 1.2, 1.7), 4.2); u("b:pallets", Vector3(-32.6, 0, -200.2), Vector3.FORWARD, Vector3(1.2, .8, 1.0), 1.8); who(Vector3(-46.0, 0, -196.4), Vector3(-.4, 0, -1).normalized(), "dig"); who(Vector3(-44.4, 0, -197.0), Vector3.LEFT, "idle"); B.parks.append([Vector3(-33.5, 0, -194.0), Vector3.LEFT, "van", "f4f1ea"])
	B.run(Vector3(W, 0, -203.0), Vector3(E, 0, -203.0), "b:rail5", 3.0, [[40.0, 1.6]]); B.run(Vector3(W + .3, 0, -186.8), Vector3(W + .3, 0, -203.0), "b:rail5", 3.0); B.run(Vector3(x1, 0, -183.2), Vector3(x1, 0, -203.0), "b:rail5", 3.0, [[9.0, 1.8]])
	for i in 11: B.tree(Vector3(W + 4.0 + i * 7.8 + B.r.randf_range(-1.5, 1.5), 0, -207.6 + B.r.randf_range(-2.0, 2.0)), B.r.randf_range(.9, 1.4))
	B.tufts(area(W, -212.0, E, -204.0), 90); B.tufts(area(PORT, -202.0, x1, -190.4), 60); for i in 4: B.cats.append(Vector3(-70.0 + i * 14.0, 0, -197.0))
	T.blocks.append(Town.Walk.new(area(-83.0, -178.9, -28.4, -176.0), .25)); T.blocks.append(Town.Walk.new(area(-23.2, -201.0, -11.8, -149.0), .5, 1.3))

## A proper way in: tarmac across the pavement with a ramp down to the road, the bays behind it left clear, and a sign. m is one of Town.MOUTHS, o points out to the road, deep is how far it runs into the car park.
func way_in(m: Rect2, o: Vector3, deep: float, text := "") -> void:
	var c := Vector3(m.get_center().x, 0, m.get_center().y); var x := absf(o.x) > .5; var hw := (m.size.y if x else m.size.x) * .5 - .5; var s := Vector3(-o.z, 0, o.x) # across the mouth
	var road := c + o * 1.0; var inn := c - o * (2.8 + deep) # the kerb line and the far end
	var a := inn - s * hw; var b := road + s * hw; B.ground(area(minf(a.x, b.x), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.z, b.z)), .034, 4, "6d7078"); B.shut.append(area(minf(a.x, b.x), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.z, b.z)))
	var g: MK = T.c(c).g; g.kind = 4; g.noline = 1; var lo := road + o * .8; var up := Vector3(0, .034, 0); var dn := Vector3(0, -.112, 0)
	T.quad_to(g, road - s * hw + up, road + s * hw + up, lo + s * hw + dn, lo - s * hw + dn, Color("6d7078"), [], Vector3.UP)
	g.kind = 9; for i in 8: var q := road - o * .5 - s * hw + s * (hw * 2.0 * (i + .5) / 8.0); var e := s * .28; var f := o * .10; T.quad_to(g, q - e - f + Vector3(0, .046, 0), q + e - f + Vector3(0, .046, 0), q + e + f + Vector3(0, .046, 0), q - e + f + Vector3(0, .046, 0), Color("e8ebee"), [], Vector3.UP) # give way
	g.noline = 0
	for k: float in [-1.0, 1.0]: u("s:bollard", c - o * 2.4 + s * (hw + .75) * k, o, Vector3(.3, 1.1, .3), .6)
	if text != "": u("r:tariff", c - o * 3.1 + s * (hw + 1.5), o, Vector3(.9, 2.0, .2), 1.0)

# ------------------------------------------------------------------ Kingfisher Motors
func dealer(rc: Rect2) -> void:
	var Q := area(rc.position.x + 1.0, rc.position.y + 1.4, rc.end.x - 1.0, rc.position.y + 16.4); B.keep.append(area(rc.position.x, rc.position.y, rc.end.x, rc.position.y + 25.6)); B.ground(area(rc.position.x, rc.position.y, rc.end.x, rc.position.y + 25.6), .022, 2, "a9abaf")
	T.yards["kingfisher"] = Q.grow(1.0)
	var n := int(Q.size.x / 3.5); var kinds := ["sport", "saloon", "suv", "hatch", "city", "estate", "sport", "suv"]; var cols := ["b3202f", "f4f1ea", "2a3560", "15151f", "7fb4d8", "d9772f", "5d6274", "19808a"]
	way_in(Town.MOUTHS[3], Vector3.FORWARD, 1.0); B.run(Vector3(rc.position.x + .3, 0, rc.position.y + .15), Vector3(rc.end.x - .3, 0, rc.position.y + .15), "b:chain", .7, [[-250.0 - rc.position.x - .3, 7.4]])
	for row in 2:
		for i in n:
			if i in [n / 2 - 1, n / 2, n / 2 + 1]: continue # the way in
			var p := Vector3(Q.position.x + 1.8 + i * 3.5, 0, Q.position.y + 3.2 + row * 8.6); var f := Vector3(.42, 0, -1).normalized(); B.parks.append([p, f, kinds[(i * 3 + row * 5) % 8], cols[(i * 5 + row * 3) % 8]]); if i % 2 == row: B.put("r:pricecar%d" % ((i + row) % 3 + 1) if (i + row) % 4 else "r:pricecar", p + Vector3(0, 1.72, 0) - f * .1, f)
	for i in 6: B.put("r:dealerflags", Vector3(rc.position.x + 6.0 + i * 13.0, 0, rc.position.y + .5), Vector3.FORWARD)
	u("r:driveboard", Vector3(rc.position.x + 4.2, 0, rc.position.y + 18.6), Vector3.FORWARD, Vector3(2.8, 2.4, .2)); u("r:dealerboard", Vector3(rc.end.x - 6.0, 0, rc.position.y + 19.0), Vector3.FORWARD, Vector3(1.4, 1.6, .2)); for i in 3: u("r:evc", Vector3(rc.end.x - 12.0 - i * 2.7, 0, rc.position.y + 24.6), Vector3.FORWARD, Vector3(.4, 1.5, .4), .8)
	var c := Vector3(rc.get_center().x, 0, rc.position.y + 13.0); who(c, Vector3.LEFT, "talk"); who(c + Vector3(-1.4, 0, .1), Vector3.RIGHT, "listen"); who(c + Vector3(14.0, 0, 2.6), Vector3.LEFT, "phone"); for i in 3: u("s:tub", Vector3(rc.get_center().x - 10.0 + i * 14.0, 0, rc.position.y + 24.6), Vector3.FORWARD, Vector3(.7, .8, .7), 1.2)

# ------------------------------------------------------------------ Bodge & Son DIY, with a garden centre down one side
func diy(rc: Rect2) -> void:
	var x0 := rc.end.x - 32.4; var Q := area(x0 + 4.4, rc.position.y + 1.0, rc.end.x - .6, rc.end.y - 1.0); B.keep.append(area(x0 - 1.6, rc.position.y, rc.end.x, rc.end.y)); B.ground(area(x0 - 1.6, rc.position.y, rc.end.x, rc.end.y), .02, 9, "bdb4a6")
	# two ways in off the road, a hedge and a rail round the rest
	for k in 2: way_in(Town.MOUTHS[k], Vector3.RIGHT, 14.5, "P")
	var z := rc.get_center().y - 6.0; for i in 2: B.shut.append(Rect2(Q.position.x + 5.8, z - 15.6 + i * 27.0, 5.0, 5.2)) # where the trolleys go back
	B.bays(area(Q.position.x, Q.position.y, Q.end.x, Q.end.y), true, .66); var ex := rc.end.x - .15; var z0 := rc.position.y + .2; var z1 := rc.end.y - .2
	B.run(Vector3(ex, 0, z0), Vector3(ex, 0, z1), "b:hedge", 1.1, [[-118.7 - z0, 7.6], [-68.7 - z0, 7.6], [-94.0 - z0, 2.0]]); B.run(Vector3(x0 + 5.0, 0, z0), Vector3(ex, 0, z0), "b:ironrail", 1.2, [[7.0, 1.5]]); B.run(Vector3(x0 + 5.0, 0, z1), Vector3(ex, 0, z1), "b:ironrail", 1.2, [[7.0, 1.5]])
	for i in 2: u("r:trolleybay", Vector3(Q.position.x + 8.3, 0, z - 13.0 + i * 27.0), Vector3.RIGHT if false else Vector3.FORWARD, Vector3(2.4, 2.0, 4.6), 5.0)
	for i in 4: T.chargers.append(Vector3(rc.end.x - .8, 0, rc.position.y + 24.4 + i * 2.7)); u("r:evc", Vector3(rc.end.x - .8, 0, rc.position.y + 24.4 + i * 2.7), Vector3.LEFT, Vector3(.4, 1.5, .4), .8)
	u("r:bank", Vector3(x0 + 6.4, 0, rc.end.y - 1.6), Vector3.FORWARD, Vector3(5.6, 1.5, 1.2), 6.4); u("r:truck_c", Vector3(x0 + 2.0, 0, rc.end.y - 12.0), Vector3.RIGHT, Vector3(5.6, 2.8, 2.1), 6.6); who(Vector3(x0 + 4.2, 0, rc.end.y - 12.4), Vector3.LEFT, "use"); who(Vector3(x0 + 5.0, 0, rc.end.y - 11.0), Vector3.LEFT, "phone")
	# along the shop front
	u("s:trolleys", Vector3(x0 + .2, 0, z + 6.0), Vector3.RIGHT, Vector3(1.0, 1.0, 2.6), 3.0)
	u("r:gardengate", Vector3(x0 + 1.4, 0, z - 14.0), Vector3.RIGHT); for s: float in [-1.0, 1.0]: B.solid(Vector3(x0 + 1.4, 0, z - 14.0 + s * 1.75), Vector3(.2, 2.6, .2))
	for i in 3: u("r:gdisplay", Vector3(x0 + .1, 0, z - 18.4 - i * 3.0), Vector3.RIGHT, Vector3(2.4, 1.0, 1.4), 3.0)
	for i in 3: u("r:compbags", Vector3(x0 + 2.8, 0, z + 11.0 + i * 1.9), Vector3.RIGHT, Vector3(1.2, 1.0, 1.0), 1.8)
	for i in 3: u("r:treepots", Vector3(x0 + 3.0, 0, z - 18.6 - i * 3.0), Vector3.RIGHT, Vector3(2.4, 1.2, .8), 2.8)
	u("b:shed", Vector3(x0 + .6, 0, z + 14.6), Vector3.RIGHT, Vector3(2.2, 2.2, 1.7), 3.2); u("b:shed_b", Vector3(x0 + .6, 0, z + 18.4), Vector3.RIGHT, Vector3(1.9, 2.1, 1.5), 3.0); u("b:playhouse", Vector3(x0 + .6, 0, z + 21.6), Vector3.RIGHT, Vector3(1.5, 1.6, 1.3), 2.4); u("b:greenhouse", Vector3(x0 + .8, 0, z + 25.4), Vector3.RIGHT, Vector3(2.0, 2.0, 2.4), 3.4)
	who(Vector3(x0 + 1.6, 0, z - 19.6), Vector3.LEFT, "use"); who(Vector3(x0 + 2.2, 0, z - 24.2), Vector3.LEFT, "water"); who(Vector3(x0 + 2.4, 0, z + 15.0), Vector3.LEFT, "idle"); who(Vector3(x0 + 2.0, 0, z + 1.6), Vector3.RIGHT, "smoke"); who(Vector3(x0 + 3.0, 0, z + 9.6), Vector3.BACK, "use")

# ------------------------------------------------------------------ Weymouth General: off the road behind a hedge, a way in and a way out, somewhere to park, somewhere for the ambulances
func hospital(rc: Rect2) -> void:
	var E := rc.end.x; var x0 := E - 27.0; var z := rc.get_center().y; var z0 := rc.position.y; var z1 := rc.end.y; B.keep.append(area(x0 - 1.0, z0, E, z1))
	B.ground(area(x0, z0, E, z1), .02, 9, "b9b6ae"); B.ground(area(x0 + 5.0, z0 + 1.6, x0 + 13.4, z1 - 1.6), .026, 4, "6d7078") # the lane past the doors
	for k in [4, 5]: way_in(Town.MOUTHS[k], Vector3.RIGHT, 12.0, "P")
	B.shut.append(area(E - 13.0, z - 2.4, E, z + 2.4)); B.bays(area(E - 13.4, z0 + 1.6, E - .5, z1 - 1.6), true, .74)
	B.ground(area(x0 + 13.4, z - 1.7, E, z + 1.7), .038, 2, "c9c2b4"); var g: MK = T.c(Vector3(x0 + 9.0, 0, z)).g; g.kind = 9; g.noline = 1 # the way across from the pavement to the doors
	for i in 8: var a := Vector3(x0 + 5.5 + i * 1.05, .040, z); T.quad_to(g, a + Vector3(0, 0, -1.7), a + Vector3(.55, 0, -1.7), a + Vector3(.55, 0, 1.7), a + Vector3(0, 0, 1.7), Color("e8ebee"), [], Vector3.UP)
	g.noline = 0
	B.run(Vector3(E - .2, 0, z0 + .3), Vector3(E - .2, 0, z1 - .3), "b:hedge", 1.1, [[-11.3 - z0 - .3, 7.8], [31.3 - z0 - .3, 7.8], [z - z0 - .3, 3.4]])
	for q: float in [z0 + .2, z1 - .2]: B.run(Vector3(x0 + 1.0, 0, q), Vector3(E - .3, 0, q), "b:ironrail", 1.2, [[3.0, 1.6]])
	# a canopy over the doors
	var t: MK = T.c(Vector3(x0 + 2.4, 0, z)).t; t.kind = 0; t.box(Vector3(x0 + 2.5, 3.05, z), Vector3(5.0, .26, 11.0), Color("f1f4f5")); t.box(Vector3(x0 + 4.98, 3.05, z), Vector3(.06, .34, 11.1), Color("3f63c9")); t.box(Vector3(x0 + 2.5, 2.90, z), Vector3(4.7, .05, 10.6), Color("dfe7ea"))
	for s: float in [-1.0, 1.0]: for q: float in [2.4, 5.0]: t.cyl(Vector3(x0 + 4.6, 0, z + s * q), Vector3(x0 + 4.6, 3.0, z + s * q), .085, .085, 12, Color("c9ced3")); T.col_box(Vector3(x0 + 4.6, 1.5, z + s * q), Vector3(.24, 3, .24))
	T.shade(Transform3D.IDENTITY, Vector3(x0 + 2.5, .05, z), 5.6, 11.6, .55, true)
	# accident and emergency, at the north end
	var az := z - 21.5; t.box(Vector3(x0 + .10, 3.1, az), Vector3(.16, .9, 7.4), Color("c2272d")); T.sign3("EMERGENCY", T.out_xf(Vector3(x0 + .20, 3.1, az), Vector3.RIGHT), Vector3.ZERO, .62, Color("ffffff"), 6.8); t.box(Vector3(x0 + .06, 1.35, az), Vector3(.08, 2.7, 3.2), Color("8fb4c4")); for s: float in [-1.0, 0.0, 1.0]: t.box(Vector3(x0 + .11, 1.35, az + s * 1.6), Vector3(.05, 2.7, .10), Color("e9edf0"))
	for i in 2: ambulance(Vector3(x0 + 7.4 + i * .5, 0, az - 3.6 + i * 7.6), Vector3(.10 - i * .16, 0, -1).normalized())
	# benches, tubs, trees, a board saying where everything is
	for s: float in [-1.0, 1.0]:
		u("s:bench", Vector3(x0 + 1.0, 0, z + s * 8.2), Vector3.RIGHT, Vector3(.6, .9, 1.7), 1.6); u("s:tub", Vector3(x0 + 1.1, 0, z + s * 6.4), Vector3.RIGHT, Vector3(.7, .8, .7), 1.2); u("s:bin2", Vector3(x0 + 1.0, 0, z + s * 10.2), Vector3.RIGHT, Vector3(.6, 1.1, .6), .9)
		B.tree(Vector3(x0 + 3.0, 0, z + s * 15.0), 1.0); B.tree(Vector3(x0 + 2.6, 0, z + s * 33.0), 1.2); u("r:planterb", Vector3(E - 2.0, 0, z + s * 3.0), Vector3.RIGHT)
	u("r:bikeshed", Vector3(x0 + 2.2, 0, z + 21.0), Vector3.RIGHT, Vector3(4.2, 2.2, 2.0), 4.4); u("r:paym", Vector3(x0 + 4.2, 0, z + 12.4), Vector3.RIGHT, Vector3(.5, 1.6, .5), .9); u("r:tariff", Vector3(x0 + 4.2, 0, z + 13.6), Vector3.RIGHT)
	who(Vector3(x0 + 1.6, 0, z + 8.2), Vector3.RIGHT, "phone"); who(Vector3(x0 + 4.0, 0, z - 12.2), Vector3.RIGHT, "smoke"); who(Vector3(x0 + 3.4, 0, z - 6.0), Vector3.BACK, "talk"); who(Vector3(x0 + 3.4, 0, z - 4.4), Vector3.FORWARD, "listen"); who(Vector3(x0 + 5.6, 0, az + 1.0), Vector3.RIGHT, "use")
## White van, checks down the side, blue lights on top. It stays where it is.
func ambulance(p: Vector3, f: Vector3) -> void:
	var n := Turn.build("car:van:f4f1ea"); T.add_child(n); n.transform = Hill.lift(Transform3D(Basis.looking_at(f), p)); var m := MK.new(); m.kind = 3; var L := 4.4; var k := 11
	for s: float in [-1.0, 1.0]:
		for i in k: for j in 2: m.box(Vector3(s * 1.022, .86 + j * .21, -L * .5 + .35 + (i + .5) * L / k), Vector3(.012, .21, L / k), Color("d8e23a") if (i + j) % 2 else Color("2f8a4f"))
		m.box(Vector3(s * 1.024, 1.78, .55), Vector3(.016, .34, 2.6), Color("f4f1ea")); var l := Label3D.new(); l.text = "AMBULANCE"; l.font = UI.F_TITLE; l.font_size = 64; l.outline_size = 0; l.pixel_size = .0046; l.modulate = Color("1f7a45"); l.double_sided = false; l.transform = Transform3D(Basis(Vector3.UP, s * PI * .5), Vector3(s * 1.040, 1.78, .55)); n.add_child(l)
		m.box(Vector3(s * .42, 2.33, -1.30), Vector3(.52, .12, .26), Color("3a7bff"))
	m.box(Vector3(0, 2.31, -1.30), Vector3(1.5, .07, .34), Color("e9edf0")); m.box(Vector3(0, 2.34, 2.3), Vector3(1.2, .10, .16), Color("3a7bff"))
	var o := MeshInstance3D.new(); o.mesh = m.commit(Mats.toon(.0)); n.add_child(o)
	for q: Node in n.find_children("*", "GeometryInstance3D", true, false): (q as GeometryInstance3D).visibility_range_end = 95.0
	B.solid(p, Vector3(2.0, 2.3, 5.3), f); B.soft(p, 3.4, 6.4)

# ------------------------------------------------------------------ Weymouth College: lawns, a path up to the doors, bikes chained to everything
func college(rc: Rect2) -> void:
	var E := rc.end.x; var x0 := E - 12.0; var z := rc.get_center().y; var z0 := rc.position.y; var z1 := rc.end.y; B.keep.append(area(x0 - .6, z0, E, z1)); B.ground(area(x0, z0, E, z1), .02, 0, "6fa552")
	B.ground(area(x0, z - 3.0, E, z + 3.0), .030, 2, "c9c2b4"); B.ground(area(x0, z0 + 8.0, x0 + 2.6, z1 - 8.0), .028, 2, "c9c2b4")
	B.run(Vector3(E - .2, 0, z0 + .3), Vector3(E - .2, 0, z1 - .3), "b:ironrail", 1.2, [[z - z0 - .3, 6.0], [10.0, 1.8], [rc.size.y - 10.6, 1.8]])
	for s: float in [-1.0, 1.0]:
		B.run(Vector3(x0 + .4, 0, z + s * (rc.size.y * .5 - .2)), Vector3(E - .3, 0, z + s * (rc.size.y * .5 - .2)), "b:ironrail", 1.2, [[3.4, 1.8]])
		for i in 3: B.tree(Vector3(E - 3.4, 0, z + s * (10.0 + i * 11.5)), 1.0 + .12 * i); u("s:bench", Vector3(x0 + 3.4, 0, z + s * (8.0 + i * 11.5)), Vector3.RIGHT, Vector3(.6, .9, 1.7), 1.6)
		for i in 2: u("r:bikerow", Vector3(x0 + 5.6, 0, z + s * (13.8 + i * 11.5)), Vector3.RIGHT, Vector3(1.8, 1.0, 3.0), 3.0)
		u("r:planterb", Vector3(E - 1.6, 0, z + s * 4.2), Vector3.RIGHT, Vector3(1.0, .7, 1.0), 1.4); u("b:picnic", Vector3(x0 + 7.0, 0, z + s * 8.6), Vector3.RIGHT, Vector3(1.8, .8, 1.6), 2.4)
		who(Vector3(x0 + 4.4, 0, z + s * 6.2), Vector3(1, 0, s * .4).normalized(), "talk" if s < 0 else "phone"); who(Vector3(x0 + 5.6, 0, z + s * 6.0), Vector3(-1, 0, s * .2).normalized(), "listen" if s < 0 else "idle")
	u("b:noticeboard", Vector3(x0 + 1.4, 0, z + 4.2), Vector3.RIGHT, Vector3(.3, 1.8, 1.4), 1.2); B.tufts(area(x0 + 3.0, z0 + 1.0, E - 1.0, z - 4.0), 40); B.tufts(area(x0 + 3.0, z + 4.0, E - 1.0, z1 - 1.0), 40)

# ------------------------------------------------------------------ petrol, on the west side of the DIY place
static func fuel_lot(rc: Rect2) -> Rect2: return Rect2(rc.position.x - 3.2, rc.get_center().y - 15.0, 27.0, 30.0)
func fuel(rc: Rect2) -> void:
	var F := fuel_lot(rc); B.keep.append(F); B.ground(F, .02, 9, "a9a69e"); var z := F.get_center().y; var x := F.position.x + 11.0
	B.put("b:fuelroof", Vector3(x, 0, z), Vector3.LEFT); for s: float in [-1.0, 1.0]: for q: float in [-1.0, 1.0]: B.solid(Vector3(x + q * 1.5, 0, z + s * 3.4), Vector3(.4, 4.0, .4))
	for q: float in [-1.0, 1.0]: u("b:fuelpump", Vector3(x + q * 1.5, 0, z), Vector3.LEFT, Vector3(3.2, 1.8, .9), 3.6); T.pumps.append(Vector3(x + q * 1.5, 0, z))
	for i in 3: var v := Vector3(F.end.x - 9.0 + i * 3.0, 0, F.position.y + 1.0); T.chargers.append(v); u("r:evc", v, Vector3.BACK, Vector3(.4, 1.5, .4), .8)
	u("b:fuelshop", Vector3(F.end.x - 5.6, 0, z), Vector3.LEFT); B.solid(Vector3(F.end.x - 3.2, 0, z), Vector3(9, 3.4, 4.8), Vector3.LEFT); u("b:fuelpole", Vector3(F.position.x + 4.2, 0, F.end.y - 1.6), Vector3.BACK, Vector3(1.9, 2, .7), 2.4)
	var gl: MK = T.c(Vector3(x, 0, z)).l; for q: Vector3 in [Vector3(x, .035, z), Vector3(F.end.x - 7.4, .03, z)]: # lit like a stage all night
		var r := 8.6 if q.x == x else 4.6; gl.quad(q + Vector3(-r, 0, r), q + Vector3(r, 0, r), q + Vector3(r, 0, -r), q + Vector3(-r, 0, -r), Color("cfe6f4").darkened(.05))
	for i in 6: Town.halo(gl, Vector3(x + (i % 2 * 2 - 1) * 2.2, 4.4, z + (i / 2 - 1) * 4.6), 1.7, Color("d8ecf6"))
	for s: float in [-1.0, 1.0]: T.lamps.append(Vector3(x, 4.5, z + s * 3.0))
	T.places["forecourt"] = {name = "Saltway Fuel shop", pos = T.out_xf(Vector3(F.end.x - 5.6, 0, z), Vector3.LEFT) * Vector3(.7, 0, -.7), out = Vector3.LEFT, kind = "forecourt", b = -1}
	B.run(Vector3(F.end.x, 0, F.position.y), Vector3(F.position.x + 3.6, 0, F.position.y), "b:ironrail", 1.2, []); B.run(Vector3(F.position.x + 3.6, 0, F.end.y), Vector3(F.end.x, 0, F.end.y), "b:ironrail", 1.2, [])
	who(Vector3(F.end.x - 6.4, 0, z + 2.6), Vector3.LEFT, "smoke"); T.places["fuel"] = {name = "Saltway Fuel", pos = Vector3(x, 0, z), out = Vector3.LEFT, kind = "fuel", b = -1}

# ------------------------------------------------------------------ stops where the walk was too long: the sea front and over the bridge
func stops() -> void:
	var hw := Town.HW + .62; var L := []
	for z in [-190.0, -10.0, 96.0]: L.append([z, Vector3.RIGHT])
	for z in [-110.0, 40.0, 128.0]: L.append([z, Vector3.LEFT])
	for x in [-150.0, 45.0]: L.append([x, Vector3.FORWARD]); L.append([x + 8.0, Vector3.BACK])
	for q in L:
		var out: Vector3 = q[1]
		for i in 12: # shuffle along until clear of lamps, trees and flower beds
			var u: float = q[0] + (i + 1) / 2 * (1.0 if i % 2 else -1.0) * 2.0
			var p := Vector3(Town.esp(u) - out.x * hw, 0, u) if out.x != 0.0 else Vector3(u, 0, Town.SZ[0] + hw if out.z < 0.0 else Town.SZ[1] - hw); var ok := true
			for l in T.lamps: if Vector2(l.x - p.x, l.z - p.z).length() < 3.2: ok = false
			for l in T.trees: if Vector2(l.x - p.x, l.z - p.z).length() < 4.6: ok = false
			if ok: T._shelter(p, out); break

# ------------------------------------------------------------------ something on every blank wall
func walls() -> void:
	var art := ["r:m_ghost1", "r:m_wave", "r:m_ghost2", "r:bill1", "r:m_fish", "r:m_ghost3", "r:bill2", "r:ivy", "r:bill3"]; var wide := {"r:m_wave": 6.4, "r:m_fish": 5.4, "r:bill1": 6.5, "r:bill2": 6.5, "r:bill3": 6.5, "r:ivy": 3.0}; var n := 0; var ends := 0; var last := []
	for b in T.buildings:
		if b.kind not in ["shop", "terr", "semi", "cott"]: continue
		var side := Vector3(b.out.z, 0, -b.out.x)
		for s: float in [-1.0, 1.0]:
			MK.rid = -1
			var f: Vector3 = side * s; var at: Vector3 = b.pos + f * (b.w * .5 + .03); var d: float = b.d
			if _blocked(b, at + f * .5) or _blocked(b, at + f * .5 + b.out * d * .35) or _blocked(b, at + f * .5 - b.out * d * .35): continue
			MK.rid = b.get("rid", -1); n += 1; B.r.seed = hash(b.id * 7 + int(s)); var roll := B.r.randf(); if b.kind == "semi": if roll < .25: B.put("r:satdish", at + Vector3(0, 4.4, 0) + b.out * d * .3, f)
			if b.kind == "semi" and roll < .7: continue
			B.put("r:plinth", at, f, Vector3(d, 1, 1)); var hi: bool = b.h > 8.4; if hi: B.put("r:endhi", at + b.out * B.r.randf_range(-.8, .8), f)
			var near := last.any(func(q): return q.distance_to(at) < 70.0)
			if not near and b.h > 6.0 and b.kind != "semi": var nm: String = art[n % art.size()]; var w: float = wide.get(nm, 4.6); if w < d - .4: last.append(at); B.put(nm, at + Vector3(0, 0.0 if nm == "r:ivy" else .9 if hi else maxf(.8, b.h * .5 - 1.4), 0), f); continue
			var e: Array = ["end_duct", "end_win", "end_scar", "end_brick", "end_pipes", "end_win"] if b.kind == "shop" else ["end_win", "end_pipes", "end_brick", "end_scar"]; if d > 6.4 and b.kind in ["shop", "terr"]: ends += 1; B.put("r:" + e[(ends * 5 + int(s)) % e.size()], at, f)
			if roll < (.22 if b.kind in ["shop", "terr"] else .5): B.put("r:ivy", at - b.out * d * .30, f)
			B.put("r:drainpipe", at + b.out * (d * .5 - .5), f)
	MK.rid = -1

func _blocked(b: Dictionary, p: Vector3) -> bool:
	for o in T.near(p): if o.id != b.id and B._foot(o).grow(.2).has_point(Vector2(p.x, p.z)): return true
	return false
