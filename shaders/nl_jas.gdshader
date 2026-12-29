shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://shaders/nl_tex.gdshaderinc"
// Winterjas en muts. jas.rgb = kleur, jas.a: 0 regenjas, 1 gewatteerd, 2 wol
instance uniform vec4 uitdr : instance_index(0) = vec4(0.); instance uniform vec4 jas : instance_index(1) = vec4(.1,.12,.15,0.);
uniform float muts = 0.; uniform vec4 vlek[8];
#include "res://shaders/nl_vlek.gdshaderinc"
varying vec3 rp; varying flat vec4 jk;
void vertex(){ rp=CUSTOM0.xyz; jk=jas; }
vec3 bobbel(vec3 P, vec3 n, float h){ vec3 dx=dFdx(P), dy=dFdy(P); vec3 r1=cross(dy,n), r2=cross(n,dx); float d=dot(dx,r1); vec3 g=sign(d)*(dFdx(h)*r1+dFdy(h)*r2); return normalize(abs(d)*n-g); }
void fragment(){
	vec3 k=jk.rgb; float h=0.; float r=.62; float af=length(VERTEX); float dichtbij=1.-smoothstep(6.,14.,af);
	if(muts>.5){ k=mix(k.bgr*.5+vec3(.03),k,.35); float a=atan(rp.x,rp.z+.01)*46.; h=(abs(sin(a))*.0022+abs(sin(rp.y*420.+step(0.,sin(a))*1.6))*.0006)*dichtbij; k*=.72+.4*abs(sin(a)); r=.95; }
	else {
		float kant=rp.x<0.?-1.:1.; vec2 d=vec2(kant*.7071,-.7071); float mouw=smoothstep(.0,.03,dot(vec2(rp.x-kant*.20,rp.y-1.40),d)*1.)*step(.175,abs(rp.x)); float na=dot(vec2(rp.x-kant*.20,rp.y-1.40),d)-.015; float t=na>0.&&abs(rp.x)>.175?dot(vec2(rp.x,rp.y),d):rp.y; float naad=smoothstep(.007,.0015,abs(na))*smoothstep(.170,.180,abs(rp.x));
		if(jk.a>.5&&jk.a<1.5){ float q=fract(t/.062); float b=pow(sin(3.14159*q),.45); h=b*.0085+(fbm(rp.xy*38.+rp.z*30.)-.5)*.0045*b; b*=1.-.8*naad; k*=(.70+.34*b)*(1.-.35*naad); r=.46; }
		else if(jk.a>1.5){ float w=vn(rp.xy*900.+rp.z*700.)*.6+vn(rp.xy*300.+rp.z*260.)*.4; h=w*.0011*dichtbij; k*=.78+.42*w; r=.95; }
		else { h=(fbm(rp.xy*vec2(9.,14.)+rp.z*11.)-.5)*.010; r=.44; }
		if(rp.z<0.&&mouw<.5){ float x=abs(rp.x); if(x<.0045){ k=mix(k,vec3(.10),.8)*(.6+.8*step(.5,fract(rp.y*190.))); r=.35; } h-=.0030*smoothstep(.028,.024,x)*smoothstep(.020,.024,x); k*=1.-.35*smoothstep(.027,.024,x)*smoothstep(.021,.024,x);
			float zak=abs((rp.y-1.00)-(x-.105)*1.1); if(abs(x-.105)<.055&&zak<.0045){ k*=.35; } }
		k*=1.-.45*smoothstep(.915,.895,rp.y);
	}
	vec3 up=(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz; float nat=nl_nat*smoothstep(-.1,.7,dot(NORMAL,up)); float wax=1.-step(.5,muts)-step(1.5,jk.a)*(1.-step(.5,muts));
	k*=mix(1.,mix(.62,.85,wax),nat); r=mix(r,mix(.7,.22,wax),nat); vec2 g=rp.xy*150.+rp.z*120.; vec2 id=floor(g); float dr=nat*wax*dichtbij*step(.6,h1(id))*smoothstep(.35,.1,length(fract(g)-.5)); h+=dr*.0009; r=mix(r,.08,dr);
	vec3 n=NORMAL; if(!FRONT_FACING) n=n; NORMAL=bobbel(VERTEX,n,h); ALBEDO=k; ROUGHNESS=r; SPECULAR=.4; letsel_stof(rp,ALBEDO,ROUGHNESS);
}
