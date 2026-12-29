extends MicroGame

enum Topping {
	MUSHROOM,
	CHEESE,
	PEPERONI,
	MARSHMALOW
}

func _ready() -> void:
	finished.emit(Result.Win)
