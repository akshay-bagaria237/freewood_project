extends Node2D
signal claimPressed

func _on_claim_button_button_pressed() -> void:
	emit_signal("claimPressed")
