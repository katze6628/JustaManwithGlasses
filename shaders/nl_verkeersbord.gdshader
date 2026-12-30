shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D vel : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying flat float nr;
void vertex(){ nr=INSTANCE_CUSTOM.x; }
void fragment(){
	vec2 c=vec2(mod(nr,4.),floor(nr/4.)); vec4 k=texture(vel,(c+clamp(UV,.004,.996))*.25);
	ALPHA=k.a; ALPHA_SCISSOR_THRESHOLD=.5;
	ALBEDO=FRONT_FACING?k.rgb:vec3(.30,.31,.32); ROUGHNESS=FRONT_FACING?.42:.5; METALLIC=FRONT_FACING?0.:.4;
	EMISSION=FRONT_FACING?k.rgb*.035:vec3(0.);
}
