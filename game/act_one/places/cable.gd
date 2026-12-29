class_name Cable extends MeshInstance3D
## A cable that can be bent along any path, and lit.
const N := 49
static var _tube: ArrayMesh
var wire: ShaderMaterial

static func material(r: float, length: float, bent := true) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://act_one/places/cable.gdshader")
	m.set_shader_parameter("radius", r); m.set_shader_parameter("len", length); m.set_shader_parameter("bent", bent)
	m.set_shader_parameter("lay", r * 6.0)
	return m

static func add(parent: Node3D, r: float) -> Cable:
	if _tube == null:
		var v := PackedVector3Array()
		var u := PackedVector2Array()
		var idx := PackedInt32Array()
		for i in 193:
			for j in 11:
				v.append(Vector3(i / 192.0, 0, 0)); u.append(Vector2(i / 192.0, j / 10.0))
				if i < 192 and j < 10:
					var a := i * 11 + j
					idx.append_array([a, a + 11, a + 1, a + 1, a + 11, a + 12])
		var n := PackedVector3Array()
		n.resize(v.size()); n.fill(Vector3.UP)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_INDEX] = idx
		_tube = ArrayMesh.new()
		_tube.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var c := Cable.new()
	c.mesh = _tube
	c.wire = material(r, 1.0)
	c.material_override = c.wire
	c.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(c)
	return c

## Points in the space of the cable's parent, which must not be turned or scaled.
func lay(p: PackedVector3Array) -> void:
	var s := PackedVector3Array()
	var length := 0.0
	var box := AABB(p[0], Vector3.ZERO)
	var side := Vector3.ZERO
	for i in N:
		var t := (p[mini(i + 1, N - 1)] - p[maxi(i - 1, 0)]).normalized()
		if i == 0: side = t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized()
		else:
			side = (side - t * side.dot(t)).normalized()        # carried along the cable, so the twist never jumps
			length += p[i].distance_to(p[i - 1])
			box = box.expand(p[i])
		s.append(side)
	wire.set_shader_parameter("pts", p); wire.set_shader_parameter("sides", s); wire.set_shader_parameter("len", length)
	custom_aabb = box.grow(0.3)

## Spreads N points evenly along a smooth line through a few.
static func through(q: Array) -> PackedVector3Array:
	var c := Curve3D.new()
	for i in q.size():
		var h: Vector3 = (q[mini(i + 1, q.size() - 1)] - q[maxi(i - 1, 0)]) / 6.0
		c.add_point(q[i], -h, h)
	var out := PackedVector3Array()
	for i in N: out.append(c.sample_baked(c.get_baked_length() * i / (N - 1.0), true))
	return out
