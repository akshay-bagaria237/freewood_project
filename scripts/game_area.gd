extends Node2D
class_name gameArea
var screw:PackedScene = preload("res://scenes/screw.tscn")
var hole:PackedScene =preload("res://scenes/hole.tscn")
var wood:PackedScene=preload("res://scenes/wood.tscn")
var whiteCircle= preload("res://scenes/white_circle.tscn")
var whiteCircleTexture=preload("res://photos/screens/bomb.png")
var realPosArr=[]
var width =60
var height =80
var rangei=5
var rangej=5
var timex:float
var timeRem
var num=0
var prevScrewPos
var screwPositions=[]
const SAVE_PATH := "user://attempt_state.save"

func checkAttemptsInReady() -> void:
	if !FileAccess.file_exists(SAVE_PATH):
		var data = {
			"attempts":[1,1,1,1,1,1,1,1,1]
		}
		var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_line(JSON.stringify(data))
		file.close()
	load_and_save_player_attempts_data()

func load_and_save_player_attempts_data():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		var data = file.get_as_text()
		file.close()
		var json=JSON.new()
		@warning_ignore("unused_variable")
		var parse_data =json.parse(data)
		var read_data =json.data
		#print(read_data)
		Globals.attempt=read_data["attempts"][Globals.LevelType]
		
		# Write the data
		read_data["attempts"][Globals.LevelType]+=1
		var write_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		var write_data = {
			"attempts":read_data["attempts"]
			}
		write_file.store_line(JSON.stringify(write_data))
		write_file.close()
		#print(read_data)

	
# Called when the node enters the scene tree for the first time.
func get_nodes_at_point(point: Vector2) -> Array:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collide_with_areas = true
	query.collide_with_bodies = true

	# Perform the query
	var results = space_state.intersect_point(query)
	var nodes = []

	for result in results:
		if result.has("collider"):
			nodes.append(result.collider)

	return nodes

func chooseDesign(designs,numOfDesigns):
	var notAllowedDesigns=[50,51,120,121,160,180,220,330]
	var designArr=[]
	var sum=0
	var sumArr=[]
	for des in designs:
		sum+=roundi(sqrt(len(des)))
		sumArr.append(sum)
	while (len(designArr)<numOfDesigns):
		var pres=false
		var i = randi_range(0,sum-1)
		for s in len(sumArr):
			if sumArr[s]>i:
				i=s
				break
		if i>=len(sumArr):
			i = randi_range(0,len(sumArr)-1)
		for des in designArr:
			if des==i:
				pres=true
		for des in notAllowedDesigns:
			if des==designs[i][0]:
				pres=true
		print(i)
		if(!pres):
			designArr.append(i)
	for j in len(designArr):
		var presentDesign=designs[designArr[j]][randi_range(0,len(designs[designArr[j]])-1)]
		if presentDesign in notAllowedDesigns:
			presentDesign=designs[designArr[j]][0]
		designArr[j]=presentDesign
	return designArr
	
func randLevel(levelNum):
	
	#var designs0 = [[10],[20,21],[30],[40],[50,51,110,111,120,121],[60,130,131,140,141],[70],[80],[90],[100],[150],[160],[170],[180]]
	#var designs1 = [[10],[20,21],[40],[60,130,131,140,141],[70],[80],[150],[170],[180]]
	#var designs2 = [[20,21],[30],[40],[90],[100],[150],[170],[180]]
	#var designs3 = [[10],[30],[60,130,131,140,141],[70],[80],[160],[170],[180]]
	#var designs4 = [[10],[20,21],[50,51,110,111,120,121],[60,130,131,140,141],[70],[80],[90],[100],[160]]
	#var designs5 = [[10],[50,51,110,111,120,121],[70],[80],[150],[160],[170],[180]]
	#var designs6 = [[21],[121],[60,130,131,141],[70],[80],[170],[180]]
	#var designs7 = [[21],[40],[111],[60,131,140,141],[70],[80],[170],[180]]
	#var designs8 = [[21],[30],[40],[51,110,111,121],[60,130,131,141],[70],[80],[100],[160]]
	#var designs9 = [[21],[30],[51,111,120,121],[60,131,140,141],[70],[80],[90],[160]]
	#var designs10 = [[20,21],[30],[40],[50,51,110,111,120,121],[90],[100],[160]]
	#var designs11 = [[10],[120,121],[60,130,131,140,141],[70],[80],[90],[160]]
	#var designs12 = [[10],[110,111],[60,130,131,140,141],[70],[80],[100],[160]]
	var designs=[]
	var designArr=[]
	#var sumOfWays=0
	#var sumOfWaysArr=[]
	#var designsType = [designs0,designs1,designs2,designs3,designs4,designs5,designs6,designs7,designs8,designs9,designs10,designs11,designs12]
	#var desNum=0
	#for des in designsType:
		#if desNum<=4 or desNum>=10:
			#sumOfWays+=roundi(sqrt(len(des)-5))
		#sumOfWaysArr.append(sumOfWays)
		#desNum+=1
	#var designType = randi_range(0,sumOfWays-1)
	#for s in len(sumOfWaysArr):
		#if sumOfWaysArr[s]>designType:
			#designType=s
			#break
	#if designType>=len(sumOfWaysArr):
		#designType = randi_range(0,len(sumOfWaysArr)-1)
	#
	designs=[[10],[20,21],[30],[40],[50,51,110,111,120,121],[60,130,131,140,141,240,241],[70,80,250],[90],[100],\
	[150],[160],[170],[180],[190],[200],[210],[220],[230],[260],[270],[280],[290],[300],[310],[320],[330],[340],\
	[350],[360],[370],[380],[390],[400],[410],[420],[430],[440],[450],[460],[470],[480],[490],[500]]
	var screwNumDesMultiplier=1
	#if designType==0:
		##full rectangle
		#designs=[[10],[20,21],[30],[40],[50,51,110,111,120,121],[60,130,131,140,141],[70],[80],[90],[100],[150],[160],[170],[180]]
		#screwNumDesMultiplier=1
	#elif designType==1:
		##corners removed
		#designs = [[10],[20,21],[40],[60,130,131,140,141],[70],[80],[150],[170],[180]]
		#screwNumDesMultiplier=0.95
	#elif designType==2:
		##2. 8 screws from edges(2 from each )removed.
		#designs=[[20,21],[30],[40],[90],[100],[150],[170],[180]]
		#screwNumDesMultiplier=0.7
	#elif designType==3:
		##3. center of edges removed.
		#designs=[[10],[30],[60,130,131,140,141],[70],[80],[160],[170],[180]]
		#screwNumDesMultiplier=0.9
	#elif designType==4:
		##4. center screw removed.
		#designs=[[10],[20,21],[50,51,110,111,120,121],[60,130,131,140,141],[70],[80],[90],[100],[160]]
		#screwNumDesMultiplier=0.95
	#elif designType==5:
		##5. 4 screws (2 from each diagonal) removed.
		#designs=[[10],[50,51,110,111,120,121],[70],[80],[150],[170],[180]]
		#screwNumDesMultiplier=0.85
	#elif designType==6:
		##6. outer vertical edges removed.
		#designs=[[21],[121],[60,130,131,141],[70],[80],[170],[180]]
		#screwNumDesMultiplier=0.6
	#elif designType==7:
		##7. outer horizontal edges removed.
		#designs=[[21],[40],[111],[60,131,140,141],[70],[80],[170],[180]]
		#screwNumDesMultiplier=0.6
	#elif designType==8:
		##8. middle row vertical removed.
		#designs=[[21],[30],[40],[51,110,111,121],[60,130,131,141],[70],[80],[100],[160]]
		#screwNumDesMultiplier=0.75
	#elif designType==9:
		##9. middle row horizontal removed.
		#designs=[[21],[30],[51,111,120,121],[60,131,140,141],[70],[80],[90],[160]]
		#screwNumDesMultiplier=0.75
	#elif designType==10:
		##10. 4 screws (centres of middle edges) removed.
		#designs=[[20,21],[30],[40],[50,51,110,111,120,121],[90],[100],[160]]
		#screwNumDesMultiplier=0.9
	#elif designType==11:
		##11. 3 screws (from horizontal middle row) removed.
		#designs=[[10],[120,121],[60,130,131,140,141],[70],[80],[90],[160]]
		#screwNumDesMultiplier=0.9
	#elif designType==12:
		##12. 3 screws (from vertical middle row) removed.
		#designs=[[10],[110,111],[60,130,131,140,141],[70],[80],[100],[160]]
		#screwNumDesMultiplier=0.9
	#
	var level =levelNum
	var numberOfDesigns=roundi(pow(levelNum,0.1)*(3+sin(100/levelNum)))
	if numberOfDesigns>5:
		numberOfDesigns=5
	designArr=chooseDesign(designs,numberOfDesigns)
	
	var screwNum=0
	for des in designArr:
		#print(des)
		if des in [60,141,160,190,200,230,350,360,410,420]:
			screwNum=screwNum+0.75
		elif des in [10,20,21,30,40,70,80,90,100,170,180,210,220,330,340,390,400,470,480,490,500]:
			screwNum=screwNum+0.625
		elif des in [51,140,150,131,241,270,280,290,300,430,440,450,460]:
			screwNum=screwNum+0.5
		elif des in [50,111,121,130,240,250,260,310,320,370,380]:
			screwNum=screwNum+0.25
	
	screwNum += 3-1.65*pow(level,0.1)
	screwNum *= 2.25
	var screwPosNum:int=-1
	if Globals.LevelType==2:
		screwPosNum=randi_range(0,7)
		while screwPosNum in [3,4]:
			screwPosNum=randi_range(0,7)
	#else:
		#screwPosNum=designType+10
	if Globals.LevelType==1:
		screwNum*=1.25
		
	elif Globals.LevelType==2:
		if screwPosNum in [0,1,2,5,6,7]:
			screwNum*=0.75
		elif screwPosNum in [3,4]:
			screwNum*=0.5
	elif Globals.LevelType==3:
		screwNum+=3
		if screwNum<5:
			screwNum=5
	elif Globals.LevelType==4:
		screwNum+=1
		screwNum+=2-log(level)/2.5
		if screwNum<3:
			screwNum=3
	elif Globals.LevelType==5:
		screwNum+=1.5
	elif Globals.LevelType==0:
		screwNum+=2-log(level)/2.5
		
	#print(screwNum)
	screwNum*=screwNumDesMultiplier
	
	if (level%5==2):
		screwNum*=1.1
	elif (level%5==3):
		screwNum*=1
	elif (level%5==4):
		screwNum*=0.9
	elif (level%5==0):
		screwNum*=0.8
	elif (level%5==1):
		screwNum*=0.95
	#elif (level%30==0):
		#screwNum*=0.75
	var floatScrewNum=screwNum
	if(screwNum>7.5):
		screwNum=8
	elif(screwNum>6.5):
		screwNum=7
	elif(screwNum>5.5):
		screwNum=6
	elif(screwNum>4.5):
		screwNum=5
	elif(screwNum>3.5):
		screwNum=4
	else:
		screwNum=3
	var beforeScrewNum =screwNum
	
	#makeLevel(rangei,rangej,designArr,[0,2,4,6,8,10],screwNum+2,screwPosNum)
	var timeNum=0
	for des in designArr:
		#print(des)
		if des in [60,350,360,410,420]:
			timeNum+=1
		elif des in [10,30,50,51,70,80,131,140,141,150,190,200,230]:
			timeNum+=0.75
		elif des in [20,21,40,90,100,130,160,170,180,260,270,280,290,300,390,400,430,440,450,460,470,480,490,500]:
			timeNum+=0.5
		elif des in [110,111,120,121,210,220,240,241,250,310,320,330,340]:
			timeNum+=0.25
	
	timeNum += 10 -2.25*pow(level,0.15)+0.5*(floatScrewNum-beforeScrewNum)
	timeNum*=0.45
	
	if (level%5==2):
		timeNum*=1.1
	elif (level%5==3):
		timeNum*=1
	elif (level%5==4):
		timeNum*=0.9
	elif (level%5==0):
		timeNum*=0.8
	elif (level%5==1):
		timeNum*=0.95
	
	if Globals.LevelType==0:
		timeNum*=0.75
		timeNum+=2-log(level)/3
	elif Globals.LevelType==1:
		timeNum*=0.95
		timeNum+=1
	elif Globals.LevelType==2:
		if screwPosNum in [0,1,2,5,6,7]:
			timeNum*=0.35
		elif screwPosNum in [3,4]:
			timeNum*=0.2
	elif Globals.LevelType==3:
		timeNum*=0.75
		timeNum+=2
	elif Globals.LevelType==4:
		timeNum*=0.85
	elif Globals.LevelType==5:
		timeNum*=0.85
	#print(timeNum)
	timex = roundi(timeNum)
	if timex<1:
		timex=1
	#timerFunc()
	#print([rangei,rangej,designArr,[0,2,4,6,8,10],screwNum+2,screwPosNum,timex])
	var colourArr=[]
	for number in numberOfDesigns:
		colourArr.append(12-2*numberOfDesigns+2*number)
	return [rangei,rangej,designArr,colourArr,screwNum,screwPosNum,timex]

func timerFunc():
	var i=0
	var timeNoHole=0
	var timeToUseTool:int=0
	while i < timex*30+1:
		if Globals.noTimer:
			Globals.levelTimeLeft = 999
		else:
			Globals.levelTimeLeft=ceili((timex*30-i)/15)*15
		
		#i+=timex*30
		if Globals.tutorial:
			@warning_ignore("confusable_local_declaration")
			var timeRemaining=int(timex*30)
			timeRem=timeRemaining
			@warning_ignore("confusable_local_declaration", "integer_division")
			var minuteRemaining:int=(timeRemaining-timeRemaining%60)/60
			@warning_ignore("confusable_local_declaration")
			var secondRemaining:int=timeRemaining%60
			if(secondRemaining>=10):
				$timer/Node2D.text=str(minuteRemaining)+":"+str(secondRemaining)
			else:
				$timer/Node2D.text=str(minuteRemaining)+":0"+str(secondRemaining)
			await create_tween().tween_interval(1).finished
			continue
		elif $settings.visible or Globals.toolSelected!=-1:
			for woodNode in $woodContainer/scaleWoodContainer.get_children():
				woodNode.settingsVisible=true
			await create_tween().tween_interval(1).finished
			continue
		elif !Globals.won:
			for woodNode in $woodContainer/scaleWoodContainer.get_children():
				woodNode.settingsVisible=false
		for circle in $whiteHoleContainer.get_children():
			circle.timeInSec-=1
		
		if i%5==1 and Globals.LevelType==5:
			createTimer5()
		if i== timex*30-15:
			$"/root/GlobalSounds/timeEndSound".play()
		var timeRemaining=int(timex*30-i)
		timeRem=timeRemaining
		@warning_ignore("integer_division")
		var minuteRemaining:int=(timeRemaining-timeRemaining%60)/60
		var secondRemaining:int=timeRemaining%60
		if timeNoHole==0:
			if(secondRemaining>=10):
				$timer/Node2D.text=str(minuteRemaining)+":"+str(secondRemaining)
			else:
				$timer/Node2D.text=str(minuteRemaining)+":0"+str(secondRemaining)
			if timeRemaining<=15:
				if !Globals.won and timeRemaining>0:
					pulseTimer(timeRemaining)
		await create_tween().tween_interval(1).finished
		
		for soundNum in $"/root/GlobalSounds".get_child_count():
			var soundNode=$"/root/GlobalSounds".get_child(soundNum)
			if soundNode!=$"/root/GlobalSounds/gameBGmusic" and soundNode!=$"/root/GlobalSounds/backgroundMusic":
				if !soundNode.playing:
					soundNode.pitch_scale=Globals.soundPitches[soundNum]*randf_range(0.9,1.1)
		
		if not is_instance_valid(self) or not is_inside_tree():
			return
		
		var holeRemaining=false
		timeNoHole+=1
		@warning_ignore("shadowed_variable")
		for hole in ($holeColliderContainer.get_children()+$extraHoleContainer.get_children()):
			var shape=hole.get_child(10)
			var noObs=true
			shape.force_shapecast_update()
			if shape.is_colliding():
				noObs=false
			if noObs and !hole.adHole:
				if Globals.LevelType==3:
					if hole.global_position.x<$ColorRect2.position.x or  hole.global_position.x>$ColorRect2.position.x+$ColorRect2.size.x:
						holeRemaining=true
						timeNoHole=0
						break
				else:
					holeRemaining=true
					timeNoHole=0
					break
		
		if !$forTutorial.visible :
			if timeNoHole>1 and !holeRemaining:
				$Sprite2D.visible=true
				if timeNoHole==2:
					timeToUseTool=15
					var selfAlpha=$Sprite2D.modulate.a
					$Sprite2D.modulate.a=0
					var alphaTween= $Sprite2D.create_tween()
					alphaTween.tween_property($Sprite2D,"modulate:a",selfAlpha,0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				Globals.noHoleLeft=true
				i-=1
			else:
				if $Sprite2D.visible:
					var selfAlpha=$Sprite2D.modulate.a
					var exitTweenAlpha= $Sprite2D.create_tween()
					exitTweenAlpha.tween_property($Sprite2D,"modulate:a",0,0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
					exitTweenAlpha.tween_callback(func():
						$Sprite2D.modulate.a=selfAlpha
						$Sprite2D.visible=false).set_delay(0.1)
				Globals.noHoleLeft=false
		if $Sprite2D.visible and timeNoHole>1:
			if timeToUseTool==0 and !Globals.removeScrewSelected:
				Globals.noHoleLeftTimeout=true
				print("kask")
			elif timeToUseTool<0:
				timeToUseTool=0
			else:
				if timeToUseTool>0:
					pulseTimer(timeToUseTool)
			if(timeToUseTool>=10):
				$timer/Node2D.text=str(0)+":"+str(timeToUseTool)
			else:
				$timer/Node2D.text=str(0)+":0"+str(timeToUseTool)
			timeToUseTool-=1
			
		if !Globals.noTimer and (!Globals.won or (timex*30-i==15)):
			i+=1
	if Globals.won:
		i-=1
	if i == timex*30+1:
		Globals.timeOut=true
		if Globals.toolSelected!=-1 and !$toolSelected.visible:
			Globals.toolNum[Globals.toolSelected]+=1
		else:
			Globals.toolSelected=-1
			#$toolSelected.visible=false

func pulseTimer(timeLeft):
	#$timer/Node2D.label_settings.outline_size=0
	var prevScale=$timer.scale
	var prevModulate=$timer.modulate
	var tween = $timer.create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	var newScale=prevScale*1.04*(1-timeLeft/30)
	var newModulate=Color(1,0.88,0.84,1)
	tween.tween_property($timer,"scale",newScale,0.1).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property($timer,"modulate",newModulate,0.1).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property($timer,"scale",prevScale,0.4).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	tween.tween_property($timer,"modulate",prevModulate,0.4).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	var sound = AudioStreamPlayer.new()
	sound.stream = preload("res://sounds/slow-cinematic-clock-ticking-357979.mp3")
	sound.volume_db=-4-8*timeLeft/30 + Globals.increase_in_sound_volume
	sound.pitch_scale=randf_range(1.1,0.9)
	$timer.add_child(sound)
	if Globals.sounds:
		sound.play()
	tween.tween_callback(func():
		sound.stop()).set_delay(0.25)

func recursiveTimer4():
	var my_timer= Timer.new()
	my_timer.wait_time=randf()+1
	my_timer.one_shot=false
	my_timer.autostart=true
	my_timer.timeout.connect(createTimer4)
	$background.add_child(my_timer)

func createTimer4():
	if !Globals.tutorial:
		var time = randi_range(1,3)*5
		var newWhiteCircle= whiteCircle.instantiate()
		var screwNum = randi_range(0,$screwContainer.get_child_count()-1)
		var tryNum=0
		while Globals.screwUp==screwNum or Globals.isStopped[screwNum] or Globals.wasStopped[screwNum]:
			screwNum = randi_range(0,$screwContainer.get_child_count()-1)
			tryNum+=1
			if tryNum>10:
				return
		Globals.isStopped[screwNum]=true
		Globals.wasStopped[screwNum]=true
		newWhiteCircle.timeInSec=time
		newWhiteCircle.screwNum=screwNum
		newWhiteCircle.position=$screwContainer.get_child(screwNum).get_child(2).global_position/$whiteHoleContainer.scale
		var prevModulate=newWhiteCircle.modulate.a
		var prevScale=newWhiteCircle.scale
		newWhiteCircle.scale*=0.6
		newWhiteCircle.modulate.a=0.2
		$whiteHoleContainer.add_child(newWhiteCircle)
		var tween=newWhiteCircle.create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		tween.set_parallel(true)
		tween.tween_property(newWhiteCircle,"modulate:a",prevModulate,0.2)
		tween.tween_property(newWhiteCircle,"scale",prevScale,0.2)

func createTimer5():
	var time = randi_range(3,6)*10
	var newWhiteCircle= whiteCircle.instantiate()
	newWhiteCircle.texture=whiteCircleTexture
	newWhiteCircle.get_child(0).modulate="ffffff"
	newWhiteCircle.self_modulate="ffffff"
	var screwNum = randi_range(0,$screwContainer.get_child_count()-1)
	while Globals.screwUp==screwNum or Globals.isBomb[screwNum]:
		screwNum = randi_range(0,$screwContainer.get_child_count()-1)
	Globals.isBomb[screwNum]=true
	newWhiteCircle.global_position=$screwContainer.get_child(screwNum).global_position+Vector2(5,-5)
	newWhiteCircle.timeInSec=time
	newWhiteCircle.screwNum=screwNum
	$whiteHoleContainer.add_child(newWhiteCircle)

var shouldMakeWood=true
@warning_ignore("shadowed_variable")
func makeLevel(rangei,rangej,arr,colour,holeNum,screwPosNum):
	print("arr ", arr)
	shouldMakeWood=false
	for i in arr.size():
		makeDesign(rangei,rangej,arr[i],colour[i])
	
	await get_tree().process_frame
	if not is_instance_valid(self) or not is_inside_tree():
		return
	screwPosGenerator(rangei,rangej,screwPosNum)
	var numberOfExtraHoles=max(ceili(len(screwPositions)/25.0*holeNum),3)
	if numberOfExtraHoles<3:
		numberOfExtraHoles=3
	if numberOfExtraHoles<5 and Globals.LevelType==3:
		numberOfExtraHoles=5
	extraHolePosGenerator(numberOfExtraHoles)
	
	await get_tree().process_frame
	if not is_instance_valid(self) or not is_inside_tree():
		return
	shouldMakeWood=true
	for i in arr.size():
		makeDesign(rangei,rangej,arr[i],colour[i])
	
@warning_ignore("shadowed_variable", "unused_parameter")
func makeDesign(rangei,rangej,num,colour):
	if num==10:
		makeWood(Vector2(1,0),Vector2(0,1),colour)
		makeWood(Vector2(1,2),Vector2(0,3),colour)
		makeWood(Vector2(2,3),Vector2(1,4),colour)
		makeWood(Vector2(4,3),Vector2(3,4),colour)
		makeWood(Vector2(4,1),Vector2(3,2),colour)
		makeWood(Vector2(3,0),Vector2(2,1),colour)
		makeWood(Vector2(1,2),Vector2(0,1),colour+1)
		makeWood(Vector2(1,4),Vector2(0,3),colour+1)
		makeWood(Vector2(2,3),Vector2(3,4),colour+1)
		makeWood(Vector2(4,3),Vector2(3,2),colour+1)
		makeWood(Vector2(4,1),Vector2(3,0),colour+1)
		makeWood(Vector2(1,0),Vector2(2,1),colour+1)
	if num==20:
		makeWood(Vector2(0,2),Vector2(1,1),colour)
		makeWood(Vector2(1,1),Vector2(2,0),colour+1)
		makeWood(Vector2(3,1),Vector2(2,0),colour)
		makeWood(Vector2(4,2),Vector2(3,1),colour+1)
		makeWood(Vector2(4,2),Vector2(3,3),colour)
		makeWood(Vector2(3,3),Vector2(2,4),colour+1)
		makeWood(Vector2(1,3),Vector2(2,4),colour)
		makeWood(Vector2(0,2),Vector2(1,3),colour+1)
	if num==21:
		makeWood(Vector2(0,2),Vector2(2,0),colour)
		makeWood(Vector2(0,2),Vector2(2,4),colour+1)
		makeWood(Vector2(4,2),Vector2(2,4),colour)
		makeWood(Vector2(4,2),Vector2(2,0),colour+1)
	if num==30:
		makeWood(Vector2(0,0),Vector2(1,1),colour)
		makeWood(Vector2(1,1),Vector2(3,3),colour+1)
		makeWood(Vector2(3,3),Vector2(4,4),colour)
		makeWood(Vector2(0,4),Vector2(1,3),colour+1)
		makeWood(Vector2(3,1),Vector2(1,3),colour)
		makeWood(Vector2(3,1),Vector2(4,0),colour+1)
	if num==40:
		makeWood(Vector2(0,2),Vector2(1,1),colour)
		makeWood(Vector2(1,1),Vector2(3,3),colour+1)
		makeWood(Vector2(3,1),Vector2(1,3),colour)
		makeWood(Vector2(4,2),Vector2(3,1),colour+1)
		makeWood(Vector2(4,2),Vector2(3,3),colour)
		makeWood(Vector2(0,2),Vector2(1,3),colour+1)
	#if num==50:
		#makeWood(Vector2(0,0),Vector2(0,1),colour)
		#makeWood(Vector2(0,1),Vector2(0,2),colour+1)
		#makeWood(Vector2(0,2),Vector2(0,3),colour)
		#makeWood(Vector2(0,3),Vector2(0,4),colour+1)
		#makeWood(Vector2(1,4),Vector2(0,4),colour)
		#makeWood(Vector2(2,4),Vector2(1,4),colour+1)
		#makeWood(Vector2(2,4),Vector2(3,4),colour)
		#makeWood(Vector2(3,4),Vector2(4,4),colour+1)
		#makeWood(Vector2(4,3),Vector2(4,4),colour)
		#makeWood(Vector2(4,2),Vector2(4,3),colour+1)
		#makeWood(Vector2(4,2),Vector2(4,1),colour)
		#makeWood(Vector2(4,1),Vector2(4,0),colour+1)
		#makeWood(Vector2(4,0),Vector2(3,0),colour)
		#makeWood(Vector2(3,0),Vector2(2,0),colour+1)
		#makeWood(Vector2(2,0),Vector2(1,0),colour)
		#makeWood(Vector2(1,0),Vector2(0,0),colour+1)
	#if num==51:
		#makeWood(Vector2(0,0),Vector2(0,2),colour)
		#makeWood(Vector2(0,4),Vector2(0,2),colour+1)
		##makeWood(Vector2(2,4),Vector2(0,4),colour)
		##makeWood(Vector2(4,4),Vector2(2,4),colour+1)
		#makeWood(Vector2(4,2),Vector2(4,4),colour)
		#makeWood(Vector2(4,2),Vector2(4,0),colour+1)
		#makeWood(Vector2(0,0),Vector2(2,0),colour+1)
		#makeWood(Vector2(4,0),Vector2(2,0),colour)	
	if num==60:
		makeWood(Vector2(1,0),Vector2(1,2),colour)
		makeWood(Vector2(1,4),Vector2(1,2),colour+1)
		makeWood(Vector2(0,3),Vector2(2,3),colour)
		makeWood(Vector2(0,1),Vector2(2,1),colour+1)
		makeWood(Vector2(3,0),Vector2(3,2),colour+1)
		makeWood(Vector2(3,4),Vector2(3,2),colour)
		makeWood(Vector2(4,3),Vector2(2,3),colour+1)
		makeWood(Vector2(4,1),Vector2(2,1),colour)
	if num==70:
		makeWood(Vector2(0,3),Vector2(2,1),colour)
		makeWood(Vector2(0,1),Vector2(2,3),colour+1)
		makeWood(Vector2(4,1),Vector2(2,3),colour)
		makeWood(Vector2(4,3),Vector2(2,1),colour+1)
	if num==80:
		makeWood(Vector2(1,2),Vector2(3,0),colour)
		makeWood(Vector2(1,2),Vector2(3,4),colour+1)
		makeWood(Vector2(3,2),Vector2(1,4),colour)
		makeWood(Vector2(3,2),Vector2(1,0),colour+1)
	if num==90:
		makeWood(Vector2(0,0),Vector2(1,1),colour)
		makeWood(Vector2(2,0),Vector2(1,1),colour+1)
		makeWood(Vector2(2,0),Vector2(3,1),colour)
		makeWood(Vector2(4,0),Vector2(3,1),colour+1)
		makeWood(Vector2(0,4),Vector2(1,3),colour)
		makeWood(Vector2(2,4),Vector2(1,3),colour+1)
		makeWood(Vector2(2,4),Vector2(3,3),colour)
		makeWood(Vector2(4,4),Vector2(3,3),colour+1)
	if num==100:
		makeWood(Vector2(0,0),Vector2(1,1),colour)
		makeWood(Vector2(0,2),Vector2(1,1),colour+1)
		makeWood(Vector2(0,2),Vector2(1,3),colour)
		makeWood(Vector2(0,4),Vector2(1,3),colour+1)
		makeWood(Vector2(4,0),Vector2(3,1),colour)
		makeWood(Vector2(4,2),Vector2(3,1),colour+1)
		makeWood(Vector2(4,2),Vector2(3,3),colour)
		makeWood(Vector2(4,4),Vector2(3,3),colour+1)
	if num==110:
		makeWood(Vector2(0,0),Vector2(0,1),colour)
		makeWood(Vector2(0,1),Vector2(0,2),colour+1)
		makeWood(Vector2(0,2),Vector2(0,3),colour)
		makeWood(Vector2(0,3),Vector2(0,4),colour+1)
		makeWood(Vector2(4,3),Vector2(4,4),colour)
		makeWood(Vector2(4,2),Vector2(4,3),colour+1)
		makeWood(Vector2(4,2),Vector2(4,1),colour)
		makeWood(Vector2(4,1),Vector2(4,0),colour+1)
	if num==111:
		makeWood(Vector2(4,0),Vector2(4,2),colour)
		makeWood(Vector2(4,2),Vector2(4,4),colour+1)
		makeWood(Vector2(0,0),Vector2(0,2),colour)
		makeWood(Vector2(0,2),Vector2(0,4),colour+1)
		
	#if num==120:
		#makeWood(Vector2(1,4),Vector2(0,4),colour)
		#makeWood(Vector2(1,4),Vector2(2,4),colour+1)
		#makeWood(Vector2(2,4),Vector2(3,4),colour)
		#makeWood(Vector2(3,4),Vector2(4,4),colour+1)
		#makeWood(Vector2(4,0),Vector2(3,0),colour)
		#makeWood(Vector2(3,0),Vector2(2,0),colour+1)
		#makeWood(Vector2(2,0),Vector2(1,0),colour)
		#makeWood(Vector2(1,0),Vector2(0,0),colour+1)
	#if num==121:
		#makeWood(Vector2(0,0),Vector2(2,0),colour)
		#makeWood(Vector2(2,0),Vector2(4,0),colour+1)
		##makeWood(Vector2(0,4),Vector2(2,4),colour)
		##makeWood(Vector2(4,4),Vector2(2,4),colour+1)
	if num==130:
		makeWood(Vector2(1,0),Vector2(1,1),colour)
		makeWood(Vector2(1,1),Vector2(1,2),colour+1)
		makeWood(Vector2(1,2),Vector2(1,3),colour)
		makeWood(Vector2(1,3),Vector2(1,4),colour+1)
		makeWood(Vector2(3,3),Vector2(3,4),colour)
		makeWood(Vector2(3,2),Vector2(3,3),colour+1)
		makeWood(Vector2(3,2),Vector2(3,1),colour)
		makeWood(Vector2(3,1),Vector2(3,0),colour+1)
	if num==131:
		makeWood(Vector2(1,0),Vector2(1,2),colour)
		makeWood(Vector2(1,2),Vector2(1,4),colour+1)
		makeWood(Vector2(3,0),Vector2(3,2),colour)
		makeWood(Vector2(3,2),Vector2(3,4),colour+1)
	if num==140:
		makeWood(Vector2(1,3),Vector2(0,3),colour)
		makeWood(Vector2(2,3),Vector2(1,3),colour+1)
		makeWood(Vector2(2,3),Vector2(3,3),colour)
		makeWood(Vector2(3,3),Vector2(4,3),colour+1)
		makeWood(Vector2(4,1),Vector2(3,1),colour)
		makeWood(Vector2(3,1),Vector2(2,1),colour+1)
		makeWood(Vector2(2,1),Vector2(1,1),colour)
		makeWood(Vector2(1,1),Vector2(0,1),colour+1)	
	if num==141:
		makeWood(Vector2(0,1),Vector2(2,1),colour)
		makeWood(Vector2(2,1),Vector2(4,1),colour+1)
		makeWood(Vector2(0,3),Vector2(2,3),colour)
		makeWood(Vector2(2,3),Vector2(4,3),colour+1)
	if num==150:
		makeWood(Vector2(2,0),Vector2(2,1),colour)
		makeWood(Vector2(2,1),Vector2(2,3),colour+1)
		makeWood(Vector2(2,3),Vector2(2,4),colour)
		makeWood(Vector2(0,2),Vector2(1,2),colour+1)
		makeWood(Vector2(1,2),Vector2(3,2),colour)
		makeWood(Vector2(3,2),Vector2(4,2),colour+1)
	#if num==160:
		#for i in 2:
			#for j in 2:
				#makeWood(Vector2(3*i,3*j),Vector2(3*i,3*j+1),colour)
				#makeWood(Vector2(3*i+1,3*j+1),Vector2(3*i,3*j+1),colour+1)
				#makeWood(Vector2(3*i+1,3*j),Vector2(3*i+1,3*j+1),colour)
				#makeWood(Vector2(3*i,3*j),Vector2(3*i+1,3*j),colour+1)
	if num==170:
		makeWood(Vector2(1,1),Vector2(3,3),colour)
		makeWood(Vector2(2,1),Vector2(3,2),colour)
		makeWood(Vector2(1,2),Vector2(2,3),colour)
		makeWood(Vector2(1,3),Vector2(3,1),colour+1)
		makeWood(Vector2(2,1),Vector2(1,2),colour+1)
		makeWood(Vector2(3,2),Vector2(2,3),colour+1)
	#if num==180:
		#makeWood(Vector2(1,3),Vector2(3,1),colour)
		#makeWood(Vector2(2,1),Vector2(1,2),colour)
		#makeWood(Vector2(3,2),Vector2(2,3),colour)
	if num==190:
		makeWood(Vector2(1,3),Vector2(3,1),colour)
		makeWood(Vector2(2,0),Vector2(0,2),colour)
		makeWood(Vector2(4,2),Vector2(2,4),colour)
	if num==200:
		makeWood(Vector2(1,1),Vector2(3,3),colour)
		makeWood(Vector2(2,0),Vector2(4,2),colour)
		makeWood(Vector2(0,2),Vector2(2,4),colour)
	if num==210:
		makeWood(Vector2(0,1),Vector2(1,0),colour)
		makeWood(Vector2(1,2),Vector2(2,1),colour)
		makeWood(Vector2(2,3),Vector2(3,2),colour)
		makeWood(Vector2(3,4),Vector2(4,3),colour)
		makeWood(Vector2(3,0),Vector2(4,1),colour+1)
		makeWood(Vector2(2,1),Vector2(3,2),colour+1)
		makeWood(Vector2(1,2),Vector2(2,3),colour+1)
		makeWood(Vector2(0,3),Vector2(1,4),colour+1)
	#if num==220:
		#makeWood(Vector2(3,0),Vector2(4,1),colour)
		#makeWood(Vector2(2,1),Vector2(3,2),colour)
		#makeWood(Vector2(1,2),Vector2(2,3),colour)
		#makeWood(Vector2(0,3),Vector2(1,4),colour)
	if num==230:
		makeWood(Vector2(1,0),Vector2(1,1),colour)
		makeWood(Vector2(1,1),Vector2(0,1),colour+1)
		makeWood(Vector2(1,3),Vector2(0,3),colour)
		makeWood(Vector2(1,3),Vector2(1,4),colour+1)
		makeWood(Vector2(3,0),Vector2(3,1),colour)
		makeWood(Vector2(3,1),Vector2(4,1),colour+1)
		makeWood(Vector2(3,3),Vector2(4,3),colour)
		makeWood(Vector2(3,3),Vector2(3,4),colour+1)
	if num==240:
		makeWood(Vector2(1,1),Vector2(1,3),colour)
		makeWood(Vector2(3,3),Vector2(1,3),colour+1)
		makeWood(Vector2(3,3),Vector2(3,1),colour)
		makeWood(Vector2(1,1),Vector2(3,1),colour+1)
	if num==241:
		makeWood(Vector2(1,1),Vector2(1,2),colour)
		makeWood(Vector2(1,2),Vector2(1,3),colour+1)
		makeWood(Vector2(2,3),Vector2(1,3),colour)
		makeWood(Vector2(2,3),Vector2(3,3),colour+1)
		makeWood(Vector2(3,2),Vector2(3,3),colour)
		makeWood(Vector2(3,1),Vector2(3,2),colour+1)
		makeWood(Vector2(2,1),Vector2(3,1),colour)
		makeWood(Vector2(2,1),Vector2(1,1),colour+1)
	if num==250:
		makeWood(Vector2(1,2),Vector2(2,1),colour)
		makeWood(Vector2(2,1),Vector2(3,2),colour+1)
		makeWood(Vector2(1,2),Vector2(2,3),colour+1)
		makeWood(Vector2(2,3),Vector2(3,2),colour)
	if num==260:
		makeWood(Vector2(1,1),Vector2(3,3),colour+1)
		makeWood(Vector2(1,1),Vector2(1,3),colour)
		makeWood(Vector2(3,3),Vector2(3,1),colour)
	if num==270:
		makeWood(Vector2(0,3),Vector2(0,1),colour)
		makeWood(Vector2(0,1),Vector2(2,3),colour+1)
		makeWood(Vector2(2,3),Vector2(2,1),colour)
		makeWood(Vector2(2,1),Vector2(4,3),colour+1)
		makeWood(Vector2(4,3),Vector2(4,1),colour)
	if num==280:
		makeWood(Vector2(0,1),Vector2(0,3),colour)
		makeWood(Vector2(0,3),Vector2(2,1),colour+1)
		makeWood(Vector2(2,1),Vector2(2,3),colour)
		makeWood(Vector2(2,3),Vector2(4,1),colour+1)
		makeWood(Vector2(4,1),Vector2(4,3),colour)
	if num==290:
		makeWood(Vector2(1,0),Vector2(3,0),colour)
		makeWood(Vector2(3,0),Vector2(1,2),colour+1)
		makeWood(Vector2(1,2),Vector2(3,2),colour)
		makeWood(Vector2(3,2),Vector2(1,4),colour+1)
		makeWood(Vector2(1,4),Vector2(3,4),colour)
	if num==300:
		makeWood(Vector2(3,0),Vector2(1,0),colour)
		makeWood(Vector2(1,0),Vector2(3,2),colour+1)
		makeWood(Vector2(3,2),Vector2(1,2),colour)
		makeWood(Vector2(1,2),Vector2(3,4),colour+1)
		makeWood(Vector2(3,4),Vector2(1,4),colour)
	if num==310:
		makeWood(Vector2(1,0),Vector2(3,0),colour)
		makeWood(Vector2(1,0),Vector2(1,1),colour+1)
		makeWood(Vector2(3,1),Vector2(1,1),colour)
		makeWood(Vector2(3,0),Vector2(3,1),colour+1)
	if num==320:
		makeWood(Vector2(1,0),Vector2(3,0),colour)
		makeWood(Vector2(1,0),Vector2(1,1),colour+1)
		makeWood(Vector2(3,1),Vector2(1,1),colour)
		makeWood(Vector2(3,0),Vector2(3,1),colour+1)
	#if num==330:
		#makeWood(Vector2(0,3),Vector2(0,4),colour)
		#makeWood(Vector2(0,4),Vector2(2,4),colour+1)
		#makeWood(Vector2(2,4),Vector2(4,4),colour)
		#makeWood(Vector2(4,4),Vector2(4,3),colour+1)
		#makeWood(Vector2(4,3),Vector2(2,3),colour)
		#makeWood(Vector2(2,3),Vector2(0,3),colour+1)
	if num==340:
		makeWood(Vector2(0,3),Vector2(1,4),colour)
		makeWood(Vector2(2,3),Vector2(1,4),colour+1)
		makeWood(Vector2(2,3),Vector2(3,4),colour)
		makeWood(Vector2(4,3),Vector2(3,4),colour+1)
		makeWood(Vector2(0,4),Vector2(1,3),colour+1)
		makeWood(Vector2(2,4),Vector2(1,3),colour)
		makeWood(Vector2(2,4),Vector2(3,3),colour+1)
		makeWood(Vector2(4,4),Vector2(3,3),colour)
	if num==350:
		makeWood(Vector2(0,2),Vector2(2,0),colour)
		makeWood(Vector2(2,0),Vector2(4,2),colour+1)
		makeWood(Vector2(0,3),Vector2(2,1),colour+1)
		makeWood(Vector2(2,1),Vector2(4,3),colour)
		makeWood(Vector2(0,4),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(4,4),colour+1)
	if num==360:
		makeWood(Vector2(0,2),Vector2(2,4),colour)
		makeWood(Vector2(2,4),Vector2(4,2),colour+1)
		makeWood(Vector2(0,1),Vector2(2,3),colour+1)
		makeWood(Vector2(2,3),Vector2(4,1),colour)
		makeWood(Vector2(0,0),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(4,0),colour+1)
	if num==370:
		makeWood(Vector2(1,3),Vector2(3,3),colour)
		makeWood(Vector2(1,3),Vector2(1,4),colour+1)
		makeWood(Vector2(3,4),Vector2(1,4),colour)
		makeWood(Vector2(3,3),Vector2(3,4),colour+1)
	if num==380:
		makeWood(Vector2(1,4),Vector2(2,3),colour)
		makeWood(Vector2(2,3),Vector2(3,4),colour+1)
		makeWood(Vector2(3,3),Vector2(2,4),colour)
		makeWood(Vector2(2,4),Vector2(1,3),colour+1)
	if num==390:
		makeWood(Vector2(0,1),Vector2(0,0),colour)
		makeWood(Vector2(0,0),Vector2(2,0),colour+1)
		makeWood(Vector2(2,0),Vector2(4,0),colour)
		makeWood(Vector2(4,0),Vector2(4,1),colour+1)
		makeWood(Vector2(4,1),Vector2(2,1),colour)
		makeWood(Vector2(2,1),Vector2(0,1),colour+1)
	if num==400:
		makeWood(Vector2(0,1),Vector2(1,0),colour)
		makeWood(Vector2(2,1),Vector2(1,0),colour+1)
		makeWood(Vector2(2,1),Vector2(3,0),colour)
		makeWood(Vector2(4,1),Vector2(3,0),colour+1)
		makeWood(Vector2(0,0),Vector2(1,1),colour+1)
		makeWood(Vector2(2,0),Vector2(1,1),colour)
		makeWood(Vector2(2,0),Vector2(3,1),colour+1)
		makeWood(Vector2(4,0),Vector2(3,1),colour)
	if num==410:
		makeWood(Vector2(2,0),Vector2(4,2),colour)
		makeWood(Vector2(4,2),Vector2(2,4),colour+1)
		makeWood(Vector2(1,0),Vector2(3,2),colour+1)
		makeWood(Vector2(3,2),Vector2(1,4),colour)
		makeWood(Vector2(0,0),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(0,4),colour+1)
	if num==420:
		makeWood(Vector2(2,0),Vector2(0,2),colour)
		makeWood(Vector2(0,2),Vector2(2,4),colour+1)
		makeWood(Vector2(3,0),Vector2(1,2),colour+1)
		makeWood(Vector2(1,2),Vector2(3,4),colour)
		makeWood(Vector2(4,0),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(4,4),colour+1)
	if num==430:
		makeWood(Vector2(1,1),Vector2(2,0),colour)
		makeWood(Vector2(2,0),Vector2(3,1),colour+1)
		makeWood(Vector2(1,2),Vector2(2,1),colour+1)
		makeWood(Vector2(2,1),Vector2(3,2),colour)
		makeWood(Vector2(1,3),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(3,3),colour+1)
		makeWood(Vector2(1,4),Vector2(2,3),colour+1)
		makeWood(Vector2(2,3),Vector2(3,4),colour)
	if num==440:
		makeWood(Vector2(1,3),Vector2(2,4),colour)
		makeWood(Vector2(2,4),Vector2(3,3),colour+1)
		makeWood(Vector2(1,2),Vector2(2,3),colour+1)
		makeWood(Vector2(2,3),Vector2(3,2),colour)
		makeWood(Vector2(1,1),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(3,1),colour+1)
		makeWood(Vector2(1,0),Vector2(2,1),colour+1)
		makeWood(Vector2(2,1),Vector2(3,0),colour)
	if num==450:
		makeWood(Vector2(3,1),Vector2(4,2),colour)
		makeWood(Vector2(4,2),Vector2(3,3),colour+1)
		makeWood(Vector2(2,1),Vector2(3,2),colour+1)
		makeWood(Vector2(3,2),Vector2(2,3),colour)
		makeWood(Vector2(1,1),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(1,3),colour+1)
		makeWood(Vector2(0,1),Vector2(1,2),colour+1)
		makeWood(Vector2(1,2),Vector2(0,3),colour)
	if num==460:
		makeWood(Vector2(1,1),Vector2(0,2),colour)
		makeWood(Vector2(0,2),Vector2(1,3),colour+1)
		makeWood(Vector2(2,1),Vector2(1,2),colour+1)
		makeWood(Vector2(1,2),Vector2(2,3),colour)
		makeWood(Vector2(3,1),Vector2(2,2),colour)
		makeWood(Vector2(2,2),Vector2(3,3),colour+1)
		makeWood(Vector2(4,1),Vector2(3,2),colour+1)
		makeWood(Vector2(3,2),Vector2(4,3),colour)
	if num==470:
		makeWood(Vector2(0,3),Vector2(1,2),colour)
		makeWood(Vector2(2,3),Vector2(1,2),colour+1)
		makeWood(Vector2(2,3),Vector2(3,2),colour)
		makeWood(Vector2(4,3),Vector2(3,2),colour+1)
		makeWood(Vector2(0,2),Vector2(1,1),colour+1)
		makeWood(Vector2(2,2),Vector2(1,1),colour)
		makeWood(Vector2(2,2),Vector2(3,1),colour+1)
		makeWood(Vector2(4,2),Vector2(3,1),colour)
	if num==480:
		makeWood(Vector2(0,2),Vector2(1,3),colour)
		makeWood(Vector2(2,2),Vector2(1,3),colour+1)
		makeWood(Vector2(2,2),Vector2(3,3),colour)
		makeWood(Vector2(4,2),Vector2(3,3),colour+1)
		makeWood(Vector2(0,1),Vector2(1,2),colour+1)
		makeWood(Vector2(2,1),Vector2(1,2),colour)
		makeWood(Vector2(2,1),Vector2(3,2),colour+1)
		makeWood(Vector2(4,1),Vector2(3,2),colour)
	if num==490:
		makeWood(Vector2(2,0),Vector2(3,1),colour)
		makeWood(Vector2(2,2),Vector2(3,1),colour+1)
		makeWood(Vector2(2,2),Vector2(3,3),colour)
		makeWood(Vector2(2,4),Vector2(3,3),colour+1)
		makeWood(Vector2(1,0),Vector2(2,1),colour+1)
		makeWood(Vector2(1,2),Vector2(2,1),colour)
		makeWood(Vector2(1,2),Vector2(2,3),colour+1)
		makeWood(Vector2(1,4),Vector2(2,3),colour)
	if num==500:
		makeWood(Vector2(3,0),Vector2(2,1),colour)
		makeWood(Vector2(3,2),Vector2(2,1),colour+1)
		makeWood(Vector2(3,2),Vector2(2,3),colour)
		makeWood(Vector2(3,4),Vector2(2,3),colour+1)
		makeWood(Vector2(2,0),Vector2(1,1),colour+1)
		makeWood(Vector2(2,2),Vector2(1,1),colour)
		makeWood(Vector2(2,2),Vector2(1,3),colour+1)
		makeWood(Vector2(2,4),Vector2(1,3),colour)
	

func makeScrewPos(woodStartPos,woodEndPos):
	var woodScrewPos=[woodStartPos,woodEndPos]
	if int(woodStartPos.x + woodEndPos.x) % 2==0 and int(woodStartPos.y + woodEndPos.y)%2==0:
		woodScrewPos.append((woodStartPos+woodEndPos)/2)
	for pos in woodScrewPos:
		if pos not in screwPositions:
			screwPositions.append(pos)
	
	
func forGlobals():
	Globals.rectChanging=false
	Globals.data=[]
	Globals.screwUp=-1
	Globals.settingsSelected=false
	Globals.removeScrewSelected=false
	Globals.dir=1
	Globals.toolSelected=-1
	Globals.timeOut=false
	Globals.isStopped=[]
	Globals.wasStopped=[]
	Globals.isBomb=[]
	for i in 50:
		Globals.isStopped.append(false)
		Globals.isBomb.append(false)
		Globals.wasStopped.append(false)
	Globals.distStore=0
	Globals.tween=null
	Globals.won=false
	Globals.tweenNum=null
	Globals.noHoleLeft=false
	Globals.noHoleLeftTimeout=false

func toneGlow():
	var colorRects=[$tone,$vignette,$glow]
	
	var tone=$tone
	tone.color = Color(1.0, 0.93, 0.84, 0.18) # warm caramel tone
	var toneAlpha=tone.color.a
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	
	var viewport_size = get_viewport_rect().size
	
	for colorRect in colorRects:
		colorRect.size = viewport_size
		colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
	
	var t = tone.create_tween().set_loops()
	t.tween_property(tone, "color:a", toneAlpha+0.03, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(tone, "color:a", toneAlpha-0.03, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _ready() -> void:
	checkAttemptsInReady()
	Analytics.log_level_start(Globals.levelNum[Globals.LevelType],Globals.attempt,Globals.LevelType)
	Globals.attempt+=1
	toneGlow()
	Globals.background_drift($background)
	
	if Globals.LevelType==2:
		$Holes.visible=false
		
	if Globals.LevelType==1:
		Globals.moveBlackRect()
	
	#if Globals.LevelType==4:
		#$stageTint.color=Color(0,0.15,0.17,0.08)
	#elif Globals.LevelType==1:
		#$stageTint.color=Color(0.11,0.11,0.14,0.08)
	#elif Globals.LevelType==3:
		#$stageTint.color=Color(0.15,0.125,0.1,0.08)
	#
	#if Globals.LevelType==3:
		#$PlayingArea.self_modulate=Color(0.85,0.8,0.75)
	#elif Globals.LevelType==1:
		#$PlayingArea.self_modulate=Color(0.87,0.87,0.9)
	#elif Globals.LevelType==4:
		#$PlayingArea.self_modulate=Color(0.93,0.99,1)
	
	#colours
	#autumn Color(0.93,0.84,0.78)
	#christmas/night Color(0.79,0.88,1)
	#palace Color(1,0.99,0.82) bad
	#rain Color(0.93,0.96,1)
	#spring Color(1,0.92,0.92)
	#sunsetBridge Color(0.95,0.88,0.83)
	#halloween Color(0.91,0.79,0.71)
	#Globals.LevelType=5
	#Globals.levelNum[Globals.LevelType]+=100
	var nodes=[$tone,$toolContainer/Timer,$toolContainer/removeScrew,$toolContainer/undo,$PlayingArea,$timer,$settingsIcon,$Sprite2D]
	Globals.tintWithTheme(nodes)
	forGlobals()
	if Globals.noTimer:
		$timer.visible=false
	Globals.toolSelected=-1
	$AnimationPlayer.play("noHoleAnim")
	$woodContainer.position = $PlayingArea.position
	$screwContainer.position = $PlayingArea.position
	$extraHoleContainer.position= $PlayingArea.position
	#randLevel(Globals.levelNum[Globals.LevelType])
	#for i in 6:
		#Globals.LevelType=i
		#saveLevel(i)
	
	#Globals.LevelType=0
	#saveLevel(0)
	#Globals.LevelType=1
	#saveLevel(1)
	#Globals.LevelType=3
	#saveLevel(3)
	#Globals.LevelType=4
	#saveLevel(4)
	
	#for j in 6:
		##if j==6:
			##continue
		#print(j)
		#Globals.LevelType=j
		#var levelType=Globals.LevelType
		#var ind=1
		#while (ind<1000):
			#print(randLevel(ind))
			#ind*=5
	'''if not FileAccess.file_exists("user://levelType"+str(levelType)+".json"):
		var read_file=FileAccess.open("res://levelTexts/levelType"+str(levelType)+".json",FileAccess.READ)
		var read_dict=read_file.get_as_text()
		read_file.close()
		var info_file =FileAccess.open("user://levelType"+str(levelType)+".json",FileAccess.WRITE)
		info_file.store_line(read_dict)
		info_file.close()'''
	#handMadeLevel(5)
	chooseBGandPA(Globals.font,Globals.font)
	Globals.updateToolNum()
	if Globals.LevelType==1:
		$ColorRect.visible=true
	if Globals.LevelType==3:
		$ColorRect2.visible=true
	for i in 50:
		Globals.isStopped[i]=false
	#Globals.LevelType=0
	var level =Globals.levelNum[Globals.LevelType]
	$timer/levelNum.text="Lvl " + str(level)
	getLevel()
	#var sums = 0
	#for i in 4:
		#sums+=5*roundi(1*pow(level,0.2)*(4+sin(level)))
	#print(sums)
	if Globals.LevelType==0:
		Globals.levelCoinNum=5*roundi(1*pow(level,0.2)*(4+sin(level)))
	elif Globals.LevelType==1:
		Globals.levelCoinNum=5*roundi(1.5*pow(level,0.2)*(4+sin(level)))
	elif Globals.LevelType==4:
		Globals.levelCoinNum=5*roundi(2*pow(level,0.2)*(4+sin(level)))
	elif Globals.LevelType==3:
		Globals.levelCoinNum=5*roundi(3*pow(level,0.2)*(4+sin(level)))
	if level%10==0:
		Globals.levelCoinNum = ceili(Globals.levelCoinNum/10.0)*5
	elif level%5==0:
		Globals.levelCoinNum = floori(Globals.levelCoinNum/10.0)*5
		
	if Globals.LevelType==0 and Globals.levelNum[0]<=8:
		for tool in $toolContainer.get_children():
			tool.visible=false
		$SpotLight.modulate=Color(1,1,1,0.65)
	if Globals.LevelType==0 and (Globals.levelNum[0]==1 or Globals.levelNum[0]==3 or Globals.levelNum[0]==6 or Globals.levelNum[0]==8):
		Globals.tutorial=true
		print("tutorial_start")
	if Globals.LevelType==4 :
		recursiveTimer4()
	
func getLevel():
	print("levelType ",Globals.LevelType)
	var read_file=FileAccess.open("res://levelTexts/levelType"+str(Globals.LevelType)+".json",FileAccess.READ)
	var read_dict=read_file.get_as_text()
	var json=JSON.new()
	@warning_ignore("unused_variable")
	var parse_data =json.parse(read_dict)
	var read_data =json.data
	read_file.close()
	var level= Globals.levelNum[Globals.LevelType]
	
	read_data=read_data[str(level)]
	if level>8 or Globals.LevelType!=0:
		makeLevel(read_data[0],read_data[1],read_data[2],read_data[3],read_data[4],read_data[5])
		timex=ceili(read_data[6] * len(screwPositions)/25.0)
		if timex==0:
			timex=1
		if timex==1 and (Globals.LevelType==4 or Globals.LevelType==3):
			timex=2
		#print(timex)
		timerFunc()
	else:
		handMadeLevel(level)

func saveLevel(levelType):
	var info_file =FileAccess.open("res://levelTexts/levelType"+str(levelType)+".json",FileAccess.WRITE)
	var info_dict={}
	for i in 10000:
		info_dict[i+1]=randLevel(i+1)
	#print(info_dict)
	#print("a")
	var json_string=JSON.stringify(info_dict)
	info_file.store_line(json_string)
	info_file.close()

func handMadeLevel(level):
	if level==1:
		Analytics.log_tutorial_start()
		var posArr=[Vector2(1,3),Vector2(2,1),Vector2(3,3)]
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(1,-0.2)),matrixToPos(Vector2(3,-0.2))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeWood(Vector2(1,3),Vector2(2,1),10)
		makeWood(Vector2(2,1),Vector2(3,3),11)
		timex=2
	if level==2:
		var posArr=[Vector2(1,2),Vector2(1,3),Vector2(2,1),Vector2(2,2),Vector2(3,2),Vector2(3,3)]
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(0.5,-0.2)),matrixToPos(Vector2(2,-0.2)),matrixToPos(Vector2(3.5,-0.2))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeWood(Vector2(1,2),Vector2(2,1),10)
		makeWood(Vector2(2,1),Vector2(3,2),11)
		print("A")
		makeWood(Vector2(1,3),Vector2(2,2),10)
		makeWood(Vector2(2,2),Vector2(3,3),11)
		timex=2
	if level==3:
		var posArr=[Vector2(1.5,1.5),Vector2(1.5,2.1),Vector2(2.19,1.5)]
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(2.19,3)),matrixToPos(Vector2(2.19,0.5))]#[matrixToPos(Vector2(0.5,-0.2)),matrixToPos(Vector2(2,-0.2)),matrixToPos(Vector2(3.5,-0.2))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeWood(Vector2(1.5,1.5),Vector2(2.19,1.5),10)
		timex=2
	if level==4:
		var posArr=[]
		for i in 3:
			for j in 3:
				posArr.append(Vector2(i+1,j+1))
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(0,-0.7)),matrixToPos(Vector2(1.3,-0.7)),matrixToPos(Vector2(2.7,-0.7)),matrixToPos(Vector2(4,-0.7))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeWood(Vector2(1,1),Vector2(3,3),8)
		makeWood(Vector2(1,3),Vector2(3,1),9)
		
		makeWood(Vector2(1,1),Vector2(1,3),10)
		makeWood(Vector2(3,1),Vector2(3,3),10)
		
		makeWood(Vector2(1,3),Vector2(3,3),11)
		makeWood(Vector2(3,1),Vector2(1,1),11)
		timex=3
	if level==5:
		var posArr=[]
		for i in 3:
			for j in 3:
				posArr.append(Vector2(i+1,j+1))
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(0,-0.7)),matrixToPos(Vector2(1.3,-0.7)),matrixToPos(Vector2(2.7,-0.7)),matrixToPos(Vector2(4,-0.7))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeDesign(5,5,170,10)
		makeDesign(5,5,180,11)
		timex=2
	if level==6:
		var posArr=[Vector2(2,1),Vector2(1,3),Vector2(3,3)]
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(0.5,-0.2)),matrixToPos(Vector2(2,-0.2)),matrixToPos(Vector2(3.5,-0.2))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeWood(Vector2(2,1),Vector2(3,3),10)
		makeWood(Vector2(3,3),Vector2(1,3),11)
		timex=5.0/30.0
	if level==7:
		Analytics.log_tutorial_complete()
		var posArr=[]
		for i in 5:
			for j in 3:
				posArr.append(Vector2(i,j+1))
		screwPos(5,5,posArr,width,height)
		var extraHole=[matrixToPos(Vector2(0,-0.7)),matrixToPos(Vector2(0.8,-0.7)),matrixToPos(Vector2(1.6,-0.7)),matrixToPos(Vector2(2.4,-0.7)),matrixToPos(Vector2(3.2,-0.7)),matrixToPos(Vector2(4,-0.7))]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeDesign(5,5,40,6)
		makeDesign(5,5,70,8)
		makeDesign(5,5,140,10)
		timex=5
	if level==8:
		Analytics.log_tutorial_start()
		var posArr=[Vector2(1,3),Vector2(2,1),Vector2(3,3)]
		screwPos(5,5,posArr,width,height)
		var extraHole=[]
		for pos in extraHole:
			var newExtraHole= hole.instantiate()
			newExtraHole.position=pos
			newExtraHole.get_child(0).visible=true
			$extraHoleContainer.add_child(newExtraHole)
		makeWood(Vector2(1,3),Vector2(2,1),10)
		makeWood(Vector2(2,1),Vector2(3,3),11)
		timex=2
	$Holes.visible=false
	timerFunc()
	print(timex)
	
	#var posArr=[]
	#posArr=[Vector2(2,0),Vector2(1,1),Vector2(3,1),Vector2(2,3),Vector2(1,4),Vector2(3,4)]
	#screwPos(5,5,posArr,width,height)
	#var extraHole=[matrixToPos(Vector2(0,-0.7)),matrixToPos(Vector2(1.3,-0.7)),matrixToPos(Vector2(2.7,-0.7)),matrixToPos(Vector2(4,-0.7))]
	#for pos in extraHole:
		#var newExtraHole= hole.instantiate()
		#newExtraHole.position=pos
		#newExtraHole.get_child(0).visible=true
		#$extraHoleContainer.add_child(newExtraHole)
	#makeWood(Vector2(1,1),Vector2(2,0),7)
	#makeWood(Vector2(2,0),Vector2(3,1),8)
	#
	#makeWood(Vector2(2,0),Vector2(2,3),9)
	#makeWood(Vector2(1,4),Vector2(3,4),9)
	#
	#makeWood(Vector2(2,3),Vector2(3,4),10)
	#makeWood(Vector2(2,3),Vector2(1,4),11)
	#timex=3
	
func move_hand_and_spotlight(labelText,spotLightPos,handVisible,spotLightScale=$SpotLight.scale):
	var fadeTime=0.35
	var unfadeTime=0.4
	var tween=$SpotLight.create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property($SpotLight,"modulate",Color(1,1,1,0),fadeTime)
	tween.tween_property($hand,"modulate",Color(1,1,1,0),fadeTime)
	tween.tween_callback(func():
		$forTutorial/label.text=labelText
		$SpotLight.position=spotLightPos
		$SpotLight.scale=spotLightScale
		$hand.position=spotLightPos
		$forTutorial.visible=true
		$hand.visible=handVisible
		).set_delay(0.3)
	tween.tween_property($SpotLight,"modulate",Color(1,1,1,0.65),unfadeTime).set_ease(Tween.EASE_IN).set_delay(fadeTime)
	tween.tween_property($hand,"modulate",Color(1,1,1,1),unfadeTime).set_ease(Tween.EASE_IN).set_delay(fadeTime)
	
func tutorial():
	if Globals.tutorial and Globals.LevelType==0:
		if Globals.levelNum[Globals.LevelType]==1:
			if num==0:
				$SpotLight.position=$screwContainer.get_child(2).global_position
				$SpotLight.visible=true
				$forTutorial/label.text="TAP SCREW"
				$hand.position=$SpotLight.position
				$forTutorial.visible=true
				$hand.visible=true
			if $SpotLight.modulate==Color(1,1,1,0.65):
				if Input.is_action_just_pressed("left") and num==1:
					var labelText="GOAL:\nDROP ALL BLOCKS"
					var spotLightPos=Vector2(-100,-100)
					move_hand_and_spotlight(labelText,spotLightPos,false,Vector2(1.4,1.4))
					num+=1
				elif Input.is_action_just_pressed("left") and num==2:
					create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
					create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
					await create_tween().tween_interval(0.51).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					$forTutorial.visible=false
					num+=1
					Globals.tutorial=false
					$forTutorial/label2.visible=false
					$toolContainer.visible=true
				elif(Input.is_action_just_pressed("left") and get_global_mouse_position().distance_to($SpotLight.position)<24):
					num+=1
					match(num):
						#2:
							#var labelText="TAP SCREW"
							#var spotLightPos=$screwContainer.get_child(1).global_position
							#move_hand_and_spotlight(labelText,spotLightPos,true)
						#2:#4:
							#var labelText="TIME LIMIT"
							#var spotLightPos=$timer.global_position
							#move_hand_and_spotlight(labelText,spotLightPos,false)
						1:
							var labelText="TAP HOLE"
							var spotLightPos=$extraHoleContainer.get_child(1).global_position
							move_hand_and_spotlight(labelText,spotLightPos,true)
						#3:
							#var labelText="TAP HOLE"
							#var spotLightPos=$holeColliderContainer.get_child(2).global_position
							#move_hand_and_spotlight(labelText,spotLightPos,true)
		elif Globals.levelNum[Globals.LevelType]==3:
			Globals.toolNum[2]=2
			Globals.updateToolNum()
			$toolContainer/undo.position=$toolContainer.get_child(1).position
			$toolContainer/undo.visible=true
			if num==0:
				$SpotLight.position=$screwContainer.get_child(0).global_position
				prevScrewPos=$SpotLight.position
				$SpotLight.visible=true
				$forTutorial/label.text="TAP SCREW"
				$hand.position=$SpotLight.position
				$forTutorial.visible=true
				$hand.visible=true
			#elif(Input.is_action_just_pressed("left") and num==2):
					#num+=1
					#$forTutorial/label2.visible=false
					#var labelText="TAP UNDO"
					#var spotLightPos=$toolContainer.get_child(2).global_position+Vector2(35,35)
					#move_hand_and_spotlight(labelText,spotLightPos,true)
			if $SpotLight.modulate==Color(1,1,1,0.65):
				if Input.is_action_just_pressed("left") and num==3:
					create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
					create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
					await create_tween().tween_interval(0.51).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					$forTutorial.visible=false
					num+=1
					Globals.tutorial=false
					$forTutorial/label2.visible=false
					$toolContainer.visible=true
				elif(Input.is_action_just_pressed("left") and get_global_mouse_position().distance_to($SpotLight.position)<24 and num==1):
					num+=1
					var labelText="TO UNDO A MOVE"
					var tween=$SpotLight.create_tween()
					tween.set_parallel(true)
					tween.set_ease(Tween.EASE_OUT)
					tween.set_trans(Tween.TRANS_CUBIC)
					tween.tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
					tween.tween_property($hand,"modulate",Color(1,1,1,0),0.5)
					tween.tween_callback(func():
						$forTutorial/label.text=labelText
						$forTutorial.visible=true
						$forTutorial/label2.visible=true
						$forTutorial/label2.modulate.a=0
						$SpotLight.position=Vector2(-100,-100)
						$SpotLight.scale=Vector2(1.4,1.4)
						).set_delay(0.5)
					tween.tween_property($SpotLight,"modulate:a",0.4,0.5).set_ease(Tween.EASE_IN).set_delay(0.5)
					tween.tween_property($forTutorial/label2,"modulate:a",1,0.5).set_ease(Tween.EASE_IN).set_delay(0.5)
				elif(Input.is_action_just_pressed("left") and get_global_mouse_position().distance_to($SpotLight.position)<24 and num==0):
					num+=1
					var labelText="TAP HOLE"
					var spotLightPos=$extraHoleContainer.get_child(0).global_position
					move_hand_and_spotlight(labelText,spotLightPos,true)
				elif(Input.is_action_just_pressed("left")):
					await create_tween().tween_interval(0.04).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					if Globals.toolSelected!=-1 and num==2:
						num+=1
						var labelText="UNDO:REVERSES LAST MOVE"
						var spotLightPos=prevScrewPos
						move_hand_and_spotlight(labelText,spotLightPos,false,Vector2(1.5,1.5))
		elif Globals.levelNum[Globals.LevelType]==6:
			Globals.toolNum[0]=2
			Globals.updateToolNum()
			$toolContainer/Timer.position=$toolContainer.get_child(1).position
			$toolContainer/Timer.visible=true
			if num==0:
				$SpotLight.position=$timer.global_position
				$SpotLight.visible=true
				$forTutorial/label.text="JUST 5 SECONDS LEFT!!!"
				$forTutorial/label2.visible=true
				$forTutorial.visible=true
			if num==0 and Input.is_action_just_pressed("left"):
				num+=1
				var spotLightPos=$toolContainer.get_child(1).global_position+Vector2(35,35)
				var labelText="TAP TIMEBOOST"
				$forTutorial/label2.visible=false
				move_hand_and_spotlight(labelText,spotLightPos,true)
			if $SpotLight.modulate.a>0.6:
				
				if Input.is_action_just_pressed("left") and num==2:
					create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
					create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
					await create_tween().tween_interval(0.51).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					$forTutorial.visible=false
					num+=1
					Globals.tutorial=false
					$forTutorial/label2.visible=false
					$toolContainer.visible=true
						
				elif(Input.is_action_just_pressed("left") and num==1):
					
					await create_tween().tween_interval(0.04).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					if Globals.toolSelected!=-1:
						num+=1
						var labelText="TIMEBOOST: ADD +30s"
						var spotLightPos=$timer.global_position
						move_hand_and_spotlight(labelText,spotLightPos,false)
		elif Globals.levelNum[Globals.LevelType]==8:
			Globals.toolNum[1]=2
			Globals.updateToolNum()
			#print("enter")
			$toolContainer/removeScrew.position=$toolContainer.get_child(1).position
			$toolContainer/removeScrew.visible=true
			if num==0:
				$SpotLight.position=Vector2(-100,-100)
				$SpotLight.visible=true
				$SpotLight.modulate.a=0.4
				$SpotLight.scale=Vector2(1.4,1.4)
				$forTutorial/label.text="NO HOLES LEFT!!!"
				$hand.position=$SpotLight.position
				$forTutorial.visible=true
				$forTutorial/label2.visible=true
				#$hand.visible=true
			if num==0 and Input.is_action_just_pressed("left"):
				num+=1
				var spotLightPos=$toolContainer.get_child(1).global_position+Vector2(35,35)
				var labelText="TAP UNSCREW"
				move_hand_and_spotlight(labelText,spotLightPos,true)
				create_tween().tween_property($forTutorial/label2,"modulate:a",0,0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
				await create_tween().tween_interval(0.5).finished
				if not is_instance_valid(self) or not is_inside_tree():
					return
				$forTutorial/label2.visible=false
			if $SpotLight.modulate==Color(1,1,1,0.65):
				
				if Input.is_action_just_pressed("left") and num==3:
					create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
					create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
					await create_tween().tween_interval(0.51).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					$forTutorial.visible=false
					num+=1
					Globals.tutorial=false
					$forTutorial/label2.visible=false
					$toolContainer.visible=true
				elif(Input.is_action_just_pressed("left") and get_global_mouse_position().distance_to($SpotLight.position)<24 and num==2):
					num+=1
					var labelText="UNSCREW:\nREMOVE ANY SCREW"
					var spotLightPos=Vector2(-100,-100)
					move_hand_and_spotlight(labelText,spotLightPos,false,Vector2(1.4,1.4))
				elif(Input.is_action_just_pressed("left")):
					
					await create_tween().tween_interval(0.04).finished
					if not is_instance_valid(self) or not is_inside_tree():
						return
					if Globals.toolSelected!=-1 and num==1:
						num+=1
						var labelText="TAP SCREW"
						var spotLightPos=$screwContainer.get_child(1).global_position
						move_hand_and_spotlight(labelText,spotLightPos,true)
	if Globals.levelNum[4]==1 and Globals.LevelType==4:
		var screwNum=4
		if $whiteHoleContainer.get_child_count()==0:
			var newWhiteCircle= whiteCircle.instantiate()
			Globals.isStopped[screwNum]=true
			Globals.wasStopped[screwNum]=true
			newWhiteCircle.global_position=$screwContainer.get_child(screwNum).global_position
			newWhiteCircle.timeInSec=5
			newWhiteCircle.screwNum=screwNum
			$whiteHoleContainer.add_child(newWhiteCircle)
		if num==0:
			$SpotLight.position=$screwContainer.get_child(screwNum).global_position
			$SpotLight.visible=true
			$forTutorial/label.text="LOCKED UNTIL 0"
			$forTutorial/label2.visible=true
			$forTutorial.visible=true
		if Input.is_action_just_pressed("left") :
			create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
			create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
			await create_tween().tween_interval(0.51).finished
			if not is_instance_valid(self) or not is_inside_tree():
				return
			$forTutorial.visible=false
			$SpotLight.visible=false
			$hand.visible=false
			num+=1
			Globals.tutorial=false
			$forTutorial/label2.visible=false
			$toolContainer.visible=true
			for tool in $toolContainer.get_children():
				tool.visible=true
	if Globals.levelNum[1]==1 and Globals.LevelType==1:
		if num==0:
			$SpotLight.position=Vector2(-100,100)
			$SpotLight.scale=Vector2(1.4,1.4)
			$SpotLight.modulate.a=0.5
			$SpotLight.visible=true
			$forTutorial/label.text="SHADED AREA LOCKED"
			$forTutorial/label2.visible=true
			$forTutorial.visible=true
		if Input.is_action_just_pressed("left") :
			create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
			create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
			await create_tween().tween_interval(0.51).finished
			if not is_instance_valid(self) or not is_inside_tree():
				return
			$forTutorial.visible=false
			$SpotLight.visible=false
			$hand.visible=false
			num+=1
			Globals.tutorial=false
			$forTutorial/label2.visible=false
			$toolContainer.visible=true
			for tool in $toolContainer.get_children():
				tool.visible=true
	if Globals.levelNum[3]==1 and Globals.LevelType==3:
		if num==0:
			$SpotLight.position=Vector2(-100,100)
			$SpotLight.scale=Vector2(1.4,1.4)
			$SpotLight.modulate.a=0.4
			$SpotLight.visible=true
			$forTutorial/label.text="DARK AREA LOCKED\nFLIPS EVERY MOVE"
			$forTutorial/label2.visible=true
			$forTutorial.visible=true
		if Input.is_action_just_pressed("left") :
			create_tween().tween_property($SpotLight,"modulate",Color(1,1,1,0),0.5)
			create_tween().tween_property($hand,"modulate",Color(1,1,1,0),0.5)
			await create_tween().tween_interval(0.51).finished
			if not is_instance_valid(self) or not is_inside_tree():
				return
			$forTutorial.visible=false
			$SpotLight.visible=false
			$hand.visible=false
			num+=1
			Globals.tutorial=false
			$forTutorial/label2.visible=false
			$toolContainer.visible=true
			for tool in $toolContainer.get_children():
				tool.visible=true
	
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	
	tutorial()
	if $toolSelected.visible or $settings.visible:
		$settingsIcon.visible=false
		$toolContainer.process_mode = Node.PROCESS_MODE_DISABLED
	elif $PlayingArea.visible:
		$settingsIcon.visible=true
		$toolContainer.process_mode = Node.PROCESS_MODE_INHERIT
	#$coinContainer.visible=false
	
func chooseBGandPA(BGno,PAno):
	var bgtex
	var patex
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
	$background.texture=bgtex
	$background.scale=Vector2(360,800)/bgtex.get_size()
	$background.scale=Vector2(1,1)*800/bgtex.get_size().y
	if(PAno==0 or PAno==5 or PAno==8 or PAno==4):
		patex="normal"
	elif(PAno==1):
		patex="autumn"
	elif(PAno==2):
		patex="pink"
	elif(PAno==3 or PAno==6):
		patex="ice"
	elif( PAno==7):
		patex="grey"
		
	patex="normal"
	
	#for tool in $toolContainer.get_children():
		#tool.material.set("shader_parameter/bgno",BGno)
	#$timer.material.set("shader_parameter/bgno",BGno)
	#$settingsIcon.material.set("shader_parameter/bgno",BGno)
	patex=load("res://photos/playingAreaPhotos/"+patex+"PlayingArea.png")
	#patex=load("res://photos/newAutumnBg.png")
	
	$PlayingArea.texture=patex
	#$PlayingArea2.scale=Vector2(336,480)/$PlayingArea2.texture.get_size()
	
@warning_ignore("shadowed_variable")
func extraHolePosGenerator(num):
	for i in num:
		var pos=Vector2(0,0)
		@warning_ignore("integer_division")
		var hWidth=width*(rangei+3)/2
		@warning_ignore("integer_division")
		var hHeight=height*(rangej+1)/2
		
		@warning_ignore("integer_division")
		pos.x=hWidth*i/(num-1)-hWidth/2
		pos.y=-hHeight+30
		var newExtraHole= hole.instantiate()
		newExtraHole.position=pos
		#if i==0 or i==num-1:
			#newExtraHole.adHole=true
		newExtraHole.get_child(0).visible=true
		$extraHoleContainer.add_child(newExtraHole)
	
@warning_ignore("shadowed_variable", "unused_parameter")
func screwPosGenerator(rangei:int,rangej:int,n=-1):
	var posArr=[];
	#if n==-1:
		#for i in rangei:
			#for j in rangej:
				#posArr.append(Vector2(i,j))
	#if n==10:
		#for i in rangei:
			#for j in rangej:
				#posArr.append(Vector2(i,j))
	#elif n==11:
		#for i in rangei:
			#for j in rangej:
				#if (i!=0 and i!=4) or (j!=0 and j!=4):
					#posArr.append(Vector2(i,j))
	#elif n==12:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[0,1],[0,3],[1,0],[3,0],[1,4],[3,4],[4,1],[4,3]]:
					#posArr.append(Vector2(i,j))
	#elif n==13:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[0,2],[2,0],[2,4],[4,2]]:
					#posArr.append(Vector2(i,j))
	#elif n==14:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[2,2]]:
					#posArr.append(Vector2(i,j))
	#elif n==15:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[1,1],[1,3],[3,1],[3,3]]:
					#posArr.append(Vector2(i,j))
	#elif n==16:
		#for i in rangei:
			#for j in rangej:
				#if i!=0 and i!=4:
					#posArr.append(Vector2(i,j))
	#elif n==17:
		#for i in rangei:
			#for j in rangej:
				#if j!=0 and j!=4:
					#posArr.append(Vector2(i,j))
	#elif n==18:
		#for i in rangei:
			#for j in rangej:
				#if i!=2:
					#posArr.append(Vector2(i,j))
	#elif n==19:
		#for i in rangei:
			#for j in rangej:
				#if j!=2:
					#posArr.append(Vector2(i,j))
	#elif n==20:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[2,1],[2,3],[1,2],[3,2]]:
					#posArr.append(Vector2(i,j))
	#elif n==21:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[0,2],[2,2],[4,2]]:
					#posArr.append(Vector2(i,j))
	#elif n==22:
		#for i in rangei:
			#for j in rangej:
				#if [i,j] not in [[2,0],[2,2],[2,4]]:
					#posArr.append(Vector2(i,j))
					#
					#
	#if(rangei==rangej):
		#@warning_ignore("integer_division")
		#var avg=(rangei-1)/2
		#if(n==0):
			#for i in rangei:
				#for j in rangej:
					#if(abs(i-avg)<=abs(j-avg)):
						#posArr.append(Vector2(i,j))
		#elif(n==1):
			#for i in rangei:
				#for j in rangej:
					#if(abs(j-avg)<=abs(i-avg)):
						#posArr.append(Vector2(i,j))
		#elif(n==2):
			#for i in rangei:
				#for j in rangej:
					#if(abs(j-avg)<=abs(i-rangei+0.5)&& abs(j-avg)<=abs(i+0.5)):
						#posArr.append(Vector2(i,j))
		#elif(n==3):
			#for i in rangei:
				#for j in rangej:
					#if((i+j)%2==0):
						#posArr.append(Vector2(i,j))
		#elif(n==4):
			#for i in rangei:
				#for j in rangej:
					#if((i+j)%2==1):
						#posArr.append(Vector2(i,j))
		#elif(n==5):
			#for i in rangei:
				#for j in rangej:
					#if((i+j)%3!=0):
						#posArr.append(Vector2(i,j))
		#elif(n==6):
			#for i in rangei:
				#for j in rangej:
					#if((i+j)%3!=1):
						#posArr.append(Vector2(i,j))
		#elif(n==7):
			#for i in rangei:
				#for j in rangej:
					#if((i+j)%3!=2):
						#posArr.append(Vector2(i,j))
	posArr=screwPositions
	screwPos(rangei,rangej,posArr,width,height)
	return posArr
	
@warning_ignore("shadowed_variable", "unused_parameter")
func screwPos(rangei,rangej,posArr,width,height):
	#print("screwPositions: ",screwPositions)
	@warning_ignore("unused_variable")
	var size  = $"PlayingArea".texture.get_size()*scale
	for pos in posArr:
		var newPos=matrixToPos(pos)
		realPosArr.append(newPos)
		var whiteHole=hole.instantiate()
		$"holeColliderContainer".add_child.call_deferred(whiteHole)
		whiteHole.position=newPos
	for pos in posArr:
		var newPos =matrixToPos(pos)
		var newScrew=screw.instantiate()
		$"screwContainer".add_child.call_deferred(newScrew)
		newScrew.position=newPos
	
@warning_ignore("shadowed_variable", "unused_parameter")
func makeWoodImage(start:Vector2,end:Vector2,colour=0,rangei=4,rangej=4):
	makeWood(start,end,colour)
	makeWood(Vector2(rangei-start.x,start.y),Vector2(rangei-end.x,end.y),colour)
var woodNum=0
func makeWood(start:Vector2,end:Vector2,colour=0):
	if !shouldMakeWood:
		makeScrewPos(start,end)
		return
	
	woodNum+=1
	
	
	start=matrixToPos(start)
	end=matrixToPos(end)
	var newWood=wood.instantiate()
	newWood.set_collision_layer_value(colour+2,true)
	newWood.set_collision_mask_value(colour+2,true)
	newWood.set_collision_mask_value(1,true)
	
	if(colour==0):
		colour="purple"
	elif(colour==1):
		colour="pink"
	elif(colour==2):
		colour="green"
	elif(colour==3):
		colour="lightBlue"
	elif(colour==4):
		colour="red"
	elif(colour==5):
		colour="redpink"
	elif(colour==6):
		colour="woodred"
	elif(colour==7):
		colour="woodgreen"
	elif(colour==8):
		colour="yellowbrown"
	elif(colour==9):
		colour="brown"
	elif(colour==10):
		colour="lightbrown"
	elif(colour==11):
		colour="darkbrown"
	var extraLength=start.distance_to(end)/48+26
	#print(extraLength)
	var length = start.distance_to(end)+2*extraLength
	if(length>200):
		newWood.get_child(0).texture = load("res://photos/woodBlocks/"+colour+"1x2.png")	
	else:
		newWood.get_child(0).texture = load("res://photos/woodBlocks/"+colour+"1x2.png")
	newWood.position=(start+end)/2 
	
	newWood.scale.x=length/newWood.get_child(0).texture.get_size().x
	newWood.get_child(0).scale.x=length/newWood.get_child(0).texture.get_size().x
	var prevX=newWood.get_child(0).scale.x
	newWood.get_child(0).scale*=$woodContainer/scaleWoodContainer.scale
	newWood.get_child(1).scale*=$woodContainer/scaleWoodContainer.scale
	newWood.look_at(end)
	newWood.get_child(0).material.set("shader_parameter/scale",newWood.get_child(0).scale)
	
	var woodHolePos:PackedVector2Array=[]
	
	for realPos in realPosArr:
		if ((realPos-start).normalized()==(end-realPos).normalized() || realPos==start || realPos==end):
			woodHolePos.append(Vector2((extraLength+start.distance_to(realPos))/prevX,18))
			newWood.holes.append(Vector2((start.distance_to(realPos)-length/2+extraLength),0))
	#print(woodHolePos)
	newWood.get_child(0).material.set("shader_parameter/holePos",woodHolePos)
	#
	#[(21.46653, 19), (104.5335, 19)]
	#[(25.10526, 19), (100.8947, 19)]
	#[(14.15047, 19), (63, 19), (111.8495, 19)]
	#[(16.76147, 19), (63, 19), (109.2385, 19)]
	#[(18.32948, 19), (63, 19), (107.6705, 19)]
	
	$woodContainer/scaleWoodContainer.add_child(newWood)
	
func matrixToPos(pos):
	@warning_ignore("integer_division")
	var posx = (pos.x-rangei/2)*width*1.15
	@warning_ignore("integer_division")
	var posy = (pos.y-rangej/2)*height+15
	return(Vector2(posx,posy))

func undo():
	if len(Globals.data)!=0:
		Globals.toolSelected=2
		if Globals.tutorial:
			Globals.toolNum[2]+=1
			Globals.updateToolNum()
			await create_tween().tween_interval(0.75).finished
			print(Globals.toolSelected)
			print("after1sec")
		Globals.updateToolNum()
		if not is_instance_valid(self) or not is_inside_tree():
				return
		var tween =create_tween()
		for screwNum in $screwContainer.get_child_count():
			@warning_ignore("shadowed_variable")
			var screw=$screwContainer.get_child(screwNum)
			tween.set_parallel(true)
			tween.tween_property(screw,"position",Globals.data[len(Globals.data)-1][0][screwNum],0.5)
			screw.get_child(0).set_deferred("disabled",true)
		@warning_ignore("shadowed_variable")
		for woodNum in $woodContainer/scaleWoodContainer.get_child_count():
			@warning_ignore("shadowed_variable")
			var wood=$woodContainer/scaleWoodContainer.get_child(woodNum)
			tween.set_parallel(true)
			wood.returnToPrev=true
			wood.woodNum=woodNum
			wood.get_child(1).set_deferred("disabled",true)
			set_physics_process(false)
			
		@warning_ignore("shadowed_variable")
		for wood in $woodContainer/scaleWoodContainer.get_children():
			wood.freeze=true
		
		await create_tween().tween_interval(0.55).finished
		Globals.toolSelected=-1
		if not is_instance_valid(self) or not is_inside_tree():
			return
		@warning_ignore("shadowed_variable")
		for wood in $woodContainer/scaleWoodContainer.get_children():
			wood.freeze=false
			
		for screwNum in $screwContainer.get_child_count():
			@warning_ignore("shadowed_variable")
			var screw=$screwContainer.get_child(screwNum)
			screw.get_child(0).set_deferred("disabled",false)
		@warning_ignore("shadowed_variable")
		for woodNum in $woodContainer/scaleWoodContainer.get_child_count():
			@warning_ignore("shadowed_variable")
			var wood=$woodContainer/scaleWoodContainer.get_child(woodNum)
			#if Globals.data[len(Globals.data)-1][1][0][woodNum].y<1000:
			if Globals.is_node_on_screen(wood):
				wood.get_child(1).set_deferred("disabled",false)
				set_physics_process(true)
		Globals.data.pop_back()
		
		if Globals.LevelType==3:
			$"AnimationPlayer".play_backwards("changeColorRect2ToBlack")
			await $"AnimationPlayer".animation_finished
			if not is_instance_valid(self) or not is_inside_tree():
				return
			$"ColorRect2".position.x=360-$"ColorRect2".position.x-$"ColorRect2".size.x
			$"AnimationPlayer".play("changeColorRect2ToBlack")
			await $"AnimationPlayer".animation_finished
			if not is_instance_valid(self) or not is_inside_tree():
				return
	
func _on_undo_pressed() -> void:
	if (Globals.LevelType==0 and Globals.levelNum[0]==3 and Globals.tutorial and \
	$SpotLight.global_position!=$toolContainer.get_child(2).global_position+Vector2(35,35)) :
		return
	downScrew()
	Vibration.vibrate_short()
	$"/root/GlobalSounds/buttonClick".play()
	if  len(Globals.data)!=0 and Globals.toolNum[2]>0 and Globals.toolSelected==-1:
		Globals.toolNum[2]-=1
		Analytics.log_tools("undo","in_game","sink",1)
		undo()
	elif len(Globals.data)==0  and Globals.toolSelected==-1:
		$forTutorial/label.text="NO MOVES TO UNDO"
		$forTutorial.visible=true
		$Sprite2D.visible=false
		await create_tween().tween_interval(2).finished
		if not is_instance_valid(self) or not is_inside_tree():
			return
		$forTutorial.visible=false
	elif Globals.toolNum[2]<=0  and Globals.toolSelected==-1:
		$toolSelected.visible=true
		Globals.toolSelected=2

func removeScrew():
	Globals.toolSelected=1
	Globals.removeScrewSelected=true
	var labelPanel=$forTutorial
	var colorRect=$fullScreenColorRect
	var prevColor=colorRect.color
	var prevAlpha=1
	colorRect.color = Color(0.12,0.08,0.03,0)
	labelPanel.modulate.a=0
	colorRect.visible=true
	labelPanel.visible=true
	var tween=$toolContainer/removeScrew.create_tween()
	tween.set_parallel(true)
	tween.tween_property(colorRect,"color:a",prevColor.a,0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(labelPanel,"modulate:a",prevAlpha,0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		Globals.updateToolNum()
		Vibration.vibrate(30)
	).set_delay(0.15)
	if Globals.tutorial:
		Globals.toolNum[1]+=1
		Globals.updateToolNum()
		$fullScreenColorRect.visible=false
	$forTutorial/label.text="CLICK SCREW TO REMOVE"
	$Sprite2D.visible=false
	Globals.updateToolNum()
	
func _on_removescrew_pressed() -> void:
	if (Globals.LevelType==0 and Globals.levelNum[0]==8 and Globals.tutorial and \
	$SpotLight.global_position!=$toolContainer.get_child(1).global_position+Vector2(35,35)) :
		return
	downScrew()
	Vibration.vibrate_short()
	$"/root/GlobalSounds/buttonClick".play()
	if(Globals.toolNum[1]>0) and Globals.toolSelected==-1:
		Globals.toolNum[1]-=1
		Analytics.log_tools("unscrew","in_game","sink",1)
		Globals.toolSelected=1
		removeScrew()
	elif Globals.toolNum[1]<=0  and Globals.toolSelected==-1:
		$toolSelected.visible=true
		Globals.toolSelected=1
	

func _on_settings_icon_pressed() -> void:
	if(!Globals.tutorial):
		Vibration.vibrate_short()
		$settings.visible=true
		Globals._panel_open_anim($settings/Node2D)
		Globals.settingsSelected=true
		$"/root/GlobalSounds/buttonClick".play()

func addTime():
	Globals.toolSelected=0
	if Globals.tutorial:
		Globals.toolNum[0]+=1
		Globals.updateToolNum()
		await create_tween().tween_interval(1).finished
		if not is_instance_valid(self) or not is_inside_tree():
			return
	$"/root/GlobalSounds/unlockSmall".play()
	var colorRect=$fullScreenColorRect
	var prevColor=colorRect.color
	colorRect.color = Color(0.9,0.77,0.62,0)
	var prevModulate=$timer.modulate
	var prevScale=$timer.scale
	var prevPosition=$timer.position
	colorRect.visible=true
	var tween=$toolContainer/Timer.create_tween()
	tween.set_parallel(true)
	tween.tween_property(colorRect,"color:a",0.15,0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tween.tween_property($timer,"modulate",Color(1.1,1.1,1.1,1),0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tween.tween_property($timer,"scale",prevScale*1.15,0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
	tween.tween_property($timer,"position",prevPosition-Vector2(0,10),0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(colorRect,"color:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.25)
	tween.tween_property($timer,"modulate",prevModulate,0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE).set_delay(0.25)
	tween.tween_property($timer,"scale",prevScale,0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT).set_delay(0.25)
	tween.tween_property($timer,"position",prevPosition,0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUINT).set_delay(0.25)
	tween.tween_callback(func():
		colorRect.visible=false
		colorRect.color = prevColor
		Globals.toolSelected=-1
	).set_delay(0.5)
	tween.tween_callback(func():
		timeRem+=30
		timex+=1
		var minuteRemaining=(timeRem-timeRem%60)/60
		var secondRemaining=timeRem%60
		if(secondRemaining>=10):
			$timer/Node2D.text=str(minuteRemaining)+":"+str(secondRemaining)
		else:
			$timer/Node2D.text=str(minuteRemaining)+":0"+str(secondRemaining)
		Globals.updateToolNum()
		Vibration.vibrate(100)
		$"/root/GlobalSounds/somethingDone".play()
	).set_delay(0.15)
	var numOfTicks=0
	while numOfTicks<4:
		numOfTicks+=1
		var sound = AudioStreamPlayer.new()
		sound.stream = preload("res://sounds/slow-cinematic-clock-ticking-357979.mp3")
		sound.volume_db=-2 + Globals.increase_in_sound_volume
		sound.pitch_scale=1.1-(0.2)*numOfTicks/3
		$timer.add_child(sound)
		if Globals.sounds:
			sound.play()
		sound.create_tween().tween_callback(func():
			sound.stop()).set_delay(0.15)
	#print(tween.TRANS_CUBIC)
	#$"/root/GlobalSounds/lostSound".play()
	#Globals.emitParticles(Vector2(175,80),250,400,0.5,0.5,0.75,10,true)
	
func _on_timer_pressed() -> void:
	if (Globals.LevelType==0 and Globals.levelNum[0]==6 and Globals.tutorial and \
	$SpotLight.global_position!=$toolContainer.get_child(0).global_position+Vector2(35,35)) :
		return
	downScrew()
	Vibration.vibrate_short()
	$"/root/GlobalSounds/buttonClick".play()
	if Globals.toolNum[0]>0 and Globals.toolSelected==-1:
		Globals.toolNum[0]-=1
		Analytics.log_tools("timer","in_game","sink",1)
		addTime()
	elif Globals.toolNum[0]==0 and Globals.toolSelected==-1:
		$toolSelected.visible=true
		Globals.toolSelected=0

func _on_tool_selected_use_time_out() -> void:
	$"/root/GlobalSounds/unlockSmall".play()
	timex = 1 
	timeRem=30
	timerFunc()

func _on_tool_selected_use_no_hole_time_out() -> void:
	#$"/root/GlobalSounds/unlockSmall".play()
	Globals.toolSelected=1
	removeScrew()

func _on_can_use_tool(toolNum: Variant) -> void:
	if toolNum==0:
		if timeRem==0:
			timex = 1 
			timeRem=30
			timerFunc()
			Globals.toolSelected=-1
		else:
			addTime()
			Globals.toolSelected=-1
	elif toolNum==1:
		Globals.toolSelected=1
		removeScrew()
	elif toolNum==2:
		undo()
		Globals.toolSelected=-1

func downScrew():
	if($"/root/Globals".screwUp !=-1):
		var screwUp= $screwContainer.get_child($"/root/Globals".screwUp)
		if(screwUp.canReverseAnimate):
			screwUp.canReverseAnimate=false
			screwUp.canAnimate=false
			var tween = create_tween()
			tween.set_parallel(true)
			tween.tween_property(screwUp.get_child(2),"rotation",-0.25*PI,0.3)
			tween.tween_property(screwUp.get_child(1),"position",screwUp.get_child(1).position-Vector2(0,-36),0.3)
			tween.tween_property(screwUp.get_child(2),"position", Vector2(0,0),0.3)
			Vibration.down_screw(0.3)
			$"/root/GlobalSounds/screwSound".play()
			await create_tween().tween_interval(0.31).finished
			$"/root/GlobalSounds/screwSound".stop()
			screwUp.canAnimate=true
			Globals.screwUp=-1

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if Globals.noHoleLeft:
			Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"close_game_and_no_hole_left",Globals.LevelType,Globals.attempt-1)
		else:
			Analytics.log_level_fail(Globals.levelNum[Globals.LevelType],Globals.levelTimeLeft,"close_game_and_hole_left",Globals.LevelType,Globals.attempt-1)
