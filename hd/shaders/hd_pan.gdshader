shader_type spatial;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// HD dakpannen: elke pan net anders, mos in de naden en onderaan, natte glans
instance uniform vec4 pan_i : instance_index(3) = vec4(.13,.12,.12,1.);
TEXK(tk); TEX(tn); TEX(to_);
varying flat vec4 pk; varying vec3 wp; varying vec3 wn;
void vertex(){ pk=pan_i; wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec2 t=UV/vec2(2.4,2.76); vec4 c=texture(tk,t); vec3 o=texture(to_,t).rgb; vec3 n=bc5(texture(tn,t).rg); float af=length(VERTEX); float l=dot(c.rgb,vec3(.33)); float s=max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b));
	float r=h1(floor(UV/vec2(.30,.345))+floor(wp.xz*.0)); vec3 k=pk.rgb*(.30+2.6*l)*mix(1.,.80+.40*r,smoothstep(80.,20.,af)); k=mix(k,c.rgb*.7,smoothstep(.02,.08,s)*.8); float g=fbm(UV*.5+wp.xz*.1); k*=.68+.6*g;
	float mos=smoothstep(.50,.72,fbm(UV*vec2(1.7,.8)+wp.z*.3))*mix(1.,.35,smoothstep(.6,.95,o.r)); k=mix(k,vec3(.090,.105,.050),mos*.55); float al=smoothstep(.6,.8,vn(UV*vec2(3.,.5)+9.)); k=mix(k,k*.7,al*.5);
	float open=hd_open(wp,wn); k*=1.-.32*nl_nat; ALBEDO=k; ROUGHNESS=mix(.84,mix(.34,.62,mos),nl_nat*.85); SPECULAR=.45; AO=o.r*open; AO_LIGHT_AFFECT=.4; EMISSION=hd_kaats(k,open); n.xy*=1.45; NORMAL=normalize(NORMAL*n.z+TANGENT*n.x+BINORMAL*n.y);
}
