shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap;
uniform sampler2D ground : filter_linear,repeat_disable;

uniform sampler2D paper : filter_linear_mipmap, repeat_enable;
uniform vec3 anchor;
#include "res://art/snow24.gdshaderinc"
uniform vec2 focus;
uniform float depth;
uniform vec3 car;
uniform vec2 axis;
uniform vec3 boot_a;
uniform vec3 boot_b;
varying vec3 wp;
varying vec3 sn;
varying float fringe;
varying float pressure;
varying float drift;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec2 q=wp.xz;
 vec2 uv=(q-anchor.xz)/48.+.5;
 vec4 cell=textureLod(ground,uv,0.);
 vec2 tx=vec2(1./64.,0.);
 vec4 cl=textureLod(ground,uv-tx.xy,0.);
 vec4 cr=textureLod(ground,uv+tx.xy,0.);
 vec4 cd=textureLod(ground,uv-tx.yx,0.);
 vec4 cu=textureLod(ground,uv+tx.yx,0.);
 float hl=(cl.g>.5 && abs(cl.r-cell.r)<.34)?cl.r:cell.r;
 float hr=(cr.g>.5 && abs(cr.r-cell.r)<.34)?cr.r:cell.r;
 float hd=(cd.g>.5 && abs(cd.r-cell.r)<.34)?cd.r:cell.r;
 float hu=(cu.g>.5 && abs(cu.r-cell.r)<.34)?cu.r:cell.r;
 float step_jump=max(max(abs(cl.r-cell.r)*step(.5,cl.g),abs(cr.r-cell.r)*step(.5,cr.g)),
  max(abs(cd.r-cell.r)*step(.5,cd.g),abs(cu.r-cell.r)*step(.5,cu.g)));
 float cliff_fade=1.-smoothstep(.26,.42,step_jump);
 sn=normalize(vec3(hl-hr,1.5,hd-hu));
 pressure=snow_print(wp+vec3(0.,cell.r-anchor.y,0.));
 float edge=1.-smoothstep(12.,22.5,length(q-focus));
 float slope=smoothstep(.74,.995,cell.g);
 fringe=edge*slope*smoothstep(.16,.86,cell.b)*depth*cliff_fade;
 vec3 wind=textureLod(paper,q*vec2(.045,.092),1.).rgb-.5;
 vec3 grit=textureLod(paper,q*.41,0.).rgb-.5;
 drift=smoothstep(-.17,.22,wind.g*.72+grit.r*.27+wind.r*.66);
 float rise=.032+.031*drift+.008*grit.b+.12*(1.-cell.a);
 rise*=smoothstep(.0,.78,fringe);
 float compress=1.-.91*pressure;
 vec2 pa=q-boot_a.xz;
 vec2 pb=q-boot_b.xz;
 rise*=.44+.56*smoothstep(.11,.41,min(length(pa),length(pb)));
 VERTEX.y=cell.r-anchor.y+mix(-.016,rise*compress+.002,smoothstep(.0,.36,fringe));
 wp.y=VERTEX.y+anchor.y;
}
float contact(vec3 pos,vec2 size,vec2 dir){
 vec3 p=wp-pos;
 vec2 q=vec2(dot(p.xz,dir),dot(p.xz,vec2(-dir.y,dir.x)))/size;
 return exp(-dot(q,q)*1.42)*(1.-smoothstep(.38,.9,abs(p.y)));
}
void fragment(){
 vec2 q=wp.xz;
 vec3 wc=cross(dFdx(wp),dFdy(wp));
 float wl=length(wc);
 float flat_mask=wl>.00001?smoothstep(.62,.88,abs(wc.y/wl)):1.;
 float vis=fringe*flat_mask;
 if(vis<.057)discard;
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 vec3 sv=normalize((VIEW_MATRIX*vec4(sn,0.)).xyz);
 sv=dot(sv,VIEW)<0.?-sv:sv;
 vec3 fn=dot(n,VIEW)<0.?-n:n;
 NORMAL=normalize(mix(sv,fn,.20+.25*pressure));
 float track=snow_print(wp);
 float ink=abs(track-pressure);
 float shade=contact(car,vec2(1.76,.83),axis)*.64;
 shade+=.52*(contact(boot_a,vec2(.38,.32),vec2(1.,0.))+contact(boot_b,vec2(.38,.32),vec2(1.,0.)));
 vec3 col=snow_paper(q,drift,track)*(1.-.10*ink*smoothstep(.15,.71,vis));
 col*=1.-min(.72,shade);
 ALBEDO=col;
 ROUGHNESS=.93;
 SPECULAR=.11;
}
