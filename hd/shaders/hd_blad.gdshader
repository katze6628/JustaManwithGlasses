shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// Gras, riet, heg en struiken. COLOR.r = hoogte (wind), COLOR.g = zaad
uniform vec3 laag : source_color = vec3(.10,.15,.05); uniform vec3 hoog : source_color = vec3(.28,.33,.12); uniform float wind = .06; uniform float eind = 0.; uniform float dor : hint_range(0,1) = .25;
varying vec3 wq; varying float vast; varying float z_; varying float v_;
void vertex(){ vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wq=w; float s=sin(TIME*1.7+w.x*.6+w.z*.35)*.5+sin(TIME*3.9+w.x*2.1+w.z*1.7)*.25; VERTEX+=(inverse(MODEL_MATRIX)*vec4(vec3(.8,0.,.5)*(s+.35)*wind*COLOR.r*COLOR.r*(1.-COLOR.b),0.)).xyz; z_=fract(COLOR.g*7.3+vn(w.xz*.9)); v_=COLOR.r; vast=COLOR.b; NORMAL=normalize(mix(NORMAL,vec3(0,1,0),.45));
	if(eind>0.) VERTEX*=smoothstep(eind,eind*.68,distance(MODEL_MATRIX[3].xyz,CAMERA_POSITION_WORLD)); }      // gras zakt weg in plaats van plotseling te verdwijnen
void fragment(){ vec3 k=mix(laag,hoog,v_)*(.85+.5*z_); k=mix(k,vec3(.215,.165,.080)*(.6+.4*v_),step(1.-dor*.6,fract(z_*5.7))*(1.-vast)*.8); if(vast>.5) k=mix(laag,hoog,.25)*(.18+.55*vn((wq.xz+wq.yx)*38.));
	float open=hd_open(wq,vec3(0,1,0)); ALBEDO=k*(1.-.22*nl_nat); ROUGHNESS=mix(.70,.36,nl_nat*(1.-vast)); SPECULAR=.35; BACKLIGHT=k*.30*(1.-vast); AO=mix(.50,1.,v_)*open*mix(1.,.45,vast); AO_LIGHT_AFFECT=.5; NORMAL=normalize(FRONT_FACING?NORMAL:-NORMAL); if(!FRONT_FACING) NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(0.,1.2,0.,0.)).xyz); }
