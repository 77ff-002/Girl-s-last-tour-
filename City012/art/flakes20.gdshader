shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform vec3 eye;
uniform vec3 anchor;
uniform vec4 wind;
uniform vec3 light_tint;
uniform sampler2D ground : filter_linear,repeat_disable;
uniform float time_s;
uniform float density;
uniform float exposed;
uniform float mode;
uniform vec3 forward_axis;
varying float opacity;
varying float seed;
varying float soft;
void vertex(){
 vec4 rnd=INSTANCE_CUSTOM;
 seed=rnd.w;
 vec3 p=eye;
 float size=0.;
 opacity=0.;
 soft=1.;
 {
  // Small low clouds of windblown powder on the deck, and snow kicked up behind both tracks.
  float u=fract(time_s*(mode>1.5?1.36:.42)+rnd.w);
  if(mode>2.5){
   float span_t=1.61+step(.5,wind.z)*.26;
   float age=mod(time_s+wind.z*1.83,span_t*2.23)/span_t;
   u=clamp(age-.22*rnd.x,0.,1.);
   p=eye+forward_axis*(.147+.24*u)+vec3(u*u*.134,.04*u+.146*u*u,0.);
   p+=(rnd.xyz-.5)*(.024+.114*u);
   size=.046+.236*u;
   opacity=density*.138*smoothstep(.01,.19,u)*(1.-smoothstep(.26,.99,u));
  }else if(mode>1.5){
   vec3 side=cross(forward_axis,vec3(0.,1.,0.));
   p=eye-forward_axis*(.89+u*(.44+abs(wind.z)*.5))+
      side*sign(rnd.x-.5)*(.5+.08*rnd.z+u*rnd.z*.56);
   p.y+=.054+u*.094+sin(u*3.14159)*(.059+.28*rnd.y);
   size=.073+.46*u;
   opacity=.19*density*(1.-smoothstep(.25,.98,u));
  }else{
   vec2 wave=rnd.xz*56.+wind.xy*(.8+.42*rnd.y);
   vec2 local=mod(wave-eye.xz+28.,56.)-28.;
   p.xz=eye.xz+local;
   vec2 grid=(p.xz-anchor.xz)/48.+.5;
   vec4 cell=textureLod(ground,grid,0.);
   float valid=1.-smoothstep(14.,22.,length(local));
   p.y=cell.r+.09+.25*rnd.y;
   opacity=density*cell.g*cell.b*valid*.15*sin(3.14159*u)*smoothstep(2.,6.,length(local));
   size=1.21+u*1.4;
  }
  soft=1.;
 }
 vec3 vertex=(VIEW_MATRIX*vec4(p,1.)).xyz;
 vec2 off=VERTEX.xy*size;
 if(mode<1.5){
  off.y*=.19;
  off.x*=1.98;
 }
 VERTEX=vertex+vec3(off,0.);
 POSITION=PROJECTION_MATRIX*vec4(VERTEX,1.);
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float k=dot(uv,uv);
 float a=1.-smoothstep(.04,.97,k);
 a=mix(sqrt(a),a*a,soft);
 ALBEDO=light_tint;
 ALPHA=opacity*a;
}
