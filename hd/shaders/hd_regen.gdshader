shader_type spatial;
render_mode cull_disabled, shadows_disabled, depth_draw_never, ambient_light_disabled, specular_disabled;
// Regendruppel als veeg door de sluitertijd. Nooit dunner dan een beeldpunt: dan zou hij aan en uit knipperen. Verder weg wordt hij niet dunner maar doorzichtiger.
// Van zichzelf bijna onzichtbaar in het donker; pas in het licht van een lamp of koplamp zie je hem vallen.
global uniform float nl_avond; uniform float schemer=0.; varying float dek; varying float af_;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz; vec3 v=MODEL_MATRIX[1].xyz; float af=length(CAMERA_POSITION_WORLD-p); vec3 r=normalize(cross(v+vec3(1e-5,0.,0.),CAMERA_POSITION_WORLD-p));
	float echt=length(MODEL_MATRIX[0].xyz); float punt=2.*af/(PROJECTION_MATRIX[1][1]*VIEWPORT_SIZE.y); float br=max(echt,punt*1.7); dek=echt/br; af_=af;
	vec3 w=p+v*VERTEX.y+r*VERTEX.x*br; VERTEX=(VIEW_MATRIX*vec4(w,1.)).xyz; MODELVIEW_MATRIX=mat4(1.);
}
void fragment(){
	float x=abs(UV.x-.5)*2.; float a=smoothstep(1.,.1,x)*smoothstep(0.,.35,UV.y)*smoothstep(1.,.45,UV.y); vec3 k=mix(vec3(.78,.81,.85),vec3(.20,.21,.24),schemer);
	ALBEDO=vec3(1.); EMISSION=k*mix(1.,.06,nl_avond); ROUGHNESS=1.; ALPHA=a*.30*dek*smoothstep(.8,2.6,af_)*smoothstep(16.,6.,af_);
}
void light(){ DIFFUSE_LIGHT+=(LIGHT_IS_DIRECTIONAL?0.:1.)*LIGHT_COLOR*min(ATTENUATION,.6)*.05; }
