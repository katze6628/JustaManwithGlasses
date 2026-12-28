extends "res://tests/nl_rijtest.gd"
## Praten voorbijgangers, en gilt een fietser die van zijn fiets gereden wordt?
var ok := 0; var mis := 0; var kl := 0.0
func e_(b: bool, s: String) -> void:
	if b: ok += 1
	else: mis += 1
	print("goed  " if b else "FOUT  ", s)
func stemmen(n: Node) -> Array: return n.find_children("*", "AudioStreamPlayer3D", true, false).filter(func(q): return q.bus == "Stemmen" and q.stream and q.stream.resource_path.contains("/stem/")).map(func(q): return q.stream.resource_path.get_file().get_basename())
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f > 40: print("AFGEBROKEN"); return true
	if f < 14: return false
	V = g.verkeer; g.gepauzeerd = true; var U = g.buurt; g.rijder.invoer = _inv; V.aantal = 0; U.aantal_f = 0; U.aantal_l = 0; ruim()
	var S = U.Stem; var n_ := 0
	for k in S.Z: for i in S.Z[k].size(): n_ += int(S.st("praat_%s_%d" % [k, i]) != null)
	for k in S.Z: n_ += int(S.st("roep_" + k) != null) + int(S.st("fiets_" + k) != null)
	e_(n_ == 56, "alle 56 opnamen aanwezig (%d)" % n_)
	g.jebbe.position = Vector3(300, 0, 63); g.wereld.tik(g.jebbe.position, true); var w = U._maak_loper("truus", 3, ""); w.p = Vector2(302, 63); w.vast = true; w.v = 0.0; U.lopers.append(w); U.jebbe.last_v = Vector3.ZERO; U.praat_t = 0.0; U._praten(.016)
	e_(stemmen(w.n).size() == 1 and stemmen(w.n)[0].begins_with("praat_truus"), "voorbijganger zegt iets %s" % [stemmen(w.n)]); e_(w.n.find_children("*", "Label3D", true, false).size() >= 1, "met tekst erbij"); U.praat_t = 0.0; U.geweld_t = 5.0; U._praten(.016); e_(stemmen(w.n).size() == 1, "stil na geweld"); U.geweld_t = 0.0
	for v in [6.0, 14.0]:
		ruim(); auto_op(Vector2(300, 61.65), Vector2(1, 0), v); slacht_op(Vector2(306, 61.65), "daan"); inv = [0.0, 0.0, false]
		U.slacht.clear(); U.aantal_f = 1
		for i in 400: if U.fietsers.is_empty(): U._nieuwe_fietser()
		U.aantal_f = 0; var fi = U.fietsers[0]; var nm: String = fi.x.mens.naam; U.omver(fi, a); e_(stemmen(U.slacht[-1]) == ["fiets_" + nm], "%s gilt bij %d km/u %s" % [nm, v * 3.6, stemmen(U.slacht[-1])])
	print("KLAAR  %d onderdelen, %d fout" % [ok + mis, mis]); return true
