
const

aic_keyPoint_LimitMin      = map_generators_LimitO;
aic_keyPoint_LimitMax      = aic_keyPoint_LimitMin*2;

aic_MaxLimitBorder         = MaxPlayerLimit-aic_keyPoint_LimitMin;

aic_TowerLifeTime          = fr_fps1*60;
aic_DetectionBuildDelay    = fr_fps1*60*4;
aic_AttackCheckPause       = fr_fps5;

aic_BaseIdle_r             = 50;

aic_HBarracksUACLoot       = 2000;
aic_max_SpecUID            = 5;

aic_group_Home             = 0;
aic_group_AttackNow        = 1;
aic_group_AttackWait       = 2;
aic_group_Scout            = 3;
aic_group_Transport        = 4;
aic_group_GenAssault       = 5;
aic_group_GenGuard         = 6;
aic_group_GenWait          = 7;

MaxAIGroups                = 7;

var

ai_GroupAll_ucount   : array[0..MaxAIGroups] of integer;
ai_GroupAll_ulimit   : array[0..MaxAIGroups] of longint;
ai_GroupIn_ulimit    : array[0..MaxAIGroups] of longint;


ai_choosen,
ai_flags_BaseAMain,
ai_flags_BaseAOther,
ai_earlyAttack,
ai_available_HKeep,
ai_HaveTransport,
ai_SmartTarget,
ai_useInvis,
ai_NeedMaxTowers,
ai_KotH,
ai_PlayerPrimary
                     : boolean;

ai_generator_kp,
ai_keypoint_kp       : pTKeyPoint;

ai_enemylimit_baseR2_grd,
ai_enemylimit_baseR2_fly,

ai_enemyhits_flyMech,
ai_enemyhits_fly,
ai_enemyhits_groundMech,
ai_enemyhits_groundBio,
ai_enemyhits_Towers,

ai_armylimit_ForTeleport,
ai_armylimit_siedge,
ai_armylimit_alive_u,
ai_armylimit_alive_b,
ai_armylimit_fly,

ai_GroupFlyLimitHome,
ai_GroupFlyLimitAttack,
ai_GroupFlyLimitGenAssault,

ai_curr_detect,
ai_need_detect,

ai_transport_cur,
ai_transport_need,

ai_nearGenDudesLimit

                     : longint;

ai_UpgradesLeft,
ai_AvailableDetectors,
ai_generator_d,
ai_generator_w,
ai_keypoint_d,


ai_commander_grd_d,
ai_commander_fly_d,

ai_BaseOwn_d,
ai_BaseAlly_d,
ai_BaseDef_d,

ai_HealTar_d,
ai_RepairTar_d,

ai_enemy_d,
ai_enemy_air_d,
ai_enemy_grd_d,
ai_enemy_inv_d,
ai_enemy_build_d,
ai_enemy_battle_d,

ai_ZombieTarget_d,

ai_need_heye_d,

ai_energy_future,

ai_curr_UnitProds,
ai_curr_UpgrProds,
ai_curr_Towers,

ai_towers_near_AG,
ai_towers_near_AA,

ai_near_detect,

ai_need_UnitProds,
ai_need_UpgrProds,
ai_need_Teleports,

ai_near_HEye,

ai_HTeleportRecall_d,
ai_HTeleportNearest_d,
ai_HTeleportRemote_d,
ai_HTeleportTarget_d,
ai_HTeleportTarKOTH_d,

ai_TransportTar_Attack_d,
ai_TransportTar_BDefend_d,
ai_TransportTar_GenTeam_d,

ai_selfUID_nocomplete,
ai_selfUID_minLevel,

ai_UnitsInTransform,
ai_BuildersInTransform,
ai_BuildersInConstruction
                     : integer;

ai_MinBuildAttempts:byte;

ai_commander_grd_u,
ai_commander_fly_u,

ai_BaseOwn_u,
ai_BaseAlly_u,
ai_BaseDef_u,

ai_HealTar_u,
ai_RepairTar_u,

ai_enemy_u,
ai_enemy_air_u,
ai_enemy_grd_u,
ai_enemy_inv_u,
ai_enemy_build_u,
ai_enemy_battle_u,
ai_enemy_Primary_u,

ai_ZombieTarget_u,

ai_need_heye_u,

ai_HEyeNest_u,

ai_Strike_u,
ai_Bribe_u,
ai_Hack_u,
ai_Heroic_u,

ai_SphereSoul_u,
ai_SphereInvis_u,
ai_SphereInvuln_u,

ai_SphereRDamage_u,
ai_SphereDDamage_u,
ai_SphereTurbo_u,

ai_HTeleportRecall_u,
ai_HTeleportNearest_u,
ai_HTeleportRemote_u,
ai_HTeleportTarget_u,
ai_HTeleportTarKOTH_u,
ai_HTeleportTarGen_u,

ai_ScoutCandidate_u,

ai_TransportTar_Attack_u,
ai_TransportTar_BDefend_u,
ai_TransportTar_GenTeam_u

                  : PTUnit;



ai_Strike_w
                  : byte;

////////////////////////////////////////////////////////////////////////////////
//
//   AI OTHER COMMON
//

function ai_IsAvailableUID(player:PTPlayerGameData;uid:byte):boolean;
begin
   case unit_CheckReqs(player,uid) of
   0,
   lmt_Req_Limit,
   lmt_Req_HellLoot,
   lmt_Req_UACLoot,
   lmt_Req_Energy,
   lmt_Req_MaxCount : ai_IsAvailableUID:=(player^.aip_MaxEnergy  >=g_uids[uid].uid_req_EnergyLevel)
                                       or(player^.res_energyl_max>=g_uids[uid].uid_req_EnergyLevel);
   else               ai_IsAvailableUID:=false;
   end;
end;

////////////////////////////////////////////////////////////////////////////////
//
//   AI ALARMS DATA
//

procedure ai_Alarm_SetForTeam(team:byte;ax,ay:integer;alimit:longint;arange:integer;abase:boolean;apfzone:word);
var a,
anobase,
afree  :byte;
begin
   afree  :=255;
   anobase:=255;  //no base alarm, low priority, can be replaced by base alarm
   ax     :=mm3i(1,ax,map_Size1);
   ay     :=mm3i(1,ay,map_Size1);
   for a:=0 to ai_LastAlarm do
     with ai_TeamAlarms[team,a] do
       if(alimit<=0)then
       begin
          if(aia_limit>0)then
            if(point_dist_rint(ax,ay,aia_x,aia_y)<arange)then aia_limit:=0
       end
       else
         if(aia_limit<=0)
         then afree:=a
         else
         begin
            if(not aia_base)then anobase:=a;
            if(point_dist_rint(ax,ay,aia_x,aia_y)<arange)then exit;
         end;

   if(alimit>0)then
   begin
      a:=255;
      if(afree<=ai_LastAlarm)
      then a:=afree
      else
        if(anobase<=ai_LastAlarm)
        then a:=anobase
        else exit;

      with ai_TeamAlarms[team,a] do
      begin
         aia_x     :=ax;
         aia_y     :=ay;
         aia_limit :=alimit;
         aia_base  :=abase;
         aia_zone  :=apfzone;
      end;
   end;
end;

procedure ai_SetScirmishStartAlarms(p:byte);
var i:byte;
begin
   for i:=0 to map_MaxPlayers-1 do
     if(i<>p)then
     begin
        if(g_FixedPositions)then
        begin
           if(g_PlayersGame[i].state=ps_None)then continue;
           if(g_PlayersGame[i].team=g_PlayersGame[p].team)then continue;
        end;
        ai_Alarm_SetForTeam(g_PlayersGame[p].team,
                            map_PlayerStartX[i],
                            map_PlayerStartY[i],
                            1,base_r1,true,
                            map_GetZone(map_PlayerStartX[i],map_PlayerStartY[i]));
     end;
end;

function ai_alarm_CheckPoint(pu:PTUnit;tx,ty,tr:integer):boolean;
var a:byte;
begin
   ai_alarm_CheckPoint:=true;
   with pu^ do
   begin
      if(aiu_alarm_d<NOTSET)then
        if(point_dist_rint(tx,ty,aiu_alarm_x,aiu_alarm_y)<tr)then exit;

      for a:=0 to ai_LastAlarm do
        with ai_TeamAlarms[player^.team,a] do
          if(aia_limit>0)then
            if(point_dist_rint(tx,ty,aia_x,aia_y)<tr)then exit;
   end;
   ai_alarm_CheckPoint:=false;
end;

////////////////////////////////////////////////////////////////////////////////

procedure ai_SetBaseOpt(aplayer:byte;aMaxEnergy,aMaxBuilders,aMaxBarracks,aMaxForges,aMaxDetectors,aMinTowers,aMaxTowers,aMaxSuper,aMaxAttackLimit,aMaxArmyLimit,aAttackPause,aDetectionPause,aMagicPause,aSuperPause:integer);
begin
   with g_PlayersGame[aplayer] do
   begin
      aip_MaxEnergy        :=aMaxEnergy;
      aip_MaxBuilders      :=min2i(aMaxBuilders,PlayerMaxBuilders);
      aip_MaxBarracks      :=aMaxBarracks;
      aip_MaxForges        :=aMaxForges;
      aip_MaxDetectors     :=aMaxDetectors*ul1;
      aip_MinTowers        :=aMinTowers;
      aip_MaxTowers        :=aMaxTowers;
      aip_MaxSuper         :=random(aMaxSuper+1);
      aip_MaxAttackLimit   :=aMaxAttackLimit*ul1;
      aip_MaxUnitLimit     :=aMaxArmyLimit*ul1;
      aip_pause_attack     :=fr_fps1*aAttackPause;
      aip_pause_detection  :=fr_fps1*aDetectionPause;
      aip_pause_magic      :=fr_fps1*aMagicPause;
      aip_pause_superweapon:=fr_fps1*aSuperPause;

      if(aip_MaxAttackLimit<aic_keyPoint_LimitMin)then aip_MaxAttackLimit:=aic_keyPoint_LimitMin;
      if(aip_MaxUnitLimit  <aic_keyPoint_LimitMax)then aip_MaxUnitLimit  :=aic_keyPoint_LimitMax;

      aip_MaxUnitMinPart   :=mm3i(aic_keyPoint_LimitMin,aip_MaxUnitLimit div 4,aic_keyPoint_LimitMax);
   end;
end;

procedure  ai_PlayerSetSkirmishSettings(p:byte);
begin
   with g_PlayersGame[p] do
   begin
      aip_delay_attack:=0;

      case aip_skill of
      //                   energy buil bar   forges dete  min   max       army        pause
      //                          ders racks        ctors tower tower     atta  max   atta det  magic  super
      0  : ai_SetBaseOpt(p,0     ,0   ,0    ,0     ,0    ,0    ,0    ,0  ,0    ,0    ,0   ,-1  ,-1    ,-1 );
      1  : ai_SetBaseOpt(p,1000  ,1   ,2    ,0     ,0    ,2    ,2    ,0  ,5    ,15   ,240 ,-1  ,-1    ,-1 );
      2  : ai_SetBaseOpt(p,3000  ,2   ,5    ,1     ,3    ,6    ,6    ,0  ,15   ,35   ,180 ,90  ,-1    ,-1 );
      3  : ai_SetBaseOpt(p,6000  ,3   ,12   ,3     ,8    ,6    ,10   ,1  ,45   ,50   ,60  ,40  ,90    ,210);
      4  : ai_SetBaseOpt(p,7500  ,4   ,16   ,4     ,10   ,6    ,12   ,2  ,70   ,70   ,0   ,10  ,60    ,90 );
      else ai_SetBaseOpt(p,9400  ,4   ,20   ,6     ,12   ,6    ,14   ,3  ,125  ,125  ,0   ,0   ,0     ,0  );
      end;

      if(aip_skill>1)
      then aip_MaxUpgradeLevel:=aip_skill-1
      else aip_MaxUpgradeLevel:=0;

      case aip_skill of
      0  :;
      1  : aip_flags:=aif_base_DefendOwn
                     +aif_base_DefendAlly;
      2  : aip_flags:=aif_army_scout
                     +aif_base_advanceMain
                     +aif_base_DefendOwn
                     +aif_base_DefendAlly;
      3  : aip_flags:=aif_army_scout
                     +aif_base_smart_order
                     +aif_base_advanceOther
                     +aif_base_advanceMain
                     +aif_ability_detection
                     +aif_ability_other
                     +aif_base_DefendOwn
                     +aif_base_DefendAlly;
      4  : aip_flags:=aif_army_scout
                     +aif_army_scoutAggr
                     +aif_army_smart_order
                     +aif_base_suicide
                     +aif_base_smart_order
                     +aif_base_advanceOther
                     +aif_base_advanceMain
                     +aif_base_BuilderMove
                     +aif_ability_detection
                     +aif_ability_other
                     +aif_ability_invis
                     +aif_base_DefendOwn
                     +aif_base_DefendAlly;
      else aip_flags:=aif_base_smart_order
                     +aif_base_suicide
                     +aif_base_advanceOther
                     +aif_base_advanceMain
                     +aif_base_BuilderMove
                     +aif_army_scout
                     +aif_army_scoutAggr
                     +aif_army_smart_order
                     +aif_army_smart_micro
                     +aif_army_smart_Target
                     +aif_upgr_smart_order
                     +aif_ability_detection
                     +aif_ability_other
                     +aif_ability_invis
                     +aif_ability_TowerRush
                     +aif_base_DefendOwn
                     +aif_base_DefendAlly;
      end;
      if not(map_scenario in [mc_koth,mc_royale])then
      begin
         if(aip_skill>2)and(random(2)=0)then aip_flags+=aif_army_early_attack1;
         if(aip_skill>3)and(random(2)=0)then aip_flags+=aif_army_early_attack0;
      end;
      case aip_skill of
      6 : begin
          upgrs_cur[upgr_fprod_build]:=1;
          end;
      7 : begin
          upgrs_cur[upgr_fprod_build]:=1;
          upgrs_cur[upgr_fprod_upgr ]:=1;
          end;
      8 : begin
          upgrs_cur[upgr_fprod_build]:=1;
          upgrs_cur[upgr_fprod_upgr ]:=1;
          upgrs_cur[upgr_fprod_unit ]:=1;
          end;
      9 : begin
          upgrs_cur[upgr_fprod_build]:=1;
          upgrs_cur[upgr_fprod_upgr ]:=1;
          upgrs_cur[upgr_fprod_unit ]:=1;
          aip_flags+=aif_cheat_VisBuildings;
          aip_flags+=aif_cheat_VisUnits;
          end;
      end;
   end;
   ai_SetScirmishStartAlarms(p);
end;

////////////////////////////////////////////////////////////////////////////////
//
//   INIT VARS
//

procedure ai_Local_InitVars(pu:PTUnit);
begin
   with pu^ do
   with uid^ do
   with player^ do
   begin
      aiu_alarm_d          :=NOTSET;
      aiu_alarm_x          :=-1;
      aiu_alarm_y          :=-1;
      aiu_alarm_zone       := 0;
      aiu_NeedDetect       :=NOTSET;
      aiu_limitaround_ally :=0;
      aiu_limitaround_enemy:=0;
   end;

   ai_enemy_u:= nil;
   ai_enemy_d:= NOTSET;
end;


procedure ai_Local_SetCurrentAlarm(pu,tar_u:PTUnit;tar_x,tar_y,tar_dist:integer;tar_zone:word);
begin
   with pu^ do
     if(tar_dist<aiu_alarm_d)then
     begin
        if(tar_u<>nil)then
        begin
           tar_x   :=tar_u^.x;
           tar_y   :=tar_u^.y;
           tar_zone:=tar_u^.mapZone;
        end;
        aiu_alarm_x   :=tar_x;
        aiu_alarm_y   :=tar_y;
        aiu_alarm_d   :=tar_dist;
        aiu_alarm_zone:=tar_zone;
     end;
end;

function ai_CalcUpgradesLeft(pPlayer:PTPlayerGameData):integer;
var u,maxLvl:byte;
begin
   ai_CalcUpgradesLeft:=0;
   with pPlayer^ do
     for u:=1 to 255 do
       with g_upgrs[u] do
         if(upgr_max>0)and(upgr_race=race)then
         begin
            if(upgr_max<upgrs_max[u])
            then maxLvl:=upgr_max
            else maxLvl:=upgrs_max[u];
            if(upgr_max>aip_MaxUpgradeLevel)
            then maxLvl:=aip_MaxUpgradeLevel;

            if(upgrs_cur[u]<maxLvl)then
              ai_CalcUpgradesLeft+=1;
         end;
end;

procedure ai_SetKeyPoint(pcurkp:ppTKeyPoint;pcurw,pcurd:pinteger;newkp:pTKeyPoint;neww,newd:integer;tu:PTUnit);
begin
   if(pcurkp^=nil)
   then
   else
     case (tu^.isfly)or(ai_HaveTransport) of
     true : if(neww<pcurw^)
            then
            else
            if(neww>pcurw^)
            then exit;
     false: if((newkp^.kp_Zone=tu^.mapZone)>(pcurkp^^.kp_Zone=tu^.mapZone))
            then
            else
            if((newkp^.kp_Zone=tu^.mapZone)<(pcurkp^^.kp_Zone=tu^.mapZone))
            then exit
            else
              if(neww<pcurw^)
              then
              else
              if(neww>pcurw^)
              then exit;
     end;

   pcurkp^:=newkp;
   pcurw^ :=neww;
   pcurd^ :=newd;
end;

procedure ai_Global_InitVars(pu:PTUnit);
var
i,d,w     :integer;
l         :longint;
koth_point:boolean;
procedure setNearestGen;
begin
   if(d<ai_generator_d)then
   begin
      ai_generator_d :=d;
      ai_generator_kp:=@map_KeyPointsL[i];
   end;
end;
procedure setNearestKP;
begin
   if(d<ai_keypoint_d)then
   begin
      ai_keypoint_d :=d;
      ai_keypoint_kp:=@map_KeyPointsL[i];
   end;
end;
begin
   with pu^ do
   with uid^ do
   with player^ do
   begin
      ai_flags_BaseAMain   :=(aip_flags and aif_base_advanceMain )>0;
      ai_flags_BaseAOther  :=(aip_flags and aif_base_advanceOther)>0;
      ai_earlyAttack       :=((aip_flags and aif_army_early_attack0)>0)
                           or((aip_flags and aif_army_early_attack1)>0);
      ai_choosen           :=(units_uid_c[uidi]>1)and(unum=units_uid_u[uidi]);
      ai_AvailableDetectors:= units_uid_e[UID_HEyeNest]+units_uid_e[UID_URadar];
      ai_UpgradesLeft      := ai_CalcUpgradesLeft(player);

      ai_available_HKeep   := ai_IsAvailableUID(player,UID_HKeep);

      ai_HaveTransport     := (units_uid_c[UID_HTeleport]>0)or(units_uid_c[UID_UTransport]>0);

      ai_SmartTarget       :=((aip_flags and aif_army_smart_Target)>0)and(uid_CanAttack);

      ai_useInvis          :=((aip_flags and aif_ability_invis)>0);

      ai_PlayerPrimary     :=((aip_flags and aif_camp_PlayerPrimary)>0);
   end;

   FillChar(ai_GroupAll_ucount,SizeOf(ai_GroupAll_ucount),0);
   FillChar(ai_GroupAll_ulimit,SizeOf(ai_GroupAll_ulimit),0);
   FillChar(ai_GroupIn_ulimit ,SizeOf(ai_GroupIn_ulimit ),0);

   ai_enemylimit_baseR2_fly:= 0;
   ai_enemylimit_baseR2_grd:= 0;
   ai_enemyhits_flyMech    := 0;
   ai_enemyhits_fly        := 0;
   ai_enemyhits_groundMech := 0;
   ai_enemyhits_groundBio  := 0;
   ai_enemyhits_Towers     := 0;

   ai_armylimit_ForTeleport:= 0;
   ai_armylimit_siedge     := 0;
   ai_armylimit_alive_u    := 0;
   ai_armylimit_alive_b    := 0;
   ai_armylimit_fly        := 0;

   ai_nearGenDudesLimit    := 0;

   ai_GroupFlyLimitHome    := 0;
   ai_GroupFlyLimitAttack  := 0;
   ai_GroupFlyLimitGenAssault:=0;

   // transport & other
   ai_transport_cur        := 0;
   ai_transport_need       := 0;
   with pu^ do
   with player^ do
     for i:=1 to 255 do
     begin
        if(prod_unit_uid[i]>0)then
          with g_uids[i] do
          begin
             l:=prod_unit_uid[i]*uid_LimitUse;

             if(uid_isfly)
             and(not uid_isbuilding)then
             begin
                if(uid_TransportMax_Base>0)then ai_transport_cur+=prod_unit_uid[i]*uid_TransportMax_Base;
                if(uid_CanAttack)then ai_armylimit_fly+=l;
             end;

             if(uid_AI_Siedge)then ai_armylimit_siedge+=l;
          end;

        if(units_uid_c[i]>0)then
          with g_uids[i] do
          begin
             l:=units_uid_c[i]*uid_LimitUse;
             if(uid_AI_Siedge)
             then ai_armylimit_siedge+=l;

             if(uid_isbuilding)
             then ai_armylimit_alive_b+=l
             else ai_armylimit_alive_u+=l;

             if (not uid_isbuilding)
             and(not uid_isfly)
             and(uid_CanAttack)
             then ai_armylimit_ForTeleport+=l;

             if(uid_isfly)
             and(not uid_isbuilding)
             and(uid_CanAttack)
             then ai_armylimit_fly+=l;
          end;
     end;

   // scout candidate
   ai_ScoutCandidate_u:= nil;

   // enemy
   ai_enemy_air_u    := nil;
   ai_enemy_air_d    := NOTSET;
   ai_enemy_grd_u    := nil;
   ai_enemy_grd_d    := NOTSET;
   ai_enemy_inv_u    := nil;
   ai_enemy_inv_d    := NOTSET;
   ai_enemy_build_u  := nil;
   ai_enemy_build_d  := NOTSET;
   ai_enemy_battle_u := nil;
   ai_enemy_battle_d := NOTSET;
   ai_enemy_Primary_u:= nil;

   // repair/heal target
   ai_HealTar_u      := nil;
   ai_HealTar_d      := NOTSET;
   ai_RepairTar_u    := nil;
   ai_RepairTar_d    := NOTSET;

   // key points
   ai_keypoint_kp    := nil;
   ai_keypoint_d     := NOTSET;

   ai_generator_kp   := nil;
   ai_generator_d    := NOTSET;
   ai_generator_w    := NOTSET;

   // energy
   ai_energy_future  := 0;

   // zombie
   ai_ZombieTarget_d        := NOTSET;
   ai_ZombieTarget_u        := nil;

   // commander
   ai_commander_grd_d       := NOTSET;
   ai_commander_grd_u       := nil;
   ai_commander_fly_d       := NOTSET;
   ai_commander_fly_u       := nil;

   // nearest own building
   ai_BaseOwn_d             := NOTSET;
   ai_BaseOwn_u             := nil;

   // nearest ally building
   ai_BaseAlly_d            := NOTSET;
   ai_BaseAlly_u            := nil;

   // nearest own building with alarm
   ai_BaseDef_d             := NOTSET;
   ai_BaseDef_u             := nil;

   // transport target
   ai_TransportTar_Attack_d :=NOTSET;
   ai_TransportTar_Attack_u :=nil;
   ai_TransportTar_BDefend_d:=NOTSET;
   ai_TransportTar_BDefend_u:=nil;
   ai_TransportTar_GenTeam_d:=NOTSET;
   ai_TransportTar_GenTeam_u:=nil;

   // teleporter
   ai_HTeleportRecall_d     := NOTSET;
   ai_HTeleportRecall_u     := nil;
   ai_HTeleportNearest_d    := NOTSET;
   ai_HTeleportNearest_u    := nil;
   ai_HTeleportRemote_d     := NOTSET;
   ai_HTeleportRemote_u     := nil;
   ai_HTeleportTarget_d     := NOTSET;
   ai_HTeleportTarget_u     := nil;
   ai_HTeleportTarKOTH_d    := NOTSET;
   ai_HTeleportTarKOTH_u    := nil;
   ai_HTeleportTarGen_u     := nil;

   // 'Magic' targets
   ai_Strike_u              := nil;
   ai_Strike_w              := 0;
   ai_Bribe_u               := nil;
   ai_Hack_u                := nil;
   ai_Heroic_u              := nil;

   ai_SphereSoul_u          := nil;
   ai_SphereInvis_u         := nil;
   ai_SphereInvuln_u        := nil;

   ai_SphereRDamage_u       := nil;
   ai_SphereDDamage_u       := nil;
   ai_SphereTurbo_u         := nil;

   // Hell Vision target
   ai_need_heye_d           := NOTSET;
   ai_need_heye_u           := nil;

   ai_near_HEye             := 0;
   ai_HEyeNest_u            := nil;

   // build needs

   ai_curr_UnitProds        := 0;  // unit production
   ai_need_UnitProds        := 0;

   ai_curr_UpgrProds        := 0;  // upgrade production
   ai_need_UpgrProds        := 0;

   ai_curr_Towers           := 0;  // towers

   ai_towers_near_AG        := 0;
   ai_towers_near_AA        := 0;


   with pu^.player^ do
   ai_curr_detect           :=(units_uid_e[UID_URadar  ]*g_uids[UID_URadar  ].uid_LimitUse)+
                              (units_uid_e[UID_HEyeNest]*g_uids[UID_HEyeNest].uid_LimitUse);
   ai_near_detect           := 0;
   ai_need_detect           := 0;

   ai_need_Teleports        := 0;

   ai_MinBuildAttempts      := 255;

   ai_UnitsInTransform      := 0;
   ai_BuildersInTransform   := 0;
   ai_BuildersInConstruction:= 0;

   ai_selfUID_minLevel      :=LastUnitLevel;
   ai_selfUID_nocomplete    :=0;

   // nearest key point/generator
   with pu^ do
   with uid^ do
   with player^ do
     if(map_KeyPointsN>0)then
       for i:=0 to map_KeyPointsN-1 do
         with map_KeyPointsL[i] do
         with kp_TeamData[team] do
          if(kptd_Active)then
          begin
             if(kptd_OwnerPlayer=playeri)and(kp_Energy>0)then
               ai_energy_future +=kp_Energy;

             if(map_scenario=mc_royale)then
               if(g_royal_RCur<(kp_ToRoyalCD+kp_RCapture))then continue;
             if(kp_x<=0)
             or(kp_y<=0)
             or(kp_x>=map_Size1)
             or(kp_y>=map_Size1)then continue;

             if(map_scenario=mc_KotH)and(i=0)and(g_tick<keyPoint_KotH_pause)then continue;

             d:=point_dist_int(kp_x,kp_y,x,y);

             koth_point:=(i=0)and(map_scenario=mc_KotH)and(g_tick>=keyPoint_KotH_pause);

             if(uid_ability_isradar)then
             begin
                if(kptd_OwnerTeam=team)
                or(kp_Energy<=0)then continue;

                if((group=8)and(kptd_OwnerPlayer> LastPlayer))
                or((group=9)and(kptd_OwnerPlayer<=LastPlayer))then
                  setNearestGen;
             end
             else
               if(uid_isbuilding)then
               begin
                  if (not uid_isbuilder)
                  and(not uid_isbarrack)
                  and(not uid_CanAttack)then continue;

                  if(kp_Energy>0)and(res_energyl_max>=aip_MaxEnergy)then continue;

                  if(not koth_point)then
                  begin
                     if(not uid_CanAttack)
                     or(uid_isbuilder)then
                       if(kp_LimitPlayerP[playeri]>=kp_CaptureLimit)then continue;
                     if(uid_CanAttack)and(not uid_isbuilder)and(kp_Energy>0)then  // towers to generators
                       if(d<=kp_RCapture)
                       or((d>kp_RCapture)and(kp_LimitPlayerP[playeri]<kp_CaptureLimit))
                       then
                       else continue;
                  end;

                  case(kp_Energy>0)of
                  true : setNearestGen;
                  false: setNearestKP;
                  end;
               end
               else
               begin
                  if(ai_earlyAttack)and(kp_Energy=map_generators_EnergyS)then continue;

                  if(transportM>0)
                  or(not isfly)then
                    if(kp_zone=zone_solid)then continue;

                  if(group=aic_group_GenGuard)then
                  begin
                     if(kp_Energy<=0)then continue;
                     if((kptd_OwnerTeam=team)and(kptd_OwnerPlayer<>playeri))
                     or((kptd_TimerOwnerTeam<=LastPlayer)and(kptd_TimerOwnerTeam=team)and(kptd_TimerOwnerPlayer<>playeri)and(kptd_Timer>0))then continue;
                     setNearestGen;
                     continue;
                  end;

                  if(not koth_point)then
                  begin
                     if(kptd_VisTimer<=0)then
                       if((kptd_OwnerTeam     <=LastPlayer)and(kptd_OwnerTeam     <>team))
                       or((kptd_TimerOwnerTeam<=LastPlayer)and(kptd_TimerOwnerTeam<>team)and(kptd_Timer>0))then
                         if(isfly)
                         or((kp_zone=mapZone)and(kp_zone<>zone_solid))then
                           ai_Local_SetCurrentAlarm(pu,nil,kp_x,kp_y,d,kp_zone);

                     if(kptd_OwnerTeam=team)then
                       if(kptd_OwnerPlayer<>playeri)
                       or(kp_Energy<=0)then continue;
                     if(kptd_Timer>0)then
                       if(kptd_TimerOwnerTeam=team)and(kptd_TimerOwnerPlayer<>playeri)then continue;
                     if(kp_LimitTeamP[team]>0)and(kp_LimitPlayerP[playeri]=0)then continue;
                  end
                  else
                    if(kptd_OwnerTeam<=LastPlayer)and(kptd_OwnerTeam=team)then continue;

                  if(not koth_point)and(kp_Energy>0)then
                    case(transportM>0)of
                    true : begin
                           l:=kp_LimitPlayerP[playeri]-kp_CaptureLimit;
                           if((d+uid_r)<=kp_RCapture)then l-=uid_LimitUse;
                           if(l>=0)then continue;
                           end;
                    false: begin
                           l:=kp_LimitPlayerP[playeri];
                           if((l>=kp_CaptureLimit  )and(d> kp_RCapture))
                           or(((l-uid_LimitUse)>=kp_CaptureLimit*2)and(d<=kp_RCapture))then continue;
                           end;
                    end;

                  if(kptd_OwnerTeam<=LastPlayer)
                  or(kp_Energy<=0)
                  then w:=d
                  else
                    if(kp_Energy>map_generators_EnergyS)
                    then w:=d div 3
                    else w:=d div 2;

                  case(kp_Energy>0)and(not koth_point)of
                  true : ai_SetKeyPoint(@ai_generator_kp,@ai_generator_w,@ai_generator_d,@map_KeyPointsL[i],w,d,pu);
                  false: ai_SetKeyPoint(@ai_keypoint_kp ,@ai_keypoint_d ,@ai_keypoint_d ,@map_KeyPointsL[i],w,d,pu);
                  end;
               end;
          end;

   ai_KotH :=(map_scenario=mc_KotH)and(ai_keypoint_d<NOTSET);
end;

////////////////////////////////////////////////////////////////////////////////
//
//   COMMON AI FUNCS
//

function ai_UnitAbility(pCaster:PTUnit;aid:byte;atar,ax,ay:integer):boolean;
var
px,py,
ptar :integer;
pid  :byte;
begin
   with pCaster^ do
   begin
      px  :=uo_x;
      py  :=uo_y;
      ptar:=uo_tar;
      pid :=uo_id;
   end;
   unit_SetAbilityOrder(pCaster,aid,atar,ax,ay,false);
   ai_UnitAbility:=unit_AbilityExec(pCaster,aid)=0;
   //with pCaster^ do
   //  if(isselected)and(aid=uab_ToUACommandCenter)then writeln('uab_ToUACommandCenter ',t);
   if(pCaster^.buffs[ub_Cast]<=0)then
   begin
      //unit_OrderClear(pCaster,ua_amove);
      with pCaster^ do
      begin
         uo_x  :=px;
         uo_y  :=py;
         uo_tar:=ptar;
         uo_id :=pid;
      end;
   end;
end;

function ai_GetLevel(pu:PTUnit):byte;
begin
   with pu^ do
     if(transformTimer>0)and(transformUID=uidi)and(level<MaxUnitLevel)
     then ai_GetLevel:=level+1
     else ai_GetLevel:=level;
end;


////  'MAGIC' targets


procedure ai_SetTarget_Strike(newu:PTUnit);
var weight:byte;
begin
   with newu^ do
   with uid^ do
   begin
      if((uo_x=x)and(uo_y=y))
      or(speed<10)
      then
      else exit;

      weight:=0;

      if(iscomplete    )then weight+=128;
      if(uid_isBuilder )then weight+=64;
      if(uid_isBuilding)then weight+=32;
      if(uid_CanAttack )then weight+=16;
   end;

   if(ai_Strike_u=nil)
   then
   else
     if(weight>ai_Strike_w)
     then
     else
       if(weight<ai_Strike_w)
       then exit
       else
         if(newu^.hits>ai_Strike_u^.hits)
         then
         else exit;

   ai_Strike_w:=weight;
   ai_Strike_u:=newu;
end;

// UAC Academy
procedure ai_SetTarget_Bribe(newu:PTUnit);
begin
   if(ai_Bribe_u=nil)
   then
   else
     if(newu^.uid^.uid_LimitUse>ai_Bribe_u^.uid^.uid_LimitUse)
     then
     else
       if(newu^.uid^.uid_LimitUse<ai_Bribe_u^.uid^.uid_LimitUse)
       then exit
       else
         if(newu^.hits>ai_Bribe_u^.hits)
         then
         else exit;

   ai_Bribe_u:=newu;
end;
procedure ai_SetTarget_Hack(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(uid_CanAttack)
     or(uid_gen_EnergyLevel<=0)
     then
     else exit;

   if(ai_Hack_u=nil)
   then
   else
     if(newu^.uid^.uid_isbuilder>ai_Hack_u^.uid^.uid_isbuilder)
     then
     else
     if(newu^.uid^.uid_isbuilder<ai_Hack_u^.uid^.uid_isbuilder)
     then exit
     else
       if(newu^.uid^.uid_CanAttack>ai_Hack_u^.uid^.uid_CanAttack)
       then
       else
       if(newu^.uid^.uid_CanAttack<ai_Hack_u^.uid^.uid_CanAttack)
       then exit
       else
         if(newu^.hits>ai_Hack_u^.hits)
         then
         else exit;

   ai_Hack_u:=newu;
end;
procedure ai_SetTarget_UACGeneral(newu:PTUnit);
begin
   if(ai_Heroic_u=nil)
   then
   else
     if(newu^.uid^.uid_CanAttack>ai_Heroic_u^.uid^.uid_CanAttack)
     then
     else
     if(newu^.uid^.uid_CanAttack<ai_Heroic_u^.uid^.uid_CanAttack)
     then exit
     else
       if(newu^.uid^.uid_LimitUse>ai_Heroic_u^.uid^.uid_LimitUse)
       then
       else
       if(newu^.uid^.uid_LimitUse<ai_Heroic_u^.uid^.uid_LimitUse)
       then exit
       else
         if(newu^.hits>ai_Heroic_u^.hits)
         then
         else exit;

   ai_Heroic_u:=newu;
end;

// Hellpower conductor
procedure ai_SetTarget_SphereSoul(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if((uid_MaxHits1-hits)<1000)then exit;

   if(ai_SphereSoul_u=nil)
   then
   else
     if(newu^.uid^.uid_CanAttack>ai_SphereSoul_u^.uid^.uid_CanAttack)
     then
     else
       if(newu^.uid^.uid_CanAttack<ai_SphereSoul_u^.uid^.uid_CanAttack)
       then exit
       else
         if(newu^.uid^.uid_LimitUse>ai_SphereSoul_u^.uid^.uid_LimitUse)
         then
         else
           if(newu^.uid^.uid_LimitUse<ai_SphereSoul_u^.uid^.uid_LimitUse)
           then exit
           else
             if(newu^.hits<ai_SphereSoul_u^.hits)
             then
             else exit;

   ai_SphereSoul_u:=newu;
end;

procedure ai_SetTarget_SphereInvis(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(aiu_limitaround_enemy<aiu_limitaround_ally)
     or(aiu_alarm_d>srange)
     or(not newu^.uid^.uid_CanAttack and (newu^.buffs[ub_damaged]<=0))
     or(buffs[ub_SphereInvuln]>0)
     or(not ai_useInvis)
     then exit;

   // scout or harrasment groups in first
   if(ai_SphereInvis_u=nil)
   then
   else
     if(newu^.uid^.uid_CanAttack>ai_SphereInvis_u^.uid^.uid_CanAttack)
     then
     else
       if(newu^.uid^.uid_CanAttack<ai_SphereInvis_u^.uid^.uid_CanAttack)
       then exit
       else
         if(newu^.uid^.uid_LimitUse>ai_SphereInvis_u^.uid^.uid_LimitUse)
         then
         else
           if(newu^.uid^.uid_LimitUse<ai_SphereInvis_u^.uid^.uid_LimitUse)
           then exit
           else
             if(newu^.hits<ai_SphereInvis_u^.hits)
             then
             else exit;

   ai_SphereInvis_u:=newu;
end;

procedure ai_SetTarget_SphereInvuln(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(aiu_limitaround_enemy<aiu_limitaround_ally)
     or(aiu_limitaround_ally>ul2)
     or(aiu_alarm_d>srange)
     or(not uid_CanAttack)
     then exit;

   if(ai_SphereInvuln_u=nil)
   then
   else
     if(newu^.uid^.uid_LimitUse>ai_SphereInvuln_u^.uid^.uid_LimitUse)
     then
     else
       if(newu^.uid^.uid_LimitUse<ai_SphereInvuln_u^.uid^.uid_LimitUse)
       then exit
       else
         if(newu^.hits<ai_SphereInvuln_u^.hits)
         then
         else exit;

   ai_SphereInvuln_u:=newu;
end;

// Hell altar
procedure ai_SetTarget_SphereRDamage(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(aiu_limitaround_enemy<aiu_limitaround_ally)
     or(aiu_alarm_d>srange)
     or(not uid_CanAttack)
     or(buffs[ub_damaged]<=0)
     then exit;

   if(ai_SphereRDamage_u=nil)
   then
   else
     if(newu^.uid^.uid_LimitUse>ai_SphereRDamage_u^.uid^.uid_LimitUse)
     then
     else
       if(newu^.uid^.uid_LimitUse<ai_SphereRDamage_u^.uid^.uid_LimitUse)
       then exit
       else
         if(newu^.hits<ai_SphereRDamage_u^.hits)
         then
         else exit;

   ai_SphereRDamage_u:=newu;
end;

procedure ai_SetTarget_SphereDDamage(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(aiu_limitaround_enemy<aiu_limitaround_ally)
     or(aiu_alarm_d>srange)
     or(not uid_CanAttack)
     or(buffs[ub_damaged]<=0)
     then exit;

   if(ai_SphereDDamage_u=nil)
   then
   else
     if(newu^.uid^.uid_LimitUse>ai_SphereDDamage_u^.uid^.uid_LimitUse)
     then
     else
       if(newu^.uid^.uid_LimitUse<ai_SphereDDamage_u^.uid^.uid_LimitUse)
       then exit
       else
         if(newu^.hits<ai_SphereDDamage_u^.hits)
         then
         else exit;

   ai_SphereDDamage_u:=newu;
end;

procedure ai_SetTarget_SphereTurbo(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(aiu_limitaround_enemy<aiu_limitaround_ally)
     or(aiu_alarm_d>srange)
     or(not uid_CanAttack)
     then exit;

   if(ai_SphereTurbo_u=nil)
   then
   else
     if(newu^.uid^.uid_LimitUse>ai_SphereTurbo_u^.uid^.uid_LimitUse)
     then
     else
       if(newu^.uid^.uid_LimitUse<ai_SphereTurbo_u^.uid^.uid_LimitUse)
       then exit
       else
         if(newu^.hits<ai_SphereTurbo_u^.hits)
         then
         else exit;

   ai_SphereTurbo_u:=newu;
end;

////////////////////////////////////////////////////////////////////////////////

procedure ai_setTarget_Primary(newu:PTUnit);
begin
   if(ai_enemy_Primary_u=nil)
   then
   else
     if(newu^.uid^.uid_AI_TargetWeight>ai_enemy_Primary_u^.uid^.uid_AI_TargetWeight)
     then
     else
     if(newu^.uid^.uid_AI_TargetWeight<ai_enemy_Primary_u^.uid^.uid_AI_TargetWeight)
     then exit
     else
       if(newu^.hits<ai_enemy_Primary_u^.hits)
       then
       else
       if(newu^.hits>ai_enemy_Primary_u^.hits)
       then exit;

   ai_enemy_Primary_u:=newu;
end;

//

////////////////////////////////////////////////////////////////////////////////

procedure ai_SetTarget_Scout(newu:PTUnit);
begin
   with newu^ do
   with uid^ do
     if(speed<11)
     or(uid_LimitUse>ul2)
     or(transportM>0)
     or(aiu_alarm_d<base_r2)
     then exit;

   if(ai_ScoutCandidate_u=nil)
   then
   else
     if(newu^.isfly>ai_ScoutCandidate_u^.isfly)
     then
     else
     if(newu^.isfly<ai_ScoutCandidate_u^.isfly)
     then exit
     else
       if(newu^.buffs[ub_Invisibility]=ub_infinity)>(ai_ScoutCandidate_u^.buffs[ub_Invisibility]=ub_infinity)
       then
       else
       if(newu^.buffs[ub_Invisibility]=ub_infinity)<(ai_ScoutCandidate_u^.buffs[ub_Invisibility]=ub_infinity)
       then exit
       else
         if(newu^.speed>ai_ScoutCandidate_u^.speed)
         then
         else
         if(newu^.speed<ai_ScoutCandidate_u^.speed)
         then exit
         else
           if(newu^.group=aic_group_Scout)>(ai_ScoutCandidate_u^.group=aic_group_Scout)
           then
           else
           if(newu^.group=aic_group_Scout)<(ai_ScoutCandidate_u^.group=aic_group_Scout)
           then exit
           else
             if(newu^.unum<ai_ScoutCandidate_u^.unum)
             then
             else exit;

   ai_ScoutCandidate_u:=newu;
end;

procedure ai_SetBDefend(pu,newu:PTUnit;ud:integer);
begin
   case(pu^.playeri=newu^.playeri)of
   true : if((pu^.player^.aip_flags and aif_base_DefendOwn )=0)then exit;
   false: if((pu^.player^.aip_flags and aif_base_DefendAlly)=0)then exit;
   end;

   if(map_scenario=mc_koth)and(g_tick>=keyPoint_KotH_pause)and(ai_keypoint_d<NOTSET)then
     if(point_dist_rint(newu^.x,newu^.y,ai_keypoint_kp^.kp_x,ai_keypoint_kp^.kp_y)<ai_keypoint_kp^.kp_RCapture)then exit;

   if(ai_BaseDef_u=nil)
   then
   else
     case pu^.isfly of
     true : if(ud<ai_BaseDef_d)
            then
            else exit;
     false: if(pu^.mapZone=newu^.mapZone)>(pu^.mapZone=ai_BaseDef_u^.mapZone)
            then
            else
            if(pu^.mapZone=newu^.mapZone)<(pu^.mapZone=ai_BaseDef_u^.mapZone)
            then exit
            else
              if(ud<ai_BaseDef_d)
              then
              else exit;
     end;

   ai_BaseDef_u:=newu;
   ai_BaseDef_d:=ud;
end;

procedure ai_SetHTeleportNearest(newu:PTUnit;ud:integer);
begin
   if(ai_HTeleportNearest_u=nil)
   then
   else
     if(newu^.iscomplete>ai_HTeleportNearest_u^.iscomplete)
     then
     else
     if(newu^.iscomplete<ai_HTeleportNearest_u^.iscomplete)
     then exit
     else
       if(newu^.rld<ai_HTeleportNearest_u^.rld)
       then
       else
       if(newu^.rld>ai_HTeleportNearest_u^.rld)
       then exit
       else
         if(ud<ai_HTeleportNearest_d)
         then
         else
         if(ud>ai_HTeleportNearest_d)
         then exit;

   ai_HTeleportNearest_u  :=newu;
   ai_HTeleportNearest_d  :=ud;
end;

{procedure card2bits(card:cardinal);
var i:byte;
begin
   for i:=0 to 31 do
     if(card and (1 shl i))>0
     then write('1')
     else write('0');
   writeln;
end;  }

function ai_player_SetAttackWave(playerN:byte;waveLimit:longint):longint;
var
u:integer;
begin
   ai_player_SetAttackWave:=0;
   if(waveLimit>0)then
     for u:=1 to MaxUnits do
       with g_punits[u]^ do
       with uid^ do
         if(hits>0)and(playerN=playeri)and(not uid_isbuilding)and(group=aic_group_Home)then
         begin
            group:=aic_group_AttackNow;
            ai_player_SetAttackWave+=uid_LimitUse;
            waveLimit-=uid_LimitUse;
            if(waveLimit<=0)then break;
         end;
end;

procedure ai_player_code(playerN:byte);
var
u:integer;
limit_AGroup,
limit_Attack,
limit_Home:longint;
begin
   with g_PlayersGame[playerN] do
   begin
     { if(g_cycle_order=playerN)and(playerN=UIPlayer)then
      begin                                                                                                                                                                    //,' ',aip_MaxUnitLimit,' ',units_bld_l[false],' ',units_bld_l[true]
         //writeln(playerN,' pause=',aip_pause_attack,' timer=',aip_timer_attack,' - armyL=',armylimit,' maxLimitB=',aic_MaxLimitBorder,' : curLimitC=',units_bld_lc[false],' MaxUnitLimit=',aip_MaxUnitLimit);
         //writeln(aip_timer_detection);
         //writeln(playerN,' ',aip_timer_attack,' ',(aip_flags and aif_army_early_attack0)>0,' ',(aip_flags and aif_army_early_attack1)>0,' ',aip_MaxUnitMinPart);
         //writeln(playerN,' delay_attack=',aip_delay_attack,' timer_attack=',aip_timer_attack,' aip_pause_attack=',aip_pause_attack,' MaxAttackLimit=',aip_MaxAttackLimit,' LP.units_bld_lc=',g_PlayersGame[LocalPlayer].units_bld_lc[false],' bld_l[true]=',units_bld_l[true],' bld_l[false]',units_bld_l[false]);
         //writeln(playerN,' res_energyl_cur=',res_energyl_cur,' res_energyl_max=',res_energyl_max,' aip_MaxEnergy=',aip_MaxEnergy);
        // writeln('aip_MaxUpgradeLevel=',aip_MaxUpgradeLevel,' isrevealed=',isrevealed);
        // writeln('aip_timer_detection=',aip_timer_detection,' aip_timer_magic=',aip_timer_magic,' aip_timer_superweapon=',aip_timer_superweapon);
      end; }

      if(aip_timer_detection  >0)then aip_timer_detection  -=1;
      if(aip_timer_magic      >0)then aip_timer_magic      -=1;
      if(aip_timer_superweapon>0)then aip_timer_superweapon-=1;

      if(aip_delay_attack>0)then
      begin
         aip_delay_attack-=1;

         if(aip_delay_attack>0)
         then exit
         else
           if(aip_pause_attack<0)then
             aip_timer_attack:=1;
      end;

      if(aip_MaxAttackLimit<=0)then aip_timer_attack:=0;

      if(aip_timer_attack<0)then  // current wave check
      begin
         if(aip_pause_attack<0)then
         begin
            aip_timer_attack:=0;
            exit;
         end;

         aip_timer_attack+=1;
         if(aip_timer_attack>=0)then
         begin
            if((aip_flags and aif_army_early_attack0)>0)
            then limit_AGroup:=ul1
            else limit_AGroup:=aip_MaxUnitMinPart;

            limit_Attack:=0;
            limit_Home  :=0;
            for u:=1 to MaxUnits do
              with g_punits[u]^ do
              with uid^ do
                if(hits>0)and(playerN=playeri)and(not uid_isbuilding)then
                  case group of
                  aic_group_Home      : limit_Home  +=uid_LimitUse;
                  aic_group_AttackNow,
                  aic_group_AttackWait: limit_Attack+=uid_LimitUse;
                  end;

            if(limit_Attack<limit_AGroup)
            or((limit_Attack<limit_Home)and(aip_pause_attack=0))
            then aip_timer_attack:=0
            else aip_timer_attack:=-aic_AttackCheckPause;
         end;
      end
      else
        if(aip_timer_attack=0)then // wait for attack condition
        begin
           if(aip_pause_attack<0)then
           begin
              if(aip_MaxAttackLimit>0)then
                aip_timer_attack:=-aip_pause_attack;
           end
           else
             if(((aip_flags and aif_army_early_attack0)>0)and(units_bld_lc[false]>=ul1))
             or(((aip_flags and aif_army_early_attack1)>0)and(units_bld_lc[false]>=aip_MaxUnitMinPart))
             then aip_timer_attack:=1
             else
               if(aip_pause_attack>0)then
               begin
                  if(units_all_c>=aic_MaxLimitBorder)
                  or(units_bld_lc[false]>=aip_MaxAttackLimit)
                  then aip_timer_attack:=aip_pause_attack;
               end
               else
                 if((armylimit+prod_unit_Limit)>=aic_MaxLimitBorder)
                 or((units_bld_l[false]+prod_unit_Limit)>=aip_MaxAttackLimit)
                 then aip_timer_attack:=1;
        end
        else   // set attack
        begin
           aip_timer_attack-=1;
           if(aip_timer_attack<=0)then
           begin
              if(aip_pause_attack<0)
              then limit_AGroup:=aip_MaxAttackLimit
              else
                if((aip_flags and aif_army_early_attack0)>0)
                then limit_AGroup:=ul1
                else
                  if((aip_flags and aif_army_early_attack1)>0)
                  then limit_AGroup:=aip_MaxUnitMinPart
                  else limit_AGroup:=aip_MaxAttackLimit;

              limit_Attack:=ai_player_SetAttackWave(playerN,limit_AGroup);
             // writeln(pnum,'  ',limit_AGroup,' attack wave ',limit_Attack);

              if(aip_pause_attack<0)
              then aip_timer_attack:=-aip_pause_attack
              else
              begin
                 aip_timer_attack:=-aic_AttackCheckPause;
                 if(limit_Attack>0)then
                   if((aip_flags and aif_army_early_attack0)>0)
                   then aip_flags:=aip_flags xor aif_army_early_attack0
                   else
                     if((aip_flags and aif_army_early_attack1)>0)
                     then aip_flags:=aip_flags xor aif_army_early_attack1;
              end;
           end;
        end;
   end;
end;

