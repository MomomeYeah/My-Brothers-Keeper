extends Node3D
## Act one. Holds the state of the valley, everything the table can do, and the reveal.
const PACE := [0.15, 0.15, 0.15, 0.15, 0.28]  # levels a second; the last is the west ridge

var real: Valley
var shop: Workshop
var out: Outside
var works: Works
var player: Player
var env: Environment
var sky
var look: ActOneLook
var sky_ambient := false             # the new look takes its soft light from the sky
var amb := 0.55
var deep_amb := 0.16
var fogc := Color(0.74, 0.72, 0.68)
var sun: DirectionalLight3D
var busy := false
var rung := false
var revealed := false
var walking := false                 # after the reveal: out on the open ground, before the ride
var ride: Ride
var sun_home := Basis()              # where the sun stands, for a world that has not turned
var sel := 0
var loose := [-1, -1, -1, -1]        # a wrong piece lying in a gap
var loose_nodes := {}
var held_node: Node3D
var held_id := ""
var deep := 0.0                      # 0 outside, 1 underground
var haze := 0.0011
var knock := 14.0
var dust: GPUParticles3D
# the five things that move, each following its target by itself, so several can travel together
var at := [0.0, 0.0, 0.0, 0.0, 0.0]
var vel := [0.0, 0.0, 0.0, 0.0, 0.0]
var lead := [-1.0, -1.0, -1.0, -1.0, -1.0]   # warning time left before it starts; -1 when still
var wob := [0.0, 0.0, 0.0, 0.0, 0.0]
var stirs: Array = []
var puff: GPUParticles3D
var birds: Birds
var toppling := false
var beat := 0.0
var draining := false
var spill: GPUParticles3D
var dunk := 0.0                      # how far the centre piece has gone from the player towards the water on the table

func _ready() -> void:
	Valley.setup()
	Valley.groves = []; Valley.swards = []; Valley.crags = []
	Valley.land.set_shader_parameter("mach", 0.0)
	Valley.earth.set_shader_parameter("mach", 0.0); Valley.earth.set_shader_parameter("well", Vector3.ZERO)
	_sky()
	real = Valley.make("real")
	add_child(real)
	shop = Workshop.build(self)
	out = Outside.build(self)
	works = Works.build(self)
	_dust()
	_stirs()
	_from_save()
	var spots := {"cellar": [Vector3(1.0, 15.0, 80.5), PI], "workshop": [Vector3(3.4, 20.1, 81), 0.3], "rim": [Valley.at(70, -72, 0.3), 0.3], "hall": [Vector3(-11, Works.Y + 0.1, -9), PI]}
	var sp: Array = spots[Save.s.place]
	player = Player.spawn(self, sp[0], sp[1])
	player.kill_y = -72.0
	player.cam.far = 5000
	rung = Save.s.place != "cellar" or Save.s.west > 0
	_show_held()
	Sfx.loop("wind", -16.0); Sfx.loop("drone_fog", -26.0, 6.0); Sfx.loop("water", -60.0); Sfx.loop("drone_deep", -60.0)
	HUD.title("", "")
	look = ActOneLook.add(self)
	ride = Ride.new()
	ride.g = self
	add_child(ride)
	if Save.s.core == 3: _already()

func _sky() -> void:
	env = Kit.environment(self)
	sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.27, 0.4, 0.58)
	sky.sky_horizon_color = Color(0.86, 0.8, 0.7)
	sky.ground_horizon_color = Color(0.86, 0.8, 0.7)
	sky.ground_bottom_color = Color(0.6, 0.6, 0.6)
	sky.sky_curve = 0.13
	sky.sun_angle_max = 12.0
	var s := Sky.new()
	s.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.66, 0.73, 0.82)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.72, 0.68)
	env.fog_density = haze
	env.fog_sky_affect = 0.25
	env.fog_sun_scatter = 0.15
	sun = Kit.sun(self, Vector3(0.36, -0.55, 0.75), Color(1.0, 0.88, 0.7), 2.0, 640.0)
	sun_home = sun.basis

func _dust() -> void:
	dust = GPUParticles3D.new()
	dust.amount = 1400; dust.lifetime = 9.0; dust.emitting = false
	dust.visibility_aabb = AABB(Vector3(-150, -150, -150), Vector3(300, 300, 300))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(85, 14, 55)
	pm.gravity = Vector3(0, -7, 0)
	pm.initial_velocity_min = 0; pm.initial_velocity_max = 4
	pm.scale_min = 0.4; pm.scale_max = 2.4
	pm.angular_velocity_min = -200; pm.angular_velocity_max = 200
	dust.process_material = pm
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * 0.35
	bm.material = Kit.mat(Color(0.3, 0.27, 0.22))
	dust.draw_pass_1 = bm
	dust.position = Vector3(0, 85, -30)
	add_child(dust)

func _from_save() -> void:
	var s: Dictionary = Save.s
	for i in 5:
		at[i] = float(goal(i)); vel[i] = 0.0; lead[i] = -1.0
		if i < 4: real.lift[i] = at[i]
	real.wlift = at[4]
	real.water_y = -2.0 if s.west == 2 and s.wlevel == 0 else Valley.WATER
	real.fall = 1.0 if fallen() else 0.0
	real.slip = 1.0 if fallen() else 0.0
	real.apply(); shop.mini.copy(real)
	out.flooded(real.water_y > 0.0)
	_dress()
	for i in 4: if s.hooks[i]: works.lit(i, true)
	if s.core >= 1:
		works.pedestal.position.y = Works.Y
		works.open_gate(true)
	if s.core == 1: works.beacon(true, true)
	if s.core >= 2: works.core_piece.hide()

## Shows and hides pieces to match the state.
func _dress() -> void:
	var s: Dictionary = Save.s
	shop.mini.thumb_mesh.visible = s.west == 2
	shop.mini.unheld(s.west != 2)
	shop.mini.core.visible = s.core == 3
	shop.mini.around.show_beds([s.ridge[0] == 2, s.ridge[1] == 2, s.ridge[2] == 2, s.ridge[3] == 2, s.west == 2])
	out.west_piece.visible = s.west == 0
	for i in 4:
		shop.mini.ridges[i][0].visible = s.ridge[i] == 2
		out.ridge_pieces[i].visible = s.ridge[i] == 0

func keep() -> void: Save.store()

func objective() -> String:
	var s: Dictionary = Save.s
	if revealed: return "Something has risen among the stones in the Hollow." if walking else ""
	if s.core == 2 and drowned():
		if fallen(): return "Wait for the water to go down."
		return ["The middle of the table is under water. The piece that holds it in is in the winding house, at the end of the west path.",
			"The west ridge has a gap waiting for it on the table.", "Lower the west ridge, and the middle will drain."][s.west]
	if s.core == 2: return "The centre piece belongs in the middle of the table."
	if s.core == 1: return "Something came up out of the floor of the Deep Works."
	if s.ridge.count(2) == 4:
		if s.place == "hall": return "Four loose lines, one drum. It takes them in the order the ridges lie, west to east."
		if s.level == [3, 2, 1, 0]: return "The ridges make a stair, from the East House side up to a lit door in the tower."
		return "There is a lit door high in the tower beyond the ridges. The painting in the East House shows a way up."
	if s.ridge.max() > 0: return "Four gaps at the north of the table. Compare the pieces with the ridges outside the window."
	if s.west == 2: return "The four ridge pieces are in the East House, across the Hollow." if s.wlevel == 0 else "The East House is across the water. The west ridge is holding the water in."
	if s.west == 1: return "The west ridge has a gap waiting for it on the table."
	return "Pieces are missing from the table. The note over the bench says where they went."

# ------------------------------------------------------------ carrying

func carried() -> Array:
	var a := []
	if Save.s.west == 1: a.append("west")
	for i in 4: if Save.s.ridge[i] == 1 and not loose.has(i): a.append("r%d" % i)
	if Save.s.core == 2: a.append("core")
	return a

func current() -> String:
	var c := carried()
	return "" if c.is_empty() else c[posmod(sel, c.size())]

func label(id: String) -> String:
	if id == "west": return "the west ridge"
	if id == "core": return "the centre piece"
	return "the ridge with " + Valley.NAMES[int(id.right(1))]

func _show_held() -> void:
	var id := current()
	var names := []
	for c: String in carried(): names.append(label(c).trim_prefix("the ridge with "))
	HUD.carry(names, carried().find(id))
	if id == held_id: return
	held_id = id
	if held_node: held_node.queue_free()
	held_node = null
	if id == "": return
	held_node = out.piece(id)
	player.hand.add_child(held_node)
	if look: look.refresh()
	held_node.scale = Vector3.ONE * (0.42 if id != "core" else 0.62)
	held_node.position = Vector3(0.05, 0.02, 0.12)
	held_node.rotation = Vector3(0.25, 0.5, 0)

func take(id: String) -> void:
	if busy: return
	if id == "west":
		if Save.s.west > 0: return
		Save.s.west = 1
	else:
		var i := int(id.right(1))
		if Save.s.ridge[i] > 0: return
		Save.s.ridge[i] = 1
	Sfx.play("loose", -4.0); Sfx.play("chime", -16.0, 0.8)
	sel = carried().find(id)
	if carried().size() == 1: HUD.say("You can carry several pieces at once.", 4.0)
	_dress(); _show_held(); keep()

func take_core() -> void:
	if Save.s.core != 1 or busy: return
	Save.s.core = 2
	works.core_piece.hide()
	works.beacon(false)
	Sfx.play("loose", -4.0); Sfx.play("thump", -2.0)
	sel = 99
	sel = carried().find("core")
	_show_held(); keep()

# ------------------------------------------------------------ the table

func _tick(level: float) -> void: Sfx.play("latch", -10.0, 0.9 + level * 0.06)

func press_bell() -> void:
	if busy or revealed: return
	busy = true
	rung = true
	Sfx.play("click", -6.0)
	var tw := create_tween()
	tw.tween_property(real, "dip", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_property(real, "dip", 0.0, 1.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play("rumble", -14.0, 1.3)
	await get_tree().create_timer(0.55, false).timeout
	_ring(-4.0)
	await tw.finished
	busy = false

func _ring(db: float) -> void:
	Sfx.play("bell", db, 1.0)
	var b: Node3D = real.tower.get_node("Bell")
	var tw := create_tween()
	for k in 7: tw.tween_property(b, "rotation:x", 0.55 * (1.0 - k / 7.0) * (1 if k % 2 else -1), 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(b, "rotation:x", 0.0, 0.5)

# ------------------------------------------------------------ moving the land

func goal(i: int) -> int: return Save.s.wlevel if i == 4 else Save.s.level[i]
func moving() -> bool: return lead.max() > -1.0

## The old bell tower comes down when the west ridge drops, and stays down.
func fallen() -> bool: return Save.s.west == 2 and Save.s.wlevel == 0

func _stirs() -> void:
	for i in 5:
		var l: float = 110.0 if i == 4 else Valley.LEN[i]
		var n := Node3D.new()
		add_child(n)
		if i == 4:
			n.position = Valley.TROOT + Vector3(0, -8, 0); n.rotation.y = atan2(-Valley.TDIR.x, -Valley.TDIR.y)
		else: n.position = Vector3(Valley.X[i], -2, Valley.ROOT_Z)
		stirs.append([_puffs(n, Vector3(0, 6, -l * 0.36), Vector3(25, 7, l * 0.46), 260, 8.0), _rocks(n, Vector3(0, 7, -l * 0.4), Vector3(20, 3, l * 0.45))])
	puff = _puffs(self, Vector3.ZERO, Vector3(4, 8, 4), 60, 5.0)
	spill = _puffs(self, Vector3(-100, 4, -12), Vector3(9, 1.5, 11), 140, 3.0)       # spray where the water goes over the west ridge
	spill.draw_pass_1 = spill.draw_pass_1.duplicate(true)
	spill.draw_pass_1.size = Vector2(9, 9)
	var sm: StandardMaterial3D = spill.draw_pass_1.material.duplicate()
	sm.albedo_color = Color(0.92, 0.95, 0.97)
	spill.draw_pass_1.material = sm
	birds = Birds.new()
	add_child(birds)

func _puffs(p: Node3D, c: Vector3, ext: Vector3, n: int, life: float) -> GPUParticles3D:
	var q := GPUParticles3D.new()
	q.amount = n; q.lifetime = life; q.emitting = false
	q.visibility_aabb = AABB(-ext - Vector3.ONE * 40, ext * 2 + Vector3.ONE * 80)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = ext
	pm.gravity = Vector3(0.5, 0.5, 0.3)
	pm.direction = Vector3.UP; pm.spread = 60; pm.initial_velocity_min = 1.0; pm.initial_velocity_max = 5.5
	pm.scale_min = 0.5; pm.scale_max = 1.5
	pm.angle_min = -180; pm.angle_max = 180
	var sc := CurveTexture.new()
	sc.curve = Curve.new()
	sc.curve.add_point(Vector2(0, 0.35)); sc.curve.add_point(Vector2(1, 1))
	pm.scale_curve = sc
	var g := Gradient.new()
	g.offsets = [0.0, 0.2, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 0.62), Color(1, 1, 1, 0)]
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	q.process_material = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.77, 0.63)
	var soft := GradientTexture2D.new()
	soft.fill = GradientTexture2D.FILL_RADIAL; soft.fill_from = Vector2(0.5, 0.5); soft.fill_to = Vector2(0.98, 0.5)
	soft.gradient = Gradient.new()
	soft.gradient.offsets = [0.0, 1.0]
	soft.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	m.albedo_texture = soft
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.proximity_fade_enabled = true; m.proximity_fade_distance = 5.0
	m.roughness = 1.0
	var qm := QuadMesh.new()
	qm.size = Vector2(16, 16)
	qm.material = m
	q.draw_pass_1 = qm
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.position = c
	p.add_child(q)
	return q

func _rocks(p: Node3D, c: Vector3, ext: Vector3) -> GPUParticles3D:
	var q := GPUParticles3D.new()
	q.amount = 160; q.lifetime = 3.2; q.emitting = false
	q.visibility_aabb = AABB(-ext - Vector3.ONE * 60, ext * 2 + Vector3.ONE * 120)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = ext
	pm.gravity = Vector3(0, -9, 0)
	pm.spread = 80; pm.initial_velocity_min = 0; pm.initial_velocity_max = 3
	pm.scale_min = 0.5; pm.scale_max = 4.0
	pm.angular_velocity_min = -200; pm.angular_velocity_max = 200
	q.process_material = pm
	var bm := BoxMesh.new()
	bm.size = Vector3(0.7, 0.5, 0.6)
	bm.material = Kit.mat(Color(0.3, 0.27, 0.23))
	q.draw_pass_1 = bm
	q.position = c
	p.add_child(q)
	return q

func _motors(dt: float) -> void:
	if revealed: return
	var n := 0
	for i in 5:
		var to := float(goal(i))
		if lead[i] < 0.0 and at[i] != to:
			lead[i] = 1.9
			_omen(i)
		if lead[i] > 0.0:                      # it gathers itself first: time to look up from the table
			lead[i] = maxf(0.0, lead[i] - dt)
			wob[i] = randf_range(-0.006, 0.006)
			n += 1
		elif lead[i] == 0.0:
			n += 1
			var top: float = PACE[i]
			var d: float = to - at[i]
			var want := signf(d) * minf(top, sqrt(1.1 * top * absf(d)))
			vel[i] = move_toward(vel[i], want, top * 0.8 * dt)
			at[i] += vel[i] * dt
			wob[i] = randf_range(-0.002, 0.002)
			if i == 4 and at[4] < 2.75 and real.fall == 0.0 and not toppling: _topple()
			if absf(to - at[i]) < 0.004 or signf(to - at[i]) != signf(d) and signf(vel[i]) == signf(d):
				at[i] = to; vel[i] = 0.0; lead[i] = -1.0; wob[i] = 0.0
				Sfx.play("boom", -5.0, 0.85); player.shake(0.5)
				for q in stirs[i]: q.emitting = false
				if i == 4 and to > 0.0: keep()
		if i < 4: real.lift[i] = at[i] + wob[i]
		else: real.wlift = at[i] + wob[i] * 2.0
	if n > 0:
		beat -= dt
		if beat < 0.0:
			beat = 1.9
			Sfx.play("rumble", -6.0 + n, randf_range(0.72, 0.9))
			if randf() < 0.55: Sfx.play("groan", -10.0, randf_range(0.6, 0.95))
			if randf() < 0.4: Sfx.play("creak", -17.0, randf_range(0.5, 0.8))
			player.shake(0.33 + 0.04 * n)
	# the water follows the west ridge
	var want: float = clampf(Valley.crest(at[4]) - 0.4, -2.0, Valley.WATER) if Save.s.west == 2 else Valley.WATER
	var pours := want < real.water_y - 0.05
	if pours != draining:
		draining = pours
		if pours: Sfx.play("drain", -2.0)
	spill.emitting = pours and real.water_y > -1.0
	spill.position.y = real.water_y - 1.0
	if real.water_y != want:
		var was: float = real.water_y
		real.water_y = move_toward(was, want, dt * (0.6 if want < was else 1.4))
		if was <= -1.99 and real.water_y > -1.99: out.flooded(true)
		elif real.water_y <= -1.99: out.flooded(false)
	# nothing holds the boulders at its western end any longer
	if fallen() and real.slip < 1.0 and real.water_y < 2.5:
		if real.slip == 0.0: Sfx.play("rumble", -13.0, 1.15)
		var had := real.slip
		real.slip = minf(1.0, had + dt / 5.0)
		for q in [0.62, 0.78, 0.95]:
			if had < q and real.slip >= q: Sfx.play("thump", -11.0, 1.1 - q * 0.4)

func _omen(i: int) -> void:
	Sfx.play("creak", -12.0, 0.7); Sfx.play("thump", -5.0, 0.8)
	Sfx.play("rumble", -9.0, 0.6)
	player.shake(0.35)
	beat = 1.6
	for q in stirs[i]: q.emitting = true
	birds.scare(real.tower.global_position + Vector3(0, 14, 0) if i == 4 else real.ridges[i][1].global_position + Vector3(0, 10, -17))

func west_prompt() -> String:
	if busy or revealed: return ""
	if Save.s.west < 2:
		if current() == "west": return "Set the west ridge here"
		return "~A gap. Something long and low belongs here"
	return "Lower the west ridge" if Save.s.wlevel == 3 else ""       # down is down: it has done its work

func west_alt() -> String: return "next piece" if carried().size() > 1 and (Save.s.west < 2 or Save.s.wlevel == 3) else ""

func west_use(dir: int) -> void:
	if busy or revealed: return
	if Save.s.west < 2:
		if dir < 0: _next(); return
		if current() != "west": return
		Save.s.west = 2
		sel = 0
		_dress(); _show_held(); keep()
		await _answer(4)
		return
	if dir < 0: next_piece(); return
	if Save.s.wlevel == 0: return
	Save.s.wlevel = 0
	_tick(0); keep()

## Q, when it has nothing else to do, brings the next piece to hand.
func next_piece() -> void:
	if not busy and not revealed and carried().size() > 1: _next()

func _next() -> void:
	sel = posmod(sel, maxi(1, carried().size())) + 1
	Sfx.play("click", -12.0); _show_held()

## A piece has latched: the real ridge shudders in reply.
func _answer(i: int) -> void:
	busy = true
	Sfx.play("latch", 0.0)
	await get_tree().create_timer(0.45, false).timeout
	Sfx.play("rumble", -6.0); Sfx.play("groan", -10.0, 1.0)
	player.shake(0.4)
	var f := func(v: float):
		var w := sin(v * 22.0) * (1.0 - v) * 0.09
		wob[i] = w * 1.6
	var tw := create_tween()
	tw.tween_method(f, 0.0, 1.0, 2.0)
	await tw.finished
	busy = false

## It leans, seems to hold, and then goes.
func _topple() -> void:
	toppling = true
	puff.global_position = real.tower.global_position + Vector3(0, 6, 0)
	Sfx.play("creak", -4.0, 0.6); Sfx.play("collapse", -9.0, 1.3); _ring(-4.0)
	var tw := create_tween()
	tw.tween_property(real, "fall", 0.09, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.7)
	tw.tween_property(real, "fall", 1.0, 2.3).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	await tw.finished
	puff.emitting = true
	Sfx.play("collapse", 0.0); Sfx.play("boom", -3.0, 0.9); Sfx.play("bell", -7.0, 0.62)
	player.shake(0.7)
	var t2 := create_tween()
	t2.tween_property(real, "fall", 0.965, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t2.tween_property(real, "fall", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await _wait(4.0)
	puff.emitting = false
	toppling = false

func ridge_prompt(i: int) -> String:
	if busy or revealed: return ""
	if Save.s.ridge[i] == 2 and Save.s.below: return ""
	if Save.s.ridge[i] == 2: return ("Raise " + label("r%d" % i)) if Save.s.level[i] < 3 else "~It won't go any higher"
	if loose[i] >= 0: return "Loose. Take back " + label("r%d" % loose[i])
	if current().begins_with("r"): return "Set %s here" % label(current())
	return "~A gap. A ridge belongs here"

func ridge_alt(i: int) -> String:
	if Save.s.ridge[i] == 2: return "lower it" if Save.s.level[i] > 0 and not Save.s.below else ""
	return "next piece" if loose[i] < 0 and carried().size() > 1 else ""

func ridge_use(i: int, dir: int) -> void:
	if busy or revealed: return
	if Save.s.ridge[i] == 2:
		if Save.s.below: return
		var to := clampi(Save.s.level[i] + dir, 0, 3)
		if to == Save.s.level[i]: return
		Save.s.level[i] = to
		_tick(to); keep()
		return
	if loose[i] >= 0:
		if dir < 0: return
		var j: int = loose[i]
		loose[i] = -1
		loose_nodes[j].queue_free(); loose_nodes.erase(j)
		sel = carried().find("r%d" % j)
		Sfx.play("loose", -8.0); _show_held()
		return
	if dir < 0: _next(); return
	if not current().begins_with("r"): return
	var k := int(current().right(1))
	if k == i:
		Save.s.ridge[i] = 2
		sel = 0
		_dress(); _show_held(); keep()
		await _answer(i)
		return
	loose[i] = k
	var n: Node3D = out.piece("r%d" % k)
	n.position = Vector3(Valley.X[i], 0, Valley.ROOT_Z - 4) * Valley.TINY + Workshop.TABLE + Vector3(0.01, -0.02, 0)
	n.rotation = Vector3(0.03, 0.06, 0.13)
	add_child(n)
	loose_nodes[k] = n
	sel = 0
	Sfx.play("loose", 0.0); _show_held()

## The middle of the table lies under the lake for as long as the real one does.
func drowned() -> bool: return real.water_y > -1.4

func core_prompt() -> String:
	if busy or revealed: return ""
	if drowned():
		if Save.s.core != 2: return "~There is a gap down there, under the water"
		return "~Wait for the water to go down" if fallen() else "~The middle is under water. The west ridge is holding it in"
	if Save.s.core == 2 and moving(): return "~Wait for the ground to settle"
	return "Set the centre piece" if Save.s.core == 2 else "~A gap in the middle of everything"

func core_use() -> void:
	if busy or revealed or Save.s.core != 2: return
	if drowned() and not fallen(): await _refused(); return
	if moving() or drowned(): return
	reveal()

## The piece goes down into the water on the table and is handed straight back; then the west ridge shows itself.
func _refused() -> void:
	busy = true
	sel = carried().find("core")
	_show_held()
	var tw := create_tween()
	tw.tween_property(self, "dunk", 1.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func():
		Sfx.play("splash", -13.0, randf_range(0.95, 1.05)))
	tw.tween_interval(0.2)
	tw.tween_property(self, "dunk", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	busy = false
	shop.beckon = Workshop.BECKON

# ------------------------------------------------------------ the Deep Works

func hook_prompt(i: int) -> String:
	if busy or Save.s.hooks[i]: return ""
	if works.held == i: return "Hang it back up"
	if works.held >= 0: return ""
	return "Take the line marked with " + Valley.NAMES[i]

func hook_use(i: int) -> void:
	if busy or Save.s.hooks[i]: return
	if works.held == i: works.held = -1
	elif works.held < 0: works.held = i
	Sfx.play("loose", -8.0, 1.3)

func socket_prompt(i: int) -> String:
	if busy or Save.s.hooks[i]: return ""
	return "Hook the line on" if works.held >= 0 else "~An empty socket"

func socket_use(i: int) -> void:
	if busy or Save.s.hooks[i] or works.held < 0: return
	busy = true
	var id := works.held
	var h: Dictionary = {}
	for q in works.hooks: if q.id == id: h = q
	h["at"] = works._socket(i) - Vector3(0, 0, 0.35)
	works.held = -1
	Sfx.play("latch", -4.0)
	await get_tree().create_timer(0.8, false).timeout
	if id != i:
		Sfx.play("clang", -6.0, 0.7); Sfx.play("loose", 0.0)
		player.shake(0.2)
		h.erase("at")
		busy = false
		return
	Save.s.hooks[i] = true
	h.erase("at")
	keep()
	works.lit(i)
	Sfx.play("groan", -1.0, 0.75 + 0.1 * i); Sfx.play("rumble", -4.0)
	player.shake(0.6)
	await get_tree().create_timer(1.4, false).timeout
	if Save.s.hooks.count(true) == 4: await _drum()
	busy = false

func _drum() -> void:
	await get_tree().create_timer(0.8, false).timeout
	Sfx.play("rumble", 2.0, 0.8); Sfx.play("groan", 1.0, 0.6); Sfx.play("creak", -4.0, 0.5)
	player.shake(0.8)
	var tw := create_tween()
	tw.tween_property(works, "spin", 0.55, 2.0)
	tw.tween_interval(2.6)
	tw.tween_property(works, "spin", 0.0, 1.2)
	await tw.finished
	Sfx.play("boom", -4.0); player.shake(0.7)
	Save.s.core = 1
	keep()
	works.open_gate()
	Sfx.play("door", -6.0)
	works.beacon(true)
	await _wait(1.4)
	Sfx.play("creak", -4.0, 0.8); Sfx.play("rumble", -6.0, 1.2)
	var t2 := create_tween()
	t2.tween_property(works.pedestal, "position:y", Works.Y, 4.5).set_trans(Tween.TRANS_SINE)
	await t2.finished
	Sfx.play("latch", -4.0); Sfx.play("chime", -8.0, 0.7)

# ------------------------------------------------------------ the reveal

func _wait(t: float) -> void: await get_tree().create_timer(t, false).timeout

## How the five of them move, by the clock, so that the order they go in can be checked (tests: fist).
const CLENCH := {"close": 16.0, "open": 14.5}
const HALF := [0.52, 0.5, 0.48, 0.5, 0.5]                 # and it stays half closed: the four ridges, then the west one
static func _slow(t: float, from: float, length: float) -> float: return 0.5 - 0.5 * cos(PI * clampf((t - from) / length, 0.0, 1.0))

func close_at(t: float) -> void:
	for i in 4: real.curl[i] = _slow(t, 1.0 - 0.3 * i, 15.0)
	real.fold = _slow(t, 0.0, 14.6)               # one motion: the west ridge leads by just under a second and the others follow close behind

func open_at(t: float) -> void:
	for i in 4: real.curl[i] = lerpf(1.0, HALF[i], _slow(t, 0.4 * i, 13.0))
	real.fold = lerpf(1.0, HALF[4], _slow(t, 1.0, 13.5))      # and comes out among the last

## Back in a saved game, or by the chapter list, with the reveal over and done.
func _already() -> void:
	revealed = true
	open_at(CLENCH.open)
	for i in 4: real.lift[i] = 0.5
	real.wlift = 2.0; real.shed = 1.0; real.bare = true
	real.apply()
	haze = 0.00032; env.fog_density = haze
	sun.light_energy = 2.4; env.ambient_light_energy = maxf(0.6, amb); sky.energy_multiplier = 1.0; env.fog_light_energy = 1.0
	Valley.land.set_shader_parameter("mach", 0.85)
	shop.lights(0.7)
	for k in real.bones.size(): real.harden(k)
	player.respawn = Vector3(3.4, 20.1, 81)
	ride.cloud(0.0)
	walking = true
	ride.rise(0.1)

func reveal() -> void:
	busy = true
	revealed = true
	Save.s.core = 3
	_dress(); _show_held()
	player.respawn = Vector3(3.4, 20.1, 81)
	Sfx.play("latch", 2.0)
	Sfx.loop("wind", -40.0, 2.0); Sfx.loop("drone_fog", -60.0, 2.0)
	await _wait(2.6)
	for k in 3:
		Sfx.play("thump", -4.0 + k * 3.0); player.shake(0.2 + 0.12 * k)
		if k == 1: shop.shut(true)
		await _wait(1.5 - k * 0.3)
	# every ridge comes level
	Sfx.play("rumble", 0.0); Sfx.play("groan", -4.0, 0.9)
	player.shake(0.5)
	var from: Array = real.lift.duplicate()
	var wf: float = real.wlift
	var tw := create_tween()
	tw.tween_method(func(v):
		for i in 4: real.lift[i] = lerpf(from[i], 0.5, v)
		real.wlift = lerpf(wf, 2.0, v), 0.0, 1.0, 3.4).set_trans(Tween.TRANS_SINE)
	await tw.finished
	Sfx.play("boom", -2.0); player.shake(0.5)
	await _wait(0.9)
	# and closes
	dust.emitting = true
	Sfx.play("groan", 3.0, 0.62); Sfx.play("rumble", 3.0, 0.75)
	var t2 := create_tween().set_parallel()
	t2.tween_method(close_at, 0.0, CLENCH.close, CLENCH.close)
	t2.tween_property(real, "shed", 1.0, 12.0)                     # the ordinary land lets go of it
	t2.tween_method(func(v):
		Valley.land.set_shader_parameter("mach", v), 0.0, 0.85, 10.0).set_delay(2.0)
	t2.tween_method(shop.lights, 1.0, 0.5 if look.on else 0.22, 7.0).set_delay(4.5)
	t2.tween_property(sun, "light_energy", 0.5, 7.0).set_delay(7.0)
	t2.tween_property(env, "ambient_light_energy", deep_amb, 9.0).set_delay(5.0)
	t2.tween_property(env, "fog_light_energy", 0.3, 9.0).set_delay(5.0)
	t2.tween_property(sky, "energy_multiplier", 0.35, 9.0).set_delay(5.0)
	for k in 6:
		player.shake(0.5 + 0.05 * k)
		await _wait(2.7)
		Sfx.play("rumble", 1.0, 0.7 + 0.05 * k)
		if k % 2: Sfx.play("groan", 1.0, 0.55 + 0.06 * k)
	if t2.is_running(): await t2.finished          # it may be done already, and then it would never say so
	Sfx.play("boom", 5.0, 0.8); player.shake(1.1)
	dust.emitting = false
	ride.cloud(4.0)
	for k in real.bones.size():                    # one at a time, in the dark, so that none of it is felt
		real.harden(k); await _wait(0.3)
	await _wait(1.3)
	# the only sound in the world: the fallen bell, shifting where it lies
	Sfx.play("bell", -17.0, 0.62)
	await _wait(3.5)
	Sfx.play("breath", 0.0)
	await _wait(3.0)
	# it opens, a little, and lets the morning back in
	Sfx.play("awe_sleeper", 0.0); Sfx.play("groan", -5.0, 0.8); Sfx.play("rumble", -4.0, 0.8)
	player.shake(0.4)
	haze = 0.00032
	var t3 := create_tween().set_parallel()
	t3.tween_method(open_at, 0.0, CLENCH.open, CLENCH.open)
	t3.tween_property(sun, "light_energy", 2.4, 9.0)
	t3.tween_property(env, "ambient_light_energy", maxf(0.6, amb), 9.0)
	t3.tween_property(env, "fog_light_energy", 1.0, 9.0)
	t3.tween_property(sky, "energy_multiplier", 1.0, 9.0)
	t3.tween_method(shop.lights, 0.5 if look.on else 0.22, 0.7, 6.0).set_delay(5.0)
	await t3.finished
	Sfx.play("thump", -4.0)
	Sfx.loop("wind", -14.0, 4.0)
	shop.shut(false)
	real.bare = true
	busy = false; walking = true
	Save.s.place = "workshop"; keep()             # from here on, Continue puts you back at the table with the way open
	await _wait(5.0)
	ride.rise(7.0)

# ------------------------------------------------------------ every frame

func _process(dt: float) -> void:
	if is_instance_valid(player): _motors(dt)
	real.apply()
	shop.mini.copy(real)
	if not is_instance_valid(player): return
	if held_node and held_id == "core":
		var rest := Vector3(0.05, 0.02, 0.12)
		held_node.position = rest if dunk == 0.0 else player.hand.to_local((player.hand.to_global(rest)).lerp(Workshop.TABLE + Vector3(0, Valley.WATER * Valley.TINY - 0.01, -0.03), dunk))
		held_node.scale = Vector3.ONE * lerpf(0.62, 0.8, clampf(dunk, 0.0, 1.0))
	var p := player.global_position
	var under := Works.holds(p)
	deep = move_toward(deep, 1.0 if under else 0.0, dt * 0.9)
	var hide_sky := under
	for c in out.clouds: c.visible = not hide_sky
	sun.visible = not hide_sky
	env.background_mode = Environment.BG_COLOR if hide_sky else Environment.BG_SKY
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY if sky_ambient and not hide_sky else Environment.AMBIENT_SOURCE_COLOR
	if not revealed or walking:
		env.ambient_light_energy = lerpf(amb, deep_amb, deep)
		env.fog_light_color = fogc.lerp(Color(0.10, 0.11, 0.13), deep)
	env.fog_density = lerpf(env.fog_density, lerpf(haze, 0.006, deep), 1.0 - exp(-dt * 2.5)) if not under else 0.006
	var inside := p.z > 70 and p.z < 92 and absf(p.x) < 9.2 and p.y > 14
	player.step_sound = "step_stone" if inside or under or p.y > 14.5 and absf(p.z - Works.TZ) < 3 else ("step_grass" if Valley.height(p.x, p.z) > 6.0 else "step_stone")
	if not revealed or walking:
		Sfx.loop("wind", lerpf(-24.0 if inside else -13.0, -60.0, deep), 0.4)
		Sfx.loop("drone_deep", lerpf(-60.0, -14.0, deep), 0.4)
		var near_water := clampf(1.0 - (Vector2(p.x, p.z + 4).length() - 50.0) / 50.0, 0, 1) if real.water_y > 0.0 and not under else 0.0
		Sfx.loop("water", lerpf(-60.0, -18.0, sqrt(near_water)), 0.4)
		# the ground knocks, now and then; more often as the work goes on
		knock -= dt
		if knock < 0.0 and rung:
			var n: int = Save.s.ridge.count(2) + Save.s.hooks.count(true)
			knock = randf_range(1.0, 1.5) * (34.0 - n * 3.0)
			Sfx.play("thump", -13.0 + n * 0.9 + 4.0 * deep)
			player.shake(0.1 + 0.02 * n)
	# Whoever has ridden down the tower is done with the ridges. Not sooner: a ridge that stops answering when it is right gives the answer away.
	if under and p.y < -40 and not Save.s.below:
		Save.s.below = true
		keep()
	# where to come back to
	var spot := ""
	if inside and p.y > 19.5: spot = "workshop"; player.respawn = Vector3(3.4, 20.1, 81)
	elif under and p.y < -40 and p.z > -14 and p.z < 54: spot = "hall"; player.respawn = Vector3(-11, Works.Y + 0.1, -9)
	elif under and p.y < -40 and p.z < -14 and player.is_on_floor(): player.respawn = Vector3(Works.TX, Works.Y + 0.1, -100.5)
	elif player.is_on_floor() and p.z < -58 and p.x > 45 and p.y < 14: spot = "rim"; player.respawn = Valley.at(70, -72, 0.3)
	elif player.is_on_floor() and Valley.edge(p.x, p.z) < -8.0 and p.y > 6.0 and p.y < 17 and p.z > -10: player.respawn = p + Vector3(0, 0.1, 0)
	if spot != "" and spot != Save.s.place and not revealed:
		Save.s.place = spot
		keep()
	# off the edge, among the trees below: nowhere to go, so back to safe ground
	if not under and not revealed and (p.y < -30.0 or Valley.edge(p.x, p.z) > 7.0 and p.y < Foothills.hills(p.x, p.z) - 0.6):
		player.global_position = player.respawn
		player.velocity = Vector3.ZERO
		HUD.flash()
	# now that the land around has gone there is nothing to land on
	if revealed and not under and p.y < -14.0:
		player.global_position = player.respawn
		player.velocity = Vector3.ZERO
		HUD.flash()
	# the same underground: never up to the surface, away from the lift
	if p.y < Works.Y - 2.5:
		player.global_position = player.respawn
		player.velocity = Vector3.ZERO
		HUD.flash()
	# if the water comes back while someone is down there, put them on dry land
	# The same goes for the gap beside the west ridge, which is also the sure way home for anyone who jumped across to the far shore.
	var gap := p.x < -84.0 and p.z > -90.0 and p.z < 20.0 and p.y > -30.0 and p.y < 0.0      # low enough that a good jump over it is not cut short
	var inlet := p.x < -80.0 and p.z > -37.0 and p.z < 9.0 and p.y > -30.0        # the lake reaches a little past the brink here
	if real.water_y > 0.0 and p.y < real.water_y - 1.2 and not under and not revealed and (gap or inlet or p.y > -5.0 and Valley.edge(p.x, p.z) < 0.0):
		player.global_position = Vector3(3.4, 20.1, 81)
		player.velocity = Vector3.ZERO
		HUD.flash()
