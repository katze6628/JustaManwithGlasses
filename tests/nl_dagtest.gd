extends SceneTree
## Dag, weer en samen spelen: loopt de tijd, klopt de zon, droogt de straat, en ziet de gast dezelfde lucht?
const Dag := preload("res://scripts/nl_dag.gd"); var g; var f := 0; var goed := 0; var fout := 0; var u0 := 0.0; var gezien := {}; var mn := 9e9; var mx := 0.0
func eis(ok: bool, t: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", t)
func _initialize() -> void:
	var d := Dag.new(); d.weer = 0; d.meteen(); var op := -1.0; var onder := -1.0
	for i in 24 * 60:
		d.uur = i / 60.0
		if op < 0 and d.hoogte() > 0: op = d.uur
		if op > 0 and onder < 0 and d.hoogte() < 0: onder = d.uur
	eis(op > 7.4 and op < 8.4 and onder > 18.7 and onder < 19.7, "zon op om %.1f en onder om %.1f, als begin oktober" % [op, onder]); d.uur = 13.6; eis(d.richting().z > .7 and absf(d.richting().x) < .05, "om half twee staat de zon in het zuiden"); d.uur = 9.0; eis(d.richting().x > .7, "s ochtends in het oosten"); d.uur = 18.5; eis(d.richting().x < -.7 and d.kleur().b < d.kleur().r * .6, "s avonds rood in het westen")
	d.uur = 10.0; d.dag = 0; for i in 48 * 60: d.tik(1.0)
	eis(d.dag == 1 and absf(d.uur - 10.0) < .05, "een etmaal duurt 48 minuten"); d.weer = 3; for i in 40: d.tik(1.0)
	eis(d.vocht > .95 and d.nat > .9, "regen maakt de straat nat"); d.weer = 0; for i in 90: d.tik(1.0)
	var half := d.vocht; for i in 1500: d.tik(1.0)
	eis(half > .2 and d.vocht < .05, "opdrogen kost tijd (na anderhalve minuut %.2f, later %.2f)" % [half, d.vocht])
	var e := Dag.new(); e.lees(d.stand()); eis(e.stand() == d.stand(), "de gast krijgt dezelfde lucht"); e.lees([1, 2]); e.lees("x"); e.lees([NAN, 0, 0, 0, 0, 0, 0]); e.lees([1e30, -5, INF, 99, 9, 9, 9]); eis(is_finite(e.uur) and e.stand() == d.stand(), "onzin van een ander wordt genegeerd")
	seed(3); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "hd/open_wereld_hd.tscn")).instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 5: g.dag.weer = -1; g.dag.uur = 0.0; g.dag.dag = 0
	if f > 5 and f < 1500:
		g.dag.uur = fmod(f / 1500.0 * 72.0, 24.0); g.dag.dag = int(f / 1500.0 * 3.0); g.dag.meteen(); g._licht(.016); var x: float = g.env.tonemap_exposure * (g.env.ambient_light_energy + g.zon.light_energy); mn = minf(mn, x); mx = maxf(mx, x); gezien[g.tijd] = true
		if not is_finite(x) or not g.zon.basis.is_finite(): eis(false, "getal kwijt om %s" % g.dag.klok()); return true
	if f == 1500: eis(gezien.size() == 3, "dag, schemer en nacht komen langs"); eis(mn > .15 and mx < 8.0, "nooit helemaal zwart of uitgebleekt (%.2f tot %.2f)" % [mn, mx]); g.dag.uur = 10.0; g.dag.weer = 0; g.dag.spoel = 0.0; var e := InputEventKey.new(); e.physical_keycode = KEY_T; e.keycode = KEY_T; e.pressed = true; g._input(e); u0 = g.dag.uur
	if f == 1700: eis(absf(g.dag.uur - u0 - 2.0) < .1, "T spoelt twee uur vooruit (%.2f)" % (g.dag.uur - u0)); g.tijd = 2; eis(g.tijd == 2 and g.dag.uur > 22.0, "dagdeel zetten werkt nog"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
