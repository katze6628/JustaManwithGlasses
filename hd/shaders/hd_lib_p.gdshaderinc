global uniform sampler2D hd_zicht; global uniform vec4 hd_vak;
float hd_hoogte(vec2 xz){ vec2 u=(xz-hd_vak.xy)/hd_vak.z+.5; vec2 q=abs(u-.5); return textureLod(hd_zicht,u,0.).a*40.*step(max(q.x,q.y),.49)*step(.01,hd_vak.w); }
float rand2(uint n,uint tik){ n=(n<<13u)^n; uint s=n*(n*n*15731u+789221u)+1376312589u+tik; s^=s>>15u; s*=2246822519u; s^=s>>13u; return float(s&65535u)/65535.; }
