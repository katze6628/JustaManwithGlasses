extends Control
## Opsporingsposter met een tekening door iemand die het echt heeft geprobeerd.
var erg := 0; var zaad := 1; var alleen_kop := false; var regels: Array = []; var getekend := false
var r := RandomNumberGenerator.new()
func _w(p: PackedVector2Array, d: float, k := Color(.10, .10, .12)) -> void:
	## bibberige potloodlijn, twee keer erover
	for s in 2:
		var q := PackedVector2Array()
		for i in p.size(): q.append(p[i] + Vector2(r.randf_range(-2.4, 2.4), r.randf_range(-2.4, 2.4)))
		draw_polyline(q, k, d * r.randf_range(.7, 1.15), true)
func _ov(c: Vector2, a: float, b: float, n := 22, hap := .12) -> PackedVector2Array:
	var q := PackedVector2Array()
	for i in n + 2: var u := TAU * i / n + .4; q.append(c + Vector2(cos(u) * a * (1 + hap * sin(u * 3 + zaad)), sin(u) * b * (1 + hap * .6 * sin(u * 2 + zaad * 2))))
	return q
func _t(t: String, y: float, g: int, k := Color(.08, .08, .09), vet := false) -> void:
	var f := ThemeDB.fallback_font; draw_multiline_string(f, Vector2(26, y), t, HORIZONTAL_ALIGNMENT_CENTER, size.x - 52, g, -1, k)
	if vet: draw_multiline_string(f, Vector2(28, y), t, HORIZONTAL_ALIGNMENT_CENTER, size.x - 52, g, -1, k)
func _draw() -> void:
	r.seed = zaad * 77 + erg; draw_rect(Rect2(Vector2.ZERO, size), Color(.90, .89, .84))
	var c := Vector2(size.x * .5, size.y * (.46 if not alleen_kop else .52)); var s := size.x / 512.0 * (1.0 if not alleen_kop else 1.25); var ink := Color(.12, .12, .15)
	draw_set_transform(c, r.randf_range(-.05, .05), Vector2(s, s)); var o := Vector2.ZERO
	_w(_ov(o, 98 + r.randf() * 14, 128, 26, .06), 4)      # hoofd: een aardappel
	for i in 9 + erg * 3: var x := -96 + i * 192.0 / (8 + erg * 3); _w(PackedVector2Array([Vector2(x, -84 - r.randf() * 20), Vector2(x + r.randf_range(-20, 20), -128 - r.randf() * 26), Vector2(x + r.randf_range(-26, 26), -60 + r.randf() * 24)]), 3.4, Color(.30, .20, .12))
	for k in [-1, 1]: _w(_ov(o + Vector2(k * 112, 4), 9, 14, 10), 3)      # de oren zijn te klein. ze wel
	for k in [-1, 1]: _w(_ov(o + Vector2(k * 47, -18), 43, 37, 18, .10), 9, Color(.05, .05, .06)); draw_circle(o + Vector2(k * 47 + r.randf_range(-12, 12), -16 + r.randf_range(-9, 9)), 6 + r.randf() * 5, ink)
	_w(PackedVector2Array([o + Vector2(-8, -22), o + Vector2(8, -24)]), 8, Color(.05, .05, .06)); _w(PackedVector2Array([o + Vector2(-3, -4), o + Vector2(-16, 36), o + Vector2(6, 40)]), 3.4)
	if erg <= 1: _w(PackedVector2Array([o + Vector2(-34, 74), o + Vector2(0, 68), o + Vector2(38, 78)]), 4)
	else:      # hoe erger de nacht, hoe meer tanden de getuige zich herinnert
		var mond := _ov(o + Vector2(0, 76), 46, 20, 16); _w(mond, 4)
		for i in 7: var x := -36 + i * 12.0; _w(PackedVector2Array([o + Vector2(x, 60), o + Vector2(x + 6, 78), o + Vector2(x + 12, 60)]), 2.4)
	if erg >= 1: for k in [-1, 1]: _w(PackedVector2Array([o + Vector2(k * 84, -78), o + Vector2(k * 20, -56)]), 7)
	if erg >= 3: for k in [-1, 1]: _w(PackedVector2Array([o + Vector2(k * 44, -122), o + Vector2(k * 66, -168), o + Vector2(k * 78, -112)]), 5, Color(.5, .08, .06))
	for i in 12: _w(PackedVector2Array([o + Vector2(-60 + i * 9, 100), o + Vector2(-66 + i * 9, 122)]), 1.6, Color(.35, .33, .33, .6))
	draw_set_transform(Vector2.ZERO)
	if alleen_kop: return
	_t("GEZOCHT", 92, 74, Color(.62, .06, .05), true); _t(regels[0] if regels.size() > 0 else "", 565, 33); _t(regels[1] if regels.size() > 1 else "", 690, 20, Color(.25, .25, .27))
static func textuur(ouder: Node, m: Vector2i, erg_: int, zaad_: int, kop_: bool, rg := []) -> ViewportTexture:
	var v := SubViewport.new(); v.size = m; v.render_target_update_mode = SubViewport.UPDATE_ONCE; v.disable_3d = true; ouder.add_child(v)
	var t: Control = load("res://scripts/tekening.gd").new(); t.size = Vector2(m); t.erg = erg_; t.zaad = zaad_; t.alleen_kop = kop_; t.regels = rg; v.add_child(t); return v.get_texture()
