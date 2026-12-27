shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Sneldek betonpannen; UV in meters langs het dakvlak
instance uniform vec4 pan_i : instance_index(3) = vec4(.13,.12,.12,1.);
TEXK(tk); TEX(tn); TEX(to_);
varying flat vec4 pk; varying vec3 wp;
void vertex(){ pk=pan_i; wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 t=UV/vec2(2.4,2.76); vec4 c=texture(tk,t); vec3 o=texture(to_,t).rgb; vec3 n=bc5(texture(tn,t).rg); float l=dot(c.rgb,vec3(.33)); float s=max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b)); vec3 k=pk.rgb*(.35+2.6*l); k=mix(k,c.rgb*.8,smoothstep(.02,.08,s)); k*=.75+.5*fbm(UV*.5+wp.xz*.1); k=mix(k,vec3(.16,.17,.12),smoothstep(.55,.75,fbm(UV*vec2(1.3,.5)+wp.z))*.4);
	ALBEDO=k*(1.-.22*nl_nat); ROUGHNESS=mix(.82,.38,nl_nat*.8); SPECULAR=.45; AO=o.r; n.xy*=smoothstep(60.,12.,length(VERTEX)); NORMAL=normalize(NORMAL*n.z+TANGENT*n.x-BINORMAL*n.y*-1.);
}
