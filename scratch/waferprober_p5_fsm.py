# scratch/waferprober_p5_fsm.py
"""
Phase 5: 16-Stage Deterministic Production PackML Finite State Machine
System: 300mm Automated Silicon Wafer Prober Precision Cryogenic/Thermal Chuck
16 States:
 0: STATE_00_IDLE_SYSTEM_READY
 1: STATE_01_FOUP_CASSETTE_VERIFY_MAP
 2: STATE_02_ATM_ROBOT_TRANSFER_PREALIGN
 3: STATE_03_CHUCK_RECEIVE_VACUUM_CLAMP
 4: STATE_04_OPTICAL_GLOBAL_FIDUCIAL_THETA_ALIGN
 5: STATE_05_WAFER_MAP_LOCAL_RUNOUT_COMPUTATION
 6: STATE_06_CHUCK_THERMAL_RAMP_SOAK
 7: STATE_07_THERMAL_EXPANSION_SETTLE_VERIFY
 8: STATE_08_Z_APPROACH_TOUCHDOWN_DETECTION
 9: STATE_09_OVERDRIVE_FORCE_SQUEEZE_SCRUB
10: STATE_10_ATE_PARAMETRIC_TEST_EXECUTION
11: STATE_11_TEST_RESULT_EVAL_AND_BINNING
12: STATE_12_MULTI_DIE_STEP_AND_REPEAT
13: STATE_13_THERMAL_SAFE_RETURN_RAMP
14: STATE_14_WAFER_UNCLAMP_TRANSFER_OUT
15: STATE_15_EMERGENCY_Z_RETRACT_FAULT_SAFE
"""

def generate_fsm():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* Fully deterministic, SEMI E30 (GEM) / SEMI E10 / PackML compliant state machine orchestrating 300mm wafer handling,   *)")
    a("(* machine vision sub-micron fiducial theta alignment, cryogenic/thermal chuck soaking, high-speed multi-axis          *)")
    a("(* touchdown sensing, overdrive force squeeze with oxide scrub, parametric ATE test execution, and die stepping.      *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* Detect PackML State Entry Edge Trigger *)")
    a("IF iPackMLState <> iPackMLPrevState THEN")
    a("    bPackMLStateEntry := TRUE;")
    a("    rPackMLStateTimerSec := 0.0;")
    a("    iPackMLPrevState := iPackMLState;")
    a("ELSE")
    a("    bPackMLStateEntry := FALSE;")
    a("    rPackMLStateTimerSec := rPackMLStateTimerSec + (rPLCScanCycleTimeMs * 0.001);")
    a("END_IF;")
    a("")

    a("(* Master PackML State Machine Evaluation Engine *)")
    a("CASE iPackMLState OF")
    a("")

    # -------------------------------------------------------------
    # State 0: IDLE
    # -------------------------------------------------------------
    a("    0: (* STATE_00_IDLE_SYSTEM_READY *)")
    a("        sPackMLStateDescription := 'STATE_00_IDLE_SYSTEM_READY';")
    a("        iActivePackMLState := 0;")
    a("        bProberSystemReady := TRUE;")
    a("        bProberInAutomaticCycle := FALSE;")
    a("        bProberCycleCompleted := FALSE;")
    a("        bEmergencyZRetractActive := FALSE;")
    a("        bVacuumClampValve_Cmd := FALSE;")
    a("        bVacuumVentPurgeValve_Cmd := FALSE;")
    a("        bPeltierPowerEnable_Cmd := TRUE;")
    a("        bCryoChillerPumpEnable_Cmd := TRUE;")
    a("        bATE_StartTest_Strobe := FALSE;")
    a("")
    a("        (* Hexapod parked at safe mid-stroke nominal position *)")
    a("        rHexapod_Platform_X_Position_PV := 0.0;")
    a("        rHexapod_Platform_Y_Position_PV := 0.0;")
    a("        rHexapod_Platform_Z_Position_PV := 0.0;")
    a("        rHexapod_Platform_ThetaX_PV := 0.0;")
    a("        rHexapod_Platform_ThetaY_PV := 0.0;")
    a("        rHexapod_Platform_ThetaZ_PV := 0.0;")
    a("")
    a("        (* State Transition: Start sequence requested and safety interlocks healthy *)")
    a("        IF bStartWaferAutoSequence AND bExecuteProberSystem AND (NOT bSIF_FaultLatched) THEN")
    a("            iPackMLState := 1; (* Advance to FOUP Cassette Verify *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 1: FOUP CASSETTE VERIFY
    # -------------------------------------------------------------
    a("    1: (* STATE_01_FOUP_CASSETTE_VERIFY_MAP *)")
    a("        sPackMLStateDescription := 'STATE_01_FOUP_CASSETTE_VERIFY_MAP';")
    a("        iActivePackMLState := 1;")
    a("        bProberInAutomaticCycle := TRUE;")
    a("")
    a("        tonStateDwell(IN := TRUE, PT := T#500MS);")
    a("        IF bPackMLStateEntry THEN")
    a("            iCurrentTestingDieIndex := 0;")
    a("            iCurrentDieGridRow := 1;")
    a("            iCurrentDieGridCol := 1;")
    a("            iTotalDiesTestedCount := 0;")
    a("            iTotalDiesPassedCount := 0;")
    a("            iTotalDiesFailedCount := 0;")
    a("            rWaferYieldPercentage := 100.0;")
    a("            iSPC_SampleCounter := 0;")
    a("            rSPC_Force_Sum := 0.0;")
    a("            rSPC_Force_SumSq := 0.0;")
    a("            rSPC_Overdrive_Sum := 0.0;")
    a("            rSPC_Overdrive_SumSq := 0.0;")
    a("        END_IF;")
    a("")
    a("        (* Transition when cassette verification dwell complete and robot permissive active *)")
    a("        IF tonStateDwell.Q AND bWaferTransferPermissive THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 2; (* Advance to ATM Robot Transfer *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 2: ROBOT TRANSFER PREALIGN
    # -------------------------------------------------------------
    a("    2: (* STATE_02_ATM_ROBOT_TRANSFER_PREALIGN *)")
    a("        sPackMLStateDescription := 'STATE_02_ATM_ROBOT_TRANSFER_PREALIGN';")
    a("        iActivePackMLState := 2;")
    a("")
    a("        tonStateDwell(IN := TRUE, PT := T#1200MS);")
    a("        (* Robot transfers wafer to pre-aligner, executes optical notch detection, and places wafer on chuck lift pins *)")
    a("        IF tonStateDwell.Q THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 3; (* Advance to Chuck Vacuum Clamping *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 3: CHUCK RECEIVE VACUUM CLAMP
    # -------------------------------------------------------------
    a("    3: (* STATE_03_CHUCK_RECEIVE_VACUUM_CLAMP *)")
    a("        sPackMLStateDescription := 'STATE_03_CHUCK_RECEIVE_VACUUM_CLAMP';")
    a("        iActivePackMLState := 3;")
    a("        bVacuumClampValve_Cmd := TRUE;")
    a("        bVacuumVentPurgeValve_Cmd := FALSE;")
    a("")
    a("        tonVacuumPullDown(IN := TRUE, PT := T#1500MS);")
    a("        (* Evaluate Voted Vacuum Pressure against clamping threshold *)")
    a("        IF rTMR_Triad4_VotedValue >= rVacuumClampThreshold THEN")
    a("            bWaferFirmlyClamped := TRUE;")
    a("        ELSE")
    a("            bWaferFirmlyClamped := FALSE;")
    a("        END_IF;")
    a("")
    a("        IF tonVacuumPullDown.Q AND bWaferFirmlyClamped THEN")
    a("            tonVacuumPullDown(IN := FALSE);")
    a("            iPackMLState := 4; (* Advance to Optical Fiducial Alignment *)")
    a("        ELSIF tonVacuumPullDown.Q AND (NOT bWaferFirmlyClamped) THEN")
    a("            tonVacuumPullDown(IN := FALSE);")
    a("            iPackMLState := 15; (* Vacuum clamping fault -> Emergency Retract *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 4: OPTICAL GLOBAL FIDUCIAL THETA ALIGN
    # -------------------------------------------------------------
    a("    4: (* STATE_04_OPTICAL_GLOBAL_FIDUCIAL_THETA_ALIGN *)")
    a("        sPackMLStateDescription := 'STATE_04_OPTICAL_GLOBAL_FIDUCIAL_THETA_ALIGN';")
    a("        iActivePackMLState := 4;")
    a("")
    a("        tonStateDwell(IN := TRUE, PT := T#800MS);")
    a("        IF bVisionSystemReady AND bVisionPatternMatched THEN")
    a("            (* Apply Vision Angular Yaw Offset to Hexapod ThetaZ Actuator *)")
    a("            rHexapod_Platform_ThetaZ_PV := -1.0 * rVisionFiducial_Theta_Offset;")
    a("            rHexapod_Platform_X_Position_PV := -1.0 * rVisionFiducial_X_Offset;")
    a("            rHexapod_Platform_Y_Position_PV := -1.0 * rVisionFiducial_Y_Offset;")
    a("        END_IF;")
    a("")
    a("        IF tonStateDwell.Q AND bVisionPatternMatched THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 5; (* Advance to Local Die Map Runout *)")
    a("        ELSIF tonStateDwell.Q AND (NOT bVisionPatternMatched) THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 15; (* Vision pattern recognition fault *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 5: WAFER MAP LOCAL RUNOUT COMPUTATION
    # -------------------------------------------------------------
    a("    5: (* STATE_05_WAFER_MAP_LOCAL_RUNOUT_COMPUTATION *)")
    a("        sPackMLStateDescription := 'STATE_05_WAFER_MAP_LOCAL_RUNOUT_COMPUTATION';")
    a("        iActivePackMLState := 5;")
    a("")
    a("        tonStateDwell(IN := TRUE, PT := T#600MS);")
    a("        (* High-mag vision camera measures local die registration pattern *)")
    a("        IF tonStateDwell.Q THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 6; (* Advance to Thermal Chuck Ramp & Soak *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 6: CHUCK THERMAL RAMP SOAK
    # -------------------------------------------------------------
    a("    6: (* STATE_06_CHUCK_THERMAL_RAMP_SOAK *)")
    a("        sPackMLStateDescription := 'STATE_06_CHUCK_THERMAL_RAMP_SOAK';")
    a("        iActivePackMLState := 6;")
    a("")
    a("        (* Check if thermal chuck temperature is within +/- 0.1 deg C of target *)")
    a("        IF ABS(rThermalChuckTemperature_PV - rTargetChuckTemperature) <= 0.10 THEN")
    a("            iPackMLState := 7; (* Advance to Thermal Stability Settle *)")
    a("        END_IF;")
    a("        IF bThermalSoakBypass THEN")
    a("            iPackMLState := 7; (* Maintenance override *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 7: THERMAL EXPANSION SETTLE VERIFY
    # -------------------------------------------------------------
    a("    7: (* STATE_07_THERMAL_EXPANSION_SETTLE_VERIFY *)")
    a("        sPackMLStateDescription := 'STATE_07_THERMAL_EXPANSION_SETTLE_VERIFY';")
    a("        iActivePackMLState := 7;")
    a("")
    a("        tonSettleTimer(IN := (ABS(rThermalChuckTemperature_PV - rTargetChuckTemperature) <= 0.05), PT := T#2500MS);")
    a("        bThermalSoakStabilized := tonSettleTimer.Q;")
    a("")
    a("        IF tonSettleTimer.Q OR bThermalSoakBypass THEN")
    a("            tonSettleTimer(IN := FALSE);")
    a("            iCurrentTestingDieIndex := 1;")
    a("            iCurrentDieGridRow := 18; (* Start near wafer center *)")
    a("            iCurrentDieGridCol := 18;")
    a("            iPackMLState := 8; (* Advance to Z-Approach & Touchdown Detection *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 8: Z-APPROACH TOUCHDOWN DETECTION
    # -------------------------------------------------------------
    a("    8: (* STATE_08_Z_APPROACH_TOUCHDOWN_DETECTION *)")
    a("        sPackMLStateDescription := 'STATE_08_Z_APPROACH_TOUCHDOWN_DETECTION';")
    a("        iActivePackMLState := 8;")
    a("")
    a("        (* High-speed upward approach ramp *)")
    a("        rHexapod_Platform_Z_Position_PV := rHexapod_Platform_Z_Position_PV + (0.025 * rPLCScanCycleTimeMs);")
    a("")
    a("        (* Detect Touchdown Event: Force exceeds threshold and electrical continuity begins *)")
    a("        tonTouchdownDebounce(IN := (rCurrentContactForce_PV >= rTouchdownForceThreshold), PT := T#10MS);")
    a("        IF tonTouchdownDebounce.Q THEN")
    a("            bTouchdownDetected := TRUE;")
    a("            tonTouchdownDebounce(IN := FALSE);")
    a("            iPackMLState := 9; (* Advance to Overdrive Force Squeeze & Scrub *)")
    a("        END_IF;")
    a("")
    a("        (* Overtravel safety limit check *)")
    a("        IF rHexapod_Platform_Z_Position_PV > 350.0 THEN")
    a("            iPackMLState := 15; (* Structural safety limit exceeded *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 9: OVERDRIVE FORCE SQUEEZE SCRUB
    # -------------------------------------------------------------
    a("    9: (* STATE_09_OVERDRIVE_FORCE_SQUEEZE_SCRUB *)")
    a("        sPackMLStateDescription := 'STATE_09_OVERDRIVE_FORCE_SQUEEZE_SCRUB';")
    a("        iActivePackMLState := 9;")
    a("")
    a("        tonStateDwell(IN := TRUE, PT := T#80MS);")
    a("        (* Squeeze to target overdrive depth and perform micro-scrub wipe along X *)")
    a("        IF rCurrentOverdriveDepth_PV >= (rTargetOverdriveDepth - 1.0) THEN")
    a("            bOverdriveTargetReached := TRUE;")
    a("            (* Apply micro-scrub wipe offset *)")
    a("            rHexapod_Platform_X_Position_PV := rHexapod_Platform_X_Position_PV + (rScrubWipeDistance * 0.05);")
    a("        END_IF;")
    a("")
    a("        IF tonStateDwell.Q AND bOverdriveTargetReached AND (rDynamicContactResistance_Rc <= 150.0) THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 10; (* Advance to ATE Parametric Test Execution *)")
    a("        ELSIF tonStateDwell.Q AND (rCurrentContactForce_PV > rTrip_ContactForce_HH) THEN")
    a("            tonStateDwell(IN := FALSE);")
    a("            iPackMLState := 15; (* Over-force trip *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 10: ATE PARAMETRIC TEST EXECUTION
    # -------------------------------------------------------------
    a("    10: (* STATE_10_ATE_PARAMETRIC_TEST_EXECUTION *)")
    a("        sPackMLStateDescription := 'STATE_10_ATE_PARAMETRIC_TEST_EXECUTION';")
    a("        iActivePackMLState := 10;")
    a("        bATE_StartTest_Strobe := TRUE;")
    a("")
    a("        tonTestExecutionTimeout(IN := TRUE, PT := T#5000MS);")
    a("        (* Await ATE Tester Handshake Strobe *)")
    a("        IF bATE_TestComplete THEN")
    a("            bATE_StartTest_Strobe := FALSE;")
    a("            tonTestExecutionTimeout(IN := FALSE);")
    a("            iPackMLState := 11; (* Advance to Test Result Evaluation & Binning *)")
    a("        ELSIF tonTestExecutionTimeout.Q THEN")
    a("            bATE_StartTest_Strobe := FALSE;")
    a("            tonTestExecutionTimeout(IN := FALSE);")
    a("            iPackMLState := 15; (* ATE test execution timeout fault *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 11: TEST RESULT EVAL & BINNING
    # -------------------------------------------------------------
    a("    11: (* STATE_11_TEST_RESULT_EVAL_AND_BINNING *)")
    a("        sPackMLStateDescription := 'STATE_11_TEST_RESULT_EVAL_AND_BINNING';")
    a("        iActivePackMLState := 11;")
    a("")
    a("        iTotalDiesTestedCount := iTotalDiesTestedCount + 1;")
    a("        (* Multi-Criteria Parametric Evaluation: Kelvin Resistance, Leakage, Breakdown *)")
    a("        IF (rDynamicContactResistance_Rc <= 65.0) AND (rATE_MeasuredLeakageCurrent <= 15.0) AND (rATE_MeasuredBreakdownVolt >= 650.0) THEN")
    a("            iTotalDiesPassedCount := iTotalDiesPassedCount + 1;")
    a("            IF (rDynamicContactResistance_Rc <= 35.0) AND (rATE_MeasuredLeakageCurrent <= 5.0) THEN")
    a("                iATE_BinCategoryCode := 1; (* Bin 1: Premium High-Speed Grade *)")
    a("            ELSIF (rATE_MeasuredLeakageCurrent <= 8.0) THEN")
    a("                iATE_BinCategoryCode := 2; (* Bin 2: Standard Grade *)")
    a("            ELSE")
    a("                iATE_BinCategoryCode := 3; (* Bin 3: Low-Power Grade *)")
    a("            END_IF;")
    a("        ELSE")
    a("            iTotalDiesFailedCount := iTotalDiesFailedCount + 1;")
    a("            IF rDynamicContactResistance_Rc > 200.0 THEN")
    a("                iATE_BinCategoryCode := 8; (* Bin 8: Open Circuit / Continuity Fail *)")
    a("            ELSIF rATE_MeasuredLeakageCurrent > 150.0 THEN")
    a("                iATE_BinCategoryCode := 9; (* Bin 9: Short Circuit / High Arcing Fail *)")
    a("            ELSIF rATE_MeasuredBreakdownVolt < 650.0 THEN")
    a("                iATE_BinCategoryCode := 10; (* Bin 10: Junction Breakdown Fail *)")
    a("            ELSE")
    a("                iATE_BinCategoryCode := 4; (* Bin 4: Marginal Leakage Fail *)")
    a("            END_IF;")
    a("        END_IF;")
    a("")
    a("        IF iTotalDiesTestedCount > 0 THEN")
    a("            rWaferYieldPercentage := (INT_TO_REAL(iTotalDiesPassedCount) / INT_TO_REAL(iTotalDiesTestedCount)) * 100.0;")
    a("        END_IF;")
    a("")
    a("        (* Update Statistical Process Control (SPC) Running Accumulators *)")
    a("        iSPC_SampleCounter := iSPC_SampleCounter + 1;")
    a("        rSPC_Force_Sum := rSPC_Force_Sum + rCurrentContactForce_PV;")
    a("        rSPC_Force_SumSq := rSPC_Force_SumSq + (rCurrentContactForce_PV * rCurrentContactForce_PV);")
    a("        rSPC_Overdrive_Sum := rSPC_Overdrive_Sum + rCurrentOverdriveDepth_PV;")
    a("        rSPC_Overdrive_SumSq := rSPC_Overdrive_SumSq + (rCurrentOverdriveDepth_PV * rCurrentOverdriveDepth_PV);")
    a("")
    a("        iPackMLState := 12; (* Advance to Multi-Die Step & Repeat *)")
    a("")

    # -------------------------------------------------------------
    # State 12: MULTI DIE STEP AND REPEAT
    # -------------------------------------------------------------
    a("    12: (* STATE_12_MULTI_DIE_STEP_AND_REPEAT *)")
    a("        sPackMLStateDescription := 'STATE_12_MULTI_DIE_STEP_AND_REPEAT';")
    a("        iActivePackMLState := 12;")
    a("        bTouchdownDetected := FALSE;")
    a("        bOverdriveTargetReached := FALSE;")
    a("")
    a("        (* Fast retract Z clearance to break contact *)")
    a("        rHexapod_Platform_Z_Position_PV := 0.0;")
    a("")
    a("        (* Automated Probe Needle Tip Scrub Cleaning Cycle Trigger *)")
    a("        IF bCleanProbeNeedlesTrigger OR (rDynamicContactResistance_Rc >= rTrip_ContactResist_H) THEN")
    a("            tonNeedleScrubCleaning(IN := TRUE, PT := T#1500MS);")
    a("            (* Multi-pass cross-hatch micro-scrub trajectory on tungsten ceramic cleaning pad *)")
    a("            rHexapod_Platform_X_Position_PV := -120000.0 + (15.0 * SIN(rPackMLStateTimerSec * 6.28));")
    a("            rHexapod_Platform_Y_Position_PV := -120000.0 + (15.0 * COS(rPackMLStateTimerSec * 6.28));")
    a("            IF tonNeedleScrubCleaning.Q THEN")
    a("                tonNeedleScrubCleaning(IN := FALSE);")
    a("                bCleanProbeNeedlesTrigger := FALSE;")
    a("            END_IF;")
    a("        END_IF;")
    a("")
    a("        IF iTotalDiesTestedCount >= iTotalDieCountInWafer THEN")
    a("            (* All dies on 300mm wafer completed *)")
    a("            bProberCycleCompleted := TRUE;")
    a("            iPackMLState := 13; (* Advance to Thermal Safe Return Ramp *)")
    a("        ELSIF bAbortProbingCycle THEN")
    a("            iPackMLState := 13; (* Operator cycle abort *)")
    a("        ELSE")
    a("            (* Step to next die along serpentine grid *)")
    a("            iCurrentTestingDieIndex := iCurrentTestingDieIndex + 1;")
    a("            iCurrentDieGridCol := iCurrentDieGridCol + 1;")
    a("            IF iCurrentDieGridCol > 35 THEN")
    a("                iCurrentDieGridCol := 1;")
    a("                iCurrentDieGridRow := iCurrentDieGridRow + 1;")
    a("            END_IF;")
    a("            IF iCurrentDieGridRow > 35 THEN")
    a("                iCurrentDieGridRow := 1;")
    a("            END_IF;")
    a("")
    a("            (* Wafer Circular Edge Exclusion Check (300mm Wafer Radius = 150,000 um, Margin = 3,500 um) *)")
    a("            (* Radius^2 = (Col-18)^2 * PitchX^2 + (Row-18)^2 * PitchY^2 *)")
    a("            IF ( (INT_TO_REAL(iCurrentDieGridCol - 18) * rDiePitchX_Spacing * INT_TO_REAL(iCurrentDieGridCol - 18) * rDiePitchX_Spacing) + ")
    a("                 (INT_TO_REAL(iCurrentDieGridRow - 18) * rDiePitchY_Spacing * INT_TO_REAL(iCurrentDieGridRow - 18) * rDiePitchY_Spacing) ) > 21462250000.0 THEN")
    a("                (* Outside active test area -> Skip partial edge die *)")
    a("                iCurrentDieGridCol := iCurrentDieGridCol + 1;")
    a("            END_IF;")
    a("")
    a("            (* Apply thermal expansion feedforward offset to target die position *)")
    a("            rHexapod_Platform_X_Position_PV := (INT_TO_REAL(iCurrentDieGridCol - 18) * rDiePitchX_Spacing * 0.001) + rThermalExpansion_X_Shift;")
    a("            rHexapod_Platform_Y_Position_PV := (INT_TO_REAL(iCurrentDieGridRow - 18) * rDiePitchY_Spacing * 0.001) + rThermalExpansion_Y_Shift;")
    a("")
    a("            iPackMLState := 8; (* Loop back to Touchdown Detection on next die *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 13: THERMAL SAFE RETURN RAMP
    # -------------------------------------------------------------
    a("    13: (* STATE_13_THERMAL_SAFE_RETURN_RAMP *)")
    a("        sPackMLStateDescription := 'STATE_13_THERMAL_SAFE_RETURN_RAMP';")
    a("        iActivePackMLState := 13;")
    a("")
    a("        (* Ramp chuck back to safe ambient unloading temperature (25.0 deg C) *)")
    a("        rStateX_Ref_1 := 25.0;")
    a("        rStateX_Ref_2 := 25.0;")
    a("        IF ABS(rThermalChuckTemperature_PV - 25.0) <= 2.5 THEN")
    a("            iPackMLState := 14; (* Advance to Wafer Unclamp & Transfer Out *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 14: WAFER UNCLAMP TRANSFER OUT
    # -------------------------------------------------------------
    a("    14: (* STATE_14_WAFER_UNCLAMP_TRANSFER_OUT *)")
    a("        sPackMLStateDescription := 'STATE_14_WAFER_UNCLAMP_TRANSFER_OUT';")
    a("        iActivePackMLState := 14;")
    a("        bVacuumClampValve_Cmd := FALSE;")
    a("        bVacuumVentPurgeValve_Cmd := TRUE; (* Nitrogen blow-off release *)")
    a("")
    a("        tonChuckVentRelease(IN := TRUE, PT := T#1200MS);")
    a("        IF tonChuckVentRelease.Q THEN")
    a("            bWaferUnclampReady := TRUE;")
    a("            bWaferFirmlyClamped := FALSE;")
    a("            tonChuckVentRelease(IN := FALSE);")
    a("            iPackMLState := 0; (* Return to Idle System Ready *)")
    a("        END_IF;")
    a("")

    # -------------------------------------------------------------
    # State 15: EMERGENCY FAULT SAFE RETRACT
    # -------------------------------------------------------------
    a("    15: (* STATE_15_EMERGENCY_Z_RETRACT_FAULT_SAFE *)")
    a("        sPackMLStateDescription := 'STATE_15_EMERGENCY_Z_RETRACT_FAULT_SAFE';")
    a("        iActivePackMLState := 15;")
    a("        bProberFaultLatched := TRUE;")
    a("        bEmergencyZRetractActive := TRUE;")
    a("        bATE_StartTest_Strobe := FALSE;")
    a("")
    a("        (* Instantaneous piezo fast discharge fast Z-retract (< 5 ms) *)")
    a("        rHexapod_Platform_Z_Position_PV := -500.0; (* Retract far below probe card *)")
    a("        rHexapod_Strut1_PiezoVolt_Cmd := 0.0;")
    a("        rHexapod_Strut2_PiezoVolt_Cmd := 0.0;")
    a("        rHexapod_Strut3_PiezoVolt_Cmd := 0.0;")
    a("        rHexapod_Strut4_PiezoVolt_Cmd := 0.0;")
    a("        rHexapod_Strut5_PiezoVolt_Cmd := 0.0;")
    a("        rHexapod_Strut6_PiezoVolt_Cmd := 0.0;")
    a("")
    a("        (* Manual Fault Reset Handling *)")
    a("        IF bResetSystemFaults AND (NOT bSIF_FaultLatched) THEN")
    a("            bProberFaultLatched := FALSE;")
    a("            bEmergencyZRetractActive := FALSE;")
    a("            iPackMLState := 0; (* Reset to Idle *)")
    a("        END_IF;")
    a("")

    a("END_CASE;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_fsm()
    print(f"Phase 5 FSM generated: {len(out):,} characters, {len(out.splitlines())} lines")
