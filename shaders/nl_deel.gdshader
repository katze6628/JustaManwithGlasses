shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/nl_tex.gdshaderinc"
#include "res://shaders/nl_deuk.gdshaderinc"
// Glas, lampen en onderkant van een auto met schade. soort 1 = glas: voorruit krijgt sterren, zijruiten springen in korrels
uniform vec3 kleur : source_color = vec3(.02); uniform float ruw=.5; uniform float metaal=0.; uniform vec3 gloed : source_color = vec3(0.); uniform float gloed_e=0.; uniform int soort=0;
uniform vec4 ster[5]; uniform vec4 ruitweg = vec4(0.);      // links, rechts, achter, -
uniform float model=0.; uniform int deel=0; uniform int weg=0;
varying vec3 lp; varying vec3 ln; varying float kreuk_; varying vec4 vk;
void vertex(){ lp=VERTEX; ln=NORMAL; vk=COLOR; vec3 nn=NORMAL; kreuk_=deukn(VERTEX,nn,soort==2?0.:(soort==1?.12:.4)); NORMAL=nn; }
void fragment(){
	if(soort!=2){ int dl=deelvan(lp,ln,model); if(deel>0){ if(dl!=deel) discard; } else if(dl>0&&((weg>>dl)&1)==1) discard; }
	else if(deel>0) discard;
	vec3 k=kleur; float r=ruw; float m=metaal; vec3 N=NORMAL; if(!FRONT_FACING) N=-N; float s=.6; float barst=0.; if(soort==2) k=vk.rgb;
	if(soort==1){ int rv=raam(lp,model);
		if(ruitweg.x+ruitweg.y+ruitweg.z>.5){ int ra=raam(lp,model); bool zij=abs(ln.x)>.55; if((ra==1||(ra==0&&zij&&lp.x<0.))&&ruitweg.x>.5) discard; if((ra==2||(ra==0&&zij&&lp.x>0.))&&ruitweg.y>.5) discard; if(ra==4&&ruitweg.z>.5) discard; }
		for(int i=0;i<5;i++){ if(ster[i].w<=0.||rv!=3) continue; vec3 q=lp-ster[i].xyz; vec2 p=vec2(q.x,length(q.yz)*sign(q.y)); float d=length(p); float R=ster[i].w; if(d>R) continue; float a=atan(p.y,p.x); float n=vn(vec2(a*3.+float(i)*7.,d*9.)); float ta=a*3.5+n*.55; float st=smoothstep(.0045,.0012,abs(fract(ta)-.5)*d*.29)*step(vn(vec2(floor(ta)*3.7,float(i))),1.25-d/R*.9); float rr=d*13.+vn(vec2(floor(ta)*5.1,3.+float(i)))*1.6; float ri=smoothstep(.0040,.0012,abs(fract(rr)-.5)/13.)*step(d,R*.55)*step(.35,vn(vec2(floor(ta)*2.3,floor(rr)*4.1))); st=max(st,ri*.8); ri=0.; st=max(st,.55*smoothstep(.10,.02,d)*step(.45,vn(p*210.))); float w=(1.-d/R); barst=max(barst,max(st,ri)*sqrt(w)); barst=max(barst,smoothstep(.045,.015,d)); }
		k=mix(k,vec3(.62,.66,.66),barst); r=mix(r,.7,barst); s=.85;
	}
	if(kreuk_>.01){ vec3 fl=normalize(cross(dFdx(VERTEX),dFdy(VERTEX))); if(dot(fl,VIEW)<0.) fl=-fl; N=normalize(mix(N,fl,smoothstep(.01,.08,kreuk_)*(soort==1?0.:.3))); }
	ALBEDO=k; ROUGHNESS=r; METALLIC=m; SPECULAR=s; NORMAL=N; EMISSION=gloed*gloed_e*(1.-smoothstep(.05,.12,kreuk_));
}
