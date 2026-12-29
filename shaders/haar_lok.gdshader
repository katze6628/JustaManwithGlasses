shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// Echte haren: dezelfde kap in dunne laagjes naar buiten, en in elk laagje blijven alleen de haren over die zo lang zijn
uniform sampler2D kleur : source_color, filter_linear_mipmap_anisotropic; uniform vec3 kl = vec3(.2,.13,.08); uniform float laag = .5; uniform float lengte = .017; uniform float kap = 1.; uniform vec3 hart = vec3(0.,1.69,.005); uniform float krul = 0.; uniform float lang = 0.;
varying vec3 rp;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
void vertex(){
	rp=CUSTOM0.xyz; float af=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz); vec3 neer=normalize((inverse(MODEL_MATRIX)*vec4(0.,-1.,0.,0.)).xyz); vec3 d=normalize(rp-hart); float pluk=vn(d.xz*9.+d.y*6.);
	VERTEX+=NORMAL*laag*lengte*(.55+.8*pluk)+neer*laag*laag*lengte*.75; if(af>9.) VERTEX=vec3(0.); }
void fragment(){
	vec3 d=normalize(rp-hart); vec2 p=d.xz/(abs(d.x)+abs(d.y)+abs(d.z)); if(d.y<0.) p=(1.-abs(p.yx))*sign(p); float pl=vn(p*13.); p+=vec2(vn(p*11.+3.)-.5,vn(p*11.+9.)-.5)*laag*(.060+.10*krul); vec2 q=p*mix(150.,95.,krul); float ph=0.; if(lang>.5||krul<.5){ // haren lopen vanaf de kruin naar voren en omlaag, in plukken die over elkaar vallen
		vec3 e=normalize(d-vec3(0.,.80,.45)*.55); float ho=lang>.5?atan(d.x,d.z):atan(e.x,e.y*.35-e.z); float ra=lang>.5?rp.y*7.:acos(clamp(dot(d,normalize(vec3(0.,.86,.5))),-1.,1.))*3.2; float golf=(vn(vec2(ho*3.,ra*1.4))-.5)*.20+(vn(vec2(ho*9.+5.,ra*2.2+laag*1.5))-.5)*.10; ho+=golf*(.35+laag*.9); q=vec2(ho*mix(98.,84.,lang),ra*1.3+h1(vec2(floor(ho*98.),2.))*3.); ph=1.; } vec2 c=floor(q); float h=h1(c+3.); float r=ph>.5?abs(fract(q.x)-.5):length(fract(q)-.5+(vec2(h1(c+7.),h1(c+11.))-.5)*.35);
	if(h*.92+.10+.25*(pl-.5)<laag||r>mix(.62,.26,laag)) discard;
	if(kap<.5&&texture(kleur,UV).a<.55) discard;
	float t=h1(c+19.); vec3 k=kl*mix(.34,.72,laag)*(.74+.45*t)*(.82+.34*pl); ALBEDO=clamp(k,vec3(0.),vec3(1.)); ROUGHNESS=mix(.62,.40,laag); SPECULAR=.24+.16*laag; AO=mix(.48,1.,smoothstep(0.,.75,laag)); AO_LIGHT_AFFECT=.55; BACKLIGHT=k*.30*laag; vec3 n=NORMAL; if(!FRONT_FACING) n=-n; NORMAL=normalize(n+TANGENT*(t-.5)*1.1+BINORMAL*(h1(c+23.)-.5)*1.1); ANISOTROPY=.55;
}
