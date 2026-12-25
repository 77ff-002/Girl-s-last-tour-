shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform vec3 anchor;
uniform vec4 wind;
uniform vec3 light_tint;
uniform sampler2D ground : filter_linear,repeat_disable;
uniform float time_s;
uniform float density;
uniform float exposed;
uniform float blizzard=0.;
uniform float use_ground=1.;
uniform vec3 lamp_pos=vec3(0.);
uniform vec3 lamp_dir=vec3(0.,0.,-1.);
uniform float lamp_on=0.;
varying float opacity;
varying float softness;
varying float lamp_glow;

// World-space lattice. The same advected cell always owns the same flake,
// even after leaving the frame or turning around. Only draw slots are reused.
vec3 noise3(vec3 cell){
 vec3 v=fract(cell*vec3(.1031,.11369,.13787));
 v+=dot(v,v.yzx+19.19);
 return fract((v.xxy+v.yzz)*v.zyx);
}
void vertex(){
 int idx=INSTANCE_ID;
 int band=idx/8000;
 int id=idx-band*8000;
 vec3 rel=vec3(float(id%20),float((id/20)%20),float(id/400))-10.;
 float level=float(band);
 float cell=1.23*pow(2.85,level);
 // Eight independent fields, the coarsest spans the entire city far plane.
 float fall_speed=(1.14+.14*sin(level*7.7))*(1.+blizzard*1.25);
 vec3 advect=vec3(wind.x,-time_s*fall_speed,wind.y);
 vec3 camera=CAMERA_POSITION_WORLD;
 vec3 key=floor((camera-advect)/cell)+rel;
 vec3 rnd=noise3(key+vec3(193.91,12.04,80.07)*(level+1.));
 vec3 p=(key+rnd)*cell+advect;
 float t=time_s*(.79+.36*rnd.z+blizzard*1.35);
 float turb=1.+blizzard*1.35;
 p+=vec3(sin(t+19.*rnd.z)*.31*turb,.28*sin(t*.72+rnd.x*23.)*turb,cos(t*1.27+16.*rnd.x)*.25*turb);
 vec3 delta=p-camera;
 float r=length(delta);
 float shell=r/cell;
 // A cell is completely transparent before the draw window can reassign it.
 float alpha=1.-smoothstep(6.05,8.5,shell);
 float near_fade=smoothstep(mix(.18,.52,blizzard),mix(1.08,1.55,blizzard),r);
 float size=(mix(.014,.057,rnd.x*rnd.x)+min(.034,level*.014))*(1.+blizzard*.28);
 float energy=min(1.,pow(mix(94.,126.,blizzard)/max(1.,r),mix(1.27,1.08,blizzard)));
 size=max(size,r*(.0014+.00105*rnd.y));
 vec2 grid=(p.xz-anchor.xz)/48.+.5;
 float valid=(1.-smoothstep(.31,.48,length(grid-.5)))*use_ground;
 float cover=mix(1.,exposed,1.-smoothstep(4.,22.,r));
 float deck=1.;
 if(valid>.01){
  vec4 g=textureLod(ground,grid,0.);
  cover=mix(cover,g.b,valid);
  deck=mix(1.,smoothstep(-.07,.24,p.y-g.r),valid*g.g);
 }
 // Warm Kettenkrad headlamp volumetric scatter on snow flying through the light cone (Ep.02 04:10!).
 vec3 from_lamp=p-lamp_pos;
 float ld=length(from_lamp);
 float lcone=smoothstep(.76,.96,dot(from_lamp/max(ld,.01),normalize(lamp_dir)));
 lamp_glow=lamp_on*lcone*(1.-smoothstep(2.,34.,ld))*(.35+.65*blizzard);
 softness=1.-smoothstep(.53,2.61,r);
 float bliz_boost=1.+blizzard*(.45+.35*rnd.z);
 opacity=clamp(alpha*near_fade*density*bliz_boost*energy*cover*deck*(.45+.48*rnd.z)+lamp_glow*.24,0.,1.);
 // Stretch flakes diagonally into crisp wind-whipped streaks during a blizzard!
 vec3 w_vel=vec3(max(1.5,wind.w),-fall_speed*1.35,max(.5,wind.w*.28));
 vec2 v_dir=(mat3(VIEW_MATRIX)*w_vel).xy;
 float vl=length(v_dir);
 vec2 streak_ax=vl>.001 ? v_dir/vl : vec2(.85,-.52);
 vec2 perp_ax=vec2(-streak_ax.y,streak_ax.x);
 float stretch=mix(1.,2.6+2.2*rnd.z,blizzard);
 float thin=mix(1.,.58,blizzard);
 vec2 raw_off=VERTEX.xy*size*(1.+softness*.58);
 vec2 calm_off=vec2(raw_off.x-raw_off.y*.20,raw_off.y*(1.12+.26*rnd.z));
 vec2 bliz_off=streak_ax*(raw_off.x*stretch)+perp_ax*(raw_off.y*thin);
 vec2 off=mix(calm_off,bliz_off,blizzard);
 vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz+vec3(off,0.);
 POSITION=opacity<.001 ? vec4(2.,2.,2.,1.) : PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float a=1.-smoothstep(.03,.97,dot(uv,uv));
 vec3 col=mix(light_tint,vec3(1.,.91,.74),lamp_glow*.82);
 ALBEDO=col;
 ALPHA=opacity*mix(sqrt(a),a*a,softness);
}
