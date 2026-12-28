extends "res://tests/nl_samentest.gd"
## Hoe vloeiend ziet de een de ander rijden? Gas geven, rustig afremmen, noodstop, weer weg. JITTER = zoveel beelden kan een bericht te laat komen.
var J := int(OS.get_environment("JITTER")) if OS.has_environment("JITTER") else 0; var wacht := 0; var r_ := RandomNumberGenerator.new(); var rij := []; var gw = null; var zit := false; var deel := ""; var vorig := {}
func _process(d: float) -> bool:
	if H and H.is_node_ready() and G.is_node_ready():
		multiplayer_poll = false; H.multiplayer.poll()
		if wacht <= 0: G.multiplayer.poll(); wacht = r_.randi_range(0, J)
		else: wacht -= 1
	return super(d)
func _start() -> void: fase = "glad"; t = 0
func mee() -> bool:
	if not w_:
		leeg(); w_ = auto_op(H, Vector2(300, 61.6), -PI / 2, 1); H.rijder.invoer = func(): return _stuurman(H)
		rijd = {H: 0.0, G: 0.0}; m.route = {H: [Vector2(300, 61.6), Vector2(1, 0)]}; naast(H, w_, -1.0); naast(G, w_, 1.0); H.rijder.instappen(w_); return false
	if not zit and t > 1.5: zit = true; G.rijder._gebruik(); gw = G.rijder.mee; G.rijder.stand = 2; eis(gw != null, "gast rijdt mee")
	if t < 2.5: return false
	var s := t - 2.5; var plan := [[8.0, 1.0, "gas"], [11.0, -.25, "rustig remmen"], [14.0, .8, "weer gas"], [16.0, -1.0, "noodstop"], [18.0, 0.0, "stilstaan"]]; var nu := ""
	for q in plan: if s < q[0]: rijd[H] = q[1]; nu = q[2]; break
	if nu == "noodstop" and w_.v < .5 or nu == "stilstaan": rijd[H] = 0.0; w_.hand = true
	var dt := 1.0 / 60.0; var hier := {"e": w_.pos.x, "g": gw.pos.x, "ed": w_.duik, "gd": gw.duik, "c": G.cam.global_position.x - gw.pos.x}
	if vorig.size():
		hier.ev = (hier.e - vorig.e) / dt; hier.gv = (hier.g - vorig.g) / dt; hier.edv = hier.ed - vorig.ed; hier.gdv = hier.gd - vorig.gd
		if vorig.has("ev"):
			if nu != deel: rij.append([nu, [], [], 0, 0.0, 0.0, 0, 0, 0.0]); deel = nu
			if rij.size(): var q: Array = rij[-1]; q[1].append(absf(hier.gv - vorig.gv)); q[2].append(absf(hier.ev - vorig.ev)); q[3] += int(hier.gv < -.05 and hier.ev > .3); q[4] = maxf(q[4], absf(hier.g - hier.e)); q[5] += absf(hier.gdv); q[8] += absf(hier.edv); q[6] += int(hier.gdv * vorig.gdv < 0 and absf(hier.gdv) > .00008); q[7] += int(hier.edv * vorig.edv < 0 and absf(hier.edv) > .00008)
	vorig = hier
	if nu == "":
		print("deel               sprong in snelheid per beeld (km/u): getoond gem/max   echt gem/max   terugschieten   afstand   neus op en neer: getoond/echt")
		for q in rij:
			var gg := 0.0; var ee := 0.0; for x in q[1]: gg += x
			for x in q[2]: ee += x
			print("%-16s  %6.2f %6.2f   %6.2f %6.2f   %3d   %.2f m   graden %.2f / %.2f   omkeringen %d / %d" % [q[0], gg / q[1].size() * 3.6, q[1].max() * 3.6, ee / q[2].size() * 3.6, q[2].max() * 3.6, q[3], q[4], rad_to_deg(q[5]), rad_to_deg(q[8]), q[6], q[7]])
			eis(q[3] == 0 and gg / q[1].size() * 3.6 < ee / q[2].size() * 3.6 + .12 and q[5] < q[8] * 1.35 + deg_to_rad(.4), q[0] + " is vloeiend")
		print("KLAAR  %d onderdelen, %d fout" % [goed + fout, fout]); return true
	return false
