shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float wash=0.;
uniform float flow=0.;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
varying vec3 m;
void vertex(){
 vec4 seed=INSTANCE_CUSTOM;
 float plume=seed.w;
 float life=fract(seed.z+TIME*mix(1.12,.27,plume)*(.68+.55*seed.x));
 float angle=seed.y*6.283185;
 vec3 dir=vec3(cos(angle),0.,sin(angle));
 float radius=mix(2.1,5.8,seed.x);
 vec3 p=MODEL_MATRIX[3].xyz+dir*(radius+life*mix(5.7,2.9,plume));
 p.y+=mix(4.*life*(1.-life)*(.67+3.1*seed.x),.3+life*(2.+3.*seed.y),plume);
 float scale=mix(.056+seed.x*.125,(5.+4.*seed.y)*(1.+.56*life),plume);
 vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz;
 v.xy+=VERTEX.xy*scale*vec2(1.,mix(1.36,.81,plume));
 POSITION=PROJECTION_MATRIX*vec4(v,1.);
 m=vec3(plume,seed.z,sin(life*3.14159)*mix(.44,1.,wash)*(1.-smoothstep(185.,354.,-v.z))*smoothstep(.2,4.,-v.z));
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float fade=1.-smoothstep(.0,1.,dot(uv,uv));
 float wisps=texture(paper,uv*.27+vec2(m.y,TIME*.08)).g;
 ALBEDO=mix(vec3(.96,.996,1.),vec3(.71,.935,.96),m.x);
 ALPHA=m.z*fade*mix(.94,.13+.37*wisps,m.x)*flow;
}
