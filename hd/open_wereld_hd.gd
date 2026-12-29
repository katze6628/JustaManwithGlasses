extends "res://scripts/open_wereld.gd"
## De wereld met het mooiste beeld: nieuw licht, materialen, regen en vier kwaliteitsstanden. Dit start standaard.
## Alles wordt tijdens het starten ingesteld. De gewone wereld (scenes/open_wereld.tscn) blijft zoals hij is.
const STAND := ["LAAG", "MIDDEN", "HOOG", "ULTRA"]
const KR := 18; const KL := 19      # eigen lagen: gebouwen voor de hoogtekaart, en het omzetvlak
const GEMEEN := ["steen", "wit", "creme", "antraciet", "deur", "plaat", "beton", "betonlicht", "zink", "staal", "mast", "dorpel", "zwart", "rubber", "grijsplastic", "deksel", "schutting", "hout", "potdeksel", "golf", "dakleer", "tas", "rood", "blauw", "pan", "glas", "keper", "elleboog", "tegel", "asfalt", "fietspad", "parkeer", "aarde", "gras", "terras", "water", "bast", "halm", "riet", "haag", "beuk", "helder", "lamp"]
const LAK_ := ["nl_lak", "nl_deel", "nl_jas", "nl_broek", "huid", "haar", "haar_lok", "nl_zaak"]
static var hd_gemeld := false
# wat er per stand aan staat; de meting zet ze los aan en uit
var o := {"zicht": true, "probe": true, "ssao": true, "ssr": true, "ssil": false, "sdfgi": false, "mist3d": false, "msaa": 1, "smaa": true, "aniso": 4, "schaduw": 1, "occ": true, "ver": 1.0, "gras": 30.0, "regen": 4200, "schaal": 1.0}
var rommel: Node3D; var halmen: Node3D; var _vast := []; var hk: SubViewport; var hz: SubViewport; var hcam: Camera3D; var hplek := Vector2(1e6, 0); var hvuil := true; var hklok := 0.0; var probes: Array = []; var pi_ := 0; var pplek := Vector3(1e6, 0, 0); var pfase := 0.0; var wacht: Array = []; var zicht_k := 0.0; var spat: GPUParticles3D; var pm_r: ShaderMaterial; var pm_s: ShaderMaterial; var rm_: ShaderMaterial; var sm_: ShaderMaterial; var naam_van := {}; var occ := {}; var meting = null; var plaatje := false
func _enter_tree() -> void:
	super()
	if hd_gemeld: return
	hd_gemeld = true; var leeg := Image.create(1, 1, false, Image.FORMAT_RGBAH); leeg.fill(Color(1, 1, 1, 0)); _leeg = ImageTexture.create_from_image(leeg)
	RenderingServer.global_shader_parameter_add("hd_zicht", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _leeg); RenderingServer.global_shader_parameter_add("hd_vak", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 160, 0))
static var _leeg: ImageTexture
func _ready() -> void:
	Inst.lees(); var kw := int(OS.get_environment("KWAL")) if OS.has_environment("KWAL") else mini(Inst.D.kwal, 3); load("res://scripts/nl_haar.gd").lagen = 0 if DisplayServer.get_name() == "headless" else [0, 8, 14, 20][kw]
	_stoffen(); super(); _hoogtekaart(); _spiegels(); _regen_hd(); wereld.child_entered_tree.connect(_vak_erbij)
	for n in wereld.get_children(): _vak_erbij(n)
	halmen = load("res://hd/hd_gras.gd").new(); add_child(halmen); halmen.start(self)
	rommel = load("res://hd/hd_rommel.gd").new(); add_child(rommel); rommel.start(self); _verwerk(true)
	lucht.shader = load("res://hd/shaders/hd_lucht.gdshader"); _basis(); _kwaliteit(); _licht(1.0)
	if tour == "" and not OS.has_environment("KWAL"): Inst.beeld(self)
	# lens: heel lichte vignet en filmkorrel, zoals een echte camera
	var vl := CanvasLayer.new(); vl.layer = -1; add_child(vl); var vr := ColorRect.new(); vr.set_anchors_preset(Control.PRESET_FULL_RECT); vr.mouse_filter = Control.MOUSE_FILTER_IGNORE; var vm := ShaderMaterial.new(); vm.shader = Shader.new(); vm.shader.code = "shader_type canvas_item; float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); } void fragment(){ vec2 q=UV-.5; float v=smoothstep(.25,.95,dot(q,q)*2.); float g=h(floor(FRAGCOORD.xy)+fract(TIME)*91.)-.5; COLOR=vec4(vec3(g>0.?.7*(1.-v):0.),v*.22+abs(g)*.010); }"; vr.material = vm; vl.add_child(vr)
	for a in OS.get_cmdline_user_args(): if a == "--meting": _meet()
# ------------------------------------------------------------------ materialen: bestaande stoffen krijgen een nieuwe shader
func _code(p: String) -> String: return (load(p) as Shader).code
func _stoffen() -> void:
	for n in GEMEEN: Bw.mat(n)
	for i in 3: Bw.cache["boom:%d" % i] = load("res://hd/hd_boom.gd").maak(i)
	for q in ["gevel", "pan", "straat", "blad", "bast"]:
		var s: Shader = load("res://shaders/nl_%s.gdshader" % q); _vast.append(s); s.code = _code("res://hd/shaders/hd_%s.gdshader" % q)
	var v: Shader = load("res://shaders/nl_verf.gdshader"); _vast.append(v); v.code = _met_licht(v.code)
	# de meeste verfstoffen gebruiken geen kleur per object: die krijgen een versie zonder instance-variabele, dat scheelt plek in de buffer
	var v0 := Shader.new(); var regel := "instance uniform vec4 verf_i : instance_index(1) = vec4(1.);"; assert(v.code.contains(regel)); v0.code = v.code.replace(regel, "").replace("vi=verf_i;", "vi=vec4(1.);")
	for n in GEMEEN:
		var m = Bw.mat(n)
		if m is ShaderMaterial and m.shader == v and not n in ["deur", "plaat", "deksel", "golf"]: m.shader = v0
	var r: Shader = load("res://shaders/nl_ruit.gdshader"); _vast.append(r); r.code = r.code.replace("EMISSION=em*(1.-.6*fr)*.95;", "EMISSION=em*(1.-.6*fr)*mix(.95,.50,nl_avond);")
	var sch: Shader = load("res://scripts/nl_auto.gd").mat("schaduw").shader; sch.code = sch.code.replace("ALPHA=.72*", "ALPHA=.90*")
	for q in LAK_:
		var s: Shader = load("res://shaders/%s.gdshader" % q); _vast.append(s); s.code = _met_licht(s.code)
	Bw.mat("halm").set_shader_parameter("eind", 30.0); Bw.mat("riet").set_shader_parameter("eind", 80.0)
func _met_licht(c: String) -> String:
	## achteraan in fragment(): hoeveel hemel ziet dit punt
	if c.contains("hd_lib.gdshaderinc") or c.contains("hd_kern.gdshaderinc"): return c      # al gedaan: de wereld is voor de tweede keer geopend
	var i := c.rfind("}"); var inc := "#include \"res://shaders/nl_tex.gdshaderinc\""; var hd := "#include \"res://hd/shaders/hd_lib.gdshaderinc\""; var x := "\n\t{ vec3 w_=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz; vec3 n_=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz); float o_=hd_open(w_,n_); AO=AO*o_; AO_LIGHT_AFFECT=.35*(1.-nl_avond*.7); EMISSION+=hd_kaats(ALBEDO,o_)*(1.-METALLIC); }\n"
	if c.contains(inc): return c.substr(0, i).replace(inc, hd) + x + "}\n"
	var kop := c.find(";", c.find("render_mode")) if c.contains("render_mode") else c.find(";"); return c.substr(0, kop + 1) + ("\n" if c.contains("float nl_avond") else "\nglobal uniform float nl_avond;\n") + "#include \"res://hd/shaders/hd_kern.gdshaderinc\"\n" + c.substr(kop + 1, i - kop - 1) + x + "}\n"
# ------------------------------------------------------------------ hoogtekaart en open hemel
func _hoogtekaart() -> void:
	hk = SubViewport.new(); hk.size = Vector2i(640, 640); hk.use_hdr_2d = true; hk.positional_shadow_atlas_size = 0; hk.render_target_update_mode = SubViewport.UPDATE_DISABLED; hk.msaa_3d = Viewport.MSAA_DISABLED; add_child(hk)
	hcam = Camera3D.new(); hcam.projection = Camera3D.PROJECTION_ORTHOGONAL; hcam.size = 160; hcam.near = 1; hcam.far = 80; hcam.rotation.x = -PI / 2; hcam.cull_mask = (1 << KR) | (1 << KL); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; hcam.environment = e; hk.add_child(hcam); hcam.current = true
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); q.mesh = qm; var m := ShaderMaterial.new(); m.shader = load("res://hd/shaders/hd_hoogte.gdshader"); m.render_priority = 100; q.material_override = m; q.layers = 1 << KL; q.extra_cull_margin = 16000; q.position.z = -5; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hcam.add_child(q)
	hz = SubViewport.new(); hz.size = Vector2i(640, 640); hz.use_hdr_2d = true; hz.disable_3d = true; hz.transparent_bg = true; hz.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(hz); var c := ColorRect.new(); c.size = Vector2(640, 640); var cm := ShaderMaterial.new(); cm.shader = load("res://hd/shaders/hd_zicht.gdshader"); cm.set_shader_parameter("hoog", hk.get_texture()); c.material = cm; hz.add_child(c)
	cam.cull_mask &= ~((1 << KL) | (1 << KR)); RenderingServer.global_shader_parameter_set("hd_zicht", hz.get_texture())
func _kaart(dt: float) -> void:
	hklok += dt; var p := Vector2(cam.global_position.x, cam.global_position.z)
	if stap_ > 0:
		stap_ -= 1
		if stap_ == 0: hz.render_target_update_mode = SubViewport.UPDATE_ONCE; RenderingServer.global_shader_parameter_set("hd_vak", Vector4(hplek.x, hplek.y, 160, _kracht()))      # kaart en middelpunt in hetzelfde beeld wisselen
		return
	if p.distance_to(hplek) > 24 or (hvuil and hklok > .6 and wereld.rij.is_empty() and wacht.is_empty()):
		hplek = (p / 8).round() * 8; hvuil = false; hklok = 0; hcam.global_position = Vector3(hplek.x, 60, hplek.y); hk.render_target_update_mode = SubViewport.UPDATE_ONCE; stap_ = 2
var stap_ := 0
func _kracht() -> float: return 0.0 if not o.zicht else (.6 if o.sdfgi else 1.0)      # met SDFGI erbij niet dubbel verdonkeren
# ------------------------------------------------------------------ nieuwe stukken wereld: laag, zichtafstand en verberg-blokken
func _vak_erbij(n: Node) -> void:
	if not n is Node3D or n is MeshInstance3D: return
	if not n.child_entered_tree.is_connected(_erbij): n.child_entered_tree.connect(_erbij)
	for c in n.get_children(): _erbij(c)
func _erbij(n: Node) -> void: if n is GeometryInstance3D: wacht.append(n)
func _verwerk(alles := false) -> void:
	if wacht.is_empty(): return
	if naam_van.is_empty() or naam_van.size() != Bw.cache.size():
		for k in Bw.cache: naam_van[Bw.cache[k]] = k
	var t0 := Time.get_ticks_usec(); var nu := wacht; wacht = []; var i_ := 0; var mag := Haper.rest(.3)
	for n in nu:
		i_ += 1
		if not alles and i_ % 8 == 0 and Time.get_ticks_usec() - t0 > mag: wacht = nu.slice(i_ - 1); break
		if not is_instance_valid(n) or not n.is_inside_tree(): continue
		if n is MultiMeshInstance3D: n.set_meta("soort", "gras" if n.visibility_range_end == 34.0 else ("riet" if n.visibility_range_end == 90.0 else "")); n.visibility_range_end_margin = 0.0; _afstand(n); continue
		if n is MeshInstance3D:
			var s: String = naam_van.get(n.mesh, "")
			if halmen and n.mesh is ArrayMesh and not s.begins_with("boom") and not s.begins_with("huis"): halmen.grond(n)
			if s.begins_with("boom") and rommel: rommel.boom(n)
			if s != "" and not s.begins_with("boom"):
				var b: AABB = n.mesh.get_aabb()
				if b.end.y > .7 and maxf(b.size.x, b.size.z) > .5: n.layers |= 1 << KR; hvuil = true
			elif n.visibility_range_begin == 26.0: n.layers |= 1 << KR; hvuil = true; n.tree_exiting.connect(func(): hvuil = true)      # geparkeerde auto: donker eronder
			if s.begins_with("huis"): _verberg(n, s)
			if n.name == "uitbuiter": n.layers |= 1 << KR; hvuil = true      # dak boven de zaal: binnen valt geen hemellicht
			n.set_meta("ver0", Vector2(n.visibility_range_begin, n.visibility_range_end)); _afstand(n)
		n.add_to_group("hd_ver")
	Haper.gebruikt(Time.get_ticks_usec() - t0)
func _afstand(n: GeometryInstance3D) -> void:
	if n is MultiMeshInstance3D:
		n.add_to_group("hd_ver")
		match n.get_meta("soort", ""):
			"gras": n.visibility_range_end = o.gras + 11.0; n.visible = kwal == 0      # vanaf Midden groeit er echt gras
			"riet": n.visibility_range_end = 91.0
		return
	var v: Vector2 = n.get_meta("ver0", Vector2.ZERO)
	if v.y > 0 and v.y < 200: n.visibility_range_end = v.y * o.ver
	if v.x > 0: n.visibility_range_begin = v.x * o.ver
func _verberg(n: MeshInstance3D, s: String) -> void:
	var a := s.get_slice(":", 0)
	if not occ.has(a):
		var m: Array = {"huis70": [5.4, 8.8, 5.3], "huis30": [5.9, 8.6, 5.0], "huisnieuw": [5.7, 10.0, 5.6]}.get(a, []); occ[a] = null
		if m.size() > 0: var b := BoxOccluder3D.new(); b.size = Vector3(m[0], m[2], m[1] - 1.0); occ[a] = [b, Vector3(m[0] * .5, m[2] * .5, -m[1] * .5)]
	if occ[a] == null: return
	var x := OccluderInstance3D.new(); x.occluder = occ[a][0]; x.position = occ[a][1]; n.add_child(x)
# ------------------------------------------------------------------ spiegeling van de omgeving: twee die elkaar aflossen, zodat je geen sprong ziet
func _spiegels() -> void:
	for i in 2:
		var p := ReflectionProbe.new(); p.size = Vector3(170, 60, 170); p.max_distance = 110; p.update_mode = ReflectionProbe.UPDATE_ONCE; p.ambient_mode = ReflectionProbe.AMBIENT_DISABLED; p.enable_shadows = false; p.intensity = 0.0; p.blend_distance = 20; p.mesh_lod_threshold = 4.0; p.cull_mask = 1; p.visible = false; add_child(p); probes.append(p)
func _spiegel(dt: float) -> void:
	if not o.probe: return
	var c: Vector3 = jebbe.position if not verkeer.rijdt else cam.global_position
	if pfase <= 0 and c.distance_to(pplek) > (14.0 if not verkeer.rijdt else 70.0) and wereld.rij.is_empty():
		pi_ = 1 - pi_; pplek = c; pfase = 1.6 if not plaatje else .75; var q: ReflectionProbe = probes[pi_]; q.global_position = Vector3(c.x, 2.4, c.z); q.intensity = 0.001; q.visible = true
	elif pfase > 0:
		pfase -= dt
		if pfase < .9 and not (plaatje and pfase > .3): var k := clampf(1 - pfase / .9, 0, 1); probes[pi_].intensity = k; probes[1 - pi_].intensity = 1 - k
		if pfase <= 0: probes[pi_].intensity = 1.0; probes[1 - pi_].intensity = 0; probes[1 - pi_].visible = false
# ------------------------------------------------------------------ regen
func _regen_hd() -> void:
	pm_r = ShaderMaterial.new(); pm_r.shader = load("res://hd/shaders/hd_regen_p.gdshader"); rm_ = ShaderMaterial.new(); rm_.shader = load("res://hd/shaders/hd_regen.gdshader"); regen.process_material = pm_r; regen.lifetime = 1.15; regen.preprocess = 1.2; regen.fixed_fps = 0; regen.interpolate = false; regen.fract_delta = true;      # op een vast tempo van 30 schoven druppels tussen twee standen heen en weer: dat waren de glitchende streepjes
	regen.material_override = rm_; regen.visibility_aabb = AABB(Vector3(-16, -14, -16), Vector3(32, 28, 32)); var q := QuadMesh.new(); q.size = Vector2.ONE; regen.draw_pass_1 = q
	pm_s = pm_r.duplicate(); pm_s.set_shader_parameter("spetter", 1); sm_ = ShaderMaterial.new(); sm_.shader = load("res://hd/shaders/hd_spetter.gdshader"); spat = GPUParticles3D.new(); spat.emitting = false; spat.process_material = pm_s; spat.material_override = sm_; spat.draw_pass_1 = q; spat.lifetime = .28; spat.fixed_fps = 0; spat.interpolate = false; spat.visibility_aabb = AABB(Vector3(-14, -14, -14), Vector3(28, 28, 28)); spat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(spat)
# ------------------------------------------------------------------ sfeer
func _basis() -> void:
	RenderingServer.sub_surface_scattering_set_quality(RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_HIGH if kwal > 1 else RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM); RenderingServer.sub_surface_scattering_set_scale(.055, .012)
	env.tonemap_agx_contrast = 1.32; env.adjustment_contrast = 1.0; env.fog_aerial_perspective = .85; env.fog_height = 3.0; env.fog_height_density = .012; env.fog_sky_affect = .12; env.glow_intensity = .5; env.glow_hdr_threshold = 1.15; env.glow_bloom = .02; env.ssr_fade_in = .12; env.ssr_fade_out = 1.5; env.ssr_depth_tolerance = .35
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0, .22, .55, .85, 1]); g.colors = PackedColorArray([Color(.004, .008, .014), Color(.207, .220, .230), Color(.552, .550, .542), Color(.862, .850, .832), Color(1, .992, .978)]); var t := GradientTexture1D.new(); t.gradient = g; t.width = 256; env.adjustment_color_correction = t      # schaduw iets koeler, licht iets warmer
	zon.directional_shadow_max_distance = 85; zon.shadow_blur = 1.6; zon.light_angular_distance = 2.5; zon.shadow_normal_bias = 1.2; RenderingServer.screen_space_roughness_limiter_set_active(true, .25, .18)
var oog := 1.0
const STANDEN := [{"zicht": true, "probe": false, "ssao": false, "ssr": false, "ssil": false, "sdfgi": false, "mist3d": false, "msaa": 0, "smaa": true, "aniso": 2, "schaduw": 0, "occ": true, "ver": .8, "gras": 20.0, "regen": 2000, "schaal": .77}, {"zicht": true, "probe": true, "ssao": true, "ssr": true, "ssil": false, "sdfgi": false, "mist3d": false, "msaa": 1, "smaa": true, "aniso": 4, "schaduw": 1, "occ": true, "ver": 1.0, "gras": 30.0, "regen": 4200, "schaal": 1.0}, {"zicht": true, "probe": true, "ssao": true, "ssr": true, "ssil": true, "sdfgi": false, "mist3d": true, "msaa": 2, "smaa": true, "aniso": 4, "schaduw": 2, "occ": true, "ver": 1.6, "gras": 45.0, "regen": 7000, "schaal": 1.0}, {"zicht": true, "probe": true, "ssao": true, "ssr": true, "ssil": true, "sdfgi": false, "mist3d": true, "msaa": 2, "smaa": true, "aniso": 4, "schaduw": 3, "occ": true, "ver": 2.0, "gras": 60.0, "regen": 8000, "schaal": 1.0}]
func _kwaliteit() -> void:
	if not hk: return
	kwal = clampi(kwal, 0, 3); var k := kwal
	o = STANDEN[k].duplicate(); toepassen()
func toepassen() -> void:
	if halmen: halmen.straal = [0.0, 16.0, 26.0, 38.0][kwal]; halmen.dicht = [.0, .55, 1.0, 1.5][kwal]; halmen.opnieuw()
	if rommel: rommel.r_ = [1, 2, 3, 4][kwal]; rommel.dichtheid = [.0, .6, 1.0, 1.35][kwal]; rommel.leeg()
	lucht.set_shader_parameter("fijnheid", [2, 3, 4, 5][kwal])
	## alle keuzes uit o doorvoeren; geldt alleen voor dit venster
	var v := get_viewport(); var s: int = o.schaduw; v.msaa_3d = o.msaa; v.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if o.smaa else Viewport.SCREEN_SPACE_AA_DISABLED; v.anisotropic_filtering_level = o.aniso; v.use_occlusion_culling = o.occ; v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if o.schaal < 1 else Viewport.SCALING_3D_MODE_BILINEAR; v.scaling_3d_scale = o.schaal; v.fsr_sharpness = 1.0; v.mesh_lod_threshold = [2.0, 1.2, 1.0, .5][s]; v.positional_shadow_atlas_size = [2048, 4096, 4096, 8192][s]
	env.ssao_enabled = o.ssao; env.ssao_radius = .9; env.ssao_intensity = 2.4; env.ssao_power = 1.4; env.ssao_light_affect = .12; env.ssao_ao_channel_affect = .5; env.ssr_enabled = o.ssr; env.ssr_max_steps = [32, 48, 96, 192][kwal]; env.ssil_enabled = o.ssil; env.ssil_radius = 4.0; env.ssil_intensity = .8; env.sdfgi_enabled = o.sdfgi; env.volumetric_fog_enabled = o.mist3d
	RenderingServer.environment_set_ssao_quality([RenderingServer.ENV_SSAO_QUALITY_LOW, RenderingServer.ENV_SSAO_QUALITY_LOW, RenderingServer.ENV_SSAO_QUALITY_MEDIUM, RenderingServer.ENV_SSAO_QUALITY_HIGH][kwal], kwal < 3, .5, 2, 50, 200); RenderingServer.directional_shadow_atlas_set_size([2048, 3072, 4096, 8192][s], true); RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][s]); RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW); RenderingServer.gi_set_use_half_resolution(kwal < 3); RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_MEDIUM if kwal < 3 else RenderingServer.ENV_SSIL_QUALITY_HIGH, kwal < 3, .5, 3, 50, 200); RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_32); env.sdfgi_energy = 1.0; env.sdfgi_bounce_feedback = .5
	zon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if s == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; regen.amount = o.regen; spat.amount = int(o.regen * .22)
	for i in 2: probes[i].visible = o.probe and probes[i].intensity > 0
	if o.probe: pplek = Vector3(1e6, 0, 0); pfase = 0
	RenderingServer.global_shader_parameter_set("hd_vak", Vector4(hplek.x, hplek.y, 160, _kracht() if hplek.x < 1e5 else 0.0)); Bw.mat("halm").set_shader_parameter("eind", o.gras)
	for n in get_tree().get_nodes_in_group("hd_ver"): _afstand(n)
	if_verkeer(); wereld.ver = [0, 0, 1, 2][kwal]
func _licht(dt: float) -> void:
	super(dt)
	if not hk: return
	var a := tw.x; var b := tw.y; var c := tw.z; var vrij: float = dag.vrij(); var y: float = dag.hoogte(); var laag := 1.0 - smoothstep(.0, .42, y); env.adjustment_contrast = 1.16 - .10 * c - .05 * vrij; env.adjustment_saturation = 1.05 + .05 * vrij; env.tonemap_exposure = belicht(1.62 if o.sdfgi else 1.42, 1.75, 2.4); env.ambient_light_energy = 1.0 * a + 1.05 * b + .20 * c
	# recht tegen de zon in knijp je je ogen dicht, en achter een voorruit nog wat meer
	var tegen: float = smoothstep(.35, .95, (-cam.global_basis.z).dot(dag.richting())) * vrij; var rijdt_: float = 1.0 if verkeer.rijdt else 0.0; oog = lerpf(oog, 1.0 - tegen * (.26 + .16 * rijdt_) - .10 * rijdt_ * vrij, 1.0 - exp(-dt * 2.2)); env.tonemap_exposure *= oog; env.glow_intensity = .5 * lerpf(1.0, .45, tegen)
	var z: Color = dag.kleur(); var helder: float = 1.0 - smoothstep(.45, .95, dag.wolk); var ver_ := Color(.60, .635, .675).lerp(Color(.50, .60, .72).lerp(Color(z.r * .95, z.g * .86, z.b * .9 + .10), laag * .75), helder)      # de verte krijgt de kleur van de lucht
	env.fog_light_color = ver_ * a + Color(.20, .22, .27).lerp(Color(.42, .26, .20), helder * .7) * b + Color(.035, .031, .034) * c; env.fog_sun_scatter = .16 * vrij; var nevel: float = smoothstep(9.8, 7.2, dag.uur) * smoothstep(4.0, 6.5, dag.uur) * (1.0 - nat)      # ochtendnevel boven de sloten
	env.fog_density = (.0016 + .0016 * nat + .0012 * laag * helder) * a + .0034 * b + .0044 * c + .004 * nevel; env.fog_height_density = .012 + .10 * nevel; env.volumetric_fog_density = (.002 * a + .008 * b + .013 * c) * (.4 + nat) + (.0035 * laag + .012 * nevel) * (a + b); env.volumetric_fog_albedo = Color(.86, .87, .88); env.volumetric_fog_anisotropy = .62; env.volumetric_fog_length = 90
	zon.light_energy *= 1.0 if vrij > .02 else .9; if verkeer.rijdt: zon.light_specular *= .55
	for m in [rm_, sm_]: m.set_shader_parameter("schemer", clampf(b + c, 0, 1))
	var g: float = wereld.hoogte(cam.global_position); pm_r.set_shader_parameter("grond", g); pm_s.set_shader_parameter("grond", g)
var opwarm: Array = []; var opgewarmd := false; var warm_n: Array = []
var warm_laag: CanvasLayer; var warm_t := 0.0; var warm_tot := 1; var warm_l: Label
func _warm() -> void:
	## elke shader een keer heel klein voor de camera zetten, achter een laadscherm. Anders maakt de videokaart hem pas klaar als je hem nodig hebt, en dan hapert het
	if not opgewarmd:
		opgewarmd = true
		if DisplayServer.get_name() == "headless" and not OS.has_environment("WARM"): return
		for map in ["res://shaders/", "res://hd/shaders/"]: for f in ResourceLoader.list_directory(map): if f.ends_with(".gdshader"): var s = load(map + f); if s is Shader and s.get_mode() == Shader.MODE_SPATIAL: var m := ShaderMaterial.new(); m.shader = s; opwarm.append(m)
		for k in Bw._m: if Bw._m[k] is Material: opwarm.append(Bw._m[k])
		warm_tot = maxi(1, opwarm.size())
		if not OS.has_environment("KWAL"):
			var O := preload("res://scripts/nl_menudelen.gd"); warm_laag = CanvasLayer.new(); warm_laag.layer = 110; add_child(warm_laag); var z := ColorRect.new(); z.color = Color(.035, .037, .042); z.set_anchors_preset(Control.PRESET_FULL_RECT); warm_laag.add_child(z)
			warm_l = O.tekst(warm_laag, "", 18, O.ZACHT); warm_l.set_anchors_and_offsets_preset(Control.PRESET_CENTER); warm_l.grow_horizontal = Control.GROW_DIRECTION_BOTH; warm_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if opwarm.size():
		for i in 4:
			if opwarm.is_empty(): break
			var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3.ONE * .002; x.mesh = b; x.material_override = opwarm.pop_back(); x.position = Vector3(randf_range(-.02, .02), randf_range(-.02, .02), -.35); cam.add_child(x); warm_n.append([x, 4])
	for q in warm_n.duplicate():
		q[1] -= 1
		if q[1] <= 0: q[0].queue_free(); warm_n.erase(q)
	if warm_laag:
		var k := 1.0 - float(opwarm.size() + warm_n.size()) / warm_tot; warm_l.text = "De straat wordt klaargezet ...  %d%%%s" % [clampi(int(k * 100.0), 0, 99), "\nDe eerste keer na een nieuwe versie duurt dit wat langer." if warm_t > 4.0 else ""]
		if opwarm.is_empty() and warm_n.is_empty(): warm_laag.queue_free(); warm_laag = null
func _process(d: float) -> void:
	if not opgewarmd or opwarm.size() or warm_n.size() or warm_laag: warm_t += d; _warm()
	Haper.begin(d); _verwerk(); Haper.merk("materiaal"); super(d); if halmen: halmen.tik(jebbe.position if not verkeer.rijdt else cam.global_position)
	Haper.merk("gras")
	if rommel: rommel.tik(jebbe.position if not verkeer.rijdt else cam.global_position)
	Haper.merk("rommel"); if meting: meting.tik(d)
	_kaart(minf(d, .05)); Haper.merk("hoogtekaart"); _spiegel(minf(d, .05)); Haper.merk("spiegel"); regen.position = cam.global_position + Vector3(0, 5.0, 0) - cam.global_basis.z * Vector3(4, 0, 4); spat.global_position = cam.global_position - cam.global_basis.z * Vector3(5, 0, 5); spat.emitting = nat > .3 and not gepauzeerd
func na_foto(p: Vector3) -> void:
	## voor vaste beelden: alles in een keer klaarzetten
	plaatje = true; _verwerk(true)
	if rommel:
		rommel.tik(p); halmen.tik(p, 999)
		while rommel.rij.size(): rommel._vul(rommel.rij.pop_front())
	hvuil = true; hklok = 9; pplek = Vector3(1e6, 0, 0); pfase = 0; hplek = Vector2(1e6, 0)
func _uitleg() -> void:
	super(); pass
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and not net.paneel.visible:
		if e.physical_keycode == KEY_F4: _meet(); return
	super(e)
func _meet() -> void:
	if meting: meting.stop(); return
	meting = load("res://hd/hd_meting.gd").new(); meting.start(self)
