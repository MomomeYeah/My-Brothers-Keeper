extends Node3D
## THE MODEL: the table-top model and the world outside are the same object.

const RATIO := 1.0 / 300.0
const WEST := 4
const SKY_Y := 900.0
const BASE_Y := -60.0
const TOP := 0.92
const SUN_SLOPE := 0.2126 # tan(12 degrees)
const NAMES := {"tower": "the tower", "ring": "the ring", "dome": "the dome", "bridge": "the bridge"}

var player: Player
var env: Environment
var board := {}      # socket index -> kind
var held := ""
var plinth := ""
var small := {}      # kind -> hand-sized mesh
var real := {}       # kind -> colossal node
var landed := {}
var tweens := {}
var door: Node3D
var door_open := 0.0
var clear_time := 0.0
var lens_mat: StandardMaterial3D
var dust: GPUParticles3D
var seen_outside := false
var gate_l: Node3D
var gate_r: Node3D
var gate_opening := false
var others: Array = []
var finished := false

var m_wall: Material
var m_floor: Material
var m_dark: Material
var m_brass: Material
var m_lamp: Material

func _ready() -> void:
	m_wall = Kit.stone(Color(0.8, 0.71, 0.6), 0.25, 0.92, 0.0, true, Vector2(1.6, 0.75), 0.025)
	m_floor = Kit.stone(Color(0.66, 0.6, 0.53), 0.12, 0.85, 0.0, true, Vector2(1.5, 1.5), 0.025)
	m_dark = Kit.stone(Color(0.2, 0.13, 0.09), 0.6, 0.55)
	m_brass = Kit.mat(Color(0.85, 0.62, 0.3), 0.3, 0.9)
	m_lamp = Kit.mat(Color(1.0, 0.7, 0.38), 1, 0, 4.0)
	_sky()
	_room()
	_terrace()
	_world()
	_table()
	board = {7: "tower", 3: "ring", 1: "dome"}
	for i in board:
		_show_small(board[i], _socket_small(i), i)
		_put_real(board[i], i, true)
	_bridge_pickup()
	player = Player.spawn(self, Vector3(0, 0.05, 3.9))
	HUD.title("The Model", "")
	Sfx.loop("drone_warm", -20.0)
	await get_tree().create_timer(5.0, false).timeout
	HUD.now("A model on the table. Three of its pieces are loose.")

# ---------------------------------------------------------------- building

func _sky() -> void:
	env = Kit.environment(self)
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.2, 0.32, 0.5)
	sm.sky_horizon_color = Color(0.95, 0.66, 0.42)
	sm.ground_horizon_color = Color(0.95, 0.66, 0.42)
	sm.ground_bottom_color = Color(0.45, 0.35, 0.33)
	sm.sky_curve = 0.12
	sm.sun_angle_max = 12.0
	sm.sun_curve = 0.08
	var sky := Sky.new()
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.85)
	env.fog_enabled = true
	env.fog_light_color = Color(0.66, 0.44, 0.38)
	env.fog_density = 0.0008
	env.fog_sky_affect = 0.0
	env.fog_sun_scatter = 0.06
	env.volumetric_fog_enabled = true
	env.volumetric_fog_length = 40.0
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_ambient_inject = 0.0
	var sun := Kit.sun(self, Vector3(1, -SUN_SLOPE, 0), Color(1.0, 0.74, 0.46), 3.2, 900.0)
	sun.light_volumetric_fog_energy = 9.0

func _room() -> void:
	# interior is 10 x 10 x 4.5; +X is east (the door), -X is west (the sun)
	Kit.wall(self, Vector3(-5.5, 0, 5), Vector3(5.5, 5, 5.5), m_wall)
	Kit.wall(self, Vector3(-5.5, 0, -5.5), Vector3(5.5, 5, -5), m_wall)
	Kit.wall(self, Vector3(-6, 4.5, -6), Vector3(6, 5.2, 6), m_wall)
	# west wall with three slits
	Kit.wall(self, Vector3(-5.5, 0, -5), Vector3(-5, 3.25, 5), m_wall)
	Kit.wall(self, Vector3(-5.5, 3.75, -5), Vector3(-5, 4.5, 5), m_wall)
	var z := -5.0
	for s in [-2.5, 0.0, 2.5]:
		Kit.wall(self, Vector3(-5.5, 3.25, z), Vector3(-5, 3.75, s - 0.2), m_wall)
		z = s + 0.2
	Kit.wall(self, Vector3(-5.5, 3.25, z), Vector3(-5, 3.75, 5), m_wall)
	# east wall with a doorway
	Kit.wall(self, Vector3(5, 0, -5), Vector3(5.5, 4.5, -3.6), m_wall)
	Kit.wall(self, Vector3(5, 2.5, -3.6), Vector3(5.5, 4.5, -2.0), m_wall)
	Kit.wall(self, Vector3(5, 0, -2.0), Vector3(5.5, 4.5, 5), m_wall)
	door = Kit.wall(self, Vector3(5.1, 0, -3.6), Vector3(5.35, 2.5, -2.0), m_dark)
	for i in 3:
		Kit.box(door, Vector3(0.05, 0.05, 1.5), Vector3(-0.13, -0.8 + i * 0.8, 0), m_brass, false)
	# the eye that watches the sun
	lens_mat = Kit.mat(Color(1.0, 0.55, 0.15), 0.1, 0, 1.0)
	Kit.cyl(self, 0.34, 0.34, 0.12, Vector3(4.97, 1.37, 2.5), m_brass, false, Vector3(0, 0, PI / 2))
	Kit.cyl(self, 0.22, 0.22, 0.16, Vector3(4.95, 1.37, 2.5), lens_mat, false, Vector3(0, 0, PI / 2))
	Kit.wall(self, Vector3(4.94, 0.02, -2.0), Vector3(5.0, 0.07, 2.5), m_brass, false)
	Kit.wall(self, Vector3(4.94, 0.02, 2.47), Vector3(5.0, 1.05, 2.53), m_brass, false)
	# reading stand in the beam
	Kit.cyl(self, 0.2, 0.28, 1.28, Vector3(4.3, 0.64, 2.5), m_dark)
	Kit.use(self, Vector3(0.6, 0.8, 0.6), Vector3(4.3, 1.5, 2.5), _plinth_prompt, _use_plinth)
	Kit.note(self, Vector3(4.96, 1.6, -0.6), -PI / 2, "CUT INTO THE STONE",
		"The eye keeps the door.\n\nAll day it watches the sun, and while it watches, nothing leaves.\n\nLet it rest.")
	Kit.note(self, Vector3(-2.6, 1.55, -4.96), 0.0, "A NOTE, PINNED TO THE WALL",
		"I have been here nine days and I have stopped trying the door.\n\nThe model is beautiful work. Every window is cut. But whoever made it left the pieces loose, and I cannot find anything to say where they belong.\n\nWhen I move them there is thunder. I have decided not to think about that.")
	# furniture
	Kit.wall(self, Vector3(-4.9, 0, 4.2), Vector3(-1.5, 1.0, 4.95), m_dark)
	for i in 14:
		var h := 0.22 + 0.1 * fmod(i * 0.37, 1.0)
		Kit.box(self, Vector3(0.07 + 0.02 * (i % 3), h, 0.24), Vector3(-4.6 + i * 0.12, 1.0 + h / 2, 4.6),
			Kit.mat(Color.from_hsv(fmod(i * 0.13, 1.0), 0.35, 0.35), 0.8), false)
	for c in [Vector3(-4.2, 2.6, -4.2), Vector3(4.2, 2.6, 4.2), Vector3(-4.2, 2.6, 4.0)]:
		Kit.ball(self, 0.09, c, m_lamp)
		Kit.lamp(self, c, Color(1, 0.7, 0.4), 0.9, 6.0)
	var l := Kit.lamp(self, Vector3(0, 3.3, 0), Color(1, 0.8, 0.55), 1.6, 5.0, true)
	l.light_size = 0.1
	(Kit.cyl(self, 0.05, 0.4, 0.25, Vector3(0, 3.5, 0), m_brass, false) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Kit.cyl(self, 0.015, 0.015, 0.9, Vector3(0, 4.05, 0), m_brass, false)
	# passage: east out of the door, round the north side, then west into the open
	Kit.wall(self, Vector3(8.5, 0, -9.75), Vector3(9, 4, -1), m_wall)
	Kit.wall(self, Vector3(5.5, 0, -1.5), Vector3(8.5, 4, -1), m_wall)
	Kit.wall(self, Vector3(-7, 0, -9.75), Vector3(8.5, 4, -9.25), m_wall)
	Kit.wall(self, Vector3(-7, 0, -6.75), Vector3(5.5, 4, -6.25), m_wall)
	Kit.wall(self, Vector3(5.5, 3.0, -9.75), Vector3(9, 4.2, -1), m_wall)
	Kit.wall(self, Vector3(-7.4, 3.0, -9.75), Vector3(5.5, 4.2, -6.25), m_wall)
	for q in [Vector3(8.4, 2.2, -3), Vector3(6.5, 2.2, -9.1)]:
		Kit.ball(self, 0.07, q, m_lamp)
		Kit.lamp(self, q, Color(1, 0.65, 0.35), 0.7, 5.0)
	dust = GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(4.5, 0.05, 4.5)
	pm.gravity = Vector3(0, -1.3, 0)
	pm.initial_velocity_max = 0.15
	pm.scale_min = 0.4
	dust.process_material = pm
	var q2 := QuadMesh.new()
	q2.size = Vector2(0.02, 0.02)
	var dm := Kit.mat(Color(0.9, 0.8, 0.65))
	dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q2.material = dm
	dust.draw_pass_1 = q2
	dust.amount = 500; dust.lifetime = 2.4; dust.one_shot = true; dust.explosiveness = 0.8
	dust.emitting = false
	dust.position = Vector3(0, 4.4, 0)
	add_child(dust)

func _terrace() -> void:
	Kit.cyl(self, 26, 26, 4, Vector3(0, -2, 0), m_floor)
	Kit.cyl(self, 23, 14, 70, Vector3(0, -39, 0), m_wall, false)
	for i in 8:
		var a := (i + 0.5) * TAU / 8
		Kit.box(self, Vector3(0.6, 1.1, 6.5), Vector3(cos(a), 0, sin(a)) * 25.3 + Vector3(0, 0.55, 0), m_wall, true, Vector3(0, -a, 0))
	Kit.note(self, Vector3(-24.9, 1.5, 9.5), deg_to_rad(68), "CUT INTO THE PARAPET", "The way out is where the sun goes down.\n\nIt was always there. Only the road is missing.")

func _world() -> void:
	var body := Kit.stone(Color(0.6, 0.52, 0.47), 0.02, 0.95, 0.0, false, Vector2(9, 4.5), 0.25)
	var trim := Kit.stone(Color(0.4, 0.34, 0.33), 0.03, 0.9, 0.0, false)
	var glow := Kit.mat(Color(1.0, 0.68, 0.32), 1, 0, 2.5)
	var gold := Kit.mat(Color(1.0, 0.72, 0.3), 0.4, 0.3, 2.2)
	Kit.shape(self, Pieces.base(1.0, body, trim, gold), Vector3(0, BASE_Y, 0), null)
	for k in NAMES:
		var n := Node3D.new()
		var mi := Kit.shape(n, Pieces.build(k, 1.0, body, trim, glow), Vector3.ZERO, null) as MeshInstance3D
		mi.extra_cull_margin = 200.0
		if k == "bridge":
			mi.position.y = 0.03
			_solid(n, Vector3(276, 4, 12), Vector3(-78, 58.02, 0))
			for z in [-5.7, 5.7]:
				_solid(n, Vector3(276, 2.6, 0.5), Vector3(-78, 61.3, z))
		n.position.y = SKY_Y * 4
		n.visible = false
		add_child(n)
		real[k] = n
		landed[k] = false
	# gate floor and doors
	Kit.wall(self, Vector3(-346, -8, -12), Vector3(-300, 0, 12), m_floor)
	for z in [-12.2, 12.2]:
		Kit.wall(self, Vector3(-346, 0, z - 0.3), Vector3(-326, 1.1, z + 0.3), m_wall)
	Kit.wall(self, Vector3(-346.3, 0, -12.5), Vector3(-345.7, 1.1, 12.5), m_wall)
	gate_l = Kit.box(self, Vector3(4, 34, 12), Vector3(-313, 17, -6), m_wall)
	gate_r = Kit.box(self, Vector3(4, 34, 12), Vector3(-313, 17, 6), m_wall)
	for g in [gate_l, gate_r]:
		for i in 5:
			Kit.box(g, Vector3(4.4, 0.4, 10), Vector3(0, -13 + i * 6.5, 0), m_brass, false)
	# ground and mist
	var pm := PlaneMesh.new()
	pm.size = Vector2(9000, 9000)
	Kit.shape(self, pm, Vector3(0, BASE_Y - 1, 0), Kit.mat(Color(0.5, 0.4, 0.36)))
	Mist.add(self, BASE_Y + 14, 9000, Color(0.86, 0.6, 0.45), 0.95, 0.32, 0.0016)
	Mist.add(self, BASE_Y + 26, 9000, Color(0.92, 0.68, 0.52), 0.6, 0.5, 0.0023)
	# the other tables, unseen until the gate opens
	var k_list := ["tower", "ring", "dome"]
	var bmesh := Pieces.base(1.0, body, trim, gold)
	var spots := [Vector3(-1050, 0, 90), Vector3(-1450, 0, -720), Vector3(-1500, 0, 820), Vector3(-2050, 0, 60), Vector3(-2350, 0, -1250), Vector3(-2500, 0, 1150), Vector3(-3000, 0, -350)]
	for si in spots.size():
		var o := Node3D.new()
		o.position = spots[si] + Vector3(0, BASE_Y, 0)
		o.visible = false
		add_child(o)
		var parts: Array = [Kit.shape(o, bmesh, Vector3.ZERO, null)]
		parts.append(Kit.cyl(o, 26, 14, 60, Vector3(0, 30, 0), m_wall, false))
		parts.append(Kit.box(o, Vector3(16, 5, 16), Vector3(0, 62, 0), m_wall, false))
		parts.append(Kit.box(o, Vector3(1, 3, 10), Vector3(8.2, 62, 0), Kit.mat(Color(1, 0.7, 0.35), 1, 0, 8.0), false))
		var movers := []
		for ki in 3:
			var h := Node3D.new()
			o.add_child(h)
			_orient(h, (si * 3 + ki * 3 + 1) % 8, 0.0)
			parts.append(Kit.shape(h, (real[k_list[ki]].get_child(0) as MeshInstance3D).mesh, Vector3.ZERO, null))
			movers.append(h)
		others.append({"node": o, "parts": parts, "movers": movers, "n": si})

func _solid(n: Node3D, size: Vector3, pos: Vector3) -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	cs.shape = s
	b.add_child(cs)
	b.position = pos
	n.add_child(b)

func _table() -> void:
	Kit.cyl(self, 1.2, 1.2, 0.08, Vector3(0, TOP - 0.04, 0), m_dark)
	Kit.cyl(self, 0.35, 0.6, TOP - 0.08, Vector3(0, (TOP - 0.08) / 2, 0), m_dark)
	Kit.cyl(self, 1.21, 1.21, 0.025, Vector3(0, TOP - 0.05, 0), m_brass, false)
	var body := Kit.stone(Color(0.9, 0.84, 0.74), 6.0, 0.6, 0.0, false)
	var trim := Kit.stone(Color(0.66, 0.55, 0.43), 8.0, 0.5, 0.0, false)
	var gold := Kit.mat(Color(1.0, 0.72, 0.3), 0.3, 0.6, 0.8)
	var glow := Kit.mat(Color(1.0, 0.68, 0.32), 1, 0, 1.2)
	Kit.cyl(self, 1.0, 1.0, 0.006, Vector3(0, TOP + 0.003, 0), Kit.stone(Color(0.72, 0.62, 0.5), 1.5, 0.8), false)
	Kit.shape(self, Pieces.base(RATIO, body, trim, gold), Vector3(0, TOP, 0), null)
	Kit.cyl(self, 26 * RATIO, 14 * RATIO, 60 * RATIO, Vector3(0, TOP + 30 * RATIO, 0), body, false)
	Kit.box(self, Vector3(12, 5.2, 12) * RATIO, Vector3(0, TOP + 62.6 * RATIO, 0), trim, false)
	Kit.box(self, Vector3(16, 4.2, 3.5) * RATIO, Vector3(0.003, TOP + 62.1 * RATIO, -8 * RATIO), trim, false)
	for k in NAMES:
		var mi := MeshInstance3D.new()
		mi.mesh = Pieces.build(k, RATIO, body, trim, glow)
		mi.visible = false
		add_child(mi)
		small[k] = mi
	for i in 8:
		var p := _socket_small(i)
		Kit.cyl(self, 0.1, 0.1, 0.012, p + Vector3(0, 0.004, 0), m_brass, false)
		Kit.use(self, Vector3(0.36, 0.5, 0.36), p + Vector3(0, 0.22, 0), _socket_prompt.bind(i), _use_socket.bind(i))

func _bridge_pickup() -> void:
	var at := Vector3(-16, 0, 11)
	Kit.cyl(self, 0.5, 0.6, 1.0, at + Vector3(0, 0.5, 0), m_wall)
	_show_small("bridge", at + Vector3(0.25, 1.0, 0), 0)
	Kit.use(self, Vector3(1.4, 0.8, 0.9), at + Vector3(0, 1.3, 0),
		func(): return ("Take the bridge" if held == "" else "Your hands are full") if small["bridge"].get_meta("on_stand", true) else "",
		func():
			if held == "" and small["bridge"].get_meta("on_stand", true):
				small["bridge"].set_meta("on_stand", false)
				_to_hand("bridge")
				HUD.now("Another piece of the model. It should go back where it belongs."))

# ---------------------------------------------------------------- pieces

func _socket_small(i: int) -> Vector3:
	var a := i * TAU / 8
	return Vector3(cos(a) * 0.8, TOP + 0.006, sin(a) * 0.8)

func _orient(n: Node3D, i: int, y: float) -> void:
	var a := i * TAU / 8
	n.position = Vector3(cos(a) * 240, y, sin(a) * 240)
	n.rotation.y = -a

func _show_small(kind: String, pos: Vector3, i: int) -> void:
	var mi: MeshInstance3D = small[kind]
	if mi.get_parent() != self:
		mi.reparent(self, false)
	mi.scale = Vector3.ONE
	mi.position = pos
	mi.rotation = Vector3(0, -i * TAU / 8, 0)
	mi.visible = true

func _to_hand(kind: String) -> void:
	held = kind
	var mi: MeshInstance3D = small[kind]
	mi.reparent(player.hand, false)
	mi.position = Vector3(0, -0.12, 0)
	mi.rotation = Vector3(0.1, 0.5 if kind != "bridge" else 1.9, 0)
	mi.scale = Vector3.ONE * (0.55 if kind != "bridge" else 0.4)
	Sfx.play("click", -6.0)

func _put_real(kind: String, i: int, instant := false) -> void:
	var n: Node3D = real[kind]
	if tweens.has(kind): tweens[kind].kill()
	n.visible = true
	if instant:
		_orient(n, i, BASE_Y)
		landed[kind] = true
		return
	_orient(n, i, SKY_Y)
	Sfx.play("rumble", -5.0)
	player.shake(0.35)
	var tw := create_tween()
	tweens[kind] = tw
	tw.tween_property(n, "position:y", BASE_Y, 4.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func():
		landed[kind] = true
		Sfx.play("boom", 0.0)
		player.shake(1.1)
		dust.restart())

func _lift_real(kind: String) -> void:
	var n: Node3D = real[kind]
	if tweens.has(kind): tweens[kind].kill()
	landed[kind] = false
	Sfx.play("rumble", -3.0)
	player.shake(0.6)
	dust.restart()
	var tw := create_tween()
	tweens[kind] = tw
	tw.tween_property(n, "position:y", SKY_Y, 4.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): n.visible = false)

func _socket_prompt(i: int) -> String:
	if board.has(i):
		return ("Lift " + NAMES[board[i]]) if held == "" else "Swap for " + NAMES[board[i]]
	return "" if held == "" else "Place " + NAMES[held]

func _use_socket(i: int) -> void:
	var was: String = board.get(i, "")
	var had := held
	if was == "" and had == "": return
	held = ""
	board.erase(i)
	if had != "":
		board[i] = had
		_show_small(had, _socket_small(i), i)
		_put_real(had, i)
		Sfx.play("click")
	if was != "":
		_lift_real(was)
		_to_hand(was)

func _plinth_prompt() -> String:
	if plinth != "":
		return "Take " + NAMES[plinth] if held == "" else ""
	return "" if held == "" else "Stand %s here" % NAMES[held]

func _use_plinth() -> void:
	if plinth != "" and held == "":
		_to_hand(plinth)
		plinth = ""
	elif plinth == "" and held != "":
		plinth = held
		held = ""
		_show_small(plinth, Vector3(4.3, 1.28, 2.5), 0)
		Sfx.play("click")

# ---------------------------------------------------------------- logic

func in_room() -> bool:
	var p := player.global_position
	return absf(p.x) < 5.1 and absf(p.z) < 5.1

func eye_shaded() -> bool:
	if plinth in ["tower", "dome"]: return true
	if board.get(WEST, "") == "tower" and real["tower"].position.y < 20.0: return true
	var p := player.global_position
	return in_room() and absf(p.z - 2.5) < 0.42 and p.x > 2.9

func _physics_process(dt: float) -> void:
	if player == null: return
	var shaded := eye_shaded()
	lens_mat.emission_energy_multiplier = lerpf(lens_mat.emission_energy_multiplier, 0.05 if shaded else 6.0, dt * 5.0)
	var want := shaded or not in_room() # never lock the player outside
	var prev := door_open
	door_open = move_toward(door_open, 1.0 if want else 0.0, dt / 1.8)
	if (prev == 0.0 and door_open > 0.0) or (prev == 1.0 and door_open < 1.0):
		Sfx.play("door", -4.0)
	door.position.y = 1.25 - 2.6 * smoothstep(0.0, 1.0, door_open)

	# interior exposure eases to exterior along the passage
	var p := player.global_position
	var out := 1.0
	if in_room(): out = 0.0
	elif p.z < -5.5 and p.z > -9.6 and p.x > -7.5 and p.x < 9: out = clampf(inverse_lerp(2.0, -8.0, p.x), 0, 1)
	elif p.x > 5 and p.x < 9 and p.z > -9.6 and p.z < -1: out = 0.0
	var k := 1.0 - exp(-dt * 3.0)
	env.ambient_light_energy = lerpf(env.ambient_light_energy, lerpf(0.13, 0.55, out), k)
	env.volumetric_fog_density = lerpf(env.volumetric_fog_density, lerpf(0.035, 0.0, out), k)

	if out > 0.95 and not seen_outside and p.x < -8:
		seen_outside = true
		player.respawn = Vector3(-13, 0.1, -8)
		Sfx.play("awe_model", -3.0)
		Sfx.loop("wind", -14.0, 5.0)
		await get_tree().create_timer(9.0, false).timeout
		HUD.now("...It was never a model.")
	if p.x < -262 and not gate_opening:
		gate_opening = true
		_open_gate()
	if p.x < -332 and not finished:
		finished = true
		_finale()

func _open_gate() -> void:
	player.respawn = Vector3(-280, 0.1, 0)
	Sfx.play("rumble", 0.0)
	Sfx.play("door", 0.0, 0.5)
	player.shake(0.6)
	var tw := create_tween().set_parallel()
	tw.tween_property(gate_l, "position:z", -18.2, 6.0).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(gate_r, "position:z", 18.2, 6.0).set_trans(Tween.TRANS_CUBIC)
	for o in others:
		o.node.visible = true
		for g in o.parts:
			g.transparency = 1.0
			tw.tween_property(g, "transparency", 0.0, 6.0)
		_animate_other(o)

func _animate_other(o: Dictionary) -> void:
	var i: int = o.n
	while is_inside_tree():
		await get_tree().create_timer(1.0 + fmod(i * 1.7, 3.0), false).timeout
		var h: Node3D = o.movers[i % 3]
		var tw := create_tween()
		tw.tween_property(h, "position:y", 420.0, 5.0).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(func(): _orient(h, (i * 5 + 2) % 8, 420.0))
		tw.tween_property(h, "position:y", 0.0, 5.0).set_trans(Tween.TRANS_SINE)
		await tw.finished
		i += 1

func _finale() -> void:
	Sfx.play("awe_model", 0.0, 0.84)
	for i in 3:
		await get_tree().create_timer(3.2, false).timeout
		Sfx.play("boom", -16.0 + i * 3, 0.8)
		player.shake(0.25)
	HUD.now("Every one of them has a room. Every room has a table.")
	HUD.say("And someone is sitting at each of them.", 4.0)
	await get_tree().create_timer(9.0, false).timeout
	HUD.end_card("The Model", "End of prototype.\n\nDid you guess what the thunder was before you went outside?", Color(0.09, 0.05, 0.03))
