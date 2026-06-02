extends Control
signal useCoinPressed()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$exit/Label.text="x"
	
var wasVisible=false
# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	if !wasVisible and visible:
		$unlockScreen.visible=true
		$moreCoins.visible=false
		Globals._panel_open_anim(self)
	wasVisible=visible
		


func _on_exit_pressed() -> void:
	Globals._panel_closed_anim(self)
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	await create_tween().tween_interval(Globals.closeTime).finished
	if get_node_or_null("/root/selectLevel"):
		Analytics.log_button_pressed("exit","stage_unlock")
	elif get_node_or_null("/root/selectFont"):
		Analytics.log_button_pressed("exit","theme_unlock")
	visible=false

func _on_coin_pressed() -> void:
	print(int($unlockScreen/button/coin/Label.text))
	print(Globals.coinNum[1])
	if int($unlockScreen/button/coin/Label.text)<=Globals.coinNum[1]:
		Globals.coinNum[1]-= int($unlockScreen/button/coin/Label.text)
		if get_node_or_null("/root/selectLevel"):
			Analytics.log_coins("gold_coin","stage_unlock","sink",int($unlockScreen/button/coin/Label.text))
		elif get_node_or_null("/root/selectFont"):
			Analytics.log_coins("gold_coin","theme_unlock","sink",int($unlockScreen/button/coin/Label.text))
		$"/root/GlobalSounds/afterReceivingSound".play()
		Vibration.vibrate(150)
		emit_signal("useCoinPressed")
		visible=false
	else:
		Globals.deniedAnim($unlockScreen/button)
		await create_tween().tween_interval(0.5).finished
		$moreCoins.visible=true
		$unlockScreen.visible=false

func _on_get_more_coins_pressed() -> void:
	if get_node_or_null("/root/selectLevel"):
		TransitionLayer.trans(load("res://scenes/store.tscn"),$"/root/selectLevel")
	elif get_node_or_null("/root/selectFont"):
		TransitionLayer.trans(load("res://scenes/store.tscn"),$"/root/selectFont")
	
