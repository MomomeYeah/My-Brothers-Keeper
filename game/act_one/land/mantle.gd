class_name Mantle extends RefCounted
## The ground that lies over each ridge: one unbroken landform, with cliffs, gullies and ledges.
## Underneath are the three moving parts, which nobody sees until the ground breaks up and slides away.
const LOW := -48.0
const HALF := 16                 # points from the middle of the top to its edge
const DOWN := 46                 # and from there to the foot of the cliff
const BRIM := 0.86
const NOSE := 12.0              # how far back the blunt front end takes to reach full width

## Ridges are 0 to 3; the west ridge is 4. `mark` is where its building stands, `path` where people walk.
static func spec(id: int) -> Dictionary:
	if id == 4: return {"l": 117.0, "mark": 85.0, "path": 56.0, "sid": 77.0}
	var l: float = Valley.LEN[id]
	return {"l": l, "mark": l * 0.45 + 10.0, "path": 71.0, "sid": id * 31.0}

## 0 where the ground must stay as it is, for a path or a building, up to 1 where it may do as it likes.
static func wild(q: Dictionary, t: float) -> float:
	return smoothstep(q.path, q.path + 10.0, t) * smoothstep(13.0, 21.0, absf(t - q.mark))

## The end that faces the Hollow: a broad bluff with a broken edge, up to where the paths begin.
static func _bluff(q: Dictionary, t: float) -> float: return 0.0 if q.l == 117.0 else 1.0 - smoothstep(19.0, 26.0, t)

static func _end(q: Dictionary, t: float) -> float:
	var e := minf(clampf(t / NOSE, 0, 1), clampf((q.l - t) / 24.0, 0, 1))
	return sqrt(clampf(1.0 - pow(1.0 - e, 2.2), 0.0, 1.0))

static func _wide(q: Dictionary, t: float) -> float:
	var f := wild(q, t)
	return Valley.RX * _end(q, t) * (lerpf(1.0, 0.9, smoothstep(q.l * 0.4, q.l, t)) - f * 0.16 * clampf(0.4 + 1.6 * Valley._n.get_noise_2d(t * 1.6, q.sid * 9.0), 0, 1))

## The top of the ground, u running from -1 to 1 across it.
static func top(q: Dictionary, t: float, u: float) -> Vector3:
	var f := wild(q, t)
	var n := Valley._n
	var y := Valley.RY * (sqrt(maxf(0.0, 1.0 - u * u)) - 1.0) * lerpf(0.5, 1.0, smoothstep(10.0, 19.0, absf(t - q.mark))) * (1.0 - 0.72 * _bluff(q, t))
	y += f * (1.0 - u * u) * (4.2 * n.get_noise_2d(t * 1.1 + q.sid * 5.0, u * 14.0) + 1.3 * n.get_noise_2d(t * 4.5, u * 75.0 + q.sid))
	y -= 2.0 * smoothstep(q.l * 0.72, q.l, t) + (9.0 if t > 20.0 else 3.0) * (1.0 - _end(q, t))
	var r := minf(1.0, absf(u) / BRIM)
	var d := _brow(q, t, 1.0 if u >= 0.0 else -1.0)
	var mid := _brow(q, 0.0, 1.0).z * clampf(1.0 - t / 24.0, 0, 1) + _brow(q, q.l, 1.0).z * clampf(1.0 - (q.l - t) / 30.0, 0, 1)
	return Vector3(u * _wide(q, t) + d.x * r, y, -t + lerpf(mid, d.z, r * r))

## How far weather has moved the edge of the top, looked up from a table made once: the grass must follow it too.
static var _edges := {}
static func _brow(q: Dictionary, t: float, side: float) -> Vector3:
	var key: float = q.sid * side - (0.5 if side < 0.0 else 0.0)
	if not _edges.has(key):
		var a := PackedVector3Array()
		for k in int(q.l * 4.0) + 2:
			var tt := minf(k * 0.25, q.l)
			var f := maxf(wild(q, tt), _bluff(q, tt))
			a.append(_worn(q, tt, side, Vector3(side * BRIM * _wide(q, tt), -7.3 * (1.0 - 0.72 * _bluff(q, tt)), -tt), 0.0, f))
		_edges[key] = a
	var at: PackedVector3Array = _edges[key]
	var i := clampi(int(t * 4.0), 0, at.size() - 2)
	return at[i].lerp(at[i + 1], clampf(t * 4.0 - i, 0, 1))

## The way a point on the cliff has moved, straight back into the rock.
static func _worn(q: Dictionary, t: float, side: float, p: Vector3, v: float, f: float) -> Vector3:
	var t0 := maxf(t - 0.15, 0.0)
	var t1 := minf(t + 0.15, q.l)
	var out := Vector3(side, 0, (_wide(q, t1) - _wide(q, t0)) / (t1 - t0)).normalized()
	return -out * minf(_cut(q, p, v, f), absf(p.x) * 0.7 + 5.0 * (1.0 - _end(q, t)))

## How far the weather has cut into the rock at a point on it, h metres below the top.
## Rock weathers from the top down, so every shelf stands further out than the one above it: nothing saws in and out.
static func _cut(q: Dictionary, p: Vector3, v: float, f: float) -> float:
	var n := Valley._n
	var h := -p.y
	var x: float = p.x + q.sid * 3.0
	var deep := smoothstep(0.0, 0.3, v)
	# shelves: three or four on a face, of uneven height, fading in and out along it
	var bed := h / 7.5 + 2.2 * n.get_noise_3d(x * 0.55, h * 0.25, p.z * 0.55)
	var step := floorf(bed) + smoothstep(0.42, 0.8, bed - floorf(bed))
	var shelf := lerpf(bed, step, 0.95 * smoothstep(-0.2, 0.1, n.get_noise_3d(x * 0.8, h * 0.5 + 70.0, p.z * 0.8)))
	var back := 4.4 * clampf(1.0 - shelf / 3.6, 0.0, 1.0) * f
	# broad buttresses with a cleft here and there between them
	var mass := 2.6 * clampf(0.45 + 1.1 * n.get_noise_3d(x * 0.75, h * 0.12, p.z * 0.75), 0.0, 1.0)
	var c := n.get_noise_3d(x * 0.62 + 200.0, h * 0.16, p.z * 0.62) / 0.06
	var cleft := 2.1 * exp(-c * c) * smoothstep(-0.1, 0.15, n.get_noise_3d(x * 0.4, 90.0, p.z * 0.4))
	var rough := 2.2 * clampf(0.5 + n.get_noise_3d(x * 1.9, h * 1.5, p.z * 1.9), 0.0, 1.0)
	return back + (mass + cleft + rough) * lerpf(f * 0.6, 1.0, deep)

static func _point(q: Dictionary, t: float, i: int, low: float) -> Vector3:
	var side := 1.0 if i < HALF + DOWN else -1.0
	var k := absi(i - HALF - DOWN)
	var u := BRIM * minf(1.0, k / float(HALF))
	var p := top(q, t, u * side)
	if k <= HALF: return p
	var v := (k - HALF) / float(DOWN)
	p = Vector3(side * _wide(q, t) * (BRIM + 0.14 * smoothstep(0.0, 0.3, v) + 0.12 * v), lerpf(p.y, low, pow(v, 1.25)), -t)
	return p + _worn(q, t, side, p, v, maxf(wild(q, t), _bluff(q, t)))

## Distances along the ridge, close together at both ends so the ground turns the corner in small even steps.
static func _rows(l: float, step: float) -> PackedFloat32Array:
	var r := PackedFloat32Array()
	var n := int(17.0 / step)
	for k in n: r.append(NOSE * (1.0 - pow(1.0 - pow(k / float(n) * 0.97, 2.0), 1.0 / 2.2)))
	var t: float = r[n - 1] + step * 0.7
	while t < l - 24.0:
		r.append(t); t += step
	n = int(34.0 / step)
	for k in n + 1: r.append(l - 24.0 * (1.0 - sin(k * PI * 0.5 / n)))
	return r

## Returns [whole mesh, [[piece, middle], ...], rows] with the pieces cut at the given distances.
static func make(id: int, cuts: Array, step := 1.0, low := LOW) -> Array:
	var q := spec(id)
	var rows := _rows(q.l, step)
	var w := 2 * (HALF + DOWN) + 1
	var whole := Valley.grid(w, rows.size(), func(i, j): return _point(q, rows[j], i, low))
	var a := whole.surface_get_arrays(0)
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for j in [0, rows.size() - 1]:           # the two sides meet here, and must agree which way they face
		for i in w / 2:
			var m := (N[j * w + i] + N[j * w + w - 1 - i]).normalized()
			N[j * w + i] = m; N[j * w + w - 1 - i] = m
	var out := []
	var from := 0
	for c in cuts + [q.l + 1.0]:
		var to := from
		while to < rows.size() - 1 and rows[to] < c: to += 1
		out.append(_piece(P, N, w, from, to, rows))
		from = to
	return [whole, out, rows]

static func _piece(P: PackedVector3Array, N: PackedVector3Array, w: int, j0: int, j1: int, rows: PackedFloat32Array) -> Array:
	var v := P.slice(j0 * w, (j1 + 1) * w)
	var n := N.slice(j0 * w, (j1 + 1) * w)
	var idx := PackedInt32Array()
	for j in j1 - j0:
		for i in w - 1:
			var a := j * w + i
			idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	# broken ends, seen only once the pieces part
	for e in [[0, 1.0, j0 > 0], [j1 - j0, -1.0, j1 < rows.size() - 1]]:
		if not e[2]: continue
		var o := v.size()
		var mid := Vector3(0, -22, v[e[0] * w].z)
		v.append(mid); n.append(Vector3(0, 0, e[1]))
		for i in w: v.append(v[e[0] * w + i]); n.append(Vector3(0, 0, e[1]))
		for i in w - 1: idx.append_array([o, o + 1 + i, o + 2 + i] if e[1] < 0 else [o, o + 2 + i, o + 1 + i])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return [am, Vector3(0, -20, -(rows[j0] + rows[j1]) / 2.0), rows[j0], rows[j1]]
