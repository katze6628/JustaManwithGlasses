shader_type spatial;
render_mode diffuse_burley;
#include "res://shaders/lijf.gdshaderinc"
uniform float stub = 0.0; uniform float wallen = 0.0; uniform float bleek = 0.0; uniform float lichter = 1.0; uniform vec3 stubkl = vec3(.06,.045,.035); uniform vec3 oog = vec3(.03,1.638,-.07);
void vertex(){
	rp=CUSTOM0.xyz; float d=rp.x<0.?uitdr.x:uitdr.y; vec3 e=CUSTOM1.xyz*d+CUSTOM2.xyz*uitdr.z*(1.-.75*d);
	float z=0.; for(int i=0;i<16;i++){ if(mate[i].x>.01){ float a=distance(rp,wond[i].xyz)/(wond[i].w*1.15); z+=min(mate[i].x,1.3)*exp(-a*a); } }
	VERTEX+=TANGENT*e.x+BINORMAL*e.y+NORMAL*(e.z+min(z,1.6)*.0080*aan);
}
float porie(vec3 p){ return vn(p*1900.)*.55+vn(p*620.)*.45; }
void fragment(){
	vec3 c=texture(kleur,UV).rgb; float l=dot(c,vec3(.33)); vec3 N=NORMAL; float R=mix(.54,.38,vn(rp*24.)); float S=.42; float y=rp.y-oog.y, z=rp.z-oog.z, ax=abs(rp.x);
	float dicht=length(VERTEX);
	if(dicht<3.2){   // van dichtbij: porien en fijne rimpels
		vec2 px=1.5/vec2(textureSize(kleur,0)); float lx=dot(texture(kleur,UV+vec2(px.x,0)).rgb,vec3(.33))-l, ly=dot(texture(kleur,UV+vec2(0,px.y)).rgb,vec3(.33))-l; float k=1.-smoothstep(1.8,3.2,dicht);
		N=normalize(N-(TANGENT*lx+BINORMAL*ly)*2.4*k); float p=porie(rp); N=normalize(N+(TANGENT*(porie(rp+vec3(.00022,0,0))-p)+BINORMAL*(porie(rp+vec3(0,.00022,0))-p))*.28*k); R+=p*.10*k;
	}
	float vb=vn(rp*60.)*.5+vn(rp*170.)*.5; c*=mix(vec3(.94,.90,.90),vec3(1.05,1.03,1.02),vb);
	if(rp.y>1.45){
		float lip=smoothstep(.033,.024,ax)*smoothstep(-.090,-.084,y)*(1.-smoothstep(-.064,-.058,y));
		float baard=(1.-smoothstep(-.060,-.036-.02*(1.-smoothstep(.02,.05,ax)),y))*smoothstep(-.150,-.110,y)*(1.-smoothstep(.055,.095,z))*(1.-lip);
		float kv=smoothstep(.50,.72,vn(rp*vec3(2600.,1700.,2600.)))*.8+.30; c=mix(c,stubkl,clamp(baard,0.,1.)*stub*kv);
		c=mix(c,c*vec3(1.10,.80,.78),(1.-smoothstep(0.,.022,length(vec2(rp.x,y+.040))))*.35+(1.-smoothstep(0.,.03,length(vec2(ax-.045,y+.045))))*.22);
		c=mix(c,c*vec3(.72,.60,.68),(1.-smoothstep(.006,.022,length(vec2((ax-.034)*.75,y+.014))))*wallen);
	}
	c=pow(c,vec3(1.18))*vec3(1.,.94,.90)*lichter; c=mix(c,vec3(dot(c,vec3(.33)))*vec3(1.02,1.03,.96),bleek);
	float bl,vlees; letsel(1.,c,R,S,bl,vlees);
	EMISSION=vec3(.008,.0001,.0001)*bl*(1.-dicht*0.); ALBEDO=c; ROUGHNESS=clamp(R,.05,1.); SPECULAR=S; SSS_STRENGTH=.30*(1.-bl); NORMAL=N;
}
