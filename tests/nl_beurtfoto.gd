extends SceneTree
## Beelden uit de scene bij de herdenkingsplek, en het startscherm met de stempel
var g; var f := 0; var i := 0; var T := [1.0, 3.4, 6.6, 8.9]; var wacht := 0; var F := int(OS.get_environment("FASE")) if OS.has_environment("FASE") else 3
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "hd/open_wereld_hd.tscn") + "").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var S = g.spel; var X = S.schuld
	if f == 3:
		g.gepauzeerd = true; g.nat = 0.0; g.tekst.visible = false; g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.wereld.tik(g.jebbe.position, true); X.dood["henk"] = {"t": X.uur - 5000.0, "p": Vector2(-3.5, 30), "opgebiecht": false, "ik": true, "naast_weg": 0.0}; if F > 0: X.plekken["henk"] = X._plek("henk")
		print("fase ", F)
		if F > 1: X._zet_naast("henk"); g.jebbe.position = X.naast.position + Vector3(1.0, 0, .6)
		if F > 2: X.beurt(); print("bezig ", S.film.bezig)
	if f < 6: return false
	if F < 3: g.cam.global_position = Vector3(-3.5, 1.7, 33); g.cam.look_at(Vector3(-3.5, .6, 30)); print("beeld ", f); if f > 12: root.get_texture().get_image().save_png("/tmp/st/fase%d.png" % F); return true
	if F < 3: return false
	if wacht > 0:
		wacht -= 1
		if wacht == 0: root.get_texture().get_image().save_png("/tmp/st/beurt%d.png" % i); i += 1
		return i >= T.size()
	RenderingServer.render_loop_enabled = false
	while S.film.bezig and S.film.tt < T[i]: S.na(1.0 / 30.0)
	RenderingServer.render_loop_enabled = true; g.na_foto(g.cam.global_position) if g.has_method("na_foto") else null; wacht = 6; return false
