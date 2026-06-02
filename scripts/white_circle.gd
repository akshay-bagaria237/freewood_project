extends Sprite2D
var youLoseTexture=preload("res://photos/screens/youLose.png")
@export var timeInSec:int=30:
	get:
		return timeInSec
	set(value):
		if value>=0:
			$Label.text=str(value)
		timeInSec=value
		#print(global_position)
		if Globals.won:
			call_deferred("queue_free")
		elif value==0 and Globals.LevelType==4:
			Globals.isStopped[screwNum]=false
			var tween=create_tween()
			tween.set_trans(Tween.TRANS_QUAD)
			tween.set_ease(Tween.EASE_OUT)
			tween.set_parallel(true)
			tween.tween_property(self,"modulate:a",0,0.12)
			tween.tween_property(self,"scale",0.6,0.12)
			tween.tween_callback(func():
				visible=false).set_delay(0.1)
		elif value==-5 and Globals.LevelType==4:
			Globals.wasStopped[screwNum]=false
			call_deferred("queue_free")
		elif value==0 and Globals.LevelType==5:
			#Globals.isBomb[screwNum]=false
			Analytics.log_level_fail(Globals.levelNum[5],Globals.levelTimeLeft,"bomb",5,Globals.attempt-1)
			var tween = $"..".create_tween()
			$bombExp.visible=true
			tween.tween_property($bombExp,"scale",Vector2(3,3),1)
			if is_inside_tree():
				await get_tree().create_timer(0.9).timeout
			_on_lose()
		
@export var screwNum=-1
var extraPos=Vector2(0,0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Vibration.vibrate(20)
	$Label.show()
	global_position=extraPos+$"../../screwContainer".get_child(screwNum).get_child(2).global_position
	#print(global_position)
	$Label.text=str(timeInSec)
	if Globals.LevelType==5:
		extraPos+=Vector2(3,-3)
		$Label.position-=extraPos
		$bombExp.position-=extraPos
	var sound = AudioStreamPlayer.new()
	sound.stream = preload("res://sounds/slow-cinematic-clock-ticking-357979.mp3")
	sound.volume_db=randf_range(-6.5,-5.5) + Globals.increase_in_sound_volume
	sound.pitch_scale=randf_range(1.2,0.9)
	add_child(sound)
	if Globals.sounds:
		sound.play()
	await create_tween().tween_interval(0.25).finished
	sound.stop()

# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	global_position=extraPos+$"../../screwContainer".get_child(screwNum).get_child(2).global_position
	if Globals.LevelType==5 and !Globals.isBomb[screwNum]:
		call_deferred("queue_free")
	

func _on_lose():
	if not is_instance_valid(self) or not is_inside_tree():
		return
	if Globals.timeOut:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"time_out",Globals.LevelType,Globals.attempt-1)
	elif Globals.noHoleLeftTimeout:
		Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"no_hole_time_out",Globals.LevelType,Globals.attempt-1)
	var colorRect=$"../../winLose/CanvasLayer/ColorRect"
	for wood in $"../../woodContainer/scaleWoodContainer".get_children():
		wood.get_node("Sprite2D").material=null
	colorRect.visible=true
	var winLoseAlpha=1
	var tween=$"..".create_tween()
	tween.set_parallel(true)
	tween.tween_property(colorRect,"color:a",0.75,0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	for nod in $"../..".get_children():
		if nod!=$"../../background" and nod!=%AnimationPlayer and nod!=$"../../winLose":
			if nod is not CanvasLayer :
				tween.tween_property(nod,"modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	tween.tween_property(colorRect,"color:a",0,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.25)
	tween.tween_callback(func():
		colorRect.visible=false
	).set_delay(0.45)
	tween.tween_callback(func():
		visible=false
		Globals.timeOut=false
		Globals.noHoleLeftTimeout=false
		for nod in $"../..".get_children():
			if nod!=$"../../background" and nod!=%AnimationPlayer and nod!=$"../../winLose":
				nod.visible=false
			if nod==$"../../background":
				nod.modulate=Color(0.8,0.8,0.8,1)
		$"../../winLose".scale=Vector2(0.6,0.6)
		$"../../winLose".texture=youLoseTexture
		$"../../winLose".modulate.a=0
		$"../../winLose".visible=true
		$"../../winLose/forWin".visible=false
		$"../../winLose/forLose".visible=true
		#$"../winLose".position=Vector2(185,370)
		#$"../winLose/home".position.x=-65
		#$"../winLose/Label2".position.x=-65
		#$"../winLose/next_retry".position.x=-65
		#$"../winLose/Label3".position.x=-65
		$"/root/GlobalSounds/lostSound".play()
	).set_delay(0.3)
	tween.tween_property($"../../winLose","modulate:a",winLoseAlpha,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.35)
	tween.tween_property($"../../winLose","scale",Vector2(0.9,0.9),0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.35)
	#print(tween.TRANS_CUBIC)
	#$"/root/GlobalSounds/lostSound".play()
