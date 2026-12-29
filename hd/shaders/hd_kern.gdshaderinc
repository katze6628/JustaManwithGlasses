// HD: hoeveel hemel ziet een punt (uit een hoogtekaart van bovenaf), en is het beschut tegen regen
global uniform sampler2D hd_zicht;      // rgb = open hemel op 0, 3 en 7 m hoogte, a = hoogte / 40
global uniform vec4 hd_vak;             // midden x, midden z, breedte in m, sterkte 0..1
global uniform vec4 nl_zon;             // rgb = zonlicht op straat, a = regen
global uniform vec4 nl_zonr;            // xyz = naar de zon, w = hoeveel zon
float hd_rand(vec2 u){ vec2 q=abs(u-.5); return smoothstep(.5,.44,max(q.x,q.y)); }
float hd_hoogte(vec2 xz){ vec2 u=(xz-hd_vak.xy)/hd_vak.z+.5; return textureLod(hd_zicht,u,0.).a*40.*hd_rand(u); }
float hd_droog(vec3 w,vec3 n){ return hd_vak.w*smoothstep(.12,.45,hd_hoogte(w.xz+n.xz*.12)-w.y); }      // 1 = er zit iets boven
float hd_open(vec3 w,vec3 n){
	vec3 p=w+n*.55; vec2 u=(p.xz-hd_vak.xy)/hd_vak.z+.5; vec3 z=textureLod(hd_zicht,u,0.).rgb; float y=clamp(p.y,0.,7.);
	float o=mix(mix(z.r,z.g,clamp(y/3.,0.,1.)),z.b,clamp((y-3.)/4.,0.,1.)); o=mix(1.,o,hd_rand(u)*hd_vak.w); o=o*o*(.55)+o*.45;
	o*=mix(1.,mix(.30,.62,smoothstep(.0,1.2,w.y)),hd_droog(w,n));      // vlak onder een auto of bankje is het bijna donker
 o*=mix(1.,mix(.35,.8,smoothstep(.1,2.,w.y)),smoothstep(-.1,-.9,n.y)*hd_vak.w);
	return max(o,.06);
}
vec3 hd_kaats(vec3 k,float o){      // licht dat van stenen en straat terugkomt: grijs bij bewolking, warm als de zon op de baksteen staat
	return k*(vec3(.105,.095,.085)*(1.-o)*(1.-nl_avond)+nl_zon.rgb*vec3(1.,.80,.62)*(.045+.075*(1.-o)))*max(hd_vak.w,.35); }
