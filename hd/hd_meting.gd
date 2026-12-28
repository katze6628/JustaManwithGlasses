extends RefCounted
## Meet per plek en per instelling wat de videokaart echt kwijt is. Uitkomst op het scherm, in de terminal en in meting_*.txt in de spelmap.
const PLEK := [["woonstraat", Vector3(-3.4, 1.6, 33), Vector3(-1, 1.7, 0)], ["hoofdweg", Vector3(52, 1.8, -16), Vector3(76, 5, 6)], ["rotonde", Vector3(50, 2.6, 44), Vector3(62, 0, 62)]]
var WARM := 45; var TEL := 50
var g; var oud := false; var rij: Array = []; var uit := {}; var i := -1; var f := 0; var som := Vector3.ZERO; var tijd0 := 0; var bewaar := {}; var klaar := false; var vs := 0; var toen := []; var telkaart := 0.0
func start(w, oude := false) -> void:
	g = w; oud = oude; vs = DisplayServer.window_get_vsync_mode(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); toen = [g.jebbe.position, g.tijd, g.kwal]; g.gepauzeerd = true; RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(), true)
	for p in PLEK.size():
		if oud: for k in 4: rij.append([p, "oud: " + ["laag", "midden", "hoog", "ultra"][k], k, {}])
		else:
			for k in 4: rij.append([p, g.STAND[k], k, {}])
			for q in [["zonder hemelkaart", {"zicht": false}], ["zonder spiegelbeelden", {"probe": false}], ["zonder SSAO", {"ssao": false}], ["zonder SSR", {"ssr": false}], ["zonder SSIL", {"ssil": false}], ["zonder 3D-mist", {"mist3d": false}], ["zonder MSAA", {"msaa": 0}], ["filter 4x i.p.v. 16x", {"aniso": 2}], ["schaduw laag", {"schaduw": 0}], ["zichtafstand x1", {"ver": 1.0, "gras": 30.0}], ["zonder verbergen", {"occ": false}], ["met SDFGI erbij", {"sdfgi": true}]]: rij.append([p, "HOOG " + q[0], 2, q[1]])
	_volgende()
func _volgende() -> void:
	i += 1; f = 0; som = Vector3.ZERO
	if i >= rij.size(): stop(); return
	var r: Array = rij[i]; var p: Array = PLEK[r[0]]
	if i == 0 or rij[i - 1][0] != r[0]: g.jebbe.plaats(Vector3(p[1].x, 0, p[1].z), 0); g.wereld.tik(p[1], true); g.jebbe.visible = false
	g.kwal = r[2]; g._kwaliteit()
	if r[3].size() > 0: g.o.merge(r[3], true); g.toepassen()
func tik(_d: float) -> void:
	if klaar: return
	var p: Array = PLEK[rij[i][0]]; g.wereld.tik(p[1], true); g.houder.position.y = 0; g.cam.global_position = p[1]; g.cam.look_at(p[2]); g.tekst.visible = true; g.tekst.modulate.a = 1; g.tekst.text = "METING %d van %d   (%s, %s)   F4 stopt" % [i + 1, rij.size(), p[0], rij[i][1]]
	f += 1; var warm := WARM + (90 if i == 0 or rij[i - 1][0] != rij[i][0] else 0)
	if f == warm: tijd0 = Time.get_ticks_usec()
	if f > warm:
		var v: RID = g.get_viewport().get_viewport_rid(); som += Vector3(RenderingServer.viewport_get_measured_render_time_gpu(v), RenderingServer.viewport_get_measured_render_time_cpu(v) + RenderingServer.get_frame_setup_time_cpu(), 0)
	if f == warm + TEL:
		uit[[rij[i][0], rij[i][1]]] = [som.x / TEL, som.y / TEL, (Time.get_ticks_usec() - tijd0) / 1000.0 / TEL, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6]; _volgende()
func stop() -> void:
	klaar = true; g.meting = null; DisplayServer.window_set_vsync_mode(vs); g.gepauzeerd = false; g.jebbe.visible = true; g.jebbe.plaats(toen[0], 0); g.kwal = toen[2]; g._kwaliteit(); RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(), false)
	var s := "%s   %s   %s\n" % [RenderingServer.get_video_adapter_name(), str(g.get_viewport().size), "OUDE SCENE" if oud else "HD-SCENE"]
	for p in PLEK.size():
		s += "\n%s\n%-32s %8s %8s %8s %8s %8s\n" % [PLEK[p][0], "", "GPU ms", "CPU ms", "beeld ms", "objecten", "mln dr."]
		for r in rij:
			if r[0] == p and uit.has([p, r[1]]):
				var a: Array = uit[[p, r[1]]]; var w := ""
				if r[3].size() > 0 and uit.has([p, "HOOG"]): w = "   %+.2f ms" % (a[0] - uit[[p, "HOOG"]][0])
				s += "%-32s %8.2f %8.2f %8.2f %8d %8.2f%s\n" % [r[1], a[0], a[1], a[2], a[3], a[4], w]
	print(s); var naam := "meting_oud.txt" if oud else "meting_hd.txt"
	for m in ["res://", "user://"]:
		var h := FileAccess.open(m + naam, FileAccess.WRITE)
		if h: h.store_string(s); h.close(); s += "\nOpgeslagen: " + ProjectSettings.globalize_path(m + naam); break
	var ft := SystemFont.new(); ft.font_names = PackedStringArray(["monospace"]); var regels := s.split("\n"); g.tekst.add_theme_font_override("font", ft); g.tekst.add_theme_font_size_override("font_size", 13); g.tekst.text = "\n".join(regels.slice(0, 20)) + "\n…\nHele tabel: " + naam + " in de spelmap"; g.tekst_t = 25.0
