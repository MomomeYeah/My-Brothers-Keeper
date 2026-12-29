class_name Crowd extends Node3D
## The finished ones, racked round the chest wall in bays. All of them hang facing the same way round, and none of them face you.
## They are drawn bigger the further away they are, so that the far walls don't turn to specks. Nobody can walk over to compare.
const K := 4.3                                              # the chest's size and place, as in parts.gd
const OFF := Vector3(0, 36, -80)
const EYE := Vector3(0, 211, -300)                          # where they are seen from
const BAYS := 40
const TALL := 48.0                                          # a bay
var cloth: ShaderMaterial
var dark: ShaderMaterial
var rail: ShaderMaterial
var count := 0
var near_ones: Array = []                                   # for look.gd

static func ring(y: float, a: float, inset: float) -> Vector3:
	var n := Chest.narrow((y - OFF.y) / K)
	return Vector3(sin(a) * (97.0 * K * n - inset), y, 20.0 * K + OFF.z + cos(a) * (92.0 * K * n - inset))

func see(v: float) -> void:
	for m in [cloth, dark]: m.set_shader_parameter("seen", v)

func build() -> void:
	var near := PackedFloat32Array(); var mid := PackedFloat32Array(); var far := PackedFloat32Array()
	var b := Batch.new()
	for band in range(-7, 9):
		var y0 := 211.0 + band * TALL
		for i in BAYS:
			var a0 := TAU * i / BAYS; var a1 := TAU * (i + 1) / BAYS
			var c := ring(y0 + TALL / 2, (a0 + a1) / 2, 6.0)
			var away := c.distance_to(EYE)
			var big := 1.0
			for q in [[80.0, 1.5], [130.0, 2.0], [200.0, 3.0], [300.0, 4.0]]:
				if away > q[0]: big = q[1]
			var rows := int(TALL / (5.0 * big))
			var many := int(ring(y0, a0, 6.0).distance_to(ring(y0, a1, 6.0)) / (1.9 * big))
			for r in rows:
				var y := y0 + (r + 0.25) * TALL / rows
				var inset := 3.0 * big + 1.0
				for j in many:
					var a := lerpf(a0, a1, (j + 0.5) / many)
					var way := Vector3(cos(a), 0, -sin(a))
					Foundry.put(near if away < 130.0 else (mid if away < 320.0 else far), ring(y, a, inset), way, big)
				count += many
				var line := PackedVector3Array([ring(y + 2.6 * big, a0, inset), ring(y + 2.6 * big, (a0 + a1) / 2, inset), ring(y + 2.6 * big, a1, inset)])
				b.add(Chest.ribbon(line, 0.3 * big, Vector3.UP), Transform3D.IDENTITY, rail)
			var post := PackedVector3Array([ring(y0, a0, 3.0), ring(y0 + TALL / 2, a0, 3.0), ring(y0 + TALL, a0, 3.0)])
			b.add(Chest.tube(post, 1.1, 6), Transform3D.IDENTITY, rail)
	Kit.shape(self, b.commit(), Vector3.ZERO, rail)
	near_ones.append(Foundry.many(self, near, Foundry.hung(8, cloth, dark)))
	Foundry.many(self, mid, Foundry.hung(5, cloth, dark))
	Foundry.many(self, far, _far_mesh())

## Seen from hundreds of metres away: sixteen triangles.
func _far_mesh() -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a := PI / 4 + i * PI / 2; var c := a + PI / 2
		var d := Vector3(sin(a), 0, cos(a)); var e := Vector3(sin(c), 0, cos(c))
		s.set_smooth_group(-1)
		for v in [d * 0.36, d * 0.22 + Vector3(0, 1.4, 0), e * 0.36, e * 0.36, d * 0.22 + Vector3(0, 1.4, 0), e * 0.22 + Vector3(0, 1.4, 0),
				d * 0.2 + Vector3(0, 1.5, -0.08), Vector3(0, 1.8, -0.05), e * 0.2 + Vector3(0, 1.5, -0.08), d * 0.2 + Vector3(0, 1.5, -0.08), e * 0.2 + Vector3(0, 1.5, -0.08), Vector3(0, 1.3, 0)]:
			s.add_vertex(v)
	s.generate_normals()
	s.set_material(cloth)
	return s.commit()
