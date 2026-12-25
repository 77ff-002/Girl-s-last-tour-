extends RefCounted
# Automated Story / Backpack / Type 38 Rifle QA suite (--map-check --story28).

func run(h):
 var errs=0
 h.city_start(true,false,0)
 for i in 12:await h.get_tree().physics_frame
 # 0. Verify Chapter 1 starts in starry night immediately outside the tunnel (before bridge end).
 h.checkpoint=Vector3(474.,152.8,1148.)
 h.last_yaw=atan2(25.5,18.9)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 12:await h.get_tree().physics_frame
 var pre_night=h.city.air.manual==2 and h.city.air.night>.95 and not h.story.is_scenic()
 print("STORY_CH1_NIGHT ",pre_night," manual=",h.city.air.manual," night=",snappedf(h.city.air.night,.02))
 if not pre_night:errs+=1
 # 1. Starry Sky scenic camera at end of exit bridge + NIGHT + giant "星  空" + zero preset subtitles.
 h.checkpoint=Vector3(400.,152.,1105.)
 h.last_yaw=atan2(32.9,11.1)
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 120:await h.get_tree().physics_frame
 var cam_pitch=rad_to_deg(asin(clampf((-h.cam.global_basis.z).y,-1.,1.)))
 var no_sub=not h.story.sub_lbl.visible and h.story.queue.is_empty()
 var t2=h.story.triggered.has("ep1_starry_sky") and h.story.is_scenic() and h.city.air.manual==2 and cam_pitch>20. and h.story.title_main.visible and h.story.title_main.modulate.a>.4 and h.story.sky_gaze>.5 and no_sub
 print("STORY_STARRY ",t2," cam_pitch=",snappedf(cam_pitch,.1)," alpha=",snappedf(h.story.title_main.modulate.a,.02)," gaze=",snappedf(h.story.sky_gaze,.02)," no_sub=",no_sub)
 if not t2:errs+=1
 h.story.skip_scenic()
 for i in 90:await h.get_tree().physics_frame
 var t2_end=not h.story.is_scenic() and not h.story.title_main.visible
 print("STORY_STARRY_EXIT ",t2_end)
 if not t2_end:errs+=1
 # 2. Dismount at snowfield camp & pick up Ration with bend-down animation.
 h.checkpoint=Vector3(382.,152.,1111.)
 h.last_yaw=0.
 h.reset()
 h.city.sync(h.checkpoint)
 for i in 15:await h.get_tree().physics_frame
 h.use_car()
 for i in 75:await h.get_tree().physics_frame
 h.player.position=h.story.ration_pos+Vector3(0.,.92,.85)
 for i in 5:await h.get_tree().physics_frame
 var picked=h.story.handle_interact()
 var hand_seen=false
 for i in 45:
  await h.get_tree().physics_frame
  if h.stroll.chito.hand_ration and h.stroll.chito.hand_ration.visible:hand_seen=true
 var t3=picked and h.story.rations_count==1 and hand_seen and not h.story.ration_node.visible and not h.story.sub_lbl.visible
 print("STORY_RATION ",t3," count=",h.story.rations_count," hand_prop=",hand_seen," no_sub=",not h.story.sub_lbl.visible)
 if not t3:errs+=1
 # 2b. Verify Backpack system (ration added -> open UI -> use ration -> close UI cleanly).
 var r_before=h.bag.count_of("ration")
 h.bag.open()
 var bag_opened=h.state=="bag"
 var used=h.bag.use_item("ration")
 h.bag.close()
 var bag_ok=r_before==2 and bag_opened and used and h.bag.count_of("ration")==1 and h.state=="play"
 print("STORY_BAG ",bag_ok," before=",r_before," after=",h.bag.count_of("ration")," hunger=",snappedf(h.bag.hunger,.1))
 if not bag_ok:errs+=1
 for i in 60:await h.get_tree().physics_frame
 # 3. Walk near Kettenkrad -> press F -> Yuuri takes Sculta rifle, aims, shoots can, reloads, returns rifle.
 h.player.position=h.bike.position+Vector3(1.8,.92,0.)
 for i in 6:await h.get_tree().physics_frame
 var took=h.story.handle_interact()
 for i in 30:await h.get_tree().physics_frame
 var bike_r=h.bike.find_child("BikeRifle",true,false)
 var swap_ok=took and h.story.yuuri_armed and h.stroll.control_yuuri and h.stroll.yuuri.has_rifle and h.stroll.yuuri.rifle_node.visible and bike_r!=null and not bike_r.visible and h.stroll.chito.rifle_node==null
 print("STORY_YUURI_RIFLE ",swap_ok," armed=",h.story.yuuri_armed," ctrl_yu=",h.stroll.control_yuuri," bike_hidden=",bike_r!=null and not bike_r.visible," chito_no_gun=",h.stroll.chito.rifle_node==null)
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
 var muzzle_ok=h.stroll.yuuri.muzzle_t>0. and h.stroll.yuuri.recoil>.5 and h.story.tracer_t>0. and h.story.mag==4
 for i in 25:await h.get_tree().physics_frame
 var moved=h.story.cans[2].node.position.distance_to(can_home)
 var t4=fired and muzzle_ok and h.stroll.yuuri.rifle_node.visible and h.story.cans_hit==1 and moved>.5 and not h.story.sub_lbl.visible
 print("STORY_SHOOT ",t4," mag=",h.story.mag," muzzle=",muzzle_ok," hits=",h.story.cans_hit," can_moved=",snappedf(moved,.02))
 if not t4:errs+=1
 # 3b. Verify R bolt-action reload pulls 1 round from backpack ammo and refills mag to 5/5.
 var ammo_pre=h.bag.count_of("ammo")
 var started_rl=h.story.start_reload()
 for i in 95:await h.get_tree().physics_frame
 var rl_ok=started_rl and h.story.mag==5 and h.bag.count_of("ammo")==ammo_pre-1
 print("STORY_RELOAD ",rl_ok," mag=",h.story.mag," ammo=",h.bag.count_of("ammo"),"/",ammo_pre)
 if not rl_ok:errs+=1
 # Return rifle to Kettenkrad & verify control returns to Chito and BikeRifle reappears.
 h.story.toggle_aim()
 h.player.position=h.bike.position+Vector3(1.8,.92,0.)
 for i in 10:await h.get_tree().physics_frame
 var put_back=h.story.handle_interact()
 for i in 20:await h.get_tree().physics_frame
 var back_ok=put_back and not h.story.yuuri_armed and not h.stroll.control_yuuri and not h.stroll.yuuri.has_rifle and bike_r.visible
 print("STORY_RETURN_RIFLE ",back_ok," bike_vis=",bike_r.visible," ctrl_yu=",h.stroll.control_yuuri)
 if not back_ok:errs+=1
 print("STORY28 ERRORS ",errs)
 h.leave()
