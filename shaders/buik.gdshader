shader_type spatial;
render_mode diffuse_burley;
#include "res://shaders/lijf.gdshaderinc"
// Buik en borst onder de kleding: alleen zichtbaar waar de stof open is.
uniform vec3 tint = vec3(.56,.35,.27); uniform float navel = -1.0;
void vertex(){ rp=CUSTOM0.xyz; float k,u,d,w; snede(rp,k,u,d,w); float m=1.-smoothstep(.35,1.0,k); VERTEX-=NORMAL*m*mix(.004,mix(.012,.030,step(.8,d)),step(.45,d)); VERTEX+=NORMAL*.0028*(1.-smoothstep(0.,.012,abs(u-.003)))*step(.3,d); }
void fragment(){
	vec3 c=tint*mix(vec3(.90,.84,.82),vec3(1.06,1.04,1.03),vn(rp*60.)*.5+vn(rp*170.)*.5); float R=.5,S=.42;
	float nv=length(vec2(rp.x,(rp.y-1.012)*.8)); c*=mix(.35,1.,smoothstep(.003,.009,nv)); c=mix(c,c*vec3(.55,.42,.36),step(.72,vn(rp*vec3(900.,260.,1.)))*(1.-smoothstep(.006,.022,abs(rp.x)))*step(rp.y,1.10)*.7);
	float bl,vl; letsel(1.,c,R,S,bl,vl); float k,u,d,w; snede(rp,k,u,d,w); if(u>.03+w) discard; float m=1.-smoothstep(.96,1.04,k);
	c=mix(c,c*vec3(1.05,.55,.50),(1.-smoothstep(0.,.010,u))*.6); c=mix(c,wondlaag(k,d,rp,c),m);
	float n1=vn(rp*vec3(80.,30.,80.)); float veeg=(1.-smoothstep(.010,.035,u))*smoothstep(.35,.62,n1)*.8*(1.-m); c=mix(c,vec3(.26,.010,.009),veeg); R=mix(R,.18,max(m,veeg));
	ALBEDO=c; ROUGHNESS=R; SPECULAR=mix(S,.6,m); SSS_STRENGTH=.25*(1.-m); NORMAL=normalize(NORMAL+(TANGENT*(vn(rp*600.)-.5)+BINORMAL*(vn(rp*480.+3.)-.5))*.8*m);
}
