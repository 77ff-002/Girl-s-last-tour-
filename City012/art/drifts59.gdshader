shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap;
uniform sampler2D paper:filter_linear_mipmap,repeat_enable;
#include "res://art/snow24.gdshaderinc"
uniform vec3 car=vec3(0.,-3000.,0.);
uniform vec3 boot_a=vec3(0.,-3000.,0.);
uniform vec3 boot_b=vec3(0.,-3000.,0.);
uniform vec2 axis=vec2(0.,1.);
varying vec3 floor_point;
varying float thickness;
varying float occlusion;
varying float pressure;

float contact(vec3 p,vec2 size,vec2 dir){
 vec2 q=vec2(dot(p.xz,dir),dot(p.xz,vec2(-dir.y,dir.x)))/size;
 return exp(-dot(q,q)*1.45)*(1.-smoothstep(.36,.95,abs(p.y)));
}
void vertex(){
 floor_point=VERTEX;
 thickness=UV.x;
 occlusion=UV.y;
 pressure=snow_print(floor_point);
 float snow=thickness;
 if(snow>0.){
  vec3 dc=floor_point-car;
  float vehicle=contact(dc,vec2(2.05,.99),axis);
  float foot=max(contact(floor_point-boot_a,vec2(.49,.46),axis),contact(floor_point-boot_b,vec2(.49,.46),axis));
  float squeeze=max(pressure*.78,max(foot*.60,vehicle*.67));
  snow=mix(snow,min(.009,snow),squeeze);
 }
 VERTEX.y+=snow;
}
void fragment(){
 vec2 q=floor_point.xz;
 // Clear the steel hatch including its open lid and ladder entrance.
 if(floor_point.y>691. && (distance(q,vec2(331.,-1239.))<1.33 || distance(q,vec2(328.17,-1239.))<1.14))discard;
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 n=dot(n,VIEW)<0.?-n:n;
 vec3 dust=texture(paper,q*vec2(.86,1.43)).rgb-.5;
 vec3 cloud=texture(paper,q*vec2(.034,.078)).rgb-.5;
 float tr=snow_print(floor_point);
 float drift=clamp(.45+cloud.g+.25*cloud.r+.8*thickness,0.,1.);
 vec3 color=snow_paper(q,drift,.61*tr);
 // A narrow cool shadow in the rut and a raised lip that catches the light.
 float bevel=clamp(dFdx(tr)*2.8-dFdy(tr)*2.1,-.115,.105);
 color+=vec3(bevel)+vec3(-.029,.01,.032)*tr;
 color=mix(color,vec3(.45,.55,.63),.35*(1.-smoothstep(.0,.047,thickness)));
 float ridge=length(vec2(dFdx(tr),dFdy(tr)));
 float shade=.60*contact(floor_point-car,vec2(1.86,.89),axis);
 shade+=.48*(contact(floor_point-boot_a,vec2(.42,.34),axis)+contact(floor_point-boot_b,vec2(.42,.34),axis));
 color*=1.-min(.72,shade)-occlusion-.035*abs(pressure-tr);
 color+=.043*dust.g+.06*min(1.,ridge);
 vec3 bump=mat3(VIEW_MATRIX)*vec3(dust.r,.0,dust.b);
 vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 NORMAL=normalize(mix(n,up,.42)+bump*.095);
 ALBEDO=clamp(color,.02,.96);
 ROUGHNESS=.94;
 SPECULAR=.12;
}
