extends RigidBody2D
var holes:PackedVector2Array;
var polygonVert:PackedVector2Array;
var holeSize:float=11.28;
var timePassed=1;
@export var returnToPrev=false
@export var woodNum=0
@export var settingsVisible=false
var purpleCoinTexture=preload("res://photos/coins/purpleCoin.png")
var goldCoinTexture=preload("res://photos/coins/goldCoin.png")
var wonTexture=preload("res://photos/screens/won.png")
var wonAnimEntered=false
var vert:
	set(value):
		vert=value
		polygonVert.append(value)
var bindToUnfreeze=[]
var woodMadeTime
#var justMade=true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	woodMadeTime=Time.get_ticks_msec()
	var size=$Sprite2D.texture.get_size()*scale*Vector2(0.99,0.96);
	holes.sort()
	#size.y-=2
	@warning_ignore("unused_variable")
	var diffSize=3
	vert =Vector2(-size.x/2+2,6);
	vert =Vector2(-size.x/2+2,-6);
	vert =Vector2(-size.x/2+8,-size.y/2);
	for pos in holes:
		vert=Vector2(pos.x-0.001,-size.y/2);
		vert=Vector2(pos.x-0.001,-holeSize)
		for i in range(16):
			vert=pos+(vert-pos).rotated(-0.3925)
		vert.y = -size.y/2
	vert =Vector2(size.x/2-8,-size.y/2);
	vert =Vector2(size.x/2-2,-6);
	vert =Vector2(size.x/2-2,6);
	vert =Vector2(size.x/2-8,size.y/2);
	vert =Vector2(-size.x/2+8,size.y/2);
	$CollisionPolygon2D.set_polygon(polygonVert)
	$Timer.timeout.connect(unfreeze)
var last_pos: Vector2
var jitter_threshold := 1.5 # pixels per frame, tune this for your game



func _process(delta: float) -> void:
	
	if Globals.is_node_on_screen(self):
		visible=true
		set_physics_process(true)
		set_process(true)
		
	if !Globals.is_node_on_screen(self) and visible :
		Vibration.vibrate(80)
		if Globals.sounds:
			$woodCollision.volume_db=12 + Globals.increase_in_sound_volume
			$woodCollision.play()
			$"/root/GlobalSounds/woodFallSound".play()
		set_physics_process(false)
		gravity_scale=0
		visible=false
		freeze=true
		get_child(1).set_deferred("disabled",true)
		set_physics_process(false)
		var won=win()
		if !won:
			var posx=global_position.x
			if posx<0:
				posx=60
			elif posx>360:
				posx=300
			Globals.emitParticles(Vector2(posx,840),500,900,1.5,0.4,1,10,true)
			
		if won and !Globals.won:
			
			load_and_reset_player_attempts_data()
			#Globals.updateCoinNum()
			Analytics.log_level_complete(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,0,Globals.LevelType,Globals.attempt-1)
			Globals.save_data("levelNum",Globals.levelNum)
			Globals.won=true
			
			if is_inside_tree(): 
				await get_tree().create_timer(0.5).timeout
			if not is_instance_valid(self) or not is_inside_tree():
				return
			var tween = create_tween()
			tween.set_parallel(true)
			for nod in $"../../..".get_children():
				if nod!=$"../../../background" and nod!=$"../../../AnimationPlayer" and nod!=self:
					if nod!=$"../../../winLose" and nod!=null and nod!=$"../../../CPUParticles2D":
						nod.visible=false
			
			#for nod in $"../..".get_children():
				#if nod==$"../../toolContainer" or nod==$"../../Sprite2D" or nod ==$"../../timer" :
					#nod.visible=false
				#if nod==$"../../settingsIcon" or nod==$"../../toolSelected" or nod ==$"../../forTutorial" :
					#nod.visible=false
			$"../../../winLose".visible=true
			$"../../../winLose".texture=wonTexture
			#$"../../winLose".texture=load("res://Glowing _You Win_ Victory Display.png")
			
			$"../../../winLose".scale=Vector2(0.2,0.2)*4
			var winLoseAlpha=1
			$"../../../winLose".modulate.a=0
			#$"../../winLose".position=Vector2(180,370)
			#$"../../winLose/home".visible=false
			#$"../../winLose/Label2".visible=false
			#
			#$"../../winLose/2xRewards".visible=true
			#$"../../winLose/exit".visible=true
			$"../../../winLose/forLose".visible=false
			$"../../../winLose/forWin".visible=true
			sessionData.show_text_on_win()
			var level=Globals.levelNum[Globals.LevelType]
			level=int(level)
			if level==12 and Globals.LevelType==0:
				Globals.levelUnlocked[3]=true
				Globals.save_data("levelUnlocked",Globals.levelUnlocked)
				Analytics.log_unlock(3,"stage",0)
				Analytics.log_tutorial_complete()
			if(level%5==0 and (level>10  or  Globals.LevelType!=0)):
				$"../../../winLose/forWin/coin".texture=purpleCoinTexture
				$"../../../winLose/forWin/coin/Label".text="x"+str(Globals.levelCoinNum*Globals.coinMul)
				Globals.coinNum[0]+=Globals.levelCoinNum*Globals.coinMul
				Analytics.log_coins("purple_coin","win_screen_reward","source",Globals.levelCoinNum)
			else:
				$"../../../winLose/forWin/coin/Label".text="x"+str(Globals.levelCoinNum*Globals.coinMul)
				Globals.coinNum[1] += Globals.levelCoinNum * Globals.coinMul
				Analytics.log_coins("gold_coin","win_screen_reward","source",Globals.levelCoinNum)
			if(level%30==0):
				Globals.toolNum[1]+=1
				Analytics.log_tools("unscrew","win_screen_reward","source",1)
			elif(level%10==0):
				Globals.toolNum[0]+=1
				Analytics.log_tools("timer","win_screen_reward","source",1)
			elif(level%5==0):
				Globals.toolNum[2]+=1
				Analytics.log_tools("undo","win_screen_reward","source",1)
			Globals.updateToolNum()
			Globals.levelNum[Globals.LevelType]+=1
			Globals.save_data("levelNum",Globals.levelNum)
			Vibration.level_complete()
			$"/root/GlobalSounds/winSound".play()
			$"../../../winLose/forWin/2xRewards".modulate.a=0
			$"../../../winLose/forWin/nextNode".modulate.a=0
			$"../../../winLose/exit".modulate.a=0
			$"../../../winLose/forWin/coin".visible=true
			$"../../../CPUParticles2D".visible=true
			$"../../../background".modulate*=1.2
			Globals.emitParticles(Vector2(180,720),600,1200,1.5,0.4,1,80,true)
			tween.tween_property($"../../../winLose","modulate:a",winLoseAlpha,0.3).set_trans(tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tween.tween_property($"../../../winLose","scale",Vector2(0.9,0.9),0.3).set_trans(tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			if is_inside_tree(): 
				await get_tree().create_timer(0.5).timeout
			if not is_instance_valid(self) or not is_inside_tree():
				return
			var coinTexture=goldCoinTexture
			if(level%5==0 and (level>10  or Globals.LevelType!=0 )):
				coinTexture=purpleCoinTexture
			var coinParent=$"../../../winLose/forWin/coinsGenerator"
			Globals.coinFlyAnim(coinTexture,Vector2(180,680),coinParent,10,$"../../../winLose/forWin/coinContainer")
			var buttonTween=create_tween()
			buttonTween.set_parallel(true)
			buttonTween.tween_property($"../../../winLose/forWin/2xRewards","modulate:a",1,0.4)
			buttonTween.tween_property($"../../../winLose/forWin/nextNode","modulate:a",1,0.4).set_delay(0.8)
			buttonTween.tween_property($"../../../winLose/exit","modulate:a",1,0.4).set_delay(1.6)
	
	if returnToPrev:
		if !Globals.is_node_on_screen(self):
			print("sk")
		var tween =create_tween()
		tween.set_parallel(true)
		returnToPrev=false
		timePassed=0
	timePassed+=delta
	prevPos(delta)

func _physics_process(delta: float) -> void:
	prevVel=linear_velocity
	
	if Globals.is_node_on_screen(self) and visible :
		'''if settingsVisible:
			freeze=true
		else:
			if !Globals.toolSelected==2 :
				freeze=false'''
		var rot1=abs(rotation_degrees-90)
		var rot2=abs(rotation_degrees+90)
		if (rot1<4||rot2<4):
			var gravity=Vector2(mass*500,mass*5000)*delta/4
			#print(gravity)
			#print(gravity_scale)
			if(global_position.x<180):
				gravity=gravity*(-1)
			apply_central_force(gravity)
			
		#if linear_velocity.length()<0.1 and angular_velocity<0.5:
			#angular_velocity=0
			#linear_velocity=Vector2(0,0)
		if linear_velocity.length()<0.1 and angular_velocity<0.005 :
			var angle=90
			var rot=rotation_degrees
			
			if (abs(rot+angle))<1:
				if collidePair==[]:
					rotation_degrees=-angle
					angular_velocity=0
					linear_velocity=Vector2(0,0)
					
				#if (abs(rot+angle))>0.2:
					#print(abs(rot+angle))
			if (abs(rot-angle))<1:
				if collidePair==[]:
					rotation_degrees=angle
					angular_velocity=0
					linear_velocity=Vector2(0,0)
		#in below line there was 0.2 for angular_velocity
		if linear_velocity.length()<1 and angular_velocity<0.05 :
			var angleArr=[49.222229,0,180,24.3129]
			var rot=rotation_degrees
			
			#var ok=false
			#for angle in angleArr:
				#if abs(rot-angle)<0.1:
					#ok=true
				#if abs(rot+angle)<0.1:
					#ok=true
			#if !ok:
				#print(angular_velocity)
				#print(linear_velocity)
				#print(position.x)
				#print(position.y)
				#print(rotation_degrees)
			#var posxArr=[0,34.5,138,103.5,69]
			#var posyArr=[0,40,80,160,120]
			var posxArr=[0,36.5,73,109.5,146]
			var posyArr=[0,42,84,126,168]
			var posxArrDiff=[]
			var posyArrDiff=[]
			#print(position.x)
			#print(position.y-15.87)
			for posx in posxArr:
				posxArrDiff.append(abs(position.x-posx))
				posxArrDiff.append(abs(position.x+posx))
			for posy in posyArr:
				posyArrDiff.append(abs(position.y-posy-15.84687))
				posyArrDiff.append(abs(position.y+posy-15.84687))
			for posxDiff in posxArrDiff:
				if posxDiff<4:
					for posyDiff in posyArrDiff:
						if posyDiff<4:
							for angle in angleArr:
								if (abs(rot+angle))<4:
									if collidePair==[]:
										rotation_degrees=-1*angle
										angular_velocity=0
										linear_velocity=Vector2(0,0)
										break
									#if (abs(rot+angle))>0.2:
										#print(abs(rot+angle))
								if (abs(rot-angle))<4:
									if collidePair==[]:
										rotation_degrees=angle
										angular_velocity=0
										linear_velocity=Vector2(0,0)
										break
									#if (abs(rot-angle))>0.2:
										#print(abs(rot-angle))
			#if !ok:
				#print(rotation_degrees)
				#print("ajaj")
		if abs(angular_velocity)>2.0:
			angular_velocity*=2.0/abs(angular_velocity)
		if linear_velocity.length()>600:
			gravity_scale=0.25
		elif linear_velocity.length()>400:
			gravity_scale=0.4
		elif linear_velocity.length()>160 or abs(angular_velocity)>1.25:
			gravity_scale=0.45
		elif linear_velocity.length()>40 or abs(angular_velocity)>0.5:
			gravity_scale=0.6
		elif linear_velocity.length()<10 and abs(angular_velocity)<0.2:
			gravity_scale=0.5
		else:
			gravity_scale=0.45
			#print(linear_velocity.length())
		var shouldSlow=false
		if last_pos != null:
			var move_dist = global_position.distance_to(last_pos)
			if move_dist > jitter_threshold:
				shouldSlow=true
		last_pos = global_position
		for body in collidePair:
			if shouldSlow:
				#var gravVal=min(0.35,gravity_scale,15.0/Engine.physics_ticks_per_second)
				var remainingVelocityFraction=1-pow(120.0/Engine.physics_ticks_per_second,2)*delta
				body.linear_velocity*=remainingVelocityFraction
				body.angular_velocity*=remainingVelocityFraction
				linear_velocity*=remainingVelocityFraction
				angular_velocity*=remainingVelocityFraction
				if !body in collidePairDone:
					collidePairDone.append(body)
					#body.gravity_scale=gravVal
					#gravity_scale=gravVal
					print("hi")
					create_tween().tween_callback(func():
						collidePair.erase(body)
						collidePairDone.erase(body)).set_delay(3.0/Engine.physics_ticks_per_second)
					print("hello")
		gravity_scale*=1
		
		if Engine.physics_ticks_per_second==60.0:
			gravity_scale*=sqrt(gravity_scale)*0.8
		elif Engine.physics_ticks_per_second==75.0:
			gravity_scale*=sqrt(gravity_scale)*1
		elif Engine.physics_ticks_per_second==90.0:
			gravity_scale*=sqrt(gravity_scale)*1.1
		elif Engine.physics_ticks_per_second>=120.0:
			gravity_scale*=sqrt(gravity_scale)*1.2
		#elif Engine.physics_ticks_per_second==150.0:
			#gravity_scale=sqrt(gravity_scale)*1.2
		#elif Engine.physics_ticks_per_second==180.0:
			#gravity_scale=sqrt(gravity_scale)*1.2
		#print(Engine.physics_ticks_per_second)
		if Globals.levelNum[0]<=3:
			if linear_velocity.length()>400:
				gravity_scale*=1.45
			else:
				gravity_scale*=1.2
		
	elif(abs(rotation_degrees)<0.1):
		print(linear_velocity)
		print(angular_velocity)
	
func prevPos(delta):
	if(timePassed<0.5-delta):
		if !Globals.is_node_on_screen(self):
			print(global_position)
		global_position=global_position+(Globals.data[len(Globals.data)-1][1][0][woodNum]-global_position)/(0.5-timePassed)*delta
		global_rotation=global_rotation+(Globals.data[len(Globals.data)-1][1][1][woodNum]-global_rotation)/(0.5-timePassed)*delta

func win():
	for wood in $"..".get_children():
		if Globals.is_node_on_screen(wood):
			return false
	return true

var collided =[]
var collidePair=[]
var collidePairDone=[]
func unfreeze(body):
	collidePair.erase(body)

var prevVel=Vector2(0,0)
var timeOfPrevCollision=Time.get_ticks_msec()
func _on_body_entered(body: Node) -> void:
	if body.get_parent()==get_parent() || body.get_parent()==$"../../../screwContainer":
		if !freeze and (Time.get_ticks_msec()-woodMadeTime)>240 :
			var dir =body.position.direction_to(position)
			var dist = (body.position-position).length()
			@warning_ignore("unused_variable")
			var speed =linear_velocity.length()
			var speedChange=(prevVel-linear_velocity).length()
			if body not in collided and dist>10 and speedChange>20:
				if body.get_parent()==get_parent():
					if body not in collidePair:
						collidePair.append(body)
				var rot=abs(int((atan(dir.y/dir.x)*180/3.14)-rotation_degrees))%180
				if rot>5 and 180-rot>5 and (Time.get_ticks_msec()-timeOfPrevCollision)>200  and (Time.get_ticks_msec()-woodMadeTime)>240:
					if Globals.sounds: 
						$woodCollision.volume_db=-20+6*log(speedChange) + Globals.increase_in_sound_volume
						$woodCollision.pitch_scale=randf_range(0.5,0.7)
						$woodCollision.play()
					timeOfPrevCollision=Time.get_ticks_msec()
					Vibration.wood_impact(2*pow(speedChange,0.5)-8)
					collided.append(body)
	
func _on_body_exited(body: Node) -> void:
	if body in collided and linear_velocity.length()>10:
		collided.erase(body)

func glow():
	@warning_ignore("shadowed_variable")
	var glow = $"../../../glow"
	glow.color = Color(1.0, 0.9, 0.84, 0.05)
	
	var matGlow = CanvasItemMaterial.new()
	matGlow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = matGlow
	glow.visible=true

const SAVE_PATH := "user://attempt_state.save"

func load_and_reset_player_attempts_data():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		var data = file.get_as_text()
		file.close()
		var json=JSON.new()
		@warning_ignore("unused_variable")
		var parse_data =json.parse(data)
		var read_data =json.data
		
		# Write the data
		read_data["attempts"][Globals.LevelType]=1
		var write_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		var write_data = {
			"attempts":read_data["attempts"]
			}
		write_file.store_line(JSON.stringify(write_data))
		write_file.close()
		print(read_data)
