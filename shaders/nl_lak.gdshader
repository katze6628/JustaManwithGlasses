shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
#include "res://shaders/nl_deuk.gdshaderinc"
// Autolak: basislaag met metaalvlokken onder blanke lak, naden tussen de panelen, vuil van de weg en regendruppels
instance uniform vec4 lak : instance_index(0) = vec4(.4,.4,.42,1.);      // a = model
uniform int deel=0; uniform int weg=0; uniform vec4 ruitweg=vec4(0.);
varying vec3 lp; varying vec3 ln; varying flat vec4 lk; varying float kreuk_; varying vec3 dn_;
void vertex(){ lp=VERTEX; ln=NORMAL; lk=lak; if(deuk_n>0||klep>0.||rw>0.) { vec3 nn=NORMAL; kreuk_=deukn(VERTEX,nn,1.); dn_=nn; NORMAL=nn; } else { kreuk_=0.; dn_=NORMAL; } }
void fragment(){
	float naad; int dl=delen(lp,ln,lk.a,naad); if(deel>0){ if(dl!=deel) discard; } else if(dl>0&&((weg>>dl)&1)==1) discard;
	int mi=mnr(lk.a); float L=M1[mi].x; float ver=length(VERTEX); float b=max(.0022,ver*.0007); float na=smoothstep(b*1.5,b*.4,naad)*smoothstep(60.,20.,ver); float zij=step(.6,abs(ln.x));
	// tankklep rechtsachter
	if(lp.x>0.&&zij>.5&&mi!=2){ float t=abs(rechth(vec2(lp.z,lp.y),vec2(M3[mi].y+.02,M1[mi].y-.225),vec2(M3[mi].y+.17,M1[mi].y-.085),.045)); na=max(na,smoothstep(b*1.4,b*.4,t)); }
	float lum=dot(lk.rgb,vec3(.3,.6,.1)); float met=step(.35,fract(lum*37.7+lk.r*11.3)); if(mi==2) met=0.;      // metallic of effen
	vec3 k=lk.rgb; float r=mix(.42,.34,met); float me=.55*met; float cc=1.; float vl=h1(floor(lp.xy*900.)+floor(lp.zz*900.)); k*=1.+met*(vl-.5)*.35*smoothstep(7.,1.5,ver); float fr=pow(1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.),2.); k=mix(k,k*mix(1.,.62,met),fr);
	k*=1.-.94*na; cc*=1.-na; me*=1.-na; r=mix(r,.9,na);
	float v1=fbm(lp.zy*3.+lp.x); float vuil=1.-smoothstep(.20,.62,lp.y+(v1-.5)*.45); vuil+=.16*smoothstep(.5,.85,fbm(lp.zy*vec2(2.,.6)+lp.x)); for(int i=0;i<2;i++){ float dw=(lp.z-M3[mi][i])-.42; vuil+=.35*smoothstep(.45,.0,abs(dw))*smoothstep(.85,.35,lp.y)*zij; } vuil=clamp(vuil,0.,1.)*(.55+.45*v1); k=mix(k,vec3(.16,.145,.125),vuil*.36); r=mix(r,.8,vuil*.5); cc*=1.-vuil*.6; me*=1.-vuil*.6;
	vec2 u=abs(ln.y)>.6?lp.xz:(zij>.5?lp.zy:lp.xy); vec2 g=u*70.; vec2 id=floor(g); float dr=nl_nat*step(.55,h1(id))*smoothstep(.34,.14,length(fract(g)-.5-(vec2(h1(id+3.),h1(id+7.))-.5)*.3))*smoothstep(8.,2.5,ver); vec2 dn=(fract(g)-.5)*dr*1.3; vec3 U=abs(ln.y)>.6?vec3(1,0,0):(zij>.5?vec3(0,0,1):vec3(1,0,0)); vec3 V=abs(ln.y)>.6?vec3(0,0,1):vec3(0,1,0);
	vec3 N=normalize(dn_+U*dn.x+V*dn.y); vec3 NV=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(N,0.)).xyz);
	ALBEDO=k; ROUGHNESS=r; METALLIC=me; SPECULAR=.5; CLEARCOAT=clamp(cc,0.,1.); CLEARCOAT_ROUGHNESS=mix(.03,.10,nl_nat*.5);
	if(kreuk_>.004){ vec3 fl=normalize(cross(dFdx(VERTEX),dFdy(VERTEX))); if(dot(fl,VIEW)<0.) fl=-fl; float m=smoothstep(.004,.06,kreuk_); NV=normalize(mix(NV,fl,m*.18)); float af=smoothstep(.10,.30,kreuk_)*step(.66,vn(lp.xy*26.+lp.z*21.)); ALBEDO=mix(ALBEDO,vec3(.12,.115,.11),af*.8); ROUGHNESS=mix(ROUGHNESS,.55,m*.6); CLEARCOAT*=1.-m*.7; }
	if(FRONT_FACING&&lp.y<M1[mi].y+.9&&abs(lp.x)<M4[mi].x+.02&&dot(ln,normalize(vec3(lp.x*1.2,lp.y-.62,lp.z*.28)))<-.12){ ALBEDO=lp.y>M1[mi].y?vec3(.23,.225,.215):vec3(.035); ROUGHNESS=.95; CLEARCOAT=0.; METALLIC=0.; NV=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(dn_,0.)).xyz); }      // binnenkant van de schil: hemelbekleding
	if(!FRONT_FACING){ NV=-NV; ALBEDO=lk.rgb*.22+vec3(.02); ROUGHNESS=.8; CLEARCOAT=0.; METALLIC=0.; } NORMAL=NV;
}
