shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
// Living Anime Dam Water System (gl_compatibility safe):
// mode == 0: Crystal-clear shallow water with real perturbed normals, sun sparkles, Fresnel sky reflection,
//            shoreline/obstacle contact foam, and 16-slot expanding footstep/splash ripple waves.
// mode == 1: Multi-layered foaming parabolic waterfall jets pouring from circular dam outlets & bath pipe.
// mode == 2: Churning splash boil & expanding whitewater foam rings at waterfall impact zones.

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform int mode = 0;
uniform float wash = 0.;
uniform float night = 0.;
uniform float amber = 0.;
uniform float warm_bath = 0.;
uniform vec3 sun_dir = vec3(.42, .72, .55);
uniform vec3 chito_foot = vec3(0., -3000., 0.);
uniform vec3 yuuri_foot = vec3(0., -3000., 0.);
uniform vec2 bath_drop = vec2(-269.7, 1209.);
uniform float water_clock = 0.;
uniform float outfall_flow = 1.;
// Each ripple: xy = world xz, z = birth water_clock, w = strength (0.6 walk .. 2.4 jump splash).
uniform vec4 ripples[16];

varying vec3 wp;
varying vec3 wn;

float sample_wave_h(vec2 uv, float spd, float t){
 vec2 f1 = vec2(t * .024, -t * spd);
 vec2 f2 = vec2(-t * .031, -t * spd * 1.42);
 vec2 f3 = vec2(t * .042, -t * spd * 2.15);
 float h1 = texture(paper, uv * vec2(.062, .115) + f1).r;
 float h2 = texture(paper, uv * vec2(.155, .235) + f2).g;
 float h3 = texture(paper, uv * vec2(.38, .54) + f3 + h1 * .09).b;
 return h1 * .46 + h2 * .35 + h3 * .19;
}

void vertex(){
 wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
 wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
 if(mode == 0 && warm_bath < .5){
  // Stronger turbulent swell near the 9 waterfall impacts (z ~ 1410.8) only when outfalls are pouring!
  float near_falls = exp(-abs(wp.z - 1410.8) * .055) * outfall_flow;
  float swell = sin(wp.x * .34 + TIME * 1.55) * cos(wp.z * .27 - TIME * 1.25);
  float chop = sin(wp.x * .95 - wp.z * .75 + TIME * 3.1) * .5;
  VERTEX.y += (swell * (.010 + .012 * outfall_flow) + chop * .014 * near_falls);
 }else if(mode == 1){
  float fl = sin(UV.y * 20. - TIME * 16. + wp.x * .85) * .024 * UV.y;
  VERTEX.x += fl;
  VERTEX.z += cos(UV.y * 16. - TIME * 13.5 + wp.z * .85) * .020 * UV.y;
 }
}

void fragment(){
 vec3 view_dir = normalize(CAMERA_POSITION_WORLD - wp);
 vec3 sdir = normalize(sun_dir);
 float day_lit = (1. - night * .82);

 vec3 sky_day = mix(vec3(.52, .74, .84), vec3(.72, .88, .95), wash);
 vec3 sky_col = mix(sky_day, vec3(.88, .58, .46), amber * .72);
 sky_col = mix(sky_col, vec3(.12, .21, .31), night);

 if(mode == 0){
  // === CRYSTAL-CLEAR ANIMATED ANIME WATER SURFACE WITH FOOTSTEP RIPPLES ===
  vec2 uv = wp.xz;
  float spd = warm_bath > .5 ? .24 : .115;
  float eps = warm_bath > .5 ? .06 : .14;
  float hc = sample_wave_h(uv, spd, TIME);
  float hx = sample_wave_h(uv + vec2(eps, 0.), spd, TIME);
  float hz = sample_wave_h(uv + vec2(0., eps), spd, TIME);

  // Perturbed physical wave normal from multi-layer flow derivatives.
  float bump_s = warm_bath > .5 ? .95 : .78;
  vec2 grad = vec2(hx - hc, hz - hc) * (bump_s / eps);

  // Outfall / pipe concentric swells & foam.
  float rings = 0.;
  float foam = 0.;
  float shore_foam = 0.;
  float n_foam = texture(paper, uv * .36 + vec2(TIME * .03, -TIME * .14)).r;

  if(warm_bath > .5){
   float bd = length(uv - bath_drop);
   float br = sin(bd * 18. - TIME * 7.2) * exp(-bd * 1.45);
   vec2 bdir = (uv - bath_drop) / max(bd, .001);
   grad += bdir * br * .52;
   rings = max(0., br);
   foam = smoothstep(.52, .10, bd) * (.60 + .40 * n_foam);
  }else{
   // 9 dam outfall splash zones at world x = -400 + (-128..128 step 32), z = 1410.8 (active only after Chito's surge line!).
   if(outfall_flow > .005){
    float rel_x = clamp(wp.x + 400., -136., 136.);
    float local_ox = mod(rel_x + 144., 32.) - 16.;
    vec2 to_out = vec2(local_ox, wp.z - 1410.8);
    float od = length(to_out);
    float orip = sin(od * 2.5 - TIME * 4.6 + hc * 3.2) * exp(-od * .085) * outfall_flow;
    grad += (to_out / max(od, .001)) * orip * .28;
    rings = max(0., orip);
    foam = (1. - smoothstep(1.8, 9.2, od + (n_foam - .5) * 3.4)) * (.68 + .32 * n_foam) * outfall_flow;
    // Frothy spill-over lip along the far edge (z ~ 1510.5) & dam wall contact (z ~ 1394.6).
    foam = max(foam, smoothstep(1505.5, 1511.2, wp.z) * (.48 + .52 * n_foam) * outfall_flow);
    foam = max(foam, (1. - smoothstep(1394.2, 1396.2, wp.z)) * (.35 + .45 * n_foam) * outfall_flow);
   }

   // Shoreline contact foam rings around islet (-257, 1445, r=3.55), truss footing (-268, 1448.6),
   // drying-line post (-243, 1437), and submerged stair ramp entry (-250, 1431.5).
   float d_is = abs(length(uv - vec2(-257., 1445.)) - 3.60);
   float f_is = (1. - smoothstep(.04, .72, d_is + (n_foam - .5) * .36)) * (.55 + .45 * sin(TIME * 2.8 - d_is * 9.));
   float d_tr = abs(length(uv - vec2(-268., 1448.6)) - 1.85);
   float f_tr = (1. - smoothstep(.04, .55, d_tr + (n_foam - .5) * .28)) * .65;
   float d_po = abs(length(uv - vec2(-243., 1437.)) - .95);
   float f_po = (1. - smoothstep(.04, .42, d_po + (n_foam - .5) * .22)) * .60;
   vec2 st_box = abs(uv - vec2(-250., 1431.2)) - vec2(2.1, 1.8);
   float d_st = length(max(st_box, vec2(0.))) + min(max(st_box.x, st_box.y), 0.);
   float f_st = (1. - smoothstep(-.2, .55, abs(d_st) + (n_foam - .5) * .28)) * .52;
   shore_foam = clamp(max(max(f_is, f_tr), max(f_po, f_st)), 0., 1.);
   foam = max(foam, shore_foam * .78);
  }

  // === 16-SLOT EXPANDING PHYSICAL FOOTSTEP, WAKE & LANDING SPLASH RIPPLES ===
  float rip_crest = 0.;
  float rip_foam = 0.;
  for(int i = 0; i < 16; i++){
   vec4 rp = ripples[i];
   float str = rp.w;
   if(str <= .005) continue;
   float age = water_clock - rp.z;
   if(age <= .001 || age > 2.65) continue;
   vec2 delta = uv - rp.xy;
   float d2 = dot(delta, delta);
   float max_r = 1.2 + str * 2.9;
   if(d2 > max_r * max_r) continue;
   float d = sqrt(d2);
   float spd_r = mix(1.28, 1.95, clamp((str - .5) * .55, 0., 1.));
   float r0 = .10 + age * spd_r;
   float env = smoothstep(0., .06, age) * exp(-age * mix(1.38, .92, clamp(str * .4, 0., 1.)));
   // Primary expanding crest + softer secondary trailing crest.
   float band1 = exp(-abs(d - r0) * mix(5.2, 3.2, clamp(str * .35, 0., 1.)));
   float wave1 = sin((d - r0) * 16.5) * band1;
   float r2 = max(0., r0 - .34);
   float band2 = exp(-abs(d - r2) * 5.8) * .52;
   float wave2 = sin((d - r2) * 19.0) * band2;
   float total_w = (wave1 + wave2) * env * min(str, 2.2);
   vec2 rdir = delta / max(d, .001);
   // Physically tilt the surface normal so sun glints & sky reflections warp across every ring!
   grad += rdir * total_w * 1.15;
   rip_crest += max(0., total_w) * .95;
   // Frothy white splash ring right on impact (first 0.45s)!
   float impact_f = (1. - smoothstep(0., .48, age)) * exp(-abs(d - (.12 + age * 1.4)) * 6.5) * str;
   rip_foam += impact_f * (.65 + .35 * n_foam);
  }

  // Delicate ankle meniscus shimmer around submerged Chito & Yuuri boots (no flashing bullseye!).
  float meniscus = 0.;
  vec2 dc = uv - chito_foot.xz;
  float inc = (1. - smoothstep(.32, .68, abs(chito_foot.y - wp.y))) * step(-900., chito_foot.y);
  float lc = length(dc);
  if(inc > .01 && lc < 1.15){
   float mc = exp(-abs(lc - .24) * 11.) * (.55 + .45 * sin(lc * 18. - TIME * 4.2)) * inc;
   meniscus += mc;
   grad += (dc / max(lc, .001)) * mc * .38;
  }
  vec2 dy = uv - yuuri_foot.xz;
  float iny = (1. - smoothstep(.32, .68, abs(yuuri_foot.y - wp.y))) * step(-900., yuuri_foot.y);
  float ly = length(dy);
  if(iny > .01 && ly < 1.15){
   float my = exp(-abs(ly - .24) * 11.) * (.55 + .45 * sin(ly * 18. - TIME * 4.0 + 1.7)) * iny;
   meniscus += my;
   grad += (dy / max(ly, .001)) * my * .38;
  }

  // Final perturbed world normal & physical Fresnel + Sun Specular!
  vec3 N = normalize(vec3(-grad.x, 1.0, -grad.y));
  float ndv = clamp(dot(N, view_dir), .02, 1.);
  float fres = clamp(.04 + .96 * pow(1. - ndv, 3.8), 0., .96);

  vec3 half_v = normalize(sdir + view_dir);
  float ndh = max(dot(N, half_v), 0.);
  float spec_sharp = pow(ndh, 110.) * 1.35;
  float spec_broad = pow(ndh, 18.) * .26;
  // Crisp anime diamond sparkles dancing along wave peaks facing the sun.
  float sparkle_mask = smoothstep(.63, .81, hc + rip_crest * .22 + rings * .12);
  float sparkle = (spec_sharp + sparkle_mask * (.22 + .52 * pow(ndh, 8.))) * (.55 + .45 * wash) * day_lit;
  vec3 sun_tint = mix(vec3(.96, .98, 1.), vec3(1., .78, .60), amber * .78);

  // Translucent shallow water absorption color (rich aqua-teal, crystal clear straight down!).
  vec3 deep_col = warm_bath > .5 ? vec3(.14, .45, .49) : vec3(.08, .31, .39);
  vec3 shal_col = warm_bath > .5 ? vec3(.32, .66, .68) : vec3(.21, .53, .60);
  vec3 water_col = mix(deep_col, shal_col, smoothstep(.22, .78, hc));
  water_col = mix(water_col, water_col * .34 + vec3(.04, .10, .15), night * .76);

  // Sky reflection (with subtle vertical horizon gradient).
  vec3 refl_dir = reflect(-view_dir, N);
  vec3 refl_sky = mix(sky_col * .84, sky_col * 1.12, smoothstep(-.05, .55, refl_dir.y));

  vec3 col = mix(water_col, refl_sky, clamp(fres * .78 + .08, 0., .88));
  col += sun_tint * (sparkle * .78 + spec_broad * day_lit);
  // Crisp silver-aqua highlight along expanding footstep ripple crests & ankle meniscus!
  vec3 rip_col = mix(vec3(.82, .95, .98), vec3(.42, .56, .66), night * .72);
  col += rip_col * clamp(rip_crest * .58 + meniscus * .42 + rings * .14, 0., .88);

  float total_foam = clamp(foam + rip_foam * .85 + meniscus * .25, 0., 1.);
  vec3 foam_col = mix(vec3(.90, .97, .99), vec3(.40, .52, .60), night * .72);
  foam_col = mix(foam_col, foam_col * vec3(1.04, .92, .84), amber * .45);
  col = mix(col, foam_col, clamp(total_foam * .84, 0., .90));

  // Crystal clear looking straight down (~0.32..0.44 alpha so submerged caustics, boots & fish pop!),
  // reflective and opaque at grazing distance & frothy foam.
  float alpha = clamp(mix(.33, .84, fres) + total_foam * .46 + clamp(rip_crest, 0., 1.) * .26 + clamp(sparkle, 0., 1.) * .24, .30, .95);
  ALBEDO = clamp(col, vec3(0.), vec3(1.));
  ALPHA = alpha;
 }else if(mode == 1){
  // === VOLUMETRIC FOAMING WATERFALL STREAM (with organic pouring front from pipe mouths!) ===
  float front_mask = 1.;
  float head_foam = 0.;
  if(warm_bath < .5){
   float pipe_idx = floor((wp.x + 416.) / 32.);
   float pipe_lag = fract(sin(pipe_idx * 12.9898 + 4.14) * 43758.5453) * .20;
   float local_front = clamp((outfall_flow * 1.24 - pipe_lag) / .96, 0., 1.);
   if(local_front <= .005) discard;
   front_mask = 1. - smoothstep(max(.001, local_front - .14), local_front + .015, UV.y);
   head_foam = exp(-abs(UV.y - local_front) * 14.) * (1. - smoothstep(.90, 1., local_front)) * .55;
  }
  float spd_v = warm_bath > .5 ? 4.6 : 3.2;
  float scroll_v = UV.y * 4.5 - TIME * spd_v;
  float s1 = texture(paper, vec2(UV.x * 2.8, scroll_v)).r;
  float s2 = texture(paper, vec2(UV.x * 6.4 + .37, scroll_v * 1.75 - TIME * 1.6)).g;
  float s3 = texture(paper, vec2(UV.x * 11.5 - .21, scroll_v * 2.5 - TIME * 2.2)).b;
  float streak = smoothstep(.18, .86, s1 * .48 + s2 * .34 + s3 * .18);
  float edge_soft = smoothstep(0., .22, UV.x) * (1. - smoothstep(.78, 1., UV.x));
  float top_fade = smoothstep(0., .07, UV.y);
  // Ragged organic breakup as water accelerates and dissolves into misty spray at the basin impact.
  float aerate = smoothstep(.40, 1., UV.y) * .66 + smoothstep(.20, 0., UV.y) * .30 + head_foam;
  float rim = pow(1. - clamp(abs(dot(normalize(wn), view_dir)), 0., 1.), 2.2);

  vec3 core_c = mix(vec3(.20, .54, .63), vec3(.44, .75, .82), wash);
  vec3 foam_c = mix(vec3(.88, .96, .99), vec3(.96, .99, 1.), wash);
  vec3 col = mix(core_c, foam_c, clamp(streak * .74 + aerate + rim * .28, 0., 1.));
  col = mix(col, col * .34 + vec3(.05, .13, .19), night * .74);
  col = mix(col, col * vec3(1.06, .91, .81), amber * .52);

  float bot_fade = 1. - smoothstep(.78, 1., UV.y + (s2 - .5) * .16);
  float alpha = clamp((.46 + .44 * streak + aerate * .32) * (.32 + .68 * edge_soft) * bot_fade * top_fade * front_mask, 0., .92);
  if(alpha <= .01) discard;
  ALBEDO = clamp(col, vec3(0.), vec3(1.));
  ALPHA = alpha;
 }else{
  // === CHURNING SPLASH BOIL & EXPANDING FOAM RING AT WATERFALL BASE (zero hard rim!) ===
  if(outfall_flow <= .005) discard;
  vec2 d = UV * 2. - 1.;
  float r = length(d);
  float ang = atan(d.y, d.x);
  float t1 = texture(paper, vec2(ang * .64 + TIME * .16, r * 1.45 - TIME * 1.35)).r;
  float t2 = texture(paper, vec2(ang * 1.25 - TIME * .12, r * 2.3 - TIME * 1.9)).g;
  float turb = t1 * .62 + t2 * .38;
  float boil = smoothstep(.96, .18, r + (turb - .5) * .42) * (.55 + .45 * sin(r * 11. - TIME * 8.2 + turb * 4.5));
  vec3 col = mix(vec3(.88, .97, .99), vec3(.38, .50, .58), night * .72);
  col = mix(col, col * vec3(1.04, .92, .84), amber * .45);
  ALBEDO = col;
  ALPHA = clamp(boil * .82 * (1. - smoothstep(.58, 1., r)) * outfall_flow, 0., .86);
 }
}
