extends Node2D

func _ready() -> void:
	Globals.updateCoinNum()
	Globals.tintWithTheme([$CoinBg])

func _on_button_pressed() -> void:
	if get_node_or_null("/root/beforeGame")!=null :
		if !$"/root/beforeGame/settings".visible and !$"/root/beforeGame/dailyRewards".visible and !Globals.homeTutorial:
			Analytics.log_button_pressed("coin_container","main_screen")
			Vibration.vibrate_short()
			$"/root/GlobalSounds/buttonClick".play()
			Globals.distStore=0
			TransitionLayer.trans(("res://scenes/store.tscn"),$"/root/beforeGame")
	elif get_node_or_null("/root/selectFont")!=null:
		if !$"/root/selectFont/unlockScreen".visible:
			Analytics.log_button_pressed("coin_container","theme_screen")
			Vibration.vibrate_short()
			$"/root/GlobalSounds/buttonClick".play()
			Globals.distStore=0
			TransitionLayer.trans(("res://scenes/store.tscn"),$"/root/selectFont")
	elif get_node_or_null("/root/selectLevel")!=null:
		if !$"/root/selectLevel/unlockScreen".visible:
			Analytics.log_button_pressed("coin_container","stage_screen")
			Vibration.vibrate_short()
			$"/root/GlobalSounds/buttonClick".play()
			Globals.distStore=0
			TransitionLayer.trans(("res://scenes/store.tscn"),!$"/root/selectLevel")
			
