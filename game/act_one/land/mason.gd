class_name Mason extends RefCounted
## Lays walls one stone at a time, so a ruin has a ragged edge, open joints and real thickness.
var b := Batch.new()
var solid := []                  # [size, position, rotation]: simple shapes to walk into
var rng := RandomNumberGenerator.new()
var fine := true                 # worn corners; the table and the far hill make do with plain ones
static var _kit := {}

static func start(seed_: int, fine_: bool) -> Mason:
	var m := Mason.new()
	m.rng.seed = seed_; m.fine = fine_
	return m

static func _stones(f: bool) -> Array:
	if _kit.has(f): return _kit[f]
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var out := []
	for k in 10:
		var at := {}
		for c in 8:
			var s := Vector3(1 if c & 1 else -1, 1 if c & 2 else -1, 1 if c & 4 else -1)
			var p := s * 0.5 + Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)) * 0.035
			for ax in 3:
				var q := p
				for o in 3: if o != ax: q[o] -= s[o] * r.randf_range(0.05, 0.1)
				at[Vector2i(c, ax)] = [q, _axis(ax, s[ax])]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tri := func(x, y, z):
			var l := [at[x], at[y], at[z]]
			var g: Vector3 = (l[2][0] - l[0][0]).cross(l[1][0] - l[0][0])
			if g.dot(l[0][0] + l[1][0] + l[2][0]) < 0.0: l = [l[0], l[2], l[1]]
			for q in l: st.set_normal(q[1]); st.add_vertex(q[0])
		for ax in 3:
			var o := 1 << ((ax + 1) % 3)
			var u := 1 << ((ax + 2) % 3)
			for s in [0, 1 << ax]:
				tri.call(Vector2i(s, ax), Vector2i(s | o, ax), Vector2i(s | o | u, ax)); tri.call(Vector2i(s, ax), Vector2i(s | o | u, ax), Vector2i(s | u, ax))
			if not f: continue
			for c in [0, o, u, o | u]:          # the four edges running along this axis
				var a1 := (ax + 1) % 3
				var a2 := (ax + 2) % 3
				var e: int = c | (1 << ax)
				tri.call(Vector2i(c, a1), Vector2i(e, a1), Vector2i(e, a2)); tri.call(Vector2i(c, a1), Vector2i(e, a2), Vector2i(c, a2))
		if f:
			for c in 8: tri.call(Vector2i(c, 0), Vector2i(c, 1), Vector2i(c, 2))
		st.index()
		out.append(st.commit())
	_kit[f] = out
	return out

static func _axis(ax: int, s: float) -> Vector3:
	var v := Vector3.ZERO
	v[ax] = s
	return v

func stone(xf: Transform3D, size: Vector3, m: Material = null) -> void:
	b.add(_stones(fine)[rng.randi() % 10], Transform3D(xf.basis * Basis.from_scale(size), xf.origin), m if m else Valley.hewn[rng.randi() % 3])

func block(xf: Transform3D, size: Vector3) -> void:
	solid.append([size, xf.origin, xf.basis.get_euler()])

func rand(a: float, c: float) -> float: return rng.randf_range(a, c)

func tumble(p: Vector3, s: float, m: Material = null) -> void:
	stone(Transform3D(Basis.from_euler(Vector3(rand(-0.5, 0.5), rand(0, TAU), rand(-0.5, 0.5))), p), Vector3(s * rand(0.9, 1.6), s * rand(0.6, 0.9), s * rand(0.8, 1.2)), m)

## A wall centred on xf, running along its x and rising along its y.
## high: Callable(x) -> how tall it still stands. gaps: Callable(y) -> [[from, to], ...] left open at that height.
## deep: if the wall is thicker than one stone, its full thickness.
func wall(xf: Transform3D, length: float, thick: float, high: Callable, size: Vector2, gaps := Callable(), from := -0.9, deep := 0.0, bar := true) -> void:
	var most := 0.0
	for k in 41: most = maxf(most, high.call((k / 40.0 - 0.5) * length))
	var y := from
	var row := 0
	while y < most:
		var h := size.y * rand(0.75, 1.3)
		var open := []
		if gaps.is_valid(): open = gaps.call(y + h * 0.5)
		var spans := []
		var x0 := -length / 2
		for g in open:
			if g[0] > x0 + 0.05: spans.append([x0, g[0]])
			x0 = maxf(x0, g[1])
		if x0 < length / 2 - 0.05: spans.append([x0, length / 2])
		for s in spans:
			var x: float = s[0]
			var first := true
			while x < s[1] - 0.01:
				var w := size.x * (rand(0.5, 1.0) if rng.randf() < 0.6 else rand(1.0, 1.75))
				if first and row % 2: w *= 0.55
				if s[1] - x - w < size.x * 0.4: w = s[1] - x
				var mid := x + w / 2
				if y + h * 0.7 < high.call(mid):
					var loose: bool = y + h * 2.0 > high.call(mid)
					var last: bool = x + w >= s[1] - 0.01
					var turn := Basis.from_euler(Vector3(rand(-0.04, 0.04), rand(-0.09, 0.09), rand(-0.05, 0.05)) * (1.6 if loose else 0.35))
					var full := Vector3(w + 0.012, h + 0.012, thick + rand(-0.09, 0.05) * minf(1.0, thick * 1.6))
					if deep <= 0.0: stone(xf * Transform3D(turn, Vector3(mid, y + h / 2, 0)), full)
					elif first or last or loose:
						for k in 3: stone(xf * Transform3D(turn, Vector3(mid, y + h / 2, (k - 1) * deep / 3.0)), Vector3(full.x, full.y, deep / 3.0 + rand(0.0, 0.1)))
					else:
						for k in [-1.0, 1.0]: stone(xf * Transform3D(turn, Vector3(mid, y + h / 2, k * (deep - thick) / 2)), full)
				first = false
				x += w
		y += h
		row += 1
	if not bar: return
	var n := maxi(1, roundi(length / 0.9))
	for k in n:         # something to bump into, column by column
		var mid := ((k + 0.5) / n - 0.5) * length
		var up: float = high.call(mid)
		var lo := from
		var yy := from
		while yy < up + 0.3:
			var shut := true
			if gaps.is_valid():
				for g in gaps.call(yy + 0.15): if mid > g[0] and mid < g[1]: shut = false
			if not shut or yy + 0.3 >= up + 0.3:
				var hi := minf(yy, up)
				if hi > lo + 0.2: block(xf * Transform3D(Basis(), Vector3(mid, (lo + hi) / 2, 0)), Vector3(length / n, hi - lo, maxf(thick, deep)))
				lo = yy + 0.3
			yy += 0.3

## Four walls leaning inwards, up to wherever high(x, z) says they have broken off.
func tower(foot: float, head: float, tall: float, thick: float, high: Callable, size: Vector2, gaps := Callable(), from := -3.0, bands := []) -> void:
	var y := from
	var row := 0
	while y < tall:
		var h := size.y * rand(0.9, 1.1)
		var half := lerpf(foot, head, clampf(y / tall, 0, 1)) / 2 + (0.35 if y < 1.2 else 0.0)
		var band := false
		for q in bands: if y <= q and y + h > q: band = true
		for s in 4:
			var bs := Basis(Vector3.UP, s * PI / 2)
			var len := half * 2 - (thick if (row + s) % 2 else 0.0)
			var x := -len / 2
			while x < len / 2 - 0.01:
				var w := size.x * rand(0.7, 1.3)
				if len / 2 - x - w < size.x * 0.45: w = len / 2 - x
				var mid := x + w / 2
				x += w
				var p := bs * Vector3(mid, 0, half - thick / 2)
				if y + h * 0.7 > high.call(p.x, p.z): continue
				if gaps.is_valid() and gaps.call(s, mid, y + h / 2): continue
				var out := 0.28 if band else rand(-0.05, 0.05)
				stone(Transform3D(bs * Basis.from_euler(Vector3(rand(-0.02, 0.02), rand(-0.03, 0.03), rand(-0.015, 0.015))), p + bs * Vector3(0, y + h / 2, out / 2)), Vector3(w + 0.015, h + 0.015, thick + absf(out)), Valley.pale if band else null)
		y += h
		row += 1

func heap(c: Vector3, r: float, n: int, s: float, ground := Callable()) -> void:
	for k in n:
		var a := rand(0, TAU)
		var d := r * sqrt(rng.randf()) * rand(0.5, 1.0)
		var z := rand(0.4, 1.0) * s * (1.25 - 0.6 * d / r)
		var p := c + Vector3(cos(a) * d, 0, sin(a) * d)
		if ground.is_valid(): p.y = ground.call(p.x, p.z)
		tumble(p + Vector3(0, z * 0.2 + 0.45 * s * maxf(0.0, 1.0 - d / r * 1.4) * rng.randf(), 0), z)

func beam(a: Vector3, c: Vector3, w: float, m: Material) -> void:
	var xf := Transform3D(Basis.looking_at((c - a).normalized(), Vector3.UP if absf((c - a).normalized().y) < 0.95 else Vector3.RIGHT), (a + c) / 2)
	stone(xf, Vector3(w, w * 1.15, a.distance_to(c)), m)
	block(xf, Vector3(w, w, a.distance_to(c)))

# ------------------------------------------------------------ the buildings

static func timber() -> Material:
	if not _kit.has("wood"): _kit["wood"] = Kit.stone(Color(0.32, 0.22, 0.15), 0.9, 0.7, 0.0, false, Vector2.ZERO, 0.02, 0.9)
	return _kit["wood"]

static func slate() -> Material:
	if not _kit.has("slate"): _kit["slate"] = Kit.stone(Color(0.17, 0.175, 0.19), 0.5, 0.8, 0.0, false, Vector2.ZERO, 0.02, 0.8)
	return _kit["slate"]

## A cottage the lake once covered: gables front and back, a hearth, and as much wall as the water left.
func house(k: int, w: float, d: float) -> void:
	var n := Valley._n
	var harm := 0.7 + 1.7 * fmod(k * 0.618, 1.0)
	var worn := func(full: float, x: float, s: float) -> float: return clampf(full - harm * (0.55 + 2.4 * n.get_noise_2d(x * 9.0 + k * 53.0, s * 71.0)), 0.5, full)
	var gable := func(x: float) -> float: return 2.7 + 2.3 * (1.0 - absf(x) / (w / 2))
	var back := func(x: float) -> float: return maxf(worn.call(gable.call(x), x, 1.0), 2.5 if k == 0 else 1.2)
	var front := func(x: float) -> float: return maxf(worn.call(gable.call(x), x, 2.0), 3.1 if absf(x) < 1.7 else 0.7)
	var door := func(y: float) -> Array: return [[-0.85, 0.85]] if y < 2.4 else []
	var S := Vector2(0.54, 0.26)
	wall(Transform3D(Basis(), Vector3(0, 0, -d / 2)), w, 0.62, back, S)
	wall(Transform3D(Basis(), Vector3(0, 0, d / 2)), w, 0.62, front, S, door)
	stone(Transform3D(Basis(), Vector3(0, 2.58, d / 2)), Vector3(2.7, 0.38, 0.8), Valley.pale)
	stone(Transform3D(Basis(), Vector3(0, 0.0, d / 2 + 0.25)), Vector3(1.9, 0.22, 1.1), Valley.pale)          # doorstep
	for s in [-1.0, 1.0]:
		var up := func(x: float) -> float: return worn.call(2.7, x, 3.0 + s)
		var pane := func(y: float) -> Array: return [[-0.5, 0.5]] if y > 1.05 and y < 2.05 else []
		wall(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(w / 2 * s, 0, 0)), d - 0.5, 0.62, up, S, pane)
		if up.call(-0.6) > 2.2 and up.call(0.6) > 2.2: stone(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(w / 2 * s, 2.15, 0)), Vector3(1.6, 0.26, 0.74), Valley.pale)
	# hearth and chimney
	var cx := -w * 0.2
	stone(Transform3D(Basis(), Vector3(cx, 0.2, -d / 2 + 0.9)), Vector3(2.2, 0.7, 1.2), Valley.pale)
	block(Transform3D(Basis(), Vector3(cx, 0.2, -d / 2 + 0.9)), Vector3(2.2, 0.7, 1.2))
	var tall := 4.2 + 1.9 * fmod(k * 0.37, 1.0)
	var y := -0.9
	while y < tall:
		for q in [-0.36, 0.36]: stone(Transform3D(Basis(Vector3.UP, rand(-0.05, 0.05)), Vector3(cx + q, y + 0.17, -d / 2 - 0.42)), Vector3(0.74, 0.355, 0.95 + rand(-0.08, 0.08)))
		y += 0.345
	block(Transform3D(Basis(), Vector3(cx, tall / 2, -d / 2 - 0.42)), Vector3(1.45, tall, 0.95))
	# what is left of the roof
	if k % 3 != 1:
		var s := 1.0 if k % 2 else -1.0
		beam(Vector3(s * (w / 2 - 0.5), 0.1, -d * 0.05), Vector3(s * (w / 2 - 0.9) * 0.4, 3.3, -d / 2 + 0.2), 0.2, timber())
		beam(Vector3(s * (w / 2 - 1.3), 0.08, -d * 0.22), Vector3(s * (w / 2 - 0.1), 1.9, -d * 0.38), 0.17, timber())

## The broken tower: hollow, square, with one corner still standing to its full height.
func keep() -> void:
	var n := Valley._n
	var high := func(x: float, z: float) -> float: return 18.5 + 12.5 * smoothstep(-0.1, 1.0, (-x * 0.8 + z * 0.6) / 5.0) + 6.0 * n.get_noise_2d(x * 9.0, z * 9.0)
	var slit := func(s: int, x: float, y: float) -> bool: return absf(x) < 0.45 and (absf(y - 5.5 - s) < 1.3 or absf(y - 13.5 + s) < 1.3)
	tower(10.0, 7.4, 31.0, 1.15, high, Vector2(1.15, 0.58), slit, -3.0, [7.6, 15.4])
	b.box(Vector3(6.6, 19, 6.6), Vector3(0, 7.0, 0), Valley.masonry)
	heap(Vector3(0, 16.4, 0), 3.2, 26, 1.1)
	heap(Vector3(3.0, -1.6, 7.4), 4.0, 34, 1.15, func(x, z): return -0.026 * x * x * 0.6 - 0.35)
	block(Transform3D(Basis(), Vector3(0, 7.5, 0)), Vector3(9.8, 21, 9.8))

## The arch: two piers, a ring of cut stones, and a wall above that has begun to go at one end.
func arch() -> void:
	var n := Valley._n
	var R := 6.2
	var spring := 10.6
	var high := func(x: float) -> float: return 22.6 - 5.5 * smoothstep(5.5, 11.5, x) + 2.6 * n.get_noise_2d(x * 8.0, 7.0)
	var gap := func(y: float) -> Array:
		var g := R if y < spring else (sqrt(maxf(0.0, R * R - pow(y - spring, 2.0))) if y < spring + R else 0.0)
		return [[-g, g]] if g > 0.3 else []
	wall(Transform3D(), 21.8, 1.3, high, Vector2(1.2, 0.62), gap, -3.2, 5.4, false)
	for s in [-1.0, 1.0]:
		b.box(Vector3(3.6, 19, 3.4), Vector3(8.5 * s, 6.8, 0), Valley.masonry)
		block(Transform3D(Basis(), Vector3(8.55 * s, 7.5, 0)), Vector3(4.7, 21, 5.5))
		for k in 3: stone(Transform3D(Basis(), Vector3(8.5 * s, spring - 0.1, (k - 1) * 2.05)), Vector3(5.5, 0.6, 2.06), Valley.pale)
		for k in 3: stone(Transform3D(Basis(), Vector3(8.5 * s, -1.2, (k - 1) * 2.3)), Vector3(5.8, 1.3, 2.3))
	b.box(Vector3(14, 1.6, 3.4), Vector3(-1.5, 18.9, 0), Valley.masonry)
	for k in 17:
		var a := PI * (k + 0.5) / 17.0
		for q in 3: stone(Transform3D(Basis(Vector3.BACK, a - PI / 2), Vector3(cos(a) * (R + 0.62), spring + sin(a) * (R + 0.62), (q - 1) * 1.98)), Vector3(1.2, 1.36 + (0.35 if k == 8 else 0.0), 1.98), Valley.pale)
	heap(Vector3(12.0, -2.8, 3.0), 3.0, 22, 1.0, func(x, _z): return -0.028 * x * x * 0.6 - 0.3)
	block(Transform3D(Basis(), Vector3(0, 20, 0)), Vector3(21, 4.6, 5.5))

## A single leaning stone, shaped once and then weathered for a very long time.
func monolith(xf: Transform3D, size: Vector3, sid: float) -> void:
	var n := Valley._n
	var seg := 56 if fine else 28
	var rows := 90 if fine else 36
	var am := Valley.grid(seg + 1, rows + 5, func(i: int, j: int):
		var v := clampf((j - 0.0) / rows, 0.0, 1.0)
		var shut := clampf((j - rows) / 4.0, 0.0, 1.0)
		var a := (i % seg) * TAU / seg
		var c := cos(a)
		var s := sin(a)
		var k := pow(pow(absf(c), 5.0) + pow(absf(s), 5.0), -0.2)
		var taper := lerpf(1.0, 0.72, pow(v, 1.4)) * (1.0 - shut)
		var y := v * size.y
		var p := Vector3(c * k * size.x / 2, y, s * k * size.z / 2)
		var chip := n.get_noise_3d(p.x * 9.0 + sid, y * 3.0, p.z * 9.0) * 0.75 + n.get_noise_3d(p.x * 30.0, y * 14.0 + sid, p.z * 30.0) * 0.22
		chip -= 0.9 * smoothstep(0.22, 0.4, n.get_noise_3d(p.x * 5.0 + sid * 3.0, y * 2.0, p.z * 5.0 + 90.0))
		for g in [0.52, 0.56, 0.60]: chip -= 0.16 * smoothstep(0.012, 0.004, absf(v - g))          # three cut lines, nearly gone
		var o := Vector3(c * k, 0, s * k).normalized() * chip * (1.0 - shut)
		return Vector3(p.x * taper, y + (c * 0.9 - s * 0.6 + n.get_noise_2d(c * 20 + sid, s * 20) * 2.0) * smoothstep(0.75, 1.0, v), p.z * taper) + o)
	b.add(am, xf, Valley.pale)
	block(xf * Transform3D(Basis(), Vector3(0, size.y / 2, 0)), size * Vector3(0.95, 1, 0.95))

func pair() -> void:
	for s in [-1.0, 1.0]:
		var bs := Basis.from_euler(Vector3(0.03, 0.1 * s, -0.05 * s))
		monolith(Transform3D(bs, Vector3(6.6 * s, -3.0, 0)), Vector3(5.4, 28.0 + 2.5 * s, 4.0), 40.0 * s)
	heap(Vector3(0, -0.4, 1.0), 4.0, 14, 0.8)

## Stone faces, a pitched slate roof and a chimney for a house still in use. The walls inside are plain boxes.
func hut(w: float, d: float, h: float) -> void:
	var rise := 2.2
	var S := Vector2(0.62, 0.3)
	var gable := func(x: float) -> float: return h + rise * (1.0 - absf(x) / (w / 2 + 0.3)) + 0.28
	var door := func(y: float) -> Array: return [[-1.4, 1.4]] if y < 3.1 else []
	wall(Transform3D(Basis(), Vector3(0, 0, d / 2 + 0.3)), w + 0.9, 0.5, gable, S, door, 0.0, 0.0, false)
	wall(Transform3D(Basis(), Vector3(0, 0, -d / 2 - 0.3)), w + 0.9, 0.5, gable, S, Callable(), 0.0, 0.0, false)
	for s in [-1.0, 1.0]: wall(Transform3D(Basis(Vector3.UP, PI / 2), Vector3((w / 2 + 0.3) * s, 0, 0)), d + 0.3, 0.5, func(_x): return h + 0.1, S, Callable(), 0.0, 0.0, false)
	stone(Transform3D(Basis(), Vector3(0, 3.36, d / 2 + 0.34)), Vector3(4.4, 0.52, 0.72), Valley.pale)
	for s in [-1.0, 1.0]:
		for k in 7: stone(Transform3D(Basis(), Vector3((1.4 + (0.34 if k % 2 else 0.22)) * s, 0.22 + k * 0.44, d / 2 + 0.34)), Vector3(0.68 if k % 2 else 0.44, 0.45, 0.66), Valley.pale)
	var run := w / 2 + 0.85
	var slope := rise / (w / 2 + 0.3)
	var a := atan(slope)
	var long := run / cos(a)
	var peak := h + rise + 0.2
	for s in [-1.0, 1.0]:
		var bs := Basis(Vector3.BACK, -a * s)
		var mid := Vector3(run / 2 * s, peak - run / 2 * slope, 0)
		b.box(Vector3(long, 0.12, d + 1.5), mid, timber(), Vector3(0, 0, -a * s))
		block(Transform3D(bs, mid), Vector3(long, 0.2, d + 1.5))
		var rows := int(long / 0.42)
		for k in rows:
			var x := -(d + 1.7) / 2 - rand(0.0, 0.3)
			while x < (d + 1.7) / 2:
				var ww := rand(0.38, 0.72)
				var down := (k + 0.6) * long / rows
				stone(Transform3D(bs * Basis.from_euler(Vector3(rand(-0.02, 0.02), rand(-0.03, 0.03), 0.09 * s)), Vector3(down * cos(a) * s, peak - down * sin(a) + 0.13, x + ww / 2)), Vector3(0.66, 0.05, ww - 0.012), slate())
				x += ww
	for k in int((d + 1.6) / 0.6): stone(Transform3D(Basis(Vector3.RIGHT, rand(-0.02, 0.02)), Vector3(0, peak + 0.16, -(d + 1.6) / 2 + (k + 0.5) * 0.6)), Vector3(0.5, 0.26, 0.61), Valley.pale)
	for z in [-0.3, 0.3]: stone(Transform3D(Basis(), Vector3(0, h - 0.12, z * d)), Vector3(w - 0.6, 0.26, 0.24), timber())
	var y := h - 0.4
	while y < peak + 1.5:
		for q in [-0.27, 0.27]: stone(Transform3D(Basis(Vector3.UP, rand(-0.05, 0.05)), Vector3(-w * 0.26 + q, y, -d / 2 + 0.55)), Vector3(0.56, 0.3, 0.8 + rand(-0.06, 0.06)))
		y += 0.29
	stone(Transform3D(Basis(), Vector3(-w * 0.26, y - 0.05, -d / 2 + 0.55)), Vector3(1.35, 0.16, 1.05), Valley.pale)

## The great shaft tower: dressed courses, bands, and a crown the weather has got into.
func shaft(door: float) -> void:
	var gap := func(s: int, x: float, y: float) -> bool: return s == 1 and absf(x) < 1.8 and y > door - 1.0 and y < door + 3.6
	tower(14.7, 14.7, 47.0, 0.6, func(_x, _z): return 99.0, Vector2(1.5, 0.8), gap, -16.0, [9.0, 20.0, 31.0, 43.5])
	var n := Valley._n
	tower(16.6, 16.6, 52.0, 0.9, func(x, z): return 49.6 + 7.0 * n.get_noise_2d(x * 5.0, z * 5.0 + 20.0) + (0.9 if fmod(absf(x + z) + 0.7, 2.8) < 1.5 else 0.0), Vector2(1.1, 0.62), Callable(), 47.0)
	heap(Vector3(0, 48.5, 0), 6.0, 40, 1.0)
	stone(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(7.12, door + 4.05, 0)), Vector3(5.2, 0.85, 0.8), Valley.pale)

func belfry() -> void:
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var y := -2.5
			while y < 14.6:
				var fat := 1.95 if y < 0.6 else 1.5
				stone(Transform3D(Basis(Vector3.UP, rand(-0.06, 0.06)), Vector3(3 * sx, y + 0.3, 3 * sz)), Vector3(fat + rand(-0.06, 0.06), 0.615, fat + rand(-0.06, 0.06)))
				y += 0.6
			block(Transform3D(Basis(), Vector3(3 * sx, 6, 3 * sz)), Vector3(1.6, 17.5, 1.6))
			stone(Transform3D(Basis(), Vector3(3 * sx, 14.9, 3 * sz)), Vector3(2.1, 0.5, 2.1), Valley.pale)
	# round heads between the posts
	for s in 4:
		var bs := Basis(Vector3.UP, s * PI / 2)
		for k in 9:
			var a := PI * (k + 0.5) / 9.0
			stone(Transform3D(bs * Basis(Vector3.BACK, a - PI / 2), bs * Vector3(cos(a) * 2.35, 13.6 + sin(a) * 2.35, 3.0)), Vector3(0.85, 0.75, 1.25), Valley.pale)
		wall(Transform3D(bs, bs * Vector3(0, 0, 3.0)), 7.2, 1.2, func(_x): return 17.4, Vector2(0.9, 0.48), func(y): return [[-1.0, 1.0]] if y < 15.9 else [], 15.0, 0.0, false)
	for k in 7:         # stepped slates
		var w := 8.6 - k * 1.15
		for s in 4:
			var bs := Basis(Vector3.UP, s * PI / 2)
			var c := maxi(1, int(w / 0.95))
			for i in c: stone(Transform3D(bs * Basis.from_euler(Vector3(0.45, 0, 0)), bs * Vector3((i + 0.5) / c * w - w / 2, 17.75 + k * 0.52, w / 2 - 0.55)), Vector3(w / c + 0.02, 0.14, 1.35), slate())
	beam(Vector3(-3.2, 15.7, 0), Vector3(3.2, 15.7, 0), 0.5, timber())
	block(Transform3D(Basis(), Vector3(0, 18, 0)), Vector3(8, 3, 8))
