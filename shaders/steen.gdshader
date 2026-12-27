shader_type spatial;
// Bakstenen muur in wereldmaat, nat en vuil. Geen plaatjes nodig.
uniform vec3 kleur : source_color = vec3(.30,.16,.12);
uniform vec3 voeg : source_color = vec3(.17,.16,.15);
uniform float glad = 0.0; // 1 = beton/pleister
varying vec3 wp; varying vec3 wn;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*vn(p); p=p*2.03+7.1; a*=.5; } return s; }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); }
vec2 cel(vec2 u,out vec2 f){ vec2 b=vec2(.215,.072); vec2 q=u/b; q.x+=.5*mod(floor(q.y),2.); f=fract(q); return floor(q); }
float hoogte(vec2 u){
	if(glad>.5) return fbm(u*9.)*.012+fbm(u*40.)*.004;
	vec2 f; vec2 c=cel(u,f); vec2 d=min(f,1.-f)*vec2(.215,.072);
	float m=smoothstep(.002,.0085,min(d.x,d.y));
	return m*(.010+.004*h1(c))+fbm(u*55.)*.0035;
}
void fragment(){
	vec3 a=abs(wn); vec3 U=a.x>.5?vec3(0,0,1):vec3(1,0,0); vec3 V=a.y>.5?vec3(0,0,1):vec3(0,1,0);
	vec2 u=vec2(dot(wp,U),dot(wp,V)); float e=.0025; float h=hoogte(u);
	float ver=smoothstep(14.,4.,length(VERTEX));
	vec3 n=normalize(wn-(U*(hoogte(u+vec2(e,0))-h)+V*(hoogte(u+vec2(0,e))-h))/e*.55*ver);
	vec2 f; vec2 c=cel(u,f); vec2 d=min(f,1.-f)*vec2(.215,.072); float m=smoothstep(.002,.0085,min(d.x,d.y));
	float r=h1(c+3.); vec3 st=kleur*(.55+.75*r)*mix(vec3(1),vec3(1.25,.9,.75),step(.86,h1(c+9.)));
	vec3 k=glad>.5?kleur*(.7+.6*fbm(u*3.)):mix(voeg,st,m);
	float vuil=fbm(vec2(u.x*2.5,u.y*.5)); k*=mix(.35,1.05,smoothstep(.25,.7,vuil)); k*=mix(.45,1.,smoothstep(0.,1.1,wp.y+vuil*.6));
	float straal=smoothstep(.56,.75,fbm(vec2(u.x*7.,u.y*.35+3.)));
	ALBEDO=k*mix(1.,.55,straal); ROUGHNESS=mix(.82,.28,max(straal,.35*(1.-smoothstep(0.,.8,wp.y)))); SPECULAR=.5;
	AO=mix(.55,1.,smoothstep(0.,.5,wp.y));
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
}
