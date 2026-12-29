extends RefCounted
## Finds pairs of flat faces lying in exactly the same plane, facing the same way and overlapping: these flicker.
static func boxes(s) -> Array:
	var out := []
	for mi: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.mesh == null: continue
		if mi.mesh is BoxMesh:
			out.append([mi.mesh.size * mi.global_basis.get_scale(), mi.global_transform.orthonormalized(), mi.material_override, str(mi.get_parent().name), mi.mesh.size])
	return out
static func run(s) -> Array:
	var faces := {}
	for b in boxes(s):
		for ax in 3:
			for sg in [-1.0, 1.0]:
				var n: Vector3 = b[1].basis[ax] * sg
				var c: Vector3 = b[1].origin + n * b[0][ax] * 0.5
				var k := Vector4i(roundi(n.x * 500), roundi(n.y * 500), roundi(n.z * 500), roundi(n.dot(c) * 2500))
				if not faces.has(k): faces[k] = []
				var o := (ax + 1) % 3
				var p := (ax + 2) % 3
				faces[k].append([c, b[1].basis[o], b[0][o] / 2, b[1].basis[p], b[0][p] / 2, b[2], b[4]])
	var bad := []
	for k in faces:
		var f: Array = faces[k]
		for i in f.size():
			for j in range(i + 1, f.size()):
				if f[i][5] == f[j][5] and f[i][5] is StandardMaterial3D: continue       # the same plain colour twice: nothing to see
				var d: Vector3 = f[j][0] - f[i][0]
				var r := func(u: Vector3, h: float) -> float: return h + absf(u.dot(f[j][1])) * f[j][2] + absf(u.dot(f[j][3])) * f[j][4] - absf(d.dot(u))
				var a: float = r.call(f[i][1], f[i][2])
				var e: float = r.call(f[i][3], f[i][4])
				if a > 0.02 and e > 0.02: bad.append([minf(a, 2 * minf(f[i][2], f[j][2])) * e, (f[i][0] + f[j][0]) / 2, f[i][6], f[j][6]])
	bad.sort_custom(func(x, y): return x[0] > y[0])
	return bad
