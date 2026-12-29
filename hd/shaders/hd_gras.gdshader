shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://hd/shaders/hd_lib.gdshaderinc"
// Grassprieten: golven in de wind, buigen weg voor je voeten, en laten de zon door. COLOR.r = hoogte, COLOR.g = zaad
uniform vec4 voet=vec4(0.,0.,0.,26.); varying vec3 wq; varying float h_; varying vec2 z_;
void vertex(){
	vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz; float zi=h1(floor(o.xz*50.)); h_=COLOR.r; z_=vec2(COLOR.g,zi); float af=distance(o.xz,CAMERA_POSITION_WORLD.xz); VERTEX.xz*=mix(1.,1.9,smoothstep(6.,voet.w,af)); vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float hoog=length(MODEL_MATRIX[1].xyz);
	float vlaag=vn(o.xz*.16-vec2(TIME*.75,TIME*.35)); float b=(.10+.75*vlaag*vlaag)*(sin(TIME*2.3+o.x*.9+o.z*.5+COLOR.g*2.)*.35+.65)+.07*sin(TIME*7.+COLOR.g*30.+o.x*4.); vec2 ri=vec2(.88,.47); vec2 dx=ri*b*hoog*h_*h_*(1.-.45*nl_nat);
	vec2 weg=o.xz-voet.xz; float dv=length(weg); float duw=smoothstep(.62,.12,dv)*step(abs(o.y-voet.y),.7); dx+=weg/max(dv,.01)*duw*hoog*h_*1.1; w.xz+=dx; w.y-=min(length(dx)*.45,hoog*h_*.75)*1.; w.y=mix(w.y,o.y,smoothstep(voet.w*.80,voet.w,af)); w.y-=duw*hoog*h_*.45; w.y=max(w.y,o.y);
	float weg_=1.-smoothstep(voet.w*.80,voet.w,af); w.xz=mix(o.xz,w.xz,weg_); wq=w; VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz; NORMAL=normalize(inverse(mat3(MODEL_MATRIX))*normalize(vec3(ri.x*b*.5,1.,ri.y*b*.5)+vec3(h1(o.xz)-.5,0.,h1(o.zx)-.5)*.55)); }
void fragment(){
	vec2 u=wq.xz; vec3 k=mix(vec3(.055,.090,.024),vec3(.120,.160,.048),fbm(u*1.7)); k=mix(k,vec3(.185,.165,.075),smoothstep(.50,.76,fbm(u*.6+3.))*.55); k*=mix(.70,1.9,h_)*(.75+.5*z_.x); k=mix(k,vec3(.30,.24,.12)*(.5+.6*h_),step(.86,fract(z_.x*7.3+z_.y*3.1))*.8);
	float o=hd_open(wq,vec3(0,1,0)); ALBEDO=k*(1.-.25*nl_nat); ROUGHNESS=mix(.62,.32,nl_nat); SPECULAR=.22*h_*smoothstep(12.,3.,length(VERTEX)); BACKLIGHT=k*vec3(1.1,1.15,.5)*(.25+.9*h_); AO=mix(.62,1.,h_)*o; AO_LIGHT_AFFECT=.55; NORMAL=normalize(NORMAL);
}
