extends Node3D
## BEHIND THE WALL: tidy light puzzles, until the beam goes through something it shouldn't.

const Y := 1.4
const AXIS := Vector3(-250, 0, -50)
const BEAM_MASK := 1 | 4

class Mirror:
	var node: Node3D
	var step := 0
	var turning := 0.0

class Emitter:
	var from: Vector3
	var dir: Vector3
	var on := false
	var width := 0.03
	var segs: Array = []
	var spot: OmniLight3D

var player: Player
var env: Environment
var mirrors: Array = []
var emitters: Array = []
var receivers := {}      # body -> {mat, lit, need, solved, act}
var doors := {}
var said := {}
var panel: StaticBody3D
var panel_mat: ShaderMaterial
var heat := 0.0
var panel_gone := false
var core: StaticBody3D
var core_mat: StandardMaterial3D
var core_heat := 0.0
var awake := false
var cell_mat: ShaderMaterial
var cell_count := 0
var revealed := false
var time_in_c := 0.0
var beam_mat: StandardMaterial3D
var flicker: OmniLight3D
var white: Material
var floor_m: Material
var dark: Material
var steel: Material
var glass: Material

func _ready() -> void:
	white = Kit.stone(Color(0.86, 0.88, 0.9), 0.2, 0.55, 0.0, true, Vector2(2.0, 1.25), 0.02, 0.06)
	floor_m = Kit.stone(Color(0.6, 0.63, 0.66), 0.2, 0.35, 0.0, true, Vector2(2.0, 2.0), 0.015, 0.1)
	dark = Kit.stone(Color(0.3, 0.32, 0.34), 0.3, 0.7, 0.0, true, Vector2(2.4, 1.2), 0.03, 0.6)
	steel = Kit.stone(Color(0.4, 0.42, 0.44), 0.4, 0.5, 0.15, true, Vector2(3.0, 3.0), 0.03, 0.5)
	beam_mat = Kit.mat(Color(0.45, 0.9, 1.0), 1, 0, 5.0)
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	env = Kit.environment(self)
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.06, 0.085)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.85, 1.0)
	env.ambient_light_energy = 0.45
	env.fog_enabled = true
	env.fog_light_color = Color(0.045, 0.085, 0.115)
	env.fog_density = 0.0019
	_rooms()
	_corridor()
	_shaft()
	player = Player.spawn(self, Vector3(0, 0.05, -1.5))
	player.step_sound = "step_clean"
	player.kill_y = -60.0
	HUD.title("Behind the Wall", "")
	Sfx.loop("drone_clean", -24.0)
	await get_tree().create_timer(4.5, false).timeout
	HUD.now("Good morning! Welcome to Room 4417.")
	HUD.say("You have been asleep for an appropriate amount of time.")
	HUD.say("Please guide the light to the glass. Other guests find this satisfying.", 4.5)

func once(id: String) -> bool:
	if said.has(id): return false
	said[id] = true
	return true

# ---------------------------------------------------------------- parts

func _lit_room(x: float, z0: float, z1: float, door_x: float, last := false) -> void:
	var h := 5.0
	Kit.wall(self, Vector3(-x - 0.3, -0.4, z0 + 0.5), Vector3(x + 0.3, 0, z1 - 1.0), floor_m)
	Kit.wall(self, Vector3(-x - 0.3, h, z0 + 0.5), Vector3(x + 0.3, h + 0.4, z1 - 1.0), white)
	Kit.wall(self, Vector3(x, 0, z0), Vector3(x + 0.3, h, z1), white)
	if last:
		# the left wall has one panel that does not quite fit
		Kit.wall(self, Vector3(-x - 0.3, 0, z0), Vector3(-x, h, -36.0), white)
		Kit.wall(self, Vector3(-x - 0.3, 0, -38.0), Vector3(-x, h, z1), white)
		Kit.wall(self, Vector3(-x - 0.3, 2.5, -38.0), Vector3(-x, h, -36.0), white)
		Kit.wall(self, Vector3(-x, 0, z1 - 1.0), Vector3(x, h, z1), white)
	else:
		Kit.wall(self, Vector3(-x - 0.3, 0, z0), Vector3(-x, h, z1), white)
		Kit.wall(self, Vector3(-x, 0, z1 - 1.0), Vector3(door_x - 0.8, h, z1), white)
		Kit.wall(self, Vector3(door_x + 0.8, 0, z1 - 1.0), Vector3(x, h, z1), white)
		Kit.wall(self, Vector3(door_x - 0.8, 2.4, z1 - 1.0), Vector3(door_x + 0.8, h, z1), white)
	var lm := Kit.mat(Color(0.93, 0.97, 1.0), 1, 0, 2.2)
	var n := int(absf(z1 - z0) / 5.0)
	for i in n:
		var z := z0 - (i + 0.5) * absf(z1 - z0) / n
		for sx in [-x * 0.5, x * 0.5]:
			Kit.box(self, Vector3(2.4, 0.06, 1.0), Vector3(sx, h - 0.02, z), lm, false)
		Kit.lamp(self, Vector3(0, 4.0, z), Color(0.92, 0.96, 1.0), 1.1, 11.0, true)

func _mirror(x: float, z: float, step: int, big := 1.0) -> Mirror:
	var m := Mirror.new()
	m.step = step
	var root := Node3D.new()
	root.position = Vector3(x, 0, z)
	add_child(root)
	Kit.cyl(root, 0.16 * big, 0.34 * big, 0.75, Vector3(0, 0.375, 0), steel)
	Kit.blocker(root, Vector3(0.7, 2.0, 0.7) * big, Vector3(0, 1.0, 0))
	m.node = Node3D.new()
	m.node.position.y = Y
	m.node.rotation.y = -step * PI / 8
	root.add_child(m.node)
	var sm := Kit.mat(Color(0.42, 0.62, 0.72), 0.08, 0.15, 0.12)
	var fm := Kit.mat(Color(1.0, 0.6, 0.15), 0.4)
	Kit.box(m.node, Vector3(0.04, 0.9, 0.8) * big, Vector3.ZERO, sm, false)
	for s in [-1, 1]:
		Kit.box(m.node, Vector3(0.09, 0.06, 0.92) * big, Vector3(0, 0.48 * s * big, 0), fm, false)
		Kit.box(m.node, Vector3(0.09, 1.0, 0.06) * big, Vector3(0, 0, 0.43 * s * big), fm, false)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.04, 0.9, 0.8) * big
	cs.shape = bs
	body.add_child(cs)
	body.set_meta("mirror", m)
	m.node.add_child(body)
	Kit.use(root, Vector3(1.1, 1.9, 1.1) * big, Vector3(0, 1.1, 0), func(): return "Turn mirror", _turn.bind(m, 1), _turn.bind(m, -1))
	mirrors.append(m)
	return m

func _turn(m: Mirror, d: int) -> void:
	m.step += d
	Sfx.play("click", -8.0, 1.0 + 0.04 * (posmod(m.step, 8)))
	create_tween().tween_property(m.node, "rotation:y", -m.step * PI / 8, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _emitter(from: Vector3, dir: Vector3, on := true, width := 0.03) -> Emitter:
	var e := Emitter.new()
	e.from = from; e.dir = dir; e.on = on; e.width = width
	var r := Vector3(0, 0, PI / 2) if absf(dir.x) > 0.5 else Vector3(PI / 2, 0, 0)
	Kit.cyl(self, 0.28, 0.28, 0.3, from - dir * 0.05, steel, false, r)
	Kit.cyl(self, 0.13, 0.13, 0.34, from - dir * 0.04, beam_mat, false, r)
	e.spot = Kit.lamp(self, from, Color(0.45, 0.9, 1.0), 1.2, 4.0)
	emitters.append(e)
	return e

func _receiver(pos: Vector3, solve: Callable, dead := false) -> StaticBody3D:
	var m := Kit.mat(Color(0.95, 0.45, 0.12) if not dead else Color(0.12, 0.1, 0.1), 0.15, 0, 0.5 if not dead else 0.0)
	Kit.box(self, Vector3(1.1, 1.1, 0.12), pos + Vector3(0, 0, 0.02), steel, false)
	var b := Kit.box(self, Vector3(0.7, 0.7, 0.2), pos + Vector3(0, 0, 0.05), m) as StaticBody3D
	if dead:
		for i in 3:
			Kit.box(b, Vector3(0.02, 0.6 - i * 0.12, 0.01), Vector3(-0.12 + i * 0.13, 0.02 * i, 0.105), Kit.mat(Color(0.5, 0.5, 0.5)), false, Vector3(0, 0, 0.7 - i * 0.6))
	receivers[b] = {"mat": m, "lit": 0.0, "hit": false, "solved": false, "act": solve, "dead": dead}
	return b

func _door(x: float, z: float) -> Node3D:
	var d := Kit.box(self, Vector3(1.6, 2.4, 0.2), Vector3(x, 1.2, z - 0.5), Kit.mat(Color(0.95, 0.55, 0.15), 0.5))
	Kit.box(d, Vector3(0.04, 2.4, 0.22), Vector3.ZERO, Kit.mat(Color(0.2, 0.2, 0.2)), false)
	return d

func _open(d: Node3D) -> void:
	Sfx.play("unlock", -5.0)
	Sfx.play("door", -8.0, 1.4)
	create_tween().tween_property(d, "position:y", 3.7, 1.2).set_trans(Tween.TRANS_CUBIC)

# ---------------------------------------------------------------- the tests

func _rooms() -> void:
	Kit.wall(self, Vector3(-5.3, 0, 0), Vector3(5.3, 5, 0.5), white)
	_lit_room(5, 0, -12, -2)
	_lit_room(6, -13, -27, -2)
	_lit_room(7, -28, -42, 0, true)
	for t in [["1", 0.0, -12.0], ["2", 1.0, -27.0], ["3", -3.0, -42.0]]:
		Kit.text(self, t[0], Vector3(t[1], 3.6, t[2] + 0.03), Vector3.ZERO, 0.012, Color(0.2, 0.25, 0.3), 128)
	Kit.box(self, Vector3(2.0, 0.4, 1.0), Vector3(-3.6, 0.2, -1.2), Kit.mat(Color(0.8, 0.85, 0.9)))
	Kit.box(self, Vector3(0.5, 0.12, 0.8), Vector3(-4.2, 0.46, -1.2), Kit.mat(Color(0.95, 0.96, 0.98)), false)

	# 1: one mirror
	_emitter(Vector3(-4.9, Y, -6), Vector3(1, 0, 0))
	_mirror(3, -6, 0)
	doors.a = _door(-2, -12)
	_receiver(Vector3(3, Y, -12), func():
		_open(doors.a)
		HUD.now("Excellent. You are now ahead of everyone."))

	# 2: the direct route is blocked, so go diagonally
	_emitter(Vector3(5.9, Y, -16), Vector3(-1, 0, 0))
	_mirror(-4, -16, 2)
	_mirror(2, -22, 4)
	Kit.wall(self, Vector3(-4.8, 0, -21.8), Vector3(-3.2, 5, -20.2), white)
	doors.b = _door(-2, -27)
	_receiver(Vector3(2, Y, -27), func():
		_open(doors.b)
		HUD.now("Wonderful. Your result has been compared with all the others.")
		HUD.say("It is all the others."))

	# 3: the correct answer does nothing
	_emitter(Vector3(6.9, Y, -33), Vector3(-1, 0, 0))
	_mirror(3, -33, 0)
	_mirror(-1, -37, 2)
	_receiver(Vector3(3, Y, -42), func(): pass, true)
	panel_mat = Kit.stone(Color(0.74, 0.76, 0.76), 0.3, 0.6, 0.0, false)
	panel = Kit.box(self, Vector3(0.16, 2.34, 1.84), Vector3(-7.08, 1.2, -37.0), panel_mat, true, Vector3(0.035, 0, 0.012)) as StaticBody3D
	flicker = Kit.lamp(self, Vector3(-7.7, 1.8, -36.0), Color(0.3, 0.7, 1.0), 2.0, 4.0, true)
	for i in 3:
		Kit.box(self, Vector3(0.01, 0.35 + 0.2 * i, 0.03), Vector3(-6.995, 2.35 - i * 0.05, -35.8 + i * 0.12), Kit.mat(Color(0.25, 0.22, 0.2)), false)

func _corridor() -> void:
	# a service gap between the room and its outer shell
	Kit.wall(self, Vector3(-10.4, -0.4, -34.5), Vector3(-7.3, 0, -58), steel)
	Kit.wall(self, Vector3(-10.4, 3.0, -34.5), Vector3(-7.3, 3.3, -58), dark)
	Kit.wall(self, Vector3(-10.4, 0, -34.7), Vector3(-7.3, 3, -34.5), dark)
	Kit.wall(self, Vector3(-10.4, 0, -34.5), Vector3(-10.0, 3, -47.5), dark)
	Kit.wall(self, Vector3(-7.3, 0, -43), Vector3(-7.0, 3, -58), dark)
	Kit.wall(self, Vector3(-10.4, 0, -51.5), Vector3(-7.3, 3, -52), dark)
	for i in 5:
		var pm := Kit.mat(Color(0.3, 0.2, 0.14) if i % 2 else Color(0.18, 0.22, 0.25), 0.6, 0.5)
		Kit.cyl(self, 0.05 + 0.02 * (i % 3), 0.05 + 0.02 * (i % 3), 15, Vector3(-9.85, 2.8 - i * 0.24, -42.4), pm, false, Vector3(PI / 2, 0, 0))
	Kit.lamp(self, Vector3(-8.6, 2.6, -41), Color(1, 0.55, 0.25), 2.6, 9.0, true)
	Kit.ball(self, 0.06, Vector3(-8.6, 2.8, -41), Kit.mat(Color(1, 0.5, 0.2), 1, 0, 4.0))
	Kit.note(self, Vector3(-7.36, 1.5, -44.5), -PI / 2, "MAINTENANCE LOG, HANDWRITTEN",
		"Replaced the glass in 4417 again.\n\nI asked it how many rooms are in use. It said \"all of them are ready\". That isn't what I asked.\n\nI am going to go out and count the lights.")

func _shaft() -> void:
	# outer hull of the player's own block, seen from outside
	Kit.wall(self, Vector3(-10.7, -4, 4), Vector3(-10.4, 0, -60), steel)
	Kit.wall(self, Vector3(-10.7, 3.0, 4), Vector3(-10.4, 9, -60), steel)
	Kit.wall(self, Vector3(-10.7, 0, 4), Vector3(-10.4, 3, -47.5), steel)
	Kit.wall(self, Vector3(-10.7, 0, -51.5), Vector3(-10.4, 3, -60), steel)
	Kit.wall(self, Vector3(-10.7, 9, 4), Vector3(9, 9.4, -60), steel, false)
	Kit.text(self, "4417", Vector3(-10.75, 6.0, -49.5), Vector3(0, -PI / 2, 0), 0.03, Color(0.85, 0.9, 0.95), 128)
	# balcony
	Kit.wall(self, Vector3(-28, -0.4, -43), Vector3(-10.4, 0, -59), steel)
	for r in [[Vector3(-28, 0, -43), Vector3(-27.9, 1.05, -59)], [Vector3(-28, 0, -59), Vector3(-10.7, 1.05, -58.9)], [Vector3(-28, 0, -43.1), Vector3(-10.7, 1.05, -43)]]:
		Kit.wall(self, Vector3(r[0].x, 1.0, r[0].z), Vector3(r[1].x, 1.07, r[1].z), Kit.mat(Color(0.9, 0.5, 0.12), 0.5), false)
		Kit.blocker(self, (r[1] - r[0]).abs() + Vector3(0.05, 3, 0.05), (r[0] + r[1]) * 0.5 + Vector3(0, 1.5, 0))
	for i in 9:
		Kit.box(self, Vector3(0.06, 1.0, 0.06), Vector3(-27.95, 0.5, -43.1 - i * 1.98), steel, false)
		Kit.box(self, Vector3(0.06, 1.0, 0.06), Vector3(-27.95 + i * 2.1, 0.5, -58.95), steel, false)
		Kit.box(self, Vector3(0.06, 1.0, 0.06), Vector3(-27.95 + i * 2.1, 0.5, -43.05), steel, false)
	Kit.cyl(self, 0.3, 0.45, 1.1, Vector3(-24, 0.55, -45), steel)
	_emitter(Vector3(-24, Y, -45), Vector3(0, 0, -1), true, 0.07)
	_mirror(-24, -55, 3, 1.4)
	Kit.lamp(self, Vector3(-14, 3.5, -50), Color(0.6, 0.8, 1.0), 1.2, 12.0)
	Kit.note(self, Vector3(-10.76, 1.6, -53.5), -PI / 2, "STENCILLED ON THE HULL",
		"CORE RELAY 4417\n\nIn the event of total darkness, return light to the core.\n\n(Beneath, scratched with a key: how would you know?)")

	# the other rooms
	cell_mat = ShaderMaterial.new()
	cell_mat.shader = load("res://wall/cells.gdshader")
	var xf: Array[Transform3D] = []
	var wires: Array[Transform3D] = []
	for ring in range(-75, 75):
		for i in 48:
			var a := i * TAU / 48 + (0.5 * TAU / 48 if ring % 2 else 0.0)
			var d := Vector3(cos(a), 0, sin(a))
			var p := AXIS + d * 249.0 + Vector3(0, ring * 17.0 + 2.5, 0)
			if p.x > -45 and absf(p.z + 28) < 52 and absf(p.y - 2.5) < 9: continue
			var b := Basis.looking_at(d) # local +Z faces the axis
			xf.append(Transform3D(b, p))
			var by_room := p.x > -45 and absf(p.z + 28) < 52 and absf(p.y + 25) < 40
			if ring % 3 == 0 and not by_room:
				wires.append(Transform3D(b, p + Vector3(0, 25, 0)))
	cell_count = xf.size() + 1
	var cm := BoxMesh.new()
	cm.size = Vector3(26, 11, 16)
	_multi(cm, xf, cell_mat)
	var wm := BoxMesh.new()
	wm.size = Vector3(0.7, 51, 0.7)
	_multi(wm, wires, Kit.mat(Color(0.12, 0.13, 0.15), 0.7, 0.5))
	var shell := CylinderMesh.new()
	shell.top_radius = 285; shell.bottom_radius = 285; shell.height = 3000
	shell.radial_segments = 96; shell.cap_top = false; shell.cap_bottom = false
	var sm := Kit.mat(Color(0.1, 0.12, 0.14), 0.95)
	sm.cull_mode = BaseMaterial3D.CULL_FRONT
	Kit.shape(self, shell, AXIS, sm)

	# the core
	core_mat = Kit.mat(Color(0.25, 0.5, 0.6), 1, 0, 0.25)
	core = Kit.cyl(self, 16, 16, 2800, AXIS, core_mat) as StaticBody3D
	var cb := Batch.new()
	var dm := Kit.mat(Color(0.1, 0.12, 0.14), 0.6, 0.6)
	for i in range(-60, 61):
		cb.cyl(24, 24, 9, Vector3(0, i * 22.0, 0), dm, Vector3.ZERO, 24)
		cb.cyl(29, 29, 1.5, Vector3(0, i * 22.0, 0), dm, Vector3.ZERO, 24)
	for i in 12:
		var a2 := i * TAU / 12
		cb.box(Vector3(2, 2700, 2), Vector3(cos(a2) * 19, 0, sin(a2) * 19), dm)
	Kit.shape(self, cb.commit(), AXIS, null)
	# four great bridges crossing the drop, at different depths
	for i in 14:
		var a3 := i * 2.4 + 1.0
		var y := (i - 7) * 95.0 + 48.0
		Kit.box(self, Vector3(225, 6, 9), AXIS + Vector3(cos(a3) * 130, y, sin(a3) * 130), dm, false, Vector3(0, -a3, 0))
	var l := Kit.sun(self, Vector3(0.25, -1, 0.1), Color(0.5, 0.72, 0.95), 0.55, 500.0)
	l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY

func _multi(mesh: Mesh, xf: Array[Transform3D], m: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = xf.size()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4417
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), 1))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# ---------------------------------------------------------------- light

func _seg(e: Emitter, i: int, a: Vector3, b: Vector3) -> void:
	while e.segs.size() <= i:
		var cm := CylinderMesh.new()
		cm.top_radius = 1; cm.bottom_radius = 1; cm.height = 1; cm.radial_segments = 8; cm.rings = 12
		var bm := ShaderMaterial.new()
		bm.shader = load("res://shared/beam.gdshader")
		bm.set_shader_parameter("width", e.width * 0.6)
		var mi := Kit.shape(self, cm, Vector3.ZERO, bm) as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		e.segs.append(mi)
	var s: MeshInstance3D = e.segs[i]
	s.visible = true
	var d := b - a
	var yb := d.normalized()
	var xb := yb.cross(Vector3.UP).normalized()
	var w := 1.0
	s.transform = Transform3D(Basis(xb * w, yb * d.length(), xb.cross(yb) * w), (a + b) * 0.5)

func _trace(e: Emitter) -> Node:
	var space := get_world_3d().direct_space_state
	var from := e.from + e.dir * 0.2
	var dir := e.dir
	var n := 0
	var hit_node: Node = null
	while n < 12:
		var q := PhysicsRayQueryParameters3D.create(from, from + dir * 450.0, BEAM_MASK)
		var h := space.intersect_ray(q)
		var end: Vector3 = h.position if h else from + dir * 450.0
		_seg(e, n, from, end)
		n += 1
		e.spot.global_position = end - dir * 0.25
		if not h: break
		hit_node = h.collider
		if not hit_node.has_meta("mirror"): break
		var m: Mirror = hit_node.get_meta("mirror")
		var nn := m.node.global_basis.x.normalized()
		if absf(nn.dot(dir)) < 0.05: break
		dir = (dir - 2.0 * dir.dot(nn) * nn).normalized()
		from = end + dir * 0.06
	for i in range(n, e.segs.size()):
		e.segs[i].visible = false
	return hit_node

func _physics_process(dt: float) -> void:
	if player == null: return
	for b in receivers: receivers[b].hit = false
	var on_panel := false
	var on_core := false
	for e in emitters:
		var h := _trace(e)
		if h == null: continue
		if receivers.has(h): receivers[h].hit = true
		elif h == panel: on_panel = true
		elif h == core: on_core = true
	for b in receivers:
		var r: Dictionary = receivers[b]
		r.lit = clampf(r.lit + (dt if r.hit else -dt) * 2.0, 0, 1)
		if r.dead:
			if r.lit >= 1.0 and once("dead"):
				HUD.now("Yes, that is the correct answer. Unfortunately the glass is broken.")
				HUD.say("Maintenance has been notified. Estimated wait: 212 years.", 4.0)
			continue
		r.mat.emission_energy_multiplier = 0.5 + r.lit * 5.0
		if r.lit >= 1.0 and not r.solved:
			r.solved = true
			r.act.call()
	_panel(on_panel, dt)
	_core(on_core, dt)
	_story(dt)

func _panel(hit: bool, dt: float) -> void:
	if panel_gone: return
	flicker.light_energy = 2.0 if fmod(Time.get_ticks_msec() * 0.001 * 3.1, 1.0) > 0.2 + 0.5 * absf(sin(Time.get_ticks_msec() * 0.0021)) else 0.3
	heat = clampf(heat + (dt if hit else -dt * 0.5), 0, 4.5)
	_glow(pow(heat / 4.5, 2.0) * 4.0)
	if hit and heat > 0.3 and once("heat"):
		Sfx.play("sizzle", -6.0)
		HUD.now("Please stop heating the wall.", 2.4)
		HUD.say("That wall is load-bearing. Emotionally.")
	if heat >= 4.5:
		panel_gone = true
		panel.collision_layer = 0
		Sfx.play("clang", 0.0)
		player.shake(0.5)
		var tw := create_tween()
		tw.tween_property(panel, "rotation:z", PI / 2 - 0.02, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(panel, "position", Vector3(-8.35, 0.1, -37), 0.7).set_ease(Tween.EASE_IN)
		tw.tween_callback(func(): player.shake(0.5); Sfx.play("boom", -8.0, 1.5))
		tw.tween_method(_glow, 4.0, 0.0, 6.0)
		flicker.light_energy = 1.2
		Sfx.loop("wind", -20.0, 3.0)
		HUD.now("Oh.", 3.0)

func _glow(v: float) -> void:
	panel_mat.set_shader_parameter("glow", Vector3(1.0, 0.3, 0.06) * v)

func _core(hit: bool, dt: float) -> void:
	if awake: return
	core_heat = clampf(core_heat + (dt if hit else -dt), 0, 1.6)
	if core_heat >= 1.6:
		awake = true
		_wake()

func _set_wave(v: float) -> void:
	cell_mat.set_shader_parameter("wave", v)

func _wake() -> void:
	Sfx.play("boom", 0.0)
	Sfx.play("awe_wall", 0.0, 1.12)
	player.shake(0.8)
	core_mat.emission = Color(1.0, 0.72, 0.4)
	var tw := create_tween()
	tw.tween_property(core_mat, "emission_energy_multiplier", 3.0, 2.0)
	tw.parallel().tween_method(_set_wave, 0.0, 1500.0, 15.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(env, "fog_light_color", Color(0.15, 0.105, 0.075), 12.0)
	tw.parallel().tween_property(env, "ambient_light_color", Color(1.0, 0.8, 0.6), 10.0)
	HUD.now("Switching on the lights.", 5.0)
	HUD.say("There. Now you can see everybody.", 6.0)
	HUD.say("...", 3.0)
	HUD.say("There is only you. There has only been you for quite some time.", 5.0)
	HUD.say("I kept all the rooms ready. In case.", 5.0)
	await get_tree().create_timer(28.0, false).timeout
	HUD.end_card("Behind the Wall", "End of prototype.\n\nRooms ready: %s.  Guests: 1." % _commas(cell_count))

func _commas(n: int) -> String:
	return str(n) if n < 1000 else "%d,%03d" % [n / 1000, n % 1000]

func _story(dt: float) -> void:
	var p := player.global_position
	if p.z < -13.5 and once("b"):
		player.respawn = Vector3(-2, 0.1, -14)
		HUD.now("This test has two mirrors. We have every confidence in the mirrors.")
	if p.z < -28.5 and p.x > -7 and once("c"):
		player.respawn = Vector3(-2, 0.1, -29)
		HUD.now("This is the last room. It is very difficult. Most guests stay in it.", 4.0)
	if said.has("dead") and not panel_gone:
		time_in_c += dt
		if time_in_c > 14.0 and once("hint"):
			HUD.now("While you wait, please ignore the wall on your left. It is a normal wall.", 4.5)
	var gap := p.x < -7.2
	if gap and once("gap"):
		player.step_sound = "step_metal"
		player.respawn = Vector3(-8.6, 0.1, -40)
		Sfx.loop("drone_clean", -60.0, 3.0)
		Sfx.loop("drone_deep", -16.0, 6.0)
		HUD.now("That isn't a room. I don't have anything to say in there.")
	var out := clampf(inverse_lerp(-44.0, -48.0, p.z), 0, 1) if gap else 0.0
	var amb := 0.45 if not gap else lerpf(0.22, 0.4, out)
	env.ambient_light_energy = lerpf(env.ambient_light_energy, amb, 1.0 - exp(-dt * 2.5))
	if p.x < -10.9 and not revealed:
		revealed = true
		player.respawn = Vector3(-13, 0.1, -49.5)
		Sfx.play("awe_wall", -2.0)
		Sfx.loop("wind", -12.0, 3.0)
		await get_tree().create_timer(8.0, false).timeout
		HUD.now("...Nobody was supposed to see it from this side.", 4.0)
		HUD.say("There are %s rooms. I clean them every morning." % _commas(cell_count), 4.5)
