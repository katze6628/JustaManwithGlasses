extends RefCounted
## Het gebouw van Slagerij Het Lieve Mensje: winkel voor, slachthuis achter, hokken, laaddeur. Vak (4, -1), rechts van de weg.
const Bw := preload("res://scripts/nl_bouw.gd"); const Pl := preload("res://scripts/nl_plekken.gd")
const VAK := Vector2i(4, -1); const O := Vector3(240, 0, -120); const X := Vector3.RIGHT; const Z := Vector3.BACK
const DEUR := O + Vector3(15.0, 0, -4.4); const BALIE := O + Vector3(20.75, 0, -8.6); const RIJ := O + Vector3(17.9, 0, -8.6); const TOON := O + Vector3(19.45, .93, -9.0)
const STROOM := O + Vector3(24.0, 0, 1.2); const HAAK := O + Vector3(25.6, 0, -3.6); const BLOK := O + Vector3(28.6, 0, -3.4); const MACHINE := O + Vector3(28.4, 0, -10.4); const MOLEN := O + Vector3(23.0, 0, -12.6); const KANTOOR := O + Vector3(22.6, 0, -7.4); const ALTAAR := O + Vector3(22.25, 1.7, 1.2)
const HOK := O + Vector3(28.2, 0, 3.6); const HOKKEN := [Vector3(27.2, 0, 4.7), Vector3(28.9, 0, 4.8), Vector3(27.9, 0, 3.7), Vector3(29.2, 0, 3.5)]; const LAAD := O + Vector3(23.9, 0, 7.6); const BUS := O + Vector3(11.4, 0, 9.0); const SLEUTEL := O + Vector3(15.2, 0, 4.6)
static func binnen(p: Vector3) -> bool: var q := p - O; return q.x > 16.0 and q.x < 30.0 and q.z > -14.0 and q.z < 6.0 and q.y < 3.3
static func bouw(w, v: Dictionary) -> void:
	Pl._stof(); var H := 3.3
	if not Bw._m.has("sl_vloer"):
		for q in [["sl_vloer", 0, Color(.55, .55, .52), Color(.50, .50, .47), .22], ["sl_wand", 1, Color(.70, .69, .64), Color(.74, .74, .71), .4], ["sl_rood", 4, Color(.42, .025, .03), Color.BLACK, .4], ["sl_bloed", 4, Color(.11, .006, .006), Color.BLACK, .2]]: var m := ShaderMaterial.new(); m.shader = load("res://shaders/nl_zaak.gdshader"); m.set_shader_parameter("soort", q[1]); m.set_shader_parameter("a", q[2]); m.set_shader_parameter("b", q[3]); m.set_shader_parameter("ruw", q[4]); Bw._m[q[0]] = m
	var b = Bw.Bouw.new(); var fo := Vector3(16, 0, -14); var g := [[9.0, .02, 1.2, 2.25], [1.0, .6, 3.4, 2.0], [5.0, .6, 3.4, 2.0], [11.2, .85, 2.6, 1.75], [15.4, .85, 2.6, 1.75]]; var ld := [[4.6, .02, 2.6, 2.5]]
	b.muur("steen", fo, Z, 20.0, H + .35, g, .2); b.muur("steen", Vector3(30, 0, 6), -Z, 20.0, H + .35, [], .1); b.muur("steen", Vector3(30, 0, -14), -X, 14.0, H + .35, [], .1); Pl._wand(b, "steen", Vector3(16, 0, 6), X, 14.0, H + .35, [[6.6, .02, 2.6, 2.5]], Z)
	for i in range(1, 5): Pl._raam(b, fo + Vector3(.12, 0, 0), Z, g[i])
	# wanden binnen; de tussenmuur staat op x = 21.5
	Pl._wand(b, "sl_wand", fo + Vector3(.2, 0, 0), Z, 20.0, H, g, X); Pl._wand(b, "sl_wand", Vector3(16.2, 0, 5.8), X, 13.6, H, [[6.4, .02, 2.6, 2.5]], -Z); Pl._wand(b, "sl_wand", Vector3(16.2, 0, -13.8), X, 13.6, H, [], Z); Pl._wand(b, "sl_wand", Vector3(29.8, 0, -14), Z, 20.0, H, [], -X)
	var mg := [[11.4, .0, 1.3, 2.2]]; Pl._wand(b, "sl_wand", Vector3(21.4, 0, -14), Z, 20.0, H, mg, -X); Pl._wand(b, "sl_wand", Vector3(21.6, 0, -14), Z, 20.0, H, mg, X)
	for s in [0.0, 1.3]: b.doos("zk_rvs", Vector3(21.5, 1.1, -2.6 + s), Vector3(.26, 2.2, .05))
	b.doos("zk_rvs", Vector3(21.5, 2.2, -1.95), Vector3(.26, .06, 1.35))
	for i in 7: b.doos("helder", Vector3(21.5 + (i % 2) * .02, 1.12, -2.5 + i * .185), Vector3(.012, 2.05, .19))      # plastic lamellen
	b.vlak("zk_vloer", Vector3(16.1, .015, 5.9), Vector3(21.5, .015, 5.9), Vector3(21.5, .015, -13.9), Vector3(16.1, .015, -13.9), Vector3.UP); b.vlak("sl_vloer", Vector3(21.5, .015, 6.0), Vector3(29.9, .015, 6.0), Vector3(29.9, .015, -13.9), Vector3(21.5, .015, -13.9), Vector3.UP)
	b.vlak("zk_plafond", Vector3(16.1, H, 5.9), Vector3(29.9, H, 5.9), Vector3(29.9, H, -13.9), Vector3(16.1, H, -13.9), Vector3.DOWN); b.doos("dakleer", Vector3(23, H + .30, -4), Vector3(14, .12, 20)); b.doos("antraciet", Vector3(15.96, H + .42, -4), Vector3(.14, .2, 20.1)); b.doos("wit", Vector3(15.90, 2.98, -4), Vector3(.10, .62, 12.0))
	for i in 24: b.doos("sl_rood" if i % 2 else "wit", Vector3(15.45, 2.55, -13.6 + i * .42), Vector3(1.0, .03, .42), Basis(Vector3.BACK, .32))      # luifel
	b.doos("sl_rood", Vector3(15.6, 1.12, -5.08), Vector3(1.0, 2.2, .05)); b.doos("helder", Vector3(15.6, 1.4, -5.08), Vector3(.7, 1.3, .06)); b.doos("rubber", Vector3(15.4, .02, -4.4), Vector3(1.0, .03, 1.2))
	# toonbank: rvs onderkant, bakken, glas ervoor en erboven
	b.doos("sl_rood", Vector3(19.45, .42, -9.0), Vector3(.86, .80, 5.6)); b.doos("zk_rvs", Vector3(19.45, .86, -9.0), Vector3(.94, .10, 5.7)); b.doos("wit", Vector3(19.45, .915, -9.0), Vector3(.80, .012, 5.5)); b.doos("helder", Vector3(19.02, 1.12, -9.0), Vector3(.012, .42, 5.6), Basis(Vector3.BACK, -.18)); b.doos("helder", Vector3(19.35, 1.34, -9.0), Vector3(.56, .012, 5.6)); b.doos("zk_rvs", Vector3(19.72, 1.33, -9.0), Vector3(.24, .03, 5.7))
	for i in 9: b.doos("zk_rvs", Vector3(19.45, .925, -11.66 + i * .665), Vector3(.74, .02, .012))
	b.doos("zwart", Vector3(20.0, 1.46, -6.6), Vector3(.34, .22, .36)); b.doos("zwart", Vector3(20.02, 1.68, -6.6), Vector3(.04, .24, .30), Basis(Vector3.BACK, .25));
	for i in 3: b.doos("hout", Vector3(21.25, 1.0 + i * .55, -9.6), Vector3(.25, .03, 3.0))
	for i in 14: b.rond(["rood", "zk_bruin", "wit"][i % 3], Vector3(21.25, 1.02 + (i % 3) * .55, -11.0 + i * .21), Vector3(21.25, 1.20 + (i % 3) * .55, -11.0 + i * .21), .05, .05, 10)
	# slachthuis: stroomhok, rail met haken, hakblok, hokken, bureau
	b.doos("zk_rvs", STROOM - O + Vector3(-.62, .65, 0), Vector3(.05, 1.3, 1.1)); b.doos("zk_rvs", STROOM - O + Vector3(0, .65, .58), Vector3(1.2, 1.3, .05)); b.doos("zk_rvs", STROOM - O + Vector3(0, .03, 0), Vector3(1.25, .05, 1.2)); b.doos("rood", STROOM - O + Vector3(-.64, 1.5, .3), Vector3(.10, .35, .28))
	b.doos("staal", Vector3(25.6, 3.12, -5.0), Vector3(.10, .14, 12.0))
	for i in 6: b.rond("staal", Vector3(25.6, 3.06, -9.8 + i * 1.55), Vector3(25.6, 2.72, -9.8 + i * 1.55), .012, .012, 6); b.ring("staal", Vector3(25.6, 2.64, -9.8 + i * 1.55), Vector3.RIGHT, .075, .011)
	var hb := BLOK - O; b.doos("hout", hb + Vector3(0, .78, 0), Vector3(.95, .20, 1.7)); b.doos("zk_rvs", hb + Vector3(0, .34, 0), Vector3(.85, .68, 1.5)); b.doos("zk_rvs", Vector3(29.55, 1.75, -3.4), Vector3(.05, .06, 1.6))
	for i in 5: b.doos("staal", Vector3(29.5, 1.60 - i % 2 * .04, -4.0 + i * .3), Vector3(.012, .26 + i % 2 * .08, .05 + i % 3 * .035)); b.doos("zwart", Vector3(29.5, 1.80, -4.0 + i * .3), Vector3(.02, .13, .03))
	b.rond("zk_rvs", HAAK - O + Vector3(0, .02, 0), HAAK - O + Vector3(0, .34, 0), .20, .27, 20); b.rond("zwart", Vector3(25.6, .018, -6.6), Vector3(25.6, .024, -6.6), .16, .16, 18); b.vlak("sl_bloed", Vector3(24.9, .019, -2.6), Vector3(26.3, .019, -2.6), Vector3(26.1, .019, -4.9), Vector3(25.1, .019, -4.9), Vector3.UP)
	for z in [2.4]: Pl._wand(b, "zk_gaas", Vector3(26.3, 0, z), X, 3.5, 2.1, [], Vector3.FORWARD); b.doos("staal", Vector3(28.05, 2.1, z), Vector3(3.5, .06, .06)); b.doos("staal", Vector3(28.05, 1.05, z), Vector3(3.5, .04, .04))
	Pl._wand(b, "zk_gaas", Vector3(26.3, 0, 2.4), Z, 3.4, 2.1, [], -X); b.doos("staal", Vector3(26.3, 2.1, 4.1), Vector3(.06, .06, 3.4))
	for q in [Vector3(26.3, 1.05, 2.4), Vector3(26.3, 1.05, 5.75), Vector3(28.1, 1.05, 2.4), Vector3(29.75, 1.05, 2.4)]: b.doos("staal", q, Vector3(.06, 2.1, .06))
	var kt := KANTOOR - O; b.doos("hout", kt + Vector3(-.55, .74, 0), Vector3(.62, .04, 1.3)); b.doos("zwart", kt + Vector3(-.66, 1.06, 0), Vector3(.04, .36, .58)); b.doos("grijsplastic", kt + Vector3(-.40, .775, 0), Vector3(.16, .02, .44))
	for s in [-1, 1]: b.doos("hout", kt + Vector3(-.55, .36, s * .6), Vector3(.55, .72, .04))
	# buiten: laadplek en parkeerplek
	b.vlak("tegel", Vector3(8, .012, 15.6), Vector3(29.8, .012, 15.6), Vector3(29.8, .012, 6.05), Vector3(8, .012, 6.05), Vector3.UP); b.doos("geel" if Bw._m.has("geel") else "wit", Vector3(23.9, .02, 6.9), Vector3(2.6, .015, .10)); b.doos("zwart", SLEUTEL - O + Vector3(.72, 1.35, 0), Vector3(.10, .30, .24))
	w._i(v.n, b.klaar(), Vector3.ZERO, 0, {"steen": Vector4(.40, .36, .30, .3)}).name = "slagerij"
	var bo := func(t: String, p: Vector3, yaw: float, m: int, k: Color) -> void: Pl._bord(v, t, p, yaw, m, k)
	bo.call("SLAGERIJ HET LIEVE MENSJE", Vector3(15.83, 2.99, -4), -PI / 2, 104, Color(.45, .02, .03)); bo.call("Met liefde geslacht. Sinds vanochtend.", Vector3(15.83, 2.62, 1.6), -PI / 2, 38, Color(.92, .90, .85)); bo.call("Mensen verboden, ook aangelijnd", Vector3(15.86, 1.95, -3.0), -PI / 2, 26, Color(.92, .90, .85))
	bo.call("Vandaag vers: buurman", Vector3(21.38, 2.7, -9.4), -PI / 2, 54, Color(.35, .03, .03)); bo.call("Al onze mensen hebben een naam gehad", Vector3(21.38, 2.42, -9.4), -PI / 2, 28, Color(.25, .20, .16)); bo.call("Keurmerk: Gelukkig Mens, 2 sterren", Vector3(21.38, 2.2, 1.8), -PI / 2, 30, Color(.05, .30, .10)); bo.call("Zij voelen er niets van. Dat hebben wij ze gevraagd.", Vector3(29.78, 2.5, -3.4), -PI / 2, 30, Color(.35, .03, .03)); bo.call("Aanvoer", Vector3(23.9, 2.75, 6.06), 0, 64, Color(.92, .90, .85)); bo.call("Sleutels busje", Vector3(15.86, 1.75, 4.6), -PI / 2, 26, Color(.92, .90, .85)); bo.call("Scharrelruimte", Vector3(28.05, 2.32, 2.36), PI, 44, Color(.05, .30, .10))
	for p in [Vector3(18.4, 2.8, -9.0), Vector3(18.4, 2.8, 1.5)]: Pl._licht(v, p, 2.2, 9.0, Color(1, .90, .78))
	for p in [Vector3(25.4, 2.9, -1.0), Vector3(26.0, 2.9, -9.5), Vector3(27.6, 2.7, 4.2)]: Pl._licht(v, p, 2.0, 8.5, Color(.86, .95, 1.0))
	for m in [[16, 16.25, -14, -5], [16, 16.25, -3.8, 6], [29.75, 30, -14, 6], [16, 30, -14, -13.75], [16, 22.6, 5.75, 6], [25.2, 30, 5.75, 6], [21.38, 21.62, -14, -2.6], [21.38, 21.62, -1.3, 6]]: w._dicht(v, Vector3(m[0], 0, m[2]), Vector3(m[1], H + .3, m[3]))
	for q in [[Vector3(18.95, 0, -11.85), Vector3(19.95, 1.4, -6.15)], [Vector3(26.2, 0, 2.35), Vector3(29.8, 2.1, 2.45)], [Vector3(26.25, 0, 2.4), Vector3(26.35, 2.1, 5.8)], [hb + Vector3(-.48, 0, -.85), hb + Vector3(.48, .9, .85)], [kt + Vector3(-.9, 0, -.65), kt + Vector3(-.26, .8, .65)], [Vector3(23.3, 0, 1.72), Vector3(24.7, 1.3, 1.85)], [Vector3(23.3, 0, .6), Vector3(23.42, 1.3, 1.8)], [Vector3(16, H, -14), Vector3(30, H + .4, 6)], [Vector3(15.1, 0, -5.12), Vector3(16, 2.2, -5.03)]]: w._dicht(v, q[0], q[1])
