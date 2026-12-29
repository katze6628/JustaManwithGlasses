shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Stadsduif of kauw. COLOR.a: 0 romp, .3 kop, .6 vleugel, .9 staart. Per vogel: x = hoe ver de vleugels open zijn, y = pikken, z = fase, w = 1 voor een kauw
varying flat vec4 cu; varying vec3 kl;
void vertex() {
	cu = INSTANCE_CUSTOM; vec3 c = COLOR.rgb; float s = COLOR.a;
	if (cu.y > .001) {      // pikken: het lijf kantelt om de poten en de hals buigt mee, zonder dat er iets losraakt
		float w2 = smoothstep(.02, .10, -VERTEX.z); float a = -cu.y * 1.25 * w2; vec3 q = VERTEX - vec3(0.0, .10, -.035); float ca = cos(a), sa = sin(a);
		q.yz = vec2(ca * q.y - sa * q.z, sa * q.y + ca * q.z); NORMAL.yz = vec2(ca * NORMAL.y - sa * NORMAL.z, sa * NORMAL.y + ca * NORMAL.z); VERTEX = q + vec3(0.0, .10, -.035);
		float w1 = smoothstep(.040, .062, VERTEX.y) ; w1 = max(w1, w2); a = -cu.y * .62 * w1; q = VERTEX - vec3(0.0, .055, 0.0); ca = cos(a); sa = sin(a); q.yz = vec2(ca * q.y - sa * q.z, sa * q.y + ca * q.z); VERTEX = q + vec3(0.0, .055, 0.0);
	}
	if (s > .5 && s < .7) {
		float x = abs(VERTEX.x); float sl = sin(TIME * 47.0 + cu.z * 6.28); float buig = x * x * 1.6;
		VERTEX.x *= cu.x; VERTEX.y += cu.x * (sl * x * .95 - buig * (sl * .5 + .5) * .8); if (cu.x < .03) VERTEX = vec3(0.0, .09, 0.0);
	}
	if (cu.w > .5) c = mix(vec3(.018, .018, .022), vec3(.13, .13, .15), s > .2 && s < .4 ? step(.0, VERTEX.z + .095) : 0.0);
	kl = c;
}
void fragment() {
	ALBEDO = kl; ROUGHNESS = .55; SPECULAR = .35;
	float g = smoothstep(.10, .16, kl.g - kl.r * .7) * (1.0 - cu.w); EMISSION = vec3(0.0); METALLIC = g * .35;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
