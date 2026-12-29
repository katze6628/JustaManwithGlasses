// Bloed: een dunne laag is helder rood, een dikke laag bijna zwartrood. Licht gaat erdoorheen en weer terug (wet van Lambert en Beer).
float bh1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float bvn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(bh1(i),bh1(i+vec2(1,0)),f.x),mix(bh1(i+vec2(0,1)),bh1(i+vec2(1,1)),f.x),f.y); }
vec3 bloedkleur(float dikte){ return vec3(.66,.42,.38)*exp(-dikte*vec3(1.15,8.0,9.0))+vec3(.012,.0004,.0005); }
