extends Node
## Progress and settings. `s` is the whole state of the game; everything else is built from it.
const PATH := "user://save.json"
const LOOSE := [1, 3, 0, 2]      # where the ridges lie before anyone repairs them, west to east

var s := {}
var opts := {"sens": 0.0022, "volume": 0.9, "shake": true, "preset": ""}      # preset: "low", "high", or "" until the player has been asked
const MARK := "user://loading"   # there only while a world loads. Still there at the next start: the game never got through it
var crashed := false             # High did not get through loading last time, so it is Low now
var _settled := -1.0             # how long the new world has been running; -1 when nothing is loading

func _ready() -> void:
	s = fresh()
	var c := ConfigFile.new()
	if c.load("user://settings.cfg") == OK:
		for k in opts: opts[k] = c.get_value("o", k, opts[k])
	apply_volume()
	process_mode = Node.PROCESS_MODE_ALWAYS
	if FileAccess.file_exists(MARK):
		unmark()
		if opts.preset == "high":
			opts.preset = "low"; crashed = true; store_opts()

## Into whatever `s` says, noting that a world is on its way in.
func enter() -> void:
	mark()
	get_tree().change_scene_to_file(scene())

func mark() -> void:
	if Bot.active: return
	var f := FileAccess.open(MARK, FileAccess.WRITE)
	if f: f.store_string("loading"); _settled = 0.0

func unmark() -> void:
	_settled = -1.0
	if FileAccess.file_exists(MARK): DirAccess.remove_absolute(MARK)

## Safe once the world has really been running for a while: a long freeze counts as one short frame.
func _process(dt: float) -> void:
	if _settled < 0.0 or HUD.player == null: return
	_settled += minf(dt, 0.1)
	if _settled > 5.0: unmark()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: unmark()

func fresh() -> Dictionary:
	return {"west": 0, "ridge": [0, 0, 0, 0], "level": LOOSE.duplicate(), "wlevel": 3, "hooks": [false, false, false, false],
		"core": 0, "below": false, "place": "cellar", "act": 1, "stop": -1, "worked": 0}
# west/ridge: 0 not found, 1 carried, 2 fitted.   core: 0 locked away, 1 released, 2 carried, 3 fitted (in act one: the ridges have closed, and the way on is open)
# act: which one Continue opens.   stop: how far up act two, -1 before the first lever, 0 to 2 the levels, 3 the last lever, 4 the production line
# worked: how many times the metal has been
# below: has been down the tower. The ridges have done their work, so they stay as they are from then on

func store() -> void:
	if Bot.active: return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(s))

func exists() -> bool: return FileAccess.file_exists(PATH)

func restore() -> bool:
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not d is Dictionary: return false
	s = fresh()
	for k in s:
		if not d.has(k): continue      # saved by an earlier version
		if s[k] is int: s[k] = int(d[k])
		elif s[k] is Array:
			if not d[k] is Array or d[k].size() != 4: return false
			for i in 4: s[k][i] = d[k][i] if s[k][i] is bool else int(d[k][i])
		else: s[k] = d[k]
	infer()
	s.wlevel = 3 if s.wlevel >= 2 else 0      # it used to take three steps
	return true

## Worked out afresh from what has been done down there, not trusted: it was once set by falling off the west ridge, and those
## saves must open with ridges that answer. Someone saved in the passage gets them back too, and loses them again at the next ride.
func infer() -> void:
	s.below = s.core > 0 or s.place == "hall" or s.hooks.has(true)

func chapter(n: int) -> void:
	s = fresh()
	if n >= 1:
		s.west = 2; s.wlevel = 0; s.place = "workshop"
	if n >= 2:
		s.ridge = [2, 2, 2, 2]; s.level = [3, 2, 1, 0]; s.place = "rim"
	if n >= 3:
		s.hooks = [true, true, true, true]; s.core = 2; s.below = true; s.place = "workshop"
	if n >= 4: s.core = 3

## Straight to a stop in act two.
func climb(stop: int) -> void:
	chapter(3)
	s.core = 3; s.act = 2; s.stop = stop

## The scene the saved progress belongs to.
func scene() -> String: return "res://act_two/act_two.tscn" if s.act == 2 else "res://act_one/act_one.tscn"

func store_opts() -> void:
	apply_volume()
	if Bot.active: return
	var c := ConfigFile.new()
	for k in opts: c.set_value("o", k, opts[k])
	c.save("user://settings.cfg")

func apply_volume() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, opts.volume)))
