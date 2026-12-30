shader_type canvas_item;
// wazig zien (drie tellen, net wakker) en de kleuren die door elkaar lopen
uniform sampler2D scherm : hint_screen_texture, repeat_disable, filter_linear_mipmap; uniform float wazig = 0.; uniform float trip = 0.;
vec3 draai(vec3 c, float h){ const vec3 k=vec3(.57735); float a=cos(h); return c*a+cross(k,c)*sin(h)+k*dot(k,c)*(1.-a); }
void fragment(){ vec2 u=SCREEN_UV; vec2 m=u-.5; float r=length(m); u+=trip*(vec2(sin(m.y*13.+TIME*1.7),cos(m.x*11.-TIME*1.3))*.012+m*sin(r*18.-TIME*2.4)*.05);
	vec2 v=vec2(.011,.004)*wazig*sin(TIME*1.1); float l=wazig*5.; vec3 c=vec3(0.); for(int i=0;i<4;i++){ vec2 o=vec2(float(i%2)*2.-1.,float(i/2)*2.-1.)*.006*wazig; c+=textureLod(scherm,u+o+v,l).rgb+textureLod(scherm,u+o-v,l).rgb; } c/=8.;
	c=mix(c,draai(c,TIME*1.3+r*7.)*1.25+.05*trip,trip*.85); COLOR=vec4(c,1.); }
