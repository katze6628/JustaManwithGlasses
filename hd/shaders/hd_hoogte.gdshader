shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// Zet de diepte van een camera recht van boven om in hoogte (rood = hoogte / 40)
uniform sampler2D diep : hint_depth_texture, filter_nearest;
void vertex(){ POSITION=vec4(VERTEX.xy*2.,1.,1.); }
void fragment(){ float d=texture(diep,SCREEN_UV).r; vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,d,1.); vec3 w=(INV_VIEW_MATRIX*vec4(v.xyz/v.w,1.)).xyz; ALBEDO=vec3(d<=.00001?0.:clamp(w.y/40.,0.,1.)); ALPHA=1.; }
