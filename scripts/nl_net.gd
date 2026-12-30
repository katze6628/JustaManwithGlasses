extends Node
## Samen spelen. Een speler maakt een kamer en geeft de code door (nl_kamer.gd), of host met een IP-adres (UDP-poort 24565).
## Gedeeld: spelers, meerijden, hun auto's met schade, geluid en lichten, geparkeerde auto's die van hun plek zijn, dagdeel en regen. Nog niet gedeeld: verkeer, fietsers en slachtoffers.
## Elke speler rekent zijn eigen lijf en auto uit en stuurt de stand 30 keer per seconde, met de tijd erbij; de host geeft alles door.
const Kar := preload("res://scripts/karakters.gd"); const VERSIE := 23; const Houding := preload("res://scripts/nl_houding.gd"); const POORT := 24565; const HZ := 30.0; const PLEKKEN := 2      # later omhoog: de rest van de code gaat al uit van een lijst spelers
const Mens := preload("res://scripts/nl_mens.gd")
const Mensen := preload("res://scripts/nl_buurtnet.gd"); var mensen; const Fiets := preload("res://scripts/nl_fiets.gd"); const Kamer := preload("res://scripts/nl_kamer.gd"); var kamer; var code_l: Label; var veld_code: LineEdit; var extra: VBoxContainer; var kopie: Button
var g; var V; var U; var mij := "Jebbe"; var spelers := {}; var acc := 0.0; var eigen_id := 0; var schade_h := 0; var bekend := {}; var paneel: PanelContainer; var veld_naam: LineEdit; var veld_ip: LineEdit; var veld_poort: LineEdit; var status: Label; var knoppen := {}; var plekken := PLEKKEN; var klok := 0.0; var poort := POORT; var weer := -9; var weer_t := 0.0
class Speler:
	var id := 0; var naam := ""; var kar := "jebbe"; var lijf = null; var bord: Label3D; var auto = null; var mee = null; var knal_t := -9.0; var fiets = null; var mes = null; var lem = null; var doek = null; var buf: Array = []; var speel := -1.0; var voor := .06; var zwabber := .01; var fout := Vector2.ZERO; var gezet := Vector2.INF; var doel := {}; var p := Vector2.ZERO; var oud := 0.0; var klaar := false; var schade := {}
var begin_samen := false; var begin_gehad := false; var begin_t := 0.0; var schermloos_begin := false
func start(m) -> void:
	name = "Net"; g = m; V = m.verkeer; U = m.buurt; multiplayer.peer_connected.connect(_erbij); multiplayer.peer_disconnected.connect(_weg); multiplayer.connected_to_server.connect(_verbonden); multiplayer.connection_failed.connect(_mislukt); multiplayer.server_disconnected.connect(func(): _los("De host is gestopt."))
	_menu(); kamer = Kamer.new(); add_child(kamer); kamer.start(self); mensen = Mensen.new(); add_child(mensen); mensen.start(g, self); U.bn = mensen; var cf := ConfigFile.new()
	if cf.load("user://online.cfg") == OK: mij = _net_naam(str(cf.get_value("online", "naam", mij))); veld_naam.text = mij; veld_ip.text = str(cf.get_value("online", "ip", ""))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--poort="): poort = clampi(int(a.get_slice("=", 1)), 1024, 65535); veld_poort.text = str(poort)
		elif a.begins_with("--spelers="): plekken = clampi(int(a.get_slice("=", 1)), 2, 8)
		elif a.begins_with("--naam="): mij = _net_naam(a.get_slice("=", 1)); veld_naam.text = mij
	for a in OS.get_cmdline_user_args():
		if a == "--host": host()
		elif a == "--kamer": kamer.maak()
		elif a.begins_with("--kamer="): kamer.code = kamer.nette_code(a.get_slice("=", 1)); kamer.maak()
		elif a.begins_with("--meedoen="): kamer.doe_mee(a.get_slice("=", 1))
		elif a.begins_with("--verbind="): opnieuw = 10; opnieuw_ip = a.get_slice("=", 1); verbind(opnieuw_ip)
func aan() -> bool: return multiplayer.multiplayer_peer is ENetMultiplayerPeer and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
func is_host() -> bool: return aan() and multiplayer.is_server()
static func _net_naam(s: String) -> String:
	var u := ""
	for c in s.strip_edges().left(16): if c.unicode_at(0) >= 32 and not c in "[]<>\"\\": u += c
	return u if u != "" else "Speler"
# ------------------------------------------------------------------ verbinden
func _maak_host() -> bool:
	_sluit(); var p := ENetMultiplayerPeer.new()
	if p.create_server(poort, plekken - 1) != OK: _zeg("Hosten lukt niet: poort %d is al in gebruik." % poort); return false
	multiplayer.multiplayer_peer = p; _bewaar(); return true
func _maak_gast(ip: String, po: int, lokaal: int) -> bool:
	_sluit(); var p := ENetMultiplayerPeer.new()
	if p.create_client(ip, po, 0, 0, 0, lokaal) != OK: return false
	multiplayer.multiplayer_peer = p; return true
func toon_code(c: String) -> void: code_l.text = c; code_l.visible = c != ""; kopie.visible = c != ""
func host() -> bool:
	kamer.stop(); toon_code(""); _sluit(); var p := ENetMultiplayerPeer.new(); var f := p.create_server(poort, plekken - 1)
	if f != OK: _zeg("Hosten lukt niet: poort %d is al in gebruik." % poort); return false
	multiplayer.multiplayer_peer = p; _zeg("Je host op UDP-poort %d. Wachten op de ander.\nThuisnetwerk: %s\nVia internet: je openbare IP-adres, met de poort doorgestuurd naar deze pc." % [poort, ", ".join(_adressen())]); _bewaar(); return true
func verbind(adres: String) -> bool:
	kamer.stop(); toon_code(""); _sluit(); adres = adres.strip_edges(); var po := poort
	if adres.count(":") == 1: po = clampi(int(adres.get_slice(":", 1)), 1024, 65535); adres = adres.get_slice(":", 0)
	if adres == "": _zeg("Vul het IP-adres van de host in."); return false
	var p := ENetMultiplayerPeer.new(); var f := p.create_client(adres, po)
	if f != OK: _zeg("Dit adres werkt niet."); return false
	multiplayer.multiplayer_peer = p; _zeg("Verbinden met %s ..." % adres); veld_ip.text = adres; _bewaar(); return true
var opnieuw := 0; var opnieuw_ip := ""      # alleen bij starten met --verbind: de host kan dan nog aan het laden zijn
func _mislukt() -> void:
	if kamer.bezig(): kamer.mislukt(); return
	if opnieuw > 0:
		opnieuw -= 1; g.rijder.zeg("De host is er nog niet, ik probeer het opnieuw ...", 4.0); get_tree().create_timer(1.5, true).timeout.connect(func(): if not aan(): verbind(opnieuw_ip)); return
	_los("Geen verbinding. Klopt het IP-adres, en staat UDP-poort %d open bij de host?" % poort)
func stop() -> void: opnieuw = 0; kamer.stop(); toon_code(""); _los("Niet verbonden.")
func _los(s: String) -> void: _sluit(); _zeg(s); g.rijder.zeg(s.get_slice("\n", 0), 4.0)
func _sluit() -> void:
	for i in spelers.keys(): _ruim(i)
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer: multiplayer.multiplayer_peer.close()
	mensen.leeg(); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); schade_h = 0; weer = -9
func _adressen() -> Array:
	var u := []
	for a in IP.get_local_addresses(): if a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32)): u.append(a)
	return u if u.size() else ["onbekend"]
func _bewaar() -> void:
	if preload("res://scripts/instellingen.gd").helft() >= 0: return      # proef op 1 pc: je eigen naam en IP blijven staan
	var c := ConfigFile.new(); c.set_value("online", "naam", mij); c.set_value("online", "ip", veld_ip.text); c.save("user://online.cfg")
func _geen_rem(id: int) -> void:
	## ENet gooit bij een schommelende verbinding zelf seconden lang berichten weg. Voor een spel met kleine berichten is dat erger dan de kwaal
	var p = multiplayer.multiplayer_peer
	if p is ENetMultiplayerPeer and p.get_peer(id): p.get_peer(id).throttle_configure(5000, 32, 0)
func _verbonden() -> void: _geen_rem(1); kamer.verbonden(); hallo.rpc_id(1, VERSIE, mij, g.karakter)
func _erbij(id: int) -> void:
	_geen_rem(id)
	if multiplayer.is_server():      # wie zich niet binnen 5 seconden netjes meldt, gaat eruit
		get_tree().create_timer(5.0).timeout.connect(func(): if is_host() and not spelers.has(id) and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id))
func _weg(id: int) -> void:
	if spelers.has(id): g.rijder.zeg("%s is weg." % spelers[id].naam, 4.0); _ruim(id); _lijst()
@rpc("any_peer", "call_remote", "reliable") func hallo(versie: int, naam: String, kar := "jebbe") -> void:
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	if spelers.has(id): return
	if versie != VERSIE: nee.rpc_id(id, "Jullie spelversies verschillen. Haal allebei de nieuwste versie op."); get_tree().create_timer(.5).timeout.connect(func(): if is_host() and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id)); return
	naam = _net_naam(naam); kar = Kar.goed(kar); var jp: Vector3 = g.jebbe.position; var anderen := {1: [mij, g.karakter]}
	for i in spelers: anderen[i] = [spelers[i].naam, spelers[i].kar]
	welkom.rpc_id(id, anderen, Vector2(jp.x + 1.4, jp.z + .8), g.dag.stand(), g.wereld.genomen.keys())
	for i in spelers: nieuw.rpc_id(i, id, naam, kar)
	mensen.opnieuw(); _maak(id, naam, kar); g.rijder.zeg("%s doet mee." % naam, 4.0); schade_h = 0; _losse_autos(id); _lijst()
	begin_samen = Time.get_ticks_msec() < 900000 and not g.rijder.auto      # wie al lang bezig is wordt niet midden in iets weggehaald
@rpc("authority", "call_remote", "reliable") func nee(waarom: String) -> void: _los(waarom.left(200))
@rpc("authority", "call_remote", "reliable") func welkom(anderen: Dictionary, plek: Vector2, lucht_: Array, weg: Array) -> void:
	for i in anderen: if anderen[i] is Array and anderen[i].size() == 2: _maak(int(i), _net_naam(str(anderen[i][0])), Kar.goed(anderen[i][1]))
	g.dag.lees(lucht_); _haal_weg(weg)
	if g.rijder.auto: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
	if g.rijder.mee: g.rijder.mee_uit(true)
	g.wereld.tik(Vector3(plek.x, 0, plek.y), true); g.jebbe.plaats(g.wereld.duw_uit(Vector3(plek.x, 0, plek.y), .3), g.jebbe.yaw); g.vorig_p = Vector3.INF; g.cpos = g.jebbe.position + Vector3(0, 1.45, 0); schade_h = 0; paneel.visible = false; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; g.rijder.zeg("Je speelt samen met %s." % ", ".join(spelers.values().map(func(s): return s.naam)), 5.0); _lijst(); begin_samen = true
@rpc("authority", "call_remote", "reliable") func nieuw(id: int, naam: String, kar: String) -> void: _maak(id, _net_naam(naam), Kar.goed(kar)); mensen.opnieuw(); g.rijder.zeg("%s doet mee." % _net_naam(naam), 4.0); schade_h = 0; _lijst()
func karakter_ook() -> void: if aan(): ander_karakter.rpc(g.karakter)
@rpc("any_peer", "call_remote", "reliable") func ander_karakter(k: String) -> void:
	var s: Speler = spelers.get(multiplayer.get_remote_sender_id())
	if not s or s.kar == Kar.goed(k): return
	s.kar = Kar.goed(k); var o = s.lijf; s.lijf = _lijf(s); s.lijf.p = o.p; s.lijf.dir = o.dir; s.lijf.klok = o.klok; o.n.queue_free()
	for w in V.wagens:      # zit hij in een auto, dan daar ook opnieuw
		if w.chauf_van == s.id and w.chauf: w.chauf.queue_free(); w.chauf = null; w.chauf_van = 0
		if w.mee_van == s.id and w.mee_m: w.mee_m.queue_free(); w.mee_m = null; w.mee_van = 0
func _lijf(s: Speler): var l = U._maak_loper(s.kar, s.id % 1000, ""); l.vast = true; l.n.visible = false; return l
func _maak(id: int, naam: String, kar := "jebbe") -> void:
	if spelers.has(id) or spelers.size() >= 8: return
	var s := Speler.new(); s.id = id; s.naam = naam; s.kar = kar; spelers[id] = s; s.lijf = _lijf(s); s.bord = Label3D.new(); s.bord.text = naam; s.bord.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.bord.pixel_size = .0022; s.bord.font_size = 48; s.bord.outline_size = 12; s.bord.modulate = Color(1, 1, 1, .8); add_child(s.bord)
func _ruim(id: int) -> void:
	var s: Speler = spelers[id]; spelers.erase(id); if s.fiets: s.fiets.queue_free(); s.fiets = null
	if is_instance_valid(s.lijf.n): s.lijf.n.queue_free()
	s.bord.queue_free()
	if s.auto and s.auto in V.wagens: _laat_los(s.auto)
func _laat_los(w) -> void:
	if w == g.rijder.auto: return      # inmiddels zit ik er zelf achter het stuur
	w.op_afstand = false; w.bestuurd = false; w.speler = false; w.kapot_t = 9.0
func bestuurder(w):
	## welke andere speler rijdt deze auto? of niets
	for i in spelers: if spelers[i].auto == w: return spelers[i]
	return null
func meerijder(w):
	for i in spelers: if spelers[i].mee == w: return spelers[i]
	return null
# ------------------------------------------------------------------ standen
func in_begin() -> bool: return g.spel and g.spel.film.bezig and g.spel.film.naam == "intro"
func _begin() -> void:
	## het begin met zijn tweeën: allebei zien ze Jebbe en Juan elkaar vinden. Een keer per sessie, ook als de verbinding even wegvalt
	if g.spel == null or g.spel.film.bezig or not (schermloos_begin or DisplayServer.get_name() != "headless" and not "-s" in OS.get_cmdline_args()): return
	begin_samen = false
	if begin_gehad or spelers.is_empty(): return
	begin_gehad = true; paneel.visible = false; preload("res://scripts/nl_intro.gd").start(g, true, Vector3.INF)
func tik(dt: float) -> void:
	klok += dt; mensen.tik(dt)
	if begin_samen: begin_t += dt      # eerst even over en weer sturen waar we staan
	if begin_samen and begin_t > 1.0: _begin()
	if not g.sfx.door.is_valid() and g.spel and g.spel.overal: g.sfx.door = klank_door; g.spel.overal.door = spat_door
	if not aan(): return
	acc += dt
	if acc >= 1.0 / HZ and (is_host() or spelers.size() > 0):
		acc = fmod(acc, 1.0 / HZ)
		if in_begin(): return      # de film speelt in het bos: de ander ziet mij gewoon staan waar ik stond
		_stuur()
		weer_t -= 1.0 / HZ
		if is_host() and (weer != g.dag.weer or weer_t <= 0.0 or g.dag.spoel > 0.0 and weer_t < 4.8): weer = g.dag.weer; weer_t = 5.0; lucht.rpc(g.dag.stand())
	for i in spelers: _beweeg(spelers[i], dt)
	wijzer.queue_redraw()
func _stuur() -> void:
	var w = g.rijder.auto; var j = g.jebbe
	if w:
		if w.net_id == 0: w.net_id = _nieuw_id(w)
		stand_auto.rpc(klok, w.net_id, w.t, w.kent, w.kleur, w.pos, w.fwd, w.vel, w.gw, w.stuur, (1 if w.rem > .1 else 0) | (2 if w.hand else 0) | (4 if w.knip_e < 0 else 0) | (8 if w.knip_e > 0 else 0), w.toeren if w.draait else 0.0)
	elif g.rijder.mee and g.rijder.mee.net_id: stand_mee.rpc(g.rijder.mee.net_id)
	else: stand_voet.rpc(klok, Vector2(j.position.x, j.position.z), j.yaw, Vector2(j.last_v.x, j.last_v.z), _houd_code(), Houding.pak(j) if spelers.values().any(func(q): return q.p.distance_to(Vector2(j.position.x, j.position.z)) < 60.0) else PackedByteArray(), _vlag())
	_duwen()
	for q in V.wagens:      # schade alleen als er iets veranderd is, ook van een auto die ik achterliet
		if q.net_id == 0 or q.op_afstand or (q.zacht and q.zacht.actief): continue
		var h := hash([q.weg, q.ruit, q.sterren.size(), q.klep, q.wiel_weg, q.dp, q.dk, q.zacht.D if q.zacht else 0])
		if (q.zacht or q.dp.size()) and q.get_meta("net_h", 0) != h or schade_h == 0 and (q.zacht or q.dp.size()): q.set_meta("net_h", h); schade.rpc(q.net_id, _pak(q))
	schade_h = 1
func _vlag() -> int:
	## 1 mes in de hand, 2 vuist dicht, 4 doek in de hand; daarboven hoe bebloed het mes is
	var w = g.spel.geweld; return (1 if w.mes.visible else 0) | (2 if g.jebbe.handen[1].visible else 0) | (4 if w.doekje.visible else 0) | int(clampf(w.bebloed, 0, 1) * 15.0) << 4
func _houd_code() -> int:
	## 0 gewoon, 1 ligt, 2 in de winkelwagen, 3 op de fiets, 4 geknield bij iemand, 5 worstelt met een doek
	if g.jebbe.ligt(): return 1
	if g.spel.kar.rit(): return 2
	if g.spel.fiets.rit: return 3
	if g.spel.geweld.werk: return 4
	return 5 if g.spel.geweld.doek else 0
func _duwen() -> void:
	## auto's die ik geraakt, weggeduwd of achtergelaten heb: de ander ziet ze op dezelfde plek. Wie er het laatst aan zat, is de baas over de plek
	var ik = g.rijder.auto
	for w in V.wagens:
		if not w.los or w.op_afstand or w == g.rijder.mee: continue
		if w == ik: w.eigen = true; w.los_p = Vector2.INF; continue
		if w.net_id == 0: w.net_id = _nieuw_id(w); w.eigen = true; geparkeerd.rpc(w.net_id, w.t, w.kent, w.kleur, w.pos, w.fwd)
		if not w.eigen and ik and w.vel.length() > .15 and w.pos.distance_to(ik.pos) < 7.0: w.eigen = true
		if not w.eigen: continue
		if w.los_p == Vector2.INF or w.los_p.distance_to(w.pos) > .02: w.los_n = 14
		if w.los_n > 0: w.los_n -= 1; w.los_p = w.pos; stand_los.rpc(w.net_id, w.pos, w.fwd, w.vel, w.gw)
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand_los(nid: int, p: Vector2, fwd: Vector2, v: Vector2, gw: float) -> void:
	if not spelers.has(multiplayer.get_remote_sender_id()) or not _ok(p) or not _ok(fwd) or not _ok(v) or not is_finite(gw) or fwd.length() < .1: return
	for w in V.wagens:
		if w.net_id != nid: continue
		if w == g.rijder.auto or w.op_afstand or (w.zacht and w.zacht.actief): return
		w.eigen = false; w.pos = p if w.pos.distance_to(p) > 1.5 else w.pos.lerp(p, .4); w.fwd = fwd.normalized(); w.vel = v.limit_length(60.0); w.gw = clampf(gw, -12, 12); w.v = w.vel.dot(w.fwd); V.botsen._na(w); return
@rpc("any_peer", "call_remote", "reliable") func radio(nid: int, i: int) -> void:
	if spelers.has(multiplayer.get_remote_sender_id()): for w in V.wagens: if w.net_id == nid: g.spel.radio.zet(w, i)
func ambu(w, br = null) -> void:
	if w.net_id == 0: w.net_id = _nieuw_id(w); w.eigen = true; geparkeerd.rpc(w.net_id, w.t, w.kent, w.kleur, w.midden(), w.fwd)
	stand_los.rpc(w.net_id, w.midden(), w.fwd, w.fwd * w.v, 0.0); var z = w.lijf.get_node_or_null("zwaai"); if z: ambu_stand.rpc(w.net_id, z.aan, z.geluid, z.open_d > .5, Vector4(br.global_position.x, br.global_position.y, br.global_position.z, br.rotation.y) if br else Vector4.INF)
func ambu_weg(w) -> void: if w.net_id: ambu_klaar.rpc(w.net_id)
@rpc("any_peer", "call_remote", "unreliable_ordered") func ambu_stand(nid: int, aan_: bool, geluid: bool, open: bool, br: Vector4) -> void:
	if not spelers.has(multiplayer.get_remote_sender_id()): return
	for w in V.wagens: if w.net_id == nid: var z = w.lijf.get_node_or_null("zwaai"); if z: z.aan = aan_; z.geluid = geluid; z.open_d = 1.0 if open else 0.0; g.spel.ambu.gast_brancard(w, br)
@rpc("any_peer", "call_remote", "reliable") func ambu_klaar(nid: int) -> void:
	if not spelers.has(multiplayer.get_remote_sender_id()): return
	for w in V.wagens.duplicate(): if w.net_id == nid and w != g.rijder.auto and w.lijf.get_node_or_null("zwaai"): g.spel.ambu.gast_brancard(w, Vector4.INF); V._weg(w)
func _nieuw_id(w) -> int: return hash([multiplayer.get_unique_id(), w.id, Time.get_ticks_usec()]) & 0x7fffffff | 1
func _losse_autos(id: int) -> void:
	## auto's die al van hun plek zijn, voor wie later binnenkomt
	for w in V.wagens:
		if w.los and not w.op_afstand and w != g.rijder.auto:
			if w.net_id == 0: w.net_id = _nieuw_id(w)
			geparkeerd.rpc_id(id, w.net_id, w.t, w.kent, w.kleur, w.pos, w.fwd)
			if w.zacht or w.dp.size(): schade.rpc_id(id, w.net_id, _pak(w))
static func _ok(p: Vector2) -> bool: return p.is_finite() and absf(p.x) < 1e6 and absf(p.y) < 1e6
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand_voet(ts: float, p: Vector2, yaw: float, v: Vector2, hc: int, ps: PackedByteArray, vl: int) -> void:
	var s: Speler = spelers.get(multiplayer.get_remote_sender_id())
	if not s or not _ok(p) or not _ok(v) or not is_finite(yaw) or not is_finite(ts): return
	if s.auto or s.mee: s.buf.clear()
	if s.auto: _laat_los(s.auto); s.auto = null
	if s.mee: s.mee = null; s.p = p; g.rijder.zeg("%s stapt uit." % s.naam, 2.0)
	s.doel = {"p": p, "yaw": yaw, "v": v.limit_length(12.0), "hc": clampi(hc, 0, 5), "ligt": hc == 1, "t": klok, "ps": ps if Houding.goed(ps) else PackedByteArray(), "vl": vl}; _erin(s, ts, s.doel); if not s.klaar: s.klaar = true; s.p = p
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand_auto(ts: float, nid: int, t: int, kent: int, kleur: Color, p: Vector2, fwd: Vector2, v: Vector2, gw: float, stuur: float, vl: int, toer: float) -> void:
	var s: Speler = spelers.get(multiplayer.get_remote_sender_id())
	if not s or not _ok(p) or not _ok(v) or not _ok(fwd) or not is_finite(gw) or not is_finite(stuur) or not is_finite(toer) or not is_finite(ts): return
	var w = _auto(nid, t, kent, kleur, p, fwd)
	if w == g.rijder.auto:      # allebei tegelijk op dezelfde bestuurdersstoel: de speler met het laagste nummer rijdt, de ander schuift door
		if multiplayer.get_unique_id() < s.id: return
		g.rijder.auto = null; w.speler = false; g.rijder.start_t = -1.0; g.rijder.opnieuw = false; s.buf.clear(); s.gezet = Vector2.INF; s.auto = w; w.op_afstand = true; g.rijder.meerijden(w)
	s.mee = null
	if s.auto != w:
		s.buf.clear(); s.gezet = Vector2.INF; s.fout = Vector2.ZERO
		if s.auto: _laat_los(s.auto)
		s.auto = w; w.op_afstand = true; w.bestuurd = true; w.speler = false; w.eigen = false
	elif s.doel.has("gw") and (v - s.doel.v).length() > 3.0 and klok - s.knal_t > .7 and not (w.zacht and w.zacht.actief):      # hij botst: dat hoor je, en als je ernaast zit voel je het
		s.knal_t = klok; var dv: Vector2 = v - s.doel.v; g.rijder._knal(w, Vector3(p.x, .6, p.y) - Vector3(dv.x, 0, dv.y).normalized() * 1.8, dv.normalized(), minf(dv.length(), 25.0), "auto")
	s.klaar = true; s.p = p; s.doel = {"p": p, "f": fwd.normalized() if fwd.length() > .1 else Vector2(0, -1), "v": v.limit_length(90.0), "gw": clampf(gw, -12, 12), "st": clampf(stuur, -.8, .8), "vl": vl, "tr": clampf(toer, 0, 9000), "t": klok}; _erin(s, ts, s.doel)
# Berichten komen nooit precies op tijd. Zelf doorrekenen naar "nu" en steeds verbeteren geeft schokken, vooral bij remmen.
# Daarom krijgt elke stand de tijd van de afzender mee en spelen we de beweging af met een kleine, vaste achterstand: vloeiend tussen twee bekende standen in.
func _erin(s: Speler, ts: float, d: Dictionary) -> void:
	if s.buf.size() and ts <= s.buf[-1][0]:
		if ts > s.buf[-1][0] - 2.0: return      # te laat, haalt niets meer uit
		s.buf.clear()
	if s.buf.is_empty(): s.speel = ts - s.voor
	s.buf.append([ts, d])
	if s.buf.size() > 40: s.buf.pop_front()
	var lood := ts - s.speel; s.zwabber = lerpf(s.zwabber, absf(lood - s.voor), .06); s.voor = lerpf(s.voor, lood, .06)
static func _hoek(d: Dictionary) -> Vector2: return d.f if d.has("f") else Vector2(-sin(d.yaw), -cos(d.yaw))
func _afspelen(s: Speler, dt: float) -> Dictionary:
	## de stand op het afspeelmoment. De afspeelklok loopt onmerkbaar sneller of langzamer om de achterstand passend te houden
	var wil := clampf(1.0 / HZ + .012 + s.zwabber * 2.6, .045, .30); s.speel += dt * (1.0 + clampf((s.voor - wil) * 1.5, -.12, .12)); s.voor -= dt * clampf((s.voor - wil) * 1.5, -.12, .12)
	if s.buf[-1][0] - s.speel > 1.0 or s.speel - s.buf[-1][0] > 3.0: s.speel = s.buf[-1][0] - wil; s.voor = wil
	while s.buf.size() > 2 and s.buf[1][0] <= s.speel: s.buf.pop_front()
	var A: Array = s.buf[0]; var B: Array = s.buf[mini(1, s.buf.size() - 1)]; var a: Dictionary = A[1]; var b: Dictionary = B[1]; var T: float = B[0] - A[0]
	if T <= 0.0 or T > .6: return {"p": b.p, "v": b.v, "f": _hoek(b), "a": 0.0, "gw": b.get("gw", 0.0), "d": b}
	var ac: Vector2 = (b.v - a.v) / T
	if s.speel >= B[0]:      # even niets binnen: heel kort doorrollen met dezelfde vertraging, maar nooit achteruit
		var u := minf(s.speel - B[0], .25); var stop: float = clampf(b.v.length() / maxf(.01, -ac.dot(b.v.normalized())), 0.0, 9.0) if ac.dot(b.v) < 0 else 9.0; var u2 := minf(u, stop)
		return {"p": b.p + b.v * u2 + ac * .5 * u2 * u2, "v": b.v + ac * u2, "f": _hoek(b).rotated(b.get("gw", 0.0) * u), "a": ac.dot(_hoek(b)), "gw": b.get("gw", 0.0), "d": b}
	var x: float = clampf((s.speel - A[0]) / T, 0, 1); var x2 := x * x; var x3 := x2 * x; var fa := _hoek(a); var fb := _hoek(b); var p: Vector2 = a.p * (2 * x3 - 3 * x2 + 1) + a.v * T * (x3 - 2 * x2 + x) + b.p * (3 * x2 - 2 * x3) + b.v * T * (x3 - x2)
	if a.p.distance_to(b.p) > 90.0 * T + 1.0: p = b.p      # verplaatst, niet gereden
	return {"p": p, "v": a.v.lerp(b.v, x), "f": fa.rotated(fa.angle_to(fb) * x), "a": ac.dot(fa), "gw": lerpf(a.get("gw", 0.0), b.get("gw", 0.0), x), "d": b if x > .5 else a}
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand_mee(nid: int) -> void:
	var s: Speler = spelers.get(multiplayer.get_remote_sender_id())
	if not s: return
	s.buf.clear()
	if s.auto: _laat_los(s.auto); s.auto = null
	for w in V.wagens:
		if w.net_id != nid: continue
		if s.mee != w:
			s.mee = w
			if w == g.rijder.auto: g.rijder.zeg("%s zit naast je." % s.naam, 3.0); g.sfx.speel("deur", g.jebbe.position, -3)
			elif w == g.rijder.mee and s.id < multiplayer.get_unique_id(): g.rijder.mee_uit(true); g.rijder.zeg("Die stoel is al bezet.", 2.0)
		s.klaar = true; s.p = w.pos; s.doel = {"t": klok, "p": w.pos, "v": Vector2.ZERO}; return
func toeter_ook(w) -> void: if aan() and w.net_id: toeter.rpc(w.net_id)
@rpc("any_peer", "call_remote", "unreliable") func toeter(nid: int) -> void:
	if spelers.has(multiplayer.get_remote_sender_id()): for w in V.wagens: if w.net_id == nid: V.toet(w); return
@rpc("any_peer", "call_remote", "reliable") func geparkeerd(nid: int, t: int, kent: int, kleur: Color, p: Vector2, fwd: Vector2) -> void:
	if spelers.has(multiplayer.get_remote_sender_id()) and _ok(p) and _ok(fwd): _auto(nid, t, kent, kleur, p, fwd)
@rpc("any_peer", "call_remote", "reliable") func schade(nid: int, d: Dictionary) -> void:
	if not spelers.has(multiplayer.get_remote_sender_id()): return
	for w in V.wagens: if w.net_id == nid: _pak_uit(w, d); return
@rpc("authority", "call_remote", "reliable") func lucht(s: Array) -> void: if not in_begin(): g.dag.lees(s)
func _auto(nid: int, t: int, kent: int, kleur: Color, p: Vector2, fwd: Vector2):
	for w in V.wagens: if w.net_id == nid: return w
	for w in V.wagens:      # allebei tegelijk dezelfde auto gepakt: het blijft een auto, met het nummer van de speler met het laagste nummer
		if w.los and w.t == t and w.pos.distance_to(p) < 1.0 and (w == g.rijder.auto or w.net_id == 0):
			if w.net_id == 0 or multiplayer.get_remote_sender_id() < multiplayer.get_unique_id(): w.net_id = nid
			return w
	t = clampi(t, 0, 4); fwd = fwd.normalized() if fwd.length() > .1 else Vector2(0, -1)
	g.wereld.genomen[Vector2i(roundi(p.x * 2), roundi(p.y * 2))] = 1      # ook als dit stuk straat hier nog niet geladen is
	# stond deze auto hier nog geparkeerd? dan is het dezelfde
	for b in g.wereld.autos:
		var r: Dictionary = g.wereld.autos[b]
		if r.t == t and Vector2(r.p.x, r.p.z).distance_to(p) < 1.5: g.wereld.haal_weg(r); break
	var w = V.uit_parkeervak({"p": Vector3(p.x, 0, p.y), "yaw": atan2(-fwd.x, -fwd.y), "t": t, "c": kleur, "k": posmod(kent, 8), "nodes": [], "v": {"d": []}, "box": AABB()}); w.net_id = nid; return w
func _haal_weg(l: Array) -> void:
	for k in l.slice(0, 500):
		if k is Vector2i:
			g.wereld.genomen[k] = 1
			for b in g.wereld.autos.keys(): var r: Dictionary = g.wereld.autos[b]; if Vector2i(roundi(r.p.x * 2), roundi(r.p.z * 2)) == k: g.wereld.haal_weg(r)
func _pak(w) -> Dictionary:
	## vervorming in centimeters als bytes: 405 bytes per auto
	var b := PackedByteArray()
	if w.zacht: for v in w.zacht.D: for k in 3: b.append(clampi(roundi(v[k] * 100.0) + 128, 0, 255))
	return {"d": b, "w": w.weg, "r": w.ruit, "s": w.sterren, "k": w.klep, "ww": w.wiel_weg, "wu": w.wieluit, "dp": w.dp, "dk": w.dk, "st": w.stoom, "l": w.licht_kapot, "ko": w.kort, "m": w.motor}
func _pak_uit(w, d: Dictionary) -> void:
	var B = V.botsen; var by = d.get("d"); var nieuw_weg: int = int(d.get("w", 0)) & 0x1fe
	if by is PackedByteArray and by.size() == 405:
		if not w.zacht: w.zacht = B.Zacht.new(w)
		if w.zacht.actief: return
		for i in 135: w.zacht.D[i] = Vector3(by[i * 3] - 128, by[i * 3 + 1] - 128, by[i * 3 + 2] - 128) * .01
	var lijst := func(n: String, len_: int, oud: Array) -> Array: var q = d.get(n); return q if q is Array and q.size() == len_ and typeof(q[0]) == typeof(oud[0]) else oud
	w.ruit = lijst.call("r", 3, w.ruit); w.kort = lijst.call("ko", 4, w.kort); w.wieluit = lijst.call("wu", 4, w.wieluit); w.licht_kapot = lijst.call("l", 2, w.licht_kapot); var ww: Array = lijst.call("ww", 4, w.wiel_weg); w.klep = clampf(float(d.get("k", 0)), 0, .5); w.motor = clampf(float(d.get("m", 1)), 0, 1); w.stoom = bool(d.get("st", false))
	for n in [["s", 5, "sterren"], ["dp", 12, "dp"], ["dk", 12, "dk"]]:
		var q = d.get(n[0]); if q is Array and q.size() <= n[1] and q.all(func(x): return x is Vector4 and x.is_finite()): w.set(n[2], q.duplicate())
	if w.dp.size() != w.dk.size(): w.dp = []; w.dk = []
	for i in range(1, 9): if (nieuw_weg >> i) & 1: B.los_deel(w, i)
	for i in 4: if ww[i] and not w.wiel_weg[i]: B.wiel_af(w, i)
	B.verf(w)
# ------------------------------------------------------------------ de ander in beeld
func _beweeg(s: Speler, dt: float) -> void:
	if not s.klaar: return
	var L = s.lijf
	s.bord.visible = s.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) < 22.0 and not (g.rijder.mee and s.auto == g.rijder.mee) and not (g.rijder.auto and s.mee == g.rijder.auto)
	if s.mee:
		L.n.visible = false; s.p = s.mee.pos; s.bord.position = Vector3(s.mee.pos.x, s.mee.M.h + .85, s.mee.pos.y)
		if not s.mee in V.wagens: s.mee = null
		return
	if s.auto:
		var w = s.auto; L.n.visible = false; s.p = w.pos; s.bord.position = Vector3(w.pos.x, w.M.h + .55, w.pos.y)
		if not w in V.wagens: s.auto = null; return
		if w.zacht and w.zacht.actief: return
		if s.buf.is_empty(): return
		var q := _afspelen(s, dt); var d: Dictionary = q.d
		# heeft mijn eigen auto hem hier een duw gegeven, dan loopt dat verschil rustig weg in plaats van terug te springen
		if s.gezet != Vector2.INF: s.fout += w.pos - s.gezet
		s.fout = Vector2.ZERO if s.fout.length() > 4.0 else s.fout * exp(-dt * 5.0)
		w.vel = q.v; w.gw = q.gw; w.gier = q.gw; w.pos = q.p + s.fout; s.gezet = w.pos; w.fwd = q.f.normalized(); w.stuur = lerpf(w.stuur, d.st, 1 - exp(-dt * 14)); w.v = w.vel.dot(w.fwd); w.a = lerpf(w.a, clampf(q.a, -14, 9), 1 - exp(-dt * 14)); w.rem = 1.0 if d.vl & 1 else 0.0; w.hand = d.vl & 2 != 0; w.toeren = lerpf(w.toeren, d.tr, 1 - exp(-dt * 14)); w.draait = d.tr > 100.0; var ke: int = -1 if d.vl & 4 else (1 if d.vl & 8 else 0); w.knip_t = w.knip_t if w.knip_e == ke else 0.0; w.knip_e = ke; w.naar = clampi(1 + int(w.v / 8.0), 1, 5) if w.v > -.5 else -1; V.botsen._na(w); w.geschrokken = false; return
	if s.buf.is_empty(): return
	var q := _afspelen(s, dt); var d: Dictionary = q.d; s.p = q.p; L.p = s.p; var v: Vector2 = q.v; L.v = v.length(); L.klok += dt; L.af = s.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)); var f: Vector2 = q.f; L.dir = L.dir.rotated(L.dir.angle_to(f) * (1 - exp(-dt * 12))).normalized(); L.n.visible = true
	var hc: int = d.get("hc", 0); _op_fiets(s, hc == 3, dt)
	if hc == 2 or hc == 3: L.n.visible = false; s.bord.position = Vector3(s.p.x, U.Wereld.hoogte(Vector3(s.p.x, 0, s.p.y)) + 1.95, s.p.y); return
	if (d.ps as PackedByteArray).size():      # precies zijn eigen houding: lopen, slaan, snijden, vallen
		var m = L.mens; m.afstand(L.af); m.ogen(dt); m.greep(d.vl & 2 != 0); L.h = U.Wereld.hoogte(Vector3(s.p.x, 0, s.p.y)); L.n.position = Vector3(s.p.x, L.h, s.p.y); L.n.rotation = Vector3(0, atan2(-L.dir.x, -L.dir.y), 0); Houding.neem(m, d.ps, 1.0 - exp(-dt * 26.0)); _spullen(s, d.vl); s.bord.position = L.n.position + Vector3(0, 2.0 if hc != 1 else .8, 0); return
	_spullen(s, d.vl)
	if hc == 1: L.v = 0.0; L.deel["schrik"] = .8
	L.deel["buig"] = lerpf(L.deel.get("buig", 0.0), 1.0 if hc == 4 else 0.0, 1 - exp(-dt * 7.0)); L.deel["graai"] = lerpf(L.deel.get("graai", 0.0), .6 if hc == 5 else 0.0, 1 - exp(-dt * 7.0)); if hc == 4: L.v = 0.0
	U._houding(L, dt); L.n.position = Vector3(s.p.x, U.Wereld.hoogte(Vector3(s.p.x, 0, s.p.y)), s.p.y); L.n.rotation = Vector3(-PI / 2 if d.ligt else 0.0, atan2(-L.dir.x, -L.dir.y), 0); s.bord.position = L.n.position + Vector3(0, 2.0 if not d.ligt else .8, 0)
func _spullen(s: Speler, vl: int) -> void:
	## wat heeft de ander in zijn hand
	var w = g.spel.geweld; var L = s.lijf; var mes: bool = vl & 1 != 0; var dk: bool = vl & 4 != 0
	if mes and s.mes == null: s.mes = w.mes.duplicate(); L.n.add_child(s.mes); s.mes.top_level = true; s.lem = w.lem.duplicate(); (s.mes.get_child(0) as MeshInstance3D).material_override = s.lem
	if dk and s.doek == null: s.doek = w.doekje.duplicate(); L.n.add_child(s.doek)
	var m = L.mens; var hand: Vector3 = m.loc[10] * m.maat; var onder: Vector3 = (m.loc[10] - m.loc[9]).normalized()
	if s.mes: s.mes.visible = mes
	if s.doek: s.doek.visible = dk; s.doek.position = hand + onder * .09
	if not mes: return
	var bl := (vl >> 4 & 15) / 15.0; s.lem.albedo_color = Color(.58, .58, .60).lerp(Color(.30, .012, .010), minf(bl, .92)); s.lem.metallic = lerpf(.6, .1, bl)
	var T: Transform3D = L.n.global_transform; var o2: Vector3 = T.basis * onder; var voor: Vector3 = -T.basis.z; var ri := (o2 * .8 + voor * .7).normalized(); if s.doel.get("hc", 0) == 4: ri = (Vector3(0, -.75, 0) + voor * .5).normalized()
	s.mes.global_position = T * hand + o2 * .075; s.mes.global_basis = Basis.looking_at(ri, Vector3.UP if absf(ri.y) < .95 else voor)
# ------------------------------------------------------------------ wat je de ander hoort doen
var _binnen := false; var _tel := 0; var _tel_t := 0.0
func _doet_iets(p: Vector3) -> bool:
	if _binnen or not aan() or spelers.is_empty(): return false
	var j = g.jebbe; var w = g.spel.geweld; if p.distance_to(j.position) > 3.6 or not (w.werk != null or w.doek != null or w.slag != null or w.mes_uit or w.strijd > 0.0 or j.state == j.S.AANVAL): return false
	if klok - _tel_t > .5: _tel_t = klok; _tel = 0
	_tel += 1; return _tel < 14
func klank_door(n: String, p: Vector3, vol: float, toon: float) -> void: if _doet_iets(p): klank.rpc(n, p, vol, toon)
func spat_door(p: Vector3, k: Color, n: int, kracht: float, dik: float) -> void: if _doet_iets(p): spat.rpc(p, k, n, kracht, dik)
func gil(q, n: String, vol: float, toon := 1.0) -> void: if aan() and spelers.size() and q.get("nid") and not _binnen: gil_ook.rpc(q.nid, n, vol, toon)
func straal(q, duur: float) -> void: if aan() and spelers.size() and q.get("nid") and not _binnen: straal_ook.rpc(q.nid, duur)
func _lijf_nid(nid: int):
	for s in U.slacht: if s.nid == nid and nid != 0: return s
	return null
@rpc("any_peer", "call_remote", "unreliable") func klank(n: String, p: Vector3, vol: float, toon: float) -> void:
	if not spelers.has(multiplayer.get_remote_sender_id()) or not g.sfx.st.has(n) or not p.is_finite() or not is_finite(vol) or not is_finite(toon): return
	_binnen = true; g.sfx.speel(n, p, clampf(vol, -60, 8), clampf(toon, .3, 3.0)); _binnen = false
@rpc("any_peer", "call_remote", "unreliable") func spat(p: Vector3, k: Color, n: int, kracht: float, dik: float) -> void:
	if not spelers.has(multiplayer.get_remote_sender_id()) or not p.is_finite() or not is_finite(kracht) or not is_finite(dik): return
	_binnen = true; g.spel.overal.spat(p, k, clampi(n, 1, 90), clampf(kracht, 0, 5), clampf(dik, .001, .03)); _binnen = false
@rpc("any_peer", "call_remote", "reliable") func gil_ook(nid: int, n: String, vol: float, toon: float) -> void:
	var q = _lijf_nid(nid); if q == null or not spelers.has(multiplayer.get_remote_sender_id()) or not n.is_valid_filename() or not is_finite(vol) or not is_finite(toon): return
	U.Stem.speel(n, q, .5, clampf(vol, -40, 8), clampf(toon, .5, 2.0))
@rpc("any_peer", "call_remote", "reliable") func straal_ook(nid: int, duur: float) -> void:
	var q = _lijf_nid(nid); if q == null or not spelers.has(multiplayer.get_remote_sender_id()) or not is_finite(duur): return
	_binnen = true; g.spel.geweld._straal(q, clampf(duur, 0, 10)); _binnen = false
func _op_fiets(s: Speler, aan_: bool, dt: float) -> void:
	## de ander rijdt op een gestolen fiets
	if not aan_: if s.fiets: s.fiets.queue_free(); s.fiets = null
	if not aan_: return
	if s.fiets == null: s.fiets = Fiets.new(); U.add_child(s.fiets); s.fiets.maak("daan", 7); var m = s.fiets.mens; s.fiets.remove_child(m); m.queue_free(); m = Mens.new(); s.fiets.add_child(m); s.fiets.mens = m; m.maak(s.kar, Color(.2, .2, .2), 0.0, Color.WHITE); m.greep(true); s.fiets._zad()
	var x = s.fiets; var L = s.lijf; x.wiel += L.v * dt / Fiets.WR; x.trap += L.v * dt / 4.9 * TAU; x.werk = 1.0; x.klok += dt; x.hel = 0.0; x.zit = 1.0; x.rotation = Vector3.ZERO; x.position = Vector3(s.p.x, U.Wereld.hoogte(Vector3(s.p.x, 0, s.p.y)), s.p.y); x.zet(true); x.rotation = Vector3(0, atan2(-L.dir.x, -L.dir.y), 0)
var wijzer: Control
func _wijzer() -> void:
	## waar is de ander? In beeld: naam en afstand erboven. Uit beeld: een pijl aan de rand
	if not aan(): return
	var r := wijzer.size; var ft := ThemeDB.fallback_font; var ik := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for i in spelers:
		var s: Speler = spelers[i]; var af := s.p.distance_to(ik)
		if not s.klaar or af < 6.0: continue
		var c: Camera3D = g.cam; var p := Vector3(s.p.x, 2.3, s.p.y); var l: Vector3 = c.global_transform.affine_inverse() * p; var achter := l.z > -.1; var t := "%s  %d m" % [s.naam, roundi(af)]; var q := Vector2.ZERO if achter else c.unproject_position(p); var b := ft.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		if not achter and Rect2(Vector2(40, 40), r - Vector2(80, 80)).has_point(q):
			if af > 22.0: _schrijf(ft, q - Vector2(b * .5, 10), t)
			continue
		var ri := Vector2(l.x, absf(l.z) if achter else -l.y).normalized(); var h := r * .5 - Vector2(70, 70); var k := minf(h.x / maxf(absf(ri.x), .001), h.y / maxf(absf(ri.y), .001)); q = r * .5 + ri * k; var z := ri.orthogonal(); wijzer.draw_colored_polygon(PackedVector2Array([q + ri * 24, q + z * 11, q - z * 11]), Color(1.0, .74, .30)); _schrijf(ft, Vector2(clampf(q.x - b * .5, 20, r.x - b - 20), q.y - ri.y * 30 + 6), t)
func _schrijf(ft: Font, p: Vector2, t: String) -> void: wijzer.draw_string_outline(ft, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color(0, 0, 0, .75)); wijzer.draw_string(ft, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, .95))
# ------------------------------------------------------------------ menu (F2)
func _menu() -> void:
	var c := CanvasLayer.new(); c.layer = 8; add_child(c); wijzer = Control.new(); wijzer.set_anchors_preset(Control.PRESET_FULL_RECT); wijzer.mouse_filter = Control.MOUSE_FILTER_IGNORE; wijzer.draw.connect(_wijzer); c.add_child(wijzer); paneel = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(.04, .045, .05, .94); sb.set_content_margin_all(26); sb.set_corner_radius_all(4); paneel.add_theme_stylebox_override("panel", sb); c.add_child(paneel); paneel.set_anchors_and_offsets_preset(Control.PRESET_CENTER); paneel.grow_horizontal = Control.GROW_DIRECTION_BOTH; paneel.grow_vertical = Control.GROW_DIRECTION_BOTH; paneel.visible = false; var v := VBoxContainer.new(); v.custom_minimum_size.x = 520; v.add_theme_constant_override("separation", 10); paneel.add_child(v)
	var kop := Label.new(); kop.text = "Samen spelen"; kop.add_theme_font_size_override("font_size", 26); v.add_child(kop); veld_naam = _veld(v, "Je naam", mij); veld_naam.max_length = 16
	_knop(v, "Kamer maken", func(): _lees(); toon_code(""); kamer.code = ""; kamer.maak())
	code_l = Label.new(); code_l.add_theme_font_size_override("font_size", 44); code_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; code_l.visible = false; v.add_child(code_l); kopie = _knop(v, "Code kopiëren", func(): DisplayServer.clipboard_set(code_l.text)); kopie.visible = false; v.add_child(HSeparator.new())
	veld_code = _veld(v, "Kamercode van de ander", ""); veld_code.placeholder_text = "ABCD-2345"; veld_code.text_submitted.connect(func(_t): _meedoen()); _knop(v, "Meedoen", _meedoen); v.add_child(HSeparator.new())
	status = Label.new(); status.text = "Niet verbonden."; status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(status); _knop(v, "Verbinding stoppen", stop); _knop(v, "Geavanceerd: met een IP-adres", func(): extra.visible = not extra.visible)
	extra = VBoxContainer.new(); extra.add_theme_constant_override("separation", 10); extra.visible = false; v.add_child(extra); veld_poort = _veld(extra, "Poort (UDP)", str(poort)); knoppen.host = _knop(extra, "Zelf hosten", func(): _lees(); host()); veld_ip = _veld(extra, "IP-adres van de host", ""); _knop(extra, "Verbinden", func(): _lees(); verbind(veld_ip.text)); _knop(v, "Sluiten (F2)", open)
func _meedoen() -> void: _lees(); toon_code(""); kamer.doe_mee(veld_code.text)
func _knop(v: Control, t: String, f: Callable) -> Button: var b := Button.new(); b.text = t; v.add_child(b); b.pressed.connect(f); return b
func _veld(v: VBoxContainer, t: String, w: String) -> LineEdit: var h := HBoxContainer.new(); v.add_child(h); var l := Label.new(); l.text = t; l.custom_minimum_size.x = 200; h.add_child(l); var e := LineEdit.new(); e.text = w; e.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(e); return e
func _lees() -> void: mij = _net_naam(veld_naam.text); poort = clampi(int(veld_poort.text), 1024, 65535); veld_poort.text = str(poort)
func open() -> void: paneel.visible = not paneel.visible; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paneel.visible else Input.MOUSE_MODE_CAPTURED
func _zeg(s: String) -> void: status.text = s; print("[online] ", s.replace("\n", " | "))
func _lijst() -> void: _zeg("%s met: %s" % ["Je host" if is_host() else "Verbonden", ", ".join(spelers.values().map(func(s): return s.naam)) if spelers.size() else "nog niemand"])
