shader_type sky;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
uniform vec3 high:source_color;
uniform vec3 low:source_color;
uniform vec3 mist_col:source_color=vec3(.88,.948,.965);
uniform float dusk=0.;
uniform float night=0.;
uniform float haze=0.;
uniform float cam_y=150.;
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

// Single-grid architectural silhouette: variable widths, multi-stepped industrial blocks,
// cantilevered decks, open X-braced steel truss bridges, cranes & spires (seamless 360-deg wrap).
float arch_grid(float u,float rel_y,float cells,float seed,float base_h,float amp_h,float blur,float truss_p,float spire_p,float overhang_p,out float edge_lit,out float bands){
 float x=u*cells;
 float id=floor(x);
 float fx=fract(x);
 float id_w=mod(id,cells);
 float id_l=mod(id-1.,cells);
 float id_r=mod(id+1.,cells);
 float r0=hash1(id_w+seed*19.13);
 float r1=hash1(id_w*1.73+seed*41.7);
 float r2=hash1(id_w*2.91+seed*73.3);
 float r3=hash1(id_w*4.17+seed*97.9);
 float r4=hash1(id_w*5.31+seed*131.1);
 // Organic monumental cluster envelope with open misty valleys between megacity districts.
 float env=.48+.28*sin(u*TAU*3.+seed*1.7)+.17*sin(u*TAU*7.+seed*4.1)+.13*cos(u*TAU*13.-seed*2.3);
 env=clamp(env,0.,1.12);
 float gap=step(.15,r0);
 // Variable building footprint inside cell so no two neighboring towers look uniformly spaced.
 float left_e=.04+.20*r4;
 float right_e=.96-.20*fract(r4*3.7);
 float in_main=step(left_e,fx)*(1.-step(right_e,fx));
 float ht=gap*(base_h+amp_h*pow(r1,1.3)*(.30+.88*env));
 float eff_h=ht*in_main;
 // Multi-tiered stepped industrial upper massing (two nested asymmetric setbacks!).
 float s1_l=mix(left_e,right_e,.12+.20*r2);
 float s1_r=mix(left_e,right_e,.88-.18*r3);
 float in_s1=step(s1_l,fx)*(1.-step(s1_r,fx));
 eff_h=max(eff_h,in_s1*ht*(1.+.24*step(.35,r2)*(.4+.6*r3)));
 float s2_l=mix(s1_l,s1_r,.18+.22*r3);
 float s2_r=mix(s1_l,s1_r,.82-.20*r4);
 float in_s2=step(s2_l,fx)*(1.-step(s2_r,fx));
 eff_h=max(eff_h,in_s2*ht*(1.+.42*step(.62,r0)*(.35+.65*r1)));
 // Occasional towering landmark core / smokestack silo / elevator shaft.
 if(r0>.87 && env>.38){
  float m_l=.22+.12*r2;
  float m_r=.78-.12*r3;
  float mono=step(m_l,fx)*(1.-step(m_r,fx));
  eff_h=max(eff_h,mono*(base_h+amp_h*(1.08+.36*r3)*(.58+.52*env)));
 }
 // Slender vertical antennas, chimneys, water-tower masts & angled crane jibs.
 if(r3>1.-spire_p && gap>.5){
  float sx=mix(left_e,right_e,.25+.50*r2);
  float sw=max(.014,.026-spire_p*.008);
  float spire=step(abs(fx-sx),sw);
  eff_h=max(eff_h,spire*(eff_h+amp_h*(.16+.28*r1)));
  // Secondary twin chimney / mast on industrial blocks.
  if(r4>.55){
   float sx2=mix(left_e,right_e,.22+.56*r4);
   eff_h=max(eff_h,step(abs(fx-sx2),sw*.85)*(eff_h+amp_h*(.10+.18*r2)));
  }
 }
 // Soft vertical silhouette edge.
 float mask=1.-smoothstep(eff_h-blur,eff_h+blur,rel_y);
 // Cantilevered upper-stratum overhanging plates & sky-decks (signature Image 3 megastructure!).
 if(overhang_p>.01 && r0>.48 && env>.40){
  float d1_y=ht*(.55+.26*r2);
  float d1_t=.005+.008*r3;
  float d1_l=max(0.,left_e-.14*r4);
  float d1_r=min(1.,right_e+.14*r2);
  float deck1=(1.-smoothstep(d1_t,d1_t+blur,abs(rel_y-d1_y)))*step(d1_l,fx)*(1.-step(d1_r,fx));
  mask=max(mask,deck1*overhang_p);
  if(r1>.45){
   float d2_y=ht*(.82+.18*r4);
   float d2_t=.004+.006*r1;
   float deck2=(1.-smoothstep(d2_t,d2_t+blur,abs(rel_y-d2_y)))*step(max(0.,left_e-.08),fx)*(1.-step(min(1.,right_e+.16),fx));
   mask=max(mask,deck2*overhang_p*.9);
  }
 }
 // Cross-braced horizontal steel girder truss bridges spanning between neighboring towers (Image 2 & 3!).
 if(truss_p>.01){
  float rl=hash1(id_l*1.73+seed*41.7);
  float rr=hash1(id_r*1.73+seed*41.7);
  float hl=step(.15,hash1(id_l+seed*19.13))*(base_h+amp_h*pow(rl,1.3)*(.30+.88*env));
  float hr=step(.15,hash1(id_r+seed*19.13))*(base_h+amp_h*pow(rr,1.3)*(.30+.88*env));
  float bridge_top=min(max(ht,hl),max(ht,hr));
  if(bridge_top>base_h+.010 && r2<truss_p){
   float by=bridge_top*(.38+.38*r3);
   float bh=.0060+.0050*r1;
   float in_band=1.-smoothstep(bh,bh+blur*.6,abs(rel_y-by));
   float chord=smoothstep(bh*.52,bh*.92,abs(rel_y-by));
   float d1=1.-smoothstep(.15,.32,abs(fract(fx*5.+(rel_y-by)*62.)-.5));
   float d2=1.-smoothstep(.15,.32,abs(fract(fx*5.-(rel_y-by)*62.)-.5));
   float post=1.-smoothstep(.08,.18,abs(fract(fx*5.)-.5));
   float lattice=clamp(max(chord,max(max(d1,d2),post)*.88),0.,1.);
   mask=max(mask,in_band*lattice*.95);
   // Second lower truss deck on tall pairs!
   if(bridge_top>base_h+.045 && r4>.52){
    float by2=by*.55;
    float in_b2=1.-smoothstep(bh*.85,bh*.85+blur*.6,abs(rel_y-by2));
    float chord2=smoothstep(bh*.42,bh*.78,abs(rel_y-by2));
    float d3=1.-smoothstep(.15,.32,abs(fract(fx*6.+(rel_y-by2)*70.)-.5));
    float d4=1.-smoothstep(.15,.32,abs(fract(fx*6.-(rel_y-by2)*70.)-.5));
    mask=max(mask,in_b2*clamp(max(chord2,max(d3,d4)*.85),0.,1.)*.90);
   }
  }
 }
 // Architectural surface detail: horizontal stratum floor bands & subtle sunlit side bevel.
 float fband=smoothstep(.35,.72,sin(rel_y*290.+r1*14.)*.5+.5);
 float vband=smoothstep(.4,.8,sin(fx*PI*7.+r2*6.)*.5+.5);
 bands=fband*.68+vband*.32;
 edge_lit=smoothstep(right_e-.14,right_e,fx)*in_main*(1.-smoothstep(eff_h-.004,eff_h+.002,rel_y));
 return mask;
}

void sky(){
 vec3 dir=normalize(EYEDIR);
 float h=max(0.,dir.y);
 float u=atan(dir.x,dir.z)/TAU+.5;
 float base_y=-clamp(cam_y/14000.,0.,.082);
 float rel_y=dir.y-base_y;

 // 1. Base Sky & Clouds (non-wash modes: cloudy, dusk, night)
 vec2 uv=dir.xz/(h+.16)*vec2(.074,.22);
 vec3 n=texture(paper,uv+vec2(wind,0.)).rgb;
 float cloud=smoothstep(.44,.76,n.r+.18*(n.g-.5));
 vec3 sky_color=mix(low,high,smoothstep(.0,.56,h));
 vec3 sky=mix(sky_color,low*1.08,cloud*.22*smoothstep(.04,.20,h));
 float r=distance(dir,normalize(sun_dir));
 sky+=(sun_strength<0.?dusk:sun_strength)*(vec3(1.,.41,.14)*exp(-r*9.)+vec3(2.,1.51,1.23)*(1.-smoothstep(.019,.020,r)));

 // 2. Bright Clear Daylight Anime Sky (Image 2 & 3: deep calm cerulean zenith -> glowing milky horizon)
 if(wash>.001){
  vec2 plane=dir.xz/(h+.26);
  vec2 at=plane*vec2(.14,.27)+vec2(.35*wind,.17);
  float shape=texture(paper,at*.48).g;
  float plume=texture(paper,at*vec2(1.2,2.2)+.018*shape).r;
  float paint=texture(paper,at*vec2(2.8,9.)).b;
  float cirrus=smoothstep(.57,.77,shape*.70+plume*.25+.05*paint)*smoothstep(.07,.26,h);
  vec3 zenith=vec3(.24,.55,.85);
  vec3 mid_sky=vec3(.54,.79,.93);
  vec3 blue=mix(mist_col,mid_sky,smoothstep(.015,.22,h));
  blue=mix(blue,zenith,smoothstep(.18,.82,h));
  vec3 cloud_tint=mix(vec3(.88,.95,.99),vec3(1.,1.,.996),smoothstep(.55,.72,plume));
  vec3 day=mix(blue,cloud_tint,.62*cirrus+.026*n.r);
  day+=vec3(.24,.20,.13)*exp(-r*4.2)+vec3(1.36,.88,.58)*(1.-smoothstep(.02,.024,r));
  sky=mix(sky,day,wash);
 }

 // Interlayer red slit sky
 vec3 red=mix(vec3(.95,.095,.13),vec3(.23,.026,.071),smoothstep(.00,.26,h));
 red+=vec3(.19,.057,.022)*cloud+vec3(1.5,.46,.23)*exp(-r*7.);
 red+=vec3(3.,2.4,2.3)*(1.-smoothstep(.057,.059,r));
 sky=mix(sky,red,slit);

 // 3. Seamless Lower Mist & Cloud-Sea Transition (zero hard horizon line!)
 vec3 horiz_mist=mix(mist_col,vec3(.86,.24,.18),slit);
 vec3 lower_sea=mix(horiz_mist*vec3(.86,.94,.96),horiz_mist*.82,smoothstep(0.,-.35,rel_y));
 float below_band=1.-smoothstep(-.018,.045,rel_y);
 sky=mix(sky,mix(horiz_mist,lower_sea,smoothstep(.01,-.22,rel_y)),below_band);

 // 4. Three-Tier Girls' Last Tour Stratified Distant Megacity Panorama
 float city_vis=(1.-smoothstep(.45,.96,haze))*(1.-smoothstep(.18,.44,rel_y));
 if(city_vis>.005 && rel_y>-.06){
  vec3 base_day=vec3(.40,.57,.68);
  vec3 base_ovc=vec3(.33,.41,.46);
  vec3 base_dusk=vec3(.40,.25,.32);
  vec3 base_night=vec3(.06,.11,.18);
  vec3 city_ink=mix(base_ovc,base_dusk,dusk);
  city_ink=mix(city_ink,base_night,night);
  city_ink=mix(city_ink,base_day,wash*(1.-night)*(1.-dusk));
  city_ink=mix(city_ink,vec3(.24,.06,.08),slit);
  vec3 sun_tint=mix(vec3(.96,.98,1.),vec3(1.,.72,.50),dusk)*(1.-.65*night);
  float sun_az=dot(normalize(vec2(dir.x,dir.z)+vec2(.0001)),normalize(vec2(sun_dir.x,sun_dir.z)+vec2(.0001)))*.5+.5;

  // Multi-octave rolling atmospheric mist banks woven between tiers (Image 2 & 3!).
  float m_a=texture(paper,vec2(u*5.+wind*.30,rel_y*4.+.2)).r;
  float m_b=texture(paper,vec2(u*13.-wind*.20,rel_y*8.5+.6)).g;
  float mist_noise=.62*m_a+.38*m_b;
  float grain_tex=texture(paper,vec2(u*28.,rel_y*32.)).b-.5;

  // TIER 3: Colossal ultra-far upper-stratum mega-structures & overhanging sky-decks (Image 3!)
  // Composite of coarse mega-pillars + medium upper-deck superstructures so silhouettes are richly detailed!
  float lit3a,bnd3a,lit3b,bnd3b;
  float m3a=arch_grid(u+.11,rel_y,32.,3.1,.026,.175,.0042,.48,.28,.90,lit3a,bnd3a);
  float m3b=arch_grid(u+.27,rel_y,58.,5.7,.018,.130,.0034,.56,.34,.70,lit3b,bnd3b);
  float m3=max(m3a,m3b*.88);
  if(m3>.001){
   float bnd3=mix(bnd3b,bnd3a,step(m3b,m3a));
   float lit3=max(lit3a,lit3b);
   float vfade3=smoothstep(-.012,.042+.032*mist_noise,rel_y)*(1.-.32*smoothstep(.11,.26,rel_y));
   vec3 col3=mix(horiz_mist,city_ink*(.94+.10*bnd3)+sun_tint*lit3*.04*sun_az,.23*(1.-.45*haze));
   col3+=grain_tex*.010;
   sky=mix(sky,col3,m3*vfade3*city_vis*.90);
  }

  // Thick dreamy inter-tier cloud mist separating Tier 3 & Tier 2 (Image 3 depth!)
  float veil32=(1.-smoothstep(.006,.105+.050*mist_noise,rel_y))*smoothstep(-.04,.02,rel_y);
  sky=mix(sky,horiz_mist,veil32*(.40+.28*mist_noise)*city_vis);

  // TIER 2: Far layered industrial city with dense cross-braced truss bridges & towers (Image 2 & 3!)
  float lit2a,bnd2a,lit2b,bnd2b;
  float m2a=arch_grid(u+.37,rel_y,76.,7.4,.014,.098,.0020,.78,.42,.45,lit2a,bnd2a);
  float m2b=arch_grid(u+.53,rel_y,124.,11.2,.008,.072,.0017,.68,.48,.20,lit2b,bnd2b);
  float m2=max(m2a,m2b*.90);
  if(m2>.001){
   float bnd2=mix(bnd2b,bnd2a,step(m2b,m2a));
   float lit2=max(lit2a,lit2b);
   float vfade2=smoothstep(-.012,.024+.024*mist_noise,rel_y);
   vec3 col2=mix(horiz_mist,city_ink*(.84+.14*bnd2)+sun_tint*lit2*.07*sun_az,.47*(1.-.48*haze));
   col2+=grain_tex*.014;
   sky=mix(sky,col2,m2*vfade2*city_vis*.94);
  }

  // Soft billowing mist bank between Tier 2 & Tier 1
  float veil21=(1.-smoothstep(-.004,.052+.030*mist_noise,rel_y))*smoothstep(-.035,.012,rel_y);
  sky=mix(sky,horiz_mist,veil21*(.46+.28*mist_noise)*city_vis);

  // TIER 1: Mid-far ruined industrial silhouettes, cranes, pylons & waterfront frames (Image 2!)
  float lit1,bnd1;
  float m1=arch_grid(u+.69,rel_y,164.,13.7,.003,.046,.0012,.45,.38,0.,lit1,bnd1);
  if(m1>.001){
   float vfade1=smoothstep(-.010,.018+.016*mist_noise,rel_y);
   vec3 col1=mix(horiz_mist,city_ink*(.74+.15*bnd1)+sun_tint*lit1*.09*sun_az,.62*(1.-.52*haze));
   col1+=grain_tex*.016;
   sky=mix(sky,col1,m1*vfade1*city_vis*.96);
  }

  // Thick luminous milky-white mist bank hugging the waterline & base of the city (dissolves seam 100%!)
  float base_mist=exp(-pow((rel_y-.004)/(.026+.016*mist_noise),2.))*(.72+.28*mist_noise);
  float alt_cloud=smoothstep(220.,920.,cam_y)*smoothstep(.045,-.065,rel_y)*(.32+.26*mist_noise);
  sky=mix(sky,horiz_mist,clamp(base_mist+alt_cloud,0.,.96)*(1.-.3*slit));
 }

 COLOR=sky;
}
