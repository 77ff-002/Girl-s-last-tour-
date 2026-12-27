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
 float eu=smoothstep(0.,1.,u)*.22+u*.78;
 vec2 head=mix(p0,p1,eu);
 vec2 mdir=normalize(p1-p0);
 float cur_tail=tail_len*smoothstep(0.,.16,u)*(1.-.36*smoothstep(.62,1.,u));
 float vis=smoothstep(0.,.12,u)*(1.-smoothstep(.64,1.,u));
 vec2 rel=sp-head;
 float along=dot(rel,-mdir);
 if(along<-.03 || along>cur_tail+.03)return vec3(0.);
 float s=clamp(1.-along/max(cur_tail,.001),0.,1.);
 vec2 closest=head-mdir*clamp(along,0.,cur_tail);
 float d=length(sp-closest);
 float tw=w*(.16+.84*pow(s,1.4));
 float core=exp(-pow(d/tw,2.0))*pow(s,3.0);
 float halo=exp(-pow(d/(tw*3.8),1.6))*pow(s,1.65);
 float hd=exp(-pow(length(sp-head)/(w*2.3),2.0));
 vec3 tail_tint=mix(vec3(.24,.56,1.),vec3(.92,.86,.74),smoothstep(.45,.95,s));
 vec3 col=tail_tint*halo*.95+vec3(.82,.94,1.)*core*1.65+vec3(1.,.99,.96)*hd*1.95;
 return col*vis;
}

// Distortion-free cube-face tangent coordinates for perfectly round stars from horizon to zenith!
vec3 star_cube_coord(vec3 d){
 vec3 a=abs(d);
 if(a.y>=a.x && a.y>=a.z)return vec3(d.xz/max(a.y,.001),0.);
 if(a.x>=a.z)return vec3(d.zy/max(a.x,.001),d.x>0.?1.:2.);
 return vec3(d.xy/max(a.z,.001),d.z>0.?3.:4.);
}

// Fast 3D-face-seeded hash returning 3 independent pseudo-random floats in [0,1].
vec3 hash33(vec3 p){
 p=fract(p*vec3(.1031,.1030,.0973));
 p+=dot(p,p.yxz+33.33);
 return fract((p.xxy+p.yxx)*p.zyx);
}

// Rich astronomical star blackbody color (sapphire O/B -> crystal white A -> ivory F -> warm amber K/M).
vec3 star_tint(float k){
 vec3 c0=vec3(.64,.82,1.0);
 vec3 c1=vec3(.93,.96,1.0);
 vec3 c2=vec3(1.0,.95,.82);
 vec3 c3=vec3(1.0,.78,.58);
 if(k<.34)return mix(c0,c1,k/.34);
 if(k<.74)return mix(c1,c2,(k-.34)/.40);
 return mix(c2,c3,(k-.74)/.26);
}

// Procedural star layer with ZERO square cell-clipping, razor-fine diamond cores & real atmospheric scintillation!
vec3 star_layer(vec3 cc,float scale,float thresh,float rad,float tw_spd,float seed,bool hero){
 vec2 g=cc.xy*scale;
 vec2 id=floor(g);
 vec2 f=fract(g)-.5;
 vec3 rnd=hash33(vec3(id,cc.z*19.3+seed));
 if(rnd.z<thresh)return vec3(0.);
 float mag=clamp((rnd.z-thresh)/(1.-thresh),0.,1.);
 // Keep jitter bounded so neither halo nor 4-point spikes EVER clip against cell edges!
 float max_j=hero?.18:.28;
 vec2 jit=(rnd.xy-.5)*2.*max_j;
 vec2 dp=f-jit;
 float dist_s=length(dp);
 float edge_pad=smoothstep(.49,.26,max(abs(f.x),abs(f.y)));
 float r_eff=rad*(.55+.55*mag);
 float core=exp(-pow(dist_s/r_eff,2.2));
 float halo=exp(-pow(dist_s/(r_eff*2.6),1.6))*(.16+.22*mag)*edge_pad;
 float spark=0.;
 if(hero && mag>.28){
  // Razor-thin, needle-delicate 4-point anime diffraction glint fading completely inside the cell!
  float rot=(rnd.x-.5)*.28;
  float cs=cos(rot),sn=sin(rot);
  vec2 rp=vec2(dp.x*cs-dp.y*sn,dp.x*sn+dp.y*cs);
  float sp_len=min(.20,r_eff*(4.6+4.2*mag));
  float sp_w=max(.0045,r_eff*.24);
  float sx=exp(-abs(rp.y)/sp_w)*exp(-abs(rp.x)/sp_len);
  float sy=exp(-abs(rp.x)/sp_w)*exp(-abs(rp.y)/sp_len);
  spark=(sx+sy)*(.48+.52*mag)*edge_pad;
 }
 float ph=rnd.x*62.83+rnd.y*31.41;
 float tw_wave=.5+.5*sin(TIME*tw_spd+ph+.6*sin(TIME*(tw_spd*.43)+ph*1.7));
 float twink=mix(.48,1.18,tw_wave);
 vec3 col=star_tint(fract(rnd.y*3.71+rnd.x*.53));
 if(hero){
  col=mix(col,mix(vec3(.78,.91,1.),vec3(1.,.95,.82),tw_wave),.18);
 }
 return col*(core*1.45+halo+spark)*twink*(.50+.85*mag);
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

 // 1b. Vivid Painterly Anime Starry Sky (Milky Way River + Dark Dust Rift + 4-Tier Scintillating Stars
 //     + Crescent Moon + Drifting Moonlit Cirrus Wisps + Subtle Airglow + Ambient & Scenic Meteors!)
 if(night>.01 && dir.y>.005){
  float clear_k=night*(1.-smoothstep(.35,.88,haze));
  float star_vis=clear_k*smoothstep(.015,.19,dir.y);

  // Deep velvety winter indigo-slate zenith -> serene midnight sapphire -> soft silvery horizon airglow
  vec3 night_zenith=vec3(.018,.032,.072);
  vec3 night_mid=vec3(.042,.084,.162);
  vec3 night_horiz=vec3(.135,.225,.315);
  vec3 vault=mix(night_horiz,night_mid,smoothstep(.01,.28,h));
  vault=mix(vault,night_zenith,smoothstep(.22,.82,h));
  sky=mix(sky,vault,clear_k*.90);

  // Subtle icy winter upper-horizon airglow / faint ethereal aurora shimmer (soft, restrained)
  float aur_u=atan(dir.x,dir.z);
  float aur_wave=sin(aur_u*3.0+TIME*.14)*.045+sin(aur_u*5.0-TIME*.09+1.7)*.022;
  float aur_band=exp(-pow((dir.y-.15-aur_wave)/.085,2.0))*smoothstep(.04,.14,dir.y);
  float aur_curt=texture(paper,vec2(aur_u*.25+TIME*.004,dir.y*1.4-TIME*.006)).r;
  float aur_shimmer=.55+.45*sin(aur_u*7.0+TIME*.28+aur_curt*3.5);
  vec3 aur_col=mix(vec3(.06,.20,.28),vec3(.12,.26,.32),aur_curt);
  sky+=aur_col*aur_band*smoothstep(.38,.80,aur_curt)*aur_shimmer*.18*clear_k;

  // Painterly Watercolor Milky Way River (isotropic soft star-clouds + subtle dark dust rift, zero neon streaks!)
  vec3 g_norm=normalize(vec3(.28,.50,.82));
  vec3 g_ref=normalize(vec3(-.85,.44,.28));
  vec3 g_u=normalize(cross(g_norm,g_ref));
  vec3 g_v=normalize(cross(g_u,g_norm));
  float g_lat=dot(dir,g_norm);
  float g_lon=atan(dot(dir,g_v),dot(dir,g_u));
  vec2 mw_p=vec2(g_lon*.55,g_lat*.62);
  float mw_n1=textureLod(paper,mw_p+vec2(.14,.31),1.8).r;
  float mw_n2=textureLod(paper,mw_p*1.9-vec2(.37,.19),1.1).g;
  float mw_n3=textureLod(paper,mw_p*3.6+vec2(.62,.48),0.6).b;
  float mw_broad=exp(-pow(g_lat*2.8,2.0));
  float mw_core=exp(-pow((g_lat+.04*(mw_n1-.5))*6.0,2.0));
  // Soft organic dark dust rift down the spine of the Milky Way
  float rift_off=(mw_n1-.5)*.08+(mw_n2-.5)*.04;
  float dark_rift=exp(-pow((g_lat-rift_off)*15.0,2.0))*smoothstep(.30,.76,mw_n2*.6+mw_n3*.4);
  float mw_cloud=smoothstep(.20,.84,mw_n1*.62+mw_n2*.38);
  float mw_knots=smoothstep(.42,.86,mw_n2*.55+mw_n3*.45);
  // Serene anime palette: misty celestial slate-blue + pearl-silver star clouds + warm champagne/lavender whisper
  vec3 mw_outer_col=vec3(.065,.125,.245)*mw_broad*(.30+.80*mw_cloud);
  vec3 mw_inner_col=mix(vec3(.145,.225,.355),vec3(.265,.245,.320),mw_knots)*mw_core*(.42+.85*mw_knots);
  vec3 mw_neb=mix(vec3(.09,.22,.30),vec3(.22,.14,.25),mw_n1)*mw_core*smoothstep(.54,.86,mw_n3)*.30;
  vec3 mw_total=(mw_outer_col+mw_inner_col+mw_neb)*(1.-.54*dark_rift);
  sky+=mw_total*star_vis*.96;

  // Drifting translucent moonlit cirrus cloud wisps gliding slowly across the starry vault!
  vec2 nc_uv=dir.xz/(h+.26)*vec2(.10,.14)+vec2(TIME*.0038,-TIME*.0014);
  float nc1=textureLod(paper,nc_uv,1.2).r;
  float nc2=textureLod(paper,nc_uv*2.1+vec2(.31,-TIME*.0022),0.8).g;
  float night_cloud=smoothstep(.58,.86,nc1*.65+nc2*.35)*smoothstep(.04,.20,h)*(1.-smoothstep(.46,.82,h));

  // 4-Tier Distortion-Free Pinpoint Starfield (razor-sharp diamond stars, zero blocky halos!)
  vec3 cc=star_cube_coord(dir);
  float mw_boost=.48+1.25*mw_broad*(1.-.48*dark_rift);
  vec3 stars=vec3(0.);
  // Tier 1: Ultra-fine glittering Milky Way star-dust veil
  stars+=star_layer(cc,132.0,.72,.058,1.15,11.3,false)*(.26+.98*mw_broad*(1.-.52*dark_rift));
  // Tier 2: Rich crisp pinpoint field stars
  stars+=star_layer(cc,72.0,.81,.048,1.65,27.7,false)*(.72+.58*mw_boost);
  // Tier 3: Bright lively twinkling constellation stars
  stars+=star_layer(cc,34.0,.912,.042,2.45,49.1,false)*1.22*mw_boost;
  // Tier 4: Rare Magnitude-1 hero jewels with needle-delicate 4-point anime starburst glints!
  stars+=star_layer(cc,13.5,.964,.032,2.10,83.9,true)*1.55;
  // Thin moonlit cirrus wisps softly veil stars behind them for genuine 3D depth!
  sky+=stars*star_vis*(1.-.65*night_cloud);

  // Subtle moonlight rim tint on the drifting high cirrus wisps
  vec3 cloud_lit=mix(vec3(.06,.11,.19),vec3(.19,.29,.40),smoothstep(.55,.85,nc2));
  sky=mix(sky,cloud_lit,night_cloud*.34*clear_k);

  // Delicate luminous winter Crescent Moon + soft icy atmospheric halo (upper NW vista)
  vec3 moon_dir=normalize(vec3(-.66,.46,-.59));
  float md=distance(dir,moon_dir);
  if(md<.35){
   vec3 m_right=normalize(cross(moon_dir,vec3(0.,1.,0.)));
   vec3 m_up=normalize(cross(m_right,moon_dir));
   vec2 mp=vec2(dot(dir-moon_dir,m_right),dot(dir-moon_dir,m_up));
   float mr=.021;
   float disc_m=1.-smoothstep(mr*.93,mr*1.04,length(mp));
   float shadow_m=1.-smoothstep(mr*.86,mr*1.02,length(mp-vec2(.0088,.0042)));
   float crescent=clamp(disc_m-shadow_m*.96,0.,1.);
   float earthshine=disc_m*.055;
   float halo_in=exp(-md*24.)*.34;
   float halo_out=exp(-md*6.8)*.13;
   sky+=(vec3(1.,.985,.93)*(crescent*1.75+earthshine)+vec3(.62,.80,1.)*halo_in+vec3(.22,.38,.60)*halo_out)*clear_k*(1.-.52*night_cloud);
  }

  // Real 3D sky-dome shooting stars (流星) strictly behind all 3D city geometry!
  if(dir.y>.08){
   float alt_mask=smoothstep(.12,.25,dir.y)*star_vis*(1.-.5*night_cloud);
   if(meteor_t>=0.){
    // Choreographed Ep.01 "星 空" scenic meteor shower
    vec3 mf=normalize(meteor_fwd);
    vec3 mr=normalize(cross(mf,vec3(0.,1.,0.)));
    vec3 mu=normalize(cross(mr,mf));
    float fdot=dot(dir,mf);
    if(fdot>.35){
     vec2 sp=vec2(dot(dir,mr),dot(dir,mu))/fdot;
     vec3 ms=vec3(0.);
     ms+=sky_meteor(sp,meteor_t,1.3,1.8,vec2(.26,.24),vec2(-.48,.05),.38,.0022);
     ms+=sky_meteor(sp,meteor_t,2.9,1.6,vec2(.56,.29),vec2(.02,.13),.30,.0020);
     ms+=sky_meteor(sp,meteor_t,4.4,2.2,vec2(.44,.00),vec2(-.24,-.14),.42,.0028);
     ms+=sky_meteor(sp,meteor_t,6.7,1.7,vec2(.32,.31),vec2(-.28,.14),.30,.0019);
     ms+=sky_meteor(sp,meteor_t,8.5,1.8,vec2(.12,.16),vec2(-.48,-.03),.33,.0021);
     ms+=sky_meteor(sp,meteor_t,10.1,1.6,vec2(.48,.22),vec2(-.08,.04),.29,.0018);
     sky+=ms*alt_mask;
    }
   }else if(dir.y>.16){
    // Occasional serene ambient shooting star streaking naturally across the night dome every ~8.5s!
    float period=8.5;
    float cyc_id=floor(TIME/period);
    float cyc_t=mod(TIME,period);
    vec3 mrnd=hash33(vec3(cyc_id,17.3,41.9));
    float az_m=mrnd.x*TAU;
    float el_m=mix(.36,.68,mrnd.y);
    vec3 amf=normalize(vec3(cos(az_m)*cos(el_m),sin(el_m),sin(az_m)*cos(el_m)));
    vec3 amr=normalize(cross(amf,vec3(0.,1.,0.)));
    vec3 amu=normalize(cross(amr,amf));
    float afdot=dot(dir,amf);
    if(afdot>.45){
     vec2 asp=vec2(dot(dir,amr),dot(dir,amu))/afdot;
     float side=mrnd.z>.5?1.:-1.;
     vec2 ap0=vec2(.22*side,.14);
     vec2 ap1=vec2(-.28*side,-.08);
     sky+=sky_meteor(asp,cyc_t,1.2+mrnd.z*1.8,1.35,ap0,ap1,.32,.0019)*alt_mask*.92;
    }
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
