class_name Foothills extends Node3D
## Ordinary land around the valley, so its outline gives nothing away. It is made of broken plates
## that drop, one after another, when the valley finally moves (see Valley.shed).
const STEP := 6.0
const X0 := -270.0
const Z0 := -387.0
const CELL := 46.0
const GAP := 5                      # the plate missing from the table for good

var plates: Array = []              # {node, c, late, tag, turn}
var _last := -1.0

static func west_dist(x: float, z: float) -> Vector2:      # distance from the West Ridge, and how far along it
	var a := Vector2(Valley.TROOT.x, Valley.TROOT.z)
	var t := clampf((Vector2(x, z) - a).dot(Valley.TDIR) / 124.0, 0.0, 1.0)
	return Vector2(Vector2(x, z).distance_to(a + Valley.TDIR * 124.0 * t), t)

static func hills(x: float, z: float) -> float:
	var d := Valley.edge(x, z)
	var n := Valley._n.get_noise_2d(x * 0.55 + 300, z * 0.55)
	var big := Valley._n.get_noise_2d(x * 0.2 - 700, z * 0.2 + 90)
	var y := -8.0 + n * 9.0
	# hills to the east, west and south; low ground to the north, so the skyline stays clear
	var side := maxf(smoothstep(105.0, 170.0, absf(x)), smoothstep(-60.0, 0.0, z))
	y += side * smoothstep(20.0, 110.0, d) * (17.0 + big * 34.0)
	var w := west_dist(x, z)
	y -= (1.0 - smoothstep(24.0, 64.0, w.x)) * (8.0 + 30.0 * w.y)
	y -= 90.0 * smoothstep(0.0, 95.0, Valley._rr(x, z + 40.0, 110, 190, 60))
	return maxf(y, -26.0) if _dug(x, z) else y

## Above the shaft and the long passage nothing may hang down into them.
static func _dug(x: float, z: float) -> bool:
	return Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(Works.TX, Works.TZ), Vector2(-12, -16))) < 24.0

static func _tag(x: float, z: float) -> int:
	if z < -78.0 and z > -278.0 and absf(x) < 92.0: return clampi(int(round((x + 66.0) / 44.0)), 0, 3)
	var w := west_dist(x, z)
	if w.x < 27.0 and w.y < 0.55: return 4
	if Vector2(x - 168, z + 246).length() < 25.0: return GAP
	return -1

func build(v: Valley) -> void:
	var mini := v.kind == "mini"
	var ground := func(x: float, z: float) -> float:
		var h := hills(x, z)
		return maxf(h, Valley.height(x, z)) if mini and z >= 105.0 else h
	var cell := func(i: int, j: int):         # which plate a square belongs to, or null for none
		var x := X0 + (i + 0.5) * STEP
		var z := Z0 + (j + 0.5) * STEP
		if i < 0 or j < 0 or i >= 90 or j >= 118: return null
		if mini and (absf(x) > 216.0 or z < -291.0 or z > 153.0): return null
		if Valley.edge(x, z) < 6.0 and not (mini and z > 105.0): return null
		if ground.call(x, z) < -60.0: return null
		if not mini and absf(x - Works.TX) < 6.2 and absf(z - Works.TZ) < 6.2: return null       # the lift shaft goes down here
		var px: float = x + Valley._n.get_noise_2d(x * 2.0, z * 2.0) * 16.0
		var pz: float = z + Valley._n.get_noise_2d(x * 2.0 + 500, z * 2.0) * 16.0
		var tag := _tag(px, pz)
		return Vector3i(int(floor(px / CELL)), int(floor(pz / CELL)), tag)
	var ids := {}
	for j in 118:
		for i in 90:
			var c = cell.call(i, j)
			if c != null: ids[Vector2i(i, j)] = c
	var yy := {}
	var vert := func(i: int, j: int) -> Vector3:
		var k := Vector2i(i, j)
		if not yy.has(k): yy[k] = ground.call(X0 + i * STEP, Z0 + j * STEP)
		return Vector3(X0 + i * STEP, yy[k], Z0 + j * STEP)
	var parts := {}
	for k: Vector2i in ids:
		var id = ids[k]
		if not parts.has(id): parts[id] = [PackedVector3Array(), PackedVector3Array(), []]
		var P: PackedVector3Array = parts[id][0]
		var N: PackedVector3Array = parts[id][1]
		var q := [vert.call(k.x, k.y), vert.call(k.x + 1, k.y), vert.call(k.x + 1, k.y + 1), vert.call(k.x, k.y + 1)]
		var nn := []
		for o in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			var a: Vector2i = k + o
			nn.append(Vector3(vert.call(a.x - 1, a.y).y - vert.call(a.x + 1, a.y).y, STEP * 2.0, vert.call(a.x, a.y - 1).y - vert.call(a.x, a.y + 1).y).normalized())
		for t in [0, 1, 2, 0, 2, 3]: P.append(q[t]); N.append(nn[t])
		# broken sides wherever the plate ends
		for e in [[Vector2i(0, -1), 1, 0], [Vector2i(1, 0), 2, 1], [Vector2i(0, 1), 3, 2], [Vector2i(-1, 0), 0, 3]]:
			if ids.get(k + e[0]) == id: continue
			var a: Vector3 = q[e[1]]
			var b: Vector3 = q[e[2]]
			var low := -34.0 if _dug(a.x, a.z) or _dug(b.x, b.z) else -999.0
			var a2 := Vector3(a.x, maxf(minf(a.y - 14.0, -19.0), low), a.z)
			var b2 := Vector3(b.x, maxf(minf(b.y - 14.0, -19.0), low), b.z)
			for p in [a, b, b2, a, b2, a2]: P.append(p); N.append(Vector3(e[0].x, 0, e[0].y))
		parts[id][0] = P; parts[id][1] = N
		parts[id][2].append(Vector3(X0 + (k.x + 0.5) * STEP, 0, Z0 + (k.y + 0.5) * STEP))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for id in parts:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = parts[id][0]; arr[Mesh.ARRAY_NORMAL] = parts[id][1]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.material_override = Valley.land
		add_child(mi)
		var c := Vector3.ZERO
		var trees := []
		for s: Vector3 in parts[id][2]:
			c += s
			var x := s.x + rng.randf_range(-3, 3)
			var z := s.z + rng.randf_range(-3, 3)
			var wood := Valley._n.get_noise_2d(x * 0.5 + 40, z * 0.5 - 200)
			var big := rng.randf_range(1.0, 2.4)
			if rng.randf() > 0.1 + wood * 0.5 or west_dist(x, z).x < 30.0: continue
			if id.z >= 0 and id.z < 4 and absf(x - Valley.X[id.z]) < 21.0: continue
			if Vector2(x - Works.TX, z - Works.TZ).length() < 14.0: continue
			var y: float = ground.call(x, z)
			if y > -17.0: trees.append([Vector3(x, y - 0.4, z), big])
		c /= parts[id][2].size()
		if trees.size() > 0: v._trees(mi, trees)
		plates.append({"node": mi, "c": c, "tag": id.z, "late": clampf(1.0 - Valley.edge(c.x, c.z) / 190.0, 0, 1) * 0.8 + rng.randf() * 0.2,
			"turn": Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.3), rng.randf_range(-1, 1))})

## 0 is at rest, 1 is all gone.
func pose(shed: float) -> void:
	if shed == _last: return
	_last = shed
	for p in plates:
		var u: float = clampf(shed * 1.9 - p.late * 0.9, 0.0, 1.0)
		var b := Basis.from_euler(p.turn * u * u * 0.9)
		p.node.transform = Transform3D(b, p.c - b * p.c - Vector3(0, 130.0 * u * u, 0))
		if u >= 1.0: p.node.hide()

## On the table, land comes with the piece it belongs to.
func show_beds(fitted: Array) -> void:
	for p in plates: p.node.visible = p.tag < 0 or (p.tag < GAP and fitted[p.tag])
