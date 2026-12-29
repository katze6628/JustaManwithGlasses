shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
// Een plas of spetter bloed op straat of tegen een muur. Glad en bol aan de rand, dieper rood in het midden, met losse druppels eromheen.
#include "res://shaders/bloed.gdshaderinc"
uniform float zaad=0.; uniform float groot=1.; uniform float oud=0.; uniform float spet=0.;
varying float z_; varying float o_;
void vertex(){ z_=zaad+INSTANCE_CUSTOM.x*40.*spet; o_=mix(oud,INSTANCE_CUSTOM.y,spet); }
float vorm(vec2 c){      // hoogte van het laagje: 0 aan de rand, 1 in het midden
	float w=1.-.5*spet; float r=length(c)+((bvn(c*1.7+z_)-.5)*.62+(bvn(c*4.3+z_*1.7)-.5)*.24+(bvn(c*11.+z_)-.5)*.05)*w; float h=1.-smoothstep(.0,1.,r/.68); float vlak=1.-smoothstep(.70,1.,r/.68);
	float s=0.; vec2 g=c*(spet>.5?3.2:5.5); vec2 id=floor(g);
	for(int i=0;i<9;i++){ vec2 e=id+vec2(float(i%3)-1.,float(i/3)-1.); float k=bh1(e+z_*7.); if(k<.80) continue; vec2 m=(e+.5+(vec2(bh1(e+3.+z_),bh1(e+9.+z_))-.5)*.6); float rr=(k-.78)*(spet>.5?1.5:1.15); float dd=length(g-m); s=max(s,(1.-smoothstep(rr*.55,rr,dd))*.5*step(length(m)/(spet>.5?3.2:5.5),.93)); }
	return max(vlak*(.62+.38*smoothstep(.1,.9,h)),s);
}
void fragment(){
	vec2 c=(UV*2.-1.)*groot; float h=vorm(c); if(h<.004) discard;
	float dun=bvn(c*9.+z_)*.35+bvn(c*23.+z_)*.15; float dikte=mix(.30,1.05,smoothstep(.1,.95,h))*(.72+dun)*(1.-.30*spet); vec3 k=bloedkleur(dikte);
	float korst=o_*smoothstep(.25,.0,abs(h-.18)); k=mix(k,k*vec3(.34,.42,.45),clamp(o_*.75+korst*.5,0.,1.));      // drogen: donkerder en doffer, het eerst aan de rand
	vec2 e=vec2(.018,0.); vec2 gr=vec2(vorm(c+e.xy)-h,vorm(c+e.yx)-h)/e.x; gr*=min(1.,3.2/max(length(gr),.001)); NORMAL=normalize(NORMAL-(TANGENT*gr.x+BINORMAL*gr.y)*.045*(1.-.6*o_));
	ALBEDO=k; ROUGHNESS=mix(.045,.55,o_)+.05*dun; SPECULAR=mix(.42,.30,o_); ALPHA=smoothstep(.004,.07,h)*mix(.86,.985,smoothstep(.0,.35,h));
}
