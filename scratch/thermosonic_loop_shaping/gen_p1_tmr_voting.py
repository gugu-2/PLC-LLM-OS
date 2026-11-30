# scratch/thermosonic_loop_shaping/gen_p1_tmr_voting.py
"""
Generates Phase 1: First-Scan Initialization + 8-Triad 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation.
Includes discrete state-space matrices A(8x8), B(8x4), C(4x8), D(4x4), L(8x4), MPC weights Q, R, P,
TMR triad initializations, ISA-18.2 alarm limits, and fully unrolled 2oo3 median voting across all 8 triads.
"""

def generate_phase1() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* SECTION 0: DETERMINISTIC TIMEBASE, SCAN TIMERS & FIRST-SCAN CYBER-PHYSICAL SYSTEM INITIALIZATION     *)")
    a("(* ==================================================================================================== *)")
    a("IF rCycleTimeDeltaT < 0.00005 THEN")
    a("    rCycleTimeDeltaT := 0.00010; (* Clamp scan delta-t to nominal 100 us deterministic fast servo loop *)")
    a("ELSIF rCycleTimeDeltaT > 0.0010 THEN")
    a("    rCycleTimeDeltaT := 0.0010;")
    a("END_IF;")
    a("")
    a("IF NOT bInitExecuted THEN")
    a("    bInitExecuted := TRUE;")
    a("")
    a("    (* --- Discrete 8x8 State-Space Plant Matrix A (Sampling Time Ts = 100 us) --- *)")
    a("    (* States: 1:Z_Err[um], 2:Z_Vel[um/s], 3:Force[mN], 4:Phase[deg], *)")
    a("    (*         5:FreqDev[Hz], 6:ArcRes[Ohm], 7:TempRise[deg C], 8:LoopTension[uN] *)")
    A_matrix = [
        [0.9982,  0.0001, -0.0002,  0.0000,  0.0000,  0.0000,  0.0000, -0.0001],
        [-0.1450, 0.9820, -0.0385,  0.0000,  0.0000,  0.0000,  0.0000, -0.0120],
        [ 0.8520, 0.1240,  0.9450,  0.0150, -0.0040,  0.0000, -0.0080,  0.0000],
        [ 0.0000, 0.0000,  0.0420,  0.9120, -0.0280,  0.0000,  0.0180,  0.0000],
        [ 0.0000, 0.0000, -0.0180,  0.8850,  0.9320,  0.0000, -0.0450,  0.0000],
        [ 0.0000, 0.0000,  0.0000,  0.0000,  0.0000,  0.8950, -0.0120,  0.0000],
        [ 0.0000, 0.0000,  0.1150,  0.0820,  0.0000,  0.0450,  0.9780,  0.0000],
        [-0.0450, 0.0180,  0.0000,  0.0000,  0.0000,  0.0000, -0.0050,  0.9850]
    ]
    for r in range(8):
        row_str = " ".join([f"aState_A[{r+1}, {c+1}] := {A_matrix[r][c]:8.4f};" for c in range(8)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete 8x4 Input Distribution Matrix B --- *)")
    a("    (* Inputs: 1:VCM_Current[mA], 2:US_Power[mW], 3:PLL_Tune[rad/s], 4:EFO_Current[mA] *)")
    B_matrix = [
        [ 0.0012,  0.0000,  0.0000,  0.0000],
        [ 0.8450,  0.0000,  0.0000,  0.0000],
        [ 0.1280,  0.0450,  0.0000,  0.0000],
        [ 0.0000, -0.0180,  0.1450,  0.0000],
        [ 0.0000, -0.0420,  1.2800,  0.0000],
        [ 0.0000,  0.0000,  0.0000, -0.2450],
        [ 0.0000,  0.1850,  0.0000,  0.0650],
        [-0.0240,  0.0000,  0.0000,  0.0000]
    ]
    for r in range(8):
        row_str = " ".join([f"aState_B[{r+1}, {c+1}] := {B_matrix[r][c]:8.4f};" for c in range(4)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete 4x8 Sensor Measurement Matrix C --- *)")
    a("    (* Outputs: 1:Z_Pos[um], 2:BondForce[mN], 3:PLL_Phase[deg], 4:EFO_ArcVoltage[V] *)")
    C_matrix = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 4.8500, 0.0000, 0.0000]
    ]
    for r in range(4):
        row_str = " ".join([f"aState_C[{r+1}, {c+1}] := {C_matrix[r][c]:8.4f};" for c in range(8)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete 4x4 Direct Feedthrough Matrix D (Zeros) --- *)")
    for r in range(4):
        row_str = " ".join([f"aState_D[{r+1}, {c+1}] := 0.0000;" for c in range(4)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Discrete Kalman-Luenberger Observer Gain Matrix L (8x4) --- *)")
    L_matrix = [
        [0.3250,  0.0120,  0.0000,  0.0000],
        [1.4500,  0.0450,  0.0000,  0.0000],
        [0.0180,  0.2850,  0.0080,  0.0000],
        [0.0000,  0.0150,  0.3400,  0.0000],
        [0.0000, -0.0080,  0.8900,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.1850],
        [0.0000,  0.0380,  0.0120,  0.0240],
        [-0.0150, 0.0000,  0.0000,  0.0000]
    ]
    for r in range(8):
        row_str = " ".join([f"aObs_L[{r+1}, {c+1}] := {L_matrix[r][c]:8.4f};" for c in range(4)])
        a(f"    {row_str}")
    a("")

    a("    (* --- Model Predictive Control (MPC) Quadratic Cost Weighting Matrices --- *)")
    a("    aQ_Diag[1] := 250.0;   (* Penalty: Z-Axis Tracking Displacement Error [um] *)")
    a("    aQ_Diag[2] := 0.85;    (* Penalty: Voice Coil Velocity Tracking Error [um/s] *)")
    a("    aQ_Diag[3] := 45.0;    (* Penalty: Normal Bond Force Regulation Error [mN] *)")
    a("    aQ_Diag[4] := 18.0;    (* Penalty: Ultrasonic Transducer PLL Phase Angle Error [deg] *)")
    a("    aQ_Diag[5] := 0.045;   (* Penalty: Resonant Frequency Shift Deviation [Hz] *)")
    a("    aQ_Diag[6] := 0.120;   (* Penalty: EFO Plasma Spark Arc Dynamic Resistance Error [Ohm] *)")
    a("    aQ_Diag[7] := 1.50;    (* Penalty: Interface Friction Temperature Rise [deg C] *)")
    a("    aQ_Diag[8] := 0.65;    (* Penalty: Wire Looping Trajectory Bending Tension [uN] *)")
    a("")
    a("    aP_Diag[1] := 520.0;   (* Terminal Penalty: Z-Axis Displacement Error [um] *)")
    a("    aP_Diag[2] := 2.20;    (* Terminal Penalty: Voice Coil Velocity [um/s] *)")
    a("    aP_Diag[3] := 95.0;    (* Terminal Penalty: Normal Bond Force Error [mN] *)")
    a("    aP_Diag[4] := 42.0;    (* Terminal Penalty: PLL Phase Angle Error [deg] *)")
    a("    aP_Diag[5] := 0.120;   (* Terminal Penalty: Resonant Frequency Shift [Hz] *)")
    a("    aP_Diag[6] := 0.280;   (* Terminal Penalty: EFO Arc Resistance [Ohm] *)")
    a("    aP_Diag[7] := 3.80;    (* Terminal Penalty: Interface Temperature Rise [deg C] *)")
    a("    aP_Diag[8] := 1.85;    (* Terminal Penalty: Wire Loop Curvature Tension [uN] *)")
    a("")
    a("    aR_Diag[1] := 0.028;   (* Actuator Effort Penalty: Voice Coil Current [mA] *)")
    a("    aR_Diag[2] := 0.015;   (* Actuator Effort Penalty: Ultrasonic RF Power [mW] *)")
    a("    aR_Diag[3] := 0.008;   (* Actuator Effort Penalty: PLL DDS Tuning [rad/s] *)")
    a("    aR_Diag[4] := 0.022;   (* Actuator Effort Penalty: EFO Spark Discharge Current [mA] *)")
    a("")
    a("    aR_Rate[1] := 0.065;   (* Slew Rate Penalty: Voice Coil Delta-Current [mA] *)")
    a("    aR_Rate[2] := 0.035;   (* Slew Rate Penalty: Ultrasonic Delta-Power [mW] *)")
    a("    aR_Rate[3] := 0.018;   (* Slew Rate Penalty: PLL Delta-Tuning [rad/s] *)")
    a("    aR_Rate[4] := 0.045;   (* Slew Rate Penalty: EFO Delta-Current [mA] *)")
    a("")
    a("    (* --- Actuator Physical Bounds & Slew Limits --- *)")
    a("    u_LowerBound[1] := -2500.0;  u_UpperBound[1] := 2500.0;  u_MaxDelta[1] := 250.0;  (* Voice Coil Motor [mA] *)")
    a("    u_LowerBound[2] := 0.0;      u_UpperBound[2] := 800.0;   u_MaxDelta[2] := 80.0;   (* Ultrasonic RF Power [mW] *)")
    a("    u_LowerBound[3] := -6283.0;  u_UpperBound[3] := 6283.0;  u_MaxDelta[3] := 628.0;  (* PLL Frequency Tuning [rad/s] *)")
    a("    u_LowerBound[4] := 0.0;      u_UpperBound[4] := 80.0;    u_MaxDelta[4] := 15.0;   (* EFO Spark Current [mA] *)")
    a("    rPGD_StepSize := 0.012;      (* Projected Gradient Descent Learning Rate Step Size *)")
    a("")

    a("    (* --- 2oo3 TMR Triad Engineering Tolerances & Debounce Times --- *)")
    tmr_init = [
        (1, "Z-Axis Optical Linear Encoder Glass Scale Position", 0.25, 30),
        (2, "Dynamic Bond Head Piezoelectric Load Cell Normal Force", 5.0, 20),
        (3, "Ultrasonic Transducer 138 kHz Resonance Frequency Monitor", 0.45, 25),
        (4, "Ultrasonic Transducer Drive V-I Phase Detector Angle", 2.0, 20),
        (5, "Electronic Flame-Off EFO Spark Discharge Arc Voltage", 25.0, 15),
        (6, "Heated Vacuum Workholder Zone 1 Die Stage Thermocouple", 3.5, 150),
        (7, "Heated Vacuum Workholder Zone 2 Leadframe Thermocouple", 3.5, 150),
        (8, "Workholder Vacuum Chuck Differential Pressure Transducer", 3.0, 80)
    ]
    for idx, name, tol, ms in tmr_init:
        a(f"    aTMR_DevTol[{idx}] := {tol:7.2f};  aTMR_DiscTime[{idx}] := DINT_TO_TIME({ms}); (* {name} *)")
        a(f"    aTMR_TimerET[{idx}] := T#0s;  aTMR_TimerRun[{idx}] := FALSE;  aTMR_DiscrepancyLatched[{idx}] := FALSE;  aTMR_DegradedMode[{idx}] := 7;")
        a(f"    aTMR_VotedValue[{idx}] := 0.0;  aTMR_PrevVotedValue[{idx}] := 0.0;")
    a("")

    a("    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands, Delays & Priorities --- *)")
    alarms_init = [
        (1,  "Z-Axis Following Error Trip HH", 12.0, 8.0, 5, 20, 4),
        (2,  "1st Bond Touchdown Force Overshoot HH", 185.0, 160.0, 2, 10, 4),
        (3,  "Ultrasonic Transducer PLL Phase Error High H", 15.0, 10.0, 5, 15, 3),
        (4,  "Transducer Resonant Frequency Deviation High H", 2.5, 1.8, 10, 25, 3),
        (5,  "EFO Spark Arc Voltage Out of Window HH", 2400.0, 2100.0, 2, 10, 4),
        (6,  "Free Air Ball FAB Diameter Deviation High H", 42.0, 38.0, 10, 20, 3),
        (7,  "Workholder Vacuum Chuck Pressure Loss HH", -60.0, -75.0, 15, 40, 4),
        (8,  "Workholder Zone 1 Heater Over-Temp HH", 265.0, 255.0, 50, 100, 4),
        (9,  "Workholder Zone 2 Heater Over-Temp HH", 265.0, 255.0, 50, 100, 4),
        (10, "Wire Spool Feed Tension Abnormal HH", 85.0, 65.0, 20, 50, 3),
        (11, "Wire Clamp Solenoid Actuation Failure HH", 1.0, 0.0, 10, 20, 4),
        (12, "Soft-Touchdown Contact Search Timeout HH", 1.0, 0.0, 5, 10, 4),
        (13, "Ball Bond Squash Thickness Low-Low LL", 6.5, 8.5, 5, 15, 3),
        (14, "Voice Coil Motor Current Saturation H", 2350.0, 2100.0, 15, 30, 3),
        (15, "Die Pad PR Optical Align Offset High H", 15.0, 10.0, 10, 20, 3),
        (16, "2oo3 TMR Sensor Triad Discrepancy Fault H", 1.0, 0.0, 20, 50, 3)
    ]
    for idx, name, tsp, rsp, ton_ms, toff_ms, prio in alarms_init:
        a(f"    aAlm_TripSP[{idx}] := {tsp:7.1f};  aAlm_ResetSP[{idx}] := {rsp:7.1f};  (* {name} *)")
        a(f"    aAlm_TripDelay[{idx}] := DINT_TO_TIME({ton_ms});  aAlm_ResetDelay[{idx}] := DINT_TO_TIME({toff_ms});")
        a(f"    aAlm_Active[{idx}] := FALSE;  aAlm_Latched[{idx}] := FALSE;  aAlm_Unacknowledged[{idx}] := FALSE;")
        a(f"    aAlm_Priority[{idx}] := {prio};  aAlm_FirstOutOrder[{idx}] := 0;")
    a("    nFirstOutAlarmIndex := 0;")
    a("")

    a("    (* --- Online Welford SPC Initial Baseline --- *)")
    a("    nWelford_Count := 0;  rWelford_Mean_FAB := 32.0;  rWelford_M2_FAB := 0.0;  rWelford_Var_FAB := 0.25;  rWelford_StdDev_FAB := 0.50;")
    a("    rWelford_Mean_Force := 120.0;  rWelford_M2_Force := 0.0;  rWelford_Var_Force := 4.0;  rWelford_StdDev_Force := 2.0;")
    a("    rSPC_FAB_USL := 36.0;  rSPC_FAB_LSL := 28.0;  rSPC_Force_USL := 145.0;  rSPC_Force_LSL := 95.0;")
    a("    rSPC_FAB_Cp := 1.67;   rSPC_Force_Cp := 1.67;")
    a("    nFIFO_WriteIndex := 1;  nFIFO_SampleCount := 50;")
    a("    FOR idx_i := 1 TO 50 DO")
    a("        aFIFO_FAB_Diameter[idx_i] := 32.0; (* Seed initial baseline FAB diameter 32.0 um *)")
    a("        aFIFO_Bond1_Force[idx_i] := 120.0;  (* Seed initial baseline 1st bond force 120.0 mN *)")
    a("    END_FOR;")
    a("END_IF;")
    a("")

    a("(* ==================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    a("(* ==================================================================================================== *)")

    triads = [
        (1, "Sub-Micron VCM Z-Axis Optical Linear Glass Scale Position", "[um]",
         "rZ_EncoderPos_Ch1", "rZ_EncoderPos_Ch2", "rZ_EncoderPos_Ch3",
         "bZ_EncoderPos_Ch1_Valid", "bZ_EncoderPos_Ch2_Valid", "bZ_EncoderPos_Ch3_Valid",
         -100.0, 12000.0, 0.45),
        (2, "Dynamic Bond Head Piezoelectric Load Cell Contact Normal Force", "[mN]",
         "rBondForce_Ch1", "rBondForce_Ch2", "rBondForce_Ch3",
         "bBondForce_Ch1_Valid", "bBondForce_Ch2_Valid", "bBondForce_Ch3_Valid",
         -10.0, 1500.0, 0.50),
        (3, "Ultrasonic Transducer 138 kHz Resonance Frequency Monitor", "[kHz]",
         "rUS_Frequency_Ch1", "rUS_Frequency_Ch2", "rUS_Frequency_Ch3",
         "bUS_Frequency_Ch1_Valid", "bUS_Frequency_Ch2_Valid", "bUS_Frequency_Ch3_Valid",
         130.0, 146.0, 0.40),
        (4, "Ultrasonic Transducer Drive Voltage-Current Phase Angle Detector", "[deg]",
         "rUS_PhaseAngle_Ch1", "rUS_PhaseAngle_Ch2", "rUS_PhaseAngle_Ch3",
         "bUS_PhaseAngle_Ch1_Valid", "bUS_PhaseAngle_Ch2_Valid", "bUS_PhaseAngle_Ch3_Valid",
         -90.0, 90.0, 0.35),
        (5, "Electronic Flame-Off EFO Spark Discharge Arc Voltage Feedback", "[V]",
         "rEFO_ArcVoltage_Ch1", "rEFO_ArcVoltage_Ch2", "rEFO_ArcVoltage_Ch3",
         "bEFO_ArcVoltage_Ch1_Valid", "bEFO_ArcVoltage_Ch2_Valid", "bEFO_ArcVoltage_Ch3_Valid",
         0.0, 2500.0, 0.30),
        (6, "Heated Vacuum Workholder Zone 1 Die Stage Thermocouple", "[deg C]",
         "rWorkholderTemp_Z1_Ch1", "rWorkholderTemp_Z1_Ch2", "rWorkholderTemp_Z1_Ch3",
         "bWorkholderTemp_Z1_Ch1_Valid", "bWorkholderTemp_Z1_Ch2_Valid", "bWorkholderTemp_Z1_Ch3_Valid",
         20.0, 320.0, 0.20),
        (7, "Heated Vacuum Workholder Zone 2 Leadframe Thermocouple", "[deg C]",
         "rWorkholderTemp_Z2_Ch1", "rWorkholderTemp_Z2_Ch2", "rWorkholderTemp_Z2_Ch3",
         "bWorkholderTemp_Z2_Ch1_Valid", "bWorkholderTemp_Z2_Ch2_Valid", "bWorkholderTemp_Z2_Ch3_Valid",
         20.0, 320.0, 0.20),
        (8, "Workholder Vacuum Chuck Differential Pressure Transducer", "[kPa]",
         "rWorkholderVacuum_Ch1", "rWorkholderVacuum_Ch2", "rWorkholderVacuum_Ch3",
         "bWorkholderVacuum_Ch1_Valid", "bWorkholderVacuum_Ch2_Valid", "bWorkholderVacuum_Ch3_Valid",
         -101.3, 0.0, 0.25)
    ]

    for idx, desc, unit, v1, v2, v3, ok1, ok2, ok3, min_val, max_val, slew_rate in triads:
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* TMR TRIAD {idx:02d}: {desc} {unit} *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* Signal Range & Hardware Plausibility Health Verification *)")
        a(f"rTempMathA := {v1};")
        a(f"rTempMathB := {v2};")
        a(f"rTempMathC := {v3};")
        a(f"aTMR_RawInputs[{idx}, 1] := rTempMathA;")
        a(f"aTMR_RawInputs[{idx}, 2] := rTempMathB;")
        a(f"aTMR_RawInputs[{idx}, 3] := rTempMathC;")
        a("")
        a(f"(* Channel 1 Health Verification *)")
        a(f"IF NOT ({ok1}) OR (rTempMathA < {min_val:8.2f}) OR (rTempMathA > {max_val:8.2f}) THEN")
        a(f"    aTMR_ChannelHealth[{idx}, 1] := FALSE;")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] AND 16#06; (* Clear Ch1 bit *)")
        a(f"ELSE")
        a(f"    aTMR_ChannelHealth[{idx}, 1] := TRUE;")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] OR 16#01; (* Set Ch1 bit *)")
        a(f"END_IF;")
        a("")
        a(f"(* Channel 2 Health Verification *)")
        a(f"IF NOT ({ok2}) OR (rTempMathB < {min_val:8.2f}) OR (rTempMathB > {max_val:8.2f}) THEN")
        a(f"    aTMR_ChannelHealth[{idx}, 2] := FALSE;")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] AND 16#05; (* Clear Ch2 bit *)")
        a(f"ELSE")
        a(f"    aTMR_ChannelHealth[{idx}, 2] := TRUE;")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] OR 16#02; (* Set Ch2 bit *)")
        a(f"END_IF;")
        a("")
        a(f"(* Channel 3 Health Verification *)")
        a(f"IF NOT ({ok3}) OR (rTempMathC < {min_val:8.2f}) OR (rTempMathC > {max_val:8.2f}) THEN")
        a(f"    aTMR_ChannelHealth[{idx}, 3] := FALSE;")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] AND 16#03; (* Clear Ch3 bit *)")
        a(f"ELSE")
        a(f"    aTMR_ChannelHealth[{idx}, 3] := TRUE;")
        a(f"    aTMR_DegradedMode[{idx}] := aTMR_DegradedMode[{idx}] OR 16#04; (* Set Ch3 bit *)")
        a(f"END_IF;")
        a("")

        a(f"(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)")
        a(f"IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[{idx}]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[{idx}]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[{idx}]) THEN")
        a(f"    aTMR_TimerET[{idx}] := aTMR_TimerET[{idx}] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    aTMR_TimerRun[{idx}] := TRUE;")
        a(f"    IF aTMR_TimerET[{idx}] >= aTMR_DiscTime[{idx}] THEN")
        a(f"        aTMR_TimerET[{idx}] := aTMR_DiscTime[{idx}];")
        a(f"        aTMR_DiscrepancyLatched[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    aTMR_TimerRun[{idx}] := FALSE;")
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
        a(f"    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)")
        a(f"        aTMR_TriadStatus[{idx}] := 0; (* Normal 3-Channel *)")
        a(f"        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN")
        a(f"            rTempMathD := rTempMathA;")
        a(f"        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN")
        a(f"            rTempMathD := rTempMathB;")
        a(f"        ELSE")
        a(f"            rTempMathD := rTempMathC;")
        a(f"        END_IF;")
        a(f"    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)")
        a(f"        aTMR_TriadStatus[{idx}] := 1; (* Degraded 2-Channel *)")
        a(f"        rTempMathD := 0.5 * (rTempMathA + rTempMathB);")
        a(f"    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)")
        a(f"        aTMR_TriadStatus[{idx}] := 1; (* Degraded 2-Channel *)")
        a(f"        rTempMathD := 0.5 * (rTempMathA + rTempMathC);")
        a(f"    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)")
        a(f"        aTMR_TriadStatus[{idx}] := 1; (* Degraded 2-Channel *)")
        a(f"        rTempMathD := 0.5 * (rTempMathB + rTempMathC);")
        a(f"    1: (* Only Ch1 Healthy: 1oo1 Fallback *)")
        a(f"        aTMR_TriadStatus[{idx}] := 2; (* Fallback 1-Channel *)")
        a(f"        rTempMathD := rTempMathA;")
        a(f"    2: (* Only Ch2 Healthy: 1oo1 Fallback *)")
        a(f"        aTMR_TriadStatus[{idx}] := 2; (* Fallback 1-Channel *)")
        a(f"        rTempMathD := rTempMathB;")
        a(f"    4: (* Only Ch3 Healthy: 1oo1 Fallback *)")
        a(f"        aTMR_TriadStatus[{idx}] := 2; (* Fallback 1-Channel *)")
        a(f"        rTempMathD := rTempMathC;")
        a(f"ELSE")
        a(f"    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)")
        a(f"    aTMR_TriadStatus[{idx}] := 3; (* Tripped Fault *)")
        a(f"    rTempMathD := aTMR_PrevVotedValue[{idx}];")
        a(f"END_CASE;")
        a("")

        a(f"(* Bumpless Slew Rate Limiter Filter *)")
        a(f"aTMR_VotedValue[{idx}] := aTMR_PrevVotedValue[{idx}] + {slew_rate:5.2f} * (rTempMathD - aTMR_PrevVotedValue[{idx}]);")
        a(f"aTMR_PrevVotedValue[{idx}] := aTMR_VotedValue[{idx}];")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* MAP 2oo3 VOTED OUTPUTS TO CYBER-PHYSICAL ENGINEERING PROCESS VARIABLES                                *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rVoted_Z_EncoderPos_um         := aTMR_VotedValue[1]; (* Voice Coil Z Glass Scale [um] *)")
    a("rVoted_BondForce_mN             := aTMR_VotedValue[2]; (* Bond Head Dynamic Force [mN] *)")
    a("rVoted_US_Frequency_kHz         := aTMR_VotedValue[3]; (* Transducer Resonance Frequency [kHz] *)")
    a("rVoted_US_PhaseAngle_deg        := aTMR_VotedValue[4]; (* Transducer V-I Phase Error [deg] *)")
    a("rVoted_EFO_ArcVoltage_V         := aTMR_VotedValue[5]; (* EFO Spark Plasma Arc Voltage [V] *)")
    a("rVoted_WorkholderTemp_Z1_degC   := aTMR_VotedValue[6]; (* Workholder Zone 1 Die Temp [deg C] *)")
    a("rVoted_WorkholderTemp_Z2_degC   := aTMR_VotedValue[7]; (* Workholder Zone 2 Leadframe Temp [deg C] *)")
    a("rVoted_WorkholderVacuum_kPa     := aTMR_VotedValue[8]; (* Workholder Vacuum Chuck Pressure [kPa] *)")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase1()
    print(f"Generated Phase 1: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
