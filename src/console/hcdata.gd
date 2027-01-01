class_name HcData
extends RefCounted
## Hard Contact: guns, ways to play, rewards for not dying, and what each level opens up.
## dmg: a shot up close, far: the same from a long way off, r0/r1: where it starts and stops falling, gap: secs between shots, kick: up and sideways, hip: how wide it sprays, zoom, tin: secs to raise it
const G_ := {
	m4 = {n = "Osprey", kind = "Assault rifle", m = "g_m4", s = .150, body = "AK", dmg = 27.0, far = 18.0, r0 = 18.0, r1 = 42.0, gap = .080, mag = 30, spare = 150, rel = 1.9, kick = Vector2(.62, .24), hip = 2.4, zoom = 1.45, tin = .22, auto = true, lv = 1, walk = .95, blurb = "Does everything. Complains about nothing."},
	smg = {n = "Hornet", kind = "Submachine gun", m = "g_smg", s = .185, body = "SMG", dmg = 23.0, far = 12.0, r0 = 9.0, r1 = 24.0, gap = .062, mag = 32, spare = 160, rel = 1.6, kick = Vector2(.5, .36), hip = 1.7, zoom = 1.25, tin = .15, auto = true, lv = 1, walk = 1.06, blurb = "For people who like to be close."},
	shotgun = {n = "Gatekeeper", kind = "Shotgun", m = "g_shotgun", s = .145, body = "Shotgun", dmg = 17.0, far = 3.0, r0 = 5.0, r1 = 15.0, gap = .82, mag = 7, spare = 35, rel = 2.3, kick = Vector2(3.4, .7), hip = 3.6, zoom = 1.15, tin = .2, auto = false, pel = 9, lv = 3, walk = 1.0, blurb = "Knocks once."},
	ak = {n = "Foundry 47", kind = "Assault rifle", m = "g_ak", s = .205, body = "AK", dmg = 35.0, far = 25.0, r0 = 20.0, r1 = 46.0, gap = .104, mag = 30, spare = 120, rel = 2.2, kick = Vector2(1.0, .42), hip = 2.9, zoom = 1.45, tin = .27, auto = true, lv = 5, walk = .92, blurb = "Hits hard and wanders off."},
	sniper = {n = "Longcase", kind = "Sniper rifle", m = "g_sniper", s = .140, body = "Sniper", dmg = 98.0, far = 98.0, r0 = 90.0, r1 = 99.0, gap = 1.15, mag = 5, spare = 30, rel = 2.7, kick = Vector2(4.2, .5), hip = 7.0, zoom = 4.2, tin = .34, auto = false, scope = true, lv = 8, walk = .88, blurb = "One shot, one long walk back for them."},
	bullpup = {n = "Culvert", kind = "Light machine gun", m = "g_bullpup", s = .150, body = "AK", dmg = 29.0, far = 22.0, r0 = 24.0, r1 = 55.0, gap = .088, mag = 60, spare = 180, rel = 3.3, kick = Vector2(.55, .30), hip = 3.3, zoom = 1.45, tin = .34, auto = true, lv = 12, walk = .84, blurb = "Sixty reasons to keep your head down."},
	pistol = {n = "Sidekick", kind = "Pistol", m = "g_pistol", s = .165, body = "SMG", dmg = 30.0, far = 15.0, r0 = 10.0, r1 = 26.0, gap = .15, mag = 14, spare = 56, rel = 1.3, kick = Vector2(1.1, .3), hip = 1.5, zoom = 1.25, tin = .12, auto = false, lv = 1, walk = 1.1, blurb = "Quicker than reloading."},
	revolver = {n = "Magistrate", kind = "Revolver", m = "g_revolver", s = .200, body = "SMG", dmg = 62.0, far = 38.0, r0 = 14.0, r1 = 34.0, gap = .42, mag = 6, spare = 30, rel = 2.1, kick = Vector2(3.6, .6), hip = 2.0, zoom = 1.3, tin = .16, auto = false, lv = 7, walk = 1.08, blurb = "Six words, all of them loud."}}
const MAIN := ["m4", "smg", "shotgun", "ak", "sniper", "bullpup"]; const SIDE := ["pistol", "revolver"]
const LADDER := ["smg", "m4", "shotgun", "ak", "bullpup", "sniper", "pistol", "revolver"]
const MODE := {tdm = ["TEAM DEATHMATCH", "Five a side. First to 50."], dom = ["HOLD THE LINE", "Three flags. Hold them for points. First to 200."], gun = ["GUN LADDER", "Everyone for themselves. Every kill changes your gun."], dead = ["THE DEAD SHIFT", "You, two mates and as many nights as you can manage."]}
const PERK := {quick = ["LIGHT FEET", "Move a tenth faster", 1], hands = ["QUICK HANDS", "Reload a third faster", 2], thick = ["THICK COAT", "Shrug off some of every hit", 4], eyes = ["SHARP EARS", "Footsteps show on your map", 6], deep = ["DEEP POCKETS", "Two grenades and more ammo", 9], calm = ["STEADY", "A quarter less kick", 11], scav = ["MAGPIE", "Every kill tops up your ammo", 3], grit = ["GRIT", "You start healing twice as soon", 5], keen = ["EAGER", "Rewards take one kill fewer", 8]}
## what bolts on to a main gun: name, what it does, level, and the change to each number (times this much)
const FIT := {
	sight = {iron = ["IRON SIGHTS", "What it came with", 1, {}], dot = ["RED DOT", "Up quicker, clear view", 2, {tin = .82}], scope = ["LONG GLASS", "Zooms in close, slower up", 5, {zoom = 1.9, tin = 1.2}]},
	barrel = {std = ["STANDARD", "What it came with", 1, {}], long = ["LONG BARREL", "Reaches further, heavier", 3, {r0 = 1.3, r1 = 1.3, walk = .96}], hush = ["SILENCER", "Shots stay off their map, hits a bit softer", 4, {far = .88, dmg = .95}], heavy = ["HEAVY BARREL", "Hits harder, fires slower", 9, {dmg = 1.12, far = 1.12, gap = 1.12}]},
	grip = {std = ["STANDARD", "What it came with", 1, {}], stub = ["FOREGRIP", "A quarter less kick", 2, {kick = .75}], light = ["LIGHT STOCK", "Quicker up, quicker feet", 6, {tin = .75, walk = 1.05, kick = 1.1}]},
	mag = {std = ["STANDARD", "What it came with", 1, {}], big = ["BIG MAGAZINE", "Nearly half as many again", 3, {mag = 1.45, rel = 1.1}], fast = ["TAPED MAGS", "A quarter off every reload", 7, {rel = .74}]}}
const PRE := [["CLASS ONE", "m4", "pistol", {}, ["quick", "hands"]], ["CLASS TWO", "smg", "pistol", {}, ["quick", "hands"]], ["CLASS THREE", "shotgun", "pistol", {}, ["quick", "thick"]], ["CLASS FOUR", "ak", "pistol", {}, ["hands", "thick"]], ["CLASS FIVE", "sniper", "pistol", {}, ["hands", "eyes"]]]
static func built(id: String, fit: Dictionary) -> Dictionary: ## a gun with everything you've bolted to it
	var g: Dictionary = G_[id].duplicate()
	for sl in FIT:
		var f: Array = FIT[sl].get(fit.get(sl, FIT[sl].keys()[0]), FIT[sl].values()[0])
		for k in f[3]:
			if k == "mag": g[k] = int(ceilf(g[k] * f[3][k]))
			elif k == "zoom" and g.has("scope"): continue
			else: g[k] = g[k] * f[3][k]
	if fit.get("sight", "") == "dot" and g.has("scope"): g.erase("scope"); g.zoom = 1.6
	return g
const CAMO := {plain = ["Issue", Color.WHITE, 0], sand = ["Beach Hut", Color(1.9, 1.6, 1.05), 15], sea = ["Harbour", Color(.75, 1.5, 2.2), 40], red = ["Post Box", Color(2.4, .7, .6), 80], gold = ["Winner's", Color(3.4, 2.5, .8), 150]} # opened by kills with that gun
const STREAK := [["radar", 3, "SPOTTER", "Everyone on the map"], ["strike", 5, "AIR STRIKE", "Lands where you look"], ["drone", 8, "SENTRY DRONE", "Hunts for you"]]
static func need(lv: int) -> int: return 500 + lv * 220
