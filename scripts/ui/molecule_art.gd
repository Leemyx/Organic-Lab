extends RefCounted
## Shared textures and geometry for the molecular canvas.

static var sphere_outline := PackedVector2Array()
static var sphere_uv := PackedVector2Array()

static func radial(colors: Array[Color], highlight: Vector2) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0, 0.48, 1])
	gradient.colors = PackedColorArray(colors)
	texture.gradient = gradient
	texture.width = 96
	texture.height = 96
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = highlight
	texture.fill_to = Vector2(0.92, 0.76)
	return texture

static func sphere(item: CanvasItem, texture: Texture2D, center: Vector2, radius: float) -> void:
	if sphere_outline.is_empty():
		for index in 40:
			var point := Vector2.from_angle(TAU * index / 40.0)
			sphere_outline.append(point)
			sphere_uv.append(Vector2(0.5, 0.5) + point * 0.5)
	var vertices := PackedVector2Array()
	vertices.resize(sphere_outline.size())
	for index in sphere_outline.size():
		vertices[index] = center + sphere_outline[index] * radius
	item.draw_polygon(vertices, PackedColorArray([Color.WHITE]), sphere_uv, texture)
