class_name Bustle
extends RefCounted
## How busy the town is, by day of the week and time of day. 0 is nobody about, 1 is as busy as it gets.
## [hour, how busy] through one day; the small hours belong to the night before, so Friday night runs into Saturday morning.
const WORK := [[5.0, .05], [6.0, .20], [7.0, .48], [8.0, .86], [9.3, .80], [11.0, .88], [12.5, 1.0], [14.0, .86], [15.3, .98], [17.2, 1.0], [18.5, .76], [19.5, .52], [20.5, .38], [21.5, .27], [22.5, .17], [23.5, .10], [25.0, .05], [26.0, .03], [29.0, .05]]
const FRI := [[5.0, .05], [6.0, .20], [7.0, .48], [8.0, .86], [9.3, .80], [11.0, .90], [12.5, 1.0], [15.3, 1.0], [17.2, 1.0], [18.5, .90], [20.0, .94], [22.0, 1.0], [24.0, .92], [25.5, .70], [26.5, .50], [28.0, .14], [29.0, .06]]
const SAT := [[5.0, .06], [7.0, .16], [8.5, .46], [10.0, .84], [12.0, 1.0], [15.0, 1.0], [17.0, .90], [18.5, .84], [20.0, .95], [22.0, 1.0], [24.0, .95], [25.5, .74], [26.5, .52], [28.0, .15], [29.0, .06]]
const SUN := [[5.0, .06], [8.0, .15], [9.5, .42], [11.0, .72], [13.0, .88], [15.0, .82], [16.5, .62], [18.0, .42], [20.0, .26], [22.0, .13], [23.5, .07], [26.0, .03], [29.0, .05]]
## Cars keep slightly different hours: the school run, the drive home, taxis at chucking-out time.
const ROAD := {0: 1.0, 5: .9, 6: .75}
static func day_of(day: int, h: float) -> Array: # which evening this belongs to, and the hour counted from its morning
	return [posmod(day - 1, 7), h + 24.0] if h < 5.0 else [posmod(day, 7), h]
static func at(day: int, h: float) -> float:
	var q := day_of(day, h); var c: Array = FRI if q[0] == 4 else (SAT if q[0] == 5 else (SUN if q[0] == 6 else WORK)); var x: float = q[1]
	if x <= c[0][0]: return c[0][1]
	for i in range(1, c.size()): if x <= c[i][0]: return remap(x, c[i - 1][0], c[i][0], c[i - 1][1], c[i][1])
	return c[-1][1]
static func now(rain := 0.0) -> float: return at(G.weekday(), G.h()) * (1.0 - .38 * rain)
static func road(rain := 0.0) -> float: ## traffic never quite stops, and rain puts more people in cars
	var q := day_of(G.weekday(), G.h()); var b := at(G.weekday(), G.h()); return clampf((b * .92 + .05) * ROAD.get(int(q[0]), 1.0) * (.62 if q[1] > 20.0 else 1.0) + rain * .08, .06, 1.0)
static func out_out() -> bool: ## a Friday or Saturday night, with everybody dressed for it
	var q := day_of(G.weekday(), G.h()); return q[0] in [4, 5] and q[1] >= 19.0 and q[1] < 27.5
static func pull(busy: float) -> float: ## where people go: shops by day, the pubs on a weekend night, nowhere much otherwise
	if out_out(): return pow(busy, 1.35)
	var h := G.h(); return busy if h > 8.0 and h < 18.5 else pow(busy, .62)
static func word() -> String: var b := now(); return "Dead quiet" if b < .09 else ("Quiet" if b < .30 else ("Ticking over" if b < .60 else ("Busy" if b < .92 else "Heaving")))
