extends Node
## Kijkt een keer bij het starten of een beschadigde auto op deze videokaart echt in beeld komt, en kiest zo nodig een andere tekenmethode (zie nl_botsen.gd, modus).
const Botsen := preload("res://scripts/nl_botsen.gd"); const Zacht := preload("res://scripts/nl_zacht.gd")
var sv: SubViewport; var mi: MeshInstance3D; var stap := 0; var t := 0; var tel := []; var klaar := Callable(); var gemeld := ""
func _ready() -> void:
	if DisplayServer.get_name() == "headless": klaar.call_deferred(0); queue_free.call_deferred(); return
	sv = SubViewport.new(); sv.size = Vector2i(96, 96); sv.own_world_3d = true; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sv); var c := Camera3D.new(); c.position = Vector3(3.6, 2.2, -4.6); c.fov = 50; sv.add_child(c); c.look_at(Vector3(0, .7, 0)); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(1, 0, 1); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ssao_enabled = true; c.environment = e
	mi = MeshInstance3D.new(); sv.add_child(mi); _zet(-1)
func _zet(m: int) -> void:
	## -1 = gave auto als maat, 0 en 1 = beschadigd volgens die methode
	t = 0; mi.mesh = Botsen._fijn(0); var lak := ShaderMaterial.new(); lak.shader = load("res://shaders/nl_lak.gdshader") if m < 0 else Botsen._lak2(m)
	if m >= 0:
		var S := Zacht.stof(0); var rk := PackedVector3Array(); rk.resize(135)
		for i in 135: rk[i] = Vector3(sin(i * 1.7) * .03, 0, .12 if i < 30 else 0.0)
		lak.set_shader_parameter("rl", S.rl); lak.set_shader_parameter("rz", S.rz); lak.set_shader_parameter("rw", S.W); lak.set_shader_parameter("rk", rk)
	mi.set_instance_shader_parameter("lak", Vector4(.1, .5, .1, 0))
	for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, lak if i == 0 else Botsen._onzichtbaar())
func _process(_d: float) -> void:
	if not sv: return
	t += 1
	if t < 5: return
	var im := sv.get_texture().get_image(); var n := 0
	for y in 96: for x in 96: var k := im.get_pixel(x, y); if not (k.r > .8 and k.b > .8 and k.g < .3): n += 1
	tel.append(n); stap += 1
	if stap == 1: _zet(0)
	elif stap == 2: _zet(1)
	else:
		var goed := func(i: int) -> bool: return tel[i] > tel[0] * .85
		var m := 0 if goed.call(1) else (1 if goed.call(2) else 2); gemeld = "%s: gave auto %d beeldpunten, beschadigd %d (methode 0) en %d (methode 1). Gekozen: methode %d" % [RenderingServer.get_video_adapter_name(), tel[0], tel[1], tel[2], m]; print("schadetest  ", gemeld)
		var f := FileAccess.open("res://schadetest.txt", FileAccess.WRITE); if f: f.store_line(gemeld); f.close()
		sv.queue_free(); sv = null; if klaar.is_valid(): klaar.call(m)
		queue_free()
