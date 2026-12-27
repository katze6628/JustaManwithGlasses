shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Slootwater: donker, bijna stil, met kroos en regenkringen
varying vec3 wp; uniform float kroos = .45;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
vec2 kring(vec2 p,float s,float o){ vec2 q=p*s; vec2 i=floor(q); float t=TIME*1.0+o+h1(i+o)*9.; vec2 c=vec2(h1(i+floor(t)*.37+o),h1(i.yx+floor(t)*.71+o))*.5+.25; float a=fract(t); vec2 d=fract(q)-c; float l=length(d); return d/max(l,.001)*sin((l-a*.42)*60.)*smoothstep(.06,.0,abs(l-a*.42))*(1.-a); }
void fragment(){ vec2 u=wp.xz; float t=TIME*.35; vec2 g=vec2(vn(u*2.3+t)-vn(u*2.3+t+vec2(.3,0)),vn(u*2.3-t)-vn(u*2.3-t+vec2(0,.3)))*.10+(kring(u,2.1,0.)+kring(u+.4,3.3,2.))*.13*nl_nat*smoothstep(25.,6.,length(VERTEX)); float kr=smoothstep(1.-kroos,1.-kroos+.10,fbm(u*.7+2.)+.22*(vn(u*9.)-.5)); vec3 kk=mix(vec3(.10,.17,.035),vec3(.17,.24,.06),vn(u*46.))*(.7+.5*vn(u*90.)); ALBEDO=mix(vec3(.018,.020,.013),kk,kr); ROUGHNESS=mix(.035,.7,kr); SPECULAR=mix(.6,.35,kr); NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(g.x*(1.-kr),1.,g.y*(1.-kr))),0.)).xyz); }
