extends Control
## Titelscherm tijdens het laden. Kiest daarna de wereld: gewoon het mooie beeld, met --licht de lichtere versie.
const O := preload("res://scripts/nl_menudelen.gd"); const Inst := preload("res://scripts/instellingen.gd")
const ZINNEN := ["Rijd. Bots. Verpest je dag. Begin opnieuw.", "Nou, bedankt hè.", "Goede gameplay niet inbegrepen.", "De gevolgen zijn voor eigen rekening.", "Kwaliteit boven kwantiteit. Ook bij AI slop."]
var t := 0; var pad := "res://hd/open_wereld_hd.tscn"
func _ready() -> void:
	if "--licht" in OS.get_cmdline_user_args(): pad = "res://scenes/open_wereld.tscn"
	_verhuis(); Inst.lees(); Inst.scherm()
	var z := ColorRect.new(); z.color = Color(.035, .037, .042); z.set_anchors_preset(PRESET_FULL_RECT); add_child(z)
	var v := VBoxContainer.new(); v.set_anchors_preset(PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 14); add_child(v)
	var b := O.Bril.new(); b.custom_minimum_size = Vector2(150, 70); b.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(b)
	for q in [["DE MAN MET DE BRIL", 64, O.WIT, true], ["Je bent niet de held van deze wereld. Je bent gewoon iemand die er is.", 24, O.WIT, false], [ZINNEN.pick_random(), 17, O.ZACHT, false], ["Laden ...", 16, O.ZACHT, false]]: var l := O.tekst(v, q[0], q[1], q[2], q[3]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
func _process(_d: float) -> void:
	t += 1      # eerst het scherm tonen, dan pas zwaar laden
	if t == 4 and get_tree().change_scene_to_file(pad) != OK: push_error("De wereld kon niet laden: " + pad)
func _verhuis() -> void:
	## instellingen meenemen van toen het spel nog anders heette
	var oud := OS.get_user_data_dir().get_base_dir().path_join("Just a Man with Glasses")
	for f in ["instellingen.cfg", "rijden.cfg"]:
		if not FileAccess.file_exists("user://" + f) and FileAccess.file_exists(oud.path_join(f)): DirAccess.copy_absolute(oud.path_join(f), ProjectSettings.globalize_path("user://" + f))
