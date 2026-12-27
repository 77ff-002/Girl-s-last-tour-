shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D scene:hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform sampler2D depth_map:hint_depth_texture,filter_nearest,repeat_disable;
uniform sampler2D paper:repeat_enable,filter_linear;
uniform vec2 sun_uv;
uniform float sun_radius;
uniform vec2 clip=vec2(.075,3400.);
uniform float wash=0.;
uniform float basin=0.;
uniform float slit=0.;
uniform vec2 disc;
uniform bool mono=false;
uniform bool night=false;
uniform float shelter=0.;
uniform vec3 mist_col=vec3(.865,.942,.962);
uniform float cam_y=150.;
uniform float weather_haze=0.;
uniform float blizzard=0.;
uniform float camp_glow=0.;
uniform float blizzard_gust=.5;
const vec3 L=vec3(.27,.61,.12);
float z(vec2 uv){return textureLod(depth_map,uv,0.).r+clip.x/clip.y;}
float tone(vec2 uv){return dot(textureLod(scene,uv,0.).rgb,L);}
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 px=1./VIEWPORT_SIZE;
 vec2 x=vec2(px.x,0.),y=vec2(0.,px.y);
 float d=z(uv);
 float delta=(abs(z(uv+x)+z(uv-x)-2.*d)+abs(z(uv+y)+z(uv-y)-2.*d))/d;
 float outline=smoothstep(.022,.19,delta);
 vec3 raw=textureLod(scene,uv,0.).rgb;
 float val=dot(raw,L);
 float mark=abs(tone(uv+x)+tone(uv-x)+tone(uv+y)+tone(uv-y)-4.*val);
 float ink=max(outline,.65*smoothstep(.11,.44,mark));
 vec3 veil=textureLod(scene,uv,3.4).rgb;
 vec3 fiber=texture(paper,FRAGCOORD.xy/1024.).rgb-.5;
 float distance_m=clip.x/d;
 // Paired, depth-relative contact shading. Equal slopes cancel on flat walls.
 float cavity=0.;
 for(int i=0;i<4;i++){
  float a=float(i)*.785398;
  vec2 ray=px*vec2(cos(a),sin(a))*clamp(112./(distance_m+1.),2.5,18.);
  vec2 q=vec2(z(uv+ray),z(uv-ray))/d-1.;
  float curv=clamp(q.x+q.y,0.,.09);
  cavity+=curv*(1.-smoothstep(.22,.99,max(abs(q.x),abs(q.y))));
 }
 cavity*=1.-smoothstep(52.,240.,distance_m);
 float luminous=smoothstep(.55,.92,val)*smoothstep(.025,.21,val-dot(veil,L));
 ink*=(1.-luminous)*(1.-.69*smoothstep(75.,650.,distance_m))*(1.-smoothstep(650.,1400.,distance_m));
 ink*=1.-shelter*(.15+.80*smoothstep(5.,23.,distance_m));
 float b=clamp(val+(night?.115:.02)+.23*(val-dot(veil,L)),.0,1.);
 float grain=.043*fiber.r+.068*fiber.b;
 vec2 pos=FRAGCOORD.xy/max(1.,VIEWPORT_SIZE.y/900.);
 vec2 cell=mat2(vec2(.894,.447),vec2(-.447,.894))*pos/5.4;
 float dotdist=length(fract(cell)-.5);
 float dots=1.-smoothstep(.08,.32,dotdist+b*.31-.16);
 float hatch=1.-smoothstep(.06,.23,abs(fract((pos.x-pos.y*.54)/6.+fiber.r*.23)-.5));
 float mid=smoothstep(.08,.33,b)*(1.-smoothstep(.61,.92,b));
 vec3 c;
 if(mono){
  float t=clamp((b-.08)*1.26,0.,1.);
  t=mix(t,floor(t*7.+.5)/7.,.38);
  t+=mid*(.074-.28*dots)-.083*hatch*(1.-smoothstep(.17,.5,b));
  t=mix(t,.025,ink*.89);
  c=vec3(.043+.917*t+grain);
 }else{
  float night_sky=night?(1.-smoothstep(clip.x/clip.y*1.008,clip.x/clip.y*1.05,d)):0.;
  c=mix(raw,vec3(val),.21*(1.-night_sky*.82));
  c+=vec3(.021,.032,.042)*(1.-smoothstep(.05,.45,val))*(1.-night_sky*.88);
  c+=.15*(raw-veil)*(1.-night_sky*.45)+.18*max(veil-.64,vec3(.0));
  float world=smoothstep(2.5,8.,distance_m)*(1.-shelter);
  vec3 cold=vec3(.76,.90,1.01);
  vec3 curve=(c-.265)*1.16+.259;
  curve*=mix(cold,vec3(1.012,1.004,.95),smoothstep(.1,.71,val));
  curve+=vec3(.013,.019,.025)*(1.-smoothstep(.04,.4,val));
  c=mix(c,curve,world*(night?.34*(1.-night_sky*.85):.85)*(1.-.7*slit));
  c*=1.-cavity*.79*(.42+.58*world);
  c+=vec3(.012,.015,.018)*smoothstep(60.,400.,distance_m)*(1.-night_sky);
  if(night){
   vec3 glow=textureLod(scene,uv,2.).rgb;
   c+=max(glow-mix(.46,.32,night_sky),vec3(0.))*mix(.37,.54,night_sky)+max(veil-mix(.38,.28,night_sky),vec3(0.))*mix(.17,.26,night_sky);
  }
  float paper_k=1.-night_sky*.82;
  c+=(mid*(.005-.019*dots)-.017*hatch*(1.-smoothstep(.13,.44,b)))*paper_k;
  c=mix(c,vec3(.046,.059,.064),ink*.62*(1.-night_sky));
  c+=grain*.49*paper_k;
  vec3 shoulder=max(c-.79,vec3(0.));
  c=c-shoulder+shoulder/(1.+shoulder*2.8);
 }
 // Split the city into warm light, cool reflected light and progressively
 // bluer air. Sky pixels retain their own colour. Do not fog the HUD or faces.
 if(!mono && wash>.001){
  float sky=1.-smoothstep(clip.x/clip.y*1.008,clip.x/clip.y*1.05,d);
  float k=wash*(1.-slit);
  float opaque=1.-sky;
  float r=distance_m*(1.+basin*.38);
  float fg=smoothstep(3.,16.,distance_m);
  float soft=1.-exp(-max(r-5.,0.)*.00435);
  float high=1.-exp(-max(r-70.,0.)*.00154);
  float lit=smoothstep(.42,.88,val);
  float stone=1.-smoothstep(.07,.245,max(raw.r,max(raw.g,raw.b))-min(raw.r,min(raw.g,raw.b)));
  vec3 hue=mix(vec3(.022,.068,.091),vec3(.210,.400,.495),smoothstep(.03,.49,val));
  hue=mix(hue,vec3(.92,.92,.86),smoothstep(.39,.86,val));
  vec3 local=mix(raw*vec3(.966,1.03,1.04),hue,stone*(.22+.56*fg));
  local+=.14*(raw-veil)*(1.-soft);
  local*=1.-cavity*.73;
  vec3 air=mix(vec3(.346,.66,.808),vec3(.679,.891,.97),high);
  float veil_amt=(.73*soft+.14*high)*(1.-.46*lit);
  vec3 light=mix(local,air,veil_amt);
  float haze=smoothstep(54.,490.,r);
  float glints=smoothstep(.45,1.,val);
  light=mix(light,mix(vec3(.421,.663,.804),vec3(.70,.884,.935),glints),haze*.37);
  vec3 bright=max(light-.76,vec3(0.));
  light-=bright-bright/(1.+bright*1.9);
  light+=vec3(.034,.051,.051)*soft;
  float contour=ink*(1.-.86*soft)*(1.-.8*lit);
  light=mix(light,vec3(.05,.115,.136),contour*.44);
  vec3 spread=textureLod(scene,uv,4.6).rgb;
  light+=(max(spread-.64,vec3(0.))*.09+max(veil-.76,vec3(0.))*.11)*(1.-.82*haze);
  light=mix(light,vec3(.60,.77,.85),.19*haze);
  // Seamless atmospheric horizon mist dissolve so far ocean/terrain blends smoothly into the layered skyline!
  vec3 viewray=vec3((uv*2.-1.)/vec2(PROJECTION_MATRIX[0][0],PROJECTION_MATRIX[1][1]),-1.);
  vec3 worldray=normalize(mat3(INV_VIEW_MATRIX)*viewray);
  float base_y=-clamp(cam_y/14000.,0.,.082);
  float ray_u=atan(worldray.x,worldray.z)/6.2831853+.5;
  float mw=textureLod(paper,vec2(ray_u*8.,(worldray.y-base_y)*5.+.3),1.).r;
  float far_dissolve=smoothstep(1100.,5200.,distance_m);
  float horizon_band=smoothstep(480.,2200.,distance_m)*exp(-pow((worldray.y-base_y)/(.044+.024*mw),2.))*(.68+.32*mw);
  float mist_blend=clamp(max(far_dissolve,horizon_band),0.,1.)*opaque*(1.-shelter);
  light=mix(light,mist_col,mist_blend);
  // Soft shafts cut through the damp air between the overhead decks.
  // Project three samples towards the opening in world space, not screen UVs.
  if(basin>.001){
   float shafts=0.;
   for(int i=0;i<3;i++){
    float t=min(190.,distance_m)*(.32+.26*float(i));
    vec3 sample_pos=CAMERA_POSITION_WORLD+worldray*t;
    vec2 projected=sample_pos.xz-sample_pos.y*vec2(.61,.82);
    vec2 at=projected*vec2(.006,.004);
    float penumbra=textureLod(paper,at,2.5).r;
    float gap=smoothstep(.42,.716,penumbra);
    shafts+=gap*gap*.333;
   }
   float beams=shafts*smoothstep(5.,75.,distance_m);
   float near_water=1.-smoothstep(2.,47.,abs(CAMERA_POSITION_WORLD.y-122.));
   light+=basin*near_water*(beams*vec3(.16,.174,.168)+vec3(.026,.042,.033)*soft);
  }
  light=mix(light,raw,sky);
  // Soft milky mist veil right along the waterline seam (never covers the distant skyline above!)
  float seam_veil=smoothstep(2800.,7600.,distance_m)*exp(-pow((worldray.y-base_y+.006)/(.013+.008*mw),2.))*(.54+.24*mw)*(1.-shelter);
  light=mix(light,mist_col,seam_veil);
  light=mix(light,raw,.58*(1.-smoothstep(6.,11.,distance_m))*smoothstep(.59,.89,val));
  light+=grain*(.47+.35*opaque)+fiber.g*.021;
  c=mix(c,light,k);
 }
 // Also dissolve far opaque horizon seam smoothly in overcast / dusk / night / mono modes.
 if(wash<.99 && shelter<.95){
  float sky_m=1.-smoothstep(clip.x/clip.y*1.008,clip.x/clip.y*1.05,d);
  float far_m=smoothstep(mix(1600.,480.,weather_haze),mix(7600.,2600.,weather_haze),distance_m)*(1.-sky_m)*(1.-shelter)*(1.-wash*(1.-slit));
  if(far_m>.002){
   vec3 target_m=mono?vec3(dot(mist_col,L)):mix(mist_col,vec3(.86,.24,.18),slit);
   c=mix(c,target_m,far_m*.92);
  }
 }
 // Test the solar disc against foreground depth before adding glare.
 if(sun_radius>0.){
  vec2 offset=(uv-sun_uv)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.)/sun_radius;
  float visibility=0.;
  for(int i=-2;i<=2;i++){
   vec2 sample_uv=sun_uv+vec2(float(i)*sun_radius*.19,0.);
   visibility+=.2*(1.-smoothstep(.000069,.000087,z(sample_uv)));
  }
  float radius=length(offset);
  float glow=.38*exp(-radius*.69)+.11*exp(-radius*.26)+.12*exp(-abs(1.-radius)*4.);
  glow+=.105*exp(-abs(offset.y)*.91-abs(offset.x)*.125)+.078*exp(-radius*.12);
  c+=(mono?vec3(.6):vec3(1.,.62,.48))*glow*visibility;
 }

 if(slit>0.){
  vec2 off=(uv-disc)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.)*abs(1./PROJECTION_MATRIX[1][1])*2.;
  float visible=0.;
  if(disc.x>0. && disc.x<1. && disc.y>0. && disc.y<1.){
   for(int i=-2;i<=2;i++){
    visible+=.2*(1.-smoothstep(.000008,.000017,z(disc+vec2(float(i)*.007,0.))));
   }
  }
  float flare=visible*(.55*exp(-length(off)*6.)+.27*exp(-abs(off.y)*16.-abs(off.x)*4.));
  vec3 toned=c*mix(vec3(.50,.38,.42),vec3(1.),smoothstep(.53,.94,val));
  toned+=vec3(.045,.027,.041)+flare*vec3(1.,.46,.42);
  c=mix(c,mono?vec3(dot(toned,L)):toned,slit);
 }
 if(shelter>.0){
  float range=smoothstep(4.,31.,distance_m);
  vec3 bloom=textureLod(scene,uv,4.7).rgb;
  vec3 base=mix(c,veil,.48*range);
  base=max(vec3(.0),(base-.115)*1.12);
  base+=mix(vec3(.023,.043,.059),vec3(.08,.13,.155),range);
  base+=max(bloom-.57,vec3(.0))*.34;
  if(mono)base=vec3(dot(base,L));
  c=mix(c,base,shelter);
 }
 if(blizzard>.002){
  float bl_l=dot(c,L);
  vec3 cold_c=mix(c,vec3(bl_l)*vec3(.88,.95,1.03),.28*blizzard);
  c=mix(c,cold_c,blizzard);
  // Delicate wind-whipped icy edge frost-veil during strong blizzard gusts (never blocks center view).
  vec2 edge_r=uv-.5;
  float edge_m=smoothstep(.30,.74,length(edge_r));
  float f_noise=texture(paper,uv*2.8+vec2(blizzard_gust*.35,0.)).r;
  float veil_k=edge_m*blizzard*(.16+.14*blizzard_gust)*(.65+.55*f_noise);
  vec3 frost_col=night?vec3(.18,.28,.38):vec3(.74,.83,.90);
  c=mix(c,frost_col,clamp(veil_k,0.,.34));
 }
 vec2 r=uv-.5;
 if(camp_glow>.0 && !mono){
  float pool=1.-smoothstep(.06,.68,length((uv-vec2(.50,.69))*vec2(1.35,.95)));
  c*=mix(vec3(1.),vec3(1.13,.95,.76),camp_glow);
  c+=vec3(.158,.061,.012)*camp_glow*pool;
 }
 c*=mix(.88,.85,mono?0.:wash);
 ALBEDO=clamp(c*(1.-mix(.36,.085,mono?0.:wash)*dot(r,r)),vec3(.01),vec3(1.));
}


