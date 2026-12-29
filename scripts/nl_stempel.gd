extends CanvasLayer
## Klein rechtsboven, altijd in beeld: in welke staat het spel is, welke versie dit is en wanneer die gemaakt is.
## De staat staat in project.godot (config/staat) en blijft pre-alpha tot de maker zelf zegt dat het af is.
var l: Label
static func regel() -> String:
	var s := func(k: String) -> String: return str(ProjectSettings.get_setting("application/config/" + k, ""))
	return "  ".join([s.call("staat"), s.call("version"), s.call("bouw")].filter(func(q): return q != ""))
func _ready() -> void:
	layer = 120; process_mode = Node.PROCESS_MODE_ALWAYS; l = Label.new(); l.text = regel(); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.add_theme_font_size_override("font_size", 13); l.add_theme_color_override("font_color", Color(1, 1, 1, .62)); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .55)); l.add_theme_constant_override("outline_size", 4)
	add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 0); l.grow_horizontal = Control.GROW_DIRECTION_BEGIN; l.offset_right = -12; l.offset_top = 6
