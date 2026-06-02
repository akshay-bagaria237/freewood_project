extends CanvasLayer
var prevLevel
var prevType
var finalScene
var finalLoadedScene
var canShowAd
var canShowReminder
var newTweenAfterKill
var protectedTweens
var transitioning=false
func _ready() -> void:
	prevLevel=Globals.levelNum[Globals.LevelType]
	prevType=Globals.LevelType
	protectedTweens=[AdManager.adsTween]

func trans(scene,prevSceneNode):
	if !can_change_scene:
		return
	finalScene=scene
	canShowAd=false
	canShowReminder=false
	if scene==("res://scenes/gameArea.tscn"):
		if prevType==Globals.LevelType and prevLevel+1 == Globals.levelNum[Globals.LevelType]:
			canShowAd=true
			if prevLevel%5!=0 and prevLevel%5!=4:
				canShowReminder=true
		if prevType==Globals.LevelType and (Time.get_unix_time_from_system()-AdManager.timeOfPrevAd)>150:
			canShowAd=true
	elif scene==("res://scenes/beforeGame.tscn"):
		canShowAd=true
	elif scene==("res://scenes/store.tscn"):
		canShowAd=true
	var time=Time.get_unix_time_from_system()
	var hours_left=floori((6*60*60 - time + Globals.prevChestTime)/3600.0)
	#var minutes_left=floori((6*60*60 - time + Globals.prevChestTime)/60.0)-hours_left*60
	if ((sessionData.adNumInSession>=4 or time-sessionData.sessionStartTime>600) and (hours_left>0) \
	and !sessionData.leaveReminderShown and canShowReminder and get_node_or_null("/root/GameArea") !=null \
	and Globals.levelNum[0]>8 and $"/root/GameArea/winLose".visible) :
		canShowAd=false
		show_reminder()
		return
	
	print(canShowAd)
	print(scene)
	print("canShowAd")
	if prevSceneNode==get_node_or_null("/root/GameArea"):
		prevType=Globals.LevelType
		prevLevel=Globals.levelNum[Globals.LevelType]
	#AdManager.hide_banner()
	var screwSound = get_node_or_null("/root/GlobalSounds/screwSound")
	if is_instance_valid(screwSound):
		screwSound.stop()
	$ColorRect.visible=true
	$ColorRect.mouse_filter=Control.MOUSE_FILTER_STOP
	$ColorRect.modulate.a=0
	var tween = create_tween()
	protectedTweens.append(tween)
	tween.set_trans(Tween.TRANS_SINE)
	
	tween.set_parallel(true)
	tween.tween_property($ColorRect,"modulate:a",1,0.25).set_ease(Tween.EASE_IN)
	#%AnimationPlayer.play("fadeToBlack")
	print("black")
	#await %AnimationPlayer.animation_finished
	if scene:
		finalLoadedScene=load(scene)
	_change_sounds()
	print("sounds_cleared")
	tween.tween_callback(_done_when_black).set_delay(0.25)
	print("_done when black completed")
	
func _done_when_black():
	var time=Time.get_unix_time_from_system()
	if (time-AdManager.timeOfPrevAd)>90 and canShowAd and !Globals.noAds and (Globals.LevelType!=0 or (Globals.levelNum[0]>6)):
		if AdManager.interstitial_closed.is_connected(_on_interstitial_closed):
			AdManager.interstitial_closed.disconnect(_on_interstitial_closed)
		print("in if")
		AdManager.interstitial_closed.connect(_on_interstitial_closed,CONNECT_ONE_SHOT)
		if AdManager._interstitial_ad:
			print("in if after signal")
			AdManager.show_interstitial()
			print("in if shown signal")
			AdManager.timeOfPrevAd=time
			
			# --- FAILSAFE START ---
			# If 5 seconds pass and the ad hasn't closed/signaled, force it.
			var failsafe = get_tree().create_timer(4.0)
			failsafe.timeout.connect(func():
				if transitioning == false and !get_tree().paused: # Check if we are still stuck on black
					print("Failsafe: Ad signal never received. Forcing scene change.")
					_on_interstitial_closed()
			)
			# --- FAILSAFE END ---
		else:
			
			if AdManager.is_device_connected():
				Analytics.log_ad_load_fail_interstitial("betweenScenes", "AdMob", "no_fill")
			else:
				Analytics.log_ad_load_fail_interstitial("betweenScenes", "AdMob", "no_internet")
			
			call_deferred("_safe_change_scene")
			
			AdManager._load_interstitial()
	else:
		print("in else")
		call_deferred("_safe_change_scene")
		print("safe change scene called")

func _on_interstitial_closed():
	#AdManager._load_interstitial()
	print("interstitial closed")
	call_deferred("_safe_change_scene")
	print(" interstital scene called")

func _safe_change_scene():
	print("safe_change_scene enter")
	if transitioning:
		return
	print("sfae change scene after if tr")
	transitioning=true
	if finalScene and finalLoadedScene:
		print("in if in safe change scene")
		for tween in get_tree().get_processed_tweens():
			if tween not in protectedTweens:
				tween.kill()
		print("before scene loaded")
		get_tree().change_scene_to_packed(finalLoadedScene)
		print("scene loaded")
	var timeToChange=0.35
	if finalScene==("res://scenes/gameArea.tscn"):
		timeToChange=0.6
	var tween=create_tween()
	protectedTweens.append(tween)
	tween.tween_property($ColorRect,"modulate:a",0,timeToChange).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		$ColorRect.visible=false
		$ColorRect.mouse_filter=Control.MOUSE_FILTER_IGNORE
		Globals.updateCoinNum()
		protectedTweens=[AdManager.adsTween]
		transitioning=false
	).set_delay(timeToChange)
	print("safe change sceen done")
	
var can_change_scene := true

func show_reminder():
	var sessionTimeOver=Time.get_unix_time_from_system()-sessionData.sessionStartTime
	sessionData.leaveReminderShown=true
	Analytics.log_reminder_shown(sessionData.adNumInSession,sessionTimeOver)
	$"/root/GameArea/reminder/continuePlaying".modulate.a=0
	$"/root/GameArea/reminder/comeBackLater".modulate.a=0
	
	var tween=$"/root/GameArea".create_tween()
	protectedTweens.append(tween)
	tween.set_parallel(true)
	tween.tween_property($"/root/GameArea/winLose","modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	tween.tween_callback(func():
		$"/root/GameArea/winLose".visible=false
		$"/root/GameArea/winLose".modulate.a=1
		$"/root/GameArea/background".modulate=Color(0.8,0.8,0.8,1)
		$"/root/GameArea/reminder".scale=Vector2(0.5,0.5)
		$"/root/GameArea/reminder".modulate.a=0
		$"/root/GameArea/reminder".visible=true
	).set_delay(0.2)
	
	tween.tween_callback(func():
		Vibration.vibrate(50)
	).set_delay(0.2)
	
	tween.tween_property($"/root/GameArea/reminder","modulate:a",1,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).set_delay(0.25)
	tween.tween_property($"/root/GameArea/reminder","scale",Vector2(1,1),0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.25)
	tween.tween_property($"/root/GameArea/reminder/continuePlaying","modulate:a",1,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	tween.tween_property($"/root/GameArea/reminder/comeBackLater","modulate:a",1,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.75)
	

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		call_deferred("on_focus_in")

func on_focus_in():
	can_change_scene = false
	await get_tree().process_frame
	await get_tree().create_timer(0.1).timeout
	can_change_scene = true

func _change_sounds():
	var bg_music=$"/root/GlobalSounds/backgroundMusic"
	var game_music=$"/root/GlobalSounds/gameBGmusic"
	var bg_music_volume=bg_music.volume_db
	var game_music_volume=game_music.volume_db
	var tween=$soundTween.create_tween()
	protectedTweens.append(tween)
	tween.set_parallel(true)
	if finalScene!=("res://scenes/gameArea.tscn"):
		if !bg_music.playing:
			bg_music.play()
			if Globals.music:
				bg_music.volume_db=-40
				tween.tween_property(game_music, "volume_db", -40, 0.2)
				tween.tween_property(bg_music, "volume_db", bg_music_volume, 0.25).set_delay(0.1)
			tween.tween_callback(func():
				game_music.stop()
				game_music.volume_db=game_music_volume
				bg_music.volume_db=bg_music_volume
			).set_delay(0.4)
	else:
		if bg_music.playing:
			game_music.play()
			if Globals.music:
				game_music.volume_db=-40
				tween.tween_property(bg_music, "volume_db", -40, 0.2)
				tween.tween_property(game_music, "volume_db", game_music_volume, 0.25).set_delay(0.1)
			tween.tween_callback(func():
				bg_music.stop()
				game_music.volume_db=game_music_volume
				bg_music.volume_db=bg_music_volume
			).set_delay(0.4)
