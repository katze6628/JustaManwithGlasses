extends SceneTree
## De zes voorbijgangers: hebben overal een stem, tekst en gezicht voor, en komen op straat voor
var g; var f := 0; var fout := 0; var goed := 0; var zien := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var M = load("res://scripts/nl_mens.gd"); var S = load("res://scripts/nl_stem.gd"); var T = load("res://scripts/nl_stemtekst.gd")
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.meteen()
	for w in g.buurt.lopers: zien[w.mens.naam] = true
	for w in g.buurt.fietsers: zien[w.x.mens.naam] = true
	if f == 60:
		for n in M.VREEMD:
			var mis := []
			for k in T.STRAAT.keys() + T.BUUR.keys() + T.AMBU.keys() + T.PAK.keys() + T.HOND.keys() + T.ORGEL.keys() + T.LOSZIN.keys(): if S.st("%s_%s" % [k, n]) == null: mis.append(k)
			for k in T.HEEN.keys() + ["hoe"]: if S.st("bu_%s_%s" % [k, n]) == null: mis.append(k)
			for i in 3: if S.st("echt_%s_smeek%d" % [n, i]) == null or not S.ECHT.has("%s_smeek%d" % [n, i]): mis.append("smeek")
			for k in T.VERHAAL: if S.st("vh_%s_%s" % [n, k]) == null: mis.append("vh_" + k)
			if S.st("echt_naast_" + n) == null or not S.ECHT.has("naast_" + n) or not g.spel.schuld.WIE.has(n) or not S.Z.has(n) or not S.FILM.has(n) or not T.HOE.has(n) or S.st("roep_" + n) == null or S.st("fiets_" + n) == null: mis.append("rest")
			eis(mis.is_empty(), "%s compleet %s" % [n, mis])
	if f > 60 * 60: eis(M.VREEMD.filter(func(n): return zien.has(n)).size() >= 3, "op straat gezien: %s" % [zien.keys()]); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
