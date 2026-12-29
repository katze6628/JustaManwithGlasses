extends SceneTree
## Fotostudio die openblijft: leest steeds /tmp/st/cmd.gd (func doe(g, c, T)), voert het uit en bewaart een foto. Alleen voor het maken van het spel
var g; var c: Camera3D; var f := 0; var bezig := ""; var n := 0; var wacht := 0; var naam := ""; var laatst := ""
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "hd/open_wereld_hd.tscn")).instantiate(); root.add_child(g)
func herlaad(p: String) -> void:
	## shader van schijf opnieuw inlezen, op dezelfde plek in het geheugen
	var s: Shader = load(p); s.code = FileAccess.get_file_as_string(ProjectSettings.globalize_path(p))
func foto(nm: String, beelden := 4) -> void: naam = nm; wacht = beelden
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 3:
		c = Camera3D.new(); c.fov = 58; root.add_child(c); c.current = true; g.tekst.visible = false; g.rijder.midden.text = ""
		print("STUDIO open")
	if f < 4: return false
	c.current = true
	if wacht > 0:
		RenderingServer.render_loop_enabled = true; wacht -= 1
		if wacht == 0:
			var im := root.get_texture().get_image()
			if im: im.save_png("/tmp/st/%s.png" % naam)
			print("FOTO ", naam, " ", Time.get_ticks_msec() / 1000); RenderingServer.render_loop_enabled = false
		return false
	RenderingServer.render_loop_enabled = false; OS.delay_msec(60)
	if lijst.size(): var q = lijst.pop_front(); q.call(); return false
	if not FileAccess.file_exists("/tmp/st/cmd.gd"): return false
	var src := FileAccess.get_file_as_string("/tmp/st/cmd.gd"); DirAccess.remove_absolute("/tmp/st/cmd.gd"); n += 1
	if src.begins_with("STOP"): return true
	var gs := GDScript.new(); gs.source_code = src
	if gs.reload() != OK: print("FOUT in opdracht ", n); return false
	var o = gs.new(); houd.append(o); o.doe(g, c, self); print("OPDRACHT ", n)
	return false
var lijst: Array = []; var houd := []
