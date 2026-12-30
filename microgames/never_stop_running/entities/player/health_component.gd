extends HealthComponent


func kill():
	(owner as Player2D).died.emit()
