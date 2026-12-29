shader_type spatial;
render_mode diffuse_burley;
#include "res://shaders/lijf.gdshaderinc"
uniform float stub = 0.0; uniform float blos = 0.0; uniform float wallen = 0.0; uniform float bleek = 0.0; uniform float stuw = 0.0; uniform float lichter = 1.0; uniform vec3 stubkl = vec3(.06,.045,.035); uniform vec3 oog = vec3(.03,1.638,-.07);
uniform float vkant = 0.0; uniform vec3 vas; uniform vec3 vdor; uniform vec3 vm[4]; uniform vec3 vj[4]; uniform vec4 vb[4]; uniform vec3 vx[4];      // vb: knik, plek, zijwaarts, hele vinger omhoog. vx: verschuiving, open wond, blauw
vec3 om(vec3 p, vec3 as_, float a){ return p*cos(a)+cross(as_,p)*sin(a)+as_*dot(as_,p)*(1.-cos(a)); }
vec3 vinger(vec3 p, int i, float u, float scherp, bool richting){
	vec4 b=vb[i]; float w=smoothstep(b.y-scherp,b.y+scherp,u); vec3 q=richting?p:p-vj[i]; q=om(q,vas,-b.x*w); q=om(q,vdor,b.z*w); if(!richting) q+=vdor*vx[i].x*w+vj[i];
	float m=smoothstep(-.12,.16,u); if(!richting) q-=vm[i]; q=om(q,vas,-b.w*m); if(!richting) q+=vm[i]; return q; }
uniform vec2 kap = vec2(0.);      // 1 = zonder hoofd, 2 = alleen het hoofd; y = hoogte van de snede
uniform float vkaan = 0.; uniform vec4 vk[2]; uniform mat3 hbs[2]; uniform vec3 pols[2];      // naar achteren gebroken vingers van buurtbewoners
uniform float mondy = 0.; uniform float mondz = -.104; instance uniform vec4 kopq : instance_index(6) = vec4(0.,0.,0.,1.);      // mond: hoogte van de liplijn, en de stand van het hoofd
vec3 qdr(vec4 q,vec3 v){ return v+2.*cross(q.xyz,cross(q.xyz,v)+q.w*v); }
varying float nrz; uniform float hand = 0.0; uniform mat3 hb; varying vec3 vi;      // vinger, plek, -
void vertex(){
	rp=CUSTOM0.xyz; onder=CUSTOM0.w; float d=rp.x<0.?uitdr.x:uitdr.y; vi=vec3(-1.,0.,0.); vec3 e=hand>.5?vec3(0.):CUSTOM1.xyz*d+CUSTOM2.xyz*uitdr.z*(1.-.75*d);
	float z=0.; for(int i=0;i<16;i++){ if(mate[i].x>.01){ float a=distance(rp,wond[i].xyz)/(wond[i].w*1.15); z+=min(mate[i].x,1.3)*exp(-a*a); } }
	if(hand>.5&&vkant!=0.&&sign(rp.x)==sign(vkant)&&CUSTOM1.x>-.5){
		int f=int(CUSTOM1.x+.5); vi=vec3(float(f),CUSTOM1.y,1.); vec4 b=vb[f]; float br=vx[f].z; VERTEX+=NORMAL*(.0030*exp(-(vi.y-b.y)*(vi.y-b.y)*5.)*br);
		vec3 q=vinger(rp,f,vi.y,b.y>.8?.17:.10,false); VERTEX+=hb*(q-rp); vec3 n=transpose(hb)*NORMAL; NORMAL=normalize(hb*vinger(n,f,vi.y,b.y>.8?.17:.10,true)); }
	if(vkaan>.5&&hand>.5){
		int kk=rp.x<0.?0:1; float sk=kk==0?-1.:1.; vec3 dd=vec3(sk*.70711,-.70711,0.), dr=vec3(sk*.70711,.70711,0.); vec3 q=rp-pols[kk]; float u=dot(q,dd);
		int f=q.z<-.014?0:(q.z<.011?1:(q.z<.032?2:3)); float ab=q.z<-.040?0.:vk[kk][f]; float gb=f==3?.074:.086; float w=smoothstep(gb-.006,gb+.008,u)*ab;
		if(abs(w)>.001){ float d1=u-gb, h=dot(q,dr); float zj=q.z+(u-gb)*w*.22*(f==0?-1.:(f==3?1.:(f==1?-.5:.6))); vec3 nq=dd*(gb+d1*cos(w)-h*sin(w)*.6)+dr*(h*mix(1.,cos(w),.6)+d1*sin(w)); nq.z=zj; VERTEX+=hbs[kk]*(nq-q); }
	}
	float af; float ax_=armx(rp,af); int k=rp.x<0.?0:1; vec4 b=breuk[k];
	if(b.w>0.&&af<.09){ vec3 q=rp-b.xyz; vec3 dd=vec3(k==0?-.70711:.70711,-.70711,0.); vec3 pl=vec3(k==0?.70711:-.70711,-.70711,0.); float l=dot(q,dd), a=q.z, h=dot(q,pl); float ov=length(vec2(l/.022,a/.0125)); float voor=smoothstep(-.030,-.012,h);
		z-=0.; VERTEX+=NORMAL*b.w*aan*voor*(-.0085*(1.-smoothstep(.35,1.0,ov))+.0034*exp(-(ov-1.25)*(ov-1.25)*10.)); VERTEX+=NORMAL*b.w*.0065*exp(-l*l/.003025); }
	float gi=k==0?gips.x:gips.y; if(gi>.5&&af<.09) VERTEX+=NORMAL*.007*smoothstep(.06,.10,ax_)*(1.-smoothstep(1.10,1.16,ax_));
	VERTEX+=TANGENT*e.x+BINORMAL*e.y+NORMAL*(e.z+min(z,1.6)*.0080*aan);
	nrz=qdr(vec4(-kopq.xyz,kopq.w),NORMAL).z;
	if(mondy>.1&&uitdr.w>.004&&hand<.5&&rp.y>mondy-.09&&rp.y<mondy+.03){      // kaak om het scharnier voor het oor; alles onder de liplijn gaat mee, bij de mondhoeken steeds minder
		float y0=rp.y-mondy, ax=abs(rp.x); vec3 nr=qdr(vec4(-kopq.xyz,kopq.w),NORMAL); float onder_=smoothstep(.0012,-.0012,y0-nr.y*.0045*smoothstep(-.03,-.085,rp.z)); float breed=mix(1.-smoothstep(.008,.027,ax),1.,smoothstep(-.004,-.030,y0)); float voor=smoothstep(.030,-.030,rp.z)*smoothstep(-.088,-.050,y0); float a=uitdr.w*.21*onder_*breed*voor; vec3 q=rp-vec3(rp.x,mondy+.034,.006); vec3 d=vec3(0.,a*q.z,-a*q.y*.5); d.y+=uitdr.w*.0016*(1.-onder_)*(1.-smoothstep(.0,.016,y0))*(1.-smoothstep(.006,.024,ax))*step(rp.z,-.085); d.x-=rp.x*uitdr.w*.10*(1.-smoothstep(.0,.014,abs(y0)))*step(rp.z,-.08); VERTEX+=qdr(kopq,d); }
}
float porie(vec3 p){ return vn(p*1900.)*.55+vn(p*620.)*.45; }
void fragment(){
	if(onder>.5&&(rp.x<0.?bloot.x:bloot.y)<.5) discard;
	if(kap.x>.5){ float ky=rp.y+rp.z*.18+(vn(rp*90.)-.5)*.010-kap.y; if(abs(rp.x)<.16&&(kap.x<1.5?ky>0.:ky<0.)) discard; }
	vec3 c=texture(kleur,UV).rgb; float l=dot(c,vec3(.33)); vec3 N=NORMAL; float R=mix(.54,.38,vn(rp*24.)); float S=.42; float y=rp.y-oog.y, z=rp.z-oog.z, ax=abs(rp.x);
	float dicht=length(VERTEX);
	if(dicht<3.2){   // van dichtbij: porien en fijne rimpels
		vec2 px=1.5/vec2(textureSize(kleur,0)); float lx=dot(texture(kleur,UV+vec2(px.x,0)).rgb,vec3(.33))-l, ly=dot(texture(kleur,UV+vec2(0,px.y)).rgb,vec3(.33))-l; float k=1.-smoothstep(1.8,3.2,dicht);
		N=normalize(N-(TANGENT*lx+BINORMAL*ly)*2.4*k); float p=porie(rp); N=normalize(N+(TANGENT*(porie(rp+vec3(.00022,0,0))-p)+BINORMAL*(porie(rp+vec3(0,.00022,0))-p))*.28*k); R+=p*.10*k;
	}
	float vlk=vn(rp*60.)*.5+vn(rp*170.)*.5; c*=mix(vec3(.94,.90,.90),vec3(1.05,1.03,1.02),vlk);
	if(rp.y>1.45){
		float lip=smoothstep(.033,.024,ax)*smoothstep(-.090,-.084,y)*(1.-smoothstep(-.064,-.058,y));
		float baard=(1.-smoothstep(-.060,-.036-.02*(1.-smoothstep(.02,.05,ax)),y))*smoothstep(-.150,-.110,y)*(1.-smoothstep(.055,.095,z))*(1.-lip);
		float kv=smoothstep(.50,.72,vn(rp*vec3(2600.,1700.,2600.)))*.8+.30; c=mix(c,stubkl,clamp(baard,0.,1.)*stub*kv);
		c=mix(c,c*vec3(1.10,.80,.78),(1.-smoothstep(0.,.022,length(vec2(rp.x,y+.040))))*.35+(1.-smoothstep(0.,.03,length(vec2(ax-.045,y+.045))))*.22);
		c=mix(c,c*vec3(1.12,.66,.62),blos*((1.-smoothstep(0.,.034,length(vec2(ax-.046,y+.036))))*.55+(1.-smoothstep(0.,.020,length(vec2(rp.x,y+.038))))*.45)*(.75+.5*vn(rp*90.)));
		c=mix(c,c*vec3(.72,.60,.68),(1.-smoothstep(.006,.022,length(vec2((ax-.034)*.75,y+.014))))*wallen);
	}
	if(mondy>.1&&uitdr.w>.01){ float ml=abs(rp.y-mondy-.0002); float binnen=max((1.-smoothstep(.0042,.0070,ml))*smoothstep(mondz+.0046,mondz+.0066,rp.z),smoothstep(-.0950,-.0925,rp.z)*(1.-smoothstep(.007,.012,ml)))*(1.-smoothstep(.019,.027,ax))*smoothstep(.02,.12,uitdr.w); float diepin=smoothstep(-.84,-.66,nrz)*smoothstep(mondz+.0070,mondz+.0100,rp.z)*(1.-smoothstep(.020,.028,ax))*(1.-smoothstep(.020,.030,ml))*smoothstep(.02,.12,uitdr.w); c=mix(c,c*vec3(.20,.10,.09),diepin); c=mix(c,vec3(.040,.007,.006),binnen); S*=1.-diepin*.5; S*=1.-binnen*.6; R=mix(R,.25,binnen); }
	c=pow(c,vec3(1.18))*vec3(.97,.94,.91)*lichter; c=mix(c,vec3(dot(c,vec3(.33)))*vec3(1.02,1.03,.96),bleek);
	if(stuw>.01&&rp.y>1.46){ float h=smoothstep(1.47,1.53,rp.y); float lp=smoothstep(.030,.022,ax)*smoothstep(-.090,-.084,y)*(1.-smoothstep(-.062,-.054,y)); vec3 dr=mix(c*vec3(.98,.60,.58),c*vec3(.62,.42,.56),smoothstep(.35,.95,stuw)); c=mix(c,dr,h*stuw*.85); c=mix(c,vec3(dot(c,vec3(.33)))*vec3(.62,.50,.80),lp*stuw*.8);
		float pt=step(.86,vn(rp*2100.))*(1.-smoothstep(.016,.034,length(vec2(ax-.032,y+.004)))); c=mix(c,vec3(.30,.02,.03),pt*smoothstep(.5,1.,stuw)*.7); }      // stuwing, blauwe lippen, puntbloedingen rond de ogen
	float bl,vlees; letsel(1.,c,R,S,bl,vlees); int k=rp.x<0.?0:1; vec4 b=breuk[k]; float sss=1.; float af; float x=armx(rp,af);
	if(b.w>0.&&af<.09){      // open breuk: opperhuid, lederhuid, geel onderhuids vet, spier in strengen, diep donker
		vec3 dd=vec3(k==0?-.70711:.70711,-.70711,0.), pl=vec3(k==0?.70711:-.70711,-.70711,0.); vec3 q=rp-b.xyz; float l=dot(q,dd), a=q.z, h=dot(q,pl); float voor=smoothstep(-.030,-.014,h);
		float ho=atan(a,l); float ov=length(vec2(l/.022,a/.0125))*(1.+(vn(vec3(ho*2.2,3.,7.))-.5)*.55+(vn(rp*420.)-.5)*.22); ov=mix(4.,ov,voor); float af2=length(vec2(l/.055,a/.036));
		float bk=(1.-smoothstep(.2,1.25,af2+(vn(rp*55.)-.5)*.6)); vec3 paars=c*vec3(.50,.26,.38); c=mix(c,mix(c*vec3(1.05,.60,.55),paars,vn(rp*38.)),bk*.75);      // bloeduitstorting onder de huid
		vec3 bleek_=c*1.05+vec3(.015,.008,.006); c=mix(c,bleek_,(1.-smoothstep(1.10,1.45,ov))*.6);      // huid strak en wit gespannen langs de rand
		float vet=vn(rp*vec3(560.))*.6+vn(rp*1150.)*.4; vec3 kvet=mix(vec3(.42,.20,.045),vec3(.62,.38,.11),smoothstep(.3,.7,vet)); float str=vn(vec3(dot(rp,dd)*70.,a*950.,h*950.)); vec3 kspier=mix(vec3(.16,.012,.012),vec3(.42,.055,.045),str);
		float derm=1.-smoothstep(1.00,1.08,ov), zvet=1.-smoothstep(.86,.95,ov+(vet-.5)*.12), zsp=1.-smoothstep(.62,.74,ov+(str-.5)*.10), diep=1.-smoothstep(.10,.55,ov);
		vec3 w=mix(vec3(.52,.24,.19),kvet,zvet); w=mix(w,vec3(.30,.02,.015),smoothstep(.45,.75,vn(rp*140.))*.7); w=mix(w,kspier,zsp); w=mix(w,vec3(.045,.004,.004),diep*.9); float m=derm*aan; c=mix(c,w,m); R=mix(R,mix(.34,.22,zsp),m); S=mix(S,.6,m); bl*=1.-m*.7; sss-=m*.7; c*=mix(1.,.55,m*(1.-smoothstep(.0,.10,1.-ov)));
		N=normalize(N+(TANGENT*(vet-.5)+BINORMAL*(str-.5))*.9*m);
	}
	{ float sk,su,sd,sw; snede(rp,sk,su,sd,sw); if(su<.03&&aan>.5){ c=mix(c,c*vec3(1.05,.62,.56),(1.-smoothstep(0.,.007,su))*.55); float m=1.-smoothstep(.96,1.04,sk); c=mix(c,wondlaag(sk,sd,rp,c),m); R=mix(R,.22,m); S=mix(S,.6,m); sss-=m*.7; N=normalize(N+(TANGENT*(vn(rp*600.)-.5)+BINORMAL*(vn(rp*480.+3.)-.5))*.9*m); } }
	if(vi.z>.5){ int f=int(vi.x+.5); vec4 vbb=vb[f]; vec3 xx=vx[f]; float du=vi.y-vbb.y; float n5=vn(rp*160.); 
		float bk=(1.-smoothstep(.15,1.05,abs(du)+(n5-.5)*.5))*xx.z; c=mix(c,c*mix(vec3(1.05,.62,.58),vec3(.46,.24,.40),vn(rp*75.)*.8+.2*step(.5,xx.z)),bk*.85); c=mix(c,c*1.10+vec3(.03,.022,.02),(1.-smoothstep(.0,.10,abs(du)))*xx.z*.5*(1.-xx.y));
		vec3 pr=rp-vj[f]; float pal=-dot(pr,vdor); float wn=smoothstep(.0015,.0045,pal); float e2=abs(du+(vn(rp*420.)-.5)*.16)/.17; float a2=(1.-smoothstep(.85,1.05,e2))*wn*xx.y*aan;      // huid aan de palmzijde opengescheurd: vet, peesschede, bot
		vec3 ww=mix(vec3(.50,.27,.08),vec3(.30,.03,.025),1.-smoothstep(.45,.75,e2)); ww=mix(ww,vec3(.72,.66,.55),(1.-smoothstep(.0,.0022,abs(rp.z-vj[f].z)))*(1.-smoothstep(.3,.6,e2))); c=mix(c,ww,a2); R=mix(R,.25,a2); S=mix(S,.6,a2); sss-=a2*.6; }
	float gi=(k==0?gips.x:gips.y)*step(af,.09)*smoothstep(.07,.09,x)*(1.-smoothstep(1.10,1.12,x)); c=mix(c,vec3(.74,.72,.67)*(.86+.18*vn(rp*vec3(60.,240.,60.))),gi); R=mix(R,.85,gi); sss*=1.-gi;
	if(rp.y>1.45){ float tz=(1.-smoothstep(.012,.045,ax))*smoothstep(-.075,-.02,y)*step(z,.03); R=mix(R,R*.72,tz*.8); S=mix(S,.52,tz*.6); float oor=smoothstep(.066,.076,ax)*smoothstep(-.07,-.03,y)*(1.-smoothstep(.02,.05,y)); BACKLIGHT=vec3(.55,.10,.05)*oor*max(0.,sss); c=mix(c,c*vec3(1.10,.86,.82),oor*.5); }
	EMISSION=vec3(.008,.0001,.0001)*bl*(1.-dicht*0.); ALBEDO=c; ROUGHNESS=clamp(R,.05,1.); SPECULAR=S; SSS_STRENGTH=.26*max(0.,sss)*(1.-bl); NORMAL=N;
}
