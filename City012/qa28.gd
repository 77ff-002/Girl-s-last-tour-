extends RefCounted
# Automated Spacious Episode 1 Scavenge / Range / Airplane / 2-Phase Ration Crate / Chalk UI QA (--map-check --story28).

func room_view(h,id):
 if not "--rooms34" in OS.get_cmdline_user_args():return
 var visible=h.ui.visible
 h.ui.visible=false
 for j in 5:await h.get_tree().process_frame
 await RenderingServer.frame_post_draw
 var out=OS.get_executable_path().get_base_dir()+"/../Preview/"
 var tag="before" if "--prior34" in OS.get_cmdline_user_args() else "after"
 h.get_viewport().get_texture().get_image().save_png(out+"rooms34_"+tag+str(id)+".png")
 h.ui.visible=visible

func run(h):
 var errs=0
 h.city_start(true,false,0)
 for i in 12:await h.get_tree().physics_frame

 if "--share61" in OS.get_cmdline_user_args():
  await preload("res://qa61.gd").new().run(h)
  return
 if "--film36" in OS.get_cmdline_user_args():
  await preload("res://qa36.gd").new().run(h)
  return
 if "--sites35" in OS.get_cmdline_user_args():
  await preload("res://qa35.gd").new().run(h)
  return
 if "--fieldviews" in OS.get_cmdline_user_args():
  await preload("res://field_views.gd").new().run(h)
  return
 # 0. Verify real EP01 WAV loader + original anime BGM tracks + legacy bells/wind silenced!
 var w1=h.story.resolve_voice("ep01_01")
 var w9a=h.story.resolve_voice("ep01_09a")
 var w9b=h.story.resolve_voice("ep01_09b")
 var bgm_s=h.story.bgm.resolve_bgm("bgm_starry")
 var bgm_m=h.story.bgm.resolve_bgm("bgm_main")
 var bgm_e=h.story.bgm.resolve_bgm("bgm_eyes")
 var bgm_end=h.story.bgm.resolve_bgm("bgm_end")
 var bgm_sil=h.story.bgm.resolve_bgm("bgm_silence")
 var quiet_old=h.audio.bells.volume_db<=-75. and h.audio.wind.volume_db<=-75.
 var wav_ok=w1!=null and w1.format==AudioStreamWAV.FORMAT_16_BITS and w1.mix_rate==44100 and w9a!=null and w9a.get_length()>4.5 and w9b!=null and w9b.get_length()>9.0 and bgm_s!=null and bgm_s.get_length()>50. and bgm_m!=null and bgm_m.get_length()>300. and bgm_e!=null and bgm_e.get_length()>180. and bgm_end!=null and bgm_end.get_length()>240. and bgm_sil!=null and bgm_sil.get_length()>200. and quiet_old
 print("STORY_WAV_BGM ",wav_ok," starry=",snappedf(bgm_s.get_length(),.1) if bgm_s else 0.,"s main=",snappedf(bgm_m.get_length(),.1) if bgm_m else 0.,"s eyes=",snappedf(bgm_e.get_length(),.1) if bgm_e else 0.,"s end=",snappedf(bgm_end.get_length(),.1) if bgm_end else 0.,"s silence=",snappedf(bgm_sil.get_length(),.1) if bgm_sil else 0.,"s quiet_old=",quiet_old)
 if not wav_ok:errs+=1

 # 01. Tunnel dark dialogue (verify unified ChalkSubtitle rendering + active animation!)
 h.checkpoint=Vector3(722.,152.,1120.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 90:await h.get_tree().physics_frame
 # During GPU captures the mixer clock can trail physics after first shader compilation.
 # Sample within the first cue (1.20-5.25s), allowing the full 0.22s fade.
 if "--rooms34" in OS.get_cmdline_user_args():
  for i in 15:await h.get_tree().physics_frame
 var sub_v=h.story.sub_view
 var tun_ok=h.story.triggered.has("ep1_tunnel") and h.story.cur_clip_key=="ep01_01" and sub_v!=null and sub_v.visible and sub_v.fade_a>.5 and sub_v.shown_text!="" and h.toast!=null and h.story.bgm.cur_key==""
 print("STORY_TUNNEL ",tun_ok," clip=",h.story.cur_clip_key," sub=",h.story.cur_text," sub_a=",snappedf(sub_v.fade_a,.02) if sub_v else 0.," bgm=",h.story.bgm.cur_key)
 if not tun_ok:errs+=1
 await room_view(h,1)

 # 02. Tunnel exit + persistent starry night sky
 h.checkpoint=Vector3(500.,154.,1165.)
 h.last_yaw=atan2(25.5,18.9)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 18:await h.get_tree().physics_frame
 var exit_ok=h.story.triggered.has("ep1_exit_tunnel") and h.story.cur_clip_key=="ep01_02" and h.city.air.manual==2 and h.city.air.night>.95
 print("STORY_EXIT_NIGHT ",exit_ok," clip=",h.story.cur_clip_key)
 if not exit_ok:errs+=1

 # 03. Bridge-end Starry Sky slow scenic camera (12.5s) + original anime "星 空" + real 3D sky-dome meteors + starry BGM!
 h.checkpoint=Vector3(400.,152.,1105.)
 h.last_yaw=atan2(32.9,11.1)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 220:await h.get_tree().physics_frame
 var cam_pitch=rad_to_deg(asin(clampf((-h.cam.global_basis.z).y,-1.,1.)))
 var mt=float(h.style.sky_mat.get_shader_parameter("meteor_t"))
 var fx_ok=h.story.title_fx.active and h.story.title_fx.style=="starry_anime" and h.story.title_fx.alpha>.4 and mt>2.5 and h.story.bgm.cur_key=="bgm_starry"
 var t2=h.story.triggered.has("ep1_starry_sky") and h.story.is_scenic() and cam_pitch>20. and fx_ok and h.story.cur_clip_key=="ep01_03"
 print("STORY_STARRY ",t2," cam_pitch=",snappedf(cam_pitch,.1)," fx_alpha=",snappedf(h.story.title_fx.alpha,.02)," meteor_t=",snappedf(mt,.2)," bgm=",h.story.bgm.cur_key)
 if not t2:errs+=1
 h.story.skip_scenic()
 for i in 150:await h.get_tree().physics_frame

 # 04a. X1 South-East Yard: scavenge Backup Fuel Drum (fuel 0 -> 1)
 h.checkpoint=Vector3(398.,150.5,1164.)
 h.last_yaw=PI
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 25:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=h.story.chapter.fuel_pos+Vector3(0.,.92,.9)
 for i in 12:await h.get_tree().physics_frame
 var f_items=h.story.guide.active_callout_items("fuel")
 var f_pick=h.story.handle_interact()
 for i in 30:await h.get_tree().physics_frame
 var fuel_ok=f_pick and f_items.size()==1 and str(f_items[0].label)=="捡起备用汽油" and h.bag.count_of("fuel")==1 and not h.story.chapter.fuel_node.visible
 print("STORY_SCAVENGE_FUEL ",fuel_ok," fuel_qty=",h.bag.count_of("fuel")," pos=",h.story.chapter.fuel_pos)
 if not fuel_ok:errs+=1

 # 04b. X2 North-East Yard: scavenge 6.5mm Rifle Ammo (mag 0 -> 5, reserve 0 -> 10)
 var pre_mag=h.story.mag
 h.checkpoint=Vector3(394.,150.5,1048.)
 h.last_yaw=0.
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 25:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=h.story.chapter.ammo_pos+Vector3(0.,.92,.9)
 for i in 12:await h.get_tree().physics_frame
 var a_items=h.story.guide.active_callout_items("ammo")
 var a_pick=h.story.handle_interact()
 for i in 30:await h.get_tree().physics_frame
 var ammo_ok=pre_mag==0 and a_pick and a_items.size()==1 and str(a_items[0].label)=="捡起步枪子弹" and h.story.mag==5 and h.bag.count_of("ammo")==10
 print("STORY_SCAVENGE_AMMO ",ammo_ok," pre_mag=",pre_mag," mag=",h.story.mag," reserve=",h.bag.count_of("ammo")," pos=",h.story.chapter.ammo_pos)
 if not ammo_ok:errs+=1

 # 05. X3 North-Mid Open Plaza: shooting range -> chalk callout -> take rifle -> shoot can -> reload -> return rifle (ep01_05 @ 2.9s!)
 h.checkpoint=Vector3(274.,150.8,1072.)
 h.last_yaw=0.
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 25:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=h.bike.position+Vector3(1.8,.92,0.)
 for i in 18:await h.get_tree().physics_frame
 var b_items=h.story.guide.active_callout_items("bike")
 var b_labels=[]
 for it in b_items:b_labels.append(str(it.key)+" "+str(it.label))
 var took=h.story.handle_interact()
 for i in 30:await h.get_tree().physics_frame
 var bike_r=h.bike.find_child("BikeRifle",true,false)
 var swap_ok=took and h.story.yuuri_armed and h.stroll.control_yuuri and h.stroll.yuuri.has_rifle and bike_r!=null and not bike_r.visible
 print("STORY_YUURI_RIFLE ",swap_ok," armed=",h.story.yuuri_armed," bike_items=",b_labels)
 if not swap_ok:errs+=1
 h.story.toggle_aim()
 for i in 25:await h.get_tree().physics_frame
 var can_p=h.story.cans[2].node.global_position+Vector3(0.,.11,0.)
 for step in 4:
  var to_can=(can_p-h.cam.global_position).normalized()
  h.player.rotation.y=atan2(-to_can.x,-to_can.z)
  h.pitch=asin(clampf(to_can.y,-.9,.9))
  for i in 4:await h.get_tree().physics_frame
 var can_home=h.story.cans[2].node.position
 var fired=h.story.fire()
 var bark_ok=h.story.pending_bark_key=="ep01_hit_1"
 for i in 25:await h.get_tree().physics_frame
 var moved=h.story.cans[2].node.position.distance_to(can_home)
 var shoot_ok=fired and bark_ok and h.story.mag==4 and h.story.cans_hit==1 and moved>.5
 print("STORY_SHOOT ",shoot_ok," mag=",h.story.mag," hits=",h.story.cans_hit," can_moved=",snappedf(moved,.02))
 if not shoot_ok:errs+=1
 var ammo_pre=h.bag.count_of("ammo")
 var started_rl=h.story.start_reload()
 for i in 95:await h.get_tree().physics_frame
 var rl_ok=started_rl and h.story.mag==5 and h.bag.count_of("ammo")==ammo_pre-1
 print("STORY_RELOAD ",rl_ok," mag=",h.story.mag," ammo=",h.bag.count_of("ammo"),"/",ammo_pre)
 if not rl_ok:errs+=1
 h.story.toggle_aim()
 h.player.position=h.bike.position+Vector3(1.8,.92,0.)
 for i in 10:await h.get_tree().physics_frame
 var put_back=h.story.handle_interact()
 for i in 20:await h.get_tree().physics_frame
 var back_ok=put_back and not h.story.yuuri_armed and bike_r.visible and h.story.cur_clip_key=="ep01_05" and h.story.clip_clock>=2.9
 print("STORY_RETURN_RIFLE ",back_ok," clip=",h.story.cur_clip_key," clock=",snappedf(h.story.clip_clock,.2))
 if not back_ok:errs+=1

 # 06. Weapons graveyard
 h.story.clip_playing=false
 h.checkpoint=Vector3(286.,152.5,1116.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 20:await h.get_tree().physics_frame
 var w_ok=h.story.triggered.has("ep1_weapons_field") and h.story.cur_clip_key=="ep01_06"
 print("STORY_WEAPONS ",w_ok," clip=",h.story.cur_clip_key)
 if not w_ok:errs+=1

 # 07. Giant bomber airplane: natural voice ep01_07 with NO forced closeup / NO scenic takeover!
 h.story.clip_playing=false
 h.checkpoint=Vector3(258.,152.2,1122.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 25:await h.get_tree().physics_frame
 var plane_ok=h.story.triggered.has("ep1_airplane") and h.story.cur_clip_key=="ep01_07" and not h.story.is_scenic() and not h.story.title_main.visible
 print("STORY_AIRPLANE_FREE ",plane_ok," scenic=",h.story.is_scenic()," clip=",h.story.cur_clip_key)
 if not plane_ok:errs+=1

 # 09a -> 09b. Outside giant airplane: approach triggers ep01_09a ("咦，小千，这边这个呢？") -> F opens crate, reveals rations, plays ep01_09b!
 h.story.clip_playing=false
 h.checkpoint=Vector3(250.,152.0,1124.5)
 h.last_yaw=PI
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 25:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=h.story.ration_pos+Vector3(0.,.92,1.2)
 for i in 16:await h.get_tree().physics_frame
 var spot_ok=h.story.triggered.has("ep1_crate_spot") and h.story.cur_clip_key=="ep01_09a" and not h.story.ration_node.visible
 var r_items=h.story.guide.active_callout_items("ration")
 var r_ui_ok=r_items.size()==1 and str(r_items[0].label)=="打开补给箱" and b_items.size()==2
 print("STORY_CRATE_SPOT ",spot_ok," ui=",r_ui_ok," clip=",h.story.cur_clip_key," r_hidden_pre=",not h.story.ration_node.visible)
 if not spot_ok or not r_ui_ok:errs+=1
 var opened=h.story.handle_interact()
 var revealed_now=h.story.ration_node.visible and h.story.cur_clip_key=="ep01_09b"
 # Fast-forward chapter timer past 8.1s ("一、二、起！") to verify Chito lift & crate pack-away!
 h.story.chapter.update(8.15)
 var lifted_ok=h.stroll.chito.pickup_t>=0.
 h.story.chapter.update(.65)
 var t3=opened and revealed_now and lifted_ok and not h.story.ration_node.visible and h.story.rations_count==2
 print("STORY_RATION_OPEN ",t3," clip=",h.story.cur_clip_key," lifted=",lifted_ok," count=",h.story.rations_count)
 if not t3:errs+=1

 var r_before=h.bag.count_of("ration")
 h.bag.open()
 var used=h.bag.use_item("ration")
 h.bag.close()
 var bag_ok=r_before==3 and used and h.bag.count_of("ration")==2 and h.state=="play"
 print("STORY_BAG ",bag_ok," before=",r_before," after=",h.bag.count_of("ration"))
 if not bag_ok:errs+=1

 # 08. West snowfield war & food dialogue -> after final line ends, Dawn White Flash transitions Night -> Clear Daytime!
 h.story.clip_playing=false
 h.checkpoint=Vector3(168.,152.5,1063.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 20:await h.get_tree().physics_frame
 var war_ok=h.story.triggered.has("ep1_food_war") and h.story.cur_clip_key=="ep01_08"
 print("STORY_FOOD_WAR ",war_ok," clip=",h.story.cur_clip_key)
 if not war_ok:errs+=1
 # Finish final EP01 dialogue and step through Dawn White Flash (1.1s wait + 1.3s rise to peak white + 2.5s fade out).
 h.message=""
 h.timer=0.
 h.story.clip_playing=false
 for i in 75:await h.get_tree().physics_frame
 var flash_started=h.story.title_fx.dawn_active
 h.story.title_fx.tick_dawn(1.3)
 var swapped_day=h.story.chapter.chapter_done and h.city.air.manual==0 and h.city.air.night<.05 and h.city.air.wash>.95
 h.story.title_fx.tick_dawn(2.6)
 for i in 45:await h.get_tree().physics_frame
 var flash_ended=not h.story.title_fx.dawn_active and h.city.air.manual==0 and h.city.air.night<.05
 var bgm_fading=h.story.bgm.cur_key=="" and h.story.bgm.master_gain<.96 and h.story.bgm.fade_out_dur>=10.0
 var no_end_banner=h.message==""
 var dawn_ok=flash_started and swapped_day and flash_ended and bgm_fading and no_end_banner
 print("STORY_CH1_DAWN ",dawn_ok," started=",flash_started," day=",swapped_day," ended=",flash_ended," no_banner=",no_end_banner," bgm_fade=",snappedf(h.story.bgm.master_gain,.02)," fade_s=",snappedf(h.story.bgm.fade_out_dur,.1)," night=",snappedf(h.city.air.night,.02))
 if not dawn_ok:errs+=1

 # Verify 3D spatial voice positioning (Chito vs Yuuri distinct), soft footsteps & non-repeating BGM!
 var p_chito=h.story.speaker_world_pos(0)
 var p_yuuri=h.story.speaker_world_pos(1)
 var SfxChk=preload("res://sfx_synth.gd")
 var step_s=SfxChk.make_footstep_wav(0,true)
 var step_c=SfxChk.make_footstep_wav(1,false)
 var amb_w=SfxChk.make_ambient_wind_wav()
 var eng_w=SfxChk.load_wav_loop("res://bgm/sfx_kettenkrad.wav")
 var bgm_non_loop=(bgm_s is AudioStreamOggVorbis and not bgm_s.loop) and (bgm_m is AudioStreamOggVorbis and not bgm_m.loop) and (bgm_e is AudioStreamOggVorbis and not bgm_e.loop)
 # Verify sequential zero-overlap cinema transition (fade-out -> silent breath -> fade-in) & non-interrupt guard!
 var bm=h.story.bgm
 bm.fade_to_silence(.25,0.)
 bm.update(.3,h.story)
 bm.cue("bgm_main",-14.5,.4,.6,.5,true)
 bm.update(.5,h.story)
 var seq_a=bm.cur_key=="bgm_main" and bm.state==bm.ST_PLAYING
 # Non-interrupting cue must NEVER cut off a currently playing studio track mid-phrase!
 bm.cue("bgm_silence",-14.5,.4,.6,.5,false)
 var no_cut=bm.cur_key=="bgm_main" and bm.state==bm.ST_PLAYING
 bm.cue("bgm_eyes",-12.5,.4,.6,.5,true)
 bm.update(.3,h.story)
 var seq_fade=bm.state==bm.ST_FADING_OUT and bm.cur_key=="" and bm.active_key=="bgm_main"
 bm.update(.5,h.story)
 var seq_breath=bm.state==bm.ST_BREATHING and bm.active_key==""
 bm.update(.6,h.story)
 var seq_in=bm.state==bm.ST_PLAYING and bm.cur_key=="bgm_eyes"
 bm.fade_to_silence(.25,0.)
 bm.update(.3,h.story)
 var seq_ok=seq_a and no_cut and seq_fade and seq_breath and seq_in
 var amb_ok=amb_w.get_length()>5.5 and eng_w!=null and eng_w.get_length()>6.5 and (h.audio.motor is AudioStreamPlayer3D) and h.audio.motor.volume_db>-25. and not h.audio.tracks.playing
 var audio3d_ok=p_chito.distance_to(p_yuuri)>.45 and step_s.get_length()>.12 and step_c.get_length()>.10 and bgm_non_loop and seq_ok and amb_ok
 print("STORY_AUDIO_3D ",audio3d_ok," sep=",snappedf(p_chito.distance_to(p_yuuri),.02)," non_loop=",bgm_non_loop," seq_cinema=",seq_ok," amb=",amb_ok," mot_db=",snappedf(h.audio.motor.volume_db,.1))
 if not audio3d_ok:errs+=1

 var rg_started=h.story.trigger_route_guide()
 for i in 60:await h.get_tree().physics_frame
 var rg_mid=h.story.guide.route_active and h.story.guide.route_mesh_node.visible and h.story.guide.route_points.size()>=15 and h.story.guide.route_t>.9 and h.story.guide.route_has_beacon
 h.story.guide.update(7.0)
 var rg_done=not h.story.guide.route_active and not h.story.guide.route_mesh_node.visible
 var rg_ok=rg_started and rg_mid and rg_done
 print("STORY_CHALK_ROUTE ",rg_ok," pts=",h.story.guide.route_points.size()," beacon=",h.story.guide.route_has_beacon," goal=",h.story.guide.route_goal_label)
 if not rg_ok:errs+=1

 var snow=h.city.air.snow
 var fixed_ok=not snow.legacy_sheet and not snow.sheet.visible and snow.fixed.root.get_child_count()>0 and snow.fixed.depth_at(Vector3(350,682,-1136))>.01
 print("STORY_FIXED_SNOW ",fixed_ok)
 if not fixed_ok:errs+=1

 # Verify Episode 2 Blizzard weather: driving snow & wind curtains active while volumetric ground sheet stays OFF!
 h.city.air.set_weather(h.city.air.Weather.BLIZZARD)
 for i in 90:await h.get_tree().physics_frame
 var bliz_ok=h.city.air.blizzard>.55 and h.city.air.snow.cloud[0].visible and h.city.air.snow.cloud[1].visible and not h.city.air.snow.sheet.visible
 print("STORY_BLIZZARD ",bliz_ok," bliz=",snappedf(h.city.air.blizzard,.02)," c0=",h.city.air.snow.cloud[0].visible," c1=",h.city.air.snow.cloud[1].visible," sheet=",h.city.air.snow.sheet.visible)
 if not bliz_ok:errs+=1

 # Verify Dam (places[1]) collision integrity, upgraded sunlit water, wading ripples/splashes & voice-triggered Dam Rainbow!
 h.city.air.set_weather(h.city.air.Weather.CLEAR)
 h.city.air.set_light(h.city.air.Light.DAY)
 var dam_w=h.city.places[1]
 var dam_o=dam_w.position
 h.checkpoint=dam_o+Vector3(128.,31.6,-100.)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 12:await h.get_tree().physics_frame
 var spc=h.get_world_3d().direct_space_state
 var excl=[h.player.get_rid()]
 var no_wall_109=spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(114.,32.6,-100.),dam_o+Vector3(104.,32.6,-100.),1,excl)).is_empty()
 var no_wall_157=spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(152.,32.6,-100.),dam_o+Vector3(162.,32.6,-100.),1,excl)).is_empty()
 var upper_west_floor=not spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(20.,33.5,-4.),dam_o+Vector3(20.,29.5,-4.),1,excl)).is_empty()
 var upper_east_stair=not spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(155.,33.5,-8.),dam_o+Vector3(155.,29.5,-8.),1,excl)).is_empty()
 h.checkpoint=dam_o+Vector3(144.,-.29,48.)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 12:await h.get_tree().physics_frame
 var no_cage_w=spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(138.,.5,48.),dam_o+Vector3(128.,.5,48.),1,excl)).is_empty()
 var no_cage_n=spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(144.,.5,40.),dam_o+Vector3(144.,.5,28.),1,excl)).is_empty()
 var no_cage_s=spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(144.,.5,56.),dam_o+Vector3(144.,.5,68.),1,excl)).is_empty()
 var basin_west=not spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(-60.,2.,60.),dam_o+Vector3(-60.,-3.,60.),1,excl)).is_empty()
 var basin_near_falls=not spc.intersect_ray(PhysicsRayQueryParameters3D.create(dam_o+Vector3(40.,2.,15.),dam_o+Vector3(40.,-3.,15.),1,excl)).is_empty()
 var dam_ok=no_wall_109 and no_wall_157 and upper_west_floor and upper_east_stair and no_cage_w and no_cage_n and no_cage_s and basin_west and basin_near_falls
 var dw=dam_w.dam_water
 var water_ok=dw!=null and dw.fish_list.size()==12 and dw.root.find_child("DamOutfallJets",true,false)!=null and dw.root.find_child("PipeBathStream",true,false)!=null and dw.root.find_child("BasinWaterSurface",true,false)!=null and dw.root.find_child("DamRainbow",true,false)!=null
 # Verify wading detection (shallow basin true, dry islet top false), expanding ripples + splash pool, wading SFX & voice-triggered Dam Rainbow!
 var wade_in=dw!=null and dw.is_in_water(dam_o+Vector3(144.,-.29,40.))
 var islet_dry=dw!=null and not dw.is_in_water(dam_o+Vector3(143.,.22,51.))
 var rb_hidden_init=dw!=null and not dw.rainbow_active and not dw.rainbow_node.visible and dw.rainbow_reveal<=.001
 var surge_dry_init=dw!=null and not dw.outfall_active and not dw.jets_node.visible and dw.outfall_flow<=.001
 if dw:
  dw.on_footstep(dam_o+Vector3(144.,-.29,40.),.8,false)
  dw.on_footstep(dam_o+Vector3(145.,-.29,41.),1.,true,7.5)
 h.story.trigger_beat({"id":"qa_dam_rainbow_voice","dam_surge":true,"surge_delay":0.0,"dam_rainbow":true,"rainbow_delay":0.0})
 for i in 120:await h.get_tree().physics_frame
 var rip_active=dw!=null and dw.ripples[0].w>.5 and dw.splash_node!=null
 var rb_revealed=dw!=null and dw.rainbow_active and dw.rainbow_node.visible and dw.rainbow_reveal>.45
 var surge_active_ok=dw!=null and dw.outfall_active and dw.jets_node.visible and dw.outfall_flow>.9 and dw.outfall_impact>.5
 var Sfx28=preload("res://sfx_synth.gd")
 var wade_sfx_ok=Sfx28.make_wade_step_wav().get_length()>.2 and Sfx28.make_water_splash_wav().get_length()>.4
 var fx_water_ok=wade_in and islet_dry and rip_active and rb_hidden_init and rb_revealed and surge_dry_init and surge_active_ok and wade_sfx_ok
 print("STORY_DAM_WALK ",dam_ok," water=",water_ok," wade_fx=",fx_water_ok," surge=",[surge_dry_init,surge_active_ok]," rb_init_off=",rb_hidden_init," rb_reveal=",snappedf(dw.rainbow_reveal,.02) if dw else 0.," fish=",dw.fish_list.size() if dw else 0," w109=",no_wall_109," w157=",no_wall_157," uw=",upper_west_floor," ue=",upper_east_stair," cage=",[no_cage_w,no_cage_n,no_cage_s]," basin=",[basin_west,basin_near_falls])
 if not dam_ok or not water_ok or not fx_water_ok:errs+=1

 # Verify Episode 2 V1 full flow: 12 curated WAVs -> Blizzard road -> Pipe Bath -> Warehouse Campfire (Morning Clear) -> Dam -> Rainbow -> Fish Pickup!
 var ep2_wavs_ok=true
 for ei in range(1,13):
  var ew=h.story.resolve_voice("ep02_%02d"%ei)
  if ew==null or ew.get_length()<2.5:ep2_wavs_ok=false
 var ch2=h.story.ch02
 if dw:dw.hide_rainbow()
 h.story.clip_playing=false
 h.checkpoint=Vector3(-44.,152.1,1148.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 18:await h.get_tree().physics_frame
 var ep2_bliz_beat=h.story.triggered.has("ep2_blizzard_start") and h.story.cur_clip_key=="ep02_01" and h.city.air.preset==h.city.air.Weather.BLIZZARD
 # Pipe Bath interactive vignette test
 h.story.clip_playing=false
 h.checkpoint=Vector3(-272.,152.1,1209.)
 h.last_yaw=-PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 20:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=Vector3(-271.2,152.92,1209.)
 for i in 15:await h.get_tree().physics_frame
 var hot_ok=h.story.triggered.has("ep2_hot_water")
 var parked_before=h.bike.transform
 var bath_enter=h.story.handle_interact()
 h.story.title_fx.tick_dawn(.55)
 h.story.title_fx.tick_dawn(.60)
 for i in 10:await h.get_tree().physics_frame
 await room_view(h,2)
 var bath_active=(ch2.scene_mode=="bath" and not h.stroll.chito.helmet.visible) or (ch2.scene_mode=="film" and is_instance_valid(ch2.film) and ch2.film.player.is_playing())
 if not preload("res://qa35.gd").new().verify(h):errs+=1
 h.story.vignette_action()
 h.story.vignette_exit()
 h.story.title_fx.tick_dawn(.55)
 h.story.title_fx.tick_dawn(.60)
 var bath_ok=h.bike.visible and hot_ok and bath_enter and bath_active and ch2.bath_done and ch2.scene_mode=="" and h.stroll.chito.helmet.visible
 # Warehouse Campfire interactive vignette -> stoke book -> rest to sunny morning!
 h.player.position=Vector3(-271.2,152.92,1255.)
 for i in 15:await h.get_tree().physics_frame
 var camp_enter=h.story.handle_interact()
 h.story.title_fx.tick_dawn(.60)
 h.story.title_fx.tick_dawn(.60)
 for i in 10:await h.get_tree().physics_frame
 await room_view(h,3)
 var camp_active=ch2.scene_mode=="camp" and ch2.staged34 and ch2.diary34.visible
 h.story.vignette_action()
 var stoked_ok=ch2.camp_stoke_count==1
 h.story.vignette_exit()
 h.story.title_fx.tick_dawn(1.3)
 h.story.title_fx.tick_dawn(1.4)
 var camp_ok=h.bike.transform.is_equal_approx(parked_before) and not ch2.staged34 and not ch2.diary34.visible and camp_enter and camp_active and stoked_ok and ch2.camp_done and ch2.scene_mode=="" and h.city.air.preset==h.city.air.Weather.CLEAR
 # Shallow water Rainbow Talk (ep02_11) -> Rainbow bloom + Open-Sky Scenic Gaze + Story Fish Pickup (ep02_12 -> bag "fish")!
 h.story.clip_playing=false
 h.story.triggered["ep2_water_blue"]=true
 h.story.triggered["ep2_water_watch"]=true
 h.player.position=ch2.RAINBOW_SPOT_POS+Vector3(0.,.92,0.)
 for i in 20:await h.get_tree().physics_frame
 var rb_beat_ok=h.story.triggered.has("ep2_rainbow_talk") and h.story.cur_clip_key=="ep02_11" and dw.rainbow_active
 # Advance ep02_11 past t=29.8s to verify rainbow reveal & OUTWARD open-sky (+Z) scenic camera direction!
 h.story.clip_clock=30.5
 if dw:
  dw.rainbow_delay=0.
  dw.rainbow_reveal=1.
 for i in 120:await h.get_tree().physics_frame
 var cam_fwd=-h.cam.global_basis.z
 var rb_dir_ok=h.story.is_scenic() and cam_fwd.z>.75 and cam_fwd.y>.12
 h.story.skip_scenic()
 for i in 105:await h.get_tree().physics_frame
 h.story.clip_playing=false
 h.player.position=ch2.STORY_FISH_POS+Vector3(.6,.92,.4)
 for i in 15:await h.get_tree().physics_frame
 var fish_pick=h.story.handle_interact()
 for i in 30:await h.get_tree().physics_frame
 var fish_ok=fish_pick and ch2.fish_picked and h.story.cur_clip_key=="ep02_12" and h.bag.count_of("fish")==1
 var ep2_all_ok=ep2_wavs_ok and ep2_bliz_beat and bath_ok and camp_ok and rb_beat_ok and rb_dir_ok and fish_ok
 print("STORY_EP02 ",ep2_all_ok," wavs12=",ep2_wavs_ok," bliz=",ep2_bliz_beat," bath=",bath_ok," camp=",camp_ok," rb=",rb_beat_ok," rb_dir=",rb_dir_ok," cam_fwd=",cam_fwd," fish=",fish_ok)
 if not ep2_all_ok:errs+=1

 # 12. Episode 3 (Ch02->Ch03 route handoff, valid chalk callouts with zero <null>, Kanazawa dialogue, etc.)
 var ch3=h.story.ch03
 var ep3_wavs_ok=ch3!=null
 if ep3_wavs_ok:
  for i in range(1,19):
   if h.story.resolve_voice("ep03_%02d"%i)==null:
    ep3_wavs_ok=false
    break
 # Immediately after Episode 2 fish pickup at the Dam, pressing Z must guide straight into Episode 3 (NOT "all_done")!
 var ch2_to_ch3_goal=h.story.guide._resolve_goal()
 var handoff_ok=not ch2_to_ch3_goal.is_empty() and ch2_to_ch3_goal.get("pos")==ch3.LOOKOUT and not bool(ch2_to_ch3_goal.get("all_done",false))
 # Road -> Cigarette -> Collapse -> Kanazawa Callout & Dialogue -> Join -> Depot -> Tower Dusk
 h.story.clip_playing=false
 h.player.position=ch3.LOOKOUT+Vector3.UP*.9
 for i in 12:await h.get_tree().physics_frame
 var ep3_road_ok=h.story.reached("ep3_road_bridge") and h.city.air.manual==h.city.air.Light.DAY and h.story.is_scenic()
 h.story.skip_scenic()
 for i in 98:await h.get_tree().physics_frame
 h.story.clip_playing=false
 h.player.position=ch3.CIGARETTE_POS+Vector3(5.2,.9,0.)
 for i in 8:await h.get_tree().physics_frame
 var cig_items=h.story.guide.active_callout_items("ep3_cig")
 var cig_ui_ok=cig_items.size()==1 and cig_items[0] is Dictionary and str(cig_items[0].get("key",""))=="F" and str(cig_items[0].get("label",""))=="查看烟头"
 var cig_ok=cig_ui_ok and h.story.handle_interact() and ch3.cigarette_seen and h.story.reached("ep3_cigarette")
 h.story.clip_playing=false
 h.player.position=Vector3(-818.,152.9,1004.)
 for i in 22:await h.get_tree().physics_frame
 var collapse_ok=h.story.reached("ep3_collapse") and (h.city.breach.switch_delay>=0. or h.city.breach.fx!=null or h.city.breach.fallen)
 h.city.breach.switch_bridge(true)
 h.story.clip_playing=false
 for i in 4:await h.get_tree().physics_frame
 var dust_ok=h.story.cur_clip_key=="ep03_04" and not h.city.breach.joined
 h.story.clip_playing=false
 h.player.position=Vector3(-801.,152.97,976.8)
 for i in 8:await h.get_tree().physics_frame
 var k_items=h.story.guide.active_callout_items("ep3_kanazawa")
 var k_ui_ok=k_items.size()==1 and k_items[0] is Dictionary and str(k_items[0].get("key",""))=="F" and str(k_items[0].get("label",""))!=""
 var k_talk_ok=k_ui_ok and h.story.handle_interact() and h.story.cur_clip_key=="ep03_05" and h.story.clip_clock>=9.5
 h.story.clip_playing=false
 h.story.skip_scenic()
 for i in 85:await h.get_tree().physics_frame
 var k_join_talk=h.story.handle_interact() and h.story.cur_clip_key=="ep03_06" and not h.city.breach.joined
 h.story.clip_playing=false
 for i in 4:await h.get_tree().physics_frame
 var join_ok=dust_ok and k_talk_ok and k_join_talk and h.city.breach.joined
 h.bag.fuel_pct=35.
 h.player.position=Vector3(-905,164.6,966)
 for i in 4:await h.get_tree().physics_frame
 var intro=h.story.cur_clip_key=="ep03_07"
 h.story.clip_playing=false
 h.player.position=ch3.DEPOT_POS+Vector3.UP*.9
 for i in 5:await h.get_tree().physics_frame
 var depot_ok=intro and h.story.cur_clip_key=="ep03_08" and not h.story.reached("ep3_depot_talk")
 h.story.clip_playing=false
 depot_ok=depot_ok and h.story.handle_interact() and h.bag.fuel_pct>=99. and not h.story.reached("ep3_depot_talk")
 h.player.position=ch3.WARD_ENTRY+Vector3.UP*.9
 for i in 4:await h.get_tree().physics_frame
 depot_ok=depot_ok and h.story.cur_clip_key=="ep03_09" and h.city.air.manual==h.city.air.Light.DAY
 h.player.position=Vector3(-1136,152.9,937)
 for i in 4:await h.get_tree().physics_frame
 depot_ok=depot_ok and not h.story.reached("ep3_tower_arrive")
 h.story.clip_playing=false
 for i in 4:await h.get_tree().physics_frame
 var dusk_ok=h.city.air.manual==h.city.air.Light.DUSK and h.story.cur_clip_key=="ep03_10"
 var lift_blocked=h.story.handle_lift_interact() and not ch3.lift_repaired
 h.story.skip_scenic()
 for i in 98:await h.get_tree().physics_frame
 h.story.clip_playing=false
 h.player.position=Vector3(-1136,152.9,899)
 for i in 4:await h.get_tree().physics_frame
 lift_blocked=lift_blocked and h.story.cur_clip_key=="ep03_11" and h.story.handle_lift_interact() and not ch3.lift_repaired
 h.story.clip_playing=false
 lift_blocked=lift_blocked and h.story.handle_lift_interact() and not ch3.lift_repaired
 # All three mechanical components must be installed at the control box.
 for part in ch3.REPAIR_PARTS:
  h.player.position=part.pos+Vector3(.4,.9,.4)
  for i in 4:await h.get_tree().physics_frame
  h.story.handle_interact()
 var parts_ok=ch3._parts_count()==3 and h.bag.count_of("lift_part")==3
 h.player.position=ch3.TOWER_CTRL_POS+Vector3(.5,.9,.5)
 for i in 4:await h.get_tree().physics_frame
 var repair_ok=h.story.handle_interact() and ch3.lift_repaired and h.bag.count_of("lift_part")==0
 # Elevator ride -> mid-ride tilt malfunction -> 48 scattering maps -> night recovery
 h.story.clip_playing=false
 h.player.position=h.city.lower+Vector3(0.,.79,0.)
 h.city.begin_lift()
 for i in 8:await h.get_tree().physics_frame
 var lift_start_ok=h.city.lifting and h.story.reached("ep3_lift_ride")
 h.story.clip_playing=false
 h.city.lift_phase=.30
 for i in 8:await h.get_tree().physics_frame
 h.story.clip_clock=32.5
 if h.story.voice_player and h.story.voice_player.playing:h.story.voice_player.seek(32.5)
 for i in 22:await h.get_tree().physics_frame
 var tilt_ok=ch3._snap_fired and h.city.lift_paused_by_story and absf(h.city.lift_tilt_rad)>.15 and absf(h.city.places[2].tower.cabin.rotation.z)>.15
 h.story.clip_playing=false
 for i in 90:await h.get_tree().physics_frame
 h.story.clip_playing=false
 for i in 75:await h.get_tree().physics_frame
 h.story.clip_clock=1.2
 if h.story.voice_player and h.story.voice_player.playing:h.story.voice_player.seek(1.2)
 for i in 24:await h.get_tree().physics_frame
 var paper63=preload("res://sfx_synth.gd").load_pcm("res://bgm/sfx_maps63.wav")
 var dock63=preload("res://sfx_synth.gd").load_pcm("res://bgm/sfx_dock63.wav")
 var mix63=paper63 and dock63 and paper63.get_length()>7. and dock63.get_length()>1. and paper63.loop_mode==0 and dock63.loop_mode==0 and h.story.scene_motor_db< -15.
 var maps_ok=ch3._maps_spawned and ch3._falling_maps.size()==48 and h.city.breach.guest.panic_reach>.08
 if "--ep03shots" in OS.get_cmdline_user_args() and not h.silent_test:
  var sdir="C:/Users/33709/.gemini/antigravity/brain/d0661e5a-be36-4184-bf7c-809bff35d4cf/scratch/ep03_qa/"
  DirAccess.make_dir_recursive_absolute(sdir)
  h.cam.position=h.bike.global_position+Vector3(-4.2,2.4,-4.5)
  h.cam.look_at(h.bike.global_position+Vector3(-.6,.6,-.4))
  for _f in 3:await h.get_tree().process_frame
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(sdir+"01_tilted_maps.jpg",.92)
 h.story.clip_playing=false
 var fx=h.story.title_fx
 var cut_phase=h.city.lift_phase
 var black_landing=false
 var held_position=true
 for i in 150:
  await h.get_tree().physics_frame
  if h.city.lifting:
   held_position=held_position and is_equal_approx(h.city.lift_phase,cut_phase) and h.city.air.manual==h.city.air.Light.DUSK
  elif not black_landing:
   mix63=mix63 and ch3._dock_age==0. and h.story.scene_wind_db< -35. and h.story.scene_motor_db< -35.
   black_landing=fx.dawn_active and fx.dawn_alpha==1. and fx.dawn_col==Color.BLACK and fx.canvas.get_parent()==h.overlay
   break
 for i in 48:await h.get_tree().physics_frame
 var night_recover_ok=held_position and black_landing and not fx.dawn_active and not h.city.lifting and not h.city.lift_paused_by_story and not h.city.lift_story_locked
 night_recover_ok=night_recover_ok and h.checkpoint.is_equal_approx(h.city.upper_port) and h.bike.position.distance_to(h.city.upper_port)<2. and h.city.air.manual==h.city.air.Light.NIGHT and h.city.air.night>.95
 night_recover_ok=night_recover_ok and absf(h.city.lift_tilt_rad)<.001 and ch3.acting.mode=="" and not h.riders.hidden_for_scene and h.city.breach.joined and not h.story.reached("ep3_lamps_on")
 night_recover_ok=night_recover_ok and h.bike.basis.z.dot(h.city.upper_port.direction_to(ch3.UPPER_LAMPS_POS))>.9
 print("CUT62 held=",held_position," black=",black_landing," top=",h.checkpoint," bike=",h.bike.position," night=",h.city.air.night," crew=",h.city.breach.joined)
 # Upper-deck sequential streetlamp cascade + ration share + camera gift & farewell
 h.story.clip_playing=false
 h.player.position=ch3.UPPER_LAMPS_POS+Vector3(0.,.9,0.)
 for i in 150:await h.get_tree().physics_frame
 mix63=mix63 and ch3._dock_age<0. and h.story.scene_motor_db==0. and h.story.scene_wind_db==0.
 print("MIX63 nonloop, cut and release ",mix63)
 if not mix63:errs+=1
 var lamps_ok=h.story.reached("ep3_lamps_on") and ch3.lamps_lit and ch3._lamp_groups.size()>=6 and ch3._lamps_lit_count>=1 and h.story.is_scenic()
 if "--ep03shots" in OS.get_cmdline_user_args() and not h.silent_test:
  var sdir2="C:/Users/33709/.gemini/antigravity/brain/d0661e5a-be36-4184-bf7c-809bff35d4cf/scratch/ep03_qa/"
  for _f in 3:await h.get_tree().process_frame
  await RenderingServer.frame_post_draw
  h.get_viewport().get_texture().get_image().save_jpg(sdir2+"02_lamps_night.jpg",.92)
 h.story.skip_scenic()
 for i in 95:await h.get_tree().physics_frame
 h.story.clip_playing=false
 ch3._trigger_by_id("ep3_share_food")
 h.story.clip_playing=false
 ch3._trigger_by_id("ep3_camera_farewell")
 ch3._farewell_t=12.0
 for i in 6:await h.get_tree().physics_frame
 var cam_ok=ch3.camera_received and h.bag.count_of("camera")==1 and h.city.breach.guest.camera_gifted
 ch3._farewell_t=33.0
 for i in 6:await h.get_tree().physics_frame
 var farewell_ok=ch3.is_done() and not h.city.breach.joined and h.city.breach.rack.position.length()<.01
 var ep3_all_ok=ep3_wavs_ok and handoff_ok and ep3_road_ok and cig_ok and collapse_ok and join_ok and depot_ok and dusk_ok and lift_blocked and parts_ok and repair_ok and lift_start_ok and tilt_ok and maps_ok and night_recover_ok and lamps_ok and cam_ok and farewell_ok
 print("STORY_EP03 ",ep3_all_ok," handoff=",handoff_ok," wavs18=",ep3_wavs_ok," road=",ep3_road_ok," cig=",cig_ok," blast=",collapse_ok," join=",join_ok," depot=",depot_ok," dusk=",dusk_ok," blocked=",lift_blocked," parts=",parts_ok," repair=",repair_ok," lift=",lift_start_ok," tilt=",tilt_ok," maps=",maps_ok," night=",night_recover_ok," lamps=",lamps_ok," cam=",cam_ok," farewell=",farewell_ok)
 if not ep3_all_ok:errs+=1

 print("STORY28 ERRORS ",errs)
 h.leave()
