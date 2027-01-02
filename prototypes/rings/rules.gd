class_name RingRules
## Who meets what. Every crossing is at one of four places a quarter turn apart; a ring turned t times carries its place i to (i + t) % 4.
## Found by a search for layouts with no dead ends. The bot's part 1 searches this one again.
const START := [3, 1, 3]                 # inner, middle, outer ring. Solved when all are 0
const RIM_RAMPS := [0, 3]
const GAPS := [[0, 3], [0, 3], [0, 2]]   # ways through the lip at each ring's outer edge
const RAMPS := [1, 0, 2]                 # the way up from each ring to the one inside it
const CORE_GAP := 1
const BRIDGE_MID := 1                    # from the middle ring out to the knoll
const KNOLL := 1                         # on the outer ring. Holds the piece that frees the inner ring
const BRIDGE_OUT := 3                    # from the outer ring to the outcrop
const OUTCROP := 1                       # on the rim. Holds the piece that frees the middle ring

static func meets(i: int, t: int, j: int, u: int) -> bool: return posmod(i + t, 4) == posmod(j + u, 4)

## Any table turns any ring that is free. There are tables on the rim and on each ring.
## Everywhere that can be got to from a state: [place, inner, middle, outer, has middle's piece, has inner's piece]
static func next(s: Array) -> Array:
	var p: String = s[0]; var a: int = s[1]; var b: int = s[2]; var c: int = s[3]
	var out := []
	var go := func(q: String): out.append([q, a, b, c, s[4], s[5]])
	match p:
		"rim":
			for r in RIM_RAMPS:
				for g in GAPS[2]:
					if meets(g, c, r, 0): go.call("outer")
		"outer":
			go.call("rim")
			if meets(BRIDGE_OUT, c, OUTCROP, 0): go.call("outcrop")
			for g in GAPS[1]:
				if meets(RAMPS[2], c, g, b): go.call("middle")
		"outcrop":
			go.call("rim")
			out.append([p, a, b, c, 1, s[5]])
		"middle":
			go.call("outer")
			if meets(BRIDGE_MID, b, KNOLL, c): go.call("knoll")
			for g in GAPS[0]:
				if meets(RAMPS[1], b, g, a): go.call("inner")
		"knoll":
			go.call("outer")
			out.append([p, a, b, c, s[4], 1])
		"inner":
			go.call("middle")
			if meets(RAMPS[0], a, CORE_GAP, 0): go.call("core")
		"core": go.call("inner")
	if p in ["rim", "outer", "middle", "inner"]:
		for d in [1, 3]:
			out.append([p, a, b, (c + d) % 4, s[4], s[5]])
			if s[4]: out.append([p, a, (b + d) % 4, c, s[4], s[5]])
			if s[5]: out.append([p, (a + d) % 4, b, c, s[4], s[5]])
	return out
