extends Node2D

var now=0
var hours_left=0
var minutes_left=0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$comeBackLater.text="Come Back\nLater"
	$continuePlaying.text="Continue\nPlaying"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	now = Time.get_unix_time_from_system()-60
	hours_left=floori((6*60*60 - now + Globals.prevChestTime)/3600.0)
	minutes_left=floori((6*60*60 - now + Globals.prevChestTime)/60.0)-hours_left*60
	if hours_left>0:
		$Label2.text = "The chest will be ready in\n"+str(hours_left)+"h " + str(minutes_left)+" m"
	elif (hours_left==0):
		$Label2.text = "The chest will be ready in\n"+ str(minutes_left)+" min"


func _on_continue_playing_button_pressed() -> void:
	Analytics.log_button_with_data_pressed("continue_playing","reminder",hours_left)
	TransitionLayer.trans(("res://scenes/gameArea.tscn"),$"/root/GameArea")

func _on_come_back_later_button_pressed() -> void:
	Analytics.log_button_with_data_pressed("come_back_later","reminder",hours_left)
	get_tree().quit()
