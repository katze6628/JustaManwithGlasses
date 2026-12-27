shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://shaders/lijf.gdshaderinc"
uniform sampler2D reli : hint_normal, filter_linear_mipmap_anisotropic; uniform float relief = 0.0; uniform float ruw = .88; uniform vec3 tint = vec3(1.);
void vertex(){ rp=CUSTOM0.xyz; }
void fragment(){
	vec3 c=texture(kleur,UV).rgb*tint; float R=ruw; float S=.35; float bl,vlees; letsel(0.,c,R,S,bl,vlees);
	if(relief>0.) { NORMAL_MAP=texture(reli,UV).rgb; NORMAL_MAP_DEPTH=relief; }
	EMISSION=vec3(.008,.0001,.0001)*bl; ALBEDO=c; ROUGHNESS=clamp(R,.05,1.); SPECULAR=S;
}
