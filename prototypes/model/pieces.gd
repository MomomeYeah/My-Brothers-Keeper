class_name Pieces
## One builder makes both the hand-sized pieces and the colossal ones, so they always match.
## Origin is the base of the piece; local +X points away from the centre of the model.
## Dimensions are in metres at full size and multiplied by `s`.

static func build(kind: String, s: float, body: Material, trim: Material, glow: Material) -> ArrayMesh:
	var b := Batch.new()
	match kind:
		"tower":
			var y := 0.0
			for i in 6:
				var w := 48.0 - i * 6.0
				var h := 58.0 - i * 5.0
				b.box(Vector3(w, h, w) * s, Vector3(0, y + h / 2, 0) * s, body)
				b.box(Vector3(w + 3, 2.5, w + 3) * s, Vector3(0, y + h, 0) * s, trim)
				for k in 4:
					var r := Vector3(0, k * PI / 2, 0)
					var bs := Basis.from_euler(r)
					for f in [-0.32, 0.0, 0.32]:
						b.box(Vector3(3.0, h, 3.0) * s, bs * Vector3(w / 2 + 0.8, y + h / 2, f * w) * s, trim, r)
					for f in [-0.16, 0.16]:
						b.box(Vector3(0.6, h * 0.7, 1.0) * s, bs * Vector3(w / 2 + 0.1, y + h / 2, f * w) * s, glow, r)
				y += h
			b.cyl(0.6 * s, 4.0 * s, 46 * s, Vector3(0, y + 23, 0) * s, trim)
		"ring":
			var t := TorusMesh.new()
			t.inner_radius = 80 * s; t.outer_radius = 104 * s
			t.rings = 96; t.ring_segments = 8
			var c := Vector3(0, 108, 0) * s
			b.add(t, Transform3D(Basis.from_euler(Vector3(0, 0, PI / 2)), c), body)
			for i in 48:
				var a := i * TAU / 48
				var d := Vector3(0, cos(a), sin(a))
				b.box(Vector3(20, 3, 3) * s, c + d * 104 * s, trim, Vector3(a, 0, 0))
				b.box(Vector3(5, 0.8, 4) * s, c + d * 80.4 * s, glow, Vector3(a, 0, 0))
			b.box(Vector3(46, 26, 120) * s, Vector3(0, 13, 0) * s, body)
			b.box(Vector3(34, 20, 88) * s, Vector3(0, 32, 0) * s, trim)
		"dome":
			b.cyl(46 * s, 50 * s, 40 * s, Vector3(0, 20, 0) * s, body, Vector3.ZERO, 48)
			b.cyl(49 * s, 49 * s, 4 * s, Vector3(0, 41, 0) * s, trim, Vector3.ZERO, 48)
			var sp := SphereMesh.new()
			sp.radius = 44 * s; sp.height = 44 * s; sp.is_hemisphere = true
			sp.radial_segments = 48
			b.add(sp, Transform3D(Basis(), Vector3(0, 43, 0) * s), body)
			for i in 24:
				var a := i * TAU / 24
				var d := Vector3(cos(a), 0, sin(a))
				b.box(Vector3(5, 42, 3) * s, (d * 49 + Vector3(0, 21, 0)) * s, trim, Vector3(0, -a, 0))
				b.box(Vector3(0.8, 22, 4) * s, (Basis(Vector3.UP, -a - TAU / 48) * Vector3(48.4, 20, 0)) * s, glow, Vector3(0, -a - TAU / 48, 0))
		"bridge":
			b.box(Vector3(276, 4, 12) * s, Vector3(-78, 58, 0) * s, body)
			for z in [-5.7, 5.7]:
				b.box(Vector3(276, 1.1, 0.5) * s, Vector3(-78, 60.5, z) * s, trim)
				b.box(Vector3(276, 0.15, 0.12) * s, Vector3(-78, 60.25, z * 0.93) * s, glow)
			for i in 6:
				var x := -190.0 + i * 46.0
				b.box(Vector3(7, 58, 9) * s, Vector3(x, 28, 0) * s, trim)
				b.box(Vector3(22, 5, 10) * s, Vector3(x, 54, 0) * s, body)
				if i % 2 == 1:
					for z in [-8.0, 8.0]:
						b.box(Vector3(5, 100, 4) * s, Vector3(x, 50, z) * s, body)
					b.box(Vector3(5, 5, 20) * s, Vector3(x, 98, 0) * s, trim)
	return b.commit()

## The fixed parts: central column and room, rim wall and the western gate.
static func base(s: float, body: Material, trim: Material, gold: Material) -> ArrayMesh:
	var b := Batch.new()
	for i in 72:
		var a := i * TAU / 72
		var d := Vector3(cos(a), 0, sin(a))
		b.box(Vector3(14, 35, 27.5) * s, (d * 308 + Vector3(0, 17.5, 0)) * s, body, Vector3(0, -a, 0))
		if i % 3 == 0 and i != 36:
			b.box(Vector3(18, 46, 6) * s, (d * 308 + Vector3(0, 23, 0)) * s, trim, Vector3(0, -a, 0))
	# gate: kept below the line from the room to the sun
	for z in [-26.0, 26.0]:
		b.box(Vector3(26, 100, 28) * s, Vector3(-313, 50, z) * s, body)
		b.box(Vector3(30, 104, 5) * s, Vector3(-313, 52, z * 1.4) * s, trim)
		b.box(Vector3(1.0, 34, 1.2) * s, Vector3(-299.8, 77, z * 0.5) * s, gold)
		b.box(Vector3(1.0, 34, 1.2) * s, Vector3(-299.8, 77, z * 1.3) * s, gold)
	b.box(Vector3(26, 9, 80) * s, Vector3(-313, 99, 0) * s, body)
	b.box(Vector3(30, 3, 84) * s, Vector3(-313, 104.5, 0) * s, trim)
	b.box(Vector3(1.0, 1.2, 69) * s, Vector3(-299.8, 95, 0) * s, gold)
	return b.commit()
