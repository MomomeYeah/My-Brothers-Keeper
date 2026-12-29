extends Node
## Is the game silent when another window is in front, and does the sound come back?  (Run without --bot.)
func _ready() -> void:
	await get_tree().process_frame
	var r := [AudioServer.is_bus_mute(0)]
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT); r.append(AudioServer.is_bus_mute(0))
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN); r.append(AudioServer.is_bus_mute(0))
	print("quiet ", "PASS" if r == [false, true, false] else "FAIL", " muted at start, behind, in front: ", r)
	get_tree().quit()
