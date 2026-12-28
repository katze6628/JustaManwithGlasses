extends Node
## Samen spelen met een kamercode, zonder IP-adres of poorten in te stellen.
## 1. Allebei vragen we aan een STUN-server hoe ons adres er van buiten uitziet.
## 2. Via een openbare berichtendienst (MQTT) wisselen we die adressen uit, versleuteld met de kamercode.
## 3. Allebei sturen we tegelijk pakketjes naar elkaar. Zo laten de routers het verkeer door ("hole punching").
## Daarna praten de twee spellen rechtstreeks met elkaar; de berichtendienst is dan niet meer nodig.
const TEKENS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"      # zonder I, O, 0 en 1: die lijken te veel op elkaar
const LANG := 8; const PUNCH := 40.0; const PER_ADRES := 4.0
var bussen: Array = ["wss://broker.emqx.io:8084/mqtt", "wss://broker.hivemq.com:8884/mqtt", "wss://test.mosquitto.org:8081/mqtt"]
var stuns: Array = ["stun.l.google.com:19302", "stun.cloudflare.com:3478"]; var stun_vast := false; var met_upnp := true
var net; var rol := ""; var code := ""; var fase := ""; var klok := 0.0; var fase_t := 0.0; var stuur_t := 0.0; var punch_t := 0.0; var leef_t := 0.0
var sleutel: PackedByteArray; var sleutel2: PackedByteArray; var onderwerp := ""; var buizen: Array = []; var mijn_id := ""
var udp: PacketPeerUDP; var lokaal := 0; var buiten := {}; var stun_ip := {}; var stun_id := {}; var zoek := {}; var streng := false
var doelen := {}      # host: gast -> {lijst, tot}
var lijst: Array = []; var beurt := 0; var ander_streng := false; var upnp: UPNP; var draad: Thread; var upnp_ok := false; var upnp_poort := 0
class Buis:
	var url := ""; var ws: WebSocketPeer; var klaar := false; var buf := PackedByteArray(); var t := 0.0; var ping := 0.0; var begonnen := false
func start(n) -> void:
	net = n; name = "Kamer"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--brievenbus="): bussen = Array(a.trim_prefix("--brievenbus=").split(",", false))
		elif a.begins_with("--stun="): stuns = Array(a.trim_prefix("--stun=").split(",", false))
		elif a == "--geen-upnp": met_upnp = false
func bezig() -> bool: return rol != ""
static func nette_code(s: String) -> String:
	var u := ""
	for c in s.to_upper(): if c in TEKENS: u += c
	return u
static func toon(c: String) -> String: return c.left(4) + "-" + c.substr(4)
static func nieuwe_code() -> String:
	var b := Crypto.new().generate_random_bytes(LANG); var u := ""
	for x in b: u += TEKENS[x % TEKENS.length()]
	return u
# ------------------------------------------------------------------ beginnen en stoppen
func maak() -> void:
	stop(); rol = "host"; _sleutels(nieuwe_code() if code == "" else code); _begin(net.poort)
func doe_mee(c: String) -> bool:
	c = nette_code(c)
	if c.length() != LANG: net._zeg("Een kamercode heeft acht letters en cijfers, zoals ABCD-2345."); return false
	stop(); rol = "gast"; _sleutels(c); _begin(0); return true
func stop() -> void:
	for b in buizen: if b.ws: b.ws.close()
	if draad: draad.wait_to_finish(); draad = null
	if upnp and upnp_ok: var u := upnp; var p := upnp_poort; draad = Thread.new(); draad.start(func(): u.delete_port_mapping(p, "UDP"))
	if udp: udp.close(); udp = null
	buizen = []; rol = ""; fase = ""; doelen = {}; lijst = []; buiten = {}; zoek = {}; stun_ip = {}; stun_id = {}; streng = false; ander_streng = false; upnp = null; upnp_ok = false
func _exit_tree() -> void:
	stop()
	if draad: draad.wait_to_finish(); draad = null
func _begin(p: int) -> void:
	mijn_id = Crypto.new().generate_random_bytes(8).hex_encode(); klok = 0.0; stuur_t = 0.0; udp = PacketPeerUDP.new()
	if udp.bind(p) != OK: var s := "Hosten lukt niet: poort %d is al in gebruik. Staat het spel nog een keer open?" % p; stop(); net._zeg(s); return
	lokaal = udp.get_local_port(); _fase("stun"); net._zeg("Even kijken hoe je van buiten te bereiken bent ...")
	for s in stuns: zoek[s] = IP.resolve_hostname_queue_item(s.get_slice(":", 0), IP.TYPE_IPV4)
	for u in bussen: var b := Buis.new(); b.url = u; buizen.append(b); _open(b)
	if rol == "host" and met_upnp: upnp = UPNP.new(); upnp_poort = p; draad = Thread.new(); draad.start(_upnp.bind(upnp, p))
func _fase(f: String) -> void: fase = f; fase_t = 0.0
func _upnp(u: UPNP, p: int) -> bool:
	## vraagt de eigen router om deze poort door te sturen; veel routers kunnen dat. Gaat weer dicht bij het stoppen
	if u.discover(2000, 2, "InternetGatewayDevice") != UPNP.UPNP_RESULT_SUCCESS: return false
	if u.get_gateway() == null or not u.get_gateway().is_valid_gateway(): return false
	return u.add_port_mapping(p, p, "De Man met de Bril", "UDP", 14400) == UPNP.UPNP_RESULT_SUCCESS
# ------------------------------------------------------------------ elke tel
func _process(dt: float) -> void:
	if rol == "":
		if draad and not draad.is_alive(): draad.wait_to_finish(); draad = null
		return
	klok += dt; fase_t += dt
	for b in buizen: _buis(b, dt)
	if rol == "host" and draad and not draad.is_alive(): upnp_ok = draad.wait_to_finish() == true; draad = null
	match fase:
		"stun": _stun(dt)
		"open": _host(dt)
		"zoeken":
			stuur_t -= dt
			if stuur_t <= 0.0: stuur_t = 1.5; _post("h", _brief())
			if fase_t > 25.0:
				var post_ok: bool = buizen.any(func(b): return b.klaar); _klaar("Geen kamer gevonden met code %s. Klopt de code, en staat het spel van de host nog open?" % toon(code) if post_ok else "De brievenbus op internet is niet bereikbaar. Controleer je internet, of verbind met een IP-adres (Geavanceerd).")
		"bellen": if fase_t > PER_ADRES: _volgend()
func _klaar(s: String) -> void: stop(); net._los(s)
func verbonden() -> void:      # de gast is binnen: de brievenbus kan dicht
	if rol == "gast": stop()
func mislukt() -> void: if fase == "bellen": _volgend()
# ------------------------------------------------------------------ hoe zie ik er van buiten uit
func _stun(_dt: float) -> void:
	for s in zoek.keys():
		if IP.get_resolve_item_status(zoek[s]) == IP.RESOLVER_STATUS_WAITING: continue
		var a := IP.get_resolve_item_address(zoek[s]); IP.erase_resolve_item(zoek[s]); zoek.erase(s)
		if a != "": stun_ip[s] = a
	stuur_t -= _dt
	if stuur_t <= 0.0:
		stuur_t = .4
		for s in stun_ip:
			if buiten.has(s): continue
			if not stun_id.has(s): stun_id[s] = Crypto.new().generate_random_bytes(12)
			udp.set_dest_address(stun_ip[s], int(s.get_slice(":", 1))); udp.put_packet(_stunvraag(stun_id[s]))
	while udp.get_available_packet_count() > 0:
		var p := udp.get_packet()
		for s in stun_id: if p.size() >= 20 and p.slice(8, 20) == stun_id[s]: var a := _stunantwoord(p); if a != "": buiten[s] = a
	if (buiten.size() >= stuns.size()) or fase_t > 4.0 or (fase_t > 1.6 and buiten.size() > 0):
		var v: Array = buiten.values(); streng = v.size() > 1 and v[0] != v[1]; udp.close(); udp = null; stuur_t = 0.0
		for s in zoek: IP.erase_resolve_item(zoek[s])
		zoek = {}
		if rol == "host":
			if not net._maak_host(): stop(); return
			_fase("open"); _hoststand()
		else: _fase("zoeken"); net._zeg("Kamer %s zoeken ..." % toon(code))
static func _stunvraag(id: PackedByteArray) -> PackedByteArray: var p := PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]); p.append_array(id); return p
static func _stunantwoord(p: PackedByteArray) -> String:
	if p.size() < 20 or p[0] != 1 or p[1] != 1: return ""
	var i := 20; var los := ""
	while i + 4 <= p.size():
		var t := p[i] << 8 | p[i + 1]; var n := p[i + 2] << 8 | p[i + 3]
		if i + 4 + n > p.size(): break
		if (t == 0x20 or t == 1) and n >= 8 and p[i + 5] == 1:
			var po := p[i + 6] << 8 | p[i + 7]; var q := [p[i + 8], p[i + 9], p[i + 10], p[i + 11]]
			if t == 0x20: po ^= 0x2112; q = [q[0] ^ 0x21, q[1] ^ 0x12, q[2] ^ 0xA4, q[3] ^ 0x42]; return "%d.%d.%d.%d:%d" % [q[0], q[1], q[2], q[3], po]
			los = "%d.%d.%d.%d:%d" % [q[0], q[1], q[2], q[3], po]
		i += 4 + n + (4 - n % 4) % 4
	return los
# ------------------------------------------------------------------ adressen
static func _thuis(a: String) -> bool: return a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32))
static func _zes(a: String) -> bool: return a.contains(":") and (a.begins_with("2") or a.begins_with("3"))
func _brief() -> Dictionary:
	var b := []; var th := []; var z := []
	for a in buiten.values(): if not a in b: b.append(a)
	if rol == "host" and b.size(): var vast := "%s:%d" % [b[0].get_slice(":", 0), net.poort]; if not vast in b: b.append(vast)      # als de poort in de router openstaat
	for a in IP.get_local_addresses():
		if _thuis(a): th.append("%s:%d" % [a, lokaal])
		elif _zes(a) and z.size() < 3: z.append("[%s]:%d" % [a, lokaal])
	return {"id": mijn_id, "v": net.VERSIE, "buiten": b, "thuis": th.slice(0, 6), "zes": z, "streng": streng}
static func _deel(a: String) -> Array:      # "1.2.3.4:5" of "[2a02::1]:5"
	var i := a.rfind(":"); var ip := a.left(i).trim_prefix("[").trim_suffix("]"); var p := int(a.substr(i + 1)); return [ip, p] if i > 0 and ip.is_valid_ip_address() and p >= 1024 and p < 65536 else []
func _kies(d: Dictionary) -> Array:
	## op volgorde van kans: thuisnetwerk als we hetzelfde buitenadres hebben, dan het buitenadres, dan IPv6
	var u := []; var mij: Array = buiten.values().map(func(a): return a.get_slice(":", 0)); var b := _tekst(d.get("buiten")); var zelfde: bool = b.is_empty() or mij.is_empty() or b.any(func(a): return a.get_slice(":", 0) in mij); var ik6: bool = Array(IP.get_local_addresses()).any(_zes)
	for a in (_tekst(d.get("thuis")) if zelfde else []) + b + (_tekst(d.get("zes")) if ik6 else []): var q := _deel(a); if q.size() and not q in u: u.append(q)
	return u.slice(0, 12)
static func _tekst(l) -> Array: return l.filter(func(a): return a is String).slice(0, 6) if l is Array else []
# ------------------------------------------------------------------ host
func _hoststand() -> void:
	var ok: bool = buizen.any(func(b): return b.klaar); net.toon_code(toon(code))
	net._zeg(("Je kamer is open. Geef de code %s aan de ander.\n" % toon(code) if ok else "Je kamer gaat open ...\n") + ("Je internetadres is niet gevonden. Op je thuisnetwerk werkt de code wel." if buiten.is_empty() else ("Je router is streng. Lukt het niet, laat dan de ander hosten." if streng and not upnp_ok else "Wachten op de ander.")))
func _host(dt: float) -> void:
	if not net.is_host(): stop(); return
	leef_t -= dt; punch_t -= dt; var h: ENetConnection = net.multiplayer.multiplayer_peer.host
	if leef_t <= 0.0:      # houdt het gaatje in de router open zolang de kamer open is
		leef_t = 12.0
		for s in stun_ip: h.socket_send(stun_ip[s], int(s.get_slice(":", 1)), _stunvraag(Crypto.new().generate_random_bytes(12)))
	if punch_t <= 0.0:
		punch_t = .25
		for i in doelen.keys():
			if klok > doelen[i].tot: doelen.erase(i); continue
			for q in doelen[i].l: h.socket_send(q[0], q[1], PackedByteArray([255, 255, 0, 0]))
	if net.spelers.is_empty() and not buizen.any(func(b): return b.klaar) and fase_t > 15.0: fase_t = 0.0; net._zeg("De brievenbus op internet is niet bereikbaar, ik blijf het proberen. Met een IP-adres verbinden kan wel (Geavanceerd).")
func _post_binnen(d: Dictionary) -> void:
	var van := str(d.get("id", "")).left(32)
	if van == "" or van == mijn_id: return
	if rol == "host" and fase == "open":
		if net.spelers.size() >= net.plekken - 1: _post("g", {"id": mijn_id, "v": net.VERSIE, "voor": van, "vol": true}); return
		if int(d.get("v", 0)) == net.VERSIE:
			if doelen.size() < 8 or doelen.has(van): doelen[van] = {"l": _kies(d), "tot": klok + PUNCH}
			if net.spelers.is_empty(): net._zeg("Iemand klopt aan. Verbinden ...")
		var b := _brief(); b["voor"] = van; _post("g", b)
	elif rol == "gast" and fase == "zoeken" and str(d.get("voor", "")) == mijn_id:
		if int(d.get("v", 0)) != net.VERSIE: _klaar("Jullie spelversies verschillen. Haal allebei de nieuwste versie op."); return
		if bool(d.get("vol", false)): _klaar("Deze kamer is al vol."); return
		lijst = _kies(d); ander_streng = bool(d.get("streng", false)); beurt = -1; _volgend()
func _volgend() -> void:
	beurt += 1
	if lijst.is_empty() or beurt >= lijst.size() * 2:
		_klaar("De kamer is gevonden, maar jullie routers laten elkaar niet door." + (" Laat de ander hosten, of gebruik thuisinternet in plaats van een hotspot." if streng or ander_streng else " Laat de ander eens hosten.") + " Lukt dat ook niet, gebruik dan allebei Tailscale (zie ONLINE.md)."); return
	var q: Array = lijst[beurt % lijst.size()]; _fase("bellen"); net._zeg("Kamer gevonden. Verbinden (poging %d van %d) ..." % [beurt + 1, lijst.size() * 2])
	if not net._maak_gast(q[0], q[1], lokaal): fase_t = PER_ADRES - .2
# ------------------------------------------------------------------ versleutelen met de code
func _sleutels(c: String) -> void:
	code = c; var k := ("DeManMetDeBril|" + c).to_utf8_buffer()
	for i in 4000: k = _sha(k)      # maakt gokken duurder
	sleutel = _sha(k + "sleutel".to_utf8_buffer()); sleutel2 = _sha(k + "zegel".to_utf8_buffer()); onderwerp = "dmmdb/" + _sha(k + "onderwerp".to_utf8_buffer()).hex_encode().left(32)
static func _sha(b: PackedByteArray) -> PackedByteArray: var h := HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(b); return h.finish()
func _dicht(d: Dictionary) -> PackedByteArray:
	var b := JSON.stringify(d).to_utf8_buffer(); var v := 16 - b.size() % 16; var iv := Crypto.new().generate_random_bytes(16)
	for i in v: b.append(v)
	var a := AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT, sleutel, iv); var u := iv + a.update(b); a.finish(); return u + Crypto.new().hmac_digest(HashingContext.HASH_SHA256, sleutel2, u)
func _openen(p: PackedByteArray) -> Dictionary:
	if p.size() < 64 or p.size() > 4096 or (p.size() - 48) % 16 != 0: return {}
	var u := p.slice(0, p.size() - 32); var c := Crypto.new()
	if not c.constant_time_compare(c.hmac_digest(HashingContext.HASH_SHA256, sleutel2, u), p.slice(p.size() - 32)): return {}
	var a := AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT, sleutel, u.slice(0, 16)); var b := a.update(u.slice(16)); a.finish(); var v := b[-1]
	if v < 1 or v > 16: return {}
	var d = JSON.parse_string(b.slice(0, b.size() - v).get_string_from_utf8()); return d if d is Dictionary else {}
# ------------------------------------------------------------------ de brievenbus: een klein stukje MQTT over een beveiligde websocket
func _open(b: Buis) -> void: b.ws = WebSocketPeer.new(); b.ws.supported_protocols = PackedStringArray(["mqtt"]); b.klaar = false; b.begonnen = false; b.buf = PackedByteArray(); b.t = 0.0; if b.ws.connect_to_url(b.url) != OK: b.ws = null
static func _str(s: String) -> PackedByteArray: var b := s.to_utf8_buffer(); return PackedByteArray([b.size() >> 8, b.size() & 255]) + b
static func _pakket(soort: int, b: PackedByteArray) -> PackedByteArray:
	var u := PackedByteArray([soort]); var n := b.size()
	while true:
		var x := n % 128; n = n / 128; u.append(x | (128 if n > 0 else 0))
		if n == 0: break
	return u + b
func _post(naar: String, d: Dictionary) -> void:
	for b in buizen: if b.klaar: b.ws.send(_pakket(0x30, _str(onderwerp + "/" + naar) + _dicht(d)))
func _buis(b: Buis, dt: float) -> void:
	b.t += dt
	if b.ws == null:
		if b.t > 6.0: _open(b)
		return
	b.ws.poll(); var st := b.ws.get_ready_state()
	if st == WebSocketPeer.STATE_CLOSED or (not b.klaar and b.t > 12.0): b.ws = null; b.klaar = false; b.t = 0.0; return
	if st != WebSocketPeer.STATE_OPEN: return
	if not b.begonnen: b.begonnen = true; b.ws.send(_pakket(0x10, _str("MQTT") + PackedByteArray([4, 2, 0, 45]) + _str("dmmdb" + mijn_id)))
	b.ping -= dt
	if b.klaar and b.ping <= 0.0: b.ping = 20.0; b.ws.send(PackedByteArray([0xC0, 0]))
	while b.ws and b.ws.get_available_packet_count() > 0: b.buf.append_array(b.ws.get_packet())
	if b.buf.size() > 65536: b.ws = null; b.klaar = false; return
	while b.buf.size() >= 2:
		var i := 1; var n := 0; var f := 1; var heel := false
		while i < b.buf.size() and i < 5:
			n += (b.buf[i] & 127) * f; f *= 128; i += 1
			if b.buf[i - 1] < 128: heel = true; break
		if not heel or b.buf.size() < i + n: return
		var soort := b.buf[0] >> 4; var q := b.buf.slice(i, i + n); b.buf = b.buf.slice(i + n)
		if soort == 2 and q.size() >= 2 and q[1] == 0:
			b.klaar = true; b.ping = 20.0; b.ws.send(_pakket(0x82, PackedByteArray([0, 1]) + _str(onderwerp + ("/h" if rol == "host" else "/g")) + PackedByteArray([0]))); stuur_t = minf(stuur_t, .3)
			if rol == "host" and fase == "open" and net.spelers.is_empty(): _hoststand()
		elif soort == 3 and q.size() > 2:
			var tl := q[0] << 8 | q[1]
			if q.size() > 2 + tl:
				var d := _openen(q.slice(2 + tl))
				if d.size(): _post_binnen(d)
				if rol == "": return      # ondertussen gestopt
