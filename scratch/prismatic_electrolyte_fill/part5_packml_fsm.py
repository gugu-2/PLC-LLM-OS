# scratch/prismatic_electrolyte_fill/part5_packml_fsm.py
# -*- coding: utf-8 -*-
"""
Part 5: Phase 4 - 17-Stage Deterministic Production PackML Finite State Machine
Target: FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
"""

def get_part5():
    code = """
(*
========================================================================================================================
PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE
========================================================================================================================
State Repertoire:
  State 1  : CLEARING                    - Glovebox purge, chamber N2 vent, analytical tare scale zero verification
  State 2  : STOPPED                     - Station halted, actuators de-energized, waiting for operator reset
  State 3  : STARTING                    - Vacuum pumps spool up, utility permissives check, line preconditioning
  State 4  : IDLE                        - Station waiting for infeed cell pallet and barcode scan verification
  State 5  : CELL_INFEED_TARE            - Pallet clamping, dry cell tare weighing, acoustic baseline acquisition
  State 6  : CHAMBER_SEAL_EVAC_ROUGH     - Chamber seal clamp engagement, roughing vacuum evacuation to 50 mbar
  State 7  : DEEP_VACUUM_PULL            - Roots high-vacuum booster pull to < 0.80 mbar, vacuum decay leak test
  State 8  : VACUUM_ELECTROLYTE_INJECT   - Coriolis mass flow servo injection under deep vacuum (target 450.0 g)
  State 9  : PRESSURE_PULSE_N2_SOAK      - Multi-cycle positive pressure N2 soak (+1.8 bar) & vacuum pulsation
  State 10 : ULTRASONIC_WETTING_DWELL    - Acoustic in-situ saturation verification (target >= 98.5% wetting)
  State 11 : CENTRIFUGAL_DEGAS_SPIN      - Planetary centrifuge acceleration to 450 RPM under vacuum to expel bubbles
  State 12 : CHAMBER_VENT_GROSS_WEIGH    - Atmospheric N2 backfill, chamber unseal, post-fill gross weighing & QA gate
  State 13 : RUBBER_BALL_PLUG_SEAL       - Electric servo press rubber ball plug insertion with F-s signature check
  State 14 : CELL_OUTFEED_PASS           - Statistical process control (SPC) update, pallet declamp, transfer outfeed
  State 15 : HOLDING / HELD / UNHOLDING  - Controlled pause on temporary process deviation
  State 16 : SUSPENDED / SUSPENDING      - Downstream line blockage pause with inert nitrogen blanket
  State 17 : ABORTING / ABORTED          - Emergency safety shutdown, nitrogen flood, hazardous exhaust scrub
========================================================================================================================
*)

(* Master State Dwell Timing Integration *)
IF nFSM_ActiveState = nFSM_PriorState THEN
    rFSM_StateDwellTimer_s := rFSM_StateDwellTimer_s + r_ScanDeltaSec;
    bStateFirstScan := FALSE;
ELSE
    rFSM_StateDwellTimer_s := 0.0;
    bStateFirstScan := TRUE;
    nFSM_PriorState := nFSM_ActiveState;
END_IF;

n_PackMLStateIndex := nFSM_ActiveState;

(* Master PackML State Machine Implementation *)
CASE nFSM_ActiveState OF

    (* ============================================================================================================ *)
    (* STATE 1: CLEARING                                                                                            *)
    (* ============================================================================================================ *)
    1:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rClearingTimer_s := 0.0;
            b_StationReadyForInfeed := FALSE;
            b_CellFillingActive := FALSE;
            b_CellFillingCycleComplete := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := TRUE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_N2PulsationSoakValveOpen := FALSE;
            b_AcousticTransducersClampExtend := FALSE;
            b_BallPlugFeederColletAdvance := FALSE;
        END_IF;

        rClearingTimer_s := rClearingTimer_s + r_ScanDeltaSec;
        r_GloveboxPurgeBlowerCommand_Pct := 35.0;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        (* Sub-step sequence for clearing verification *)
        CASE n_SubSequenceStepIndex OF
            10: (* Vent vacuum chamber to atmospheric pressure *)
                b_ChamberN2VentValveOpen := TRUE;
                IF r_VotedChamberPressure_mbar >= 980.0 OR rClearingTimer_s >= 2.50 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Verify zero baseline on electronic scale tare fixture *)
                IF ABS(r_VotedScaleWeight_g - 2150.00) <= 5.00 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Clearing complete, transition to Stopped *)
                IF rClearingTimer_s >= 4.0 THEN
                    b_ChamberN2VentValveOpen := FALSE;
                    nFSM_ActiveState := 2; (* STOPPED *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 2: STOPPED                                                                                             *)
    (* ============================================================================================================ *)
    2:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 0;
            b_StationReadyForInfeed := FALSE;
            b_CellFillingActive := FALSE;
            b_CellFillingCycleComplete := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_N2PulsationSoakValveOpen := FALSE;
        END_IF;

        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_GloveboxPurgeBlowerCommand_Pct := 15.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        (* Transition out of Stopped on Master Enable and System Reset *)
        IF b_SystemEnable AND (b_MasterAlarmReset OR b_AutoModeActive) AND b_EmergencyStopDualChSafe AND b_SafetyEnclosureDoorsLocked THEN
            nFSM_ActiveState := 3; (* STARTING *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 3: STARTING                                                                                            *)
    (* ============================================================================================================ *)
    3:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rStartingTimer_s := 0.0;
        END_IF;

        rStartingTimer_s := rStartingTimer_s + r_ScanDeltaSec;
        r_GloveboxPurgeBlowerCommand_Pct := 25.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Check utility supply line permissives *)
                IF b_DryElectrolyteSupplyPressOk AND b_LiquidElectrolyteLevelOk AND
                   b_InertNitrogenSupplyPressOk AND b_InstrumentAirSupplyPressOk AND
                   b_VacuumPumpsRunningHealthy AND b_ExhaustScrubberAirflowOk AND
                   b_ChillerRecirculationFlowOk THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Verify glovebox inert atmosphere: O2 < 1.0 ppm and DewPoint < -60 C *)
                IF r_GloveboxOxygenContent_ppm <= 1.00 AND r_GloveboxDewPoint_DegC <= -60.0 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Pre-condition vacuum throttle and metering pump homing *)
                IF rStartingTimer_s >= 3.0 THEN
                    nFSM_ActiveState := 4; (* IDLE *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 4: IDLE                                                                                                *)
    (* ============================================================================================================ *)
    4:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 0;
            b_StationReadyForInfeed := TRUE;
            b_CellFillingActive := FALSE;
            b_CellFillingCycleComplete := FALSE;
            b_CellQualityPassed_QG := FALSE;
            b_CellQualityRejected_NG := FALSE;
            b_PalletClampDeclampCommand := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := FALSE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_N2PulsationSoakValveOpen := FALSE;
            b_AcousticTransducersClampExtend := FALSE;
            b_BallPlugFeederColletAdvance := FALSE;
        END_IF;

        b_StationReadyForInfeed := TRUE;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_GloveboxPurgeBlowerCommand_Pct := 20.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        (* Transition on infeed pallet arrival and valid barcode scan *)
        IF b_AutoModeActive AND b_CellInfeedFixturePresent AND b_CellBarcodeScannedOk AND b_SafetyEnclosureDoorsLocked THEN
            b_StationReadyForInfeed := FALSE;
            nFSM_ActiveState := 5; (* CELL_INFEED_TARE *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 5: CELL_INFEED_TARE                                                                                    *)
    (* ============================================================================================================ *)
    5:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rInfeedTareDwell_s := 0.0;
            b_PalletClampDeclampCommand := TRUE;
            b_AcousticTransducersClampExtend := TRUE;
            rCoriolisIntegratedMass_g := 0.0;
            r_CumulativeInjectedMass_g := 0.0;
            rN2PulseCycleCount := 0;
            bBallSealForceValid := FALSE;
        END_IF;

        rInfeedTareDwell_s := rInfeedTareDwell_s + r_ScanDeltaSec;

        CASE n_SubSequenceStepIndex OF
            10: (* Pallet clamping dwell *)
                IF rInfeedTareDwell_s >= 0.80 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Settle and acquire analytical tare dry cell weight *)
                rCellDryTareWeight_g := rVotedScaleWeight_g;
                IF rInfeedTareDwell_s >= 1.60 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Acquire dry acoustic voltage baseline from ultrasonic receivers *)
                rAcousticDryBaseline_V := rVotedAcousticVolts_V;
                IF rInfeedTareDwell_s >= 2.20 THEN
                    nFSM_ActiveState := 6; (* CHAMBER_SEAL_EVAC_ROUGH *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 6: CHAMBER_SEAL_EVAC_ROUGH                                                                             *)
    (* ============================================================================================================ *)
    6:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rRoughingVacTimer_s := 0.0;
            b_ChamberRoughingVacuumValveOpen := TRUE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := FALSE;
        END_IF;

        rRoughingVacTimer_s := rRoughingVacTimer_s + r_ScanDeltaSec;
        r_VacuumThrottleValveCommand_Pct := 100.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;

        (* Check transition to deep vacuum upon reaching roughing setpoint 50 mbar *)
        IF r_VotedChamberPressure_mbar <= 50.0 THEN
            b_ChamberRoughingVacuumValveOpen := FALSE;
            nFSM_ActiveState := 7; (* DEEP_VACUUM_PULL *)
        ELSIF rRoughingVacTimer_s >= 25.0 THEN
            (* Roughing evacuation timeout trip *)
            bAlarm_DeepVacTimeout_HH := TRUE;
            nFSM_ActiveState := 17; (* ABORTING *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 7: DEEP_VACUUM_PULL                                                                                    *)
    (* ============================================================================================================ *)
    7:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rDeepVacTimer_s := 0.0;
            rVacDecayHoldTimer_s := 0.0;
            rVacDecayElapsedSec := 0.0;
            b_ChamberDeepVacuumRootsValveOpen := TRUE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
        END_IF;

        rDeepVacTimer_s := rDeepVacTimer_s + r_ScanDeltaSec;
        r_VacuumThrottleValveCommand_Pct := 100.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Deep evacuation pull down to < 0.80 mbar *)
                IF r_VotedChamberPressure_mbar <= r_RecipeDeepVacuumTarget_mbar THEN
                    (* Close vacuum valves for leak rate verification hold *)
                    b_ChamberDeepVacuumRootsValveOpen := FALSE;
                    r_VacuumThrottleValveCommand_Pct := 0.0;
                    rVacDecayInitialPress_mbar := r_VotedChamberPressure_mbar;
                    rVacDecayElapsedSec := 0.0;
                    n_SubSequenceStepIndex := 20;
                ELSIF rDeepVacTimer_s >= 40.0 THEN
                    bAlarm_DeepVacTimeout_HH := TRUE;
                    nFSM_ActiveState := 17; (* ABORTING *)
                END_IF;
            20: (* 5-Second Vacuum Decay Leak Rate Verification Hold *)
                rVacDecayHoldTimer_s := rVacDecayHoldTimer_s + r_ScanDeltaSec;
                rVacDecayElapsedSec := rVacDecayHoldTimer_s;
                IF rVacDecayHoldTimer_s >= 5.0 THEN
                    IF r_VacuumDecayRate_mbar_min <= 0.080 THEN
                        (* Leak test passed, proceed to vacuum electrolyte injection *)
                        nFSM_ActiveState := 8; (* VACUUM_ELECTROLYTE_INJECT *)
                    ELSE
                        (* Severe chamber or cell can seal leak *)
                        bAlarm_VacDecayLeak_HH := TRUE;
                        nFSM_ActiveState := 17; (* ABORTING *)
                    END_IF;
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 8: VACUUM_ELECTROLYTE_INJECT                                                                           *)
    (* ============================================================================================================ *)
    8:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rDosingExecutionTimer_s := 0.0;
            b_CellFillingActive := TRUE;
            b_ElectrolyteInjectionNozzleExtend := TRUE;
            b_ElectrolyteShutoffNeedleValveOpen := TRUE;
            rCoriolisIntegratedMass_g := 0.0;
        END_IF;

        rDosingExecutionTimer_s := rDosingExecutionTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 30.0; (* Gentle acoustic vibration assisting pore degassing during fill *)

        CASE n_SubSequenceStepIndex OF
            10: (* Fast primary bulk dosing ramp (Target: 30.0 g/s until 90% dose) *)
                r_DosingPumpSpeedCommand_gs := 32.0;
                IF r_CumulativeInjectedMass_g >= (r_RecipeTargetDoseMass_g * 0.90) THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Precision deceleration trickle dosing (Target: 6.0 g/s) *)
                r_DosingPumpSpeedCommand_gs := 6.5;
                IF r_CumulativeInjectedMass_g >= (r_RecipeTargetDoseMass_g - 0.25) THEN
                    (* Final micro-cutoff *)
                    r_DosingPumpSpeedCommand_gs := 0.0;
                    b_ElectrolyteShutoffNeedleValveOpen := FALSE;
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Snuff-back nozzle drip protection and nozzle retraction *)
                IF rDosingExecutionTimer_s >= (rDosingExecutionTimer_s + 0.50) OR r_CumulativeInjectedMass_g >= r_RecipeTargetDoseMass_g THEN
                    b_ElectrolyteInjectionNozzleExtend := FALSE;
                    b_CellFillingActive := FALSE;
                    nFSM_ActiveState := 9; (* PRESSURE_PULSE_N2_SOAK *)
                END_IF;
        END_CASE;

        (* Failsafe dosing timeout guard (max 35 s) *)
        IF rDosingExecutionTimer_s >= 35.0 THEN
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_CellFillingActive := FALSE;
            nFSM_ActiveState := 9; (* PRESSURE_PULSE_N2_SOAK *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 9: PRESSURE_PULSE_N2_SOAK                                                                              *)
    (* ============================================================================================================ *)
    9:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rN2SoakPulseTimer_s := 0.0;
            rN2PulseCycleCount := 0;
            b_N2PulsationSoakValveOpen := TRUE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
        END_IF;

        rN2SoakPulseTimer_s := rN2SoakPulseTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 60.0; (* Higher acoustic power assisting capillary imbibition *)

        CASE n_SubSequenceStepIndex OF
            10: (* Pressurize chamber with dry N2 up to 1800 mbar abs (+0.8 bar gauge) *)
                b_N2PulsationSoakValveOpen := TRUE;
                b_ChamberRoughingVacuumValveOpen := FALSE;
                r_VacuumThrottleValveCommand_Pct := 0.0;
                IF r_VotedChamberPressure_mbar >= 1750.0 OR rN2SoakPulseTimer_s >= 2.50 THEN
                    b_N2PulsationSoakValveOpen := FALSE;
                    rN2SoakPulseTimer_s := 0.0;
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Positive Pressure Soak Dwell Window (Capillary penetration) *)
                IF rN2SoakPulseTimer_s >= 3.0 THEN
                    rN2SoakPulseTimer_s := 0.0;
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Evacuate back to 20 mbar to expand and release trapped pore micro-bubbles *)
                b_ChamberRoughingVacuumValveOpen := TRUE;
                r_VacuumThrottleValveCommand_Pct := 100.0;
                IF r_VotedChamberPressure_mbar <= 25.0 OR rN2SoakPulseTimer_s >= 3.0 THEN
                    b_ChamberRoughingVacuumValveOpen := FALSE;
                    r_VacuumThrottleValveCommand_Pct := 0.0;
                    rN2PulseCycleCount := rN2PulseCycleCount + 1;
                    rN2SoakPulseTimer_s := 0.0;
                    IF rN2PulseCycleCount >= 3 THEN
                        (* Completed 3 N2 soak / vacuum pulsation cycles *)
                        nFSM_ActiveState := 10; (* ULTRASONIC_WETTING_DWELL *)
                    ELSE
                        (* Repeat next soak pulse cycle *)
                        n_SubSequenceStepIndex := 10;
                    END_IF;
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 10: ULTRASONIC_WETTING_DWELL                                                                           *)
    (* ============================================================================================================ *)
    10:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rUltrasonicWettingTimer_s := 0.0;
        END_IF;

        rUltrasonicWettingTimer_s := rUltrasonicWettingTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 80.0; (* Full acoustic interrogation power *)

        (* Evaluate in-situ acoustic wetting percentage *)
        IF r_VotedAcousticWetting_Pct >= r_RecipeWettingThreshold_Pct THEN
            (* Core electrode stack fully saturated *)
            bAlarm_WettingIncomplete_H := FALSE;
            nFSM_ActiveState := 11; (* CENTRIFUGAL_DEGAS_SPIN *)
        ELSIF rUltrasonicWettingTimer_s >= 12.0 THEN
            IF r_VotedAcousticWetting_Pct < 90.0 THEN
                (* Incomplete wetting timeout trip *)
                bAlarm_WettingTimeout_HH := TRUE;
                nFSM_ActiveState := 17; (* ABORTING *)
            ELSE
                (* Marginally acceptable wetting warning, proceed with spin *)
                bAlarm_WettingIncomplete_H := TRUE;
                nFSM_ActiveState := 11; (* CENTRIFUGAL_DEGAS_SPIN *)
            END_IF;
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 11: CENTRIFUGAL_DEGAS_SPIN                                                                             *)
    (* ============================================================================================================ *)
    11:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rCentrifugeSpinTimer_s := 0.0;
            b_AcousticTransducersClampExtend := FALSE; (* Retract transducers to clear centrifuge rotor clearance *)
        END_IF;

        rCentrifugeSpinTimer_s := rCentrifugeSpinTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 0.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Transducer retraction dwell *)
                IF rCentrifugeSpinTimer_s >= 0.80 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Accelerate planetary centrifuge rotor to 450 RPM *)
                r_CentrifugeSpeedDemand_RPM := r_RecipeCentrifugeTargetSpeed_RPM;
                IF r_CentrifugeRotorActualSpeed_RPM >= (r_RecipeCentrifugeTargetSpeed_RPM - 15.0) OR rCentrifugeSpinTimer_s >= 3.0 THEN
                    rCentrifugeSpinTimer_s := 0.0;
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Steady centrifugal bubble migration dwell under vacuum *)
                r_CentrifugeSpeedDemand_RPM := r_RecipeCentrifugeTargetSpeed_RPM;
                IF rCentrifugeSpinTimer_s >= 5.50 THEN
                    n_SubSequenceStepIndex := 40;
                END_IF;
            40: (* Decelerate rotor to 0 RPM *)
                r_CentrifugeSpeedDemand_RPM := 0.0;
                IF r_CentrifugeRotorActualSpeed_RPM <= 5.0 THEN
                    nFSM_ActiveState := 12; (* CHAMBER_VENT_GROSS_WEIGH *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 12: CHAMBER_VENT_GROSS_WEIGH                                                                           *)
    (* ============================================================================================================ *)
    12:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rChamberVentTimer_s := 0.0;
            b_ChamberN2VentValveOpen := TRUE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
        END_IF;

        rChamberVentTimer_s := rChamberVentTimer_s + r_ScanDeltaSec;
        r_CentrifugeSpeedDemand_RPM := 0.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Atmospheric backfill with dry N2 *)
                b_ChamberN2VentValveOpen := TRUE;
                IF r_VotedChamberPressure_mbar >= 980.0 OR rChamberVentTimer_s >= 2.50 THEN
                    b_ChamberN2VentValveOpen := FALSE;
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Acquire filled wet gross weight from analytical scale *)
                rCellGrossFilledWeight_g := rVotedScaleWeight_g;
                IF rChamberVentTimer_s >= 4.0 THEN
                    (* Calculate net injected mass *)
                    IF rCellGrossFilledWeight_g > rCellDryTareWeight_g THEN
                        r_VotedCellNetWeight_g := rCellGrossFilledWeight_g - rCellDryTareWeight_g;
                    ELSE
                        r_VotedCellNetWeight_g := 0.0;
                    END_IF;

                    (* Quality Gate Evaluation: Net Dosing Mass Tolerance Check *)
                    IF ABS(r_VotedCellNetWeight_g - r_RecipeTargetDoseMass_g) <= r_RecipeDoseTolerance_g THEN
                        b_CellQualityPassed_QG := TRUE;
                        b_CellQualityRejected_NG := FALSE;
                        nFSM_ActiveState := 13; (* RUBBER_BALL_PLUG_SEAL *)
                    ELSE
                        (* Out-of-tolerance net dosing mass *)
                        b_CellQualityPassed_QG := FALSE;
                        b_CellQualityRejected_NG := TRUE;
                        (* Skip ball plug press on defective cell to prevent wasted sealing and permit electrolyte recovery *)
                        nFSM_ActiveState := 14; (* CELL_OUTFEED_PASS *)
                    END_IF;
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 13: RUBBER_BALL_PLUG_SEAL                                                                              *)
    (* ============================================================================================================ *)
    13:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rBallSealPressTimer_s := 0.0;
            rBallSealPressPeakForce_N := 0.0;
            bBallSealForceValid := FALSE;
            b_BallPlugFeederColletAdvance := TRUE;
        END_IF;

        rBallSealPressTimer_s := rBallSealPressTimer_s + r_ScanDeltaSec;

        CASE n_SubSequenceStepIndex OF
            10: (* Feed and index rubber seal ball over injection port *)
                IF rBallSealPressTimer_s >= 0.80 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Servo press downward stroke driving ball plug into aluminum port bore *)
                r_BallSealPressVelocityDemand_mms := 22.0;
                r_BallSealPressForceLimit_N := 350.0;
                IF r_BallSealPressActualForce_N > rBallSealPressPeakForce_N THEN
                    rBallSealPressPeakForce_N := r_BallSealPressActualForce_N;
                END_IF;

                (* Verify completion at bottom dead center stroke position (s = 6.20 mm) *)
                IF r_BallSealPressActualPos_mm >= 6.10 OR rBallSealPressTimer_s >= 2.50 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Verify insertion force-displacement curve envelope *)
                IF rBallSealPressPeakForce_N >= 150.0 AND rBallSealPressPeakForce_N <= 350.0 THEN
                    bBallSealForceValid := TRUE;
                    bAlarm_BallSealForce_HH := FALSE;
                    bAlarm_BallSealForce_LL := FALSE;
                ELSIF rBallSealPressPeakForce_N > 350.0 THEN
                    bBallSealForceValid := FALSE;
                    bAlarm_BallSealForce_HH := TRUE; (* Over-force: Port deformation risk *)
                ELSE
                    bBallSealForceValid := FALSE;
                    bAlarm_BallSealForce_LL := TRUE; (* Under-force: Loose ball seal *)
                END_IF;

                (* Retract servo press vertical ram *)
                r_BallSealPressVelocityDemand_mms := -35.0;
                b_BallPlugFeederColletAdvance := FALSE;
                IF r_BallSealPressActualPos_mm <= 0.20 OR rBallSealPressTimer_s >= 4.0 THEN
                    r_BallSealPressVelocityDemand_mms := 0.0;
                    IF NOT bBallSealForceValid THEN
                        b_CellQualityPassed_QG := FALSE;
                        b_CellQualityRejected_NG := TRUE;
                    END_IF;
                    nFSM_ActiveState := 14; (* CELL_OUTFEED_PASS *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 14: CELL_OUTFEED_PASS                                                                                  *)
    (* ============================================================================================================ *)
    14:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rOutfeedPassTimer_s := 0.0;
            b_CellFillingCycleComplete := TRUE;
            b_PalletClampDeclampCommand := FALSE; (* Release pallet clamp *)
            n_TotalCellsProcessedCount := n_TotalCellsProcessedCount + 1;
            IF b_CellQualityRejected_NG THEN
                n_TotalCellsRejectedCount := n_TotalCellsRejectedCount + 1;
            END_IF;
        END_IF;

        rOutfeedPassTimer_s := rOutfeedPassTimer_s + r_ScanDeltaSec;

        (* Transfer cell pallet downstream *)
        IF rOutfeedPassTimer_s >= 2.50 THEN
            b_CellFillingCycleComplete := FALSE;
            nFSM_ActiveState := 4; (* IDLE: Ready for next prismatic cell *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 15: HOLDING / HELD / UNHOLDING                                                                         *)
    (* ============================================================================================================ *)
    15:
        (* Controlled temporary process hold on non-critical process advisory *)
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        b_ElectrolyteShutoffNeedleValveOpen := FALSE;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        IF b_MasterAlarmReset AND b_SystemEnable THEN
            nFSM_ActiveState := 4; (* Return to IDLE *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 16: SUSPENDED / SUSPENDING / UNSUSPENDING                                                              *)
    (* ============================================================================================================ *)
    16:
        (* Downstream buffer full pause: maintain cells under positive dry nitrogen atmosphere *)
        b_ElectrolyteShutoffNeedleValveOpen := FALSE;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;

        IF b_SystemEnable AND b_AutoModeActive THEN
            nFSM_ActiveState := 4; (* Return to IDLE *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 17: ABORTING / ABORTED                                                                                 *)
    (* ============================================================================================================ *)
    17:
        IF bStateFirstScan THEN
            rAbortingSequenceTimer_s := 0.0;
            b_StationEmergencyTripActive := TRUE;
            b_CellFillingActive := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := TRUE; (* Immediate dry N2 flood *)
            b_N2PulsationSoakValveOpen := FALSE;
            b_AcousticTransducersClampExtend := FALSE;
            b_BallPlugFeederColletAdvance := FALSE;
        END_IF;

        rAbortingSequenceTimer_s := rAbortingSequenceTimer_s + r_ScanDeltaSec;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_GloveboxPurgeBlowerCommand_Pct := 100.0; (* Full scrub emergency ventilation *)
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;
        r_BallSealPressVelocityDemand_mms := -40.0; (* Retract press ram *)

        (* Manual operator reset required to exit Aborted state *)
        IF b_MasterAlarmReset AND b_EmergencyStopDualChSafe AND b_SafetyEnclosureDoorsLocked THEN
            b_StationEmergencyTripActive := FALSE;
            bAlarm_DeepVacTimeout_HH := FALSE;
            bAlarm_VacDecayLeak_HH := FALSE;
            bAlarm_WettingTimeout_HH := FALSE;
            bAlarm_BallSealForce_HH := FALSE;
            bAlarm_BallSealForce_LL := FALSE;
            nFSM_ActiveState := 1; (* CLEARING *)
        END_IF;

END_CASE;
"""
    return code

if __name__ == '__main__':
    p5 = get_part5()
    print(f"Part 5 character length: {len(p5)}")
