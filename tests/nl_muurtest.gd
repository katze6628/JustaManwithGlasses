extends SceneTree
## Loopt er iemand tegen een huis, heg of auto aan zonder vooruit te komen? Een hele dag in de straat, en na vechtpartijen overal in de wijk.
var g; var f := 0; var t := 0.0; var o := {}; var vast := 0.0; var n := {}; var tot := 0.0; var beurt := 0; var DUUR := 60.0 * (float(OS.get_environment("MIN")) if OS.has_environment("MIN") else 10.0)
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 3); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var U = g.buurt
	if f == 5: g.dag.uur = 7.0; g.dag.weer = 2; g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	if f < 60: return false
	if f % 60 == 0: g.dag.vooruit(.02)
	if f % 1500 == 0:      # ergens anders, en daar iedereen laten schrikken of een klap geven
		beurt += 1; var c: Vector3 = [Vector3(-3.5, 0, 33), Vector3(120, 0, 30), Vector3(-60, 0, 90), Vector3(-3.5, 0, 10), Vector3(60, 0, -40), Vector3(-3.5, 0, 45), Vector3(180, 0, 80)][beurt % 7]; g.wereld.tik(c, true); g.jebbe.plaats(g.wereld.duw_uit(c, .4), 0); g.vorig_p = Vector3.INF; o.clear()
	if f % 1500 == 600: for w in U.lopers.duplicate(): if w.af < 40 and w.baas == 0 and not w.deel.has("film"): g.spel.geweld.raak_mens(w, false, false)
	if f % 120: return false
	var nu := {}
	for w in U.lopers:
		if w.af > 90.0 or w.vast or w.deel.has("film"): continue
		nu[w] = w.p; tot += 2.0
		if o.has(w) and o[w].distance_to(w.p) < .35 and w.v > .3 and not w.deel.get("wacht", false):
			vast += 2.0; var k: String = w.mens.naam + str(w.id); n[k] = n.get(k, 0) + 2
			if n[k] in [4, 20, 60]: print("VAST %s %d s op %s wil naar %s v %.2f punt %d/%d deel %s" % [k, n[k], w.p, w.punten[mini(w.i, w.punten.size() - 1)] if w.punten.size() else "-", w.v, w.i, w.punten.size(), w.deel.keys()])
	o = nu
	if t > DUUR: print("KLAAR  %.1f%% van de looptijd tegen iets aan (%d van %d s), langst %d s" % [vast / tot * 100, vast, tot, n.values().max() if n.size() else 0]); return true
	return false
