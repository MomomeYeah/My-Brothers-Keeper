class_name Vista extends Node3D
## Everything that isn't the head: sky, cloud, the robot's body and the land. reveal() blows the cloud away.
## The middle of the face is at the origin, looking straight up. South (+z) is the chin, and the body lies back that way.
## Sizes are act one's and the ride's: a hand about 330 m long, shoulders about 1 km across. The pose is new.

const FLOOR := -1450.0
const TO_SUN := Vector3(-0.62, 0.36, 0.42)
var env: Environment
var sun: DirectionalLight3D
var cloud: ShaderMaterial
var sea: MeshInstance3D
var skin: ShaderMaterial
var eyes: Array = []               # the shafts of light
var eye_mats: Array = []           # materials with an `eye` to light
var front := 0.0
var shown := false
var _hills := FastNoiseLite.new()
var _time := 0.0
const RISE := 170.0                 # how far up what you stand on goes, and how long it takes
const RISING := 19.0
var _up := 0.0
var _top: Node3D
var _who: Player
var _room := 0.0
var _home := 0.0

func _ready() -> void:
	_sky()
	skin = Ground.shader("face", {"size": 3.5, "line": 0.7})
	_body()
	_land()
	cloud = Ground.shader("clouds", {"to_sun": TO_SUN, "air": Vector3(0.74, 0.74, 0.76)})
	var pm := PlaneMesh.new(); pm.size = Vector2(120000, 120000)
	sea = MeshInstance3D.new(); sea.mesh = pm; sea.material_override = cloud
	sea.position.y = -6.0
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)

func _sky() -> void:
	env = Kit.environment(self)
	var s := ProceduralSkyMaterial.new()
	s.sky_top_color = Color(0.24, 0.38, 0.58); s.sky_horizon_color = Color(0.78, 0.74, 0.70)
	s.ground_horizon_color = Color(0.78, 0.74, 0.70); s.ground_bottom_color = Color(0.55, 0.55, 0.58)
	s.sky_curve = 0.12; s.sun_angle_max = 12.0; s.sun_curve = 0.1
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new(); env.sky.sky_material = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.72, 0.75)
	env.fog_density = 0.00007
	env.fog_sky_affect = 0.0
	env.fog_sun_scatter = 0.15
	sun = Kit.sun(self, -TO_SUN, Color(1.0, 0.86, 0.68), 1.5, 900.0)

# ---------------------------------------------------------------- the robot

## A limb: a round skin along a line of points. size(u) gives half its width along `side` and half its depth.
func _tube(pts: Array, side: Vector3, size: Callable, rough := 6.0, seg := 40, per := 14) -> void:
	var line := Curve3D.new()
	line.bake_interval = 5.0
	for k in pts.size():
		var t: Vector3 = (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]) * 0.17
		line.add_point(pts[k], -t, t)
	var l := line.get_baked_length(); var h := per * pts.size()
	Ground.show(self, Ground.grid(seg + 1, h, func(i: int, j: int):
		var u := j / float(h - 1)
		var p := line.sample_baked(u * l)
		var d := (line.sample_baked(minf(u * l + 4.0, l)) - line.sample_baked(maxf(u * l - 4.0, 0.0))).normalized()
		var s := (side - d * side.dot(d)).normalized()
		var n := s.cross(d)
		var a := (i % seg) * TAU / seg
		var r: Vector2 = size.call(u)
		var out := s * cos(a) * r.x + n * sin(a) * r.y
		return p + out + out.normalized() * rough * Ground.noise3((p + out) * 0.9) * minf(1.0, r.x / 30.0),
		func(i: int, j: int): return Color(0.42 + 0.5 * Ground.noise(i * 9.0 + pts[0].x, j * 9.0), 0, 0), true), skin)

static func _round(u: float, e := 0.12) -> float: return sqrt(clampf(1.0 - pow(1.0 - minf(u, 1.0 - u) / e, 2.0), 0.0, 1.0)) if minf(u, 1.0 - u) < e else 1.0

func _hand(w: Vector3, up: Vector3, side: Vector3, palm: Vector3, curl: Array) -> void:
	_tube([w, w + up * 80, w + up * 170], side, func(u: float): return Vector2(lerpf(62, 104, smoothstep(0.0, 0.6, u)), 40) * _round(u, 0.1), 5.0)
	for k in 4:
		var at := w + up * (158 - 8 * absf(k - 1.4)) + side * (k - 1.5) * 50.0
		var pts := [at]
		var bend: float = 0.15
		for q in 3:
			bend += curl[k]
			at += (up * cos(bend) + palm * sin(bend) + side * (k - 1.5) * 0.05) * ([74.0, 52.0, 40.0][q] * (1.0 - 0.07 * absf(k - 1.4)))
			pts.append(at)
		_tube(pts, side, func(u: float): return Vector2.ONE * (23.0 - 4.0 * u) * _round(u, 0.1) * (1.0 - 0.13 * pow(absf(cos(u * PI * 3.0)), 8.0)), 3.0, 24, 12)
	var t := w + up * 40 - side * 70
	_tube([t, t - side * 62 + up * 42 + palm * 20, t - side * 92 + up * 105 + palm * 48, t - side * 88 + up * 150 + palm * 78], palm,
		func(u: float): return Vector2.ONE * (31.0 - 8.0 * u) * _round(u, 0.1), 3.0, 24, 12)

func _body() -> void:
	# neck and trunk, lying back from under the chin
	_tube([Vector3(0, -250, 120), Vector3(0, -330, 420)], Vector3.RIGHT, func(_u: float): return Vector2(125, 120), 8.0)
	_tube([Vector3(0, -330, 330), Vector3(0, -430, 640), Vector3(0, -650, 1050), Vector3(0, -900, 1480), Vector3(0, -1130, 1950)], Vector3.RIGHT,
		func(u: float): return Vector2(lerpf(lerpf(300, 480, smoothstep(0.0, 0.22, u)), 330, smoothstep(0.35, 0.72, u)), lerpf(130, 215, smoothstep(0.0, 0.3, u))) * _round(u, 0.09), 14.0, 72, 18)
	for s: float in [-1.0, 1.0]:
		_tube([Vector3(s * 170, -330, 470), Vector3(s * 200, -400, 690), Vector3(s * 190, -545, 860)], Vector3.RIGHT, func(u: float): return Vector2(165, 130) * _round(u, 0.3), 10.0)      # chest plates
		_tube([Vector3(s * 420, -400, 560), Vector3(s * 620, -350, 610)], Vector3.BACK, func(u: float): return Vector2(175, 165) * _round(u, 0.45), 9.0)                     # shoulder
		var elbow := Vector3(s * 1010, -520, 960); var wrist := Vector3(s * 640, -25, 690)
		_tube([Vector3(s * 560, -360, 610), elbow], Vector3.UP, func(u: float): return Vector2.ONE * lerpf(120, 92, u) * _round(u, 0.07), 9.0)
		_tube([elbow, wrist], Vector3.UP, func(u: float): return Vector2.ONE * lerpf(104, 62, u) * _round(u, 0.07), 8.0)
		var up := Vector3(-s * 0.16, 0.97, -0.18).normalized()
		var side := Vector3(s * 0.75, 0.12, 0.66); side = (side - up * side.dot(up)).normalized()
		var palm := side.cross(up) * s
		if palm.z < 0.0: palm = -palm
		_hand(wrist - up * 20, up, side, palm,           # palms away from the head, and so thumbs nearest it
			 [0.30, 0.22, 0.20, 0.26] if s < 0 else [0.10, 0.16, 0.34, 0.46])
		# legs: knees drawn up, feet flat on the ground
		var knee := Vector3(s * 430, -120, 2950); var ankle := Vector3(s * 470, -1370, 3560)
		_tube([Vector3(s * 230, -1120, 1900), knee], Vector3.RIGHT, func(u: float): return Vector2.ONE * lerpf(215, 140, u) * _round(u, 0.06), 12.0, 48, 20)
		_tube([knee, ankle], Vector3.RIGHT, func(u: float): return Vector2.ONE * lerpf(150, 100, u) * _round(u, 0.06), 11.0, 48, 20)
		for j: Array in [[knee, 158.0], [ankle, 112.0], [elbow, 112.0], [wrist, 62.0]]:                    # joints
			_tube([j[0] - Vector3(j[1], 0, 0), j[0] + Vector3(j[1], 0, 0)], Vector3.UP, func(u: float): return Vector2.ONE * j[1] * 1.04 * _round(u, 0.3), 3.0, 36, 9)
		_tube([ankle + Vector3(0, -30, -130), ankle + Vector3(0, -40, 520)], Vector3.RIGHT, func(u: float): return Vector2(135, 75) * _round(u, 0.14), 8.0)
	# the way in to the heart, from act two
	var ember := Kit.mat(Color(1.0, 0.45, 0.12), 0.5, 0, 1.6)
	for k in 9:
		var a := k * TAU / 9
		Kit.box(self, Vector3(52, 9, 9), Vector3(cos(a) * 92, -478 - sin(a) * 52, 985 + sin(a) * 105), ember, false, Vector3(0, -a + PI / 2, 0))

# ---------------------------------------------------------------- the land

func _rise(x: float, z: float) -> float:
	var r := Vector2(x, z - 1200.0).length()                       # from the middle of the robot
	var n := _hills.get_noise_2d(x, z); var m := _hills.get_noise_2d(x * 3.1 + 900, z * 3.1)
	var ridge := 1.0 - absf(_hills.get_noise_2d(x * 0.55 - 3000, z * 0.55)) * 2.4
	var y := 26.0 * m + 150.0 * n * smoothstep(2200, 7000, r)
	y += pow(maxf(ridge, 0.0), 3.0) * 1900.0 * smoothstep(3800, 11000, r) * (0.7 + 0.5 * m) * smoothstep(-0.25, 0.25, _hills.get_noise_2d(x * 0.2, z * 0.2 + 5000))
	y += 90.0 * exp(-pow((r - 3300.0) / 420.0, 2.0)) * (1.0 + m)      # the edge of what it crushed when it sat down
	# what it leans back on
	y += 1120.0 * exp(-(x * x) / 1.9e6 - pow(z + 950.0, 2) / 0.75e6) * (0.85 + 0.5 * m)
	return FLOOR + y

func _land() -> void:
	_hills.frequency = 0.00022; _hills.fractal_octaves = 6; _hills.seed = 8
	var w := 401; var h := 190
	var at := func(i: int, j: int) -> Vector3:
		var a := (i % (w - 1)) * TAU / (w - 1); var r := 240.0 * pow(220.0, j / float(h - 1))
		var p := Ground.polar(r, a)
		return Vector3(p.x, _rise(p.x, p.z), p.z)
	var tint := func(i: int, j: int) -> Color:
		var p: Vector3 = at.call(i, j)
		var r := Vector2(p.x, p.z - 1200.0).length() * (1.0 + 0.5 * _hills.get_noise_2d(p.z, p.x))
		var heal := smoothstep(3200, 11000, r)
		var c := Color(0.10, 0.085, 0.075).lerp(Color(0.30, 0.22, 0.155), smoothstep(1500, 4200, r)).lerp(Color(0.40, 0.36, 0.18), smoothstep(3600, 7000, r)).lerp(Color(0.16, 0.27, 0.09), smoothstep(6000, 12000, r))
		var up := p.y - FLOOR
		c = c.lerp(Color(0.33, 0.31, 0.29), smoothstep(500, 1000, up) * 0.9)
		c = c.lerp(Color(0.92, 0.93, 0.96), smoothstep(1300, 1650, up + 200 * _hills.get_noise_2d(p.x * 5, p.z * 5)))
		return Color(c.r, c.g, c.b, 1.0 - heal)
	var mi := Ground.show(self, Ground.grid(w, h, at, tint, true), Ground.shader("land"))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# water has come back further out
	var pm := PlaneMesh.new(); pm.size = Vector2(110000, 110000)
	var wm := Kit.mat(Color(0.05, 0.13, 0.18), 0.12, 0.3)
	var lake := Kit.shape(self, pm, Vector3(0, FLOOR - 48, 0), wm) as MeshInstance3D
	lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# towns: stumps near the robot, whole ones far away
	var rng := RandomNumberGenerator.new(); rng.seed = 77
	var broken := []; var whole := []
	for c in 46:
		var a := rng.randf() * TAU; var r := lerpf(2000, 15000, pow(rng.randf(), 1.4))
		var mid := Ground.polar(r, a) + Vector3(0, 0, 1200)
		if absf(mid.x) < 900 and mid.z < 4400 and mid.z > -2000: continue
		for k in 60:
			var p := mid + Vector3(rng.randfn(), 0, rng.randfn()) * 260.0
			var y := _rise(p.x, p.z)
			if y > FLOOR + 420 or y < FLOOR - 40: continue
			var hurt := 1.0 - smoothstep(3500, 9000, r)
			var tall := rng.randf_range(35, 170) * lerpf(1.0, rng.randf_range(0.15, 0.7), hurt)
			var b := Basis.from_euler(Vector3(rng.randfn(), 0, rng.randfn()) * 0.28 * hurt + Vector3(0, rng.randf() * TAU, 0))
			(broken if hurt > 0.5 else whole).append(Transform3D(b.scaled_local(Vector3(rng.randf_range(22, 55), tall, rng.randf_range(22, 55))), Vector3(p.x, y + tall * 0.42, p.z)))
	Ground.many(self, BoxMesh.new(), broken, Kit.mat(Color(0.13, 0.115, 0.105)), false)
	Ground.many(self, BoxMesh.new(), whole, Kit.mat(Color(0.62, 0.58, 0.52)), false)

# ---------------------------------------------------------------- the reveal

func add_eyes(at: Array) -> void:
	for p in at:
		var m := Ground.shaft(self, p, 20.0, 5200.0, Color(0.5, 0.85, 1.0), 0.0)
		eyes.append(m.material_override)

## `top` is the ground the last lever stands on. It rises, because from the face itself the body is out of sight below the chin. Without one, nothing does.
func reveal(player: Player, top: Node3D, room: float) -> void:
	if shown: return
	shown = true
	Sfx.play("unlock", 0.0, 0.6)
	await get_tree().create_timer(1.6, false).timeout
	Sfx.play("awe_sleeper", -4.0)
	Sfx.play("thump", 2.0); player.shake(0.5)
	var tw := create_tween().set_parallel()
	for m in eye_mats: tw.tween_method(func(v): m.set_shader_parameter("eye", v), 0.0, 1.0, 3.0)
	for m in eyes: tw.tween_method(func(v): m.set_shader_parameter("power", v), 0.0, 0.55, 2.5).set_delay(1.8)
	await get_tree().create_timer(4.6, false).timeout
	Sfx.play("boom", 3.0, 0.7); Sfx.play("rumble", 0.0, 0.7)
	player.shake(1.0)
	_time = 0.0001
	if top: _top = top; _who = player; _room = room; _home = top.position.y; _up = 0.0001
	var t2 := create_tween().set_parallel()
	t2.tween_property(env, "fog_density", 0.000018, 16.0).set_trans(Tween.TRANS_SINE)
	t2.tween_property(sun, "light_energy", 1.7, 14.0)
	for m in eyes: t2.tween_method(func(v): m.set_shader_parameter("power", v), 0.55, 0.05, 11.0).set_delay(5.0)

func _physics_process(dt: float) -> void:
	if _up <= 0.0 or _up >= RISING: return
	var was := smoothstep(0.0, RISING, _up)
	_up = minf(_up + dt, RISING)
	var now := smoothstep(0.0, RISING, _up)
	_top.position.y = _home + RISE * now
	_top.force_update_transform()
	# you go up with it, and can't fall off until it stops
	var p := _who.global_position; var c := _top.global_position
	var out := Vector2(p.x - c.x, p.z - c.z).limit_length(_room)
	_who.global_position = Vector3(c.x + out.x, p.y + RISE * (now - was), c.z + out.y)
	if _up >= RISING: Sfx.play("boom", -6.0, 1.1)

## The edge of the cloud runs out from the head, slowly enough at first to watch it go.
func _process(dt: float) -> void:
	if _time <= 0.0 or not sea.visible: return
	_time += dt
	front = 260.0 * _time + 11.0 * pow(_time, 3.0)
	cloud.set_shader_parameter("front", front)
	cloud.set_shader_parameter("fade", 1.0 - smoothstep(24000.0, 50000.0, front))
	if front > 50000.0: sea.visible = false
