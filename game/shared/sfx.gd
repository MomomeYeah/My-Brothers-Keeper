extends Node
var _cache := {}
var _loops := {}
var _bus := 0                  # everything the game plays goes through one channel, so that it can all be faded together
var _dying: Tween
var hushed := false            # a test is driving: no sound at all, unless it was started with --sound

func _ready() -> void:
	_bus = AudioServer.bus_count
	AudioServer.add_bus(); AudioServer.set_bus_name(_bus, "World")
	var a := OS.get_cmdline_user_args()
	hushed = Array(a).any(func(x): return x.begins_with("--bot=")) and not "--sound" in a
	AudioServer.set_bus_mute(0, hushed)

## Silent while another window is in front.
func _notification(what: int) -> void:
	if hushed or "--sound" in OS.get_cmdline_user_args(): return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT: AudioServer.set_bus_mute(0, true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN: AudioServer.set_bus_mute(0, false)

func _get_stream(n: String, loop := false) -> AudioStreamWAV:
	if not _cache.has(n):
		var s: AudioStreamWAV = load("res://audio/%s.wav" % n)
		if loop:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
		_cache[n] = s
	return _cache[n]

func play(n: String, db := 0.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = _get_stream(n); p.bus = "World"
	p.volume_db = db
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func loop(n: String, db := 0.0, fade := 2.0) -> void:
	if not _loops.has(n):
		var p := AudioStreamPlayer.new()
		p.stream = _get_stream(n, true); p.bus = "World"
		p.volume_db = -60
		add_child(p)
		p.play()
		_loops[n] = p
	create_tween().tween_property(_loops[n], "volume_db", db, fade)

## Everything dies away together, and so does anything that starts meanwhile, such as footsteps. silence() ends it.
func die_away(time: float) -> void:
	_dying = create_tween()
	_dying.tween_method(func(db: float): AudioServer.set_bus_volume_db(_bus, db), 0.0, -60.0, time)

## Stops every sound, then puts the volume back for whatever is played next.
func silence() -> void:
	if _dying: _dying.kill()
	_loops.clear()
	for p in get_children(): p.queue_free()
	await get_tree().create_timer(0.1).timeout          # not at once, or the last of them could be heard
	AudioServer.set_bus_volume_db(_bus, 0.0)

func stop_loops() -> void:
	for n in _loops:
		_loops[n].queue_free()
	_loops.clear()
