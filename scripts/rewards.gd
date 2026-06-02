extends Node2D
var level:int=0
@export var toolMul:int=1
var num=0
var reviewArr=[]#[10,30,100,300,1000,3000]
var removeScrewTexture=preload("res://photos/betterToolFolder/removeScrew128.png")
var undoTexture=preload("res://photos/betterToolFolder/undo128.png")
var addTimeTexture=preload("res://photos/betterToolFolder/addTime128.png")
var review_completed=false
var next_pressed=true

func toneGlow():
	var colorRects=[$tone,$vignette,$glow]
	
	var tone=$tone
	tone.color = Color(1.0, 0.93, 0.84, 0.18) # warm caramel tone
	
	var matTone = CanvasItemMaterial.new()
	matTone.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tone.material = matTone
	
	@warning_ignore("unused_variable")
	var viewport_size = get_viewport_rect().size
	
	for colorRect in colorRects:
		#colorRect.size = viewport_size
		#colorRect.position = Vector2.ZERO
		colorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # don't block clicks
	
var review_node
func _ready() -> void:
	toneGlow()
	AdManager.undo_rewarded.connect(_on_undo_rewarded)
	AdManager.unscrew_rewarded.connect(_on_unscrew_rewarded)
	AdManager.addTime_rewarded.connect(_on_addTime_rewarded)
	
	level=int(Globals.levelNum[Globals.LevelType])
	#print("level in rewards"+str(level))
	$exit/Label.text="x"
	if(level%30==0):
		$Node2D/tool.texture=removeScrewTexture
	elif(level%10==0):
		$Node2D/tool.texture=addTimeTexture
	else:
		$Node2D/tool.texture=undoTexture
	
	if level==5 and Globals.LevelType==0:
		$buttonContainer/next/nextButton.text="HOME"
	Globals._panel_open_anim(self)
	Globals.tintWithTheme([$toolArea,$tone,$Node2D/tool,$Node2D/White])
	
	
	#var tween = $Rays.create_tween()
	#tween.set_loops()
	#tween.set_trans(Tween.TRANS_CUBIC)
	#tween.tween_property($Rays,"modulate",Color(1,1,1,1.25),1)
	#tween.tween_property($Rays,"modulate",Color(1,1,1,0.75),1)

func start_review():
	print("in start_review")
	review_node = $InappReview
	review_node.review_info_generated.connect(_on_review_info_generated)
	review_node.review_info_generation_failed.connect(_on_generation_failed)
	review_node.review_flow_launched.connect(_on_flow_launched)
	review_node.review_flow_launch_failed.connect(_on_flow_failed)
	print("start_review_done")
#--- STEP 1: REQUEST PERMISSION ---
# Call this when Level 10 is beaten, or a high score is reached
func request_review():
	print("in request_review")
	if OS.get_name() == "Android":
		print("Review: Requesting info from Google...")
		
		# ANALYTICS: Log that we TRIED to show it
		Analytics.log_event("review_attempt_start", {
			"stage":Globals.LevelType,"level":level
			})
		
		# Ask Google: "Can we show the popup?"
		review_node.generate_review_info()
		print("Engine.has_singleton(InappReviewPlugin) ",Engine.has_singleton("InappReviewPlugin"))
		print("request_review completed")
	else:
		print("Review: Not on Android")

# --- STEP 2: LAUNCH POPUP ---
func _on_review_info_generated():
	print("Review: Info received. Launching flow.")
	
	# ANALYTICS: Log that Google gave us permission
	Analytics.log_event("review_info_received", {})
	
	# Show the actual stars
	review_node.launch_review_flow()

# --- STEP 3: SUCCESS (POPUP SHOWN) ---
func _on_flow_launched():
	print("Review: Popup shown successfully")
	
	# ANALYTICS: Log that the user actually saw the stars
	# NOTE: We do NOT know if they rated 1 star, 5 stars, or clicked Cancel.
	# Google does not share that data to protect user privacy.
	Analytics.log_event("review_shown_to_user", {})
	review_completed = true
	
	call_deferred("_safe_transition_to_game")

# --- FAILURE HANDLERS ---
func _on_generation_failed():
	print("Review: Google said NO (Quota exceeded or no internet)")
	
	# ANALYTICS: Log why it failed
	# "quota_exceeded" is common (Google only lets you show it once per month approx)
	Analytics.log_event("review_failed_generation", {
		"network":Globals.is_device_connected()
	})
	review_completed = true
	
	call_deferred("_safe_transition_to_game")

func _on_flow_failed():
	print("Review: Failed to launch flow (Technically broken)")
	
	Analytics.log_event("review_failed_launch", {
		"reason": "flow_error"
	})
	review_completed = true
	
	call_deferred("_safe_transition_to_game")

func _safe_transition_to_game():
	if not is_inside_tree() : return
	
	#if Globals.LevelType==0 and level==12 :
		#_on_stage_or_theme_rewarded() 
	#else:
	if next_pressed:
		TransitionLayer.trans(("res://scenes/GameArea.tscn"),$"/root/GameArea")
	else:
		TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/GameArea")

func _on_exit_pressed() -> void:
	Analytics.log_button_pressed("exit","rewards_screen")
	toExit()

func _on_2x_reward_button_pressed() -> void:
	if num==1:
		toExit()
	elif num==0:
		if(level%30==0):
			AdManager.show_rewarded("unscrew_rewards")
		elif(level%10==0):
			AdManager.show_rewarded("addTime_rewards")
		else:
			AdManager.show_rewarded("undo_rewards")
	
func _on_undo_rewarded():
	@warning_ignore("integer_division")
	Globals.toolNum[2]+=toolMul/2
	_common_on_tool_rewarded()
func _on_unscrew_rewarded():
	@warning_ignore("integer_division")
	Globals.toolNum[1]+=toolMul/2
	_common_on_tool_rewarded()
func _on_addTime_rewarded():
	@warning_ignore("integer_division")
	Globals.toolNum[0]+=toolMul/2
	_common_on_tool_rewarded()

func _common_on_tool_rewarded():
	num+=1
	toolMul*=2
	$Node2D/White/Label.text=str(toolMul)
	$Node2D/White.visible=true
	$Node2D/White.modulate.a=0.2
	var prevScale=$Node2D/White.scale
	$Node2D/White.scale*=3
	var tween=$Node2D/White.create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	tween.tween_callback(func():
		Vibration.vibrate(100)).set_delay(0.25)
	tween.tween_property($Node2D/White,"modulate:a",1,0.3)
	tween.tween_property($Node2D/White,"scale",prevScale,0.3)
	Globals.updateToolNum()
	if num==1:
		$"buttonContainer/2xRewards/2xRewardButton/AdLogo2".visible=false
		$"buttonContainer/2xRewards/2xRewardButton/homeLabel".visible=true

func toExit():
	next_pressed=false
	Vibration.vibrate(30)
	$"/root/GlobalSounds/bubbleClick".play()
	if level in reviewArr:
		print("inReviewArr")
		start_review()
		request_review()
		_start_review_watchdog()
		return
	#if Globals.LevelType==0 and level==5:
		#_on_stage_or_theme_rewarded()
		#return
	#if Globals.LevelType==0 and level==12 :
		#_on_stage_or_theme_rewarded()
	#else:
	print("inToExit")
	if level==5 and Globals.LevelType==0:
		Globals.homeTutorial=true
	TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/GameArea")



func _on_next_button_pressed() -> void:
	
	next_pressed=true
	if level in reviewArr:
		print("inReviewArr")
		start_review()
		request_review()
		_start_review_watchdog()
		return
	Analytics.log_button_pressed("next","rewardScreen")
	
	#if Globals.LevelType==0 and level==5:
		#_on_stage_or_theme_rewarded()
		#return
	if level==5 and Globals.LevelType==0:
		Globals.homeTutorial=true
		TransitionLayer.trans(("res://scenes/beforeGame.tscn"),$"/root/GameArea")
	#elif Globals.LevelType==0 and level==12 :
		#_on_stage_or_theme_rewarded()
	else:
		TransitionLayer.trans(("res://scenes/gameArea.tscn"),$"/root/GameArea")


func _start_review_watchdog():
	# Wait 3.0 seconds. If Google hasn't responded by then, we move on.
	# We use a weakref or scene tree timer to avoid memory leaks
	await get_tree().create_timer(0.5).timeout
	
	if not review_completed:
		print("Review Plugin Timed Out! Forcing transition.")
		# Force the transition because the plugin failed to respond
		_safe_transition_to_game()

#func _process(delta: float) -> void:
	#$"2xRewards/AdLogo2".scale=$"2xRewards/2xReward".scale*Vector2(1.1,1.4)
	#$"2xRewards/AdLogo2".modulate=$"2xRewards/2xReward".modulate
	



func _on_stage_or_theme_rewarded():
	var prevAlpha=1
	var stageAwardedAlpha=1
	var claimAlpha=1
	var tween=$"..".create_tween()
	tween.set_parallel(true)
	tween.tween_property(self,"modulate:a",0,0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		visible=false
		self.modulate.a=prevAlpha
		$"../background".modulate=Color(0.7,0.7,0.7,1)
		$"../stageAwarded".scale=Vector2(0.5,0.5)
		$"../stageAwarded".modulate.a=0
		$"../stageAwarded".visible=true
	).set_delay(0.2)
	
	tween.tween_callback(func():
		$"/root/GlobalSounds/afterReceivingSound".play()
		Vibration.vibrate(150)
		Globals.emitParticles(Vector2(180,720),500,1200,1.5,0.4,1,120,true)
	).set_delay(0.2)
	
	tween.tween_property($"../stageAwarded","modulate:a",stageAwardedAlpha,0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).set_delay(0.25)
	tween.tween_property($"../stageAwarded","scale",Vector2(0.9,0.9),0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_delay(0.25)
	tween.tween_property($"../stageAwarded/tryNow","modulate:a",claimAlpha,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	tween.tween_property($"../stageAwarded/continue","modulate:a",claimAlpha,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE).set_delay(0.7)
