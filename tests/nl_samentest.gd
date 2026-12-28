extends SceneTree
## Twee complete werelden in 1 proces, elk met een eigen speler, verbonden over het echte netwerk (127.0.0.1).
## Vergelijkt waar iets echt is met wat de ander ziet. Gebruik: --headless --fixed-fps 60 -s res://tests/nl_samentest.gd
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var fase := ""; var t := 0.0; var fout := 0; var goed := 0; var ih := [0.0, 0.0, false]; var ig := [0.0, 0.0, false]; var m := {}
func _initialize() -> void:
	seed(4)
	for n in ["H", "G"]:
		var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _wereld("H"); G = _wereld("G");
func _wereld(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func auto_op(g, p: Vector2, yaw: float, t_: int): g.wereld.tik(Vector3(p.x, 0, p.y), true); return g.verkeer.uit_parkeervak({"p": Vector3(p.x, 0, p.y), "yaw": yaw, "t": t_, "c": Color(.3, .03, .03), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()})
func leeg() -> void:
	for g in [H, G]: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; for w in g.verkeer.wagens.duplicate(): if not w.los: g.verkeer._weg(w)
func beeld(kijker, van) -> Dictionary:
	## wat ziet kijker van de speler in wereld van?
	for i in kijker.net.spelers: var s = kijker.net.spelers[i]; return {"auto": s.auto, "in": s.auto in kijker.verkeer.wagens, "zicht": s.auto != null and s.auto.n.is_visible_in_tree() and s.auto.romp.is_visible_in_tree(), "af": s.auto.n.position.distance_to(Vector3(van.rijder.auto.pos.x, 0, van.rijder.auto.pos.y)) if s.auto and van.rijder.auto else 999.0, "lijf": s.lijf.n.visible}
	return {}
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d
	if f == 5: leeg(); H.net.host()
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 10: return false
	if fase == "":
		if H.net.spelers.size() and G.net.spelers.size(): fase = "rij"; t = 0; print("verbonden"); _start()
		elif f > 3000: print("FOUT geen verbinding"); return true
		return false
	return stap() if fase == "rij" else mee()
var a := {}; var rijd := {}
func _start() -> void:
	H.rijder.invoer = func(): return _stuurman(H)
	G.rijder.invoer = func(): return _stuurman(G)
	rijd = {H: 0.0, G: 0.0}; m.nr = 0; klaarzetten()
func _stuurman(g) -> Array:
	## houdt de auto op de weg waar hij op staat
	var w = g.rijder.auto; var r: Array = m.route[g]; var doel: Vector2 = Vector2(w.pos.x + signf(r[1].x) * 14.0, r[0].y) if absf(r[1].x) > .5 else Vector2(r[0].x, w.pos.y + signf(r[1].y) * 14.0); var h: float = w.fwd.angle_to(doel - w.pos)
	return [clampf(h * 2.0, -1, 1), rijd[g], false]
func _as(w) -> Array:
	## het midden van de straat waar deze auto aan staat
	var p: Vector2 = w.pos; var f_: Vector2 = Vector2(0, signf(w.fwd.y)) if absf(w.fwd.y) > absf(w.fwd.x) else Vector2(signf(w.fwd.x), 0); return [Vector2(roundf(p.x / 60.0) * 60.0 - f_.y * 1.2, p.y) if f_.x == 0 else Vector2(p.x, (floorf(p.y / 120.0) + .5) * 120.0 + f_.x * 1.6), f_, p]
func pak(g, ver: Vector2, steel: bool) -> bool:
	## stap in zoals een speler dat doet: naast een echte auto gaan staan en op E drukken
	if g.rijder.auto: return true
	var V = g.verkeer
	if steel:
		if g.roof.bezig: return false
		for w in V.wagens:
			if w.los and w.deur_n and not w.bestuurd and not w.op_afstand: g.jebbe.plaats(Vector3(w.pos.x, 0, w.pos.y) + Vector3(w.fwd.y, 0, -w.fwd.x) * (w.M.W + .6), 0); g.vorig_p = Vector3.INF; g.rijder.instappen(w); return true
		for w in V.wagens:
			if w.los or w.speler or w.op_afstand or w.v < .5 or w.f.distance_to(ver) > 160: continue
			g.roof._stop(w); w.slot = false; g.jebbe.plaats(Vector3(w.pos.x, 0, w.pos.y) + Vector3(w.fwd.y, 0, -w.fwd.x) * (w.M.W + .6), 0); g.vorig_p = Vector3.INF
			if w.chauf: g.roof.e(w)
			return false
		return false
	var best = null; var d := 1e9
	for b in g.wereld.autos:
		var q: Dictionary = g.wereld.autos[b]; if (G if g == H else H).verkeer.wagens.any(func(z): return z.los and z.pos.distance_to(Vector2(q.p.x, q.p.z)) < 9.0): continue
		var e := Vector2(q.p.x, q.p.z).distance_to(ver); if e < d: d = e; best = q
	if best: g.jebbe.plaats(best.p + Vector3(cos(best.yaw), 0, -sin(best.yaw)) * 1.5, 0); g.vorig_p = Vector3.INF; g.rijder._gebruik()
	return g.rijder.auto != null
const RONDES := [["geparkeerd, dicht bij elkaar", false, 14.0], ["geparkeerd, 60 m uit elkaar", false, 60.0], ["allebei gestolen uit het verkeer", true, 0.0]]
func klaarzetten() -> void:
	t = 0; m.max = [0.0, 0.0]; m.weg = [0, 0]; m.n = 0; m.t0 = 0.0; rijd[H] = 0.0; rijd[G] = 0.0; m.route = {}; m.klaar = [false, false]
	for g in [H, G]: g.verkeer.aantal = 12; g.buurt.aantal_f = 5; g.buurt.aantal_l = 4
	print("--- ", RONDES[m.nr][0])
func stap() -> bool:
	var R: Array = RONDES[m.nr]
	if m.t0 == 0.0:
		if f % 20 == 0:
			var plek := Vector2(-3.5, 33) if m.nr == 0 else Vector2(H.jebbe.position.x, H.jebbe.position.z)
			for i in 2: if not m.klaar[i]: var g = [H, G][i]; m.klaar[i] = pak(g, plek + Vector2(0, R[2] * i), R[1]); if m.klaar[i]:
					m.route[g] = _as(g.rijder.auto); var au = g.rijder.auto
					if not R[1]: au.pos += Vector2(-au.fwd.y, au.fwd.x) * -2.3; g.verkeer.botsen._na(au); m.route[g][2] = au.pos      # uitgeparkeerd: midden op de rijbaan
			if m.klaar[0] and m.klaar[1]: m.t0 = t; print("allebei ingestapt na ", snappedf(t, .1))
		if t > 60: eis(false, "instappen lukt %s" % [m.klaar]); return volgende()
		return false
	var s: float = t - m.t0; if s > 2.0: rijd[H] = .6; rijd[G] = .55
	if s > 3.0:
		m.n += 1
		for i in 2:
			var q := beeld([H, G][i], [G, H][i]); m.max[i] = maxf(m.max[i], q.af); if not q.zicht or not q["in"]: m.weg[i] += 1
			if q.af > 3.0 and int(s * 60) % 60 == 0: print("   ", snappedf(s, .1), " ", ["host", "gast"][i], " ziet de ander op ", snappedf(q.af, .01), " m; eigen ", [H, G][i].rijder.auto.pos, " ander ", [G, H][i].rijder.auto.pos, " beeld ", q.auto.pos if q.auto else "-", " zacht ", q.auto.zacht.actief if q.auto and q.auto.zacht else "-")
	if s > 25.0:
		print("   host reed ", H.rijder.auto.pos.distance_to(m.route[H][2]), " gast ", G.rijder.auto.pos.distance_to(m.route[G][2]))
		eis(H.rijder.auto.pos.distance_to(m.route[H][2]) + G.rijder.auto.pos.distance_to(m.route[G][2]) > 40.0, R[0] + ": er is echt gereden"); eis(m.weg == [0, 0], R[0] + ": zichtbaar bij de ander, weg in %s van %d beelden" % [m.weg, m.n]); eis(maxf(m.max[0], m.max[1]) < 3.5, R[0] + ": grootste verschil %.2f en %.2f m" % m.max); return volgende()
	return false
func volgende() -> bool:
	for g in [H, G]: if g.rijder.auto: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
	m.nr += 1
	if m.nr < (RONDES.size() if OS.get_environment("R") == "" else int(OS.get_environment("R"))): klaarzetten(); return false
	if m.nr == RONDES.size(): fase = "mee"; t = 0; print("--- meerijden"); return false
	return true
var st := 0; var w_; var mx := 0.0; var vreemd := 0; var nn := 0; var gezien := 0; var ton := 0.0; var knip := 0
func na(s_: float) -> bool:
	if t < s_: return false
	t = 0; st += 1; return true
func naast(g, w, kant: float) -> void: g.jebbe.plaats(Vector3(w.pos.x, 0, w.pos.y) + Vector3(-w.fwd.y, 0, w.fwd.x) * kant * (w.M.W + .7), 0); g.vorig_p = Vector3.INF; g.wereld.tik(g.jebbe.position, true)
func van(k, wie): for i in k.net.spelers: return k.net.spelers[i]
func mee() -> bool:
	match st:
		0:
			for g in [H, G]: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; for w in g.verkeer.wagens.duplicate(): if not w.los: g.verkeer._weg(w)
			w_ = auto_op(H, Vector2(700, 61.6), -PI / 2, 1); naast(H, w_, -1.0); naast(G, w_, 1.0); H.rijder.instappen(w_); m.route[H] = [Vector2(700, 61.6), Vector2(1, 0)]; m.route[G] = m.route[H]; rijd[H] = 0.0; rijd[G] = 0.0; t = 0; st = 1
		1: if na(1.5):
			var q: Dictionary = G.rijder._dichtste(); eis(q.get("wat") == "mee", "gast ziet dat hij kan instappen (%s)" % G.rijder.hint.text); G.rijder._gebruik(); eis(G.rijder.mee != null, "gast zit op de bijrijdersstoel")
		2: if na(1.0):
			eis(H.net.meerijder(w_) != null and w_.mee_m != null, "host ziet de gast naast zich zitten"); var gw = G.rijder.mee; eis(gw.chauf != null and gw.chauf_van != 0, "gast ziet de host achter het stuur, niet een vreemde"); eis(G.kies_karakter("juan"), "gast wordt Juan terwijl hij meerijdt"); rijd[H] = 1.0; H.rijder.knipper(1)
		3:
			nn += 1; mx = maxf(mx, G.rijder.mee.pos.distance_to(w_.pos)) if G.rijder.mee else 999.0; ton = maxf(ton, G.rijder.mee.toeren); knip = maxi(knip, G.rijder.mee.knip_e)
			if t > 4.0 and gezien == 0: gezien = 1; eis(w_.mee_m.naam == "juan" and G.jebbe.naam == "Juan" and G.jebbe.visible and G.verkeer.jebbe == G.jebbe and G.buurt.jebbe == G.jebbe, "host ziet Juan naast zich, en de gast is hem zelf ook"); G.rijder._gebruik(); eis(G.rijder.mee != null, "uitstappen op snelheid (%d km/u) kan niet" % (w_.v * 3.6)); G.rijder.stand = 2; H.rijder.knipper(-1)
			if na(9.0):
				eis(w_.pos.distance_to(Vector2(700, 61.6)) > 40, "samen %d m gereden" % w_.pos.distance_to(Vector2(700, 61.6))); eis(mx < 1.6, "gast zit in dezelfde auto, grootste verschil %.2f m" % mx); eis(ton > 1500 and knip == 1, "gast hoort de motor (%d toeren) en ziet het knipperlicht" % ton); eis(Vector2(G.jebbe.position.x, G.jebbe.position.z).distance_to(w_.pos) < 2.0 and Vector2(G.cam.global_position.x, G.cam.global_position.z).distance_to(w_.pos) < 3.0, "camera van de gast zit in de auto"); rijd[H] = 0.0; w_.vel = Vector2.ZERO
		4: if na(1.5):
			w_.vel = Vector2.ZERO; G.rijder._gebruik(); eis(G.rijder.mee == null and G.jebbe.visible, "gast stapt uit")
		5: if na(1.0):
			eis(H.net.meerijder(w_) == null and w_.mee_m == null, "stoel is ook bij de host weer leeg"); eis(van(H, G).lijf.n.visible and van(H, G).lijf.mens.naam == "juan", "host ziet Juan weer staan"); G.kies_karakter("jebbe"); naast(G, w_, 1.0)
		6: if na(.5): G.rijder._gebruik(); eis(G.rijder.mee != null, "gast stapt opnieuw in")
		7: if na(1.0): w_.vel = Vector2.ZERO; H.rijder.uitstappen(); eis(H.rijder.auto == null, "host stapt uit terwijl de gast blijft zitten")
		8: if na(1.5):
			eis(G.rijder.mee != null and w_.mee_m != null, "gast zit er nog en is zichtbaar"); G.rijder._gebruik(); eis(G.rijder.mee == null, "gast kan er zelf uit"); naast(G, G.net._auto(w_.net_id, 1, 0, Color.WHITE, w_.pos, w_.fwd), -1.0); naast(H, w_, 3.0)
		9: if na(1.0):
			var gw = null
			for w in G.verkeer.wagens: if w.net_id == w_.net_id: gw = w
			G.rijder.instappen(gw); rijd[G] = .6; m.route[G] = [gw.pos, gw.fwd]
		10: if na(5.0):
			var q := beeld(H, G); eis(q.auto == w_ and q.af < 1.0 and w_.chauf_van != 0, "gast neemt het stuur over, host ziet hem rijden (%.2f m verschil)" % q.af); rijd[G] = 0.0; G.rijder.auto.vel = Vector2.ZERO
		11: if na(1.0): G.rijder.auto.vel = Vector2.ZERO; G.rijder.uitstappen(); H.jebbe.plaats(Vector3(900, 0, 63), 0); G.jebbe.plaats(Vector3(902, 0, 63), 0); H.vorig_p = Vector3.INF; G.vorig_p = Vector3.INF
		12: if na(1.0):      # allebei precies tegelijk dezelfde geparkeerde auto
			var p := Vector2(900, 61.6); var x = auto_op(H, p, -PI / 2, 0); var y = auto_op(G, p, -PI / 2, 0); H.rijder.instappen(x); G.rijder.instappen(y); w_ = x
		13: if na(2.0):
			var k := [0, 0]
			for i in 2: for w in [H, G][i].verkeer.wagens: if w.pos.distance_to(Vector2(900, 61.6)) < 6: k[i] += 1
			eis(k == [1, 1], "tegelijk in dezelfde auto: het blijft 1 auto %s" % [k]); eis(H.rijder.auto == w_ and G.rijder.auto == null and G.rijder.mee != null, "de een rijdt, de ander zit ernaast"); m.stil = auto_op(H, Vector2(925, 61.6), 0.6, 2); m.route[H] = [Vector2(900, 61.6), Vector2(1, 0)]; rijd[H] = 1.0
		14: if na(7.0):
			var gw = null
			for w in G.verkeer.wagens: if w.net_id == m.stil.net_id: gw = w
			eis(m.stil.pos.distance_to(Vector2(925, 61.6)) > .5 and gw != null and gw.pos.distance_to(m.stil.pos) < .3, "aangereden auto (%.1f m verschoven) staat bij allebei op dezelfde plek (%.2f m verschil)" % [m.stil.pos.distance_to(Vector2(925, 61.6)), gw.pos.distance_to(m.stil.pos) if gw else 999.0]); eis(gw != null and gw.zacht != null, "en heeft bij allebei deuken"); rijd[H] = 0.0; H.net.stop()
		15: if na(2.0):
			eis(H.net.spelers.is_empty() and G.net.spelers.is_empty(), "verbinding netjes verbroken"); G.rijder._gebruik(); eis(G.rijder.mee == null and G.jebbe.visible, "gast kan na het wegvallen gewoon uitstappen"); print("KLAAR  %d onderdelen, %d fout" % [goed + fout, fout]); return true
	return false
