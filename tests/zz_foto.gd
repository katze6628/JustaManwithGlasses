extends SceneTree
## UUR WEER POS KIJK NAAM  (gl_compatibility, voor als de Vulkan-studio stuk is)
var g; var f := 0; var c: Camera3D
func v(n: String, d: Vector3) -> Vector3:
	var s := OS.get_environment(n)
	if s == "": return d
	var a := s.split(","); return Vector3(float(a[0]), float(a[1]), float(a[2]))
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "hd/open_wereld_hd.tscn")).instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var p := v("POS", Vector3(-3.5, 1.7, 36)); var k := v("KIJK", Vector3(-3.5, 1.2, 20))
	if f == 3:
		c = Camera3D.new(); root.add_child(c); c.fov = 60; c.far = 1500; g.dag.loopt = false; g.dag.uur = float(OS.get_environment("UUR")) if OS.has_environment("UUR") else 13.0; g.dag.weer = int(OS.get_environment("WEER")); g.dag.meteen(); g.tekst.visible = false
		g.jebbe.plaats(Vector3(p.x, 0, p.z) + (Vector3(k.x - p.x, 0, k.z - p.z)).normalized() * 3.0, atan2(-(k.x - p.x), -(k.z - p.z))); g.vorig_p = Vector3.INF; g.wereld.tik(p, true)
		if OS.has_environment("CODE"): var s := GDScript.new(); s.source_code = "extends RefCounted\nfunc doe(g, t):\n\t" + OS.get_environment("CODE").replace("\n", "\n\t"); s.reload(); s.new().doe(g, self)
	if f < 4: return false
	var N_ := int(OS.get_environment("N")) if OS.has_environment("N") else 20
	RenderingServer.render_loop_enabled = f >= N_ - 3
	g.env.fog_enabled = OS.has_environment("MIST"); c.look_at_from_position(p, k); c.current = true
	if f >= (int(OS.get_environment("N")) if OS.has_environment("N") else 20): root.get_texture().get_image().save_png("/tmp/st/%s.png" % OS.get_environment("NAAM")); return true
	return false
