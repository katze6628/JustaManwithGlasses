shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// zwartbont of roodbont. COLOR: r hoofd, g staart, b roze huid, a donker (oog, neusgat, hoef)
instance uniform vec4 zaad=vec4(0.); uniform vec3 speler=vec3(0.); varying vec3 q; varying vec4 kl; varying float ver_;
void vertex(){
	q=VERTEX; kl=COLOR; vec3 v=VERTEX; float t=TIME*(.8+.4*zaad.x)+zaad.x*50.; float w=COLOR.r; vec3 nek=zaad.y<.5?vec3(0.,1.2,-.85):(zaad.y<1.5?vec3(0.,1.05,-.80):vec3(0.,.6,-.80));
	float ga=0.,kn=0.;
	if(zaad.y>.5&&zaad.y<1.5){ float st=smoothstep(-.2,.6,sin(t*.23)); ga=.16*sin(t*.31)*w; kn=(-.09+.05*sin(t*2.6)*st+.05*sin(t*.37))*w; }
	else { vec3 s=(inverse(MODEL_MATRIX)*vec4(speler,1.)).xyz-nek; float af=length(s.xz); float wil=smoothstep(30.,14.,af); float a=clamp(atan(-s.x,-s.z),-1.15,1.15); a*=smoothstep(3.0,2.3,abs(atan(-s.x,-s.z))); float r=mix(.35*sin(t*.21+zaad.x*9.),a,wil); ga=r*w; kn=(.03*sin(t*.5)+.015*sin(t*5.)*step(.2,sin(t*.17)))*w; }
	vec3 p=v-nek; float c=cos(ga),s_=sin(ga); p.xz=vec2(c*p.x+s_*p.z,-s_*p.x+c*p.z); vec3 n=NORMAL; n.xz=vec2(c*n.x+s_*n.z,-s_*n.x+c*n.z); c=cos(kn); s_=sin(kn); p.yz=vec2(c*p.y-s_*p.z,s_*p.y+c*p.z); v=p+nek;
	v.x+=COLOR.g*sin(t*1.9)*.16*(.5+.5*sin(t*.4))*clamp(1.35-v.y,0.,1.)*1.6; float adem=.006*sin(t*2.1)*(1.-w)*smoothstep(.7,1.,v.y)*smoothstep(.9,.3,abs(v.z)); v+=NORMAL*adem; NORMAL=normalize(n); VERTEX=v; ver_=length((MODELVIEW_MATRIX*vec4(v,1.)).xyz);
}
void fragment(){
	vec2 o=vec2(zaad.x*137.,zaad.x*61.); float zij=step(0.,q.x)*17.; vec2 u=vec2(q.z*1.15,q.y*1.05-abs(q.x)*.5)+o+zij; float vl=vn(u*1.35)*.75+vn(u*3.1+5.)*.25+.030*vn(u*22.);
	float buik=smoothstep(.78,.60,q.y)*(1.-smoothstep(1.5,2.5,zaad.y)); float zw=smoothstep(.455,.475,vl+.10*(zaad.x-.4)-buik*.35); float kop=kl.r; vec2 kp=q.xy; float bles=smoothstep(.050,.035,abs(q.x)+.02*vn(q.yz*14.))*step(.5,fract(zaad.x*7.)+.35); zw=mix(zw,1.-bles*.95,smoothstep(.55,.85,kop));
	vec3 wit=vec3(.66,.63,.56); vec3 don=fract(zaad.x*13.)<.22?vec3(.17,.052,.022):vec3(.014,.012,.011); float vuil=smoothstep(.75,.15,q.y+.25*vn(q.zy*4.+o))*.75; wit=mix(wit,vec3(.20,.145,.085),vuil); vec3 k=mix(wit,don,zw);
	float haar=vn(vec2(q.z*60.,q.y*260.)+o)*.6+vn(vec2(q.z*120.,q.y*420.))*.4; haar=mix(.5,haar,smoothstep(14.,3.,ver_)); k*=.78+.44*haar; k=mix(k,vec3(.50,.27,.22)*(.8+.4*vn(q.xz*20.)),kl.b*.85); k*=mix(.12,1.,smoothstep(.0,.6,kl.a)); 
	// geel oormerk, zoals elke koe
	ALBEDO=k; float oog=smoothstep(.2,.05,kl.a); ROUGHNESS=mix(mix(.72,.42,kl.b*.6),.08,oog); SPECULAR=mix(.32,.6,oog); RIM=.25*(1.-oog); RIM_TINT=.6; AO=mix(.45,1.,smoothstep(.2,.9,q.y+(zaad.y>1.5?.5:0.))); AO_LIGHT_AFFECT=.3;
}
