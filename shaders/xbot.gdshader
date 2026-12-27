shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Bot als op een rontgenfoto, met rode gloed op het deel dat breekt.
uniform float raak=-1.0; uniform float gloed=0.0; uniform float verberg=0.0;      // hand aan deze kant weglaten (die krijgt losse botjes)
varying vec3 k; varying float zx;
void vertex(){ k=COLOR.rgb; zx=UV.x; }
void fragment(){
	if(verberg!=0.&&k.r>.46&&k.r<.54&&sign(zx)==sign(verberg)) discard;
	float d=clamp(dot(NORMAL,VIEW),0.,1.); float rand=pow(1.-d,1.7); float g=floor(k.r*10.+.5);
	float li=clamp(dot(NORMAL,normalize(vec3(-.45,.65,.6))),0.,1.); vec3 c=mix(vec3(.012,.030,.055),vec3(.30,.44,.55),pow(li,1.5)*.85+.55*rand)*(.8+.4*k.g);
	if(g>8.5) c=mix(c,vec3(.75,.74,.66)*(.35+.65*li),.7);
	float m=step(abs(g-raak),.5); c=mix(c,vec3(.95,.09,.04)*(.30+.7*li+.6*rand),m*gloed);
	ALBEDO=c;
}
