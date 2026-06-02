extends StaticBody2D

var canMoveScrew=true
var canAnimate=true
var canReverseAnimate=false
var screwNum
var tween=null
var screwRotDown=-0.25*PI
var screwRotUp=9.25*PI
var screwUpTime=0.3
var screwDownTime=0.2
var screwUpThreadPos=Vector2(0,-28)
var screwUpPos=Vector2(0,-60)
func _ready() -> void:
	$collShape.shape.radius=21.017
	for i in self.get_parent().get_child_count():
		if(self== self.get_parent().get_child(i)):
			screwNum=i
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	if screwUpPos==$Sprite2D.position and screwUpThreadPos==$Sprite2D2.position and Globals.screwUp==-1:
		Globals.screwUp=screwNum
	if Input.is_action_just_pressed("left") and get_global_mouse_position().distance_to(global_position)<30 :
		canMoveScrew=true
		if Globals.rectChanging:
			canMoveScrew=false
		if Globals.LevelType==1:
			if global_position.x-$"../../ColorRect".position.x>0 and global_position.x-$"../../ColorRect".position.x<$"../../ColorRect".size.x:
				canMoveScrew=false
				Vibration.vibrate_invalid()
				$"/root/GlobalSounds/invalid".volume_db=18 + Globals.increase_in_sound_volume
				$"/root/GlobalSounds/invalid".play()
		elif Globals.LevelType==3:
			if global_position.x-$"../../ColorRect2".position.x>0 and global_position.x-$"../../ColorRect2".position.x<$"../../ColorRect2".size.x:
				canMoveScrew=false
				Vibration.vibrate_invalid()
				$"/root/GlobalSounds/invalid".volume_db=18 + Globals.increase_in_sound_volume
				$"/root/GlobalSounds/invalid".play()
		elif Globals.LevelType==5:
			for bomb in $"../../whiteHoleContainer".get_children():
				if bomb.timeInSec==0:
					canMoveScrew=false
		if Globals.tutorial and (global_position!=$"../../SpotLight".position or Color(1,1,1,0.65)!=$"../../SpotLight".modulate or  get_global_mouse_position().distance_to(global_position)>24 ):
			canMoveScrew=false
			Vibration.vibrate_invalid()
			$"/root/GlobalSounds/invalid".volume_db=6 + Globals.increase_in_sound_volume
			$"/root/GlobalSounds/invalid".play()
		if Globals.isStopped[screwNum]==true:
			canMoveScrew=false
			Vibration.vibrate_invalid()
			$"/root/GlobalSounds/invalid".volume_db=18 + Globals.increase_in_sound_volume
			$"/root/GlobalSounds/invalid".play()
		if $"../../toolSelected".visible or $"../../winLose".visible :
			canMoveScrew=false
		print("canMoveScrew ",canMoveScrew)
		if canMoveScrew:
			print("toolSelected ",Globals.toolSelected)
			if Globals.toolSelected==1:
				print("removeScrewSelected ",Globals.removeScrewSelected)
				print("won ",Globals.won)
				if Globals.removeScrewSelected and !Globals.won:
					var labelPanel=$"../../forTutorial"
					var colorRect=$"../../fullScreenColorRect"
					var prevColor=colorRect.color
					var prevAlpha=1
					@warning_ignore("shadowed_variable")
					var tween=$"../../toolContainer/removeScrew".create_tween()
					tween.set_parallel(true)
					tween.tween_property(colorRect,"color:a",0,0.06).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
					tween.tween_property(labelPanel,"modulate:a",0,0.04).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
					
					tween.tween_callback(func():
						Globals.updateToolNum()
						labelPanel.visible=false
						colorRect.visible=false
						labelPanel.modulate.a=prevAlpha
						colorRect.color=prevColor
						Globals.toolSelected=-1
						Globals.removeScrewSelected=false
						Globals.data=[]
					).set_delay(0.1)
					Vibration.vibrate(150)
					$"/root/GlobalSounds/removeScrew".play()
					Globals.emitParticles(global_position,100,250,0.4,0.6,0.8,20,true)
					visible=false
					position=Vector2(10000*screwNum,10000)
			elif !Globals.settingsSelected and Globals.toolSelected==-1:
				
				if canAnimate :
					canAnimate=false
					canReverseAnimate=false
					if($"/root/Globals".screwUp !=-1):
						var screwUp= self.get_parent().get_child($"/root/Globals".screwUp)
						if(screwUp.canReverseAnimate):
							screwUp.canReverseAnimate=false
							screwUp.canAnimate=false
							$"/root/Globals".screwUp=screwNum
							tween = create_tween()
							Globals.tween=tween
							Globals.tweenNum=screwNum
							tween.set_parallel(true)
							tween.set_trans(Tween.TRANS_SINE)
							tween.set_ease(Tween.EASE_IN_OUT)
							tween.tween_property(screwUp.get_child(2),"rotation",screwRotDown,screwDownTime)
							tween.tween_property(screwUp.get_child(1),"position",screwUp.get_child(1).position-screwUpThreadPos,screwDownTime)
							tween.tween_property(screwUp.get_child(2),"position", Vector2(0,0),screwDownTime)
							tween.tween_property($Sprite2D,"rotation",screwRotUp,screwUpTime)
							tween.tween_property($Sprite2D2,"position",screwUpThreadPos,screwUpTime)
							tween.tween_property($Sprite2D,"position", screwUpPos,screwUpTime)
							Vibration.up_screw(screwUpTime)
							$"/root/GlobalSounds/screwSound".play()
							$"/root/GlobalSounds/screwTap".play()
							$Sprite2D2.visible=true
							screwUp.get_child(1).visible=true
							await create_tween().tween_interval(screwDownTime).finished
							if not is_instance_valid(self) or not is_inside_tree():
								return
							screwUp.get_child(2).rotation=screwRotDown
							screwUp.get_child(1).position=Vector2(0,0)
							screwUp.get_child(2).position=Vector2(0,0)
							screwUp.get_child(1).visible=false
							
							await create_tween().tween_interval(screwUpTime-screwDownTime).finished
							
							$"/root/GlobalSounds/screwSound".stop()
							canReverseAnimate=true
							screwUp.canAnimate=true
						else:
							canAnimate=true
					else:
						
						$"/root/Globals".screwUp=screwNum
						tween = create_tween()
						Globals.tween=tween
						Globals.tweenNum=screwNum
						tween.set_parallel(true)
						tween.set_trans(Tween.TRANS_SINE)
						tween.set_ease(Tween.EASE_IN_OUT)
						tween.tween_property($Sprite2D,"rotation",screwRotUp,screwUpTime)
						tween.tween_property($Sprite2D2,"position",screwUpThreadPos,screwUpTime)
						tween.tween_property($Sprite2D,"position", screwUpPos,screwUpTime)
						Vibration.up_screw(screwUpTime)
						$"/root/GlobalSounds/screwSound".play()
						$"/root/GlobalSounds/screwTap".play()
						$Sprite2D2.visible=true
						await create_tween().tween_interval(screwUpTime).finished
						canReverseAnimate=true
						$"/root/GlobalSounds/screwSound".stop()
						
				elif canReverseAnimate:
					$"/root/Globals".screwUp=-1
					tween = create_tween()
					Globals.tween=tween
					Globals.tweenNum=screwNum
					tween.set_parallel(true)
					tween.set_trans(Tween.TRANS_SINE)
					tween.set_ease(Tween.EASE_IN_OUT)
					tween.tween_property($Sprite2D,"rotation",screwRotDown,screwDownTime)
					tween.tween_property($Sprite2D2,"position",Vector2(0,0),screwDownTime)
					tween.tween_property($Sprite2D,"position", Vector2(0,0),screwDownTime)
					Vibration.down_screw(screwDownTime)
					canReverseAnimate=false
					$"/root/GlobalSounds/screwSound".play()
					$Sprite2D2.visible=true
					await create_tween().tween_interval(screwDownTime).finished
					$"/root/GlobalSounds/screwSound".stop()
					canAnimate=true
					if not is_instance_valid(self) or not is_inside_tree():
						return
					$Sprite2D2.visible=false
					
				
