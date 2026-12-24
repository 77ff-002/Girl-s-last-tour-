shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap;
uniform bool city_layer=false;
uniform vec2 climate=vec2(0.);
uniform sampler2D snow_grid:filter_linear,repeat_disable;
uniform vec3 snow_anchor=vec3(0.,-3000.,0.);
float access_sky(vec3 p){
 vec3 d=p-snow_anchor;
 if(abs(d.y)>1.96 || max(abs(d.x),abs(d.z))>24.)return 1.;
 float mask=1.-smoothstep(14.,23.,length(d.xz));
 return mix(1.,textureLod(snow_grid,d.xz/48.+.5,0.).b,mask);
}
uniform sampler2D paper:repeat_enable,filter_linear_mipmap_anisotropic;
#include "res://art/snow24.gdshaderinc"
uniform float sunbeam=0.;
varying vec3 wp;
varying vec3 paint;
varying float kind;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 paint=vec3(floor(UV.x/256.),mod(UV.x,256.),mod(UV.y,256.))/255.;
 kind=floor(UV.y/256.);
 if(city_layer){
  // The city atlas stores plain RGB, while passage geometry uses the extra byte for materials.
  float luma=dot(paint,vec3(.24,.63,.13));
  bool water=distance(paint,vec3(140.,163.,178.)/255.)<.003;
  float value=.036+.471*luma-.027*smoothstep(.76,.98,luma);
  vec3 slate=vec3(.94,1.,1.018)*value+(paint-luma)*.33;
  paint=water ? vec3(.265,.355,.405) : max(slate,vec3(.035));
  kind=water?6.:0.;
 }
}
float line(vec2 p,vec2 m){
 vec2 fw=fwidth(p);
 vec2 gap=abs(fract(p+.5)-.5);
 vec2 l=(1.-smoothstep(vec2(.0),m+fw,gap))*min(vec2(1.),m/max(fw,vec2(.00001)));
 return max(l.x,l.y);
}
void fragment(){
 vec3 f=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 NORMAL=dot(f,VIEW)<0.?-f:f;
 vec3 n=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
 vec3 a=abs(n);
 bool flatland=a.y>max(a.x,a.z);
 vec2 q=flatland?wp.xz:(a.x>a.z?wp.zy:wp.xy);
 vec3 blot=texture(paper,q*.038).rgb-.5;
 vec3 dirt=texture(paper,q*.23).rgb-.5;
 vec3 dust=texture(paper,q*1.4).rgb-.5;
 float stains=texture(paper,q*vec2(.33,.011)).r;
 float road=step(.5,kind)*(1.-step(1.5,kind))+step(4.5,kind)*(1.-step(5.5,kind));
 float ice=step(1.5,kind)*(1.-step(2.5,kind));
 float rust=step(2.5,kind)*(1.-step(3.5,kind));
 float bulb=step(3.5,kind)*(1.-step(4.5,kind));
 vec3 col=paint*(.965+.37*blot.g+.43*dirt.r+.23*dust.b);
 vec2 uv=(q+.065*dirt.xy+.16*blot.xy)/vec2(3.77,2.72);
 float seams=line(uv,vec2(.007));
 float wear=smoothstep(.075,.37,dirt.b+.45*blot.r+.52*dust.g);
 col=mix(col,vec3(.39,.24,.16),wear*(.14+rust*.39));
 col*=1.-.26*seams*(1.-ice)*(.33+.67*road);
 if(flatland){
  col*=1.-.29*smoothstep(.14,.31,blot.g+.44*dirt.g+.19*dust.b);
  float fringe=abs(fract(q.y*.27+.05*blot.g)-.5);
  col*=1.-road*.12*(1.-smoothstep(.001,.008+fwidth(fringe),fringe));
 }else{
  col*=1.-.28*smoothstep(.52,.88,stains+.2*dirt.b);
  col-=.032*smoothstep(.46,.74,stains);
 }
 if(city_layer && kind<5.5){
  // Broad stains survive mip filtering on industrial facades viewed from the other tier.
  vec3 mottle=texture(paper,q*vec2(.006,.009)).rgb-.5;
  float runoff=texture(paper,q*vec2(.054,.0027)).g-.5;
  col*=1.+.27*mottle.g+.09*mottle.r;
  vec2 bays=(q+.18*blot.xy)/vec2(13.6,flatland?9.8:5.4);
  float joints=line(bays,vec2(.004,.010));
  col*=1.-.22*joints;
  if(!flatland){
   col*=1.-.205*smoothstep(.03,.35,runoff+.55*mottle.b);
   // Keep a quiet shadow plane on the return walls, even outside the shadow cascade.
   col*=.97-.17*a.x;
  }else col*=.92;
 }
 // Formwork joints, mineral leaching below joints, and recessed tie holes.
 if(!flatland && bulb<.5 && kind<6.5){
  vec2 metre=q/vec2(2.42,1.21);
  vec2 fw=max(fwidth(q),vec2(.0001));
  vec2 uv2=fract(metre+.5)-.5;
  vec2 a2=abs(uv2)*vec2(2.42,1.21);
  float tie=length(abs(a2-vec2(.19,.16)));
  float k=1.-smoothstep(.022,.031+length(fw),tie);
  float joint=1.-smoothstep(.005,.019+length(fw),min(a2.x,a2.y));
  float wetline=texture(paper,vec2(q.x*.26,q.y*.015)).r;
  float stream=smoothstep(.53,.88,wetline+dirt.b*.17)*smoothstep(.03,.46,uv2.y+.5);
  float frame=texture(paper,(floor(metre+.5)+.5)*.013).g;
  col*=.89+frame*.22-.21*stream;
  col*=1.-(.48*k+.23*joint)*min(1.,.037/length(fw));
  col*=.96;
 }
 if(kind>6.5){
  // Chalk on the upper edges of housings. Deep green shadows under the inspection galleries.
  float grazing=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
  col*=1.02+.14*n.y+.09*dirt.g;
  col+=vec3(.062,.071,.073)*grazing;
  col=mix(col,vec3(.34,.213,.16),smoothstep(.27,.54,dirt.g+.43*blot.r)*.41);
 }
 if(n.y<-.63)col*=.62;
 float cap=smoothstep(.51,.94,n.y);
 float snow=max(climate.y*access_sky(wp)*cap*smoothstep(-.24,.13,blot.r+.4*dirt.g+.08),ice*.94);
 float wet=max(climate.x,.47*step(4.5,kind)*(1.-step(5.5,kind)));
 float pool=smoothstep(.034,.17,blot.b+.11*dirt.g)*cap*wet;
 col*=1.-wet*.28;
 col+=vec3(.13,.19,.23)*pool;
 col=mix(col,vec3(.72,.81,.86)+.095*blot.g+.079*dirt.g+.051*dust.r,snow*.9);
 if(snow_depth>.02 && cap>.01)col=snow_surface(wp,col,cap*access_sky(wp));
 ALBEDO=clamp(col,vec3(.015),vec3(.94));
 EMISSION=bulb*paint*1.27;
 if(sunbeam>.001){
  // Preserve the east-facing slit of light across the original street.
  vec3 pulp=texture(paper,wp.xz*.034).rgb-.5;
  float lane=smoothstep(654.,704.,wp.x)*(1.-smoothstep(878.,941.,wp.x))*(1.-smoothstep(.1,2.5,abs(wp.y-540.)));
  float path=abs(wp.z+1180.+.63*pulp.x);
  float shine=(1.-smoothstep(1.,5.,path))*.38+.83*exp(-path*.33);
  EMISSION=vec3(1.,.24,.105)*lane*shine*(.58+.61*pulp.g+.45*pulp.b)*sunbeam;
 }
 ROUGHNESS=mix(kind>6.5?.72:.92,.2,pool);
 SPECULAR=.15+.39*pool;
}
