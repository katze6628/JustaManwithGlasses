extends RefCounted
## Alles wat tussen de nachten bewaard blijft. Staat in user://savegame.json
const PAD := "user://savegame.json"
static var D: Dictionary = {}
static var begin := "titel"      # waar de scene na herladen begint: titel, thuis of nacht
static var opslaan := true
static var verlies := 0          # vaker verloren in dezelfde nacht = iets meer incasseren
const LEEG := {"nacht": 1, "geld": 0, "tanden": 0, "luiers": 1, "hp": 100.0, "kapsalon": 0, "lood": false, "bitje": false, "snackbar": false, "lots": {}, "doden": 0, "sorry": 0, "verneder": 0, "breuken": 0, "weg": 0, "klappen": 0, "prikkel": .35, "slot": false, "zacht": false, "rust": "", "rust_nacht": 0, "gisteren": {}, "kwal": 2}
static func nieuw() -> void: D = LEEG.duplicate(true)
static func laad() -> void:
	nieuw()
	if not opslaan: return
	var pad := PAD
	if not FileAccess.file_exists(pad): pad = OS.get_user_data_dir().get_base_dir().path_join("Losercity/losercity.json")     # opslag van voor de naamswijziging
	if not FileAccess.file_exists(pad): return
	var j = JSON.parse_string(FileAccess.get_file_as_string(pad))
	if j is Dictionary:
		for k in LEEG: if j.has(k) and typeof(j[k]) in [typeof(LEEG[k]), TYPE_FLOAT, TYPE_INT]: D[k] = int(j[k]) if LEEG[k] is int else j[k]
	D.nacht = maxi(int(D.nacht), 1)
static func bewaar() -> void:
	if not opslaan: return
	var f := FileAccess.open(PAD, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(D, "  "))
static func hp_max() -> float: return 100.0 + 12.0 * D.kapsalon

const WINKEL := [
	["Tanden verkopen aan tandarts Wim (12 euro per stuk)", 0],
	["Pijnstillers, visdraad en ducttape: alles weer dicht", 20],
	["Kapsalon XXL: meer leven", 25],
	["Tape met lood erin: 20% harder slaan", 60],
	["Bitje van de kringloop: 18% minder schade", 40],
	["Volle luier (oma's verzorgingstehuis)", 8],
	["Snackbar De Loser overnemen: 45 euro per nacht", 120],
	["Rusten, gordijnen dicht: rustig hoofd en wat leven", 0],
	["Muziek luisteren: rustig hoofd, koptelefoon gaat langer mee", 0],
	["Gamen: iets rustiger, en vannacht makkelijker pareren", 0]]
static func _rust(wat: String, d: float) -> void: D.rust = wat; D.rust_nacht = D.nacht; D.prikkel = maxf(.08, D.prikkel - d)
static func rust() -> String: return D.rust if D.rust_nacht == D.nacht else ""
static func kan(i: int) -> bool:
	match i:
		0: return D.tanden > 0
		1: return D.geld >= 20 and D.hp < hp_max() - 1
		2: return D.geld >= 25 and D.kapsalon < 4
		3: return D.geld >= 60 and not D.lood
		4: return D.geld >= 40 and not D.bitje
		5: return D.geld >= 8 and D.luiers < 4
		6: return D.geld >= 120 and not D.snackbar
		7, 8, 9: return D.rust_nacht < D.nacht
	return false
static func koop(i: int) -> String:
	if not kan(i): return "Dat gaat niet."
	D.geld -= WINKEL[i][1]; var t := ""
	match i:
		0: D.geld += D.tanden * 12; t = "Wim telt %d tanden. Hij vraagt niets. Wim vraagt nooit iets." % D.tanden; D.tanden = 0
		1: D.hp = hp_max(); t = "Je naait je wenkbrauw dicht met visdraad. De neus zet je recht op drie."
		2: D.kapsalon += 1; D.hp += 12; t = "Extra kaas. Extra sambal. Extra jij."
		3: D.lood = true; t = "Je handen voelen zwaar. Lekker zwaar."
		4: D.bitje = true; t = "Er zit nog een tandafdruk van iemand anders in."
		5: D.luiers += 1; t = "Nog warm."
		6: D.snackbar = true; t = "Hij is van jou. De frituur doet het, op brand na."
		7: _rust("rusten", .34); D.hp = minf(hp_max(), D.hp + 15); t = "Gordijnen dicht. Telefoon uit. Je ligt op je rug en telt niets.\nNa een uur hoor je alleen nog jezelf."
		8: _rust("muziek", .32); t = "Hetzelfde nummer. Elf keer.\nJe weet precies wat er komt. Dat is het fijne eraan."
		9: _rust("gamen", .22); t = "Vier uur lang snap je alle regels.\nAls je doodgaat, begin je gewoon opnieuw."
	bewaar(); return t
static func scherm(melding: String) -> String:
	var s := "THUIS\n\n%s\n\n" % moeder()
	s += "Geld: %d euro      Tanden: %d      Luiers: %d      Leven: %d / %d\nHoofd: %s\n\n" % [D.geld, D.tanden, D.luiers, D.hp, hp_max(), ["rustig", "vol", "te vol", "overal lawaai"][clampi(int(D.prikkel * 4.5), 0, 3)]]
	for i in WINKEL.size():
		var extra := "" if WINKEL[i][1] == 0 else "   (%d euro)" % WINKEL[i][1]
		var klaar: bool = i == 3 and D.lood or i == 4 and D.bitje or i == 6 and D.snackbar
		if i >= 7: extra = ""; klaar = D.rust_nacht >= D.nacht and D.rust == ["rusten", "muziek", "gamen"][i - 7]
		s += "%s%d   %s%s\n" % ["" if kan(i) else "·  ", (i + 1) % 10, WINKEL[i][0], ("   (gedaan)" if i >= 7 else "   (heb je)") if klaar else extra]
	return s + "\n%s\n\nEnter: naar buiten, nacht %d" % [melding, D.nacht]
static func moeder() -> String:
	var d: int = D.doden
	match int(D.nacht):
		2: return ["Je moeder: \"Je hebt bloed op je kraag, schat.\"\nJe zegt dat het ketchup is.", "Je moeder: \"Er is iemand dood, hier om de hoek. Wat een wereld.\"\nJe schept nog wat aardappelen op."][mini(d, 1)] if D.weg == 0 else "Je moeder: \"Fijn dat je er bent. Ik heb soep.\"\nHet is lekkere soep. Dat maakt het erger."
		3: return "Je moeder draait de deur op slot als je binnenkomt.\nPas later snap je dat het voor jou was." if d > 1 else "Je moeder: \"Je loopt anders. Rechter.\"\nZe klinkt niet blij."
		4: return "Je moeder: \"De politie was hier. Ik zei dat je sliep.\"\nZe kijkt je niet aan." if d > 0 else "Je moeder: \"Je zus belde. Ze vroeg of het beter met je gaat.\"\nJe zegt ja. Je knokkels zijn paars."
		5: return "Er staat een bord eten op tafel. Je moeder is er niet.\nHaar jas is weg. Haar foto's ook." if d > 2 else "Je moeder: \"Meneer Van Dongen heeft gebeld. Of je langskomt.\nHij heeft gehuild, Jebbe. Wat heb je gedaan?\""
	return ["Er staat een bord eten op tafel. Het is koud.\nJe eet het staand, in het donker.", "Je moeder slaapt met de tv aan.\nJe zet hem uit. Eindelijk is er iets stil.", "De koelkast bromt. Je trekt de stekker eruit.\nNu hoor je de lamp.", "Je bent acht keer naar de wc geweest.\nDe negende keer neem je je jas mee.", "Er ligt een briefje van je zus: \"Bel me. Wanneer dan ook.\"\nJe legt het bij de andere."][int(D.nacht) % 5]
