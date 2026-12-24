class_name Batch
## Merges many primitives into one mesh, one surface per material.
var _st := {}

func add(mesh: Mesh, xf: Transform3D, m: Material) -> void:
	if not _st.has(m):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[m] = s
	_st[m].append_from(mesh, 0, xf)

func box(size: Vector3, pos: Vector3, m: Material, rot := Vector3.ZERO) -> void:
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
