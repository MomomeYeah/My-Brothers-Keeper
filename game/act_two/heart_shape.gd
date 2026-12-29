class_name HeartShape
## The heart itself: a few swellings run together.
const LOBES := [[Vector3(0, -1.0, 0), Vector3(5.4, 6.6, 4.6)], [Vector3(-1.4, -5.8, -0.8), Vector3(2.8, 4.2, 2.7)],
	[Vector3(-4.0, 4.4, 0), Vector3(3.2, 2.9, 3.0)], [Vector3(3.8, 4.8, 0.4), Vector3(3.3, 3.2, 3.1)], [Vector3(0.6, 5.6, 0), Vector3(2.6, 3.2, 2.4)]]

static func field(p: Vector3) -> float:
	var d := 99.0
	for l in LOBES:
		var r: Vector3 = l[1]
		var e: float = (((p - l[0]) / r).length() - 1.0) * minf(r.x, minf(r.y, r.z))
		var h := clampf(0.5 + 0.5 * (d - e) / 1.1, 0.0, 1.0)
		d = lerpf(d, e, h) - 1.1 * h * (1.0 - h)
	return d

static func mesh() -> ArrayMesh:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := 72; var h := 44
	for i in h + 1:
		for j in w:
			var a := PI * i / h; var o := TAU * j / w
			var d := Vector3(sin(a) * cos(o), cos(a), sin(a) * sin(o))
			var r0 := 0.5; var r1 := 14.0
			for q in 13:
				var mid := (r0 + r1) / 2
				if field(d * mid) < 0.0: r0 = mid
				else: r1 = mid
			t.add_vertex(d * r0)
			if i < h:
				var k := i * w + j; var k2 := i * w + (j + 1) % w
				for q in [k, k + w, k2, k2, k + w, k2 + w]: t.add_index(q)     # clockwise from outside, or it shows inside out
	t.generate_normals()
	return t.commit()
