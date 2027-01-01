shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform float age;
uniform float density=1.;
uniform float seed;
uniform vec3 dust;
float grain(vec2 p) {
 vec3 a = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
float noise(vec2 p){
 vec2 a=floor(p);
 vec2 b=fract(p);
 b=b*b*(3.-2.*b);
 return mix(mix(grain(a),grain(a+vec2(1.,0.)),b.x),mix(grain(a+vec2(0.,1.)),grain(a+1.),b.x),b.y);
}
void fragment(){
 vec2 p=UV*2.-1.;
 vec2 layer=p*2.65+vec2(seed,age*1.15);
 float n=.54*noise(layer)+.30*noise(layer*2.35+age*.85)+.16*noise(layer*5.4-age*.5);
 float r=length(p);
 float mask=1.-smoothstep(.16,1.0,r+(n-.46)*.72);
 // Dense billowing inner core with subtle top-lit / bottom-shaded volumetric roll
 float billow=.86+.32*n+.12*clamp(-p.y,-.6,.8);
 vec3 c=dust*billow;
 ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
 float fade_in=smoothstep(0.,.042,age);
 float fade_out=1.-smoothstep(.34,1.,age);
 ALPHA=clamp(mask*fade_in*fade_out*.95*density,0.,1.);
}
