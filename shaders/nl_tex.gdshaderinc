// gedeelde hulpjes voor de omgeving: ruis en gescande texturen in wereldmaat
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*vn(p); p=p*2.03+7.1; a*=.5; } return s; }
vec3 bc5(vec2 t){ vec2 n=t*2.-1.; return vec3(n,sqrt(max(0.,1.-dot(n,n)))); }
global uniform float nl_nat;      // 0 droog, 1 nat van de motregen
global uniform float nl_avond;    // 0 overdag, 1 donker
#define TEX(n) uniform sampler2D n : repeat_enable, filter_linear_mipmap_anisotropic
#define TEXK(n) uniform sampler2D n : source_color, repeat_enable, filter_linear_mipmap_anisotropic
