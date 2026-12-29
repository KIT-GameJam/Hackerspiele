extends MicroGame

const train_scene: PackedScene = preload("res://microgames/train_pain/sbahn.tscn")

const PREFIXES := [
	"Uwu",
	"Owo",
	"Eumel",
	"Ödel",
	"Ober",
	"Unter",
	"Mittel",
	"Edel",
	"Adels",
	"Marx"
]

const MIDFIXES := [
	"zwischen",
	"mittels",
	"übels",
	"eumels",
	"am",
	"um",
]

const POSTFIXES := [
	"hausen",
	"bach",
	"stadt",
	"burg",
	"burgen",
	"dorf",
	"weiler",
	"kaff",
	"heim",
	"berg",
	"grad"
]

var expected_namevec: Array[int]
var expected_name: String
var delay := 0

static func new_bahnnr() -> String:
	if randi_range(0, 2) == 0:
		return "RE" + str(randi_range(1, 99)) + " "
	else:
		return "S" + str(randi_range(1, 12)) + " "

static func new_namevec() -> Array[int]:
	return [
		randi_range(0, len(PREFIXES) - 1),
		randi_range(0, len(POSTFIXES) - 1),
		randi_range(0, len(MIDFIXES) - 1) if randi_range(0, 3) == 0 else -1,
	]

static func concatjoin(a: String, b: String) -> String:
	var alen := a.length()
	if a[alen - 1] == b[0]:
		return a + b.substr(1)
	return a + b

static func name_from_namevec(arr: Array[int]) -> String:
	var s: String = PREFIXES[arr[0]]
	if arr[2] >= 0:
		s = concatjoin(s, MIDFIXES[arr[2]])
	return concatjoin(s, POSTFIXES[arr[1]])

func _ready() -> void:
	expected_namevec = new_namevec()
	expected_name = name_from_namevec(expected_namevec)
	$Sign/Label.text = "Travel to " + expected_name
	delay = randi_range(0, 4)
	for i in range(2):
		spawn_train(i)

func spawn_train(gleis: int) -> void:
	var train: Node2D = train_scene.instantiate()
	add_child(train)
	var is_large := randi() & 1 != 0
	train.gleis = gleis
	train.respawner = self
	train.build_train(2 if is_large else 1)
	train.scale.x = 20.0
	var xdest := randf_range(650.0 if gleis == 0 else 500.0, 1250.0)
	var bname: String
	if delay == 0:
		bname = expected_name
		delay = randi_range(2, 4)
	else:
		var bnamevec := expected_namevec.duplicate()
		while true:
			var bnewnamevec := new_namevec()
			var i := randi_range(0, 2)
			bnamevec[i] = bnewnamevec[i]
			bname = name_from_namevec(bnamevec)
			if bname != expected_name:
				break
		delay -= 1
	train.set_text(new_bahnnr(), bname)
	train.spawn_at(xdest, randi() & 1 != 0)

func respawn_train(gleis: int) -> void:
	var tween := create_tween()
	tween.tween_interval(randf_range(0.1, 1.2))
	tween.tween_callback(func(): spawn_train(gleis))

func board(bname: String) -> void:
	finished.emit(Result.Win if bname == expected_name else Result.Loss)
