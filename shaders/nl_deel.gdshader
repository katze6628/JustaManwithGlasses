shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/nl_tex.gdshaderinc"
#include "res://shaders/nl_deuk.gdshaderinc"
// Glas, lampen en onderkant van een auto met schade. soort 2 = binnenkant, 3 = achterlicht, 4 = hoort nergens bij
uniform vec3 kleur : source_color = vec3(.02); uniform float ruw=.5; uniform float metaal=0.; uniform vec3 gloed : source_color = vec3(0.); uniform float gloed_e=0.; uniform int soort=0;
uniform float model=0.; uniform int deel=0; uniform int weg=0;
varying vec3 lp; varying vec3 ln; varying float kreuk_; varying vec4 vk;
void vertex(){ lp=VERTEX; ln=NORMAL; vk=COLOR; vec3 nn=NORMAL; kreuk_=deukn(VERTEX,nn,soort==2?0.:.4); NORMAL=nn; }
void fragment(){
	if(soort!=2&&soort!=4){ int dl=deelvan(lp,ln,model); if(deel>0){ if(dl!=deel) discard; } else if(dl>0&&((weg>>dl)&1)==1) discard; }
	else if(deel>0) discard;
	vec3 k=kleur; float r=ruw; float m=metaal; vec3 N=NORMAL; if(!FRONT_FACING) N=-N; float s=.6; float barst=0.; if(soort==2) k=vk.rgb;
	float gl=1.;
	if(soort==3){ float y=fract(lp.y*34.),x=fract(abs(lp.x)*30.); float rib=smoothstep(.0,.25,y)*smoothstep(1.,.75,y)*smoothstep(0.,.2,x); float led=step(.5,fract(lp.y*11.3)); k*=.55+.6*rib; r=.06; gl=(.35+.65*rib)*(.35+1.3*led); s=.7; }      // achterlicht: ribbels en ledbanden achter glad glas
	if(kreuk_>.01){ vec3 fl=normalize(cross(dFdx(VERTEX),dFdy(VERTEX))); if(dot(fl,VIEW)<0.) fl=-fl; N=normalize(mix(N,fl,smoothstep(.01,.08,kreuk_)*.3)); }
	ALBEDO=k; ROUGHNESS=r; METALLIC=m; SPECULAR=s; NORMAL=N; EMISSION=gloed*gloed_e*gl*(1.-smoothstep(.05,.12,kreuk_));
}
