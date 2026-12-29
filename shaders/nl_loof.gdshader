shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// Herfstblad. Elk vlakje draagt zeven losse blaadjes; elke boom staat op zijn eigen moment in de herfst. COLOR.r = wind, COLOR.g = zaad
uniform sampler2D niets; varying float boom_; varying float ver_; varying vec3 wq;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; boom_=fract(sin(dot(floor(o.xz*2.),vec2(12.9898,78.233)))*43758.5); vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wq=w; float r=COLOR.r; vec3 v=vec3(sin(TIME*1.1+o.x*.3)+.4*sin(TIME*2.7+o.z),0.,.3*sin(TIME*1.4+o.x))*max(0.,VERTEX.y-2.2)*.009; float g=COLOR.g*40.; v+=vec3(sin(TIME*5.3+g+w.x*2.),sin(TIME*6.7+g*1.7),cos(TIME*4.9+g))*.016*(.6+.4*sin(TIME*.7+w.x*.2)); VERTEX+=v; ver_=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz); }
void fragment(){
	vec2 u=UV; float best=-1.; float kz=0.; float ner=0.; vec2 schuin=vec2(0.); float vol=mix(.35,1.05,smoothstep(.05,.55,boom_));
	for(int i=0;i<7;i++){ float z=fract(COLOR.g*91.7+float(i)*.6180339); float z2=fract(z*57.31+.17); if(z2>vol) continue; vec2 c=vec2(.18+.64*fract(z*13.7),.16+.68*fract(z*29.3+float(i)*.143)); float a=z*6.2831+float(i)*2.4; vec2 p=u-c; p=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p; p/=mix(.120,.175,z2/max(vol,.01)); float br=.52*(1.-p.y*p.y)*(1.-.28*p.y); float d=br-abs(p.x)-.035*sin(p.y*22.)*step(.05,br); d*=step(abs(p.y),1.); if(d>0.&&d>best){ best=d; kz=z2; ner=smoothstep(.05,.0,abs(p.x))*.6+smoothstep(.10,.0,abs(fract((p.y+abs(p.x)*.8)*3.5)-.5))*.25; schuin=vec2(p.x,p.y); } }
	float rand=mix(.02,-.10,smoothstep(12.,60.,ver_)); if(best<max(rand,.001)) discard;
	float h=clamp(boom_*.75+(kz-.5)*.75+(fbm(wq.xz*.5+wq.y*.4)-.5)*.9,0.,1.); vec3 k=mix(vec3(.105,.135,.028),vec3(.30,.235,.030),smoothstep(.18,.42,h)); k=mix(k,vec3(.40,.170,.022),smoothstep(.42,.68,h)); k=mix(k,vec3(.255,.075,.020),smoothstep(.70,.95,h)); k*=.75+.5*fract(kz*17.); k*=1.-.28*ner; k=mix(k,k*vec3(.42,.36,.32),smoothstep(.10,.0,best)*step(.55,kz));
	float open=hd_open(wq,vec3(0,1,0)); vec3 n=normalize(NORMAL); if(dot(n,VIEW)<0.) n=normalize(n+VIEW*1.2*(-dot(n,VIEW)+.1)); ALBEDO=k*(1.-.25*nl_nat); ROUGHNESS=mix(.62,.30,nl_nat); SPECULAR=.32; BACKLIGHT=k*vec3(1.25,1.05,.6)*.85; NORMAL=normalize(n+(TANGENT*schuin.x*.6)); AO=mix(.55,1.,smoothstep(1.,4.,distance(wq.xz,MODEL_MATRIX[3].xz)+.8))*open; AO_LIGHT_AFFECT=.35;
}
