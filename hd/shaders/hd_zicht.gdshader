shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Open hemel per plek: 16 richtingen, de horizon bepaalt hoeveel licht er van boven komt
uniform sampler2D hoog : filter_linear, repeat_disable; uniform float breed=160.;
void fragment(){
	float h0=texture(hoog,UV).r*40.; vec3 ni=max(vec3(.1,3.,7.),vec3(h0+.05)); vec3 s=vec3(0.);
	for(int i=0;i<16;i++){ float a=(float(i)+.5)*.3926991; vec2 r=vec2(cos(a),sin(a)); vec3 t=vec3(0.); float l=.45; for(int j=0;j<11;j++){ vec2 u=UV+r*l/breed; float h=texture(hoog,u).r*40.; t=max(t,(vec3(h)-ni)/l); l*=1.5; } s+=1./(1.+t*t); }
	COLOR=vec4(s/16.,h0/40.);
}
