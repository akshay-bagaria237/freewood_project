extends Node2D
var beforeScene=("res://scenes/beforeGame.tscn")
var levelScene=("res://scenes/selectLevel.tscn")
var gameScene=("res://scenes/gameArea.tscn")
var xMin
var noOfFont=8
var exchangeFont=[0,5,1,3,4,2,7,6]
var inverseFont=[0,2,5,3,4,1,7,6]
var realFont
var inOrderFont

func on_font_back_pressed() -> void:
	if Globals.fontUnlocked[realFont] or Globals.unlockAllFonts:
		Globals.font=realFont
	Analytics.log_button_pressed("back","theme_screen")
	TransitionLayer.trans(beforeScene,self)
	
func on_font_play_pressed() -> void:
	if Globals.fontUnlocked[realFont] or Globals.unlockAllFonts:
		Globals.font=realFont
		Analytics.log_button_pressed("play","theme_screen")
		TransitionLayer.trans(gameScene,self)
	else:
		Analytics.log_button_pressed("unlock","theme_screen")
		unlock()
	
func on_font_level_pressed() -> void:
	if Globals.fontUnlocked[realFont] or Globals.unlockAllFonts:
		Globals.font=realFont
		if Globals.levelNum[0]>=20:
			Analytics.log_button_pressed("stage","theme_screen")
			TransitionLayer.trans(levelScene,self)
	else:
		Analytics.log_button_pressed("stage_with_theme_locked","theme_screen")
		unlock()


func _on_font_stage_locked_pressed() -> void:
	Globals.deniedAnim($CanvasLayer2/buttonHBox/stageLocked)

func unlock():
	var coinReq=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderFont).get_node("coin").get_node("Label").text
	if !Globals.fontUnlocked[realFont] and !Globals.unlockAllFonts:
		$unlockScreen.visible=true
		$unlockScreen/sprite.scale=Vector2(1,1)
		$unlockScreen/sprite.texture=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderFont).get_node("TextureRect").texture
		$unlockScreen/unlockScreen/button/coin/Label.text=coinReq
		$unlockScreen/Label.text=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderFont).get_node("name").text
	

var swipe=false;
var prevPos=Vector2();
var direction=Vector2(0,0);
var slideSpeed=40;
var slide=false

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
	Globals.stage_lock()
	realFont=Globals.font
	inOrderFont=inverseFont[realFont]
	Globals.updateCoinNum()
	xMin=($CanvasLayer2/choices/levelPhotoHBox.get_child_count()-1)*(-225)
	for j in noOfFont:
		var i=inverseFont[j]
		if Globals.fontUnlocked[j] or Globals.unlockAllFonts:
			var iNodes = $CanvasLayer2/choices/levelPhotoHBox.get_child(i)
			for nod in iNodes.get_children():
				if nod!=iNodes.get_node("Shadow") and nod!=iNodes.get_node("name") and nod!=iNodes.get_node("TextureRect"):
					nod.visible=false
				
		$CanvasLayer2/choices/levelPhotoHBox.get_child(i).position=Vector2(450*i,0)
	$CanvasLayer2/choices.position.x-=inOrderFont*225
	UrgentBadge.themeBadgeShownTime=Time.get_unix_time_from_system()
	UrgentBadge.save_player_data()
	
	
func _process(delta):
	@warning_ignore("integer_division")
	var roundedDist=roundi(-1*$CanvasLayer2/choices.position.x+90)/225
	if roundedDist<noOfFont and roundedDist>=0:
		inOrderFont=roundedDist
		for i in noOfFont:
			var posDiff=abs($CanvasLayer2/choices/levelPhotoHBox.get_child(i).global_position.x+$CanvasLayer2/choices/levelPhotoHBox.get_child(i).scale.x*180*0.5-180)+1
			if posDiff<360:
				$CanvasLayer2/choices/levelPhotoHBox.get_child(i).scale=Vector2(1.4,1.4)-Vector2(0.4,0.4)*(posDiff/225)
				$CanvasLayer2/choices/levelPhotoHBox.get_child(i).position=Vector2(450*i,0)-Vector2(72,160)*(1-posDiff/225)
				$CanvasLayer2/choices/levelPhotoHBox.get_child(i).self_modulate=Color(1,1,1,1)-Color(0.3,0.3,0.3,0.5)*(posDiff/225)
		realFont=exchangeFont[inOrderFont]
	if Globals.fontUnlocked[realFont] or Globals.unlockAllFonts:
		$CanvasLayer2/buttonHBox/play.text="PLAY"
	else:
		$CanvasLayer2/buttonHBox/play.text="UNLOCK"
	_on_gui_input(delta)
	if(slide):
		slide_after(delta)


func _on_unlock_screen_use_coin_pressed() -> void:
	var coinReq=int($CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderFont).get_node("coin").get_node("Label").text)
	Analytics.log_unlock(realFont,"theme",coinReq)
	Globals.fontUnlocked[realFont]=true
	$CanvasLayer2/buttonHBox/play.text="PLAY"
	Globals.updateCoinNum()
	Globals.save_data("fontUnlocked",Globals.fontUnlocked)
	for nod in $CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderFont).get_children():
		var unlockedNode=$CanvasLayer2/choices/levelPhotoHBox.get_child(inOrderFont)
		if nod!= unlockedNode.get_node("Shadow") and nod!= unlockedNode.get_node("name") and nod != unlockedNode.get_node("TextureRect"):
			nod.visible=false
	print(Globals.fontUnlocked)
