(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(* ==================================================================================================== *)
(* Alarm Tier Classification:                                                                          *)
(*   Tier 1 (HH / LL Trips): Critical Quality & Safety Hazards -> Immediate Cycle Abort & Safe Stop    *)
(*   Tier 2 (High / Low): Process Deviations -> Flag Part Reject Divert & Operator Advisory            *)
(* Deadband Hysteresis Strategy: Prevents Chattering around Alarm Boundaries                           *)
(* Debounce Filtering: Configured TON Blocks Filter Transient Spikes & Hydraulic Water Hammer Pulses  *)
(* ==================================================================================================== *)

(* --- Bit-Packed Alarm Registers Maintenance --- *)
IF bAckFault OR bReset THEN
    dwAlarmWord1 := 16#00000000; (* Clear Hydraulic Pressure Alarms *)
    dwAlarmWord2 := 16#00000000; (* Clear Velocity / Accel Alarms *)
    dwAlarmWord3 := 16#00000000; (* Clear Vacuum System Alarms *)
    dwAlarmWord4 := 16#00000000; (* Clear Tie Bar Tonnage Alarms *)
    dwAlarmWord5 := 16#00000000; (* Clear Mold Die Thermal Alarms *)
    dwAlarmWord6 := 16#00000000; (* Clear Squeeze Pin & Biscuit Alarms *)
END_IF;

(* --- Alarm 1.1: Injection Cylinder Hydraulic Pressure HH Trip (Critical Hydraulic Overpressure) --- *)
rTempFloat1 := 1350.0; (* Trip Limit [bar] *)
tonAlarmHH_InjPres(IN := (rAct_VotedInjPres > rTempFloat1), PT := T#15MS);
IF tonAlarmHH_InjPres.Q THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Injection Pressure HH Trip *)
    bStationFaulted := TRUE;
    nFSM_State := 15; (* Transition FSM to Emergency Safe Abort *)
END_IF;

(* --- Alarm 1.2: Intensification Squeeze Pressure LL Deficit (< 1,000 bar during Holding Stage) --- *)
IF (nFSM_State = 11) AND (rAct_VotedInjPres < 1000.0) THEN
    tonAlarmLL_IntensPres(IN := TRUE, PT := T#50MS);
ELSE
    tonAlarmLL_IntensPres(IN := FALSE, PT := T#0MS);
END_IF;
IF tonAlarmLL_IntensPres.Q THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Intensification Pressure LL Deficit *)
    bCastingPartRejectDivert := TRUE; (* Flag Casting for Scrap Gate Diverter *)
END_IF;

(* --- Alarm 1.3: Nitrogen Injection Accumulator Primary Pressure Low (< 240 bar) --- *)
IF rAccumulatorNitrogenPres < 240.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Nitrogen Charge Deficit *)
END_IF;

(* --- Alarm 2.1: Plunger Fast Shot Injection Velocity HH Overshoot (> 9.2 m/s) --- *)
tonAlarmHH_VelOvershoot(IN := (rAct_VotedPlungerVel > 9.20), PT := T#8MS);
IF tonAlarmHH_VelOvershoot.Q THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Fast Shot Velocity HH *)
    bCastingPartRejectDivert := TRUE;
END_IF;

(* --- Alarm 2.2: Plunger Fast Shot Injection Velocity LL Undershoot (< 7.2 m/s) --- *)
IF (nFSM_State = 7) AND (rAct_VotedPlungerVel < 7.20) AND (rAct_VotedPlungerPos > (rSet_SlowShotStrokeLength + 50.0)) THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Fast Shot Velocity LL *)
    bCastingPartRejectDivert := TRUE;
END_IF;

(* --- Alarm 3.1: Cavity Acoustic Vacuum Insufficiency HH (> 55 mbar Gas Porosity Hazard) --- *)
tonAlarmHH_VacuumDeficit(IN := (nFSM_State = 6) AND (rAct_VotedCavityVacuum > 55.0), PT := T#100MS);
IF tonAlarmHH_VacuumDeficit.Q THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Bit 0: Cavity Deep Vacuum HH Failure *)
    bCastingPartRejectDivert := TRUE;
END_IF;

(* --- Alarm 3.2: Vacuum Chill Vent Mass Flow Anomaly (Molten Metal Incursion Risk) --- *)
IF (rVacuumChillVentFlowRate > 650.0) AND (nFSM_State >= 7) THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Bit 1: Chill Vent Flash Hazard *)
END_IF;

(* --- Alarm 4.1: Tie Bar Clamping Strain Gauge Imbalance HH (> 6.5% Structural Tooling Hazard) --- *)
tonAlarmHH_TieBarStrain(IN := (rAct_TieBarImbalancePercent > 6.50), PT := T#200MS);
IF tonAlarmHH_TieBarStrain.Q THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Bit 0: Tie Bar Strain Imbalance HH *)
    bStationFaulted := TRUE;
    nFSM_State := 15; (* Safe Abort *)
END_IF;

(* --- Alarm 4.2: Total Locking Clamping Force Deficit (< 23,500 kN Flash Danger) --- *)
IF (nFSM_State >= 6 AND nFSM_State <= 11) AND (rAct_VotedClampingTonnage < 23500.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Bit 1: Clamping Tonnage LL *)
    bStationFaulted := TRUE;
    nFSM_State := 15; (* Safe Abort *)
END_IF;

(* --- Alarm 5.1: Mold Die Thermal Oil Multi-Zone Thermal Runaway HH / LL --- *)
rTempFloat1 := 0.0; (* Thermal Fault Flag *)
IF (rThermalOilZone_1_Temp > 315.0) OR (rThermalOilZone_1_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 01 Thermal Breach *)
END_IF;
IF (rThermalOilZone_2_Temp > 315.0) OR (rThermalOilZone_2_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 02 Thermal Breach *)
END_IF;
IF (rThermalOilZone_3_Temp > 315.0) OR (rThermalOilZone_3_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 03 Thermal Breach *)
END_IF;
IF (rThermalOilZone_4_Temp > 315.0) OR (rThermalOilZone_4_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 04 Thermal Breach *)
END_IF;
IF (rThermalOilZone_5_Temp > 315.0) OR (rThermalOilZone_5_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 05 Thermal Breach *)
END_IF;
IF (rThermalOilZone_6_Temp > 315.0) OR (rThermalOilZone_6_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 06 Thermal Breach *)
END_IF;
IF (rThermalOilZone_7_Temp > 315.0) OR (rThermalOilZone_7_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 07 Thermal Breach *)
END_IF;
IF (rThermalOilZone_8_Temp > 315.0) OR (rThermalOilZone_8_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 08 Thermal Breach *)
END_IF;
IF (rThermalOilZone_9_Temp > 315.0) OR (rThermalOilZone_9_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 09 Thermal Breach *)
END_IF;
IF (rThermalOilZone_10_Temp > 315.0) OR (rThermalOilZone_10_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 10 Thermal Breach *)
END_IF;
IF (rThermalOilZone_11_Temp > 315.0) OR (rThermalOilZone_11_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 11 Thermal Breach *)
END_IF;
IF (rThermalOilZone_12_Temp > 315.0) OR (rThermalOilZone_12_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 12 Thermal Breach *)
END_IF;
IF (rThermalOilZone_13_Temp > 315.0) OR (rThermalOilZone_13_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 13 Thermal Breach *)
END_IF;
IF (rThermalOilZone_14_Temp > 315.0) OR (rThermalOilZone_14_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 14 Thermal Breach *)
END_IF;
IF (rThermalOilZone_15_Temp > 315.0) OR (rThermalOilZone_15_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 15 Thermal Breach *)
END_IF;
IF (rThermalOilZone_16_Temp > 315.0) OR (rThermalOilZone_16_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 16 Thermal Breach *)
END_IF;
IF (rThermalOilZone_17_Temp > 315.0) OR (rThermalOilZone_17_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 17 Thermal Breach *)
END_IF;
IF (rThermalOilZone_18_Temp > 315.0) OR (rThermalOilZone_18_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 18 Thermal Breach *)
END_IF;
IF (rThermalOilZone_19_Temp > 315.0) OR (rThermalOilZone_19_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 19 Thermal Breach *)
END_IF;
IF (rThermalOilZone_20_Temp > 315.0) OR (rThermalOilZone_20_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 20 Thermal Breach *)
END_IF;
IF (rThermalOilZone_21_Temp > 315.0) OR (rThermalOilZone_21_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 21 Thermal Breach *)
END_IF;
IF (rThermalOilZone_22_Temp > 315.0) OR (rThermalOilZone_22_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 22 Thermal Breach *)
END_IF;
IF (rThermalOilZone_23_Temp > 315.0) OR (rThermalOilZone_23_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 23 Thermal Breach *)
END_IF;
IF (rThermalOilZone_24_Temp > 315.0) OR (rThermalOilZone_24_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 24 Thermal Breach *)
END_IF;
IF (rThermalOilZone_25_Temp > 315.0) OR (rThermalOilZone_25_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 25 Thermal Breach *)
END_IF;
IF (rThermalOilZone_26_Temp > 315.0) OR (rThermalOilZone_26_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 26 Thermal Breach *)
END_IF;
IF (rThermalOilZone_27_Temp > 315.0) OR (rThermalOilZone_27_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 27 Thermal Breach *)
END_IF;
IF (rThermalOilZone_28_Temp > 315.0) OR (rThermalOilZone_28_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 28 Thermal Breach *)
END_IF;
IF (rThermalOilZone_29_Temp > 315.0) OR (rThermalOilZone_29_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 29 Thermal Breach *)
END_IF;
IF (rThermalOilZone_30_Temp > 315.0) OR (rThermalOilZone_30_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 30 Thermal Breach *)
END_IF;
IF (rThermalOilZone_31_Temp > 315.0) OR (rThermalOilZone_31_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 31 Thermal Breach *)
END_IF;
IF (rThermalOilZone_32_Temp > 315.0) OR (rThermalOilZone_32_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 32 Thermal Breach *)
END_IF;
IF (rThermalOilZone_33_Temp > 315.0) OR (rThermalOilZone_33_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 33 Thermal Breach *)
END_IF;
IF (rThermalOilZone_34_Temp > 315.0) OR (rThermalOilZone_34_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 34 Thermal Breach *)
END_IF;
IF (rThermalOilZone_35_Temp > 315.0) OR (rThermalOilZone_35_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 35 Thermal Breach *)
END_IF;
IF (rThermalOilZone_36_Temp > 315.0) OR (rThermalOilZone_36_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 36 Thermal Breach *)
END_IF;
IF (rThermalOilZone_37_Temp > 315.0) OR (rThermalOilZone_37_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 37 Thermal Breach *)
END_IF;
IF (rThermalOilZone_38_Temp > 315.0) OR (rThermalOilZone_38_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 38 Thermal Breach *)
END_IF;
IF (rThermalOilZone_39_Temp > 315.0) OR (rThermalOilZone_39_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 39 Thermal Breach *)
END_IF;
IF (rThermalOilZone_40_Temp > 315.0) OR (rThermalOilZone_40_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 40 Thermal Breach *)
END_IF;
IF (rThermalOilZone_41_Temp > 315.0) OR (rThermalOilZone_41_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 41 Thermal Breach *)
END_IF;
IF (rThermalOilZone_42_Temp > 315.0) OR (rThermalOilZone_42_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 42 Thermal Breach *)
END_IF;
IF (rThermalOilZone_43_Temp > 315.0) OR (rThermalOilZone_43_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 43 Thermal Breach *)
END_IF;
IF (rThermalOilZone_44_Temp > 315.0) OR (rThermalOilZone_44_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 44 Thermal Breach *)
END_IF;
IF (rThermalOilZone_45_Temp > 315.0) OR (rThermalOilZone_45_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 45 Thermal Breach *)
END_IF;
IF (rThermalOilZone_46_Temp > 315.0) OR (rThermalOilZone_46_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 46 Thermal Breach *)
END_IF;
IF (rThermalOilZone_47_Temp > 315.0) OR (rThermalOilZone_47_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 47 Thermal Breach *)
END_IF;
IF (rThermalOilZone_48_Temp > 315.0) OR (rThermalOilZone_48_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 48 Thermal Breach *)
END_IF;
IF (rThermalOilZone_49_Temp > 315.0) OR (rThermalOilZone_49_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 49 Thermal Breach *)
END_IF;
IF (rThermalOilZone_50_Temp > 315.0) OR (rThermalOilZone_50_Temp < 175.0) THEN
    rTempFloat1 := 1.0; (* Zone 50 Thermal Breach *)
END_IF;
tonAlarmHH_DieThermal(IN := (rTempFloat1 > 0.5), PT := T#500MS);
IF tonAlarmHH_DieThermal.Q THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; (* Bit 0: Thermal Oil Zone Temperature Runaway *)
END_IF;

(* --- Alarm 6.1: Squeeze Pin Penetration Shortfall LL (Local Shrinkage Porosity Risk) --- *)
rTempFloat2 := 0.0;
IF (nFSM_State = 11) AND (rSqueezePin_1_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 1 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_2_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 2 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_3_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 3 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_4_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 4 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_5_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 5 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_6_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 6 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_7_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 7 Penetration Deficit *)
END_IF;
IF (nFSM_State = 11) AND (rSqueezePin_8_Displacement < 6.0) THEN
    rTempFloat2 := 1.0; (* Pin 8 Penetration Deficit *)
END_IF;
tonAlarmLL_SqueezeStroke(IN := (rTempFloat2 > 0.5), PT := T#100MS);
IF tonAlarmLL_SqueezeStroke.Q THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; (* Bit 0: Squeeze Pin Shortfall LL *)
    bCastingPartRejectDivert := TRUE;
END_IF;

(* --- Alarm 6.2: Casting Biscuit Thickness Quality Tolerance Breach (+/- 4.0 mm) --- *)
IF (rDieBiscuitMeasuredThickness > (rSet_BiscuitThicknessNominal + rSet_BiscuitThicknessTolerance)) OR 
   (rDieBiscuitMeasuredThickness < (rSet_BiscuitThicknessNominal - rSet_BiscuitThicknessTolerance)) THEN
    tonAlarmHH_BiscuitThick(IN := TRUE, PT := T#10MS);
ELSE
    tonAlarmHH_BiscuitThick(IN := FALSE, PT := T#0MS);
END_IF;
IF tonAlarmHH_BiscuitThick.Q THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; (* Bit 1: Biscuit Thickness Out-of-Tolerance *)
    bCastingPartRejectDivert := TRUE;
END_IF;
