shader_type canvas_item;
float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y); }
void fragment(){ vec2 p=UV*vec2(900.,1240.); float v=n(p*.9)*.5+n(p*vec2(.12,.5))*.5; vec3 k=vec3(.835,.812,.738)*(.965+.07*v); float vouw=abs(p.y-620.); k*=1.-.10*exp(-vouw*.10)-.05*exp(-vouw*.015); k*=1.-.09*smoothstep(.36,.72,length((UV-.5)*vec2(.95,1.))); k=mix(k,vec3(.60,.55,.45),.12*n(p*.006+3.)); COLOR=vec4(k,1.); }
