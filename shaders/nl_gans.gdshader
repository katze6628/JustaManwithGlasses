shader_type spatial;
render_mode cull_disabled;
// een gans in de lucht: vleugelslag, elk op zijn eigen moment
varying float d_;
void vertex(){ d_=UV2.x; float f=TIME*(8.6+INSTANCE_CUSTOM.x*.8)+INSTANCE_CUSTOM.y*6.28; float a=abs(VERTEX.x); float s=sign(VERTEX.x); if(UV2.x>1.5){ float h=sin(f)*.62; float h2=sin(f-1.1)*.55; float b=min(a,.42),e=max(a-.42,0.); VERTEX.y+=b*sin(h)+e*sin(h+h2*.8); VERTEX.x=s*(b*cos(h)+e*cos(h+h2*.8)); } VERTEX.y-=cos(f)*.035; VERTEX.y+=.3*sin(TIME*.4+INSTANCE_CUSTOM.y*9.); }
void fragment(){ vec3 k=d_>1.5?vec3(.085,.072,.060):(d_>.5?vec3(.30,.14,.06):vec3(.16,.135,.112)); ALBEDO=k; ROUGHNESS=.85; SPECULAR=.2; }
