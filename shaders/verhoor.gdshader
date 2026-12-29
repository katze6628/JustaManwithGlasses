shader_type canvas_item;
// een kale kamer: systeemplafond, tl-licht, tafelblad, en een spiegelruit waar je zelf in zit
uniform float licht = 0.0; uniform float verh = 1.78;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float r(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + 1.0), f.x), f.y); }
void fragment() {
	vec2 p = UV; float flik = 1.0 - .06 * step(.985, h(vec2(floor(TIME * 14.0), 3.0))); vec2 q = (p - vec2(.5, .06)) * vec2(verh, 1.0);
	float l = exp(-dot(q, q) * 1.9); vec3 wand = vec3(.150, .162, .150) * (.85 + .3 * r(p * vec2(9, 5)) * .5 + .08 * r(p * vec2(420, 300)));
	vec3 k = wand * (l * 1.25 + .10);
	float naad = smoothstep(.0016, .0, abs(p.x - .22)) + smoothstep(.0016, .0, abs(p.x - .78)); k *= 1.0 - .35 * naad;
	vec2 ru = abs(p - vec2(.5, .40)) - vec2(.36, .155); float ruit = smoothstep(.003, .0, max(ru.x * verh, ru.y)); vec3 g = vec3(.018, .022, .022) + vec3(.05, .055, .05) * smoothstep(.56, .25, p.y) * (.6 + .4 * r(p * 6.0));
	// de weerspiegeling: hoofd en schouders, onscherp
	vec2 sp = (p - vec2(.5, .47)) * vec2(verh, 1.0); float kop_ = smoothstep(.062, .030, length(sp * vec2(1.25, 1.0) - vec2(0, -.05))); float sch = smoothstep(.17, .10, length((sp - vec2(0, .105)) * vec2(.82, 1.35))); g = mix(g, vec3(.010, .011, .011), max(kop_, sch) * .8);
	k = mix(k, g, ruit); k *= 1.0 - .55 * smoothstep(.010, .0, abs(max(ru.x * verh, ru.y) - .004));
	float ta = smoothstep(.835, .84, p.y); vec3 blad = vec3(.115, .105, .092) * (.75 + .25 * r(p * vec2(6, 240))) * (.35 + 1.3 * exp(-pow((p.x - .5) * 2.4, 2.0)) * smoothstep(1.12, .84, p.y)); k = mix(k, blad, ta); k *= 1.0 - .7 * smoothstep(.02, 0.0, abs(p.y - .853)) * step(.838, p.y) * .4;
	k *= 1.0 - .5 * smoothstep(.35, .95, length((p - .5) * vec2(1.3, 1.1))); k += (h(p * 900.0 + fract(TIME) * 60.0) - .5) * .012;
	COLOR = vec4(max(k, 0.0) * flik * licht, 1.0);
}
