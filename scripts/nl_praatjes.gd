extends Node
## Geen sterren en geen alziende politie. Alleen wie iets zag weet het, en die vertelt het door. Onderweg wordt het erger, en soms krijgt een ander de schuld.
## Alles rekent met vaste kansen uit het feit zelf, zodat bij samen spelen dezelfde verhalen rondgaan.
const Stem := preload("res://scripts/nl_stem.gd")
const ERNST := {"plas": 1, "fiets": 2, "auto": 3, "slaan": 3, "aanrijden": 4, "steek": 5, "dood": 6}
const ERGER := {"plas": "slaan", "fiets": "auto", "auto": "aanrijden", "slaan": "steek", "aanrijden": "dood", "steek": "dood", "dood": "dood"}
const DADERS := {"jebbe": "Die jongen met de bril", "juan": "Die kok van De Uitbuiter", "cor": "Cor", "iemand": "Iemand", "daan": "Daan", "mehmet": "Mehmet"}
var g; var spel; var feiten := {}; var weet := {}; var uur_ := -1; var klok := 0.0; var verteld := {}; var laatst := {}; var cor_tot := -1.0; var gesprek := ""; var spijt := {}; var vraag_t := 5.0
var verhoor; var oproep_t := {}
func start(m, s) -> void:
	g = m; spel = s; for n in s.leven.WIE: weet[n] = {}
	verhoor = preload("res://scripts/nl_verhoor.gd").new(); add_child(verhoor); verhoor.start(m, s, self)
func ik() -> String: return g.karakter
func nu() -> float: return g.dag.dag * 24.0 + g.dag.uur
static func kans(a: Variant, b: Variant, c := 0) -> float: return float(absi(hash([a, b, c])) % 10007) / 10007.0
# ------------------------------------------------------------------ iets gebeurt
func zag(soort: String, p: Vector2, wie := "") -> void:
	## ik heb iets gedaan. Wie kon dat zien?
	if spel.stil: spel.stil.schrijf(soort)
	if spel.zaken and soort == "slaan": spel.zaken.slag(Vector3(p.x, g.jebbe.position.y + 1.0, p.y))
	if not ERNST.has(soort) or not spel.leven or spel.leven.deuren.is_empty(): return
	var k := soort + wie; if klok - laatst.get(k, -99.0) < 25.0: return      # een vechtpartij is een feit, niet twintig
	for q in ["plas", "slaan", "steek"]: if ERNST[q] < ERNST[soort]: laatst[q + wie] = klok
	laatst[k] = klok; var z := {}
	for n in spel.leven.WIE:
		if n == wie or not spel.schuld.leeft(n): continue
		var w = spel.leven.figuur(n); var o := Vector2.INF
		if w != null: o = w.p
		elif spel.leven.thuis(n) and not spel.leven.slaapt(n): o = spel.leven.deur(n).p      # achter het raam
		if o == Vector2.INF: continue
		var af := o.distance_to(p); var nacht := 1.0 if g.dag.delen().z < .5 else .55
		if af > (34.0 if w != null else 22.0) * nacht or not _zicht(o, p): continue
		z[n] = af < 13.0 * nacht      # van dichtbij herken je iemand, van verder zie je alleen "iemand"
	if wie != "" and spel.leven.WIE.has(wie) and soort != "dood": z[wie] = true      # het slachtoffer zelf weet het ook
	if z.is_empty(): return
	var id := absi(hash([soort, wie, nu(), ik()])) % 1000000007; spel.meld("praat", {"a": "feit", "s": soort, "d": ik(), "w": wie, "z": z, "id": id})
	if soort != "plas": spel.krant.kiek(id)
func _zicht(a: Vector2, b: Vector2) -> bool: var A := Vector3(a.x, 1.5, a.y); var B := Vector3(b.x, 1.3, b.y); return A.distance_to(B) < 2.0 or g.wereld.straal(A, B) * A.distance_to(B) > A.distance_to(B) - 1.6
func gebeurt(d: Dictionary) -> void:
	match str(d.get("a", "")):
		"feit":
			var s := str(d.get("s", "")); var da := str(d.get("d", "")); var id := int(d.get("id", 0))
			if not ERNST.has(s) or not da in ["jebbe", "juan"] or not d.get("z") is Dictionary: return
			_ruim_op()
			feiten[id] = {"s": s, "d": da, "w": str(d.get("w", "")), "t": nu()}
			for n in d.z: if weet.has(n): _leer(n, id, {"s": s, "d": da if d.z[n] == true else "iemand", "van": "", "t": nu()})
			spel.schuld.vuil = 1.0
		"zeg":      # iemand vertelt een buur wie het was
			var n := str(d.get("n", "")); var id := int(d.get("id", 0)); var da := str(d.get("d", ""))
			if weet.has(n) and weet[n].has(id) and DADERS.has(da): weet[n][id]["d"] = da; weet[n][id]["zeker"] = true; spel.schuld.vuil = 1.0
		"spijt": if weet.has(str(d.get("n", ""))): spijt["%s_%s" % [d.n, str(d.get("d", ""))]] = nu(); spel.schuld.vuil = 1.0
		"letsel": if d.get("u") is Dictionary: spel.herstel.erbij(str(d.get("n", "")), d.u)
		"zit", "zegt": verhoor.hoort(d)
		"slot":      # iemand komt van het bureau
			var id := int(d.get("id", 0)); var da := str(d.get("d", "")); var e := str(d.get("eind", "")); var u := clampi(int(d.get("dagen", 0)), 0, 14)
			if not feiten.has(id) or not da in ["jebbe", "juan"]: return
			feiten[id]["af"] = true; spel.schuld.vuil = 1.0
			if e == "cor": cor_tot = maxf(cor_tot, nu() + 72.0)
			if e == da: for n in weet: if weet[n].has(id): weet[n][id]["d"] = da; weet[n][id]["zeker"] = true; spijt["%s_%s" % [n, da]] = nu() - 49.0      # wie het toegeeft, kan verder
			if u > 0:
				if not g.net.aan() or g.net.is_host(): g.dag.vooruit(u * 24.0); g.dag.meteen(); g.net.weer_t = 0.0
				if da != ik(): g.rijder.zeg("%s zat vast. Het is %d %s later." % [da.capitalize(), u, "dag" if u == 1 else "dagen"], 7.0)
func politie_weet() -> void: for id in feiten: if feiten[id].d == ik() and not feiten[id].has("af"): spel.meld("praat", {"a": "slot", "id": id, "d": ik(), "eind": ik(), "dagen": 0})
func _oproep() -> void:
	## pas als genoeg buren jouw naam noemen, ligt er een brief
	if verhoor.open_ or g.dag.uur < 8.0 or g.dag.uur > 19.0 or not spel.keuzes.is_empty() or spel.film.bezig or g.verkeer.rijdt or g.jebbe.ligt() or g.menu.open_ or spel.geweld.werk or spel.schuld.zwart_doel > 0.0: return
	for id in feiten:
		var f: Dictionary = feiten[id]; if f.has("af") or ERNST[f.s] < 4 or nu() - f.t < 10.0 or nu() < oproep_t.get(id, 0.0): continue
		var l: Array = weet.keys().filter(func(n): return spel.schuld.leeft(n) and weet[n].has(id) and weet[n][id].d in ["jebbe", "juan"])
		if l.size() < 3: continue
		var keer: int = f.get("keer", 0); f["keer"] = keer + 1; oproep_t[id] = nu() + 24.0
		if keer >= 2: spel._kies([["Meegaan", verhoor.begin.bind(id)]], "Twee agenten. Ze hebben al gebeld en al gewacht.", 30.0, verhoor.begin.bind(id))
		else: spel._kies([["Naar het bureau gaan", verhoor.begin.bind(id)], ["Niet gaan", func(): g.rijder.zeg("Je legt de brief bij de andere brieven.", 4.0)]], "Een brief van de politie. Of je langs wilt komen voor een gesprek." if keer == 0 else "Nog een brief. Deze is korter.", 30.0)
		return
func _ruim_op() -> void:
	## wat niemand meer weet en niet meer in de krant komt, is echt voorbij
	for id in feiten.keys(): if nu() - feiten[id].t > 120.0 and not weet.values().any(func(w): return w.has(id)): feiten.erase(id)
	while feiten.size() > 50:
		var oud: int = feiten.keys()[0]; for id in feiten: if feiten[id].t < feiten[oud].t or feiten[id].t == feiten[oud].t and id < oud: oud = id
		feiten.erase(oud); for n in weet: weet[n].erase(oud)
func _leer(n: String, id: int, v: Dictionary) -> void:
	if not weet[n].has(id) or ERNST[v.s] > ERNST[weet[n][id].s] and not weet[n][id].get("zeker", false): weet[n][id] = v
# ------------------------------------------------------------------ doorvertellen, een keer per uur
func na(dt: float) -> void:
	klok += dt
	if spel.leven.deuren.is_empty(): return
	var u := int(nu())
	if uur_ < 0: uur_ = u
	var n := 0
	while uur_ < u and n < 72: uur_ += 1; n += 1; _uur(uur_)
	if u < uur_: uur_ = u      # de klok is teruggezet
	_cor(); verhoor.na(dt); vraag_t -= dt
	if vraag_t < 0.0: vraag_t = 3.0; _oproep()
func _uur(u: int) -> void:
	var h := fmod(u, 24.0) + .5; var d := int(u / 24.0); var L = spel.leven; var st := {}
	for n in L.WIE: if spel.schuld.leeft(n): st[n] = L.stand(n, h, d)
	var l: Array = st.keys()
	for a in l: for b in l:
		if a >= b: continue
		var k := .0; var A: Dictionary = st[a]; var B: Dictionary = st[b]
		if A.get("doel", "") == "bezoek:" + b or B.get("doel", "") == "bezoek:" + a: k = .95
		elif A.waar == "weg" and B.waar == "weg" and A.doel == "winkel" and B.doel == "winkel": k = .8
		elif A.waar in ["voor", "loopt"] and B.waar in ["voor", "loopt"]: k = .45
		elif h > 9.0 and h < 22.0: k = .05      # over de heg, of een appje
		if kans(a + b, u) < k: _vertel(a, b, u); _vertel(b, a, u)
	for n in weet: for id in weet[n].keys(): if u - weet[n][id].t > 24.0 * (4.0 + ERNST[weet[n][id].s] * 3.0): weet[n].erase(id)      # klein leed slijt
func _vertel(a: String, b: String, u: int) -> void:
	for id in weet[a]:
		if weet[b].has(id) or not feiten.has(id): continue
		var v: Dictionary = weet[a][id].duplicate(); v["van"] = a; v["zeker"] = false; v["t"] = float(u)
		if kans(id, a + b) < .38: v.s = ERGER[v.s]
		if v.d == "iemand" and kans(id, a + b, 1) < .45: v.d = ["cor", "daan", "mehmet", "cor"][int(kans(id, a, 2) * 3.99)]
		elif v.d in ["jebbe", "juan"] and kans(id, a + b, 3) < .12: v.d = "iemand"
		if v.d == b or v.d == a: v.d = "cor"
		_leer(b, id, v)
func _gelooft(d: String, ernst: int) -> Array:
	var l: Array = []
	for n in weet: if spel.schuld.leeft(n) and weet[n].values().any(func(v): return v.d == d and ERNST[v.s] >= ernst): l.append(n)
	return l
func ergst(n: String, d := "") -> int:
	## id van het ergste dat n weet (over d), of 0
	var b := 0; var e := 0
	for id in weet.get(n, {}): var v: Dictionary = weet[n][id]; if (d == "" or v.d == d) and ERNST[v.s] > e: e = ERNST[v.s]; b = id
	return b
func bang(n: String) -> bool:
	## wil deze buur niets met mij te maken hebben?
	var id := ergst(n, ik()); if id == 0: return false
	var e: int = ERNST[weet[n][id].s]; var sp: float = spijt.get("%s_%s" % [n, ik()], -1.0); return e >= 3 and not (sp > 0.0 and (e <= 3 or nu() - sp > 48.0))
# ------------------------------------------------------------------ Cor krijgt soms de schuld
func _cor() -> void:
	if cor_tot < 0.0 and _gelooft("cor", 4).size() >= 3: cor_tot = nu() + 48.0; g.rijder.zeg("Een politiebus rijdt langzaam de parkeerplaats op.\nCor stapt in zonder iets te zeggen. Zijn koffie staat nog op het dak van zijn auto.", 9.0); spel.schuld.vuil = 1.0
	elif cor_tot > 0.0 and nu() > cor_tot:
		cor_tot = -1.0; for n in weet: for id in weet[n].keys(): if weet[n][id].d == "cor": weet[n].erase(id)
func cor_weg() -> bool: return cor_tot > 0.0
# ------------------------------------------------------------------ op straat
func _clip(n: String, k: String, bij_, na_ := 0.0) -> float:
	var s := "rd_%s_%s" % [n, k]; var st = Stem.st(s); if st == null: return na_
	if na_ <= 0.0: Stem.speel(s, bij_, 1.55, 1.0)
	else: get_tree().create_timer(na_, false).timeout.connect(func(): if is_instance_valid(bij_): Stem.speel(s, bij_, 1.55, 1.0))
	return na_ + st.get_length() + .06
func zegt(n: String, bij_) -> bool:
	## een buur vertelt jou wat hij weet. Waar als hij iets te zeggen had
	if not Stem.achteraf or not weet.has(n) or not bij_ is Node3D: return false
	var mij := ergst(n, ik())
	if mij != 0 and ERNST[weet[n][mij].s] >= 3 and bang(n):
		if verteld.get(n + "jij", -1) == g.dag.dag: return false
		verteld[n + "jij"] = g.dag.dag; var k := "jij" if kans(n, mij) < .6 else "weg"; var t := _clip(n, k, bij_); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), Stem.RODDEL[k]], t + 1.5)
		if k == "jij": gesprek = n; get_tree().create_timer(t + .3, false).timeout.connect(_keus_jij.bind(n, bij_))
		return true
	var id := 0; var e := 0
	for i in weet[n]: var v: Dictionary = weet[n][i]; if verteld.get("%s%d" % [n, i], "") != v.d + v.s and v.d != ik() and v.d != n and ERNST[v.s] > e: e = ERNST[v.s]; id = i
	if id == 0: return false
	var v: Dictionary = weet[n][id]; verteld["%s%d" % [n, id]] = v.d + v.s; var t := _clip(n, "heb", bij_); t = _clip(n, "d_" + v.d, bij_, t + .12); t = _clip(n, "w_" + v.s, bij_, t)
	g.rijder.zeg("%s: \"%s\n%s\"%s" % [n.capitalize(), Stem.RODDEL.heb, (Stem.RODDEL["d_" + v.d] + " " + Stem.RODDEL["w_" + v.s]).replace(",, ", ", "), "" if v.van == "" else "\n(gehoord van %s)" % v.van.capitalize()], t + 2.0)
	if feiten.has(id) and feiten[id].d == ik() and v.van != "" or feiten.has(id) and feiten[id].d == ik() and v.d == "iemand": gesprek = n; get_tree().create_timer(t + .4, false).timeout.connect(_keus_leugen.bind(n, id, bij_))
	return true
func _dichtbij(bij_) -> bool: return is_instance_valid(bij_) and (bij_ as Node3D).global_position.distance_to(g.jebbe.position) < 6.0 and not g.verkeer.rijdt and spel.keuzes.is_empty()
func _keus_leugen(n: String, id: int, bij_) -> void:
	gesprek = ""
	if not _dichtbij(bij_) or not weet[n].has(id): return
	var v: Dictionary = weet[n][id]; var l := [["Dat was ik.", _biecht.bind(n, id, bij_)]]
	if v.d != "iemand": l.append(["Ja. Vreselijk.", _knik.bind(n, id, v.d, bij_)])
	else: l.append(["Dat was Cor.", _knik.bind(n, id, "cor", bij_)])
	l.append(["Niets zeggen", func(): pass]); spel._kies(l, "", 14.0)
func _biecht(n: String, id: int, bij_) -> void:
	spel.meld("praat", {"a": "zeg", "n": n, "id": id, "d": ik()}); verteld[n + "jij"] = g.dag.dag
	if is_instance_valid(bij_): _clip(n, "jijdus", bij_); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), Stem.RODDEL.jijdus], 4.0)
func _knik(n: String, id: int, d: String, bij_) -> void:
	spel.meld("praat", {"a": "zeg", "n": n, "id": id, "d": d}); verteld["%s%d" % [n, id]] = d + weet[n][id].s
	if is_instance_valid(bij_): _clip(n, "zie", bij_); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), Stem.RODDEL.zie], 4.0)
func _keus_jij(n: String, bij_) -> void:
	gesprek = ""
	if not _dichtbij(bij_): return
	spel._kies([["Het spijt me.", func(): spel.meld("praat", {"a": "spijt", "n": n, "d": ik()}); if is_instance_valid(bij_): _clip(n, "sorry", bij_); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), Stem.RODDEL.sorry], 4.5)], ["Niets zeggen", func(): pass]], "", 14.0)
func aan_deur(n: String, bij_) -> bool:
	## aanbellen bij iemand die weet wat je deed
	if not bang(n): return false
	if not Stem.achteraf: g.rijder.zeg("Achter de deur gaat een ketting erop. Niemand doet open.", 5.0); return true
	_clip(n, "deurweg", bij_); for q in bij_.get_children(): if q is AudioStreamPlayer3D: q.set_meta("binnen", true); q.bus = "Stemmen dof"
	g.rijder.zeg("%s, achter de deur: \"%s\"" % [n.capitalize(), Stem.RODDEL.deurweg], 5.0); return true
# ------------------------------------------------------------------ bewaren en delen
func alles() -> Dictionary: return {"f": feiten, "w": weet, "c": cor_tot, "s": spijt}
func neem(d) -> void:
	if not d is Dictionary or not d.get("f") is Dictionary or not d.get("w") is Dictionary: return
	feiten = {}; for id in d.f: var q = d.f[id]; if q is Dictionary and ERNST.has(str(q.get("s", ""))) and str(q.get("d", "")) in ["jebbe", "juan"] and feiten.size() < 60: feiten[int(id)] = {"s": str(q.s), "d": str(q.d), "w": str(q.get("w", "")), "t": float(q.get("t", 0.0))}; if feiten.has(int(id)) and q.get("af", false) is bool and q.get("af", false): feiten[int(id)]["af"] = true
	for n in weet:
		weet[n] = {}; var w = d.w.get(n)
		if w is Dictionary: for id in w: var q = w[id]; if feiten.has(int(id)) and q is Dictionary and ERNST.has(str(q.get("s", ""))) and DADERS.has(str(q.get("d", ""))): weet[n][int(id)] = {"s": str(q.s), "d": str(q.d), "van": str(q.get("van", "")) if weet.has(str(q.get("van", ""))) else "", "t": float(q.get("t", 0.0)), "zeker": bool(q.get("zeker", false))}
	cor_tot = float(d.get("c", -1.0)) if d.get("c") is float else -1.0; spijt = d.s.duplicate() if d.get("s") is Dictionary and d.s.size() < 40 else {}
func opnieuw() -> void: feiten = {}; verteld = {}; laatst = {}; cor_tot = -1.0; spijt = {}; for n in weet: weet[n] = {}
