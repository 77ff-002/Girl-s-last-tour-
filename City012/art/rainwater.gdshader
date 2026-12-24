shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
uniform float seconds=0.;
uniform float clearing=0.;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*12471.61);}
float rings(vec2 q, float tm){
 vec2 cell=floor(q);
 vec2 delta=fract(q)-.5;
 float phase=fract(tm+hash(cell));
 float dist=length(delta+vec2(hash(cell-2.),hash(cell+7.))*.22-.11);
 float w=max(.007,fwidth(dist)*.75);
 float v=abs(dist-.45*phase);
 return (1.-smoothstep(.002,.006+w,v))*(1.-phase)*min(1.,.019/w);
}
void fragment(){
 vec2 q=wp.xz;
 float t=seconds;
 float coarse=texture(paper,q*.038).g;
 float small=texture(paper,q*vec2(.26,1.9)+vec2(.0,.09)*t).b;
 float eddy=texture(paper,q*vec2(.14,.73)-vec2(.025,.059)*t).r;
 float glow=smoothstep(.43,.85,small*.57+eddy*.43);
 vec3 ray=normalize(wp-CAMERA_POSITION_WORLD);
 float pole=texture(paper,vec2((q.x-ray.x*4.)*.23+eddy*.052,q.y*.01)).g;
 float sky=(.14+.32*(1.-abs(ray.y)))*smoothstep(.12,.9,pole);
 vec3 c=mix(vec3(.068,.105,.128),vec3(.45,.54,.56),coarse*.52+sky);
 c+=vec3(.51,.61,.65)*glow*(.35+sky);
 c+=vec3(.61,.77,.82)*(rings(q*1.61,t*1.63)+rings(q*2.34+1.1,t*1.9)*.75)*(1.-clearing);
 ALBEDO=c+vec3(.13,.10,.08)*clearing;
}
