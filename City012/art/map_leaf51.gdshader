shader_type spatial;
render_mode cull_disabled;
uniform vec3 paper : source_color;
uniform float edition;
float hash_cell(vec2 p) {
 return fract(sin(dot(floor(p),vec2(34.73,71.28))+edition)*1789.83);
}
void vertex(){
 // Curled corners and a central fold. The leaves already have rigid wind motion.
 VERTEX.z+=.045*abs(UV.x-.5)+.014*sin(UV.y*6.28+edition+TIME*3.2);
}
void fragment(){
 vec2 uv=UV;
 if(!FRONT_FACING)uv.x=1.-uv.x;
 vec2 p=uv*vec2(11.,8.);
 vec2 inset=abs(uv-.5);
 float border=1.-smoothstep(.005,.012,abs(max(inset.x,inset.y)-.456));
 vec2 q=abs(fract(p)-.5);
 float block=(1.-smoothstep(.29,.38,max(q.x,q.y)))*step(.24,hash_cell(p));
 float mark=1.-smoothstep(.04,.09,abs(p.y-3.5-1.4*sin(p.x*.55+edition)-.7*cos(1.4*p.x)));
 vec3 ink=mix(paper,vec3(.23,.24,.19),.75*border+.34*block);
 ink=mix(ink,vec3(.42,.15,.09),mark*.9);
 float fade=clamp(1.-length(fwidth(uv))*8.,.0,1.);
 ALBEDO=mix(paper,ink,fade*(FRONT_FACING?1.:.32));
 ROUGHNESS=.93;
}
