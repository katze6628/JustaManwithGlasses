shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://shaders/nl_tex.gdshaderinc"
instance uniform vec4 uitdr : instance_index(0) = vec4(0.); instance uniform vec4 broek : instance_index(2) = vec4(1.);
uniform sampler2D kleur : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D reli : hint_normal, filter_linear_mipmap_anisotropic; uniform float relief=0.; uniform float schoen=0.; uniform vec4 vlek[8]; varying vec3 rp; varying flat vec4 bk_;
#include "res://shaders/nl_vlek.gdshaderinc"
void vertex(){ rp=CUSTOM0.xyz; bk_=broek; }
void fragment(){ vec3 c=texture(kleur,UV).rgb; if(schoen<.5) c*=bk_.rgb; float n=nl_nat*(1.-smoothstep(.05,.40,rp.y)); c*=1.-.45*n; ALBEDO=c; ROUGHNESS=mix(schoen>.5?.55:.9,.45,n); letsel_stof(rp,ALBEDO,ROUGHNESS); SPECULAR=.35; if(relief>0.){ NORMAL_MAP=texture(reli,UV).rgb; NORMAL_MAP_DEPTH=relief; } }
