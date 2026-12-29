// Gedeeld door huid en kleding: wonden, bloed, gezichtsuitdrukking.
// CUSTOM0 = plek op het lichaam in rusthouding, zodat een wond blijft zitten waar hij hoort.
// CUSTOM1/2 = hoe het gezicht beweegt bij dichte ogen en bij pijn.
uniform sampler2D kleur : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 wond[16];   // plek + straal
uniform vec4 mate[16];   // blauw, snee, bloed, lengte van de straaltjes
uniform float aan = 1.0;
uniform float nat = 0.0; uniform float vies = 0.0;    // luier vol in het gezicht
instance uniform vec4 uitdr = vec4(0.);   // links dicht, rechts dicht, pijn, -
uniform vec3 elb[2]; uniform vec4 breuk[2]; uniform vec2 bloot = vec2(0.); uniform vec2 gips = vec2(0.);      // armen: 0 = links (-x), 1 = rechts
varying vec3 rp; varying float onder;
float armx(vec3 p, out float af){ int k=p.x<0.?0:1; vec3 d=vec3(k==0?-.70711:.70711,-.70711,0.); vec3 q=p-elb[k]; float x=dot(q,d); af=length(q-d*x); return x/.265; }
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float h3(vec3 p){ return h1(p.xy+p.z*7.31); }
float vn(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z); }
// snijwonden: lijnstukken op het lichaam. sna.w = halve breedte van de opening, snb.w = diepte (0..1)
uniform vec4 sna[8]; uniform vec4 snb[8];
void snede(vec3 p, out float k, out float uit, out float diep, out float nd){
	k=9.; uit=9.; diep=0.; nd=0.; if(aan<.5) return; float n=(vn(p*260.)-.5)*.0022+(vn(p*90.)-.5)*.0026;
	for(int i=0;i<8;i++){ if(sna[i].w<=.0002) continue; vec3 a=sna[i].xyz, ba=snb[i].xyz-a; float L=length(ba); if(distance(p,a+ba*.5)>L*.5+.16) continue;
		float t=clamp(dot(p-a,ba)/dot(ba,ba),0.,1.); vec3 q=p-a-ba*t; if(p.z<-.05&&abs(p.x)<.17) q.z=0.; float w=sna[i].w*pow(max(0.,1.-pow(abs(2.*t-1.),2.6)),.6); float d=length(q)+n*min(1.,sna[i].w*120.);
		if(d/max(w,.0005)<k){ k=max(0.,d)/max(w,.0005); diep=snb[i].w; nd=w; } uit=min(uit,d-w); }
}
vec3 wondlaag(float k, float diep, vec3 p, vec3 c){      // van buiten naar binnen: huidrand, geel vet, spier, diepte
	float vet=vn(p*620.)*.6+vn(p*1250.)*.4; vec3 kv=mix(vec3(.46,.23,.05),vec3(.68,.43,.13),smoothstep(.3,.7,vet)); float str=vn(p*vec3(140.,900.,140.)); vec3 ks=mix(vec3(.17,.012,.012),vec3(.44,.06,.05),str);
	vec3 w=mix(vec3(.42,.17,.14),kv,1.-smoothstep(.86,.95,k+(vet-.5)*.10)); w=mix(w,vec3(.30,.018,.015),smoothstep(.45,.8,vn(p*150.))*.75);
	float sp=mix(.18,.66,step(.45,diep)); w=mix(w,ks,1.-smoothstep(sp-.08,sp+.06,k+(str-.5)*.12)); w=mix(w,vec3(.040,.003,.003),(1.-smoothstep(.12,.50,k))*step(.8,diep)); return w*.72;
}
void letsel(float huid, inout vec3 c, inout float R, inout float S, out float bl, out float vlees){
	bl=0.; vlees=0.; float n1=vn(rp*70.), n2=vn(rp*190.), n3=vn(rp*28.);
	for(int i=0;i<16;i++){
		vec4 w=wond[i]; vec4 m=mate[i]; if(w.w<=0.) continue;
		vec3 q=rp-w.xyz; float d=length(q); float r=w.w; if(d>r*3.+m.w+.03) continue; float zd=float(i)*3.7+w.x*91.;
		if(huid>.5&&m.x>.01){
			float b=smoothstep(r*1.9,r*.15,d+(n3-.5)*r*1.1+(n1-.5)*r*.4)*min(m.x,1.);
			vec3 rood=c*vec3(1.02,.46,.42), paars=c*vec3(.34,.13,.24);
			c=mix(c,mix(rood,paars,smoothstep(.28,.85,m.x)*(.65+.6*n1)),clamp(b*1.10,0.,.90));
		}
		if(huid>.5&&m.y>.02){
			float an=h1(vec2(zd,2.))*2.2-1.1; float ca=cos(an),sa=sin(an); float l=q.x*ca+q.y*sa, k=-q.x*sa+q.y*ca+sin(l*140.+zd)*.0012+(n2-.5)*.004;
			float lang=r*(.35+.5*min(m.y,1.)); float br=.0011+.0026*min(m.y,1.4);
			float in_=(1.-smoothstep(lang*.75,lang,abs(l)))*step(d,r*1.8); float open=in_*(1.-smoothstep(br*.45,br,abs(k)*(1.+abs(l)/lang))); float rand=in_*(1.-smoothstep(br,br*3.2,abs(k)));
			c=mix(c,vec3(.34,.055,.045),rand*.75); vlees=max(vlees,open);
		}
		if(m.z>.01){
			float g=min(m.z,1.6); float gr=mix(1.,.42,huid); float plek=smoothstep(r*(.35+.75*g)*gr,r*(.18+.55*g)*gr*.8,d+(n1-.5)*r*1.1*gr+(n2-.5)*r*.8*gr); bl=max(bl,plek*min(1.,g*1.8)*(.55+.55*n1));
			float dy=-q.y; float kop=step(1.50,w.y); float rad=mix(.135,.078,kop); float zz=.012*kop; float da=atan(rp.x,-(rp.z+zz))-atan(w.x,-(w.z+zz)); float qx=abs(w.x)>.2?q.x:da*rad; float aw=abs(qx);
			if(m.w>.004&&dy>-.004&&dy<m.w&&(abs(w.x)>.2?abs(q.z)<.08:abs(da)<1.1)){
				for(int s=0;s<4;s++){
					float hs=h1(vec2(zd,float(s)+5.)); float x0=(hs-.5)*r*1.5; float wob=sin(rp.y*(48.+22.*hs)+zd+float(s)*2.)*.0035+(vn(vec3(rp.y*32.,zd,float(s)))-.5)*.010;
					float L=m.w*(.35+.65*h1(vec2(float(s),zd))); float b0=mix(.0042,.0085,1.-huid)*(.6+.6*hs)*(.6+.4*g);
					float a=smoothstep(b0,b0*.45,abs(qx-x0-wob*smoothstep(0.,.03,dy)))*(1.-smoothstep(L*.93,L+.0005,dy)); bl=max(bl,a*min(1.,g*2.)*step(aw,.11));
				}
			}
		}
	}
	bl*=aan; vlees*=aan;
	float stof=1.-huid; vec3 vers=mix(vec3(.40,.012,.010),vec3(.13,.0025,.0025),smoothstep(.25,.85,n1)*.9); vec3 inge=c*vec3(.42,.030,.030)+vec3(.075,.0015,.0015);
	c=mix(c,mix(vers,inge,stof*.75),clamp(bl*mix(.93,.86,stof),0.,1.)); R=mix(R,mix(.07,.36,stof),bl); S=mix(S,.65,bl*huid);
	c=mix(c,vec3(.10,.004,.004),vlees); R=mix(R,.08,vlees);
	if(vies>.01){ vec3 q=rp-vec3(.01,1.60,-.10); float d=length(q*vec3(1.,.62,.8)); float a=(1.-smoothstep(-.02,.02,d-.085*vies+(n3-.5)*.075+(n1-.5)*.03))*vies; a=max(a,vies*smoothstep(.62,.70,vn(rp*31.+9.))*(1.-smoothstep(.12,.42,d))); vec3 k=mix(vec3(.085,.040,.012),vec3(.20,.115,.032),n1); c=mix(c,k*(.7+.6*n2),a*.97); R=mix(R,.28,a); }
	if(nat>.01&&huid<.5&&rp.y<.93){ float z=length(vec2(abs(rp.x)-.045,(rp.y-.84)*.55)); float a=(1.-smoothstep(.055,.085,z+(n3-.5)*.05))*step(rp.z,.03); a=max(a,(1.-smoothstep(.030,.052,abs(abs(rp.x)-.080+(n1-.5)*.02)))*step(rp.z,.02)*smoothstep(.30,.42,rp.y)*step(rp.y,.84)); c*=1.-.55*a*nat; R=mix(R,.45,a*nat); }
	c=clamp(c,vec3(0.),vec3(1.)); if(any(isnan(c))) c=vec3(.1,.02,.02);
}
