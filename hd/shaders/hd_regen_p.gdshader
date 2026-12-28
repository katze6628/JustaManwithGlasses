shader_type particles;
// Druppels vallen tot op het eerste dak, de luifel of de straat; spetter=1 zijn de opspattende druppels
#include "res://hd/shaders/hd_lib_p.gdshaderinc"
uniform int spetter=0; uniform float grond=0.; uniform vec3 wind=vec3(1.1,-8.2,.5);
void start(){ uint z=NUMBER*4u; uint k=uint(TIME*977.); vec4 r=vec4(rand2(z,k),rand2(z+7u,k),rand2(z+13u,k),rand2(z+29u,k)); vec3 e=EMISSION_TRANSFORM[3].xyz;
	if(spetter==0){ vec3 p=e+vec3(r.x-.5,0.,r.y-.5)*22.+vec3(0.,r.z*3.,0.); VELOCITY=wind*(.85+.3*r.w); vec3 v=VELOCITY*.030; TRANSFORM=mat4(vec4(.0045,0,0,0),vec4(v,0.),vec4(0,0,1,0),vec4(p,1.)); }
	else { float a=r.x*6.2832; float d=1.+sqrt(r.y)*9.; vec2 q=e.xz+vec2(cos(a),sin(a))*d; float y=max(grond,hd_hoogte(q)); float s=.030+.050*r.z; if(y>e.y) s=0.; TRANSFORM=mat4(vec4(s,0,0,0),vec4(0,s,0,0),vec4(0,0,s,0),vec4(q.x,y+.004,q.y,1.)); CUSTOM.x=r.w; }
}
void process(){ if(spetter==0){ vec3 p=TRANSFORM[3].xyz; if(p.y<max(grond,hd_hoogte(p.xz))) TRANSFORM[1]=vec4(0.); } else CUSTOM.y+=DELTA/LIFETIME; }
