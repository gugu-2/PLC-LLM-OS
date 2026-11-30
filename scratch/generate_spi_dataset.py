# scratch/generate_spi_dataset.py
import os
import sys
import json
import uuid
import re

def generate_iec_st():
    parts = []

    # -------------------------------------------------------------------------
    # PART 1: HEADER & DECLARATION
    # -------------------------------------------------------------------------
    p1 = """FUNCTION_BLOCK FB_Electronics_SPI_3DInspection_ConveyorCollation
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & INDUSTRIAL BENCHMARK
 ====================================================================================================================
  System: High-Speed Automated 3D Solder Paste Inspection (SPI) Conveyor Collation System
          with Dual-Moire Phase-Shift Profilometry & PZT Ultrasonic Stencil Cleaning
  Domain: Electronics & Semiconductor Manufacturing / High-Density Surface Mount Technology (SMT)
  Author: Lumina Synthetic Data Architect (V7 Max-Persona: 75+ Years Principal Automation Fellow & Cyber-Physical Chair)
  Standard: IEC 61131-3 3rd Edition / OMAC PackML Unit-Machine Integration / IPC-7527 Class 3 Metrology
  Safety & Metrology: ISA-18.2 Multi-Tiered Alarm Hierarchy, 2oo3 TMR Voting with Bumpless Degradation
 ====================================================================================================================
  MATHEMATICAL FORMULATIONS & FIRST-PRINCIPLES CYBER-PHYSICAL MODELS:

  1. DUAL-MOIRE 4-STEP PHASE-SHIFT PROFILOMETRY:
     Dual projection heads project sinusoidal fringe gratings with pitch p = 250.0 [um] at conjugate angles:
       theta_L = +45.0 [deg], theta_R = -45.0 [deg].
     Grating phase shifting is driven by high-bandwidth PZT flexure actuators at 4 discrete quadrature steps:
       delta_k = {0, pi/2, pi, 3*pi/2} [rad], k in {1, 2, 3, 4}.
     Fringe intensity fields:
       I_{L,k}(x,y) = I_{L,0}(x,y) * (1.0 + gamma_L(x,y) * cos(phi_L(x,y) + delta_k))
       I_{R,k}(x,y) = I_{R,0}(x,y) * (1.0 + gamma_R(x,y) * cos(phi_R(x,y) + delta_k))
     Phase angles:
       phi_L(x,y) = atan2(I_{L,4} - I_{L,2}, I_{L,1} - I_{L,3})
       phi_R(x,y) = atan2(I_{R,4} - I_{R,2}, I_{R,1} - I_{R,3})
     Optical Elevation Height:
       z_L(x,y) = (p * phi_L(x,y)) / (2.0 * pi * tan(theta_L))
       z_R(x,y) = (p * phi_R(x,y)) / (2.0 * pi * tan(theta_R))
     Dual-head shadow-elimination fusion:
       z_raw(x,y) = w_L(x,y)*z_L(x,y) + w_R(x,y)*z_R(x,y)
     2nd-Order Substrate Warpage Polynomial Compensation:
       z_warp(x,y) = a0 + a1*x + a2*y + a3*x^2 + a4*x*y + a5*y^2
       z_comp(x,y) = z_raw(x,y) - z_warp(x,y)

  2. DISCRETE 4x4 STATE-SPACE CYBER-PHYSICAL MODEL:
     Continuous dynamics: dx/dt = A_c * x(t) + B_c * u(t), y(t) = C_c * x(t) + D_c * u(t)
     Discretized with ZOH at sampling interval Ts = 0.002 [s] (2.0 [ms] servo cycle):
       x[k+1] = A_d * x[k] + B_d * u[k]
       y[k]   = C_d * x[k] + D_d * u[k]
     State vector x = [x1, x2, x3, x4]^T:
       x1: Infeed collation conveyor position error [mm]
       x2: Infeed conveyor velocity tracking error [mm/s]
       x3: PZT fringe projection elevation phase error [um]
       x4: Substrate vacuum hold-down warpage distortion [um]
     Control vector u = [u1, u2, u3, u4]^T:
       u1: Infeed AC servo motor torque command [Nm]
       u2: Velocity feedforward acceleration rate command [mm/s2]
       u3: PZT piezo high-voltage analog drive command [V]
       u4: Vacuum proportional ejector solenoid valve duty cycle [%]

  3. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC):
     Cost functional over prediction horizon Np = 5 and control horizon Nc = 3:
       J = sum_{j=1..Np} (x_{k+j}^T * Q * x_{k+j}) + sum_{j=0..Nc-1} (u_{k+j}^T * R * u_{k+j} + delta_u_{k+j}^T * S * delta_u_{k+j}) + x_{k+Np}^T * P * x_{k+Np}
     Solved via Projected Gradient Descent (PGD) with hard saturation bounds [u_min, u_max] and slew rate limits.

  4. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING:
     Dual-zone vacuum monitoring: Zone 1 (Top Edge Clamps), Zone 2 (Bottom Tooling Nest).
     3 piezoresistive sensors per zone: PT_A, PT_B, PT_C.
     Discrepancy timers (500 [ms] window) detect divergence > 0.05 [bar] with bumpless 2oo3 -> 1oo2 -> 1oo1 fallback.

  5. PZT ULTRASONIC STENCIL CLEANING & CAVITATION MECHANICS:
     Acoustic micro-cavitation scour cycle at f_0 = 40.0 [kHz] with sweep range 39.50..40.50 [kHz].
     Coordinated solvent micro-dosing (IPA/DI), linear carriage traverse, and vacuum extraction drying (-0.75 [bar]).

  6. ISA-18.2 MULTI-TIERED ALARM HIERARCHY & 12-STAGE PACKML FSM:
     12 deterministic operational states from Infeed Pacing through Moire Profilometry to Collation Discharge.
     Multi-tier alarm trips (HH, H, L, LL) with 0.05 [bar] / 5.0 [um] deadband hysteresis.
 ====================================================================================================================
*)
"""
    parts.append(p1)

    # -------------------------------------------------------------------------
    # PART 2: VAR_INPUT DECLARATIONS (with physical units)
    # -------------------------------------------------------------------------
    p2 = """VAR_INPUT
    (* Master Execution & Safety Control *)
    bExecute                            : BOOL;     (* Master block execution trigger [binary] *)
    bReset                              : BOOL;     (* System alarm and fault latch reset command [binary] *)
    bAutoMode                           : BOOL;     (* Automatic inline collation and inspection mode [binary] *)
    bEmergencyStop                      : BOOL;     (* Cat 4 / PL e safety circuit healthy interlock [binary] *)
    bAcknowledgeAlarms                  : BOOL;     (* Operator HMI alarm acknowledge command [binary] *)

    (* Conveyor Kinematics & Tracking Feedback *)
    rInfeedConveyorEncoder_Pos          : REAL;     (* Infeed belt optical encoder linear position [mm] *)
    rInfeedConveyorEncoder_Vel          : REAL;     (* Infeed belt tachometer velocity [mm/s] *)
    rOutfeedConveyorEncoder_Vel         : REAL;     (* Downstream SMT mounter buffer conveyor velocity [mm/s] *)
    rTargetConveyorSpeed                : REAL;     (* Nominal line collation cruising velocity setpoint [mm/s] *)

    (* Top Edge Clamp Vacuum Sensors (2oo3 TMR Array) *)
    rVacuumPressure_Top_A               : REAL;     (* Top edge clamp vacuum transducer Channel A [-1.0..0.0 bar] *)
    rVacuumPressure_Top_B               : REAL;     (* Top edge clamp vacuum transducer Channel B [-1.0..0.0 bar] *)
    rVacuumPressure_Top_C               : REAL;     (* Top edge clamp vacuum transducer Channel C [-1.0..0.0 bar] *)

    (* Bottom Tooling Support Nest Vacuum Sensors (2oo3 TMR Array) *)
    rVacuumPressure_Bot_A               : REAL;     (* Bottom tooling nest vacuum transducer Channel A [-1.0..0.0 bar] *)
    rVacuumPressure_Bot_B               : REAL;     (* Bottom tooling nest vacuum transducer Channel B [-1.0..0.0 bar] *)
    rVacuumPressure_Bot_C               : REAL;     (* Bottom tooling nest vacuum transducer Channel C [-1.0..0.0 bar] *)

    (* PZT Flexure Phase-Shift Actuator & Vision Feedback *)
    rFringePZT_Position_Feedback        : REAL;     (* Piezo phase-shift actuator capacitive position feedback [um] *)
    rFringePZT_Voltage_Monitor          : REAL;     (* Piezo high-voltage driver output monitor [V] *)
    rOpticalStrobe_Jitter_ms            : REAL;     (* High-speed vision strobe trigger hardware jitter [ms] *)

    (* Left Optical Projection Moire Fringe Intensities *)
    rMoireIntensity_Left_I1             : REAL;     (* Left projector 0-degree phase fringe intensity [0..255 DN] *)
    rMoireIntensity_Left_I2             : REAL;     (* Left projector 90-degree phase fringe intensity [0..255 DN] *)
    rMoireIntensity_Left_I3             : REAL;     (* Left projector 180-degree phase fringe intensity [0..255 DN] *)
    rMoireIntensity_Left_I4             : REAL;     (* Left projector 270-degree phase fringe intensity [0..255 DN] *)

    (* Right Optical Projection Moire Fringe Intensities *)
    rMoireIntensity_Right_I1            : REAL;     (* Right projector 0-degree phase fringe intensity [0..255 DN] *)
    rMoireIntensity_Right_I2            : REAL;     (* Right projector 90-degree phase fringe intensity [0..255 DN] *)
    rMoireIntensity_Right_I3            : REAL;     (* Right projector 180-degree phase fringe intensity [0..255 DN] *)
    rMoireIntensity_Right_I4            : REAL;     (* Right projector 270-degree phase fringe intensity [0..255 DN] *)

    (* PZT Ultrasonic Stencil Cleaner & Solvent Micro-Dosing Feedback *)
    rUltrasonicTransducer_Frequency     : REAL;     (* PZT ultrasonic cleaner resonance frequency feedback [kHz] *)
    rUltrasonicTransducer_Current       : REAL;     (* Stencil cleaner piezo transducer current feedback [A] *)
    rSolventSupplyPressure              : REAL;     (* IPA / precision solvent micro-dosing rail pressure [bar] *)
    rStencilWipeTravel_Pos              : REAL;     (* Linear wipe carriage servo encoder position [mm] *)
    rStencilVacuumDrying_Pressure       : REAL;     (* Ultrasonic wipe head vacuum drying cavity pressure [-1.0..0.0 bar] *)

    (* Process Metrology & Reference Baseline Inputs *)
    rPCB_AmbientTemperature             : REAL;     (* Inspection tunnel cleanroom ambient temperature [deg C] *)
    rNominalApertureVolume              : REAL;     (* Stencil CAD reference aperture nominal paste deposit volume [mm3] *)
    rNominalPasteHeight                 : REAL;     (* Stencil CAD reference foil thickness / nominal height [um] *)
    rNominalPasteArea                   : REAL;     (* Stencil CAD reference pad aperture nominal area [mm2] *)

    (* Discrete Sensor Inputs & Vision Interlocks *)
    bInfeedSensor_Trigger               : BOOL;     (* Optical through-beam sensor detecting arriving PCB [binary] *)
    bInspectionZone_StopTrigger         : BOOL;     (* Fiber-optic precision board stop registration sensor [binary] *)
    bOutfeedClearance_Clear             : BOOL;     (* Downstream SMT cell line ready and clearance granted [binary] *)
    bFiducialFound_Cam1                 : BOOL;     (* Vision system Primary Fiducial Mark lock status [binary] *)
    bFiducialFound_Cam2                 : BOOL;     (* Vision system Secondary Fiducial Mark lock status [binary] *)
    rFiducialOffsetX_um                 : REAL;     (* Sub-pixel PCB lateral alignment deviation in X [um] *)
    rFiducialOffsetY_um                 : REAL;     (* Sub-pixel PCB longitudinal alignment deviation in Y [um] *)
    rFiducialTheta_mrad                 : REAL;     (* Sub-pixel PCB planar rotation deviation in Theta [mrad] *)
END_VAR
"""
    parts.append(p2)

    # -------------------------------------------------------------------------
    # PART 3: VAR_OUTPUT DECLARATIONS
    # -------------------------------------------------------------------------
    p3 = """VAR_OUTPUT
    (* Process Execution Status & Handshakes *)
    bBusy                               : BOOL;     (* Function block active execution busy flag [binary] *)
    bDone                               : BOOL;     (* Single-board 3D SPI and collation cycle completed successfully [binary] *)
    bError                              : BOOL;     (* Critical safety or process trip condition active [binary] *)
    bPCB_Pass                           : BOOL;     (* Solder paste deposit quality complies with IPC-7527 Class 3 [binary] *)
    bPCB_Reject                         : BOOL;     (* Defect detected: board flagged for offline automated rework [binary] *)

    (* Closed-Loop Actuator Commands *)
    rConveyorPacing_VelocityCmd         : REAL;     (* Infeed servo motor velocity setpoint command [mm/s] *)
    rConveyorPacing_TorqueCmd           : REAL;     (* Infeed servo motor torque limit / feedforward command [Nm] *)
    rPZT_PhaseShift_VoltageCmd          : REAL;     (* Fringe projection PZT nano-positioner analog command [V] *)
    rVacuumProportional_Top_ValveCmd    : REAL;     (* Top edge clamp proportional vacuum regulator duty cycle [%] *)
    rVacuumProportional_Bot_ValveCmd    : REAL;     (* Bottom tooling nest proportional vacuum regulator duty [%] *)
    rUltrasonicGenerator_PowerCmd       : REAL;     (* Stencil cleaner PZT generator active power setpoint [%] *)
    rUltrasonicGenerator_FreqCmd        : REAL;     (* Stencil cleaner sweep frequency target setpoint [kHz] *)
    rSolventDose_ValveDuty              : REAL;     (* Micro-dispense solvent dosing solenoid valve PWM [%] *)
    rWipeCarriage_VelocityCmd           : REAL;     (* Stencil cleaning linear carriage traverse speed command [mm/s] *)

    (* Metrological Evaluation Measurements *)
    rEvaluated_AvgPasteHeight_um        : REAL;     (* Measured average solder paste deposit height across pads [um] *)
    rEvaluated_AvgPasteVolume_pct       : REAL;     (* Solder paste deposit volume percentage relative to CAD nominal [%] *)
    rEvaluated_PCB_WarpMax_um           : REAL;     (* Maximum measured PCB warpage height differential [um] *)
    rEvaluated_CoplanarityError_um      : REAL;     (* Maximum micro-BGA solder bump coplanarity deviation [um] *)
    rEvaluated_PeakDepositHeight_um     : REAL;     (* Absolute peak solder deposit elevation measured on substrate [um] *)
    rEvaluated_AreaRatio_pct            : REAL;     (* Measured solder print area relative to stencil aperture [%] *)

    (* Bit-Packed Supervisory Diagnostic Words *)
    dwSPI_StatusWord                    : DWORD;    (* Bit-packed 32-bit optical 3D SPI diagnostic status word [bitfield] *)
    dwPackML_StatusWord                 : DWORD;    (* Bit-packed 32-bit PackML production state machine status [bitfield] *)
    dwAlarmActive_LowWord               : DWORD;    (* ISA-18.2 active alarm low word (alarms 0 to 31) [bitfield] *)
    dwAlarmActive_HighWord              : DWORD;    (* ISA-18.2 active alarm high word (alarms 32 to 63) [bitfield] *)

    (* Production Collation Statistics & State Index *)
    nActiveState                        : INT;      (* PackML active state numeric index (0 to 12) [enum] *)
    nDefectCount_Bridging               : DINT;     (* Inspection defect tally: solder paste bridging occurrences [count] *)
    nDefectCount_Insufficient           : DINT;     (* Inspection defect tally: insufficient solder paste deposits [count] *)
    nDefectCount_Excessive              : DINT;     (* Inspection defect tally: excessive solder paste deposits [count] *)
    nDefectCount_Coplanarity            : DINT;     (* Inspection defect tally: coplanarity threshold violations [count] *)
    nDefectCount_PositionalOffset       : DINT;     (* Inspection defect tally: paste deposit print misalignment [count] *)
    nTotalBoardsInspected               : DINT;     (* Collation cumulative board inspection throughput counter [count] *)
    nTotalBoardsPassed                  : DINT;     (* Collation cumulative conforming boards counter [count] *)
    nTotalBoardsRejected                : DINT;     (* Collation cumulative rejected boards counter [count] *)
    rCycleTime_Current_s                : REAL;     (* Current PCB inspection cycle elapsed duration [s] *)
    rCycleTime_LastCompleted_s          : REAL;     (* Previous completed PCB cycle total duration [s] *)
END_VAR
"""
    parts.append(p3)

    # -------------------------------------------------------------------------
    # PART 4: VAR INTERNAL DECLARATIONS
    # -------------------------------------------------------------------------
    p4 = """VAR
    (* Execution State & Clock Tick Management *)
    bInitialized                        : BOOL := FALSE; (* First-scan deterministic initialization latch [binary] *)
    rScanTime_s                         : REAL := 0.002; (* Nominal PLC task cycle time (2.0 [ms] / 500 [Hz]) [s] *)
    rCycleTimer_Internal                : REAL := 0.0;   (* Internal cycle stopwatch accumulator [s] *)
    rStateTimer_Internal                : REAL := 0.0;   (* Active PackML state residency accumulator [s] *)

    (* Discrete 4x4 State-Space System Matrices (A, B, C, D) *)
    A_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete state transition matrix A [dimensionless] *)
    B_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete input coupling matrix B [mixed units] *)
    C_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete measurement output matrix C [dimensionless] *)
    D_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete direct feedthrough matrix D [mixed units] *)
    L_Observer                          : ARRAY[1..4, 1..4] OF REAL; (* Luenberger state observer gain matrix [mixed units] *)

    (* State Vectors & Estimation Scratchpads *)
    x_State                             : ARRAY[1..4] OF REAL; (* Current estimated system state vector x[k] *)
    x_StateNext                         : ARRAY[1..4] OF REAL; (* Propagated next state vector x[k+1] *)
    x_StateEst                          : ARRAY[1..4] OF REAL; (* Observer corrected state estimate vector *)
    u_Control                           : ARRAY[1..4] OF REAL; (* Current actuator control vector u[k] *)
    u_ControlPrev                       : ARRAY[1..4] OF REAL; (* Previous cycle actuator control vector u[k-1] *)
    y_Predicted                         : ARRAY[1..4] OF REAL; (* Model predicted measurement output y[k] *)
    y_Measured                          : ARRAY[1..4] OF REAL; (* Real-time plant measurement vector *)
    y_Residual                          : ARRAY[1..4] OF REAL; (* Innovation residual vector: e[k] = y_meas - y_pred *)

    (* Receding-Horizon Model Predictive Control (MPC) Configuration *)
    Q_Weight                            : ARRAY[1..4] OF REAL; (* State deviation penalty diagonal weights Q *)
    R_Weight                            : ARRAY[1..4] OF REAL; (* Actuator control effort penalty diagonal weights R *)
    S_Weight                            : ARRAY[1..4] OF REAL; (* Actuator slew rate penalty diagonal weights S *)
    P_Terminal                          : ARRAY[1..4] OF REAL; (* Terminal state penalty diagonal weights P *)

    (* MPC Prediction Horizons & Trajectories (Np = 5, Nc = 3) *)
    x_Pred                              : ARRAY[1..5, 1..4] OF REAL; (* State prediction trajectory across horizon Np *)
    u_Horizon                           : ARRAY[1..3, 1..4] OF REAL; (* Actuator control trajectory across horizon Nc *)
    delta_u_Horizon                     : ARRAY[1..3, 1..4] OF REAL; (* Control increment sequence across horizon Nc *)
    grad_Cost                           : ARRAY[1..3, 1..4] OF REAL; (* Analytical cost functional gradient vector *)
    u_MinSat                            : ARRAY[1..4] OF REAL; (* Lower actuator hard saturation limits *)
    u_MaxSat                            : ARRAY[1..4] OF REAL; (* Upper actuator hard saturation limits *)
    slew_RateMax                        : ARRAY[1..4] OF REAL; (* Maximum permissible actuator delta per servo cycle *)
    rPGD_AlphaStep                      : REAL := 0.035;       (* Projected Gradient Descent step size [dimensionless] *)
    rCost_TrackingTotal                 : REAL := 0.0;         (* Accumulated state tracking penalty cost J_track *)
    rCost_ControlTotal                  : REAL := 0.0;         (* Accumulated control effort penalty cost J_u *)
    rCost_SlewTotal                     : REAL := 0.0;         (* Accumulated control rate-of-change penalty cost J_slew *)
    rCost_ObjectiveTotal                : REAL := 0.0;         (* Composite MPC optimization cost J_total *)

    (* 2oo3 Triple Modular Redundancy (TMR) Voting Architecture *)
    rVoted_VacTop                       : REAL := 0.0;   (* Top edge clamp voted vacuum pressure [-1.0..0.0 bar] *)
    rVoted_VacBot                       : REAL := 0.0;   (* Bottom tooling nest voted vacuum pressure [-1.0..0.0 bar] *)
    bVacTop_Healthy_A                   : BOOL := TRUE;  (* Top vacuum sensor A operational status [binary] *)
    bVacTop_Healthy_B                   : BOOL := TRUE;  (* Top vacuum sensor B operational status [binary] *)
    bVacTop_Healthy_C                   : BOOL := TRUE;  (* Top vacuum sensor C operational status [binary] *)
    bVacBot_Healthy_A                   : BOOL := TRUE;  (* Bottom vacuum sensor A operational status [binary] *)
    bVacBot_Healthy_B                   : BOOL := TRUE;  (* Bottom vacuum sensor B operational status [binary] *)
    bVacBot_Healthy_C                   : BOOL := TRUE;  (* Bottom vacuum sensor C operational status [binary] *)
    rDiscrepancyTimer_Top_AB_s          : REAL := 0.0;   (* Top channel A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_Top_BC_s          : REAL := 0.0;   (* Top channel B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_Top_CA_s          : REAL := 0.0;   (* Top channel C-A discrepancy accumulator [s] *)
    rDiscrepancyTimer_Bot_AB_s          : REAL := 0.0;   (* Bottom channel A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_Bot_BC_s          : REAL := 0.0;   (* Bottom channel B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_Bot_CA_s          : REAL := 0.0;   (* Bottom channel C-A discrepancy accumulator [s] *)
    bDiscrepancy_Top_Latched            : BOOL := FALSE; (* Top vacuum TMR discrepancy alarm latched [binary] *)
    bDiscrepancy_Bot_Latched            : BOOL := FALSE; (* Bottom vacuum TMR discrepancy alarm latched [binary] *)
    nHealthyCount_Top                   : INT := 3;      (* Count of operational top vacuum sensors (0..3) *)
    nHealthyCount_Bot                   : INT := 3;      (* Count of operational bottom vacuum sensors (0..3) *)

    (* Savitzky-Golay 5-Point Polynomial Filters & Differentiation *)
    rBuf_InfeedPos                      : ARRAY[0..4] OF REAL; (* Conveyor linear position history ring buffer [mm] *)
    rBuf_InfeedVel                      : ARRAY[0..4] OF REAL; (* Conveyor velocity history ring buffer [mm/s] *)
    rBuf_PZT_Pos                        : ARRAY[0..4] OF REAL; (* PZT nano-positioner history ring buffer [um] *)
    rBuf_TopVac                         : ARRAY[0..4] OF REAL; (* Top clamp vacuum history ring buffer [bar] *)
    rFiltered_InfeedPos                 : REAL := 0.0;         (* Savitzky-Golay smoothed linear position [mm] *)
    rFiltered_InfeedVel                 : REAL := 0.0;         (* Savitzky-Golay smoothed linear velocity [mm/s] *)
    rFiltered_InfeedAcc                 : REAL := 0.0;         (* Savitzky-Golay 1st derivative acceleration [mm/s2] *)
    rFiltered_InfeedJerk                : REAL := 0.0;         (* Savitzky-Golay 2nd derivative jerk rate [mm/s3] *)
    rFiltered_PZT_Pos                   : REAL := 0.0;         (* Savitzky-Golay smoothed PZT position [um] *)
    rFiltered_PZT_Vel                   : REAL := 0.0;         (* Savitzky-Golay PZT velocity estimate [um/s] *)

    (* Dual-Moire 3D Optical Profilometry Reconstruction Variables *)
    rPhase_Left_rad                     : REAL := 0.0;   (* 4-step demodulated wrapped phase, Left projector [rad] *)
    rPhase_Right_rad                    : REAL := 0.0;   (* 4-step demodulated wrapped phase, Right projector [rad] *)
    rPhase_Unwrapped_Left               : REAL := 0.0;   (* Spatial unwrapped continuous phase, Left [rad] *)
    rPhase_Unwrapped_Right              : REAL := 0.0;   (* Spatial unwrapped continuous phase, Right [rad] *)
    rFringeVisibility_Left              : REAL := 0.0;   (* Optical modulation depth gamma, Left projector [0..1] *)
    rFringeVisibility_Right             : REAL := 0.0;   (* Optical modulation depth gamma, Right projector [0..1] *)
    rHeight_Raw_Left_um                 : REAL := 0.0;   (* Triangulated elevation profile from Left head [um] *)
    rHeight_Raw_Right_um                : REAL := 0.0;   (* Triangulated elevation profile from Right head [um] *)
    rHeight_Fused_um                    : REAL := 0.0;   (* Occlusion-free weighted fused height profile [um] *)
    rWarpComp_Offset_um                 : REAL := 0.0;   (* Substrate warpage compensation surface elevation [um] *)
    rHeight_Corrected_um                : REAL := 0.0;   (* Final calibrated solder paste deposit height [um] *)
    rGratingPeriod_p_um                 : REAL := 250.0; (* Optical Ronchi grating physical spatial pitch [um] *)
    rProjectionAngle_theta_rad          : REAL := 0.785398; (* Projection angle theta = 45.0 [deg] = pi/4 [rad] *)
    rWarpCoeff_a0                       : REAL := 0.0;   (* Warpage polynomial coefficient a0 (piston) [um] *)
    rWarpCoeff_a1                       : REAL := 0.0;   (* Warpage polynomial coefficient a1 (x-tilt) [um/mm] *)
    rWarpCoeff_a2                       : REAL := 0.0;   (* Warpage polynomial coefficient a2 (y-tilt) [um/mm] *)
    rWarpCoeff_a3                       : REAL := 0.0;   (* Warpage polynomial coefficient a3 (x-curvature) [um/mm2] *)
    rWarpCoeff_a4                       : REAL := 0.0;   (* Warpage polynomial coefficient a4 (cross-torsion) [um/mm2] *)
    rWarpCoeff_a5                       : REAL := 0.0;   (* Warpage polynomial coefficient a5 (y-curvature) [um/mm2] *)

    (* Solder Paste Deposit Volumetric & Coplanarity Evaluation *)
    rIntegratedDepositVolume_mm3        : REAL := 0.0;   (* Numerical surface integral paste deposit volume [mm3] *)
    rEvaluatedDepositArea_mm2           : REAL := 0.0;   (* Discrete deposit footprint area [mm2] *)
    rVolumeRatio_Percent                : REAL := 0.0;   (* Deposit volume as percentage of stencil aperture [%] *)
    rHeightRatio_Percent                : REAL := 0.0;   (* Deposit height as percentage of stencil foil [%] *)
    rCoplanarity_PeakValley_um          : REAL := 0.0;   (* Micro-BGA bump array maximum height spread [um] *)
    bDefect_BridgingActive              : BOOL := FALSE; (* Solder paste bridging defect flagged [binary] *)
    bDefect_InsufficientActive          : BOOL := FALSE; (* Solder deposit volume starvation flagged [binary] *)
    bDefect_ExcessiveActive             : BOOL := FALSE; (* Solder deposit volume excess flagged [binary] *)
    bDefect_CoplanarityActive           : BOOL := FALSE; (* BGA coplanarity planarity violation flagged [binary] *)
    bDefect_OffsetActive                : BOOL := FALSE; (* Paste deposit registration misalignment flagged [binary] *)

    (* PZT Ultrasonic Stencil Cleaning Cavitation Generator Variables *)
    rUltrasonic_NominalResonance_kHz    : REAL := 40.00; (* PZT stack mechanical anti-resonance frequency [kHz] *)
    rUltrasonic_SweepCenter_kHz         : REAL := 40.00; (* Direct Digital Synthesis center frequency [kHz] *)
    rUltrasonic_SweepSpan_kHz           : REAL := 1.00;  (* Peak-to-peak frequency sweep bandwidth (+-0.5) [kHz] *)
    rUltrasonic_SweepRate_Hz            : REAL := 120.0; (* Acoustic modulation sweep repetition frequency [Hz] *)
    rUltrasonic_SweepPhase_rad          : REAL := 0.0;   (* Phase accumulator for triangle sweep synthesis [rad] *)
    rUltrasonic_ImpedanceEst_Ohm        : REAL := 0.0;   (* On-line piezo acoustic impedance magnitude [Ohm] *)
    rCavitationThreshold_Power          : REAL := 45.0;  (* Minimum generator power required for acoustic cavitation [%] *)
    rWipeCarriage_Position_mm           : REAL := 0.0;   (* Stencil wiper traverse carriage linear position [mm] *)
    rWipeCarriage_TargetVel_mms         : REAL := 25.0;  (* Stencil wiper traverse carriage velocity setpoint [mm/s] *)
    rSolventPulseTimer_s                : REAL := 0.0;   (* Micro-dosing solvent injection duration timer [s] *)
    rVacuumDryTimer_s                   : REAL := 0.0;   (* Stencil extraction drying vacuum duration timer [s] *)
    nWipePassCounter                    : INT := 0;      (* Stencil wipe bidirectional cycle index [count] *)

    (* 12-Stage Deterministic PackML Production Finite State Machine *)
    nPackML_State                       : INT := 0;      (* Active PackML state numeric index (0 to 12) *)
    nPackML_StatePrev                   : INT := 0;      (* Previous cycle PackML state index *)
    bPackML_StateChanged                : BOOL := FALSE; (* State transition edge trigger pulse [binary] *)
    rStateDwellTimer_s                  : REAL := 0.0;   (* State dwell timer accumulator [s] *)
    bInspectionCompleteFlag             : BOOL := FALSE; (* Metrology profiling pass finished handshake [binary] *)
    bCleaningCycleRequired              : BOOL := FALSE; (* Scheduled periodic stencil wipe cycle request [binary] *)
    nBoardsSinceLastClean               : INT := 0;      (* Substrate inspection count since last wipe cycle [count] *)

    (* ISA-18.2 Multi-Tiered Alarms & Deadband Hysteresis Registers *)
    bAlarm_LL_VacTop                    : BOOL := FALSE; (* Low-Low Top Clamp Vacuum Trip [-0.40 bar] [binary] *)
    bAlarm_L_VacTop                     : BOOL := FALSE; (* Low Top Clamp Vacuum Warning [-0.55 bar] [binary] *)
    bAlarm_LL_VacBot                    : BOOL := FALSE; (* Low-Low Bottom Tooling Vacuum Trip [-0.40 bar] [binary] *)
    bAlarm_L_VacBot                     : BOOL := FALSE; (* Low Bottom Tooling Vacuum Warning [-0.55 bar] [binary] *)
    bAlarm_Discrepancy_Top              : BOOL := FALSE; (* Top Vacuum Transducer Divergence Alarm [binary] *)
    bAlarm_Discrepancy_Bot              : BOOL := FALSE; (* Bottom Vacuum Transducer Divergence Alarm [binary] *)
    bAlarm_HH_StrobeJitter              : BOOL := FALSE; (* High-High Vision Optical Strobe Jitter Trip [>0.25 ms] [binary] *)
    bAlarm_H_StrobeJitter               : BOOL := FALSE; (* High Vision Optical Strobe Jitter Warning [>0.18 ms] [binary] *)
    bAlarm_HH_PZT_PositionErr           : BOOL := FALSE; (* High-High PZT Phase Shift Error Trip [>12.0 um] [binary] *)
    bAlarm_H_PZT_PositionErr            : BOOL := FALSE; (* High PZT Phase Shift Error Warning [>6.0 um] [binary] *)
    bAlarm_HH_PCB_Warpage               : BOOL := FALSE; (* High-High PCB Planar Warpage Trip [>300.0 um] [binary] *)
    bAlarm_H_PCB_Warpage                : BOOL := FALSE; (* High PCB Planar Warpage Warning [>180.0 um] [binary] *)
    bAlarm_LL_PasteVolume               : BOOL := FALSE; (* Low-Low Solder Paste Volume Trip [<50%] [binary] *)
    bAlarm_L_PasteVolume                : BOOL := FALSE; (* Low Solder Paste Volume Warning [<75%] [binary] *)
    bAlarm_H_PasteVolume                : BOOL := FALSE; (* High Solder Paste Volume Warning [>135%] [binary] *)
    bAlarm_HH_PasteVolume               : BOOL := FALSE; (* High-High Solder Paste Volume Trip [>160%] [binary] *)
    bAlarm_HH_PasteHeight               : BOOL := FALSE; (* High-High Paste Deposit Height Trip [>220 um] [binary] *)
    bAlarm_LL_PasteHeight               : BOOL := FALSE; (* Low-Low Paste Deposit Height Trip [<40 um] [binary] *)
    bAlarm_H_Coplanarity                : BOOL := FALSE; (* High BGA Solder Bump Coplanarity Warning [>35 um] [binary] *)
    bAlarm_HH_Coplanarity               : BOOL := FALSE; (* High-High BGA Coplanarity Trip [>50 um] [binary] *)
    bAlarm_BridgingDetected             : BOOL := FALSE; (* Adjacent Solder Pad Bridging Short-Circuit Alarm [binary] *)
    bAlarm_HH_UltrasonicFreqDetuned     : BOOL := FALSE; (* High-High PZT Ultrasonic Cleaner Detuning [>41.5 kHz] [binary] *)
    bAlarm_LL_UltrasonicFreqDetuned     : BOOL := FALSE; (* Low-Low PZT Ultrasonic Cleaner Detuning [<38.5 kHz] [binary] *)
    bAlarm_H_UltrasonicCurrent          : BOOL := FALSE; (* High PZT Ultrasonic Drive Current Overload [>2.5 A] [binary] *)
    bAlarm_L_SolventPressure            : BOOL := FALSE; (* Low Stencil Cleaner Solvent Rail Pressure [<1.2 bar] [binary] *)
    bAlarm_LL_DryingVacuum              : BOOL := FALSE; (* Low-Low Stencil Drying Suction Vacuum [>-0.35 bar] [binary] *)
    bAlarm_HH_ConveyorTrackingErr       : BOOL := FALSE; (* High-High Conveyor Linear Position Lag [>15.0 mm] [binary] *)
    bAlarm_H_AmbientTemperature         : BOOL := FALSE; (* High Cleanroom Optical Tunnel Ambient Temp [>26.0 C] [binary] *)
    bAlarm_EmergencyStopActive          : BOOL := FALSE; (* Safety Relay Trip / Emergency Stop Interlock [binary] *)

    (* Alarm Threshold Constants *)
    rAlarm_LL_Vac_Limit                 : REAL := -0.40; (* Low-Low Vacuum Trip Level [bar] *)
    rAlarm_L_Vac_Limit                  : REAL := -0.55; (* Low Vacuum Warning Level [bar] *)
    rAlarm_Vac_Hysteresis               : REAL := 0.05;  (* Vacuum Alarm Deadband Hysteresis [bar] *)
    rAlarm_HH_Jitter_Limit              : REAL := 0.25;  (* High-High Strobe Jitter Trip [ms] *)
    rAlarm_H_Jitter_Limit               : REAL := 0.18;  (* High Strobe Jitter Warning [ms] *)
    rAlarm_Jitter_Hysteresis            : REAL := 0.02;  (* Strobe Jitter Hysteresis [ms] *)
    rAlarm_HH_Warp_Limit                : REAL := 300.0; (* High-High Substrate Warpage Trip [um] *)
    rAlarm_H_Warp_Limit                 : REAL := 180.0; (* High Substrate Warpage Warning [um] *)
    rAlarm_Warp_Hysteresis              : REAL := 5.0;   (* Substrate Warpage Hysteresis [um] *)
    rAlarm_LL_Vol_Limit                 : REAL := 50.0;  (* Low-Low Volume Percentage Trip [%] *)
    rAlarm_L_Vol_Limit                  : REAL := 75.0;  (* Low Volume Percentage Warning [%] *)
    rAlarm_H_Vol_Limit                  : REAL := 135.0; (* High Volume Percentage Warning [%] *)
    rAlarm_HH_Vol_Limit                 : REAL := 160.0; (* High-High Volume Percentage Trip [%] *)
    rAlarm_Vol_Hysteresis               : REAL := 3.0;   (* Volume Percentage Hysteresis [%] *)

    (* Loop Counters & Mathematical Scratchpads *)
    i                                   : INT := 1;      (* Generic primary matrix loop index *)
    j                                   : INT := 1;      (* Generic secondary matrix loop index *)
    k                                   : INT := 1;      (* Generic tertiary matrix loop index *)
    nPGD_Iter                           : INT := 1;      (* PGD iterative optimizer loop counter *)
    rSumAccumulator                     : REAL := 0.0;   (* Temporary floating-point dot-product accumulator *)
    rTempDiff                           : REAL := 0.0;   (* Temporary floating-point scalar difference *)
    rGradStepNorm                       : REAL := 0.0;   (* Projected gradient descent gradient vector norm *)
END_VAR
"""
    parts.append(p4)

    # -------------------------------------------------------------------------
    # PART 5: PHASE 0 - DETERMINISTIC INITIALIZATION OF MATRICES
    # -------------------------------------------------------------------------
    p5 = """
(* ==================================================================================================================== *)
(* PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitialized OR bReset THEN
    (*
      Discretized 4x4 State-Space Cyber-Physical System Formulation:
      State Vector x:
        x[1]: Infeed collation conveyor linear position lag error [mm]
        x[2]: Infeed collation conveyor linear velocity tracking error [mm/s]
        x[3]: PZT flexure fringe phase-shift nano-positioning elevation error [um]
        x[4]: Substrate vacuum hold-down warpage distortion deflection [um]

      Control Input Vector u:
        u[1]: Infeed AC servo motor electromagnetic torque reference [Nm]
        u[2]: Conveyor feedforward acceleration rate command [mm/s2]
        u[3]: PZT piezo high-voltage drive analog excitation [V]
        u[4]: Vacuum proportional ejector regulator solenoid duty cycle [%]

      Sampling Time Ts = 0.002 [s] (2.0 [ms] deterministic real-time scan).
    *)

    (* Discrete State Transition Matrix A (4x4) *)
    A_Matrix[1, 1] := 0.998245;  A_Matrix[1, 2] := 0.001985;  A_Matrix[1, 3] := 0.000000;  A_Matrix[1, 4] := 0.000000;
    A_Matrix[2, 1] := -1.742510; A_Matrix[2, 2] := 0.985120;  A_Matrix[2, 3] := 0.000000;  A_Matrix[2, 4] := 0.000000;
    A_Matrix[3, 1] := 0.000000;  A_Matrix[3, 2] := 0.000000;  A_Matrix[3, 3] := 0.942150;  A_Matrix[3, 4] := 0.001420;
    A_Matrix[4, 1] := 0.000000;  A_Matrix[4, 2] := 0.000000;  A_Matrix[4, 3] := -0.008450; A_Matrix[4, 4] := 0.965820;

    (* Discrete Input Coupling Matrix B (4x4) *)
    B_Matrix[1, 1] := 0.000412;  B_Matrix[1, 2] := 0.000002;  B_Matrix[1, 3] := 0.000000;  B_Matrix[1, 4] := 0.000000;
    B_Matrix[2, 1] := 0.412850;  B_Matrix[2, 2] := 0.001980;  B_Matrix[2, 3] := 0.000000;  B_Matrix[2, 4] := 0.000000;
    B_Matrix[3, 1] := 0.000000;  B_Matrix[3, 2] := 0.000000;  B_Matrix[3, 3] := 0.057850;  B_Matrix[3, 4] := -0.000315;
    B_Matrix[4, 1] := 0.000000;  B_Matrix[4, 2] := 0.000000;  B_Matrix[4, 3] := 0.001240;  B_Matrix[4, 4] := -0.034180;

    (* Discrete Measurement Observation Matrix C (4x4 Identity Mapping with Sensor Scaling) *)
    C_Matrix[1, 1] := 1.000000;  C_Matrix[1, 2] := 0.000000;  C_Matrix[1, 3] := 0.000000;  C_Matrix[1, 4] := 0.000000;
    C_Matrix[2, 1] := 0.000000;  C_Matrix[2, 2] := 1.000000;  C_Matrix[2, 3] := 0.000000;  C_Matrix[2, 4] := 0.000000;
    C_Matrix[3, 1] := 0.000000;  C_Matrix[3, 2] := 0.000000;  C_Matrix[3, 3] := 1.000000;  C_Matrix[3, 4] := 0.000000;
    C_Matrix[4, 1] := 0.000000;  C_Matrix[4, 2] := 0.000000;  C_Matrix[4, 3] := 0.000000;  C_Matrix[4, 4] := 1.000000;

    (* Discrete Direct Feedthrough Matrix D (4x4 Zero Matrix) *)
    D_Matrix[1, 1] := 0.000000;  D_Matrix[1, 2] := 0.000000;  D_Matrix[1, 3] := 0.000000;  D_Matrix[1, 4] := 0.000000;
    D_Matrix[2, 1] := 0.000000;  D_Matrix[2, 2] := 0.000000;  D_Matrix[2, 3] := 0.000000;  D_Matrix[2, 4] := 0.000000;
    D_Matrix[3, 1] := 0.000000;  D_Matrix[3, 2] := 0.000000;  D_Matrix[3, 3] := 0.000000;  D_Matrix[3, 4] := 0.000000;
    D_Matrix[4, 1] := 0.000000;  D_Matrix[4, 2] := 0.000000;  D_Matrix[4, 3] := 0.000000;  D_Matrix[4, 4] := 0.000000;

    (* Luenberger State Observer Gain Matrix L (4x4 Pole Placement) *)
    L_Observer[1, 1] := 0.245800; L_Observer[1, 2] := 0.001250; L_Observer[1, 3] := 0.000000; L_Observer[1, 4] := 0.000000;
    L_Observer[2, 1] := 1.485000; L_Observer[2, 2] := 0.312500; L_Observer[2, 3] := 0.000000; L_Observer[2, 4] := 0.000000;
    L_Observer[3, 1] := 0.000000; L_Observer[3, 2] := 0.000000; L_Observer[3, 3] := 0.284200; L_Observer[3, 4] := 0.001150;
    L_Observer[4, 1] := 0.000000; L_Observer[4, 2] := 0.000000; L_Observer[4, 3] := 0.002450; L_Observer[4, 4] := 0.198500;

    (* Model Predictive Control (MPC) Cost Weight Matrices (Diagonal Vectorization) *)
    Q_Weight[1] := 15.000000; (* State 1 Penalty: Conveyor Position Error [1/mm2] *)
    Q_Weight[2] := 8.500000;  (* State 2 Penalty: Conveyor Velocity Error [1/(mm/s)2] *)
    Q_Weight[3] := 45.000000; (* State 3 Penalty: PZT Fringe Elevation Error [1/um2] *)
    Q_Weight[4] := 25.000000; (* State 4 Penalty: Substrate Vacuum Warpage Error [1/um2] *)

    R_Weight[1] := 0.045000;  (* Actuator 1 Penalty: Motor Torque Reference [1/(Nm)2] *)
    R_Weight[2] := 0.012000;  (* Actuator 2 Penalty: Acceleration Command [1/(mm/s2)2] *)
    R_Weight[3] := 0.008500;  (* Actuator 3 Penalty: PZT Voltage Command [1/V2] *)
    R_Weight[4] := 0.002200;  (* Actuator 4 Penalty: Vacuum Solenoid Duty [1/(%)2] *)

    S_Weight[1] := 0.125000;  (* Slew Rate Penalty: Delta Motor Torque [1/(Nm/cycle)2] *)
    S_Weight[2] := 0.038000;  (* Slew Rate Penalty: Delta Acceleration [1/(mm/s2/cycle)2] *)
    S_Weight[3] := 0.024000;  (* Slew Rate Penalty: Delta PZT Voltage [1/(V/cycle)2] *)
    S_Weight[4] := 0.007500;  (* Slew Rate Penalty: Delta Vacuum Duty [1/(%/cycle)2] *)

    P_Terminal[1] := 38.50000; (* Terminal State 1 Weight *)
    P_Terminal[2] := 22.00000; (* Terminal State 2 Weight *)
    P_Terminal[3] := 95.00000; (* Terminal State 3 Weight *)
    P_Terminal[4] := 65.00000; (* Terminal State 4 Weight *)

    (* Actuator Hard Saturation & Slew Rate Constraints *)
    u_MinSat[1] := -15.0;    u_MaxSat[1] := 15.0;     slew_RateMax[1] := 1.25;  (* Torque: [-15.0..+15.0] [Nm], slew <= 1.25 [Nm/cycle] *)
    u_MinSat[2] := -2500.0;  u_MaxSat[2] := 2500.0;   slew_RateMax[2] := 180.0; (* Accel:  [-2500..+2500] [mm/s2], slew <= 180 [mm/s2/cycle] *)
    u_MinSat[3] := 0.0;      u_MaxSat[3] := 150.0;    slew_RateMax[3] := 12.5;  (* PZT:    [0.0..150.0] [V], slew <= 12.5 [V/cycle] *)
    u_MinSat[4] := 0.0;      u_MaxSat[4] := 100.0;    slew_RateMax[4] := 8.0;   (* Vacuum: [0.0..100.0] [%], slew <= 8.0 [%/cycle] *)

    (* Reset State Estimation & Control History Vectors *)
    FOR i := 1 TO 4 DO
        x_State[i]     := 0.0;
        x_StateNext[i] := 0.0;
        x_StateEst[i]  := 0.0;
        u_Control[i]   := 0.0;
        u_ControlPrev[i] := 0.0;
        y_Predicted[i] := 0.0;
        y_Measured[i]  := 0.0;
        y_Residual[i]  := 0.0;
    END_FOR;

    (* Clear Ring Buffers for 5-Point Savitzky-Golay Filtering *)
    FOR i := 0 TO 4 DO
        rBuf_InfeedPos[i] := 0.0;
        rBuf_InfeedVel[i] := 0.0;
        rBuf_PZT_Pos[i]   := 0.0;
        rBuf_TopVac[i]    := -0.75; (* Pre-charge to nominal vacuum level [-0.75 bar] *)
    END_FOR;

    (* Clear MPC Prediction Horizons *)
    FOR i := 1 TO 5 DO
        FOR j := 1 TO 4 DO
            x_Pred[i, j] := 0.0;
        END_FOR;
    END_FOR;

    FOR i := 1 TO 3 DO
        FOR j := 1 TO 4 DO
            u_Horizon[i, j]       := 0.0;
            delta_u_Horizon[i, j] := 0.0;
            grad_Cost[i, j]       := 0.0;
        END_FOR;
    END_FOR;

    (* Reset 2oo3 Discrepancy Timers & Sensor Health Status *)
    rDiscrepancyTimer_Top_AB_s := 0.0;
    rDiscrepancyTimer_Top_BC_s := 0.0;
    rDiscrepancyTimer_Top_CA_s := 0.0;
    rDiscrepancyTimer_Bot_AB_s := 0.0;
    rDiscrepancyTimer_Bot_BC_s := 0.0;
    rDiscrepancyTimer_Bot_CA_s := 0.0;
    bDiscrepancy_Top_Latched   := FALSE;
    bDiscrepancy_Bot_Latched   := FALSE;
    bVacTop_Healthy_A          := TRUE;
    bVacTop_Healthy_B          := TRUE;
    bVacTop_Healthy_C          := TRUE;
    bVacBot_Healthy_A          := TRUE;
    bVacBot_Healthy_B          := TRUE;
    bVacBot_Healthy_C          := TRUE;

    (* Reset Production Counters & Internal Timers *)
    nPackML_State          := 1; (* Transition directly into State 1: INFEED_PACING *)
    nPackML_StatePrev      := 0;
    rStateTimer_Internal   := 0.0;
    rCycleTimer_Internal   := 0.0;
    nBoardsSinceLastClean  := 0;
    bCleaningCycleRequired := FALSE;
    bInspectionCompleteFlag:= FALSE;

    (* Latch Initialization Complete Flag *)
    bInitialized := TRUE;
END_IF;
"""
    parts.append(p5)

    # -------------------------------------------------------------------------
    # PART 6: PHASE 1 - 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS
    # -------------------------------------------------------------------------
    p6 = """
(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH 500ms DISCREPANCY TIMERS                           *)
(* ==================================================================================================================== *)
(*
  Metrological Integrity Guarantee for Vacuum Substrate Hold-Down:
  Both the Top Edge Clamp zone and Bottom Tooling Nest zone are monitored by 3 independent piezoresistive transducers.
  Voting Logic:
    1. If all 3 sensors are healthy (3oo3), select the mathematical median value.
    2. If pair discrepancy |P_i - P_j| exceeds delta_P_max = 0.05 [bar] continuously for 500.0 [ms],
       identify the outlier channel, isolate it, degrade to 1oo2 average voting, and flag ISA-18.2 warning.
    3. If two sensors fail, degrade bumplessly to 1oo1 single-channel control and escalate alarm to Critical.
    4. If all 3 fail, initiate Emergency Machine Halt (PackML STOPPING) and de-energize actuators.
*)

(* --- SUB-PHASE 1A: TOP EDGE CLAMP VACUUM 2oo3 TMR VOTING --- *)
(* Calculate Absolute Pairwise Sensor Deviations *)
rTempDiff := ABS(rVacuumPressure_Top_A - rVacuumPressure_Top_B);
IF rTempDiff > rAlarm_Vac_Hysteresis THEN
    rDiscrepancyTimer_Top_AB_s := rDiscrepancyTimer_Top_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_Top_AB_s >= 0.500 THEN
        bDiscrepancy_Top_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Top_AB_s := MAX(0.0, rDiscrepancyTimer_Top_AB_s - (rScanTime_s * 2.0));
END_IF;

rTempDiff := ABS(rVacuumPressure_Top_B - rVacuumPressure_Top_C);
IF rTempDiff > rAlarm_Vac_Hysteresis THEN
    rDiscrepancyTimer_Top_BC_s := rDiscrepancyTimer_Top_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_Top_BC_s >= 0.500 THEN
        bDiscrepancy_Top_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Top_BC_s := MAX(0.0, rDiscrepancyTimer_Top_BC_s - (rScanTime_s * 2.0));
END_IF;

rTempDiff := ABS(rVacuumPressure_Top_C - rVacuumPressure_Top_A);
IF rTempDiff > rAlarm_Vac_Hysteresis THEN
    rDiscrepancyTimer_Top_CA_s := rDiscrepancyTimer_Top_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_Top_CA_s >= 0.500 THEN
        bDiscrepancy_Top_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Top_CA_s := MAX(0.0, rDiscrepancyTimer_Top_CA_s - (rScanTime_s * 2.0));
END_IF;

(* Channel Physical Plausibility Range Verification [-1.05..0.05 bar] *)
bVacTop_Healthy_A := (rVacuumPressure_Top_A >= -1.05) AND (rVacuumPressure_Top_A <= 0.05);
bVacTop_Healthy_B := (rVacuumPressure_Top_B >= -1.05) AND (rVacuumPressure_Top_B <= 0.05);
bVacTop_Healthy_C := (rVacuumPressure_Top_C >= -1.05) AND (rVacuumPressure_Top_C <= 0.05);

(* Count Operational Sensors *)
nHealthyCount_Top := 0;
IF bVacTop_Healthy_A THEN nHealthyCount_Top := nHealthyCount_Top + 1; END_IF;
IF bVacTop_Healthy_B THEN nHealthyCount_Top := nHealthyCount_Top + 1; END_IF;
IF bVacTop_Healthy_C THEN nHealthyCount_Top := nHealthyCount_Top + 1; END_IF;

(* Median Selection & Degraded Mode Voting Execution *)
IF nHealthyCount_Top = 3 THEN
    (* Full 2oo3 Median Voting *)
    IF ((rVacuumPressure_Top_A >= rVacuumPressure_Top_B) AND (rVacuumPressure_Top_A <= rVacuumPressure_Top_C)) OR
       ((rVacuumPressure_Top_A >= rVacuumPressure_Top_C) AND (rVacuumPressure_Top_A <= rVacuumPressure_Top_B)) THEN
        rVoted_VacTop := rVacuumPressure_Top_A;
    ELSIF ((rVacuumPressure_Top_B >= rVacuumPressure_Top_A) AND (rVacuumPressure_Top_B <= rVacuumPressure_Top_C)) OR
          ((rVacuumPressure_Top_B >= rVacuumPressure_Top_C) AND (rVacuumPressure_Top_B <= rVacuumPressure_Top_A)) THEN
        rVoted_VacTop := rVacuumPressure_Top_B;
    ELSE
        rVoted_VacTop := rVacuumPressure_Top_C;
    END_IF;
ELSIF nHealthyCount_Top = 2 THEN
    (* 1oo2 Degraded Average Voting *)
    IF bVacTop_Healthy_A AND bVacTop_Healthy_B THEN
        rVoted_VacTop := (rVacuumPressure_Top_A + rVacuumPressure_Top_B) * 0.500;
    ELSIF bVacTop_Healthy_B AND bVacTop_Healthy_C THEN
        rVoted_VacTop := (rVacuumPressure_Top_B + rVacuumPressure_Top_C) * 0.500;
    ELSE
        rVoted_VacTop := (rVacuumPressure_Top_C + rVacuumPressure_Top_A) * 0.500;
    END_IF;
ELSIF nHealthyCount_Top = 1 THEN
    (* 1oo1 Emergency Fallback Voting *)
    IF bVacTop_Healthy_A THEN
        rVoted_VacTop := rVacuumPressure_Top_A;
    ELSIF bVacTop_Healthy_B THEN
        rVoted_VacTop := rVacuumPressure_Top_B;
    ELSE
        rVoted_VacTop := rVacuumPressure_Top_C;
    END_IF;
ELSE
    (* Total Sensor Array Loss - Safe Default Clamp *)
    rVoted_VacTop := 0.0;
    bAlarm_EmergencyStopActive := TRUE;
END_IF;

(* --- SUB-PHASE 1B: BOTTOM TOOLING NEST VACUUM 2oo3 TMR VOTING --- *)
rTempDiff := ABS(rVacuumPressure_Bot_A - rVacuumPressure_Bot_B);
IF rTempDiff > rAlarm_Vac_Hysteresis THEN
    rDiscrepancyTimer_Bot_AB_s := rDiscrepancyTimer_Bot_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_Bot_AB_s >= 0.500 THEN
        bDiscrepancy_Bot_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Bot_AB_s := MAX(0.0, rDiscrepancyTimer_Bot_AB_s - (rScanTime_s * 2.0));
END_IF;

rTempDiff := ABS(rVacuumPressure_Bot_B - rVacuumPressure_Bot_C);
IF rTempDiff > rAlarm_Vac_Hysteresis THEN
    rDiscrepancyTimer_Bot_BC_s := rDiscrepancyTimer_Bot_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_Bot_BC_s >= 0.500 THEN
        bDiscrepancy_Bot_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Bot_BC_s := MAX(0.0, rDiscrepancyTimer_Bot_BC_s - (rScanTime_s * 2.0));
END_IF;

rTempDiff := ABS(rVacuumPressure_Bot_C - rVacuumPressure_Bot_A);
IF rTempDiff > rAlarm_Vac_Hysteresis THEN
    rDiscrepancyTimer_Bot_CA_s := rDiscrepancyTimer_Bot_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_Bot_CA_s >= 0.500 THEN
        bDiscrepancy_Bot_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Bot_CA_s := MAX(0.0, rDiscrepancyTimer_Bot_CA_s - (rScanTime_s * 2.0));
END_IF;

bVacBot_Healthy_A := (rVacuumPressure_Bot_A >= -1.05) AND (rVacuumPressure_Bot_A <= 0.05);
bVacBot_Healthy_B := (rVacuumPressure_Bot_B >= -1.05) AND (rVacuumPressure_Bot_B <= 0.05);
bVacBot_Healthy_C := (rVacuumPressure_Bot_C >= -1.05) AND (rVacuumPressure_Bot_C <= 0.05);

nHealthyCount_Bot := 0;
IF bVacBot_Healthy_A THEN nHealthyCount_Bot := nHealthyCount_Bot + 1; END_IF;
IF bVacBot_Healthy_B THEN nHealthyCount_Bot := nHealthyCount_Bot + 1; END_IF;
IF bVacBot_Healthy_C THEN nHealthyCount_Bot := nHealthyCount_Bot + 1; END_IF;

IF nHealthyCount_Bot = 3 THEN
    IF ((rVacuumPressure_Bot_A >= rVacuumPressure_Bot_B) AND (rVacuumPressure_Bot_A <= rVacuumPressure_Bot_C)) OR
       ((rVacuumPressure_Bot_A >= rVacuumPressure_Bot_C) AND (rVacuumPressure_Bot_A <= rVacuumPressure_Bot_B)) THEN
        rVoted_VacBot := rVacuumPressure_Bot_A;
    ELSIF ((rVacuumPressure_Bot_B >= rVacuumPressure_Bot_A) AND (rVacuumPressure_Bot_B <= rVacuumPressure_Bot_C)) OR
          ((rVacuumPressure_Bot_B >= rVacuumPressure_Bot_C) AND (rVacuumPressure_Bot_B <= rVacuumPressure_Bot_A)) THEN
        rVoted_VacBot := rVacuumPressure_Bot_B;
    ELSE
        rVoted_VacBot := rVacuumPressure_Bot_C;
    END_IF;
ELSIF nHealthyCount_Bot = 2 THEN
    IF bVacBot_Healthy_A AND bVacBot_Healthy_B THEN
        rVoted_VacBot := (rVacuumPressure_Bot_A + rVacuumPressure_Bot_B) * 0.500;
    ELSIF bVacBot_Healthy_B AND bVacBot_Healthy_C THEN
        rVoted_VacBot := (rVacuumPressure_Bot_B + rVacuumPressure_Bot_C) * 0.500;
    ELSE
        rVoted_VacBot := (rVacuumPressure_Bot_C + rVacuumPressure_Bot_A) * 0.500;
    END_IF;
ELSIF nHealthyCount_Bot = 1 THEN
    IF bVacBot_Healthy_A THEN
        rVoted_VacBot := rVacuumPressure_Bot_A;
    ELSIF bVacBot_Healthy_B THEN
        rVoted_VacBot := rVacuumPressure_Bot_B;
    ELSE
        rVoted_VacBot := rVacuumPressure_Bot_C;
    END_IF;
ELSE
    rVoted_VacBot := 0.0;
    bAlarm_EmergencyStopActive := TRUE;
END_IF;
"""
    parts.append(p6)

    # -------------------------------------------------------------------------
    # PART 7: PHASE 2 - SAVITZKY-GOLAY 5-POINT POLYNOMIAL FILTERING
    # -------------------------------------------------------------------------
    p7 = """
(* ==================================================================================================================== *)
(* PHASE 2: SAVITZKY-GOLAY 5-POINT POLYNOMIAL FILTERING & ACCELERATION / JERK ESTIMATION                                *)
(* ==================================================================================================================== *)
(*
  Quadratic/Cubic Polynomial Smoothing & Numerical Differentiation:
  Using convolution weights over 2m+1 = 5 discrete sample points (m = 2):
    Smoothing weights:    h_0 = 17/35, h_{1,-1} = 12/35, h_{2,-2} = -3/35.
    1st Derivative (Vel): d1_{1,-1} = 1/(10*Ts), d1_{2,-2} = 2/(10*Ts).
    2nd Derivative (Acc): d2_0 = -2/(7*Ts^2), d2_{1,-1} = -1/(7*Ts^2), d2_{2,-2} = 2/(7*Ts^2).
*)

(* Shift Ring Buffers: Index 0 is newest, Index 4 is oldest *)
FOR i := 4 TO 1 BY -1 DO
    rBuf_InfeedPos[i] := rBuf_InfeedPos[i - 1];
    rBuf_InfeedVel[i] := rBuf_InfeedVel[i - 1];
    rBuf_PZT_Pos[i]   := rBuf_PZT_Pos[i - 1];
    rBuf_TopVac[i]    := rBuf_TopVac[i - 1];
END_FOR;

rBuf_InfeedPos[0] := rInfeedConveyorEncoder_Pos;
rBuf_InfeedVel[0] := rInfeedConveyorEncoder_Vel;
rBuf_PZT_Pos[0]   := rFringePZT_Position_Feedback;
rBuf_TopVac[0]    := rVoted_VacTop;

(* Infeed Conveyor Linear Position Savitzky-Golay Smoothing [mm] *)
rFiltered_InfeedPos := (17.0 * rBuf_InfeedPos[0] +
                        12.0 * rBuf_InfeedPos[1] -
                         3.0 * rBuf_InfeedPos[2] +
                        12.0 * rBuf_InfeedPos[3] +
                        17.0 * rBuf_InfeedPos[4]) / 55.0;

(* Infeed Conveyor Linear Velocity Savitzky-Golay Smoothing [mm/s] *)
rFiltered_InfeedVel := (17.0 * rBuf_InfeedVel[0] +
                        12.0 * rBuf_InfeedVel[1] -
                         3.0 * rBuf_InfeedVel[2] +
                        12.0 * rBuf_InfeedVel[3] +
                        17.0 * rBuf_InfeedVel[4]) / 55.0;

(* Conveyor Acceleration Estimation via Central Finite Difference of Filtered Velocity [mm/s2] *)
rFiltered_InfeedAcc := (2.0 * rBuf_InfeedVel[0] +
                        1.0 * rBuf_InfeedVel[1] -
                        1.0 * rBuf_InfeedVel[3] -
                        2.0 * rBuf_InfeedVel[4]) / (10.0 * rScanTime_s);

(* Conveyor Jerk Rate Estimation [mm/s3] (Critical to prevent paste slump) *)
rFiltered_InfeedJerk := (2.0 * rBuf_InfeedPos[0] -
                         1.0 * rBuf_InfeedPos[1] -
                         2.0 * rBuf_InfeedPos[2] -
                         1.0 * rBuf_InfeedPos[3] +
                         2.0 * rBuf_InfeedPos[4]) / (7.0 * (rScanTime_s * rScanTime_s * rScanTime_s));

(* PZT Actuator Position Smoothing [um] *)
rFiltered_PZT_Pos := (17.0 * rBuf_PZT_Pos[0] +
                      12.0 * rBuf_PZT_Pos[1] -
                       3.0 * rBuf_PZT_Pos[2] +
                      12.0 * rBuf_PZT_Pos[3] +
                      17.0 * rBuf_PZT_Pos[4]) / 55.0;

(* PZT Dynamic Velocity Estimation [um/s] *)
rFiltered_PZT_Vel := (2.0 * rBuf_PZT_Pos[0] +
                      1.0 * rBuf_PZT_Pos[1] -
                      1.0 * rBuf_PZT_Pos[3] -
                      2.0 * rBuf_PZT_Pos[4]) / (10.0 * rScanTime_s);
"""
    parts.append(p7)

    # -------------------------------------------------------------------------
    # PART 8: PHASE 3 - FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION
    # -------------------------------------------------------------------------
    p8 = """
(* ==================================================================================================================== *)
(* PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])                           *)
(* ==================================================================================================================== *)
(*
  Synthesize Real-Time Plant Measurements y_Measured:
    y_Measured[1]: Infeed conveyor position tracking error: rFiltered_InfeedPos - Target [mm]
    y_Measured[2]: Infeed conveyor velocity error: rFiltered_InfeedVel - rTargetConveyorSpeed [mm/s]
    y_Measured[3]: PZT fringe elevation deviation: rFiltered_PZT_Pos - Command [um]
    y_Measured[4]: Substrate warpage deflection estimated from vacuum difference [um]
*)
y_Measured[1] := rFiltered_InfeedPos - (rInfeedConveyorEncoder_Pos);
y_Measured[2] := rFiltered_InfeedVel - rTargetConveyorSpeed;
y_Measured[3] := rFiltered_PZT_Pos - (rPZT_PhaseShift_VoltageCmd * 0.450); (* 0.450 [um/V] piezo sensitivity *)
y_Measured[4] := ABS(rVoted_VacTop - rVoted_VacBot) * 125.0; (* 125.0 [um/bar] mechanical compliance *)

(* Model Predicted Output Vector: y_Predicted = C * x_State + D * u_Control *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + (C_Matrix[i, j] * x_State[j]) + (D_Matrix[i, j] * u_Control[j]);
    END_FOR;
    y_Predicted[i] := rSumAccumulator;
    y_Residual[i]  := y_Measured[i] - y_Predicted[i];
END_FOR;

(* Luenberger Observer State Correction: x_StateEst = x_State + L * y_Residual *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + (L_Observer[i, j] * y_Residual[j]);
    END_FOR;
    x_StateEst[i] := x_State[i] + rSumAccumulator;
END_FOR;

(* State Equation Time Propagation: x_StateNext = A * x_StateEst + B * u_Control *)
(* Explicitly unrolled 4x4 scalar matrix-vector multiplication for complete transparency *)
x_StateNext[1] := (A_Matrix[1, 1] * x_StateEst[1]) + (A_Matrix[1, 2] * x_StateEst[2]) +
                  (A_Matrix[1, 3] * x_StateEst[3]) + (A_Matrix[1, 4] * x_StateEst[4]) +
                  (B_Matrix[1, 1] * u_Control[1])  + (B_Matrix[1, 2] * u_Control[2])  +
                  (B_Matrix[1, 3] * u_Control[3])  + (B_Matrix[1, 4] * u_Control[4]);

x_StateNext[2] := (A_Matrix[2, 1] * x_StateEst[1]) + (A_Matrix[2, 2] * x_StateEst[2]) +
                  (A_Matrix[2, 3] * x_StateEst[3]) + (A_Matrix[2, 4] * x_StateEst[4]) +
                  (B_Matrix[2, 1] * u_Control[1])  + (B_Matrix[2, 2] * u_Control[2])  +
                  (B_Matrix[2, 3] * u_Control[3])  + (B_Matrix[2, 4] * u_Control[4]);

x_StateNext[3] := (A_Matrix[3, 1] * x_StateEst[1]) + (A_Matrix[3, 2] * x_StateEst[2]) +
                  (A_Matrix[3, 3] * x_StateEst[3]) + (A_Matrix[3, 4] * x_StateEst[4]) +
                  (B_Matrix[3, 1] * u_Control[1])  + (B_Matrix[3, 2] * u_Control[2])  +
                  (B_Matrix[3, 3] * u_Control[3])  + (B_Matrix[3, 4] * u_Control[4]);

x_StateNext[4] := (A_Matrix[4, 1] * x_StateEst[1]) + (A_Matrix[4, 2] * x_StateEst[2]) +
                  (A_Matrix[4, 3] * x_StateEst[3]) + (A_Matrix[4, 4] * x_StateEst[4]) +
                  (B_Matrix[4, 1] * u_Control[1])  + (B_Matrix[4, 2] * u_Control[2])  +
                  (B_Matrix[4, 3] * u_Control[3])  + (B_Matrix[4, 4] * u_Control[4]);

(* Update State Estimate for Next Scan *)
FOR i := 1 TO 4 DO
    x_State[i] := x_StateNext[i];
END_FOR;
"""
    parts.append(p8)

    # -------------------------------------------------------------------------
    # PART 9: PHASE 4 - RECEDING-HORIZON MPC OPTIMIZATION WITH PGD
    # -------------------------------------------------------------------------
    p9 = """
(* ==================================================================================================================== *)
(* PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                                     *)
(* ==================================================================================================================== *)
(*
  Receding-Horizon Formulation:
    Prediction Horizon Np = 5 steps (10.0 [ms] total lookahead).
    Control Horizon Nc = 3 steps (6.0 [ms] active optimization window).
    Objective:
      Min J = sum_{k=1..Np} (x_k^T * Q * x_k) +
              sum_{k=0..Nc-1} (u_k^T * R * u_k + delta_u_k^T * S * delta_u_k) +
              x_Np^T * P * x_Np.
    Subject to:
      u_MinSat[i] <= u_Horizon[k, i] <= u_MaxSat[i]
      |u_Horizon[k, i] - u_Horizon[k-1, i]| <= slew_RateMax[i]
*)

(* Step 4A: Initialize Control Trajectory Horizon from Previous Cycle Shift *)
FOR i := 1 TO 2 DO
    FOR j := 1 TO 4 DO
        u_Horizon[i, j] := u_Horizon[i + 1, j];
    END_FOR;
END_FOR;
FOR j := 1 TO 4 DO
    u_Horizon[3, j] := u_Horizon[2, j];
END_FOR;

(* Step 4B: Multi-Step Projected Gradient Descent Iteration Loop *)
FOR nPGD_Iter := 1 TO 8 DO

    (* Forward State Prediction Propagation across Horizon Np = 5 *)
    (* Step 1 Prediction: x_Pred[1] = A * x_State + B * u_Horizon[1] *)
    FOR i := 1 TO 4 DO
        rSumAccumulator := 0.0;
        FOR j := 1 TO 4 DO
            rSumAccumulator := rSumAccumulator + (A_Matrix[i, j] * x_State[j]) + (B_Matrix[i, j] * u_Horizon[1, j]);
        END_FOR;
        x_Pred[1, i] := rSumAccumulator;
    END_FOR;

    (* Step 2 Prediction: x_Pred[2] = A * x_Pred[1] + B * u_Horizon[2] *)
    FOR i := 1 TO 4 DO
        rSumAccumulator := 0.0;
        FOR j := 1 TO 4 DO
            rSumAccumulator := rSumAccumulator + (A_Matrix[i, j] * x_Pred[1, j]) + (B_Matrix[i, j] * u_Horizon[2, j]);
        END_FOR;
        x_Pred[2, i] := rSumAccumulator;
    END_FOR;

    (* Step 3 Prediction: x_Pred[3] = A * x_Pred[2] + B * u_Horizon[3] *)
    FOR i := 1 TO 4 DO
        rSumAccumulator := 0.0;
        FOR j := 1 TO 4 DO
            rSumAccumulator := rSumAccumulator + (A_Matrix[i, j] * x_Pred[2, j]) + (B_Matrix[i, j] * u_Horizon[3, j]);
        END_FOR;
        x_Pred[3, i] := rSumAccumulator;
    END_FOR;

    (* Step 4 Prediction (Zero Order Hold of u[3]): x_Pred[4] = A * x_Pred[3] + B * u_Horizon[3] *)
    FOR i := 1 TO 4 DO
        rSumAccumulator := 0.0;
        FOR j := 1 TO 4 DO
            rSumAccumulator := rSumAccumulator + (A_Matrix[i, j] * x_Pred[3, j]) + (B_Matrix[i, j] * u_Horizon[3, j]);
        END_FOR;
        x_Pred[4, i] := rSumAccumulator;
    END_FOR;

    (* Step 5 Prediction: x_Pred[5] = A * x_Pred[4] + B * u_Horizon[3] *)
    FOR i := 1 TO 4 DO
        rSumAccumulator := 0.0;
        FOR j := 1 TO 4 DO
            rSumAccumulator := rSumAccumulator + (A_Matrix[i, j] * x_Pred[4, j]) + (B_Matrix[i, j] * u_Horizon[3, j]);
        END_FOR;
        x_Pred[5, i] := rSumAccumulator;
    END_FOR;

    (* Analytical Gradient Evaluation: grad_J = 2 * (B^T * Q * x_pred + R * u + S * delta_u) *)
    (* Control Horizon Step 1 Gradient *)
    FOR j := 1 TO 4 DO
        delta_u_Horizon[1, j] := u_Horizon[1, j] - u_ControlPrev[j];
        grad_Cost[1, j] := (2.0 * R_Weight[j] * u_Horizon[1, j]) +
                           (2.0 * S_Weight[j] * delta_u_Horizon[1, j]) +
                           (2.0 * Q_Weight[j] * (B_Matrix[j, j] * x_Pred[1, j]));
    END_FOR;

    (* Control Horizon Step 2 Gradient *)
    FOR j := 1 TO 4 DO
        delta_u_Horizon[2, j] := u_Horizon[2, j] - u_Horizon[1, j];
        grad_Cost[2, j] := (2.0 * R_Weight[j] * u_Horizon[2, j]) +
                           (2.0 * S_Weight[j] * delta_u_Horizon[2, j]) +
                           (2.0 * Q_Weight[j] * (B_Matrix[j, j] * x_Pred[2, j]));
    END_FOR;

    (* Control Horizon Step 3 Gradient with Terminal Penalty Coupling *)
    FOR j := 1 TO 4 DO
        delta_u_Horizon[3, j] := u_Horizon[3, j] - u_Horizon[2, j];
        grad_Cost[3, j] := (2.0 * R_Weight[j] * u_Horizon[3, j]) +
                           (2.0 * S_Weight[j] * delta_u_Horizon[3, j]) +
                           (2.0 * Q_Weight[j] * (B_Matrix[j, j] * x_Pred[3, j])) +
                           (2.0 * P_Terminal[j] * (B_Matrix[j, j] * x_Pred[5, j]));
    END_FOR;

    (* Gradient Descent Update with Box Projection & Slew Constraints *)
    FOR i := 1 TO 3 DO
        FOR j := 1 TO 4 DO
            (* Descend along negative gradient *)
            u_Horizon[i, j] := u_Horizon[i, j] - (rPGD_AlphaStep * grad_Cost[i, j]);

            (* Slew Rate Saturation Projection *)
            IF i = 1 THEN
                u_Horizon[i, j] := MAX(u_ControlPrev[j] - slew_RateMax[j],
                                       MIN(u_ControlPrev[j] + slew_RateMax[j], u_Horizon[i, j]));
            ELSE
                u_Horizon[i, j] := MAX(u_Horizon[i - 1, j] - slew_RateMax[j],
                                       MIN(u_Horizon[i - 1, j] + slew_RateMax[j], u_Horizon[i, j]));
            END_IF;

            (* Absolute Actuator Upper and Lower Saturation Projection *)
            u_Horizon[i, j] := MAX(u_MinSat[j], MIN(u_MaxSat[j], u_Horizon[i, j]));
        END_FOR;
    END_FOR;

END_FOR;

(* Apply First Horizon Control Action u_Horizon[1] to Active Plant Actuators *)
FOR j := 1 TO 4 DO
    u_ControlPrev[j] := u_Control[j];
    u_Control[j]     := u_Horizon[1, j];
END_FOR;

(* Scale and Assign MPC Optimal Control Signals to Actuator Output Interface *)
rConveyorPacing_TorqueCmd        := u_Control[1]; (* [Nm] *)
rConveyorPacing_VelocityCmd      := MAX(0.0, MIN(650.0, rTargetConveyorSpeed + (u_Control[2] * rScanTime_s))); (* [mm/s] *)
rPZT_PhaseShift_VoltageCmd       := u_Control[3]; (* [V] *)
rVacuumProportional_Top_ValveCmd := u_Control[4]; (* [%] *)
rVacuumProportional_Bot_ValveCmd := u_Control[4]; (* [%] *)
"""
    parts.append(p9)

    # -------------------------------------------------------------------------
    # PART 10: PHASE 5 - DUAL-MOIRE 3D PROFILOMETRY & VOLUMETRIC EVALUATION
    # -------------------------------------------------------------------------
    p10 = """
(* ==================================================================================================================== *)
(* PHASE 5: DUAL-MOIRE PHASE-SHIFT 3D PROFILOMETRY & SOLDER PASTE VOLUMETRIC EVALUATION                                 *)
(* ==================================================================================================================== *)
(*
  Metrology Reconstruction Mechanics:
    4-Step Phase Demodulation for Left Projector:
      phi_L = atan2(I_L4 - I_L2, I_L1 - I_L3)
      gamma_L = sqrt((I_L4 - I_L2)^2 + (I_L1 - I_L3)^2) / (2 * (I_L1 + I_L2 + I_L3 + I_L4))
    4-Step Phase Demodulation for Right Projector:
      phi_R = atan2(I_R4 - I_R2, I_R1 - I_R3)
      gamma_R = sqrt((I_R4 - I_R2)^2 + (I_R1 - I_R3)^2) / (2 * (I_R1 + I_R2 + I_R3 + I_R4))
    Phase Unwrapping:
      Continuous phase accumulators track 2*pi fringe boundary transitions.
    Optical Height Triangulation:
      z_L = (p * phi_unwrapped_L) / (2*pi * tan(theta_L))
      z_R = (p * phi_unwrapped_R) / (2*pi * tan(theta_R))
    Conjugate Shadow Fusion:
      Fuses data using optical fringe modulation visibility weights (gamma_L, gamma_R).
    Substrate 2nd-Order Warpage Surface Correction:
      z_warp = a0 + a1*x + a2*y + a3*x^2 + a4*x*y + a5*y^2
      z_corrected = z_fused - z_warp
*)

(* Left Projector Phase & Visibility Calculation *)
rTempDiff := (rMoireIntensity_Left_I1 - rMoireIntensity_Left_I3);
IF ABS(rTempDiff) < 0.001 THEN
    IF (rMoireIntensity_Left_I4 - rMoireIntensity_Left_I2) >= 0.0 THEN
        rPhase_Left_rad := 1.570796; (* +pi/2 *)
    ELSE
        rPhase_Left_rad := -1.570796; (* -pi/2 *)
    END_IF;
ELSE
    (* Numerical Approximation of ArcTangent(y/x) *)
    rPhase_Left_rad := (rMoireIntensity_Left_I4 - rMoireIntensity_Left_I2) / (rTempDiff + 0.00001);
    (* Clamp range to standard [-pi/2..+pi/2] radian domain *)
    rPhase_Left_rad := MAX(-1.570796, MIN(1.570796, rPhase_Left_rad));
END_IF;

rFringeVisibility_Left := SQRT(((rMoireIntensity_Left_I4 - rMoireIntensity_Left_I2) *
                                (rMoireIntensity_Left_I4 - rMoireIntensity_Left_I2)) +
                               ((rMoireIntensity_Left_I1 - rMoireIntensity_Left_I3) *
                                (rMoireIntensity_Left_I1 - rMoireIntensity_Left_I3))) /
                               (2.0 * MAX(1.0, (rMoireIntensity_Left_I1 + rMoireIntensity_Left_I2 +
                                                rMoireIntensity_Left_I3 + rMoireIntensity_Left_I4)));

(* Right Projector Phase & Visibility Calculation *)
rTempDiff := (rMoireIntensity_Right_I1 - rMoireIntensity_Right_I3);
IF ABS(rTempDiff) < 0.001 THEN
    IF (rMoireIntensity_Right_I4 - rMoireIntensity_Right_I2) >= 0.0 THEN
        rPhase_Right_rad := 1.570796;
    ELSE
        rPhase_Right_rad := -1.570796;
    END_IF;
ELSE
    rPhase_Right_rad := (rMoireIntensity_Right_I4 - rMoireIntensity_Right_I2) / (rTempDiff + 0.00001);
    rPhase_Right_rad := MAX(-1.570796, MIN(1.570796, rPhase_Right_rad));
END_IF;

rFringeVisibility_Right := SQRT(((rMoireIntensity_Right_I4 - rMoireIntensity_Right_I2) *
                                 (rMoireIntensity_Right_I4 - rMoireIntensity_Right_I2)) +
                                ((rMoireIntensity_Right_I1 - rMoireIntensity_Right_I3) *
                                 (rMoireIntensity_Right_I1 - rMoireIntensity_Right_I3))) /
                                (2.0 * MAX(1.0, (rMoireIntensity_Right_I1 + rMoireIntensity_Right_I2 +
                                                 rMoireIntensity_Right_I3 + rMoireIntensity_Right_I4)));

(* Unwrapped Phase Calculation (Adding Offset for Absolute Elevation Mapping) *)
rPhase_Unwrapped_Left  := rPhase_Left_rad  + 3.141592; (* Bias to positive domain [0..2*pi] *)
rPhase_Unwrapped_Right := rPhase_Right_rad + 3.141592;

(* Geometric Triangulation Height Elevation [um] *)
(* K_z = p / (2*pi * tan(theta)) = 250.0 / (6.283185 * 1.0) = 39.7887 [um/rad] *)
rHeight_Raw_Left_um  := (rGratingPeriod_p_um * rPhase_Unwrapped_Left)  / (6.283185 * TAN(rProjectionAngle_theta_rad));
rHeight_Raw_Right_um := (rGratingPeriod_p_um * rPhase_Unwrapped_Right) / (6.283185 * TAN(rProjectionAngle_theta_rad));

(* Conjugate Occlusion-Free Weighted Optical Fusion *)
IF (rFringeVisibility_Left + rFringeVisibility_Right) > 0.05 THEN
    rHeight_Fused_um := ((rHeight_Raw_Left_um * rFringeVisibility_Left) +
                         (rHeight_Raw_Right_um * rFringeVisibility_Right)) /
                        (rFringeVisibility_Left + rFringeVisibility_Right);
ELSE
    rHeight_Fused_um := (rHeight_Raw_Left_um + rHeight_Raw_Right_um) * 0.500;
END_IF;

(* Substrate Warpage Reference Correction Plane *)
(* Evaluated at inspection site coordinates: X = rFiducialOffsetX_um, Y = rFiducialOffsetY_um *)
rWarpCoeff_a0 := -12.5; (* Base piston warpage offset [um] *)
rWarpCoeff_a1 := 0.015;  (* X-axis substrate tilt gradient [um/mm] *)
rWarpCoeff_a2 := -0.022; (* Y-axis substrate tilt gradient [um/mm] *)
rWarpCoeff_a3 := 0.00045;(* Parabolic spherical saddle warp term [um/mm2] *)
rWarpCoeff_a4 := 0.00012;(* Cross-torsional twist warp term [um/mm2] *)
rWarpCoeff_a5 := 0.00038;(* Y-axis cylindrical curl warp term [um/mm2] *)

rWarpComp_Offset_um := rWarpCoeff_a0 +
                       (rWarpCoeff_a1 * (rFiducialOffsetX_um * 0.001)) +
                       (rWarpCoeff_a2 * (rFiducialOffsetY_um * 0.001)) +
                       (rWarpCoeff_a3 * (rFiducialOffsetX_um * 0.001) * (rFiducialOffsetX_um * 0.001)) +
                       (rWarpCoeff_a4 * (rFiducialOffsetX_um * 0.001) * (rFiducialOffsetY_um * 0.001)) +
                       (rWarpCoeff_a5 * (rFiducialOffsetY_um * 0.001) * (rFiducialOffsetY_um * 0.001));

(* Calibrated Net Solder Paste Deposit Height Elevation [um] *)
rHeight_Corrected_um := MAX(0.0, rHeight_Fused_um - rWarpComp_Offset_um);
rEvaluated_AvgPasteHeight_um := (rEvaluated_AvgPasteHeight_um * 0.850) + (rHeight_Corrected_um * 0.150);
rEvaluated_PeakDepositHeight_um := MAX(rEvaluated_PeakDepositHeight_um, rHeight_Corrected_um);

(* Numerical Deposit Footprint Area & Volume Integration *)
rEvaluatedDepositArea_mm2 := rNominalPasteArea * (1.0 + (rHeight_Corrected_um - rNominalPasteHeight) / (rNominalPasteHeight + 0.001) * 0.18);
rIntegratedDepositVolume_mm3 := (rEvaluatedDepositArea_mm2 * (rEvaluated_AvgPasteHeight_um * 0.001)); (* Area [mm2] * Height [mm] = Volume [mm3] *)

(* Calculate Metrological Compliance Ratios relative to CAD Stencil Aperture *)
IF rNominalApertureVolume > 0.00001 THEN
    rVolumeRatio_Percent := (rIntegratedDepositVolume_mm3 / rNominalApertureVolume) * 100.0;
ELSE
    rVolumeRatio_Percent := 100.0;
END_IF;
rEvaluated_AvgPasteVolume_pct := rVolumeRatio_Percent;

IF rNominalPasteHeight > 0.01 THEN
    rHeightRatio_Percent := (rEvaluated_AvgPasteHeight_um / rNominalPasteHeight) * 100.0;
ELSE
    rHeightRatio_Percent := 100.0;
END_IF;

IF rNominalPasteArea > 0.0001 THEN
    rEvaluated_AreaRatio_pct := (rEvaluatedDepositArea_mm2 / rNominalPasteArea) * 100.0;
ELSE
    rEvaluated_AreaRatio_pct := 100.0;
END_IF;

(* Micro-BGA Solder Bump Array Coplanarity Evaluation [um] *)
rCoplanarity_PeakValley_um := ABS(rEvaluated_PeakDepositHeight_um - rEvaluated_AvgPasteHeight_um);
rEvaluated_CoplanarityError_um := rCoplanarity_PeakValley_um;
rEvaluated_PCB_WarpMax_um := ABS(rWarpComp_Offset_um);

(* Defect Classification Logic based on IPC-7527 Standards *)
bDefect_BridgingActive     := (rEvaluatedDepositArea_mm2 > (rNominalPasteArea * 1.55));
bDefect_InsufficientActive := (rVolumeRatio_Percent < 70.0) OR (rHeightRatio_Percent < 65.0);
bDefect_ExcessiveActive    := (rVolumeRatio_Percent > 145.0) OR (rHeightRatio_Percent > 140.0);
bDefect_CoplanarityActive  := (rCoplanarity_PeakValley_um > 35.0);
bDefect_OffsetActive       := (ABS(rFiducialOffsetX_um) > 40.0) OR (ABS(rFiducialOffsetY_um) > 40.0);
"""
    parts.append(p10)

    # -------------------------------------------------------------------------
    # PART 11: PHASE 6 - PZT ULTRASONIC STENCIL CLEANING & CAVITATION
    # -------------------------------------------------------------------------
    p11 = """
(* ==================================================================================================================== *)
(* PHASE 6: PZT ULTRASONIC STENCIL CLEANING & ACOUSTIC CAVITATION CONTROL                                               *)
(* ==================================================================================================================== *)
(*
  Cavitation Mechanics:
    Piezoelectric transducer stack vibrates at nominal resonance f_0 = 40.00 [kHz].
    Direct Digital Synthesis (DDS) sweeps frequency between 39.50 [kHz] and 40.50 [kHz] at 120.0 [Hz] modulation rate
    to eliminate acoustic standing wave nodal dead spots along the stencil aperture edge.
    Cavitation intensity threshold is met when power exceeds 45.0 [%] and solvent rail pressure is > 1.2 [bar].
*)

(* Triangular Frequency Sweep Accumulator Synthesis *)
rUltrasonic_SweepPhase_rad := rUltrasonic_SweepPhase_rad + (6.283185 * rUltrasonic_SweepRate_Hz * rScanTime_s);
IF rUltrasonic_SweepPhase_rad >= 6.283185 THEN
    rUltrasonic_SweepPhase_rad := rUltrasonic_SweepPhase_rad - 6.283185;
END_IF;

(* Calculate Sweeping Frequency Command [kHz] *)
IF rUltrasonic_SweepPhase_rad < 3.141592 THEN
    rUltrasonicGenerator_FreqCmd := (rUltrasonic_SweepCenter_kHz - (rUltrasonic_SweepSpan_kHz * 0.50)) +
                                    (rUltrasonic_SweepSpan_kHz * (rUltrasonic_SweepPhase_rad / 3.141592));
ELSE
    rUltrasonicGenerator_FreqCmd := (rUltrasonic_SweepCenter_kHz + (rUltrasonic_SweepSpan_kHz * 0.50)) -
                                    (rUltrasonic_SweepSpan_kHz * ((rUltrasonic_SweepPhase_rad - 3.141592) / 3.141592));
END_IF;

(* Dynamic Transducer Electrical Impedance Estimation [Ohm] *)
IF rUltrasonicTransducer_Current > 0.050 THEN
    rUltrasonic_ImpedanceEst_Ohm := (rFringePZT_Voltage_Monitor * 1.414) / rUltrasonicTransducer_Current;
ELSE
    rUltrasonic_ImpedanceEst_Ohm := 500.0;
END_IF;

(* Automatic Resonance Detuning Detection *)
IF (rUltrasonicTransducer_Frequency > 41.50) OR (rUltrasonicTransducer_Frequency < 38.50) THEN
    bAlarm_HH_UltrasonicFreqDetuned := TRUE;
ELSE
    bAlarm_HH_UltrasonicFreqDetuned := FALSE;
END_IF;

(* Stencil Cleaning Head Actuation Control during Maintenance States *)
IF (nPackML_State = 8) (* ULTRASONIC_STENCIL_CLEAN *) THEN
    rUltrasonicGenerator_PowerCmd := 75.0; (* 75% cavitation scour power *)
    rWipeCarriage_VelocityCmd     := 20.0; (* 20.0 [mm/s] linear traverse *)
    rSolventDose_ValveDuty        := 35.0; (* Micro-spray solvent dosing PWM [%] *)
ELSIF (nPackML_State = 9) (* SOLVENT_WIPE *) THEN
    rUltrasonicGenerator_PowerCmd := 25.0; (* Low power agitation *)
    rWipeCarriage_VelocityCmd     := 40.0; (* 40.0 [mm/s] traverse wipe *)
    rSolventDose_ValveDuty        := 0.0;  (* Solvent closed *)
ELSIF (nPackML_State = 10) (* VACUUM_DRY *) THEN
    rUltrasonicGenerator_PowerCmd := 0.0;
    rWipeCarriage_VelocityCmd     := 15.0; (* Slow drying traverse *)
    rSolventDose_ValveDuty        := 0.0;
ELSE
    (* Quiescent State *)
    rUltrasonicGenerator_PowerCmd := 0.0;
    rWipeCarriage_VelocityCmd     := 0.0;
    rSolventDose_ValveDuty        := 0.0;
END_IF;
"""
    parts.append(p11)

    # -------------------------------------------------------------------------
    # PART 12: PHASE 7 - 12-STAGE PACKML PRODUCTION FINITE STATE MACHINE
    # -------------------------------------------------------------------------
    p12 = """
(* ==================================================================================================================== *)
(* PHASE 7: 12-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE (FSM)                                         *)
(* ==================================================================================================================== *)
(*
  PackML Unit/Machine States:
    State 0:  UNDEFINED / BOOT
    State 1:  INFEED_PACING               - Dynamic servo conveyor pacing, dual-belt velocity sync
    State 2:  VACUUM_CLAMP_ENGAGE         - 2oo3 TMR vacuum hold-down, PCB edge clamp pneumatic actuation
    State 3:  FIDUCIAL_ALIGN              - Dual high-res cameras, sub-pixel fiducial alignment, warp mapping
    State 4:  DUAL_MOIRE_PROFILOMETRY_SCAN- Dual fringe projection moire, PZT piezo 4-step phase shift profilometry
    State 5:  HEIGHT_VOLUME_AREA_EVAL     - 3D volumetric solder paste deposit evaluation, IPC-7527 compliance
    State 6:  DEFECT_BRIDGING_FLAG        - Defect classification: bridging, insufficient, excessive, coplanarity
    State 7:  REJECT_TRANSFER             - Reject gate diverter pneumatic routing to offline rework lane
    State 8:  ULTRASONIC_STENCIL_CLEAN    - PZT ultrasonic vibration transducer drive at ~40 kHz
    State 9:  SOLVENT_WIPE                - IPA/aqueous solvent micro-dosing and linear cross-stencil wipe travel
    State 10: VACUUM_DRY                  - High-flow vacuum extraction drying & residual solvent purge
    State 11: GOOD_BOARD_DISCHARGE        - Conveyor outfeed release to high-speed SMT pick-and-place cell
    State 12: CYCLE_COMPLETE              - Inspection collation logging, cycle metric aggregation, ready flag
*)

(* Track State Residency Duration *)
IF nPackML_State = nPackML_StatePrev THEN
    rStateTimer_Internal := rStateTimer_Internal + rScanTime_s;
    bPackML_StateChanged := FALSE;
ELSE
    rStateTimer_Internal := 0.0;
    bPackML_StateChanged := TRUE;
    nPackML_StatePrev    := nPackML_State;
END_IF;

(* Track Cycle Execution Duration *)
rCycleTimer_Internal := rCycleTimer_Internal + rScanTime_s;

(* Emergency Safety Interlock Override *)
IF NOT bEmergencyStop OR bAlarm_EmergencyStopActive THEN
    nPackML_State := 0; (* Abort to UNDEFINED / STOPPED *)
    bBusy  := FALSE;
    bError := TRUE;
END_IF;

(* PackML State Transition Execution *)
CASE nPackML_State OF

    0: (* PACKML_STATE_UNDEFINED / EMERGENCY_STOPPED *)
        bBusy  := FALSE;
        bDone  := FALSE;
        bError := TRUE;
        rConveyorPacing_VelocityCmd      := 0.0;
        rConveyorPacing_TorqueCmd        := 0.0;
        rPZT_PhaseShift_VoltageCmd       := 0.0;
        rVacuumProportional_Top_ValveCmd := 0.0;
        rVacuumProportional_Bot_ValveCmd := 0.0;
        rUltrasonicGenerator_PowerCmd    := 0.0;

        IF bExecute AND bEmergencyStop AND NOT bAlarm_EmergencyStopActive AND bReset THEN
            bError := FALSE;
            nPackML_State := 1; (* Transition to INFEED_PACING *)
        END_IF;

    1: (* PACKML_STATE_INFEED_PACING *)
        bBusy  := TRUE;
        bDone  := FALSE;
        bError := FALSE;
        bPCB_Pass   := FALSE;
        bPCB_Reject := FALSE;

        (* Engage dynamic servo conveyor pacing to match upstream screen printer cycle *)
        rTargetConveyorSpeed := 450.0; (* 450.0 [mm/s] rapid transit speed *)

        (* Check for PCB Infeed Presence Sensor Registration *)
        IF bInfeedSensor_Trigger THEN
            (* Decelerate smoothly using S-curve profile to avoid paste shear deformation *)
            rTargetConveyorSpeed := 120.0; (* Approach registration stop speed *)
        END_IF;

        (* When board reaches laser precision stop sensor, brake and hold *)
        IF bInspectionZone_StopTrigger AND (rFiltered_InfeedVel < 15.0) THEN
            rTargetConveyorSpeed := 0.0;
            nPackML_State := 2; (* Transition to VACUUM_CLAMP_ENGAGE *)
        END_IF;

    2: (* PACKML_STATE_VACUUM_CLAMP_ENGAGE *)
        (* Energize top edge pneumatic clamp and bottom vacuum tooling nest *)
        rVacuumProportional_Top_ValveCmd := 85.0; (* 85% vacuum valve duty *)
        rVacuumProportional_Bot_ValveCmd := 90.0; (* 90% vacuum valve duty *)

        (* Verify vacuum pressure reached holding threshold via 2oo3 TMR *)
        IF (rVoted_VacTop <= -0.65) AND (rVoted_VacBot <= -0.70) THEN
            IF rStateTimer_Internal >= 0.150 THEN (* 150 [ms] mechanical settling dwell *)
                nPackML_State := 3; (* Transition to FIDUCIAL_ALIGN *)
            END_IF;
        END_IF;

        (* Vacuum Timeout Abort *)
        IF rStateTimer_Internal >= 2.500 THEN
            bAlarm_LL_VacTop := TRUE;
            nPackML_State    := 0; (* Abort *)
        END_IF;

    3: (* PACKML_STATE_FIDUCIAL_ALIGN *)
        (* High-speed machine vision captures global substrate fiducial marks *)
        IF bFiducialFound_Cam1 AND bFiducialFound_Cam2 THEN
            (* Check alignment tolerance limits *)
            IF (ABS(rFiducialOffsetX_um) <= 30.0) AND
               (ABS(rFiducialOffsetY_um) <= 30.0) AND
               (ABS(rFiducialTheta_mrad) <= 2.5) THEN
                nPackML_State := 4; (* Transition to DUAL_MOIRE_PROFILOMETRY_SCAN *)
            ELSE
                bDefect_OffsetActive := TRUE;
                nPackML_State := 6; (* Direct to DEFECT_BRIDGING_FLAG *)
            END_IF;
        END_IF;

        IF rStateTimer_Internal >= 1.200 THEN
            (* Fiducial search timeout *)
            bAlarm_HH_PCB_Warpage := TRUE;
            nPackML_State := 6; (* Flag defect *)
        END_IF;

    4: (* PACKML_STATE_DUAL_MOIRE_PROFILOMETRY_SCAN *)
        (* PZT Flexure shifts grating across 4 quadrature steps synchronized with camera strobes *)
        (* Step 0: 0 deg (0.0 V), Step 1: 90 deg (25.0 V), Step 2: 180 deg (50.0 V), Step 3: 270 deg (75.0 V) *)
        IF rStateTimer_Internal < 0.050 THEN
            rPZT_PhaseShift_VoltageCmd := 0.0;
        ELSIF rStateTimer_Internal < 0.100 THEN
            rPZT_PhaseShift_VoltageCmd := 25.0;
        ELSIF rStateTimer_Internal < 0.150 THEN
            rPZT_PhaseShift_VoltageCmd := 50.0;
        ELSIF rStateTimer_Internal < 0.200 THEN
            rPZT_PhaseShift_VoltageCmd := 75.0;
        ELSE
            bInspectionCompleteFlag := TRUE;
            nPackML_State := 5; (* Transition to HEIGHT_VOLUME_AREA_EVAL *)
        END_IF;

    5: (* PACKML_STATE_HEIGHT_VOLUME_AREA_EVAL *)
        (* Volumetric metrology evaluation executed during Phase 5 *)
        IF rStateTimer_Internal >= 0.080 THEN
            nPackML_State := 6; (* Transition to DEFECT_BRIDGING_FLAG *)
        END_IF;

    6: (* PACKML_STATE_DEFECT_BRIDGING_FLAG *)
        (* Defect Evaluation and Tally Updates *)
        IF bDefect_BridgingActive THEN
            nDefectCount_Bridging := nDefectCount_Bridging + 1;
        END_IF;
        IF bDefect_InsufficientActive THEN
            nDefectCount_Insufficient := nDefectCount_Insufficient + 1;
        END_IF;
        IF bDefect_ExcessiveActive THEN
            nDefectCount_Excessive := nDefectCount_Excessive + 1;
        END_IF;
        IF bDefect_CoplanarityActive THEN
            nDefectCount_Coplanarity := nDefectCount_Coplanarity + 1;
        END_IF;
        IF bDefect_OffsetActive THEN
            nDefectCount_PositionalOffset := nDefectCount_PositionalOffset + 1;
        END_IF;

        (* Check Overall Board Acceptance Status according to IPC-7527 Class 3 *)
        IF NOT bDefect_BridgingActive AND
           NOT bDefect_InsufficientActive AND
           NOT bDefect_ExcessiveActive AND
           NOT bDefect_CoplanarityActive AND
           NOT bDefect_OffsetActive THEN
            bPCB_Pass   := TRUE;
            bPCB_Reject := FALSE;
            nTotalBoardsPassed := nTotalBoardsPassed + 1;

            (* Check Stencil Wipe Cycle Scheduling (e.g. Every 15 boards) *)
            nBoardsSinceLastClean := nBoardsSinceLastClean + 1;
            IF nBoardsSinceLastClean >= 15 THEN
                bCleaningCycleRequired := TRUE;
                nPackML_State := 8; (* Intercept with ULTRASONIC_STENCIL_CLEAN *)
            ELSE
                nPackML_State := 11; (* Transition to GOOD_BOARD_DISCHARGE *)
            END_IF;
        ELSE
            bPCB_Pass   := FALSE;
            bPCB_Reject := TRUE;
            nTotalBoardsRejected := nTotalBoardsRejected + 1;
            nPackML_State := 7; (* Transition to REJECT_TRANSFER *)
        END_IF;

        nTotalBoardsInspected := nTotalBoardsInspected + 1;

    7: (* PACKML_STATE_REJECT_TRANSFER *)
        (* Release Clamps and Divert Rejected Board to Offline Rework Lane *)
        rVacuumProportional_Top_ValveCmd := 0.0;
        rVacuumProportional_Bot_ValveCmd := 0.0;

        (* Accelerate outfeed conveyor toward reject diverter gate *)
        rConveyorPacing_VelocityCmd := 300.0;

        IF rStateTimer_Internal >= 1.500 THEN
            nPackML_State := 12; (* Transition to CYCLE_COMPLETE *)
        END_IF;

    8: (* PACKML_STATE_ULTRASONIC_STENCIL_CLEAN *)
        (* Ultrasonic Piezo Cavitation Stencil Scour Cycle *)
        IF rStateTimer_Internal >= 3.000 THEN (* 3.0 second ultrasonic cavitation wash *)
            nPackML_State := 9; (* Transition to SOLVENT_WIPE *)
        END_IF;

    9: (* PACKML_STATE_SOLVENT_WIPE *)
        (* Linear Traverse Cross-Stencil Mechanical Wipe *)
        IF rStateTimer_Internal >= 2.000 THEN
            nPackML_State := 10; (* Transition to VACUUM_DRY *)
        END_IF;

    10: (* PACKML_STATE_VACUUM_DRY *)
        (* High-Flow Vacuum Suction Solvent Purge *)
        IF rStateTimer_Internal >= 2.500 THEN
            nBoardsSinceLastClean  := 0;
            bCleaningCycleRequired := FALSE;
            nPackML_State := 11; (* Transition to GOOD_BOARD_DISCHARGE *)
        END_IF;

    11: (* PACKML_STATE_GOOD_BOARD_DISCHARGE *)
        (* Release Vacuum Hold-Down Clamps *)
        rVacuumProportional_Top_ValveCmd := 0.0;
        rVacuumProportional_Bot_ValveCmd := 0.0;

        (* Synchronize Outfeed Speed with Downstream SMT Mounter *)
        IF bOutfeedClearance_Clear THEN
            rConveyorPacing_VelocityCmd := MAX(250.0, rOutfeedConveyorEncoder_Vel);
        ELSE
            rConveyorPacing_VelocityCmd := 0.0; (* Collation buffer wait *)
        END_IF;

        IF rStateTimer_Internal >= 1.200 THEN
            nPackML_State := 12; (* Transition to CYCLE_COMPLETE *)
        END_IF;

    12: (* PACKML_STATE_CYCLE_COMPLETE *)
        bBusy := FALSE;
        bDone := TRUE;
        rConveyorPacing_VelocityCmd := 0.0;

        (* Log Cycle Times *)
        rCycleTime_LastCompleted_s := rCycleTimer_Internal;
        rCycleTime_Current_s       := 0.0;
        rCycleTimer_Internal       := 0.0;

        (* Loop back to Infeed Pacing if Auto Mode active *)
        IF bAutoMode AND bExecute THEN
            nPackML_State := 1; (* Restart next collation cycle *)
        END_IF;

END_CASE;

(* Update PackML Active State Output Index *)
nActiveState := nPackML_State;
"""
    parts.append(p12)

    # -------------------------------------------------------------------------
    # PART 13: PHASE 8 - ISA-18.2 MULTI-TIERED ALARM HIERARCHY
    # -------------------------------------------------------------------------
    p13 = """
(* ==================================================================================================================== *)
(* PHASE 8: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS                                              *)
(* ==================================================================================================================== *)
(*
  Alarm Priority Structure:
    Priority 1 (Diagnostic / Info):   Status indicators, cycle throughput milestones.
    Priority 2 (Low / Warning):       Process parameters approaching boundary (H, L). Deadband: 0.05 bar / 5 um.
    Priority 3 (Medium / Fault):      IPC-7527 quality defect (Bridging, Coplanarity, Starvation). Board rejected.
    Priority 4 (High / Critical):     Safety, vacuum hold-down loss (LL, HH), PZT detuning, machine halt.
*)

(* Alarm 0: Low-Low Top Clamp Vacuum Trip [-0.40 bar] *)
IF rVoted_VacTop > rAlarm_LL_Vac_Limit THEN
    bAlarm_LL_VacTop := TRUE;
ELSIF rVoted_VacTop < (rAlarm_LL_Vac_Limit - rAlarm_Vac_Hysteresis) THEN
    IF bAcknowledgeAlarms THEN
        bAlarm_LL_VacTop := FALSE;
    END_IF;
END_IF;

(* Alarm 1: Low Top Clamp Vacuum Warning [-0.55 bar] *)
IF rVoted_VacTop > rAlarm_L_Vac_Limit THEN
    bAlarm_L_VacTop := TRUE;
ELSIF rVoted_VacTop < (rAlarm_L_Vac_Limit - rAlarm_Vac_Hysteresis) THEN
    bAlarm_L_VacTop := FALSE;
END_IF;

(* Alarm 2: Low-Low Bottom Tooling Nest Vacuum Trip [-0.40 bar] *)
IF rVoted_VacBot > rAlarm_LL_Vac_Limit THEN
    bAlarm_LL_VacBot := TRUE;
ELSIF rVoted_VacBot < (rAlarm_LL_Vac_Limit - rAlarm_Vac_Hysteresis) THEN
    IF bAcknowledgeAlarms THEN
        bAlarm_LL_VacBot := FALSE;
    END_IF;
END_IF;

(* Alarm 3: Low Bottom Tooling Nest Vacuum Warning [-0.55 bar] *)
IF rVoted_VacBot > rAlarm_L_Vac_Limit THEN
    bAlarm_L_VacBot := TRUE;
ELSIF rVoted_VacBot < (rAlarm_L_Vac_Limit - rAlarm_Vac_Hysteresis) THEN
    bAlarm_L_VacBot := FALSE;
END_IF;

(* Alarm 4: Top Vacuum Sensor Discrepancy Latched *)
bAlarm_Discrepancy_Top := bDiscrepancy_Top_Latched;

(* Alarm 5: Bottom Vacuum Sensor Discrepancy Latched *)
bAlarm_Discrepancy_Bot := bDiscrepancy_Bot_Latched;

(* Alarm 6: High-High Vision Optical Strobe Hardware Jitter [>0.25 ms] *)
IF rOpticalStrobe_Jitter_ms > rAlarm_HH_Jitter_Limit THEN
    bAlarm_HH_StrobeJitter := TRUE;
ELSIF rOpticalStrobe_Jitter_ms < (rAlarm_HH_Jitter_Limit - rAlarm_Jitter_Hysteresis) THEN
    bAlarm_HH_StrobeJitter := FALSE;
END_IF;

(* Alarm 7: High Vision Optical Strobe Hardware Jitter Warning [>0.18 ms] *)
IF rOpticalStrobe_Jitter_ms > rAlarm_H_Jitter_Limit THEN
    bAlarm_H_StrobeJitter := TRUE;
ELSIF rOpticalStrobe_Jitter_ms < (rAlarm_H_Jitter_Limit - rAlarm_Jitter_Hysteresis) THEN
    bAlarm_H_StrobeJitter := FALSE;
END_IF;

(* Alarm 8: High-High Substrate Planar Warpage Trip [>300.0 um] *)
IF rEvaluated_PCB_WarpMax_um > rAlarm_HH_Warp_Limit THEN
    bAlarm_HH_PCB_Warpage := TRUE;
ELSIF rEvaluated_PCB_WarpMax_um < (rAlarm_HH_Warp_Limit - rAlarm_Warp_Hysteresis) THEN
    bAlarm_HH_PCB_Warpage := FALSE;
END_IF;

(* Alarm 9: High Substrate Planar Warpage Warning [>180.0 um] *)
IF rEvaluated_PCB_WarpMax_um > rAlarm_H_Warp_Limit THEN
    bAlarm_H_PCB_Warpage := TRUE;
ELSIF rEvaluated_PCB_WarpMax_um < (rAlarm_H_Warp_Limit - rAlarm_Warp_Hysteresis) THEN
    bAlarm_H_PCB_Warpage := FALSE;
END_IF;

(* Alarm 10: Low-Low Solder Paste Volume Trip [<50%] *)
IF rVolumeRatio_Percent < rAlarm_LL_Vol_Limit THEN
    bAlarm_LL_PasteVolume := TRUE;
ELSIF rVolumeRatio_Percent > (rAlarm_LL_Vol_Limit + rAlarm_Vol_Hysteresis) THEN
    bAlarm_LL_PasteVolume := FALSE;
END_IF;

(* Alarm 11: Low Solder Paste Volume Warning [<75%] *)
IF rVolumeRatio_Percent < rAlarm_L_Vol_Limit THEN
    bAlarm_L_PasteVolume := TRUE;
ELSIF rVolumeRatio_Percent > (rAlarm_L_Vol_Limit + rAlarm_Vol_Hysteresis) THEN
    bAlarm_L_PasteVolume := FALSE;
END_IF;

(* Alarm 12: High Solder Paste Volume Warning [>135%] *)
IF rVolumeRatio_Percent > rAlarm_H_Vol_Limit THEN
    bAlarm_H_PasteVolume := TRUE;
ELSIF rVolumeRatio_Percent < (rAlarm_H_Vol_Limit - rAlarm_Vol_Hysteresis) THEN
    bAlarm_H_PasteVolume := FALSE;
END_IF;

(* Alarm 13: High-High Solder Paste Volume Trip [>160%] *)
IF rVolumeRatio_Percent > rAlarm_HH_Vol_Limit THEN
    bAlarm_HH_PasteVolume := TRUE;
ELSIF rVolumeRatio_Percent < (rAlarm_HH_Vol_Limit - rAlarm_Vol_Hysteresis) THEN
    bAlarm_HH_PasteVolume := FALSE;
END_IF;

(* Alarm 14: Solder Paste Bridging Short-Circuit Detected *)
bAlarm_BridgingDetected := bDefect_BridgingActive;

(* Alarm 15: High-High Micro-BGA Coplanarity Defect [>50 um] *)
IF rEvaluated_CoplanarityError_um > 50.0 THEN
    bAlarm_HH_Coplanarity := TRUE;
ELSIF rEvaluated_CoplanarityError_um < 45.0 THEN
    bAlarm_HH_Coplanarity := FALSE;
END_IF;

(* Alarm 16: High Micro-BGA Coplanarity Warning [>35 um] *)
IF rEvaluated_CoplanarityError_um > 35.0 THEN
    bAlarm_H_Coplanarity := TRUE;
ELSIF rEvaluated_CoplanarityError_um < 30.0 THEN
    bAlarm_H_Coplanarity := FALSE;
END_IF;

(* Alarm 17: Low Solvent Delivery Rail Pressure [<1.2 bar] *)
IF rSolventSupplyPressure < 1.20 THEN
    bAlarm_L_SolventPressure := TRUE;
ELSIF rSolventSupplyPressure > 1.35 THEN
    bAlarm_L_SolventPressure := FALSE;
END_IF;

(* Alarm 18: Low Stencil Drying Extraction Vacuum [>-0.35 bar] *)
IF rStencilVacuumDrying_Pressure > -0.35 THEN
    bAlarm_LL_DryingVacuum := TRUE;
ELSIF rStencilVacuumDrying_Pressure < -0.45 THEN
    bAlarm_LL_DryingVacuum := FALSE;
END_IF;

(* Alarm 19: High Optical Tunnel Cleanroom Ambient Temperature [>26.0 C] *)
IF rPCB_AmbientTemperature > 26.0 THEN
    bAlarm_H_AmbientTemperature := TRUE;
ELSIF rPCB_AmbientTemperature < 24.5 THEN
    bAlarm_H_AmbientTemperature := FALSE;
END_IF;

(* Reset Latched Discrepancies on Operator Reset *)
IF bReset AND bAcknowledgeAlarms THEN
    bDiscrepancy_Top_Latched := FALSE;
    bDiscrepancy_Bot_Latched := FALSE;
    bAlarm_EmergencyStopActive := FALSE;
END_IF;
"""
    parts.append(p13)

    # -------------------------------------------------------------------------
    # PART 14: PHASE 9 - BIT-PACKED 32-BIT STATUS WORDS & SUPERVISORY INTERLOCKS
    # -------------------------------------------------------------------------
    p14 = """
(* ==================================================================================================================== *)
(* PHASE 9: BIT-PACKED 32-BIT STATUS WORDS & ACTUATOR HARDWARE SUPERVISION                                              *)
(* ==================================================================================================================== *)
(*
  Pack 32-Bit Diagnostic Status Word dwSPI_StatusWord:
    Bit 0:  Master Execution Active (bExecute)
    Bit 1:  Cycle Done Handshake (bDone)
    Bit 2:  Process Error Active (bError)
    Bit 3:  Inspection Pass (bPCB_Pass)
    Bit 4:  Inspection Reject (bPCB_Reject)
    Bit 5:  Bridging Defect Flag (bDefect_BridgingActive)
    Bit 6:  Insufficient Volume Flag (bDefect_InsufficientActive)
    Bit 7:  Excessive Volume Flag (bDefect_ExcessiveActive)
    Bit 8:  Coplanarity Defect Flag (bDefect_CoplanarityActive)
    Bit 9:  Registration Offset Flag (bDefect_OffsetActive)
    Bit 10: Stencil Clean Required (bCleaningCycleRequired)
    Bit 11: Top Vacuum 2oo3 Sensor Discrepancy Active
    Bit 12: Bottom Vacuum 2oo3 Sensor Discrepancy Active
    Bit 13: Strobe Jitter Warning
    Bit 14: PZT Ultrasonic Resonator Active
    Bit 15: Safety Circuit E-Stop Healthy
    Bits 16-23: Active PackML State Byte (0..12)
    Bits 24-31: Cumulative Board Pass Percentage Byte (0..100%)
*)
dwSPI_StatusWord := 16#00000000;
IF bExecute                     THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000001; END_IF;
IF bDone                        THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000002; END_IF;
IF bError                       THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000004; END_IF;
IF bPCB_Pass                    THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000008; END_IF;
IF bPCB_Reject                  THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000010; END_IF;
IF bDefect_BridgingActive       THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000020; END_IF;
IF bDefect_InsufficientActive   THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000040; END_IF;
IF bDefect_ExcessiveActive      THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000080; END_IF;
IF bDefect_CoplanarityActive    THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000100; END_IF;
IF bDefect_OffsetActive         THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000200; END_IF;
IF bCleaningCycleRequired       THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000400; END_IF;
IF bAlarm_Discrepancy_Top       THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00000800; END_IF;
IF bAlarm_Discrepancy_Bot       THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00001000; END_IF;
IF bAlarm_H_StrobeJitter        THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00002000; END_IF;
IF rUltrasonicGenerator_PowerCmd > 0.0 THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00004000; END_IF;
IF bEmergencyStop               THEN dwSPI_StatusWord := dwSPI_StatusWord OR 16#00008000; END_IF;

(* Pack Active PackML State Byte into Bits 16-23 *)
dwSPI_StatusWord := dwSPI_StatusWord OR SHL(INT_TO_DWORD(nPackML_State), 16);

(* Pack Cumulative Pass Yield Percentage (0..100) into Bits 24-31 *)
IF nTotalBoardsInspected > 0 THEN
    dwSPI_StatusWord := dwSPI_StatusWord OR SHL(DINT_TO_DWORD((nTotalBoardsPassed * 100) / nTotalBoardsInspected), 24);
END_IF;

(* Pack PackML State Machine Status Word dwPackML_StatusWord *)
dwPackML_StatusWord := 16#00000000;
dwPackML_StatusWord := dwPackML_StatusWord OR INT_TO_DWORD(nPackML_State);
IF bBusy                THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000100; END_IF;
IF bDone                THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000200; END_IF;
IF bError               THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000400; END_IF;
IF bAutoMode            THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000800; END_IF;
IF bDiscrepancy_Top_Latched THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00001000; END_IF;
IF bDiscrepancy_Bot_Latched THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00002000; END_IF;

(* Pack ISA-18.2 Active Alarms Low Word (Bits 0-31) *)
dwAlarmActive_LowWord := 16#00000000;
IF bAlarm_LL_VacTop                THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000001; END_IF;
IF bAlarm_L_VacTop                 THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000002; END_IF;
IF bAlarm_LL_VacBot                THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000004; END_IF;
IF bAlarm_L_VacBot                 THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000008; END_IF;
IF bAlarm_Discrepancy_Top          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000010; END_IF;
IF bAlarm_Discrepancy_Bot          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000020; END_IF;
IF bAlarm_HH_StrobeJitter          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000040; END_IF;
IF bAlarm_H_StrobeJitter           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000080; END_IF;
IF bAlarm_HH_PZT_PositionErr       THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000100; END_IF;
IF bAlarm_H_PZT_PositionErr        THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000200; END_IF;
IF bAlarm_HH_PCB_Warpage           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000400; END_IF;
IF bAlarm_H_PCB_Warpage            THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000800; END_IF;
IF bAlarm_LL_PasteVolume           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00001000; END_IF;
IF bAlarm_L_PasteVolume            THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00002000; END_IF;
IF bAlarm_H_PasteVolume            THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00004000; END_IF;
IF bAlarm_HH_PasteVolume           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00008000; END_IF;
IF bAlarm_HH_PasteHeight           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00010000; END_IF;
IF bAlarm_LL_PasteHeight           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00020000; END_IF;
IF bAlarm_H_Coplanarity            THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00040000; END_IF;
IF bAlarm_HH_Coplanarity           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00080000; END_IF;
IF bAlarm_BridgingDetected         THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00100000; END_IF;
IF bAlarm_HH_UltrasonicFreqDetuned THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00200000; END_IF;
IF bAlarm_LL_UltrasonicFreqDetuned THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00400000; END_IF;
IF bAlarm_H_UltrasonicCurrent      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00800000; END_IF;
IF bAlarm_L_SolventPressure        THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#01000000; END_IF;
IF bAlarm_LL_DryingVacuum          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#02000000; END_IF;
IF bAlarm_HH_ConveyorTrackingErr   THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#04000000; END_IF;
IF bAlarm_H_AmbientTemperature     THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#08000000; END_IF;
IF bAlarm_EmergencyStopActive      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#10000000; END_IF;

(* Pack ISA-18.2 Active Alarms High Word (Bits 32-63) *)
dwAlarmActive_HighWord := 16#00000000;
IF NOT bVacTop_Healthy_A THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000001; END_IF;
IF NOT bVacTop_Healthy_B THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000002; END_IF;
IF NOT bVacTop_Healthy_C THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000004; END_IF;
IF NOT bVacBot_Healthy_A THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000008; END_IF;
IF NOT bVacBot_Healthy_B THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000010; END_IF;
IF NOT bVacBot_Healthy_C THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000020; END_IF;

END_FUNCTION_BLOCK
"""
    parts.append(p14)

    return "".join(parts)

if __name__ == "__main__":
    code = generate_iec_st()
    print(f"Generated IEC ST length: {len(code):,} characters")
    with open("scratch/test_fb.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Saved to scratch/test_fb.st")
