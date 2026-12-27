extends Node2D

func calc_width() -> float:
	return $Sprite.get_rect().size.x

# this is needed
func set_text(_text: String) -> void:
	pass
