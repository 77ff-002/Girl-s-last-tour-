uniform sampler2D tracks_index : filter_nearest,repeat_disable;
uniform sampler2DArray tracks_tiles : filter_linear,repeat_disable;
uniform float snow_depth=0.;
float snow_print(vec3 point3){
 vec2 loc=point3.xz/16.;
 vec2 tile=floor(loc)+256.;
 if(any(lessThan(tile,vec2(0.))) || any(greaterThanEqual(tile,vec2(512.))))return 0.;
 vec4 page=textureLod(tracks_index,(tile+.5)/512.,0.);
 vec2 entry=page.xy;
 if(page.x<.5 || (page.z>.5 && abs(point3.y-page.w)<abs(point3.y-page.y)))entry=page.zw;
 if(entry.x<.5 || abs(point3.y-entry.y)>8.5)return 0.;
 vec3 uv=vec3(fract(loc),entry.x-1.);
 vec2 value=textureLod(tracks_tiles,uv,0.).rg;
 // Height must not be filtered against a neighbouring empty texel.
 float stored=texelFetch(tracks_tiles,ivec3(ivec2(uv.xy*256.),int(uv.z)),0).g;
 return value.r*(1.-smoothstep(.22,.49,abs(point3.y-entry.y-(stored-.5)*16.)));
}
float snow_wind(vec2 q){
 vec3 wind=textureLod(paper,q*vec2(.045,.092),1.).rgb-.5;
 vec3 grit=textureLod(paper,q*.41,0.).rgb-.5;
 return smoothstep(-.17,.22,wind.g*.72+grit.r*.27+wind.r*.66);
}
vec3 snow_paper(vec2 q,float drift24,float pressure24){
 vec3 grain24=textureLod(paper,q*1.7,0.).rgb-.5;
 vec3 patch24=textureLod(paper,q*.106,0.).rgb-.5;
 vec3 color24=mix(vec3(.697,.776,.817),vec3(.798,.849,.861),drift24);
 color24+=grain24.r*.056+grain24.b*.042+patch24.g*.087;
 return color24*(1.-.38*pressure24);
}
vec3 snow_surface(vec3 pos24,vec3 base24,float sky24){
 float amount=smoothstep(.025,.46,snow_depth*sky24);
 if(amount<.001)return base24;
 return mix(base24,snow_paper(pos24.xz,snow_wind(pos24.xz),snow_print(pos24)),amount);
}
