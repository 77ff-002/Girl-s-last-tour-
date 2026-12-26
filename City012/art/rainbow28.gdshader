shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled;
// Delicate Atmospheric Watercolor Rainbow in the Open Sky Outside the Dam (Girls' Last Tour Ep.02):
// Uses blend_mix + fog_disabled so soft pastel spectral hues remain genuinely visible against bright blue sky
// (without additive white-clipping or distance fog erasure), controlled cleanly by `reveal` (0 -> 1).

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform float reveal = 0.;
uniform float sun_vis = 1.;
uniform float wash = 0.;
uniform float amber = 0.;

// Soft painterly spectral progression: v = 0 (inner violet) -> 1 (outer rose-red).
vec3 pastel_spectrum(float v){
 vec3 violet = vec3(.58, .44, .92);
 vec3 indigo = vec3(.40, .62, .96);
 vec3 cyan   = vec3(.38, .86, .90);
 vec3 green  = vec3(.54, .88, .58);
 vec3 yellow = vec3(.98, .92, .50);
 vec3 orange = vec3(.98, .68, .44);
 vec3 red    = vec3(.95, .48, .52);
 vec3 c = mix(violet, indigo, smoothstep(.04, .20, v));
 c = mix(c, cyan,   smoothstep(.20, .36, v));
 c = mix(c, green,  smoothstep(.36, .52, v));
 c = mix(c, yellow, smoothstep(.52, .68, v));
 c = mix(c, orange, smoothstep(.68, .84, v));
 c = mix(c, red,    smoothstep(.84, .96, v));
 // Soft watercolor harmony: bright & luminous yet never harsh neon RGB.
 return mix(vec3(.88, .92, .95), c, .84);
}

void fragment(){
 if(reveal <= .002 || sun_vis <= .005) discard;

 // UV.x runs 0..1 along the sky arch; UV.y runs 0 (inner edge) .. 1 (outer edge).
 float arc_sweep = smoothstep(UV.x * .68, UV.x * .68 + .36, reveal * 1.06);
 // Soft feathered fade at both ends of the arch so it dissolves organically into the horizon mist.
 float end_fade = smoothstep(.0, .22, UV.x) * (1. - smoothstep(.78, 1., UV.x));

 // Primary rainbow band: UV.y in [0.16 .. 0.62].
 float p_u = clamp((UV.y - .16) / .46, 0., 1.);
 float p_env = smoothstep(.12, .25, UV.y) * (1. - smoothstep(.53, .66, UV.y));
 vec3 p_col = pastel_spectrum(p_u);

 // Ultra-faint inverted secondary rainbow outside the primary arc: UV.y in [0.74 .. 0.94].
 float s_u = 1. - clamp((UV.y - .74) / .20, 0., 1.);
 float s_env = smoothstep(.72, .80, UV.y) * (1. - smoothstep(.88, .96, UV.y)) * .28;
 vec3 s_col = pastel_spectrum(s_u);

 // Gentle drifting atmospheric haze modulation so the rainbow breathes softly in the sunlit air.
 float mist1 = texture(paper, vec2(UV.x * 2.2 + TIME * .010, UV.y * 1.6 - TIME * .018)).r;
 float mist2 = texture(paper, vec2(UV.x * 4.5 - TIME * .008, UV.y * 2.8 - TIME * .026)).g;
 float mist_mod = .80 + .28 * (mist1 * .6 + mist2 * .4);

 float w_sum = max(p_env + s_env, .0001);
 vec3 col = (p_col * p_env + s_col * s_env) / w_sum;
 col = mix(col, col * vec3(1.06, .92, .84), amber * .45);

 // Clean single alpha control (NO double multiplication with ALBEDO!):
 // Delicate, unmistakable "淡淡的彩虹" (peak alpha ~0.27..0.33 over bright sunlit sky).
 float band_a = clamp(p_env + s_env, 0., 1.);
 float alpha = band_a * reveal * arc_sweep * end_fade * sun_vis * mist_mod * mix(.21, .28, wash);
 ALBEDO = clamp(col, vec3(0.), vec3(1.));
 ALPHA = clamp(alpha, 0., .32);
}
