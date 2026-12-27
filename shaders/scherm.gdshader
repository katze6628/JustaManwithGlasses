shader_type canvas_item;
// Hoe het voelt: klap = scheef beeld, weinig leven = kleur verdwijnt en randen sluiten.
uniform sampler2D beeld : hint_screen_texture, filter_linear;
uniform float pijn=0.; uniform float klap=0.; uniform float kleurloos=0.; uniform float korrel=.022;
uniform float prikkel=0.; uniform float zacht=0.; uniform float adem=0.;   // overprikkeling: te licht, te scherp, dubbel, smal
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(fract(sin(dot(i,vec2(12.99,78.23)))*43758.5),fract(sin(dot(i+vec2(1,0),vec2(12.99,78.23)))*43758.5),f.x),mix(fract(sin(dot(i+vec2(0,1),vec2(12.99,78.23)))*43758.5),fract(sin(dot(i+vec2(1,1),vec2(12.99,78.23)))*43758.5),f.x),f.y); }
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void fragment(){
	vec2 c=SCREEN_UV-.5; float r=dot(c,c); vec2 o=c*r*(.012+klap*.10)+vec2(klap*.006,0);
	float P=prikkel*prikkel*(3.-2.*prikkel); float T=TIME*(zacht>.5?.5:1.);
	vec2 tr=(vec2(vn(vec2(SCREEN_UV.y*26.+T*7.,T*3.)),vn(vec2(SCREEN_UV.x*26.-T*6.,T*2.6)))-.5)*P*smoothstep(.02,.30,r)*.020; o+=c*r*P*.045; vec2 uv=SCREEN_UV+tr;
	vec3 k=vec3(texture(beeld,uv+o).r,texture(beeld,uv).g,texture(beeld,uv-o).b);
	if(P>.35){ vec2 d=vec2(sin(T*1.7),cos(T*1.3))*.011*(P-.35); vec3 dub=texture(beeld,uv+d).rgb; k=mix(k,max(k*.72,dub*.9),.55*smoothstep(.35,.9,P)); }
	if(P>.05){ float lk=dot(k,vec3(.3,.59,.11)); k+=k*smoothstep(.25,.9,lk)*P*1.1; k=mix(vec3(lk),k,1.+P*.55); k=max(k,vec3(0.)); }   // lampen doen pijn
	if(klap>.25) k=mix(k,(texture(beeld,SCREEN_UV+c*.03*klap).rgb+texture(beeld,SCREEN_UV-c*.03*klap).rgb)*.5,.5);
	float l=dot(k,vec3(.3,.59,.11)); float rd=smoothstep(.45,.72,(k.r-max(k.g,k.b))/max(k.r,.02))*smoothstep(.035,.10,k.r); vec3 kk=k;
	k=mix(k,vec3(l)*vec3(1.04,1.,.97),clamp(kleurloos+pijn*.55,0.,.95));
	k=mix(k,kk*vec3(1.15,.9,.9),rd*.9);   // bloed blijft rood, ook als al het andere grijs wordt
	k*=1.-smoothstep(.20-.13*pijn,.80-.38*pijn,r*(1.35+pijn));
	float puls=.5+.5*sin(T*(5.+P*5.)); k*=1.-P*smoothstep(.10-.04*puls*(1.-zacht),.46,r)*.72; k*=1.-adem*smoothstep(.05,.5,r)*(.35+.25*sin(TIME*1.05));
	k+=(h1(SCREEN_UV*900.+fract(TIME)*13.)-.5)*(korrel+P*.05);
	COLOR=vec4(k,1.);
}
