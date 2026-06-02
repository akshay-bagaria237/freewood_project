extends Node2D
var fontScene
var levelScene
var gameScene

var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")

func toneGlow():
	var colorRects=[$tone,$vignette,$glow]
	
	var tone=$tone
	tone.color = Color(1.0, 0.93, 0.84, 0.18) # warm caramel tone
	var toneAlpha=tone.color.a
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	#
	#var glow = $glow
	#glow.color = Color(1.0, 0.88, 0.7, 0.05)
	#
	#var matGlow = CanvasItemMaterial.new()
	#matGlow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	#glow.material = matGlow
	##glow.visible=false
	#
	#var vignette = $vignette
	#vignette.color = Color(0.25, 0.18, 0.12, 0.08)
	#
	#var matVig = CanvasItemMaterial.new()
	#matVig.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	#vignette.material = matVig
	#
	var viewport_size = get_viewport_rect().size
	
	for colorRect in colorRects:
		colorRect.size = viewport_size
		colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
		
	var t = tone.create_tween().set_loops()
	t.tween_property(tone, "color:a", toneAlpha+0.03, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(tone, "color:a", toneAlpha-0.03, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func move_hand_and_spotlight(labelText,spotLightPos,handVisible,spotLightScale=$SpotLight.scale):
	var tween=$SpotLight.create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property($SpotLight,"modulate",Color(1,1,1,0),0.4)
	tween.tween_property($hand,"modulate",Color(1,1,1,0),0.4)
	tween.tween_callback(func():
		$forTutorial/label.text=labelText
		$SpotLight.position=spotLightPos
		$SpotLight.scale=spotLightScale
		$hand.position=spotLightPos
		$forTutorial.visible=true
		$hand.visible=handVisible
		).set_delay(0.4)
	tween.tween_property($SpotLight,"modulate",Color(1,1,1,0.65),0.35).set_ease(Tween.EASE_IN).set_delay(0.4)
	tween.tween_property($hand,"modulate",Color(1,1,1,1),0.35).set_ease(Tween.EASE_IN).set_delay(0.4)

var tutorialNum=0
var chest_pressed=false
var theme_pressed=false
var daily_rewards_pressed=false
var daily_rewards_claim_pressed=false
var daily_rewards_claim_completed=false
var chest_claim_completed=false
func homeTutorial():
	if Globals.homeTutorial :
		if tutorialNum==0:
			$SpotLight.position=$DailyRewardsLogo.global_position+Vector2(32,32)
			$SpotLight.visible=true
			$SpotLight.modulate=Color(1,1,1,0.65)
			$forTutorial/label.text="DAILY REWARDS"
			$hand.position=$SpotLight.position
			$forTutorial.visible=true
			$hand.visible=true
			tutorialNum+=1
			if Globals.collected:
				tutorialNum=2
				daily_rewards_claim_completed=true
				var labelText="FREE CHEST"
				var spotLightPos=$FreeChestLogo.global_position+Vector2(32,32)
				move_hand_and_spotlight(labelText,spotLightPos,true)
			if Globals.chestCollected:
				tutorialNum=3
				chest_claim_completed=true
				var labelText="CHOOSE HOW\nTHE GAME LOOKS"
				var spotLightPos=$buttonHBox/theme.global_position
				move_hand_and_spotlight(labelText,spotLightPos,true)
		if $SpotLight.modulate==Color(1,1,1,0.65):
			#if tutorialNum==1 and daily_rewards_pressed:
				#tutorialNum+=1
				#var labelText="CLAIM REWARDS"
				#var spotLightPos=$dailyRewards/holderNode/claim.global_position
				#move_hand_and_spotlight(labelText,spotLightPos,true)
			if tutorialNum==1 and Globals.collected:
				tutorialNum+=1
				await create_tween().tween_interval(2.0).finished
				if not is_instance_valid(self) or not is_inside_tree():
					return
				daily_rewards_claim_completed=true
				var labelText="FREE CHEST"
				var spotLightPos=$FreeChestLogo.global_position+Vector2(32,32)
				move_hand_and_spotlight(labelText,spotLightPos,true)
				
				if Globals.chestCollected:
					tutorialNum=5
					chest_claim_completed=true
					var labelTextLocal="CHOOSE HOW\nTHE GAME LOOKS"
					var spotLightPosLocal=$buttonHBox/theme.global_position
					move_hand_and_spotlight(labelTextLocal,spotLightPosLocal,true)
				
				Globals._panel_closed_anim($dailyRewards/holderNode)
				await create_tween().tween_interval(Globals.closeTime).finished
				if not is_instance_valid(self) or not is_inside_tree():
					return
				$dailyRewards.visible=false
				#$forTutorial/label2.visible=true
			#elif tutorialNum==3 and chest_pressed and Input.is_action_just_pressed("left") and daily_rewards_claim_completed:
				#tutorialNum+=1
				#var labelText="CLAIM CHEST"
				#var spotLightPos=$chest/claim.global_position 
				#move_hand_and_spotlight(labelText,spotLightPos,true)
			elif tutorialNum==2 and Globals.chestCollected:
				tutorialNum+=1
				await create_tween().tween_interval(2.0).finished
				if not is_instance_valid(self) or not is_inside_tree():
					return
				chest_claim_completed=true
				var labelText="CHOOSE HOW\nTHE GAME LOOKS"
				var spotLightPos=$buttonHBox/theme.global_position
				move_hand_and_spotlight(labelText,spotLightPos,true)
				Globals._panel_closed_anim($chest)
				await create_tween().tween_interval(Globals.closeTime).finished
				if not is_instance_valid(self) or not is_inside_tree():
					return
				$chest.visible=false
			elif tutorialNum==3 and theme_pressed and Input.is_action_just_pressed("left") and chest_claim_completed:
				tutorialNum+=1
				Globals.homeTutorial=false
				create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
				create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
				await create_tween().tween_interval(0.51).finished
				if not is_instance_valid(self) or not is_inside_tree():
					return
				$forTutorial.visible=false
				$SpotLight.visible=false
				$hand.visible=false
				$forTutorial/label2.visible=false

func _process(_delta: float) -> void:
	homeTutorial()

var panel_visible=false

func _ready():
	loadScenes()
	toneGlow()
	Globals.background_drift($background)
	Globals.stage_lock()
	chooseBG($background)
	Globals.updateCoinNum()
	$Label2.text="LEVEL "+str(Globals.levelNum[Globals.LevelType])
	var nodes=[$dustMotes,$tone,$Label2,$settingsIcon,$NoAds,$Store]
	Globals.tintWithTheme(nodes)
	if Globals.levelNum[0]==1:
		TransitionLayer.trans(gameScene,self)
	if IapManager.has_unread_success:
		IapManager.has_unread_success=false
		IapManager.show_iap_success_panel($iap_success,IapManager.sku_selected)
	await create_tween().tween_interval(0.2).finished
	UrgentBadge.show_badge()
	if $DailyRewardsLogo/urgent.visible:
		pulseUrgent($DailyRewardsLogo/urgent)
	elif $Store/urgent.visible:
		pulseUrgent($Store/urgent)
	
func loadScenes():
	fontScene=("res://scenes/selectFont.tscn")
	levelScene=("res://scenes/selectLevel.tscn")
	gameScene=("res://scenes/gameArea.tscn")

func chooseBG(background):
	var bgtex
	var BGno=Globals.font
	if(BGno==0):
		bgtex="forest"
	elif(BGno==1):
		bgtex="autumn"
	elif(BGno==2):
		bgtex="spring"
	elif(BGno==3):
		bgtex="christmas"
	elif(BGno==4):
		bgtex="rain"
	elif(BGno==5):
		bgtex="night"
	elif(BGno==6):
		bgtex="halloween"
	elif(BGno==7):
		bgtex="palace"
	bgtex =load("res://photos/BGwithMascot/"+bgtex+"WithMascot.png")
	background.texture=bgtex
	background.scale=Vector2(360,800)/bgtex.get_size()
	print(bgtex.get_size())
	background.scale=Vector2(1,1)*800/bgtex.get_size().y
	
func pulseUrgent(node):
	var prevScale=node.scale
	var tween = node.create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	var newScale=prevScale*1.1
	tween.tween_property(node,"scale",newScale,0.1).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(node,"scale",prevScale,0.2).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	tween.tween_callback(func():
		pulseUrgent(node)).set_delay(2)

func _on_no_ads_pressed() -> void:
	if !panel_visible and !Globals.homeTutorial:
		Vibration.vibrate_short()
		$"/root/GlobalSounds/buttonClick".play()
		Analytics.log_button_pressed("no_Ads","main_screen")
		Globals.distStore=0
		TransitionLayer.trans(("res://scenes/store.tscn"),self)
	
func _on_store_pressed() -> void:
	if !panel_visible and !Globals.homeTutorial:
		Vibration.vibrate_short()
		$"/root/GlobalSounds/buttonClick".play()
		Analytics.log_button_pressed("store","main_screen")
		Globals.distStore=0
		TransitionLayer.trans(("res://scenes/store.tscn"),self)

func _on_settings_icon_pressed() -> void:
	if !panel_visible and !Globals.homeTutorial:
		Vibration.vibrate_short()
		Analytics.log_button_pressed("settings","main_screen")
		$settings.visible=true
		Globals._panel_open_anim($settings/Node2D)
		$"/root/GlobalSounds/buttonClick".play()


func _on_daily_rewards_logo_pressed() -> void:
	if !panel_visible and (!Globals.homeTutorial or tutorialNum==1):
		if (Globals.LevelType!=0 or Globals.levelNum[0]>5):
			daily_rewards_pressed=true
			$dailyRewards.visible=true
			Globals._panel_open_anim($dailyRewards/holderNode)
			$"/root/GlobalSounds/buttonClick".play()
			Vibration.vibrate_short()
			Analytics.log_button_pressed("daily_rewards","main_screen")
		else:
			Globals.deniedAnim($DailyRewardsLogo)

func _on_free_chest_logo_pressed() -> void:
	if !panel_visible and (!Globals.homeTutorial or daily_rewards_claim_completed):
		if (Globals.LevelType!=0 or Globals.levelNum[0]>5) and !Globals.chestCollected:
			chest_pressed=true
			$chest.visible=true
			Globals._panel_open_anim($chest)
			$"/root/GlobalSounds/buttonClick".play()
			Vibration.vibrate_short()
			Analytics.log_button_pressed("chest","main_screen")
		else:
			Globals.deniedAnim($FreeChestLogo)

func _on_theme_button_pressed() -> void:
	if !panel_visible and (!Globals.homeTutorial or chest_claim_completed):
		Globals.homeTutorial=false
		theme_pressed=true
		Analytics.log_button_pressed("theme","main_screen")
		TransitionLayer.trans(fontScene,self)


func _on_play_button_pressed() -> void:
	if !panel_visible and !Globals.homeTutorial:
		Analytics.log_button_pressed("play","main_screen")
		TransitionLayer.trans(gameScene,self)


func _on_stage_button_pressed() -> void:
	if !panel_visible and !Globals.homeTutorial:
		Analytics.log_button_pressed("stage","main_screen")
		TransitionLayer.trans(levelScene,self)


func _on_stage_locked_button_pressed() -> void:
	Globals.deniedAnim($buttonHBox/stageLocked)
	
		

func _on_iap_success_claim_pressed() -> void:
	var coinsPos=$iap_success/product_image.global_position
	$"/root/GlobalSounds/afterReceivingSound".play()
	match IapManager.sku_selected:
		IapManager.no_ads_id:
			pass
		IapManager.gold_coins_1000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,12,$Node2D)
		IapManager.gold_coins_2000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,16,$Node2D)
		IapManager.gold_coins_4000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,20,$Node2D)
		IapManager.gold_coins_8000_id:
			Globals.coinFlyAnim(goldCoinTexture,coinsPos,$coinsGenerator,24,$Node2D)
		IapManager.purple_coins_100_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,12,$Node2D)
		IapManager.purple_coins_250_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,16,$Node2D)
		IapManager.purple_coins_500_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,20,$Node2D)
		IapManager.purple_coins_1000_id:
			Globals.coinFlyAnim(purpleCoinTexture,coinsPos,$coinsGenerator,24,$Node2D)
		IapManager.no_timer_id:
			pass
		IapManager.double_coins_id:
			pass
