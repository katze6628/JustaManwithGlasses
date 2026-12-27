shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Schilderwerk, kunststof, trespa, zink en beton: effen materialen met slijtage, aanslag en regenstrepen.
instance uniform vec4 verf_i : instance_index(1) = vec4(1.);
uniform vec3 kleur : source_color = vec3(.8); uniform float ruw = .4; uniform float metaal = 0.0; uniform float vuil_ = .5; uniform float korrel = 0.0; uniform float inst = 0.0; uniform float golf = 0.0; uniform float hout = 0.0; uniform float plank = 0.0;
TEXK(bk); TEX(bn);
varying vec3 lp; varying vec3 ln; varying flat vec4 vi;
void vertex(){ lp=VERTEX; ln=NORMAL; vi=verf_i; }
void fragment(){
	vec3 a=abs(ln); vec3 U=a.x>.6?vec3(0,0,1):vec3(1,0,0); vec3 V=a.y>.6?vec3(0,0,1):vec3(0,1,0); vec2 u=vec2(dot(lp,U),dot(lp,V)); vec2 w=u+NODE_POSITION_WORLD.xz*.37; vec3 k=mix(kleur,vi.rgb,inst); vec3 n=vec3(0,0,1); float r=ruw;
	float v=fbm(vec2(w.x*3.,w.y*.6)); float streep=smoothstep(.52,.75,fbm(vec2(w.x*12.,w.y*.7+4.))); 
	if(korrel>0.){ vec3 b=texture(bk,w/.9).rgb; float l=dot(b,vec3(.33)); k*=mix(1.,.45+1.6*l,korrel); vec3 bn_=bc5(texture(bn,w/.9).rg); n.xy+=bn_.xy*korrel*.6; }
	if(hout>0.){ float x=u.x; if(plank>0.){ float p=u.x/plank; float id=floor(p); x+=h1(vec2(id,3.))*5.; float f=min(fract(p),1.-fract(p))*plank; k*=mix(.25,1.,smoothstep(.002,.006,f))*(.78+.44*h1(vec2(id,7.))); } float nf=vn(vec2(x*46.,u.y*1.6+vn(vec2(x*7.,u.y*.7))*5.)); k*=mix(1.,.70+.55*nf,hout); n.x+=(nf-.5)*.35*hout; float kn=smoothstep(.10,.03,length(fract(vec2(x*2.3,u.y*.7))-.5)); k*=1.-.45*kn*hout; }
	if(golf>0.){ float s=sin(u.x/golf*6.2832); n.x-=cos(u.x/golf*6.2832)*.75; k*=.86+.14*s; }
	k*=mix(1.,mix(.72,1.05,smoothstep(.25,.65,v)),vuil_); k=mix(k,k*vec3(.60,.62,.52),streep*vuil_*.7); float groen=(1.-smoothstep(.0,.5,lp.y))*smoothstep(.45,.7,fbm(w*4.)); k=mix(k,vec3(.10,.13,.06),groen*vuil_*.45);
	float dr=nl_nat*step(.55,vn(floor(w*90.)*1.7))*smoothstep(.42,.12,length(fract(w*90.)-.5))*smoothstep(7.,2.5,length(VERTEX))*(1.-korrel); n.xy+=(fract(w*90.)-.5)*dr*1.4; r=mix(r,.12,dr*.8); r=mix(r,r*.6,nl_nat*(.4+.6*a.y)); k*=1.-.16*nl_nat*(korrel+hout)*.8;
	ALBEDO=k; ROUGHNESS=clamp(r+.12*(v-.5),.05,1.); METALLIC=metaal; SPECULAR=.45; NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(normalize(ln*n.z+U*n.x+V*n.y),0.)).xyz);
}
