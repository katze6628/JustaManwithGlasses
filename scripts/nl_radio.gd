extends Node
## De autoradio. O = aan of uit, L = volgende zender. Elke zender loopt door, ook als er niemand luistert.
## De radio hoort bij de auto: stap je uit, dan speelt hij gedempt verder. Een deel van het verkeer heeft hem ook aan.
const ZENDER := [["Radio Rotonde", "88,5"], ["Stofzuiger FM", "93,7"], ["De Kerk van de Kip", "97,2"], ["De Natte Zakdoek", "101,9 (illegaal)"], ["Jazz voor Slakken", "104,4"], ["Het Weer van Gisteren", "107,0"]]
var g; var spel; var spelers := {}; var klok := randf() * 300.0; var t := 0.0; var laatst := 0; static var _st := []
func start(m, s) -> void: g = m; spel = s; laatst = randi() % ZENDER.size()
static func _stream(i: int) -> AudioStream:
	if _st.is_empty():
		for k in ZENDER.size(): var a: AudioStreamWAV = load("res://assets/geluid/radio_%d.res" % k).duplicate(); a.loop_mode = AudioStreamWAV.LOOP_FORWARD; a.loop_begin = 0; a.loop_end = int(a.get_length() * a.mix_rate); _st.append(a)
	return _st[i]
static func stand(w) -> int: return w.get_meta("radio", -2)
func _mijn():
	return g.rijder.auto if g.rijder.auto else g.rijder.mee
func toets(k: int) -> bool:
	if not k in [KEY_O, KEY_L]: return false
	var w = _mijn(); if w == null: return false
	var nu := stand(w)
	if k == KEY_O: nu = -1 if nu >= 0 else laatst
	else: nu = posmod((nu if nu >= 0 else laatst) + 1, ZENDER.size())
	zet(w, nu); if nu >= 0: laatst = nu
	g.sfx.speel("tik", g.cam.global_position, -10, 1.4); g.rijder.zeg("Radio uit." if nu < 0 else "%s   %s" % ZENDER[nu], 3.0)
	if g.net.aan() and w.net_id: g.net.radio.rpc(w.net_id, nu)
	return true
func zet(w, i: int) -> void:
	w.set_meta("radio", clampi(i, -1, ZENDER.size() - 1)); var p = spelers.get(w)
	if p and is_instance_valid(p): p.queue_free()
	spelers.erase(w)
func instap(w) -> void:
	## in een gestolen auto staat hij soms al aan
	if stand(w) == -2: zet(w, randi() % ZENDER.size() if randf() < .35 else -1)
	if stand(w) >= 0: laatst = stand(w); g.rijder.zeg("%s   %s\nO  radio uit     L  volgende zender" % ZENDER[laatst], 4.0)
	else: g.rijder.zeg("O  radio aan", 2.5)
func na(dt: float) -> void:
	klok += dt; t -= dt
	var ik = _mijn()
	if t <= 0.0:
		t = .3
		for w in spelers.keys():
			if w in g.verkeer.wagens and is_instance_valid(spelers[w]) and (w.af < 42.0 or w == ik): continue
			if is_instance_valid(spelers[w]): spelers[w].queue_free()
			spelers.erase(w)
		for w in g.verkeer.wagens:
			if stand(w) == -2 and w.bestuurd and not w.speler and not w.spoed: w.set_meta("radio", absi(hash(w.id * 97 + 3)) % ZENDER.size() if absi(hash(w.id * 31 + 11)) % 100 < 16 else -1)
			if stand(w) >= 0 and (w.af < 36.0 or w == ik) and not spelers.has(w): _maak(w)
	for w in spelers:
		var p = spelers[w]; if not is_instance_valid(p): continue
		var in_: bool = w == ik; p.volume_db = lerpf(p.volume_db, -5.0 if in_ else (-13.0 if not w.deur_n else -8.0), 1 - exp(-dt * 6.0)); p.attenuation_filter_cutoff_hz = 20500.0 if in_ else 1500.0; p.attenuation_filter_db = 0.0 if in_ else -30.0
func _maak(w) -> void:
	var i := stand(w); var p := AudioStreamPlayer3D.new(); p.stream = _stream(i); p.unit_size = 7.0; p.max_distance = 45.0; p.max_db = 2.0; p.volume_db = -30.0; p.bus = "Muziek" if AudioServer.get_bus_index("Muziek") >= 0 else "Voertuigen"; w.lijf.add_child(p); p.position = Vector3(0, .9, -.4); p.play(fposmod(klok + i * 11.0, p.stream.get_length())); spelers[w] = p
