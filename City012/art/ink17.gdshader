shader_type spatial;
render_mode unshaded,cull_front;
void vertex(){
 vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.);
 vec3 dir=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
 v.xyz+=dir*min(.0033,.00074+.00081*abs(v.z));
 POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
 ALBEDO=vec3(.091,.082,.096);
}
