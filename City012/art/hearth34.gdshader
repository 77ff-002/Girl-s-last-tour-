shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float seed=0.;
float noise2(vec2 v){
 vec2 p=floor(v), f=fract(v);
 f=f*f*(3.-2.*f);
 vec4 h=fract(sin(vec4(dot(p,vec2(41.,7.)))+vec4(0.,41.,7.,48.))*15731.51);
 return mix(mix(h.x,h.y,f.x),mix(h.z,h.w,f.x),f.y);
}
void fragment(){
 float t=TIME*2.58+seed;
 float h=1.-UV.y;
 float x=UV.x-.5+.061*h*sin(t*3.+h*7.)+.05*h*cos(h*13.-t*2.);
 float n=noise2(vec2(9.*x+seed,h*4.-t));
 float fine=noise2(vec2(21.*x+h*3.,h*7.-2.*t));
 float flame=.83-h-2.4*x*x+.58*(n-.5)+.32*(fine-.5);
 float k=smoothstep(.04,.7,flame);
 ALBEDO=mix(vec3(1.,.205,.018),vec3(1.,.95,.52),k);
 EMISSION=ALBEDO*(.44+k);
 ALPHA=smoothstep(.0,.23,flame)*(1.-smoothstep(.38,.5,abs(x)))*(1.-smoothstep(.75,1.,h))*.78*smoothstep(.09,.39,abs(dot(NORMAL,VIEW)));
}
