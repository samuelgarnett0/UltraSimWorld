class_name Prefs
extends RefCounted
## The settings list, the same from the title and from the phone. True if the player quit to the title.
static func run(w: World, title := false) -> bool:
	var at := 0
	while true:
		var S: Dictionary = G.settings; var on := func(b: bool) -> String: return "ON" if b else "OFF"
		var rows := [["music", {t = "MUSIC", right = "%d%%" % int(S.music * 100), bar = S.music}], ["sfx", {t = "SOUND", right = "%d%%" % int(S.sfx * 100), bar = S.sfx}], ["sens", {t = "CAMERA SPEED", right = "%.1f" % S.sens}],
			["quality", {t = "GRAPHICS", right = ["LOW", "MEDIUM", "HIGH"][int(S.quality)], sub = "LOW runs coolest, MEDIUM is the balance, HIGH is everything. Sets sharpness, shadows, crowds and smoothness"}], ["fps", {t = "SMOOTHNESS", right = "%d FPS" % int(S.fps), sub = "40 is easy on the battery. 120 will warm your phone up"}], ["cool", {t = "KEEP THE PHONE COOL", right = on.call(S.get("cool", true)), sub = "Eases off by itself before it gets hot, and rests when you do"}], ["meter", {t = "SHOW FRAME RATE", right = on.call(S.meter)}], ["shake", {t = "SCREEN SHAKE & BUZZ", right = on.call(S.shake)}]]
		rows.append(["autoaim", {t = "TARGETING", right = "AUTO" if S.get("autoaim", false) else "TAP", sub = "TAP: touch a person, door or car to choose it. AUTO: whoever is nearest is chosen for you. INTERACT does the rest"}])
		rows.append(["vgease", {t = "VIDEO GAMES", right = Vg.EASE[Vg.lvl()], sub = "How good the other lot are on your console. You can change it when you pause a game too"}])
		rows.append(["compass", {t = "COMPASS LINE", right = on.call(S.get("compass", false)), sub = "Which way you are facing, across the top. The map in the corner: tap for the big one, hold to zoom"}])
		rows.append(["face", {t = "AETHEL'S FACE", right = "NEW" if int(S.get("visage", 1)) == 1 else "FIRST", sub = "The redrawn face, or the one he started with"}])
		if FileAccess.file_exists("user://lastcrash.txt"): rows.append(["crash", {t = "LAST CRASH", sub = "What it was doing when it last closed itself"}])
		if not title: rows.push_front(["free", {t = "I'M STUCK", sub = "Puts you on the nearest clear pavement, or your car back on the road", col = UI.ACID}])
		if title: rows.append(["credits", {t = "CREDITS"}])
		else: rows.insert(6, ["trial", {t = "PHONE TEST", sub = "A minute and a half. Finds out what makes your phone warm. Unplug it first, then send me a picture of the last page"}]); rows.push_front(["save", {t = "SAVE NOW", sub = "Also saves by itself whenever you leave a building or sleep", col = UI.ACID}]); rows.append(["quit", {t = "QUIT TO TITLE", col = Color("ffc4c4")}])
		var i := await UI.menu("Settings", rows.map(func(r): return r[1]), {hue = UI.BLUE, at = at})
		if i < 0: return false
		at = i
		match rows[i][0]:
			"free":
				if Unstick.go(w): UI.toast("There you go."); return false
				UI.toast("Nowhere clear close by.", UI.CORAL)
			"save":
				if G.stars() > 0: UI.toast("Not with the police after you.", UI.CORAL)
				else: G.save(); UI.toast("Saved.")
			"music": S.music = 0.0 if S.music >= .99 else minf(1, snappedf(S.music + .2, .1))
			"sfx": S.sfx = 0.0 if S.sfx >= .99 else minf(1, snappedf(S.sfx + .2, .1))
			"sens": S.sens = .5 if S.sens >= 1.9 else S.sens + .25
			"quality": S.quality = (int(S.quality) + 1) % 3; S.fps = Pace.FPS[int(S.quality)]; w.quality(); Pace.me.fresh(); w.fill_streets() if w.live and not w.inside and not w.player.car else null
			"fps": S.fps = {30: 40, 40: 60, 60: 120, 120: 30}.get(int(S.fps), 60); w.quality()
			"cool": S.cool = not S.get("cool", true); w.quality()
			"meter": S.meter = not S.meter; w.quality()
			"shake": S.shake = not S.shake
			"autoaim": S.autoaim = not S.get("autoaim", false); w.aim.clear() if w and w.aim else null
			"vgease": S.vgease = (Vg.lvl() + 1) % 3
			"compass": S.compass = not S.get("compass", false)
			"face": S.visage = 1 - int(S.get("visage", 1)); if w and w.player and w.player.visible: w.player.dress()
			"crash": await UI.note("The last crash", FileAccess.get_file_as_string("user://lastcrash.txt"), UI.BLUE)
			"trial":
				if G.stars() > 0 or w.inside or w.player.car: UI.toast("Stand outside somewhere quiet first.", UI.CORAL)
				else: await Trial.run(w); await Trial.show(w)
			"credits": await UI.note("Credits", "Made with Godot Engine (MIT licence). Fonts: Anton, Barlow and Permanent Marker, open licences. Video game models by KayKit, Kenney, Quaternius and OpenGameArt artists. Card pictures are cut from icons by Lorc, Delapouite and others at game-icons.net (CC BY 3.0). Weymouth and everybody in it are made up. 18+: strong language, violence, drugs, crime and gambling. If gambling stops being fun in real life, GamCare is free on 0808 8020 133.")
			"quit":
				if await UI.yes("Quit?", "Your game saves first, unless the police are after you.", "QUIT", "STAY"):
					if G.stars() == 0: G.save()
					w.live = false; Main.quit_to_title.call_deferred(); return true
		G.save_settings(); Au.vol()
	return false
