class_name Lift extends Node3D
## A platform between two floors. Each opening is closed only where stepping through it would be a fall or a crushing:
## you can get on or off as the platform draws near, without waiting for it to stop.
const SILL := 0.05            # it comes to rest just proud of the lower floor, which runs on underneath it
const LEAP := 1.1             # how far below the upper floor it may be while you can still walk in under its roof
var lo := 0.0
var hi := 0.0
var t := 0.0            # 0 bottom, 1 top
var goal := 0.0
var powered := true
var secs := 11.0
var body: AnimatableBody3D
var _gate := []
var _v := 0.0
var size := 4.0
var posts: Array = []         # where the call buttons are: bottom, top

## `face` points out of the shaft through its opening, for the top and the bottom floor.
static func make(parent: Node3D, c: Vector3, size: float, y0: float, y1: float, face_lo: Vector3, face_hi: Vector3, at_top: bool, m: Material, calls := []) -> Lift:
	var l := Lift.new()
	l.position = Vector3(c.x, 0, c.z)
	l.lo = y0 + SILL; l.hi = y1; l.size = size
	l.t = 1.0 if at_top else 0.0
	l.goal = l.t
	parent.add_child(l)
	l.body = AnimatableBody3D.new()
	l.body.sync_to_physics = false
	l.add_child(l.body)
	var b := BoxMesh.new()
	b.size = Vector3(size, 0.5, size)
	var mi := MeshInstance3D.new()
	mi.mesh = b; mi.material_override = m; mi.position.y = -0.25
	l.body.add_child(mi)
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = b.size
	cs.shape = s; cs.position.y = -0.25
	l.body.add_child(cs)
	var post := Vector3(size * 0.5 - 0.35, 0, size * 0.5 - 0.35)
	for k in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
		Kit.box(l.body, Vector3(0.14, 3.0, 0.14), post * k + Vector3(0, 1.5, 0), m, false)
	Kit.box(l.body, Vector3(size - 0.5, 0.14, size - 0.5), Vector3(0, 3.0, 0), m, false)
	var rs := CollisionShape3D.new()        # a roof you cannot pass through
	var rb := BoxShape3D.new()
	rb.size = Vector3(size - 0.5, 0.14, size - 0.5)
	rs.shape = rb; rs.position.y = 3.0
	l.body.add_child(rs)
	Kit.lamp(l.body, Vector3(0, 2.6, 0), Color(1, 0.75, 0.45), 1.6, 8.0)
	Kit.box(l.body, Vector3(0.3, 1.1, 0.3), Vector3(size * 0.5 - 0.6, 0.55, 0), m, false)
	var glow := Kit.mat(Color(1, 0.65, 0.25), 0.5, 0, 2.0)
	Kit.box(l.body, Vector3(0.34, 0.12, 0.34), Vector3(size * 0.5 - 0.6, 1.15, 0), glow, false)
	Kit.use(l.body, Vector3(0.9, 1.6, 0.9), Vector3(size * 0.5 - 0.6, 0.9, 0), l._ask, l.go)
	for q in [[y0, face_lo, 0.0], [y1, face_hi, 1.0]]:
		var g := Kit.blocker(l, Vector3(size, 4, 0.3) if absf(q[1].z) > 0.5 else Vector3(0.3, 4, size), q[1] * (size * 0.5 + 0.1) + Vector3(0, q[0] + 2, 0))
		l._gate.append([g, q[2]])
		# call post, just outside
		var side := Vector3(q[1].z, 0, q[1].x)
		var pp: Vector3 = q[1] * (size * 0.5 + 1.1) + side * (size * 0.5 - 0.5) + Vector3(0, q[0], 0)
		if calls.size() == 2: pp = calls[int(q[2])] - l.position
		l.posts.append(l.position + pp + Vector3(0, 1.1, 0))
		Kit.box(l, Vector3(0.22, 1.1, 0.22), pp + Vector3(0, 0.55, 0), m)
		Kit.box(l, Vector3(0.26, 0.1, 0.26), pp + Vector3(0, 1.15, 0), glow, false)
		var at: float = q[2]
		Kit.use(l, Vector3(0.6, 1.0, 0.6), pp + Vector3(0, 1.0, 0), func(): return "" if l.moving() or absf(l.t - at) < 0.01 else ("Call the lift" if l.powered else "~No power"), func():
			if l.powered and not l.moving(): l._start(at))
	l._place()
	return l

func moving() -> bool: return absf(t - goal) > 0.0001
func _ask() -> String: return "" if moving() else (("Go down" if t > 0.5 else "Go up") if powered else "~No power")
func go() -> void:
	if powered and not moving(): _start(1.0 - goal)
func _start(g: float) -> void:
	goal = g
	_v = 0.0
	Sfx.play("clang", -14.0, 0.8); Sfx.play("creak", -14.0, 0.6)

func _physics_process(dt: float) -> void:
	if not moving(): return
	# ease in and out, never faster than one trip in `secs`
	_v = minf(_v + dt * 0.6, 1.0)
	var left := absf(goal - t)
	var sp := minf(_v, clampf(left * 12.0, 0.04, 1.0)) / secs * 1.15
	t = move_toward(t, goal, sp * dt)
	var was := body.position.y
	_place()
	_carry(body.position.y - was)
	if not moving(): Sfx.play("latch", -8.0)

## A jump inside the moving lift is a jump inside the lift: the rider travels with it.
func _carry(dy: float) -> void:
	var p: Player = HUD.player
	if p == null: return
	var d := p.global_position - body.global_position
	if absf(d.x) > size * 0.5 or absf(d.z) > size * 0.5 or d.y < -1.5 or d.y > 3.0 or p.is_on_floor(): return
	p.global_position.y = clampf(p.global_position.y + dy, body.global_position.y + 0.01, body.global_position.y + 1.1)

func _place() -> void:
	body.position.y = lerpf(lo, hi, t)
	for g in _gate:
		var y := body.position.y
		var open: bool
		if g[1] > 0.5: open = hi - y < LEAP
		else:                    # below, the way is shut only underneath the platform
			g[0].position.y = minf(lo + 2.0, y - 0.55 - 2.0)
			open = y - lo < 0.6
		g[0].collision_layer = 0 if open else 8
