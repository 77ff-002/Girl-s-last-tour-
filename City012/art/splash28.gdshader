shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
// Lightweight pooled water splash droplets & flat surface splash crowns (gl_compatibility safe).
// INSTANCE_CUSTOM: r = age_norm (0..1), g = kind (0 = droplet, 1 = expanding surface crown), b = seed, a = alpha_scale.

uniform float night = 0.;
uniform float amber = 0.;
uniform float wash = 0.;

varying vec4 cv;

void vertex(){
 cv = INSTANCE_CUSTOM;
 float kind = cv.g;
 if(kind < .5){
  // Camera-facing teardrop / water droplet billboard!
  vec3 world_pos = MODEL_MATRIX[3].xyz;
  float sx = length(MODEL_MATRIX[0].xyz);
  float sy = length(MODEL_MATRIX[1].xyz);
  vec3 view_p = (VIEW_MATRIX * vec4(world_pos, 1.)).xyz;
  view_p.xy += VERTEX.xy * vec2(sx, sy);
  POSITION = PROJECTION_MATRIX * vec4(view_p, 1.);
 }
}

void fragment(){
 float age = cv.r;
 float kind = cv.g;
 float a_scale = cv.a;
 if(a_scale <= .005) discard;

 vec2 p = UV * 2. - 1.;
 float r = length(p);
 float mask = 0.;
 if(kind < .5){
  // Soft luminous water droplet with sparkling core.
  mask = (1. - smoothstep(.18, .96, r)) * (1. - smoothstep(.55, 1., age));
 }else{
  // Rapidly expanding frothy splash crown ring at boot impact.
  float ring_r = mix(.22, .86, age);
  float ring = exp(-abs(r - ring_r) * 9.5) * (1. - smoothstep(.78, 1., r));
  float inner = (1. - smoothstep(.0, .48, r)) * (1. - smoothstep(.0, .45, age)) * .55;
  mask = (ring + inner) * (1. - smoothstep(.52, 1., age));
 }

 vec3 col = mix(vec3(.88, .96, .99), vec3(.96, .99, 1.), wash);
 col = mix(col, vec3(.96, .84, .74), amber * .45);
 col = mix(col, vec3(.36, .48, .58), night * .72);
 ALBEDO = col;
 ALPHA = clamp(mask * a_scale, 0., .90);
}
