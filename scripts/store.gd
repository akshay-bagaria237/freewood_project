extends Control
var swipe=false;
var prevPos=Vector2();
@export var direction = Vector2(0,0);
var slideSpeed=40;
@export var slide=false
var fontScene=("res://scenes/selectFont.tscn")
var beforeScene=("res://scenes/beforeGame.tscn")
var levelScene=("res://scenes/selectLevel.tscn")

var minPos=-1510

var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")

func _on_gui_input(del):
	if Input.is_action_pressed("left") and !$settings.visible:
		if(swipe):
			direction =(get_global_mouse_position()-prevPos) ;
			$HBoxContainers.position.y+= direction.y*del*slideSpeed;
		swipe=true
		prevPos=get_global_mouse_position();
		
	if Input.is_action_just_released("left") and swipe :
		swipe=false
		slide=true

func toneGlow():
	var colorRects=[$tone,$vignette,$glow]
	
	var tone=$tone
	tone.color = Color(1.0, 0.93, 0.84, 0.18) # warm caramel tone
	var toneAlpha=tone.color.a
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	
	var viewport_size = get_viewport_rect().size
	
	for colorRect in colorRects:
		colorRect.size = viewport_size
		colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
	
	var t = tone.create_tween().set_loops()
	t.tween_property(tone, "color:a", toneAlpha+0.03, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(tone, "color:a", toneAlpha-0.03, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	
func _ready() -> void:
	toneGlow()
	Globals.chooseBG($background)
	Globals.background_drift($background)
	Globals.stage_lock()
	$HBoxContainers/tools/toolArea/toolName.text = "TIMER"
	$HBoxContainers/tools/toolArea2/toolName.text="UNSCREW"
	Globals.updateCoinNum()
	direction= Vector2(0,-2*sqrt(Globals.distStore))
	if Globals.distStore!=0:
		slide=true
		Globals.distStore=0
	@warning_ignore("unused_variable")
	var nodes =[$HBoxContainers/VBoxContainer,$HBoxContainers/HBoxContainer4,$HBoxContainers/HBoxContainer5]
	minPos=320
	if IapManager.has_unread_success:
		IapManager.has_unread_success=false
		IapManager.show_iap_success_panel($iap_success,IapManager.sku_selected)
	if Globals.noAds:
		$HBoxContainers/Control.visible=false
		$HBoxContainers.position.y=320
	if Globals.noTimer:
		$HBoxContainers/HBoxContainer5/VBox2/TextureRect.modulate=Color(0.6,0.6,0.6,1)
	if Globals.coinMul>=2:
		$HBoxContainers/HBoxContainer5/VBox3/TextureRect2.modulate=Color(0.6,0.6,0.6,1)
	
	Globals.tintWithTheme([$HBoxContainers,$storeBelowNode,$StoreTop/settingsIcon])
	
	#IapManager.no_ads_purchased.connect(_on_no_ads_purchased)
	#IapManager.gold_coins_1000_purchased.connect(_on_gold_coins_1000_purchased)
	#IapManager.gold_coins_2000_purchased.connect(_on_gold_coins_2000_purchased)
	#IapManager.gold_coins_4000_purchased.connect(_on_gold_coins_4000_purchased)
	#IapManager.gold_coins_8000_purchased.connect(_on_gold_coins_8000_purchased)
	#IapManager.purple_coins_100_purchased.connect(_on_purple_coins_100_purchased)
	#IapManager.purple_coins_250_purchased.connect(_on_purple_coins_250_purchased)
	#IapManager.purple_coins_500_purchased.connect(_on_purple_coins_500_purchased)
	#IapManager.purple_coins_1000_purchased.connect(_on_purple_coins_1000_purchased)
	#IapManager.no_timer_purchased.connect(_on_no_timer_purchased)
	#IapManager.double_coins_purchased.connect(_on_double_coins_purchased)
	
	UrgentBadge.storeBadgeShownTime=Time.get_unix_time_from_system()
	UrgentBadge.save_player_data()
	$HBoxContainers/Control.modulate=Color(1.01,1.01,1.01,1)
	idle_anim($HBoxContainers/Control,0.015,0.04,2)

func idle_anim(node,scaleDiff,modulateDiff,time):
	var tween =node.create_tween()
	tween.set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node,"scale",node.scale*(1-scaleDiff),time/2)
	var mod=node.modulate*(Color(1,1,1,1)-Color(modulateDiff,modulateDiff,modulateDiff,0))
	tween.tween_property(node,"modulate",mod,time/2)
	tween.tween_callback(func():
		await get_tree().create_timer(time/12).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
	)
	tween.tween_property(node,"scale",node.scale*(1+scaleDiff),time/2).set_delay(time/2)
	mod=node.modulate*(Color(1,1,1,1)+Color(modulateDiff,modulateDiff,modulateDiff,0))
	tween.tween_property(node,"modulate",mod,time/2).set_delay(time/2)
	tween.tween_callback(func():
		await get_tree().create_timer(time/12).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
	)
	
func slide_after(del):
	var absy=abs(direction.y)
	var delSpeed=del*slideSpeed
	direction.y-=sign(direction.y)*delSpeed*2
	if(direction.y>100):
		direction.y=100
	elif(direction.y<-100):
		direction.y=-100
	$HBoxContainers.position.y+= direction.y*delSpeed;
	if(absy<delSpeed):
		direction.y=0
	'''	var dist=int($HBoxContainers.position.y+1300)%325
		direction.y=-1*dist
		if(direction.y<-162):
			direction.y+=325
		if(abs(direction.y)<5):
			direction.y=0
		else:
			direction.y=sign(direction.y)*sqrt(abs(direction.y)*2)'''
	if($HBoxContainers.position.y>450):
		var dist=$HBoxContainers.position.y-450
		direction.y=-1*sqrt(dist*2)
		
	if($HBoxContainers.position.y<minPos):
		#Analytics.log_scroll("store")
		var dist=minPos-$HBoxContainers.position.y
		direction.y=sqrt(dist*2)
		
var plusMinus=0
func _process(delta):
	_on_gui_input(delta)
	if(slide):
		slide_after(delta)
	if plusMinus:
		if $HBoxContainers/tools/toolArea/brownCircle.is_pressed() and timerNum>1:
			timerNum-=1
			$HBoxContainers/tools/toolArea/design/coin/Label.text = str(timerNum*10)
			$HBoxContainers/tools/toolArea/Label2.text = "x"+str(timerNum)
		elif $HBoxContainers/tools/toolArea/brownCircle2.is_pressed():
			timerNum+=1
			$HBoxContainers/tools/toolArea/design/coin/Label.text = str(timerNum*10)
			$HBoxContainers/tools/toolArea/Label2.text = "x"+str(timerNum)
		elif $HBoxContainers/tools/toolArea2/brownCircle.is_pressed() and unscrewNum>1:
			unscrewNum-=1
			$HBoxContainers/tools/toolArea2/design/coin/Label.text = str(unscrewNum*20)
			$HBoxContainers/tools/toolArea2/Label2.text = "x"+str(unscrewNum)
		elif $HBoxContainers/tools/toolArea2/brownCircle2.is_pressed():
			unscrewNum+=1
			$HBoxContainers/tools/toolArea2/design/coin/Label.text = str(unscrewNum*20)
			$HBoxContainers/tools/toolArea2/Label2.text = "x"+str(unscrewNum)
		elif $HBoxContainers/tools/toolArea3/brownCircle.is_pressed() and undoNum>1:
			undoNum-=1
			$HBoxContainers/tools/toolArea3/design/coin/Label.text = str(undoNum*5)
			$HBoxContainers/tools/toolArea3/Label2.text = "x"+str(undoNum)
		elif $HBoxContainers/tools/toolArea3/brownCircle2.is_pressed():
			undoNum+=1
			$HBoxContainers/tools/toolArea3/design/coin/Label.text = str(undoNum*5)
			$HBoxContainers/tools/toolArea3/Label2.text = "x"+str(undoNum)
		else:
			plusMinus=0


func _on_settings_icon_pressed() -> void:
	$settings.visible=true
	Globals._panel_open_anim($settings/Node2D)
	Vibration.vibrate_short()
	$"/root/GlobalSounds/buttonClick".play()


func _on_font_pressed() -> void:
	TransitionLayer.trans(fontScene,self)
	

func _on_home_pressed() -> void:
	TransitionLayer.trans(beforeScene,self)
	

func _on_level_pressed() -> void:
	if Globals.levelNum[0]>=20:
		TransitionLayer.trans(levelScene,self)


func _on_stage_locked_pressed() -> void:
	Globals.deniedAnim($storeBelowNode/buttonHBox/stageLocked)

	
var timerNum:int=1
var unscrewNum:int=1
var undoNum:int=1

func tweenTimer():
	await create_tween().tween_interval(0.5).finished
	plusMinus=1
func _on_less_timer_pressed() -> void:
	if timerNum>1:
		timerNum-=1
	$HBoxContainers/tools/toolArea/design/coin/Label.text = str(timerNum*10)
	$HBoxContainers/tools/toolArea/Label2.text = "x"+str(timerNum)
	tweenTimer()
	
func _on_more_timer_pressed() -> void:
	timerNum+=1
	$HBoxContainers/tools/toolArea/design/coin/Label.text = str(timerNum*10)
	$HBoxContainers/tools/toolArea/Label2.text = "x"+str(timerNum)
	tweenTimer()
	
func _on_less_unscrew_pressed() -> void:
	if unscrewNum>1:
		unscrewNum-=1
	$HBoxContainers/tools/toolArea2/design/coin/Label.text = str(unscrewNum*20)
	$HBoxContainers/tools/toolArea2/Label2.text = "x"+str(unscrewNum)
	tweenTimer()

func _on_more_unscrew_pressed() -> void:
	unscrewNum+=1
	$HBoxContainers/tools/toolArea2/design/coin/Label.text = str(unscrewNum*20)
	$HBoxContainers/tools/toolArea2/Label2.text = "x"+str(unscrewNum)
	tweenTimer()

func _on_less_undo_pressed() -> void:
	if undoNum>1:
		undoNum-=1
	$HBoxContainers/tools/toolArea3/design/coin/Label.text = str(undoNum*5)
	$HBoxContainers/tools/toolArea3/Label2.text = "x"+str(undoNum)
	tweenTimer()

func _on_more_undo_pressed() -> void:
	undoNum+=1
	$HBoxContainers/tools/toolArea3/design/coin/Label.text = str(undoNum*5)
	$HBoxContainers/tools/toolArea3/Label2.text = "x"+str(undoNum)
	tweenTimer()

func add_coin(coinNum,coinType):
	Globals.coinNum[coinType]+=coinNum

func _on_buy_undo_pressed() -> void:
	$"/root/GlobalSounds/buttonClick".play()
	if (Globals.coinNum[0]<5*undoNum):
		Globals.deniedAnim($HBoxContainers/tools/toolArea3/design)
	else:
		Globals.toolNum[2]+=undoNum
		Globals.coinNum[0]-=5*undoNum
		Analytics.log_coins("purple_coins","undo_bought_in_store","sink",5*undoNum)
		Analytics.log_tools("undo","in_store","source",undoNum)
		Globals.updateToolNum()
		Globals.updateCoinNum()
		Globals.tool_added_anim(undoNum,$HBoxContainers/tools/toolArea3,Vector2(0,64),Vector2(0,-64))
	
func _on_buy_unscrew_pressed() -> void:
	$"/root/GlobalSounds/buttonClick".play()
	if (Globals.coinNum[0]<20*unscrewNum):
		Globals.deniedAnim($HBoxContainers/tools/toolArea2/design)
	else:
		Globals.toolNum[1]+=unscrewNum
		Globals.coinNum[0]-=20*unscrewNum
		Analytics.log_coins("purple_coins","unscrew_bought_in_store","sink",20*unscrewNum)
		Analytics.log_tools("unscrew","in_store","source",unscrewNum)
		Globals.updateToolNum()
		Globals.updateCoinNum()
		Globals.tool_added_anim(undoNum,$HBoxContainers/tools/toolArea2,Vector2(0,64),Vector2(0,-64))

func _on_buy_timer_pressed() -> void:
	$"/root/GlobalSounds/buttonClick".play()
	if (Globals.coinNum[0]<10*timerNum):
		Globals.deniedAnim($HBoxContainers/tools/toolArea/design)
	else:
		Globals.toolNum[0]+=timerNum
		Globals.coinNum[0]-=10*timerNum
		Analytics.log_coins("purple_coins","timer_bought_in_store","sink",10*timerNum)
		Analytics.log_tools("timer","in_store","source",timerNum)
		Globals.updateToolNum()
		Globals.updateCoinNum()
		Globals.tool_added_anim(undoNum,$HBoxContainers/tools/toolArea,Vector2(0,64),Vector2(0,-64))

func _on_no_ads_buy_pressed() -> void:
	if !Globals.noAds:
		print("no_ads_pressed")
		IapManager.buy_product(IapManager.no_ads_id)
		disable_button($HBoxContainers/Control/design)
	else:
		Globals.deniedAnim($HBoxContainers/Control/design)
		

#func _on_no_ads_purchased() -> void:
	#Globals.noAds=true

func _on_100_purple_coin_pressed() -> void:
	IapManager.buy_product(IapManager.purple_coins_100_id)
	disable_button($HBoxContainers/HBoxContainer/VBox2/TextureRect/design)

#func _on_purple_coins_100_purchased() -> void:
	#add_coin(100,0)

func _on_250_purple_coin_pressed() -> void:
	IapManager.buy_product(IapManager.purple_coins_250_id)
	disable_button($HBoxContainers/HBoxContainer/VBox2/TextureRect2/design)

#func _on_purple_coins_250_purchased() -> void:
	#add_coin(250,0)

func _on_500_purple_coin_pressed() -> void:
	IapManager.buy_product(IapManager.purple_coins_500_id)
	disable_button($HBoxContainers/HBoxContainer/VBox2/TextureRect3/design)

#func _on_purple_coins_500_purchased() -> void:
	#add_coin(500,0)
	
func _on_1000_purple_coin_pressed() -> void:
	IapManager.buy_product(IapManager.purple_coins_1000_id)
	disable_button($HBoxContainers/HBoxContainer/VBox2/TextureRect4/design)

#func _on_purple_coins_1000_purchased() -> void:
	#add_coin(1000,0)

func _on_1000_gold_coin_pressed() -> void:
	IapManager.buy_product(IapManager.gold_coins_1000_id)
	disable_button($HBoxContainers/HBoxContainer/VBox3/TextureRect2/design)

#func _on_gold_coins_1000_purchased() -> void:
	#add_coin(1000,1)


func _on_2000_gold_coin_pressed() -> void:
	IapManager.buy_product(IapManager.gold_coins_2000_id)
	disable_button($HBoxContainers/HBoxContainer/VBox3/TextureRect3/design)

#func _on_gold_coins_2000_purchased() -> void:
	#add_coin(2000,1)

func _on_4000_gold_coin_pressed() -> void:
	IapManager.buy_product(IapManager.gold_coins_4000_id)
	disable_button($HBoxContainers/HBoxContainer/VBox3/TextureRect4/design)

#func _on_gold_coins_4000_purchased() -> void:
	#add_coin(4000,1)

func _on_8000_gold_coin_pressed() -> void:
	IapManager.buy_product(IapManager.gold_coins_8000_id)
	disable_button($HBoxContainers/HBoxContainer/VBox3/TextureRect5/design)

#func _on_gold_coins_8000_purchased() -> void:
	#add_coin(8000,1)

func _no_timer_pressed() -> void:
	if !Globals.noTimer:
		IapManager.buy_product(IapManager.no_timer_id)
		disable_button($HBoxContainers/HBoxContainer5/VBox2/TextureRect/design)
	else:
		Globals.deniedAnim($HBoxContainers/HBoxContainer5/VBox2/TextureRect/design)

#func _on_no_timer_purchased() -> void:
	#Globals.noTimer=true

func _double_coin_pressed() -> void:
	if !Globals.coinMul>=2:
		IapManager.buy_product(IapManager.double_coins_id)
		disable_button($HBoxContainers/HBoxContainer5/VBox3/TextureRect2/design)
	else:
		Globals.deniedAnim($HBoxContainers/HBoxContainer5/VBox3/TextureRect2/design)

#func _on_double_coins_purchased() -> void:
	#Globals.coinMul*=2

func disable_button(button):
	button.disabled=true
	await create_tween().tween_interval(30).finished
	button.disabled=false

func _on_iap_success_claim_pressed() -> void:
	var coinsPos=$"/root/store/iap_success/product_image".global_position
	$"/root/GlobalSounds/afterReceivingSound".play()
	match IapManager.sku_selected:
		IapManager.no_ads_id:
			$HBoxContainers/Control.visible=false
			$HBoxContainers.position.y=320
		IapManager.gold_coins_1000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,12,$StoreTop/coins)
		IapManager.gold_coins_2000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,16,$StoreTop/coins)
		IapManager.gold_coins_4000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,20,$StoreTop/coins)
		IapManager.gold_coins_8000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,24,$StoreTop/coins)
		IapManager.purple_coins_100_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,12,$StoreTop/coins)
		IapManager.purple_coins_250_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,16,$StoreTop/coins)
		IapManager.purple_coins_500_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,20,$StoreTop/coins)
		IapManager.purple_coins_1000_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,24,$StoreTop/coins)
		IapManager.no_timer_id:
			$HBoxContainers/HBoxContainer5/VBox2/TextureRect.modulate=Color(0.6,0.6,0.6,1)
		IapManager.double_coins_id:
			$HBoxContainers/HBoxContainer5/VBox3/TextureRect2.modulate=Color(0.6,0.6,0.6,1)
