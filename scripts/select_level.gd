extends Node2D
var swipe=false;
var prevPos=Vector2();
var direction=Vector2(0,0);
var slideSpeed=60;
var slide=false
var fontScene=("res://scenes/selectFont.tscn")
var beforeScene=("res://scenes/beforeGame.tscn")
var gameScene=("res://scenes/gameArea.tscn")
var xMin
var numOfLevel
var exchangeLevel=[0,3,4,1,-1,-1]
var inverseLevel=[0,3,-1,1,2,-1]
var realLevelType
var inOrderLevelType

func toneGlow():
	var colorRects=[$CanvasLayer2/tone,$CanvasLayer2/vignette,$CanvasLayer2/glow]
	
	var tone=$CanvasLayer2/tone
	tone.color = Color(1.0, 0.93, 0.84, 0.18) # warm caramel tone
	
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	
	var viewport_size = get_viewport_rect().size
	
	for colorRect in colorRects:
		colorRect.size = viewport_size
		colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
	
func _ready() -> void:
	toneGlow()
	realLevelType=Globals.LevelType
	inOrderLevelType=inverseLevel[realLevelType]
	numOfLevel=$CanvasLayer2/choices/levelPhotoHBox.get_child_count()
	xMin=($CanvasLayer2/choices/levelPhotoHBox.get_child_count()-1)*(-225)
	Globals.updateCoinNum()
	for j in len(exchangeLevel):
		var i=inverseLevel[j]
		if i!=-1:
			if Globals.levelUnlocked[j] or Globals.unlockAllLevels:
				var iNodes = $CanvasLayer2/choices/levelPhotoHBox.get_child(i)
				for nod in iNodes.get_children():
					if nod!=iNodes.get_node("Shadow") and nod!=iNodes.get_node("name") and nod!=iNodes.get_node("TextureRect"):
						nod.visible=false
	$CanvasLayer2/choices.position.x-=inOrderLevelType*225
	UrgentBadge.stageBadgeShownTime=Time.get_unix_time_from_system()
	UrgentBadge.save_player_data()


func _on_level_back_pressed() -> void:
	if Globals.levelUnlocked[realLevelType] or Globals.unlockAllLevels:
		Globals.LevelType=realLevelType
	Analytics.log_button_pressed("back","stage_screen")
	TransitionLayer.trans(beforeScene,self)

func _on_level_play_pressed() -> void:
	if Globals.levelUnlocked[realLevelType] or Globals.unlockAllLevels:
		Globals.LevelType=realLevelType
		Analytics.log_button_pressed("play","stage_screen")
		TransitionLayer.trans(gameScene,self)
	else:
		Analytics.log_button_pressed("unlock","stage_screen")
		unlock()

func _on_level_font_pressed() -> void:
	if Globals.levelUnlocked[realLevelType] or Globals.unlockAllLevels:
		Globals.LevelType=realLevelType
		Analytics.log_button_pressed("theme","stage_screen")
		TransitionLayer.trans(fontScene,self)
	else:
		Analytics.log_button_pressed("theme_with_stage_locked","stage_screen")
		unlock()

func unlock():
	var coinReq=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderLevelType).get_node("coin").get_node("Label").text
	print(coinReq)
	if !Globals.levelUnlocked[realLevelType] and !Globals.unlockAllLevels:
		$unlockScreen.visible=true
		$unlockScreen/sprite.scale=Vector2(1,1)
		$unlockScreen/sprite.texture=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderLevelType).get_node("TextureRect").texture
		$unlockScreen/unlockScreen/button/coin/Label.text=coinReq
		$unlockScreen/Label.text=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderLevelType).get_node("name").text
		

func _on_gui_input(del):
	if Input.is_action_pressed("left") and !$unlockScreen.visible:
		if(swipe):
			direction =(get_global_mouse_position()-prevPos) ;
			$CanvasLayer2/choices.position.x+= direction.x*del*slideSpeed;
		swipe=true
		prevPos=get_global_mouse_position();
		
	if Input.is_action_just_released("left") :
		swipe=false
		slide=true
		

func slide_after(del):
	var absx=abs(direction.x)
	var delSpeed=del*slideSpeed
	direction.x-=sign(direction.x)*delSpeed
	if(direction.x>60):
		direction.x=60
	elif(direction.x<-60):
		direction.x=-60
	$CanvasLayer2/choices.position.x+= direction.x*delSpeed;
	if(absx<delSpeed):
		#slide=false
		var dist=int($CanvasLayer2/choices.position.x-xMin)%225
		direction.x=-1*dist
		if(direction.x<-112):
			direction.x+=225
		if(abs(direction.x)<5):
			direction.x=0
		else:
			direction.x=sign(direction.x)*sqrt(abs(direction.x)*2)
	if($CanvasLayer2/choices.position.x>0):
		var dist=$CanvasLayer2/choices.position.x
		direction.x=-1*sqrt(dist*2)
	if($CanvasLayer2/choices.position.x<xMin):
		var dist=xMin-$CanvasLayer2/choices.position.x
		direction.x=sqrt(dist*2)
		

func _process(delta):
	@warning_ignore("integer_division")
	var roundedDist=roundi(-1*$CanvasLayer2/choices.position.x+90)/225
	if roundedDist<numOfLevel and roundedDist>=0:
		@warning_ignore("integer_division")
		inOrderLevelType=roundi(-1*$CanvasLayer2/choices.position.x+90)/225
		realLevelType=exchangeLevel[inOrderLevelType]
		for i in numOfLevel:
			var posDiff=abs($CanvasLayer2/choices/levelPhotoHBox.get_child(i).global_position.x+$CanvasLayer2/choices/levelPhotoHBox.get_child(i).scale.x*180*0.5-180)+1
			if posDiff<360:
				$CanvasLayer2/choices/levelPhotoHBox.get_child(i).scale=(Vector2(1.4,1.4)-Vector2(0.4,0.4)*(posDiff/225))
				$CanvasLayer2/choices/levelPhotoHBox.get_child(i).position=Vector2(450*i,0)-Vector2(72,160)*(1-posDiff/225)
				$CanvasLayer2/choices/levelPhotoHBox.get_child(i).self_modulate=Color(1,1,1,1)-Color(0.3,0.3,0.3,0.5)*(posDiff/225)
		
	if Globals.levelUnlocked[realLevelType] or Globals.unlockAllLevels:
		$CanvasLayer2/buttonHBox/play.text="PLAY"
	else:
		$CanvasLayer2/buttonHBox/play.text="UNLOCK"
	
	_on_gui_input(delta)
	if(slide):
		slide_after(delta)
	


func _on_unlock_screen_use_coin_pressed() -> void:
	var coinReq=int($CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderLevelType).get_node("coin").get_node("Label").text)
	Analytics.log_unlock(realLevelType,"stage",coinReq)
	Globals.levelUnlocked[realLevelType]=true
	$CanvasLayer2/buttonHBox/play.text="PLAY"
	Globals.updateCoinNum()
	Globals.save_data("levelUnlocked",Globals.levelUnlocked)
	for nod in $CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderLevelType).get_children():
		var unlockedNode=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderLevelType)
		if nod!= unlockedNode.get_node("Shadow") and nod!= unlockedNode.get_node("name") and nod != unlockedNode.get_node("TextureRect"):
			nod.visible=false
	print(Globals.levelUnlocked)
