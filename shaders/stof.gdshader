shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://shaders/lijf.gdshaderinc"
uniform sampler2D reli : hint_normal, filter_linear_mipmap_anisotropic; uniform float relief = 0.0; uniform float ruw = .88; uniform vec3 tint = vec3(1.);
float vs(vec3 p){ return vn(p)*.6+vn(p*2.3+7.)*.4; }
float plooi(vec3 p){ // trekplooien bij oksel, taille, elleboog en knie
	float ax=abs(p.x); float oks=exp(-pow(length(vec2(ax-.17,p.y-1.33))/.10,2.)); float tail=exp(-pow((p.y-1.03)/.09,2.)); float knie=exp(-pow((p.y-.50)/.11,2.))+exp(-pow((p.y-.10)/.07,2.)); float kruis=exp(-pow(length(vec2(ax-.06,p.y-.88))/.10,2.));
	float a=vs(vec3(p.x*16.+p.y*26.*sign(p.x),p.y*30.-ax*22.,p.z*14.)); float b=vs(vec3(p.x*9.,p.y*46.+p.x*9.,p.z*10.+3.)); float c=vs(vec3(p.x*26.*sign(p.x),p.y*20.,p.z*26.)); return (a-.5)*(oks*1.1+kruis*.9+.18)+(b-.5)*(tail*1.0+knie*1.1+.22)+(c-.5)*.25; }
vec3 bol(vec3 P, vec3 n, float h){ vec3 dx=dFdx(P), dy=dFdy(P); vec3 r1=cross(dy,n), r2=cross(n,dx); float d=dot(dx,r1); vec3 g=sign(d)*(dFdx(h)*r1+dFdy(h)*r2); return normalize(abs(d)*n-g); }
void vertex(){ rp=CUSTOM0.xyz; float af; float x=armx(rp,af); float g=rp.x<0.?gips.x:gips.y; if(g>.5&&af<.10) VERTEX+=NORMAL*.006*smoothstep(.06,.10,x)*(1.-smoothstep(1.0,1.06,x)); }
void fragment(){
	float af; float x=armx(rp,af); float bl_=rp.x<0.?bloot.x:bloot.y;
	if(bl_>.5&&af<.11&&x<1.4){ float a=atan(rp.z,rp.y+rp.x*sign(rp.x)); float rafel=.13+(vn(vec3(a*3.,1.,2.))-.5)*.16+(vn(vec3(a*22.,4.,1.))-.5)*.07; if(x>rafel) discard; }
	float sk,su,sd,sw; snede(rp,sk,su,sd,sw); if(su<.0045+sw*.35+(vn(rp*vec3(700.,240.,700.))-.5)*.0045) discard;
	vec3 c=texture(kleur,UV).rgb*tint; float R=ruw; float S=.35; float bl,vlees; letsel(0.,c,R,S,bl,vlees);
	if(su<.05){ float b=(1.-smoothstep(.004,.010+.030*sd*vn(rp*55.),su))*aan; c=mix(c,c*vec3(.30,.035,.035)+vec3(.035,.001,.001),b*.9); R=mix(R,.4,b); c*=mix(.55,1.,smoothstep(.0045+sw*.35,.0085+sw*.35,su)); }
	float plo=plooi(rp); float dv=length(VERTEX); float dk=1.-smoothstep(5.,12.,dv); c*=mix(1.,.78+.44*smoothstep(-.35,.35,plo),dk); float draad=(vn(rp*vec3(1500.,1100.,1500.))-.5)*(1.-smoothstep(.8,2.2,dv)); c*=1.+draad*.35;
	if(relief>0.) { NORMAL_MAP=texture(reli,UV).rgb; NORMAL_MAP_DEPTH=relief; }
	float gg=(rp.x<0.?gips.x:gips.y)*step(af,.11)*smoothstep(.07,.09,x)*(1.-smoothstep(1.0,1.02,x)); c=mix(c,vec3(.74,.72,.67)*(.86+.18*vn(rp*vec3(60.,240.,60.))),gg);
	if(relief<=0.) NORMAL=bol(VERTEX,FRONT_FACING?NORMAL:-NORMAL,plo*.011*dk+draad*.0007); RIM=.30*smoothstep(.6,.9,ruw); RIM_TINT=.75; EMISSION=vec3(.008,.0001,.0001)*bl; ALBEDO=c; ROUGHNESS=clamp(R,.05,1.); SPECULAR=S;
}
