shader_type spatial;
render_mode cull_disabled, depth_draw_never;
#include "res://shaders/nl_tex.gdshaderinc"
#include "res://shaders/nl_deuk.gdshaderinc"
// Autoruit: getint, spiegelt meer onder een scherpe hoek, regendruppels. Met schade: sterren in de voorruit, zijruiten weg
uniform float model=0.; uniform int deel=0; uniform int weg=0; uniform vec4 ster[5]; uniform vec4 ruitweg=vec4(0.); uniform float dicht=0.; uniform vec4 bloed[4];
varying vec3 lp; varying vec3 ln; varying float kreuk_;
void vertex(){ lp=VERTEX; ln=NORMAL; vec3 nn=NORMAL; kreuk_=0.; if(deuk_n>0||klep>0.||rw>0.) kreuk_=deukn(VERTEX,nn,.12); NORMAL=nn; }
void fragment(){
	int rv=raam(lp,ln,model); int dl=rv==3||rv==0?0:deelvan(lp,ln,model); if(rv==4) dl=8; if(deel>0){ if(dl!=deel) discard; } else if(dl>0&&((weg>>dl)&1)==1) discard;
	if((rv==1&&ruitweg.x>.5)||(rv==2&&ruitweg.y>.5)||(rv==4&&ruitweg.z>.5)) discard;
	vec3 N=normalize(NORMAL); if(!FRONT_FACING) N=-N; float f=pow(1.-clamp(dot(N,VIEW),0.,1.),4.); float a=rv==0?.10:(rv==3?.20:.46); vec3 k=rv==0?vec3(.5):vec3(.010,.014,.013); float r=.03; float barst=0.;
	if(rv==3) for(int i=0;i<5;i++){ if(ster[i].w<=0.) continue; vec3 q=lp-ster[i].xyz; vec2 p=vec2(q.x,length(q.yz)*sign(q.y)); float d=length(p); float R=ster[i].w; if(d>R) continue; float an=atan(p.y,p.x); float n=vn(vec2(an*3.+float(i)*7.,d*9.)); float ta=an*3.5+n*.55; float st=smoothstep(.0045,.0012,abs(fract(ta)-.5)*d*.29)*step(vn(vec2(floor(ta)*3.7,float(i))),1.25-d/R*.9); float rr=d*13.+vn(vec2(floor(ta)*5.1,3.+float(i)))*1.6; float ri=smoothstep(.0040,.0012,abs(fract(rr)-.5)/13.)*step(d,R*.55)*step(.35,vn(vec2(floor(ta)*2.3,floor(rr)*4.1))); st=max(st,ri*.8); st=max(st,.55*smoothstep(.10,.02,d)*step(.45,vn(p*210.))); barst=max(barst,st*sqrt(1.-d/R)); barst=max(barst,smoothstep(.045,.015,d)); }
	float bl=0.; if(rv==3) for(int i=0;i<4;i++){ if(bloed[i].w<=0.) continue; vec3 q=lp-bloed[i].xyz; vec2 p=vec2(q.x,length(q.yz)*sign(q.y)); float R=bloed[i].w; float n=vn(p*38.+float(i)*9.)*.6+vn(p*95.)*.4; bl=max(bl,smoothstep(R*1.15,R*.35,length(p)+(n-.5)*R*1.5)); float dx=abs(fract(p.x/.042+vn(vec2(p.y*7.,float(i)))*.35)-.5)*.042; float lang=R*(1.2+2.8*h1(vec2(floor(p.x/.042),float(i)))); bl=max(bl,smoothstep(.0042,.0016,dx)*step(p.y,0.)*smoothstep(-lang,-lang*.75,p.y)*step(abs(p.x),R*.85)); float sp=step(.82,vn(p*150.+3.))*step(length(p),R*2.6)*step(.5,vn(p*21.)); bl=max(bl,sp*.8); }
	vec2 u=(rv==1||rv==2)?lp.zy:lp.xz+lp.xy*.5; vec2 g=u*62.; vec2 id=floor(g); float dr=nl_nat*step(.5,h1(id))*smoothstep(.34,.12,length(fract(g)-.5-(vec2(h1(id+3.),h1(id+7.))-.5)*.3))*smoothstep(7.,2.,length(VERTEX)); N=normalize(N+vec3((fract(g)-.5)*dr*1.1,0.));
	if(!FRONT_FACING){ a*=.45; f*=.35; dr*=.35; }
	k=mix(k,vec3(.62,.66,.66),barst); k=mix(k,vec3(.10,.006,.005),bl); r=mix(r,.7,barst); a=max(a,barst*.9); a=mix(a,.97,f); a=max(a,dicht); a=mix(a,.93,bl); r=mix(r,.18,bl); a+=dr*.12; ALBEDO=k; ROUGHNESS=r; METALLIC=0.; SPECULAR=.75; NORMAL=N; ALPHA=clamp(a,0.,1.);
}
