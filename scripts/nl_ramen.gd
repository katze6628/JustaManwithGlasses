extends RefCounted
## Ramen, deuren en puien van de echte stad. Een vorm per soort, honderden tegelijk getekend (MultiMesh); de shader rekt ze op tot de maat van het gat in de muur.
const Bw := preload("res://scripts/nl_bouw.gd")
static var vormen := {}; static var koz: ShaderMaterial; static var ruit: ShaderMaterial
class V:
	var P := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var W := PackedVector2Array(); var I := PackedInt32Array(); var C := PackedFloat32Array()
	func vier(p: Array, w: Array, n: Vector3, u: Array, c := Vector4.ZERO) -> void:
		var i := P.size(); for q in 4: P.append(p[q]); N.append(n); U.append(u[q]); W.append(w[q]); C.append_array([c.x, c.y, c.z, c.w])
		I.append_array([i, i + 2, i + 1, i, i + 3, i + 2])
	func doos(d: int, x0: Vector2, x1: Vector2, y0: Vector2, y1: Vector2, z0: float, z1: float, zij := true) -> void:
		## x0 = (deel van de breedte, meters erbij); idem voor de andere randen
		var u := Vector2(d, 0); var U4 := [u, u, u, u]; var a := Vector2(x0.x, y0.x); var b := Vector2(x1.x, y0.x); var c := Vector2(x1.x, y1.x); var e := Vector2(x0.x, y1.x)
		var A := Vector3(x0.y, y0.y, z1); var B := Vector3(x1.y, y0.y, z1); var CC := Vector3(x1.y, y1.y, z1); var E := Vector3(x0.y, y1.y, z1); var t := Vector3(0, 0, z0 - z1)
		vier([A, B, CC, E], [a, b, c, e], Vector3.BACK, U4)
		if zij: vier([B, B + t, CC + t, CC], [b, b, c, c], Vector3.RIGHT, U4); vier([A + t, A, E, E + t], [a, a, e, e], Vector3.LEFT, U4); vier([E, CC, CC + t, E + t], [e, c, c, e], Vector3.UP, U4); vier([A + t, B + t, B, A], [a, b, b, a], Vector3.DOWN, U4)
	func glas(x0: float, x1: float, y0: float, y1: float, afx: float, afy: float, z: float) -> void:
		var u := Vector2(afx, afy); vier([Vector3(0, 0, z), Vector3(0, 0, z), Vector3(0, 0, z), Vector3(0, 0, z)], [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)], Vector3.BACK, [u, u, u, u], Vector4((x0 + x1) * .5, (y0 + y1) * .5, (x1 - x0) * .5, (y1 - y0) * .5))
	func in_(m: ArrayMesh, mt: Material) -> void:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[0] = P; a[1] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = W; a[Mesh.ARRAY_CUSTOM0] = C; a[Mesh.ARRAY_INDEX] = I; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.surface_set_material(m.get_surface_count() - 1, mt)
static func _raster(k: V, g: V, vs: Array, hs: Array, dik: float, diep: float, dorpel := true, y0 := Vector2(-.5, 0)) -> void:
	## kozijn met stijlen (vs) en regels (hs), en in elk vak een ruit
	var z := -diep; var a := Vector2(-.5, 0); var b := Vector2(.5, 0); var o := y0; var t := Vector2(.5, 0); var d := Vector2(0, dik)
	k.doos(0, a, a + d, o, t, z - .02, z + .055); k.doos(0, b - d, b, o, t, z - .02, z + .055); k.doos(0, a + d, b - d, t - d, t, z - .02, z + .055); k.doos(0, a + d, b - d, o, o + d, z - .02, z + .055)
	for v in vs: k.doos(0, Vector2(v, -dik * .5), Vector2(v, dik * .5), o + d, t - d, z - .02, z + .05)
	for h in hs: k.doos(0, a + d, b - d, Vector2(h, -dik * .5), Vector2(h, dik * .5), z - .02, z + .048)
	var xs := [-.5] + vs + [.5]; var ys := [o.x] + hs + [.5]
	for i in xs.size() - 1:
		for j in ys.size() - 1: g.glas(xs[i], xs[i + 1], ys[j], ys[j + 1], dik * .75, dik * .75, z)
	_dag(k, diep)
	if dorpel: k.doos(2, a - Vector2(0, .03), b + Vector2(0, .03), Vector2(-.5, -.06), Vector2(-.5, .012), -diep, .05)
static func _dag(k: V, diep: float) -> void:
	var u := Vector2(3, 0); var U4 := [u, u, u, u]; var z := -diep - .04; var a := Vector2(-.5, -.5); var b := Vector2(.5, -.5); var c := Vector2(.5, .5); var e := Vector2(-.5, .5); var O := Vector3.ZERO; var Z := Vector3(0, 0, z)
	k.vier([O, Z, Z, O], [a, a, e, e], Vector3.RIGHT, U4); k.vier([Z, O, O, Z], [b, b, c, c], Vector3.LEFT, U4); k.vier([Z, Z, O, O], [e, c, c, e], Vector3.DOWN, U4); k.vier([O, O, Z, Z], [a, b, b, a], Vector3.UP, U4)
static func vorm(t: int) -> ArrayMesh:
	if vormen.has(t): return vormen[t]
	if koz == null: koz = Bw._sh("kozijn_v"); ruit = Bw._sh("ruit_v")
	var k := V.new(); var g := V.new(); var L := Vector2(-.5, 0); var R := Vector2(.5, 0)
	match t:
		0: _raster(k, g, [], [], .062, .10)
		1: _raster(k, g, [0.0], [], .062, .10)
		2: _raster(k, g, [-.18, .18], [], .062, .10)
		3: _raster(k, g, [], [.04], .058, .12); k.doos(0, Vector2(0, -.014), Vector2(0, .014), Vector2(.04, .03), Vector2(.5, -.05), -.12, -.08)
		4: _raster(k, g, [0.0], [.16], .055, .12)
		5, 12:
			var th := Vector2(.5, 0) if t == 5 else Vector2(-.5, 2.12); var d := Vector2(0, .07)
			k.doos(0, L, L + d, L, R, -.12, -.03); k.doos(0, R - d, R, L, R, -.12, -.03); k.doos(0, L + d, R - d, R - d, R, -.12, -.03); k.doos(1, L + d, R - d, L + Vector2(0, .02), th - d, -.13, -.075)
			for y in [.30, 1.02]: k.doos(1, Vector2(-.22, 0), Vector2(.22, 0), Vector2(-.5, y), Vector2(-.5, y + .5 if y < 1 else y + .16), -.08, -.062)
			if t == 12: k.doos(0, L + d, R - d, th - d, th, -.12, -.03); k.doos(0, Vector2(-.42, 0), Vector2(.42, 0), th, th + Vector2(0, .015), -.1, -.02)
			k.doos(5, Vector2(.33, -.02), Vector2(.33, .02), Vector2(-.5, .98), Vector2(-.5, 1.18), -.08, -.045); k.doos(5, Vector2(.33, -.10), Vector2(.33, .01), Vector2(-.5, 1.06), Vector2(-.5, 1.085), -.05, -.025); k.doos(5, Vector2(-.13, 0), Vector2(.13, 0), Vector2(-.5, .90), Vector2(-.5, .955), -.08, -.055)
			g.glas(-.24, .24, .02, .36, 0.0, .02, -.062)
			if t == 12: k.doos(2, L, R, L - Vector2(0, .02), L + Vector2(0, .03), -.12, .12)
			else: k.doos(2, L, R, L - Vector2(0, .02), L + Vector2(0, .03), -.12, .06)
			_dag(k, .12)
		6: _raster(k, g, [0.0], [], .075, .09, false); k.doos(2, L, R, L - Vector2(0, .02), L + Vector2(0, .04), -.1, .04)
		7:
			_raster(k, g, [-.17, .17], [.30], .07, .14, false, Vector2(-.5, .42)); k.doos(1, L, R, L, L + Vector2(0, .42), -.16, -.03); k.doos(0, L, R, L + Vector2(0, .40), L + Vector2(0, .47), -.14, .02)
		8, 9:
			var d := Vector2(0, .08); k.doos(0, L, L + d, L, R, -.12, -.02); k.doos(0, R - d, R, L, R, -.12, -.02); k.doos(0, L + d, R - d, R - d, R, -.12, -.02); k.doos(4, L + d, R - d, L, R - d, -.12, -.07); _dag(k, .12)
			if t == 9: for i in 4: g.glas(-.44 + i * .225, -.24 + i * .225, .06, .17, 0.0, 0.0, -.062)
			else: k.doos(5, Vector2(0, -.09), Vector2(0, .09), Vector2(-.5, .95), Vector2(-.5, .99), -.07, -.04)
		10:
			g.glas(-.56, .56, -.52, .54, 0.0, 0.0, -.30)
			for x in [-.17, .17]: k.doos(3, Vector2(x, -.028), Vector2(x, .028), Vector2(-.5, 0), Vector2(.45, 0), -.32, -.20)
			for i in 6: k.doos(5, Vector2(-.5, 0), Vector2(.5, 0), Vector2(-.4 + i * .15, -.012), Vector2(-.4 + i * .15, .012), -.31, -.27)
			k.doos(2, L - Vector2(0, .05), R + Vector2(0, .05), L - Vector2(0, .08), L + Vector2(0, .02), -.30, .06)
			var u := Vector2(3, 0); var U4 := [u, u, u, u]; var Z := Vector3(0, 0, -.32); var a := Vector2(-.5, -.5); var b := Vector2(.5, -.5); var c := Vector2(.5, .5); var e := Vector2(-.5, .5); k.vier([Vector3.ZERO, Z, Z, Vector3.ZERO], [a, a, e, e], Vector3.RIGHT, U4); k.vier([Z, Vector3.ZERO, Vector3.ZERO, Z], [b, b, c, c], Vector3.LEFT, U4)
		11: _raster(k, g, [-.25, 0.0, .25], [], .055, .09)
		13:      # balkon met spijlen
			k.doos(3, L - Vector2(0, .35), R + Vector2(0, .35), L - Vector2(0, .18), L - Vector2(0, .02), 0.0, 1.35)
			for s in [-1.0, 1.0]: k.doos(5, Vector2(.5 * s, .33 * s - .02), Vector2(.5 * s, .33 * s + .02), L, L + Vector2(0, 1.05), .02, 1.32)
			k.doos(5, L - Vector2(0, .35), R + Vector2(0, .35), L + Vector2(0, 1.0), L + Vector2(0, 1.05), 1.28, 1.33); k.doos(1, L - Vector2(0, .33), R + Vector2(0, .33), L + Vector2(0, .06), L + Vector2(0, .96), 1.30, 1.315)
	var m := ArrayMesh.new(); k.in_(m, koz)
	if g.P.size(): g.in_(m, ruit)
	m.custom_aabb = AABB(Vector3(-4, -4, -.5), Vector3(8, 8, 2)); vormen[t] = m; return m
