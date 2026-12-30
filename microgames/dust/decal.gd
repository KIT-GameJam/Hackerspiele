extends Decal

@export var text_to_display: String = "Text"

@onready var viewport: SubViewport = $SubViewport
@onready var label: Label = $SubViewport/Control/Label

func _ready() -> void:
	label.text = text_to_display

	viewport.size.x = roundi(viewport.size.y * size.x / size.z)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

	await RenderingServer.frame_post_draw

	var image: Image = viewport.get_texture().get_image()
	texture_albedo = ImageTexture.create_from_image(image)
