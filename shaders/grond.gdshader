shader_type spatial;
// Nat asfalt met plassen en regenkringen.
uniform float regen = 1.0;
varying vec3 wp;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*vn(p); p=p*2.03+7.1; a*=.5; } return s; }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
vec2 kring(vec2 p,float s,float o){
	vec2 q=p*s; vec2 i=floor(q); vec2 r=vec2(0);
	float t=TIME*1.5+o+h1(i+o)*9.; vec2 c=vec2(h1(i+floor(t)*.37+o),h1(i.yx+floor(t)*.71+o))*.5+.25;
	float a=fract(t); vec2 d=fract(q)-c; float l=length(d); float w=sin((l-a*.42)*75.)*smoothstep(.05,.0,abs(l-a*.42))*(1.-a);
	return d/max(l,.001)*w;
}
float hg(vec2 u){ return fbm(u*38.)*.010+vn(u*160.)*.0035; }
void fragment(){
	vec2 u=wp.xz; float laag=fbm(u*.42+vec2(3.7,1.2))+.10*smoothstep(1.,3.1,abs(u.x))+.04*fbm(u*3.);
	float plas=smoothstep(.44,.54,laag); float e=.004; float h=hg(u);
	vec3 n=normalize(vec3(-(hg(u+vec2(e,0))-h)/e*.22,1.,-(hg(u+vec2(0,e))-h)/e*.22));
	vec2 k=(kring(u,3.,0.)+kring(u+.37,4.3,2.)+kring(u+.71,5.7,5.))*.16*regen;
	vec3 pn=normalize(vec3(k.x,1.,k.y));
	n=normalize(mix(n,pn,plas));
	vec3 a=vec3(.045,.046,.052)*(.55+.9*fbm(u*7.))*(.8+.4*vn(u*120.));
	float scheur=smoothstep(.012,.0,abs(fbm(u*1.7+9.)-.47)); a*=1.-.6*scheur;
	ALBEDO=mix(a,a*.28,plas); ROUGHNESS=mix(.36,.035,plas); SPECULAR=mix(.5,.6,plas);
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
}
