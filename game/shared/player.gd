class_name Player extends CharacterBody3D

const WALK := 4.6
const SPRINT := 8.5
const JUMP := 4.6
const REACH := 3.2

var cam: Camera3D
var hand: Node3D
var ray: RayCast3D
var target: Node = null
var frozen := false
var step_sound := "step_stone"
var step_sounds: Array = []                    # several to pick from, instead of step_sound
var step_db := -20.0
var respawn := Vector3.ZERO
var kill_y := -20.0
var bot_dir := Vector3.ZERO
var bot_fast := false
var _shake := 0.0
var _stride := 0.0
var _bob := 0.0
var _pitch := 0.0

static func spawn(parent: Node3D, pos: Vector3, yaw := 0.0) -> Player:
	var p := Player.new()
	p.position = pos
	p.respawn = pos
	p.rotation.y = yaw
	parent.add_child(p)
	return p

func _ready() -> void:
	collision_layer = 16
	collision_mask = 1 | 8
	platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	floor_max_angle = deg_to_rad(50)
	floor_snap_length = 0.35
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35; cap.height = 1.8
	cs.shape = cap
	cs.position.y = 0.9
	add_child(cs)
	# You never see your body, but you do cast a shadow.
	var sh := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.28; cm.height = 1.8
	sh.mesh = cm
	sh.position.y = 0.9
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(sh)
	cam = Camera3D.new()
	cam.position.y = 1.65
	cam.fov = 72
	cam.near = 0.05
	cam.far = 6000
	add_child(cam)
	cam.make_current()
	hand = Node3D.new()
	hand.position = Vector3(0.42, -0.42, -0.85)
	cam.add_child(hand)
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -REACH)
	ray.collision_mask = 1 | 2
	cam.add_child(ray)
	HUD.player = self
	HUD.capture(true)

func look_dir(yaw: float, pitch: float) -> void:
	rotation.y = yaw
	_pitch = clampf(pitch, -1.5, 1.5)
	cam.rotation.x = _pitch

func shake(a: float) -> void:
	_shake = maxf(_shake, a)

func _unhandled_input(e: InputEvent) -> void:
	if HUD.blocking() or Bot.active:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look_dir(rotation.y - e.relative.x * Save.opts.sens, _pitch - e.relative.y * Save.opts.sens)
	elif e.is_action_pressed("use"):
		do_use("act")
	elif e.is_action_pressed("alt"):
		do_use("alt")

func do_use(which: String) -> void:
	if target and is_instance_valid(target) and target.has_meta(which) and target.get_meta("prompt").call() != "":
		target.get_meta(which).call()
	elif which == "alt" and get_tree().current_scene.has_method("next_piece"): get_tree().current_scene.next_piece()

func _physics_process(dt: float) -> void:
	var wish := Vector3.ZERO
	var fast := false
	if Bot.active:
		wish = bot_dir
		fast = bot_fast
	elif not HUD.blocking():
		var v := Input.get_vector("left", "right", "fwd", "back")
		wish = basis * Vector3(v.x, 0, v.y)
		fast = Input.is_action_pressed("sprint")
		if Input.is_action_just_pressed("jump") and is_on_floor() and not frozen:
			velocity.y = JUMP
	if frozen:
		wish = Vector3.ZERO
	var goal := wish * (SPRINT if fast else WALK)
	var k := 12.0 if is_on_floor() else 3.0
	velocity.x = lerpf(velocity.x, goal.x, 1.0 - exp(-k * dt))
	velocity.z = lerpf(velocity.z, goal.z, 1.0 - exp(-k * dt))
	if not is_on_floor():
		velocity.y -= 12.0 * dt
	move_and_slide()
	var sp := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and sp > 0.5:
		_stride += sp * dt
		_bob += sp * dt * 3.6
		if _stride > (2.7 if fast else 1.9):
			_stride = 0.0
			Sfx.play(step_sound if step_sounds.is_empty() else step_sounds.pick_random(), step_db, randf_range(0.85, 1.15))
	if global_position.y < kill_y:
		global_position = respawn
		velocity = Vector3.ZERO
		HUD.flash()

func _process(dt: float) -> void:
	_shake = maxf(0.0, _shake - dt * 0.35 * maxf(_shake, 0.15) * 3.0)
	var t := Time.get_ticks_msec() * 0.001
	var s := _shake * _shake * 0.35 * (1.0 if Save.opts.shake else 0.0)
	cam.h_offset = sin(t * 47.0) * s
	cam.v_offset = sin(t * 39.0 + 1.0) * s + sin(_bob) * 0.025
	cam.rotation.z = sin(t * 31.0) * s * 0.15
	target = null
	if ray.is_colliding():
		var c := ray.get_collider() as Node
		if c and c.has_meta("prompt"):
			target = c
	var txt := ""
	if target and not HUD.blocking():
		txt = target.get_meta("prompt").call()
	var alt := ""
	if txt != "" and target.has_meta("alt_prompt"): alt = target.get_meta("alt_prompt").call()
	HUD.prompt(txt, alt)
