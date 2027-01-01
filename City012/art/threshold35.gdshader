shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
uniform bool spill = false;
varying float inside;
void vertex(){
 vec3 eye=CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz;
 float d=-dot(eye,MODEL_MATRIX[2].xyz);
 float offset=abs(dot(eye,MODEL_MATRIX[0].xyz));
 inside=smoothstep(1.5,10.,d)*(1.-smoothstep(24.,40.,d))*(1.-smoothstep(3.4,6.2,offset))*(1.-smoothstep(3.6,5.5,abs(eye.y)));
}
void fragment(){
 vec2 q=abs(UV*2.-1.);
 float edge=1.-smoothstep(.64,1.,max(q.x,q.y));
 ALBEDO=vec3(.87,.927,1.);
 float core=(.42+.48*edge)*smoothstep(.0,.18,1.-UV.y);
 float haze=.38*(1.-smoothstep(.20,.99,length(q)))*smoothstep(.0,.18,1.-UV.y);
 ALPHA=inside*(spill?haze:core);
}
