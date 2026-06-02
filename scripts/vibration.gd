extends Node

var vibration_enabled
func _ready():
	vibration_enabled=Globals.vibration_enabled
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	vibration_enabled=Globals.vibration_enabled

func vibrate(duration_ms: int):
	if vibration_enabled:
		Input.vibrate_handheld(duration_ms)

func vibrate_short():
	vibrate(30)
func vibrate_lose():
	Input.vibrate_handheld(60) 
	await get_tree().create_timer(0.2).timeout
	
	Input.vibrate_handheld(60) 
	await get_tree().create_timer(0.2).timeout
	
	Input.vibrate_handheld(60)
	await get_tree().create_timer(0.2).timeout
	
	Input.vibrate_handheld(400)


func vibrate_invalid():
	vibrate(20)
	#await get_tree().create_timer(0.05).timeout
	#vibrate(20)

func down_screw(total_time):
	vibrate(30)
	await get_tree().create_timer(total_time-0.06).timeout
	vibrate(50)

func up_screw(total_time):
	vibrate(50)
	await get_tree().create_timer(total_time-0.04).timeout
	vibrate(30)

func screw_moved_to_new_hole(total_time):
	vibrate(30)
	await get_tree().create_timer(total_time-0.08).timeout
	vibrate(70)

func wood_impact(impact_time):
	vibrate(impact_time)

func level_complete():
	Input.vibrate_handheld(40)
	await get_tree().create_timer(0.1).timeout
	
	Input.vibrate_handheld(60)
	await get_tree().create_timer(0.1).timeout
	
	Input.vibrate_handheld(80)
	await get_tree().create_timer(0.1).timeout
	
	Input.vibrate_handheld(250)
