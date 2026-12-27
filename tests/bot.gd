extends RefCounted
## Testspeler: speelt de steeg zelf door. Gebruik:  godot --path . --fixed-fps 60 -- --bot=vecht
const Fighter := preload("res://scripts/fighter.gd")
var modus := "vecht"; var g; var t := 0.0; var beeld := false; var foto := 0; var naam := ""; var gedaan := {}; var kd := 0.0; var log_fase := -1; var nr := 0; var na := 0; var uit := OS.get_environment("FOTO") if OS.has_environment("FOTO") else "/tmp/foto"; var alles := false; var hist := ""
var filter := OS.get_environment("FILTER"); var geplooid := 0.0; var hoog := 0; var god := false; var snel := false; var maxt := 200.0; var hoek := ""
func start(main, a: String) -> void:
	g = main; modus = a.get_slice("=", 1); beeld = DisplayServer.get_name() != "headless"
	if OS.has_environment("KWAL"): g.kwal = int(OS.get_environment("KWAL")); g.wereld.kwaliteit(g.kwal)
	elif OS.has_environment("SNEL"): g.kwal = 0; g.wereld.kwaliteit(0); g.get_viewport().scaling_3d_scale = 1.0
	if beeld: RenderingServer.render_loop_enabled = false; DirAccess.make_dir_recursive_absolute(uit)
	if modus.ends_with("*"): campagne = true; maxt = 900.0; modus = modus.trim_suffix("*")
	if modus.ends_with("+"): snel = true; modus = modus.trim_suffix("+")
	if modus.ends_with("!"): god = true; modus = modus.trim_suffix("!")
	if modus.contains(":"): hoek = modus.get_slice(":", 1); modus = modus.get_slice(":", 0)
	g.get_tree().process_frame.connect(_frame)
func klik(n: String) -> void:
	if not beeld or foto > 0 or gedaan.has(n): return
	if filter != "" and not Array(filter.split(",")).any(func(q): return n.begins_with(q)): return
	gedaan[n] = 1; maak += 1; naam = n; foto = 1; g.gepauzeerd = true; RenderingServer.render_loop_enabled = true
func _frame() -> void:
	if foto > 0:
		foto += 1
		if hoek.begins_with("v"):      # recht voor het slachtoffer
			var sl = g.vijanden[0]; var c: Camera3D = g.cam; var m: Vector3 = sl.rust_w(Vector3(0, 1.05, 0)); var vo: Vector3 = (sl.global_basis * sl.B[1] * Vector3(0, 0, -1)); vo.y = 0
			if sl.ligt(): vo = Vector3(.25, .9, .25) if hoek != "vz" else Vector3(.8, .35, .3)
			vo = vo.normalized(); c.position = m + (vo if hoek == "v" else vo.rotated(Vector3.UP, .7)) * (1.05 if hoek == "v" else .8) + Vector3(0, .12, 0); c.look_at(m - Vector3(0, .04, 0), Vector3.UP if absf(vo.y) < .85 else Vector3.FORWARD); c.fov = 50
		elif hoek != "" :
			var c: Camera3D = g.cam; var m: Vector3 = g.jebbe.position
			if g.jebbe.target: m = (m + g.jebbe.target.position) * .5
			var z := Basis(Vector3.UP, g.jebbe.yaw) * Vector3(-1 if hoek == "l" else 1, 0, .25)
			c.position = m + z.normalized() * 1.95 + Vector3(0, 1.3, 0); c.look_at(m + Vector3(0, 1.05, 0)); c.position.x = clampf(c.position.x, -3.05, 3.05); c.look_at(m + Vector3(0, 1.05, 0))
		if foto > (14 if OS.has_environment("KWAL") else 5):
			g.get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [uit, maak, naam]); nr += 1; foto = 0; g.gepauzeerd = false; RenderingServer.render_loop_enabled = false
			print("foto ", naam)
static var maak := 0
func tick(main, dt: float) -> void:
	t += dt; kd -= dt
	if OS.has_environment("TIJD"):
		var nu := Time.get_ticks_msec()
		if fmod(t, 1.0) < dt: printerr("klok t=%.1f ms=%d nodes=%d fase=%d r=%s luiers=%d %s" % [t, nu - vorig, main.get_child_count() + main.wereld.get_child_count(), main.fase, [r_s(main.jebbe), main.jebbe.clip_name], main.jebbe.luiers, main.vijanden.map(func(v): return [v.naam, v.state, v.hp])]); vorig = nu
	var r = main.jebbe; r.wil.move = Vector3.ZERO; r.wil.blok = false
	if god: r.hp = maxf(r.hp, 60)
	if snel and main.fase < 5: for e in main.vijanden: e.hp = minf(e.hp, 9)
	for f in main.iedereen:
		if not (is_finite(f.position.x) and is_finite(f.hips_pos.y)): push_error("NaN " + f.naam); main.get_tree().quit(1)
		if f.ligt():
			if f.rag_t < .1: f.set_meta("top", f.P[0].y); f.set_meta("p0", f.P[0])
			elif f.P[0].y > f.get_meta("top") + .12 and not f.has_meta("hoog"): f.set_meta("hoog", 1); print("VLIEGT ", f.naam, " +%.2f na %.2fs" % [f.P[0].y - f.get_meta("top"), f.rag_t])
			if f.rag_t > .1 and f.P[0].distance_to(f.get_meta("p0")) > 3.2 and not f.has_meta("ver"): f.set_meta("ver", 1); print("VER ", f.naam)
	if main.fase != log_fase: log_fase = main.fase; print("t=%.1f nacht=%d fase=%d hp=%d %s" % [t, main.Thuis.D.nacht, log_fase, r.hp, main.vijanden.map(func(v): return "%s:%d" % [v.naam, v.hp])])
	if t > maxt: print("TIJD OP hp=%d rs=%d golf=%d %s pos=%s" % [r.hp, r.state, main.golf, main.vijanden.map(func(v): return [v.naam, int(v.hp), v.state, v.lot, v.position]), r.position]); main.get_tree().quit(); return
	if main.xr_t >= 0:
		for q in [.30, .50, .95, 1.5]: if main.xr_t > q and (maak < 12 or not beeld): klik("xr_%s%s_%d" % ["lig_" if main.xr_v.ligt() else "", main.xr_wat, int(q * 100)])
		return
	if main.fase in [3, 4, 5]:
		if main.kop.golf_t > 1.5: golven += dt; klik("golf")
		if main.kop.p > .85: klik("vol")
		if fmod(t, 5.0) < dt: pieken.append(int(main.kop.p * 100))
	if modus == "toon" and main.fase in [3, 4]:
		var sl = main.vijanden[0]
		if main.fase == 3:
			main.begin_gevecht(); r.plaats(sl.position + Vector3(0, 0, 1.0), 0); sl.plaats(sl.position, PI); main.mes.n.position = r.position; main.mes.pak(r); for e in main.vijanden: e.agressie = 0.0; e.snelheid = .5; e.lef = 1.0; e.weg = false; e.lot = ""
			main.set_meta("t0", t); var ol := OmniLight3D.new(); ol.light_energy = 1.0; ol.omni_range = 4; ol.position = sl.position + Vector3(.5, 1.9, 1.3); main.add_child(ol); return
		var dt0: float = t - main.get_meta("t0"); main.vijanden[1].position.x = 2.6
		if dt0 > 1.2 and not gedaan.has("_a"): gedaan["_a"] = 1; r.target = sl; main.mes.raak(sl, r, {"mes": "snij", "soort": "licht", "punt": sl.borst(), "dir": Vector3(0, 0, -1), "kracht": .6}); sl.arm_snede(0, .5, .0045, .5); main.mes._snij_romp(sl, Vector2(-.09, 1.24), Vector2(.07, 1.30), .0048, .4)
		if dt0 > 2.2: klik("a_sneden")
		if dt0 > 2.6 and not gedaan.has("_b"): gedaan["_b"] = 1; main.mes.raak(sl, r, {"mes": "haal", "soort": "zwaar", "punt": sl.buik(), "dir": Vector3(0, 0, -1), "kracht": 1.0})
		if dt0 > 3.6: klik("b_haal1")
		if dt0 > 4.0 and not gedaan.has("_c"): gedaan["_c"] = 1; main.mes.raak(sl, r, {"mes": "haal", "soort": "zwaar", "punt": sl.buik(), "dir": Vector3(0, 0, -1), "kracht": 1.0})
		for q in [.25, .7, 1.6, 4.0]: if dt0 > 4.0 + q: klik("c_open_%d" % int(q * 100))
		if fmod(dt0, 1.0) < dt and main.mes.wonden.has(sl): var w = main.mes.wonden[sl]; print("DARM uit=%.1f vet=%.2f vetr=%s mid=%s n=%s P12=%s P17=%s P22=%s hart=%s zd=%.3f st=%s" % [w.uit_, w.vet_s, w.vet_r, w.midden(), w.normaal(), w.P[12], w.P[17], w.P[22], sl.rust_w(Vector3(0, w.a.y, 0)), sl.huid_z(0, w.a.y), r_s(sl)])
		if dt0 > 8.5 and sl.hp > 0: sl.hp = .001
		if dt0 > 8.5: r.position.z = sl.position.z + 1.6
		if sl.ligt():
			for q in [.6, 2.5]: if sl.rag_t > q: klik("d_ligt_%d" % int(q * 100))
			if sl.rag_t > 2.7 and not gedaan.has("_e"): gedaan["_e"] = 1; main.mes.help(sl)
			if sl.rag_t > 3.6: klik("e_jas"); if sl.rag_t > 3.8: main.get_tree().quit()
		return
	if modus in ["mes", "steek", "meshulp", "schop"] and main.fase in [3, 4] and r.state == 0 and not r.mes and main.mes.ligt and not main.mes.weg and not (modus == "schop" and main.has_meta("mesklaar")) and main.ft > 1.0:
		var w: Vector3 = main.mes.n.position - r.position; w.y = 0
		if w.length() < .95:
			if modus == "schop": main._f_toets()
			else: main._e_toets()
			main.set_meta("mesklaar", 1); print("MES gepakt/geschopt")
		else: r.wil.move = w.normalized(); return
	for f in main.mes.wonden: 
		var w = main.mes.wonden[f]
		for q in [.12, .4, .9, 2.0, 4.0, 8.0, 14.0]: if w.t > q: klik("wond_%s_%s_%d" % [f.naam, "l" if w.lang else "k", int(q * 100)])
	if main.fase == 5 and (main.arm.bezig() or main.slaat or r.state == 10) and dt > 0:
		var an = main.arm.v if main.arm.bezig() else (main.slaat if main.slaat else main.doel_v); var kn: String = main.arm.fase if main.arm.bezig() else r.clip_name; if kn == "": kn = "kniel"
		if r.hand_w > .95:
			for i in 2: var kk2 := "hand %s %s" % ["LR"[i], kn]; var af: float = r.jp[7 + i * 3].distance_to(r.hand_doel[i]); var g: Array = grip.get(kk2, [0.0, 0.0, 0]); grip[kk2] = [maxf(g[0], af), g[1] + af, g[2] + 1]
		for i in 2:
			for wie in 2:
				var q: Array = (r if wie == 0 else an).arm_diepte(i, an if wie == 0 else r); var kk := "%s %s %s" % ["Jebbe" if wie == 0 else "ander", "LR"[i], kn]
				if not meet.has(kk): meet[kk] = [0.0, 0.0, 0.0, 0.0, 0, 0.0]
				var m: Array = meet[kk]; m[0] = maxf(m[0], q[0]); m[1] = maxf(m[1], q[1]); m[2] += q[0]; m[3] += q[1]; m[4] += 1
				var hv: Vector3 = (r if wie == 0 else an).jp[6 + i * 3]
				if Fighter.diepst.size() > 0: m.append(Fighter.diepst); Fighter.diepst = {}
				if vorig_e.has(kk): m[5] = maxf(m[5], hv.distance_to(vorig_e[kk]) / dt)
				vorig_e[kk] = hv
	match main.fase:
		8:
			if main.ft > .7: klik("pro%d%s" % [main.pro_i, "k" if main.pro_k >= 0 else ""])
			if main.ft > .9: main._pro_kies(0); main._pro_verder()
		0:
			if t > 1.0: klik("titel")
			if t > 1.2: main.verder()
		1:
			if main.ft > .5: klik("thuis")
			if main.ft > .8:
				if main.slot_t: print("SLOT ", main.hud.mid.text.replace("\n", " | ")); main.slot_t = false; main._naar_thuis(); return
				if main.Thuis.D.nacht > 8: print("EINDELOOS OK, nacht ", main.Thuis.D.nacht, " ", main.Thuis.D.vaak if main.Thuis.D.has("vaak") else ""); main.get_tree().quit(); return
				for i in [0, 6, 3, 1, 4, 2, 5, 2, 2, 8]: if main.Thuis.kan(i): main.Thuis.koop(i)
				print("winkel -> ", main.Thuis.D); main.Thuis.begin = "nacht"; main._herlaad()
		2:
			if main.ft > .6: klik("intro%d" % main.tekst_i)
			if main.ft > .8: main.verder()
		3:
			if main.ft > 1.0: klik("start")
			if modus == "weg": main.cy = PI; r.wil.move = Vector3(0, 0, 1); return
			if main.ft < 1.5: return
			var d: Vector3 = main.vijanden[0].position - r.position; d.y = 0
			if modus == "plank" and main.plank_vrij and r.plank == 0 and r.state == 0:
				d = main.plank_n.position - r.position; d.y = 0
				if d.length() < .8: main._e_toets(); return
			if r.position.z < 5: klik("lopen")
			if d.length() < 3.2: klik("spanning")
			if modus == "luier" and d.length() < 3.0 and r.luiers > 0 and r.target: main.gooi_luier()
			if d.length() > 1.1: r.wil.move = d.normalized()
			elif modus != "luier" or r.luiers == 0: r.wil.licht = true
		4:
			var v = r.target
			for f in main.iedereen:
				if not f.visible: continue
				if f.stop > 0 and f.state == 1 and f.clip_hit and f.clip_name != "": klik(f.naam + "_" + f.clip_name)
				if f.clip_name == "werp" and f.clip_t > .3: klik("werp")
				if f.clip_name == "kotsziek":
					if beeld and foto == 0: RenderingServer.render_loop_enabled = f.clip_t > .1 and f.clip_t < .3 or f.clip_t > .9 and f.clip_t < 1.5
					if f.clip_t > .22: klik("luier_raak")
					if f.clip_t > 1.32: klik("luier_kots")
				if f.ligt() and f.has_meta("vl") == false and f.vies > 0 and f.rag_t > .9: klik("luier_om")
				if f.ligt() and f.uitgeschakeld:
					for q in [.12, .35, .65, 1.4]: if f.rag_t > q: klik("ko_%s_%d" % [f.naam, int(q * 100)])
				if f.state == 8 and f.st > .5: klik(f.naam + "_smeekt")
			if v == null:
				if r.position.z < 4: r.wil.move = Vector3(0, 0, 1) * .5
				return
			var d: Vector3 = v.position - r.position; d.y = 0
			var L := d.length()
			if modus == "luier" and r.luiers > 0 and L < 4 and r.state == 0 and v.state == 0 and v.vies == 0: main.gooi_luier(); return
			if r.state == 5:
				if randf() < .15: main._e_toets()
				return
			if r.state == 4:
				if kd <= 0:
					if randf() < .6: r.wil.licht = true
					else: r.wil.zwaar = true; r.wil.move = Vector3(signf(r.position.x + .01), 0, 0)
					kd = .7
				return
			if r.state != 0: return
			var gevaar := false
			for e in main.hier(): if e.state == 1 and e.clip_t < e.clip.get("raak", 0) and e.position.distance_to(r.position) < 1.7: gevaar = true
			if gevaar and fmod(t, 3.0) < 1.7: r.wil.blok = true; return
			if v.ligt(): return
			if L > 1.15: r.wil.move = d.normalized(); _om(main, r); return
			if kd <= 0 and r.adem > 22:
				var q := randf()
				if r.mes and modus in ["mes", "meshulp"]: r.wil.zwaar = q < .6; r.wil.licht = q >= .6
				elif r.mes: r.wil.zwaar = q < .7; r.wil.licht = q >= .7; r.wil.move = d.normalized()
				elif r.combo == 2 and r.combo_t < .5: r.wil.zwaar = true
				elif q < .62: r.wil.licht = true
				elif q < .85: r.wil.zwaar = true
				else: r.wil.grijp = true
				kd = .12 if r.wil.licht else .5
			elif r.adem <= 22: r.wil.move = -d.normalized() * .6
		5:
			na += 1
			if main.ft < 1.5: return
			if r.state == 10:
				if main.arm.bezig():
					var a = main.arm
					if modus != "laat" and not (modus == "keellos" and a.fase == "druk" and (a.p > .7 or main.has_meta("klaar_los"))) and not (modus == "vinger2" and a.fase == "kies") or modus == "laat" and a.fase == "span" and a.s < .5 and not a.getrokken: main.set_meta("trek", true)
					elif modus == "laat" and (a.s > .5 or a.getrokken and a.s < .1): main.remove_meta("trek")
					if modus == "vinger2" and a.fase == "kies": r.wil.move = Vector3(0, 0, 1)
					if modus == "vinger2" and a.fase == "kies" and main.has_meta("trek"): main.remove_meta("trek")
					if modus == "keellos" and a.fase == "druk" and a.p > .7 and main.has_meta("trek"): main.remove_meta("trek"); main.set_meta("klaar_los", 1)
					var mo := {"pak": [.9, 1.6], "span": [.8, 2.0], "xr": [], "stil": [.3, 1.2], "gil": [.5, 1.05, 2.2, 4.0], "einde": [.3, 2.0], "na": [.08, 1.4], "kies": [.45], "druk": [1.0, 6.0, 11.0, 15.0], "los": [.6, 3.0]}
					for q in mo.get(a.fase, []): if a.t > q: klik("%s_%s%s_%d" % [modus, a.fase, a.aantal if "aantal" in a else "", int(q * 100)])
					return
				if r.clip_name == "geeft":
					for q in [1.0, 2.0, 3.4, 4.6, 6.4]: if r.clip_t > q: klik("sorry_%d" % int(q * 10))
				if r.clip_name == "poep" and r.clip_t > 2.8: klik("vies_poep")
				return
			if main.slaat:
				if r.stop > 0 and r.clip_name == "grond": klik("grond_%d" % main.slaat.klappen_na)
				if main.slaat.dood:
					if main.ft > 3: r.wil.move = Vector3(0, 0, 1)
				elif r.state == 9 and r.st > .8: r.wil.licht = true
				return
			var v = null
			for e in main.vijanden: if e.lot == "" and not e.weg: v = e; break
			if v == null or (na_t > 0 and t - na_t > 45.0): r.wil.move = Vector3(-r.position.x * .3 if r.position.z > 13 or absf(r.position.x) > main.wereld.B - 1.5 else 0.0, 0, 1).normalized(); _om(main, r); return
			if na_t == 0: na_t = t
			if not v.uitgeschakeld and v.state != 8: v.lot = "?" ; return
			var d: Vector3 = v.position - r.position; d.y = 0
			if d.length() > 1.8: r.wil.move = d.normalized() * .9; _om(main, r); return
			if v.st < 1.4: return
			klik("keuze_" + v.naam)
			var dd: String = {"arm": "armbreuk", "laat": "armbreuk", "vinger": "vingers", "vinger2": "vingers", "keel": "keel", "keellos": "keel"}.get(modus, "")
			if dd != "":
				if main.daad[dd].kan(v): main.doe(dd); return
				v.lot = v.lot if v.lot != "" else "geld"; print("DAAD ", v.naam, " ", v.gebroken, " dood=", v.dood, " arm=", v.has_meta("arm_gespaard"), " ving=", v.has_meta("vingers_gespaard"), " keel=", v.has_meta("keel_gespaard"), " los=", main.stats.get("los", 0)); return
			if modus == "vies" and v.uitgeschakeld:
				for w in ["plas", "kots", "poep"] if modus == "vies" else []:
					if not main.gedaan.has(v.naam + w): main.verneder(w); return
				if not main.gedaan.has(v.naam + "sorry"): main.sorry(); return
			var k: int = {"dood": 3, "hulp": 1, "meshulp": 1, "mes": 2, "steek": 2, "geld": 2}.get(modus, [3, 1, 2][main.vijanden.find(v) % 3]); main.kies(k)
			if v.state == 8 and v.lot == "": main.kies(1)
		6:
			if main.klaar and main.ft > 3.5: klik("einde%d" % main.Thuis.D.nacht)
			if main.klaar and main.ft > 3.8:
				_meet_uit()
				print("golf-seconden %.0f van %.0f  " % [golven, t], pieken); golven = 0.0; pieken = []; print("KLAAR nacht=%d uitgedeeld=%d gekregen=%d D=%s lots=%s breuk=%s t=%.0f" % [main.Thuis.D.nacht - 1, main.stats.uitgedeeld, main.stats.geincasseerd, [main.Thuis.D.geld, main.Thuis.D.tanden, main.Thuis.D.luiers, main.Thuis.D.doden], main.vijanden.map(func(q): return q.lot), main.vijanden.map(func(q): return q.gebroken.keys()), t])
				if campagne or OS.has_environment("DAG"): main.Thuis.begin = "dag"; main._herlaad()
				else: main.get_tree().quit()
		9:
			for q in [1.5, 4.0, 7.0, 10.0]: if main.ft > q: klik("dag%d" % int(q * 10))
			var w: Vector3 = Vector3(0, 0, -9)
			for q in main.dag.punten: if not q.has("af"): w = q.p; break
			var d: Vector3 = w - r.position; d.y = 0; main.cy = lerp_angle(main.cy, atan2(-d.x, -d.z), .04)
			if d.length() > .75: r.wil.move = d.normalized(); _om(main, r)
			for q in main.dag.punten:
				if q.p == w and (d.length() < .95 or main.ft > 14): q.af = 1 if q.has("gezien") or main.ft > 14 else 0; klik("punt%d" % main.dag.punten.find(q)); main.dag.e()
				if q.has("af") and q.af == 0: q.erase("af")
			if main.ft > 34 or OS.has_environment("KRANTNU") and main.ft > 1.4: main.dag.naar_krant()
		10:
			if main.ft > 1.4: klik("krant")
			if main.ft > 1.6:
				print("KRANT ", main.dag.Krant.artikel(main.dag.g).kop)
				if campagne: main.Thuis.begin = "thuis"; main._herlaad()
				else: main.get_tree().quit()
		7:
			if main.ft > 1.5: print("VERLOREN nacht=%d t=%.0f" % [main.Thuis.D.nacht, t])
			if main.ft > 1.5:
				if campagne: main._opnieuw()
				else: main.get_tree().quit()
static var golven := 0.0; static var pieken := []
var na_t := 0.0; var campagne := false; var oud := Vector3.ZERO; var vast_t := 0.0; var uitwijk := 0.0
func _om(main, r) -> void:
	## loop om obstakels heen als we vastzitten
	if r.last_v.length() < .4 and r.state == 0: vast_t += 1
	else: vast_t = maxf(0, vast_t - .5)
	if vast_t > 25: uitwijk = 45; vast_t = 0
	if uitwijk > 0: uitwijk -= 1; r.wil.move = (r.wil.move * .4 + Vector3(-signf(r.position.x + .01), 0, .3)).normalized()

var grip := {}; var meet := {}; var vorig_e := {}; var vorig := 0
func _meet_uit() -> void:
	for k in grip: print("GRIP %s max %.3f gem %.3f" % [k, grip[k][0], grip[k][1] / grip[k][2]])
	for k in meet: var m: Array = meet[k]; print("MEET %-24s eigen max %.3f gem %.3f | ander max %.3f gem %.3f | snelste elleboog %.1f m/s %s" % [k, m[0], m[2] / m[4], m[1], m[3] / m[4], m[5], str(m.slice(6, 9))])
func r_s(r) -> String: return "%d/%s" % [r.state, r.position]
