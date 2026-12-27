extends CanvasLayer
## Teksten, twee dunne balken en het zwarte scherm.
var fx: ColorRect; var zwart: ColorRect; var onder: Label; var hint: Label; var keuze: Label; var mid: Label; var titel: Label; var sub: Label; var medisch: Label
var b_hp: ColorRect; var b_ad: ColorRect; var balken: Control
var onder_t := 0.0; var hint_t := 0.0; var klap := 0.0; var ruis := 0.0
func _l(maat: int, kleur := Color(.93, .92, .88)) -> Label:
	var l := Label.new(); l.add_theme_font_size_override("font_size", maat); l.add_theme_color_override("font_color", kleur)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .9)); l.add_theme_constant_override("shadow_offset_y", 2); l.add_theme_constant_override("shadow_outline_size", 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(l); return l
func _plek(c: Control, l: float, t: float, r: float, b: float) -> void:
	c.anchor_left = l; c.anchor_top = t; c.anchor_right = r; c.anchor_bottom = b
	c.offset_left = 0; c.offset_top = 0; c.offset_right = 0; c.offset_bottom = 0
func _ready() -> void:
	fx = ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/scherm.gdshader"); fx.material = m
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(fx); _plek(fx, 0, 0, 1, 1)
	balken = Control.new(); balken.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(balken); _plek(balken, .40, .955, .60, .97); balken.modulate.a = 0
	for i in 2:
		var bg := ColorRect.new(); bg.color = Color(0, 0, 0, .55); balken.add_child(bg); _plek(bg, 0, i * .7, 1, i * .7 + .4)
		var v := ColorRect.new(); v.color = Color(.86, .84, .8) if i == 0 else Color(.45, .62, .68); balken.add_child(v); _plek(v, 0, i * .7, 1, i * .7 + .4)
		if i == 0: b_hp = v
		else: b_ad = v
	keuze = _l(24); _plek(keuze, .25, .66, .75, .80)
	medisch = _l(26, Color(.72, .90, 1.0)); _plek(medisch, .55, .70, .97, .86); medisch.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	zwart = ColorRect.new(); zwart.color = Color.BLACK; zwart.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(zwart); _plek(zwart, 0, 0, 1, 1)
	onder = _l(26); _plek(onder, .18, .82, .82, .92)
	hint = _l(19, Color(.78, .78, .75)); _plek(hint, .15, .04, .85, .13)
	mid = _l(30); _plek(mid, .1, .06, .9, .94)
	titel = _l(84, Color(.96, .94, .9)); _plek(titel, 0, .16, 1, .5); sub = _l(24, Color(.7, .7, .68)); _plek(sub, .1, .5, .9, .92)
	var f := FontVariation.new(); f.base_font = ThemeDB.fallback_font; f.variation_embolden = 1.1; f.spacing_glyph = 10; titel.add_theme_font_override("font", f)
	for l in [onder, hint, mid, titel, sub, keuze, medisch]: l.text = ""
func _verward(t: String) -> String:
	## bij te veel prikkels komen woorden niet meer goed binnen
	var u := ""
	for c in t: u += c if c in " .,!?-\n\"" or randf() > ruis else "aeoshrn#~"[randi() % 9]
	return u
func zeg(wie: String, t: String, d := 3.2) -> void:
	if wie != "" and wie != "Jebbe" and ruis > .02: t = _verward(t)
	onder.text = (wie + ":  " + t) if wie != "" else t; onder_t = d
func tip(t: String, d := 6.0) -> void: hint.text = t; hint_t = d
func tick(dt: float, hp: float, ad: float, kleurloos: float) -> void:
	onder_t -= dt; hint_t -= dt; klap = maxf(0, klap - dt * 3.2)
	onder.modulate.a = move_toward(onder.modulate.a, 1.0 if onder_t > 0 else 0.0, dt * 6)
	hint.modulate.a = move_toward(hint.modulate.a, 1.0 if hint_t > 0 else 0.0, dt * 3)
	b_hp.anchor_right = clampf(hp, 0, 1); b_ad.anchor_right = clampf(ad, 0, 1)
	var m: ShaderMaterial = fx.material
	m.set_shader_parameter("pijn", clampf((.55 - hp) * 1.9, 0, 1)); m.set_shader_parameter("klap", klap); m.set_shader_parameter("kleurloos", kleurloos)
