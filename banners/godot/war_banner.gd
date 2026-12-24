## KanaWorks SAKUGA VFX - war banner with a logo slot (MIT). Works for 2D (Node2D parent) and 3D (Node3D parent).
class_name WarBanner

const DIR := "res://banners/"
const PIVOT := Vector2(0.1025, 0.991)     # tip of the pole, in the square cell

static func _fill(m: ShaderMaterial, id: String, logo: Texture2D) -> void:
	var p := DIR + id + "/" + id
	m.set_shader_parameter("coord_sheet", load(p + "_uv.png"))
	m.set_shader_parameter("shade_sheet", load(p + "_shade.png"))
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p + ".banner.json"))
	m.set_shader_parameter("cloth_luma", meta.slot.cloth_luma)
	set_logo(m, logo)

## Swap the logo at any time, for example when a player picks a clan emblem. null = blank cloth.
static func set_logo(m: ShaderMaterial, logo: Texture2D) -> void:
	m.set_shader_parameter("logo", logo)
	m.set_shader_parameter("has_logo", 1.0 if logo else 0.0)
	m.set_shader_parameter("logo_aspect", logo.get_size().aspect() if logo else 1.0)

## Repaint the cloth. strength 0 gives the original colour back.
static func set_cloth(m: ShaderMaterial, colour: Color, strength := 1.0) -> void:
	m.set_shader_parameter("dye", Color(colour, strength))

static func make_2d(id: String, logo: Texture2D = null, height := 512.0) -> Polygon2D:
	var tex: Texture2D = load(DIR + id + "/" + id + ".png")
	var s := Vector2(height, height)
	var o := -PIVOT * s
	var q := Polygon2D.new()
	q.polygon = PackedVector2Array([o, o + Vector2(s.x, 0), o + s, o + Vector2(0, s.y)])
	var t := tex.get_size()
	q.uv = PackedVector2Array([Vector2.ZERO, Vector2(t.x, 0), t, Vector2(0, t.y)])
	q.texture = tex
	var m := ShaderMaterial.new()
	m.shader = load(DIR + "godot/war_banner_2d.gdshader")
	_fill(m, id, logo)
	q.material = m
	return q

static func make_3d(id: String, logo: Texture2D = null, height := 6.2) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(height, height)
	mesh.center_offset = Vector3((0.5 - PIVOT.x) * mesh.size.x, (PIVOT.y - 0.5) * mesh.size.y, 0)
	var m := ShaderMaterial.new()
	m.shader = load(DIR + "godot/war_banner_3d.gdshader")
	m.set_shader_parameter("sheet", load(DIR + id + "/" + id + ".png"))
	_fill(m, id, logo)
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	return n
