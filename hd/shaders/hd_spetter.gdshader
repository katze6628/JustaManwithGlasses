shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
global uniform float nl_avond; uniform float schemer=0.; varying float t_; varying float z_;
float h1(float p){ return fract(sin(p*127.1)*43758.5); }
void vertex(){ t_=INSTANCE_CUSTOM.y; z_=INSTANCE_CUSTOM.x; vec3 p=MODEL_MATRIX[3].xyz; float s=length(MODEL_MATRIX[0].xyz); vec3 r=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z)); vec3 w=p+r*VERTEX.x*s*2.+vec3(0.,(VERTEX.y+.5)*s*1.5,0.); VERTEX=(VIEW_MATRIX*vec4(w,1.)).xyz; MODELVIEW_MATRIX=mat4(1.); }
void fragment(){ vec2 u=vec2(UV.x*2.-1.,1.-UV.y); float a=0.; for(int i=0;i<6;i++){ float f=float(i); float vx=(h1(f+z_*31.)-.5)*1.7; float vy=1.6+1.6*h1(f*3.+z_*17.); vec2 p=vec2(vx*t_,vy*t_-2.9*t_*t_); a+=smoothstep(.11,.03,length((u-p)*vec2(1.,.75))); } a+=.5*smoothstep(.10,.0,abs(u.y-.03))*smoothstep(.9,.2,abs(u.x)); ALBEDO=mix(vec3(.80,.83,.87),vec3(.22,.23,.26),schemer)*mix(1.,.12,nl_avond); ALPHA=clamp(a,0.,1.)*(1.-t_)*.42*smoothstep(14.,6.,length(VERTEX)); }
