shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec2 center;
uniform bool mono;
uniform float scale;
void fragment(){
 vec2 d=(SCREEN_UV-center)*vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.0);
 float r=length(d)/scale;
 float a=0.38*exp(-r*0.69)+0.11*exp(-r*.26)+.22*exp(-abs(1.0-r)*4.0);
 a+=.105*exp(-abs(d.y)*.91-abs(d.x)*.125)+.078*exp(-r*.12);
 COLOR=vec4((mono?vec3(.6):vec3(1.,.64,.53))*a,1.);
}
