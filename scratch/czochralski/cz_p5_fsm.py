"""
scratch/czochralski/cz_p5_fsm.py
Generates Phase 5: Deterministic 17-Stage PackML Finite State Machine with 12 unrolled crystal growth sub-phases.
PackML States:
  1: STOPPED, 2: STARTING, 3: IDLE, 4: SUSPENDING, 5: SUSPENDED, 6: UNSUSPENDING,
  7: HOLDING, 8: HELD, 9: UNHOLDING, 10: EXECUTE, 11: COMPLETING, 12: COMPLETE,
  13: ABORTING, 14: ABORTED, 15: CLEARING, 16: STOPPING, 17: RESETTING.
Inside EXECUTE (10), 12 Sequential Crystal Growth Phases:
  1: Chamber Roughing & Turbo Molecular Pump High Vacuum
  2: Poly-Silicon Melt-Down (1,420 C to 1,500 C)
  3: Temperature Stabilization Dwell & Soak
  4: Seed Crystal Dip & Wetting
  5: Dash Necking Dislocation Annihilation (3 mm dia)
  6: Crown / Shoulder Expansion to 300 mm
  7: Shoulder-to-Body Transition
  8: Main Body Steady-State Crystal Pulling (300 mm)
  9: Tail-Out Tapering & Thermal Separation
  10: Ingot Cooling in Upper Chamber
  11: Isolation Gate Valve Lock
  12: Ingot Unloading Handshake
"""

def generate_phase5_fsm() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 5: DETERMINISTIC 17-STAGE PACKML FSM WITH 12 UNROLLED CRYSTAL GROWTH SUB-PHASES")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("(* PackML State Dwell Timer Execution *)")
    lines.append("tPackMLStateDwellTimer(IN := (ePackMLStateCurrent = ePackMLStatePrevious), PT := timeStateDwellDuration);")
    lines.append("ePackMLStatePrevious := ePackMLStateCurrent;")
    lines.append("iPackMLState := ePackMLStateCurrent;")
    lines.append("")
    
    # PackML Master FSM
    lines.append("CASE ePackMLStateCurrent OF")
    
    # State 1: STOPPED
    lines.append("    1: (* --- 1: STOPPED --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        bProcessComplete  := FALSE;")
    lines.append("        bProcessAborted   := FALSE;")
    lines.append("        bSeedDriveBrakeRelease     := FALSE; (* Electromagnetic brake engaged *)")
    lines.append("        bCrucibleDriveBrakeRelease := FALSE; (* Electromagnetic brake engaged *)")
    lines.append("        bVacuumRoughingValveCmd    := FALSE;")
    lines.append("        bTurboMolecularPumpValveCmd:= FALSE;")
    lines.append("        rSeedLiftVelocityCmd_mm_h  := 0.0;")
    lines.append("        rCrucibleLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        rSeedRotationVelocityCmd_rpm  := 0.0;")
    lines.append("        rCrucibleRotationVelocityCmd_rpm := 0.0;")
    lines.append("        rHeaterPowerSetpoint_kW    := 0.0;")
    lines.append("        rCuspUpperCoilCurrentCmd_A := 0.0;")
    lines.append("        rCuspLowerCoilCurrentCmd_A := 0.0;")
    lines.append("        IF bMasterReset AND bSafetyLoopHealthy THEN")
    lines.append("            timeStateDwellDuration := T#1S;")
    lines.append("            ePackMLStateCurrent := 17; (* Transition to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 17: RESETTING
    lines.append("    17: (* --- 17: RESETTING --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        (* Initialize auxiliary systems, verify cooling water flow *)")
    lines.append("        IF bCoolingWaterFlowSwitchOk AND bArgonLowPressureSwitch THEN")
    lines.append("            IF tPackMLStateDwellTimer.Q THEN")
    lines.append("                timeStateDwellDuration := T#2S;")
    lines.append("                ePackMLStateCurrent := 3; (* Transition to IDLE *)")
    lines.append("            END_IF;")
    lines.append("        ELSE")
    lines.append("            ePackMLStateCurrent := 1; (* Abort reset back to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 3: IDLE
    lines.append("    3: (* --- 3: IDLE --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        bProcessComplete  := FALSE;")
    lines.append("        bProcessAborted   := FALSE;")
    lines.append("        IF bAutoModeSelected AND bMasterEnable AND bRecipeStartCommand AND bSafetyLoopHealthy THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 2; (* Transition to STARTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 2: STARTING
    lines.append("    2: (* --- 2: STARTING --- *)")
    lines.append("        bProcessExecuting := TRUE;")
    lines.append("        bSeedDriveBrakeRelease     := TRUE;")
    lines.append("        bCrucibleDriveBrakeRelease := TRUE;")
    lines.append("        (* Verify all sensor triads healthy and initial chamber vacuum *)")
    lines.append("        IF (iPyrometer_HealthyChannelCount >= 2) AND (iHeaterTC_HealthyChannelCount >= 2) AND (iVacuum_HealthyChannelCount >= 2) THEN")
    lines.append("            IF tPackMLStateDwellTimer.Q THEN")
    lines.append("                iCrystalPhaseCurrent := 1; (* Initialize to Crystal Growth Sub-Phase 1 *)")
    lines.append("                timeStateDwellDuration := T#5S;")
    lines.append("                ePackMLStateCurrent := 10; (* Transition to EXECUTE *)")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("")

    # State 10: EXECUTE (with 12 detailed crystal growth phases)
    lines.append("    10: (* --- 10: EXECUTE (PRODUCTION CRYSTAL PULLING AUTOMATION) --- *)")
    lines.append("        bProcessExecuting := TRUE;")
    lines.append("        iCrystalPullingPhase := iCrystalPhaseCurrent;")
    lines.append("        tCrystalPhaseDwellTimer(IN := (iCrystalPhaseCurrent = iCrystalPhasePrevious), PT := timePhaseDwellDuration);")
    lines.append("        iCrystalPhasePrevious := iCrystalPhaseCurrent;")
    lines.append("")
    lines.append("        (* 12-STAGE NESTED CRYSTAL GROWTH SUB-PHASE MACHINE *)")
    lines.append("        CASE iCrystalPhaseCurrent OF")
    
    # Sub-Phase 1: Vacuum Pumpdown & Argon Purge
    lines.append("            1: (* Sub-Phase 1: Chamber Roughing & Turbo Molecular Pump High Vacuum *)")
    lines.append("                bVacuumRoughingValveCmd     := TRUE;")
    lines.append("                bTurboMolecularPumpValveCmd := (rVotedChamberVacuum_mbar < 0.1);")
    lines.append("                rArgonMassFlowCmd_sccm      := 500.0; (* Base purge *)")
    lines.append("                rVacuumThrottleValvePos_pct := 100.0;")
    lines.append("                rHeaterPowerSetpoint_kW     := 50.0;  (* Bakeout warm-up *)")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 0.0;")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 0.0;")
    lines.append("                IF (rVotedChamberVacuum_mbar < 0.005) AND tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timePhaseDwellDuration := T#10S;")
    lines.append("                    iCrystalPhaseCurrent := 2; (* Advance to Melt-Down *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 2: Poly-Silicon Melt-Down
    lines.append("            2: (* Sub-Phase 2: Poly-Silicon Melt-Down 1,420 C *)")
    lines.append("                bVacuumRoughingValveCmd     := TRUE;")
    lines.append("                bTurboMolecularPumpValveCmd := TRUE;")
    lines.append("                rArgonMassFlowCmd_sccm      := 2500.0; (* Flush SiO volatile vapors *)")
    lines.append("                rVacuumThrottleValvePos_pct := 35.0;   (* Regulate furnace pressure to 15 mbar *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 1250.0; (* 1.25 MW high-power melting ramp *)")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 5.0; (* Slow melt rotation *)")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 0.0;")
    lines.append("                rCuspUpperCoilCurrentCmd_A  := 200.0;  (* 0.2 T melt stabilization *)")
    lines.append("                rCuspLowerCoilCurrentCmd_A  := 200.0;")
    lines.append("                IF (rVotedMeltSurfaceTemp_C >= 1445.0) AND (rVotedCrucibleWeight_kg > 50.0) AND tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timePhaseDwellDuration := T#15S;")
    lines.append("                    iCrystalPhaseCurrent := 3; (* Advance to Stabilization Dwell *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 3: Temperature Stabilization Dwell
    lines.append("            3: (* Sub-Phase 3: Temperature Stabilization Dwell & Superheat Soak *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 680.0;  (* Steady-state idle power *)")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 8.0;")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 15.0; (* Seed rod pre-rotation *)")
    lines.append("                rCuspUpperCoilCurrentCmd_A  := 400.0;  (* 0.4 T transverse damping *)")
    lines.append("                rCuspLowerCoilCurrentCmd_A  := 400.0;")
    lines.append("                IF (ABS(rVotedMeltSurfaceTemp_C - 1425.0) < 3.0) AND tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timePhaseDwellDuration := T#10S;")
    lines.append("                    iCrystalPhaseCurrent := 4; (* Advance to Seed Dip *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 4: Seed Crystal Dip & Wetting
    lines.append("            4: (* Sub-Phase 4: Seed Crystal Dip & Thermal Wetting *)")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 10.0;")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 18.0; (* Counter-rotation *)")
    lines.append("                rSeedLiftVelocityCmd_mm_h   := -120.0; (* Lower seed towards melt *)")
    lines.append("                (* Detect meniscus contact via optical pyrometer brightness surge or load cell tension *)")
    lines.append("                IF (rMeniscusHeightOptical_mm > 1.5) OR (rVotedMeltSurfaceTemp_C < 1422.0) THEN")
    lines.append("                    rSeedLiftVelocityCmd_mm_h := 0.0; (* Halt seed lowering *)")
    lines.append("                    IF tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                        timePhaseDwellDuration := T#15S;")
    lines.append("                        iCrystalPhaseCurrent := 5; (* Advance to Dash Necking *)")
    lines.append("                    END_IF;")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 5: Dash Necking Dislocation Annihilation
    lines.append("            5: (* Sub-Phase 5: Dash Necking 3 mm Diameter Dislocation Filter *)")
    lines.append("                (* Pull rapidly at 350-450 mm/h to neck down crystal diameter to ~3 mm *)")
    lines.append("                (* Propagates dislocations out to crystal surface along {111} slip planes *)")
    lines.append("                rRecipeTargetDiameter_mm    := 3.2;   (* Neck target diameter [mm] *)")
    lines.append("                rRecipeTargetPullSpeed_mm_h := 380.0; (* Fast pull rate [mm/h] *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 675.0;")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 12.0;")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 20.0;")
    lines.append("                IF (rCurrentIngotLength_mm >= rRecipeNeckLengthTarget_mm) AND (rEstimatedDiameter_mm <= 4.0) THEN")
    lines.append("                    timePhaseDwellDuration := T#10S;")
    lines.append("                    iCrystalPhaseCurrent := 6; (* Advance to Crown / Shoulder Expansion *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 6: Crown / Shoulder Expansion to 300 mm
    lines.append("            6: (* Sub-Phase 6: Crown / Shoulder Expansion to 300 mm *)")
    lines.append("                (* Decelerate pull velocity and trim heater power to flare crystal out to 305 mm *)")
    lines.append("                rRecipeTargetDiameter_mm    := 305.0; (* Slight oversize for machining grind *)")
    lines.append("                rRecipeTargetPullSpeed_mm_h := 45.0;  (* Slow pull rate for radial growth *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 655.0; (* Lower power to encourage crystallization *)")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 10.0;")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 16.0;")
    lines.append("                IF (rEstimatedDiameter_mm >= 298.0) AND tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timePhaseDwellDuration := T#10S;")
    lines.append("                    iCrystalPhaseCurrent := 7; (* Advance to Shoulder-to-Body Transition *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 7: Shoulder-to-Body Transition
    lines.append("            7: (* Sub-Phase 7: Shoulder-to-Body Roll-Over Transition *)")
    lines.append("                (* Smooth fillet knee transition from conical shoulder to vertical cylinder *)")
    lines.append("                rRecipeTargetDiameter_mm    := 300.0; (* Target 12-inch body diameter [mm] *)")
    lines.append("                rRecipeTargetPullSpeed_mm_h := 70.0;  (* Ramp pull speed towards steady state *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 662.0;")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 8.0;")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 14.0;")
    lines.append("                IF (ABS(rEstimatedDiameter_mm - 300.0) < 1.0) AND tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timePhaseDwellDuration := T#20S;")
    lines.append("                    iCrystalPhaseCurrent := 8; (* Advance to Main Body Pulling *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 8: Main Body Steady-State Crystal Pulling
    lines.append("            8: (* Sub-Phase 8: Main Body Steady-State Crystal Pulling *)")
    lines.append("                (* Maintain tight diameter regulation 300.0 +/- 0.2 mm, Voronkov v/Gs control, Oi control *)")
    lines.append("                rRecipeTargetDiameter_mm    := 300.0;")
    lines.append("                rRecipeTargetPullSpeed_mm_h := 85.0;  (* Nominal crystal growth pull velocity *)")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 8.5;")
    lines.append("                rSeedRotationVelocityCmd_rpm   := 12.0;")
    lines.append("                rCuspUpperCoilCurrentCmd_A  := 550.0; (* High magnetic damping for turbulent suppression *)")
    lines.append("                rCuspLowerCoilCurrentCmd_A  := 550.0;")
    lines.append("                IF (rCurrentIngotLength_mm >= rRecipeTargetBodyLength_mm) OR (rRemainingSiliconMelt_kg < 25.0) THEN")
    lines.append("                    timePhaseDwellDuration := T#15S;")
    lines.append("                    iCrystalPhaseCurrent := 9; (* Advance to Tail-Out Tapering *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 9: Tail-Out Tapering & Thermal Separation
    lines.append("            9: (* Sub-Phase 9: Tail-Out Tapering & Thermal Separation *)")
    lines.append("                (* Accelerate pull velocity and increase power to smoothly taper diameter to zero *)")
    lines.append("                (* Prevents thermal shock slip dislocations from propagating back into ingot body *)")
    lines.append("                rRecipeTargetDiameter_mm    := 10.0;")
    lines.append("                rRecipeTargetPullSpeed_mm_h := 220.0; (* Accelerated pull *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 720.0; (* Higher power to detach meniscus *)")
    lines.append("                IF (rEstimatedDiameter_mm <= 15.0) OR (rMeniscusHeightOptical_mm < 0.5) THEN")
    lines.append("                    rSeedLiftVelocityCmd_mm_h := 300.0; (* Rapid lift to separate crystal from melt *)")
    lines.append("                    IF tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                        timePhaseDwellDuration := T#20S;")
    lines.append("                        iCrystalPhaseCurrent := 10; (* Advance to Ingot Cooling *)")
    lines.append("                    END_IF;")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 10: Ingot Cooling in Upper Chamber
    lines.append("            10: (* Sub-Phase 10: Ingot Cooling in Upper Receiving Chamber *)")
    lines.append("                rHeaterPowerSetpoint_kW     := 150.0; (* Ramp down main furnace heater *)")
    lines.append("                rSeedLiftVelocityCmd_mm_h   := 500.0; (* Fast lift crystal into upper chamber *)")
    lines.append("                rSeedRotationVelocityCmd_rpm:= 2.0;   (* Slow rotation for symmetric radiation cooling *)")
    lines.append("                rCrucibleRotationVelocityCmd_rpm := 0.0;")
    lines.append("                rCuspUpperCoilCurrentCmd_A  := 0.0;")
    lines.append("                rCuspLowerCoilCurrentCmd_A  := 0.0;")
    lines.append("                IF (rVotedSeedPosition_mm >= 2800.0) AND tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timePhaseDwellDuration := T#10S;")
    lines.append("                    iCrystalPhaseCurrent := 11; (* Advance to Gate Valve Lock *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 11: Isolation Gate Valve Lock
    lines.append("            11: (* Sub-Phase 11: Isolation Gate Valve Lock & Vacuum Sealing *)")
    lines.append("                rSeedLiftVelocityCmd_mm_h   := 0.0;")
    lines.append("                rSeedRotationVelocityCmd_rpm:= 0.0;")
    lines.append("                bIsolationGateValveCmd      := FALSE; (* Close isolation gate valve *)")
    lines.append("                IF bUpperChamberInterlockChA AND bUpperChamberInterlockChB THEN")
    lines.append("                    IF tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                        timePhaseDwellDuration := T#10S;")
    lines.append("                        iCrystalPhaseCurrent := 12; (* Advance to Unloading Handshake *)")
    lines.append("                    END_IF;")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-Phase 12: Ingot Unloading Handshake
    lines.append("            12: (* Sub-Phase 12: Ingot Unloading Handshake with Overhead Crane *)")
    lines.append("                bProcessComplete := TRUE;")
    lines.append("                IF tCrystalPhaseDwellTimer.Q THEN")
    lines.append("                    timeStateDwellDuration := T#5S;")
    lines.append("                    ePackMLStateCurrent := 11; (* Transition to COMPLETING *)")
    lines.append("                END_IF;")
    lines.append("        END_CASE;")
    lines.append("")
    lines.append("        (* Abort Guard inside EXECUTE *)")
    lines.append("        IF bRecipeAbortCommand OR (NOT bSafetyLoopHealthy) OR bAlarm_MeltTempRunaway_HH_Active OR bAlarm_CoolingFlowLoss_LL_Active THEN")
    lines.append("            ePackMLStateCurrent := 13; (* Transition to ABORTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 11: COMPLETING
    lines.append("    11: (* --- 11: COMPLETING --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        bProcessComplete  := TRUE;")
    lines.append("        rHeaterPowerSetpoint_kW := 0.0;")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 12; (* Transition to COMPLETE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 12: COMPLETE
    lines.append("    12: (* --- 12: COMPLETE --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        bProcessComplete  := TRUE;")
    lines.append("        IF bMasterReset THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 17; (* Transition to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 4: SUSPENDING
    lines.append("    4: (* --- 4: SUSPENDING --- *)")
    lines.append("        rSeedLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            ePackMLStateCurrent := 5; (* Transition to SUSPENDED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 5: SUSPENDED
    lines.append("    5: (* --- 5: SUSPENDED --- *)")
    lines.append("        rSeedLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        IF bMasterReset AND bSafetyLoopHealthy THEN")
    lines.append("            ePackMLStateCurrent := 6; (* Transition to UNSUSPENDING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 6: UNSUSPENDING
    lines.append("    6: (* --- 6: UNSUSPENDING --- *)")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            ePackMLStateCurrent := 10; (* Return to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 7: HOLDING
    lines.append("    7: (* --- 7: HOLDING --- *)")
    lines.append("        rSeedLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            ePackMLStateCurrent := 8; (* Transition to HELD *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 8: HELD
    lines.append("    8: (* --- 8: HELD --- *)")
    lines.append("        rSeedLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        IF bRecipeStartCommand THEN")
    lines.append("            ePackMLStateCurrent := 9; (* Transition to UNHOLDING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 9: UNHOLDING
    lines.append("    9: (* --- 9: UNHOLDING --- *)")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            ePackMLStateCurrent := 10; (* Return to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 13: ABORTING
    lines.append("    13: (* --- 13: ABORTING --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        bProcessAborted   := TRUE;")
    lines.append("        rHeaterPowerSetpoint_kW := 0.0;")
    lines.append("        rSeedLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        rCrucibleLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        rSeedRotationVelocityCmd_rpm := 0.0;")
    lines.append("        rCrucibleRotationVelocityCmd_rpm := 0.0;")
    lines.append("        bHeaterCrowbarShuntActive := TRUE;")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 14; (* Transition to ABORTED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 14: ABORTED
    lines.append("    14: (* --- 14: ABORTED --- *)")
    lines.append("        bProcessExecuting := FALSE;")
    lines.append("        bProcessAborted   := TRUE;")
    lines.append("        IF bMasterReset AND bSafetyLoopHealthy THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 15; (* Transition to CLEARING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 15: CLEARING
    lines.append("    15: (* --- 15: CLEARING --- *)")
    lines.append("        bHeaterCrowbarShuntActive := FALSE;")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 1; (* Transition to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 16: STOPPING
    lines.append("    16: (* --- 16: STOPPING --- *)")
    lines.append("        rSeedLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        rCrucibleLiftVelocityCmd_mm_h := 0.0;")
    lines.append("        IF tPackMLStateDwellTimer.Q THEN")
    lines.append("            timeStateDwellDuration := T#2S;")
    lines.append("            ePackMLStateCurrent := 1; (* Transition to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("END_CASE;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5_fsm()
    print(f"Generated Phase 5 FSM: {len(code):,} characters, {len(code.splitlines())} lines.")
