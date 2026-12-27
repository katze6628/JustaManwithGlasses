shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Ruit met een Nederlandse kamer erachter: open gordijnen, planten in de vensterbank, eettafel onder een lamp.
// UV = meters vanaf het midden van de ruit, UV2 = halve maat, COLOR.r = kamerzaad, COLOR.g = 1 beneden / 0 boven, COLOR.b = matglas
instance uniform vec4 ruit_i : instance_index(2) = vec4(0.);   // x = zaad van het huis
varying vec3 wp; varying vec3 T; varying vec3 B; varying vec3 Nw; varying vec2 hm; varying flat vec4 kl; varying flat float zd;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; mat3 m=mat3(MODEL_MATRIX); T=normalize(m*TANGENT); Nw=normalize(m*NORMAL); B=vec3(0,1,0); hm=UV2; kl=COLOR; zd=fract(ruit_i.x*7.31+COLOR.r*3.77)*97.; }
void fragment(){
	vec2 u=UV; vec3 vd=normalize(wp-CAMERA_POSITION_WORLD); vec3 r=vec3(dot(vd,T),vd.y,max(.03,-dot(vd,Nw))); r.x=abs(r.x)<.002?.002:r.x; r.y=abs(r.y)<.002?.002:r.y; float ben=kl.g; float D=mix(3.4,6.8,ben);
	vec2 hw=vec2(mix(1.9,2.6,ben),1.32); vec2 mid=vec2((h1(vec2(zd,1.))-.5)*.6,mix(.30,.12,ben)); vec3 p=vec3(u,0.);
	vec3 tm=vec3((mid.x+hw.x*sign(r.x)-p.x)/r.x,(mid.y+hw.y*sign(r.y)-p.y)/r.y,D/r.z); float t=min(tm.x,min(tm.y,tm.z)); t=clamp(t,0.,30.); vec3 q=p+r*t;
	vec3 wand=mix(vec3(.62,.59,.53),mix(vec3(.45,.50,.50),vec3(.55,.42,.34),h1(vec2(zd,4.))),step(.55,h1(vec2(zd,3.)))); vec3 k;
	if(t==tm.z){ k=wand; if(ben>.5){ vec2 s=abs(vec2(q.x-mid.x,q.y+.05))-vec2(1.35,1.0); if(max(s.x,s.y)<0.) k=mix(vec3(.55,.60,.62),vec3(.10,.12,.09),smoothstep(-.35,-.1,-q.y-.1))*(1.-nl_avond)*1.6+vec3(.01); }      // doorzon: je kijkt er dwars doorheen naar de achtertuin
		vec2 s2=abs(vec2(q.x-mid.x-1.7,q.y-.25))-vec2(.35,.28); if(max(s2.x,s2.y)<0.) k=mix(vec3(.3,.12,.08),vec3(.15,.25,.35),vn(q.xy*5.+zd)); }
	else if(t==tm.y) k=r.y>0.?vec3(.78):mix(vec3(.30,.19,.11),vec3(.36,.34,.31),step(.5,h1(vec2(zd,6.))))*(.85+.25*step(.5,fract(q.x*6.)));
	else { k=wand*.9; vec2 b=abs(vec2(q.z-D*.6,q.y+.35))-vec2(.55,.95); if(max(b.x,b.y)<0.) k=vec3(.20,.13,.08)*(.5+h1(floor(vec2(q.z*24.,q.y*3.)+zd))); }
	// meubels: bank en tafel als lage blokken
	if(ben>.5){ float zb=1.5+h1(vec2(zd,8.)); float tb=(zb-p.z)/r.z; vec3 qb=p+r*tb; if(tb<t&&abs(qb.x-mid.x-.6)<1.05&&qb.y<-.62+.06*smoothstep(1.05,.9,abs(qb.x-mid.x-.6))&&qb.y>-1.3){ k=mix(vec3(.18,.19,.21),vec3(.30,.20,.14),h1(vec2(zd,9.)))*(.8+.3*vn(qb.xy*8.)); q=qb; t=tb; } }
	float aan=step(mix(.62,.36,ben),h1(vec2(zd,12.)))*nl_avond; float tv=step(.80,h1(vec2(zd,13.)))*ben*nl_avond; vec3 lk=mix(vec3(1.,.66,.36),vec3(1.,.80,.58),h1(vec2(zd,14.))); vec3 lm=vec3(mid.x+(h1(vec2(zd,15.))-.5)*1.4,mid.y+hw.y-.62,D*.45);
	float ld=distance(q,lm); vec3 L=lk*aan*(1.25/(.5+ld*ld)+.16)+vec3(.35,.5,1.)*tv*(.25+.12*vn(vec2(TIME*4.,zd)))/(.4+pow(distance(q,vec3(-hw.x,-.4,2.)),2.)); vec3 dag=vec3(.55,.62,.70)*(1.-nl_avond)*(.13+.42*exp(-q.z*.55)); vec3 em=k*(L+dag);
	vec3 dl=lm-p; float bol=length(cross(dl,normalize(r))); em+=lk*aan*2.2*smoothstep(.17,.15,bol)*step(0.,lm.z);
	// vensterbank met planten en prullaria
	float sb=u.y+hm.y; float ding=0.; vec3 dk=vec3(0.); if(kl.b<.5){ for(int i=0;i<5;i++){ float f=float(i); float z1=h1(vec2(zd+f,21.)); if(z1<.35) continue; float x0=(f+.5)/5.*2.*hm.x-hm.x+(h1(vec2(zd+f,22.))-.5)*.2; float px=u.x-x0-r.x/r.z*.10; float py=sb-r.y/r.z*.10; float hp=.10+.05*z1; float pot=step(abs(px),.055+.02*py/hp)*step(py,hp)*step(0.,py); float bh=.16+.35*h1(vec2(zd+f,23.)); vec2 bl=vec2(px/(.10+.07*z1),(py-hp-bh*.5)/(bh*.55)); float blad=step(length(bl)+.45*(vn(vec2(px*60.+f*9.,py*34.))-.5)+.3*(vn(vec2(px*22.,py*16.+f))-.5),.86)*step(.55,z1); if(pot>0.){ ding=1.; dk=mix(vec3(.75,.73,.70),mix(vec3(.45,.18,.10),vec3(.12,.14,.16),h1(vec2(zd+f,24.))),step(.4,h1(vec2(zd+f,25.)))); } else if(blad>0.){ ding=1.; dk=vec3(.07,.15,.05)*(.6+.9*vn(vec2(px*50.,py*30.))); if(z1>.86&&vn(vec2(px*70.,py*70.))>.66) dk=vec3(.75,.55,.62); } } }
	em=mix(em,dk*(dag*1.6+lk*aan*.28+.015),ding);
	// gordijnen opzij, soms vitrage of een rolgordijn
	float gz=h1(vec2(zd,31.)); float gb=hm.x*mix(.80,.96,gz); if(gz>.86) gb=hm.x*.02; float gor=smoothstep(.0,.012,abs(u.x)-gb); float pl=.62+.38*sin(u.x*70.+2.5*vn(u*3.)); vec3 gk=mix(vec3(.62,.60,.55),mix(vec3(.24,.27,.30),vec3(.45,.33,.22),h1(vec2(zd,32.))),step(.45,h1(vec2(zd,33.)))); em=mix(em,gk*pl*(dag*1.5+lk*aan*.42+.01),gor);
	float rol=step(.72,h1(vec2(zd,34.)))*step(hm.y*(1.-1.7*h1(vec2(zd,35.))),u.y); em=mix(em,vec3(.66,.64,.60)*(dag*1.5+lk*aan*.42+.01),rol); em=mix(em,vec3(.55,.6,.6)*(dag*1.2+lk*aan*.35),kl.b*.96);
	float vuil=fbm(u*4.+zd)*.6; vec2 g=vec2(u.x*50.,u.y*34.+zd); vec2 id=floor(g); float dr=nl_nat*step(.70,h1(id+zd))*smoothstep(.32,.12,length(fract(g)-.5))*smoothstep(8.,3.,length(VERTEX)); vec2 dn=(fract(g)-.5)*dr;
	float fr=pow(1.-clamp(dot(-vd,Nw),0.,1.),4.); EMISSION=em*(1.-.6*fr)*.95; ALBEDO=vec3(.015)+vec3(.03)*vuil; ROUGHNESS=.04+.05*vuil; SPECULAR=.75; vec3 golf=T*((vn(u*1.3+zd)-.5)*.022)+B*((vn(u*1.1+zd+9.)-.5)*.022);
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(Nw+golf+T*dn.x*.8+B*dn.y*.8),0.)).xyz);
}
