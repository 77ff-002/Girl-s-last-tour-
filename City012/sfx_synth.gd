extends RefCounted
# Pure procedural 16-bit PCM WAV synthesizers for weapon & interaction SFX.

static func make_gun_wav()->AudioStreamWAV:
 # Layered Type 38 6.5mm rifle crack: sharp supersonic snap + chest punch + cold snow-valley echo.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=16500
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=3838
 var lp=0.
 for i in n:
  var t=float(i)/22050.
  var snap=rng.randf_range(-1.,1.)*exp(-t*58.)*1.25
  var crack=rng.randf_range(-1.,1.)*exp(-t*21.)*.82
  var boom=sin(TAU*(155.-95.*minf(t*11.,1.))*t)*exp(-t*16.)*.95
  var sub=sin(TAU*62.*t)*exp(-t*12.)*.42
  var echo=rng.randf_range(-1.,1.)*exp(-maxf(0.,t-.05)*5.2)*smoothstep(.02,.08,t)*.28
  lp=lerpf(lp,echo,.22)
  var v=clampf((snap+crack+boom+sub+lp)*1.05,-1.,1.)
  buf.encode_s16(i*2,int(v*29000.))
 s.data=buf
 return s

static func make_bolt_wav()->AudioStreamWAV:
 # Two-beat mechanical metallic bolt pull ("ka-chik") + push lock ("clack").
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=9200
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=3811
 for i in n:
  var t=float(i)/22050.
  var v=0.
  for hit in [[.01,1480.,36.],[.11,1120.,28.],[.24,1850.,34.],[.31,940.,42.]]:
   var dt_h=t-hit[0]
   if dt_h>=0.:
    var env=exp(-dt_h*hit[2])
    v+=(sin(TAU*hit[1]*dt_h)*.45+rng.randf_range(-1.,1.)*.55)*env*.55
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22000.))
 s.data=buf
 return s

static func make_reload_wav()->AudioStreamWAV:
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=24000
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=3899
 for i in n:
  var t=float(i)/22050.
  var v=0.
  for hit in [[.06,1250.,32.],[.48,1620.,40.],[.62,1750.,42.],[.76,1880.,42.],[.96,980.,28.]]:
   var dt_h=t-hit[0]
   if dt_h>=0.:
    var env=exp(-dt_h*hit[2])
    v+=(sin(TAU*hit[1]*dt_h)*.48+rng.randf_range(-1.,1.)*.52)*env*.52
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22000.))
 s.data=buf
 return s

static func make_dry_wav()->AudioStreamWAV:
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=2200
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=11
 for i in n:
  var t=float(i)/22050.
  var v=(sin(TAU*2100.*t)*.4+rng.randf_range(-1.,1.)*.6)*exp(-t*75.)*.7
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*20000.))
 s.data=buf
 return s

static func make_ding_wav()->AudioStreamWAV:
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=13230
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var t=float(i)/22050.
  var env=minf(t*320.,1.)*exp(-t*8.5)
  var v=(sin(TAU*1680.*t)+.55*sin(TAU*2690.*t)+.35*sin(TAU*4120.*t))*.42*env
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22000.))
 s.data=buf
 return s

static func make_pick_wav()->AudioStreamWAV:
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=4410
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var t=float(i)/22050.
  var env=minf(t*180.,1.)*exp(-t*24.)
  var v=(sin(TAU*520.*t)+.4*sin(TAU*780.*t))*.45*env
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*18000.))
 s.data=buf
 return s

static func make_guide_wav()->AudioStreamWAV:
 # Delicate chalk-on-paper sweep + soft airy winter chime when sketching the 3D route guide.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=14332
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=2828
 var lp=0.
 for i in n:
  var t=float(i)/22050.
  var brush_env=smoothstep(.0,.06,t)*exp(-t*4.8)
  var raw=rng.randf_range(-1.,1.)
  lp=lerpf(lp,raw,.18)
  var chalk=(raw-lp)*brush_env*.34
  var chime_env=smoothstep(.01,.05,t)*exp(-t*5.4)
  var chime=(sin(TAU*880.*t)*.36+sin(TAU*1318.5*t)*.24+sin(TAU*1760.*t)*.12)*chime_env
  var v=clampf(chalk+chime,-1.,1.)
  buf.encode_s16(i*2,int(v*17500.))
 s.data=buf
 return s

static func make_blizzard_wav()->AudioStreamWAV:
 # Seamless 4.5s atmospheric howling blizzard wind (sub-gale rumble + hollow steel-pipe howl, zero harsh static).
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=4.5
 var n=int(dur*22050.)
 var pad=11025 # 0.5s crossfade wrap for 100% click-free looping
 var tot=n+pad
 var raw_f=PackedFloat32Array()
 raw_f.resize(tot)
 var rng=RandomNumberGenerator.new()
 rng.seed=7202
 var lp1=0.
 var lp2=0.
 var bp_s=0.
 var bp_v=0.
 var ph1=0.
 var ph2=0.
 for i in tot:
  var t=float(i)/22050.
  var swell=.65+.35*sin(TAU*t/dur)+.16*sin(TAU*2.*t/dur+1.1)
  var wn=rng.randf_range(-1.,1.)
  # Warm low-frequency gale roar (double low-pass brown noise)
  lp1=lerpf(lp1,wn,.042)
  lp2=lerpf(lp2,lp1,.035)
  # Mid-band rushing wind through icy ruins
  var mid_in=lerpf(bp_s,wn,.16)-lp1
  bp_s=lerpf(bp_s,wn,.16)
  bp_v=lerpf(bp_v,mid_in,.22)
  # Eerie resonant wind howling softly through abandoned steel pipes (210-290 Hz & 370-440 Hz)
  var f1=235.+48.*sin(TAU*t/dur+.4)+18.*sin(TAU*3.*t/dur)
  var f2=395.+52.*sin(TAU*2.*t/dur+1.9)
  ph1+=TAU*f1/22050.
  ph2+=TAU*f2/22050.
  var howl=(sin(ph1)*.11+sin(ph2)*.055)*(.35+.65*swell)*(0.6+0.4*absf(bp_v*4.))
  raw_f[i]=clampf((lp2*2.6+bp_v*.75)*swell+howl,-1.,1.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var v=raw_f[i]
  if i<pad:
   var w=float(i)/float(pad)
   v=lerpf(raw_f[n+i],v,w)
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*16500.))
 s.data=buf
 s.loop_mode=AudioStreamWAV.LOOP_FORWARD
 s.loop_begin=0
 s.loop_end=n
 return s

static func make_waterfall_wav()->AudioStreamWAV:
 # Seamless 3.5s rushing waterfall & bubbling water stream ambience.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=3.5
 var n=int(dur*22050.)
 var pad=8820
 var tot=n+pad
 var raw_f=PackedFloat32Array()
 raw_f.resize(tot)
 var rng=RandomNumberGenerator.new()
 rng.seed=7209
 var lp1=0.
 var lp2=0.
 var lp3=0.
 for i in tot:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.16)
  lp2=lerpf(lp2,lp1,.07)
  lp3=lerpf(lp3,wn,.42)
  var surge=.84+.16*sin(TAU*t/dur)+.09*sin(TAU*3.*t/dur+1.4)
  var rumble=lp2*2.2
  var splash=(lp3-lp1)*.52*(.7+.3*sin(TAU*7.*t/dur+wn))
  raw_f[i]=clampf((rumble+splash)*surge,-1.,1.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var v=raw_f[i]
  if i<pad:
   v=lerpf(raw_f[n+i],v,float(i)/float(pad))
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*15000.))
 s.data=buf
 s.loop_mode=AudioStreamWAV.LOOP_FORWARD
 s.loop_begin=0
 s.loop_end=n
 return s

static func make_wade_step_wav()->AudioStreamWAV:
 # Crisp ankle-deep shallow-water footstep: soft water displacement + sparkling splash droplets.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=6615
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=7241
 var lp_low=0.
 var lp_mid=0.
 var lp_hi=0.
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp_low=lerpf(lp_low,wn,.085)
  lp_mid=lerpf(lp_mid,wn,.28)
  lp_hi=lerpf(lp_hi,wn,.62)
  var plunge=lp_low*smoothstep(0.,.012,t)*exp(-t*22.)*1.45
  var slosh=(lp_hi-lp_mid)*smoothstep(.006,.032,t)*exp(-t*12.5)*(.72+.28*sin(t*95.))*.95
  var bubble=sin(TAU*(310.+240.*t)*t)*smoothstep(.01,.04,t)*exp(-t*28.)*.16
  var v=clampf((plunge+slosh+bubble)*.95,-1.,1.)
  buf.encode_s16(i*2,int(v*21000.))
 s.data=buf
 return s

static func make_water_splash_wav()->AudioStreamWAV:
 # Bigger energetic splash for jumping/landing into the shallow sunlit basin.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var n=12128
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=7299
 var lp1=0.
 var lp2=0.
 var lp3=0.
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.07)
  lp2=lerpf(lp2,wn,.24)
  lp3=lerpf(lp3,wn,.58)
  var impact_thump=(lp1*1.7+sin(TAU*(145.-60.*minf(t*6.,1.))*t)*.28)*smoothstep(0.,.008,t)*exp(-t*13.)
  var spray=(lp3-lp2)*smoothstep(.005,.045,t)*exp(-t*6.2)*(.75+.25*sin(t*72.+wn))*1.2
  var droplets=(wn-lp3)*smoothstep(.04,.14,t)*exp(-t*5.4)*.32*maxf(0.,sin(t*130.))
  var v=clampf((impact_thump+spray+droplets)*.92,-1.,1.)
  buf.encode_s16(i*2,int(v*24500.))
 s.data=buf
 return s

static func make_campfire_wav()->AudioStreamWAV:
 # Seamless 3.5s cozy crackling warehouse campfire (soft warm flame rumble + crisp dry wood pops).
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=3.5
 var n=int(dur*22050.)
 var pad=6615
 var tot=n+pad
 var raw_f=PackedFloat32Array()
 raw_f.resize(tot)
 var rng=RandomNumberGenerator.new()
 rng.seed=7255
 var lp1=0.
 var lp2=0.
 var crack_env=0.
 var crack_freq=1800.
 for i in tot:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.055)
  lp2=lerpf(lp2,lp1,.045)
  var flutter=.78+.22*sin(TAU*2.0*t)+.14*sin(TAU*5.1*t+.9)
  var rumble=lp2*2.2*flutter
  if rng.randf()<.00085:
   crack_env=rng.randf_range(.45,1.0)
   crack_freq=rng.randf_range(1400.,3400.)
  crack_env*=exp(-1./(22050.*.011))
  var crack=(wn*.65+sin(TAU*crack_freq*t)*.35)*crack_env*.75
  raw_f[i]=clampf(rumble+crack,-1.,1.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var v=raw_f[i]
  if i<pad:
   v=lerpf(raw_f[n+i],v,float(i)/float(pad))
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*14500.))
 s.data=buf
 s.loop_mode=AudioStreamWAV.LOOP_FORWARD
 s.loop_begin=0
 s.loop_end=n
 return s

static func make_footstep_wav(seed_id:int=0,snow_mode:bool=false)->AudioStreamWAV:
 # Natural, quiet, two-stage boot footstep (soft heel press + gentle snow/gravel sole crunch, zero harsh click).
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=.185 if snow_mode else .145
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=4109+seed_id*917+(5000 if snow_mode else 0)
 var lp1=0.
 var lp2=0.
 var lp3=0.
 var f_heel=rng.randf_range(76.,98.) if snow_mode else rng.randf_range(95.,128.)
 var grain_f=rng.randf_range(28.,46.)
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.065)
  lp2=lerpf(lp2,wn,.22)
  lp3=lerpf(lp3,wn,.46)
  var v=0.
  if snow_mode:
   var heel=(lp1*1.15+sin(TAU*f_heel*t)*.24)*smoothstep(0.,.018,t)*exp(-t*22.)
   var crunch_env=smoothstep(.008,.048,t)*exp(-maxf(0.,t-.038)*21.)
   var grains=.62+.38*sin(TAU*grain_f*t+wn*1.8)
   var crunch=(lp3-lp1)*crunch_env*grains*.68
   v=(heel*.58+crunch*.72)*.78
  else:
   var heel=(lp1*1.35+sin(TAU*f_heel*t)*.30)*smoothstep(0.,.010,t)*exp(-t*34.)
   var grit_env=smoothstep(.014,.038,t)*exp(-maxf(0.,t-.028)*28.)
   var grit=(lp2-lp1)*grit_env*.58
   var toe=(lp3-lp2)*smoothstep(.045,.072,t)*exp(-maxf(0.,t-.068)*34.)*.24
   v=(heel*.62+grit*.55+toe)*.72
  var tail=1.-smoothstep(dur-.022,dur,t)
  buf.encode_s16(i*2,int(clampf(v*tail,-1.,1.)*16000.))
 s.data=buf
 return s

static func make_land_wav(snow_mode:bool=false)->AudioStreamWAV:
 # Soft damped two-foot landing thud with subtle snow/dust settle.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=.24
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=4821+(99 if snow_mode else 0)
 var lp1=0.
 var lp2=0.
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.055)
  lp2=lerpf(lp2,wn,.28)
  var thump=(lp1*1.5+sin(TAU*(74.-22.*minf(t*8.,1.))*t)*.36)*smoothstep(0.,.012,t)*exp(-t*18.)
  var grit=(lp2-lp1)*smoothstep(.008,.045,t)*exp(-t*15.)*(.65 if snow_mode else .42)
  var tail=1.-smoothstep(dur-.03,dur,t)
  buf.encode_s16(i*2,int(clampf((thump*.68+grit*.62)*tail,-1.,1.)*18500.))
 s.data=buf
 return s

static func make_ambient_wind_wav()->AudioStreamWAV:
 # Seamless 6.0s natural cold-city ambient air & soft ruins breeze (warm low-mid breath, zero harsh static).
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=6.0
 var n=int(dur*22050.)
 var pad=13230 # 0.6s overlap for 100% click-free loop
 var tot=n+pad
 var raw_f=PackedFloat32Array()
 raw_f.resize(tot)
 var rng=RandomNumberGenerator.new()
 rng.seed=8101
 var lp1=0.
 var lp2=0.
 var lp3=0.
 var bp_s=0.
 var bp_v=0.
 var ph1=0.
 var ph2=0.
 for i in tot:
  var t=float(i)/22050.
  var swell=.72+.20*sin(TAU*t/dur)+.10*sin(TAU*2.*t/dur+1.3)+.06*sin(TAU*3.*t/dur+.5)
  var wn=rng.randf_range(-1.,1.)
  # Deep warm outdoor air pressure bed (sub-160 Hz)
  lp1=lerpf(lp1,wn,.028)
  lp2=lerpf(lp2,lp1,.024)
  # Soft drifting breeze through ruins & iron struts (band-limited 180-520 Hz)
  lp3=lerpf(lp3,wn,.11)
  var mid_in=lp3-lp1
  bp_s=lerpf(bp_s,mid_in,.18)
  bp_v=lerpf(bp_v,bp_s,.14)
  # Ultra-gentle distant hollow concrete/steel city air resonance
  var f1=146.+16.*sin(TAU*t/dur+.8)
  var f2=258.+22.*sin(TAU*2.*t/dur+2.1)
  ph1+=TAU*f1/22050.
  ph2+=TAU*f2/22050.
  var air_res=(sin(ph1)*.042+sin(ph2)*.022)*(.5+.5*swell)
  raw_f[i]=clampf((lp2*3.1+bp_v*1.15)*swell+air_res,-1.,1.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var v=raw_f[i]
  if i<pad:
   v=lerpf(raw_f[n+i],v,float(i)/float(pad))
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*17500.))
 s.data=buf
 s.loop_mode=AudioStreamWAV.LOOP_FORWARD
 s.loop_begin=0
 s.loop_end=n
 return s

static func make_kettenkrad_wav()->AudioStreamWAV:
 # Seamless 3.0s authentic vintage Kettenkrad 4-stroke engine chug (warm rhythmic exhaust pulses + mechanical hum).
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=3.0
 var n=int(dur*22050.)
 var pad=6615
 var tot=n+pad
 var raw_f=PackedFloat32Array()
 raw_f.resize(tot)
 var rng=RandomNumberGenerator.new()
 rng.seed=8204
 var lp_ex=0.
 var lp_mech=0.
 var lp_out=0.
 # 16 Hz firing cadence (48 exact cycles in 3.0s -> seamless integer-cycle harmonic loop!)
 var fire_hz=16.0
 for i in tot:
  var t=float(i)/22050.
  var cyc=fposmod(t*fire_hz,1.0)
  # Warm asymmetrical combustion thump per cylinder stroke
  var pulse=exp(-cyc*5.6)*sin(PI*minf(cyc*4.5,1.0))
  var subtle_wob=1.+.07*sin(TAU*2.0*t)+.04*sin(TAU*5.0*t+.7)
  var fund=sin(TAU*fire_hz*2.*t)*.42+sin(TAU*fire_hz*3.*t+.4)*.28+sin(TAU*fire_hz*4.*t+1.1)*.18+sin(TAU*fire_hz*6.*t)*.09
  var wn=rng.randf_range(-1.,1.)
  lp_ex=lerpf(lp_ex,wn,.09)
  lp_mech=lerpf(lp_mech,wn,.26)
  var exhaust=(pulse*.78+fund*.48+lp_ex*(.45+.75*pulse))*subtle_wob
  var gearbox=(lp_mech-lp_ex)*(.14+.16*pulse)+sin(TAU*128.*t)*.035
  lp_out=lerpf(lp_out,exhaust+gearbox,.28)
  raw_f[i]=clampf(lp_out*.88,-1.,1.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var v=raw_f[i]
  if i<pad:
   v=lerpf(raw_f[n+i],v,float(i)/float(pad))
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*22500.))
 s.data=buf
 s.loop_mode=AudioStreamWAV.LOOP_FORWARD
 s.loop_begin=0
 s.loop_end=n
 return s

static func make_track_clatter_wav()->AudioStreamWAV:
 # Seamless 2.5s caterpillar half-track rolling rumble & soft metallic link/snow-pad cadence.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=2.5
 var n=int(dur*22050.)
 var pad=5512
 var tot=n+pad
 var raw_f=PackedFloat32Array()
 raw_f.resize(tot)
 var rng=RandomNumberGenerator.new()
 rng.seed=8307
 var lp1=0.
 var lp2=0.
 var lp3=0.
 var link_hz=12.0 # 30 exact track-pad impacts per 2.5s
 for i in tot:
  var t=float(i)/22050.
  var cyc=fposmod(t*link_hz,1.0)
  var clack_env=smoothstep(0.,.06,cyc)*exp(-cyc*9.5)
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.055)
  lp2=lerpf(lp2,wn,.18)
  lp3=lerpf(lp3,wn,.42)
  var road_rumble=lp1*1.95
  var snow_roll=(lp2-lp1)*(.55+.45*sin(TAU*link_hz*t))*.95
  var steel_link=((lp3-lp2)*.55+sin(TAU*420.*t)*.12+sin(TAU*760.*t)*.07)*clack_env*.58
  raw_f[i]=clampf((road_rumble+snow_roll+steel_link)*.82,-1.,1.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 for i in n:
  var v=raw_f[i]
  if i<pad:
   v=lerpf(raw_f[n+i],v,float(i)/float(pad))
  buf.encode_s16(i*2,int(clampf(v,-1.,1.)*18500.))
 s.data=buf
 s.loop_mode=AudioStreamWAV.LOOP_FORWARD
 s.loop_begin=0
 s.loop_end=n
 return s

static func load_wav_loop(path:String)->AudioStreamWAV:
 return load_pcm(path,true)

# Packed effects share the same PCM reader. Only continuous ambience and engines loop.
static func load_pcm(path:String,loop:bool=false)->AudioStreamWAV:
 var f=FileAccess.open(path,FileAccess.READ)
 if not f:return null
 var buf=f.get_buffer(f.get_length())
 if buf.size()<44:return null
 if buf.slice(0,4).get_string_from_ascii()!="RIFF" or buf.slice(8,12).get_string_from_ascii()!="WAVE":
  return null
 var pos=12
 var channels=1
 var rate=22050
 var bits=16
 var pcm=PackedByteArray()
 while pos+8<=buf.size():
  var cid=buf.slice(pos,pos+4).get_string_from_ascii()
  var csz=buf.decode_u32(pos+4)
  var dstart=pos+8
  var dend=mini(dstart+csz,buf.size())
  if cid=="fmt " and dend-dstart>=16:
   channels=buf.decode_u16(dstart+2)
   rate=buf.decode_u32(dstart+4)
   bits=buf.decode_u16(dstart+14)
  elif cid=="data":
   pcm=buf.slice(dstart,dend)
   break
  pos=dstart+csz+(csz&1)
 if pcm.is_empty():return null
 var wav=AudioStreamWAV.new()
 wav.format=AudioStreamWAV.FORMAT_16_BITS if bits==16 else AudioStreamWAV.FORMAT_8_BITS
 wav.mix_rate=rate
 wav.stereo=channels>=2
 wav.data=pcm
 var frame_bytes=maxi(1,(bits/8)*channels)
 if loop:
  wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
  wav.loop_begin=0
  wav.loop_end=int(pcm.size()/frame_bytes)
 return wav

static func make_wrench_wav()->AudioStreamWAV:
 # Metallic wrench clank + industrial breaker engagement buzz for elevator repair.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=1.25
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=9301
 var lp=0.
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp=lerpf(lp,wn,.18)
  var v=0.
  for hit_t in [0.02,0.28,0.56]:
   var dt=t-hit_t
   if dt>=0.:
    v+=(sin(TAU*680.*dt)*.36+sin(TAU*1420.*dt)*.22+sin(TAU*2380.*dt)*.14+wn*.38)*exp(-dt*24.)
  if t>.72:
   var bt=t-.72
   var hum=(sin(TAU*100.*bt)*.28+sin(TAU*200.*bt)*.14+lp*.35)*smoothstep(0.,.06,bt)*exp(-bt*2.4)
   v+=hum
  var tail=1.-smoothstep(dur-.06,dur,t)
  buf.encode_s16(i*2,int(clampf(v*tail*.85,-1.,1.)*25000.))
 s.data=buf
 return s

static func make_cable_snap_wav()->AudioStreamWAV:
 # Violent elevator rail snag + steel cable whip-snap + groaning metal tilt + brake slam.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=3.1
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=9302
 var lp=0.
 var mid=0.
 var ph=0.
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp=lerpf(lp,wn,.035)
  mid=lerpf(mid,wn,.22)
  var f_whip=lerpf(420.,110.,minf(1.,t*3.2))
  ph+=TAU*f_whip/22050.
  var snap=(wn*.85+sin(ph)*.55)*exp(-t*14.)
  var sub=sin(TAU*(58.-22.*minf(1.,t*1.4))*t)*exp(-t*2.6)*.65
  var groan=(sin(TAU*(178.+18.*sin(t*7.))*t)*.22+sin(TAU*315.*t)*.14+mid*.45)*smoothstep(.04,.22,t)*exp(-t*1.15)
  var clang=0.
  if t>.55:
   var ct=t-.55
   clang=(sin(TAU*240.*ct)*.35+sin(TAU*590.*ct)*.22+wn*.45)*exp(-ct*9.5)
  var v=(snap+sub+groan+clang+lp*2.2*exp(-t*1.1))*.82
  var tail=1.-smoothstep(dur-.15,dur,t)
  buf.encode_s16(i*2,int(clampf(v*tail,-1.,1.)*29000.))
 s.data=buf
 return s

static func make_paper_flutter_wav()->AudioStreamWAV:
 # Dozens of folded paper maps bursting into the canyon wind and fluttering away.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=3.6
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=9303
 var lp1=0.
 var lp2=0.
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  lp1=lerpf(lp1,wn,.08)
  lp2=lerpf(lp2,wn,.42)
  var paper_band=lp2-lp1
  var flut=.48+.52*absf(sin(TAU*11.5*t+sin(t*4.1)*1.8)*cos(TAU*7.2*t))
  var env=smoothstep(0.,.18,t)*exp(-maxf(0.,t-.55)*.78)
  var gust=lp1*1.4*smoothstep(0.,.35,t)*exp(-maxf(0.,t-.8)*.55)
  var v=(paper_band*1.85*flut*env+gust*.55)
  var tail=1.-smoothstep(dur-.25,dur,t)
  buf.encode_s16(i*2,int(clampf(v*tail,-1.,1.)*22000.))
 s.data=buf
 return s

static func make_lamp_switch_wav()->AudioStreamWAV:
 # Crisp high-voltage streetlamp relay clack + cold fluorescent ballast hum.
 var s=AudioStreamWAV.new()
 s.format=AudioStreamWAV.FORMAT_16_BITS
 s.mix_rate=22050
 var dur=.48
 var n=int(dur*22050.)
 var buf=PackedByteArray()
 buf.resize(n*2)
 var rng=RandomNumberGenerator.new()
 rng.seed=9304
 for i in n:
  var t=float(i)/22050.
  var wn=rng.randf_range(-1.,1.)
  var clack=(wn*.55+sin(TAU*1280.*t)*.45+sin(TAU*2650.*t)*.25)*exp(-t*65.)
  var hum=(sin(TAU*120.*t)*.22+sin(TAU*240.*t)*.11)*smoothstep(.008,.045,t)*exp(-t*5.5)
  var tail=1.-smoothstep(dur-.04,dur,t)
  buf.encode_s16(i*2,int(clampf((clack+hum)*tail,-1.,1.)*21000.))
 s.data=buf
 return s
