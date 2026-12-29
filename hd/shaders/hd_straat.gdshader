shader_type spatial;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// HD: diepere voegen, plassen die tussen de stenen vollopen, droge plekken onder luifels. Alle verharding en grond in wereldmaat. soort: 0 klinkers keperverband, 1 elleboogverband, 2 stoeptegels 30x30, 3 asfalt, 4 rood asfalt, 5 grijze parkeerklinkers, 6 aarde/tuin, 7 gras, 8 grindtegels/terras
uniform int soort = 0; uniform vec3 tint : source_color = vec3(1.);
TEXK(tk); TEX(tn); TEX(to_); TEXK(bk); TEX(bn);
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
vec2 kring(vec2 p,float s,float o){ vec2 q=p*s; vec2 i=floor(q); float t=TIME*1.1+o+h1(i+o)*9.; vec2 c=vec2(h1(i+floor(t)*.37+o),h1(i.yx+floor(t)*.71+o))*.5+.25; float a=fract(t); vec2 d=fract(q)-c; float l=length(d); float w=sin((l-a*.42)*75.)*smoothstep(.05,.0,abs(l-a*.42))*(1.-a); return d/max(l,.001)*w; }
// echte diepte in de voegen: het oog loopt langs de hoogtekaart tot het een steen raakt, en van daar nog een keer richting de zon voor de schaduw
vec2 diepte(vec2 u,vec2 pv,sampler2D t,float maat,float diep_,vec2 zr,float af,inout float voegschaduw){
	float n=af<4.?14.:8.; float mip=af<4.?0.:1.; vec2 st=pv*diep_/n; vec2 q=u; float laag=0.; float h=1.-textureLod(t,q/maat,mip).a; float vh=h; float vl=0.;
	for(float i=0.;i<n;i++){ if(laag>=h) break; vh=h; vl=laag; q+=st; laag+=1./n; h=1.-textureLod(t,q/maat,mip).a; }
	float a=laag-h, b=vh-vl; q-=st*clamp(a/max(a+b,1e-4),0.,1.);
	if(nl_zonr.w>.02&&af<9.){ float h0=textureLod(t,q/maat,mip).a; float s=0.; for(float i=1.;i<=5.;i++){ float k=i/5.*.8; float hh=textureLod(t,(q+zr*diep_*k)/maat,mip).a; s=max(s,hh-h0-k*.95); } voegschaduw=1.-clamp(s*3.2,0.,.75)*nl_zonr.w*smoothstep(9.,6.,af); }
	return q; }
void fragment(){
	float voegschaduw=1.; vec2 u=wp.xz; float af=distance(wp,CAMERA_POSITION_WORLD); vec3 k; vec3 n=vec3(0,0,1); float r=.85; float ao=1.; float h=.5; vec2 dir=vec2(1,0); vec3 kijk=normalize(wp-CAMERA_POSITION_WORLD); vec2 pv=kijk.xz/max(.18,-kijk.y)*smoothstep(12.,5.,af)*step(.5,wn.y); vec2 zr=nl_zonr.xz/max(.12,nl_zonr.y); float grof=fbm(u*.23); float fijn=fbm(u*2.1);
	if(soort<=1||soort==5){
		float c0=soort==0?.70710678:1.; float s0=soort==0?.70710678:0.; vec2 q=vec2(c0*u.x-s0*u.y,s0*u.x+c0*u.y); if(af<12.) q=diepte(q,vec2(c0*pv.x-s0*pv.y,s0*pv.x+c0*pv.y),tk,1.6,.016,vec2(c0*zr.x-s0*zr.y,s0*zr.x+c0*zr.y),af,voegschaduw); vec2 t=q/1.6; vec4 c=texture(tk,t); n=bc5(texture(tn,t).rg); n.y=-n.y; vec3 o=texture(to_,t).rgb; n.xy=vec2(c0*n.x+s0*n.y,-s0*n.x+c0*n.y); h=c.a; ao=o.r; float l=dot(c.rgb,vec3(.3,.55,.15)); float st=smoothstep(.55,.70,h);
		float v=vn(q*6.3)*.5+vn(q*2.1)*.5; vec3 kk=soort==5?mix(vec3(.21,.21,.215),vec3(.30,.295,.285),v)*(.55+2.6*l):mix(mix(vec3(.215,.118,.092),vec3(.300,.172,.128),v),vec3(.185,.145,.138),step(.62,vn(q*5.1+9.)))*(.45+3.2*l); k=mix(vec3(.075,.07,.06)*(.6+fijn),kk*tint,st); float mos=smoothstep(.50,.72,fbm(u*.8+4.))*(1.-st); k=mix(k,vec3(.07,.10,.035),mos*.8); r=mix(.95,.78,st);
	} else if(soort==2){ if(af<12.) u=diepte(u,pv,tk,1.8,.010,zr,af,voegschaduw); vec2 t=u/1.8; vec4 c=texture(tk,t); n=bc5(texture(tn,t).rg); n.y=-n.y; ao=texture(to_,t).r; h=c.a; k=c.rgb*1.02*mix(vec3(.90,.89,.86),vec3(1.05),grof)*tint; vec2 rij=vec2(u.x+.15*mod(floor(u.y/.3),2.),u.y); float nw=step(.93,h1(floor(rij/.3)+3.)); k=mix(k,k*vec3(1.22,1.21,1.19),nw); r=.86; float kg=smoothstep(.028,.018,length(fract(u*.83+vec2(vn(floor(u*.83)*3.1),vn(floor(u*.83)*5.7+2.)))-.5))*step(.55,h1(floor(u*.83))); k=mix(k,vec3(.10,.10,.10),kg*.75); }      // ook de kauwgom hoort erbij
	else if(soort==3||soort==4){ vec2 t=u/1.35; vec2 t2=mat2(vec2(.8,.6),vec2(-.6,.8))*u/1.9; float m=smoothstep(.35,.65,fbm(u*.8)); vec4 c=mix(texture(bk,t),texture(bk,t2),m); n=bc5(mix(texture(bn,t).rg,texture(bn,t2).rg,m)); n.y=-n.y; h=c.a; float l=dot(c.rgb,vec3(.33)); k=soort==3?vec3(.125,.125,.128)*(.35+2.9*l):vec3(.215,.082,.064)*(.45+2.6*l); k*=.80+.4*grof; float sch=smoothstep(.007,.0,abs(fbm(u*.9+9.)-.47))*smoothstep(.5,.62,vn(u*.35+5.)); k*=1.-.6*sch; float lap=step(.90,h1(floor(u*.19)+7.)); vec2 lf=abs(fract(u*.19)-.5); k*=1.-.22*lap*step(max(lf.x,lf.y),.42); r=.82; }
	else if(soort==6){ float g=vn(u*38.); k=mix(vec3(.060,.045,.032),vec3(.115,.088,.062),fbm(u*6.))*(.7+.6*g); float bl=step(.80,vn(u*17.))*step(.45,vn(u*3.)); k=mix(k,mix(vec3(.20,.11,.045),vec3(.13,.09,.05),vn(u*9.)),bl*.8); n.xy=(vec2(vn(u*38.+vec2(.4,0)),vn(u*38.+vec2(0,.4)))-g)*.75*smoothstep(20.,4.,af); r=.95; h=fijn; }
	else if(soort==7){ float g=vn(u*vec2(60.,60.))*.5+vn(u*140.)*.5; k=mix(vec3(.050,.082,.026),vec3(.105,.135,.046),fbm(u*1.7))*(.55+.85*g); k=mix(k,vec3(.155,.140,.070),smoothstep(.52,.76,fbm(u*.6+3.))*.45); k=mix(k,vec3(.075,.058,.040),smoothstep(.66,.78,fbm(u*1.1+13.))*.7); float bl=step(.86,vn(u*15.))*step(.55,vn(u*2.3)); k=mix(k,vec3(.22,.12,.045),bl*.7); n.xy=(vec2(vn(u*50.+vec2(.4,0)),vn(u*50.+vec2(0,.4)))-vn(u*50.))*.22*smoothstep(26.,6.,af); r=.93; h=fijn; }
	else { vec2 t=u/.8; vec4 c=texture(bk,t); n=bc5(texture(bn,t).rg)*vec3(1.6,-1.6,1.); vec2 f=abs(fract(u/.4)-.5)*.4; float vg=smoothstep(.193,.199,max(f.x,f.y)); k=c.rgb*tint*.8; k=mix(k,vec3(.05),vg*.8); r=.88; h=mix(c.a,.0,vg); }
	// grote ongelijkmatigheid: vuil, slijtage en oude vlekken
	float hard=step(float(soort),5.5)+step(7.5,float(soort)); float mac=fbm(u*.11+31.); k*=mix(1.,mix(.72,1.16,smoothstep(.28,.72,mac)),hard); float olie=smoothstep(.70,.80,fbm(u*.7+50.))*hard; k*=1.-.35*olie;
	float open=hd_open(wp,wn); float dg=hd_droog(wp,vec3(0.)); float nat_=nl_nat*(1.-dg);
	// nat worden: eerst de voegen, dan lopen de lage delen vol; stenen die hoger liggen blijven eilandjes
	float laag=fbm(u*.55+vec2(1.7,5.2)); float water=(laag-.555)*1.9+.035*fijn; float plas=smoothstep(-.012,.022,water-(h-.35)*.085)*nat_*hard*step(.5,wn.y); float vocht=nat_*mix(.62,1.,smoothstep(.40,.58,laag));
	k*=mix(1.,.52,vocht); r=mix(r,mix(.36,.13,hard*smoothstep(.42,.6,laag)*smoothstep(.3,.8,h)),vocht*.9); n.xy*=mix(1.45,1.05,vocht); float rf=smoothstep(14.,5.,af); vec2 kr=vec2(0.); if(rf>0.&&plas>.01) kr=(kring(u,3.3,0.)+kring(u+.37,4.6,2.))*.09*rf*nl_zon.a;
	k*=mix(1.,.55,plas); r=mix(r,.025,plas); if(soort==3||soort==4) n.xy*=smoothstep(50.,8.,af); n=normalize(mix(n,vec3(kr.x,kr.y,1.),plas*.97));
	float blad=step(.875,vn(u*11.))*smoothstep(.55,.75,fbm(u*.45+21.))*hard; k=mix(k,mix(vec3(.24,.12,.04),vec3(.15,.08,.035),vn(u*4.)),blad*.75); r=mix(r,.6,blad*.7);
	k*=mix(voegschaduw,1.,plas); ALBEDO=k; ROUGHNESS=r; SPECULAR=mix(.45,.30,plas); AO=mix(ao,1.,plas)*open; AO_LIGHT_AFFECT=.45*(1.-nl_avond*.7); EMISSION=hd_kaats(k,open); vec3 w=abs(wn.y)>.5?normalize(vec3(n.x,n.z,n.y)):wn; NORMAL=normalize((VIEW_MATRIX*vec4(w,0.)).xyz);
}
