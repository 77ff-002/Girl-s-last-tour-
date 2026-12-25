shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D paper : repeat_enable, filter_linear;
uniform float reveal_head : hint_range(0.0, 1.0) = 0.0;
uniform float erase_tail : hint_range(0.0, 1.0) = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 1.0;
uniform float boil_step = 0.0;
uniform float total_len = 30.0;
uniform vec3 chalk_col = vec3(0.95, 0.98, 1.0);

varying float v_s;
varying float v_cross;
varying float v_strand;
varying float v_seed;
varying float v_dist;

void vertex(){
 v_s = UV.x;
 v_cross = UV.y * 2.0 - 1.0;
 v_strand = COLOR.g;
 v_seed = COLOR.b;

 vec3 world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
 vec3 tang = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
 float tl = length(tang);
 tang = tl > 0.0001 ? tang / tl : vec3(0.0, 0.0, -1.0);

 vec3 to_cam = CAMERA_POSITION_WORLD - world_p;
 v_dist = length(to_cam);
 vec3 vdir = v_dist > 0.001 ? to_cam / v_dist : vec3(0.0, 0.0, 1.0);

 vec3 side = cross(tang, vdir);
 float sl = length(side);
 side = sl > 0.001 ? side / sl : vec3(1.0, 0.0, 0.0);

 // Keep bottom of the vertical start post anchored; add organic breeze + 4.5 FPS hand-drawn boil along the path.
 float airborne = smoothstep(0.015, 0.11, v_s);
 float sway_x = sin(v_s * 14.0 - TIME * 1.45 + v_seed * 6.283) * 0.032 * airborne;
 float sway_y = cos(v_s * 11.0 - TIME * 1.15 + v_seed * 4.1) * 0.022 * airborne;
 float boil_a = sin(v_s * 55.0 + boil_step * 7.31 + v_strand * 11.0) * 0.014 * (0.35 + 0.65 * airborne);
 float boil_b = cos(v_s * 43.0 - boil_step * 5.17 + v_seed * 9.0) * 0.011 * (0.35 + 0.65 * airborne);

 // Maintain graceful readability at 40-65m down the road without blowing up close to camera.
 float base_w = COLOR.r;
 float far_boost = clamp(v_dist * 0.0034, 0.0, 0.22);
 float w_scale = v_strand > 0.75 ? 2.6 : (v_strand > 0.25 ? 0.68 : 1.0);
 float half_w = base_w + far_boost * w_scale;

 vec3 offset = side * (v_cross * half_w + sway_x + boil_a) + vec3(0.0, sway_y + boil_b, 0.0);
 vec3 final_world = world_p + offset;
 VERTEX = (inverse(MODEL_MATRIX) * vec4(final_world, 1.0)).xyz;
}

void fragment(){
 // Progressive draw-in from start post -> far swirl, then smooth tail-to-head dissolve.
 float head_mask = 1.0 - smoothstep(reveal_head - 0.055, reveal_head + 0.003, v_s);
 float tail_mask = smoothstep(erase_tail - 0.006, erase_tail + 0.085, v_s);
 float vis = head_mask * tail_mask * fade;
 if (vis <= 0.004) {
  discard;
 }

 // Authentic powdery chalk grain using the game's paper texture.
 float arc_m = v_s * total_len;
 vec2 p_uv = vec2(arc_m * 0.42 + boil_step * 0.07, v_cross * 0.35 + v_strand * 0.31);
 float grain = texture(paper, p_uv).r;
 float grain2 = texture(paper, vec2(arc_m * 1.15 - boil_step * 0.11, v_cross * 0.6 + 0.2)).g;
 float tooth = mix(grain, grain2, 0.45);

 float r = abs(v_cross);
 float alpha = 0.0;
 vec3 col = chalk_col;

 if (v_strand > 0.75) {
  // Soft frosty outer halo so white chalk stays legible against both dark ruins and bright snow.
  float halo = exp(-r * r * 3.2) * (0.72 + 0.28 * tooth);
  alpha = halo * 0.24;
  col = mix(vec3(0.84, 0.93, 1.0), chalk_col, 0.55);
 } else if (v_strand > 0.25) {
  // Delicate offset pencil/chalk over-stroke with natural hand-drawn dry-brush gaps.
  float edge = 1.0 - smoothstep(0.18, 0.92, r + (0.52 - tooth) * 0.42);
  float dry = smoothstep(0.26, 0.62, tooth);
  alpha = edge * dry * 0.52;
 } else {
  // Primary chalk ribbon stroke: crisp bright powdery core + rough paper-tooth border.
  float core = 1.0 - smoothstep(0.15, 0.88, r + (0.48 - tooth) * 0.34);
  float powder = 0.68 + 0.32 * smoothstep(0.20, 0.76, tooth);
  alpha = core * powder * 0.93;
 }

 // Gentle glowing chalk drawing tip while actively sketching forward!
 float drawing_now = step(0.005, reveal_head) * (1.0 - smoothstep(0.95, 1.0, reveal_head));
 float tip = exp(-pow((v_s - reveal_head) / 0.024, 2.0)) * drawing_now;
 col = mix(col, vec3(1.0, 0.99, 0.94), clamp(tip * 0.85, 0.0, 1.0));
 alpha = clamp(alpha + tip * (1.0 - r * 0.7) * 0.55, 0.0, 1.0);

 // Soft far-end taper so distant tip dissolves airily into the night air.
 float dist_fade = 1.0 - smoothstep(58.0, 96.0, v_dist);
 ALBEDO = col;
 ALPHA = clamp(alpha * vis * dist_fade, 0.0, 0.96);
}
