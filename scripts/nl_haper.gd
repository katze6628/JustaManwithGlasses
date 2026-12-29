extends Node
## Schrijft op waarom het spel hapert: user://haper.txt. Altijd aan, kost bijna niets.
## Elk onderdeel zet een merk; duurt een beeld te lang, dan staat er wat er toen bezig was.
const PAD := "user://haper.txt"
static var t0 := 0; static var deel := {}
static func merk(n: String) -> void: var u := Time.get_ticks_usec(); deel[n] = deel.get(n, 0) + u - t0; t0 = u
static var pot := 2000; static var op := 0; static var beeld := .0166
static func begin(dt := .0166) -> void:
	## alle inlaadklussen samen krijgen een achtste van een beeld: 1 ms bij 120 beelden, 2 ms bij 60
	t0 = Time.get_ticks_usec(); deel.clear(); beeld = lerpf(beeld, dt, .05); pot = clampi(int(beeld * 125000.0), 900, 4000); op = 0
static func rest(deel_ := 1.0) -> int: return int(pot * deel_) - op      # wat er van het potje over is
static func gebruikt(us: int) -> void: op += us
var g; var bestand: FileAccess; var vorig := 0; var ms := PackedFloat32Array(); var gpu := PackedFloat32Array(); var rcpu := PackedFloat32Array(); var klok := 0.0; var regels := 0; var vp: RID; var pijp := [0, 0, 0, 0, 0]; var oud := {}; var beelden := 0; var midden := 8.0; var hapers := 0
const PIJP := [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]
func start(m) -> void:
	g = m; process_priority = 1000; vp = g.get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	if DisplayServer.get_name() == "headless": return
	bestand = FileAccess.open(PAD, FileAccess.WRITE); if bestand == null: return
	var s := DisplayServer.window_get_current_screen(); bestand.store_line("De Man met de Bril %s   %s" % [ProjectSettings.get_setting("application/config/version"), Time.get_datetime_string_from_system()]); bestand.store_line("%s, %s, scherm %s op %.0f Hz, vsync %d, grens %d, kwaliteit %d" % [RenderingServer.get_video_adapter_name(), OS.get_name(), DisplayServer.screen_get_size(s), DisplayServer.screen_get_refresh_rate(s), DisplayServer.window_get_vsync_mode(), Engine.max_fps, g.kwal]); bestand.flush()
func _process(_d: float) -> void:
	var nu := Time.get_ticks_usec(); var duur := (nu - vorig) / 1000.0; vorig = nu; beelden += 1
	if beelden < 3: return
	var gt := RenderingServer.viewport_get_measured_render_time_gpu(vp); var rt := RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(); ms.append(duur); gpu.append(gt); rcpu.append(rt); klok += duur / 1000.0
	var nieuw := [0, 0, 0, 0, 0]; var n := 0
	for i in 5: var x := int(Performance.get_monitor(PIJP[i])); nieuw[i] = x - pijp[i]; pijp[i] = x; n += nieuw[i]
	if bestand and duur > maxf(midden * 1.8, 14.0) and regels < 4000:
		hapers += 1; regels += 1; var l := oud.keys(); l.sort_custom(func(a, b): return oud[a] > oud[b]); var w := ""      # de tijd zit in het vorige beeld
		for k in l.slice(0, 4): if oud[k] > 300: w += "  %s %.1f" % [k, oud[k] / 1000.0]
		bestand.store_line("%7.1fs HAPER %.1f ms | beeldkaart %.1f  klaarzetten %.1f  script %.1f |%s%s | plek %d,%d" % [nu / 1e6, duur, gt, rt, oud.values().reduce(func(a, b): return a + b, 0) / 1000.0, w, "" if n == 0 else "  | nieuwe shaders %s" % [nieuw], g.jebbe.position.x, g.jebbe.position.z]); bestand.flush()
	oud = deel.duplicate()
	if klok >= 10.0:
		klok = 0.0; var a := ms.duplicate(); a.sort(); midden = a[a.size() / 2]; var b := gpu.duplicate(); b.sort(); var c := rcpu.duplicate(); c.sort()
		if bestand and regels < 4000: regels += 1; bestand.store_line("%7.1fs %d beelden/s  midden %.1f  99%% %.1f  ergste %.1f ms | beeldkaart %.1f / %.1f  klaarzetten %.1f / %.1f | %d hapers | kwal %d uur %.1f nat %.1f  tekenopdrachten %d  driehoeken %.1f mln  geheugen kaart %d MB" % [nu / 1e6, a.size() / 10, midden, a[int(a.size() * .99)], a[-1], b[b.size() / 2], b[-1], c[c.size() / 2], c[-1], hapers, g.kwal, g.dag.uur, g.nat, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576]); bestand.flush()
		ms.clear(); gpu.clear(); rcpu.clear(); hapers = 0
