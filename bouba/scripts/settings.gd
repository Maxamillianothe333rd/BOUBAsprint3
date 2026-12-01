extends Control


func _ready() -> void:
	$volume.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title.tscn")


func _on_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), value)
