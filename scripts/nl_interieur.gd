extends Node3D
## Het binnenwerk van een auto, bovenop de grove binnenkant uit het model: werkende klokken, middenscherm, roosters, pook, deurpanelen, zonnekleppen, pedalen en een spiegel die echt spiegelt.
## Zit alleen in de auto van de speler en in auto's vlakbij. Maten volgen uit dezelfde getallen als het model (nl_autodata.gd).
const Bw := preload("res://scripts/nl_bouw.gd"); const Aandr := preload("res://scripts/nl_aandrijving.gd")
static var _m := {}; static var _st := {}
var w; var g; var eigen := false; var pook: Node3D; var sv: SubViewport; var klok: Control; var sp: SubViewport; var spcam: Camera3D; var spm: MeshInstance3D; var t := 0.0
static func _mat(n: String) -> Material:
	if _st.has(n): return _st[n]
	var m := StandardMaterial3D.new()
	match n:
		"donker": m.albedo_color = Color(.030, .031, .034); m.roughness = .82
		"glanszwart": m.albedo_color = Color(.012, .012, .014); m.roughness = .12
		"chroom": m.albedo_color = Color(.62, .63, .64); m.metallic = 1.0; m.roughness = .28
		"licht": m.albedo_color = Color(.36, .35, .33); m.roughness = .9
		"stof": m.albedo_color = Color(.075, .078, .085); m.roughness = .95
		"rubber": m.albedo_color = Color(.018, .018, .019); m.roughness = .9
	_st[n] = m; return m
static func bouw(ty: int, M: Dictionary) -> ArrayMesh:
	if _m.has(ty): return _m[ty]
	var b := Bw.Bouw.new(); var fw: float = M.kap; var gd: float = M.gord; var W: float = M.W; var hs: float = M.stoel.y - .47
	# klokkenhuis met kap erboven
	var kz := fw + .42; b.doos("donker", Vector3(-.37, gd + .118, kz + .015), Vector3(.33, .014, .15), Basis(Vector3.RIGHT, .10)); b.doos("donker", Vector3(-.37, gd + .055, kz - .055), Vector3(.32, .13, .03), Basis(Vector3.RIGHT, -.30))
	for s in [-1, 1]: b.doos("donker", Vector3(-.37 + s * .160, gd + .06, kz), Vector3(.016, .13, .13))
	# middenscherm met rand
	b.doos("glanszwart", Vector3(.02, gd + .075, fw + .44), Vector3(.265, .152, .016), Basis(Vector3.RIGHT, -.16)); b.doos("donker", Vector3(.02, gd + .01, fw + .43), Vector3(.06, .06, .05))
	# luchtroosters
	for x in [-W + .20, -.115, .155, W - .20]:
		b.doos("glanszwart", Vector3(x, gd - .055, fw + .535), Vector3(.125, .060, .02))
		for k in 5: b.doos("chroom" if k in [0, 4] else "donker", Vector3(x, gd - .080 + k * .0125, fw + .548), Vector3(.118, .0035, .012), Basis(Vector3.RIGHT, .5))
	# knoppen van de verwarming
	for k in 3: b.rond("chroom", Vector3(-.055 + k * .075, gd - .155, fw + .535), Vector3(-.055 + k * .075, gd - .155, fw + .560), .022, .020, 20, false); b.rond("rubber", Vector3(-.055 + k * .075, gd - .155, fw + .555), Vector3(-.055 + k * .075, gd - .155, fw + .566), .017, .015, 20)
	# dashboardkastje: naad en greep
	b.doos("rubber", Vector3(W * .5 + .05, gd - .115, fw + .522), Vector3(.40, .004, .008)); b.doos("chroom", Vector3(W * .5 + .05, gd - .135, fw + .526), Vector3(.10, .010, .012))
	# middenconsole: bekerhouders, armsteun, hoes van de pook
	for z in [fw + 1.02, fw + 1.12]: b.ring("chroom", Vector3(.0, .555, z), Vector3.UP, .038, .004, 24, 6); b.rond("rubber", Vector3(0, .553, z), Vector3(0, .556, z), .036, .036, 24)
	b.doos("stof", Vector3(0, .60, fw + 1.36), Vector3(.17, .09, .27)); b.rond("rubber", Vector3(0, .545, fw + .82), Vector3(0, .60, fw + .82), .055, .020, 14, false)
	# pedalen
	for q in [[-.30, .055], [-.40, .075]]: b.doos("rubber", Vector3(q[0], .40, fw + .16), Vector3(q[1], .085, .012), Basis(Vector3.RIGHT, -.5)); b.doos("chroom", Vector3(q[0], .50, fw + .12), Vector3(.012, .16, .010), Basis(Vector3.RIGHT, -.25))
	# portieren: armsteun, greep, raamknoppen, luidspreker, sierlijst
	for s in [-1, 1]:
		var x: float = s * (W - .118); var z0: float = M.deur[0]; var z1: float = M.deur[1]; var zm := (z0 + z1) * .5
		b.doos("stof", Vector3(x, gd - .235, zm + .08), Vector3(.070, .050, .44)); b.doos("chroom", Vector3(s * (W - .108), gd - .10, zm - .20), Vector3(.012, .028, .115)); b.doos("rubber", Vector3(s * (W - .106), gd - .10, zm - .20), Vector3(.014, .045, .140)); b.doos("chroom", Vector3(s * (W - .080), gd - .165, zm), Vector3(.008, .010, (z1 - z0) * .78))
		for k in (4 if s < 0 else 1): b.doos("glanszwart", Vector3(x, gd - .206, zm - .06 + k * .042), Vector3(.022, .012, .028), Basis(Vector3.RIGHT, .18))
		b.ring("donker", Vector3(s * (W - .083), .43, z0 + .24), Vector3.RIGHT, .075, .008, 28, 6); b.rond("rubber", Vector3(s * (W - .085), .43, z0 + .24), Vector3(s * (W - .080), .43, z0 + .24), .070, .070, 28)
	# zonnekleppen tegen het dak, net achter de voorruit
	var zk: float = fw + (M.dak - .05 - gd) * M.raamhel + .10
	for s in [-1, 1]: b.doos("licht", Vector3(s * .37, M.dak - .035, zk + .06), Vector3(.40, .016, .15), Basis(Vector3.RIGHT, -.16))
	var ar := ArrayMesh.new()
	for k in b.d:
		var q: Dictionary = b.d[k]; var a := []; a.resize(Mesh.ARRAY_MAX); a[0] = q.V; a[1] = q.N; a[Mesh.ARRAY_INDEX] = q.I; ar.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); ar.surface_set_material(ar.get_surface_count() - 1, _mat(k))
	_m[ty] = ar; return ar
func maak(auto, spel, van_speler: bool) -> void:
	w = auto; g = spel; eigen = van_speler; var M: Dictionary = w.M; var x := MeshInstance3D.new(); x.mesh = bouw(w.t, M); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); w.lijf.add_child(self)
	pook = Node3D.new(); pook.position = Vector3(0, .56, M.kap + .82); add_child(pook); var p := MeshInstance3D.new(); var b := Bw.Bouw.new(); b.rond("chroom", Vector3.ZERO, Vector3(0, .13, .01), .007, .006, 10, false); b.rond("glanszwart", Vector3(0, .115, .008), Vector3(0, .165, .012), .018, .023, 16, true); var ar := ArrayMesh.new()
	for k in b.d: var q: Dictionary = b.d[k]; var a := []; a.resize(Mesh.ARRAY_MAX); a[0] = q.V; a[1] = q.N; a[Mesh.ARRAY_INDEX] = q.I; ar.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); ar.surface_set_material(ar.get_surface_count() - 1, _mat(k))
	p.mesh = ar; pook.add_child(p); _scherm()
func _scherm() -> void:
	## klokken en middenscherm: een plaatje dat meeloopt. In andermans auto staat het stil op een donker beeld
	var M: Dictionary = w.M; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(.04, .05, .06)
	if eigen and DisplayServer.get_name() != "headless":
		sv = SubViewport.new(); sv.size = Vector2i(1024, 256); sv.disable_3d = true; sv.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(sv); klok = Control.new(); klok.size = Vector2(1024, 256); sv.add_child(klok); klok.draw.connect(_teken); m.albedo_texture = sv.get_texture(); m.albedo_color = Color.WHITE; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	for q in [[Vector3(-.37, M.gord + .058, M.kap + .386), Vector2(.295, .108), -.30, 0.0, .625], [Vector3(.02, M.gord + .077, M.kap + .4495), Vector2(.245, .134), -.16, .65, .35]]:
		var x := MeshInstance3D.new(); var a := []; a.resize(Mesh.ARRAY_MAX); var h: Vector2 = q[1] * .5; a[0] = PackedVector3Array([Vector3(-h.x, h.y, 0), Vector3(h.x, h.y, 0), Vector3(h.x, -h.y, 0), Vector3(-h.x, -h.y, 0)]); a[1] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(q[3], 0), Vector2(q[3] + q[4], 0), Vector2(q[3] + q[4], 1), Vector2(q[3], 1)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); x.mesh = am; x.material_override = m; x.position = q[0]; x.rotation.x = q[2]; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x)
func _teken() -> void:
	var f := ThemeDB.fallback_font; var c := klok; c.draw_rect(Rect2(0, 0, 1024, 256), Color(.012, .014, .018)); var mt := 7000.0 if w.t != 2 else 5000.0; var aan: bool = w.draait or w.speler; var nacht: float = clampf(g.wereld.avond, 0, 1); var wit := Color(.88, .91, .94).lerp(Color(1, .62, .28), nacht * .75) * (1.0 - .35 * nacht); wit.a = 1
	if not aan: return
	for k in 2:
		var m := Vector2(150 + 340 * k, 132); var a0 := deg_to_rad(140); var a1 := deg_to_rad(400); var mx := mt / 1000.0 if k == 0 else 22.0; c.draw_arc(m, 108, a0, a1, 60, wit * Color(1, 1, 1, .5), 2.0, true)
		if k == 0: c.draw_arc(m, 104, lerpf(a0, a1, Aandr.maxtoer(w.t) / mt), a1, 14, Color(.9, .12, .08), 7.0, true)
		for i in int(mx) + 1:
			var h := Vector2.from_angle(lerpf(a0, a1, i / mx)); var groot := k == 0 or i % 2 == 0; c.draw_line(m + h * (90 if groot else 98), m + h * 107, wit, 3.0 if groot else 1.5, true)
			if groot and (k == 0 or i % 4 == 0): c.draw_string(f, m + h * 72 + Vector2(-30, 7), str(i if k == 0 else i * 10), HORIZONTAL_ALIGNMENT_CENTER, 60, 19, wit)
		var v: float = w.toeren / mt if k == 0 else absf(w.v) * 3.6 / 220.0; var n := Vector2.from_angle(lerpf(a0, a1, clampf(v, 0, 1))); c.draw_line(m - n * 14, m + n * 96, Color(1, .30, .12), 5.0, true); c.draw_circle(m, 13, Color(.07, .075, .08)); c.draw_string(f, m + Vector2(-60, 74), "x1000" if k == 0 else "km/u", HORIZONTAL_ALIGNMENT_CENTER, 120, 15, wit * Color(1, 1, 1, .7))
	var gn: int = w.naar; c.draw_string(f, Vector2(270, 150), ("R" if gn < 0 else ("D%d" % maxi(gn, 1) if w.stand == 0 else ("N" if gn == 0 else str(gn)))), HORIZONTAL_ALIGNMENT_CENTER, 100, 42, wit); var kn := fmod(w.knip_t, .72) < .40
	for z in [-1, 1]:
		if (w.knip_e == z or w.geschrokken) and kn: var x: float = 320 + z * 38; c.draw_colored_polygon(PackedVector2Array([Vector2(x + z * 20, 60), Vector2(x, 44), Vector2(x, 76)]), Color(.2, .95, .35))
	if w.motor < .6: c.draw_string(f, Vector2(270, 200), "MOTOR", HORIZONTAL_ALIGNMENT_CENTER, 100, 20, Color(1, .65, .1))
	if w.hand: c.draw_string(f, Vector2(270, 228), "(P)", HORIZONTAL_ALIGNMENT_CENTER, 100, 22, Color(1, .15, .1))
	# middenscherm: tijd en radio
	c.draw_rect(Rect2(666, 0, 358, 256), Color(.035, .045, .06)); var uur: String = ["14:20", "17:05", "21:40"][g.tijd]; c.draw_string(f, Vector2(690, 62), uur, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, wit); c.draw_string(f, Vector2(880, 58), "7 °C", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, wit * Color(1, 1, 1, .8)); c.draw_rect(Rect2(690, 88, 310, 2), wit * Color(1, 1, 1, .25)); c.draw_string(f, Vector2(690, 130), "RADIO UIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, wit); c.draw_string(f, Vector2(690, 164), w.M.merk, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, wit * Color(1, 1, 1, .6)); for i in 4: c.draw_rect(Rect2(690 + i * 80, 196, 66, 40), Color(.09, .11, .14)); c.draw_rect(Rect2(710 + i * 80, 212, 26, 8), wit * Color(1, 1, 1, .5))
func spiegel(aan: bool) -> void:
	## de binnenspiegel laat de weg achter je zien. Kost een extra klein beeld en staat daarom alleen aan als je achter het stuur kijkt
	if not aan:
		if sp: sp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	if not sp:
		var M: Dictionary = w.M; var ab := _spiegelplek(); sp = SubViewport.new(); sp.size = Vector2i(384, 104); sp.positional_shadow_atlas_size = 0; sp.mesh_lod_threshold = 4.0; add_child(sp); spcam = Camera3D.new(); spcam.fov = 17; spcam.near = .3; spcam.far = 220; spcam.cull_mask = g.cam.cull_mask; var e: Environment = g.env.duplicate(); e.ssao_enabled = false; e.ssr_enabled = false; e.ssil_enabled = false; e.sdfgi_enabled = false; e.volumetric_fog_enabled = false; e.glow_enabled = false; spcam.environment = e; sp.add_child(spcam); spcam.current = true
		spm = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.218, .052); spm.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = sp.get_texture(); m.uv1_scale = Vector3(-1, 1, 1); m.uv1_offset = Vector3(1, 0, 0); m.albedo_color = Color(.88, .90, .90); spm.material_override = m; spm.position = ab + Vector3(0, 0, .0135); var naar: Vector3 = (M.oog - spm.position).normalized(); spm.rotation = Vector3(-asin(naar.y) * .4, atan2(naar.x, naar.z) * .25, 0); add_child(spm)
	t += 1.0; sp.render_target_update_mode = SubViewport.UPDATE_ONCE if int(t) % 2 == 0 else sp.render_target_update_mode; spcam.global_transform = w.lijf.global_transform * Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -.035), Vector3(0, w.M.dak - .22, w.M.L - .1))
static var _sp := {}
func _spiegelplek() -> Vector3:
	## het grijze spiegelhuis zit in het binnenwerk van het model: daar meten waar het hangt
	if not _sp.has(w.t):
		var V_: PackedVector3Array = load("res://assets/nl/deuk_%s.res" % load("res://scripts/nl_autodata.gd").NAAM[w.t]).surface_get_arrays(5)[0]; var mn := Vector3.ONE * 9; var mx := -mn
		for v in V_: if v.y > w.M.gord + .2 and absf(v.x) < .125 and v.z < .1 and v.z > w.M.kap: mn = mn.min(v); mx = mx.max(v)
		_sp[w.t] = Vector3(0, (mn.y + mx.y) * .5, mx.z) if mn.x < 5 else Vector3(0, w.M.dak - .1, w.M.kap + .5)
	return _sp[w.t]
func tik(dt: float, binnen: bool) -> void:
	visible = w.kort[0] < .62      # is de neus tot in het dashboard gedrukt, dan is dit er niet meer
	var gn: int = w.naar; var naar: Vector3 = Vector3(.10, 0, 0) if w.stand == 0 else Vector3([.22, .22, -.02, .22, -.02, .22, -.02][clampi(gn + 1, 0, 6)] * (1 if gn != 0 else 0), 0, [.24, 0, .16, .16, 0, 0, -.16][clampi(gn + 1, 0, 6)]); pook.rotation = pook.rotation.lerp(naar, 1.0 - exp(-dt * 16.0))
	if sv:
		t += dt * 0.0; klok.queue_redraw(); sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	if (binnen or sp) and DisplayServer.get_name() != "headless": spiegel(binnen)
