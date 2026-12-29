// bloed en schaafplekken op kleding. vlek = plek + straal; negatieve straal = kapotgeschuurd
void letsel_stof(vec3 p, inout vec3 k, inout float r){
	for(int i=0;i<8;i++){ float R=abs(vlek[i].w); if(R<=.001) continue; vec3 q=p-vlek[i].xyz; float d=length(q); if(d>R*1.6) continue; float n=vn(p.xy*70.+p.z*60.)*.6+vn(p.xy*210.+p.z*190.)*.4; float w=1.-smoothstep(R*.55,R,d+(n-.5)*R*.9);
		if(vlek[i].w>0.){ k=mix(k,k*vec3(.36,.026,.026)+mix(vec3(.085,.0018,.0018),vec3(.035,.001,.001),smoothstep(.2,.8,n)),w); r=mix(r,.38,w); } else { float g=w*smoothstep(.35,.55,n); k=mix(k,vec3(.30,.10,.08)*(.6+.6*n),g*.85); k*=1.-.35*w*(1.-g); } }
}
