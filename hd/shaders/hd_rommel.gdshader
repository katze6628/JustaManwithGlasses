shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// soort: 0 blad, 1 papier, 2 blikje, 3 peuk
uniform int soort = 0; varying flat vec4 z; varying vec3 wq; varying vec3 lp;
void vertex(){ z=INSTANCE_CUSTOM; if(soort==0&&z.x+z.y+z.z<.001) z=vec4(h1(vec2(float(INSTANCE_ID),3.)),h1(vec2(float(INSTANCE_ID),7.)),h1(vec2(float(INSTANCE_ID),11.)),1.); lp=VERTEX; vec3 o=MODEL_MATRIX[3].xyz; if(soort<=1){ float w=smoothstep(.55,.95,sin(TIME*.33+o.x*.12)*.5+.5*vn(vec2(TIME*.6,o.z*.2)))*(1.-.85*nl_nat); VERTEX.y+=w*(.010+.012*sin(TIME*17.+z.x*40.))*step(z.y,.35)*(1.+lp.x*18.); } wq=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec3 k; float R=.7; vec3 bl=vec3(0.); vec2 u=UV; float me=0.;
	if(soort==0){
		vec2 p=vec2((u.x-.5)*2.,(u.y-.5)*2.05); float br; if(z.w<.5){ br=.78*(1.-p.y*p.y)*(1.-.30*p.y); br-=.05*sin(p.y*26.); } else { float a=atan(p.x,-p.y+.25); br=1.; float rr=length(p+vec2(0.,-.25)); br=(.52+.34*abs(cos(a*2.5))+.05*cos(a*19.))-rr; if(br<0.&&!(abs(p.x)<.045&&p.y>0.&&p.y<.98)) discard; br=1.; p.x*=.6; }
		if(br<abs(p.x)&&!(abs(p.x)<.05&&p.y>.6)) discard; float h=z.x; k=mix(vec3(.30,.225,.04),vec3(.36,.145,.022),smoothstep(.2,.5,h)); k=mix(k,vec3(.20,.085,.032),smoothstep(.5,.8,h)); k=mix(k,vec3(.105,.062,.035),smoothstep(.75,1.,h)); k*=.7+.6*vn(u*7.+z.y*30.); k*=1.-.35*smoothstep(.05,.0,abs(p.x)); k=mix(k,k*.35,step(.68,vn(u*11.+z.z*50.))); k*=mix(1.,.50,nl_nat); R=mix(.72,.28,nl_nat); bl=k*.35; }
	else if(soort==1){ float w=z.x; k=w<.45?vec3(.62,.60,.56):(w<.7?vec3(.55,.05,.04):(w<.85?vec3(.05,.16,.42):vec3(.62,.48,.08))); if(w<.45){ k*=1.-.45*step(.5,fract(u.y*13.))*step(h1(vec2(floor(u.y*13.),z.y)),.8)*step(.12,u.x)*step(u.x,.35+.5*h1(vec2(floor(u.y*13.),z.z))); if(z.y<.5&&(u.x<.2||u.x>.8)) discard; } else { k=mix(k,vec3(.68,.66,.62),step(abs(u.y-.5),.16)*step(abs(u.x-.5),.33)); R=.32; } k*=.62+.5*vn(u*5.+z.zw*9.); k=mix(k,vec3(.10,.09,.075),smoothstep(.5,.8,fbm(u*4.+z.xy*20.))*.7); k*=mix(1.,.7,nl_nat); }
	else if(soort==2){ float zz=lp.x; vec3 kk=z.x<.4?vec3(.42,.03,.03):(z.x<.7?vec3(.03,.18,.07):vec3(.05,.10,.30)); k=mix(kk,vec3(.62,.62,.60),step(abs(zz+.004+.006*sin(atan(lp.z,lp.y-.031)*3.)),.010)); me=step(.050,abs(zz)); k=mix(k,vec3(.60,.60,.58),me); R=.30; k*=.7+.4*vn(vec2(zz*60.,lp.y*80.)); me=max(me,.35); }
	else { k=lp.x>.004?vec3(.48,.27,.10):vec3(.62,.60,.56); k*=.6+.5*vn(lp.xz*900.+z.xy*9.); k=mix(k,vec3(.06),step(lp.x,-.0105)); }
	float o=hd_open(wq,vec3(0,1,0)); ALBEDO=k; ROUGHNESS=R; METALLIC=me; SPECULAR=.35; BACKLIGHT=bl; AO=o; AO_LIGHT_AFFECT=.4; EMISSION=hd_kaats(k,o); if(!FRONT_FACING) NORMAL=-NORMAL;
}
