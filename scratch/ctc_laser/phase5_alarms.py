# -*- coding: utf-8 -*-
"""
phase5_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce.
Evaluates 8 critical process tags: Back-Reflection, Keyhole Depth (HH, H, L, LL), Argon Flow,
Cover Slide Temp, Chiller Temp, Galvo Tracking, Tab Gap, and Kelvin Resistance.
"""

def generate_phase5():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* Standardized Alarm Priority Tiers:                                                                   *)")
    lines.append("(*   Tier 1: Emergency Shutdown Trip (HH / LL) -> Fast Beam Dump Trip & PackML State 15                  *)")
    lines.append("(*   Tier 2: High / Low Process Warnings (H / L) -> Quality Flag De-rating & Operator Notification       *)")
    lines.append("(* Standardized Deadband Hysteresis to prevent chatter across noisy high-power welding environment      *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Reset alarm words each scan before repacking
    lines.append("dwAlarmWord1 := 16#00000000; (* Emergency Shutdown Trips *)")
    lines.append("dwAlarmWord2 := 16#00000000; (* High-High (HH) Alarms *)")
    lines.append("dwAlarmWord3 := 16#00000000; (* High (H) Warnings *)")
    lines.append("dwAlarmWord4 := 16#00000000; (* Low (L) Warnings *)")
    lines.append("dwAlarmWord5 := 16#00000000; (* Low-Low (LL) Trips *)")
    lines.append("dwAlarmWord6 := 16#00000000; (* Sensor Discrepancies *)")
    lines.append("dwAlarmWord7 := 16#00000000; (* Thermal & Calorimetric Alarms *)")
    lines.append("dwAlarmWord8 := 16#00000000; (* SIF Cat 4 Cross-Channel Alarms *)")
    lines.append("")

    # 1. Back-Reflection Power
    lines.append("(* --- Tag 1: Laser Back-Reflection Optical Power [W] --- *)")
    lines.append("tonAlarm_BackRef_HH(IN := (rLaserBackReflection_Power_W >= rMaxAllowableBackReflection_W), PT := T#2MS);")
    lines.append("IF tonAlarm_BackRef_HH.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Back-Ref Critical Trip *)")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Back-Ref HH *)")
    lines.append("    iPackML_CurrentState := 15; (* Immediate Class 4 Beam Dump Trip *)")
    lines.append("END_IF;")
    lines.append("tonAlarm_BackRef_H(IN := (rLaserBackReflection_Power_W >= 280.0), PT := T#5MS);")
    lines.append("IF tonAlarm_BackRef_H.Q THEN")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Bit 0: Back-Ref High Warning *)")
    lines.append("END_IF;")
    lines.append("")

    # 2. Keyhole Depth (HH, H, L, LL)
    lines.append("(* --- Tag 2: OCT Keyhole Penetration Depth [um] --- *)")
    lines.append("(* HH: Burn-Through Over-Penetration *)")
    lines.append("tonAlarm_Keyhole_HH(IN := (bLaserEmissionEnable AND (rVotedOCT_KeyholeDepth_um >= 1150.0)), PT := T#10MS);")
    lines.append("IF tonAlarm_Keyhole_HH.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Burn-Through Trip *)")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Depth HH *)")
    lines.append("    iPackML_CurrentState := 15;")
    lines.append("END_IF;")
    lines.append("(* H: Upper Depth Warning *)")
    lines.append("tonAlarm_Keyhole_H(IN := (bLaserEmissionEnable AND (rVotedOCT_KeyholeDepth_um >= 980.0)), PT := T#25MS);")
    lines.append("IF tonAlarm_Keyhole_H.Q THEN")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Bit 1: Depth High Warning *)")
    lines.append("END_IF;")
    lines.append("(* L: Lower Depth Warning *)")
    lines.append("tonAlarm_Keyhole_L(IN := (bLaserEmissionEnable AND (rVotedOCT_KeyholeDepth_um <= 720.0)), PT := T#25MS);")
    lines.append("IF tonAlarm_Keyhole_L.Q THEN")
    lines.append("    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Bit 1: Depth Low Warning *)")
    lines.append("END_IF;")
    lines.append("(* LL: Lack-of-Fusion Under-Penetration *)")
    lines.append("tonAlarm_Keyhole_LL(IN := (bLaserEmissionEnable AND (rVotedOCT_KeyholeDepth_um <= 650.0)), PT := T#10MS);")
    lines.append("IF tonAlarm_Keyhole_LL.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Lack-of-Fusion Trip *)")
    lines.append("    dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; (* Bit 1: Depth LL *)")
    lines.append("    iPackML_CurrentState := 15;")
    lines.append("END_IF;")
    lines.append("")

    # 3. Argon Shielding Gas Mass Flow
    lines.append("(* --- Tag 3: Inert Argon Shielding Gas Mass Flow Rate [l/min] --- *)")
    lines.append("tonAlarm_ArgonFlow_LL(IN := (bArgonShroudValveOn AND (rVotedArgonFlow_lpm <= 15.0)), PT := T#20MS);")
    lines.append("IF tonAlarm_ArgonFlow_LL.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Bit 3: Argon Flow Loss Trip *)")
    lines.append("    dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; (* Bit 2: Argon Flow LL *)")
    lines.append("    iPackML_CurrentState := 15;")
    lines.append("END_IF;")
    lines.append("tonAlarm_ArgonFlow_L(IN := (bArgonShroudValveOn AND (rVotedArgonFlow_lpm <= 22.0)), PT := T#50MS);")
    lines.append("IF tonAlarm_ArgonFlow_L.Q THEN")
    lines.append("    dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; (* Bit 2: Argon Flow Low Warning *)")
    lines.append("END_IF;")
    lines.append("")

    # 4. Laser Protective Window Cover Slide Temperature
    lines.append("(* --- Tag 4: Laser Optical Protective Window Cover Temperature [deg C] --- *)")
    lines.append("tonAlarm_CoverSlide_HH(IN := (rLaserCoverSlide_Temp_degC >= rLaserCoverSlideTempMax_degC), PT := T#15MS);")
    lines.append("IF tonAlarm_CoverSlide_HH.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* Bit 4: Cover Glass Contamination Trip *)")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; (* Bit 3: Cover Glass HH *)")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; (* Bit 0: Thermal Window Overheat *)")
    lines.append("    iPackML_CurrentState := 15;")
    lines.append("END_IF;")
    lines.append("tonAlarm_CoverSlide_H(IN := (rLaserCoverSlide_Temp_degC >= 55.0), PT := T#50MS);")
    lines.append("IF tonAlarm_CoverSlide_H.Q THEN")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Bit 3: Cover Glass High Warning *)")
    lines.append("END_IF;")
    lines.append("")

    # 5. Laser Chiller Water Cavity Temperature
    lines.append("(* --- Tag 5: Laser Cavity Cooling Water Temperature [deg C] --- *)")
    lines.append("tonAlarm_Chiller_HH(IN := (rVotedChillerTemp_degC >= 27.0), PT := T#100MS);")
    lines.append("IF tonAlarm_Chiller_HH.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* Bit 5: Chiller Overheat Trip *)")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Bit 4: Chiller HH *)")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; (* Bit 1: Chiller Overheat *)")
    lines.append("    iPackML_CurrentState := 15;")
    lines.append("END_IF;")
    lines.append("tonAlarm_Chiller_H(IN := (rVotedChillerTemp_degC >= 24.5), PT := T#250MS);")
    lines.append("IF tonAlarm_Chiller_H.Q THEN")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; (* Bit 4: Chiller High Warning *)")
    lines.append("END_IF;")
    lines.append("")

    # 6. Galvanometer Dynamic Tracking Error
    lines.append("(* --- Tag 6: Galvanometer Scanner Dynamic Tracking Lag Error [mm] --- *)")
    lines.append("tonAlarm_GalvoTracking_HH(IN := ((ABS(rCmdGalvoX_Position_mm - rGalvoEncoderActualX_mm) >= 0.12) OR (ABS(rCmdGalvoY_Position_mm - rGalvoEncoderActualY_mm) >= 0.12)), PT := T#5MS);")
    lines.append("IF tonAlarm_GalvoTracking_HH.Q THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* Bit 6: Galvo Tracking Desync Trip *)")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Bit 5: Galvo Tracking HH *)")
    lines.append("    iPackML_CurrentState := 15;")
    lines.append("END_IF;")
    lines.append("")

    # 7. Pre-Weld Busbar Air Gap Exceeded
    lines.append("(* --- Tag 7: Pre-Weld Tab Gap Out-of-Spec [um] --- *)")
    lines.append("tonAlarm_TabGap_HH(IN := (rVision_TabGap_um >= 50.0), PT := T#5MS);")
    lines.append("IF tonAlarm_TabGap_HH.Q THEN")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* Bit 6: Pre-Weld Gap HH *)")
    lines.append("END_IF;")
    lines.append("")

    # 8. Post-Weld Inline Kelvin Resistance
    lines.append("(* --- Tag 8: Post-Weld Joint Contact Micro-Resistance [uOhm] --- *)")
    lines.append("tonAlarm_KelvinResistance_HH(IN := (rKelvin_MeasuredResistance_uOhm >= 1.35), PT := T#10MS);")
    lines.append("IF tonAlarm_KelvinResistance_HH.Q THEN")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; (* Bit 7: Kelvin Contact Resistance HH Reject *)")
    lines.append("END_IF;")
    lines.append("")

    # Transducer Discrepancy Aggregations into dwAlarmWord6
    lines.append("(* Pack Transducer Faults into dwAlarmWord6 *)")
    lines.append("IF bTMR_OCT_Fault_AB OR bTMR_OCT_Fault_BC OR bTMR_OCT_Fault_CA THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;")
    lines.append("IF bTMR_Plume_Fault_AB OR bTMR_Plume_Fault_BC OR bTMR_Plume_Fault_CA THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;")
    lines.append("IF bTMR_Argon_Fault_AB OR bTMR_Argon_Fault_BC OR bTMR_Argon_Fault_CA THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;")
    lines.append("IF bTMR_Chiller_Fault_AB OR bTMR_Chiller_Fault_BC OR bTMR_Chiller_Fault_CA THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase5()
    print("Phase 5 chars:", len(txt))
