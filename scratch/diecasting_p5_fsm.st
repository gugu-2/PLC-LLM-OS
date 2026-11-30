(* ==================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE & DIE THERMAL REGULATION     *)
(* ==================================================================================================== *)
(* Operational States:                                                                                  *)
(*   State 0:  STATE_STANDBY_IDLE            - Machine at rest, hydraulics primed, safety interlocks ok *)
(*   State 1:  STATE_DIE_CLEAN_SPRAY         - Robotic parting line lubrication & release agent spray   *)
(*   State 2:  STATE_INSERT_PLACEMENT        - Robot loading structural vacuum core inserts/bushings    *)
(*   State 3:  STATE_DIE_LOCK_CLAMP          - Moving platen high-tonnage toggle lockup to 25,000 [kN]  *)
(*   State 4:  STATE_LADLE_POUR              - Automated dosing ladle pouring 28.5 kg molten aluminum   *)
(*   State 5:  STATE_VACUUM_EVACUATE         - Acoustic cavity vacuum chill vent evacuation < 30 [mbar] *)
(*   State 6:  STATE_SLOW_SHOT_WAVE          - Plunger slow shot 0.20 [m/s] wave reflection suppression *)
(*   State 7:  STATE_FAST_SHOT_ACCEL         - Plunger fast shot dynamic 40g acceleration to 8.5 [m/s]  *)
(*   State 8:  STATE_CAVITY_FILL_KNEE        - Hydraulic fill knee detection & fast chill vent cutoff   *)
(*   State 9:  STATE_INTENSIFICATION_SQUEEZE - Accumulator squeeze multiplier to 1,200 [bar] in < 15 ms  *)
(*   State 10: STATE_SQUEEZE_PIN_DRIVE       - 8 Laser-profiled hydraulic squeeze pins eliminate shrink *)
(*   State 11: STATE_SOLIDIFICATION_DWELL    - Holding dwell under 1,200 bar, latent heat dissipation   *)
(*   State 12: STATE_CORE_PULL_RETRACT       - Hydraulic slide cores and squeeze pin retraction         *)
(*   State 13: STATE_DIE_OPEN_PLUNGER_ADV    - Platen opening & plunger biscuit follow-up advance push  *)
(*   State 14: STATE_EJECTOR_PART_EXTRACT    - Hydraulic ejector pin forward stroke & robot extraction  *)
(*   State 15: STATE_EMERGENCY_SAFE_ABORT    - Category 4 PL e safe platen stop & accumulator dump      *)
(* ==================================================================================================== *)

(* --- Active Cycle Runtime Stopwatch Accumulation --- *)
IF nFSM_State >= 1 AND nFSM_State <= 14 THEN
    rActCycleTimeSec := rActCycleTimeSec + rDeltaTimeSec;
    bStationActive := TRUE;
ELSE
    bStationActive := FALSE;
END_IF;

(* --- Hydraulic Injection Fill Knee Surge Detection Logic --- *)
IF (nFSM_State = 7) AND (rAct_VotedInjPres > 180.0) AND (rAct_VotedPlungerVel < (rSet_FastShotVelocity * 0.75)) THEN
    bPlungerKneeDetected := TRUE;
    rShotKneePositionRecorded := rAct_VotedPlungerPos;
    rShotKneeTimestampMs := rActCycleTimeSec * 1000.0;
ELSIF nFSM_State <= 4 THEN
    bPlungerKneeDetected := FALSE;
    rShotKneePositionRecorded := 0.0;
    rShotKneeTimestampMs := 0.0;
END_IF;

(* --- Master 16-Stage PackML Finite State Machine Execution --- *)
CASE nFSM_State OF
    0: (* STATE_STANDBY_IDLE *)
        bStationReady := bEnable AND bSafetyCircuitHealthy AND NOT bStationFaulted;
        bCmd_LadlePourPermissive := FALSE;
        bCmd_DieSprayRobotPermissive := FALSE;
        bCmd_PartExtractorPermissive := FALSE;
        bCmd_VacuumChillVentSolOpen := FALSE;
        bCmd_VacuumChillVentSolClose := TRUE;
        bCmd_MechanicalDropBarRetract := FALSE;
        rCmd_DieClampingServoValve := 0.0;
        rCmd_EjectorProportionalValve := 0.0;
        bCycleCompletePulse := FALSE;
        
        IF bStationReady AND (bCycleStart OR bAutoMode) THEN
            rActCycleTimeSec := 0.0;
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 1; (* Advance to Die Clean & Spray Lubrication *)
        ELSE
            nFSM_State := 0; (* Retain Standby Idle *)
        END_IF;
    1: (* STATE_DIE_CLEAN_SPRAY *)
        bStationReady := FALSE;
        bCmd_DieSprayRobotPermissive := TRUE;
        bCmd_LadlePourPermissive := FALSE;
        bCmd_PartExtractorPermissive := FALSE;
        tStateDwellTarget := T#3500MS; (* 3.5 Seconds Spray Lubrication Dwell *)
        tonStateDwellTimer(IN := TRUE, PT := tStateDwellTarget);
        
        IF tonStateDwellTimer.Q THEN
            bCmd_DieSprayRobotPermissive := FALSE;
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 2; (* Advance to Insert Placement *)
        ELSIF NOT bSafetyCircuitHealthy THEN
            nFSM_State := 15; (* Safety Incursion Abort *)
        ELSE
            nFSM_State := 1; (* Retain Spraying *)
        END_IF;
    2: (* STATE_INSERT_PLACEMENT *)
        bCmd_DieSprayRobotPermissive := FALSE;
        tStateDwellTarget := T#2000MS; (* 2.0 Seconds Vacuum Bushing Insert Placement *)
        tonStateDwellTimer(IN := TRUE, PT := tStateDwellTarget);
        
        IF tonStateDwellTimer.Q THEN
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 3; (* Advance to Die Lock Clamping *)
        ELSIF NOT bSafetyCircuitHealthy THEN
            nFSM_State := 15; (* Safety Incursion Abort *)
        ELSE
            nFSM_State := 2; (* Retain Insert Loading *)
        END_IF;
    3: (* STATE_DIE_LOCK_CLAMP *)
        bCmd_MechanicalDropBarRetract := TRUE; (* Retract safety drop bar to allow platen close *)
        rCmd_DieClampingServoValve := 95.0; (* Fast Closing Moving Platen *)
        tStateDwellTarget := T#4500MS; (* Clamping Timeout Threshold *)
        tonStateDwellTimer(IN := TRUE, PT := tStateDwellTarget);
        
        IF rAct_VotedClampingTonnage >= rSet_DieClampingTonnageTarget THEN
            rCmd_DieClampingServoValve := 25.0; (* Clamping Lock Holding Flow *)
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 4; (* Advance to Ladle Pouring *)
        ELSIF tonStateDwellTimer.Q THEN
            nFSM_State := 15; (* Clamp Tonnage Timeout Abort *)
        ELSE
            nFSM_State := 3; (* Retain Clamping Build *)
        END_IF;
    4: (* STATE_LADLE_POUR *)
        bCmd_LadlePourPermissive := TRUE;
        tStateDwellTarget := T#4200MS; (* Automated Dosing Ladle Pour Dwell *)
        tonStateDwellTimer(IN := TRUE, PT := tStateDwellTarget);
        
        IF (rLadleDosedMetalWeight >= 20.0) AND tonStateDwellTimer.Q THEN
            bCmd_LadlePourPermissive := FALSE;
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 5; (* Advance to Vacuum Evacuation *)
        ELSIF NOT bSafetyCircuitHealthy THEN
            nFSM_State := 15; (* Safety Trip *)
        ELSE
            nFSM_State := 4; (* Retain Pouring *)
        END_IF;
    5: (* STATE_VACUUM_EVACUATE *)
        bCmd_LadlePourPermissive := FALSE;
        bCmd_VacuumChillVentSolOpen := TRUE;
        bCmd_VacuumChillVentSolClose := FALSE;
        rCmd_CavityVacuumThrottleValve := 100.0; (* Full Throttle Cavity Evacuation *)
        tonVacuumPullTimer(IN := TRUE, PT := T#3000MS);
        
        IF (rAct_VotedCavityVacuum <= rSet_CavityVacuumTripThreshold) OR tonVacuumPullTimer.Q THEN
            tonVacuumPullTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 6; (* Advance to Slow Shot Wave Suppression *)
        ELSE
            nFSM_State := 5; (* Retain Evacuating *)
        END_IF;
    6: (* STATE_SLOW_SHOT_WAVE *)
        bCmd_AccumulatorFastChargeValve := TRUE; (* Prime nitrogen accumulator *)
        (* MPC Plunger Velocity Setpoint active = rSet_SlowShotVelocity (0.20 m/s) *)
        tonShotTimeoutTimer(IN := TRUE, PT := T#2500MS);
        
        IF rAct_VotedPlungerPos >= rSet_SlowShotStrokeLength THEN
            tonShotTimeoutTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 7; (* Advance to Fast Injection Shot *)
        ELSIF tonShotTimeoutTimer.Q THEN
            nFSM_State := 15; (* Shot Plunger Jam Abort *)
        ELSE
            nFSM_State := 6; (* Retain Slow Shot *)
        END_IF;
    7: (* STATE_FAST_SHOT_ACCEL *)
        (* High acceleration 40g to 8.5 m/s filling thin-walled structural casting *)
        tonShotTimeoutTimer(IN := TRUE, PT := T#500MS); (* Fast Shot Hard Watchdog 500 ms *)
        
        IF bPlungerKneeDetected OR (rAct_VotedPlungerPos >= rSet_FastShotStrokeLength) THEN
            tonShotTimeoutTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 8; (* Advance to Cavity Fill Knee Detect *)
        ELSIF tonShotTimeoutTimer.Q THEN
            nFSM_State := 8; (* Force Advance to Knee on Timeout *)
        ELSE
            nFSM_State := 7; (* Retain Fast Shot Injection *)
        END_IF;
    8: (* STATE_CAVITY_FILL_KNEE *)
        (* Instantaneous Chill Vent Cutoff to Prevent Molten Aluminum Infiltration into Vacuum Tank *)
        bCmd_VacuumChillVentSolOpen := FALSE;
        bCmd_VacuumChillVentSolClose := TRUE;
        rCmd_CavityVacuumThrottleValve := 0.0;
        rAct_CavityFillDurationMs := (rActCycleTimeSec * 1000.0) - rShotKneeTimestampMs;
        
        (* Ultra-fast deterministic handover to intensification < 1.0 ms *)
        nFSM_State := 9; (* Advance to Real-Time Intensification Squeeze *)
    9: (* STATE_INTENSIFICATION_SQUEEZE *)
        (* Hydraulic Squeeze Multiplier Valve Fires -> 1,200 [bar] in < 15 [ms] *)
        rCmd_IntensificationServoValve := 100.0;
        tonIntensificationTimer(IN := TRUE, PT := T#150MS);
        
        IF rAct_VotedInjPres >= 1050.0 THEN
            rAct_PeakIntensificationPres := rAct_VotedInjPres;
            rAct_IntensificationRiseTimeMs := (rActCycleTimeSec * 1000.0) - rShotKneeTimestampMs;
            tonIntensificationTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 10; (* Advance to Squeeze Pin Drive *)
        ELSIF tonIntensificationTimer.Q THEN
            rAct_PeakIntensificationPres := rAct_VotedInjPres;
            rAct_IntensificationRiseTimeMs := 150.0;
            tonIntensificationTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 10; (* Advance on Timeout *)
        ELSE
            nFSM_State := 9; (* Retain Intensification Pressure Build *)
        END_IF;
    10: (* STATE_SQUEEZE_PIN_DRIVE *)
        (* Advance 8 Hydraulic Squeeze Pins to Prevent Volumetric Solidification Shrinkage *)
        bCmd_SqueezePin_1_Advance := TRUE;
        bCmd_SqueezePin_1_Retract := FALSE;
        bCmd_SqueezePin_2_Advance := TRUE;
        bCmd_SqueezePin_2_Retract := FALSE;
        bCmd_SqueezePin_3_Advance := TRUE;
        bCmd_SqueezePin_3_Retract := FALSE;
        bCmd_SqueezePin_4_Advance := TRUE;
        bCmd_SqueezePin_4_Retract := FALSE;
        bCmd_SqueezePin_5_Advance := TRUE;
        bCmd_SqueezePin_5_Retract := FALSE;
        bCmd_SqueezePin_6_Advance := TRUE;
        bCmd_SqueezePin_6_Retract := FALSE;
        bCmd_SqueezePin_7_Advance := TRUE;
        bCmd_SqueezePin_7_Retract := FALSE;
        bCmd_SqueezePin_8_Advance := TRUE;
        bCmd_SqueezePin_8_Retract := FALSE;
        tStateDwellTarget := T#1200MS; (* Squeeze Pin Penetration Dwell *)
        tonStateDwellTimer(IN := TRUE, PT := tStateDwellTarget);
        
        IF tonStateDwellTimer.Q THEN
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 11; (* Advance to Solidification Dwell *)
        ELSE
            nFSM_State := 10; (* Retain Squeeze Pin Compacting *)
        END_IF;
    11: (* STATE_SOLIDIFICATION_DWELL *)
        (* High hydrostatic pressure dwell while thermal oil circuits extract latent heat *)
        tonPartCoolingTimer(IN := TRUE, PT := REAL_TO_TIME(rSet_SolidificationDwellTime * 1000.0));
        
        IF tonPartCoolingTimer.Q THEN
            tonPartCoolingTimer(IN := FALSE, PT := T#0MS);
            rCmd_IntensificationServoValve := 0.0;
            nFSM_State := 12; (* Advance to Core Pull Retract *)
        ELSE
            nFSM_State := 11; (* Retain Solidification Cooling *)
        END_IF;
    12: (* STATE_CORE_PULL_RETRACT *)
        (* Retract 8 Squeeze Pins and Slide Cores Prior to Die Opening *)
        bCmd_SqueezePin_1_Advance := FALSE;
        bCmd_SqueezePin_1_Retract := TRUE;
        bCmd_SqueezePin_2_Advance := FALSE;
        bCmd_SqueezePin_2_Retract := TRUE;
        bCmd_SqueezePin_3_Advance := FALSE;
        bCmd_SqueezePin_3_Retract := TRUE;
        bCmd_SqueezePin_4_Advance := FALSE;
        bCmd_SqueezePin_4_Retract := TRUE;
        bCmd_SqueezePin_5_Advance := FALSE;
        bCmd_SqueezePin_5_Retract := TRUE;
        bCmd_SqueezePin_6_Advance := FALSE;
        bCmd_SqueezePin_6_Retract := TRUE;
        bCmd_SqueezePin_7_Advance := FALSE;
        bCmd_SqueezePin_7_Retract := TRUE;
        bCmd_SqueezePin_8_Advance := FALSE;
        bCmd_SqueezePin_8_Retract := TRUE;
        tonCoreRetractTimer(IN := TRUE, PT := T#2500MS);
        
        IF tonCoreRetractTimer.Q THEN
            tonCoreRetractTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 13; (* Advance to Die Open & Plunger Follow-up *)
        ELSE
            nFSM_State := 12; (* Retain Core Retraction *)
        END_IF;
    13: (* STATE_DIE_OPEN_PLUNGER_ADV *)
        rCmd_DieClampingServoValve := -85.0; (* Proportional Platen Open Command *)
        rCmd_InjectionServoCartridgeSpool := 15.0; (* Biscuit Push Follow-Up *)
        tStateDwellTarget := T#4500MS; (* Die Opening Duration *)
        tonStateDwellTimer(IN := TRUE, PT := tStateDwellTarget);
        
        IF tonStateDwellTimer.Q THEN
            rCmd_DieClampingServoValve := 0.0;
            rCmd_InjectionServoCartridgeSpool := 0.0;
            tonStateDwellTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 14; (* Advance to Ejector Part Extraction *)
        ELSE
            nFSM_State := 13; (* Retain Platen Opening *)
        END_IF;
    14: (* STATE_EJECTOR_PART_EXTRACT *)
        rCmd_EjectorProportionalValve := 75.0; (* Advance Hydraulic Ejector Pins *)
        bCmd_PartExtractorPermissive := TRUE; (* Extractor Robot Handshake Grip Permissive *)
        tonPartExtractionTimer(IN := TRUE, PT := T#5000MS);
        
        IF tonPartExtractionTimer.Q THEN
            rCmd_EjectorProportionalValve := 0.0;
            bCmd_PartExtractorPermissive := FALSE;
            nCastingCycleCounter := nCastingCycleCounter + 1;
            bCycleCompletePulse := TRUE;
            tonPartExtractionTimer(IN := FALSE, PT := T#0MS);
            nFSM_State := 0; (* Cycle Complete -> Return to Standby Idle *)
        ELSE
            nFSM_State := 14; (* Retain Demolding Handshake *)
        END_IF;
    15: (* STATE_EMERGENCY_SAFE_ABORT *)
        rCmd_InjectionServoCartridgeSpool := 0.0;
        rCmd_IntensificationServoValve := 0.0;
        rCmd_DieClampingServoValve := 0.0;
        rCmd_EjectorProportionalValve := 0.0;
        bCmd_VacuumChillVentSolOpen := FALSE;
        bCmd_VacuumChillVentSolClose := TRUE;
        bCmd_AccumulatorFastChargeValve := FALSE;
        bCmd_AccumulatorSafetyDumpValve := TRUE; (* Discharging Nitrogen Pressure *)
        bCmd_MechanicalDropBarRetract := FALSE; (* Drop Bar Engages Mechanically *)
        bStationFaulted := TRUE;
        
        IF bReset AND bSafetyCircuitHealthy THEN
            bStationFaulted := FALSE;
            bCmd_AccumulatorSafetyDumpValve := FALSE;
            nFSM_State := 0; (* Reset Fault -> Return to Standby Idle *)
        ELSE
            nFSM_State := 15; (* Latch Emergency Abort *)
        END_IF;
END_CASE;

(* Update Active PackML State Indicator *)
nActivePackMLState := nFSM_State;

(* ==================================================================================================== *)
(* MULTI-ZONE MOLD DIE THERMAL OIL REGULATION (50 INDEPENDENT CLOSED-LOOP PID CIRCUITS)                 *)
(* Zones 1 to 25: Cover Die Cavity Half | Zones 26 to 50: Ejector Die Cavity Half                      *)
(* PID Law: Proportional Gain Kp=4.5, Integral Ti=0.12 s^-1 with Anti-Windup, Derivative Td=15.0 s    *)
(* Actuation: Solid-State Relay Heating SSR / Secondary Heat Exchanger Cooling Solenoid (100 ms PWM)   *)
(* ==================================================================================================== *)

(* --- Thermal Oil Circuit Zone 01 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_1_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_1_Integral := rPID_1_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_1_Integral > 35.0 THEN rPID_1_Integral := 35.0; ELSIF rPID_1_Integral < -35.0 THEN rPID_1_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_1_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_1_PrevError := rTempFloat1;
rPID_1_DutyCycle := rTempFloat2 + rPID_1_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_1_DutyCycle > 100.0 THEN rPID_1_DutyCycle := 100.0; ELSIF rPID_1_DutyCycle < -100.0 THEN rPID_1_DutyCycle := -100.0; END_IF;
rPID_1_PwmCounter := rPID_1_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_1_PwmCounter >= 100.0 THEN rPID_1_PwmCounter := 0.0; END_IF;
IF rPID_1_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_1_HeatSSR := (rPID_1_PwmCounter < (rPID_1_DutyCycle * 1.0));
    bCmd_ThermalZone_1_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_1_HeatSSR := FALSE;
    bCmd_ThermalZone_1_CoolSol := (rPID_1_PwmCounter < (ABS(rPID_1_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 02 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_2_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_2_Integral := rPID_2_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_2_Integral > 35.0 THEN rPID_2_Integral := 35.0; ELSIF rPID_2_Integral < -35.0 THEN rPID_2_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_2_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_2_PrevError := rTempFloat1;
rPID_2_DutyCycle := rTempFloat2 + rPID_2_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_2_DutyCycle > 100.0 THEN rPID_2_DutyCycle := 100.0; ELSIF rPID_2_DutyCycle < -100.0 THEN rPID_2_DutyCycle := -100.0; END_IF;
rPID_2_PwmCounter := rPID_2_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_2_PwmCounter >= 100.0 THEN rPID_2_PwmCounter := 0.0; END_IF;
IF rPID_2_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_2_HeatSSR := (rPID_2_PwmCounter < (rPID_2_DutyCycle * 1.0));
    bCmd_ThermalZone_2_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_2_HeatSSR := FALSE;
    bCmd_ThermalZone_2_CoolSol := (rPID_2_PwmCounter < (ABS(rPID_2_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 03 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_3_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_3_Integral := rPID_3_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_3_Integral > 35.0 THEN rPID_3_Integral := 35.0; ELSIF rPID_3_Integral < -35.0 THEN rPID_3_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_3_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_3_PrevError := rTempFloat1;
rPID_3_DutyCycle := rTempFloat2 + rPID_3_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_3_DutyCycle > 100.0 THEN rPID_3_DutyCycle := 100.0; ELSIF rPID_3_DutyCycle < -100.0 THEN rPID_3_DutyCycle := -100.0; END_IF;
rPID_3_PwmCounter := rPID_3_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_3_PwmCounter >= 100.0 THEN rPID_3_PwmCounter := 0.0; END_IF;
IF rPID_3_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_3_HeatSSR := (rPID_3_PwmCounter < (rPID_3_DutyCycle * 1.0));
    bCmd_ThermalZone_3_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_3_HeatSSR := FALSE;
    bCmd_ThermalZone_3_CoolSol := (rPID_3_PwmCounter < (ABS(rPID_3_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 04 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_4_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_4_Integral := rPID_4_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_4_Integral > 35.0 THEN rPID_4_Integral := 35.0; ELSIF rPID_4_Integral < -35.0 THEN rPID_4_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_4_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_4_PrevError := rTempFloat1;
rPID_4_DutyCycle := rTempFloat2 + rPID_4_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_4_DutyCycle > 100.0 THEN rPID_4_DutyCycle := 100.0; ELSIF rPID_4_DutyCycle < -100.0 THEN rPID_4_DutyCycle := -100.0; END_IF;
rPID_4_PwmCounter := rPID_4_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_4_PwmCounter >= 100.0 THEN rPID_4_PwmCounter := 0.0; END_IF;
IF rPID_4_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_4_HeatSSR := (rPID_4_PwmCounter < (rPID_4_DutyCycle * 1.0));
    bCmd_ThermalZone_4_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_4_HeatSSR := FALSE;
    bCmd_ThermalZone_4_CoolSol := (rPID_4_PwmCounter < (ABS(rPID_4_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 05 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_5_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_5_Integral := rPID_5_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_5_Integral > 35.0 THEN rPID_5_Integral := 35.0; ELSIF rPID_5_Integral < -35.0 THEN rPID_5_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_5_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_5_PrevError := rTempFloat1;
rPID_5_DutyCycle := rTempFloat2 + rPID_5_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_5_DutyCycle > 100.0 THEN rPID_5_DutyCycle := 100.0; ELSIF rPID_5_DutyCycle < -100.0 THEN rPID_5_DutyCycle := -100.0; END_IF;
rPID_5_PwmCounter := rPID_5_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_5_PwmCounter >= 100.0 THEN rPID_5_PwmCounter := 0.0; END_IF;
IF rPID_5_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_5_HeatSSR := (rPID_5_PwmCounter < (rPID_5_DutyCycle * 1.0));
    bCmd_ThermalZone_5_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_5_HeatSSR := FALSE;
    bCmd_ThermalZone_5_CoolSol := (rPID_5_PwmCounter < (ABS(rPID_5_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 06 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_6_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_6_Integral := rPID_6_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_6_Integral > 35.0 THEN rPID_6_Integral := 35.0; ELSIF rPID_6_Integral < -35.0 THEN rPID_6_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_6_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_6_PrevError := rTempFloat1;
rPID_6_DutyCycle := rTempFloat2 + rPID_6_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_6_DutyCycle > 100.0 THEN rPID_6_DutyCycle := 100.0; ELSIF rPID_6_DutyCycle < -100.0 THEN rPID_6_DutyCycle := -100.0; END_IF;
rPID_6_PwmCounter := rPID_6_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_6_PwmCounter >= 100.0 THEN rPID_6_PwmCounter := 0.0; END_IF;
IF rPID_6_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_6_HeatSSR := (rPID_6_PwmCounter < (rPID_6_DutyCycle * 1.0));
    bCmd_ThermalZone_6_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_6_HeatSSR := FALSE;
    bCmd_ThermalZone_6_CoolSol := (rPID_6_PwmCounter < (ABS(rPID_6_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 07 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_7_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_7_Integral := rPID_7_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_7_Integral > 35.0 THEN rPID_7_Integral := 35.0; ELSIF rPID_7_Integral < -35.0 THEN rPID_7_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_7_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_7_PrevError := rTempFloat1;
rPID_7_DutyCycle := rTempFloat2 + rPID_7_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_7_DutyCycle > 100.0 THEN rPID_7_DutyCycle := 100.0; ELSIF rPID_7_DutyCycle < -100.0 THEN rPID_7_DutyCycle := -100.0; END_IF;
rPID_7_PwmCounter := rPID_7_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_7_PwmCounter >= 100.0 THEN rPID_7_PwmCounter := 0.0; END_IF;
IF rPID_7_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_7_HeatSSR := (rPID_7_PwmCounter < (rPID_7_DutyCycle * 1.0));
    bCmd_ThermalZone_7_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_7_HeatSSR := FALSE;
    bCmd_ThermalZone_7_CoolSol := (rPID_7_PwmCounter < (ABS(rPID_7_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 08 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_8_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_8_Integral := rPID_8_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_8_Integral > 35.0 THEN rPID_8_Integral := 35.0; ELSIF rPID_8_Integral < -35.0 THEN rPID_8_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_8_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_8_PrevError := rTempFloat1;
rPID_8_DutyCycle := rTempFloat2 + rPID_8_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_8_DutyCycle > 100.0 THEN rPID_8_DutyCycle := 100.0; ELSIF rPID_8_DutyCycle < -100.0 THEN rPID_8_DutyCycle := -100.0; END_IF;
rPID_8_PwmCounter := rPID_8_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_8_PwmCounter >= 100.0 THEN rPID_8_PwmCounter := 0.0; END_IF;
IF rPID_8_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_8_HeatSSR := (rPID_8_PwmCounter < (rPID_8_DutyCycle * 1.0));
    bCmd_ThermalZone_8_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_8_HeatSSR := FALSE;
    bCmd_ThermalZone_8_CoolSol := (rPID_8_PwmCounter < (ABS(rPID_8_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 09 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_9_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_9_Integral := rPID_9_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_9_Integral > 35.0 THEN rPID_9_Integral := 35.0; ELSIF rPID_9_Integral < -35.0 THEN rPID_9_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_9_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_9_PrevError := rTempFloat1;
rPID_9_DutyCycle := rTempFloat2 + rPID_9_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_9_DutyCycle > 100.0 THEN rPID_9_DutyCycle := 100.0; ELSIF rPID_9_DutyCycle < -100.0 THEN rPID_9_DutyCycle := -100.0; END_IF;
rPID_9_PwmCounter := rPID_9_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_9_PwmCounter >= 100.0 THEN rPID_9_PwmCounter := 0.0; END_IF;
IF rPID_9_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_9_HeatSSR := (rPID_9_PwmCounter < (rPID_9_DutyCycle * 1.0));
    bCmd_ThermalZone_9_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_9_HeatSSR := FALSE;
    bCmd_ThermalZone_9_CoolSol := (rPID_9_PwmCounter < (ABS(rPID_9_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 10 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_10_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_10_Integral := rPID_10_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_10_Integral > 35.0 THEN rPID_10_Integral := 35.0; ELSIF rPID_10_Integral < -35.0 THEN rPID_10_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_10_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_10_PrevError := rTempFloat1;
rPID_10_DutyCycle := rTempFloat2 + rPID_10_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_10_DutyCycle > 100.0 THEN rPID_10_DutyCycle := 100.0; ELSIF rPID_10_DutyCycle < -100.0 THEN rPID_10_DutyCycle := -100.0; END_IF;
rPID_10_PwmCounter := rPID_10_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_10_PwmCounter >= 100.0 THEN rPID_10_PwmCounter := 0.0; END_IF;
IF rPID_10_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_10_HeatSSR := (rPID_10_PwmCounter < (rPID_10_DutyCycle * 1.0));
    bCmd_ThermalZone_10_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_10_HeatSSR := FALSE;
    bCmd_ThermalZone_10_CoolSol := (rPID_10_PwmCounter < (ABS(rPID_10_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 11 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_11_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_11_Integral := rPID_11_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_11_Integral > 35.0 THEN rPID_11_Integral := 35.0; ELSIF rPID_11_Integral < -35.0 THEN rPID_11_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_11_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_11_PrevError := rTempFloat1;
rPID_11_DutyCycle := rTempFloat2 + rPID_11_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_11_DutyCycle > 100.0 THEN rPID_11_DutyCycle := 100.0; ELSIF rPID_11_DutyCycle < -100.0 THEN rPID_11_DutyCycle := -100.0; END_IF;
rPID_11_PwmCounter := rPID_11_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_11_PwmCounter >= 100.0 THEN rPID_11_PwmCounter := 0.0; END_IF;
IF rPID_11_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_11_HeatSSR := (rPID_11_PwmCounter < (rPID_11_DutyCycle * 1.0));
    bCmd_ThermalZone_11_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_11_HeatSSR := FALSE;
    bCmd_ThermalZone_11_CoolSol := (rPID_11_PwmCounter < (ABS(rPID_11_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 12 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_12_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_12_Integral := rPID_12_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_12_Integral > 35.0 THEN rPID_12_Integral := 35.0; ELSIF rPID_12_Integral < -35.0 THEN rPID_12_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_12_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_12_PrevError := rTempFloat1;
rPID_12_DutyCycle := rTempFloat2 + rPID_12_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_12_DutyCycle > 100.0 THEN rPID_12_DutyCycle := 100.0; ELSIF rPID_12_DutyCycle < -100.0 THEN rPID_12_DutyCycle := -100.0; END_IF;
rPID_12_PwmCounter := rPID_12_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_12_PwmCounter >= 100.0 THEN rPID_12_PwmCounter := 0.0; END_IF;
IF rPID_12_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_12_HeatSSR := (rPID_12_PwmCounter < (rPID_12_DutyCycle * 1.0));
    bCmd_ThermalZone_12_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_12_HeatSSR := FALSE;
    bCmd_ThermalZone_12_CoolSol := (rPID_12_PwmCounter < (ABS(rPID_12_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 13 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_13_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_13_Integral := rPID_13_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_13_Integral > 35.0 THEN rPID_13_Integral := 35.0; ELSIF rPID_13_Integral < -35.0 THEN rPID_13_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_13_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_13_PrevError := rTempFloat1;
rPID_13_DutyCycle := rTempFloat2 + rPID_13_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_13_DutyCycle > 100.0 THEN rPID_13_DutyCycle := 100.0; ELSIF rPID_13_DutyCycle < -100.0 THEN rPID_13_DutyCycle := -100.0; END_IF;
rPID_13_PwmCounter := rPID_13_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_13_PwmCounter >= 100.0 THEN rPID_13_PwmCounter := 0.0; END_IF;
IF rPID_13_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_13_HeatSSR := (rPID_13_PwmCounter < (rPID_13_DutyCycle * 1.0));
    bCmd_ThermalZone_13_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_13_HeatSSR := FALSE;
    bCmd_ThermalZone_13_CoolSol := (rPID_13_PwmCounter < (ABS(rPID_13_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 14 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_14_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_14_Integral := rPID_14_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_14_Integral > 35.0 THEN rPID_14_Integral := 35.0; ELSIF rPID_14_Integral < -35.0 THEN rPID_14_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_14_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_14_PrevError := rTempFloat1;
rPID_14_DutyCycle := rTempFloat2 + rPID_14_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_14_DutyCycle > 100.0 THEN rPID_14_DutyCycle := 100.0; ELSIF rPID_14_DutyCycle < -100.0 THEN rPID_14_DutyCycle := -100.0; END_IF;
rPID_14_PwmCounter := rPID_14_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_14_PwmCounter >= 100.0 THEN rPID_14_PwmCounter := 0.0; END_IF;
IF rPID_14_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_14_HeatSSR := (rPID_14_PwmCounter < (rPID_14_DutyCycle * 1.0));
    bCmd_ThermalZone_14_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_14_HeatSSR := FALSE;
    bCmd_ThermalZone_14_CoolSol := (rPID_14_PwmCounter < (ABS(rPID_14_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 15 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_15_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_15_Integral := rPID_15_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_15_Integral > 35.0 THEN rPID_15_Integral := 35.0; ELSIF rPID_15_Integral < -35.0 THEN rPID_15_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_15_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_15_PrevError := rTempFloat1;
rPID_15_DutyCycle := rTempFloat2 + rPID_15_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_15_DutyCycle > 100.0 THEN rPID_15_DutyCycle := 100.0; ELSIF rPID_15_DutyCycle < -100.0 THEN rPID_15_DutyCycle := -100.0; END_IF;
rPID_15_PwmCounter := rPID_15_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_15_PwmCounter >= 100.0 THEN rPID_15_PwmCounter := 0.0; END_IF;
IF rPID_15_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_15_HeatSSR := (rPID_15_PwmCounter < (rPID_15_DutyCycle * 1.0));
    bCmd_ThermalZone_15_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_15_HeatSSR := FALSE;
    bCmd_ThermalZone_15_CoolSol := (rPID_15_PwmCounter < (ABS(rPID_15_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 16 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_16_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_16_Integral := rPID_16_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_16_Integral > 35.0 THEN rPID_16_Integral := 35.0; ELSIF rPID_16_Integral < -35.0 THEN rPID_16_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_16_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_16_PrevError := rTempFloat1;
rPID_16_DutyCycle := rTempFloat2 + rPID_16_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_16_DutyCycle > 100.0 THEN rPID_16_DutyCycle := 100.0; ELSIF rPID_16_DutyCycle < -100.0 THEN rPID_16_DutyCycle := -100.0; END_IF;
rPID_16_PwmCounter := rPID_16_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_16_PwmCounter >= 100.0 THEN rPID_16_PwmCounter := 0.0; END_IF;
IF rPID_16_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_16_HeatSSR := (rPID_16_PwmCounter < (rPID_16_DutyCycle * 1.0));
    bCmd_ThermalZone_16_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_16_HeatSSR := FALSE;
    bCmd_ThermalZone_16_CoolSol := (rPID_16_PwmCounter < (ABS(rPID_16_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 17 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_17_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_17_Integral := rPID_17_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_17_Integral > 35.0 THEN rPID_17_Integral := 35.0; ELSIF rPID_17_Integral < -35.0 THEN rPID_17_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_17_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_17_PrevError := rTempFloat1;
rPID_17_DutyCycle := rTempFloat2 + rPID_17_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_17_DutyCycle > 100.0 THEN rPID_17_DutyCycle := 100.0; ELSIF rPID_17_DutyCycle < -100.0 THEN rPID_17_DutyCycle := -100.0; END_IF;
rPID_17_PwmCounter := rPID_17_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_17_PwmCounter >= 100.0 THEN rPID_17_PwmCounter := 0.0; END_IF;
IF rPID_17_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_17_HeatSSR := (rPID_17_PwmCounter < (rPID_17_DutyCycle * 1.0));
    bCmd_ThermalZone_17_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_17_HeatSSR := FALSE;
    bCmd_ThermalZone_17_CoolSol := (rPID_17_PwmCounter < (ABS(rPID_17_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 18 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_18_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_18_Integral := rPID_18_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_18_Integral > 35.0 THEN rPID_18_Integral := 35.0; ELSIF rPID_18_Integral < -35.0 THEN rPID_18_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_18_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_18_PrevError := rTempFloat1;
rPID_18_DutyCycle := rTempFloat2 + rPID_18_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_18_DutyCycle > 100.0 THEN rPID_18_DutyCycle := 100.0; ELSIF rPID_18_DutyCycle < -100.0 THEN rPID_18_DutyCycle := -100.0; END_IF;
rPID_18_PwmCounter := rPID_18_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_18_PwmCounter >= 100.0 THEN rPID_18_PwmCounter := 0.0; END_IF;
IF rPID_18_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_18_HeatSSR := (rPID_18_PwmCounter < (rPID_18_DutyCycle * 1.0));
    bCmd_ThermalZone_18_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_18_HeatSSR := FALSE;
    bCmd_ThermalZone_18_CoolSol := (rPID_18_PwmCounter < (ABS(rPID_18_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 19 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_19_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_19_Integral := rPID_19_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_19_Integral > 35.0 THEN rPID_19_Integral := 35.0; ELSIF rPID_19_Integral < -35.0 THEN rPID_19_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_19_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_19_PrevError := rTempFloat1;
rPID_19_DutyCycle := rTempFloat2 + rPID_19_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_19_DutyCycle > 100.0 THEN rPID_19_DutyCycle := 100.0; ELSIF rPID_19_DutyCycle < -100.0 THEN rPID_19_DutyCycle := -100.0; END_IF;
rPID_19_PwmCounter := rPID_19_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_19_PwmCounter >= 100.0 THEN rPID_19_PwmCounter := 0.0; END_IF;
IF rPID_19_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_19_HeatSSR := (rPID_19_PwmCounter < (rPID_19_DutyCycle * 1.0));
    bCmd_ThermalZone_19_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_19_HeatSSR := FALSE;
    bCmd_ThermalZone_19_CoolSol := (rPID_19_PwmCounter < (ABS(rPID_19_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 20 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_20_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_20_Integral := rPID_20_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_20_Integral > 35.0 THEN rPID_20_Integral := 35.0; ELSIF rPID_20_Integral < -35.0 THEN rPID_20_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_20_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_20_PrevError := rTempFloat1;
rPID_20_DutyCycle := rTempFloat2 + rPID_20_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_20_DutyCycle > 100.0 THEN rPID_20_DutyCycle := 100.0; ELSIF rPID_20_DutyCycle < -100.0 THEN rPID_20_DutyCycle := -100.0; END_IF;
rPID_20_PwmCounter := rPID_20_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_20_PwmCounter >= 100.0 THEN rPID_20_PwmCounter := 0.0; END_IF;
IF rPID_20_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_20_HeatSSR := (rPID_20_PwmCounter < (rPID_20_DutyCycle * 1.0));
    bCmd_ThermalZone_20_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_20_HeatSSR := FALSE;
    bCmd_ThermalZone_20_CoolSol := (rPID_20_PwmCounter < (ABS(rPID_20_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 21 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_21_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_21_Integral := rPID_21_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_21_Integral > 35.0 THEN rPID_21_Integral := 35.0; ELSIF rPID_21_Integral < -35.0 THEN rPID_21_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_21_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_21_PrevError := rTempFloat1;
rPID_21_DutyCycle := rTempFloat2 + rPID_21_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_21_DutyCycle > 100.0 THEN rPID_21_DutyCycle := 100.0; ELSIF rPID_21_DutyCycle < -100.0 THEN rPID_21_DutyCycle := -100.0; END_IF;
rPID_21_PwmCounter := rPID_21_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_21_PwmCounter >= 100.0 THEN rPID_21_PwmCounter := 0.0; END_IF;
IF rPID_21_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_21_HeatSSR := (rPID_21_PwmCounter < (rPID_21_DutyCycle * 1.0));
    bCmd_ThermalZone_21_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_21_HeatSSR := FALSE;
    bCmd_ThermalZone_21_CoolSol := (rPID_21_PwmCounter < (ABS(rPID_21_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 22 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_22_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_22_Integral := rPID_22_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_22_Integral > 35.0 THEN rPID_22_Integral := 35.0; ELSIF rPID_22_Integral < -35.0 THEN rPID_22_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_22_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_22_PrevError := rTempFloat1;
rPID_22_DutyCycle := rTempFloat2 + rPID_22_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_22_DutyCycle > 100.0 THEN rPID_22_DutyCycle := 100.0; ELSIF rPID_22_DutyCycle < -100.0 THEN rPID_22_DutyCycle := -100.0; END_IF;
rPID_22_PwmCounter := rPID_22_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_22_PwmCounter >= 100.0 THEN rPID_22_PwmCounter := 0.0; END_IF;
IF rPID_22_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_22_HeatSSR := (rPID_22_PwmCounter < (rPID_22_DutyCycle * 1.0));
    bCmd_ThermalZone_22_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_22_HeatSSR := FALSE;
    bCmd_ThermalZone_22_CoolSol := (rPID_22_PwmCounter < (ABS(rPID_22_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 23 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_23_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_23_Integral := rPID_23_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_23_Integral > 35.0 THEN rPID_23_Integral := 35.0; ELSIF rPID_23_Integral < -35.0 THEN rPID_23_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_23_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_23_PrevError := rTempFloat1;
rPID_23_DutyCycle := rTempFloat2 + rPID_23_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_23_DutyCycle > 100.0 THEN rPID_23_DutyCycle := 100.0; ELSIF rPID_23_DutyCycle < -100.0 THEN rPID_23_DutyCycle := -100.0; END_IF;
rPID_23_PwmCounter := rPID_23_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_23_PwmCounter >= 100.0 THEN rPID_23_PwmCounter := 0.0; END_IF;
IF rPID_23_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_23_HeatSSR := (rPID_23_PwmCounter < (rPID_23_DutyCycle * 1.0));
    bCmd_ThermalZone_23_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_23_HeatSSR := FALSE;
    bCmd_ThermalZone_23_CoolSol := (rPID_23_PwmCounter < (ABS(rPID_23_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 24 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_24_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_24_Integral := rPID_24_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_24_Integral > 35.0 THEN rPID_24_Integral := 35.0; ELSIF rPID_24_Integral < -35.0 THEN rPID_24_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_24_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_24_PrevError := rTempFloat1;
rPID_24_DutyCycle := rTempFloat2 + rPID_24_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_24_DutyCycle > 100.0 THEN rPID_24_DutyCycle := 100.0; ELSIF rPID_24_DutyCycle < -100.0 THEN rPID_24_DutyCycle := -100.0; END_IF;
rPID_24_PwmCounter := rPID_24_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_24_PwmCounter >= 100.0 THEN rPID_24_PwmCounter := 0.0; END_IF;
IF rPID_24_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_24_HeatSSR := (rPID_24_PwmCounter < (rPID_24_DutyCycle * 1.0));
    bCmd_ThermalZone_24_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_24_HeatSSR := FALSE;
    bCmd_ThermalZone_24_CoolSol := (rPID_24_PwmCounter < (ABS(rPID_24_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 25 (Cover Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_25_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_25_Integral := rPID_25_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_25_Integral > 35.0 THEN rPID_25_Integral := 35.0; ELSIF rPID_25_Integral < -35.0 THEN rPID_25_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_25_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_25_PrevError := rTempFloat1;
rPID_25_DutyCycle := rTempFloat2 + rPID_25_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_25_DutyCycle > 100.0 THEN rPID_25_DutyCycle := 100.0; ELSIF rPID_25_DutyCycle < -100.0 THEN rPID_25_DutyCycle := -100.0; END_IF;
rPID_25_PwmCounter := rPID_25_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_25_PwmCounter >= 100.0 THEN rPID_25_PwmCounter := 0.0; END_IF;
IF rPID_25_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_25_HeatSSR := (rPID_25_PwmCounter < (rPID_25_DutyCycle * 1.0));
    bCmd_ThermalZone_25_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_25_HeatSSR := FALSE;
    bCmd_ThermalZone_25_CoolSol := (rPID_25_PwmCounter < (ABS(rPID_25_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 26 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_26_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_26_Integral := rPID_26_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_26_Integral > 35.0 THEN rPID_26_Integral := 35.0; ELSIF rPID_26_Integral < -35.0 THEN rPID_26_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_26_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_26_PrevError := rTempFloat1;
rPID_26_DutyCycle := rTempFloat2 + rPID_26_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_26_DutyCycle > 100.0 THEN rPID_26_DutyCycle := 100.0; ELSIF rPID_26_DutyCycle < -100.0 THEN rPID_26_DutyCycle := -100.0; END_IF;
rPID_26_PwmCounter := rPID_26_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_26_PwmCounter >= 100.0 THEN rPID_26_PwmCounter := 0.0; END_IF;
IF rPID_26_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_26_HeatSSR := (rPID_26_PwmCounter < (rPID_26_DutyCycle * 1.0));
    bCmd_ThermalZone_26_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_26_HeatSSR := FALSE;
    bCmd_ThermalZone_26_CoolSol := (rPID_26_PwmCounter < (ABS(rPID_26_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 27 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_27_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_27_Integral := rPID_27_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_27_Integral > 35.0 THEN rPID_27_Integral := 35.0; ELSIF rPID_27_Integral < -35.0 THEN rPID_27_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_27_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_27_PrevError := rTempFloat1;
rPID_27_DutyCycle := rTempFloat2 + rPID_27_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_27_DutyCycle > 100.0 THEN rPID_27_DutyCycle := 100.0; ELSIF rPID_27_DutyCycle < -100.0 THEN rPID_27_DutyCycle := -100.0; END_IF;
rPID_27_PwmCounter := rPID_27_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_27_PwmCounter >= 100.0 THEN rPID_27_PwmCounter := 0.0; END_IF;
IF rPID_27_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_27_HeatSSR := (rPID_27_PwmCounter < (rPID_27_DutyCycle * 1.0));
    bCmd_ThermalZone_27_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_27_HeatSSR := FALSE;
    bCmd_ThermalZone_27_CoolSol := (rPID_27_PwmCounter < (ABS(rPID_27_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 28 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_28_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_28_Integral := rPID_28_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_28_Integral > 35.0 THEN rPID_28_Integral := 35.0; ELSIF rPID_28_Integral < -35.0 THEN rPID_28_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_28_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_28_PrevError := rTempFloat1;
rPID_28_DutyCycle := rTempFloat2 + rPID_28_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_28_DutyCycle > 100.0 THEN rPID_28_DutyCycle := 100.0; ELSIF rPID_28_DutyCycle < -100.0 THEN rPID_28_DutyCycle := -100.0; END_IF;
rPID_28_PwmCounter := rPID_28_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_28_PwmCounter >= 100.0 THEN rPID_28_PwmCounter := 0.0; END_IF;
IF rPID_28_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_28_HeatSSR := (rPID_28_PwmCounter < (rPID_28_DutyCycle * 1.0));
    bCmd_ThermalZone_28_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_28_HeatSSR := FALSE;
    bCmd_ThermalZone_28_CoolSol := (rPID_28_PwmCounter < (ABS(rPID_28_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 29 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_29_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_29_Integral := rPID_29_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_29_Integral > 35.0 THEN rPID_29_Integral := 35.0; ELSIF rPID_29_Integral < -35.0 THEN rPID_29_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_29_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_29_PrevError := rTempFloat1;
rPID_29_DutyCycle := rTempFloat2 + rPID_29_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_29_DutyCycle > 100.0 THEN rPID_29_DutyCycle := 100.0; ELSIF rPID_29_DutyCycle < -100.0 THEN rPID_29_DutyCycle := -100.0; END_IF;
rPID_29_PwmCounter := rPID_29_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_29_PwmCounter >= 100.0 THEN rPID_29_PwmCounter := 0.0; END_IF;
IF rPID_29_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_29_HeatSSR := (rPID_29_PwmCounter < (rPID_29_DutyCycle * 1.0));
    bCmd_ThermalZone_29_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_29_HeatSSR := FALSE;
    bCmd_ThermalZone_29_CoolSol := (rPID_29_PwmCounter < (ABS(rPID_29_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 30 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_30_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_30_Integral := rPID_30_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_30_Integral > 35.0 THEN rPID_30_Integral := 35.0; ELSIF rPID_30_Integral < -35.0 THEN rPID_30_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_30_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_30_PrevError := rTempFloat1;
rPID_30_DutyCycle := rTempFloat2 + rPID_30_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_30_DutyCycle > 100.0 THEN rPID_30_DutyCycle := 100.0; ELSIF rPID_30_DutyCycle < -100.0 THEN rPID_30_DutyCycle := -100.0; END_IF;
rPID_30_PwmCounter := rPID_30_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_30_PwmCounter >= 100.0 THEN rPID_30_PwmCounter := 0.0; END_IF;
IF rPID_30_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_30_HeatSSR := (rPID_30_PwmCounter < (rPID_30_DutyCycle * 1.0));
    bCmd_ThermalZone_30_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_30_HeatSSR := FALSE;
    bCmd_ThermalZone_30_CoolSol := (rPID_30_PwmCounter < (ABS(rPID_30_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 31 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_31_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_31_Integral := rPID_31_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_31_Integral > 35.0 THEN rPID_31_Integral := 35.0; ELSIF rPID_31_Integral < -35.0 THEN rPID_31_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_31_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_31_PrevError := rTempFloat1;
rPID_31_DutyCycle := rTempFloat2 + rPID_31_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_31_DutyCycle > 100.0 THEN rPID_31_DutyCycle := 100.0; ELSIF rPID_31_DutyCycle < -100.0 THEN rPID_31_DutyCycle := -100.0; END_IF;
rPID_31_PwmCounter := rPID_31_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_31_PwmCounter >= 100.0 THEN rPID_31_PwmCounter := 0.0; END_IF;
IF rPID_31_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_31_HeatSSR := (rPID_31_PwmCounter < (rPID_31_DutyCycle * 1.0));
    bCmd_ThermalZone_31_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_31_HeatSSR := FALSE;
    bCmd_ThermalZone_31_CoolSol := (rPID_31_PwmCounter < (ABS(rPID_31_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 32 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_32_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_32_Integral := rPID_32_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_32_Integral > 35.0 THEN rPID_32_Integral := 35.0; ELSIF rPID_32_Integral < -35.0 THEN rPID_32_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_32_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_32_PrevError := rTempFloat1;
rPID_32_DutyCycle := rTempFloat2 + rPID_32_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_32_DutyCycle > 100.0 THEN rPID_32_DutyCycle := 100.0; ELSIF rPID_32_DutyCycle < -100.0 THEN rPID_32_DutyCycle := -100.0; END_IF;
rPID_32_PwmCounter := rPID_32_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_32_PwmCounter >= 100.0 THEN rPID_32_PwmCounter := 0.0; END_IF;
IF rPID_32_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_32_HeatSSR := (rPID_32_PwmCounter < (rPID_32_DutyCycle * 1.0));
    bCmd_ThermalZone_32_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_32_HeatSSR := FALSE;
    bCmd_ThermalZone_32_CoolSol := (rPID_32_PwmCounter < (ABS(rPID_32_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 33 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_33_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_33_Integral := rPID_33_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_33_Integral > 35.0 THEN rPID_33_Integral := 35.0; ELSIF rPID_33_Integral < -35.0 THEN rPID_33_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_33_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_33_PrevError := rTempFloat1;
rPID_33_DutyCycle := rTempFloat2 + rPID_33_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_33_DutyCycle > 100.0 THEN rPID_33_DutyCycle := 100.0; ELSIF rPID_33_DutyCycle < -100.0 THEN rPID_33_DutyCycle := -100.0; END_IF;
rPID_33_PwmCounter := rPID_33_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_33_PwmCounter >= 100.0 THEN rPID_33_PwmCounter := 0.0; END_IF;
IF rPID_33_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_33_HeatSSR := (rPID_33_PwmCounter < (rPID_33_DutyCycle * 1.0));
    bCmd_ThermalZone_33_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_33_HeatSSR := FALSE;
    bCmd_ThermalZone_33_CoolSol := (rPID_33_PwmCounter < (ABS(rPID_33_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 34 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_34_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_34_Integral := rPID_34_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_34_Integral > 35.0 THEN rPID_34_Integral := 35.0; ELSIF rPID_34_Integral < -35.0 THEN rPID_34_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_34_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_34_PrevError := rTempFloat1;
rPID_34_DutyCycle := rTempFloat2 + rPID_34_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_34_DutyCycle > 100.0 THEN rPID_34_DutyCycle := 100.0; ELSIF rPID_34_DutyCycle < -100.0 THEN rPID_34_DutyCycle := -100.0; END_IF;
rPID_34_PwmCounter := rPID_34_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_34_PwmCounter >= 100.0 THEN rPID_34_PwmCounter := 0.0; END_IF;
IF rPID_34_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_34_HeatSSR := (rPID_34_PwmCounter < (rPID_34_DutyCycle * 1.0));
    bCmd_ThermalZone_34_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_34_HeatSSR := FALSE;
    bCmd_ThermalZone_34_CoolSol := (rPID_34_PwmCounter < (ABS(rPID_34_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 35 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_35_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_35_Integral := rPID_35_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_35_Integral > 35.0 THEN rPID_35_Integral := 35.0; ELSIF rPID_35_Integral < -35.0 THEN rPID_35_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_35_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_35_PrevError := rTempFloat1;
rPID_35_DutyCycle := rTempFloat2 + rPID_35_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_35_DutyCycle > 100.0 THEN rPID_35_DutyCycle := 100.0; ELSIF rPID_35_DutyCycle < -100.0 THEN rPID_35_DutyCycle := -100.0; END_IF;
rPID_35_PwmCounter := rPID_35_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_35_PwmCounter >= 100.0 THEN rPID_35_PwmCounter := 0.0; END_IF;
IF rPID_35_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_35_HeatSSR := (rPID_35_PwmCounter < (rPID_35_DutyCycle * 1.0));
    bCmd_ThermalZone_35_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_35_HeatSSR := FALSE;
    bCmd_ThermalZone_35_CoolSol := (rPID_35_PwmCounter < (ABS(rPID_35_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 36 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_36_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_36_Integral := rPID_36_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_36_Integral > 35.0 THEN rPID_36_Integral := 35.0; ELSIF rPID_36_Integral < -35.0 THEN rPID_36_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_36_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_36_PrevError := rTempFloat1;
rPID_36_DutyCycle := rTempFloat2 + rPID_36_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_36_DutyCycle > 100.0 THEN rPID_36_DutyCycle := 100.0; ELSIF rPID_36_DutyCycle < -100.0 THEN rPID_36_DutyCycle := -100.0; END_IF;
rPID_36_PwmCounter := rPID_36_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_36_PwmCounter >= 100.0 THEN rPID_36_PwmCounter := 0.0; END_IF;
IF rPID_36_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_36_HeatSSR := (rPID_36_PwmCounter < (rPID_36_DutyCycle * 1.0));
    bCmd_ThermalZone_36_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_36_HeatSSR := FALSE;
    bCmd_ThermalZone_36_CoolSol := (rPID_36_PwmCounter < (ABS(rPID_36_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 37 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_37_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_37_Integral := rPID_37_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_37_Integral > 35.0 THEN rPID_37_Integral := 35.0; ELSIF rPID_37_Integral < -35.0 THEN rPID_37_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_37_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_37_PrevError := rTempFloat1;
rPID_37_DutyCycle := rTempFloat2 + rPID_37_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_37_DutyCycle > 100.0 THEN rPID_37_DutyCycle := 100.0; ELSIF rPID_37_DutyCycle < -100.0 THEN rPID_37_DutyCycle := -100.0; END_IF;
rPID_37_PwmCounter := rPID_37_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_37_PwmCounter >= 100.0 THEN rPID_37_PwmCounter := 0.0; END_IF;
IF rPID_37_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_37_HeatSSR := (rPID_37_PwmCounter < (rPID_37_DutyCycle * 1.0));
    bCmd_ThermalZone_37_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_37_HeatSSR := FALSE;
    bCmd_ThermalZone_37_CoolSol := (rPID_37_PwmCounter < (ABS(rPID_37_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 38 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_38_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_38_Integral := rPID_38_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_38_Integral > 35.0 THEN rPID_38_Integral := 35.0; ELSIF rPID_38_Integral < -35.0 THEN rPID_38_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_38_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_38_PrevError := rTempFloat1;
rPID_38_DutyCycle := rTempFloat2 + rPID_38_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_38_DutyCycle > 100.0 THEN rPID_38_DutyCycle := 100.0; ELSIF rPID_38_DutyCycle < -100.0 THEN rPID_38_DutyCycle := -100.0; END_IF;
rPID_38_PwmCounter := rPID_38_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_38_PwmCounter >= 100.0 THEN rPID_38_PwmCounter := 0.0; END_IF;
IF rPID_38_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_38_HeatSSR := (rPID_38_PwmCounter < (rPID_38_DutyCycle * 1.0));
    bCmd_ThermalZone_38_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_38_HeatSSR := FALSE;
    bCmd_ThermalZone_38_CoolSol := (rPID_38_PwmCounter < (ABS(rPID_38_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 39 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_39_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_39_Integral := rPID_39_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_39_Integral > 35.0 THEN rPID_39_Integral := 35.0; ELSIF rPID_39_Integral < -35.0 THEN rPID_39_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_39_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_39_PrevError := rTempFloat1;
rPID_39_DutyCycle := rTempFloat2 + rPID_39_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_39_DutyCycle > 100.0 THEN rPID_39_DutyCycle := 100.0; ELSIF rPID_39_DutyCycle < -100.0 THEN rPID_39_DutyCycle := -100.0; END_IF;
rPID_39_PwmCounter := rPID_39_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_39_PwmCounter >= 100.0 THEN rPID_39_PwmCounter := 0.0; END_IF;
IF rPID_39_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_39_HeatSSR := (rPID_39_PwmCounter < (rPID_39_DutyCycle * 1.0));
    bCmd_ThermalZone_39_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_39_HeatSSR := FALSE;
    bCmd_ThermalZone_39_CoolSol := (rPID_39_PwmCounter < (ABS(rPID_39_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 40 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_40_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_40_Integral := rPID_40_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_40_Integral > 35.0 THEN rPID_40_Integral := 35.0; ELSIF rPID_40_Integral < -35.0 THEN rPID_40_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_40_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_40_PrevError := rTempFloat1;
rPID_40_DutyCycle := rTempFloat2 + rPID_40_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_40_DutyCycle > 100.0 THEN rPID_40_DutyCycle := 100.0; ELSIF rPID_40_DutyCycle < -100.0 THEN rPID_40_DutyCycle := -100.0; END_IF;
rPID_40_PwmCounter := rPID_40_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_40_PwmCounter >= 100.0 THEN rPID_40_PwmCounter := 0.0; END_IF;
IF rPID_40_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_40_HeatSSR := (rPID_40_PwmCounter < (rPID_40_DutyCycle * 1.0));
    bCmd_ThermalZone_40_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_40_HeatSSR := FALSE;
    bCmd_ThermalZone_40_CoolSol := (rPID_40_PwmCounter < (ABS(rPID_40_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 41 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_41_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_41_Integral := rPID_41_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_41_Integral > 35.0 THEN rPID_41_Integral := 35.0; ELSIF rPID_41_Integral < -35.0 THEN rPID_41_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_41_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_41_PrevError := rTempFloat1;
rPID_41_DutyCycle := rTempFloat2 + rPID_41_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_41_DutyCycle > 100.0 THEN rPID_41_DutyCycle := 100.0; ELSIF rPID_41_DutyCycle < -100.0 THEN rPID_41_DutyCycle := -100.0; END_IF;
rPID_41_PwmCounter := rPID_41_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_41_PwmCounter >= 100.0 THEN rPID_41_PwmCounter := 0.0; END_IF;
IF rPID_41_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_41_HeatSSR := (rPID_41_PwmCounter < (rPID_41_DutyCycle * 1.0));
    bCmd_ThermalZone_41_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_41_HeatSSR := FALSE;
    bCmd_ThermalZone_41_CoolSol := (rPID_41_PwmCounter < (ABS(rPID_41_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 42 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_42_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_42_Integral := rPID_42_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_42_Integral > 35.0 THEN rPID_42_Integral := 35.0; ELSIF rPID_42_Integral < -35.0 THEN rPID_42_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_42_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_42_PrevError := rTempFloat1;
rPID_42_DutyCycle := rTempFloat2 + rPID_42_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_42_DutyCycle > 100.0 THEN rPID_42_DutyCycle := 100.0; ELSIF rPID_42_DutyCycle < -100.0 THEN rPID_42_DutyCycle := -100.0; END_IF;
rPID_42_PwmCounter := rPID_42_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_42_PwmCounter >= 100.0 THEN rPID_42_PwmCounter := 0.0; END_IF;
IF rPID_42_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_42_HeatSSR := (rPID_42_PwmCounter < (rPID_42_DutyCycle * 1.0));
    bCmd_ThermalZone_42_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_42_HeatSSR := FALSE;
    bCmd_ThermalZone_42_CoolSol := (rPID_42_PwmCounter < (ABS(rPID_42_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 43 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_43_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_43_Integral := rPID_43_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_43_Integral > 35.0 THEN rPID_43_Integral := 35.0; ELSIF rPID_43_Integral < -35.0 THEN rPID_43_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_43_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_43_PrevError := rTempFloat1;
rPID_43_DutyCycle := rTempFloat2 + rPID_43_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_43_DutyCycle > 100.0 THEN rPID_43_DutyCycle := 100.0; ELSIF rPID_43_DutyCycle < -100.0 THEN rPID_43_DutyCycle := -100.0; END_IF;
rPID_43_PwmCounter := rPID_43_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_43_PwmCounter >= 100.0 THEN rPID_43_PwmCounter := 0.0; END_IF;
IF rPID_43_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_43_HeatSSR := (rPID_43_PwmCounter < (rPID_43_DutyCycle * 1.0));
    bCmd_ThermalZone_43_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_43_HeatSSR := FALSE;
    bCmd_ThermalZone_43_CoolSol := (rPID_43_PwmCounter < (ABS(rPID_43_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 44 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_44_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_44_Integral := rPID_44_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_44_Integral > 35.0 THEN rPID_44_Integral := 35.0; ELSIF rPID_44_Integral < -35.0 THEN rPID_44_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_44_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_44_PrevError := rTempFloat1;
rPID_44_DutyCycle := rTempFloat2 + rPID_44_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_44_DutyCycle > 100.0 THEN rPID_44_DutyCycle := 100.0; ELSIF rPID_44_DutyCycle < -100.0 THEN rPID_44_DutyCycle := -100.0; END_IF;
rPID_44_PwmCounter := rPID_44_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_44_PwmCounter >= 100.0 THEN rPID_44_PwmCounter := 0.0; END_IF;
IF rPID_44_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_44_HeatSSR := (rPID_44_PwmCounter < (rPID_44_DutyCycle * 1.0));
    bCmd_ThermalZone_44_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_44_HeatSSR := FALSE;
    bCmd_ThermalZone_44_CoolSol := (rPID_44_PwmCounter < (ABS(rPID_44_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 45 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_45_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_45_Integral := rPID_45_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_45_Integral > 35.0 THEN rPID_45_Integral := 35.0; ELSIF rPID_45_Integral < -35.0 THEN rPID_45_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_45_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_45_PrevError := rTempFloat1;
rPID_45_DutyCycle := rTempFloat2 + rPID_45_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_45_DutyCycle > 100.0 THEN rPID_45_DutyCycle := 100.0; ELSIF rPID_45_DutyCycle < -100.0 THEN rPID_45_DutyCycle := -100.0; END_IF;
rPID_45_PwmCounter := rPID_45_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_45_PwmCounter >= 100.0 THEN rPID_45_PwmCounter := 0.0; END_IF;
IF rPID_45_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_45_HeatSSR := (rPID_45_PwmCounter < (rPID_45_DutyCycle * 1.0));
    bCmd_ThermalZone_45_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_45_HeatSSR := FALSE;
    bCmd_ThermalZone_45_CoolSol := (rPID_45_PwmCounter < (ABS(rPID_45_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 46 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_46_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_46_Integral := rPID_46_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_46_Integral > 35.0 THEN rPID_46_Integral := 35.0; ELSIF rPID_46_Integral < -35.0 THEN rPID_46_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_46_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_46_PrevError := rTempFloat1;
rPID_46_DutyCycle := rTempFloat2 + rPID_46_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_46_DutyCycle > 100.0 THEN rPID_46_DutyCycle := 100.0; ELSIF rPID_46_DutyCycle < -100.0 THEN rPID_46_DutyCycle := -100.0; END_IF;
rPID_46_PwmCounter := rPID_46_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_46_PwmCounter >= 100.0 THEN rPID_46_PwmCounter := 0.0; END_IF;
IF rPID_46_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_46_HeatSSR := (rPID_46_PwmCounter < (rPID_46_DutyCycle * 1.0));
    bCmd_ThermalZone_46_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_46_HeatSSR := FALSE;
    bCmd_ThermalZone_46_CoolSol := (rPID_46_PwmCounter < (ABS(rPID_46_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 47 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_47_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_47_Integral := rPID_47_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_47_Integral > 35.0 THEN rPID_47_Integral := 35.0; ELSIF rPID_47_Integral < -35.0 THEN rPID_47_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_47_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_47_PrevError := rTempFloat1;
rPID_47_DutyCycle := rTempFloat2 + rPID_47_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_47_DutyCycle > 100.0 THEN rPID_47_DutyCycle := 100.0; ELSIF rPID_47_DutyCycle < -100.0 THEN rPID_47_DutyCycle := -100.0; END_IF;
rPID_47_PwmCounter := rPID_47_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_47_PwmCounter >= 100.0 THEN rPID_47_PwmCounter := 0.0; END_IF;
IF rPID_47_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_47_HeatSSR := (rPID_47_PwmCounter < (rPID_47_DutyCycle * 1.0));
    bCmd_ThermalZone_47_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_47_HeatSSR := FALSE;
    bCmd_ThermalZone_47_CoolSol := (rPID_47_PwmCounter < (ABS(rPID_47_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 48 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_48_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_48_Integral := rPID_48_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_48_Integral > 35.0 THEN rPID_48_Integral := 35.0; ELSIF rPID_48_Integral < -35.0 THEN rPID_48_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_48_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_48_PrevError := rTempFloat1;
rPID_48_DutyCycle := rTempFloat2 + rPID_48_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_48_DutyCycle > 100.0 THEN rPID_48_DutyCycle := 100.0; ELSIF rPID_48_DutyCycle < -100.0 THEN rPID_48_DutyCycle := -100.0; END_IF;
rPID_48_PwmCounter := rPID_48_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_48_PwmCounter >= 100.0 THEN rPID_48_PwmCounter := 0.0; END_IF;
IF rPID_48_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_48_HeatSSR := (rPID_48_PwmCounter < (rPID_48_DutyCycle * 1.0));
    bCmd_ThermalZone_48_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_48_HeatSSR := FALSE;
    bCmd_ThermalZone_48_CoolSol := (rPID_48_PwmCounter < (ABS(rPID_48_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 49 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_49_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_49_Integral := rPID_49_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_49_Integral > 35.0 THEN rPID_49_Integral := 35.0; ELSIF rPID_49_Integral < -35.0 THEN rPID_49_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_49_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_49_PrevError := rTempFloat1;
rPID_49_DutyCycle := rTempFloat2 + rPID_49_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_49_DutyCycle > 100.0 THEN rPID_49_DutyCycle := 100.0; ELSIF rPID_49_DutyCycle < -100.0 THEN rPID_49_DutyCycle := -100.0; END_IF;
rPID_49_PwmCounter := rPID_49_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_49_PwmCounter >= 100.0 THEN rPID_49_PwmCounter := 0.0; END_IF;
IF rPID_49_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_49_HeatSSR := (rPID_49_PwmCounter < (rPID_49_DutyCycle * 1.0));
    bCmd_ThermalZone_49_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_49_HeatSSR := FALSE;
    bCmd_ThermalZone_49_CoolSol := (rPID_49_PwmCounter < (ABS(rPID_49_DutyCycle) * 1.0));
END_IF;

(* --- Thermal Oil Circuit Zone 50 (Ejector Die) --- *)
rTempFloat1 := rSet_DieThermalOilTempNominal - rThermalOilZone_50_Temp; (* Temperature Error [deg C] *)
rTempFloat2 := 4.50 * rTempFloat1; (* Proportional Term *)
rPID_50_Integral := rPID_50_Integral + (rTempFloat1 * 0.120 * rDeltaTimeSec); (* Integral Accumulator *)
IF rPID_50_Integral > 35.0 THEN rPID_50_Integral := 35.0; ELSIF rPID_50_Integral < -35.0 THEN rPID_50_Integral := -35.0; END_IF; (* Anti-Windup *)
rTempFloat3 := 15.0 * (rTempFloat1 - rPID_50_PrevError) / (rDeltaTimeSec + 0.0001); (* Derivative Term *)
rPID_50_PrevError := rTempFloat1;
rPID_50_DutyCycle := rTempFloat2 + rPID_50_Integral + rTempFloat3; (* Total PID Command [%] *)
IF rPID_50_DutyCycle > 100.0 THEN rPID_50_DutyCycle := 100.0; ELSIF rPID_50_DutyCycle < -100.0 THEN rPID_50_DutyCycle := -100.0; END_IF;
rPID_50_PwmCounter := rPID_50_PwmCounter + (rDeltaTimeSec * 1000.0); (* Millisecond PWM Base *)
IF rPID_50_PwmCounter >= 100.0 THEN rPID_50_PwmCounter := 0.0; END_IF;
IF rPID_50_DutyCycle > 0.0 THEN
    bCmd_ThermalZone_50_HeatSSR := (rPID_50_PwmCounter < (rPID_50_DutyCycle * 1.0));
    bCmd_ThermalZone_50_CoolSol := FALSE;
ELSE
    bCmd_ThermalZone_50_HeatSSR := FALSE;
    bCmd_ThermalZone_50_CoolSol := (rPID_50_PwmCounter < (ABS(rPID_50_DutyCycle) * 1.0));
END_IF;

(* ==================================================================================================== *)
(* LASER PROFILE SQUEEZE PIN DISPLACEMENT METROLOGY & PREMATURE SOLIDIFICATION FREEZE DETECT (PINS 1..8)  *)
(* ==================================================================================================== *)

(* --- Laser Monitored Squeeze Pin 1 Metrology --- *)
IF rSqueezePin_1_Displacement > rPin_1_PeakDisplacement THEN
    rPin_1_PeakDisplacement := rSqueezePin_1_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_1_Velocity := (rSqueezePin_1_Displacement - rPin_1_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_1_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_1_Velocity) < 0.05) THEN
    bPin_1_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_1_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 2 Metrology --- *)
IF rSqueezePin_2_Displacement > rPin_2_PeakDisplacement THEN
    rPin_2_PeakDisplacement := rSqueezePin_2_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_2_Velocity := (rSqueezePin_2_Displacement - rPin_2_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_2_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_2_Velocity) < 0.05) THEN
    bPin_2_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_2_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 3 Metrology --- *)
IF rSqueezePin_3_Displacement > rPin_3_PeakDisplacement THEN
    rPin_3_PeakDisplacement := rSqueezePin_3_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_3_Velocity := (rSqueezePin_3_Displacement - rPin_3_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_3_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_3_Velocity) < 0.05) THEN
    bPin_3_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_3_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 4 Metrology --- *)
IF rSqueezePin_4_Displacement > rPin_4_PeakDisplacement THEN
    rPin_4_PeakDisplacement := rSqueezePin_4_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_4_Velocity := (rSqueezePin_4_Displacement - rPin_4_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_4_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_4_Velocity) < 0.05) THEN
    bPin_4_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_4_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 5 Metrology --- *)
IF rSqueezePin_5_Displacement > rPin_5_PeakDisplacement THEN
    rPin_5_PeakDisplacement := rSqueezePin_5_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_5_Velocity := (rSqueezePin_5_Displacement - rPin_5_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_5_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_5_Velocity) < 0.05) THEN
    bPin_5_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_5_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 6 Metrology --- *)
IF rSqueezePin_6_Displacement > rPin_6_PeakDisplacement THEN
    rPin_6_PeakDisplacement := rSqueezePin_6_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_6_Velocity := (rSqueezePin_6_Displacement - rPin_6_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_6_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_6_Velocity) < 0.05) THEN
    bPin_6_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_6_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 7 Metrology --- *)
IF rSqueezePin_7_Displacement > rPin_7_PeakDisplacement THEN
    rPin_7_PeakDisplacement := rSqueezePin_7_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_7_Velocity := (rSqueezePin_7_Displacement - rPin_7_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_7_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_7_Velocity) < 0.05) THEN
    bPin_7_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_7_SolidFreezeDetected := FALSE;
END_IF;

(* --- Laser Monitored Squeeze Pin 8 Metrology --- *)
IF rSqueezePin_8_Displacement > rPin_8_PeakDisplacement THEN
    rPin_8_PeakDisplacement := rSqueezePin_8_Displacement; (* Record Maximum Penetration [mm] *)
END_IF;
rPin_8_Velocity := (rSqueezePin_8_Displacement - rPin_8_PeakDisplacement) / (rDeltaTimeSec + 0.0001);
IF (nFSM_State = 10) AND (rSqueezePin_8_Displacement < rSet_SqueezePinMinStroke) AND (ABS(rPin_8_Velocity) < 0.05) THEN
    bPin_8_SolidFreezeDetected := TRUE; (* Premature Aluminum Solidification Freezing Detected *)
ELSE
    bPin_8_SolidFreezeDetected := FALSE;
END_IF;
