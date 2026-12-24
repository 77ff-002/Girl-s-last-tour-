shader_type sky;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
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

float hash1(float p){
 p=fract(p*.1031);
 p*=p+33.33;
 p*=p+p;
 return fract(p);
}

// Seamless 360-deg azimuth u and elevation rel_y on a virtual distant cylinder of radius R
// for genuine 3D horizontal + vertical parallax across all 4 depth tiers.
vec2 ring_coords(vec3 dir,float R){
 vec2 hdir=dir.xz;
 float hl=length(hdir);
 vec2 hn=hl>.0001?hdir/hl:vec2(0.,1.);
 vec2 p_ring=cam_pos.xz+hn*R;
 float u=atan(p_ring.x,p_ring.y)/TAU+.5;
 float dip=-clamp(cam_pos.y/R,0.,.12);
 float rel_y=dir.y-dip;
 return vec2(u,rel_y);
}

// Intricate dense industrial skyline growing on top of a horizontal deck at y = base_y.
// Runs at high horizontal frequency so huge stratum plates carry dozens of finely scaled towers,
// factories, chimneys, silos, cranes & cross-braced steel truss bridges (true megastructure scale!).
float deck_city(float u,float y,float base_y,float b_cells,float seed,float amp,float env,float blur,float truss_p,float spire_p,out float sh_out,out float lit_out){
 sh_out=.55;
 lit_out=0.;
 if(y<base_y-blur*2. || y>base_y+amp*1.85+blur*2.)return 0.;
 float x=u*b_cells;
 float id=mod(floor(x),b_cells);
 float fx=fract(x);
 float r0=hash1(id+seed*19.13);
 float r1=hash1(id*1.73+seed*41.7);
 float r2=hash1(id*2.91+seed*73.3);
 float r3=hash1(id*4.17+seed*97.9);
 float r4=hash1(id*5.31+seed*131.1);
 float mask=0.;
 float gap=step(.12,r0);
 if(gap>.5){
  float le=.03+.16*r4;
  float re=.97-.16*fract(r4*3.7);
  float in_b=step(le,fx)*(1.-step(re,fx));
  float ht=amp*(.24+.76*pow(r1,1.35))*(.42+.72*env);
  float eff_h=base_y+ht*in_b;
  // Two asymmetric industrial setbacks / rooftop machinery boxes.
  float s1l=mix(le,re,.12+.20*r2);
  float s1r=mix(le,re,.88-.20*r3);
  eff_h=max(eff_h,base_y+step(s1l,fx)*(1.-step(s1r,fx))*ht*(1.+.26*step(.35,r2)*(.4+.6*r3)));
  // Occasional tall vertical shaft / silo / water tower.
  if(r0>.85){
   float ml=.22+.12*r2;
   float mr=.78-.12*r3;
   eff_h=max(eff_h,base_y+step(ml,fx)*(1.-step(mr,fx))*amp*(1.05+.42*r3)*(.55+.50*env));
  }
  // Slender antennas, twin chimneys & crane masts.
  if(r3>1.-spire_p){
   float spx=mix(le,re,.22+.56*r2);
   float sw=.020+.012*r4;
   eff_h=max(eff_h,base_y+step(abs(fx-spx),sw)*(ht+amp*(.20+.32*r1)));
   if(r4>.52){
    float spx2=mix(le,re,.18+.64*r4);
    eff_h=max(eff_h,base_y+step(abs(fx-spx2),sw*.8)*(ht+amp*(.12+.22*r2)));
   }
  }
  float b_top=1.-smoothstep(eff_h-blur,eff_h+blur,y);
  float b_bot=smoothstep(base_y-blur*1.2,base_y+blur*.4,y);
  mask=b_top*b_bot*step(base_y+.0008,eff_h);
  if(mask>.001){
   float fband=smoothstep(.35,.72,sin((y-base_y)*360.+r1*12.)*.5+.5);
   sh_out=.48+.26*fband;
   lit_out=smoothstep(re-.16,re,fx)*in_b*mask;
  }
 }
 // Cross-braced steel truss bridges spanning between buildings on the deck!
 if(truss_p>.01 && r2<truss_p){
  float by=base_y+amp*(.24+.36*r3)*(.55+.50*env);
  float bh=clamp(amp*.095,.0032,.0075);
  float in_t=1.-smoothstep(bh,bh+blur*.6,abs(y-by));
  if(in_t>.001){
   float chord=smoothstep(bh*.52,bh*.92,abs(y-by));
   float d1=1.-smoothstep(.16,.34,abs(fract(fx*4.+(y-by)*75.)-.5));
   float d2=1.-smoothstep(.16,.34,abs(fract(fx*4.-(y-by)*75.)-.5));
   float post=1.-smoothstep(.08,.18,abs(fract(fx*4.)-.5));
   float lat=clamp(max(chord,max(max(d1,d2),post)*.88),0.,1.);
   mask=max(mask,in_t*lat*.92);
  }
 }
 return mask;
}

// Girls' Last Tour Stratified Megacity Depth Layer:
// Dead-level horizontal concrete mega-stratum slabs held up by sturdy evenly-spaced flared pillars
// (with open misty voids underneath so deeper layers shine through!), plus dense high-detail industrial
// cities perched on BOTH the primary stratum slab AND stacked upper stratum decks!
float strata_layer(
 vec2 ur,float sectors,float seed,
 float deck_y,float slab_h,float tower_amp,float blur,
 float deck_cover,float truss_p,float spire_p,float upper_deck_p,
 out float shade_val,out float edge_lit
){
 float u=ur.x;
 float y=ur.y;
 float sx=u*sectors;
 float sid=mod(floor(sx),sectors);
 float sfx=fract(sx);
 // Evaluate macro envelope at SECTOR CENTER u_sec so every horizontal stratum slab is 100% level (zero warping/floating)!
 float u_sec=(sid+.5)/sectors;
 float sr0=hash1(sid+seed*13.37);
 float sr1=hash1(sid*2.17+seed*29.7);
 float sr2=hash1(sid*3.41+seed*53.1);
 float sr3=hash1(sid*4.79+seed*79.3);
 float env_sec=.48+.28*sin(u_sec*TAU*3.+seed*1.9)+.16*sin(u_sec*TAU*7.-seed*3.7)+.12*cos(u_sec*TAU*11.+seed*2.1);
 env_sec=clamp(env_sec,0.,1.10);

 float has_deck=step(1.-deck_cover,sr0);
 float edge_l=.03+.09*sr1;
 float edge_r=.97-.09*sr2;
 float in_slab=has_deck*step(edge_l,sfx)*(1.-step(edge_r,sfx));
 // Level horizontal elevation per sector (staggered city strata!).
 float dy=deck_y*(.74+.48*sr1)*(.78+.36*env_sec);
 float sh=slab_h*(.88+.28*sr2);

 float mask=0.;
 shade_val=.55;
 edge_lit=0.;

 // --- A. PRIMARY HORIZONTAL MEGA-STRATUM SLAB + UNDERSIDE RIBS + STURDY FLARED MEGA-PILLARS ---
 if(in_slab>.5){
  // Normalized 0..1 position along this sector's stratum slab for guaranteed balanced pillar spacing!
  float loc=(sfx-edge_l)/max(.01,edge_r-edge_l);
  // 1. Thick dead-level concrete deck slab (y in [dy - sh, dy]).
  float slab_m=(1.-smoothstep(dy-blur,dy+blur,y))*smoothstep(dy-sh-blur,dy-sh+blur,y);
  // Underside girder ribs / structural corbel teeth.
  float rib_p=fract(loc*16.);
  float rib_m=step(.22,rib_p)*step(rib_p,.78)*(1.-smoothstep(dy-sh-blur,dy-sh+blur,y))*smoothstep(dy-sh*1.42-blur,dy-sh*1.42+blur,y);
  float deck_all=max(slab_m,rib_m*.90);
  if(deck_all>.001){
   mask=max(mask,deck_all);
   shade_val=mix(.24,.88,smoothstep(dy-sh*.78,dy-sh*.08,y));
  }

  // 2. Sturdy evenly-spaced titanic mega-pillars (3 to 4 columns per slab, ALWAYS anchored near both ends!)
  // Open misty bays between pillars stay TRANSPARENT so deeper strata show through!
  float p_count=sr3>.45?4.:3.;
  float px=loc*p_count;
  float pfx=fract(px);
  float pw=.115+.035*sr2;
  float under_d=max(0.,(dy-sh)-y);
  // Authentic 45-deg flared concrete capital widening smoothly into the slab underside!
  float flare=max(0.,.14-under_d*2.6)*step(y,dy-sh+blur);
  float col_x=1.-smoothstep(pw+flare-blur*1.6,pw+flare+blur*1.6,abs(pfx-.5));
  float col_m=col_x*(1.-smoothstep(dy-sh-blur,dy-sh+blur,y));
  if(col_m>.001){
   mask=max(mask,col_m);
   shade_val=min(shade_val,.36+.22*smoothstep(.5-pw,.5+pw,pfx));
  }
  // Horizontal under-deck utility pipes & service trusses spanning between mega-pillars!
  if(sr2>.35){
   float pipe_y=dy-sh*1.95-.008*sr3;
   float pipe_m=(1.-smoothstep(.0020,.0020+blur,abs(y-pipe_y)))*step(y,dy-sh);
   mask=max(mask,pipe_m*.82);
  }

  // 3. Dense, finely-scaled brutalist city growing ON TOP of this stratum slab (10-14 buildings per slab!).
  float c_sh,c_lit;
  float c_m=deck_city(u,y,dy,sectors*10.,seed+1.3,tower_amp,env_sec,blur,truss_p,spire_p,c_sh,c_lit);
  if(c_m>.001){
   mask=max(mask,c_m);
   shade_val=mix(shade_val,c_sh,c_m);
   edge_lit=max(edge_lit,c_lit);
  }

  // --- B. SECOND STACKED UPPER MEGA-STRATUM DECK (MULTI-TIERED GIRLS' LAST TOUR ARCHITECTURE!) ---
  if(upper_deck_p>.01 && sr0>.48 && env_sec>.36){
   float dy2=dy+tower_amp*(.88+.42*sr2);
   float sh2=sh*.88;
   float u_l=edge_l+.05+.07*sr2;
   float u_r=edge_r-.05-.07*sr1;
   if(sfx>=u_l && sfx<=u_r){
    float loc2=(sfx-u_l)/max(.01,u_r-u_l);
    // Dead-level second stratum deck slab + underside ribs!
    float s2_m=(1.-smoothstep(dy2-blur,dy2+blur,y))*smoothstep(dy2-sh2-blur,dy2-sh2+blur,y);
    float rib2_p=fract(loc2*12.);
    float rib2_m=step(.24,rib2_p)*step(rib2_p,.76)*(1.-smoothstep(dy2-sh2-blur,dy2-sh2+blur,y))*smoothstep(dy2-sh2*1.4-blur,dy2-sh2*1.4+blur,y);
    // Sturdy vertical shafts connecting primary deck dy to upper deck dy2 (ALWAYS 3 balanced columns, zero floating!).
    float p2_n=sr1>.5?3.:2.;
    float p2fx=fract(loc2*p2_n);
    float pw2=.11+.03*sr3;
    float under2=max(0.,(dy2-sh2)-y);
    float fl2=max(0.,.12-under2*2.5)*step(y,dy2-sh2+blur);
    float col2=(1.-smoothstep(pw2+fl2-blur*1.5,pw2+fl2+blur*1.5,abs(p2fx-.5)))*step(dy-blur,y)*(1.-smoothstep(dy2-sh2-blur,dy2-sh2+blur,y));
    // Intricate dense city skyline growing ON TOP of the SECOND upper stratum deck!
    float c2_sh,c2_lit;
    float c2_m=deck_city(u,y,dy2,sectors*11.,seed+5.9,tower_amp*.78,env_sec,blur,truss_p*.85,spire_p,c2_sh,c2_lit);
    float up_all=max(max(s2_m,rib2_m*.88),max(col2,c2_m))*upper_deck_p;
    if(up_all>.001){
     mask=max(mask,up_all);
     if(s2_m>.01)shade_val=mix(shade_val,mix(.26,.88,smoothstep(dy2-sh2*.78,dy2-sh2*.06,y)),s2_m);
     else if(c2_m>.01){shade_val=mix(shade_val,c2_sh,c2_m);edge_lit=max(edge_lit,c2_lit);}
    }
   }
  }
 }else{
  // Open misty chasm between stratum sectors: sparse lower ruins + occasional long-span skyway truss bridge!
  float r_sh,r_lit;
  float r_m=deck_city(u,y,-.015,sectors*9.,seed+8.7,tower_amp*.55,env_sec,blur,truss_p*.5,spire_p*.7,r_sh,r_lit);
  if(r_m>.001){
   mask=max(mask,r_m);
   shade_val=r_sh;
   edge_lit=r_lit;
  }
  // Long-span open truss viaduct connecting neighboring stratum plateaus across the misty gap!
  if(truss_p>.01 && sr1>.42){
   float by=deck_y*.68;
   float bh=slab_h*.52;
   float in_g=1.-smoothstep(bh,bh+blur*.6,abs(y-by));
   if(in_g>.001){
    float chord=smoothstep(bh*.52,bh*.92,abs(y-by));
    float d1=1.-smoothstep(.16,.34,abs(fract(sfx*12.+(y-by)*70.)-.5));
    float d2=1.-smoothstep(.16,.34,abs(fract(sfx*12.-(y-by)*70.)-.5));
    mask=max(mask,in_g*clamp(max(chord,max(d1,d2)*.88),0.,1.)*.90);
   }
  }
 }
 return mask;
}

void sky(){
 vec3 dir=normalize(EYEDIR);
 float h=max(0.,dir.y);
 float u0=atan(dir.x,dir.z)/TAU+.5;
 float base_y=-clamp(cam_y/14000.,0.,.082);
 float rel_y0=dir.y-base_y;

 // 1. Base Sky & Clouds (non-wash modes: overcast, dusk, night)
 vec2 uv=dir.xz/(h+.16)*vec2(.074,.22);
 vec3 n=texture(paper,uv+vec2(wind,0.)).rgb;
 float cloud=smoothstep(.44,.76,n.r+.18*(n.g-.5));
 vec3 sky_color=mix(low,high,smoothstep(.0,.56,h));
 vec3 sky=mix(sky_color,low*1.08,cloud*.22*smoothstep(.04,.20,h));
 float r=distance(dir,normalize(sun_dir));
 sky+=(sun_strength<0.?dusk:sun_strength)*(vec3(1.,.41,.14)*exp(-r*9.)+vec3(2.,1.51,1.23)*(1.-smoothstep(.019,.020,r)));

 // 2. Bright Clear Daylight Anime Sky (deep calm cerulean zenith -> glowing pale cyan-white horizon)
 if(wash>.001){
  vec2 plane=dir.xz/(h+.26);
  vec2 at=plane*vec2(.14,.27)+vec2(.35*wind,.17);
  float shape=texture(paper,at*.48).g;
  float plume=texture(paper,at*vec2(1.2,2.2)+.018*shape).r;
  float paint=texture(paper,at*vec2(2.8,9.)).b;
  float cirrus=smoothstep(.58,.79,shape*.70+plume*.25+.05*paint)*smoothstep(.09,.28,h);
  vec3 zenith=vec3(.23,.54,.84);
  vec3 mid_sky=vec3(.53,.78,.93);
  vec3 blue=mix(mist_col,mid_sky,smoothstep(.015,.22,h));
  blue=mix(blue,zenith,smoothstep(.18,.80,h));
  vec3 cloud_tint=mix(vec3(.88,.95,.99),vec3(1.,1.,.996),smoothstep(.55,.72,plume));
  vec3 day=mix(blue,cloud_tint,.56*cirrus+.024*n.r);
  day+=vec3(.24,.20,.13)*exp(-r*4.2)+vec3(1.36,.88,.58)*(1.-smoothstep(.02,.024,r));
  sky=mix(sky,day,wash);
 }

 // Interlayer red slit sky
 vec3 red=mix(vec3(.95,.095,.13),vec3(.23,.026,.071),smoothstep(.00,.26,h));
 red+=vec3(.19,.057,.022)*cloud+vec3(1.5,.46,.23)*exp(-r*7.);
 red+=vec3(3.,2.4,2.3)*(1.-smoothstep(.057,.059,r));
 sky=mix(sky,red,slit);

 // 3. Seamless Lower Mist & Cloud-Sea Transition (zero hard line at dir.y == 0)
 vec3 horiz_mist=mix(mist_col,vec3(.86,.24,.18),slit);
 vec3 lower_sea=mix(horiz_mist*vec3(.86,.94,.96),horiz_mist*.82,smoothstep(0.,-.35,rel_y0));
 float below_band=1.-smoothstep(-.018,.045,rel_y0);
 sky=mix(sky,mix(horiz_mist,lower_sea,smoothstep(.01,-.22,rel_y0)),below_band);

 // 4. FOUR-DEPTH GIRLS' LAST TOUR STRATIFIED MEGACITY PANORAMA
 // Ultra-Far (34km) -> Deep-Far (19km) -> Far (10.5km) -> Mid-Far (5.5km)
 // with glowing cloud-mist valleys BETWEEN every depth layer and genuine 3D radial parallax!
 float city_vis=(1.-smoothstep(.45,.96,haze))*(1.-smoothstep(.28,.52,rel_y0));
 if(city_vis>.005 && rel_y0>-.12){
  vec3 ink_day=vec3(.30,.48,.61);
  vec3 ink_ovc=vec3(.29,.37,.43);
  vec3 ink_dusk=vec3(.38,.23,.31);
  vec3 ink_night=vec3(.05,.10,.17);
  vec3 city_ink=mix(ink_ovc,ink_dusk,dusk);
  city_ink=mix(city_ink,ink_night,night);
  city_ink=mix(city_ink,ink_day,wash*(1.-night)*(1.-dusk));
  city_ink=mix(city_ink,vec3(.22,.05,.07),slit);
  vec3 sun_tint=mix(vec3(.96,.99,1.),vec3(1.,.72,.50),dusk)*(1.-.65*night);
  float sun_az=dot(normalize(vec2(dir.x,dir.z)+vec2(.0001)),normalize(vec2(sun_dir.x,sun_dir.z)+vec2(.0001)))*.5+.5;

  float m_a=texture(paper,vec2(u0*4.5+wind*.28,rel_y0*3.8+.2)).r;
  float m_b=texture(paper,vec2(u0*11.-wind*.18,rel_y0*8.0+.6)).g;
  float mist_n=.62*m_a+.38*m_b;
  float grain_tex=texture(paper,vec2(u0*28.,rel_y0*32.)).b-.5;

  // === DEPTH 4: ULTRA-FAR COLOSSAL UPPER-STRATUM MONOLITHS (R = 34km, ghostly pale haze high in sky!) ===
  vec2 ur4=ring_coords(dir,34000.);
  float sh4,lit4;
  float m4=strata_layer(ur4+vec2(.09,0.),7.,2.3,.100,.017,.085,.0042,.56,.42,.24,1.0,sh4,lit4);
  if(m4>.001){
   float vf4=smoothstep(-.02,.052+.032*mist_n,ur4.y)*(1.-.36*smoothstep(.19,.35,ur4.y));
   vec3 c4=mix(horiz_mist,city_ink*(.92+.14*sh4)+sun_tint*lit4*.03*sun_az,.20*(1.-.45*haze));
   sky=mix(sky,c4+grain_tex*.008,m4*vf4*city_vis*.92);
  }
  // Luminous cloud veil separating Depth 4 (ultra-far) from Depth 3 (deep-far)!
  float veil43=smoothstep(-.04,.02,rel_y0)*(1.-smoothstep(.06,.21+.05*mist_n,rel_y0));
  sky=mix(sky,horiz_mist,veil43*(.28+.24*mist_n)*city_vis);

  // === DEPTH 3: DEEP-FAR MULTI-TIERED STRATIFIED MEGACITY (R = 19km, stacked slabs + pillars + dense cities!) ===
  vec2 ur3=ring_coords(dir,19000.);
  float sh3,lit3;
  float m3=strata_layer(ur3+vec2(.31,0.),11.,5.9,.070,.013,.064,.0026,.66,.58,.32,.95,sh3,lit3);
  if(m3>.001){
   float vf3=smoothstep(-.025,.030+.026*mist_n,ur3.y)*(1.-.20*smoothstep(.16,.27,ur3.y));
   vec3 c3=mix(horiz_mist,city_ink*(.84+.18*sh3)+sun_tint*lit3*.05*sun_az,.36*(1.-.46*haze));
   sky=mix(sky,c3+grain_tex*.011,m3*vf3*city_vis*.95);
  }
  // Dreamy inter-layer mist valley separating Depth 3 (deep-far) from Depth 2 (far)!
  float veil32=smoothstep(-.04,.015,rel_y0)*(1.-smoothstep(.022,.120+.045*mist_n,rel_y0));
  sky=mix(sky,horiz_mist,veil32*(.38+.28*mist_n)*city_vis);

  // === DEPTH 2: FAR STRATIFIED CITY DECKS, FLARED MEGA-PILLARS & TRUSS BRIDGES (R = 10.5km!) ===
  vec2 ur2=ring_coords(dir,10500.);
  float sh2,lit2;
  float m2=strata_layer(ur2+vec2(.57,0.),16.,9.7,.042,.010,.046,.0016,.72,.76,.42,.58,sh2,lit2);
  if(m2>.001){
   float vf2=smoothstep(-.030,.016+.018*mist_n,ur2.y);
   vec3 c2=mix(horiz_mist,city_ink*(.74+.22*sh2)+sun_tint*lit2*.08*sun_az,.57*(1.-.48*haze));
   sky=mix(sky,c2+grain_tex*.014,m2*vf2*city_vis*.97);
  }
  // Bright mist valley separating Depth 2 (far) from Depth 1 (mid-far)!
  float veil21=smoothstep(-.04,.01,rel_y0)*(1.-smoothstep(.005,.062+.028*mist_n,rel_y0));
  sky=mix(sky,horiz_mist,veil21*(.44+.26*mist_n)*city_vis);

  // === DEPTH 1: MID-FAR INDUSTRIAL VIADUCT DECKS, RUINS, CRANES & TRUSSES (R = 5.5km, crisp contrast!) ===
  vec2 ur1=ring_coords(dir,5500.);
  float sh1,lit1;
  float m1=strata_layer(ur1+vec2(.83,0.),22.,14.3,.017,.0070,.030,.0010,.54,.62,.44,0.,sh1,lit1);
  if(m1>.001){
   float vf1=smoothstep(-.025,.011+.013*mist_n,ur1.y);
   vec3 c1=mix(horiz_mist,city_ink*(.64+.24*sh1)+sun_tint*lit1*.10*sun_az,.77*(1.-.50*haze));
   sky=mix(sky,c1+grain_tex*.016,m1*vf1*city_vis*.98);
  }

  // Rolling milky-white waterline mist hugging the base of the distant city & cloud sea below!
  float base_mist=exp(-pow((rel_y0-.002)/(.022+.015*mist_n),2.))*(.74+.26*mist_n);
  float alt_cloud=smoothstep(220.,920.,cam_y)*smoothstep(.045,-.075,rel_y0)*(.36+.28*mist_n);
  sky=mix(sky,horiz_mist,clamp(base_mist+alt_cloud,0.,.96)*(1.-.3*slit));
 }

 COLOR=sky;
}
