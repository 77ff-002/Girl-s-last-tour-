shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://art/air56.gdshaderinc"
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
uniform vec4 climate=vec4(0.);
uniform vec3 mist_col:source_color=vec3(.738,.878,.943);
uniform float wash=0.;
varying vec3 pos;
varying vec3 axis;
varying float top;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 axis=normalize(mat3(MODEL_MATRIX)*NORMAL);
 top=VERTEX.y+.5;
}
float vapor(vec2 p){
 float a=texture(paper,p*vec2(.00011,.00016)).r;
 float b=texture(paper,p*.00032).g;
 return smoothstep(.25,.72,a*.77+b*.23);
}
void fragment(){
 vec3 ray=pos-CAMERA_POSITION_WORLD;
 float dist=length(ray);
 float k=floor(COLOR.r*8.+.5);
 float t=COLOR.g;
 float amber=climate.x;
 float night=climate.y;
 float haze=climate.z;
 float slit=climate.w;
 bool rim=k>6.5;
 vec2 p=abs(axis.y)>.5?pos.xz:vec2(abs(axis.x)>.5?pos.z:pos.x,pos.y);
 float g=texture(paper,p*vec2(.0027,.0015)).g-.5;
 float light=dot(axis,vec3(-.54,.68,.41));
 float v=.08+.39*t+.38*light+.1*g+.14*top;
 vec2 q=p/vec2(7.,5.8);
 vec2 aa=max(vec2(.001),fwidth(q));
 vec2 win=1.-smoothstep(vec2(.34,.21)-aa,vec2(.34,.21)+aa,abs(fract(q)-.5));
 if(abs(axis.y)>.5){
    if(k<.5)v-=.37;
    vec2 pad=fract(p/vec2(39.,53.));
    v-=.12*step(.59,pad.x)*step(.55,pad.y);
 }else{
    float slots=1.-smoothstep(.5,1.55,max(aa.x,aa.y));
    if(k==1.||k==2.)v-=.22*slots*win.y*(k==1.?win.x:1.);
    if(k==3.)v-=.15*slots*win.x;
    if(k==6.)v-=.09*win.y;
    if(rim)v-=.12+.12*win.y*win.x*slots;
 }
 v=clamp(v,.01,1.);
 vec3 ink=mix(vec3(.039,.126,.19),vec3(.716,.871,.925),v);
 vec3 fog=mix(vec3(.29,.554,.71),vec3(.702,.829,.89),smoothstep(1760.,8680.,dist));
 ink=mix(ink,mix(vec3(.084,.066,.13),vec3(.899,.594,.461),v),amber);
 fog=mix(fog,mix(vec3(.455,.297,.333),vec3(.894,.594,.468),smoothstep(730.,8250.,dist)),amber);
 ink=mix(ink,vec3(.008,.016,.04)+vec3(.066,.115,.17)*v,night);
 fog=mix(fog,vec3(.091,.154,.216),night);
 fog=mix(fog,vec3(.58,.66,.68),haze*.82);
 fog=mix(fog,vec3(.755,.211,.165),slit);
 float z=-pos.y;
 float mist=.14+.87*smoothstep(2130.,9010.,dist)+.17*smoothstep(2070.,4760.,z);
 if(rim)mist=1.-exp(-dist*.00122);
 vec2 hit=CAMERA_POSITION_WORLD.xz+ray.xz*clamp((CAMERA_POSITION_WORLD.y+678.)/max(1.,-ray.y),0.,1.);
 float cloud=vapor(hit)*smoothstep(610.,1100.,z);
 vec2 upper=CAMERA_POSITION_WORLD.xz+ray.xz*clamp((CAMERA_POSITION_WORLD.y+1410.)/max(1.,-ray.y),0.,1.);
 float stripe=vapor(upper*vec2(.5,1.92)+vec2(14.,650.))*smoothstep(1360.,1620.,z);
 cloud=.64*cloud+.5*stripe;
 float inter=vapor(pos.xz+211.)*smoothstep(2300.,3800.,z);
 mist=mix(mist,1.,min(1.,.58*cloud+.38*inter+.84*haze));
 if(!rim)mist=mix(mist,1.,.186+.16*night+.14*smoothstep(3940.,6300.,dist));
 fog+=vec3(.209,.184,.162)*(.72*cloud+.28*inter)*(1.-smoothstep(5000.,8750.,dist))*(1.-night)*(.95-.64*amber);
 // The same cool bounce as the upper concrete, with a lower contrast at depth.
 float elevation=elevation56(ray.y/max(1.,dist),CAMERA_POSITION_WORLD.y);
 vec3 endpoint=depth_air56(horizon56(mist_col,slit),elevation,wash);
 vec3 result=mix(ink,fog,clamp(mist,0.,1.));
 float value=dot(result,vec3(.27,.61,.12));
 vec3 painted=value+vec3(-.128,.032,.102)*smoothstep(.0,.40,value);
 result=mix(result,painted,.65*wash);
 float reach=smoothstep(3720.,8310.,dist);
 // Keep a little cool shadow where distant structures occlude the open sky.
 // Fade the silhouette out again before the far clip.
 float silhouette=smoothstep(3450.,6020.,dist)*(1.-smoothstep(7650.,10650.,dist));
 float shade=(.068*wash+.13*night)*(1.-.7*haze)*(1.-slit);
 result=mix(result,endpoint,reach*(1.-.88*slit));
 result*=1.-shade*silhouette*(1.18-.36*v);
 ALBEDO=result;
}
