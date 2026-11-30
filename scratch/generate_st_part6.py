# Part 6: Phase 4 (12-Stage PackML FSM)
PART_6_PHASE4 = """(*
========================================================================================================================
PHASE 4: 12-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE (FSM)
========================================================================================================================
*)
(* State Entry Detection & State Dwell Timer Accumulation *)
IF (eCurrentState <> ePreviousState) THEN
    bStateEntryFlag := TRUE;
    rStateTimer_ms := 0.0;
    rSubStateTimer_ms := 0.0;
    nFSMStepIndex := 0;
    ePreviousState := eCurrentState;
ELSE
    bStateEntryFlag := FALSE;
    rStateTimer_ms := rStateTimer_ms + rDeltaTime_ms;
    rSubStateTimer_ms := rSubStateTimer_ms + rDeltaTime_ms;
END_IF;

(* Cumulative Cycle Duration Tracking *)
IF (bCycleActive) THEN
    rCurrentCycleTimer_s := rCurrentCycleTimer_s + CYCLE_TIME_S;
    rJointProcessingTimer_ms := rJointProcessingTimer_ms + rDeltaTime_ms;
END_IF;
rCurrentCycleTime_s := rCurrentCycleTimer_s;

(* Emergency Stop & Critical Summary Fault Supervisory Interlock Overrides *)
IF (bEmergencyStop) THEN
    eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
ELSIF (bAlarm_PyroTMR_Critical OR bAlarm_VisionTMR_Critical OR bAlarm_MeltTemp_HH OR bAlarm_ClampPress_LL) THEN
    IF (eCurrentState <> STATE_EMERGENCY_SAFE_HOLD) THEN
        eCurrentState := STATE_FAULT_HOLD;
    END_IF;
END_IF;

(* Master PackML Deterministic State Execution Engine *)
CASE eCurrentState OF

    STATE_STANDBY_IDLE: (* State 0: Standby Idle *)
        sActiveFSMStateName := 'STANDBY_IDLE';
        nActiveFSMState := 0;
        bSystemReady := (NOT bEmergencyStop) AND (NOT bSystemFault) AND (rLaserChillerWaterTemp_DegC < rChillerTemp_H_Trip_DegC)
                        AND (rShieldGasPressure_bar > rGasPress_L_Trip_bar) AND (rExhaustAirFlow_m3h > rExhaustAir_LL_Trip_m3h);
        bCycleActive := FALSE;
        bCycleComplete := FALSE;

        (* Quiescent Actuator State Clamping *)
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        rLaserBluePowerCmd_W := 0.0;
        rLaserIRPowerCmd_W := 0.0;
        bCrownTwistActuateCmd := FALSE;
        bKelvinProbeEngageCmd := FALSE;
        bShieldGasSolenoidCmd := bPurgeGasOverride;
        bBlowoffNozzleSolenoidCmd := FALSE;
        bExhaustFanStartCmd := FALSE;
        bIndexerIndexTriggerCmd := FALSE;

        (* Cycle Start Trigger Evaluation *)
        IF (bCycleStart AND bSystemReady AND bEnable) THEN
            nCurrentWeldPairIndex := 1;
            nTotalWeldsAccepted := 0;
            nTotalWeldsRejected := 0;
            rCurrentCycleTimer_s := 0.0;
            rCumulativeWeldTime_ms := 0.0;
            rAverageJointWeldTime_ms := 0.0;
            bCycleActive := TRUE;
            bCycleComplete := FALSE;
            eCurrentState := STATE_STATOR_CLAMP;
        END_IF;

    STATE_STATOR_CLAMP: (* State 1: Stator Hydraulic/Pneumatic Core Clamping *)
        sActiveFSMStateName := 'STATOR_CLAMP';
        nActiveFSMState := 1;
        bStatorClampActuateCmd := TRUE;

        (* Verify Stator Core Clamping Pressure Reached and Dwell 500 ms for Mechanical Lock *)
        IF (rStatorClampingPressure_bar >= 5.5) AND (rStateTimer_ms >= 500.0) THEN
            rJointProcessingTimer_ms := 0.0;
            eCurrentState := STATE_VISION_HAIRPIN_PINPOINT;
        ELSIF (rStateTimer_ms >= 3000.0) THEN
            (* Clamping Timeout Fault *)
            bAlarm_ClampPress_LL := TRUE;
            eCurrentState := STATE_FAULT_HOLD;
        END_IF;

    STATE_VISION_HAIRPIN_PINPOINT: (* State 2: 3D Optical Vision Pinpoint Hairpin Crown *)
        sActiveFSMStateName := 'VISION_HAIRPIN_PINPOINT';
        nActiveFSMState := 2;

        (* Align Galvo Targeting Coordinates with Vision-Measured Crown Centroid *)
        rGalvoX_TargetPos_mm := rVisionCrownCentroidX_mm;
        rGalvoY_TargetPos_mm := rVisionCrownCentroidY_mm;

        (* Optical Profilometry Image Capture & Feature Extraction Dwell Window *)
        IF (rStateTimer_ms >= 120.0) THEN
            (* Validate Crown Joint Interface Clearance Gap Feasibility *)
            IF (rVotedHairpinGap_um > rGap_HH_Trip_um) THEN
                (* Gross Gap Error: Attempt Mechanical Re-Twist *)
                eCurrentState := STATE_HAIRPIN_TWIST_CROWN_FORM;
            ELSE
                eCurrentState := STATE_GALVO_FOCUS_CALIBRATE;
            END_IF;
        END_IF;

    STATE_GALVO_FOCUS_CALIBRATE: (* State 3: Dynamic Z-Focus Shifter Voice-Coil Calibration *)
        sActiveFSMStateName := 'GALVO_FOCUS_CALIBRATE';
        nActiveFSMState := 3;

        (* Compute Ray-Tracing Focus Offset from Crown Top Axial Step Height *)
        rGalvoZ_FocusOffset_mm := (rVisionCrownHeightZ_mm - 12.50) * 1.0;
        IF (rGalvoZ_FocusOffset_mm > 0.30) THEN rGalvoZ_FocusOffset_mm := 0.30; END_IF;
        IF (rGalvoZ_FocusOffset_mm < -0.30) THEN rGalvoZ_FocusOffset_mm := -0.30; END_IF;

        (* Verify Dynamic Voice-Coil Mirror Positioning Settling *)
        IF (rStateTimer_ms >= 60.0) THEN
            IF (ABS(rGalvoZ_Actual_mm - rGalvoZ_FocusOffset_mm) <= 0.025) THEN
                eCurrentState := STATE_LASER_ENAMEL_STRIP;
            ELSIF (rStateTimer_ms >= 250.0) THEN
                bAlarm_GalvoTrackingError := TRUE;
                eCurrentState := STATE_FAULT_HOLD;
            END_IF;
        END_IF;

    STATE_LASER_ENAMEL_STRIP: (* State 4: High-Speed Pulsed Galvo Enamel Ablation *)
        sActiveFSMStateName := 'LASER_ENAMEL_STRIP';
        nActiveFSMState := 4;
        bExhaustFanStartCmd := TRUE;

        (* High-Speed Pulsed Laser Ablation Rastering across Pin Tip Faces *)
        rLaserBluePowerCmd_W := aInputU[1]; (* MPC Modulated Pre-Heat Power *)
        rLaserIRPowerCmd_W := 0.0; (* IR Disabled during organic enamel ablation *)
        bLaserEmissionEnableCmd := TRUE;
        bLaserSafetyShutterOpenCmd := TRUE;

        (* Strip Duration Window Dwell (180 ms for complete polyimide removal) *)
        IF (rStateTimer_ms >= 180.0) THEN
            bLaserEmissionEnableCmd := FALSE;
            bLaserSafetyShutterOpenCmd := FALSE;
            rLaserBluePowerCmd_W := 0.0;
            eCurrentState := STATE_RESIDUAL_BLOWOFF;
        END_IF;

    STATE_RESIDUAL_BLOWOFF: (* State 5: Nitrogen Knife Blow-Off & Soot Extraction *)
        sActiveFSMStateName := 'RESIDUAL_BLOWOFF';
        nActiveFSMState := 5;
        bBlowoffNozzleSolenoidCmd := TRUE;
        bExhaustFanStartCmd := TRUE;

        (* Blow-Off Duration (100 ms particulate purge) *)
        IF (rStateTimer_ms >= 100.0) THEN
            bBlowoffNozzleSolenoidCmd := FALSE;
            eCurrentState := STATE_HAIRPIN_TWIST_CROWN_FORM;
        END_IF;

    STATE_HAIRPIN_TWIST_CROWN_FORM: (* State 6: Servo Crown Twisting & Pin Compression Tooling *)
        sActiveFSMStateName := 'HAIRPIN_TWIST_CROWN_FORM';
        nActiveFSMState := 6;
        bCrownTwistActuateCmd := TRUE;

        (* Verify Tooling Force Compression Window (3.5 kN to 10.0 kN) *)
        IF (rCrownTwistToolForce_kN >= 3.5) AND (rCrownTwistToolForce_kN <= 10.0) AND (rStateTimer_ms >= 150.0) THEN
            eCurrentState := STATE_PRE_WELD_GAP_CHECK;
        ELSIF (rStateTimer_ms >= 500.0) THEN
            bAlarm_TwistForce_Fault := TRUE;
            eCurrentState := STATE_FAULT_HOLD;
        END_IF;

    STATE_PRE_WELD_GAP_CHECK: (* State 7: 2oo3 TMR Pre-Weld Joint Clearance Gap Verification *)
        sActiveFSMStateName := 'PRE_WELD_GAP_CHECK';
        nActiveFSMState := 7;
        bCrownTwistActuateCmd := FALSE; (* Retract twist compression tooling *)

        (* Engage Coaxial Inert Shielding Gas Pre-Purge (ensure pure N2/Ar envelope) *)
        bShieldGasSolenoidCmd := TRUE;

        (* Wait for Tooling Retract & Shield Gas Flow Stabilization *)
        IF (rStateTimer_ms >= 80.0) THEN
            (* Critical Quality Gate: Verify Pre-Weld Gap Meets Specification (<= 40 um) *)
            IF (rVotedHairpinGap_um <= rWeldGapLimit_Max_um) THEN
                eCurrentState := STATE_HYBRID_LASER_PULSE;
            ELSIF (rVotedHairpinGap_um <= rGap_H_Trip_um) THEN
                (* Marginal Gap: Trigger Single Retwist Attempt if not already attempted *)
                IF (nFSMStepIndex = 0) THEN
                    nFSMStepIndex := 1;
                    eCurrentState := STATE_HAIRPIN_TWIST_CROWN_FORM;
                ELSE
                    bAlarm_Gap_H := TRUE;
                    eCurrentState := STATE_FAULT_HOLD;
                END_IF;
            ELSE
                bAlarm_Gap_HH := TRUE;
                eCurrentState := STATE_FAULT_HOLD;
            END_IF;
        END_IF;

    STATE_HYBRID_LASER_PULSE: (* State 8: Coaxial Hybrid Blue + NIR Laser Pulse Fusion *)
        sActiveFSMStateName := 'HYBRID_LASER_PULSE';
        nActiveFSMState := 8;
        bShieldGasSolenoidCmd := TRUE;
        bLaserSafetyShutterOpenCmd := TRUE;
        bLaserEmissionEnableCmd := TRUE;

        (* High-Frequency Galvo Beam Wobble Trajectory Generation *)
        rWobblePhaseAngle_rad := 2.0 * rMathPI * rLaserWobbleFrequency_Hz * (rStateTimer_ms / 1000.0);
        rGalvoX_WobbleOffset_mm := rLaserWobbleRadius_mm * COS(rWobblePhaseAngle_rad);
        rGalvoY_WobbleOffset_mm := rLaserWobbleRadius_mm * SIN(rWobblePhaseAngle_rad);

        rGalvoX_TargetPos_mm := rVisionCrownCentroidX_mm + rGalvoX_WobbleOffset_mm;
        rGalvoY_TargetPos_mm := rVisionCrownCentroidY_mm + rGalvoY_WobbleOffset_mm;

        (* Inject MPC Optimized Power Commands into Laser Sources *)
        rLaserBluePowerCmd_W := aInputU[1];
        rLaserIRPowerCmd_W := aInputU[2];

        (* Weld Pulse Duration Window (Nominal 250 ms) *)
        IF (rStateTimer_ms >= rWeldPulseDuration_ms) THEN
            eCurrentState := STATE_MELT_POOL_FREEZE;
        END_IF;

    STATE_MELT_POOL_FREEZE: (* State 9: Controlled Laser Decay & Melt Pool Solidification *)
        sActiveFSMStateName := 'MELT_POOL_FREEZE';
        nActiveFSMState := 9;
        bShieldGasSolenoidCmd := TRUE; (* Shroud copper in inert gas to prevent surface oxidation *)

        (* Laser Power Ramp Down *)
        rLaserBluePowerCmd_W := aInputU[1];
        rLaserIRPowerCmd_W := aInputU[2];

        IF (rStateTimer_ms >= 50.0) THEN
            bLaserEmissionEnableCmd := FALSE;
            bLaserSafetyShutterOpenCmd := FALSE;
            rLaserBluePowerCmd_W := 0.0;
            rLaserIRPowerCmd_W := 0.0;
        END_IF;

        (* Solidus Freezing Dwell (120 ms total) *)
        IF (rStateTimer_ms >= 120.0) THEN
            bShieldGasSolenoidCmd := bPurgeGasOverride;
            eCurrentState := STATE_POST_WELD_RESISTANCE_CHECK;
        END_IF;

    STATE_POST_WELD_RESISTANCE_CHECK: (* State 10: Four-Wire Kelvin Micro-Ohmmeter Inspection *)
        sActiveFSMStateName := 'POST_WELD_RESISTANCE_CHECK';
        nActiveFSMState := 10;
        bKelvinProbeEngageCmd := TRUE;

        (* Probe Contact Settling & 10A Pulsed DC Resistance Measurement *)
        IF (rStateTimer_ms >= 90.0) THEN
            rLastJointResistance_uOhm := rKelvinProbeActualResistance_uOhm;

            (* Evaluate Joint Quality Against Strict Micro-Ohm Acceptance Criteria *)
            IF (rLastJointResistance_uOhm <= rWeldResistanceLimit_Max_uOhm) AND (rLastJointResistance_uOhm > 0.10) THEN
                nTotalWeldsAccepted := nTotalWeldsAccepted + 1;
            ELSE
                nTotalWeldsRejected := nTotalWeldsRejected + 1;
                IF (rLastJointResistance_uOhm > rResistance_HH_Trip_uOhm) THEN
                    bAlarm_Resistance_HH := TRUE;
                ELSE
                    bAlarm_Resistance_H := TRUE;
                END_IF;
            END_IF;

            bKelvinProbeEngageCmd := FALSE;
            rCumulativeWeldTime_ms := rCumulativeWeldTime_ms + rJointProcessingTimer_ms;
            IF (nCurrentWeldPairIndex > 0) THEN
                rAverageJointWeldTime_ms := rCumulativeWeldTime_ms / UINT_TO_REAL(nCurrentWeldPairIndex);
            END_IF;

            eCurrentState := STATE_STATOR_INDEX;
        END_IF;

    STATE_STATOR_INDEX: (* State 11: Direct-Drive Indexing Table Slot Advancement *)
        sActiveFSMStateName := 'STATOR_INDEX';
        nActiveFSMState := 11;
        bIndexerIndexTriggerCmd := TRUE;

        (* Compute Absolute Rotary Step Target Angle (360.0 deg / 48 slots = 7.5 deg pitch) *)
        rIndexerTargetAngle_deg := UINT_TO_REAL(nCurrentWeldPairIndex) * (360.0 / 48.0);
        IF (rIndexerTargetAngle_deg >= 360.0) THEN
            rIndexerTargetAngle_deg := rIndexerTargetAngle_deg - 360.0;
        END_IF;

        (* Verify Table Encoder In-Position Window (+/- 0.005 deg) and Velocity Zero *)
        IF (rStateTimer_ms >= 180.0) THEN
            IF (ABS(rIndexerActualAngle_deg - rIndexerTargetAngle_deg) <= 0.005) AND (ABS(rIndexerActualSpeed_rpm) <= 0.20) THEN
                bIndexerIndexTriggerCmd := FALSE;
                nCurrentWeldPairIndex := nCurrentWeldPairIndex + 1;

                IF (nCurrentWeldPairIndex > nTotalStatorPinPairs) THEN
                    eCurrentState := STATE_CYCLE_COMPLETE;
                ELSE
                    rJointProcessingTimer_ms := 0.0;
                    eCurrentState := STATE_VISION_HAIRPIN_PINPOINT;
                END_IF;
            ELSIF (rStateTimer_ms >= 1500.0) THEN
                bAlarm_IndexingPositionError := TRUE;
                eCurrentState := STATE_FAULT_HOLD;
            END_IF;
        END_IF;

    STATE_CYCLE_COMPLETE: (* State 12: Stator Ring Cycle Complete *)
        sActiveFSMStateName := 'CYCLE_COMPLETE';
        nActiveFSMState := 12;
        bStatorClampActuateCmd := FALSE; (* Unclamp Stator Ring *)
        bCycleActive := FALSE;
        bCycleComplete := TRUE;

        (* Standby awaiting operator unload or cycle reset *)
        IF (bReset OR NOT bEnable) THEN
            eCurrentState := STATE_STANDBY_IDLE;
        END_IF;

    STATE_FAULT_HOLD: (* State 13: Controlled Process Fault Hold *)
        sActiveFSMStateName := 'FAULT_HOLD';
        nActiveFSMState := 13;
        bSystemFault := TRUE;
        bCycleActive := FALSE;

        (* Ensure Safe Actuator States *)
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        rLaserBluePowerCmd_W := 0.0;
        rLaserIRPowerCmd_W := 0.0;
        bCrownTwistActuateCmd := FALSE;
        bKelvinProbeEngageCmd := FALSE;
        bIndexerIndexTriggerCmd := FALSE;
        bBlowoffNozzleSolenoidCmd := FALSE;

        (* Reset Transition Evaluation *)
        IF (bReset AND (NOT bEmergencyStop)) THEN
            bSystemFault := FALSE;
            eCurrentState := STATE_STANDBY_IDLE;
        END_IF;

    STATE_EMERGENCY_SAFE_HOLD: (* State 14: Hardware Emergency Stop Safe Hold *)
        sActiveFSMStateName := 'EMERGENCY_SAFE_HOLD';
        nActiveFSMState := 14;
        bEmergencyStopActive := TRUE;
        bSystemFault := TRUE;
        bCycleActive := FALSE;

        (* Hard Fast Beam Dump & Shutter Trip *)
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        rLaserBluePowerCmd_W := 0.0;
        rLaserIRPowerCmd_W := 0.0;
        bCrownTwistActuateCmd := FALSE;
        bKelvinProbeEngageCmd := FALSE;
        bShieldGasSolenoidCmd := FALSE;
        bBlowoffNozzleSolenoidCmd := FALSE;
        bExhaustFanStartCmd := FALSE;
        bIndexerIndexTriggerCmd := FALSE;

        (* Transition on Emergency Circuit Clearance and Operator Reset *)
        IF ((NOT bEmergencyStop) AND bReset) THEN
            bEmergencyStopActive := FALSE;
            bSystemFault := FALSE;
            eCurrentState := STATE_STANDBY_IDLE;
        END_IF;

ELSE
    (* Invalid State Trap: Fallback to Emergency Safe Hold *)
    eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
END_CASE;
"""

print("Part 6 defined, length:", len(PART_6_PHASE4))
