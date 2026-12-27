shader_type spatial;
render_mode diffuse_burley;
// Dunne darm: buis langs een touw van punten. Bleekroze, glad en nat, met fijne vaatjes; trekt langzaam samen.
uniform vec3 pt[34]; uniform vec3 nr[34]; uniform float straal = .0125; uniform float grijs = 0.0; uniform float leven = 1.0;
varying vec2 q;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
void vertex(){
	float u=VERTEX.x; int i=clamp(int(u),0,32); float f=u-float(i); vec3 a=pt[max(i-1,0)],b=pt[i],c=pt[i+1],d=pt[min(i+2,33)];
	vec3 p=.5*((2.*b)+(c-a)*f+(2.*a-5.*b+4.*c-d)*f*f+(3.*b-a-3.*c+d)*f*f*f); vec3 t=normalize(.5*((c-a)+2.*(2.*a-5.*b+4.*c-d)*f+3.*(3.*b-a-3.*c+d)*f*f)+vec3(1e-6)); vec3 n=normalize(mix(nr[i],nr[i+1],f)); n=normalize(n-t*dot(n,t)); vec3 o=cross(t,n);
	float per=sin(u*1.15-TIME*.55*leven)*.5+.5; float r=straal*(.90+.16*sin(u*2.3+1.)*.6+.10*sin(u*5.1)-.20*pow(per,6.)*leven); r*=smoothstep(0.,.8,u)*smoothstep(33.,32.2,u)*.6+.4;
	vec3 N=n*cos(VERTEX.y)+o*sin(VERTEX.y); VERTEX=p+N*r; NORMAL=N; q=vec2(u,VERTEX.y); q.y=UV.y; 
}
void fragment(){
	float an=q.y*6.2832; vec2 w=vec2(q.x*2.6,cos(an)*1.3+sin(an)*.4); vec3 c=mix(vec3(.66,.36,.31),vec3(.78,.50,.43),vn(w*1.7));
	float va=1.-smoothstep(.0,.045,abs(vn(vec2(q.x*5.5+3.,q.y*9.))-.5)); float va2=1.-smoothstep(.0,.05,abs(vn(vec2(q.x*13.,q.y*21.+4.))-.5)); c=mix(c,vec3(.45,.055,.06),va*.62); c=mix(c,vec3(.52,.10,.10),va2*.30);
	float mes=smoothstep(.13,.02,abs(q.y-.5)); c=mix(c,vec3(.74,.50,.20),mes*(.55+.35*vn(vec2(q.x*9.,q.y*30.))));      // vetrand waar het vlies vastzit
	float plooi=sin(q.x*34.+3.*vn(w*3.)); c*=1.+.045*plooi; float bl=smoothstep(.60,.78,vn(vec2(q.x*1.9+7.,q.y*3.)))*.75; c=mix(c,vec3(.33,.018,.016),bl); c=mix(c,vec3(.30,.17,.18),grijs);
	c*=vec3(.70,.62,.58); ALBEDO=c; ROUGHNESS=.13+.10*vn(w*9.); SPECULAR=.62; SSS_STRENGTH=.12*(1.-bl); vec3 g=normalize(NORMAL+(TANGENT*(vn(vec2(q.x*20.,q.y*16.))-.5))*.0); NORMAL=g; RIM=.08; RIM_TINT=.5;
}
