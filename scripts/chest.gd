extends Node2D

var last_login_time : float=0
var chestCollected =false
var chestDoubled=false
var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")
var purpleCoinChest=preload("res://photos/screens/free_chest_purple.png")
var goldCoinChest=preload("res://photos/screens/free_chest_gold.png")
var coinNum=0
var coinTexture
var randNum=0
var chestTexture
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AdManager.chest_doubled.connect(_on_chest_doubled)
	$exit/Label.text="x"
	if !FileAccess.file_exists("user://chest.save"):
		save_player_data()
	load_player_data()
	check_chest()
	print(chestCollected)
	$claim2x.modulate=Color(1.05,1.15,1.15)
	randNum=randi_range(0,2)
	coinNum=20*roundi(pow(Globals.levelNum[0],0.2)*(3+sin(Globals.levelNum[0])))
	
	if randNum==1 and Globals.levelNum[0]>10:
		coinTexture=purpleCoinTexture
		chestTexture=purpleCoinChest
		coinNum/=4
	else:
		coinTexture=goldCoinTexture
		chestTexture=goldCoinChest
	
	$coin/Label.text="x"+str(coinNum)
	$coin.texture=coinTexture
	$FreeChest.texture=chestTexture
	if Globals.collected and !chestCollected and (Globals.LevelType!=0 or Globals.levelNum[0]>10) and Globals.collected:
		visible=true
		Globals._panel_open_anim(self)


func check_chest():
	var now = Time.get_unix_time_from_system()
	if now-last_login_time > 6*60*60 :
		chestCollected=false
		chestDoubled=false
		save_player_data()

func save_player_data():
	var data = {
		"last_login_time": last_login_time,
		"chestCollected":chestCollected,
		"chestDoubled":chestDoubled
	}
	var file = FileAccess.open("user://chest.save", FileAccess.WRITE)
	file.store_line(JSON.stringify(data))
	file.close()

func load_player_data():
	if FileAccess.file_exists("user://chest.save"):
		var file = FileAccess.open("user://chest.save", FileAccess.READ)
		var data = file.get_as_text()
		file.close()
		var json=JSON.new()
		@warning_ignore("unused_variable")
		var parse_data =json.parse(data)
		var read_data =json.data
		print(read_data)
		last_login_time = read_data["last_login_time"]
		chestCollected=read_data["chestCollected"]
		chestDoubled=read_data["chestDoubled"]
		Globals.prevChestTime=last_login_time
		Globals.chestCollected=chestCollected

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
	var now = Time.get_unix_time_from_system()-60
	var hours_left=floori((6*60*60 - now + last_login_time)/3600.0)
	var minutes_left=floori((6*60*60 - now + last_login_time)/60.0)-hours_left*60
	if Globals.levelNum[0]<=5:
		$"../FreeChestLogo/Label".text = ""
	elif hours_left>0:
		$"../FreeChestLogo/Label".text = "Ready in\n"+str(hours_left)+"h " + str(minutes_left)+" m"
	elif (hours_left==0):
		$"../FreeChestLogo/Label".text = "Ready in\n"+ str(minutes_left)+" min"
	elif (hours_left<0):
		$"../FreeChestLogo/Label".text = "Chest\nReady"
	
	if !chestCollected and Globals.homeTutorial:
		_on_chest_collected()
	
	if chestCollected and !$claim.text=="CLAIMED":
		$claim.text="CLAIMED"
		$"../FreeChestLogo/urgent".visible=false
	Globals.chestCollected=chestCollected
		
	if chestDoubled and !$claim2x.text=="2xCLAIMED":
		$claim2x.text="2xCLAIMED"

func _on_exit_pressed() -> void:
	if !Globals.homeTutorial:
		Vibration.vibrate_short()
		$"/root/GlobalSounds/bubbleClick".play()
		Globals._panel_closed_anim(self)
		await create_tween().tween_interval(Globals.closeTime).finished
		if not is_instance_valid(self) or not is_inside_tree():
			return
		Globals.settingsSelected=false
		visible=false
	

func _on_claim_pressed() -> void:
	_on_chest_collected()

func _on_chest_collected() -> void:
	if !chestCollected:
		chestCollected=true
		$"/root/GlobalSounds/afterReceivingSound".play()
		Vibration.vibrate(150)
		Analytics.log_button_pressed("claim","chest")
		if randNum==1 and Globals.levelNum[0]>10:
			Globals.coinNum[0]+=coinNum
		else:
			Globals.coinNum[1]+=coinNum
		@warning_ignore("integer_division")
		Globals.coinFlyAnim(coinTexture,$FreeChest.position,$coinsParent,coinNum/2,$"../Node2D")
		last_login_time=Time.get_unix_time_from_system()
		Globals.prevChestTime=last_login_time
		save_player_data()
		
	else:
		Globals.deniedAnim($claim)
		

func _on_claim_2x_pressed() -> void:
	if !chestDoubled and !Globals.homeTutorial:
		AdManager.show_rewarded("chest")
	else:
		Globals.deniedAnim($claim2x)
	
	
func _on_chest_doubled():
	$"/root/GlobalSounds/afterReceivingSound".play()
	Vibration.vibrate(150)
	@warning_ignore("unused_variable")
	var mul=1
	if !chestCollected:
		Analytics.log_button_pressed("directly_claim2x","chest")
		mul=2
	else:
		Analytics.log_button_pressed("claim_then_claim2x","chest")
	if randNum==1 and Globals.levelNum[0]>10:
		Globals.coinNum[0]+=coinNum*mul
	else:
		Globals.coinNum[1]+=coinNum*mul
	@warning_ignore("integer_division")
	Globals.coinFlyAnim(coinTexture,$FreeChest.position,$coinsParent,coinNum,$"../Node2D")
	Globals.updateToolNum()
	chestCollected=true
	chestDoubled=true
	last_login_time=Time.get_unix_time_from_system()
	Globals.prevChestTime=last_login_time
	save_player_data()
