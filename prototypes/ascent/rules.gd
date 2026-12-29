class_name Rules
## The puzzles of The Ascent, with no scenery. The game and the search for dead ends both use this.
##   pours: how many tanks of metal the level has    bridges: from, to, how it is made ("" from the channel; "cup" only from a wheel), and which ends have a lever
##   walks: places joined without a bridge            the rest: where each thing stands. H is the platform with the table.
const LEVELS := [
	{"pours": 1, "bridges": {"a1": ["H", "A", "", [0, 1]], "a2": ["A", "T", "", [0]]}, "walks": [], "piece": "T"},
	{"pours": 2, "bridges": {"b1": ["H", "A", "", [0, 1]], "bc": ["C", "D", "cup", [0]]}, "walks": [["A", "C"]], "piece": "D",
		"mould": "A", "cup": ["C", "bc"], "axle": "D"},
	{"pours": 3, "bridges": {"d1": ["H", "A", "", [0, 1]], "d2": ["A", "B", "", [0]], "dc": ["B", "T", "cup", [0]]}, "walks": [["H", "M"]], "piece": "T",
		"mould": "M", "cup": ["B", "dc"], "axle": "T"},
]
const FREE := ["take", "piece"]                    # not counted as moves

static func start(level := 0) -> Dictionary:
	var up := {}
	if level < LEVELS.size():
		for k in LEVELS[level].bridges: up[k] = false
	return {"level": level, "up": up, "wheel": "none", "axle": false, "gate": level < LEVELS.size() and not LEVELS[level].has("axle"), "piece": "there"}

static func total(q: Dictionary) -> int: return LEVELS[mini(q.level, LEVELS.size() - 1)].pours

static func spare(q: Dictionary) -> int:
	return total(q) - q.up.values().count(true) - int(q.wheel != "none") - int(q.axle)

static func can(what: String, q: Dictionary) -> bool:
	if q.level >= LEVELS.size(): return false
	var l: Dictionary = LEVELS[q.level]
	if l.bridges.has(what): return q.up[what] or l.bridges[what][2] != "cup" and spare(q) > 0
	match what:
		"cast": return l.has("mould") and q.wheel == "none" and spare(q) > 0
		"take": return q.wheel == "mould"
		"return": return q.wheel == "held"
		"cup": return q.wheel == "held" and l.has("cup") and not q.up[l.cup[1]]
		"fit": return q.wheel == "held" and l.has("axle") and not q.gate
		"piece": return q.piece == "there" and q.gate
		"mend": return q.piece == "held"
	return false

static func after(what: String, q: Dictionary) -> Dictionary:
	var n := q.duplicate(true)
	if q.up.has(what):
		n.up[what] = not q.up[what]
		return n
	match what:
		"cast": n.wheel = "mould"
		"take": n.wheel = "held"
		"return": n.wheel = "none"
		"cup": n.wheel = "none"; n.up[LEVELS[q.level].cup[1]] = true
		"fit": n.wheel = "none"; n.axle = true; n.gate = true
		"piece": n.piece = "held"
		"mend": return start(q.level + 1)
	return n

# ------------------------------------------------------------ the search

static func reach(from: String, q: Dictionary) -> Array:
	var l: Dictionary = LEVELS[q.level]
	var seen := [from]
	var i := 0
	while i < seen.size():
		for w in l.walks + l.bridges.keys().filter(func(k): return q.up[k]).map(func(k): return l.bridges[k]):
			for e in [[w[0], w[1]], [w[1], w[0]]]:
				if e[0] == seen[i] and not e[1] in seen: seen.append(e[1])
		i += 1
	seen.sort()
	return seen

## Everything that can be done from here: [what, where you stand to do it].
static func choices(at: String, q: Dictionary) -> Array:
	var l: Dictionary = LEVELS[q.level]
	var r := reach(at, q)
	var out := []
	for k in l.bridges:
		for e in l.bridges[k][3]:                               # a cup's bridge is drained from the cup's side only, or you could strand yourself
			if l.bridges[k][e] in r and can(k, q): out.append([k, l.bridges[k][e]])
	for w in [["mend", "H"], ["piece", l.piece], ["cast", l.get("mould", "-")], ["take", l.get("mould", "-")], ["return", l.get("mould", "-")],
			["cup", l.get("cup", ["-"])[0]], ["fit", l.get("axle", "-")]]:
		if w[1] in r and can(w[0], q): out.append(w)
	return out

## Every position a level can get into: {positions, stuck, fewest, path}. The path is a list of [what, where].
static func search(level: int) -> Dictionary:
	var first := ["H", start(level)]
	var name_of := func(p: Array) -> String: return str(reach(p[0], p[1])[0], p[1].up, p[1].wheel, p[1].axle, p[1].gate, p[1].piece)
	var cost := {name_of.call(first): 0}
	var via := {name_of.call(first): []}
	var back := {}
	var won := []
	var ring := [first]                                     # all the positions the same number of moves away, then the next
	var best := -1
	var path := []
	while not ring.is_empty():
		var next := []
		var i := 0
		while i < ring.size():
			var p: Array = ring[i]
			var me: String = name_of.call(p)
			i += 1
			for c in choices(p[0], p[1]):
				var price := 0 if c[0] in FREE else 1
				if c[0] == "mend":
					won.append(me)
					if best < 0 or cost[me] + 1 < best: best = cost[me] + 1; path = via[me] + [["mend", "H"]]
					continue
				var to := [c[1], after(c[0], p[1])]
				var it: String = name_of.call(to)
				if not back.has(it): back[it] = []
				back[it].append(me)
				if not cost.has(it) or cost[me] + price < cost[it]:
					cost[it] = cost[me] + price; via[it] = via[me] + [c]
					if price == 0: ring.append(to)
					else: next.append(to)
		ring = next
	var fine := {}
	while not won.is_empty():
		var w: String = won.pop_back()
		if fine.has(w): continue
		fine[w] = true
		won.append_array(back.get(w, []))
	return {"positions": cost.size(), "stuck": cost.size() - fine.size(), "fewest": best, "path": path}
