extends RefCounted
## Twee bijzondere plekken op het bedrijventerrein: restaurant De Uitbuiter (rechts van de weg) en het erf van Ruby (links).
## Alles staat in het vak (4, 0) en wordt met de rest van de wereld geladen en weggehaald. Maten: meters vanaf het midden van het vak.
const Bw := preload("res://scripts/nl_bouw.gd")
const VAK := Vector2i(4, 0); const O := Vector3(240, 0, 0)
const X := Vector3.RIGHT; const Z := Vector3.BACK
const DEUR := O + Vector3(15.0, 0, -4.4); const KLANT := O + Vector3(20.4, 0, 2.32); const TAFEL := O + Vector3(20.4, 0, 1.62); const LUIK := O + Vector3(24.0, 0, 2.7); const KEUKEN := O + Vector3(26.9, 0, -3.6); const KNECHT := O + Vector3(26.0, 0, 2.7); const GAST := O + Vector3(18.0, 0, -7.0); const HOEK := O + Vector3(17.9, 0, 4.9)
const BBQ := O + Vector3(21.5, 0, 9.6); const RUBY := O + Vector3(-19.6, 0, 1.4); const VOLIERE := AABB(O + Vector3(-28.5, 0, -12.5), Vector3(6.5, 2.5, 5.0)); const VDEUR := O + Vector3(-22.9, 0, -7.5); const DIXI := O + Vector3(-18.2, 0, -11.6); const POORT := O + Vector3(-15.6, 0, .6)
const TAFELS := [Vector3(20.4, 0, 1.62), Vector3(18.0, 0, -7.7), Vector3(17.9, 0, 4.2), Vector3(22.4, 0, -9.6), Vector3(18.0, 0, -11.9)]
static func binnen(p: Vector3) -> bool: var q := p - O; return q.x > 16.0 and q.x < 30.0 and q.z > -14.0 and q.z < 6.0 and q.y < 3.3
static func _stof() -> void:
	if Bw._m.has("zk_vloer"): return
	for q in [["zk_vloer", 0, Color(.72, .69, .62), Color(.045, .04, .04), .25], ["zk_keuken", 0, Color(.60, .60, .57), Color(.50, .50, .48), .3], ["zk_wand", 1, Color(.62, .47, .24), Color(.16, .05, .045), .8], ["zk_wit", 1, Color(.70, .69, .64), Color(.72, .73, .70), .5], ["zk_kleed", 2, Color(.80, .77, .70), Color(.50, .03, .03), .8], ["zk_plafond", 4, Color(.62, .57, .46), Color.BLACK, .95], ["zk_gaas", 3, Color(.42, .43, .42), Color.BLACK, .5], ["zk_dixi", 4, Color(.03, .17, .38), Color.BLACK, .45], ["zk_caravan", 4, Color(.74, .72, .62), Color.BLACK, .4], ["zk_roze", 4, Color(.62, .22, .33), Color.BLACK, .5], ["zk_rvs", 4, Color(.42, .43, .44), Color.BLACK, .28], ["zk_bruin", 4, Color(.10, .052, .024), Color.BLACK, .3]]:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/nl_zaak.gdshader"); m.set_shader_parameter("soort", q[1]); m.set_shader_parameter("a", q[2]); m.set_shader_parameter("b", q[3]); m.set_shader_parameter("ruw", q[4]); Bw._m[q[0]] = m
static func _wand(b, k: String, o: Vector3, u: Vector3, br: float, h: float, gaten: Array, n: Vector3) -> void:
	## vlakke wand met gaten erin, als raster van rechthoeken
	var xs := [0.0, br]; var ys := [0.0, h]
	for g in gaten: xs.append_array([g[0], g[0] + g[2]]); ys.append_array([g[1], g[1] + g[3]])
	xs.sort(); ys.sort()
	for i in xs.size() - 1:
		for j in ys.size() - 1:
			var x0: float = xs[i]; var x1: float = xs[i + 1]; var y0: float = ys[j]; var y1: float = ys[j + 1]; var cx := (x0 + x1) * .5; var cy := (y0 + y1) * .5
			if x1 - x0 < .001 or y1 - y0 < .001 or gaten.any(func(g): return cx > g[0] and cx < g[0] + g[2] and cy > g[1] and cy < g[1] + g[3]): continue
			b.vlak(k, o + u * x0 + Vector3(0, y0, 0), o + u * x1 + Vector3(0, y0, 0), o + u * x1 + Vector3(0, y1, 0), o + u * x0 + Vector3(0, y1, 0), n)
static func _raam(b, o: Vector3, u: Vector3, g: Array) -> void:
	var m: Vector3 = o + u * (g[0] + g[2] * .5) + Vector3(0, g[1] + g[3] * .5, 0); var ax := Vector3(absf(u.x), 0, absf(u.z)); var di := Vector3(ax.z, 0, ax.x) * .08
	for s in [-1, 1]:
		b.doos("wit", m + u * s * g[2] * .5, Vector3(0, g[3] + .08, 0) + ax * .07 + di); b.doos("wit", m + Vector3(0, s * g[3] * .5, 0), ax * g[2] + Vector3(0, .07, 0) + di)
	b.doos("wit", m, Vector3(0, g[3], 0) + ax * .05 + di * .8); b.doos("helder", m, ax * g[2] + Vector3(0, g[3], 0) + di * .15)
static func _stoel(b, p: Vector3, ri: float) -> void:
	b.doos("hout", p + Vector3(0, .45, 0), Vector3(.40, .04, .40)); b.doos("hout", p + Vector3(0, .72, ri * .19), Vector3(.38, .34, .03))
	for x in [-1, 1]: for z in [-1, 1]: b.doos("hout", p + Vector3(x * .17, (.44 if z != ri else .88) * .5, z * .18), Vector3(.035, .44 if z != ri else .88, .035))
static func bouw(w, v: Dictionary) -> void:
	_stof(); _zaak(w, v); _erf(w, v)
static func _licht(v: Dictionary, p: Vector3, e: float, r: float, k := Color(1, .78, .52)) -> void:
	var l := OmniLight3D.new(); l.position = p; l.light_energy = e; l.omni_range = r; l.light_color = k; l.shadow_enabled = false; l.light_specular = .4; l.distance_fade_enabled = true; l.distance_fade_begin = 45; l.distance_fade_length = 12; v.n.add_child(l)
static func _bord(v: Dictionary, t: String, p: Vector3, yaw: float, maat: int, k: Color) -> void:
	var l := Label3D.new(); l.text = t; l.font = preload("res://scripts/nl_menudelen.gd").letter(true); l.font_size = maat; l.pixel_size = .005; l.modulate = k; l.outline_size = 0; l.shaded = true; l.position = p; l.rotation.y = yaw; l.double_sided = false; v.n.add_child(l)
static func _zaak(w, v: Dictionary) -> void:
	var b = Bw.Bouw.new(); var H := 3.3; var g := [[9.0, .02, 1.2, 2.25], [1.0, .85, 3.2, 1.75], [5.0, .85, 3.2, 1.75], [11.2, .85, 3.2, 1.75], [15.4, .85, 3.2, 1.75]]; var fo := Vector3(16, 0, -14)
	b.muur("steen", fo, Z, 20.0, H + .35, g, .2); b.muur("steen", Vector3(30, 0, 6), -Z, 20.0, H + .35, [], .1); b.muur("steen", Vector3(16, 0, 6), X, 14.0, H + .35, [], .1); b.muur("steen", Vector3(30, 0, -14), -X, 14.0, H + .35, [], .1)
	for i in range(1, 5): _raam(b, fo + Vector3(.12, 0, 0), Z, g[i])
	# binnen: zaal, keuken en wc
	_wand(b, "zk_wand", fo + Vector3(.2, 0, 0), Z, 20.0, H, g, X); _wand(b, "zk_wand", Vector3(16.2, 0, 5.8), X, 8.3, H, [], -Z); _wand(b, "zk_wand", Vector3(16.2, 0, -13.8), X, 8.3, H, [], Z)
	_wand(b, "zk_wit", Vector3(24.7, 0, 5.8), X, 5.1, H, [], -Z); _wand(b, "zk_wit", Vector3(24.7, 0, -13.8), X, 5.1, H, [], Z); _wand(b, "zk_wit", Vector3(29.8, 0, -14), Z, 20.0, H, [], -X); _wand(b, "zk_wit", Vector3(24.7, 0, -11.08), X, 5.1, H, [], -Z); _wand(b, "zk_wit", Vector3(24.7, 0, -10.96), X, 5.1, H, [], Z)
	var mg := [[.8, .0, 1.05, 2.15], [11.2, .0, 1.3, 2.15], [15.0, 1.02, 3.4, 1.15]]; _wand(b, "zk_wand", Vector3(24.5, 0, -14), Z, 20.0, H, mg, -X); _wand(b, "zk_wit", Vector3(24.7, 0, -14), Z, 20.0, H, mg, X)
	for q in mg:      # dagkanten
		for s in [0.0, q[2]]: b.doos("hout", Vector3(24.6, q[1] + q[3] * .5, -14 + q[0] + s), Vector3(.26, q[3], .05))
		b.doos("hout", Vector3(24.6, q[1] + q[3], -14 + q[0] + q[2] * .5), Vector3(.26, .06, q[2] + .05))
	b.vlak("zk_vloer", Vector3(16.1, .015, 5.9), Vector3(24.6, .015, 5.9), Vector3(24.6, .015, -13.9), Vector3(16.1, .015, -13.9), Vector3.UP); b.vlak("zk_keuken", Vector3(24.6, .015, 5.9), Vector3(29.9, .015, 5.9), Vector3(29.9, .015, -13.9), Vector3(24.6, .015, -13.9), Vector3.UP)
	b.vlak("zk_plafond", Vector3(16.1, H, 5.9), Vector3(29.9, H, 5.9), Vector3(29.9, H, -13.9), Vector3(16.1, H, -13.9), Vector3.DOWN); b.doos("dakleer", Vector3(23, H + .30, -4), Vector3(14, .12, 20)); b.doos("antraciet", Vector3(15.96, H + .42, -4), Vector3(.14, .2, 20.1)); b.doos("staal", Vector3(27.5, H + .9, -1), Vector3(1.4, 1.1, 1.4)); b.doos("rood", Vector3(15.90, 2.98, -4), Vector3(.10, .62, 9.0))
	b.doos("hout", Vector3(15.6, 1.12, -5.08), Vector3(1.0, 2.2, .05)); b.doos("helder", Vector3(15.6, 1.5, -5.08), Vector3(.7, 1.1, .06)); b.doos("rubber", Vector3(15.4, .02, -4.4), Vector3(1.0, .03, 1.2)); b.doos("rood", Vector3(15.35, 2.42, -4.4), Vector3(1.3, .05, 1.7))
	for i in TAFELS.size():
		var t: Vector3 = TAFELS[i]; b.doos("zk_kleed", t + Vector3(0, .755, 0), Vector3(.92, .02, .82))
		for s in [-1, 1]: b.doos("zk_kleed", t + Vector3(s * .46, .66, 0), Vector3(.012, .20, .82)); b.doos("zk_kleed", t + Vector3(0, .66, s * .41), Vector3(.92, .20, .012)); _stoel(b, t + Vector3(0, 0, s * .74), s)
		b.rond("staal", t, t + Vector3(0, .74, 0), .04, .04, 10); b.rond("staal", t, t + Vector3(0, .03, 0), .24, .22, 16)
		if i > 0: b.rond("wit", t + Vector3(.2, .765, 0), t + Vector3(.2, .87, 0), .022, .018, 8); b.rond("rood", t + Vector3(.27, .765, .05), t + Vector3(.27, .90, .05), .025, .02, 8)
		w._dicht(v, t + Vector3(-.44, 0, -.40), t + Vector3(.44, .78, .40))
	# luik, fornuis, werkbank, koelkast, wc
	b.doos("zk_rvs", Vector3(24.6, .99, 2.7), Vector3(.80, .06, 3.5)); b.doos("zk_rvs", Vector3(29.35, .45, -2.0), Vector3(.8, .9, 7.0)); b.doos("zwart", Vector3(29.35, .93, -3.4), Vector3(.7, .05, 1.8)); b.doos("zk_rvs", Vector3(29.4, 2.45, -3.4), Vector3(.9, .5, 2.2)); b.doos("zk_rvs", Vector3(29.3, 1.0, 3.9), Vector3(.9, 2.0, 1.4)); b.doos("zwart", Vector3(28.83, 1.0, 3.9), Vector3(.02, 1.9, .02))
	for i in 3: b.rond("zk_rvs", Vector3(29.35, .955, -4.0 + i * .6), Vector3(29.35, 1.12, -4.0 + i * .6), .16, .17, 18)
	for i in 5: b.doos("hout", Vector3(29.6, 1.75, -.6 + i * .3), Vector3(.25, .22 + i % 2 * .1, .10))
	b.rond("wit", Vector3(28.6, 0, -12.5), Vector3(28.6, .40, -12.5), .15, .21, 18); b.ring("wit", Vector3(28.6, .42, -12.5), Vector3.UP, .19, .035); b.doos("wit", Vector3(29.35, .75, -12.5), Vector3(.2, .4, .45)); b.rond("zk_bruin", Vector3(28.6, .30, -12.5), Vector3(28.6, .36, -12.5), .17, .17, 18)
	# terras met barbecue
	b.vlak("tegel", Vector3(16, .03, 14), Vector3(27, .03, 14), Vector3(27, .03, 6.1), Vector3(16, .03, 6.1), Vector3.UP); var q := BBQ - O; b.rond("zwart", q + Vector3(0, .55, 0), q + Vector3(0, .78, 0), .22, .42, 22); b.ring("zwart", q + Vector3(0, .78, 0), Vector3.UP, .42, .02)
	for i in 3: var a := i * TAU / 3; b.rond("zwart", q + Vector3(cos(a) * .15, .6, sin(a) * .15), q + Vector3(cos(a) * .42, 0, sin(a) * .42), .018, .018, 6)
	for s in [-1, 1]: b.rond("staal", q + Vector3(s * .5, .5, 0), q + Vector3(s * .5, 1.10, 0), .012, .012, 6); b.doos("hout", q + Vector3(s * 1.6, .43, -1.3), Vector3(1.1, .05, .34)); b.doos("hout", q + Vector3(s * 1.6, .20, -1.3), Vector3(.9, .40, .06))
	var mi = w._i(v.n, b.klaar(), Vector3.ZERO, 0, {"steen": Vector4(.26, .13, .09, .3)}); mi.name = "uitbuiter"
	_bord(v, "DE UITBUITER", Vector3(15.83, 2.99, -4), -PI / 2, 120, Color(1, .92, .62)); _bord(v, "Eten zolang u kunt betalen", Vector3(15.83, 2.62, -1.0), -PI / 2, 38, Color(.95, .93, .88)); _bord(v, "WC", Vector3(24.47, 2.3, -12.7), -PI / 2, 50, Color(.9, .85, .7)); _bord(v, "Klagen kost 5 euro", Vector3(24.47, 2.55, 2.7), -PI / 2, 44, Color(.9, .85, .7)); _bord(v, "Barbecue. Eigen vlees meenemen.", Vector3(23, 2.2, 6.03), 0, 40, Color(.95, .93, .88))
	for p in [Vector3(20.4, 2.6, 1.4), Vector3(19.5, 2.6, -8.5)]: _licht(v, p, 2.4, 9.0)
	_licht(v, Vector3(27.2, 2.8, -2.4), 2.4, 8.0, Color(.92, .96, 1.0)); _licht(v, Vector3(27.5, 2.6, -12.6), 1.0, 4.0, Color(.92, .96, 1.0))
	# stevig: elke muur apart, zodat je door deuren kunt en er niet doorheen
	for m in [[16, 16.25, -14, -5], [16, 16.25, -3.8, 6], [29.75, 30, -14, 6], [16, 30, -14, -13.75], [16, 30, 5.75, 6], [24.5, 24.7, -14, -13.2], [24.5, 24.7, -12.15, -2.8], [24.5, 24.7, -1.5, 1.0], [24.5, 24.7, 4.4, 6], [24.5, 30, -11.1, -10.95]]: w._dicht(v, Vector3(m[0], 0, m[2]), Vector3(m[1], H + .3, m[3]))
	w._dicht(v, Vector3(24.2, 0, 1.0), Vector3(25.0, 1.02, 4.4)); w._dicht(v, Vector3(28.9, 0, -5.5), Vector3(29.8, .95, 1.5)); w._dicht(v, Vector3(28.8, 0, 3.2), Vector3(29.8, 2, 4.6)); w._dicht(v, Vector3(28.35, 0, -12.8), Vector3(29.6, .9, -12.2)); w._dicht(v, Vector3(16, H, -14), Vector3(30, H + .4, 6)); w._dicht(v, q + Vector3(-.42, 0, -.42), q + Vector3(.42, .8, .42)); w._dicht(v, Vector3(15.1, 0, -5.12), Vector3(16, 2.2, -5.03))
static func _erf(w, v: Dictionary) -> void:
	var b = Bw.Bouw.new(); b.vlak("gras", Vector3(-30, .03, 10), Vector3(-15.7, .03, 10), Vector3(-15.7, .03, -14), Vector3(-30, .03, -14), Vector3.UP); b.vlak("tegel", Vector3(-24, .045, 1.4), Vector3(-15.6, .045, 1.4), Vector3(-15.6, .045, -.2), Vector3(-24, .045, -.2), Vector3.UP)
	for m in [[-30, -15.8, -14, -13.9], [-30, -15.8, 9.9, 10], [-30, -29.9, -14, 10], [-15.9, -15.8, -14, -.4], [-15.9, -15.8, 1.6, 10]]:
		var h := 1.8 if m[0] < -20 or m[2] < -13 else 1.05; b.doos("schutting", Vector3((m[0] + m[1]) * .5, h * .5, (m[2] + m[3]) * .5), Vector3(m[1] - m[0], h, m[3] - m[2])); w._dicht(v, Vector3(m[0], 0, m[2]), Vector3(m[1], h, m[3]))
	# stacaravan
	var c := Vector3(-25.0, 0, 6.6); b.doos("zk_caravan", c + Vector3(0, 1.45, 0), Vector3(8.4, 2.1, 3.0)); b.doos("zk_roze", c + Vector3(0, 1.0, 0), Vector3(8.44, .22, 3.04)); b.doos("zink", c + Vector3(0, 2.55, 0), Vector3(8.6, .10, 3.2)); b.doos("rubber", c + Vector3(0, .25, 0), Vector3(7.8, .4, 2.6)); b.doos("zk_roze", c + Vector3(1.0, 1.30, -1.51), Vector3(.8, 1.9, .05)); b.doos("hout", c + Vector3(1.0, .18, -1.85), Vector3(1.0, .30, .6))
	for x in [-2.6, 2.9]: b.doos("wit", c + Vector3(x, 1.65, -1.51), Vector3(1.5, .95, .05)); b.doos("glas", c + Vector3(x, 1.65, -1.54), Vector3(1.36, .82, .02))
	w._dicht(v, c + Vector3(-4.2, 0, -1.5), c + Vector3(4.2, 2.6, 1.5))
	# voliere: palen, gaas, stokken, zand
	var a := VOLIERE.position - O; var e := a + VOLIERE.size; b.vlak("aarde", Vector3(a.x, .05, e.z), Vector3(e.x, .05, e.z), Vector3(e.x, .05, a.z), Vector3(a.x, .05, a.z), Vector3.UP)
	for x in [a.x, (a.x + e.x) * .5, e.x]: for z in [a.z, e.z]: b.doos("hout", Vector3(x, 1.25, z), Vector3(.09, 2.5, .09))
	for z in [a.z, e.z]: b.doos("hout", Vector3((a.x + e.x) * .5, 2.5, z), Vector3(VOLIERE.size.x, .09, .09))
	for x in [a.x, e.x]: b.doos("hout", Vector3(x, 2.5, (a.z + e.z) * .5), Vector3(.09, .09, VOLIERE.size.z))
	var dg := [[e.x - a.x - 1.5, 0.0, 1.1, 2.05]]; _wand(b, "zk_gaas", Vector3(a.x, 0, a.z), X, 6.5, 2.5, [], Z); _wand(b, "zk_gaas", Vector3(a.x, 0, e.z), X, 6.5, 2.5, dg, Z); _wand(b, "zk_gaas", Vector3(a.x, 0, a.z), Z, 5.0, 2.5, [], X); _wand(b, "zk_gaas", Vector3(e.x, 0, a.z), Z, 5.0, 2.5, [], X); b.vlak("zk_gaas", Vector3(a.x, 2.5, e.z), Vector3(e.x, 2.5, e.z), Vector3(e.x, 2.5, a.z), Vector3(a.x, 2.5, a.z), Vector3.UP)
	for s in [0.0, 1.1]: b.doos("hout", Vector3(e.x - 1.5 + s, 1.05, e.z), Vector3(.07, 2.1, .08))
	b.doos("hout", Vector3(e.x - .95, 2.08, e.z), Vector3(1.15, .07, .08))
	for i in 4: b.rond("hout", Vector3(a.x + 1.0 + i * 1.3, 1.15 + (i % 2) * .5, a.z + .1), Vector3(a.x + 1.0 + i * 1.3, 1.15 + (i % 2) * .5, e.z - .9), .018, .018, 7)
	for m in [[a.x, e.x, a.z - .05, a.z + .05], [a.x - .05, a.x + .05, a.z, e.z], [e.x - .05, e.x + .05, a.z, e.z], [a.x, e.x - 1.5, e.z - .05, e.z + .05], [e.x - .4, e.x, e.z - .05, e.z + .05]]: w._dicht(v, Vector3(m[0], 0, m[2]), Vector3(m[1], 2.5, m[3]))
	# dixi
	var d := DIXI - O; b.doos("zk_dixi", d + Vector3(0, 1.1, -.58), Vector3(1.2, 2.2, .04)); b.doos("wit", d + Vector3(0, 2.25, 0), Vector3(1.26, .10, 1.26)); b.doos("zk_dixi", d + Vector3(0, .24, -.32), Vector3(1.12, .46, .5)); b.ring("wit", d + Vector3(0, .50, -.30), Vector3.UP, .17, .03); b.rond("zk_bruin", d + Vector3(0, .44, -.30), d + Vector3(0, .485, -.30), .155, .155, 18); b.doos("grijsplastic", d + Vector3(0, .02, 0), Vector3(1.2, .05, 1.2))
	for s in [-1, 1]: b.doos("zk_dixi", d + Vector3(s * .59, 1.1, 0), Vector3(.04, 2.2, 1.2))
	b.doos("zk_dixi", d + Vector3(-1.05, 1.1, .80), Vector3(1.05, 2.05, .04), Basis(Vector3.UP, .9)); w._dicht(v, d + Vector3(-.62, 0, -.62), d + Vector3(.62, 2.2, -.05)); 
	for s in [-1, 1]: w._dicht(v, d + Vector3(s * .59 - .03, 0, -.6), d + Vector3(s * .59 + .03, 2.2, .6))
	w._i(v.n, b.klaar(), Vector3.ZERO, 0, {}).name = "erf"
	_bord(v, "Ruby's parkieten", Vector3(-15.76, .78, 4.4), PI / 2, 60, Color(.95, .85, .3)); _bord(v, "Niet voeren. Niet aaien. Niet braden.", Vector3(-15.76, .52, 4.4), PI / 2, 26, Color(.9, .88, .8))
