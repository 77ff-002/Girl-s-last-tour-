shader_type spatial;
render_mode unshaded,cull_back;
uniform vec3 day=vec3(0.);
uniform vec3 light_dir=vec3(.52,.8,.32);
uniform float lid=1.;
uniform float smile=0.;
uniform float joy=0.;
uniform float flush_amount=0.;
uniform float say=0.;
uniform float wind=0.;
uniform float frost=0.;
uniform float lamp_power=1.;
varying vec3 point;
varying vec3 world_normal;
varying vec3 color;
varying flat float paint;
void vertex(){
 point=VERTEX;
 world_normal=MODEL_NORMAL_MATRIX*NORMAL;
 color=COLOR.rgb;
 paint=round(COLOR.a*255.);
}
float ramp(float x,float aa){return 1.-smoothstep(-aa,aa,x);}
float oval(vec2 p,vec2 radii,float aa){
 return ramp((length(p/radii)-1.)*min(radii.x,radii.y),aa);
}
vec3 face(vec3 base,vec2 pos,bool y){
 vec2 s=vec2(abs(pos.x),pos.y);
 float aa=clamp(length(fwidth(pos))*.43,.48,4.);
 vec3 dark=vec3(.16,.102,.108);
 vec3 bright=vec3(1.,.99,.95);
 vec3 paper=base;
 float blush=oval(s-vec2(134.,-78.),vec2(39.,17.),14.+aa);
 paper=mix(paper,vec3(1.,.63,.57),blush*(.24+.30*flush_amount));
 for(int i=0;i<3;i++){
  vec2 q=s-vec2(float(i)*10.+124.,-76.);
  paper=mix(paper,vec3(.8,.43,.38),oval(vec2(q.x-.29*q.y,q.y),vec2(1.1,5.3),aa)*.78);
 }
 vec2 p=s-vec2(y?99.:89.,-22.);
 float x=p.x;
 float brow=53.-(y?.235*x:.009*x*x)+smile*3.;
 paper=mix(paper,y?vec3(.57,.405,.234):dark,oval(vec2(x,p.y-brow),vec2(34.,2.3),aa));
 if(lid<.16){
  float line=p.y-mix(-8.+.011*x*x,6.-.012*x*x,joy);
  paper=mix(paper,dark,oval(vec2(x,line),vec2(41.,4.1),aa));
 }else{
  float upper=y?39.-.29*x:4.+47.*sqrt(max(0.,1.-pow(clamp(x/52.,-1.,1.),2.)));
  float fold=mix(-6.,upper,lid);
  float clip_eye=ramp(p.y-fold,aa);
  vec2 q=vec2(x+(y?1.:3.),p.y);
  float white=y?oval(q-vec2(0.,5.),vec2(38.,56.),aa):oval(q,vec2(49.,45.),aa);
  paper=mix(paper,bright,white*clip_eye);
  if(y){
   vec2 v=vec2((x+2.)*(1.-.0026*p.y),p.y);
   float bounds=max(abs(v.x)-21.,length(vec2(v.x,min(0.,v.y+23.)))-21.);
   float iris=ramp(bounds,aa)*clip_eye;
   vec3 blue=mix(vec3(.28,.75,.79),vec3(.018,.24,.29),smoothstep(-6.,-1.,p.y+.011*x*x));
   blue=mix(blue,vec3(.57,.87,.9),oval(v-vec2(2.,-37.),vec2(20.,13.),aa));
   blue=mix(dark,blue,ramp(bounds+3.,aa));
   paper=mix(paper,blue,iris);
   paper=mix(paper,bright,oval(v-vec2(-sign(pos.x)*17.,-30.),vec2(6.,7.),aa)*clip_eye);
   paper=mix(paper,bright,oval(v-vec2(5.,-38.),vec2(2.8),aa)*clip_eye);
   paper=mix(paper,dark,ramp(abs(p.y-fold)-4.8,aa)*ramp(abs(x)-41.,aa));
  }else{
   vec2 r=q+vec2(3.,1.);
   float iris=oval(r,vec2(36.,40.),aa)*clip_eye;
   vec3 deep=mix(vec3(.075,.085,.122),vec3(.247,.278,.35),smoothstep(17.,38.,-r.y));
   deep=mix(deep,vec3(.47,.53,.64),oval(r+vec2(0.,32.),vec2(19.,6.),aa));
   deep=mix(deep,vec3(.112,.076,.09),1.-oval(r,vec2(32.,36.),aa));
   paper=mix(paper,deep,iris);
   paper=mix(paper,bright,oval(r-vec2(-sign(pos.x)*25.,-21.),vec2(7.,8.),aa)*clip_eye);
   paper=mix(paper,bright,oval(r-vec2(sign(pos.x)*19.,-32.),vec2(3.),aa)*clip_eye);
   vec2 a=vec2(x,p.y-3.);
   float arch=ramp(abs(length(a/vec2(49.,46.))-1.)*49.-3.6,aa)*smoothstep(-22.,15.,a.y);
   paper=mix(paper,dark,arch);
  }
 }
 vec2 lips=vec2(s.x,s.y+132.-(y?.029:.012)*s.x*s.x);
 float width=(y?13.:7.)+3.*smile+joy*5.;
 paper=mix(paper,vec3(.28,.135,.13),oval(lips,vec2(width,2.1+say*10.),aa));
 if(say>.22)paper=mix(paper,vec3(.96,.55,.52),oval(lips+vec2(0.,3.),vec2(width-3.,say*7.),aa));
 return paper;
}
#include "res://art/kanazawa44.gdshaderinc"
void fragment(){
 vec3 n=normalize(world_normal);
 float key=dot(n,normalize(light_dir));
 float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
 float sun=smoothstep(-.24,-.17,key);
 float sky=.5+.5*n.y;
 bool skin=paint==2. || paint==3. || paint==7.;
 vec3 c=color;
 if(paint==7.){
  if(point.z>.06)c=surveyor_face(c,point.xy*1000.);
 }else if(paint==8.)c=surveyor_glass(c,point,normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz)*mat3(MODEL_MATRIX));
 else if(skin && point.z>.06)c=face(c,point.xy*1000.,paint==3.);
 float level=paint==0.?.68+.16*sky+.21*sun:.75+.07*sky+.18*sun;
 if(skin){
  level=.95+.045*sun-.115*smoothstep(.042,.068,point.y);
  if(point.z<.078)level*=.93;
 }else if(paint==4.){
  level=.68+.19*sky+.18*sun;
  level+=smoothstep(.87,.894,key)*.12;
 }else if(paint==5.)level=.98;
 if(paint==0.){
  c*=1.+.012*sin(point.z*442.+sin(point.y*150.))+.012*sin(point.x*837.+sin(point.z*60.));
  level+=.11*smoothstep(.83,.91,edge);
 }
 if(!skin && paint!=6. && frost>.01){
  float speckle=fract(sin(dot(floor(point*118.),vec3(17.72,31.92,67.213)))*373.3);
  float land=smoothstep(.57,.99,n.y);
  c=mix(c,vec3(.754,.815,.856),land*frost*(.17+.36*smoothstep(.71,.95,speckle)));
  c=mix(c,c*vec3(.86,.928,.99),.47*frost);
 }
 c*=level;
 c*=mix(vec3(1.),vec3(.57,.63,.745),day.y);
 c*=mix(vec3(1.),vec3(1.12,.88,.735),day.x);
 c=mix(c,c*vec3(.82,.92,1.),day.z*.5);
 c+=vec3(1.,.475,.213)*day.x*pow(max(0.,key),3.)*.207;
 if(paint==6.)c=mix(vec3(.45,.48,.515),color*1.22,lamp_power);
 float reflected=(1.-smoothstep(10.,76.,distance(CAMERA_POSITION_WORLD,vec3(-257.,122.,1445.))))*(1.-day.x)*(1.-day.y)*(1.-day.z);
 c+=reflected*(skin?.16:.82)*(vec3(.19,.155,.088)*smoothstep(.44,.88,key)+vec3(.123,.252,.268)*pow(edge,3.));
 if(!OUTPUT_IS_SRGB)c=pow(c,vec3(2.2));
 ALBEDO=c;
}
