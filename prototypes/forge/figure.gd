class_name Figure
## The small Sleepers, 1.8 m tall and facing -z. Three ideas for how they look, each at three levels of detail.
const NAMES := ["Stone plates, like the giant", "Cowled, like someone in a long coat", "Bare iron frame"]

static func build(look: int, detail: int, a: Material, iron: Material, armless := false) -> ArrayMesh:
	var b := Batch.new()
	if detail == 2:
		var w: float = [0.46, 0.5, 0.34][look]
		_cyl(b, w * 0.42, w * (0.62 if look == 1 else 0.36), 1.48, Vector3(0, 0.74, 0), a, 5)
		_ball(b, Vector3(0.13, 0.17, 0.14), Vector3(0, 1.63, 0), a, 5)
		return b.commit()
	var n := 14 if detail == 0 else 6
	match look:
		0: _stone(b, n, a, iron, armless)
		1: _cowl(b, n, a, iron)
		2: _frame(b, n, a, iron, armless)
	return b.commit()

static func _cyl(b: Batch, t: float, r: float, h: float, p: Vector3, m: Material, n: int, rot := Vector3.ZERO, flat := 1.0) -> void:
	var c := CylinderMesh.new()
	c.top_radius = t; c.bottom_radius = r; c.height = h; c.radial_segments = n; c.rings = 1
	b.add(c, Transform3D(Basis.from_euler(rot) * Basis.from_scale(Vector3(1, 1, flat)), p), m)

static func _ball(b: Batch, s: Vector3, p: Vector3, m: Material, n: int) -> void:
	var c := SphereMesh.new()
	c.radius = 1.0; c.height = 2.0; c.radial_segments = n; c.rings = maxi(3, n / 2)
	b.add(c, Transform3D(Basis.from_scale(s), p), m)

static func _stone(b: Batch, n: int, a: Material, iron: Material, armless: bool) -> void:
	_ball(b, Vector3(0.115, 0.155, 0.13), Vector3(0, 1.64, -0.01), a, n)                 # a smooth, blank face
	_cyl(b, 0.1, 0.1, 0.05, Vector3(0, 1.535, 0.01), iron, n)
	_cyl(b, 0.055, 0.07, 0.12, Vector3(0, 1.46, 0), iron, n)
	_cyl(b, 0.235, 0.17, 0.34, Vector3(0, 1.27, 0), a, n, Vector3.ZERO, 0.62)            # chest
	_cyl(b, 0.12, 0.12, 0.14, Vector3(0, 1.05, 0), iron, n, Vector3.ZERO, 0.8)
	_cyl(b, 0.15, 0.185, 0.17, Vector3(0, 0.92, 0), a, n, Vector3.ZERO, 0.7)             # hips
	for s in [-1.0, 1.0]:
		_ball(b, Vector3(0.09, 0.1, 0.105), Vector3(s * 0.255, 1.37, 0), a, n)
		if not (armless and s > 0):
			_cyl(b, 0.06, 0.05, 0.27, Vector3(s * 0.29, 1.19, 0), a, n)
			_ball(b, Vector3.ONE * 0.05, Vector3(s * 0.295, 1.03, 0), iron, n)
			_cyl(b, 0.062, 0.045, 0.25, Vector3(s * 0.295, 0.88, -0.01), a, n)
			if s > 0: _ball(b, Vector3(0.05, 0.058, 0.062), Vector3(s * 0.295, 0.71, -0.02), a, n)     # one is always closed
			else:
				for f in 4: b.box(Vector3(0.018, 0.13, 0.022), Vector3(s * 0.295, 0.675, -0.045 + f * 0.027), a)
		_cyl(b, 0.09, 0.07, 0.36, Vector3(s * 0.1, 0.66, 0), a, n)
		_ball(b, Vector3.ONE * 0.062, Vector3(s * 0.1, 0.46, 0), iron, n)
		_cyl(b, 0.082, 0.06, 0.34, Vector3(s * 0.1, 0.26, 0), a, n)
		b.box(Vector3(0.12, 0.08, 0.25), Vector3(s * 0.1, 0.04, -0.04), a)

static func _cowl(b: Batch, n: int, a: Material, iron: Material) -> void:
	_ball(b, Vector3(0.15, 0.18, 0.17), Vector3(0, 1.62, 0.015), a, n)
	_ball(b, Vector3(0.1, 0.13, 0.06), Vector3(0, 1.6, -0.13), iron, n)                  # a dark, smooth hollow
	_cyl(b, 0.12, 0.3, 0.26, Vector3(0, 1.36, 0), a, n, Vector3.ZERO, 0.75)
	_cyl(b, 0.27, 0.25, 0.5, Vector3(0, 0.99, 0), a, n, Vector3.ZERO, 0.7)
	_cyl(b, 0.25, 0.34, 0.68, Vector3(0, 0.41, 0), a, n, Vector3.ZERO, 0.8)
	for s in [-1.0, 1.0]:
		_cyl(b, 0.075, 0.085, 0.62, Vector3(s * 0.29, 1.08, -0.02), a, n, Vector3(0, 0, s * 0.08))
		b.box(Vector3(0.11, 0.07, 0.24), Vector3(s * 0.12, 0.035, -0.17), iron)

static func _frame(b: Batch, n: int, a: Material, iron: Material, armless: bool) -> void:
	_ball(b, Vector3(0.1, 0.15, 0.115), Vector3(0, 1.64, 0), a, n)
	_cyl(b, 0.03, 0.035, 0.62, Vector3(0, 1.2, 0.04), iron, n)
	for i in 5: _cyl(b, 0.2 - i * 0.014, 0.2 - i * 0.014, 0.03, Vector3(0, 1.42 - i * 0.075, 0), a, n, Vector3.ZERO, 0.62)
	_cyl(b, 0.13, 0.1, 0.1, Vector3(0, 0.92, 0), a, n, Vector3.ZERO, 0.7)
	for s in [-1.0, 1.0]:
		_ball(b, Vector3.ONE * 0.06, Vector3(s * 0.24, 1.4, 0), iron, n)
		if not (armless and s > 0):
			_cyl(b, 0.028, 0.024, 0.64, Vector3(s * 0.26, 1.08, 0), iron, n)
			_ball(b, Vector3(0.036, 0.055, 0.045), Vector3(s * 0.265, 0.72, 0), a, n)
		_ball(b, Vector3.ONE * 0.05, Vector3(s * 0.09, 0.47, 0), a, n)
		_cyl(b, 0.034, 0.028, 0.86, Vector3(s * 0.09, 0.46, 0), iron, n)
		b.box(Vector3(0.09, 0.05, 0.22), Vector3(s * 0.09, 0.025, -0.04), iron)
