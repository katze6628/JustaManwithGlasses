extends Node3D
## Een lichaam in het spel. Geen kant-en-klare animaties: alles wordt per beeld berekend.
## houding (moves.gd) -> veren voor impact -> voeten die echt stappen -> armen/benen via IK -> of een ragdoll.
## De invoer zit apart in "wil", zodat later ook een tweede speler over het netwerk dit lichaam kan besturen.

const M := preload("res://scripts/moves.gd")
enum S { VRIJ, AANVAL, GERAAKT, ONTWIJK, GRIJPT, VAST, NEER, OPSTAAN, SMEEKT, KNIEL, DOET }
const BONES := ["hips","spine","chest","neck","head","armL","foreL","handL","armR","foreR","handR","thighL","shinL","footL","thighR","shinR","footR",
	"schL","bamL","elbL","draL","schR","bamR","elbR","draR","knieL","knieR","hpL","hpR"]
const BREUKBOT := ["ondL","ondLd","ondR","ondRd"]      # onderarm voorbij het breekpunt
const HULP := [5,5,6,6,8,8,9,9,12,15,11,14]   # op welk gewricht elk hulpbot zit
const PARENT := [-1,0,1,2,3,2,5,6,2,8,9,0,11,12,0,14,15]
const D2R := PI / 180.0

signal geraakt(slachtoffer, dader, info)
signal gevallen(wie)
signal klap_muur(wie, kracht)

var naam := ""
var game: Node
var wil := {"move": Vector3.ZERO, "licht": false, "zwaar": false, "blok": false, "ontwijk": false, "grijp": false, "gooi": false}
var state: int = S.VRIJ
var st := 0.0                    # tijd in huidige toestand
var hp := 100.0
var hp_max := 100.0
var adem := 100.0                # uithouding
var poise := 100.0
var speler := false
var in_gevecht := false
var uitgeschakeld := false
var dood := false
var target: Node3D
var look_point := Vector3.ZERO
var snelheid := 2.5
var basis_houding: Array = M.RELAX
var plank := 0                   # klappen over met de plank
var plank_node: Node3D
var stop := 0.0                  # hitstop
var tril := 0.0
var vel := Vector3.ZERO          # duwkracht van klappen
var walk := Vector3.ZERO
var yaw := 0.0
var combo := 0
var combo_t := 0.0
var blok_t := 9.0
var stun := 0.0
var partner: Node3D
var worstel := 0.0
var wind := 1.0                  # tempo-factor (vijanden halen trager uit)

var clip: Dictionary = {}
var clip_name := ""
var clip_t := 0.0
var clip_from: Array = []
var clip_hit := false
var clip_speed := 1.0

var skel: Skeleton3D
var J: PackedVector3Array
var base: Array = []
var cur: Array = []
var B: Array[Basis] = []
var HB: Array[Basis] = []           # hulpbotten: verdelen buiging en draaiing over de mouw
var pool := [Vector3.ZERO, Vector3.ZERO]
var opsta := ""
var mi: MeshInstance3D; var botten: MeshInstance3D; var bot_m: ShaderMaterial; var xm: ShaderMaterial
# losse botdelen: 0 kaak links, 1 kaak midden, 2 kaakhoek rechts, 3/4 jukbeen, 5 neus, 6/7 ribben, 8 = kaak van de huid
const LOS := ["bkaakL","bkaakM","bkaakR","bjukL","bjukR","bneus","bribL","bribR","kaak"]
const SPIL := [Vector3(-.050,1.634,-.006), Vector3(0,1.548,-.090), Vector3(.050,1.60,-.004), Vector3(-.050,1.622,-.062), Vector3(.050,1.622,-.062), Vector3(0,1.645,-.098), Vector3(-.115,1.26,-.02), Vector3(.115,1.26,-.02), Vector3(0,1.632,-.008)]
var los_p: Array[Vector3] = []; var los_r: Array[Vector3] = []; var los_k: Array[float] = []     # verplaatsing, draaiing, hoe ver gebroken
var gebroken := {}; var kaak_open := 0.0; var tanden := 20; var pijn_t := 0.0
var parry := .20; var kracht_f := 1.0; var bescherm := 1.0; var luiers := 0; var vies := 0.0
const BREUKNAAM := {"kaak": "ONDERKAAK\nbreuk naast de kin en in de kaakhoek", "jukL": "JUKBEEN EN OOGKAS\nlinks ingedrukt", "jukR": "JUKBEEN EN OOGKAS\nrechts ingedrukt", "neus": "NEUSBEEN\nverbrijzeld en scheef", "ribL": "RIBBEN 5 T/M 8\nlinks gebroken", "ribR": "RIBBEN 5 T/M 8\nrechts gebroken", "arm": "ELLEPIJP, DAARNA SPAAKBEEN\nopen breuk, beide botten door"}

func breek(wat: String, kant: float) -> void:
	## kant: naar welke zijde (in zijn eigen lijf) de klap duwt
	gebroken[wat] = true; pijn_t = 6.0
	match wat:
		"kaak":
			los_p[0] = Vector3(kant * .008 - .004, -.006, .004); los_r[0] = Vector3(.10, kant * .16, .14); los_p[1] = Vector3(kant * .015, -.013, .007); los_r[1] = Vector3(.16, kant * .10, kant * .26); los_p[2] = Vector3(kant * .004 + .006, .003, .006); los_r[2] = Vector3(-.10, kant * -.08, -.16)
			for i in 3: los_k[i] = .001
			verwond(PLEK.kaak * Vector3(-kant, 1, 1), .036, .7, 0, .1); verwond(PLEK.lip, .018, .3, .5, .9); verwond(PLEK.lip + Vector3(-.004, -.008, .002), .010, 0, 0, 1.2)
		"jukL": los_p[3] = Vector3(.007, -.005, .015); los_r[3] = Vector3(.12, .34, .14); los_k[3] = .001; verwond(Vector3(-.045, 1.612, -.075), .036, .9, .5, .5); verwond(Vector3(-.035, 1.632, -.083), .030, .8, 0, .2)
		"jukR": los_p[4] = Vector3(-.007, -.005, .015); los_r[4] = Vector3(.12, -.34, -.14); los_k[4] = .001; verwond(Vector3(.045, 1.612, -.075), .036, .9, .5, .5); verwond(Vector3(.035, 1.632, -.083), .030, .8, 0, .2)
		"neus": los_p[5] = Vector3(kant * .009, -.004, .009); los_r[5] = Vector3(.35, kant * .3, kant * .7); los_k[5] = .001; verwond(PLEK.neus, .026, .8, .8, .15); _bloedneus(1.5)
		"ribL": los_p[6] = Vector3(.020, -.006, .0); los_r[6] = Vector3(.10, .22, .16); los_k[6] = .001
		"ribR": los_p[7] = Vector3(-.020, -.006, .0); los_r[7] = Vector3(.10, -.22, -.16); los_k[7] = .001

func rontgen(aan: bool, groep := -1.0) -> void:
	botten.visible = aan; mi.material_override = xm if aan else null; bot_m.set_shader_parameter("raak", groep); bot_m.set_shader_parameter("gloed", 0.0)
	for h in 2: handen[h].material_override = xm if aan else (hand_m if h == 0 else mi.get_surface_override_material(0))

func _losse_botten(dt: float) -> void:
	pijn_t -= dt
	var doel := .10 if gebroken.has("kaak") else 0.0
	if state == S.GERAAKT or state == S.NEER and not dood: doel += .10 + .05 * sin(rt * 5.0)
	elif moe() > .3 or pijn_t > 0: doel += .06 + .05 * sin(rt * lerpf(2, 4.6, moe()))
	if dood: doel = .20
	if gil > 0.0: doel = lerpf(doel, .42 + .05 * sin(rt * 31.0), gil)
	kaak_open = lerpf(kaak_open, doel, 1.0 - exp(-dt * 14.0) if dt > 0 else 1.0)
	for i in 9:
		if los_k[i] > 0: los_k[i] = minf(1.0, los_k[i] + dt * 9.0)
		var j := 2 if i in [6, 7] else 4; var basis_: Basis = B[j]; var p0: Vector3 = to_l(jp[j])
		var k: float = los_k[i]; var rot := Basis.IDENTITY; var pp: Vector3 = SPIL[i] - J[j]
		if i in [0, 1, 2, 8]:
			var om: Vector3 = SPIL[8]; var op := Basis(Vector3.RIGHT, -kaak_open); pp = om + op * (SPIL[i] - om) - J[j]; rot = op
			if i == 8 and los_k[1] > 0: pp += Vector3(los_p[1].x * .75, -.003, .002) * los_k[1]; rot = rot * Basis(Vector3.FORWARD, -los_r[1].z * .3)
		if k > 0: pp += los_p[i] * k; rot = rot * Basis.from_euler(los_r[i] * k)
		skel.set_bone_pose_position(29 + i, p0 + basis_ * pp); skel.set_bone_pose_rotation(29 + i, (basis_ * rot).get_rotation_quaternion())
# ---- armbreuk: 0 = linkerarm, 1 = rechterarm
var arm_th := [0.0, 0.0]              # knik in de onderarm (radialen)
var arm_vast := [0.0, 0.0]            # 1 = de onderarm wijst met de palm naar arm_top
var arm_top := [Vector3.DOWN, Vector3.DOWN]      # kant (wereld) waar de punt van de knik heen wijst
var arm_uit := [0.0, 0.0]             # hoe ver het bot naar buiten steekt
var arm_bot: Array[Node3D] = [null, null]
var pin := {}                         # deeltjes van het liggende lijf die iemand vasthoudt
var hand_doel := [Vector3.ZERO, Vector3.ZERO]; var hand_w := 0.0
var stuw := 0.0; var bij := false; var gil := 0.0      # liggend maar bij bewustzijn; mond open
# ---- vingers: 0 wijs, 1 middel, 2 ring, 3 pink
var v_kant := -1; var v_b: PackedVector4Array = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]; var v_x: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var hand_m: ShaderMaterial; var x_hand: MeshInstance3D; var x_m: ShaderMaterial
func _vi(f: int, j: int) -> Vector3: var q: Array = mi.mesh.get_meta("vingers")[v_kant][f][j]; return Vector3(q[0], q[1], q[2])
func v_punt(f: int, u: float) -> Vector3: var j := clampi(int(u), 0, 2); return _vi(f, j).lerp(_vi(f, j + 1), u - j)
func vingers_klaar(k: int) -> void:
	v_kant = k; var s := -1.0 if k == 0 else 1.0; var dor := Vector3(s * .70711, .70711, 0); var d := Vector3(s * .70711, -.70711, 0); hand_m.set_shader_parameter("vkant", s); hand_m.set_shader_parameter("vdor", dor); hand_m.set_shader_parameter("vas", d.cross(-dor))
	var kl := [1.42, .47, 1.0, 1.0]; var a := PackedVector3Array(); var b := PackedVector3Array()      # wijsvinger: middenkootje, middelvinger: eerste kootje, ring en pink: gewricht
	for f in 4: v_b[f] = Vector4(0, [1.0, .47, .52, 1.0][f], 0, 0); a.append(_vi(f, 0)); b.append(v_punt(f, v_b[f].y))
	hand_m.set_shader_parameter("vm", a); hand_m.set_shader_parameter("vj", b)
	if x_hand == null:
		x_hand = MeshInstance3D.new(); x_hand.mesh = load("res://assets/handbot.res"); x_m = ShaderMaterial.new(); x_m.shader = load("res://shaders/xhand.gdshader"); x_hand.material_override = x_m; x_hand.visible = false; skel.add_child(x_hand); x_hand.extra_cull_margin = 1.0
		var K: Array = load("res://assets/vingers.res").get_meta("vingers")[1]; var c := PackedVector3Array(); var e := PackedVector3Array(); var kv := func(f, j): return Vector3(K[f][j][0], K[f][j][1], K[f][j][2])
		for f in 4: c.append(kv.call(f, 0)); var u: float = v_b[f].y; var j := clampi(int(u), 0, 2); e.append((kv.call(f, j) as Vector3).lerp(kv.call(f, j + 1), u - j))
		x_m.set_shader_parameter("vm", c); x_m.set_shader_parameter("vj", e); x_m.set_shader_parameter("vdor", Vector3(.70711, .70711, 0)); x_m.set_shader_parameter("vas", Vector3(.70711, -.70711, 0).cross(Vector3(-.70711, -.70711, 0)))
func vingers_zet() -> void:
	hand_m.set_shader_parameter("vb", v_b); hand_m.set_shader_parameter("vx", v_x); x_m.set_shader_parameter("vb", v_b); x_m.set_shader_parameter("vx", v_x)
func v_wereld(f: int, u: float) -> Vector3:
	## waar een punt van de vinger nu in de wereld is
	var h := 7 + v_kant * 3; var s := -1.0 if v_kant == 0 else 1.0; var dor := Vector3(s * .70711, .70711, 0); var as_ := Vector3(s * .70711, -.70711, 0).cross(-dor); var b := v_b[f]; var p := v_punt(f, u); var j := v_punt(f, b.y)
	if u > b.y: p = j + (p - j).rotated(as_, -b.x).rotated(dor, b.z) + dor * v_x[f].x
	p = _vi(f, 0) + (p - _vi(f, 0)).rotated(as_, -b.w); return jp[h] + global_basis * B[h] * (p - J[h]) * maat
func _vingers() -> void:
	if v_kant < 0: return
	var h := 7 + v_kant * 3; hand_m.set_shader_parameter("hb", B[h])
	var spi := Basis.from_scale(Vector3(-1, 1, 1)) if v_kant == 0 else Basis(); var kj: Vector3 = x_hand.get_meta("j") if x_hand.has_meta("j") else (load("res://assets/vingers.res").get_meta("joints") as PackedVector3Array)[10]; x_hand.set_meta("j", kj)
	x_hand.transform = Transform3D(B[h] * spi, to_l(jp[h]) - B[h] * spi * kj)
func arm_mid(k: int) -> Vector3: return (jp[6 + k * 3] + global_basis * B[6 + k * 3] * (J[7 + k * 3] - J[6 + k * 3]) * .5 * maat)
func arm_knik(k: int, th: float) -> void:
	arm_th[k] = th
	for l in links:
		if l[0] == 4 + k * 3 and l[1] == 5 + k * 3: l[2] = _rest_p(l[0]).distance_to(_rest_p(l[1])) * maat * cos(th * .5)
func arm_bloot(k: int) -> void:
	var v := Vector2(1 if k == 0 or bloot.x > 0 else 0, 1 if k == 1 or bloot.y > 0 else 0); bloot = v
	for m in huid_m: m.set_shader_parameter("bloot", v)
var bloot := Vector2.ZERO
func arm_open(k: int) -> void:
	## open breuk: huid van binnenuit doorboord aan de palmzijde
	gebroken["arm"] = k; pijn_t = 30.0
	var d := (J[7 + k * 3] - J[6 + k * 3]).normalized(); var s := -1.0 if k == 0 else 1.0; var palm := Vector3(-s * .70711, -.70711, 0); var r: float = mi.mesh.get_meta("breuk")[k]
	var p := J[6 + k * 3] + (J[7 + k * 3] - J[6 + k * 3]) * .5 + palm * r; var w: Array = [Vector4.ZERO, Vector4.ZERO]; w[k] = Vector4(p.x, p.y, p.z, 1.0)
	for m in huid_m: m.set_shader_parameter("breuk", w)
	verwond(p + d * .012 + Vector3(0, 0, .010), .015, 0, 0, .30); verwond(p - d * .010 - Vector3(0, 0, .012), .012, 0, 0, .22)
	var n := MeshInstance3D.new(); var me: ArrayMesh = load("res://assets/breuk.res"); n.mesh = me; skel.add_child(n); arm_bot[k] = n
	for i in me.get_surface_count():
		var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = [.34, .34, .18, .4][i]; m.metallic_specular = .55; n.set_surface_override_material(i, m)
func _arm(loc: Array[Vector3]) -> void:
	for k in 2:
		var f := 6 + k * 3; var L: Vector3 = J[f + 1] - J[f]; var d := L.normalized(); var s := -1.0 if k == 0 else 1.0; var palm := Vector3(-s * .70711, -.70711, 0)
		var R := B[f] * Basis(d.cross(-palm).normalized(), arm_th[k]) * B[f].transposed(); var M_ := loc[f] + B[f] * L * .5; var p := M_ + R * (loc[f] - M_)
		skel.set_bone_pose_position(38 + k * 2, p); skel.set_bone_pose_position(39 + k * 2, p); skel.set_bone_pose_rotation(38 + k * 2, (R * B[f]).get_rotation_quaternion()); skel.set_bone_pose_rotation(39 + k * 2, (R * HB[3 + k * 4]).get_rotation_quaternion())
		if arm_th[k] > 0.0:
			loc[f + 1] = M_ + R * (loc[f + 1] - M_); B[f + 1] = R * B[f + 1]; jp[f + 1] = to_w(loc[f + 1])
			skel.set_bone_pose_position(f + 1, B[f].transposed() * (loc[f + 1] - loc[f])); skel.set_bone_pose_rotation(f + 1, (B[f].transposed() * B[f + 1]).get_rotation_quaternion())
		var n := arm_bot[k]
		if n:
			var z := (palm * .84 + d * .54).normalized(); var x := Vector3(0, 0, 1).slide(z).normalized() * s; var r: float = mi.mesh.get_meta("breuk")[k]
			n.transform = Transform3D(B[f] * Basis(z.cross(x) * -1.0, x, z).orthonormalized(), loc[f] + B[f] * (L * .5 + palm * (r - .006) - d * .010 - z * .036 * (1.0 - arm_uit[k]))); n.visible = arm_uit[k] > .02 and mi.visible and not botten.visible
var huid_m: Array[ShaderMaterial] = []
var wond: Array[Vector4] = []        # plek in rusthouding + straal
var mate: Array[Vector4] = []        # blauw, snee, bloed, lengte straaltjes
var garde: Array = M.GUARD; var mes := false; var sn_a: PackedVector4Array = []; var sn_b: PackedVector4Array = []; var sn_w: PackedFloat32Array = []; var sn_i := 0; var sn_t := 0.0; var buik_mi: MeshInstance3D; var buik_z: PackedFloat32Array; var mank := 1.0
var wond_n := 0; var wond_t := 0.0; var bloedverlies := 0.0
# plekken op het gezicht: L = zijn linkerkant
var PLEK := {"wenk": Vector3(.036, 1.664, -.083), "oog": Vector3(.035, 1.632, -.083), "jukb": Vector3(.047, 1.608, -.072), "kaak": Vector3(.050, 1.566, -.052), "slaap": Vector3(.070, 1.662, -.035), "voorh": Vector3(.018, 1.692, -.088), "neus": Vector3(.004, 1.612, -.112), "lip": Vector3(.010, 1.576, -.100), "kin": Vector3(.006, 1.545, -.088)}

func verwond(plek: Vector3, straal: float, blauw: float, snee: float, bloed: float) -> void:
	## op dezelfde plek raken maakt het erger
	var j := -1
	for i in wond_n:
		if Vector3(wond[i].x, wond[i].y, wond[i].z).distance_to(plek) < minf(.024, straal * 1.1): j = i
	if j < 0:
		if wond_n < 16: j = wond_n; wond_n += 1
		else:
			j = 0
			for i in 16: if mate[i].x + mate[i].y + mate[i].z < mate[j].x + mate[j].y + mate[j].z: j = i
			mate[j] = Vector4.ZERO
		wond[j] = Vector4(plek.x, plek.y, plek.z, straal)
	var m := mate[j]; mate[j] = Vector4(minf(m.x + blauw, 1.3), minf(m.y + snee, 1.4), minf(m.z + bloed, 1.6), m.w); wond_t = 0.0

# Hoe vaak een plek geraakt/opengaat, naar medische cijfers over vechtsporters:
# wenkbrauw/ooglid 43% en rond het oog 27% van de oogletsels (Fliotsos 2021), neus ruim 10% van alle letsels (Ngai 2008).
const KANS := {"wenk": 43.0, "oog": 14.0, "jukb": 13.0, "neus": 14.0, "lip": 9.0, "kaak": 8.0, "kin": 6.0, "slaap": 6.0, "voorh": 8.0}
# Alvast voor het rontgenbeeld: aandeel breuken bij mishandeling (Ancona 2025): onderkaak 42%, oogkas 25%.
const BREUK := {"onderkaak": .42, "oogkas": .25}
func huid_z(x: float, y: float) -> float:
	## diepte (z) van de buik/borst in rusthouding
	return buik_z[clampi(int(round((y - .88) / .005)), 0, 104) * 61 + clampi(int(round((x + .15) / .005)), 0, 60)]
func jas_z(x: float, y: float) -> float: return (buik_mi.mesh.get_meta("zb") as PackedFloat32Array)[clampi(int(round((y - .88) / .005)), 0, 104) * 61 + clampi(int(round((x + .15) / .005)), 0, 60)]
func snijd(a: Vector3, b: Vector3, breed: float, diep: float, vak := -1) -> void:
	## een snede op het lichaam (rusthouding); de huid trekt daarna uit elkaar
	if sn_a.is_empty():
		sn_a.resize(8); sn_b.resize(8); sn_w.resize(8); buik_mi.visible = true
	var k := vak      # vak 0 en 1 zijn voor de buik, de rest wisselt
	if k < 0: sn_i = 2 + (sn_i - 1) % 6 if sn_i >= 2 else 2; k = sn_i
	if sn_w[k] > 0.0 and vak >= 0: sn_a[k].x = a.x; sn_a[k].y = a.y; sn_a[k].z = a.z
	else: sn_a[k] = Vector4(a.x, a.y, a.z, .0004)
	sn_b[k] = Vector4(b.x, b.y, b.z, diep); sn_w[k] = breed; sn_t = 1.2
func _sneden(dt: float) -> void:
	sn_t -= dt
	for i in 8: sn_a[i].w = lerpf(sn_a[i].w, sn_w[i], 1.0 - exp(-dt * 6.0))
	for q in huid_m: q.set_shader_parameter("sna", sn_a); q.set_shader_parameter("snb", sn_b)
func rust_w(p: Vector3, bot_ := 1) -> Vector3: return jp[bot_] + global_basis * B[bot_] * (p - J[bot_]) * maat      # plek in rusthouding -> wereld
func arm_snede(k: int, u: float, breed: float, diep: float) -> void:
	## afweerletsel: dwars over de buitenkant van de onderarm
	var a := J[6 + k * 3]; var d := (J[7 + k * 3] - a).normalized(); var uit_ := Vector3(-d.y if k == 1 else d.y, absf(d.x), -.75).normalized(); var c := a + d * (J[7 + k * 3] - a).length() * u + uit_ * .042; var l := d.cross(uit_).normalized() * .030 + d * randf_range(-.02, .02); snijd(c - l, c + l, breed, diep); arm_bloot_snede = true
var arm_bloot_snede := false
func _loting(k: Array) -> String:
	var tot := 0.0
	for n in k: tot += KANS[n]
	var r := randf() * tot
	for n in k:
		r -= KANS[n]
		if r <= 0: return n
	return k[0]

func gezicht(kant: float, kracht: float, soort: String) -> bool:
	## kiest een plek en bepaalt of de huid openbarst. Geeft terug of er bloed vloeit.
	var keus: Array = {"kin": ["kin", "lip", "neus"], "plank": ["slaap", "voorh", "wenk"], "recht": ["neus", "oog", "lip", "jukb", "wenk"], "alles": PLEK.keys()}.get(soort, ["jukb", "wenk", "oog", "kaak"])
	var n: String = _loting(keus); var p: Vector3 = PLEK[n]
	if not n in ["neus", "lip", "kin"]: p.x *= kant
	p += Vector3(randf() - .5, randf() - .5, 0) * .010
	var eerder := 0.0
	for i in wond_n: if Vector3(wond[i].x, wond[i].y, wond[i].z).distance_to(p) < .035: eerder += mate[i].x
	var barst := randf() < clampf(kracht * .22 + eerder * .75 - .12, 0, .95) or soort == "plank"
	var bot: bool = n in ["wenk", "jukb", "slaap", "voorh", "lip", "kin"]
	verwond(p, randf_range(.024, .034), .16 + kracht * .20, (.35 + kracht * .30) if barst and bot else 0.0, (.30 + kracht * .25) if barst and n != "neus" else 0.0)
	if n == "neus" and (barst or kracht > 1.2): _bloedneus(.9)
	return barst

func _bloedneus(k: float) -> void:
	for x in [-.0065, .0065]: verwond(PLEK.neus + Vector3(x - PLEK.neus.x, -.013, .010), .010, 0, 0, k * randf_range(.6, 1.0))
func luier_raak() -> void:
	## vol in het gezicht: verblind, kotsen, omvallen
	los(); vies = 1.0; hp = maxf(0, hp - 7); wil.blok = false
	for q in huid_m: q.set_shader_parameter("vies", 1.0)
	stoot(Basis(Vector3.UP, yaw).z, .9, false); vel += Basis(Vector3.UP, yaw).z * 1.4; stop = .09; tril = .8
	walk = Vector3.ZERO; zet(S.DOET); speel("kotsziek")
func _bloeden(dt: float) -> void:
	wond_t -= dt
	if wond_t > 0: return
	wond_t = .12
	for i in wond_n:
		var m := mate[i]
		if m.z > .1: mate[i].w = minf(m.w + .12 * (.010 + .022 * m.z) * (1.0 if m.w < .06 else .35), .10 + .17 * m.z); bloedverlies += .12 * m.z * .01
	if bloedverlies > .06 and not dood and not ligt() and randf() < .10 + minf(.25, bloedverlies * .5): game.drup(self)
	for q in huid_m: q.set_shader_parameter("wond", wond); q.set_shader_parameter("mate", mate)
var hips_pos := Vector3(0, .95, 0)
var jp: PackedVector3Array       # gewrichten in wereldruimte
var jp_prev: PackedVector3Array
var F0: Array = []               # rust-frames van de ledematen
var sx := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]  # heup-pos, heup, rug, borst, hoofd
var sv := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var foot := [Vector3.ZERO, Vector3.ZERO]
var foot_a := [Vector3.ZERO, Vector3.ZERO]
var foot_t := [1.0, 1.0]
var foot_yaw := [0.0, 0.0]
var foot_ya := [0.0, 0.0]
var foot_dur := .22
var foot_w := [0.0, 0.0]         # 1 = voet volgt de houding (knietje)
var hip_h := .95
var rt := randf() * 50.0         # eigen klok
var snap_B: Array[Basis] = []
var snap_pos := Vector3.ZERO
var snap_w := 0.0
var last_dt := .016
# ragdoll
var P: PackedVector3Array
var Q: PackedVector3Array
var links: Array = []
const PR := [.115,.10,.10,.06,.05,.045,.06,.05,.045,.10,.065,.055,.10,.065,.055]
var rag_t := 0.0
var stijf := 0.0                  # zolang > 0 valt hij als een plank
var vast: Array = []
var stijf_kans := .0
var rag_hit_cd := 0.0

var maat := 1.0                    # lengte ten opzichte van het skelet (1 = 1,76 m)
var handen: Array[MeshInstance3D] = []      # 0 = open hand, 1 = vuist
var knip_t := randf() * 4.0; var uitdr := Vector4.ZERO; var slaapt := 0.0
static var _tx := {}
static func tx(n: String) -> Texture2D:
	if not _tx.has(n): _tx[n] = load("res://assets/tx/%s.res" % n) if ResourceLoader.exists("res://assets/tx/%s.res" % n) else null
	return _tx[n]

func _materiaal(o: Dictionary, mesh: ArrayMesh, stijl: Dictionary) -> Material:
	var m := ShaderMaterial.new(); var t := tx(o.tex) if o.tex != "-" else null
	match o.mat:
		"huid":
			m.shader = load("res://shaders/huid.gdshader"); m.set_shader_parameter("stub", stijl.get("stub", mesh.get_meta("stub"))); m.set_shader_parameter("oog", mesh.get_meta("oog")); m.set_shader_parameter("blos", mesh.get_meta("blos", 0.0)); m.set_shader_parameter("stubkl", mesh.get_meta("stubkl", Vector3(.06, .045, .035))); m.set_shader_parameter("wallen", stijl.get("wallen", .15)); m.set_shader_parameter("lichter", stijl.get("lichter", 1.0)); m.set_shader_parameter("elb", PackedVector3Array([J[6], J[9]])); huid_m.append(m)
		"stof", "schoen":
			m.shader = load("res://shaders/stof.gdshader"); m.set_shader_parameter("ruw", .88 if o.mat == "stof" else .5); m.set_shader_parameter("elb", PackedVector3Array([J[6], J[9]])); huid_m.append(m)
			if o.mat == "stof": m.set_shader_parameter("tint", stijl.get("stof", Vector3.ONE))
			var nn := tx(o.get("norm", "-"))
			if nn: m.set_shader_parameter("reli", nn); m.set_shader_parameter("relief", 1.0)
		"oog": m.shader = load("res://shaders/oog.gdshader"); m.set_shader_parameter("oog_y", mesh.get_meta("oog").y); m.set_shader_parameter("rood", stijl.get("rood", .15))
		"haar":
			m.shader = load("res://shaders/haar.gdshader"); var k: Array = o.kl; m.set_shader_parameter("kleur", tx(o.tex)); var kl := Vector3(k[0], k[1], k[2]); m.set_shader_parameter("kl", stijl.get("haar", kl) if not o.has("wimper") else kl); m.set_shader_parameter("grens", .8 if o.has("wimper") else .45); m.set_shader_parameter("kap", 1.0 if o.has("kap") else 0.0); preload("res://scripts/nl_haar.gd").erop(m, stijl.get("haar", kl), o)
		"bril": var b := StandardMaterial3D.new(); b.albedo_color = Color(.012, .012, .014); b.roughness = .24; b.cull_mode = BaseMaterial3D.CULL_DISABLED; return b
		"glas": var b := StandardMaterial3D.new(); b.albedo_color = Color(.8, .88, .9, .06); b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; b.roughness = .12; b.specular_mode = BaseMaterial3D.SPECULAR_DISABLED; b.cull_mode = BaseMaterial3D.CULL_DISABLED; return b
		_: var b := StandardMaterial3D.new(); b.albedo_texture = t; b.roughness = .24; b.cull_mode = BaseMaterial3D.CULL_DISABLED; b.albedo_color = Color(.80, .76, .68) if o.mat == "tand" else Color.WHITE; return b
	m.set_shader_parameter("kleur", t); return m

var stuw_oud := 0.0
func zet_gips(k: int) -> void:
	for m in huid_m: m.set_shader_parameter("gips", Vector2(1 if k == 0 else 0, 1 if k == 1 else 0))
var blik_v := Vector2.ZERO; var blik_d := Vector2.ZERO; var blik_t := 0.0
func _blik(dt: float) -> void:
	if state == S.NEER or in_gevecht: blik_d = Vector2.ZERO
	else:
		blik_t -= dt
		if blik_t <= 0.0: blik_t = randf_range(.4, 2.2); blik_d = Vector2(clampf(gier * .12, -.4, .4) + randf_range(-.22, .22) * randf(), randf_range(-.15, .06))
	blik_v = blik_v.move_toward(blik_d, dt * 9.0); var q := B[4].get_rotation_quaternion(); mi.set_instance_shader_parameter("blik", Vector4(blik_v.x, blik_v.y, 0, 0)); mi.set_instance_shader_parameter("kopq", Vector4(q.x, q.y, q.z, q.w))
func _gezicht(dt: float) -> void:
	## knipperen, dichte ogen, pijn. Een oog dat vaak geraakt is zwelt dicht
	knip_t -= dt
	if knip_t < -.16: knip_t = randf_range(1.8, 6.0)
	var knip := clampf(1.0 - absf(knip_t + .08) / .08, 0, 1) if knip_t < 0 else 0.0
	var weg_ := .62 if dood else (1.0 if uitgeschakeld and state == S.NEER and not bij else 0.0)      # bewusteloos: dicht. dood: halfopen
	slaapt = lerpf(slaapt, weg_, 1.0 - exp(-dt * 5.0)); var zw := [0.0, 0.0]
	for i in wond_n:
		for k in 2:
			var q: Vector3 = PLEK.oog; q.x = absf(q.x) * (-1.0 if k == 0 else 1.0)
			zw[k] = maxf(zw[k], clampf((mate[i].x - .35) * 1.25, 0, .92) * smoothstep(.040, .018, Vector3(wond[i].x, wond[i].y, wond[i].z).distance_to(q)))
	var pijn := 0.0 if uitgeschakeld and state == S.NEER and not bij else (1.0 if state in [S.GERAAKT, S.NEER, S.VAST] else (.55 if state == S.AANVAL else 0.0) + .45 * gewond() + (.4 if pijn_t > 0 else 0.0))
	if stuw > .05: pijn = .30      # ogen wijd open
	var basis_: float = maxf(knip, slaapt) if not dood else slaapt
	uitdr = Vector4(maxf(basis_, zw[0]), maxf(basis_, zw[1]), lerpf(uitdr.z, minf(pijn, 1.0), 1.0 - exp(-dt * 12.0)), 0)
	if stuw > 0.0 or stuw_oud > 0.0:
		stuw_oud = stuw; huid_m[0].set_shader_parameter("stuw", stuw)
	mi.set_instance_shader_parameter("uitdr", uitdr); _blik(dt)
	var vuist := in_gevecht and state != S.NEER or state == S.AANVAL or clip_name in ["grond", "knie", "breekarm"] or plank > 0 or mes
	if garde == M.BUIKVAST and not mes and state != S.AANVAL: vuist = false
	handen[0].visible = not vuist and mi.visible; handen[1].visible = vuist and mi.visible

func setup(mesh: ArrayMesh, g: Node, stijl := {}) -> void:
	game = g; maat = mesh.get_meta("maat"); PLEK = mesh.get_meta("plek")
	J = mesh.get_meta("joints")
	skel = Skeleton3D.new()
	add_child(skel)
	for i in 17:
		skel.add_bone(BONES[i])
		if PARENT[i] >= 0: skel.set_bone_parent(i, PARENT[i])
		var o: Vector3 = J[i] - (J[PARENT[i]] if PARENT[i] >= 0 else Vector3.ZERO)
		skel.set_bone_rest(i, Transform3D(Basis(), o))
		skel.set_bone_pose_position(i, o)
		B.append(Basis()); snap_B.append(Basis())
	for i in 12:
		skel.add_bone(BONES[17 + i]); skel.set_bone_rest(17 + i, Transform3D(Basis(), J[HULP[i]])); skel.set_bone_pose_position(17 + i, J[HULP[i]])
		HB.append(Basis())
	for i in 9:
		skel.add_bone(LOS[i]); skel.set_bone_rest(29 + i, Transform3D(Basis(), SPIL[i])); skel.set_bone_pose_position(29 + i, SPIL[i])
		los_p.append(Vector3.ZERO); los_r.append(Vector3.ZERO); los_k.append(0.0)
	for i in 4:
		skel.add_bone(BREUKBOT[i]); skel.set_bone_rest(38 + i, Transform3D(Basis(), J[6 if i < 2 else 9])); skel.set_bone_pose_position(38 + i, J[6 if i < 2 else 9])
	mi = MeshInstance3D.new()
	mi.mesh = mesh
	skel.add_child(mi)
	mi.skin = skel.create_skin_from_rest_transforms()
	mi.skeleton = NodePath("..")
	mi.extra_cull_margin = 2.0
	var delen: Array = mesh.get_meta("delen")
	for i in delen.size(): mi.set_surface_override_material(i, _materiaal(delen[i], mesh, stijl))
	for n in ["open", "vuist"]:
		var h := MeshInstance3D.new(); h.mesh = mesh.get_meta(n); skel.add_child(h); h.skin = mi.skin; h.skeleton = NodePath(".."); h.extra_cull_margin = 2.0
		if n == "open": hand_m = mi.get_surface_override_material(0).duplicate(); hand_m.set_shader_parameter("hand", 1.0); huid_m.append(hand_m)
		h.material_override = hand_m if n == "open" else mi.get_surface_override_material(0); handen.append(h)
	skel.scale = Vector3.ONE * maat
	for gm in skel.find_children("*", "MeshInstance3D", true, false): gm.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	var bk: ArrayMesh = load(mesh.resource_path.replace(".res", "_buik.res")); buik_z = bk.get_meta("z"); buik_mi = MeshInstance3D.new(); buik_mi.mesh = bk; skel.add_child(buik_mi); buik_mi.skin = mi.skin; buik_mi.skeleton = NodePath(".."); buik_mi.extra_cull_margin = 2.0; buik_mi.visible = false
	var bkm := ShaderMaterial.new(); bkm.shader = load("res://shaders/buik.gdshader"); buik_mi.material_override = bkm; huid_m.append(bkm)
	for i in 16: wond.append(Vector4.ZERO); mate.append(Vector4.ZERO)
	# skelet voor het rontgenbeeld
	var bm: ArrayMesh = load("res://assets/botten.res"); var bj: PackedVector3Array = bm.get_meta("joints"); var sk := Skin.new()
	for i in skel.get_bone_count(): sk.add_bind(i, Transform3D(Basis(), -(bj[i] if i < 17 else (bj[HULP[i - 17]] if i < 29 else (SPIL[i - 29] if i < 38 else bj[6 if i < 40 else 9])))))
	botten = MeshInstance3D.new(); botten.mesh = bm; skel.add_child(botten); botten.skin = sk; botten.skeleton = NodePath(".."); botten.visible = false; botten.extra_cull_margin = 2.0; botten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bot_m = ShaderMaterial.new(); bot_m.shader = load("res://shaders/xbot.gdshader"); botten.material_override = bot_m
	xm = ShaderMaterial.new(); xm.shader = load("res://shaders/xlijf.gdshader")
	jp.resize(17); jp_prev.resize(17)
	F0.resize(17)
	for q in [[5,6,-1],[6,7,-1],[8,9,-1],[9,10,-1],[11,12,1],[12,13,1],[14,15,1],[15,16,1]]:
		var d: Vector3 = (J[q[1]] - J[q[0]]).normalized()
		F0[q[0]] = _frame(d, d.cross(Vector3(0, 0, q[2])).normalized()).transposed()
	base = basis_houding.duplicate(); cur = base.duplicate()
	P.resize(15); Q.resize(15)
	for a in [[0,1],[0,3],[0,6],[1,3],[1,6],[3,6],[0,9],[0,12],[9,12],[1,9],[1,12],[3,9],[6,12],[3,12],[6,9],[1,2],[3,4],[4,5],[6,7],[7,8],[9,10],[10,11],[12,13],[13,14]]:
		links.append([a[0], a[1], _rest_p(a[0]).distance_to(_rest_p(a[1])) * maat])
	plaats(position, yaw)

func _rest_p(i: int) -> Vector3:
	return [J[0], J[3], Vector3(0, 1.70, -.01), J[5], J[6], J[7], J[8], J[9], J[10], J[11], J[12], J[13], J[14], J[15], J[16]][i]

func plaats(p: Vector3, y: float) -> void:
	gier = 0.0; tempo = 0.0; ren = 0.0
	position = p; _grond_(0.0); yaw = y; rotation.y = y
	for i in 2:
		foot[i] = to_w(base[M.LF + i]); foot_a[i] = foot[i]; foot_yaw[i] = yaw; foot_t[i] = 1.0
	solve(0.0)
	jp_prev = jp.duplicate()

var gy := 0.0      # hoogte van de grond onder zijn voeten; in de oude wijk altijd nul, in Bolle niet
func _grond_(dt: float) -> void:
	var h: float = game.wereld.grond(position) if position.x > 3870.0 and game.wereld.has_method("grond") else 0.0
	var nu: float = h if dt <= 0.0 or absf(h - gy) > .6 else lerpf(gy, h, 1.0 - exp(-dt * 14.0))
	if nu != gy: for i in 2: foot[i].y += nu - gy; foot_a[i].y += nu - gy      # de voeten gaan met de stoep mee omhoog
	gy = nu; position.y = gy
func to_w(l: Vector3) -> Vector3: return position + Basis(Vector3.UP, yaw) * l * maat
var zit := false      # zittend in een auto: het lijf volgt de carrosserie, ook als die kantelt
func to_l(w: Vector3) -> Vector3: return global_transform.affine_inverse() * w / maat if zit else Basis(Vector3.UP, -yaw) * (w - position) / maat
func hoofd() -> Vector3: return jp[4] + global_basis * B[4] * Vector3(0, .10, -.05)
func kin() -> Vector3: return jp[4] + global_basis * B[4] * Vector3(0, .01, -.08)
func borst() -> Vector3: return jp[2] + global_basis * B[2] * Vector3(0, .10, -.10)
func buik() -> Vector3: return jp[1] + global_basis * B[1] * Vector3(0, .03, -.10)
func moe() -> float: return clampf(1.0 - adem / 60.0, 0, 1)
func gewond() -> float: return clampf(1.0 - hp / hp_max, 0, 1)
func kan_iets() -> bool: return state == S.VRIJ and not uitgeschakeld
func ligt() -> bool: return state == S.NEER
func punt(n: String) -> Vector3:
	match n:
		"kin": return kin()
		"buik": return buik()
		"borst": return borst()
	return hoofd()

func zet(s: int) -> void:
	state = s; st = 0.0

func speel(n: String, speed := 1.0) -> void:
	clip = M.CLIPS[n]; clip_name = n; clip_t = 0.0; clip_hit = false; clip_speed = speed
	clip_from = cur.duplicate()

# ------------------------------------------------------------------ elke frame
func tick(dt: float) -> void:
	zit = false
	tril = maxf(0, tril - dt * 5.0)
	if stop > 0.0:               # HITSTOP: lichaam bevriest, alleen een korte trilling
		stop -= dt
		skel.position = Vector3(randf() - .5, randf() - .5, randf() - .5) * .035 * tril
		return
	skel.position = Vector3.ZERO
	last_dt = maxf(dt, .001)
	if wond_n > 0: _bloeden(dt)
	if sn_t > 0: _sneden(dt)
	_gezicht(dt)
	rt += dt; st += dt; combo_t += dt
	blok_t = blok_t + dt if (wil.blok and state == S.VRIJ) else 0.0
	var rust := (.62 if gebroken.has("ribL") or gebroken.has("ribR") else 1.0) * 1.0 if state in [S.VRIJ, S.NEER, S.SMEEKT] else .25
	adem = minf(100.0, adem + dt * (9.0 if wil.blok else 19.0) * rust)
	poise = minf(100.0, poise + dt * 16.0)
	if state == S.NEER:
		_ragdoll(dt)
	else:
		_gedrag(dt)
		_beweeg(dt)
	solve(dt)

func _gedrag(dt: float) -> void:
	match state:
		S.VRIJ:
			basis_houding = M.BLOCK if wil.blok else (garde if in_gevecht else basis_houding)
			if in_gevecht and not wil.blok and basis_houding == M.BLOCK: basis_houding = garde
			if wil.ontwijk and adem > 12: _ontwijk()
			elif wil.get("gooi", false) and luiers > 0: _start("werp")
			elif wil.grijp and adem > 8: _start("grijp")
			elif mes and wil.zwaar and adem > 5: _start("steek" if wil.move.dot(-Basis(Vector3.UP, yaw).z) > .4 else "haal")
			elif wil.zwaar and adem > 6: _start("plank" if plank > 0 else ("opstoot" if combo >= 2 and combo_t < .5 else "zwaai"))
			elif wil.licht and adem > 3: _licht()
		S.AANVAL: _aanval(dt)
		S.GERAAKT:
			if clip.is_empty() and st >= stun: zet(S.VRIJ)
		S.ONTWIJK:
			if st > .40: zet(S.VRIJ)
		S.GRIJPT: _worstel(dt)
		S.OPSTAAN:
			basis_houding = garde if in_gevecht else M.RELAX
			if st >= opsta_duur():
				var schuif := Vector3(hips_pos.x, 0, hips_pos.z); var oud := position; position = game.wereld.duw_uit(position + Basis(Vector3.UP, yaw) * schuif * maat, .3); _verhuisd()
				snap_B = B.duplicate(); snap_pos = hips_pos - Basis(Vector3.UP, -yaw) * (position - oud) / maat; snap_w = 1.0; hip_h = hips_pos.y; base = basis_houding.duplicate(); cur = base.duplicate()
				for i in 2: foot[i] = to_w(to_l(jp[13 + i * 3]) * Vector3(1, 0, 1)); foot_a[i] = foot[i]; foot_t[i] = 1.0; foot_yaw[i] = yaw
				pool = [Vector3.ZERO, Vector3.ZERO]; zet(S.VRIJ)
		S.SMEEKT: basis_houding = M.BEG
		S.KNIEL: basis_houding = M.KNEEL
		S.DOET:
			basis_houding = M.KNIELT if clip_name == "eet" else M.RELAX
			if clip_name == "kotsziek" and clip_t > 3.35:      # benen geven het op
				stijf_kans = 0.0; val(-Basis(Vector3.UP, yaw).z * .7, -Basis(Vector3.UP, yaw).z * .6)
				if hp <= 0: uitgeschakeld = true
				return
			if clip.is_empty(): zet(S.VRIJ)
	wil.licht = false; wil.zwaar = false; wil.ontwijk = false; wil.grijp = false; wil.gooi = false

func _licht() -> void:
	if plank > 0: _start("plank"); return
	if mes: _start("snij" if combo % 2 == 0 or combo_t > .7 else "snij2"); return
	var n: String = ["jab", "cross", "hoek"][combo % 3] if combo_t < .55 else "jab"
	if combo_t >= .55: combo = 0
	_start(n)

func _start(n: String) -> void:
	zet(S.AANVAL)
	speel(n, wind * lerpf(1.0, .74, moe()))   # uitgeput = trager en slordiger
	adem = maxf(0, adem - clip.get("uit", 5))
	if clip.get("zwaar", false): game.sfx.speel("pers%d" % (randi() % 3), jp[4], -7, .85 if speler else .75)

func _aanval(_dt: float) -> void:
	if clip.is_empty(): zet(S.VRIJ); return
	var raak: float = clip.get("raak", .2)
	var before := clip_t < raak
	if target and before and clip_name in ["jab","cross","hoek","zwaai","opstoot","plank","grijp","snij","snij2","haal","steek"]:
		# meedraaien en naar het doel toe duwen, zodat de vuist echt aankomt
		var d: Vector3 = target.position - position; d.y = 0
		if d.length() > .05 and clip_t < raak - .06: draai(d, .22)
		var rest := maxf(.03, (raak - clip_t) / clip_speed)
		var gap: float = d.length() - clip.ideaal
		if gap < 1.3 and clip_t > raak * .35: walk = d.normalized() * clampf(gap / rest, -1.2, 4.6)
		else: walk = walk * .8
	elif not before: walk = walk * .82
	if target and before and clip_name == "werp": draai(target.position - position, .25); walk = walk * .85
	target_punt = Vector3.ZERO
	if target and clip.has("doel") and clip_name != "plank" and not target.ligt() and target.state != S.ONTWIJK and target.position.distance_to(position) < clip.bereik + .1:
		target_punt = target.punt(clip.doel) + Basis(Vector3.UP, yaw).z * .10
	if not before and not clip_hit:
		clip_hit = true
		_contact()
		if clip.is_empty(): return
	if clip_t >= clip.duur and state == S.AANVAL:
		clip = {}; zet(S.VRIJ)

func _contact() -> void:
	if clip_name in ["grond", "oprapen", "werp", "schop", "stamp"]: game.contact_speciaal(self, clip_name); return
	if clip_name in ["knie", "kort"]:
		if partner: _tref(partner)
		return
	var t := target
	var ok: bool = t != null and not t.ligt() and t.state != S.ONTWIJK
	if ok:
		var d := t.position - position; d.y = 0
		ok = d.length() < clip.bereik and (-Basis(Vector3.UP, yaw).z).angle_to(d) < 1.05
		if t.state in [S.GRIJPT, S.VAST] and clip_name == "grijp": ok = false
	if clip_name == "grijp":
		if ok and not (t.state == S.AANVAL and t.clip.get("zwaar", false)): pak(t)
		return
	if ok: _tref(t)
	else:
		combo = 0
		game.sfx.speel("zwiep%d" % (2 if clip.get("zwaar", false) else randi() % 2), jp[10], -4)
		if clip.get("zwaar", false) and clip_name != "opstoot":   # mis! je eigen gewicht trekt je mee
			vel += -Basis(Vector3.UP, yaw).z * 2.2
			adem = maxf(0, adem - 8)
			speel("misser"); zet(S.GERAAKT); stun = .7

func _tref(t: Node3D) -> void:
	var c := clip
	var p: Vector3 = t.punt(c.get("doel", "hoofd"))
	var fwd := -Basis(Vector3.UP, yaw).z
	var dir: Vector3 = (fwd + Basis(Vector3.UP, yaw).x * c.get("zij", 0.0) * -.9 * -1.0 + Vector3.UP * c.get("omhoog", 0.0) * 1.1).normalized()
	if c.get("zij", 0.0) < 0: dir = (fwd * .75 - Basis(Vector3.UP, yaw).x).normalized()
	var res: String = t.incasseer(self, c, p, dir)
	if res == "gepareerd":
		stop = .12; tril = .6; speel("dreun"); zet(S.GERAAKT); stun = .9; combo = 0; vel -= fwd * 2.0
		return
	stop = c.stil * (.6 if res == "blok" else 1.0)
	combo += 1; combo_t = 0.0
	if clip_name == "plank":
		plank -= 1
		game.plank_sloeg(self, plank <= 0)

func draai(d: Vector3, k: float) -> void:
	yaw = lerp_angle(yaw, atan2(-d.x, -d.z), 1.0 - pow(1.0 - k, last_dt * 60.0))

# ------------------------------------------------------------------ incasseren
func incasseer(dader: Node3D, c: Dictionary, p: Vector3, dir: Vector3) -> String:
	var naar: Vector3 = dader.position - position; naar.y = 0
	var front := (-Basis(Vector3.UP, yaw).z).angle_to(naar) < 1.4
	var kracht: float = c.get("kracht", 1.0)
	if state == S.VRIJ and wil.blok and front:
		if blok_t < parry:
			geraakt.emit(self, dader, {"soort": "parry", "punt": p, "dir": dir, "kracht": kracht})
			stop = .10; adem = minf(100, adem + 15); return "gepareerd"
		if adem > 6:
			adem = maxf(0, adem - c.schade * 1.5); hp = maxf(1, hp - c.schade * (.45 if c.has("mes") else .12))
			stop = c.stil * .6; tril = .5; vel += dir * c.get("duw", 1.0) * .7
			speel("blokstoot"); stoot(dir, kracht * .35, false)
			geraakt.emit(self, dader, {"soort": "blok", "punt": p, "dir": dir, "kracht": kracht, "mes": c.get("mes", "")}); return "blok"
	var tegen: bool = state == S.AANVAL and clip.get("zwaar", false)    # betrapt tijdens uithalen: extra hard
	var dmg: float = c.schade * (1.35 if tegen else 1.0) * dader.kracht_f
	if speler: dmg *= .72 * bescherm      # iets vergevingsgezinder voor jou
	hp -= dmg; poise -= c.get("poise", 10) * (1.4 if tegen else 1.0)
	stop = c.stil * (1.25 if tegen else 1.0); tril = 1.0
	vel += Vector3(dir.x, 0, dir.z) * c.get("duw", 1.0)
	var ko := hp <= 0
	var soort := "zwaar" if c.get("zwaar", false) else "licht"
	var was_vast := state == S.VAST
	if state in [S.VAST, S.GRIJPT] and (c.get("zwaar", false) or ko or dader != partner): los()
	combo = 0
	if ko:
		hp = 0; uitgeschakeld = true
	if ko or (poise <= 0 and c.get("zwaar", false)):
		poise = 100
		stijf_kans = .5 if ko and c.get("omhoog", 0.0) == 0 else (.65 if ko else .0)
		val(Vector3(dir.x, 0, dir.z).normalized() * (.75 + kracht * .42), Vector3(dir.x, clampf(dir.y, 0, 1) * .45, dir.z) * (1.0 + kracht * .45))
		if ko: soort = "ko"
	else:
		stoot(dir, kracht, c.get("doel", "") == "buik")
		if not (was_vast and state == S.VAST):
			var zw: bool = c.get("zwaar", false)
			speel("buik" if c.get("doel", "") == "buik" else ("dreun" if zw else "geraakt")); zet(S.GERAAKT); stun = .8 if zw else .32
		else: speel("buik")
	geraakt.emit(self, dader, {"soort": soort, "punt": p, "dir": dir, "kracht": kracht, "doel": c.get("doel", ""), "mes": c.get("mes", ""), "tegen": tegen})
	return soort

func stoot(dir: Vector3, k: float, lijf: bool) -> void:
	## impuls in de veren: hoofd klapt weg, romp volgt later
	var d := Basis(Vector3.UP, -yaw) * dir
	var h := Vector3(d.z * 1.0 + maxf(0, d.y) * 1.3, -d.x * 1.25, -d.x * .7)
	if lijf:
		sv[2] += Vector3(-260, 0, 0) * k; sv[3] += Vector3(-240, 0, 0) * k; sv[4] += Vector3(-160, 0, 0) * k
		sv[0] += Vector3(d.x, .5, d.z) * 1.3 * k
	else:
		sv[4] += h * 780 * k; sv[3] += h * 330 * k; sv[2] += h * 170 * k; sv[1] += h * 70 * k
		sv[0] += Vector3(d.x, -.35, d.z) * .75 * k

func val(v: Vector3, kop: Vector3) -> void:
	## van levend lichaam naar ragdoll, met behoud van beweging
	if state in [S.GRIJPT, S.VAST]: los()
	zet(S.NEER); clip = {}; rag_t = 0.0; walk = Vector3.ZERO
	var src := [0, 3, -1, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
	for i in 15: P[i] = jp[src[i]] if src[i] >= 0 else hoofd()
	# eerst alle gewrichten rustig op lengte brengen, zodat er geen schok ontstaat
	for it in 24:
		for l in links: _lengte(l)
		for i in 15: P[i].y = maxf(P[i].y, gy + PR[i])
	var plat := Vector3(v.x, 0, v.z); var voor := -Basis(Vector3.UP, yaw).z
	stijf = 0.0; vast.clear()
	if stijf_kans > randf():
		# "plank": het licht gaat uit en hij valt stijf om, voeten blijven staan
		stijf = .62
		for q in [[9,11],[12,14],[0,2],[1,10],[1,13],[3,5],[6,8],[9,14],[12,11],[2,9],[2,12]]: vast.append([q[0], q[1], P[q[0]].distance_to(P[q[1]])])
	for i in 15:
		var h := clampf((P[i].y - gy) / 1.6, 0, 1.1)
		var u := Vector3(last_v.x, 0, last_v.z) * .4 + (plat * h if stijf > 0 else plat * (.35 + .65 * h))
		if i == 2: u += kop
		elif i in [1, 3, 6]: u += Vector3(kop.x, 0, kop.z) * .30
		if stijf <= 0:      # door de knieen: heupen zakken, knieen klappen naar voren
			if i in [0, 9, 12]: u += Vector3(0, -1.1, 0) - voor * .25
			elif i in [10, 13]: u += voor * (.9 if i == 10 else .55)
			elif i in [5, 8]: u += Vector3(0, -.6, 0)
		if i in [11, 14]: u = Vector3.ZERO
		Q[i] = P[i] - u / 120.0
	vel = Vector3.ZERO
	if plank > 0: game.plank_valt(self)
	if mes: game.mes.val(self)

func sta_op() -> void:
	pin.clear(); arm_vast = [0.0, 0.0]; bij = false; gil = 0.0
	snap_B = B.duplicate(); snap_pos = position
	var hw: Vector3 = P[0]; var as_ := P[1] - P[0]
	var voor := (P[6] - P[3]).cross(P[1] - P[0])     # borstrichting: rechts x omhoog = achter
	var buikzijde := voor.y > 0                      # achterkant boven = op je buik
	as_.y = 0
	var nieuw := atan2(as_.x, as_.z) if not buikzijde else atan2(-as_.x, -as_.z)
	var old := global_basis
	yaw = nieuw; rotation.y = yaw
	position = game.wereld.duw_uit(Vector3(hw.x, gy, hw.z), .33); _verhuisd()
	var conv := Basis(Vector3.UP, -yaw) * old
	for i in 17: snap_B[i] = conv * B[i]
	snap_pos = to_l(hw); snap_w = 1.0
	base = M.RISE.duplicate(); cur = base.duplicate(); hip_h = (hw.y - gy) / maat
	for i in 2:
		foot[i] = to_w(base[M.LF + i]); foot_a[i] = foot[i]; foot_t[i] = 1.0; foot_yaw[i] = yaw
	for i in 5: sx[i] = Vector3.ZERO; sv[i] = Vector3.ZERO
	opsta = "op_buik" if buikzijde else "op_rug"
	zet(S.OPSTAAN); op_t = 9.0; op_oud = Vector3.ZERO; adem = maxf(adem, 45)

func op_knieen(naar: Vector3, plek: Vector3) -> void:
	## van liggend naar op zijn knieen, met zijn gezicht naar `naar`
	sta_op(); var oud := Basis(Vector3.UP, yaw); var hw := to_w(snap_pos); position = plek; _grond_(0.0); var d := naar - plek
	yaw = atan2(-d.x, -d.z); rotation.y = yaw; var conv := Basis(Vector3.UP, -yaw) * oud
	for i in 17: snap_B[i] = conv * snap_B[i]
	snap_pos = to_l(hw); snap_w = 1.0; basis_houding = M.KNIELT; base = M.KNIELT.duplicate(); cur = base.duplicate(); hip_h = .5
	for i in 2: foot[i] = to_w(base[M.LF + i]); foot_a[i] = foot[i]; foot_t[i] = 1.0; foot_yaw[i] = yaw
	zet(S.DOET); speel("eet")

func _ontwijk() -> void:
	zet(S.ONTWIJK); clip = {}; adem -= 13
	var m: Vector3 = wil.move
	if m.length() < .1: m = Basis(Vector3.UP, yaw).z
	vel += m.normalized() * 5.2
	var l := Basis(Vector3.UP, -yaw) * m.normalized()
	sv[0] += Vector3(l.x * .6, -2.4, l.z * .6); sv[3] += Vector3(l.z * 190, 0, -l.x * 260); sv[2] += Vector3(l.z * 120, 0, -l.x * 170)
	game.sfx.speel("zwiep0", jp[2], -12, .7)

# ------------------------------------------------------------------ worstelen
func pak(t: Node3D) -> void:
	partner = t; t.partner = self
	clip = {}; t.clip = {}
	zet(S.GRIJPT); t.zet(S.VAST); worstel = 0.0; t.worstel = 0.0
	stop = .05; t.stop = .05
	stoot(-Basis(Vector3.UP, yaw).z, .2, false); t.stoot(-Basis(Vector3.UP, yaw).z, .45, false)
	game.sfx.speel("stap0", t.jp[2], 4, .7)
	game.gegrepen(self, t)

func los() -> void:
	if partner:
		var p := partner
		partner = null; p.partner = null
		if p.state in [S.GRIJPT, S.VAST]: p.zet(S.VRIJ); p.clip = {}
	if state in [S.GRIJPT, S.VAST]: zet(S.VRIJ); clip = {}

func breek_los() -> void:
	## slachtoffer duwt zich vrij
	var p := partner
	if not p: return
	los()
	speel("duw"); zet(S.GERAAKT); stun = .3
	var d := (p.position - position).normalized()
	p.vel += d * 3.6; p.speel("dreun"); p.zet(S.GERAAKT); p.stun = .7
	p.stoot(d, .7, false)
	game.sfx.speel("blok", jp[2], 0, .8)

func _worstel(_dt: float) -> void:
	if not partner: zet(S.VRIJ); return
	basis_houding = M.HOLD; partner.basis_houding = M.HELD
	var bezig := not clip.is_empty()
	if bezig:
		var raak: float = clip.get("raak", .2)
		if clip_t >= raak and not clip_hit:
			clip_hit = true
			if clip_name in ["knie", "kort"]: _tref(partner)
			elif clip_name == "gooi": _gooi(); return
		return
	if wil.licht and mes and adem > 4: speel("kort"); adem -= 5
	elif wil.licht and adem > 6: speel("knie", lerpf(1, .8, moe())); adem -= 9
	elif wil.zwaar and adem > 6: speel("gooi"); adem -= 14; game.sfx.speel("pers1", jp[4], -4, .8)
	elif st > (4.2 if speler else 3.0): partner.breek_los()

func _gooi() -> void:
	var t := partner
	var d: Vector3 = wil.move
	if d.length() < .2: d = -Basis(Vector3.UP, yaw).z
	d = d.normalized()
	var c := clip
	los()
	clip = c; clip_name = "gooi"; clip_hit = true
	t.hp = maxf(1.0 if t.speler else 0.0, t.hp - 8)
	if t.hp <= 0: t.uitgeschakeld = true
	t.stijf_kans = 0.0; t.val(d * 4.3, d * .6)
	stop = .06; t.stop = .03
	zet(S.AANVAL)   # de gooibeweging uitspelen
	game.sfx.speel("zwiep2", t.jp[2], 2, .7)
	game.gegooid(self, t)

# ------------------------------------------------------------------ verplaatsen
func _beweeg(dt: float) -> void:
	var m: Vector3 = wil.move
	var sp := snelheid * (.72 if speler and not in_gevecht else 1.0) * (1.0 - .35 * moe()) * (1.0 - .25 * gewond()) * mank
	if state in [S.VRIJ, S.SMEEKT]:
		if wil.blok: sp *= .45
		var rustig: bool = speler and not in_gevecht and not wil.blok and state == S.VRIJ
		if rustig: _wandel(m, sp, dt)
		else: walk = walk.lerp(m * sp, 1.0 - exp(-dt * 9.0)); gier = 0.0
		if in_gevecht and target and not target.uitgeschakeld and position.distance_to(target.position) < 6.0: draai(target.position - position, .16)
		elif state == S.SMEEKT and target: draai(target.position - position, .1)
		elif m.length() > .1 and not rustig: draai(m, .13)
	elif state == S.GRIJPT and partner:
		walk = walk.lerp(m * 1.1, 1.0 - exp(-dt * 6.0))
		draai(partner.position - position, .3)
	elif state == S.VAST and partner:
		walk = Vector3.ZERO
		draai(partner.position - position, .3)
		var wens: Vector3 = partner.position - Basis(Vector3.UP, partner.yaw).z * (.62 + .03 * sin(rt * 7.0))
		position = position.lerp(wens, 1.0 - exp(-dt * 16.0))
	elif state != S.AANVAL: walk = walk.lerp(Vector3.ZERO, 1.0 - exp(-dt * 8.0))
	vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 5.2))
	vel.y = 0
	var voor := position
	position += (walk + vel) * dt
	_grond_(dt)
	var na: Vector3 = game.wereld.duw_veilig(voor, position, .30) if game.wereld.has_method("duw_veilig") else game.wereld.duw_uit(position, .30)
	if na.distance_to(position) > .30: na = position.move_toward(na, .30)      # diep in een auto beland: er in een paar beelden uit schuiven, niet verspringen
	if na.distance_to(position) > .001 and vel.length() > 2.0 and state == S.GERAAKT:
		klap_muur.emit(self, vel.length()); stoot(-(na - position).normalized(), .5, false); vel *= .1
	na.y = position.y; position = na
	rotation.y = yaw
	last_v = (position - voor) / maxf(dt, .001)
var last_v := Vector3.ZERO
# rustig lopen: gewicht dat op gang komt en afremt, en een lijf dat eerst draait en dan pas die kant op gaat
var gier := 0.0; var tempo := 0.0; var ren := 0.0; var stop_t := 0.0
func _wandel(m: Vector3, sp: float, dt: float) -> void:
	var wens := m.length() * sp; var an := 0.0
	if m.length() > .1:
		an = angle_difference(yaw, atan2(-m.x, -m.z)); var mx := lerpf(5.6, 3.6, smoothstep(2.0, 4.5, tempo)); wens *= clampf(cos(an) * .75 + .30, .12, 1.0)      # scherpe bocht: eerst inhouden
		gier = lerpf(gier, clampf(an * 7.5, -mx, mx), 1.0 - exp(-dt * 11.0))
	else: gier = lerpf(gier, 0.0, 1.0 - exp(-dt * 12.0))
	yaw = wrapf(yaw + gier * dt, -PI, PI); var acc := lerpf(3.4, 5.2, smoothstep(.3, 1.4, tempo)) if wens > tempo else lerpf(4.2, 6.5, smoothstep(1.5, 4.0, tempo)); tempo = move_toward(minf(tempo, walk.length() + .4), wens, acc * dt)
	var ri: Vector3 = -Basis(Vector3.UP, yaw).z
	if m.length() > .1 and absf(an) < 1.2: ri = ri.slerp(m.normalized(), .35).normalized() if absf(an) > .001 else ri
	walk = ri * tempo

# ------------------------------------------------------------------ houding -> botten
func _ease(x: float, e: String) -> float:
	match e:
		"in": return x * x * x * .55 + x * x * .45
		"uit": return 1.0 - pow(1.0 - x, 3.0)
	return x * x * (3.0 - 2.0 * x)

func _pose(dt: float) -> void:
	var k := 1.0 - exp(-dt * (13.0 if state != S.OPSTAAN else 5.0))
	var doel_h: Array = M.monster("wacht", rt * wacht_v + wacht_o, true) if basis_houding == M.GUARD else basis_houding
	for i in M.COUNT: base[i] = base[i].lerp(doel_h[i], k)
	if clip.is_empty():
		for i in M.COUNT: cur[i] = cur[i].lerp(base[i], minf(1.0, dt * 22.0) if dt > 0 else 1.0)
		foot_w = [move_toward(foot_w[0], 0, dt * 7), move_toward(foot_w[1], 0, dt * 7)]
		return
	clip_t += dt * clip_speed
	if clip.has("mo"):
		var ms := M.monster(clip.mo, clip_t); var inn := smoothstep(0.0, .09, clip_t); var uit := smoothstep(clip.duur - .16, clip.duur, clip_t)
		for i in M.COUNT: cur[i] = clip_from[i].lerp(ms[i], inn).lerp(base[i], uit)
		if clip_t >= clip.duur and state != S.AANVAL: clip = {}
		return
	var keys: Array = clip.keys
	var t0 := 0.0; var a := {}; var n := keys.size(); var idx := n
	for i in n:
		if clip_t < keys[i][0]: idx = i; break
	var t1: float; var ez := ""
	if idx < n: t1 = keys[idx][0]; ez = keys[idx][2]
	else: t1 = clip.duur
	if idx > 0: t0 = keys[idx - 1][0]; a = keys[idx - 1][1]
	var x := _ease(clampf((clip_t - t0) / maxf(.001, t1 - t0), 0, 1), ez)
	var b: Dictionary = keys[idx][1] if idx < n else {}
	for i in M.COUNT:
		var pa: Vector3 = clip_from[i] if idx == 0 else a.get(i, base[i])
		cur[i] = pa.lerp(b.get(i, base[i]), x)
	if clip.has("voet"):
		foot_w[1] = clampf(clip_t / .08, 0, 1) * clampf((clip.duur - clip_t) / .16, 0, 1)
	if clip_t >= clip.duur and state != S.AANVAL: clip = {}

func _veren(dt: float) -> void:
	const K := [120.0, 95.0, 130.0, 150.0, 190.0]
	const C := [12.0, 11.0, 11.0, 11.5, 12.5]
	var n := maxi(1, ceili(dt / .008)); var h := dt / n
	for j in n:
		for i in 5:
			sv[i] += (-K[i] * sx[i] - C[i] * sv[i]) * h
			sx[i] += sv[i] * h
	for i in range(1, 5): sx[i] = sx[i].limit_length([0, 14, 18, 22, 55][i])
	sx[0] = sx[0].limit_length(.22)

func _voeten(dt: float) -> void:
	var v := last_v; var sp := v.length()
	foot_dur = clampf(.27 - sp * .028, .13, .27)
	var err := [0.0, 0.0]; var want := [Vector3.ZERO, Vector3.ZERO]
	for i in 2:
		var l: Vector3 = cur[M.LF + i]; l.y = 0
		want[i] = to_w(l) + v * (foot_dur * .5 + .11)
		want[i] = game.wereld.duw_uit(want[i], .06)
		err[i] = foot[i].distance_to(to_w(l)) + absf(angle_difference(foot_yaw[i], yaw)) * .16
	for i in 2:
		if foot_t[i] < 1.0:
			foot_t[i] = minf(1.0, foot_t[i] + dt / foot_dur)
			var x: float = foot_t[i]; var e := x * x * (3 - 2 * x)
			foot_a[i] = foot_a[i]
			foot[i] = foot_a[i].lerp(want[i], e); foot[i].y = gy + sin(x * PI) * (.05 + minf(.09, sp * .03)) * (1.0 if foot_y0[i] <= 0.0 else .25) + foot_y0[i] * (1.0 - e)
			foot_yaw[i] = lerp_angle(foot_ya[i], yaw, e)
			if foot_t[i] >= 1.0:
				foot[i].y = gy; foot_y0[i] = 0.0
				if sp > .5: game.stap(self, foot[i], sp)
	var drempel := .10 + minf(.16, sp * .07)
	var w := 0 if err[0] > err[1] else 1
	if foot_t[0] >= 1.0 and foot_t[1] >= 1.0 and err[w] > drempel and foot_w[w] < .1:
		foot_t[w] = 0.0; foot_a[w] = foot[w]; foot_ya[w] = foot_yaw[w]
	elif err[w] > .62 and foot_t[w] >= 1.0: foot_t[w] = 0.0; foot_a[w] = foot[w]; foot_ya[w] = foot_yaw[w]

func _eu(v: Vector3) -> Basis: return Basis.from_euler(v * D2R)
func _frame(d: Vector3, h: Vector3) -> Basis: return Basis(h, d, h.cross(d))

func _limb(i: int, a: Vector3, t: Vector3, pole: Vector3) -> void:
	## twee-bots IK: bot i en i+1, vanaf a naar t
	var l1 := (J[i + 1] - J[i]).length(); var l2 := (J[i + 2] - J[i + 1]).length()
	var d := t - a; var L := clampf(d.length(), MINL, (l1 + l2) * .997); var n := d.normalized()
	var p := pole - n * pole.dot(n)
	if p.length() < .01: p = Vector3(0, 0, 1) - n * n.z
	p = p.normalized()
	var c := clampf((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1)
	var mid := a + n * l1 * c + p * l1 * sqrt(1 - c * c); var end := a + n * L
	var h := p.cross(n)
	B[i] = _frame((mid - a).normalized(), h) * F0[i]
	B[i + 1] = _frame((end - mid).normalized(), h) * F0[i + 1]

func opsta_duur() -> float: return M.MOCAP[opsta].n / 30.0 / OPSTA_V - .02
const OPSTA_V := 2.0
var op_oud := Vector3.ZERO; var op_t := 9.0
func _uit_opname() -> void:
	## opstaan van de grond: rechtstreeks uit de opname, alle botten
	var c: Dictionary = M.MOCAP[opsta]; var d: PackedFloat32Array = c.data; var f := clampf(st * 30.0 * OPSTA_V, 0, c.n - 1.01); var i := int(f); var x := f - i; var a := i * int(c.k); var b := a + int(c.k)
	hips_pos = Vector3(d[a], d[a + 1], d[a + 2]).lerp(Vector3(d[b], d[b + 1], d[b + 2]), x) - Vector3(d[0], 0, d[2])
	# het lijf schuift echt mee over de vloer, zodat muren hem tegenhouden (en hij niet achteraf terugspringt)
	var hx := Vector3(hips_pos.x, 0, hips_pos.z); var stap_ := hx - op_oud if st > op_t else Vector3.ZERO; op_oud = hx; op_t = st
	position = game.wereld.duw_uit(position + Basis(Vector3.UP, yaw) * stap_ * maat, .3); hips_pos.x = 0; hips_pos.z = 0
	for j in 17:
		var p := 3 + j * 4
		B[j] = Basis(Quaternion(d[a + p], d[a + p + 1], d[a + p + 2], d[a + p + 3]).normalized().slerp(Quaternion(d[b + p], d[b + p + 1], d[b + p + 2], d[b + p + 3]).normalized(), x))
	head_q = B[4].get_rotation_quaternion()

func solve(dt: float) -> void:
	if state == S.NEER: _uit_ragdoll()
	elif state == S.OPSTAAN: _uit_opname()
	else: _uit_houding(dt)
	if snap_w > 0.0 and state != S.NEER:
		snap_w = maxf(0, snap_w - dt / snap_d)
		if snap_w <= 0.0: snap_d = .45
		var w := snap_w * snap_w * (3 - 2 * snap_w)
		for i in 17: B[i] = Basis(B[i].get_rotation_quaternion().slerp(snap_B[i].get_rotation_quaternion(), w))
		hips_pos = hips_pos.lerp(snap_pos, w)
		if state in [S.DOET, S.KNIEL] and dt > 0:      # armen opnieuw oplossen, zodat ze ook tijdens de overgang om het lijf heen gaan
			var p2 := hips_pos + B[0] * (J[1] - J[0]) + B[1] * (J[2] - J[1])
			for i in 2:
				var bi := 5 + i * 3; var sh := p2 + B[2] * (J[bi] - J[2] + schuif[i]); var h := (arm_eind[i] as Vector3).lerp(to_l(snap_h[i]), w); var oude := hand_w; hand_w = minf(hand_w, 1.0 - w)
				var vr := _vrije_arm(sh, h, B[2] * Vector3(-.5 if i == 0 else .5, -1, .5), i, dt); hand_w = oude; _limb(bi, sh, vr[0], vr[1]); B[bi + 2] = B[bi + 1]
	for i in 17:
		var pb: Basis = B[PARENT[i]] if PARENT[i] >= 0 else Basis()
		skel.set_bone_pose_rotation(i, (pb.transposed() * B[i]).get_rotation_quaternion())
	skel.set_bone_pose_position(0, hips_pos)
	jp_prev = jp.duplicate()
	var R := Basis(Vector3.UP, yaw)
	var loc: Array[Vector3] = []
	loc.resize(17)
	for i in 17:
		loc[i] = hips_pos if i == 0 else loc[PARENT[i]] + B[PARENT[i]] * (J[i] - J[PARENT[i]])
		if i in [5, 8]:      # de schouder schuift echt mee op de borstkas
			var z := (i - 5) / 3
			if state in [S.NEER, S.OPSTAAN]: schuif[z] = schuif[z] * exp(-dt * 6.0)
			loc[i] += B[2] * schuif[z]; skel.set_bone_pose_position(i, J[i] - J[2] + schuif[z])
		jp[i] = position + R * loc[i] * maat
	if state == S.OPSTAAN and dt > 0:      # hoofd, handen en voeten mogen ook niet door de muur
		var c := Vector3.ZERO
		for i in [4, 7, 10, 12, 13, 15, 16]:
			var q: Vector3 = game.wereld.duw_uit(jp[i], .09) - jp[i]
			if absf(q.x) > absf(c.x): c.x = q.x
			if absf(q.z) > absf(c.z): c.z = q.z
		if c != Vector3.ZERO:
			c = c.limit_length(.12); position += c
			for i in 17: jp[i] += c
	_hulpbotten(); _losse_botten(dt); _arm(loc); _vingers()
	for i in 12:
		skel.set_bone_pose_position(17 + i, loc[HULP[i]]); skel.set_bone_pose_rotation(17 + i, HB[i].get_rotation_quaternion())

func _hulpbotten() -> void:
	for s in 2:
		var a := 5 + s * 3; var o := s * 4
		var d0 := (J[a + 1] - J[a]).normalized(); var d := (B[2].transposed() * (B[a] * d0)).normalized()
		var arc := Quaternion(d0, d) if d0.dot(d) > -.999 else Quaternion.IDENTITY
		var qa := B[a].get_rotation_quaternion(); var qf := B[a + 1].get_rotation_quaternion(); var qs := (B[2].get_rotation_quaternion() * arc).normalized()
		HB[o] = Basis(qs); HB[o + 1] = Basis(qs.slerp(qa, .5)); HB[o + 2] = Basis(qa.slerp(qf, .5)); HB[o + 3] = Basis(qf.slerp(B[a + 2].get_rotation_quaternion(), .75))
		var t := 11 + s * 3
		HB[8 + s] = Basis(B[t].get_rotation_quaternion().slerp(B[t + 1].get_rotation_quaternion(), .5)); HB[10 + s] = Basis(B[0].get_rotation_quaternion().slerp(B[t].get_rotation_quaternion(), .5))

# ---- lopen: echte opnames, tempo volgt de snelheid zodat de voeten niet schuiven
var loop_w := 0.0; var loop_f := randf(); var loop_pt := [0.0, 0.0]
static func _loopbeeld(n: String, f: float) -> PackedVector3Array:
	var c: Dictionary = M.MOCAP[n]; var x: float = fposmod(f, 1.0) * float(c.n); var i: int = int(x) % int(c.n); var j: int = (i + 1) % int(c.n); var w: float = x - floorf(x); var d: PackedFloat32Array = c.data; var a := i * int(c.k); var b := j * int(c.k); var u := PackedVector3Array(); u.resize(M.COUNT + 1)
	for q in M.COUNT + 1: u[q] = Vector3(d[a + q * 3], d[a + q * 3 + 1], d[a + q * 3 + 2]).lerp(Vector3(d[b + q * 3], d[b + q * 3 + 1], d[b + q * 3 + 2]), w)
	return u
# hardlopen: een voet staat kort op de grond, daartussen zweeft het lijf. [fase, hoogte, plek (- = voor), kanteling]
const RENVOET := [[.34, .035, .50, -.85], [.46, .27, .52, -1.25], [.60, .37, .16, -1.05], [.74, .27, -.26, -.45], [.87, .13, -.47, .10], [.96, .035, -.42, .16]]
static func _renpunt(j: int) -> Vector4:
	var n := RENVOET.size()
	if j < 0: return Vector4(.17, 0.0, .05, -.20)
	if j >= n: return Vector4(1.0, 0.0, -.40, .10) if j == n else Vector4(1.17, 0.0, .05, 0.0)
	return Vector4(RENVOET[j][0], RENVOET[j][1], RENVOET[j][2], RENVOET[j][3])
static func _renvoet(f: float, reik_: float) -> Vector3:
	## geeft (hoogte, plek, kanteling) op dit punt van de pas
	f = fposmod(f, 1.0)
	if f < .34: var u := f / .34; return Vector3(.035 * smoothstep(.55, 1.0, u), lerpf(-.40, .50, u) * reik_, lerpf(.10, 0.0, minf(1.0, u * 4.0)) - .85 * smoothstep(.5, 1.0, u))
	var K := RENVOET; var n := K.size(); var i := 0
	while i < n - 1 and f > K[i + 1][0]: i += 1
	var a: Vector4 = _renpunt(i - 1); var b: Vector4 = _renpunt(i); var c: Vector4 = _renpunt(i + 1); var d: Vector4 = _renpunt(i + 2); var h := c.x - b.x; var x := clampf((f - b.x) / h, 0, 1); var m0 := (c - a) / maxf(.01, c.x - a.x) * h; var m1 := (d - b) / maxf(.01, d.x - b.x) * h; var x2 := x * x; var x3 := x2 * x
	var q := b * (2 * x3 - 3 * x2 + 1) + m0 * (x3 - 2 * x2 + x) + c * (-2 * x3 + 3 * x2) + m1 * (x3 - x2); return Vector3(maxf(q.y, 0.0), q.z * reik_, q.w)
func _loopglad(n: String, f: float) -> PackedVector3Array:
	## opname met vloeiende tussenstappen in plaats van rechte lijntjes
	var N: float = M.MOCAP[n].n; var x := fposmod(f, 1.0) * N; var i := floorf(x); var w := x - i; var a := _loopbeeld(n, (i - 1) / N); var b := _loopbeeld(n, i / N); var c := _loopbeeld(n, (i + 1) / N); var d := _loopbeeld(n, (i + 2) / N)
	for q in b.size(): b[q] = b[q].cubic_interpolate(c[q], a[q], d[q], w)
	return b
var loop_aan := false; var foot_y0 := [0.0, 0.0]
func _lopen_speler(dt: float) -> void:
	var l := Basis(Vector3.UP, -yaw) * last_v; var v := l.length(); var bezig_: bool = state == S.VRIJ and not in_gevecht and not wil.blok and clip.is_empty(); var wil_: bool = bezig_ and v > .12 and -l.z > v * .35
	if wil_ and loop_w <= 0.0: loop_f = (.53 if to_l(foot[0]).z < to_l(foot[1]).z else .03)      # vertrek met het been dat achter staat
	if loop_aan and not wil_:      # stoppen: de voet die nog in de lucht is, maakt zijn pas af
		for i in 2: if foot[i].y - gy > .012: foot_t[i] = 0.0; foot_a[i] = foot[i]; foot_y0[i] = foot[i].y - gy; foot_ya[i] = foot_yaw[i]
	loop_aan = wil_
	loop_w = move_toward(loop_w, 1.0 if wil_ else 0.0, dt * (3.6 if wil_ else 3.0)); ren = lerpf(ren, smoothstep(2.35, 3.5, v), 1.0 - exp(-dt * 5.0))
	if loop_w <= 0.0: return
	var moe_ := clampf(moe() * .8 + gewond() * .9, 0, 1); var a := _loopglad("loop", loop_f); var b := _loopglad("loop_moe", loop_f) if moe_ > .02 else a; var st_: float = lerpf(a[M.COUNT].z, b[M.COUNT].z, moe_); var k := clampf(sqrt(maxf(v, .25) / 1.45), .45, 1.22); var Tr := lerpf(.76, .66, smoothstep(2.5, 5.0, v)); loop_f = fposmod(loop_f + dt * lerpf(v / (st_ * k * maat), 1.0 / Tr, ren), 1.0)
	var e := loop_w * loop_w * (3.0 - 2.0 * loop_w); var u := []; for i in M.COUNT: u.append((a[i] as Vector3).lerp(b[i], moe_))
	var pt := [0.0, 0.0]; for i in 2: pt[i] = lerpf(a[M.COUNT][i], b[M.COUNT][i], moe_); u[M.LF + i].z *= k
	# houding van het lijf hoort bij het tempo: slenteren is klein en rechtop, stevig doorlopen gaat met meer heup en meer arm
	var vl := clampf(v / 1.5, .35, 1.25); var ph := TAU * (loop_f - .03); u[M.HP].x *= 1.35; u[M.HP].y *= vl; u[M.HR] = Vector3(u[M.HR].x * lerpf(.35, 1.0, vl * .8), u[M.HR].y * 1.15 * vl, u[M.HR].z * vl); u[M.CH].y = u[M.CH].y * 1.2 * vl - u[M.HR].y * .28; u[M.SP].y -= u[M.HR].y * .22
	for i in 2: var h0 := Vector3(-.225 if i == 0 else .225, .90, -.02); u[M.LH + i] = h0.lerp(u[M.LH + i], clampf(vl * .95, .4, 1.12))
	if ren > .001:
		var rk := clampf(v * .34 * Tr / .90 / maat, .55, 1.15); var fl := loop_f - .03; var s := cos(TAU * (fl - .95)); var z4 := cos(2.0 * TAU * (fl - .42)); var R := {M.HP: Vector3(sin(ph + .4) * .012, -.062 + .040 * z4, -.02), M.HR: Vector3(-11.0, s * 7.0, sin(ph) * 3.0), M.SP: Vector3(-2, -s * 3.0, -sin(ph) * 1.5), M.CH: Vector3(1.0, -s * 9.0, -sin(ph) * 1.0), M.HD: Vector3(2.0, 0, 0), M.LH: Vector3(-.215 - .02 * s, 1.03 - .11 * s, -.13 + .23 * s), M.RH: Vector3(.215 - .02 * s, 1.03 + .11 * s, -.13 - .23 * s), M.LE: Vector3(-.35, -.75, .9), M.RE: Vector3(.35, -.75, .9)}
		for q in R: u[q] = (u[q] as Vector3).lerp(R[q], ren)
		for i in 2: var rv := _renvoet(fl + .5 * i, rk); u[M.LF + i] = (u[M.LF + i] as Vector3).lerp(Vector3(-.055 if i == 0 else .055, rv.x, rv.y), ren); pt[i] = lerpf(pt[i], rv.z, ren)
	# in een bocht: naar binnen hellen, schouders en hoofd vooruit de bocht in
	var bo := clampf(gier * v * .9, -9.0, 9.0) * e; u[M.HR].z += bo * .5; u[M.CH].y += clampf(gier * 5.0, -14, 14) * e
	for i in 2:
		loop_pt[i] = pt[i] * e; var q: Vector3 = u[M.LF + i]; var w_ := to_w(q); w_.y = gy + q.y * maat; var hoog: float = foot[i].y - gy; foot[i] = foot[i].lerp(w_, e if wil_ else 0.0); foot_yaw[i] = lerp_angle(foot_yaw[i], yaw, e)
		if wil_:
			foot_t[i] = 1.0
			if hoog > .012 and foot[i].y - gy <= .012 and loop_w > .5: game.stap(self, foot[i], v)
	for i in M.COUNT:
		if i != M.LF and i != M.RF: cur[i] = (cur[i] as Vector3).lerp(u[i], e)
func _lopen(dt: float) -> void:
	if speler and not in_gevecht: _lopen_speler(dt); return
	var l := Basis(Vector3.UP, -yaw) * last_v; var v := l.length(); var wil_: bool = state == S.VRIJ and not in_gevecht and not wil.blok and clip.is_empty() and v > .25 and -l.z > v * .5
	loop_w = move_toward(loop_w, 1.0 if wil_ else 0.0, dt * 4.5)
	if loop_w <= 0.0: return
	var moe_ := clampf(moe() * .8 + gewond() * .9, 0, 1); var a := _loopbeeld("loop_zwaar" if maat > 1.10 else "loop", loop_f); var b := _loopbeeld("loop_moe", loop_f); var st_: float = lerpf(a[M.COUNT].z, b[M.COUNT].z, moe_); var k := clampf(sqrt(maxf(v, .3) / 1.45), .62, 1.22)
	loop_f += v * dt / (st_ * k * maat); var e := loop_w * loop_w * (3.0 - 2.0 * loop_w); var u := []
	for i in M.COUNT: u.append(a[i].lerp(b[i], moe_))
	for i in 2:
		loop_pt[i] = lerpf(a[M.COUNT][i], b[M.COUNT][i], moe_) * e; var q: Vector3 = u[M.LF + i]; q.z *= k; var w_ := to_w(q); w_.y = gy + q.y * maat
		var hoog: float = foot[i].y - gy; foot[i] = foot[i].lerp(w_, e if wil_ else 0.0); foot_yaw[i] = lerp_angle(foot_yaw[i], yaw, e)
		if wil_:
			foot_t[i] = 1.0
			if hoog > .012 and foot[i].y - gy <= .012 and loop_w > .6: game.stap(self, foot[i], v)
	for i in M.COUNT:
		if i != M.LF and i != M.RF: cur[i] = (cur[i] as Vector3).lerp(u[i], e)
func _uit_houding(dt: float) -> void:
	_pose(dt); _veren(dt)
	var bewaar := cur; cur = cur.duplicate(); _lopen(dt)
	if loop_w < .55 or in_gevecht or (speler and not loop_aan): _voeten(dt)
	_uit_houding2(dt); cur = bewaar
func _uit_houding2(dt: float) -> void:
	var m := moe(); var g := gewond()
	var a := sin(rt * lerpf(1.7, 4.6, m)); var amp := lerpf(1.0, 3.4, m)      # ademhaling
	var sw := Vector3(sin(rt * 1.1), sin(rt * .73 + 1), sin(rt * .9 + 2))      # nooit helemaal stil
	if clip_name == "eet" and state == S.DOET: m = .0; g = 1.0
	var los_ := 0.0 if state in [S.AANVAL, S.KNIEL, S.DOET] else 1.0
	var bounce := .012 * sin(rt * 6.4) * (1 - m) * (1.0 if in_gevecht and state == S.VRIJ else 0.0)
	var hr := _eu(cur[M.HR] + sx[1] + sw * (.8 + g * 2.0) + Vector3(-5 * m, 0, 0) * los_)
	var lean := Basis(Vector3.UP, -yaw) * last_v
	hr = _eu(Vector3(lean.z * 2.2, 0, -lean.x * 2.0).limit_length(9.0) * (1.0 - loop_w * .85)) * hr
	var sp := hr * _eu(cur[M.SP] + sx[2] + Vector3(-7 * m + a * amp * .5, 0, 0) * los_)
	var ch := sp * _eu(cur[M.CH] + sx[3] + Vector3(-5 * m + a * amp * .8, 0, 0) * los_)
	var hp0: Vector3 = Vector3(0, J[0].y, 0) + cur[M.HP] + sx[0] + Vector3(sw.x * .01, bounce - .03 * m * los_, 0)
	# kan een hand er net niet bij, dan leunt het hele lijf ernaartoe
	var tk := Vector3.ZERO
	if hand_w > .6 and state == S.DOET and snap_w <= 0.0:
		var c_ := 0
		for i in 2: if hand_doel[i] != Vector3.ZERO: tk += to_l(hand_doel[i]) - to_l(jp[7 + i * 3]); c_ += 1
		tk = reik + tk / maxf(1, c_) * .9
	reik = reik.lerp(tk.limit_length(.16), 1.0 - exp(-dt * 4.0)) if dt > 0 else tk; hp0 += reik * Vector3(1, .75, 1); reik_w = move_toward(reik_w, 1.0 if tk != Vector3.ZERO else 0.0, dt * 3.0)
	# bekken zakt vanzelf als de voeten ver uit elkaar staan: dat geeft gewicht
	var maxh := 9.0
	for i in 2:
		var hj: Vector3 = hp0 + hr * (J[11 + i * 3] - J[0]); var f := to_l(foot[i])
		var r := Vector2(hj.x - f.x, hj.z - f.z).length()
		maxh = minf(maxh, sqrt(maxf(.05, .69 - r * r)) + .085 + f.y * .5 + (hp0.y - hj.y))
	hip_h = lerpf(hip_h, minf(hp0.y, maxh + .05 * loop_w + .04 * ren), 1.0 - exp(-dt * (24.0 if state == S.AANVAL or state == S.GERAAKT else lerpf(13.0, 34.0, loop_w * float(speler)))) if dt > 0 else 1.0)
	hp0.y = minf(hip_h, maxh + .02 + .05 * loop_w + .04 * ren)
	hips_pos = hp0
	B[0] = hr; B[1] = sp; B[2] = ch
	var p1 := hp0 + hr * (J[1] - J[0]); var p2 := p1 + sp * (J[2] - J[1])
	var p3 := p2 + ch * (J[3] - J[2])
	# hoofd kijkt naar iets
	var hd := _eu(cur[M.HD] + Vector3(-8 * m, 0, 0) * los_)
	if look_point != Vector3.ZERO:
		var l := to_l(look_point) - Vector3(p3.x, p3.y + .15, p3.z)
		var ry: float = atan2(-l.x, -l.z) if l.length() > .1 else 0.0; kijk_w = move_toward(kijk_w, 0.0 if absf(ry) > (1.9 if kijk_w > .5 else 1.5) else 1.0, dt * 3.0); var ly := clampf(ry, -1.15, 1.15) * kijk_w
		var lp := clampf(atan2(l.y, Vector2(l.x, l.z).length()), -.8, .5) * kijk_w
		hd = Basis.from_euler(Vector3(lp * .75, ly, 0)) * hd
	var hq := (head_q.slerp(hd.get_rotation_quaternion(), 1.0 - exp(-dt * 14.0)) if dt > 0 else hd.get_rotation_quaternion()).normalized()
	head_q = hq
	B[4] = Basis(hq) * _eu(sx[4])
	B[3] = Basis(ch.get_rotation_quaternion().slerp(B[4].get_rotation_quaternion(), .5))
	# armen
	var dh: Vector3 = (hp0 - Vector3(0, J[0].y, 0)) * .85 + Vector3(0, a * .004 * amp, 0)
	var zwaai := clampf(last_v.length() / 1.5, 0, 1) * (1.0 if not in_gevecht and state == S.VRIJ else 0.0) * (1.0 - loop_w)
	for i in 2:
		var bi := 5 + i * 3
		var sh: Vector3 = p2 + ch * (J[bi] - J[2] + cur[M.SL + i])
		var h: Vector3 = cur[M.LH + i] + dh
		if state != S.KNIEL and clip_name != "grond": h.y -= (.10 * m + .05 * g) * los_
		h += (ch * _eu(-sx[3]) * Vector3.UP * 0.0) + Vector3(-sx[3].z, 0, sx[3].x) * .004
		if zwaai > 0: h.z += (to_l(foot[1 - i]).z) * .55 * zwaai
		if g > .5: h += Vector3(sin(rt * 51.0 + i), sin(rt * 43.0 + i * 2.0), 0) * .0011 * g * (1.0 - loop_w)    # fijne tremor, geen schokken
		var e := M.LH + i
		if not clip.is_empty() and clip.get("hand", -1) == e and target_punt != Vector3.ZERO:
			var rk: float = clip.raak
			var w := smoothstep(rk - (.19 if clip_name == "grond" else .13), rk, clip_t) * (1.0 - smoothstep(rk + .05, rk + .17, clip_t))
			h = h.lerp(to_l(target_punt), w)
		if state in [S.GRIJPT, S.VAST] and partner and clip_name != "gooi":
			var g2: Vector3 = partner.jp[2] + partner.global_basis * partner.B[2] * Vector3(.10 * (1 if i == 0 else -1), .14, -.13) if state == S.GRIJPT else partner.jp[6 + (1 - i) * 3]
			h = h.lerp(to_l(g2), clampf(st * 7.0, 0, 1))
		# sleutelbeen: de schouder komt mee als je ver reikt
		var sh0: Vector3 = p2 + ch * (J[bi] - J[2])
		if gebroken.has("arm") and gebroken.arm == i: h = Vector3((-.27 if i == 0 else .27) + sin(rt * 2.1) * .015, .84, .0) + dh      # slap langs zijn lijf
		if hand_w > 0.0 and hand_doel[i] != Vector3.ZERO and not (clip.get("hand", -1) == M.LH + i): h = h.lerp(to_l(hand_doel[i]), hand_w)
		else: h = _buiten_lijf(h, p2, ch, i)
		var rk2: Vector3 = h - sh; sh += rk2.normalized() * clampf(rk2.length() - .49, 0, .05); schuif[i] = schuif[i].lerp(ch.transposed() * (sh - sh0), 1.0 - exp(-dt * 40.0)) if dt > 0 else ch.transposed() * (sh - sh0); sh = sh0 + ch * schuif[i]
		var pl: Vector3 = (ch * cur[M.LE + i]).normalized()
		pl = _elleboog(sh, h, pl, p2, ch, i, dt)
		if state in [S.DOET, S.KNIEL] or clip_name == "grond" and state == S.AANVAL or hand_w > 0.0 or state == S.SMEEKT: var vr := _vrije_arm(sh, h, pl, i, dt); h = vr[0]; pl = vr[1]
		else: arm_dr[i] = 0.0; arm_du[i] = Vector3.ZERO
		arm_eind[i] = h
		_limb(bi, sh, h, pl)
		# vuist draait in tijdens het strekken
		var ext := smoothstep(.62, 1.0, (h - sh).length() / .55) * clampf((h.y - 1.05) / .25, 0, 1)
		var ax := (B[bi + 1] * (J[bi + 2] - J[bi + 1])).normalized()
		var tw := 1.35 * ext * (1.0 if i == 0 else -1.0)
		B[bi + 2] = Basis(ax, tw) * B[bi + 1]
		B[bi + 1] = Basis(ax, tw * .45) * B[bi + 1]
	# benen
	for i in 2:
		var bi := 11 + i * 3
		var hj := hp0 + hr * (J[bi] - J[0])
		var f := to_l(foot[i]); var fy := angle_difference(yaw, foot_yaw[i]) + (.12 if i == 0 else -.35 if in_gevecht else -.14)
		var pt := 0.0
		if foot_t[i] < 1.0: pt = -sin(foot_t[i] * PI) * .55
		pt = lerpf(pt, loop_pt[i], loop_w)
		if foot_w[i] > 0: f = f.lerp(cur[M.LF + i], foot_w[i]); pt = lerpf(pt, -.7, foot_w[i])
		var ank := f + Vector3(0, .085, 0)
		var reach := (ank - hj).length()
		if reach > .825: pt = minf(pt, -clampf((reach - .825) * 6.0, 0, .7)); ank.y += clampf((reach - .825), 0, .1)
		_limb(bi, hj, ank, Basis(Vector3.UP, fy * .7) * Vector3(-.10 if i == 0 else .10, .15, -1))
		B[bi + 2] = Basis(Vector3.UP, fy) * Basis(Vector3.RIGHT, pt)
var schuif: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var reik := Vector3.ZERO; var reik_w := 0.0
var head_q := Quaternion.IDENTITY; var kijk_w := 1.0

func _buiten_lijf(h: Vector3, p2: Vector3, ch: Basis, i: int) -> Vector3:
	## handen gaan nooit door je eigen borst, buik of hoofd
	var l := ch.transposed() * (h - p2); var kant := -1.0 if i == 0 else 1.0
	if l.y < .20 and l.y > -.42:
		var e := Vector2(l.x / .205, l.z / .155); var r := e.length()
		if r < 1.0:
			if r < .01: e = Vector2(kant * .3, -1)
			e = e.normalized() * lerpf(1.0, r, .1); l.x = e.x * .205; l.z = e.y * .155
	elif l.y >= .20 and clip_name != "eet" and clip_name != "geeft":
		var k := Vector3(l.x, l.y - .42, l.z + .02); var m := .135
		if k.length() < m: k = (k + Vector3(0, 0, -.02)).normalized() * m; l = k + Vector3(0, .42, -.02)
	return p2 + ch * l

func _elleboog(a: Vector3, t: Vector3, pl: Vector3, p2: Vector3, ch: Basis, i: int, dt: float) -> Vector3:
	## houdt de elleboog aan de buitenkant en laat hem nooit omklappen
	var n := (t - a).normalized(); var kant := -1.0 if i == 0 else 1.0
	var q := pl - n * pl.dot(n)
	if q.length() < .25: q += (ch * Vector3(kant * .6, -1, .35)).slide(n) * (.25 - q.length()) * 4.0
	q = q.normalized()
	if pool[i] != Vector3.ZERO and dt > 0:
		var o: Vector3 = (ch * pool[i]).slide(n)
		if o.length() > .05: q = o.normalized().slerp(q, 1.0 - exp(-dt * 26.0)) if o.normalized().dot(q) > -.98 else (o.normalized() + ch * Vector3(kant * .4, -.4, 0)).slide(n).normalized()
	var L := clampf((t - a).length(), MINL, .548); var c := clampf((.285 * .285 + L * L - .265 * .265) / (2 * .285 * L), -1, 1)
	for k in 4:   # elleboog niet in de ribben
		var m := ch.transposed() * (a + n * .285 * c + q * .285 * sqrt(1 - c * c) - p2)
		if m.y < .17 and Vector2(m.x / .20, m.z / .15).length() < 1.0 or m.x * kant < .10: q = (q + ch * Vector3(kant * .35, -.05, .0)).slide(n).normalized()
		else: break
	pool[i] = ch.transposed() * q
	return q
const MINL := .20
# ---- botsvormen van een lijf (wereldruimte): [a, b, straal, onderdeel]. 0 romp, 1 hoofd, 2 bovenbeen, 3 scheen, 4/5 armen
func vormen(armen := true) -> Array:
	var u := []; var m := maat; var gb := global_basis; var ch := jp[2] + gb * B[2] * Vector3(0, .09, 0) * m; var x := gb * B[2] * Vector3.RIGHT * .085 * m
	u.append([jp[0], jp[1], .118 * m, 0]); u.append([jp[1], ch, .115 * m, 0]); u.append([ch - x, ch + x, .112 * m, 0]); u.append([jp[4] + gb * B[4] * Vector3(0, .06, -.01) * m, jp[4] + gb * B[4] * Vector3(0, .13, .01) * m, .088 * m, 1])
	for i in 2: u.append([jp[11 + i * 3], jp[12 + i * 3], .070 * m, 2]); u.append([jp[12 + i * 3], jp[13 + i * 3], .050 * m, 3])
	if armen:
		for i in 2: u.append([jp[5 + i * 3], jp[6 + i * 3], .043 * m, 4 + i]); u.append([jp[6 + i * 3], jp[7 + i * 3], .036 * m, 4 + i])
	return u
static func diep(p: Vector3, r: float, vs: Array) -> float:
	## hoe ver een bolletje in een van de vormen steekt
	var d := 0.0
	for q in vs:
		var a: Vector3 = q[0]; var ba: Vector3 = q[1] - a; var w := clampf((p - a).dot(ba) / maxf(ba.length_squared(), 1e-6), 0, 1); d = maxf(d, q[2] + r - p.distance_to(a + ba * w))
	return d
var tegen: Node3D = null; var arm_dr := [0.0, 0.0]; var arm_du := [Vector3.ZERO, Vector3.ZERO]; var sch_ := []
static func eruit(p: Vector3, r: float, vs: Array) -> Vector3:
	## duwt een punt uit alle vormen, langs de kortste weg
	for k in 3:
		var klaar := true
		for q in vs:
			var a: Vector3 = q[0]; var ba: Vector3 = q[1] - a; var w := clampf((p - a).dot(ba) / maxf(ba.length_squared(), 1e-6), 0, 1); var d := p - a - ba * w; var l := d.length(); var R: float = q[2] + r
			if l < R: klaar = false; p = a + ba * w + (d / l if l > .004 else ba.cross(Vector3(.31, .9, .3)).normalized()) * R
		if klaar: break
	return p
func _vrije_arm(sh: Vector3, h_: Vector3, pl: Vector3, i: int, dt: float) -> Array:
	## zoekt de draai van de elleboog waarbij de arm nergens doorheen gaat (eigen lijf en dat van de ander)
	var h := h_; var vs := vormen(false)
	if tegen and is_instance_valid(tegen) and tegen.position.distance_to(position) < 1.8: vs.append_array(tegen.vormen())
	if hand_w < .5 and not (clip.get("hand", -1) == M.LH + i and target_punt != Vector3.ZERO):
		var hw := to_w(h); var vrij := eruit(hw, .045, vs); h = to_l(hw.lerp(vrij, 1.0 - hand_w))
	var h0 := h_
	var n := h - sh; var L := clampf(n.length(), MINL, .548); n = n.normalized(); var p := (pl - n * pl.dot(n)).normalized(); var c := clampf((.285 * .285 + L * L - .265 * .265) / (2 * .285 * L), -1, 1); var rs := .285 * sqrt(1 - c * c); var best := 0.0; var bk := 99.0; var hoeken := [arm_dr[i]]
	for q in 15: hoeken.append(-1.96 + q * .28)
	for a in hoeken:
		var e := sh + n * .285 * c + p.rotated(n, a) * rs; var ew := to_w(e); var sw := to_w(sh); var hw := to_w(sh + n * L); var k := 0.0
		for q in [sw.lerp(ew, .62), ew, ew.lerp(hw, .35), ew.lerp(hw, .72)]: k += diep(q, .036, vs)
		k = k * 14.0 + absf(a) * .15 + absf(angle_difference(arm_dr[i], a)) * .10
		if k < bk: bk = k; best = a
	if hand_w < .5:      # zit de onderarm nog ergens in, dan wijkt de hele hand uit
		for r in 3:
			n = (h - sh); L = clampf(n.length(), MINL, .548); n = n.normalized(); p = (pl - n * pl.dot(n)).normalized(); c = clampf((.285 * .285 + L * L - .265 * .265) / (2 * .285 * L), -1, 1)
			var ew := to_w(sh + n * .285 * c + p.rotated(n, best) * .285 * sqrt(1 - c * c)); var hw := to_w(sh + n * L); var du := Vector3.ZERO
			for u in [.35, .6, .85]: var q := ew.lerp(hw, u); var e2 := eruit(q, .036, vs) - q; if e2.length() > du.length(): du = e2
			if du.length() < .006: break
			h = to_l(to_w(h) + du * 1.35 * (1.0 - hand_w))
	arm_dr[i] = arm_dr[i] + clampf(angle_difference(arm_dr[i], best), -dt * 7.0, dt * 7.0) if dt > 0 and snap_w <= 0.0 else best
	arm_du[i] = (arm_du[i] as Vector3).lerp(h - h0, 1.0 - exp(-dt * 17.0)) if dt > 0 else h - h0; h = h0 + arm_du[i]; n = (h - sh).normalized(); p = (pl - n * pl.dot(n)).normalized()
	return [h, p.rotated(n, arm_dr[i])]
func _verhuisd() -> void: if game.get("jebbe") == self and "vorig_p" in game: game.vorig_p = position      # het lijf lag hier al: dit is geen sprong
func verplaats(p: Vector3, y: float, duur := .7) -> void:
	## naar een andere plek of draai, maar het lijf beweegt er vloeiend heen in plaats van te springen
	var oud := Basis(Vector3.UP, yaw); var hw := position + oud * hips_pos * maat; for i in 17: snap_B[i] = B[i]
	for i in 2: snap_h[i] = jp[7 + i * 3]
	position = p; _grond_(0.0); _verhuisd(); yaw = y; rotation.y = y; var c := Basis(Vector3.UP, -y) * oud
	for i in 17: snap_B[i] = c * snap_B[i]
	snap_pos = to_l(hw); snap_w = 1.0; snap_d = duur; vel = Vector3.ZERO; walk = Vector3.ZERO; pool = [Vector3.ZERO, Vector3.ZERO]
	for i in 2: foot_a[i] = foot[i]
var snap_d := .45; var arm_eind := [Vector3.ZERO, Vector3.ZERO]; var snap_h := [Vector3.ZERO, Vector3.ZERO]
static var diepst := {}
func arm_diepte(i: int, ander: Node3D) -> Array:
	## meting voor de test: [eigen lijf, ander lijf]
	var a := jp[5 + i * 3]; var e := jp[6 + i * 3]; var h := jp[7 + i * 3]; var eigen := vormen(false); var an: Array = ander.vormen() if ander else []; var u := [0.0, 0.0]
	var nr_ := 0
	for q in [a.lerp(e, .6), a.lerp(e, .85), e, e.lerp(h, .3), e.lerp(h, .6), e.lerp(h, .8)]: 
		for z in eigen.size(): var dd := diep(q, .034, [eigen[z]]); if dd > .06: diepst["%d in %d" % [nr_, z]] = maxf(dd, diepst.get("%d in %d" % [nr_, z], 0))
		nr_ += 1; u[0] = maxf(u[0], diep(q, .034, eigen)); u[1] = maxf(u[1], diep(q, .034, an))
	return u
var target_punt := Vector3.ZERO

# ------------------------------------------------------------------ ragdoll
func _ragdoll(dt: float) -> void:
	rag_t += dt; rag_hit_cd -= dt; wakker -= dt
	if not pin.is_empty(): wakker = maxf(wakker, .3)
	if rag_t > (2.6 if dood else 5.0) and wakker <= 0:
		# uitgeteld: niet meer doorrekenen, alleen nog ademhalen
		if not dood:
			var ad := (sin(rt * 2.4) - sin((rt - dt) * 2.4)) * .006
			for i in [1, 3, 6]: P[i].y += ad
			P[2].y += ad * .4
		position = Vector3(P[0].x, 0, P[0].z)
		return
	rag_acc += minf(dt, .05)
	while rag_acc >= 1.0 / 120.0:
		rag_acc -= 1.0 / 120.0
		_rag_stap()
	var c := P[0]
	position = Vector3(c.x, gy, c.z); _grond_(1.0 / 60.0)
var rag_acc := 0.0
var wakker := 0.0
var wacht_v := randf_range(.55, .75)
var wacht_o := randf() * 3.0

func _rag_stap() -> void:
	stijf -= 1.0 / 120.0
	var lev := 0.0 if dood else clampf((rag_t - .9) * .8, 0, 1)
	for i in 15:
		var v := (P[i] - Q[i]) * (.996 if rag_t < 1.1 else .975)
		var top := .075 if rag_t < .55 else (.045 if rag_t < 1.1 else .022)    # correcties mogen nooit een lanceerplatform worden
		if v.length() > top: v = v.normalized() * top
		Q[i] = P[i]; P[i] += v + Vector3(0, -9.81 / 14400.0 * 1.12, 0)
	if rag_t > .8:   # niet op je hoofd tegen een muur blijven balanceren
		for i in [0, 9, 12, 10, 13]:
			if P[i].y - gy > .24: P[i].y -= .0009
		if P[0].y - gy > .24: lev = 0.0
	if lev > 0:   # nog bij bewustzijn: rolt zich op, grijpt naar gezicht en buik, ademt
		var puls := .6 + .4 * sin(rt * 2.6) + .3 * sin(rt * .83)
		var up := (P[1] - P[0]).normalized()
		_trek(8, P[2] + up * -.05, .00016 * lev * puls); _trek(5, (P[0] + P[1]) * .5, .00016 * lev)
		_trek(10, P[1], .00010 * lev * puls); _trek(13, P[1], .00006 * lev)
		P[1] += Vector3(0, sin(rt * 3.1) * .00006, 0)
	var keer := 8 if rag_t < 1.6 else 5
	for it in keer:
		for i in pin: P[i] = pin[i]; Q[i] = pin[i]
		for l in links: _lengte(l)
		if stijf > 0:
			for l in vast: _lengte(l)
		if stijf > 0: pass
		else:
			_min(2, 3, .24); _min(2, 6, .24); _min(2, 0, .60); _min(3, 5, .22); _min(6, 8, .22)
			_min(9, 11, .40); _min(12, 14, .40); _min(10, 13, .15); _min(11, 14, .13); _min(1, 10, .34); _min(1, 13, .34); _min(1, 11, .62); _min(1, 14, .62)
			_min(4, 0, .22); _min(7, 0, .22); _min(5, 1, .17); _min(8, 1, .17)
			# knieen en ellebogen buigen maar een kant op
			var heup := (P[12] - P[9]).normalized(); var schouder := (P[6] - P[3]).normalized()
			_scharnier(9, heup, -1.0); _scharnier(12, heup, -1.0); _scharnier(3, schouder, 1.0); _scharnier(6, schouder, 1.0)
		if it % 2 == 1: _rag_armen()
		for i in 15:
			var r: float = PR[i]
			if P[i].y < gy + r:
				var diep := gy + r - P[i].y; var vy := P[i].y - Q[i].y
				P[i].y = gy + r
				var glij := P[i] - Q[i]; glij.y = 0
				P[i] -= glij * (.92 if stijf > 0 and i in [11, 14] else ((.10 if i in [0, 1, 2] else .14) if rag_t < 2.0 else .6))
				if vy < -.018 and rag_hit_cd < 0 and i in [0, 1, 2]: rag_hit_cd = .28; game.lijf_valt(self, P[i], -vy * 120.0)
				diep = 0
			if it % 4 != 3 and it != keer - 1: continue
			var q: Vector3 = game.wereld.duw_uit(P[i], r)
			if q != P[i]:
				var n := (q - P[i]).normalized(); var inn := (P[i] - Q[i]).dot(n) * 120.0
				P[i] = q
				if inn < -2.4 and rag_hit_cd < 0: rag_hit_cd = .35; klap_muur.emit(self, -inn)
				Q[i] += (P[i] - Q[i]) * .12

func _scharnier(s: int, rechts: Vector3, zin: float) -> void:
	var a := P[s + 1] - P[s]; var b := P[s + 2] - P[s + 1]; var h := a.cross(b).dot(rechts) * zin
	if h >= 0: return
	var naar := rechts.cross(a).normalized() * -zin * minf(-h * 1.2, .015)      # richting waarin het gewricht hoort uit te steken
	P[s + 1] += naar; Q[s + 1] += naar; P[s + 2] -= naar * .6; Q[s + 2] -= naar * .6
func _lengte(l: Array) -> void:
	var d := P[l[1]] - P[l[0]]; var L := d.length()
	if L > .0001:
		d *= (L - l[2]) / L * .5
		P[l[0]] += d; P[l[1]] -= d
func _trek(i: int, naar: Vector3, k: float) -> void:
	var d := naar - P[i]
	if d.length() > .12: P[i] += d.normalized() * k
func _min(a: int, b: int, L: float) -> void:
	var d := P[b] - P[a]; var l := d.length()
	if l < L and l > .0001:
		d *= (L - l) / l * .5
		P[a] -= d; P[b] += d; Q[a] -= d * .85; Q[b] += d * .85     # uit elkaar houden zonder terugveren

func rag_impuls(kop: Vector3) -> void:
	wakker = 1.6
	for i in 15: Q[i] = P[i]
	Q[2] -= kop.limit_length(2.4) / 120.0; Q[1] -= kop * .35 / 120.0; Q[3] -= kop * .2 / 120.0; Q[6] -= kop * .2 / 120.0
	Q[5] -= Vector3(0, .6, 0) / 120.0; Q[8] -= Vector3(0, .8, 0) / 120.0

func _rag_armen() -> void:
	## liggende armen vallen naast of op het lijf, nooit erin
	var m := maat; var ne := P[1]; var hp_ := P[0]; var up := (ne - hp_).normalized(); var x := (P[6] - P[3]); x = (x - up * x.dot(up)).normalized() * .085 * m; var ch := ne - up * .145 * m
	var vs := [[hp_, ch, .116 * m], [ch - x, ch + x, .112 * m], [P[2], ne.lerp(P[2], .6), .088 * m], [P[9], P[10], .068 * m], [P[12], P[13], .068 * m]]
	if tegen and is_instance_valid(tegen) and tegen.position.distance_to(position) < 1.6: vs.append_array(tegen.vormen(false))
	for k in 2:
		var s_ := 3 + k * 3; var e := s_ + 1; var h := s_ + 2
		for q in [[h, h, 0.0, .040], [e, h, .6, .038], [e, h, .3, .038], [e, e, 0.0, .042], [s_, e, .7, .036]]:
			var a: int = q[0]; var b: int = q[1]; var w: float = q[2]; var p := P[a].lerp(P[b], w); var d := (eruit(p, q[3] * m, vs) - p).limit_length(.012)
			if d == Vector3.ZERO: continue
			if p.y - gy < .07 and d.y < 0: d = Vector3(d.x, 0, d.z) * 1.2
			if a == b: w = 1.0
			for z in [[a, 1.0 - w], [b, w]]:
				if z[1] <= .01 or pin.has(z[0]) or z[0] == s_: continue
				P[z[0]] += d * z[1] * 1.15; Q[z[0]] += d * z[1] * 1.0
func _uit_ragdoll() -> void:
	var inv := Basis(Vector3.UP, -yaw)
	var p: Array[Vector3] = []
	p.resize(15)
	for i in 15: p[i] = inv * (P[i] - position) / maat
	hips_pos = p[0]
	var up := (p[1] - p[0]).normalized()
	var fb := func(r: Vector3) -> Basis:
		var x := (r - up * r.dot(up)).normalized(); return Basis(x, up, x.cross(up))
	var hb: Basis = fb.call(p[12] - p[9]); var cb: Basis = fb.call(p[6] - p[3])
	B[0] = hb; B[2] = cb; B[1] = Basis(hb.get_rotation_quaternion().slerp(cb.get_rotation_quaternion(), .5))
	var hu := (p[2] - p[1]).normalized(); var hx := (cb.x - hu * cb.x.dot(hu)).normalized()
	B[4] = Basis(hx, hu, hx.cross(hu)); B[3] = Basis(cb.get_rotation_quaternion().slerp(B[4].get_rotation_quaternion(), .5))
	head_q = B[4].get_rotation_quaternion()
	for q in [[5, 3, 1.0, cb], [8, 6, 1.0, cb], [11, 9, -1.0, hb], [14, 12, -1.0, hb]]:
		var a: Vector3 = p[q[1]]; var m: Vector3 = p[q[1] + 1]; var e: Vector3 = p[q[1] + 2]
		var u := (m - a).normalized(); var f := (e - m).normalized()
		var h: Vector3 = u.cross(f) + q[3].x * q[2] * .12
		var h1 := (h - u * h.dot(u)).normalized(); var h2 := (h - f * h.dot(f)).normalized()
		B[q[0]] = _frame(u, h1) * F0[q[0]]; B[q[0] + 1] = _frame(f, h2) * F0[q[0] + 1]
		B[q[0] + 2] = B[q[0] + 1] * (Basis(Vector3.RIGHT, -.5) if q[0] > 10 else Basis())
		if q[0] < 10 and (arm_vast[(q[0] - 5) / 3] > 0.0 or arm_th[(q[0] - 5) / 3] > 0.0):      # de onderarm ligt zoals iemand hem vasthoudt
			var k: int = (q[0] - 5) / 3; var top: Vector3 = inv * arm_top[k]; top = (top - f * top.dot(f)).normalized(); var th: float = arm_th[k] * .5
			var as_: Vector3 = f * cos(th) + top * sin(th); var pa: Vector3 = top * cos(th) - f * sin(th); var s_ := -1.0 if k == 0 else 1.0; var rd := Vector3(s_ * .70711, -.70711, 0); var rp_ := Vector3(-s_ * .70711, -.70711, 0)
			var doel_ := Basis(as_, pa, as_.cross(pa)) * Basis(rd, rp_, rd.cross(rp_)).transposed(); B[q[0] + 1] = Basis(B[q[0] + 1].get_rotation_quaternion().slerp(doel_.get_rotation_quaternion(), maxf(arm_vast[k], .001))); B[q[0] + 2] = B[q[0] + 1]
