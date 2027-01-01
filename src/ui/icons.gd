class_name Icons
extends RefCounted
## Made by tools/art/icons.py. Where each icon sits on the sheet, and how to draw one.
const AT := {run = 0, jump = 1, sneak = 2, climb = 3, dodge = 4, hit = 5, fight = 6, swap = 7, phone = 8, enter = 9, exit = 10, shut = 11, talk = 12, pick = 13, rob = 14, window = 15, key = 16, lockpick = 17, knock = 18, car = 19, pet = 20, deal = 21, shop = 22, food = 23, drink = 24, work = 25, clock = 26, study = 27, list = 28, sleep = 29, wash = 30, gym = 31, cards = 32, dice = 33, wheel = 34, relax = 35, cook = 36, cash = 37, style = 38, hair = 39, heal = 40, trophy = 41, home = 42, deco = 43, biz = 44, music = 45, safe = 46, gas = 47, brake = 48, hand = 49, horn = 50, drift = 51, gun = 52, knife = 53, bat = 54, bar = 55, hanger = 56, bike = 57, bell = 58, boot = 59, smash = 60, wrench = 61, bus = 62, paper = 63, fuel = 64, mot = 65, stats = 66, eye = 67, map = 68, person = 69, people = 70, cog = 71, pack = 72, flag = 73, star = 74, laptop = 75, store = 76, today = 77, worm = 78, bolt = 79, batt = 80, tent = 81, mic = 82, laugh = 83, hands = 84, pad = 85, hood = 86, coat = 87, free = 88, leaf = 89, ammonite = 90, engine = 91, swimmer = 92, sights = 93}
const COLS := 8
const ROWS := 12
static func put(ci: CanvasItem, nm: String, c: Vector2, r: float, col := Color.WHITE) -> void:
	var i: int = AT.get(nm, 0); var t: Texture2D = preload("res://assets/ui/icons.png"); var s := 128.0
	ci.draw_texture_rect_region(t, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Rect2((i % COLS) * s, (i / COLS) * s, s, s), col)
