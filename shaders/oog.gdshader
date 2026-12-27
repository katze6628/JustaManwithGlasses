shader_type spatial;
render_mode depth_prepass_alpha, diffuse_burley;
uniform sampler2D kleur : source_color, filter_linear_mipmap_anisotropic; uniform float oog_y=1.638; uniform float rood=0.;
instance uniform vec4 uitdr = vec4(0.);
varying vec3 rp;
void vertex(){ rp=CUSTOM0.xyz; float d=rp.x<0.?uitdr.x:uitdr.y; VERTEX-=NORMAL*.0032*smoothstep(.2,.9,d); }
void fragment(){ vec4 t=texture(kleur,UV); vec3 c=t.rgb; float w=smoothstep(.45,.75,min(c.r,min(c.g,c.b))); c=mix(c*.62,c*vec3(.50,.45,.42),w); c=mix(c,c*vec3(1.,.42,.38),w*rood); c*=mix(.22,1.,1.-smoothstep(-.003,.0075,rp.y-oog_y)); ALBEDO=c; ALPHA=t.a; ROUGHNESS=.05; SPECULAR=.55; }
