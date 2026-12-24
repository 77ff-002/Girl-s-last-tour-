shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform vec3 anchor;
uniform vec4 wind;
uniform vec3 light_tint;
uniform sampler2D ground : filter_linear,repeat_disable;
uniform float time_s;
uniform float density;
uniform float exposed;
varying float opacity;
varying float softness;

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
 vec3 advect=vec3(wind.x,-time_s*(1.14+.14*sin(level*7.7)),wind.y);
 vec3 camera=CAMERA_POSITION_WORLD;
 vec3 key=floor((camera-advect)/cell)+rel;
 vec3 rnd=noise3(key+vec3(193.91,12.04,80.07)*(level+1.));
 vec3 p=(key+rnd)*cell+advect;
 float t=time_s*(.79+.36*rnd.z);
 p+=vec3(sin(t+19.*rnd.z)*.31,.28*sin(t*.72+rnd.x*23.),cos(t*1.27+16.*rnd.x)*.25);
 vec3 delta=p-camera;
 float r=length(delta);
 float shell=r/cell;
 // A cell is completely transparent before the draw window can reassign it.
 float alpha=1.-smoothstep(6.05,8.5,shell);
 float near_fade=smoothstep(.18,1.08,r);
 float size=mix(.014,.057,rnd.x*rnd.x)+min(.034,level*.014);
 float energy=min(1.,pow(94./max(1.,r),1.27));
 size=max(size,r*(.0014+.00105*rnd.y));
 vec2 grid=(p.xz-anchor.xz)/48.+.5;
 float valid=1.-smoothstep(.31,.48,length(grid-.5));
 float cover=mix(1.,exposed,1.-smoothstep(4.,22.,r));
 float deck=1.;
 if(valid>0.){
  vec4 g=textureLod(ground,grid,0.);
  cover=mix(cover,g.b,valid);
  deck=mix(1.,smoothstep(-.07,.24,p.y-g.r),valid*g.g);
 }
 softness=1.-smoothstep(.53,2.61,r);
 opacity=alpha*near_fade*density*energy*cover*deck*(.45+.48*rnd.z);
 vec2 off=VERTEX.xy*size*(1.+softness*.58);
 off.y*=1.12+.26*rnd.z;
 off.x-=off.y*.20;
 vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz+vec3(off,0.);
 POSITION=opacity<.001 ? vec4(2.,2.,2.,1.) : PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float a=1.-smoothstep(.03,.97,dot(uv,uv));
 ALBEDO=light_tint;
 ALPHA=opacity*mix(sqrt(a),a*a,softness);
}
