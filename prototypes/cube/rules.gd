class_name CubeRules
## The cube as numbers. Each block is only ever turned about the middle, so how it is turned also says where it is.
## A state is one number per block, out of the 24 ways a cube can be turned. Turning all of it together changes nothing that matters.

static var homes: Array = []                    # every block but the one in the middle, as (-1 to 1, each way)
static var ways: Array = []                     # the 24 turnings
static var mul: Array = []                      # mul[a][b]: b first, then a
static var inv: Array = []
static var goes: Array = []                     # goes[way][block]: where that puts it
static var far := {}                            # how many turns from solved, as far as MOST
const MOST := 3

static func setup() -> void:
	if not homes.is_empty(): return
	for x in [-1, 0, 1]: for y in [-1, 0, 1]: for z in [-1, 0, 1]:
		if x != 0 or y != 0 or z != 0: homes.append(Vector3i(x, y, z))
	var q := [Basis()]
	while not q.is_empty():
		var b: Basis = q.pop_front()
		if _find(b) >= 0: continue
		ways.append(b)
		for a in 3: q.append(square(Basis(axis(a), PI / 2) * b))
	for a in 24:
		var row := []
		for b in 24:
			row.append(_find(square(ways[a] * ways[b])))
			if row[-1] == 0: inv.append(b)
		mul.append(row)
		goes.append(homes.map(func(h: Vector3i): return Vector3i((ways[a] * Vector3(h)).round())))
	# outwards from solved
	var now := [solved()]; far[key(now[0])] = 0
	for n in range(1, MOST + 1):
		var next := []
		for s in now: for m in moves():
			var t := turn(s, m[0], m[1], m[2]); var k := key(t)
			if far.has(k): continue
			far[k] = n; next.append(t)
		now = next

static func axis(a: int) -> Vector3:
	var v := Vector3.ZERO; v[a] = 1.0
	return v
static func square(b: Basis) -> Basis: return Basis(b.x.round(), b.y.round(), b.z.round())
static func _find(b: Basis) -> int:
	for i in ways.size():
		if ways[i].is_equal_approx(b): return i
	return -1
static func way(a: int, d: int) -> int: return _find(square(Basis(axis(a), d * PI / 2)))
static func moves() -> Array:
	var m := []
	for a in 3: for l in [-1, 0, 1]: for d in [1, -1]: m.append([a, l, d])
	return m
static func solved() -> PackedByteArray:
	var s := PackedByteArray(); s.resize(homes.size())
	return s
## Turn layer l (-1 to 1) about an axis, a quarter either way
static func turn(s: PackedByteArray, a: int, l: int, d: int) -> PackedByteArray:
	var t := s.duplicate(); var w: Array = mul[way(a, d)]
	for i in s.size():
		if goes[s[i]][i][a] == l: t[i] = w[s[i]]
	return t
## The whole cube's own turning is taken out, and so is a middle tile's turning on the spot, which can't be seen.
static func key(s: PackedByteArray) -> String:
	var back: Array = mul[inv[s[-1]]]; var k := PackedByteArray()
	for i in s.size():
		var w: int = back[s[i]]; var h: Vector3i = homes[i]
		if absi(h.x) + absi(h.y) + absi(h.z) == 1:
			var g: Vector3i = goes[w][i]; w = 100 + (g.x + 1) * 9 + (g.y + 1) * 3 + g.z + 1
		k.append(w)
	return k.hex_encode()
static func left(s: PackedByteArray) -> int: return far.get(key(s), MOST + 1)
