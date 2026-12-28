shader_type spatial;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// HD baksteen: diepe voeg, reliëf dat ook op afstand blijft, regen- en roetsporen, echte schaduw van dakrand en straat
instance uniform vec4 steen : instance_index(0) = vec4(.40,.22,.15,.3);
TEXK(tk); TEX(tn); TEX(to_); uniform float schoon = 0.0;
varying vec3 lp; varying vec3 ln; varying vec3 wp; varying flat vec4 st;
const vec2 M=vec2(2.20,2.16);
void vertex(){ lp=VERTEX; ln=NORMAL; st=steen; wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec3 a=abs(ln); vec3 U=a.x>.6?vec3(0,0,1):vec3(1,0,0); vec3 V=a.y>.6?vec3(0,0,1):vec3(0,1,0); vec2 u=vec2(dot(lp,U),dot(lp,V)); float af=length(VERTEX); vec2 t=vec2(u.x,-u.y)/M;
	mat3 mm=mat3(MODEL_MATRIX); vec3 vd=normalize(transpose(mm)*(wp-CAMERA_POSITION_WORLD)); float dz=max(.22,-dot(vd,ln));
	if(af<14.){ vec2 pu=vec2(dot(vd,U),-dot(vd,V))/dz/M; float h=textureLod(tk,t,1.).a; t+=pu*(1.-h)*.012*smoothstep(14.,6.,af); }      // voeg ligt 12 mm terug
	vec4 c=texture(tk,t); vec3 o=texture(to_,t).rgb; vec3 n=bc5(texture(tn,t).rg); float l=dot(c.rgb,vec3(.3,.55,.15)); float sm=smoothstep(.60,.72,c.a); vec2 up=vec2(t.x,-t.y)*M;
	vec2 q=vec2(up.x/.22,floor(up.y/.06)); q.x=floor(q.x+.5*mod(q.y,2.)); float r=h1(q+st.a*17.); float r2=h1(q+st.a*31.+5.); float vlak=smoothstep(70.,18.,af);
	float grijs=dot(st.rgb,vec3(.33)); vec3 sk=mix(st.rgb,vec3(grijs),.10); vec3 k=sk*(.42+3.0*l)*mix(1.,mix(.72,1.20,r),vlak); k=mix(k,k*vec3(.58,.57,.62),step(.90,r2)*vlak); k=mix(k,k*vec3(1.10,1.0,.88),step(r2,.14)*vlak);
	k=mix(vec3(.235,.225,.205)*(.45+1.7*l),k,sm);
	vec3 nw_=normalize(mm*ln); float open=hd_open(wp,nw_); float dg=hd_droog(wp,nw_);
	float vuil=fbm(vec2(u.x*.7,u.y*.35)+st.a*9.); k*=mix(.70,1.08,smoothstep(.28,.7,vuil)); float strp=smoothstep(.50,.74,vn(vec2(u.x*5.,u.y*.25+st.a*20.)))*smoothstep(.4,.7,vuil+.1); k*=1.-.22*strp*(1.-schoon);
	float voet=(1.-smoothstep(.05,.8,u.y+(vuil-.5)*.6))*step(-.5,u.y); k=mix(k,mix(k,vec3(.085,.100,.060),.50)*.66,voet*(1.-schoon)); float wit=smoothstep(.66,.82,fbm(u*1.6+st.a*40.))*.16; k=mix(k,vec3(.50,.48,.45),wit*(1.-voet));
	float nw=nl_nat*(1.-.9*dg)*(.34+.40*voet+.30*smoothstep(.45,.7,vuil)+.2*strp); k*=1.-.40*nw;
	k*=mix(.55,1.,sm*.6+.4*o.r);
	ALBEDO=k; ROUGHNESS=mix(mix(.78,.96,o.g),.46,nw*sm); SPECULAR=.35; AO=min(o.r,1.)*open; AO_LIGHT_AFFECT=.45*(1.-nl_avond*.7); EMISSION=hd_kaats(k,open); n.xy*=1.55;
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(normalize(ln*n.z+U*n.x+V*n.y),0.)).xyz);
}
