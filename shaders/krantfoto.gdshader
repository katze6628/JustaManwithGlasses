shader_type canvas_item;
// grof rasterdruk, zoals een goedkope krant
void fragment(){
	vec3 c=texture(TEXTURE,UV).rgb; float l=pow(dot(c,vec3(.35,.5,.15)),.75)*1.15; vec2 p=FRAGCOORD.xy; float a=.7854; vec2 q=mat2(vec2(cos(a),-sin(a)),vec2(sin(a),cos(a)))*p/3.4; float r=length(fract(q)-.5);
	float k=smoothstep(-.18,.18,r-(1.-l)*.72+.05); COLOR=vec4(mix(vec3(.11,.105,.10),vec3(.86,.84,.77),mix(k,l,.45)),1.);
}
