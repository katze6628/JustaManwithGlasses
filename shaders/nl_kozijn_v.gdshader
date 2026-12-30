shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Kozijnen en deuren (MultiMesh). VERTEX = afwijking in meters, UV2 = plek als deel van de maat, UV.x = onderdeel: 0 kozijn, 1 deur of plint, 2 dorpel, 3 dagkant, 4 garagedeur, 5 ijzer
const vec3 KOZ[6]=vec3[6](vec3(.80,.79,.75),vec3(.76,.72,.60),vec3(.060,.065,.072),vec3(.82,.82,.80),vec3(.12,.20,.15),vec3(.20,.10,.06));
varying flat vec4 ik; varying flat float deel; varying vec3 lp; varying flat float zd; varying flat vec3 ln;
void vertex(){ VERTEX.xy+=UV2*INSTANCE_CUSTOM.xy; ik=COLOR; deel=floor(UV.x+.5); lp=VERTEX; ln=NORMAL; zd=INSTANCE_CUSTOM.z; int k=int(floor((INSTANCE_CUSTOM.w+.5)/4.)); if(deel<.5) ik=vec4(KOZ[clamp(k,0,5)],1.); }
void fragment(){
	vec3 k=ik.rgb; float r=.36; float me=0.; vec2 u=abs(ln.z)>.5?lp.xy:(abs(ln.x)>.5?lp.zy:lp.xz); float v=fbm(u*vec2(3.,1.2)+zd*31.);
	if(deel>1.5&&deel<2.5){ k=vec3(.075,.050,.045); r=.28; } else if(deel>2.5&&deel<3.5){ k=ik.rgb*.8*(.8+.4*vn(u*14.)); r=.9; } else if(deel>3.5&&deel<4.5){ float g=abs(fract(lp.y/.52)-.5)*.52; k*=mix(.55,1.,smoothstep(.004,.012,g)); r=.45; } else if(deel>4.5){ k=vec3(.07,.075,.08); r=.45; me=.6; }
	k*=mix(.82,1.04,smoothstep(.25,.65,v)); ALBEDO=k*(1.-.12*nl_nat); ROUGHNESS=r+.12*(v-.5); METALLIC=me; SPECULAR=.45;
}
