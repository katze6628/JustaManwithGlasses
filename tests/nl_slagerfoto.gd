extends SceneTree
## Beelden van de slagerij: voorgevel, winkel met klanten, slachthuis met alle uitbreidingen, busje.
var g; var f := 0; var i := 0; var w := 0; var c: Camera3D
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; g.tekst.text = ""; var S = g.spel.slager; var Sl = S.Sl; var o: Vector3 = Sl.O; g.tekst.visible = false
	if f == 3:
		RenderingServer.render_loop_enabled = false; g.verkeer.aantal = 0; g.kies_karakter("juan"); g.spel.reis(Sl.O + Vector3(20.75, 0, -8.6)); g.jebbe.plaats(Sl.BALIE, PI / 2); g.vorig_p = Vector3.INF; S.up = {"machine": true, "molen": true, "heilig": true, "bus": true, "markt": true}; for k in S.vrd: S.vrd[k] = 3
		S.geld = 740; S._bouw_up(); S._bus(); S.kl_t = 9999.0; c = Camera3D.new(); root.add_child(c); c.fov = 62; g.wereld.tik(o, true)
		for q in 3: S._klant({"id": q, "dier": ["koe", "eend", "varken"][q], "wil": ["arm", "oog", "oor"][q], "z": "a"})
		S.gebeurt({"a": "uitladen", "l": [{"wie": "henk", "kl": [Color(.3, .28, .2), 0.0, Color(.4, .4, .4)]}, {"wie": "anja", "kl": [Color(.3, .08, .1), 0.0, Color(.4, .4, .4)]}, {"wie": "daan", "kl": [Color(.05, .1, .2), 0.0, Color(.4, .4, .4)]}]}, 1)
	if f < 5: return false
	if f == 5: for q in 420: S._klanten_lopen(.033); for x in S.klanten: x.t = -999.0
	if w > 0:
		w -= 1
		if w == 0: root.get_texture().get_image().save_png("/tmp/kf/film%d.png" % i); i += 1
		return false
	if i >= 5: return true
	var K := [[Vector3(6.5, 2.3, 1.5), Vector3(17, 1.4, -4)], [Vector3(16.7, 1.75, -4.9), Vector3(19.6, .95, -10.2)], [Vector3(20.6, 1.75, -11.6), Vector3(18.3, 1.1, -7.6)], [Vector3(22.2, 2.2, -5.6), Vector3(28.4, .9, 1.8)], [Vector3(23.0, 2.0, -5.4), Vector3(28.6, .8, -11.0)]]
	c.look_at_from_position(o + K[i][0], o + K[i][1]); c.current = true; RenderingServer.render_loop_enabled = true; g.spel.hud.visible = false; g.spel.kaart.visible = false; g.rijder.midden.text = ""
	w = 9; return false
