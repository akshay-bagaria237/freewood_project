extends CanvasLayer

signal useTimeOut
signal canUseTool(toolNum)
signal useNoHoleTimeOut
var noToolLeftVisible=false
var youLoseTexture=preload("res://photos/screens/youLose.png")
var removeScrewTexture=preload("res://photos/betterToolFolder/removeScrew128.png")
var undoTexture=preload("res://photos/betterToolFolder/undo128.png")
var addTimeTexture=preload("res://photos/betterToolFolder/addTime128.png")
var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")

func toneGlow():
	var colorRects=[$Node2D/tone,$Node2D/vignette,$Node2D/glow]
	
	var tone=$Node2D/tone
	tone.color = Color(1.0, 0.93, 0.84, 0.18) # warm caramel tone
	
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	
	var viewport_size = Vector2(360,800)
	
	for colorRect in colorRects:
		colorRect.size = viewport_size
		colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
	
func _ready() -> void:
	Globals.tintWithTheme([$Node2D/ColorRect,$Node2D/toolArea,$Node2D/tool,$Node2D/tone])
	toneGlow()
	$Node2D/tool.texture=null
	AdManager.ad_undo_in_game_rewarded.connect(_on_ad_undo_in_game_rewarded)
	AdManager.ad_unscrew_in_game_rewarded.connect(_on_ad_unscrew_in_game_rewarded)
	AdManager.ad_addTime_in_game_rewarded.connect(_on_ad_addTime_in_game_rewarded)
	AdManager.ad_addTime_on_timeout_rewarded.connect(_on_ad_addTime_on_timeout_rewarded)
	AdManager.ad_unscrew_on_no_hole_timeout_rewarded.connect(_on_ad_unscrew_on_no_hole_timeout_rewarded)
	# For panel border or title label
	
	
	var tween = create_tween()
	tween.set_loops() # Infinite loop
	tween.tween_property($Node2D/Label, "modulate", Color(1, 0.95, 0.8), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($Node2D/Label, "modulate", Color(1, 1, 1), 0.5)

var wasVisible=false
func _process(_delta)->void:
	#if Globals.toolSelected==-1:
		#$noToolLeft/coin.visible=true
		#$noToolLeft/getCoins.visible=false
	if !wasVisible and visible and !Globals.timeOut and !Globals.noHoleLeftTimeout:
		print("opening")
		print($Node2D.visible)
		print($Node2D.modulate.a)
		print("hi")
		Globals._panel_open_anim($Node2D)
	wasVisible=visible
	if visible:
		$Node2D/exit/Label.text="x"
		#$Node2D/White/Label.text=str(Globals.toolNum[Globals.toolSelected-1])
		if(Globals.toolSelected==1):
			$Node2D/noToolLeft/use_coin/coin/Label.text="20"
		elif(Globals.toolSelected==0):
			$Node2D/noToolLeft/use_coin/coin/Label.text="10"
		elif(Globals.toolSelected==2):
			$Node2D/noToolLeft/use_coin/coin/Label.text="5"
		if(Globals.toolSelected==0):
			$Node2D/tool.texture=addTimeTexture
			$Node2D/Label.text="ADDS TIME (+30s)"
			$Node2D/noToolLeft/use_coin/coin.texture=purpleCoinTexture
		elif(Globals.toolSelected==1):
			$Node2D/tool.texture=removeScrewTexture
			$Node2D/Label.text="REMOVES A SCREW"
			$Node2D/noToolLeft/use_coin/coin.texture=purpleCoinTexture
		elif(Globals.toolSelected==2):
			$Node2D/tool.texture=undoTexture
			$Node2D/Label.text="UNDO LAST MOVE"
			$Node2D/noToolLeft/use_coin/coin.texture=purpleCoinTexture
		
	if !Globals.timeOut and !Globals.noHoleLeftTimeout:
		$Node2D/timeOut.visible=false
		noToolLeftVisible=false
		
	if Globals.noHoleLeftTimeout and !Globals.removeScrewSelected and !visible:
		visible=true
		$Node2D/timeOut.visible=true
		$Node2D/noToolLeft/use_coin/coin/Label.text="20"
		$Node2D/tool.texture=removeScrewTexture
		$Node2D/Label.text="DESTROY A SCREW"
		if !noToolLeftVisible:
			$Node2D/noToolLeft.visible=false
		$Node2D/timeOut/use/Label2.text="USE"
		if Globals.toolNum[1]==0:
			$Node2D/noToolLeft.visible=true
			$Node2D/timeOut.visible=false
		if !wasVisible and visible:
			Vibration.vibrate_short()
			Globals._panel_open_anim($Node2D)
		
	if Globals.timeOut and !Globals.won and !visible:
		var willWin=true
		for wood in $"../woodContainer/scaleWoodContainer".get_children():
			if wood.position.y<700:
				willWin=false
		if !willWin:
			visible=true
			$Node2D/timeOut.visible=true
			$Node2D/noToolLeft/use_coin/coin/Label.text="10"
			$Node2D/tool.texture=addTimeTexture
			$Node2D/Label.text="ADD TIME (+30s)"
			if !noToolLeftVisible:
				$Node2D/noToolLeft.visible=false
			$Node2D/timeOut/use/Label2.text="USE"
			if Globals.toolNum[0]==0:
				$Node2D/noToolLeft.visible=true
				$Node2D/timeOut.visible=false
			if !wasVisible and visible:
				Vibration.vibrate_short()
				Globals._panel_open_anim($Node2D)

func _on_exit_pressed() -> void:
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	if !Globals.timeOut and !Globals.noHoleLeftTimeout:
		Globals._panel_closed_anim($Node2D)
		Analytics.log_button_with_data_pressed("exit","tool_selected_and_no_timeout",Globals.toolSelected)
		Globals.toolSelected=-1
		await create_tween().tween_interval(Globals.closeTime).finished
		if not is_instance_valid(self) or not is_inside_tree():
			return
		visible=false
	elif Globals.timeOut:
		Analytics.log_button_with_data_pressed("exit","tool_selected_and_timeout",Globals.toolSelected)
		Globals.toolSelected=-1
		_on_lose()
	elif Globals.noHoleLeftTimeout:
		Analytics.log_button_with_data_pressed("exit","tool_selected_and_no_hole_timeout",Globals.toolSelected)
		Globals.toolSelected=-1
		_on_lose()
		
func _on_lose():
	if Globals.timeOut:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"time_out",Globals.LevelType,Globals.attempt-1)
	elif Globals.noHoleLeftTimeout:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"no_hole_time_out",Globals.LevelType,Globals.attempt-1)
	var colorRect=$"../winLose/CanvasLayer/ColorRect"
	#var prevColor=colorRect.color
	#colorRect.modulate.a=1
	for wood in $"../woodContainer/scaleWoodContainer".get_children():
		wood.get_node("Sprite2D").material=null
	colorRect.visible=true
	var prevAlpha=1
	var winLoseAlpha=1
	var tween=$"..".create_tween()
	tween.set_parallel(true)
	tween.tween_property(colorRect,"color:a",0.75,0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	for nod in $"..".get_children():
		if nod!=$"../background" and nod!=%AnimationPlayer and nod!=$"../winLose":
			if nod is not CanvasLayer :
				tween.tween_property(nod,"modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	tween.tween_property($Node2D,"modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(colorRect,"color:a",0,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.25)
	tween.tween_callback(func():
		colorRect.visible=false
	).set_delay(0.45)
	tween.tween_callback(func():
		visible=false
		$Node2D.modulate.a=prevAlpha
		Globals.timeOut=false
		Globals.noHoleLeftTimeout=false
		for nod in $"..".get_children():
			if nod!=$"../background" and nod!=%AnimationPlayer and nod!=$"../winLose":
				nod.visible=false
			if nod==$"../background":
				nod.modulate=Color(0.8,0.8,0.8,1)
		$"../winLose".scale=Vector2(0.6,0.6)
		$"../winLose".texture=youLoseTexture
		$"../winLose".modulate.a=0
		$"../winLose".visible=true
		$"../winLose/forWin".visible=false
		$"../winLose/forLose".visible=true
		#$"../winLose".position=Vector2(185,370)
		#$"../winLose/home".position.x=-65
		#$"../winLose/Label2".position.x=-65
		#$"../winLose/next_retry".position.x=-65
		#$"../winLose/Label3".position.x=-65
		Vibration.vibrate_lose()
		$"/root/GlobalSounds/lostSound".play()
	).set_delay(0.3)
	tween.tween_property($"../winLose","modulate:a",winLoseAlpha,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.35)
	tween.tween_property($"../winLose","scale",Vector2(0.9,0.9),0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.35)
	#print(tween.TRANS_CUBIC)
	#$"/root/GlobalSounds/lostSound".play()

func _on_ad_addTime_on_timeout_rewarded():
	Globals.timeOut=false
	print("watch ad")
	visible=false
	Analytics.log_tools("timer","with_ad_on_timeout","source",1)
	Analytics.log_tools("timer","on_timeout","sink",1)
	useTimeOut.emit()
	Globals.toolSelected=-1

func _on_ad_unscrew_on_no_hole_timeout_rewarded():
	Globals.noHoleLeftTimeout=false
	Globals.toolSelected=1
	print("watch ad")
	visible=false
	Analytics.log_tools("unscrew","with_ad_on_no_hole_timeout","source",1)
	Analytics.log_tools("unscrew","on_no_hole_timeout","sink",1)
	useNoHoleTimeOut.emit()
func _on_ad_addTime_in_game_rewarded():
	visible=false
	Analytics.log_tools("timer","with_ad_in_game","source",1)
	Analytics.log_tools("timer","in_game","sink",1)
	canUseTool.emit(0)
func _on_ad_unscrew_in_game_rewarded():
	visible=false
	Globals.toolSelected=1
	Analytics.log_tools("unscrew","with_ad_in_game","source",1)
	Analytics.log_tools("unscrew","in_game","sink",1)
	canUseTool.emit(1)
func _on_ad_undo_in_game_rewarded():
	if !(Globals.data==[]):
		Analytics.log_tools("undo","with_ad_in_game","source",1)
		Analytics.log_tools("undo","in_game","sink",1)
		canUseTool.emit(2)
		visible=false
	

func _on_watch_ad_button_pressed() -> void:
	if Globals.noHoleLeftTimeout:
		AdManager.show_rewarded("ad_unscrew_on_no_hole_timeout")
		Globals.toolSelected=1
	elif Globals.timeOut:
		AdManager.show_rewarded("ad_addTime_on_timeout")
	elif (Globals.data!=[] and Globals.toolSelected==2):
		AdManager.show_rewarded("ad_undo_in_game")
	elif (Globals.toolSelected==1):
		AdManager.show_rewarded("ad_unscrew_in_game")
	elif (Globals.toolSelected==0):
		AdManager.show_rewarded("ad_addTime_in_game")
	else:
		Globals.deniedAnim($Node2D/noToolLeft/watch_Ad)

func _on_use_coin_button_pressed() -> void:
	var used=false
	if Globals.timeOut:
		if Globals.coinNum[0]>=10:
			Globals.coinNum[0]-=10
			useTimeOut.emit()
			Globals.timeOut=false
			visible=false
			Globals.toolSelected=-1
			Analytics.log_coins("purple_coins","for_timer_on_timeout","sink",10)
			Analytics.log_tools("timer","with_coins_on_timeout","source",1)
			Analytics.log_tools("timer","on_timeout","sink",1)
			$"/root/GlobalSounds/afterReceivingSound".play()
			Vibration.vibrate(150)
		else:
			Globals.deniedAnim($Node2D/noToolLeft/use_coin)
			
	elif Globals.noHoleLeftTimeout:
		if Globals.coinNum[0]>=20:
			Globals.coinNum[0]-=20
			useNoHoleTimeOut.emit()
			Globals.noHoleLeftTimeout=false
			visible=false
			Globals.toolSelected=1
			Analytics.log_coins("purple_coins","for_unscrew_on_no_hole_timeout","sink",10)
			Analytics.log_tools("unscrew","with_coins_on_no_hole_timeout","source",1)
			Analytics.log_tools("unscrew","on_no_hole_timeout","sink",1)
			$"/root/GlobalSounds/afterReceivingSound".play()
			Vibration.vibrate(150)
		else:
			Globals.deniedAnim($Node2D/noToolLeft/use_coin)
	
	elif Globals.toolSelected==0:
		if Globals.coinNum[0]>=10:
			Globals.coinNum[0]-=10
			Analytics.log_coins("purple_coins","for_timer_in_game","sink",10)
			Analytics.log_tools("timer","with_coins_in_game","source",1)
			Analytics.log_tools("timer","in_game","sink",1)
			canUseTool.emit(0)
			used=true
			$"/root/GlobalSounds/afterReceivingSound".play()
			Vibration.vibrate(150)
		else:
			Globals.deniedAnim($Node2D/noToolLeft/use_coin)
	elif Globals.toolSelected==1:
		if Globals.coinNum[0]>=20:
			Globals.coinNum[0]-=20
			Analytics.log_coins("purple_coins","for_unscrew_in_game","sink",20)
			Analytics.log_tools("unscrew","with_coins_in_game","source",1)
			Analytics.log_tools("unscrew","in_game","sink",1)
			canUseTool.emit(1)
			Globals.toolSelected=1
			used=true
			$"/root/GlobalSounds/afterReceivingSound".play()
			Vibration.vibrate(150)
		else:
			Globals.deniedAnim($Node2D/noToolLeft/use_coin)
	elif Globals.toolSelected==2:
		if Globals.coinNum[0]>=5 and len(Globals.data)!=0:
			Globals.coinNum[0]-=5
			Analytics.log_coins("purple_coins","for_undo_in_game","sink",5)
			Analytics.log_tools("undo","with_coins_in_game","source",1)
			Analytics.log_tools("undo","in_game","sink",1)
			canUseTool.emit(2)
			used=true
			$"/root/GlobalSounds/afterReceivingSound".play()
			Vibration.vibrate(150)
		else:
			Globals.deniedAnim($Node2D/noToolLeft/use_coin)
	if used:
		visible=false
	#if !used:
		#$noToolLeft/getCoins.visible=true
		#$noToolLeft/coin.visible=false
	Globals.updateCoinNum()


func _on_use_button_pressed() -> void:
	Globals.toolSelected=0
	if Globals.toolNum[0]>0 and Globals.timeOut:
		Analytics.log_button_pressed("use","on_timeout")
		Globals.timeOut=false
		Globals.toolNum[0]-=1
		Globals.updateToolNum()
		visible=false
		Globals.toolSelected=-1
		useTimeOut.emit()
	if Globals.toolNum[1]>0 and Globals.noHoleLeftTimeout:
		Analytics.log_button_pressed("use","on_no_hole_timeout")
		Globals.toolNum[1]-=1
		Globals.updateToolNum()
		visible=false
		Globals.toolSelected=1
		Globals.noHoleLeftTimeout=false
		useNoHoleTimeOut.emit()
	$Node2D/noToolLeft.visible=true
	noToolLeftVisible = true


func _on_quit_button_pressed() -> void:
	if Globals.timeOut:
		Analytics.log_button_pressed("quit","on_timeout")
	elif Globals.noHoleLeftTimeout:
		Analytics.log_button_pressed("quit","on_no_hole_timeout")
	Globals.toolSelected=-1
	Globals.screwUp=-1
	Globals.settingsSelected=false
	#$Node2D/noToolLeft.visible=true
	_on_lose()
