extends Node
## Run: godot --headless --path . res://tests/bake_mountains.tscn   after any change to Outside.mountains()
func _ready() -> void:
	var t := Time.get_ticks_msec()
	var m: ArrayMesh = Outside.mountains()
	print("saved ", ResourceSaver.save(m, "res://act_one/assets/baked/mountains.res", ResourceSaver.FLAG_COMPRESS), " triangles ", m.surface_get_array_index_len(0) / 3, " in ", Time.get_ticks_msec() - t, " ms")
	get_tree().quit()
