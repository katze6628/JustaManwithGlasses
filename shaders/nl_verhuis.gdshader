shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/nl_tex.gdshaderinc"
global uniform float nl_slaap;
// Huizen uit de verte: echte vorm en kleur, ramen geschilderd. UV = meters, COLOR = steenkleur + zaad, UV2 = soort muur, 0 geen ramen 1 huis 2 loods
varying flat vec4 st; varying flat vec2 ty;
void vertex(){ st=COLOR; ty=UV2; }
void fragment(){
	vec3 k=st.rgb*(ty.x>.5?.95:1.25)*(.88+.24*fbm(UV*vec2(.4,.7)+st.a*30.)); float r=.85; vec3 em=vec3(0.); float w=floor(ty.y+.5);
	if(w>.5&&w<1.5){ vec2 c=vec2(2.5,2.85); vec2 id=floor(UV/c); vec2 p=fract(UV/c)*c; vec2 a=abs(p-vec2(1.25,1.65))-vec2(.62,.68); float e=max(a.x,a.y); float d=smoothstep(.10,.0,e); float g=smoothstep(.0,-.06,e); k=mix(k,vec3(.62,.61,.57),d*.8); k=mix(k,vec3(.05,.058,.066)+vec3(.10,.095,.085)*step(.6,h1(id+st.a*7.)),g); r=mix(r,.12,g); em=mix(vec3(1.,.58,.25),vec3(1.,.78,.52),h1(id+3.))*g*step(nl_slaap*.55+.45,h1(id*1.7+st.a*63.))*nl_avond*.5; }
	ALBEDO=k*(1.-.25*nl_nat); ROUGHNESS=r; SPECULAR=.3; EMISSION=em;
}
