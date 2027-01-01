shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
// The concrete piers and spandrels are real geometry. One recessed pane per
// elevation carries the fine sashwork, missing lights and mineral streaks.
uniform sampler2D paper : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
float bar(float coord,float w){
 float fw=max(.0001,fwidth(coord));
 return (1.-smoothstep(.0,w+fw,abs(fract(coord+.5)-.5)))*min(1.,w/fw);
}
void fragment(){
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 NORMAL=dot(n,VIEW)<0.?-n:n;
 vec2 id=floor(UV)+UV2.y;
 vec2 pane=fract(UV);
 float bay=hash(id);
 float stripe=hash(vec2(id.x,13.));
 float intact=step(.16,bay);
 float haze=texture(paper,vec2(wp.x+wp.z,wp.y)*vec2(.19,.026)).r;
 float moss=texture(paper,wp.xy*.047+wp.zy*.117).r;
 float reflect=.25*stripe+.17*haze+.35*bay+.23*moss;
 vec3 col=mix(vec3(.044,.064,.072),vec3(.216,.281,.302),intact*reflect);
 col+=vec3(.037,.051,.057)*smoothstep(.15,.85,pane.y)*intact;
 col*=.59+.41*smoothstep(.0,.2,1.-pane.y);
 float sash=bar(UV.x,.042);
 float crossbar=bar(UV.y-.66,.022);
 if(UV2.x>1.5){
  sash=max(sash,bar(UV.x*2.,.049)*intact);
  sash=max(sash,crossbar*(.48+.47*intact));
 }else if(UV2.x>.5){
  sash=max(sash,bar(UV.y-.28,.022)*.73);
 }else{
  sash=max(sash,bar(UV.x*2.,.034)*intact);
 }
 float fade=1.-smoothstep(.22,.7,length(fwidth(UV)));
 col=mix(vec3(.139,.18,.191),col,fade);
 col=mix(col,vec3(.39,.42,.411)*(.69+.39*haze),sash*fade);
 ALBEDO=col*(.82+.25*haze);
 ROUGHNESS=.83;
 SPECULAR=.1;
}
