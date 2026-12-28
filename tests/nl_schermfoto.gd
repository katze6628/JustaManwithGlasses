extends SceneTree
## Schermbeelden van kaart, kleine kaart, telefoon, vraagmenu en dienst.
var g; var f := 0; var i := 0; var w := 0
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var S = g.spel
	if f == 3: g.wereld.tik(Vector3(0,0,33), true)
	if f == 4: g.kies_karakter("juan"); S.reis(S.Pl.DEUR); S.app("Jebbe", "Weet je wat er mist bij die gehaktbal? Jij. Schijt in het eten.")
	if f < 14: return false
	if w > 0:
		w -= 1
		if w == 0: root.get_texture().get_image().save_png("/tmp/kf/scherm%d.png" % i); i += 1
		return false
	match i:
		1: S.kaart.open(true)
		2: S.kaart.open(false); S._kies([["Samen iemand onderpissen", func(): pass], ["Alleen even kijken", func(): pass], ["Niets", func(): pass]], "Vragen en doen")
		3: return true
	w = 8; return false
