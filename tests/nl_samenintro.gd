extends SceneTree
## Het begin met zijn tweeën: als er iemand bij komt zien ze allebei Jebbe en Juan, en daarna klopt alles weer
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var uit := {}; var sprong := 0.0
func _initialize() -> void:
	seed(4); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://intro.cfg"))
	for n in ["H", "G"]:
		var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _w("H"); G = _w("G")
func _w(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d
	if not H.net.in_begin() and uit.is_empty() and f == 7: uit = {"h": H.jebbe.position}
	for g in [H, G]: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; g.net.schermloos_begin = true
	if f == 5: H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.dag.uur = 9.0; H.dag.loopt = false; H.net.host()
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 10: return false
	match stap:
		0:
			if H.net.in_begin() and G.net.in_begin(): eis(true, "allebei zien het begin"); stap = 1; t = 0.0
			elif t > 20.0: eis(false, "begin start niet: %s %s" % [H.net.in_begin(), G.net.in_begin()]); stap = 9
		1:
			if H.net.spelers.is_empty() or G.net.spelers.is_empty(): eis(false, "verbinding weg tijdens de film"); stap = 9; return false
			for g in [H, G]: sprong = maxf(sprong, g.net.spelers.values()[0].p.distance_to(Vector2(uit.h.x, uit.h.z)))
			if (H.net.in_begin() or G.net.in_begin()) and t < 170.0: return false
			eis(t < 160.0, "klaar na %.0f s" % t); eis(sprong < 12.0, "de ander bleef staan waar hij stond (%.1f m)" % sprong); stap = 2; t = 0.0
		2:
			if t < 7.0: return false
			eis(absf(H.dag.uur - 9.0) < .1 and absf(G.dag.uur - 9.0) < .1, "bij allebei weer negen uur: %.2f %.2f" % [H.dag.uur, G.dag.uur]); eis(H.jebbe.visible and G.jebbe.visible and H.jebbe.position.distance_to(G.jebbe.position) < 12.0, "ze staan bij elkaar"); eis(not H.net.in_begin() and not G.net.in_begin(), "het begint niet opnieuw"); stap = 9
		9: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
