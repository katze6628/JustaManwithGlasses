shader_type canvas_item;
// rasterdruk: puntjes, grijs papier, iets te veel inkt
void fragment(){ vec2 m=vec2(540.,310.)/2.6; vec2 q=UV*m; mat2 r=mat2(vec2(.7071,.7071),vec2(-.7071,.7071)); vec2 p=r*q; vec2 c=fract(p)-.5; vec2 mid=(transpose(r)*(floor(p)+.5))/m; float g=dot(textureLod(TEXTURE,mid,0.).rgb,vec3(.3,.55,.15)); g=clamp((g-.5)*1.15+.56,0.,1.); float s=sqrt(1.-g)*.80; float w=clamp(fwidth(p.x)*.7,.08,.6); float a=smoothstep(s+w,s-w,length(c)); a=mix(a,1.-g,smoothstep(.45,.9,fwidth(p.x))); COLOR=vec4(mix(vec3(.80,.775,.70),vec3(.10,.095,.09),a),1.); }
