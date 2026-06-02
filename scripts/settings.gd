extends CanvasLayer
var beforeScene=("res://scenes/beforeGame.tscn")
var gameScene=("res://scenes/gameArea.tscn")

func toneGlow():
	var colorRects=[$Node2D/tone,$Node2D/vignette,$Node2D/glow]
	
	var tone=$Node2D/tone
	tone.color = Color(1.0, 0.9, 0.78, 0.24) # warm caramel tone
	
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	
	var viewport_size = Vector2(360,800)
	
	for colorRect in colorRects:
		colorRect.size = viewport_size
		colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
	
func _ready() -> void:
	toneGlow()
	#var popup = $Node2D/RED3/menuBox.get_popup()
	if get_node_or_null("/root/GameArea")!=null:
		$Node2D/Settings.scale.y=1.45
		$Node2D/Settings.position.y+=35
		$Node2D/forGameArea.visible=true
	if get_node_or_null("/root/beforeGame")!=null:
		$Node2D/Settings.scale.y=1.45
		$Node2D/Settings.position.y+=35
		$Node2D/forMainScreen.visible=true
		$Node2D/forMainScreen/privacyPolicy.text="Privacy\nPolicy"
		$Node2D/forMainScreen/restorePurchases.text="Restore\nPurchase"
		
	$Node2D/exit/Label.text="x"
	Globals.tintWithTheme([$Node2D/ColorRect,$Node2D/Settings,$Node2D/tone])
	$Node2D/RED3/CheckBox2.button_pressed=Globals.vibration_enabled
	$Node2D/RED2/CheckBox2.button_pressed=Globals.music
	$Node2D/RED/CheckBox.button_pressed=Globals.sounds
	

func _on_exit_pressed() -> void:
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	Globals._panel_closed_anim($Node2D)
	await create_tween().tween_interval(Globals.closeTime).finished
	Globals.settingsSelected=false
	if not is_instance_valid(self) or not is_inside_tree():
		return
	visible=false
	

func _on_sound_pressed() -> void:
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	if $Node2D/RED/CheckBox.button_pressed:
		Globals.sounds=true
		Analytics.log_button_with_data_pressed("sounds","settings","on")
	else:
		Globals.sounds=false
		Analytics.log_button_with_data_pressed("sounds","settings","off")


func _on_music_pressed() -> void:
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	if $Node2D/RED2/CheckBox2.button_pressed:
		Globals.music=true
		Analytics.log_button_with_data_pressed("music","settings","on")
	else:
		Globals.music=false
		Analytics.log_button_with_data_pressed("music","settings","off")


func _on_vibration_pressed() -> void:
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	if $Node2D/RED3/CheckBox2.button_pressed:
		Globals.vibration_enabled=true
		Analytics.log_button_with_data_pressed("vibration","settings","on")
	else:
		Globals.vibration_enabled=false
		Analytics.log_button_with_data_pressed("vibration","settings","off")


func _on_home_button_pressed() -> void:
	Globals.screwUp=-1
	Globals.settingsSelected=false
	if Globals.noHoleLeft:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"home_and_no_hole_left",Globals.LevelType,Globals.attempt-1)
	else:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"home_but_hole_left",Globals.LevelType,Globals.attempt-1)
	TransitionLayer.trans(beforeScene,$"/root/GameArea")

func _on_retry_button_pressed() -> void:
	#Globals.levelNum[Globals.LevelType]+=1
	Globals.screwUp=-1
	Globals.settingsSelected=false
	if Globals.noHoleLeft:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"retry_and_no_hole_left",Globals.LevelType,Globals.attempt-1)
	else:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"retry_but_hole_left",Globals.LevelType,Globals.attempt-1)
	TransitionLayer.trans(gameScene,$"/root/GameArea")


func _on_privacy_policy_button_pressed() -> void:
	OS.shell_open("https://sites.google.com/view/freewood-privacy-policy/home")


func _on_restore_purchases_button_pressed() -> void:
	if IapManager.billing_client:
		IapManager.billing_client.query_purchases(BillingClient.ProductType.INAPP)
