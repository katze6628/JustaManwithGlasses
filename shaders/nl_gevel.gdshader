shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Gevelsteen in waalformaat, halfsteensverband. steen.rgb = kleur van de partij, steen.a = zaad.
instance uniform vec4 steen : instance_index(0) = vec4(.40,.22,.15,.3);
TEXK(tk); TEX(tn); TEX(to_); uniform float schoon = 0.0;
varying vec3 lp; varying vec3 ln; varying flat vec4 st;
const vec2 M=vec2(2.20,2.16);
void vertex(){ lp=VERTEX; ln=NORMAL; st=steen; }
void fragment(){
	vec3 a=abs(ln); vec3 U=a.x>.6?vec3(0,0,1):vec3(1,0,0); vec3 V=a.y>.6?vec3(0,0,1):vec3(0,1,0); vec2 u=vec2(dot(lp,U),dot(lp,V)); vec2 t=vec2(u.x,-u.y)/M; 
	vec4 c=texture(tk,t); vec3 o=texture(to_,t).rgb; vec3 n=bc5(texture(tn,t).rg); float l=dot(c.rgb,vec3(.3,.55,.15)); float steenm=smoothstep(.62,.72,c.a);
	vec2 q=vec2(u.x/.22,floor(u.y/.06)); q.x=floor(q.x+.5*mod(q.y,2.)); float r=h1(q+st.a*17.); float r2=h1(q+st.a*31.+5.);
	vec3 k=st.rgb*(.55+3.1*l)*mix(.74,1.22,r); k=mix(k,k*vec3(.62,.60,.62),step(.88,r2)); k=mix(k,k*vec3(1.12,1.02,.86),step(r2,.12)); k=mix(vec3(.27,.26,.24)*(.6+1.5*l),k,steenm);
	float vuil=fbm(vec2(u.x*.7,u.y*.35)+st.a*9.); k*=mix(.74,1.06,smoothstep(.28,.7,vuil)); float voet=1.-smoothstep(.05,.75,u.y+(vuil-.5)*.5); voet*=step(-.5,u.y); k=mix(k,mix(k,vec3(.10,.115,.075),.45)*.72,voet*(1.-schoon));
	float wit=smoothstep(.66,.82,fbm(u*1.6+st.a*40.))*.22; k=mix(k,vec3(.55,.53,.50),wit*(1.-voet));
	float nw=nl_nat*(.30+.35*voet+.25*smoothstep(.45,.7,vuil)); k*=1.-.32*nw; ALBEDO=k; ROUGHNESS=mix(mix(.80,.95,o.g),.55,nw); SPECULAR=.35; AO=o.r; AO_LIGHT_AFFECT=.3; float vr=smoothstep(26.,9.,length(VERTEX)); n.xy*=1.1*vr;
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(normalize(ln*n.z+U*n.x+V*n.y),0.)).xyz);
}
