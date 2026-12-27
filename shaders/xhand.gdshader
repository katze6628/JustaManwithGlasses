shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// de botjes van de hand in het rontgenbeeld; breuk scherp op het breekpunt
uniform float raak = -1.0; uniform float gloed = 0.0;
uniform float vkant = 0.0; uniform vec3 vas; uniform vec3 vdor; uniform vec3 vm[4]; uniform vec3 vj[4]; uniform vec4 vb[4]; uniform vec3 vx[4];      // vb: knik, plek, zijwaarts, hele vinger omhoog. vx: verschuiving, open wond, blauw
vec3 om(vec3 p, vec3 as_, float a){ return p*cos(a)+cross(as_,p)*sin(a)+as_*dot(as_,p)*(1.-cos(a)); }
vec3 vinger(vec3 p, int i, float u, float scherp, bool richting){
	vec4 b=vb[i]; float w=smoothstep(b.y-scherp,b.y+scherp,u); vec3 q=richting?p:p-vj[i]; q=om(q,vas,-b.x*w); q=om(q,vdor,b.z*w); if(!richting) q+=vdor*vx[i].x*w+vj[i];
	float m=smoothstep(-.12,.16,u); if(!richting) q-=vm[i]; q=om(q,vas,-b.w*m); if(!richting) q+=vm[i]; return q; }
varying vec3 n_; varying float f_; varying float u_;
void vertex(){ f_=COLOR.r*8.-1.; u_=COLOR.g*4.; n_=NORMAL; if(f_>-.5){ int i=int(f_+.5); VERTEX=vinger(VERTEX,i,u_,.012,false); n_=vinger(NORMAL,i,u_,.012,true); } n_=normalize((MODELVIEW_MATRIX*vec4(n_,0.)).xyz); }
void fragment(){ vec3 N=normalize(n_); if(dot(N,VIEW)<0.) N=-N; float r=pow(1.-clamp(dot(N,VIEW),0.,1.),1.7); float li=clamp(dot(N,normalize(vec3(-.45,.65,.6))),0.,1.); vec3 c=mix(vec3(.012,.030,.055),vec3(.30,.44,.55),pow(li,1.5)*.85+.55*r); if(abs(f_-raak)<.3) c=mix(c,vec3(.95,.09,.04)*(.30+.7*li+.6*r),gloed); ALBEDO=c; }
