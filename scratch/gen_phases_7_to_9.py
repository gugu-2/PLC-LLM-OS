# scratch/gen_phases_7_to_9.py
# Lumina Elite Synthetic Data Architect (V7 Max-Persona)
# Domain: Plastics & Polymers Processing / 5-Layer Barrier Cast Film Line with 64-Zone Die Bolt Control
# Phases 7, 8, 9

def get_phase7():
    return """(* ==================================================================================================================== *)
(* PHASE 7: 14-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE (FSM)                                         *)
(* ==================================================================================================================== *)

(* Global Safety Interlock Check: Immediate Transition to Emergency Trip *)
IF NOT bEmergencyStop OR bMeltPress_HH THEN
    nState := 999; (* Emergency Overpressure / Safety Trip *)
END_IF;

(* Track State Dwell Elapsed Timer *)
IF nState = nPreviousState THEN
    rStateDwell_sec := rStateDwell_sec + rTs_sec;
ELSE
    rStateDwell_sec := 0.0;
    nPreviousState := nState;
END_IF;

CASE nState OF

    0: (* STATE 00: OFFLINE STANDBY *)
        rChillRollSpeed_Cmd_mps := 0.0;
        rAirKnifeBlower_Cmd_Hz  := 0.0;
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 0.0;
        rWinderTension_Cmd_N    := 0.0;
        rChillRollValve_Cmd_pct := 10.0;
        bRollChangePermissive   := FALSE;
        bEmergencyTripActive    := FALSE;

        IF bExecute AND bEmergencyStop THEN
            nState := 10; (* Transition to Die Preheating Soak *)
        END_IF;

    10: (* STATE 10: DIE PREHEATING SOAK *)
        rChillRollSpeed_Cmd_mps := 0.0;
        rAirKnifeBlower_Cmd_Hz  := 0.0;
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 0.0;
        rWinderTension_Cmd_N    := 0.0;
        rChillRollValve_Cmd_pct := 15.0;

        (* Check Die Body Heating Thermal Equilibrium *)
        IF rDieBody_AvgTemp_degC >= 210.0 THEN
            rPreheatSoakTimer_sec := rPreheatSoakTimer_sec + rTs_sec;
            IF rPreheatSoakTimer_sec >= 120.0 THEN
                bPreheatDone := TRUE;
                IF bAutoMode THEN
                    nState := 20; (* Transition to Feedblock Extruder Sync *)
                END_IF;
            END_IF;
        ELSE
            rPreheatSoakTimer_sec := 0.0;
            bPreheatDone := FALSE;
        END_IF;

    20: (* STATE 20: FEEDBLOCK EXTRUDER SPEED SYNC *)
        rChillRollSpeed_Cmd_mps := 0.50; (* Creep speed for chill roll *)
        rAirKnifeBlower_Cmd_Hz  := 0.0;
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 15.0; (* Extruders running at minimum metering speed *)
        rWinderTension_Cmd_N    := 0.0;
        rChillRollValve_Cmd_pct := 25.0;

        (* Verify All 5 Extruder Melt Temperatures within Process Window *)
        IF (rExtruderA_MeltTemp_degC >= 200.0) AND (rExtruderB_MeltTemp_degC >= 205.0) AND
           (rExtruderC_MeltTemp_degC >= 205.0) AND (rExtruderD_MeltTemp_degC >= 205.0) AND
           (rExtruderE_MeltTemp_degC >= 210.0) AND (rVoted_MeltPressure_bar >= 90.0) THEN
            rExtruderSyncTimer_sec := rExtruderSyncTimer_sec + rTs_sec;
            IF rExtruderSyncTimer_sec >= 45.0 THEN
                bExtrudersSynced := TRUE;
                nState := 30; (* Transition to Melt Curtain Extrusion *)
            END_IF;
        ELSE
            rExtruderSyncTimer_sec := 0.0;
            bExtrudersSynced := FALSE;
        END_IF;

    30: (* STATE 30: MELT CURTAIN EXTRUSION *)
        rChillRollSpeed_Cmd_mps := 0.80;
        rAirKnifeBlower_Cmd_Hz  := 0.0;
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 25.0; (* Ramp extruder screw speed *)
        rWinderTension_Cmd_N    := 0.0;
        rChillRollValve_Cmd_pct := 35.0;

        rCurtainDwellTimer_sec := rCurtainDwellTimer_sec + rTs_sec;
        (* Operator purge cycle can be requested here *)
        IF bPurgeRequest THEN
            nState := 120; (* Divert to Die Lip Purge Cycle *)
        ELSIF rCurtainDwellTimer_sec >= 30.0 AND rVoted_MeltPressure_bar >= 140.0 THEN
            nState := 40; (* Transition to Chill Roll Threading *)
        END_IF;

    40: (* STATE 40: CHILL ROLL THREADING *)
        rChillRollSpeed_Cmd_mps := 1.20;
        rAirKnifeBlower_Cmd_Hz  := 10.0; (* Low air flow to assist laydown *)
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 28.0;
        rWinderTension_Cmd_N    := 50.0; (* Initial dancer winder take-up tension *)
        rChillRollValve_Cmd_pct := 40.0;

        rThreadingDwellTimer_sec := rThreadingDwellTimer_sec + rTs_sec;
        IF rThreadingDwellTimer_sec >= 20.0 AND rWinderTensionFeedback_N >= 35.0 THEN
            bThreadingComplete := TRUE;
            nState := 50; (* Transition to Vacuum Box Pinning *)
        END_IF;

    50: (* STATE 50: VACUUM BOX PINNING *)
        rChillRollSpeed_Cmd_mps := 2.00;
        rAirKnifeBlower_Cmd_Hz  := 15.0;
        rVacuumBlower_Cmd_Hz    := 35.0; (* Energize vacuum stabilization box *)
        rExtruderMasterRPM_Cmd  := 35.0;
        rWinderTension_Cmd_N    := 80.0;
        rChillRollValve_Cmd_pct := 50.0;

        IF rVacuumBox_Pressure_mbar >= 4.5 THEN
            bPinningEstablished := TRUE;
            nState := 60; (* Transition to Air Knife Engagement *)
        END_IF;

    60: (* STATE 60: AIR KNIFE ENGAGEMENT *)
        rChillRollSpeed_Cmd_mps := 3.50;
        rAirKnifeBlower_Cmd_Hz  := 42.0; (* Energize high-velocity pinning air knife *)
        rVacuumBlower_Cmd_Hz    := 45.0;
        rExtruderMasterRPM_Cmd  := 42.0;
        rWinderTension_Cmd_N    := 110.0;
        rChillRollValve_Cmd_pct := 65.0;

        IF rAirKnife_Pressure_mbar >= 45.0 THEN
            bAirKnifeActive := TRUE;
            nState := 70; (* Transition to Radiometric Gauge Calibrate *)
        END_IF;

    70: (* STATE 70: RADIOMETRIC GAUGE SCANNING CALIBRATE *)
        rChillRollSpeed_Cmd_mps := rMasterLineSpeed_mps * 0.80;
        rAirKnifeBlower_Cmd_Hz  := 45.0;
        rVacuumBlower_Cmd_Hz    := 48.0;
        rExtruderMasterRPM_Cmd  := 45.0;
        rWinderTension_Cmd_N    := rWinderTensionSetpoint_N * 0.85;
        rChillRollValve_Cmd_pct := 70.0;

        rGaugeCalibTimer_sec := rGaugeCalibTimer_sec + rTs_sec;
        IF bBetaGauge_Online AND rGaugeCalibTimer_sec >= 15.0 THEN
            bGaugeCalibrated := TRUE;
            nState := 80; (* Transition to CD Profile Homing Baseline *)
        END_IF;

    80: (* STATE 80: CD PROFILE HOMING BASELINE *)
        rChillRollSpeed_Cmd_mps := rMasterLineSpeed_mps;
        rAirKnifeBlower_Cmd_Hz  := 48.0;
        rVacuumBlower_Cmd_Hz    := 50.0;
        rExtruderMasterRPM_Cmd  := 48.0;
        rWinderTension_Cmd_N    := rWinderTensionSetpoint_N;
        rChillRollValve_Cmd_pct := 75.0;

        (* Allow 3 full traverse scans to settle raw thickness buffer *)
        IF rStateDwell_sec >= 45.0 THEN
            bCD_HomingDone := TRUE;
            nState := 90; (* Transition to 64-Zone CD Profile Closed Loop *)
        END_IF;

    90: (* STATE 90: 64-ZONE CD PROFILE CLOSED-LOOP PRODUCTION *)
        (* Master Closed-Loop Operating State: MPC and 64-Zone CD Bolt Loops Active *)
        rChillRollSpeed_Cmd_mps := rMasterLineSpeed_mps + adU[1];
        rAirKnifeBlower_Cmd_Hz  := 48.0 + adU[2];
        rVacuumBlower_Cmd_Hz    := 50.0;
        rExtruderMasterRPM_Cmd  := 48.0 + adU[3];
        rWinderTension_Cmd_N    := rWinderTensionSetpoint_N;
        rChillRollValve_Cmd_pct := 75.0;
        bRollChangePermissive   := TRUE;

        (* Check Roll Turret Changeover Trigger *)
        IF bRollChangeTrigger THEN
            nState := 110; (* Transition to Roll Turret Changeover *)
        ELSIF bPurgeRequest THEN
            nState := 120; (* Transition to Die Lip Purge Cycle *)
        ELSIF NOT bAutoMode THEN
            nState := 100; (* Transition to Winder Tension Pacing Idle *)
        END_IF;

    100: (* STATE 100: WINDER TENSION PACING (MANUAL / TRIM MODE) *)
        rChillRollSpeed_Cmd_mps := rMasterLineSpeed_mps;
        rAirKnifeBlower_Cmd_Hz  := 45.0;
        rVacuumBlower_Cmd_Hz    := 45.0;
        rExtruderMasterRPM_Cmd  := 45.0;
        rWinderTension_Cmd_N    := rWinderTensionSetpoint_N;
        rChillRollValve_Cmd_pct := 70.0;

        IF bAutoMode AND bProfileInTolerance THEN
            nState := 90; (* Return to Full Closed-Loop *)
        END_IF;

    110: (* STATE 110: ROLL TURRET CHANGEOVER *)
        (* Maintain steady line speed and freeze bolt adjustments during flying splice *)
        rChillRollSpeed_Cmd_mps := rMasterLineSpeed_mps;
        rAirKnifeBlower_Cmd_Hz  := 48.0;
        rVacuumBlower_Cmd_Hz    := 50.0;
        rExtruderMasterRPM_Cmd  := 48.0;
        rWinderTension_Cmd_N    := rWinderTensionSetpoint_N * 1.15; (* Transient tension boost *)
        rChillRollValve_Cmd_pct := 75.0;
        bRollChangePermissive   := FALSE;

        rTurretChangeTimer_sec := rTurretChangeTimer_sec + rTs_sec;
        IF rTurretChangeTimer_sec >= 12.0 THEN
            rTurretChangeTimer_sec := 0.0;
            nState := 90; (* Return to Closed-Loop Production *)
        END_IF;

    120: (* STATE 120: DIE LIP PURGE CYCLE *)
        rChillRollSpeed_Cmd_mps := 0.50;
        rAirKnifeBlower_Cmd_Hz  := 5.0;
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 55.0; (* High throughput purge surge *)
        rWinderTension_Cmd_N    := 0.0;
        rChillRollValve_Cmd_pct := 30.0;
        bRollChangePermissive   := FALSE;

        (* Set all bolts to neutral 50% power during purge *)
        FOR i := 1 TO 64 DO
            arBoltPower_Cmd[i] := 50.0;
        END_FOR;

        rPurgeCycleTimer_sec := rPurgeCycleTimer_sec + rTs_sec;
        IF rPurgeCycleTimer_sec >= 60.0 OR NOT bPurgeRequest THEN
            rPurgeCycleTimer_sec := 0.0;
            nState := 30; (* Re-enter Melt Curtain Extrusion *)
        END_IF;

    999: (* STATE 999: EMERGENCY OVERPRESSURE / SAFETY TRIP *)
        (* Safe shutdown: Immediate stop of extruders and line drives *)
        rChillRollSpeed_Cmd_mps := 0.0;
        rAirKnifeBlower_Cmd_Hz  := 0.0;
        rVacuumBlower_Cmd_Hz    := 0.0;
        rExtruderMasterRPM_Cmd  := 0.0;
        rWinderTension_Cmd_N    := 0.0;
        rChillRollValve_Cmd_pct := 100.0; (* Max coolant to quench rolls *)
        bRollChangePermissive   := FALSE;
        bEmergencyTripActive    := TRUE;

        (* Turn off all 64 thermal bolt heaters *)
        FOR i := 1 TO 64 DO
            arBoltPower_Cmd[i] := 0.0;
        END_FOR;

        IF bReset AND bEmergencyStop AND NOT bMeltPress_HH THEN
            bEmergencyTripActive := FALSE;
            nState := 0; (* Reset to Offline Standby *)
        END_IF;

END_CASE;

nPackML_State := nState;
"""

def get_phase8():
    return """(* ==================================================================================================================== *)
(* PHASE 8: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS                                              *)
(* ==================================================================================================================== *)

(* Tier 1: Co-Extrusion Feedblock Inlet Melt Pressure Alarms *)
(* High-High Trip (320.0 bar) *)
IF rVoted_MeltPressure_bar >= rMeltPress_HH_Thresh THEN
    bMeltPress_HH := TRUE;
ELSIF rVoted_MeltPressure_bar <= (rMeltPress_HH_Thresh - rMeltPress_Deadband) THEN
    bMeltPress_HH := FALSE;
END_IF;

(* High Warning (290.0 bar) *)
IF rVoted_MeltPressure_bar >= rMeltPress_H_Thresh AND NOT bMeltPress_HH THEN
    bMeltPress_H := TRUE;
ELSIF rVoted_MeltPressure_bar <= (rMeltPress_H_Thresh - rMeltPress_Deadband) THEN
    bMeltPress_H := FALSE;
END_IF;

(* Low Warning (80.0 bar) *)
IF rVoted_MeltPressure_bar <= rMeltPress_L_Thresh AND NOT bMeltPress_LL THEN
    bMeltPress_L := TRUE;
ELSIF rVoted_MeltPressure_bar >= (rMeltPress_L_Thresh + rMeltPress_Deadband) THEN
    bMeltPress_L := FALSE;
END_IF;

(* Low-Low Trip (40.0 bar) *)
IF rVoted_MeltPressure_bar <= rMeltPress_LL_Thresh THEN
    bMeltPress_LL := TRUE;
ELSIF rVoted_MeltPressure_bar >= (rMeltPress_LL_Thresh + rMeltPress_Deadband) THEN
    bMeltPress_LL := FALSE;
END_IF;


(* Tier 2: Central Caliper Thickness Error Alarms *)
(* High-High Trip (+15.0 um) *)
IF (rVoted_FilmThickness_um - rTargetFilmThickness_um) >= rThickDev_HH_Thresh THEN
    bThickDev_HH := TRUE;
ELSIF (rVoted_FilmThickness_um - rTargetFilmThickness_um) <= (rThickDev_HH_Thresh - rThickDev_Deadband) THEN
    bThickDev_HH := FALSE;
END_IF;

(* High Warning (+7.0 um) *)
IF (rVoted_FilmThickness_um - rTargetFilmThickness_um) >= rThickDev_H_Thresh AND NOT bThickDev_HH THEN
    bThickDev_H := TRUE;
ELSIF (rVoted_FilmThickness_um - rTargetFilmThickness_um) <= (rThickDev_H_Thresh - rThickDev_Deadband) THEN
    bThickDev_H := FALSE;
END_IF;

(* Low Warning (-7.0 um) *)
IF (rVoted_FilmThickness_um - rTargetFilmThickness_um) <= rThickDev_L_Thresh AND NOT bThickDev_LL THEN
    bThickDev_L := TRUE;
ELSIF (rVoted_FilmThickness_um - rTargetFilmThickness_um) >= (rThickDev_L_Thresh + rThickDev_Deadband) THEN
    bThickDev_L := FALSE;
END_IF;

(* Low-Low Trip (-15.0 um) *)
IF (rVoted_FilmThickness_um - rTargetFilmThickness_um) <= rThickDev_LL_Thresh THEN
    bThickDev_LL := TRUE;
ELSIF (rVoted_FilmThickness_um - rTargetFilmThickness_um) >= (rThickDev_LL_Thresh + rThickDev_Deadband) THEN
    bThickDev_LL := FALSE;
END_IF;


(* Tier 3: Primary Chill Roll Surface Optical Pyrometer Temperature Alarms *)
(* High-High Trip (45.0 deg C) *)
IF rVoted_ChillRollTemp_degC >= rChillTemp_HH_Thresh THEN
    bChillTemp_HH := TRUE;
ELSIF rVoted_ChillRollTemp_degC <= (rChillTemp_HH_Thresh - rChillTemp_Deadband) THEN
    bChillTemp_HH := FALSE;
END_IF;

(* High Warning (35.0 deg C) *)
IF rVoted_ChillRollTemp_degC >= rChillTemp_H_Thresh AND NOT bChillTemp_HH THEN
    bChillTemp_H := TRUE;
ELSIF rVoted_ChillRollTemp_degC <= (rChillTemp_H_Thresh - rChillTemp_Deadband) THEN
    bChillTemp_H := FALSE;
END_IF;

(* Low Warning (15.0 deg C) *)
IF rVoted_ChillRollTemp_degC <= rChillTemp_L_Thresh AND NOT bChillTemp_LL THEN
    bChillTemp_L := TRUE;
ELSIF rVoted_ChillRollTemp_degC >= (rChillTemp_L_Thresh + rChillTemp_Deadband) THEN
    bChillTemp_L := FALSE;
END_IF;

(* Low-Low Trip (10.0 deg C) *)
IF rVoted_ChillRollTemp_degC <= rChillTemp_LL_Thresh THEN
    bChillTemp_LL := TRUE;
ELSIF rVoted_ChillRollTemp_degC >= (rChillTemp_LL_Thresh + rChillTemp_Deadband) THEN
    bChillTemp_LL := FALSE;
END_IF;


(* Tier 4: Melt Curtain Edge Neck-In Lateral Wander Alarms *)
(* High-High Trip (+65.0 mm) *)
IF rWebEdgeGuidePos_mm >= rNeckIn_HH_Thresh THEN
    bNeckIn_HH := TRUE;
ELSIF rWebEdgeGuidePos_mm <= (rNeckIn_HH_Thresh - rNeckIn_Deadband) THEN
    bNeckIn_HH := FALSE;
END_IF;

(* High Warning (+45.0 mm) *)
IF rWebEdgeGuidePos_mm >= rNeckIn_H_Thresh AND NOT bNeckIn_HH THEN
    bNeckIn_H := TRUE;
ELSIF rWebEdgeGuidePos_mm <= (rNeckIn_H_Thresh - rNeckIn_Deadband) THEN
    bNeckIn_H := FALSE;
END_IF;

(* Low Warning (-10.0 mm) *)
IF rWebEdgeGuidePos_mm <= rNeckIn_L_Thresh AND NOT bNeckIn_LL THEN
    bNeckIn_L := TRUE;
ELSIF rWebEdgeGuidePos_mm >= (rNeckIn_L_Thresh + rNeckIn_Deadband) THEN
    bNeckIn_L := FALSE;
END_IF;

(* Low-Low Trip (-20.0 mm) *)
IF rWebEdgeGuidePos_mm <= rNeckIn_LL_Thresh THEN
    bNeckIn_LL := TRUE;
ELSIF rWebEdgeGuidePos_mm >= (rNeckIn_LL_Thresh + rNeckIn_Deadband) THEN
    bNeckIn_LL := FALSE;
END_IF;


(* Tier 5: Chill Roll Pinning Air Knife Pressure Alarms *)
(* High-High Trip (125.0 mbar) *)
IF rAirKnife_Pressure_mbar >= rAirKnife_HH_Thresh THEN
    bAirKnife_HH := TRUE;
ELSIF rAirKnife_Pressure_mbar <= (rAirKnife_HH_Thresh - rAirKnife_Deadband) THEN
    bAirKnife_HH := FALSE;
END_IF;

(* High Warning (95.0 mbar) *)
IF rAirKnife_Pressure_mbar >= rAirKnife_H_Thresh AND NOT bAirKnife_HH THEN
    bAirKnife_H := TRUE;
ELSIF rAirKnife_Pressure_mbar <= (rAirKnife_H_Thresh - rAirKnife_Deadband) THEN
    bAirKnife_H := FALSE;
END_IF;

(* Low Warning (25.0 mbar) *)
IF rAirKnife_Pressure_mbar <= rAirKnife_L_Thresh AND NOT bAirKnife_LL THEN
    bAirKnife_L := TRUE;
ELSIF rAirKnife_Pressure_mbar >= (rAirKnife_L_Thresh + rAirKnife_Deadband) THEN
    bAirKnife_L := FALSE;
END_IF;

(* Low-Low Trip (12.0 mbar) *)
IF rAirKnife_Pressure_mbar <= rAirKnife_LL_Thresh THEN
    bAirKnife_LL := TRUE;
ELSIF rAirKnife_Pressure_mbar >= (rAirKnife_LL_Thresh + rAirKnife_Deadband) THEN
    bAirKnife_LL := FALSE;
END_IF;


(* Consolidated Thermal Bolt Burnout Alarm Check *)
bAnyBoltBurnoutAlarm := FALSE;
FOR i := 1 TO 64 DO
    IF abBoltHeaterBurnout[i] THEN
        bAnyBoltBurnoutAlarm := TRUE;
    END_IF;
END_FOR;
"""

def get_phase9():
    return """(* ==================================================================================================================== *)
(* PHASE 9: BIT-PACKED 32-BIT STATUS WORDS & ACTUATOR OUTPUT ASSIGNMENT                                                 *)
(* ==================================================================================================================== *)

(* Pack 32-Bit Operational Status Word (dwStatusWord) *)
dwStatusWord := 16#00000000;

IF bExecute THEN
    dwStatusWord := dwStatusWord OR 16#00000001; (* Bit 0: Master Execution Active *)
END_IF;
IF bAutoMode THEN
    dwStatusWord := dwStatusWord OR 16#00000002; (* Bit 1: PackML Auto Mode Request *)
END_IF;
IF bEmergencyStop THEN
    dwStatusWord := dwStatusWord OR 16#00000004; (* Bit 2: Safety Circuit Closed & Healthy *)
END_IF;
IF bPreheatDone THEN
    dwStatusWord := dwStatusWord OR 16#00000008; (* Bit 3: Die Body Preheating Equilibrium Reached *)
END_IF;
IF bExtrudersSynced THEN
    dwStatusWord := dwStatusWord OR 16#00000010; (* Bit 4: 5-Layer Extruders Synchronized *)
END_IF;
IF bThreadingComplete THEN
    dwStatusWord := dwStatusWord OR 16#00000020; (* Bit 5: Chill Roll Web Threading Done *)
END_IF;
IF bPinningEstablished THEN
    dwStatusWord := dwStatusWord OR 16#00000040; (* Bit 6: Vacuum Box Pinning Engaged *)
END_IF;
IF bAirKnifeActive THEN
    dwStatusWord := dwStatusWord OR 16#00000080; (* Bit 7: High-Velocity Pinning Air Knife Active *)
END_IF;
IF bBetaGauge_Online THEN
    dwStatusWord := dwStatusWord OR 16#00000100; (* Bit 8: Beta Scanning Gauge Online *)
END_IF;
IF bGaugeCalibrated THEN
    dwStatusWord := dwStatusWord OR 16#00000200; (* Bit 9: Radiometric Gauge Air Calibrated *)
END_IF;
IF bCD_HomingDone THEN
    dwStatusWord := dwStatusWord OR 16#00000400; (* Bit 10: CD 64-Zone Profile Homing Initialized *)
END_IF;
IF nState = 90 THEN
    dwStatusWord := dwStatusWord OR 16#00000800; (* Bit 11: 64-Zone CD Profile Closed-Loop Running *)
END_IF;
IF bProfileInTolerance THEN
    dwStatusWord := dwStatusWord OR 16#00001000; (* Bit 12: Film Caliper Within 2-Sigma Spec *)
END_IF;
IF bRollChangePermissive THEN
    dwStatusWord := dwStatusWord OR 16#00002000; (* Bit 13: Turret Roll Change Permissive Active *)
END_IF;
IF bEmergencyTripActive THEN
    dwStatusWord := dwStatusWord OR 16#80000000; (* Bit 31: Emergency Safe Trip Latched *)
END_IF;


(* Pack 32-Bit ISA-18.2 Process Alarms Register (dwAlarmWord1) *)
dwAlarmWord1 := 16#00000000;

IF bMeltPress_HH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Melt Pressure High-High Trip *)
END_IF;
IF bMeltPress_H THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Melt Pressure High Warning *)
END_IF;
IF bMeltPress_L THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Melt Pressure Low Warning *)
END_IF;
IF bMeltPress_LL THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Bit 3: Melt Pressure Low-Low Cavitation Trip *)
END_IF;

IF bThickDev_HH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* Bit 4: Film Caliper Error High-High Trip *)
END_IF;
IF bThickDev_H THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* Bit 5: Film Caliper Error High Warning *)
END_IF;
IF bThickDev_L THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* Bit 6: Film Caliper Error Low Warning *)
END_IF;
IF bThickDev_LL THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; (* Bit 7: Film Caliper Error Low-Low Trip *)
END_IF;

IF bChillTemp_HH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* Bit 8: Chill Roll Temp High-High Trip *)
END_IF;
IF bChillTemp_H THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; (* Bit 9: Chill Roll Temp High Warning *)
END_IF;
IF bChillTemp_L THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; (* Bit 10: Chill Roll Temp Low Warning *)
END_IF;
IF bChillTemp_LL THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; (* Bit 11: Chill Roll Temp Low-Low Trip *)
END_IF;

IF bNeckIn_HH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; (* Bit 12: Neck-In Lateral Wander High-High *)
END_IF;
IF bNeckIn_H THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; (* Bit 13: Neck-In Lateral Wander High *)
END_IF;
IF bNeckIn_L THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; (* Bit 14: Neck-In Lateral Wander Low *)
END_IF;
IF bNeckIn_LL THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; (* Bit 15: Neck-In Lateral Wander Low-Low *)
END_IF;

IF bAirKnife_HH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; (* Bit 16: Pinning Air Knife Pressure High-High *)
END_IF;
IF bAirKnife_H THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; (* Bit 17: Pinning Air Knife Pressure High *)
END_IF;
IF bAirKnife_L THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00040000; (* Bit 18: Pinning Air Knife Pressure Low *)
END_IF;
IF bAirKnife_LL THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00080000; (* Bit 19: Pinning Air Knife Pressure Low-Low *)
END_IF;

IF rDrawResonanceMetric > 1.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00100000; (* Bit 20: Melt Curtain Draw Resonance Detected *)
END_IF;


(* Pack 32-Bit Diagnostic & Hardware Sensor Discrepancy Register (dwAlarmWord2) *)
dwAlarmWord2 := 16#00000000;

IF bBetaDiscrepancyAB THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Beta Gauge Discrepancy Pair A-B *)
END_IF;
IF bBetaDiscrepancyBC THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Beta Gauge Discrepancy Pair B-C *)
END_IF;
IF bBetaDiscrepancyCA THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; (* Bit 2: Beta Gauge Discrepancy Pair C-A *)
END_IF;
IF nBetaDegradeMode = 0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; (* Bit 3: Beta Gauge TMR Triple Failure *)
END_IF;

IF bMeltDiscrepancyAB THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Bit 4: Melt Pressure Discrepancy Pair A-B *)
END_IF;
IF bMeltDiscrepancyBC THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Bit 5: Melt Pressure Discrepancy Pair B-C *)
END_IF;
IF bMeltDiscrepancyCA THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* Bit 6: Melt Pressure Discrepancy Pair C-A *)
END_IF;
IF nMeltDegradeMode = 0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; (* Bit 7: Melt Pressure TMR Triple Failure *)
END_IF;

IF bChillDiscrepancyAB THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; (* Bit 8: Chill Roll Pyrometer Discrepancy Pair A-B *)
END_IF;
IF bChillDiscrepancyBC THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; (* Bit 9: Chill Roll Pyrometer Discrepancy Pair B-C *)
END_IF;
IF bChillDiscrepancyCA THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; (* Bit 10: Chill Roll Pyrometer Discrepancy Pair C-A *)
END_IF;
IF nChillDegradeMode = 0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; (* Bit 11: Chill Pyrometer TMR Triple Failure *)
END_IF;

IF bAnyBoltBurnoutAlarm THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; (* Bit 12: Thermal Die Bolt Heater Burnout Detected *)
END_IF;


(* Final Actuator Command Output Safety Clamping *)
IF rChillRollSpeed_Cmd_mps < 0.0 THEN
    rChillRollSpeed_Cmd_mps := 0.0;
ELSIF rChillRollSpeed_Cmd_mps > 9.00 THEN
    rChillRollSpeed_Cmd_mps := 9.00;
END_IF;

IF rAirKnifeBlower_Cmd_Hz < 0.0 THEN
    rAirKnifeBlower_Cmd_Hz := 0.0;
ELSIF rAirKnifeBlower_Cmd_Hz > 60.0 THEN
    rAirKnifeBlower_Cmd_Hz := 60.0;
END_IF;

IF rVacuumBlower_Cmd_Hz < 0.0 THEN
    rVacuumBlower_Cmd_Hz := 0.0;
ELSIF rVacuumBlower_Cmd_Hz > 60.0 THEN
    rVacuumBlower_Cmd_Hz := 60.0;
END_IF;

IF rExtruderMasterRPM_Cmd < 0.0 THEN
    rExtruderMasterRPM_Cmd := 0.0;
ELSIF rExtruderMasterRPM_Cmd > 80.0 THEN
    rExtruderMasterRPM_Cmd := 80.0;
END_IF;

IF rWinderTension_Cmd_N < 0.0 THEN
    rWinderTension_Cmd_N := 0.0;
ELSIF rWinderTension_Cmd_N > 350.0 THEN
    rWinderTension_Cmd_N := 350.0;
END_IF;

IF rChillRollValve_Cmd_pct < 0.0 THEN
    rChillRollValve_Cmd_pct := 0.0;
ELSIF rChillRollValve_Cmd_pct > 100.0 THEN
    rChillRollValve_Cmd_pct := 100.0;
END_IF;

END_FUNCTION_BLOCK
"""

print("Phases 7 to 9 module generated successfully")
