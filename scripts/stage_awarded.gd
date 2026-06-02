extends Node2D

func _on_try_now_button_pressed() -> void:
	$"/root/GlobalSounds/afterReceivingSound".play()
	Vibration.vibrate(150)
	Analytics.log_button_pressed("try_now","stageAwardedScreen")
	Globals.LevelType=3
	Globals.levelNum[3]=1
	TransitionLayer.trans(("res://scenes/gameArea.tscn"),$"/root/GameArea")


func _on_continue_button_pressed() -> void:
	$"/root/GlobalSounds/afterReceivingSound".play()
	Vibration.vibrate(150)
	Analytics.log_button_pressed("continue_playing","stageAwardedScreen")
	TransitionLayer.trans(("res://scenes/gameArea.tscn"),$"/root/GameArea")
