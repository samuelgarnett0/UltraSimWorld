extends Node
## Music crossfades, sound effects and ambience. Made by tools/synth.py (s_, l_), tools/slots_audio.py (m_, one set for each fruit machine)
## and tools/real_audio.py (r_, real recordings, several takes of each: how many is below).
const REAL := {bite = 3, gulp = 2, hammer = 4, nail = 3, drill = 2, drillrun = 1, rummage = 3, scrape = 4, back = 1, boil = 1, camera = 3, card = 8, cardflip = 4, cardput = 4, chip = 3, chipdrop = 4, chips = 6, chop = 1, clang = 3, clank = 4, clink = 5, cloth = 7, clunk = 3, coin = 6, coins = 3, crash = 3, dice = 3, diceshake = 3, die = 4, dish = 4, door = 4, dooropen = 3, drink = 2, drop = 2, fan = 2, fry = 1, glass = 3, hit = 10, jiggle = 1, keys = 2, lock = 1, microwave = 1, no = 1, notes = 4, ok = 1, open = 1, pack = 2, paper = 4, pickpin = 3, plate = 2, pop = 2, pot = 2, rake = 6, ratchet = 2, rip = 3, scratch = 4, sharpen = 1, shuffle = 1, slam = 4, snip = 3, spanner = 5, splash = 2, spring = 3, stamp = 3, stone = 3, switch = 2, sink = 2, tape = 2, thud = 4, tick = 2, tin = 3, toilet = 1, unlock = 3, velcro = 3, whirr = 1, wood = 5, step = 10, steproad = 10, stepgravel = 10, stepsand = 10, stepgrass = 10, stepin = 10, steptile = 10, stepsoft = 10, stepwood = 10, stepmetal = 10, stepsnow = 10, stepwet = 10}

var fx := {}; var pool := []; var pi := 0; var ma: AudioStreamPlayer; var mb: AudioStreamPlayer; var cur := ""; var loops := {}; var step_t := 0.0; var gull_t := 8.0; var tw: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["Music", "Sfx"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), AudioEffectLowPassFilter.new()); AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Music"), 0, false)
	for k in ["ballroll", "puff", "wipe", "time", "blip", "beep", "good", "level", "goal", "cash", "till", "stab", "shot", "hurt", "whoosh", "jump", "fall", "pluck", "aah", "clap", "claplet", "laugh", "titter", "groan", "cough", "alarm", "horn", "chime", "whistle", "hiss", "cuffs", "gull", "flap", "coo", "moo", "baa", "bark", "purr", "hiss", "pant", "knock", "slide", "rattle", "punt", "willow", "drive", "iron", "tap", "cup", "ding", "cheer", "ooh"]: fx[k] = load("res://assets/audio/s_%s.ogg" % k)
	AudioServer.add_bus(); var rb := AudioServer.bus_count - 1; AudioServer.set_bus_name(rb, "Rain"); AudioServer.set_bus_send(rb, "Sfx"); dull = AudioEffectLowPassFilter.new(); dull.cutoff_hz = 16000.0; dull.resonance = .1; AudioServer.add_bus_effect(rb, dull) # loses its top as soon as there is something overhead
	for i in 14: var p := AudioStreamPlayer.new(); p.bus = "Sfx"; add_child(p); pool.append(p)
	ma = _mp("Music"); mb = _mp("Music")
	for k in ["sea", "drizzle", "rain", "pour", "pane", "engine", "siren", "train", "crowd"]:
		var p := _mp("Rain" if k in ["drizzle", "rain", "pour"] else "Sfx"); var s: AudioStreamOggVorbis = load("res://assets/audio/l_%s.ogg" % k); s.loop = true; p.stream = s; p.volume_db = -80; loops[k] = p
	vol.call_deferred()
func _mp(b: String) -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.bus = b; add_child(p); return p
func vol() -> void:
	var g := get_node_or_null("/root/G")
	if not g: return
	for q in [["Music", g.settings.music * .75], ["Sfx", g.settings.sfx]]: var i := AudioServer.get_bus_index(q[0]); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(.0001, q[1]))); AudioServer.set_bus_mute(i, q[1] < .01)

var last_ := {}; var take := {}; var got := {}
const WILD := ["whoosh", "shot", "hurt", "jump", "fall"] # never quite the same pitch twice
func has(n: String) -> bool: return fx.has(n) or REAL.has(n)
func stream(n: String) -> AudioStream: ## the next take of it. Nothing is read until it is first wanted
	if REAL.has(n):
		var c: int = REAL[n]; var i := 0
		if c > 1: var was_: int = take.get(n, -1); i = (was_ + 1 + randi() % (c - 1)) % c; take[n] = i # never the same one twice running
		return _take(n if c == 1 else "%s_%d" % [n, i], "r_")
	return fx.get(n)
func _take(f: String, pre: String) -> AudioStream:
	var k := pre + f
	if not got.has(k): var p := "res://assets/audio/%s.ogg" % k; got[k] = load(p) if ResourceLoader.exists(p) else null
	return got[k]
func play(n: String, pitch := 1.0, v := 0.0) -> void:
	if not has(n): return
	_out(n, stream(n), pitch * (randf_range(.95, 1.05) if n in WILD or REAL.get(n, 0) > 1 else 1.0), v)
func _out(n: String, s: AudioStream, pitch: float, v: float) -> void:
	if s == null: return
	if pitch <= 0.0: pitch = 1.0
	var now := Time.get_ticks_msec()
	if now - int(last_.get(n, -99)) < 28: return # the same noise twice in a blink is one noise
	last_[n] = now; var p: AudioStreamPlayer = pool[pi]
	for i in pool.size(): if not pool[(pi + i) % pool.size()].playing: p = pool[(pi + i) % pool.size()]; pi = (pi + i) % pool.size(); break # one that has finished, before cutting any short
	pi = (pi + 1) % pool.size(); p.stream = s; p.pitch_scale = clampf(pitch, .1, 4.0); p.volume_db = v; p.play()
## A fruit machine's own voice: go, stop, note, tease, bonus, big. Machines without one use the ordinary sounds
const PLAIN := {go = ["whoosh", .8], stop = ["till", 1.05], note = ["chime", 1.0], tease = ["chime", 1.2], bonus = ["level", 1.0], big = ["level", 1.0]}
func reel(m: String, what: String, pitch := 1.0, v := 0.0) -> void:
	var s := _take("%s_%s" % [m, what], "m_")
	if s: _out("m_" + what, s, pitch, v)
	else: play(PLAIN[what][0], float(PLAIN[what][1]) * pitch, v)
const SCALE := {trawl = [0, 3, 7, 10, 12, 15, 19], temple = [0, 3, 5, 7, 10, 12, 15], smuggler = [0, 3, 7, 11, 12, 15, 19], locker = [0, 3, 7, 12, 15, 19, 24], noon = [0, 3, 5, 7, 10, 12, 15], barry = [0, 1, 4, 7, 8, 12, 13], binday = [0, 3, 5, 6, 7, 10, 12], rock = [0, 2, 4, 7, 9, 12, 14], orders = [0, 4, 7, 10, 12, 16, 19], rat = [0, 7, 12, 16, 19, 24, 28]}
func tone(m: String, i: int, v := 0.0) -> void: ## the i'th note of the tune a win plays, in that machine's own key
	var l: Array = SCALE.get(m, [0, 4, 7, 12, 16, 19, 24]); reel(m, "note", pow(2.0, (l[i % l.size()] + 12 * (i / l.size())) / 12.0), v)
func warm(m: String) -> void: for e in PLAIN: _take("%s_%s" % [m, e], "m_") ## read them in before the first go
## What a stretch of time sounds like: words in its title, and the noises that go with them, spread over it
const DURING := {cooking = ["chop", "chop", "fry"], wash = ["sink", "splash"], hair = ["snip", "cloth"], nails = ["velcro"], telly = ["rummage", "drill"], screwdriver = ["rummage", "ratchet"], solder = ["fry"], spanner = ["spanner", "ratchet", "spanner"], bonnet = ["spanner", "ratchet"],
	ramp = ["drill", "hammer", "ratchet"], hammering = ["hammer", "hammer", "puff"], painting = ["scrape", "cloth"], sleep = ["cloth"], books = ["paper", "paper"], practising = ["pluck", "pluck", "pluck"], busking = ["pluck", "pluck", "claplet"], boxes = ["tape", "rip", "rummage"], packs = ["rip", "card", "rip", "card"],
	stacking = ["tin", "drop", "tin"], tea = ["boil", "clink"], breakfast = ["dish", "plate", "clink"], stairs = ["stepwood", "stepwood", "thud"], carrying = ["thud", "cloth", "thud"], van = ["door", "thud", "door"], tonne = ["thud", "scrape"], training = ["clank", "clank", "hit"], warming = ["clank", "clank"],
	shift = ["beep", "till", "paper"], clocking = ["stamp"], website = ["keys", "keys", "keys", "keys"], pockets = ["cloth", "paper"], pants = ["sink"], bath = ["sink", "splash"], bulb = ["switch", "switch"], dabbing = ["splash", "cloth"], lightbulb = ["switch", "switch"], bins = ["clang", "crash"], kickabout = ["punt", "punt"], nets = ["willow", "willow"]}
func during(txt: String, secs: float) -> void:
	var l := txt.to_lower()
	for k in DURING:
		if not k in l: continue
		var q: Array = DURING[k]
		for i in q.size():
			if i > 0: await get_tree().create_timer(secs * .8 / q.size()).timeout
			play(q[i], 1.0, -5.0)
		return

## What his feet are on
const FLOORS := {stepsoft = ["library", "casino", "meridian", "hotel", "offices", "townhall", "cinema", "hair", "furniture"], stepwood = ["pub", "kipper", "antiques", "books", "club", "clubhouse", "gallery", "surf", "music", "chandler", "links", "rec", "hope", "gloves"], steptile = ["priory", "royal", "hosp", "leisure", "launderette", "chippy", "kebab", "butcher", "bakery", "chemist", "costless", "cafe", "icecream", "station", "pizza", "curry"], stepmetal = ["docks", "haulage", "storage"]}
func _floor(w: World) -> String:
	var k := Grand.base(w.in_key)
	if k == "home": var r: int = w.inside.room_at(w.player.global_position - World.IN); var nm := str(w.inside.plan.rooms[r].get("k", w.inside.plan.rooms[r].get("kind", ""))) if r >= 0 and r < w.inside.plan.rooms.size() else ""; return "steptile" if nm in ["bath", "kitchen", "ensuite", "wc", "utility"] else ("stepwood" if nm in ["hall", "landing", "stairs", "study"] else "stepsoft")
	for f in FLOORS: if k in FLOORS[f]: return f
	return "stepin"
var _foot := "step"; var _foot_t := 0.0
func foot(w: World) -> String:
	var now := Time.get_ticks_msec() * .001
	if now - _foot_t < .4: return _foot
	_foot_t = now; var p := w.outside_pos()
	var road := Town.on_road(p.x, p.z) if w.inside == null else false; var wet := w.dn.rainy > .45 and not Weather.sheltered(w)
	if w.inside: _foot = _floor(w)
	elif Town.seaward(p) > 13.0 and p.y < -.25 and not road: _foot = "stepsand"
	elif Town.seaward(p) > 4.0 and p.y > .3 and not road and absf(p.y - Town.height(p.x, p.z)) > .6: _foot = "stepwood" # the pier
	elif not road and (Closes.green(p.x, p.z) or (p.z < Land.EDGE and Land.mine(p.x, p.z) and Land.pal(p.x, p.z) != 12 and not Land.pal(p.x, p.z) in [7, 11, 14])): _foot = "stepgrass"
	elif not road and p.z < Land.EDGE and Land.mine(p.x, p.z) and Land.pal(p.x, p.z) in [7, 11, 14]: _foot = "stepgravel"
	else: _foot = "stepwet" if wet else ("steproad" if road else "step")
	return _foot

## Tracks with an opening that is only heard once: they come back round to here, in seconds, on the beat (tools/audio/loop)
const ROUND := {day = 5.889660, night = 10.766531, city_day = 2.031995, city_night = 11.861723, grand = 10.191451, shop = 13.036145, eats = 49.826327, arcade = 2.711973, study = 11.593061, home = 8.258435, country = 17.693039, menu = 78.520363, date = 81.496621, gym = 8.471791, club = 75.738503, sneak = 10.006190, caught = 10.004308}
## What plays in which room. Anywhere not listed that sells things has the shop music; the rest keep the town's own.
const ROOMS := {casino = "grand", club = "club", pub = "casino", kipper = "casino", cafe = "eats", chippy = "eats", kebab = "eats", pizza = "eats", curry = "eats", icecream = "eats", kiosk = "eats", clubhouse = "casino", arcade = "arcade", library = "study", college = "study"}
const HUSH := ["flat", "lobby", "home", "police", "hospital", "docks", "station", "storage", "haulage", "lighthouse", "law", "estate", "jobs", "bank", "gallery", "rec", "links", "hope", "empty", "office"]
static func room(k: String) -> String: # restaurants and arcades have a track of their own on the way
	k = Grand.like(k); if k in HUSH: return ""
	var n: String = ROOMS.get(k, "shop" if Interior.has(k) else ""); return n if n != "" and ResourceLoader.exists("res://assets/audio/%s.ogg" % n) else ""
var was := {} # where each one had got to, so going indoors for a minute doesn't start the day's music again
func music(n: String) -> void:
	if n == cur: return
	if cur != "" and ma.playing: was[cur] = [ma.get_playback_position(), Time.get_ticks_msec()]
	cur = n; var o := ma; ma = mb; mb = o
	if tw: tw.kill()
	tw = create_tween().set_parallel(); tw.tween_property(mb, "volume_db", -60.0, 1.4 if n != "caught" else .18); tw.chain().tween_callback(mb.stop)
	if n == "": return
	var s: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % n); s.loop = true; s.loop_offset = ROUND.get(n, 0.0); ma.stream = s; ma.volume_db = -30 if n != "caught" else -4; var q: Array = was.get(n, [0.0, -999999]); ma.play(q[0] if Time.get_ticks_msec() - int(q[1]) < 240000 and n in ROUND and not n in ["menu", "caught"] else 0.0); create_tween().tween_property(ma, "volume_db", -5.0 if not n in ["chase", "caught"] else -3.0, 1.0)

var claim := {}
func lend(k: String, v: float, pitch := 1.0) -> void: ## something else has the loop for now: scene() leaves it be until it stops asking
	claim[k] = Engine.get_process_frames(); _loop(k, v, pitch)
func _lent(k: String) -> bool: return Engine.get_process_frames() - int(claim.get(k, -99)) < 4
func _loop(k: String, v: float, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = loops[k]
	if v < .01:
		if p.playing: p.stop()
		return
	if not p.playing: p.play()
	p.volume_db = lerpf(p.volume_db, linear_to_db(v), .15) if p.volume_db > -60 else linear_to_db(v); p.pitch_scale = clampf(pitch, .2, 4)

var city := false; var lanes := 0.0
static func cosy(w: World) -> bool: ## his own four walls, a hotel room, or somebody's who asked him in. Not while he's robbing the place
	return w.inside != null and w.in_key == "home" and w.burgle.is_empty() and w.raid == null and not w.inside.robbing
func scene(w: World) -> void: ## called every frame while the world is live
	var g := get_node("/root/G"); var out := w.inside == null
	if Vg.playing(): music("") # a game has the speakers
	elif _nabbed(w, g): music("caught")
	elif g.stars() >= 2 and out: music("chase")
	elif Dates.on: music("date")
	elif _quiet(w): music("sneak")
	elif w.inside and not w.inside.robbing and room(w.in_key) != "": music(room(w.in_key))
	elif cosy(w): music("home")
	else: # the city has its own two. It keeps them until he is properly out of it, so the edge of town does not flicker between songs
		var a := w.outside_pos(); var near := Vector2((a.x - 2200.0) / 640.0, (a.z + 1500.0) / 420.0).length(); city = near < (1.12 if city else .98)
		var wheels := w.player.car != null or w.rides.on # on the road out in the county: it stays on for a bit if he gets out to look at something
		lanes = 25.0 if wheels and a.z < Land.EDGE else (0.0 if a.z >= Land.EDGE + 40.0 else maxf(0.0, lanes - get_process_delta_time()))
		if lanes > 0.0 and not city: music("country"); return _rest(w)
		music(("city_" if city else "") + ("night" if g.is_night() else "day"))
	_rest(w)
var creep := 0.0; var nab := 0.0
func _nabbed(w: World, g: Node) -> bool: ## seen in the act, or the alarm's going. It runs until he has got clean away
	var b: Dictionary = w.burgle; var d := get_process_delta_time()
	if w.inside and not b.is_empty(): nab = 14.0 if b.get("seen", false) or b.get("rung", false) or b.get("alarm", false) else 0.0
	elif nab > 0.0: nab = 0.0 if w.inside and w.in_key == "home" and g.stars() == 0 else maxf(nab - d, 5.0 if g.stars() > 0 else 0.0)
	return nab > 0.0
func _quiet(w: World) -> bool: ## up to no good: in somebody's house or a shut shop, or creeping about for more than a moment. It lingers, so standing up for a second doesn't cut it off
	var d := get_process_delta_time(); var low: bool = w.player.sneaking and w.player.car == null
	creep = clampf(creep + (d if low else -d * .5), 0.0, 6.0); return w.inside != null and w.inside.robbing or creep > (2.5 if cur != "sneak" else .05)
var dull: AudioEffectLowPassFilter; var roof := 0.0; var _look := 0.0
## Rain: single drops when it is light, steady when it is not, a downpour when it is heavy, dull under a porch or a shelter, and on the glass and the roof from indoors or in a car
func _wet(w: World, out: bool) -> void:
	var r: float = w.dn.rainy; if r < .02: for k in ["drizzle", "rain", "pour", "pane"]: _loop(k, 0.0)
	if r < .02: return
	var dt := get_process_delta_time(); var car: bool = w.player.car != null or w.rides.on and w.rides.kind == "bus"; _look -= dt
	if _look <= 0.0: _look = .3; roof = 1.0 if out and not car and Weather.sheltered(w) else 0.0
	var cut := 480.0 if not out else (900.0 if car else lerpf(16000.0, 2200.0, roof)); dull.cutoff_hz = lerpf(dull.cutoff_hz, cut, minf(1.0, dt * 5.0)); var heavy := smoothstep(.76, 1.0, r); var open := .20 if not out else (.30 if car else lerpf(1.0, .62, roof))
	_loop("drizzle", .26 * smoothstep(.05, .45, r) * (1.0 - smoothstep(.55, .75, r)) * open); _loop("rain", .34 * smoothstep(.5, .72, r) * (1.0 - .6 * smoothstep(.78, .98, r)) * open); _loop("pour", heavy * .46 * open); _loop("pane", smoothstep(.1, .6, r) * (.10 + .16 * heavy) if not out else (smoothstep(.1, .6, r) * (.34 + .26 * heavy) if car else (roof * (.10 + .12 * heavy))), 1.0 if not car else .82)
func _rest(w: World) -> void: ## everything that isn't music
	var g := get_node("/root/G"); var out := w.inside == null; var p := w.outside_pos(); _loop("sea", clampf(1.0 - absf(30.0 - Town.seaward(p)) / 120.0, 0, 1) * .5 if out else 0.0); _wet(w, out)
	if loops.crowd.playing and not _lent("crowd"): loops.crowd.stop()
	var c := w.player.car; if not _lent("engine"): _loop("engine", .34 + clampf(absf(c.speed) / 60.0, 0, .3) if c else 0.0, .55 + (fmod(absf(c.speed), 11.0) * .075 + absf(c.speed) * .018 if c else 0.0))
	var near := 999.0
	for q in w.pcars: if q.visible and out: near = minf(near, q.global_position.distance_to(p))
	_loop("siren", clampf(1.0 - near / 95.0, 0, 1) * .5); var tr: Array = w.trains.heard(p) if out and w.trains else [0.0, 1.0]; var bs: Array = w.buses.heard(p) if out and w.buses else [0.0, 1.0]; if bs[0] > tr[0]: tr = bs
	var rs: Array = w.rail.heard(p) if out and w.rail else [0.0, 1.0]; if rs[0] > tr[0]: tr = rs
	_loop("train", tr[0], tr[1])
	var d := get_process_delta_time(); gull_t -= d
	if gull_t < 0: gull_t = randf_range(6, 22); if out and not g.is_night() and Town.seaward(p) > -120.0: play("gull", randf_range(.85, 1.15), -9)
	var v := Vector2(w.player.velocity.x, w.player.velocity.z).length()
	if v > .6 and not c and w.player.grounded and not w.blocked():
		step_t -= d * (v / 1.9 + .8)
		if step_t < 0: step_t = randf_range(.96, 1.04); _out("foot", stream(foot(w)), randf_range(.92, 1.09), (-21.0 if w.player.sneaking else (-10.0 if v < 2.4 else -7.5)) + randf_range(-2.5, 1.0))
