class_name Batch
## Merges many primitives into one mesh, one surface per material.
var _st := {}

## Act two's boxes have their edges taken off, so that they catch the light. On for as long as it is being built.
static var bevel := false
static var _index := PackedInt32Array()
static var _corner: Array = []                             # for each point: which corner it is at, and which face it lies on

## A box with narrow sloping edges. COLOR.a is 0 along them and 1 on the flat, and a mesh with no colours at all counts as flat.
static func slab(size: Vector3) -> ArrayMesh:
	if _corner.is_empty():
		for x in [-1.0, 1.0]: for y in [-1.0, 1.0]: for z in [-1.0, 1.0]: for a in 3: _corner.append([Vector3(x, y, z), a])
		var find := func(c: Vector3, a: int) -> int: return _corner.find([c, a])
		var tris := []
		for a in 3:
			var o := (a + 1) % 3; var q := (a + 2) % 3
			for e in [-1.0, 1.0]:
				var p := []
				for t in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
					var c := Vector3.ZERO; c[a] = e; c[o] = t[0]; c[q] = t[1]; p.append(c)
				var f: Array = p.map(func(c): return find.call(c, a))
				tris.append([f[0], f[1], f[2]]); tris.append([f[0], f[2], f[3]])       # the face
				for t in [-1.0, 1.0]:                       # and the edge between it and the next one round
					var c0 := Vector3.ZERO; c0[a] = e; c0[o] = t; c0[q] = -1.0
					var c1 := c0; c1[q] = 1.0
					var g := [find.call(c0, a), find.call(c1, a), find.call(c1, o), find.call(c0, o)]
					tris.append([g[0], g[1], g[2]]); tris.append([g[0], g[2], g[3]])
		for i in 8: tris.append([i * 3, i * 3 + 1, i * 3 + 2])
		var at := func(i: int) -> Vector3:
			var p: Vector3 = _corner[i][0] * 0.8
			p[_corner[i][1]] = _corner[i][0][_corner[i][1]]
			return p
		for t in tris:                                      # clockwise from outside
			var p0: Vector3 = at.call(t[0]); var p1: Vector3 = at.call(t[1]); var p2: Vector3 = at.call(t[2])
			_index.append_array(t if (p1 - p0).cross(p2 - p0).dot(p0 + p1 + p2) < 0.0 else [t[0], t[2], t[1]])
	var b := clampf(minf(size.x, minf(size.y, size.z)) * 0.14, 0.004, 0.05)
	var h := size / 2.0
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray()
	# each face has its own points for its flat part, so that its edges can be marked without marking all of it
	for w in 2:
		for q in _corner:
			var p := Vector3(q[0].x * (h.x - b), q[0].y * (h.y - b), q[0].z * (h.z - b))
			p[q[1]] = q[0][q[1]] * h[q[1]]
			var u := Vector3.ZERO; u[q[1]] = q[0][q[1]]
			v.append(p); n.append(u); c.append(Color(1, 1, 1, 1.0 - w))
	var idx := PackedInt32Array()
	for i in range(0, _index.size(), 3):
		var flat: bool = _corner[_index[i]][1] == _corner[_index[i + 1]][1] and _corner[_index[i]][1] == _corner[_index[i + 2]][1]
		for k in 3: idx.append(_index[i + k] + (0 if flat else 24))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = c; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

func add(mesh: Mesh, xf: Transform3D, m: Material) -> void:
	if not _st.has(m):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[m] = s
	_st[m].append_from(mesh, 0, xf)

func box(size: Vector3, pos: Vector3, m: Material, rot := Vector3.ZERO) -> void:
	if bevel:
		add(slab(size), Transform3D(Basis.from_euler(rot), pos), m)
		return
	var b := BoxMesh.new()
	b.size = size
	add(b, Transform3D(Basis.from_euler(rot), pos), m)

func cyl(rt: float, rb: float, h: float, pos: Vector3, m: Material, rot := Vector3.ZERO, seg := 32) -> void:
	var c := CylinderMesh.new()
	c.top_radius = rt; c.bottom_radius = rb; c.height = h
	c.radial_segments = seg; c.rings = 1
	add(c, Transform3D(Basis.from_euler(rot), pos), m)

func commit() -> ArrayMesh:
	var am := ArrayMesh.new()
	for m in _st:
		_st[m].commit(am)
		am.surface_set_material(am.get_surface_count() - 1, m)
	return am
