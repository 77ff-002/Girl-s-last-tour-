shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
uniform bool marked=false;
varying vec3 stone;
varying vec2 shift;
void vertex(){
 stone=VERTEX;
 shift=fract(MODEL_MATRIX[3].xz*vec2(.19,.37));
}
float edge(float r){
 float w=clamp(fwidth(r)*.55,.012,.6);
 return 1.-smoothstep(1.-w,1.+w,r);
}
void fragment(){
 vec2 uv=vec2(stone.x+stone.z*.39,stone.y)+shift;
 float grit=texture(paper,uv*1.67).r;
 float wash=texture(paper,uv*.39).g;
 float foot=smoothstep(-.03,.56,stone.y+.19*(wash-.55));
 vec3 col=mix(vec3(.25,.28,.27),vec3(.75,.73,.77),foot)*(.64+.42*grit+.25*wash);
 if(abs(UV.y)>.5){
  // Patches of exposed aggregate and forked hairline cracks in the worn skin.
  float aggregate=texture(paper,(stone.xy+stone.zy*.41)*3.5+shift).b;
  float chip=smoothstep(.32,.69,UV.x+.54*(grit-.52)+.21*(aggregate-.5));
  col=mix(col,vec3(.50,.48,.445)*(.42+1.2*aggregate),chip);
  vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
  NORMAL=normalize(mix(NORMAL,n*sign(dot(n,VIEW)),chip*.85));
  float x=stone.x*sign(UV.y);
  float y=stone.y;
  float offset=.012*sin(31.*y+shift.x*8.)+.005*sin(88.*y+shift.y*6.)+.002*sin(184.*y)+.031*sin(8.*(y-1.45)+shift.y*4.);
  float fault=x-.064-.126*(y-1.45)-offset;
  float crack=edge(abs(fault)/.005)*smoothstep(.42,1.35,y)*(1.-smoothstep(1.47,1.78,y));
  float fork=edge(abs(fault+(1.14-y)*(.24+shift.x*.42))/.0034)*smoothstep(.91,1.02,y)*(1.-smoothstep(1.1,1.16,y));
  float split=edge(abs(x+.03+offset+.26*(y-.6))/.004)*smoothstep(.13,.36,y)*(1.-smoothstep(.64,.85,y));
  col*=1.-.78*max(max(crack,fork),split)*smoothstep(.025,.091,stone.z);
 }
 if(UV.x>1.5)col=vec3(.51,.51,.49)*(.47+grit*.7+wash*.3);
 float chalk=0.;
 if(stone.z>0.085){
  // Shallow eye sockets and a barely visible mouth, all fitted to the curved stone.
  vec2 p=vec2(abs(stone.x)-.078,stone.y-2.122);
  p.y+=p.x*.14;
  float eye=length(p/vec2(.043,.024));
  col=mix(col,vec3(.26,.27,.29),edge(eye));
  col=mix(col,vec3(.86,.855,.81),edge(eye*1.25));
  float pupil=edge(length((p+vec2(.009,.001))/vec2(.018,.021)));
  col=mix(col,vec3(.18,.19,.205),pupil);
  col+=vec3(.37)*edge(length((p-vec2(-.003,.006))/.0046));
  col=mix(col,vec3(.31,.29,.29),edge(length((stone.xy-vec2(.002,2.023))/vec2(.019,.0042))));
  if(marked){
   vec2 q=stone.xy-vec2(0.,.48);
   q.x+=.008*(grit-.5)-q.y*.28;
   float marks=length(vec2((abs(q.x)-.027)/.009,q.y/.086));
   float bar=length(vec2(q.x/.074,(q.y+.012-q.x*.15)/.007));
   chalk=edge(min(marks,bar))*(.65+.4*grit);
   col=mix(col,vec3(1.,.79,.47),chalk);
  }
 }
 ALBEDO=col;
 ROUGHNESS=.96;
 EMISSION=col*.102+vec3(.34,.26,.12)*chalk;
}
