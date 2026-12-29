shader_type sky;
#include "res://shaders/nl_tex.gdshaderinc"
// Lucht met een echte zon: strooilicht, wolken die licht vangen aan de zonkant, schemer, sterren. Snachts de gescande wolken met de gloed van de kassen.
uniform sampler2D foto : filter_linear, repeat_enable; uniform float schemer = 0.0; uniform vec3 zon_r = vec3(.4,.6,-.3); uniform float wolk = .9; uniform float vrij = 0.; uniform float nacht = 0.; uniform float schuif = 0.; uniform int fijnheid = 4;
const vec3 RAY=vec3(.050,.112,.255);
vec3 zonlicht(float h){ return exp(-RAY*.72/(max(h,-.02)+.045)); }
float hg(float mu,float g){ return (1.-g*g)/pow(1.+g*g-2.*g*mu,1.5)*.0796; }
float fb(vec2 p,int n){ float a=.5,s=0.; for(int i=0;i<n;i++){ s+=a*vn(p); p=mat2(vec2(1.62,1.22),vec2(-1.22,1.62))*p+7.1; a*=.5; } return s; }
float dichtheid(vec2 p,int n){ float q=fb(p*.42+3.,3); float a=fb(p*vec2(.95,1.15)+q*1.5,n); float veld=vn(p*.23+11.)*.30; float d=a*.78+q*.25+veld-.15; float dr=mix(.74,.20,wolk); return smoothstep(dr,dr+.34,d); }
void sky(){
	vec3 R=EYEDIR; float y=R.y; vec3 S=normalize(zon_r); float mu=dot(R,S); float yy=max(y,0.); float dagl=smoothstep(-.20,.10,S.y);
	// heldere lucht
	float weg=1./(yy+.075); vec3 sl=zonlicht(S.y+yy*.22); vec3 uit=1.-exp(-RAY*weg*.62); vec3 k=uit*sl*(.62+.38*mu*mu)*2.35; k+=vec3(.05,.075,.13)*uit*2.2*smoothstep(-.25,.15,S.y); k+=(1.-exp(-.034*weg))*zonlicht(S.y+.02)*(hg(mu,.74)*3.4+.34); k*=dagl; float rood=smoothstep(-.20,-.03,S.y)*(1.-smoothstep(.02,.16,S.y)); float az_=max(0.,dot(normalize(R.xz+1e-4),normalize(S.xz+1e-4))); k*=1.+1.1*rood; k+=(vec3(1.,.40,.13)*exp(-yy*6.5)*(.10+.62*az_*az_*az_)+vec3(.62,.24,.30)*exp(-pow((yy-.22)/.16,2.))*(.10+.16*az_))*rood; float gr=dot(k,vec3(.3,.5,.2)); k=mix(k,vec3(gr),.12);
	// grijze dag: laaghangende bewolking
	vec2 p=R.xz/(yy+.12); vec2 w=vec2(schuif*.9,schuif*.35); float q=fbm(p*.55+w*.5+3.); float a=fbm(p*vec2(.8,1.3)+q*1.6+w); float b=fbm(p*2.6+a*1.5+w*1.5); float d=smoothstep(.30,.72,a*.72+b*.28);
	vec3 gc=mix(vec3(.40,.425,.465),vec3(.86,.875,.89),d)*mix(.80,1.18,smoothstep(0.,.9,yy)); gc=mix(gc,vec3(.86,.87,.86),exp(-yy*7.)*.75); gc+=vec3(.10,.085,.05)*exp(-pow(length(R-normalize(vec3(S.x,max(S.y,.25),S.z))),2.)*5.);
	vec3 sch=mix(vec3(.10,.125,.18),vec3(.30,.31,.36),d)*mix(vec3(1.),vec3(1.75,1.10,.75),exp(-yy*4.)*smoothstep(-.2,1.,mu)); gc=mix(gc,sch,schemer);
	vec3 c=k; float hel=1.-smoothstep(.78,.98,wolk);
	if(hel>0.&&y>0.){
		int fn=AT_CUBEMAP_PASS?min(2,fijnheid):fijnheid; vec2 cp=R.xz/(yy+.085)*.95+w*1.3; float dd=dichtheid(cp,fn+1); 
		if(dd>.003){
			vec2 naar=S.xz/max(length(S.xz),.05)*mix(.10,.32,1.-clamp(S.y*1.5,0.,1.)); float dik=0.; for(int i=1;i<=3;i++) dik+=dichtheid(cp+naar*float(i)*(1.+float(i)*.35),fn)*.5; 
			float door=exp(-dik*1.55-dd*.55); vec3 zl=zonlicht(S.y+.05)*smoothstep(-.10,.05,S.y); vec3 onder=vec3(.95,.36,.24)*rood*(.10+.45*az_)+mix(vec3(.30,.36,.47),vec3(.44,.47,.52),wolk)*dagl*mix(1.,.62,schemer); vec3 wk=onder*(1.05-.38*dd)+zl*door*(.95+hg(mu,.62)*3.2*(1.-dd*.55));
			wk=mix(wk,k*.9+.05*dagl,1.-exp(-weg*.075)); float al=1.-exp(-dd*4.2); c=mix(k,wk,al*smoothstep(.0,.05,y)); 
			mu=mix(mu,-1.,al*al); } }
	c=mix(gc,c,hel);
	float sch2=hel*smoothstep(-.03,.0,S.y); if(y>-.01&&!AT_CUBEMAP_PASS) c+=zonlicht(S.y)*(smoothstep(.99988,.99996,mu)*20.+pow(max(mu,0.),900.)*1.5)*sch2;      // de zon zelf, niet in de spiegelkaart: die telt al mee als lamp
	else if(y>0.) c+=zonlicht(S.y)*pow(max(mu,0.),60.)*.5*sch2;
	// nacht
	float el=asin(clamp(yy,0.,1.))/1.5708; float az=atan(R.z,R.x)/6.28318; vec3 n=texture(foto,vec2(az+.6+schuif*.004,clamp(1.-el,.004,.996))).rgb*.010*(.35+.65*wolk); n+=vec3(.105,.060,.030)*exp(-yy*5.)*(.35+.65*d*wolk)*(.6+.8*smoothstep(.0,1.,R.x)); n+=vec3(.006,.010,.020)*(1.-wolk);
	if(!AT_CUBEMAP_PASS&&y>.02){ vec3 sg=R*210.; vec3 si=floor(sg); float sh=fract(sin(dot(si,vec3(127.1,311.7,74.7)))*43758.5); float ster=step(.9965,sh)*smoothstep(.55,.0,length(fract(sg)-.5))*(.6+.4*sin(TIME*3.+sh*900.)); n+=vec3(.8,.88,1.)*ster*.55*(1.-smoothstep(.2,.7,wolk))*smoothstep(.02,.35,y); }
	c=mix(c,n,nacht);
	if(y<=0.){ vec3 horiz=c; vec3 grond=mix(mix(vec3(.62,.64,.64),vec3(.16,.16,.18),schemer),vec3(.030,.022,.018),nacht); grond=mix(grond,(zonlicht(S.y)*max(S.y,0.)*1.5+vec3(.26,.32,.42)*dagl)*vec3(1.05,1.,.92)*(1.-nacht)+vec3(.03,.022,.018)*nacht,hel); c=mix(horiz,grond*.20,smoothstep(.0,-.10,y)); }      // de grond kaatst veel minder licht terug dan de lucht geeft
	COLOR=c;
}
