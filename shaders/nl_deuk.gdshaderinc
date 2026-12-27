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
// welk los te trekken deel hoort bij dit punt: 1 motorkap 2 voorbumper 3 achterbumper 4/5 voorportier L/R 6/7 achterportier L/R 8 achterklep
int deelvan(vec3 p,vec3 n,float mo){
	float L=mo<.5?2.04:(mo<1.5?2.26:2.45); vec3 D=mo<.5?vec3(-.78,.20,1.02):(mo<1.5?vec3(-.80,.20,1.05):vec3(-1.42,-.44,.62)); float gl=mo<1.5?.93:1.12;
	if(p.z<-L+.40&&p.y<.60) return 2; if(p.z>L-.34&&p.y<.60) return 3;
	if(abs(p.x)>.55&&p.y>.345&&p.z>D.x&&p.z<D.z&&abs(n.x)>.35&&p.y<(mo<1.5?1.36:1.80)){ return (p.z<D.y?4:6)+(p.x<0.?0:1); }
	float kz=mo<1.5?-.96:-1.66; if(p.z<kz&&p.z>-L+.09&&n.y>.45&&abs(p.x)<.70-.05*p.z*-1.+.05) return 1;
	if(p.z>L-.62&&n.z>.15&&p.y>.60&&abs(p.x)<(mo<1.5?.66:.80)) return 8;
	return 0;
}

// welke ruit zit hier: 1 links 2 rechts 3 voor 4 achter (zelfde maten als de carrosserie zelf)
int raam(vec3 p,float mo){
	const vec2 A[8]={vec2(-.86,.965),vec2(-.16,1.385),vec2(.15,1.425),vec2(.62,1.43),vec2(1.10,1.375),vec2(1.32,1.30),vec2(1.50,1.03),vec2(1.42,.985)};
	const vec2 B[8]={vec2(-.90,.95),vec2(-.14,1.375),vec2(.15,1.415),vec2(.90,1.42),vec2(1.55,1.375),vec2(1.80,1.31),vec2(1.92,1.02),vec2(1.80,.975)};
	const vec2 C[8]={vec2(-1.56,1.13),vec2(-1.12,1.60),vec2(-.98,1.70),vec2(-.52,1.70),vec2(-.52,1.10),vec2(-.52,1.10),vec2(-.52,1.10),vec2(-.52,1.10)};
	float x=abs(p.x); if(x>.45){ bool in_=false; vec2 q=p.zy; for(int i=0;i<8;i++){ int j=(i+7)%8; vec2 a=mo<.5?A[i]:(mo<1.5?B[i]:C[i]),b=mo<.5?A[j]:(mo<1.5?B[j]:C[j]); if((a.y>q.y)!=(b.y>q.y)&&q.x<(b.x-a.x)*(q.y-a.y)/(b.y-a.y)+a.x) in_=!in_; }
		if(in_){ if(mo<1.5){ float s2=mo<.5?1.05:1.085; if(abs(p.z-.1925)<.0225||abs(p.z-s2)<.022) return 0; } return p.x<0.?1:2; } }
	float b=mo<.5?.94:(mo<1.5?.93:1.08); vec2 f=mo<.5?vec2(-1.02,-.20):(mo<1.5?vec2(-1.06,-.18):vec2(-1.78,-.96)); vec2 r=mo<.5?vec2(1.44,1.90):(mo<1.5?vec2(1.92,2.18):vec2(2.0,2.6)); vec2 ry=mo<.5?vec2(.98,1.36):(mo<1.5?vec2(.98,1.37):vec2(1.15,1.72)); float w=(mo<.5?.84:(mo<1.5?.86:.92))-clamp(p.y-b,0.,1.)*(mo<1.5?.34:.10);
	if(p.z>f.x&&p.z<f.y&&p.y>b+.03&&x<w-.085) return 3; if(p.z>r.x&&p.z<r.y&&p.y>ry.x&&p.y<ry.y&&x<w-.10) return 4; return 0;
}
