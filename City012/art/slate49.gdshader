shader_type canvas_item;
render_mode unshaded;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
// Screen-space grain shared by adjacent sheets. Strokes stay still when the mouse moves.
void fragment(){
 vec2 p=FRAGCOORD.xy;
 float flecks=fract(52.982*fract(dot(floor(p),vec2(.06711056,.00583715))))-.5;
 float broad=texture(grain,p/722.).r-.5;
 float dust=texture(grain,p/vec2(286.,51.)+broad*.084).r-.5;
 float tooth=texture(grain,p/vec2(45.,31.)).g-.5;
 float wash=broad*.039+dust*.039+tooth*.033+flecks*.024;
 float luminance=dot(COLOR.rgb,vec3(.23,.62,.15));
 COLOR.rgb=max(COLOR.rgb+vec3(.91,1.,1.03)*wash,vec3(.008));
 COLOR.a*=1.-smoothstep(.14,.65,luminance)*(.10+.19*flecks);
}
