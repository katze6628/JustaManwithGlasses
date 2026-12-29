shader_type spatial;
render_mode cull_back, diffuse_burley;
#include "res://shaders/nl_tex.gdshaderinc"
// De verte: vlakke vormen, maar met de kleur en het patroon van het echte ding, zodat je de wissel niet ziet
global uniform float nl_slaap; varying flat float deel; varying vec4 kl; varying flat vec4 ex; varying vec3 wq; varying float ver_;
void vertex(){
	deel=UV2.x; kl=COLOR; ex=INSTANCE_CUSTOM; vec3 v=VERTEX;
	if(UV2.y>.5){ float a=TIME*1.15+ex.a*40.; vec3 h=vec3(0.,86.3,0.); float c=cos(a),s=sin(a); vec3 q=v-h; v=h+vec3(q.x*c-q.y*s,q.x*s+q.y*c,q.z); NORMAL=vec3(NORMAL.x*c-NORMAL.y*s,NORMAL.x*s+NORMAL.y*c,NORMAL.z); }
	wq=(MODEL_MATRIX*vec4(v,1.)).xyz; ver_=distance(wq,CAMERA_POSITION_WORLD);
	if(deel>8.5&&deel<9.5){ vec3 z=normalize(cross(vec3(0.,0.,1.),normalize(CAMERA_POSITION_WORLD-wq))); wq+=z*UV.x*max(.016,ver_*.00042); v=(inverse(MODEL_MATRIX)*vec4(wq,1.)).xyz; NORMAL=vec3(0.,1.,0.); }
	if(deel>2.5&&deel<3.5){ v.xz+=sin(TIME*vec2(1.1,1.4)+wq.xz)*.03*max(v.y-2.,0.)*.3; }
	VERTEX=v;
}
void fragment(){
	vec3 k=kl.rgb; float ru=.85; vec3 em=vec3(0.); int d=int(deel+.5); float zd=ex.a;
	if(d==0){ // gevel: elke 5,4 m een huis, met twee ramen boven en een groot raam met deur beneden
		float b=5.4; float hu=floor(UV.x/b); vec2 p=vec2(fract(UV.x/b)*b,UV.y); float h=h1(vec2(hu,zd*91.)); if(h<.5) p.x=b-p.x; float rr=0.; float rand=0.; vec4 ra[4]={vec4(.7,3.2,2.3,4.6),vec4(3.0,3.4,4.5,4.6),vec4(1.75,.7,4.8,2.35),vec4(.45,.1,1.35,2.35)}; int wie=0;
		for(int i=0;i<4;i++){ vec2 a=min(p-ra[i].xy,ra[i].zw-p); float e=min(a.x,a.y); float w=smoothstep(-.08,.08,e-.05); if(e>-.09){ rand=max(rand,1.); wie=i; } rr=max(rr,w); }
		k*=.88+.24*fbm(vec2(UV.x*.4,UV.y*.7)+zd*30.); k=mix(k,vec3(.62,.61,.57),rand*.85); k=mix(k,vec3(.60,.59,.55),step(abs(p.y-2.75),.14)*.75);
		vec3 gl=wie==3?mix(vec3(.05,.09,.07),vec3(.30,.05,.04),h):vec3(.055,.062,.068)+vec3(.12,.115,.10)*step(.55,h1(vec2(hu*4.+float(wie),zd*37.))); k=mix(k,gl,rr); ru=mix(ru,.12,rr*float(wie!=3));
		float aan=step(nl_slaap*.55+.42,h1(vec2(hu*3.7+float(wie),zd*63.)+.3)); if(wie==3) aan=0.; em=mix(vec3(1.,.58,.25),vec3(1.,.78,.52),h1(vec2(hu,zd*7.)))*rr*aan*nl_avond*.55;
	} else if(d==1){ float y=fract(UV.y/.34); k*=(.80+.35*fbm(UV*vec2(.6,1.)+zd*20.))*(.85+.2*smoothstep(0.,.35,y)); k*=.93+.14*h1(floor(UV/vec2(.3,.34))); ru=.62; k=mix(k,vec3(.045,.055,.03),.35*smoothstep(.55,.8,fbm(UV*.5+zd*9.)));
	} else if(d==2){ k*=.90+.2*fbm(wq.xy*.7+wq.z); ru=.7;
	} else if(d==10){ float l=.5+.5*sin(UV.x*17.); k*=mix(.72,1.05,mix(l,.6,smoothstep(30.,90.,ver_))); k=mix(k,vec3(.05),step(UV.y,.3)); ru=.45;
	} else if(d==3){ vec3 o=NODE_POSITION_WORLD; float bo=fract(sin(dot(floor(wq.xz*.08),vec2(12.9898,78.233)))*43758.5); float h=clamp(bo*.75+(fbm(wq.xz*.5+wq.y*.4)-.5)*.9+.08,0.,1.); k=mix(vec3(.105,.135,.028),vec3(.30,.235,.030),smoothstep(.18,.42,h)); k=mix(k,vec3(.40,.170,.022),smoothstep(.42,.68,h)); k=mix(k,vec3(.255,.075,.020),smoothstep(.70,.95,h));
		float n=vn(wq.xy*3.1+wq.z*2.3)*.6+vn(wq.zy*5.7+wq.x*3.)*.5; k*=.32+.72*n; if(n<.36&&ver_<500.) discard; ru=.8; BACKLIGHT=k*.5;
	} else if(d==4){ k=vec3(.075,.062,.048);
	} else if(d==5){ k=vec3(.74,.75,.76); ru=.4;
	} else if(d==6){ k=vec3(.2,.02,.02); em=vec3(1.,.04,.02)*4.*max(nl_avond,.15)*step(.62,fract(TIME*.45+zd));
	} else if(d==7){ // straat van boven: rijweg, stoep, tuinen, en de kruisende weg met fietspad
		vec2 p=UV; float ax=abs(p.x); float az=abs(p.y); vec3 gr=mix(vec3(.052,.070,.020),vec3(.085,.092,.030),fbm(p*.22+zd*50.)); vec3 st=vec3(.19,.185,.175)*(.85+.3*fbm(p*.8)); vec3 weg=kl.rgb*(.82+.35*fbm(p*vec2(1.3,.4)+zd*10.));
		if(ex.r>.5){ k=ax<3.25?weg:(ax>5.4&&ax<7.4?vec3(.17,.055,.042):gr); } else { k=ax<2.55?weg:(p.x>-4.5&&p.x<6.5?st:mix(gr,st*.8,step(.55,h1(floor(p*vec2(.12,.18)))))); }
		if(az>46.4){ k=az<48.4?st:gr; if(az>51.2&&az<53.4) k=vec3(.17,.055,.042); if(az>56.8) k=vec3(.07,.07,.072); if(ax<2.6) k=weg; }
		ru=mix(.9,.35,nl_nat*step(ax,4.));
	} else if(d==8){ // weiland: elk perceel een eigen tint, met maaibanen, en sloten eromheen
		vec2 p=UV; float ax=abs(p.x); float az=abs(p.y); float pc=h1(vec2(step(0.,p.x),zd*77.)); vec3 a=mix(vec3(.050,.078,.018),vec3(.098,.112,.034),pc); a*=.78+.44*fbm(wq.xz*.09); a=mix(a,vec3(.13,.115,.05),.4*smoothstep(.55,.8,fbm(wq.xz*.05+9.))); a*=.94+.10*step(0.,sin(p.y*1.4))*step(.5,pc); k=a;
		if(az>48.4){ if(az>51.2&&az<53.4) k=vec3(.17,.055,.042); if(az>56.8) k=vec3(.07,.07,.072); } float s=min(min(abs(ax-.0),abs(ax-30.)),abs(az-45.5)); float wat=smoothstep(1.35,1.1,s)*step(az,47.); k=mix(k,vec3(.020,.024,.020),wat); k=mix(k,vec3(.20,.17,.085),smoothstep(1.9,1.5,s)*(1.-wat)*step(az,47.)*.6); ru=mix(.9,.06,wat);
	} else if(d==9){ k=vec3(.06); ALPHA=clamp(.016/max(.016,ver_*.00042),.10,1.)*smoothstep(900.,500.,ver_)*.9; }
	ALBEDO=k*(1.-.28*nl_nat*step(.3,ru)); ROUGHNESS=mix(ru,ru*.55,nl_nat); SPECULAR=.35; EMISSION=em;
}
