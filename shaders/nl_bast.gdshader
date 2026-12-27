shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
varying vec3 lp; uniform vec3 kleur : source_color = vec3(.17,.145,.115);
void vertex(){ lp=VERTEX; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float b=max(0.,VERTEX.y-2.2)*.0045; VERTEX.x+=(sin(TIME*1.1+w.x*.3)+.4*sin(TIME*2.7+w.z))*b*COLOR.r*2.; VERTEX+=NORMAL*max(0.,length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz)*.00075-.0035)*step(.3,COLOR.r); }
void fragment(){ vec2 u=vec2(atan(lp.z,lp.x)*1.6,lp.y); float g=vn(u*vec2(9.,2.2)+vn(u*3.)*2.); float f=vn(vec2(lp.x*60.+lp.z*50.,lp.y*14.)); vec3 k=kleur*(.45+.75*g+.3*f); k=mix(k,vec3(.13,.17,.07),smoothstep(.45,.7,fbm(vec2(lp.x*4.+lp.z*3.,lp.y*.9)))*.55*smoothstep(4.,1.,lp.y)); ALBEDO=k*(1.-.35*nl_nat); ROUGHNESS=mix(.92,.6,nl_nat); SPECULAR=.3; NORMAL=normalize(NORMAL+(TANGENT*(f-.5)+BINORMAL*(g-.5))*.0); }
