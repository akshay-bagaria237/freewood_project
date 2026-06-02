extends Node2D

var move=true
var canPressHole=true
@export var adHole=false
var adHoleNum=-1
func _ready():
	AdManager.ad_hole_rewarded.connect(_on_ad_hole_rewarded)
	if adHole:
		$more.visible=true
	#if Globals.LevelType==2:
	$WhiteHole.visible=true
	if get_parent()==$"../../extraHoleContainer":
		for num in get_parent().get_child_count():
			if self== get_parent().get_child(num):
				adHoleNum=num
				

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	var maxMouseDist=25
	if Globals.tutorial and (global_position!=$"../../SpotLight".position or Color(1,1,1,0.65)!=$"../../SpotLight".modulate ):
		maxMouseDist=24
	if Input.is_action_just_pressed("left") and get_global_mouse_position().distance_to(global_position)<maxMouseDist and Globals.toolSelected==-1 and !Globals.settingsSelected :
		canPressHole=true
		if Globals.LevelType==1:
			if global_position.x-$"../../ColorRect".position.x>0 and global_position.x-$"../../ColorRect".position.x<$"../../ColorRect".size.x:
				canPressHole=false
				Vibration.vibrate_invalid()
				$"/root/GlobalSounds/invalid".volume_db=18 + Globals.increase_in_sound_volume
				$"/root/GlobalSounds/invalid".play()
		elif Globals.LevelType==3:
			if global_position.x-$"../../ColorRect2".position.x>0 and global_position.x-$"../../ColorRect2".position.x<$"../../ColorRect2".size.x:
				canPressHole=false
				Vibration.vibrate_invalid()
				$"/root/GlobalSounds/invalid".volume_db=18 + Globals.increase_in_sound_volume
				$"/root/GlobalSounds/invalid".play()
		elif Globals.LevelType==5:
			for bomb in $"../../whiteHoleContainer".get_children():
				if bomb.timeInSec==0:
					canPressHole=false
		if Globals.tutorial and (global_position!=$"../../SpotLight".position or Color(1,1,1,0.65)!=$"../../SpotLight".modulate ):
			canPressHole=false
			Vibration.vibrate_invalid()
			$"/root/GlobalSounds/invalid".volume_db=6 + Globals.increase_in_sound_volume
			$"/root/GlobalSounds/invalid".play()
		if $"../../toolSelected".visible or $"../../winLose".visible :
			canPressHole=false
		
		if !adHole and canPressHole:
			#print("hhy")
			if(Globals.screwUp!=-1):
				#print("djfj")
				move =true
				for screw in $"../../screwContainer".get_children():
					if(screw.position==position):
						move=false
						break
				if move:
					var noObs =true
					#var rayArr=[$RayCast2D,$RayCast2D2,$RayCast2D3,$RayCast2D4,$RayCast2D5,$RayCast2D6,$RayCast2D7,$RayCast2D8]
					#for ray in rayArr:
						#ray.force_raycast_update()
						#if(ray.is_colliding()):
							#noObs=false
					var shape =$ShapeCast2D
					shape.force_shapecast_update()
					if shape.is_colliding():
						noObs=false
					if(noObs):
						if Globals.LevelType==5:
							Globals.isBomb[Globals.screwUp]=false
						var screwPosArr=[]
						var woodPosArr=[]
						var woodRotArr=[]
						for screw in $"../../screwContainer".get_children():
							screwPosArr.append(screw.position)
						for wood in $"../../woodContainer/scaleWoodContainer".get_children():
							woodPosArr.append(wood.global_position)
							woodRotArr.append(wood.global_rotation)
						Globals.data.append([screwPosArr,[woodPosArr,woodRotArr]])
						var screwToMove=$"../../screwContainer".get_child(Globals.screwUp)
						screwToMove.canReverseAnimate=false
						if Globals.tween!=null and Globals.tweenNum==Globals.screwUp:
							#print(Globals.tweenNum)
							#print(Globals.screwUp)
							Globals.tween.kill()
						var tween = screwToMove.create_tween()
						tween.set_trans(Tween.TRANS_SINE)
						tween.set_ease(Tween.EASE_IN_OUT)
						tween.set_parallel(true)
						var tweenTime=0.2
						tween.tween_property(screwToMove,"position",position,tweenTime)
						tween.tween_property(screwToMove.get_child(1),"position", Vector2(0,0),tweenTime)
						tween.tween_property(screwToMove.get_child(2),"position", Vector2(0,0),tweenTime)
						screwToMove.get_child(2).rotation_degrees=45
						screwToMove.get_child(0).set_deferred("disabled",true)
						screwToMove.get_child(1).visible=true
						Vibration.screw_moved_to_new_hole(tweenTime)
						$"/root/GlobalSounds/screwSound".play()
						tween.tween_callback(func():
							$"/root/GlobalSounds/screwTap".play()
							$"/root/GlobalSounds/screwSound".stop()).set_delay(0.17)
						var t=0.15
						woodFreeze(true)
						await $"../../screwContainer".create_tween().tween_interval(t).finished
						woodFreeze(false)
						await $"../../screwContainer".create_tween().tween_interval(tweenTime-t).finished
						if not is_instance_valid(self) or not is_inside_tree():
							return
						screwToMove.get_child(1).visible=false
						screwToMove.get_child(1).position=Vector2(0,0)
						screwToMove.get_child(2).position=Vector2(0,0)
						screwToMove.position=position
						
						
						screwToMove.get_child(0).set_deferred("disabled",false)
						screwToMove.canAnimate=true
						Globals.screwUp=-1
						
						if Globals.LevelType==3:
							
							$"../../AnimationPlayer".play_backwards("changeColorRect2ToBlack")
							Globals.rectChanging=true
							await $"../../AnimationPlayer".animation_finished
							if not is_instance_valid(self) or not is_inside_tree():
								return
							$"../../ColorRect2".position.x=360-$"../../ColorRect2".position.x-$"../../ColorRect2".size.x
							$"../../AnimationPlayer".play("changeColorRect2ToBlack")
							Globals.rectChanging=false
							await $"../../AnimationPlayer".animation_finished
							
							#tween3.tween_property(rec,"color",Vector4(21,21,21,230)/255,2)
		elif adHole and canPressHole:
			if !Globals.tutorial:
				AdManager.adHoleNum=adHoleNum
				AdManager.show_rewarded("ad_hole")
				$"/root/GlobalSounds/bubbleClick".play()
				Vibration.vibrate_short()

func _on_ad_hole_rewarded():
	print("AdManager.adHoleNum ",AdManager.adHoleNum)
	print("adHoleNum ",adHoleNum)
	if AdManager.adHoleNum==adHoleNum:
		$more.visible=false
		adHole=false
		print("moreVisible ",$more.visible)
		print("adHole ",adHole)

func woodFreeze(shouldFreeze):
	for wood in $"/root/GameArea/woodContainer/scaleWoodContainer".get_children():
		var rot =wood.rotation_degrees
		var arr=[]
		var angleArr=[49.222,0,90,180]
		for angle in angleArr:
			arr.append(abs(rot+angle))
			arr.append(abs(rot-angle))
		for rotDiff in arr:
			if rotDiff<0.1 and wood.global_position.y<600 :
				wood.freeze=shouldFreeze
			if !shouldFreeze and Globals.is_node_on_screen(wood):
				wood.freeze=shouldFreeze
func _on_more_pressed() -> void:
	if !Globals.tutorial:
		AdManager.adHoleNum=adHoleNum
		AdManager.show_rewarded("ad_hole")
		$"/root/GlobalSounds/bubbleClick".play()
		Vibration.vibrate_short()
		
