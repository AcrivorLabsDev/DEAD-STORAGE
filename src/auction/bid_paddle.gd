@tool
class_name BidPaddle
extends Node3D
## Covers the stock paddle number with a clean part of the same atlas.

const PRINTED_NUMBER: Rect2i = Rect2i(212, 399, 22, 14)
const CLEAN_FACE: Vector2i = Vector2i(223, 398)

static var _material: StandardMaterial3D


func _ready() -> void:
	var paddle: MeshInstance3D = $Model/SM_SSF_Paddle_A
	if _material == null:
		var source: StandardMaterial3D = paddle.mesh.surface_get_material(0) as StandardMaterial3D
		var atlas: Image = source.albedo_texture.get_image().duplicate() as Image
		if atlas.is_compressed() and atlas.decompress() != OK:
			push_error("Could not read the paddle atlas.")
			return
		# Both sides use this same atlas region. Keep the bevel, rim and handle texels.
		atlas.clear_mipmaps()
		atlas.fill_rect(PRINTED_NUMBER, atlas.get_pixelv(CLEAN_FACE))
		_material = source.duplicate() as StandardMaterial3D
		_material.albedo_texture = ImageTexture.create_from_image(atlas)
		_material.albedo_color = Color(0.88, 0.86, 0.83)
	paddle.material_override = _material
