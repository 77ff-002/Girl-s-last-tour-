shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap;
uniform vec4 form;
vec3 fold(vec2 st){
 float u=st.x-.5;
 float t=st.y;
 float gust=sin(TIME*1.8+form.w-2.4*t);
 float pleat=sin(u*13.3+form.w+.67*gust+2.8*t);
 float y=t*form.y;
 float angle=.66+.37*gust+.21*sin(TIME*3.44+form.w*2.6-4.6*t+u);
 return vec3(form.x*u*(1.-.11*t*t)+.258*t*t,-y*cos(angle)+t*.044*pleat,-y*sin(angle)+.083*pleat*t);
}
void vertex(){
 VERTEX=fold(UV);
 NORMAL=normalize(cross(fold(UV+vec2(0.,.01))-VERTEX,fold(UV+vec2(.01,0.))-VERTEX));
}
void fragment(){
 float x=abs(UV.x-.5);
 if(form.z<.5 && ((x>.295 && UV.y>.39)||(x>.3+.89*UV.y)||(x<.113 && UV.y<.086)))discard;
 if(form.z>1.5 && x<.083*smoothstep(.23,.99,UV.y))discard;
 vec3 olive=mix(vec3(.109,.156,.105),vec3(.176,.242,.163),sin(form.w)*.5+.5);
 vec3 fabric=form.z>.5 && form.z<1.5?vec3(.87,.88,.796):olive;
 if(!FRONT_FACING)NORMAL=-NORMAL;
 ALBEDO=fabric*(.94+.06*sin(UV.x*36.)-.21*step(.957,UV.y));
 ROUGHNESS=.99;
}
