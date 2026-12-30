extends RefCounted
## Slagerij Het Lieve Mensje, Oudestraat 212 in Kampfen. De pui staat in de straat; de winkel, het slachthuis en de binnenplaats staan los van de stad (net als bij De Uitbuiter).
## Maten binnen: meters vanaf O. OUD is het vak van het eerste pand op het bedrijventerrein.
const Bw := preload("res://scripts/nl_bouw.gd"); const Pl := preload("res://scripts/nl_plekken.gd")
const OUD := Vector2i(4, -1); const O := Vector3(15817, 0, 0); const TEGEL := Vector2i(264, 0); const X := Vector3.RIGHT; const Z := Vector3.BACK
const SN := Vector2(.741, -.672); const SGEVEL := Vector3(6764.75, 0, -170.55); const SDEUR := SGEVEL + Vector3(SN.x * 1.3 + 1.21, 0, SN.y * 1.3 + 1.33); const BINNEN := O + Vector3(17.3, 0, -4.4); const UIT := O + Vector3(16.75, 0, -4.4)
const DEUR := O + Vector3(15.0, 0, -4.4); const BALIE := O + Vector3(20.75, 0, -8.6); const RIJ := O + Vector3(17.9, 0, -8.6); const TOON := O + Vector3(19.45, .93, -9.0)
const STROOM := O + Vector3(24.0, 0, 1.2); const HAAK := O + Vector3(25.6, 0, -3.6); const BLOK := O + Vector3(28.6, 0, -3.4); const MACHINE := O + Vector3(28.4, 0, -10.4); const MOLEN := O + Vector3(23.0, 0, -12.6); const KANTOOR := O + Vector3(22.6, 0, -7.4); const ALTAAR := O + Vector3(22.25, 1.7, 1.2)
const HOK := O + Vector3(28.2, 0, 3.6); const HOKKEN := [Vector3(27.2, 0, 4.7), Vector3(28.9, 0, 4.8), Vector3(27.9, 0, 3.7), Vector3(29.2, 0, 3.5)]; const LAAD := O + Vector3(23.9, 0, 7.6); const BUS := SGEVEL + Vector3(SN.x * 4.6 - .672 * 5.0, 0, SN.y * 4.6 - .741 * 5.0); const SLEUTEL := O + Vector3(17.0, 0, 9.4)
static func binnen(p: Vector3) -> bool: var q := p - O; return q.x > 16.0 and q.x < 30.0 and q.z > -14.0 and q.z < 16.0 and q.y < 3.3
static func bouw(w, v: Dictionary) -> void:
	Pl._stof(); var H := 3.3
	if not Bw._m.has("sl_vloer"):
		for q in [["sl_vloer", 0, Color(.55, .55, .52), Color(.50, .50, .47), .22], ["sl_wand", 1, Color(.70, .69, .64), Color(.74, .74, .71), .4], ["sl_rood", 4, Color(.42, .025, .03), Color.BLACK, .4], ["sl_bloed", 4, Color(.11, .006, .006), Color.BLACK, .2]]: var m := ShaderMaterial.new(); m.shader = load("res://shaders/nl_zaak.gdshader"); m.set_shader_parameter("soort", q[1]); m.set_shader_parameter("a", q[2]); m.set_shader_parameter("b", q[3]); m.set_shader_parameter("ruw", q[4]); Bw._m[q[0]] = m
	if not Bw._m.has("melkglas"): var mg_ := StandardMaterial3D.new(); mg_.albedo_color = Color(.70, .74, .74); mg_.roughness = .7; mg_.emission_enabled = true; mg_.emission = Color(.60, .66, .68); mg_.emission_energy_multiplier = .55; Bw._m["melkglas"] = mg_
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
	b.doos("sl_rood", Vector3(16.10, 1.14, -4.4), Vector3(.06, 2.26, 1.2)); b.doos("melkglas", Vector3(16.12, 1.45, -4.4), Vector3(.06, 1.3, .8)); b.doos("rubber", Vector3(16.9, .02, -4.4), Vector3(1.0, .03, 1.2))
	for i in range(1, 5): b.doos("melkglas", Vector3(16.02, g[i][1] + g[i][3] * .5, -14 + g[i][0] + g[i][2] * .5), Vector3(.02, g[i][3], g[i][2]))
	# de binnenplaats achter het slachthuis: hoge muren, open lucht
	b.vlak("tegel", Vector3(16, .012, 16), Vector3(30, .012, 16), Vector3(30, .012, 6.0), Vector3(16, .012, 6.0), Vector3.UP)
	for q in [[Vector3(15.9, 1.9, 11), Vector3(.3, 3.8, 10.4)], [Vector3(30.1, 1.9, 11), Vector3(.3, 3.8, 10.4)], [Vector3(23, 1.9, 16.1), Vector3(14.5, 3.8, .3)]]: b.doos("steen", q[0], q[1]); b.doos("betonlicht", q[0] + Vector3(0, 1.93, 0), q[1] * Vector3(1.0, 0, 1.0) + Vector3(.1, .07, .1)); w._dicht(v, q[0] - q[1] * .5, q[0] + q[1] * .5)
	b.doos("golf", Vector3(23.9, 1.55, 15.92), Vector3(3.4, 3.1, .08)); b.doos("zwart", Vector3(20.6, .5, 14.9), Vector3(1.0, 1.0, .8)); b.doos("zwart", Vector3(19.4, .5, 14.9), Vector3(1.0, 1.0, .8)); w._dicht(v, Vector3(18.9, 0, 14.5), Vector3(21.1, 1.0, 15.9))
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
	b.doos("geel" if Bw._m.has("geel") else "wit", Vector3(23.9, .02, 6.9), Vector3(2.6, .015, .10)); b.doos("zwart", SLEUTEL - O + Vector3(-.90, 1.35, 0), Vector3(.10, .30, .24))
	w._i(v.n, b.klaar(), Vector3.ZERO, 0, {"steen": Vector4(.40, .36, .30, .3)}).name = "slagerij"
	var bo := func(t: String, p: Vector3, yaw: float, m: int, k: Color) -> void: Pl._bord(v, t, p, yaw, m, k)
	bo.call("Vandaag vers: buurman", Vector3(21.38, 2.7, -9.4), -PI / 2, 54, Color(.35, .03, .03)); bo.call("Al onze mensen hebben een naam gehad", Vector3(21.38, 2.42, -9.4), -PI / 2, 28, Color(.25, .20, .16)); bo.call("Keurmerk: Gelukkig Mens, 2 sterren", Vector3(21.38, 2.2, 1.8), -PI / 2, 30, Color(.05, .30, .10)); bo.call("Zij voelen er niets van. Dat hebben wij ze gevraagd.", Vector3(29.78, 2.5, -3.4), -PI / 2, 30, Color(.35, .03, .03)); bo.call("Aanvoer", Vector3(23.9, 2.75, 6.06), 0, 64, Color(.92, .90, .85)); bo.call("Sleutels busje", Vector3(15.86, 1.75, 4.6), -PI / 2, 26, Color(.92, .90, .85)); bo.call("Scharrelruimte", Vector3(28.05, 2.32, 2.36), PI, 44, Color(.05, .30, .10))
	for p in [Vector3(18.4, 2.8, -9.0), Vector3(18.4, 2.8, 1.5)]: Pl._licht(v, p, 2.2, 9.0, Color(1, .90, .78))
	for p in [Vector3(25.4, 2.9, -1.0), Vector3(26.0, 2.9, -9.5), Vector3(27.6, 2.7, 4.2)]: Pl._licht(v, p, 2.0, 8.5, Color(.86, .95, 1.0))
	for m in [[16, 16.25, -14, 6], [29.75, 30, -14, 6], [16, 30, -14, -13.75], [16, 22.6, 5.75, 6], [25.2, 30, 5.75, 6], [21.38, 21.62, -14, -2.6], [21.38, 21.62, -1.3, 6]]: w._dicht(v, Vector3(m[0], 0, m[2]), Vector3(m[1], H + .3, m[3]))
	for q in [[Vector3(18.95, 0, -11.85), Vector3(19.95, 1.4, -6.15)], [Vector3(26.2, 0, 2.35), Vector3(29.8, 2.1, 2.45)], [Vector3(26.25, 0, 2.4), Vector3(26.35, 2.1, 5.8)], [hb + Vector3(-.48, 0, -.85), hb + Vector3(.48, .9, .85)], [kt + Vector3(-.9, 0, -.65), kt + Vector3(-.26, .8, .65)], [Vector3(23.3, 0, 1.72), Vector3(24.7, 1.3, 1.85)], [Vector3(23.3, 0, .6), Vector3(23.42, 1.3, 1.8)], [Vector3(16, H, -14), Vector3(30, H + .4, 6)], [Vector3(15.1, 0, -5.12), Vector3(16, 2.2, -5.03)]]: w._dicht(v, q[0], q[1])
static func pui() -> Node3D:
	## de winkelpui aan de Oudestraat. Hier: x langs de gevel, z naar de straat; 5,8 meter breed
	Pl._stof(); var n := Node3D.new(); n.name = "slagerij_pui"; n.position = SGEVEL + Vector3(SN.x, 0, SN.y) * .02; n.rotation.y = atan2(SN.x, SN.y); var b = Bw.Bouw.new(); var Inb := preload("res://scripts/nl_inboedel.gd")
	var rd: String = Inb._m("sp_rood", Color(.30, .018, .022), .35); var cr: String = Inb._m("sp_creme", Color(.66, .61, .50), .5); var teg: String = Inb._m("sp_tegel", Color(.62, .64, .60), .18); var zw: String = Inb._m("sp_zw", Color(.02, .02, .022), .4); var goud: String = Inb._m("sp_goud", Color(.62, .42, .10), .3); var wa: String = Inb._m("sp_warm", Color(.75, .62, .46), .6, .55)
	b.doos(cr, Vector3(0, 1.62, .03), Vector3(5.66, 3.24, .10))
	for x in [-2.78, .72, 2.78]: b.doos(rd, Vector3(x, 1.42, .10), Vector3(.20, 2.84, .12)); b.doos(goud, Vector3(x, 2.70, .17), Vector3(.22, .05, .03)); b.doos(goud, Vector3(x, .56, .17), Vector3(.22, .05, .03))
	# etalage: een verlichte bak met rails, haken en wat eraan hangt
	b.doos(teg, Vector3(-1.03, .30, .11), Vector3(3.30, .60, .13)); for i in 11: b.doos(zw, Vector3(-2.68 + i * .33, .30, .178), Vector3(.008, .60, .004))
	b.doos(zw, Vector3(-1.03, .30, .178), Vector3(3.30, .008, .004)); b.doos(wa, Vector3(-1.03, 1.60, .085), Vector3(3.30, 2.0, .01)); b.doos("wit", Vector3(-1.03, .62, .19), Vector3(3.34, .05, .24))
	b.rond("staal", Vector3(-2.6, 2.42, .16), Vector3(.55, 2.42, .16), .012, .012, 8); for i in 9: b.rond("staal", Vector3(-2.42 + i * .35, 2.42, .16), Vector3(-2.42 + i * .35, 2.26, .16), .006, .006, 6)
	for i in 9: if i % 3 == 1: for j in 5: b.rond("zk_bruin", Vector3(-2.42 + i * .35 + .02 * sin(j * 2.0), 2.24 - j * .15, .16), Vector3(-2.42 + i * .35 + .02 * sin(j * 2.0 + 1.0), 2.11 - j * .15, .16), .026, .026, 9)
	b.doos("helder", Vector3(-1.03, 1.62, .27), Vector3(3.30, 2.0, .012)); for x in [-2.68, .62]: b.doos(rd, Vector3(x, 1.62, .22), Vector3(.05, 2.04, .12))
	b.doos(rd, Vector3(-1.03, 2.66, .22), Vector3(3.36, .07, .12))
	# de deur
	b.doos(rd, Vector3(1.75, 1.16, .10), Vector3(1.14, 2.30, .08)); b.doos(wa, Vector3(1.75, 1.45, .143), Vector3(.78, 1.30, .01)); b.doos("helder", Vector3(1.75, 1.45, .155), Vector3(.80, 1.32, .01)); b.rond(goud, Vector3(1.33, 1.0, .20), Vector3(1.33, 1.3, .20), .015, .015, 8); b.doos("betonlicht", Vector3(1.75, .06, .26), Vector3(1.3, .12, .36)); b.doos(wa, Vector3(1.75, 2.58, .10), Vector3(1.10, .34, .02))
	# naambord, en een gestreepte luifel
	b.doos(rd, Vector3(0, 3.14, .17), Vector3(5.72, .56, .12)); b.doos(goud, Vector3(0, 3.43, .18), Vector3(5.80, .04, .16)); b.doos(goud, Vector3(0, 2.85, .18), Vector3(5.80, .04, .16))
	for i in 20: b.doos("sl_rood" if i % 2 else "wit", Vector3(-2.66 + i * .28, 2.62, .72), Vector3(.28, .02, 1.12), Basis(X, .30)); b.doos("sl_rood" if i % 2 else "wit", Vector3(-2.66 + i * .28, 2.38, 1.25), Vector3(.28, .17 + .03 * float(i % 2), .015))
	# stoepbord
	b.doos("hout", Vector3(-1.9, .50, 1.75), Vector3(.62, 1.0, .03), Basis(X, -.16)); b.doos(zw, Vector3(-1.9, .54, 1.775), Vector3(.54, .82, .02), Basis(X, -.16))
	var mi := MeshInstance3D.new(); mi.mesh = b.klaar(); n.add_child(mi); mi.name = "pui"; var H = load("res://scripts/nl_slager.gd")
	for q in [["been", Vector3(-2.42, 1.78, .17), .62], ["arm", Vector3(-1.72, 1.86, .17), .72], ["ribben", Vector3(-1.37, 1.95, .17), .8], ["been", Vector3(-.67, 1.78, .17), .62], ["arm", Vector3(-.32, 1.86, .17), .72], ["ribben", Vector3(.38, 1.95, .17), .8]]: var x := MeshInstance3D.new(); x.mesh = H.stuk(q[0]); x.material_override = H.huid(); n.add_child(x); x.position = q[1]; x.rotation = Vector3(-PI / 2, .3, 0); x.scale = Vector3.ONE * minf(1.0, q[2] * 1.4); x.visibility_range_end = 60.0
	var v_ := MeshInstance3D.new(); v_.mesh = H.stuk("varken"); v_.material_override = H.huid(.75); n.add_child(v_); v_.position = Vector3(2.55, 0, 1.0); v_.rotation.y = PI + .25; v_.scale = Vector3.ONE * .95      # de slager zelf, van polyester
	for q in [["SLAGERIJ HET LIEVE MENSJE", Vector3(0, 3.14, .245), 84, Color(.86, .66, .22)], ["Met liefde geslacht. Sinds vanochtend.", Vector3(-1.03, 2.50, .285), 25, Color(.30, .02, .02)], ["Mensen verboden,\nook aangelijnd", Vector3(1.75, 1.72, .17), 14, Color(.28, .02, .02)], ["212", Vector3(2.52, 1.75, .17), 24, Color(.30, .02, .02)], ["VANDAAG\n\nbuurman, per ons\nscharrelcollega\nrestje schoonfamilie", Vector3(-1.9, .60, 1.80), 12, Color(.90, .89, .84)]]:
		var l := Label3D.new(); l.text = q[0]; l.font = preload("res://scripts/nl_menudelen.gd").letter(true); l.font_size = q[2]; l.pixel_size = .005; l.modulate = q[3]; l.outline_size = 0; l.shaded = true; l.double_sided = false; l.position = q[1]; n.add_child(l); if q[1].z > 1.0: l.rotation.x = -.16
	Pl._licht({"n": n}, Vector3(-1.0, 2.1, .9), 1.1, 4.5, Color(1, .80, .58)); return n
