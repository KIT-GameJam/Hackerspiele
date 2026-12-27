extends Node2D

func calc_width() -> float:
	return $Sprite.get_rect().size.x

func set_text(text: String) -> void:
	$SubViewport/Label.text = text
