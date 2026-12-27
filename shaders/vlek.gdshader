shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
// Bloedspatten op grond en muren; de regen spoelt ze langzaam uit.
varying vec4 cu;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
void vertex(){ cu=INSTANCE_CUSTOM; }
void fragment(){
	vec2 c=UV*2.-1.; float s=cu.x*50.; float an=atan(c.y,c.x); float r=length(c);
	float ster=.42+.30*vn(vec2(an*2.2+s,s))+.16*pow(vn(vec2(an*6.+s,s+3.)),3.)*2.;
	float a=1.-smoothstep(ster-.07,ster,r);
	for(int i=0;i<5;i++){ vec2 p=vec2(h1(vec2(s,float(i))),h1(vec2(float(i),s+1.)))*1.7-.85; a=max(a,(1.-smoothstep(.02+.03*h1(p),.03+.08*h1(p),length(c-p)))); }
	float oud=clamp((TIME-cu.y)/max(cu.z,1.),0.,1.);
	ALBEDO=mix(vec3(.26,.005,.005),vec3(.10,.004,.005),vn(c*4.+s)); ROUGHNESS=.09; EMISSION=vec3(.016,.0,.0); SPECULAR=.6; ALPHA=a*cu.w*(1.-.6*oud);
}
