extends RefCounted
# Automated Episode 1 Canon Order / Backpack / Type 38 Rifle / Chalk UI QA suite (--map-check --story28).

func run(h):
 var errs=0
 h.city_start(true,false,0)
 for i in 12:await h.get_tree().physics_frame

 # 0. Verify real EP01 pure-vocal WAV loader parses 16-bit 44100Hz PCM cleanly & tunnel voice triggers!
 var w_test=h.story.resolve_voice("ep01_01")
 var w_hit=h.story.resolve_voice("ep01_hit_1")
 var wav_ok=w_test!=null and w_test.format==AudioStreamWAV.FORMAT_16_BITS and w_test.mix_rate==44100 and w_test.get_length()>15. and w_hit!=null and w_hit.get_length()>.8
 print("STORY_WAV ",wav_ok," ep01_01=",snappedf(w_test.get_length(),.01) if w_test else 0.,"s hit1=",snappedf(w_hit.get_length(),.01) if w_hit else 0.,"s")
 if not wav_ok:errs+=1

 # 01. Tunnel dark dialogue
 h.checkpoint=Vector3(722.,152.,1120.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 90:await h.get_tree().physics_frame
 var tun_ok=h.story.triggered.has("ep1_tunnel") and h.story.cur_clip_key=="ep01_01" and h.story.sub_lbl.visible
 print("STORY_TUNNEL ",tun_ok," clip=",h.story.cur_clip_key," sub=",h.story.cur_text)
 if not tun_ok:errs+=1

 # 02. Tunnel exit onto bridge + persistent Chapter 1 starry night sky
 h.checkpoint=Vector3(500.,154.,1165.)
 h.last_yaw=atan2(25.5,18.9)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 18:await h.get_tree().physics_frame
 var exit_ok=h.story.triggered.has("ep1_exit_tunnel") and h.story.cur_clip_key=="ep01_02" and h.city.air.manual==2 and h.city.air.night>.95 and not h.story.is_scenic()
 print("STORY_EXIT_NIGHT ",exit_ok," clip=",h.story.cur_clip_key," night=",snappedf(h.city.air.night,.02))
 if not exit_ok:errs+=1

 # 03. Bridge-end Starry Sky scenic camera + giant "星  空" + ep01_03
 h.checkpoint=Vector3(400.,152.,1105.)
 h.last_yaw=atan2(32.9,11.1)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 120:await h.get_tree().physics_frame
 var cam_pitch=rad_to_deg(asin(clampf((-h.cam.global_basis.z).y,-1.,1.)))
 var v3_ok=h.story.cur_clip_key=="ep01_03" and h.story.clip_playing
 var t2=h.story.triggered.has("ep1_starry_sky") and h.story.is_scenic() and h.city.air.manual==2 and cam_pitch>20. and h.story.title_main.visible and h.story.title_main.modulate.a>.4 and h.story.sky_gaze>.5 and v3_ok
 print("STORY_STARRY ",t2," cam_pitch=",snappedf(cam_pitch,.1)," alpha=",snappedf(h.story.title_main.modulate.a,.02)," gaze=",snappedf(h.story.sky_gaze,.02)," clip=",h.story.cur_clip_key)
 if not t2:errs+=1
 h.story.skip_scenic()
 for i in 90:await h.get_tree().physics_frame
 var t2_end=not h.story.is_scenic() and not h.story.title_main.visible
 print("STORY_STARRY_EXIT ",t2_end)
 if not t2_end:errs+=1

 # 04/05. Snowfield shooting range (NO rations here!) -> chalk callout -> Yuuri rifle -> shoot can -> reload -> return rifle (plays ep01_05 from 2.9s!)
 h.checkpoint=Vector3(376.,152.,1108.)
 h.last_yaw=0.
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 15:await h.get_tree().physics_frame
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
 var swap_ok=took and h.story.yuuri_armed and h.stroll.control_yuuri and h.stroll.yuuri.has_rifle and h.stroll.yuuri.rifle_node.visible and bike_r!=null and not bike_r.visible and h.stroll.chito.rifle_node==null
 print("STORY_YUURI_RIFLE ",swap_ok," armed=",h.story.yuuri_armed," ctrl_yu=",h.stroll.control_yuuri," bike_hidden=",bike_r!=null and not bike_r.visible)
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
 var muzzle_ok=h.stroll.yuuri.muzzle_t>0. and h.stroll.yuuri.recoil>.5 and h.story.tracer_t>0. and h.story.mag==4
 for i in 25:await h.get_tree().physics_frame
 var moved=h.story.cans[2].node.position.distance_to(can_home)
 var t4=fired and muzzle_ok and bark_ok and h.stroll.yuuri.rifle_node.visible and h.story.cans_hit==1 and moved>.5
 print("STORY_SHOOT ",t4," mag=",h.story.mag," bark=",bark_ok," hits=",h.story.cans_hit," can_moved=",snappedf(moved,.02))
 if not t4:errs+=1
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
 var back_ok=put_back and not h.story.yuuri_armed and not h.stroll.control_yuuri and not h.stroll.yuuri.has_rifle and bike_r.visible and h.story.cur_clip_key=="ep01_05" and h.story.clip_clock>=2.9
 print("STORY_RETURN_RIFLE ",back_ok," clip=",h.story.cur_clip_key," clock=",snappedf(h.story.clip_clock,.2))
 if not back_ok:errs+=1

 # 06. Weapons graveyard (clear previous clip so wait_quiet fires cleanly)
 h.story.clip_playing=false
 h.checkpoint=Vector3(320.,153.1,1119.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 20:await h.get_tree().physics_frame
 var w_ok=h.story.triggered.has("ep1_weapons_field") and h.story.cur_clip_key=="ep01_06"
 print("STORY_WEAPONS ",w_ok," clip=",h.story.cur_clip_key)
 if not w_ok:errs+=1

 # 07. Giant bomber airplane wreck scenic camera + "飞  机" + ep01_07!
 h.checkpoint=Vector3(272.,152.3,1122.)
 h.last_yaw=PI*.5
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 115:await h.get_tree().physics_frame
 var look_dir=(-h.cam.global_basis.z).normalized()
 var to_plane=(h.story.chapter.AIRPLANE_LOOK_POS-h.cam.global_position).normalized()
 var aim_dot=look_dir.dot(to_plane)
 var plane_ok=h.story.triggered.has("ep1_airplane") and h.story.is_scenic() and h.story.cur_clip_key=="ep01_07" and h.story.title_main.visible and aim_dot>.92
 print("STORY_AIRPLANE ",plane_ok," dot=",snappedf(aim_dot,.03)," title=",h.story.title_main.text," clip=",h.story.cur_clip_key)
 if not plane_ok:errs+=1
 h.story.skip_scenic()
 for i in 90:await h.get_tree().physics_frame

 # 09. Outside the giant airplane wreck: chalk callout "捡起军用口粮" -> pick up rations (+2) -> ep01_09 + Backpack use!
 h.checkpoint=Vector3(256.,152.4,1122.5)
 h.last_yaw=PI
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 25:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=h.story.ration_pos+Vector3(0.,.92,.85)
 for i in 14:await h.get_tree().physics_frame
 var r_items=h.story.guide.active_callout_items("ration")
 var r_ui_ok=r_items.size()==1 and str(r_items[0].label)=="捡起军用口粮"
 var chalk_ui_ok=r_ui_ok and b_items.size()==2 and b_labels.has("E 驾驶") and b_labels.has("F 拿枪")
 print("STORY_CHALK_UI ",chalk_ui_ok," bike_items=",b_labels," ration_items=",r_items.size()," drv=",h.driving," sup=",h.story.chapter.supply_built," rpos=",h.story.ration_pos)
 if not chalk_ui_ok:errs+=1
 var picked=h.story.handle_interact()
 var hand_seen=false
 for i in 45:
  await h.get_tree().physics_frame
  if h.stroll.chito.hand_ration and h.stroll.chito.hand_ration.visible:hand_seen=true
 var t3=picked and h.story.rations_count==2 and hand_seen and not h.story.ration_node.visible and h.story.cur_clip_key=="ep01_09"
 print("STORY_RATION_PLANE ",t3," count=",h.story.rations_count," hand_prop=",hand_seen," clip=",h.story.cur_clip_key)
 if not t3:errs+=1

 var r_before=h.bag.count_of("ration")
 h.bag.open()
 var bag_opened=h.state=="bag"
 var used=h.bag.use_item("ration")
 h.bag.close()
 var bag_ok=r_before==3 and bag_opened and used and h.bag.count_of("ration")==2 and h.state=="play"
 print("STORY_BAG ",bag_ok," before=",r_before," after=",h.bag.count_of("ration")," hunger=",snappedf(h.bag.hunger,.1))
 if not bag_ok:errs+=1

 # 08. War & food talk fires cleanly once ep01_09 finishes (or further west) + Z-key 3D chalk route guide!
 h.story.clip_playing=false
 for i in 10:await h.get_tree().physics_frame
 var war_ok=h.story.triggered.has("ep1_food_war") and h.story.cur_clip_key=="ep01_08"
 print("STORY_FOOD_WAR ",war_ok," clip=",h.story.cur_clip_key)
 if not war_ok:errs+=1

 var rg_started=h.story.trigger_route_guide()
 for i in 60:await h.get_tree().physics_frame
 var rg_mid=h.story.guide.route_active and h.story.guide.route_mesh_node.visible and h.story.guide.route_points.size()>=15 and h.story.guide.route_t>.9
 h.story.guide.update(6.0)
 var rg_done=not h.story.guide.route_active and not h.story.guide.route_mesh_node.visible
 var rg_ok=rg_started and rg_mid and rg_done
 print("STORY_CHALK_ROUTE ",rg_ok," pts=",h.story.guide.route_points.size()," goal=",h.story.guide.route_goal_label)
 if not rg_ok:errs+=1

 print("STORY28 ERRORS ",errs)
 h.leave()
