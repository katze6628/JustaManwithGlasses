shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Regendruppel als veeg: lang door de sluitertijd, licht aan de randen, vaag vlakbij
global uniform float nl_avond; uniform float schemer=0.;
void vertex(){ vec3 p=MODEL_MATRIX[3].xyz; vec3 v=MODEL_MATRIX[1].xyz; vec3 r=normalize(cross(v,CAMERA_POSITION_WORLD-p)); vec3 w=p+v*VERTEX.y+r*VERTEX.x*length(MODEL_MATRIX[0].xyz); VERTEX=(VIEW_MATRIX*vec4(w,1.)).xyz; MODELVIEW_MATRIX=mat4(1.); }
void fragment(){ float af=length(VERTEX); float x=abs(UV.x-.5)*2.; float a=smoothstep(1.,.2,x)*smoothstep(0.,.25,UV.y)*smoothstep(1.,.55,UV.y); ALBEDO=mix(vec3(.78,.81,.85),vec3(.20,.21,.24),schemer)*mix(1.,.10,nl_avond); ALPHA=a*.22*smoothstep(.8,2.6,af)*smoothstep(16.,7.,af); }
