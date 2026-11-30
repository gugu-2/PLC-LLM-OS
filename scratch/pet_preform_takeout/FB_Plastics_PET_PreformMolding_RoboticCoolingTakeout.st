FUNCTION_BLOCK FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout
(* =================================================================================================== *)
(* LUMINA ADVANCED INDUSTRIAL AUTOMATION & CYBER-PHYSICAL SYSTEMS PLATFORM                            *)
(* IEC 61131-3 3RD EDITION COMPLIANT HIGH-SPEED SYNTHETIC CONTROL ARCHITECTURE                        *)
(* ASSET CLASSIFICATION: 128-CAVITY HIGH-SPEED PET PREFORM INJECTION MOLDING SYSTEM                   *)
(* SYSTEM MODEL: 5,000 kN ELECTRIC TOGGLE CLAMPING & MULTI-AXIS SERVO TAKE-OUT ROBOT                   *)
(* 4-STAGE POST-MOLD PREFORM COOLING (COOL-JET INTERNAL AIR BLOWPINS & WATER-COOLED CALIBRATION TUBES) *)
(* STANDARDS COMPLIANCE:                                                                              *)
(*   - IEC 61131-3 (Structured Text Control Specifications)                                          *)
(*   - ANSI/ISA-88 / PackML TR88.00.02 (17-State Deterministic Production Finite State Machine)       *)
(*   - ANSI/ISA-18.2 / IEC 62682 (Management of Alarm Systems for the Process Industries)             *)
(*   - ISO 13849-1 Category 4 / Performance Level e (Dual-Channel Cross-Monitored Functional Safety)  *)
(*   - EUROMAP 67 / EUROMAP 77 / SPI 3.0 Electrical & Robot Handling Machine Interfaces               *)
(* CYBER-PHYSICAL PROCESS DYNAMICS:                                                                   *)
(*   - First-Principles Tait Equation of State for Molten Polyethylene Terephthalate (PET) PVT Model  *)
(*   - Discrete State-Space Luenberger Observer (Ts = 0.002 s / 2 ms, 8 Process States)                *)
(*   - Model Predictive Control (N = 8 Receding Horizon with Unrolled Projected Gradient Descent)    *)
(*   - 2oo3 Triple Modular Redundancy (TMR) Sensor Voting across 4 Critical Process Sensor Triads     *)
(*   - Rolling 50-Shot Statistical Process Control (SPC Cp / Cpk) Real-Time Quality Engine           *)
(* =================================================================================================== *)

VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & TASK EXECUTION SIGNALS ==================== *)
    bExecute_Enable                 : BOOL;     (* Master functional block execution enable flag *)
    bReset_Faults                   : BOOL;     (* Master alarm, trip, and latch acknowledge command *)
    rScanTime_s                     : REAL;     (* Real-time periodic cyclic scan duration [s] *)
    iPackML_Command                 : INT;      (* Supervisory PackML state request: 1=Start, 2=Stop, 3=Reset, 4=Hold, 5=Unhold, 6=Suspend, 7=Clear, 8=Abort *)

    (* ==================== 5,000 kN ELECTRIC CLAMPING UNIT TRANSDUCERS ==================== *)
    rClamp_Tonnage_kN               : REAL;     (* Total tie-bar toggle locking clamp tonnage [kN] *)
    rClamp_Position_mm              : REAL;     (* Moving platen absolute linear stroke position [mm] *)
    rClamp_Velocity_mps             : REAL;     (* Moving platen instantaneous kinematics traverse velocity [m/s] *)
    rClamp_MoldProtectPressure_bar  : REAL;     (* Low-pressure mold protection contact detection pressure [bar] *)
    bClamp_MoldClosed_Prox          : BOOL;     (* Mechanical toggle lock-over toggle proximity sensor *)
    bClamp_MoldOpen_Prox            : BOOL;     (* Moving platen rear daylight opening stroke stop proximity *)

    (* ==================== INJECTION & PLASTICIZING UNIT TRANSDUCERS ==================== *)
    rScrew_Position_mm              : REAL;     (* Reciprocating injection screw absolute axial position [mm] *)
    rScrew_Velocity_mps             : REAL;     (* Dynamic injection filling ram stroke velocity [m/s] *)
    rScrew_RPM                      : REAL;     (* Servo plasticizing recovery screw rotational speed [rpm] *)
    rHydr_InjPressure_bar           : REAL;     (* Direct injection servo-hydraulic line pressure [bar] *)
    rBackPressure_bar               : REAL;     (* Screw recovery dynamic melt plasticizing backpressure [bar] *)
    rMelt_Temp_Nozzle_degC          : REAL;     (* Machine barrel discharge nozzle tip melt temperature [deg C] *)
    rMelt_Temp_Manifold_degC        : REAL;     (* Hot runner 128-cavity central manifold melt temperature [deg C] *)
    rMelt_Temp_BarrelZone1_degC     : REAL;     (* Extruder barrel feed zone 1 temperature [deg C] *)
    rMelt_Temp_BarrelZone2_degC     : REAL;     (* Extruder barrel transition zone 2 temperature [deg C] *)
    rMelt_Temp_BarrelZone3_degC     : REAL;     (* Extruder barrel metering zone 3 temperature [deg C] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 1: 128-CAVITY PILOT MELT PRESSURE [bar] ==================== *)
    rTMR_CavPress_ChA_bar           : REAL;     (* Cavity pressure pilot transducer Channel A [bar] *)
    rTMR_CavPress_ChB_bar           : REAL;     (* Cavity pressure pilot transducer Channel B [bar] *)
    rTMR_CavPress_ChC_bar           : REAL;     (* Cavity pressure pilot transducer Channel C [bar] *)
    bTMR_CavPress_ChA_Fault         : BOOL;     (* Cavity pressure transducer Channel A electrical fault *)
    bTMR_CavPress_ChB_Fault         : BOOL;     (* Cavity pressure transducer Channel B electrical fault *)
    bTMR_CavPress_ChC_Fault         : BOOL;     (* Cavity pressure transducer Channel C electrical fault *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 2: INJECTION LINE HYDRAULIC/SERVO PRESSURE [bar] ==================== *)
    rTMR_InjPress_ChA_bar           : REAL;     (* Primary injection line pressure transducer Channel A [bar] *)
    rTMR_InjPress_ChB_bar           : REAL;     (* Primary injection line pressure transducer Channel B [bar] *)
    rTMR_InjPress_ChC_bar           : REAL;     (* Primary injection line pressure transducer Channel C [bar] *)
    bTMR_InjPress_ChA_Fault         : BOOL;     (* Injection line pressure transducer Channel A electrical fault *)
    bTMR_InjPress_ChB_Fault         : BOOL;     (* Injection line pressure transducer Channel B electrical fault *)
    bTMR_InjPress_ChC_Fault         : BOOL;     (* Injection line pressure transducer Channel C electrical fault *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 3: TAKE-OUT ROBOT VERTICAL ENTRY AXIS [mm] ==================== *)
    rTMR_RobotY_ChA_mm              : REAL;     (* Multi-axis servo robot vertical dive axis position Channel A [mm] *)
    rTMR_RobotY_ChB_mm              : REAL;     (* Multi-axis servo robot vertical dive axis position Channel B [mm] *)
    rTMR_RobotY_ChC_mm              : REAL;     (* Multi-axis servo robot vertical dive axis position Channel C [mm] *)
    bTMR_RobotY_ChA_Fault           : BOOL;     (* Robot vertical axis encoder Channel A communication fault *)
    bTMR_RobotY_ChB_Fault           : BOOL;     (* Robot vertical axis encoder Channel B communication fault *)
    bTMR_RobotY_ChC_Fault           : BOOL;     (* Robot vertical axis encoder Channel C communication fault *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 4: CHILLED WATER HEADER SUPPLY PRESSURE [bar] ==================== *)
    rTMR_WaterPress_ChA_bar         : REAL;     (* Mold chilled water supply header pressure Channel A [bar] *)
    rTMR_WaterPress_ChB_bar         : REAL;     (* Mold chilled water supply header pressure Channel B [bar] *)
    rTMR_WaterPress_ChC_bar         : REAL;     (* Mold chilled water supply header pressure Channel C [bar] *)
    bTMR_WaterPress_ChA_Fault       : BOOL;     (* Mold water pressure transducer Channel A fault *)
    bTMR_WaterPress_ChB_Fault       : BOOL;     (* Mold water pressure transducer Channel B fault *)
    bTMR_WaterPress_ChC_Fault       : BOOL;     (* Mold water pressure transducer Channel C fault *)

    (* ==================== MULTI-STAGE SERVO ROBOT & COOLING UNIT INPUTS ==================== *)
    rRobot_X_Position_mm            : REAL;     (* Robot horizontal strip/retract transfer axis position [mm] *)
    rRobot_Z_Position_mm            : REAL;     (* Robot core demolding longitudinal axis position [mm] *)
    rRobot_Vacuum_Level_bar         : REAL;     (* Take-out plate vacuum holding negative pressure [bar] *)
    rCoolJet_AirPress_bar           : REAL;     (* Internal preform blowpin Cool-Jet compressed air pressure [bar] *)
    rCoolWater_SupplyTemp_degC      : REAL;     (* Mold chilled cooling water supply temperature [deg C] *)
    rCoolWater_ReturnTemp_degC      : REAL;     (* Mold chilled cooling water return manifold temperature [deg C] *)
    rCoolWater_FlowRate_Lpm         : REAL;     (* Total 128-cavity mold cooling turbulent water flow rate [L/min] *)

    (* ==================== SAFETY & RECIPE PROCESS SETPOINTS ==================== *)
    bSafety_Gate_Closed_ChA         : BOOL;     (* ISO 13849-1 Cat 4 Operator safety gate interlock switch Channel A *)
    bSafety_Gate_Closed_ChB         : BOOL;     (* ISO 13849-1 Cat 4 Operator safety gate interlock switch Channel B *)
    bSafety_EStop_Ok                : BOOL;     (* Hardwired emergency stop dual-channel safety relay healthy *)
    bSafety_DumpValve_Mon           : BOOL;     (* Hydraulic / servo safety dump valve position feedback contact *)
    bSafety_Robot_Zone_Clear        : BOOL;     (* Optical safety light curtain / robot mold entry interference clear *)
    rTarget_PreformWeight_g         : REAL;     (* Production recipe nominal PET preform weight [g] *)
    rTarget_Cushion_mm              : REAL;     (* Production recipe target end-of-holding screw cushion [mm] *)
    rTarget_HoldPress_bar           : REAL;     (* Production recipe target pack/hold hydraulic pressure [bar] *)
    rTarget_CycleTime_s             : REAL;     (* Production recipe benchmark preform molding cycle time [s] *)
END_VAR

VAR_OUTPUT
    (* ==================== 5,000 kN ELECTRIC CLAMPING SERVO COMMANDS ==================== *)
    rClamp_ServoVelocityCmd_mps     : REAL;     (* Clamping platen servo traverse velocity setpoint [m/s] *)
    rClamp_TonnageBuildCmd_pct      : REAL;     (* Electric tie-bar lockup toggle tonnage build command [%] *)
    bClamp_MoldSafety_Ok            : BOOL;     (* Low-pressure mold protection verification status flag *)
    bClamp_Lockup_Complete          : BOOL;     (* Toggle full mechanical extension and tonnage build verified *)

    (* ==================== INJECTION & PLASTICIZING ACTUATOR COMMANDS ==================== *)
    rInj_ServoVelocityCmd_mps       : REAL;     (* Closed-loop injection ram forward velocity setpoint [m/s] *)
    rInj_HoldPressureCmd_bar        : REAL;     (* Multi-step holding pressure proportional command [bar] *)
    rScrew_RecoverySpeedCmd_rpm     : REAL;     (* Electric recovery servo plasticizing motor speed [rpm] *)
    rScrew_BackPressureCmd_bar      : REAL;     (* Screw recovery dynamic backpressure proportional command [bar] *)
    bVP_Transfer_Triggered          : BOOL;     (* Velocity-to-Pressure switchover instantaneous strobe *)

    (* ==================== MULTI-AXIS SERVO TAKE-OUT ROBOT COMMANDS ==================== *)
    rRobot_Y_VelocityCmd_mps        : REAL;     (* Take-out robot vertical dive axis velocity command [m/s] *)
    rRobot_X_VelocityCmd_mps        : REAL;     (* Take-out robot horizontal transfer axis velocity command [m/s] *)
    rRobot_Z_VelocityCmd_mps        : REAL;     (* Take-out robot demold longitudinal axis velocity command [m/s] *)
    bRobot_Vacuum_Valve_On          : BOOL;     (* Water-cooled take-out plate vacuum holding solenoid valve *)
    bCoolJet_Blow_Valve_On          : BOOL;     (* 4-stage post-mold Cool-Jet blowpin internal air pulse valve *)
    rCoolWater_ModValveCmd_pct      : REAL;     (* Core chilled cooling water temperature modulating valve [%] *)

    (* ==================== PROCESS DIAGNOSTICS & SPC QUALITY METRICS ==================== *)
    rMeasured_VP_Position_mm        : REAL;     (* Measured screw linear position at V/P switchover event [mm] *)
    rMeasured_PeakCavPress_bar      : REAL;     (* Peak cavity melt pressure recorded during injection filling [bar] *)
    rMeasured_Cushion_mm            : REAL;     (* Final holding screw cushion position recorded for cycle [mm] *)
    rMeasured_CycleTime_s           : REAL;     (* Total mold-to-mold complete cycle duration [s] *)
    rEstimated_PreformWeight_g      : REAL;     (* Tait PVT state-space dynamic estimated preform part weight [g] *)
    rEstimated_GateMeltTemp_degC    : REAL;     (* Hot runner nozzle tip gate freeze-off estimated temperature [deg C] *)
    rSPC_Cpk_PeakCavPress           : REAL;     (* Rolling 50-shot statistical capability index Cpk: Cavity Pressure *)
    rSPC_Cpk_Cushion                : REAL;     (* Rolling 50-shot statistical capability index Cpk: Injection Cushion *)
    rSPC_Cpk_CycleTime              : REAL;     (* Rolling 50-shot statistical capability index Cpk: Cycle Duration *)

    (* ==================== SUPERVISORY STATUS, ALARMS & BIT-PACKED TELEMETRY ==================== *)
    iPackML_State_Current           : INT;      (* Active ANSI/ISA-88 PackML state machine index (1..17) *)
    bPackML_InExecute               : BOOL;     (* Continuous high-speed automatic production active flag *)
    bSafety_Interlock_Ok            : BOOL;     (* ISO 13849-1 Category 4 PL e dual safety interlocks healthy *)
    bAlarm_AnyActive                : BOOL;     (* Active ISA-18.2 process alarm detected across all tiers *)
    bAlarm_CriticalEStop            : BOOL;     (* Critical Priority 4 safety trip requiring immediate machine halt *)
    udiTelemetry_StatusWord         : DWORD;    (* 32-bit bit-packed industrial fieldbus operational status register *)
    udiTelemetry_AlarmWord1         : DWORD;    (* 32-bit bit-packed primary process alarm register *)
    udiTelemetry_AlarmWord2         : DWORD;    (* 32-bit bit-packed secondary / hardware diagnostic alarm register *)
END_VAR

VAR
    (* ==================== SYSTEM TIMEKEEPING, FIRST-SCAN & SAMPLING CONTROL ==================== *)
    InitDone                        : BOOL := FALSE;    (* Cold-start matrix & buffer initialization complete flag *)
    dt_s                            : REAL := 0.002;    (* Bounded discrete task sample period [s] *)
    rScanTimerAccum_s               : REAL := 0.0;      (* Real-time master clock accumulator [s] *)
    rCycleTimer_s                   : REAL := 0.0;      (* Current active shot mold cycle duration timer [s] *)
    rSubPhaseTimer_s                : REAL := 0.0;      (* Active PackML execute sub-sequence dwell timer [s] *)
    rCoolJetTimer_s                 : REAL := 0.0;      (* Post-mold internal blowpin cooling timer [s] *)
    rTakeoutDwellTimer_s            : REAL := 0.0;      (* Water-cooled take-out plate calibration tube dwell timer [s] *)
    rMoldProtectTimer_s             : REAL := 0.0;      (* Low-pressure mold protection monitoring timer [s] *)
    iInjectionSubState              : INT := 0;         (* Execute sub-phase: 1=ClampClose, 2=Fill, 3=Hold, 4=Recovery, 5=Open, 6=Takeout, 7=Eject *)
    iShotCounter                    : DINT := 0;        (* Total cumulative production shots completed *)
    iTakeoutStageIndex              : INT := 1;         (* Active 4-stage cooling plate indexing carousel position (1..4) *)

    (* ==================== 2oo3 TMR SENSOR VOTING STRUCTURES (4 PROCESS TRIADS) ==================== *)
    (* Triad 1: Cavity Melt Pressure [bar] *)
    TMR_CavPress_ChValid            : ARRAY[1..3] OF BOOL;  (* Channel 1..3 health validity boolean flags *)
    TMR_CavPress_ChDiscrep          : ARRAY[1..3] OF BOOL;  (* Channel 1..3 discrepancy alarm flags *)
    TMR_CavPress_DiscTmr_AB         : REAL := 0.0;          (* Channel A vs B discrepancy debounce timer [s] *)
    TMR_CavPress_DiscTmr_BC         : REAL := 0.0;          (* Channel B vs C discrepancy debounce timer [s] *)
    TMR_CavPress_DiscTmr_AC         : REAL := 0.0;          (* Channel A vs C discrepancy debounce timer [s] *)
    TMR_CavPress_Mode               : INT := 3;             (* Voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=All-Failed *)
    TMR_CavPress_DegradedAlarm      : BOOL := FALSE;        (* Loss of 1 channel: running in degraded redundancy *)
    TMR_CavPress_AllFailAlarm       : BOOL := FALSE;        (* Critical trip: all 3 transducer channels invalid *)
    TMR_CavPress_LastGood           : REAL := 0.0;          (* Bumpless transfer memory buffer [bar] *)
    TMR_CavPress_BumplessBias       : REAL := 0.0;          (* Bumpless transfer offset bias [bar] *)
    rCavPress_Voted_bar             : REAL := 0.0;          (* Output voted cavity melt pressure [bar] *)

    (* Triad 2: Injection Hydraulic Line Pressure [bar] *)
    TMR_InjPress_ChValid            : ARRAY[1..3] OF BOOL;  (* Channel 1..3 health validity boolean flags *)
    TMR_InjPress_ChDiscrep          : ARRAY[1..3] OF BOOL;  (* Channel 1..3 discrepancy alarm flags *)
    TMR_InjPress_DiscTmr_AB         : REAL := 0.0;          (* Channel A vs B discrepancy debounce timer [s] *)
    TMR_InjPress_DiscTmr_BC         : REAL := 0.0;          (* Channel B vs C discrepancy debounce timer [s] *)
    TMR_InjPress_DiscTmr_AC         : REAL := 0.0;          (* Channel A vs C discrepancy debounce timer [s] *)
    TMR_InjPress_Mode               : INT := 3;             (* Voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=All-Failed *)
    TMR_InjPress_DegradedAlarm      : BOOL := FALSE;        (* Loss of 1 channel: running in degraded redundancy *)
    TMR_InjPress_AllFailAlarm       : BOOL := FALSE;        (* Critical trip: all 3 transducer channels invalid *)
    TMR_InjPress_LastGood           : REAL := 0.0;          (* Bumpless transfer memory buffer [bar] *)
    TMR_InjPress_BumplessBias       : REAL := 0.0;          (* Bumpless transfer offset bias [bar] *)
    rInjPress_Voted_bar             : REAL := 0.0;          (* Output voted injection line pressure [bar] *)

    (* Triad 3: Take-Out Robot Vertical Entry Axis [mm] *)
    TMR_RobotY_ChValid              : ARRAY[1..3] OF BOOL;  (* Channel 1..3 health validity boolean flags *)
    TMR_RobotY_ChDiscrep            : ARRAY[1..3] OF BOOL;  (* Channel 1..3 discrepancy alarm flags *)
    TMR_RobotY_DiscTmr_AB           : REAL := 0.0;          (* Channel A vs B discrepancy debounce timer [s] *)
    TMR_RobotY_DiscTmr_BC           : REAL := 0.0;          (* Channel B vs C discrepancy debounce timer [s] *)
    TMR_RobotY_DiscTmr_AC           : REAL := 0.0;          (* Channel A vs C discrepancy debounce timer [s] *)
    TMR_RobotY_Mode                 : INT := 3;             (* Voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=All-Failed *)
    TMR_RobotY_DegradedAlarm        : BOOL := FALSE;        (* Loss of 1 channel: running in degraded redundancy *)
    TMR_RobotY_AllFailAlarm         : BOOL := FALSE;        (* Critical trip: all 3 transducer channels invalid *)
    TMR_RobotY_LastGood             : REAL := 0.0;          (* Bumpless transfer memory buffer [mm] *)
    TMR_RobotY_BumplessBias         : REAL := 0.0;          (* Bumpless transfer offset bias [mm] *)
    rRobotY_Voted_mm                : REAL := 0.0;          (* Output voted robot vertical position [mm] *)

    (* Triad 4: Chilled Water Supply Header Pressure [bar] *)
    TMR_WaterPress_ChValid          : ARRAY[1..3] OF BOOL;  (* Channel 1..3 health validity boolean flags *)
    TMR_WaterPress_ChDiscrep        : ARRAY[1..3] OF BOOL;  (* Channel 1..3 discrepancy alarm flags *)
    TMR_WaterPress_DiscTmr_AB       : REAL := 0.0;          (* Channel A vs B discrepancy debounce timer [s] *)
    TMR_WaterPress_DiscTmr_BC       : REAL := 0.0;          (* Channel B vs C discrepancy debounce timer [s] *)
    TMR_WaterPress_DiscTmr_AC       : REAL := 0.0;          (* Channel A vs C discrepancy debounce timer [s] *)
    TMR_WaterPress_Mode             : INT := 3;             (* Voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=All-Failed *)
    TMR_WaterPress_DegradedAlarm    : BOOL := FALSE;        (* Loss of 1 channel: running in degraded redundancy *)
    TMR_WaterPress_AllFailAlarm     : BOOL := FALSE;        (* Critical trip: all 3 transducer channels invalid *)
    TMR_WaterPress_LastGood         : REAL := 0.0;          (* Bumpless transfer memory buffer [bar] *)
    TMR_WaterPress_BumplessBias     : REAL := 0.0;          (* Bumpless transfer offset bias [bar] *)
    rWaterPress_Voted_bar           : REAL := 0.0;          (* Output voted chilled water supply pressure [bar] *)

    (* ==================== FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE MATRICES ==================== *)
    (* States x:                                                                                         *)
    (*   x[1]: Cavity melt filling pressure [bar]                                                         *)
    (*   x[2]: Injection screw linear axial position [mm]                                                 *)
    (*   x[3]: Injection servo-hydraulic line pressure [bar]                                             *)
    (*   x[4]: Plasticizing screw melt pool temperature [deg C]                                          *)
    (*   x[5]: Hot runner nozzle tip gate melt temperature [deg C]                                        *)
    (*   x[6]: Preform outer surface temperature in cooling tube [deg C]                                 *)
    (*   x[7]: Mold core cooling water differential temperature rise delta-T [deg C]                      *)
    (*   x[8]: Tie-bar toggle clamp locking force tonnage [kN]                                            *)
    (* Inputs u:                                                                                         *)
    (*   u[1]: Injection ram servo forward velocity setpoint [m/s]                                        *)
    (*   u[2]: Proportional pack/hold hydraulic pressure setpoint [bar]                                   *)
    (*   u[3]: Plasticizing recovery screw drive speed [rpm]                                              *)
    (*   u[4]: Dynamic melt plasticizing backpressure command [bar]                                       *)
    (*   u[5]: Hot runner manifold electric heating duty trim [%]                                         *)
    (*   u[6]: Post-mold Cool-Jet internal air blast pressure [bar]                                       *)
    (*   u[7]: Mold core cooling chilled water balancing valve position [%]                               *)
    (*   u[8]: Clamping toggle servo torque bias command [kN]                                             *)
    aMat_A                          : ARRAY[1..8, 1..8] OF REAL;    (* 8x8 State Transition Matrix A *)
    aMat_B                          : ARRAY[1..8, 1..8] OF REAL;    (* 8x8 Input Coupling Matrix B *)
    aMat_C                          : ARRAY[1..8, 1..8] OF REAL;    (* 8x8 Output Observation Matrix C *)
    aMat_D                          : ARRAY[1..8, 1..8] OF REAL;    (* 8x8 Direct Feedthrough Matrix D *)
    aMat_L                          : ARRAY[1..8, 1..8] OF REAL;    (* 8x8 Luenberger Observer Gain Matrix L *)
    aVec_X                          : ARRAY[1..8] OF REAL;          (* Current estimated state vector x[k] *)
    aVec_X_Next                     : ARRAY[1..8] OF REAL;          (* Next estimated state vector x[k+1] *)
    aVec_Y_Meas                     : ARRAY[1..8] OF REAL;          (* Measured process observation vector y[k] *)
    aVec_Y_Hat                      : ARRAY[1..8] OF REAL;          (* Predicted process observation vector y_hat[k] *)
    aVec_Innov                      : ARRAY[1..8] OF REAL;          (* Innovation residual error vector e[k] = y - y_hat *)
    aVec_U                          : ARRAY[1..8] OF REAL;          (* Applied actuator input vector u[k] *)
    rObserverResidualNorm           : REAL := 0.0;                  (* Euclidean L2 norm of innovation residual *)

    (* ==================== MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 STRUCTURES ==================== *)
    aMPC_Q                          : ARRAY[1..8] OF REAL;          (* Diagonal state tracking penalty weights Q *)
    aMPC_P                          : ARRAY[1..8] OF REAL;          (* Diagonal terminal state penalty weights P *)
    aMPC_R                          : ARRAY[1..8] OF REAL;          (* Diagonal control effort penalty weights R *)
    aMPC_S                          : ARRAY[1..8] OF REAL;          (* Diagonal slew-rate change penalty weights S *)
    aMPC_U_Min                      : ARRAY[1..8] OF REAL;          (* Actuator lower saturation bounds u_min *)
    aMPC_U_Max                      : ARRAY[1..8] OF REAL;          (* Actuator upper saturation bounds u_max *)
    aMPC_dU_Max                     : ARRAY[1..8] OF REAL;          (* Actuator maximum slew-rate per scan du_max *)
    aMPC_U_Prev                     : ARRAY[1..8] OF REAL;          (* Previous cycle actuator commands u[k-1] *)
    aMPC_U_Plan                     : ARRAY[1..8, 1..8] OF REAL;    (* N=8 Horizon planned control moves U[step, act] *)
    aMPC_X_Pred                     : ARRAY[0..8, 1..8] OF REAL;    (* N=8 Horizon simulated state trajectories X[step, st] *)
    aMPC_Y_Pred                     : ARRAY[1..8, 1..8] OF REAL;    (* N=8 Horizon simulated output trajectories Y[step, out] *)
    aMPC_Y_Ref                      : ARRAY[1..8, 1..8] OF REAL;    (* N=8 Horizon dynamic reference setpoint targets Y_ref[step, out] *)
    aMPC_Grad                       : ARRAY[1..8, 1..8] OF REAL;    (* Unrolled cost functional gradient dJ/dU[step, act] *)
    aMPC_Lambda                     : ARRAY[1..8, 1..8] OF REAL;    (* Adjoint costate backward propagation vector lambda[step, st] *)
    rMPC_StepSize                   : REAL := 0.0150;               (* Projected Gradient Descent learning rate alpha *)
    rMPC_Cost_Total                 : REAL := 0.0;                  (* Evaluated cumulative quadratic horizon cost J *)

    (* ==================== 128-CAVITY BALANCE & TAIT EQUATION PVT MODEL VARIABLES ==================== *)
    aCavity_Balance_Gain            : ARRAY[1..128] OF REAL;        (* Cavity-specific hydraulic impedance calibration factor *)
    aCavity_Temp_Bias_degC          : ARRAY[1..128] OF REAL;        (* Hot runner nozzle thermal offset bias [deg C] *)
    rTait_B0_bar                    : REAL := 2150.0;               (* Tait equation compressibility modulus B0 [bar] *)
    rTait_B1_degC                   : REAL := 0.0034;               (* Tait temperature sensitivity coefficient B1 [1/deg C] *)
    rTait_v0_cm3_g                  : REAL := 0.7850;               (* Specific volume at zero gauge pressure v0 [cm3/g] *)
    rTait_v_Current                 : REAL := 0.7850;               (* Instantaneous specific volume of PET melt [cm3/g] *)
    rPET_MeltDensity_g_cm3          : REAL := 1.2740;               (* Dynamic molten PET density in mold cavity [g/cm3] *)
    rPreformVolume_cm3              : REAL := 27.45;                (* Nominal preform geometric solid body volume [cm3] *)

    (* ==================== ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM REGISTERS (16 PROCESS VARIABLES) ==================== *)
    (* Alarm Tiers: 1..16=HH Critical, 17..32=High Warning, 33..48=Low Warning, 49..64=LL Critical *)
    Alm_Active                      : ARRAY[1..64] OF BOOL;         (* Real-time alarm active condition *)
    Alm_Latched                     : ARRAY[1..64] OF BOOL;         (* Alarm state latched until manual operator reset *)
    Alm_Acked                       : ARRAY[1..64] OF BOOL;         (* Operator acknowledgement flag *)
    Alm_Shelved                     : ARRAY[1..64] OF BOOL;         (* Maintenance alarm shelving flag *)
    Alm_OnDelayTmr_s                : ARRAY[1..64] OF REAL;         (* Debounce filter delay accumulator for assertion [s] *)
    Alm_OffDelayTmr_s               : ARRAY[1..64] OF REAL;         (* Debounce filter delay accumulator for clear [s] *)
    Alm_ShelveTmr_s                 : ARRAY[1..64] OF REAL;         (* Shelving duration countdown timer [s] *)
    Alm_UnackTmr_s                  : ARRAY[1..64] OF REAL;         (* Unacknowledged escalation timer [s] *)
    Alm_Escalated                   : ARRAY[1..64] OF BOOL;         (* Alarm priority escalated to audible/safety trip *)
    Alm_Priority                    : ARRAY[1..64] OF INT;          (* ISA-18.2 Priority: 4=Critical, 3=High, 2=Medium, 1=Low *)
    Alm_TripPoint                   : ARRAY[1..64] OF REAL;         (* Mathematical trip threshold value *)
    Alm_Hysteresis                  : ARRAY[1..64] OF REAL;         (* Deadband hysteresis for nuisance alarm chatter suppression *)
    iFirstOut_AlarmID               : INT := 0;                     (* First-out root cause alarm index identification *)

    (* ==================== ISO 13849-1 CATEGORY 4 PL e FUNCTIONAL SAFETY REGISTERS ==================== *)
    bSafety_Gate_Discrepancy_Trip   : BOOL := FALSE;        (* Dual safety gate channel cross-monitoring discrepancy fault *)
    rSafety_Gate_DiscTmr_s          : REAL := 0.0;          (* Gate channel discordance timer accumulator [s] *)
    bSafety_DumpValve_Fault         : BOOL := FALSE;        (* Dump valve feedback failure during safe stop condition *)
    bSafety_Robot_Interference_Fault: BOOL := FALSE;        (* Take-out robot entered clamp zone while mold was closing/tonnage building *)
    bSafety_Platen_In_Demold_Window : BOOL := FALSE;        (* Moving platen position verified inside daylight demold window [mm] *)
    bSafety_SafeTorqueOff_Active    : BOOL := FALSE;        (* Safe Torque Off (STO) active to clamping and injection servo drives *)

    (* ==================== ROLLING 50-SHOT STATISTICAL PROCESS CONTROL (SPC) BUFFERS ==================== *)
    SPC_Buf_PeakCavPress            : ARRAY[1..50] OF REAL; (* Rolling history buffer: Peak Cavity Melt Pressure [bar] *)
    SPC_Buf_Cushion                 : ARRAY[1..50] OF REAL; (* Rolling history buffer: End-of-Hold Injection Cushion [mm] *)
    SPC_Buf_CycleTime               : ARRAY[1..50] OF REAL; (* Rolling history buffer: Mold Dry+Wet Cycle Time [s] *)
    SPC_Buf_PreformTemp             : ARRAY[1..50] OF REAL; (* Rolling history buffer: Preform Cooling Tube Skin Temp [deg C] *)
    SPC_Buf_PartWeight              : ARRAY[1..50] OF REAL; (* Rolling history buffer: Dynamic Estimated Preform Weight [g] *)
    iSPC_Head                       : INT := 1;             (* Circular buffer write index pointer (1..50) *)
    bSPC_Buffer_Full                : BOOL := FALSE;        (* Rolling buffer has collected minimum 50 valid production shots *)
    rSPC_Mean_PeakCavPress          : REAL := 620.0;        (* Rolling sample mean: Peak Cavity Pressure [bar] *)
    rSPC_StdDev_PeakCavPress        : REAL := 5.2;          (* Rolling sample standard deviation: Peak Cavity Pressure [bar] *)
    rSPC_Mean_Cushion               : REAL := 12.5;         (* Rolling sample mean: Injection Cushion [mm] *)
    rSPC_StdDev_Cushion             : REAL := 0.18;         (* Rolling sample standard deviation: Injection Cushion [mm] *)
    rSPC_Mean_CycleTime             : REAL := 6.85;         (* Rolling sample mean: Mold Cycle Duration [s] *)
    rSPC_StdDev_CycleTime           : REAL := 0.045;        (* Rolling sample standard deviation: Mold Cycle Duration [s] *)

    (* Loop and scratch calculation indexes *)
    i                               : INT;                  (* General loop index for vectors and arrays *)
    j                               : INT;                  (* General loop index for matrix columns *)
    k                               : INT;                  (* General loop index for horizon steps *)
    rTempVar                        : REAL;                 (* Temporary scalar calculation scratch register *)
    rSumDiffSq                      : REAL;                 (* Intermediate accumulator for variance and standard deviation *)
END_VAR

(* =================================================================================================== *)
(* PHASE 0: DETERMINISTIC SCAN-PERIOD CLAMPING & FIRST-SCAN CYBER-PHYSICAL MATRIX INITIALIZATION        *)
(* =================================================================================================== *)
IF rScanTime_s < 0.0005 THEN
    dt_s := 0.0005; (* Minimum safe numerical integration delta-t clamp [s] *)
ELSIF rScanTime_s > 0.0500 THEN
    dt_s := 0.0500; (* Maximum deterministic discrete execution window [s] *)
ELSE
    dt_s := rScanTime_s;
END_IF;

rScanTimerAccum_s := rScanTimerAccum_s + dt_s;

IF NOT InitDone THEN
    (* ==================== 8x8 DISCRETE STATE TRANSITION MATRIX SS_A (Ts = 2 ms) ==================== *)
    (* States: 1=CavPress[bar], 2=ScrewPos[mm], 3=InjPress[bar], 4=MeltTemp[deg C],                    *)
    (*         5=GateTemp[deg C], 6=PreformTemp[deg C], 7=WaterDeltaT[deg C], 8=ClampTonnage[kN]      *)
    aMat_A[1,1] := 0.912500;
    aMat_A[1,2] := -0.045200;
    aMat_A[1,3] := 0.082500;
    aMat_A[1,4] := 0.012500;
    aMat_A[1,5] := 0.008500;
    aMat_A[1,6] := -0.001500;
    aMat_A[1,7] := -0.004000;
    aMat_A[1,8] := 0.006200;
    aMat_A[2,1] := 0.000000;
    aMat_A[2,2] := 0.985000;
    aMat_A[2,3] := -0.012000;
    aMat_A[2,4] := 0.000000;
    aMat_A[2,5] := 0.000000;
    aMat_A[2,6] := 0.000000;
    aMat_A[2,7] := 0.000000;
    aMat_A[2,8] := 0.000000;
    aMat_A[3,1] := 0.038000;
    aMat_A[3,2] := -0.011500;
    aMat_A[3,3] := 0.895000;
    aMat_A[3,4] := 0.004500;
    aMat_A[3,5] := 0.002000;
    aMat_A[3,6] := 0.000000;
    aMat_A[3,7] := -0.001200;
    aMat_A[3,8] := 0.001800;
    aMat_A[4,1] := 0.002500;
    aMat_A[4,2] := 0.000000;
    aMat_A[4,3] := 0.001200;
    aMat_A[4,4] := 0.968000;
    aMat_A[4,5] := 0.014500;
    aMat_A[4,6] := 0.000000;
    aMat_A[4,7] := -0.008500;
    aMat_A[4,8] := 0.000000;
    aMat_A[5,1] := 0.004200;
    aMat_A[5,2] := 0.000000;
    aMat_A[5,3] := 0.000800;
    aMat_A[5,4] := 0.021000;
    aMat_A[5,5] := 0.952000;
    aMat_A[5,6] := -0.018000;
    aMat_A[5,7] := -0.015000;
    aMat_A[5,8] := 0.000000;
    aMat_A[6,1] := -0.001500;
    aMat_A[6,2] := 0.000000;
    aMat_A[6,3] := 0.000000;
    aMat_A[6,4] := 0.006500;
    aMat_A[6,5] := 0.012000;
    aMat_A[6,6] := 0.885000;
    aMat_A[6,7] := -0.042000;
    aMat_A[6,8] := 0.000000;
    aMat_A[7,1] := 0.003500;
    aMat_A[7,2] := 0.000000;
    aMat_A[7,3] := 0.000000;
    aMat_A[7,4] := 0.008200;
    aMat_A[7,5] := 0.011500;
    aMat_A[7,6] := 0.038500;
    aMat_A[7,7] := 0.892000;
    aMat_A[7,8] := 0.000000;
    aMat_A[8,1] := 0.012500;
    aMat_A[8,2] := -0.004500;
    aMat_A[8,3] := 0.008500;
    aMat_A[8,4] := 0.000000;
    aMat_A[8,5] := 0.000000;
    aMat_A[8,6] := 0.000000;
    aMat_A[8,7] := -0.002000;
    aMat_A[8,8] := 0.978000;

    (* ==================== 8x8 INPUT COUPLING MATRIX SS_B ==================== *)
    (* Inputs: 1=InjVel[m/s], 2=HoldPress[bar], 3=ScrewRPM[rpm], 4=BackPress[bar],                 *)
    (*         5=HeaterPower[%], 6=CoolJetPress[bar], 7=WaterValve[%], 8=ClampTorque[kN]             *)
    aMat_B[1,1] := 1.452000;
    aMat_B[1,2] := 0.185000;
    aMat_B[1,3] := 0.000000;
    aMat_B[1,4] := 0.012000;
    aMat_B[1,5] := 0.008000;
    aMat_B[1,6] := 0.000000;
    aMat_B[1,7] := -0.004500;
    aMat_B[1,8] := 0.015000;
    aMat_B[2,1] := -0.042500;
    aMat_B[2,2] := -0.002500;
    aMat_B[2,3] := 0.018500;
    aMat_B[2,4] := -0.001500;
    aMat_B[2,5] := 0.000000;
    aMat_B[2,6] := 0.000000;
    aMat_B[2,7] := 0.000000;
    aMat_B[2,8] := 0.000000;
    aMat_B[3,1] := 0.885000;
    aMat_B[3,2] := 0.642000;
    aMat_B[3,3] := 0.000000;
    aMat_B[3,4] := 0.048000;
    aMat_B[3,5] := 0.000000;
    aMat_B[3,6] := 0.000000;
    aMat_B[3,7] := 0.000000;
    aMat_B[3,8] := 0.008500;
    aMat_B[4,1] := 0.000000;
    aMat_B[4,2] := 0.000000;
    aMat_B[4,3] := 0.052000;
    aMat_B[4,4] := 0.014500;
    aMat_B[4,5] := 0.285000;
    aMat_B[4,6] := 0.000000;
    aMat_B[4,7] := -0.012000;
    aMat_B[4,8] := 0.000000;
    aMat_B[5,1] := 0.000000;
    aMat_B[5,2] := 0.000000;
    aMat_B[5,3] := 0.018000;
    aMat_B[5,4] := 0.005000;
    aMat_B[5,5] := 0.345000;
    aMat_B[5,6] := -0.008000;
    aMat_B[5,7] := -0.018500;
    aMat_B[5,8] := 0.000000;
    aMat_B[6,1] := 0.000000;
    aMat_B[6,2] := 0.000000;
    aMat_B[6,3] := 0.000000;
    aMat_B[6,4] := 0.000000;
    aMat_B[6,5] := 0.012000;
    aMat_B[6,6] := -0.385000;
    aMat_B[6,7] := -0.192000;
    aMat_B[6,8] := 0.000000;
    aMat_B[7,1] := 0.000000;
    aMat_B[7,2] := 0.000000;
    aMat_B[7,3] := 0.000000;
    aMat_B[7,4] := 0.000000;
    aMat_B[7,5] := 0.008500;
    aMat_B[7,6] := -0.014000;
    aMat_B[7,7] := -0.425000;
    aMat_B[7,8] := 0.000000;
    aMat_B[8,1] := 0.000000;
    aMat_B[8,2] := 0.000000;
    aMat_B[8,3] := 0.000000;
    aMat_B[8,4] := 0.000000;
    aMat_B[8,5] := 0.000000;
    aMat_B[8,6] := 0.000000;
    aMat_B[8,7] := 0.000000;
    aMat_B[8,8] := 0.865000;

    (* ==================== 8x8 OUTPUT MATRIX SS_C & DIRECT FEEDTHROUGH SS_D ==================== *)
    aMat_C[1,1] := 1.000000;
    aMat_D[1,1] := 0.004000;
    aMat_C[1,2] := 0.000000;
    aMat_D[1,2] := 0.000000;
    aMat_C[1,3] := 0.015000;
    aMat_D[1,3] := 0.000000;
    aMat_C[1,4] := 0.000000;
    aMat_D[1,4] := 0.000000;
    aMat_C[1,5] := 0.000000;
    aMat_D[1,5] := 0.000000;
    aMat_C[1,6] := 0.000000;
    aMat_D[1,6] := 0.000000;
    aMat_C[1,7] := 0.000000;
    aMat_D[1,7] := 0.000000;
    aMat_C[1,8] := 0.000000;
    aMat_D[1,8] := 0.000000;
    aMat_C[2,1] := 0.000000;
    aMat_D[2,1] := 0.000000;
    aMat_C[2,2] := 1.000000;
    aMat_D[2,2] := 0.000000;
    aMat_C[2,3] := 0.000000;
    aMat_D[2,3] := 0.000000;
    aMat_C[2,4] := 0.000000;
    aMat_D[2,4] := 0.000000;
    aMat_C[2,5] := 0.000000;
    aMat_D[2,5] := 0.000000;
    aMat_C[2,6] := 0.000000;
    aMat_D[2,6] := 0.000000;
    aMat_C[2,7] := 0.000000;
    aMat_D[2,7] := 0.000000;
    aMat_C[2,8] := 0.000000;
    aMat_D[2,8] := 0.000000;
    aMat_C[3,1] := 0.000000;
    aMat_D[3,1] := 0.000000;
    aMat_C[3,2] := 0.000000;
    aMat_D[3,2] := 0.008000;
    aMat_C[3,3] := 1.000000;
    aMat_D[3,3] := 0.000000;
    aMat_C[3,4] := 0.000000;
    aMat_D[3,4] := 0.000000;
    aMat_C[3,5] := 0.000000;
    aMat_D[3,5] := 0.000000;
    aMat_C[3,6] := 0.000000;
    aMat_D[3,6] := 0.000000;
    aMat_C[3,7] := 0.000000;
    aMat_D[3,7] := 0.000000;
    aMat_C[3,8] := 0.000000;
    aMat_D[3,8] := 0.000000;
    aMat_C[4,1] := 0.000000;
    aMat_D[4,1] := 0.000000;
    aMat_C[4,2] := 0.000000;
    aMat_D[4,2] := 0.000000;
    aMat_C[4,3] := 0.000000;
    aMat_D[4,3] := 0.000000;
    aMat_C[4,4] := 1.000000;
    aMat_D[4,4] := 0.000000;
    aMat_C[4,5] := 0.000000;
    aMat_D[4,5] := 0.000000;
    aMat_C[4,6] := 0.000000;
    aMat_D[4,6] := 0.000000;
    aMat_C[4,7] := 0.000000;
    aMat_D[4,7] := 0.000000;
    aMat_C[4,8] := 0.000000;
    aMat_D[4,8] := 0.000000;
    aMat_C[5,1] := 0.000000;
    aMat_D[5,1] := 0.000000;
    aMat_C[5,2] := 0.000000;
    aMat_D[5,2] := 0.000000;
    aMat_C[5,3] := 0.000000;
    aMat_D[5,3] := 0.000000;
    aMat_C[5,4] := 0.000000;
    aMat_D[5,4] := 0.000000;
    aMat_C[5,5] := 1.000000;
    aMat_D[5,5] := 0.000000;
    aMat_C[5,6] := 0.000000;
    aMat_D[5,6] := 0.000000;
    aMat_C[5,7] := 0.000000;
    aMat_D[5,7] := 0.000000;
    aMat_C[5,8] := 0.000000;
    aMat_D[5,8] := 0.000000;
    aMat_C[6,1] := 0.000000;
    aMat_D[6,1] := 0.000000;
    aMat_C[6,2] := 0.000000;
    aMat_D[6,2] := 0.000000;
    aMat_C[6,3] := 0.000000;
    aMat_D[6,3] := 0.000000;
    aMat_C[6,4] := 0.000000;
    aMat_D[6,4] := 0.000000;
    aMat_C[6,5] := 0.000000;
    aMat_D[6,5] := 0.000000;
    aMat_C[6,6] := 1.000000;
    aMat_D[6,6] := 0.000000;
    aMat_C[6,7] := 0.000000;
    aMat_D[6,7] := 0.000000;
    aMat_C[6,8] := 0.000000;
    aMat_D[6,8] := 0.000000;
    aMat_C[7,1] := 0.000000;
    aMat_D[7,1] := 0.000000;
    aMat_C[7,2] := 0.000000;
    aMat_D[7,2] := 0.000000;
    aMat_C[7,3] := 0.000000;
    aMat_D[7,3] := 0.000000;
    aMat_C[7,4] := 0.000000;
    aMat_D[7,4] := 0.000000;
    aMat_C[7,5] := 0.000000;
    aMat_D[7,5] := 0.000000;
    aMat_C[7,6] := 0.000000;
    aMat_D[7,6] := 0.000000;
    aMat_C[7,7] := 1.000000;
    aMat_D[7,7] := 0.000000;
    aMat_C[7,8] := 0.000000;
    aMat_D[7,8] := 0.000000;
    aMat_C[8,1] := 0.000000;
    aMat_D[8,1] := 0.000000;
    aMat_C[8,2] := 0.000000;
    aMat_D[8,2] := 0.000000;
    aMat_C[8,3] := 0.000000;
    aMat_D[8,3] := 0.000000;
    aMat_C[8,4] := 0.000000;
    aMat_D[8,4] := 0.000000;
    aMat_C[8,5] := 0.000000;
    aMat_D[8,5] := 0.000000;
    aMat_C[8,6] := 0.000000;
    aMat_D[8,6] := 0.000000;
    aMat_C[8,7] := 0.000000;
    aMat_D[8,7] := 0.000000;
    aMat_C[8,8] := 1.000000;
    aMat_D[8,8] := 0.000000;

    (* ==================== 8x8 LUENBERGER OBSERVER GAIN MATRIX SS_L ==================== *)
    aMat_L[1,1] := 0.345000;
    aMat_L[1,2] := 0.018000;
    aMat_L[1,3] := 0.045000;
    aMat_L[1,4] := 0.002000;
    aMat_L[1,5] := 0.001500;
    aMat_L[1,6] := 0.000000;
    aMat_L[1,7] := 0.000000;
    aMat_L[1,8] := 0.002500;
    aMat_L[2,1] := 0.004000;
    aMat_L[2,2] := 0.420000;
    aMat_L[2,3] := 0.008000;
    aMat_L[2,4] := 0.000000;
    aMat_L[2,5] := 0.000000;
    aMat_L[2,6] := 0.000000;
    aMat_L[2,7] := 0.000000;
    aMat_L[2,8] := 0.000000;
    aMat_L[3,1] := 0.065000;
    aMat_L[3,2] := 0.012000;
    aMat_L[3,3] := 0.380000;
    aMat_L[3,4] := 0.001000;
    aMat_L[3,5] := 0.000500;
    aMat_L[3,6] := 0.000000;
    aMat_L[3,7] := 0.000000;
    aMat_L[3,8] := 0.001800;
    aMat_L[4,1] := 0.001500;
    aMat_L[4,2] := 0.000000;
    aMat_L[4,3] := 0.001000;
    aMat_L[4,4] := 0.285000;
    aMat_L[4,5] := 0.024000;
    aMat_L[4,6] := 0.000000;
    aMat_L[4,7] := 0.005000;
    aMat_L[4,8] := 0.000000;
    aMat_L[5,1] := 0.002500;
    aMat_L[5,2] := 0.000000;
    aMat_L[5,3] := 0.000800;
    aMat_L[5,4] := 0.032000;
    aMat_L[5,5] := 0.315000;
    aMat_L[5,6] := 0.008000;
    aMat_L[5,7] := 0.004000;
    aMat_L[5,8] := 0.000000;
    aMat_L[6,1] := 0.000000;
    aMat_L[6,2] := 0.000000;
    aMat_L[6,3] := 0.000000;
    aMat_L[6,4] := 0.004000;
    aMat_L[6,5] := 0.012000;
    aMat_L[6,6] := 0.365000;
    aMat_L[6,7] := 0.021000;
    aMat_L[6,8] := 0.000000;
    aMat_L[7,1] := 0.001000;
    aMat_L[7,2] := 0.000000;
    aMat_L[7,3] := 0.000000;
    aMat_L[7,4] := 0.006000;
    aMat_L[7,5] := 0.008000;
    aMat_L[7,6] := 0.019000;
    aMat_L[7,7] := 0.340000;
    aMat_L[7,8] := 0.000000;
    aMat_L[8,1] := 0.008000;
    aMat_L[8,2] := 0.000000;
    aMat_L[8,3] := 0.004000;
    aMat_L[8,4] := 0.000000;
    aMat_L[8,5] := 0.000000;
    aMat_L[8,6] := 0.000000;
    aMat_L[8,7] := 0.000000;
    aMat_L[8,8] := 0.410000;

    (* ==================== MPC WEIGHTING MATRICES Q, P, R, S & CONSTRAINTS ==================== *)
    aMPC_Q[1] := 2.4500;
    aMPC_P[1] := 5.2000;
    aMPC_R[1] := 0.6500;
    aMPC_S[1] := 1.8500;
    aMPC_U_Min[1] := -0.1500;
    aMPC_U_Max[1] := 0.8500;
    aMPC_dU_Max[1] := 0.0850;
    aMPC_U_Prev[1] := 0.0;
    aVec_X[1] := 0.0;
    aVec_U[1] := 0.0;
    aMPC_Q[2] := 1.8500;
    aMPC_P[2] := 3.9000;
    aMPC_R[2] := 0.4500;
    aMPC_S[2] := 1.4500;
    aMPC_U_Min[2] := 0.0000;
    aMPC_U_Max[2] := 250.0000;
    aMPC_dU_Max[2] := 18.5000;
    aMPC_U_Prev[2] := 0.0;
    aVec_X[2] := 0.0;
    aVec_U[2] := 0.0;
    aMPC_Q[3] := 0.7500;
    aMPC_P[3] := 1.6000;
    aMPC_R[3] := 0.3500;
    aMPC_S[3] := 1.1000;
    aMPC_U_Min[3] := 0.0000;
    aMPC_U_Max[3] := 180.0000;
    aMPC_dU_Max[3] := 12.0000;
    aMPC_U_Prev[3] := 0.0;
    aVec_X[3] := 0.0;
    aVec_U[3] := 0.0;
    aMPC_Q[4] := 4.2000;
    aMPC_P[4] := 9.4000;
    aMPC_R[4] := 0.5500;
    aMPC_S[4] := 1.6500;
    aMPC_U_Min[4] := 5.0000;
    aMPC_U_Max[4] := 195.0000;
    aMPC_dU_Max[4] := 15.0000;
    aMPC_U_Prev[4] := 0.0;
    aVec_X[4] := 0.0;
    aVec_U[4] := 0.0;
    aMPC_Q[5] := 5.8000;
    aMPC_P[5] := 12.8000;
    aMPC_R[5] := 0.8500;
    aMPC_S[5] := 2.4000;
    aMPC_U_Min[5] := -25.0000;
    aMPC_U_Max[5] := 35.0000;
    aMPC_dU_Max[5] := 3.5000;
    aMPC_U_Prev[5] := 0.0;
    aVec_X[5] := 0.0;
    aVec_U[5] := 0.0;
    aMPC_Q[6] := 8.5000;
    aMPC_P[6] := 18.5000;
    aMPC_R[6] := 0.2500;
    aMPC_S[6] := 0.8500;
    aMPC_U_Min[6] := 0.0000;
    aMPC_U_Max[6] := 8.5000;
    aMPC_dU_Max[6] := 0.8500;
    aMPC_U_Prev[6] := 0.0;
    aVec_X[6] := 0.0;
    aVec_U[6] := 0.0;
    aMPC_Q[7] := 3.1000;
    aMPC_P[7] := 6.8000;
    aMPC_R[7] := 0.3000;
    aMPC_S[7] := 1.0500;
    aMPC_U_Min[7] := -35.0000;
    aMPC_U_Max[7] := 35.0000;
    aMPC_dU_Max[7] := 4.5000;
    aMPC_U_Prev[7] := 0.0;
    aVec_X[7] := 0.0;
    aVec_U[7] := 0.0;
    aMPC_Q[8] := 1.6500;
    aMPC_P[8] := 3.5000;
    aMPC_R[8] := 0.4000;
    aMPC_S[8] := 1.2500;
    aMPC_U_Min[8] := -250.0000;
    aMPC_U_Max[8] := 350.0000;
    aMPC_dU_Max[8] := 45.0000;
    aMPC_U_Prev[8] := 0.0;
    aVec_X[8] := 0.0;
    aVec_U[8] := 0.0;

    (* Initialize N=8 Horizon Planned Control Sequence U_Plan *)
    aMPC_U_Plan[1,1] := 0.0;
    aMPC_U_Plan[1,2] := 0.0;
    aMPC_U_Plan[1,3] := 0.0;
    aMPC_U_Plan[1,4] := 0.0;
    aMPC_U_Plan[1,5] := 0.0;
    aMPC_U_Plan[1,6] := 0.0;
    aMPC_U_Plan[1,7] := 0.0;
    aMPC_U_Plan[1,8] := 0.0;
    aMPC_U_Plan[2,1] := 0.0;
    aMPC_U_Plan[2,2] := 0.0;
    aMPC_U_Plan[2,3] := 0.0;
    aMPC_U_Plan[2,4] := 0.0;
    aMPC_U_Plan[2,5] := 0.0;
    aMPC_U_Plan[2,6] := 0.0;
    aMPC_U_Plan[2,7] := 0.0;
    aMPC_U_Plan[2,8] := 0.0;
    aMPC_U_Plan[3,1] := 0.0;
    aMPC_U_Plan[3,2] := 0.0;
    aMPC_U_Plan[3,3] := 0.0;
    aMPC_U_Plan[3,4] := 0.0;
    aMPC_U_Plan[3,5] := 0.0;
    aMPC_U_Plan[3,6] := 0.0;
    aMPC_U_Plan[3,7] := 0.0;
    aMPC_U_Plan[3,8] := 0.0;
    aMPC_U_Plan[4,1] := 0.0;
    aMPC_U_Plan[4,2] := 0.0;
    aMPC_U_Plan[4,3] := 0.0;
    aMPC_U_Plan[4,4] := 0.0;
    aMPC_U_Plan[4,5] := 0.0;
    aMPC_U_Plan[4,6] := 0.0;
    aMPC_U_Plan[4,7] := 0.0;
    aMPC_U_Plan[4,8] := 0.0;
    aMPC_U_Plan[5,1] := 0.0;
    aMPC_U_Plan[5,2] := 0.0;
    aMPC_U_Plan[5,3] := 0.0;
    aMPC_U_Plan[5,4] := 0.0;
    aMPC_U_Plan[5,5] := 0.0;
    aMPC_U_Plan[5,6] := 0.0;
    aMPC_U_Plan[5,7] := 0.0;
    aMPC_U_Plan[5,8] := 0.0;
    aMPC_U_Plan[6,1] := 0.0;
    aMPC_U_Plan[6,2] := 0.0;
    aMPC_U_Plan[6,3] := 0.0;
    aMPC_U_Plan[6,4] := 0.0;
    aMPC_U_Plan[6,5] := 0.0;
    aMPC_U_Plan[6,6] := 0.0;
    aMPC_U_Plan[6,7] := 0.0;
    aMPC_U_Plan[6,8] := 0.0;
    aMPC_U_Plan[7,1] := 0.0;
    aMPC_U_Plan[7,2] := 0.0;
    aMPC_U_Plan[7,3] := 0.0;
    aMPC_U_Plan[7,4] := 0.0;
    aMPC_U_Plan[7,5] := 0.0;
    aMPC_U_Plan[7,6] := 0.0;
    aMPC_U_Plan[7,7] := 0.0;
    aMPC_U_Plan[7,8] := 0.0;
    aMPC_U_Plan[8,1] := 0.0;
    aMPC_U_Plan[8,2] := 0.0;
    aMPC_U_Plan[8,3] := 0.0;
    aMPC_U_Plan[8,4] := 0.0;
    aMPC_U_Plan[8,5] := 0.0;
    aMPC_U_Plan[8,6] := 0.0;
    aMPC_U_Plan[8,7] := 0.0;
    aMPC_U_Plan[8,8] := 0.0;

    (* ==================== 128 CAVITY CALIBRATION GAINS & THERMAL BIASES ==================== *)
    FOR i := 1 TO 128 DO
        (* Deterministic spatial parabolic manifold runner length compensation *)
        aCavity_Balance_Gain[i] := 1.0000 + (0.0005 * INT_TO_REAL(i - 64));
        aCavity_Temp_Bias_degC[i] := 0.015 * INT_TO_REAL((i MOD 16) - 8);
    END_FOR;

    (* ==================== ANSI/ISA-18.2 ALARM MATRIX INITIALIZATION (64 ALARMS) ==================== *)
    (* Alarm 01: HH Cavity Melt Overpressure [bar] *)
    Alm_Active[1] := FALSE;
    Alm_Latched[1] := FALSE;
    Alm_Acked[1] := TRUE;
    Alm_Shelved[1] := FALSE;
    Alm_OnDelayTmr_s[1] := 0.0;
    Alm_OffDelayTmr_s[1] := 0.0;
    Alm_ShelveTmr_s[1] := 0.0;
    Alm_UnackTmr_s[1] := 0.0;
    Alm_Escalated[1] := FALSE;
    Alm_Priority[1] := 4;
    Alm_TripPoint[1] := 780.0000;
    Alm_Hysteresis[1] := 15.0000;
    (* Alarm 02: HH Injection Line Hydraulic Overpressure [bar] *)
    Alm_Active[2] := FALSE;
    Alm_Latched[2] := FALSE;
    Alm_Acked[2] := TRUE;
    Alm_Shelved[2] := FALSE;
    Alm_OnDelayTmr_s[2] := 0.0;
    Alm_OffDelayTmr_s[2] := 0.0;
    Alm_ShelveTmr_s[2] := 0.0;
    Alm_UnackTmr_s[2] := 0.0;
    Alm_Escalated[2] := FALSE;
    Alm_Priority[2] := 4;
    Alm_TripPoint[2] := 220.0000;
    Alm_Hysteresis[2] := 5.0000;
    (* Alarm 03: HH Tie-Bar Toggle Tonnage Overload [kN] *)
    Alm_Active[3] := FALSE;
    Alm_Latched[3] := FALSE;
    Alm_Acked[3] := TRUE;
    Alm_Shelved[3] := FALSE;
    Alm_OnDelayTmr_s[3] := 0.0;
    Alm_OffDelayTmr_s[3] := 0.0;
    Alm_ShelveTmr_s[3] := 0.0;
    Alm_UnackTmr_s[3] := 0.0;
    Alm_Escalated[3] := FALSE;
    Alm_Priority[3] := 4;
    Alm_TripPoint[3] := 5200.0000;
    Alm_Hysteresis[3] := 50.0000;
    (* Alarm 04: HH Extruder Barrel Zone 1 Overheat [deg C] *)
    Alm_Active[4] := FALSE;
    Alm_Latched[4] := FALSE;
    Alm_Acked[4] := TRUE;
    Alm_Shelved[4] := FALSE;
    Alm_OnDelayTmr_s[4] := 0.0;
    Alm_OffDelayTmr_s[4] := 0.0;
    Alm_ShelveTmr_s[4] := 0.0;
    Alm_UnackTmr_s[4] := 0.0;
    Alm_Escalated[4] := FALSE;
    Alm_Priority[4] := 4;
    Alm_TripPoint[4] := 310.0000;
    Alm_Hysteresis[4] := 3.0000;
    (* Alarm 05: HH Extruder Barrel Zone 2 Overheat [deg C] *)
    Alm_Active[5] := FALSE;
    Alm_Latched[5] := FALSE;
    Alm_Acked[5] := TRUE;
    Alm_Shelved[5] := FALSE;
    Alm_OnDelayTmr_s[5] := 0.0;
    Alm_OffDelayTmr_s[5] := 0.0;
    Alm_ShelveTmr_s[5] := 0.0;
    Alm_UnackTmr_s[5] := 0.0;
    Alm_Escalated[5] := FALSE;
    Alm_Priority[5] := 4;
    Alm_TripPoint[5] := 315.0000;
    Alm_Hysteresis[5] := 3.0000;
    (* Alarm 06: HH Extruder Barrel Zone 3 Overheat [deg C] *)
    Alm_Active[6] := FALSE;
    Alm_Latched[6] := FALSE;
    Alm_Acked[6] := TRUE;
    Alm_Shelved[6] := FALSE;
    Alm_OnDelayTmr_s[6] := 0.0;
    Alm_OffDelayTmr_s[6] := 0.0;
    Alm_ShelveTmr_s[6] := 0.0;
    Alm_UnackTmr_s[6] := 0.0;
    Alm_Escalated[6] := FALSE;
    Alm_Priority[6] := 4;
    Alm_TripPoint[6] := 320.0000;
    Alm_Hysteresis[6] := 3.0000;
    (* Alarm 07: HH Machine Barrel Discharge Nozzle Tip Overheat [deg C] *)
    Alm_Active[7] := FALSE;
    Alm_Latched[7] := FALSE;
    Alm_Acked[7] := TRUE;
    Alm_Shelved[7] := FALSE;
    Alm_OnDelayTmr_s[7] := 0.0;
    Alm_OffDelayTmr_s[7] := 0.0;
    Alm_ShelveTmr_s[7] := 0.0;
    Alm_UnackTmr_s[7] := 0.0;
    Alm_Escalated[7] := FALSE;
    Alm_Priority[7] := 4;
    Alm_TripPoint[7] := 325.0000;
    Alm_Hysteresis[7] := 3.0000;
    (* Alarm 08: HH 128-Cavity Central Manifold Overheat [deg C] *)
    Alm_Active[8] := FALSE;
    Alm_Latched[8] := FALSE;
    Alm_Acked[8] := TRUE;
    Alm_Shelved[8] := FALSE;
    Alm_OnDelayTmr_s[8] := 0.0;
    Alm_OffDelayTmr_s[8] := 0.0;
    Alm_ShelveTmr_s[8] := 0.0;
    Alm_UnackTmr_s[8] := 0.0;
    Alm_Escalated[8] := FALSE;
    Alm_Priority[8] := 4;
    Alm_TripPoint[8] := 330.0000;
    Alm_Hysteresis[8] := 3.0000;
    (* Alarm 09: HH Take-Out Robot Vertical Axis Over-Travel [mm] *)
    Alm_Active[9] := FALSE;
    Alm_Latched[9] := FALSE;
    Alm_Acked[9] := TRUE;
    Alm_Shelved[9] := FALSE;
    Alm_OnDelayTmr_s[9] := 0.0;
    Alm_OffDelayTmr_s[9] := 0.0;
    Alm_ShelveTmr_s[9] := 0.0;
    Alm_UnackTmr_s[9] := 0.0;
    Alm_Escalated[9] := FALSE;
    Alm_Priority[9] := 4;
    Alm_TripPoint[9] := 1450.0000;
    Alm_Hysteresis[9] := 10.0000;
    (* Alarm 10: HH Mold Core Water Low Flow Rate [L/min] *)
    Alm_Active[10] := FALSE;
    Alm_Latched[10] := FALSE;
    Alm_Acked[10] := TRUE;
    Alm_Shelved[10] := FALSE;
    Alm_OnDelayTmr_s[10] := 0.0;
    Alm_OffDelayTmr_s[10] := 0.0;
    Alm_ShelveTmr_s[10] := 0.0;
    Alm_UnackTmr_s[10] := 0.0;
    Alm_Escalated[10] := FALSE;
    Alm_Priority[10] := 4;
    Alm_TripPoint[10] := 85.0000;
    Alm_Hysteresis[10] := 2.0000;
    (* Alarm 11: HH Chilled Water Supply Over-Temperature [deg C] *)
    Alm_Active[11] := FALSE;
    Alm_Latched[11] := FALSE;
    Alm_Acked[11] := TRUE;
    Alm_Shelved[11] := FALSE;
    Alm_OnDelayTmr_s[11] := 0.0;
    Alm_OffDelayTmr_s[11] := 0.0;
    Alm_ShelveTmr_s[11] := 0.0;
    Alm_UnackTmr_s[11] := 0.0;
    Alm_Escalated[11] := FALSE;
    Alm_Priority[11] := 4;
    Alm_TripPoint[11] := 16.0000;
    Alm_Hysteresis[11] := 0.5000;
    (* Alarm 12: HH Chilled Water Header Supply Overpressure [bar] *)
    Alm_Active[12] := FALSE;
    Alm_Latched[12] := FALSE;
    Alm_Acked[12] := TRUE;
    Alm_Shelved[12] := FALSE;
    Alm_OnDelayTmr_s[12] := 0.0;
    Alm_OffDelayTmr_s[12] := 0.0;
    Alm_ShelveTmr_s[12] := 0.0;
    Alm_UnackTmr_s[12] := 0.0;
    Alm_Escalated[12] := FALSE;
    Alm_Priority[12] := 4;
    Alm_TripPoint[12] := 9.5000;
    Alm_Hysteresis[12] := 0.3000;
    (* Alarm 13: HH End-of-Hold Injection Screw Cushion [mm] *)
    Alm_Active[13] := FALSE;
    Alm_Latched[13] := FALSE;
    Alm_Acked[13] := TRUE;
    Alm_Shelved[13] := FALSE;
    Alm_OnDelayTmr_s[13] := 0.0;
    Alm_OffDelayTmr_s[13] := 0.0;
    Alm_ShelveTmr_s[13] := 0.0;
    Alm_UnackTmr_s[13] := 0.0;
    Alm_Escalated[13] := FALSE;
    Alm_Priority[13] := 4;
    Alm_TripPoint[13] := 28.0000;
    Alm_Hysteresis[13] := 0.5000;
    (* Alarm 14: HH Preform Demold Skin Surface Hot Hazard [deg C] *)
    Alm_Active[14] := FALSE;
    Alm_Latched[14] := FALSE;
    Alm_Acked[14] := TRUE;
    Alm_Shelved[14] := FALSE;
    Alm_OnDelayTmr_s[14] := 0.0;
    Alm_OffDelayTmr_s[14] := 0.0;
    Alm_ShelveTmr_s[14] := 0.0;
    Alm_UnackTmr_s[14] := 0.0;
    Alm_Escalated[14] := FALSE;
    Alm_Priority[14] := 4;
    Alm_TripPoint[14] := 95.0000;
    Alm_Hysteresis[14] := 2.0000;
    (* Alarm 15: HH ISO 13849-1 Emergency Stop Trip Asserted *)
    Alm_Active[15] := FALSE;
    Alm_Latched[15] := FALSE;
    Alm_Acked[15] := TRUE;
    Alm_Shelved[15] := FALSE;
    Alm_OnDelayTmr_s[15] := 0.0;
    Alm_OffDelayTmr_s[15] := 0.0;
    Alm_ShelveTmr_s[15] := 0.0;
    Alm_UnackTmr_s[15] := 0.0;
    Alm_Escalated[15] := FALSE;
    Alm_Priority[15] := 4;
    Alm_TripPoint[15] := 1.0000;
    Alm_Hysteresis[15] := 0.0000;
    (* Alarm 16: HH Safety Gate Opened During Tonnage Lockup Trip *)
    Alm_Active[16] := FALSE;
    Alm_Latched[16] := FALSE;
    Alm_Acked[16] := TRUE;
    Alm_Shelved[16] := FALSE;
    Alm_OnDelayTmr_s[16] := 0.0;
    Alm_OffDelayTmr_s[16] := 0.0;
    Alm_ShelveTmr_s[16] := 0.0;
    Alm_UnackTmr_s[16] := 0.0;
    Alm_Escalated[16] := FALSE;
    Alm_Priority[16] := 4;
    Alm_TripPoint[16] := 1.0000;
    Alm_Hysteresis[16] := 0.0000;
    (* Alarm 17: H Cavity Melt Pressure High Warning [bar] *)
    Alm_Active[17] := FALSE;
    Alm_Latched[17] := FALSE;
    Alm_Acked[17] := TRUE;
    Alm_Shelved[17] := FALSE;
    Alm_OnDelayTmr_s[17] := 0.0;
    Alm_OffDelayTmr_s[17] := 0.0;
    Alm_ShelveTmr_s[17] := 0.0;
    Alm_UnackTmr_s[17] := 0.0;
    Alm_Escalated[17] := FALSE;
    Alm_Priority[17] := 3;
    Alm_TripPoint[17] := 720.0000;
    Alm_Hysteresis[17] := 12.0000;
    (* Alarm 18: H Injection Line Pressure High Warning [bar] *)
    Alm_Active[18] := FALSE;
    Alm_Latched[18] := FALSE;
    Alm_Acked[18] := TRUE;
    Alm_Shelved[18] := FALSE;
    Alm_OnDelayTmr_s[18] := 0.0;
    Alm_OffDelayTmr_s[18] := 0.0;
    Alm_ShelveTmr_s[18] := 0.0;
    Alm_UnackTmr_s[18] := 0.0;
    Alm_Escalated[18] := FALSE;
    Alm_Priority[18] := 3;
    Alm_TripPoint[18] := 195.0000;
    Alm_Hysteresis[18] := 4.0000;
    (* Alarm 19: H Clamping Tonnage High Warning [kN] *)
    Alm_Active[19] := FALSE;
    Alm_Latched[19] := FALSE;
    Alm_Acked[19] := TRUE;
    Alm_Shelved[19] := FALSE;
    Alm_OnDelayTmr_s[19] := 0.0;
    Alm_OffDelayTmr_s[19] := 0.0;
    Alm_ShelveTmr_s[19] := 0.0;
    Alm_UnackTmr_s[19] := 0.0;
    Alm_Escalated[19] := FALSE;
    Alm_Priority[19] := 3;
    Alm_TripPoint[19] := 5050.0000;
    Alm_Hysteresis[19] := 40.0000;
    (* Alarm 20: H Barrel Zone 1 Temperature High Warning [deg C] *)
    Alm_Active[20] := FALSE;
    Alm_Latched[20] := FALSE;
    Alm_Acked[20] := TRUE;
    Alm_Shelved[20] := FALSE;
    Alm_OnDelayTmr_s[20] := 0.0;
    Alm_OffDelayTmr_s[20] := 0.0;
    Alm_ShelveTmr_s[20] := 0.0;
    Alm_UnackTmr_s[20] := 0.0;
    Alm_Escalated[20] := FALSE;
    Alm_Priority[20] := 3;
    Alm_TripPoint[20] := 295.0000;
    Alm_Hysteresis[20] := 2.5000;
    (* Alarm 21: H Barrel Zone 2 Temperature High Warning [deg C] *)
    Alm_Active[21] := FALSE;
    Alm_Latched[21] := FALSE;
    Alm_Acked[21] := TRUE;
    Alm_Shelved[21] := FALSE;
    Alm_OnDelayTmr_s[21] := 0.0;
    Alm_OffDelayTmr_s[21] := 0.0;
    Alm_ShelveTmr_s[21] := 0.0;
    Alm_UnackTmr_s[21] := 0.0;
    Alm_Escalated[21] := FALSE;
    Alm_Priority[21] := 3;
    Alm_TripPoint[21] := 300.0000;
    Alm_Hysteresis[21] := 2.5000;
    (* Alarm 22: H Barrel Zone 3 Temperature High Warning [deg C] *)
    Alm_Active[22] := FALSE;
    Alm_Latched[22] := FALSE;
    Alm_Acked[22] := TRUE;
    Alm_Shelved[22] := FALSE;
    Alm_OnDelayTmr_s[22] := 0.0;
    Alm_OffDelayTmr_s[22] := 0.0;
    Alm_ShelveTmr_s[22] := 0.0;
    Alm_UnackTmr_s[22] := 0.0;
    Alm_Escalated[22] := FALSE;
    Alm_Priority[22] := 3;
    Alm_TripPoint[22] := 305.0000;
    Alm_Hysteresis[22] := 2.5000;
    (* Alarm 23: H Machine Nozzle Tip Temperature High Warning [deg C] *)
    Alm_Active[23] := FALSE;
    Alm_Latched[23] := FALSE;
    Alm_Acked[23] := TRUE;
    Alm_Shelved[23] := FALSE;
    Alm_OnDelayTmr_s[23] := 0.0;
    Alm_OffDelayTmr_s[23] := 0.0;
    Alm_ShelveTmr_s[23] := 0.0;
    Alm_UnackTmr_s[23] := 0.0;
    Alm_Escalated[23] := FALSE;
    Alm_Priority[23] := 3;
    Alm_TripPoint[23] := 310.0000;
    Alm_Hysteresis[23] := 2.5000;
    (* Alarm 24: H Central Manifold Temperature High Warning [deg C] *)
    Alm_Active[24] := FALSE;
    Alm_Latched[24] := FALSE;
    Alm_Acked[24] := TRUE;
    Alm_Shelved[24] := FALSE;
    Alm_OnDelayTmr_s[24] := 0.0;
    Alm_OffDelayTmr_s[24] := 0.0;
    Alm_ShelveTmr_s[24] := 0.0;
    Alm_UnackTmr_s[24] := 0.0;
    Alm_Escalated[24] := FALSE;
    Alm_Priority[24] := 3;
    Alm_TripPoint[24] := 315.0000;
    Alm_Hysteresis[24] := 2.5000;
    (* Alarm 25: H Take-Out Robot Y Entry Approach Warning [mm] *)
    Alm_Active[25] := FALSE;
    Alm_Latched[25] := FALSE;
    Alm_Acked[25] := TRUE;
    Alm_Shelved[25] := FALSE;
    Alm_OnDelayTmr_s[25] := 0.0;
    Alm_OffDelayTmr_s[25] := 0.0;
    Alm_ShelveTmr_s[25] := 0.0;
    Alm_UnackTmr_s[25] := 0.0;
    Alm_Escalated[25] := FALSE;
    Alm_Priority[25] := 3;
    Alm_TripPoint[25] := 1420.0000;
    Alm_Hysteresis[25] := 8.0000;
    (* Alarm 26: H Chilled Water Supply Temperature High Warning [deg C] *)
    Alm_Active[26] := FALSE;
    Alm_Latched[26] := FALSE;
    Alm_Acked[26] := TRUE;
    Alm_Shelved[26] := FALSE;
    Alm_OnDelayTmr_s[26] := 0.0;
    Alm_OffDelayTmr_s[26] := 0.0;
    Alm_ShelveTmr_s[26] := 0.0;
    Alm_UnackTmr_s[26] := 0.0;
    Alm_Escalated[26] := FALSE;
    Alm_Priority[26] := 3;
    Alm_TripPoint[26] := 12.0000;
    Alm_Hysteresis[26] := 0.4000;
    (* Alarm 27: H Chilled Water Header Pressure High Warning [bar] *)
    Alm_Active[27] := FALSE;
    Alm_Latched[27] := FALSE;
    Alm_Acked[27] := TRUE;
    Alm_Shelved[27] := FALSE;
    Alm_OnDelayTmr_s[27] := 0.0;
    Alm_OffDelayTmr_s[27] := 0.0;
    Alm_ShelveTmr_s[27] := 0.0;
    Alm_UnackTmr_s[27] := 0.0;
    Alm_Escalated[27] := FALSE;
    Alm_Priority[27] := 3;
    Alm_TripPoint[27] := 8.0000;
    Alm_Hysteresis[27] := 0.2000;
    (* Alarm 28: H Injection Screw Cushion High Warning [mm] *)
    Alm_Active[28] := FALSE;
    Alm_Latched[28] := FALSE;
    Alm_Acked[28] := TRUE;
    Alm_Shelved[28] := FALSE;
    Alm_OnDelayTmr_s[28] := 0.0;
    Alm_OffDelayTmr_s[28] := 0.0;
    Alm_ShelveTmr_s[28] := 0.0;
    Alm_UnackTmr_s[28] := 0.0;
    Alm_Escalated[28] := FALSE;
    Alm_Priority[28] := 3;
    Alm_TripPoint[28] := 22.0000;
    Alm_Hysteresis[28] := 0.4000;
    (* Alarm 29: H Mold Total Cycle Time Prolonged Warning [s] *)
    Alm_Active[29] := FALSE;
    Alm_Latched[29] := FALSE;
    Alm_Acked[29] := TRUE;
    Alm_Shelved[29] := FALSE;
    Alm_OnDelayTmr_s[29] := 0.0;
    Alm_OffDelayTmr_s[29] := 0.0;
    Alm_ShelveTmr_s[29] := 0.0;
    Alm_UnackTmr_s[29] := 0.0;
    Alm_Escalated[29] := FALSE;
    Alm_Priority[29] := 3;
    Alm_TripPoint[29] := 7.8000;
    Alm_Hysteresis[29] := 0.1000;
    (* Alarm 30: H Plasticizing Backpressure High Warning [bar] *)
    Alm_Active[30] := FALSE;
    Alm_Latched[30] := FALSE;
    Alm_Acked[30] := TRUE;
    Alm_Shelved[30] := FALSE;
    Alm_OnDelayTmr_s[30] := 0.0;
    Alm_OffDelayTmr_s[30] := 0.0;
    Alm_ShelveTmr_s[30] := 0.0;
    Alm_UnackTmr_s[30] := 0.0;
    Alm_Escalated[30] := FALSE;
    Alm_Priority[30] := 3;
    Alm_TripPoint[30] := 185.0000;
    Alm_Hysteresis[30] := 3.0000;
    (* Alarm 31: H Screw Plasticizing Recovery RPM High Warning [rpm] *)
    Alm_Active[31] := FALSE;
    Alm_Latched[31] := FALSE;
    Alm_Acked[31] := TRUE;
    Alm_Shelved[31] := FALSE;
    Alm_OnDelayTmr_s[31] := 0.0;
    Alm_OffDelayTmr_s[31] := 0.0;
    Alm_ShelveTmr_s[31] := 0.0;
    Alm_UnackTmr_s[31] := 0.0;
    Alm_Escalated[31] := FALSE;
    Alm_Priority[31] := 3;
    Alm_TripPoint[31] := 165.0000;
    Alm_Hysteresis[31] := 3.0000;
    (* Alarm 32: H Dynamic Estimated Preform Weight High Warning [g] *)
    Alm_Active[32] := FALSE;
    Alm_Latched[32] := FALSE;
    Alm_Acked[32] := TRUE;
    Alm_Shelved[32] := FALSE;
    Alm_OnDelayTmr_s[32] := 0.0;
    Alm_OffDelayTmr_s[32] := 0.0;
    Alm_ShelveTmr_s[32] := 0.0;
    Alm_UnackTmr_s[32] := 0.0;
    Alm_Escalated[32] := FALSE;
    Alm_Priority[32] := 3;
    Alm_TripPoint[32] := 28.5000;
    Alm_Hysteresis[32] := 0.2000;
    (* Alarm 33: L Cavity Melt Pressure Low Warning [bar] *)
    Alm_Active[33] := FALSE;
    Alm_Latched[33] := FALSE;
    Alm_Acked[33] := TRUE;
    Alm_Shelved[33] := FALSE;
    Alm_OnDelayTmr_s[33] := 0.0;
    Alm_OffDelayTmr_s[33] := 0.0;
    Alm_ShelveTmr_s[33] := 0.0;
    Alm_UnackTmr_s[33] := 0.0;
    Alm_Escalated[33] := FALSE;
    Alm_Priority[33] := 2;
    Alm_TripPoint[33] := 520.0000;
    Alm_Hysteresis[33] := 12.0000;
    (* Alarm 34: L Injection Line Pressure Low Warning [bar] *)
    Alm_Active[34] := FALSE;
    Alm_Latched[34] := FALSE;
    Alm_Acked[34] := TRUE;
    Alm_Shelved[34] := FALSE;
    Alm_OnDelayTmr_s[34] := 0.0;
    Alm_OffDelayTmr_s[34] := 0.0;
    Alm_ShelveTmr_s[34] := 0.0;
    Alm_UnackTmr_s[34] := 0.0;
    Alm_Escalated[34] := FALSE;
    Alm_Priority[34] := 2;
    Alm_TripPoint[34] := 140.0000;
    Alm_Hysteresis[34] := 4.0000;
    (* Alarm 35: L Clamping Tonnage Low Warning [kN] *)
    Alm_Active[35] := FALSE;
    Alm_Latched[35] := FALSE;
    Alm_Acked[35] := TRUE;
    Alm_Shelved[35] := FALSE;
    Alm_OnDelayTmr_s[35] := 0.0;
    Alm_OffDelayTmr_s[35] := 0.0;
    Alm_ShelveTmr_s[35] := 0.0;
    Alm_UnackTmr_s[35] := 0.0;
    Alm_Escalated[35] := FALSE;
    Alm_Priority[35] := 2;
    Alm_TripPoint[35] := 4800.0000;
    Alm_Hysteresis[35] := 40.0000;
    (* Alarm 36: L Barrel Zone 1 Temperature Low Warning [deg C] *)
    Alm_Active[36] := FALSE;
    Alm_Latched[36] := FALSE;
    Alm_Acked[36] := TRUE;
    Alm_Shelved[36] := FALSE;
    Alm_OnDelayTmr_s[36] := 0.0;
    Alm_OffDelayTmr_s[36] := 0.0;
    Alm_ShelveTmr_s[36] := 0.0;
    Alm_UnackTmr_s[36] := 0.0;
    Alm_Escalated[36] := FALSE;
    Alm_Priority[36] := 2;
    Alm_TripPoint[36] := 260.0000;
    Alm_Hysteresis[36] := 2.5000;
    (* Alarm 37: L Barrel Zone 2 Temperature Low Warning [deg C] *)
    Alm_Active[37] := FALSE;
    Alm_Latched[37] := FALSE;
    Alm_Acked[37] := TRUE;
    Alm_Shelved[37] := FALSE;
    Alm_OnDelayTmr_s[37] := 0.0;
    Alm_OffDelayTmr_s[37] := 0.0;
    Alm_ShelveTmr_s[37] := 0.0;
    Alm_UnackTmr_s[37] := 0.0;
    Alm_Escalated[37] := FALSE;
    Alm_Priority[37] := 2;
    Alm_TripPoint[37] := 265.0000;
    Alm_Hysteresis[37] := 2.5000;
    (* Alarm 38: L Barrel Zone 3 Temperature Low Warning [deg C] *)
    Alm_Active[38] := FALSE;
    Alm_Latched[38] := FALSE;
    Alm_Acked[38] := TRUE;
    Alm_Shelved[38] := FALSE;
    Alm_OnDelayTmr_s[38] := 0.0;
    Alm_OffDelayTmr_s[38] := 0.0;
    Alm_ShelveTmr_s[38] := 0.0;
    Alm_UnackTmr_s[38] := 0.0;
    Alm_Escalated[38] := FALSE;
    Alm_Priority[38] := 2;
    Alm_TripPoint[38] := 270.0000;
    Alm_Hysteresis[38] := 2.5000;
    (* Alarm 39: L Machine Nozzle Tip Temperature Low Warning [deg C] *)
    Alm_Active[39] := FALSE;
    Alm_Latched[39] := FALSE;
    Alm_Acked[39] := TRUE;
    Alm_Shelved[39] := FALSE;
    Alm_OnDelayTmr_s[39] := 0.0;
    Alm_OffDelayTmr_s[39] := 0.0;
    Alm_ShelveTmr_s[39] := 0.0;
    Alm_UnackTmr_s[39] := 0.0;
    Alm_Escalated[39] := FALSE;
    Alm_Priority[39] := 2;
    Alm_TripPoint[39] := 275.0000;
    Alm_Hysteresis[39] := 2.5000;
    (* Alarm 40: L Central Manifold Temperature Low Warning [deg C] *)
    Alm_Active[40] := FALSE;
    Alm_Latched[40] := FALSE;
    Alm_Acked[40] := TRUE;
    Alm_Shelved[40] := FALSE;
    Alm_OnDelayTmr_s[40] := 0.0;
    Alm_OffDelayTmr_s[40] := 0.0;
    Alm_ShelveTmr_s[40] := 0.0;
    Alm_UnackTmr_s[40] := 0.0;
    Alm_Escalated[40] := FALSE;
    Alm_Priority[40] := 2;
    Alm_TripPoint[40] := 280.0000;
    Alm_Hysteresis[40] := 2.5000;
    (* Alarm 41: L Chilled Water Supply Temperature Low Warning [deg C] *)
    Alm_Active[41] := FALSE;
    Alm_Latched[41] := FALSE;
    Alm_Acked[41] := TRUE;
    Alm_Shelved[41] := FALSE;
    Alm_OnDelayTmr_s[41] := 0.0;
    Alm_OffDelayTmr_s[41] := 0.0;
    Alm_ShelveTmr_s[41] := 0.0;
    Alm_UnackTmr_s[41] := 0.0;
    Alm_Escalated[41] := FALSE;
    Alm_Priority[41] := 2;
    Alm_TripPoint[41] := 6.0000;
    Alm_Hysteresis[41] := 0.4000;
    (* Alarm 42: L Chilled Water Header Pressure Low Warning [bar] *)
    Alm_Active[42] := FALSE;
    Alm_Latched[42] := FALSE;
    Alm_Acked[42] := TRUE;
    Alm_Shelved[42] := FALSE;
    Alm_OnDelayTmr_s[42] := 0.0;
    Alm_OffDelayTmr_s[42] := 0.0;
    Alm_ShelveTmr_s[42] := 0.0;
    Alm_UnackTmr_s[42] := 0.0;
    Alm_Escalated[42] := FALSE;
    Alm_Priority[42] := 2;
    Alm_TripPoint[42] := 4.5000;
    Alm_Hysteresis[42] := 0.2000;
    (* Alarm 43: L Injection Screw Cushion Low Warning [mm] *)
    Alm_Active[43] := FALSE;
    Alm_Latched[43] := FALSE;
    Alm_Acked[43] := TRUE;
    Alm_Shelved[43] := FALSE;
    Alm_OnDelayTmr_s[43] := 0.0;
    Alm_OffDelayTmr_s[43] := 0.0;
    Alm_ShelveTmr_s[43] := 0.0;
    Alm_UnackTmr_s[43] := 0.0;
    Alm_Escalated[43] := FALSE;
    Alm_Priority[43] := 2;
    Alm_TripPoint[43] := 6.0000;
    Alm_Hysteresis[43] := 0.3000;
    (* Alarm 44: L Mold Total Cycle Time Abnormally Fast Warning [s] *)
    Alm_Active[44] := FALSE;
    Alm_Latched[44] := FALSE;
    Alm_Acked[44] := TRUE;
    Alm_Shelved[44] := FALSE;
    Alm_OnDelayTmr_s[44] := 0.0;
    Alm_OffDelayTmr_s[44] := 0.0;
    Alm_ShelveTmr_s[44] := 0.0;
    Alm_UnackTmr_s[44] := 0.0;
    Alm_Escalated[44] := FALSE;
    Alm_Priority[44] := 2;
    Alm_TripPoint[44] := 6.1000;
    Alm_Hysteresis[44] := 0.1000;
    (* Alarm 45: L Plasticizing Backpressure Low Warning [bar] *)
    Alm_Active[45] := FALSE;
    Alm_Latched[45] := FALSE;
    Alm_Acked[45] := TRUE;
    Alm_Shelved[45] := FALSE;
    Alm_OnDelayTmr_s[45] := 0.0;
    Alm_OffDelayTmr_s[45] := 0.0;
    Alm_ShelveTmr_s[45] := 0.0;
    Alm_UnackTmr_s[45] := 0.0;
    Alm_Escalated[45] := FALSE;
    Alm_Priority[45] := 2;
    Alm_TripPoint[45] := 80.0000;
    Alm_Hysteresis[45] := 2.5000;
    (* Alarm 46: L Screw Recovery Rotational RPM Low Warning [rpm] *)
    Alm_Active[46] := FALSE;
    Alm_Latched[46] := FALSE;
    Alm_Acked[46] := TRUE;
    Alm_Shelved[46] := FALSE;
    Alm_OnDelayTmr_s[46] := 0.0;
    Alm_OffDelayTmr_s[46] := 0.0;
    Alm_ShelveTmr_s[46] := 0.0;
    Alm_UnackTmr_s[46] := 0.0;
    Alm_Escalated[46] := FALSE;
    Alm_Priority[46] := 2;
    Alm_TripPoint[46] := 90.0000;
    Alm_Hysteresis[46] := 2.5000;
    (* Alarm 47: L Take-Out Plate Vacuum Holding Level Warning [bar] *)
    Alm_Active[47] := FALSE;
    Alm_Latched[47] := FALSE;
    Alm_Acked[47] := TRUE;
    Alm_Shelved[47] := FALSE;
    Alm_OnDelayTmr_s[47] := 0.0;
    Alm_OffDelayTmr_s[47] := 0.0;
    Alm_ShelveTmr_s[47] := 0.0;
    Alm_UnackTmr_s[47] := 0.0;
    Alm_Escalated[47] := FALSE;
    Alm_Priority[47] := 2;
    Alm_TripPoint[47] := -0.5500;
    Alm_Hysteresis[47] := 0.0300;
    (* Alarm 48: L Dynamic Estimated Preform Weight Low Warning [g] *)
    Alm_Active[48] := FALSE;
    Alm_Latched[48] := FALSE;
    Alm_Acked[48] := TRUE;
    Alm_Shelved[48] := FALSE;
    Alm_OnDelayTmr_s[48] := 0.0;
    Alm_OffDelayTmr_s[48] := 0.0;
    Alm_ShelveTmr_s[48] := 0.0;
    Alm_UnackTmr_s[48] := 0.0;
    Alm_Escalated[48] := FALSE;
    Alm_Priority[48] := 2;
    Alm_TripPoint[48] := 26.2000;
    Alm_Hysteresis[48] := 0.2000;
    (* Alarm 49: LL Cavity Melt Under-Pressure Short Shot Trip [bar] *)
    Alm_Active[49] := FALSE;
    Alm_Latched[49] := FALSE;
    Alm_Acked[49] := TRUE;
    Alm_Shelved[49] := FALSE;
    Alm_OnDelayTmr_s[49] := 0.0;
    Alm_OffDelayTmr_s[49] := 0.0;
    Alm_ShelveTmr_s[49] := 0.0;
    Alm_UnackTmr_s[49] := 0.0;
    Alm_Escalated[49] := FALSE;
    Alm_Priority[49] := 4;
    Alm_TripPoint[49] := 420.0000;
    Alm_Hysteresis[49] := 15.0000;
    (* Alarm 50: LL Injection Hydraulic Line Under-Pressure Trip [bar] *)
    Alm_Active[50] := FALSE;
    Alm_Latched[50] := FALSE;
    Alm_Acked[50] := TRUE;
    Alm_Shelved[50] := FALSE;
    Alm_OnDelayTmr_s[50] := 0.0;
    Alm_OffDelayTmr_s[50] := 0.0;
    Alm_ShelveTmr_s[50] := 0.0;
    Alm_UnackTmr_s[50] := 0.0;
    Alm_Escalated[50] := FALSE;
    Alm_Priority[50] := 4;
    Alm_TripPoint[50] := 110.0000;
    Alm_Hysteresis[50] := 5.0000;
    (* Alarm 51: LL Clamping Tonnage Loss of Lockup Trip [kN] *)
    Alm_Active[51] := FALSE;
    Alm_Latched[51] := FALSE;
    Alm_Acked[51] := TRUE;
    Alm_Shelved[51] := FALSE;
    Alm_OnDelayTmr_s[51] := 0.0;
    Alm_OffDelayTmr_s[51] := 0.0;
    Alm_ShelveTmr_s[51] := 0.0;
    Alm_UnackTmr_s[51] := 0.0;
    Alm_Escalated[51] := FALSE;
    Alm_Priority[51] := 4;
    Alm_TripPoint[51] := 4400.0000;
    Alm_Hysteresis[51] := 50.0000;
    (* Alarm 52: LL Extruder Barrel Zone 1 Under-Temp Cold Screw Lock [deg C] *)
    Alm_Active[52] := FALSE;
    Alm_Latched[52] := FALSE;
    Alm_Acked[52] := TRUE;
    Alm_Shelved[52] := FALSE;
    Alm_OnDelayTmr_s[52] := 0.0;
    Alm_OffDelayTmr_s[52] := 0.0;
    Alm_ShelveTmr_s[52] := 0.0;
    Alm_UnackTmr_s[52] := 0.0;
    Alm_Escalated[52] := FALSE;
    Alm_Priority[52] := 4;
    Alm_TripPoint[52] := 240.0000;
    Alm_Hysteresis[52] := 3.0000;
    (* Alarm 53: LL Extruder Barrel Zone 2 Under-Temp Cold Screw Lock [deg C] *)
    Alm_Active[53] := FALSE;
    Alm_Latched[53] := FALSE;
    Alm_Acked[53] := TRUE;
    Alm_Shelved[53] := FALSE;
    Alm_OnDelayTmr_s[53] := 0.0;
    Alm_OffDelayTmr_s[53] := 0.0;
    Alm_ShelveTmr_s[53] := 0.0;
    Alm_UnackTmr_s[53] := 0.0;
    Alm_Escalated[53] := FALSE;
    Alm_Priority[53] := 4;
    Alm_TripPoint[53] := 245.0000;
    Alm_Hysteresis[53] := 3.0000;
    (* Alarm 54: LL Extruder Barrel Zone 3 Under-Temp Cold Screw Lock [deg C] *)
    Alm_Active[54] := FALSE;
    Alm_Latched[54] := FALSE;
    Alm_Acked[54] := TRUE;
    Alm_Shelved[54] := FALSE;
    Alm_OnDelayTmr_s[54] := 0.0;
    Alm_OffDelayTmr_s[54] := 0.0;
    Alm_ShelveTmr_s[54] := 0.0;
    Alm_UnackTmr_s[54] := 0.0;
    Alm_Escalated[54] := FALSE;
    Alm_Priority[54] := 4;
    Alm_TripPoint[54] := 250.0000;
    Alm_Hysteresis[54] := 3.0000;
    (* Alarm 55: LL Machine Nozzle Tip Gate Freeze Hazard Trip [deg C] *)
    Alm_Active[55] := FALSE;
    Alm_Latched[55] := FALSE;
    Alm_Acked[55] := TRUE;
    Alm_Shelved[55] := FALSE;
    Alm_OnDelayTmr_s[55] := 0.0;
    Alm_OffDelayTmr_s[55] := 0.0;
    Alm_ShelveTmr_s[55] := 0.0;
    Alm_UnackTmr_s[55] := 0.0;
    Alm_Escalated[55] := FALSE;
    Alm_Priority[55] := 4;
    Alm_TripPoint[55] := 255.0000;
    Alm_Hysteresis[55] := 3.0000;
    (* Alarm 56: LL Central Manifold Thermal Deficit Trip [deg C] *)
    Alm_Active[56] := FALSE;
    Alm_Latched[56] := FALSE;
    Alm_Acked[56] := TRUE;
    Alm_Shelved[56] := FALSE;
    Alm_OnDelayTmr_s[56] := 0.0;
    Alm_OffDelayTmr_s[56] := 0.0;
    Alm_ShelveTmr_s[56] := 0.0;
    Alm_UnackTmr_s[56] := 0.0;
    Alm_Escalated[56] := FALSE;
    Alm_Priority[56] := 4;
    Alm_TripPoint[56] := 260.0000;
    Alm_Hysteresis[56] := 3.0000;
    (* Alarm 57: LL Mold Chilled Water Complete Loss of Flow [L/min] *)
    Alm_Active[57] := FALSE;
    Alm_Latched[57] := FALSE;
    Alm_Acked[57] := TRUE;
    Alm_Shelved[57] := FALSE;
    Alm_OnDelayTmr_s[57] := 0.0;
    Alm_OffDelayTmr_s[57] := 0.0;
    Alm_ShelveTmr_s[57] := 0.0;
    Alm_UnackTmr_s[57] := 0.0;
    Alm_Escalated[57] := FALSE;
    Alm_Priority[57] := 4;
    Alm_TripPoint[57] := 60.0000;
    Alm_Hysteresis[57] := 2.0000;
    (* Alarm 58: LL Chilled Water Supply Freezing Hazard [deg C] *)
    Alm_Active[58] := FALSE;
    Alm_Latched[58] := FALSE;
    Alm_Acked[58] := TRUE;
    Alm_Shelved[58] := FALSE;
    Alm_OnDelayTmr_s[58] := 0.0;
    Alm_OffDelayTmr_s[58] := 0.0;
    Alm_ShelveTmr_s[58] := 0.0;
    Alm_UnackTmr_s[58] := 0.0;
    Alm_Escalated[58] := FALSE;
    Alm_Priority[58] := 4;
    Alm_TripPoint[58] := 3.0000;
    Alm_Hysteresis[58] := 0.5000;
    (* Alarm 59: LL Chilled Water Header Complete Depressurization [bar] *)
    Alm_Active[59] := FALSE;
    Alm_Latched[59] := FALSE;
    Alm_Acked[59] := TRUE;
    Alm_Shelved[59] := FALSE;
    Alm_OnDelayTmr_s[59] := 0.0;
    Alm_OffDelayTmr_s[59] := 0.0;
    Alm_ShelveTmr_s[59] := 0.0;
    Alm_UnackTmr_s[59] := 0.0;
    Alm_Escalated[59] := FALSE;
    Alm_Priority[59] := 4;
    Alm_TripPoint[59] := 3.0000;
    Alm_Hysteresis[59] := 0.2000;
    (* Alarm 60: LL Injection Screw Cushion Zero Bottom-Out Hazard [mm] *)
    Alm_Active[60] := FALSE;
    Alm_Latched[60] := FALSE;
    Alm_Acked[60] := TRUE;
    Alm_Shelved[60] := FALSE;
    Alm_OnDelayTmr_s[60] := 0.0;
    Alm_OffDelayTmr_s[60] := 0.0;
    Alm_ShelveTmr_s[60] := 0.0;
    Alm_UnackTmr_s[60] := 0.0;
    Alm_Escalated[60] := FALSE;
    Alm_Priority[60] := 4;
    Alm_TripPoint[60] := 1.5000;
    Alm_Hysteresis[60] := 0.2000;
    (* Alarm 61: LL Take-Out Robot Vacuum Drop Part Loss In Mold [bar] *)
    Alm_Active[61] := FALSE;
    Alm_Latched[61] := FALSE;
    Alm_Acked[61] := TRUE;
    Alm_Shelved[61] := FALSE;
    Alm_OnDelayTmr_s[61] := 0.0;
    Alm_OffDelayTmr_s[61] := 0.0;
    Alm_ShelveTmr_s[61] := 0.0;
    Alm_UnackTmr_s[61] := 0.0;
    Alm_Escalated[61] := FALSE;
    Alm_Priority[61] := 4;
    Alm_TripPoint[61] := -0.3500;
    Alm_Hysteresis[61] := 0.0300;
    (* Alarm 62: LL Post-Mold Cool-Jet Internal Blowpin Depressurization [bar] *)
    Alm_Active[62] := FALSE;
    Alm_Latched[62] := FALSE;
    Alm_Acked[62] := TRUE;
    Alm_Shelved[62] := FALSE;
    Alm_OnDelayTmr_s[62] := 0.0;
    Alm_OffDelayTmr_s[62] := 0.0;
    Alm_ShelveTmr_s[62] := 0.0;
    Alm_UnackTmr_s[62] := 0.0;
    Alm_Escalated[62] := FALSE;
    Alm_Priority[62] := 3;
    Alm_TripPoint[62] := 3.5000;
    Alm_Hysteresis[62] := 0.2000;
    (* Alarm 63: LL Moving Platen Safety Window Demold Discordance Trip *)
    Alm_Active[63] := FALSE;
    Alm_Latched[63] := FALSE;
    Alm_Acked[63] := TRUE;
    Alm_Shelved[63] := FALSE;
    Alm_OnDelayTmr_s[63] := 0.0;
    Alm_OffDelayTmr_s[63] := 0.0;
    Alm_ShelveTmr_s[63] := 0.0;
    Alm_UnackTmr_s[63] := 0.0;
    Alm_Escalated[63] := FALSE;
    Alm_Priority[63] := 4;
    Alm_TripPoint[63] := 1.0000;
    Alm_Hysteresis[63] := 0.0000;
    (* Alarm 64: LL Hydraulic / Servo Dump Valve Safe Position Disagree Trip *)
    Alm_Active[64] := FALSE;
    Alm_Latched[64] := FALSE;
    Alm_Acked[64] := TRUE;
    Alm_Shelved[64] := FALSE;
    Alm_OnDelayTmr_s[64] := 0.0;
    Alm_OffDelayTmr_s[64] := 0.0;
    Alm_ShelveTmr_s[64] := 0.0;
    Alm_UnackTmr_s[64] := 0.0;
    Alm_Escalated[64] := FALSE;
    Alm_Priority[64] := 4;
    Alm_TripPoint[64] := 1.0000;
    Alm_Hysteresis[64] := 0.0000;

    (* ==================== ROLLING 50-SHOT SPC BASELINE INITIALIZATION ==================== *)
    FOR i := 1 TO 50 DO
        SPC_Buf_PeakCavPress[i] := 620.0 + (0.12 * INT_TO_REAL((i MOD 9) - 4));
        SPC_Buf_Cushion[i] := 12.50 + (0.015 * INT_TO_REAL((i MOD 7) - 3));
        SPC_Buf_CycleTime[i] := 6.850 + (0.008 * INT_TO_REAL((i MOD 5) - 2));
        SPC_Buf_PreformTemp[i] := 68.50 + (0.15 * INT_TO_REAL((i MOD 11) - 5));
        SPC_Buf_PartWeight[i] := 27.45 + (0.010 * INT_TO_REAL((i MOD 8) - 4));
    END_FOR;
    iSPC_Head := 1;
    bSPC_Buffer_Full := TRUE;

    InitDone := TRUE; (* First-scan initialization complete *)
END_IF;

(* =================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* =================================================================================================== *)
(* --------------------------------------------------------------------------------------------------- *)
(* Triad 1: 128-Cavity Pilot Melt Pressure Transducer Triad [bar] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Hardware Fault & Physical Domain Range Check [bar] *)
TMR_CavPress_ChValid[1] := (NOT bTMR_CavPress_ChA_Fault) AND (rTMR_CavPress_ChA_bar >= 0.0) AND (rTMR_CavPress_ChA_bar <= 1200.0);
TMR_CavPress_ChValid[2] := (NOT bTMR_CavPress_ChB_Fault) AND (rTMR_CavPress_ChB_bar >= 0.0) AND (rTMR_CavPress_ChB_bar <= 1200.0);
TMR_CavPress_ChValid[3] := (NOT bTMR_CavPress_ChC_Fault) AND (rTMR_CavPress_ChC_bar >= 0.0) AND (rTMR_CavPress_ChC_bar <= 1200.0);

(* Step 1.2: Pair-Wise Channel Discrepancy Debounce Timers *)
IF TMR_CavPress_ChValid[1] AND TMR_CavPress_ChValid[2] THEN
    IF ABS(rTMR_CavPress_ChA_bar - rTMR_CavPress_ChB_bar) > 35.0 THEN
        TMR_CavPress_DiscTmr_AB := TMR_CavPress_DiscTmr_AB + dt_s;
    ELSE
        TMR_CavPress_DiscTmr_AB := MAX(0.0, TMR_CavPress_DiscTmr_AB - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_CavPress_DiscTmr_AB := 0.0;
END_IF;

IF TMR_CavPress_ChValid[2] AND TMR_CavPress_ChValid[3] THEN
    IF ABS(rTMR_CavPress_ChB_bar - rTMR_CavPress_ChC_bar) > 35.0 THEN
        TMR_CavPress_DiscTmr_BC := TMR_CavPress_DiscTmr_BC + dt_s;
    ELSE
        TMR_CavPress_DiscTmr_BC := MAX(0.0, TMR_CavPress_DiscTmr_BC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_CavPress_DiscTmr_BC := 0.0;
END_IF;

IF TMR_CavPress_ChValid[1] AND TMR_CavPress_ChValid[3] THEN
    IF ABS(rTMR_CavPress_ChA_bar - rTMR_CavPress_ChC_bar) > 35.0 THEN
        TMR_CavPress_DiscTmr_AC := TMR_CavPress_DiscTmr_AC + dt_s;
    ELSE
        TMR_CavPress_DiscTmr_AC := MAX(0.0, TMR_CavPress_DiscTmr_AC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_CavPress_DiscTmr_AC := 0.0;
END_IF;

(* Step 1.3: Asymmetric Single-Channel Outlier Isolation *)
IF (TMR_CavPress_DiscTmr_AB >= 0.050) AND (TMR_CavPress_DiscTmr_AC >= 0.050) AND (TMR_CavPress_DiscTmr_BC < 0.050) THEN
    TMR_CavPress_ChDiscrep[1] := TRUE;  (* Channel A Discordant Outlier *)
    TMR_CavPress_ChValid[1] := FALSE;
ELSIF (TMR_CavPress_DiscTmr_AB >= 0.050) AND (TMR_CavPress_DiscTmr_BC >= 0.050) AND (TMR_CavPress_DiscTmr_AC < 0.050) THEN
    TMR_CavPress_ChDiscrep[2] := TRUE;  (* Channel B Discordant Outlier *)
    TMR_CavPress_ChValid[2] := FALSE;
ELSIF (TMR_CavPress_DiscTmr_AC >= 0.050) AND (TMR_CavPress_DiscTmr_BC >= 0.050) AND (TMR_CavPress_DiscTmr_AB < 0.050) THEN
    TMR_CavPress_ChDiscrep[3] := TRUE;  (* Channel C Discordant Outlier *)
    TMR_CavPress_ChValid[3] := FALSE;
ELSE
    IF (TMR_CavPress_DiscTmr_AB < 0.005) AND (TMR_CavPress_DiscTmr_BC < 0.005) AND (TMR_CavPress_DiscTmr_AC < 0.005) THEN
        TMR_CavPress_ChDiscrep[1] := FALSE;
        TMR_CavPress_ChDiscrep[2] := FALSE;
        TMR_CavPress_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Bumpless Degradation Logic & Median Selection *)
IF TMR_CavPress_ChValid[1] AND TMR_CavPress_ChValid[2] AND TMR_CavPress_ChValid[3] THEN
    (* Nominal 2oo3 TMR Mode: Select Middle Median Value *)
    TMR_CavPress_Mode := 3;
    TMR_CavPress_DegradedAlarm := FALSE;
    TMR_CavPress_AllFailAlarm := FALSE;
    IF ((rTMR_CavPress_ChA_bar >= rTMR_CavPress_ChB_bar) AND (rTMR_CavPress_ChA_bar <= rTMR_CavPress_ChC_bar)) OR ((rTMR_CavPress_ChA_bar >= rTMR_CavPress_ChC_bar) AND (rTMR_CavPress_ChA_bar <= rTMR_CavPress_ChB_bar)) THEN
        rCavPress_Voted_bar := rTMR_CavPress_ChA_bar;
    ELSIF ((rTMR_CavPress_ChB_bar >= rTMR_CavPress_ChA_bar) AND (rTMR_CavPress_ChB_bar <= rTMR_CavPress_ChC_bar)) OR ((rTMR_CavPress_ChB_bar >= rTMR_CavPress_ChC_bar) AND (rTMR_CavPress_ChB_bar <= rTMR_CavPress_ChA_bar)) THEN
        rCavPress_Voted_bar := rTMR_CavPress_ChB_bar;
    ELSE
        rCavPress_Voted_bar := rTMR_CavPress_ChC_bar;
    END_IF;
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
    TMR_CavPress_BumplessBias := 0.0;
ELSIF TMR_CavPress_ChValid[1] AND TMR_CavPress_ChValid[2] THEN
    (* Degraded 2oo2 Mode: Average Channels A & B *)
    TMR_CavPress_Mode := 2;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := FALSE;
    rCavPress_Voted_bar := 0.50 * (rTMR_CavPress_ChA_bar + rTMR_CavPress_ChB_bar);
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
ELSIF TMR_CavPress_ChValid[2] AND TMR_CavPress_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels B & C *)
    TMR_CavPress_Mode := 2;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := FALSE;
    rCavPress_Voted_bar := 0.50 * (rTMR_CavPress_ChB_bar + rTMR_CavPress_ChC_bar);
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
ELSIF TMR_CavPress_ChValid[1] AND TMR_CavPress_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels A & C *)
    TMR_CavPress_Mode := 2;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := FALSE;
    rCavPress_Voted_bar := 0.50 * (rTMR_CavPress_ChA_bar + rTMR_CavPress_ChC_bar);
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
ELSIF TMR_CavPress_ChValid[1] THEN
    (* Degraded 1oo1 Mode: Single Channel A *)
    TMR_CavPress_Mode := 1;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := FALSE;
    rCavPress_Voted_bar := rTMR_CavPress_ChA_bar;
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
ELSIF TMR_CavPress_ChValid[2] THEN
    (* Degraded 1oo1 Mode: Single Channel B *)
    TMR_CavPress_Mode := 1;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := FALSE;
    rCavPress_Voted_bar := rTMR_CavPress_ChB_bar;
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
ELSIF TMR_CavPress_ChValid[3] THEN
    (* Degraded 1oo1 Mode: Single Channel C *)
    TMR_CavPress_Mode := 1;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := FALSE;
    rCavPress_Voted_bar := rTMR_CavPress_ChC_bar;
    TMR_CavPress_LastGood := rCavPress_Voted_bar;
ELSE
    (* Complete Failure Mode 0oo0: Hold Last Valid Reading & Trip *)
    TMR_CavPress_Mode := 0;
    TMR_CavPress_DegradedAlarm := TRUE;
    TMR_CavPress_AllFailAlarm := TRUE;
    IF TMR_CavPress_LastGood > 0.0 THEN
        rCavPress_Voted_bar := TMR_CavPress_LastGood;
    ELSE
        rCavPress_Voted_bar := 600.0;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* Triad 2: Injection Servo-Hydraulic Line Pressure Transducer Triad [bar] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Hardware Fault & Physical Domain Range Check [bar] *)
TMR_InjPress_ChValid[1] := (NOT bTMR_InjPress_ChA_Fault) AND (rTMR_InjPress_ChA_bar >= 0.0) AND (rTMR_InjPress_ChA_bar <= 350.0);
TMR_InjPress_ChValid[2] := (NOT bTMR_InjPress_ChB_Fault) AND (rTMR_InjPress_ChB_bar >= 0.0) AND (rTMR_InjPress_ChB_bar <= 350.0);
TMR_InjPress_ChValid[3] := (NOT bTMR_InjPress_ChC_Fault) AND (rTMR_InjPress_ChC_bar >= 0.0) AND (rTMR_InjPress_ChC_bar <= 350.0);

(* Step 1.2: Pair-Wise Channel Discrepancy Debounce Timers *)
IF TMR_InjPress_ChValid[1] AND TMR_InjPress_ChValid[2] THEN
    IF ABS(rTMR_InjPress_ChA_bar - rTMR_InjPress_ChB_bar) > 12.0 THEN
        TMR_InjPress_DiscTmr_AB := TMR_InjPress_DiscTmr_AB + dt_s;
    ELSE
        TMR_InjPress_DiscTmr_AB := MAX(0.0, TMR_InjPress_DiscTmr_AB - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_InjPress_DiscTmr_AB := 0.0;
END_IF;

IF TMR_InjPress_ChValid[2] AND TMR_InjPress_ChValid[3] THEN
    IF ABS(rTMR_InjPress_ChB_bar - rTMR_InjPress_ChC_bar) > 12.0 THEN
        TMR_InjPress_DiscTmr_BC := TMR_InjPress_DiscTmr_BC + dt_s;
    ELSE
        TMR_InjPress_DiscTmr_BC := MAX(0.0, TMR_InjPress_DiscTmr_BC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_InjPress_DiscTmr_BC := 0.0;
END_IF;

IF TMR_InjPress_ChValid[1] AND TMR_InjPress_ChValid[3] THEN
    IF ABS(rTMR_InjPress_ChA_bar - rTMR_InjPress_ChC_bar) > 12.0 THEN
        TMR_InjPress_DiscTmr_AC := TMR_InjPress_DiscTmr_AC + dt_s;
    ELSE
        TMR_InjPress_DiscTmr_AC := MAX(0.0, TMR_InjPress_DiscTmr_AC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_InjPress_DiscTmr_AC := 0.0;
END_IF;

(* Step 1.3: Asymmetric Single-Channel Outlier Isolation *)
IF (TMR_InjPress_DiscTmr_AB >= 0.040) AND (TMR_InjPress_DiscTmr_AC >= 0.040) AND (TMR_InjPress_DiscTmr_BC < 0.040) THEN
    TMR_InjPress_ChDiscrep[1] := TRUE;  (* Channel A Discordant Outlier *)
    TMR_InjPress_ChValid[1] := FALSE;
ELSIF (TMR_InjPress_DiscTmr_AB >= 0.040) AND (TMR_InjPress_DiscTmr_BC >= 0.040) AND (TMR_InjPress_DiscTmr_AC < 0.040) THEN
    TMR_InjPress_ChDiscrep[2] := TRUE;  (* Channel B Discordant Outlier *)
    TMR_InjPress_ChValid[2] := FALSE;
ELSIF (TMR_InjPress_DiscTmr_AC >= 0.040) AND (TMR_InjPress_DiscTmr_BC >= 0.040) AND (TMR_InjPress_DiscTmr_AB < 0.040) THEN
    TMR_InjPress_ChDiscrep[3] := TRUE;  (* Channel C Discordant Outlier *)
    TMR_InjPress_ChValid[3] := FALSE;
ELSE
    IF (TMR_InjPress_DiscTmr_AB < 0.005) AND (TMR_InjPress_DiscTmr_BC < 0.005) AND (TMR_InjPress_DiscTmr_AC < 0.005) THEN
        TMR_InjPress_ChDiscrep[1] := FALSE;
        TMR_InjPress_ChDiscrep[2] := FALSE;
        TMR_InjPress_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Bumpless Degradation Logic & Median Selection *)
IF TMR_InjPress_ChValid[1] AND TMR_InjPress_ChValid[2] AND TMR_InjPress_ChValid[3] THEN
    (* Nominal 2oo3 TMR Mode: Select Middle Median Value *)
    TMR_InjPress_Mode := 3;
    TMR_InjPress_DegradedAlarm := FALSE;
    TMR_InjPress_AllFailAlarm := FALSE;
    IF ((rTMR_InjPress_ChA_bar >= rTMR_InjPress_ChB_bar) AND (rTMR_InjPress_ChA_bar <= rTMR_InjPress_ChC_bar)) OR ((rTMR_InjPress_ChA_bar >= rTMR_InjPress_ChC_bar) AND (rTMR_InjPress_ChA_bar <= rTMR_InjPress_ChB_bar)) THEN
        rInjPress_Voted_bar := rTMR_InjPress_ChA_bar;
    ELSIF ((rTMR_InjPress_ChB_bar >= rTMR_InjPress_ChA_bar) AND (rTMR_InjPress_ChB_bar <= rTMR_InjPress_ChC_bar)) OR ((rTMR_InjPress_ChB_bar >= rTMR_InjPress_ChC_bar) AND (rTMR_InjPress_ChB_bar <= rTMR_InjPress_ChA_bar)) THEN
        rInjPress_Voted_bar := rTMR_InjPress_ChB_bar;
    ELSE
        rInjPress_Voted_bar := rTMR_InjPress_ChC_bar;
    END_IF;
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
    TMR_InjPress_BumplessBias := 0.0;
ELSIF TMR_InjPress_ChValid[1] AND TMR_InjPress_ChValid[2] THEN
    (* Degraded 2oo2 Mode: Average Channels A & B *)
    TMR_InjPress_Mode := 2;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := FALSE;
    rInjPress_Voted_bar := 0.50 * (rTMR_InjPress_ChA_bar + rTMR_InjPress_ChB_bar);
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
ELSIF TMR_InjPress_ChValid[2] AND TMR_InjPress_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels B & C *)
    TMR_InjPress_Mode := 2;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := FALSE;
    rInjPress_Voted_bar := 0.50 * (rTMR_InjPress_ChB_bar + rTMR_InjPress_ChC_bar);
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
ELSIF TMR_InjPress_ChValid[1] AND TMR_InjPress_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels A & C *)
    TMR_InjPress_Mode := 2;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := FALSE;
    rInjPress_Voted_bar := 0.50 * (rTMR_InjPress_ChA_bar + rTMR_InjPress_ChC_bar);
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
ELSIF TMR_InjPress_ChValid[1] THEN
    (* Degraded 1oo1 Mode: Single Channel A *)
    TMR_InjPress_Mode := 1;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := FALSE;
    rInjPress_Voted_bar := rTMR_InjPress_ChA_bar;
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
ELSIF TMR_InjPress_ChValid[2] THEN
    (* Degraded 1oo1 Mode: Single Channel B *)
    TMR_InjPress_Mode := 1;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := FALSE;
    rInjPress_Voted_bar := rTMR_InjPress_ChB_bar;
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
ELSIF TMR_InjPress_ChValid[3] THEN
    (* Degraded 1oo1 Mode: Single Channel C *)
    TMR_InjPress_Mode := 1;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := FALSE;
    rInjPress_Voted_bar := rTMR_InjPress_ChC_bar;
    TMR_InjPress_LastGood := rInjPress_Voted_bar;
ELSE
    (* Complete Failure Mode 0oo0: Hold Last Valid Reading & Trip *)
    TMR_InjPress_Mode := 0;
    TMR_InjPress_DegradedAlarm := TRUE;
    TMR_InjPress_AllFailAlarm := TRUE;
    IF TMR_InjPress_LastGood > 0.0 THEN
        rInjPress_Voted_bar := TMR_InjPress_LastGood;
    ELSE
        rInjPress_Voted_bar := 160.0;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* Triad 3: Multi-Axis Take-Out Robot Vertical Entry Axis Encoder Triad [mm] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Hardware Fault & Physical Domain Range Check [mm] *)
TMR_RobotY_ChValid[1] := (NOT bTMR_RobotY_ChA_Fault) AND (rTMR_RobotY_ChA_mm >= -10.0) AND (rTMR_RobotY_ChA_mm <= 1600.0);
TMR_RobotY_ChValid[2] := (NOT bTMR_RobotY_ChB_Fault) AND (rTMR_RobotY_ChB_mm >= -10.0) AND (rTMR_RobotY_ChB_mm <= 1600.0);
TMR_RobotY_ChValid[3] := (NOT bTMR_RobotY_ChC_Fault) AND (rTMR_RobotY_ChC_mm >= -10.0) AND (rTMR_RobotY_ChC_mm <= 1600.0);

(* Step 1.2: Pair-Wise Channel Discrepancy Debounce Timers *)
IF TMR_RobotY_ChValid[1] AND TMR_RobotY_ChValid[2] THEN
    IF ABS(rTMR_RobotY_ChA_mm - rTMR_RobotY_ChB_mm) > 8.0 THEN
        TMR_RobotY_DiscTmr_AB := TMR_RobotY_DiscTmr_AB + dt_s;
    ELSE
        TMR_RobotY_DiscTmr_AB := MAX(0.0, TMR_RobotY_DiscTmr_AB - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_RobotY_DiscTmr_AB := 0.0;
END_IF;

IF TMR_RobotY_ChValid[2] AND TMR_RobotY_ChValid[3] THEN
    IF ABS(rTMR_RobotY_ChB_mm - rTMR_RobotY_ChC_mm) > 8.0 THEN
        TMR_RobotY_DiscTmr_BC := TMR_RobotY_DiscTmr_BC + dt_s;
    ELSE
        TMR_RobotY_DiscTmr_BC := MAX(0.0, TMR_RobotY_DiscTmr_BC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_RobotY_DiscTmr_BC := 0.0;
END_IF;

IF TMR_RobotY_ChValid[1] AND TMR_RobotY_ChValid[3] THEN
    IF ABS(rTMR_RobotY_ChA_mm - rTMR_RobotY_ChC_mm) > 8.0 THEN
        TMR_RobotY_DiscTmr_AC := TMR_RobotY_DiscTmr_AC + dt_s;
    ELSE
        TMR_RobotY_DiscTmr_AC := MAX(0.0, TMR_RobotY_DiscTmr_AC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_RobotY_DiscTmr_AC := 0.0;
END_IF;

(* Step 1.3: Asymmetric Single-Channel Outlier Isolation *)
IF (TMR_RobotY_DiscTmr_AB >= 0.030) AND (TMR_RobotY_DiscTmr_AC >= 0.030) AND (TMR_RobotY_DiscTmr_BC < 0.030) THEN
    TMR_RobotY_ChDiscrep[1] := TRUE;  (* Channel A Discordant Outlier *)
    TMR_RobotY_ChValid[1] := FALSE;
ELSIF (TMR_RobotY_DiscTmr_AB >= 0.030) AND (TMR_RobotY_DiscTmr_BC >= 0.030) AND (TMR_RobotY_DiscTmr_AC < 0.030) THEN
    TMR_RobotY_ChDiscrep[2] := TRUE;  (* Channel B Discordant Outlier *)
    TMR_RobotY_ChValid[2] := FALSE;
ELSIF (TMR_RobotY_DiscTmr_AC >= 0.030) AND (TMR_RobotY_DiscTmr_BC >= 0.030) AND (TMR_RobotY_DiscTmr_AB < 0.030) THEN
    TMR_RobotY_ChDiscrep[3] := TRUE;  (* Channel C Discordant Outlier *)
    TMR_RobotY_ChValid[3] := FALSE;
ELSE
    IF (TMR_RobotY_DiscTmr_AB < 0.005) AND (TMR_RobotY_DiscTmr_BC < 0.005) AND (TMR_RobotY_DiscTmr_AC < 0.005) THEN
        TMR_RobotY_ChDiscrep[1] := FALSE;
        TMR_RobotY_ChDiscrep[2] := FALSE;
        TMR_RobotY_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Bumpless Degradation Logic & Median Selection *)
IF TMR_RobotY_ChValid[1] AND TMR_RobotY_ChValid[2] AND TMR_RobotY_ChValid[3] THEN
    (* Nominal 2oo3 TMR Mode: Select Middle Median Value *)
    TMR_RobotY_Mode := 3;
    TMR_RobotY_DegradedAlarm := FALSE;
    TMR_RobotY_AllFailAlarm := FALSE;
    IF ((rTMR_RobotY_ChA_mm >= rTMR_RobotY_ChB_mm) AND (rTMR_RobotY_ChA_mm <= rTMR_RobotY_ChC_mm)) OR ((rTMR_RobotY_ChA_mm >= rTMR_RobotY_ChC_mm) AND (rTMR_RobotY_ChA_mm <= rTMR_RobotY_ChB_mm)) THEN
        rRobotY_Voted_mm := rTMR_RobotY_ChA_mm;
    ELSIF ((rTMR_RobotY_ChB_mm >= rTMR_RobotY_ChA_mm) AND (rTMR_RobotY_ChB_mm <= rTMR_RobotY_ChC_mm)) OR ((rTMR_RobotY_ChB_mm >= rTMR_RobotY_ChC_mm) AND (rTMR_RobotY_ChB_mm <= rTMR_RobotY_ChA_mm)) THEN
        rRobotY_Voted_mm := rTMR_RobotY_ChB_mm;
    ELSE
        rRobotY_Voted_mm := rTMR_RobotY_ChC_mm;
    END_IF;
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
    TMR_RobotY_BumplessBias := 0.0;
ELSIF TMR_RobotY_ChValid[1] AND TMR_RobotY_ChValid[2] THEN
    (* Degraded 2oo2 Mode: Average Channels A & B *)
    TMR_RobotY_Mode := 2;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := FALSE;
    rRobotY_Voted_mm := 0.50 * (rTMR_RobotY_ChA_mm + rTMR_RobotY_ChB_mm);
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
ELSIF TMR_RobotY_ChValid[2] AND TMR_RobotY_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels B & C *)
    TMR_RobotY_Mode := 2;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := FALSE;
    rRobotY_Voted_mm := 0.50 * (rTMR_RobotY_ChB_mm + rTMR_RobotY_ChC_mm);
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
ELSIF TMR_RobotY_ChValid[1] AND TMR_RobotY_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels A & C *)
    TMR_RobotY_Mode := 2;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := FALSE;
    rRobotY_Voted_mm := 0.50 * (rTMR_RobotY_ChA_mm + rTMR_RobotY_ChC_mm);
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
ELSIF TMR_RobotY_ChValid[1] THEN
    (* Degraded 1oo1 Mode: Single Channel A *)
    TMR_RobotY_Mode := 1;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := FALSE;
    rRobotY_Voted_mm := rTMR_RobotY_ChA_mm;
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
ELSIF TMR_RobotY_ChValid[2] THEN
    (* Degraded 1oo1 Mode: Single Channel B *)
    TMR_RobotY_Mode := 1;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := FALSE;
    rRobotY_Voted_mm := rTMR_RobotY_ChB_mm;
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
ELSIF TMR_RobotY_ChValid[3] THEN
    (* Degraded 1oo1 Mode: Single Channel C *)
    TMR_RobotY_Mode := 1;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := FALSE;
    rRobotY_Voted_mm := rTMR_RobotY_ChC_mm;
    TMR_RobotY_LastGood := rRobotY_Voted_mm;
ELSE
    (* Complete Failure Mode 0oo0: Hold Last Valid Reading & Trip *)
    TMR_RobotY_Mode := 0;
    TMR_RobotY_DegradedAlarm := TRUE;
    TMR_RobotY_AllFailAlarm := TRUE;
    IF TMR_RobotY_LastGood > -10.0 THEN
        rRobotY_Voted_mm := TMR_RobotY_LastGood;
    ELSE
        rRobotY_Voted_mm := 0.0;
    END_IF;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* Triad 4: Mold Core Chilled Water Supply Header Pressure Triad [bar] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Hardware Fault & Physical Domain Range Check [bar] *)
TMR_WaterPress_ChValid[1] := (NOT bTMR_WaterPress_ChA_Fault) AND (rTMR_WaterPress_ChA_bar >= 0.0) AND (rTMR_WaterPress_ChA_bar <= 16.0);
TMR_WaterPress_ChValid[2] := (NOT bTMR_WaterPress_ChB_Fault) AND (rTMR_WaterPress_ChB_bar >= 0.0) AND (rTMR_WaterPress_ChB_bar <= 16.0);
TMR_WaterPress_ChValid[3] := (NOT bTMR_WaterPress_ChC_Fault) AND (rTMR_WaterPress_ChC_bar >= 0.0) AND (rTMR_WaterPress_ChC_bar <= 16.0);

(* Step 1.2: Pair-Wise Channel Discrepancy Debounce Timers *)
IF TMR_WaterPress_ChValid[1] AND TMR_WaterPress_ChValid[2] THEN
    IF ABS(rTMR_WaterPress_ChA_bar - rTMR_WaterPress_ChB_bar) > 0.60 THEN
        TMR_WaterPress_DiscTmr_AB := TMR_WaterPress_DiscTmr_AB + dt_s;
    ELSE
        TMR_WaterPress_DiscTmr_AB := MAX(0.0, TMR_WaterPress_DiscTmr_AB - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_WaterPress_DiscTmr_AB := 0.0;
END_IF;

IF TMR_WaterPress_ChValid[2] AND TMR_WaterPress_ChValid[3] THEN
    IF ABS(rTMR_WaterPress_ChB_bar - rTMR_WaterPress_ChC_bar) > 0.60 THEN
        TMR_WaterPress_DiscTmr_BC := TMR_WaterPress_DiscTmr_BC + dt_s;
    ELSE
        TMR_WaterPress_DiscTmr_BC := MAX(0.0, TMR_WaterPress_DiscTmr_BC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_WaterPress_DiscTmr_BC := 0.0;
END_IF;

IF TMR_WaterPress_ChValid[1] AND TMR_WaterPress_ChValid[3] THEN
    IF ABS(rTMR_WaterPress_ChA_bar - rTMR_WaterPress_ChC_bar) > 0.60 THEN
        TMR_WaterPress_DiscTmr_AC := TMR_WaterPress_DiscTmr_AC + dt_s;
    ELSE
        TMR_WaterPress_DiscTmr_AC := MAX(0.0, TMR_WaterPress_DiscTmr_AC - (2.5 * dt_s));
    END_IF;
ELSE
    TMR_WaterPress_DiscTmr_AC := 0.0;
END_IF;

(* Step 1.3: Asymmetric Single-Channel Outlier Isolation *)
IF (TMR_WaterPress_DiscTmr_AB >= 0.150) AND (TMR_WaterPress_DiscTmr_AC >= 0.150) AND (TMR_WaterPress_DiscTmr_BC < 0.150) THEN
    TMR_WaterPress_ChDiscrep[1] := TRUE;  (* Channel A Discordant Outlier *)
    TMR_WaterPress_ChValid[1] := FALSE;
ELSIF (TMR_WaterPress_DiscTmr_AB >= 0.150) AND (TMR_WaterPress_DiscTmr_BC >= 0.150) AND (TMR_WaterPress_DiscTmr_AC < 0.150) THEN
    TMR_WaterPress_ChDiscrep[2] := TRUE;  (* Channel B Discordant Outlier *)
    TMR_WaterPress_ChValid[2] := FALSE;
ELSIF (TMR_WaterPress_DiscTmr_AC >= 0.150) AND (TMR_WaterPress_DiscTmr_BC >= 0.150) AND (TMR_WaterPress_DiscTmr_AB < 0.150) THEN
    TMR_WaterPress_ChDiscrep[3] := TRUE;  (* Channel C Discordant Outlier *)
    TMR_WaterPress_ChValid[3] := FALSE;
ELSE
    IF (TMR_WaterPress_DiscTmr_AB < 0.005) AND (TMR_WaterPress_DiscTmr_BC < 0.005) AND (TMR_WaterPress_DiscTmr_AC < 0.005) THEN
        TMR_WaterPress_ChDiscrep[1] := FALSE;
        TMR_WaterPress_ChDiscrep[2] := FALSE;
        TMR_WaterPress_ChDiscrep[3] := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Bumpless Degradation Logic & Median Selection *)
IF TMR_WaterPress_ChValid[1] AND TMR_WaterPress_ChValid[2] AND TMR_WaterPress_ChValid[3] THEN
    (* Nominal 2oo3 TMR Mode: Select Middle Median Value *)
    TMR_WaterPress_Mode := 3;
    TMR_WaterPress_DegradedAlarm := FALSE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    IF ((rTMR_WaterPress_ChA_bar >= rTMR_WaterPress_ChB_bar) AND (rTMR_WaterPress_ChA_bar <= rTMR_WaterPress_ChC_bar)) OR ((rTMR_WaterPress_ChA_bar >= rTMR_WaterPress_ChC_bar) AND (rTMR_WaterPress_ChA_bar <= rTMR_WaterPress_ChB_bar)) THEN
        rWaterPress_Voted_bar := rTMR_WaterPress_ChA_bar;
    ELSIF ((rTMR_WaterPress_ChB_bar >= rTMR_WaterPress_ChA_bar) AND (rTMR_WaterPress_ChB_bar <= rTMR_WaterPress_ChC_bar)) OR ((rTMR_WaterPress_ChB_bar >= rTMR_WaterPress_ChC_bar) AND (rTMR_WaterPress_ChB_bar <= rTMR_WaterPress_ChA_bar)) THEN
        rWaterPress_Voted_bar := rTMR_WaterPress_ChB_bar;
    ELSE
        rWaterPress_Voted_bar := rTMR_WaterPress_ChC_bar;
    END_IF;
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
    TMR_WaterPress_BumplessBias := 0.0;
ELSIF TMR_WaterPress_ChValid[1] AND TMR_WaterPress_ChValid[2] THEN
    (* Degraded 2oo2 Mode: Average Channels A & B *)
    TMR_WaterPress_Mode := 2;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    rWaterPress_Voted_bar := 0.50 * (rTMR_WaterPress_ChA_bar + rTMR_WaterPress_ChB_bar);
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
ELSIF TMR_WaterPress_ChValid[2] AND TMR_WaterPress_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels B & C *)
    TMR_WaterPress_Mode := 2;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    rWaterPress_Voted_bar := 0.50 * (rTMR_WaterPress_ChB_bar + rTMR_WaterPress_ChC_bar);
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
ELSIF TMR_WaterPress_ChValid[1] AND TMR_WaterPress_ChValid[3] THEN
    (* Degraded 2oo2 Mode: Average Channels A & C *)
    TMR_WaterPress_Mode := 2;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    rWaterPress_Voted_bar := 0.50 * (rTMR_WaterPress_ChA_bar + rTMR_WaterPress_ChC_bar);
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
ELSIF TMR_WaterPress_ChValid[1] THEN
    (* Degraded 1oo1 Mode: Single Channel A *)
    TMR_WaterPress_Mode := 1;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    rWaterPress_Voted_bar := rTMR_WaterPress_ChA_bar;
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
ELSIF TMR_WaterPress_ChValid[2] THEN
    (* Degraded 1oo1 Mode: Single Channel B *)
    TMR_WaterPress_Mode := 1;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    rWaterPress_Voted_bar := rTMR_WaterPress_ChB_bar;
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
ELSIF TMR_WaterPress_ChValid[3] THEN
    (* Degraded 1oo1 Mode: Single Channel C *)
    TMR_WaterPress_Mode := 1;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := FALSE;
    rWaterPress_Voted_bar := rTMR_WaterPress_ChC_bar;
    TMR_WaterPress_LastGood := rWaterPress_Voted_bar;
ELSE
    (* Complete Failure Mode 0oo0: Hold Last Valid Reading & Trip *)
    TMR_WaterPress_Mode := 0;
    TMR_WaterPress_DegradedAlarm := TRUE;
    TMR_WaterPress_AllFailAlarm := TRUE;
    IF TMR_WaterPress_LastGood > 0.0 THEN
        rWaterPress_Voted_bar := TMR_WaterPress_LastGood;
    ELSE
        rWaterPress_Voted_bar := 6.0;
    END_IF;
END_IF;

(* ==================== 128-CAVITY MANIFOLD PRESSURE BALANCING & FREEZE DIAGNOSTICS ==================== *)
FOR i := 1 TO 128 DO
    rTempVar := rCavPress_Voted_bar * aCavity_Balance_Gain[i];
    IF (iInjectionSubState = 2) AND (rTempVar < (rCavPress_Voted_bar * 0.72)) THEN
        (* Cavity specific short-shot hazard detected in manifold branch *)
        Alm_Active[49] := TRUE;
    END_IF;
END_FOR;

(* =================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & OBSERVER                     *)
(*          TAIT PVT EQUATION OF STATE FOR MOLTEN PET & CORE PIN CONVECTIVE HEAT FLUX                 *)
(* =================================================================================================== *)

(* Step 2.1: Map 2oo3 Voted Process Observations into Vector y_meas[k] *)
aVec_Y_Meas[1] := rCavPress_Voted_bar;               (* State 1: Cavity Melt Pressure [bar] *)
aVec_Y_Meas[2] := rScrew_Position_mm;                (* State 2: Screw Position [mm] *)
aVec_Y_Meas[3] := rInjPress_Voted_bar;               (* State 3: Injection Line Hydraulic Pressure [bar] *)
aVec_Y_Meas[4] := rMelt_Temp_Nozzle_degC;            (* State 4: Screw Nozzle Melt Pool Temperature [deg C] *)
aVec_Y_Meas[5] := rMelt_Temp_Manifold_degC;          (* State 5: Hot Runner Manifold Tip Temperature [deg C] *)
aVec_Y_Meas[6] := 0.70 * aVec_X[6] + 0.30 * (rCoolWater_ReturnTemp_degC + 45.0); (* State 6: Preform Skin Temp [deg C] *)
aVec_Y_Meas[7] := MAX(0.0, rCoolWater_ReturnTemp_degC - rCoolWater_SupplyTemp_degC); (* State 7: Core Water Delta-T [deg C] *)
aVec_Y_Meas[8] := rClamp_Tonnage_kN;                 (* State 8: Clamping Tie-Bar Toggle Force [kN] *)

(* Step 2.2: Map Previous Actuator Commands into Vector u[k] *)
aVec_U[1] := aMPC_U_Prev[1];                         (* u1: Injection Ram Forward Velocity [m/s] *)
aVec_U[2] := aMPC_U_Prev[2];                         (* u2: Pack/Hold Hydraulic Pressure Command [bar] *)
aVec_U[3] := aMPC_U_Prev[3];                         (* u3: Screw Recovery Rotational Speed [rpm] *)
aVec_U[4] := aMPC_U_Prev[4];                         (* u4: Screw Recovery Dynamic Backpressure [bar] *)
aVec_U[5] := aMPC_U_Prev[5];                         (* u5: Hot Runner Manifold Heating Duty Trim [%] *)
aVec_U[6] := aMPC_U_Prev[6];                         (* u6: Post-Mold Cool-Jet Air Blow Pressure [bar] *)
aVec_U[7] := aMPC_U_Prev[7];                         (* u7: Core Water Temperature Balancing Valve [%] *)
aVec_U[8] := aMPC_U_Prev[8];                         (* u8: Toggle Clamp Servo Locking Torque Bias [kN] *)

(* Step 2.3: Unrolled Output Prediction y_hat[k] = C*x[k] + D*u[k] *)
aVec_Y_Hat[1] := (aMat_C[1,1] * aVec_X[1]) + (aMat_C[1,2] * aVec_X[2]) + (aMat_C[1,3] * aVec_X[3]) + (aMat_C[1,4] * aVec_X[4]) + (aMat_C[1,5] * aVec_X[5]) + (aMat_C[1,6] * aVec_X[6]) + (aMat_C[1,7] * aVec_X[7]) + (aMat_C[1,8] * aVec_X[8]) + (aMat_D[1,1] * aVec_U[1]) + (aMat_D[1,2] * aVec_U[2]) + (aMat_D[1,3] * aVec_U[3]) + (aMat_D[1,4] * aVec_U[4]) + (aMat_D[1,5] * aVec_U[5]) + (aMat_D[1,6] * aVec_U[6]) + (aMat_D[1,7] * aVec_U[7]) + (aMat_D[1,8] * aVec_U[8]);
aVec_Innov[1] := aVec_Y_Meas[1] - aVec_Y_Hat[1];
aVec_Y_Hat[2] := (aMat_C[2,1] * aVec_X[1]) + (aMat_C[2,2] * aVec_X[2]) + (aMat_C[2,3] * aVec_X[3]) + (aMat_C[2,4] * aVec_X[4]) + (aMat_C[2,5] * aVec_X[5]) + (aMat_C[2,6] * aVec_X[6]) + (aMat_C[2,7] * aVec_X[7]) + (aMat_C[2,8] * aVec_X[8]) + (aMat_D[2,1] * aVec_U[1]) + (aMat_D[2,2] * aVec_U[2]) + (aMat_D[2,3] * aVec_U[3]) + (aMat_D[2,4] * aVec_U[4]) + (aMat_D[2,5] * aVec_U[5]) + (aMat_D[2,6] * aVec_U[6]) + (aMat_D[2,7] * aVec_U[7]) + (aMat_D[2,8] * aVec_U[8]);
aVec_Innov[2] := aVec_Y_Meas[2] - aVec_Y_Hat[2];
aVec_Y_Hat[3] := (aMat_C[3,1] * aVec_X[1]) + (aMat_C[3,2] * aVec_X[2]) + (aMat_C[3,3] * aVec_X[3]) + (aMat_C[3,4] * aVec_X[4]) + (aMat_C[3,5] * aVec_X[5]) + (aMat_C[3,6] * aVec_X[6]) + (aMat_C[3,7] * aVec_X[7]) + (aMat_C[3,8] * aVec_X[8]) + (aMat_D[3,1] * aVec_U[1]) + (aMat_D[3,2] * aVec_U[2]) + (aMat_D[3,3] * aVec_U[3]) + (aMat_D[3,4] * aVec_U[4]) + (aMat_D[3,5] * aVec_U[5]) + (aMat_D[3,6] * aVec_U[6]) + (aMat_D[3,7] * aVec_U[7]) + (aMat_D[3,8] * aVec_U[8]);
aVec_Innov[3] := aVec_Y_Meas[3] - aVec_Y_Hat[3];
aVec_Y_Hat[4] := (aMat_C[4,1] * aVec_X[1]) + (aMat_C[4,2] * aVec_X[2]) + (aMat_C[4,3] * aVec_X[3]) + (aMat_C[4,4] * aVec_X[4]) + (aMat_C[4,5] * aVec_X[5]) + (aMat_C[4,6] * aVec_X[6]) + (aMat_C[4,7] * aVec_X[7]) + (aMat_C[4,8] * aVec_X[8]) + (aMat_D[4,1] * aVec_U[1]) + (aMat_D[4,2] * aVec_U[2]) + (aMat_D[4,3] * aVec_U[3]) + (aMat_D[4,4] * aVec_U[4]) + (aMat_D[4,5] * aVec_U[5]) + (aMat_D[4,6] * aVec_U[6]) + (aMat_D[4,7] * aVec_U[7]) + (aMat_D[4,8] * aVec_U[8]);
aVec_Innov[4] := aVec_Y_Meas[4] - aVec_Y_Hat[4];
aVec_Y_Hat[5] := (aMat_C[5,1] * aVec_X[1]) + (aMat_C[5,2] * aVec_X[2]) + (aMat_C[5,3] * aVec_X[3]) + (aMat_C[5,4] * aVec_X[4]) + (aMat_C[5,5] * aVec_X[5]) + (aMat_C[5,6] * aVec_X[6]) + (aMat_C[5,7] * aVec_X[7]) + (aMat_C[5,8] * aVec_X[8]) + (aMat_D[5,1] * aVec_U[1]) + (aMat_D[5,2] * aVec_U[2]) + (aMat_D[5,3] * aVec_U[3]) + (aMat_D[5,4] * aVec_U[4]) + (aMat_D[5,5] * aVec_U[5]) + (aMat_D[5,6] * aVec_U[6]) + (aMat_D[5,7] * aVec_U[7]) + (aMat_D[5,8] * aVec_U[8]);
aVec_Innov[5] := aVec_Y_Meas[5] - aVec_Y_Hat[5];
aVec_Y_Hat[6] := (aMat_C[6,1] * aVec_X[1]) + (aMat_C[6,2] * aVec_X[2]) + (aMat_C[6,3] * aVec_X[3]) + (aMat_C[6,4] * aVec_X[4]) + (aMat_C[6,5] * aVec_X[5]) + (aMat_C[6,6] * aVec_X[6]) + (aMat_C[6,7] * aVec_X[7]) + (aMat_C[6,8] * aVec_X[8]) + (aMat_D[6,1] * aVec_U[1]) + (aMat_D[6,2] * aVec_U[2]) + (aMat_D[6,3] * aVec_U[3]) + (aMat_D[6,4] * aVec_U[4]) + (aMat_D[6,5] * aVec_U[5]) + (aMat_D[6,6] * aVec_U[6]) + (aMat_D[6,7] * aVec_U[7]) + (aMat_D[6,8] * aVec_U[8]);
aVec_Innov[6] := aVec_Y_Meas[6] - aVec_Y_Hat[6];
aVec_Y_Hat[7] := (aMat_C[7,1] * aVec_X[1]) + (aMat_C[7,2] * aVec_X[2]) + (aMat_C[7,3] * aVec_X[3]) + (aMat_C[7,4] * aVec_X[4]) + (aMat_C[7,5] * aVec_X[5]) + (aMat_C[7,6] * aVec_X[6]) + (aMat_C[7,7] * aVec_X[7]) + (aMat_C[7,8] * aVec_X[8]) + (aMat_D[7,1] * aVec_U[1]) + (aMat_D[7,2] * aVec_U[2]) + (aMat_D[7,3] * aVec_U[3]) + (aMat_D[7,4] * aVec_U[4]) + (aMat_D[7,5] * aVec_U[5]) + (aMat_D[7,6] * aVec_U[6]) + (aMat_D[7,7] * aVec_U[7]) + (aMat_D[7,8] * aVec_U[8]);
aVec_Innov[7] := aVec_Y_Meas[7] - aVec_Y_Hat[7];
aVec_Y_Hat[8] := (aMat_C[8,1] * aVec_X[1]) + (aMat_C[8,2] * aVec_X[2]) + (aMat_C[8,3] * aVec_X[3]) + (aMat_C[8,4] * aVec_X[4]) + (aMat_C[8,5] * aVec_X[5]) + (aMat_C[8,6] * aVec_X[6]) + (aMat_C[8,7] * aVec_X[7]) + (aMat_C[8,8] * aVec_X[8]) + (aMat_D[8,1] * aVec_U[1]) + (aMat_D[8,2] * aVec_U[2]) + (aMat_D[8,3] * aVec_U[3]) + (aMat_D[8,4] * aVec_U[4]) + (aMat_D[8,5] * aVec_U[5]) + (aMat_D[8,6] * aVec_U[6]) + (aMat_D[8,7] * aVec_U[7]) + (aMat_D[8,8] * aVec_U[8]);
aVec_Innov[8] := aVec_Y_Meas[8] - aVec_Y_Hat[8];

(* Step 2.4: Euclidean L2 Norm of Observer Innovation Residual Vector *)
rObserverResidualNorm := SQRT((aVec_Innov[1] * aVec_Innov[1]) + (aVec_Innov[2] * aVec_Innov[2]) + (aVec_Innov[3] * aVec_Innov[3]) + (aVec_Innov[4] * aVec_Innov[4]) + (aVec_Innov[5] * aVec_Innov[5]) + (aVec_Innov[6] * aVec_Innov[6]) + (aVec_Innov[7] * aVec_Innov[7]) + (aVec_Innov[8] * aVec_Innov[8]) + 0.0001);

(* Step 2.5: Unrolled Luenberger State Propagation x[k+1] = A*x[k] + B*u[k] + L*e[k] *)
aVec_X_Next[1] := (aMat_A[1,1] * aVec_X[1]) + (aMat_A[1,2] * aVec_X[2]) + (aMat_A[1,3] * aVec_X[3]) + (aMat_A[1,4] * aVec_X[4]) + (aMat_A[1,5] * aVec_X[5]) + (aMat_A[1,6] * aVec_X[6]) + (aMat_A[1,7] * aVec_X[7]) + (aMat_A[1,8] * aVec_X[8]) + (aMat_B[1,1] * aVec_U[1]) + (aMat_B[1,2] * aVec_U[2]) + (aMat_B[1,3] * aVec_U[3]) + (aMat_B[1,4] * aVec_U[4]) + (aMat_B[1,5] * aVec_U[5]) + (aMat_B[1,6] * aVec_U[6]) + (aMat_B[1,7] * aVec_U[7]) + (aMat_B[1,8] * aVec_U[8]) + (aMat_L[1,1] * aVec_Innov[1]) + (aMat_L[1,2] * aVec_Innov[2]) + (aMat_L[1,3] * aVec_Innov[3]) + (aMat_L[1,4] * aVec_Innov[4]) + (aMat_L[1,5] * aVec_Innov[5]) + (aMat_L[1,6] * aVec_Innov[6]) + (aMat_L[1,7] * aVec_Innov[7]) + (aMat_L[1,8] * aVec_Innov[8]);
aVec_X_Next[2] := (aMat_A[2,1] * aVec_X[1]) + (aMat_A[2,2] * aVec_X[2]) + (aMat_A[2,3] * aVec_X[3]) + (aMat_A[2,4] * aVec_X[4]) + (aMat_A[2,5] * aVec_X[5]) + (aMat_A[2,6] * aVec_X[6]) + (aMat_A[2,7] * aVec_X[7]) + (aMat_A[2,8] * aVec_X[8]) + (aMat_B[2,1] * aVec_U[1]) + (aMat_B[2,2] * aVec_U[2]) + (aMat_B[2,3] * aVec_U[3]) + (aMat_B[2,4] * aVec_U[4]) + (aMat_B[2,5] * aVec_U[5]) + (aMat_B[2,6] * aVec_U[6]) + (aMat_B[2,7] * aVec_U[7]) + (aMat_B[2,8] * aVec_U[8]) + (aMat_L[2,1] * aVec_Innov[1]) + (aMat_L[2,2] * aVec_Innov[2]) + (aMat_L[2,3] * aVec_Innov[3]) + (aMat_L[2,4] * aVec_Innov[4]) + (aMat_L[2,5] * aVec_Innov[5]) + (aMat_L[2,6] * aVec_Innov[6]) + (aMat_L[2,7] * aVec_Innov[7]) + (aMat_L[2,8] * aVec_Innov[8]);
aVec_X_Next[3] := (aMat_A[3,1] * aVec_X[1]) + (aMat_A[3,2] * aVec_X[2]) + (aMat_A[3,3] * aVec_X[3]) + (aMat_A[3,4] * aVec_X[4]) + (aMat_A[3,5] * aVec_X[5]) + (aMat_A[3,6] * aVec_X[6]) + (aMat_A[3,7] * aVec_X[7]) + (aMat_A[3,8] * aVec_X[8]) + (aMat_B[3,1] * aVec_U[1]) + (aMat_B[3,2] * aVec_U[2]) + (aMat_B[3,3] * aVec_U[3]) + (aMat_B[3,4] * aVec_U[4]) + (aMat_B[3,5] * aVec_U[5]) + (aMat_B[3,6] * aVec_U[6]) + (aMat_B[3,7] * aVec_U[7]) + (aMat_B[3,8] * aVec_U[8]) + (aMat_L[3,1] * aVec_Innov[1]) + (aMat_L[3,2] * aVec_Innov[2]) + (aMat_L[3,3] * aVec_Innov[3]) + (aMat_L[3,4] * aVec_Innov[4]) + (aMat_L[3,5] * aVec_Innov[5]) + (aMat_L[3,6] * aVec_Innov[6]) + (aMat_L[3,7] * aVec_Innov[7]) + (aMat_L[3,8] * aVec_Innov[8]);
aVec_X_Next[4] := (aMat_A[4,1] * aVec_X[1]) + (aMat_A[4,2] * aVec_X[2]) + (aMat_A[4,3] * aVec_X[3]) + (aMat_A[4,4] * aVec_X[4]) + (aMat_A[4,5] * aVec_X[5]) + (aMat_A[4,6] * aVec_X[6]) + (aMat_A[4,7] * aVec_X[7]) + (aMat_A[4,8] * aVec_X[8]) + (aMat_B[4,1] * aVec_U[1]) + (aMat_B[4,2] * aVec_U[2]) + (aMat_B[4,3] * aVec_U[3]) + (aMat_B[4,4] * aVec_U[4]) + (aMat_B[4,5] * aVec_U[5]) + (aMat_B[4,6] * aVec_U[6]) + (aMat_B[4,7] * aVec_U[7]) + (aMat_B[4,8] * aVec_U[8]) + (aMat_L[4,1] * aVec_Innov[1]) + (aMat_L[4,2] * aVec_Innov[2]) + (aMat_L[4,3] * aVec_Innov[3]) + (aMat_L[4,4] * aVec_Innov[4]) + (aMat_L[4,5] * aVec_Innov[5]) + (aMat_L[4,6] * aVec_Innov[6]) + (aMat_L[4,7] * aVec_Innov[7]) + (aMat_L[4,8] * aVec_Innov[8]);
aVec_X_Next[5] := (aMat_A[5,1] * aVec_X[1]) + (aMat_A[5,2] * aVec_X[2]) + (aMat_A[5,3] * aVec_X[3]) + (aMat_A[5,4] * aVec_X[4]) + (aMat_A[5,5] * aVec_X[5]) + (aMat_A[5,6] * aVec_X[6]) + (aMat_A[5,7] * aVec_X[7]) + (aMat_A[5,8] * aVec_X[8]) + (aMat_B[5,1] * aVec_U[1]) + (aMat_B[5,2] * aVec_U[2]) + (aMat_B[5,3] * aVec_U[3]) + (aMat_B[5,4] * aVec_U[4]) + (aMat_B[5,5] * aVec_U[5]) + (aMat_B[5,6] * aVec_U[6]) + (aMat_B[5,7] * aVec_U[7]) + (aMat_B[5,8] * aVec_U[8]) + (aMat_L[5,1] * aVec_Innov[1]) + (aMat_L[5,2] * aVec_Innov[2]) + (aMat_L[5,3] * aVec_Innov[3]) + (aMat_L[5,4] * aVec_Innov[4]) + (aMat_L[5,5] * aVec_Innov[5]) + (aMat_L[5,6] * aVec_Innov[6]) + (aMat_L[5,7] * aVec_Innov[7]) + (aMat_L[5,8] * aVec_Innov[8]);
aVec_X_Next[6] := (aMat_A[6,1] * aVec_X[1]) + (aMat_A[6,2] * aVec_X[2]) + (aMat_A[6,3] * aVec_X[3]) + (aMat_A[6,4] * aVec_X[4]) + (aMat_A[6,5] * aVec_X[5]) + (aMat_A[6,6] * aVec_X[6]) + (aMat_A[6,7] * aVec_X[7]) + (aMat_A[6,8] * aVec_X[8]) + (aMat_B[6,1] * aVec_U[1]) + (aMat_B[6,2] * aVec_U[2]) + (aMat_B[6,3] * aVec_U[3]) + (aMat_B[6,4] * aVec_U[4]) + (aMat_B[6,5] * aVec_U[5]) + (aMat_B[6,6] * aVec_U[6]) + (aMat_B[6,7] * aVec_U[7]) + (aMat_B[6,8] * aVec_U[8]) + (aMat_L[6,1] * aVec_Innov[1]) + (aMat_L[6,2] * aVec_Innov[2]) + (aMat_L[6,3] * aVec_Innov[3]) + (aMat_L[6,4] * aVec_Innov[4]) + (aMat_L[6,5] * aVec_Innov[5]) + (aMat_L[6,6] * aVec_Innov[6]) + (aMat_L[6,7] * aVec_Innov[7]) + (aMat_L[6,8] * aVec_Innov[8]);
aVec_X_Next[7] := (aMat_A[7,1] * aVec_X[1]) + (aMat_A[7,2] * aVec_X[2]) + (aMat_A[7,3] * aVec_X[3]) + (aMat_A[7,4] * aVec_X[4]) + (aMat_A[7,5] * aVec_X[5]) + (aMat_A[7,6] * aVec_X[6]) + (aMat_A[7,7] * aVec_X[7]) + (aMat_A[7,8] * aVec_X[8]) + (aMat_B[7,1] * aVec_U[1]) + (aMat_B[7,2] * aVec_U[2]) + (aMat_B[7,3] * aVec_U[3]) + (aMat_B[7,4] * aVec_U[4]) + (aMat_B[7,5] * aVec_U[5]) + (aMat_B[7,6] * aVec_U[6]) + (aMat_B[7,7] * aVec_U[7]) + (aMat_B[7,8] * aVec_U[8]) + (aMat_L[7,1] * aVec_Innov[1]) + (aMat_L[7,2] * aVec_Innov[2]) + (aMat_L[7,3] * aVec_Innov[3]) + (aMat_L[7,4] * aVec_Innov[4]) + (aMat_L[7,5] * aVec_Innov[5]) + (aMat_L[7,6] * aVec_Innov[6]) + (aMat_L[7,7] * aVec_Innov[7]) + (aMat_L[7,8] * aVec_Innov[8]);
aVec_X_Next[8] := (aMat_A[8,1] * aVec_X[1]) + (aMat_A[8,2] * aVec_X[2]) + (aMat_A[8,3] * aVec_X[3]) + (aMat_A[8,4] * aVec_X[4]) + (aMat_A[8,5] * aVec_X[5]) + (aMat_A[8,6] * aVec_X[6]) + (aMat_A[8,7] * aVec_X[7]) + (aMat_A[8,8] * aVec_X[8]) + (aMat_B[8,1] * aVec_U[1]) + (aMat_B[8,2] * aVec_U[2]) + (aMat_B[8,3] * aVec_U[3]) + (aMat_B[8,4] * aVec_U[4]) + (aMat_B[8,5] * aVec_U[5]) + (aMat_B[8,6] * aVec_U[6]) + (aMat_B[8,7] * aVec_U[7]) + (aMat_B[8,8] * aVec_U[8]) + (aMat_L[8,1] * aVec_Innov[1]) + (aMat_L[8,2] * aVec_Innov[2]) + (aMat_L[8,3] * aVec_Innov[3]) + (aMat_L[8,4] * aVec_Innov[4]) + (aMat_L[8,5] * aVec_Innov[5]) + (aMat_L[8,6] * aVec_Innov[6]) + (aMat_L[8,7] * aVec_Innov[7]) + (aMat_L[8,8] * aVec_Innov[8]);

(* Step 2.6: Cyber-Physical Dynamic Bounding & Boundary Saturation *)
aVec_X[1] := LIMIT(0.0, aVec_X_Next[1], 1500.0);   (* x1: Cavity Pressure [bar] *)
aVec_X[2] := LIMIT(0.0, aVec_X_Next[2], 350.0);    (* x2: Screw Position [mm] *)
aVec_X[3] := LIMIT(0.0, aVec_X_Next[3], 400.0);    (* x3: Inj Hydraulic Line Pressure [bar] *)
aVec_X[4] := LIMIT(200.0, aVec_X_Next[4], 360.0);  (* x4: Melt Temperature [deg C] *)
aVec_X[5] := LIMIT(180.0, aVec_X_Next[5], 360.0);  (* x5: Gate Tip Temperature [deg C] *)
aVec_X[6] := LIMIT(10.0, aVec_X_Next[6], 160.0);   (* x6: Preform Skin Temperature [deg C] *)
aVec_X[7] := LIMIT(0.0, aVec_X_Next[7], 35.0);     (* x7: Water Delta-T [deg C] *)
aVec_X[8] := LIMIT(0.0, aVec_X_Next[8], 6000.0);   (* x8: Clamping Tonnage [kN] *)

rEstimated_GateMeltTemp_degC := aVec_X[5];

(* Step 2.7: First-Principles Tait PVT Equation of State for Molten PET *)
(* Specific Volume: v(T,P) = v0(T) * [1 - 0.0894 * ln(1 + P / B(T))] [cm3/g] *)
rTait_B0_bar := 2150.0 * EXP(-1.0 * rTait_B1_degC * (aVec_X[4] - 280.0));
rTait_v0_cm3_g := 0.7850 * (1.0 + 0.000720 * (aVec_X[4] - 280.0));
IF aVec_X[1] > 0.0 THEN
    rTait_v_Current := rTait_v0_cm3_g * (1.0 - (0.0894 * LN(1.0 + (aVec_X[1] / MAX(500.0, rTait_B0_bar)))));
ELSE
    rTait_v_Current := rTait_v0_cm3_g;
END_IF;
rPET_MeltDensity_g_cm3 := 1.0 / MAX(0.50, rTait_v_Current);
rEstimated_PreformWeight_g := rPreformVolume_cm3 * rPET_MeltDensity_g_cm3;

(* Step 2.8: 128-Cavity Core Pin Turbulent Water Convection Heat Flux Model *)
(* Reynolds Number: Re = (rho * v * Dh) / mu. Turbulent Threshold Re >= 4000 *)
IF rCoolWater_FlowRate_Lpm > 10.0 THEN
    (* Effective water velocity across 128 parallel core cooling bubbler annular channels [m/s] *)
    rTempVar := (rCoolWater_FlowRate_Lpm / 128.0) * 0.00001667; (* Flow per cavity [m3/s] *)
    (* Modulate core cooling valve proportionally to water temperature rise delta-T *)
    IF aVec_X[7] > 4.5 THEN
        rCoolWater_ModValveCmd_pct := MIN(100.0, 50.0 + (12.5 * (aVec_X[7] - 4.5)));
    ELSIF aVec_X[7] < 2.5 THEN
        rCoolWater_ModValveCmd_pct := MAX(15.0, 50.0 - (10.0 * (2.5 - aVec_X[7])));
    ELSE
        rCoolWater_ModValveCmd_pct := 50.0;
    END_IF;
ELSE
    rCoolWater_ModValveCmd_pct := 100.0; (* Full open on flow deficit *)
END_IF;

(* =================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME RTI-PGD                  *)
(*          STAGE-DEPENDENT MULTI-VARIABLE INJECTION & ROBOTIC COOLING TRAJECTORY TRACKING            *)
(* =================================================================================================== *)

(* Step 3.1: Synthesize 8-Step Dynamic Reference Trajectories Y_ref[k, out] Based on Sub-State *)
CASE iInjectionSubState OF
    1: (* Sub-Phase 1: Mold Close & Tonnage Build [kN] *)
        aMPC_Y_Ref[1,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[1,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[1,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[1,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[1,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[1,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[1,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[1,8] := 625.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[2,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[2,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[2,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[2,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[2,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[2,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[2,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[2,8] := 1250.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[3,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[3,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[3,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[3,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[3,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[3,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[3,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[3,8] := 1875.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[4,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[4,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[4,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[4,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[4,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[4,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[4,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[4,8] := 2500.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[5,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[5,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[5,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[5,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[5,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[5,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[5,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[5,8] := 3125.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[6,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[6,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[6,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[6,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[6,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[6,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[6,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[6,8] := 3750.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[7,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[7,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[7,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[7,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[7,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[7,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[7,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[7,8] := 4375.0; (* Clamping Tonnage Target [kN] *)
        aMPC_Y_Ref[8,1] := 0.0;    (* Cavity Pressure Ref [bar] *)
        aMPC_Y_Ref[8,2] := 245.0;  (* Screw Position Ref [mm] *)
        aMPC_Y_Ref[8,3] := 15.0;   (* Inj Line Pressure Ref [bar] *)
        aMPC_Y_Ref[8,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[8,5] := 285.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[8,6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[8,7] := 3.2;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[8,8] := 5000.0; (* Clamping Tonnage Target [kN] *)
    2: (* Sub-Phase 2: High-Speed Injection Filling [bar] *)
        aMPC_Y_Ref[1,1] := 85.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[1,2] := 220.6; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[1,3] := 23.1; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[1,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[1,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[1,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[1,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[1,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[2,1] := 170.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[2,2] := 196.2; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[2,3] := 46.2; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[2,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[2,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[2,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[2,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[2,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[3,1] := 255.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[3,2] := 171.9; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[3,3] := 69.4; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[3,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[3,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[3,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[3,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[3,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[4,1] := 340.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[4,2] := 147.5; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[4,3] := 92.5; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[4,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[4,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[4,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[4,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[4,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[5,1] := 425.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[5,2] := 123.1; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[5,3] := 115.6; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[5,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[5,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[5,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[5,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[5,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[6,1] := 510.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[6,2] := 98.8; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[6,3] := 138.8; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[6,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[6,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[6,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[6,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[6,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[7,1] := 595.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[7,2] := 74.4; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[7,3] := 161.9; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[7,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[7,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[7,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[7,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[7,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[8,1] := 680.0; (* Cavity Pressure Fill Ramp [bar] *)
        aMPC_Y_Ref[8,2] := 50.0; (* Screw Position Advance [mm] *)
        aMPC_Y_Ref[8,3] := 185.0; (* Inj Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[8,4] := 282.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[8,5] := 286.0;  (* Gate Temp Ref [deg C] *)
        aMPC_Y_Ref[8,6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)
        aMPC_Y_Ref[8,7] := 4.5;    (* Water Delta-T Ref [deg C] *)
        aMPC_Y_Ref[8,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
    3: (* Sub-Phase 3: Multi-Stage Pack & Hold Pressure Profile [bar] *)
        aMPC_Y_Ref[1,1] := 620.0 - (8.0 * 1.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[1,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[1,3] := rTarget_HoldPress_bar * 0.96; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[1,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[1,5] := 272.0 - (3.5 * 1.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[1,6] := 55.0 - (2.0 * 1.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[1,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[1,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[2,1] := 620.0 - (8.0 * 2.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[2,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[2,3] := rTarget_HoldPress_bar * 0.92; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[2,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[2,5] := 272.0 - (3.5 * 2.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[2,6] := 55.0 - (2.0 * 2.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[2,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[2,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[3,1] := 620.0 - (8.0 * 3.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[3,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[3,3] := rTarget_HoldPress_bar * 0.88; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[3,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[3,5] := 272.0 - (3.5 * 3.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[3,6] := 55.0 - (2.0 * 3.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[3,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[3,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[4,1] := 620.0 - (8.0 * 4.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[4,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[4,3] := rTarget_HoldPress_bar * 0.84; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[4,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[4,5] := 272.0 - (3.5 * 4.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[4,6] := 55.0 - (2.0 * 4.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[4,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[4,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[5,1] := 620.0 - (8.0 * 5.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[5,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[5,3] := rTarget_HoldPress_bar * 0.80; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[5,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[5,5] := 272.0 - (3.5 * 5.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[5,6] := 55.0 - (2.0 * 5.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[5,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[5,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[6,1] := 620.0 - (8.0 * 6.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[6,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[6,3] := rTarget_HoldPress_bar * 0.76; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[6,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[6,5] := 272.0 - (3.5 * 6.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[6,6] := 55.0 - (2.0 * 6.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[6,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[6,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[7,1] := 620.0 - (8.0 * 7.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[7,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[7,3] := rTarget_HoldPress_bar * 0.72; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[7,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[7,5] := 272.0 - (3.5 * 7.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[7,6] := 55.0 - (2.0 * 7.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[7,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[7,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[8,1] := 620.0 - (8.0 * 8.0); (* Cavity Pack Relaxation [bar] *)
        aMPC_Y_Ref[8,2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)
        aMPC_Y_Ref[8,3] := rTarget_HoldPress_bar * 0.68; (* Holding Hydraulic Line Pressure [bar] *)
        aMPC_Y_Ref[8,4] := 281.0;  (* Melt Temp Ref [deg C] *)
        aMPC_Y_Ref[8,5] := 272.0 - (3.5 * 8.0); (* Gate Freezing-Off Curve [deg C] *)
        aMPC_Y_Ref[8,6] := 55.0 - (2.0 * 8.0);  (* Core Solidification Skin Temp [deg C] *)
        aMPC_Y_Ref[8,7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)
        aMPC_Y_Ref[8,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
    4: (* Sub-Phase 4: Screw Recovery & Dynamic Melt Plasticizing [rpm] *)
        aMPC_Y_Ref[1,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[1,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.1250); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[1,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[1,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[1,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[1,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[1,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[1,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[2,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[2,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.2500); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[2,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[2,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[2,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[2,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[2,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[2,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[3,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[3,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.3750); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[3,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[3,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[3,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[3,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[3,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[3,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[4,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[4,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.5000); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[4,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[4,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[4,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[4,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[4,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[4,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[5,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[5,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.6250); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[5,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[5,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[5,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[5,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[5,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[5,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[6,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[6,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.7500); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[6,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[6,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[6,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[6,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[6,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[6,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[7,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[7,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 0.8750); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[7,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[7,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[7,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[7,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[7,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[7,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
        aMPC_Y_Ref[8,1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)
        aMPC_Y_Ref[8,2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * 1.0000); (* Screw Recovery Retract [mm] *)
        aMPC_Y_Ref[8,3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)
        aMPC_Y_Ref[8,4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)
        aMPC_Y_Ref[8,5] := 265.0;  (* Frozen Gate Temp [deg C] *)
        aMPC_Y_Ref[8,6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)
        aMPC_Y_Ref[8,7] := 3.8;    (* Sustained Water Delta-T [deg C] *)
        aMPC_Y_Ref[8,8] := 5000.0; (* Locked Tonnage Hold [kN] *)
    5: (* Sub-Phase 5: Mold Decompression & High-Speed Mold Opening [mm] *)
        aMPC_Y_Ref[1,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[1,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[1,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[1,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[1,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[1,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[1,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[1,8] := 4375.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[2,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[2,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[2,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[2,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[2,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[2,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[2,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[2,8] := 3750.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[3,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[3,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[3,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[3,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[3,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[3,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[3,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[3,8] := 3125.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[4,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[4,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[4,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[4,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[4,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[4,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[4,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[4,8] := 2500.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[5,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[5,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[5,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[5,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[5,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[5,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[5,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[5,8] := 1875.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[6,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[6,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[6,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[6,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[6,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[6,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[6,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[6,8] := 1250.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[7,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[7,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[7,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[7,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[7,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[7,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[7,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[7,8] := 625.0; (* Tonnage Decompression Ramp [kN] *)
        aMPC_Y_Ref[8,1] := 0.0;    (* Cavity Pressure Zero [bar] *)
        aMPC_Y_Ref[8,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[8,3] := 0.0;    (* Inj Pressure Zero [bar] *)
        aMPC_Y_Ref[8,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[8,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[8,6] := 30.0;   (* Demold Temperature [deg C] *)
        aMPC_Y_Ref[8,7] := 2.5;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[8,8] := 0.0; (* Tonnage Decompression Ramp [kN] *)
    6: (* Sub-Phase 6: Multi-Axis Take-Out Robot Fast Dive & 4-Stage Cool-Jet Blow [bar] *)
        aMPC_Y_Ref[1,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[1,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[1,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[1,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[1,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[1,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[1,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[1,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[2,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[2,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[2,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[2,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[2,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[2,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[2,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[2,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[3,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[3,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[3,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[3,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[3,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[3,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[3,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[3,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[4,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[4,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[4,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[4,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[4,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[4,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[4,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[4,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[5,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[5,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[5,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[5,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[5,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[5,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[5,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[5,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[6,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[6,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[6,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[6,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[6,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[6,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[6,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[6,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[7,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[7,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[7,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[7,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[7,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[7,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[7,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[7,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
        aMPC_Y_Ref[8,1] := 0.0;    (* Cavity Zero [bar] *)
        aMPC_Y_Ref[8,2] := 245.0;  (* Screw Dosed Position [mm] *)
        aMPC_Y_Ref[8,3] := 0.0;    (* Inj Line Zero [bar] *)
        aMPC_Y_Ref[8,4] := 282.5;  (* Melt Pool Temp [deg C] *)
        aMPC_Y_Ref[8,5] := 265.0;  (* Gate Tip Temp [deg C] *)
        aMPC_Y_Ref[8,6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)
        aMPC_Y_Ref[8,7] := 1.8;    (* Water Delta-T Idle [deg C] *)
        aMPC_Y_Ref[8,8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)
    ELSE (* Default Safe Standby Reference Trajectories *)
        aMPC_Y_Ref[1,1] := 0.0;
        aMPC_Y_Ref[1,2] := aVec_X[2];
        aMPC_Y_Ref[1,3] := 0.0;
        aMPC_Y_Ref[1,4] := 280.0;
        aMPC_Y_Ref[1,5] := 280.0;
        aMPC_Y_Ref[1,6] := 25.0;
        aMPC_Y_Ref[1,7] := 1.5;
        aMPC_Y_Ref[1,8] := 0.0;
        aMPC_Y_Ref[2,1] := 0.0;
        aMPC_Y_Ref[2,2] := aVec_X[2];
        aMPC_Y_Ref[2,3] := 0.0;
        aMPC_Y_Ref[2,4] := 280.0;
        aMPC_Y_Ref[2,5] := 280.0;
        aMPC_Y_Ref[2,6] := 25.0;
        aMPC_Y_Ref[2,7] := 1.5;
        aMPC_Y_Ref[2,8] := 0.0;
        aMPC_Y_Ref[3,1] := 0.0;
        aMPC_Y_Ref[3,2] := aVec_X[2];
        aMPC_Y_Ref[3,3] := 0.0;
        aMPC_Y_Ref[3,4] := 280.0;
        aMPC_Y_Ref[3,5] := 280.0;
        aMPC_Y_Ref[3,6] := 25.0;
        aMPC_Y_Ref[3,7] := 1.5;
        aMPC_Y_Ref[3,8] := 0.0;
        aMPC_Y_Ref[4,1] := 0.0;
        aMPC_Y_Ref[4,2] := aVec_X[2];
        aMPC_Y_Ref[4,3] := 0.0;
        aMPC_Y_Ref[4,4] := 280.0;
        aMPC_Y_Ref[4,5] := 280.0;
        aMPC_Y_Ref[4,6] := 25.0;
        aMPC_Y_Ref[4,7] := 1.5;
        aMPC_Y_Ref[4,8] := 0.0;
        aMPC_Y_Ref[5,1] := 0.0;
        aMPC_Y_Ref[5,2] := aVec_X[2];
        aMPC_Y_Ref[5,3] := 0.0;
        aMPC_Y_Ref[5,4] := 280.0;
        aMPC_Y_Ref[5,5] := 280.0;
        aMPC_Y_Ref[5,6] := 25.0;
        aMPC_Y_Ref[5,7] := 1.5;
        aMPC_Y_Ref[5,8] := 0.0;
        aMPC_Y_Ref[6,1] := 0.0;
        aMPC_Y_Ref[6,2] := aVec_X[2];
        aMPC_Y_Ref[6,3] := 0.0;
        aMPC_Y_Ref[6,4] := 280.0;
        aMPC_Y_Ref[6,5] := 280.0;
        aMPC_Y_Ref[6,6] := 25.0;
        aMPC_Y_Ref[6,7] := 1.5;
        aMPC_Y_Ref[6,8] := 0.0;
        aMPC_Y_Ref[7,1] := 0.0;
        aMPC_Y_Ref[7,2] := aVec_X[2];
        aMPC_Y_Ref[7,3] := 0.0;
        aMPC_Y_Ref[7,4] := 280.0;
        aMPC_Y_Ref[7,5] := 280.0;
        aMPC_Y_Ref[7,6] := 25.0;
        aMPC_Y_Ref[7,7] := 1.5;
        aMPC_Y_Ref[7,8] := 0.0;
        aMPC_Y_Ref[8,1] := 0.0;
        aMPC_Y_Ref[8,2] := aVec_X[2];
        aMPC_Y_Ref[8,3] := 0.0;
        aMPC_Y_Ref[8,4] := 280.0;
        aMPC_Y_Ref[8,5] := 280.0;
        aMPC_Y_Ref[8,6] := 25.0;
        aMPC_Y_Ref[8,7] := 1.5;
        aMPC_Y_Ref[8,8] := 0.0;
END_CASE;

(* Step 3.2: Warm-Start Shift of Horizon Control Sequence U_Plan *)
aMPC_X_Pred[0,1] := aVec_X[1];
aMPC_U_Plan[1,1] := aMPC_U_Plan[2,1];
aMPC_U_Plan[2,1] := aMPC_U_Plan[3,1];
aMPC_U_Plan[3,1] := aMPC_U_Plan[4,1];
aMPC_U_Plan[4,1] := aMPC_U_Plan[5,1];
aMPC_U_Plan[5,1] := aMPC_U_Plan[6,1];
aMPC_U_Plan[6,1] := aMPC_U_Plan[7,1];
aMPC_U_Plan[7,1] := aMPC_U_Plan[8,1];
aMPC_U_Plan[8,1] := aMPC_U_Plan[7,1];
aMPC_X_Pred[0,2] := aVec_X[2];
aMPC_U_Plan[1,2] := aMPC_U_Plan[2,2];
aMPC_U_Plan[2,2] := aMPC_U_Plan[3,2];
aMPC_U_Plan[3,2] := aMPC_U_Plan[4,2];
aMPC_U_Plan[4,2] := aMPC_U_Plan[5,2];
aMPC_U_Plan[5,2] := aMPC_U_Plan[6,2];
aMPC_U_Plan[6,2] := aMPC_U_Plan[7,2];
aMPC_U_Plan[7,2] := aMPC_U_Plan[8,2];
aMPC_U_Plan[8,2] := aMPC_U_Plan[7,2];
aMPC_X_Pred[0,3] := aVec_X[3];
aMPC_U_Plan[1,3] := aMPC_U_Plan[2,3];
aMPC_U_Plan[2,3] := aMPC_U_Plan[3,3];
aMPC_U_Plan[3,3] := aMPC_U_Plan[4,3];
aMPC_U_Plan[4,3] := aMPC_U_Plan[5,3];
aMPC_U_Plan[5,3] := aMPC_U_Plan[6,3];
aMPC_U_Plan[6,3] := aMPC_U_Plan[7,3];
aMPC_U_Plan[7,3] := aMPC_U_Plan[8,3];
aMPC_U_Plan[8,3] := aMPC_U_Plan[7,3];
aMPC_X_Pred[0,4] := aVec_X[4];
aMPC_U_Plan[1,4] := aMPC_U_Plan[2,4];
aMPC_U_Plan[2,4] := aMPC_U_Plan[3,4];
aMPC_U_Plan[3,4] := aMPC_U_Plan[4,4];
aMPC_U_Plan[4,4] := aMPC_U_Plan[5,4];
aMPC_U_Plan[5,4] := aMPC_U_Plan[6,4];
aMPC_U_Plan[6,4] := aMPC_U_Plan[7,4];
aMPC_U_Plan[7,4] := aMPC_U_Plan[8,4];
aMPC_U_Plan[8,4] := aMPC_U_Plan[7,4];
aMPC_X_Pred[0,5] := aVec_X[5];
aMPC_U_Plan[1,5] := aMPC_U_Plan[2,5];
aMPC_U_Plan[2,5] := aMPC_U_Plan[3,5];
aMPC_U_Plan[3,5] := aMPC_U_Plan[4,5];
aMPC_U_Plan[4,5] := aMPC_U_Plan[5,5];
aMPC_U_Plan[5,5] := aMPC_U_Plan[6,5];
aMPC_U_Plan[6,5] := aMPC_U_Plan[7,5];
aMPC_U_Plan[7,5] := aMPC_U_Plan[8,5];
aMPC_U_Plan[8,5] := aMPC_U_Plan[7,5];
aMPC_X_Pred[0,6] := aVec_X[6];
aMPC_U_Plan[1,6] := aMPC_U_Plan[2,6];
aMPC_U_Plan[2,6] := aMPC_U_Plan[3,6];
aMPC_U_Plan[3,6] := aMPC_U_Plan[4,6];
aMPC_U_Plan[4,6] := aMPC_U_Plan[5,6];
aMPC_U_Plan[5,6] := aMPC_U_Plan[6,6];
aMPC_U_Plan[6,6] := aMPC_U_Plan[7,6];
aMPC_U_Plan[7,6] := aMPC_U_Plan[8,6];
aMPC_U_Plan[8,6] := aMPC_U_Plan[7,6];
aMPC_X_Pred[0,7] := aVec_X[7];
aMPC_U_Plan[1,7] := aMPC_U_Plan[2,7];
aMPC_U_Plan[2,7] := aMPC_U_Plan[3,7];
aMPC_U_Plan[3,7] := aMPC_U_Plan[4,7];
aMPC_U_Plan[4,7] := aMPC_U_Plan[5,7];
aMPC_U_Plan[5,7] := aMPC_U_Plan[6,7];
aMPC_U_Plan[6,7] := aMPC_U_Plan[7,7];
aMPC_U_Plan[7,7] := aMPC_U_Plan[8,7];
aMPC_U_Plan[8,7] := aMPC_U_Plan[7,7];
aMPC_X_Pred[0,8] := aVec_X[8];
aMPC_U_Plan[1,8] := aMPC_U_Plan[2,8];
aMPC_U_Plan[2,8] := aMPC_U_Plan[3,8];
aMPC_U_Plan[3,8] := aMPC_U_Plan[4,8];
aMPC_U_Plan[4,8] := aMPC_U_Plan[5,8];
aMPC_U_Plan[5,8] := aMPC_U_Plan[6,8];
aMPC_U_Plan[6,8] := aMPC_U_Plan[7,8];
aMPC_U_Plan[7,8] := aMPC_U_Plan[8,8];
aMPC_U_Plan[8,8] := aMPC_U_Plan[7,8];

(* Step 3.3: Dense Unrolled N=8 Forward State Rollout & Output Prediction *)
(* --- Horizon Step k=1: State Rollout X[1] = A*X[0] + B*U[1] --- *)
aMPC_X_Pred[1,1] := (aMat_A[1,1] * aMPC_X_Pred[0,1]) + (aMat_A[1,2] * aMPC_X_Pred[0,2]) + (aMat_A[1,3] * aMPC_X_Pred[0,3]) + (aMat_A[1,4] * aMPC_X_Pred[0,4]) + (aMat_A[1,5] * aMPC_X_Pred[0,5]) + (aMat_A[1,6] * aMPC_X_Pred[0,6]) + (aMat_A[1,7] * aMPC_X_Pred[0,7]) + (aMat_A[1,8] * aMPC_X_Pred[0,8]) + (aMat_B[1,1] * aMPC_U_Plan[1,1]) + (aMat_B[1,2] * aMPC_U_Plan[1,2]) + (aMat_B[1,3] * aMPC_U_Plan[1,3]) + (aMat_B[1,4] * aMPC_U_Plan[1,4]) + (aMat_B[1,5] * aMPC_U_Plan[1,5]) + (aMat_B[1,6] * aMPC_U_Plan[1,6]) + (aMat_B[1,7] * aMPC_U_Plan[1,7]) + (aMat_B[1,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,2] := (aMat_A[2,1] * aMPC_X_Pred[0,1]) + (aMat_A[2,2] * aMPC_X_Pred[0,2]) + (aMat_A[2,3] * aMPC_X_Pred[0,3]) + (aMat_A[2,4] * aMPC_X_Pred[0,4]) + (aMat_A[2,5] * aMPC_X_Pred[0,5]) + (aMat_A[2,6] * aMPC_X_Pred[0,6]) + (aMat_A[2,7] * aMPC_X_Pred[0,7]) + (aMat_A[2,8] * aMPC_X_Pred[0,8]) + (aMat_B[2,1] * aMPC_U_Plan[1,1]) + (aMat_B[2,2] * aMPC_U_Plan[1,2]) + (aMat_B[2,3] * aMPC_U_Plan[1,3]) + (aMat_B[2,4] * aMPC_U_Plan[1,4]) + (aMat_B[2,5] * aMPC_U_Plan[1,5]) + (aMat_B[2,6] * aMPC_U_Plan[1,6]) + (aMat_B[2,7] * aMPC_U_Plan[1,7]) + (aMat_B[2,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,3] := (aMat_A[3,1] * aMPC_X_Pred[0,1]) + (aMat_A[3,2] * aMPC_X_Pred[0,2]) + (aMat_A[3,3] * aMPC_X_Pred[0,3]) + (aMat_A[3,4] * aMPC_X_Pred[0,4]) + (aMat_A[3,5] * aMPC_X_Pred[0,5]) + (aMat_A[3,6] * aMPC_X_Pred[0,6]) + (aMat_A[3,7] * aMPC_X_Pred[0,7]) + (aMat_A[3,8] * aMPC_X_Pred[0,8]) + (aMat_B[3,1] * aMPC_U_Plan[1,1]) + (aMat_B[3,2] * aMPC_U_Plan[1,2]) + (aMat_B[3,3] * aMPC_U_Plan[1,3]) + (aMat_B[3,4] * aMPC_U_Plan[1,4]) + (aMat_B[3,5] * aMPC_U_Plan[1,5]) + (aMat_B[3,6] * aMPC_U_Plan[1,6]) + (aMat_B[3,7] * aMPC_U_Plan[1,7]) + (aMat_B[3,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,4] := (aMat_A[4,1] * aMPC_X_Pred[0,1]) + (aMat_A[4,2] * aMPC_X_Pred[0,2]) + (aMat_A[4,3] * aMPC_X_Pred[0,3]) + (aMat_A[4,4] * aMPC_X_Pred[0,4]) + (aMat_A[4,5] * aMPC_X_Pred[0,5]) + (aMat_A[4,6] * aMPC_X_Pred[0,6]) + (aMat_A[4,7] * aMPC_X_Pred[0,7]) + (aMat_A[4,8] * aMPC_X_Pred[0,8]) + (aMat_B[4,1] * aMPC_U_Plan[1,1]) + (aMat_B[4,2] * aMPC_U_Plan[1,2]) + (aMat_B[4,3] * aMPC_U_Plan[1,3]) + (aMat_B[4,4] * aMPC_U_Plan[1,4]) + (aMat_B[4,5] * aMPC_U_Plan[1,5]) + (aMat_B[4,6] * aMPC_U_Plan[1,6]) + (aMat_B[4,7] * aMPC_U_Plan[1,7]) + (aMat_B[4,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,5] := (aMat_A[5,1] * aMPC_X_Pred[0,1]) + (aMat_A[5,2] * aMPC_X_Pred[0,2]) + (aMat_A[5,3] * aMPC_X_Pred[0,3]) + (aMat_A[5,4] * aMPC_X_Pred[0,4]) + (aMat_A[5,5] * aMPC_X_Pred[0,5]) + (aMat_A[5,6] * aMPC_X_Pred[0,6]) + (aMat_A[5,7] * aMPC_X_Pred[0,7]) + (aMat_A[5,8] * aMPC_X_Pred[0,8]) + (aMat_B[5,1] * aMPC_U_Plan[1,1]) + (aMat_B[5,2] * aMPC_U_Plan[1,2]) + (aMat_B[5,3] * aMPC_U_Plan[1,3]) + (aMat_B[5,4] * aMPC_U_Plan[1,4]) + (aMat_B[5,5] * aMPC_U_Plan[1,5]) + (aMat_B[5,6] * aMPC_U_Plan[1,6]) + (aMat_B[5,7] * aMPC_U_Plan[1,7]) + (aMat_B[5,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,6] := (aMat_A[6,1] * aMPC_X_Pred[0,1]) + (aMat_A[6,2] * aMPC_X_Pred[0,2]) + (aMat_A[6,3] * aMPC_X_Pred[0,3]) + (aMat_A[6,4] * aMPC_X_Pred[0,4]) + (aMat_A[6,5] * aMPC_X_Pred[0,5]) + (aMat_A[6,6] * aMPC_X_Pred[0,6]) + (aMat_A[6,7] * aMPC_X_Pred[0,7]) + (aMat_A[6,8] * aMPC_X_Pred[0,8]) + (aMat_B[6,1] * aMPC_U_Plan[1,1]) + (aMat_B[6,2] * aMPC_U_Plan[1,2]) + (aMat_B[6,3] * aMPC_U_Plan[1,3]) + (aMat_B[6,4] * aMPC_U_Plan[1,4]) + (aMat_B[6,5] * aMPC_U_Plan[1,5]) + (aMat_B[6,6] * aMPC_U_Plan[1,6]) + (aMat_B[6,7] * aMPC_U_Plan[1,7]) + (aMat_B[6,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,7] := (aMat_A[7,1] * aMPC_X_Pred[0,1]) + (aMat_A[7,2] * aMPC_X_Pred[0,2]) + (aMat_A[7,3] * aMPC_X_Pred[0,3]) + (aMat_A[7,4] * aMPC_X_Pred[0,4]) + (aMat_A[7,5] * aMPC_X_Pred[0,5]) + (aMat_A[7,6] * aMPC_X_Pred[0,6]) + (aMat_A[7,7] * aMPC_X_Pred[0,7]) + (aMat_A[7,8] * aMPC_X_Pred[0,8]) + (aMat_B[7,1] * aMPC_U_Plan[1,1]) + (aMat_B[7,2] * aMPC_U_Plan[1,2]) + (aMat_B[7,3] * aMPC_U_Plan[1,3]) + (aMat_B[7,4] * aMPC_U_Plan[1,4]) + (aMat_B[7,5] * aMPC_U_Plan[1,5]) + (aMat_B[7,6] * aMPC_U_Plan[1,6]) + (aMat_B[7,7] * aMPC_U_Plan[1,7]) + (aMat_B[7,8] * aMPC_U_Plan[1,8]);
aMPC_X_Pred[1,8] := (aMat_A[8,1] * aMPC_X_Pred[0,1]) + (aMat_A[8,2] * aMPC_X_Pred[0,2]) + (aMat_A[8,3] * aMPC_X_Pred[0,3]) + (aMat_A[8,4] * aMPC_X_Pred[0,4]) + (aMat_A[8,5] * aMPC_X_Pred[0,5]) + (aMat_A[8,6] * aMPC_X_Pred[0,6]) + (aMat_A[8,7] * aMPC_X_Pred[0,7]) + (aMat_A[8,8] * aMPC_X_Pred[0,8]) + (aMat_B[8,1] * aMPC_U_Plan[1,1]) + (aMat_B[8,2] * aMPC_U_Plan[1,2]) + (aMat_B[8,3] * aMPC_U_Plan[1,3]) + (aMat_B[8,4] * aMPC_U_Plan[1,4]) + (aMat_B[8,5] * aMPC_U_Plan[1,5]) + (aMat_B[8,6] * aMPC_U_Plan[1,6]) + (aMat_B[8,7] * aMPC_U_Plan[1,7]) + (aMat_B[8,8] * aMPC_U_Plan[1,8]);
(* Horizon Step k=1: Output Prediction Y[1] = C*X[1] + D*U[1] *)
aMPC_Y_Pred[1,1] := (aMat_C[1,1] * aMPC_X_Pred[1,1]) + (aMat_C[1,2] * aMPC_X_Pred[1,2]) + (aMat_C[1,3] * aMPC_X_Pred[1,3]) + (aMat_C[1,4] * aMPC_X_Pred[1,4]) + (aMat_C[1,5] * aMPC_X_Pred[1,5]) + (aMat_C[1,6] * aMPC_X_Pred[1,6]) + (aMat_C[1,7] * aMPC_X_Pred[1,7]) + (aMat_C[1,8] * aMPC_X_Pred[1,8]) + (aMat_D[1,1] * aMPC_U_Plan[1,1]) + (aMat_D[1,2] * aMPC_U_Plan[1,2]) + (aMat_D[1,3] * aMPC_U_Plan[1,3]) + (aMat_D[1,4] * aMPC_U_Plan[1,4]) + (aMat_D[1,5] * aMPC_U_Plan[1,5]) + (aMat_D[1,6] * aMPC_U_Plan[1,6]) + (aMat_D[1,7] * aMPC_U_Plan[1,7]) + (aMat_D[1,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,2] := (aMat_C[2,1] * aMPC_X_Pred[1,1]) + (aMat_C[2,2] * aMPC_X_Pred[1,2]) + (aMat_C[2,3] * aMPC_X_Pred[1,3]) + (aMat_C[2,4] * aMPC_X_Pred[1,4]) + (aMat_C[2,5] * aMPC_X_Pred[1,5]) + (aMat_C[2,6] * aMPC_X_Pred[1,6]) + (aMat_C[2,7] * aMPC_X_Pred[1,7]) + (aMat_C[2,8] * aMPC_X_Pred[1,8]) + (aMat_D[2,1] * aMPC_U_Plan[1,1]) + (aMat_D[2,2] * aMPC_U_Plan[1,2]) + (aMat_D[2,3] * aMPC_U_Plan[1,3]) + (aMat_D[2,4] * aMPC_U_Plan[1,4]) + (aMat_D[2,5] * aMPC_U_Plan[1,5]) + (aMat_D[2,6] * aMPC_U_Plan[1,6]) + (aMat_D[2,7] * aMPC_U_Plan[1,7]) + (aMat_D[2,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,3] := (aMat_C[3,1] * aMPC_X_Pred[1,1]) + (aMat_C[3,2] * aMPC_X_Pred[1,2]) + (aMat_C[3,3] * aMPC_X_Pred[1,3]) + (aMat_C[3,4] * aMPC_X_Pred[1,4]) + (aMat_C[3,5] * aMPC_X_Pred[1,5]) + (aMat_C[3,6] * aMPC_X_Pred[1,6]) + (aMat_C[3,7] * aMPC_X_Pred[1,7]) + (aMat_C[3,8] * aMPC_X_Pred[1,8]) + (aMat_D[3,1] * aMPC_U_Plan[1,1]) + (aMat_D[3,2] * aMPC_U_Plan[1,2]) + (aMat_D[3,3] * aMPC_U_Plan[1,3]) + (aMat_D[3,4] * aMPC_U_Plan[1,4]) + (aMat_D[3,5] * aMPC_U_Plan[1,5]) + (aMat_D[3,6] * aMPC_U_Plan[1,6]) + (aMat_D[3,7] * aMPC_U_Plan[1,7]) + (aMat_D[3,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,4] := (aMat_C[4,1] * aMPC_X_Pred[1,1]) + (aMat_C[4,2] * aMPC_X_Pred[1,2]) + (aMat_C[4,3] * aMPC_X_Pred[1,3]) + (aMat_C[4,4] * aMPC_X_Pred[1,4]) + (aMat_C[4,5] * aMPC_X_Pred[1,5]) + (aMat_C[4,6] * aMPC_X_Pred[1,6]) + (aMat_C[4,7] * aMPC_X_Pred[1,7]) + (aMat_C[4,8] * aMPC_X_Pred[1,8]) + (aMat_D[4,1] * aMPC_U_Plan[1,1]) + (aMat_D[4,2] * aMPC_U_Plan[1,2]) + (aMat_D[4,3] * aMPC_U_Plan[1,3]) + (aMat_D[4,4] * aMPC_U_Plan[1,4]) + (aMat_D[4,5] * aMPC_U_Plan[1,5]) + (aMat_D[4,6] * aMPC_U_Plan[1,6]) + (aMat_D[4,7] * aMPC_U_Plan[1,7]) + (aMat_D[4,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,5] := (aMat_C[5,1] * aMPC_X_Pred[1,1]) + (aMat_C[5,2] * aMPC_X_Pred[1,2]) + (aMat_C[5,3] * aMPC_X_Pred[1,3]) + (aMat_C[5,4] * aMPC_X_Pred[1,4]) + (aMat_C[5,5] * aMPC_X_Pred[1,5]) + (aMat_C[5,6] * aMPC_X_Pred[1,6]) + (aMat_C[5,7] * aMPC_X_Pred[1,7]) + (aMat_C[5,8] * aMPC_X_Pred[1,8]) + (aMat_D[5,1] * aMPC_U_Plan[1,1]) + (aMat_D[5,2] * aMPC_U_Plan[1,2]) + (aMat_D[5,3] * aMPC_U_Plan[1,3]) + (aMat_D[5,4] * aMPC_U_Plan[1,4]) + (aMat_D[5,5] * aMPC_U_Plan[1,5]) + (aMat_D[5,6] * aMPC_U_Plan[1,6]) + (aMat_D[5,7] * aMPC_U_Plan[1,7]) + (aMat_D[5,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,6] := (aMat_C[6,1] * aMPC_X_Pred[1,1]) + (aMat_C[6,2] * aMPC_X_Pred[1,2]) + (aMat_C[6,3] * aMPC_X_Pred[1,3]) + (aMat_C[6,4] * aMPC_X_Pred[1,4]) + (aMat_C[6,5] * aMPC_X_Pred[1,5]) + (aMat_C[6,6] * aMPC_X_Pred[1,6]) + (aMat_C[6,7] * aMPC_X_Pred[1,7]) + (aMat_C[6,8] * aMPC_X_Pred[1,8]) + (aMat_D[6,1] * aMPC_U_Plan[1,1]) + (aMat_D[6,2] * aMPC_U_Plan[1,2]) + (aMat_D[6,3] * aMPC_U_Plan[1,3]) + (aMat_D[6,4] * aMPC_U_Plan[1,4]) + (aMat_D[6,5] * aMPC_U_Plan[1,5]) + (aMat_D[6,6] * aMPC_U_Plan[1,6]) + (aMat_D[6,7] * aMPC_U_Plan[1,7]) + (aMat_D[6,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,7] := (aMat_C[7,1] * aMPC_X_Pred[1,1]) + (aMat_C[7,2] * aMPC_X_Pred[1,2]) + (aMat_C[7,3] * aMPC_X_Pred[1,3]) + (aMat_C[7,4] * aMPC_X_Pred[1,4]) + (aMat_C[7,5] * aMPC_X_Pred[1,5]) + (aMat_C[7,6] * aMPC_X_Pred[1,6]) + (aMat_C[7,7] * aMPC_X_Pred[1,7]) + (aMat_C[7,8] * aMPC_X_Pred[1,8]) + (aMat_D[7,1] * aMPC_U_Plan[1,1]) + (aMat_D[7,2] * aMPC_U_Plan[1,2]) + (aMat_D[7,3] * aMPC_U_Plan[1,3]) + (aMat_D[7,4] * aMPC_U_Plan[1,4]) + (aMat_D[7,5] * aMPC_U_Plan[1,5]) + (aMat_D[7,6] * aMPC_U_Plan[1,6]) + (aMat_D[7,7] * aMPC_U_Plan[1,7]) + (aMat_D[7,8] * aMPC_U_Plan[1,8]);
aMPC_Y_Pred[1,8] := (aMat_C[8,1] * aMPC_X_Pred[1,1]) + (aMat_C[8,2] * aMPC_X_Pred[1,2]) + (aMat_C[8,3] * aMPC_X_Pred[1,3]) + (aMat_C[8,4] * aMPC_X_Pred[1,4]) + (aMat_C[8,5] * aMPC_X_Pred[1,5]) + (aMat_C[8,6] * aMPC_X_Pred[1,6]) + (aMat_C[8,7] * aMPC_X_Pred[1,7]) + (aMat_C[8,8] * aMPC_X_Pred[1,8]) + (aMat_D[8,1] * aMPC_U_Plan[1,1]) + (aMat_D[8,2] * aMPC_U_Plan[1,2]) + (aMat_D[8,3] * aMPC_U_Plan[1,3]) + (aMat_D[8,4] * aMPC_U_Plan[1,4]) + (aMat_D[8,5] * aMPC_U_Plan[1,5]) + (aMat_D[8,6] * aMPC_U_Plan[1,6]) + (aMat_D[8,7] * aMPC_U_Plan[1,7]) + (aMat_D[8,8] * aMPC_U_Plan[1,8]);

(* --- Horizon Step k=2: State Rollout X[2] = A*X[1] + B*U[2] --- *)
aMPC_X_Pred[2,1] := (aMat_A[1,1] * aMPC_X_Pred[1,1]) + (aMat_A[1,2] * aMPC_X_Pred[1,2]) + (aMat_A[1,3] * aMPC_X_Pred[1,3]) + (aMat_A[1,4] * aMPC_X_Pred[1,4]) + (aMat_A[1,5] * aMPC_X_Pred[1,5]) + (aMat_A[1,6] * aMPC_X_Pred[1,6]) + (aMat_A[1,7] * aMPC_X_Pred[1,7]) + (aMat_A[1,8] * aMPC_X_Pred[1,8]) + (aMat_B[1,1] * aMPC_U_Plan[2,1]) + (aMat_B[1,2] * aMPC_U_Plan[2,2]) + (aMat_B[1,3] * aMPC_U_Plan[2,3]) + (aMat_B[1,4] * aMPC_U_Plan[2,4]) + (aMat_B[1,5] * aMPC_U_Plan[2,5]) + (aMat_B[1,6] * aMPC_U_Plan[2,6]) + (aMat_B[1,7] * aMPC_U_Plan[2,7]) + (aMat_B[1,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,2] := (aMat_A[2,1] * aMPC_X_Pred[1,1]) + (aMat_A[2,2] * aMPC_X_Pred[1,2]) + (aMat_A[2,3] * aMPC_X_Pred[1,3]) + (aMat_A[2,4] * aMPC_X_Pred[1,4]) + (aMat_A[2,5] * aMPC_X_Pred[1,5]) + (aMat_A[2,6] * aMPC_X_Pred[1,6]) + (aMat_A[2,7] * aMPC_X_Pred[1,7]) + (aMat_A[2,8] * aMPC_X_Pred[1,8]) + (aMat_B[2,1] * aMPC_U_Plan[2,1]) + (aMat_B[2,2] * aMPC_U_Plan[2,2]) + (aMat_B[2,3] * aMPC_U_Plan[2,3]) + (aMat_B[2,4] * aMPC_U_Plan[2,4]) + (aMat_B[2,5] * aMPC_U_Plan[2,5]) + (aMat_B[2,6] * aMPC_U_Plan[2,6]) + (aMat_B[2,7] * aMPC_U_Plan[2,7]) + (aMat_B[2,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,3] := (aMat_A[3,1] * aMPC_X_Pred[1,1]) + (aMat_A[3,2] * aMPC_X_Pred[1,2]) + (aMat_A[3,3] * aMPC_X_Pred[1,3]) + (aMat_A[3,4] * aMPC_X_Pred[1,4]) + (aMat_A[3,5] * aMPC_X_Pred[1,5]) + (aMat_A[3,6] * aMPC_X_Pred[1,6]) + (aMat_A[3,7] * aMPC_X_Pred[1,7]) + (aMat_A[3,8] * aMPC_X_Pred[1,8]) + (aMat_B[3,1] * aMPC_U_Plan[2,1]) + (aMat_B[3,2] * aMPC_U_Plan[2,2]) + (aMat_B[3,3] * aMPC_U_Plan[2,3]) + (aMat_B[3,4] * aMPC_U_Plan[2,4]) + (aMat_B[3,5] * aMPC_U_Plan[2,5]) + (aMat_B[3,6] * aMPC_U_Plan[2,6]) + (aMat_B[3,7] * aMPC_U_Plan[2,7]) + (aMat_B[3,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,4] := (aMat_A[4,1] * aMPC_X_Pred[1,1]) + (aMat_A[4,2] * aMPC_X_Pred[1,2]) + (aMat_A[4,3] * aMPC_X_Pred[1,3]) + (aMat_A[4,4] * aMPC_X_Pred[1,4]) + (aMat_A[4,5] * aMPC_X_Pred[1,5]) + (aMat_A[4,6] * aMPC_X_Pred[1,6]) + (aMat_A[4,7] * aMPC_X_Pred[1,7]) + (aMat_A[4,8] * aMPC_X_Pred[1,8]) + (aMat_B[4,1] * aMPC_U_Plan[2,1]) + (aMat_B[4,2] * aMPC_U_Plan[2,2]) + (aMat_B[4,3] * aMPC_U_Plan[2,3]) + (aMat_B[4,4] * aMPC_U_Plan[2,4]) + (aMat_B[4,5] * aMPC_U_Plan[2,5]) + (aMat_B[4,6] * aMPC_U_Plan[2,6]) + (aMat_B[4,7] * aMPC_U_Plan[2,7]) + (aMat_B[4,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,5] := (aMat_A[5,1] * aMPC_X_Pred[1,1]) + (aMat_A[5,2] * aMPC_X_Pred[1,2]) + (aMat_A[5,3] * aMPC_X_Pred[1,3]) + (aMat_A[5,4] * aMPC_X_Pred[1,4]) + (aMat_A[5,5] * aMPC_X_Pred[1,5]) + (aMat_A[5,6] * aMPC_X_Pred[1,6]) + (aMat_A[5,7] * aMPC_X_Pred[1,7]) + (aMat_A[5,8] * aMPC_X_Pred[1,8]) + (aMat_B[5,1] * aMPC_U_Plan[2,1]) + (aMat_B[5,2] * aMPC_U_Plan[2,2]) + (aMat_B[5,3] * aMPC_U_Plan[2,3]) + (aMat_B[5,4] * aMPC_U_Plan[2,4]) + (aMat_B[5,5] * aMPC_U_Plan[2,5]) + (aMat_B[5,6] * aMPC_U_Plan[2,6]) + (aMat_B[5,7] * aMPC_U_Plan[2,7]) + (aMat_B[5,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,6] := (aMat_A[6,1] * aMPC_X_Pred[1,1]) + (aMat_A[6,2] * aMPC_X_Pred[1,2]) + (aMat_A[6,3] * aMPC_X_Pred[1,3]) + (aMat_A[6,4] * aMPC_X_Pred[1,4]) + (aMat_A[6,5] * aMPC_X_Pred[1,5]) + (aMat_A[6,6] * aMPC_X_Pred[1,6]) + (aMat_A[6,7] * aMPC_X_Pred[1,7]) + (aMat_A[6,8] * aMPC_X_Pred[1,8]) + (aMat_B[6,1] * aMPC_U_Plan[2,1]) + (aMat_B[6,2] * aMPC_U_Plan[2,2]) + (aMat_B[6,3] * aMPC_U_Plan[2,3]) + (aMat_B[6,4] * aMPC_U_Plan[2,4]) + (aMat_B[6,5] * aMPC_U_Plan[2,5]) + (aMat_B[6,6] * aMPC_U_Plan[2,6]) + (aMat_B[6,7] * aMPC_U_Plan[2,7]) + (aMat_B[6,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,7] := (aMat_A[7,1] * aMPC_X_Pred[1,1]) + (aMat_A[7,2] * aMPC_X_Pred[1,2]) + (aMat_A[7,3] * aMPC_X_Pred[1,3]) + (aMat_A[7,4] * aMPC_X_Pred[1,4]) + (aMat_A[7,5] * aMPC_X_Pred[1,5]) + (aMat_A[7,6] * aMPC_X_Pred[1,6]) + (aMat_A[7,7] * aMPC_X_Pred[1,7]) + (aMat_A[7,8] * aMPC_X_Pred[1,8]) + (aMat_B[7,1] * aMPC_U_Plan[2,1]) + (aMat_B[7,2] * aMPC_U_Plan[2,2]) + (aMat_B[7,3] * aMPC_U_Plan[2,3]) + (aMat_B[7,4] * aMPC_U_Plan[2,4]) + (aMat_B[7,5] * aMPC_U_Plan[2,5]) + (aMat_B[7,6] * aMPC_U_Plan[2,6]) + (aMat_B[7,7] * aMPC_U_Plan[2,7]) + (aMat_B[7,8] * aMPC_U_Plan[2,8]);
aMPC_X_Pred[2,8] := (aMat_A[8,1] * aMPC_X_Pred[1,1]) + (aMat_A[8,2] * aMPC_X_Pred[1,2]) + (aMat_A[8,3] * aMPC_X_Pred[1,3]) + (aMat_A[8,4] * aMPC_X_Pred[1,4]) + (aMat_A[8,5] * aMPC_X_Pred[1,5]) + (aMat_A[8,6] * aMPC_X_Pred[1,6]) + (aMat_A[8,7] * aMPC_X_Pred[1,7]) + (aMat_A[8,8] * aMPC_X_Pred[1,8]) + (aMat_B[8,1] * aMPC_U_Plan[2,1]) + (aMat_B[8,2] * aMPC_U_Plan[2,2]) + (aMat_B[8,3] * aMPC_U_Plan[2,3]) + (aMat_B[8,4] * aMPC_U_Plan[2,4]) + (aMat_B[8,5] * aMPC_U_Plan[2,5]) + (aMat_B[8,6] * aMPC_U_Plan[2,6]) + (aMat_B[8,7] * aMPC_U_Plan[2,7]) + (aMat_B[8,8] * aMPC_U_Plan[2,8]);
(* Horizon Step k=2: Output Prediction Y[2] = C*X[2] + D*U[2] *)
aMPC_Y_Pred[2,1] := (aMat_C[1,1] * aMPC_X_Pred[2,1]) + (aMat_C[1,2] * aMPC_X_Pred[2,2]) + (aMat_C[1,3] * aMPC_X_Pred[2,3]) + (aMat_C[1,4] * aMPC_X_Pred[2,4]) + (aMat_C[1,5] * aMPC_X_Pred[2,5]) + (aMat_C[1,6] * aMPC_X_Pred[2,6]) + (aMat_C[1,7] * aMPC_X_Pred[2,7]) + (aMat_C[1,8] * aMPC_X_Pred[2,8]) + (aMat_D[1,1] * aMPC_U_Plan[2,1]) + (aMat_D[1,2] * aMPC_U_Plan[2,2]) + (aMat_D[1,3] * aMPC_U_Plan[2,3]) + (aMat_D[1,4] * aMPC_U_Plan[2,4]) + (aMat_D[1,5] * aMPC_U_Plan[2,5]) + (aMat_D[1,6] * aMPC_U_Plan[2,6]) + (aMat_D[1,7] * aMPC_U_Plan[2,7]) + (aMat_D[1,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,2] := (aMat_C[2,1] * aMPC_X_Pred[2,1]) + (aMat_C[2,2] * aMPC_X_Pred[2,2]) + (aMat_C[2,3] * aMPC_X_Pred[2,3]) + (aMat_C[2,4] * aMPC_X_Pred[2,4]) + (aMat_C[2,5] * aMPC_X_Pred[2,5]) + (aMat_C[2,6] * aMPC_X_Pred[2,6]) + (aMat_C[2,7] * aMPC_X_Pred[2,7]) + (aMat_C[2,8] * aMPC_X_Pred[2,8]) + (aMat_D[2,1] * aMPC_U_Plan[2,1]) + (aMat_D[2,2] * aMPC_U_Plan[2,2]) + (aMat_D[2,3] * aMPC_U_Plan[2,3]) + (aMat_D[2,4] * aMPC_U_Plan[2,4]) + (aMat_D[2,5] * aMPC_U_Plan[2,5]) + (aMat_D[2,6] * aMPC_U_Plan[2,6]) + (aMat_D[2,7] * aMPC_U_Plan[2,7]) + (aMat_D[2,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,3] := (aMat_C[3,1] * aMPC_X_Pred[2,1]) + (aMat_C[3,2] * aMPC_X_Pred[2,2]) + (aMat_C[3,3] * aMPC_X_Pred[2,3]) + (aMat_C[3,4] * aMPC_X_Pred[2,4]) + (aMat_C[3,5] * aMPC_X_Pred[2,5]) + (aMat_C[3,6] * aMPC_X_Pred[2,6]) + (aMat_C[3,7] * aMPC_X_Pred[2,7]) + (aMat_C[3,8] * aMPC_X_Pred[2,8]) + (aMat_D[3,1] * aMPC_U_Plan[2,1]) + (aMat_D[3,2] * aMPC_U_Plan[2,2]) + (aMat_D[3,3] * aMPC_U_Plan[2,3]) + (aMat_D[3,4] * aMPC_U_Plan[2,4]) + (aMat_D[3,5] * aMPC_U_Plan[2,5]) + (aMat_D[3,6] * aMPC_U_Plan[2,6]) + (aMat_D[3,7] * aMPC_U_Plan[2,7]) + (aMat_D[3,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,4] := (aMat_C[4,1] * aMPC_X_Pred[2,1]) + (aMat_C[4,2] * aMPC_X_Pred[2,2]) + (aMat_C[4,3] * aMPC_X_Pred[2,3]) + (aMat_C[4,4] * aMPC_X_Pred[2,4]) + (aMat_C[4,5] * aMPC_X_Pred[2,5]) + (aMat_C[4,6] * aMPC_X_Pred[2,6]) + (aMat_C[4,7] * aMPC_X_Pred[2,7]) + (aMat_C[4,8] * aMPC_X_Pred[2,8]) + (aMat_D[4,1] * aMPC_U_Plan[2,1]) + (aMat_D[4,2] * aMPC_U_Plan[2,2]) + (aMat_D[4,3] * aMPC_U_Plan[2,3]) + (aMat_D[4,4] * aMPC_U_Plan[2,4]) + (aMat_D[4,5] * aMPC_U_Plan[2,5]) + (aMat_D[4,6] * aMPC_U_Plan[2,6]) + (aMat_D[4,7] * aMPC_U_Plan[2,7]) + (aMat_D[4,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,5] := (aMat_C[5,1] * aMPC_X_Pred[2,1]) + (aMat_C[5,2] * aMPC_X_Pred[2,2]) + (aMat_C[5,3] * aMPC_X_Pred[2,3]) + (aMat_C[5,4] * aMPC_X_Pred[2,4]) + (aMat_C[5,5] * aMPC_X_Pred[2,5]) + (aMat_C[5,6] * aMPC_X_Pred[2,6]) + (aMat_C[5,7] * aMPC_X_Pred[2,7]) + (aMat_C[5,8] * aMPC_X_Pred[2,8]) + (aMat_D[5,1] * aMPC_U_Plan[2,1]) + (aMat_D[5,2] * aMPC_U_Plan[2,2]) + (aMat_D[5,3] * aMPC_U_Plan[2,3]) + (aMat_D[5,4] * aMPC_U_Plan[2,4]) + (aMat_D[5,5] * aMPC_U_Plan[2,5]) + (aMat_D[5,6] * aMPC_U_Plan[2,6]) + (aMat_D[5,7] * aMPC_U_Plan[2,7]) + (aMat_D[5,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,6] := (aMat_C[6,1] * aMPC_X_Pred[2,1]) + (aMat_C[6,2] * aMPC_X_Pred[2,2]) + (aMat_C[6,3] * aMPC_X_Pred[2,3]) + (aMat_C[6,4] * aMPC_X_Pred[2,4]) + (aMat_C[6,5] * aMPC_X_Pred[2,5]) + (aMat_C[6,6] * aMPC_X_Pred[2,6]) + (aMat_C[6,7] * aMPC_X_Pred[2,7]) + (aMat_C[6,8] * aMPC_X_Pred[2,8]) + (aMat_D[6,1] * aMPC_U_Plan[2,1]) + (aMat_D[6,2] * aMPC_U_Plan[2,2]) + (aMat_D[6,3] * aMPC_U_Plan[2,3]) + (aMat_D[6,4] * aMPC_U_Plan[2,4]) + (aMat_D[6,5] * aMPC_U_Plan[2,5]) + (aMat_D[6,6] * aMPC_U_Plan[2,6]) + (aMat_D[6,7] * aMPC_U_Plan[2,7]) + (aMat_D[6,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,7] := (aMat_C[7,1] * aMPC_X_Pred[2,1]) + (aMat_C[7,2] * aMPC_X_Pred[2,2]) + (aMat_C[7,3] * aMPC_X_Pred[2,3]) + (aMat_C[7,4] * aMPC_X_Pred[2,4]) + (aMat_C[7,5] * aMPC_X_Pred[2,5]) + (aMat_C[7,6] * aMPC_X_Pred[2,6]) + (aMat_C[7,7] * aMPC_X_Pred[2,7]) + (aMat_C[7,8] * aMPC_X_Pred[2,8]) + (aMat_D[7,1] * aMPC_U_Plan[2,1]) + (aMat_D[7,2] * aMPC_U_Plan[2,2]) + (aMat_D[7,3] * aMPC_U_Plan[2,3]) + (aMat_D[7,4] * aMPC_U_Plan[2,4]) + (aMat_D[7,5] * aMPC_U_Plan[2,5]) + (aMat_D[7,6] * aMPC_U_Plan[2,6]) + (aMat_D[7,7] * aMPC_U_Plan[2,7]) + (aMat_D[7,8] * aMPC_U_Plan[2,8]);
aMPC_Y_Pred[2,8] := (aMat_C[8,1] * aMPC_X_Pred[2,1]) + (aMat_C[8,2] * aMPC_X_Pred[2,2]) + (aMat_C[8,3] * aMPC_X_Pred[2,3]) + (aMat_C[8,4] * aMPC_X_Pred[2,4]) + (aMat_C[8,5] * aMPC_X_Pred[2,5]) + (aMat_C[8,6] * aMPC_X_Pred[2,6]) + (aMat_C[8,7] * aMPC_X_Pred[2,7]) + (aMat_C[8,8] * aMPC_X_Pred[2,8]) + (aMat_D[8,1] * aMPC_U_Plan[2,1]) + (aMat_D[8,2] * aMPC_U_Plan[2,2]) + (aMat_D[8,3] * aMPC_U_Plan[2,3]) + (aMat_D[8,4] * aMPC_U_Plan[2,4]) + (aMat_D[8,5] * aMPC_U_Plan[2,5]) + (aMat_D[8,6] * aMPC_U_Plan[2,6]) + (aMat_D[8,7] * aMPC_U_Plan[2,7]) + (aMat_D[8,8] * aMPC_U_Plan[2,8]);

(* --- Horizon Step k=3: State Rollout X[3] = A*X[2] + B*U[3] --- *)
aMPC_X_Pred[3,1] := (aMat_A[1,1] * aMPC_X_Pred[2,1]) + (aMat_A[1,2] * aMPC_X_Pred[2,2]) + (aMat_A[1,3] * aMPC_X_Pred[2,3]) + (aMat_A[1,4] * aMPC_X_Pred[2,4]) + (aMat_A[1,5] * aMPC_X_Pred[2,5]) + (aMat_A[1,6] * aMPC_X_Pred[2,6]) + (aMat_A[1,7] * aMPC_X_Pred[2,7]) + (aMat_A[1,8] * aMPC_X_Pred[2,8]) + (aMat_B[1,1] * aMPC_U_Plan[3,1]) + (aMat_B[1,2] * aMPC_U_Plan[3,2]) + (aMat_B[1,3] * aMPC_U_Plan[3,3]) + (aMat_B[1,4] * aMPC_U_Plan[3,4]) + (aMat_B[1,5] * aMPC_U_Plan[3,5]) + (aMat_B[1,6] * aMPC_U_Plan[3,6]) + (aMat_B[1,7] * aMPC_U_Plan[3,7]) + (aMat_B[1,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,2] := (aMat_A[2,1] * aMPC_X_Pred[2,1]) + (aMat_A[2,2] * aMPC_X_Pred[2,2]) + (aMat_A[2,3] * aMPC_X_Pred[2,3]) + (aMat_A[2,4] * aMPC_X_Pred[2,4]) + (aMat_A[2,5] * aMPC_X_Pred[2,5]) + (aMat_A[2,6] * aMPC_X_Pred[2,6]) + (aMat_A[2,7] * aMPC_X_Pred[2,7]) + (aMat_A[2,8] * aMPC_X_Pred[2,8]) + (aMat_B[2,1] * aMPC_U_Plan[3,1]) + (aMat_B[2,2] * aMPC_U_Plan[3,2]) + (aMat_B[2,3] * aMPC_U_Plan[3,3]) + (aMat_B[2,4] * aMPC_U_Plan[3,4]) + (aMat_B[2,5] * aMPC_U_Plan[3,5]) + (aMat_B[2,6] * aMPC_U_Plan[3,6]) + (aMat_B[2,7] * aMPC_U_Plan[3,7]) + (aMat_B[2,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,3] := (aMat_A[3,1] * aMPC_X_Pred[2,1]) + (aMat_A[3,2] * aMPC_X_Pred[2,2]) + (aMat_A[3,3] * aMPC_X_Pred[2,3]) + (aMat_A[3,4] * aMPC_X_Pred[2,4]) + (aMat_A[3,5] * aMPC_X_Pred[2,5]) + (aMat_A[3,6] * aMPC_X_Pred[2,6]) + (aMat_A[3,7] * aMPC_X_Pred[2,7]) + (aMat_A[3,8] * aMPC_X_Pred[2,8]) + (aMat_B[3,1] * aMPC_U_Plan[3,1]) + (aMat_B[3,2] * aMPC_U_Plan[3,2]) + (aMat_B[3,3] * aMPC_U_Plan[3,3]) + (aMat_B[3,4] * aMPC_U_Plan[3,4]) + (aMat_B[3,5] * aMPC_U_Plan[3,5]) + (aMat_B[3,6] * aMPC_U_Plan[3,6]) + (aMat_B[3,7] * aMPC_U_Plan[3,7]) + (aMat_B[3,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,4] := (aMat_A[4,1] * aMPC_X_Pred[2,1]) + (aMat_A[4,2] * aMPC_X_Pred[2,2]) + (aMat_A[4,3] * aMPC_X_Pred[2,3]) + (aMat_A[4,4] * aMPC_X_Pred[2,4]) + (aMat_A[4,5] * aMPC_X_Pred[2,5]) + (aMat_A[4,6] * aMPC_X_Pred[2,6]) + (aMat_A[4,7] * aMPC_X_Pred[2,7]) + (aMat_A[4,8] * aMPC_X_Pred[2,8]) + (aMat_B[4,1] * aMPC_U_Plan[3,1]) + (aMat_B[4,2] * aMPC_U_Plan[3,2]) + (aMat_B[4,3] * aMPC_U_Plan[3,3]) + (aMat_B[4,4] * aMPC_U_Plan[3,4]) + (aMat_B[4,5] * aMPC_U_Plan[3,5]) + (aMat_B[4,6] * aMPC_U_Plan[3,6]) + (aMat_B[4,7] * aMPC_U_Plan[3,7]) + (aMat_B[4,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,5] := (aMat_A[5,1] * aMPC_X_Pred[2,1]) + (aMat_A[5,2] * aMPC_X_Pred[2,2]) + (aMat_A[5,3] * aMPC_X_Pred[2,3]) + (aMat_A[5,4] * aMPC_X_Pred[2,4]) + (aMat_A[5,5] * aMPC_X_Pred[2,5]) + (aMat_A[5,6] * aMPC_X_Pred[2,6]) + (aMat_A[5,7] * aMPC_X_Pred[2,7]) + (aMat_A[5,8] * aMPC_X_Pred[2,8]) + (aMat_B[5,1] * aMPC_U_Plan[3,1]) + (aMat_B[5,2] * aMPC_U_Plan[3,2]) + (aMat_B[5,3] * aMPC_U_Plan[3,3]) + (aMat_B[5,4] * aMPC_U_Plan[3,4]) + (aMat_B[5,5] * aMPC_U_Plan[3,5]) + (aMat_B[5,6] * aMPC_U_Plan[3,6]) + (aMat_B[5,7] * aMPC_U_Plan[3,7]) + (aMat_B[5,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,6] := (aMat_A[6,1] * aMPC_X_Pred[2,1]) + (aMat_A[6,2] * aMPC_X_Pred[2,2]) + (aMat_A[6,3] * aMPC_X_Pred[2,3]) + (aMat_A[6,4] * aMPC_X_Pred[2,4]) + (aMat_A[6,5] * aMPC_X_Pred[2,5]) + (aMat_A[6,6] * aMPC_X_Pred[2,6]) + (aMat_A[6,7] * aMPC_X_Pred[2,7]) + (aMat_A[6,8] * aMPC_X_Pred[2,8]) + (aMat_B[6,1] * aMPC_U_Plan[3,1]) + (aMat_B[6,2] * aMPC_U_Plan[3,2]) + (aMat_B[6,3] * aMPC_U_Plan[3,3]) + (aMat_B[6,4] * aMPC_U_Plan[3,4]) + (aMat_B[6,5] * aMPC_U_Plan[3,5]) + (aMat_B[6,6] * aMPC_U_Plan[3,6]) + (aMat_B[6,7] * aMPC_U_Plan[3,7]) + (aMat_B[6,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,7] := (aMat_A[7,1] * aMPC_X_Pred[2,1]) + (aMat_A[7,2] * aMPC_X_Pred[2,2]) + (aMat_A[7,3] * aMPC_X_Pred[2,3]) + (aMat_A[7,4] * aMPC_X_Pred[2,4]) + (aMat_A[7,5] * aMPC_X_Pred[2,5]) + (aMat_A[7,6] * aMPC_X_Pred[2,6]) + (aMat_A[7,7] * aMPC_X_Pred[2,7]) + (aMat_A[7,8] * aMPC_X_Pred[2,8]) + (aMat_B[7,1] * aMPC_U_Plan[3,1]) + (aMat_B[7,2] * aMPC_U_Plan[3,2]) + (aMat_B[7,3] * aMPC_U_Plan[3,3]) + (aMat_B[7,4] * aMPC_U_Plan[3,4]) + (aMat_B[7,5] * aMPC_U_Plan[3,5]) + (aMat_B[7,6] * aMPC_U_Plan[3,6]) + (aMat_B[7,7] * aMPC_U_Plan[3,7]) + (aMat_B[7,8] * aMPC_U_Plan[3,8]);
aMPC_X_Pred[3,8] := (aMat_A[8,1] * aMPC_X_Pred[2,1]) + (aMat_A[8,2] * aMPC_X_Pred[2,2]) + (aMat_A[8,3] * aMPC_X_Pred[2,3]) + (aMat_A[8,4] * aMPC_X_Pred[2,4]) + (aMat_A[8,5] * aMPC_X_Pred[2,5]) + (aMat_A[8,6] * aMPC_X_Pred[2,6]) + (aMat_A[8,7] * aMPC_X_Pred[2,7]) + (aMat_A[8,8] * aMPC_X_Pred[2,8]) + (aMat_B[8,1] * aMPC_U_Plan[3,1]) + (aMat_B[8,2] * aMPC_U_Plan[3,2]) + (aMat_B[8,3] * aMPC_U_Plan[3,3]) + (aMat_B[8,4] * aMPC_U_Plan[3,4]) + (aMat_B[8,5] * aMPC_U_Plan[3,5]) + (aMat_B[8,6] * aMPC_U_Plan[3,6]) + (aMat_B[8,7] * aMPC_U_Plan[3,7]) + (aMat_B[8,8] * aMPC_U_Plan[3,8]);
(* Horizon Step k=3: Output Prediction Y[3] = C*X[3] + D*U[3] *)
aMPC_Y_Pred[3,1] := (aMat_C[1,1] * aMPC_X_Pred[3,1]) + (aMat_C[1,2] * aMPC_X_Pred[3,2]) + (aMat_C[1,3] * aMPC_X_Pred[3,3]) + (aMat_C[1,4] * aMPC_X_Pred[3,4]) + (aMat_C[1,5] * aMPC_X_Pred[3,5]) + (aMat_C[1,6] * aMPC_X_Pred[3,6]) + (aMat_C[1,7] * aMPC_X_Pred[3,7]) + (aMat_C[1,8] * aMPC_X_Pred[3,8]) + (aMat_D[1,1] * aMPC_U_Plan[3,1]) + (aMat_D[1,2] * aMPC_U_Plan[3,2]) + (aMat_D[1,3] * aMPC_U_Plan[3,3]) + (aMat_D[1,4] * aMPC_U_Plan[3,4]) + (aMat_D[1,5] * aMPC_U_Plan[3,5]) + (aMat_D[1,6] * aMPC_U_Plan[3,6]) + (aMat_D[1,7] * aMPC_U_Plan[3,7]) + (aMat_D[1,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,2] := (aMat_C[2,1] * aMPC_X_Pred[3,1]) + (aMat_C[2,2] * aMPC_X_Pred[3,2]) + (aMat_C[2,3] * aMPC_X_Pred[3,3]) + (aMat_C[2,4] * aMPC_X_Pred[3,4]) + (aMat_C[2,5] * aMPC_X_Pred[3,5]) + (aMat_C[2,6] * aMPC_X_Pred[3,6]) + (aMat_C[2,7] * aMPC_X_Pred[3,7]) + (aMat_C[2,8] * aMPC_X_Pred[3,8]) + (aMat_D[2,1] * aMPC_U_Plan[3,1]) + (aMat_D[2,2] * aMPC_U_Plan[3,2]) + (aMat_D[2,3] * aMPC_U_Plan[3,3]) + (aMat_D[2,4] * aMPC_U_Plan[3,4]) + (aMat_D[2,5] * aMPC_U_Plan[3,5]) + (aMat_D[2,6] * aMPC_U_Plan[3,6]) + (aMat_D[2,7] * aMPC_U_Plan[3,7]) + (aMat_D[2,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,3] := (aMat_C[3,1] * aMPC_X_Pred[3,1]) + (aMat_C[3,2] * aMPC_X_Pred[3,2]) + (aMat_C[3,3] * aMPC_X_Pred[3,3]) + (aMat_C[3,4] * aMPC_X_Pred[3,4]) + (aMat_C[3,5] * aMPC_X_Pred[3,5]) + (aMat_C[3,6] * aMPC_X_Pred[3,6]) + (aMat_C[3,7] * aMPC_X_Pred[3,7]) + (aMat_C[3,8] * aMPC_X_Pred[3,8]) + (aMat_D[3,1] * aMPC_U_Plan[3,1]) + (aMat_D[3,2] * aMPC_U_Plan[3,2]) + (aMat_D[3,3] * aMPC_U_Plan[3,3]) + (aMat_D[3,4] * aMPC_U_Plan[3,4]) + (aMat_D[3,5] * aMPC_U_Plan[3,5]) + (aMat_D[3,6] * aMPC_U_Plan[3,6]) + (aMat_D[3,7] * aMPC_U_Plan[3,7]) + (aMat_D[3,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,4] := (aMat_C[4,1] * aMPC_X_Pred[3,1]) + (aMat_C[4,2] * aMPC_X_Pred[3,2]) + (aMat_C[4,3] * aMPC_X_Pred[3,3]) + (aMat_C[4,4] * aMPC_X_Pred[3,4]) + (aMat_C[4,5] * aMPC_X_Pred[3,5]) + (aMat_C[4,6] * aMPC_X_Pred[3,6]) + (aMat_C[4,7] * aMPC_X_Pred[3,7]) + (aMat_C[4,8] * aMPC_X_Pred[3,8]) + (aMat_D[4,1] * aMPC_U_Plan[3,1]) + (aMat_D[4,2] * aMPC_U_Plan[3,2]) + (aMat_D[4,3] * aMPC_U_Plan[3,3]) + (aMat_D[4,4] * aMPC_U_Plan[3,4]) + (aMat_D[4,5] * aMPC_U_Plan[3,5]) + (aMat_D[4,6] * aMPC_U_Plan[3,6]) + (aMat_D[4,7] * aMPC_U_Plan[3,7]) + (aMat_D[4,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,5] := (aMat_C[5,1] * aMPC_X_Pred[3,1]) + (aMat_C[5,2] * aMPC_X_Pred[3,2]) + (aMat_C[5,3] * aMPC_X_Pred[3,3]) + (aMat_C[5,4] * aMPC_X_Pred[3,4]) + (aMat_C[5,5] * aMPC_X_Pred[3,5]) + (aMat_C[5,6] * aMPC_X_Pred[3,6]) + (aMat_C[5,7] * aMPC_X_Pred[3,7]) + (aMat_C[5,8] * aMPC_X_Pred[3,8]) + (aMat_D[5,1] * aMPC_U_Plan[3,1]) + (aMat_D[5,2] * aMPC_U_Plan[3,2]) + (aMat_D[5,3] * aMPC_U_Plan[3,3]) + (aMat_D[5,4] * aMPC_U_Plan[3,4]) + (aMat_D[5,5] * aMPC_U_Plan[3,5]) + (aMat_D[5,6] * aMPC_U_Plan[3,6]) + (aMat_D[5,7] * aMPC_U_Plan[3,7]) + (aMat_D[5,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,6] := (aMat_C[6,1] * aMPC_X_Pred[3,1]) + (aMat_C[6,2] * aMPC_X_Pred[3,2]) + (aMat_C[6,3] * aMPC_X_Pred[3,3]) + (aMat_C[6,4] * aMPC_X_Pred[3,4]) + (aMat_C[6,5] * aMPC_X_Pred[3,5]) + (aMat_C[6,6] * aMPC_X_Pred[3,6]) + (aMat_C[6,7] * aMPC_X_Pred[3,7]) + (aMat_C[6,8] * aMPC_X_Pred[3,8]) + (aMat_D[6,1] * aMPC_U_Plan[3,1]) + (aMat_D[6,2] * aMPC_U_Plan[3,2]) + (aMat_D[6,3] * aMPC_U_Plan[3,3]) + (aMat_D[6,4] * aMPC_U_Plan[3,4]) + (aMat_D[6,5] * aMPC_U_Plan[3,5]) + (aMat_D[6,6] * aMPC_U_Plan[3,6]) + (aMat_D[6,7] * aMPC_U_Plan[3,7]) + (aMat_D[6,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,7] := (aMat_C[7,1] * aMPC_X_Pred[3,1]) + (aMat_C[7,2] * aMPC_X_Pred[3,2]) + (aMat_C[7,3] * aMPC_X_Pred[3,3]) + (aMat_C[7,4] * aMPC_X_Pred[3,4]) + (aMat_C[7,5] * aMPC_X_Pred[3,5]) + (aMat_C[7,6] * aMPC_X_Pred[3,6]) + (aMat_C[7,7] * aMPC_X_Pred[3,7]) + (aMat_C[7,8] * aMPC_X_Pred[3,8]) + (aMat_D[7,1] * aMPC_U_Plan[3,1]) + (aMat_D[7,2] * aMPC_U_Plan[3,2]) + (aMat_D[7,3] * aMPC_U_Plan[3,3]) + (aMat_D[7,4] * aMPC_U_Plan[3,4]) + (aMat_D[7,5] * aMPC_U_Plan[3,5]) + (aMat_D[7,6] * aMPC_U_Plan[3,6]) + (aMat_D[7,7] * aMPC_U_Plan[3,7]) + (aMat_D[7,8] * aMPC_U_Plan[3,8]);
aMPC_Y_Pred[3,8] := (aMat_C[8,1] * aMPC_X_Pred[3,1]) + (aMat_C[8,2] * aMPC_X_Pred[3,2]) + (aMat_C[8,3] * aMPC_X_Pred[3,3]) + (aMat_C[8,4] * aMPC_X_Pred[3,4]) + (aMat_C[8,5] * aMPC_X_Pred[3,5]) + (aMat_C[8,6] * aMPC_X_Pred[3,6]) + (aMat_C[8,7] * aMPC_X_Pred[3,7]) + (aMat_C[8,8] * aMPC_X_Pred[3,8]) + (aMat_D[8,1] * aMPC_U_Plan[3,1]) + (aMat_D[8,2] * aMPC_U_Plan[3,2]) + (aMat_D[8,3] * aMPC_U_Plan[3,3]) + (aMat_D[8,4] * aMPC_U_Plan[3,4]) + (aMat_D[8,5] * aMPC_U_Plan[3,5]) + (aMat_D[8,6] * aMPC_U_Plan[3,6]) + (aMat_D[8,7] * aMPC_U_Plan[3,7]) + (aMat_D[8,8] * aMPC_U_Plan[3,8]);

(* --- Horizon Step k=4: State Rollout X[4] = A*X[3] + B*U[4] --- *)
aMPC_X_Pred[4,1] := (aMat_A[1,1] * aMPC_X_Pred[3,1]) + (aMat_A[1,2] * aMPC_X_Pred[3,2]) + (aMat_A[1,3] * aMPC_X_Pred[3,3]) + (aMat_A[1,4] * aMPC_X_Pred[3,4]) + (aMat_A[1,5] * aMPC_X_Pred[3,5]) + (aMat_A[1,6] * aMPC_X_Pred[3,6]) + (aMat_A[1,7] * aMPC_X_Pred[3,7]) + (aMat_A[1,8] * aMPC_X_Pred[3,8]) + (aMat_B[1,1] * aMPC_U_Plan[4,1]) + (aMat_B[1,2] * aMPC_U_Plan[4,2]) + (aMat_B[1,3] * aMPC_U_Plan[4,3]) + (aMat_B[1,4] * aMPC_U_Plan[4,4]) + (aMat_B[1,5] * aMPC_U_Plan[4,5]) + (aMat_B[1,6] * aMPC_U_Plan[4,6]) + (aMat_B[1,7] * aMPC_U_Plan[4,7]) + (aMat_B[1,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,2] := (aMat_A[2,1] * aMPC_X_Pred[3,1]) + (aMat_A[2,2] * aMPC_X_Pred[3,2]) + (aMat_A[2,3] * aMPC_X_Pred[3,3]) + (aMat_A[2,4] * aMPC_X_Pred[3,4]) + (aMat_A[2,5] * aMPC_X_Pred[3,5]) + (aMat_A[2,6] * aMPC_X_Pred[3,6]) + (aMat_A[2,7] * aMPC_X_Pred[3,7]) + (aMat_A[2,8] * aMPC_X_Pred[3,8]) + (aMat_B[2,1] * aMPC_U_Plan[4,1]) + (aMat_B[2,2] * aMPC_U_Plan[4,2]) + (aMat_B[2,3] * aMPC_U_Plan[4,3]) + (aMat_B[2,4] * aMPC_U_Plan[4,4]) + (aMat_B[2,5] * aMPC_U_Plan[4,5]) + (aMat_B[2,6] * aMPC_U_Plan[4,6]) + (aMat_B[2,7] * aMPC_U_Plan[4,7]) + (aMat_B[2,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,3] := (aMat_A[3,1] * aMPC_X_Pred[3,1]) + (aMat_A[3,2] * aMPC_X_Pred[3,2]) + (aMat_A[3,3] * aMPC_X_Pred[3,3]) + (aMat_A[3,4] * aMPC_X_Pred[3,4]) + (aMat_A[3,5] * aMPC_X_Pred[3,5]) + (aMat_A[3,6] * aMPC_X_Pred[3,6]) + (aMat_A[3,7] * aMPC_X_Pred[3,7]) + (aMat_A[3,8] * aMPC_X_Pred[3,8]) + (aMat_B[3,1] * aMPC_U_Plan[4,1]) + (aMat_B[3,2] * aMPC_U_Plan[4,2]) + (aMat_B[3,3] * aMPC_U_Plan[4,3]) + (aMat_B[3,4] * aMPC_U_Plan[4,4]) + (aMat_B[3,5] * aMPC_U_Plan[4,5]) + (aMat_B[3,6] * aMPC_U_Plan[4,6]) + (aMat_B[3,7] * aMPC_U_Plan[4,7]) + (aMat_B[3,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,4] := (aMat_A[4,1] * aMPC_X_Pred[3,1]) + (aMat_A[4,2] * aMPC_X_Pred[3,2]) + (aMat_A[4,3] * aMPC_X_Pred[3,3]) + (aMat_A[4,4] * aMPC_X_Pred[3,4]) + (aMat_A[4,5] * aMPC_X_Pred[3,5]) + (aMat_A[4,6] * aMPC_X_Pred[3,6]) + (aMat_A[4,7] * aMPC_X_Pred[3,7]) + (aMat_A[4,8] * aMPC_X_Pred[3,8]) + (aMat_B[4,1] * aMPC_U_Plan[4,1]) + (aMat_B[4,2] * aMPC_U_Plan[4,2]) + (aMat_B[4,3] * aMPC_U_Plan[4,3]) + (aMat_B[4,4] * aMPC_U_Plan[4,4]) + (aMat_B[4,5] * aMPC_U_Plan[4,5]) + (aMat_B[4,6] * aMPC_U_Plan[4,6]) + (aMat_B[4,7] * aMPC_U_Plan[4,7]) + (aMat_B[4,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,5] := (aMat_A[5,1] * aMPC_X_Pred[3,1]) + (aMat_A[5,2] * aMPC_X_Pred[3,2]) + (aMat_A[5,3] * aMPC_X_Pred[3,3]) + (aMat_A[5,4] * aMPC_X_Pred[3,4]) + (aMat_A[5,5] * aMPC_X_Pred[3,5]) + (aMat_A[5,6] * aMPC_X_Pred[3,6]) + (aMat_A[5,7] * aMPC_X_Pred[3,7]) + (aMat_A[5,8] * aMPC_X_Pred[3,8]) + (aMat_B[5,1] * aMPC_U_Plan[4,1]) + (aMat_B[5,2] * aMPC_U_Plan[4,2]) + (aMat_B[5,3] * aMPC_U_Plan[4,3]) + (aMat_B[5,4] * aMPC_U_Plan[4,4]) + (aMat_B[5,5] * aMPC_U_Plan[4,5]) + (aMat_B[5,6] * aMPC_U_Plan[4,6]) + (aMat_B[5,7] * aMPC_U_Plan[4,7]) + (aMat_B[5,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,6] := (aMat_A[6,1] * aMPC_X_Pred[3,1]) + (aMat_A[6,2] * aMPC_X_Pred[3,2]) + (aMat_A[6,3] * aMPC_X_Pred[3,3]) + (aMat_A[6,4] * aMPC_X_Pred[3,4]) + (aMat_A[6,5] * aMPC_X_Pred[3,5]) + (aMat_A[6,6] * aMPC_X_Pred[3,6]) + (aMat_A[6,7] * aMPC_X_Pred[3,7]) + (aMat_A[6,8] * aMPC_X_Pred[3,8]) + (aMat_B[6,1] * aMPC_U_Plan[4,1]) + (aMat_B[6,2] * aMPC_U_Plan[4,2]) + (aMat_B[6,3] * aMPC_U_Plan[4,3]) + (aMat_B[6,4] * aMPC_U_Plan[4,4]) + (aMat_B[6,5] * aMPC_U_Plan[4,5]) + (aMat_B[6,6] * aMPC_U_Plan[4,6]) + (aMat_B[6,7] * aMPC_U_Plan[4,7]) + (aMat_B[6,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,7] := (aMat_A[7,1] * aMPC_X_Pred[3,1]) + (aMat_A[7,2] * aMPC_X_Pred[3,2]) + (aMat_A[7,3] * aMPC_X_Pred[3,3]) + (aMat_A[7,4] * aMPC_X_Pred[3,4]) + (aMat_A[7,5] * aMPC_X_Pred[3,5]) + (aMat_A[7,6] * aMPC_X_Pred[3,6]) + (aMat_A[7,7] * aMPC_X_Pred[3,7]) + (aMat_A[7,8] * aMPC_X_Pred[3,8]) + (aMat_B[7,1] * aMPC_U_Plan[4,1]) + (aMat_B[7,2] * aMPC_U_Plan[4,2]) + (aMat_B[7,3] * aMPC_U_Plan[4,3]) + (aMat_B[7,4] * aMPC_U_Plan[4,4]) + (aMat_B[7,5] * aMPC_U_Plan[4,5]) + (aMat_B[7,6] * aMPC_U_Plan[4,6]) + (aMat_B[7,7] * aMPC_U_Plan[4,7]) + (aMat_B[7,8] * aMPC_U_Plan[4,8]);
aMPC_X_Pred[4,8] := (aMat_A[8,1] * aMPC_X_Pred[3,1]) + (aMat_A[8,2] * aMPC_X_Pred[3,2]) + (aMat_A[8,3] * aMPC_X_Pred[3,3]) + (aMat_A[8,4] * aMPC_X_Pred[3,4]) + (aMat_A[8,5] * aMPC_X_Pred[3,5]) + (aMat_A[8,6] * aMPC_X_Pred[3,6]) + (aMat_A[8,7] * aMPC_X_Pred[3,7]) + (aMat_A[8,8] * aMPC_X_Pred[3,8]) + (aMat_B[8,1] * aMPC_U_Plan[4,1]) + (aMat_B[8,2] * aMPC_U_Plan[4,2]) + (aMat_B[8,3] * aMPC_U_Plan[4,3]) + (aMat_B[8,4] * aMPC_U_Plan[4,4]) + (aMat_B[8,5] * aMPC_U_Plan[4,5]) + (aMat_B[8,6] * aMPC_U_Plan[4,6]) + (aMat_B[8,7] * aMPC_U_Plan[4,7]) + (aMat_B[8,8] * aMPC_U_Plan[4,8]);
(* Horizon Step k=4: Output Prediction Y[4] = C*X[4] + D*U[4] *)
aMPC_Y_Pred[4,1] := (aMat_C[1,1] * aMPC_X_Pred[4,1]) + (aMat_C[1,2] * aMPC_X_Pred[4,2]) + (aMat_C[1,3] * aMPC_X_Pred[4,3]) + (aMat_C[1,4] * aMPC_X_Pred[4,4]) + (aMat_C[1,5] * aMPC_X_Pred[4,5]) + (aMat_C[1,6] * aMPC_X_Pred[4,6]) + (aMat_C[1,7] * aMPC_X_Pred[4,7]) + (aMat_C[1,8] * aMPC_X_Pred[4,8]) + (aMat_D[1,1] * aMPC_U_Plan[4,1]) + (aMat_D[1,2] * aMPC_U_Plan[4,2]) + (aMat_D[1,3] * aMPC_U_Plan[4,3]) + (aMat_D[1,4] * aMPC_U_Plan[4,4]) + (aMat_D[1,5] * aMPC_U_Plan[4,5]) + (aMat_D[1,6] * aMPC_U_Plan[4,6]) + (aMat_D[1,7] * aMPC_U_Plan[4,7]) + (aMat_D[1,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,2] := (aMat_C[2,1] * aMPC_X_Pred[4,1]) + (aMat_C[2,2] * aMPC_X_Pred[4,2]) + (aMat_C[2,3] * aMPC_X_Pred[4,3]) + (aMat_C[2,4] * aMPC_X_Pred[4,4]) + (aMat_C[2,5] * aMPC_X_Pred[4,5]) + (aMat_C[2,6] * aMPC_X_Pred[4,6]) + (aMat_C[2,7] * aMPC_X_Pred[4,7]) + (aMat_C[2,8] * aMPC_X_Pred[4,8]) + (aMat_D[2,1] * aMPC_U_Plan[4,1]) + (aMat_D[2,2] * aMPC_U_Plan[4,2]) + (aMat_D[2,3] * aMPC_U_Plan[4,3]) + (aMat_D[2,4] * aMPC_U_Plan[4,4]) + (aMat_D[2,5] * aMPC_U_Plan[4,5]) + (aMat_D[2,6] * aMPC_U_Plan[4,6]) + (aMat_D[2,7] * aMPC_U_Plan[4,7]) + (aMat_D[2,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,3] := (aMat_C[3,1] * aMPC_X_Pred[4,1]) + (aMat_C[3,2] * aMPC_X_Pred[4,2]) + (aMat_C[3,3] * aMPC_X_Pred[4,3]) + (aMat_C[3,4] * aMPC_X_Pred[4,4]) + (aMat_C[3,5] * aMPC_X_Pred[4,5]) + (aMat_C[3,6] * aMPC_X_Pred[4,6]) + (aMat_C[3,7] * aMPC_X_Pred[4,7]) + (aMat_C[3,8] * aMPC_X_Pred[4,8]) + (aMat_D[3,1] * aMPC_U_Plan[4,1]) + (aMat_D[3,2] * aMPC_U_Plan[4,2]) + (aMat_D[3,3] * aMPC_U_Plan[4,3]) + (aMat_D[3,4] * aMPC_U_Plan[4,4]) + (aMat_D[3,5] * aMPC_U_Plan[4,5]) + (aMat_D[3,6] * aMPC_U_Plan[4,6]) + (aMat_D[3,7] * aMPC_U_Plan[4,7]) + (aMat_D[3,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,4] := (aMat_C[4,1] * aMPC_X_Pred[4,1]) + (aMat_C[4,2] * aMPC_X_Pred[4,2]) + (aMat_C[4,3] * aMPC_X_Pred[4,3]) + (aMat_C[4,4] * aMPC_X_Pred[4,4]) + (aMat_C[4,5] * aMPC_X_Pred[4,5]) + (aMat_C[4,6] * aMPC_X_Pred[4,6]) + (aMat_C[4,7] * aMPC_X_Pred[4,7]) + (aMat_C[4,8] * aMPC_X_Pred[4,8]) + (aMat_D[4,1] * aMPC_U_Plan[4,1]) + (aMat_D[4,2] * aMPC_U_Plan[4,2]) + (aMat_D[4,3] * aMPC_U_Plan[4,3]) + (aMat_D[4,4] * aMPC_U_Plan[4,4]) + (aMat_D[4,5] * aMPC_U_Plan[4,5]) + (aMat_D[4,6] * aMPC_U_Plan[4,6]) + (aMat_D[4,7] * aMPC_U_Plan[4,7]) + (aMat_D[4,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,5] := (aMat_C[5,1] * aMPC_X_Pred[4,1]) + (aMat_C[5,2] * aMPC_X_Pred[4,2]) + (aMat_C[5,3] * aMPC_X_Pred[4,3]) + (aMat_C[5,4] * aMPC_X_Pred[4,4]) + (aMat_C[5,5] * aMPC_X_Pred[4,5]) + (aMat_C[5,6] * aMPC_X_Pred[4,6]) + (aMat_C[5,7] * aMPC_X_Pred[4,7]) + (aMat_C[5,8] * aMPC_X_Pred[4,8]) + (aMat_D[5,1] * aMPC_U_Plan[4,1]) + (aMat_D[5,2] * aMPC_U_Plan[4,2]) + (aMat_D[5,3] * aMPC_U_Plan[4,3]) + (aMat_D[5,4] * aMPC_U_Plan[4,4]) + (aMat_D[5,5] * aMPC_U_Plan[4,5]) + (aMat_D[5,6] * aMPC_U_Plan[4,6]) + (aMat_D[5,7] * aMPC_U_Plan[4,7]) + (aMat_D[5,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,6] := (aMat_C[6,1] * aMPC_X_Pred[4,1]) + (aMat_C[6,2] * aMPC_X_Pred[4,2]) + (aMat_C[6,3] * aMPC_X_Pred[4,3]) + (aMat_C[6,4] * aMPC_X_Pred[4,4]) + (aMat_C[6,5] * aMPC_X_Pred[4,5]) + (aMat_C[6,6] * aMPC_X_Pred[4,6]) + (aMat_C[6,7] * aMPC_X_Pred[4,7]) + (aMat_C[6,8] * aMPC_X_Pred[4,8]) + (aMat_D[6,1] * aMPC_U_Plan[4,1]) + (aMat_D[6,2] * aMPC_U_Plan[4,2]) + (aMat_D[6,3] * aMPC_U_Plan[4,3]) + (aMat_D[6,4] * aMPC_U_Plan[4,4]) + (aMat_D[6,5] * aMPC_U_Plan[4,5]) + (aMat_D[6,6] * aMPC_U_Plan[4,6]) + (aMat_D[6,7] * aMPC_U_Plan[4,7]) + (aMat_D[6,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,7] := (aMat_C[7,1] * aMPC_X_Pred[4,1]) + (aMat_C[7,2] * aMPC_X_Pred[4,2]) + (aMat_C[7,3] * aMPC_X_Pred[4,3]) + (aMat_C[7,4] * aMPC_X_Pred[4,4]) + (aMat_C[7,5] * aMPC_X_Pred[4,5]) + (aMat_C[7,6] * aMPC_X_Pred[4,6]) + (aMat_C[7,7] * aMPC_X_Pred[4,7]) + (aMat_C[7,8] * aMPC_X_Pred[4,8]) + (aMat_D[7,1] * aMPC_U_Plan[4,1]) + (aMat_D[7,2] * aMPC_U_Plan[4,2]) + (aMat_D[7,3] * aMPC_U_Plan[4,3]) + (aMat_D[7,4] * aMPC_U_Plan[4,4]) + (aMat_D[7,5] * aMPC_U_Plan[4,5]) + (aMat_D[7,6] * aMPC_U_Plan[4,6]) + (aMat_D[7,7] * aMPC_U_Plan[4,7]) + (aMat_D[7,8] * aMPC_U_Plan[4,8]);
aMPC_Y_Pred[4,8] := (aMat_C[8,1] * aMPC_X_Pred[4,1]) + (aMat_C[8,2] * aMPC_X_Pred[4,2]) + (aMat_C[8,3] * aMPC_X_Pred[4,3]) + (aMat_C[8,4] * aMPC_X_Pred[4,4]) + (aMat_C[8,5] * aMPC_X_Pred[4,5]) + (aMat_C[8,6] * aMPC_X_Pred[4,6]) + (aMat_C[8,7] * aMPC_X_Pred[4,7]) + (aMat_C[8,8] * aMPC_X_Pred[4,8]) + (aMat_D[8,1] * aMPC_U_Plan[4,1]) + (aMat_D[8,2] * aMPC_U_Plan[4,2]) + (aMat_D[8,3] * aMPC_U_Plan[4,3]) + (aMat_D[8,4] * aMPC_U_Plan[4,4]) + (aMat_D[8,5] * aMPC_U_Plan[4,5]) + (aMat_D[8,6] * aMPC_U_Plan[4,6]) + (aMat_D[8,7] * aMPC_U_Plan[4,7]) + (aMat_D[8,8] * aMPC_U_Plan[4,8]);

(* --- Horizon Step k=5: State Rollout X[5] = A*X[4] + B*U[5] --- *)
aMPC_X_Pred[5,1] := (aMat_A[1,1] * aMPC_X_Pred[4,1]) + (aMat_A[1,2] * aMPC_X_Pred[4,2]) + (aMat_A[1,3] * aMPC_X_Pred[4,3]) + (aMat_A[1,4] * aMPC_X_Pred[4,4]) + (aMat_A[1,5] * aMPC_X_Pred[4,5]) + (aMat_A[1,6] * aMPC_X_Pred[4,6]) + (aMat_A[1,7] * aMPC_X_Pred[4,7]) + (aMat_A[1,8] * aMPC_X_Pred[4,8]) + (aMat_B[1,1] * aMPC_U_Plan[5,1]) + (aMat_B[1,2] * aMPC_U_Plan[5,2]) + (aMat_B[1,3] * aMPC_U_Plan[5,3]) + (aMat_B[1,4] * aMPC_U_Plan[5,4]) + (aMat_B[1,5] * aMPC_U_Plan[5,5]) + (aMat_B[1,6] * aMPC_U_Plan[5,6]) + (aMat_B[1,7] * aMPC_U_Plan[5,7]) + (aMat_B[1,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,2] := (aMat_A[2,1] * aMPC_X_Pred[4,1]) + (aMat_A[2,2] * aMPC_X_Pred[4,2]) + (aMat_A[2,3] * aMPC_X_Pred[4,3]) + (aMat_A[2,4] * aMPC_X_Pred[4,4]) + (aMat_A[2,5] * aMPC_X_Pred[4,5]) + (aMat_A[2,6] * aMPC_X_Pred[4,6]) + (aMat_A[2,7] * aMPC_X_Pred[4,7]) + (aMat_A[2,8] * aMPC_X_Pred[4,8]) + (aMat_B[2,1] * aMPC_U_Plan[5,1]) + (aMat_B[2,2] * aMPC_U_Plan[5,2]) + (aMat_B[2,3] * aMPC_U_Plan[5,3]) + (aMat_B[2,4] * aMPC_U_Plan[5,4]) + (aMat_B[2,5] * aMPC_U_Plan[5,5]) + (aMat_B[2,6] * aMPC_U_Plan[5,6]) + (aMat_B[2,7] * aMPC_U_Plan[5,7]) + (aMat_B[2,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,3] := (aMat_A[3,1] * aMPC_X_Pred[4,1]) + (aMat_A[3,2] * aMPC_X_Pred[4,2]) + (aMat_A[3,3] * aMPC_X_Pred[4,3]) + (aMat_A[3,4] * aMPC_X_Pred[4,4]) + (aMat_A[3,5] * aMPC_X_Pred[4,5]) + (aMat_A[3,6] * aMPC_X_Pred[4,6]) + (aMat_A[3,7] * aMPC_X_Pred[4,7]) + (aMat_A[3,8] * aMPC_X_Pred[4,8]) + (aMat_B[3,1] * aMPC_U_Plan[5,1]) + (aMat_B[3,2] * aMPC_U_Plan[5,2]) + (aMat_B[3,3] * aMPC_U_Plan[5,3]) + (aMat_B[3,4] * aMPC_U_Plan[5,4]) + (aMat_B[3,5] * aMPC_U_Plan[5,5]) + (aMat_B[3,6] * aMPC_U_Plan[5,6]) + (aMat_B[3,7] * aMPC_U_Plan[5,7]) + (aMat_B[3,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,4] := (aMat_A[4,1] * aMPC_X_Pred[4,1]) + (aMat_A[4,2] * aMPC_X_Pred[4,2]) + (aMat_A[4,3] * aMPC_X_Pred[4,3]) + (aMat_A[4,4] * aMPC_X_Pred[4,4]) + (aMat_A[4,5] * aMPC_X_Pred[4,5]) + (aMat_A[4,6] * aMPC_X_Pred[4,6]) + (aMat_A[4,7] * aMPC_X_Pred[4,7]) + (aMat_A[4,8] * aMPC_X_Pred[4,8]) + (aMat_B[4,1] * aMPC_U_Plan[5,1]) + (aMat_B[4,2] * aMPC_U_Plan[5,2]) + (aMat_B[4,3] * aMPC_U_Plan[5,3]) + (aMat_B[4,4] * aMPC_U_Plan[5,4]) + (aMat_B[4,5] * aMPC_U_Plan[5,5]) + (aMat_B[4,6] * aMPC_U_Plan[5,6]) + (aMat_B[4,7] * aMPC_U_Plan[5,7]) + (aMat_B[4,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,5] := (aMat_A[5,1] * aMPC_X_Pred[4,1]) + (aMat_A[5,2] * aMPC_X_Pred[4,2]) + (aMat_A[5,3] * aMPC_X_Pred[4,3]) + (aMat_A[5,4] * aMPC_X_Pred[4,4]) + (aMat_A[5,5] * aMPC_X_Pred[4,5]) + (aMat_A[5,6] * aMPC_X_Pred[4,6]) + (aMat_A[5,7] * aMPC_X_Pred[4,7]) + (aMat_A[5,8] * aMPC_X_Pred[4,8]) + (aMat_B[5,1] * aMPC_U_Plan[5,1]) + (aMat_B[5,2] * aMPC_U_Plan[5,2]) + (aMat_B[5,3] * aMPC_U_Plan[5,3]) + (aMat_B[5,4] * aMPC_U_Plan[5,4]) + (aMat_B[5,5] * aMPC_U_Plan[5,5]) + (aMat_B[5,6] * aMPC_U_Plan[5,6]) + (aMat_B[5,7] * aMPC_U_Plan[5,7]) + (aMat_B[5,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,6] := (aMat_A[6,1] * aMPC_X_Pred[4,1]) + (aMat_A[6,2] * aMPC_X_Pred[4,2]) + (aMat_A[6,3] * aMPC_X_Pred[4,3]) + (aMat_A[6,4] * aMPC_X_Pred[4,4]) + (aMat_A[6,5] * aMPC_X_Pred[4,5]) + (aMat_A[6,6] * aMPC_X_Pred[4,6]) + (aMat_A[6,7] * aMPC_X_Pred[4,7]) + (aMat_A[6,8] * aMPC_X_Pred[4,8]) + (aMat_B[6,1] * aMPC_U_Plan[5,1]) + (aMat_B[6,2] * aMPC_U_Plan[5,2]) + (aMat_B[6,3] * aMPC_U_Plan[5,3]) + (aMat_B[6,4] * aMPC_U_Plan[5,4]) + (aMat_B[6,5] * aMPC_U_Plan[5,5]) + (aMat_B[6,6] * aMPC_U_Plan[5,6]) + (aMat_B[6,7] * aMPC_U_Plan[5,7]) + (aMat_B[6,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,7] := (aMat_A[7,1] * aMPC_X_Pred[4,1]) + (aMat_A[7,2] * aMPC_X_Pred[4,2]) + (aMat_A[7,3] * aMPC_X_Pred[4,3]) + (aMat_A[7,4] * aMPC_X_Pred[4,4]) + (aMat_A[7,5] * aMPC_X_Pred[4,5]) + (aMat_A[7,6] * aMPC_X_Pred[4,6]) + (aMat_A[7,7] * aMPC_X_Pred[4,7]) + (aMat_A[7,8] * aMPC_X_Pred[4,8]) + (aMat_B[7,1] * aMPC_U_Plan[5,1]) + (aMat_B[7,2] * aMPC_U_Plan[5,2]) + (aMat_B[7,3] * aMPC_U_Plan[5,3]) + (aMat_B[7,4] * aMPC_U_Plan[5,4]) + (aMat_B[7,5] * aMPC_U_Plan[5,5]) + (aMat_B[7,6] * aMPC_U_Plan[5,6]) + (aMat_B[7,7] * aMPC_U_Plan[5,7]) + (aMat_B[7,8] * aMPC_U_Plan[5,8]);
aMPC_X_Pred[5,8] := (aMat_A[8,1] * aMPC_X_Pred[4,1]) + (aMat_A[8,2] * aMPC_X_Pred[4,2]) + (aMat_A[8,3] * aMPC_X_Pred[4,3]) + (aMat_A[8,4] * aMPC_X_Pred[4,4]) + (aMat_A[8,5] * aMPC_X_Pred[4,5]) + (aMat_A[8,6] * aMPC_X_Pred[4,6]) + (aMat_A[8,7] * aMPC_X_Pred[4,7]) + (aMat_A[8,8] * aMPC_X_Pred[4,8]) + (aMat_B[8,1] * aMPC_U_Plan[5,1]) + (aMat_B[8,2] * aMPC_U_Plan[5,2]) + (aMat_B[8,3] * aMPC_U_Plan[5,3]) + (aMat_B[8,4] * aMPC_U_Plan[5,4]) + (aMat_B[8,5] * aMPC_U_Plan[5,5]) + (aMat_B[8,6] * aMPC_U_Plan[5,6]) + (aMat_B[8,7] * aMPC_U_Plan[5,7]) + (aMat_B[8,8] * aMPC_U_Plan[5,8]);
(* Horizon Step k=5: Output Prediction Y[5] = C*X[5] + D*U[5] *)
aMPC_Y_Pred[5,1] := (aMat_C[1,1] * aMPC_X_Pred[5,1]) + (aMat_C[1,2] * aMPC_X_Pred[5,2]) + (aMat_C[1,3] * aMPC_X_Pred[5,3]) + (aMat_C[1,4] * aMPC_X_Pred[5,4]) + (aMat_C[1,5] * aMPC_X_Pred[5,5]) + (aMat_C[1,6] * aMPC_X_Pred[5,6]) + (aMat_C[1,7] * aMPC_X_Pred[5,7]) + (aMat_C[1,8] * aMPC_X_Pred[5,8]) + (aMat_D[1,1] * aMPC_U_Plan[5,1]) + (aMat_D[1,2] * aMPC_U_Plan[5,2]) + (aMat_D[1,3] * aMPC_U_Plan[5,3]) + (aMat_D[1,4] * aMPC_U_Plan[5,4]) + (aMat_D[1,5] * aMPC_U_Plan[5,5]) + (aMat_D[1,6] * aMPC_U_Plan[5,6]) + (aMat_D[1,7] * aMPC_U_Plan[5,7]) + (aMat_D[1,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,2] := (aMat_C[2,1] * aMPC_X_Pred[5,1]) + (aMat_C[2,2] * aMPC_X_Pred[5,2]) + (aMat_C[2,3] * aMPC_X_Pred[5,3]) + (aMat_C[2,4] * aMPC_X_Pred[5,4]) + (aMat_C[2,5] * aMPC_X_Pred[5,5]) + (aMat_C[2,6] * aMPC_X_Pred[5,6]) + (aMat_C[2,7] * aMPC_X_Pred[5,7]) + (aMat_C[2,8] * aMPC_X_Pred[5,8]) + (aMat_D[2,1] * aMPC_U_Plan[5,1]) + (aMat_D[2,2] * aMPC_U_Plan[5,2]) + (aMat_D[2,3] * aMPC_U_Plan[5,3]) + (aMat_D[2,4] * aMPC_U_Plan[5,4]) + (aMat_D[2,5] * aMPC_U_Plan[5,5]) + (aMat_D[2,6] * aMPC_U_Plan[5,6]) + (aMat_D[2,7] * aMPC_U_Plan[5,7]) + (aMat_D[2,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,3] := (aMat_C[3,1] * aMPC_X_Pred[5,1]) + (aMat_C[3,2] * aMPC_X_Pred[5,2]) + (aMat_C[3,3] * aMPC_X_Pred[5,3]) + (aMat_C[3,4] * aMPC_X_Pred[5,4]) + (aMat_C[3,5] * aMPC_X_Pred[5,5]) + (aMat_C[3,6] * aMPC_X_Pred[5,6]) + (aMat_C[3,7] * aMPC_X_Pred[5,7]) + (aMat_C[3,8] * aMPC_X_Pred[5,8]) + (aMat_D[3,1] * aMPC_U_Plan[5,1]) + (aMat_D[3,2] * aMPC_U_Plan[5,2]) + (aMat_D[3,3] * aMPC_U_Plan[5,3]) + (aMat_D[3,4] * aMPC_U_Plan[5,4]) + (aMat_D[3,5] * aMPC_U_Plan[5,5]) + (aMat_D[3,6] * aMPC_U_Plan[5,6]) + (aMat_D[3,7] * aMPC_U_Plan[5,7]) + (aMat_D[3,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,4] := (aMat_C[4,1] * aMPC_X_Pred[5,1]) + (aMat_C[4,2] * aMPC_X_Pred[5,2]) + (aMat_C[4,3] * aMPC_X_Pred[5,3]) + (aMat_C[4,4] * aMPC_X_Pred[5,4]) + (aMat_C[4,5] * aMPC_X_Pred[5,5]) + (aMat_C[4,6] * aMPC_X_Pred[5,6]) + (aMat_C[4,7] * aMPC_X_Pred[5,7]) + (aMat_C[4,8] * aMPC_X_Pred[5,8]) + (aMat_D[4,1] * aMPC_U_Plan[5,1]) + (aMat_D[4,2] * aMPC_U_Plan[5,2]) + (aMat_D[4,3] * aMPC_U_Plan[5,3]) + (aMat_D[4,4] * aMPC_U_Plan[5,4]) + (aMat_D[4,5] * aMPC_U_Plan[5,5]) + (aMat_D[4,6] * aMPC_U_Plan[5,6]) + (aMat_D[4,7] * aMPC_U_Plan[5,7]) + (aMat_D[4,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,5] := (aMat_C[5,1] * aMPC_X_Pred[5,1]) + (aMat_C[5,2] * aMPC_X_Pred[5,2]) + (aMat_C[5,3] * aMPC_X_Pred[5,3]) + (aMat_C[5,4] * aMPC_X_Pred[5,4]) + (aMat_C[5,5] * aMPC_X_Pred[5,5]) + (aMat_C[5,6] * aMPC_X_Pred[5,6]) + (aMat_C[5,7] * aMPC_X_Pred[5,7]) + (aMat_C[5,8] * aMPC_X_Pred[5,8]) + (aMat_D[5,1] * aMPC_U_Plan[5,1]) + (aMat_D[5,2] * aMPC_U_Plan[5,2]) + (aMat_D[5,3] * aMPC_U_Plan[5,3]) + (aMat_D[5,4] * aMPC_U_Plan[5,4]) + (aMat_D[5,5] * aMPC_U_Plan[5,5]) + (aMat_D[5,6] * aMPC_U_Plan[5,6]) + (aMat_D[5,7] * aMPC_U_Plan[5,7]) + (aMat_D[5,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,6] := (aMat_C[6,1] * aMPC_X_Pred[5,1]) + (aMat_C[6,2] * aMPC_X_Pred[5,2]) + (aMat_C[6,3] * aMPC_X_Pred[5,3]) + (aMat_C[6,4] * aMPC_X_Pred[5,4]) + (aMat_C[6,5] * aMPC_X_Pred[5,5]) + (aMat_C[6,6] * aMPC_X_Pred[5,6]) + (aMat_C[6,7] * aMPC_X_Pred[5,7]) + (aMat_C[6,8] * aMPC_X_Pred[5,8]) + (aMat_D[6,1] * aMPC_U_Plan[5,1]) + (aMat_D[6,2] * aMPC_U_Plan[5,2]) + (aMat_D[6,3] * aMPC_U_Plan[5,3]) + (aMat_D[6,4] * aMPC_U_Plan[5,4]) + (aMat_D[6,5] * aMPC_U_Plan[5,5]) + (aMat_D[6,6] * aMPC_U_Plan[5,6]) + (aMat_D[6,7] * aMPC_U_Plan[5,7]) + (aMat_D[6,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,7] := (aMat_C[7,1] * aMPC_X_Pred[5,1]) + (aMat_C[7,2] * aMPC_X_Pred[5,2]) + (aMat_C[7,3] * aMPC_X_Pred[5,3]) + (aMat_C[7,4] * aMPC_X_Pred[5,4]) + (aMat_C[7,5] * aMPC_X_Pred[5,5]) + (aMat_C[7,6] * aMPC_X_Pred[5,6]) + (aMat_C[7,7] * aMPC_X_Pred[5,7]) + (aMat_C[7,8] * aMPC_X_Pred[5,8]) + (aMat_D[7,1] * aMPC_U_Plan[5,1]) + (aMat_D[7,2] * aMPC_U_Plan[5,2]) + (aMat_D[7,3] * aMPC_U_Plan[5,3]) + (aMat_D[7,4] * aMPC_U_Plan[5,4]) + (aMat_D[7,5] * aMPC_U_Plan[5,5]) + (aMat_D[7,6] * aMPC_U_Plan[5,6]) + (aMat_D[7,7] * aMPC_U_Plan[5,7]) + (aMat_D[7,8] * aMPC_U_Plan[5,8]);
aMPC_Y_Pred[5,8] := (aMat_C[8,1] * aMPC_X_Pred[5,1]) + (aMat_C[8,2] * aMPC_X_Pred[5,2]) + (aMat_C[8,3] * aMPC_X_Pred[5,3]) + (aMat_C[8,4] * aMPC_X_Pred[5,4]) + (aMat_C[8,5] * aMPC_X_Pred[5,5]) + (aMat_C[8,6] * aMPC_X_Pred[5,6]) + (aMat_C[8,7] * aMPC_X_Pred[5,7]) + (aMat_C[8,8] * aMPC_X_Pred[5,8]) + (aMat_D[8,1] * aMPC_U_Plan[5,1]) + (aMat_D[8,2] * aMPC_U_Plan[5,2]) + (aMat_D[8,3] * aMPC_U_Plan[5,3]) + (aMat_D[8,4] * aMPC_U_Plan[5,4]) + (aMat_D[8,5] * aMPC_U_Plan[5,5]) + (aMat_D[8,6] * aMPC_U_Plan[5,6]) + (aMat_D[8,7] * aMPC_U_Plan[5,7]) + (aMat_D[8,8] * aMPC_U_Plan[5,8]);

(* --- Horizon Step k=6: State Rollout X[6] = A*X[5] + B*U[6] --- *)
aMPC_X_Pred[6,1] := (aMat_A[1,1] * aMPC_X_Pred[5,1]) + (aMat_A[1,2] * aMPC_X_Pred[5,2]) + (aMat_A[1,3] * aMPC_X_Pred[5,3]) + (aMat_A[1,4] * aMPC_X_Pred[5,4]) + (aMat_A[1,5] * aMPC_X_Pred[5,5]) + (aMat_A[1,6] * aMPC_X_Pred[5,6]) + (aMat_A[1,7] * aMPC_X_Pred[5,7]) + (aMat_A[1,8] * aMPC_X_Pred[5,8]) + (aMat_B[1,1] * aMPC_U_Plan[6,1]) + (aMat_B[1,2] * aMPC_U_Plan[6,2]) + (aMat_B[1,3] * aMPC_U_Plan[6,3]) + (aMat_B[1,4] * aMPC_U_Plan[6,4]) + (aMat_B[1,5] * aMPC_U_Plan[6,5]) + (aMat_B[1,6] * aMPC_U_Plan[6,6]) + (aMat_B[1,7] * aMPC_U_Plan[6,7]) + (aMat_B[1,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,2] := (aMat_A[2,1] * aMPC_X_Pred[5,1]) + (aMat_A[2,2] * aMPC_X_Pred[5,2]) + (aMat_A[2,3] * aMPC_X_Pred[5,3]) + (aMat_A[2,4] * aMPC_X_Pred[5,4]) + (aMat_A[2,5] * aMPC_X_Pred[5,5]) + (aMat_A[2,6] * aMPC_X_Pred[5,6]) + (aMat_A[2,7] * aMPC_X_Pred[5,7]) + (aMat_A[2,8] * aMPC_X_Pred[5,8]) + (aMat_B[2,1] * aMPC_U_Plan[6,1]) + (aMat_B[2,2] * aMPC_U_Plan[6,2]) + (aMat_B[2,3] * aMPC_U_Plan[6,3]) + (aMat_B[2,4] * aMPC_U_Plan[6,4]) + (aMat_B[2,5] * aMPC_U_Plan[6,5]) + (aMat_B[2,6] * aMPC_U_Plan[6,6]) + (aMat_B[2,7] * aMPC_U_Plan[6,7]) + (aMat_B[2,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,3] := (aMat_A[3,1] * aMPC_X_Pred[5,1]) + (aMat_A[3,2] * aMPC_X_Pred[5,2]) + (aMat_A[3,3] * aMPC_X_Pred[5,3]) + (aMat_A[3,4] * aMPC_X_Pred[5,4]) + (aMat_A[3,5] * aMPC_X_Pred[5,5]) + (aMat_A[3,6] * aMPC_X_Pred[5,6]) + (aMat_A[3,7] * aMPC_X_Pred[5,7]) + (aMat_A[3,8] * aMPC_X_Pred[5,8]) + (aMat_B[3,1] * aMPC_U_Plan[6,1]) + (aMat_B[3,2] * aMPC_U_Plan[6,2]) + (aMat_B[3,3] * aMPC_U_Plan[6,3]) + (aMat_B[3,4] * aMPC_U_Plan[6,4]) + (aMat_B[3,5] * aMPC_U_Plan[6,5]) + (aMat_B[3,6] * aMPC_U_Plan[6,6]) + (aMat_B[3,7] * aMPC_U_Plan[6,7]) + (aMat_B[3,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,4] := (aMat_A[4,1] * aMPC_X_Pred[5,1]) + (aMat_A[4,2] * aMPC_X_Pred[5,2]) + (aMat_A[4,3] * aMPC_X_Pred[5,3]) + (aMat_A[4,4] * aMPC_X_Pred[5,4]) + (aMat_A[4,5] * aMPC_X_Pred[5,5]) + (aMat_A[4,6] * aMPC_X_Pred[5,6]) + (aMat_A[4,7] * aMPC_X_Pred[5,7]) + (aMat_A[4,8] * aMPC_X_Pred[5,8]) + (aMat_B[4,1] * aMPC_U_Plan[6,1]) + (aMat_B[4,2] * aMPC_U_Plan[6,2]) + (aMat_B[4,3] * aMPC_U_Plan[6,3]) + (aMat_B[4,4] * aMPC_U_Plan[6,4]) + (aMat_B[4,5] * aMPC_U_Plan[6,5]) + (aMat_B[4,6] * aMPC_U_Plan[6,6]) + (aMat_B[4,7] * aMPC_U_Plan[6,7]) + (aMat_B[4,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,5] := (aMat_A[5,1] * aMPC_X_Pred[5,1]) + (aMat_A[5,2] * aMPC_X_Pred[5,2]) + (aMat_A[5,3] * aMPC_X_Pred[5,3]) + (aMat_A[5,4] * aMPC_X_Pred[5,4]) + (aMat_A[5,5] * aMPC_X_Pred[5,5]) + (aMat_A[5,6] * aMPC_X_Pred[5,6]) + (aMat_A[5,7] * aMPC_X_Pred[5,7]) + (aMat_A[5,8] * aMPC_X_Pred[5,8]) + (aMat_B[5,1] * aMPC_U_Plan[6,1]) + (aMat_B[5,2] * aMPC_U_Plan[6,2]) + (aMat_B[5,3] * aMPC_U_Plan[6,3]) + (aMat_B[5,4] * aMPC_U_Plan[6,4]) + (aMat_B[5,5] * aMPC_U_Plan[6,5]) + (aMat_B[5,6] * aMPC_U_Plan[6,6]) + (aMat_B[5,7] * aMPC_U_Plan[6,7]) + (aMat_B[5,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,6] := (aMat_A[6,1] * aMPC_X_Pred[5,1]) + (aMat_A[6,2] * aMPC_X_Pred[5,2]) + (aMat_A[6,3] * aMPC_X_Pred[5,3]) + (aMat_A[6,4] * aMPC_X_Pred[5,4]) + (aMat_A[6,5] * aMPC_X_Pred[5,5]) + (aMat_A[6,6] * aMPC_X_Pred[5,6]) + (aMat_A[6,7] * aMPC_X_Pred[5,7]) + (aMat_A[6,8] * aMPC_X_Pred[5,8]) + (aMat_B[6,1] * aMPC_U_Plan[6,1]) + (aMat_B[6,2] * aMPC_U_Plan[6,2]) + (aMat_B[6,3] * aMPC_U_Plan[6,3]) + (aMat_B[6,4] * aMPC_U_Plan[6,4]) + (aMat_B[6,5] * aMPC_U_Plan[6,5]) + (aMat_B[6,6] * aMPC_U_Plan[6,6]) + (aMat_B[6,7] * aMPC_U_Plan[6,7]) + (aMat_B[6,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,7] := (aMat_A[7,1] * aMPC_X_Pred[5,1]) + (aMat_A[7,2] * aMPC_X_Pred[5,2]) + (aMat_A[7,3] * aMPC_X_Pred[5,3]) + (aMat_A[7,4] * aMPC_X_Pred[5,4]) + (aMat_A[7,5] * aMPC_X_Pred[5,5]) + (aMat_A[7,6] * aMPC_X_Pred[5,6]) + (aMat_A[7,7] * aMPC_X_Pred[5,7]) + (aMat_A[7,8] * aMPC_X_Pred[5,8]) + (aMat_B[7,1] * aMPC_U_Plan[6,1]) + (aMat_B[7,2] * aMPC_U_Plan[6,2]) + (aMat_B[7,3] * aMPC_U_Plan[6,3]) + (aMat_B[7,4] * aMPC_U_Plan[6,4]) + (aMat_B[7,5] * aMPC_U_Plan[6,5]) + (aMat_B[7,6] * aMPC_U_Plan[6,6]) + (aMat_B[7,7] * aMPC_U_Plan[6,7]) + (aMat_B[7,8] * aMPC_U_Plan[6,8]);
aMPC_X_Pred[6,8] := (aMat_A[8,1] * aMPC_X_Pred[5,1]) + (aMat_A[8,2] * aMPC_X_Pred[5,2]) + (aMat_A[8,3] * aMPC_X_Pred[5,3]) + (aMat_A[8,4] * aMPC_X_Pred[5,4]) + (aMat_A[8,5] * aMPC_X_Pred[5,5]) + (aMat_A[8,6] * aMPC_X_Pred[5,6]) + (aMat_A[8,7] * aMPC_X_Pred[5,7]) + (aMat_A[8,8] * aMPC_X_Pred[5,8]) + (aMat_B[8,1] * aMPC_U_Plan[6,1]) + (aMat_B[8,2] * aMPC_U_Plan[6,2]) + (aMat_B[8,3] * aMPC_U_Plan[6,3]) + (aMat_B[8,4] * aMPC_U_Plan[6,4]) + (aMat_B[8,5] * aMPC_U_Plan[6,5]) + (aMat_B[8,6] * aMPC_U_Plan[6,6]) + (aMat_B[8,7] * aMPC_U_Plan[6,7]) + (aMat_B[8,8] * aMPC_U_Plan[6,8]);
(* Horizon Step k=6: Output Prediction Y[6] = C*X[6] + D*U[6] *)
aMPC_Y_Pred[6,1] := (aMat_C[1,1] * aMPC_X_Pred[6,1]) + (aMat_C[1,2] * aMPC_X_Pred[6,2]) + (aMat_C[1,3] * aMPC_X_Pred[6,3]) + (aMat_C[1,4] * aMPC_X_Pred[6,4]) + (aMat_C[1,5] * aMPC_X_Pred[6,5]) + (aMat_C[1,6] * aMPC_X_Pred[6,6]) + (aMat_C[1,7] * aMPC_X_Pred[6,7]) + (aMat_C[1,8] * aMPC_X_Pred[6,8]) + (aMat_D[1,1] * aMPC_U_Plan[6,1]) + (aMat_D[1,2] * aMPC_U_Plan[6,2]) + (aMat_D[1,3] * aMPC_U_Plan[6,3]) + (aMat_D[1,4] * aMPC_U_Plan[6,4]) + (aMat_D[1,5] * aMPC_U_Plan[6,5]) + (aMat_D[1,6] * aMPC_U_Plan[6,6]) + (aMat_D[1,7] * aMPC_U_Plan[6,7]) + (aMat_D[1,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,2] := (aMat_C[2,1] * aMPC_X_Pred[6,1]) + (aMat_C[2,2] * aMPC_X_Pred[6,2]) + (aMat_C[2,3] * aMPC_X_Pred[6,3]) + (aMat_C[2,4] * aMPC_X_Pred[6,4]) + (aMat_C[2,5] * aMPC_X_Pred[6,5]) + (aMat_C[2,6] * aMPC_X_Pred[6,6]) + (aMat_C[2,7] * aMPC_X_Pred[6,7]) + (aMat_C[2,8] * aMPC_X_Pred[6,8]) + (aMat_D[2,1] * aMPC_U_Plan[6,1]) + (aMat_D[2,2] * aMPC_U_Plan[6,2]) + (aMat_D[2,3] * aMPC_U_Plan[6,3]) + (aMat_D[2,4] * aMPC_U_Plan[6,4]) + (aMat_D[2,5] * aMPC_U_Plan[6,5]) + (aMat_D[2,6] * aMPC_U_Plan[6,6]) + (aMat_D[2,7] * aMPC_U_Plan[6,7]) + (aMat_D[2,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,3] := (aMat_C[3,1] * aMPC_X_Pred[6,1]) + (aMat_C[3,2] * aMPC_X_Pred[6,2]) + (aMat_C[3,3] * aMPC_X_Pred[6,3]) + (aMat_C[3,4] * aMPC_X_Pred[6,4]) + (aMat_C[3,5] * aMPC_X_Pred[6,5]) + (aMat_C[3,6] * aMPC_X_Pred[6,6]) + (aMat_C[3,7] * aMPC_X_Pred[6,7]) + (aMat_C[3,8] * aMPC_X_Pred[6,8]) + (aMat_D[3,1] * aMPC_U_Plan[6,1]) + (aMat_D[3,2] * aMPC_U_Plan[6,2]) + (aMat_D[3,3] * aMPC_U_Plan[6,3]) + (aMat_D[3,4] * aMPC_U_Plan[6,4]) + (aMat_D[3,5] * aMPC_U_Plan[6,5]) + (aMat_D[3,6] * aMPC_U_Plan[6,6]) + (aMat_D[3,7] * aMPC_U_Plan[6,7]) + (aMat_D[3,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,4] := (aMat_C[4,1] * aMPC_X_Pred[6,1]) + (aMat_C[4,2] * aMPC_X_Pred[6,2]) + (aMat_C[4,3] * aMPC_X_Pred[6,3]) + (aMat_C[4,4] * aMPC_X_Pred[6,4]) + (aMat_C[4,5] * aMPC_X_Pred[6,5]) + (aMat_C[4,6] * aMPC_X_Pred[6,6]) + (aMat_C[4,7] * aMPC_X_Pred[6,7]) + (aMat_C[4,8] * aMPC_X_Pred[6,8]) + (aMat_D[4,1] * aMPC_U_Plan[6,1]) + (aMat_D[4,2] * aMPC_U_Plan[6,2]) + (aMat_D[4,3] * aMPC_U_Plan[6,3]) + (aMat_D[4,4] * aMPC_U_Plan[6,4]) + (aMat_D[4,5] * aMPC_U_Plan[6,5]) + (aMat_D[4,6] * aMPC_U_Plan[6,6]) + (aMat_D[4,7] * aMPC_U_Plan[6,7]) + (aMat_D[4,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,5] := (aMat_C[5,1] * aMPC_X_Pred[6,1]) + (aMat_C[5,2] * aMPC_X_Pred[6,2]) + (aMat_C[5,3] * aMPC_X_Pred[6,3]) + (aMat_C[5,4] * aMPC_X_Pred[6,4]) + (aMat_C[5,5] * aMPC_X_Pred[6,5]) + (aMat_C[5,6] * aMPC_X_Pred[6,6]) + (aMat_C[5,7] * aMPC_X_Pred[6,7]) + (aMat_C[5,8] * aMPC_X_Pred[6,8]) + (aMat_D[5,1] * aMPC_U_Plan[6,1]) + (aMat_D[5,2] * aMPC_U_Plan[6,2]) + (aMat_D[5,3] * aMPC_U_Plan[6,3]) + (aMat_D[5,4] * aMPC_U_Plan[6,4]) + (aMat_D[5,5] * aMPC_U_Plan[6,5]) + (aMat_D[5,6] * aMPC_U_Plan[6,6]) + (aMat_D[5,7] * aMPC_U_Plan[6,7]) + (aMat_D[5,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,6] := (aMat_C[6,1] * aMPC_X_Pred[6,1]) + (aMat_C[6,2] * aMPC_X_Pred[6,2]) + (aMat_C[6,3] * aMPC_X_Pred[6,3]) + (aMat_C[6,4] * aMPC_X_Pred[6,4]) + (aMat_C[6,5] * aMPC_X_Pred[6,5]) + (aMat_C[6,6] * aMPC_X_Pred[6,6]) + (aMat_C[6,7] * aMPC_X_Pred[6,7]) + (aMat_C[6,8] * aMPC_X_Pred[6,8]) + (aMat_D[6,1] * aMPC_U_Plan[6,1]) + (aMat_D[6,2] * aMPC_U_Plan[6,2]) + (aMat_D[6,3] * aMPC_U_Plan[6,3]) + (aMat_D[6,4] * aMPC_U_Plan[6,4]) + (aMat_D[6,5] * aMPC_U_Plan[6,5]) + (aMat_D[6,6] * aMPC_U_Plan[6,6]) + (aMat_D[6,7] * aMPC_U_Plan[6,7]) + (aMat_D[6,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,7] := (aMat_C[7,1] * aMPC_X_Pred[6,1]) + (aMat_C[7,2] * aMPC_X_Pred[6,2]) + (aMat_C[7,3] * aMPC_X_Pred[6,3]) + (aMat_C[7,4] * aMPC_X_Pred[6,4]) + (aMat_C[7,5] * aMPC_X_Pred[6,5]) + (aMat_C[7,6] * aMPC_X_Pred[6,6]) + (aMat_C[7,7] * aMPC_X_Pred[6,7]) + (aMat_C[7,8] * aMPC_X_Pred[6,8]) + (aMat_D[7,1] * aMPC_U_Plan[6,1]) + (aMat_D[7,2] * aMPC_U_Plan[6,2]) + (aMat_D[7,3] * aMPC_U_Plan[6,3]) + (aMat_D[7,4] * aMPC_U_Plan[6,4]) + (aMat_D[7,5] * aMPC_U_Plan[6,5]) + (aMat_D[7,6] * aMPC_U_Plan[6,6]) + (aMat_D[7,7] * aMPC_U_Plan[6,7]) + (aMat_D[7,8] * aMPC_U_Plan[6,8]);
aMPC_Y_Pred[6,8] := (aMat_C[8,1] * aMPC_X_Pred[6,1]) + (aMat_C[8,2] * aMPC_X_Pred[6,2]) + (aMat_C[8,3] * aMPC_X_Pred[6,3]) + (aMat_C[8,4] * aMPC_X_Pred[6,4]) + (aMat_C[8,5] * aMPC_X_Pred[6,5]) + (aMat_C[8,6] * aMPC_X_Pred[6,6]) + (aMat_C[8,7] * aMPC_X_Pred[6,7]) + (aMat_C[8,8] * aMPC_X_Pred[6,8]) + (aMat_D[8,1] * aMPC_U_Plan[6,1]) + (aMat_D[8,2] * aMPC_U_Plan[6,2]) + (aMat_D[8,3] * aMPC_U_Plan[6,3]) + (aMat_D[8,4] * aMPC_U_Plan[6,4]) + (aMat_D[8,5] * aMPC_U_Plan[6,5]) + (aMat_D[8,6] * aMPC_U_Plan[6,6]) + (aMat_D[8,7] * aMPC_U_Plan[6,7]) + (aMat_D[8,8] * aMPC_U_Plan[6,8]);

(* --- Horizon Step k=7: State Rollout X[7] = A*X[6] + B*U[7] --- *)
aMPC_X_Pred[7,1] := (aMat_A[1,1] * aMPC_X_Pred[6,1]) + (aMat_A[1,2] * aMPC_X_Pred[6,2]) + (aMat_A[1,3] * aMPC_X_Pred[6,3]) + (aMat_A[1,4] * aMPC_X_Pred[6,4]) + (aMat_A[1,5] * aMPC_X_Pred[6,5]) + (aMat_A[1,6] * aMPC_X_Pred[6,6]) + (aMat_A[1,7] * aMPC_X_Pred[6,7]) + (aMat_A[1,8] * aMPC_X_Pred[6,8]) + (aMat_B[1,1] * aMPC_U_Plan[7,1]) + (aMat_B[1,2] * aMPC_U_Plan[7,2]) + (aMat_B[1,3] * aMPC_U_Plan[7,3]) + (aMat_B[1,4] * aMPC_U_Plan[7,4]) + (aMat_B[1,5] * aMPC_U_Plan[7,5]) + (aMat_B[1,6] * aMPC_U_Plan[7,6]) + (aMat_B[1,7] * aMPC_U_Plan[7,7]) + (aMat_B[1,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,2] := (aMat_A[2,1] * aMPC_X_Pred[6,1]) + (aMat_A[2,2] * aMPC_X_Pred[6,2]) + (aMat_A[2,3] * aMPC_X_Pred[6,3]) + (aMat_A[2,4] * aMPC_X_Pred[6,4]) + (aMat_A[2,5] * aMPC_X_Pred[6,5]) + (aMat_A[2,6] * aMPC_X_Pred[6,6]) + (aMat_A[2,7] * aMPC_X_Pred[6,7]) + (aMat_A[2,8] * aMPC_X_Pred[6,8]) + (aMat_B[2,1] * aMPC_U_Plan[7,1]) + (aMat_B[2,2] * aMPC_U_Plan[7,2]) + (aMat_B[2,3] * aMPC_U_Plan[7,3]) + (aMat_B[2,4] * aMPC_U_Plan[7,4]) + (aMat_B[2,5] * aMPC_U_Plan[7,5]) + (aMat_B[2,6] * aMPC_U_Plan[7,6]) + (aMat_B[2,7] * aMPC_U_Plan[7,7]) + (aMat_B[2,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,3] := (aMat_A[3,1] * aMPC_X_Pred[6,1]) + (aMat_A[3,2] * aMPC_X_Pred[6,2]) + (aMat_A[3,3] * aMPC_X_Pred[6,3]) + (aMat_A[3,4] * aMPC_X_Pred[6,4]) + (aMat_A[3,5] * aMPC_X_Pred[6,5]) + (aMat_A[3,6] * aMPC_X_Pred[6,6]) + (aMat_A[3,7] * aMPC_X_Pred[6,7]) + (aMat_A[3,8] * aMPC_X_Pred[6,8]) + (aMat_B[3,1] * aMPC_U_Plan[7,1]) + (aMat_B[3,2] * aMPC_U_Plan[7,2]) + (aMat_B[3,3] * aMPC_U_Plan[7,3]) + (aMat_B[3,4] * aMPC_U_Plan[7,4]) + (aMat_B[3,5] * aMPC_U_Plan[7,5]) + (aMat_B[3,6] * aMPC_U_Plan[7,6]) + (aMat_B[3,7] * aMPC_U_Plan[7,7]) + (aMat_B[3,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,4] := (aMat_A[4,1] * aMPC_X_Pred[6,1]) + (aMat_A[4,2] * aMPC_X_Pred[6,2]) + (aMat_A[4,3] * aMPC_X_Pred[6,3]) + (aMat_A[4,4] * aMPC_X_Pred[6,4]) + (aMat_A[4,5] * aMPC_X_Pred[6,5]) + (aMat_A[4,6] * aMPC_X_Pred[6,6]) + (aMat_A[4,7] * aMPC_X_Pred[6,7]) + (aMat_A[4,8] * aMPC_X_Pred[6,8]) + (aMat_B[4,1] * aMPC_U_Plan[7,1]) + (aMat_B[4,2] * aMPC_U_Plan[7,2]) + (aMat_B[4,3] * aMPC_U_Plan[7,3]) + (aMat_B[4,4] * aMPC_U_Plan[7,4]) + (aMat_B[4,5] * aMPC_U_Plan[7,5]) + (aMat_B[4,6] * aMPC_U_Plan[7,6]) + (aMat_B[4,7] * aMPC_U_Plan[7,7]) + (aMat_B[4,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,5] := (aMat_A[5,1] * aMPC_X_Pred[6,1]) + (aMat_A[5,2] * aMPC_X_Pred[6,2]) + (aMat_A[5,3] * aMPC_X_Pred[6,3]) + (aMat_A[5,4] * aMPC_X_Pred[6,4]) + (aMat_A[5,5] * aMPC_X_Pred[6,5]) + (aMat_A[5,6] * aMPC_X_Pred[6,6]) + (aMat_A[5,7] * aMPC_X_Pred[6,7]) + (aMat_A[5,8] * aMPC_X_Pred[6,8]) + (aMat_B[5,1] * aMPC_U_Plan[7,1]) + (aMat_B[5,2] * aMPC_U_Plan[7,2]) + (aMat_B[5,3] * aMPC_U_Plan[7,3]) + (aMat_B[5,4] * aMPC_U_Plan[7,4]) + (aMat_B[5,5] * aMPC_U_Plan[7,5]) + (aMat_B[5,6] * aMPC_U_Plan[7,6]) + (aMat_B[5,7] * aMPC_U_Plan[7,7]) + (aMat_B[5,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,6] := (aMat_A[6,1] * aMPC_X_Pred[6,1]) + (aMat_A[6,2] * aMPC_X_Pred[6,2]) + (aMat_A[6,3] * aMPC_X_Pred[6,3]) + (aMat_A[6,4] * aMPC_X_Pred[6,4]) + (aMat_A[6,5] * aMPC_X_Pred[6,5]) + (aMat_A[6,6] * aMPC_X_Pred[6,6]) + (aMat_A[6,7] * aMPC_X_Pred[6,7]) + (aMat_A[6,8] * aMPC_X_Pred[6,8]) + (aMat_B[6,1] * aMPC_U_Plan[7,1]) + (aMat_B[6,2] * aMPC_U_Plan[7,2]) + (aMat_B[6,3] * aMPC_U_Plan[7,3]) + (aMat_B[6,4] * aMPC_U_Plan[7,4]) + (aMat_B[6,5] * aMPC_U_Plan[7,5]) + (aMat_B[6,6] * aMPC_U_Plan[7,6]) + (aMat_B[6,7] * aMPC_U_Plan[7,7]) + (aMat_B[6,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,7] := (aMat_A[7,1] * aMPC_X_Pred[6,1]) + (aMat_A[7,2] * aMPC_X_Pred[6,2]) + (aMat_A[7,3] * aMPC_X_Pred[6,3]) + (aMat_A[7,4] * aMPC_X_Pred[6,4]) + (aMat_A[7,5] * aMPC_X_Pred[6,5]) + (aMat_A[7,6] * aMPC_X_Pred[6,6]) + (aMat_A[7,7] * aMPC_X_Pred[6,7]) + (aMat_A[7,8] * aMPC_X_Pred[6,8]) + (aMat_B[7,1] * aMPC_U_Plan[7,1]) + (aMat_B[7,2] * aMPC_U_Plan[7,2]) + (aMat_B[7,3] * aMPC_U_Plan[7,3]) + (aMat_B[7,4] * aMPC_U_Plan[7,4]) + (aMat_B[7,5] * aMPC_U_Plan[7,5]) + (aMat_B[7,6] * aMPC_U_Plan[7,6]) + (aMat_B[7,7] * aMPC_U_Plan[7,7]) + (aMat_B[7,8] * aMPC_U_Plan[7,8]);
aMPC_X_Pred[7,8] := (aMat_A[8,1] * aMPC_X_Pred[6,1]) + (aMat_A[8,2] * aMPC_X_Pred[6,2]) + (aMat_A[8,3] * aMPC_X_Pred[6,3]) + (aMat_A[8,4] * aMPC_X_Pred[6,4]) + (aMat_A[8,5] * aMPC_X_Pred[6,5]) + (aMat_A[8,6] * aMPC_X_Pred[6,6]) + (aMat_A[8,7] * aMPC_X_Pred[6,7]) + (aMat_A[8,8] * aMPC_X_Pred[6,8]) + (aMat_B[8,1] * aMPC_U_Plan[7,1]) + (aMat_B[8,2] * aMPC_U_Plan[7,2]) + (aMat_B[8,3] * aMPC_U_Plan[7,3]) + (aMat_B[8,4] * aMPC_U_Plan[7,4]) + (aMat_B[8,5] * aMPC_U_Plan[7,5]) + (aMat_B[8,6] * aMPC_U_Plan[7,6]) + (aMat_B[8,7] * aMPC_U_Plan[7,7]) + (aMat_B[8,8] * aMPC_U_Plan[7,8]);
(* Horizon Step k=7: Output Prediction Y[7] = C*X[7] + D*U[7] *)
aMPC_Y_Pred[7,1] := (aMat_C[1,1] * aMPC_X_Pred[7,1]) + (aMat_C[1,2] * aMPC_X_Pred[7,2]) + (aMat_C[1,3] * aMPC_X_Pred[7,3]) + (aMat_C[1,4] * aMPC_X_Pred[7,4]) + (aMat_C[1,5] * aMPC_X_Pred[7,5]) + (aMat_C[1,6] * aMPC_X_Pred[7,6]) + (aMat_C[1,7] * aMPC_X_Pred[7,7]) + (aMat_C[1,8] * aMPC_X_Pred[7,8]) + (aMat_D[1,1] * aMPC_U_Plan[7,1]) + (aMat_D[1,2] * aMPC_U_Plan[7,2]) + (aMat_D[1,3] * aMPC_U_Plan[7,3]) + (aMat_D[1,4] * aMPC_U_Plan[7,4]) + (aMat_D[1,5] * aMPC_U_Plan[7,5]) + (aMat_D[1,6] * aMPC_U_Plan[7,6]) + (aMat_D[1,7] * aMPC_U_Plan[7,7]) + (aMat_D[1,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,2] := (aMat_C[2,1] * aMPC_X_Pred[7,1]) + (aMat_C[2,2] * aMPC_X_Pred[7,2]) + (aMat_C[2,3] * aMPC_X_Pred[7,3]) + (aMat_C[2,4] * aMPC_X_Pred[7,4]) + (aMat_C[2,5] * aMPC_X_Pred[7,5]) + (aMat_C[2,6] * aMPC_X_Pred[7,6]) + (aMat_C[2,7] * aMPC_X_Pred[7,7]) + (aMat_C[2,8] * aMPC_X_Pred[7,8]) + (aMat_D[2,1] * aMPC_U_Plan[7,1]) + (aMat_D[2,2] * aMPC_U_Plan[7,2]) + (aMat_D[2,3] * aMPC_U_Plan[7,3]) + (aMat_D[2,4] * aMPC_U_Plan[7,4]) + (aMat_D[2,5] * aMPC_U_Plan[7,5]) + (aMat_D[2,6] * aMPC_U_Plan[7,6]) + (aMat_D[2,7] * aMPC_U_Plan[7,7]) + (aMat_D[2,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,3] := (aMat_C[3,1] * aMPC_X_Pred[7,1]) + (aMat_C[3,2] * aMPC_X_Pred[7,2]) + (aMat_C[3,3] * aMPC_X_Pred[7,3]) + (aMat_C[3,4] * aMPC_X_Pred[7,4]) + (aMat_C[3,5] * aMPC_X_Pred[7,5]) + (aMat_C[3,6] * aMPC_X_Pred[7,6]) + (aMat_C[3,7] * aMPC_X_Pred[7,7]) + (aMat_C[3,8] * aMPC_X_Pred[7,8]) + (aMat_D[3,1] * aMPC_U_Plan[7,1]) + (aMat_D[3,2] * aMPC_U_Plan[7,2]) + (aMat_D[3,3] * aMPC_U_Plan[7,3]) + (aMat_D[3,4] * aMPC_U_Plan[7,4]) + (aMat_D[3,5] * aMPC_U_Plan[7,5]) + (aMat_D[3,6] * aMPC_U_Plan[7,6]) + (aMat_D[3,7] * aMPC_U_Plan[7,7]) + (aMat_D[3,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,4] := (aMat_C[4,1] * aMPC_X_Pred[7,1]) + (aMat_C[4,2] * aMPC_X_Pred[7,2]) + (aMat_C[4,3] * aMPC_X_Pred[7,3]) + (aMat_C[4,4] * aMPC_X_Pred[7,4]) + (aMat_C[4,5] * aMPC_X_Pred[7,5]) + (aMat_C[4,6] * aMPC_X_Pred[7,6]) + (aMat_C[4,7] * aMPC_X_Pred[7,7]) + (aMat_C[4,8] * aMPC_X_Pred[7,8]) + (aMat_D[4,1] * aMPC_U_Plan[7,1]) + (aMat_D[4,2] * aMPC_U_Plan[7,2]) + (aMat_D[4,3] * aMPC_U_Plan[7,3]) + (aMat_D[4,4] * aMPC_U_Plan[7,4]) + (aMat_D[4,5] * aMPC_U_Plan[7,5]) + (aMat_D[4,6] * aMPC_U_Plan[7,6]) + (aMat_D[4,7] * aMPC_U_Plan[7,7]) + (aMat_D[4,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,5] := (aMat_C[5,1] * aMPC_X_Pred[7,1]) + (aMat_C[5,2] * aMPC_X_Pred[7,2]) + (aMat_C[5,3] * aMPC_X_Pred[7,3]) + (aMat_C[5,4] * aMPC_X_Pred[7,4]) + (aMat_C[5,5] * aMPC_X_Pred[7,5]) + (aMat_C[5,6] * aMPC_X_Pred[7,6]) + (aMat_C[5,7] * aMPC_X_Pred[7,7]) + (aMat_C[5,8] * aMPC_X_Pred[7,8]) + (aMat_D[5,1] * aMPC_U_Plan[7,1]) + (aMat_D[5,2] * aMPC_U_Plan[7,2]) + (aMat_D[5,3] * aMPC_U_Plan[7,3]) + (aMat_D[5,4] * aMPC_U_Plan[7,4]) + (aMat_D[5,5] * aMPC_U_Plan[7,5]) + (aMat_D[5,6] * aMPC_U_Plan[7,6]) + (aMat_D[5,7] * aMPC_U_Plan[7,7]) + (aMat_D[5,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,6] := (aMat_C[6,1] * aMPC_X_Pred[7,1]) + (aMat_C[6,2] * aMPC_X_Pred[7,2]) + (aMat_C[6,3] * aMPC_X_Pred[7,3]) + (aMat_C[6,4] * aMPC_X_Pred[7,4]) + (aMat_C[6,5] * aMPC_X_Pred[7,5]) + (aMat_C[6,6] * aMPC_X_Pred[7,6]) + (aMat_C[6,7] * aMPC_X_Pred[7,7]) + (aMat_C[6,8] * aMPC_X_Pred[7,8]) + (aMat_D[6,1] * aMPC_U_Plan[7,1]) + (aMat_D[6,2] * aMPC_U_Plan[7,2]) + (aMat_D[6,3] * aMPC_U_Plan[7,3]) + (aMat_D[6,4] * aMPC_U_Plan[7,4]) + (aMat_D[6,5] * aMPC_U_Plan[7,5]) + (aMat_D[6,6] * aMPC_U_Plan[7,6]) + (aMat_D[6,7] * aMPC_U_Plan[7,7]) + (aMat_D[6,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,7] := (aMat_C[7,1] * aMPC_X_Pred[7,1]) + (aMat_C[7,2] * aMPC_X_Pred[7,2]) + (aMat_C[7,3] * aMPC_X_Pred[7,3]) + (aMat_C[7,4] * aMPC_X_Pred[7,4]) + (aMat_C[7,5] * aMPC_X_Pred[7,5]) + (aMat_C[7,6] * aMPC_X_Pred[7,6]) + (aMat_C[7,7] * aMPC_X_Pred[7,7]) + (aMat_C[7,8] * aMPC_X_Pred[7,8]) + (aMat_D[7,1] * aMPC_U_Plan[7,1]) + (aMat_D[7,2] * aMPC_U_Plan[7,2]) + (aMat_D[7,3] * aMPC_U_Plan[7,3]) + (aMat_D[7,4] * aMPC_U_Plan[7,4]) + (aMat_D[7,5] * aMPC_U_Plan[7,5]) + (aMat_D[7,6] * aMPC_U_Plan[7,6]) + (aMat_D[7,7] * aMPC_U_Plan[7,7]) + (aMat_D[7,8] * aMPC_U_Plan[7,8]);
aMPC_Y_Pred[7,8] := (aMat_C[8,1] * aMPC_X_Pred[7,1]) + (aMat_C[8,2] * aMPC_X_Pred[7,2]) + (aMat_C[8,3] * aMPC_X_Pred[7,3]) + (aMat_C[8,4] * aMPC_X_Pred[7,4]) + (aMat_C[8,5] * aMPC_X_Pred[7,5]) + (aMat_C[8,6] * aMPC_X_Pred[7,6]) + (aMat_C[8,7] * aMPC_X_Pred[7,7]) + (aMat_C[8,8] * aMPC_X_Pred[7,8]) + (aMat_D[8,1] * aMPC_U_Plan[7,1]) + (aMat_D[8,2] * aMPC_U_Plan[7,2]) + (aMat_D[8,3] * aMPC_U_Plan[7,3]) + (aMat_D[8,4] * aMPC_U_Plan[7,4]) + (aMat_D[8,5] * aMPC_U_Plan[7,5]) + (aMat_D[8,6] * aMPC_U_Plan[7,6]) + (aMat_D[8,7] * aMPC_U_Plan[7,7]) + (aMat_D[8,8] * aMPC_U_Plan[7,8]);

(* --- Horizon Step k=8: State Rollout X[8] = A*X[7] + B*U[8] --- *)
aMPC_X_Pred[8,1] := (aMat_A[1,1] * aMPC_X_Pred[7,1]) + (aMat_A[1,2] * aMPC_X_Pred[7,2]) + (aMat_A[1,3] * aMPC_X_Pred[7,3]) + (aMat_A[1,4] * aMPC_X_Pred[7,4]) + (aMat_A[1,5] * aMPC_X_Pred[7,5]) + (aMat_A[1,6] * aMPC_X_Pred[7,6]) + (aMat_A[1,7] * aMPC_X_Pred[7,7]) + (aMat_A[1,8] * aMPC_X_Pred[7,8]) + (aMat_B[1,1] * aMPC_U_Plan[8,1]) + (aMat_B[1,2] * aMPC_U_Plan[8,2]) + (aMat_B[1,3] * aMPC_U_Plan[8,3]) + (aMat_B[1,4] * aMPC_U_Plan[8,4]) + (aMat_B[1,5] * aMPC_U_Plan[8,5]) + (aMat_B[1,6] * aMPC_U_Plan[8,6]) + (aMat_B[1,7] * aMPC_U_Plan[8,7]) + (aMat_B[1,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,2] := (aMat_A[2,1] * aMPC_X_Pred[7,1]) + (aMat_A[2,2] * aMPC_X_Pred[7,2]) + (aMat_A[2,3] * aMPC_X_Pred[7,3]) + (aMat_A[2,4] * aMPC_X_Pred[7,4]) + (aMat_A[2,5] * aMPC_X_Pred[7,5]) + (aMat_A[2,6] * aMPC_X_Pred[7,6]) + (aMat_A[2,7] * aMPC_X_Pred[7,7]) + (aMat_A[2,8] * aMPC_X_Pred[7,8]) + (aMat_B[2,1] * aMPC_U_Plan[8,1]) + (aMat_B[2,2] * aMPC_U_Plan[8,2]) + (aMat_B[2,3] * aMPC_U_Plan[8,3]) + (aMat_B[2,4] * aMPC_U_Plan[8,4]) + (aMat_B[2,5] * aMPC_U_Plan[8,5]) + (aMat_B[2,6] * aMPC_U_Plan[8,6]) + (aMat_B[2,7] * aMPC_U_Plan[8,7]) + (aMat_B[2,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,3] := (aMat_A[3,1] * aMPC_X_Pred[7,1]) + (aMat_A[3,2] * aMPC_X_Pred[7,2]) + (aMat_A[3,3] * aMPC_X_Pred[7,3]) + (aMat_A[3,4] * aMPC_X_Pred[7,4]) + (aMat_A[3,5] * aMPC_X_Pred[7,5]) + (aMat_A[3,6] * aMPC_X_Pred[7,6]) + (aMat_A[3,7] * aMPC_X_Pred[7,7]) + (aMat_A[3,8] * aMPC_X_Pred[7,8]) + (aMat_B[3,1] * aMPC_U_Plan[8,1]) + (aMat_B[3,2] * aMPC_U_Plan[8,2]) + (aMat_B[3,3] * aMPC_U_Plan[8,3]) + (aMat_B[3,4] * aMPC_U_Plan[8,4]) + (aMat_B[3,5] * aMPC_U_Plan[8,5]) + (aMat_B[3,6] * aMPC_U_Plan[8,6]) + (aMat_B[3,7] * aMPC_U_Plan[8,7]) + (aMat_B[3,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,4] := (aMat_A[4,1] * aMPC_X_Pred[7,1]) + (aMat_A[4,2] * aMPC_X_Pred[7,2]) + (aMat_A[4,3] * aMPC_X_Pred[7,3]) + (aMat_A[4,4] * aMPC_X_Pred[7,4]) + (aMat_A[4,5] * aMPC_X_Pred[7,5]) + (aMat_A[4,6] * aMPC_X_Pred[7,6]) + (aMat_A[4,7] * aMPC_X_Pred[7,7]) + (aMat_A[4,8] * aMPC_X_Pred[7,8]) + (aMat_B[4,1] * aMPC_U_Plan[8,1]) + (aMat_B[4,2] * aMPC_U_Plan[8,2]) + (aMat_B[4,3] * aMPC_U_Plan[8,3]) + (aMat_B[4,4] * aMPC_U_Plan[8,4]) + (aMat_B[4,5] * aMPC_U_Plan[8,5]) + (aMat_B[4,6] * aMPC_U_Plan[8,6]) + (aMat_B[4,7] * aMPC_U_Plan[8,7]) + (aMat_B[4,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,5] := (aMat_A[5,1] * aMPC_X_Pred[7,1]) + (aMat_A[5,2] * aMPC_X_Pred[7,2]) + (aMat_A[5,3] * aMPC_X_Pred[7,3]) + (aMat_A[5,4] * aMPC_X_Pred[7,4]) + (aMat_A[5,5] * aMPC_X_Pred[7,5]) + (aMat_A[5,6] * aMPC_X_Pred[7,6]) + (aMat_A[5,7] * aMPC_X_Pred[7,7]) + (aMat_A[5,8] * aMPC_X_Pred[7,8]) + (aMat_B[5,1] * aMPC_U_Plan[8,1]) + (aMat_B[5,2] * aMPC_U_Plan[8,2]) + (aMat_B[5,3] * aMPC_U_Plan[8,3]) + (aMat_B[5,4] * aMPC_U_Plan[8,4]) + (aMat_B[5,5] * aMPC_U_Plan[8,5]) + (aMat_B[5,6] * aMPC_U_Plan[8,6]) + (aMat_B[5,7] * aMPC_U_Plan[8,7]) + (aMat_B[5,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,6] := (aMat_A[6,1] * aMPC_X_Pred[7,1]) + (aMat_A[6,2] * aMPC_X_Pred[7,2]) + (aMat_A[6,3] * aMPC_X_Pred[7,3]) + (aMat_A[6,4] * aMPC_X_Pred[7,4]) + (aMat_A[6,5] * aMPC_X_Pred[7,5]) + (aMat_A[6,6] * aMPC_X_Pred[7,6]) + (aMat_A[6,7] * aMPC_X_Pred[7,7]) + (aMat_A[6,8] * aMPC_X_Pred[7,8]) + (aMat_B[6,1] * aMPC_U_Plan[8,1]) + (aMat_B[6,2] * aMPC_U_Plan[8,2]) + (aMat_B[6,3] * aMPC_U_Plan[8,3]) + (aMat_B[6,4] * aMPC_U_Plan[8,4]) + (aMat_B[6,5] * aMPC_U_Plan[8,5]) + (aMat_B[6,6] * aMPC_U_Plan[8,6]) + (aMat_B[6,7] * aMPC_U_Plan[8,7]) + (aMat_B[6,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,7] := (aMat_A[7,1] * aMPC_X_Pred[7,1]) + (aMat_A[7,2] * aMPC_X_Pred[7,2]) + (aMat_A[7,3] * aMPC_X_Pred[7,3]) + (aMat_A[7,4] * aMPC_X_Pred[7,4]) + (aMat_A[7,5] * aMPC_X_Pred[7,5]) + (aMat_A[7,6] * aMPC_X_Pred[7,6]) + (aMat_A[7,7] * aMPC_X_Pred[7,7]) + (aMat_A[7,8] * aMPC_X_Pred[7,8]) + (aMat_B[7,1] * aMPC_U_Plan[8,1]) + (aMat_B[7,2] * aMPC_U_Plan[8,2]) + (aMat_B[7,3] * aMPC_U_Plan[8,3]) + (aMat_B[7,4] * aMPC_U_Plan[8,4]) + (aMat_B[7,5] * aMPC_U_Plan[8,5]) + (aMat_B[7,6] * aMPC_U_Plan[8,6]) + (aMat_B[7,7] * aMPC_U_Plan[8,7]) + (aMat_B[7,8] * aMPC_U_Plan[8,8]);
aMPC_X_Pred[8,8] := (aMat_A[8,1] * aMPC_X_Pred[7,1]) + (aMat_A[8,2] * aMPC_X_Pred[7,2]) + (aMat_A[8,3] * aMPC_X_Pred[7,3]) + (aMat_A[8,4] * aMPC_X_Pred[7,4]) + (aMat_A[8,5] * aMPC_X_Pred[7,5]) + (aMat_A[8,6] * aMPC_X_Pred[7,6]) + (aMat_A[8,7] * aMPC_X_Pred[7,7]) + (aMat_A[8,8] * aMPC_X_Pred[7,8]) + (aMat_B[8,1] * aMPC_U_Plan[8,1]) + (aMat_B[8,2] * aMPC_U_Plan[8,2]) + (aMat_B[8,3] * aMPC_U_Plan[8,3]) + (aMat_B[8,4] * aMPC_U_Plan[8,4]) + (aMat_B[8,5] * aMPC_U_Plan[8,5]) + (aMat_B[8,6] * aMPC_U_Plan[8,6]) + (aMat_B[8,7] * aMPC_U_Plan[8,7]) + (aMat_B[8,8] * aMPC_U_Plan[8,8]);
(* Horizon Step k=8: Output Prediction Y[8] = C*X[8] + D*U[8] *)
aMPC_Y_Pred[8,1] := (aMat_C[1,1] * aMPC_X_Pred[8,1]) + (aMat_C[1,2] * aMPC_X_Pred[8,2]) + (aMat_C[1,3] * aMPC_X_Pred[8,3]) + (aMat_C[1,4] * aMPC_X_Pred[8,4]) + (aMat_C[1,5] * aMPC_X_Pred[8,5]) + (aMat_C[1,6] * aMPC_X_Pred[8,6]) + (aMat_C[1,7] * aMPC_X_Pred[8,7]) + (aMat_C[1,8] * aMPC_X_Pred[8,8]) + (aMat_D[1,1] * aMPC_U_Plan[8,1]) + (aMat_D[1,2] * aMPC_U_Plan[8,2]) + (aMat_D[1,3] * aMPC_U_Plan[8,3]) + (aMat_D[1,4] * aMPC_U_Plan[8,4]) + (aMat_D[1,5] * aMPC_U_Plan[8,5]) + (aMat_D[1,6] * aMPC_U_Plan[8,6]) + (aMat_D[1,7] * aMPC_U_Plan[8,7]) + (aMat_D[1,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,2] := (aMat_C[2,1] * aMPC_X_Pred[8,1]) + (aMat_C[2,2] * aMPC_X_Pred[8,2]) + (aMat_C[2,3] * aMPC_X_Pred[8,3]) + (aMat_C[2,4] * aMPC_X_Pred[8,4]) + (aMat_C[2,5] * aMPC_X_Pred[8,5]) + (aMat_C[2,6] * aMPC_X_Pred[8,6]) + (aMat_C[2,7] * aMPC_X_Pred[8,7]) + (aMat_C[2,8] * aMPC_X_Pred[8,8]) + (aMat_D[2,1] * aMPC_U_Plan[8,1]) + (aMat_D[2,2] * aMPC_U_Plan[8,2]) + (aMat_D[2,3] * aMPC_U_Plan[8,3]) + (aMat_D[2,4] * aMPC_U_Plan[8,4]) + (aMat_D[2,5] * aMPC_U_Plan[8,5]) + (aMat_D[2,6] * aMPC_U_Plan[8,6]) + (aMat_D[2,7] * aMPC_U_Plan[8,7]) + (aMat_D[2,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,3] := (aMat_C[3,1] * aMPC_X_Pred[8,1]) + (aMat_C[3,2] * aMPC_X_Pred[8,2]) + (aMat_C[3,3] * aMPC_X_Pred[8,3]) + (aMat_C[3,4] * aMPC_X_Pred[8,4]) + (aMat_C[3,5] * aMPC_X_Pred[8,5]) + (aMat_C[3,6] * aMPC_X_Pred[8,6]) + (aMat_C[3,7] * aMPC_X_Pred[8,7]) + (aMat_C[3,8] * aMPC_X_Pred[8,8]) + (aMat_D[3,1] * aMPC_U_Plan[8,1]) + (aMat_D[3,2] * aMPC_U_Plan[8,2]) + (aMat_D[3,3] * aMPC_U_Plan[8,3]) + (aMat_D[3,4] * aMPC_U_Plan[8,4]) + (aMat_D[3,5] * aMPC_U_Plan[8,5]) + (aMat_D[3,6] * aMPC_U_Plan[8,6]) + (aMat_D[3,7] * aMPC_U_Plan[8,7]) + (aMat_D[3,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,4] := (aMat_C[4,1] * aMPC_X_Pred[8,1]) + (aMat_C[4,2] * aMPC_X_Pred[8,2]) + (aMat_C[4,3] * aMPC_X_Pred[8,3]) + (aMat_C[4,4] * aMPC_X_Pred[8,4]) + (aMat_C[4,5] * aMPC_X_Pred[8,5]) + (aMat_C[4,6] * aMPC_X_Pred[8,6]) + (aMat_C[4,7] * aMPC_X_Pred[8,7]) + (aMat_C[4,8] * aMPC_X_Pred[8,8]) + (aMat_D[4,1] * aMPC_U_Plan[8,1]) + (aMat_D[4,2] * aMPC_U_Plan[8,2]) + (aMat_D[4,3] * aMPC_U_Plan[8,3]) + (aMat_D[4,4] * aMPC_U_Plan[8,4]) + (aMat_D[4,5] * aMPC_U_Plan[8,5]) + (aMat_D[4,6] * aMPC_U_Plan[8,6]) + (aMat_D[4,7] * aMPC_U_Plan[8,7]) + (aMat_D[4,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,5] := (aMat_C[5,1] * aMPC_X_Pred[8,1]) + (aMat_C[5,2] * aMPC_X_Pred[8,2]) + (aMat_C[5,3] * aMPC_X_Pred[8,3]) + (aMat_C[5,4] * aMPC_X_Pred[8,4]) + (aMat_C[5,5] * aMPC_X_Pred[8,5]) + (aMat_C[5,6] * aMPC_X_Pred[8,6]) + (aMat_C[5,7] * aMPC_X_Pred[8,7]) + (aMat_C[5,8] * aMPC_X_Pred[8,8]) + (aMat_D[5,1] * aMPC_U_Plan[8,1]) + (aMat_D[5,2] * aMPC_U_Plan[8,2]) + (aMat_D[5,3] * aMPC_U_Plan[8,3]) + (aMat_D[5,4] * aMPC_U_Plan[8,4]) + (aMat_D[5,5] * aMPC_U_Plan[8,5]) + (aMat_D[5,6] * aMPC_U_Plan[8,6]) + (aMat_D[5,7] * aMPC_U_Plan[8,7]) + (aMat_D[5,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,6] := (aMat_C[6,1] * aMPC_X_Pred[8,1]) + (aMat_C[6,2] * aMPC_X_Pred[8,2]) + (aMat_C[6,3] * aMPC_X_Pred[8,3]) + (aMat_C[6,4] * aMPC_X_Pred[8,4]) + (aMat_C[6,5] * aMPC_X_Pred[8,5]) + (aMat_C[6,6] * aMPC_X_Pred[8,6]) + (aMat_C[6,7] * aMPC_X_Pred[8,7]) + (aMat_C[6,8] * aMPC_X_Pred[8,8]) + (aMat_D[6,1] * aMPC_U_Plan[8,1]) + (aMat_D[6,2] * aMPC_U_Plan[8,2]) + (aMat_D[6,3] * aMPC_U_Plan[8,3]) + (aMat_D[6,4] * aMPC_U_Plan[8,4]) + (aMat_D[6,5] * aMPC_U_Plan[8,5]) + (aMat_D[6,6] * aMPC_U_Plan[8,6]) + (aMat_D[6,7] * aMPC_U_Plan[8,7]) + (aMat_D[6,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,7] := (aMat_C[7,1] * aMPC_X_Pred[8,1]) + (aMat_C[7,2] * aMPC_X_Pred[8,2]) + (aMat_C[7,3] * aMPC_X_Pred[8,3]) + (aMat_C[7,4] * aMPC_X_Pred[8,4]) + (aMat_C[7,5] * aMPC_X_Pred[8,5]) + (aMat_C[7,6] * aMPC_X_Pred[8,6]) + (aMat_C[7,7] * aMPC_X_Pred[8,7]) + (aMat_C[7,8] * aMPC_X_Pred[8,8]) + (aMat_D[7,1] * aMPC_U_Plan[8,1]) + (aMat_D[7,2] * aMPC_U_Plan[8,2]) + (aMat_D[7,3] * aMPC_U_Plan[8,3]) + (aMat_D[7,4] * aMPC_U_Plan[8,4]) + (aMat_D[7,5] * aMPC_U_Plan[8,5]) + (aMat_D[7,6] * aMPC_U_Plan[8,6]) + (aMat_D[7,7] * aMPC_U_Plan[8,7]) + (aMat_D[7,8] * aMPC_U_Plan[8,8]);
aMPC_Y_Pred[8,8] := (aMat_C[8,1] * aMPC_X_Pred[8,1]) + (aMat_C[8,2] * aMPC_X_Pred[8,2]) + (aMat_C[8,3] * aMPC_X_Pred[8,3]) + (aMat_C[8,4] * aMPC_X_Pred[8,4]) + (aMat_C[8,5] * aMPC_X_Pred[8,5]) + (aMat_C[8,6] * aMPC_X_Pred[8,6]) + (aMat_C[8,7] * aMPC_X_Pred[8,7]) + (aMat_C[8,8] * aMPC_X_Pred[8,8]) + (aMat_D[8,1] * aMPC_U_Plan[8,1]) + (aMat_D[8,2] * aMPC_U_Plan[8,2]) + (aMat_D[8,3] * aMPC_U_Plan[8,3]) + (aMat_D[8,4] * aMPC_U_Plan[8,4]) + (aMat_D[8,5] * aMPC_U_Plan[8,5]) + (aMat_D[8,6] * aMPC_U_Plan[8,6]) + (aMat_D[8,7] * aMPC_U_Plan[8,7]) + (aMat_D[8,8] * aMPC_U_Plan[8,8]);

(* Step 3.4: Horizon Stage Cost Accumulation J *)
rMPC_Cost_Total := 0.0;
rTempVar := aMPC_Y_Pred[1,1] - aMPC_Y_Ref[1,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[1,1] * aMPC_U_Plan[1,1]);
rTempVar := aMPC_Y_Pred[1,2] - aMPC_Y_Ref[1,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[1,2] * aMPC_U_Plan[1,2]);
rTempVar := aMPC_Y_Pred[1,3] - aMPC_Y_Ref[1,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[1,3] * aMPC_U_Plan[1,3]);
rTempVar := aMPC_Y_Pred[1,4] - aMPC_Y_Ref[1,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[1,4] * aMPC_U_Plan[1,4]);
rTempVar := aMPC_Y_Pred[1,5] - aMPC_Y_Ref[1,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[1,5] * aMPC_U_Plan[1,5]);
rTempVar := aMPC_Y_Pred[1,6] - aMPC_Y_Ref[1,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[1,6] * aMPC_U_Plan[1,6]);
rTempVar := aMPC_Y_Pred[1,7] - aMPC_Y_Ref[1,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[1,7] * aMPC_U_Plan[1,7]);
rTempVar := aMPC_Y_Pred[1,8] - aMPC_Y_Ref[1,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[1,8] * aMPC_U_Plan[1,8]);
rTempVar := aMPC_Y_Pred[2,1] - aMPC_Y_Ref[2,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[2,1] * aMPC_U_Plan[2,1]);
rTempVar := aMPC_Y_Pred[2,2] - aMPC_Y_Ref[2,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[2,2] * aMPC_U_Plan[2,2]);
rTempVar := aMPC_Y_Pred[2,3] - aMPC_Y_Ref[2,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[2,3] * aMPC_U_Plan[2,3]);
rTempVar := aMPC_Y_Pred[2,4] - aMPC_Y_Ref[2,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[2,4] * aMPC_U_Plan[2,4]);
rTempVar := aMPC_Y_Pred[2,5] - aMPC_Y_Ref[2,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[2,5] * aMPC_U_Plan[2,5]);
rTempVar := aMPC_Y_Pred[2,6] - aMPC_Y_Ref[2,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[2,6] * aMPC_U_Plan[2,6]);
rTempVar := aMPC_Y_Pred[2,7] - aMPC_Y_Ref[2,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[2,7] * aMPC_U_Plan[2,7]);
rTempVar := aMPC_Y_Pred[2,8] - aMPC_Y_Ref[2,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[2,8] * aMPC_U_Plan[2,8]);
rTempVar := aMPC_Y_Pred[3,1] - aMPC_Y_Ref[3,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[3,1] * aMPC_U_Plan[3,1]);
rTempVar := aMPC_Y_Pred[3,2] - aMPC_Y_Ref[3,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[3,2] * aMPC_U_Plan[3,2]);
rTempVar := aMPC_Y_Pred[3,3] - aMPC_Y_Ref[3,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[3,3] * aMPC_U_Plan[3,3]);
rTempVar := aMPC_Y_Pred[3,4] - aMPC_Y_Ref[3,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[3,4] * aMPC_U_Plan[3,4]);
rTempVar := aMPC_Y_Pred[3,5] - aMPC_Y_Ref[3,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[3,5] * aMPC_U_Plan[3,5]);
rTempVar := aMPC_Y_Pred[3,6] - aMPC_Y_Ref[3,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[3,6] * aMPC_U_Plan[3,6]);
rTempVar := aMPC_Y_Pred[3,7] - aMPC_Y_Ref[3,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[3,7] * aMPC_U_Plan[3,7]);
rTempVar := aMPC_Y_Pred[3,8] - aMPC_Y_Ref[3,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[3,8] * aMPC_U_Plan[3,8]);
rTempVar := aMPC_Y_Pred[4,1] - aMPC_Y_Ref[4,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[4,1] * aMPC_U_Plan[4,1]);
rTempVar := aMPC_Y_Pred[4,2] - aMPC_Y_Ref[4,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[4,2] * aMPC_U_Plan[4,2]);
rTempVar := aMPC_Y_Pred[4,3] - aMPC_Y_Ref[4,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[4,3] * aMPC_U_Plan[4,3]);
rTempVar := aMPC_Y_Pred[4,4] - aMPC_Y_Ref[4,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[4,4] * aMPC_U_Plan[4,4]);
rTempVar := aMPC_Y_Pred[4,5] - aMPC_Y_Ref[4,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[4,5] * aMPC_U_Plan[4,5]);
rTempVar := aMPC_Y_Pred[4,6] - aMPC_Y_Ref[4,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[4,6] * aMPC_U_Plan[4,6]);
rTempVar := aMPC_Y_Pred[4,7] - aMPC_Y_Ref[4,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[4,7] * aMPC_U_Plan[4,7]);
rTempVar := aMPC_Y_Pred[4,8] - aMPC_Y_Ref[4,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[4,8] * aMPC_U_Plan[4,8]);
rTempVar := aMPC_Y_Pred[5,1] - aMPC_Y_Ref[5,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[5,1] * aMPC_U_Plan[5,1]);
rTempVar := aMPC_Y_Pred[5,2] - aMPC_Y_Ref[5,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[5,2] * aMPC_U_Plan[5,2]);
rTempVar := aMPC_Y_Pred[5,3] - aMPC_Y_Ref[5,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[5,3] * aMPC_U_Plan[5,3]);
rTempVar := aMPC_Y_Pred[5,4] - aMPC_Y_Ref[5,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[5,4] * aMPC_U_Plan[5,4]);
rTempVar := aMPC_Y_Pred[5,5] - aMPC_Y_Ref[5,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[5,5] * aMPC_U_Plan[5,5]);
rTempVar := aMPC_Y_Pred[5,6] - aMPC_Y_Ref[5,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[5,6] * aMPC_U_Plan[5,6]);
rTempVar := aMPC_Y_Pred[5,7] - aMPC_Y_Ref[5,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[5,7] * aMPC_U_Plan[5,7]);
rTempVar := aMPC_Y_Pred[5,8] - aMPC_Y_Ref[5,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[5,8] * aMPC_U_Plan[5,8]);
rTempVar := aMPC_Y_Pred[6,1] - aMPC_Y_Ref[6,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[6,1] * aMPC_U_Plan[6,1]);
rTempVar := aMPC_Y_Pred[6,2] - aMPC_Y_Ref[6,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[6,2] * aMPC_U_Plan[6,2]);
rTempVar := aMPC_Y_Pred[6,3] - aMPC_Y_Ref[6,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[6,3] * aMPC_U_Plan[6,3]);
rTempVar := aMPC_Y_Pred[6,4] - aMPC_Y_Ref[6,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[6,4] * aMPC_U_Plan[6,4]);
rTempVar := aMPC_Y_Pred[6,5] - aMPC_Y_Ref[6,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[6,5] * aMPC_U_Plan[6,5]);
rTempVar := aMPC_Y_Pred[6,6] - aMPC_Y_Ref[6,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[6,6] * aMPC_U_Plan[6,6]);
rTempVar := aMPC_Y_Pred[6,7] - aMPC_Y_Ref[6,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[6,7] * aMPC_U_Plan[6,7]);
rTempVar := aMPC_Y_Pred[6,8] - aMPC_Y_Ref[6,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[6,8] * aMPC_U_Plan[6,8]);
rTempVar := aMPC_Y_Pred[7,1] - aMPC_Y_Ref[7,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[7,1] * aMPC_U_Plan[7,1]);
rTempVar := aMPC_Y_Pred[7,2] - aMPC_Y_Ref[7,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[7,2] * aMPC_U_Plan[7,2]);
rTempVar := aMPC_Y_Pred[7,3] - aMPC_Y_Ref[7,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[7,3] * aMPC_U_Plan[7,3]);
rTempVar := aMPC_Y_Pred[7,4] - aMPC_Y_Ref[7,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[7,4] * aMPC_U_Plan[7,4]);
rTempVar := aMPC_Y_Pred[7,5] - aMPC_Y_Ref[7,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[7,5] * aMPC_U_Plan[7,5]);
rTempVar := aMPC_Y_Pred[7,6] - aMPC_Y_Ref[7,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[7,6] * aMPC_U_Plan[7,6]);
rTempVar := aMPC_Y_Pred[7,7] - aMPC_Y_Ref[7,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[7,7] * aMPC_U_Plan[7,7]);
rTempVar := aMPC_Y_Pred[7,8] - aMPC_Y_Ref[7,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[7,8] * aMPC_U_Plan[7,8]);
rTempVar := aMPC_Y_Pred[8,1] - aMPC_Y_Ref[8,1];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[1] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[1] * aMPC_U_Plan[8,1] * aMPC_U_Plan[8,1]);
rTempVar := aMPC_Y_Pred[8,2] - aMPC_Y_Ref[8,2];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[2] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[2] * aMPC_U_Plan[8,2] * aMPC_U_Plan[8,2]);
rTempVar := aMPC_Y_Pred[8,3] - aMPC_Y_Ref[8,3];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[3] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[3] * aMPC_U_Plan[8,3] * aMPC_U_Plan[8,3]);
rTempVar := aMPC_Y_Pred[8,4] - aMPC_Y_Ref[8,4];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[4] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[4] * aMPC_U_Plan[8,4] * aMPC_U_Plan[8,4]);
rTempVar := aMPC_Y_Pred[8,5] - aMPC_Y_Ref[8,5];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[5] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[5] * aMPC_U_Plan[8,5] * aMPC_U_Plan[8,5]);
rTempVar := aMPC_Y_Pred[8,6] - aMPC_Y_Ref[8,6];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[6] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[6] * aMPC_U_Plan[8,6] * aMPC_U_Plan[8,6]);
rTempVar := aMPC_Y_Pred[8,7] - aMPC_Y_Ref[8,7];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[7] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[7] * aMPC_U_Plan[8,7] * aMPC_U_Plan[8,7]);
rTempVar := aMPC_Y_Pred[8,8] - aMPC_Y_Ref[8,8];
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[8] * rTempVar * rTempVar);
rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[8] * aMPC_U_Plan[8,8] * aMPC_U_Plan[8,8]);

(* Step 3.5: Adjoint / Costate Backward Dynamic Propagation lambda[k, st] *)
(* Terminal Costate Step k=8: lambda[8] = C^T * P * (Y[8] - Y_ref[8]) *)
aMPC_Lambda[8,1] := aMat_C[1,1] * aMPC_P[1] * (aMPC_Y_Pred[8,1] - aMPC_Y_Ref[8,1]);
aMPC_Lambda[8,2] := aMat_C[2,2] * aMPC_P[2] * (aMPC_Y_Pred[8,2] - aMPC_Y_Ref[8,2]);
aMPC_Lambda[8,3] := aMat_C[3,3] * aMPC_P[3] * (aMPC_Y_Pred[8,3] - aMPC_Y_Ref[8,3]);
aMPC_Lambda[8,4] := aMat_C[4,4] * aMPC_P[4] * (aMPC_Y_Pred[8,4] - aMPC_Y_Ref[8,4]);
aMPC_Lambda[8,5] := aMat_C[5,5] * aMPC_P[5] * (aMPC_Y_Pred[8,5] - aMPC_Y_Ref[8,5]);
aMPC_Lambda[8,6] := aMat_C[6,6] * aMPC_P[6] * (aMPC_Y_Pred[8,6] - aMPC_Y_Ref[8,6]);
aMPC_Lambda[8,7] := aMat_C[7,7] * aMPC_P[7] * (aMPC_Y_Pred[8,7] - aMPC_Y_Ref[8,7]);
aMPC_Lambda[8,8] := aMat_C[8,8] * aMPC_P[8] * (aMPC_Y_Pred[8,8] - aMPC_Y_Ref[8,8]);

(* Backward Adjoint Step k=7: lambda[7] = C^T * Q * e[7] + A^T * lambda[8] *)
aMPC_Lambda[7,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[7,1] - aMPC_Y_Ref[7,1])) + (aMat_A[1,1] * aMPC_Lambda[8,1]) + (aMat_A[2,1] * aMPC_Lambda[8,2]) + (aMat_A[3,1] * aMPC_Lambda[8,3]) + (aMat_A[4,1] * aMPC_Lambda[8,4]) + (aMat_A[5,1] * aMPC_Lambda[8,5]) + (aMat_A[6,1] * aMPC_Lambda[8,6]) + (aMat_A[7,1] * aMPC_Lambda[8,7]) + (aMat_A[8,1] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[7,2] - aMPC_Y_Ref[7,2])) + (aMat_A[1,2] * aMPC_Lambda[8,1]) + (aMat_A[2,2] * aMPC_Lambda[8,2]) + (aMat_A[3,2] * aMPC_Lambda[8,3]) + (aMat_A[4,2] * aMPC_Lambda[8,4]) + (aMat_A[5,2] * aMPC_Lambda[8,5]) + (aMat_A[6,2] * aMPC_Lambda[8,6]) + (aMat_A[7,2] * aMPC_Lambda[8,7]) + (aMat_A[8,2] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[7,3] - aMPC_Y_Ref[7,3])) + (aMat_A[1,3] * aMPC_Lambda[8,1]) + (aMat_A[2,3] * aMPC_Lambda[8,2]) + (aMat_A[3,3] * aMPC_Lambda[8,3]) + (aMat_A[4,3] * aMPC_Lambda[8,4]) + (aMat_A[5,3] * aMPC_Lambda[8,5]) + (aMat_A[6,3] * aMPC_Lambda[8,6]) + (aMat_A[7,3] * aMPC_Lambda[8,7]) + (aMat_A[8,3] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[7,4] - aMPC_Y_Ref[7,4])) + (aMat_A[1,4] * aMPC_Lambda[8,1]) + (aMat_A[2,4] * aMPC_Lambda[8,2]) + (aMat_A[3,4] * aMPC_Lambda[8,3]) + (aMat_A[4,4] * aMPC_Lambda[8,4]) + (aMat_A[5,4] * aMPC_Lambda[8,5]) + (aMat_A[6,4] * aMPC_Lambda[8,6]) + (aMat_A[7,4] * aMPC_Lambda[8,7]) + (aMat_A[8,4] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[7,5] - aMPC_Y_Ref[7,5])) + (aMat_A[1,5] * aMPC_Lambda[8,1]) + (aMat_A[2,5] * aMPC_Lambda[8,2]) + (aMat_A[3,5] * aMPC_Lambda[8,3]) + (aMat_A[4,5] * aMPC_Lambda[8,4]) + (aMat_A[5,5] * aMPC_Lambda[8,5]) + (aMat_A[6,5] * aMPC_Lambda[8,6]) + (aMat_A[7,5] * aMPC_Lambda[8,7]) + (aMat_A[8,5] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[7,6] - aMPC_Y_Ref[7,6])) + (aMat_A[1,6] * aMPC_Lambda[8,1]) + (aMat_A[2,6] * aMPC_Lambda[8,2]) + (aMat_A[3,6] * aMPC_Lambda[8,3]) + (aMat_A[4,6] * aMPC_Lambda[8,4]) + (aMat_A[5,6] * aMPC_Lambda[8,5]) + (aMat_A[6,6] * aMPC_Lambda[8,6]) + (aMat_A[7,6] * aMPC_Lambda[8,7]) + (aMat_A[8,6] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[7,7] - aMPC_Y_Ref[7,7])) + (aMat_A[1,7] * aMPC_Lambda[8,1]) + (aMat_A[2,7] * aMPC_Lambda[8,2]) + (aMat_A[3,7] * aMPC_Lambda[8,3]) + (aMat_A[4,7] * aMPC_Lambda[8,4]) + (aMat_A[5,7] * aMPC_Lambda[8,5]) + (aMat_A[6,7] * aMPC_Lambda[8,6]) + (aMat_A[7,7] * aMPC_Lambda[8,7]) + (aMat_A[8,7] * aMPC_Lambda[8,8]);
aMPC_Lambda[7,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[7,8] - aMPC_Y_Ref[7,8])) + (aMat_A[1,8] * aMPC_Lambda[8,1]) + (aMat_A[2,8] * aMPC_Lambda[8,2]) + (aMat_A[3,8] * aMPC_Lambda[8,3]) + (aMat_A[4,8] * aMPC_Lambda[8,4]) + (aMat_A[5,8] * aMPC_Lambda[8,5]) + (aMat_A[6,8] * aMPC_Lambda[8,6]) + (aMat_A[7,8] * aMPC_Lambda[8,7]) + (aMat_A[8,8] * aMPC_Lambda[8,8]);

(* Backward Adjoint Step k=6: lambda[6] = C^T * Q * e[6] + A^T * lambda[7] *)
aMPC_Lambda[6,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[6,1] - aMPC_Y_Ref[6,1])) + (aMat_A[1,1] * aMPC_Lambda[7,1]) + (aMat_A[2,1] * aMPC_Lambda[7,2]) + (aMat_A[3,1] * aMPC_Lambda[7,3]) + (aMat_A[4,1] * aMPC_Lambda[7,4]) + (aMat_A[5,1] * aMPC_Lambda[7,5]) + (aMat_A[6,1] * aMPC_Lambda[7,6]) + (aMat_A[7,1] * aMPC_Lambda[7,7]) + (aMat_A[8,1] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[6,2] - aMPC_Y_Ref[6,2])) + (aMat_A[1,2] * aMPC_Lambda[7,1]) + (aMat_A[2,2] * aMPC_Lambda[7,2]) + (aMat_A[3,2] * aMPC_Lambda[7,3]) + (aMat_A[4,2] * aMPC_Lambda[7,4]) + (aMat_A[5,2] * aMPC_Lambda[7,5]) + (aMat_A[6,2] * aMPC_Lambda[7,6]) + (aMat_A[7,2] * aMPC_Lambda[7,7]) + (aMat_A[8,2] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[6,3] - aMPC_Y_Ref[6,3])) + (aMat_A[1,3] * aMPC_Lambda[7,1]) + (aMat_A[2,3] * aMPC_Lambda[7,2]) + (aMat_A[3,3] * aMPC_Lambda[7,3]) + (aMat_A[4,3] * aMPC_Lambda[7,4]) + (aMat_A[5,3] * aMPC_Lambda[7,5]) + (aMat_A[6,3] * aMPC_Lambda[7,6]) + (aMat_A[7,3] * aMPC_Lambda[7,7]) + (aMat_A[8,3] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[6,4] - aMPC_Y_Ref[6,4])) + (aMat_A[1,4] * aMPC_Lambda[7,1]) + (aMat_A[2,4] * aMPC_Lambda[7,2]) + (aMat_A[3,4] * aMPC_Lambda[7,3]) + (aMat_A[4,4] * aMPC_Lambda[7,4]) + (aMat_A[5,4] * aMPC_Lambda[7,5]) + (aMat_A[6,4] * aMPC_Lambda[7,6]) + (aMat_A[7,4] * aMPC_Lambda[7,7]) + (aMat_A[8,4] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[6,5] - aMPC_Y_Ref[6,5])) + (aMat_A[1,5] * aMPC_Lambda[7,1]) + (aMat_A[2,5] * aMPC_Lambda[7,2]) + (aMat_A[3,5] * aMPC_Lambda[7,3]) + (aMat_A[4,5] * aMPC_Lambda[7,4]) + (aMat_A[5,5] * aMPC_Lambda[7,5]) + (aMat_A[6,5] * aMPC_Lambda[7,6]) + (aMat_A[7,5] * aMPC_Lambda[7,7]) + (aMat_A[8,5] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[6,6] - aMPC_Y_Ref[6,6])) + (aMat_A[1,6] * aMPC_Lambda[7,1]) + (aMat_A[2,6] * aMPC_Lambda[7,2]) + (aMat_A[3,6] * aMPC_Lambda[7,3]) + (aMat_A[4,6] * aMPC_Lambda[7,4]) + (aMat_A[5,6] * aMPC_Lambda[7,5]) + (aMat_A[6,6] * aMPC_Lambda[7,6]) + (aMat_A[7,6] * aMPC_Lambda[7,7]) + (aMat_A[8,6] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[6,7] - aMPC_Y_Ref[6,7])) + (aMat_A[1,7] * aMPC_Lambda[7,1]) + (aMat_A[2,7] * aMPC_Lambda[7,2]) + (aMat_A[3,7] * aMPC_Lambda[7,3]) + (aMat_A[4,7] * aMPC_Lambda[7,4]) + (aMat_A[5,7] * aMPC_Lambda[7,5]) + (aMat_A[6,7] * aMPC_Lambda[7,6]) + (aMat_A[7,7] * aMPC_Lambda[7,7]) + (aMat_A[8,7] * aMPC_Lambda[7,8]);
aMPC_Lambda[6,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[6,8] - aMPC_Y_Ref[6,8])) + (aMat_A[1,8] * aMPC_Lambda[7,1]) + (aMat_A[2,8] * aMPC_Lambda[7,2]) + (aMat_A[3,8] * aMPC_Lambda[7,3]) + (aMat_A[4,8] * aMPC_Lambda[7,4]) + (aMat_A[5,8] * aMPC_Lambda[7,5]) + (aMat_A[6,8] * aMPC_Lambda[7,6]) + (aMat_A[7,8] * aMPC_Lambda[7,7]) + (aMat_A[8,8] * aMPC_Lambda[7,8]);

(* Backward Adjoint Step k=5: lambda[5] = C^T * Q * e[5] + A^T * lambda[6] *)
aMPC_Lambda[5,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[5,1] - aMPC_Y_Ref[5,1])) + (aMat_A[1,1] * aMPC_Lambda[6,1]) + (aMat_A[2,1] * aMPC_Lambda[6,2]) + (aMat_A[3,1] * aMPC_Lambda[6,3]) + (aMat_A[4,1] * aMPC_Lambda[6,4]) + (aMat_A[5,1] * aMPC_Lambda[6,5]) + (aMat_A[6,1] * aMPC_Lambda[6,6]) + (aMat_A[7,1] * aMPC_Lambda[6,7]) + (aMat_A[8,1] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[5,2] - aMPC_Y_Ref[5,2])) + (aMat_A[1,2] * aMPC_Lambda[6,1]) + (aMat_A[2,2] * aMPC_Lambda[6,2]) + (aMat_A[3,2] * aMPC_Lambda[6,3]) + (aMat_A[4,2] * aMPC_Lambda[6,4]) + (aMat_A[5,2] * aMPC_Lambda[6,5]) + (aMat_A[6,2] * aMPC_Lambda[6,6]) + (aMat_A[7,2] * aMPC_Lambda[6,7]) + (aMat_A[8,2] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[5,3] - aMPC_Y_Ref[5,3])) + (aMat_A[1,3] * aMPC_Lambda[6,1]) + (aMat_A[2,3] * aMPC_Lambda[6,2]) + (aMat_A[3,3] * aMPC_Lambda[6,3]) + (aMat_A[4,3] * aMPC_Lambda[6,4]) + (aMat_A[5,3] * aMPC_Lambda[6,5]) + (aMat_A[6,3] * aMPC_Lambda[6,6]) + (aMat_A[7,3] * aMPC_Lambda[6,7]) + (aMat_A[8,3] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[5,4] - aMPC_Y_Ref[5,4])) + (aMat_A[1,4] * aMPC_Lambda[6,1]) + (aMat_A[2,4] * aMPC_Lambda[6,2]) + (aMat_A[3,4] * aMPC_Lambda[6,3]) + (aMat_A[4,4] * aMPC_Lambda[6,4]) + (aMat_A[5,4] * aMPC_Lambda[6,5]) + (aMat_A[6,4] * aMPC_Lambda[6,6]) + (aMat_A[7,4] * aMPC_Lambda[6,7]) + (aMat_A[8,4] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[5,5] - aMPC_Y_Ref[5,5])) + (aMat_A[1,5] * aMPC_Lambda[6,1]) + (aMat_A[2,5] * aMPC_Lambda[6,2]) + (aMat_A[3,5] * aMPC_Lambda[6,3]) + (aMat_A[4,5] * aMPC_Lambda[6,4]) + (aMat_A[5,5] * aMPC_Lambda[6,5]) + (aMat_A[6,5] * aMPC_Lambda[6,6]) + (aMat_A[7,5] * aMPC_Lambda[6,7]) + (aMat_A[8,5] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[5,6] - aMPC_Y_Ref[5,6])) + (aMat_A[1,6] * aMPC_Lambda[6,1]) + (aMat_A[2,6] * aMPC_Lambda[6,2]) + (aMat_A[3,6] * aMPC_Lambda[6,3]) + (aMat_A[4,6] * aMPC_Lambda[6,4]) + (aMat_A[5,6] * aMPC_Lambda[6,5]) + (aMat_A[6,6] * aMPC_Lambda[6,6]) + (aMat_A[7,6] * aMPC_Lambda[6,7]) + (aMat_A[8,6] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[5,7] - aMPC_Y_Ref[5,7])) + (aMat_A[1,7] * aMPC_Lambda[6,1]) + (aMat_A[2,7] * aMPC_Lambda[6,2]) + (aMat_A[3,7] * aMPC_Lambda[6,3]) + (aMat_A[4,7] * aMPC_Lambda[6,4]) + (aMat_A[5,7] * aMPC_Lambda[6,5]) + (aMat_A[6,7] * aMPC_Lambda[6,6]) + (aMat_A[7,7] * aMPC_Lambda[6,7]) + (aMat_A[8,7] * aMPC_Lambda[6,8]);
aMPC_Lambda[5,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[5,8] - aMPC_Y_Ref[5,8])) + (aMat_A[1,8] * aMPC_Lambda[6,1]) + (aMat_A[2,8] * aMPC_Lambda[6,2]) + (aMat_A[3,8] * aMPC_Lambda[6,3]) + (aMat_A[4,8] * aMPC_Lambda[6,4]) + (aMat_A[5,8] * aMPC_Lambda[6,5]) + (aMat_A[6,8] * aMPC_Lambda[6,6]) + (aMat_A[7,8] * aMPC_Lambda[6,7]) + (aMat_A[8,8] * aMPC_Lambda[6,8]);

(* Backward Adjoint Step k=4: lambda[4] = C^T * Q * e[4] + A^T * lambda[5] *)
aMPC_Lambda[4,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[4,1] - aMPC_Y_Ref[4,1])) + (aMat_A[1,1] * aMPC_Lambda[5,1]) + (aMat_A[2,1] * aMPC_Lambda[5,2]) + (aMat_A[3,1] * aMPC_Lambda[5,3]) + (aMat_A[4,1] * aMPC_Lambda[5,4]) + (aMat_A[5,1] * aMPC_Lambda[5,5]) + (aMat_A[6,1] * aMPC_Lambda[5,6]) + (aMat_A[7,1] * aMPC_Lambda[5,7]) + (aMat_A[8,1] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[4,2] - aMPC_Y_Ref[4,2])) + (aMat_A[1,2] * aMPC_Lambda[5,1]) + (aMat_A[2,2] * aMPC_Lambda[5,2]) + (aMat_A[3,2] * aMPC_Lambda[5,3]) + (aMat_A[4,2] * aMPC_Lambda[5,4]) + (aMat_A[5,2] * aMPC_Lambda[5,5]) + (aMat_A[6,2] * aMPC_Lambda[5,6]) + (aMat_A[7,2] * aMPC_Lambda[5,7]) + (aMat_A[8,2] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[4,3] - aMPC_Y_Ref[4,3])) + (aMat_A[1,3] * aMPC_Lambda[5,1]) + (aMat_A[2,3] * aMPC_Lambda[5,2]) + (aMat_A[3,3] * aMPC_Lambda[5,3]) + (aMat_A[4,3] * aMPC_Lambda[5,4]) + (aMat_A[5,3] * aMPC_Lambda[5,5]) + (aMat_A[6,3] * aMPC_Lambda[5,6]) + (aMat_A[7,3] * aMPC_Lambda[5,7]) + (aMat_A[8,3] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[4,4] - aMPC_Y_Ref[4,4])) + (aMat_A[1,4] * aMPC_Lambda[5,1]) + (aMat_A[2,4] * aMPC_Lambda[5,2]) + (aMat_A[3,4] * aMPC_Lambda[5,3]) + (aMat_A[4,4] * aMPC_Lambda[5,4]) + (aMat_A[5,4] * aMPC_Lambda[5,5]) + (aMat_A[6,4] * aMPC_Lambda[5,6]) + (aMat_A[7,4] * aMPC_Lambda[5,7]) + (aMat_A[8,4] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[4,5] - aMPC_Y_Ref[4,5])) + (aMat_A[1,5] * aMPC_Lambda[5,1]) + (aMat_A[2,5] * aMPC_Lambda[5,2]) + (aMat_A[3,5] * aMPC_Lambda[5,3]) + (aMat_A[4,5] * aMPC_Lambda[5,4]) + (aMat_A[5,5] * aMPC_Lambda[5,5]) + (aMat_A[6,5] * aMPC_Lambda[5,6]) + (aMat_A[7,5] * aMPC_Lambda[5,7]) + (aMat_A[8,5] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[4,6] - aMPC_Y_Ref[4,6])) + (aMat_A[1,6] * aMPC_Lambda[5,1]) + (aMat_A[2,6] * aMPC_Lambda[5,2]) + (aMat_A[3,6] * aMPC_Lambda[5,3]) + (aMat_A[4,6] * aMPC_Lambda[5,4]) + (aMat_A[5,6] * aMPC_Lambda[5,5]) + (aMat_A[6,6] * aMPC_Lambda[5,6]) + (aMat_A[7,6] * aMPC_Lambda[5,7]) + (aMat_A[8,6] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[4,7] - aMPC_Y_Ref[4,7])) + (aMat_A[1,7] * aMPC_Lambda[5,1]) + (aMat_A[2,7] * aMPC_Lambda[5,2]) + (aMat_A[3,7] * aMPC_Lambda[5,3]) + (aMat_A[4,7] * aMPC_Lambda[5,4]) + (aMat_A[5,7] * aMPC_Lambda[5,5]) + (aMat_A[6,7] * aMPC_Lambda[5,6]) + (aMat_A[7,7] * aMPC_Lambda[5,7]) + (aMat_A[8,7] * aMPC_Lambda[5,8]);
aMPC_Lambda[4,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[4,8] - aMPC_Y_Ref[4,8])) + (aMat_A[1,8] * aMPC_Lambda[5,1]) + (aMat_A[2,8] * aMPC_Lambda[5,2]) + (aMat_A[3,8] * aMPC_Lambda[5,3]) + (aMat_A[4,8] * aMPC_Lambda[5,4]) + (aMat_A[5,8] * aMPC_Lambda[5,5]) + (aMat_A[6,8] * aMPC_Lambda[5,6]) + (aMat_A[7,8] * aMPC_Lambda[5,7]) + (aMat_A[8,8] * aMPC_Lambda[5,8]);

(* Backward Adjoint Step k=3: lambda[3] = C^T * Q * e[3] + A^T * lambda[4] *)
aMPC_Lambda[3,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[3,1] - aMPC_Y_Ref[3,1])) + (aMat_A[1,1] * aMPC_Lambda[4,1]) + (aMat_A[2,1] * aMPC_Lambda[4,2]) + (aMat_A[3,1] * aMPC_Lambda[4,3]) + (aMat_A[4,1] * aMPC_Lambda[4,4]) + (aMat_A[5,1] * aMPC_Lambda[4,5]) + (aMat_A[6,1] * aMPC_Lambda[4,6]) + (aMat_A[7,1] * aMPC_Lambda[4,7]) + (aMat_A[8,1] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[3,2] - aMPC_Y_Ref[3,2])) + (aMat_A[1,2] * aMPC_Lambda[4,1]) + (aMat_A[2,2] * aMPC_Lambda[4,2]) + (aMat_A[3,2] * aMPC_Lambda[4,3]) + (aMat_A[4,2] * aMPC_Lambda[4,4]) + (aMat_A[5,2] * aMPC_Lambda[4,5]) + (aMat_A[6,2] * aMPC_Lambda[4,6]) + (aMat_A[7,2] * aMPC_Lambda[4,7]) + (aMat_A[8,2] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[3,3] - aMPC_Y_Ref[3,3])) + (aMat_A[1,3] * aMPC_Lambda[4,1]) + (aMat_A[2,3] * aMPC_Lambda[4,2]) + (aMat_A[3,3] * aMPC_Lambda[4,3]) + (aMat_A[4,3] * aMPC_Lambda[4,4]) + (aMat_A[5,3] * aMPC_Lambda[4,5]) + (aMat_A[6,3] * aMPC_Lambda[4,6]) + (aMat_A[7,3] * aMPC_Lambda[4,7]) + (aMat_A[8,3] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[3,4] - aMPC_Y_Ref[3,4])) + (aMat_A[1,4] * aMPC_Lambda[4,1]) + (aMat_A[2,4] * aMPC_Lambda[4,2]) + (aMat_A[3,4] * aMPC_Lambda[4,3]) + (aMat_A[4,4] * aMPC_Lambda[4,4]) + (aMat_A[5,4] * aMPC_Lambda[4,5]) + (aMat_A[6,4] * aMPC_Lambda[4,6]) + (aMat_A[7,4] * aMPC_Lambda[4,7]) + (aMat_A[8,4] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[3,5] - aMPC_Y_Ref[3,5])) + (aMat_A[1,5] * aMPC_Lambda[4,1]) + (aMat_A[2,5] * aMPC_Lambda[4,2]) + (aMat_A[3,5] * aMPC_Lambda[4,3]) + (aMat_A[4,5] * aMPC_Lambda[4,4]) + (aMat_A[5,5] * aMPC_Lambda[4,5]) + (aMat_A[6,5] * aMPC_Lambda[4,6]) + (aMat_A[7,5] * aMPC_Lambda[4,7]) + (aMat_A[8,5] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[3,6] - aMPC_Y_Ref[3,6])) + (aMat_A[1,6] * aMPC_Lambda[4,1]) + (aMat_A[2,6] * aMPC_Lambda[4,2]) + (aMat_A[3,6] * aMPC_Lambda[4,3]) + (aMat_A[4,6] * aMPC_Lambda[4,4]) + (aMat_A[5,6] * aMPC_Lambda[4,5]) + (aMat_A[6,6] * aMPC_Lambda[4,6]) + (aMat_A[7,6] * aMPC_Lambda[4,7]) + (aMat_A[8,6] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[3,7] - aMPC_Y_Ref[3,7])) + (aMat_A[1,7] * aMPC_Lambda[4,1]) + (aMat_A[2,7] * aMPC_Lambda[4,2]) + (aMat_A[3,7] * aMPC_Lambda[4,3]) + (aMat_A[4,7] * aMPC_Lambda[4,4]) + (aMat_A[5,7] * aMPC_Lambda[4,5]) + (aMat_A[6,7] * aMPC_Lambda[4,6]) + (aMat_A[7,7] * aMPC_Lambda[4,7]) + (aMat_A[8,7] * aMPC_Lambda[4,8]);
aMPC_Lambda[3,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[3,8] - aMPC_Y_Ref[3,8])) + (aMat_A[1,8] * aMPC_Lambda[4,1]) + (aMat_A[2,8] * aMPC_Lambda[4,2]) + (aMat_A[3,8] * aMPC_Lambda[4,3]) + (aMat_A[4,8] * aMPC_Lambda[4,4]) + (aMat_A[5,8] * aMPC_Lambda[4,5]) + (aMat_A[6,8] * aMPC_Lambda[4,6]) + (aMat_A[7,8] * aMPC_Lambda[4,7]) + (aMat_A[8,8] * aMPC_Lambda[4,8]);

(* Backward Adjoint Step k=2: lambda[2] = C^T * Q * e[2] + A^T * lambda[3] *)
aMPC_Lambda[2,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[2,1] - aMPC_Y_Ref[2,1])) + (aMat_A[1,1] * aMPC_Lambda[3,1]) + (aMat_A[2,1] * aMPC_Lambda[3,2]) + (aMat_A[3,1] * aMPC_Lambda[3,3]) + (aMat_A[4,1] * aMPC_Lambda[3,4]) + (aMat_A[5,1] * aMPC_Lambda[3,5]) + (aMat_A[6,1] * aMPC_Lambda[3,6]) + (aMat_A[7,1] * aMPC_Lambda[3,7]) + (aMat_A[8,1] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[2,2] - aMPC_Y_Ref[2,2])) + (aMat_A[1,2] * aMPC_Lambda[3,1]) + (aMat_A[2,2] * aMPC_Lambda[3,2]) + (aMat_A[3,2] * aMPC_Lambda[3,3]) + (aMat_A[4,2] * aMPC_Lambda[3,4]) + (aMat_A[5,2] * aMPC_Lambda[3,5]) + (aMat_A[6,2] * aMPC_Lambda[3,6]) + (aMat_A[7,2] * aMPC_Lambda[3,7]) + (aMat_A[8,2] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[2,3] - aMPC_Y_Ref[2,3])) + (aMat_A[1,3] * aMPC_Lambda[3,1]) + (aMat_A[2,3] * aMPC_Lambda[3,2]) + (aMat_A[3,3] * aMPC_Lambda[3,3]) + (aMat_A[4,3] * aMPC_Lambda[3,4]) + (aMat_A[5,3] * aMPC_Lambda[3,5]) + (aMat_A[6,3] * aMPC_Lambda[3,6]) + (aMat_A[7,3] * aMPC_Lambda[3,7]) + (aMat_A[8,3] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[2,4] - aMPC_Y_Ref[2,4])) + (aMat_A[1,4] * aMPC_Lambda[3,1]) + (aMat_A[2,4] * aMPC_Lambda[3,2]) + (aMat_A[3,4] * aMPC_Lambda[3,3]) + (aMat_A[4,4] * aMPC_Lambda[3,4]) + (aMat_A[5,4] * aMPC_Lambda[3,5]) + (aMat_A[6,4] * aMPC_Lambda[3,6]) + (aMat_A[7,4] * aMPC_Lambda[3,7]) + (aMat_A[8,4] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[2,5] - aMPC_Y_Ref[2,5])) + (aMat_A[1,5] * aMPC_Lambda[3,1]) + (aMat_A[2,5] * aMPC_Lambda[3,2]) + (aMat_A[3,5] * aMPC_Lambda[3,3]) + (aMat_A[4,5] * aMPC_Lambda[3,4]) + (aMat_A[5,5] * aMPC_Lambda[3,5]) + (aMat_A[6,5] * aMPC_Lambda[3,6]) + (aMat_A[7,5] * aMPC_Lambda[3,7]) + (aMat_A[8,5] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[2,6] - aMPC_Y_Ref[2,6])) + (aMat_A[1,6] * aMPC_Lambda[3,1]) + (aMat_A[2,6] * aMPC_Lambda[3,2]) + (aMat_A[3,6] * aMPC_Lambda[3,3]) + (aMat_A[4,6] * aMPC_Lambda[3,4]) + (aMat_A[5,6] * aMPC_Lambda[3,5]) + (aMat_A[6,6] * aMPC_Lambda[3,6]) + (aMat_A[7,6] * aMPC_Lambda[3,7]) + (aMat_A[8,6] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[2,7] - aMPC_Y_Ref[2,7])) + (aMat_A[1,7] * aMPC_Lambda[3,1]) + (aMat_A[2,7] * aMPC_Lambda[3,2]) + (aMat_A[3,7] * aMPC_Lambda[3,3]) + (aMat_A[4,7] * aMPC_Lambda[3,4]) + (aMat_A[5,7] * aMPC_Lambda[3,5]) + (aMat_A[6,7] * aMPC_Lambda[3,6]) + (aMat_A[7,7] * aMPC_Lambda[3,7]) + (aMat_A[8,7] * aMPC_Lambda[3,8]);
aMPC_Lambda[2,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[2,8] - aMPC_Y_Ref[2,8])) + (aMat_A[1,8] * aMPC_Lambda[3,1]) + (aMat_A[2,8] * aMPC_Lambda[3,2]) + (aMat_A[3,8] * aMPC_Lambda[3,3]) + (aMat_A[4,8] * aMPC_Lambda[3,4]) + (aMat_A[5,8] * aMPC_Lambda[3,5]) + (aMat_A[6,8] * aMPC_Lambda[3,6]) + (aMat_A[7,8] * aMPC_Lambda[3,7]) + (aMat_A[8,8] * aMPC_Lambda[3,8]);

(* Backward Adjoint Step k=1: lambda[1] = C^T * Q * e[1] + A^T * lambda[2] *)
aMPC_Lambda[1,1] := (aMat_C[1,1] * aMPC_Q[1] * (aMPC_Y_Pred[1,1] - aMPC_Y_Ref[1,1])) + (aMat_A[1,1] * aMPC_Lambda[2,1]) + (aMat_A[2,1] * aMPC_Lambda[2,2]) + (aMat_A[3,1] * aMPC_Lambda[2,3]) + (aMat_A[4,1] * aMPC_Lambda[2,4]) + (aMat_A[5,1] * aMPC_Lambda[2,5]) + (aMat_A[6,1] * aMPC_Lambda[2,6]) + (aMat_A[7,1] * aMPC_Lambda[2,7]) + (aMat_A[8,1] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,2] := (aMat_C[2,2] * aMPC_Q[2] * (aMPC_Y_Pred[1,2] - aMPC_Y_Ref[1,2])) + (aMat_A[1,2] * aMPC_Lambda[2,1]) + (aMat_A[2,2] * aMPC_Lambda[2,2]) + (aMat_A[3,2] * aMPC_Lambda[2,3]) + (aMat_A[4,2] * aMPC_Lambda[2,4]) + (aMat_A[5,2] * aMPC_Lambda[2,5]) + (aMat_A[6,2] * aMPC_Lambda[2,6]) + (aMat_A[7,2] * aMPC_Lambda[2,7]) + (aMat_A[8,2] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,3] := (aMat_C[3,3] * aMPC_Q[3] * (aMPC_Y_Pred[1,3] - aMPC_Y_Ref[1,3])) + (aMat_A[1,3] * aMPC_Lambda[2,1]) + (aMat_A[2,3] * aMPC_Lambda[2,2]) + (aMat_A[3,3] * aMPC_Lambda[2,3]) + (aMat_A[4,3] * aMPC_Lambda[2,4]) + (aMat_A[5,3] * aMPC_Lambda[2,5]) + (aMat_A[6,3] * aMPC_Lambda[2,6]) + (aMat_A[7,3] * aMPC_Lambda[2,7]) + (aMat_A[8,3] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,4] := (aMat_C[4,4] * aMPC_Q[4] * (aMPC_Y_Pred[1,4] - aMPC_Y_Ref[1,4])) + (aMat_A[1,4] * aMPC_Lambda[2,1]) + (aMat_A[2,4] * aMPC_Lambda[2,2]) + (aMat_A[3,4] * aMPC_Lambda[2,3]) + (aMat_A[4,4] * aMPC_Lambda[2,4]) + (aMat_A[5,4] * aMPC_Lambda[2,5]) + (aMat_A[6,4] * aMPC_Lambda[2,6]) + (aMat_A[7,4] * aMPC_Lambda[2,7]) + (aMat_A[8,4] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,5] := (aMat_C[5,5] * aMPC_Q[5] * (aMPC_Y_Pred[1,5] - aMPC_Y_Ref[1,5])) + (aMat_A[1,5] * aMPC_Lambda[2,1]) + (aMat_A[2,5] * aMPC_Lambda[2,2]) + (aMat_A[3,5] * aMPC_Lambda[2,3]) + (aMat_A[4,5] * aMPC_Lambda[2,4]) + (aMat_A[5,5] * aMPC_Lambda[2,5]) + (aMat_A[6,5] * aMPC_Lambda[2,6]) + (aMat_A[7,5] * aMPC_Lambda[2,7]) + (aMat_A[8,5] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,6] := (aMat_C[6,6] * aMPC_Q[6] * (aMPC_Y_Pred[1,6] - aMPC_Y_Ref[1,6])) + (aMat_A[1,6] * aMPC_Lambda[2,1]) + (aMat_A[2,6] * aMPC_Lambda[2,2]) + (aMat_A[3,6] * aMPC_Lambda[2,3]) + (aMat_A[4,6] * aMPC_Lambda[2,4]) + (aMat_A[5,6] * aMPC_Lambda[2,5]) + (aMat_A[6,6] * aMPC_Lambda[2,6]) + (aMat_A[7,6] * aMPC_Lambda[2,7]) + (aMat_A[8,6] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,7] := (aMat_C[7,7] * aMPC_Q[7] * (aMPC_Y_Pred[1,7] - aMPC_Y_Ref[1,7])) + (aMat_A[1,7] * aMPC_Lambda[2,1]) + (aMat_A[2,7] * aMPC_Lambda[2,2]) + (aMat_A[3,7] * aMPC_Lambda[2,3]) + (aMat_A[4,7] * aMPC_Lambda[2,4]) + (aMat_A[5,7] * aMPC_Lambda[2,5]) + (aMat_A[6,7] * aMPC_Lambda[2,6]) + (aMat_A[7,7] * aMPC_Lambda[2,7]) + (aMat_A[8,7] * aMPC_Lambda[2,8]);
aMPC_Lambda[1,8] := (aMat_C[8,8] * aMPC_Q[8] * (aMPC_Y_Pred[1,8] - aMPC_Y_Ref[1,8])) + (aMat_A[1,8] * aMPC_Lambda[2,1]) + (aMat_A[2,8] * aMPC_Lambda[2,2]) + (aMat_A[3,8] * aMPC_Lambda[2,3]) + (aMat_A[4,8] * aMPC_Lambda[2,4]) + (aMat_A[5,8] * aMPC_Lambda[2,5]) + (aMat_A[6,8] * aMPC_Lambda[2,6]) + (aMat_A[7,8] * aMPC_Lambda[2,7]) + (aMat_A[8,8] * aMPC_Lambda[2,8]);

(* Step 3.6: Unrolled Cost Functional Gradient Synthesis dJ/dU[k, act] *)
(* --- Horizon Step k=1: Gradient dJ/dU[1] = R*U + S*(U - U_prev) + B^T*lambda[1] --- *)
aMPC_Grad[1,1] := (aMPC_R[1] * aMPC_U_Plan[1,1]) + (aMPC_S[1] * (aMPC_U_Plan[1,1] - aMPC_U_Prev[1])) + (aMat_B[1,1] * aMPC_Lambda[1,1]) + (aMat_B[2,1] * aMPC_Lambda[1,2]) + (aMat_B[3,1] * aMPC_Lambda[1,3]) + (aMat_B[4,1] * aMPC_Lambda[1,4]) + (aMat_B[5,1] * aMPC_Lambda[1,5]) + (aMat_B[6,1] * aMPC_Lambda[1,6]) + (aMat_B[7,1] * aMPC_Lambda[1,7]) + (aMat_B[8,1] * aMPC_Lambda[1,8]);
aMPC_Grad[1,2] := (aMPC_R[2] * aMPC_U_Plan[1,2]) + (aMPC_S[2] * (aMPC_U_Plan[1,2] - aMPC_U_Prev[2])) + (aMat_B[1,2] * aMPC_Lambda[1,1]) + (aMat_B[2,2] * aMPC_Lambda[1,2]) + (aMat_B[3,2] * aMPC_Lambda[1,3]) + (aMat_B[4,2] * aMPC_Lambda[1,4]) + (aMat_B[5,2] * aMPC_Lambda[1,5]) + (aMat_B[6,2] * aMPC_Lambda[1,6]) + (aMat_B[7,2] * aMPC_Lambda[1,7]) + (aMat_B[8,2] * aMPC_Lambda[1,8]);
aMPC_Grad[1,3] := (aMPC_R[3] * aMPC_U_Plan[1,3]) + (aMPC_S[3] * (aMPC_U_Plan[1,3] - aMPC_U_Prev[3])) + (aMat_B[1,3] * aMPC_Lambda[1,1]) + (aMat_B[2,3] * aMPC_Lambda[1,2]) + (aMat_B[3,3] * aMPC_Lambda[1,3]) + (aMat_B[4,3] * aMPC_Lambda[1,4]) + (aMat_B[5,3] * aMPC_Lambda[1,5]) + (aMat_B[6,3] * aMPC_Lambda[1,6]) + (aMat_B[7,3] * aMPC_Lambda[1,7]) + (aMat_B[8,3] * aMPC_Lambda[1,8]);
aMPC_Grad[1,4] := (aMPC_R[4] * aMPC_U_Plan[1,4]) + (aMPC_S[4] * (aMPC_U_Plan[1,4] - aMPC_U_Prev[4])) + (aMat_B[1,4] * aMPC_Lambda[1,1]) + (aMat_B[2,4] * aMPC_Lambda[1,2]) + (aMat_B[3,4] * aMPC_Lambda[1,3]) + (aMat_B[4,4] * aMPC_Lambda[1,4]) + (aMat_B[5,4] * aMPC_Lambda[1,5]) + (aMat_B[6,4] * aMPC_Lambda[1,6]) + (aMat_B[7,4] * aMPC_Lambda[1,7]) + (aMat_B[8,4] * aMPC_Lambda[1,8]);
aMPC_Grad[1,5] := (aMPC_R[5] * aMPC_U_Plan[1,5]) + (aMPC_S[5] * (aMPC_U_Plan[1,5] - aMPC_U_Prev[5])) + (aMat_B[1,5] * aMPC_Lambda[1,1]) + (aMat_B[2,5] * aMPC_Lambda[1,2]) + (aMat_B[3,5] * aMPC_Lambda[1,3]) + (aMat_B[4,5] * aMPC_Lambda[1,4]) + (aMat_B[5,5] * aMPC_Lambda[1,5]) + (aMat_B[6,5] * aMPC_Lambda[1,6]) + (aMat_B[7,5] * aMPC_Lambda[1,7]) + (aMat_B[8,5] * aMPC_Lambda[1,8]);
aMPC_Grad[1,6] := (aMPC_R[6] * aMPC_U_Plan[1,6]) + (aMPC_S[6] * (aMPC_U_Plan[1,6] - aMPC_U_Prev[6])) + (aMat_B[1,6] * aMPC_Lambda[1,1]) + (aMat_B[2,6] * aMPC_Lambda[1,2]) + (aMat_B[3,6] * aMPC_Lambda[1,3]) + (aMat_B[4,6] * aMPC_Lambda[1,4]) + (aMat_B[5,6] * aMPC_Lambda[1,5]) + (aMat_B[6,6] * aMPC_Lambda[1,6]) + (aMat_B[7,6] * aMPC_Lambda[1,7]) + (aMat_B[8,6] * aMPC_Lambda[1,8]);
aMPC_Grad[1,7] := (aMPC_R[7] * aMPC_U_Plan[1,7]) + (aMPC_S[7] * (aMPC_U_Plan[1,7] - aMPC_U_Prev[7])) + (aMat_B[1,7] * aMPC_Lambda[1,1]) + (aMat_B[2,7] * aMPC_Lambda[1,2]) + (aMat_B[3,7] * aMPC_Lambda[1,3]) + (aMat_B[4,7] * aMPC_Lambda[1,4]) + (aMat_B[5,7] * aMPC_Lambda[1,5]) + (aMat_B[6,7] * aMPC_Lambda[1,6]) + (aMat_B[7,7] * aMPC_Lambda[1,7]) + (aMat_B[8,7] * aMPC_Lambda[1,8]);
aMPC_Grad[1,8] := (aMPC_R[8] * aMPC_U_Plan[1,8]) + (aMPC_S[8] * (aMPC_U_Plan[1,8] - aMPC_U_Prev[8])) + (aMat_B[1,8] * aMPC_Lambda[1,1]) + (aMat_B[2,8] * aMPC_Lambda[1,2]) + (aMat_B[3,8] * aMPC_Lambda[1,3]) + (aMat_B[4,8] * aMPC_Lambda[1,4]) + (aMat_B[5,8] * aMPC_Lambda[1,5]) + (aMat_B[6,8] * aMPC_Lambda[1,6]) + (aMat_B[7,8] * aMPC_Lambda[1,7]) + (aMat_B[8,8] * aMPC_Lambda[1,8]);

(* --- Horizon Step k=2: Gradient dJ/dU[2] = R*U + S*(U - U_prev) + B^T*lambda[2] --- *)
aMPC_Grad[2,1] := (aMPC_R[1] * aMPC_U_Plan[2,1]) + (aMPC_S[1] * (aMPC_U_Plan[2,1] - aMPC_U_Plan[1,1])) + (aMat_B[1,1] * aMPC_Lambda[2,1]) + (aMat_B[2,1] * aMPC_Lambda[2,2]) + (aMat_B[3,1] * aMPC_Lambda[2,3]) + (aMat_B[4,1] * aMPC_Lambda[2,4]) + (aMat_B[5,1] * aMPC_Lambda[2,5]) + (aMat_B[6,1] * aMPC_Lambda[2,6]) + (aMat_B[7,1] * aMPC_Lambda[2,7]) + (aMat_B[8,1] * aMPC_Lambda[2,8]);
aMPC_Grad[2,2] := (aMPC_R[2] * aMPC_U_Plan[2,2]) + (aMPC_S[2] * (aMPC_U_Plan[2,2] - aMPC_U_Plan[1,2])) + (aMat_B[1,2] * aMPC_Lambda[2,1]) + (aMat_B[2,2] * aMPC_Lambda[2,2]) + (aMat_B[3,2] * aMPC_Lambda[2,3]) + (aMat_B[4,2] * aMPC_Lambda[2,4]) + (aMat_B[5,2] * aMPC_Lambda[2,5]) + (aMat_B[6,2] * aMPC_Lambda[2,6]) + (aMat_B[7,2] * aMPC_Lambda[2,7]) + (aMat_B[8,2] * aMPC_Lambda[2,8]);
aMPC_Grad[2,3] := (aMPC_R[3] * aMPC_U_Plan[2,3]) + (aMPC_S[3] * (aMPC_U_Plan[2,3] - aMPC_U_Plan[1,3])) + (aMat_B[1,3] * aMPC_Lambda[2,1]) + (aMat_B[2,3] * aMPC_Lambda[2,2]) + (aMat_B[3,3] * aMPC_Lambda[2,3]) + (aMat_B[4,3] * aMPC_Lambda[2,4]) + (aMat_B[5,3] * aMPC_Lambda[2,5]) + (aMat_B[6,3] * aMPC_Lambda[2,6]) + (aMat_B[7,3] * aMPC_Lambda[2,7]) + (aMat_B[8,3] * aMPC_Lambda[2,8]);
aMPC_Grad[2,4] := (aMPC_R[4] * aMPC_U_Plan[2,4]) + (aMPC_S[4] * (aMPC_U_Plan[2,4] - aMPC_U_Plan[1,4])) + (aMat_B[1,4] * aMPC_Lambda[2,1]) + (aMat_B[2,4] * aMPC_Lambda[2,2]) + (aMat_B[3,4] * aMPC_Lambda[2,3]) + (aMat_B[4,4] * aMPC_Lambda[2,4]) + (aMat_B[5,4] * aMPC_Lambda[2,5]) + (aMat_B[6,4] * aMPC_Lambda[2,6]) + (aMat_B[7,4] * aMPC_Lambda[2,7]) + (aMat_B[8,4] * aMPC_Lambda[2,8]);
aMPC_Grad[2,5] := (aMPC_R[5] * aMPC_U_Plan[2,5]) + (aMPC_S[5] * (aMPC_U_Plan[2,5] - aMPC_U_Plan[1,5])) + (aMat_B[1,5] * aMPC_Lambda[2,1]) + (aMat_B[2,5] * aMPC_Lambda[2,2]) + (aMat_B[3,5] * aMPC_Lambda[2,3]) + (aMat_B[4,5] * aMPC_Lambda[2,4]) + (aMat_B[5,5] * aMPC_Lambda[2,5]) + (aMat_B[6,5] * aMPC_Lambda[2,6]) + (aMat_B[7,5] * aMPC_Lambda[2,7]) + (aMat_B[8,5] * aMPC_Lambda[2,8]);
aMPC_Grad[2,6] := (aMPC_R[6] * aMPC_U_Plan[2,6]) + (aMPC_S[6] * (aMPC_U_Plan[2,6] - aMPC_U_Plan[1,6])) + (aMat_B[1,6] * aMPC_Lambda[2,1]) + (aMat_B[2,6] * aMPC_Lambda[2,2]) + (aMat_B[3,6] * aMPC_Lambda[2,3]) + (aMat_B[4,6] * aMPC_Lambda[2,4]) + (aMat_B[5,6] * aMPC_Lambda[2,5]) + (aMat_B[6,6] * aMPC_Lambda[2,6]) + (aMat_B[7,6] * aMPC_Lambda[2,7]) + (aMat_B[8,6] * aMPC_Lambda[2,8]);
aMPC_Grad[2,7] := (aMPC_R[7] * aMPC_U_Plan[2,7]) + (aMPC_S[7] * (aMPC_U_Plan[2,7] - aMPC_U_Plan[1,7])) + (aMat_B[1,7] * aMPC_Lambda[2,1]) + (aMat_B[2,7] * aMPC_Lambda[2,2]) + (aMat_B[3,7] * aMPC_Lambda[2,3]) + (aMat_B[4,7] * aMPC_Lambda[2,4]) + (aMat_B[5,7] * aMPC_Lambda[2,5]) + (aMat_B[6,7] * aMPC_Lambda[2,6]) + (aMat_B[7,7] * aMPC_Lambda[2,7]) + (aMat_B[8,7] * aMPC_Lambda[2,8]);
aMPC_Grad[2,8] := (aMPC_R[8] * aMPC_U_Plan[2,8]) + (aMPC_S[8] * (aMPC_U_Plan[2,8] - aMPC_U_Plan[1,8])) + (aMat_B[1,8] * aMPC_Lambda[2,1]) + (aMat_B[2,8] * aMPC_Lambda[2,2]) + (aMat_B[3,8] * aMPC_Lambda[2,3]) + (aMat_B[4,8] * aMPC_Lambda[2,4]) + (aMat_B[5,8] * aMPC_Lambda[2,5]) + (aMat_B[6,8] * aMPC_Lambda[2,6]) + (aMat_B[7,8] * aMPC_Lambda[2,7]) + (aMat_B[8,8] * aMPC_Lambda[2,8]);

(* --- Horizon Step k=3: Gradient dJ/dU[3] = R*U + S*(U - U_prev) + B^T*lambda[3] --- *)
aMPC_Grad[3,1] := (aMPC_R[1] * aMPC_U_Plan[3,1]) + (aMPC_S[1] * (aMPC_U_Plan[3,1] - aMPC_U_Plan[2,1])) + (aMat_B[1,1] * aMPC_Lambda[3,1]) + (aMat_B[2,1] * aMPC_Lambda[3,2]) + (aMat_B[3,1] * aMPC_Lambda[3,3]) + (aMat_B[4,1] * aMPC_Lambda[3,4]) + (aMat_B[5,1] * aMPC_Lambda[3,5]) + (aMat_B[6,1] * aMPC_Lambda[3,6]) + (aMat_B[7,1] * aMPC_Lambda[3,7]) + (aMat_B[8,1] * aMPC_Lambda[3,8]);
aMPC_Grad[3,2] := (aMPC_R[2] * aMPC_U_Plan[3,2]) + (aMPC_S[2] * (aMPC_U_Plan[3,2] - aMPC_U_Plan[2,2])) + (aMat_B[1,2] * aMPC_Lambda[3,1]) + (aMat_B[2,2] * aMPC_Lambda[3,2]) + (aMat_B[3,2] * aMPC_Lambda[3,3]) + (aMat_B[4,2] * aMPC_Lambda[3,4]) + (aMat_B[5,2] * aMPC_Lambda[3,5]) + (aMat_B[6,2] * aMPC_Lambda[3,6]) + (aMat_B[7,2] * aMPC_Lambda[3,7]) + (aMat_B[8,2] * aMPC_Lambda[3,8]);
aMPC_Grad[3,3] := (aMPC_R[3] * aMPC_U_Plan[3,3]) + (aMPC_S[3] * (aMPC_U_Plan[3,3] - aMPC_U_Plan[2,3])) + (aMat_B[1,3] * aMPC_Lambda[3,1]) + (aMat_B[2,3] * aMPC_Lambda[3,2]) + (aMat_B[3,3] * aMPC_Lambda[3,3]) + (aMat_B[4,3] * aMPC_Lambda[3,4]) + (aMat_B[5,3] * aMPC_Lambda[3,5]) + (aMat_B[6,3] * aMPC_Lambda[3,6]) + (aMat_B[7,3] * aMPC_Lambda[3,7]) + (aMat_B[8,3] * aMPC_Lambda[3,8]);
aMPC_Grad[3,4] := (aMPC_R[4] * aMPC_U_Plan[3,4]) + (aMPC_S[4] * (aMPC_U_Plan[3,4] - aMPC_U_Plan[2,4])) + (aMat_B[1,4] * aMPC_Lambda[3,1]) + (aMat_B[2,4] * aMPC_Lambda[3,2]) + (aMat_B[3,4] * aMPC_Lambda[3,3]) + (aMat_B[4,4] * aMPC_Lambda[3,4]) + (aMat_B[5,4] * aMPC_Lambda[3,5]) + (aMat_B[6,4] * aMPC_Lambda[3,6]) + (aMat_B[7,4] * aMPC_Lambda[3,7]) + (aMat_B[8,4] * aMPC_Lambda[3,8]);
aMPC_Grad[3,5] := (aMPC_R[5] * aMPC_U_Plan[3,5]) + (aMPC_S[5] * (aMPC_U_Plan[3,5] - aMPC_U_Plan[2,5])) + (aMat_B[1,5] * aMPC_Lambda[3,1]) + (aMat_B[2,5] * aMPC_Lambda[3,2]) + (aMat_B[3,5] * aMPC_Lambda[3,3]) + (aMat_B[4,5] * aMPC_Lambda[3,4]) + (aMat_B[5,5] * aMPC_Lambda[3,5]) + (aMat_B[6,5] * aMPC_Lambda[3,6]) + (aMat_B[7,5] * aMPC_Lambda[3,7]) + (aMat_B[8,5] * aMPC_Lambda[3,8]);
aMPC_Grad[3,6] := (aMPC_R[6] * aMPC_U_Plan[3,6]) + (aMPC_S[6] * (aMPC_U_Plan[3,6] - aMPC_U_Plan[2,6])) + (aMat_B[1,6] * aMPC_Lambda[3,1]) + (aMat_B[2,6] * aMPC_Lambda[3,2]) + (aMat_B[3,6] * aMPC_Lambda[3,3]) + (aMat_B[4,6] * aMPC_Lambda[3,4]) + (aMat_B[5,6] * aMPC_Lambda[3,5]) + (aMat_B[6,6] * aMPC_Lambda[3,6]) + (aMat_B[7,6] * aMPC_Lambda[3,7]) + (aMat_B[8,6] * aMPC_Lambda[3,8]);
aMPC_Grad[3,7] := (aMPC_R[7] * aMPC_U_Plan[3,7]) + (aMPC_S[7] * (aMPC_U_Plan[3,7] - aMPC_U_Plan[2,7])) + (aMat_B[1,7] * aMPC_Lambda[3,1]) + (aMat_B[2,7] * aMPC_Lambda[3,2]) + (aMat_B[3,7] * aMPC_Lambda[3,3]) + (aMat_B[4,7] * aMPC_Lambda[3,4]) + (aMat_B[5,7] * aMPC_Lambda[3,5]) + (aMat_B[6,7] * aMPC_Lambda[3,6]) + (aMat_B[7,7] * aMPC_Lambda[3,7]) + (aMat_B[8,7] * aMPC_Lambda[3,8]);
aMPC_Grad[3,8] := (aMPC_R[8] * aMPC_U_Plan[3,8]) + (aMPC_S[8] * (aMPC_U_Plan[3,8] - aMPC_U_Plan[2,8])) + (aMat_B[1,8] * aMPC_Lambda[3,1]) + (aMat_B[2,8] * aMPC_Lambda[3,2]) + (aMat_B[3,8] * aMPC_Lambda[3,3]) + (aMat_B[4,8] * aMPC_Lambda[3,4]) + (aMat_B[5,8] * aMPC_Lambda[3,5]) + (aMat_B[6,8] * aMPC_Lambda[3,6]) + (aMat_B[7,8] * aMPC_Lambda[3,7]) + (aMat_B[8,8] * aMPC_Lambda[3,8]);

(* --- Horizon Step k=4: Gradient dJ/dU[4] = R*U + S*(U - U_prev) + B^T*lambda[4] --- *)
aMPC_Grad[4,1] := (aMPC_R[1] * aMPC_U_Plan[4,1]) + (aMPC_S[1] * (aMPC_U_Plan[4,1] - aMPC_U_Plan[3,1])) + (aMat_B[1,1] * aMPC_Lambda[4,1]) + (aMat_B[2,1] * aMPC_Lambda[4,2]) + (aMat_B[3,1] * aMPC_Lambda[4,3]) + (aMat_B[4,1] * aMPC_Lambda[4,4]) + (aMat_B[5,1] * aMPC_Lambda[4,5]) + (aMat_B[6,1] * aMPC_Lambda[4,6]) + (aMat_B[7,1] * aMPC_Lambda[4,7]) + (aMat_B[8,1] * aMPC_Lambda[4,8]);
aMPC_Grad[4,2] := (aMPC_R[2] * aMPC_U_Plan[4,2]) + (aMPC_S[2] * (aMPC_U_Plan[4,2] - aMPC_U_Plan[3,2])) + (aMat_B[1,2] * aMPC_Lambda[4,1]) + (aMat_B[2,2] * aMPC_Lambda[4,2]) + (aMat_B[3,2] * aMPC_Lambda[4,3]) + (aMat_B[4,2] * aMPC_Lambda[4,4]) + (aMat_B[5,2] * aMPC_Lambda[4,5]) + (aMat_B[6,2] * aMPC_Lambda[4,6]) + (aMat_B[7,2] * aMPC_Lambda[4,7]) + (aMat_B[8,2] * aMPC_Lambda[4,8]);
aMPC_Grad[4,3] := (aMPC_R[3] * aMPC_U_Plan[4,3]) + (aMPC_S[3] * (aMPC_U_Plan[4,3] - aMPC_U_Plan[3,3])) + (aMat_B[1,3] * aMPC_Lambda[4,1]) + (aMat_B[2,3] * aMPC_Lambda[4,2]) + (aMat_B[3,3] * aMPC_Lambda[4,3]) + (aMat_B[4,3] * aMPC_Lambda[4,4]) + (aMat_B[5,3] * aMPC_Lambda[4,5]) + (aMat_B[6,3] * aMPC_Lambda[4,6]) + (aMat_B[7,3] * aMPC_Lambda[4,7]) + (aMat_B[8,3] * aMPC_Lambda[4,8]);
aMPC_Grad[4,4] := (aMPC_R[4] * aMPC_U_Plan[4,4]) + (aMPC_S[4] * (aMPC_U_Plan[4,4] - aMPC_U_Plan[3,4])) + (aMat_B[1,4] * aMPC_Lambda[4,1]) + (aMat_B[2,4] * aMPC_Lambda[4,2]) + (aMat_B[3,4] * aMPC_Lambda[4,3]) + (aMat_B[4,4] * aMPC_Lambda[4,4]) + (aMat_B[5,4] * aMPC_Lambda[4,5]) + (aMat_B[6,4] * aMPC_Lambda[4,6]) + (aMat_B[7,4] * aMPC_Lambda[4,7]) + (aMat_B[8,4] * aMPC_Lambda[4,8]);
aMPC_Grad[4,5] := (aMPC_R[5] * aMPC_U_Plan[4,5]) + (aMPC_S[5] * (aMPC_U_Plan[4,5] - aMPC_U_Plan[3,5])) + (aMat_B[1,5] * aMPC_Lambda[4,1]) + (aMat_B[2,5] * aMPC_Lambda[4,2]) + (aMat_B[3,5] * aMPC_Lambda[4,3]) + (aMat_B[4,5] * aMPC_Lambda[4,4]) + (aMat_B[5,5] * aMPC_Lambda[4,5]) + (aMat_B[6,5] * aMPC_Lambda[4,6]) + (aMat_B[7,5] * aMPC_Lambda[4,7]) + (aMat_B[8,5] * aMPC_Lambda[4,8]);
aMPC_Grad[4,6] := (aMPC_R[6] * aMPC_U_Plan[4,6]) + (aMPC_S[6] * (aMPC_U_Plan[4,6] - aMPC_U_Plan[3,6])) + (aMat_B[1,6] * aMPC_Lambda[4,1]) + (aMat_B[2,6] * aMPC_Lambda[4,2]) + (aMat_B[3,6] * aMPC_Lambda[4,3]) + (aMat_B[4,6] * aMPC_Lambda[4,4]) + (aMat_B[5,6] * aMPC_Lambda[4,5]) + (aMat_B[6,6] * aMPC_Lambda[4,6]) + (aMat_B[7,6] * aMPC_Lambda[4,7]) + (aMat_B[8,6] * aMPC_Lambda[4,8]);
aMPC_Grad[4,7] := (aMPC_R[7] * aMPC_U_Plan[4,7]) + (aMPC_S[7] * (aMPC_U_Plan[4,7] - aMPC_U_Plan[3,7])) + (aMat_B[1,7] * aMPC_Lambda[4,1]) + (aMat_B[2,7] * aMPC_Lambda[4,2]) + (aMat_B[3,7] * aMPC_Lambda[4,3]) + (aMat_B[4,7] * aMPC_Lambda[4,4]) + (aMat_B[5,7] * aMPC_Lambda[4,5]) + (aMat_B[6,7] * aMPC_Lambda[4,6]) + (aMat_B[7,7] * aMPC_Lambda[4,7]) + (aMat_B[8,7] * aMPC_Lambda[4,8]);
aMPC_Grad[4,8] := (aMPC_R[8] * aMPC_U_Plan[4,8]) + (aMPC_S[8] * (aMPC_U_Plan[4,8] - aMPC_U_Plan[3,8])) + (aMat_B[1,8] * aMPC_Lambda[4,1]) + (aMat_B[2,8] * aMPC_Lambda[4,2]) + (aMat_B[3,8] * aMPC_Lambda[4,3]) + (aMat_B[4,8] * aMPC_Lambda[4,4]) + (aMat_B[5,8] * aMPC_Lambda[4,5]) + (aMat_B[6,8] * aMPC_Lambda[4,6]) + (aMat_B[7,8] * aMPC_Lambda[4,7]) + (aMat_B[8,8] * aMPC_Lambda[4,8]);

(* --- Horizon Step k=5: Gradient dJ/dU[5] = R*U + S*(U - U_prev) + B^T*lambda[5] --- *)
aMPC_Grad[5,1] := (aMPC_R[1] * aMPC_U_Plan[5,1]) + (aMPC_S[1] * (aMPC_U_Plan[5,1] - aMPC_U_Plan[4,1])) + (aMat_B[1,1] * aMPC_Lambda[5,1]) + (aMat_B[2,1] * aMPC_Lambda[5,2]) + (aMat_B[3,1] * aMPC_Lambda[5,3]) + (aMat_B[4,1] * aMPC_Lambda[5,4]) + (aMat_B[5,1] * aMPC_Lambda[5,5]) + (aMat_B[6,1] * aMPC_Lambda[5,6]) + (aMat_B[7,1] * aMPC_Lambda[5,7]) + (aMat_B[8,1] * aMPC_Lambda[5,8]);
aMPC_Grad[5,2] := (aMPC_R[2] * aMPC_U_Plan[5,2]) + (aMPC_S[2] * (aMPC_U_Plan[5,2] - aMPC_U_Plan[4,2])) + (aMat_B[1,2] * aMPC_Lambda[5,1]) + (aMat_B[2,2] * aMPC_Lambda[5,2]) + (aMat_B[3,2] * aMPC_Lambda[5,3]) + (aMat_B[4,2] * aMPC_Lambda[5,4]) + (aMat_B[5,2] * aMPC_Lambda[5,5]) + (aMat_B[6,2] * aMPC_Lambda[5,6]) + (aMat_B[7,2] * aMPC_Lambda[5,7]) + (aMat_B[8,2] * aMPC_Lambda[5,8]);
aMPC_Grad[5,3] := (aMPC_R[3] * aMPC_U_Plan[5,3]) + (aMPC_S[3] * (aMPC_U_Plan[5,3] - aMPC_U_Plan[4,3])) + (aMat_B[1,3] * aMPC_Lambda[5,1]) + (aMat_B[2,3] * aMPC_Lambda[5,2]) + (aMat_B[3,3] * aMPC_Lambda[5,3]) + (aMat_B[4,3] * aMPC_Lambda[5,4]) + (aMat_B[5,3] * aMPC_Lambda[5,5]) + (aMat_B[6,3] * aMPC_Lambda[5,6]) + (aMat_B[7,3] * aMPC_Lambda[5,7]) + (aMat_B[8,3] * aMPC_Lambda[5,8]);
aMPC_Grad[5,4] := (aMPC_R[4] * aMPC_U_Plan[5,4]) + (aMPC_S[4] * (aMPC_U_Plan[5,4] - aMPC_U_Plan[4,4])) + (aMat_B[1,4] * aMPC_Lambda[5,1]) + (aMat_B[2,4] * aMPC_Lambda[5,2]) + (aMat_B[3,4] * aMPC_Lambda[5,3]) + (aMat_B[4,4] * aMPC_Lambda[5,4]) + (aMat_B[5,4] * aMPC_Lambda[5,5]) + (aMat_B[6,4] * aMPC_Lambda[5,6]) + (aMat_B[7,4] * aMPC_Lambda[5,7]) + (aMat_B[8,4] * aMPC_Lambda[5,8]);
aMPC_Grad[5,5] := (aMPC_R[5] * aMPC_U_Plan[5,5]) + (aMPC_S[5] * (aMPC_U_Plan[5,5] - aMPC_U_Plan[4,5])) + (aMat_B[1,5] * aMPC_Lambda[5,1]) + (aMat_B[2,5] * aMPC_Lambda[5,2]) + (aMat_B[3,5] * aMPC_Lambda[5,3]) + (aMat_B[4,5] * aMPC_Lambda[5,4]) + (aMat_B[5,5] * aMPC_Lambda[5,5]) + (aMat_B[6,5] * aMPC_Lambda[5,6]) + (aMat_B[7,5] * aMPC_Lambda[5,7]) + (aMat_B[8,5] * aMPC_Lambda[5,8]);
aMPC_Grad[5,6] := (aMPC_R[6] * aMPC_U_Plan[5,6]) + (aMPC_S[6] * (aMPC_U_Plan[5,6] - aMPC_U_Plan[4,6])) + (aMat_B[1,6] * aMPC_Lambda[5,1]) + (aMat_B[2,6] * aMPC_Lambda[5,2]) + (aMat_B[3,6] * aMPC_Lambda[5,3]) + (aMat_B[4,6] * aMPC_Lambda[5,4]) + (aMat_B[5,6] * aMPC_Lambda[5,5]) + (aMat_B[6,6] * aMPC_Lambda[5,6]) + (aMat_B[7,6] * aMPC_Lambda[5,7]) + (aMat_B[8,6] * aMPC_Lambda[5,8]);
aMPC_Grad[5,7] := (aMPC_R[7] * aMPC_U_Plan[5,7]) + (aMPC_S[7] * (aMPC_U_Plan[5,7] - aMPC_U_Plan[4,7])) + (aMat_B[1,7] * aMPC_Lambda[5,1]) + (aMat_B[2,7] * aMPC_Lambda[5,2]) + (aMat_B[3,7] * aMPC_Lambda[5,3]) + (aMat_B[4,7] * aMPC_Lambda[5,4]) + (aMat_B[5,7] * aMPC_Lambda[5,5]) + (aMat_B[6,7] * aMPC_Lambda[5,6]) + (aMat_B[7,7] * aMPC_Lambda[5,7]) + (aMat_B[8,7] * aMPC_Lambda[5,8]);
aMPC_Grad[5,8] := (aMPC_R[8] * aMPC_U_Plan[5,8]) + (aMPC_S[8] * (aMPC_U_Plan[5,8] - aMPC_U_Plan[4,8])) + (aMat_B[1,8] * aMPC_Lambda[5,1]) + (aMat_B[2,8] * aMPC_Lambda[5,2]) + (aMat_B[3,8] * aMPC_Lambda[5,3]) + (aMat_B[4,8] * aMPC_Lambda[5,4]) + (aMat_B[5,8] * aMPC_Lambda[5,5]) + (aMat_B[6,8] * aMPC_Lambda[5,6]) + (aMat_B[7,8] * aMPC_Lambda[5,7]) + (aMat_B[8,8] * aMPC_Lambda[5,8]);

(* --- Horizon Step k=6: Gradient dJ/dU[6] = R*U + S*(U - U_prev) + B^T*lambda[6] --- *)
aMPC_Grad[6,1] := (aMPC_R[1] * aMPC_U_Plan[6,1]) + (aMPC_S[1] * (aMPC_U_Plan[6,1] - aMPC_U_Plan[5,1])) + (aMat_B[1,1] * aMPC_Lambda[6,1]) + (aMat_B[2,1] * aMPC_Lambda[6,2]) + (aMat_B[3,1] * aMPC_Lambda[6,3]) + (aMat_B[4,1] * aMPC_Lambda[6,4]) + (aMat_B[5,1] * aMPC_Lambda[6,5]) + (aMat_B[6,1] * aMPC_Lambda[6,6]) + (aMat_B[7,1] * aMPC_Lambda[6,7]) + (aMat_B[8,1] * aMPC_Lambda[6,8]);
aMPC_Grad[6,2] := (aMPC_R[2] * aMPC_U_Plan[6,2]) + (aMPC_S[2] * (aMPC_U_Plan[6,2] - aMPC_U_Plan[5,2])) + (aMat_B[1,2] * aMPC_Lambda[6,1]) + (aMat_B[2,2] * aMPC_Lambda[6,2]) + (aMat_B[3,2] * aMPC_Lambda[6,3]) + (aMat_B[4,2] * aMPC_Lambda[6,4]) + (aMat_B[5,2] * aMPC_Lambda[6,5]) + (aMat_B[6,2] * aMPC_Lambda[6,6]) + (aMat_B[7,2] * aMPC_Lambda[6,7]) + (aMat_B[8,2] * aMPC_Lambda[6,8]);
aMPC_Grad[6,3] := (aMPC_R[3] * aMPC_U_Plan[6,3]) + (aMPC_S[3] * (aMPC_U_Plan[6,3] - aMPC_U_Plan[5,3])) + (aMat_B[1,3] * aMPC_Lambda[6,1]) + (aMat_B[2,3] * aMPC_Lambda[6,2]) + (aMat_B[3,3] * aMPC_Lambda[6,3]) + (aMat_B[4,3] * aMPC_Lambda[6,4]) + (aMat_B[5,3] * aMPC_Lambda[6,5]) + (aMat_B[6,3] * aMPC_Lambda[6,6]) + (aMat_B[7,3] * aMPC_Lambda[6,7]) + (aMat_B[8,3] * aMPC_Lambda[6,8]);
aMPC_Grad[6,4] := (aMPC_R[4] * aMPC_U_Plan[6,4]) + (aMPC_S[4] * (aMPC_U_Plan[6,4] - aMPC_U_Plan[5,4])) + (aMat_B[1,4] * aMPC_Lambda[6,1]) + (aMat_B[2,4] * aMPC_Lambda[6,2]) + (aMat_B[3,4] * aMPC_Lambda[6,3]) + (aMat_B[4,4] * aMPC_Lambda[6,4]) + (aMat_B[5,4] * aMPC_Lambda[6,5]) + (aMat_B[6,4] * aMPC_Lambda[6,6]) + (aMat_B[7,4] * aMPC_Lambda[6,7]) + (aMat_B[8,4] * aMPC_Lambda[6,8]);
aMPC_Grad[6,5] := (aMPC_R[5] * aMPC_U_Plan[6,5]) + (aMPC_S[5] * (aMPC_U_Plan[6,5] - aMPC_U_Plan[5,5])) + (aMat_B[1,5] * aMPC_Lambda[6,1]) + (aMat_B[2,5] * aMPC_Lambda[6,2]) + (aMat_B[3,5] * aMPC_Lambda[6,3]) + (aMat_B[4,5] * aMPC_Lambda[6,4]) + (aMat_B[5,5] * aMPC_Lambda[6,5]) + (aMat_B[6,5] * aMPC_Lambda[6,6]) + (aMat_B[7,5] * aMPC_Lambda[6,7]) + (aMat_B[8,5] * aMPC_Lambda[6,8]);
aMPC_Grad[6,6] := (aMPC_R[6] * aMPC_U_Plan[6,6]) + (aMPC_S[6] * (aMPC_U_Plan[6,6] - aMPC_U_Plan[5,6])) + (aMat_B[1,6] * aMPC_Lambda[6,1]) + (aMat_B[2,6] * aMPC_Lambda[6,2]) + (aMat_B[3,6] * aMPC_Lambda[6,3]) + (aMat_B[4,6] * aMPC_Lambda[6,4]) + (aMat_B[5,6] * aMPC_Lambda[6,5]) + (aMat_B[6,6] * aMPC_Lambda[6,6]) + (aMat_B[7,6] * aMPC_Lambda[6,7]) + (aMat_B[8,6] * aMPC_Lambda[6,8]);
aMPC_Grad[6,7] := (aMPC_R[7] * aMPC_U_Plan[6,7]) + (aMPC_S[7] * (aMPC_U_Plan[6,7] - aMPC_U_Plan[5,7])) + (aMat_B[1,7] * aMPC_Lambda[6,1]) + (aMat_B[2,7] * aMPC_Lambda[6,2]) + (aMat_B[3,7] * aMPC_Lambda[6,3]) + (aMat_B[4,7] * aMPC_Lambda[6,4]) + (aMat_B[5,7] * aMPC_Lambda[6,5]) + (aMat_B[6,7] * aMPC_Lambda[6,6]) + (aMat_B[7,7] * aMPC_Lambda[6,7]) + (aMat_B[8,7] * aMPC_Lambda[6,8]);
aMPC_Grad[6,8] := (aMPC_R[8] * aMPC_U_Plan[6,8]) + (aMPC_S[8] * (aMPC_U_Plan[6,8] - aMPC_U_Plan[5,8])) + (aMat_B[1,8] * aMPC_Lambda[6,1]) + (aMat_B[2,8] * aMPC_Lambda[6,2]) + (aMat_B[3,8] * aMPC_Lambda[6,3]) + (aMat_B[4,8] * aMPC_Lambda[6,4]) + (aMat_B[5,8] * aMPC_Lambda[6,5]) + (aMat_B[6,8] * aMPC_Lambda[6,6]) + (aMat_B[7,8] * aMPC_Lambda[6,7]) + (aMat_B[8,8] * aMPC_Lambda[6,8]);

(* --- Horizon Step k=7: Gradient dJ/dU[7] = R*U + S*(U - U_prev) + B^T*lambda[7] --- *)
aMPC_Grad[7,1] := (aMPC_R[1] * aMPC_U_Plan[7,1]) + (aMPC_S[1] * (aMPC_U_Plan[7,1] - aMPC_U_Plan[6,1])) + (aMat_B[1,1] * aMPC_Lambda[7,1]) + (aMat_B[2,1] * aMPC_Lambda[7,2]) + (aMat_B[3,1] * aMPC_Lambda[7,3]) + (aMat_B[4,1] * aMPC_Lambda[7,4]) + (aMat_B[5,1] * aMPC_Lambda[7,5]) + (aMat_B[6,1] * aMPC_Lambda[7,6]) + (aMat_B[7,1] * aMPC_Lambda[7,7]) + (aMat_B[8,1] * aMPC_Lambda[7,8]);
aMPC_Grad[7,2] := (aMPC_R[2] * aMPC_U_Plan[7,2]) + (aMPC_S[2] * (aMPC_U_Plan[7,2] - aMPC_U_Plan[6,2])) + (aMat_B[1,2] * aMPC_Lambda[7,1]) + (aMat_B[2,2] * aMPC_Lambda[7,2]) + (aMat_B[3,2] * aMPC_Lambda[7,3]) + (aMat_B[4,2] * aMPC_Lambda[7,4]) + (aMat_B[5,2] * aMPC_Lambda[7,5]) + (aMat_B[6,2] * aMPC_Lambda[7,6]) + (aMat_B[7,2] * aMPC_Lambda[7,7]) + (aMat_B[8,2] * aMPC_Lambda[7,8]);
aMPC_Grad[7,3] := (aMPC_R[3] * aMPC_U_Plan[7,3]) + (aMPC_S[3] * (aMPC_U_Plan[7,3] - aMPC_U_Plan[6,3])) + (aMat_B[1,3] * aMPC_Lambda[7,1]) + (aMat_B[2,3] * aMPC_Lambda[7,2]) + (aMat_B[3,3] * aMPC_Lambda[7,3]) + (aMat_B[4,3] * aMPC_Lambda[7,4]) + (aMat_B[5,3] * aMPC_Lambda[7,5]) + (aMat_B[6,3] * aMPC_Lambda[7,6]) + (aMat_B[7,3] * aMPC_Lambda[7,7]) + (aMat_B[8,3] * aMPC_Lambda[7,8]);
aMPC_Grad[7,4] := (aMPC_R[4] * aMPC_U_Plan[7,4]) + (aMPC_S[4] * (aMPC_U_Plan[7,4] - aMPC_U_Plan[6,4])) + (aMat_B[1,4] * aMPC_Lambda[7,1]) + (aMat_B[2,4] * aMPC_Lambda[7,2]) + (aMat_B[3,4] * aMPC_Lambda[7,3]) + (aMat_B[4,4] * aMPC_Lambda[7,4]) + (aMat_B[5,4] * aMPC_Lambda[7,5]) + (aMat_B[6,4] * aMPC_Lambda[7,6]) + (aMat_B[7,4] * aMPC_Lambda[7,7]) + (aMat_B[8,4] * aMPC_Lambda[7,8]);
aMPC_Grad[7,5] := (aMPC_R[5] * aMPC_U_Plan[7,5]) + (aMPC_S[5] * (aMPC_U_Plan[7,5] - aMPC_U_Plan[6,5])) + (aMat_B[1,5] * aMPC_Lambda[7,1]) + (aMat_B[2,5] * aMPC_Lambda[7,2]) + (aMat_B[3,5] * aMPC_Lambda[7,3]) + (aMat_B[4,5] * aMPC_Lambda[7,4]) + (aMat_B[5,5] * aMPC_Lambda[7,5]) + (aMat_B[6,5] * aMPC_Lambda[7,6]) + (aMat_B[7,5] * aMPC_Lambda[7,7]) + (aMat_B[8,5] * aMPC_Lambda[7,8]);
aMPC_Grad[7,6] := (aMPC_R[6] * aMPC_U_Plan[7,6]) + (aMPC_S[6] * (aMPC_U_Plan[7,6] - aMPC_U_Plan[6,6])) + (aMat_B[1,6] * aMPC_Lambda[7,1]) + (aMat_B[2,6] * aMPC_Lambda[7,2]) + (aMat_B[3,6] * aMPC_Lambda[7,3]) + (aMat_B[4,6] * aMPC_Lambda[7,4]) + (aMat_B[5,6] * aMPC_Lambda[7,5]) + (aMat_B[6,6] * aMPC_Lambda[7,6]) + (aMat_B[7,6] * aMPC_Lambda[7,7]) + (aMat_B[8,6] * aMPC_Lambda[7,8]);
aMPC_Grad[7,7] := (aMPC_R[7] * aMPC_U_Plan[7,7]) + (aMPC_S[7] * (aMPC_U_Plan[7,7] - aMPC_U_Plan[6,7])) + (aMat_B[1,7] * aMPC_Lambda[7,1]) + (aMat_B[2,7] * aMPC_Lambda[7,2]) + (aMat_B[3,7] * aMPC_Lambda[7,3]) + (aMat_B[4,7] * aMPC_Lambda[7,4]) + (aMat_B[5,7] * aMPC_Lambda[7,5]) + (aMat_B[6,7] * aMPC_Lambda[7,6]) + (aMat_B[7,7] * aMPC_Lambda[7,7]) + (aMat_B[8,7] * aMPC_Lambda[7,8]);
aMPC_Grad[7,8] := (aMPC_R[8] * aMPC_U_Plan[7,8]) + (aMPC_S[8] * (aMPC_U_Plan[7,8] - aMPC_U_Plan[6,8])) + (aMat_B[1,8] * aMPC_Lambda[7,1]) + (aMat_B[2,8] * aMPC_Lambda[7,2]) + (aMat_B[3,8] * aMPC_Lambda[7,3]) + (aMat_B[4,8] * aMPC_Lambda[7,4]) + (aMat_B[5,8] * aMPC_Lambda[7,5]) + (aMat_B[6,8] * aMPC_Lambda[7,6]) + (aMat_B[7,8] * aMPC_Lambda[7,7]) + (aMat_B[8,8] * aMPC_Lambda[7,8]);

(* --- Horizon Step k=8: Gradient dJ/dU[8] = R*U + S*(U - U_prev) + B^T*lambda[8] --- *)
aMPC_Grad[8,1] := (aMPC_R[1] * aMPC_U_Plan[8,1]) + (aMPC_S[1] * (aMPC_U_Plan[8,1] - aMPC_U_Plan[7,1])) + (aMat_B[1,1] * aMPC_Lambda[8,1]) + (aMat_B[2,1] * aMPC_Lambda[8,2]) + (aMat_B[3,1] * aMPC_Lambda[8,3]) + (aMat_B[4,1] * aMPC_Lambda[8,4]) + (aMat_B[5,1] * aMPC_Lambda[8,5]) + (aMat_B[6,1] * aMPC_Lambda[8,6]) + (aMat_B[7,1] * aMPC_Lambda[8,7]) + (aMat_B[8,1] * aMPC_Lambda[8,8]);
aMPC_Grad[8,2] := (aMPC_R[2] * aMPC_U_Plan[8,2]) + (aMPC_S[2] * (aMPC_U_Plan[8,2] - aMPC_U_Plan[7,2])) + (aMat_B[1,2] * aMPC_Lambda[8,1]) + (aMat_B[2,2] * aMPC_Lambda[8,2]) + (aMat_B[3,2] * aMPC_Lambda[8,3]) + (aMat_B[4,2] * aMPC_Lambda[8,4]) + (aMat_B[5,2] * aMPC_Lambda[8,5]) + (aMat_B[6,2] * aMPC_Lambda[8,6]) + (aMat_B[7,2] * aMPC_Lambda[8,7]) + (aMat_B[8,2] * aMPC_Lambda[8,8]);
aMPC_Grad[8,3] := (aMPC_R[3] * aMPC_U_Plan[8,3]) + (aMPC_S[3] * (aMPC_U_Plan[8,3] - aMPC_U_Plan[7,3])) + (aMat_B[1,3] * aMPC_Lambda[8,1]) + (aMat_B[2,3] * aMPC_Lambda[8,2]) + (aMat_B[3,3] * aMPC_Lambda[8,3]) + (aMat_B[4,3] * aMPC_Lambda[8,4]) + (aMat_B[5,3] * aMPC_Lambda[8,5]) + (aMat_B[6,3] * aMPC_Lambda[8,6]) + (aMat_B[7,3] * aMPC_Lambda[8,7]) + (aMat_B[8,3] * aMPC_Lambda[8,8]);
aMPC_Grad[8,4] := (aMPC_R[4] * aMPC_U_Plan[8,4]) + (aMPC_S[4] * (aMPC_U_Plan[8,4] - aMPC_U_Plan[7,4])) + (aMat_B[1,4] * aMPC_Lambda[8,1]) + (aMat_B[2,4] * aMPC_Lambda[8,2]) + (aMat_B[3,4] * aMPC_Lambda[8,3]) + (aMat_B[4,4] * aMPC_Lambda[8,4]) + (aMat_B[5,4] * aMPC_Lambda[8,5]) + (aMat_B[6,4] * aMPC_Lambda[8,6]) + (aMat_B[7,4] * aMPC_Lambda[8,7]) + (aMat_B[8,4] * aMPC_Lambda[8,8]);
aMPC_Grad[8,5] := (aMPC_R[5] * aMPC_U_Plan[8,5]) + (aMPC_S[5] * (aMPC_U_Plan[8,5] - aMPC_U_Plan[7,5])) + (aMat_B[1,5] * aMPC_Lambda[8,1]) + (aMat_B[2,5] * aMPC_Lambda[8,2]) + (aMat_B[3,5] * aMPC_Lambda[8,3]) + (aMat_B[4,5] * aMPC_Lambda[8,4]) + (aMat_B[5,5] * aMPC_Lambda[8,5]) + (aMat_B[6,5] * aMPC_Lambda[8,6]) + (aMat_B[7,5] * aMPC_Lambda[8,7]) + (aMat_B[8,5] * aMPC_Lambda[8,8]);
aMPC_Grad[8,6] := (aMPC_R[6] * aMPC_U_Plan[8,6]) + (aMPC_S[6] * (aMPC_U_Plan[8,6] - aMPC_U_Plan[7,6])) + (aMat_B[1,6] * aMPC_Lambda[8,1]) + (aMat_B[2,6] * aMPC_Lambda[8,2]) + (aMat_B[3,6] * aMPC_Lambda[8,3]) + (aMat_B[4,6] * aMPC_Lambda[8,4]) + (aMat_B[5,6] * aMPC_Lambda[8,5]) + (aMat_B[6,6] * aMPC_Lambda[8,6]) + (aMat_B[7,6] * aMPC_Lambda[8,7]) + (aMat_B[8,6] * aMPC_Lambda[8,8]);
aMPC_Grad[8,7] := (aMPC_R[7] * aMPC_U_Plan[8,7]) + (aMPC_S[7] * (aMPC_U_Plan[8,7] - aMPC_U_Plan[7,7])) + (aMat_B[1,7] * aMPC_Lambda[8,1]) + (aMat_B[2,7] * aMPC_Lambda[8,2]) + (aMat_B[3,7] * aMPC_Lambda[8,3]) + (aMat_B[4,7] * aMPC_Lambda[8,4]) + (aMat_B[5,7] * aMPC_Lambda[8,5]) + (aMat_B[6,7] * aMPC_Lambda[8,6]) + (aMat_B[7,7] * aMPC_Lambda[8,7]) + (aMat_B[8,7] * aMPC_Lambda[8,8]);
aMPC_Grad[8,8] := (aMPC_R[8] * aMPC_U_Plan[8,8]) + (aMPC_S[8] * (aMPC_U_Plan[8,8] - aMPC_U_Plan[7,8])) + (aMat_B[1,8] * aMPC_Lambda[8,1]) + (aMat_B[2,8] * aMPC_Lambda[8,2]) + (aMat_B[3,8] * aMPC_Lambda[8,3]) + (aMat_B[4,8] * aMPC_Lambda[8,4]) + (aMat_B[5,8] * aMPC_Lambda[8,5]) + (aMat_B[6,8] * aMPC_Lambda[8,6]) + (aMat_B[7,8] * aMPC_Lambda[8,7]) + (aMat_B[8,8] * aMPC_Lambda[8,8]);

(* Step 3.7: Projected Gradient Descent (PGD) Updates with Saturation & Slew Clamping *)
rTempVar := aMPC_U_Plan[1,1] - (rMPC_StepSize * aMPC_Grad[1,1]);
aMPC_U_Plan[1,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
aMPC_U_Plan[1,1] := LIMIT(aMPC_U_Prev[1] - aMPC_dU_Max[1], aMPC_U_Plan[1,1], aMPC_U_Prev[1] + aMPC_dU_Max[1]);
rTempVar := aMPC_U_Plan[1,2] - (rMPC_StepSize * aMPC_Grad[1,2]);
aMPC_U_Plan[1,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
aMPC_U_Plan[1,2] := LIMIT(aMPC_U_Prev[2] - aMPC_dU_Max[2], aMPC_U_Plan[1,2], aMPC_U_Prev[2] + aMPC_dU_Max[2]);
rTempVar := aMPC_U_Plan[1,3] - (rMPC_StepSize * aMPC_Grad[1,3]);
aMPC_U_Plan[1,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
aMPC_U_Plan[1,3] := LIMIT(aMPC_U_Prev[3] - aMPC_dU_Max[3], aMPC_U_Plan[1,3], aMPC_U_Prev[3] + aMPC_dU_Max[3]);
rTempVar := aMPC_U_Plan[1,4] - (rMPC_StepSize * aMPC_Grad[1,4]);
aMPC_U_Plan[1,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
aMPC_U_Plan[1,4] := LIMIT(aMPC_U_Prev[4] - aMPC_dU_Max[4], aMPC_U_Plan[1,4], aMPC_U_Prev[4] + aMPC_dU_Max[4]);
rTempVar := aMPC_U_Plan[1,5] - (rMPC_StepSize * aMPC_Grad[1,5]);
aMPC_U_Plan[1,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
aMPC_U_Plan[1,5] := LIMIT(aMPC_U_Prev[5] - aMPC_dU_Max[5], aMPC_U_Plan[1,5], aMPC_U_Prev[5] + aMPC_dU_Max[5]);
rTempVar := aMPC_U_Plan[1,6] - (rMPC_StepSize * aMPC_Grad[1,6]);
aMPC_U_Plan[1,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
aMPC_U_Plan[1,6] := LIMIT(aMPC_U_Prev[6] - aMPC_dU_Max[6], aMPC_U_Plan[1,6], aMPC_U_Prev[6] + aMPC_dU_Max[6]);
rTempVar := aMPC_U_Plan[1,7] - (rMPC_StepSize * aMPC_Grad[1,7]);
aMPC_U_Plan[1,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
aMPC_U_Plan[1,7] := LIMIT(aMPC_U_Prev[7] - aMPC_dU_Max[7], aMPC_U_Plan[1,7], aMPC_U_Prev[7] + aMPC_dU_Max[7]);
rTempVar := aMPC_U_Plan[1,8] - (rMPC_StepSize * aMPC_Grad[1,8]);
aMPC_U_Plan[1,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);
aMPC_U_Plan[1,8] := LIMIT(aMPC_U_Prev[8] - aMPC_dU_Max[8], aMPC_U_Plan[1,8], aMPC_U_Prev[8] + aMPC_dU_Max[8]);

rTempVar := aMPC_U_Plan[2,1] - (rMPC_StepSize * aMPC_Grad[2,1]);
aMPC_U_Plan[2,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[2,2] - (rMPC_StepSize * aMPC_Grad[2,2]);
aMPC_U_Plan[2,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[2,3] - (rMPC_StepSize * aMPC_Grad[2,3]);
aMPC_U_Plan[2,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[2,4] - (rMPC_StepSize * aMPC_Grad[2,4]);
aMPC_U_Plan[2,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[2,5] - (rMPC_StepSize * aMPC_Grad[2,5]);
aMPC_U_Plan[2,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[2,6] - (rMPC_StepSize * aMPC_Grad[2,6]);
aMPC_U_Plan[2,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[2,7] - (rMPC_StepSize * aMPC_Grad[2,7]);
aMPC_U_Plan[2,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[2,8] - (rMPC_StepSize * aMPC_Grad[2,8]);
aMPC_U_Plan[2,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

rTempVar := aMPC_U_Plan[3,1] - (rMPC_StepSize * aMPC_Grad[3,1]);
aMPC_U_Plan[3,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[3,2] - (rMPC_StepSize * aMPC_Grad[3,2]);
aMPC_U_Plan[3,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[3,3] - (rMPC_StepSize * aMPC_Grad[3,3]);
aMPC_U_Plan[3,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[3,4] - (rMPC_StepSize * aMPC_Grad[3,4]);
aMPC_U_Plan[3,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[3,5] - (rMPC_StepSize * aMPC_Grad[3,5]);
aMPC_U_Plan[3,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[3,6] - (rMPC_StepSize * aMPC_Grad[3,6]);
aMPC_U_Plan[3,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[3,7] - (rMPC_StepSize * aMPC_Grad[3,7]);
aMPC_U_Plan[3,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[3,8] - (rMPC_StepSize * aMPC_Grad[3,8]);
aMPC_U_Plan[3,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

rTempVar := aMPC_U_Plan[4,1] - (rMPC_StepSize * aMPC_Grad[4,1]);
aMPC_U_Plan[4,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[4,2] - (rMPC_StepSize * aMPC_Grad[4,2]);
aMPC_U_Plan[4,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[4,3] - (rMPC_StepSize * aMPC_Grad[4,3]);
aMPC_U_Plan[4,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[4,4] - (rMPC_StepSize * aMPC_Grad[4,4]);
aMPC_U_Plan[4,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[4,5] - (rMPC_StepSize * aMPC_Grad[4,5]);
aMPC_U_Plan[4,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[4,6] - (rMPC_StepSize * aMPC_Grad[4,6]);
aMPC_U_Plan[4,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[4,7] - (rMPC_StepSize * aMPC_Grad[4,7]);
aMPC_U_Plan[4,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[4,8] - (rMPC_StepSize * aMPC_Grad[4,8]);
aMPC_U_Plan[4,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

rTempVar := aMPC_U_Plan[5,1] - (rMPC_StepSize * aMPC_Grad[5,1]);
aMPC_U_Plan[5,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[5,2] - (rMPC_StepSize * aMPC_Grad[5,2]);
aMPC_U_Plan[5,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[5,3] - (rMPC_StepSize * aMPC_Grad[5,3]);
aMPC_U_Plan[5,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[5,4] - (rMPC_StepSize * aMPC_Grad[5,4]);
aMPC_U_Plan[5,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[5,5] - (rMPC_StepSize * aMPC_Grad[5,5]);
aMPC_U_Plan[5,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[5,6] - (rMPC_StepSize * aMPC_Grad[5,6]);
aMPC_U_Plan[5,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[5,7] - (rMPC_StepSize * aMPC_Grad[5,7]);
aMPC_U_Plan[5,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[5,8] - (rMPC_StepSize * aMPC_Grad[5,8]);
aMPC_U_Plan[5,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

rTempVar := aMPC_U_Plan[6,1] - (rMPC_StepSize * aMPC_Grad[6,1]);
aMPC_U_Plan[6,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[6,2] - (rMPC_StepSize * aMPC_Grad[6,2]);
aMPC_U_Plan[6,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[6,3] - (rMPC_StepSize * aMPC_Grad[6,3]);
aMPC_U_Plan[6,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[6,4] - (rMPC_StepSize * aMPC_Grad[6,4]);
aMPC_U_Plan[6,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[6,5] - (rMPC_StepSize * aMPC_Grad[6,5]);
aMPC_U_Plan[6,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[6,6] - (rMPC_StepSize * aMPC_Grad[6,6]);
aMPC_U_Plan[6,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[6,7] - (rMPC_StepSize * aMPC_Grad[6,7]);
aMPC_U_Plan[6,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[6,8] - (rMPC_StepSize * aMPC_Grad[6,8]);
aMPC_U_Plan[6,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

rTempVar := aMPC_U_Plan[7,1] - (rMPC_StepSize * aMPC_Grad[7,1]);
aMPC_U_Plan[7,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[7,2] - (rMPC_StepSize * aMPC_Grad[7,2]);
aMPC_U_Plan[7,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[7,3] - (rMPC_StepSize * aMPC_Grad[7,3]);
aMPC_U_Plan[7,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[7,4] - (rMPC_StepSize * aMPC_Grad[7,4]);
aMPC_U_Plan[7,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[7,5] - (rMPC_StepSize * aMPC_Grad[7,5]);
aMPC_U_Plan[7,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[7,6] - (rMPC_StepSize * aMPC_Grad[7,6]);
aMPC_U_Plan[7,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[7,7] - (rMPC_StepSize * aMPC_Grad[7,7]);
aMPC_U_Plan[7,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[7,8] - (rMPC_StepSize * aMPC_Grad[7,8]);
aMPC_U_Plan[7,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

rTempVar := aMPC_U_Plan[8,1] - (rMPC_StepSize * aMPC_Grad[8,1]);
aMPC_U_Plan[8,1] := LIMIT(aMPC_U_Min[1], rTempVar, aMPC_U_Max[1]);
rTempVar := aMPC_U_Plan[8,2] - (rMPC_StepSize * aMPC_Grad[8,2]);
aMPC_U_Plan[8,2] := LIMIT(aMPC_U_Min[2], rTempVar, aMPC_U_Max[2]);
rTempVar := aMPC_U_Plan[8,3] - (rMPC_StepSize * aMPC_Grad[8,3]);
aMPC_U_Plan[8,3] := LIMIT(aMPC_U_Min[3], rTempVar, aMPC_U_Max[3]);
rTempVar := aMPC_U_Plan[8,4] - (rMPC_StepSize * aMPC_Grad[8,4]);
aMPC_U_Plan[8,4] := LIMIT(aMPC_U_Min[4], rTempVar, aMPC_U_Max[4]);
rTempVar := aMPC_U_Plan[8,5] - (rMPC_StepSize * aMPC_Grad[8,5]);
aMPC_U_Plan[8,5] := LIMIT(aMPC_U_Min[5], rTempVar, aMPC_U_Max[5]);
rTempVar := aMPC_U_Plan[8,6] - (rMPC_StepSize * aMPC_Grad[8,6]);
aMPC_U_Plan[8,6] := LIMIT(aMPC_U_Min[6], rTempVar, aMPC_U_Max[6]);
rTempVar := aMPC_U_Plan[8,7] - (rMPC_StepSize * aMPC_Grad[8,7]);
aMPC_U_Plan[8,7] := LIMIT(aMPC_U_Min[7], rTempVar, aMPC_U_Max[7]);
rTempVar := aMPC_U_Plan[8,8] - (rMPC_StepSize * aMPC_Grad[8,8]);
aMPC_U_Plan[8,8] := LIMIT(aMPC_U_Min[8], rTempVar, aMPC_U_Max[8]);

(* Step 3.8: Apply Optimal Control Step k=1 to Physical System Commands *)
rInj_ServoVelocityCmd_mps   := aMPC_U_Plan[1,1];
rInj_HoldPressureCmd_bar    := aMPC_U_Plan[1,2];
rScrew_RecoverySpeedCmd_rpm := aMPC_U_Plan[1,3];
rScrew_BackPressureCmd_bar  := aMPC_U_Plan[1,4];
(* Manifold heater duty trim u5 [%] *)
(* Post-mold Cool-Jet blow pressure u6 [bar] *)
(* Mold core chilled water balancing valve u7 [%] *)
(* Toggle clamp servo locking torque bias u8 [kN] *)

(* Store Applied Controls as Previous History *)
aMPC_U_Prev[1] := aMPC_U_Plan[1,1];
aMPC_U_Prev[2] := aMPC_U_Plan[1,2];
aMPC_U_Prev[3] := aMPC_U_Plan[1,3];
aMPC_U_Prev[4] := aMPC_U_Plan[1,4];
aMPC_U_Prev[5] := aMPC_U_Plan[1,5];
aMPC_U_Prev[6] := aMPC_U_Plan[1,6];
aMPC_U_Prev[7] := aMPC_U_Plan[1,7];
aMPC_U_Prev[8] := aMPC_U_Plan[1,8];

(* =================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (TR88.00.02)                 *)
(*          128-CAVITY HIGH-SPEED PET CYCLE: CLAMP, INJECT, PACK, RECOVERY, ROBOT COOLING & DEMOLD    *)
(* =================================================================================================== *)

(* Safety Override: Immediate Abort on Priority 4 Critical Alarm or E-Stop *)
IF bAlarm_CriticalEStop OR (NOT bSafety_Interlock_Ok) THEN
    iPackML_State_Current := 7; (* Force State Transition to ABORTING *)
END_IF;

CASE iPackML_State_Current OF
    1: (* State 1: STOPPED - Machine Halted in Safe Low-Energy Standby *)
        bPackML_InExecute := FALSE;
        rClamp_ServoVelocityCmd_mps := 0.0;
        rInj_ServoVelocityCmd_mps := 0.0;
        rInj_HoldPressureCmd_bar := 0.0;
        rScrew_RecoverySpeedCmd_rpm := 0.0;
        rRobot_Y_VelocityCmd_mps := 0.0;
        rRobot_X_VelocityCmd_mps := 0.0;
        rRobot_Z_VelocityCmd_mps := 0.0;
        bRobot_Vacuum_Valve_On := FALSE;
        bCoolJet_Blow_Valve_On := FALSE;
        IF (iPackML_Command = 3) AND bSafety_Interlock_Ok THEN (* Reset Command *)
            iPackML_State_Current := 14; (* Transition to RESETTING *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    2: (* State 2: STARTING - Power Stage & Servo Drives Pre-Charge *)
        bPackML_InExecute := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        (* Verify manifold heaters and cooling water pressure prior to startup *)
        IF (rSubPhaseTimer_s >= 1.500) AND (rWaterPress_Voted_bar >= 4.0) THEN
            iPackML_State_Current := 5; (* Transition to EXECUTE *)
            iInjectionSubState := 1;    (* Begin Mold Close Sub-Phase *)
            rSubPhaseTimer_s := 0.0;
            rCycleTimer_s := 0.0;
        ELSIF iPackML_Command = 2 THEN (* Stop Command *)
            iPackML_State_Current := 6; (* Transition to STOPPING *)
        END_IF;
    3: (* State 3: IDLE - Ready for Automatic Production Sequence *)
        bPackML_InExecute := FALSE;
        IF (iPackML_Command = 1) AND bSafety_Interlock_Ok THEN (* Start Command *)
            iPackML_State_Current := 2; (* Transition to STARTING *)
            rSubPhaseTimer_s := 0.0;
        ELSIF iPackML_Command = 2 THEN (* Stop Command *)
            iPackML_State_Current := 6; (* Transition to STOPPING *)
        END_IF;
    4: (* State 4: SUSPENDED - Temporary Upstream/Downstream Bottleneck *)
        bPackML_InExecute := FALSE;
        rInj_ServoVelocityCmd_mps := 0.0;
        IF iPackML_Command = 5 THEN (* Unsuspend Command *)
            iPackML_State_Current := 13; (* Transition to UNSUSPENDING *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    5: (* State 5: EXECUTE - Continuous 128-Cavity High-Speed Production *)
        bPackML_InExecute := TRUE;
        rCycleTimer_s := rCycleTimer_s + dt_s;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;

        CASE iInjectionSubState OF
            1: (* Sub-Phase 1: Mold Close & 5,000 kN Toggle Lockup Build *)
                IF rClamp_Position_mm > 150.0 THEN
                    (* High-speed mold closing platen kinematics traverse [m/s] *)
                    rClamp_ServoVelocityCmd_mps := 1.250;
                    bClamp_MoldSafety_Ok := TRUE;
                    rMoldProtectTimer_s := 0.0;
                ELSIF rClamp_Position_mm > 25.0 THEN
                    (* Mold protection low-pressure safety zone *)
                    rClamp_ServoVelocityCmd_mps := 0.180;
                    rMoldProtectTimer_s := rMoldProtectTimer_s + dt_s;
                    IF rClamp_MoldProtectPressure_bar > 18.0 THEN
                        (* Foreign body obstruction detected in 128-cavity parting line *)
                        bClamp_MoldSafety_Ok := FALSE;
                        Alm_Active[16] := TRUE;
                        iPackML_State_Current := 6; (* Stop *)
                    END_IF;
                ELSE
                    (* Toggle mechanical lock-over & 5,000 kN tonnage build *)
                    rClamp_ServoVelocityCmd_mps := 0.045;
                    rClamp_TonnageBuildCmd_pct := 100.0;
                    IF rClamp_Tonnage_kN >= 4850.0 THEN
                        bClamp_Lockup_Complete := TRUE;
                        iInjectionSubState := 2; (* Advance to Injection Fill *)
                        rSubPhaseTimer_s := 0.0;
                        bVP_Transfer_Triggered := FALSE;
                        rMeasured_PeakCavPress_bar := 0.0;
                    END_IF;
                END_IF;
            2: (* Sub-Phase 2: High-Speed 128-Cavity Injection Filling *)
                rClamp_ServoVelocityCmd_mps := 0.0;
                (* Closed-loop injection ram forward velocity profiling [m/s] *)
                IF rScrew_Position_mm > 85.0 THEN
                    rInj_ServoVelocityCmd_mps := 0.420; (* Stage 1 Fill Velocity *)
                ELSIF rScrew_Position_mm > 35.0 THEN
                    rInj_ServoVelocityCmd_mps := 0.280; (* Stage 2 Fill Velocity *)
                ELSE
                    rInj_ServoVelocityCmd_mps := 0.120; (* Pre-Switchover Decel *)
                END_IF;
                (* Track peak cavity melt pressure during filling *)
                IF rCavPress_Voted_bar > rMeasured_PeakCavPress_bar THEN
                    rMeasured_PeakCavPress_bar := rCavPress_Voted_bar;
                END_IF;
                (* Dual V/P Transfer Switchover Trigger: Cavity Pressure OR Screw Position *)
                IF (rCavPress_Voted_bar >= 650.0) OR (rScrew_Position_mm <= (rTarget_Cushion_mm + 4.5)) THEN
                    bVP_Transfer_Triggered := TRUE;
                    rMeasured_VP_Position_mm := rScrew_Position_mm;
                    iInjectionSubState := 3; (* Advance to Pack & Hold *)
                    rSubPhaseTimer_s := 0.0;
                ELSIF rSubPhaseTimer_s >= 2.200 THEN
                    (* Injection filling timeout safety limit *)
                    bVP_Transfer_Triggered := TRUE;
                    rMeasured_VP_Position_mm := rScrew_Position_mm;
                    iInjectionSubState := 3;
                    rSubPhaseTimer_s := 0.0;
                END_IF;
            3: (* Sub-Phase 3: 5-Stage Precision Holding & Packing Profile *)
                rInj_ServoVelocityCmd_mps := 0.0;
                IF rSubPhaseTimer_s < 0.350 THEN
                    rInj_HoldPressureCmd_bar := rTarget_HoldPress_bar * 1.00; (* Stage 1 Peak Pack *)
                ELSIF rSubPhaseTimer_s < 0.850 THEN
                    rInj_HoldPressureCmd_bar := rTarget_HoldPress_bar * 0.90; (* Stage 2 Compaction *)
                ELSIF rSubPhaseTimer_s < 1.450 THEN
                    rInj_HoldPressureCmd_bar := rTarget_HoldPress_bar * 0.80; (* Stage 3 Density *)
                ELSIF rSubPhaseTimer_s < 2.100 THEN
                    rInj_HoldPressureCmd_bar := rTarget_HoldPress_bar * 0.65; (* Stage 4 Gate Freeze *)
                ELSIF rSubPhaseTimer_s < 2.650 THEN
                    rInj_HoldPressureCmd_bar := rTarget_HoldPress_bar * 0.45; (* Stage 5 Final Hold *)
                ELSE
                    (* Record end-of-hold cushion metric *)
                    rMeasured_Cushion_mm := rScrew_Position_mm;
                    rInj_HoldPressureCmd_bar := 0.0;
                    iInjectionSubState := 4; (* Advance to Screw Recovery *)
                    rSubPhaseTimer_s := 0.0;
                END_IF;
            4: (* Sub-Phase 4: Screw Recovery, Backpressure & Decompression *)
                IF rScrew_Position_mm < 240.0 THEN
                    (* Electric screw recovery rotation with dynamic backpressure [bar] *)
                    rScrew_RecoverySpeedCmd_rpm := 135.0;
                    rScrew_BackPressureCmd_bar := 115.0;
                ELSIF rScrew_Position_mm < 245.0 THEN
                    (* Recovery speed ramp-down before final shot dose *)
                    rScrew_RecoverySpeedCmd_rpm := 45.0;
                    rScrew_BackPressureCmd_bar := 80.0;
                ELSE
                    (* Suck-back decompression stroke *)
                    rScrew_RecoverySpeedCmd_rpm := 0.0;
                    rScrew_BackPressureCmd_bar := 15.0;
                    IF rSubPhaseTimer_s >= 2.200 THEN
                        iInjectionSubState := 5; (* Advance to Mold Open *)
                        rSubPhaseTimer_s := 0.0;
                    END_IF;
                END_IF;
            5: (* Sub-Phase 5: Mold Decompression & High-Speed Mold Opening *)
                rClamp_TonnageBuildCmd_pct := 0.0;
                IF rClamp_Position_mm < 80.0 THEN
                    (* High-tonnage slow mold break stroke [m/s] *)
                    rClamp_ServoVelocityCmd_mps := -0.085;
                ELSIF rClamp_Position_mm < 550.0 THEN
                    (* High-speed moving platen mold opening traverse [m/s] *)
                    rClamp_ServoVelocityCmd_mps := -1.350;
                ELSE
                    (* Platen deceleration to full daylight opening stop *)
                    rClamp_ServoVelocityCmd_mps := -0.120;
                    IF bClamp_MoldOpen_Prox OR (rClamp_Position_mm >= 720.0) THEN
                        rClamp_ServoVelocityCmd_mps := 0.0;
                        bSafety_Platen_In_Demold_Window := TRUE;
                        iInjectionSubState := 6; (* Advance to Robot Take-Out *)
                        rSubPhaseTimer_s := 0.0;
                        rTakeoutDwellTimer_s := 0.0;
                    END_IF;
                END_IF;
            6: (* Sub-Phase 6: Take-Out Robot Fast Dive & 4-Stage Post-Mold Cooling *)
                IF bSafety_Platen_In_Demold_Window AND bSafety_Robot_Zone_Clear THEN
                    (* Multi-axis servo robot enters mold daylight area *)
                    IF rRobotY_Voted_mm < 1380.0 THEN
                        rRobot_Y_VelocityCmd_mps := 2.850; (* High-Speed Vertical Dive *)
                    ELSE
                        rRobot_Y_VelocityCmd_mps := 0.250; (* Fine Alignment Stop *)
                        (* Preform core demold forward vacuum transfer stroke [mm] *)
                        bRobot_Vacuum_Valve_On := TRUE;
                        bCoolJet_Blow_Valve_On := TRUE;    (* Cool-Jet Internal Air Coolers *)
                        rTakeoutDwellTimer_s := rTakeoutDwellTimer_s + dt_s;
                        IF (rTakeoutDwellTimer_s >= 0.850) AND (rRobot_Vacuum_Level_bar <= -0.65) THEN
                            iInjectionSubState := 7; (* Advance to Robot Egress *)
                            rSubPhaseTimer_s := 0.0;
                        END_IF;
                    END_IF;
                ELSE
                    rRobot_Y_VelocityCmd_mps := 0.0;
                    bSafety_Robot_Interference_Fault := TRUE;
                    Alm_Active[63] := TRUE;
                END_IF;
            7: (* Sub-Phase 7: Robot Egress, Platen Clear & Preform Chute Ejection *)
                IF rRobotY_Voted_mm > 50.0 THEN
                    (* Retract robot vertical arm clear of moving platen envelope *)
                    rRobot_Y_VelocityCmd_mps := -3.200;
                ELSE
                    rRobot_Y_VelocityCmd_mps := 0.0;
                    (* Advance 4-stage cooling plate indexing carousel *)
                    iTakeoutStageIndex := (iTakeoutStageIndex MOD 4) + 1;
                    (* If carousel completed 4-shot cooling cycle, release vacuum and pulse eject *)
                    IF iTakeoutStageIndex = 4 THEN
                        bRobot_Vacuum_Valve_On := FALSE; (* Vacuum Blow-Off Eject *)
                    END_IF;
                    bCoolJet_Blow_Valve_On := FALSE;
                    (* Shot completed: update cycle metrics and loop *)
                    rMeasured_CycleTime_s := rCycleTimer_s;
                    iShotCounter := iShotCounter + 1;
                    (* Check supervisor command or continue continuous execution *)
                    IF iPackML_Command = 2 THEN (* Stop Request *)
                        iPackML_State_Current := 6; (* STOPPING *)
                    ELSIF iPackML_Command = 4 THEN (* Hold Request *)
                        iPackML_State_Current := 9; (* HOLDING *)
                    ELSE
                        (* Loop immediately to next shot Mold Close *)
                        iInjectionSubState := 1;
                        rSubPhaseTimer_s := 0.0;
                        rCycleTimer_s := 0.0;
                    END_IF;
                END_IF;
        END_CASE;
    6: (* State 6: STOPPING - Orderly Production De-escalation & Mold Open Hold *)
        bPackML_InExecute := FALSE;
        rInj_ServoVelocityCmd_mps := 0.0;
        rScrew_RecoverySpeedCmd_rpm := 0.0;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 1.000 THEN
            iPackML_State_Current := 1; (* Transition to STOPPED *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    7: (* State 7: ABORTING - Fast Controlled Platen & Servo Motor Deceleration *)
        bPackML_InExecute := FALSE;
        rClamp_ServoVelocityCmd_mps := 0.0;
        rInj_ServoVelocityCmd_mps := 0.0;
        rInj_HoldPressureCmd_bar := 0.0;
        rScrew_RecoverySpeedCmd_rpm := 0.0;
        rRobot_Y_VelocityCmd_mps := 0.0;
        bRobot_Vacuum_Valve_On := FALSE;
        bCoolJet_Blow_Valve_On := FALSE;
        bSafety_SafeTorqueOff_Active := TRUE;
        iPackML_State_Current := 8; (* Immediate Transition to ABORTED *)
    8: (* State 8: ABORTED - Safe Torque Off Latched & Safe Interlock Open *)
        bPackML_InExecute := FALSE;
        bSafety_SafeTorqueOff_Active := TRUE;
        IF (iPackML_Command = 7) AND bSafety_Interlock_Ok AND (NOT bAlarm_CriticalEStop) THEN (* Clear Command *)
            iPackML_State_Current := 17; (* Transition to CLEARING *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    9: (* State 9: HOLDING - Smooth Controlled Pause of Production *)
        bPackML_InExecute := FALSE;
        rInj_ServoVelocityCmd_mps := 0.0;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 0.500 THEN
            iPackML_State_Current := 10; (* Transition to HELD *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    10: (* State 10: HELD - Production Paused with Heaters & Water Active *)
        bPackML_InExecute := FALSE;
        IF iPackML_Command = 5 THEN (* Unhold Command *)
            iPackML_State_Current := 11; (* Transition to UNHOLDING *)
            rSubPhaseTimer_s := 0.0;
        ELSIF iPackML_Command = 8 THEN (* Abort Command *)
            iPackML_State_Current := 7; (* Transition to ABORTING *)
        END_IF;
    11: (* State 11: UNHOLDING - Re-synchronizing Injection & Clamping Servos *)
        bPackML_InExecute := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 0.500 THEN
            iPackML_State_Current := 5; (* Resume EXECUTE *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    12: (* State 12: SUSPENDING - Gentle Flow Retardation on Downstream Buffer Full *)
        bPackML_InExecute := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 0.500 THEN
            iPackML_State_Current := 4; (* Transition to SUSPENDED *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    13: (* State 13: UNSUSPENDING - Resuming Normal Automation Cadence *)
        bPackML_InExecute := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 0.500 THEN
            iPackML_State_Current := 5; (* Resume EXECUTE *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    14: (* State 14: RESETTING - Homing Robot Take-Out Axis & Zeroing Platen Position *)
        bPackML_InExecute := FALSE;
        bSafety_SafeTorqueOff_Active := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 1.000 THEN
            iPackML_State_Current := 3; (* Transition to IDLE *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    15: (* State 15: COMPLETING - Finishing Active Batch Recipe Shot *)
        bPackML_InExecute := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 0.500 THEN
            iPackML_State_Current := 16; (* Transition to COMPLETE *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    16: (* State 16: COMPLETE - Batch Production Run Finalized *)
        bPackML_InExecute := FALSE;
        IF iPackML_Command = 3 THEN (* Reset Command *)
            iPackML_State_Current := 14; (* Transition to RESETTING *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    17: (* State 17: CLEARING - Clearing Safety Trips & Fault Latches *)
        bPackML_InExecute := FALSE;
        bSafety_SafeTorqueOff_Active := FALSE;
        rSubPhaseTimer_s := rSubPhaseTimer_s + dt_s;
        IF rSubPhaseTimer_s >= 0.800 THEN
            iPackML_State_Current := 1; (* Transition to STOPPED *)
            rSubPhaseTimer_s := 0.0;
        END_IF;
    ELSE
        iPackML_State_Current := 1; (* Default to STOPPED on unknown state *)
END_CASE;

(* =================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(*          64 DEDICATED PROCESS ALARM BLOCKS: HH TRIPS, HIGH WARNINGS, LOW WARNINGS, LL TRIPS        *)
(* =================================================================================================== *)

(* Reset Request Processing *)
IF bReset_Faults THEN
    FOR i := 1 TO 64 DO
        IF Alm_Acked[i] AND (NOT Alm_Active[i]) THEN
            Alm_Latched[i] := FALSE;
            Alm_Escalated[i] := FALSE;
            Alm_UnackTmr_s[i] := 0.0;
        ELSE
            Alm_Acked[i] := TRUE;
        END_IF;
    END_FOR;
    IF iFirstOut_AlarmID > 0 THEN
        IF NOT Alm_Active[iFirstOut_AlarmID] THEN
            iFirstOut_AlarmID := 0;
        END_IF;
    END_IF;
END_IF;

(* --- Alarm 01: HH Cavity Melt Overpressure Trip [bar] --- *)
IF (rCavPress_Voted_bar >= Alm_TripPoint[1]) THEN
    Alm_OnDelayTmr_s[1] := Alm_OnDelayTmr_s[1] + dt_s;
    Alm_OffDelayTmr_s[1] := 0.0;
    IF (Alm_OnDelayTmr_s[1] >= 0.020) AND (NOT Alm_Shelved[1]) THEN
        Alm_Active[1] := TRUE;
        Alm_Latched[1] := TRUE;
        Alm_Acked[1] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 1;
        END_IF;
    END_IF;
ELSIF (rCavPress_Voted_bar <= (Alm_TripPoint[1] - Alm_Hysteresis[1])) THEN
    Alm_OffDelayTmr_s[1] := Alm_OffDelayTmr_s[1] + dt_s;
    Alm_OnDelayTmr_s[1] := 0.0;
    IF Alm_OffDelayTmr_s[1] >= 0.100 THEN
        Alm_Active[1] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[1] := 0.0;
    Alm_OffDelayTmr_s[1] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 01 *)
IF Alm_Shelved[1] THEN
    Alm_ShelveTmr_s[1] := MAX(0.0, Alm_ShelveTmr_s[1] - dt_s);
    IF Alm_ShelveTmr_s[1] <= 0.0 THEN
        Alm_Shelved[1] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[1] AND (NOT Alm_Acked[1]) THEN
    Alm_UnackTmr_s[1] := Alm_UnackTmr_s[1] + dt_s;
    IF Alm_UnackTmr_s[1] >= 30.0 THEN
        Alm_Escalated[1] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[1] := 0.0;
END_IF;

(* --- Alarm 02: HH Injection Line Hydraulic Overpressure Trip [bar] --- *)
IF (rInjPress_Voted_bar >= Alm_TripPoint[2]) THEN
    Alm_OnDelayTmr_s[2] := Alm_OnDelayTmr_s[2] + dt_s;
    Alm_OffDelayTmr_s[2] := 0.0;
    IF (Alm_OnDelayTmr_s[2] >= 0.020) AND (NOT Alm_Shelved[2]) THEN
        Alm_Active[2] := TRUE;
        Alm_Latched[2] := TRUE;
        Alm_Acked[2] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 2;
        END_IF;
    END_IF;
ELSIF (rInjPress_Voted_bar <= (Alm_TripPoint[2] - Alm_Hysteresis[2])) THEN
    Alm_OffDelayTmr_s[2] := Alm_OffDelayTmr_s[2] + dt_s;
    Alm_OnDelayTmr_s[2] := 0.0;
    IF Alm_OffDelayTmr_s[2] >= 0.100 THEN
        Alm_Active[2] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[2] := 0.0;
    Alm_OffDelayTmr_s[2] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 02 *)
IF Alm_Shelved[2] THEN
    Alm_ShelveTmr_s[2] := MAX(0.0, Alm_ShelveTmr_s[2] - dt_s);
    IF Alm_ShelveTmr_s[2] <= 0.0 THEN
        Alm_Shelved[2] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[2] AND (NOT Alm_Acked[2]) THEN
    Alm_UnackTmr_s[2] := Alm_UnackTmr_s[2] + dt_s;
    IF Alm_UnackTmr_s[2] >= 30.0 THEN
        Alm_Escalated[2] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[2] := 0.0;
END_IF;

(* --- Alarm 03: HH Clamping Tie-Bar Tonnage Overload Trip [kN] --- *)
IF (rClamp_Tonnage_kN >= Alm_TripPoint[3]) THEN
    Alm_OnDelayTmr_s[3] := Alm_OnDelayTmr_s[3] + dt_s;
    Alm_OffDelayTmr_s[3] := 0.0;
    IF (Alm_OnDelayTmr_s[3] >= 0.050) AND (NOT Alm_Shelved[3]) THEN
        Alm_Active[3] := TRUE;
        Alm_Latched[3] := TRUE;
        Alm_Acked[3] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 3;
        END_IF;
    END_IF;
ELSIF (rClamp_Tonnage_kN <= (Alm_TripPoint[3] - Alm_Hysteresis[3])) THEN
    Alm_OffDelayTmr_s[3] := Alm_OffDelayTmr_s[3] + dt_s;
    Alm_OnDelayTmr_s[3] := 0.0;
    IF Alm_OffDelayTmr_s[3] >= 0.200 THEN
        Alm_Active[3] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[3] := 0.0;
    Alm_OffDelayTmr_s[3] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 03 *)
IF Alm_Shelved[3] THEN
    Alm_ShelveTmr_s[3] := MAX(0.0, Alm_ShelveTmr_s[3] - dt_s);
    IF Alm_ShelveTmr_s[3] <= 0.0 THEN
        Alm_Shelved[3] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[3] AND (NOT Alm_Acked[3]) THEN
    Alm_UnackTmr_s[3] := Alm_UnackTmr_s[3] + dt_s;
    IF Alm_UnackTmr_s[3] >= 30.0 THEN
        Alm_Escalated[3] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[3] := 0.0;
END_IF;

(* --- Alarm 04: HH Extruder Barrel Zone 1 Overheat Trip [deg C] --- *)
IF (rMelt_Temp_BarrelZone1_degC >= Alm_TripPoint[4]) THEN
    Alm_OnDelayTmr_s[4] := Alm_OnDelayTmr_s[4] + dt_s;
    Alm_OffDelayTmr_s[4] := 0.0;
    IF (Alm_OnDelayTmr_s[4] >= 0.500) AND (NOT Alm_Shelved[4]) THEN
        Alm_Active[4] := TRUE;
        Alm_Latched[4] := TRUE;
        Alm_Acked[4] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 4;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone1_degC <= (Alm_TripPoint[4] - Alm_Hysteresis[4])) THEN
    Alm_OffDelayTmr_s[4] := Alm_OffDelayTmr_s[4] + dt_s;
    Alm_OnDelayTmr_s[4] := 0.0;
    IF Alm_OffDelayTmr_s[4] >= 1.000 THEN
        Alm_Active[4] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[4] := 0.0;
    Alm_OffDelayTmr_s[4] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 04 *)
IF Alm_Shelved[4] THEN
    Alm_ShelveTmr_s[4] := MAX(0.0, Alm_ShelveTmr_s[4] - dt_s);
    IF Alm_ShelveTmr_s[4] <= 0.0 THEN
        Alm_Shelved[4] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[4] AND (NOT Alm_Acked[4]) THEN
    Alm_UnackTmr_s[4] := Alm_UnackTmr_s[4] + dt_s;
    IF Alm_UnackTmr_s[4] >= 30.0 THEN
        Alm_Escalated[4] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[4] := 0.0;
END_IF;

(* --- Alarm 05: HH Extruder Barrel Zone 2 Overheat Trip [deg C] --- *)
IF (rMelt_Temp_BarrelZone2_degC >= Alm_TripPoint[5]) THEN
    Alm_OnDelayTmr_s[5] := Alm_OnDelayTmr_s[5] + dt_s;
    Alm_OffDelayTmr_s[5] := 0.0;
    IF (Alm_OnDelayTmr_s[5] >= 0.500) AND (NOT Alm_Shelved[5]) THEN
        Alm_Active[5] := TRUE;
        Alm_Latched[5] := TRUE;
        Alm_Acked[5] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 5;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone2_degC <= (Alm_TripPoint[5] - Alm_Hysteresis[5])) THEN
    Alm_OffDelayTmr_s[5] := Alm_OffDelayTmr_s[5] + dt_s;
    Alm_OnDelayTmr_s[5] := 0.0;
    IF Alm_OffDelayTmr_s[5] >= 1.000 THEN
        Alm_Active[5] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[5] := 0.0;
    Alm_OffDelayTmr_s[5] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 05 *)
IF Alm_Shelved[5] THEN
    Alm_ShelveTmr_s[5] := MAX(0.0, Alm_ShelveTmr_s[5] - dt_s);
    IF Alm_ShelveTmr_s[5] <= 0.0 THEN
        Alm_Shelved[5] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[5] AND (NOT Alm_Acked[5]) THEN
    Alm_UnackTmr_s[5] := Alm_UnackTmr_s[5] + dt_s;
    IF Alm_UnackTmr_s[5] >= 30.0 THEN
        Alm_Escalated[5] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[5] := 0.0;
END_IF;

(* --- Alarm 06: HH Extruder Barrel Zone 3 Overheat Trip [deg C] --- *)
IF (rMelt_Temp_BarrelZone3_degC >= Alm_TripPoint[6]) THEN
    Alm_OnDelayTmr_s[6] := Alm_OnDelayTmr_s[6] + dt_s;
    Alm_OffDelayTmr_s[6] := 0.0;
    IF (Alm_OnDelayTmr_s[6] >= 0.500) AND (NOT Alm_Shelved[6]) THEN
        Alm_Active[6] := TRUE;
        Alm_Latched[6] := TRUE;
        Alm_Acked[6] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 6;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone3_degC <= (Alm_TripPoint[6] - Alm_Hysteresis[6])) THEN
    Alm_OffDelayTmr_s[6] := Alm_OffDelayTmr_s[6] + dt_s;
    Alm_OnDelayTmr_s[6] := 0.0;
    IF Alm_OffDelayTmr_s[6] >= 1.000 THEN
        Alm_Active[6] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[6] := 0.0;
    Alm_OffDelayTmr_s[6] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 06 *)
IF Alm_Shelved[6] THEN
    Alm_ShelveTmr_s[6] := MAX(0.0, Alm_ShelveTmr_s[6] - dt_s);
    IF Alm_ShelveTmr_s[6] <= 0.0 THEN
        Alm_Shelved[6] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[6] AND (NOT Alm_Acked[6]) THEN
    Alm_UnackTmr_s[6] := Alm_UnackTmr_s[6] + dt_s;
    IF Alm_UnackTmr_s[6] >= 30.0 THEN
        Alm_Escalated[6] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[6] := 0.0;
END_IF;

(* --- Alarm 07: HH Machine Barrel Discharge Nozzle Tip Overheat [deg C] --- *)
IF (rMelt_Temp_Nozzle_degC >= Alm_TripPoint[7]) THEN
    Alm_OnDelayTmr_s[7] := Alm_OnDelayTmr_s[7] + dt_s;
    Alm_OffDelayTmr_s[7] := 0.0;
    IF (Alm_OnDelayTmr_s[7] >= 0.500) AND (NOT Alm_Shelved[7]) THEN
        Alm_Active[7] := TRUE;
        Alm_Latched[7] := TRUE;
        Alm_Acked[7] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 7;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Nozzle_degC <= (Alm_TripPoint[7] - Alm_Hysteresis[7])) THEN
    Alm_OffDelayTmr_s[7] := Alm_OffDelayTmr_s[7] + dt_s;
    Alm_OnDelayTmr_s[7] := 0.0;
    IF Alm_OffDelayTmr_s[7] >= 1.000 THEN
        Alm_Active[7] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[7] := 0.0;
    Alm_OffDelayTmr_s[7] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 07 *)
IF Alm_Shelved[7] THEN
    Alm_ShelveTmr_s[7] := MAX(0.0, Alm_ShelveTmr_s[7] - dt_s);
    IF Alm_ShelveTmr_s[7] <= 0.0 THEN
        Alm_Shelved[7] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[7] AND (NOT Alm_Acked[7]) THEN
    Alm_UnackTmr_s[7] := Alm_UnackTmr_s[7] + dt_s;
    IF Alm_UnackTmr_s[7] >= 30.0 THEN
        Alm_Escalated[7] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[7] := 0.0;
END_IF;

(* --- Alarm 08: HH 128-Cavity Central Manifold Overheat [deg C] --- *)
IF (rMelt_Temp_Manifold_degC >= Alm_TripPoint[8]) THEN
    Alm_OnDelayTmr_s[8] := Alm_OnDelayTmr_s[8] + dt_s;
    Alm_OffDelayTmr_s[8] := 0.0;
    IF (Alm_OnDelayTmr_s[8] >= 0.500) AND (NOT Alm_Shelved[8]) THEN
        Alm_Active[8] := TRUE;
        Alm_Latched[8] := TRUE;
        Alm_Acked[8] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 8;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Manifold_degC <= (Alm_TripPoint[8] - Alm_Hysteresis[8])) THEN
    Alm_OffDelayTmr_s[8] := Alm_OffDelayTmr_s[8] + dt_s;
    Alm_OnDelayTmr_s[8] := 0.0;
    IF Alm_OffDelayTmr_s[8] >= 1.000 THEN
        Alm_Active[8] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[8] := 0.0;
    Alm_OffDelayTmr_s[8] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 08 *)
IF Alm_Shelved[8] THEN
    Alm_ShelveTmr_s[8] := MAX(0.0, Alm_ShelveTmr_s[8] - dt_s);
    IF Alm_ShelveTmr_s[8] <= 0.0 THEN
        Alm_Shelved[8] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[8] AND (NOT Alm_Acked[8]) THEN
    Alm_UnackTmr_s[8] := Alm_UnackTmr_s[8] + dt_s;
    IF Alm_UnackTmr_s[8] >= 30.0 THEN
        Alm_Escalated[8] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[8] := 0.0;
END_IF;

(* --- Alarm 09: HH Take-Out Robot Vertical Axis Over-Travel [mm] --- *)
IF (rRobotY_Voted_mm >= Alm_TripPoint[9]) THEN
    Alm_OnDelayTmr_s[9] := Alm_OnDelayTmr_s[9] + dt_s;
    Alm_OffDelayTmr_s[9] := 0.0;
    IF (Alm_OnDelayTmr_s[9] >= 0.010) AND (NOT Alm_Shelved[9]) THEN
        Alm_Active[9] := TRUE;
        Alm_Latched[9] := TRUE;
        Alm_Acked[9] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 9;
        END_IF;
    END_IF;
ELSIF (rRobotY_Voted_mm <= (Alm_TripPoint[9] - Alm_Hysteresis[9])) THEN
    Alm_OffDelayTmr_s[9] := Alm_OffDelayTmr_s[9] + dt_s;
    Alm_OnDelayTmr_s[9] := 0.0;
    IF Alm_OffDelayTmr_s[9] >= 0.050 THEN
        Alm_Active[9] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[9] := 0.0;
    Alm_OffDelayTmr_s[9] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 09 *)
IF Alm_Shelved[9] THEN
    Alm_ShelveTmr_s[9] := MAX(0.0, Alm_ShelveTmr_s[9] - dt_s);
    IF Alm_ShelveTmr_s[9] <= 0.0 THEN
        Alm_Shelved[9] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[9] AND (NOT Alm_Acked[9]) THEN
    Alm_UnackTmr_s[9] := Alm_UnackTmr_s[9] + dt_s;
    IF Alm_UnackTmr_s[9] >= 30.0 THEN
        Alm_Escalated[9] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[9] := 0.0;
END_IF;

(* --- Alarm 10: HH Mold Core Water Low Flow Rate Critical [L/min] --- *)
IF (rCoolWater_FlowRate_Lpm <= Alm_TripPoint[10]) THEN
    Alm_OnDelayTmr_s[10] := Alm_OnDelayTmr_s[10] + dt_s;
    Alm_OffDelayTmr_s[10] := 0.0;
    IF (Alm_OnDelayTmr_s[10] >= 0.500) AND (NOT Alm_Shelved[10]) THEN
        Alm_Active[10] := TRUE;
        Alm_Latched[10] := TRUE;
        Alm_Acked[10] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 10;
        END_IF;
    END_IF;
ELSIF (rCoolWater_FlowRate_Lpm >= (Alm_TripPoint[10] + Alm_Hysteresis[10])) THEN
    Alm_OffDelayTmr_s[10] := Alm_OffDelayTmr_s[10] + dt_s;
    Alm_OnDelayTmr_s[10] := 0.0;
    IF Alm_OffDelayTmr_s[10] >= 1.000 THEN
        Alm_Active[10] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[10] := 0.0;
    Alm_OffDelayTmr_s[10] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 10 *)
IF Alm_Shelved[10] THEN
    Alm_ShelveTmr_s[10] := MAX(0.0, Alm_ShelveTmr_s[10] - dt_s);
    IF Alm_ShelveTmr_s[10] <= 0.0 THEN
        Alm_Shelved[10] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[10] AND (NOT Alm_Acked[10]) THEN
    Alm_UnackTmr_s[10] := Alm_UnackTmr_s[10] + dt_s;
    IF Alm_UnackTmr_s[10] >= 30.0 THEN
        Alm_Escalated[10] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[10] := 0.0;
END_IF;

(* --- Alarm 11: HH Chilled Water Supply Over-Temperature [deg C] --- *)
IF (rCoolWater_SupplyTemp_degC >= Alm_TripPoint[11]) THEN
    Alm_OnDelayTmr_s[11] := Alm_OnDelayTmr_s[11] + dt_s;
    Alm_OffDelayTmr_s[11] := 0.0;
    IF (Alm_OnDelayTmr_s[11] >= 0.500) AND (NOT Alm_Shelved[11]) THEN
        Alm_Active[11] := TRUE;
        Alm_Latched[11] := TRUE;
        Alm_Acked[11] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 11;
        END_IF;
    END_IF;
ELSIF (rCoolWater_SupplyTemp_degC <= (Alm_TripPoint[11] - Alm_Hysteresis[11])) THEN
    Alm_OffDelayTmr_s[11] := Alm_OffDelayTmr_s[11] + dt_s;
    Alm_OnDelayTmr_s[11] := 0.0;
    IF Alm_OffDelayTmr_s[11] >= 1.000 THEN
        Alm_Active[11] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[11] := 0.0;
    Alm_OffDelayTmr_s[11] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 11 *)
IF Alm_Shelved[11] THEN
    Alm_ShelveTmr_s[11] := MAX(0.0, Alm_ShelveTmr_s[11] - dt_s);
    IF Alm_ShelveTmr_s[11] <= 0.0 THEN
        Alm_Shelved[11] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[11] AND (NOT Alm_Acked[11]) THEN
    Alm_UnackTmr_s[11] := Alm_UnackTmr_s[11] + dt_s;
    IF Alm_UnackTmr_s[11] >= 30.0 THEN
        Alm_Escalated[11] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[11] := 0.0;
END_IF;

(* --- Alarm 12: HH Chilled Water Header Supply Overpressure [bar] --- *)
IF (rWaterPress_Voted_bar >= Alm_TripPoint[12]) THEN
    Alm_OnDelayTmr_s[12] := Alm_OnDelayTmr_s[12] + dt_s;
    Alm_OffDelayTmr_s[12] := 0.0;
    IF (Alm_OnDelayTmr_s[12] >= 0.100) AND (NOT Alm_Shelved[12]) THEN
        Alm_Active[12] := TRUE;
        Alm_Latched[12] := TRUE;
        Alm_Acked[12] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 12;
        END_IF;
    END_IF;
ELSIF (rWaterPress_Voted_bar <= (Alm_TripPoint[12] - Alm_Hysteresis[12])) THEN
    Alm_OffDelayTmr_s[12] := Alm_OffDelayTmr_s[12] + dt_s;
    Alm_OnDelayTmr_s[12] := 0.0;
    IF Alm_OffDelayTmr_s[12] >= 0.500 THEN
        Alm_Active[12] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[12] := 0.0;
    Alm_OffDelayTmr_s[12] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 12 *)
IF Alm_Shelved[12] THEN
    Alm_ShelveTmr_s[12] := MAX(0.0, Alm_ShelveTmr_s[12] - dt_s);
    IF Alm_ShelveTmr_s[12] <= 0.0 THEN
        Alm_Shelved[12] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[12] AND (NOT Alm_Acked[12]) THEN
    Alm_UnackTmr_s[12] := Alm_UnackTmr_s[12] + dt_s;
    IF Alm_UnackTmr_s[12] >= 30.0 THEN
        Alm_Escalated[12] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[12] := 0.0;
END_IF;

(* --- Alarm 13: HH End-of-Hold Injection Screw Cushion High [mm] --- *)
IF (rScrew_Position_mm >= Alm_TripPoint[13]) THEN
    Alm_OnDelayTmr_s[13] := Alm_OnDelayTmr_s[13] + dt_s;
    Alm_OffDelayTmr_s[13] := 0.0;
    IF (Alm_OnDelayTmr_s[13] >= 0.050) AND (NOT Alm_Shelved[13]) THEN
        Alm_Active[13] := TRUE;
        Alm_Latched[13] := TRUE;
        Alm_Acked[13] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 13;
        END_IF;
    END_IF;
ELSIF (rScrew_Position_mm <= (Alm_TripPoint[13] - Alm_Hysteresis[13])) THEN
    Alm_OffDelayTmr_s[13] := Alm_OffDelayTmr_s[13] + dt_s;
    Alm_OnDelayTmr_s[13] := 0.0;
    IF Alm_OffDelayTmr_s[13] >= 0.200 THEN
        Alm_Active[13] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[13] := 0.0;
    Alm_OffDelayTmr_s[13] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 13 *)
IF Alm_Shelved[13] THEN
    Alm_ShelveTmr_s[13] := MAX(0.0, Alm_ShelveTmr_s[13] - dt_s);
    IF Alm_ShelveTmr_s[13] <= 0.0 THEN
        Alm_Shelved[13] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[13] AND (NOT Alm_Acked[13]) THEN
    Alm_UnackTmr_s[13] := Alm_UnackTmr_s[13] + dt_s;
    IF Alm_UnackTmr_s[13] >= 30.0 THEN
        Alm_Escalated[13] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[13] := 0.0;
END_IF;

(* --- Alarm 14: HH Preform Demold Skin Surface Hot Hazard [deg C] --- *)
IF (aVec_X[6] >= Alm_TripPoint[14]) THEN
    Alm_OnDelayTmr_s[14] := Alm_OnDelayTmr_s[14] + dt_s;
    Alm_OffDelayTmr_s[14] := 0.0;
    IF (Alm_OnDelayTmr_s[14] >= 0.500) AND (NOT Alm_Shelved[14]) THEN
        Alm_Active[14] := TRUE;
        Alm_Latched[14] := TRUE;
        Alm_Acked[14] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 14;
        END_IF;
    END_IF;
ELSIF (aVec_X[6] <= (Alm_TripPoint[14] - Alm_Hysteresis[14])) THEN
    Alm_OffDelayTmr_s[14] := Alm_OffDelayTmr_s[14] + dt_s;
    Alm_OnDelayTmr_s[14] := 0.0;
    IF Alm_OffDelayTmr_s[14] >= 1.000 THEN
        Alm_Active[14] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[14] := 0.0;
    Alm_OffDelayTmr_s[14] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 14 *)
IF Alm_Shelved[14] THEN
    Alm_ShelveTmr_s[14] := MAX(0.0, Alm_ShelveTmr_s[14] - dt_s);
    IF Alm_ShelveTmr_s[14] <= 0.0 THEN
        Alm_Shelved[14] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[14] AND (NOT Alm_Acked[14]) THEN
    Alm_UnackTmr_s[14] := Alm_UnackTmr_s[14] + dt_s;
    IF Alm_UnackTmr_s[14] >= 30.0 THEN
        Alm_Escalated[14] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[14] := 0.0;
END_IF;

(* --- Alarm 15: HH ISO 13849-1 Emergency Stop Trip Asserted --- *)
IF (NOT bSafety_EStop_Ok) THEN
    Alm_OnDelayTmr_s[15] := Alm_OnDelayTmr_s[15] + dt_s;
    IF Alm_OnDelayTmr_s[15] >= 0.002 THEN
        Alm_Active[15] := TRUE;
        Alm_Latched[15] := TRUE;
        Alm_Acked[15] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 15;
        END_IF;
    END_IF;
ELSE
    Alm_Active[15] := FALSE;
    Alm_OnDelayTmr_s[15] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 15 *)
IF Alm_Shelved[15] THEN
    Alm_ShelveTmr_s[15] := MAX(0.0, Alm_ShelveTmr_s[15] - dt_s);
    IF Alm_ShelveTmr_s[15] <= 0.0 THEN
        Alm_Shelved[15] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[15] AND (NOT Alm_Acked[15]) THEN
    Alm_UnackTmr_s[15] := Alm_UnackTmr_s[15] + dt_s;
    IF Alm_UnackTmr_s[15] >= 30.0 THEN
        Alm_Escalated[15] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[15] := 0.0;
END_IF;

(* --- Alarm 16: HH Safety Gate Opened During Tonnage Lockup Trip --- *)
IF (NOT bSafety_Gate_Closed_ChA) THEN
    Alm_OnDelayTmr_s[16] := Alm_OnDelayTmr_s[16] + dt_s;
    IF Alm_OnDelayTmr_s[16] >= 0.002 THEN
        Alm_Active[16] := TRUE;
        Alm_Latched[16] := TRUE;
        Alm_Acked[16] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 16;
        END_IF;
    END_IF;
ELSE
    Alm_Active[16] := FALSE;
    Alm_OnDelayTmr_s[16] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 16 *)
IF Alm_Shelved[16] THEN
    Alm_ShelveTmr_s[16] := MAX(0.0, Alm_ShelveTmr_s[16] - dt_s);
    IF Alm_ShelveTmr_s[16] <= 0.0 THEN
        Alm_Shelved[16] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[16] AND (NOT Alm_Acked[16]) THEN
    Alm_UnackTmr_s[16] := Alm_UnackTmr_s[16] + dt_s;
    IF Alm_UnackTmr_s[16] >= 30.0 THEN
        Alm_Escalated[16] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[16] := 0.0;
END_IF;

(* --- Alarm 17: H Cavity Melt Pressure High Warning [bar] --- *)
IF (rCavPress_Voted_bar >= Alm_TripPoint[17]) THEN
    Alm_OnDelayTmr_s[17] := Alm_OnDelayTmr_s[17] + dt_s;
    Alm_OffDelayTmr_s[17] := 0.0;
    IF (Alm_OnDelayTmr_s[17] >= 0.050) AND (NOT Alm_Shelved[17]) THEN
        Alm_Active[17] := TRUE;
        Alm_Latched[17] := TRUE;
        Alm_Acked[17] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 17;
        END_IF;
    END_IF;
ELSIF (rCavPress_Voted_bar <= (Alm_TripPoint[17] - Alm_Hysteresis[17])) THEN
    Alm_OffDelayTmr_s[17] := Alm_OffDelayTmr_s[17] + dt_s;
    Alm_OnDelayTmr_s[17] := 0.0;
    IF Alm_OffDelayTmr_s[17] >= 0.200 THEN
        Alm_Active[17] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[17] := 0.0;
    Alm_OffDelayTmr_s[17] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 17 *)
IF Alm_Shelved[17] THEN
    Alm_ShelveTmr_s[17] := MAX(0.0, Alm_ShelveTmr_s[17] - dt_s);
    IF Alm_ShelveTmr_s[17] <= 0.0 THEN
        Alm_Shelved[17] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[17] AND (NOT Alm_Acked[17]) THEN
    Alm_UnackTmr_s[17] := Alm_UnackTmr_s[17] + dt_s;
    IF Alm_UnackTmr_s[17] >= 30.0 THEN
        Alm_Escalated[17] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[17] := 0.0;
END_IF;

(* --- Alarm 18: H Injection Line Pressure High Warning [bar] --- *)
IF (rInjPress_Voted_bar >= Alm_TripPoint[18]) THEN
    Alm_OnDelayTmr_s[18] := Alm_OnDelayTmr_s[18] + dt_s;
    Alm_OffDelayTmr_s[18] := 0.0;
    IF (Alm_OnDelayTmr_s[18] >= 0.050) AND (NOT Alm_Shelved[18]) THEN
        Alm_Active[18] := TRUE;
        Alm_Latched[18] := TRUE;
        Alm_Acked[18] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 18;
        END_IF;
    END_IF;
ELSIF (rInjPress_Voted_bar <= (Alm_TripPoint[18] - Alm_Hysteresis[18])) THEN
    Alm_OffDelayTmr_s[18] := Alm_OffDelayTmr_s[18] + dt_s;
    Alm_OnDelayTmr_s[18] := 0.0;
    IF Alm_OffDelayTmr_s[18] >= 0.200 THEN
        Alm_Active[18] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[18] := 0.0;
    Alm_OffDelayTmr_s[18] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 18 *)
IF Alm_Shelved[18] THEN
    Alm_ShelveTmr_s[18] := MAX(0.0, Alm_ShelveTmr_s[18] - dt_s);
    IF Alm_ShelveTmr_s[18] <= 0.0 THEN
        Alm_Shelved[18] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[18] AND (NOT Alm_Acked[18]) THEN
    Alm_UnackTmr_s[18] := Alm_UnackTmr_s[18] + dt_s;
    IF Alm_UnackTmr_s[18] >= 30.0 THEN
        Alm_Escalated[18] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[18] := 0.0;
END_IF;

(* --- Alarm 19: H Clamping Tonnage High Warning [kN] --- *)
IF (rClamp_Tonnage_kN >= Alm_TripPoint[19]) THEN
    Alm_OnDelayTmr_s[19] := Alm_OnDelayTmr_s[19] + dt_s;
    Alm_OffDelayTmr_s[19] := 0.0;
    IF (Alm_OnDelayTmr_s[19] >= 0.100) AND (NOT Alm_Shelved[19]) THEN
        Alm_Active[19] := TRUE;
        Alm_Latched[19] := TRUE;
        Alm_Acked[19] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 19;
        END_IF;
    END_IF;
ELSIF (rClamp_Tonnage_kN <= (Alm_TripPoint[19] - Alm_Hysteresis[19])) THEN
    Alm_OffDelayTmr_s[19] := Alm_OffDelayTmr_s[19] + dt_s;
    Alm_OnDelayTmr_s[19] := 0.0;
    IF Alm_OffDelayTmr_s[19] >= 0.500 THEN
        Alm_Active[19] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[19] := 0.0;
    Alm_OffDelayTmr_s[19] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 19 *)
IF Alm_Shelved[19] THEN
    Alm_ShelveTmr_s[19] := MAX(0.0, Alm_ShelveTmr_s[19] - dt_s);
    IF Alm_ShelveTmr_s[19] <= 0.0 THEN
        Alm_Shelved[19] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[19] AND (NOT Alm_Acked[19]) THEN
    Alm_UnackTmr_s[19] := Alm_UnackTmr_s[19] + dt_s;
    IF Alm_UnackTmr_s[19] >= 30.0 THEN
        Alm_Escalated[19] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[19] := 0.0;
END_IF;

(* --- Alarm 20: H Barrel Zone 1 Temperature High Warning [deg C] --- *)
IF (rMelt_Temp_BarrelZone1_degC >= Alm_TripPoint[20]) THEN
    Alm_OnDelayTmr_s[20] := Alm_OnDelayTmr_s[20] + dt_s;
    Alm_OffDelayTmr_s[20] := 0.0;
    IF (Alm_OnDelayTmr_s[20] >= 1.000) AND (NOT Alm_Shelved[20]) THEN
        Alm_Active[20] := TRUE;
        Alm_Latched[20] := TRUE;
        Alm_Acked[20] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 20;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone1_degC <= (Alm_TripPoint[20] - Alm_Hysteresis[20])) THEN
    Alm_OffDelayTmr_s[20] := Alm_OffDelayTmr_s[20] + dt_s;
    Alm_OnDelayTmr_s[20] := 0.0;
    IF Alm_OffDelayTmr_s[20] >= 2.000 THEN
        Alm_Active[20] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[20] := 0.0;
    Alm_OffDelayTmr_s[20] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 20 *)
IF Alm_Shelved[20] THEN
    Alm_ShelveTmr_s[20] := MAX(0.0, Alm_ShelveTmr_s[20] - dt_s);
    IF Alm_ShelveTmr_s[20] <= 0.0 THEN
        Alm_Shelved[20] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[20] AND (NOT Alm_Acked[20]) THEN
    Alm_UnackTmr_s[20] := Alm_UnackTmr_s[20] + dt_s;
    IF Alm_UnackTmr_s[20] >= 30.0 THEN
        Alm_Escalated[20] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[20] := 0.0;
END_IF;

(* --- Alarm 21: H Barrel Zone 2 Temperature High Warning [deg C] --- *)
IF (rMelt_Temp_BarrelZone2_degC >= Alm_TripPoint[21]) THEN
    Alm_OnDelayTmr_s[21] := Alm_OnDelayTmr_s[21] + dt_s;
    Alm_OffDelayTmr_s[21] := 0.0;
    IF (Alm_OnDelayTmr_s[21] >= 1.000) AND (NOT Alm_Shelved[21]) THEN
        Alm_Active[21] := TRUE;
        Alm_Latched[21] := TRUE;
        Alm_Acked[21] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 21;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone2_degC <= (Alm_TripPoint[21] - Alm_Hysteresis[21])) THEN
    Alm_OffDelayTmr_s[21] := Alm_OffDelayTmr_s[21] + dt_s;
    Alm_OnDelayTmr_s[21] := 0.0;
    IF Alm_OffDelayTmr_s[21] >= 2.000 THEN
        Alm_Active[21] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[21] := 0.0;
    Alm_OffDelayTmr_s[21] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 21 *)
IF Alm_Shelved[21] THEN
    Alm_ShelveTmr_s[21] := MAX(0.0, Alm_ShelveTmr_s[21] - dt_s);
    IF Alm_ShelveTmr_s[21] <= 0.0 THEN
        Alm_Shelved[21] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[21] AND (NOT Alm_Acked[21]) THEN
    Alm_UnackTmr_s[21] := Alm_UnackTmr_s[21] + dt_s;
    IF Alm_UnackTmr_s[21] >= 30.0 THEN
        Alm_Escalated[21] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[21] := 0.0;
END_IF;

(* --- Alarm 22: H Barrel Zone 3 Temperature High Warning [deg C] --- *)
IF (rMelt_Temp_BarrelZone3_degC >= Alm_TripPoint[22]) THEN
    Alm_OnDelayTmr_s[22] := Alm_OnDelayTmr_s[22] + dt_s;
    Alm_OffDelayTmr_s[22] := 0.0;
    IF (Alm_OnDelayTmr_s[22] >= 1.000) AND (NOT Alm_Shelved[22]) THEN
        Alm_Active[22] := TRUE;
        Alm_Latched[22] := TRUE;
        Alm_Acked[22] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 22;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone3_degC <= (Alm_TripPoint[22] - Alm_Hysteresis[22])) THEN
    Alm_OffDelayTmr_s[22] := Alm_OffDelayTmr_s[22] + dt_s;
    Alm_OnDelayTmr_s[22] := 0.0;
    IF Alm_OffDelayTmr_s[22] >= 2.000 THEN
        Alm_Active[22] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[22] := 0.0;
    Alm_OffDelayTmr_s[22] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 22 *)
IF Alm_Shelved[22] THEN
    Alm_ShelveTmr_s[22] := MAX(0.0, Alm_ShelveTmr_s[22] - dt_s);
    IF Alm_ShelveTmr_s[22] <= 0.0 THEN
        Alm_Shelved[22] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[22] AND (NOT Alm_Acked[22]) THEN
    Alm_UnackTmr_s[22] := Alm_UnackTmr_s[22] + dt_s;
    IF Alm_UnackTmr_s[22] >= 30.0 THEN
        Alm_Escalated[22] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[22] := 0.0;
END_IF;

(* --- Alarm 23: H Machine Nozzle Tip Temperature High Warning [deg C] --- *)
IF (rMelt_Temp_Nozzle_degC >= Alm_TripPoint[23]) THEN
    Alm_OnDelayTmr_s[23] := Alm_OnDelayTmr_s[23] + dt_s;
    Alm_OffDelayTmr_s[23] := 0.0;
    IF (Alm_OnDelayTmr_s[23] >= 1.000) AND (NOT Alm_Shelved[23]) THEN
        Alm_Active[23] := TRUE;
        Alm_Latched[23] := TRUE;
        Alm_Acked[23] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 23;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Nozzle_degC <= (Alm_TripPoint[23] - Alm_Hysteresis[23])) THEN
    Alm_OffDelayTmr_s[23] := Alm_OffDelayTmr_s[23] + dt_s;
    Alm_OnDelayTmr_s[23] := 0.0;
    IF Alm_OffDelayTmr_s[23] >= 2.000 THEN
        Alm_Active[23] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[23] := 0.0;
    Alm_OffDelayTmr_s[23] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 23 *)
IF Alm_Shelved[23] THEN
    Alm_ShelveTmr_s[23] := MAX(0.0, Alm_ShelveTmr_s[23] - dt_s);
    IF Alm_ShelveTmr_s[23] <= 0.0 THEN
        Alm_Shelved[23] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[23] AND (NOT Alm_Acked[23]) THEN
    Alm_UnackTmr_s[23] := Alm_UnackTmr_s[23] + dt_s;
    IF Alm_UnackTmr_s[23] >= 30.0 THEN
        Alm_Escalated[23] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[23] := 0.0;
END_IF;

(* --- Alarm 24: H Central Manifold Temperature High Warning [deg C] --- *)
IF (rMelt_Temp_Manifold_degC >= Alm_TripPoint[24]) THEN
    Alm_OnDelayTmr_s[24] := Alm_OnDelayTmr_s[24] + dt_s;
    Alm_OffDelayTmr_s[24] := 0.0;
    IF (Alm_OnDelayTmr_s[24] >= 1.000) AND (NOT Alm_Shelved[24]) THEN
        Alm_Active[24] := TRUE;
        Alm_Latched[24] := TRUE;
        Alm_Acked[24] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 24;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Manifold_degC <= (Alm_TripPoint[24] - Alm_Hysteresis[24])) THEN
    Alm_OffDelayTmr_s[24] := Alm_OffDelayTmr_s[24] + dt_s;
    Alm_OnDelayTmr_s[24] := 0.0;
    IF Alm_OffDelayTmr_s[24] >= 2.000 THEN
        Alm_Active[24] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[24] := 0.0;
    Alm_OffDelayTmr_s[24] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 24 *)
IF Alm_Shelved[24] THEN
    Alm_ShelveTmr_s[24] := MAX(0.0, Alm_ShelveTmr_s[24] - dt_s);
    IF Alm_ShelveTmr_s[24] <= 0.0 THEN
        Alm_Shelved[24] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[24] AND (NOT Alm_Acked[24]) THEN
    Alm_UnackTmr_s[24] := Alm_UnackTmr_s[24] + dt_s;
    IF Alm_UnackTmr_s[24] >= 30.0 THEN
        Alm_Escalated[24] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[24] := 0.0;
END_IF;

(* --- Alarm 25: H Take-Out Robot Y Entry Approach Warning [mm] --- *)
IF (rRobotY_Voted_mm >= Alm_TripPoint[25]) THEN
    Alm_OnDelayTmr_s[25] := Alm_OnDelayTmr_s[25] + dt_s;
    Alm_OffDelayTmr_s[25] := 0.0;
    IF (Alm_OnDelayTmr_s[25] >= 0.020) AND (NOT Alm_Shelved[25]) THEN
        Alm_Active[25] := TRUE;
        Alm_Latched[25] := TRUE;
        Alm_Acked[25] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 25;
        END_IF;
    END_IF;
ELSIF (rRobotY_Voted_mm <= (Alm_TripPoint[25] - Alm_Hysteresis[25])) THEN
    Alm_OffDelayTmr_s[25] := Alm_OffDelayTmr_s[25] + dt_s;
    Alm_OnDelayTmr_s[25] := 0.0;
    IF Alm_OffDelayTmr_s[25] >= 0.100 THEN
        Alm_Active[25] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[25] := 0.0;
    Alm_OffDelayTmr_s[25] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 25 *)
IF Alm_Shelved[25] THEN
    Alm_ShelveTmr_s[25] := MAX(0.0, Alm_ShelveTmr_s[25] - dt_s);
    IF Alm_ShelveTmr_s[25] <= 0.0 THEN
        Alm_Shelved[25] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[25] AND (NOT Alm_Acked[25]) THEN
    Alm_UnackTmr_s[25] := Alm_UnackTmr_s[25] + dt_s;
    IF Alm_UnackTmr_s[25] >= 30.0 THEN
        Alm_Escalated[25] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[25] := 0.0;
END_IF;

(* --- Alarm 26: H Chilled Water Supply Temperature High Warning [deg C] --- *)
IF (rCoolWater_SupplyTemp_degC >= Alm_TripPoint[26]) THEN
    Alm_OnDelayTmr_s[26] := Alm_OnDelayTmr_s[26] + dt_s;
    Alm_OffDelayTmr_s[26] := 0.0;
    IF (Alm_OnDelayTmr_s[26] >= 1.000) AND (NOT Alm_Shelved[26]) THEN
        Alm_Active[26] := TRUE;
        Alm_Latched[26] := TRUE;
        Alm_Acked[26] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 26;
        END_IF;
    END_IF;
ELSIF (rCoolWater_SupplyTemp_degC <= (Alm_TripPoint[26] - Alm_Hysteresis[26])) THEN
    Alm_OffDelayTmr_s[26] := Alm_OffDelayTmr_s[26] + dt_s;
    Alm_OnDelayTmr_s[26] := 0.0;
    IF Alm_OffDelayTmr_s[26] >= 2.000 THEN
        Alm_Active[26] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[26] := 0.0;
    Alm_OffDelayTmr_s[26] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 26 *)
IF Alm_Shelved[26] THEN
    Alm_ShelveTmr_s[26] := MAX(0.0, Alm_ShelveTmr_s[26] - dt_s);
    IF Alm_ShelveTmr_s[26] <= 0.0 THEN
        Alm_Shelved[26] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[26] AND (NOT Alm_Acked[26]) THEN
    Alm_UnackTmr_s[26] := Alm_UnackTmr_s[26] + dt_s;
    IF Alm_UnackTmr_s[26] >= 30.0 THEN
        Alm_Escalated[26] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[26] := 0.0;
END_IF;

(* --- Alarm 27: H Chilled Water Header Pressure High Warning [bar] --- *)
IF (rWaterPress_Voted_bar >= Alm_TripPoint[27]) THEN
    Alm_OnDelayTmr_s[27] := Alm_OnDelayTmr_s[27] + dt_s;
    Alm_OffDelayTmr_s[27] := 0.0;
    IF (Alm_OnDelayTmr_s[27] >= 0.200) AND (NOT Alm_Shelved[27]) THEN
        Alm_Active[27] := TRUE;
        Alm_Latched[27] := TRUE;
        Alm_Acked[27] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 27;
        END_IF;
    END_IF;
ELSIF (rWaterPress_Voted_bar <= (Alm_TripPoint[27] - Alm_Hysteresis[27])) THEN
    Alm_OffDelayTmr_s[27] := Alm_OffDelayTmr_s[27] + dt_s;
    Alm_OnDelayTmr_s[27] := 0.0;
    IF Alm_OffDelayTmr_s[27] >= 0.500 THEN
        Alm_Active[27] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[27] := 0.0;
    Alm_OffDelayTmr_s[27] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 27 *)
IF Alm_Shelved[27] THEN
    Alm_ShelveTmr_s[27] := MAX(0.0, Alm_ShelveTmr_s[27] - dt_s);
    IF Alm_ShelveTmr_s[27] <= 0.0 THEN
        Alm_Shelved[27] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[27] AND (NOT Alm_Acked[27]) THEN
    Alm_UnackTmr_s[27] := Alm_UnackTmr_s[27] + dt_s;
    IF Alm_UnackTmr_s[27] >= 30.0 THEN
        Alm_Escalated[27] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[27] := 0.0;
END_IF;

(* --- Alarm 28: H Injection Screw Cushion High Warning [mm] --- *)
IF (rScrew_Position_mm >= Alm_TripPoint[28]) THEN
    Alm_OnDelayTmr_s[28] := Alm_OnDelayTmr_s[28] + dt_s;
    Alm_OffDelayTmr_s[28] := 0.0;
    IF (Alm_OnDelayTmr_s[28] >= 0.100) AND (NOT Alm_Shelved[28]) THEN
        Alm_Active[28] := TRUE;
        Alm_Latched[28] := TRUE;
        Alm_Acked[28] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 28;
        END_IF;
    END_IF;
ELSIF (rScrew_Position_mm <= (Alm_TripPoint[28] - Alm_Hysteresis[28])) THEN
    Alm_OffDelayTmr_s[28] := Alm_OffDelayTmr_s[28] + dt_s;
    Alm_OnDelayTmr_s[28] := 0.0;
    IF Alm_OffDelayTmr_s[28] >= 0.300 THEN
        Alm_Active[28] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[28] := 0.0;
    Alm_OffDelayTmr_s[28] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 28 *)
IF Alm_Shelved[28] THEN
    Alm_ShelveTmr_s[28] := MAX(0.0, Alm_ShelveTmr_s[28] - dt_s);
    IF Alm_ShelveTmr_s[28] <= 0.0 THEN
        Alm_Shelved[28] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[28] AND (NOT Alm_Acked[28]) THEN
    Alm_UnackTmr_s[28] := Alm_UnackTmr_s[28] + dt_s;
    IF Alm_UnackTmr_s[28] >= 30.0 THEN
        Alm_Escalated[28] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[28] := 0.0;
END_IF;

(* --- Alarm 29: H Mold Total Cycle Time Prolonged Warning [s] --- *)
IF (rCycleTimer_s >= Alm_TripPoint[29]) THEN
    Alm_OnDelayTmr_s[29] := Alm_OnDelayTmr_s[29] + dt_s;
    Alm_OffDelayTmr_s[29] := 0.0;
    IF (Alm_OnDelayTmr_s[29] >= 0.500) AND (NOT Alm_Shelved[29]) THEN
        Alm_Active[29] := TRUE;
        Alm_Latched[29] := TRUE;
        Alm_Acked[29] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 29;
        END_IF;
    END_IF;
ELSIF (rCycleTimer_s <= (Alm_TripPoint[29] - Alm_Hysteresis[29])) THEN
    Alm_OffDelayTmr_s[29] := Alm_OffDelayTmr_s[29] + dt_s;
    Alm_OnDelayTmr_s[29] := 0.0;
    IF Alm_OffDelayTmr_s[29] >= 1.000 THEN
        Alm_Active[29] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[29] := 0.0;
    Alm_OffDelayTmr_s[29] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 29 *)
IF Alm_Shelved[29] THEN
    Alm_ShelveTmr_s[29] := MAX(0.0, Alm_ShelveTmr_s[29] - dt_s);
    IF Alm_ShelveTmr_s[29] <= 0.0 THEN
        Alm_Shelved[29] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[29] AND (NOT Alm_Acked[29]) THEN
    Alm_UnackTmr_s[29] := Alm_UnackTmr_s[29] + dt_s;
    IF Alm_UnackTmr_s[29] >= 30.0 THEN
        Alm_Escalated[29] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[29] := 0.0;
END_IF;

(* --- Alarm 30: H Plasticizing Backpressure High Warning [bar] --- *)
IF (rBackPressure_bar >= Alm_TripPoint[30]) THEN
    Alm_OnDelayTmr_s[30] := Alm_OnDelayTmr_s[30] + dt_s;
    Alm_OffDelayTmr_s[30] := 0.0;
    IF (Alm_OnDelayTmr_s[30] >= 0.100) AND (NOT Alm_Shelved[30]) THEN
        Alm_Active[30] := TRUE;
        Alm_Latched[30] := TRUE;
        Alm_Acked[30] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 30;
        END_IF;
    END_IF;
ELSIF (rBackPressure_bar <= (Alm_TripPoint[30] - Alm_Hysteresis[30])) THEN
    Alm_OffDelayTmr_s[30] := Alm_OffDelayTmr_s[30] + dt_s;
    Alm_OnDelayTmr_s[30] := 0.0;
    IF Alm_OffDelayTmr_s[30] >= 0.300 THEN
        Alm_Active[30] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[30] := 0.0;
    Alm_OffDelayTmr_s[30] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 30 *)
IF Alm_Shelved[30] THEN
    Alm_ShelveTmr_s[30] := MAX(0.0, Alm_ShelveTmr_s[30] - dt_s);
    IF Alm_ShelveTmr_s[30] <= 0.0 THEN
        Alm_Shelved[30] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[30] AND (NOT Alm_Acked[30]) THEN
    Alm_UnackTmr_s[30] := Alm_UnackTmr_s[30] + dt_s;
    IF Alm_UnackTmr_s[30] >= 30.0 THEN
        Alm_Escalated[30] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[30] := 0.0;
END_IF;

(* --- Alarm 31: H Screw Plasticizing Recovery RPM High Warning [rpm] --- *)
IF (rScrew_RPM >= Alm_TripPoint[31]) THEN
    Alm_OnDelayTmr_s[31] := Alm_OnDelayTmr_s[31] + dt_s;
    Alm_OffDelayTmr_s[31] := 0.0;
    IF (Alm_OnDelayTmr_s[31] >= 0.100) AND (NOT Alm_Shelved[31]) THEN
        Alm_Active[31] := TRUE;
        Alm_Latched[31] := TRUE;
        Alm_Acked[31] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 31;
        END_IF;
    END_IF;
ELSIF (rScrew_RPM <= (Alm_TripPoint[31] - Alm_Hysteresis[31])) THEN
    Alm_OffDelayTmr_s[31] := Alm_OffDelayTmr_s[31] + dt_s;
    Alm_OnDelayTmr_s[31] := 0.0;
    IF Alm_OffDelayTmr_s[31] >= 0.300 THEN
        Alm_Active[31] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[31] := 0.0;
    Alm_OffDelayTmr_s[31] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 31 *)
IF Alm_Shelved[31] THEN
    Alm_ShelveTmr_s[31] := MAX(0.0, Alm_ShelveTmr_s[31] - dt_s);
    IF Alm_ShelveTmr_s[31] <= 0.0 THEN
        Alm_Shelved[31] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[31] AND (NOT Alm_Acked[31]) THEN
    Alm_UnackTmr_s[31] := Alm_UnackTmr_s[31] + dt_s;
    IF Alm_UnackTmr_s[31] >= 30.0 THEN
        Alm_Escalated[31] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[31] := 0.0;
END_IF;

(* --- Alarm 32: H Dynamic Estimated Preform Weight High Warning [g] --- *)
IF (rEstimated_PreformWeight_g >= Alm_TripPoint[32]) THEN
    Alm_OnDelayTmr_s[32] := Alm_OnDelayTmr_s[32] + dt_s;
    Alm_OffDelayTmr_s[32] := 0.0;
    IF (Alm_OnDelayTmr_s[32] >= 0.200) AND (NOT Alm_Shelved[32]) THEN
        Alm_Active[32] := TRUE;
        Alm_Latched[32] := TRUE;
        Alm_Acked[32] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 32;
        END_IF;
    END_IF;
ELSIF (rEstimated_PreformWeight_g <= (Alm_TripPoint[32] - Alm_Hysteresis[32])) THEN
    Alm_OffDelayTmr_s[32] := Alm_OffDelayTmr_s[32] + dt_s;
    Alm_OnDelayTmr_s[32] := 0.0;
    IF Alm_OffDelayTmr_s[32] >= 0.500 THEN
        Alm_Active[32] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[32] := 0.0;
    Alm_OffDelayTmr_s[32] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 32 *)
IF Alm_Shelved[32] THEN
    Alm_ShelveTmr_s[32] := MAX(0.0, Alm_ShelveTmr_s[32] - dt_s);
    IF Alm_ShelveTmr_s[32] <= 0.0 THEN
        Alm_Shelved[32] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[32] AND (NOT Alm_Acked[32]) THEN
    Alm_UnackTmr_s[32] := Alm_UnackTmr_s[32] + dt_s;
    IF Alm_UnackTmr_s[32] >= 30.0 THEN
        Alm_Escalated[32] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[32] := 0.0;
END_IF;

(* --- Alarm 33: L Cavity Melt Pressure Low Warning [bar] --- *)
IF (rCavPress_Voted_bar <= Alm_TripPoint[33]) THEN
    Alm_OnDelayTmr_s[33] := Alm_OnDelayTmr_s[33] + dt_s;
    Alm_OffDelayTmr_s[33] := 0.0;
    IF (Alm_OnDelayTmr_s[33] >= 0.050) AND (NOT Alm_Shelved[33]) THEN
        Alm_Active[33] := TRUE;
        Alm_Latched[33] := TRUE;
        Alm_Acked[33] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 33;
        END_IF;
    END_IF;
ELSIF (rCavPress_Voted_bar >= (Alm_TripPoint[33] + Alm_Hysteresis[33])) THEN
    Alm_OffDelayTmr_s[33] := Alm_OffDelayTmr_s[33] + dt_s;
    Alm_OnDelayTmr_s[33] := 0.0;
    IF Alm_OffDelayTmr_s[33] >= 0.200 THEN
        Alm_Active[33] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[33] := 0.0;
    Alm_OffDelayTmr_s[33] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 33 *)
IF Alm_Shelved[33] THEN
    Alm_ShelveTmr_s[33] := MAX(0.0, Alm_ShelveTmr_s[33] - dt_s);
    IF Alm_ShelveTmr_s[33] <= 0.0 THEN
        Alm_Shelved[33] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[33] AND (NOT Alm_Acked[33]) THEN
    Alm_UnackTmr_s[33] := Alm_UnackTmr_s[33] + dt_s;
    IF Alm_UnackTmr_s[33] >= 30.0 THEN
        Alm_Escalated[33] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[33] := 0.0;
END_IF;

(* --- Alarm 34: L Injection Line Pressure Low Warning [bar] --- *)
IF (rInjPress_Voted_bar <= Alm_TripPoint[34]) THEN
    Alm_OnDelayTmr_s[34] := Alm_OnDelayTmr_s[34] + dt_s;
    Alm_OffDelayTmr_s[34] := 0.0;
    IF (Alm_OnDelayTmr_s[34] >= 0.050) AND (NOT Alm_Shelved[34]) THEN
        Alm_Active[34] := TRUE;
        Alm_Latched[34] := TRUE;
        Alm_Acked[34] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 34;
        END_IF;
    END_IF;
ELSIF (rInjPress_Voted_bar >= (Alm_TripPoint[34] + Alm_Hysteresis[34])) THEN
    Alm_OffDelayTmr_s[34] := Alm_OffDelayTmr_s[34] + dt_s;
    Alm_OnDelayTmr_s[34] := 0.0;
    IF Alm_OffDelayTmr_s[34] >= 0.200 THEN
        Alm_Active[34] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[34] := 0.0;
    Alm_OffDelayTmr_s[34] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 34 *)
IF Alm_Shelved[34] THEN
    Alm_ShelveTmr_s[34] := MAX(0.0, Alm_ShelveTmr_s[34] - dt_s);
    IF Alm_ShelveTmr_s[34] <= 0.0 THEN
        Alm_Shelved[34] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[34] AND (NOT Alm_Acked[34]) THEN
    Alm_UnackTmr_s[34] := Alm_UnackTmr_s[34] + dt_s;
    IF Alm_UnackTmr_s[34] >= 30.0 THEN
        Alm_Escalated[34] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[34] := 0.0;
END_IF;

(* --- Alarm 35: L Clamping Tonnage Low Warning [kN] --- *)
IF (rClamp_Tonnage_kN <= Alm_TripPoint[35]) THEN
    Alm_OnDelayTmr_s[35] := Alm_OnDelayTmr_s[35] + dt_s;
    Alm_OffDelayTmr_s[35] := 0.0;
    IF (Alm_OnDelayTmr_s[35] >= 0.100) AND (NOT Alm_Shelved[35]) THEN
        Alm_Active[35] := TRUE;
        Alm_Latched[35] := TRUE;
        Alm_Acked[35] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 35;
        END_IF;
    END_IF;
ELSIF (rClamp_Tonnage_kN >= (Alm_TripPoint[35] + Alm_Hysteresis[35])) THEN
    Alm_OffDelayTmr_s[35] := Alm_OffDelayTmr_s[35] + dt_s;
    Alm_OnDelayTmr_s[35] := 0.0;
    IF Alm_OffDelayTmr_s[35] >= 0.500 THEN
        Alm_Active[35] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[35] := 0.0;
    Alm_OffDelayTmr_s[35] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 35 *)
IF Alm_Shelved[35] THEN
    Alm_ShelveTmr_s[35] := MAX(0.0, Alm_ShelveTmr_s[35] - dt_s);
    IF Alm_ShelveTmr_s[35] <= 0.0 THEN
        Alm_Shelved[35] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[35] AND (NOT Alm_Acked[35]) THEN
    Alm_UnackTmr_s[35] := Alm_UnackTmr_s[35] + dt_s;
    IF Alm_UnackTmr_s[35] >= 30.0 THEN
        Alm_Escalated[35] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[35] := 0.0;
END_IF;

(* --- Alarm 36: L Barrel Zone 1 Temperature Low Warning [deg C] --- *)
IF (rMelt_Temp_BarrelZone1_degC <= Alm_TripPoint[36]) THEN
    Alm_OnDelayTmr_s[36] := Alm_OnDelayTmr_s[36] + dt_s;
    Alm_OffDelayTmr_s[36] := 0.0;
    IF (Alm_OnDelayTmr_s[36] >= 1.000) AND (NOT Alm_Shelved[36]) THEN
        Alm_Active[36] := TRUE;
        Alm_Latched[36] := TRUE;
        Alm_Acked[36] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 36;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone1_degC >= (Alm_TripPoint[36] + Alm_Hysteresis[36])) THEN
    Alm_OffDelayTmr_s[36] := Alm_OffDelayTmr_s[36] + dt_s;
    Alm_OnDelayTmr_s[36] := 0.0;
    IF Alm_OffDelayTmr_s[36] >= 2.000 THEN
        Alm_Active[36] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[36] := 0.0;
    Alm_OffDelayTmr_s[36] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 36 *)
IF Alm_Shelved[36] THEN
    Alm_ShelveTmr_s[36] := MAX(0.0, Alm_ShelveTmr_s[36] - dt_s);
    IF Alm_ShelveTmr_s[36] <= 0.0 THEN
        Alm_Shelved[36] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[36] AND (NOT Alm_Acked[36]) THEN
    Alm_UnackTmr_s[36] := Alm_UnackTmr_s[36] + dt_s;
    IF Alm_UnackTmr_s[36] >= 30.0 THEN
        Alm_Escalated[36] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[36] := 0.0;
END_IF;

(* --- Alarm 37: L Barrel Zone 2 Temperature Low Warning [deg C] --- *)
IF (rMelt_Temp_BarrelZone2_degC <= Alm_TripPoint[37]) THEN
    Alm_OnDelayTmr_s[37] := Alm_OnDelayTmr_s[37] + dt_s;
    Alm_OffDelayTmr_s[37] := 0.0;
    IF (Alm_OnDelayTmr_s[37] >= 1.000) AND (NOT Alm_Shelved[37]) THEN
        Alm_Active[37] := TRUE;
        Alm_Latched[37] := TRUE;
        Alm_Acked[37] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 37;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone2_degC >= (Alm_TripPoint[37] + Alm_Hysteresis[37])) THEN
    Alm_OffDelayTmr_s[37] := Alm_OffDelayTmr_s[37] + dt_s;
    Alm_OnDelayTmr_s[37] := 0.0;
    IF Alm_OffDelayTmr_s[37] >= 2.000 THEN
        Alm_Active[37] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[37] := 0.0;
    Alm_OffDelayTmr_s[37] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 37 *)
IF Alm_Shelved[37] THEN
    Alm_ShelveTmr_s[37] := MAX(0.0, Alm_ShelveTmr_s[37] - dt_s);
    IF Alm_ShelveTmr_s[37] <= 0.0 THEN
        Alm_Shelved[37] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[37] AND (NOT Alm_Acked[37]) THEN
    Alm_UnackTmr_s[37] := Alm_UnackTmr_s[37] + dt_s;
    IF Alm_UnackTmr_s[37] >= 30.0 THEN
        Alm_Escalated[37] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[37] := 0.0;
END_IF;

(* --- Alarm 38: L Barrel Zone 3 Temperature Low Warning [deg C] --- *)
IF (rMelt_Temp_BarrelZone3_degC <= Alm_TripPoint[38]) THEN
    Alm_OnDelayTmr_s[38] := Alm_OnDelayTmr_s[38] + dt_s;
    Alm_OffDelayTmr_s[38] := 0.0;
    IF (Alm_OnDelayTmr_s[38] >= 1.000) AND (NOT Alm_Shelved[38]) THEN
        Alm_Active[38] := TRUE;
        Alm_Latched[38] := TRUE;
        Alm_Acked[38] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 38;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone3_degC >= (Alm_TripPoint[38] + Alm_Hysteresis[38])) THEN
    Alm_OffDelayTmr_s[38] := Alm_OffDelayTmr_s[38] + dt_s;
    Alm_OnDelayTmr_s[38] := 0.0;
    IF Alm_OffDelayTmr_s[38] >= 2.000 THEN
        Alm_Active[38] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[38] := 0.0;
    Alm_OffDelayTmr_s[38] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 38 *)
IF Alm_Shelved[38] THEN
    Alm_ShelveTmr_s[38] := MAX(0.0, Alm_ShelveTmr_s[38] - dt_s);
    IF Alm_ShelveTmr_s[38] <= 0.0 THEN
        Alm_Shelved[38] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[38] AND (NOT Alm_Acked[38]) THEN
    Alm_UnackTmr_s[38] := Alm_UnackTmr_s[38] + dt_s;
    IF Alm_UnackTmr_s[38] >= 30.0 THEN
        Alm_Escalated[38] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[38] := 0.0;
END_IF;

(* --- Alarm 39: L Machine Nozzle Tip Temperature Low Warning [deg C] --- *)
IF (rMelt_Temp_Nozzle_degC <= Alm_TripPoint[39]) THEN
    Alm_OnDelayTmr_s[39] := Alm_OnDelayTmr_s[39] + dt_s;
    Alm_OffDelayTmr_s[39] := 0.0;
    IF (Alm_OnDelayTmr_s[39] >= 1.000) AND (NOT Alm_Shelved[39]) THEN
        Alm_Active[39] := TRUE;
        Alm_Latched[39] := TRUE;
        Alm_Acked[39] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 39;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Nozzle_degC >= (Alm_TripPoint[39] + Alm_Hysteresis[39])) THEN
    Alm_OffDelayTmr_s[39] := Alm_OffDelayTmr_s[39] + dt_s;
    Alm_OnDelayTmr_s[39] := 0.0;
    IF Alm_OffDelayTmr_s[39] >= 2.000 THEN
        Alm_Active[39] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[39] := 0.0;
    Alm_OffDelayTmr_s[39] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 39 *)
IF Alm_Shelved[39] THEN
    Alm_ShelveTmr_s[39] := MAX(0.0, Alm_ShelveTmr_s[39] - dt_s);
    IF Alm_ShelveTmr_s[39] <= 0.0 THEN
        Alm_Shelved[39] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[39] AND (NOT Alm_Acked[39]) THEN
    Alm_UnackTmr_s[39] := Alm_UnackTmr_s[39] + dt_s;
    IF Alm_UnackTmr_s[39] >= 30.0 THEN
        Alm_Escalated[39] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[39] := 0.0;
END_IF;

(* --- Alarm 40: L Central Manifold Temperature Low Warning [deg C] --- *)
IF (rMelt_Temp_Manifold_degC <= Alm_TripPoint[40]) THEN
    Alm_OnDelayTmr_s[40] := Alm_OnDelayTmr_s[40] + dt_s;
    Alm_OffDelayTmr_s[40] := 0.0;
    IF (Alm_OnDelayTmr_s[40] >= 1.000) AND (NOT Alm_Shelved[40]) THEN
        Alm_Active[40] := TRUE;
        Alm_Latched[40] := TRUE;
        Alm_Acked[40] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 40;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Manifold_degC >= (Alm_TripPoint[40] + Alm_Hysteresis[40])) THEN
    Alm_OffDelayTmr_s[40] := Alm_OffDelayTmr_s[40] + dt_s;
    Alm_OnDelayTmr_s[40] := 0.0;
    IF Alm_OffDelayTmr_s[40] >= 2.000 THEN
        Alm_Active[40] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[40] := 0.0;
    Alm_OffDelayTmr_s[40] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 40 *)
IF Alm_Shelved[40] THEN
    Alm_ShelveTmr_s[40] := MAX(0.0, Alm_ShelveTmr_s[40] - dt_s);
    IF Alm_ShelveTmr_s[40] <= 0.0 THEN
        Alm_Shelved[40] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[40] AND (NOT Alm_Acked[40]) THEN
    Alm_UnackTmr_s[40] := Alm_UnackTmr_s[40] + dt_s;
    IF Alm_UnackTmr_s[40] >= 30.0 THEN
        Alm_Escalated[40] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[40] := 0.0;
END_IF;

(* --- Alarm 41: L Chilled Water Supply Temperature Low Warning [deg C] --- *)
IF (rCoolWater_SupplyTemp_degC <= Alm_TripPoint[41]) THEN
    Alm_OnDelayTmr_s[41] := Alm_OnDelayTmr_s[41] + dt_s;
    Alm_OffDelayTmr_s[41] := 0.0;
    IF (Alm_OnDelayTmr_s[41] >= 1.000) AND (NOT Alm_Shelved[41]) THEN
        Alm_Active[41] := TRUE;
        Alm_Latched[41] := TRUE;
        Alm_Acked[41] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 41;
        END_IF;
    END_IF;
ELSIF (rCoolWater_SupplyTemp_degC >= (Alm_TripPoint[41] + Alm_Hysteresis[41])) THEN
    Alm_OffDelayTmr_s[41] := Alm_OffDelayTmr_s[41] + dt_s;
    Alm_OnDelayTmr_s[41] := 0.0;
    IF Alm_OffDelayTmr_s[41] >= 2.000 THEN
        Alm_Active[41] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[41] := 0.0;
    Alm_OffDelayTmr_s[41] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 41 *)
IF Alm_Shelved[41] THEN
    Alm_ShelveTmr_s[41] := MAX(0.0, Alm_ShelveTmr_s[41] - dt_s);
    IF Alm_ShelveTmr_s[41] <= 0.0 THEN
        Alm_Shelved[41] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[41] AND (NOT Alm_Acked[41]) THEN
    Alm_UnackTmr_s[41] := Alm_UnackTmr_s[41] + dt_s;
    IF Alm_UnackTmr_s[41] >= 30.0 THEN
        Alm_Escalated[41] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[41] := 0.0;
END_IF;

(* --- Alarm 42: L Chilled Water Header Pressure Low Warning [bar] --- *)
IF (rWaterPress_Voted_bar <= Alm_TripPoint[42]) THEN
    Alm_OnDelayTmr_s[42] := Alm_OnDelayTmr_s[42] + dt_s;
    Alm_OffDelayTmr_s[42] := 0.0;
    IF (Alm_OnDelayTmr_s[42] >= 0.200) AND (NOT Alm_Shelved[42]) THEN
        Alm_Active[42] := TRUE;
        Alm_Latched[42] := TRUE;
        Alm_Acked[42] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 42;
        END_IF;
    END_IF;
ELSIF (rWaterPress_Voted_bar >= (Alm_TripPoint[42] + Alm_Hysteresis[42])) THEN
    Alm_OffDelayTmr_s[42] := Alm_OffDelayTmr_s[42] + dt_s;
    Alm_OnDelayTmr_s[42] := 0.0;
    IF Alm_OffDelayTmr_s[42] >= 0.500 THEN
        Alm_Active[42] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[42] := 0.0;
    Alm_OffDelayTmr_s[42] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 42 *)
IF Alm_Shelved[42] THEN
    Alm_ShelveTmr_s[42] := MAX(0.0, Alm_ShelveTmr_s[42] - dt_s);
    IF Alm_ShelveTmr_s[42] <= 0.0 THEN
        Alm_Shelved[42] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[42] AND (NOT Alm_Acked[42]) THEN
    Alm_UnackTmr_s[42] := Alm_UnackTmr_s[42] + dt_s;
    IF Alm_UnackTmr_s[42] >= 30.0 THEN
        Alm_Escalated[42] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[42] := 0.0;
END_IF;

(* --- Alarm 43: L Injection Screw Cushion Low Warning [mm] --- *)
IF (rScrew_Position_mm <= Alm_TripPoint[43]) THEN
    Alm_OnDelayTmr_s[43] := Alm_OnDelayTmr_s[43] + dt_s;
    Alm_OffDelayTmr_s[43] := 0.0;
    IF (Alm_OnDelayTmr_s[43] >= 0.100) AND (NOT Alm_Shelved[43]) THEN
        Alm_Active[43] := TRUE;
        Alm_Latched[43] := TRUE;
        Alm_Acked[43] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 43;
        END_IF;
    END_IF;
ELSIF (rScrew_Position_mm >= (Alm_TripPoint[43] + Alm_Hysteresis[43])) THEN
    Alm_OffDelayTmr_s[43] := Alm_OffDelayTmr_s[43] + dt_s;
    Alm_OnDelayTmr_s[43] := 0.0;
    IF Alm_OffDelayTmr_s[43] >= 0.300 THEN
        Alm_Active[43] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[43] := 0.0;
    Alm_OffDelayTmr_s[43] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 43 *)
IF Alm_Shelved[43] THEN
    Alm_ShelveTmr_s[43] := MAX(0.0, Alm_ShelveTmr_s[43] - dt_s);
    IF Alm_ShelveTmr_s[43] <= 0.0 THEN
        Alm_Shelved[43] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[43] AND (NOT Alm_Acked[43]) THEN
    Alm_UnackTmr_s[43] := Alm_UnackTmr_s[43] + dt_s;
    IF Alm_UnackTmr_s[43] >= 30.0 THEN
        Alm_Escalated[43] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[43] := 0.0;
END_IF;

(* --- Alarm 44: L Mold Total Cycle Time Abnormally Fast Warning [s] --- *)
IF (rCycleTimer_s <= Alm_TripPoint[44]) THEN
    Alm_OnDelayTmr_s[44] := Alm_OnDelayTmr_s[44] + dt_s;
    Alm_OffDelayTmr_s[44] := 0.0;
    IF (Alm_OnDelayTmr_s[44] >= 0.500) AND (NOT Alm_Shelved[44]) THEN
        Alm_Active[44] := TRUE;
        Alm_Latched[44] := TRUE;
        Alm_Acked[44] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 44;
        END_IF;
    END_IF;
ELSIF (rCycleTimer_s >= (Alm_TripPoint[44] + Alm_Hysteresis[44])) THEN
    Alm_OffDelayTmr_s[44] := Alm_OffDelayTmr_s[44] + dt_s;
    Alm_OnDelayTmr_s[44] := 0.0;
    IF Alm_OffDelayTmr_s[44] >= 1.000 THEN
        Alm_Active[44] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[44] := 0.0;
    Alm_OffDelayTmr_s[44] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 44 *)
IF Alm_Shelved[44] THEN
    Alm_ShelveTmr_s[44] := MAX(0.0, Alm_ShelveTmr_s[44] - dt_s);
    IF Alm_ShelveTmr_s[44] <= 0.0 THEN
        Alm_Shelved[44] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[44] AND (NOT Alm_Acked[44]) THEN
    Alm_UnackTmr_s[44] := Alm_UnackTmr_s[44] + dt_s;
    IF Alm_UnackTmr_s[44] >= 30.0 THEN
        Alm_Escalated[44] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[44] := 0.0;
END_IF;

(* --- Alarm 45: L Plasticizing Backpressure Low Warning [bar] --- *)
IF (rBackPressure_bar <= Alm_TripPoint[45]) THEN
    Alm_OnDelayTmr_s[45] := Alm_OnDelayTmr_s[45] + dt_s;
    Alm_OffDelayTmr_s[45] := 0.0;
    IF (Alm_OnDelayTmr_s[45] >= 0.100) AND (NOT Alm_Shelved[45]) THEN
        Alm_Active[45] := TRUE;
        Alm_Latched[45] := TRUE;
        Alm_Acked[45] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 45;
        END_IF;
    END_IF;
ELSIF (rBackPressure_bar >= (Alm_TripPoint[45] + Alm_Hysteresis[45])) THEN
    Alm_OffDelayTmr_s[45] := Alm_OffDelayTmr_s[45] + dt_s;
    Alm_OnDelayTmr_s[45] := 0.0;
    IF Alm_OffDelayTmr_s[45] >= 0.300 THEN
        Alm_Active[45] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[45] := 0.0;
    Alm_OffDelayTmr_s[45] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 45 *)
IF Alm_Shelved[45] THEN
    Alm_ShelveTmr_s[45] := MAX(0.0, Alm_ShelveTmr_s[45] - dt_s);
    IF Alm_ShelveTmr_s[45] <= 0.0 THEN
        Alm_Shelved[45] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[45] AND (NOT Alm_Acked[45]) THEN
    Alm_UnackTmr_s[45] := Alm_UnackTmr_s[45] + dt_s;
    IF Alm_UnackTmr_s[45] >= 30.0 THEN
        Alm_Escalated[45] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[45] := 0.0;
END_IF;

(* --- Alarm 46: L Screw Recovery Rotational RPM Low Warning [rpm] --- *)
IF (rScrew_RPM <= Alm_TripPoint[46]) THEN
    Alm_OnDelayTmr_s[46] := Alm_OnDelayTmr_s[46] + dt_s;
    Alm_OffDelayTmr_s[46] := 0.0;
    IF (Alm_OnDelayTmr_s[46] >= 0.100) AND (NOT Alm_Shelved[46]) THEN
        Alm_Active[46] := TRUE;
        Alm_Latched[46] := TRUE;
        Alm_Acked[46] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 46;
        END_IF;
    END_IF;
ELSIF (rScrew_RPM >= (Alm_TripPoint[46] + Alm_Hysteresis[46])) THEN
    Alm_OffDelayTmr_s[46] := Alm_OffDelayTmr_s[46] + dt_s;
    Alm_OnDelayTmr_s[46] := 0.0;
    IF Alm_OffDelayTmr_s[46] >= 0.300 THEN
        Alm_Active[46] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[46] := 0.0;
    Alm_OffDelayTmr_s[46] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 46 *)
IF Alm_Shelved[46] THEN
    Alm_ShelveTmr_s[46] := MAX(0.0, Alm_ShelveTmr_s[46] - dt_s);
    IF Alm_ShelveTmr_s[46] <= 0.0 THEN
        Alm_Shelved[46] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[46] AND (NOT Alm_Acked[46]) THEN
    Alm_UnackTmr_s[46] := Alm_UnackTmr_s[46] + dt_s;
    IF Alm_UnackTmr_s[46] >= 30.0 THEN
        Alm_Escalated[46] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[46] := 0.0;
END_IF;

(* --- Alarm 47: L Take-Out Plate Vacuum Holding Level Warning [bar] --- *)
IF (rRobot_Vacuum_Level_bar <= Alm_TripPoint[47]) THEN
    Alm_OnDelayTmr_s[47] := Alm_OnDelayTmr_s[47] + dt_s;
    Alm_OffDelayTmr_s[47] := 0.0;
    IF (Alm_OnDelayTmr_s[47] >= 0.100) AND (NOT Alm_Shelved[47]) THEN
        Alm_Active[47] := TRUE;
        Alm_Latched[47] := TRUE;
        Alm_Acked[47] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 47;
        END_IF;
    END_IF;
ELSIF (rRobot_Vacuum_Level_bar >= (Alm_TripPoint[47] + Alm_Hysteresis[47])) THEN
    Alm_OffDelayTmr_s[47] := Alm_OffDelayTmr_s[47] + dt_s;
    Alm_OnDelayTmr_s[47] := 0.0;
    IF Alm_OffDelayTmr_s[47] >= 0.200 THEN
        Alm_Active[47] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[47] := 0.0;
    Alm_OffDelayTmr_s[47] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 47 *)
IF Alm_Shelved[47] THEN
    Alm_ShelveTmr_s[47] := MAX(0.0, Alm_ShelveTmr_s[47] - dt_s);
    IF Alm_ShelveTmr_s[47] <= 0.0 THEN
        Alm_Shelved[47] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[47] AND (NOT Alm_Acked[47]) THEN
    Alm_UnackTmr_s[47] := Alm_UnackTmr_s[47] + dt_s;
    IF Alm_UnackTmr_s[47] >= 30.0 THEN
        Alm_Escalated[47] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[47] := 0.0;
END_IF;

(* --- Alarm 48: L Dynamic Estimated Preform Weight Low Warning [g] --- *)
IF (rEstimated_PreformWeight_g <= Alm_TripPoint[48]) THEN
    Alm_OnDelayTmr_s[48] := Alm_OnDelayTmr_s[48] + dt_s;
    Alm_OffDelayTmr_s[48] := 0.0;
    IF (Alm_OnDelayTmr_s[48] >= 0.200) AND (NOT Alm_Shelved[48]) THEN
        Alm_Active[48] := TRUE;
        Alm_Latched[48] := TRUE;
        Alm_Acked[48] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 48;
        END_IF;
    END_IF;
ELSIF (rEstimated_PreformWeight_g >= (Alm_TripPoint[48] + Alm_Hysteresis[48])) THEN
    Alm_OffDelayTmr_s[48] := Alm_OffDelayTmr_s[48] + dt_s;
    Alm_OnDelayTmr_s[48] := 0.0;
    IF Alm_OffDelayTmr_s[48] >= 0.500 THEN
        Alm_Active[48] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[48] := 0.0;
    Alm_OffDelayTmr_s[48] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 48 *)
IF Alm_Shelved[48] THEN
    Alm_ShelveTmr_s[48] := MAX(0.0, Alm_ShelveTmr_s[48] - dt_s);
    IF Alm_ShelveTmr_s[48] <= 0.0 THEN
        Alm_Shelved[48] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[48] AND (NOT Alm_Acked[48]) THEN
    Alm_UnackTmr_s[48] := Alm_UnackTmr_s[48] + dt_s;
    IF Alm_UnackTmr_s[48] >= 30.0 THEN
        Alm_Escalated[48] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[48] := 0.0;
END_IF;

(* --- Alarm 49: LL Cavity Melt Under-Pressure Short Shot Trip [bar] --- *)
IF (rCavPress_Voted_bar <= Alm_TripPoint[49]) THEN
    Alm_OnDelayTmr_s[49] := Alm_OnDelayTmr_s[49] + dt_s;
    Alm_OffDelayTmr_s[49] := 0.0;
    IF (Alm_OnDelayTmr_s[49] >= 0.020) AND (NOT Alm_Shelved[49]) THEN
        Alm_Active[49] := TRUE;
        Alm_Latched[49] := TRUE;
        Alm_Acked[49] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 49;
        END_IF;
    END_IF;
ELSIF (rCavPress_Voted_bar >= (Alm_TripPoint[49] + Alm_Hysteresis[49])) THEN
    Alm_OffDelayTmr_s[49] := Alm_OffDelayTmr_s[49] + dt_s;
    Alm_OnDelayTmr_s[49] := 0.0;
    IF Alm_OffDelayTmr_s[49] >= 0.100 THEN
        Alm_Active[49] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[49] := 0.0;
    Alm_OffDelayTmr_s[49] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 49 *)
IF Alm_Shelved[49] THEN
    Alm_ShelveTmr_s[49] := MAX(0.0, Alm_ShelveTmr_s[49] - dt_s);
    IF Alm_ShelveTmr_s[49] <= 0.0 THEN
        Alm_Shelved[49] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[49] AND (NOT Alm_Acked[49]) THEN
    Alm_UnackTmr_s[49] := Alm_UnackTmr_s[49] + dt_s;
    IF Alm_UnackTmr_s[49] >= 30.0 THEN
        Alm_Escalated[49] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[49] := 0.0;
END_IF;

(* --- Alarm 50: LL Injection Hydraulic Line Under-Pressure Trip [bar] --- *)
IF (rInjPress_Voted_bar <= Alm_TripPoint[50]) THEN
    Alm_OnDelayTmr_s[50] := Alm_OnDelayTmr_s[50] + dt_s;
    Alm_OffDelayTmr_s[50] := 0.0;
    IF (Alm_OnDelayTmr_s[50] >= 0.020) AND (NOT Alm_Shelved[50]) THEN
        Alm_Active[50] := TRUE;
        Alm_Latched[50] := TRUE;
        Alm_Acked[50] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 50;
        END_IF;
    END_IF;
ELSIF (rInjPress_Voted_bar >= (Alm_TripPoint[50] + Alm_Hysteresis[50])) THEN
    Alm_OffDelayTmr_s[50] := Alm_OffDelayTmr_s[50] + dt_s;
    Alm_OnDelayTmr_s[50] := 0.0;
    IF Alm_OffDelayTmr_s[50] >= 0.100 THEN
        Alm_Active[50] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[50] := 0.0;
    Alm_OffDelayTmr_s[50] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 50 *)
IF Alm_Shelved[50] THEN
    Alm_ShelveTmr_s[50] := MAX(0.0, Alm_ShelveTmr_s[50] - dt_s);
    IF Alm_ShelveTmr_s[50] <= 0.0 THEN
        Alm_Shelved[50] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[50] AND (NOT Alm_Acked[50]) THEN
    Alm_UnackTmr_s[50] := Alm_UnackTmr_s[50] + dt_s;
    IF Alm_UnackTmr_s[50] >= 30.0 THEN
        Alm_Escalated[50] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[50] := 0.0;
END_IF;

(* --- Alarm 51: LL Clamping Tonnage Loss of Lockup Trip [kN] --- *)
IF (rClamp_Tonnage_kN <= Alm_TripPoint[51]) THEN
    Alm_OnDelayTmr_s[51] := Alm_OnDelayTmr_s[51] + dt_s;
    Alm_OffDelayTmr_s[51] := 0.0;
    IF (Alm_OnDelayTmr_s[51] >= 0.050) AND (NOT Alm_Shelved[51]) THEN
        Alm_Active[51] := TRUE;
        Alm_Latched[51] := TRUE;
        Alm_Acked[51] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 51;
        END_IF;
    END_IF;
ELSIF (rClamp_Tonnage_kN >= (Alm_TripPoint[51] + Alm_Hysteresis[51])) THEN
    Alm_OffDelayTmr_s[51] := Alm_OffDelayTmr_s[51] + dt_s;
    Alm_OnDelayTmr_s[51] := 0.0;
    IF Alm_OffDelayTmr_s[51] >= 0.200 THEN
        Alm_Active[51] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[51] := 0.0;
    Alm_OffDelayTmr_s[51] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 51 *)
IF Alm_Shelved[51] THEN
    Alm_ShelveTmr_s[51] := MAX(0.0, Alm_ShelveTmr_s[51] - dt_s);
    IF Alm_ShelveTmr_s[51] <= 0.0 THEN
        Alm_Shelved[51] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[51] AND (NOT Alm_Acked[51]) THEN
    Alm_UnackTmr_s[51] := Alm_UnackTmr_s[51] + dt_s;
    IF Alm_UnackTmr_s[51] >= 30.0 THEN
        Alm_Escalated[51] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[51] := 0.0;
END_IF;

(* --- Alarm 52: LL Extruder Barrel Zone 1 Under-Temp Cold Screw Lock [deg C] --- *)
IF (rMelt_Temp_BarrelZone1_degC <= Alm_TripPoint[52]) THEN
    Alm_OnDelayTmr_s[52] := Alm_OnDelayTmr_s[52] + dt_s;
    Alm_OffDelayTmr_s[52] := 0.0;
    IF (Alm_OnDelayTmr_s[52] >= 0.500) AND (NOT Alm_Shelved[52]) THEN
        Alm_Active[52] := TRUE;
        Alm_Latched[52] := TRUE;
        Alm_Acked[52] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 52;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone1_degC >= (Alm_TripPoint[52] + Alm_Hysteresis[52])) THEN
    Alm_OffDelayTmr_s[52] := Alm_OffDelayTmr_s[52] + dt_s;
    Alm_OnDelayTmr_s[52] := 0.0;
    IF Alm_OffDelayTmr_s[52] >= 1.000 THEN
        Alm_Active[52] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[52] := 0.0;
    Alm_OffDelayTmr_s[52] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 52 *)
IF Alm_Shelved[52] THEN
    Alm_ShelveTmr_s[52] := MAX(0.0, Alm_ShelveTmr_s[52] - dt_s);
    IF Alm_ShelveTmr_s[52] <= 0.0 THEN
        Alm_Shelved[52] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[52] AND (NOT Alm_Acked[52]) THEN
    Alm_UnackTmr_s[52] := Alm_UnackTmr_s[52] + dt_s;
    IF Alm_UnackTmr_s[52] >= 30.0 THEN
        Alm_Escalated[52] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[52] := 0.0;
END_IF;

(* --- Alarm 53: LL Extruder Barrel Zone 2 Under-Temp Cold Screw Lock [deg C] --- *)
IF (rMelt_Temp_BarrelZone2_degC <= Alm_TripPoint[53]) THEN
    Alm_OnDelayTmr_s[53] := Alm_OnDelayTmr_s[53] + dt_s;
    Alm_OffDelayTmr_s[53] := 0.0;
    IF (Alm_OnDelayTmr_s[53] >= 0.500) AND (NOT Alm_Shelved[53]) THEN
        Alm_Active[53] := TRUE;
        Alm_Latched[53] := TRUE;
        Alm_Acked[53] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 53;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone2_degC >= (Alm_TripPoint[53] + Alm_Hysteresis[53])) THEN
    Alm_OffDelayTmr_s[53] := Alm_OffDelayTmr_s[53] + dt_s;
    Alm_OnDelayTmr_s[53] := 0.0;
    IF Alm_OffDelayTmr_s[53] >= 1.000 THEN
        Alm_Active[53] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[53] := 0.0;
    Alm_OffDelayTmr_s[53] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 53 *)
IF Alm_Shelved[53] THEN
    Alm_ShelveTmr_s[53] := MAX(0.0, Alm_ShelveTmr_s[53] - dt_s);
    IF Alm_ShelveTmr_s[53] <= 0.0 THEN
        Alm_Shelved[53] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[53] AND (NOT Alm_Acked[53]) THEN
    Alm_UnackTmr_s[53] := Alm_UnackTmr_s[53] + dt_s;
    IF Alm_UnackTmr_s[53] >= 30.0 THEN
        Alm_Escalated[53] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[53] := 0.0;
END_IF;

(* --- Alarm 54: LL Extruder Barrel Zone 3 Under-Temp Cold Screw Lock [deg C] --- *)
IF (rMelt_Temp_BarrelZone3_degC <= Alm_TripPoint[54]) THEN
    Alm_OnDelayTmr_s[54] := Alm_OnDelayTmr_s[54] + dt_s;
    Alm_OffDelayTmr_s[54] := 0.0;
    IF (Alm_OnDelayTmr_s[54] >= 0.500) AND (NOT Alm_Shelved[54]) THEN
        Alm_Active[54] := TRUE;
        Alm_Latched[54] := TRUE;
        Alm_Acked[54] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 54;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_BarrelZone3_degC >= (Alm_TripPoint[54] + Alm_Hysteresis[54])) THEN
    Alm_OffDelayTmr_s[54] := Alm_OffDelayTmr_s[54] + dt_s;
    Alm_OnDelayTmr_s[54] := 0.0;
    IF Alm_OffDelayTmr_s[54] >= 1.000 THEN
        Alm_Active[54] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[54] := 0.0;
    Alm_OffDelayTmr_s[54] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 54 *)
IF Alm_Shelved[54] THEN
    Alm_ShelveTmr_s[54] := MAX(0.0, Alm_ShelveTmr_s[54] - dt_s);
    IF Alm_ShelveTmr_s[54] <= 0.0 THEN
        Alm_Shelved[54] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[54] AND (NOT Alm_Acked[54]) THEN
    Alm_UnackTmr_s[54] := Alm_UnackTmr_s[54] + dt_s;
    IF Alm_UnackTmr_s[54] >= 30.0 THEN
        Alm_Escalated[54] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[54] := 0.0;
END_IF;

(* --- Alarm 55: LL Machine Nozzle Tip Gate Freeze Hazard Trip [deg C] --- *)
IF (rMelt_Temp_Nozzle_degC <= Alm_TripPoint[55]) THEN
    Alm_OnDelayTmr_s[55] := Alm_OnDelayTmr_s[55] + dt_s;
    Alm_OffDelayTmr_s[55] := 0.0;
    IF (Alm_OnDelayTmr_s[55] >= 0.500) AND (NOT Alm_Shelved[55]) THEN
        Alm_Active[55] := TRUE;
        Alm_Latched[55] := TRUE;
        Alm_Acked[55] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 55;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Nozzle_degC >= (Alm_TripPoint[55] + Alm_Hysteresis[55])) THEN
    Alm_OffDelayTmr_s[55] := Alm_OffDelayTmr_s[55] + dt_s;
    Alm_OnDelayTmr_s[55] := 0.0;
    IF Alm_OffDelayTmr_s[55] >= 1.000 THEN
        Alm_Active[55] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[55] := 0.0;
    Alm_OffDelayTmr_s[55] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 55 *)
IF Alm_Shelved[55] THEN
    Alm_ShelveTmr_s[55] := MAX(0.0, Alm_ShelveTmr_s[55] - dt_s);
    IF Alm_ShelveTmr_s[55] <= 0.0 THEN
        Alm_Shelved[55] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[55] AND (NOT Alm_Acked[55]) THEN
    Alm_UnackTmr_s[55] := Alm_UnackTmr_s[55] + dt_s;
    IF Alm_UnackTmr_s[55] >= 30.0 THEN
        Alm_Escalated[55] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[55] := 0.0;
END_IF;

(* --- Alarm 56: LL Central Manifold Thermal Deficit Trip [deg C] --- *)
IF (rMelt_Temp_Manifold_degC <= Alm_TripPoint[56]) THEN
    Alm_OnDelayTmr_s[56] := Alm_OnDelayTmr_s[56] + dt_s;
    Alm_OffDelayTmr_s[56] := 0.0;
    IF (Alm_OnDelayTmr_s[56] >= 0.500) AND (NOT Alm_Shelved[56]) THEN
        Alm_Active[56] := TRUE;
        Alm_Latched[56] := TRUE;
        Alm_Acked[56] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 56;
        END_IF;
    END_IF;
ELSIF (rMelt_Temp_Manifold_degC >= (Alm_TripPoint[56] + Alm_Hysteresis[56])) THEN
    Alm_OffDelayTmr_s[56] := Alm_OffDelayTmr_s[56] + dt_s;
    Alm_OnDelayTmr_s[56] := 0.0;
    IF Alm_OffDelayTmr_s[56] >= 1.000 THEN
        Alm_Active[56] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[56] := 0.0;
    Alm_OffDelayTmr_s[56] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 56 *)
IF Alm_Shelved[56] THEN
    Alm_ShelveTmr_s[56] := MAX(0.0, Alm_ShelveTmr_s[56] - dt_s);
    IF Alm_ShelveTmr_s[56] <= 0.0 THEN
        Alm_Shelved[56] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[56] AND (NOT Alm_Acked[56]) THEN
    Alm_UnackTmr_s[56] := Alm_UnackTmr_s[56] + dt_s;
    IF Alm_UnackTmr_s[56] >= 30.0 THEN
        Alm_Escalated[56] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[56] := 0.0;
END_IF;

(* --- Alarm 57: LL Mold Chilled Water Complete Loss of Flow [L/min] --- *)
IF (rCoolWater_FlowRate_Lpm <= Alm_TripPoint[57]) THEN
    Alm_OnDelayTmr_s[57] := Alm_OnDelayTmr_s[57] + dt_s;
    Alm_OffDelayTmr_s[57] := 0.0;
    IF (Alm_OnDelayTmr_s[57] >= 0.200) AND (NOT Alm_Shelved[57]) THEN
        Alm_Active[57] := TRUE;
        Alm_Latched[57] := TRUE;
        Alm_Acked[57] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 57;
        END_IF;
    END_IF;
ELSIF (rCoolWater_FlowRate_Lpm >= (Alm_TripPoint[57] + Alm_Hysteresis[57])) THEN
    Alm_OffDelayTmr_s[57] := Alm_OffDelayTmr_s[57] + dt_s;
    Alm_OnDelayTmr_s[57] := 0.0;
    IF Alm_OffDelayTmr_s[57] >= 0.500 THEN
        Alm_Active[57] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[57] := 0.0;
    Alm_OffDelayTmr_s[57] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 57 *)
IF Alm_Shelved[57] THEN
    Alm_ShelveTmr_s[57] := MAX(0.0, Alm_ShelveTmr_s[57] - dt_s);
    IF Alm_ShelveTmr_s[57] <= 0.0 THEN
        Alm_Shelved[57] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[57] AND (NOT Alm_Acked[57]) THEN
    Alm_UnackTmr_s[57] := Alm_UnackTmr_s[57] + dt_s;
    IF Alm_UnackTmr_s[57] >= 30.0 THEN
        Alm_Escalated[57] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[57] := 0.0;
END_IF;

(* --- Alarm 58: LL Chilled Water Supply Freezing Hazard [deg C] --- *)
IF (rCoolWater_SupplyTemp_degC <= Alm_TripPoint[58]) THEN
    Alm_OnDelayTmr_s[58] := Alm_OnDelayTmr_s[58] + dt_s;
    Alm_OffDelayTmr_s[58] := 0.0;
    IF (Alm_OnDelayTmr_s[58] >= 0.500) AND (NOT Alm_Shelved[58]) THEN
        Alm_Active[58] := TRUE;
        Alm_Latched[58] := TRUE;
        Alm_Acked[58] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 58;
        END_IF;
    END_IF;
ELSIF (rCoolWater_SupplyTemp_degC >= (Alm_TripPoint[58] + Alm_Hysteresis[58])) THEN
    Alm_OffDelayTmr_s[58] := Alm_OffDelayTmr_s[58] + dt_s;
    Alm_OnDelayTmr_s[58] := 0.0;
    IF Alm_OffDelayTmr_s[58] >= 1.000 THEN
        Alm_Active[58] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[58] := 0.0;
    Alm_OffDelayTmr_s[58] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 58 *)
IF Alm_Shelved[58] THEN
    Alm_ShelveTmr_s[58] := MAX(0.0, Alm_ShelveTmr_s[58] - dt_s);
    IF Alm_ShelveTmr_s[58] <= 0.0 THEN
        Alm_Shelved[58] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[58] AND (NOT Alm_Acked[58]) THEN
    Alm_UnackTmr_s[58] := Alm_UnackTmr_s[58] + dt_s;
    IF Alm_UnackTmr_s[58] >= 30.0 THEN
        Alm_Escalated[58] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[58] := 0.0;
END_IF;

(* --- Alarm 59: LL Chilled Water Header Complete Depressurization [bar] --- *)
IF (rWaterPress_Voted_bar <= Alm_TripPoint[59]) THEN
    Alm_OnDelayTmr_s[59] := Alm_OnDelayTmr_s[59] + dt_s;
    Alm_OffDelayTmr_s[59] := 0.0;
    IF (Alm_OnDelayTmr_s[59] >= 0.100) AND (NOT Alm_Shelved[59]) THEN
        Alm_Active[59] := TRUE;
        Alm_Latched[59] := TRUE;
        Alm_Acked[59] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 59;
        END_IF;
    END_IF;
ELSIF (rWaterPress_Voted_bar >= (Alm_TripPoint[59] + Alm_Hysteresis[59])) THEN
    Alm_OffDelayTmr_s[59] := Alm_OffDelayTmr_s[59] + dt_s;
    Alm_OnDelayTmr_s[59] := 0.0;
    IF Alm_OffDelayTmr_s[59] >= 0.500 THEN
        Alm_Active[59] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[59] := 0.0;
    Alm_OffDelayTmr_s[59] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 59 *)
IF Alm_Shelved[59] THEN
    Alm_ShelveTmr_s[59] := MAX(0.0, Alm_ShelveTmr_s[59] - dt_s);
    IF Alm_ShelveTmr_s[59] <= 0.0 THEN
        Alm_Shelved[59] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[59] AND (NOT Alm_Acked[59]) THEN
    Alm_UnackTmr_s[59] := Alm_UnackTmr_s[59] + dt_s;
    IF Alm_UnackTmr_s[59] >= 30.0 THEN
        Alm_Escalated[59] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[59] := 0.0;
END_IF;

(* --- Alarm 60: LL Injection Screw Cushion Zero Bottom-Out Hazard [mm] --- *)
IF (rScrew_Position_mm <= Alm_TripPoint[60]) THEN
    Alm_OnDelayTmr_s[60] := Alm_OnDelayTmr_s[60] + dt_s;
    Alm_OffDelayTmr_s[60] := 0.0;
    IF (Alm_OnDelayTmr_s[60] >= 0.020) AND (NOT Alm_Shelved[60]) THEN
        Alm_Active[60] := TRUE;
        Alm_Latched[60] := TRUE;
        Alm_Acked[60] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 60;
        END_IF;
    END_IF;
ELSIF (rScrew_Position_mm >= (Alm_TripPoint[60] + Alm_Hysteresis[60])) THEN
    Alm_OffDelayTmr_s[60] := Alm_OffDelayTmr_s[60] + dt_s;
    Alm_OnDelayTmr_s[60] := 0.0;
    IF Alm_OffDelayTmr_s[60] >= 0.100 THEN
        Alm_Active[60] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[60] := 0.0;
    Alm_OffDelayTmr_s[60] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 60 *)
IF Alm_Shelved[60] THEN
    Alm_ShelveTmr_s[60] := MAX(0.0, Alm_ShelveTmr_s[60] - dt_s);
    IF Alm_ShelveTmr_s[60] <= 0.0 THEN
        Alm_Shelved[60] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[60] AND (NOT Alm_Acked[60]) THEN
    Alm_UnackTmr_s[60] := Alm_UnackTmr_s[60] + dt_s;
    IF Alm_UnackTmr_s[60] >= 30.0 THEN
        Alm_Escalated[60] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[60] := 0.0;
END_IF;

(* --- Alarm 61: LL Take-Out Robot Vacuum Drop Part Loss In Mold [bar] --- *)
IF (rRobot_Vacuum_Level_bar <= Alm_TripPoint[61]) THEN
    Alm_OnDelayTmr_s[61] := Alm_OnDelayTmr_s[61] + dt_s;
    Alm_OffDelayTmr_s[61] := 0.0;
    IF (Alm_OnDelayTmr_s[61] >= 0.050) AND (NOT Alm_Shelved[61]) THEN
        Alm_Active[61] := TRUE;
        Alm_Latched[61] := TRUE;
        Alm_Acked[61] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 61;
        END_IF;
    END_IF;
ELSIF (rRobot_Vacuum_Level_bar >= (Alm_TripPoint[61] + Alm_Hysteresis[61])) THEN
    Alm_OffDelayTmr_s[61] := Alm_OffDelayTmr_s[61] + dt_s;
    Alm_OnDelayTmr_s[61] := 0.0;
    IF Alm_OffDelayTmr_s[61] >= 0.100 THEN
        Alm_Active[61] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[61] := 0.0;
    Alm_OffDelayTmr_s[61] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 61 *)
IF Alm_Shelved[61] THEN
    Alm_ShelveTmr_s[61] := MAX(0.0, Alm_ShelveTmr_s[61] - dt_s);
    IF Alm_ShelveTmr_s[61] <= 0.0 THEN
        Alm_Shelved[61] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[61] AND (NOT Alm_Acked[61]) THEN
    Alm_UnackTmr_s[61] := Alm_UnackTmr_s[61] + dt_s;
    IF Alm_UnackTmr_s[61] >= 30.0 THEN
        Alm_Escalated[61] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[61] := 0.0;
END_IF;

(* --- Alarm 62: LL Post-Mold Cool-Jet Internal Blowpin Depressurization [bar] --- *)
IF (rCoolJet_AirPress_bar <= Alm_TripPoint[62]) THEN
    Alm_OnDelayTmr_s[62] := Alm_OnDelayTmr_s[62] + dt_s;
    Alm_OffDelayTmr_s[62] := 0.0;
    IF (Alm_OnDelayTmr_s[62] >= 0.100) AND (NOT Alm_Shelved[62]) THEN
        Alm_Active[62] := TRUE;
        Alm_Latched[62] := TRUE;
        Alm_Acked[62] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 62;
        END_IF;
    END_IF;
ELSIF (rCoolJet_AirPress_bar >= (Alm_TripPoint[62] + Alm_Hysteresis[62])) THEN
    Alm_OffDelayTmr_s[62] := Alm_OffDelayTmr_s[62] + dt_s;
    Alm_OnDelayTmr_s[62] := 0.0;
    IF Alm_OffDelayTmr_s[62] >= 0.300 THEN
        Alm_Active[62] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[62] := 0.0;
    Alm_OffDelayTmr_s[62] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 62 *)
IF Alm_Shelved[62] THEN
    Alm_ShelveTmr_s[62] := MAX(0.0, Alm_ShelveTmr_s[62] - dt_s);
    IF Alm_ShelveTmr_s[62] <= 0.0 THEN
        Alm_Shelved[62] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[62] AND (NOT Alm_Acked[62]) THEN
    Alm_UnackTmr_s[62] := Alm_UnackTmr_s[62] + dt_s;
    IF Alm_UnackTmr_s[62] >= 30.0 THEN
        Alm_Escalated[62] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[62] := 0.0;
END_IF;

(* --- Alarm 63: LL Moving Platen Safety Window Demold Discordance Trip --- *)
IF (bSafety_Robot_Interference_Fault) THEN
    Alm_OnDelayTmr_s[63] := Alm_OnDelayTmr_s[63] + dt_s;
    IF Alm_OnDelayTmr_s[63] >= 0.010 THEN
        Alm_Active[63] := TRUE;
        Alm_Latched[63] := TRUE;
        Alm_Acked[63] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 63;
        END_IF;
    END_IF;
ELSE
    Alm_Active[63] := FALSE;
    Alm_OnDelayTmr_s[63] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 63 *)
IF Alm_Shelved[63] THEN
    Alm_ShelveTmr_s[63] := MAX(0.0, Alm_ShelveTmr_s[63] - dt_s);
    IF Alm_ShelveTmr_s[63] <= 0.0 THEN
        Alm_Shelved[63] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[63] AND (NOT Alm_Acked[63]) THEN
    Alm_UnackTmr_s[63] := Alm_UnackTmr_s[63] + dt_s;
    IF Alm_UnackTmr_s[63] >= 30.0 THEN
        Alm_Escalated[63] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[63] := 0.0;
END_IF;

(* --- Alarm 64: LL Hydraulic / Servo Dump Valve Safe Position Disagree Trip --- *)
IF (bSafety_DumpValve_Fault) THEN
    Alm_OnDelayTmr_s[64] := Alm_OnDelayTmr_s[64] + dt_s;
    IF Alm_OnDelayTmr_s[64] >= 0.010 THEN
        Alm_Active[64] := TRUE;
        Alm_Latched[64] := TRUE;
        Alm_Acked[64] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 64;
        END_IF;
    END_IF;
ELSE
    Alm_Active[64] := FALSE;
    Alm_OnDelayTmr_s[64] := 0.0;
END_IF;
(* Shelving & Escalation Timers for Alarm 64 *)
IF Alm_Shelved[64] THEN
    Alm_ShelveTmr_s[64] := MAX(0.0, Alm_ShelveTmr_s[64] - dt_s);
    IF Alm_ShelveTmr_s[64] <= 0.0 THEN
        Alm_Shelved[64] := FALSE;
    END_IF;
END_IF;
IF Alm_Active[64] AND (NOT Alm_Acked[64]) THEN
    Alm_UnackTmr_s[64] := Alm_UnackTmr_s[64] + dt_s;
    IF Alm_UnackTmr_s[64] >= 30.0 THEN
        Alm_Escalated[64] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)
    END_IF;
ELSE
    Alm_UnackTmr_s[64] := 0.0;
END_IF;

(* Global Alarm Status Aggregation *)
bAlarm_AnyActive := FALSE;
IF Alm_Active[1] OR Alm_Latched[1] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[2] OR Alm_Latched[2] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[3] OR Alm_Latched[3] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[4] OR Alm_Latched[4] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[5] OR Alm_Latched[5] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[6] OR Alm_Latched[6] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[7] OR Alm_Latched[7] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[8] OR Alm_Latched[8] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[9] OR Alm_Latched[9] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[10] OR Alm_Latched[10] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[11] OR Alm_Latched[11] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[12] OR Alm_Latched[12] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[13] OR Alm_Latched[13] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[14] OR Alm_Latched[14] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[15] OR Alm_Latched[15] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[16] OR Alm_Latched[16] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[17] OR Alm_Latched[17] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[18] OR Alm_Latched[18] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[19] OR Alm_Latched[19] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[20] OR Alm_Latched[20] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[21] OR Alm_Latched[21] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[22] OR Alm_Latched[22] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[23] OR Alm_Latched[23] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[24] OR Alm_Latched[24] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[25] OR Alm_Latched[25] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[26] OR Alm_Latched[26] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[27] OR Alm_Latched[27] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[28] OR Alm_Latched[28] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[29] OR Alm_Latched[29] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[30] OR Alm_Latched[30] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[31] OR Alm_Latched[31] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[32] OR Alm_Latched[32] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[33] OR Alm_Latched[33] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[34] OR Alm_Latched[34] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[35] OR Alm_Latched[35] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[36] OR Alm_Latched[36] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[37] OR Alm_Latched[37] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[38] OR Alm_Latched[38] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[39] OR Alm_Latched[39] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[40] OR Alm_Latched[40] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[41] OR Alm_Latched[41] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[42] OR Alm_Latched[42] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[43] OR Alm_Latched[43] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[44] OR Alm_Latched[44] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[45] OR Alm_Latched[45] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[46] OR Alm_Latched[46] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[47] OR Alm_Latched[47] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[48] OR Alm_Latched[48] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[49] OR Alm_Latched[49] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[50] OR Alm_Latched[50] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[51] OR Alm_Latched[51] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[52] OR Alm_Latched[52] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[53] OR Alm_Latched[53] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[54] OR Alm_Latched[54] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[55] OR Alm_Latched[55] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[56] OR Alm_Latched[56] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[57] OR Alm_Latched[57] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[58] OR Alm_Latched[58] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[59] OR Alm_Latched[59] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[60] OR Alm_Latched[60] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[61] OR Alm_Latched[61] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[62] OR Alm_Latched[62] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[63] OR Alm_Latched[63] THEN bAlarm_AnyActive := TRUE; END_IF;
IF Alm_Active[64] OR Alm_Latched[64] THEN bAlarm_AnyActive := TRUE; END_IF;

(* =================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* =================================================================================================== *)
(* SIF 1: Dual-Channel Safety Gate Cross-Monitoring with Deterministic Discrepancy Timer *)
IF bSafety_Gate_Closed_ChA <> bSafety_Gate_Closed_ChB THEN
    rSafety_Gate_DiscTmr_s := rSafety_Gate_DiscTmr_s + dt_s;
    IF rSafety_Gate_DiscTmr_s >= 0.200 THEN
        bSafety_Gate_Discrepancy_Trip := TRUE;
        Alm_Active[16] := TRUE;
    END_IF;
ELSE
    rSafety_Gate_DiscTmr_s := 0.0;
END_IF;

(* SIF 2: Hydraulic / Servo Safety Dump Valve Position Feedback Monitoring *)
IF bSafety_SafeTorqueOff_Active AND bSafety_DumpValve_Mon THEN
    bSafety_DumpValve_Fault := TRUE;
    Alm_Active[64] := TRUE;
ELSIF (NOT bSafety_SafeTorqueOff_Active) AND (NOT bSafety_DumpValve_Mon) THEN
    bSafety_DumpValve_Fault := FALSE;
END_IF;

(* SIF 3: Robot Take-Out Mold Entry Interference Envelope Interlock *)
IF (rRobotY_Voted_mm > 10.0) AND (NOT bSafety_Platen_In_Demold_Window) THEN
    bSafety_Robot_Interference_Fault := TRUE;
    Alm_Active[63] := TRUE;
    bSafety_SafeTorqueOff_Active := TRUE;
END_IF;

(* SIF 4: Moving Platen Clamp Closing Robot Clearance Verification *)
IF (rClamp_ServoVelocityCmd_mps > 0.0) AND (rRobotY_Voted_mm > 5.0) THEN
    rClamp_ServoVelocityCmd_mps := 0.0;
    bSafety_Robot_Interference_Fault := TRUE;
    Alm_Active[63] := TRUE;
END_IF;

(* Master Safety Interlock Synthesis *)
bSafety_Interlock_Ok := (NOT bSafety_Gate_Discrepancy_Trip) AND
                        bSafety_EStop_Ok AND
                        (NOT bSafety_DumpValve_Fault) AND
                        (NOT bSafety_Robot_Interference_Fault) AND
                        bSafety_Gate_Closed_ChA AND
                        bSafety_Gate_Closed_ChB;

bAlarm_CriticalEStop := (NOT bSafety_Interlock_Ok) OR
                        Alm_Active[1] OR Alm_Active[2] OR Alm_Active[3] OR
                        Alm_Active[9] OR Alm_Active[10] OR Alm_Active[15] OR
                        Alm_Active[16] OR Alm_Active[49] OR Alm_Active[51] OR
                        Alm_Active[63] OR Alm_Active[64];

(* =================================================================================================== *)
(* PHASE 7: ROLLING 50-SHOT STATISTICAL PROCESS CONTROL (SPC Cp / Cpk) BUFFERS & TELEMETRY REGISTERS   *)
(* =================================================================================================== *)
(* Step 7.1: Update 50-Shot Rolling Circular History Buffers on Shot Completion *)
IF (iInjectionSubState = 7) AND (rRobotY_Voted_mm <= 50.0) AND (rCycleTimer_s >= 5.0) THEN
    SPC_Buf_PeakCavPress[iSPC_Head] := rMeasured_PeakCavPress_bar;
    SPC_Buf_Cushion[iSPC_Head]      := rMeasured_Cushion_mm;
    SPC_Buf_CycleTime[iSPC_Head]    := rMeasured_CycleTime_s;
    SPC_Buf_PreformTemp[iSPC_Head]  := aVec_X[6];
    SPC_Buf_PartWeight[iSPC_Head]   := rEstimated_PreformWeight_g;
    iSPC_Head := (iSPC_Head MOD 50) + 1;
    IF iShotCounter >= 50 THEN bSPC_Buffer_Full := TRUE; END_IF;
END_IF;

(* Step 7.2: Rolling Statistical Sample Mean Computation across 50 Shots *)
rTempVar := 0.0;
FOR i := 1 TO 50 DO rTempVar := rTempVar + SPC_Buf_PeakCavPress[i]; END_FOR;
rSPC_Mean_PeakCavPress := rTempVar / 50.0;

rTempVar := 0.0;
FOR i := 1 TO 50 DO rTempVar := rTempVar + SPC_Buf_Cushion[i]; END_FOR;
rSPC_Mean_Cushion := rTempVar / 50.0;

rTempVar := 0.0;
FOR i := 1 TO 50 DO rTempVar := rTempVar + SPC_Buf_CycleTime[i]; END_FOR;
rSPC_Mean_CycleTime := rTempVar / 50.0;

(* Step 7.3: Sample Variance and Standard Deviation (Newton-Raphson SQRT) *)
rSumDiffSq := 0.0;
FOR i := 1 TO 50 DO
    rTempVar := SPC_Buf_PeakCavPress[i] - rSPC_Mean_PeakCavPress;
    rSumDiffSq := rSumDiffSq + (rTempVar * rTempVar);
END_FOR;
rSPC_StdDev_PeakCavPress := SQRT((rSumDiffSq / 49.0) + 0.0001);

rSumDiffSq := 0.0;
FOR i := 1 TO 50 DO
    rTempVar := SPC_Buf_Cushion[i] - rSPC_Mean_Cushion;
    rSumDiffSq := rSumDiffSq + (rTempVar * rTempVar);
END_FOR;
rSPC_StdDev_Cushion := SQRT((rSumDiffSq / 49.0) + 0.00001);

rSumDiffSq := 0.0;
FOR i := 1 TO 50 DO
    rTempVar := SPC_Buf_CycleTime[i] - rSPC_Mean_CycleTime;
    rSumDiffSq := rSumDiffSq + (rTempVar * rTempVar);
END_FOR;
rSPC_StdDev_CycleTime := SQRT((rSumDiffSq / 49.0) + 0.000001);

(* Step 7.4: Quality Capability Metric Cpk Evaluation (USL / LSL) *)
(* Peak Cavity Pressure: USL=720.0 bar, LSL=520.0 bar *)
IF rSPC_StdDev_PeakCavPress > 0.05 THEN
    rTempVar := (720.0 - rSPC_Mean_PeakCavPress) / (3.0 * rSPC_StdDev_PeakCavPress);
    rSPC_Cpk_PeakCavPress := MIN(rTempVar, (rSPC_Mean_PeakCavPress - 520.0) / (3.0 * rSPC_StdDev_PeakCavPress));
ELSE
    rSPC_Cpk_PeakCavPress := 2.00;
END_IF;

(* Injection Cushion: USL=18.0 mm, LSL=8.0 mm *)
IF rSPC_StdDev_Cushion > 0.005 THEN
    rTempVar := (18.0 - rSPC_Mean_Cushion) / (3.0 * rSPC_StdDev_Cushion);
    rSPC_Cpk_Cushion := MIN(rTempVar, (rSPC_Mean_Cushion - 8.0) / (3.0 * rSPC_StdDev_Cushion));
ELSE
    rSPC_Cpk_Cushion := 2.00;
END_IF;

(* Mold Cycle Duration: USL=7.50 s, LSL=6.20 s *)
IF rSPC_StdDev_CycleTime > 0.001 THEN
    rTempVar := (7.50 - rSPC_Mean_CycleTime) / (3.0 * rSPC_StdDev_CycleTime);
    rSPC_Cpk_CycleTime := MIN(rTempVar, (rSPC_Mean_CycleTime - 6.20) / (3.0 * rSPC_StdDev_CycleTime));
ELSE
    rSPC_Cpk_CycleTime := 2.00;
END_IF;

(* Step 7.5: 32-Bit Bit-Packed Industrial Telemetry & Status Registers *)
udiTelemetry_StatusWord := 16#00000000;
IF bPackML_InExecute THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000001; END_IF;
IF bClamp_Lockup_Complete THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000002; END_IF;
IF bSafety_Platen_In_Demold_Window THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000004; END_IF;
IF rRobotY_Voted_mm > 50.0 THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000008; END_IF;
IF rRobotY_Voted_mm <= 10.0 THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000010; END_IF;
IF bRobot_Vacuum_Valve_On THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000020; END_IF;
IF bCoolJet_Blow_Valve_On THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000040; END_IF;
IF bVP_Transfer_Triggered THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000080; END_IF;
IF bSafety_Interlock_Ok THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000100; END_IF;
IF bSafety_SafeTorqueOff_Active THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000200; END_IF;
IF bAlarm_AnyActive THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000400; END_IF;
IF bAlarm_CriticalEStop THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000800; END_IF;
(* PackML State Bits 12..15 *)
udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(INT_TO_DWORD(iPackML_State_Current AND 16#0F), 12);
(* Injection Sub-State Bits 16..19 *)
udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(INT_TO_DWORD(iInjectionSubState AND 16#0F), 16);
(* Cooling Carousel Index Bits 20..23 *)
udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(INT_TO_DWORD(iTakeoutStageIndex AND 16#0F), 20);
(* Cumulative Shots Completed Bits 24..31 *)
udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(DINT_TO_DWORD(iShotCounter AND 16#FF), 24);

(* Step 7.6: Bit-Packing Primary & Secondary Alarm Registers *)
udiTelemetry_AlarmWord1 := 16#00000000;
IF Alm_Active[1] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000001; END_IF;
IF Alm_Active[2] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000002; END_IF;
IF Alm_Active[3] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000004; END_IF;
IF Alm_Active[4] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000008; END_IF;
IF Alm_Active[5] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000010; END_IF;
IF Alm_Active[6] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000020; END_IF;
IF Alm_Active[7] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000040; END_IF;
IF Alm_Active[8] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000080; END_IF;
IF Alm_Active[9] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000100; END_IF;
IF Alm_Active[10] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000200; END_IF;
IF Alm_Active[11] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000400; END_IF;
IF Alm_Active[12] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00000800; END_IF;
IF Alm_Active[13] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00001000; END_IF;
IF Alm_Active[14] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00002000; END_IF;
IF Alm_Active[15] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00004000; END_IF;
IF Alm_Active[16] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00008000; END_IF;
IF Alm_Active[17] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00010000; END_IF;
IF Alm_Active[18] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00020000; END_IF;
IF Alm_Active[19] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00040000; END_IF;
IF Alm_Active[20] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00080000; END_IF;
IF Alm_Active[21] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00100000; END_IF;
IF Alm_Active[22] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00200000; END_IF;
IF Alm_Active[23] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00400000; END_IF;
IF Alm_Active[24] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#00800000; END_IF;
IF Alm_Active[25] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#01000000; END_IF;
IF Alm_Active[26] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#02000000; END_IF;
IF Alm_Active[27] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#04000000; END_IF;
IF Alm_Active[28] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#08000000; END_IF;
IF Alm_Active[29] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#10000000; END_IF;
IF Alm_Active[30] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#20000000; END_IF;
IF Alm_Active[31] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#40000000; END_IF;
IF Alm_Active[32] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#80000000; END_IF;

udiTelemetry_AlarmWord2 := 16#00000000;
IF Alm_Active[33] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000001; END_IF;
IF Alm_Active[34] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000002; END_IF;
IF Alm_Active[35] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000004; END_IF;
IF Alm_Active[36] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000008; END_IF;
IF Alm_Active[37] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000010; END_IF;
IF Alm_Active[38] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000020; END_IF;
IF Alm_Active[39] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000040; END_IF;
IF Alm_Active[40] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000080; END_IF;
IF Alm_Active[41] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000100; END_IF;
IF Alm_Active[42] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000200; END_IF;
IF Alm_Active[43] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000400; END_IF;
IF Alm_Active[44] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00000800; END_IF;
IF Alm_Active[45] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00001000; END_IF;
IF Alm_Active[46] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00002000; END_IF;
IF Alm_Active[47] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00004000; END_IF;
IF Alm_Active[48] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00008000; END_IF;
IF Alm_Active[49] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00010000; END_IF;
IF Alm_Active[50] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00020000; END_IF;
IF Alm_Active[51] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00040000; END_IF;
IF Alm_Active[52] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00080000; END_IF;
IF Alm_Active[53] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00100000; END_IF;
IF Alm_Active[54] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00200000; END_IF;
IF Alm_Active[55] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00400000; END_IF;
IF Alm_Active[56] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#00800000; END_IF;
IF Alm_Active[57] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#01000000; END_IF;
IF Alm_Active[58] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#02000000; END_IF;
IF Alm_Active[59] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#04000000; END_IF;
IF Alm_Active[60] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#08000000; END_IF;
IF Alm_Active[61] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#10000000; END_IF;
IF Alm_Active[62] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#20000000; END_IF;
IF Alm_Active[63] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#40000000; END_IF;
IF Alm_Active[64] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#80000000; END_IF;

END_FUNCTION_BLOCK
