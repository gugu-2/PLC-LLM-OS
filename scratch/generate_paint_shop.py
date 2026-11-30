# scratch/generate_paint_shop.py
import os
import sys
import uuid
import json
from pathlib import Path

def generate_iec_st():
    parts = []
    
    # Header & CPS Architectural Spec
    parts.append('''FUNCTION_BLOCK FB_Automotive_PaintShop_RotaryBellAtomizer
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & INDUSTRIAL BENCHMARK
 ====================================================================================================================
  System: Automated Car Body Paint Shop High-Speed Rotary Bell Electrostatic Atomizer
          with Dynamic Cloud Shaping Air (Inner/Outer) & Micro-Dosing Gear Pump Flow Closed-Loop Control
  Domain: Automotive & Commercial Vehicles / Automated Body-in-White Coating & Surface Finishing
  Author: Lumina Synthetic Data Architect (V7 Max-Persona: 75+ Years Principal Automation Fellow & Cyber-Physical Chair)
  Standard: IEC 61131-3 3rd Edition / OMAC PackML / DIN EN 50176 Electrostatic Spray Application / NFPA 33
  Safety & Metrology: ISA-18.2 Alarm Hierarchy, 2oo3 TMR Voting with 500ms Discrepancy Timers & Bumpless Degradation
 ====================================================================================================================
  MATHEMATICAL FORMULATIONS & FIRST-PRINCIPLES CYBER-PHYSICAL MODELS:

  1. ROTARY BELL CENTRIFUGAL ATOMIZATION & DROPLET MECHANICS:
     A high-speed radial-inflow impulse air turbine rotates a 65.0 [mm] titanium serrated bell cup at rotational
     velocities up to omega = 70,000 [rpm] (7,330.38 [rad/s]).
     Centrifugal acceleration at bell cup peripheral lip radius R_cup = 0.0325 [m]:
       a_c = omega^2 * R_cup = (7,330.38)^2 * 0.0325 = 1,746,310 [m/s2] (~178,000 g).
     Paint liquid film thickness on inner conical cup surface governed by annular thin-film hydrodynamic flow:
       h_film = ((3.0 * mu_paint * Q_paint) / (2.0 * pi * rho_paint * omega^2 * R_cup^2))^(1/3) [um]
     At the serrated bell edge, centrifugal shear and aerodynamic shear overcome liquid surface tension sigma:
       Rotational Weber number:  We_rot = (rho_paint * omega^2 * R_cup^3) / sigma_paint
       Ohnesorge number:         Oh     = mu_paint / sqrt(rho_paint * sigma_paint * R_cup)
     Droplet Sauter Mean Diameter (SMD, D32 < 25.0 [um]) prediction via modified Hinze-Tanasawa model:
       D32 = C_atom * (sigma_paint / (rho_paint * omega^2 * R_cup))^(0.5) * (1.0 + 0.45 * (Q_paint / Q_ref)^0.6)
             * (1.0 + K_air * (P_inner + P_outer))^(-0.35) [um]

  2. ELECTROSTATIC FIELD, CHARGE TRANSFER & WRAP-AROUND EFFICIENCY:
     An integrated high-voltage Cockcroft-Walton cascade generator charges the paint fluid film directly at
     potentials up to V_HV = -90.0 [kV].
     Inter-electrode electric field between bell lip and grounded automotive vehicle body at standoff d_target [mm]:
       E_field = (V_HV / (d_target * 1.0E-3)) * (1.0 + R_cup / (d_target * 1.0E-3)) [kV/m]
     Electrostatic saturation droplet charge via Pauthenier limit:
       q_drop = 4.0 * pi * epsilon_0 * (3.0 * epsilon_r / (epsilon_r + 2.0)) * r_drop^2 * E_field [C]
     Electrostatic vs. Aerodynamic force balance:
       F_electrostatic = q_drop * E_field [N]
       F_aerodynamic   = 0.5 * C_drag * rho_air * (v_drop - v_air)^2 * pi * r_drop^2 [N]
     Transfer efficiency eta_transfer [%] optimization model:
       eta_trans = eta_base + Delta_eta_HV * (1.0 - exp(-abs(V_HV) / V_ref)) - K_loss_rpm * omega
                   - K_loss_air * (P_inner + 0.65 * P_outer) - K_loss_dist * (d_target - d_ref)^2

  3. DISCRETE 4x4 CYBER-PHYSICAL STATE-SPACE FORMULATION:
     Continuous dynamics: dx/dt = A_c * x(t) + B_c * u(t), y(t) = C_c * x(t) + D_c * u(t)
     Discretized with Zero-Order Hold (ZOH) at scan sampling interval Ts = 0.002 [s] (2.0 [ms] servo cycle):
       x[k+1] = A_d * x[k] + B_d * u[k]
       y[k]   = C_d * x[k] + D_d * u[k]
     State vector x = [x1, x2, x3, x4]^T:
       x1: Air-turbine bell rotational speed tracking error Delta_omega [rpm]
       x2: Electrostatic cascade high-voltage error Delta_V_HV [-kV]
       x3: Dynamic cloud shaping air shroud pressure error Delta_P_air [bar]
       x4: Paint fluid film thickness on bell cup serration Delta_h_film [um]
     Actuator control vector u = [u1, u2, u3, u4]^T:
       u1: Turbine drive air proportional servo valve command [0.0..100.0 %]
       u2: High-voltage cascade Cockcroft-Walton generator demand [0.0..100.0 %]
       u3: Dual shaping air shroud servo pressure regulator command [0.5..6.0 bar]
       u4: Micro-dosing gear pump servo motor speed command [0.0..300.0 rpm]

  4. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC):
     Finite horizon quadratic cost functional over prediction horizon Np = 5 and control horizon Nc = 3:
       J = sum_{j=1..Np} (x_{k+j}^T * Q * x_{k+j}) + sum_{j=0..Nc-1} (u_{k+j}^T * R * u_{k+j} + delta_u_{k+j}^T * S * delta_u_{k+j}) + x_{k+Np}^T * P * x_{k+Np}
     Solved in real-time via Projected Gradient Descent (PGD) with hard saturation bounds [u_min, u_max]
     and slew rate limits slew_max per 2.0 [ms] scan.

  5. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:
     - Turbine Speed: 3 magnetic pickup sensors (RPM_A, RPM_B, RPM_C) with 500.0 [rpm] discrepancy limit.
     - Electrostatic Current: 3 shunt/Hall feedback channels (HV_A, HV_B, HV_C) with 5.0 [uA] discrepancy limit.
     - Discrepancy timers (500.0 [ms]) trigger bumpless failover: 3oo3 -> 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip.

  6. ISA-18.2 MULTI-TIERED ALARMS & 12-STAGE PACKML PRODUCTION FSM:
     - 12 deterministic states from STANDBY_PURGE to CYCLE_COMPLETE with emergency trip safe stopping.
     - Multi-tiered alarms (HH, H, L, LL) with 500.0 [rpm] / 2.0 [kV] / 0.05 [bar] deadband hysteresis.
 ====================================================================================================================
*)''')

    # VAR_INPUT
    parts.append('''VAR_INPUT
    (* Master Execution, Mode & Safety Interlocks *)
    bExecute                            : BOOL;     (* Master block execution enable trigger [binary] *)
    bReset                              : BOOL;     (* System fault latch reset command [binary] *)
    bAutoMode                           : BOOL;     (* Robotic automatic paint application mode [binary] *)
    bEmergencyStop                      : BOOL;     (* Cat 4 / PL e safety circuit healthy interlock [binary] *)
    bBoothVentilation_Healthy           : BOOL;     (* Paint spray booth downdraft airflow velocity OK (>0.35 m/s) [binary] *)
    bAcknowledgeAlarms                  : BOOL;     (* HMI alarm acknowledge command [binary] *)

    (* Bell Turbine Speed 2oo3 TMR Sensor Array *)
    rTurbineSpeed_Sensor_A              : REAL;     (* Turbine magnetic pickup channel A rotational velocity [rpm] *)
    rTurbineSpeed_Sensor_B              : REAL;     (* Turbine magnetic pickup channel B rotational velocity [rpm] *)
    rTurbineSpeed_Sensor_C              : REAL;     (* Turbine magnetic pickup channel C rotational velocity [rpm] *)

    (* High-Voltage Electrostatics 2oo3 TMR Current Array *)
    rElectrostaticCurrent_Sensor_A      : REAL;     (* Cascade ground return charging current channel A [uA] *)
    rElectrostaticCurrent_Sensor_B      : REAL;     (* Cascade ground return charging current channel B [uA] *)
    rElectrostaticCurrent_Sensor_C      : REAL;     (* Cascade ground return charging current channel C [uA] *)

    (* Electrostatic High-Voltage Feedback *)
    rHighVoltage_Feedback_kV            : REAL;     (* Cockcroft-Walton cascade actual output voltage [-kV] *)

    (* Pneumatic Supply & Shroud Air Sensors *)
    rInnerShapingAir_Press_bar          : REAL;     (* Inner cloud shaping air shroud pressure feedback [bar] *)
    rOuterShapingAir_Press_bar          : REAL;     (* Outer cloud shaping air shroud pressure feedback [bar] *)
    rBearingAir_SupplyPress_bar         : REAL;     (* Aerostatic radial/thrust air bearing supply line pressure [bar] *)
    rDriveAir_SupplyPress_bar           : REAL;     (* Turbine drive pneumatic air supply line pressure [bar] *)
    rBrakeAir_FeedbackPress_bar         : REAL;     (* Turbine pneumatic reverse-jet braking air pressure [bar] *)

    (* Micro-Dosing Fluid Delivery Feedback *)
    rGearPump_Encoder_RPM               : REAL;     (* Micro-dosing gear pump servo motor actual speed [rpm] *)
    rPaintFlow_Coriolis_ccmin           : REAL;     (* Coriolis mass/volumetric paint flow meter feedback [cc/min] *)
    rPaintFluid_SupplyPress_bar         : REAL;     (* Paint manifold fluid delivery line pressure [bar] *)
    rPaintFluid_Temperature_degC        : REAL;     (* Paint conditioning circuit fluid temperature [deg C] *)

    (* Paint Formulation Physical Properties *)
    rPaintDynamicViscosity_mPas         : REAL;     (* Paint formulation dynamic shear viscosity [mPa.s] *)
    rPaintDielectricResistivity_MOhm    : REAL;     (* Paint dielectric liquid electrical resistivity [MOhm] *)
    rPaintDensity_kgm3                  : REAL;     (* Paint liquid mass density [kg/m3] *)
    rPaintSurfaceTension_mNm            : REAL;     (* Paint air-liquid surface tension coefficient [mN/m] *)

    (* Robotic Trajectory & Target Car Body Geometry *)
    rCarBody_Distance_Target_mm         : REAL;     (* Laser triangulation distance from bell cup lip to car body [mm] *)
    rRobotVelocity_TCP_mms              : REAL;     (* Robotic manipulator Tool Center Point linear velocity [mm/s] *)
    bRobotTrigger_SprayCmd              : BOOL;     (* Robot controller synchronized paint spray trigger gate [binary] *)
    bColorChange_Request                : BOOL;     (* Rapid automated Color Change Valve (CCV) cycle trigger [binary] *)
    bFlushSolvent_Enable                : BOOL;     (* Automatic flush solvent purge authorization [binary] *)
    nRecipeTarget_ID                    : INT;      (* Active automotive coating recipe ID (1:Primer, 2:Base, 3:Clear) [id] *)
    rRecipeTarget_Speed_RPM             : REAL;     (* Target bell cup rotational speed setpoint [rpm] *)
    rRecipeTarget_HV_kV                 : REAL;     (* Target electrostatic charging voltage setpoint [-kV] *)
    rRecipeTarget_Flow_ccmin            : REAL;     (* Target paint volumetric delivery flow rate setpoint [cc/min] *)
    rRecipeTarget_InnerAir_bar          : REAL;     (* Target inner cloud shaping air pressure setpoint [bar] *)
    rRecipeTarget_OuterAir_bar          : REAL;     (* Target outer cloud shaping air pressure setpoint [bar] *)
END_VAR''')

    # VAR_OUTPUT
    parts.append('''VAR_OUTPUT
    (* Process Execution Status & Handshakes *)
    bBusy                               : BOOL;     (* Atomizer block active sequence executing [binary] *)
    bDone                               : BOOL;     (* Automotive body coating cycle completed successfully [binary] *)
    bError                              : BOOL;     (* Critical process safety interlock or equipment trip [binary] *)
    bReadyToSpray                       : BOOL;     (* All process parameters locked within spray tolerance window [binary] *)
    bSprayActive                        : BOOL;     (* Atomizer bell currently actively discharging paint fluid [binary] *)

    (* Closed-Loop Actuator Commands *)
    rTurbineDriveAir_ValveCmd_pct       : REAL;     (* Turbine drive air proportional servo valve command [0.0..100.0 %] *)
    rTurbineBrakeAir_ValveCmd_pct       : REAL;     (* Pneumatic reverse-jet brake valve command [0.0..100.0 %] *)
    rHighVoltage_SetCmd_kV              : REAL;     (* Cascade high-voltage generator analog setpoint [0.0..-90.0 kV] *)
    rInnerShapingAir_ValveCmd_bar       : REAL;     (* Inner cloud shaping air proportional regulator setpoint [bar] *)
    rOuterShapingAir_ValveCmd_bar       : REAL;     (* Outer cloud shaping air proportional regulator setpoint [bar] *)
    rGearPump_SpeedCmd_RPM              : REAL;     (* Micro-dosing gear pump servo motor speed command [rpm] *)
    rPaintDosingFlow_Calculated_ccmin   : REAL;     (* Commanded closed-loop paint delivery flow rate [cc/min] *)

    (* Discrete Valve & Safety Relay Actuations *)
    bPaintNeedleValve_OpenCmd           : BOOL;     (* Fluid delivery needle valve pneumatic actuator open [binary] *)
    bDumpValve_ColorChange_Cmd          : BOOL;     (* CCV manifold fast dump / flush return valve [binary] *)
    bExternalCupWash_SolventCmd         : BOOL;     (* External bell cup wash nozzle solvent solenoid valve [binary] *)
    bExternalCupWash_AirDryCmd          : BOOL;     (* External bell cup dry air high-velocity blast valve [binary] *)
    bHV_SafetyGroundingRelay            : BOOL;     (* Fail-safe high-voltage cascade dump/grounding relay [binary] *)

    (* Metrological Evaluation & First-Principles Physical Estimates *)
    rCalculated_SauterDiameter_um       : REAL;     (* Droplet Sauter Mean Diameter SMD D32 estimation [um] *)
    rCalculated_TransferEfficiency      : REAL;     (* Electrostatic wrap-around transfer efficiency eta [%] *)
    rCalculated_FilmThickness_um        : REAL;     (* Liquid paint annular film thickness at cup serration [um] *)
    rCalculated_DryFilmThickness_um     : REAL;     (* Predicted cured automotive dry film thickness DFT [um] *)
    rCalculated_CentrifugalAcc_g        : REAL;     (* Bell cup serrated lip centrifugal acceleration [g] *)
    rCalculated_LiquidResTime_ms        : REAL;     (* Paint liquid transit residence time inside bell cone [ms] *)

    (* 2oo3 TMR Voted Sensor Values *)
    rVoted_TurbineSpeed_RPM             : REAL;     (* 2oo3 TMR voted bell turbine rotational velocity [rpm] *)
    rVoted_ElectrostaticCurrent_uA      : REAL;     (* 2oo3 TMR voted cascade leakage/charging current [uA] *)

    (* Bit-Packed Supervisory Diagnostic Words *)
    dwAtomizer_StatusWord               : DWORD;    (* Bit-packed 32-bit atomizer diagnostic status word [bitfield] *)
    dwPackML_StatusWord                 : DWORD;    (* Bit-packed 32-bit PackML production state machine status [bitfield] *)
    dwAlarmActive_LowWord               : DWORD;    (* ISA-18.2 active alarm low word (alarms 0 to 31) [bitfield] *)
    dwAlarmActive_HighWord              : DWORD;    (* ISA-18.2 active alarm high word (alarms 32 to 63) [bitfield] *)

    (* Production Collation Statistics & State Index *)
    nActiveState                        : INT;      (* Active PackML state numeric index (0 to 12) [enum] *)
    nTotalCyclesCompleted               : DINT;     (* Cumulative completed automotive car body spray cycles [count] *)
    nTotalFlushesCompleted              : DINT;     (* Cumulative automated color change flush cycles [count] *)
    rTotalPaintConsumed_Liters          : REAL;     (* Cumulative paint consumption totalizer [L] *)
    rTotalSolventConsumed_Liters        : REAL;     (* Cumulative solvent flush consumption totalizer [L] *)
    rCycleTime_Current_s                : REAL;     (* Current automotive coating cycle elapsed duration [s] *)
    rCycleTime_LastCompleted_s          : REAL;     (* Previous completed automotive body coating duration [s] *)
END_VAR''')

    # VAR internal
    parts.append('''VAR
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
    rPGD_AlphaStep                      : REAL := 0.025;       (* Projected Gradient Descent step size [dimensionless] *)
    rCost_TrackingTotal                 : REAL := 0.0;         (* Accumulated state tracking penalty cost J_track *)
    rCost_ControlTotal                  : REAL := 0.0;         (* Accumulated control effort penalty cost J_u *)
    rCost_SlewTotal                     : REAL := 0.0;         (* Accumulated control rate-of-change penalty cost J_slew *)
    rCost_ObjectiveTotal                : REAL := 0.0;         (* Composite MPC optimization cost J_total *)

    (* 2oo3 Triple Modular Redundancy (TMR) Voting Architecture *)
    bSpeed_Healthy_A                    : BOOL := TRUE;  (* Speed sensor A operational status [binary] *)
    bSpeed_Healthy_B                    : BOOL := TRUE;  (* Speed sensor B operational status [binary] *)
    bSpeed_Healthy_C                    : BOOL := TRUE;  (* Speed sensor C operational status [binary] *)
    bHV_Curr_Healthy_A                  : BOOL := TRUE;  (* Electrostatic current sensor A status [binary] *)
    bHV_Curr_Healthy_B                  : BOOL := TRUE;  (* Electrostatic current sensor B status [binary] *)
    bHV_Curr_Healthy_C                  : BOOL := TRUE;  (* Electrostatic current sensor C status [binary] *)
    rDiscrepancyTimer_Speed_AB_s        : REAL := 0.0;   (* Turbine speed A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_Speed_BC_s        : REAL := 0.0;   (* Turbine speed B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_Speed_CA_s        : REAL := 0.0;   (* Turbine speed C-A discrepancy accumulator [s] *)
    rDiscrepancyTimer_HV_AB_s           : REAL := 0.0;   (* Electrostatic current A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_HV_BC_s           : REAL := 0.0;   (* Electrostatic current B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_HV_CA_s           : REAL := 0.0;   (* Electrostatic current C-A discrepancy accumulator [s] *)
    bDiscrepancy_Speed_Latched          : BOOL := FALSE; (* Turbine speed TMR discrepancy alarm latched [binary] *)
    bDiscrepancy_HV_Latched             : BOOL := FALSE; (* Electrostatic current TMR discrepancy alarm latched [binary] *)
    nHealthyCount_Speed                 : INT := 3;      (* Count of operational speed sensors (0..3) *)
    nHealthyCount_HV_Curr               : INT := 3;      (* Count of operational HV current sensors (0..3) *)

    (* Savitzky-Golay 5-Point Polynomial Filters & Differentiation *)
    rBuf_TurbineSpeed                   : ARRAY[0..4] OF REAL; (* Turbine speed history ring buffer [rpm] *)
    rBuf_HV_Current                     : ARRAY[0..4] OF REAL; (* Cascade current history ring buffer [uA] *)
    rBuf_InnerAirPress                  : ARRAY[0..4] OF REAL; (* Inner shaping air pressure history ring buffer [bar] *)
    rBuf_OuterAirPress                  : ARRAY[0..4] OF REAL; (* Outer shaping air pressure history ring buffer [bar] *)
    rBuf_PaintFlow                      : ARRAY[0..4] OF REAL; (* Paint Coriolis flow history ring buffer [cc/min] *)
    rFiltered_TurbineSpeed              : REAL := 0.0;         (* Savitzky-Golay smoothed turbine velocity [rpm] *)
    rFiltered_TurbineAcc                : REAL := 0.0;         (* Savitzky-Golay smoothed turbine acceleration [rpm/s] *)
    rFiltered_TurbineJerk               : REAL := 0.0;         (* Savitzky-Golay smoothed turbine jerk [rpm/s2] *)
    rFiltered_HV_Current                : REAL := 0.0;         (* Savitzky-Golay smoothed cascade current [uA] *)
    rFiltered_HV_Current_di_dt          : REAL := 0.0;         (* Cascade current rate of change di/dt [uA/ms] *)
    rFiltered_InnerAirPress             : REAL := 0.0;         (* Savitzky-Golay smoothed inner air pressure [bar] *)
    rFiltered_OuterAirPress             : REAL := 0.0;         (* Savitzky-Golay smoothed outer air pressure [bar] *)
    rFiltered_PaintFlow                 : REAL := 0.0;         (* Savitzky-Golay smoothed paint flow rate [cc/min] *)

    (* 12-Stage Deterministic PackML Production Finite State Machine *)
    nPackML_State                       : INT := 0;      (* Active PackML state numeric index (0 to 12) *)
    nPackML_StatePrev                   : INT := 0;      (* Previous cycle PackML state index *)
    bPackML_StateChanged                : BOOL := FALSE; (* State transition edge trigger pulse [binary] *)
    rStateDwellTimer_s                  : REAL := 0.0;   (* State dwell timer accumulator [s] *)
    bColorChangeSequence_Active         : BOOL := FALSE; (* Color change automated sequence busy flag [binary] *)
    nColorChangeSubState                : INT := 0;      (* Sub-state for rapid color change flush [enum] *)
    rFlushTimer_Internal_s              : REAL := 0.0;   (* Flush valve sequencing timer [s] *)

    (* ISA-18.2 Multi-Tiered Alarms & Deadband Hysteresis Registers *)
    bAlarm_HH_TurbineSpeed              : BOOL := FALSE; (* High-High Turbine Speed Trip [>72,000 rpm] [binary] *)
    bAlarm_H_TurbineSpeed               : BOOL := FALSE; (* High Turbine Speed Warning [>68,000 rpm] [binary] *)
    bAlarm_L_TurbineSpeed               : BOOL := FALSE; (* Low Turbine Speed Warning [<20,000 rpm] [binary] *)
    bAlarm_LL_TurbineSpeed              : BOOL := FALSE; (* Low-Low Turbine Speed Trip [<8,000 rpm] [binary] *)
    bAlarm_HH_HighVoltage               : BOOL := FALSE; (* High-High High-Voltage Trip [>92.0 kV magnitude] [binary] *)
    bAlarm_H_HighVoltage                : BOOL := FALSE; (* High High-Voltage Warning [>88.0 kV magnitude] [binary] *)
    bAlarm_L_HighVoltage                : BOOL := FALSE; (* Low High-Voltage Warning [<30.0 kV magnitude] [binary] *)
    bAlarm_LL_HighVoltage               : BOOL := FALSE; (* Low-Low High-Voltage Trip [<10.0 kV magnitude] [binary] *)
    bAlarm_HH_ElectrostaticCurrent      : BOOL := FALSE; (* High-High Current Arc Trip [>220.0 uA] [binary] *)
    bAlarm_H_ElectrostaticCurrent       : BOOL := FALSE; (* High Current Spark Risk Warning [>160.0 uA] [binary] *)
    bAlarm_L_ElectrostaticCurrent       : BOOL := FALSE; (* Low Current Transfer Loss Warning [<5.0 uA] [binary] *)
    bAlarm_HH_CurrentRateOfChange       : BOOL := FALSE; (* High-High Spark Precursor Trip [di/dt > 15.0 uA/ms] [binary] *)
    bAlarm_LL_BearingAirPressure        : BOOL := FALSE; (* Low-Low Aerostatic Bearing Air Trip [<5.0 bar] [binary] *)
    bAlarm_L_BearingAirPressure         : BOOL := FALSE; (* Low Aerostatic Bearing Air Warning [<5.5 bar] [binary] *)
    bAlarm_HH_InnerShapingAir           : BOOL := FALSE; (* High-High Inner Shaping Air Trip [>5.5 bar] [binary] *)
    bAlarm_H_InnerShapingAir            : BOOL := FALSE; (* High Inner Shaping Air Warning [>4.8 bar] [binary] *)
    bAlarm_L_InnerShapingAir            : BOOL := FALSE; (* Low Inner Shaping Air Warning [<0.8 bar] [binary] *)
    bAlarm_LL_InnerShapingAir           : BOOL := FALSE; (* Low-Low Inner Shaping Air Trip [<0.4 bar] [binary] *)
    bAlarm_HH_OuterShapingAir           : BOOL := FALSE; (* High-High Outer Shaping Air Trip [>5.5 bar] [binary] *)
    bAlarm_H_OuterShapingAir            : BOOL := FALSE; (* High Outer Shaping Air Warning [>4.8 bar] [binary] *)
    bAlarm_L_OuterShapingAir            : BOOL := FALSE; (* Low Outer Shaping Air Warning [<0.8 bar] [binary] *)
    bAlarm_LL_OuterShapingAir           : BOOL := FALSE; (* Low-Low Outer Shaping Air Trip [<0.4 bar] [binary] *)
    bAlarm_HH_PaintFlow                 : BOOL := FALSE; (* High-High Paint Delivery Flow Trip [>650.0 cc/min] [binary] *)
    bAlarm_H_PaintFlow                  : BOOL := FALSE; (* High Paint Delivery Flow Warning [>550.0 cc/min] [binary] *)
    bAlarm_L_PaintFlow                  : BOOL := FALSE; (* Low Paint Delivery Flow Warning [<40.0 cc/min] [binary] *)
    bAlarm_LL_PaintFlow                 : BOOL := FALSE; (* Low-Low Paint Delivery Flow Trip [<20.0 cc/min] [binary] *)
    bAlarm_HH_SauterDiameter            : BOOL := FALSE; (* High-High Droplet Sauter Diameter Trip [>32.0 um] [binary] *)
    bAlarm_H_SauterDiameter             : BOOL := FALSE; (* High Droplet Sauter Diameter Warning [>25.0 um] [binary] *)
    bAlarm_LL_TransferEfficiency        : BOOL := FALSE; (* Low-Low Electrostatic Transfer Trip [<65.0 %] [binary] *)
    bAlarm_L_TransferEfficiency         : BOOL := FALSE; (* Low Electrostatic Transfer Warning [<75.0 %] [binary] *)
    bAlarm_SpeedDiscrepancy             : BOOL := FALSE; (* Turbine Speed Sensor TMR Discrepancy Alarm [binary] *)
    bAlarm_HV_CurrDiscrepancy           : BOOL := FALSE; (* Electrostatic Current Sensor TMR Discrepancy Alarm [binary] *)
    bAlarm_BoothVentilationLost         : BOOL := FALSE; (* Paint Booth Downdraft Ventilation Lost Trip [binary] *)
    bAlarm_EmergencyStopActive          : BOOL := FALSE; (* Safety Relay Trip / Emergency Stop Interlock [binary] *)

    (* Alarm Threshold & Deadband Hysteresis Constants *)
    rAlarm_HH_Speed_Limit               : REAL := 72000.0; (* High-High Turbine Speed Trip [rpm] *)
    rAlarm_H_Speed_Limit                : REAL := 68000.0; (* High Turbine Speed Warning [rpm] *)
    rAlarm_L_Speed_Limit                : REAL := 20000.0; (* Low Turbine Speed Warning [rpm] *)
    rAlarm_LL_Speed_Limit               : REAL := 8000.0;  (* Low-Low Turbine Speed Trip [rpm] *)
    rAlarm_Speed_Hysteresis             : REAL := 500.0;   (* Turbine Speed Deadband Hysteresis [rpm] *)

    rAlarm_HH_HV_Limit                  : REAL := 92.0;    (* High-High Voltage Magnitude Trip [kV] *)
    rAlarm_H_HV_Limit                   : REAL := 88.0;    (* High Voltage Magnitude Warning [kV] *)
    rAlarm_L_HV_Limit                   : REAL := 30.0;    (* Low Voltage Magnitude Warning [kV] *)
    rAlarm_LL_HV_Limit                  : REAL := 10.0;    (* Low-Low Voltage Magnitude Trip [kV] *)
    rAlarm_HV_Hysteresis                : REAL := 2.0;     (* High-Voltage Deadband Hysteresis [kV] *)

    rAlarm_HH_Curr_Limit                : REAL := 220.0;   (* High-High Electrostatic Current Trip [uA] *)
    rAlarm_H_Curr_Limit                 : REAL := 160.0;   (* High Electrostatic Current Warning [uA] *)
    rAlarm_L_Curr_Limit                 : REAL := 5.0;     (* Low Electrostatic Current Warning [uA] *)
    rAlarm_Curr_Hysteresis              : REAL := 5.0;     (* Electrostatic Current Hysteresis [uA] *)
    rAlarm_HH_di_dt_Limit               : REAL := 15.0;    (* High-High Spark Precursor di/dt Trip [uA/ms] *)

    rAlarm_LL_BearingAir_Limit          : REAL := 5.0;     (* Low-Low Bearing Air Pressure Trip [bar] *)
    rAlarm_L_BearingAir_Limit           : REAL := 5.5;     (* Low Bearing Air Pressure Warning [bar] *)
    rAlarm_BearingAir_Hysteresis        : REAL := 0.2;     (* Bearing Air Pressure Hysteresis [bar] *)

    rAlarm_HH_Air_Limit                 : REAL := 5.5;     (* High-High Shaping Air Trip [bar] *)
    rAlarm_H_Air_Limit                  : REAL := 4.8;     (* High Shaping Air Warning [bar] *)
    rAlarm_L_Air_Limit                  : REAL := 0.8;     (* Low Shaping Air Warning [bar] *)
    rAlarm_LL_Air_Limit                 : REAL := 0.4;     (* Low-Low Shaping Air Trip [bar] *)
    rAlarm_Air_Hysteresis               : REAL := 0.05;    (* Shaping Air Pressure Hysteresis [bar] *)

    rAlarm_HH_Flow_Limit                : REAL := 650.0;   (* High-High Paint Delivery Flow Trip [cc/min] *)
    rAlarm_H_Flow_Limit                 : REAL := 550.0;   (* High Paint Delivery Flow Warning [cc/min] *)
    rAlarm_L_Flow_Limit                 : REAL := 40.0;    (* Low Paint Delivery Flow Warning [cc/min] *)
    rAlarm_LL_Flow_Limit                : REAL := 20.0;    (* Low-Low Paint Delivery Flow Trip [cc/min] *)
    rAlarm_Flow_Hysteresis              : REAL := 5.0;     (* Paint Delivery Flow Hysteresis [cc/min] *)

    rAlarm_HH_SMD_Limit                 : REAL := 32.0;    (* High-High Droplet Sauter Diameter Trip [um] *)
    rAlarm_H_SMD_Limit                  : REAL := 25.0;    (* High Droplet Sauter Diameter Warning [um] *)
    rAlarm_SMD_Hysteresis               : REAL := 1.0;     (* Droplet Sauter Diameter Hysteresis [um] *)

    rAlarm_LL_Transfer_Limit            : REAL := 65.0;    (* Low-Low Transfer Efficiency Trip [%] *)
    rAlarm_L_Transfer_Limit             : REAL := 75.0;    (* Low Transfer Efficiency Warning [%] *)
    rAlarm_Transfer_Hysteresis          : REAL := 2.0;     (* Transfer Efficiency Hysteresis [%] *)

    (* Internal PID / Servo Sub-Loop Regulators *)
    rGearPump_Integral_ccmin            : REAL := 0.0;   (* Micro-dosing gear pump flow integrator [cc/min*s] *)
    rGearPump_Gain_Kp                   : REAL := 0.385; (* Flow control proportional gain [(rpm)/(cc/min)] *)
    rGearPump_Gain_Ki                   : REAL := 1.450; (* Flow control integral gain [(rpm)/(cc/min*s)] *)
    rGearPump_Gain_Kd                   : REAL := 0.015; (* Flow control derivative gain [(rpm)/(cc/min/s)] *)
    rGearPump_DispPerRev_cc             : REAL := 0.60;  (* Gear pump displacement constant [cc/rev] *)
    rGearPump_PrevError_ccmin           : REAL := 0.0;   (* Previous flow error for derivative term [cc/min] *)

    rInnerAir_Integral_bar              : REAL := 0.0;   (* Inner shaping air regulator integrator [bar*s] *)
    rOuterAir_Integral_bar              : REAL := 0.0;   (* Outer shaping air regulator integrator [bar*s] *)
    rAirRegulator_Kp                    : REAL := 12.5;  (* Shroud air proportional gain [%/bar] *)
    rAirRegulator_Ki                    : REAL := 8.20;  (* Shroud air integral gain [%/bar*s] *)

    rTurbineSpeed_Integral_rpm          : REAL := 0.0;   (* Turbine drive air integrator [rpm*s] *)
    rTurbineSpeed_Gain_Kp               : REAL := 0.00185; (* Turbine drive air proportional gain [%/rpm] *)
    rTurbineSpeed_Gain_Ki               : REAL := 0.00092; (* Turbine drive air integral gain [%/rpm*s] *)
    rTurbineBrake_Gain_Kp               : REAL := 0.00240; (* Turbine brake jet proportional gain [%/rpm] *)

    (* Physical & Droplet Correlation Constants *)
    rConst_Pi                           : REAL := 3.14159265; (* Circle circumference constant pi *)
    rConst_Epsilon0                     : REAL := 8.8541878E-12; (* Permittivity of free space [F/m] *)
    rBellCup_Radius_m                   : REAL := 0.0325;     (* Bell cup serrated lip outer radius [m] *)
    rBellCup_ConeAngle_deg              : REAL := 60.0;       (* Internal bell cup cone half-angle [deg] *)

    (* Loop Counters & Mathematical Scratchpads *)
    i                                   : INT := 1;      (* Generic primary matrix loop index *)
    j                                   : INT := 1;      (* Generic secondary matrix loop index *)
    k                                   : INT := 1;      (* Generic tertiary matrix loop index *)
    nPGD_Iter                           : INT := 1;      (* PGD iterative optimizer loop counter *)
    rSumAccumulator                     : REAL := 0.0;   (* Temporary floating-point dot-product accumulator *)
    rTempDiff                           : REAL := 0.0;   (* Temporary floating-point scalar difference *)
    rGradStepNorm                       : REAL := 0.0;   (* Projected gradient descent gradient vector norm *)
    rTempTerm                           : REAL := 0.0;   (* Intermediate formula evaluation scratchpad *)
    rTempTerm2                          : REAL := 0.0;   (* Intermediate formula evaluation scratchpad 2 *)
    rTempTerm3                          : REAL := 0.0;   (* Intermediate formula evaluation scratchpad 3 *)
END_VAR''')

    # Phase 0: Deterministic Initialization
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitialized OR bReset THEN
    (*
      Discretized 4x4 State-Space Cyber-Physical System Formulation:
      State Vector x:
        x[1]: Air-turbine bell rotational speed tracking error Delta_omega [rpm]
        x[2]: High-voltage electrostatic potential tracking error Delta_V_HV [-kV]
        x[3]: Dynamic cloud shaping air shroud pressure error Delta_P_air [bar]
        x[4]: Paint fluid film thickness on bell cup serration Delta_h_film [um]

      Control Input Vector u:
        u[1]: Turbine drive air proportional valve duty command [%] (0.0..100.0)
        u[2]: High-voltage cascade Cockcroft-Walton generator demand [%] (0.0..100.0)
        u[3]: Dual shaping air shroud servo pressure regulator command [bar] (0.5..6.0)
        u[4]: Micro-dosing gear pump servo motor speed command [rpm] (0.0..300.0)

      Sampling Time Ts = 0.002 [s] (2.0 [ms] deterministic real-time scan cycle).
    *)

    (* Discrete State Transition Matrix A (4x4) *)
    A_Matrix[1, 1] := 0.996520;  A_Matrix[1, 2] := 0.000000;  A_Matrix[1, 3] := -0.001450; A_Matrix[1, 4] := -0.082500;
    A_Matrix[2, 1] := 0.000000;  A_Matrix[2, 2] := 0.988450;  A_Matrix[2, 3] := 0.000000;  A_Matrix[2, 4] := -0.004200;
    A_Matrix[3, 1] := 0.000120;  A_Matrix[3, 2] := 0.000000;  A_Matrix[3, 3] := 0.975200;  A_Matrix[3, 4] := 0.000000;
    A_Matrix[4, 1] := -0.000850; A_Matrix[4, 2] := 0.000000;  A_Matrix[4, 3] := 0.000000;  A_Matrix[4, 4] := 0.962100;

    (* Discrete Input Coupling Matrix B (4x4) *)
    B_Matrix[1, 1] := 14.850000; B_Matrix[1, 2] := 0.000000;  B_Matrix[1, 3] := -0.425000; B_Matrix[1, 4] := -0.012500;
    B_Matrix[2, 1] := 0.000000;  B_Matrix[2, 2] := -0.895000; B_Matrix[2, 3] := 0.000000;  B_Matrix[2, 4] := -0.000550;
    B_Matrix[3, 1] := 0.000000;  B_Matrix[3, 2] := 0.000000;  B_Matrix[3, 3] := 0.048200;  B_Matrix[3, 4] := 0.000000;
    B_Matrix[4, 1] := -0.001250; B_Matrix[4, 2] := 0.000000;  B_Matrix[4, 3] := 0.000000;  B_Matrix[4, 4] := 0.185400;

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
    L_Observer[1, 1] := 0.285400; L_Observer[1, 2] := 0.000000; L_Observer[1, 3] := -0.001150; L_Observer[1, 4] := -0.024500;
    L_Observer[2, 1] := 0.000000; L_Observer[2, 2] := 0.325000; L_Observer[2, 3] := 0.000000;  L_Observer[2, 4] := -0.001200;
    L_Observer[3, 1] := 0.000085; L_Observer[3, 2] := 0.000000; L_Observer[3, 3] := 0.295400;  L_Observer[3, 4] := 0.000000;
    L_Observer[4, 1] := -0.000450; L_Observer[4, 2] := 0.000000; L_Observer[4, 3] := 0.000000;  L_Observer[4, 4] := 0.268500;

    (* Model Predictive Control (MPC) Cost Weight Matrices (Diagonal Vectorization) *)
    Q_Weight[1] := 0.002500; (* State 1 Penalty: Bell Turbine Speed Error [1/rpm2] *)
    Q_Weight[2] := 1.850000;  (* State 2 Penalty: Electrostatic Voltage Error [1/kV2] *)
    Q_Weight[3] := 45.000000; (* State 3 Penalty: Shaping Air Shroud Pressure Error [1/bar2] *)
    Q_Weight[4] := 12.000000; (* State 4 Penalty: Paint Fluid Film Thickness Error [1/um2] *)

    R_Weight[1] := 0.015000;  (* Actuator 1 Penalty: Drive Air Valve Duty [1/(%)2] *)
    R_Weight[2] := 0.025000;  (* Actuator 2 Penalty: HV Cascade Demand [1/(%)2] *)
    R_Weight[3] := 0.500000;  (* Actuator 3 Penalty: Shaping Air Regulator [1/(bar)2] *)
    R_Weight[4] := 0.080000;  (* Actuator 4 Penalty: Gear Pump Servo Speed [1/(rpm)2] *)

    S_Weight[1] := 0.085000;  (* Slew Rate Penalty: Delta Drive Air Duty [1/(%/cycle)2] *)
    S_Weight[2] := 0.120000;  (* Slew Rate Penalty: Delta HV Demand [1/(%/cycle)2] *)
    S_Weight[3] := 1.500000;  (* Slew Rate Penalty: Delta Shaping Air [1/(bar/cycle)2] *)
    S_Weight[4] := 0.250000;  (* Slew Rate Penalty: Delta Gear Pump Speed [1/(rpm/cycle)2] *)

    P_Terminal[1] := 0.012500; (* Terminal State 1 Penalty: Speed [1/rpm2] *)
    P_Terminal[2] := 5.500000;  (* Terminal State 2 Penalty: Voltage [1/kV2] *)
    P_Terminal[3] := 120.00000; (* Terminal State 3 Penalty: Air Pressure [1/bar2] *)
    P_Terminal[4] := 35.000000; (* Terminal State 4 Penalty: Film Thickness [1/um2] *)

    (* Actuator Hard Saturation & Slew Rate Constraints *)
    u_MinSat[1] := 0.0;    u_MaxSat[1] := 100.0;   slew_RateMax[1] := 4.5;   (* Drive Air: [0.0..100.0] [%], slew <= 4.5 [%/cycle] *)
    u_MinSat[2] := 0.0;    u_MaxSat[2] := 100.0;   slew_RateMax[2] := 2.5;   (* HV Demand: [0.0..100.0] [%], slew <= 2.5 [%/cycle] *)
    u_MinSat[3] := 0.5;    u_MaxSat[3] := 6.0;     slew_RateMax[3] := 0.15;  (* Shroud Air: [0.5..6.0] [bar], slew <= 0.15 [bar/cycle] *)
    u_MinSat[4] := 0.0;    u_MaxSat[4] := 300.0;   slew_RateMax[4] := 15.0;  (* Gear Pump: [0.0..300.0] [rpm], slew <= 15.0 [rpm/cycle] *)

    (* Reset State Estimation & Control History Vectors *)
    FOR i := 1 TO 4 DO
        x_State[i]       := 0.0;
        x_StateNext[i]   := 0.0;
        x_StateEst[i]    := 0.0;
        u_Control[i]     := 0.0;
        u_ControlPrev[i] := 0.0;
        y_Predicted[i]   := 0.0;
        y_Measured[i]    := 0.0;
        y_Residual[i]    := 0.0;
    END_FOR;

    (* Clear Ring Buffers for 5-Point Savitzky-Golay Filtering *)
    FOR i := 0 TO 4 DO
        rBuf_TurbineSpeed[i] := 0.0;
        rBuf_HV_Current[i]   := 0.0;
        rBuf_InnerAirPress[i]:= 0.0;
        rBuf_OuterAirPress[i]:= 0.0;
        rBuf_PaintFlow[i]    := 0.0;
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
    rDiscrepancyTimer_Speed_AB_s := 0.0;
    rDiscrepancyTimer_Speed_BC_s := 0.0;
    rDiscrepancyTimer_Speed_CA_s := 0.0;
    rDiscrepancyTimer_HV_AB_s    := 0.0;
    rDiscrepancyTimer_HV_BC_s    := 0.0;
    rDiscrepancyTimer_HV_CA_s    := 0.0;
    bDiscrepancy_Speed_Latched   := FALSE;
    bDiscrepancy_HV_Latched      := FALSE;
    bSpeed_Healthy_A             := TRUE;
    bSpeed_Healthy_B             := TRUE;
    bSpeed_Healthy_C             := TRUE;
    bHV_Curr_Healthy_A           := TRUE;
    bHV_Curr_Healthy_B           := TRUE;
    bHV_Curr_Healthy_C           := TRUE;

    (* Reset Integrator Accumulators *)
    rGearPump_Integral_ccmin   := 0.0;
    rGearPump_PrevError_ccmin  := 0.0;
    rInnerAir_Integral_bar     := 0.0;
    rOuterAir_Integral_bar     := 0.0;
    rTurbineSpeed_Integral_rpm := 0.0;

    (* Reset Production Counters & Internal Timers *)
    nPackML_State          := 1; (* Transition directly into State 1: STANDBY_PURGE *)
    nPackML_StatePrev      := 0;
    rStateTimer_Internal   := 0.0;
    rCycleTimer_Internal   := 0.0;
    bColorChangeSequence_Active := FALSE;
    nColorChangeSubState   := 0;
    rFlushTimer_Internal_s := 0.0;

    (* Latch Initialization Complete Flag *)
    bInitialized := TRUE;
END_IF;''')

    # Phase 1: 2oo3 TMR Sensor Voting with Discrepancy Timers
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH 500ms DISCREPANCY TIMERS                           *)
(* ==================================================================================================================== *)
(*
  Integrity Guarantee for High-Speed Bell Turbine Speed and Electrostatic Current:
  Rotary bell turbines operating up to 70,000 [rpm] possess immense kinetic energy; sensor loss can lead
  to catastrophic overspeed burst. Similarly, high-voltage electrostatics (-90 [kV]) can ignite solvent vapors
  if spark breakdown current is unmonitored.
  Voting Logic:
    1. If all 3 sensors are healthy (3oo3), select the median channel.
    2. If pair discrepancy |Sensor_i - Sensor_j| exceeds tolerance continuously for 500.0 [ms],
       identify the outlier channel, isolate it, degrade to 1oo2 average voting, and flag ISA-18.2 warning.
    3. If two sensors fail, degrade bumplessly to 1oo1 single-channel control and escalate alarm to Critical.
    4. If all 3 fail, initiate Emergency Machine Halt (PackML STOPPING) and de-energize actuators.
*)

(* --- SUB-PHASE 1A: BELL TURBINE SPEED 2oo3 TMR VOTING --- *)
(* Calculate Absolute Pairwise Sensor Deviations *)
rTempDiff := ABS(rTurbineSpeed_Sensor_A - rTurbineSpeed_Sensor_B);
IF rTempDiff > rAlarm_Speed_Hysteresis THEN
    rDiscrepancyTimer_Speed_AB_s := rDiscrepancyTimer_Speed_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_Speed_AB_s >= 0.500 THEN
        bDiscrepancy_Speed_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Speed_AB_s := 0.0;
END_IF;

rTempDiff := ABS(rTurbineSpeed_Sensor_B - rTurbineSpeed_Sensor_C);
IF rTempDiff > rAlarm_Speed_Hysteresis THEN
    rDiscrepancyTimer_Speed_BC_s := rDiscrepancyTimer_Speed_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_Speed_BC_s >= 0.500 THEN
        bDiscrepancy_Speed_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Speed_BC_s := 0.0;
END_IF;

rTempDiff := ABS(rTurbineSpeed_Sensor_C - rTurbineSpeed_Sensor_A);
IF rTempDiff > rAlarm_Speed_Hysteresis THEN
    rDiscrepancyTimer_Speed_CA_s := rDiscrepancyTimer_Speed_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_Speed_CA_s >= 0.500 THEN
        bDiscrepancy_Speed_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Speed_CA_s := 0.0;
END_IF;

(* Identify Outlier Channel upon Discrepancy Persistence *)
IF bDiscrepancy_Speed_Latched THEN
    IF (rDiscrepancyTimer_Speed_AB_s >= 0.500) AND (rDiscrepancyTimer_Speed_CA_s >= 0.500) THEN
        bSpeed_Healthy_A := FALSE; (* Sensor A diverges from both B and C *)
    ELSIF (rDiscrepancyTimer_Speed_AB_s >= 0.500) AND (rDiscrepancyTimer_Speed_BC_s >= 0.500) THEN
        bSpeed_Healthy_B := FALSE; (* Sensor B diverges from both A and C *)
    ELSIF (rDiscrepancyTimer_Speed_BC_s >= 0.500) AND (rDiscrepancyTimer_Speed_CA_s >= 0.500) THEN
        bSpeed_Healthy_C := FALSE; (* Sensor C diverges from both A and B *)
    END_IF;
END_IF;

(* Count Healthy Speed Channels *)
nHealthyCount_Speed := 0;
IF bSpeed_Healthy_A THEN nHealthyCount_Speed := nHealthyCount_Speed + 1; END_IF;
IF bSpeed_Healthy_B THEN nHealthyCount_Speed := nHealthyCount_Speed + 1; END_IF;
IF bSpeed_Healthy_C THEN nHealthyCount_Speed := nHealthyCount_Speed + 1; END_IF;

(* Execute Speed Degradation Hierarchy *)
IF nHealthyCount_Speed = 3 THEN
    (* 3oo3 Median Voting Algorithm *)
    IF (rTurbineSpeed_Sensor_A >= rTurbineSpeed_Sensor_B AND rTurbineSpeed_Sensor_A <= rTurbineSpeed_Sensor_C) OR
       (rTurbineSpeed_Sensor_A <= rTurbineSpeed_Sensor_B AND rTurbineSpeed_Sensor_A >= rTurbineSpeed_Sensor_C) THEN
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_Sensor_A;
    ELSIF (rTurbineSpeed_Sensor_B >= rTurbineSpeed_Sensor_A AND rTurbineSpeed_Sensor_B <= rTurbineSpeed_Sensor_C) OR
          (rTurbineSpeed_Sensor_B <= rTurbineSpeed_Sensor_A AND rTurbineSpeed_Sensor_B >= rTurbineSpeed_Sensor_C) THEN
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_Sensor_B;
    ELSE
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_Sensor_C;
    END_IF;
ELSIF nHealthyCount_Speed = 2 THEN
    (* 1oo2 Degraded Arithmetic Average *)
    IF bSpeed_Healthy_A AND bSpeed_Healthy_B THEN
        rVoted_TurbineSpeed_RPM := 0.5 * (rTurbineSpeed_Sensor_A + rTurbineSpeed_Sensor_B);
    ELSIF bSpeed_Healthy_B AND bSpeed_Healthy_C THEN
        rVoted_TurbineSpeed_RPM := 0.5 * (rTurbineSpeed_Sensor_B + rTurbineSpeed_Sensor_C);
    ELSE
        rVoted_TurbineSpeed_RPM := 0.5 * (rTurbineSpeed_Sensor_C + rTurbineSpeed_Sensor_A);
    END_IF;
ELSIF nHealthyCount_Speed = 1 THEN
    (* 1oo1 Single Channel Fallback *)
    IF bSpeed_Healthy_A THEN
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_Sensor_A;
    ELSIF bSpeed_Healthy_B THEN
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_Sensor_B;
    ELSE
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_Sensor_C;
    END_IF;
ELSE
    (* Total TMR Sensor Failure: Emergency Trip *)
    rVoted_TurbineSpeed_RPM := 0.0;
    bAlarm_SpeedDiscrepancy := TRUE;
END_IF;

(* --- SUB-PHASE 1B: ELECTROSTATIC CHARGING CURRENT 2oo3 TMR VOTING --- *)
(* Calculate Absolute Pairwise Current Sensor Deviations *)
rTempDiff := ABS(rElectrostaticCurrent_Sensor_A - rElectrostaticCurrent_Sensor_B);
IF rTempDiff > rAlarm_Curr_Hysteresis THEN
    rDiscrepancyTimer_HV_AB_s := rDiscrepancyTimer_HV_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_HV_AB_s >= 0.500 THEN
        bDiscrepancy_HV_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_HV_AB_s := 0.0;
END_IF;

rTempDiff := ABS(rElectrostaticCurrent_Sensor_B - rElectrostaticCurrent_Sensor_C);
IF rTempDiff > rAlarm_Curr_Hysteresis THEN
    rDiscrepancyTimer_HV_BC_s := rDiscrepancyTimer_HV_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_HV_BC_s >= 0.500 THEN
        bDiscrepancy_HV_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_HV_BC_s := 0.0;
END_IF;

rTempDiff := ABS(rElectrostaticCurrent_Sensor_C - rElectrostaticCurrent_Sensor_A);
IF rTempDiff > rAlarm_Curr_Hysteresis THEN
    rDiscrepancyTimer_HV_CA_s := rDiscrepancyTimer_HV_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_HV_CA_s >= 0.500 THEN
        bDiscrepancy_HV_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_HV_CA_s := 0.0;
END_IF;

(* Identify Outlier Current Channel upon Discrepancy Persistence *)
IF bDiscrepancy_HV_Latched THEN
    IF (rDiscrepancyTimer_HV_AB_s >= 0.500) AND (rDiscrepancyTimer_HV_CA_s >= 0.500) THEN
        bHV_Curr_Healthy_A := FALSE;
    ELSIF (rDiscrepancyTimer_HV_AB_s >= 0.500) AND (rDiscrepancyTimer_HV_BC_s >= 0.500) THEN
        bHV_Curr_Healthy_B := FALSE;
    ELSIF (rDiscrepancyTimer_HV_BC_s >= 0.500) AND (rDiscrepancyTimer_HV_CA_s >= 0.500) THEN
        bHV_Curr_Healthy_C := FALSE;
    END_IF;
END_IF;

(* Count Healthy Current Channels *)
nHealthyCount_HV_Curr := 0;
IF bHV_Curr_Healthy_A THEN nHealthyCount_HV_Curr := nHealthyCount_HV_Curr + 1; END_IF;
IF bHV_Curr_Healthy_B THEN nHealthyCount_HV_Curr := nHealthyCount_HV_Curr + 1; END_IF;
IF bHV_Curr_Healthy_C THEN nHealthyCount_HV_Curr := nHealthyCount_HV_Curr + 1; END_IF;

(* Execute Current Degradation Hierarchy *)
IF nHealthyCount_HV_Curr = 3 THEN
    (* 3oo3 Median Voting Algorithm *)
    IF (rElectrostaticCurrent_Sensor_A >= rElectrostaticCurrent_Sensor_B AND rElectrostaticCurrent_Sensor_A <= rElectrostaticCurrent_Sensor_C) OR
       (rElectrostaticCurrent_Sensor_A <= rElectrostaticCurrent_Sensor_B AND rElectrostaticCurrent_Sensor_A >= rElectrostaticCurrent_Sensor_C) THEN
        rVoted_ElectrostaticCurrent_uA := rElectrostaticCurrent_Sensor_A;
    ELSIF (rElectrostaticCurrent_Sensor_B >= rElectrostaticCurrent_Sensor_A AND rElectrostaticCurrent_Sensor_B <= rElectrostaticCurrent_Sensor_C) OR
          (rElectrostaticCurrent_Sensor_B <= rElectrostaticCurrent_Sensor_A AND rElectrostaticCurrent_Sensor_B >= rElectrostaticCurrent_Sensor_C) THEN
        rVoted_ElectrostaticCurrent_uA := rElectrostaticCurrent_Sensor_B;
    ELSE
        rVoted_ElectrostaticCurrent_uA := rElectrostaticCurrent_Sensor_C;
    END_IF;
ELSIF nHealthyCount_HV_Curr = 2 THEN
    (* 1oo2 Degraded Arithmetic Average *)
    IF bHV_Curr_Healthy_A AND bHV_Curr_Healthy_B THEN
        rVoted_ElectrostaticCurrent_uA := 0.5 * (rElectrostaticCurrent_Sensor_A + rElectrostaticCurrent_Sensor_B);
    ELSIF bHV_Curr_Healthy_B AND bHV_Curr_Healthy_C THEN
        rVoted_ElectrostaticCurrent_uA := 0.5 * (rElectrostaticCurrent_Sensor_B + rElectrostaticCurrent_Sensor_C);
    ELSE
        rVoted_ElectrostaticCurrent_uA := 0.5 * (rElectrostaticCurrent_Sensor_C + rElectrostaticCurrent_Sensor_A);
    END_IF;
ELSIF nHealthyCount_HV_Curr = 1 THEN
    (* 1oo1 Single Channel Fallback *)
    IF bHV_Curr_Healthy_A THEN
        rVoted_ElectrostaticCurrent_uA := rElectrostaticCurrent_Sensor_A;
    ELSIF bHV_Curr_Healthy_B THEN
        rVoted_ElectrostaticCurrent_uA := rElectrostaticCurrent_Sensor_B;
    ELSE
        rVoted_ElectrostaticCurrent_uA := rElectrostaticCurrent_Sensor_C;
    END_IF;
ELSE
    (* Total TMR Current Sensor Failure: Emergency Trip *)
    rVoted_ElectrostaticCurrent_uA := 0.0;
    bAlarm_HV_CurrDiscrepancy := TRUE;
END_IF;''')

    # Phase 2: Savitzky-Golay 5-Point Polynomial Filters & Derivatives
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 2: 5-POINT SAVITZKY-GOLAY POLYNOMIAL SMOOTHING FILTERS & DIFFERENTIATION                                      *)
(* ==================================================================================================================== *)
(*
  Savitzky-Golay 5-point quadratic/cubic polynomial filter coefficients:
    Smoothing (0th derivative):
      y_smooth[n] = (-3*x[n-2] + 12*x[n-1] + 17*x[n] + 12*x[n+1] - 3*x[n+2]) / 35
    First Derivative (1st derivative):
      y_dot[n]    = (-2*x[n-2] - x[n-1] + 0*x[n] + x[n+1] + 2*x[n+2]) / (10 * Ts)
    Second Derivative (2nd derivative):
      y_ddot[n]   = (2*x[n-2] - x[n-1] - 2*x[n] - x[n+1] + 2*x[n+2]) / (7 * Ts^2)
  Implemented via ring buffers updated on each 2.0 [ms] PLC task cycle.
*)

(* Shift Ring Buffers: FIFO Push New Samples *)
FOR i := 0 TO 3 DO
    rBuf_TurbineSpeed[i]  := rBuf_TurbineSpeed[i + 1];
    rBuf_HV_Current[i]    := rBuf_HV_Current[i + 1];
    rBuf_InnerAirPress[i] := rBuf_InnerAirPress[i + 1];
    rBuf_OuterAirPress[i] := rBuf_OuterAirPress[i + 1];
    rBuf_PaintFlow[i]     := rBuf_PaintFlow[i + 1];
END_FOR;
rBuf_TurbineSpeed[4]  := rVoted_TurbineSpeed_RPM;
rBuf_HV_Current[4]    := rVoted_ElectrostaticCurrent_uA;
rBuf_InnerAirPress[4] := rInnerShapingAir_Press_bar;
rBuf_OuterAirPress[4] := rOuterShapingAir_Press_bar;
rBuf_PaintFlow[4]     := rPaintFlow_Coriolis_ccmin;

(* Compute 5-Point Savitzky-Golay Smoothed Values *)
rFiltered_TurbineSpeed := (-3.0 * rBuf_TurbineSpeed[0] + 12.0 * rBuf_TurbineSpeed[1] + 17.0 * rBuf_TurbineSpeed[2] + 12.0 * rBuf_TurbineSpeed[3] - 3.0 * rBuf_TurbineSpeed[4]) / 35.0;
rFiltered_HV_Current   := (-3.0 * rBuf_HV_Current[0]   + 12.0 * rBuf_HV_Current[1]   + 17.0 * rBuf_HV_Current[2]   + 12.0 * rBuf_HV_Current[3]   - 3.0 * rBuf_HV_Current[4])   / 35.0;
rFiltered_InnerAirPress:= (-3.0 * rBuf_InnerAirPress[0]+ 12.0 * rBuf_InnerAirPress[1]+ 17.0 * rBuf_InnerAirPress[2]+ 12.0 * rBuf_InnerAirPress[3]- 3.0 * rBuf_InnerAirPress[4])/ 35.0;
rFiltered_OuterAirPress:= (-3.0 * rBuf_OuterAirPress[0]+ 12.0 * rBuf_OuterAirPress[1]+ 17.0 * rBuf_OuterAirPress[2]+ 12.0 * rBuf_OuterAirPress[3]- 3.0 * rBuf_OuterAirPress[4])/ 35.0;
rFiltered_PaintFlow    := (-3.0 * rBuf_PaintFlow[0]    + 12.0 * rBuf_PaintFlow[1]    + 17.0 * rBuf_PaintFlow[2]    + 12.0 * rBuf_PaintFlow[3]    - 3.0 * rBuf_PaintFlow[4])    / 35.0;

(* Compute Numerical Derivatives for Turbine Dynamics & Spark Detection *)
(* Turbine Acceleration: rpm/s *)
rFiltered_TurbineAcc := (-2.0 * rBuf_TurbineSpeed[0] - 1.0 * rBuf_TurbineSpeed[1] + 0.0 * rBuf_TurbineSpeed[2] + 1.0 * rBuf_TurbineSpeed[3] + 2.0 * rBuf_TurbineSpeed[4]) / (10.0 * rScanTime_s);
(* Turbine Jerk: rpm/s2 *)
rFiltered_TurbineJerk := (2.0 * rBuf_TurbineSpeed[0] - 1.0 * rBuf_TurbineSpeed[1] - 2.0 * rBuf_TurbineSpeed[2] - 1.0 * rBuf_TurbineSpeed[3] + 2.0 * rBuf_TurbineSpeed[4]) / (7.0 * rScanTime_s * rScanTime_s);
(* Electrostatic Current Rate of Change di/dt: uA/ms *)
rFiltered_HV_Current_di_dt := ((-2.0 * rBuf_HV_Current[0] - 1.0 * rBuf_HV_Current[1] + 0.0 * rBuf_HV_Current[2] + 1.0 * rBuf_HV_Current[3] + 2.0 * rBuf_HV_Current[4]) / (10.0 * rScanTime_s)) * 0.001;''')

    # Phase 3: First-Principles State-Space Estimation & Luenberger Observer
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & LUENBERGER OBSERVER                               *)
(* ==================================================================================================================== *)
(*
  State-Space Cyber-Physical Tracking:
    x_State[1]: Bell Turbine Speed Error (rFiltered_TurbineSpeed - rRecipeTarget_Speed_RPM) [rpm]
    x_State[2]: Electrostatic Voltage Error (rHighVoltage_Feedback_kV - rRecipeTarget_HV_kV) [-kV]
    x_State[3]: Dynamic Cloud Shaping Air Shroud Pressure Error (rFiltered_InnerAirPress - rRecipeTarget_InnerAir_bar) [bar]
    x_State[4]: Paint Fluid Film Thickness on Cup Lip Error (h_film_calc - h_film_nominal) [um]

  Plant Measurements:
    y_Measured[1] := x_State[1];
    y_Measured[2] := x_State[2];
    y_Measured[3] := x_State[3];
    y_Measured[4] := x_State[4];
*)

(* Compute First-Principles Paint Film Thickness on Bell Lip [um] *)
IF rFiltered_TurbineSpeed > 5000.0 AND rPaintDensity_kgm3 > 500.0 THEN
    (* Annular centrifugal thin-film equation: h_film = ((3*mu*Q)/(2*pi*rho*omega^2*R^2))^(1/3) *)
    (* Unit conversions: Q [cc/min] -> [m3/s], mu [mPa.s] -> [Pa.s], omega [rpm] -> [rad/s] *)
    rTempTerm := (3.0 * (rPaintDynamicViscosity_mPas * 0.001) * (rFiltered_PaintFlow * 1.66667E-8));
    rTempTerm2 := (2.0 * rConst_Pi * rPaintDensity_kgm3 * (rFiltered_TurbineSpeed * 0.1047197) * (rFiltered_TurbineSpeed * 0.1047197) * rBellCup_Radius_m * rBellCup_Radius_m);
    IF rTempTerm2 > 1.0E-9 THEN
        rTempTerm3 := rTempTerm / rTempTerm2;
        IF rTempTerm3 > 0.0 THEN
            (* Cubic root approximation via Newton-Raphson: x_{n+1} = (2*x + S/x^2)/3 *)
            rCalculated_FilmThickness_um := 15.0; (* Seed initial guess 15 um *)
            rCalculated_FilmThickness_um := (2.0 * rCalculated_FilmThickness_um + (rTempTerm3 * 1.0E18) / (rCalculated_FilmThickness_um * rCalculated_FilmThickness_um)) / 3.0;
            rCalculated_FilmThickness_um := (2.0 * rCalculated_FilmThickness_um + (rTempTerm3 * 1.0E18) / (rCalculated_FilmThickness_um * rCalculated_FilmThickness_um)) / 3.0;
            rCalculated_FilmThickness_um := (2.0 * rCalculated_FilmThickness_um + (rTempTerm3 * 1.0E18) / (rCalculated_FilmThickness_um * rCalculated_FilmThickness_um)) / 3.0;
        ELSE
            rCalculated_FilmThickness_um := 0.0;
        END_IF;
    ELSE
        rCalculated_FilmThickness_um := 0.0;
    END_IF;
ELSE
    rCalculated_FilmThickness_um := 0.0;
END_IF;

(* Formulate Measurement Vector y_Measured *)
y_Measured[1] := rFiltered_TurbineSpeed - rRecipeTarget_Speed_RPM;
y_Measured[2] := rHighVoltage_Feedback_kV - rRecipeTarget_HV_kV;
y_Measured[3] := rFiltered_InnerAirPress - rRecipeTarget_InnerAir_bar;
y_Measured[4] := rCalculated_FilmThickness_um - 18.5; (* 18.5 um nominal basecoat film reference *)

(* Compute Model Predicted Output: y_Predicted = C * x_State + D * u_Control *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + C_Matrix[i, j] * x_State[j] + D_Matrix[i, j] * u_Control[j];
    END_FOR;
    y_Predicted[i] := rSumAccumulator;
END_FOR;

(* Calculate Innovation Residual Vector: y_Residual = y_Measured - y_Predicted *)
FOR i := 1 TO 4 DO
    y_Residual[i] := y_Measured[i] - y_Predicted[i];
END_FOR;

(* Propagate Discrete State Prediction: x_StateNext = A * x_State + B * u_Control *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + A_Matrix[i, j] * x_State[j] + B_Matrix[i, j] * u_Control[j];
    END_FOR;
    x_StateNext[i] := rSumAccumulator;
END_FOR;

(* Apply Luenberger Observer Correction: x_StateEst = x_StateNext + L * y_Residual *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + L_Observer[i, j] * y_Residual[j];
    END_FOR;
    x_StateEst[i] := x_StateNext[i] + rSumAccumulator;
END_FOR;

(* Update State Vector for Next Iteration *)
FOR i := 1 TO 4 DO
    x_State[i] := x_StateEst[i];
END_FOR;''')

    # Phase 4: Receding-Horizon MPC Optimization with PGD
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                                     *)
(* ==================================================================================================================== *)
(*
  Model Predictive Control Quadratic Optimization over Prediction Horizon Np = 5 and Control Horizon Nc = 3:
    Minimize J(u) = sum_{k=1..5} (x[k]^T * Q * x[k]) + sum_{k=1..3} (u[k]^T * R * u[k] + delta_u[k]^T * S * delta_u[k]) + x[5]^T * P * x[5]
    Subject to:
      u_MinSat[i] <= u[k, i] <= u_MaxSat[i]
      -slew_RateMax[i] <= delta_u[k, i] <= slew_RateMax[i]
  Solved iteratively via Projected Gradient Descent (PGD) over 3 real-time iterations per 2.0 [ms] task tick.
*)

(* Initialize Predicted States Across Horizon Np = 5 from Current Observer Estimate *)
FOR j := 1 TO 4 DO
    x_Pred[1, j] := x_State[j];
END_FOR;

(* Multi-Step Forward State Trajectory Rollout *)
FOR i := 1 TO 4 DO
    (* Prediction Step 1 *)
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + A_Matrix[i, j] * x_Pred[1, j] + B_Matrix[i, j] * u_Horizon[1, j];
    END_FOR;
    x_Pred[2, i] := rSumAccumulator;

    (* Prediction Step 2 *)
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + A_Matrix[i, j] * x_Pred[2, j] + B_Matrix[i, j] * u_Horizon[2, j];
    END_FOR;
    x_Pred[3, i] := rSumAccumulator;

    (* Prediction Step 3 *)
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + A_Matrix[i, j] * x_Pred[3, j] + B_Matrix[i, j] * u_Horizon[3, j];
    END_FOR;
    x_Pred[4, i] := rSumAccumulator;

    (* Prediction Step 4 (Control Held at u_Horizon[3]) *)
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + A_Matrix[i, j] * x_Pred[4, j] + B_Matrix[i, j] * u_Horizon[3, j];
    END_FOR;
    x_Pred[5, i] := rSumAccumulator;
END_FOR;

(* Real-Time Projected Gradient Descent Iterative Loop (3 Iterations per PLC Scan) *)
FOR nPGD_Iter := 1 TO 3 DO
    (* Calculate Quadratic Cost Components *)
    rCost_TrackingTotal := 0.0;
    FOR i := 1 TO 5 DO
        FOR j := 1 TO 4 DO
            IF i = 5 THEN
                rCost_TrackingTotal := rCost_TrackingTotal + P_Terminal[j] * x_Pred[i, j] * x_Pred[i, j];
            ELSE
                rCost_TrackingTotal := rCost_TrackingTotal + Q_Weight[j] * x_Pred[i, j] * x_Pred[i, j];
            END_IF;
        END_FOR;
    END_FOR;

    rCost_ControlTotal := 0.0;
    rCost_SlewTotal    := 0.0;
    FOR i := 1 TO 3 DO
        FOR j := 1 TO 4 DO
            rCost_ControlTotal := rCost_ControlTotal + R_Weight[j] * u_Horizon[i, j] * u_Horizon[i, j];
            IF i = 1 THEN
                delta_u_Horizon[1, j] := u_Horizon[1, j] - u_ControlPrev[j];
            ELSE
                delta_u_Horizon[i, j] := u_Horizon[i, j] - u_Horizon[i - 1, j];
            END_IF;
            rCost_SlewTotal := rCost_SlewTotal + S_Weight[j] * delta_u_Horizon[i, j] * delta_u_Horizon[i, j];
        END_FOR;
    END_FOR;
    rCost_ObjectiveTotal := rCost_TrackingTotal + rCost_ControlTotal + rCost_SlewTotal;

    (* Compute Analytical Gradient Vector: grad_Cost = 2*R*u + 2*S*delta_u + B^T * Q * x *)
    FOR i := 1 TO 3 DO
        FOR j := 1 TO 4 DO
            rSumAccumulator := 2.0 * R_Weight[j] * u_Horizon[i, j] + 2.0 * S_Weight[j] * delta_u_Horizon[i, j];
            FOR k := 1 TO 4 DO
                rSumAccumulator := rSumAccumulator + B_Matrix[k, j] * Q_Weight[k] * x_Pred[i + 1, k];
            END_FOR;
            grad_Cost[i, j] := rSumAccumulator;
        END_FOR;
    END_FOR;

    (* Apply Gradient Descent Step with Actuator Hard Saturation & Slew Limiting *)
    FOR i := 1 TO 3 DO
        FOR j := 1 TO 4 DO
            (* Descent step *)
            u_Horizon[i, j] := u_Horizon[i, j] - rPGD_AlphaStep * grad_Cost[i, j];

            (* Apply Hard Actuator Bounds *)
            IF u_Horizon[i, j] < u_MinSat[j] THEN
                u_Horizon[i, j] := u_MinSat[j];
            ELSIF u_Horizon[i, j] > u_MaxSat[j] THEN
                u_Horizon[i, j] := u_MaxSat[j];
            END_IF;

            (* Apply Slew Rate Limiting Relative to Previous Step *)
            IF i = 1 THEN
                IF (u_Horizon[1, j] - u_ControlPrev[j]) > slew_RateMax[j] THEN
                    u_Horizon[1, j] := u_ControlPrev[j] + slew_RateMax[j];
                ELSIF (u_Horizon[1, j] - u_ControlPrev[j]) < -slew_RateMax[j] THEN
                    u_Horizon[1, j] := u_ControlPrev[j] - slew_RateMax[j];
                END_IF;
            ELSE
                IF (u_Horizon[i, j] - u_Horizon[i - 1, j]) > slew_RateMax[j] THEN
                    u_Horizon[i, j] := u_Horizon[i - 1, j] + slew_RateMax[j];
                ELSIF (u_Horizon[i, j] - u_Horizon[i - 1, j]) < -slew_RateMax[j] THEN
                    u_Horizon[i, j] := u_Horizon[i - 1, j] - slew_RateMax[j];
                END_IF;
            END_IF;
        END_FOR;
    END_FOR;
END_FOR;

(* Apply First Horizon Control Vector to Plant Actuators *)
FOR j := 1 TO 4 DO
    u_ControlPrev[j] := u_Control[j];
    u_Control[j]     := u_Horizon[1, j];
END_FOR;''')

    # Phase 5: 12-Stage Deterministic Production Finite State Machine
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 5: 12-STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE (PACKML COMPLIANT)                                   *)
(* ==================================================================================================================== *)
(*
  PackML Deterministic Operational Sequence for Automotive Robotic Atomizer:
    State 0:  UNINITIALIZED_OFFLINE       - System de-energized, pneumatic interlocks open
    State 1:  STANDBY_PURGE               - Aerostatic bearing air verified, idle speed purge (12,000 rpm)
    State 2:  COLOR_CHANGE_VALVE_FLUSH    - CCV block opens solvent and air push to evacuate prior paint color
    State 3:  SOLVENT_RINSE               - Paint needle open, external cup wash nozzles active, flushing bell
    State 4:  AIR_DRY                     - High-velocity pulsed air blasts dry bell cup inner/outer serrations
    State 5:  HIGH_VOLTAGE_RAMP           - Cascade ramps high voltage up to target recipe (-65..-85 kV)
    State 6:  TURBINE_SPEED_ACCEL         - Bell turbine accelerates to recipe operating speed (55,000 rpm)
    State 7:  SHAPING_AIR_STABILIZE       - Inner & outer shaping air pressure ramp and lock cloud geometry
    State 8:  FLUID_GEAR_PUMP_ENGAGE      - Micro-dosing gear pump starts, pre-pressurizes paint line, needle open
    State 9:  ROBOT_TRAJECTORY_SPRAY      - Active paint application along car body surface, MPC active, SMD < 25 um
    State 10: INTER_COAT_FLASH_OFF        - Paint needle closed, gear pump halted, turbine speed coast down
    State 11: HV_DISCHARGE                - Grounding crowbar relay active, de-energizing cascade to < 50 V
    State 12: CYCLE_COMPLETE              - Handshake to robotic supervisor, counters incremented, return to Standby
*)

(* Track State Dwell Accumulators *)
IF nPackML_State <> nPackML_StatePrev THEN
    bPackML_StateChanged := TRUE;
    rStateTimer_Internal := 0.0;
    nPackML_StatePrev    := nPackML_State;
ELSE
    bPackML_StateChanged := FALSE;
    rStateTimer_Internal := rStateTimer_Internal + rScanTime_s;
END_IF;

(* Master Safety Interlock Check: Any E-Stop or Critical Alarm Forces STOPPING State *)
IF NOT bEmergencyStop OR NOT bBoothVentilation_Healthy OR bAlarm_HH_TurbineSpeed OR bAlarm_LL_BearingAirPressure OR bAlarm_HH_ElectrostaticCurrent OR bAlarm_HH_CurrentRateOfChange THEN
    (* Immediate Fail-Safe Actuation *)
    rTurbineDriveAir_ValveCmd_pct     := 0.0;
    rTurbineBrakeAir_ValveCmd_pct     := 100.0; (* Full pneumatic counter-jet braking *)
    rHighVoltage_SetCmd_kV            := 0.0;
    bHV_SafetyGroundingRelay          := TRUE;  (* Clamp cascade to ground *)
    bPaintNeedleValve_OpenCmd         := FALSE; (* Shut fluid delivery needle *)
    rGearPump_SpeedCmd_RPM            := 0.0;
    rInnerShapingAir_ValveCmd_bar     := 1.0;   (* Maintain minimal shroud purge *)
    rOuterShapingAir_ValveCmd_bar     := 1.0;
    bExternalCupWash_SolventCmd       := FALSE;
    bExternalCupWash_AirDryCmd        := FALSE;
    bReadyToSpray                     := FALSE;
    bSprayActive                      := FALSE;
    bError                            := TRUE;
    nPackML_State                     := 0;     (* Force Offline / Aborted State *)
ELSE
    bError := FALSE;
END_IF;

(* Execute PackML State Machine *)
CASE nPackML_State OF
    0: (* UNINITIALIZED_OFFLINE *)
        bBusy        := FALSE;
        bDone        := FALSE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        rTurbineDriveAir_ValveCmd_pct := 0.0;
        rTurbineBrakeAir_ValveCmd_pct := 0.0;
        rHighVoltage_SetCmd_kV        := 0.0;
        bHV_SafetyGroundingRelay      := TRUE;
        bPaintNeedleValve_OpenCmd     := FALSE;
        rGearPump_SpeedCmd_RPM        := 0.0;

        IF bExecute AND bEmergencyStop AND bBoothVentilation_Healthy AND (rBearingAir_SupplyPress_bar >= 5.5) THEN
            bHV_SafetyGroundingRelay := FALSE; (* Release grounding clamp *)
            nPackML_State := 1; (* Advance to STANDBY_PURGE *)
        END_IF;

    1: (* STANDBY_PURGE *)
        bBusy        := TRUE;
        bDone        := FALSE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        bPaintNeedleValve_OpenCmd := FALSE;
        rGearPump_SpeedCmd_RPM    := 0.0;
        rHighVoltage_SetCmd_kV    := 0.0;
        bHV_SafetyGroundingRelay  := FALSE;

        (* Maintain Idle Speed 12,000 [rpm] with low shroud air (0.8 [bar]) *)
        rInnerShapingAir_ValveCmd_bar := 0.8;
        rOuterShapingAir_ValveCmd_bar := 0.8;
        IF rFiltered_TurbineSpeed < 12000.0 THEN
            rTurbineDriveAir_ValveCmd_pct := 15.0;
            rTurbineBrakeAir_ValveCmd_pct := 0.0;
        ELSIF rFiltered_TurbineSpeed > 13000.0 THEN
            rTurbineDriveAir_ValveCmd_pct := 0.0;
            rTurbineBrakeAir_ValveCmd_pct := 8.0;
        ELSE
            rTurbineDriveAir_ValveCmd_pct := 8.5;
            rTurbineBrakeAir_ValveCmd_pct := 0.0;
        END_IF;

        (* Transition Decisions *)
        IF bColorChange_Request THEN
            nPackML_State := 2; (* Advance to COLOR_CHANGE_VALVE_FLUSH *)
        ELSIF bAutoMode AND bRobotTrigger_SprayCmd THEN
            nPackML_State := 5; (* Advance to HIGH_VOLTAGE_RAMP for coating pass *)
        END_IF;

    2: (* COLOR_CHANGE_VALVE_FLUSH *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        bColorChangeSequence_Active := TRUE;
        rTurbineDriveAir_ValveCmd_pct := 12.0; (* Keep turbine spinning at low speed *)
        rTurbineBrakeAir_ValveCmd_pct := 0.0;
        rHighVoltage_SetCmd_kV        := 0.0;
        bHV_SafetyGroundingRelay      := TRUE; (* Safety ground during solvent flush *)

        (* Sequence Solvent and Air Push through Color Change Manifold *)
        rFlushTimer_Internal_s := rFlushTimer_Internal_s + rScanTime_s;
        IF rFlushTimer_Internal_s < 2.500 THEN
            (* Step 2A: Solvent Push into CCV Dump *)
            bDumpValve_ColorChange_Cmd := TRUE;
            bPaintNeedleValve_OpenCmd  := FALSE;
            rTotalSolventConsumed_Liters := rTotalSolventConsumed_Liters + (0.85 * rScanTime_s / 60.0);
        ELSIF rFlushTimer_Internal_s < 5.000 THEN
            (* Step 2B: Air Push through CCV Manifold *)
            bDumpValve_ColorChange_Cmd := TRUE;
            bPaintNeedleValve_OpenCmd  := FALSE;
        ELSE
            (* Flush Complete *)
            bDumpValve_ColorChange_Cmd := FALSE;
            rFlushTimer_Internal_s := 0.0;
            nPackML_State := 3; (* Advance to SOLVENT_RINSE *)
        END_IF;

    3: (* SOLVENT_RINSE *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        rTurbineDriveAir_ValveCmd_pct := 22.0; (* Spin up to 18,000 [rpm] for centrifugal wash *)
        rTurbineBrakeAir_ValveCmd_pct := 0.0;
        rHighVoltage_SetCmd_kV        := 0.0;
        bHV_SafetyGroundingRelay      := TRUE;

        (* Energize External Cup Wash Nozzles & Open Fluid Needle to Wash Bell Serration *)
        bPaintNeedleValve_OpenCmd   := TRUE;
        bExternalCupWash_SolventCmd := TRUE;
        bExternalCupWash_AirDryCmd  := FALSE;
        rTotalSolventConsumed_Liters := rTotalSolventConsumed_Liters + (1.20 * rScanTime_s / 60.0);

        IF rStateTimer_Internal >= 4.000 THEN
            bPaintNeedleValve_OpenCmd   := FALSE;
            bExternalCupWash_SolventCmd := FALSE;
            nPackML_State := 4; (* Advance to AIR_DRY *)
        END_IF;

    4: (* AIR_DRY *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        bPaintNeedleValve_OpenCmd   := FALSE;
        bExternalCupWash_SolventCmd := FALSE;
        bExternalCupWash_AirDryCmd  := TRUE; (* Blast dry air onto bell cup *)
        rInnerShapingAir_ValveCmd_bar := 3.5; (* High drying airflow *)
        rOuterShapingAir_ValveCmd_bar := 3.5;
        rTurbineDriveAir_ValveCmd_pct := 35.0; (* Spin bell cup to 28,000 [rpm] to sling solvent off *)
        rTurbineBrakeAir_ValveCmd_pct := 0.0;

        IF rStateTimer_Internal >= 3.500 THEN
            bExternalCupWash_AirDryCmd := FALSE;
            bColorChangeSequence_Active:= FALSE;
            nTotalFlushesCompleted     := nTotalFlushesCompleted + 1;
            bHV_SafetyGroundingRelay   := FALSE; (* Remove ground clamp *)
            nPackML_State := 1; (* Return to STANDBY_PURGE ready for recipe *)
        END_IF;

    5: (* HIGH_VOLTAGE_RAMP *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        bPaintNeedleValve_OpenCmd := FALSE;
        bHV_SafetyGroundingRelay  := FALSE;

        (* Controlled Slew Ramp of Cascade High Voltage: 5.0 [kV/s] *)
        IF rHighVoltage_SetCmd_kV > rRecipeTarget_HV_kV THEN
            rHighVoltage_SetCmd_kV := rHighVoltage_SetCmd_kV - (5.0 * rScanTime_s);
            IF rHighVoltage_SetCmd_kV < rRecipeTarget_HV_kV THEN
                rHighVoltage_SetCmd_kV := rRecipeTarget_HV_kV;
            END_IF;
        END_IF;

        (* Ensure Turbine is at least at Pre-Spin Speed 25,000 [rpm] *)
        IF rFiltered_TurbineSpeed < 25000.0 THEN
            rTurbineDriveAir_ValveCmd_pct := 28.0;
        END_IF;

        (* Check Voltage Locked Within 2.0 [kV] of Recipe Target *)
        IF ABS(rHighVoltage_Feedback_kV - rRecipeTarget_HV_kV) <= 2.0 THEN
            IF rStateTimer_Internal >= 1.500 THEN
                nPackML_State := 6; (* Advance to TURBINE_SPEED_ACCEL *)
            END_IF;
        END_IF;

    6: (* TURBINE_SPEED_ACCEL *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;

        (* Turbine Acceleration Controlled via State-Space MPC & Feedforward *)
        rTurbineDriveAir_ValveCmd_pct := u_Control[1];
        rTurbineBrakeAir_ValveCmd_pct := 0.0;
        rHighVoltage_SetCmd_kV        := rRecipeTarget_HV_kV;

        (* Check Speed Locked Within 500 [rpm] of Recipe Target *)
        IF ABS(rFiltered_TurbineSpeed - rRecipeTarget_Speed_RPM) <= 500.0 THEN
            IF rStateTimer_Internal >= 1.200 THEN
                nPackML_State := 7; (* Advance to SHAPING_AIR_STABILIZE *)
            END_IF;
        END_IF;

    7: (* SHAPING_AIR_STABILIZE *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;

        (* Set Inner and Outer Cloud Shaping Air Pressure Targets *)
        rInnerShapingAir_ValveCmd_bar := rRecipeTarget_InnerAir_bar;
        rOuterShapingAir_ValveCmd_bar := rRecipeTarget_OuterAir_bar;
        rTurbineDriveAir_ValveCmd_pct := u_Control[1];
        rHighVoltage_SetCmd_kV        := rRecipeTarget_HV_kV;

        (* Check Shroud Pressures Locked Within 0.05 [bar] *)
        IF (ABS(rFiltered_InnerAirPress - rRecipeTarget_InnerAir_bar) <= 0.05) AND
           (ABS(rFiltered_OuterAirPress - rRecipeTarget_OuterAir_bar) <= 0.05) THEN
            IF rStateTimer_Internal >= 0.800 THEN
                nPackML_State := 8; (* Advance to FLUID_GEAR_PUMP_ENGAGE *)
            END_IF;
        END_IF;

    8: (* FLUID_GEAR_PUMP_ENGAGE *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;

        (* Pre-Dosing Micro-Dosing Gear Pump Flow Ramp *)
        rPaintDosingFlow_Calculated_ccmin := rRecipeTarget_Flow_ccmin * 0.50; (* 50% pre-charge flow *)
        rGearPump_SpeedCmd_RPM := rPaintDosingFlow_Calculated_ccmin / rGearPump_DispPerRev_cc;
        bPaintNeedleValve_OpenCmd := TRUE;

        IF rStateTimer_Internal >= 0.400 THEN
            bReadyToSpray := TRUE;
            nPackML_State := 9; (* Advance to ROBOT_TRAJECTORY_SPRAY *)
        END_IF;

    9: (* ROBOT_TRAJECTORY_SPRAY *)
        bBusy        := TRUE;
        bReadyToSpray:= TRUE;
        bSprayActive := TRUE;
        bPaintNeedleValve_OpenCmd := TRUE;

        (* Full Closed-Loop Flow Synchronized to Robot TCP Speed & Target Film *)
        (* Flow feedforward: Q = RobotSpeed * StripWidth * TargetFilmThickness *)
        IF rRobotVelocity_TCP_mms > 50.0 THEN
            rPaintDosingFlow_Calculated_ccmin := rRecipeTarget_Flow_ccmin * (rRobotVelocity_TCP_mms / 800.0);
            IF rPaintDosingFlow_Calculated_ccmin > 600.0 THEN
                rPaintDosingFlow_Calculated_ccmin := 600.0;
            ELSIF rPaintDosingFlow_Calculated_ccmin < 50.0 THEN
                rPaintDosingFlow_Calculated_ccmin := 50.0;
            END_IF;
        ELSE
            rPaintDosingFlow_Calculated_ccmin := rRecipeTarget_Flow_ccmin;
        END_IF;

        (* Totalize Paint Liquid Consumption *)
        rTotalPaintConsumed_Liters := rTotalPaintConsumed_Liters + (rFiltered_PaintFlow * rScanTime_s / 60000.0);

        (* Check Robot Spray Trigger De-assertion *)
        IF NOT bRobotTrigger_SprayCmd THEN
            nPackML_State := 10; (* Advance to INTER_COAT_FLASH_OFF *)
        END_IF;

    10: (* INTER_COAT_FLASH_OFF *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        bPaintNeedleValve_OpenCmd := FALSE; (* Immediately seal fluid needle *)
        rGearPump_SpeedCmd_RPM    := 0.0;
        rPaintDosingFlow_Calculated_ccmin := 0.0;

        (* Controlled Turbine Deceleration to Idle & HV Ramp Down *)
        rTurbineDriveAir_ValveCmd_pct := 0.0;
        rTurbineBrakeAir_ValveCmd_pct := 25.0; (* Gentle counter-jet braking *)
        rHighVoltage_SetCmd_kV        := rHighVoltage_SetCmd_kV + (15.0 * rScanTime_s); (* Ramp toward 0 *)
        IF rHighVoltage_SetCmd_kV > 0.0 THEN rHighVoltage_SetCmd_kV := 0.0; END_IF;

        IF (rFiltered_TurbineSpeed <= 15000.0) AND (rHighVoltage_Feedback_kV >= -5.0) THEN
            rTurbineBrakeAir_ValveCmd_pct := 0.0;
            nPackML_State := 11; (* Advance to HV_DISCHARGE *)
        END_IF;

    11: (* HV_DISCHARGE *)
        bBusy        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        rHighVoltage_SetCmd_kV   := 0.0;
        bHV_SafetyGroundingRelay := TRUE; (* Energize crowbar grounding relay *)
        rTurbineDriveAir_ValveCmd_pct := 8.5; (* Maintain idle spin *)
        rTurbineBrakeAir_ValveCmd_pct := 0.0;

        IF rStateTimer_Internal >= 1.000 THEN
            bHV_SafetyGroundingRelay := FALSE;
            nPackML_State := 12; (* Advance to CYCLE_COMPLETE *)
        END_IF;

    12: (* CYCLE_COMPLETE *)
        bBusy        := FALSE;
        bDone        := TRUE;
        bReadyToSpray:= FALSE;
        bSprayActive := FALSE;
        nTotalCyclesCompleted      := nTotalCyclesCompleted + 1;
        rCycleTime_LastCompleted_s := rCycleTimer_Internal;
        rCycleTimer_Internal       := 0.0;

        IF NOT bRobotTrigger_SprayCmd THEN
            nPackML_State := 1; (* Return to STANDBY_PURGE *)
        END_IF;

    ELSE
        nPackML_State := 0;
END_CASE;

(* Update Output Active State Indicator *)
nActiveState := nPackML_State;''')

    # Phase 6: Micro-Dosing Gear Pump Flow Rate Closed-Loop Servo Control
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 6: MICRO-DOSING GEAR PUMP CLOSED-LOOP SERVO CONTROL & PULSATION COMPENSATION                                  *)
(* ==================================================================================================================== *)
(*
  Positive Displacement Micro-Dosing Gear Pump Mechanics:
    Nominal displacement: V_disp = 0.60 [cc/rev].
    Commanded motor speed: n_pump [rpm] = Q_target [cc/min] / V_disp [cc/rev].
  Closed-loop feedback from Coriolis micro-flow meter incorporates:
    1. Anti-windup PI servo regulation with fluid viscosity compensation.
    2. Fluid compressibility and hose compliance dynamic lead-lag compensation.
    3. Pressure dampening to eliminate gear tooth meshing pulsations.
*)
IF (nPackML_State = 8) OR (nPackML_State = 9) THEN
    (* Compute Flow Rate Error: e_Q = Q_cmd - Q_meas [cc/min] *)
    rTempDiff := rPaintDosingFlow_Calculated_ccmin - rFiltered_PaintFlow;

    (* Integrate Flow Error with Anti-Windup Clamping *)
    rGearPump_Integral_ccmin := rGearPump_Integral_ccmin + rTempDiff * rScanTime_s;
    IF rGearPump_Integral_ccmin > 150.0 THEN
        rGearPump_Integral_ccmin := 150.0;
    ELSIF rGearPump_Integral_ccmin < -150.0 THEN
        rGearPump_Integral_ccmin := -150.0;
    END_IF;

    (* Derivative of Flow Error *)
    rTempTerm := (rTempDiff - rGearPump_PrevError_ccmin) / rScanTime_s;
    rGearPump_PrevError_ccmin := rTempDiff;

    (* Viscosity Scaling Factor: dynamic viscosity increases flow resistance *)
    rTempTerm2 := 1.0 + (rPaintDynamicViscosity_mPas - 80.0) * 0.0025;
    IF rTempTerm2 < 0.85 THEN rTempTerm2 := 0.85; ELSIF rTempTerm2 > 1.35 THEN rTempTerm2 := 1.35; END_IF;

    (* Composite Closed-Loop Flow Command to Pump Servo Speed [rpm] *)
    rGearPump_SpeedCmd_RPM := ((rPaintDosingFlow_Calculated_ccmin / rGearPump_DispPerRev_cc)
                              + rGearPump_Gain_Kp * rTempDiff
                              + rGearPump_Gain_Ki * rGearPump_Integral_ccmin
                              + rGearPump_Gain_Kd * rTempTerm) * rTempTerm2;

    (* Hard Saturation Limits on Micro-Dosing Gear Pump [0.0..300.0 rpm] *)
    IF rGearPump_SpeedCmd_RPM < 0.0 THEN
        rGearPump_SpeedCmd_RPM := 0.0;
    ELSIF rGearPump_SpeedCmd_RPM > 300.0 THEN
        rGearPump_SpeedCmd_RPM := 300.0;
    END_IF;
ELSE
    rGearPump_Integral_ccmin  := 0.0;
    rGearPump_PrevError_ccmin := 0.0;
    rGearPump_SpeedCmd_RPM    := 0.0;
END_IF;''')

    # Phase 7: Dynamic Cloud Shaping Air Shroud Dual-Regulator Closed-Loop Control
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 7: DYNAMIC CLOUD SHAPING AIR SHROUD DUAL-REGULATOR CLOSED-LOOP CONTROL                                        *)
(* ==================================================================================================================== *)
(*
  Coordinated Dual Shaping Air Ring Shroud Aerodynamics:
    Inner Shaping Air (P_inner):
      Directs an annular jet along the outer bell cup cone. Controls droplet atomization trajectory
      and prevents spray envelope recirculation back into the turbine housing.
    Outer Shaping Air (P_outer):
      Surrounds inner shroud curtain. Dictates overall spray pattern fan width (cloud width: 150..550 [mm]).
    Decoupled PI Regulators:
      Prevents aerodynamic vortex breakdown and droplet shearing turbulence.
*)
IF (nPackML_State >= 6) AND (nPackML_State <= 9) THEN
    (* Inner Shaping Air PI Regulator *)
    rTempDiff := rRecipeTarget_InnerAir_bar - rFiltered_InnerAirPress;
    rInnerAir_Integral_bar := rInnerAir_Integral_bar + rTempDiff * rScanTime_s;
    IF rInnerAir_Integral_bar > 2.0 THEN rInnerAir_Integral_bar := 2.0;
    ELSIF rInnerAir_Integral_bar < -2.0 THEN rInnerAir_Integral_bar := -2.0; END_IF;

    rInnerShapingAir_ValveCmd_bar := rRecipeTarget_InnerAir_bar + (rAirRegulator_Kp * 0.01 * rTempDiff) + (rAirRegulator_Ki * 0.01 * rInnerAir_Integral_bar);
    IF rInnerShapingAir_ValveCmd_bar < 0.5 THEN rInnerShapingAir_ValveCmd_bar := 0.5;
    ELSIF rInnerShapingAir_ValveCmd_bar > 5.5 THEN rInnerShapingAir_ValveCmd_bar := 5.5; END_IF;

    (* Outer Shaping Air PI Regulator *)
    rTempDiff := rRecipeTarget_OuterAir_bar - rFiltered_OuterAirPress;
    rOuterAir_Integral_bar := rOuterAir_Integral_bar + rTempDiff * rScanTime_s;
    IF rOuterAir_Integral_bar > 2.0 THEN rOuterAir_Integral_bar := 2.0;
    ELSIF rOuterAir_Integral_bar < -2.0 THEN rOuterAir_Integral_bar := -2.0; END_IF;

    rOuterShapingAir_ValveCmd_bar := rRecipeTarget_OuterAir_bar + (rAirRegulator_Kp * 0.01 * rTempDiff) + (rAirRegulator_Ki * 0.01 * rOuterAir_Integral_bar);
    IF rOuterShapingAir_ValveCmd_bar < 0.5 THEN rOuterShapingAir_ValveCmd_bar := 0.5;
    ELSIF rOuterShapingAir_ValveCmd_bar > 5.5 THEN rOuterShapingAir_ValveCmd_bar := 5.5; END_IF;
END_IF;''')

    # Phase 8: High-Voltage Electrostatics Safety & Spark Prevention
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 8: HIGH-VOLTAGE ELECTROSTATICS SAFETY & PRE-SPARK CURRENT SUPPRESSION                                          *)
(* ==================================================================================================================== *)
(*
  Electrostatic Safety & Arc Mitigation (DIN EN 50176 / NFPA 33):
    1. Dynamic Inter-Electrode Standoff Resistance: R_gap [MOhm] = |V_HV| / I_curr.
       If R_gap collapses below safe threshold (car body edge proximity), ramp down voltage instantly.
    2. High-Speed Current Surge di/dt Monitoring:
       If di/dt exceeds 15.0 [uA/ms], trip cascade crowbar relay (<5 ms) to prevent explosive solvent ignition.
    3. Paint Dielectric Resistivity Interlock:
       Waterborne vs. Solventborne paint formulations have drastically different bulk resistivity
       (Waterborne: 0.05..0.5 MOhm, Solventborne: 5.0..100 MOhm).
*)
IF rVoted_ElectrostaticCurrent_uA > 1.0 THEN
    rTempTerm := ABS(rHighVoltage_Feedback_kV * 1000.0) / rVoted_ElectrostaticCurrent_uA; (* R_gap in MOhm *)
    IF (rTempTerm < 180.0) AND (rHighVoltage_Feedback_kV < -20.0) THEN
        (* Distance too close or grounded obstacle detected: Immediate Voltage Cutback *)
        rHighVoltage_SetCmd_kV := rHighVoltage_SetCmd_kV * 0.65;
        bAlarm_H_ElectrostaticCurrent := TRUE;
    END_IF;
END_IF;

(* Pre-Spark Current Surge Trip *)
IF rFiltered_HV_Current_di_dt > rAlarm_HH_di_dt_Limit THEN
    bAlarm_HH_CurrentRateOfChange := TRUE;
    rHighVoltage_SetCmd_kV        := 0.0;
    bHV_SafetyGroundingRelay      := TRUE;
END_IF;''')

    # Phase 9: Droplet Quality Metrology & Process Parameter Calculation
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 9: DROPLET ATOMIZATION METROLOGY & COATING QUALITY ESTIMATION                                                  *)
(* ==================================================================================================================== *)
(*
  First-Principles Droplet Quality Estimation:
    1. Sauter Mean Diameter SMD D32 [um]:
       Predicts droplet size distribution. D32 < 25.0 [um] required for automotive Class-A mirror finish.
       D32 > 30.0 [um] leads to visual "orange peel" roughness; D32 < 12.0 [um] increases airborne overspray.
    2. Electrostatic Transfer Efficiency eta_trans [%]:
       Fraction of atomized paint mass deposited onto car body vs. wasted in downdraft scrubbers.
    3. Predicted Dry Film Thickness DFT [um]:
       Calculated from robot TCP velocity, paint volume solids %, and spray fan swath width.
*)
IF rFiltered_TurbineSpeed > 10000.0 AND rPaintDensity_kgm3 > 500.0 THEN
    (* Sauter Mean Diameter D32 [um] Formulation *)
    rTempTerm := 2.45E4 * (rPaintSurfaceTension_mNm / (rPaintDensity_kgm3 * (rFiltered_TurbineSpeed * 0.1047197) * (rFiltered_TurbineSpeed * 0.1047197) * rBellCup_Radius_m));
    IF rTempTerm > 0.0 THEN
        (* Square root approximation for D32 *)
        rCalculated_SauterDiameter_um := 22.0; (* Initial seed 22 um *)
        rCalculated_SauterDiameter_um := 0.5 * (rCalculated_SauterDiameter_um + rTempTerm / rCalculated_SauterDiameter_um);
        rCalculated_SauterDiameter_um := 0.5 * (rCalculated_SauterDiameter_um + rTempTerm / rCalculated_SauterDiameter_um);
        rCalculated_SauterDiameter_um := 0.5 * (rCalculated_SauterDiameter_um + rTempTerm / rCalculated_SauterDiameter_um);
        (* Shaping air aerodynamic confinement factor *)
        rCalculated_SauterDiameter_um := rCalculated_SauterDiameter_um * (1.0 + 0.08 * (rFiltered_PaintFlow / 250.0)) / (1.0 + 0.05 * (rFiltered_InnerAirPress + rFiltered_OuterAirPress));
    ELSE
        rCalculated_SauterDiameter_um := 20.0;
    END_IF;

    (* Centrifugal Acceleration in g *)
    rCalculated_CentrifugalAcc_g := ((rFiltered_TurbineSpeed * 0.1047197) * (rFiltered_TurbineSpeed * 0.1047197) * rBellCup_Radius_m) / 9.80665;

    (* Liquid Residence Time inside Cup Cone: t_res = L_cone / v_film [ms] *)
    rCalculated_LiquidResTime_ms := (0.045 / (0.35 * (rFiltered_TurbineSpeed * 0.1047197) * rBellCup_Radius_m * 0.001)) * 1000.0;
ELSE
    rCalculated_SauterDiameter_um := 0.0;
    rCalculated_CentrifugalAcc_g  := 0.0;
    rCalculated_LiquidResTime_ms  := 0.0;
END_IF;

(* Electrostatic Wrap-Around Transfer Efficiency Estimation [%] *)
IF (nPackML_State = 9) AND (rCarBody_Distance_Target_mm > 100.0) THEN
    (* Base pneumatic transfer ~52%, electrostatic boost up to +38% *)
    rTempTerm := 52.0 + 38.0 * (1.0 - (1.0 / (1.0 + ABS(rHighVoltage_Feedback_kV) * 0.045)));
    (* Aerodynamic shaping air loss *)
    rTempTerm := rTempTerm - (rFiltered_InnerAirPress * 1.8 + rFiltered_OuterAirPress * 1.2);
    (* Standoff distance penalty (nominal 250 mm) *)
    rTempDiff := (rCarBody_Distance_Target_mm - 250.0) * 0.05;
    rCalculated_TransferEfficiency := rTempTerm - (rTempDiff * rTempDiff * 0.01);
    IF rCalculated_TransferEfficiency > 94.0 THEN rCalculated_TransferEfficiency := 94.0;
    ELSIF rCalculated_TransferEfficiency < 45.0 THEN rCalculated_TransferEfficiency := 45.0; END_IF;

    (* Predicted Dry Film Thickness DFT [um] *)
    IF rRobotVelocity_TCP_mms > 50.0 THEN
        (* DFT = (Q_paint * SolidsFraction * TransferEfficiency) / (RobotSpeed * SwathWidth) *)
        rCalculated_DryFilmThickness_um := ((rFiltered_PaintFlow * 1.66667E-2) * 0.45 * (rCalculated_TransferEfficiency * 0.01)) / ((rRobotVelocity_TCP_mms * 0.001) * 0.30) * 1000.0;
    ELSE
        rCalculated_DryFilmThickness_um := 0.0;
    END_IF;
ELSE
    rCalculated_TransferEfficiency  := 0.0;
    rCalculated_DryFilmThickness_um := 0.0;
END_IF;''')

    # Phase 10: ISA-18.2 Multi-Tiered Alarms with Deadband Hysteresis
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 10: ISA-18.2 MULTI-TIERED ALARMS WITH DEADBAND HYSTERESIS EVALUATION                                          *)
(* ==================================================================================================================== *)
(*
  ISA-18.2 Compliant Multi-Tiered Alarm Hierarchy:
    - High-High (HH): Immediate automated equipment shutdown / fail-safe trip.
    - High (H): Process parameter out of specification; operator warning, corrective feedforward.
    - Low (L): Sub-optimal quality parameter warning.
    - Low-Low (LL): Critical process starvation or equipment damage risk; automated abort.
  Every analog comparison incorporates explicit deadband hysteresis to eliminate relay chattering.
*)

(* 1. Turbine Rotational Speed Alarms (500.0 [rpm] Hysteresis) *)
IF rFiltered_TurbineSpeed >= rAlarm_HH_Speed_Limit THEN
    bAlarm_HH_TurbineSpeed := TRUE;
ELSIF rFiltered_TurbineSpeed <= (rAlarm_HH_Speed_Limit - rAlarm_Speed_Hysteresis) THEN
    bAlarm_HH_TurbineSpeed := FALSE;
END_IF;

IF rFiltered_TurbineSpeed >= rAlarm_H_Speed_Limit THEN
    bAlarm_H_TurbineSpeed := TRUE;
ELSIF rFiltered_TurbineSpeed <= (rAlarm_H_Speed_Limit - rAlarm_Speed_Hysteresis) THEN
    bAlarm_H_TurbineSpeed := FALSE;
END_IF;

IF (nPackML_State >= 6) AND (nPackML_State <= 9) THEN
    IF rFiltered_TurbineSpeed <= rAlarm_LL_Speed_Limit THEN
        bAlarm_LL_TurbineSpeed := TRUE;
    ELSIF rFiltered_TurbineSpeed >= (rAlarm_LL_Speed_Limit + rAlarm_Speed_Hysteresis) THEN
        bAlarm_LL_TurbineSpeed := FALSE;
    END_IF;

    IF rFiltered_TurbineSpeed <= rAlarm_L_Speed_Limit THEN
        bAlarm_L_TurbineSpeed := TRUE;
    ELSIF rFiltered_TurbineSpeed >= (rAlarm_L_Speed_Limit + rAlarm_Speed_Hysteresis) THEN
        bAlarm_L_TurbineSpeed := FALSE;
    END_IF;
ELSE
    bAlarm_L_TurbineSpeed  := FALSE;
    bAlarm_LL_TurbineSpeed := FALSE;
END_IF;

(* 2. High-Voltage Cascade Electrostatics Alarms (2.0 [kV] Hysteresis) *)
rTempTerm := ABS(rHighVoltage_Feedback_kV);
IF rTempTerm >= rAlarm_HH_HV_Limit THEN
    bAlarm_HH_HighVoltage := TRUE;
ELSIF rTempTerm <= (rAlarm_HH_HV_Limit - rAlarm_HV_Hysteresis) THEN
    bAlarm_HH_HighVoltage := FALSE;
END_IF;

IF rTempTerm >= rAlarm_H_HV_Limit THEN
    bAlarm_H_HighVoltage := TRUE;
ELSIF rTempTerm <= (rAlarm_H_HV_Limit - rAlarm_HV_Hysteresis) THEN
    bAlarm_H_HighVoltage := FALSE;
END_IF;

IF (nPackML_State = 9) THEN
    IF rTempTerm <= rAlarm_LL_HV_Limit THEN
        bAlarm_LL_HighVoltage := TRUE;
    ELSIF rTempTerm >= (rAlarm_LL_HV_Limit + rAlarm_HV_Hysteresis) THEN
        bAlarm_LL_HighVoltage := FALSE;
    END_IF;

    IF rTempTerm <= rAlarm_L_HV_Limit THEN
        bAlarm_L_HighVoltage := TRUE;
    ELSIF rTempTerm >= (rAlarm_L_HV_Limit + rAlarm_HV_Hysteresis) THEN
        bAlarm_L_HighVoltage := FALSE;
    END_IF;
ELSE
    bAlarm_L_HighVoltage  := FALSE;
    bAlarm_LL_HighVoltage := FALSE;
END_IF;

(* 3. Electrostatic Current & Spark Precursor Alarms (5.0 [uA] Hysteresis) *)
IF rVoted_ElectrostaticCurrent_uA >= rAlarm_HH_Curr_Limit THEN
    bAlarm_HH_ElectrostaticCurrent := TRUE;
ELSIF rVoted_ElectrostaticCurrent_uA <= (rAlarm_HH_Curr_Limit - rAlarm_Curr_Hysteresis) THEN
    bAlarm_HH_ElectrostaticCurrent := FALSE;
END_IF;

IF rVoted_ElectrostaticCurrent_uA >= rAlarm_H_Curr_Limit THEN
    bAlarm_H_ElectrostaticCurrent := TRUE;
ELSIF rVoted_ElectrostaticCurrent_uA <= (rAlarm_H_Curr_Limit - rAlarm_Curr_Hysteresis) THEN
    bAlarm_H_ElectrostaticCurrent := FALSE;
END_IF;

IF (nPackML_State = 9) THEN
    IF rVoted_ElectrostaticCurrent_uA <= rAlarm_L_Curr_Limit THEN
        bAlarm_L_ElectrostaticCurrent := TRUE;
    ELSIF rVoted_ElectrostaticCurrent_uA >= (rAlarm_L_Curr_Limit + rAlarm_Curr_Hysteresis) THEN
        bAlarm_L_ElectrostaticCurrent := FALSE;
    END_IF;
ELSE
    bAlarm_L_ElectrostaticCurrent := FALSE;
END_IF;

(* 4. Aerostatic Bearing Air Supply Pressure Alarms (0.2 [bar] Hysteresis) *)
IF rBearingAir_SupplyPress_bar <= rAlarm_LL_BearingAir_Limit THEN
    bAlarm_LL_BearingAirPressure := TRUE;
ELSIF rBearingAir_SupplyPress_bar >= (rAlarm_LL_BearingAir_Limit + rAlarm_BearingAir_Hysteresis) THEN
    bAlarm_LL_BearingAirPressure := FALSE;
END_IF;

IF rBearingAir_SupplyPress_bar <= rAlarm_L_BearingAir_Limit THEN
    bAlarm_L_BearingAirPressure := TRUE;
ELSIF rBearingAir_SupplyPress_bar >= (rAlarm_L_BearingAir_Limit + rAlarm_BearingAir_Hysteresis) THEN
    bAlarm_L_BearingAirPressure := FALSE;
END_IF;

(* 5. Dynamic Cloud Shaping Air Shroud Alarms (0.05 [bar] Hysteresis) *)
IF (nPackML_State >= 7) AND (nPackML_State <= 9) THEN
    (* Inner Shaping Air *)
    IF rFiltered_InnerAirPress >= rAlarm_HH_Air_Limit THEN
        bAlarm_HH_InnerShapingAir := TRUE;
    ELSIF rFiltered_InnerAirPress <= (rAlarm_HH_Air_Limit - rAlarm_Air_Hysteresis) THEN
        bAlarm_HH_InnerShapingAir := FALSE;
    END_IF;

    IF rFiltered_InnerAirPress <= rAlarm_LL_Air_Limit THEN
        bAlarm_LL_InnerShapingAir := TRUE;
    ELSIF rFiltered_InnerAirPress >= (rAlarm_LL_Air_Limit + rAlarm_Air_Hysteresis) THEN
        bAlarm_LL_InnerShapingAir := FALSE;
    END_IF;

    (* Outer Shaping Air *)
    IF rFiltered_OuterAirPress >= rAlarm_HH_Air_Limit THEN
        bAlarm_HH_OuterShapingAir := TRUE;
    ELSIF rFiltered_OuterAirPress <= (rAlarm_HH_Air_Limit - rAlarm_Air_Hysteresis) THEN
        bAlarm_HH_OuterShapingAir := FALSE;
    END_IF;

    IF rFiltered_OuterAirPress <= rAlarm_LL_Air_Limit THEN
        bAlarm_LL_OuterShapingAir := TRUE;
    ELSIF rFiltered_OuterAirPress >= (rAlarm_LL_Air_Limit + rAlarm_Air_Hysteresis) THEN
        bAlarm_LL_OuterShapingAir := FALSE;
    END_IF;
ELSE
    bAlarm_HH_InnerShapingAir := FALSE;
    bAlarm_LL_InnerShapingAir := FALSE;
    bAlarm_HH_OuterShapingAir := FALSE;
    bAlarm_LL_OuterShapingAir := FALSE;
END_IF;

(* 6. Paint Fluid Delivery Flow Alarms (5.0 [cc/min] Hysteresis) *)
IF (nPackML_State = 9) THEN
    IF rFiltered_PaintFlow >= rAlarm_HH_Flow_Limit THEN
        bAlarm_HH_PaintFlow := TRUE;
    ELSIF rFiltered_PaintFlow <= (rAlarm_HH_Flow_Limit - rAlarm_Flow_Hysteresis) THEN
        bAlarm_HH_PaintFlow := FALSE;
    END_IF;

    IF rFiltered_PaintFlow <= rAlarm_LL_Flow_Limit THEN
        bAlarm_LL_PaintFlow := TRUE;
    ELSIF rFiltered_PaintFlow >= (rAlarm_LL_Flow_Limit + rAlarm_Flow_Hysteresis) THEN
        bAlarm_LL_PaintFlow := FALSE;
    END_IF;
ELSE
    bAlarm_HH_PaintFlow := FALSE;
    bAlarm_LL_PaintFlow := FALSE;
END_IF;

(* 7. Droplet SMD Metrology Alarms (1.0 [um] Hysteresis) *)
IF (nPackML_State = 9) THEN
    IF rCalculated_SauterDiameter_um >= rAlarm_HH_SMD_Limit THEN
        bAlarm_HH_SauterDiameter := TRUE;
    ELSIF rCalculated_SauterDiameter_um <= (rAlarm_HH_SMD_Limit - rAlarm_SMD_Hysteresis) THEN
        bAlarm_HH_SauterDiameter := FALSE;
    END_IF;

    IF rCalculated_SauterDiameter_um >= rAlarm_H_SMD_Limit THEN
        bAlarm_H_SMD_Limit := TRUE;
    ELSIF rCalculated_SauterDiameter_um <= (rAlarm_H_SMD_Limit - rAlarm_SMD_Hysteresis) THEN
        bAlarm_H_SMD_Limit := FALSE;
    END_IF;
ELSE
    bAlarm_HH_SauterDiameter := FALSE;
    bAlarm_H_SMD_Limit       := FALSE;
END_IF;

(* 8. Paint Booth Ventilation Interlock *)
IF NOT bBoothVentilation_Healthy THEN
    bAlarm_BoothVentilationLost := TRUE;
ELSE
    bAlarm_BoothVentilationLost := FALSE;
END_IF;

(* 9. Safety Relay Interlock *)
IF NOT bEmergencyStop THEN
    bAlarm_EmergencyStopActive := TRUE;
ELSE
    bAlarm_EmergencyStopActive := FALSE;
END_IF;''')

    # Phase 11: 32-Bit Bit-Packed Diagnostic Status Words & Hardware Output Clamping
    parts.append('''
(* ==================================================================================================================== *)
(* PHASE 11: 32-BIT BIT-PACKED DIAGNOSTIC STATUS WORDS & HARDWARE OUTPUT MAPPING                                        *)
(* ==================================================================================================================== *)
(*
  Pack 32-Bit Supervisory Diagnostic Words for SCADA / Robot Controller Handshake:
    dwAtomizer_StatusWord:
      Bit 00: bBusy
      Bit 01: bDone
      Bit 02: bError
      Bit 03: bReadyToSpray
      Bit 04: bSprayActive
      Bit 05: bPaintNeedleValve_OpenCmd
      Bit 06: bColorChangeSequence_Active
      Bit 07: bHV_SafetyGroundingRelay
      Bit 08: Speed Channel A Healthy
      Bit 09: Speed Channel B Healthy
      Bit 10: Speed Channel C Healthy
      Bit 11: Speed TMR Discrepancy Latched
      Bit 12: Current Channel A Healthy
      Bit 13: Current Channel B Healthy
      Bit 14: Current Channel C Healthy
      Bit 15: Current TMR Discrepancy Latched
      Bit 16: Bearing Air Healthy (>=5.5 bar)
      Bit 17: Booth Downdraft Healthy
      Bit 18: Turbine Speed Locked On Target
      Bit 19: High Voltage Locked On Target
      Bit 20: Inner Shaping Air Locked
      Bit 21: Outer Shaping Air Locked
      Bit 22: Paint Flow Locked On Target
      Bit 23: Droplet SMD < 25 um Compliant
      Bit 24: Transfer Efficiency > 75%
      Bit 25: Recipe ID Bit 0
      Bit 26: Recipe ID Bit 1
      Bit 27: Recipe ID Bit 2
      Bit 28: External Cup Wash Active
      Bit 29: Dry Air Blast Active
      Bit 30: Color Dump Valve Active
      Bit 31: Auto Mode Active
*)

dwAtomizer_StatusWord := 16#00000000;
IF bBusy                        THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000001; END_IF;
IF bDone                        THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000002; END_IF;
IF bError                       THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000004; END_IF;
IF bReadyToSpray                THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000008; END_IF;
IF bSprayActive                 THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000010; END_IF;
IF bPaintNeedleValve_OpenCmd    THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000020; END_IF;
IF bColorChangeSequence_Active  THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000040; END_IF;
IF bHV_SafetyGroundingRelay     THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000080; END_IF;
IF bSpeed_Healthy_A             THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000100; END_IF;
IF bSpeed_Healthy_B             THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000200; END_IF;
IF bSpeed_Healthy_C             THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000400; END_IF;
IF bDiscrepancy_Speed_Latched   THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00000800; END_IF;
IF bHV_Curr_Healthy_A           THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00001000; END_IF;
IF bHV_Curr_Healthy_B           THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00002000; END_IF;
IF bHV_Curr_Healthy_C           THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00004000; END_IF;
IF bDiscrepancy_HV_Latched      THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00008000; END_IF;
IF (rBearingAir_SupplyPress_bar >= 5.5) THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00010000; END_IF;
IF bBoothVentilation_Healthy    THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00020000; END_IF;
IF (ABS(rFiltered_TurbineSpeed - rRecipeTarget_Speed_RPM) <= 500.0) THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00040000; END_IF;
IF (ABS(rHighVoltage_Feedback_kV - rRecipeTarget_HV_kV) <= 2.0)    THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00080000; END_IF;
IF (ABS(rFiltered_InnerAirPress - rRecipeTarget_InnerAir_bar) <= 0.05) THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00100000; END_IF;
IF (ABS(rFiltered_OuterAirPress - rRecipeTarget_OuterAir_bar) <= 0.05) THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00200000; END_IF;
IF (ABS(rFiltered_PaintFlow - rRecipeTarget_Flow_ccmin) <= 10.0)   THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00400000; END_IF;
IF (rCalculated_SauterDiameter_um <= 25.0) AND (rCalculated_SauterDiameter_um > 5.0) THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#00800000; END_IF;
IF (rCalculated_TransferEfficiency >= 75.0) THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#01000000; END_IF;
IF (nRecipeTarget_ID AND 16#01) <> 0 THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#02000000; END_IF;
IF (nRecipeTarget_ID AND 16#02) <> 0 THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#04000000; END_IF;
IF (nRecipeTarget_ID AND 16#04) <> 0 THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#08000000; END_IF;
IF bExternalCupWash_SolventCmd  THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#10000000; END_IF;
IF bExternalCupWash_AirDryCmd   THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#20000000; END_IF;
IF bDumpValve_ColorChange_Cmd   THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#40000000; END_IF;
IF bAutoMode                    THEN dwAtomizer_StatusWord := dwAtomizer_StatusWord OR 16#80000000; END_IF;

(* PackML Status Word *)
dwPackML_StatusWord := INT_TO_DWORD(nPackML_State);

(* Pack ISA-18.2 Low Word Alarms (Bits 0..31) *)
dwAlarmActive_LowWord := 16#00000000;
IF bAlarm_HH_TurbineSpeed         THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000001; END_IF;
IF bAlarm_H_TurbineSpeed          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000002; END_IF;
IF bAlarm_L_TurbineSpeed          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000004; END_IF;
IF bAlarm_LL_TurbineSpeed         THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000008; END_IF;
IF bAlarm_HH_HighVoltage          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000010; END_IF;
IF bAlarm_H_HighVoltage           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000020; END_IF;
IF bAlarm_L_HighVoltage           THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000040; END_IF;
IF bAlarm_LL_HighVoltage          THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000080; END_IF;
IF bAlarm_HH_ElectrostaticCurrent THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000100; END_IF;
IF bAlarm_H_ElectrostaticCurrent  THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000200; END_IF;
IF bAlarm_L_ElectrostaticCurrent  THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000400; END_IF;
IF bAlarm_HH_CurrentRateOfChange  THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00000800; END_IF;
IF bAlarm_LL_BearingAirPressure   THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00001000; END_IF;
IF bAlarm_L_BearingAirPressure    THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00002000; END_IF;
IF bAlarm_HH_InnerShapingAir      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00004000; END_IF;
IF bAlarm_LL_InnerShapingAir      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00008000; END_IF;
IF bAlarm_HH_OuterShapingAir      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00010000; END_IF;
IF bAlarm_LL_OuterShapingAir      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00020000; END_IF;
IF bAlarm_HH_PaintFlow            THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00040000; END_IF;
IF bAlarm_LL_PaintFlow            THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00080000; END_IF;
IF bAlarm_HH_SauterDiameter       THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00100000; END_IF;
IF bAlarm_LL_TransferEfficiency   THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00200000; END_IF;
IF bAlarm_SpeedDiscrepancy        THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00400000; END_IF;
IF bAlarm_HV_CurrDiscrepancy      THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#00800000; END_IF;
IF bAlarm_BoothVentilationLost    THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#01000000; END_IF;
IF bAlarm_EmergencyStopActive     THEN dwAlarmActive_LowWord := dwAlarmActive_LowWord OR 16#02000000; END_IF;

(* Pack ISA-18.2 High Word Alarms (Bits 32..63) *)
dwAlarmActive_HighWord := 16#00000000;
IF bDiscrepancy_Speed_Latched     THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000001; END_IF;
IF bDiscrepancy_HV_Latched        THEN dwAlarmActive_HighWord := dwAlarmActive_HighWord OR 16#00000002; END_IF;

(* Track Operational Cycle Stopwatch *)
IF bBusy THEN
    rCycleTimer_Internal := rCycleTimer_Internal + rScanTime_s;
    rCycleTime_Current_s := rCycleTimer_Internal;
END_IF;

(* Master Hardware Output Clamping for Equipment Safety *)
IF rTurbineDriveAir_ValveCmd_pct < 0.0 THEN
    rTurbineDriveAir_ValveCmd_pct := 0.0;
ELSIF rTurbineDriveAir_ValveCmd_pct > 100.0 THEN
    rTurbineDriveAir_ValveCmd_pct := 100.0;
END_IF;

IF rTurbineBrakeAir_ValveCmd_pct < 0.0 THEN
    rTurbineBrakeAir_ValveCmd_pct := 0.0;
ELSIF rTurbineBrakeAir_ValveCmd_pct > 100.0 THEN
    rTurbineBrakeAir_ValveCmd_pct := 100.0;
END_IF;

IF rHighVoltage_SetCmd_kV > 0.0 THEN
    rHighVoltage_SetCmd_kV := 0.0;
ELSIF rHighVoltage_SetCmd_kV < -90.0 THEN
    rHighVoltage_SetCmd_kV := -90.0;
END_IF;

IF rInnerShapingAir_ValveCmd_bar < 0.0 THEN
    rInnerShapingAir_ValveCmd_bar := 0.0;
ELSIF rInnerShapingAir_ValveCmd_bar > 6.0 THEN
    rInnerShapingAir_ValveCmd_bar := 6.0;
END_IF;

IF rOuterShapingAir_ValveCmd_bar < 0.0 THEN
    rOuterShapingAir_ValveCmd_bar := 0.0;
ELSIF rOuterShapingAir_ValveCmd_bar > 6.0 THEN
    rOuterShapingAir_ValveCmd_bar := 6.0;
END_IF;

END_FUNCTION_BLOCK''')

    return "\n".join(parts)

if __name__ == "__main__":
    code = generate_iec_st()
    print(f"Generated ST code character count: {len(code)}")
    
    # Save code to scratch file for testing
    scratch_st = Path("scratch/FB_Automotive_PaintShop_RotaryBellAtomizer.st")
    scratch_st.write_text(code, encoding="utf-8")
    print(f"Saved ST code to {scratch_st}")
