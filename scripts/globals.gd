extends Node
var increase_in_sound_volume = 6
var rectChanging : bool =false
var screwUp:int=-1
var data=[]#[[],[[],[]]]
var settingsSelected : bool =false
var removeScrewSelected : bool =false
var coinNum: Array[int]=[100,1000]
var dir=1
var toolNum: Array[int]=[2,2,2]
var attempt:int=1
var font:int=0:
	get:
		return font
	set(value):
		save_data("font",value)
		font =value
var level:int=1:
	get:
		return level
	set(value):
		save_data("level",value)
		level =value
var LevelType:int=0:
	get:
		return LevelType
	set(value):
		save_data("LevelType",value)
		LevelType =value
var toolSelected:int=-1
var timeOut : bool =false
var noHoleLeft : bool =false
var noHoleLeftTimeout : bool =false
var isStopped : Array[bool] =[]
var wasStopped : Array[bool] =[]
var isBomb : Array[bool] =[]
var fontUnlocked : Array[bool] =[true,false,false,false,false,false,false,false,false]
var levelUnlocked : Array[bool] =[true,false,false,false,false,false,false,false,false]
var levelNum : Array[int] =[1,1,1,1,1,1,1,1,1,1]
var distStore : float =0
var won : bool =false
var tween=null
var tweenNum=null
var cpuParticles2D = preload("res://scenes/particle.tscn")
var tutorial : bool =false
var collected : bool =true
var chestCollected:bool = true
var prevChestTime:float
var levelCoinNum : int = 20
var levelTimeLeft:int=-2
var coinMul : int = 1:
	set(value):
		save_data("coinMul",value)
		coinMul =value
var noAds : bool =false:
	set(value):
		save_data("noAds",value)
		noAds =value
var unlockAllLevels : bool =false:
	set(value):
		save_data("unlockAllLevels",value)
		unlockAllLevels =value
var unlockAllFonts : bool =false:
	set(value):
		save_data("unlockAllFonts",value)
		unlockAllFonts =value
var noTimer :bool =false:
	set(value):
		save_data("noTimer",value)
		noTimer =value
var day:int=1
var homeTutorial=false

var music :bool =true:
	set(value):
		music=value
		save_data("music",music)
		if !music:
			if $"/root/GlobalSounds/birds".volume_db>-900:
				$"/root/GlobalSounds/birds".volume_db-=1000
				$"/root/GlobalSounds/backgroundMusic".volume_db-=1000
				$"/root/GlobalSounds/gameBGmusic".volume_db-=1000
		else:
			if $"/root/GlobalSounds/birds".volume_db<-900:
				$"/root/GlobalSounds/birds".volume_db+=1000
				$"/root/GlobalSounds/backgroundMusic".volume_db+=1000
				$"/root/GlobalSounds/gameBGmusic".volume_db+=1000
				
	
var sounds : bool =true:
	set(value):
		sounds=value
		save_data("sounds",sounds)
		if !sounds:
			for node in $"/root/GlobalSounds".get_children():
				if node.volume_db>-900:
					if node!=$"/root/GlobalSounds/gameBGmusic" and node!=$"/root/GlobalSounds/birds" and node!=$"/root/GlobalSounds/backgroundMusic":
						node.volume_db-=1000
		elif sounds:
			for node in $"/root/GlobalSounds".get_children():
				if node.volume_db<-900:
					if node!=$"/root/GlobalSounds/gameBGmusic" and node!=$"/root/GlobalSounds/birds" and node!=$"/root/GlobalSounds/backgroundMusic":
						node.volume_db+=1000
		

var soundPitches : Array[float] =[]
var vibration_enabled : bool =true
var stageNames=["CLASSIC","SPLIT PLAY","","PRECISION","FROZEN",""]
var themeNames=["FOREST","AUTUMN","SPRING","CHRISTMAS","RAIN","NIGHT","HALLOWEEN","PALACE"]

func to_int_array(arr: Array) -> Array[int]:
	var out: Array[int] = []
	for v in arr:
		out.append(int(v))
	return out

func to_bool_array(arr: Array) -> Array[bool]:
	var out: Array[bool] = []
	for v in arr:
		out.append(bool(v))
	return out

func emitParticles(pos,minVel,maxVel,life,minScale,maxScale,amount,emitting):
	var emitter=cpuParticles2D.instantiate()
	emitter.position=pos
	emitter.initial_velocity_min=minVel
	emitter.initial_velocity_max=maxVel
	emitter.lifetime=life
	emitter.scale_amount_min=minScale
	emitter.scale_amount_max=maxScale
	if Engine.physics_ticks_per_second<90:
		amount=ceili(amount/2.0)
	emitter.amount=amount
	emitter.emitting=emitting
	$"/root/GameArea".add_child(emitter)
	await create_tween().tween_interval(life).finished
	#if is_instance_valid(emitter):
		#emitter.queue_free()
func updateToolNum():
	var i=0
	if   get_node_or_null("/root/GameArea/toolContainer")!=null:
		for tool in $"/root/GameArea/toolContainer".get_children():
			tool.get_child(0).get_child(0).text=str(toolNum[i])
			if toolNum[i]==0:
				tool.get_child(0).get_child(0).text="+"
			tool.get_child(0).get_child(0).show()
			i+=1
		save_data("toolNum",toolNum)
	
func updateCoinNum():
	var i=0
	if get_node_or_null("/root/GameArea/coinContainer")!=null:
		for coin in $"/root/GameArea/coinContainer".get_child(1).get_children():
			coin.get_child(1).text=str(coinNum[i])
			coin.get_child(1).show()
			i+=1
		save_data("coinNum",coinNum)
		i=0
		if get_node_or_null("/root/GameArea/winLose/forWin/coinContainer")!=null:
			for coin in $"/root/GameArea/winLose/forWin/coinContainer".get_child(1).get_children():
				coin.get_child(1).text=str(coinNum[i])
				coin.get_child(1).show()
				i+=1
			save_data("coinNum",coinNum)
	elif get_node_or_null("/root/selectFont")!=null:
		for coin in $"/root/selectFont/CanvasLayer2/Node2D".get_child(1).get_children():
			coin.get_child(1).text=str(coinNum[i])
			coin.get_child(1).show()
			i+=1
		save_data("coinNum",coinNum)
	elif get_node_or_null("/root/selectLevel")!=null:
		for coin in $"/root/selectLevel/CanvasLayer2/Node2D".get_child(1).get_children():
			coin.get_child(1).text=str(coinNum[i])
			coin.get_child(1).show()
			i+=1
		save_data("coinNum",coinNum)
	elif get_node_or_null("/root/beforeGame")!=null:
		for coin in $"/root/beforeGame/Node2D".get_child(1).get_children():
			coin.get_child(1).text=str(coinNum[i])
			coin.get_child(1).show()
			i+=1
		save_data("coinNum",coinNum)
	elif get_node_or_null("/root/store")!=null:
		for coin in $"/root/store/StoreTop/coins".get_child(1).get_children():
			coin.get_child(1).text=str(coinNum[i])
			coin.get_child(1).show()
			i+=1
		save_data("coinNum",coinNum)

func scene():
	if   get_node_or_null("/root/GameArea")!=null:
		return "gameScreen"
	elif  get_node_or_null("/root/selectFont")!=null:
		return "themeScreen"
	elif  get_node_or_null("/root/selectLevel")!=null:
		return "stageScreen"
	elif  get_node_or_null("/root/beforeGame")!=null:
		return "mainScreen"
	elif  get_node_or_null("/root/store")!=null:
		return "storeScreen"

func chooseBG(background):
	var bgtex
	var BGno=Globals.font
	if(BGno==0):
		bgtex="forestBG"
	elif(BGno==1):
		bgtex="autumnBG"
	elif(BGno==2):
		bgtex="springBG"
	elif(BGno==3):
		bgtex="christmasBG"
	elif(BGno==4):
		bgtex="rain_lake"
	elif(BGno==5):
		bgtex="nightBG"
	elif(BGno==6):
		bgtex="halloweenBG"
	elif(BGno==7):
		bgtex="palace"
	bgtex =load("res://photos/betterBackgrounds/"+bgtex+".png")
	background.texture=bgtex
	background.scale=Vector2(360,800)/bgtex.get_size()
	print(bgtex.get_size())
	background.scale=Vector2(1,1)*800/bgtex.get_size().y
func read_data_func():
	if not FileAccess.file_exists("user://info.json") :
		var data_read_file=FileAccess.open("res://data/info.json",FileAccess.READ)
		var data_read_dict=data_read_file.get_as_text()
		data_read_file.close()
		var info_file
		info_file =FileAccess.open("user://info.json",FileAccess.WRITE)
		info_file.store_line(data_read_dict)
		info_file.close()
	var read_file=FileAccess.open("user://info.json",FileAccess.READ)
	var read_dict=read_file.get_as_text()
	var json=JSON.new()
	@warning_ignore("unused_variable")
	var parse_data =json.parse(read_dict)
	var read_data =json.data
	read_file.close()
	return read_data
@warning_ignore("shadowed_global_identifier")
func save_data(str,value):
	var info_dict=read_data_func()
	if str in info_dict.keys():
		info_dict[str]=value
	var info_file =FileAccess.open("user://info.json",FileAccess.WRITE)
	var json_string=JSON.stringify(info_dict)
	info_file.store_line(json_string)
	info_file.close()
func read_res_data_func():
	var read_file=FileAccess.open("res://data/info.json",FileAccess.READ)
	var read_dict=read_file.get_as_text()
	var json=JSON.new()
	@warning_ignore("unused_variable")
	var parse_data =json.parse(read_dict)
	var read_data =json.data
	read_file.close()
	return read_data
@warning_ignore("shadowed_global_identifier")
func save_res_data(str,value):
	var info_dict=read_res_data_func()
	if str in info_dict.keys():
		info_dict[str]=value
	var info_file =FileAccess.open("res://data/info.json",FileAccess.WRITE)
	var json_string=JSON.stringify(info_dict)
	info_file.store_line(json_string)
	info_file.close()
func _notification(what):
	
	if get_node_or_null("/root/beforeGame")!=null and what==NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
	elif get_node_or_null("/root/GameArea")!=null and what==NOTIFICATION_WM_GO_BACK_REQUEST:
		Globals.settingsSelected=true
		$"/root/GameArea/settings".visible=true
		$"/root/GlobalSounds/buttonClick".play()
	elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if  get_node_or_null("/root/selectFont")!=null:
			TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/selectFont")
		elif  get_node_or_null("/root/selectLevel")!=null:
			TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/selectLevel")
		elif  get_node_or_null("/root/beforeGame")!=null:
			TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/beforeGame")
		elif  get_node_or_null("/root/store")!=null:
			TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/store")
			
func run_cpu_benchmark():
	var start_time = Time.get_ticks_usec()
	
	@warning_ignore("unused_variable")
	var result = 0.0
	for i in range(30000):
		result = sin(i * 0.5) * cos(i * 0.25) + sqrt(i + 1.0)
	
	var end_time = Time.get_ticks_usec()
	var duration_ms = (end_time - start_time) / 1000.0
	
	print("CPU Benchmark Time: %.2f ms" % duration_ms)
	#if duration_ms < 1.00:
		#Engine.physics_ticks_per_second = 180
		#ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 12)
		#ProjectSettings.save()
	if duration_ms < 1.00:
		Engine.physics_ticks_per_second = 180
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 8)
		ProjectSettings.save()
	elif duration_ms < 2.00:
		Engine.physics_ticks_per_second = 150
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 6)
		ProjectSettings.save()
	elif duration_ms < 4.00:
		Engine.physics_ticks_per_second = 120
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 4)
		ProjectSettings.save()
	elif duration_ms < 6.00:
		Engine.physics_ticks_per_second = 90
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 3)
		ProjectSettings.save()
	elif duration_ms < 8.00:
		Engine.physics_ticks_per_second = 90
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 2)
		ProjectSettings.save()
	elif duration_ms < 15.00:
		Engine.physics_ticks_per_second = 90
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 1)
		ProjectSettings.save()
	else:
		Engine.physics_ticks_per_second = 75
		ProjectSettings.set_setting("physics/2d/solver/solver_iterations", 1)
		ProjectSettings.save()
	

func _ready() -> void:
	
	@warning_ignore("unused_variable")
	var singletons = Engine.get_singleton_list()
	
	print(OS.get_name())
	run_cpu_benchmark()
	print("physics ticks per second", Engine.physics_ticks_per_second  )
	print("solver iterations ",ProjectSettings.get_setting("physics/2d/solver/solver_iterations"))
	#if Engine.physics_ticks_per_second <= 60:
		#anim_speed = 0.7
	#
	get_tree().set_quit_on_go_back(false)
	for i in 50:
		isStopped.append(false)
		isBomb.append(false)
		
	if OS.has_feature("editor"):
		var info_file
		info_file =FileAccess.open("res://data/info.json",FileAccess.WRITE)
		var info_dict={
			"coinNum" : [10,200],
			"toolNum" : [1,1,1],
			"font" : 0,
			"level" :1, 
			"LevelType" :0,
			"levelUnlocked" :[true,false,false,false,false,false,false,false,false,false,false,false],
			"fontUnlocked" :[true,false,false,false,false,false,false,false,false,false,false,false],
			"levelNum" :[1,1,1,1,1,1,1,1,1,1,1,1],
			"coinMul":1,
			"noAds":false,
			"unlockAllLevels":false,
			"unlockAllFonts":false,
			"noTimer":false,
			"music":true,
			"sounds":true,
			"vibration_enabled":true
		}
		var json_string=JSON.stringify(info_dict)
		info_file.store_line(json_string)
		info_file.close()	

	
	
	if not FileAccess.file_exists("user://info.json") :
		Analytics.log_event("first_play",{"session_id": int(Time.get_unix_time_from_system())})
		var read_file=FileAccess.open("res://data/info.json",FileAccess.READ)
		var read_dict=read_file.get_as_text()
		read_file.close()
		var info_file
		info_file =FileAccess.open("user://info.json",FileAccess.WRITE)
		info_file.store_line(read_dict)
		info_file.close()
	#save_res_data("coinNum",[10,200])
	print(read_res_data_func())
	
	#save_data("levelNum",[10,10,10,10,10,10,10,10,10])
	#save_data("toolNum",[3,3,3])
	#save_data("coinNum",[100,100,1000])
	#save_data("fontUnlocked",[true,true,true,true,true,true,true,true,true])
	#save_data("levelUnlocked",[true,true,true,true,true,true,false,false,false])
	#save_data("fontUnlocked",[true,false,false,false,false,false,false,false,false])
	#save_data("levelUnlocked",[true,false,false,false,false,false,false,false,false])
	#save_res_data("unlockAllFonts",false)
	#save_res_data("unlockAllLevels",false)
	var read_data =read_data_func()
	font=read_data["font"]
	coinNum= to_int_array(read_data["coinNum"])
	toolNum=to_int_array(read_data["toolNum"])
	level=read_data["level"]
	LevelType=read_data["LevelType"]
	levelUnlocked=to_bool_array(read_data["levelUnlocked"])
	fontUnlocked=to_bool_array(read_data["fontUnlocked"])
	levelNum=to_int_array(read_data["levelNum"])
	unlockAllFonts=read_data["unlockAllFonts"]
	unlockAllLevels=read_data["unlockAllLevels"]
	noTimer=read_data["noTimer"]
	noAds=read_data["noAds"]
	coinMul=read_data["coinMul"]
	music=read_data["music"]
	sounds=read_data["sounds"]
	vibration_enabled=read_data["vibration_enabled"]
	'''for i in read_data.keys():
		print(read_data[i])
		print(i)'''
	#LevelType=0
	#levelNum[0]=12
	#levelUnlocked=[true,false,false,false,false,false,false,false,false]
	#fontUnlocked=[true,false,false,false,false,false,false,false,false]
	#unlockAllFonts=false
	#unlockAllLevels=false
	for node in $"/root/GlobalSounds".get_children():
		node.volume_db+=increase_in_sound_volume
		soundPitches.append(node.pitch_scale)
	if !levelUnlocked[LevelType] and !unlockAllLevels:
		LevelType=0
	if !fontUnlocked[font] and !unlockAllFonts:
		font=0

	updateToolNum()
	updateCoinNum()
	levelNum[0]=1
	#LevelType=0
	var snapShotTimer=0
	while is_inside_tree():
		await create_tween().tween_interval(4).finished
		if get_tree().paused:
			continue
		$"/root/GlobalSounds/birds".play()
		snapShotTimer+=1
		if snapShotTimer==60:
			Analytics.log_snapshot(scene(),font,LevelType,toolNum,coinNum,levelNum\
			,levelNum[LevelType],fontUnlocked,levelUnlocked,sounds,music,vibration_enabled)
			snapShotTimer=0

func is_device_connected() -> bool:
	var ip_list = IP.get_local_addresses()
	for ip in ip_list:
		# Filter out localhost (127.0.0.1) and IPv6 loopback (::1)
		if ip == "127.0.0.1" or ip == "::1" or ip == "0:0:0:0:0:0:0:1":
			continue
		# Filter out self-assigned IPs (APIPA) which indicate failed DHCP
		if ip.begins_with("169.254."):
			continue
			
		# If we find any other IP, the device has a network interface active
		return true
		
	return false


func moveBlackRect():
	var rec = $"/root/GameArea/ColorRect"
	@warning_ignore("shadowed_variable")
	var tween = rec.create_tween()
	tween.set_loops()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(rec,"position:x",342-rec.size.x,3)
	tween.tween_property(rec,"position:x",18,3)

func stage_lock():
	var is_locked
	if Globals.levelNum[0]<=12 and Globals.LevelType==0:
		is_locked=true
	else:
		is_locked=false
	if   get_node_or_null("/root/beforeGame")!=null:
		$"/root/beforeGame/buttonHBox/stageLocked".visible=is_locked
	elif  get_node_or_null("/root/selectFont")!=null:
		$"/root/selectFont/CanvasLayer2/buttonHBox/stageLocked".visible=is_locked
	elif  get_node_or_null("/root/store")!=null:
		$"/root/store/storeBelowNode/buttonHBox/stageLocked".visible=is_locked
	
	
func is_node_on_screen(node: Node2D) -> bool:
	var viewport_rect = get_viewport().get_visible_rect()
	# Get the four corners of the node's local rect
	var size=node.get_node("Sprite2D").texture.get_size()*node.scale
	var half_size = size * 0.5
	var local_corners = [
		Vector2(-half_size.x, -half_size.y),
		Vector2( half_size.x, -half_size.y),
		Vector2( half_size.x,  half_size.y),
		Vector2(-half_size.x,  half_size.y)
	]
	# Rotate and translate each corner to global space
	var global_corners = []
	for corner in local_corners:
		var rotated = corner.rotated(node.rotation)
		global_corners.append(node.global_position + rotated)
	# 1️⃣ Check if any corner is inside the visible screen rect
	for point in global_corners:
		if viewport_rect.has_point(point):
			return true
	# 2️⃣ Check if the viewport center lies inside the rotated quad
	# (handles cases where the node covers the screen but no corner is inside)
	if Geometry2D.is_point_in_polygon(viewport_rect.get_center(), global_corners):
		return true
	return false

var closeTime : float =0.2
var openTime: float =0.3
#func _breathe_idle_anim(node,scaleDiff):
	
func _panel_closed_anim(node):
	var selfAlpha=1#node.modulate.a
	#var nodeScale=node.scale
	var exitTweenAlpha= create_tween().bind_node(node)
	exitTweenAlpha.tween_property(node,"modulate:a",0,closeTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	#exitTweenAlpha.tween_property(node,"scale",nodeScale*Vector2(0.9,0.9),closeTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await exitTweenAlpha.tween_interval(closeTime).finished
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	node.modulate.a=selfAlpha
	#node.scale=nodeScale
	print(node.modulate.a)
	
func _panel_open_anim(node):
	var selfAlpha=1#node.modulate.a
	#var nodeScale=node.scale
	node.modulate.a=0
	#node.scale=nodeScale*Vector2(0.9,0.9)
	var alphaTween= create_tween().bind_node(node)
	alphaTween.tween_property(node,"modulate:a",selfAlpha,openTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	#alphaTween.tween_property(node,"scale",nodeScale,openTime).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
func background_drift(background: Sprite2D):
	var posx=background.position.x
	var t = background.create_tween().set_loops()
	t.tween_property(background, "position:x", posx+5, 8.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(background, "position:x", posx-5, 8.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _get_bezier_path(t: float, p0: Vector2, p1: Vector2, p2: Vector2) -> Vector2:
	var q0 = p0.lerp(p1, t)
	var q1 = p1.lerp(p2, t)
	return q0.lerp(q1, t)

func _update_coin_position(t: float, coin: Sprite2D, p0: Vector2, p1: Vector2, p2: Vector2):
	if is_instance_valid(coin):
		coin.global_position = _get_bezier_path(t, p0, p1, p2)
		var next_pos = _get_bezier_path(t + 0.01, p0, p1, p2)
		coin.look_at(next_pos)

@warning_ignore("shadowed_variable")
func coinFlyAnim(coinTexture,coinPosition,coinParent,coinNum,target_ui):
	for i in coinNum:
		var coin:Sprite2D = Sprite2D.new()
		coin.visible=false
		coin.scale=Vector2(1,1)*randf_range(0.8,1.2)
		coin.texture=coinTexture
		#coin.rotation=randi_range(0,360)
		coinParent.add_child(coin)
		coin.global_position=coinPosition+Vector2(20,10)*Vector2(randf_range(-1,1),randf_range(-1,1))
		
		if i%4==0:
			var sound = AudioStreamPlayer.new()
			sound.stream = preload("res://sounds/bubble-pop-05-323639.mp3")
			sound.volume_db=randf_range(-16,-14) + Globals.increase_in_sound_volume
			sound.pitch_scale=randf_range(1.1,0.9)*1.5
			coin.add_child(sound)
			if Globals.sounds:
				sound.play()
		await create_tween().tween_interval(0.02).finished
		if not is_instance_valid(coinParent) or not coinParent.is_inside_tree():
			return
		coin.visible=true
	var tweenCoin =create_tween()
	tweenCoin.set_parallel(true)
	
	for coin in coinParent.get_children():
		var glowTween=coin.create_tween().set_loops()
		glowTween.tween_property(coin, "modulate", Color(1.2, 1.1, 0.8), 0.2)
		glowTween.tween_property(coin, "modulate", Color(1.0, 1.0, 1.0), 0.2)
		
		var finalPos=Vector2(310,40)+Vector2(20,20)*Vector2(randf_range(-1,1),randf_range(-1,1))
		var midpoint = (coin.global_position + finalPos) / 2
		var random_arc_height = randf_range(-150, -300) # Negative is UP in Godot
		var random_curve_width = randf_range(-100, 100)
		var control_point = midpoint + Vector2(random_curve_width, random_arc_height)
		var duration = 0.6 + randf_range(-0.1, 0.1)
		var delay = randf_range(0.1, 0.3)
		
		var tweenCurve = coin.create_tween()
		tweenCurve.set_parallel(true)
		
		tweenCurve.tween_method(_update_coin_position.bind(coin, coin.global_position, control_point, finalPos), 0.0, 1.0, duration)\
			.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(delay)

		tweenCurve.tween_property(coin, "scale", Vector2(0.9, 0.9), duration).set_delay(delay)
		
	var keepGoing=true
	var coinsDone=0
	var target_ui_scale
	if target_ui:
		target_ui_scale=target_ui.scale
	while (keepGoing):
		keepGoing=false
		for coin in coinParent.get_children():
			if coin and coin.global_position.x>290 and coin.global_position.y<60 and coin.visible:
				Vibration.vibrate(25)
				Globals.updateCoinNum()
				if coinsDone%4==0:
					var sound = AudioStreamPlayer.new()
					sound.stream = load("res://sounds/game-bonus-02-294436 (1).mp3")
					sound.volume_db=randf_range(-18,-20) + Globals.increase_in_sound_volume
					sound.pitch_scale=randf_range(0.7,0.9)
					for coinChild in coin.get_children():
						if coinChild is AudioStreamPlayer:
							coinChild.stop()
					coin.add_child(sound)
					if Globals.sounds:
						sound.play()
					
					if target_ui:
						var ui_tween = target_ui.create_tween()
						ui_tween.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
						ui_tween.tween_property(target_ui, "scale", Vector2(1.1, 1.1)*target_ui_scale, 0.1)
						ui_tween.tween_property(target_ui, "scale",target_ui_scale, 0.1)
				
				coinsDone+=1
				coin.visible=false
				
				
				
			if coin.visible:
				keepGoing=true
				await create_tween().tween_interval(0.1).finished
				if not is_instance_valid(coinParent) or not coinParent.is_inside_tree():
					return
	
@warning_ignore("shadowed_variable")
func tool_added_anim(toolNum,parentNode,positionStart,positionEnd):
	var plusText=Label.new()
	plusText.text="+"+str(toolNum)
	plusText.size.x=100
	positionEnd.x-=50
	positionStart.x-=50
	plusText.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	plusText.position=positionStart
	plusText.scale=Vector2(1,1)/parentNode.scale
	var labelSettings = LabelSettings.new()
	labelSettings.font_size = 24
	labelSettings.font_color = Color(1, 0.92, 0.7,1) 
	labelSettings.outline_size = 1
	labelSettings.outline_color = Color.BLACK
	plusText.label_settings = labelSettings
	parentNode.add_child(plusText)
	@warning_ignore("shadowed_variable")
	var tween=plusText.create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(plusText,"position",positionEnd,2)
	tween.tween_property(plusText,"modulate:a",0,4)
	tween.tween_callback(func():
		plusText.queue_free()
	).set_delay(4)

var deniedNodes=[]
func deniedAnim(node):
	if node not in deniedNodes:
		deniedNodes.append(node)
		var prevPos= node.position
		@warning_ignore("shadowed_variable")
		var tween =  node.create_tween()
		tween.set_trans(Tween.TRANS_CUBIC)
		Vibration.vibrate(420)
		$"/root/GlobalSounds/invalid".play()
		for i in 3:
			tween.tween_property(node,"position",prevPos-Vector2(4,0),0.06).set_ease(Tween.EASE_OUT)
			tween.tween_property(node,"position",prevPos+Vector2(4,0),0.06).set_ease(Tween.EASE_IN)
		tween.tween_property(node,"position",prevPos,0.06).set_ease(Tween.EASE_OUT)
		tween.tween_callback(func():
			deniedNodes.erase(node)
			$"/root/GlobalSounds/screwSound".stop())
		
func tintWithTheme(nodes):
	for node in nodes:
		var tint_color=Color(1,1,1,1)
		if font==1:
			tint_color=Color(0.93,0.84,0.78)*1.05
		elif font==5 or font==3:
			tint_color=Color(0.91,0.95,1)*1.05
		elif font==7:
			tint_color=Color(1,0.99,0.82) 
		elif font==4:
			tint_color=Color(0.93,0.96,1)
		elif font==2:
			tint_color=Color(1,0.92,0.92)
		elif font==6:
			tint_color=Color(0.91,0.79,0.71)*1.05
		if node is not CanvasLayer and node is not Animation:
			node.self_modulate=tint_color*node.self_modulate
