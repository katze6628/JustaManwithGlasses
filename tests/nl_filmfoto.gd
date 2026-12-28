extends SceneTree
## Losse beelden uit een filmscene. FILM=naam TIJDEN=1.0,5.5,...  KAR=juan,jebbe
var g; var f := 0; var tijden: Array = []; var i := 0; var wacht := 0
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g); tijden = Array(OS.get_environment("TIJDEN").split(",")).map(func(q): return float(q))
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var S = g.spel
	if f == 3:
		g.gepauzeerd = true; g.nat = 0.0; g._licht(1.0); g.tijd = 0; g._licht(1.0); g.tekst.visible = false; g.spel.kaart.visible = OS.get_environment("KAART") != ""; g.kies_karakter("juan"); S.reis(S.Pl.DEUR if not OS.get_environment("FILM") in ["pot", "choco", "nat"] else S.Pl.RUBY + Vector3(4, 0, 2)); S.na(.016); S.na(.016); var n := OS.get_environment("FILM"); var k := Array(OS.get_environment("KAR").split(",")) if OS.get_environment("KAR") != "" else ["juan"]
		if n == "slacht": S.reis(S.Slager.Sl.STROOM + Vector3(1.4, 0, -1.4)); S.na(.016); S.meld("film", {"n": n, "kar": k, "wie": "henk", "kl": [Color(.34, .28, .19), 0.0, Color(.42, .42, .47)], "wijze": OS.get_environment("WIJZE") if OS.get_environment("WIJZE") != "" else "stroom", "stijl": OS.get_environment("STIJL")})
		elif n == "nat": S.meld("film", {"n": n, "kar": k, "wie": "henk", "p": Vector2(253, 26.3), "dir": Vector2(-1, 0), "kl": [Color(.34, .28, .19), 0.0, Color(.42, .42, .47)]})
		else:
			if OS.get_environment("KLANT") != "": S.nieuwe_klant(OS.get_environment("KLANT"))
			S.meld("film", {"n": n, "kar": k})
		print("duur ", S.film.S.reduce(func(a, q): return a + q.d, 0.0))
	if f < 5: return false
	if wacht > 0:
		wacht -= 1
		if wacht > 1: S.na(1.0 / 30.0)
		if wacht == 0: root.get_texture().get_image().save_png("/tmp/kf/film%d.png" % i); i += 1; print("beeld ", i)
		return i >= tijden.size()
	if i >= tijden.size() or not S.film.bezig: return true
	RenderingServer.render_loop_enabled = false
	while S.film.bezig and S.film.tt < tijden[i] - .5: S.na(1.0 / 30.0)
	RenderingServer.render_loop_enabled = true
	if g.has_method("na_foto"): g.na_foto(g.cam.global_position)
	wacht = 17; return false
