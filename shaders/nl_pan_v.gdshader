shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Dakpannen van de echte stad: kleur uit COLOR, UV in meters langs het dakvlak
TEXK(tk); TEX(tn); TEX(to_);
varying flat vec4 pk; varying vec3 wp;
void vertex(){ pk=COLOR; wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 t=UV/vec2(2.4,2.76); vec4 c=texture(tk,t); vec3 o=texture(to_,t).rgb; vec3 n=bc5(texture(tn,t).rg); float l=dot(c.rgb,vec3(.33)); float s=max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b)); vec3 k=pk.rgb*(.35+2.6*l); k=mix(k,c.rgb*.8,smoothstep(.02,.08,s)*(.10+.45*smoothstep(.45,.7,fbm(UV*.23+pk.a*17.)))); k*=.75+.5*fbm(UV*.5+fract(wp.xz*.0013)*9.); k=mix(k,vec3(.16,.17,.12),smoothstep(.55,.75,fbm(UV*vec2(1.3,.5)+pk.a*37.))*.4);
	ALBEDO=k*(1.-.22*nl_nat); ROUGHNESS=mix(.82,.38,nl_nat*.8); SPECULAR=.45; AO=o.r; n.xy*=smoothstep(60.,12.,length(VERTEX)); NORMAL=normalize(NORMAL*n.z+TANGENT*n.x-BINORMAL*n.y*-1.);
}
