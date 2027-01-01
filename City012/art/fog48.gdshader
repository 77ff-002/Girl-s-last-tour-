shader_type canvas_item;
render_mode unshaded;
uniform sampler2D explored : filter_linear_mipmap, repeat_disable;
uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
uniform vec2 start_m;
uniform vec2 span_m;
uniform vec2 origin;
uniform vec2 mask_m;
void fragment(){
 vec2 p=start_m+UV*span_m;
 float n=texture(clouds,p/1350.).r;
 float detail=texture(clouds,p/371.+.16).r;
 float vapor=.73*n+.27*detail;
 vec2 st=(p-origin)/mask_m;
 float inside=step(0.,min(st.x,st.y))*step(max(st.x,st.y),1.);
 float coverage=textureLod(explored,st,2.65).r*inside;
 float rim=textureLod(explored,st,3.65).r*inside;
 float clear=smoothstep(.08,.92,coverage*.78+rim*.22+(.49-detail)*.44);
 clear*=smoothstep(.0,.12,coverage);
 vec3 fog=mix(vec3(.068,.116,.146),vec3(.34,.435,.476),vapor);
 fog+=vec3(.06,.08,.09)*rim;
 COLOR=vec4(fog,1.-clear);
}
