shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled, shadows_disabled;
// Het lijf als blauwe schim om de botten heen.
void fragment(){ float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.4); ALBEDO=vec3(.05,.20,.40)*(f*.7+.012); ALPHA=1.; }
