# Part 7: Phase 5 (ISA-18.2 Alarms & Status Words)
PART_7_PHASE5 = """(*
========================================================================================================================
PHASE 5: ISA-18.2 MULTI-TIERED ALARMS & 32-BIT BIT-PACKED STATUS WORDS
========================================================================================================================
*)
(* --- SUB-PHASE 5A: TRIP POINT & DEADBAND HYSTERESIS EVALUATION --- *)

(* 1. Melt Pool Peak Core Temperature Alarm Matrix with 50.0 [deg C] Deadband *)
IF (rVotedMeltPoolTemp_DegC >= rMeltTemp_HH_Trip_DegC) THEN
    bAlarm_MeltTemp_HH := TRUE;
ELSIF (rVotedMeltPoolTemp_DegC <= (rMeltTemp_HH_Trip_DegC - rMeltTemp_Deadband_DegC)) THEN
    IF (bReset) THEN bAlarm_MeltTemp_HH := FALSE; END_IF;
END_IF;

IF (rVotedMeltPoolTemp_DegC >= rMeltTemp_H_Trip_DegC) THEN
    bAlarm_MeltTemp_H := TRUE;
ELSIF (rVotedMeltPoolTemp_DegC <= (rMeltTemp_H_Trip_DegC - rMeltTemp_Deadband_DegC)) THEN
    bAlarm_MeltTemp_H := FALSE;
END_IF;

(* Low Temperature Alarms Active Only During Active Hybrid Pulse Fusion *)
IF (eCurrentState = STATE_HYBRID_LASER_PULSE) AND (rStateTimer_ms >= 50.0) THEN
    IF (rVotedMeltPoolTemp_DegC <= rMeltTemp_LL_Trip_DegC) THEN
        bAlarm_MeltTemp_LL := TRUE;
    ELSIF (rVotedMeltPoolTemp_DegC >= (rMeltTemp_LL_Trip_DegC + rMeltTemp_Deadband_DegC)) THEN
        IF (bReset) THEN bAlarm_MeltTemp_LL := FALSE; END_IF;
    END_IF;

    IF (rVotedMeltPoolTemp_DegC <= rMeltTemp_L_Trip_DegC) THEN
        bAlarm_MeltTemp_L := TRUE;
    ELSIF (rVotedMeltPoolTemp_DegC >= (rMeltTemp_L_Trip_DegC + rMeltTemp_Deadband_DegC)) THEN
        bAlarm_MeltTemp_L := FALSE;
    END_IF;
ELSE
    bAlarm_MeltTemp_L := FALSE;
    IF (bReset) THEN bAlarm_MeltTemp_LL := FALSE; END_IF;
END_IF;

(* 2. Hairpin Pin-to-Pin Joint Gap Alarm Matrix with 5.0 [um] (0.005 mm) Deadband *)
IF (rVotedHairpinGap_um >= rGap_HH_Trip_um) THEN
    bAlarm_Gap_HH := TRUE;
ELSIF (rVotedHairpinGap_um <= (rGap_HH_Trip_um - rGap_Deadband_um)) THEN
    IF (bReset) THEN bAlarm_Gap_HH := FALSE; END_IF;
END_IF;

IF (rVotedHairpinGap_um >= rGap_H_Trip_um) THEN
    bAlarm_Gap_H := TRUE;
ELSIF (rVotedHairpinGap_um <= (rGap_H_Trip_um - rGap_Deadband_um)) THEN
    bAlarm_Gap_H := FALSE;
END_IF;

(* 3. Four-Wire Kelvin Joint DC Micro-Resistance Alarm Matrix with 0.10 [uOhm] Deadband *)
IF (rLastJointResistance_uOhm >= rResistance_HH_Trip_uOhm) THEN
    bAlarm_Resistance_HH := TRUE;
ELSIF (rLastJointResistance_uOhm <= (rResistance_HH_Trip_uOhm - rResistance_Deadband_uOhm)) THEN
    IF (bReset) THEN bAlarm_Resistance_HH := FALSE; END_IF;
END_IF;

IF (rLastJointResistance_uOhm >= rResistance_H_Trip_uOhm) THEN
    bAlarm_Resistance_H := TRUE;
ELSIF (rLastJointResistance_uOhm <= (rResistance_H_Trip_uOhm - rResistance_Deadband_uOhm)) THEN
    bAlarm_Resistance_H := FALSE;
END_IF;

(* 4. Shielding Gas Supply Manifold Pressure Alarms with 0.30 [bar] Deadband *)
IF (rShieldGasPressure_bar >= rGasPress_HH_Trip_bar) THEN
    bAlarm_GasPress_HH := TRUE;
ELSIF (rShieldGasPressure_bar <= (rGasPress_HH_Trip_bar - rGasPress_Deadband_bar)) THEN
    bAlarm_GasPress_HH := FALSE;
END_IF;

IF (rShieldGasPressure_bar <= rGasPress_LL_Trip_bar) THEN
    bAlarm_GasPress_LL := TRUE;
ELSIF (rShieldGasPressure_bar >= (rGasPress_LL_Trip_bar + rGasPress_Deadband_bar)) THEN
    IF (bReset) THEN bAlarm_GasPress_LL := FALSE; END_IF;
END_IF;

(* 5. Laser Cooling Water Temperature Alarms with 1.5 [deg C] Deadband *)
IF (rLaserChillerWaterTemp_DegC >= rChillerTemp_HH_Trip_DegC) THEN
    bAlarm_ChillerTemp_HH := TRUE;
ELSIF (rLaserChillerWaterTemp_DegC <= (rChillerTemp_HH_Trip_DegC - rChillerTemp_Deadband_DegC)) THEN
    IF (bReset) THEN bAlarm_ChillerTemp_HH := FALSE; END_IF;
END_IF;

(* 6. Stator Hydraulic/Pneumatic Clamping Pressure Loss Alarms *)
IF (bStatorClampActuateCmd AND (rStatorClampingPressure_bar <= rClampPress_LL_Trip_bar)) THEN
    bAlarm_ClampPress_LL := TRUE;
ELSIF (rStatorClampingPressure_bar >= (rClampPress_LL_Trip_bar + rClampPress_Deadband_bar)) THEN
    IF (bReset) THEN bAlarm_ClampPress_LL := FALSE; END_IF;
END_IF;

(* 7. Crown Twisting Tool Force Overload / Incomplete Compression *)
IF (bCrownTwistActuateCmd AND ((rCrownTwistToolForce_kN < rTwistForce_LL_Trip_kN) OR (rCrownTwistToolForce_kN > rTwistForce_HH_Trip_kN))) THEN
    bAlarm_TwistForce_Fault := TRUE;
ELSIF (rCrownTwistToolForce_kN >= (rTwistForce_LL_Trip_kN + rTwistForce_Deadband_kN)) AND (rCrownTwistToolForce_kN <= (rTwistForce_HH_Trip_kN - rTwistForce_Deadband_kN)) THEN
    IF (bReset) THEN bAlarm_TwistForce_Fault := FALSE; END_IF;
END_IF;

(* 8. Insulation Enamel Laser Ablation Soot Exhaust Airflow Loss *)
IF (bExhaustFanStartCmd AND (rExhaustAirFlow_m3h <= rExhaustAir_LL_Trip_m3h)) THEN
    bAlarm_ExhaustAir_LL := TRUE;
ELSIF (rExhaustAirFlow_m3h >= (rExhaustAir_LL_Trip_m3h + rExhaustAir_Deadband_m3h)) THEN
    bAlarm_ExhaustAir_LL := FALSE;
END_IF;

(* Fault Reset Clearance for Latched Alarms *)
IF (bReset) THEN
    bAlarm_IndexingPositionError := FALSE;
    bAlarm_GalvoTrackingError := FALSE;
    bAlarm_PyroTMR_Critical := FALSE;
    bAlarm_VisionTMR_Critical := FALSE;
END_IF;

(* Master Summary Alarm Trip Aggregation *)
bAlarmSummaryTrip := bAlarm_MeltTemp_HH OR bAlarm_MeltTemp_LL OR bAlarm_Gap_HH OR bAlarm_Resistance_HH
                   OR bAlarm_GasPress_LL OR bAlarm_ChillerTemp_HH OR bAlarm_ClampPress_LL
                   OR bAlarm_PyroTMR_Critical OR bAlarm_VisionTMR_Critical OR bAlarm_IndexingPositionError
                   OR bAlarm_GalvoTrackingError;

(* --- SUB-PHASE 5B: 32-BIT BIT-PACKED ISA-18.2 ALARM STATUS WORD COMPILATION --- *)
dwISAAlarmStatusWord := 16#0000_0000;
IF (bAlarm_MeltTemp_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0001; END_IF; (* Bit 0 *)
IF (bAlarm_MeltTemp_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0002; END_IF; (* Bit 1 *)
IF (bAlarm_MeltTemp_L) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0004; END_IF; (* Bit 2 *)
IF (bAlarm_MeltTemp_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0008; END_IF; (* Bit 3 *)
IF (bAlarm_Gap_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0010; END_IF; (* Bit 4 *)
IF (bAlarm_Gap_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0020; END_IF; (* Bit 5 *)
IF (bAlarm_Resistance_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0040; END_IF; (* Bit 6 *)
IF (bAlarm_Resistance_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0080; END_IF; (* Bit 7 *)
IF (bAlarm_GasPress_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0100; END_IF; (* Bit 8 *)
IF (bAlarm_GasPress_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0200; END_IF; (* Bit 9 *)
IF (bAlarm_ChillerTemp_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0400; END_IF; (* Bit 10 *)
IF (bAlarm_ClampPress_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0800; END_IF; (* Bit 11 *)
IF (bAlarm_TwistForce_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_1000; END_IF; (* Bit 12 *)
IF (bAlarm_ExhaustAir_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_2000; END_IF; (* Bit 13 *)
IF (bAlarm_PyroTMR_Critical) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_4000; END_IF; (* Bit 14 *)
IF (bAlarm_VisionTMR_Critical) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_8000; END_IF; (* Bit 15 *)
IF (bAlarm_IndexingPositionError) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0001_0000; END_IF; (* Bit 16 *)
IF (bAlarm_GalvoTrackingError) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0002_0000; END_IF; (* Bit 17 *)
IF (bTMRMeltPoolDegraded) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0004_0000; END_IF; (* Bit 18 *)
IF (bTMRVisionGapDegraded) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0008_0000; END_IF; (* Bit 19 *)
IF (bPyroCh1_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0010_0000; END_IF; (* Bit 20 *)
IF (bPyroCh2_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0020_0000; END_IF; (* Bit 21 *)
IF (bPyroCh3_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0040_0000; END_IF; (* Bit 22 *)
IF (bGapCh1_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0080_0000; END_IF; (* Bit 23 *)
IF (bGapCh2_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0100_0000; END_IF; (* Bit 24 *)
IF (bGapCh3_Fault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0200_0000; END_IF; (* Bit 25 *)
IF (nTotalWeldsRejected > 0) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0400_0000; END_IF; (* Bit 26 *)
IF (bEmergencyStopActive) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0800_0000; END_IF; (* Bit 27 *)
IF (bSystemFault) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#1000_0000; END_IF; (* Bit 28 *)
IF (rCurrentCycleTimer_s > 120.0) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#2000_0000; END_IF; (* Bit 29 *)
IF (bAlarmSummaryTrip) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#4000_0000; END_IF; (* Bit 30 *)
IF (eCurrentState = STATE_EMERGENCY_SAFE_HOLD) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#8000_0000; END_IF; (* Bit 31 *)

(* --- SUB-PHASE 5C: 32-BIT BIT-PACKED SYSTEM OPERATIONAL STATUS WORD COMPILATION --- *)
dwSystemStatusWord := 16#0000_0000;
IF (bSystemReady) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0001; END_IF; (* Bit 0 *)
IF (bCycleActive) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0002; END_IF; (* Bit 1 *)
IF (bCycleComplete) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0004; END_IF; (* Bit 2 *)
IF (bSystemFault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0008; END_IF; (* Bit 3 *)
IF (bEmergencyStopActive) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0010; END_IF; (* Bit 4 *)
IF (bStatorClampActuateCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0020; END_IF; (* Bit 5 *)
IF (bCrownTwistActuateCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0040; END_IF; (* Bit 6 *)
IF (bLaserSafetyShutterOpenCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0080; END_IF; (* Bit 7 *)
IF (bLaserEmissionEnableCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0100; END_IF; (* Bit 8 *)
IF (bShieldGasSolenoidCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0200; END_IF; (* Bit 9 *)
IF (bExhaustFanStartCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0400; END_IF; (* Bit 10 *)
IF (bBlowoffNozzleSolenoidCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_0800; END_IF; (* Bit 11 *)
IF (bKelvinProbeEngageCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_1000; END_IF; (* Bit 12 *)
IF (bIndexerIndexTriggerCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_2000; END_IF; (* Bit 13 *)
IF (ABS(rIndexerActualAngle_deg - rIndexerTargetAngle_deg) <= 0.005) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_4000; END_IF; (* Bit 14 *)
IF (ABS(rGalvoZ_Actual_mm - rGalvoZ_FocusOffset_mm) <= 0.025) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0000_8000; END_IF; (* Bit 15 *)
IF (NOT bPyroCh1_Fault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0001_0000; END_IF; (* Bit 16 *)
IF (NOT bPyroCh2_Fault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0002_0000; END_IF; (* Bit 17 *)
IF (NOT bPyroCh3_Fault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0004_0000; END_IF; (* Bit 18 *)
IF (NOT bGapCh1_Fault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0008_0000; END_IF; (* Bit 19 *)
IF (NOT bGapCh2_Fault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0010_0000; END_IF; (* Bit 20 *)
IF (NOT bGapCh3_Fault) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0020_0000; END_IF; (* Bit 21 *)
IF (eCurrentState = STATE_HYBRID_LASER_PULSE) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0040_0000; END_IF; (* Bit 22 *)
IF (rLaserBluePowerCmd_W > 10.0) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0080_0000; END_IF; (* Bit 23 *)
IF (rLaserIRPowerCmd_W > 10.0) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0100_0000; END_IF; (* Bit 24 *)
IF (rLaserWobbleRadius_mm > 0.05) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0200_0000; END_IF; (* Bit 25 *)
IF (nTotalWeldsAccepted > 0) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0400_0000; END_IF; (* Bit 26 *)
IF (nTotalWeldsRejected > 0) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#0800_0000; END_IF; (* Bit 27 *)
IF (NOT bStatorClampActuateCmd) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#1000_0000; END_IF; (* Bit 28 *)
IF (nTotalStatorPinPairs = 192) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#2000_0000; END_IF; (* Bit 29 *)
IF (bEnable AND bSystemReady) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#4000_0000; END_IF; (* Bit 30 *)
IF ((nCurrentWeldPairIndex MOD 2) = 1) THEN dwSystemStatusWord := dwSystemStatusWord OR 16#8000_0000; END_IF; (* Bit 31 *)

bFirstRunComplete := TRUE;
END_FUNCTION_BLOCK
"""

print("Part 7 defined, length:", len(PART_7_PHASE5))
