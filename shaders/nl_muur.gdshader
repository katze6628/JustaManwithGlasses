shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Gevels van de echte stad: een vlak per vak van 60 x 120 m. UV = meters langs de muur en boven de grond, COLOR = kleur van de partij + zaad, UV2.x = soort: 0 baksteen, 1 pleisterwerk, 2 staalplaat, 3 planken, 4 beton
TEXK(tk); TEX(tn); TEX(to_); TEXK(bk); TEX(bn);
varying flat vec4 st; varying flat float ty;
const vec2 M=vec2(2.20,2.16);
void vertex(){ st=COLOR; ty=floor(UV2.x+.5); }
void fragment(){
	vec2 u=UV; vec3 k; vec3 n=vec3(0.,0.,1.); float r=.85; float ao=1.; float sp=.35; float ver=length(VERTEX);
	float vuil=fbm(vec2(u.x*.7,u.y*.35)+st.a*9.); float voet=(1.-smoothstep(.05,.75,u.y+(vuil-.5)*.5))*step(-.9,u.y); float nw=nl_nat*(.30+.35*voet+.25*smoothstep(.45,.7,vuil));
	if(ty<.5){
		vec2 t=vec2(u.x,-u.y)/M; vec4 c=texture(tk,t); vec3 o=texture(to_,t).rgb; n=bc5(texture(tn,t).rg); float l=dot(c.rgb,vec3(.3,.55,.15)); float steenm=smoothstep(.62,.72,c.a);
		vec2 q=vec2(u.x/.22,floor(u.y/.06)); q.x=floor(q.x+.5*mod(q.y,2.)); float a=h1(q+st.a*17.); float b=h1(q+st.a*31.+5.); float dk=smoothstep(60.,20.,ver);
		k=st.rgb*(.55+3.1*l)*mix(1.,mix(.74,1.22,a),dk); k=mix(k,k*vec3(.62,.60,.62),step(.88,b)*dk); k=mix(k,k*vec3(1.12,1.02,.86),step(b,.12)*dk); k=mix(vec3(.27,.26,.24)*(.6+1.5*l),k,steenm);
		float wit=smoothstep(.66,.82,fbm(u*1.6+st.a*40.))*.22; k*=mix(.74,1.06,smoothstep(.28,.7,vuil)); k=mix(k,vec3(.55,.53,.50),wit*(1.-voet)); r=mix(.80,.95,o.g); ao=o.r; n.xy*=1.1;
	} else if(ty<1.5){
		vec4 b=texture(bk,u/1.7); n=bc5(texture(bn,u/1.7).rg); n.xy*=.35; k=st.rgb*(.86+.30*dot(b.rgb,vec3(.33)))*mix(.82,1.04,smoothstep(.25,.7,vuil)); float streep=smoothstep(.55,.78,fbm(vec2(u.x*9.,u.y*.6+st.a*7.))); k=mix(k,k*vec3(.70,.70,.62),streep*.5); r=.88;
		float barst=smoothstep(.006,.0,abs(fbm(u*.8+st.a*31.)-.5))*smoothstep(.5,.7,vn(u*.4+st.a*3.)); k*=1.-.35*barst;
	} else if(ty<2.5){
		float s=u.x/.20*6.2832; float w=sin(s); n.x=-cos(s)*.55*smoothstep(70.,25.,ver); k=st.rgb*(.88+.12*mix(w,0.,smoothstep(30.,80.,ver))); float naad=1.-.35*smoothstep(.02,.0,abs(fract(u.y/3.0)-.5)*3.0-1.48); k*=naad*mix(.86,1.03,vuil); r=.42; sp=.5;
	} else if(ty<3.5){
		float p=u.y/.17; float id=floor(p); float f=min(fract(p),1.-fract(p))*.17; k=st.rgb*(.78+.44*h1(vec2(id,st.a*7.)))*mix(.30,1.,smoothstep(.002,.008,f)); float nf=vn(vec2(u.y*46.,(u.x+h1(vec2(id,3.))*5.)*1.6)); k*=.72+.5*nf; n.y=(fract(p)-.5)*.35; r=.88;
	} else { vec4 b=texture(bk,u/2.); n=bc5(texture(bn,u/2.).rg); n.xy*=.6; k=st.rgb*(.55+1.3*dot(b.rgb,vec3(.33)))*mix(.75,1.05,vuil); r=.9; }
	k=mix(k,mix(k,vec3(.10,.115,.075),.45)*.72,voet); k*=1.-.32*nw; ALBEDO=k; ROUGHNESS=mix(r,min(r,.55),nw); SPECULAR=sp; AO=ao; AO_LIGHT_AFFECT=.3; n.xy*=smoothstep(26.,9.,ver);
	NORMAL=normalize(NORMAL*n.z+TANGENT*n.x+normalize((VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz)*n.y);
}
