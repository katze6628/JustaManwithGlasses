shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Slootwater: donker, bijna stil, met kroos en regenkringen
vec2 thuis(vec2 p){ return p.x>4500.?p-vec2(6000.,0.):p; }      // Bolle ligt ver weg: ruis en tegels rekenen vanaf het midden van de stad, anders strepen
varying vec3 wp; varying vec2 wl; uniform float kroos = .45;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wl=thuis(wp.xz); }
vec2 kring(vec2 p,float s,float o){ vec2 q=p*s; vec2 i=floor(q); float t=TIME*1.0+o+h1(i+o)*9.; vec2 c=vec2(h1(i+floor(t)*.37+o),h1(i.yx+floor(t)*.71+o))*.5+.25; float a=fract(t); vec2 d=fract(q)-c; float l=length(d); return d/max(l,.001)*sin((l-a*.42)*60.)*smoothstep(.06,.0,abs(l-a*.42))*(1.-a); }
void fragment(){ vec2 u=wl; float t=TIME*.35; vec2 g=vec2(vn(u*2.3+t)-vn(u*2.3+t+vec2(.3,0)),vn(u*2.3-t)-vn(u*2.3-t+vec2(0,.3)))*.10+(kring(u,2.1,0.)+kring(u+.4,3.3,2.))*.13*nl_nat*smoothstep(25.,6.,length(VERTEX)); float ks=wp.x>4500.?((wl.x>900.||wl.x<-430.)?.06:.34):kroos; float kr=smoothstep(1.-ks,1.-ks+.10,fbm(u*.7+2.)+.22*(vn(u*9.)-.5)); vec3 kk=mix(vec3(.10,.17,.035),vec3(.17,.24,.06),vn(u*46.))*(.7+.5*vn(u*90.)); ALBEDO=mix(vec3(.018,.020,.013),kk,kr); ROUGHNESS=mix(.035,.7,kr); SPECULAR=mix(.6,.35,kr); NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(g.x*(1.-kr),1.,g.y*(1.-kr))),0.)).xyz); }
