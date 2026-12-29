class_name Figure
## Simple figures, 1.8 m tall and facing -z.

## Someone in a long coat with a hood: only ever seen as your own shadow.
static func build(a: Material, iron: Material) -> ArrayMesh:
	var b := Batch.new()
	_cowl(b, 14, a, iron)
	return b.commit()

static func _cyl(b: Batch, t: float, r: float, h: float, p: Vector3, m: Material, n: int, rot := Vector3.ZERO, flat := 1.0) -> void:
	var c := CylinderMesh.new()
	c.top_radius = t; c.bottom_radius = r; c.height = h; c.radial_segments = n; c.rings = 1
	b.add(c, Transform3D(Basis.from_euler(rot) * Basis.from_scale(Vector3(1, 1, flat)), p), m)

static func _ball(b: Batch, s: Vector3, p: Vector3, m: Material, n: int) -> void:
	var c := SphereMesh.new()
	c.radius = 1.0; c.height = 2.0; c.radial_segments = n; c.rings = maxi(3, n / 2)
	b.add(c, Transform3D(Basis.from_scale(s), p), m)

static func _cowl(b: Batch, n: int, a: Material, iron: Material) -> void:
	_ball(b, Vector3(0.15, 0.18, 0.17), Vector3(0, 1.62, 0.015), a, n)
	_ball(b, Vector3(0.1, 0.13, 0.06), Vector3(0, 1.6, -0.13), iron, n)                  # a dark, smooth hollow
	_cyl(b, 0.12, 0.3, 0.26, Vector3(0, 1.36, 0), a, n, Vector3.ZERO, 0.75)
	_cyl(b, 0.27, 0.25, 0.5, Vector3(0, 0.99, 0), a, n, Vector3.ZERO, 0.7)
	_cyl(b, 0.25, 0.34, 0.68, Vector3(0, 0.41, 0), a, n, Vector3.ZERO, 0.8)
	for s in [-1.0, 1.0]:
		_cyl(b, 0.075, 0.085, 0.62, Vector3(s * 0.29, 1.08, -0.02), a, n, Vector3(0, 0, s * 0.08))
		b.box(Vector3(0.11, 0.07, 0.24), Vector3(s * 0.12, 0.035, -0.17), iron)
