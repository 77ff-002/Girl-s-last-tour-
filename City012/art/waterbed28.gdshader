shader_type spatial;
render_mode cull_disabled, unshaded;
// Opaque submerged concrete riverbed & warm pipe-bath trough floor with animated sun caustics.
// Writes proper depth so print.gdshader post-processing treats the riverbed as solid geometry.

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform float wash = 0.;
uniform float night = 0.;
uniform float amber = 0.;
uniform float warm_bath = 0.;

varying vec3 wp;

void vertex(){
 wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

void fragment(){
 vec2 uv = wp.xz;
 float day_lit = (1. - night * .82);
 vec3 pulp = texture(paper, uv * .045).rgb;
 vec3 fine = texture(paper, uv * .24).rgb;

 // Subtle weathered concrete slab joints underwater.
 vec2 seam = abs(fract((uv + vec2(.6, .4)) / vec2(4.2, 3.6)) - .5) * vec2(4.2, 3.6);
 float joint = 1. - smoothstep(.03, .11, min(seam.x, seam.y));

 // Depth shading: deeper slate-teal near the dam wall & outer basin, brighter shallow stone near islet & stairs.
 float d_islet = length(uv - vec2(-257., 1445.));
 float d_stairs = length((uv - vec2(-250., 1432.)) * vec2(.8, .6));
 float shallow_k = clamp(1. - smoothstep(3.5, 16., d_islet) + (1. - smoothstep(2.5, 14., d_stairs)) * .85, 0., 1.);
 if(warm_bath > .5) shallow_k = .85;

 vec3 stone_deep = warm_bath > .5 ? vec3(.16, .34, .37) : vec3(.14, .29, .34);
 vec3 stone_shal = warm_bath > .5 ? vec3(.34, .54, .55) : vec3(.31, .47, .50);
 vec3 bed_col = mix(stone_deep, stone_shal, shallow_k * .72 + pulp.r * .28);
 bed_col *= .90 + .20 * fine.g - .16 * joint;
 float moss = smoothstep(.56, .78, pulp.g * .7 + fine.r * .3);
 bed_col = mix(bed_col, vec3(.15, .28, .26), moss * .34);

 // Dual-layer warped sun caustics dancing on the submerged floor!
 float cspd = warm_bath > .5 ? .24 : .11;
 vec2 cuv1 = uv * (warm_bath > .5 ? .58 : .24) + vec2(TIME * .035, -TIME * cspd);
 vec2 cuv2 = uv * (warm_bath > .5 ? .76 : .31) + vec2(-TIME * .042, -TIME * cspd * 1.28);
 float ca1 = texture(paper, cuv1).r;
 float ca2 = texture(paper, cuv2 + vec2(ca1 * .16, -ca1 * .12)).g;
 float ridge = 1. - abs(ca1 - ca2) * 2.4;
 float caustic = pow(clamp(ridge, 0., 1.), 4.5) * (.55 + .45 * wash) * day_lit;
 float dam_shadow = warm_bath > .5 ? 1. : smoothstep(1395., 1418., wp.z);
 vec3 caust_tint = mix(vec3(.62, .90, .94), vec3(.98, .76, .58), amber * .55);
 bed_col += caust_tint * caustic * (.42 + .28 * shallow_k) * dam_shadow;
 bed_col = mix(bed_col, bed_col * .34 + vec3(.03, .08, .12), night * .76);

 ALBEDO = clamp(bed_col, vec3(0.), vec3(1.));
}
