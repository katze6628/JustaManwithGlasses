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
	if(soort==0){ vec2 q=p/.30; vec2 f=abs(fract(q)-.5); float fw=max(fwidth(q.x),fwidth(q.y)); float voeg=smoothstep(.485-fw*.5,.497,max(f.x,f.y))*clamp(1.-fw*3.,0.,1.); vec2 i=floor(q); c=mix(a,b,mod(i.x+i.y,2.)); c*=.86+.22*h(i); c=mix(c,vec3(.16,.14,.12),voeg*.8); c*=.62+.55*vuil; float loop_=smoothstep(.45,.70,vn(p*.55+2.)); c=mix(c,c*vec3(.70,.62,.50),loop_*.6); float vet=smoothstep(.62,.80,vn(p*2.1+11.)*.6+vn(p*11.)*.4); c=mix(c,vec3(.07,.055,.035),vet*.5); r=mix(ruw,.80,max(voeg,max(vuil*.55,loop_*.6))); r=mix(r,.14,vet*.5); }
	else if(soort==1){ float strp=smoothstep(.55,.8,vn(vec2(p.x*7.,w.y*.7)))*smoothstep(1.2,3.2,w.y); if(w.y<1.25){ vec2 q=vec2(p.x/.15,p.y/.15); vec2 f=abs(fract(q)-.5); float fw=max(fwidth(q.x),fwidth(q.y)); float voeg=mix(smoothstep(.465-fw*.6,.49,max(f.x,f.y)),.10,clamp(fw*2.2,0.,1.)); c=mix(b*(.9+.15*h(floor(q))),vec3(.30,.27,.22)*(.6+.7*vuil),voeg); r=mix(.10+.35*smoothstep(.45,.75,vuil),.8,voeg); float bar=step(.93,h(floor(q)+9.))*smoothstep(.02,.0,abs(fract(q.x*.7+q.y*.4+vn(q*3.)*.5)-.5)-.004); c*=1.-.6*bar; c*=mix(.62,1.,smoothstep(.0,.35,w.y+vuil*.2)); } else { c=a*(.70+.42*vuil); r=.85; c=mix(c,c*vec3(.55,.42,.28),strp*.65+smoothstep(2.4,3.3,w.y)*.35); float vl=smoothstep(.62,.74,vn(p*.9+4.)*.7+vn(p*4.)*.3); c=mix(c,c*vec3(.60,.52,.40),vl*.7); float af_=smoothstep(.73,.755,vn(p*2.3+17.)*.75+vn(p*19.)*.25); c=mix(c,vec3(.42,.40,.36)*(.8+.3*vuil),af_); if(w.y<1.31){ c=vec3(.10,.055,.03); r=.4; } } }
	else if(soort==2){ vec2 q=floor(p/.045); float s=mod(q.x,2.)*.5+mod(q.y,2.)*.5; c=mix(a,b,s)*(.9+.15*vn(p*180.)); r=.8; }
	else if(soort==3){ vec2 q=mat2(vec2(.7071,.7071),vec2(-.7071,.7071))*p/.028; vec2 f=abs(fract(q)-.5); float m=smoothstep(.40,.45,max(f.x,f.y)); ALPHA=max(m,.0); ALPHA_SCISSOR_THRESHOLD=.35; c=a; METALLIC=.6; }
	else { c=a*(.82+.3*vuil); if(soort==5){ // systeemplafond: platen van zestig, bruine kringen van lekkage, en een plaat die scheef ligt
		vec2 q=p/.60; vec2 f=abs(fract(q)-.5); float rg=smoothstep(.470,.482,max(f.x,f.y)); vec2 id=floor(q); c=a*(.72+.26*h(id))*(.75+.35*vn(p*160.)); float gat=step(.62,h(floor(p*95.))); c*=1.-.30*gat; float k=vn(p*.8+3.)*.7+vn(p*3.)*.3; float kr_=smoothstep(.60,.66,k); c=mix(c,vec3(.34,.22,.10),kr_*.55*(1.-smoothstep(.66,.80,k)*.6)); c=mix(c,vec3(.42,.41,.38),rg); c*=mix(1.,.05,step(.985,h(id+3.))); r=.95; } }
	ALBEDO=c; ROUGHNESS=r;
}
