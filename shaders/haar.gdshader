shader_type spatial;
render_mode cull_disabled, diffuse_burley, depth_prepass_alpha;
uniform sampler2D kleur : source_color, filter_linear_mipmap_anisotropic; uniform vec3 kl = vec3(.2,.13,.08); uniform float grens=.35; uniform float kap=0.;
instance uniform vec4 uitdr = vec4(0.);
varying vec3 rp;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float n2(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
void vertex(){ rp=CUSTOM0.xyz; float d=rp.x<0.?uitdr.x:uitdr.y; vec3 e=CUSTOM1.xyz*d+CUSTOM2.xyz*uitdr.z*(1.-.75*d); VERTEX+=TANGENT*e.x+BINORMAL*e.y+NORMAL*e.z; }
void fragment(){
	vec4 t=texture(kleur,UV); float l=dot(t.rgb,vec3(.3,.5,.2)); vec3 c=kl*(.35+l*2.1); float s=0.;
	if(kap>.5){ // plukken en losse haren, zodat het geen gladde kap is
		float a=atan(rp.x,rp.z+.012); float h=rp.y*9.; s=n2(vec2(a*34.+n2(vec2(a*7.,h))*3.,h))*.6+n2(vec2(a*150.+h*2.,h*1.6))*.4; c*=.48+s*1.05; NORMAL=normalize(NORMAL+(TANGENT*(s-.5))*.8);
	}
	ALBEDO=clamp(c,vec3(0.),vec3(1.)); ALPHA=smoothstep(.02,grens,t.a)*(kap>.5?1.:1.); ROUGHNESS=mix(.60,.78,kap*s); SPECULAR=mix(.35,.16,kap); BACKLIGHT=kl*.15; if(!FRONT_FACING) NORMAL=-NORMAL;
}
