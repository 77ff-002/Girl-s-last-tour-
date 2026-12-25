shader_type sky;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
uniform sampler2D pano_near:repeat_enable,filter_linear_mipmap;
uniform sampler2D pano_far:repeat_enable,filter_linear_mipmap;
uniform sampler2D pano_ultra:repeat_enable,filter_linear_mipmap;
uniform vec3 high:source_color;
uniform vec3 low:source_color;
uniform vec3 mist_col:source_color=vec3(.88,.948,.965);
uniform float dusk=0.;
uniform float night=0.;
uniform float haze=0.;
uniform float cam_y=150.;
uniform vec3 cam_pos=vec3(0.,150.,0.);
uniform vec3 sun_dir=vec3(1.,.032,0.);
uniform float sun_strength=-1.;
uniform float wash=0.;
uniform float wind=0.;
uniform float slit=0.;
uniform float meteor_t=-1.;
uniform vec3 meteor_fwd=vec3(-.85,.50,-.15);

// Realistic high-altitude sky-dome shooting star (occluded naturally by city buildings & skyline!).
vec3 sky_meteor(vec2 sp,float mt,float t0,float mdur,vec2 p0,vec2 p1,float tail_len,float w){
 float u=(mt-t0)/mdur;
 if(u<=0. || u>=1.)return vec3(0.);
 float eu=smoothstep(0.,1.,u)*.25+u*.75;
 vec2 head=mix(p0,p1,eu);
 vec2 mdir=normalize(p1-p0);
 float cur_tail=tail_len*smoothstep(0.,.18,u)*(1.-.38*smoothstep(.65,1.,u));
 float vis=smoothstep(0.,.14,u)*(1.-smoothstep(.68,1.,u));
 vec2 rel=sp-head;
 float along=dot(rel,-mdir);
 if(along<-.03 || along>cur_tail+.03)return vec3(0.);
 float s=clamp(1.-along/max(cur_tail,.001),0.,1.);
 vec2 closest=head-mdir*clamp(along,0.,cur_tail);
 float d=length(sp-closest);
 float tw=w*(.18+.82*pow(s,1.45));
 float core=exp(-pow(d/tw,2.0))*pow(s,3.2);
 float halo=exp(-pow(d/(tw*3.6),1.65))*pow(s,1.75);
 float hd=exp(-pow(length(sp-head)/(w*2.1),2.0));
 vec3 col=vec3(.28,.60,1.)*halo*.85+vec3(.78,.91,1.)*core*1.45+vec3(1.,.99,.97)*hd*1.6;
 return col*vis;
}

// Virtual cylindrical ring projection for genuine 3D horizontal + gentle vertical parallax across depth tiers.
vec2 ring_coords(vec3 dir,float R,float v_shift){
 vec2 hdir=dir.xz;
 float hl=length(hdir);
 vec2 hn=hl>.0001?hdir/hl:vec2(0.,1.);
 vec2 p_ring=cam_pos.xz+hn*R;
 float u=atan(p_ring.x,p_ring.y)/TAU+.5;
 float dip=-clamp(cam_pos.y/17500.,0.,.058)-v_shift;
 return vec2(u,dir.y-dip);
}

// Sample a painted 2048x512 RG8 panorama layer with vertical clamp (zero vertical wrap!) and hardware atmospheric blur mip.
vec2 sample_pano(sampler2D tex,vec2 ur,float y_bot,float y_top,float mip){
 float v=1.-(ur.y-y_bot)/(y_top-y_bot);
 if(v<=.002)return vec2(0.);
 if(v>=.998){
  // Below panorama floor: smoothly extend solid base into lower mist!
  vec2 b=textureLod(tex,vec2(ur.x,.992),mip).rg;
  return vec2(b.r*smoothstep(1.35,.99,v),b.g);
 }
 return textureLod(tex,vec2(ur.x,v),mip).rg;
}

// Organic puffy anime cloud-mist bank (NOT flat horizontal stripes — uneven rolling mist plumes like Image 2 & 3!).
float puff_mist(float u,float y,float center_y,float thick,float drift,float freq){
 float n1=texture(paper,vec2(u*freq+drift,y*3.2+.15)).r;
 float n2=texture(paper,vec2(u*freq*2.3-drift*.6,y*6.8+.52)).g;
 float puffs=.62*n1+.38*n2;
 float top_edge=center_y+thick*(.45+.95*puffs);
 float bot_edge=center_y-thick*(.85+.45*n1);
 float m=(1.-smoothstep(top_edge-thick*.55,top_edge+thick*.35,y))*smoothstep(bot_edge-thick*.4,bot_edge+thick*.3,y);
 return clamp(m*(.55+.60*puffs),0.,1.);
}

void sky(){
 vec3 dir=normalize(EYEDIR);
 float h=max(0.,dir.y);
 float u0=atan(dir.x,dir.z)/TAU+.5;
 float base_y=-clamp(cam_y/14000.,0.,.082);
 float rel_y0=dir.y-base_y;

 // 1. Base Sky & Clouds (overcast, dusk, night)
 vec2 uv=dir.xz/(h+.16)*vec2(.074,.22);
 vec3 n=texture(paper,uv+vec2(wind,0.)).rgb;
 float cloud=smoothstep(.45,.78,n.r+.18*(n.g-.5));
 vec3 sky_color=mix(low,high,smoothstep(.0,.56,h));
 vec3 sky=mix(sky_color,low*1.08,cloud*.20*smoothstep(.05,.22,h));
 float r=distance(dir,normalize(sun_dir));
 sky+=(sun_strength<0.?dusk:sun_strength)*(vec3(1.,.41,.14)*exp(-r*9.)+vec3(2.,1.51,1.23)*(1.-smoothstep(.019,.020,r)));

 // 1b. Anime Starry Sky & Milky Way band (active in NIGHT mode!)
 if(night>.01 && dir.y>.01){
  float star_vis=night*(1.-smoothstep(.35,.85,haze))*smoothstep(.02,.20,dir.y);
  // Subtle diagonal Milky Way river across the zenith
  vec3 mw_dir=normalize(vec3(.55,.68,-.48));
  float mw_band=exp(-pow(dot(dir,mw_dir)*4.6,2.));
  vec2 mw_uv=dir.xz/(dir.y+.42)*vec2(.65,.65);
  float mw_cloud=texture(paper,mw_uv+vec2(.12,.34)).r*texture(paper,mw_uv*2.3-vec2(.41,.18)).g;
  sky+=vec3(.13,.19,.30)*mw_band*(.35+1.15*mw_cloud)*star_vis;
  // Two crisp star layers (fine star dust + bright twinkling stars) via spherical grid hashing
  vec2 sph=vec2(atan(dir.x,dir.z)*180./PI,asin(clamp(dir.y,-1.,1.))*180./PI);
  for(int layer=0;layer<2;layer++){
   float scale=layer==0?1.35:0.55;
   vec2 g=sph*scale;
   vec2 id=floor(g);
   vec2 f=fract(g)-.5;
   float h1=fract(sin(dot(id,vec2(127.1,311.7)+float(layer)*53.3))*43758.5453);
   float h2=fract(sin(dot(id,vec2(269.5,183.3)+float(layer)*19.7))*24634.6345);
   float h3=fract(sin(dot(id,vec2(419.2,371.9)+float(layer)*91.1))*19283.4712);
   vec2 jitter=(vec2(h1,h2)-.5)*.68;
   float dist_s=length(f-jitter);
   float thresh=layer==0?.82:.935;
   float present=step(thresh,h3);
   float rad=layer==0?.065:.095;
   float core=exp(-pow(dist_s/rad,2.2));
   float twink=.72+.28*sin(wind*38.+h1*62.8+h2*31.4);
   vec3 tint=mix(vec3(.78,.88,1.),vec3(1.,.92,.76),h2);
   float amp=(layer==0?.95:1.65)*(.45+.75*mw_band);
   sky+=tint*present*core*twink*amp*star_vis;
  }
  // Real 3D sky-dome shooting stars (流星) high above the skyline, strictly behind all city geometry!
  if(meteor_t>=0. && dir.y>.08){
   vec3 mf=normalize(meteor_fwd);
   vec3 mr=normalize(cross(mf,vec3(0.,1.,0.)));
   vec3 mu=normalize(cross(mr,mf));
   float fdot=dot(dir,mf);
   if(fdot>.35){
    vec2 sp=vec2(dot(dir,mr),dot(dir,mu))/fdot;
    float alt_mask=smoothstep(.12,.26,dir.y)*star_vis;
    vec3 ms=vec3(0.);
    ms+=sky_meteor(sp,meteor_t,1.5,1.8,vec2(.22,.23),vec2(-.48,.05),.36,.0021);
    ms+=sky_meteor(sp,meteor_t,3.1,1.6,vec2(.56,.28),vec2(.04,.13),.28,.0019);
    ms+=sky_meteor(sp,meteor_t,4.5,2.2,vec2(.44,-.01),vec2(-.22,-.15),.40,.0027);
    ms+=sky_meteor(sp,meteor_t,6.9,1.7,vec2(.32,.30),vec2(-.28,.14),.28,.0018);
    ms+=sky_meteor(sp,meteor_t,8.6,1.8,vec2(.10,.15),vec2(-.48,-.03),.31,.0020);
    sky+=ms*alt_mask;
   }
  }
 }

 // 2. Clean Serene Anime Daylight Sky (Image 2 & 3: smooth rich cerulean blue -> glowing milky pale horizon!)
 if(wash>.001){
  vec2 plane=dir.xz/(h+.32);
  vec2 at=plane*vec2(.11,.21)+vec2(.28*wind,.17);
  float shape=texture(paper,at*.45).g;
  float plume=texture(paper,at*vec2(1.1,2.0)+.015*shape).r;
  // Gentle soft anime cloud wisps ONLY high in the sky — keeps the horizon clean and dreamy like Image 2!
  float cirrus=smoothstep(.62,.84,shape*.72+plume*.28)*smoothstep(.16,.40,h);
  vec3 zenith=vec3(.22,.52,.83);
  vec3 mid_sky=vec3(.48,.74,.91);
  vec3 low_glow=vec3(.88,.948,.965);
  vec3 blue=mix(low_glow,mid_sky,smoothstep(.02,.24,h));
  blue=mix(blue,zenith,smoothstep(.20,.78,h));
  vec3 cloud_tint=mix(vec3(.88,.95,.99),vec3(1.,1.,.996),smoothstep(.58,.75,plume));
  vec3 day=mix(blue,cloud_tint,.36*cirrus+.018*n.r);
  day+=vec3(.22,.19,.12)*exp(-r*4.2)+vec3(1.34,.88,.58)*(1.-smoothstep(.02,.024,r));
  sky=mix(sky,day,wash);
 }

 // Interlayer red slit sky
 vec3 red=mix(vec3(.95,.095,.13),vec3(.23,.026,.071),smoothstep(.00,.26,h));
 red+=vec3(.19,.057,.022)*cloud+vec3(1.5,.46,.23)*exp(-r*7.);
 red+=vec3(3.,2.4,2.3)*(1.-smoothstep(.057,.059,r));
 sky=mix(sky,red,slit);

 // 3. Seamless Lower Mist & Cloud-Sea Transition (zero hard line at horizon!)
 vec3 horiz_mist=mix(mist_col,vec3(.86,.24,.18),slit);
 vec3 lower_sea=mix(horiz_mist*vec3(.87,.94,.96),horiz_mist*.82,smoothstep(0.,-.35,rel_y0));
 float below_band=1.-smoothstep(-.018,.045,rel_y0);
 sky=mix(sky,mix(horiz_mist,lower_sea,smoothstep(.01,-.22,rel_y0)),below_band);

 // 4. THREE-DEPTH PAINTED ANIME MEGACITY COMPOSITE (Image 2 & Image 3 exact atmospheric hierarchy!)
 // Layer 3: Ultra-Far Colossal Citadels (R=30km, mip=2.1, ghostly pale haze rising high into the sky!)
 //   -> Billowing Cloud-Mist Valley 3-2 ->
 // Layer 2: Far Tiered Industrial City & Viaducts (R=15km, mip=1.0, soft cool misty blue-grey)
 //   -> Bright Milky Mist Bank 2-1 ->
 // Layer 1: Mid-Far Crisp Industrial Skyline, Central Towers, Cranes & X-Trusses (R=7.5km, mip=0.0, rich cool slate!)
 //   -> Fluffy Foreground Waterline / Cloud-Sea Mist Puffs ->
 float city_vis=(1.-smoothstep(.45,.96,haze))*(1.-smoothstep(.30,.54,rel_y0));
 if(city_vis>.005 && rel_y0>-.12){
  vec3 ink_day=vec3(.34,.51,.62);
  vec3 ink_ovc=vec3(.30,.38,.44);
  vec3 ink_dusk=vec3(.39,.24,.32);
  vec3 ink_night=vec3(.05,.10,.17);
  vec3 city_ink=mix(ink_ovc,ink_dusk,dusk);
  city_ink=mix(city_ink,ink_night,night);
  city_ink=mix(city_ink,ink_day,wash*(1.-night)*(1.-dusk));
  city_ink=mix(city_ink,vec3(.23,.05,.07),slit);
  vec3 roof_lit=mix(vec3(.92,.96,.98),vec3(1.,.78,.58),dusk)*(1.-.62*night);
  float grain_tex=texture(paper,vec2(u0*24.,rel_y0*26.)).b-.5;

  // === DEPTH 3 (ULTRA-FAR / 极远巨构): Rare, vast, ghostly misty Image 3 massifs dissolving into the sky! ===
  vec2 ur3=ring_coords(dir,36000.,-.008);
  vec2 s3=sample_pano(pano_ultra,ur3,-.02,.29,1.1);
  if(s3.r>.005){
   // Wispy drifting fog eats softly into the towering upper silhouettes so they dissolve like anime watercolor!
   float wisp3=texture(paper,vec2(u0*5.+wind*.22,ur3.y*5.5+.2)).r;
   float vf3=smoothstep(-.01,.075+.03*wisp3,ur3.y)*(1.-.62*smoothstep(.12,.27,ur3.y));
   float shade3=clamp(s3.g/max(s3.r,.15),.2,.95);
   // Subtle & calm down at water level, slightly richer monumentality when high up in the strata!
   float ultra_k=mix(.16,.24,smoothstep(220.,780.,cam_y))*(1.-.45*haze);
   vec3 col3=mix(horiz_mist,city_ink*(.84+.24*shade3),ultra_k);
   sky=mix(sky,col3+grain_tex*.007,clamp(s3.r*1.08,0.,1.)*vf3*(.68+.32*wisp3)*city_vis);
  }

  // Wide dreamy cloud-mist valley separating Ultra-Far Massifs from Far City (generous negative space!)
  float mv32=puff_mist(u0,rel_y0,.048,.066,wind*.24,3.8);
  sky=mix(sky,horiz_mist,mv32*.56*city_vis);

  // === DEPTH 2 (FAR / 更远远景): Sparse misty tiered industrial clusters ===
  vec2 ur2=ring_coords(dir,18000.,0.);
  vec2 s2=sample_pano(pano_far,ur2,-.018,.185,.55);
  if(s2.r>.005){
   float wisp2=texture(paper,vec2(u0*7.-wind*.18,ur2.y*6.+.4)).g;
   float vf2=smoothstep(-.015,.032+.018*wisp2,ur2.y)*(1.-.32*smoothstep(.10,.18,ur2.y));
   float shade2=clamp(s2.g/max(s2.r,.15),.2,.95);
   vec3 col2=mix(horiz_mist,mix(city_ink*(.72+.34*shade2),roof_lit,smoothstep(.76,.95,shade2)*.26),.35*(1.-.48*haze));
   sky=mix(sky,col2+grain_tex*.011,clamp(s2.r*1.10,0.,1.)*vf2*city_vis);
  }

  // Bright milky mist valley separating Far City from Mid-Far Skyline
  float mv21=puff_mist(u0+.33,rel_y0,.018,.032,-wind*.20,5.5);
  sky=mix(sky,horiz_mist,mv21*.52*city_vis);

  // === DEPTH 1 (MID-FAR / 远景): Delicate, slender, airy Image 2 industrial skyline & fine steel trusses! ===
  vec2 ur1=ring_coords(dir,9000.,.004);
  vec2 s1=sample_pano(pano_near,ur1,-.012,.122,.0);
  if(s1.r>.005){
   float vf1=smoothstep(-.012,.015,ur1.y);
   float shade1=clamp(s1.g/max(s1.r,.15),.2,.95);
   vec3 col1=mix(horiz_mist,mix(city_ink*(.62+.42*shade1),roof_lit,smoothstep(.76,.95,shade1)*.34),.58*(1.-.50*haze));
   sky=mix(sky,col1+grain_tex*.014,clamp(s1.r*1.06,0.,1.)*vf1*city_vis);
  }

  // === FOREGROUND ROLLING MILKY WATERLINE MIST / FLUFFY CLOUD-SEA PUFFS ===
  float base_puff=puff_mist(u0+.61,rel_y0,-.006,.019,wind*.30,7.5);
  float seam_soft=exp(-pow((rel_y0+.004)/.012,2.))*.65;
  float alt_cloud=smoothstep(260.,940.,cam_y)*smoothstep(.030,-.055,rel_y0)*(.42+.32*base_puff);
  sky=mix(sky,horiz_mist,clamp(max(base_puff*.86,seam_soft)+alt_cloud,0.,.94)*(1.-.3*slit));
 }

 COLOR=sky;
}
