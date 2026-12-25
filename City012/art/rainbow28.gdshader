shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
// Delicate Mist-Borne Atmospheric Rainbow beside the Dam (Girls' Last Tour Ep.02 mood):
// Appears softly out of the waterfall spray after voice trigger (`reveal` 0 -> 1).
// Uses additive optical dispersion at intentionally faint, painterly watercolor intensity.

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform float reveal = 0.;
uniform float sun_vis = 1.;
uniform float wash = 0.;
uniform float amber = 0.;

// Smooth pastel spectral band: v in [0..1] from inner violet -> cyan -> mint -> pale gold -> faint rose outer.
vec3 soft_spectrum(float v){
 vec3 violet = vec3(.48, .36, .84);
 vec3 blue   = vec3(.34, .64, .94);
 vec3 cyan   = vec3(.38, .86, .84);
 vec3 green  = vec3(.56, .88, .54);
 vec3 yellow = vec3(.96, .90, .48);
 vec3 orange = vec3(.96, .66, .42);
 vec3 red    = vec3(.92, .46, .48);
 vec3 c = mix(violet, blue,   smoothstep(.05, .22, v));
 c = mix(c, cyan,   smoothstep(.22, .38, v));
 c = mix(c, green,  smoothstep(.38, .54, v));
 c = mix(c, yellow, smoothstep(.54, .68, v));
 c = mix(c, orange, smoothstep(.68, .82, v));
 c = mix(c, red,    smoothstep(.82, .96, v));
 // Gently desaturate into a dreamy watercolor mist tint (never harsh neon RGB!).
 float luma = dot(c, vec3(.299, .587, .114));
 return mix(vec3(luma), c, .72);
}

void fragment(){
 if(reveal <= .002 || sun_vis <= .005) discard;

 // UV.x runs 0..1 along the arch; UV.y runs 0 (inner edge) .. 1 (outer edge).
 // Progressive arc bloom when triggered: sweeps gracefully upward/across from the mist!
 float arc_sweep = smoothstep(UV.x * .72, UV.x * .72 + .34, reveal * 1.06);
 // Soft feathered fade at both ends of the rainbow arc so it dissolves seamlessly into the spray.
 float end_fade = smoothstep(0., .24, UV.x) * (1. - smoothstep(.76, 1., UV.x));

 // Primary bow occupies UV.y in [0.18 .. 0.68]; ultra-faint secondary bow occupies [0.76 .. 0.94].
 float p_u = clamp((UV.y - .18) / .50, 0., 1.);
 float p_env = smoothstep(.14, .28, UV.y) * (1. - smoothstep(.58, .72, UV.y));
 vec3 p_col = soft_spectrum(p_u) * p_env;

 float s_u = 1. - clamp((UV.y - .76) / .18, 0., 1.);
 float s_env = smoothstep(.74, .81, UV.y) * (1. - smoothstep(.89, .96, UV.y)) * .22;
 vec3 s_col = soft_spectrum(s_u) * s_env;

 // Subtle drifting mist modulation so the rainbow feels suspended inside the dam waterfall spray.
 float mist1 = texture(paper, vec2(UV.x * 2.4 + TIME * .018, UV.y * 1.8 - TIME * .032)).r;
 float mist2 = texture(paper, vec2(UV.x * 4.2 - TIME * .012, UV.y * 3.1 - TIME * .055)).g;
 float mist_mod = .72 + .38 * (mist1 * .6 + mist2 * .4);

 // Subtle misty white supernumerary glow right inside the inner arch (Alexander's bright interior!).
 float inner_glow = smoothstep(.02, .20, UV.y) * (1. - smoothstep(.20, .38, UV.y)) * .10;

 vec3 col = (p_col + s_col + vec3(.86, .93, .96) * inner_glow) * mist_mod;
 col = mix(col, col * vec3(1.08, .92, .82), amber * .45);

 // Keep peak intensity intentionally delicate ("淡淡的彩虹") so it glows softly without overpowering the scene.
 float strength = reveal * arc_sweep * end_fade * sun_vis * mix(.17, .24, wash);
 ALBEDO = col * strength;
 ALPHA = clamp(strength * 1.15, 0., .32);
}
