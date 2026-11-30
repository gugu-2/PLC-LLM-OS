FUNCTION_BLOCK FB_Metallurgy_Stamping_2500Ton_ActiveDieCushionTransfer
(* ============================================================================================== *)
(* LUMINA ADVANCED INDUSTRIAL AUTOMATION & CYBER-PHYSICAL SYSTEMS RESEARCH GROUP                *)
(* HEAVY METALLURGY & METAL FORMING AUTOMATION ARCHITECTURE — PRODUCTION SPECIFICATION V7.8     *)
(* ASSET: 2,500-TON (25,000 kN) HYDRAULIC MULTI-STAGE AUTOMOTIVE STAMPING TRANSFER PRESS         *)
(*                                                                                                *)
(* TARGET SUBSYSTEMS & INTEGRATED RIGOROUS CONTROL ARCHITECTURES:                                 *)
(*  1. 4-Cylinder Hydraulic Main Slide Ram Positioning & Dynamic Tonnage Envelope [kN] / [bar]  *)
(*  2. 8-Point Servo-Hydraulic Active Die Cushion with Dynamic Blankholder Force Profiling [kN]   *)
(*  3. Real-Time Dynamic Eccentric Off-Center Load Dynamic Tilt Compensation [mm/m] / [arcsec]   *)
(*  4. 3-Axis Multi-Station Electronic Transfer Servo Feeder Dynamic Cam Synchronization [deg]   *)
(*  5. Ultra-Fast Proportional-Cartridge Hydraulic Decompression & Overpressure Relief (<15 ms)  *)
(*  6. ISO 13849-1 Category 4 PL e Dual-Channel Monitored Safety Interlocks & Ram Locking Catchers*)
(*  7. 2oo3 Triple Modular Redundant (TMR) Sensor Voting across 4 Critical Transducer Triads    *)
(*  8. Discrete 8x8 State-Space Plant Observer with Kalman Innovation Matrix (x[k+1] = Ax + Bu) *)
(*  9. Receding-Horizon Model Predictive Control (MPC N=8) with Unrolled Gradient Optimization   *)
(* 10. 17-Stage ANSI/ISA-TR88.00.02 PackML State Machine for Multi-Die Automated Transfer Press  *)
(* 11. ANSI/ISA-18.2 Multi-Tier Alarm Matrix with Deadband Hysteresis and Priority Escalation    *)
(* 12. Rolling 50-Stroke Statistical Process Control (SPC Cp/Cpk) & 32-Bit Telemetry Packaging   *)
(* ============================================================================================== *)

VAR_INPUT
    (* ======================== 1. PRESS MASTER CLOCK & SYNCHRONIZATION ======================== *)
    b_SystemEnable                          : BOOL;     (* Master Function Block execution enable flag [-] *)
    b_CycleStartCommand                     : BOOL;     (* Press auto-cycle start trigger command [-] *)
    b_CycleStopCommand                      : BOOL;     (* Press auto-cycle controlled stop command [-] *)
    b_EmergencyStopTrip_ChA                 : BOOL;     (* E-Stop safety circuit Channel A (Active Low = Tripped) [-] *)
    b_EmergencyStopTrip_ChB                 : BOOL;     (* E-Stop safety circuit Channel B (Active Low = Tripped) [-] *)
    b_SafetyCurtainInterlock_ChA            : BOOL;     (* Front/Rear optical light curtain Channel A [-] *)
    b_SafetyCurtainInterlock_ChB            : BOOL;     (* Front/Rear optical light curtain Channel B [-] *)
    b_SafetyGateInterlock_ChA               : BOOL;     (* Tooling change perimeter fence gate Channel A [-] *)
    b_SafetyGateInterlock_ChB               : BOOL;     (* Tooling change perimeter fence gate Channel B [-] *)
    b_RamMechanicalLatchLocked              : BOOL;     (* Hydraulic slide mechanical arrestor lock engaged [-] *)
    b_ResetAlarmsCommand                    : BOOL;     (* Manual fault/alarm reset pushbutton [-] *)
    b_PackML_ResetCommand                   : BOOL;     (* PackML state machine reset trigger [-] *)
    r_TaskScanTime_DeltaT                   : REAL;     (* Discrete execution cycle interval (e.g. 0.002s = 2ms) [s] *)
    r_PressCrankVirtualAngle                : REAL;     (* Virtual master crankshaft position reference [0.0..360.0 deg] *)
    r_PressTargetStrokesPerMin              : REAL;     (* Target production speed setpoint (8.0 to 45.0) [spm] *)

    (* ======================== 2. 2oo3 TMR SENSOR INPUT CHANNELS ============================== *)
    r_PressTotalTonnage_TMR_ChA             : REAL;     (* Main press tie-rod strain gross tonnage Channel A [kN] *)
    r_PressTotalTonnage_TMR_ChB             : REAL;     (* Main press tie-rod strain gross tonnage Channel B [kN] *)
    r_PressTotalTonnage_TMR_ChC             : REAL;     (* Main press tie-rod strain gross tonnage Channel C [kN] *)
    r_CushionManifoldPressure_TMR_ChA       : REAL;     (* Common cushion accumulator manifold pressure Channel A [bar] *)
    r_CushionManifoldPressure_TMR_ChB       : REAL;     (* Common cushion accumulator manifold pressure Channel B [bar] *)
    r_CushionManifoldPressure_TMR_ChC       : REAL;     (* Common cushion accumulator manifold pressure Channel C [bar] *)
    r_SlideLinearEncoderPos_TMR_ChA         : REAL;     (* Absolute optical linear scale ram position Channel A [mm] *)
    r_SlideLinearEncoderPos_TMR_ChB         : REAL;     (* Absolute optical linear scale ram position Channel B [mm] *)
    r_SlideLinearEncoderPos_TMR_ChC         : REAL;     (* Absolute optical linear scale ram position Channel C [mm] *)
    r_TransferFeederSyncAngle_TMR_ChA       : REAL;     (* Master transfer electronic cam sync angle Channel A [deg] *)
    r_TransferFeederSyncAngle_TMR_ChB       : REAL;     (* Master transfer electronic cam sync angle Channel B [deg] *)
    r_TransferFeederSyncAngle_TMR_ChC       : REAL;     (* Master transfer electronic cam sync angle Channel C [deg] *)

    (* ======================== 3. MAIN SLIDE HYDRAULIC RAM SENSORS ============================ *)
    r_SlideCornerTonnage_LF                 : REAL;     (* Left-Front main cylinder dynamic load force [kN] *)
    r_SlideCornerTonnage_RF                 : REAL;     (* Right-Front main cylinder dynamic load force [kN] *)
    r_SlideCornerTonnage_LR                 : REAL;     (* Left-Rear main cylinder dynamic load force [kN] *)
    r_SlideCornerTonnage_RR                 : REAL;     (* Right-Rear main cylinder dynamic load force [kN] *)
    r_SlideCylinderPressure_LF              : REAL;     (* Left-Front main ram cylinder cap pressure [bar] *)
    r_SlideCylinderPressure_RF              : REAL;     (* Right-Front main ram cylinder cap pressure [bar] *)
    r_SlideCylinderPressure_LR              : REAL;     (* Left-Rear main ram cylinder cap pressure [bar] *)
    r_SlideCylinderPressure_RR              : REAL;     (* Right-Rear main ram cylinder cap pressure [bar] *)
    r_SlideCornerPosition_LF                : REAL;     (* Left-Front slide corner absolute displacement [mm] *)
    r_SlideCornerPosition_RF                : REAL;     (* Right-Front slide corner absolute displacement [mm] *)
    r_SlideCornerPosition_LR                : REAL;     (* Left-Rear slide corner absolute displacement [mm] *)
    r_SlideCornerPosition_RR                : REAL;     (* Right-Rear slide corner absolute displacement [mm] *)
    r_SlideVelocityMeasured                 : REAL;     (* Differentiated instantaneous slide vertical speed [mm/s] *)

    (* ======================== 4. 8-POINT ACTIVE DIE CUSHION SENSORS ========================== *)
    r_CushionPointForce_P1                  : REAL;     (* Cushion pin cylinder 1 instantaneous force [kN] *)
    r_CushionPointForce_P2                  : REAL;     (* Cushion pin cylinder 2 instantaneous force [kN] *)
    r_CushionPointForce_P3                  : REAL;     (* Cushion pin cylinder 3 instantaneous force [kN] *)
    r_CushionPointForce_P4                  : REAL;     (* Cushion pin cylinder 4 instantaneous force [kN] *)
    r_CushionPointForce_P5                  : REAL;     (* Cushion pin cylinder 5 instantaneous force [kN] *)
    r_CushionPointForce_P6                  : REAL;     (* Cushion pin cylinder 6 instantaneous force [kN] *)
    r_CushionPointForce_P7                  : REAL;     (* Cushion pin cylinder 7 instantaneous force [kN] *)
    r_CushionPointForce_P8                  : REAL;     (* Cushion pin cylinder 8 instantaneous force [kN] *)
    r_CushionPointPosition_P1               : REAL;     (* Cushion cylinder 1 stroke displacement [mm] *)
    r_CushionPointPosition_P2               : REAL;     (* Cushion cylinder 2 stroke displacement [mm] *)
    r_CushionPointPosition_P3               : REAL;     (* Cushion cylinder 3 stroke displacement [mm] *)
    r_CushionPointPosition_P4               : REAL;     (* Cushion cylinder 4 stroke displacement [mm] *)
    r_CushionPointPosition_P5               : REAL;     (* Cushion cylinder 5 stroke displacement [mm] *)
    r_CushionPointPosition_P6               : REAL;     (* Cushion cylinder 6 stroke displacement [mm] *)
    r_CushionPointPosition_P7               : REAL;     (* Cushion cylinder 7 stroke displacement [mm] *)
    r_CushionPointPosition_P8               : REAL;     (* Cushion cylinder 8 stroke displacement [mm] *)

    (* ======================== 5. MULTI-AXIS TRANSFER FEEDER SENSORS ========================== *)
    r_TransferFeederActual_X_Pitch          : REAL;     (* Transfer rail feed carriage pitch position [mm] *)
    r_TransferFeederActual_Y_Clamp          : REAL;     (* Transfer rail tooling gripper clamp/unclamp [mm] *)
    r_TransferFeederActual_Z_Lift           : REAL;     (* Transfer rail vertical tooling lift position [mm] *)
    r_TransferFeederSpeed_X                 : REAL;     (* Transfer rail feed pitch actual speed [mm/s] *)
    r_TransferFeederSpeed_Y                 : REAL;     (* Transfer rail tooling clamp actual speed [mm/s] *)
    r_TransferFeederSpeed_Z                 : REAL;     (* Transfer rail tooling lift actual speed [mm/s] *)
    b_TransferPartPresent_Station1          : BOOL;     (* Optical part presence verification Station 1 [-] *)
    b_TransferPartPresent_Station2          : BOOL;     (* Optical part presence verification Station 2 [-] *)
    b_TransferPartPresent_Station3          : BOOL;     (* Optical part presence verification Station 3 [-] *)
    b_TransferPartPresent_Station4          : BOOL;     (* Optical part presence verification Station 4 [-] *)
    b_TransferPartPresent_Station5          : BOOL;     (* Optical part presence verification Station 5 [-] *)
    b_TransferInterferenceZoneClear         : BOOL;     (* Transfer tooling clear from press die daylight envelope [-] *)

    (* ======================== 6. HYDRAULIC POWER UNIT (HPU) & AUXILIARY ====================== *)
    r_HydraulicOilTemperature               : REAL;     (* Main hydraulic reservoir fluid bulk temperature [deg C] *)
    r_HydraulicMainLinePressure             : REAL;     (* Main HPU supply header pressure [bar] *)
    r_HydraulicReturnLinePressure           : REAL;     (* Return oil manifold backpressure [bar] *)
    r_HydraulicFluidLevelPercent            : REAL;     (* Reservoir oil level percentage [0.0..100.0 %] *)
    r_NitrogenAccumulatorPrecharge          : REAL;     (* High-pressure gas accumulator precharge pressure [bar] *)
    r_HydraulicPumpMotorSpeed_RPM           : REAL;     (* Variable displacement axial piston pump main drive [rpm] *)
    r_HydraulicPumpMotorPower_kW            : REAL;     (* HPU main electric drive active motor power [kW] *)
    b_FilterDifferentialPressureHigh        : BOOL;     (* Main pressure filter clogging indicator switch [-] *)
    b_CoolingWaterFlowOk                    : BOOL;     (* Heat exchanger secondary cooling water flow switch [-] *)

    (* ======================== 7. PART RECIPE & PROCESS SETPOINTS ============================ *)
    r_RecipeTargetTotalTonnage              : REAL;     (* Target nominal forming press tonnage [kN] *)
    r_RecipeSlideStrokeLength               : REAL;     (* Total programmed press ram stroke distance [mm] *)
    r_RecipeBottomDeadCenter_BDC            : REAL;     (* Precise position coordinate of Bottom Dead Center [mm] *)
    r_RecipeTopDeadCenter_TDC               : REAL;     (* Upper parking position Top Dead Center [mm] *)
    r_RecipeCushionHoldForceBase            : REAL;     (* Baseline total blankholder cushion force [kN] *)
    r_RecipeMaxAllowedTiltError             : REAL;     (* Maximum allowable slide angular tilt threshold [mm/m] *)
    r_RecipeSheetMetalThicknessNominal      : REAL;     (* Incoming stamped blank metal nominal gauge [mm] *)
    r_RecipeDecompressionRateSetpoint       : REAL;     (* Controlled hydraulic decompression ramp rate [bar/ms] *)
END_VAR

VAR_OUTPUT
    (* ======================== 1. ACTUATOR COMMAND OUTPUTS ==================================== *)
    r_SlideServoValveCommand_LF             : REAL;     (* Left-Front main ram proportional servo spool drive [-100.0..+100.0 %] *)
    r_SlideServoValveCommand_RF             : REAL;     (* Right-Front main ram proportional servo spool drive [-100.0..+100.0 %] *)
    r_SlideServoValveCommand_LR             : REAL;     (* Left-Rear main ram proportional servo spool drive [-100.0..+100.0 %] *)
    r_SlideServoValveCommand_RR             : REAL;     (* Right-Rear main ram proportional servo spool drive [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P1           : REAL;     (* Cushion pin 1 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P2           : REAL;     (* Cushion pin 2 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P3           : REAL;     (* Cushion pin 3 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P4           : REAL;     (* Cushion pin 4 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P5           : REAL;     (* Cushion pin 5 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P6           : REAL;     (* Cushion pin 6 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P7           : REAL;     (* Cushion pin 7 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_CushionServoValveCommand_P8           : REAL;     (* Cushion pin 8 servo proportional pressure trim [-100.0..+100.0 %] *)
    r_TransferFeederCommand_X_Speed         : REAL;     (* Transfer rail feed pitch speed velocity command [mm/s] *)
    r_TransferFeederCommand_Y_Speed         : REAL;     (* Transfer rail gripper clamp speed velocity command [mm/s] *)
    r_TransferFeederCommand_Z_Speed         : REAL;     (* Transfer rail vertical lift speed velocity command [mm/s] *)
    r_HPU_MainPumpDisplacementCommand       : REAL;     (* Swashplate angle stroke demand for main axial piston pump [%] *)
    r_HPU_CoolerProportionalFlowCommand     : REAL;     (* Thermal management heat exchanger cooling flow modulation [%] *)
    b_FastDecompressionReliefOpen           : BOOL;     (* Solenoid cartridge ultra-fast hydraulic dump (<15 ms) [-] *)
    b_MainPrefillValvesShiftSuction         : BOOL;     (* Pre-fill large bore gravity fill/regenerative valve shift [-] *)
    b_SafetyRamLockReleaseCommand           : BOOL;     (* Hydraulic mechanical ram catcher safety pawl release [-] *)
    b_SafetyHydraulicDumpActive             : BOOL;     (* Dual-channel monitored safety dump valve energized [-] *)

    (* ======================== 2. ESTIMATED CYBER-PHYSICAL SYSTEM STATES ====================== *)
    r_EstimatedPressTotalTonnage            : REAL;     (* 2oo3 TMR consolidated press net forming force [kN] *)
    r_EstimatedCushionTotalForce            : REAL;     (* Consolidated dynamic 8-point blankholder net force [kN] *)
    r_EstimatedSlideTiltDeviation_X         : REAL;     (* Dynamic lateral roll tilt error between left/right [mm/m] *)
    r_EstimatedSlideTiltDeviation_Y         : REAL;     (* Dynamic longitudinal pitch tilt error between front/rear [mm/m] *)
    r_EstimatedSlideParallelismAngle        : REAL;     (* Slide bed angular deviation relative to bolster plate [arcsec] *)
    r_EstimatedEccentricMoment_Mx           : REAL;     (* Off-center stamping lateral eccentric moment [kN*m] *)
    r_EstimatedEccentricMoment_My           : REAL;     (* Off-center stamping longitudinal eccentric moment [kN*m] *)
    r_EstimatedTransferClearanceMargin      : REAL;     (* Dynamic physical distance between transfer fingers & dies [mm] *)
    r_EstimatedRamKineticEnergy             : REAL;     (* Calculated kinetic energy of descending 120-ton slide mass [kJ] *)
    r_EstimatedFormingWorkPerStroke         : REAL;     (* Integrated mechanical displacement-tonnage forming energy [kJ] *)
    r_MPC_CurrentObjectiveCost_J            : REAL;     (* Unrolled receding horizon quadratic cost evaluation [-] *)
    di_MPC_PGD_IterationsCompleted          : DINT;     (* Real-time projected gradient descent iterations solved [-] *)

    (* ======================== 3. PACKML FSM & OPERATIONAL STATUS ============================= *)
    di_PackML_CurrentState                  : DINT;     (* PackML finite state machine active state enumeration [0..17] *)
    s_PackML_StateString                    : STRING[32]; (* Human-readable PackML state descriptive name [-] *)
    b_PressInProductionCycle                : BOOL;     (* Flag indicating press is executing stamping strokes [-] *)
    b_PressAtTopDeadCenter                  : BOOL;     (* Proximity confirmation of ram positioned at TDC [-] *)
    b_PressAtBottomDeadCenter               : BOOL;     (* Proximity confirmation of ram reaching BDC target [-] *)
    b_TransferFeederInSynchrony             : BOOL;     (* Electronic cam tracking error within lock tolerance [-] *)
    b_DieCushionPreAccelerationActive       : BOOL;     (* Pre-acceleration active to mitigate punch impact shock [-] *)
    b_TonnageEnvelopeExceeded               : BOOL;     (* Gross forming force breached dynamic tonnage boundary [-] *)
    b_EmergencyAbortActive                  : BOOL;     (* Emergency abort sequence triggered and executing [-] *)
    di_ContinuousStrokeCounter              : DINT;     (* Cumulative completed press production parts count [-] *)
    r_ActualCycleTimeSeconds                : REAL;     (* Measured duration of the most recent single stroke cycle [s] *)

    (* ======================== 4. STATISTICAL PROCESS CONTROL (SPC) METRICS ==================== *)
    r_SPC_PeakTonnage_Mean                  : REAL;     (* Rolling 50-stroke peak stamping tonnage average [kN] *)
    r_SPC_PeakTonnage_StdDev                : REAL;     (* Rolling 50-stroke peak stamping tonnage standard deviation [kN] *)
    r_SPC_PeakTonnage_Cpk                   : REAL;     (* Rolling 50-stroke peak tonnage capability index Cpk [-] *)
    r_SPC_CushionForce_Mean                 : REAL;     (* Rolling 50-stroke active cushion force mean [kN] *)
    r_SPC_CushionForce_StdDev               : REAL;     (* Rolling 50-stroke active cushion force standard deviation [kN] *)
    r_SPC_CushionForce_Cpk                  : REAL;     (* Rolling 50-stroke blankholder capability index Cpk [-] *)
    r_SPC_SlideTilt_MaxObserved             : REAL;     (* Rolling 50-stroke worst-case observed eccentric tilt [mm/m] *)

    (* ======================== 5. 32-BIT TELEMETRY & ALARM REGISTERS ========================== *)
    dw_PressTelemetryStatusWord1            : DWORD;    (* Bit-packed press physical status flags (Bits 0..31) [-] *)
    dw_PressTelemetryStatusWord2            : DWORD;    (* Bit-packed transfer feeder & cushion status flags [-] *)
    dw_ISA182_ActiveAlarmWord1              : DWORD;    (* Multi-tier ISA-18.2 active process alarms register 1 [-] *)
    dw_ISA182_ActiveAlarmWord2              : DWORD;    (* Multi-tier ISA-18.2 active process alarms register 2 [-] *)
    dw_SafetyInterlockDiagnosticWord        : DWORD;    (* ISO 13849-1 Cat 4 PL e dual-channel safety status [-] *)
    dw_SensorTMR_DiscrepancyWord            : DWORD;    (* 2oo3 TMR sensor channels discrepancy & fault word [-] *)
END_VAR

VAR
    (* ============================================================================================== *)
    (* SECTION 1: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE MATRICES & VECTORS      *)
    (* State-Space Formulation: x[k+1] = A*x[k] + B*u[k] + K*e[k],  y[k] = C*x[k] + D*u[k]          *)
    (* State Vector X (8x1):                                                                        *)
    (*   x[1]: Main slide vertical displacement position error [mm]                                 *)
    (*   x[2]: Main slide vertical velocity [mm/s]                                                  *)
    (*   x[3]: Hydraulic main cylinder cap manifold aggregate pressure [bar]                         *)
    (*   x[4]: Dynamic lateral roll tilt angle Theta_X [mm/m]                                      *)
    (*   x[5]: Dynamic longitudinal pitch tilt angle Theta_Y [mm/m]                                 *)
    (*   x[6]: Active die cushion aggregate blankholder force error [kN]                            *)
    (*   x[7]: Transfer feeder master cam tracking phase angle lag [deg]                             *)
    (*   x[8]: Hydraulic fluid reservoir bulk thermal state deviation [deg C]                       *)
    (* Control Vector U (8x1):                                                                      *)
    (*   u[1]: LF cylinder proportional servo valve spool command [%]                               *)
    (*   u[2]: RF cylinder proportional servo valve spool command [%]                               *)
    (*   u[3]: LR cylinder proportional servo valve spool command [%]                               *)
    (*   u[4]: RR cylinder proportional servo valve spool command [%]                               *)
    (*   u[5]: Die cushion aggregate proportional backpressure valve command [%]                    *)
    (*   u[6]: Die cushion differential tilt balance trim [%]                                       *)
    (*   u[7]: Transfer feeder servo feed drive torque trim [%]                                     *)
    (*   u[8]: Hydraulic oil heat exchanger proportional cooling valve [%]                          *)
    (* ============================================================================================== *)
    a_StateMatrix_A                         : ARRAY[1..8, 1..8] OF REAL; (* Discrete System Transition Matrix (8x8) [-] *)
    b_InputMatrix_B                         : ARRAY[1..8, 1..8] OF REAL; (* Discrete Input Control Coupling Matrix (8x8) [-] *)
    c_OutputMatrix_C                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete State-to-Measurement Matrix (8x8) [-] *)
    d_Feedthrough_D                         : ARRAY[1..8, 1..8] OF REAL; (* Direct Input-to-Measurement Coupling Matrix (8x8) [-] *)
    k_KalmanGain_K                          : ARRAY[1..8, 1..8] OF REAL; (* Discrete Steady-State Kalman Filter Innovation Gain Matrix (8x8) [-] *)
    r_StateVector_X                         : ARRAY[1..8] OF REAL;      (* Current estimated discrete state vector x[k] *)
    r_StateVector_X_Next                    : ARRAY[1..8] OF REAL;      (* Forward propagated predicted state vector x[k+1] *)
    r_InputVector_U                         : ARRAY[1..8] OF REAL;      (* Current active actuator control vector u[k] *)
    r_OutputVector_Y                        : ARRAY[1..8] OF REAL;      (* Estimated cyber-physical measurement output vector y[k] *)
    r_InnovationVector_E                    : ARRAY[1..8] OF REAL;      (* Kalman measurement innovation residual vector e[k] = z[k] - C*x[k] *)
    r_PlantMeasurement_Z                    : ARRAY[1..8] OF REAL;      (* Consolidated real-world filtered sensor measurements z[k] *)

    (* ============================================================================================== *)
    (* SECTION 2: RECEDING-HORIZON MPC (N=8) QUADRATIC COST WEIGHTS & UNROLLED TRAJECTORIES        *)
    (* Cost Function: J = Sum_{k=0..7} [ x[k]'*Q*x[k] + u[k]'*R*u[k] ] + x[8]'*P*x[8]               *)
    (* ============================================================================================== *)
    q_StatePenaltyDiagonal_Q                : ARRAY[1..8] OF REAL;      (* Diagonal state deviation penalty matrix Q [-] *)
    r_ControlPenaltyDiagonal_R              : ARRAY[1..8] OF REAL;      (* Diagonal control effort penalty matrix R [-] *)
    p_TerminalCostDiagonal_P                : ARRAY[1..8] OF REAL;      (* Diagonal terminal cost penalty matrix P [-] *)
    r_ActuatorLowerSaturation_UMin          : ARRAY[1..8] OF REAL;      (* Actuator physical saturation minimum limits U_min [%] *)
    r_ActuatorUpperSaturation_UMax          : ARRAY[1..8] OF REAL;      (* Actuator physical saturation maximum limits U_max [%] *)
    r_ActuatorMaxSlewRate_DeltaU            : ARRAY[1..8] OF REAL;      (* Maximum allowable actuator slew rate limit per scan [Delta%/scan] *)
    r_ControlVector_U_Opt                   : ARRAY[1..8] OF REAL;      (* Optimal control vector extracted at step k=0 u0* [%] *)
    r_PredictedStateTrajectory_X            : ARRAY[0..8, 1..8] OF REAL; (* Unrolled state trajectory over horizon N=8 *)
    r_PredictedControlTrajectory_U          : ARRAY[0..7, 1..8] OF REAL; (* Unrolled control input trajectory over horizon N=8 *)
    r_AdjointCostate_Lambda                 : ARRAY[0..8, 1..8] OF REAL; (* Unrolled Pontryagin adjoint costate trajectory Lambda *)
    r_ControlGradient_GradU                 : ARRAY[0..7, 1..8] OF REAL; (* Analytical cost gradient with respect to control inputs GradU *)
    r_PGD_GradientStepSize_Alpha            : REAL;                     (* Projected Gradient Descent descent step size Alpha [-] *)
    di_PGD_MaxIterations                    : DINT;                     (* Maximum PGD solver iterations per scan cycle [-] *)
    r_MPC_ObjectiveCost_Current             : REAL;                     (* Evaluated total quadratic cost J for current trajectory [-] *)
    r_MPC_ObjectiveCost_Previous            : REAL;                     (* Previous scan evaluated quadratic cost J [-] *)
    r_MPC_ConvergenceResidual              : REAL;                     (* Norm of control trajectory gradient norm ||GradU|| [-] *)

    (* ============================================================================================== *)
    (* SECTION 3: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) STRUCTURES ACROSS 4 SENSOR TRIADS           *)
    (* Triad 1: Main Press Gross Stamping Tonnage [kN]                                              *)
    (* Triad 2: Cushion Hydraulic Accumulator Header Pressure [bar]                                  *)
    (* Triad 3: Slide Optical Linear Scale Vertical Position [mm]                                   *)
    (* Triad 4: Master Electronic Cam Crankshaft Resolver Angle [deg]                               *)
    (* ============================================================================================== *)
    (* --- Triad 1: GrossTonnage [kN] --- *)
    r_TMR_Triad1_ChA_Value                : REAL;     (* Triad 1 Channel A conditioned reading [kN] *)
    r_TMR_Triad1_ChB_Value                : REAL;     (* Triad 1 Channel B conditioned reading [kN] *)
    r_TMR_Triad1_ChC_Value                : REAL;     (* Triad 1 Channel C conditioned reading [kN] *)
    r_TMR_Triad1_VotedValue               : REAL;     (* Triad 1 2oo3 median voted output [kN] *)
    r_TMR_Triad1_DiscrepancyThreshold     : REAL;     (* Discrepancy deviation trip limit [kN] *)
    r_TMR_Triad1_DiscrepancyMaxDuration   : REAL;     (* Time duration before channel is declared failed [s] *)
    r_TMR_Triad1_Timer_AB                 : REAL;     (* Channel A vs Channel B discrepancy integration timer [s] *)
    r_TMR_Triad1_Timer_BC                 : REAL;     (* Channel B vs Channel C discrepancy integration timer [s] *)
    r_TMR_Triad1_Timer_CA                 : REAL;     (* Channel C vs Channel A discrepancy integration timer [s] *)
    b_TMR_Triad1_DiscrepancyActive_AB     : BOOL;     (* Discrepancy active between ChA and ChB [-] *)
    b_TMR_Triad1_DiscrepancyActive_BC     : BOOL;     (* Discrepancy active between ChB and ChC [-] *)
    b_TMR_Triad1_DiscrepancyActive_CA     : BOOL;     (* Discrepancy active between ChC and ChA [-] *)
    b_TMR_Triad1_ChannelFailed_ChA        : BOOL;     (* Latched hardware sensor failure Channel A [-] *)
    b_TMR_Triad1_ChannelFailed_ChB        : BOOL;     (* Latched hardware sensor failure Channel B [-] *)
    b_TMR_Triad1_ChannelFailed_ChC        : BOOL;     (* Latched hardware sensor failure Channel C [-] *)
    di_TMR_Triad1_DegradedMode            : DINT;     (* Mode: 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Failsafe Trip [-] *)
    (* --- Triad 2: CushionPressure [bar] --- *)
    r_TMR_Triad2_ChA_Value                : REAL;     (* Triad 2 Channel A conditioned reading [bar] *)
    r_TMR_Triad2_ChB_Value                : REAL;     (* Triad 2 Channel B conditioned reading [bar] *)
    r_TMR_Triad2_ChC_Value                : REAL;     (* Triad 2 Channel C conditioned reading [bar] *)
    r_TMR_Triad2_VotedValue               : REAL;     (* Triad 2 2oo3 median voted output [bar] *)
    r_TMR_Triad2_DiscrepancyThreshold     : REAL;     (* Discrepancy deviation trip limit [bar] *)
    r_TMR_Triad2_DiscrepancyMaxDuration   : REAL;     (* Time duration before channel is declared failed [s] *)
    r_TMR_Triad2_Timer_AB                 : REAL;     (* Channel A vs Channel B discrepancy integration timer [s] *)
    r_TMR_Triad2_Timer_BC                 : REAL;     (* Channel B vs Channel C discrepancy integration timer [s] *)
    r_TMR_Triad2_Timer_CA                 : REAL;     (* Channel C vs Channel A discrepancy integration timer [s] *)
    b_TMR_Triad2_DiscrepancyActive_AB     : BOOL;     (* Discrepancy active between ChA and ChB [-] *)
    b_TMR_Triad2_DiscrepancyActive_BC     : BOOL;     (* Discrepancy active between ChB and ChC [-] *)
    b_TMR_Triad2_DiscrepancyActive_CA     : BOOL;     (* Discrepancy active between ChC and ChA [-] *)
    b_TMR_Triad2_ChannelFailed_ChA        : BOOL;     (* Latched hardware sensor failure Channel A [-] *)
    b_TMR_Triad2_ChannelFailed_ChB        : BOOL;     (* Latched hardware sensor failure Channel B [-] *)
    b_TMR_Triad2_ChannelFailed_ChC        : BOOL;     (* Latched hardware sensor failure Channel C [-] *)
    di_TMR_Triad2_DegradedMode            : DINT;     (* Mode: 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Failsafe Trip [-] *)
    (* --- Triad 3: SlidePosition [mm] --- *)
    r_TMR_Triad3_ChA_Value                : REAL;     (* Triad 3 Channel A conditioned reading [mm] *)
    r_TMR_Triad3_ChB_Value                : REAL;     (* Triad 3 Channel B conditioned reading [mm] *)
    r_TMR_Triad3_ChC_Value                : REAL;     (* Triad 3 Channel C conditioned reading [mm] *)
    r_TMR_Triad3_VotedValue               : REAL;     (* Triad 3 2oo3 median voted output [mm] *)
    r_TMR_Triad3_DiscrepancyThreshold     : REAL;     (* Discrepancy deviation trip limit [mm] *)
    r_TMR_Triad3_DiscrepancyMaxDuration   : REAL;     (* Time duration before channel is declared failed [s] *)
    r_TMR_Triad3_Timer_AB                 : REAL;     (* Channel A vs Channel B discrepancy integration timer [s] *)
    r_TMR_Triad3_Timer_BC                 : REAL;     (* Channel B vs Channel C discrepancy integration timer [s] *)
    r_TMR_Triad3_Timer_CA                 : REAL;     (* Channel C vs Channel A discrepancy integration timer [s] *)
    b_TMR_Triad3_DiscrepancyActive_AB     : BOOL;     (* Discrepancy active between ChA and ChB [-] *)
    b_TMR_Triad3_DiscrepancyActive_BC     : BOOL;     (* Discrepancy active between ChB and ChC [-] *)
    b_TMR_Triad3_DiscrepancyActive_CA     : BOOL;     (* Discrepancy active between ChC and ChA [-] *)
    b_TMR_Triad3_ChannelFailed_ChA        : BOOL;     (* Latched hardware sensor failure Channel A [-] *)
    b_TMR_Triad3_ChannelFailed_ChB        : BOOL;     (* Latched hardware sensor failure Channel B [-] *)
    b_TMR_Triad3_ChannelFailed_ChC        : BOOL;     (* Latched hardware sensor failure Channel C [-] *)
    di_TMR_Triad3_DegradedMode            : DINT;     (* Mode: 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Failsafe Trip [-] *)
    (* --- Triad 4: CrankAngle [deg] --- *)
    r_TMR_Triad4_ChA_Value                : REAL;     (* Triad 4 Channel A conditioned reading [deg] *)
    r_TMR_Triad4_ChB_Value                : REAL;     (* Triad 4 Channel B conditioned reading [deg] *)
    r_TMR_Triad4_ChC_Value                : REAL;     (* Triad 4 Channel C conditioned reading [deg] *)
    r_TMR_Triad4_VotedValue               : REAL;     (* Triad 4 2oo3 median voted output [deg] *)
    r_TMR_Triad4_DiscrepancyThreshold     : REAL;     (* Discrepancy deviation trip limit [deg] *)
    r_TMR_Triad4_DiscrepancyMaxDuration   : REAL;     (* Time duration before channel is declared failed [s] *)
    r_TMR_Triad4_Timer_AB                 : REAL;     (* Channel A vs Channel B discrepancy integration timer [s] *)
    r_TMR_Triad4_Timer_BC                 : REAL;     (* Channel B vs Channel C discrepancy integration timer [s] *)
    r_TMR_Triad4_Timer_CA                 : REAL;     (* Channel C vs Channel A discrepancy integration timer [s] *)
    b_TMR_Triad4_DiscrepancyActive_AB     : BOOL;     (* Discrepancy active between ChA and ChB [-] *)
    b_TMR_Triad4_DiscrepancyActive_BC     : BOOL;     (* Discrepancy active between ChB and ChC [-] *)
    b_TMR_Triad4_DiscrepancyActive_CA     : BOOL;     (* Discrepancy active between ChC and ChA [-] *)
    b_TMR_Triad4_ChannelFailed_ChA        : BOOL;     (* Latched hardware sensor failure Channel A [-] *)
    b_TMR_Triad4_ChannelFailed_ChB        : BOOL;     (* Latched hardware sensor failure Channel B [-] *)
    b_TMR_Triad4_ChannelFailed_ChC        : BOOL;     (* Latched hardware sensor failure Channel C [-] *)
    di_TMR_Triad4_DegradedMode            : DINT;     (* Mode: 0=Healthy 2oo3, 1=Degraded 1oo2, 2=Failsafe Trip [-] *)

    (* ============================================================================================== *)
    (* SECTION 4: 8-POINT ACTIVE SERVO-HYDRAULIC DIE CUSHION CONTROLLER                            *)
    (* 8 Independent Blankholder Pins (P1..P8) with Dynamic Position/Tonnage Spline Profiling      *)
    (* ============================================================================================== *)
    r_CushionProfile_StrokeNodes            : ARRAY[1..10] OF REAL;     (* 10 Defined ram stroke position profile nodes [mm] *)
    r_CushionProfile_TargetForceMatrix      : ARRAY[1..8, 1..10] OF REAL; (* Dynamic blankholder force setpoint matrix [kN] *)
    r_CushionInstantTargetForce             : ARRAY[1..8] OF REAL;      (* Interpolated instantaneous force setpoint per pin [kN] *)
    r_CushionForceTrackingError             : ARRAY[1..8] OF REAL;      (* Tracking deviation per cushion pin cylinder [kN] *)
    r_CushionPID_IntegralState              : ARRAY[1..8] OF REAL;      (* Discrete integrator accumulator state per pin [kN*s] *)
    r_CushionPID_DerivativeState            : ARRAY[1..8] OF REAL;      (* Low-pass filtered derivative state per pin [kN/s] *)
    r_CushionPID_Kp                         : REAL;                     (* Proportional gain for cushion force loop [%/kN] *)
    r_CushionPID_Ki                         : REAL;                     (* Integral gain for cushion force loop [%/(kN*s)] *)
    r_CushionPID_Kd                         : REAL;                     (* Derivative gain for cushion force loop [%/(kN/s)] *)
    r_CushionPreAccelerationTravel          : REAL;                     (* Ram stroke distance before impact to initiate cushion pre-drop [mm] *)
    r_CushionPreAccelerationVelocity        : REAL;                     (* Synchronous downward velocity to suppress punch shock [mm/s] *)
    r_CushionDecompressionRampTime          : REAL;                     (* Time constant for blankholder decompression at BDC [s] *)
    r_CushionEjectionVelocity               : REAL;                     (* Controlled upward part lift velocity on return stroke [mm/s] *)
    r_CushionEjectionUpperLimit             : REAL;                     (* Bolster flush part ejection stroke limit [mm] *)
    b_CushionDecompressionComplete          : BOOL;                     (* Flag indicating cushion pressure safely dropped [-] *)
    b_CushionEjectionComplete               : BOOL;                     (* Flag indicating finished part lifted to transfer level [-] *)

    (* ============================================================================================== *)
    (* SECTION 5: ECCENTRIC OFF-CENTER LOAD DYNAMIC SLIDE TILT COMPENSATION                         *)
    (* 4-Corner Hydraulic Levelling (LF, RF, LR, RR) to suppress tool galling and die jamming      *)
    (* ============================================================================================== *)
    r_CornerCoord_X_LF                      : REAL;     (* LF corner bolster coordinate along X-axis (Pitch) [m] *)
    r_CornerCoord_Y_LF                      : REAL;     (* LF corner bolster coordinate along Y-axis (Clamp) [m] *)
    r_CornerCoord_X_RF                      : REAL;     (* RF corner bolster coordinate along X-axis [m] *)
    r_CornerCoord_Y_RF                      : REAL;     (* RF corner bolster coordinate along Y-axis [m] *)
    r_CornerCoord_X_LR                      : REAL;     (* LR corner bolster coordinate along X-axis [m] *)
    r_CornerCoord_Y_LR                      : REAL;     (* LR corner bolster coordinate along Y-axis [m] *)
    r_CornerCoord_X_RR                      : REAL;     (* RR corner bolster coordinate along X-axis [m] *)
    r_CornerCoord_Y_RR                      : REAL;     (* RR corner bolster coordinate along Y-axis [m] *)
    r_SlideTiltAngle_Roll_X                 : REAL;     (* Calculated slide roll tilt around Y-axis [mm/m] *)
    r_SlideTiltAngle_Pitch_Y                : REAL;     (* Calculated slide pitch tilt around X-axis [mm/m] *)
    r_SlideTiltAngle_Magnitude              : REAL;     (* Composite scalar tilt error magnitude [mm/m] *)
    r_TiltComp_Trim_LF                      : REAL;     (* Dynamic hydraulic differential trim for LF cylinder [%] *)
    r_TiltComp_Trim_RF                      : REAL;     (* Dynamic hydraulic differential trim for RF cylinder [%] *)
    r_TiltComp_Trim_LR                      : REAL;     (* Dynamic hydraulic differential trim for LR cylinder [%] *)
    r_TiltComp_Trim_RR                      : REAL;     (* Dynamic hydraulic differential trim for RR cylinder [%] *)
    r_TiltComp_Gain_Proportional            : REAL;     (* Active tilt leveling stiffness gain [%/(mm/m)] *)
    r_TiltComp_Gain_Derivative              : REAL;     (* Active tilt leveling damping rate gain [%/((mm/m)/s)] *)
    r_SlideTilt_Derivative_Roll             : REAL;     (* Differentiated roll tilt angular rate [(mm/m)/s] *)
    r_SlideTilt_Derivative_Pitch            : REAL;     (* Differentiated pitch tilt angular rate [(mm/m)/s] *)
    r_SlideTilt_Prev_Roll                   : REAL;     (* Previous cycle roll tilt state [mm/m] *)
    r_SlideTilt_Prev_Pitch                  : REAL;     (* Previous cycle pitch tilt state [mm/m] *)

    (* ============================================================================================== *)
    (* SECTION 6: MULTI-AXIS ELECTRONIC TRANSFER SERVO FEEDER SYNCHRONIZATION                      *)
    (* 3-Axis Electronic Cam (E-CAM) Tables with Dynamic Die Daylight Interference Checking         *)
    (* ============================================================================================== *)
    r_ECAM_MasterAngleNodes                 : ARRAY[1..16] OF REAL;     (* 16 Press virtual crankshaft master angles [0..360 deg] *)
    r_ECAM_Profile_X_Pitch                  : ARRAY[1..16] OF REAL;     (* Cam profile for X-axis transfer pitch stroke [mm] *)
    r_ECAM_Profile_Y_Clamp                  : ARRAY[1..16] OF REAL;     (* Cam profile for Y-axis tooling clamp stroke [mm] *)
    r_ECAM_Profile_Z_Lift                   : ARRAY[1..16] OF REAL;     (* Cam profile for Z-axis tooling lift stroke [mm] *)
    r_TransferTargetPosition_X              : REAL;                     (* Interpolated master target for X carriage [mm] *)
    r_TransferTargetPosition_Y              : REAL;                     (* Interpolated master target for Y grippers [mm] *)
    r_TransferTargetPosition_Z              : REAL;                     (* Interpolated master target for Z lift rail [mm] *)
    r_TransferTrackingError_X               : REAL;                     (* Actual vs target tracking position lag X [mm] *)
    r_TransferTrackingError_Y               : REAL;                     (* Actual vs target tracking position lag Y [mm] *)
    r_TransferTrackingError_Z               : REAL;                     (* Actual vs target tracking position lag Z [mm] *)
    r_TransferInterferenceAngle_Entry       : REAL;                     (* Virtual crank angle when tooling enters press daylight [deg] *)
    r_TransferInterferenceAngle_Exit        : REAL;                     (* Virtual crank angle when tooling must be fully evacuated [deg] *)
    r_TransferInterferenceSlideHeightMin    : REAL;                     (* Minimum slide clearance elevation required for transfer entry [mm] *)
    b_TransferInterferenceViolationRisk     : BOOL;                     (* Imminent collision risk between slide and transfer fingers [-] *)
    b_TransferEmergencyAbortLatched         : BOOL;                     (* Transfer abort latch active forcing emergency press halt [-] *)

    (* ============================================================================================== *)
    (* SECTION 7: DYNAMIC TONNAGE ENVELOPE & ULTRA-FAST HYDRAULIC RELIEF PROTECTION                *)
    (* Reverse Tonnage Stripping Shock & Catastrophic Overload Mitigation (<15 ms Decompress)       *)
    (* ============================================================================================== *)
    r_DynamicTonnageEnvelopeLimit           : REAL;     (* Instantaneous permissible gross stamping tonnage [kN] *)
    r_CornerTonnageLimit_Individual         : REAL;     (* Maximum allowable load per individual corner (7,000 kN max) [kN] *)
    r_ReverseTonnageMeasured                : REAL;     (* Dynamic upward stripping snap-through reverse shock force [kN] *)
    r_ReverseTonnageMaxAllowed              : REAL;     (* Maximum permissible reverse shock force (2,500 kN max) [kN] *)
    r_FastReliefTriggerDurationTimer        : REAL;     (* Monitored pulse open timer for fast decompression cartridge [s] *)
    r_FastReliefMaxDurationSetpoint         : REAL;     (* Maximum allowed fast relief open duration (e.g. 0.040s = 40ms) [s] *)
    b_FastReliefLatched                     : BOOL;     (* Hardware overtonnage trip latched state [-] *)

    (* ============================================================================================== *)
    (* SECTION 8: ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCK VARIABLES & DISCREPANCY TIMERS      *)
    (* Dual-Channel Redundant Cross-Monitoring, Safety Muting & Hydraulic Catcher Logic             *)
    (* ============================================================================================== *)
    b_DualChannelEStopHealthy               : BOOL;     (* Verified discrepancy-free E-Stop circuit status [-] *)
    b_DualChannelCurtainHealthy             : BOOL;     (* Verified discrepancy-free optical light curtain status [-] *)
    b_DualChannelGateHealthy                : BOOL;     (* Verified discrepancy-free tooling gate status [-] *)
    r_SafetyDiscrepancyTimer_EStop          : REAL;     (* Dual channel cross-check discrepancy timer for E-Stop [s] *)
    r_SafetyDiscrepancyTimer_Curtain        : REAL;     (* Dual channel cross-check discrepancy timer for light curtain [s] *)
    r_SafetyDiscrepancyTimer_Gate           : REAL;     (* Dual channel cross-check discrepancy timer for gate switches [s] *)
    r_SafetyDiscrepancyMaxLimit             : REAL;     (* Maximum allowable dual-channel skew duration (0.050s = 50ms) [s] *)
    b_SafetyMutingActive                    : BOOL;     (* Safety light curtain muting authorized during upward non-hazardous stroke [-] *)
    b_RamMechanicalCatchersCommand          : BOOL;     (* Solenoid pilot signal to engage/release slide safety catchers [-] *)
    b_RamDropDetectionFault                 : BOOL;     (* Unintended gravity downward drift detected while in halted state [-] *)
    r_RamHaltPositionBaseline              : REAL;     (* Latched slide position when stop commanded to detect gravity slip [mm] *)

    (* ============================================================================================== *)
    (* SECTION 9: 17-STAGE DETERMINISTIC PackML FINITE STATE MACHINE (FSM) VARIABLES               *)
    (* Conforming strictly to ANSI/ISA-TR88.00.02 Automated Press Line Standards                   *)
    (* ============================================================================================== *)
    di_PackML_TargetState                   : DINT;     (* Requested target PackML state [-] *)
    di_PackML_PreviousState                 : DINT;     (* Previous scan PackML state [-] *)
    r_PackML_StateDwellTimer                : REAL;     (* Elapsed continuous dwell timer in current state [s] *)
    r_PackML_StateTimeoutLimit              : REAL;     (* Maximum permissible transition duration timeout [s] *)
    b_PackML_StateTransitionComplete        : BOOL;     (* Internal flag indicating acting subroutines finished [-] *)
    di_PackML_SubStepIndex                  : DINT;     (* Internal step execution index within active state [-] *)
    r_CycleTimerCurrentStroke               : REAL;     (* Real-time execution timer for active press stroke [s] *)
    r_CycleTimerLastCompletedStroke         : REAL;     (* Measured duration of preceding completed stamping stroke [s] *)

    (* ============================================================================================== *)
    (* SECTION 10: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM RECORDS & HYSTERESIS STATES             *)
    (* 16 Core Multi-Tiered Process Monitoring Alarms (HH, H, L, LL)                                *)
    (* ============================================================================================== *)
    (* --- ISA-18.2 Alarm 01 Control Structures --- *)
    b_Alarm01_Trip_HH                     : BOOL;     (* Alarm 01 High-High Critical Trip [-] *)
    b_Alarm01_Warn_H                      : BOOL;     (* Alarm 01 High Warning [-] *)
    b_Alarm01_Warn_L                      : BOOL;     (* Alarm 01 Low Warning [-] *)
    b_Alarm01_Trip_LL                     : BOOL;     (* Alarm 01 Low-Low Critical Trip [-] *)
    b_Alarm01_Latched                     : BOOL;     (* Alarm 01 Latched Unacknowledged State [-] *)
    r_Alarm01_DebounceTimer_HH            : REAL;     (* Alarm 01 Debounce integration counter HH [s] *)
    r_Alarm01_DebounceTimer_H             : REAL;     (* Alarm 01 Debounce integration counter H [s] *)
    r_Alarm01_DebounceTimer_L             : REAL;     (* Alarm 01 Debounce integration counter L [s] *)
    r_Alarm01_DebounceTimer_LL            : REAL;     (* Alarm 01 Debounce integration counter LL [s] *)
    r_Alarm01_Threshold_HH                : REAL;     (* Alarm 01 Physical Trip Setpoint HH *)
    r_Alarm01_Threshold_H                 : REAL;     (* Alarm 01 Physical Warning Setpoint H *)
    r_Alarm01_Threshold_L                 : REAL;     (* Alarm 01 Physical Warning Setpoint L *)
    r_Alarm01_Threshold_LL                : REAL;     (* Alarm 01 Physical Trip Setpoint LL *)
    r_Alarm01_HysteresisBand              : REAL;     (* Alarm 01 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 02 Control Structures --- *)
    b_Alarm02_Trip_HH                     : BOOL;     (* Alarm 02 High-High Critical Trip [-] *)
    b_Alarm02_Warn_H                      : BOOL;     (* Alarm 02 High Warning [-] *)
    b_Alarm02_Warn_L                      : BOOL;     (* Alarm 02 Low Warning [-] *)
    b_Alarm02_Trip_LL                     : BOOL;     (* Alarm 02 Low-Low Critical Trip [-] *)
    b_Alarm02_Latched                     : BOOL;     (* Alarm 02 Latched Unacknowledged State [-] *)
    r_Alarm02_DebounceTimer_HH            : REAL;     (* Alarm 02 Debounce integration counter HH [s] *)
    r_Alarm02_DebounceTimer_H             : REAL;     (* Alarm 02 Debounce integration counter H [s] *)
    r_Alarm02_DebounceTimer_L             : REAL;     (* Alarm 02 Debounce integration counter L [s] *)
    r_Alarm02_DebounceTimer_LL            : REAL;     (* Alarm 02 Debounce integration counter LL [s] *)
    r_Alarm02_Threshold_HH                : REAL;     (* Alarm 02 Physical Trip Setpoint HH *)
    r_Alarm02_Threshold_H                 : REAL;     (* Alarm 02 Physical Warning Setpoint H *)
    r_Alarm02_Threshold_L                 : REAL;     (* Alarm 02 Physical Warning Setpoint L *)
    r_Alarm02_Threshold_LL                : REAL;     (* Alarm 02 Physical Trip Setpoint LL *)
    r_Alarm02_HysteresisBand              : REAL;     (* Alarm 02 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 03 Control Structures --- *)
    b_Alarm03_Trip_HH                     : BOOL;     (* Alarm 03 High-High Critical Trip [-] *)
    b_Alarm03_Warn_H                      : BOOL;     (* Alarm 03 High Warning [-] *)
    b_Alarm03_Warn_L                      : BOOL;     (* Alarm 03 Low Warning [-] *)
    b_Alarm03_Trip_LL                     : BOOL;     (* Alarm 03 Low-Low Critical Trip [-] *)
    b_Alarm03_Latched                     : BOOL;     (* Alarm 03 Latched Unacknowledged State [-] *)
    r_Alarm03_DebounceTimer_HH            : REAL;     (* Alarm 03 Debounce integration counter HH [s] *)
    r_Alarm03_DebounceTimer_H             : REAL;     (* Alarm 03 Debounce integration counter H [s] *)
    r_Alarm03_DebounceTimer_L             : REAL;     (* Alarm 03 Debounce integration counter L [s] *)
    r_Alarm03_DebounceTimer_LL            : REAL;     (* Alarm 03 Debounce integration counter LL [s] *)
    r_Alarm03_Threshold_HH                : REAL;     (* Alarm 03 Physical Trip Setpoint HH *)
    r_Alarm03_Threshold_H                 : REAL;     (* Alarm 03 Physical Warning Setpoint H *)
    r_Alarm03_Threshold_L                 : REAL;     (* Alarm 03 Physical Warning Setpoint L *)
    r_Alarm03_Threshold_LL                : REAL;     (* Alarm 03 Physical Trip Setpoint LL *)
    r_Alarm03_HysteresisBand              : REAL;     (* Alarm 03 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 04 Control Structures --- *)
    b_Alarm04_Trip_HH                     : BOOL;     (* Alarm 04 High-High Critical Trip [-] *)
    b_Alarm04_Warn_H                      : BOOL;     (* Alarm 04 High Warning [-] *)
    b_Alarm04_Warn_L                      : BOOL;     (* Alarm 04 Low Warning [-] *)
    b_Alarm04_Trip_LL                     : BOOL;     (* Alarm 04 Low-Low Critical Trip [-] *)
    b_Alarm04_Latched                     : BOOL;     (* Alarm 04 Latched Unacknowledged State [-] *)
    r_Alarm04_DebounceTimer_HH            : REAL;     (* Alarm 04 Debounce integration counter HH [s] *)
    r_Alarm04_DebounceTimer_H             : REAL;     (* Alarm 04 Debounce integration counter H [s] *)
    r_Alarm04_DebounceTimer_L             : REAL;     (* Alarm 04 Debounce integration counter L [s] *)
    r_Alarm04_DebounceTimer_LL            : REAL;     (* Alarm 04 Debounce integration counter LL [s] *)
    r_Alarm04_Threshold_HH                : REAL;     (* Alarm 04 Physical Trip Setpoint HH *)
    r_Alarm04_Threshold_H                 : REAL;     (* Alarm 04 Physical Warning Setpoint H *)
    r_Alarm04_Threshold_L                 : REAL;     (* Alarm 04 Physical Warning Setpoint L *)
    r_Alarm04_Threshold_LL                : REAL;     (* Alarm 04 Physical Trip Setpoint LL *)
    r_Alarm04_HysteresisBand              : REAL;     (* Alarm 04 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 05 Control Structures --- *)
    b_Alarm05_Trip_HH                     : BOOL;     (* Alarm 05 High-High Critical Trip [-] *)
    b_Alarm05_Warn_H                      : BOOL;     (* Alarm 05 High Warning [-] *)
    b_Alarm05_Warn_L                      : BOOL;     (* Alarm 05 Low Warning [-] *)
    b_Alarm05_Trip_LL                     : BOOL;     (* Alarm 05 Low-Low Critical Trip [-] *)
    b_Alarm05_Latched                     : BOOL;     (* Alarm 05 Latched Unacknowledged State [-] *)
    r_Alarm05_DebounceTimer_HH            : REAL;     (* Alarm 05 Debounce integration counter HH [s] *)
    r_Alarm05_DebounceTimer_H             : REAL;     (* Alarm 05 Debounce integration counter H [s] *)
    r_Alarm05_DebounceTimer_L             : REAL;     (* Alarm 05 Debounce integration counter L [s] *)
    r_Alarm05_DebounceTimer_LL            : REAL;     (* Alarm 05 Debounce integration counter LL [s] *)
    r_Alarm05_Threshold_HH                : REAL;     (* Alarm 05 Physical Trip Setpoint HH *)
    r_Alarm05_Threshold_H                 : REAL;     (* Alarm 05 Physical Warning Setpoint H *)
    r_Alarm05_Threshold_L                 : REAL;     (* Alarm 05 Physical Warning Setpoint L *)
    r_Alarm05_Threshold_LL                : REAL;     (* Alarm 05 Physical Trip Setpoint LL *)
    r_Alarm05_HysteresisBand              : REAL;     (* Alarm 05 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 06 Control Structures --- *)
    b_Alarm06_Trip_HH                     : BOOL;     (* Alarm 06 High-High Critical Trip [-] *)
    b_Alarm06_Warn_H                      : BOOL;     (* Alarm 06 High Warning [-] *)
    b_Alarm06_Warn_L                      : BOOL;     (* Alarm 06 Low Warning [-] *)
    b_Alarm06_Trip_LL                     : BOOL;     (* Alarm 06 Low-Low Critical Trip [-] *)
    b_Alarm06_Latched                     : BOOL;     (* Alarm 06 Latched Unacknowledged State [-] *)
    r_Alarm06_DebounceTimer_HH            : REAL;     (* Alarm 06 Debounce integration counter HH [s] *)
    r_Alarm06_DebounceTimer_H             : REAL;     (* Alarm 06 Debounce integration counter H [s] *)
    r_Alarm06_DebounceTimer_L             : REAL;     (* Alarm 06 Debounce integration counter L [s] *)
    r_Alarm06_DebounceTimer_LL            : REAL;     (* Alarm 06 Debounce integration counter LL [s] *)
    r_Alarm06_Threshold_HH                : REAL;     (* Alarm 06 Physical Trip Setpoint HH *)
    r_Alarm06_Threshold_H                 : REAL;     (* Alarm 06 Physical Warning Setpoint H *)
    r_Alarm06_Threshold_L                 : REAL;     (* Alarm 06 Physical Warning Setpoint L *)
    r_Alarm06_Threshold_LL                : REAL;     (* Alarm 06 Physical Trip Setpoint LL *)
    r_Alarm06_HysteresisBand              : REAL;     (* Alarm 06 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 07 Control Structures --- *)
    b_Alarm07_Trip_HH                     : BOOL;     (* Alarm 07 High-High Critical Trip [-] *)
    b_Alarm07_Warn_H                      : BOOL;     (* Alarm 07 High Warning [-] *)
    b_Alarm07_Warn_L                      : BOOL;     (* Alarm 07 Low Warning [-] *)
    b_Alarm07_Trip_LL                     : BOOL;     (* Alarm 07 Low-Low Critical Trip [-] *)
    b_Alarm07_Latched                     : BOOL;     (* Alarm 07 Latched Unacknowledged State [-] *)
    r_Alarm07_DebounceTimer_HH            : REAL;     (* Alarm 07 Debounce integration counter HH [s] *)
    r_Alarm07_DebounceTimer_H             : REAL;     (* Alarm 07 Debounce integration counter H [s] *)
    r_Alarm07_DebounceTimer_L             : REAL;     (* Alarm 07 Debounce integration counter L [s] *)
    r_Alarm07_DebounceTimer_LL            : REAL;     (* Alarm 07 Debounce integration counter LL [s] *)
    r_Alarm07_Threshold_HH                : REAL;     (* Alarm 07 Physical Trip Setpoint HH *)
    r_Alarm07_Threshold_H                 : REAL;     (* Alarm 07 Physical Warning Setpoint H *)
    r_Alarm07_Threshold_L                 : REAL;     (* Alarm 07 Physical Warning Setpoint L *)
    r_Alarm07_Threshold_LL                : REAL;     (* Alarm 07 Physical Trip Setpoint LL *)
    r_Alarm07_HysteresisBand              : REAL;     (* Alarm 07 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 08 Control Structures --- *)
    b_Alarm08_Trip_HH                     : BOOL;     (* Alarm 08 High-High Critical Trip [-] *)
    b_Alarm08_Warn_H                      : BOOL;     (* Alarm 08 High Warning [-] *)
    b_Alarm08_Warn_L                      : BOOL;     (* Alarm 08 Low Warning [-] *)
    b_Alarm08_Trip_LL                     : BOOL;     (* Alarm 08 Low-Low Critical Trip [-] *)
    b_Alarm08_Latched                     : BOOL;     (* Alarm 08 Latched Unacknowledged State [-] *)
    r_Alarm08_DebounceTimer_HH            : REAL;     (* Alarm 08 Debounce integration counter HH [s] *)
    r_Alarm08_DebounceTimer_H             : REAL;     (* Alarm 08 Debounce integration counter H [s] *)
    r_Alarm08_DebounceTimer_L             : REAL;     (* Alarm 08 Debounce integration counter L [s] *)
    r_Alarm08_DebounceTimer_LL            : REAL;     (* Alarm 08 Debounce integration counter LL [s] *)
    r_Alarm08_Threshold_HH                : REAL;     (* Alarm 08 Physical Trip Setpoint HH *)
    r_Alarm08_Threshold_H                 : REAL;     (* Alarm 08 Physical Warning Setpoint H *)
    r_Alarm08_Threshold_L                 : REAL;     (* Alarm 08 Physical Warning Setpoint L *)
    r_Alarm08_Threshold_LL                : REAL;     (* Alarm 08 Physical Trip Setpoint LL *)
    r_Alarm08_HysteresisBand              : REAL;     (* Alarm 08 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 09 Control Structures --- *)
    b_Alarm09_Trip_HH                     : BOOL;     (* Alarm 09 High-High Critical Trip [-] *)
    b_Alarm09_Warn_H                      : BOOL;     (* Alarm 09 High Warning [-] *)
    b_Alarm09_Warn_L                      : BOOL;     (* Alarm 09 Low Warning [-] *)
    b_Alarm09_Trip_LL                     : BOOL;     (* Alarm 09 Low-Low Critical Trip [-] *)
    b_Alarm09_Latched                     : BOOL;     (* Alarm 09 Latched Unacknowledged State [-] *)
    r_Alarm09_DebounceTimer_HH            : REAL;     (* Alarm 09 Debounce integration counter HH [s] *)
    r_Alarm09_DebounceTimer_H             : REAL;     (* Alarm 09 Debounce integration counter H [s] *)
    r_Alarm09_DebounceTimer_L             : REAL;     (* Alarm 09 Debounce integration counter L [s] *)
    r_Alarm09_DebounceTimer_LL            : REAL;     (* Alarm 09 Debounce integration counter LL [s] *)
    r_Alarm09_Threshold_HH                : REAL;     (* Alarm 09 Physical Trip Setpoint HH *)
    r_Alarm09_Threshold_H                 : REAL;     (* Alarm 09 Physical Warning Setpoint H *)
    r_Alarm09_Threshold_L                 : REAL;     (* Alarm 09 Physical Warning Setpoint L *)
    r_Alarm09_Threshold_LL                : REAL;     (* Alarm 09 Physical Trip Setpoint LL *)
    r_Alarm09_HysteresisBand              : REAL;     (* Alarm 09 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 10 Control Structures --- *)
    b_Alarm10_Trip_HH                     : BOOL;     (* Alarm 10 High-High Critical Trip [-] *)
    b_Alarm10_Warn_H                      : BOOL;     (* Alarm 10 High Warning [-] *)
    b_Alarm10_Warn_L                      : BOOL;     (* Alarm 10 Low Warning [-] *)
    b_Alarm10_Trip_LL                     : BOOL;     (* Alarm 10 Low-Low Critical Trip [-] *)
    b_Alarm10_Latched                     : BOOL;     (* Alarm 10 Latched Unacknowledged State [-] *)
    r_Alarm10_DebounceTimer_HH            : REAL;     (* Alarm 10 Debounce integration counter HH [s] *)
    r_Alarm10_DebounceTimer_H             : REAL;     (* Alarm 10 Debounce integration counter H [s] *)
    r_Alarm10_DebounceTimer_L             : REAL;     (* Alarm 10 Debounce integration counter L [s] *)
    r_Alarm10_DebounceTimer_LL            : REAL;     (* Alarm 10 Debounce integration counter LL [s] *)
    r_Alarm10_Threshold_HH                : REAL;     (* Alarm 10 Physical Trip Setpoint HH *)
    r_Alarm10_Threshold_H                 : REAL;     (* Alarm 10 Physical Warning Setpoint H *)
    r_Alarm10_Threshold_L                 : REAL;     (* Alarm 10 Physical Warning Setpoint L *)
    r_Alarm10_Threshold_LL                : REAL;     (* Alarm 10 Physical Trip Setpoint LL *)
    r_Alarm10_HysteresisBand              : REAL;     (* Alarm 10 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 11 Control Structures --- *)
    b_Alarm11_Trip_HH                     : BOOL;     (* Alarm 11 High-High Critical Trip [-] *)
    b_Alarm11_Warn_H                      : BOOL;     (* Alarm 11 High Warning [-] *)
    b_Alarm11_Warn_L                      : BOOL;     (* Alarm 11 Low Warning [-] *)
    b_Alarm11_Trip_LL                     : BOOL;     (* Alarm 11 Low-Low Critical Trip [-] *)
    b_Alarm11_Latched                     : BOOL;     (* Alarm 11 Latched Unacknowledged State [-] *)
    r_Alarm11_DebounceTimer_HH            : REAL;     (* Alarm 11 Debounce integration counter HH [s] *)
    r_Alarm11_DebounceTimer_H             : REAL;     (* Alarm 11 Debounce integration counter H [s] *)
    r_Alarm11_DebounceTimer_L             : REAL;     (* Alarm 11 Debounce integration counter L [s] *)
    r_Alarm11_DebounceTimer_LL            : REAL;     (* Alarm 11 Debounce integration counter LL [s] *)
    r_Alarm11_Threshold_HH                : REAL;     (* Alarm 11 Physical Trip Setpoint HH *)
    r_Alarm11_Threshold_H                 : REAL;     (* Alarm 11 Physical Warning Setpoint H *)
    r_Alarm11_Threshold_L                 : REAL;     (* Alarm 11 Physical Warning Setpoint L *)
    r_Alarm11_Threshold_LL                : REAL;     (* Alarm 11 Physical Trip Setpoint LL *)
    r_Alarm11_HysteresisBand              : REAL;     (* Alarm 11 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 12 Control Structures --- *)
    b_Alarm12_Trip_HH                     : BOOL;     (* Alarm 12 High-High Critical Trip [-] *)
    b_Alarm12_Warn_H                      : BOOL;     (* Alarm 12 High Warning [-] *)
    b_Alarm12_Warn_L                      : BOOL;     (* Alarm 12 Low Warning [-] *)
    b_Alarm12_Trip_LL                     : BOOL;     (* Alarm 12 Low-Low Critical Trip [-] *)
    b_Alarm12_Latched                     : BOOL;     (* Alarm 12 Latched Unacknowledged State [-] *)
    r_Alarm12_DebounceTimer_HH            : REAL;     (* Alarm 12 Debounce integration counter HH [s] *)
    r_Alarm12_DebounceTimer_H             : REAL;     (* Alarm 12 Debounce integration counter H [s] *)
    r_Alarm12_DebounceTimer_L             : REAL;     (* Alarm 12 Debounce integration counter L [s] *)
    r_Alarm12_DebounceTimer_LL            : REAL;     (* Alarm 12 Debounce integration counter LL [s] *)
    r_Alarm12_Threshold_HH                : REAL;     (* Alarm 12 Physical Trip Setpoint HH *)
    r_Alarm12_Threshold_H                 : REAL;     (* Alarm 12 Physical Warning Setpoint H *)
    r_Alarm12_Threshold_L                 : REAL;     (* Alarm 12 Physical Warning Setpoint L *)
    r_Alarm12_Threshold_LL                : REAL;     (* Alarm 12 Physical Trip Setpoint LL *)
    r_Alarm12_HysteresisBand              : REAL;     (* Alarm 12 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 13 Control Structures --- *)
    b_Alarm13_Trip_HH                     : BOOL;     (* Alarm 13 High-High Critical Trip [-] *)
    b_Alarm13_Warn_H                      : BOOL;     (* Alarm 13 High Warning [-] *)
    b_Alarm13_Warn_L                      : BOOL;     (* Alarm 13 Low Warning [-] *)
    b_Alarm13_Trip_LL                     : BOOL;     (* Alarm 13 Low-Low Critical Trip [-] *)
    b_Alarm13_Latched                     : BOOL;     (* Alarm 13 Latched Unacknowledged State [-] *)
    r_Alarm13_DebounceTimer_HH            : REAL;     (* Alarm 13 Debounce integration counter HH [s] *)
    r_Alarm13_DebounceTimer_H             : REAL;     (* Alarm 13 Debounce integration counter H [s] *)
    r_Alarm13_DebounceTimer_L             : REAL;     (* Alarm 13 Debounce integration counter L [s] *)
    r_Alarm13_DebounceTimer_LL            : REAL;     (* Alarm 13 Debounce integration counter LL [s] *)
    r_Alarm13_Threshold_HH                : REAL;     (* Alarm 13 Physical Trip Setpoint HH *)
    r_Alarm13_Threshold_H                 : REAL;     (* Alarm 13 Physical Warning Setpoint H *)
    r_Alarm13_Threshold_L                 : REAL;     (* Alarm 13 Physical Warning Setpoint L *)
    r_Alarm13_Threshold_LL                : REAL;     (* Alarm 13 Physical Trip Setpoint LL *)
    r_Alarm13_HysteresisBand              : REAL;     (* Alarm 13 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 14 Control Structures --- *)
    b_Alarm14_Trip_HH                     : BOOL;     (* Alarm 14 High-High Critical Trip [-] *)
    b_Alarm14_Warn_H                      : BOOL;     (* Alarm 14 High Warning [-] *)
    b_Alarm14_Warn_L                      : BOOL;     (* Alarm 14 Low Warning [-] *)
    b_Alarm14_Trip_LL                     : BOOL;     (* Alarm 14 Low-Low Critical Trip [-] *)
    b_Alarm14_Latched                     : BOOL;     (* Alarm 14 Latched Unacknowledged State [-] *)
    r_Alarm14_DebounceTimer_HH            : REAL;     (* Alarm 14 Debounce integration counter HH [s] *)
    r_Alarm14_DebounceTimer_H             : REAL;     (* Alarm 14 Debounce integration counter H [s] *)
    r_Alarm14_DebounceTimer_L             : REAL;     (* Alarm 14 Debounce integration counter L [s] *)
    r_Alarm14_DebounceTimer_LL            : REAL;     (* Alarm 14 Debounce integration counter LL [s] *)
    r_Alarm14_Threshold_HH                : REAL;     (* Alarm 14 Physical Trip Setpoint HH *)
    r_Alarm14_Threshold_H                 : REAL;     (* Alarm 14 Physical Warning Setpoint H *)
    r_Alarm14_Threshold_L                 : REAL;     (* Alarm 14 Physical Warning Setpoint L *)
    r_Alarm14_Threshold_LL                : REAL;     (* Alarm 14 Physical Trip Setpoint LL *)
    r_Alarm14_HysteresisBand              : REAL;     (* Alarm 14 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 15 Control Structures --- *)
    b_Alarm15_Trip_HH                     : BOOL;     (* Alarm 15 High-High Critical Trip [-] *)
    b_Alarm15_Warn_H                      : BOOL;     (* Alarm 15 High Warning [-] *)
    b_Alarm15_Warn_L                      : BOOL;     (* Alarm 15 Low Warning [-] *)
    b_Alarm15_Trip_LL                     : BOOL;     (* Alarm 15 Low-Low Critical Trip [-] *)
    b_Alarm15_Latched                     : BOOL;     (* Alarm 15 Latched Unacknowledged State [-] *)
    r_Alarm15_DebounceTimer_HH            : REAL;     (* Alarm 15 Debounce integration counter HH [s] *)
    r_Alarm15_DebounceTimer_H             : REAL;     (* Alarm 15 Debounce integration counter H [s] *)
    r_Alarm15_DebounceTimer_L             : REAL;     (* Alarm 15 Debounce integration counter L [s] *)
    r_Alarm15_DebounceTimer_LL            : REAL;     (* Alarm 15 Debounce integration counter LL [s] *)
    r_Alarm15_Threshold_HH                : REAL;     (* Alarm 15 Physical Trip Setpoint HH *)
    r_Alarm15_Threshold_H                 : REAL;     (* Alarm 15 Physical Warning Setpoint H *)
    r_Alarm15_Threshold_L                 : REAL;     (* Alarm 15 Physical Warning Setpoint L *)
    r_Alarm15_Threshold_LL                : REAL;     (* Alarm 15 Physical Trip Setpoint LL *)
    r_Alarm15_HysteresisBand              : REAL;     (* Alarm 15 Deadband hysteresis magnitude *)
    (* --- ISA-18.2 Alarm 16 Control Structures --- *)
    b_Alarm16_Trip_HH                     : BOOL;     (* Alarm 16 High-High Critical Trip [-] *)
    b_Alarm16_Warn_H                      : BOOL;     (* Alarm 16 High Warning [-] *)
    b_Alarm16_Warn_L                      : BOOL;     (* Alarm 16 Low Warning [-] *)
    b_Alarm16_Trip_LL                     : BOOL;     (* Alarm 16 Low-Low Critical Trip [-] *)
    b_Alarm16_Latched                     : BOOL;     (* Alarm 16 Latched Unacknowledged State [-] *)
    r_Alarm16_DebounceTimer_HH            : REAL;     (* Alarm 16 Debounce integration counter HH [s] *)
    r_Alarm16_DebounceTimer_H             : REAL;     (* Alarm 16 Debounce integration counter H [s] *)
    r_Alarm16_DebounceTimer_L             : REAL;     (* Alarm 16 Debounce integration counter L [s] *)
    r_Alarm16_DebounceTimer_LL            : REAL;     (* Alarm 16 Debounce integration counter LL [s] *)
    r_Alarm16_Threshold_HH                : REAL;     (* Alarm 16 Physical Trip Setpoint HH *)
    r_Alarm16_Threshold_H                 : REAL;     (* Alarm 16 Physical Warning Setpoint H *)
    r_Alarm16_Threshold_L                 : REAL;     (* Alarm 16 Physical Warning Setpoint L *)
    r_Alarm16_Threshold_LL                : REAL;     (* Alarm 16 Physical Trip Setpoint LL *)
    r_Alarm16_HysteresisBand              : REAL;     (* Alarm 16 Deadband hysteresis magnitude *)

    (* ============================================================================================== *)
    (* SECTION 11: ROLLING 50-STROKE STATISTICAL PROCESS CONTROL (SPC) BUFFERS                      *)
    (* Circular Buffers & Capability Metrics: Peak Tonnage, Cushion Force, Slide Tilt, Clearance     *)
    (* ============================================================================================== *)
    di_SPC_BufferHeadIndex                  : DINT;     (* Circular buffer write index [1..50] [-] *)
    di_SPC_TotalStrokesLogged               : DINT;     (* Count of completed valid production strokes logged [-] *)
    r_SPC_Buffer_PeakTonnage                : ARRAY[1..50] OF REAL;     (* Rolling 50-stroke peak stamping tonnage buffer [kN] *)
    r_SPC_Buffer_CushionForce               : ARRAY[1..50] OF REAL;     (* Rolling 50-stroke peak cushion clamp force buffer [kN] *)
    r_SPC_Buffer_SlideTilt                  : ARRAY[1..50] OF REAL;     (* Rolling 50-stroke peak slide tilt deviation buffer [mm/m] *)
    r_SPC_Buffer_TransferClearance          : ARRAY[1..50] OF REAL;     (* Rolling 50-stroke minimum transfer clearance buffer [mm] *)
    r_SPC_PeakTonnage_USL                   : REAL;     (* Upper Specification Limit for peak tonnage [kN] *)
    r_SPC_PeakTonnage_LSL                   : REAL;     (* Lower Specification Limit for peak tonnage [kN] *)
    r_SPC_CushionForce_USL                  : REAL;     (* Upper Specification Limit for cushion force [kN] *)
    r_SPC_CushionForce_LSL                  : REAL;     (* Lower Specification Limit for cushion force [kN] *)
    r_SPC_SlideTilt_USL                     : REAL;     (* Upper Specification Limit for slide tilt deviation [mm/m] *)
    r_SPC_TransferClearance_LSL             : REAL;     (* Lower Specification Limit for transfer clearance margin [mm] *)
    r_SPC_Accumulator_Sum                   : REAL;     (* Scratch accumulator for rolling statistical sum [-] *)
    r_SPC_Accumulator_SumSquares            : REAL;     (* Scratch accumulator for rolling sum of squared residuals [-] *)
    r_SPC_VarianceCalculated                : REAL;     (* Rolling sample statistical variance [-] *)
    r_SPC_NewtonRaphson_SqrtEstimate        : REAL;     (* Scratch variable for Newton-Raphson square root root-finding [-] *)

    (* ============================================================================================== *)
    (* SECTION 12: GENERAL LOOP INDICES, TEMPORARY VARIABLES & INITIALIZATION LATCHES               *)
    (* ============================================================================================== *)
    b_ColdStartInitialized                  : BOOL;     (* Cold-start matrix and calibration initialization latch [-] *)
    di_LoopIndex_i                          : DINT;     (* General primary matrix/array iteration loop index [-] *)
    di_LoopIndex_j                          : DINT;     (* General secondary matrix/array iteration loop index [-] *)
    di_LoopIndex_k                          : DINT;     (* General tertiary prediction horizon iteration loop index [-] *)
    di_PGD_IterationCounter                 : DINT;     (* PGD unrolled solver iteration counter [-] *)
    r_TempScalar_A                          : REAL;     (* Scratchpad temporary real scalar calculation register A [-] *)
    r_TempScalar_B                          : REAL;     (* Scratchpad temporary real scalar calculation register B [-] *)
    r_TempScalar_C                          : REAL;     (* Scratchpad temporary real scalar calculation register C [-] *)
    r_TempScalar_D                          : REAL;     (* Scratchpad temporary real scalar calculation register D [-] *)
    r_InterpolationFraction                 : REAL;     (* Linear spline interpolation weight ratio [0.0..1.0] [-] *)
    di_InterpolationIndex                   : DINT;     (* Table lookup bracket index [-] *)
END_VAR

(* ============================================================================================== *)
(* PHASE 0: COLD-START CALIBRATION, STATE-SPACE MATRICES, MPC WEIGHTS & PROFILE INITIALIZATION   *)
(* Executed deterministically on first PLC scan cycle or after hardware cold reset.              *)
(* ============================================================================================== *)
IF NOT b_ColdStartInitialized THEN

    (* --- 0.1 Discrete 8x8 State-Space Transition Matrix A (Sample Time Ts = 0.002s) --- *)
    a_StateMatrix_A[1, 1] := 0.9850000;
    a_StateMatrix_A[1, 2] := 0.0020000;
    a_StateMatrix_A[1, 3] := 0.0001200;
    a_StateMatrix_A[1, 4] := 0.0000000;
    a_StateMatrix_A[1, 5] := 0.0000000;
    a_StateMatrix_A[1, 6] := -0.0000500;
    a_StateMatrix_A[1, 7] := 0.0000000;
    a_StateMatrix_A[1, 8] := 0.0000000;
    a_StateMatrix_A[2, 1] := -12.4500000;
    a_StateMatrix_A[2, 2] := 0.9420000;
    a_StateMatrix_A[2, 3] := 0.0580000;
    a_StateMatrix_A[2, 4] := -0.1500000;
    a_StateMatrix_A[2, 5] := -0.1200000;
    a_StateMatrix_A[2, 6] := -0.0240000;
    a_StateMatrix_A[2, 7] := 0.0000000;
    a_StateMatrix_A[2, 8] := 0.0000000;
    a_StateMatrix_A[3, 1] := -0.0450000;
    a_StateMatrix_A[3, 2] := -0.3200000;
    a_StateMatrix_A[3, 3] := 0.9650000;
    a_StateMatrix_A[3, 4] := 0.0000000;
    a_StateMatrix_A[3, 5] := 0.0000000;
    a_StateMatrix_A[3, 6] := 0.0180000;
    a_StateMatrix_A[3, 7] := 0.0000000;
    a_StateMatrix_A[3, 8] := -0.0012000;
    a_StateMatrix_A[4, 1] := 0.0000000;
    a_StateMatrix_A[4, 2] := 0.0000000;
    a_StateMatrix_A[4, 3] := 0.0000000;
    a_StateMatrix_A[4, 4] := 0.9780000;
    a_StateMatrix_A[4, 5] := 0.0018000;
    a_StateMatrix_A[4, 6] := -0.0001500;
    a_StateMatrix_A[4, 7] := 0.0000000;
    a_StateMatrix_A[4, 8] := 0.0000000;
    a_StateMatrix_A[5, 1] := 0.0000000;
    a_StateMatrix_A[5, 2] := 0.0000000;
    a_StateMatrix_A[5, 3] := 0.0000000;
    a_StateMatrix_A[5, 4] := 0.0012000;
    a_StateMatrix_A[5, 5] := 0.9760000;
    a_StateMatrix_A[5, 6] := -0.0001200;
    a_StateMatrix_A[5, 7] := 0.0000000;
    a_StateMatrix_A[5, 8] := 0.0000000;
    a_StateMatrix_A[6, 1] := 0.0150000;
    a_StateMatrix_A[6, 2] := 0.0850000;
    a_StateMatrix_A[6, 3] := -0.0350000;
    a_StateMatrix_A[6, 4] := -0.0220000;
    a_StateMatrix_A[6, 5] := -0.0180000;
    a_StateMatrix_A[6, 6] := 0.9520000;
    a_StateMatrix_A[6, 7] := 0.0000000;
    a_StateMatrix_A[6, 8] := 0.0000000;
    a_StateMatrix_A[7, 1] := 0.0000000;
    a_StateMatrix_A[7, 2] := 0.0000000;
    a_StateMatrix_A[7, 3] := 0.0000000;
    a_StateMatrix_A[7, 4] := 0.0000000;
    a_StateMatrix_A[7, 5] := 0.0000000;
    a_StateMatrix_A[7, 6] := 0.0000000;
    a_StateMatrix_A[7, 7] := 0.9820000;
    a_StateMatrix_A[7, 8] := 0.0000000;
    a_StateMatrix_A[8, 1] := 0.0000000;
    a_StateMatrix_A[8, 2] := 0.0000000;
    a_StateMatrix_A[8, 3] := 0.0004500;
    a_StateMatrix_A[8, 4] := 0.0000000;
    a_StateMatrix_A[8, 5] := 0.0000000;
    a_StateMatrix_A[8, 6] := 0.0002800;
    a_StateMatrix_A[8, 7] := 0.0000000;
    a_StateMatrix_A[8, 8] := 0.9985000;

    (* --- 0.2 Discrete 8x8 Input Control Coupling Matrix B --- *)
    b_InputMatrix_B[1, 1] := 0.0004500;
    b_InputMatrix_B[1, 2] := 0.0004500;
    b_InputMatrix_B[1, 3] := 0.0004500;
    b_InputMatrix_B[1, 4] := 0.0004500;
    b_InputMatrix_B[1, 5] := 0.0000000;
    b_InputMatrix_B[1, 6] := 0.0000000;
    b_InputMatrix_B[1, 7] := 0.0000000;
    b_InputMatrix_B[1, 8] := 0.0000000;
    b_InputMatrix_B[2, 1] := 0.4250000;
    b_InputMatrix_B[2, 2] := 0.4250000;
    b_InputMatrix_B[2, 3] := 0.4250000;
    b_InputMatrix_B[2, 4] := 0.4250000;
    b_InputMatrix_B[2, 5] := -0.0850000;
    b_InputMatrix_B[2, 6] := 0.0000000;
    b_InputMatrix_B[2, 7] := 0.0000000;
    b_InputMatrix_B[2, 8] := 0.0000000;
    b_InputMatrix_B[3, 1] := 1.8500000;
    b_InputMatrix_B[3, 2] := 1.8500000;
    b_InputMatrix_B[3, 3] := 1.8500000;
    b_InputMatrix_B[3, 4] := 1.8500000;
    b_InputMatrix_B[3, 5] := 0.1200000;
    b_InputMatrix_B[3, 6] := 0.0000000;
    b_InputMatrix_B[3, 7] := 0.0000000;
    b_InputMatrix_B[3, 8] := -0.0150000;
    b_InputMatrix_B[4, 1] := 0.1850000;
    b_InputMatrix_B[4, 2] := -0.1850000;
    b_InputMatrix_B[4, 3] := 0.1850000;
    b_InputMatrix_B[4, 4] := -0.1850000;
    b_InputMatrix_B[4, 5] := 0.0000000;
    b_InputMatrix_B[4, 6] := 0.0950000;
    b_InputMatrix_B[4, 7] := 0.0000000;
    b_InputMatrix_B[4, 8] := 0.0000000;
    b_InputMatrix_B[5, 1] := 0.1450000;
    b_InputMatrix_B[5, 2] := 0.1450000;
    b_InputMatrix_B[5, 3] := -0.1450000;
    b_InputMatrix_B[5, 4] := -0.1450000;
    b_InputMatrix_B[5, 5] := 0.0000000;
    b_InputMatrix_B[5, 6] := 0.0750000;
    b_InputMatrix_B[5, 7] := 0.0000000;
    b_InputMatrix_B[5, 8] := 0.0000000;
    b_InputMatrix_B[6, 1] := -0.0520000;
    b_InputMatrix_B[6, 2] := -0.0520000;
    b_InputMatrix_B[6, 3] := -0.0520000;
    b_InputMatrix_B[6, 4] := -0.0520000;
    b_InputMatrix_B[6, 5] := 0.8800000;
    b_InputMatrix_B[6, 6] := 0.0450000;
    b_InputMatrix_B[6, 7] := 0.0000000;
    b_InputMatrix_B[6, 8] := 0.0000000;
    b_InputMatrix_B[7, 1] := 0.0000000;
    b_InputMatrix_B[7, 2] := 0.0000000;
    b_InputMatrix_B[7, 3] := 0.0000000;
    b_InputMatrix_B[7, 4] := 0.0000000;
    b_InputMatrix_B[7, 5] := 0.0000000;
    b_InputMatrix_B[7, 6] := 0.0000000;
    b_InputMatrix_B[7, 7] := 0.2450000;
    b_InputMatrix_B[7, 8] := 0.0000000;
    b_InputMatrix_B[8, 1] := 0.0001000;
    b_InputMatrix_B[8, 2] := 0.0001000;
    b_InputMatrix_B[8, 3] := 0.0001000;
    b_InputMatrix_B[8, 4] := 0.0001000;
    b_InputMatrix_B[8, 5] := 0.0000500;
    b_InputMatrix_B[8, 6] := 0.0000000;
    b_InputMatrix_B[8, 7] := 0.0000000;
    b_InputMatrix_B[8, 8] := -0.0085000;

    (* --- 0.3 Discrete 8x8 State-to-Measurement Output Matrix C --- *)
    c_OutputMatrix_C[1, 1] := 1.0000000;
    c_OutputMatrix_C[1, 2] := 0.0000000;
    c_OutputMatrix_C[1, 3] := 0.0000000;
    c_OutputMatrix_C[1, 4] := 0.0000000;
    c_OutputMatrix_C[1, 5] := 0.0000000;
    c_OutputMatrix_C[1, 6] := 0.0000000;
    c_OutputMatrix_C[1, 7] := 0.0000000;
    c_OutputMatrix_C[1, 8] := 0.0000000;
    c_OutputMatrix_C[2, 1] := 0.0000000;
    c_OutputMatrix_C[2, 2] := 1.0000000;
    c_OutputMatrix_C[2, 3] := 0.0000000;
    c_OutputMatrix_C[2, 4] := 0.0000000;
    c_OutputMatrix_C[2, 5] := 0.0000000;
    c_OutputMatrix_C[2, 6] := 0.0000000;
    c_OutputMatrix_C[2, 7] := 0.0000000;
    c_OutputMatrix_C[2, 8] := 0.0000000;
    c_OutputMatrix_C[3, 1] := 0.0000000;
    c_OutputMatrix_C[3, 2] := 0.0000000;
    c_OutputMatrix_C[3, 3] := 1.0000000;
    c_OutputMatrix_C[3, 4] := 0.0000000;
    c_OutputMatrix_C[3, 5] := 0.0000000;
    c_OutputMatrix_C[3, 6] := 0.0000000;
    c_OutputMatrix_C[3, 7] := 0.0000000;
    c_OutputMatrix_C[3, 8] := 0.0000000;
    c_OutputMatrix_C[4, 1] := 0.0000000;
    c_OutputMatrix_C[4, 2] := 0.0000000;
    c_OutputMatrix_C[4, 3] := 0.0000000;
    c_OutputMatrix_C[4, 4] := 1.0000000;
    c_OutputMatrix_C[4, 5] := 0.0000000;
    c_OutputMatrix_C[4, 6] := 0.0000000;
    c_OutputMatrix_C[4, 7] := 0.0000000;
    c_OutputMatrix_C[4, 8] := 0.0000000;
    c_OutputMatrix_C[5, 1] := 0.0000000;
    c_OutputMatrix_C[5, 2] := 0.0000000;
    c_OutputMatrix_C[5, 3] := 0.0000000;
    c_OutputMatrix_C[5, 4] := 0.0000000;
    c_OutputMatrix_C[5, 5] := 1.0000000;
    c_OutputMatrix_C[5, 6] := 0.0000000;
    c_OutputMatrix_C[5, 7] := 0.0000000;
    c_OutputMatrix_C[5, 8] := 0.0000000;
    c_OutputMatrix_C[6, 1] := 0.0000000;
    c_OutputMatrix_C[6, 2] := 0.0000000;
    c_OutputMatrix_C[6, 3] := 0.0000000;
    c_OutputMatrix_C[6, 4] := 0.0000000;
    c_OutputMatrix_C[6, 5] := 0.0000000;
    c_OutputMatrix_C[6, 6] := 1.0000000;
    c_OutputMatrix_C[6, 7] := 0.0000000;
    c_OutputMatrix_C[6, 8] := 0.0000000;
    c_OutputMatrix_C[7, 1] := 0.0000000;
    c_OutputMatrix_C[7, 2] := 0.0000000;
    c_OutputMatrix_C[7, 3] := 0.0000000;
    c_OutputMatrix_C[7, 4] := 0.0000000;
    c_OutputMatrix_C[7, 5] := 0.0000000;
    c_OutputMatrix_C[7, 6] := 0.0000000;
    c_OutputMatrix_C[7, 7] := 1.0000000;
    c_OutputMatrix_C[7, 8] := 0.0000000;
    c_OutputMatrix_C[8, 1] := 0.0000000;
    c_OutputMatrix_C[8, 2] := 0.0000000;
    c_OutputMatrix_C[8, 3] := 0.0000000;
    c_OutputMatrix_C[8, 4] := 0.0000000;
    c_OutputMatrix_C[8, 5] := 0.0000000;
    c_OutputMatrix_C[8, 6] := 0.0000000;
    c_OutputMatrix_C[8, 7] := 0.0000000;
    c_OutputMatrix_C[8, 8] := 1.0000000;

    (* --- 0.4 Discrete 8x8 Direct Feedthrough Matrix D --- *)
    d_Feedthrough_D[1, 1] := 0.0000000;
    d_Feedthrough_D[1, 2] := 0.0000000;
    d_Feedthrough_D[1, 3] := 0.0000000;
    d_Feedthrough_D[1, 4] := 0.0000000;
    d_Feedthrough_D[1, 5] := 0.0000000;
    d_Feedthrough_D[1, 6] := 0.0000000;
    d_Feedthrough_D[1, 7] := 0.0000000;
    d_Feedthrough_D[1, 8] := 0.0000000;
    d_Feedthrough_D[2, 1] := 0.0000000;
    d_Feedthrough_D[2, 2] := 0.0000000;
    d_Feedthrough_D[2, 3] := 0.0000000;
    d_Feedthrough_D[2, 4] := 0.0000000;
    d_Feedthrough_D[2, 5] := 0.0000000;
    d_Feedthrough_D[2, 6] := 0.0000000;
    d_Feedthrough_D[2, 7] := 0.0000000;
    d_Feedthrough_D[2, 8] := 0.0000000;
    d_Feedthrough_D[3, 1] := 0.0000000;
    d_Feedthrough_D[3, 2] := 0.0000000;
    d_Feedthrough_D[3, 3] := 0.0000000;
    d_Feedthrough_D[3, 4] := 0.0000000;
    d_Feedthrough_D[3, 5] := 0.0000000;
    d_Feedthrough_D[3, 6] := 0.0000000;
    d_Feedthrough_D[3, 7] := 0.0000000;
    d_Feedthrough_D[3, 8] := 0.0000000;
    d_Feedthrough_D[4, 1] := 0.0000000;
    d_Feedthrough_D[4, 2] := 0.0000000;
    d_Feedthrough_D[4, 3] := 0.0000000;
    d_Feedthrough_D[4, 4] := 0.0000000;
    d_Feedthrough_D[4, 5] := 0.0000000;
    d_Feedthrough_D[4, 6] := 0.0000000;
    d_Feedthrough_D[4, 7] := 0.0000000;
    d_Feedthrough_D[4, 8] := 0.0000000;
    d_Feedthrough_D[5, 1] := 0.0000000;
    d_Feedthrough_D[5, 2] := 0.0000000;
    d_Feedthrough_D[5, 3] := 0.0000000;
    d_Feedthrough_D[5, 4] := 0.0000000;
    d_Feedthrough_D[5, 5] := 0.0000000;
    d_Feedthrough_D[5, 6] := 0.0000000;
    d_Feedthrough_D[5, 7] := 0.0000000;
    d_Feedthrough_D[5, 8] := 0.0000000;
    d_Feedthrough_D[6, 1] := 0.0000000;
    d_Feedthrough_D[6, 2] := 0.0000000;
    d_Feedthrough_D[6, 3] := 0.0000000;
    d_Feedthrough_D[6, 4] := 0.0000000;
    d_Feedthrough_D[6, 5] := 0.0000000;
    d_Feedthrough_D[6, 6] := 0.0000000;
    d_Feedthrough_D[6, 7] := 0.0000000;
    d_Feedthrough_D[6, 8] := 0.0000000;
    d_Feedthrough_D[7, 1] := 0.0000000;
    d_Feedthrough_D[7, 2] := 0.0000000;
    d_Feedthrough_D[7, 3] := 0.0000000;
    d_Feedthrough_D[7, 4] := 0.0000000;
    d_Feedthrough_D[7, 5] := 0.0000000;
    d_Feedthrough_D[7, 6] := 0.0000000;
    d_Feedthrough_D[7, 7] := 0.0000000;
    d_Feedthrough_D[7, 8] := 0.0000000;
    d_Feedthrough_D[8, 1] := 0.0000000;
    d_Feedthrough_D[8, 2] := 0.0000000;
    d_Feedthrough_D[8, 3] := 0.0000000;
    d_Feedthrough_D[8, 4] := 0.0000000;
    d_Feedthrough_D[8, 5] := 0.0000000;
    d_Feedthrough_D[8, 6] := 0.0000000;
    d_Feedthrough_D[8, 7] := 0.0000000;
    d_Feedthrough_D[8, 8] := 0.0000000;

    (* --- 0.5 Discrete 8x8 Kalman Observer Innovation Gain Matrix K --- *)
    k_KalmanGain_K[1, 1] := 0.2450000;
    k_KalmanGain_K[1, 2] := 0.0120000;
    k_KalmanGain_K[1, 3] := 0.0008000;
    k_KalmanGain_K[1, 4] := 0.0000000;
    k_KalmanGain_K[1, 5] := 0.0000000;
    k_KalmanGain_K[1, 6] := 0.0002000;
    k_KalmanGain_K[1, 7] := 0.0000000;
    k_KalmanGain_K[1, 8] := 0.0000000;
    k_KalmanGain_K[2, 1] := 0.0850000;
    k_KalmanGain_K[2, 2] := 0.3150000;
    k_KalmanGain_K[2, 3] := 0.0045000;
    k_KalmanGain_K[2, 4] := 0.0015000;
    k_KalmanGain_K[2, 5] := 0.0012000;
    k_KalmanGain_K[2, 6] := 0.0008000;
    k_KalmanGain_K[2, 7] := 0.0000000;
    k_KalmanGain_K[2, 8] := 0.0000000;
    k_KalmanGain_K[3, 1] := 0.0042000;
    k_KalmanGain_K[3, 2] := 0.0185000;
    k_KalmanGain_K[3, 3] := 0.2850000;
    k_KalmanGain_K[3, 4] := 0.0000000;
    k_KalmanGain_K[3, 5] := 0.0000000;
    k_KalmanGain_K[3, 6] := 0.0015000;
    k_KalmanGain_K[3, 7] := 0.0000000;
    k_KalmanGain_K[3, 8] := 0.0001000;
    k_KalmanGain_K[4, 1] := 0.0000000;
    k_KalmanGain_K[4, 2] := 0.0000000;
    k_KalmanGain_K[4, 3] := 0.0000000;
    k_KalmanGain_K[4, 4] := 0.2650000;
    k_KalmanGain_K[4, 5] := 0.0045000;
    k_KalmanGain_K[4, 6] := 0.0005000;
    k_KalmanGain_K[4, 7] := 0.0000000;
    k_KalmanGain_K[4, 8] := 0.0000000;
    k_KalmanGain_K[5, 1] := 0.0000000;
    k_KalmanGain_K[5, 2] := 0.0000000;
    k_KalmanGain_K[5, 3] := 0.0000000;
    k_KalmanGain_K[5, 4] := 0.0038000;
    k_KalmanGain_K[5, 5] := 0.2580000;
    k_KalmanGain_K[5, 6] := 0.0004000;
    k_KalmanGain_K[5, 7] := 0.0000000;
    k_KalmanGain_K[5, 8] := 0.0000000;
    k_KalmanGain_K[6, 1] := 0.0005000;
    k_KalmanGain_K[6, 2] := 0.0018000;
    k_KalmanGain_K[6, 3] := 0.0022000;
    k_KalmanGain_K[6, 4] := 0.0008000;
    k_KalmanGain_K[6, 5] := 0.0006000;
    k_KalmanGain_K[6, 6] := 0.3200000;
    k_KalmanGain_K[6, 7] := 0.0000000;
    k_KalmanGain_K[6, 8] := 0.0000000;
    k_KalmanGain_K[7, 1] := 0.0000000;
    k_KalmanGain_K[7, 2] := 0.0000000;
    k_KalmanGain_K[7, 3] := 0.0000000;
    k_KalmanGain_K[7, 4] := 0.0000000;
    k_KalmanGain_K[7, 5] := 0.0000000;
    k_KalmanGain_K[7, 6] := 0.0000000;
    k_KalmanGain_K[7, 7] := 0.2950000;
    k_KalmanGain_K[7, 8] := 0.0000000;
    k_KalmanGain_K[8, 1] := 0.0000000;
    k_KalmanGain_K[8, 2] := 0.0000000;
    k_KalmanGain_K[8, 3] := 0.0002000;
    k_KalmanGain_K[8, 4] := 0.0000000;
    k_KalmanGain_K[8, 5] := 0.0000000;
    k_KalmanGain_K[8, 6] := 0.0001000;
    k_KalmanGain_K[8, 7] := 0.0000000;
    k_KalmanGain_K[8, 8] := 0.1850000;

    (* --- 0.6 Model Predictive Control (MPC N=8) Penalty Diagonals & Constraints --- *)
    q_StatePenaltyDiagonal_Q[1] := 120.0000;
    r_ControlPenaltyDiagonal_R[1] := 0.8500;
    p_TerminalCostDiagonal_P[1] := 350.0000;
    r_ActuatorLowerSaturation_UMin[1] := -100.0000;
    r_ActuatorUpperSaturation_UMax[1] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[1] := 15.0000;
    q_StatePenaltyDiagonal_Q[2] := 15.0000;
    r_ControlPenaltyDiagonal_R[2] := 0.8500;
    p_TerminalCostDiagonal_P[2] := 45.0000;
    r_ActuatorLowerSaturation_UMin[2] := -100.0000;
    r_ActuatorUpperSaturation_UMax[2] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[2] := 15.0000;
    q_StatePenaltyDiagonal_Q[3] := 2.5000;
    r_ControlPenaltyDiagonal_R[3] := 0.8500;
    p_TerminalCostDiagonal_P[3] := 8.5000;
    r_ActuatorLowerSaturation_UMin[3] := -100.0000;
    r_ActuatorUpperSaturation_UMax[3] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[3] := 15.0000;
    q_StatePenaltyDiagonal_Q[4] := 450.0000;
    r_ControlPenaltyDiagonal_R[4] := 0.8500;
    p_TerminalCostDiagonal_P[4] := 1200.0000;
    r_ActuatorLowerSaturation_UMin[4] := -100.0000;
    r_ActuatorUpperSaturation_UMax[4] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[4] := 15.0000;
    q_StatePenaltyDiagonal_Q[5] := 420.0000;
    r_ControlPenaltyDiagonal_R[5] := 1.2000;
    p_TerminalCostDiagonal_P[5] := 1150.0000;
    r_ActuatorLowerSaturation_UMin[5] := -100.0000;
    r_ActuatorUpperSaturation_UMax[5] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[5] := 20.0000;
    q_StatePenaltyDiagonal_Q[6] := 85.0000;
    r_ControlPenaltyDiagonal_R[6] := 1.5000;
    p_TerminalCostDiagonal_P[6] := 260.0000;
    r_ActuatorLowerSaturation_UMin[6] := -100.0000;
    r_ActuatorUpperSaturation_UMax[6] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[6] := 15.0000;
    q_StatePenaltyDiagonal_Q[7] := 250.0000;
    r_ControlPenaltyDiagonal_R[7] := 0.9500;
    p_TerminalCostDiagonal_P[7] := 680.0000;
    r_ActuatorLowerSaturation_UMin[7] := -100.0000;
    r_ActuatorUpperSaturation_UMax[7] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[7] := 25.0000;
    q_StatePenaltyDiagonal_Q[8] := 1.2000;
    r_ControlPenaltyDiagonal_R[8] := 0.5000;
    p_TerminalCostDiagonal_P[8] := 3.5000;
    r_ActuatorLowerSaturation_UMin[8] := 0.0000;
    r_ActuatorUpperSaturation_UMax[8] := 100.0000;
    r_ActuatorMaxSlewRate_DeltaU[8] := 10.0000;
    r_PGD_GradientStepSize_Alpha := 0.0125;
    di_PGD_MaxIterations := 4;

    (* --- 0.7 2oo3 Sensor TMR Triads Parameter Initialization --- *)
    r_TMR_Triad1_DiscrepancyThreshold := 350.0000;
    r_TMR_Triad1_DiscrepancyMaxDuration := 0.0400; (* 40 ms [s] *)
    r_TMR_Triad1_Timer_AB := 0.0;
    r_TMR_Triad1_Timer_BC := 0.0;
    r_TMR_Triad1_Timer_CA := 0.0;
    b_TMR_Triad1_ChannelFailed_ChA := FALSE;
    b_TMR_Triad1_ChannelFailed_ChB := FALSE;
    b_TMR_Triad1_ChannelFailed_ChC := FALSE;
    di_TMR_Triad1_DegradedMode := 0;
    r_TMR_Triad2_DiscrepancyThreshold := 18.0000;
    r_TMR_Triad2_DiscrepancyMaxDuration := 0.0400; (* 40 ms [s] *)
    r_TMR_Triad2_Timer_AB := 0.0;
    r_TMR_Triad2_Timer_BC := 0.0;
    r_TMR_Triad2_Timer_CA := 0.0;
    b_TMR_Triad2_ChannelFailed_ChA := FALSE;
    b_TMR_Triad2_ChannelFailed_ChB := FALSE;
    b_TMR_Triad2_ChannelFailed_ChC := FALSE;
    di_TMR_Triad2_DegradedMode := 0;
    r_TMR_Triad3_DiscrepancyThreshold := 0.8500;
    r_TMR_Triad3_DiscrepancyMaxDuration := 0.0400; (* 40 ms [s] *)
    r_TMR_Triad3_Timer_AB := 0.0;
    r_TMR_Triad3_Timer_BC := 0.0;
    r_TMR_Triad3_Timer_CA := 0.0;
    b_TMR_Triad3_ChannelFailed_ChA := FALSE;
    b_TMR_Triad3_ChannelFailed_ChB := FALSE;
    b_TMR_Triad3_ChannelFailed_ChC := FALSE;
    di_TMR_Triad3_DegradedMode := 0;
    r_TMR_Triad4_DiscrepancyThreshold := 1.2500;
    r_TMR_Triad4_DiscrepancyMaxDuration := 0.0400; (* 40 ms [s] *)
    r_TMR_Triad4_Timer_AB := 0.0;
    r_TMR_Triad4_Timer_BC := 0.0;
    r_TMR_Triad4_Timer_CA := 0.0;
    b_TMR_Triad4_ChannelFailed_ChA := FALSE;
    b_TMR_Triad4_ChannelFailed_ChB := FALSE;
    b_TMR_Triad4_ChannelFailed_ChC := FALSE;
    di_TMR_Triad4_DegradedMode := 0;

    (* --- 0.8 8-Point Active Die Cushion Profile Splines & Coordinates --- *)
    r_CushionProfile_StrokeNodes[1] := 800.00; (* Node 1 slide position [mm] *)
    r_CushionProfile_StrokeNodes[2] := 600.00; (* Node 2 slide position [mm] *)
    r_CushionProfile_StrokeNodes[3] := 520.00; (* Node 3 slide position [mm] *)
    r_CushionProfile_StrokeNodes[4] := 450.00; (* Node 4 slide position [mm] *)
    r_CushionProfile_StrokeNodes[5] := 350.00; (* Node 5 slide position [mm] *)
    r_CushionProfile_StrokeNodes[6] := 250.00; (* Node 6 slide position [mm] *)
    r_CushionProfile_StrokeNodes[7] := 150.00; (* Node 7 slide position [mm] *)
    r_CushionProfile_StrokeNodes[8] := 65.00; (* Node 8 slide position [mm] *)
    r_CushionProfile_StrokeNodes[9] := 50.00; (* Node 9 slide position [mm] *)
    r_CushionProfile_StrokeNodes[10] := 48.00; (* Node 10 slide position [mm] *)

    (* Dynamic blankholder force spline nodes for Pin P1 [kN] *)
    r_CushionProfile_TargetForceMatrix[1, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[1, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[1, 3] := 80.00;
    r_CushionProfile_TargetForceMatrix[1, 4] := 280.00;
    r_CushionProfile_TargetForceMatrix[1, 5] := 380.00;
    r_CushionProfile_TargetForceMatrix[1, 6] := 420.00;
    r_CushionProfile_TargetForceMatrix[1, 7] := 450.00;
    r_CushionProfile_TargetForceMatrix[1, 8] := 480.00;
    r_CushionProfile_TargetForceMatrix[1, 9] := 120.00;
    r_CushionProfile_TargetForceMatrix[1, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P2 [kN] *)
    r_CushionProfile_TargetForceMatrix[2, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[2, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[2, 3] := 85.00;
    r_CushionProfile_TargetForceMatrix[2, 4] := 290.00;
    r_CushionProfile_TargetForceMatrix[2, 5] := 390.00;
    r_CushionProfile_TargetForceMatrix[2, 6] := 430.00;
    r_CushionProfile_TargetForceMatrix[2, 7] := 460.00;
    r_CushionProfile_TargetForceMatrix[2, 8] := 490.00;
    r_CushionProfile_TargetForceMatrix[2, 9] := 120.00;
    r_CushionProfile_TargetForceMatrix[2, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P3 [kN] *)
    r_CushionProfile_TargetForceMatrix[3, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[3, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[3, 3] := 85.00;
    r_CushionProfile_TargetForceMatrix[3, 4] := 290.00;
    r_CushionProfile_TargetForceMatrix[3, 5] := 390.00;
    r_CushionProfile_TargetForceMatrix[3, 6] := 430.00;
    r_CushionProfile_TargetForceMatrix[3, 7] := 460.00;
    r_CushionProfile_TargetForceMatrix[3, 8] := 490.00;
    r_CushionProfile_TargetForceMatrix[3, 9] := 120.00;
    r_CushionProfile_TargetForceMatrix[3, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P4 [kN] *)
    r_CushionProfile_TargetForceMatrix[4, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[4, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[4, 3] := 80.00;
    r_CushionProfile_TargetForceMatrix[4, 4] := 280.00;
    r_CushionProfile_TargetForceMatrix[4, 5] := 380.00;
    r_CushionProfile_TargetForceMatrix[4, 6] := 420.00;
    r_CushionProfile_TargetForceMatrix[4, 7] := 450.00;
    r_CushionProfile_TargetForceMatrix[4, 8] := 480.00;
    r_CushionProfile_TargetForceMatrix[4, 9] := 120.00;
    r_CushionProfile_TargetForceMatrix[4, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P5 [kN] *)
    r_CushionProfile_TargetForceMatrix[5, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[5, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[5, 3] := 75.00;
    r_CushionProfile_TargetForceMatrix[5, 4] := 270.00;
    r_CushionProfile_TargetForceMatrix[5, 5] := 370.00;
    r_CushionProfile_TargetForceMatrix[5, 6] := 410.00;
    r_CushionProfile_TargetForceMatrix[5, 7] := 440.00;
    r_CushionProfile_TargetForceMatrix[5, 8] := 470.00;
    r_CushionProfile_TargetForceMatrix[5, 9] := 110.00;
    r_CushionProfile_TargetForceMatrix[5, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P6 [kN] *)
    r_CushionProfile_TargetForceMatrix[6, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[6, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[6, 3] := 80.00;
    r_CushionProfile_TargetForceMatrix[6, 4] := 280.00;
    r_CushionProfile_TargetForceMatrix[6, 5] := 380.00;
    r_CushionProfile_TargetForceMatrix[6, 6] := 420.00;
    r_CushionProfile_TargetForceMatrix[6, 7] := 450.00;
    r_CushionProfile_TargetForceMatrix[6, 8] := 480.00;
    r_CushionProfile_TargetForceMatrix[6, 9] := 115.00;
    r_CushionProfile_TargetForceMatrix[6, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P7 [kN] *)
    r_CushionProfile_TargetForceMatrix[7, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[7, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[7, 3] := 80.00;
    r_CushionProfile_TargetForceMatrix[7, 4] := 280.00;
    r_CushionProfile_TargetForceMatrix[7, 5] := 380.00;
    r_CushionProfile_TargetForceMatrix[7, 6] := 420.00;
    r_CushionProfile_TargetForceMatrix[7, 7] := 450.00;
    r_CushionProfile_TargetForceMatrix[7, 8] := 480.00;
    r_CushionProfile_TargetForceMatrix[7, 9] := 115.00;
    r_CushionProfile_TargetForceMatrix[7, 10] := 0.00;
    (* Dynamic blankholder force spline nodes for Pin P8 [kN] *)
    r_CushionProfile_TargetForceMatrix[8, 1] := 0.00;
    r_CushionProfile_TargetForceMatrix[8, 2] := 15.00;
    r_CushionProfile_TargetForceMatrix[8, 3] := 75.00;
    r_CushionProfile_TargetForceMatrix[8, 4] := 270.00;
    r_CushionProfile_TargetForceMatrix[8, 5] := 370.00;
    r_CushionProfile_TargetForceMatrix[8, 6] := 410.00;
    r_CushionProfile_TargetForceMatrix[8, 7] := 440.00;
    r_CushionProfile_TargetForceMatrix[8, 8] := 470.00;
    r_CushionProfile_TargetForceMatrix[8, 9] := 110.00;
    r_CushionProfile_TargetForceMatrix[8, 10] := 0.00;

    r_CushionPID_Kp := 0.2850; (* [%/kN] *)
    r_CushionPID_Ki := 0.0420; (* [%/(kN*s)] *)
    r_CushionPID_Kd := 0.0085; (* [%/(kN/s)] *)
    r_CushionPreAccelerationTravel := 45.0; (* [mm] *)
    r_CushionPreAccelerationVelocity := 180.0; (* [mm/s] *)
    r_CushionDecompressionRampTime := 0.035; (* 35 ms [s] *)
    r_CushionEjectionVelocity := 120.0; (* [mm/s] *)
    r_CushionEjectionUpperLimit := 580.0; (* [mm] *)

    (* --- 0.9 4-Corner Bolster Coordinate Geometry for Eccentric Tilt --- *)
    r_CornerCoord_X_LF := -1.850; (* [m] *)
    r_CornerCoord_Y_LF :=  1.200; (* [m] *)
    r_CornerCoord_X_RF :=  1.850; (* [m] *)
    r_CornerCoord_Y_RF :=  1.200; (* [m] *)
    r_CornerCoord_X_LR := -1.850; (* [m] *)
    r_CornerCoord_Y_LR := -1.200; (* [m] *)
    r_CornerCoord_X_RR :=  1.850; (* [m] *)
    r_CornerCoord_Y_RR := -1.200; (* [m] *)
    r_TiltComp_Gain_Proportional := 4.250; (* [%/(mm/m)] *)
    r_TiltComp_Gain_Derivative := 0.380; (* [%/((mm/m)/s)] *)

    (* --- 0.10 Multi-Axis Electronic Transfer Feeder Cam Tables (16 Nodes) --- *)
    r_ECAM_MasterAngleNodes[1] := 0.00;
    r_ECAM_Profile_X_Pitch[1] := 0.00;
    r_ECAM_Profile_Y_Clamp[1] := 0.00;
    r_ECAM_Profile_Z_Lift[1] := 0.00;
    r_ECAM_MasterAngleNodes[2] := 22.50;
    r_ECAM_Profile_X_Pitch[2] := 15.00;
    r_ECAM_Profile_Y_Clamp[2] := 0.00;
    r_ECAM_Profile_Z_Lift[2] := 0.00;
    r_ECAM_MasterAngleNodes[3] := 45.00;
    r_ECAM_Profile_X_Pitch[3] := 85.00;
    r_ECAM_Profile_Y_Clamp[3] := 0.00;
    r_ECAM_Profile_Z_Lift[3] := 45.00;
    r_ECAM_MasterAngleNodes[4] := 67.50;
    r_ECAM_Profile_X_Pitch[4] := 240.00;
    r_ECAM_Profile_Y_Clamp[4] := 0.00;
    r_ECAM_Profile_Z_Lift[4] := 120.00;
    r_ECAM_MasterAngleNodes[5] := 90.00;
    r_ECAM_Profile_X_Pitch[5] := 480.00;
    r_ECAM_Profile_Y_Clamp[5] := 85.00;
    r_ECAM_Profile_Z_Lift[5] := 120.00;
    r_ECAM_MasterAngleNodes[6] := 112.50;
    r_ECAM_Profile_X_Pitch[6] := 680.00;
    r_ECAM_Profile_Y_Clamp[6] := 150.00;
    r_ECAM_Profile_Z_Lift[6] := 120.00;
    r_ECAM_MasterAngleNodes[7] := 135.00;
    r_ECAM_Profile_X_Pitch[7] := 800.00;
    r_ECAM_Profile_Y_Clamp[7] := 150.00;
    r_ECAM_Profile_Z_Lift[7] := 120.00;
    r_ECAM_MasterAngleNodes[8] := 157.50;
    r_ECAM_Profile_X_Pitch[8] := 800.00;
    r_ECAM_Profile_Y_Clamp[8] := 150.00;
    r_ECAM_Profile_Z_Lift[8] := 60.00;
    r_ECAM_MasterAngleNodes[9] := 180.00;
    r_ECAM_Profile_X_Pitch[9] := 800.00;
    r_ECAM_Profile_Y_Clamp[9] := 150.00;
    r_ECAM_Profile_Z_Lift[9] := 0.00;
    r_ECAM_MasterAngleNodes[10] := 202.50;
    r_ECAM_Profile_X_Pitch[10] := 785.00;
    r_ECAM_Profile_Y_Clamp[10] := 65.00;
    r_ECAM_Profile_Z_Lift[10] := 0.00;
    r_ECAM_MasterAngleNodes[11] := 225.00;
    r_ECAM_Profile_X_Pitch[11] := 715.00;
    r_ECAM_Profile_Y_Clamp[11] := 0.00;
    r_ECAM_Profile_Z_Lift[11] := 0.00;
    r_ECAM_MasterAngleNodes[12] := 247.50;
    r_ECAM_Profile_X_Pitch[12] := 560.00;
    r_ECAM_Profile_Y_Clamp[12] := 0.00;
    r_ECAM_Profile_Z_Lift[12] := 0.00;
    r_ECAM_MasterAngleNodes[13] := 270.00;
    r_ECAM_Profile_X_Pitch[13] := 320.00;
    r_ECAM_Profile_Y_Clamp[13] := 0.00;
    r_ECAM_Profile_Z_Lift[13] := 0.00;
    r_ECAM_MasterAngleNodes[14] := 292.50;
    r_ECAM_Profile_X_Pitch[14] := 120.00;
    r_ECAM_Profile_Y_Clamp[14] := 0.00;
    r_ECAM_Profile_Z_Lift[14] := 0.00;
    r_ECAM_MasterAngleNodes[15] := 315.00;
    r_ECAM_Profile_X_Pitch[15] := 0.00;
    r_ECAM_Profile_Y_Clamp[15] := 0.00;
    r_ECAM_Profile_Z_Lift[15] := 0.00;
    r_ECAM_MasterAngleNodes[16] := 337.50;
    r_ECAM_Profile_X_Pitch[16] := 0.00;
    r_ECAM_Profile_Y_Clamp[16] := 0.00;
    r_ECAM_Profile_Z_Lift[16] := 0.00;
    r_TransferInterferenceAngle_Entry := 68.0; (* [deg] *)
    r_TransferInterferenceAngle_Exit := 285.0; (* [deg] *)
    r_TransferInterferenceSlideHeightMin := 450.0; (* [mm] *)

    (* --- 0.11 Dynamic Tonnage Envelope & Fast Relief Cartridge Parameters --- *)
    r_DynamicTonnageEnvelopeLimit := 26250.0; (* 105% of 25,000 kN nominal [kN] *)
    r_CornerTonnageLimit_Individual := 6875.0; (* Maximum per corner cylinder [kN] *)
    r_ReverseTonnageMaxAllowed := 2450.0; (* Upward stripping shock limit [kN] *)
    r_FastReliefMaxDurationSetpoint := 0.0380; (* 38 ms relief pulse [s] *)
    r_FastReliefTriggerDurationTimer := 0.0;
    b_FastReliefLatched := FALSE;

    (* --- 0.12 ISO 13849-1 Cat 4 PL e Safety Configuration --- *)
    r_SafetyDiscrepancyMaxLimit := 0.0400; (* 40 ms discrepancy threshold [s] *)
    r_SafetyDiscrepancyTimer_EStop := 0.0;
    r_SafetyDiscrepancyTimer_Curtain := 0.0;
    r_SafetyDiscrepancyTimer_Gate := 0.0;
    b_RamDropDetectionFault := FALSE;
    r_RamHaltPositionBaseline := 0.0;

    (* --- 0.13 ANSI/ISA-18.2 16 Process Alarm Thresholds & Hysteresis Bands --- *)
    r_Alarm01_Threshold_HH := 26250.0000;
    r_Alarm01_Threshold_H := 24500.0000;
    r_Alarm01_Threshold_L := 2500.0000;
    r_Alarm01_Threshold_LL := 0.0000;
    r_Alarm01_HysteresisBand := 250.0000;
    r_Alarm01_DebounceTimer_HH := 0.0;
    r_Alarm01_DebounceTimer_H := 0.0;
    r_Alarm01_DebounceTimer_L := 0.0;
    r_Alarm01_DebounceTimer_LL := 0.0;
    b_Alarm01_Trip_HH := FALSE;
    b_Alarm01_Warn_H := FALSE;
    b_Alarm01_Warn_L := FALSE;
    b_Alarm01_Trip_LL := FALSE;
    b_Alarm01_Latched := FALSE;
    r_Alarm02_Threshold_HH := 6875.0000;
    r_Alarm02_Threshold_H := 6250.0000;
    r_Alarm02_Threshold_L := 100.0000;
    r_Alarm02_Threshold_LL := 0.0000;
    r_Alarm02_HysteresisBand := 75.0000;
    r_Alarm02_DebounceTimer_HH := 0.0;
    r_Alarm02_DebounceTimer_H := 0.0;
    r_Alarm02_DebounceTimer_L := 0.0;
    r_Alarm02_DebounceTimer_LL := 0.0;
    b_Alarm02_Trip_HH := FALSE;
    b_Alarm02_Warn_H := FALSE;
    b_Alarm02_Warn_L := FALSE;
    b_Alarm02_Trip_LL := FALSE;
    b_Alarm02_Latched := FALSE;
    r_Alarm03_Threshold_HH := 6875.0000;
    r_Alarm03_Threshold_H := 6250.0000;
    r_Alarm03_Threshold_L := 100.0000;
    r_Alarm03_Threshold_LL := 0.0000;
    r_Alarm03_HysteresisBand := 75.0000;
    r_Alarm03_DebounceTimer_HH := 0.0;
    r_Alarm03_DebounceTimer_H := 0.0;
    r_Alarm03_DebounceTimer_L := 0.0;
    r_Alarm03_DebounceTimer_LL := 0.0;
    b_Alarm03_Trip_HH := FALSE;
    b_Alarm03_Warn_H := FALSE;
    b_Alarm03_Warn_L := FALSE;
    b_Alarm03_Trip_LL := FALSE;
    b_Alarm03_Latched := FALSE;
    r_Alarm04_Threshold_HH := 6875.0000;
    r_Alarm04_Threshold_H := 6250.0000;
    r_Alarm04_Threshold_L := 100.0000;
    r_Alarm04_Threshold_LL := 0.0000;
    r_Alarm04_HysteresisBand := 75.0000;
    r_Alarm04_DebounceTimer_HH := 0.0;
    r_Alarm04_DebounceTimer_H := 0.0;
    r_Alarm04_DebounceTimer_L := 0.0;
    r_Alarm04_DebounceTimer_LL := 0.0;
    b_Alarm04_Trip_HH := FALSE;
    b_Alarm04_Warn_H := FALSE;
    b_Alarm04_Warn_L := FALSE;
    b_Alarm04_Trip_LL := FALSE;
    b_Alarm04_Latched := FALSE;
    r_Alarm05_Threshold_HH := 6875.0000;
    r_Alarm05_Threshold_H := 6250.0000;
    r_Alarm05_Threshold_L := 100.0000;
    r_Alarm05_Threshold_LL := 0.0000;
    r_Alarm05_HysteresisBand := 75.0000;
    r_Alarm05_DebounceTimer_HH := 0.0;
    r_Alarm05_DebounceTimer_H := 0.0;
    r_Alarm05_DebounceTimer_L := 0.0;
    r_Alarm05_DebounceTimer_LL := 0.0;
    b_Alarm05_Trip_HH := FALSE;
    b_Alarm05_Warn_H := FALSE;
    b_Alarm05_Warn_L := FALSE;
    b_Alarm05_Trip_LL := FALSE;
    b_Alarm05_Latched := FALSE;
    r_Alarm06_Threshold_HH := 2500.0000;
    r_Alarm06_Threshold_H := 1800.0000;
    r_Alarm06_Threshold_L := -100.0000;
    r_Alarm06_Threshold_LL := -500.0000;
    r_Alarm06_HysteresisBand := 50.0000;
    r_Alarm06_DebounceTimer_HH := 0.0;
    r_Alarm06_DebounceTimer_H := 0.0;
    r_Alarm06_DebounceTimer_L := 0.0;
    r_Alarm06_DebounceTimer_LL := 0.0;
    b_Alarm06_Trip_HH := FALSE;
    b_Alarm06_Warn_H := FALSE;
    b_Alarm06_Warn_L := FALSE;
    b_Alarm06_Trip_LL := FALSE;
    b_Alarm06_Latched := FALSE;
    r_Alarm07_Threshold_HH := 315.0000;
    r_Alarm07_Threshold_H := 280.0000;
    r_Alarm07_Threshold_L := 80.0000;
    r_Alarm07_Threshold_LL := 45.0000;
    r_Alarm07_HysteresisBand := 8.0000;
    r_Alarm07_DebounceTimer_HH := 0.0;
    r_Alarm07_DebounceTimer_H := 0.0;
    r_Alarm07_DebounceTimer_L := 0.0;
    r_Alarm07_DebounceTimer_LL := 0.0;
    b_Alarm07_Trip_HH := FALSE;
    b_Alarm07_Warn_H := FALSE;
    b_Alarm07_Warn_L := FALSE;
    b_Alarm07_Trip_LL := FALSE;
    b_Alarm07_Latched := FALSE;
    r_Alarm08_Threshold_HH := 28.0000;
    r_Alarm08_Threshold_H := 18.0000;
    r_Alarm08_Threshold_L := 0.0000;
    r_Alarm08_Threshold_LL := -2.0000;
    r_Alarm08_HysteresisBand := 2.0000;
    r_Alarm08_DebounceTimer_HH := 0.0;
    r_Alarm08_DebounceTimer_H := 0.0;
    r_Alarm08_DebounceTimer_L := 0.0;
    r_Alarm08_DebounceTimer_LL := 0.0;
    b_Alarm08_Trip_HH := FALSE;
    b_Alarm08_Warn_H := FALSE;
    b_Alarm08_Warn_L := FALSE;
    b_Alarm08_Trip_LL := FALSE;
    b_Alarm08_Latched := FALSE;
    r_Alarm09_Threshold_HH := 65.0000;
    r_Alarm09_Threshold_H := 55.0000;
    r_Alarm09_Threshold_L := 22.0000;
    r_Alarm09_Threshold_LL := 15.0000;
    r_Alarm09_HysteresisBand := 2.5000;
    r_Alarm09_DebounceTimer_HH := 0.0;
    r_Alarm09_DebounceTimer_H := 0.0;
    r_Alarm09_DebounceTimer_L := 0.0;
    r_Alarm09_DebounceTimer_LL := 0.0;
    b_Alarm09_Trip_HH := FALSE;
    b_Alarm09_Warn_H := FALSE;
    b_Alarm09_Warn_L := FALSE;
    b_Alarm09_Trip_LL := FALSE;
    b_Alarm09_Latched := FALSE;
    r_Alarm10_Threshold_HH := 98.0000;
    r_Alarm10_Threshold_H := 92.0000;
    r_Alarm10_Threshold_L := 35.0000;
    r_Alarm10_Threshold_LL := 20.0000;
    r_Alarm10_HysteresisBand := 3.0000;
    r_Alarm10_DebounceTimer_HH := 0.0;
    r_Alarm10_DebounceTimer_H := 0.0;
    r_Alarm10_DebounceTimer_L := 0.0;
    r_Alarm10_DebounceTimer_LL := 0.0;
    b_Alarm10_Trip_HH := FALSE;
    b_Alarm10_Warn_H := FALSE;
    b_Alarm10_Warn_L := FALSE;
    b_Alarm10_Trip_LL := FALSE;
    b_Alarm10_Latched := FALSE;
    r_Alarm11_Threshold_HH := 240.0000;
    r_Alarm11_Threshold_H := 225.0000;
    r_Alarm11_Threshold_L := 160.0000;
    r_Alarm11_Threshold_LL := 140.0000;
    r_Alarm11_HysteresisBand := 5.0000;
    r_Alarm11_DebounceTimer_HH := 0.0;
    r_Alarm11_DebounceTimer_H := 0.0;
    r_Alarm11_DebounceTimer_L := 0.0;
    r_Alarm11_DebounceTimer_LL := 0.0;
    b_Alarm11_Trip_HH := FALSE;
    b_Alarm11_Warn_H := FALSE;
    b_Alarm11_Warn_L := FALSE;
    b_Alarm11_Trip_LL := FALSE;
    b_Alarm11_Latched := FALSE;
    r_Alarm12_Threshold_HH := 4400.0000;
    r_Alarm12_Threshold_H := 4100.0000;
    r_Alarm12_Threshold_L := 500.0000;
    r_Alarm12_Threshold_LL := 150.0000;
    r_Alarm12_HysteresisBand := 50.0000;
    r_Alarm12_DebounceTimer_HH := 0.0;
    r_Alarm12_DebounceTimer_H := 0.0;
    r_Alarm12_DebounceTimer_L := 0.0;
    r_Alarm12_DebounceTimer_LL := 0.0;
    b_Alarm12_Trip_HH := FALSE;
    b_Alarm12_Warn_H := FALSE;
    b_Alarm12_Warn_L := FALSE;
    b_Alarm12_Trip_LL := FALSE;
    b_Alarm12_Latched := FALSE;
    r_Alarm13_Threshold_HH := 290.0000;
    r_Alarm13_Threshold_H := 265.0000;
    r_Alarm13_Threshold_L := 60.0000;
    r_Alarm13_Threshold_LL := 35.0000;
    r_Alarm13_HysteresisBand := 6.0000;
    r_Alarm13_DebounceTimer_HH := 0.0;
    r_Alarm13_DebounceTimer_H := 0.0;
    r_Alarm13_DebounceTimer_L := 0.0;
    r_Alarm13_DebounceTimer_LL := 0.0;
    b_Alarm13_Trip_HH := FALSE;
    b_Alarm13_Warn_H := FALSE;
    b_Alarm13_Warn_L := FALSE;
    b_Alarm13_Trip_LL := FALSE;
    b_Alarm13_Latched := FALSE;
    r_Alarm14_Threshold_HH := 0.4500;
    r_Alarm14_Threshold_H := 0.2500;
    r_Alarm14_Threshold_L := -0.2500;
    r_Alarm14_Threshold_LL := -0.4500;
    r_Alarm14_HysteresisBand := 0.0250;
    r_Alarm14_DebounceTimer_HH := 0.0;
    r_Alarm14_DebounceTimer_H := 0.0;
    r_Alarm14_DebounceTimer_L := 0.0;
    r_Alarm14_DebounceTimer_LL := 0.0;
    b_Alarm14_Trip_HH := FALSE;
    b_Alarm14_Warn_H := FALSE;
    b_Alarm14_Warn_L := FALSE;
    b_Alarm14_Trip_LL := FALSE;
    b_Alarm14_Latched := FALSE;
    r_Alarm15_Threshold_HH := 0.4500;
    r_Alarm15_Threshold_H := 0.2500;
    r_Alarm15_Threshold_L := -0.2500;
    r_Alarm15_Threshold_LL := -0.4500;
    r_Alarm15_HysteresisBand := 0.0250;
    r_Alarm15_DebounceTimer_HH := 0.0;
    r_Alarm15_DebounceTimer_H := 0.0;
    r_Alarm15_DebounceTimer_L := 0.0;
    r_Alarm15_DebounceTimer_LL := 0.0;
    b_Alarm15_Trip_HH := FALSE;
    b_Alarm15_Warn_H := FALSE;
    b_Alarm15_Warn_L := FALSE;
    b_Alarm15_Trip_LL := FALSE;
    b_Alarm15_Latched := FALSE;
    r_Alarm16_Threshold_HH := 120.0000;
    r_Alarm16_Threshold_H := 65.0000;
    r_Alarm16_Threshold_L := 0.0000;
    r_Alarm16_Threshold_LL := -5.0000;
    r_Alarm16_HysteresisBand := 5.0000;
    r_Alarm16_DebounceTimer_HH := 0.0;
    r_Alarm16_DebounceTimer_H := 0.0;
    r_Alarm16_DebounceTimer_L := 0.0;
    r_Alarm16_DebounceTimer_LL := 0.0;
    b_Alarm16_Trip_HH := FALSE;
    b_Alarm16_Warn_H := FALSE;
    b_Alarm16_Warn_L := FALSE;
    b_Alarm16_Trip_LL := FALSE;
    b_Alarm16_Latched := FALSE;

    (* --- 0.14 Rolling 50-Stroke Statistical Process Control (SPC) Limits --- *)
    di_SPC_BufferHeadIndex := 1;
    di_SPC_TotalStrokesLogged := 0;
    r_SPC_PeakTonnage_USL := 24800.0; (* [kN] *)
    r_SPC_PeakTonnage_LSL := 22500.0; (* [kN] *)
    r_SPC_CushionForce_USL := 3950.0; (* [kN] *)
    r_SPC_CushionForce_LSL := 3450.0; (* [kN] *)
    r_SPC_SlideTilt_USL := 0.120;     (* [mm/m] *)
    r_SPC_TransferClearance_LSL := 35.0; (* [mm] *)
    r_SPC_Buffer_PeakTonnage[1] := 23500.0;
    r_SPC_Buffer_CushionForce[1] := 3650.0;
    r_SPC_Buffer_SlideTilt[1] := 0.045;
    r_SPC_Buffer_TransferClearance[1] := 52.0;
    r_SPC_Buffer_PeakTonnage[2] := 23500.0;
    r_SPC_Buffer_CushionForce[2] := 3650.0;
    r_SPC_Buffer_SlideTilt[2] := 0.045;
    r_SPC_Buffer_TransferClearance[2] := 52.0;
    r_SPC_Buffer_PeakTonnage[3] := 23500.0;
    r_SPC_Buffer_CushionForce[3] := 3650.0;
    r_SPC_Buffer_SlideTilt[3] := 0.045;
    r_SPC_Buffer_TransferClearance[3] := 52.0;
    r_SPC_Buffer_PeakTonnage[4] := 23500.0;
    r_SPC_Buffer_CushionForce[4] := 3650.0;
    r_SPC_Buffer_SlideTilt[4] := 0.045;
    r_SPC_Buffer_TransferClearance[4] := 52.0;
    r_SPC_Buffer_PeakTonnage[5] := 23500.0;
    r_SPC_Buffer_CushionForce[5] := 3650.0;
    r_SPC_Buffer_SlideTilt[5] := 0.045;
    r_SPC_Buffer_TransferClearance[5] := 52.0;
    r_SPC_Buffer_PeakTonnage[6] := 23500.0;
    r_SPC_Buffer_CushionForce[6] := 3650.0;
    r_SPC_Buffer_SlideTilt[6] := 0.045;
    r_SPC_Buffer_TransferClearance[6] := 52.0;
    r_SPC_Buffer_PeakTonnage[7] := 23500.0;
    r_SPC_Buffer_CushionForce[7] := 3650.0;
    r_SPC_Buffer_SlideTilt[7] := 0.045;
    r_SPC_Buffer_TransferClearance[7] := 52.0;
    r_SPC_Buffer_PeakTonnage[8] := 23500.0;
    r_SPC_Buffer_CushionForce[8] := 3650.0;
    r_SPC_Buffer_SlideTilt[8] := 0.045;
    r_SPC_Buffer_TransferClearance[8] := 52.0;
    r_SPC_Buffer_PeakTonnage[9] := 23500.0;
    r_SPC_Buffer_CushionForce[9] := 3650.0;
    r_SPC_Buffer_SlideTilt[9] := 0.045;
    r_SPC_Buffer_TransferClearance[9] := 52.0;
    r_SPC_Buffer_PeakTonnage[10] := 23500.0;
    r_SPC_Buffer_CushionForce[10] := 3650.0;
    r_SPC_Buffer_SlideTilt[10] := 0.045;
    r_SPC_Buffer_TransferClearance[10] := 52.0;
    r_SPC_Buffer_PeakTonnage[11] := 23500.0;
    r_SPC_Buffer_CushionForce[11] := 3650.0;
    r_SPC_Buffer_SlideTilt[11] := 0.045;
    r_SPC_Buffer_TransferClearance[11] := 52.0;
    r_SPC_Buffer_PeakTonnage[12] := 23500.0;
    r_SPC_Buffer_CushionForce[12] := 3650.0;
    r_SPC_Buffer_SlideTilt[12] := 0.045;
    r_SPC_Buffer_TransferClearance[12] := 52.0;
    r_SPC_Buffer_PeakTonnage[13] := 23500.0;
    r_SPC_Buffer_CushionForce[13] := 3650.0;
    r_SPC_Buffer_SlideTilt[13] := 0.045;
    r_SPC_Buffer_TransferClearance[13] := 52.0;
    r_SPC_Buffer_PeakTonnage[14] := 23500.0;
    r_SPC_Buffer_CushionForce[14] := 3650.0;
    r_SPC_Buffer_SlideTilt[14] := 0.045;
    r_SPC_Buffer_TransferClearance[14] := 52.0;
    r_SPC_Buffer_PeakTonnage[15] := 23500.0;
    r_SPC_Buffer_CushionForce[15] := 3650.0;
    r_SPC_Buffer_SlideTilt[15] := 0.045;
    r_SPC_Buffer_TransferClearance[15] := 52.0;
    r_SPC_Buffer_PeakTonnage[16] := 23500.0;
    r_SPC_Buffer_CushionForce[16] := 3650.0;
    r_SPC_Buffer_SlideTilt[16] := 0.045;
    r_SPC_Buffer_TransferClearance[16] := 52.0;
    r_SPC_Buffer_PeakTonnage[17] := 23500.0;
    r_SPC_Buffer_CushionForce[17] := 3650.0;
    r_SPC_Buffer_SlideTilt[17] := 0.045;
    r_SPC_Buffer_TransferClearance[17] := 52.0;
    r_SPC_Buffer_PeakTonnage[18] := 23500.0;
    r_SPC_Buffer_CushionForce[18] := 3650.0;
    r_SPC_Buffer_SlideTilt[18] := 0.045;
    r_SPC_Buffer_TransferClearance[18] := 52.0;
    r_SPC_Buffer_PeakTonnage[19] := 23500.0;
    r_SPC_Buffer_CushionForce[19] := 3650.0;
    r_SPC_Buffer_SlideTilt[19] := 0.045;
    r_SPC_Buffer_TransferClearance[19] := 52.0;
    r_SPC_Buffer_PeakTonnage[20] := 23500.0;
    r_SPC_Buffer_CushionForce[20] := 3650.0;
    r_SPC_Buffer_SlideTilt[20] := 0.045;
    r_SPC_Buffer_TransferClearance[20] := 52.0;
    r_SPC_Buffer_PeakTonnage[21] := 23500.0;
    r_SPC_Buffer_CushionForce[21] := 3650.0;
    r_SPC_Buffer_SlideTilt[21] := 0.045;
    r_SPC_Buffer_TransferClearance[21] := 52.0;
    r_SPC_Buffer_PeakTonnage[22] := 23500.0;
    r_SPC_Buffer_CushionForce[22] := 3650.0;
    r_SPC_Buffer_SlideTilt[22] := 0.045;
    r_SPC_Buffer_TransferClearance[22] := 52.0;
    r_SPC_Buffer_PeakTonnage[23] := 23500.0;
    r_SPC_Buffer_CushionForce[23] := 3650.0;
    r_SPC_Buffer_SlideTilt[23] := 0.045;
    r_SPC_Buffer_TransferClearance[23] := 52.0;
    r_SPC_Buffer_PeakTonnage[24] := 23500.0;
    r_SPC_Buffer_CushionForce[24] := 3650.0;
    r_SPC_Buffer_SlideTilt[24] := 0.045;
    r_SPC_Buffer_TransferClearance[24] := 52.0;
    r_SPC_Buffer_PeakTonnage[25] := 23500.0;
    r_SPC_Buffer_CushionForce[25] := 3650.0;
    r_SPC_Buffer_SlideTilt[25] := 0.045;
    r_SPC_Buffer_TransferClearance[25] := 52.0;
    r_SPC_Buffer_PeakTonnage[26] := 23500.0;
    r_SPC_Buffer_CushionForce[26] := 3650.0;
    r_SPC_Buffer_SlideTilt[26] := 0.045;
    r_SPC_Buffer_TransferClearance[26] := 52.0;
    r_SPC_Buffer_PeakTonnage[27] := 23500.0;
    r_SPC_Buffer_CushionForce[27] := 3650.0;
    r_SPC_Buffer_SlideTilt[27] := 0.045;
    r_SPC_Buffer_TransferClearance[27] := 52.0;
    r_SPC_Buffer_PeakTonnage[28] := 23500.0;
    r_SPC_Buffer_CushionForce[28] := 3650.0;
    r_SPC_Buffer_SlideTilt[28] := 0.045;
    r_SPC_Buffer_TransferClearance[28] := 52.0;
    r_SPC_Buffer_PeakTonnage[29] := 23500.0;
    r_SPC_Buffer_CushionForce[29] := 3650.0;
    r_SPC_Buffer_SlideTilt[29] := 0.045;
    r_SPC_Buffer_TransferClearance[29] := 52.0;
    r_SPC_Buffer_PeakTonnage[30] := 23500.0;
    r_SPC_Buffer_CushionForce[30] := 3650.0;
    r_SPC_Buffer_SlideTilt[30] := 0.045;
    r_SPC_Buffer_TransferClearance[30] := 52.0;
    r_SPC_Buffer_PeakTonnage[31] := 23500.0;
    r_SPC_Buffer_CushionForce[31] := 3650.0;
    r_SPC_Buffer_SlideTilt[31] := 0.045;
    r_SPC_Buffer_TransferClearance[31] := 52.0;
    r_SPC_Buffer_PeakTonnage[32] := 23500.0;
    r_SPC_Buffer_CushionForce[32] := 3650.0;
    r_SPC_Buffer_SlideTilt[32] := 0.045;
    r_SPC_Buffer_TransferClearance[32] := 52.0;
    r_SPC_Buffer_PeakTonnage[33] := 23500.0;
    r_SPC_Buffer_CushionForce[33] := 3650.0;
    r_SPC_Buffer_SlideTilt[33] := 0.045;
    r_SPC_Buffer_TransferClearance[33] := 52.0;
    r_SPC_Buffer_PeakTonnage[34] := 23500.0;
    r_SPC_Buffer_CushionForce[34] := 3650.0;
    r_SPC_Buffer_SlideTilt[34] := 0.045;
    r_SPC_Buffer_TransferClearance[34] := 52.0;
    r_SPC_Buffer_PeakTonnage[35] := 23500.0;
    r_SPC_Buffer_CushionForce[35] := 3650.0;
    r_SPC_Buffer_SlideTilt[35] := 0.045;
    r_SPC_Buffer_TransferClearance[35] := 52.0;
    r_SPC_Buffer_PeakTonnage[36] := 23500.0;
    r_SPC_Buffer_CushionForce[36] := 3650.0;
    r_SPC_Buffer_SlideTilt[36] := 0.045;
    r_SPC_Buffer_TransferClearance[36] := 52.0;
    r_SPC_Buffer_PeakTonnage[37] := 23500.0;
    r_SPC_Buffer_CushionForce[37] := 3650.0;
    r_SPC_Buffer_SlideTilt[37] := 0.045;
    r_SPC_Buffer_TransferClearance[37] := 52.0;
    r_SPC_Buffer_PeakTonnage[38] := 23500.0;
    r_SPC_Buffer_CushionForce[38] := 3650.0;
    r_SPC_Buffer_SlideTilt[38] := 0.045;
    r_SPC_Buffer_TransferClearance[38] := 52.0;
    r_SPC_Buffer_PeakTonnage[39] := 23500.0;
    r_SPC_Buffer_CushionForce[39] := 3650.0;
    r_SPC_Buffer_SlideTilt[39] := 0.045;
    r_SPC_Buffer_TransferClearance[39] := 52.0;
    r_SPC_Buffer_PeakTonnage[40] := 23500.0;
    r_SPC_Buffer_CushionForce[40] := 3650.0;
    r_SPC_Buffer_SlideTilt[40] := 0.045;
    r_SPC_Buffer_TransferClearance[40] := 52.0;
    r_SPC_Buffer_PeakTonnage[41] := 23500.0;
    r_SPC_Buffer_CushionForce[41] := 3650.0;
    r_SPC_Buffer_SlideTilt[41] := 0.045;
    r_SPC_Buffer_TransferClearance[41] := 52.0;
    r_SPC_Buffer_PeakTonnage[42] := 23500.0;
    r_SPC_Buffer_CushionForce[42] := 3650.0;
    r_SPC_Buffer_SlideTilt[42] := 0.045;
    r_SPC_Buffer_TransferClearance[42] := 52.0;
    r_SPC_Buffer_PeakTonnage[43] := 23500.0;
    r_SPC_Buffer_CushionForce[43] := 3650.0;
    r_SPC_Buffer_SlideTilt[43] := 0.045;
    r_SPC_Buffer_TransferClearance[43] := 52.0;
    r_SPC_Buffer_PeakTonnage[44] := 23500.0;
    r_SPC_Buffer_CushionForce[44] := 3650.0;
    r_SPC_Buffer_SlideTilt[44] := 0.045;
    r_SPC_Buffer_TransferClearance[44] := 52.0;
    r_SPC_Buffer_PeakTonnage[45] := 23500.0;
    r_SPC_Buffer_CushionForce[45] := 3650.0;
    r_SPC_Buffer_SlideTilt[45] := 0.045;
    r_SPC_Buffer_TransferClearance[45] := 52.0;
    r_SPC_Buffer_PeakTonnage[46] := 23500.0;
    r_SPC_Buffer_CushionForce[46] := 3650.0;
    r_SPC_Buffer_SlideTilt[46] := 0.045;
    r_SPC_Buffer_TransferClearance[46] := 52.0;
    r_SPC_Buffer_PeakTonnage[47] := 23500.0;
    r_SPC_Buffer_CushionForce[47] := 3650.0;
    r_SPC_Buffer_SlideTilt[47] := 0.045;
    r_SPC_Buffer_TransferClearance[47] := 52.0;
    r_SPC_Buffer_PeakTonnage[48] := 23500.0;
    r_SPC_Buffer_CushionForce[48] := 3650.0;
    r_SPC_Buffer_SlideTilt[48] := 0.045;
    r_SPC_Buffer_TransferClearance[48] := 52.0;
    r_SPC_Buffer_PeakTonnage[49] := 23500.0;
    r_SPC_Buffer_CushionForce[49] := 3650.0;
    r_SPC_Buffer_SlideTilt[49] := 0.045;
    r_SPC_Buffer_TransferClearance[49] := 52.0;
    r_SPC_Buffer_PeakTonnage[50] := 23500.0;
    r_SPC_Buffer_CushionForce[50] := 3650.0;
    r_SPC_Buffer_SlideTilt[50] := 0.045;
    r_SPC_Buffer_TransferClearance[50] := 52.0;

    (* --- 0.15 PackML & State Machine Reset Initialization --- *)
    di_PackML_CurrentState := 2; (* STOPPED *)
    di_PackML_TargetState := 2;
    di_PackML_PreviousState := 0;
    r_PackML_StateDwellTimer := 0.0;
    r_PackML_StateTimeoutLimit := 30.0;
    b_PackML_StateTransitionComplete := FALSE;
    di_PackML_SubStepIndex := 0;
    di_ContinuousStrokeCounter := 0;
    r_CycleTimerCurrentStroke := 0.0;
    r_CycleTimerLastCompletedStroke := 2.85; (* [s] *)
    b_ColdStartInitialized := TRUE;
END_IF;

(* ============================================================================================== *)
(* PHASE 1: ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL SAFETY PERIMETER & CROSS-MONITORING        *)
(* Strict dual-channel equivalence verification, discrepancy timers, dynamic muting window       *)
(* and hydraulic mechanical ram safety catcher anti-gravity drop monitoring.                     *)
(* ============================================================================================== *)

(* --- 1.1 Dual-Channel Emergency Stop Monitoring --- *)
IF (b_EmergencyStopTrip_ChA = b_EmergencyStopTrip_ChB) THEN
    r_SafetyDiscrepancyTimer_EStop := 0.0;
    b_DualChannelEStopHealthy := b_EmergencyStopTrip_ChA; (* TRUE = Healthy, FALSE = E-Stop Active *)
ELSE
    r_SafetyDiscrepancyTimer_EStop := r_SafetyDiscrepancyTimer_EStop + r_TaskScanTime_DeltaT;
    IF (r_SafetyDiscrepancyTimer_EStop > r_SafetyDiscrepancyMaxLimit) THEN
        b_DualChannelEStopHealthy := FALSE; (* Trip Cat 4 safety shutdown on channel discrepancy *)
    END_IF;
END_IF;

(* --- 1.2 Optical Light Curtain Dual-Channel Monitoring & Non-Hazardous Upstroke Muting --- *)
IF (r_PressCrankVirtualAngle >= 185.0) AND (r_PressCrankVirtualAngle <= 350.0) AND (r_SlideVelocityMeasured >= 0.0) THEN
    b_SafetyMutingActive := TRUE;
ELSE
    b_SafetyMutingActive := FALSE;
END_IF;

IF (b_SafetyCurtainInterlock_ChA = b_SafetyCurtainInterlock_ChB) THEN
    r_SafetyDiscrepancyTimer_Curtain := 0.0;
    IF b_SafetyMutingActive THEN
        b_DualChannelCurtainHealthy := TRUE;
    ELSE
        b_DualChannelCurtainHealthy := b_SafetyCurtainInterlock_ChA;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_Curtain := r_SafetyDiscrepancyTimer_Curtain + r_TaskScanTime_DeltaT;
    IF (r_SafetyDiscrepancyTimer_Curtain > r_SafetyDiscrepancyMaxLimit) AND (NOT b_SafetyMutingActive) THEN
        b_DualChannelCurtainHealthy := FALSE;
    END_IF;
END_IF;

(* --- 1.3 Tooling Perimeter Gate Interlock Dual-Channel Cross-Check --- *)
IF (b_SafetyGateInterlock_ChA = b_SafetyGateInterlock_ChB) THEN
    r_SafetyDiscrepancyTimer_Gate := 0.0;
    b_DualChannelGateHealthy := b_SafetyGateInterlock_ChA;
ELSE
    r_SafetyDiscrepancyTimer_Gate := r_SafetyDiscrepancyTimer_Gate + r_TaskScanTime_DeltaT;
    IF (r_SafetyDiscrepancyTimer_Gate > r_SafetyDiscrepancyMaxLimit) THEN
        b_DualChannelGateHealthy := FALSE;
    END_IF;
END_IF;

(* --- 1.4 Unintended Gravity Drift / Ram Anti-Drop Monitoring --- *)
IF (di_PackML_CurrentState = 2) OR (di_PackML_CurrentState = 4) OR (di_PackML_CurrentState = 9) THEN
    IF (r_SlideLinearEncoderPos_TMR_ChA < (r_RamHaltPositionBaseline - 0.35)) THEN
        b_RamDropDetectionFault := TRUE;
    END_IF;
ELSE
    r_RamHaltPositionBaseline := r_SlideLinearEncoderPos_TMR_ChA;
END_IF;

(* --- 1.5 Master Cat 4 Safety Actuator Interlocking --- *)
IF (NOT b_DualChannelEStopHealthy) OR (NOT b_DualChannelCurtainHealthy) OR (NOT b_DualChannelGateHealthy) OR b_RamDropDetectionFault THEN
    b_SafetyHydraulicDumpActive := TRUE;
    b_SafetyRamLockReleaseCommand := FALSE;
    b_EmergencyAbortActive := TRUE;
ELSE
    b_SafetyHydraulicDumpActive := FALSE;
    b_SafetyRamLockReleaseCommand := TRUE;
END_IF;

(* ============================================================================================== *)
(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* Transducer Triads:                                                                            *)
(*  Triad 1: Main Press Gross Tie-Rod Stamping Tonnage [kN]                                       *)
(*  Triad 2: Common Cushion Hydraulic Accumulator Header Pressure [bar]                           *)
(*  Triad 3: Optical Linear Scale Ram Vertical Absolute Position [mm]                            *)
(*  Triad 4: Master Electronic Cam Crankshaft Resolver Angle [deg]                                *)
(* ============================================================================================== *)

(* ============================================================================================== *)
(* TRIAD 1: GROSS STAMPING TONNAGE [kN] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 1.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_PressTotalTonnage_TMR_ChA < 0.0) THEN
    r_TMR_Triad1_ChA_Value := 0.0;
ELSIF (r_PressTotalTonnage_TMR_ChA > 32000.0) THEN
    r_TMR_Triad1_ChA_Value := 32000.0;
ELSE
    r_TMR_Triad1_ChA_Value := r_PressTotalTonnage_TMR_ChA;
END_IF;

IF (r_PressTotalTonnage_TMR_ChB < 0.0) THEN
    r_TMR_Triad1_ChB_Value := 0.0;
ELSIF (r_PressTotalTonnage_TMR_ChB > 32000.0) THEN
    r_TMR_Triad1_ChB_Value := 32000.0;
ELSE
    r_TMR_Triad1_ChB_Value := r_PressTotalTonnage_TMR_ChB;
END_IF;

IF (r_PressTotalTonnage_TMR_ChC < 0.0) THEN
    r_TMR_Triad1_ChC_Value := 0.0;
ELSIF (r_PressTotalTonnage_TMR_ChC > 32000.0) THEN
    r_TMR_Triad1_ChC_Value := 32000.0;
ELSE
    r_TMR_Triad1_ChC_Value := r_PressTotalTonnage_TMR_ChC;
END_IF;

(* --- 1.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad1_ChA_Value - r_TMR_Triad1_ChB_Value) > r_TMR_Triad1_DiscrepancyThreshold THEN
    b_TMR_Triad1_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad1_Timer_AB := r_TMR_Triad1_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad1_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad1_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad1_ChB_Value - r_TMR_Triad1_ChC_Value) > r_TMR_Triad1_DiscrepancyThreshold THEN
    b_TMR_Triad1_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad1_Timer_BC := r_TMR_Triad1_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad1_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad1_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad1_ChC_Value - r_TMR_Triad1_ChA_Value) > r_TMR_Triad1_DiscrepancyThreshold THEN
    b_TMR_Triad1_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad1_Timer_CA := r_TMR_Triad1_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad1_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad1_Timer_CA := 0.0;
END_IF;

(* --- 1.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad1_Timer_AB > r_TMR_Triad1_DiscrepancyMaxDuration) AND (r_TMR_Triad1_Timer_CA > r_TMR_Triad1_DiscrepancyMaxDuration) THEN
    b_TMR_Triad1_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad1_Timer_AB > r_TMR_Triad1_DiscrepancyMaxDuration) AND (r_TMR_Triad1_Timer_BC > r_TMR_Triad1_DiscrepancyMaxDuration) THEN
    b_TMR_Triad1_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad1_Timer_BC > r_TMR_Triad1_DiscrepancyMaxDuration) AND (r_TMR_Triad1_Timer_CA > r_TMR_Triad1_DiscrepancyMaxDuration) THEN
    b_TMR_Triad1_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad1_ChannelFailed_ChA := FALSE;
    b_TMR_Triad1_ChannelFailed_ChB := FALSE;
    b_TMR_Triad1_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 1.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad1_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad1_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad1_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad1_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad1_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad1_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 1.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad1_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad1_ChA_Value >= r_TMR_Triad1_ChB_Value) AND (r_TMR_Triad1_ChA_Value <= r_TMR_Triad1_ChC_Value)) OR
       ((r_TMR_Triad1_ChA_Value <= r_TMR_Triad1_ChB_Value) AND (r_TMR_Triad1_ChA_Value >= r_TMR_Triad1_ChC_Value)) THEN
        r_TMR_Triad1_VotedValue := r_TMR_Triad1_ChA_Value;
    ELSIF ((r_TMR_Triad1_ChB_Value >= r_TMR_Triad1_ChA_Value) AND (r_TMR_Triad1_ChB_Value <= r_TMR_Triad1_ChC_Value)) OR
          ((r_TMR_Triad1_ChB_Value <= r_TMR_Triad1_ChA_Value) AND (r_TMR_Triad1_ChB_Value >= r_TMR_Triad1_ChC_Value)) THEN
        r_TMR_Triad1_VotedValue := r_TMR_Triad1_ChB_Value;
    ELSE
        r_TMR_Triad1_VotedValue := r_TMR_Triad1_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad1_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad1_ChannelFailed_ChA THEN
        r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChB_Value + r_TMR_Triad1_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad1_ChannelFailed_ChB THEN
        r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChA_Value + r_TMR_Triad1_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChA_Value + r_TMR_Triad1_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChA_Value + r_TMR_Triad1_ChB_Value + r_TMR_Triad1_ChC_Value) / 3.0;
END_IF;

(* ============================================================================================== *)
(* TRIAD 2: CUSHION ACCUMULATOR PRESSURE [bar] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 2.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_CushionManifoldPressure_TMR_ChA < 0.0) THEN
    r_TMR_Triad2_ChA_Value := 0.0;
ELSIF (r_CushionManifoldPressure_TMR_ChA > 400.0) THEN
    r_TMR_Triad2_ChA_Value := 400.0;
ELSE
    r_TMR_Triad2_ChA_Value := r_CushionManifoldPressure_TMR_ChA;
END_IF;

IF (r_CushionManifoldPressure_TMR_ChB < 0.0) THEN
    r_TMR_Triad2_ChB_Value := 0.0;
ELSIF (r_CushionManifoldPressure_TMR_ChB > 400.0) THEN
    r_TMR_Triad2_ChB_Value := 400.0;
ELSE
    r_TMR_Triad2_ChB_Value := r_CushionManifoldPressure_TMR_ChB;
END_IF;

IF (r_CushionManifoldPressure_TMR_ChC < 0.0) THEN
    r_TMR_Triad2_ChC_Value := 0.0;
ELSIF (r_CushionManifoldPressure_TMR_ChC > 400.0) THEN
    r_TMR_Triad2_ChC_Value := 400.0;
ELSE
    r_TMR_Triad2_ChC_Value := r_CushionManifoldPressure_TMR_ChC;
END_IF;

(* --- 2.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad2_ChA_Value - r_TMR_Triad2_ChB_Value) > r_TMR_Triad2_DiscrepancyThreshold THEN
    b_TMR_Triad2_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad2_Timer_AB := r_TMR_Triad2_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad2_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad2_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad2_ChB_Value - r_TMR_Triad2_ChC_Value) > r_TMR_Triad2_DiscrepancyThreshold THEN
    b_TMR_Triad2_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad2_Timer_BC := r_TMR_Triad2_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad2_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad2_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad2_ChC_Value - r_TMR_Triad2_ChA_Value) > r_TMR_Triad2_DiscrepancyThreshold THEN
    b_TMR_Triad2_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad2_Timer_CA := r_TMR_Triad2_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad2_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad2_Timer_CA := 0.0;
END_IF;

(* --- 2.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad2_Timer_AB > r_TMR_Triad2_DiscrepancyMaxDuration) AND (r_TMR_Triad2_Timer_CA > r_TMR_Triad2_DiscrepancyMaxDuration) THEN
    b_TMR_Triad2_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad2_Timer_AB > r_TMR_Triad2_DiscrepancyMaxDuration) AND (r_TMR_Triad2_Timer_BC > r_TMR_Triad2_DiscrepancyMaxDuration) THEN
    b_TMR_Triad2_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad2_Timer_BC > r_TMR_Triad2_DiscrepancyMaxDuration) AND (r_TMR_Triad2_Timer_CA > r_TMR_Triad2_DiscrepancyMaxDuration) THEN
    b_TMR_Triad2_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad2_ChannelFailed_ChA := FALSE;
    b_TMR_Triad2_ChannelFailed_ChB := FALSE;
    b_TMR_Triad2_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 2.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad2_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad2_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad2_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad2_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad2_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad2_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 2.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad2_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad2_ChA_Value >= r_TMR_Triad2_ChB_Value) AND (r_TMR_Triad2_ChA_Value <= r_TMR_Triad2_ChC_Value)) OR
       ((r_TMR_Triad2_ChA_Value <= r_TMR_Triad2_ChB_Value) AND (r_TMR_Triad2_ChA_Value >= r_TMR_Triad2_ChC_Value)) THEN
        r_TMR_Triad2_VotedValue := r_TMR_Triad2_ChA_Value;
    ELSIF ((r_TMR_Triad2_ChB_Value >= r_TMR_Triad2_ChA_Value) AND (r_TMR_Triad2_ChB_Value <= r_TMR_Triad2_ChC_Value)) OR
          ((r_TMR_Triad2_ChB_Value <= r_TMR_Triad2_ChA_Value) AND (r_TMR_Triad2_ChB_Value >= r_TMR_Triad2_ChC_Value)) THEN
        r_TMR_Triad2_VotedValue := r_TMR_Triad2_ChB_Value;
    ELSE
        r_TMR_Triad2_VotedValue := r_TMR_Triad2_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad2_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad2_ChannelFailed_ChA THEN
        r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChB_Value + r_TMR_Triad2_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad2_ChannelFailed_ChB THEN
        r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChA_Value + r_TMR_Triad2_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChA_Value + r_TMR_Triad2_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChA_Value + r_TMR_Triad2_ChB_Value + r_TMR_Triad2_ChC_Value) / 3.0;
END_IF;

(* ============================================================================================== *)
(* TRIAD 3: SLIDE OPTICAL LINEAR POSITION [mm] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 3.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_SlideLinearEncoderPos_TMR_ChA < 0.0) THEN
    r_TMR_Triad3_ChA_Value := 0.0;
ELSIF (r_SlideLinearEncoderPos_TMR_ChA > 1200.0) THEN
    r_TMR_Triad3_ChA_Value := 1200.0;
ELSE
    r_TMR_Triad3_ChA_Value := r_SlideLinearEncoderPos_TMR_ChA;
END_IF;

IF (r_SlideLinearEncoderPos_TMR_ChB < 0.0) THEN
    r_TMR_Triad3_ChB_Value := 0.0;
ELSIF (r_SlideLinearEncoderPos_TMR_ChB > 1200.0) THEN
    r_TMR_Triad3_ChB_Value := 1200.0;
ELSE
    r_TMR_Triad3_ChB_Value := r_SlideLinearEncoderPos_TMR_ChB;
END_IF;

IF (r_SlideLinearEncoderPos_TMR_ChC < 0.0) THEN
    r_TMR_Triad3_ChC_Value := 0.0;
ELSIF (r_SlideLinearEncoderPos_TMR_ChC > 1200.0) THEN
    r_TMR_Triad3_ChC_Value := 1200.0;
ELSE
    r_TMR_Triad3_ChC_Value := r_SlideLinearEncoderPos_TMR_ChC;
END_IF;

(* --- 3.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad3_ChA_Value - r_TMR_Triad3_ChB_Value) > r_TMR_Triad3_DiscrepancyThreshold THEN
    b_TMR_Triad3_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad3_Timer_AB := r_TMR_Triad3_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad3_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad3_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad3_ChB_Value - r_TMR_Triad3_ChC_Value) > r_TMR_Triad3_DiscrepancyThreshold THEN
    b_TMR_Triad3_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad3_Timer_BC := r_TMR_Triad3_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad3_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad3_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad3_ChC_Value - r_TMR_Triad3_ChA_Value) > r_TMR_Triad3_DiscrepancyThreshold THEN
    b_TMR_Triad3_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad3_Timer_CA := r_TMR_Triad3_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad3_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad3_Timer_CA := 0.0;
END_IF;

(* --- 3.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad3_Timer_AB > r_TMR_Triad3_DiscrepancyMaxDuration) AND (r_TMR_Triad3_Timer_CA > r_TMR_Triad3_DiscrepancyMaxDuration) THEN
    b_TMR_Triad3_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad3_Timer_AB > r_TMR_Triad3_DiscrepancyMaxDuration) AND (r_TMR_Triad3_Timer_BC > r_TMR_Triad3_DiscrepancyMaxDuration) THEN
    b_TMR_Triad3_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad3_Timer_BC > r_TMR_Triad3_DiscrepancyMaxDuration) AND (r_TMR_Triad3_Timer_CA > r_TMR_Triad3_DiscrepancyMaxDuration) THEN
    b_TMR_Triad3_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad3_ChannelFailed_ChA := FALSE;
    b_TMR_Triad3_ChannelFailed_ChB := FALSE;
    b_TMR_Triad3_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 3.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad3_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad3_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad3_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad3_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad3_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad3_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 3.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad3_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad3_ChA_Value >= r_TMR_Triad3_ChB_Value) AND (r_TMR_Triad3_ChA_Value <= r_TMR_Triad3_ChC_Value)) OR
       ((r_TMR_Triad3_ChA_Value <= r_TMR_Triad3_ChB_Value) AND (r_TMR_Triad3_ChA_Value >= r_TMR_Triad3_ChC_Value)) THEN
        r_TMR_Triad3_VotedValue := r_TMR_Triad3_ChA_Value;
    ELSIF ((r_TMR_Triad3_ChB_Value >= r_TMR_Triad3_ChA_Value) AND (r_TMR_Triad3_ChB_Value <= r_TMR_Triad3_ChC_Value)) OR
          ((r_TMR_Triad3_ChB_Value <= r_TMR_Triad3_ChA_Value) AND (r_TMR_Triad3_ChB_Value >= r_TMR_Triad3_ChC_Value)) THEN
        r_TMR_Triad3_VotedValue := r_TMR_Triad3_ChB_Value;
    ELSE
        r_TMR_Triad3_VotedValue := r_TMR_Triad3_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad3_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad3_ChannelFailed_ChA THEN
        r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChB_Value + r_TMR_Triad3_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad3_ChannelFailed_ChB THEN
        r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChA_Value + r_TMR_Triad3_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChA_Value + r_TMR_Triad3_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChA_Value + r_TMR_Triad3_ChB_Value + r_TMR_Triad3_ChC_Value) / 3.0;
END_IF;

(* ============================================================================================== *)
(* TRIAD 4: MASTER CRANK RESOLVER ANGLE [deg] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 4.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_TransferFeederSyncAngle_TMR_ChA < 0.0) THEN
    r_TMR_Triad4_ChA_Value := 0.0;
ELSIF (r_TransferFeederSyncAngle_TMR_ChA > 360.0) THEN
    r_TMR_Triad4_ChA_Value := 360.0;
ELSE
    r_TMR_Triad4_ChA_Value := r_TransferFeederSyncAngle_TMR_ChA;
END_IF;

IF (r_TransferFeederSyncAngle_TMR_ChB < 0.0) THEN
    r_TMR_Triad4_ChB_Value := 0.0;
ELSIF (r_TransferFeederSyncAngle_TMR_ChB > 360.0) THEN
    r_TMR_Triad4_ChB_Value := 360.0;
ELSE
    r_TMR_Triad4_ChB_Value := r_TransferFeederSyncAngle_TMR_ChB;
END_IF;

IF (r_TransferFeederSyncAngle_TMR_ChC < 0.0) THEN
    r_TMR_Triad4_ChC_Value := 0.0;
ELSIF (r_TransferFeederSyncAngle_TMR_ChC > 360.0) THEN
    r_TMR_Triad4_ChC_Value := 360.0;
ELSE
    r_TMR_Triad4_ChC_Value := r_TransferFeederSyncAngle_TMR_ChC;
END_IF;

(* --- 4.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad4_ChA_Value - r_TMR_Triad4_ChB_Value) > r_TMR_Triad4_DiscrepancyThreshold THEN
    b_TMR_Triad4_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad4_Timer_AB := r_TMR_Triad4_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad4_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad4_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad4_ChB_Value - r_TMR_Triad4_ChC_Value) > r_TMR_Triad4_DiscrepancyThreshold THEN
    b_TMR_Triad4_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad4_Timer_BC := r_TMR_Triad4_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad4_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad4_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad4_ChC_Value - r_TMR_Triad4_ChA_Value) > r_TMR_Triad4_DiscrepancyThreshold THEN
    b_TMR_Triad4_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad4_Timer_CA := r_TMR_Triad4_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad4_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad4_Timer_CA := 0.0;
END_IF;

(* --- 4.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad4_Timer_AB > r_TMR_Triad4_DiscrepancyMaxDuration) AND (r_TMR_Triad4_Timer_CA > r_TMR_Triad4_DiscrepancyMaxDuration) THEN
    b_TMR_Triad4_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad4_Timer_AB > r_TMR_Triad4_DiscrepancyMaxDuration) AND (r_TMR_Triad4_Timer_BC > r_TMR_Triad4_DiscrepancyMaxDuration) THEN
    b_TMR_Triad4_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad4_Timer_BC > r_TMR_Triad4_DiscrepancyMaxDuration) AND (r_TMR_Triad4_Timer_CA > r_TMR_Triad4_DiscrepancyMaxDuration) THEN
    b_TMR_Triad4_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad4_ChannelFailed_ChA := FALSE;
    b_TMR_Triad4_ChannelFailed_ChB := FALSE;
    b_TMR_Triad4_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 4.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad4_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad4_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad4_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad4_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad4_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad4_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 4.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad4_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad4_ChA_Value >= r_TMR_Triad4_ChB_Value) AND (r_TMR_Triad4_ChA_Value <= r_TMR_Triad4_ChC_Value)) OR
       ((r_TMR_Triad4_ChA_Value <= r_TMR_Triad4_ChB_Value) AND (r_TMR_Triad4_ChA_Value >= r_TMR_Triad4_ChC_Value)) THEN
        r_TMR_Triad4_VotedValue := r_TMR_Triad4_ChA_Value;
    ELSIF ((r_TMR_Triad4_ChB_Value >= r_TMR_Triad4_ChA_Value) AND (r_TMR_Triad4_ChB_Value <= r_TMR_Triad4_ChC_Value)) OR
          ((r_TMR_Triad4_ChB_Value <= r_TMR_Triad4_ChA_Value) AND (r_TMR_Triad4_ChB_Value >= r_TMR_Triad4_ChC_Value)) THEN
        r_TMR_Triad4_VotedValue := r_TMR_Triad4_ChB_Value;
    ELSE
        r_TMR_Triad4_VotedValue := r_TMR_Triad4_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad4_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad4_ChannelFailed_ChA THEN
        r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChB_Value + r_TMR_Triad4_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad4_ChannelFailed_ChB THEN
        r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChA_Value + r_TMR_Triad4_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChA_Value + r_TMR_Triad4_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChA_Value + r_TMR_Triad4_ChB_Value + r_TMR_Triad4_ChC_Value) / 3.0;
END_IF;

(* --- 2.6 Map Consolidated 2oo3 Transducer Readings to Primary System Registers --- *)
r_EstimatedPressTotalTonnage := r_TMR_Triad1_VotedValue;
r_SlideCornerPosition_LF := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_LF) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_LF);
r_SlideCornerPosition_RF := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_RF) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_RF);
r_SlideCornerPosition_LR := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_LR) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_LR);
r_SlideCornerPosition_RR := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_RR) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_RR);

(* ============================================================================================== *)
(* PHASE 3: 8-POINT ACTIVE DIE CUSHION PROFILING, ECCENTRIC TILT & TRANSFER SYNCHRONIZATION      *)
(* Integrated Cyber-Physical Subsystems:                                                         *)
(*  3.1 8-Point Dynamic Blankholder Force Profiling & Punch Impact Pre-Acceleration             *)
(*  3.2 Closed-Loop Cushion Pin PID Dynamic Pressure Trimming & Controlled Decompression        *)
(*  3.3 Dynamic 4-Corner Eccentric Off-Center Load Moment & Slide Tilt Compensation             *)
(*  3.4 Multi-Axis Electronic Transfer Servo Feeder Dynamic E-CAM Interpolation & Collision Guard*)
(*  3.5 Dynamic Tonnage Envelope Supervision & Ultra-Fast Hydraulic Decompression (<15 ms)       *)
(* ============================================================================================== *)

(* --- 3.1 8-Point Dynamic Blankholder Force Spline Interpolation --- *)
(* Locate current slide position bracket within 10 profile nodes *)
di_InterpolationIndex := 1;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[1]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[2]) THEN
    di_InterpolationIndex := 1;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[2]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[3]) THEN
    di_InterpolationIndex := 2;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[3]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[4]) THEN
    di_InterpolationIndex := 3;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[4]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[5]) THEN
    di_InterpolationIndex := 4;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[5]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[6]) THEN
    di_InterpolationIndex := 5;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[6]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[7]) THEN
    di_InterpolationIndex := 6;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[7]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[8]) THEN
    di_InterpolationIndex := 7;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[8]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[9]) THEN
    di_InterpolationIndex := 8;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[9]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[10]) THEN
    di_InterpolationIndex := 9;
END_IF;

(* Compute Normalized Linear Interpolation Weight Ratio [0.0..1.0] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_TempScalar_A := r_CushionProfile_StrokeNodes[di_InterpolationIndex] - r_CushionProfile_StrokeNodes[di_InterpolationIndex + 1];
    IF ABS(r_TempScalar_A) > 0.001 THEN
        r_InterpolationFraction := (r_SlideLinearEncoderPos_TMR_ChA - r_CushionProfile_StrokeNodes[di_InterpolationIndex + 1]) / r_TempScalar_A;
        IF r_InterpolationFraction < 0.0 THEN r_InterpolationFraction := 0.0; END_IF;
        IF r_InterpolationFraction > 1.0 THEN r_InterpolationFraction := 1.0; END_IF;
    ELSE
        r_InterpolationFraction := 0.0;
    END_IF;
ELSE
    r_InterpolationFraction := 0.0;
END_IF;

(* Cushion Pin P1 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[1] := r_CushionProfile_TargetForceMatrix[1, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[1, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[1, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[1] := 0.0;
END_IF;

(* Cushion Pin P2 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[2] := r_CushionProfile_TargetForceMatrix[2, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[2, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[2, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[2] := 0.0;
END_IF;

(* Cushion Pin P3 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[3] := r_CushionProfile_TargetForceMatrix[3, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[3, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[3, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[3] := 0.0;
END_IF;

(* Cushion Pin P4 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[4] := r_CushionProfile_TargetForceMatrix[4, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[4, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[4, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[4] := 0.0;
END_IF;

(* Cushion Pin P5 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[5] := r_CushionProfile_TargetForceMatrix[5, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[5, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[5, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[5] := 0.0;
END_IF;

(* Cushion Pin P6 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[6] := r_CushionProfile_TargetForceMatrix[6, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[6, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[6, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[6] := 0.0;
END_IF;

(* Cushion Pin P7 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[7] := r_CushionProfile_TargetForceMatrix[7, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[7, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[7, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[7] := 0.0;
END_IF;

(* Cushion Pin P8 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[8] := r_CushionProfile_TargetForceMatrix[8, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[8, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[8, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[8] := 0.0;
END_IF;

(* --- Pre-Acceleration Impact Mitigation --- *)
(* If slide is within pre-acceleration travel above blankholder impact, accelerate cushion downward *)
IF (r_SlideLinearEncoderPos_TMR_ChA <= (r_CushionProfile_StrokeNodes[3] + r_CushionPreAccelerationTravel)) AND
   (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[3]) AND (r_SlideVelocityMeasured < -10.0) THEN
    b_DieCushionPreAccelerationActive := TRUE;
    r_CushionInstantTargetForce[1] := r_CushionInstantTargetForce[1] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[2] := r_CushionInstantTargetForce[2] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[3] := r_CushionInstantTargetForce[3] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[4] := r_CushionInstantTargetForce[4] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[5] := r_CushionInstantTargetForce[5] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[6] := r_CushionInstantTargetForce[6] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[7] := r_CushionInstantTargetForce[7] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[8] := r_CushionInstantTargetForce[8] * 0.45; (* Soften cushion resistance during pre-drop *)
ELSE
    b_DieCushionPreAccelerationActive := FALSE;
END_IF;

(* --- 3.2 Closed-Loop PID Cushion Pin Force Regulation & Servo Trims --- *)
(* Cushion Pin P1 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[1] := r_CushionInstantTargetForce[1] - r_CushionPointForce_P1;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[1] := r_CushionPID_IntegralState[1] + (r_CushionForceTrackingError[1] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[1] > 500.0 THEN r_CushionPID_IntegralState[1] := 500.0; END_IF;
IF r_CushionPID_IntegralState[1] < -500.0 THEN r_CushionPID_IntegralState[1] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[1] - r_CushionPID_DerivativeState[1]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[1] := r_CushionForceTrackingError[1];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P1 := (r_CushionPID_Kp * r_CushionForceTrackingError[1]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[1]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P1 > 100.0 THEN r_CushionServoValveCommand_P1 := 100.0; END_IF;
IF r_CushionServoValveCommand_P1 < -100.0 THEN r_CushionServoValveCommand_P1 := -100.0; END_IF;

(* Cushion Pin P2 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[2] := r_CushionInstantTargetForce[2] - r_CushionPointForce_P2;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[2] := r_CushionPID_IntegralState[2] + (r_CushionForceTrackingError[2] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[2] > 500.0 THEN r_CushionPID_IntegralState[2] := 500.0; END_IF;
IF r_CushionPID_IntegralState[2] < -500.0 THEN r_CushionPID_IntegralState[2] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[2] - r_CushionPID_DerivativeState[2]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[2] := r_CushionForceTrackingError[2];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P2 := (r_CushionPID_Kp * r_CushionForceTrackingError[2]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[2]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P2 > 100.0 THEN r_CushionServoValveCommand_P2 := 100.0; END_IF;
IF r_CushionServoValveCommand_P2 < -100.0 THEN r_CushionServoValveCommand_P2 := -100.0; END_IF;

(* Cushion Pin P3 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[3] := r_CushionInstantTargetForce[3] - r_CushionPointForce_P3;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[3] := r_CushionPID_IntegralState[3] + (r_CushionForceTrackingError[3] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[3] > 500.0 THEN r_CushionPID_IntegralState[3] := 500.0; END_IF;
IF r_CushionPID_IntegralState[3] < -500.0 THEN r_CushionPID_IntegralState[3] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[3] - r_CushionPID_DerivativeState[3]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[3] := r_CushionForceTrackingError[3];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P3 := (r_CushionPID_Kp * r_CushionForceTrackingError[3]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[3]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P3 > 100.0 THEN r_CushionServoValveCommand_P3 := 100.0; END_IF;
IF r_CushionServoValveCommand_P3 < -100.0 THEN r_CushionServoValveCommand_P3 := -100.0; END_IF;

(* Cushion Pin P4 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[4] := r_CushionInstantTargetForce[4] - r_CushionPointForce_P4;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[4] := r_CushionPID_IntegralState[4] + (r_CushionForceTrackingError[4] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[4] > 500.0 THEN r_CushionPID_IntegralState[4] := 500.0; END_IF;
IF r_CushionPID_IntegralState[4] < -500.0 THEN r_CushionPID_IntegralState[4] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[4] - r_CushionPID_DerivativeState[4]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[4] := r_CushionForceTrackingError[4];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P4 := (r_CushionPID_Kp * r_CushionForceTrackingError[4]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[4]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P4 > 100.0 THEN r_CushionServoValveCommand_P4 := 100.0; END_IF;
IF r_CushionServoValveCommand_P4 < -100.0 THEN r_CushionServoValveCommand_P4 := -100.0; END_IF;

(* Cushion Pin P5 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[5] := r_CushionInstantTargetForce[5] - r_CushionPointForce_P5;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[5] := r_CushionPID_IntegralState[5] + (r_CushionForceTrackingError[5] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[5] > 500.0 THEN r_CushionPID_IntegralState[5] := 500.0; END_IF;
IF r_CushionPID_IntegralState[5] < -500.0 THEN r_CushionPID_IntegralState[5] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[5] - r_CushionPID_DerivativeState[5]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[5] := r_CushionForceTrackingError[5];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P5 := (r_CushionPID_Kp * r_CushionForceTrackingError[5]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[5]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P5 > 100.0 THEN r_CushionServoValveCommand_P5 := 100.0; END_IF;
IF r_CushionServoValveCommand_P5 < -100.0 THEN r_CushionServoValveCommand_P5 := -100.0; END_IF;

(* Cushion Pin P6 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[6] := r_CushionInstantTargetForce[6] - r_CushionPointForce_P6;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[6] := r_CushionPID_IntegralState[6] + (r_CushionForceTrackingError[6] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[6] > 500.0 THEN r_CushionPID_IntegralState[6] := 500.0; END_IF;
IF r_CushionPID_IntegralState[6] < -500.0 THEN r_CushionPID_IntegralState[6] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[6] - r_CushionPID_DerivativeState[6]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[6] := r_CushionForceTrackingError[6];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P6 := (r_CushionPID_Kp * r_CushionForceTrackingError[6]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[6]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P6 > 100.0 THEN r_CushionServoValveCommand_P6 := 100.0; END_IF;
IF r_CushionServoValveCommand_P6 < -100.0 THEN r_CushionServoValveCommand_P6 := -100.0; END_IF;

(* Cushion Pin P7 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[7] := r_CushionInstantTargetForce[7] - r_CushionPointForce_P7;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[7] := r_CushionPID_IntegralState[7] + (r_CushionForceTrackingError[7] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[7] > 500.0 THEN r_CushionPID_IntegralState[7] := 500.0; END_IF;
IF r_CushionPID_IntegralState[7] < -500.0 THEN r_CushionPID_IntegralState[7] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[7] - r_CushionPID_DerivativeState[7]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[7] := r_CushionForceTrackingError[7];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P7 := (r_CushionPID_Kp * r_CushionForceTrackingError[7]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[7]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P7 > 100.0 THEN r_CushionServoValveCommand_P7 := 100.0; END_IF;
IF r_CushionServoValveCommand_P7 < -100.0 THEN r_CushionServoValveCommand_P7 := -100.0; END_IF;

(* Cushion Pin P8 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[8] := r_CushionInstantTargetForce[8] - r_CushionPointForce_P8;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[8] := r_CushionPID_IntegralState[8] + (r_CushionForceTrackingError[8] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[8] > 500.0 THEN r_CushionPID_IntegralState[8] := 500.0; END_IF;
IF r_CushionPID_IntegralState[8] < -500.0 THEN r_CushionPID_IntegralState[8] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[8] - r_CushionPID_DerivativeState[8]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[8] := r_CushionForceTrackingError[8];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P8 := (r_CushionPID_Kp * r_CushionForceTrackingError[8]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[8]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P8 > 100.0 THEN r_CushionServoValveCommand_P8 := 100.0; END_IF;
IF r_CushionServoValveCommand_P8 < -100.0 THEN r_CushionServoValveCommand_P8 := -100.0; END_IF;

(* Total Consolidated Blankholder Cushion Force [kN] *)
r_EstimatedCushionTotalForce := r_CushionPointForce_P1 + r_CushionPointForce_P2 + r_CushionPointForce_P3 + r_CushionPointForce_P4 +
                               r_CushionPointForce_P5 + r_CushionPointForce_P6 + r_CushionPointForce_P7 + r_CushionPointForce_P8;

(* --- 3.3 Dynamic 4-Corner Eccentric Off-Center Load Moments & Active Tilt Compensation --- *)
(* Moment arms: Longitudinal distance X = 3.700m (span +/-1.85m), Lateral distance Y = 2.400m (span +/-1.20m) *)
r_EstimatedEccentricMoment_Mx := ((r_SlideCornerTonnage_LF + r_SlideCornerTonnage_RF) - (r_SlideCornerTonnage_LR + r_SlideCornerTonnage_RR)) * 1.200; (* [kN*m] *)
r_EstimatedEccentricMoment_My := ((r_SlideCornerTonnage_RF + r_SlideCornerTonnage_RR) - (r_SlideCornerTonnage_LF + r_SlideCornerTonnage_LR)) * 1.850; (* [kN*m] *)

(* Geometric angular tilt calculated from 4 linear position encoders [mm/m] *)
r_SlideTiltAngle_Roll_X := ((r_SlideCornerPosition_RF + r_SlideCornerPosition_RR) - (r_SlideCornerPosition_LF + r_SlideCornerPosition_LR)) / (2.0 * 3.700);
r_SlideTiltAngle_Pitch_Y := ((r_SlideCornerPosition_LF + r_SlideCornerPosition_RF) - (r_SlideCornerPosition_LR + r_SlideCornerPosition_RR)) / (2.0 * 2.400);
r_EstimatedSlideTiltDeviation_X := r_SlideTiltAngle_Roll_X;
r_EstimatedSlideTiltDeviation_Y := r_SlideTiltAngle_Pitch_Y;
r_SlideTiltAngle_Magnitude := SQRT((r_SlideTiltAngle_Roll_X * r_SlideTiltAngle_Roll_X) + (r_SlideTiltAngle_Pitch_Y * r_SlideTiltAngle_Pitch_Y));
r_EstimatedSlideParallelismAngle := r_SlideTiltAngle_Magnitude * 206.265; (* Convert [mm/m] to arcseconds *)

(* Differentiated tilt rates for PD damping *)
r_SlideTilt_Derivative_Roll := (r_SlideTiltAngle_Roll_X - r_SlideTilt_Prev_Roll) / r_TaskScanTime_DeltaT;
r_SlideTilt_Derivative_Pitch := (r_SlideTiltAngle_Pitch_Y - r_SlideTilt_Prev_Pitch) / r_TaskScanTime_DeltaT;
r_SlideTilt_Prev_Roll := r_SlideTiltAngle_Roll_X;
r_SlideTilt_Prev_Pitch := r_SlideTiltAngle_Pitch_Y;

(* 4-Corner Active Differential Hydraulic Leveling Trims [%] *)
r_TiltComp_Trim_LF := (-r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) + (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) -
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) + (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);
r_TiltComp_Trim_RF := (+r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) + (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) +
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) + (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);
r_TiltComp_Trim_LR := (-r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) - (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) -
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) - (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);
r_TiltComp_Trim_RR := (+r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) - (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) +
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) - (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);

IF r_TiltComp_Trim_LF > 18.0 THEN r_TiltComp_Trim_LF := 18.0; END_IF;
IF r_TiltComp_Trim_LF < -18.0 THEN r_TiltComp_Trim_LF := -18.0; END_IF;
IF r_TiltComp_Trim_RF > 18.0 THEN r_TiltComp_Trim_RF := 18.0; END_IF;
IF r_TiltComp_Trim_RF < -18.0 THEN r_TiltComp_Trim_RF := -18.0; END_IF;
IF r_TiltComp_Trim_LR > 18.0 THEN r_TiltComp_Trim_LR := 18.0; END_IF;
IF r_TiltComp_Trim_LR < -18.0 THEN r_TiltComp_Trim_LR := -18.0; END_IF;
IF r_TiltComp_Trim_RR > 18.0 THEN r_TiltComp_Trim_RR := 18.0; END_IF;
IF r_TiltComp_Trim_RR < -18.0 THEN r_TiltComp_Trim_RR := -18.0; END_IF;

(* --- 3.4 Multi-Axis Electronic Transfer Feeder E-CAM Interpolation & Interference Envelope --- *)
(* Map master crank angle (0..360 deg) into 16 cam table segments *)
di_InterpolationIndex := 1;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[1]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[2]) THEN
    di_InterpolationIndex := 1;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[2]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[3]) THEN
    di_InterpolationIndex := 2;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[3]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[4]) THEN
    di_InterpolationIndex := 3;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[4]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[5]) THEN
    di_InterpolationIndex := 4;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[5]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[6]) THEN
    di_InterpolationIndex := 5;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[6]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[7]) THEN
    di_InterpolationIndex := 6;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[7]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[8]) THEN
    di_InterpolationIndex := 7;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[8]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[9]) THEN
    di_InterpolationIndex := 8;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[9]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[10]) THEN
    di_InterpolationIndex := 9;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[10]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[11]) THEN
    di_InterpolationIndex := 10;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[11]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[12]) THEN
    di_InterpolationIndex := 11;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[12]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[13]) THEN
    di_InterpolationIndex := 12;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[13]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[14]) THEN
    di_InterpolationIndex := 13;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[14]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[15]) THEN
    di_InterpolationIndex := 14;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[15]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[16]) THEN
    di_InterpolationIndex := 15;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[16]) THEN di_InterpolationIndex := 16; END_IF;

(* Cam Spline Interpolation Weight *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 15) THEN
    r_TempScalar_C := r_ECAM_MasterAngleNodes[di_InterpolationIndex + 1] - r_ECAM_MasterAngleNodes[di_InterpolationIndex];
    IF ABS(r_TempScalar_C) > 0.01 THEN
        r_InterpolationFraction := (r_TMR_Triad4_VotedValue - r_ECAM_MasterAngleNodes[di_InterpolationIndex]) / r_TempScalar_C;
    ELSE
        r_InterpolationFraction := 0.0;
    END_IF;
    r_TransferTargetPosition_X := r_ECAM_Profile_X_Pitch[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_X_Pitch[di_InterpolationIndex + 1] - r_ECAM_Profile_X_Pitch[di_InterpolationIndex]));
    r_TransferTargetPosition_Y := r_ECAM_Profile_Y_Clamp[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_Y_Clamp[di_InterpolationIndex + 1] - r_ECAM_Profile_Y_Clamp[di_InterpolationIndex]));
    r_TransferTargetPosition_Z := r_ECAM_Profile_Z_Lift[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_Z_Lift[di_InterpolationIndex + 1] - r_ECAM_Profile_Z_Lift[di_InterpolationIndex]));
ELSE
    r_TransferTargetPosition_X := r_ECAM_Profile_X_Pitch[16];
    r_TransferTargetPosition_Y := r_ECAM_Profile_Y_Clamp[16];
    r_TransferTargetPosition_Z := r_ECAM_Profile_Z_Lift[16];
END_IF;

(* Following error evaluation *)
r_TransferTrackingError_X := r_TransferTargetPosition_X - r_TransferFeederActual_X_Pitch;
r_TransferTrackingError_Y := r_TransferTargetPosition_Y - r_TransferFeederActual_Y_Clamp;
r_TransferTrackingError_Z := r_TransferTargetPosition_Z - r_TransferFeederActual_Z_Lift;
IF (ABS(r_TransferTrackingError_X) < 4.0) AND (ABS(r_TransferTrackingError_Y) < 3.0) AND (ABS(r_TransferTrackingError_Z) < 3.0) THEN
    b_TransferFeederInSynchrony := TRUE;
ELSE
    b_TransferFeederInSynchrony := FALSE;
END_IF;

(* Dynamic Interference Curve & Physical Clearance Envelope Supervision *)
r_EstimatedTransferClearanceMargin := r_SlideLinearEncoderPos_TMR_ChA - r_TransferInterferenceSlideHeightMin;
IF (r_TMR_Triad4_VotedValue >= r_TransferInterferenceAngle_Entry) AND (r_TMR_Triad4_VotedValue <= r_TransferInterferenceAngle_Exit) THEN
    (* Transfer tooling is physically traversing inside die daylight aperture *)
    IF (r_EstimatedTransferClearanceMargin < 20.0) THEN
        b_TransferInterferenceViolationRisk := TRUE; (* Imminent crunch risk! *)
        b_TransferEmergencyAbortLatched := TRUE;
        b_EmergencyAbortActive := TRUE;
    ELSE
        b_TransferInterferenceViolationRisk := FALSE;
    END_IF;
ELSE
    b_TransferInterferenceViolationRisk := FALSE;
END_IF;

(* --- 3.5 Dynamic Tonnage Envelope & Ultra-Fast Hydraulic Relief (<15 ms) --- *)
IF (r_EstimatedPressTotalTonnage > r_DynamicTonnageEnvelopeLimit) OR
   (r_SlideCornerTonnage_LF > r_CornerTonnageLimit_Individual) OR
   (r_SlideCornerTonnage_RF > r_CornerTonnageLimit_Individual) OR
   (r_SlideCornerTonnage_LR > r_CornerTonnageLimit_Individual) OR
   (r_SlideCornerTonnage_RR > r_CornerTonnageLimit_Individual) THEN
    b_TonnageEnvelopeExceeded := TRUE;
    b_FastDecompressionReliefOpen := TRUE; (* Trigger fast proportional cartridge pilot dump valve *)
    b_FastReliefLatched := TRUE;
    b_EmergencyAbortActive := TRUE;
END_IF;

(* Reverse Stripping Shock Tonnage Protection *)
r_ReverseTonnageMeasured := -r_SlideVelocityMeasured * 4.50; (* Kinetic rebound force approximation *)
IF (r_ReverseTonnageMeasured > r_ReverseTonnageMaxAllowed) THEN
    b_FastDecompressionReliefOpen := TRUE;
    b_EmergencyAbortActive := TRUE;
END_IF;

(* Fast Relief Cartridge Monitored Pulse Duration *)
IF b_FastDecompressionReliefOpen THEN
    r_FastReliefTriggerDurationTimer := r_FastReliefTriggerDurationTimer + r_TaskScanTime_DeltaT;
    IF (r_FastReliefTriggerDurationTimer > r_FastReliefMaxDurationSetpoint) THEN
        b_FastDecompressionReliefOpen := FALSE; (* Close relief cartridge to prevent complete manifold drain *)
    END_IF;
ELSE
    r_FastReliefTriggerDurationTimer := 0.0;
END_IF;

(* ============================================================================================== *)
(* PHASE 4: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE OBSERVER & ESTIMATOR       *)
(* Explicit Discrete State Propagation:                                                          *)
(*   y[k]   = C * x[k] + D * u[k]                                                                *)
(*   e[k]   = z[k] - y[k]                                                                        *)
(*   x[k+1] = A * x[k] + B * u[k] + K * e[k]                                                     *)
(* ============================================================================================== *)

(* --- 4.1 Assemble Active Input Control Vector U (8x1) --- *)
r_InputVector_U[1] := r_SlideServoValveCommand_LF + r_TiltComp_Trim_LF + r_ControlVector_U_Opt[1];
r_InputVector_U[2] := r_SlideServoValveCommand_RF + r_TiltComp_Trim_RF + r_ControlVector_U_Opt[2];
r_InputVector_U[3] := r_SlideServoValveCommand_LR + r_TiltComp_Trim_LR + r_ControlVector_U_Opt[3];
r_InputVector_U[4] := r_SlideServoValveCommand_RR + r_TiltComp_Trim_RR + r_ControlVector_U_Opt[4];
r_InputVector_U[5] := ((r_CushionServoValveCommand_P1 + r_CushionServoValveCommand_P2 + r_CushionServoValveCommand_P3 + r_CushionServoValveCommand_P4 +
                       r_CushionServoValveCommand_P5 + r_CushionServoValveCommand_P6 + r_CushionServoValveCommand_P7 + r_CushionServoValveCommand_P8) * 0.125) + r_ControlVector_U_Opt[5];
r_InputVector_U[6] := ((r_SlideTiltAngle_Roll_X + r_SlideTiltAngle_Pitch_Y) * 2.50) + r_ControlVector_U_Opt[6];
r_InputVector_U[7] := (r_TransferTrackingError_X * 0.45) + r_ControlVector_U_Opt[7];
r_InputVector_U[8] := ((r_HydraulicOilTemperature - 45.0) * 2.20) + r_ControlVector_U_Opt[8];

IF r_InputVector_U[1] < r_ActuatorLowerSaturation_UMin[1] THEN
    r_InputVector_U[1] := r_ActuatorLowerSaturation_UMin[1];
ELSIF r_InputVector_U[1] > r_ActuatorUpperSaturation_UMax[1] THEN
    r_InputVector_U[1] := r_ActuatorUpperSaturation_UMax[1];
END_IF;
IF r_InputVector_U[2] < r_ActuatorLowerSaturation_UMin[2] THEN
    r_InputVector_U[2] := r_ActuatorLowerSaturation_UMin[2];
ELSIF r_InputVector_U[2] > r_ActuatorUpperSaturation_UMax[2] THEN
    r_InputVector_U[2] := r_ActuatorUpperSaturation_UMax[2];
END_IF;
IF r_InputVector_U[3] < r_ActuatorLowerSaturation_UMin[3] THEN
    r_InputVector_U[3] := r_ActuatorLowerSaturation_UMin[3];
ELSIF r_InputVector_U[3] > r_ActuatorUpperSaturation_UMax[3] THEN
    r_InputVector_U[3] := r_ActuatorUpperSaturation_UMax[3];
END_IF;
IF r_InputVector_U[4] < r_ActuatorLowerSaturation_UMin[4] THEN
    r_InputVector_U[4] := r_ActuatorLowerSaturation_UMin[4];
ELSIF r_InputVector_U[4] > r_ActuatorUpperSaturation_UMax[4] THEN
    r_InputVector_U[4] := r_ActuatorUpperSaturation_UMax[4];
END_IF;
IF r_InputVector_U[5] < r_ActuatorLowerSaturation_UMin[5] THEN
    r_InputVector_U[5] := r_ActuatorLowerSaturation_UMin[5];
ELSIF r_InputVector_U[5] > r_ActuatorUpperSaturation_UMax[5] THEN
    r_InputVector_U[5] := r_ActuatorUpperSaturation_UMax[5];
END_IF;
IF r_InputVector_U[6] < r_ActuatorLowerSaturation_UMin[6] THEN
    r_InputVector_U[6] := r_ActuatorLowerSaturation_UMin[6];
ELSIF r_InputVector_U[6] > r_ActuatorUpperSaturation_UMax[6] THEN
    r_InputVector_U[6] := r_ActuatorUpperSaturation_UMax[6];
END_IF;
IF r_InputVector_U[7] < r_ActuatorLowerSaturation_UMin[7] THEN
    r_InputVector_U[7] := r_ActuatorLowerSaturation_UMin[7];
ELSIF r_InputVector_U[7] > r_ActuatorUpperSaturation_UMax[7] THEN
    r_InputVector_U[7] := r_ActuatorUpperSaturation_UMax[7];
END_IF;
IF r_InputVector_U[8] < r_ActuatorLowerSaturation_UMin[8] THEN
    r_InputVector_U[8] := r_ActuatorLowerSaturation_UMin[8];
ELSIF r_InputVector_U[8] > r_ActuatorUpperSaturation_UMax[8] THEN
    r_InputVector_U[8] := r_ActuatorUpperSaturation_UMax[8];
END_IF;

(* --- 4.2 Assemble Filtered Plant Measurement Vector Z (8x1) --- *)
r_PlantMeasurement_Z[1] := r_SlideLinearEncoderPos_TMR_ChA - r_RecipeBottomDeadCenter_BDC; (* Position error relative to BDC [mm] *)
r_PlantMeasurement_Z[2] := r_SlideVelocityMeasured; (* Slide velocity [mm/s] *)
r_PlantMeasurement_Z[3] := (r_SlideCylinderPressure_LF + r_SlideCylinderPressure_RF + r_SlideCylinderPressure_LR + r_SlideCylinderPressure_RR) * 0.25; (* Cap pressure [bar] *)
r_PlantMeasurement_Z[4] := r_SlideTiltAngle_Roll_X; (* Roll tilt [mm/m] *)
r_PlantMeasurement_Z[5] := r_SlideTiltAngle_Pitch_Y; (* Pitch tilt [mm/m] *)
r_PlantMeasurement_Z[6] := r_EstimatedCushionTotalForce - r_RecipeCushionHoldForceBase; (* Cushion net force deviation [kN] *)
r_PlantMeasurement_Z[7] := r_TransferTrackingError_X * 0.15; (* Transfer sync error mapped to angle [deg] *)
r_PlantMeasurement_Z[8] := r_HydraulicOilTemperature - 45.0; (* Thermal state deviation [deg C] *)

(* --- 4.3 Compute Estimated Measurement Output Vector Y = C * X + D * U --- *)
r_OutputVector_Y[1] := ((c_OutputMatrix_C[1, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[1, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[1, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[1, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[1, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[1, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[1, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[1, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[1, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[1, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[1, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[1, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[1, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[1, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[1, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[1, 8] * r_InputVector_U[8]));
r_OutputVector_Y[2] := ((c_OutputMatrix_C[2, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[2, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[2, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[2, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[2, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[2, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[2, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[2, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[2, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[2, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[2, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[2, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[2, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[2, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[2, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[2, 8] * r_InputVector_U[8]));
r_OutputVector_Y[3] := ((c_OutputMatrix_C[3, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[3, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[3, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[3, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[3, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[3, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[3, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[3, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[3, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[3, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[3, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[3, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[3, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[3, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[3, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[3, 8] * r_InputVector_U[8]));
r_OutputVector_Y[4] := ((c_OutputMatrix_C[4, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[4, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[4, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[4, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[4, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[4, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[4, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[4, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[4, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[4, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[4, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[4, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[4, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[4, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[4, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[4, 8] * r_InputVector_U[8]));
r_OutputVector_Y[5] := ((c_OutputMatrix_C[5, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[5, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[5, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[5, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[5, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[5, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[5, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[5, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[5, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[5, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[5, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[5, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[5, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[5, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[5, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[5, 8] * r_InputVector_U[8]));
r_OutputVector_Y[6] := ((c_OutputMatrix_C[6, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[6, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[6, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[6, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[6, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[6, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[6, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[6, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[6, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[6, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[6, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[6, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[6, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[6, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[6, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[6, 8] * r_InputVector_U[8]));
r_OutputVector_Y[7] := ((c_OutputMatrix_C[7, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[7, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[7, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[7, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[7, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[7, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[7, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[7, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[7, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[7, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[7, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[7, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[7, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[7, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[7, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[7, 8] * r_InputVector_U[8]));
r_OutputVector_Y[8] := ((c_OutputMatrix_C[8, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[8, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[8, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[8, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[8, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[8, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[8, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[8, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[8, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[8, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[8, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[8, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[8, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[8, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[8, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[8, 8] * r_InputVector_U[8]));

(* --- 4.4 Compute Kalman Innovation Residual Vector E = Z - Y --- *)
r_InnovationVector_E[1] := r_PlantMeasurement_Z[1] - r_OutputVector_Y[1];
r_InnovationVector_E[2] := r_PlantMeasurement_Z[2] - r_OutputVector_Y[2];
r_InnovationVector_E[3] := r_PlantMeasurement_Z[3] - r_OutputVector_Y[3];
r_InnovationVector_E[4] := r_PlantMeasurement_Z[4] - r_OutputVector_Y[4];
r_InnovationVector_E[5] := r_PlantMeasurement_Z[5] - r_OutputVector_Y[5];
r_InnovationVector_E[6] := r_PlantMeasurement_Z[6] - r_OutputVector_Y[6];
r_InnovationVector_E[7] := r_PlantMeasurement_Z[7] - r_OutputVector_Y[7];
r_InnovationVector_E[8] := r_PlantMeasurement_Z[8] - r_OutputVector_Y[8];

(* --- 4.5 State Propagation: X_Next = A * X + B * U + K * E --- *)
r_StateVector_X_Next[1] := ((a_StateMatrix_A[1, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[1, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[1, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[1, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[1, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[1, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[1, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[1, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[1, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[1, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[1, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[1, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[1, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[1, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[1, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[1, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[1, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[1, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[1, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[1, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[1, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[1, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[1, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[1, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[2] := ((a_StateMatrix_A[2, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[2, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[2, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[2, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[2, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[2, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[2, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[2, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[2, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[2, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[2, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[2, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[2, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[2, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[2, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[2, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[2, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[2, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[2, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[2, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[2, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[2, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[2, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[2, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[3] := ((a_StateMatrix_A[3, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[3, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[3, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[3, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[3, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[3, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[3, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[3, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[3, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[3, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[3, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[3, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[3, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[3, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[3, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[3, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[3, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[3, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[3, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[3, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[3, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[3, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[3, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[3, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[4] := ((a_StateMatrix_A[4, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[4, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[4, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[4, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[4, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[4, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[4, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[4, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[4, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[4, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[4, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[4, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[4, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[4, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[4, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[4, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[4, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[4, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[4, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[4, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[4, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[4, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[4, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[4, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[5] := ((a_StateMatrix_A[5, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[5, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[5, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[5, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[5, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[5, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[5, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[5, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[5, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[5, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[5, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[5, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[5, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[5, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[5, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[5, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[5, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[5, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[5, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[5, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[5, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[5, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[5, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[5, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[6] := ((a_StateMatrix_A[6, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[6, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[6, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[6, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[6, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[6, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[6, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[6, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[6, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[6, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[6, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[6, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[6, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[6, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[6, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[6, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[6, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[6, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[6, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[6, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[6, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[6, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[6, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[6, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[7] := ((a_StateMatrix_A[7, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[7, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[7, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[7, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[7, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[7, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[7, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[7, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[7, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[7, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[7, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[7, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[7, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[7, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[7, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[7, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[7, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[7, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[7, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[7, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[7, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[7, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[7, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[7, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[8] := ((a_StateMatrix_A[8, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[8, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[8, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[8, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[8, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[8, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[8, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[8, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[8, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[8, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[8, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[8, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[8, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[8, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[8, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[8, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[8, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[8, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[8, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[8, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[8, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[8, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[8, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[8, 8] * r_InnovationVector_E[8]));

(* --- 4.6 State Vector Update & Numerical Anti-Divergence Bound Protection --- *)
IF ABS(r_StateVector_X_Next[1]) > 100000.0 THEN
    r_StateVector_X[1] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[1] := r_StateVector_X_Next[1];
END_IF;
IF ABS(r_StateVector_X_Next[2]) > 100000.0 THEN
    r_StateVector_X[2] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[2] := r_StateVector_X_Next[2];
END_IF;
IF ABS(r_StateVector_X_Next[3]) > 100000.0 THEN
    r_StateVector_X[3] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[3] := r_StateVector_X_Next[3];
END_IF;
IF ABS(r_StateVector_X_Next[4]) > 100000.0 THEN
    r_StateVector_X[4] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[4] := r_StateVector_X_Next[4];
END_IF;
IF ABS(r_StateVector_X_Next[5]) > 100000.0 THEN
    r_StateVector_X[5] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[5] := r_StateVector_X_Next[5];
END_IF;
IF ABS(r_StateVector_X_Next[6]) > 100000.0 THEN
    r_StateVector_X[6] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[6] := r_StateVector_X_Next[6];
END_IF;
IF ABS(r_StateVector_X_Next[7]) > 100000.0 THEN
    r_StateVector_X[7] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[7] := r_StateVector_X_Next[7];
END_IF;
IF ABS(r_StateVector_X_Next[8]) > 100000.0 THEN
    r_StateVector_X[8] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[8] := r_StateVector_X_Next[8];
END_IF;

(* --- 4.7 Cyber-Physical Derived Kinetic & Stamping Energy --- *)
(* Ram mass M = 120,000 kg (120 metric tons). Kinetic Energy: Ek = 0.5 * M * v^2 [kJ] *)
r_TempScalar_D := r_SlideVelocityMeasured * 0.001; (* Convert [mm/s] to [m/s] *)
r_EstimatedRamKineticEnergy := 0.50 * 120000.0 * (r_TempScalar_D * r_TempScalar_D) * 0.001; (* [kJ] *)

(* Forming work per stroke integration [kJ] *)
IF (r_EstimatedPressTotalTonnage > 500.0) AND (r_SlideVelocityMeasured < 0.0) THEN
    r_EstimatedFormingWorkPerStroke := r_EstimatedFormingWorkPerStroke + (r_EstimatedPressTotalTonnage * ABS(r_SlideVelocityMeasured) * 0.001 * r_TaskScanTime_DeltaT);
END_IF;
IF (r_PressCrankVirtualAngle < 15.0) THEN
    r_EstimatedFormingWorkPerStroke := 0.0; (* Reset at TDC *)
END_IF;

(* ============================================================================================== *)
(* PHASE 5: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) OPTIMIZATION                    *)
(* Explicit Pontryagin Adjoint Propagation, Unrolled Analytical Cost Gradients, and PGD.         *)
(* Prediction Horizon N=8, State Dimension n=8, Control Dimension m=8.                           *)
(* ============================================================================================== *)

(* --- 5.1 Initialize Prediction Step 0 Base State --- *)
r_PredictedStateTrajectory_X[0, 1] := r_StateVector_X_Next[1];
r_PredictedStateTrajectory_X[0, 2] := r_StateVector_X_Next[2];
r_PredictedStateTrajectory_X[0, 3] := r_StateVector_X_Next[3];
r_PredictedStateTrajectory_X[0, 4] := r_StateVector_X_Next[4];
r_PredictedStateTrajectory_X[0, 5] := r_StateVector_X_Next[5];
r_PredictedStateTrajectory_X[0, 6] := r_StateVector_X_Next[6];
r_PredictedStateTrajectory_X[0, 7] := r_StateVector_X_Next[7];
r_PredictedStateTrajectory_X[0, 8] := r_StateVector_X_Next[8];

(* --- Warm-Start Shifted Control Trajectory --- *)
r_PredictedControlTrajectory_U[0, 1] := r_PredictedControlTrajectory_U[1, 1];
r_PredictedControlTrajectory_U[0, 2] := r_PredictedControlTrajectory_U[1, 2];
r_PredictedControlTrajectory_U[0, 3] := r_PredictedControlTrajectory_U[1, 3];
r_PredictedControlTrajectory_U[0, 4] := r_PredictedControlTrajectory_U[1, 4];
r_PredictedControlTrajectory_U[0, 5] := r_PredictedControlTrajectory_U[1, 5];
r_PredictedControlTrajectory_U[0, 6] := r_PredictedControlTrajectory_U[1, 6];
r_PredictedControlTrajectory_U[0, 7] := r_PredictedControlTrajectory_U[1, 7];
r_PredictedControlTrajectory_U[0, 8] := r_PredictedControlTrajectory_U[1, 8];
r_PredictedControlTrajectory_U[1, 1] := r_PredictedControlTrajectory_U[2, 1];
r_PredictedControlTrajectory_U[1, 2] := r_PredictedControlTrajectory_U[2, 2];
r_PredictedControlTrajectory_U[1, 3] := r_PredictedControlTrajectory_U[2, 3];
r_PredictedControlTrajectory_U[1, 4] := r_PredictedControlTrajectory_U[2, 4];
r_PredictedControlTrajectory_U[1, 5] := r_PredictedControlTrajectory_U[2, 5];
r_PredictedControlTrajectory_U[1, 6] := r_PredictedControlTrajectory_U[2, 6];
r_PredictedControlTrajectory_U[1, 7] := r_PredictedControlTrajectory_U[2, 7];
r_PredictedControlTrajectory_U[1, 8] := r_PredictedControlTrajectory_U[2, 8];
r_PredictedControlTrajectory_U[2, 1] := r_PredictedControlTrajectory_U[3, 1];
r_PredictedControlTrajectory_U[2, 2] := r_PredictedControlTrajectory_U[3, 2];
r_PredictedControlTrajectory_U[2, 3] := r_PredictedControlTrajectory_U[3, 3];
r_PredictedControlTrajectory_U[2, 4] := r_PredictedControlTrajectory_U[3, 4];
r_PredictedControlTrajectory_U[2, 5] := r_PredictedControlTrajectory_U[3, 5];
r_PredictedControlTrajectory_U[2, 6] := r_PredictedControlTrajectory_U[3, 6];
r_PredictedControlTrajectory_U[2, 7] := r_PredictedControlTrajectory_U[3, 7];
r_PredictedControlTrajectory_U[2, 8] := r_PredictedControlTrajectory_U[3, 8];
r_PredictedControlTrajectory_U[3, 1] := r_PredictedControlTrajectory_U[4, 1];
r_PredictedControlTrajectory_U[3, 2] := r_PredictedControlTrajectory_U[4, 2];
r_PredictedControlTrajectory_U[3, 3] := r_PredictedControlTrajectory_U[4, 3];
r_PredictedControlTrajectory_U[3, 4] := r_PredictedControlTrajectory_U[4, 4];
r_PredictedControlTrajectory_U[3, 5] := r_PredictedControlTrajectory_U[4, 5];
r_PredictedControlTrajectory_U[3, 6] := r_PredictedControlTrajectory_U[4, 6];
r_PredictedControlTrajectory_U[3, 7] := r_PredictedControlTrajectory_U[4, 7];
r_PredictedControlTrajectory_U[3, 8] := r_PredictedControlTrajectory_U[4, 8];
r_PredictedControlTrajectory_U[4, 1] := r_PredictedControlTrajectory_U[5, 1];
r_PredictedControlTrajectory_U[4, 2] := r_PredictedControlTrajectory_U[5, 2];
r_PredictedControlTrajectory_U[4, 3] := r_PredictedControlTrajectory_U[5, 3];
r_PredictedControlTrajectory_U[4, 4] := r_PredictedControlTrajectory_U[5, 4];
r_PredictedControlTrajectory_U[4, 5] := r_PredictedControlTrajectory_U[5, 5];
r_PredictedControlTrajectory_U[4, 6] := r_PredictedControlTrajectory_U[5, 6];
r_PredictedControlTrajectory_U[4, 7] := r_PredictedControlTrajectory_U[5, 7];
r_PredictedControlTrajectory_U[4, 8] := r_PredictedControlTrajectory_U[5, 8];
r_PredictedControlTrajectory_U[5, 1] := r_PredictedControlTrajectory_U[6, 1];
r_PredictedControlTrajectory_U[5, 2] := r_PredictedControlTrajectory_U[6, 2];
r_PredictedControlTrajectory_U[5, 3] := r_PredictedControlTrajectory_U[6, 3];
r_PredictedControlTrajectory_U[5, 4] := r_PredictedControlTrajectory_U[6, 4];
r_PredictedControlTrajectory_U[5, 5] := r_PredictedControlTrajectory_U[6, 5];
r_PredictedControlTrajectory_U[5, 6] := r_PredictedControlTrajectory_U[6, 6];
r_PredictedControlTrajectory_U[5, 7] := r_PredictedControlTrajectory_U[6, 7];
r_PredictedControlTrajectory_U[5, 8] := r_PredictedControlTrajectory_U[6, 8];
r_PredictedControlTrajectory_U[6, 1] := r_PredictedControlTrajectory_U[7, 1];
r_PredictedControlTrajectory_U[6, 2] := r_PredictedControlTrajectory_U[7, 2];
r_PredictedControlTrajectory_U[6, 3] := r_PredictedControlTrajectory_U[7, 3];
r_PredictedControlTrajectory_U[6, 4] := r_PredictedControlTrajectory_U[7, 4];
r_PredictedControlTrajectory_U[6, 5] := r_PredictedControlTrajectory_U[7, 5];
r_PredictedControlTrajectory_U[6, 6] := r_PredictedControlTrajectory_U[7, 6];
r_PredictedControlTrajectory_U[6, 7] := r_PredictedControlTrajectory_U[7, 7];
r_PredictedControlTrajectory_U[6, 8] := r_PredictedControlTrajectory_U[7, 8];
r_PredictedControlTrajectory_U[7, 1] := 0.0;
r_PredictedControlTrajectory_U[7, 2] := 0.0;
r_PredictedControlTrajectory_U[7, 3] := 0.0;
r_PredictedControlTrajectory_U[7, 4] := 0.0;
r_PredictedControlTrajectory_U[7, 5] := 0.0;
r_PredictedControlTrajectory_U[7, 6] := 0.0;
r_PredictedControlTrajectory_U[7, 7] := 0.0;
r_PredictedControlTrajectory_U[7, 8] := 0.0;

(* --- 5.2 Projected Gradient Descent (PGD) Iteration Loop --- *)
FOR di_PGD_IterationCounter := 1 TO di_PGD_MaxIterations DO

    (* --- 5.2.1 Unrolled Forward State Prediction: X[k+1] = A*X[k] + B*U[k] --- *)
    (* Step 0 -> 1 *)
    r_PredictedStateTrajectory_X[1, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[0, 8]));
    r_PredictedStateTrajectory_X[1, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[0, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[0, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[0, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[0, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[0, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[0, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[0, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[0, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[0, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[0, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[0, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[0, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[0, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[0, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[0, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[0, 8]));

    (* Step 1 -> 2 *)
    r_PredictedStateTrajectory_X[2, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[1, 8]));
    r_PredictedStateTrajectory_X[2, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[1, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[1, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[1, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[1, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[1, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[1, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[1, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[1, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[1, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[1, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[1, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[1, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[1, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[1, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[1, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[1, 8]));

    (* Step 2 -> 3 *)
    r_PredictedStateTrajectory_X[3, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[2, 8]));
    r_PredictedStateTrajectory_X[3, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[2, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[2, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[2, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[2, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[2, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[2, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[2, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[2, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[2, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[2, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[2, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[2, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[2, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[2, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[2, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[2, 8]));

    (* Step 3 -> 4 *)
    r_PredictedStateTrajectory_X[4, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[3, 8]));
    r_PredictedStateTrajectory_X[4, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[3, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[3, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[3, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[3, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[3, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[3, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[3, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[3, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[3, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[3, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[3, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[3, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[3, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[3, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[3, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[3, 8]));

    (* Step 4 -> 5 *)
    r_PredictedStateTrajectory_X[5, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[4, 8]));
    r_PredictedStateTrajectory_X[5, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[4, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[4, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[4, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[4, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[4, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[4, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[4, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[4, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[4, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[4, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[4, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[4, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[4, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[4, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[4, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[4, 8]));

    (* Step 5 -> 6 *)
    r_PredictedStateTrajectory_X[6, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[5, 8]));
    r_PredictedStateTrajectory_X[6, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[5, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[5, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[5, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[5, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[5, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[5, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[5, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[5, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[5, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[5, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[5, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[5, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[5, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[5, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[5, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[5, 8]));

    (* Step 6 -> 7 *)
    r_PredictedStateTrajectory_X[7, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[6, 8]));
    r_PredictedStateTrajectory_X[7, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[6, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[6, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[6, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[6, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[6, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[6, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[6, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[6, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[6, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[6, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[6, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[6, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[6, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[6, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[6, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[6, 8]));

    (* Step 7 -> 8 *)
    r_PredictedStateTrajectory_X[8, 1] := ((a_StateMatrix_A[1, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[1, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[1, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[1, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[1, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[1, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[1, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[1, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[1, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[1, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[1, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[1, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[1, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[1, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[1, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[1, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 2] := ((a_StateMatrix_A[2, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[2, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[2, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[2, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[2, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[2, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[2, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[2, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[2, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[2, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[2, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[2, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[2, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[2, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[2, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[2, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 3] := ((a_StateMatrix_A[3, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[3, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[3, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[3, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[3, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[3, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[3, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[3, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[3, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[3, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[3, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[3, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[3, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[3, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[3, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[3, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 4] := ((a_StateMatrix_A[4, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[4, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[4, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[4, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[4, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[4, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[4, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[4, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[4, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[4, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[4, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[4, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[4, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[4, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[4, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[4, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 5] := ((a_StateMatrix_A[5, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[5, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[5, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[5, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[5, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[5, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[5, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[5, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[5, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[5, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[5, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[5, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[5, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[5, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[5, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[5, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 6] := ((a_StateMatrix_A[6, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[6, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[6, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[6, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[6, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[6, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[6, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[6, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[6, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[6, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[6, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[6, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[6, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[6, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[6, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[6, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 7] := ((a_StateMatrix_A[7, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[7, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[7, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[7, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[7, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[7, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[7, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[7, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[7, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[7, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[7, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[7, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[7, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[7, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[7, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[7, 8] * r_PredictedControlTrajectory_U[7, 8]));
    r_PredictedStateTrajectory_X[8, 8] := ((a_StateMatrix_A[8, 1] * r_PredictedStateTrajectory_X[7, 1]) + (a_StateMatrix_A[8, 2] * r_PredictedStateTrajectory_X[7, 2]) + (a_StateMatrix_A[8, 3] * r_PredictedStateTrajectory_X[7, 3]) + (a_StateMatrix_A[8, 4] * r_PredictedStateTrajectory_X[7, 4]) + (a_StateMatrix_A[8, 5] * r_PredictedStateTrajectory_X[7, 5]) + (a_StateMatrix_A[8, 6] * r_PredictedStateTrajectory_X[7, 6]) + (a_StateMatrix_A[8, 7] * r_PredictedStateTrajectory_X[7, 7]) + (a_StateMatrix_A[8, 8] * r_PredictedStateTrajectory_X[7, 8])) + ((b_InputMatrix_B[8, 1] * r_PredictedControlTrajectory_U[7, 1]) + (b_InputMatrix_B[8, 2] * r_PredictedControlTrajectory_U[7, 2]) + (b_InputMatrix_B[8, 3] * r_PredictedControlTrajectory_U[7, 3]) + (b_InputMatrix_B[8, 4] * r_PredictedControlTrajectory_U[7, 4]) + (b_InputMatrix_B[8, 5] * r_PredictedControlTrajectory_U[7, 5]) + (b_InputMatrix_B[8, 6] * r_PredictedControlTrajectory_U[7, 6]) + (b_InputMatrix_B[8, 7] * r_PredictedControlTrajectory_U[7, 7]) + (b_InputMatrix_B[8, 8] * r_PredictedControlTrajectory_U[7, 8]));

    (* --- 5.2.2 Total Quadratic Cost J Evaluation --- *)
    r_MPC_ObjectiveCost_Current := 0.0;
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[0, 1] * r_PredictedStateTrajectory_X[0, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[0, 2] * r_PredictedStateTrajectory_X[0, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[0, 3] * r_PredictedStateTrajectory_X[0, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[0, 4] * r_PredictedStateTrajectory_X[0, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[0, 5] * r_PredictedStateTrajectory_X[0, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[0, 6] * r_PredictedStateTrajectory_X[0, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[0, 7] * r_PredictedStateTrajectory_X[0, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[0, 8] * r_PredictedStateTrajectory_X[0, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[0, 1] * r_PredictedControlTrajectory_U[0, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[0, 2] * r_PredictedControlTrajectory_U[0, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[0, 3] * r_PredictedControlTrajectory_U[0, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[0, 4] * r_PredictedControlTrajectory_U[0, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[0, 5] * r_PredictedControlTrajectory_U[0, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[0, 6] * r_PredictedControlTrajectory_U[0, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[0, 7] * r_PredictedControlTrajectory_U[0, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[0, 8] * r_PredictedControlTrajectory_U[0, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[1, 1] * r_PredictedStateTrajectory_X[1, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[1, 2] * r_PredictedStateTrajectory_X[1, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[1, 3] * r_PredictedStateTrajectory_X[1, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[1, 4] * r_PredictedStateTrajectory_X[1, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[1, 5] * r_PredictedStateTrajectory_X[1, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[1, 6] * r_PredictedStateTrajectory_X[1, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[1, 7] * r_PredictedStateTrajectory_X[1, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[1, 8] * r_PredictedStateTrajectory_X[1, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[1, 1] * r_PredictedControlTrajectory_U[1, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[1, 2] * r_PredictedControlTrajectory_U[1, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[1, 3] * r_PredictedControlTrajectory_U[1, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[1, 4] * r_PredictedControlTrajectory_U[1, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[1, 5] * r_PredictedControlTrajectory_U[1, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[1, 6] * r_PredictedControlTrajectory_U[1, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[1, 7] * r_PredictedControlTrajectory_U[1, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[1, 8] * r_PredictedControlTrajectory_U[1, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[2, 1] * r_PredictedStateTrajectory_X[2, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[2, 2] * r_PredictedStateTrajectory_X[2, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[2, 3] * r_PredictedStateTrajectory_X[2, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[2, 4] * r_PredictedStateTrajectory_X[2, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[2, 5] * r_PredictedStateTrajectory_X[2, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[2, 6] * r_PredictedStateTrajectory_X[2, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[2, 7] * r_PredictedStateTrajectory_X[2, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[2, 8] * r_PredictedStateTrajectory_X[2, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[2, 1] * r_PredictedControlTrajectory_U[2, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[2, 2] * r_PredictedControlTrajectory_U[2, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[2, 3] * r_PredictedControlTrajectory_U[2, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[2, 4] * r_PredictedControlTrajectory_U[2, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[2, 5] * r_PredictedControlTrajectory_U[2, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[2, 6] * r_PredictedControlTrajectory_U[2, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[2, 7] * r_PredictedControlTrajectory_U[2, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[2, 8] * r_PredictedControlTrajectory_U[2, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[3, 1] * r_PredictedStateTrajectory_X[3, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[3, 2] * r_PredictedStateTrajectory_X[3, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[3, 3] * r_PredictedStateTrajectory_X[3, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[3, 4] * r_PredictedStateTrajectory_X[3, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[3, 5] * r_PredictedStateTrajectory_X[3, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[3, 6] * r_PredictedStateTrajectory_X[3, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[3, 7] * r_PredictedStateTrajectory_X[3, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[3, 8] * r_PredictedStateTrajectory_X[3, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[3, 1] * r_PredictedControlTrajectory_U[3, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[3, 2] * r_PredictedControlTrajectory_U[3, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[3, 3] * r_PredictedControlTrajectory_U[3, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[3, 4] * r_PredictedControlTrajectory_U[3, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[3, 5] * r_PredictedControlTrajectory_U[3, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[3, 6] * r_PredictedControlTrajectory_U[3, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[3, 7] * r_PredictedControlTrajectory_U[3, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[3, 8] * r_PredictedControlTrajectory_U[3, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[4, 1] * r_PredictedStateTrajectory_X[4, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[4, 2] * r_PredictedStateTrajectory_X[4, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[4, 3] * r_PredictedStateTrajectory_X[4, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[4, 4] * r_PredictedStateTrajectory_X[4, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[4, 5] * r_PredictedStateTrajectory_X[4, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[4, 6] * r_PredictedStateTrajectory_X[4, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[4, 7] * r_PredictedStateTrajectory_X[4, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[4, 8] * r_PredictedStateTrajectory_X[4, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[4, 1] * r_PredictedControlTrajectory_U[4, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[4, 2] * r_PredictedControlTrajectory_U[4, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[4, 3] * r_PredictedControlTrajectory_U[4, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[4, 4] * r_PredictedControlTrajectory_U[4, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[4, 5] * r_PredictedControlTrajectory_U[4, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[4, 6] * r_PredictedControlTrajectory_U[4, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[4, 7] * r_PredictedControlTrajectory_U[4, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[4, 8] * r_PredictedControlTrajectory_U[4, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[5, 1] * r_PredictedStateTrajectory_X[5, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[5, 2] * r_PredictedStateTrajectory_X[5, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[5, 3] * r_PredictedStateTrajectory_X[5, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[5, 4] * r_PredictedStateTrajectory_X[5, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[5, 5] * r_PredictedStateTrajectory_X[5, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[5, 6] * r_PredictedStateTrajectory_X[5, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[5, 7] * r_PredictedStateTrajectory_X[5, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[5, 8] * r_PredictedStateTrajectory_X[5, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[5, 1] * r_PredictedControlTrajectory_U[5, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[5, 2] * r_PredictedControlTrajectory_U[5, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[5, 3] * r_PredictedControlTrajectory_U[5, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[5, 4] * r_PredictedControlTrajectory_U[5, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[5, 5] * r_PredictedControlTrajectory_U[5, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[5, 6] * r_PredictedControlTrajectory_U[5, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[5, 7] * r_PredictedControlTrajectory_U[5, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[5, 8] * r_PredictedControlTrajectory_U[5, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[6, 1] * r_PredictedStateTrajectory_X[6, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[6, 2] * r_PredictedStateTrajectory_X[6, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[6, 3] * r_PredictedStateTrajectory_X[6, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[6, 4] * r_PredictedStateTrajectory_X[6, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[6, 5] * r_PredictedStateTrajectory_X[6, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[6, 6] * r_PredictedStateTrajectory_X[6, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[6, 7] * r_PredictedStateTrajectory_X[6, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[6, 8] * r_PredictedStateTrajectory_X[6, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[6, 1] * r_PredictedControlTrajectory_U[6, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[6, 2] * r_PredictedControlTrajectory_U[6, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[6, 3] * r_PredictedControlTrajectory_U[6, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[6, 4] * r_PredictedControlTrajectory_U[6, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[6, 5] * r_PredictedControlTrajectory_U[6, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[6, 6] * r_PredictedControlTrajectory_U[6, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[6, 7] * r_PredictedControlTrajectory_U[6, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[6, 8] * r_PredictedControlTrajectory_U[6, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[7, 1] * r_PredictedStateTrajectory_X[7, 1] * q_StatePenaltyDiagonal_Q[1]) + (r_PredictedStateTrajectory_X[7, 2] * r_PredictedStateTrajectory_X[7, 2] * q_StatePenaltyDiagonal_Q[2]) + (r_PredictedStateTrajectory_X[7, 3] * r_PredictedStateTrajectory_X[7, 3] * q_StatePenaltyDiagonal_Q[3]) + (r_PredictedStateTrajectory_X[7, 4] * r_PredictedStateTrajectory_X[7, 4] * q_StatePenaltyDiagonal_Q[4]) + (r_PredictedStateTrajectory_X[7, 5] * r_PredictedStateTrajectory_X[7, 5] * q_StatePenaltyDiagonal_Q[5]) + (r_PredictedStateTrajectory_X[7, 6] * r_PredictedStateTrajectory_X[7, 6] * q_StatePenaltyDiagonal_Q[6]) + (r_PredictedStateTrajectory_X[7, 7] * r_PredictedStateTrajectory_X[7, 7] * q_StatePenaltyDiagonal_Q[7]) + (r_PredictedStateTrajectory_X[7, 8] * r_PredictedStateTrajectory_X[7, 8] * q_StatePenaltyDiagonal_Q[8])) + ((r_PredictedControlTrajectory_U[7, 1] * r_PredictedControlTrajectory_U[7, 1] * r_ControlPenaltyDiagonal_R[1]) + (r_PredictedControlTrajectory_U[7, 2] * r_PredictedControlTrajectory_U[7, 2] * r_ControlPenaltyDiagonal_R[2]) + (r_PredictedControlTrajectory_U[7, 3] * r_PredictedControlTrajectory_U[7, 3] * r_ControlPenaltyDiagonal_R[3]) + (r_PredictedControlTrajectory_U[7, 4] * r_PredictedControlTrajectory_U[7, 4] * r_ControlPenaltyDiagonal_R[4]) + (r_PredictedControlTrajectory_U[7, 5] * r_PredictedControlTrajectory_U[7, 5] * r_ControlPenaltyDiagonal_R[5]) + (r_PredictedControlTrajectory_U[7, 6] * r_PredictedControlTrajectory_U[7, 6] * r_ControlPenaltyDiagonal_R[6]) + (r_PredictedControlTrajectory_U[7, 7] * r_PredictedControlTrajectory_U[7, 7] * r_ControlPenaltyDiagonal_R[7]) + (r_PredictedControlTrajectory_U[7, 8] * r_PredictedControlTrajectory_U[7, 8] * r_ControlPenaltyDiagonal_R[8]));
    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ((r_PredictedStateTrajectory_X[8, 1] * r_PredictedStateTrajectory_X[8, 1] * p_TerminalCostDiagonal_P[1]) + (r_PredictedStateTrajectory_X[8, 2] * r_PredictedStateTrajectory_X[8, 2] * p_TerminalCostDiagonal_P[2]) + (r_PredictedStateTrajectory_X[8, 3] * r_PredictedStateTrajectory_X[8, 3] * p_TerminalCostDiagonal_P[3]) + (r_PredictedStateTrajectory_X[8, 4] * r_PredictedStateTrajectory_X[8, 4] * p_TerminalCostDiagonal_P[4]) + (r_PredictedStateTrajectory_X[8, 5] * r_PredictedStateTrajectory_X[8, 5] * p_TerminalCostDiagonal_P[5]) + (r_PredictedStateTrajectory_X[8, 6] * r_PredictedStateTrajectory_X[8, 6] * p_TerminalCostDiagonal_P[6]) + (r_PredictedStateTrajectory_X[8, 7] * r_PredictedStateTrajectory_X[8, 7] * p_TerminalCostDiagonal_P[7]) + (r_PredictedStateTrajectory_X[8, 8] * r_PredictedStateTrajectory_X[8, 8] * p_TerminalCostDiagonal_P[8]));

    (* --- 5.2.3 Backward Adjoint Costate: Lambda[8] = P*X[8], Lambda[k] = A'*Lambda[k+1] + Q*X[k] --- *)
    r_AdjointCostate_Lambda[8, 1] := p_TerminalCostDiagonal_P[1] * r_PredictedStateTrajectory_X[8, 1];
    r_AdjointCostate_Lambda[8, 2] := p_TerminalCostDiagonal_P[2] * r_PredictedStateTrajectory_X[8, 2];
    r_AdjointCostate_Lambda[8, 3] := p_TerminalCostDiagonal_P[3] * r_PredictedStateTrajectory_X[8, 3];
    r_AdjointCostate_Lambda[8, 4] := p_TerminalCostDiagonal_P[4] * r_PredictedStateTrajectory_X[8, 4];
    r_AdjointCostate_Lambda[8, 5] := p_TerminalCostDiagonal_P[5] * r_PredictedStateTrajectory_X[8, 5];
    r_AdjointCostate_Lambda[8, 6] := p_TerminalCostDiagonal_P[6] * r_PredictedStateTrajectory_X[8, 6];
    r_AdjointCostate_Lambda[8, 7] := p_TerminalCostDiagonal_P[7] * r_PredictedStateTrajectory_X[8, 7];
    r_AdjointCostate_Lambda[8, 8] := p_TerminalCostDiagonal_P[8] * r_PredictedStateTrajectory_X[8, 8];

    (* Step 7 Adjoint *)
    r_AdjointCostate_Lambda[7, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[7, 1]);
    r_AdjointCostate_Lambda[7, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[7, 2]);
    r_AdjointCostate_Lambda[7, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[7, 3]);
    r_AdjointCostate_Lambda[7, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[7, 4]);
    r_AdjointCostate_Lambda[7, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[7, 5]);
    r_AdjointCostate_Lambda[7, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[7, 6]);
    r_AdjointCostate_Lambda[7, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[7, 7]);
    r_AdjointCostate_Lambda[7, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[8, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[8, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[8, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[8, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[8, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[8, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[8, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[8, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[7, 8]);

    (* Step 6 Adjoint *)
    r_AdjointCostate_Lambda[6, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[6, 1]);
    r_AdjointCostate_Lambda[6, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[6, 2]);
    r_AdjointCostate_Lambda[6, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[6, 3]);
    r_AdjointCostate_Lambda[6, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[6, 4]);
    r_AdjointCostate_Lambda[6, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[6, 5]);
    r_AdjointCostate_Lambda[6, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[6, 6]);
    r_AdjointCostate_Lambda[6, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[6, 7]);
    r_AdjointCostate_Lambda[6, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[7, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[7, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[7, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[7, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[7, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[7, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[7, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[7, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[6, 8]);

    (* Step 5 Adjoint *)
    r_AdjointCostate_Lambda[5, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[5, 1]);
    r_AdjointCostate_Lambda[5, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[5, 2]);
    r_AdjointCostate_Lambda[5, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[5, 3]);
    r_AdjointCostate_Lambda[5, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[5, 4]);
    r_AdjointCostate_Lambda[5, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[5, 5]);
    r_AdjointCostate_Lambda[5, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[5, 6]);
    r_AdjointCostate_Lambda[5, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[5, 7]);
    r_AdjointCostate_Lambda[5, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[6, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[6, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[6, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[6, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[6, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[6, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[6, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[6, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[5, 8]);

    (* Step 4 Adjoint *)
    r_AdjointCostate_Lambda[4, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[4, 1]);
    r_AdjointCostate_Lambda[4, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[4, 2]);
    r_AdjointCostate_Lambda[4, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[4, 3]);
    r_AdjointCostate_Lambda[4, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[4, 4]);
    r_AdjointCostate_Lambda[4, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[4, 5]);
    r_AdjointCostate_Lambda[4, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[4, 6]);
    r_AdjointCostate_Lambda[4, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[4, 7]);
    r_AdjointCostate_Lambda[4, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[5, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[5, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[5, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[5, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[5, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[5, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[5, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[5, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[4, 8]);

    (* Step 3 Adjoint *)
    r_AdjointCostate_Lambda[3, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[3, 1]);
    r_AdjointCostate_Lambda[3, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[3, 2]);
    r_AdjointCostate_Lambda[3, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[3, 3]);
    r_AdjointCostate_Lambda[3, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[3, 4]);
    r_AdjointCostate_Lambda[3, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[3, 5]);
    r_AdjointCostate_Lambda[3, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[3, 6]);
    r_AdjointCostate_Lambda[3, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[3, 7]);
    r_AdjointCostate_Lambda[3, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[4, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[4, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[4, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[4, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[4, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[4, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[4, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[4, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[3, 8]);

    (* Step 2 Adjoint *)
    r_AdjointCostate_Lambda[2, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[2, 1]);
    r_AdjointCostate_Lambda[2, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[2, 2]);
    r_AdjointCostate_Lambda[2, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[2, 3]);
    r_AdjointCostate_Lambda[2, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[2, 4]);
    r_AdjointCostate_Lambda[2, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[2, 5]);
    r_AdjointCostate_Lambda[2, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[2, 6]);
    r_AdjointCostate_Lambda[2, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[2, 7]);
    r_AdjointCostate_Lambda[2, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[3, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[3, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[3, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[3, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[3, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[3, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[3, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[3, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[2, 8]);

    (* Step 1 Adjoint *)
    r_AdjointCostate_Lambda[1, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[1, 1]);
    r_AdjointCostate_Lambda[1, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[1, 2]);
    r_AdjointCostate_Lambda[1, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[1, 3]);
    r_AdjointCostate_Lambda[1, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[1, 4]);
    r_AdjointCostate_Lambda[1, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[1, 5]);
    r_AdjointCostate_Lambda[1, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[1, 6]);
    r_AdjointCostate_Lambda[1, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[1, 7]);
    r_AdjointCostate_Lambda[1, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[2, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[2, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[2, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[2, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[2, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[2, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[2, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[2, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[1, 8]);

    (* Step 0 Adjoint *)
    r_AdjointCostate_Lambda[0, 1] := ((a_StateMatrix_A[1, 1] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 1] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 1] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 1] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 1] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 1] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 1] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 1] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[1] * r_PredictedStateTrajectory_X[0, 1]);
    r_AdjointCostate_Lambda[0, 2] := ((a_StateMatrix_A[1, 2] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 2] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 2] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 2] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 2] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 2] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 2] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 2] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[2] * r_PredictedStateTrajectory_X[0, 2]);
    r_AdjointCostate_Lambda[0, 3] := ((a_StateMatrix_A[1, 3] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 3] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 3] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 3] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 3] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 3] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 3] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 3] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[3] * r_PredictedStateTrajectory_X[0, 3]);
    r_AdjointCostate_Lambda[0, 4] := ((a_StateMatrix_A[1, 4] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 4] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 4] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 4] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 4] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 4] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 4] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 4] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[4] * r_PredictedStateTrajectory_X[0, 4]);
    r_AdjointCostate_Lambda[0, 5] := ((a_StateMatrix_A[1, 5] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 5] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 5] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 5] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 5] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 5] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 5] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 5] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[5] * r_PredictedStateTrajectory_X[0, 5]);
    r_AdjointCostate_Lambda[0, 6] := ((a_StateMatrix_A[1, 6] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 6] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 6] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 6] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 6] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 6] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 6] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 6] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[6] * r_PredictedStateTrajectory_X[0, 6]);
    r_AdjointCostate_Lambda[0, 7] := ((a_StateMatrix_A[1, 7] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 7] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 7] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 7] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 7] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 7] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 7] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 7] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[7] * r_PredictedStateTrajectory_X[0, 7]);
    r_AdjointCostate_Lambda[0, 8] := ((a_StateMatrix_A[1, 8] * r_AdjointCostate_Lambda[1, 1]) + (a_StateMatrix_A[2, 8] * r_AdjointCostate_Lambda[1, 2]) + (a_StateMatrix_A[3, 8] * r_AdjointCostate_Lambda[1, 3]) + (a_StateMatrix_A[4, 8] * r_AdjointCostate_Lambda[1, 4]) + (a_StateMatrix_A[5, 8] * r_AdjointCostate_Lambda[1, 5]) + (a_StateMatrix_A[6, 8] * r_AdjointCostate_Lambda[1, 6]) + (a_StateMatrix_A[7, 8] * r_AdjointCostate_Lambda[1, 7]) + (a_StateMatrix_A[8, 8] * r_AdjointCostate_Lambda[1, 8])) + (q_StatePenaltyDiagonal_Q[8] * r_PredictedStateTrajectory_X[0, 8]);

    (* --- 5.2.4 Analytical Cost Gradient: GradU[k] = R*U[k] + B'*Lambda[k+1] --- *)
    (* Step 0 Gradient *)
    r_ControlGradient_GradU[0, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[0, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[0, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[0, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[0, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[0, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[0, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[0, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[1, 8]));
    r_ControlGradient_GradU[0, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[0, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[1, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[1, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[1, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[1, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[1, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[1, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[1, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[1, 8]));

    (* Step 1 Gradient *)
    r_ControlGradient_GradU[1, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[1, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[1, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[1, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[1, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[1, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[1, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[1, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[2, 8]));
    r_ControlGradient_GradU[1, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[1, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[2, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[2, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[2, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[2, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[2, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[2, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[2, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[2, 8]));

    (* Step 2 Gradient *)
    r_ControlGradient_GradU[2, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[2, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[2, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[2, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[2, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[2, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[2, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[2, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[3, 8]));
    r_ControlGradient_GradU[2, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[2, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[3, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[3, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[3, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[3, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[3, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[3, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[3, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[3, 8]));

    (* Step 3 Gradient *)
    r_ControlGradient_GradU[3, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[3, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[3, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[3, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[3, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[3, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[3, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[3, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[4, 8]));
    r_ControlGradient_GradU[3, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[3, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[4, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[4, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[4, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[4, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[4, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[4, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[4, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[4, 8]));

    (* Step 4 Gradient *)
    r_ControlGradient_GradU[4, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[4, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[4, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[4, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[4, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[4, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[4, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[4, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[5, 8]));
    r_ControlGradient_GradU[4, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[4, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[5, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[5, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[5, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[5, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[5, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[5, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[5, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[5, 8]));

    (* Step 5 Gradient *)
    r_ControlGradient_GradU[5, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[5, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[5, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[5, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[5, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[5, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[5, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[5, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[6, 8]));
    r_ControlGradient_GradU[5, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[5, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[6, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[6, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[6, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[6, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[6, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[6, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[6, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[6, 8]));

    (* Step 6 Gradient *)
    r_ControlGradient_GradU[6, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[6, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[6, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[6, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[6, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[6, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[6, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[6, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[7, 8]));
    r_ControlGradient_GradU[6, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[6, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[7, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[7, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[7, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[7, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[7, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[7, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[7, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[7, 8]));

    (* Step 7 Gradient *)
    r_ControlGradient_GradU[7, 1] := (r_ControlPenaltyDiagonal_R[1] * r_PredictedControlTrajectory_U[7, 1]) + ((b_InputMatrix_B[1, 1] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 1] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 1] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 1] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 1] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 1] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 1] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 1] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 2] := (r_ControlPenaltyDiagonal_R[2] * r_PredictedControlTrajectory_U[7, 2]) + ((b_InputMatrix_B[1, 2] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 2] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 2] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 2] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 2] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 2] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 2] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 2] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 3] := (r_ControlPenaltyDiagonal_R[3] * r_PredictedControlTrajectory_U[7, 3]) + ((b_InputMatrix_B[1, 3] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 3] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 3] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 3] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 3] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 3] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 3] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 3] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 4] := (r_ControlPenaltyDiagonal_R[4] * r_PredictedControlTrajectory_U[7, 4]) + ((b_InputMatrix_B[1, 4] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 4] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 4] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 4] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 4] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 4] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 4] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 4] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 5] := (r_ControlPenaltyDiagonal_R[5] * r_PredictedControlTrajectory_U[7, 5]) + ((b_InputMatrix_B[1, 5] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 5] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 5] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 5] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 5] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 5] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 5] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 5] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 6] := (r_ControlPenaltyDiagonal_R[6] * r_PredictedControlTrajectory_U[7, 6]) + ((b_InputMatrix_B[1, 6] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 6] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 6] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 6] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 6] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 6] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 6] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 6] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 7] := (r_ControlPenaltyDiagonal_R[7] * r_PredictedControlTrajectory_U[7, 7]) + ((b_InputMatrix_B[1, 7] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 7] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 7] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 7] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 7] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 7] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 7] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 7] * r_AdjointCostate_Lambda[8, 8]));
    r_ControlGradient_GradU[7, 8] := (r_ControlPenaltyDiagonal_R[8] * r_PredictedControlTrajectory_U[7, 8]) + ((b_InputMatrix_B[1, 8] * r_AdjointCostate_Lambda[8, 1]) + (b_InputMatrix_B[2, 8] * r_AdjointCostate_Lambda[8, 2]) + (b_InputMatrix_B[3, 8] * r_AdjointCostate_Lambda[8, 3]) + (b_InputMatrix_B[4, 8] * r_AdjointCostate_Lambda[8, 4]) + (b_InputMatrix_B[5, 8] * r_AdjointCostate_Lambda[8, 5]) + (b_InputMatrix_B[6, 8] * r_AdjointCostate_Lambda[8, 6]) + (b_InputMatrix_B[7, 8] * r_AdjointCostate_Lambda[8, 7]) + (b_InputMatrix_B[8, 8] * r_AdjointCostate_Lambda[8, 8]));

    (* --- 5.2.5 Projected Gradient Descent Step & Physical Box Constraints --- *)
    r_PredictedControlTrajectory_U[0, 1] := r_PredictedControlTrajectory_U[0, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 1]);
    IF r_PredictedControlTrajectory_U[0, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[0, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[0, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[0, 2] := r_PredictedControlTrajectory_U[0, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 2]);
    IF r_PredictedControlTrajectory_U[0, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[0, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[0, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[0, 3] := r_PredictedControlTrajectory_U[0, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 3]);
    IF r_PredictedControlTrajectory_U[0, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[0, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[0, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[0, 4] := r_PredictedControlTrajectory_U[0, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 4]);
    IF r_PredictedControlTrajectory_U[0, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[0, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[0, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[0, 5] := r_PredictedControlTrajectory_U[0, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 5]);
    IF r_PredictedControlTrajectory_U[0, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[0, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[0, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[0, 6] := r_PredictedControlTrajectory_U[0, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 6]);
    IF r_PredictedControlTrajectory_U[0, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[0, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[0, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[0, 7] := r_PredictedControlTrajectory_U[0, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 7]);
    IF r_PredictedControlTrajectory_U[0, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[0, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[0, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[0, 8] := r_PredictedControlTrajectory_U[0, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[0, 8]);
    IF r_PredictedControlTrajectory_U[0, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[0, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[0, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[0, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[1, 1] := r_PredictedControlTrajectory_U[1, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 1]);
    IF r_PredictedControlTrajectory_U[1, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[1, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[1, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[1, 2] := r_PredictedControlTrajectory_U[1, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 2]);
    IF r_PredictedControlTrajectory_U[1, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[1, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[1, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[1, 3] := r_PredictedControlTrajectory_U[1, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 3]);
    IF r_PredictedControlTrajectory_U[1, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[1, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[1, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[1, 4] := r_PredictedControlTrajectory_U[1, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 4]);
    IF r_PredictedControlTrajectory_U[1, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[1, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[1, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[1, 5] := r_PredictedControlTrajectory_U[1, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 5]);
    IF r_PredictedControlTrajectory_U[1, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[1, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[1, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[1, 6] := r_PredictedControlTrajectory_U[1, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 6]);
    IF r_PredictedControlTrajectory_U[1, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[1, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[1, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[1, 7] := r_PredictedControlTrajectory_U[1, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 7]);
    IF r_PredictedControlTrajectory_U[1, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[1, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[1, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[1, 8] := r_PredictedControlTrajectory_U[1, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[1, 8]);
    IF r_PredictedControlTrajectory_U[1, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[1, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[1, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[1, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[2, 1] := r_PredictedControlTrajectory_U[2, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 1]);
    IF r_PredictedControlTrajectory_U[2, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[2, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[2, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[2, 2] := r_PredictedControlTrajectory_U[2, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 2]);
    IF r_PredictedControlTrajectory_U[2, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[2, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[2, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[2, 3] := r_PredictedControlTrajectory_U[2, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 3]);
    IF r_PredictedControlTrajectory_U[2, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[2, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[2, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[2, 4] := r_PredictedControlTrajectory_U[2, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 4]);
    IF r_PredictedControlTrajectory_U[2, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[2, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[2, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[2, 5] := r_PredictedControlTrajectory_U[2, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 5]);
    IF r_PredictedControlTrajectory_U[2, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[2, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[2, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[2, 6] := r_PredictedControlTrajectory_U[2, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 6]);
    IF r_PredictedControlTrajectory_U[2, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[2, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[2, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[2, 7] := r_PredictedControlTrajectory_U[2, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 7]);
    IF r_PredictedControlTrajectory_U[2, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[2, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[2, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[2, 8] := r_PredictedControlTrajectory_U[2, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[2, 8]);
    IF r_PredictedControlTrajectory_U[2, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[2, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[2, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[2, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[3, 1] := r_PredictedControlTrajectory_U[3, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 1]);
    IF r_PredictedControlTrajectory_U[3, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[3, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[3, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[3, 2] := r_PredictedControlTrajectory_U[3, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 2]);
    IF r_PredictedControlTrajectory_U[3, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[3, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[3, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[3, 3] := r_PredictedControlTrajectory_U[3, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 3]);
    IF r_PredictedControlTrajectory_U[3, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[3, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[3, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[3, 4] := r_PredictedControlTrajectory_U[3, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 4]);
    IF r_PredictedControlTrajectory_U[3, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[3, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[3, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[3, 5] := r_PredictedControlTrajectory_U[3, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 5]);
    IF r_PredictedControlTrajectory_U[3, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[3, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[3, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[3, 6] := r_PredictedControlTrajectory_U[3, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 6]);
    IF r_PredictedControlTrajectory_U[3, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[3, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[3, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[3, 7] := r_PredictedControlTrajectory_U[3, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 7]);
    IF r_PredictedControlTrajectory_U[3, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[3, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[3, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[3, 8] := r_PredictedControlTrajectory_U[3, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[3, 8]);
    IF r_PredictedControlTrajectory_U[3, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[3, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[3, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[3, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[4, 1] := r_PredictedControlTrajectory_U[4, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 1]);
    IF r_PredictedControlTrajectory_U[4, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[4, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[4, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[4, 2] := r_PredictedControlTrajectory_U[4, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 2]);
    IF r_PredictedControlTrajectory_U[4, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[4, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[4, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[4, 3] := r_PredictedControlTrajectory_U[4, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 3]);
    IF r_PredictedControlTrajectory_U[4, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[4, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[4, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[4, 4] := r_PredictedControlTrajectory_U[4, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 4]);
    IF r_PredictedControlTrajectory_U[4, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[4, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[4, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[4, 5] := r_PredictedControlTrajectory_U[4, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 5]);
    IF r_PredictedControlTrajectory_U[4, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[4, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[4, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[4, 6] := r_PredictedControlTrajectory_U[4, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 6]);
    IF r_PredictedControlTrajectory_U[4, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[4, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[4, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[4, 7] := r_PredictedControlTrajectory_U[4, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 7]);
    IF r_PredictedControlTrajectory_U[4, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[4, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[4, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[4, 8] := r_PredictedControlTrajectory_U[4, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[4, 8]);
    IF r_PredictedControlTrajectory_U[4, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[4, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[4, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[4, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[5, 1] := r_PredictedControlTrajectory_U[5, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 1]);
    IF r_PredictedControlTrajectory_U[5, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[5, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[5, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[5, 2] := r_PredictedControlTrajectory_U[5, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 2]);
    IF r_PredictedControlTrajectory_U[5, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[5, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[5, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[5, 3] := r_PredictedControlTrajectory_U[5, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 3]);
    IF r_PredictedControlTrajectory_U[5, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[5, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[5, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[5, 4] := r_PredictedControlTrajectory_U[5, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 4]);
    IF r_PredictedControlTrajectory_U[5, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[5, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[5, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[5, 5] := r_PredictedControlTrajectory_U[5, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 5]);
    IF r_PredictedControlTrajectory_U[5, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[5, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[5, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[5, 6] := r_PredictedControlTrajectory_U[5, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 6]);
    IF r_PredictedControlTrajectory_U[5, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[5, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[5, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[5, 7] := r_PredictedControlTrajectory_U[5, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 7]);
    IF r_PredictedControlTrajectory_U[5, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[5, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[5, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[5, 8] := r_PredictedControlTrajectory_U[5, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[5, 8]);
    IF r_PredictedControlTrajectory_U[5, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[5, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[5, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[5, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[6, 1] := r_PredictedControlTrajectory_U[6, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 1]);
    IF r_PredictedControlTrajectory_U[6, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[6, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[6, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[6, 2] := r_PredictedControlTrajectory_U[6, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 2]);
    IF r_PredictedControlTrajectory_U[6, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[6, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[6, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[6, 3] := r_PredictedControlTrajectory_U[6, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 3]);
    IF r_PredictedControlTrajectory_U[6, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[6, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[6, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[6, 4] := r_PredictedControlTrajectory_U[6, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 4]);
    IF r_PredictedControlTrajectory_U[6, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[6, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[6, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[6, 5] := r_PredictedControlTrajectory_U[6, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 5]);
    IF r_PredictedControlTrajectory_U[6, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[6, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[6, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[6, 6] := r_PredictedControlTrajectory_U[6, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 6]);
    IF r_PredictedControlTrajectory_U[6, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[6, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[6, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[6, 7] := r_PredictedControlTrajectory_U[6, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 7]);
    IF r_PredictedControlTrajectory_U[6, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[6, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[6, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[6, 8] := r_PredictedControlTrajectory_U[6, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[6, 8]);
    IF r_PredictedControlTrajectory_U[6, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[6, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[6, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[6, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

    r_PredictedControlTrajectory_U[7, 1] := r_PredictedControlTrajectory_U[7, 1] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 1]);
    IF r_PredictedControlTrajectory_U[7, 1] < r_ActuatorLowerSaturation_UMin[1] THEN r_PredictedControlTrajectory_U[7, 1] := r_ActuatorLowerSaturation_UMin[1]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 1] > r_ActuatorUpperSaturation_UMax[1] THEN r_PredictedControlTrajectory_U[7, 1] := r_ActuatorUpperSaturation_UMax[1]; END_IF;
    r_PredictedControlTrajectory_U[7, 2] := r_PredictedControlTrajectory_U[7, 2] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 2]);
    IF r_PredictedControlTrajectory_U[7, 2] < r_ActuatorLowerSaturation_UMin[2] THEN r_PredictedControlTrajectory_U[7, 2] := r_ActuatorLowerSaturation_UMin[2]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 2] > r_ActuatorUpperSaturation_UMax[2] THEN r_PredictedControlTrajectory_U[7, 2] := r_ActuatorUpperSaturation_UMax[2]; END_IF;
    r_PredictedControlTrajectory_U[7, 3] := r_PredictedControlTrajectory_U[7, 3] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 3]);
    IF r_PredictedControlTrajectory_U[7, 3] < r_ActuatorLowerSaturation_UMin[3] THEN r_PredictedControlTrajectory_U[7, 3] := r_ActuatorLowerSaturation_UMin[3]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 3] > r_ActuatorUpperSaturation_UMax[3] THEN r_PredictedControlTrajectory_U[7, 3] := r_ActuatorUpperSaturation_UMax[3]; END_IF;
    r_PredictedControlTrajectory_U[7, 4] := r_PredictedControlTrajectory_U[7, 4] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 4]);
    IF r_PredictedControlTrajectory_U[7, 4] < r_ActuatorLowerSaturation_UMin[4] THEN r_PredictedControlTrajectory_U[7, 4] := r_ActuatorLowerSaturation_UMin[4]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 4] > r_ActuatorUpperSaturation_UMax[4] THEN r_PredictedControlTrajectory_U[7, 4] := r_ActuatorUpperSaturation_UMax[4]; END_IF;
    r_PredictedControlTrajectory_U[7, 5] := r_PredictedControlTrajectory_U[7, 5] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 5]);
    IF r_PredictedControlTrajectory_U[7, 5] < r_ActuatorLowerSaturation_UMin[5] THEN r_PredictedControlTrajectory_U[7, 5] := r_ActuatorLowerSaturation_UMin[5]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 5] > r_ActuatorUpperSaturation_UMax[5] THEN r_PredictedControlTrajectory_U[7, 5] := r_ActuatorUpperSaturation_UMax[5]; END_IF;
    r_PredictedControlTrajectory_U[7, 6] := r_PredictedControlTrajectory_U[7, 6] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 6]);
    IF r_PredictedControlTrajectory_U[7, 6] < r_ActuatorLowerSaturation_UMin[6] THEN r_PredictedControlTrajectory_U[7, 6] := r_ActuatorLowerSaturation_UMin[6]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 6] > r_ActuatorUpperSaturation_UMax[6] THEN r_PredictedControlTrajectory_U[7, 6] := r_ActuatorUpperSaturation_UMax[6]; END_IF;
    r_PredictedControlTrajectory_U[7, 7] := r_PredictedControlTrajectory_U[7, 7] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 7]);
    IF r_PredictedControlTrajectory_U[7, 7] < r_ActuatorLowerSaturation_UMin[7] THEN r_PredictedControlTrajectory_U[7, 7] := r_ActuatorLowerSaturation_UMin[7]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 7] > r_ActuatorUpperSaturation_UMax[7] THEN r_PredictedControlTrajectory_U[7, 7] := r_ActuatorUpperSaturation_UMax[7]; END_IF;
    r_PredictedControlTrajectory_U[7, 8] := r_PredictedControlTrajectory_U[7, 8] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[7, 8]);
    IF r_PredictedControlTrajectory_U[7, 8] < r_ActuatorLowerSaturation_UMin[8] THEN r_PredictedControlTrajectory_U[7, 8] := r_ActuatorLowerSaturation_UMin[8]; END_IF;
    IF r_PredictedControlTrajectory_U[7, 8] > r_ActuatorUpperSaturation_UMax[8] THEN r_PredictedControlTrajectory_U[7, 8] := r_ActuatorUpperSaturation_UMax[8]; END_IF;

END_FOR;

(* --- 5.3 Extract Step 0 Optimal Control Vector u0* to Actuator Trims --- *)
r_ControlVector_U_Opt[1] := r_PredictedControlTrajectory_U[0, 1];
r_ControlVector_U_Opt[2] := r_PredictedControlTrajectory_U[0, 2];
r_ControlVector_U_Opt[3] := r_PredictedControlTrajectory_U[0, 3];
r_ControlVector_U_Opt[4] := r_PredictedControlTrajectory_U[0, 4];
r_ControlVector_U_Opt[5] := r_PredictedControlTrajectory_U[0, 5];
r_ControlVector_U_Opt[6] := r_PredictedControlTrajectory_U[0, 6];
r_ControlVector_U_Opt[7] := r_PredictedControlTrajectory_U[0, 7];
r_ControlVector_U_Opt[8] := r_PredictedControlTrajectory_U[0, 8];
r_MPC_CurrentObjectiveCost_J := r_MPC_ObjectiveCost_Current;
di_MPC_PGD_IterationsCompleted := di_PGD_MaxIterations;

(* ============================================================================================== *)
(* PHASE 6: 17-STAGE DETERMINISTIC PRODUCTION PackML FINITE STATE MACHINE (ISA-TR88.00.02)      *)
(* Deterministic state execution, dwell timers, transfer feeder interlocking, and stroke timing. *)
(* ============================================================================================== *)

(* Update active state dwell timer *)
r_PackML_StateDwellTimer := r_PackML_StateDwellTimer + r_TaskScanTime_DeltaT;

CASE di_PackML_CurrentState OF

    0: (* UNDEFINED / POWER-UP *)
        s_PackML_StateString := 'UNDEFINED';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE;
        r_SlideServoValveCommand_LF := 0.0;
        r_SlideServoValveCommand_RF := 0.0;
        r_SlideServoValveCommand_LR := 0.0;
        r_SlideServoValveCommand_RR := 0.0;
        IF b_ColdStartInitialized AND b_DualChannelEStopHealthy THEN
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    1: (* CLEARING *)
        s_PackML_StateString := 'CLEARING';
        b_PressInProductionCycle := FALSE;
        (* Purge transfer stations & verify die daylight aperture clear *)
        IF (r_PackML_StateDwellTimer > 2.50) THEN
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    2: (* STOPPED *)
        s_PackML_StateString := 'STOPPED';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE; (* Catchers engaged *)
        r_SlideServoValveCommand_LF := 0.0;
        r_SlideServoValveCommand_RF := 0.0;
        r_SlideServoValveCommand_LR := 0.0;
        r_SlideServoValveCommand_RR := 0.0;
        IF b_PackML_ResetCommand AND b_DualChannelEStopHealthy AND (NOT b_EmergencyAbortActive) THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    3: (* STARTING *)
        s_PackML_StateString := 'STARTING';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := TRUE; (* Hydraulic pilot release *)
        (* Pressurize HPU and confirm main header pressure > 180 bar *)
        IF (r_HydraulicMainLinePressure > 180.0) AND (r_PackML_StateDwellTimer > 1.50) THEN
            di_PackML_CurrentState := 4; (* Transition to IDLE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    4: (* IDLE *)
        s_PackML_StateString := 'IDLE';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := TRUE;
        b_PressAtTopDeadCenter := (r_SlideLinearEncoderPos_TMR_ChA >= (r_RecipeTopDeadCenter_TDC - 5.0));
        IF b_CycleStartCommand AND b_PressAtTopDeadCenter AND b_TransferFeederInSynchrony AND (NOT b_EmergencyAbortActive) THEN
            di_PackML_CurrentState := 6; (* Transition to EXECUTE *)
            r_PackML_StateDwellTimer := 0.0;
            r_CycleTimerCurrentStroke := 0.0;
        END_IF;

    5: (* SUSPENDED *)
        s_PackML_StateString := 'SUSPENDED';
        b_PressInProductionCycle := FALSE;
        (* Press ram paused at TDC awaiting downstream line unblock *)
        IF b_SystemEnable AND (NOT b_FilterDifferentialPressureHigh) THEN
            di_PackML_CurrentState := 14; (* Transition to UNSUSPENDING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    6: (* EXECUTE — CONTINUOUS HIGH-SPEED TRANSFER STAMPING *)
        s_PackML_StateString := 'EXECUTE';
        b_PressInProductionCycle := TRUE;
        r_CycleTimerCurrentStroke := r_CycleTimerCurrentStroke + r_TaskScanTime_DeltaT;

        (* Stroke position milestones *)
        b_PressAtTopDeadCenter := (r_SlideLinearEncoderPos_TMR_ChA >= (r_RecipeTopDeadCenter_TDC - 5.0));
        b_PressAtBottomDeadCenter := (r_SlideLinearEncoderPos_TMR_ChA <= (r_RecipeBottomDeadCenter_BDC + 2.5));

        (* Primary hydraulic slide command generation vs crank angle *)
        IF (r_PressCrankVirtualAngle >= 0.0) AND (r_PressCrankVirtualAngle < 180.0) THEN
            (* Downstroke forming advance *)
            r_TempScalar_A := SIN(r_PressCrankVirtualAngle * 0.01745329) * 85.0;
            r_SlideServoValveCommand_LF := r_TempScalar_A + r_TiltComp_Trim_LF;
            r_SlideServoValveCommand_RF := r_TempScalar_A + r_TiltComp_Trim_RF;
            r_SlideServoValveCommand_LR := r_TempScalar_A + r_TiltComp_Trim_LR;
            r_SlideServoValveCommand_RR := r_TempScalar_A + r_TiltComp_Trim_RR;
        ELSE
            (* Upstroke return stroke *)
            r_TempScalar_A := -SIN(r_PressCrankVirtualAngle * 0.01745329) * 90.0;
            r_SlideServoValveCommand_LF := -r_TempScalar_A;
            r_SlideServoValveCommand_RF := -r_TempScalar_A;
            r_SlideServoValveCommand_LR := -r_TempScalar_A;
            r_SlideServoValveCommand_RR := -r_TempScalar_A;
        END_IF;

        (* Transfer Feeder Velocity Demands *)
        r_TransferFeederCommand_X_Speed := (r_TransferTargetPosition_X - r_TransferFeederActual_X_Pitch) * 8.50;
        r_TransferFeederCommand_Y_Speed := (r_TransferTargetPosition_Y - r_TransferFeederActual_Y_Clamp) * 10.0;
        r_TransferFeederCommand_Z_Speed := (r_TransferTargetPosition_Z - r_TransferFeederActual_Z_Lift) * 10.0;

        (* Stroke cycle completion detection at TDC crossing *)
        IF (r_PressCrankVirtualAngle >= 358.0) AND (r_CycleTimerCurrentStroke > 0.85) THEN
            di_ContinuousStrokeCounter := di_ContinuousStrokeCounter + 1;
            r_CycleTimerLastCompletedStroke := r_CycleTimerCurrentStroke;
            r_CycleTimerCurrentStroke := 0.0;
            r_ActualCycleTimeSeconds := r_CycleTimerLastCompletedStroke;
        END_IF;

        (* Stop conditions *)
        IF b_CycleStopCommand THEN
            di_PackML_CurrentState := 7; (* Transition to STOPPING *)
            r_PackML_StateDwellTimer := 0.0;
        ELSIF b_EmergencyAbortActive THEN
            di_PackML_CurrentState := 8; (* Transition to ABORTING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    7: (* STOPPING *)
        s_PackML_StateString := 'STOPPING';
        b_PressInProductionCycle := FALSE;
        (* Return slide smoothly to TDC parking position *)
        IF (r_SlideLinearEncoderPos_TMR_ChA >= (r_RecipeTopDeadCenter_TDC - 3.0)) THEN
            r_SlideServoValveCommand_LF := 0.0;
            r_SlideServoValveCommand_RF := 0.0;
            r_SlideServoValveCommand_LR := 0.0;
            r_SlideServoValveCommand_RR := 0.0;
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            r_PackML_StateDwellTimer := 0.0;
        ELSE
            r_SlideServoValveCommand_LF := -35.0;
            r_SlideServoValveCommand_RF := -35.0;
            r_SlideServoValveCommand_LR := -35.0;
            r_SlideServoValveCommand_RR := -35.0;
        END_IF;

    8: (* ABORTING *)
        s_PackML_StateString := 'ABORTING';
        b_PressInProductionCycle := FALSE;
        b_FastDecompressionReliefOpen := TRUE; (* Dump pressure immediately *)
        b_SafetyHydraulicDumpActive := TRUE;
        b_SafetyRamLockReleaseCommand := FALSE; (* Drop catchers *)
        r_SlideServoValveCommand_LF := 0.0;
        r_SlideServoValveCommand_RF := 0.0;
        r_SlideServoValveCommand_LR := 0.0;
        r_SlideServoValveCommand_RR := 0.0;
        IF (r_PackML_StateDwellTimer > 0.80) THEN
            di_PackML_CurrentState := 9; (* Transition to ABORTED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    9: (* ABORTED *)
        s_PackML_StateString := 'ABORTED';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE;
        b_SafetyHydraulicDumpActive := TRUE;
        IF b_ResetAlarmsCommand AND b_DualChannelEStopHealthy THEN
            b_EmergencyAbortActive := FALSE;
            b_FastReliefLatched := FALSE;
            b_TransferEmergencyAbortLatched := FALSE;
            di_PackML_CurrentState := 1; (* Transition to CLEARING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    10: (* HOLDING *)
        s_PackML_StateString := 'HOLDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.0) THEN
            di_PackML_CurrentState := 11; (* Transition to HELD *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    11: (* HELD *)
        s_PackML_StateString := 'HELD';
        b_PressInProductionCycle := FALSE;
        IF b_SystemEnable THEN
            di_PackML_CurrentState := 12; (* Transition to UNHOLDING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    12: (* UNHOLDING *)
        s_PackML_StateString := 'UNHOLDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.0) THEN
            di_PackML_CurrentState := 6; (* Resume EXECUTE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    13: (* SUSPENDING *)
        s_PackML_StateString := 'SUSPENDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.0) THEN
            di_PackML_CurrentState := 5; (* Transition to SUSPENDED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    14: (* UNSUSPENDING *)
        s_PackML_StateString := 'UNSUSPENDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.20) THEN
            di_PackML_CurrentState := 6; (* Resume EXECUTE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    15: (* RESETTING *)
        s_PackML_StateString := 'RESETTING';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE;
        IF (r_PackML_StateDwellTimer > 1.80) THEN
            di_PackML_CurrentState := 4; (* Transition to IDLE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    16: (* COMPLETING *)
        s_PackML_StateString := 'COMPLETING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 2.0) THEN
            di_PackML_CurrentState := 17; (* Transition to COMPLETE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    17: (* COMPLETE *)
        s_PackML_StateString := 'COMPLETE';
        b_PressInProductionCycle := FALSE;
        IF b_PackML_ResetCommand THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    ELSE
        di_PackML_CurrentState := 2; (* Default fallback to STOPPED *)
END_CASE;

(* ============================================================================================== *)
(* PHASE 7: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE         *)
(* 16 Comprehensive Industrial Process Alarms across Hydraulic, Mechanical & Cushion Domains    *)
(* ============================================================================================== *)

(* --- Alarm 01: Gross Stamping Tonnage [kN] --- *)
IF (r_EstimatedPressTotalTonnage >= r_Alarm01_Threshold_HH) THEN
    r_Alarm01_DebounceTimer_HH := r_Alarm01_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_HH >= 0.030) THEN
        b_Alarm01_Trip_HH := TRUE;
        b_Alarm01_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage < (r_Alarm01_Threshold_HH - r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_HH := 0.0;
    b_Alarm01_Trip_HH := FALSE;
END_IF;

IF (r_EstimatedPressTotalTonnage >= r_Alarm01_Threshold_H) AND (r_EstimatedPressTotalTonnage < r_Alarm01_Threshold_HH) THEN
    r_Alarm01_DebounceTimer_H := r_Alarm01_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_H >= 0.050) THEN
        b_Alarm01_Warn_H := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage < (r_Alarm01_Threshold_H - r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_H := 0.0;
    b_Alarm01_Warn_H := FALSE;
END_IF;

IF (r_EstimatedPressTotalTonnage <= r_Alarm01_Threshold_L) AND (r_EstimatedPressTotalTonnage > r_Alarm01_Threshold_LL) THEN
    r_Alarm01_DebounceTimer_L := r_Alarm01_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_L >= 0.050) THEN
        b_Alarm01_Warn_L := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage > (r_Alarm01_Threshold_L + r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_L := 0.0;
    b_Alarm01_Warn_L := FALSE;
END_IF;

IF (r_EstimatedPressTotalTonnage <= r_Alarm01_Threshold_LL) THEN
    r_Alarm01_DebounceTimer_LL := r_Alarm01_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_LL >= 0.030) THEN
        b_Alarm01_Trip_LL := TRUE;
        b_Alarm01_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage > (r_Alarm01_Threshold_LL + r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_LL := 0.0;
    b_Alarm01_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm01_Trip_HH) AND (NOT b_Alarm01_Trip_LL) THEN
    b_Alarm01_Latched := FALSE;
END_IF;

(* --- Alarm 02: Slide Corner Tonnage LF [kN] --- *)
IF (r_SlideCornerTonnage_LF >= r_Alarm02_Threshold_HH) THEN
    r_Alarm02_DebounceTimer_HH := r_Alarm02_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_HH >= 0.030) THEN
        b_Alarm02_Trip_HH := TRUE;
        b_Alarm02_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF < (r_Alarm02_Threshold_HH - r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_HH := 0.0;
    b_Alarm02_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LF >= r_Alarm02_Threshold_H) AND (r_SlideCornerTonnage_LF < r_Alarm02_Threshold_HH) THEN
    r_Alarm02_DebounceTimer_H := r_Alarm02_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_H >= 0.050) THEN
        b_Alarm02_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF < (r_Alarm02_Threshold_H - r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_H := 0.0;
    b_Alarm02_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LF <= r_Alarm02_Threshold_L) AND (r_SlideCornerTonnage_LF > r_Alarm02_Threshold_LL) THEN
    r_Alarm02_DebounceTimer_L := r_Alarm02_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_L >= 0.050) THEN
        b_Alarm02_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF > (r_Alarm02_Threshold_L + r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_L := 0.0;
    b_Alarm02_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LF <= r_Alarm02_Threshold_LL) THEN
    r_Alarm02_DebounceTimer_LL := r_Alarm02_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_LL >= 0.030) THEN
        b_Alarm02_Trip_LL := TRUE;
        b_Alarm02_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF > (r_Alarm02_Threshold_LL + r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_LL := 0.0;
    b_Alarm02_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm02_Trip_HH) AND (NOT b_Alarm02_Trip_LL) THEN
    b_Alarm02_Latched := FALSE;
END_IF;

(* --- Alarm 03: Slide Corner Tonnage RF [kN] --- *)
IF (r_SlideCornerTonnage_RF >= r_Alarm03_Threshold_HH) THEN
    r_Alarm03_DebounceTimer_HH := r_Alarm03_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_HH >= 0.030) THEN
        b_Alarm03_Trip_HH := TRUE;
        b_Alarm03_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF < (r_Alarm03_Threshold_HH - r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_HH := 0.0;
    b_Alarm03_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RF >= r_Alarm03_Threshold_H) AND (r_SlideCornerTonnage_RF < r_Alarm03_Threshold_HH) THEN
    r_Alarm03_DebounceTimer_H := r_Alarm03_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_H >= 0.050) THEN
        b_Alarm03_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF < (r_Alarm03_Threshold_H - r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_H := 0.0;
    b_Alarm03_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RF <= r_Alarm03_Threshold_L) AND (r_SlideCornerTonnage_RF > r_Alarm03_Threshold_LL) THEN
    r_Alarm03_DebounceTimer_L := r_Alarm03_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_L >= 0.050) THEN
        b_Alarm03_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF > (r_Alarm03_Threshold_L + r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_L := 0.0;
    b_Alarm03_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RF <= r_Alarm03_Threshold_LL) THEN
    r_Alarm03_DebounceTimer_LL := r_Alarm03_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_LL >= 0.030) THEN
        b_Alarm03_Trip_LL := TRUE;
        b_Alarm03_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF > (r_Alarm03_Threshold_LL + r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_LL := 0.0;
    b_Alarm03_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm03_Trip_HH) AND (NOT b_Alarm03_Trip_LL) THEN
    b_Alarm03_Latched := FALSE;
END_IF;

(* --- Alarm 04: Slide Corner Tonnage LR [kN] --- *)
IF (r_SlideCornerTonnage_LR >= r_Alarm04_Threshold_HH) THEN
    r_Alarm04_DebounceTimer_HH := r_Alarm04_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_HH >= 0.030) THEN
        b_Alarm04_Trip_HH := TRUE;
        b_Alarm04_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR < (r_Alarm04_Threshold_HH - r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_HH := 0.0;
    b_Alarm04_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LR >= r_Alarm04_Threshold_H) AND (r_SlideCornerTonnage_LR < r_Alarm04_Threshold_HH) THEN
    r_Alarm04_DebounceTimer_H := r_Alarm04_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_H >= 0.050) THEN
        b_Alarm04_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR < (r_Alarm04_Threshold_H - r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_H := 0.0;
    b_Alarm04_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LR <= r_Alarm04_Threshold_L) AND (r_SlideCornerTonnage_LR > r_Alarm04_Threshold_LL) THEN
    r_Alarm04_DebounceTimer_L := r_Alarm04_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_L >= 0.050) THEN
        b_Alarm04_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR > (r_Alarm04_Threshold_L + r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_L := 0.0;
    b_Alarm04_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LR <= r_Alarm04_Threshold_LL) THEN
    r_Alarm04_DebounceTimer_LL := r_Alarm04_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_LL >= 0.030) THEN
        b_Alarm04_Trip_LL := TRUE;
        b_Alarm04_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR > (r_Alarm04_Threshold_LL + r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_LL := 0.0;
    b_Alarm04_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm04_Trip_HH) AND (NOT b_Alarm04_Trip_LL) THEN
    b_Alarm04_Latched := FALSE;
END_IF;

(* --- Alarm 05: Slide Corner Tonnage RR [kN] --- *)
IF (r_SlideCornerTonnage_RR >= r_Alarm05_Threshold_HH) THEN
    r_Alarm05_DebounceTimer_HH := r_Alarm05_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_HH >= 0.030) THEN
        b_Alarm05_Trip_HH := TRUE;
        b_Alarm05_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR < (r_Alarm05_Threshold_HH - r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_HH := 0.0;
    b_Alarm05_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RR >= r_Alarm05_Threshold_H) AND (r_SlideCornerTonnage_RR < r_Alarm05_Threshold_HH) THEN
    r_Alarm05_DebounceTimer_H := r_Alarm05_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_H >= 0.050) THEN
        b_Alarm05_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR < (r_Alarm05_Threshold_H - r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_H := 0.0;
    b_Alarm05_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RR <= r_Alarm05_Threshold_L) AND (r_SlideCornerTonnage_RR > r_Alarm05_Threshold_LL) THEN
    r_Alarm05_DebounceTimer_L := r_Alarm05_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_L >= 0.050) THEN
        b_Alarm05_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR > (r_Alarm05_Threshold_L + r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_L := 0.0;
    b_Alarm05_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RR <= r_Alarm05_Threshold_LL) THEN
    r_Alarm05_DebounceTimer_LL := r_Alarm05_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_LL >= 0.030) THEN
        b_Alarm05_Trip_LL := TRUE;
        b_Alarm05_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR > (r_Alarm05_Threshold_LL + r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_LL := 0.0;
    b_Alarm05_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm05_Trip_HH) AND (NOT b_Alarm05_Trip_LL) THEN
    b_Alarm05_Latched := FALSE;
END_IF;

(* --- Alarm 06: Reverse Shock Tonnage [kN] --- *)
IF (r_ReverseTonnageMeasured >= r_Alarm06_Threshold_HH) THEN
    r_Alarm06_DebounceTimer_HH := r_Alarm06_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_HH >= 0.030) THEN
        b_Alarm06_Trip_HH := TRUE;
        b_Alarm06_Latched := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured < (r_Alarm06_Threshold_HH - r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_HH := 0.0;
    b_Alarm06_Trip_HH := FALSE;
END_IF;

IF (r_ReverseTonnageMeasured >= r_Alarm06_Threshold_H) AND (r_ReverseTonnageMeasured < r_Alarm06_Threshold_HH) THEN
    r_Alarm06_DebounceTimer_H := r_Alarm06_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_H >= 0.050) THEN
        b_Alarm06_Warn_H := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured < (r_Alarm06_Threshold_H - r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_H := 0.0;
    b_Alarm06_Warn_H := FALSE;
END_IF;

IF (r_ReverseTonnageMeasured <= r_Alarm06_Threshold_L) AND (r_ReverseTonnageMeasured > r_Alarm06_Threshold_LL) THEN
    r_Alarm06_DebounceTimer_L := r_Alarm06_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_L >= 0.050) THEN
        b_Alarm06_Warn_L := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured > (r_Alarm06_Threshold_L + r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_L := 0.0;
    b_Alarm06_Warn_L := FALSE;
END_IF;

IF (r_ReverseTonnageMeasured <= r_Alarm06_Threshold_LL) THEN
    r_Alarm06_DebounceTimer_LL := r_Alarm06_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_LL >= 0.030) THEN
        b_Alarm06_Trip_LL := TRUE;
        b_Alarm06_Latched := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured > (r_Alarm06_Threshold_LL + r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_LL := 0.0;
    b_Alarm06_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm06_Trip_HH) AND (NOT b_Alarm06_Trip_LL) THEN
    b_Alarm06_Latched := FALSE;
END_IF;

(* --- Alarm 07: HPU Main Header Pressure [bar] --- *)
IF (r_HydraulicMainLinePressure >= r_Alarm07_Threshold_HH) THEN
    r_Alarm07_DebounceTimer_HH := r_Alarm07_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_HH >= 0.030) THEN
        b_Alarm07_Trip_HH := TRUE;
        b_Alarm07_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure < (r_Alarm07_Threshold_HH - r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_HH := 0.0;
    b_Alarm07_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicMainLinePressure >= r_Alarm07_Threshold_H) AND (r_HydraulicMainLinePressure < r_Alarm07_Threshold_HH) THEN
    r_Alarm07_DebounceTimer_H := r_Alarm07_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_H >= 0.050) THEN
        b_Alarm07_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure < (r_Alarm07_Threshold_H - r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_H := 0.0;
    b_Alarm07_Warn_H := FALSE;
END_IF;

IF (r_HydraulicMainLinePressure <= r_Alarm07_Threshold_L) AND (r_HydraulicMainLinePressure > r_Alarm07_Threshold_LL) THEN
    r_Alarm07_DebounceTimer_L := r_Alarm07_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_L >= 0.050) THEN
        b_Alarm07_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure > (r_Alarm07_Threshold_L + r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_L := 0.0;
    b_Alarm07_Warn_L := FALSE;
END_IF;

IF (r_HydraulicMainLinePressure <= r_Alarm07_Threshold_LL) THEN
    r_Alarm07_DebounceTimer_LL := r_Alarm07_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_LL >= 0.030) THEN
        b_Alarm07_Trip_LL := TRUE;
        b_Alarm07_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure > (r_Alarm07_Threshold_LL + r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_LL := 0.0;
    b_Alarm07_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm07_Trip_HH) AND (NOT b_Alarm07_Trip_LL) THEN
    b_Alarm07_Latched := FALSE;
END_IF;

(* --- Alarm 08: Return Line Backpressure [bar] --- *)
IF (r_HydraulicReturnLinePressure >= r_Alarm08_Threshold_HH) THEN
    r_Alarm08_DebounceTimer_HH := r_Alarm08_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_HH >= 0.030) THEN
        b_Alarm08_Trip_HH := TRUE;
        b_Alarm08_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure < (r_Alarm08_Threshold_HH - r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_HH := 0.0;
    b_Alarm08_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicReturnLinePressure >= r_Alarm08_Threshold_H) AND (r_HydraulicReturnLinePressure < r_Alarm08_Threshold_HH) THEN
    r_Alarm08_DebounceTimer_H := r_Alarm08_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_H >= 0.050) THEN
        b_Alarm08_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure < (r_Alarm08_Threshold_H - r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_H := 0.0;
    b_Alarm08_Warn_H := FALSE;
END_IF;

IF (r_HydraulicReturnLinePressure <= r_Alarm08_Threshold_L) AND (r_HydraulicReturnLinePressure > r_Alarm08_Threshold_LL) THEN
    r_Alarm08_DebounceTimer_L := r_Alarm08_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_L >= 0.050) THEN
        b_Alarm08_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure > (r_Alarm08_Threshold_L + r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_L := 0.0;
    b_Alarm08_Warn_L := FALSE;
END_IF;

IF (r_HydraulicReturnLinePressure <= r_Alarm08_Threshold_LL) THEN
    r_Alarm08_DebounceTimer_LL := r_Alarm08_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_LL >= 0.030) THEN
        b_Alarm08_Trip_LL := TRUE;
        b_Alarm08_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure > (r_Alarm08_Threshold_LL + r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_LL := 0.0;
    b_Alarm08_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm08_Trip_HH) AND (NOT b_Alarm08_Trip_LL) THEN
    b_Alarm08_Latched := FALSE;
END_IF;

(* --- Alarm 09: Hydraulic Oil Temperature [deg C] --- *)
IF (r_HydraulicOilTemperature >= r_Alarm09_Threshold_HH) THEN
    r_Alarm09_DebounceTimer_HH := r_Alarm09_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_HH >= 0.030) THEN
        b_Alarm09_Trip_HH := TRUE;
        b_Alarm09_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature < (r_Alarm09_Threshold_HH - r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_HH := 0.0;
    b_Alarm09_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicOilTemperature >= r_Alarm09_Threshold_H) AND (r_HydraulicOilTemperature < r_Alarm09_Threshold_HH) THEN
    r_Alarm09_DebounceTimer_H := r_Alarm09_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_H >= 0.050) THEN
        b_Alarm09_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature < (r_Alarm09_Threshold_H - r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_H := 0.0;
    b_Alarm09_Warn_H := FALSE;
END_IF;

IF (r_HydraulicOilTemperature <= r_Alarm09_Threshold_L) AND (r_HydraulicOilTemperature > r_Alarm09_Threshold_LL) THEN
    r_Alarm09_DebounceTimer_L := r_Alarm09_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_L >= 0.050) THEN
        b_Alarm09_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature > (r_Alarm09_Threshold_L + r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_L := 0.0;
    b_Alarm09_Warn_L := FALSE;
END_IF;

IF (r_HydraulicOilTemperature <= r_Alarm09_Threshold_LL) THEN
    r_Alarm09_DebounceTimer_LL := r_Alarm09_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_LL >= 0.030) THEN
        b_Alarm09_Trip_LL := TRUE;
        b_Alarm09_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature > (r_Alarm09_Threshold_LL + r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_LL := 0.0;
    b_Alarm09_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm09_Trip_HH) AND (NOT b_Alarm09_Trip_LL) THEN
    b_Alarm09_Latched := FALSE;
END_IF;

(* --- Alarm 10: Hydraulic Fluid Level [%] --- *)
IF (r_HydraulicFluidLevelPercent >= r_Alarm10_Threshold_HH) THEN
    r_Alarm10_DebounceTimer_HH := r_Alarm10_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_HH >= 0.030) THEN
        b_Alarm10_Trip_HH := TRUE;
        b_Alarm10_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent < (r_Alarm10_Threshold_HH - r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_HH := 0.0;
    b_Alarm10_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicFluidLevelPercent >= r_Alarm10_Threshold_H) AND (r_HydraulicFluidLevelPercent < r_Alarm10_Threshold_HH) THEN
    r_Alarm10_DebounceTimer_H := r_Alarm10_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_H >= 0.050) THEN
        b_Alarm10_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent < (r_Alarm10_Threshold_H - r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_H := 0.0;
    b_Alarm10_Warn_H := FALSE;
END_IF;

IF (r_HydraulicFluidLevelPercent <= r_Alarm10_Threshold_L) AND (r_HydraulicFluidLevelPercent > r_Alarm10_Threshold_LL) THEN
    r_Alarm10_DebounceTimer_L := r_Alarm10_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_L >= 0.050) THEN
        b_Alarm10_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent > (r_Alarm10_Threshold_L + r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_L := 0.0;
    b_Alarm10_Warn_L := FALSE;
END_IF;

IF (r_HydraulicFluidLevelPercent <= r_Alarm10_Threshold_LL) THEN
    r_Alarm10_DebounceTimer_LL := r_Alarm10_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_LL >= 0.030) THEN
        b_Alarm10_Trip_LL := TRUE;
        b_Alarm10_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent > (r_Alarm10_Threshold_LL + r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_LL := 0.0;
    b_Alarm10_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm10_Trip_HH) AND (NOT b_Alarm10_Trip_LL) THEN
    b_Alarm10_Latched := FALSE;
END_IF;

(* --- Alarm 11: Nitrogen Accumulator Pressure [bar] --- *)
IF (r_NitrogenAccumulatorPrecharge >= r_Alarm11_Threshold_HH) THEN
    r_Alarm11_DebounceTimer_HH := r_Alarm11_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_HH >= 0.030) THEN
        b_Alarm11_Trip_HH := TRUE;
        b_Alarm11_Latched := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge < (r_Alarm11_Threshold_HH - r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_HH := 0.0;
    b_Alarm11_Trip_HH := FALSE;
END_IF;

IF (r_NitrogenAccumulatorPrecharge >= r_Alarm11_Threshold_H) AND (r_NitrogenAccumulatorPrecharge < r_Alarm11_Threshold_HH) THEN
    r_Alarm11_DebounceTimer_H := r_Alarm11_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_H >= 0.050) THEN
        b_Alarm11_Warn_H := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge < (r_Alarm11_Threshold_H - r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_H := 0.0;
    b_Alarm11_Warn_H := FALSE;
END_IF;

IF (r_NitrogenAccumulatorPrecharge <= r_Alarm11_Threshold_L) AND (r_NitrogenAccumulatorPrecharge > r_Alarm11_Threshold_LL) THEN
    r_Alarm11_DebounceTimer_L := r_Alarm11_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_L >= 0.050) THEN
        b_Alarm11_Warn_L := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge > (r_Alarm11_Threshold_L + r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_L := 0.0;
    b_Alarm11_Warn_L := FALSE;
END_IF;

IF (r_NitrogenAccumulatorPrecharge <= r_Alarm11_Threshold_LL) THEN
    r_Alarm11_DebounceTimer_LL := r_Alarm11_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_LL >= 0.030) THEN
        b_Alarm11_Trip_LL := TRUE;
        b_Alarm11_Latched := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge > (r_Alarm11_Threshold_LL + r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_LL := 0.0;
    b_Alarm11_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm11_Trip_HH) AND (NOT b_Alarm11_Trip_LL) THEN
    b_Alarm11_Latched := FALSE;
END_IF;

(* --- Alarm 12: Net Active Cushion Force [kN] --- *)
IF (r_EstimatedCushionTotalForce >= r_Alarm12_Threshold_HH) THEN
    r_Alarm12_DebounceTimer_HH := r_Alarm12_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_HH >= 0.030) THEN
        b_Alarm12_Trip_HH := TRUE;
        b_Alarm12_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce < (r_Alarm12_Threshold_HH - r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_HH := 0.0;
    b_Alarm12_Trip_HH := FALSE;
END_IF;

IF (r_EstimatedCushionTotalForce >= r_Alarm12_Threshold_H) AND (r_EstimatedCushionTotalForce < r_Alarm12_Threshold_HH) THEN
    r_Alarm12_DebounceTimer_H := r_Alarm12_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_H >= 0.050) THEN
        b_Alarm12_Warn_H := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce < (r_Alarm12_Threshold_H - r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_H := 0.0;
    b_Alarm12_Warn_H := FALSE;
END_IF;

IF (r_EstimatedCushionTotalForce <= r_Alarm12_Threshold_L) AND (r_EstimatedCushionTotalForce > r_Alarm12_Threshold_LL) THEN
    r_Alarm12_DebounceTimer_L := r_Alarm12_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_L >= 0.050) THEN
        b_Alarm12_Warn_L := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce > (r_Alarm12_Threshold_L + r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_L := 0.0;
    b_Alarm12_Warn_L := FALSE;
END_IF;

IF (r_EstimatedCushionTotalForce <= r_Alarm12_Threshold_LL) THEN
    r_Alarm12_DebounceTimer_LL := r_Alarm12_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_LL >= 0.030) THEN
        b_Alarm12_Trip_LL := TRUE;
        b_Alarm12_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce > (r_Alarm12_Threshold_LL + r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_LL := 0.0;
    b_Alarm12_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm12_Trip_HH) AND (NOT b_Alarm12_Trip_LL) THEN
    b_Alarm12_Latched := FALSE;
END_IF;

(* --- Alarm 13: Cushion Manifold Pressure [bar] --- *)
IF (r_TMR_Triad2_VotedValue >= r_Alarm13_Threshold_HH) THEN
    r_Alarm13_DebounceTimer_HH := r_Alarm13_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_HH >= 0.030) THEN
        b_Alarm13_Trip_HH := TRUE;
        b_Alarm13_Latched := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue < (r_Alarm13_Threshold_HH - r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_HH := 0.0;
    b_Alarm13_Trip_HH := FALSE;
END_IF;

IF (r_TMR_Triad2_VotedValue >= r_Alarm13_Threshold_H) AND (r_TMR_Triad2_VotedValue < r_Alarm13_Threshold_HH) THEN
    r_Alarm13_DebounceTimer_H := r_Alarm13_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_H >= 0.050) THEN
        b_Alarm13_Warn_H := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue < (r_Alarm13_Threshold_H - r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_H := 0.0;
    b_Alarm13_Warn_H := FALSE;
END_IF;

IF (r_TMR_Triad2_VotedValue <= r_Alarm13_Threshold_L) AND (r_TMR_Triad2_VotedValue > r_Alarm13_Threshold_LL) THEN
    r_Alarm13_DebounceTimer_L := r_Alarm13_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_L >= 0.050) THEN
        b_Alarm13_Warn_L := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue > (r_Alarm13_Threshold_L + r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_L := 0.0;
    b_Alarm13_Warn_L := FALSE;
END_IF;

IF (r_TMR_Triad2_VotedValue <= r_Alarm13_Threshold_LL) THEN
    r_Alarm13_DebounceTimer_LL := r_Alarm13_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_LL >= 0.030) THEN
        b_Alarm13_Trip_LL := TRUE;
        b_Alarm13_Latched := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue > (r_Alarm13_Threshold_LL + r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_LL := 0.0;
    b_Alarm13_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm13_Trip_HH) AND (NOT b_Alarm13_Trip_LL) THEN
    b_Alarm13_Latched := FALSE;
END_IF;

(* --- Alarm 14: Slide Roll Tilt Angle [mm/m] --- *)
IF (r_SlideTiltAngle_Roll_X >= r_Alarm14_Threshold_HH) THEN
    r_Alarm14_DebounceTimer_HH := r_Alarm14_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_HH >= 0.030) THEN
        b_Alarm14_Trip_HH := TRUE;
        b_Alarm14_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X < (r_Alarm14_Threshold_HH - r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_HH := 0.0;
    b_Alarm14_Trip_HH := FALSE;
END_IF;

IF (r_SlideTiltAngle_Roll_X >= r_Alarm14_Threshold_H) AND (r_SlideTiltAngle_Roll_X < r_Alarm14_Threshold_HH) THEN
    r_Alarm14_DebounceTimer_H := r_Alarm14_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_H >= 0.050) THEN
        b_Alarm14_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X < (r_Alarm14_Threshold_H - r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_H := 0.0;
    b_Alarm14_Warn_H := FALSE;
END_IF;

IF (r_SlideTiltAngle_Roll_X <= r_Alarm14_Threshold_L) AND (r_SlideTiltAngle_Roll_X > r_Alarm14_Threshold_LL) THEN
    r_Alarm14_DebounceTimer_L := r_Alarm14_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_L >= 0.050) THEN
        b_Alarm14_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X > (r_Alarm14_Threshold_L + r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_L := 0.0;
    b_Alarm14_Warn_L := FALSE;
END_IF;

IF (r_SlideTiltAngle_Roll_X <= r_Alarm14_Threshold_LL) THEN
    r_Alarm14_DebounceTimer_LL := r_Alarm14_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_LL >= 0.030) THEN
        b_Alarm14_Trip_LL := TRUE;
        b_Alarm14_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X > (r_Alarm14_Threshold_LL + r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_LL := 0.0;
    b_Alarm14_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm14_Trip_HH) AND (NOT b_Alarm14_Trip_LL) THEN
    b_Alarm14_Latched := FALSE;
END_IF;

(* --- Alarm 15: Slide Pitch Tilt Angle [mm/m] --- *)
IF (r_SlideTiltAngle_Pitch_Y >= r_Alarm15_Threshold_HH) THEN
    r_Alarm15_DebounceTimer_HH := r_Alarm15_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_HH >= 0.030) THEN
        b_Alarm15_Trip_HH := TRUE;
        b_Alarm15_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y < (r_Alarm15_Threshold_HH - r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_HH := 0.0;
    b_Alarm15_Trip_HH := FALSE;
END_IF;

IF (r_SlideTiltAngle_Pitch_Y >= r_Alarm15_Threshold_H) AND (r_SlideTiltAngle_Pitch_Y < r_Alarm15_Threshold_HH) THEN
    r_Alarm15_DebounceTimer_H := r_Alarm15_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_H >= 0.050) THEN
        b_Alarm15_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y < (r_Alarm15_Threshold_H - r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_H := 0.0;
    b_Alarm15_Warn_H := FALSE;
END_IF;

IF (r_SlideTiltAngle_Pitch_Y <= r_Alarm15_Threshold_L) AND (r_SlideTiltAngle_Pitch_Y > r_Alarm15_Threshold_LL) THEN
    r_Alarm15_DebounceTimer_L := r_Alarm15_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_L >= 0.050) THEN
        b_Alarm15_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y > (r_Alarm15_Threshold_L + r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_L := 0.0;
    b_Alarm15_Warn_L := FALSE;
END_IF;

IF (r_SlideTiltAngle_Pitch_Y <= r_Alarm15_Threshold_LL) THEN
    r_Alarm15_DebounceTimer_LL := r_Alarm15_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_LL >= 0.030) THEN
        b_Alarm15_Trip_LL := TRUE;
        b_Alarm15_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y > (r_Alarm15_Threshold_LL + r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_LL := 0.0;
    b_Alarm15_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm15_Trip_HH) AND (NOT b_Alarm15_Trip_LL) THEN
    b_Alarm15_Latched := FALSE;
END_IF;

(* --- Alarm 16: Slide Parallelism Angle [arcsec] --- *)
IF (r_EstimatedSlideParallelismAngle >= r_Alarm16_Threshold_HH) THEN
    r_Alarm16_DebounceTimer_HH := r_Alarm16_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_HH >= 0.030) THEN
        b_Alarm16_Trip_HH := TRUE;
        b_Alarm16_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle < (r_Alarm16_Threshold_HH - r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_HH := 0.0;
    b_Alarm16_Trip_HH := FALSE;
END_IF;

IF (r_EstimatedSlideParallelismAngle >= r_Alarm16_Threshold_H) AND (r_EstimatedSlideParallelismAngle < r_Alarm16_Threshold_HH) THEN
    r_Alarm16_DebounceTimer_H := r_Alarm16_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_H >= 0.050) THEN
        b_Alarm16_Warn_H := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle < (r_Alarm16_Threshold_H - r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_H := 0.0;
    b_Alarm16_Warn_H := FALSE;
END_IF;

IF (r_EstimatedSlideParallelismAngle <= r_Alarm16_Threshold_L) AND (r_EstimatedSlideParallelismAngle > r_Alarm16_Threshold_LL) THEN
    r_Alarm16_DebounceTimer_L := r_Alarm16_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_L >= 0.050) THEN
        b_Alarm16_Warn_L := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle > (r_Alarm16_Threshold_L + r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_L := 0.0;
    b_Alarm16_Warn_L := FALSE;
END_IF;

IF (r_EstimatedSlideParallelismAngle <= r_Alarm16_Threshold_LL) THEN
    r_Alarm16_DebounceTimer_LL := r_Alarm16_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_LL >= 0.030) THEN
        b_Alarm16_Trip_LL := TRUE;
        b_Alarm16_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle > (r_Alarm16_Threshold_LL + r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_LL := 0.0;
    b_Alarm16_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm16_Trip_HH) AND (NOT b_Alarm16_Trip_LL) THEN
    b_Alarm16_Latched := FALSE;
END_IF;

(* --- Alarm Priority Escalation to Emergency Shutdown --- *)
IF (b_Alarm01_Trip_HH OR b_Alarm02_Trip_HH OR b_Alarm03_Trip_HH OR b_Alarm04_Trip_HH OR b_Alarm05_Trip_HH OR b_Alarm06_Trip_HH OR b_Alarm07_Trip_HH OR b_Alarm11_Trip_HH OR b_Alarm13_Trip_HH) THEN
    b_EmergencyAbortActive := TRUE;
END_IF;

(* --- Bit-Packed Alarm Words Construction --- *)
dw_ISA182_ActiveAlarmWord1 := 16#00000000;
IF b_Alarm01_Trip_HH OR b_Alarm01_Warn_H OR b_Alarm01_Warn_L OR b_Alarm01_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 0);
END_IF;
IF b_Alarm02_Trip_HH OR b_Alarm02_Warn_H OR b_Alarm02_Warn_L OR b_Alarm02_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 1);
END_IF;
IF b_Alarm03_Trip_HH OR b_Alarm03_Warn_H OR b_Alarm03_Warn_L OR b_Alarm03_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 2);
END_IF;
IF b_Alarm04_Trip_HH OR b_Alarm04_Warn_H OR b_Alarm04_Warn_L OR b_Alarm04_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 3);
END_IF;
IF b_Alarm05_Trip_HH OR b_Alarm05_Warn_H OR b_Alarm05_Warn_L OR b_Alarm05_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 4);
END_IF;
IF b_Alarm06_Trip_HH OR b_Alarm06_Warn_H OR b_Alarm06_Warn_L OR b_Alarm06_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 5);
END_IF;
IF b_Alarm07_Trip_HH OR b_Alarm07_Warn_H OR b_Alarm07_Warn_L OR b_Alarm07_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 6);
END_IF;
IF b_Alarm08_Trip_HH OR b_Alarm08_Warn_H OR b_Alarm08_Warn_L OR b_Alarm08_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 7);
END_IF;
IF b_Alarm09_Trip_HH OR b_Alarm09_Warn_H OR b_Alarm09_Warn_L OR b_Alarm09_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 8);
END_IF;
IF b_Alarm10_Trip_HH OR b_Alarm10_Warn_H OR b_Alarm10_Warn_L OR b_Alarm10_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 9);
END_IF;
IF b_Alarm11_Trip_HH OR b_Alarm11_Warn_H OR b_Alarm11_Warn_L OR b_Alarm11_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 10);
END_IF;
IF b_Alarm12_Trip_HH OR b_Alarm12_Warn_H OR b_Alarm12_Warn_L OR b_Alarm12_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 11);
END_IF;
IF b_Alarm13_Trip_HH OR b_Alarm13_Warn_H OR b_Alarm13_Warn_L OR b_Alarm13_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 12);
END_IF;
IF b_Alarm14_Trip_HH OR b_Alarm14_Warn_H OR b_Alarm14_Warn_L OR b_Alarm14_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 13);
END_IF;
IF b_Alarm15_Trip_HH OR b_Alarm15_Warn_H OR b_Alarm15_Warn_L OR b_Alarm15_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 14);
END_IF;
IF b_Alarm16_Trip_HH OR b_Alarm16_Warn_H OR b_Alarm16_Warn_L OR b_Alarm16_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 15);
END_IF;

dw_ISA182_ActiveAlarmWord2 := 16#00000000;
IF (b_TonnageEnvelopeExceeded) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000001; END_IF;
IF (b_FastReliefLatched) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000002; END_IF;
IF (b_TransferInterferenceViolationRisk) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000004; END_IF;
IF (b_TransferEmergencyAbortLatched) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000008; END_IF;
IF (b_EmergencyAbortActive) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000010; END_IF;
IF (b_RamDropDetectionFault) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000020; END_IF;

(* ============================================================================================== *)
(* PHASE 8: ROLLING 50-STROKE STATISTICAL PROCESS CONTROL (SPC Cp/Cpk) & 32-BIT TELEMETRY        *)
(* Explicit Circular Buffer Indexing, Sample Variance, Newton-Raphson Sqrt, and Modbus/OPC-UA   *)
(* Bit-Packed Diagnostics Registers.                                                             *)
(* ============================================================================================== *)

(* --- 8.1 Rolling Circular Buffer Logging on Stroke Completion --- *)
IF (r_PressCrankVirtualAngle >= 358.0) AND (r_CycleTimerCurrentStroke > 0.80) THEN
    di_SPC_BufferHeadIndex := di_SPC_BufferHeadIndex + 1;
    IF di_SPC_BufferHeadIndex > 50 THEN di_SPC_BufferHeadIndex := 1; END_IF;
    di_SPC_TotalStrokesLogged := di_SPC_TotalStrokesLogged + 1;

    r_SPC_Buffer_PeakTonnage[di_SPC_BufferHeadIndex] := r_EstimatedPressTotalTonnage;
    r_SPC_Buffer_CushionForce[di_SPC_BufferHeadIndex] := r_EstimatedCushionTotalForce;
    r_SPC_Buffer_SlideTilt[di_SPC_BufferHeadIndex] := r_SlideTiltAngle_Magnitude;
    r_SPC_Buffer_TransferClearance[di_SPC_BufferHeadIndex] := r_EstimatedTransferClearanceMargin;
END_IF;

(* --- 8.2 Peak Stamping Tonnage Statistical Capability Calculation --- *)
r_SPC_Accumulator_Sum := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_SPC_Accumulator_Sum := r_SPC_Accumulator_Sum + r_SPC_Buffer_PeakTonnage[di_LoopIndex_i];
END_FOR;
r_SPC_PeakTonnage_Mean := r_SPC_Accumulator_Sum * 0.020; (* Mean = Sum / 50 *)

r_SPC_Accumulator_SumSquares := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_TempScalar_A := r_SPC_Buffer_PeakTonnage[di_LoopIndex_i] - r_SPC_PeakTonnage_Mean;
    r_SPC_Accumulator_SumSquares := r_SPC_Accumulator_SumSquares + (r_TempScalar_A * r_TempScalar_A);
END_FOR;
r_SPC_VarianceCalculated := r_SPC_Accumulator_SumSquares / 49.0; (* Bessel unbiased sample variance *)

(* Newton-Raphson 5-Step Sqrt for Peak Tonnage Standard Deviation *)
IF r_SPC_VarianceCalculated > 0.001 THEN
    r_SPC_NewtonRaphson_SqrtEstimate := r_SPC_VarianceCalculated * 0.50;
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_PeakTonnage_StdDev := r_SPC_NewtonRaphson_SqrtEstimate;
ELSE
    r_SPC_PeakTonnage_StdDev := 0.001;
END_IF;

(* Peak Tonnage Cpk Computation *)
r_TempScalar_B := (r_SPC_PeakTonnage_USL - r_SPC_PeakTonnage_Mean) / (3.0 * r_SPC_PeakTonnage_StdDev); (* Cpu *)
r_TempScalar_C := (r_SPC_PeakTonnage_Mean - r_SPC_PeakTonnage_LSL) / (3.0 * r_SPC_PeakTonnage_StdDev); (* Cpl *)
IF r_TempScalar_B < r_TempScalar_C THEN
    r_SPC_PeakTonnage_Cpk := r_TempScalar_B;
ELSE
    r_SPC_PeakTonnage_Cpk := r_TempScalar_C;
END_IF;

(* --- 8.3 Active Cushion Blankholder Force Statistical Capability Calculation --- *)
r_SPC_Accumulator_Sum := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_SPC_Accumulator_Sum := r_SPC_Accumulator_Sum + r_SPC_Buffer_CushionForce[di_LoopIndex_i];
END_FOR;
r_SPC_CushionForce_Mean := r_SPC_Accumulator_Sum * 0.020;

r_SPC_Accumulator_SumSquares := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_TempScalar_A := r_SPC_Buffer_CushionForce[di_LoopIndex_i] - r_SPC_CushionForce_Mean;
    r_SPC_Accumulator_SumSquares := r_SPC_Accumulator_SumSquares + (r_TempScalar_A * r_TempScalar_A);
END_FOR;
r_SPC_VarianceCalculated := r_SPC_Accumulator_SumSquares / 49.0;

(* Newton-Raphson 5-Step Sqrt for Cushion Force Standard Deviation *)
IF r_SPC_VarianceCalculated > 0.001 THEN
    r_SPC_NewtonRaphson_SqrtEstimate := r_SPC_VarianceCalculated * 0.50;
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_CushionForce_StdDev := r_SPC_NewtonRaphson_SqrtEstimate;
ELSE
    r_SPC_CushionForce_StdDev := 0.001;
END_IF;

(* Cushion Force Cpk Computation *)
r_TempScalar_B := (r_SPC_CushionForce_USL - r_SPC_CushionForce_Mean) / (3.0 * r_SPC_CushionForce_StdDev);
r_TempScalar_C := (r_SPC_CushionForce_Mean - r_SPC_CushionForce_LSL) / (3.0 * r_SPC_CushionForce_StdDev);
IF r_TempScalar_B < r_TempScalar_C THEN
    r_SPC_CushionForce_Cpk := r_TempScalar_B;
ELSE
    r_SPC_CushionForce_Cpk := r_TempScalar_C;
END_IF;

(* --- 8.4 Worst-Case Slide Tilt Peak Observed over Rolling 50 Strokes --- *)
r_SPC_SlideTilt_MaxObserved := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    IF r_SPC_Buffer_SlideTilt[di_LoopIndex_i] > r_SPC_SlideTilt_MaxObserved THEN
        r_SPC_SlideTilt_MaxObserved := r_SPC_Buffer_SlideTilt[di_LoopIndex_i];
    END_IF;
END_FOR;

(* --- 8.5 32-Bit Bit-Packed Industrial Telemetry & Status Words --- *)
dw_PressTelemetryStatusWord1 := 16#00000000;
IF b_SystemEnable THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000001; END_IF;
IF b_PressInProductionCycle THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000002; END_IF;
IF b_PressAtTopDeadCenter THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000004; END_IF;
IF b_PressAtBottomDeadCenter THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000008; END_IF;
IF b_TransferFeederInSynchrony THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000010; END_IF;
IF b_DieCushionPreAccelerationActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000020; END_IF;
IF b_TonnageEnvelopeExceeded THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000040; END_IF;
IF b_FastReliefLatched THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000080; END_IF;
IF b_FastDecompressionReliefOpen THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000100; END_IF;
IF b_SafetyRamLockReleaseCommand THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000200; END_IF;
IF b_SafetyHydraulicDumpActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000400; END_IF;
IF b_DualChannelEStopHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000800; END_IF;
IF b_DualChannelCurtainHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00001000; END_IF;
IF b_DualChannelGateHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00002000; END_IF;
IF b_SafetyMutingActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00004000; END_IF;
IF b_RamDropDetectionFault THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00008000; END_IF;
IF b_TransferInterferenceViolationRisk THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00010000; END_IF;
IF b_TransferEmergencyAbortLatched THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00020000; END_IF;
IF b_EmergencyAbortActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00040000; END_IF;
IF b_ColdStartInitialized THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00080000; END_IF;
(* PackML State Packed into Bits 20..27 *)
dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(di_PackML_CurrentState AND 16#FF), 20);

dw_PressTelemetryStatusWord2 := 16#00000000;
IF b_TransferPartPresent_Station1 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000001; END_IF;
IF b_TransferPartPresent_Station2 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000002; END_IF;
IF b_TransferPartPresent_Station3 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000004; END_IF;
IF b_TransferPartPresent_Station4 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000008; END_IF;
IF b_TransferPartPresent_Station5 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000010; END_IF;
IF b_TransferInterferenceZoneClear THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000020; END_IF;
IF b_FilterDifferentialPressureHigh THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000040; END_IF;
IF b_CoolingWaterFlowOk THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000080; END_IF;

dw_SafetyInterlockDiagnosticWord := 16#00000000;
IF (NOT b_DualChannelEStopHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000001; END_IF;
IF (NOT b_DualChannelCurtainHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000002; END_IF;
IF (NOT b_DualChannelGateHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000004; END_IF;
IF b_RamDropDetectionFault THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000008; END_IF;
IF b_RamMechanicalLatchLocked THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000010; END_IF;

dw_SensorTMR_DiscrepancyWord := 16#00000000;
IF b_TMR_Triad1_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 0); END_IF;
IF b_TMR_Triad1_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 1); END_IF;
IF b_TMR_Triad1_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 2); END_IF;
IF (di_TMR_Triad1_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 3); END_IF;
IF b_TMR_Triad2_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 4); END_IF;
IF b_TMR_Triad2_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 5); END_IF;
IF b_TMR_Triad2_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 6); END_IF;
IF (di_TMR_Triad2_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 7); END_IF;
IF b_TMR_Triad3_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 8); END_IF;
IF b_TMR_Triad3_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 9); END_IF;
IF b_TMR_Triad3_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 10); END_IF;
IF (di_TMR_Triad3_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 11); END_IF;
IF b_TMR_Triad4_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 12); END_IF;
IF b_TMR_Triad4_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 13); END_IF;
IF b_TMR_Triad4_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 14); END_IF;
IF (di_TMR_Triad4_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 15); END_IF;

END_FUNCTION_BLOCK
