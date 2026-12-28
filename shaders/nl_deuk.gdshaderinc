// Vervorming van een auto. rk = raster van 5x3x9 punten uit het zachte lichaam (grote kreukels), dp/dk = losse deukjes van een lichaam op de kap.
uniform vec4 dp[12]; uniform vec4 dk[12]; uniform int deuk_n = 0; uniform float klep = 0.0;
uniform vec3 rk[135]; uniform float rz[9]; uniform vec2 rl[9]; uniform float rw = 0.0;      // rw = halve breedte; 0 = geen raster

float dv(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); float r=0.; for(int k=0;k<8;k++){ vec3 o=vec3(float(k&1),float((k>>1)&1),float((k>>2)&1)); vec3 c=i+o; float h=fract(sin(dot(c,vec3(12.9898,78.233,37.719)))*43758.5453); vec3 w=mix(1.-f,f,o); r+=h*w.x*w.y*w.z; } return r; }
float raster(inout vec3 v,float plooi){
	float x=clamp(v.x/rw,-1.,1.); int ix=x<-.55?0:(x<0.?1:(x<.55?2:3)); float xa=ix==0?-1.:(ix==1?-.55:(ix==2?0.:.55)); float xb=ix==0?-.55:(ix==1?0.:(ix==2?.55:1.)); float fx=(x-xa)/(xb-xa);
	int k=0; for(int i=1;i<8;i++) if(v.z>rz[i]) k=i; float dz=rz[k+1]-rz[k]; float fz=clamp((v.z-rz[k])/dz,0.,1.); vec2 l=mix(rl[k],rl[k+1],fz); int iy=v.y<l.x?0:1; float fy=iy==0?clamp((v.y-.25)/(l.x-.25),0.,1.):clamp((v.y-l.x)/max(l.y-l.x,.01),0.,1.);
	int b=ix+5*(iy+3*k); vec3 a00=mix(rk[b],rk[b+1],fx),a10=mix(rk[b+5],rk[b+6],fx),a01=mix(rk[b+15],rk[b+16],fx),a11=mix(rk[b+20],rk[b+21],fx); vec3 za=mix(a00,a10,fy),zb=mix(a01,a11,fy); vec3 d=mix(za,zb,fz);
	vec3 xa_=mix(mix(rk[b],rk[b+5],fy),mix(rk[b+15],rk[b+20],fy),fz),xb_=mix(mix(rk[b+1],rk[b+6],fy),mix(rk[b+16],rk[b+21],fy),fz);
	float cz=clamp(length(vec3(0.,0.,dz)+zb-za)/dz,.15,1.6),cx=clamp(length(vec3((xb-xa)*rw,0.,0.)+xb_-xa_)/((xb-xa)*rw),.15,1.6); float kz=max(0.,1.-cz),kx=max(0.,1.-cx);
	float s=length(xb_-xa_)*.6+length(zb-za)*.6;
	vec3 q=v; v+=d;
	if(plooi>0.&&s>.01){      // plaatstaal kan niet krimpen: wat korter wordt, plooit naar buiten en binnen
		vec3 uit=normalize(vec3(q.x*.9,(q.y-.55)*1.1,.0001)+vec3(0.,0.,q.z<-1.?-.5:(q.z>1.?.5:0.))); float n1=dv(q*3.1+7.),n2=dv(q*8.3+2.);
		float gz=(q.z*(6.5+n1*2.)+n1*1.8+q.x*(n2-.5)*1.4); float gx=(q.x*(6.0+n2)+n2*1.6+q.y*1.3); float va=abs(fract(gz)*2.-1.)*2.-1.,vb=abs(fract(gx)*2.-1.)*2.-1.;
		float az=.060*sqrt(kz)*smoothstep(.015,.10,kz),ax=.055*sqrt(kx)*smoothstep(.02,.12,kx); vec3 r=vec3(dv(q*13.+5.)-.5,dv(q*13.+11.)-.5,dv(q*13.+23.)-.5);
		v+=plooi*(uit*(va*az+vb*ax*.8)+r*min(s,.35)*.045);
	}
	return s;
}
float deuk(inout vec3 v,float plooi){
	vec3 q=v; float s=0.;
	if(rw>0.) s+=raster(v,plooi);
	float t=0.; for(int i=0;i<deuk_n;i++){ vec3 a=q-dp[i].xyz; float d=length(a)/dp[i].w; if(d>=1.) continue; float w=1.-d*d; w*=w; float L=length(dk[i].xyz); v+=dk[i].xyz*w; t+=w*L; }
	if(t>.004) v+=vec3(dv(q*9.+3.)-.5,dv(q*9.+17.)-.5,dv(q*9.+31.)-.5)*min(t,.3)*.5;
	if(klep>0.&&q.z<-.62&&q.y>.60){ float u=clamp((-.62-q.z)/1.25,0.,1.); v.y+=klep*sin(u*3.14159)*smoothstep(.60,.80,q.y); }
	return s+t;
}
// zelfde, maar ook de normaal meebuigen
float deukn(inout vec3 v,inout vec3 n,float plooi){
	vec3 q=v; float s=deuk(v,plooi); if(s<.003) return s; vec3 a=normalize(abs(n.y)<.8?cross(n,vec3(0.,1.,0.)):cross(n,vec3(1.,0.,0.))); vec3 b=cross(n,a); vec3 va=q+a*.018,vb=q+b*.018; deuk(va,plooi); deuk(vb,plooi); vec3 m=cross(va-v,vb-v); float l=length(m); if(l>1e-7){ m/=l; n=dot(cross(a,b),n)<0.?-m:m; } return s;
}
// ---------------- maten per model: hatch, station, bus, suv, mini (zie nl_autodata.gd)
const vec4 M1[5]={vec4(2.04,.95,.27,-1.02),vec4(2.27,.94,.27,-1.08),vec4(2.45,1.10,.30,-1.66),vec4(2.21,1.07,.36,-1.02),vec4(1.78,.97,.27,-1.02)};      // halve lengte, gordellijn, dorpel, begin voorruit
const vec4 M2[5]={vec4(-.79,.235,1.10,1.40),vec4(-.82,.225,1.13,1.40),vec4(-1.42,-.42,.60,1.75),vec4(-.80,.225,1.14,1.54),vec4(-.78,.24,1.02,1.44)};      // deurnaden, bovenkant deur
const vec4 M3[5]={vec4(-1.27,1.29,.315,.55),vec4(-1.37,1.40,.32,.53),vec4(-1.50,1.48,.325,.66),vec4(-1.33,1.35,.35,.62),vec4(-1.16,1.18,.29,.60)};      // assen, wielstraal, bovenkant bumper
const vec4 M4[5]={vec4(.89,1.78,.70,.86),vec4(.905,1.87,.70,.86),vec4(.955,1.05,.80,1.02),vec4(.93,1.52,.76,.95),vec4(.82,1.38,.66,.80)};      // halve breedte, helling voorstijl, halve breedte klep, -
int mnr(float mo){ return clamp(int(mo+.5),0,4); }
// losse delen: 1 motorkap 2 voorbumper 3 achterbumper 4/5 voorportier L/R 6/7 achterportier L/R 8 achterklep. naad = afstand tot de naad in meters
float rechth(vec2 p,vec2 a,vec2 b,float r){ vec2 c=(a+b)*.5,h=(b-a)*.5-r,q=abs(p-c)-h; return length(max(q,0.))+min(max(q.x,q.y),0.)-r; }
int delen(vec3 p,vec3 n,float mo,out float naad){
	int i=mnr(mo); vec4 a=M1[i],b=M2[i],c=M3[i],d=M4[i]; float ax=abs(p.x),L=a.x; naad=1.; bool bus=i==2; int id=0;
	bool zij=abs(n.x)>.42&&ax>.40;
	// bumpers: lopen door om de hoek tot de wielkast
	float vb=max(p.y-c.w-.05*smoothstep(-L+.35,-L+.75,p.z),p.z-(c.x-c.z-.035)); if(p.z<0.){ naad=min(naad,abs(vb)); if(vb<0.) return 2; }
	float ab=max(p.y-c.w-.02,(c.y+c.z+.035)-p.z); if(p.z>0.){ naad=min(naad,abs(ab)); if(ab<0.) return 3; }
	if(zij){
		float up=max(p.y-a.y,0.); float zv=b.x+up*d.y; float r=c.z+.075;
		float dv=rechth(vec2(p.z,p.y),vec2(b.x,a.z),vec2(b.y,b.w+.3),.06); dv=max(dv,(zv-p.z)*.62); dv=max(dv,p.y-b.w); naad=min(naad,abs(dv)); if(dv<0.) return p.x<0.?4:5;
		float da=rechth(vec2(p.z,p.y),vec2(b.y+.006,a.z),vec2(b.z,b.w+.3),.06); if(!bus) da=max(da,r-length(vec2(p.z-c.y,p.y-c.z))); da=max(da,p.y-b.w); da=max(da,p.z-(b.z-max(p.y-a.y-.12,0.)*.35)); naad=min(naad,abs(da)); if(da<0.) return p.x<0.?6:7;
	}
	if(p.z<a.w+.10&&n.y>.12){ float k=max(ax-(.735-.12*smoothstep(a.w-.1,-L,p.z)),max(p.z-(a.w+.02),-L+.055-p.z)); naad=min(naad,abs(k)); if(k<0.) return 1; }
	if(p.z>L-.75&&!zij){ float k=max(ax-d.z,max(c.w+.045-p.y,p.y-b.w+.02)); if(bus) naad=min(naad,ax); naad=min(naad,abs(k)); if(k<0.) return 8; }
	return id;
}
int deelvan(vec3 p,vec3 n,float mo){ float q; return delen(p,n,mo,q); }
// welke ruit: 0 lampglas 1 links 2 rechts 3 voor 4 achter (alleen op glas gebruiken)
int raam(vec3 p,vec3 n,float mo){ int i=mnr(mo); if(p.y<M1[i].y-.03&&p.z<0.) return 0; if(abs(n.x)>.55) return p.x<0.?1:2; return p.z<0.?3:4; }
