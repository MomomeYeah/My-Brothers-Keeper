class_name Mist
static func add(parent: Node3D, y: float, size: float, tint: Color, density := 1.0, cover := 0.35, scale := 0.002) -> MeshInstance3D:
	var n := FastNoiseLite.new()
	n.frequency = 0.008
	n.fractal_octaves = 5
	var t := NoiseTexture2D.new()
	t.width = 512; t.height = 512; t.seamless = true; t.generate_mipmaps = true
	t.noise = n
	var m := ShaderMaterial.new()
	m.shader = load("res://shared/mist.gdshader")
	m.set_shader_parameter("noise", t)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("density", density)
	m.set_shader_parameter("cover", cover)
	m.set_shader_parameter("scale", scale)
	var p := PlaneMesh.new()
	p.size = Vector2(size, size)
	var mi := Kit.shape(parent, p, Vector3(0, y, 0), m) as MeshInstance3D
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
