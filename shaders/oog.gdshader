shader_type spatial;
render_mode depth_prepass_alpha, diffuse_burley;
uniform sampler2D kleur : source_color, filter_linear_mipmap_anisotropic; uniform float oog_y=1.638; uniform float rood=0.;
instance uniform vec4 uitdr : instance_index(0) = vec4(0.);
instance uniform vec4 blik : instance_index(5) = vec4(0.);      // x = links/rechts, y = op/neer in radialen
instance uniform vec4 kopq : instance_index(6) = vec4(0.,0.,0.,1.);      // stand van het hoofd, om de oogbol om zijn eigen midden te draaien
uniform vec3 oogp = vec3(.0302,1.6377,-.0791);
varying vec3 rp;
vec3 qd(vec4 q,vec3 v){ return v+2.*cross(q.xyz,cross(q.xyz,v)+q.w*v); }
vec3 kijk(vec3 d,vec2 b){ float cy=cos(b.x),sy=sin(b.x),cp=cos(b.y),sp=sin(b.y); d=vec3(d.x,cp*d.y-sp*d.z,sp*d.y+cp*d.z); return vec3(cy*d.x+sy*d.z,d.y,-sy*d.x+cy*d.z); }
void vertex(){ rp=CUSTOM0.xyz; if(abs(blik.x)+abs(blik.y)>.002){ vec3 m=vec3(sign(rp.x)*oogp.x,oogp.yz+vec2(0.,.0035)); vec3 d=rp-m; VERTEX+=qd(kopq,kijk(d,blik.xy)-d); vec3 n=qd(vec4(-kopq.xyz,kopq.w),NORMAL); NORMAL=qd(kopq,kijk(n,blik.xy)); } float d=rp.x<0.?uitdr.x:uitdr.y; VERTEX-=NORMAL*.0032*smoothstep(.2,.9,d); }
void fragment(){ vec4 t=texture(kleur,UV); vec3 c=t.rgb; float w=smoothstep(.45,.75,min(c.r,min(c.g,c.b))); c=mix(c*.62,c*vec3(.50,.45,.42),w); c=mix(c,c*vec3(1.,.42,.38),w*rood); c*=mix(.22,1.,1.-smoothstep(-.003,.0075,rp.y-oog_y)); ALBEDO=c; ALPHA=t.a; ROUGHNESS=.05; SPECULAR=.55; }
