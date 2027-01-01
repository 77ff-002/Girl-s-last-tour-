shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;
uniform float energy;
uniform float seed = 0.0;
float hash21(vec2 p){
 p=fract(p*vec2(123.34,456.21));
 p+=dot(p,p+45.32);
 return fract(p.x*p.y);
}
float vnoise(vec2 p){
 vec2 i=floor(p);
 vec2 f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.,1.)),f.x),f.y);
}
void fragment(){
 vec2 p=UV*2.-1.;
 // Slight horizontal blast stretch along structural shear plane
 vec2 q=vec2(p.x*.84,p.y*1.12);
 float r=length(q);
 float ang=atan(q.y,q.x);
 float rays=.55+.45*vnoise(vec2(ang*4.5+seed,r*3.8));
 float flames=.5+.5*vnoise(q*5.2+vec2(seed*1.7,-seed));
 float ragged=r-(rays-.45)*.34-(flames-.5)*.22;
 float plume=pow(clamp(1.-ragged,0.,1.),2.35);
 float core=exp(-dot(q,q)*22.)*(.78+.32*rays);
 float spark=pow(max(0.,1.-abs(r-.52)*4.2),2.)*smoothstep(.58,.92,rays)*.42;
 vec3 col=mix(vec3(.92,.28,.06),vec3(1.,.72,.28),clamp(plume*1.2,0.,1.));
 col=mix(col,vec3(1.,.96,.82),clamp(core*1.15+spark,0.,1.));
 ALBEDO=col;
 ALPHA=clamp((plume*.82+core*.95+spark)*energy,0.,1.);
}
