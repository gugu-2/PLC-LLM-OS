# scratch/continuous_caster_soft_reduct/gen_p1_tmr_voting.py
"""
Generates Phase 1: First-Scan Cyber-Physical Initialization + Unrolled 12-Triad 2oo3 TMR Voting.
Full mathematical matrix population, 12 complete triads with pairwise discrepancy tracking,
median voting, degradation, and bumpless rate-limited filtering.
"""

def generate_phase1() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* SECTION 0: DETERMINISTIC TIMEBASE, SCAN TIMERS & FIRST-SCAN CYBER-PHYSICAL SYSTEM INITIALIZATION     *)")
    a("(* ==================================================================================================== *)")
    a("IF rCycleTimeDeltaT < 0.001 THEN")
    a("    rCycleTimeDeltaT := 0.002; (* Clamp scan delta-t to nominal 2 ms deterministic task *)")
    a("ELSIF rCycleTimeDeltaT > 0.050 THEN")
    a("    rCycleTimeDeltaT := 0.050;")
    a("END_IF;")
    a("")
    a("IF NOT bInitExecuted THEN")
    a("    bInitExecuted := TRUE;")
    a("")
    a("    (* --- Discrete 8x8 State-Space Plant Matrix A (Sampling Time Ts = 2 ms) --- *)")
    a("    (* States: 1:MeniscusDev[mm], 2:StopperPos[mm], 3:OscDisp[mm], 4:OscVel[mm/s], *)")
    a("    (*         5:FrictionForce[kN], 6:MEMS_Swirl[m/s], 7:ShellThick[mm], 8:DSR_Gap[mm] *)")
    A_matrix = [
        [0.9850,  0.1420, -0.0125, -0.0018,  0.0004, -0.0085, -0.0042,  0.0000],
        [0.0000,  0.9240,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.9620,  0.0019, -0.0032,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000, -3.8500,  0.8840, -0.0450,  0.0000,  0.0000,  0.0000],
        [0.0180,  0.0000,  0.1250,  0.0380,  0.8950, -0.0150,  0.0420,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9560,  0.0000,  0.0000],
        [-0.0025, 0.0000,  0.0018,  0.0005, -0.0080,  0.0012,  0.9940, -0.0035],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9680]
    ]
    for r in range(8):
        row_str = " ".join([f"aState_A[{r+1}, {c+1}] := {A_matrix[r][c]:8.4f};" for c in range(8)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete 8x4 Input Distribution Matrix B --- *)")
    a("    (* Inputs: 1:StopperMoog[mA], 2:OscMoog[mA], 3:SprayModulation[%], 4:DSR_Pressure[bar] *)")
    B_matrix = [
        [ 0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0850,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0450,  0.0000,  0.0000],
        [ 0.0000,  1.4200,  0.0000,  0.0000],
        [ 0.0000,  0.0820, -0.0150,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0125,  0.0000],
        [ 0.0000,  0.0000,  0.0000, -0.0185]
    ]
    for r in range(8):
        row_str = " ".join([f"aState_B[{r+1}, {c+1}] := {B_matrix[r][c]:8.4f};" for c in range(4)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete 8x8 Sensor Output Matrix C (Identity Matrix) --- *)")
    for r in range(8):
        row_str = " ".join([f"aState_C[{r+1}, {c+1}] := {1.0000 if r==c else 0.0000:6.4f};" for c in range(8)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete 8x4 Direct Feedthrough Matrix D (Zeros) --- *)")
    for r in range(8):
        row_str = " ".join([f"aState_D[{r+1}, {c+1}] := 0.0000;" for c in range(4)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete Kalman-Luenberger Observer Gain Matrix L (8x8) --- *)")
    for r in range(8):
        row_str = " ".join([f"aObs_L[{r+1}, {c+1}] := {0.2850 if r==c else (0.0120 if abs(r-c)==1 else 0.0000):6.4f};" for c in range(8)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Model Predictive Control (MPC) Quadratic Cost Weighting Matrices --- *)")
    a("    aQ_Diag[1] := 180.0;   (* Penalty: Meniscus Level Error [mm] *)")
    a("    aQ_Diag[2] := 5.0;     (* Penalty: Stopper Position Deviation [mm] *)")
    a("    aQ_Diag[3] := 45.0;    (* Penalty: Oscillator Position Tracking Error [mm] *)")
    a("    aQ_Diag[4] := 0.15;    (* Penalty: Oscillator Velocity Tracking Error [mm/s] *)")
    a("    aQ_Diag[5] := 1.20;    (* Penalty: Mould Friction Force Minimization [kN] *)")
    a("    aQ_Diag[6] := 0.85;    (* Penalty: MEMS Swirl Velocity Regulation [m/s] *)")
    a("    aQ_Diag[7] := 25.0;    (* Penalty: Mould Exit Solid Shell Thickness Tracking [mm] *)")
    a("    aQ_Diag[8] := 110.0;   (* Penalty: DSR Dynamic Squeeze Gap Tracking [mm] *)")
    a("")
    a("    aP_Diag[1] := 380.0;   (* Terminal Penalty: Meniscus Level Error [mm] *)")
    a("    aP_Diag[2] := 12.0;    (* Terminal Penalty: Stopper Position [mm] *)")
    a("    aP_Diag[3] := 95.0;    (* Terminal Penalty: Oscillator Position [mm] *)")
    a("    aP_Diag[4] := 0.40;    (* Terminal Penalty: Oscillator Velocity [mm/s] *)")
    a("    aP_Diag[5] := 2.80;    (* Terminal Penalty: Mould Friction Force [kN] *)")
    a("    aP_Diag[6] := 1.75;    (* Terminal Penalty: MEMS Swirl Velocity [m/s] *)")
    a("    aP_Diag[7] := 55.0;    (* Terminal Penalty: Shell Thickness [mm] *)")
    a("    aP_Diag[8] := 240.0;   (* Terminal Penalty: DSR Gap [mm] *)")
    a("")
    a("    aR_Diag[1] := 0.045;   (* Actuator Effort Penalty: Stopper Moog [mA] *)")
    a("    aR_Diag[2] := 0.025;   (* Actuator Effort Penalty: Oscillator Moog [mA] *)")
    a("    aR_Diag[3] := 0.080;   (* Actuator Effort Penalty: Spray Water Modulation [%] *)")
    a("    aR_Diag[4] := 0.018;   (* Actuator Effort Penalty: DSR Cylinder Pressure [bar] *)")
    a("")
    a("    aR_Rate[1] := 0.120;   (* Slew Rate Penalty: Stopper Moog Delta-mA *)")
    a("    aR_Rate[2] := 0.065;   (* Slew Rate Penalty: Oscillator Moog Delta-mA *)")
    a("    aR_Rate[3] := 0.180;   (* Slew Rate Penalty: Spray Modulation Delta-% *)")
    a("    aR_Rate[4] := 0.055;   (* Slew Rate Penalty: DSR Pressure Delta-bar *)")
    a("")
    a("    (* --- Actuator Physical Bounds & Slew Limits --- *)")
    a("    u_LowerBound[1] := -40.0;   u_UpperBound[1] := 40.0;   u_MaxDelta[1] := 4.5;   (* Stopper Moog [mA] *)")
    a("    u_LowerBound[2] := -50.0;   u_UpperBound[2] := 50.0;   u_MaxDelta[2] := 8.0;   (* Oscillator Moog [mA] *)")
    a("    u_LowerBound[3] := 50.0;    u_UpperBound[3] := 150.0;  u_MaxDelta[3] := 5.0;   (* Spray Modulation [%] *)")
    a("    u_LowerBound[4] := 60.0;    u_UpperBound[4] := 240.0;  u_MaxDelta[4] := 12.0;  (* DSR Pressure [bar] *)")
    a("    rPGD_StepSize := 0.015;     (* Projected Gradient Descent Learning Rate Step Size *)")
    a("")
    a("    (* --- Non-Sinusoidal Oscillation Fourier Harmonic Constants --- *)")
    a("    rOsc_Harmonic_A1 := 1.000;  (* Fundamental Harmonic *)")
    a("    rOsc_Harmonic_A2 := 0.285;  rOsc_Harmonic_Phi2 := 0.7854; (* 45 deg *)")
    a("    rOsc_Harmonic_A3 := 0.095;  rOsc_Harmonic_Phi3 := 1.5708; (* 90 deg *)")
    a("    rOsc_Harmonic_A4 := 0.038;  rOsc_Harmonic_Phi4 := 2.3562; (* 135 deg *)")
    a("    rOsc_Harmonic_A5 := 0.015;  rOsc_Harmonic_Phi5 := 3.1416; (* 180 deg *)")
    a("    rMouldMass_Total := 3850.0; (* Oscillating Assembly Mass [kg] *)")
    a("    rMouldDamping_Coeff := 4200.0; (* Mechanical Guidance Viscous Damping [N.s/m] *)")
    a("")
    a("    (* --- Radioactive Gamma Meniscus Attenuation Constants --- *)")
    a("    rGamma_I0_DarkCurrent := 45.0;       (* Scintillator Dark Count Noise [cps] *)")
    a("    rGamma_I0_OpenMould := 115000.0;     (* Empty Mould Calibration Flux [cps] *)")
    a("    rGamma_MuSteel := 0.0585;            (* Steel Mass Attenuation Coeff [cm2/g] *)")
    a("    rGamma_DeadTimeTau := 0.0000025;     (* PMT Pulse Processing Dead Time (2.5 us) [s] *)")
    a("")
    a("    (* --- Multi-Zone Spray Distances from Meniscus [m] --- *)")
    a("    aZoneDistance_m[1] := 0.85;  (* Zone 1 Foot Rolls [m] *)")
    a("    aZoneDistance_m[2] := 2.40;  (* Zone 2 Upper Bender [m] *)")
    a("    aZoneDistance_m[3] := 6.80;  (* Zone 3 Bow Curved Section [m] *)")
    a("    aZoneDistance_m[4] := 14.20; (* Zone 4 Straightener Unbending [m] *)")
    a("    aZoneDistance_m[5] := 21.50; (* Zone 5 DSR Entrance Squeeze [m] *)")
    a("")
    a("    (* --- Dynamic Soft Reduction Segment Physical Positions [m] --- *)")
    a("    aDSR_Seg_Distance_m[5] := 21.50; (* Segment 5 Start [m] *)")
    a("    aDSR_Seg_Distance_m[6] := 23.80; (* Segment 6 Active Squeeze [m] *)")
    a("    aDSR_Seg_Distance_m[7] := 26.10; (* Segment 7 Deep Core Squeeze [m] *)")
    a("    aDSR_Seg_Distance_m[8] := 28.40; (* Segment 8 Final Solidification Pinch [m] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad Engineering Tolerances & Debounce Times --- *)")
    tmr_init = [
        (1,  "Gamma Meniscus Count Rate", 3500.0, 500),
        (2,  "Stopper Rod LVDT Position", 1.25, 300),
        (3,  "Oscillator Left Cylinder Pos", 0.35, 200),
        (4,  "Oscillator Right Cylinder Pos", 0.35, 200),
        (5,  "Oscillator Hydraulic Diff Press", 12.0, 400),
        (6,  "Mould Primary Water Delta-T", 0.85, 800),
        (7,  "Strand Casting Speed", 0.08, 500),
        (8,  "Tundish Molten Superheat Temp", 14.0, 1000),
        (9,  "Secondary Spray Header Pressure", 0.75, 600),
        (10, "DSR Entry Surface Temperature", 28.0, 800),
        (11, "DSR Segment 6 Roll Gap LVDT", 0.45, 300),
        (12, "DSR Segment 6 Squeeze Load Cell", 65.0, 400)
    ]
    for idx, name, tol, ms in tmr_init:
        a(f"    aTMR_DevTol[{idx}] := {tol:7.2f};  aTMR_DiscTime[{idx}] := DINT_TO_TIME({ms}); (* {name} *)")
        a(f"    aTMR_TimerET[{idx}] := T#0s;  aTMR_TimerRun[{idx}] := FALSE;  aTMR_DiscrepancyLatched[{idx}] := FALSE;  aTMR_DegradedMode[{idx}] := 3;")
        a(f"    aTMR_VotedValue[{idx}] := 0.0;  aTMR_PrevVotedValue[{idx}] := 0.0;")
    a("")

    a("    (* --- ISA-18.2 Process Alarm Trip Points, Deadbands, Delays & Priorities --- *)")
    alarms_init = [
        (1,  "Meniscus Level High-High (Overflow)", 15.0, 12.0, 150, 500, 4),
        (2,  "Meniscus Level Low-Low (Slag Inflow)", -20.0, -16.0, 150, 500, 4),
        (3,  "Radioactive Gamma Detector Fail", 500.0, 800.0, 500, 1000, 3),
        (4,  "Stopper Moog LVDT Tracking Error", 2.8, 1.8, 250, 500, 3),
        (5,  "Argon Gas Backpressure Clogging", 6.8, 5.5, 2000, 3000, 2),
        (6,  "Oscillator Synchronous Tilt High", 0.08, 0.05, 100, 300, 3),
        (7,  "Oscillator Peak Friction Excessive", 48.0, 38.0, 300, 600, 3),
        (8,  "BDDS Copper Thermocouple Sticker", 75.0, 45.0, 80, 200, 4),
        (9,  "Mould Primary Water Flow Low", 1400.0, 1600.0, 200, 500, 4),
        (10, "Mould Primary Water Delta-T High", 11.5, 9.8, 400, 800, 3),
        (11, "In-Mould EMS Over-Temperature", 85.0, 75.0, 1000, 2000, 2),
        (12, "Secondary Spray Header Press Low", 3.2, 4.0, 500, 1000, 3),
        (13, "Strand Surface Subcooling Cold", 720.0, 760.0, 1500, 2500, 2),
        (14, "DSR Squeeze Force Overload", 2150.0, 1950.0, 100, 300, 4),
        (15, "DSR Crater End Beyond Squeeze", 29.5, 27.5, 1000, 2000, 2),
        (16, "Hydraulic HPU Main Pressure Low", 195.0, 210.0, 300, 800, 4)
    ]
    for idx, name, tsp, rsp, ton_ms, toff_ms, prio in alarms_init:
        a(f"    aAlm_TripSP[{idx}] := {tsp:7.1f};  aAlm_ResetSP[{idx}] := {rsp:7.1f};  (* {name} *)")
        a(f"    aAlm_TripDelay[{idx}] := DINT_TO_TIME({ton_ms});  aAlm_ResetDelay[{idx}] := DINT_TO_TIME({toff_ms});")
        a(f"    aAlm_Active[{idx}] := FALSE;  aAlm_Latched[{idx}] := FALSE;  aAlm_Unacknowledged[{idx}] := FALSE;")
        a(f"    aAlm_Priority[{idx}] := {prio};  aAlm_FirstOutOrder[{idx}] := 0;")
    a("    nFirstOutAlarmIndex := 0;")
    a("")

    a("    (* --- Online Welford SPC Initial Baseline --- *)")
    a("    nWelford_Count := 0;  rWelford_Mean := 0.0;  rWelford_M2 := 0.0;  rWelford_Variance := 0.0;")
    a("    nRollingHeat_Index := 1;  nTotalHeatsCast := 0;")
    a("    FOR idx_i := 1 TO 50 DO")
    a("        rRollingHeat_Cpk_Buffer[idx_i] := 1.67; (* Pre-seed historical baseline Cpk = 1.67 (5-Sigma) *)")
    a("    END_FOR;")
    a("END_IF;")
    a("")

    a("(* ==================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    a("(* ==================================================================================================== *)")

    triads = [
        (1,  "Radioactive Gamma Meniscus Scintillation Rate", "[cps]",
         "rGammaCountRate_Ch1", "rGammaCountRate_Ch2", "rGammaCountRate_Ch3",
         "bGammaCountRate_Ch1_Valid", "bGammaCountRate_Ch2_Valid", "bGammaCountRate_Ch3_Valid",
         0.0, 130000.0, 0.35),
        (2,  "Tundish Stopper Rod Linear Actuator LVDT Position", "[mm]",
         "rStopperLVDT_Pos_Ch1", "rStopperLVDT_Pos_Ch2", "rStopperLVDT_Pos_Ch3",
         "bStopperLVDT_Pos_Ch1_Valid", "bStopperLVDT_Pos_Ch2_Valid", "bStopperLVDT_Pos_Ch3_Valid",
         -2.0, 70.0, 0.45),
        (3,  "Mould Oscillator Left Hydraulic Cylinder Position", "[mm]",
         "rOscPos_Left_Ch1", "rOscPos_Left_Ch2", "rOscPos_Left_Ch3",
         "bOscPos_Left_Ch1_Valid", "bOscPos_Left_Ch2_Valid", "bOscPos_Left_Ch3_Valid",
         -18.0, 18.0, 0.50),
        (4,  "Mould Oscillator Right Hydraulic Cylinder Position", "[mm]",
         "rOscPos_Right_Ch1", "rOscPos_Right_Ch2", "rOscPos_Right_Ch3",
         "bOscPos_Right_Ch1_Valid", "bOscPos_Right_Ch2_Valid", "bOscPos_Right_Ch3_Valid",
         -18.0, 18.0, 0.50),
        (5,  "Mould Oscillator Hydraulic Differential Pressure", "[bar]",
         "rOscHydDiffPress_Ch1", "rOscHydDiffPress_Ch2", "rOscHydDiffPress_Ch3",
         "bOscHydDiffPress_Ch1_Valid", "bOscHydDiffPress_Ch2_Valid", "bOscHydDiffPress_Ch3_Valid",
         -150.0, 300.0, 0.30),
        (6,  "Mould Primary Cooling Water Differential Delta-T", "[deg C]",
         "rMouldWaterDeltaT_Ch1", "rMouldWaterDeltaT_Ch2", "rMouldWaterDeltaT_Ch3",
         "bMouldWaterDeltaT_Ch1_Valid", "bMouldWaterDeltaT_Ch2_Valid", "bMouldWaterDeltaT_Ch3_Valid",
         0.0, 30.0, 0.20),
        (7,  "Strand Casting Speed Pinch Roll Tachometers", "[m/min]",
         "rCastingSpeed_Meas_Ch1", "rCastingSpeed_Meas_Ch2", "rCastingSpeed_Meas_Ch3",
         "bCastingSpeed_Meas_Ch1_Valid", "bCastingSpeed_Meas_Ch2_Valid", "bCastingSpeed_Meas_Ch3_Valid",
         0.0, 4.0, 0.30),
        (8,  "Tundish Molten Steel Superheat Thermocouples", "[deg C]",
         "rTundishMoltenTemp_Ch1", "rTundishMoltenTemp_Ch2", "rTundishMoltenTemp_Ch3",
         "bTundishMoltenTemp_Ch1_Valid", "bTundishMoltenTemp_Ch2_Valid", "bTundishMoltenTemp_Ch3_Valid",
         1400.0, 1700.0, 0.15),
        (9,  "Secondary Spray Cooling Header Water Pressure", "[bar]",
         "rSprayHeaderPress_Ch1", "rSprayHeaderPress_Ch2", "rSprayHeaderPress_Ch3",
         "bSprayHeaderPress_Ch1_Valid", "bSprayHeaderPress_Ch2_Valid", "bSprayHeaderPress_Ch3_Valid",
         0.0, 25.0, 0.25),
        (10, "DSR Entry Strand Surface Optical Pyrometer", "[deg C]",
         "rDSREntrySurfTemp_Ch1", "rDSREntrySurfTemp_Ch2", "rDSREntrySurfTemp_Ch3",
         "bDSREntrySurfTemp_Ch1_Valid", "bDSREntrySurfTemp_Ch2_Valid", "bDSREntrySurfTemp_Ch3_Valid",
         600.0, 1300.0, 0.25),
        (11, "Dynamic Soft Reduction Segment 6 Roll Gap LVDT", "[mm]",
         "rDSR_Seg6_GapLVDT_Ch1", "rDSR_Seg6_GapLVDT_Ch2", "rDSR_Seg6_GapLVDT_Ch3",
         "bDSR_Seg6_GapLVDT_Ch1_Valid", "bDSR_Seg6_GapLVDT_Ch2_Valid", "bDSR_Seg6_GapLVDT_Ch3_Valid",
         150.0, 350.0, 0.40),
        (12, "Dynamic Soft Reduction Segment 6 Squeeze Load Cell", "[kN]",
         "rDSR_Seg6_LoadCell_Ch1", "rDSR_Seg6_LoadCell_Ch2", "rDSR_Seg6_LoadCell_Ch3",
         "bDSR_Seg6_LoadCell_Ch1_Valid", "bDSR_Seg6_LoadCell_Ch2_Valid", "bDSR_Seg6_LoadCell_Ch3_Valid",
         0.0, 3000.0, 0.35)
    ]

    for idx, desc, unit, v1, v2, v3, ok1, ok2, ok3, min_val, max_val, slew_rate in triads:
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* TMR TRIAD {idx:02d}: {desc} {unit} *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* Signal Range & Hardware Plausibility Health Verification *)")
        a(f"rTempMathA := {v1};")
        a(f"rTempMathB := {v2};")
        a(f"rTempMathC := {v3};")
        a(f"(* Channel 1 Health *)")
        a(f"IF NOT ({ok1}) OR (rTempMathA < {min_val:8.2f}) OR (rTempMathA > {max_val:8.2f}) THEN")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] AND 16#06; (* Clear Ch1 bit *)")
        a(f"ELSE")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] OR 16#01; (* Set Ch1 bit *)")
        a(f"END_IF;")
        a(f"(* Channel 2 Health *)")
        a(f"IF NOT ({ok2}) OR (rTempMathB < {min_val:8.2f}) OR (rTempMathB > {max_val:8.2f}) THEN")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] AND 16#05; (* Clear Ch2 bit *)")
        a(f"ELSE")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] OR 16#02; (* Set Ch2 bit *)")
        a(f"END_IF;")
        a(f"(* Channel 3 Health *)")
        a(f"IF NOT ({ok3}) OR (rTempMathC < {min_val:8.2f}) OR (rTempMathC > {max_val:8.2f}) THEN")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] AND 16#03; (* Clear Ch3 bit *)")
        a(f"ELSE")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] OR 16#04; (* Set Ch3 bit *)")
        a(f"END_IF;")
        a("")

        a(f"(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)")
        a(f"IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[{idx}]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[{idx}]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[{idx}]) THEN")
        a(f"    aTMR_TimerET[{idx}] := aTMR_TimerET[{idx}] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF aTMR_TimerET[{idx}] >= aTMR_DiscTime[{idx}] THEN")
        a(f"        aTMR_TimerET[{idx}] := aTMR_DiscTime[{idx}];")
        a(f"        aTMR_DiscrepancyLatched[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    IF aTMR_TimerET[{idx}] > T#0s THEN")
        a(f"        aTMR_TimerET[{idx}] := aTMR_TimerET[{idx}] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"        IF aTMR_TimerET[{idx}] < T#0s THEN")
        a(f"            aTMR_TimerET[{idx}] := T#0s;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"    IF bResetLatchedAlarmsCmd THEN")
        a(f"        aTMR_DiscrepancyLatched[{idx}] := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)")
        a(f"CASE (aTMR_DegradedMode[{idx}] AND 16#07) OF")
        a(f"    7: (* 3 Channels Healthy: Median Selection 2oo3 *)")
        a(f"        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN")
        a(f"            rTempMathD := rTempMathA;")
        a(f"        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN")
        a(f"            rTempMathD := rTempMathB;")
        a(f"        ELSE")
        a(f"            rTempMathD := rTempMathC;")
        a(f"        END_IF;")
        a(f"    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)")
        a(f"        rTempMathD := 0.5 * (rTempMathA + rTempMathB);")
        a(f"    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)")
        a(f"        rTempMathD := 0.5 * (rTempMathA + rTempMathC);")
        a(f"    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)")
        a(f"        rTempMathD := 0.5 * (rTempMathB + rTempMathC);")
        a(f"    1: (* Only Ch1 Healthy: 1oo1 Fallback *)")
        a(f"        rTempMathD := rTempMathA;")
        a(f"    2: (* Only Ch2 Healthy: 1oo1 Fallback *)")
        a(f"        rTempMathD := rTempMathB;")
        a(f"    4: (* Only Ch3 Healthy: 1oo1 Fallback *)")
        a(f"        rTempMathD := rTempMathC;")
        a(f"ELSE")
        a(f"    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)")
        a(f"    rTempMathD := aTMR_PrevVotedValue[{idx}];")
        a(f"END_CASE;")
        a("")

        a(f"(* Bumpless Slew Rate Limiter Filter *)")
        a(f"aTMR_VotedValue[{idx}] := aTMR_PrevVotedValue[{idx}] + {slew_rate:5.2f} * (rTempMathD - aTMR_PrevVotedValue[{idx}]);")
        a(f"aTMR_PrevVotedValue[{idx}] := aTMR_VotedValue[{idx}];")
        a("")

    a("(* Map Voted Outputs to Engineering Process Variables *)")
    a("rVoted_StopperLVDT_Pos_mm   := aTMR_VotedValue[2];")
    a("rVoted_OscLeft_Pos_mm       := aTMR_VotedValue[3];")
    a("rVoted_OscRight_Pos_mm      := aTMR_VotedValue[4];")
    a("rVoted_DSR_Seg6_Gap_mm      := aTMR_VotedValue[11];")
    a("rVoted_DSR_Seg6_LoadForce_kN := aTMR_VotedValue[12];")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase1()
    print(f"Generated Phase 1: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
