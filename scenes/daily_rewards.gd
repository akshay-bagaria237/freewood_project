extends Node2D

var day:int=0
var last_login_date : String = ""
var collected =false
var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")
var daily_bonus_doubled=false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AdManager.daily_bonus_doubled.connect(_on_daily_bonus_doubled)
	$holderNode/exit/Label.text="x"
	var nodes=[$holderNode/toolArea,$holderNode/NamePanel]
	for node in $holderNode/tilesBox.get_children():
		nodes.append(node)
	Globals.tintWithTheme(nodes)
	if !FileAccess.file_exists("user://daily_rewards.save"):
		save_player_data()
	load_player_data()
	check_daily_reward()
	highlightReward()
	print(collected)
	$holderNode/claim2x.modulate=Color(1.05,1.15,1.15)
	if !collected and (Globals.LevelType!=0 or Globals.levelNum[0]>10):
		visible=true
		Globals._panel_open_anim(self)


func check_daily_reward():
	var today = Time.get_datetime_dict_from_system()
	var today_str = "%d-%02d-%02d" % [today.year, today.month, today.day]
	
	if today_str != last_login_date:
		# Player logged in on a new day → increase day
		day += 1
		if day > 7:
			day = 1	# restart cycle after 7 days
		last_login_date = today_str
		collected=false
		daily_bonus_doubled=false
		save_player_data()

func save_player_data():
	var data = {
		"last_login_date": last_login_date,
		"day": day,
		"collected":collected,
		"daily_bonus_doubled":daily_bonus_doubled
	}
	var file = FileAccess.open("user://daily_rewards.save", FileAccess.WRITE)
	file.store_line(JSON.stringify(data))
	file.close()

func load_player_data():
	if FileAccess.file_exists("user://daily_rewards.save"):
		var file = FileAccess.open("user://daily_rewards.save", FileAccess.READ)
		var data = file.get_as_text()
		file.close()
		var json=JSON.new()
		@warning_ignore("unused_variable")
		var parse_data =json.parse(data)
		var read_data =json.data
		print(read_data)
		last_login_date = read_data["last_login_date"]
		day = read_data["day"]
		collected=read_data["collected"]
		daily_bonus_doubled=read_data["daily_bonus_doubled"]
		Globals.collected=collected


func highlightReward():
	for i in 7:
		$holderNode/tilesBox.get_child(i).modulate=Color(0.73,0.67,0.49)
	$holderNode/tilesBox.get_child(day-1).modulate=Color(1,1,1)
	button_idle_anim($holderNode/tilesBox.get_child(day-1),0.01,2)

func button_idle_anim(node,scaleDiff,time):
	var tween =node.create_tween()
	tween.set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	@warning_ignore("unused_variable")
	var prevPos=node.position
	tween.tween_property(node,"scale",node.scale*(1-scaleDiff),time/2)
	tween.tween_callback(func():
		await get_tree().create_timer(time/12).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
	)
	tween.tween_property(node,"scale",node.scale*(1+scaleDiff),time/2).set_delay(time/2)
	tween.tween_callback(func():
		await get_tree().create_timer(time/12).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
	)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	if !collected and Globals.homeTutorial:
		_on_collected()
	if collected and !$holderNode/claim.text=="CLAIMED":
		$holderNode/claim.text="CLAIMED"
		$"../DailyRewardsLogo/urgent".visible=false
	Globals.collected=collected
		
	
	if daily_bonus_doubled and !$holderNode/claim2x.text=="2xCLAIMED":
		$holderNode/claim2x.text="2xCLAIMED"

func _on_exit_pressed() -> void:
	if !Globals.homeTutorial:
		Vibration.vibrate_short()
		$"/root/GlobalSounds/bubbleClick".play()
		Globals._panel_closed_anim($holderNode)
		await create_tween().tween_interval(Globals.closeTime).finished
		if not is_instance_valid(self) or not is_inside_tree():
			return
		Globals.settingsSelected=false
		visible=false
	
func _on_claim_pressed():
	_on_collected()

func _on_collected() -> void:
	if !collected:
		collected=true
		$"/root/GlobalSounds/afterReceivingSound".play()
		Vibration.vibrate(150)
		Analytics.log_button_with_data_pressed("claim","daily_bonus",day)
		var coinPos=$holderNode/tilesBox.get_child(day-1).global_position
		if day==1:
			Globals.coinNum[1]+=50
			Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,9,$"../Node2D")
		elif day==2:
			Globals.coinNum[1]+=100
			Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,12,$"../Node2D")
		elif day==3:
			Globals.toolNum[2]+=3
			Globals.tool_added_anim(3,$holderNode/tilesBox/RewardTile3,Vector2(0,24),Vector2(0,-24))
		elif day==4:
			Globals.coinNum[1]+=150
			Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,15,$"../Node2D")
		elif day==5:
			Globals.toolNum[0]+=3
			Globals.tool_added_anim(3,$holderNode/tilesBox/RewardTile5,Vector2(0,24),Vector2(0,-24))
		elif day==6:
			Globals.coinNum[1]+=200
			Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,18,$"../Node2D")
		elif day==7:
			Globals.toolNum[1]+=3
			Globals.tool_added_anim(3,$holderNode/tilesBox/RewardTile7,Vector2(0,24),Vector2(0,-24))
		save_player_data()
		#if day==1 or day==3 or day==5:
			#await create_tween().tween_interval(2).finished
			#Globals._panel_open_anim($holderNode/softAskNode)
		#if day==7:
			#await create_tween().tween_interval(2).finished
			#Analytics.log_event("notification_permission_requested", {"now_or_later":"day_7"})
			#NotificationManager.request_permission_softly()
	else:
		Globals.deniedAnim($holderNode/claim)
		

func _on_claim_2x_pressed() -> void:
	if !daily_bonus_doubled and !Globals.homeTutorial:
		AdManager.show_rewarded("daily_bonus")
	else:
		Globals.deniedAnim($holderNode/claim2x)
	
	
func _on_daily_bonus_doubled():
	$"/root/GlobalSounds/afterReceivingSound".play()
	Vibration.vibrate(150)
	var mul=1
	
	if !collected:
		Analytics.log_button_with_data_pressed("directly_claim2x","daily_bonus",day)
		mul=2
	else:
		Analytics.log_button_with_data_pressed("claim_then_claim2x","daily_bonus",day)
	var coinPos=$holderNode/tilesBox.get_child(day-1).global_position
	if day==1:
		Globals.coinNum[1]+=50*mul
		Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,18,$"../Node2D")
	elif day==2:
		Globals.coinNum[1]+=100*mul
		Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,24,$"../Node2D")
	elif day==3:
		Globals.toolNum[2]+=3*mul
		Globals.tool_added_anim(6,$holderNode/tilesBox/RewardTile3,Vector2(0,24),Vector2(0,-24))
	elif day==4:
		Globals.coinNum[1]+=150*mul
		Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,30,$"../Node2D")
	elif day==5:
		Globals.toolNum[0]+=3*mul
		Globals.tool_added_anim(6,$holderNode/tilesBox/RewardTile3,Vector2(0,24),Vector2(0,-24))
	elif day==6:
		Globals.coinNum[1]+=200*mul
		Globals.coinFlyAnim(goldCoinTexture,coinPos,$holderNode/coinsParent,36,$"../Node2D")
	elif day==7:
		Globals.toolNum[1]+=3*mul
		Globals.tool_added_anim(6,$holderNode/tilesBox/RewardTile3,Vector2(0,24),Vector2(0,-24))
	collected=true
	daily_bonus_doubled=true
	save_player_data()
	#if mul==2 and (day==1 or day==3 or day==5):
		#await create_tween().tween_interval(2).finished
		#Globals._panel_open_anim($holderNode/softAskNode)
	#if mul==2 and day==7:
		#await create_tween().tween_interval(2).finished
		#Analytics.log_event("notification_permission_requested", {"now_or_later":"day_7"})
		#NotificationManager.request_permission_softly()

#
#func _on_yes_button_pressed() -> void:
	#Analytics.log_event("notification_permission_requested", {"now_or_later":"now"})
	#NotificationManager.request_permission_softly()
#3
#
#func _on_later_button_pressed() -> void:
	#Analytics.log_event("notification_permission_requested", {"now_or_later":"later"})
	#Globals._panel_closed_anim($holderNode/softAskNode)
