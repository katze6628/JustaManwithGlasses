extends RefCounted
## Bouwstenen van het menu: kleuren, lettertype, keuzes met pijltjes, schakelaars, schuiven en toetsplaatjes. Alles getekend, geen losse plaatjes.
const WIT := Color(.96, .965, .97); const ZACHT := Color(.72, .74, .77); const STIL := Color(.50, .53, .57); const ACC := Color(1.0, .74, .30); const LIJN := Color(1, 1, 1, .075)
static var _f := {}
const O_ := preload("res://scripts/nl_menudelen.gd")
static func letter(vet := false) -> Font:
	if not _f.has(vet): var v := FontVariation.new(); v.base_font = ThemeDB.fallback_font; v.variation_embolden = .55 if vet else .08; v.spacing_glyph = 0; _f[vet] = v
	return _f[vet]
static func vlak(k: Color, r := 8, rand := Color(0, 0, 0, 0), b := 0, m := Vector2(18, 10)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = k; s.set_corner_radius_all(r); s.corner_detail = 10; s.border_color = rand; s.set_border_width_all(b); s.content_margin_left = m.x; s.content_margin_right = m.x; s.content_margin_top = m.y; s.content_margin_bottom = m.y; return s
static func thema() -> Theme:
	var t := Theme.new(); t.default_font = letter(); t.default_font_size = 18
	var sb := vlak(Color(1, 1, 1, .16), 3, Color(0, 0, 0, 0), 0, Vector2(3, 3)); t.set_stylebox("grabber", "VScrollBar", sb); t.set_stylebox("grabber_highlight", "VScrollBar", vlak(Color(1, 1, 1, .32), 3, Color(0, 0, 0, 0), 0, Vector2(3, 3))); t.set_stylebox("grabber_pressed", "VScrollBar", vlak(ACC, 3, Color(0, 0, 0, 0), 0, Vector2(3, 3))); t.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new()); t.set_stylebox("focus", "ScrollContainer", StyleBoxEmpty.new())
	var ba := vlak(Color(1, 1, 1, .14), 3, Color(0, 0, 0, 0), 0, Vector2(0, 3)); var vo := vlak(ACC, 3, Color(0, 0, 0, 0), 0, Vector2(0, 3)); t.set_stylebox("slider", "HSlider", ba); t.set_stylebox("grabber_area", "HSlider", vo); t.set_stylebox("grabber_area_highlight", "HSlider", vo); t.set_icon("grabber", "HSlider", rondje(18, WIT)); t.set_icon("grabber_highlight", "HSlider", rondje(22, WIT)); t.set_icon("grabber_disabled", "HSlider", rondje(18, STIL)); return t
static func rondje(n: int, k: Color) -> ImageTexture:
	var im := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n: for x in n: im.set_pixel(x, y, Color(k.r, k.g, k.b, clampf(n * .5 - Vector2(x + .5, y + .5).distance_to(Vector2(n, n) * .5), 0, 1)))
	return ImageTexture.create_from_image(im)
static func waas() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type canvas_item; uniform sampler2D s : hint_screen_texture, repeat_disable, filter_linear_mipmap; void fragment(){ vec3 k=vec3(0.); float w=0.; for(int i=0;i<16;i++){ float a=float(i)*2.39996; float r=sqrt((float(i)+.5)/16.)*.020; vec2 o=vec2(cos(a),sin(a)*1.78)*r; k+=textureLod(s,SCREEN_UV+o,3.5).rgb; w+=1.; } k/=w; k=mix(vec3(dot(k,vec3(.3,.6,.1))),k,.55); vec3 d=vec3(.030,.036,.046); COLOR=vec4(mix(k*.55,d,mix(.90,.38,smoothstep(.05,.95,UV.x))),1.); }"; return m
static func tekst(o: Node, t: String, n: int, k := WIT, vet := false) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", letter(vet)); l.add_theme_font_size_override("font_size", n); l.add_theme_color_override("font_color", k); o.add_child(l); return l
static func kop(o: Node, t: String) -> void:
	var m := MarginContainer.new(); m.add_theme_constant_override("margin_top", 26 if o.get_child_count() > 0 else 0); m.add_theme_constant_override("margin_bottom", 8); m.add_theme_constant_override("margin_left", 16); o.add_child(m); tekst(m, t, 17, ACC, true)
static func waarde(h: Node) -> Label: var l := tekst(h, "", 17, WIT); l.custom_minimum_size.x = 72; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; return l
static func schuif(a: float, b: float, s: float) -> HSlider:
	var x := HSlider.new(); x.min_value = a; x.max_value = b; x.step = s; x.custom_minimum_size = Vector2(300, 30); x.size_flags_vertical = Control.SIZE_SHRINK_CENTER; x.scrollable = false; return x
static func knop(t: String, vol := false) -> Button:
	var k := Button.new(); k.text = t; k.custom_minimum_size = Vector2(124, 44); k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; k.add_theme_font_override("font", letter(true)); k.add_theme_font_size_override("font_size", 17)
	var ink := Color(.07, .06, .04) if vol else WIT; for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: k.add_theme_color_override(c, ink)
	k.add_theme_color_override("font_disabled_color", Color(1, 1, 1, .28)); k.add_theme_stylebox_override("normal", vlak(ACC if vol else Color(1, 1, 1, .09))); k.add_theme_stylebox_override("hover", vlak(ACC.lightened(.18) if vol else Color(1, 1, 1, .17))); k.add_theme_stylebox_override("pressed", vlak(ACC.darkened(.15) if vol else Color(1, 1, 1, .24))); k.add_theme_stylebox_override("disabled", vlak(Color(1, 1, 1, .045))); k.add_theme_stylebox_override("focus", vlak(Color(0, 0, 0, 0), 8, WIT, 2)); return k
static func toetsen(l: Array) -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 6); h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for t in l: var p := PanelContainer.new(); var s := vlak(Color(1, 1, 1, .10), 6, Color(1, 1, 1, .16), 1, Vector2(11, 3)); s.border_width_bottom = 3; p.add_theme_stylebox_override("panel", s); p.custom_minimum_size.x = 36; h.add_child(p); var q := tekst(p, t, 16, WIT, true); q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return h
static func vraag(t: String) -> Control:
	var d := ColorRect.new(); d.color = Color(0, 0, 0, .62); d.set_anchors_preset(Control.PRESET_FULL_RECT); var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); d.add_child(c); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", vlak(Color(.095, .108, .125, 1), 14, Color(1, 1, 1, .08), 1, Vector2(34, 28))); c.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); p.add_child(v); tekst(v, t, 28, WIT, true); d.set_meta("tekst", tekst(v, "", 17, ZACHT)); var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_END; r.add_theme_constant_override("separation", 10); v.add_child(r); d.set_meta("rij", r); return d
# ------------------------------------------------------------------ onderdelen
class Bril extends Control:
	func _draw() -> void:
		for x in [16.0, 48.0]: draw_arc(Vector2(x, 15), 12, 0, TAU, 40, ACC, 3.0, true)
		draw_arc(Vector2(32, 15), 5.5, PI, TAU, 14, ACC, 3.0, true)
class Nav extends Button:
	var actief := false; var naam := ""; var groot := false; var x := 0.0
	func zet(t: String, g := false) -> void:
		naam = t; groot = g; custom_minimum_size = Vector2(250, 46); focus_mode = Control.FOCUS_ALL; for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
	func _process(d: float) -> void:
		var n := 1.0 if actief or is_hovered() or has_focus() else 0.0
		if absf(n - x) > .001: x = lerpf(x, n, 1.0 - exp(-d * 18.0)); queue_redraw()
	func _draw() -> void:
		var k: Color = (WIT if actief else ZACHT).lerp(WIT, x)
		if groot: draw_style_box(O_.vlak(ACC.lightened(x * .15), 8), Rect2(Vector2.ZERO, size)); k = Color(.07, .06, .04)
		elif actief or x > .01: draw_style_box(O_.vlak(Color(1, 1, 1, .10 if actief else .055 * x), 8), Rect2(Vector2.ZERO, size))
		if actief: draw_style_box(O_.vlak(ACC, 2), Rect2(0, 12, 4, size.y - 24))
		if has_focus() and not actief: draw_style_box(O_.vlak(Color(0, 0, 0, 0), 8, Color(1, 1, 1, .5), 2), Rect2(Vector2.ZERO, size))
		var f: Font = O_.letter(actief or groot); draw_string(f, Vector2(18 + (4 * x if not groot else 0.0), size.y * .5 + 7), naam, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, k)
class Rij extends HBoxContainer:
	signal wijs
	var x := 0.0; var op := false
	func zet(t: String) -> void:
		custom_minimum_size.y = 56; add_theme_constant_override("separation", 14); mouse_filter = Control.MOUSE_FILTER_PASS; var a := Control.new(); a.custom_minimum_size.x = 2; add_child(a); var l: Label = O_.tekst(self, t, 19, WIT); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size_flags_vertical = Control.SIZE_FILL
	func erbij(c: Control) -> void: add_child(c); c.focus_entered.connect(func(): wijs.emit())
	func _process(d: float) -> void:
		if not is_visible_in_tree(): return
		var in_ := get_global_rect().has_point(get_global_mouse_position())
		if in_ and not op: wijs.emit()
		op = in_; var f := in_; var fo := get_viewport().gui_get_focus_owner()
		if fo and is_ancestor_of(fo): f = true
		var n := 1.0 if f else 0.0
		if absf(n - x) > .001: x = lerpf(x, n, 1.0 - exp(-d * 20.0)); queue_redraw()
	func _draw() -> void:
		if x > .01: draw_style_box(O_.vlak(Color(1, 1, 1, .055 * x), 8), Rect2(0, 2, size.x, size.y - 4))
		draw_line(Vector2(16, size.y - .5), Vector2(size.x - 16, size.y - .5), LIJN, 1.0)
class Keuze extends Control:
	## een waarde met een pijl links en rechts; ook met de pijltjestoetsen en het muiswiel is er te wisselen
	signal item_selected(i: int)
	var items: Array = []; var uit := {}; var selected := 0:
		set(v): selected = v; queue_redraw()
	func zet(l: Array) -> void: items = l; custom_minimum_size = Vector2(300, 40); size_flags_vertical = Control.SIZE_SHRINK_CENTER; focus_mode = Control.FOCUS_ALL; mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	func set_item_disabled(i: int, d: bool) -> void: uit[i] = d
	func stap(d: int) -> void:
		var i: int = selected
		for k in items.size():
			i += d
			if i < 0 or i >= items.size(): return
			if not uit.get(i, false): selected = i; item_selected.emit(i); return
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: grab_focus(); stap(-1 if e.position.x < size.x * .5 else 1); accept_event()
		elif e.is_action_pressed("ui_left", true): stap(-1); accept_event()
		elif e.is_action_pressed("ui_right", true) or e.is_action_pressed("ui_accept"): stap(1); accept_event()
		elif e is InputEventMouseMotion: queue_redraw()
	func _notification(w: int) -> void: if w in [NOTIFICATION_MOUSE_ENTER, NOTIFICATION_MOUSE_EXIT, NOTIFICATION_FOCUS_ENTER, NOTIFICATION_FOCUS_EXIT]: queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size); var m := get_local_mouse_position(); var in_ := r.has_point(m); draw_style_box(O_.vlak(Color(1, 1, 1, .08), 8, WIT if has_focus() else Color(0, 0, 0, 0), 2 if has_focus() else 0), r)
		for z in [-1, 1]:
			var kan := false; var i: int = selected + z
			while i >= 0 and i < items.size():
				if not uit.get(i, false): kan = true; break
				i += z
			var c := Vector2(20 if z < 0 else size.x - 20, size.y * .5); var k := Color(1, 1, 1, .18) if not kan else (ACC if in_ and (m.x < size.x * .5) == (z < 0) else ZACHT); draw_polyline(PackedVector2Array([c + Vector2(-z * 3.5, -6.5), c + Vector2(z * 3.5, 0), c + Vector2(-z * 3.5, 6.5)]), k, 2.5, true)
		var n := items.size(); draw_string(O_.letter(true), Vector2(36, size.y * .5 + 3), str(items[clampi(selected, 0, n - 1)]), HORIZONTAL_ALIGNMENT_CENTER, size.x - 72, 17, WIT); var b := minf(16.0, (size.x - 90) / n); var x0 := (size.x - b * n) * .5
		for i in n: draw_style_box(O_.vlak(ACC if i == selected else Color(1, 1, 1, .05 if uit.get(i, false) else .20), 1), Rect2(x0 + i * b + 1.5, size.y - 9, b - 3, 3))
class Schakel extends Button:
	var x := 0.0
	func _init() -> void:
		toggle_mode = true; custom_minimum_size = Vector2(56, 32); size_flags_vertical = Control.SIZE_SHRINK_CENTER; mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
	func _process(d: float) -> void:
		var n := 1.0 if button_pressed else 0.0
		if absf(n - x) > .001: x = lerpf(x, n, 1.0 - exp(-d * 20.0)); queue_redraw()
	func _draw() -> void:
		var r := Rect2(1, 2, 54, 28); draw_style_box(O_.vlak(Color(1, 1, 1, .16).lerp(ACC, x), 14, WIT if has_focus() else Color(0, 0, 0, 0), 2 if has_focus() else 0), r); draw_circle(Vector2(lerpf(15.5, 40.5, x), 16), 10, WIT.lerp(Color(.10, .08, .05), x), true, -1, true)
class Stil extends Button:
	func _init() -> void:
		toggle_mode = true; custom_minimum_size = Vector2(38, 38); size_flags_vertical = Control.SIZE_SHRINK_CENTER; mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; toggled.connect(func(_b): queue_redraw()); for s in ["normal", "pressed", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", O_.vlak(Color(1, 1, 1, .10))); add_theme_stylebox_override("focus", O_.vlak(Color(0, 0, 0, 0), 8, WIT, 2))
	func _draw() -> void:
		var c := size * .5; var k := Color(1, .42, .34) if button_pressed else ZACHT; draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -4), c + Vector2(-5, -4), c + Vector2(1, -9), c + Vector2(1, 9), c + Vector2(-5, 4), c + Vector2(-10, 4)]), k)
		if button_pressed: draw_line(c + Vector2(5, -4), c + Vector2(12, 4), k, 2.2, true); draw_line(c + Vector2(12, -4), c + Vector2(5, 4), k, 2.2, true)
		else: draw_arc(c + Vector2(1, 0), 6, -.8, .8, 10, k, 2.2, true); draw_arc(c + Vector2(1, 0), 11, -.8, .8, 14, k, 2.2, true)
