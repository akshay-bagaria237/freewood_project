extends Node2D

var scenePath="res://scenes/beforeGame.tscn"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("loadingAnim")
	#await get_tree().create_tween().tween_interval(1.2).finished
	get_tree().change_scene_to_file(scenePath)
		
