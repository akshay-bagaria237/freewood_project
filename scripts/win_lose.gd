extends Sprite2D
@export var multTemp:int=1
var level:int=0
var num=0
var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")
var unlockStagesTexture=preload("res://photos/screens/unlockStages.png")
var unlockThemesTexture=preload("res://photos/screens/unlockThemes.png")

func _on_home_pressed() -> void:
	TransitionLayer.tran(("res://scenes/beforeGame.tscn"),$"/root/GameArea")
	Analytics.log_button_pressed("home","win_lose_screen")
		

func _ready() -> void:
	level=Globals.levelNum[Globals.LevelType]
	level=int(level)
	print("level in winlose"+str(level))
	AdManager.purple_coin_rewarded.connect(_on_purple_coin_rewarded)
	AdManager.gold_coin_rewarded.connect(_on_gold_coin_rewarded)
	var nodes=[$CanvasLayer]
	Globals.tintWithTheme(nodes)
	#if level%5==1:
		#$forWin/extraButton.visible=true
		#$forWin/extraButton.texture_normal=unlockStagesTexture
		#$forWin/extraButton/Label.text="MODE"
	#elif level%5==3:
		#$forWin/extraButton.visible=true
		#$forWin/extraButton.texture_normal=unlockThemesTexture
		#$forWin/extraButton/Label.text="THEME"
		
	
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	var get_intensity=self.material.get("shader_parameter/intensity")
	if $forLose.visible and get_intensity!=0:
		self.material.set("shader_parameter/intensity",0)
	elif !$forLose.visible and get_intensity!=0.4:
		self.material.set("shader_parameter/intensity",0.4)
		
func _on_see_ad_pressed() -> void:
	print("in see_Ad")
	if (num<=1):
		print("num less than one")
		if(level%5==0 and (level>=10  or Globals.LevelType!=0 )):
			print("see_purple")
			AdManager.show_rewarded("purple_coin_rewards")
		else:
			print("see_gold")
			AdManager.show_rewarded("gold_coin_rewards")
	if num==2:
		toExit()

func _on_purple_coin_rewarded():
	num+=1
	multTemp*=2
	$"forWin/coin/Label".text="x"+str(Globals.levelCoinNum*Globals.coinMul*multTemp)
	@warning_ignore("integer_division")
	Globals.coinNum[0]+=Globals.levelCoinNum*Globals.coinMul*multTemp/2
	@warning_ignore("integer_division")
	Analytics.log_coins("purple_coin","twice_rewards","source",Globals.levelCoinNum*Globals.coinMul*multTemp/2)
	var coinParent=$"forWin/coinsGenerator"
	Globals.coinFlyAnim(purpleCoinTexture,Vector2(180,680),coinParent,20,$"forWin/coinContainer")
	if num==2:
		$"forWin/2xRewards/button/AdLogo".visible=false
		$"forWin/2xRewards/button/home".visible=true

func _on_gold_coin_rewarded():
	num+=1
	multTemp*=2
	$"forWin/coin/Label".text="x"+str(Globals.levelCoinNum*Globals.coinMul*multTemp)
	@warning_ignore("integer_division")
	Analytics.log_coins("gold_coin","twice_rewards`","source",Globals.levelCoinNum*Globals.coinMul*multTemp/2)
	@warning_ignore("integer_division")
	Globals.coinNum[1]+=Globals.levelCoinNum*Globals.coinMul*multTemp/2
	var coinParent=$"forWin/coinsGenerator"
	Globals.coinFlyAnim(goldCoinTexture,Vector2(180,680),coinParent,20,$"forWin/coinContainer")
	if num==2:
		$"forWin/2xRewards/button/AdLogo".visible=false
		$"forWin/2xRewards/button/home".visible=true

func _on_exit_pressed() -> void:
	Vibration.vibrate_short()
	$"/root/GlobalSounds/bubbleClick".play()
	Analytics.log_button_pressed("exit","win_lose_screen")
	toExit()
	
func toExit():
	if(level%5==0 and Globals.levelNum[0]>5):
		_on_show_reward()
	elif Globals.LevelType==0 and level==12 :
		_on_stage_or_theme_rewarded()
	else:
		TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/GameArea")
		




func _on_retry_pressed() -> void:
	Analytics.log_button_pressed("retry","loose_screen")
	TransitionLayer.trans(("res://scenes/gameArea.tscn"),$"/root/GameArea")
	

func _on_next_pressed() -> void:
	if(level%5==0 and Globals.levelNum[0]>5):
		_on_show_reward()
	elif Globals.LevelType==0 and level==12 :
		_on_stage_or_theme_rewarded()
	else:
		Analytics.log_button_pressed("next","win_screen")
		TransitionLayer.trans(("res://scenes/gameArea.tscn"),$"/root/GameArea")
		


func _on_show_reward():
	var prevAlpha=1
	var rewardsAlpha=1
	var twiceRewardAlpha=1
	var nextAlpha=1
	#var twiceRewardScale=$"../rewards/buttonContainer/2xRewards".scale
	#var nextScale=$"../rewards/buttonContainer/next".scale
	$"../rewards/buttonContainer/2xRewards".modulate.a=0
	$"../rewards/buttonContainer/next".modulate.a=0
	#$"../rewards/buttonContainer/2xRewards".scale=Vector2(0.95,0.95)
	#$"../rewards/buttonContainer/next".scale=Vector2(0.95,0.95)
	var tween=$"..".create_tween()
	tween.set_parallel(true)
	tween.tween_property(self,"modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		visible=false
		self.modulate.a=prevAlpha
		$"../background".modulate=Color(0.8,0.8,0.8,1)
		$"../rewards".scale=Vector2(0.5,0.5)
		$"../rewards".modulate.a=0
		$"../rewards".visible=true
	).set_delay(0.2)
	
	tween.tween_callback(func():
		$"/root/GlobalSounds/afterReceivingSound".play()
		Vibration.vibrate(150)
		Globals.emitParticles(Vector2(180,720),500,1200,1.5,0.4,1,80,true)
	).set_delay(0.2)
	tween.tween_callback(func():
		idle_anim($"../rewards",0.006,0.04,4)
		idle_anim($"../rewards/Node2D/tool",0,0.08,4)
	).set_delay(1)
	tween.tween_property($"../rewards","modulate:a",rewardsAlpha,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).set_delay(0.25)
	tween.tween_property($"../rewards","scale",Vector2(1,1),0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.25)
	tween.tween_property($"../rewards/buttonContainer/2xRewards","modulate:a",twiceRewardAlpha,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	#tween.tween_property($"../rewards/buttonContainer/2xRewards", "scale", twiceRewardScale, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.8)
	tween.tween_property($"../rewards/buttonContainer/next","modulate:a",nextAlpha,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.9)
	#tween.tween_property($"../rewards/buttonContainer/next", "scale", nextScale, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(1.2)
	#print(tween.TRANS_CUBIC)
	#$"/root/GlobalSounds/lostSound".play()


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


func _on_extra_button_pressed() -> void:
	var button=$forWin/extraButton/Label.text
	if button=="Daily\nRewards":
		Analytics.log_button_pressed("extra_button_daily_rewards","win_screen")
		TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/GameArea")
	elif button=="Chest":
		Analytics.log_button_pressed("extra_button_free_chest","win_screen")
		TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/GameArea")
	elif button=="Mode":
		Analytics.log_button_pressed("extra_button_stage","win_screen")
		TransitionLayer.trans(("res://scenes/selectLevel.tscn"),$"/root/GameArea")
	elif button=="Theme":
		Analytics.log_button_pressed("extra_button_theme","win_screen")
		TransitionLayer.trans(("res://scenes/selectFont.tscn"),$"/root/GameArea")


func _on_stage_or_theme_rewarded():
	var prevAlpha=1
	var stageAwardedAlpha=1
	var claimAlpha=1
	var tween=$"..".create_tween()
	tween.set_parallel(true)
	tween.tween_property(self,"modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		visible=false
		self.modulate.a=prevAlpha
		$"../background".modulate=Color(0.7,0.7,0.7,1)
		$"../stageAwarded".scale=Vector2(0.5,0.5)
		$"../stageAwarded".modulate.a=0
		$"../stageAwarded".visible=true
	).set_delay(0.2)
	
	tween.tween_callback(func():
		$"/root/GlobalSounds/afterReceivingSound".play()
		Vibration.vibrate(150)
		Globals.emitParticles(Vector2(180,720),500,1200,1.5,0.4,1,120,true)
	).set_delay(0.2)
	
	tween.tween_property($"../stageAwarded","modulate:a",stageAwardedAlpha,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).set_delay(0.25)
	tween.tween_property($"../stageAwarded","scale",Vector2(0.9,0.9),0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.25)
	tween.tween_property($"../stageAwarded/tryNow","modulate:a",claimAlpha,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	tween.tween_property($"../stageAwarded/continue","modulate:a",claimAlpha,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.7)
