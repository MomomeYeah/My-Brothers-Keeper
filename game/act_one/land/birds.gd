class_name Birds extends MultiMeshInstance3D
## A flock that leaves when the ground is about to move.
const N := 34
var t := 99.0
var from := Vector3.ZERO
var seeds: Array = []

func _init() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		for q in [Vector3(0, 0, -0.35), Vector3(0, 0, 0.35), Vector3(1.3 * s, 0, 0.15)]:
			st.set_uv(Vector2(absf(q.x), 0)); st.set_normal(Vector3.UP); st.add_vertex(q)
	var sh := Shader.new()
	sh.code = "shader_type spatial; render_mode cull_disabled, unshaded, shadows_disabled;
void vertex() { VERTEX.y += UV.x * 0.8 * sin(TIME * 11.0 + INSTANCE_CUSTOM.x * 40.0); }
void fragment() { ALBEDO = vec3(0.05, 0.05, 0.055); }"
	material_override = ShaderMaterial.new()
	material_override.shader = sh
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = st.commit()
	multimesh.instance_count = N
	custom_aabb = AABB(Vector3(-600, -100, -600), Vector3(1200, 500, 1200))
	for i in N:
		seeds.append([randf(), randf(), randf()])
		multimesh.set_instance_custom_data(i, Color(randf(), 0, 0))
	hide()

func scare(p: Vector3) -> void:
	if t < 15.0: return
	t = 0.0; from = p
	show()

func _process(dt: float) -> void:
	if not visible: return
	t += dt
	if t > 24.0: hide(); return
	for i in N:
		var s: Array = seeds[i]
		var u := maxf(0.0, t - s[0] * 1.6)
		var f := func(w: float) -> Vector3:
			var a: float = s[1] * 1.4 + w * (0.22 + 0.06 * s[2])
			return from + Vector3(sin(a) * w * 7.0 + (s[1] - 0.5) * 22.0, w * (3.4 + 2.0 * s[2]) - w * w * 0.05, -cos(a) * w * 3.0 + (s[2] - 0.5) * 22.0)
		var p: Vector3 = f.call(u)
		var q: Vector3 = f.call(u + 0.1)
		multimesh.set_instance_transform(i, Transform3D(Basis.looking_at((q - p).normalized()).scaled(Vector3.ONE * (1.0 if u > 0.0 else 0.001)), p))
