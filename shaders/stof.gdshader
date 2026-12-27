shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://shaders/lijf.gdshaderinc"
uniform sampler2D reli : hint_normal, filter_linear_mipmap_anisotropic; uniform float relief = 0.0; uniform float ruw = .88; uniform vec3 tint = vec3(1.);
void vertex(){ rp=CUSTOM0.xyz; float af; float x=armx(rp,af); float g=rp.x<0.?gips.x:gips.y; if(g>.5&&af<.10) VERTEX+=NORMAL*.006*smoothstep(.06,.10,x)*(1.-smoothstep(1.0,1.06,x)); }
void fragment(){
	float af; float x=armx(rp,af); float bl_=rp.x<0.?bloot.x:bloot.y;
	if(bl_>.5&&af<.11&&x<1.4){ float a=atan(rp.z,rp.y+rp.x*sign(rp.x)); float rafel=.13+(vn(vec3(a*3.,1.,2.))-.5)*.16+(vn(vec3(a*22.,4.,1.))-.5)*.07; if(x>rafel) discard; }
	float sk,su,sd,sw; snede(rp,sk,su,sd,sw); if(su<.0045+sw*.35+(vn(rp*vec3(700.,240.,700.))-.5)*.0045) discard;
	vec3 c=texture(kleur,UV).rgb*tint; float R=ruw; float S=.35; float bl,vlees; letsel(0.,c,R,S,bl,vlees);
	if(su<.05){ float b=(1.-smoothstep(.004,.010+.030*sd*vn(rp*55.),su))*aan; c=mix(c,c*vec3(.30,.035,.035)+vec3(.035,.001,.001),b*.9); R=mix(R,.4,b); c*=mix(.55,1.,smoothstep(.0045+sw*.35,.0085+sw*.35,su)); }
	if(relief>0.) { NORMAL_MAP=texture(reli,UV).rgb; NORMAL_MAP_DEPTH=relief; }
	float gg=(rp.x<0.?gips.x:gips.y)*step(af,.11)*smoothstep(.07,.09,x)*(1.-smoothstep(1.0,1.02,x)); c=mix(c,vec3(.74,.72,.67)*(.86+.18*vn(rp*vec3(60.,240.,60.))),gg);
	EMISSION=vec3(.008,.0001,.0001)*bl; ALBEDO=c; ROUGHNESS=clamp(R,.05,1.); SPECULAR=S;
}
