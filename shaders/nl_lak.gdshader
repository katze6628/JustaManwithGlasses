shader_type spatial;
#include "res://shaders/nl_tex.gdshaderinc"
// Autolak met naden, handgrepen, grille, stootstrip, vuil van de weg en regendruppels
instance uniform vec4 lak : instance_index(0) = vec4(.4,.4,.42,1.);      // a = model
varying vec3 lp; varying vec3 ln; varying flat vec4 lk;
void vertex(){ lp=VERTEX; ln=NORMAL; lk=lak; }
float lijn(float d){ return smoothstep(.0055,.0025,abs(d)); }
void fragment(){
	float mo=lk.a; float ax=abs(lp.x); vec3 D=mo<.5?vec3(-.78,.20,1.02):(mo<1.5?vec3(-.80,.20,1.05):vec3(-1.42,-.44,.62)); float bt=mo<1.5?.94:1.9; float L=mo<.5?2.04:(mo<1.5?2.26:2.45); float zij=step(.6,abs(ln.x)); float na=0.;
	if(zij>.5&&lp.y>.34&&lp.y<bt+.45){ na=max(max(lijn(lp.z-D.x),lijn(lp.z-D.y)),lijn(lp.z-D.z)); if(lp.z>D.x&&lp.z<D.z) na=max(na,lijn(lp.y-.345)); if(mo>1.5&&lp.z>.62) na=max(na,lijn(lp.y-1.0)*.7); }
	if(ln.y>.5&&lp.z<-1.) na=max(na,lijn(ax-.70+.05*lp.z)); if(ln.z>.4&&lp.z>0.){ na=max(na,lijn(ax-(mo<1.5?.62:.0))); na=max(na,lijn(lp.y-.56)); } 
	vec3 k=lk.rgb; float r=.32; float m=0.; float cc=1.; float zwart=0.; zwart=max(zwart,1.-step(.315,lp.y)); if(lp.z<-L+.32&&ln.z<-.3){ if(ax<.46&&lp.y>.36&&lp.y<.56) zwart=.6+.4*step(.4,fract(lp.y*28.)); if(ax<.36&&lp.y>.64&&lp.y<.72) zwart=1.; } 
	if(zij>.5){ for(int i=0;i<2;i++){ float hz=i==0?D.y-.12:D.z-.14; vec2 g=abs(vec2(lp.z-hz,lp.y-(mo<1.5?.835:1.0)))-vec2(.085,.013); if(max(g.x,g.y)<0.) k*=.55; else if(max(g.x,g.y)<.010) k*=.72; } if(mo>1.5&&abs(lp.y-.55)<.05) zwart=1.; }
	k=mix(k,vec3(.022),zwart); r=mix(r,.62,zwart); cc*=1.-zwart; k*=1.-.93*na; cc*=1.-na;
	float vuil=(1.-smoothstep(.25,.85,lp.y+(fbm(lp.zy*3.)-.5)*.4)); vuil+=.25*smoothstep(.5,.8,fbm(lp.zy*vec2(2.,.6)+lp.x)); k=mix(k,vec3(.17,.15,.12),clamp(vuil,0.,1.)*.42); r=mix(r,.75,clamp(vuil,0.,1.)*.6); cc*=1.-clamp(vuil,0.,1.)*.7;
	vec2 u=abs(ln.y)>.6?lp.xz:(zij>.5?lp.zy:lp.xy); vec2 g=u*62.; vec2 id=floor(g); float dr=nl_nat*step(.52,h1(id))*smoothstep(.36,.14,length(fract(g)-.5-(vec2(h1(id+3.),h1(id+7.))-.5)*.3))*smoothstep(9.,3.,length(VERTEX)); vec2 dn=(fract(g)-.5)*dr*1.6; vec3 U=abs(ln.y)>.6?vec3(1,0,0):(zij>.5?vec3(0,0,1):vec3(1,0,0)); vec3 V=abs(ln.y)>.6?vec3(0,0,1):vec3(0,1,0);
	ALBEDO=k; ROUGHNESS=r; METALLIC=.0; SPECULAR=.5; CLEARCOAT=clamp(cc,0.,1.); CLEARCOAT_ROUGHNESS=.05; vec3 N=normalize(ln+U*dn.x+V*dn.y); NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(N,0.)).xyz);
}
