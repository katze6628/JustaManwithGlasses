extends Control
## Eén vel met Nederlandse verkeersborden, straatnamen, winkelgevels en kentekens. Namen en kentekens zijn verzonnen (met klinkers erin, die geeft de RDW niet uit).
const S := 2048.0
const STRAAT := ["Lijsterhof", "Merelstraat", "Spreeuwenlaan", "Dijkgraafweg", "Kwikstaart", "Vinkenpad", "Industrieweg", "Polderweg"]
const WINKEL := [["Snackbar 't Hoekje", Color(.72, .10, .07), Color(.98, .95, .86)], ["BUURTSUPER", Color(.05, .30, .16), Color(.97, .97, .94)], ["Tandarts Wim", Color(.86, .90, .91), Color(.08, .28, .38)], ["Kapsalon Knip & Klaar", Color(.13, .13, .15), Color(.92, .86, .74)], ["Bloemen van Rie", Color(.93, .91, .84), Color(.30, .42, .18)], ["Fietsen De Trapper", Color(.10, .20, .38), Color(.95, .95, .95)], ["Loodgieter Hendriks & Zn.", Color(.80, .80, .78), Color(.12, .20, .34)], ["Opslag Polderweg", Color(.88, .62, .10), Color(.10, .10, .10)]]
const KENT := ["AE-04-OU", "8-IEK-51", "OE-731-A", "39-AOU-2", "U-208-IE", "EI-55-OA", "6-UAE-09", "71-OI-EU"]
static func vak(n: String, i := 0) -> Rect2:
	match n:
		"rond": return Rect2(i * 256, 0, 256, 256)
		"straat": return Rect2(0 if i < 4 else 1024, 256 + (i % 4) * 128, 1024, 128)
		"winkel": return Rect2(0, 768 + i * 128, 2048 * .5, 128)
		"kent": return Rect2(1024 + (i % 2) * 512, 768 + (i / 2) * 128, 512, 112)
		"halte": return Rect2(1024, 1280, 256, 384)
	return Rect2()
func _t(p: Vector2, t: String, w: float, g: int, k: Color, vet := 0) -> void:
	var f = ThemeDB.fallback_font
	for d in vet + 1: draw_string(f, p + Vector2(d, 0), t, HORIZONTAL_ALIGNMENT_CENTER, w, g, k)
func _draw() -> void:
	var W = Color(.93, .93, .91); var R = Color(.70, .03, .05); var B = Color(.01, .16, .47); var Z = Color(.04, .04, .05); var c = func(i: int) -> Vector2: return Vector2(i * 256 + 128, 128)
	# 0 zone 30
	draw_rect(Rect2(8, 8, 240, 240), W); _t(Vector2(8, 62), "ZONE", 240, 52, Z, 2); draw_circle(Vector2(128, 156), 84, R); draw_circle(Vector2(128, 156), 64, W); _t(Vector2(8, 184), "30", 240, 82, Z, 3)
	# 1 parkeren
	draw_rect(Rect2(264, 8, 240, 240), W); draw_rect(Rect2(272, 16, 224, 224), B); _t(Vector2(264, 206), "P", 240, 220, W, 6)
	# 2 fietspad, 4 rotonde
	for i in [2, 4]:
		draw_circle(c.call(i), 120, W)
		draw_circle(c.call(i), 114, B)
	var f0: Vector2 = c.call(2) + Vector2(0, 16)
	for x in [-44, 44]: draw_arc(f0 + Vector2(x, 18), 32, 0, TAU, 32, W, 8, true)
	for q in [[Vector2(-44, 18), Vector2(-18, -28)], [Vector2(-18, -28), Vector2(26, -28)], [Vector2(-6, 18), Vector2(26, -28)], [Vector2(-44, 18), Vector2(-6, 18)], [Vector2(-22, -40), Vector2(-6, 18)], [Vector2(20, -48), Vector2(44, 18)], [Vector2(20, -48), Vector2(38, -52)], [Vector2(-34, -42), Vector2(-10, -42)]]: draw_line(f0 + q[0], f0 + q[1], W, 8, true)
	for i in 3:
		var a = i * TAU / 3
		draw_arc(c.call(4), 58, a, a + 1.45, 20, W, 20, true)
		var e: Vector2 = c.call(4) + Vector2.from_angle(a + 1.45) * 58
		var d = Vector2.from_angle(a + 1.45 + PI / 2)
		draw_colored_polygon([e + d * 34, e + d.orthogonal() * 28, e - d.orthogonal() * 28], W)
	# 3 voorrang verlenen
	draw_colored_polygon([Vector2(776, 24), Vector2(1016, 24), Vector2(896, 236)], R); draw_colored_polygon([Vector2(818, 48), Vector2(974, 48), Vector2(896, 188)], W)
	# 5 parkeerverbod, 6 verboden in te rijden, 7 uitrit/hond aan de lijn
	draw_circle(c.call(5), 120, R); draw_circle(c.call(5), 96, B); draw_line(c.call(5) + Vector2(-70, -70), c.call(5) + Vector2(70, 70), R, 24, true); draw_circle(c.call(6), 120, W); draw_circle(c.call(6), 114, R); draw_rect(Rect2(6 * 256 + 48, 108, 160, 40), W); draw_rect(Rect2(1800, 40, 240, 176), Color(.10, .34, .16)); _t(Vector2(1800, 116), "Honden", 240, 50, W, 1); _t(Vector2(1800, 176), "aan de lijn", 240, 40, W)
	for i in 8:
		var v = vak("straat", i); draw_rect(v, W); draw_rect(v.grow(-6), Color(.02, .13, .40)); _t(v.position + Vector2(0, 88), STRAAT[i], v.size.x, 78, W, 2)
		var w = vak("winkel", i); draw_rect(w, WINKEL[i][1]); _t(w.position + Vector2(0, 90), WINKEL[i][0], w.size.x, 78, WINKEL[i][2], 2)
		var k = vak("kent", i); draw_rect(k, Color(.88, .66, .03)); draw_rect(Rect2(k.position, Vector2(46, 112)), Color(.02, .12, .45)); _t(k.position + Vector2(4, 100), "NL", 40, 28, W); _t(k.position + Vector2(46, 90), KENT[i], 466, 92, Z, 3)
	var h = vak("halte")
	draw_rect(h, W)
	draw_rect(h.grow(-8), Color(.93, .72, .02))
	draw_rect(Rect2(h.position + Vector2(24, 24), Vector2(208, 150)), B)
	draw_rect(Rect2(h.position + Vector2(56, 56), Vector2(144, 78)), W)
	for i in 3:
		draw_rect(Rect2(h.position + Vector2(66 + i * 44, 66), Vector2(36, 30)), B)
	for x in [84, 172]: draw_circle(h.position + Vector2(x, 138), 15, W)
	_t(h.position + Vector2(0, 236), "Lijsterhof", 256, 42, Z, 1); _t(h.position + Vector2(0, 292), "14", 256, 54, Z, 2); _t(h.position + Vector2(0, 344), "richting Station", 256, 28, Z)
static func textuur(ouder: Node) -> ViewportTexture:
	var v = SubViewport.new(); v.size = Vector2i(2048, 2048); v.transparent_bg = true; v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE; ouder.add_child(v); var c: Control = load("res://scripts/nl_borden.gd").new(); c.size = Vector2(S, S); v.add_child(c); return v.get_texture()
