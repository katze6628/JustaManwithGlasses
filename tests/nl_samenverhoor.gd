extends SceneTree
## Twee spelers over het echte netwerk: dezelfde roddels, en elk apart in een kamer
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var dag0 := 0
func _initialize() -> void:
	seed(4)
	for n in ["H", "G"]:
		var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _w("H"); G = _w("G")
func _w(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func zelfde() -> bool:
	for n in H.spel.praatjes.weet: if str(H.spel.praatjes.weet[n]) != str(G.spel.praatjes.weet[n]): print(n, H.spel.praatjes.weet[n], G.spel.praatjes.weet[n]); return false
	return true
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d
	for g in [H, G]: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	if f == 5: H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host()
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 10: return false
	var A = H.spel.praatjes; var B = G.spel.praatjes
	match stap:
		0: if H.net.spelers.size() and G.net.spelers.size() and t > 3.0: stap = 1; t = 0.0; H.dag.dag = 4; H.dag.uur = 9.0; H.dag.spoel = 0.0
		1:
			if t < 6.0: return false
			eis(G.dag.dag == 4 and absf(G.dag.uur - H.dag.uur) < .05, "de klok loopt gelijk: %.2f %.2f" % [H.dag.uur, G.dag.uur]); B.klok = 100.0; G.spel.meld("praat", {"a": "feit", "s": "steek", "d": "juan", "w": "", "z": {"truus": true, "henk": true, "mei": false, "anja": false}, "id": 77}); stap = 2; t = 0.0
		2: if t > .5: eis(A.feiten.has(77) and zelfde(), "de ander weet dezelfde getuigen"); H.dag.vooruit(30.0); stap = 3; t = 0.0
		3: if t > 8.0: eis(zelfde() and A.weet.values().filter(func(w): return w.size() > 0).size() > 4, "30 uur roddelen geeft bij allebei hetzelfde verhaal (%d buren)" % A.weet.values().filter(func(w): return w.size() > 0).size()); H.spel._kies([]); G.spel._kies([]); A.verhoor.begin(77); B.verhoor.begin(77); eis(A.verhoor._maat() == "juan" and B.verhoor._maat() == "jebbe", "ieder kent zijn maat"); stap = 4; t = 0.0
		4: if t > 1.0: A.verhoor._wd("juan"); eis(A.verhoor.zin.text.contains("hiernaast"), "Jebbe noemt Juan, en moet wachten"); stap = 5; t = 0.0
		5: if t > 8.0: eis(A.verhoor.fase == "hiernaast", "zolang Juan niets gezegd heeft"); B.verhoor._wd("niets"); stap = 6; t = 0.0
		6: if B.verhoor.fase == "keus" or t > 30.0: eis(B.verhoor.mijn.get("ander", "") == "juan", "Juan hoort dat zijn maat hem noemt: %s %s %s %.1f" % [B.verhoor.mijn, B.verhoor.ander, B.verhoor.fase, t]); eis(A.verhoor.mijn.get("ander", "") == "niets", "Jebbe hoort dat Juan zwijgt"); dag0 = H.dag.dag; B.verhoor._klaar("niets"); stap = 7; t = 0.0
		7: if (B.verhoor.fase == "slot" and G.dag.dag == H.dag.dag and H.dag.dag > dag0) or t > 20.0: eis(B.verhoor.zin.text.begins_with("Jebbe heeft je naam genoemd"), B.verhoor.zin.text.replace("\n", " ")); eis(H.dag.dag == dag0 + 2 and G.dag.dag == H.dag.dag, "twee dagen later, bij allebei (%d %d %d)" % [dag0, H.dag.dag, G.dag.dag]); A.verhoor._klaar("juan"); stap = 8; t = 0.0
		8: if A.verhoor.fase == "slot" or t > 20.0: eis(A.verhoor.zin.text.contains("Hij kijkt net op"), A.verhoor.zin.text.replace("\n", " ")); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
