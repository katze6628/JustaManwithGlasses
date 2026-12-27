shader_type spatial;
// Casinotapijt: ruiten en ringen, versleten door honderdduizend verliezers.
varying vec3 wp;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 u=wp.xz*1.1; vec2 q=vec2(u.x+u.y,u.x-u.y); vec2 f=abs(fract(q)-.5); float r=max(f.x,f.y); float ring=smoothstep(.03,.0,abs(length(fract(q)-.5)-.24)); float lijn=smoothstep(.46,.49,r);
	vec3 c=mix(vec3(.17,.008,.018),vec3(.05,.004,.03),step(.5,h1(floor(q)))); c=mix(c,vec3(.45,.27,.05),max(ring,lijn)*.8);
	float d=length(VERTEX); float ruis=h1(floor(wp.xz*260.)); c*=mix(.72+.5*ruis,1.,smoothstep(2.,9.,d)); ALBEDO=c*mix(.6,1.,smoothstep(0.,2.6,abs(wp.x))); ROUGHNESS=.95; SPECULAR=.15;
}
