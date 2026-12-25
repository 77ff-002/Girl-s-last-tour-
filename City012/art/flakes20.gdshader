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
uniform float blizzard=0.;
uniform float use_ground=1.;
uniform vec3 lamp_pos=vec3(0.);
uniform vec3 lamp_dir=vec3(0.,0.,-1.);
uniform float lamp_on=0.;
uniform vec3 forward_axis;
varying float opacity;
varying float seed;
varying float soft;
varying float lamp_glow;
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
   float span=mix(56.,64.,blizzard);
   vec2 wave=rnd.xz*span+wind.xy*(.8+.52*rnd.y+blizzard*.55);
   vec2 local=mod(wave-eye.xz+span*.5,span)-span*.5;
   p.xz=eye.xz+local;
   float dist_l=length(local);
   if(use_ground>.5){
    vec2 grid=(p.xz-anchor.xz)/48.+.5;
    vec4 cell=textureLod(ground,grid,0.);
    float valid=1.-smoothstep(14.,22.,dist_l);
    p.y=cell.r+.09+.25*rnd.y+blizzard*rnd.z*2.4;
    opacity=density*cell.g*cell.b*valid*mix(.15,.22,blizzard)*sin(3.14159*u)*smoothstep(2.,6.,dist_l);
   }else{
    // Swirling horizontal blizzard spindrift curtains across the road even with ground sheet disabled!
    float valid=1.-smoothstep(18.,31.,dist_l);
    p.y=eye.y+mix(-.65,4.2,rnd.y)+sin(time_s*1.8+rnd.w*17.)*.45;
    opacity=density*exposed*valid*.175*sin(3.14159*u)*smoothstep(2.4,7.5,dist_l);
   }
   size=mix(1.21+u*1.4,2.15+u*2.45,blizzard);
  }
  soft=1.;
 }
 vec3 from_lamp=p-lamp_pos;
 float ld=length(from_lamp);
 float lcone=smoothstep(.76,.95,dot(from_lamp/max(ld,.01),normalize(lamp_dir)));
 lamp_glow=lamp_on*lcone*(1.-smoothstep(2.,32.,ld))*(.3+.7*blizzard);
 vec3 vertex=(VIEW_MATRIX*vec4(p,1.)).xyz;
 vec2 off=VERTEX.xy*size;
 if(mode<1.5){
  off.y*=mix(.19,.24,blizzard);
  off.x*=mix(1.98,3.15,blizzard);
 }
 VERTEX=vertex+vec3(off,0.);
 POSITION=PROJECTION_MATRIX*vec4(VERTEX,1.);
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float k=dot(uv,uv);
 float a=1.-smoothstep(.04,.97,k);
 a=mix(sqrt(a),a*a,soft);
 ALBEDO=mix(light_tint,vec3(1.,.90,.72),lamp_glow*.75);
 ALPHA=opacity*a;
}
