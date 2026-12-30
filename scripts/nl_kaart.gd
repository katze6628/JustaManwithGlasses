extends Control
## Kaart. Klein in de hoek, groot met M. Tekent uit dezelfde regels als de wereld zelf, dus hij klopt altijd. Ook de pijl naar je doel zit hier.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Sl := preload("res://scripts/nl_slagerij.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const KL := {"70": Color(.23, .25, .24), "30": Color(.25, .24, .23), "nieuw": Color(.22, .25, .27), "hoofd": Color(.24, .26, .22), "laan": Color(.17, .24, .15), "polder": Color(.13, .21, .11), "bedrijf": Color(.25, .25, .29)}
const PLEK := [["De Uitbuiter", "restaurant", Pl.DEUR, "U", Color(.80, .16, .12)], ["Ruby", "parkieten", Pl.POORT, "R", Color(.90, .70, .08)], ["Barbecue", "achter De Uitbuiter", Pl.BBQ + Vector3(-2, 0, 1), "B", Color(.88, .40, .10)], ["Thuis", "hier begon je", Vector3(-3.5, 0, 33), "T", Color(.25, .55, .85)], ["Winkels", "Snackbar 't Hoekje en de supermarkt", Vector3(38, 0, 8), "W", Color(.30, .60, .35)], ["Het Lieve Mensje", "slagerij", Sl.O + Vector3(13.6, 0, 4.4), "S", Color(.55, .05, .20)], ["De Dijk", "winkelwagens en kliko's", Vector3(300, 0, -23), "D", Color(.20, .50, .25)], ["Parkeerplaats", "de laatste vrije plek", Vector3(43.5, 0, 9.5), "P", Color(.15, .35, .75)], ["De Laatste Rit", "autosloperij", Vector3(249, 0, 122.5), "L", Color(.62, .46, .05)], ["Bolle", "de binnenstad, bij de poort", Vector3(9387.4, 0, 6177.6), "B", Color(.10, .42, .62)], ["Stadshagen", "station en wijk", Vector3(6363.4, 0, 4171.2), "H", Color(.20, .45, .55)], ["Het Superdom", "school voor volwassenen", Vector3(8610.1, 0, 4978.7), "?", Color(.62, .40, .05)], ["Iesselmuden", "het dorp", Vector3(7560.3, 0, -961.4), "I", Color(.38, .30, .52)], ["Kampfen", "de oude stad aan de Iessel", Vector3(7109.5, 0, 461.1), "K", Color(.60, .30, .12)], ["Station Kampfen", "aan de Iesselmudense kant", Vector3(7331.1, 0, -97.4), "V", Color(.10, .22, .50)]]
const TOETS := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_H, KEY_J, KEY_I, KEY_K, KEY_V]; const TNAAM := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "H", "J", "I", "K", "V"]
var g; var groot := false; var zoom := 2.6; var mid := Vector2.ZERO; var ft: Font; var vet: Font; var sleep := false
func start(m) -> void: g = m; set_anchors_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; ft = O_.letter(); vet = O_.letter(true)
func ik() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func open(ja: bool) -> void:
	groot = ja; mid = ik(); mid = mid.lerp(Vector2(Pl.O.x, 0), .5) if mid.distance_to(Vector2(Pl.O.x, 0)) < 420 else mid; mouse_filter = Control.MOUSE_FILTER_STOP if ja else Control.MOUSE_FILTER_IGNORE; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if ja else Input.MOUSE_MODE_CAPTURED
func _gui_input(e: InputEvent) -> void:
	if not groot: return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: zoom = minf(zoom * 1.15, 5.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: zoom = maxf(zoom / 1.15, .07)
		elif e.button_index == MOUSE_BUTTON_LEFT: sleep = e.pressed
	elif e is InputEventMouseMotion and sleep: mid -= e.relative / zoom
	accept_event()
func _process(_d: float) -> void:
	position = Vector2.ZERO; size = get_viewport_rect().size; var kan: bool = not groot and not g.spel.film.bezig; g.tekst.visible = kan; g.spel.hud.visible = kan; queue_redraw()
func _draw() -> void:
	if g == null or g.spel == null or g.tour != "" or g.spel.film.bezig or g.menu.open_: return
	_pijl()
	if groot: _groot()
	else: _klein()
func _tegels(r: Rect2, c: Vector2, z: float) -> void:
	## alle vakken die in rechthoek r vallen; c = wereldpunt in het midden
	var h := r.size * .5 / z; var P := func(x: float, y: float) -> Vector2: return r.position + r.size * .5 + (Vector2(x, y) - c) * z
	if c.x > 4500.0: _bolle(r, c, z); return
	var B := func(x0: float, y0: float, x1: float, y1: float, k: Color) -> void: draw_rect(Rect2(P.call(x0, y0), Vector2(x1 - x0, y1 - y0) * z).intersection(r), k)
	for cx in range(roundi((c.x - h.x) / 60.0), roundi((c.x + h.x) / 60.0) + 1):
		for cz in range(roundi((c.y - h.y) / 120.0), roundi((c.y + h.y) / 120.0) + 1):
			var s: String = Wereld.soort(cx, cz); var x := cx * 60.0; var y := cz * 120.0; B.call(x - 30, y - 60, x + 30, y + 60, KL[s]); var hs := Color(.42, .40, .38)
			match s:
				"polder": for q in [[-30, -45.5, 30, -44], [-30, 44, 30, 45.5], [-.8, -42, .8, 42]]: B.call(x + q[0], y + q[1], x + q[2], y + q[3], Color(.12, .25, .34))
				"hoofd": B.call(x - 39, y - 25, x - 27, y + 32.4, Color(.36, .46, .36)); B.call(x + 15.1, y - 36.5, x + 26.2, y - 5.3, hs); B.call(x + 15.1, y + 3.5, x + 26.2, y + 34.7, hs)
				"bedrijf":
					for i in 3:
						if cx == Sl.VAK.x and cz == Sl.VAK.y and i == 1: B.call(x + 16, y - 14, x + 30, y + 6, Color(.50, .06, .18)); B.call(x - 30, y - 14, x - 16, y + 10, hs); continue
						if cx == Pl.VAK.x and cz == Pl.VAK.y and i == 1: B.call(x + 16, y - 14, x + 30, y + 6, Color(.62, .20, .15)); B.call(x - 30, y - 14, x - 16, y + 10, Color(.20, .32, .12)); B.call(x - 28.5, y - 12.5, x - 22, y - 7.5, Color(.75, .60, .15)); continue
						for t in [-1, 1]: B.call(x + (16.0 if t > 0 else -30.0), y - 44 + i * 30, x + (30.0 if t > 0 else -16.0), y - 20 + i * 30, hs)
				"laan": pass
				_: for t in [[-18.0, -9.0], [11.0, 20.0]]: B.call(x + t[0], y - 42, x + t[1], y - 3, hs); B.call(x + t[0], y + 3, x + t[1], y + 42, hs)
			var w: float = {"hoofd": 3.6, "laan": 3.6, "bedrijf": 3.2, "polder": 0.0}.get(s, 2.8)
			if s in ["hoofd", "laan"]: B.call(x - 7, y - 60, x - 5.2, y + 60, Color(.48, .20, .16)); B.call(x + 5.2, y - 60, x + 7, y + 60, Color(.48, .20, .16))
			if w > 0: B.call(x - w, y - 60, x + w, y + 60, Color(.60, .60, .58))
			B.call(x - 30, y - 60, x + 30, y - 56.6, Color(.60, .60, .58)); B.call(x - 30, y + 56.6, x + 30, y + 60, Color(.60, .60, .58))
var stad: Texture2D = null; const SM := 2.0      # de echte plaatsen als een plaatje, twee meter per beeldpunt
func _bolle(r: Rect2, c: Vector2, z: float) -> void:
	var S = Wereld.Bolle.laad(); var gr: Array = S.gr
	if stad == null: stad = load("res://assets/bolle/kaart.png")
	draw_rect(r, KL.polder); var h := r.size * .5 / z; var v := Rect2(c - h, h * 2.0); var a := Rect2(gr[0] + 6000.0, gr[1], stad.get_width() * SM, stad.get_height() * SM); var u := v.intersection(a)
	if u.has_area(): draw_texture_rect_region(stad, Rect2(r.position + (u.position - v.position) * z, u.size * z), Rect2((u.position - a.position) / SM, u.size / SM))
	if z < 1.3: return
	var P := func(p: Vector2) -> Vector2: return r.position + r.size * .5 + (p - c) * z
	var gehad := {}
	for i_ in S.dichtbij(c):      # straatnamen, elke straat een keer in beeld
		var T: Dictionary = S.tak[i_]; if T.n == "" or gehad.has(T.n): continue
		if T.k == "hof" and z < 3.0: continue
		var p: Vector2 = P.call(T.m); var b: float = ft.get_string_size(T.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x; if not r.grow(-b * .6).has_point(p) or T.p.size() * 3.0 * z < b * .8: continue
		gehad[T.n] = 1
		var i: int = T.p.size() / 2; var w: float = (T.p[mini(i + 3, T.p.size() - 1)] - T.p[maxi(i - 3, 0)]).angle(); if absf(w) > PI * .5: w -= signf(w) * PI
		draw_set_transform(p, w); draw_string_outline(ft, Vector2(-b * .5, 4), T.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(0, 0, 0, .8)); draw_string(ft, Vector2(-b * .5, 4), T.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(.92, .92, .88)); draw_set_transform(Vector2.ZERO)
func _speler(p: Vector2, yaw: float, k: Color, s := 1.0) -> void: var f := Vector2(-sin(yaw), -cos(yaw)); var z := f.orthogonal(); draw_colored_polygon(PackedVector2Array([p + f * 12 * s, p - f * 8 * s + z * 8 * s, p - f * 3 * s, p - f * 8 * s - z * 8 * s]), k); draw_polyline(PackedVector2Array([p + f * 12 * s, p - f * 8 * s + z * 8 * s, p - f * 3 * s, p - f * 8 * s - z * 8 * s, p + f * 12 * s]), Color(0, 0, 0, .8), 1.5, true)
func _punten(r: Rect2, c: Vector2, z: float, namen: bool) -> void:
	var P := func(p: Vector2) -> Vector2: return r.position + r.size * .5 + (p - c) * z
	var rand := r.grow(-12)
	for q in PLEK:
		var p: Vector2 = P.call(Vector2(q[2].x, q[2].z)); var in_ := rand.has_point(p)
		if not in_ and (namen or q[3] != "U"): continue
		p = p.clamp(rand.position, rand.end); var R := 12.0 if namen else 7.5; draw_circle(p, R + 2, Color(0, 0, 0, .7), true, -1, true); draw_circle(p, R, q[4], true, -1, true); draw_string(vet, p + Vector2(-R, R * .45), q[3], HORIZONTAL_ALIGNMENT_CENTER, R * 2, int(R * 1.3), Color.WHITE)
		if namen: draw_string_outline(vet, p + Vector2(18, 5), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, Color(0, 0, 0, .85)); draw_string(vet, p + Vector2(18, 5), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)
	var d = g.spel.doel()
	if d != null:
		var p: Vector2 = P.call(Vector2(d.x, d.z)).clamp(rand.position, rand.end); var a := 14.0 + 3.0 * sin(g.klok * 4.0); draw_arc(p, a if namen else a * .7, 0, TAU, 26, O_.ACC, 3, true)
	for i in g.net.spelers:
		var s = g.net.spelers[i]
		if not s.klaar: continue
		var p: Vector2 = P.call(s.p).clamp(rand.position, rand.end); draw_circle(p, 6.5, Color(0, 0, 0, .7), true, -1, true); draw_circle(p, 5, Color(.35, .75, 1), true, -1, true)
		if namen: draw_string_outline(ft, p + Vector2(10, 5), s.naam, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, .85)); draw_string(ft, p + Vector2(10, 5), s.naam, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(.7, .9, 1))
	_speler(P.call(ik()), g.jebbe.yaw, O_.ACC, 1.0 if namen else .75)
func _klein() -> void:
	var r := Rect2(24, size.y - 24 - 170, 230, 170); draw_rect(r.grow(3), Color(0, 0, 0, .55)); _tegels(r, ik(), 1.25); _punten(r, ik(), 1.25, false); draw_rect(r, Color(1, 1, 1, .25), false, 1.5); draw_string_outline(ft, r.position + Vector2(8, 20), "M  kaart", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(0, 0, 0, .8)); draw_string(ft, r.position + Vector2(8, 20), "M  kaart", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, .75))
func _groot() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, .72)); var r := Rect2(70, 90, size.x - 470, size.y - 160); _tegels(r, mid, zoom); _punten(r, mid, zoom, true); draw_rect(r, Color(1, 1, 1, .25), false, 2); draw_string(vet, Vector2(70, 66), "Kaart", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, O_.WIT); var x := size.x - 370; var y := 120.0
	draw_string(vet, Vector2(x, y), "Taxi", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, O_.ACC); y += 28; draw_string(ft, Vector2(x, y), "Druk op het cijfer om erheen te gaan", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, O_.ZACHT); y += 42
	for i in PLEK.size(): var q: Array = PLEK[i]; draw_style_box(O_.vlak(Color(1, 1, 1, .10), 6), Rect2(x, y - 22, 32, 32)); draw_string(vet, Vector2(x, y), TNAAM[i], HORIZONTAL_ALIGNMENT_CENTER, 32, 18, O_.WIT); draw_string(vet, Vector2(x + 46, y - 4), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, O_.WIT); draw_string(ft, Vector2(x + 46, y + 14), "%s, %d m" % [q[1], roundi(Vector2(q[2].x, q[2].z).distance_to(ik()))], HORIZONTAL_ALIGNMENT_LEFT, 300, 14, O_.ZACHT); y += 56
	draw_string(ft, Vector2(70, size.y - 36), "Slepen: verschuiven      Wiel: in- en uitzoomen      M of Esc: sluiten", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, O_.ZACHT)
func toets(k: int) -> bool:
	if k == KEY_M and not g.menu.open_:
		if not groot and g.spel.keuzes.size(): g.rijder.zeg("Eerst even antwoord geven.", 2.0); return true      # anders kies je met een cijfer ineens een taxi
		open(not groot); return true
	if not groot: return false
	if k == KEY_ESCAPE: open(false)
	elif k in TOETS and g.spel.keuzes.size(): return false      # het cijfer is voor het gesprek
	elif k in TOETS:
		var n := TOETS.find(k)
		if g.spel.reis(PLEK[n][2]): open(false); g.rijder.zeg("De taxi zet je af bij: %s." % PLEK[n][0], 3.0)
	return true
func _pijl() -> void:
	## naar het doel van de missie: in beeld een stip met afstand, uit beeld een pijl aan de rand
	var d = g.spel.doel()
	if d == null or groot: return
	var af := Vector2(d.x, d.z).distance_to(ik())
	if af < 4.0: return
	var c: Camera3D = g.cam; var p: Vector3 = d + Vector3(0, 2.0, 0); var l: Vector3 = c.global_transform.affine_inverse() * p; var achter := l.z > -.1; var q := Vector2.ZERO if achter else c.unproject_position(p); var t := "%d m" % roundi(af); var k: Color = O_.ACC
	if not achter and Rect2(Vector2(50, 50), size - Vector2(100, 100)).has_point(q): draw_circle(q, 7, Color(0, 0, 0, .6), true, -1, true); draw_circle(q, 5, k, true, -1, true); draw_string_outline(vet, q + Vector2(-40, -14), t, HORIZONTAL_ALIGNMENT_CENTER, 80, 16, 6, Color(0, 0, 0, .8)); draw_string(vet, q + Vector2(-40, -14), t, HORIZONTAL_ALIGNMENT_CENTER, 80, 16, k); return
	var ri := Vector2(l.x, absf(l.z) if achter else -l.y).normalized(); var h := size * .5 - Vector2(60, 60); var s := minf(h.x / maxf(absf(ri.x), .001), h.y / maxf(absf(ri.y), .001)); q = size * .5 + ri * s; var z := ri.orthogonal(); draw_colored_polygon(PackedVector2Array([q + ri * 18, q + z * 10, q - z * 10]), k); draw_string_outline(vet, q - ri * 24 + Vector2(-40, 5), t, HORIZONTAL_ALIGNMENT_CENTER, 80, 16, 6, Color(0, 0, 0, .8)); draw_string(vet, q - ri * 24 + Vector2(-40, 5), t, HORIZONTAL_ALIGNMENT_CENTER, 80, 16, k)
