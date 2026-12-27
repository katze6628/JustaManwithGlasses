shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://shaders/nl_tex.gdshaderinc"
// Gras, riet, heg en struiken. COLOR.r = hoogte (wind), COLOR.g = zaad
uniform vec3 laag : source_color = vec3(.10,.15,.05); uniform vec3 hoog : source_color = vec3(.28,.33,.12); uniform float wind = .06; uniform float dor : hint_range(0,1) = .25;
varying float vast; varying float z_; varying float v_;
void vertex(){ vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float s=sin(TIME*1.7+w.x*.6+w.z*.35)*.5+sin(TIME*3.9+w.x*2.1+w.z*1.7)*.25; VERTEX+=(inverse(MODEL_MATRIX)*vec4(vec3(.8,0.,.5)*(s+.35)*wind*COLOR.r*COLOR.r*(1.-COLOR.b),0.)).xyz; z_=fract(COLOR.g*7.3+vn(w.xz*.9)); v_=COLOR.r; vast=COLOR.b; NORMAL=normalize(mix(NORMAL,vec3(0,1,0),.65)); }
void fragment(){ vec3 k=mix(laag,hoog,v_)*(.7+.55*z_); k=mix(k,vec3(.30,.235,.11)*(.6+.5*v_),step(1.-dor,fract(z_*5.7))*(1.-vast)); if(vast>.5){ vec3 w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz; k=mix(laag,hoog,.35)*(.35+.9*vn((w.xz+w.yx)*38.)); } ALBEDO=k*(1.-.15*nl_nat); ROUGHNESS=mix(.75,.42,nl_nat); SPECULAR=.35; BACKLIGHT=k*.35; AO=mix(.55,1.,v_); AO_LIGHT_AFFECT=.3; }
