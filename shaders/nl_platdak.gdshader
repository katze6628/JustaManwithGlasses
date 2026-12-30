shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Platte daken: bitumen met naden, grind en plassen. COLOR = kleur + zaad, UV in meters
TEXK(bk); TEX(bn); varying flat vec4 st;
void vertex(){ st=COLOR; }
void fragment(){ vec2 u=UV; float g=step(.55,st.a); vec4 b=texture(bk,u/mix(1.6,.7,g)); float l=dot(b.rgb,vec3(.33)); vec3 k=mix(st.rgb*(.55+1.5*l),vec3(.30,.29,.27)*(.35+1.7*l),g); float naad=smoothstep(.03,.0,abs(fract(u.x+.5)-.5))*(1.-g); k*=1.-.3*naad; float v=fbm(u*.35+st.a*20.); k*=mix(.75,1.1,v); k=mix(k,vec3(.10,.12,.05),smoothstep(.62,.8,fbm(u*.8+st.a*9.))*.6); float plas=smoothstep(.56,.63,v)*nl_nat; vec3 n=bc5(texture(bn,u/1.2).rg); n.xy*=.5*(1.-plas)*smoothstep(40.,10.,length(VERTEX)); ALBEDO=k*(1.-.4*plas); ROUGHNESS=mix(.92,.05,plas); SPECULAR=.4; NORMAL=normalize(NORMAL*n.z+TANGENT*n.x+cross(NORMAL,TANGENT)*n.y); }
