class_name Pack
extends RefCounted
## A pack of cards and what a hand is worth. A card is [1 to 13, suit 0 to 3]: hearts, diamonds, spades, clubs.
const HAND := ["HIGH CARD", "PAIR", "TWO PAIR", "THREE OF A KIND", "STRAIGHT", "FLUSH", "FULL HOUSE", "FOUR OF A KIND", "STRAIGHT FLUSH", "ROYAL FLUSH"]
static func shoe(n: int, r: RandomNumberGenerator) -> Array:
	var d := []
	for i in 52 * n: d.append([i % 13 + 1, i / 13 % 4])
	for i in range(d.size() - 1, 0, -1): var j := r.randi() % (i + 1); var t = d[i]; d[i] = d[j]; d[j] = t
	return d
static func total(h: Array) -> int:
	var t := 0; var a := 0
	for c in h: var v: int = c[0]; t += 11 if v == 1 else mini(v, 10); a += int(v == 1)
	while t > 21 and a > 0: t -= 10; a -= 1
	return t
static func soft(h: Array) -> bool:
	var t := 0; for c in h: t += mini(c[0], 10)
	return t != total(h)
static func bac(h: Array) -> int:
	var t := 0; for c in h: t += c[0] if c[0] < 10 else 0
	return t % 10
## five cards: [kind, then what breaks a tie]. Bigger beats smaller, left to right
static func five(h: Array) -> Array:
	var n := {}; for c in h: var v: int = 14 if c[0] == 1 else c[0]; n[v] = n.get(v, 0) + 1
	var k: Array = n.keys(); k.sort_custom(func(a, b): return n[a] > n[b] or (n[a] == n[b] and a > b)); var fl: bool = h.all(func(c): return c[1] == h[0][1]); var hi := -1
	if k.size() == 5: hi = k[0] if k[0] - k[4] == 4 else (5 if k == [14, 5, 4, 3, 2] else -1)
	if fl and hi > 0: return [9 if hi == 14 else 8, hi]
	if n[k[0]] == 4: return [7] + k
	if n[k[0]] == 3 and k.size() == 2: return [6] + k
	if fl: return [5] + k
	if hi > 0: return [4, hi]
	if n[k[0]] == 3: return [3] + k
	if n[k[0]] == 2: return [2 if k.size() == 3 else 1] + k
	return [0] + k
static func beats(a: Array, b: Array) -> int:
	for i in mini(a.size(), b.size()): if a[i] != b[i]: return 1 if a[i] > b[i] else -1
	return 0
static func best(h: Array) -> Array: ## the best five out of up to seven
	if h.size() <= 5: return five(h)
	var b := []
	for i in h.size(): for j in range(i + 1, h.size()):
		if h.size() == 6 and j != i + 1: continue
		var q := h.duplicate(); q.remove_at(j); if h.size() == 7: q.remove_at(i)
		if h.size() == 6: q = h.duplicate(); q.remove_at(i)
		var v := five(q); if b.is_empty() or beats(v, b) > 0: b = v
	if h.size() == 6: var q := h.slice(0, 5); var v := five(q); if beats(v, b) > 0: b = v
	return b
static func odds(mine: Array, board: Array, others: int, r: RandomNumberGenerator, tries := 60) -> float: ## how often this would win from here
	var d := shoe(1, r).filter(func(c): return not c in mine and not c in board); var w := 0.0
	for t in tries:
		for i in 5 - board.size() + others * 2: var j := r.randi_range(i, d.size() - 1); var x = d[i]; d[i] = d[j]; d[j] = x
		var b := board + d.slice(0, 5 - board.size()); var me := best(mine + b); var at := 5 - board.size(); var ok := 1.0
		for o in others: var c := beats(me, best(d.slice(at + o * 2, at + o * 2 + 2) + b)); ok = 0.0 if c < 0 else (minf(ok, .5) if c == 0 else ok)
		w += ok
	return w / tries
const PAIRS := {1: "ACES", 11: "JACKS", 12: "QUEENS", 13: "KINGS", 14: "ACES", 6: "SIXES"}
static func call_(v: Array) -> String: ## "PAIR OF JACKS"
	var nm := func(n: int) -> String: return PAIRS.get(n, str(n) + "S")
	match v[0]:
		0: return {14: "ACE", 13: "KING", 12: "QUEEN", 11: "JACK"}.get(v[1], str(v[1])) + " HIGH"
		1: return "PAIR OF " + nm.call(v[1])
		2: return "%s AND %s" % [nm.call(v[1]), nm.call(v[2])]
		3: return "THREE " + nm.call(v[1])
		6: return "%s FULL OF %s" % [nm.call(v[1]), nm.call(v[2])]
		7: return "FOUR " + nm.call(v[1])
	return HAND[v[0]]
