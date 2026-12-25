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
