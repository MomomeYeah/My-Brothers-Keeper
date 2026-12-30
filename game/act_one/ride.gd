class_name Ride extends Node3D
## The way from act one to act two: what comes up among the stones, and the ride that follows.
## ROUGH: built to judge scale and feeling. The body is a plain shape (docs/transition-design.md).
##
## The hand never moves. path() says where it would be, and everything else, sun and sky included, is moved the opposite way.
## "Home" is the world as it stood before the ride. Places below are given there, north being -z, and `home` leads back to it.
const RING := Vector3(0, 0, -5)                             # the ring of paving in the middle of the Hollow
const FENCE := 6.9
const LID := 0.19                                           # how high the leaves lie when shut, and how far down the console starts
const DOWN := -4.3
const MOUTH := 1.5
const BOARD := 4.0                                          # how long each part takes: the railings and the jolt, the swing, the last of the way in
const SWING := 36.0
const ENTER := 13.0
const HUSH := 2.6                                           # the end of that, while the sounds die away
const TURN := PI / 2                                        # as far as an arm can turn it inwards: the ridges end up to the left of the body, the west ridge furthest from it
const REACH := 450.0                                        # from the elbow to the middle of the Hollow. The elbow moves, and the arm turns about it
const ELBOW := [Vector3(0, 0, 450), Vector3(-305, 90, 590)]
const IN := Vector3(22, 0, 290)                             # then the elbow is brought this much further, and the hand with it, into the body
const PUSH := 0.26                                          # turning a little more as it goes in, so that the arm trails behind
const RAMP := 0.62                                          # how far through the swing that starts
const LIGHT := BOARD + SWING * 0.6                          # when light starts to run in along the pathways, and how long it takes to reach the opening
const RUN := 9.0
const GATHER := 13.0                                        # how long it takes to get up to speed, and how much faster still it is by the end
const GROW := 0.15
const TILT := 0.05

const MID := Vector3(150, 0, 1100)                          # the body: the middle of it at the foot, half its width, half its depth
const WIDE := 480.0
const THICK := 200.0
const LEAN := 0.14
const GAP := Vector3(215, 290, 160)                         # the opening under the ribs: half its width, how high its sides go, and the rise of the arch above that
const RIGHT := [Vector3(740, 150, 60), 0.42]                # where the other hand's arm holds it, up out of the cloud to be passed, and how it is turned
const JOINT := [Vector3(-320, 650, 1130), Vector3(620, 650, 1130)]      # the shoulders, ours first. They never move
const LONG := [620.0, 740.0]                                # wrist to elbow, elbow to shoulder
const WRIST := Vector3(0, -62, 120)                         # where an arm begins, as seen from its hand
const POLE := [Vector3(-0.3, -0.5, -0.85), Vector3(0.9, -0.5, 0.1)]     # the way each elbow points
const NEAR := 2.1                                           # it was built this much larger than life, and stands this much further off

var g
var t := -1.0                                               # seconds since the lever, -1 before
var ready_ := false                                         # the console is up and can be used
var home := Transform3D()
var world: Node3D
var giant: Node3D
var right: Node3D
var _arm: Array = []                                        # for each: forearm, upper arm, where its elbow was made, its materials
var _from: Array = []                                       # where the other hand starts, and how it is turned
var _sky := Vector3.ZERO
var _mats: Array[ShaderMaterial] = []                       # everything that must know the way home
var _hazy: Array[ShaderMaterial] = []
var _inside: ShaderMaterial                                 # inside the opening
var _chest: ShaderMaterial
var _lamps: ShaderMaterial                                  # the light round its edge
var _limbs: Array[ShaderMaterial] = []
var _belly: ShaderMaterial                                  # the underside of the other hand
var _bank: ShaderMaterial                                   # cloud over the end of the arm; it goes with the hand
var _wide: ShaderMaterial                                   # and to either side of it, only until the ride is under way
var _shade: MeshInstance3D
var _brink_z := 0.0
var _veil: ShaderMaterial                                   # cloud in front of the body, which parts
var _wisps: ShaderMaterial                                  # and what stays round it
var _fence: Node3D
var _gates: Array = []
var _handle: Node3D
var _desk: Node3D                                           # the console
var _doors: Array[Node3D] = []
var _floor: StandardMaterial3D                              # the light at the bottom of the shaft
var _deep: OmniLight3D
var _beam: ShaderMaterial
var _lamp: OmniLight3D
var _spark: Node3D
var _next := 0.0
var _over := false
var _power := 0.0

static var _entry := 0.0
static var _way: PackedFloat64Array = []                    # how far it is along the route, by even steps of time

static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)

## Where the hand would be, `s` seconds after the lever.
static func path(s: float, tilt := true) -> Transform3D: return _route(_when(s), tilt)

## The route alone would slow down as the swing ends, and then we seem to stop in front of the body. So the pace is set here instead:
## it gathers over the first few seconds and after that only ever grows. This is how far along the route we are at a time.
static func _when(s: float) -> float:
	const N := 400
	var all := SWING + ENTER
	if _way.is_empty():
		_way = [0.0]
		var p := _route(BOARD, false) * RING
		for k in range(1, N + 1):
			var q := _route(BOARD + all * k / N, false) * RING
			_way.append(_way[k - 1] + p.distance_to(q)); p = q
	if s <= BOARD: return s
	var x := minf(s - BOARD, all)
	# speed: 0 up to 1 over GATHER, times 1 up to 1 + GROW by the end. This is the distance that gives
	var far := func(a: float) -> float:
		var g := minf(a / GATHER, 1.0)
		return GATHER * (g * g * g - g * g * g * g * 0.5) + maxf(a - GATHER, 0.0) + GROW * pow(maxf(a - GATHER, 0.0), 2.0) / (2.0 * (all - GATHER))
	var d: float = _way[N] * far.call(x) / far.call(all)
	var i := clampi(_way.bsearch(d), 1, N)
	return BOARD + all * (i - 1 + (d - _way[i - 1]) / maxf(_way[i] - _way[i - 1], 1e-6)) / N

static func _route(s: float, tilt := true) -> Transform3D:
	var go := maxf(0.0, s - BOARD - SWING * RAMP) / (SWING * (1.0 - RAMP) + ENTER)
	go = go * go * (1.6 - 0.6 * go)
	var b := Basis(Vector3.UP, -TURN * _ease((s - BOARD) / SWING) - PUSH * go)
	var a: Vector3 = ELBOW[0].lerp(ELBOW[1], _ease((s - BOARD) / (SWING * 1.15))) + IN * go + b * Vector3(0, 0, -REACH)
	if tilt:
		var k := sin(PI * clampf((s - BOARD) / SWING, 0.0, 1.0))
		b = b * Basis(Vector3.BACK, -TILT * k * k) * Basis(Vector3.RIGHT, TILT * 0.5 * sin(TAU * clampf((s - BOARD) / SWING, 0.0, 1.0)))
	return Transform3D(b, a)

## Where the light stops: the mouth of the opening, at the height the hand goes in.
static func _brink() -> float: return _front(MID.x - GAP.x - 25.0, 100.0).z

## When the first of the hand passes that. The shadow falls on it there, and it starts to go dark.
static func entry() -> float:
	if _entry > 0.0: return _entry
	var brink := _brink()
	_entry = BOARD + SWING * 0.7
	while _entry < BOARD + SWING + ENTER - 1.0:
		var h := path(_entry, false)
		for p in [Vector3(110, 0, 40), Vector3(110, 0, -60), Vector3(100, 0, -150)]: if (h * p).z >= brink: return _entry
		_entry += 0.05
	return _entry

## How much room is left round the hand as it goes in through the opening, at the tightest place. `bones` are what is under the ridges.
static func clearance(bones: Array) -> float:
	var q := PackedVector3Array()
	for o in bones:
		var v: PackedVector3Array = o[0].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for k in range(0, v.size(), 23): q.append(o[0].global_transform * v[k])
	for x in range(-110, 125, 6):
		for z in range(-110, 90, 6): if absf(Valley.edge(x, z)) < 6.0: q.append(Vector3(x, 8, z))
	var best := 1e9
	for k in 40:
		var h := path(BOARD + SWING * 0.85 + (SWING * 0.15 + ENTER) * k / 39.0, false)
		for p in q:
			var w := h * p
			if absf(w.z - _front(w.x, w.y).z) < 25.0: best = minf(best, -_beyond(w.x, w.y))
	return best

# ------------------------------------------------------------ what comes up# ------------------------------------------------------------ what comes up among the stones

func _ground(x: float, z: float) -> float: return Valley.height(RING.x + x, RING.z + z)

func rise(time: float) -> void:
	# Raised this far, the ridges leave a gap under their roots. This stops anyone walking in underneath and dropping through.
	for x in Valley.X: Kit.blocker(self, Vector3(2 * Valley.RX, 40, 4), Vector3(x, 12, -83.5))
	var y := -99.0
	for k in 12: y = maxf(y, _ground(cos(k * TAU / 12) * 1.9, sin(k * TAU / 12) * 1.9))
	var n := Node3D.new()
	n.position = Vector3(RING.x, y, RING.z)
	add_child(n)
	# a round collar, and in it a real shaft, shut by two half-round leaves that fold down into it
	Valley.earth.set_shader_parameter("well", Vector3(RING.x, RING.z, 1.95))
	var lathe := func(q: Array, m: Material) -> void:        # turned about the middle: [how far out, how high], its face to the left of the way it goes
		(Kit.shape(n, Valley.grid(65, q.size(), func(i: int, j: int): return Vector3(cos((i % 64) * TAU / 64) * q[j].x, q[j].y, -sin((i % 64) * TAU / 64) * q[j].x)), Vector3.ZERO, m) as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	lathe.call([Vector2(1.8, 0.16), Vector2(1.95, 0.05), Vector2(2.1, -0.4), Vector2(2.2, -0.9)], Valley.pale)
	lathe.call([Vector2(2.25, -7.0), Vector2(2.25, -4.0), Vector2(2.25, -1.0), Vector2(2.25, -0.3), Vector2(1.58, -0.12), Vector2(1.56, 0.12)], Valley.iron)
	var hoop := func(out: float, y1: float, thick: float, m: Material) -> void:
		var q := PackedVector3Array()
		for k in 65: q.append(Vector3(cos(k * TAU / 64) * out, y1, sin(k * TAU / 64) * out))
		Kit.shape(n, Kit.tube(q, thick, 14), Vector3.ZERO, m)
	hoop.call(1.72, 0.14, 0.2, Valley.pale); hoop.call(MOUTH + 0.03, 0.2, 0.055, Valley.iron)
	for k in 5: hoop.call(2.22, -1.8 - 1.1 * k, 0.07, Valley.iron)
	_floor = Kit.mat(Color(1.0, 0.72, 0.38), 1.0, 0.0, 0.01)
	(Kit.cyl(n, 2.25, 2.25, 0.05, Vector3(0, -7.0, 0), _floor, false) as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_deep = Kit.lamp(n, Vector3(0, -4.6, 0), Color(1.0, 0.7, 0.36), 0.0, 9.0)
	var solid := StaticBody3D.new()                          # nobody falls in
	var cs := CollisionShape3D.new(); var disc := CylinderShape3D.new()
	disc.radius = 2.1; disc.height = 1.0; cs.shape = disc
	solid.position.y = -0.3; solid.add_child(cs); n.add_child(solid)
	for e in [-1.0, 1.0]:                                    # each leaf hangs from the rim, and lies with its straight edge across the middle
		var hinge := Node3D.new()
		hinge.position = Vector3(e * MOUTH, LID, 0)
		n.add_child(hinge)
		_doors.append(hinge)
		var arc := func(out: float) -> PackedVector2Array:
			var q := PackedVector2Array()
			for k in 33: q.append(Vector2(e * (cos(PI * (k / 32.0 - 0.5)) * out - MOUTH), sin(PI * (k / 32.0 - 0.5)) * out))
			return q
		Kit.shape(hinge, _plate(arc.call(MOUTH - 0.01), 0.07), Vector3.ZERO, Valley.iron)
		for out in [0.62, 1.28]:
			var q := PackedVector3Array()
			for p in arc.call(out): q.append(Vector3(p.x, 0.0, p.y))
			Kit.shape(hinge, Kit.tube(q, 0.025, 8), Vector3.ZERO, Valley.pale)
	var c := Node3D.new()                                    # the console
	_desk = c
	n.add_child(c)
	Kit.box(c, Vector3(0.75, 1.15, 0.6), Vector3(0, 0.6, 0), Valley.iron)
	Kit.box(c, Vector3(0.95, 0.12, 0.8), Vector3(0, 1.2, 0), Valley.pale, false)
	Kit.box(c, Vector3(0.95, 0.14, 0.8), Vector3(0, 0.26, 0), Valley.pale, false)
	_handle = Node3D.new()
	_handle.position = Vector3(0, 1.22, 0); _handle.rotation.x = -0.6
	c.add_child(_handle)
	_sink(DOWN)
	Kit.cyl(c, 0.13, 0.13, 0.3, Vector3(0, 1.24, 0), Valley.iron, false, Vector3(0, 0, PI / 2))
	Kit.cyl(_handle, 0.03, 0.04, 0.75, Vector3(0, 0.37, 0), Valley.iron, false)
	Kit.ball(_handle, 0.085, Vector3(0, 0.77, 0), Kit.mat(Color(0.75, 0.5, 0.24), 0.35, 0.7, 0.25))
	Kit.use(c, Vector3(2.2, 1.8, 2.2), Vector3(0, 1.1, 0), func(): return "Pull the lever" if ready_ else "", pull)
	_beam = ShaderMaterial.new()
	_beam.shader = load("res://act_one/places/beam.gdshader")
	_beam.set_shader_parameter("rising", 1.0); _beam.set_shader_parameter("tall", 150.0); _beam.set_shader_parameter("power", 0.0)
	(Kit.cyl(n, 5.0, 1.5, 150.0, Vector3(0, 75.2, 0), _beam, false) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamp = Kit.lamp(n, Vector3(0, 2.6, 0), Color(1.0, 0.74, 0.42), 0.0, 22.0)
	# and the same place on the table
	_spark = Node3D.new()
	_spark.position = Workshop.TABLE + Vector3(RING.x, y, RING.z) * Valley.TINY
	add_child(_spark)
	Kit.ball(_spark, 0.012, Vector3(0, 0.008, 0), Kit.mat(Color(1, 0.75, 0.4), 1, 0, 4.0))
	var small: ShaderMaterial = _beam.duplicate()
	small.set_shader_parameter("tall", 0.5); small.set_shader_parameter("power", 1.6)
	(Kit.cyl(_spark, 0.022, 0.008, 0.5, Vector3(0, 0.25, 0), small, false) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if time > 1.0:
		Sfx.play("rumble", -2.0, 0.8); Sfx.play("groan", -6.0, 0.7); g.player.shake(0.3)
	var tw := create_tween()
	tw.tween_method(_leaves, 0.0, 1.0, time * 0.4).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_method(_shine, 0.0, 1.0, time * 0.7)
	tw.tween_method(_sink, DOWN, LID, time * 0.55).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if time > 1.0: Sfx.play("latch", -2.0, 0.8); Sfx.play("chime", -10.0, 0.6)
	ready_ = true

func _leaves(v: float) -> void:
	for k in 2: _doors[k].rotation.z = (1.0 if k == 1 else -1.0) * 1.5 * v

## A flat plate of this outline, its top at 0.
static func _plate(q: PackedVector2Array, thick: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var way := 1 if Geometry2D.is_polygon_clockwise(q) else -1
	var tri := func(a: Vector3, b: Vector3, c: Vector3, up: Vector3) -> void:
		var good := (c - a).cross(b - a).dot(up) > 0.0
		for p in ([a, b, c] if good else [a, c, b]): st.set_normal(up); st.add_vertex(p)
	var down := Vector3(0, -thick, 0)
	for k in q.size():
		var a := Vector3(q[k].x, 0, q[k].y); var b := Vector3(q[(k + 1) % q.size()].x, 0, q[(k + 1) % q.size()].y)
		if k > 0 and k < q.size() - 1:
			tri.call(Vector3(q[0].x, 0, q[0].y), a, b, Vector3.UP)
			tri.call(Vector3(q[0].x, 0, q[0].y) + down, a + down, b + down, Vector3.DOWN)
		var out := Vector3((b - a).z, 0, -(b - a).x).normalized() * -way
		tri.call(a, b, b + down, out); tri.call(a, b + down, a + down, out)
	return st.commit()

## The console, all of it, at this height.
func _sink(y: float) -> void:
	_desk.position.y = y
	_desk.visible = y > DOWN + 0.01

func _shine(v: float) -> void:
	_floor.emission_energy_multiplier = 0.01 + 3.0 * v
	_deep.light_energy = 6.0 * v
	_power = v
	_beam.set_shader_parameter("power", 1.5 * v)
	_lamp.light_energy = 5.0 * v

## Railings, down in the ground until the lever is pulled.
func _rail() -> void:
	_fence = Node3D.new()
	_fence.position.y = -1.7
	add_child(_fence)
	var post := func(a: float, h: float) -> Vector3: return Vector3(RING.x + cos(a) * FENCE, _ground(cos(a) * FENCE, sin(a) * FENCE) + h, RING.z + sin(a) * FENCE)
	for h in [0.6, 1.15]:
		var q := PackedVector3Array()
		for k in 97: q.append(post.call(k * TAU / 96, h))
		Kit.shape(_fence, Kit.tube(q, 0.045, 10), Vector3.ZERO, Valley.iron)
	for k in 32:
		var p: Vector3 = post.call(k * TAU / 32, 0.4)
		Kit.box(_fence, Vector3(0.1, 1.6, 0.1), p, Valley.iron, false, Vector3(0, -k * TAU / 32, 0))
	for k in 32:
		var p: Vector3 = post.call((k + 0.5) * TAU / 32, 2.0)
		var b := Kit.blocker(self, Vector3(0.3, 9, FENCE * TAU / 32 + 0.3), p)
		b.rotation.y = -(k + 0.5) * TAU / 32
		_gates.append(b)

func pull() -> void:
	if not ready_: return
	ready_ = false
	g.walking = false; g.busy = true
	_rail()
	g.player.respawn = Vector3(RING.x, _ground(0, 4) + 0.2, RING.z + 4)
	_gather()
	t = 0.0
	Sfx.play("latch", 2.0); Sfx.play("creak", -4.0, 0.6)
	var tw := create_tween().set_parallel()
	tw.tween_property(_handle, "rotation:x", 0.7, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_fence, "position:y", 0.0, 2.2).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	# the console goes back down, and the leaves fold up over it
	tw.tween_method(_sink, LID, DOWN, 3.4).set_trans(Tween.TRANS_SINE).set_delay(1.6)
	tw.tween_method(_leaves, 1.0, 0.0, 1.8).set_trans(Tween.TRANS_SINE).set_delay(5.0)
	tw.tween_method(_shine, 1.0, 0.0, 2.2).set_delay(4.6)
	tw.tween_callback(_spark.hide).set_delay(6.8)
	tw.tween_callback(func(): Sfx.play("rumble", -8.0, 1.1)).set_delay(1.6)
	tw.tween_callback(func(): Sfx.play("latch", -1.0, 0.7)).set_delay(6.7)
	Sfx.loop("water", -60.0); Sfx.loop("drone_fog", -20.0, 6.0); Sfx.loop("wind", -4.0, 14.0)

# ------------------------------------------------------------ the world, taken in hand

func _gather() -> void:
	_sky = g.env.sky_rotation
	for n in [g.out.peaks] + g.out.clouds: n.reparent(world)
	for n in g.out.clouds: if n.material_override is ShaderMaterial: _mats.append(n.material_override)
	# The other hand, life-size and that much nearer, along the same line from the eye: from here it looks no different.
	var far: Valley = g.out.far
	var eye: Vector3 = g.player.cam.global_position
	_from = [eye + (far.position - eye) / NEAR, far.rotation.y]
	far.reparent(right)
	far.transform = _place(RIGHT[0], RIGHT[1]) * Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO)
	far.arm.hide(); g.real.arm.hide()                        # the arms take over from here, behind the rim of the Hollow and under the cloud
	giant.show()

static func _place(at: Vector3, yaw: float) -> Transform3D: return Transform3D(Basis(Vector3.UP, yaw), at)

func _process(dt: float) -> void:
	if giant == null: return
	var c: Color = Color(0.62, 0.68, 0.77) if g.look.on else g.env.fog_light_color
	c *= g.env.fog_light_energy
	for m in _hazy + _limbs + ([_belly] if _belly else []) + [_bank, _wide, _veil, _wisps]: m.set_shader_parameter("air", c)
	if t < 0.0 or _over: return
	if _inside: _inside.set_shader_parameter("inside", smoothstep(BOARD + SWING * 0.35, BOARD + SWING * 0.6, t))      # no light in there for the haze to catch
	if _lamps: light(clampf((t - LIGHT) / RUN, 0.0, 1.0), clampf((t - LIGHT - RUN * 0.85) / 4.0, 0.0, 1.0), t - LIGHT - RUN)
	t += dt
	home = path(t, Save.opts.shake)
	world.transform = home.affine_inverse()
	var turned := world.basis.orthonormalized()
	g.sun.basis = turned * g.sun_home
	g.env.sky_rotation = (turned * Basis.from_euler(_sky)).get_euler()
	g.env.fog_height = 4.0 - home.origin.y
	for m in _mats: m.set_shader_parameter("home", home)
	# the other hand is lifted out of our way, and with everything turning nobody can tell
	var u := _ease((t - BOARD) / (SWING * 0.65))
	right.transform = _place(_from[0].lerp(RIGHT[0], u), lerp_angle(_from[1], RIGHT[1], u)) * _place(RIGHT[0], RIGHT[1]).affine_inverse()
	# and both arms follow their hands, from shoulders that stay where they are
	var gone := 1.0 - smoothstep(BOARD + 1.0, BOARD + SWING * 0.55, t)
	for k in 2:
		var w: Vector3 = home * WRIST if k == 0 else right.transform * _place(RIGHT[0], RIGHT[1]) * WRIST
		_pose(k, w)
		for m in _arm[k].mats: m.set_shader_parameter("wrist", w); m.set_shader_parameter("gone", gone)
	_bank.set_shader_parameter("power", 1.0 - smoothstep(BOARD + 5.0, BOARD + SWING * 0.5, t))
	# the haze thins, evenly to the eye
	var clear := smoothstep(BOARD + 1.0, BOARD + SWING * 0.55, t)
	for m in _hazy: m.set_shader_parameter("thick", 0.022 * pow(0.0004 / 0.022, clear))
	_wisps.set_shader_parameter("power", smoothstep(BOARD, BOARD + 10.0, t) * 0.9)
	_veil.set_shader_parameter("power", smoothstep(BOARD, BOARD + 8.0, t) * (1.0 - smoothstep(BOARD + SWING * 0.32, BOARD + SWING * 0.62, t)))
	_wide.set_shader_parameter("power", 1.0 - smoothstep(BOARD + 4.0, BOARD + SWING * 0.6, t))
	# The sun is behind us and the body cannot shade us, but it should feel as if it did: something unseen slides in from its side.
	# It stays at the mouth of the opening, so the hand slides into it as it goes in.
	# Until just before that it is far inside, or it would draw a straight line of shadow across the chest.
	var back := 1.0 - smoothstep(entry() - 4.5, entry(), t)
	_shade.visible = back < 1.0
	_shade.position = Vector3(home.origin.x, home.origin.y, _brink_z + 450.0 + 500.0 * back) + g.sun_home.z * 320.0
	# what is felt and heard
	_next -= dt
	if _next < 0.0:
		var hard := sin(PI * clampf((t - BOARD) / SWING, 0.0, 1.0))
		if t < BOARD: _next = BOARD - t + 0.01
		else:
			_next = randf_range(2.2, 3.4)
			g.player.shake(0.14 + 0.2 * hard)
			Sfx.play("rumble", -6.0 + 5.0 * hard, randf_range(0.6, 0.8))
			if randf() < 0.45: Sfx.play("groan", -6.0 + 4.0 * hard, randf_range(0.45, 0.65))
	if t - dt < BOARD and t >= BOARD:
		Sfx.play("boom", 2.0, 0.8); Sfx.play("groan", 3.0, 0.5); g.player.shake(0.8)
		g.birds.scare(g.real.ridges[2][1].global_position + Vector3(0, 10, -17))
	var all := BOARD + SWING + ENTER
	if t - dt < BOARD + SWING * 0.6 and t >= BOARD + SWING * 0.6: Sfx.play("awe_sleeper", -2.0, 0.8)
	# into the dark: evenly, from the moment the hand starts to go in until there is nothing left to see
	if t >= entry(): HUD.darken(clampf((t - entry()) / (all - entry()), 0.0, 1.0))
	if t - dt < all - HUSH and t >= all - HUSH:
		Sfx.loop("wind", -50.0, HUSH); Sfx.loop("drone_deep", -20.0, HUSH)
	if t >= all + 0.8:
		_over = true
		Save.s.act = 2; Save.s.stop = -1; Save.s.worked = 0
		g.keep()
		HUD.onward()

# ------------------------------------------------------------ cloud

func _puffs(on: Node3D, m: ShaderMaterial, spots: Array) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true
	mm.mesh = q; mm.instance_count = spots.size()
	var box := AABB(spots[0][0], Vector3.ZERO)
	for i in spots.size():
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * spots[i][1]), spots[i][0]))
		mm.set_instance_custom_data(i, Color(fmod(i * 0.618, 1.0), 0, 0))
		box = box.merge(AABB(spots[i][0], Vector3.ZERO).grow(spots[i][1]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = box
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	on.add_child(mi)

func _cloudy(power: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://act_one/land/puff.gdshader")
	m.set_shader_parameter("noise", Valley._tex); m.set_shader_parameter("power", power)
	return m

## Rolls in from the south and hides the arm. The body is made at the same time, a part at a time, while it is dark.
func cloud(time: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var some := func(n: int, a: Vector3, b: Vector3, lo: float, hi: float) -> Array:
		var l := []
		for k in n: l.append([Vector3(rng.randf_range(a.x, b.x), rng.randf_range(a.y, b.y), rng.randf_range(a.z, b.z)), rng.randf_range(lo, hi)])
		return l
	_bank = _cloudy(0.0); _wide = _cloudy(0.0); _veil = _cloudy(0.0); _wisps = _cloudy(0.0)
	_puffs(self, _wide, some.call(36, Vector3(-420, -10, 270), Vector3(420, 60, 430), 130.0, 250.0))
	_puffs(self, _bank, some.call(22, Vector3(-110, -40, 300), Vector3(70, 30, 440), 90.0, 170.0))
	world = Node3D.new(); add_child(world)
	giant = Node3D.new(); world.add_child(giant); giant.hide()
	right = Node3D.new(); giant.add_child(right)
	_puffs(giant, _veil, some.call(44, Vector3(-400, 40, 690), Vector3(700, 700, 850), 220.0, 420.0))
	_puffs(giant, _wisps, some.call(22, Vector3(-420, 870, 1000), Vector3(720, 980, 1300), 200.0, 380.0) + some.call(26, Vector3(-420, -40, 800), Vector3(760, -20, 950), 90.0, 150.0)
		+ some.call(14, Vector3(-60, 1380, 1080), Vector3(360, 1560, 1300), 200.0, 340.0))
	if time > 0.0: create_tween().tween_method(_roll, 0.0, 1.0, time)
	else: _roll(1.0)
	_brink_z = _brink()
	_shade = MeshInstance3D.new()
	var lid := BoxMesh.new()
	lid.size = Vector3(1300, 2, 900)
	_shade.mesh = lid; _shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_shade.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; _shade.hide()
	giant.add_child(_shade)
	for part in [_body, _surround, _arms, _head, _behind]:
		part.call()
		if time > 0.0: await get_tree().create_timer(0.4, false).timeout

func _roll(v: float) -> void:
	for m in [_bank, _wide]: m.set_shader_parameter("power", v)

# ------------------------------------------------------------ the body

func _skin(more := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://act_one/land/giant.gdshader")
	m.set_shader_parameter("noise", Valley._tex); m.set_shader_parameter("front", MID.z - THICK)
	for k in more: m.set_shader_parameter(k, more[k])
	_mats.append(m); _hazy.append(m)
	return m

func _add(on: Node3D, mesh: Mesh, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = m; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	on.add_child(mi)

static func _hump(x: float, s: float) -> float: return exp(-x * x / (s * s))

## Half its width and depth at each height: a waist, a chest, shoulders sloping up to the neck.
static func _size(y: float) -> Vector2:
	var up := smoothstep(40.0, 560.0, y); var neck := smoothstep(715.0, 890.0, y)
	return Vector2(WIDE * lerpf(0.74, 1.0, up) * lerpf(1.0, 0.33, neck), THICK * lerpf(0.88, 1.0, up) * lerpf(1.0, 0.6, neck))

## How far outside the opening a place on the front is. Less than nothing is inside it.
static func _beyond(x: float, y: float) -> float:
	var dx := absf(x - MID.x)
	var top := GAP.y + GAP.z * (1.0 - pow(minf(dx / GAP.x, 1.0), 1.7))
	return maxf(dx - GAP.x, (y - top) * 0.8)

## What was carved: how far it stands out, then how much of it is carved, iron, or a hollow where soil has gathered.
static func _form(x: float, y: float) -> Array:
	var side := absf(x - MID.x)
	var out := 0.0; var worn := 0.0; var soil := 0.0
	# broad and flat, with a clear edge below and at the middle, running out into the shoulder above
	var mid := 612.0 + 0.16 * (side - 196.0)
	var pec := 1.0 - pow(absf(side - 208.0) / (196.0 if side < 208.0 else 235.0), 3.2) - pow(absf(y - mid) / (122.0 if y < mid else 190.0), 2.6)
	var full := smoothstep(0.0, 0.3, pec) * lerpf(1.0, 0.3, smoothstep(mid - 20.0, mid + 125.0, y))
	out += 50.0 * full + 16.0 * maxf(pec, 0.0); worn += 0.95 * full
	# the strands of it, fanning in from the shoulder
	out -= 5.0 * full * pow(0.5 + 0.5 * sin((y - mid - 0.25 * side) * 0.16), 4.0)
	soil += 0.9 * _hump(pec + 0.12, 0.13)
	var collar := _hump(y - 752.0 - 0.06 * side, 17.0) * smoothstep(28.0, 60.0, side) * (1.0 - smoothstep(330.0, 420.0, side))
	out += 34.0 * collar; worn += collar
	var cleft := _hump(side, 17.0) * smoothstep(470.0, 520.0, y) * (1.0 - smoothstep(715.0, 750.0, y))
	out -= 26.0 * cleft; soil += cleft
	var pit := _hump(side, 34.0) * _hump(y - 772.0, 26.0)
	out -= 34.0 * pit; soil += pit
	# ribs down either side, following the arch, and the thick edge where they end
	var gap := _beyond(x, y)
	var where := smoothstep(34.0, 60.0, gap) * smoothstep(90.0, 170.0, y) * (1.0 - smoothstep(455.0, 505.0, y)) * (1.0 - smoothstep(-0.25, 0.0, pec))
	var rib := 0.5 + 0.5 * sin(TAU * (y + 0.62 * side) / 68.0)
	out += 30.0 * where * pow(rib, 0.7); worn += 1.0 * where * smoothstep(0.35, 0.75, rib); soil += 0.8 * where * (1.0 - smoothstep(0.05, 0.4, rib))
	var edge := _hump(gap - 22.0, 24.0)
	out += 34.0 * edge; worn += edge
	return [out, worn, 1.0 - smoothstep(3.0, 13.0, gap), soil * (1.0 - edge)]

static func _skinned(a: float, y: float, seen = null, at = null) -> Vector3:
	var s := _size(y)
	var c := cos(a); var d := sin(a)
	var o := Vector3(signf(c) * pow(absf(c), 0.7), 0, signf(d) * pow(absf(d), 0.7))
	var p := MID + Vector3(o.x * s.x, y, o.z * s.y + LEAN * maxf(y, 0.0))
	var n := Valley._n
	var out := Vector3(o.x, 0, o.z * 1.6).normalized()
	var form: Array = _form(p.x, y) if d < 0.0 else [0.0, 0.0, 0.0, 0.0]
	var wild: float = 1.0 - clampf(form[1], 0.0, 1.0)              # rock has grown over what is not carved
	var push: float = 16.0 * n.get_noise_3d(p.x * 0.16, y * 0.16, p.z * 0.16) + form[0] * smoothstep(0.0, 0.35, -d)
	var bed := y / 70.0 + 1.6 * n.get_noise_3d(p.x * 0.12, y * 0.05, p.z * 0.12)
	push += wild * (20.0 * (1.0 - smoothstep(0.25, 1.0, bed - floorf(bed))) + 24.0 * n.get_noise_3d(p.x * 0.6, y * 0.4, p.z * 0.6)) + (2.0 + 6.0 * wild) * n.get_noise_3d(p.x * 2.2, y * 1.6, p.z * 2.2)
	if seen != null: seen.append(Color(clampf(form[1], 0.0, 1.0), clampf(form[2], 0.0, 1.0), clampf(form[3], 0.0, 1.0))); at.append(Vector2((p.x - MID.x) / (DOTS * FINE) + 0.5, y / (DOTS * FINE)))
	return p + out * push

## The front of it at a place, near enough.
static func _front(x: float, y: float) -> Vector3:
	var c := pow(minf(absf(x - MID.x) / _size(y).x, 0.999), 1.0 / 0.7) * signf(x - MID.x)
	return _skinned(-acos(c), y)

func _body() -> void:
	const W := 330
	const H := 150
	var seen := PackedColorArray()
	var list := []; var where := []
	var mesh := Valley.grid(W + 1, H, func(i: int, j: int):
		var a: float = PI * i / 250.0 if i <= 250 else PI + PI * (i - 250) / 80.0          # most of it on the side that is seen
		return _skinned(-a if i < W else 0.0, 990.0 - j * 7.1, list, where), func(a: Vector3, c: Vector3): return a.z > MID.z + 40.0 or _beyond((a.x + c.x) / 2.0, (a.y + c.y) / 2.0) > 2.0)
	for q in list: seen.append(q)
	var uv := PackedVector2Array()                           # where it is before anything stands out, so that the pathways keep to the shapes they follow
	for q in where: uv.append(q)
	var arr := mesh.surface_get_arrays(0)
	arr[Mesh.ARRAY_COLOR] = seen; arr[Mesh.ARRAY_TEX_UV] = uv
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_chest = _skin({"carved": 1.0, "tracks": 1.0, "traces": _traces()})
	_add(giant, am, _chest)
	_wood(am, giant, 420)

## Trees wherever there is something flat enough to stand on, but few on what is carved.
func _wood(mesh: ArrayMesh, on: Node3D, many: int, m: Material = null, clear := Vector3.INF) -> void:
	var arr := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var col = arr[Mesh.ARRAY_COLOR]
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var at := []
	for k in many * 40:
		var i := rng.randi() % v.size()
		if n[i].y < 0.42 or v[i].y < 0.0 or v[i].y > 930.0: continue
		if v[i].distance_squared_to(clear) < 260.0 * 260.0: continue      # too near to be looked at closely
		if col and (col[i].g > 0.1 or col[i].r - col[i].b > rng.randf() * 0.9): continue
		at.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.2, 2.3)), v[i] - Vector3(0, 1.5, 0)))
		if at.size() == many: break
	if at.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Valley.tree_mesh(); mm.instance_count = at.size()
	for i in at.size(): mm.set_instance_transform(i, at[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm; mi.material_override = m if m else _skin({"plain": 1.0}); mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	on.add_child(mi)

## The line of the opening, `more` metres outside it: up one side, over and down the other.
static func _line(more: float) -> PackedVector2Array:
	var q := PackedVector2Array()
	for k in 14: q.append(Vector2(-1.0, lerpf(-90.0, GAP.y, k / 14.0)))
	for k in 41:
		var x := -cos(PI * k / 40.0)
		q.append(Vector2(x, GAP.y + GAP.z * (1.0 - pow(absf(x), 1.7))))
	for k in 14: q.append(Vector2(1.0, lerpf(GAP.y, -90.0, (k + 1) / 14.0)))
	for k in q.size(): q[k] = Vector2(MID.x + q[k].x * (GAP.x + more), q[k].y + more * 0.9 * smoothstep(0.0, GAP.y, q[k].y))
	return q

## The iron edge of the opening, the broken light round it, and the dark inside.
func _surround() -> void:
	var edge := _line(0.0)
	var n := edge.size()
	var face := []                                           # how far forward the body is along it, evened out
	for p in edge: face.append(_front(p.x, p.y).z)
	for turn in 4:
		var was := face.duplicate()
		for k in range(1, n - 1): face[k] = (was[k - 1] + was[k] + was[k + 1]) / 3.0
	var q := PackedVector3Array(); var q2 := PackedVector3Array()
	for k in n:
		q.append(Vector3(edge[k].x, edge[k].y, face[k] - 2.0)); q2.append(Vector3(edge[k].x, edge[k].y, face[k] + 19.0))
	var st := _skin({"iron": 1.0})
	var outer := _line(34.0)                                 # a plate behind the edge of the stone, so that nothing shows through between
	_add(giant, Valley.grid(n, 2, func(i: int, j: int):
		var k := n - 1 - i
		return Vector3(outer[k].x, outer[k].y, face[k] + 22.0) if j == 0 else Vector3(edge[k].x, edge[k].y, face[k] + 3.0)), st)
	_add(giant, Kit.tube(q, 9.0, 14), st); _add(giant, Kit.tube(q2, 14.0, 14), st)
	# the light round it, in lengths, with gaps
	_lamps = _skin({"iron": 1.0, "lamp": 1.0})
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var c := Curve3D.new()
	c.bake_interval = 4.0
	for k in n: c.add_point(Vector3(edge[k].x, edge[k].y, face[k] - 11.0))
	var d := 20.0
	while d < c.get_baked_length() - 20.0:
		var to := d + 18.0 + 130.0 * pow(rng.randf(), 2.0)
		var part := PackedVector3Array()
		var u := d
		while u < to: part.append(c.sample_baked(u)); u += 6.0
		_add(giant, Kit.tube(part, 1.6, 8), _lamps)
		d = to + 4.0 + 26.0 * pow(rng.randf(), 2.0)
	# inside there is nothing to be seen
	_inside = _skin({"hole": 1.0, "low": 0.0})
	var lines := [_line(0.0), _line(45.0), _line(100.0), _line(60.0)]
	_add(giant, Valley.grid(n, lines.size(), func(i: int, j: int):
		var p: Vector2 = lines[j][n - 1 - i]
		return Vector3(p.x, p.y, face[n - 1 - i] + 3.0 if j == 0 else MID.z - THICK + 110.0 * j)), _inside)
	var end := BoxMesh.new()
	end.size = Vector3(700, 800, 4)
	var back := SurfaceTool.new()                            # built in its place, because the surface goes by where things are on the body
	back.append_from(end, 0, Transform3D(Basis(), Vector3(MID.x, 180, MID.z - THICK + 335.0)))
	_add(giant, back.commit(), _inside)

## How far out from the middle the edge of the opening is, at this height.
static func _side(y: float) -> float: return GAP.x * pow(clampf(1.0 - (y - GAP.y) / GAP.z, 0.0, 1.0), 1.0 / 1.7)

## The pathways cut into the chest, both sides: [points as (metres from the middle, height), metres from the opening at the start].
## They leave its edge like the tracks on a circuit board, follow the ribs, the centre line, the collarbones and the foot of the chest muscles,
## and break up into something finer, like a web, further out.
static func _tracks(rng: RandomNumberGenerator) -> Array:
	var all := []
	var fork := func(p: Vector2, along: Vector2, from: float, size: float, again: Callable) -> void:
		var up := 1.0 if rng.randf() < 0.5 else -1.0
		var turn := along.rotated(up * PI / 4)
		var a := p + turn * size * rng.randf_range(0.4, 0.7)
		var b := a + along * size * rng.randf_range(0.6, 1.2)
		all.append([[p, a, b], from])
		if size > 26.0:
			var on: float = from + p.distance_to(a)
			again.call(a, turn, on, size * 0.62, again)
			again.call(a.lerp(b, 0.7), along, on + a.distance_to(b) * 0.7, size * 0.6, again)
	var run := func(q: Array, forks: Array) -> void:
		all.append([q, 0.0])
		var from := 0.0
		for k in range(1, q.size()):
			var a: Vector2 = q[k - 1]; var b: Vector2 = q[k]
			for f in forks:
				if f >= from and f < from + a.distance_to(b): fork.call(a + (b - a).normalized() * (f - from), (b - a).normalized(), f, rng.randf_range(38.0, 56.0), fork)
			from += a.distance_to(b)
	for k in range(4, 9):                                    # along the tops of the ribs, wherever _form has put them
		var c := 17.0 + 68.0 * k
		var s := GAP.x
		for turn in 30: s = lerpf(s, _side(c - 0.62 * s), 0.3)
		var y := c - 0.62 * s
		var out := rng.randf_range(350.0, 440.0)
		run.call([Vector2(s, y), Vector2(s + 26.0, y), Vector2(s + 60.0, c - 0.62 * (s + 60.0)), Vector2(out, c - 0.62 * out)], [rng.randf_range(90.0, 130.0), rng.randf_range(150.0, 200.0)])
	run.call([Vector2(24, 446), Vector2(24, 474), Vector2(36, 488), Vector2(36, 716), Vector2(62, 744), Vector2(250, 766), Vector2(400, 780)], [350.0, 430.0, 520.0])
	run.call([Vector2(95, 410), Vector2(95, 446), Vector2(119, 470), Vector2(250, 490), Vector2(330, 516), Vector2(420, 556)], [170.0, 260.0])
	all.append([[Vector2(36, 566), Vector2(64, 594), Vector2(190, 594), Vector2(226, 630), Vector2(330, 630)], 121.0])
	fork.call(Vector2(262, 630), Vector2(1, 0), 410.0, 50.0, fork)
	fork.call(Vector2(320, 630), Vector2(1, 0), 468.0, 44.0, fork)
	all.append([[Vector2(36, 652), Vector2(60, 676), Vector2(150, 676), Vector2(172, 698), Vector2(230, 698)], 207.0])
	fork.call(Vector2(206, 698), Vector2(1, 0), 390.0, 36.0, fork)
	for y in [135.0, 262.0, 372.0]: all.append([[Vector2(_side(y), y), Vector2(_side(y) + 22.0, y), Vector2(_side(y) + 34.0, y + 12.0)], 0.0])      # some that stop short
	return all

const FINE := 2.0                                           # metres to a dot in the picture of them
const DOTS := 512
## All of them as a picture: how far each place is from the edge of the nearest, and how far along that is from the opening.
func _traces() -> ImageTexture:
	var v := PackedFloat32Array()
	v.resize(DOTS * DOTS * 2)
	for k in range(0, v.size(), 2): v[k] = 12.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var put := func(a: Vector2, b: Vector2, from: float, wide: float) -> void:
		var lo := (a.min(b) - Vector2.ONE * 14.0) / FINE; var hi := (a.max(b) + Vector2.ONE * 14.0) / FINE
		var long := maxf(a.distance_to(b), 0.001)
		for y in range(maxi(int(lo.y), 0), mini(int(hi.y) + 1, DOTS)):
			for x in range(maxi(int(lo.x), 0), mini(int(hi.x) + 1, DOTS)):
				var p := Vector2(x + 0.5, y + 0.5) * FINE
				var f := clampf((p - a).dot(b - a) / (long * long), 0.0, 1.0)
				var d := p.distance_to(a.lerp(b, f)) - wide
				var at := (y * DOTS + x) * 2
				if d < v[at]: v[at] = d; v[at + 1] = from + f * long
	for way in [-1.0, 1.0]:
		for track in _tracks(rng):
			var from: float = track[1]
			var q: Array = track[0]
			for k in q.size():
				var a := Vector2(DOTS * FINE / 2.0 + q[k].x * way, q[k].y)
				var wide := lerpf(2.4, 0.9, clampf(from / 420.0, 0.0, 1.0))
				if (k == 1 and track[1] == 0.0) or k == q.size() - 1: put.call(a, a, from, wide * 2.1)      # a stud where it first turns, and where it ends
				if k == q.size() - 1: break
				var b := Vector2(DOTS * FINE / 2.0 + q[k + 1].x * way, q[k + 1].y)
				put.call(a, b, from, wide)
				from += a.distance_to(b)
	var im := Image.create_from_data(DOTS, DOTS, false, Image.FORMAT_RGF, v.to_byte_array())
	im.convert(Image.FORMAT_RGH)
	return ImageTexture.create_from_image(im)

## How far the light has run in along the pathways, then round the edge, and the time that the pulses go by.
func light(on: float, ring: float, beat: float) -> void:
	for m in [_chest, _lamps]:
		m.set_shader_parameter("on", on); m.set_shader_parameter("ring", ring); m.set_shader_parameter("beat", beat)

## Where an elbow is, with the shoulder and wrist here, and how much longer than life the arm must be to reach: 1, except far off in the cloud at the start.
static func _elbow(k: int, w: Vector3) -> Array:
	var v: Vector3 = w - JOINT[k]
	var d := v.length(); var f := v / d
	var more := maxf(1.0, d / ((LONG[0] + LONG[1]) * 0.985))
	var low: float = LONG[0] * more; var up: float = LONG[1] * more
	var a := (up * up - low * low + d * d) / (2.0 * d)
	var p: Vector3 = POLE[k]
	var u := (p - f * p.dot(f)).normalized()
	return [JOINT[k] + f * a + u * sqrt(maxf(up * up - a * a, 0.0)), more, u]

static func _along(a: Vector3, b: Vector3, u: Vector3) -> Basis:
	var f := (b - a).normalized()
	var o := (u - f * u.dot(f)).normalized()
	return Basis(f, o, f.cross(o))

func _pose(k: int, w: Vector3) -> void:
	var e := _elbow(k, w)
	var r: Dictionary = _arm[k]
	r.low.transform = Transform3D(_along(w, e[0], e[2]) * _along(r.w, r.e, r.u).inverse() * Basis.from_scale(Vector3.ONE * e[1]), w) * Transform3D(Basis(), -r.w)
	r.up.transform = Transform3D(_along(JOINT[k], e[0], e[2]) * _along(JOINT[k], r.e, r.u).inverse() * Basis.from_scale(Vector3.ONE * e[1]), JOINT[k]) * Transform3D(Basis(), -JOINT[k])

## One bone of an arm and what is on it, with round ends so that the two meet at any angle. `u` is the way the elbow points.
func _bone(on: Node3D, a: Vector3, b: Vector3, u: Vector3, thick: Array, fore: bool, mats: Array) -> void:
	var f := (b - a).normalized(); var long := a.distance_to(b)
	var out := (u - f * u.dot(f)).normalized(); var side := out.cross(f)
	var ra: float = thick[0]; var rb: float = thick[-1]
	var n := Valley._n
	var rows := int((long + ra + rb) / 8.0) + 1
	var seen := []
	var mesh := Valley.grid(65, rows, func(i: int, j: int):
		var d := lerpf(-ra * 0.995, long + rb * 0.995, j / (rows - 1.0))
		var s := clampf(d / long, 0.0, 1.0)
		var q := s * (thick.size() - 1); var h := mini(int(q), thick.size() - 2)
		var r: float = lerpf(thick[h], thick[h + 1], smoothstep(0.0, 1.0, q - h))
		var cap := sqrt(maxf(1.0 - pow((-d / ra) if d < 0.0 else maxf(d - long, 0.0) / rb, 2.0), 0.0))
		var w: float = (i % 64) * TAU / 64
		var c := cos(w); var z := sin(w)
		var big := 0.0
		if fore:                                             # two long muscles below the elbow, and the point of the elbow itself
			big = 0.20 * _hump(s - 0.72, 0.22) * pow(maxf(cos(w - 1.1), 0.0), 1.5) + 0.18 * _hump(s - 0.66, 0.24) * pow(maxf(cos(w + 1.9), 0.0), 1.5)
		else:                                                # the front and back of the upper arm, and the cap of the shoulder
			big = 0.24 * _hump(s - 0.52, 0.24) * pow(maxf(-c, 0.0), 1.2) + 0.16 * _hump(s - 0.45, 0.26) * pow(maxf(c, 0.0), 1.5) + 0.10 * _hump(s - 0.05, 0.16)
		var o := out * c + side * z
		var p := a + f * d
		var rough := clampf(r / 130.0, 0.3, 1.0) * lerpf(0.4, 1.0, cap)
		var e := (r * (1.0 + big)) * cap + rough * (20.0 * n.get_noise_3dv((p + o * r) * 0.3) + 8.0 * n.get_noise_3dv((p + o * r) * 1.3))
		if fore: e += 52.0 * _hump(d - long - 6.0, 58.0) * pow(maxf(c, 0.0), 3.0)
		seen.append(Color(clampf(big * 4.2, 0.0, 0.85), 0.0, 0.0))
		return p + o * maxf(e, 0.0))
	var arr := mesh.surface_get_arrays(0)
	arr[Mesh.ARRAY_COLOR] = PackedColorArray(seen)
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_add(on, am, mats[0])
	_wood(am, on, 120, mats[1], a if fore else Vector3.INF)

func _arms() -> void:
	var there := _place(RIGHT[0], RIGHT[1])
	for k in 2:
		var w: Vector3 = there * WRIST if k == 1 else path(BOARD + SWING + 4.0, false) * WRIST      # made as they are when seen best
		var e := _elbow(k, w)
		var mats := [_skin({"carved": 1.0, "still": 1.0}), _skin({"plain": 1.0})]
		for m in mats:                                       # they come out of the cloud from the wrist up, and not with the rest
			_hazy.erase(m); _limbs.append(m)
			m.set_shader_parameter("thick", 0.0004); m.set_shader_parameter("low", 0.0); m.set_shader_parameter("gone", 1.0)
		var low := Node3D.new(); var up := Node3D.new()
		giant.add_child(low); giant.add_child(up)
		_bone(low, w, e[0], e[2], [74.0, 84.0, 112.0, 134.0, 122.0], true, mats)
		_bone(up, JOINT[k], e[0], e[2], [176.0, 162.0, 150.0, 134.0, 122.0], false, mats)
		_arm.append({"low": low, "up": up, "w": w, "e": e[0], "u": e[2], "mats": mats})
	# the other hand is an open shell, made to be seen from above: this closes it underneath
	var n := Valley._n
	var belly := Valley.grid(41, 48, func(i: int, j: int):
		var a := PI * i / 40.0
		var z := -84.0 + j * 4.9
		var shut := sqrt(clampf((z + 84.0) / 50.0, 0.0, 1.0))
		var half := lerpf(98.0, 76.0, smoothstep(40.0, 130.0, z)) * lerpf(0.75, 1.0, shut)
		return Vector3(half * cos(a), -8.0 - 58.0 * pow(sin(a), 0.7) * lerpf(0.3, 1.0, shut) - 9.0 * n.get_noise_2d(i * 6.0, z * 1.2) * sin(a), z))
	var under := Node3D.new()
	under.transform = there
	right.add_child(under)
	_belly = _skin()                                         # in plain sight from the start, so it has only a little haze
	_hazy.erase(_belly); _belly.set_shader_parameter("thick", 0.0003); _belly.set_shader_parameter("low", 0.0)
	_add(under, belly, _belly)

## A head, bowed towards the hand. The cloud hides nearly all of it: only its outline is meant to be made out.
func _head() -> void:
	var n := Valley._n
	var bow := Transform3D(Basis(Vector3.RIGHT, -0.26), Vector3(MID.x, 1190, 1170))
	var mesh := Valley.grid(81, 56, func(i: int, j: int):
		var a := -(i % 80) * TAU / 80; var b := PI * j / 55.0
		var d := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
		var x := absf(d.x); var y := d.y
		var face := smoothstep(0.1, 0.6, -d.z)
		var p := d * Vector3(200.0 * lerpf(1.0, 0.74, smoothstep(0.0, -0.9, y)), 290.0, 240.0)
		var out := 24.0 * _hump(y - 0.24, 0.10) * smoothstep(0.75, 0.5, x) - 34.0 * _hump(x - 0.34, 0.17) * _hump(y - 0.08, 0.10)      # brow, eyes
		out += 58.0 * _hump(d.x, 0.10) * _hump(y + 0.10, 0.17) + 16.0 * _hump(x - 0.5, 0.18) * _hump(y + 0.14, 0.14)      # nose, cheeks
		out += 30.0 * _hump(d.x, 0.24) * _hump(y + 0.80, 0.13) - 12.0 * _hump(y + 0.50, 0.035) * _hump(d.x, 0.26)      # chin, mouth
		return bow * (p + d * (out * face + 12.0 * n.get_noise_3dv(p * 0.4) + 5.0 * n.get_noise_3dv(p * 1.5))))
	_add(giant, mesh, _skin())

## What it is leaning on.
func _behind() -> void:
	var n := Valley._n
	var mesh := Valley.grid(120, 60, func(i: int, j: int):
		var x := -1250.0 + i * 24.0; var z := 1120.0 + j * 20.0
		var h := _hump(z - 1800.0, 420.0) * _hump(x - 260.0, 900.0) * smoothstep(1340.0, 1520.0, z)
		return Vector3(x, -120.0 + 760.0 * h * (0.75 + 1.1 * absf(n.get_noise_2d(x * 0.09, z * 0.09))) + 60.0 * n.get_noise_2d(x * 0.4, z * 0.4) * smoothstep(1340.0, 1520.0, z), z))
	_add(giant, mesh, _skin())
