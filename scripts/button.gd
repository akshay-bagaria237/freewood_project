#@tool
extends Node2D
@export var texture:Texture2D=preload("res://photos/betterButtons/betterbutton256.png")

@export var scene=""
@export var prevSceneNode:Node
@export var idle_delay=0.0
var idleTween
@export var time_down=0.06
@export var time_up=0.12
@export var scaleMul=0.95
@export var modulateMul=0.8
@export var idle_time=2.0
@export var modulate_diff=0.02
@export var scale_diff=0.025
@export var urgentVisible=false
@export var urgentScaleChange=0.1
@export var veryUrgent=true
@export var disabled=false
var modulateRedUrgent=Color(0.8,0.26,0.22,1)
var modulateGreenUrgent=Color(0.37,0.54,0.21,1)
var nodeScale
var nodeModulate
signal button_pressed
@export var text=" ":
	set(value):
		text=value
		print(text," ",$buttonTexture/Label.label_settings.font_size)
		$buttonTexture/Label.text=text
		print(len(text)," ",$buttonTexture/Label.label_settings.font_size)
		if len(text)<=5:
			$buttonTexture/Label.label_settings.font_size=48
		elif len(text)<=8:
			$buttonTexture/Label.label_settings.font_size=42
		elif len(text)<=10:
			$buttonTexture/Label.label_settings.font_size=42
			$buttonTexture/Label.label_settings.font=preload("res://Baloo2-Medium.ttf")
			$buttonTexture/Label.label_settings.shadow_offset.y=2
		else:
			$buttonTexture/Label.label_settings.font_size=36
			$buttonTexture/Label.label_settings.font=preload("res://Baloo2-Medium.ttf")
			$buttonTexture/Label.label_settings.shadow_offset.y=2
		#print(len(text)," ",$buttonTexture/Label.label_settings.font_size)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$buttonTexture.texture_normal=texture
	await create_tween().tween_interval(idle_delay).finished
	print(scale_diff)
	button_idle_anim(self,scale_diff,modulate_diff,idle_time)
	nodeScale=self.scale*scaleMul
	nodeModulate=self.modulate*Color(modulateMul,modulateMul,modulateMul,1)
	Globals.tintWithTheme([$buttonTexture])
	await $urgent.create_tween().tween_interval(0.2).finished
	$urgent.visible=urgentVisible
	if urgentVisible:
		if veryUrgent:
			$urgent.modulate=modulateRedUrgent
		else:
			$urgent.modulate=modulateGreenUrgent
	if urgentVisible:
		pulseUrgent()

func pulseUrgent():
	var prevScale=$urgent.scale
	#var prevModulate=$urgent.modulate
	var tween = $urgent.create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_OUT)
	var newScale=prevScale*1.06
	@warning_ignore("unused_variable")
	var newModulate=Color(1,0.88,0.84,1)
	tween.tween_property($urgent,"scale",newScale,0.1).set_trans(Tween.TRANS_CUBIC)
	#tween.tween_property($urgent,"modulate",newModulate,0.1).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property($urgent,"scale",prevScale,0.2).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	#tween.tween_property($urgent,"modulate",prevModulate,0.2).set_trans(Tween.TRANS_SINE).set_delay(0.1)
	tween.tween_callback(func():
		pulseUrgent()).set_delay(2)

func button_idle_anim(node,scaleDiff,modulateDiff,time):
	var tween =node.create_tween()
	idleTween=tween
	tween.set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	@warning_ignore("unused_variable")
	var prevPos=node.position
	tween.tween_property(node,"scale",node.scale*(1-scaleDiff),time/2)
	var mod=node.modulate*(Color(1,1,1,1)-Color(modulateDiff,modulateDiff,modulateDiff,0))
	tween.tween_property(node,"modulate",mod,time/2)
	tween.tween_callback(func():
		await get_tree().create_timer(time/12).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
	)
	#var position=prevPos+node.scale*scaleDiff*node.texture_normal.get_size()/2
	#tween.tween_property(node,"position",position,time/2)
	tween.tween_property(node,"scale",node.scale*(1+scaleDiff),time/2).set_delay(time/2)
	mod=node.modulate*(Color(1,1,1,1)+Color(modulateDiff,modulateDiff,modulateDiff,0))
	tween.tween_property(node,"modulate",mod,time/2).set_delay(time/2)
	tween.tween_callback(func():
		await get_tree().create_timer(time/12).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
	)
	#position=prevPos-node.scale*scaleDiff*node.texture_normal.get_size()/2
	#tween.tween_property(node,"position",position,time/2).set_delay(time/2)

@warning_ignore("shadowed_variable")
func button_down_anim(node,scaleMul,modulateMul,time):
	if !disabled:
		if idleTween is Tween:
			idleTween.kill()
		var tween =node.create_tween()
		tween.set_parallel(true)
		tween.set_trans(Tween.TRANS_QUAD)
		if nodeScale==null:
			nodeScale=node.scale
		if nodeModulate==null:
			nodeModulate=node.modulate
		tween.tween_property(node,"scale",nodeScale*scaleMul,time)
		var mod=nodeModulate*Color(modulateMul,modulateMul,modulateMul,1)
		tween.tween_property(node,"modulate",mod,time)
		#var position=node.position+node.scale*(1-scaleMul)*node.texture_normal.get_size()/2
		#tween.tween_property(node,"position",position,time)
	else:
		Globals.deniedAnim(self)
	
@warning_ignore("shadowed_variable")
func button_up_anim(node,scaleMul,modulateMul,time):
	var tween =node.create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	if nodeScale==null:
		nodeScale=node.scale
	if nodeModulate==null:
		nodeModulate=node.modulate
	tween.tween_property(node,"scale",nodeScale*(scaleMul+0.05),time*0.4)
	var mod=nodeModulate*Color(modulateMul+0.05,modulateMul+0.05,modulateMul+0.05,1)
	tween.tween_property(node,"modulate",mod,time*0.4)
	tween.tween_callback(func():
		Vibration.vibrate_short()
		$"/root/GlobalSounds/buttonClick".play()
	).set_delay(time*0.4)
	tween.tween_property(node,"scale",nodeScale*scaleMul,time*0.6).set_delay(time*0.4)
	mod=nodeModulate*Color(modulateMul,modulateMul,modulateMul,1)
	tween.tween_property(node,"modulate",mod,time*0.6).set_delay(time*0.4)
	tween.tween_callback(func():
		button_idle_anim(self,scale_diff,modulate_diff,idle_time)
	).set_delay(time)
	
func _on_button_texture_button_down() -> void:
	button_down_anim(self,scaleMul,modulateMul,time_down)
	

func _on_button_texture_button_up() -> void:
	button_up_anim(self,1/scaleMul,1/modulateMul,time_up)

func _on_button_texture_pressed() -> void:
	emit_signal("button_pressed")
	if scene !="":
		TransitionLayer.trans((scene),prevSceneNode)
	
