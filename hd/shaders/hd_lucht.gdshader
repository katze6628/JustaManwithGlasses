shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/nl_tex.gdshaderinc"
// Laaghangende bewolking zoals op een gewone dag. Snachts de gescande wolken met de gloed van de kassen.
uniform sampler2D foto : filter_linear, repeat_enable; uniform float schemer = 0.0;
void sky(){
	float y=EYEDIR.y; vec3 c;
	if(y>0.){ vec2 p=EYEDIR.xz/(y+.12); vec2 w=vec2(TIME*.004,TIME*.002); float q=fbm(p*.55+w+3.); float a=fbm(p*vec2(.8,1.3)+q*1.6+w*2.); float b=fbm(p*2.6+a*1.5+w*3.); float d=smoothstep(.30,.72,a*.72+b*.28); vec3 donker=vec3(.40,.425,.465); vec3 licht=vec3(.86,.875,.89); float top=mix(.80,1.18,smoothstep(0.,.9,y)); c=mix(donker,licht,d)*top; c=mix(c,vec3(.86,.87,.86),exp(-y*7.)*.75); c+=vec3(.10,.085,.05)*exp(-pow(length(EYEDIR-normalize(vec3(.55,.42,-.6))),2.)*5.); vec3 sch=mix(vec3(.10,.125,.18),vec3(.30,.31,.36),d)*mix(vec3(1.),vec3(1.75,1.10,.75),exp(-y*4.)*smoothstep(-.2,1.,-EYEDIR.z)); c=mix(c,sch,schemer); 
		float el=asin(clamp(y,0.,1.))/1.5708; float az=atan(EYEDIR.z,EYEDIR.x)/6.28318; vec3 n=texture(foto,vec2(az+.6,clamp(1.-el,.004,.996))).rgb*.010; n+=vec3(.105,.060,.030)*exp(-y*5.)*(.5+.5*d)*(.6+.8*smoothstep(.0,1.,EYEDIR.x)); c=mix(c,n,nl_avond); }
	else c=mix(mix(vec3(.62,.64,.64),vec3(.16,.16,.18),schemer),vec3(.030,.022,.018),nl_avond)*mix(1.,.20,smoothstep(0.,-.12,y));      // de grond kaatst veel minder licht terug dan de lucht geeft
	COLOR=c*mix(.92,1.,nl_avond);
}
