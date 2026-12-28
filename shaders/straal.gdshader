shader_type spatial;
render_mode cull_disabled;
// Een doorlopende straal: een buis die langs de worp buigt, met klonten die meestromen.
uniform vec3 snel = vec3(0.,1.,0.); uniform float duur = .3; uniform float dik = .01; uniform float wijd = 1.; uniform float ruw = .3; uniform float los = 0.; uniform float freq = 30.;
uniform vec4 kleur : source_color; uniform vec4 kleur2 : source_color; uniform float glad = .15; uniform float kop = 0.; uniform float staart = 0.; uniform float loop = 0.;
varying float vu; varying vec3 vq;
float h1(vec3 p){ p=fract(p*vec3(.1031,.1130,.1370)); p+=dot(p,p.yzx+33.33); return fract((p.x+p.y)*p.z); }
float vn(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(mix(h1(i),h1(i+vec3(1,0,0)),f.x),mix(h1(i+vec3(0,1,0)),h1(i+vec3(1,1,0)),f.x),f.y),mix(mix(h1(i+vec3(0,0,1)),h1(i+vec3(1,0,1)),f.x),mix(h1(i+vec3(0,1,1)),h1(i+vec3(1,1,1)),f.x),f.y),f.z); }
vec3 stroom(vec2 c, float u){ return vec3(c*1.6, (u*length(snel)*duur - loop*length(snel))*freq + 400.); }
vec3 punt(float u, float a){
	float t=u*duur; vec3 m=snel*t-vec3(0.,4.9*t*t,0.); vec3 d=normalize(snel-vec3(0.,9.8*t,0.)); vec3 s=normalize(cross(d,vec3(.03,1.,.02))); vec3 o=cross(s,d); vec2 c=vec2(cos(a),sin(a));
	vec3 q=stroom(c,u); float n=vn(q)*.65+vn(q*2.3)*.35; float zw=vn(vec3(q.z*.22,1.,7.))-.5, zw2=vn(vec3(q.z*.22,9.,3.))-.5;
	float r=dik*mix(1.,wijd,u)*(1.+ruw*(n*2.-1.)*2.); return m+(s*c.x+o*c.y)*r+(s*zw+o*zw2)*dik*ruw*u*4.;
}
void vertex(){
	float u=VERTEX.y+.5; float a=atan(NORMAL.z,NORMAL.x); if(abs(NORMAL.y)>.5) a=atan(VERTEX.z,VERTEX.x);
	vec3 p=punt(u,a),pu=punt(u+.006,a)-p,pa=punt(u,a+.12)-p; vec3 n=normalize(cross(pu,pa)); vec3 as=normalize(snel-vec3(0.,9.8*u*duur,0.)); 
	vec3 uit=p-(snel*u*duur-vec3(0.,4.9*u*u*duur*duur,0.)); if(dot(n,uit)<0.) n=-n; VERTEX=p; NORMAL=n; vu=u; vq=stroom(vec2(cos(a),sin(a)),u);
}
void fragment(){
	if(vu>kop||vu<staart) discard;
	float g=vn(vq*vec3(1.3,1.3,.8)+9.); if(g<los*smoothstep(.25,1.,vu)) discard;
	float b=vn(vq*vec3(2.,2.,2.6)); ALBEDO=mix(kleur.rgb,kleur2.rgb,smoothstep(.45,.75,b));
	ALPHA=kleur.a; // vocht
	 ROUGHNESS=glad; SPECULAR=.5; if(dot(NORMAL,VIEW)<0.) NORMAL=-NORMAL;
}
