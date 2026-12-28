shader_type spatial;
render_mode cull_disabled;
// Binnenboel van het restaurant en het erf van Ruby: tegels, lambrisering, tafelkleed, plafond, gaas.
uniform int soort = 0; uniform vec3 a : source_color = vec3(.8); uniform vec3 b : source_color = vec3(.05); uniform float ruw = .4;
varying vec3 w; varying vec3 wn;
float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); }
void fragment(){
	vec2 p=abs(wn.y)>.5?w.xz:(abs(wn.x)>.5?w.zy:w.xy); vec3 c=a; float r=ruw; float vuil=vn(p*1.3)*.5+vn(p*7.)*.3+vn(p*31.)*.2;
	if(soort==0){ vec2 q=p/.30; vec2 f=abs(fract(q)-.5); float fw=max(fwidth(q.x),fwidth(q.y)); float voeg=smoothstep(.485-fw*.5,.497,max(f.x,f.y))*clamp(1.-fw*3.,0.,1.); vec2 i=floor(q); c=mix(a,b,mod(i.x+i.y,2.)); c*=.86+.22*h(i); c=mix(c,vec3(.16,.14,.12),voeg*.8); c*=.72+.42*vuil; r=mix(ruw,.75,max(voeg,vuil*.5)); }
	else if(soort==1){ if(w.y<1.25){ vec2 q=vec2(p.x/.15,p.y/.15); vec2 f=abs(fract(q)-.5); float fw=max(fwidth(q.x),fwidth(q.y)); float voeg=mix(smoothstep(.465-fw*.6,.49,max(f.x,f.y)),.10,clamp(fw*2.2,0.,1.)); c=mix(b*(.9+.15*h(floor(q))),vec3(.5,.47,.42),voeg); r=mix(.12,.7,voeg); c*=mix(.62,1.,smoothstep(.0,.35,w.y+vuil*.2)); } else { c=a*(.86+.2*vuil); r=.85; if(w.y<1.31){ c=vec3(.10,.055,.03); r=.4; } } }
	else if(soort==2){ vec2 q=floor(p/.045); float s=mod(q.x,2.)*.5+mod(q.y,2.)*.5; c=mix(a,b,s)*(.9+.15*vn(p*180.)); r=.8; }
	else if(soort==3){ vec2 q=mat2(vec2(.7071,.7071),vec2(-.7071,.7071))*p/.028; vec2 f=abs(fract(q)-.5); float m=smoothstep(.40,.45,max(f.x,f.y)); ALPHA=max(m,.0); ALPHA_SCISSOR_THRESHOLD=.35; c=a; METALLIC=.6; }
	else { c=a*(.82+.3*vuil); }
	ALBEDO=c; ROUGHNESS=r;
}
