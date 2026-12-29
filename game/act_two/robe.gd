class_name Robe
## A robe that hangs in folds, with its hood up. The hood is empty, or there is only darkness in it. 1.8 m tall, facing -z.

## One tube of cloth: rows of [height, half width, half depth, sideways, forwards, how deep the folds are].
static func _cloth(s: SurfaceTool, base: int, rows: Array, steps: int, n: int, folds: Array, seed_: float) -> int:
	var many := (rows.size() - 1) * steps + 1
	for i in many:
		var a: Array = rows[mini(i / steps, rows.size() - 1)]; var b: Array = rows[mini(i / steps + 1, rows.size() - 1)]
		var t := smoothstep(0.0, 1.0, float(i % steps) / steps) * 0.5 + float(i % steps) / steps * 0.5
		var v := []
		for k in 6: v.append(lerpf(a[k], b[k], t))
		for j in n:
			var w := TAU * j / n
			var f := 0.0
			for q in folds:                                 # rounded ridges with sharp valleys between, wandering a little on the way down
				f += (absf(sin(w * q[0] * 0.5 + q[2] + sin(v[0] * q[3] + seed_) * 0.35)) - 0.64) * q[1]
			var r: float = 1.0 + f * v[5]
			s.set_uv(Vector2(float(j) / n, v[0]))
			s.set_color(Color(clampf(0.75 + f * v[5] * 1.7, 0.2, 1.0), 1, 1, 1))      # dark down in the folds (surface_real.gdshader)
			s.add_vertex(Vector3(v[3] + sin(w) * v[1] * r, v[0] + sin(w * 3.0 + seed_) * 0.012 * v[5], v[4] + cos(w) * v[2] * r))
	for i in many - 1:
		for j in n:
			var o := base + i * n + j; var o2 := base + i * n + (j + 1) % n
			for q in [o, o2, o + n, o2, o2 + n, o + n]: s.add_index(q)
	return base + many * n

static func build(empty: bool, cloth: Material, dark: Material) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := 0
	# the robe itself, from the hem up to the neck
	at = _cloth(s, at, [[0.03, 0.30, 0.235, 0, 0.0, 1.0], [0.35, 0.275, 0.21, 0, 0.0, 0.95], [0.75, 0.235, 0.165, 0, 0.005, 0.7], [1.0, 0.225, 0.15, 0, 0.01, 0.42],
		[1.22, 0.24, 0.155, 0, 0.01, 0.22], [1.36, 0.215, 0.14, 0, 0.012, 0.14], [1.43, 0.15, 0.115, 0, 0.0, 0.12], [1.5, 0.085, 0.085, 0, -0.01, 0.0]],
		5, 72, [[14.0, 0.26, 0.4, 2.1], [9.0, 0.16, 1.9, 1.3], [23.0, 0.08, 0.0, 3.0]], 1.7)
	for e in [-1.0, 1.0]:                                   # wide sleeves, with nothing at the ends of them
		at = _cloth(s, at, [[0.66, 0.085, 0.10, e * 0.285, -0.035, 1.0], [0.82, 0.078, 0.09, e * 0.282, -0.025, 0.9], [1.05, 0.066, 0.074, e * 0.268, -0.005, 0.7], [1.26, 0.068, 0.076, e * 0.24, 0.01, 0.35],
			[1.37, 0.06, 0.07, e * 0.2, 0.012, 0.2], [1.41, 0.02, 0.03, e * 0.165, 0.01, 0.0]], 4, 28, [[7.0, 0.3, 0.7, 5.0], [11.0, 0.14, 0.2, 3.0]], 3.1 * e)
	# the cowl lying round the shoulders
	at = _cloth(s, at, [[1.29, 0.225, 0.185, 0, -0.012, 0.8], [1.35, 0.222, 0.182, 0, -0.012, 0.7], [1.42, 0.18, 0.155, 0, -0.015, 0.5], [1.49, 0.135, 0.13, 0, -0.018, 0.25], [1.55, 0.12, 0.125, 0, -0.02, 0.0]],
		4, 60, [[8.0, 0.22, 0.9, 4.0], [13.0, 0.1, 0.1, 6.0]], 0.6)
	# the hood: an egg with its front cut away, bowed forward, and a rolled edge
	var rows := 26; var n := 48
	var tip := Basis(Vector3.RIGHT, -0.38)
	var c := Vector3(0, 1.63, -0.02)
	for i in rows + 1:                                      # from the back, at 0, round to the edge of the opening
		var u := float(i) / rows
		var a := u * 2.18
		for j in n:
			var w := TAU * j / n
			var d := Vector3(sin(a) * cos(w), sin(a) * sin(w), cos(a))
			var r := Vector3(0.135, 0.19 if d.y > 0 else 0.21, 0.185)
			var p := d * r
			p *= 1.0 + 0.045 * (absf(sin(w * 3.0 + 0.6 + u * 2.0)) - 0.6) * sin(a) * smoothstep(0.2, 0.7, u)
			if u > 0.9: p *= 1.0 - 0.10 * smoothstep(0.9, 1.0, u)      # turned in
			p.z -= 0.05 * smoothstep(0.55, 1.0, u) * (0.6 + 0.7 * maxf(d.y, 0.0))      # the top hangs further forward than the chin
			s.set_color(Color(1, 1, 1, 1)); s.set_uv(Vector2(float(j) / n, u)); s.add_vertex(c + tip * p)
	for i in rows:
		for j in n:
			var o := at + i * n + j; var o2 := at + i * n + (j + 1) % n
			for q in [o, o2, o + n, o2, o2 + n, o + n]: s.add_index(q)
	s.generate_normals()
	s.set_material(cloth)
	var am := s.commit()
	var b := Batch.new()                                    # what is inside, which is only shadow
	Figure._ball(b, Vector3(0.112, 0.15, 0.10), Vector3(0, 1.60, -0.045), dark, 24)
	Figure._cyl(b, 0.2, 0.25, 0.02, Vector3(0, 0.3, 0), dark, 24, Vector3.ZERO, 0.75)
	if not empty:
		for e in [-1.0, 1.0]:
			Figure._ball(b, Vector3(0.048, 0.13, 0.06), Vector3(e * 0.095, -0.06, -0.01), dark, 16)
			Figure._ball(b, Vector3(0.04, 0.085, 0.045), Vector3(e * 0.285, 0.63, -0.04), dark, 14)
	var inner := b.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, inner.surface_get_arrays(0))
	am.surface_set_material(1, dark)
	return am
