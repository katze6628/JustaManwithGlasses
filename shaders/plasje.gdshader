shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
// Onregelmatige natte vlek die langzaam uitloopt.
uniform vec4 kleur : source_color; uniform float zaad = 0.0; uniform float dik = 0.0;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 c=UV*2.-1.; float r=length(c)+(vn(c*2.4+zaad)-.5)*.75+(vn(c*7.+zaad)-.5)*.28;
	float a=1.-smoothstep(.62,.70,r); float br=vn(c*26.+zaad)*dik;
	ALBEDO=kleur.rgb*(1.-.45*br); ROUGHNESS=mix(.05,.35,br); SPECULAR=.6; ALPHA=a*kleur.a;
	if(dik>.5){ // dikke brij: bol, klonterig en met stukjes, minder spiegelend dan water
		float st=vn(c*19.+zaad*3.); vec3 k=mix(kleur.rgb*1.15,kleur.rgb*.5,vn(c*9.+zaad)); k=mix(k,vec3(.27,.09,.02),smoothstep(.85,.89,st)); k=mix(k,vec3(.07,.13,.02),smoothstep(.14,.10,st)); ALBEDO=k*(.55+.45*smoothstep(.70,.50,r)); ROUGHNESS=.42+.2*br; SPECULAR=.3;
		vec2 e=vec2(.02,0.); float hh=vn(c*14.+zaad)+vn(c*30.+zaad)*.4; vec2 gr=vec2(vn((c+e.xy)*14.+zaad)+vn((c+e.xy)*30.+zaad)*.4-hh,vn((c+e.yx)*14.+zaad)+vn((c+e.yx)*30.+zaad)*.4-hh);
		NORMAL=normalize(NORMAL-(TANGENT*gr.x+BINORMAL*gr.y)*1.1);
	}
}
