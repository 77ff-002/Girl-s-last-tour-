shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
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
uniform vec4 tint:source_color;
uniform int kind;
uniform bool mobile;
uniform bool shoe_run=false;
varying float polish;
uniform bool rain;
varying vec3 p;
varying vec3 n;
uniform float wash=0.;
uniform float sunbeam=0.;
void vertex(){
 polish=0.;
 if(shoe_run){
  float idx=float(INSTANCE_ID);
  polish=.05*(fract(idx*.38197)-.5)+(mod(idx,13.)<.5?.095:0.);
 }
 p=mobile?VERTEX:(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=mobile?NORMAL:MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
 vec3 a=abs(normalize(n));
 bool floor_face=a.y>max(a.x,a.z);
 vec2 q=floor_face?p.xz:vec2(a.x>a.z?p.z:p.x,p.y);
 if(mobile)q*=6.;
 vec3 grain=texture(paper,q*.15).rgb-.5;
 vec3 patchy=texture(paper,q*.023).rgb-.5;
 float streak=texture(paper,q*vec2(.44,.013)).r-.5;
 float patina=smoothstep(.085,.36,streak+.48*patchy.r+grain.g*.25);
 float wear=smoothstep(.16,.32,grain.g+.58*patchy.g);
 vec3 c=tint.rgb;
 ROUGHNESS=.88;
 SPECULAR=.19;
 if(kind==6){
  vec2 sheet=vec2(p.x,p.y+TIME*14.);
  float a1=texture(paper,sheet*vec2(.054,.004)).r;
  float a2=texture(paper,(sheet+vec2(.0,TIME*6.))*vec2(.21,.011)).b;
  float streams=smoothstep(.36,.8,a1*.61+a2*.39);
  float edge=smoothstep(114.,120.4,p.y)+.72*(1.-smoothstep(4.,22.,p.y));
  c=mix(vec3(.16,.36,.39),vec3(.65,.83,.82),streams);
  c=mix(c,vec3(.85,.95,.93),clamp(edge*.68,0.,1.));
 }else if(kind==3 || kind==4){
  vec2 flow=kind==4?vec2(.0,TIME*.35):vec2(TIME*.008,TIME*.018);
  vec2 w=q*vec2(.032,.32);
  float v=texture(paper,w+flow).r+.55*texture(paper,w*.62-flow.yx).g;
  c=mix(c*.83,vec3(.74,.91,.91),smoothstep(.43,1.22,v)*.48);
  c+=smoothstep(1.09,1.13,v)*.31;
  ROUGHNESS=.34;
  SPECULAR=.43;
 }else if(kind==2){
  c*=.985+.13*patchy.r+.09*grain.r;
  c+=vec3(-.08,-.04,.015)*smoothstep(.04,.16,patchy.g+.35*grain.r);
 }else{
  c*=.98+patchy.r*.46+grain.r*.23+grain.b*.095;
  if(kind==0 && !mobile){
   vec2 spacing=floor_face?vec2(3.6,2.4):vec2(3.6,1.8);
   vec2 coord=q+vec2(.87,.13);
   vec2 seam=abs(fract(coord/spacing+.5)-.5)*spacing;
   vec2 fw=max(fwidth(q),vec2(.0001));
   vec2 lines=(1.-smoothstep(vec2(.006),vec2(.012)+fw,seam))*min(vec2(1.),.016/fw);
   float hole=1.-smoothstep(.023,.033+length(fw),length(seam-vec2(.17)));
   c*=1.-.38*max(lines.x,lines.y)-.47*hole*min(1.,.025/length(fw));
   c*=1.-.22*wear;
  }
  if(!floor_face)c*=1.-patina*.26;
  if(kind==1){
   c=mix(c,vec3(.39,.215,.135),(.26*wear+.39*patina)*smoothstep(-.16,.14,patchy.g));
   c+=vec3(.13,.11,.09)*smoothstep(.32,.42,grain.g+grain.b*.45);
   ROUGHNESS=.65;
  }
  if(rain && floor_face){
   float wet=smoothstep(-.07,-.04,patchy.g+grain.r*.24);
   c=mix(c*.78,c*.48+vec3(.16,.21,.24),wet);
   ROUGHNESS=mix(.85,.33,wet);
  }
 }
 if(!mobile && kind==0 && !floor_face){
  float scale=texture(paper,q*vec2(.037,.002)).g;
  float leak=texture(paper,q*vec2(.32,.021)).r;
  c*=.87+.21*scale-.18*smoothstep(.57,.83,leak+.15*grain.r);
 }
 // The upper basin receives the jets before it spills over the crane edge.
 float basin=(1.-smoothstep(155.,178.,abs(p.x+400.)))*step(1393.,p.z)*(1.-smoothstep(1511.,1515.,p.z));
 if(!mobile && basin>.01 && p.y>120.35 && p.y<120.48 && floor_face){
  vec2 u=p.xz;
  float rip=texture(paper,u*vec2(.11,.32)+vec2(.03,-.11)*TIME).g;
  float swell=texture(paper,u*vec2(.021,.16)+vec2(-.04,-.06)*TIME).r;
  float glint=pow(smoothstep(.3,.92,rip*.6+swell*.5),4.);
  float outfall=length(vec2(mod(u.x+416.,32.)-16.,u.y-1412.));
  float froth=1.-smoothstep(2.,8.,outfall-2.*swell);
  float fres=pow(1.-abs(dot(normalize(NORMAL),VIEW)),3.);
  vec3 lake=mix(vec3(.115,.35,.43),vec3(.43,.70,.78),fres)+vec3(.41,.56,.59)*(glint*.54+froth*.68);
  c=mix(c,lake,basin*.92);
  ROUGHNESS=.27;
 }
 float sky_face=smoothstep(.44,.91,(mobile || kind==3 || kind==4 ? 0. : normalize(n).y));
 vec2 field=p.xz*.034;
 vec3 pulp=texture(paper,field).rgb-.5;
 float wetness=climate.x*(.28+.72*sky_face);
 float snowcap=climate.y*access_sky(p)*sky_face*smoothstep(-.38,.16,pulp.g+.27*pulp.r+.15);
 c=mix(c,vec3(dot(c,vec3(.24,.63,.13)))*vec3(.90,.99,1.04),.16);
 c*=1.+.13*pulp.b;
 c*=1.-wetness*.33;
 float pool=smoothstep(.04,.17,pulp.g+.08*pulp.b)*sky_face*wetness;
 c+=vec3(.085,.115,.14)*pool;
 c=mix(c,vec3(.795,.857,.87)+pulp.r*.11,.84*snowcap);

 if(snow_depth>.02 && sky_face>.01 && basin<.01)c=snow_surface(p,c,sky_face*access_sky(p));
 vec3 pos=p;
 float lane=smoothstep(654.,704.,pos.x)*(1.-smoothstep(878.,941.,pos.x))*(1.-smoothstep(.1,2.5,abs(pos.y-540.)));
 float path=abs(pos.z+1180.+.63*pulp.x);
 float shine=(1.-smoothstep(1.,5.,path))*.38+.83*exp(-path*.33);
 EMISSION=vec3(1.,.24,.105)*lane*shine*(.73+.5*pulp.g+.37*pulp.b)*sunbeam;
 ALBEDO=clamp(c+vec3(1.,.86,.64)*polish,vec3(0.),vec3(1.));
 // Reflected sky on the receiving pool and flooded channels. Ripple widths
 // follow the surface, so the highlights stay in place on a camera pan.
 if(wash>.001 && !mobile){
  if(floor_face && abs(p.y-120.605)<.042 && distance(p.xz,vec2(-257.,1445.))<3.59){
   ALBEDO=mix(ALBEDO,vec3(.764,.72,.606)+.095*patchy.r+.118*grain.g,wash);
  }
  float head=(1.-smoothstep(160.,180.,abs(p.x+400.)))*(1.-smoothstep(2.,6.,abs(p.z-1394.)));
  float wall=head*smoothstep(118.,124.,p.y)*(1.-smoothstep(148.,153.,p.y));
  if(kind==0 && !floor_face && wall>0.){
   vec3 mineral=mix(vec3(.048,.18,.255),vec3(.145,.346,.391),.64+patchy.g+.34*grain.r);
   ALBEDO=mix(ALBEDO,mineral,wall*wash*.86);
  }
  if((kind==3 && floor_face) || (basin>.04 && p.y>120.34 && p.y<120.48 && floor_face)){
   vec2 uv=p.xz;
   vec2 phase=vec2(TIME*.023,-TIME*.108);
   float chop=texture(paper,uv*vec2(.062,.32)+phase).r;
   float tide=texture(paper,uv*vec2(.024,.083)-phase*.31).g;
   float flash=texture(paper,uv*vec2(.26,1.8)+phase*2.4+chop*.105).b;
   float peaks=texture(paper,uv*vec2(.84,4.33)+phase*1.61+.2*chop).r;
   float gleam=smoothstep(.63,.717,.53*peaks+.38*flash+.2*chop);
   float reflected=pow(max(0.,1.-abs(sin(uv.x*.81+.11*uv.y+chop*3.))),5.);
   vec2 source=vec2(mod(uv.x+416.,32.)-16.,uv.y-1412.);
   float dist=length(source);
   float rim=sin(dist*4.4-3.3*TIME+chop*4.);
   float foam=(1.-smoothstep(2.,10.,dist+3.*(tide-.5)+rim*.6))*basin;
   float grazing=pow(1.-abs(dot(normalize(NORMAL),VIEW)),3.);
   vec3 lagoon=mix(vec3(.06,.31,.331),vec3(.224,.54,.523),smoothstep(.22,.94,tide+.32*chop));
   lagoon=mix(lagoon,vec3(.6,.875,.945),grazing*.29);
   lagoon+=.084*vec3(.34,1.,.89)*rim*exp(-dist*.08)*basin;
   ALBEDO=mix(ALBEDO,lagoon,.93*wash);
   EMISSION+=wash*(vec3(.012,.034,.036)+vec3(.8,.92,.94)*(gleam*(.56+.7*reflected)+foam*(.36+.52*flash)));
  }else if(kind==4 || kind==6 || (kind==3 && !floor_face)){
   vec2 scroll=vec2(p.x*.38,p.y*.021+TIME*.47);
   float streaks=texture(paper,scroll).r+.41*texture(paper,scroll*vec2(3.3,1.9)).g;
   float mist=1.-smoothstep(121.,130.,p.y);
   vec3 jet=mix(vec3(.069,.345,.41),vec3(.47,.723,.784),smoothstep(.35,.98,streaks));
   ALBEDO=mix(ALBEDO,jet,.89*wash);
   EMISSION+=wash*vec3(.17,.22,.22)*(.25+mist*.8+streaks*.27);
  }
 }
 ROUGHNESS=mix(.91,.24,pool);
 SPECULAR=.12+.46*pool;
}


