shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, shadows_disabled;
// Kasglas. Overdag bijna onzichtbaar, 's nachts branden de lampen en kleurt alles oranje
global uniform float nl_avond; global uniform float nl_nat;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-vec3(6000.,0.,0.); }
void fragment(){
	vec2 r=abs(fract(wp.xz/vec2(1.12,1.12))-.5); float roe=smoothstep(.47,.485,max(r.x,r.y)); float fr=pow(1.-abs(dot(normalize(NORMAL),VIEW)),3.);
	float vlek=fract(sin(dot(floor(wp.xz/1.12),vec2(12.9898,78.233)))*43758.5);
	ALBEDO=mix(vec3(.62,.70,.70),vec3(.80),roe); ROUGHNESS=.08+.25*vlek; SPECULAR=.7; METALLIC=0.;
	EMISSION=vec3(1.,.47,.12)*nl_avond*(1.1+.5*vlek)*(1.-roe*.8); ALPHA=clamp(.10+.10*vlek+.55*fr+.55*roe+.30*nl_avond,0.,.95);
}
