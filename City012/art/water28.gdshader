shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
// Unified Dam Water & Gushing Pipe Outflow Shader (gl_compatibility safe, render_priority = 112):
// mode == 0: Clear, reflective, rippling shallow water (Basin & Pipe Bath) with interactive wading ripples & caustics.
// mode == 1: Fast gravity-accelerated foaming water jet pouring out of circular dam outlets & leaky bath pipe.
// mode == 2: Boiling concentric splash foam ring where pouring water hits the basin or bath tub.

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform int mode = 0;
uniform float wash = 0.;
uniform float night = 0.;
uniform float amber = 0.;
uniform float warm_bath = 0.;
uniform vec3 player_pos = vec3(0., -3000., 0.);
uniform vec3 ally_pos = vec3(0., -3000., 0.);
uniform vec2 bath_drop = vec2(-269.7, 1209.);

varying vec3 wp;
varying vec3 wn;

void vertex(){
 wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
 wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
 if(mode == 0 && warm_bath < .5){
  // Gentle physical surface swell across the shallow sunlit basin.
  float w1 = sin(wp.x * .38 + TIME * 1.45) * cos(wp.z * .29 - TIME * 1.15);
  VERTEX.y += w1 * .022;
 }else if(mode == 1){
  // Subtle turbulent flutter along pouring water streams.
  float fl = sin(UV.y * 18. - TIME * 14. + wp.x * .7) * .018 * UV.y;
  VERTEX.x += fl;
  VERTEX.z += cos(UV.y * 15. - TIME * 12. + wp.z * .7) * .015 * UV.y;
 }
}

void fragment(){
 vec3 view_dir = normalize(CAMERA_POSITION_WORLD - wp);
 float ndv = clamp(abs(dot(normalize(wn), view_dir)), 0., 1.);
 float fres = pow(1. - ndv, 2.8);

 vec3 sky_day = mix(vec3(.56, .78, .86), vec3(.78, .92, .96), wash);
 vec3 sky_col = mix(sky_day, vec3(.86, .58, .48), amber * .72);
 sky_col = mix(sky_col, vec3(.14, .24, .34), night);

 if(mode == 0){
  // === CLEAR SHALLOW BASIN / WARM PIPE BATH SURFACE ===
  vec2 uv = wp.xz;
  float spd = warm_bath > .5 ? .22 : .10;
  float n1 = texture(paper, uv * vec2(.075, .145) + vec2(TIME * .028, -TIME * spd)).r;
  float n2 = texture(paper, uv * vec2(.16, .24) + vec2(-TIME * .034, -TIME * spd * 1.35)).g;
  float n3 = texture(paper, uv * vec2(.42, .68) + vec2(TIME * .05, -TIME * spd * 2.1) + n1 * .12).b;
  float wave = n1 * .48 + n2 * .34 + n3 * .18;

  // Expanding concentric rings from outfall jets (basin) or pouring pipe (bath).
  float rings = 0.;
  float foam = 0.;
  if(warm_bath > .5){
   float bd = length(uv - bath_drop);
   rings = (.5 + .5 * sin(bd * 16. - TIME * 6.5)) * exp(-bd * 1.35);
   foam = smoothstep(.55, .12, bd) * (.55 + .45 * n3);
  }else{
   // 9 dam outfall splash zones at world x = -400 + (-128..128 step 32), z = 1394 + 16.8 = 1410.8
   float rel_x = clamp(wp.x + 400., -136., 136.);
   float local_ox = mod(rel_x + 144., 32.) - 16.;
   float od = length(vec2(local_ox, wp.z - 1410.8));
   rings = (.5 + .5 * sin(od * 2.6 - TIME * 4.4 + n1 * 3.5)) * exp(-od * .095);
   foam = (1. - smoothstep(1.8, 8.8, od + (n2 - .5) * 3.2)) * (.62 + .38 * n3);
   // Spill edge white foam lip near z = 1394 + 116.5 = 1510.5
   foam = max(foam, smoothstep(1505., 1511.5, wp.z) * (.45 + .55 * n2));
  }

  // Interactive concentric wading ripples around Chito & Yuuri when standing in the water!
  float d_p = length(uv - player_pos.xz);
  float in_p = 1. - smoothstep(.75, 1.35, abs(player_pos.y - wp.y));
  float rip_p = (.5 + .5 * sin(d_p * 11. - TIME * 5.2)) * exp(-d_p * .62) * in_p;
  float d_a = length(uv - ally_pos.xz);
  float in_a = 1. - smoothstep(.75, 1.35, abs(ally_pos.y - wp.y));
  float rip_a = (.5 + .5 * sin(d_a * 11. - TIME * 5.2 + 1.4)) * exp(-d_a * .62) * in_a;
  float wade_ring = clamp(rip_p + rip_a, 0., 1.);

  // Shallow translucent turquoise/aqua tint (clear enough to see boots & swimming fish beneath!).
  vec3 deep_col = warm_bath > .5 ? vec3(.14, .44, .48) : vec3(.09, .33, .40);
  vec3 shal_col = warm_bath > .5 ? vec3(.34, .68, .70) : vec3(.24, .56, .62);
  vec3 base_col = mix(deep_col, shal_col, smoothstep(.24, .78, wave));
  base_col = mix(base_col, base_col * .38 + vec3(.04, .10, .15), night * .75);

  // Sparkling anime water glints & reflected sky.
  float sparkle = smoothstep(.66, .84, wave + rings * .18) * (.45 + .55 * wash) * (1. - night * .72);
  vec3 col = mix(base_col, sky_col, clamp(fres * .68 + .12, 0., .82));
  col += vec3(.82, .95, .98) * (sparkle * .65 + wade_ring * .48 + rings * .16);
  col = mix(col, mix(vec3(.86, .95, .97), vec3(.42, .54, .62), night * .7), clamp(foam * .82, 0., .88));

  // Clear center transparency (~0.42..0.58 looking straight down so fish & boots show clearly!), richer at grazing angles & foam.
  float alpha = clamp(mix(.44, .82, fres) + foam * .42 + wade_ring * .28 + sparkle * .18, .38, .94);
  ALBEDO = clamp(col, vec3(0.), vec3(1.));
  ALPHA = alpha;
 }else if(mode == 1){
  // === CONTINUOUSLY GUSHING PIPE WATERFALL STREAM ===
  float scroll_v = UV.y * 4.2 - TIME * (warm_bath > .5 ? 4.4 : 2.9);
  float s1 = texture(paper, vec2(UV.x * 3.0, scroll_v)).r;
  float s2 = texture(paper, vec2(UV.x * 6.5 + .37, scroll_v * 1.65 - TIME * 1.4)).g;
  float streak = smoothstep(.22, .86, s1 * .58 + s2 * .42);
  float edge_soft = smoothstep(0., .16, UV.x) * (1. - smoothstep(.84, 1., UV.x));
  float foam_bot = smoothstep(.55, 1., UV.y) * .55 + smoothstep(.18, 0., UV.y) * .25;

  vec3 core_c = mix(vec3(.22, .56, .64), vec3(.46, .76, .82), wash);
  vec3 foam_c = mix(vec3(.84, .95, .98), vec3(.94, .98, 1.), wash);
  vec3 col = mix(core_c, foam_c, clamp(streak * .75 + foam_bot, 0., 1.));
  col = mix(col, col * .36 + vec3(.06, .14, .20), night * .74);
  col = mix(col, col * vec3(1.06, .92, .82), amber * .5);

  float alpha = clamp((.52 + .42 * streak + foam_bot * .35) * (.55 + .45 * edge_soft), .30, .92);
  ALBEDO = clamp(col, vec3(0.), vec3(1.));
  ALPHA = alpha;
 }else{
  // === BOILING SPLASH FOAM RING AT WATERFALL IMPACT ===
  vec2 d = UV * 2. - 1.;
  float r = length(d);
  float ang = atan(d.y, d.x);
  float turb = texture(paper, vec2(ang * .63 + TIME * .18, r * 1.4 - TIME * 1.25)).r;
  float ring = smoothstep(1.0, .28, r + (turb - .5) * .35) * (.55 + .45 * sin(r * 10. - TIME * 7.5 + turb * 4.));
  vec3 col = mix(vec3(.86, .96, .98), vec3(.36, .48, .56), night * .72);
  ALBEDO = col;
  ALPHA = clamp(ring * .76 * (1. - smoothstep(.78, 1., r)), 0., .85);
 }
}
