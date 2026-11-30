# scratch/generate_st_code.py
import sys
import os
import json
import uuid

def generate_code():
    parts = []

    # -------------------------------------------------------------------------
    # HEADER AND SPECIFICATION
    # -------------------------------------------------------------------------
    header = """FUNCTION_BLOCK FB_Mechanical_HeavyPress_ServoDieCushion_TonnageSync
(*
====================================================================================================
LUMINA CYBER-PHYSICAL SYSTEMS & ADVANCED INDUSTRIAL AUTOMATION RESEARCH ARCHITECTURE
PROGRAMMABLE LOGIC CONTROLLER SYNTHETIC CORPUS — HIGH INTEGRITY INDUSTRIAL STAMPING
----------------------------------------------------------------------------------------------------
SECTOR          : Mechanical Engineering & Heavy Machinery
DOMAIN          : 2,500-Metric-Ton (25,000 kN) Automotive Body-in-White Servo-Mechanical Stamping Press
APPLICATION     : Dynamic 4-Cylinder Hydraulic Die Cushion & Real-Time Eccentric Load Balancing
SYSTEM PLATFORM : Siemens Simatic S7-1500F / S120 Motion Control / Moog D661 High-Response Servovalves
COMPLIANCE      : IEC 61131-3 3rd Ed., ISO 13849-1 Cat 4 / PL e, ANSI B11.1, ISA-18.2, PackML (ISA-TR88)
====================================================================================================
SYSTEM ARCHITECTURAL DESCRIPTION:
This Function Block executes high-performance cyber-physical control for a 2,500-ton servo press
forming Class-A surface automotive structural sheet metal components (e.g., deep-drawn SUV side
aprons, floor side members, and door ring reinforcements). During high-speed drawing, asymmetric blank
geometry and differential metal draw-in induce severe off-center eccentric loading. Unchecked eccentric
forces cause severe slide angular tilt (pitch and roll), leading to die binding, galling, sheet metal
wrinkling/tearing, and structural fatigue on upright tie rods.

This controller integrates:
1. Triple Modular Redundant (2oo3) TMR Sensor Voting with 50 ms discrepancy timers across:
   - Front-Left (FL) Cushion Hydraulic Cylinder Pressure (Transducers A, B, C)
   - Front-Right (FR) Cushion Hydraulic Cylinder Pressure (Transducers A, B, C)
   - Rear-Left (RL) Cushion Hydraulic Cylinder Pressure (Transducers A, B, C)
   - Rear-Right (RR) Cushion Hydraulic Cylinder Pressure (Transducers A, B, C)
   - Press Upright Main Tonnage Load Cells (Transducers A, B, C)
   - Discrepancy accumulation, bumpless sensor isolation, and safe degraded dual-channel operation.

2. First-Principles Cyber-Physical Discrete State-Space Model:
   - 4x4 state-space matrices A, B, C, D modeling hydraulic compressibility (bulk modulus beta = 1.6 GPa),
     manifold transmission acoustic delay, and cylinder-to-bed structural elasticity.
   - Real-time estimation of states x[k+1] = A * x[k] + B * u[k] and output mappings y[k] = C * x[k] + D * u[k].
   - Dynamic eccentric load tilt angle observer computing pitch (theta_pitch) and roll (theta_roll)
     angular moments in milliradians [mrad] based on multi-axis moment arm kinematics.
   - Pressure-dependent effective bulk modulus beta_eff(P) modeling fluid aeration effects.
   - Chamber volume kinematics V_i(s) accounting for dynamic stroke variation.
   - First-principles valve orifice fluid dynamics and upright tie rod stress-strain monitoring.

3. Receding-Horizon Model Predictive Control (MPC) with Projected Gradient Descent (PGD):
   - 10-step prediction horizon (N=10) optimizing 4-channel servo valve spool flow commands.
   - Cost function minimizing tracking error J_state, actuator effort J_act, and valve slew rate J_slew.
   - 3-pass Projected Gradient Descent (PGD) with physical valve saturation [0..100%] and slew rate limits.
   - Dynamic feedforward eccentric tilt counter-torque decoupling.

4. 14-Stage PackML Deterministic Finite State Machine:
   - State 10 : STATE_TDC_HOLD                 - Press Slide stationary at Top Dead Center (0 deg crank angle)
   - State 12 : STATE_SAFETY_INTERLOCK_VERIFY  - Verification of light curtains, die blocks, accumulator pressure
   - State 15 : STATE_PRE_ACCELERATION_SYNC    - Downward dynamic pre-acceleration of cushion prior to punch impact
   - State 20 : STATE_RAPID_APPROACH           - High-speed 5th-order jerk-limited slide descent (up to 400 mm/s)
   - State 25 : STATE_DIE_ENGAGEMENT_TOUCH     - Soft-touch impact velocity matching (< 15 mm/s relative velocity)
   - State 30 : STATE_TONNAGE_FORMING          - Deep drawing with real-time eccentric tilt balancing (up to 25,000 kN)
   - State 35 : STATE_BDC_BOTTOM_DEAD_CENTER   - Coining dwell at Bottom Dead Center (180 deg crank angle)
   - State 40 : STATE_DECOMPRESSION_RELIEF     - Controlled 4-cylinder decompression from 280 bar to 15 bar in 25 ms
   - State 45 : STATE_CUSHION_HOLD_POSITION    - Locking cushion at bottom dead travel during initial slide ascent
   - State 50 : STATE_CONTROLLED_STRIP         - Controlled cushion ascent stripping drawn part from lower binder ring
   - State 55 : STATE_PART_LIFT_EJECTION       - Auxiliary ejector pin extension presenting part to transfer robot
   - State 60 : STATE_RETURN_ASCENT            - Rapid slide return stroke accelerating upward to TDC
   - State 65 : STATE_CYCLE_DECELERATION_STOP  - Regenerative servo deceleration smoothly halting slide at TDC
   - State 99 : STATE_EMERGENCY_FAULT_HOLD     - Safety lock de-energizing proportional valves and locking drop-gates

5. ISA-18.2 Multi-Tiered Alarm Hierarchy & 32-Bit Bit-Packed Words:
   - High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations with deadband hysteresis (5.0 bar / 20.0 kN).
   - Bit-packed status, alarm, and TMR discrepancy words for deterministic Profinet/EtherCAT SCADA polling.
====================================================================================================
*)"""
    parts.append(header)

    # -------------------------------------------------------------------------
    # VAR_INPUT
    # -------------------------------------------------------------------------
    var_input = """VAR_INPUT
    (* Master Execution and Automation Interlocks *)
    bEnable                             : BOOL;     (* Master Function Block execution enable [bool] *)
    bSafetyGateClosed                   : BOOL;     (* Perimeter safety enclosure interlock healthy [bool] *)
    bEmergencyStopOk                    : BOOL;     (* Dual-channel hardware E-stop circuit healthy [bool] *)
    bAutoCycleStart                     : BOOL;     (* Continuous automated production cycle trigger [bool] *)
    bCycleStepAck                       : BOOL;     (* Operator manual step acknowledge pulse [bool] *)
    bManualJogForward                   : BOOL;     (* Manual mode slide downward crawl command [bool] *)
    bManualJogReverse                   : BOOL;     (* Manual mode slide upward crawl command [bool] *)
    bResetAlarms                        : BOOL;     (* Master fault reset and alarm unlatch command [bool] *)

    (* Main Servo-Mechanical Press Kinematics Feedback *)
    rSlidePosition_Actual_mm            : LREAL;    (* Absolute linear position of press slide [mm] *)
    rSlideVelocity_Actual_mms           : LREAL;    (* Instantaneous linear velocity of press slide [mm/s] *)
    rEccentricCrankAngle_Deg            : LREAL;    (* Main eccentric bull gear resolver angle [deg] *)
    rEccentricCrankSpeed_RPM            : LREAL;    (* Main eccentric bull gear rotational speed [rpm] *)
    rMainServoMotor_Torque_Nm           : LREAL;    (* Summed torque output from twin S120 servo motors [Nm] *)
    rMainServoMotor_Power_kW            : LREAL;    (* Active electrical drive power consumption [kW] *)

    (* Front-Left (FL) Cushion Cylinder Redundant Pressure Transducers [bar] *)
    rCushionCyl_FL_Press_TransA_Bar     : LREAL;    (* FL cushion cylinder pressure sensor Channel A [bar] *)
    rCushionCyl_FL_Press_TransB_Bar     : LREAL;    (* FL cushion cylinder pressure sensor Channel B [bar] *)
    rCushionCyl_FL_Press_TransC_Bar     : LREAL;    (* FL cushion cylinder pressure sensor Channel C [bar] *)

    (* Front-Right (FR) Cushion Cylinder Redundant Pressure Transducers [bar] *)
    rCushionCyl_FR_Press_TransA_Bar     : LREAL;    (* FR cushion cylinder pressure sensor Channel A [bar] *)
    rCushionCyl_FR_Press_TransB_Bar     : LREAL;    (* FR cushion cylinder pressure sensor Channel B [bar] *)
    rCushionCyl_FR_Press_TransC_Bar     : LREAL;    (* FR cushion cylinder pressure sensor Channel C [bar] *)

    (* Rear-Left (RL) Cushion Cylinder Redundant Pressure Transducers [bar] *)
    rCushionCyl_RL_Press_TransA_Bar     : LREAL;    (* RL cushion cylinder pressure sensor Channel A [bar] *)
    rCushionCyl_RL_Press_TransB_Bar     : LREAL;    (* RL cushion cylinder pressure sensor Channel B [bar] *)
    rCushionCyl_RL_Press_TransC_Bar     : LREAL;    (* RL cushion cylinder pressure sensor Channel C [bar] *)

    (* Rear-Right (RR) Cushion Cylinder Redundant Pressure Transducers [bar] *)
    rCushionCyl_RR_Press_TransA_Bar     : LREAL;    (* RR cushion cylinder pressure sensor Channel A [bar] *)
    rCushionCyl_RR_Press_TransB_Bar     : LREAL;    (* RR cushion cylinder pressure sensor Channel B [bar] *)
    rCushionCyl_RR_Press_TransC_Bar     : LREAL;    (* RR cushion cylinder pressure sensor Channel C [bar] *)

    (* Die Cushion 4-Corner Absolute Linear Encoders [mm] *)
    rCushionPos_FL_mm                   : LREAL;    (* FL cylinder piston position encoder [mm] *)
    rCushionPos_FR_mm                   : LREAL;    (* FR cylinder piston position encoder [mm] *)
    rCushionPos_RL_mm                   : LREAL;    (* RL cylinder piston position encoder [mm] *)
    rCushionPos_RR_mm                   : LREAL;    (* RR cylinder piston position encoder [mm] *)

    (* Main Upright Column Strain Gauge Tonnage Transducers [kN] *)
    rMainSlideTonnage_StrainA_kN        : LREAL;    (* Upright column piezoelectric strain sensor Channel A [kN] *)
    rMainSlideTonnage_StrainB_kN        : LREAL;    (* Upright column piezoelectric strain sensor Channel B [kN] *)
    rMainSlideTonnage_StrainC_kN        : LREAL;    (* Upright column piezoelectric strain sensor Channel C [kN] *)

    (* Recipe Setpoints and Calibration Parameters *)
    rTargetBlankHolderForce_kN          : LREAL;    (* Programmed aggregate blank holder holding force setpoint [kN] *)
    rCushionPreAccelerationTravel_mm    : LREAL;    (* Cushion downward pre-stroke distance before impact [mm] *)
    rDieProtection_LaserDistance_mm     : LREAL;    (* In-die laser sensor part nesting seating height [mm] *)
    rHydraulicSupplyPressure_bar        : LREAL;    (* Main hydraulic accumulator line supply pressure [bar] *)
    rHydraulicOilTemp_DegC              : LREAL;    (* Hydraulic reservoir bulk fluid temperature [deg C] *)
    tScanCycleTime_ms                   : TIME;     (* Deterministic PLC task scan interval [ms] *)
END_VAR"""
    parts.append(var_input)

    # -------------------------------------------------------------------------
    # VAR_OUTPUT
    # -------------------------------------------------------------------------
    var_output = """VAR_OUTPUT
    (* Operational State and Safety Status *)
    bReadyForCycle                      : BOOL;     (* Press and cushion interlocks satisfied and ready to cycle [bool] *)
    bCycleActive                        : BOOL;     (* Stamping press automatic cycle actively executing [bool] *)
    bStrokeCompleted                    : BOOL;     (* Individual press stamping stroke successfully finished [bool] *)
    bEmergencyStopTriggered             : BOOL;     (* Emergency stop safety circuit asserted by controller [bool] *)
    iPressFSM_State                     : INT;      (* Active PackML press machine state integer identifier [enum] *)

    (* Actuator Command Interfaces *)
    rSlideVelocitySetpoint_pct          : LREAL;    (* Velocity speed reference to main S120 servo drives [%] *)
    rSlideBrakeCommand_pct              : LREAL;    (* Proportional hydraulic holding brake command [%] *)
    rServoValveCmd_FL_pct               : LREAL;    (* Moog servo valve flow command for Front-Left cylinder [%] *)
    rServoValveCmd_FR_pct               : LREAL;    (* Moog servo valve flow command for Front-Right cylinder [%] *)
    rServoValveCmd_RL_pct               : LREAL;    (* Moog servo valve flow command for Rear-Left cylinder [%] *)
    rServoValveCmd_RR_pct               : LREAL;    (* Moog servo valve flow command for Rear-Right cylinder [%] *)

    (* Cyber-Physical Observation and Tonnage Telemetry *)
    rTotalVotedTonnage_kN               : LREAL;    (* 2oo3 TMR validated instantaneous main slide tonnage [kN] *)
    rEccentricTilt_Pitch_mrad           : LREAL;    (* Observed front-to-back bed pitch angular tilt [mrad] *)
    rEccentricTilt_Roll_mrad            : LREAL;    (* Observed left-to-right bed roll angular tilt [mrad] *)
    rInstantaneousCushionForce_kN       : LREAL;    (* Summed dynamic holding force across all 4 cushion cylinders [kN] *)
    rCushionMeanDisplacement_mm         : LREAL;    (* Average vertical position across 4 cushion cylinders [mm] *)

    (* Structural Mechanics and Hydraulic Telemetry *)
    rTieRodMeanStress_MPa               : LREAL;    (* Instantaneous tie rod tensile stress telemetry [MPa] *)
    rTieRodMaxElongation_mm             : LREAL;    (* Instantaneous mechanical tie rod column stretch [mm] *)
    rTotalThrottlePower_kW              : LREAL;    (* Total hydraulic heat generation rate [kW] *)
    rCushionCockLevelPitch_mm           : LREAL;    (* 4-corner cushion physical pitch cocking error [mm] *)
    rCushionCockLevelRoll_mm            : LREAL;    (* 4-corner cushion physical roll cocking error [mm] *)

    (* Packed Diagnostics and ISA-18.2 Alarms *)
    dwStatusWord                        : DWORD;    (* 32-bit packed binary operational status word [hex] *)
    dwAlarmWord_HH                      : DWORD;    (* 32-bit packed critical High-High trip alarm word [hex] *)
    dwAlarmWord_H                       : DWORD;    (* 32-bit packed warning High trip alarm word [hex] *)
    dwAlarmWord_L                       : DWORD;    (* 32-bit packed warning Low trip alarm word [hex] *)
    dwAlarmWord_LL                      : DWORD;    (* 32-bit packed critical Low-Low trip alarm word [hex] *)
    dwTMR_DiscrepancyWord               : DWORD;    (* 32-bit packed TMR sensor voting discrepancy status word [hex] *)
END_VAR"""
    parts.append(var_output)

    # -------------------------------------------------------------------------
    # VAR
    # -------------------------------------------------------------------------
    var_internal = """VAR
    (* Discrete State-Space Model 4x4 Matrices (A: 4x4, B: 4x4, C: 4x4, D: 4x4) *)
    A_Matrix                            : ARRAY[0..3, 0..3] OF LREAL; (* State transition matrix [4x4] *)
    B_Matrix                            : ARRAY[0..3, 0..3] OF LREAL; (* Control input coupling matrix [4x4] *)
    C_Matrix                            : ARRAY[0..3, 0..3] OF LREAL; (* Output measurement matrix [4x4] *)
    D_Matrix                            : ARRAY[0..3, 0..3] OF LREAL; (* Direct feedthrough matrix [4x4] *)

    (* State and Input Vectors *)
    x_State                             : ARRAY[0..3] OF LREAL; (* Current state: [P_FL, P_FR, P_RL, P_RR] [bar] *)
    x_State_Next                        : ARRAY[0..3] OF LREAL; (* Propagated next state vector x[k+1] [bar] *)
    u_Input                             : ARRAY[0..3] OF LREAL; (* Current control vector: [u_FL, u_FR, u_RL, u_RR] [%] *)
    y_Output                            : ARRAY[0..3] OF LREAL; (* System output: [F_tot, M_pitch, M_roll, M_twist] *)

    (* Receding-Horizon Model Predictive Control (MPC) Arrays and Parameters *)
    N_HORIZON                           : INT := 10; (* MPC Prediction Horizon Steps (N >= 10) *)
    MAX_PGD_ITER                        : INT := 3;  (* Number of Projected Gradient Descent optimization passes *)
    rStepSize_Alpha                     : LREAL := 0.045; (* Gradient descent learning rate parameter *)
    rMaxValveSlew_pct_per_ms            : LREAL := 2.50;  (* Maximum permissible valve spool slew rate [%/ms] *)

    Q_Weight                            : ARRAY[0..3] OF LREAL; (* State tracking error penalty diagonal weights *)
    R_Weight                            : ARRAY[0..3] OF LREAL; (* Actuator control effort penalty diagonal weights *)
    P_Terminal                          : ARRAY[0..3] OF LREAL; (* Terminal state penalty diagonal weights *)
    S_RateWeight                        : ARRAY[0..3] OF LREAL; (* Actuator rate-of-change penalty diagonal weights *)

    u_MPC_Pred                          : ARRAY[0..9, 0..3] OF LREAL;  (* Predicted control moves over horizon [step, ch] *)
    x_MPC_Pred                          : ARRAY[0..10, 0..3] OF LREAL; (* Predicted state trajectory over horizon [step, ch] *)
    r_MPC_Ref                           : ARRAY[0..10, 0..3] OF LREAL; (* Reference setpoint trajectory over horizon [step, ch] *)
    lambda_Costate                      : ARRAY[0..10, 0..3] OF LREAL; (* Backward adjoint costate vectors [step, ch] *)
    u_Gradient                          : ARRAY[0..9, 0..3] OF LREAL;  (* Projected cost function gradient wrt input [step, ch] *)
    u_Prev                              : ARRAY[0..3] OF LREAL;        (* Previous scan cycle valve command vector [%] *)
    u_Cmd                               : ARRAY[0..3] OF LREAL;        (* Immediate commanded valve vector [%] *)

    (* Mechanical and Hydraulic Press Physical Parameters *)
    rPistonArea_cm2                     : LREAL := 314.159;  (* Effective hydraulic cylinder piston net bore area [cm2] *)
    rCushionArm_X_m                     : LREAL := 1.250;    (* Distance from press center to cylinder axis X [m] *)
    rCushionArm_Y_m                     : LREAL := 1.750;    (* Distance from press center to cylinder axis Y [m] *)
    rBedStiffness_Pitch_kNm_per_mrad    : LREAL := 8500.0;   (* Structural bolster rotational stiffness in pitch [kNm/mrad] *)
    rBedStiffness_Roll_kNm_per_mrad     : LREAL := 6200.0;   (* Structural bolster rotational stiffness in roll [kNm/mrad] *)
    rHydraulicBulkModulus_GPa           : LREAL := 1.60;     (* Effective fluid compressibility bulk modulus [GPa] *)
    rManifoldCrossCouplingGain          : LREAL := 0.035;    (* Hydraulic cross-coupling factor between adjacent channels *)

    (* Fluid Dynamics and Tie Rod Structural Stress Analysis Variables *)
    rFluidDensity_kg_m3                 : LREAL := 870.0;    (* Hydraulic mineral oil density at 40 deg C [kg/m3] *)
    rValveDischargeCoeff                : LREAL := 0.620;    (* Sharp-edged servo valve orifice discharge coefficient *)
    rMaxValveOrificeArea_mm2            : LREAL := 185.0;    (* Rated 100% spool open flow window area [mm2] *)
    rModulusElasticitySteel_GPa         : LREAL := 210.0;    (* Young's modulus of high-tensile upright tie rod steel [GPa] *)
    rTieRodDiameter_mm                  : LREAL := 320.0;    (* Forged tie rod outer diameter [mm] *)
    rTieRodLength_mm                    : LREAL := 6500.0;   (* Active pre-stressed column length [mm] *)
    rTieRodNominalStress_MPa            : LREAL;             (* Calculated tensile mechanical stress in press uprights [MPa] *)
    rTieRodElongation_mm                : LREAL;             (* Real-time tie rod elastic stretch under peak tonnage [mm] *)
    rInstantaneousValveFlow_FL_lpm      : LREAL;             (* Orifice volumetric fluid flow rate FL [L/min] *)
    rInstantaneousValveFlow_FR_lpm      : LREAL;             (* Orifice volumetric fluid flow rate FR [L/min] *)
    rInstantaneousValveFlow_RL_lpm      : LREAL;             (* Orifice volumetric fluid flow rate RL [L/min] *)
    rInstantaneousValveFlow_RR_lpm      : LREAL;             (* Orifice volumetric fluid flow rate RR [L/min] *)
    rThermalPowerDissipation_kW         : LREAL;             (* Hydraulic throttle friction heat generation rate [kW] *)

    (* Effective Compressibility and Chamber Volume Dynamics *)
    rDeadVolume_FL_liters               : LREAL := 12.50;    (* Trapped manifold and hose un-swept fluid volume FL [L] *)
    rDeadVolume_FR_liters               : LREAL := 12.50;    (* Trapped manifold and hose un-swept fluid volume FR [L] *)
    rDeadVolume_RL_liters               : LREAL := 12.50;    (* Trapped manifold and hose un-swept fluid volume RL [L] *)
    rDeadVolume_RR_liters               : LREAL := 12.50;    (* Trapped manifold and hose un-swept fluid volume RR [L] *)
    rTotalChamberVolume_FL_liters       : LREAL;             (* Dynamic instantaneous active volume FL [L] *)
    rTotalChamberVolume_FR_liters       : LREAL;             (* Dynamic instantaneous active volume FR [L] *)
    rTotalChamberVolume_RL_liters       : LREAL;             (* Dynamic instantaneous active volume RL [L] *)
    rTotalChamberVolume_RR_liters       : LREAL;             (* Dynamic instantaneous active volume RR [L] *)
    rEffectiveBulkModulus_FL_GPa        : LREAL;             (* Aeration-compensated fluid bulk modulus FL [GPa] *)
    rEffectiveBulkModulus_FR_GPa        : LREAL;             (* Aeration-compensated fluid bulk modulus FR [GPa] *)
    rEffectiveBulkModulus_RL_GPa        : LREAL;             (* Aeration-compensated fluid bulk modulus RL [GPa] *)
    rEffectiveBulkModulus_RR_GPa        : LREAL;             (* Aeration-compensated fluid bulk modulus RR [GPa] *)
    rAirFraction_pct                    : LREAL := 0.750;    (* Entrained free air percentage in hydraulic oil [%] *)

    (* 4-Corner Bolster Anti-Cocking Synchronizer Deviations *)
    rCushionLevel_PitchTilt_mm          : LREAL;             (* Physical linear displacement pitch delta [mm] *)
    rCushionLevel_RollTilt_mm           : LREAL;             (* Physical linear displacement roll delta [mm] *)
    rMaxAllowableLevelDelta_mm          : LREAL := 1.20;     (* Maximum permissible corner-to-corner linear cocking error [mm] *)

    (* Stroke Statistics and Peak Telemetry Registers *)
    rCycleTonnagePeak_kN                : LREAL;             (* Peak forming load recorded during current cycle [kN] *)
    rCycleMinHydraulicSupply_bar        : LREAL;             (* Minimum accumulator rail pressure recorded during cycle [bar] *)
    rCycleMaxEccentricPitch_mrad        : LREAL;             (* Maximum pitch angular tilt recorded during cycle [mrad] *)
    rCycleMaxEccentricRoll_mrad         : LREAL;             (* Maximum roll angular tilt recorded during cycle [mrad] *)
    rDieProtectionTolerance_mm          : LREAL := 0.250;    (* Permissible nest seating distance window [mm] *)
    bPartSeatedConfirmed                : BOOL;              (* Laser seated confirmation interlock flag [bool] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Voter Variables *)
    rDiscrepancyLimit_Press_bar         : LREAL := 5.0;      (* Maximum allowable pressure sensor deviation [bar] *)
    rDiscrepancyLimit_Tonnage_kN        : LREAL := 20.0;     (* Maximum allowable strain tonnage sensor deviation [kN] *)
    rDiscrepancyTripTime_s              : LREAL := 0.050;    (* Discrepancy persistence timeout trip threshold (50 ms) [s] *)
    rCycleTime_s                        : LREAL;             (* Converted cycle period in seconds [s] *)

    (* Cluster 1: FL Cylinder Pressure Voter *)
    rVoted_FL_Press_bar                 : LREAL;    (* Voted median pressure for FL cushion cylinder [bar] *)
    rDelta_FL_AB                        : LREAL;    (* Pairwise deviation between Sensor A and B [bar] *)
    rDelta_FL_BC                        : LREAL;    (* Pairwise deviation between Sensor B and C [bar] *)
    rDelta_FL_CA                        : LREAL;    (* Pairwise deviation between Sensor C and A [bar] *)
    rTimer_Discrepancy_FL_s             : LREAL;    (* Accumulated discrepancy timer for FL cluster [s] *)
    bTMR_FL_Degraded                    : BOOL;     (* FL cluster operating in degraded 2-sensor mode [bool] *)
    bTMR_FL_Fault                       : BOOL;     (* FL cluster complete sensor quorum failure [bool] *)

    (* Cluster 2: FR Cylinder Pressure Voter *)
    rVoted_FR_Press_bar                 : LREAL;    (* Voted median pressure for FR cushion cylinder [bar] *)
    rDelta_FR_AB                        : LREAL;    (* Pairwise deviation between Sensor A and B [bar] *)
    rDelta_FR_BC                        : LREAL;    (* Pairwise deviation between Sensor B and C [bar] *)
    rDelta_FR_CA                        : LREAL;    (* Pairwise deviation between Sensor C and A [bar] *)
    rTimer_Discrepancy_FR_s             : LREAL;    (* Accumulated discrepancy timer for FR cluster [s] *)
    bTMR_FR_Degraded                    : BOOL;     (* FR cluster operating in degraded 2-sensor mode [bool] *)
    bTMR_FR_Fault                       : BOOL;     (* FR cluster complete sensor quorum failure [bool] *)

    (* Cluster 3: RL Cylinder Pressure Voter *)
    rVoted_RL_Press_bar                 : LREAL;    (* Voted median pressure for RL cushion cylinder [bar] *)
    rDelta_RL_AB                        : LREAL;    (* Pairwise deviation between Sensor A and B [bar] *)
    rDelta_RL_BC                        : LREAL;    (* Pairwise deviation between Sensor B and C [bar] *)
    rDelta_RL_CA                        : LREAL;    (* Pairwise deviation between Sensor C and A [bar] *)
    rTimer_Discrepancy_RL_s             : LREAL;    (* Accumulated discrepancy timer for RL cluster [s] *)
    bTMR_RL_Degraded                    : BOOL;     (* RL cluster operating in degraded 2-sensor mode [bool] *)
    bTMR_RL_Fault                       : BOOL;     (* RL cluster complete sensor quorum failure [bool] *)

    (* Cluster 4: RR Cylinder Pressure Voter *)
    rVoted_RR_Press_bar                 : LREAL;    (* Voted median pressure for RR cushion cylinder [bar] *)
    rDelta_RR_AB                        : LREAL;    (* Pairwise deviation between Sensor A and B [bar] *)
    rDelta_RR_BC                        : LREAL;    (* Pairwise deviation between Sensor B and C [bar] *)
    rDelta_RR_CA                        : LREAL;    (* Pairwise deviation between Sensor C and A [bar] *)
    rTimer_Discrepancy_RR_s             : LREAL;    (* Accumulated discrepancy timer for RR cluster [s] *)
    bTMR_RR_Degraded                    : BOOL;     (* RR cluster operating in degraded 2-sensor mode [bool] *)
    bTMR_RR_Fault                       : BOOL;     (* RR cluster complete sensor quorum failure [bool] *)

    (* Cluster 5: Main Slide Upright Strain Tonnage Voter *)
    rVoted_SlideTonnage_kN              : LREAL;    (* Voted median total press tonnage [kN] *)
    rDelta_Ton_AB                       : LREAL;    (* Pairwise deviation between Strain Gauge A and B [kN] *)
    rDelta_Ton_BC                       : LREAL;    (* Pairwise deviation between Strain Gauge B and C [kN] *)
    rDelta_Ton_CA                       : LREAL;    (* Pairwise deviation between Strain Gauge C and A [kN] *)
    rTimer_Discrepancy_Ton_s            : LREAL;    (* Accumulated discrepancy timer for Tonnage cluster [s] *)
    bTMR_Ton_Degraded                   : BOOL;     (* Tonnage cluster operating in degraded 2-sensor mode [bool] *)
    bTMR_Ton_Fault                      : BOOL;     (* Tonnage cluster complete sensor quorum failure [bool] *)

    (* ISA-18.2 Alarm Threshold Constants and Dynamic State Registers *)
    rPress_HH_Limit_bar                 : LREAL := 320.0;   (* High-High hydraulic pressure trip limit [bar] *)
    rPress_H_Limit_bar                  : LREAL := 290.0;   (* High hydraulic pressure warning limit [bar] *)
    rPress_L_Limit_bar                  : LREAL := 25.0;    (* Low hydraulic pressure warning limit [bar] *)
    rPress_LL_Limit_bar                 : LREAL := 10.0;    (* Low-Low hydraulic pressure trip limit [bar] *)
    rPressDeadband_bar                  : LREAL := 5.0;     (* Pressure alarm deadband hysteresis [bar] *)

    rTonnage_HH_Limit_kN                : LREAL := 24500.0; (* High-High press structural overload trip limit [kN] *)
    rTonnage_H_Limit_kN                 : LREAL := 22500.0; (* High press structural load warning limit [kN] *)
    rTonnageDeadband_kN                 : LREAL := 20.0;    (* Tonnage alarm deadband hysteresis [kN] *)

    rTilt_HH_Limit_mrad                 : LREAL := 1.50;    (* High-High allowable slide eccentric tilt angle [mrad] *)
    rTilt_H_Limit_mrad                  : LREAL := 0.80;    (* High allowable slide eccentric tilt angle [mrad] *)
    rTiltDeadband_mrad                  : LREAL := 0.05;    (* Tilt angle alarm deadband hysteresis [mrad] *)

    rSupplyPress_LL_Limit_bar           : LREAL := 180.0;   (* Low-Low accumulator line supply pressure trip limit [bar] *)
    rSupplyPress_L_Limit_bar            : LREAL := 210.0;   (* Low accumulator line supply pressure warning limit [bar] *)

    rOilTemp_HH_Limit_DegC              : LREAL := 65.0;    (* High-High hydraulic reservoir temperature trip limit [deg C] *)
    rOilTemp_H_Limit_DegC               : LREAL := 55.0;    (* High hydraulic reservoir temperature warning limit [deg C] *)
    rOilTemp_L_Limit_DegC               : LREAL := 25.0;    (* Low hydraulic reservoir temperature warning limit [deg C] *)
    rOilTemp_LL_Limit_DegC              : LREAL := 15.0;    (* Low-Low hydraulic reservoir temperature trip limit [deg C] *)
    rOilTempDeadband_DegC               : LREAL := 2.0;     (* Temperature alarm deadband hysteresis [deg C] *)

    (* Active Latched Alarm Flags *)
    bAlarm_Press_FL_HH                  : BOOL;
    bAlarm_Press_FL_H                   : BOOL;
    bAlarm_Press_FL_L                   : BOOL;
    bAlarm_Press_FL_LL                  : BOOL;

    bAlarm_Press_FR_HH                  : BOOL;
    bAlarm_Press_FR_H                   : BOOL;
    bAlarm_Press_FR_L                   : BOOL;
    bAlarm_Press_FR_LL                  : BOOL;

    bAlarm_Press_RL_HH                  : BOOL;
    bAlarm_Press_RL_H                   : BOOL;
    bAlarm_Press_RL_L                   : BOOL;
    bAlarm_Press_RL_LL                  : BOOL;

    bAlarm_Press_RR_HH                  : BOOL;
    bAlarm_Press_RR_H                   : BOOL;
    bAlarm_Press_RR_L                   : BOOL;
    bAlarm_Press_RR_LL                  : BOOL;

    bAlarm_Tonnage_HH                   : BOOL;
    bAlarm_Tonnage_H                    : BOOL;

    bAlarm_Tilt_Pitch_HH                : BOOL;
    bAlarm_Tilt_Pitch_H                 : BOOL;
    bAlarm_Tilt_Roll_HH                 : BOOL;
    bAlarm_Tilt_Roll_H                  : BOOL;

    bAlarm_SupplyPress_LL               : BOOL;
    bAlarm_SupplyPress_L                : BOOL;

    bAlarm_OilTemp_HH                   : BOOL;
    bAlarm_OilTemp_H                    : BOOL;
    bAlarm_OilTemp_L                    : BOOL;
    bAlarm_OilTemp_LL                   : BOOL;

    (* PackML 14-Stage Finite State Machine Constants *)
    STATE_TDC_HOLD                      : INT := 10; (* Slide at Top Dead Center mechanical park [0 deg] *)
    STATE_SAFETY_INTERLOCK_VERIFY       : INT := 12; (* Pre-stroke safety perimeter & hydraulic charge verify *)
    STATE_PRE_ACCELERATION_SYNC         : INT := 15; (* Die cushion downward pre-acceleration before impact *)
    STATE_RAPID_APPROACH                : INT := 20; (* Servo slide rapid descent under motion profile *)
    STATE_DIE_ENGAGEMENT_TOUCH          : INT := 25; (* Touch transition matching slide tool velocity *)
    STATE_TONNAGE_FORMING               : INT := 30; (* High-tonnage deep drawing with eccentric tilt balancing *)
    STATE_BDC_BOTTOM_DEAD_CENTER        : INT := 35; (* Bottom Dead Center dwell and coined calibration [180 deg] *)
    STATE_DECOMPRESSION_RELIEF          : INT := 40; (* Fast controlled cushion decompression venting *)
    STATE_CUSHION_HOLD_POSITION         : INT := 45; (* Hydraulic lock at bottom travel during initial ascent *)
    STATE_CONTROLLED_STRIP              : INT := 50; (* Cushion controlled upward lift stripping part from cavity *)
    STATE_PART_LIFT_EJECTION            : INT := 55; (* Auxiliary lifter pins elevating part to transfer line *)
    STATE_RETURN_ASCENT                 : INT := 60; (* Rapid servo slide return stroke ascending to TDC *)
    STATE_CYCLE_DECELERATION_STOP       : INT := 65; (* Regenerative braking decel to soft mechanical stop at TDC *)
    STATE_EMERGENCY_FAULT_HOLD          : INT := 99; (* Fail-safe fault lock and proportional valve de-energize *)

    (* FSM Internal Sequence Timers and Kinematic Variables *)
    rStateTimer_s                       : LREAL;    (* Time elapsed within active state [s] *)
    rCycleDurationTimer_s               : LREAL;    (* Total duration of active press stroke [s] *)
    rDecompressionTimer_s               : LREAL;    (* Decompression phase execution timer [s] *)
    rStrippingTimer_s                   : LREAL;    (* Part stripping phase execution timer [s] *)
    rEjectionTimer_s                    : LREAL;    (* Part ejection lift phase execution timer [s] *)
    rFormingTravel_mm                   : LREAL;    (* Effective sheet metal drawing depth travel [mm] *)
    rSlideSpeedRef_mms                  : LREAL;    (* Calculated slide linear velocity reference [mm/s] *)
    rSlideStrokeLength_mm               : LREAL := 800.0;  (* Total mechanical slide stroke displacement [mm] *)
    rTouchPoint_mm                      : LREAL := 320.0;  (* Upper punch to blank contact height [mm] *)
    rBottomDeadCenter_mm                : LREAL := 50.0;   (* Absolute slide position at Bottom Dead Center [mm] *)

    (* 5th-Order Motion Profile Coefficients for Smooth Jerk-Free Slide Motion *)
    rProfile_T                          : LREAL;    (* Segment total duration [s] *)
    rProfile_tau                        : LREAL;    (* Normalized time parameter tau = t / T [0..1] *)
    rProfile_s0                         : LREAL;    (* Initial position [mm] *)
    rProfile_s1                         : LREAL;    (* Target final position [mm] *)

    (* Kinematic Calculations and Eccentric Offsets *)
    rForce_FL_kN                        : LREAL;    (* Dynamic force exerted by FL cushion cylinder [kN] *)
    rForce_FR_kN                        : LREAL;    (* Dynamic force exerted by FR cushion cylinder [kN] *)
    rForce_RL_kN                        : LREAL;    (* Dynamic force exerted by RL cushion cylinder [kN] *)
    rForce_RR_kN                        : LREAL;    (* Dynamic force exerted by RR cushion cylinder [kN] *)
    rMoment_Pitch_kNm                   : LREAL;    (* Calculated bolster tilting moment about Pitch axis [kNm] *)
    rMoment_Roll_kNm                    : LREAL;    (* Calculated bolster tilting moment about Roll axis [kNm] *)
    rMoment_Twist_kNm                   : LREAL;    (* Calculated bolster torsional warp moment [kNm] *)

    (* Iterators and Temporary Scratchpad Variables *)
    iRow                                : INT;      (* Matrix row index iterator *)
    iCol                                : INT;      (* Matrix column index iterator *)
    iHorizonStep                        : INT;      (* MPC prediction horizon step iterator [0..9] *)
    iIter                               : INT;      (* PGD optimization iteration iterator [1..3] *)
    iChannel                            : INT;      (* 4-channel cushion index iterator [0..3] *)
    bInitialized                        : BOOL := FALSE; (* First-scan initialization latch flag *)
    rTempSum                            : LREAL;    (* Math accumulation temporary variable *)
    rTempDelta                          : LREAL;    (* Temporary difference accumulator *)
    rTempGrad                           : LREAL;    (* Temporary gradient value *)
    rMaxDeltaValve                      : LREAL;    (* Slew rate saturation temporary limit *)
    rDeltaP_Bar                         : LREAL;    (* Orifice pressure differential accumulator [bar] *)
END_VAR"""
    parts.append(var_internal)

    # -------------------------------------------------------------------------
    # CODE BODY: PHASE 1 — 2oo3 TMR VOTING
    # -------------------------------------------------------------------------
    phase1 = """
(*
====================================================================================================
PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING WITH DISCREPANCY TIMERS
====================================================================================================
Execution of ISO 13849-1 Cat 4 / PL e sensor voting logic across 5 redundant clusters:
- FL, FR, RL, RR Cushion Cylinder Pressure Transducers (Channels A, B, C)
- Main Slide Upright Tie Rod Strain Gauge Tonnage Transducers (Channels A, B, C)
A 50 ms discrepancy window isolates transient hydraulic pressure spikes from persistent sensor drift.
Degraded dual-channel operation is sustained if exactly one channel diverges; failure of 2 channels
triggers an immediate quorum fault and sets the corresponding status alarm bit.
*)

(* Convert PLC deterministic scan period from TIME to seconds *)
rCycleTime_s := TIME_TO_LREAL(tScanCycleTime_ms) / 1000.0;
IF rCycleTime_s <= 0.0001 THEN
    rCycleTime_s := 0.001; (* Default failsafe 1.0 ms scan interval *)
END_IF;

(* ------------------------------------------------------------------------- *)
(* CLUSTER 1: FRONT-LEFT (FL) CUSHION CYLINDER PRESSURE 2oo3 VOTER           *)
(* ------------------------------------------------------------------------- *)
rDelta_FL_AB := ABS(rCushionCyl_FL_Press_TransA_Bar - rCushionCyl_FL_Press_TransB_Bar);
rDelta_FL_BC := ABS(rCushionCyl_FL_Press_TransB_Bar - rCushionCyl_FL_Press_TransC_Bar);
rDelta_FL_CA := ABS(rCushionCyl_FL_Press_TransC_Bar - rCushionCyl_FL_Press_TransA_Bar);

IF (rDelta_FL_AB <= rDiscrepancyLimit_Press_bar) AND (rDelta_FL_BC <= rDiscrepancyLimit_Press_bar) AND (rDelta_FL_CA <= rDiscrepancyLimit_Press_bar) THEN
    (* All three sensors concordant: exact median selection *)
    rVoted_FL_Press_bar := (rCushionCyl_FL_Press_TransA_Bar + rCushionCyl_FL_Press_TransB_Bar + rCushionCyl_FL_Press_TransC_Bar)
                           - MIN(rCushionCyl_FL_Press_TransA_Bar, MIN(rCushionCyl_FL_Press_TransB_Bar, rCushionCyl_FL_Press_TransC_Bar))
                           - MAX(rCushionCyl_FL_Press_TransA_Bar, MAX(rCushionCyl_FL_Press_TransB_Bar, rCushionCyl_FL_Press_TransC_Bar));
    rTimer_Discrepancy_FL_s := MAX(0.0, rTimer_Discrepancy_FL_s - (rCycleTime_s * 2.0));
    bTMR_FL_Degraded := FALSE;
    bTMR_FL_Fault := FALSE;
ELSIF (rDelta_FL_AB <= rDiscrepancyLimit_Press_bar) THEN
    (* Sensor C divergent: vote A and B average, accumulate discrepancy on C *)
    rVoted_FL_Press_bar := (rCushionCyl_FL_Press_TransA_Bar + rCushionCyl_FL_Press_TransB_Bar) * 0.50;
    rTimer_Discrepancy_FL_s := rTimer_Discrepancy_FL_s + rCycleTime_s;
    bTMR_FL_Degraded := TRUE;
    IF rTimer_Discrepancy_FL_s >= rDiscrepancyTripTime_s THEN
        bTMR_FL_Fault := TRUE;
    END_IF;
ELSIF (rDelta_FL_BC <= rDiscrepancyLimit_Press_bar) THEN
    (* Sensor A divergent: vote B and C average, accumulate discrepancy on A *)
    rVoted_FL_Press_bar := (rCushionCyl_FL_Press_TransB_Bar + rCushionCyl_FL_Press_TransC_Bar) * 0.50;
    rTimer_Discrepancy_FL_s := rTimer_Discrepancy_FL_s + rCycleTime_s;
    bTMR_FL_Degraded := TRUE;
    IF rTimer_Discrepancy_FL_s >= rDiscrepancyTripTime_s THEN
        bTMR_FL_Fault := TRUE;
    END_IF;
ELSIF (rDelta_FL_CA <= rDiscrepancyLimit_Press_bar) THEN
    (* Sensor B divergent: vote C and A average, accumulate discrepancy on B *)
    rVoted_FL_Press_bar := (rCushionCyl_FL_Press_TransC_Bar + rCushionCyl_FL_Press_TransA_Bar) * 0.50;
    rTimer_Discrepancy_FL_s := rTimer_Discrepancy_FL_s + rCycleTime_s;
    bTMR_FL_Degraded := TRUE;
    IF rTimer_Discrepancy_FL_s >= rDiscrepancyTripTime_s THEN
        bTMR_FL_Fault := TRUE;
    END_IF;
ELSE
    (* Total 2oo3 quorum loss: all three sensors mutually discordant *)
    rVoted_FL_Press_bar := (rCushionCyl_FL_Press_TransA_Bar + rCushionCyl_FL_Press_TransB_Bar + rCushionCyl_FL_Press_TransC_Bar) / 3.0;
    rTimer_Discrepancy_FL_s := rTimer_Discrepancy_FL_s + rCycleTime_s;
    bTMR_FL_Degraded := TRUE;
    bTMR_FL_Fault := TRUE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* CLUSTER 2: FRONT-RIGHT (FR) CUSHION CYLINDER PRESSURE 2oo3 VOTER          *)
(* ------------------------------------------------------------------------- *)
rDelta_FR_AB := ABS(rCushionCyl_FR_Press_TransA_Bar - rCushionCyl_FR_Press_TransB_Bar);
rDelta_FR_BC := ABS(rCushionCyl_FR_Press_TransB_Bar - rCushionCyl_FR_Press_TransC_Bar);
rDelta_FR_CA := ABS(rCushionCyl_FR_Press_TransC_Bar - rCushionCyl_FR_Press_TransA_Bar);

IF (rDelta_FR_AB <= rDiscrepancyLimit_Press_bar) AND (rDelta_FR_BC <= rDiscrepancyLimit_Press_bar) AND (rDelta_FR_CA <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_FR_Press_bar := (rCushionCyl_FR_Press_TransA_Bar + rCushionCyl_FR_Press_TransB_Bar + rCushionCyl_FR_Press_TransC_Bar)
                           - MIN(rCushionCyl_FR_Press_TransA_Bar, MIN(rCushionCyl_FR_Press_TransB_Bar, rCushionCyl_FR_Press_TransC_Bar))
                           - MAX(rCushionCyl_FR_Press_TransA_Bar, MAX(rCushionCyl_FR_Press_TransB_Bar, rCushionCyl_FR_Press_TransC_Bar));
    rTimer_Discrepancy_FR_s := MAX(0.0, rTimer_Discrepancy_FR_s - (rCycleTime_s * 2.0));
    bTMR_FR_Degraded := FALSE;
    bTMR_FR_Fault := FALSE;
ELSIF (rDelta_FR_AB <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_FR_Press_bar := (rCushionCyl_FR_Press_TransA_Bar + rCushionCyl_FR_Press_TransB_Bar) * 0.50;
    rTimer_Discrepancy_FR_s := rTimer_Discrepancy_FR_s + rCycleTime_s;
    bTMR_FR_Degraded := TRUE;
    IF rTimer_Discrepancy_FR_s >= rDiscrepancyTripTime_s THEN
        bTMR_FR_Fault := TRUE;
    END_IF;
ELSIF (rDelta_FR_BC <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_FR_Press_bar := (rCushionCyl_FR_Press_TransB_Bar + rCushionCyl_FR_Press_TransC_Bar) * 0.50;
    rTimer_Discrepancy_FR_s := rTimer_Discrepancy_FR_s + rCycleTime_s;
    bTMR_FR_Degraded := TRUE;
    IF rTimer_Discrepancy_FR_s >= rDiscrepancyTripTime_s THEN
        bTMR_FR_Fault := TRUE;
    END_IF;
ELSIF (rDelta_FR_CA <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_FR_Press_bar := (rCushionCyl_FR_Press_TransC_Bar + rCushionCyl_FR_Press_TransA_Bar) * 0.50;
    rTimer_Discrepancy_FR_s := rTimer_Discrepancy_FR_s + rCycleTime_s;
    bTMR_FR_Degraded := TRUE;
    IF rTimer_Discrepancy_FR_s >= rDiscrepancyTripTime_s THEN
        bTMR_FR_Fault := TRUE;
    END_IF;
ELSE
    rVoted_FR_Press_bar := (rCushionCyl_FR_Press_TransA_Bar + rCushionCyl_FR_Press_TransB_Bar + rCushionCyl_FR_Press_TransC_Bar) / 3.0;
    rTimer_Discrepancy_FR_s := rTimer_Discrepancy_FR_s + rCycleTime_s;
    bTMR_FR_Degraded := TRUE;
    bTMR_FR_Fault := TRUE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* CLUSTER 3: REAR-LEFT (RL) CUSHION CYLINDER PRESSURE 2oo3 VOTER            *)
(* ------------------------------------------------------------------------- *)
rDelta_RL_AB := ABS(rCushionCyl_RL_Press_TransA_Bar - rCushionCyl_RL_Press_TransB_Bar);
rDelta_RL_BC := ABS(rCushionCyl_RL_Press_TransB_Bar - rCushionCyl_RL_Press_TransC_Bar);
rDelta_RL_CA := ABS(rCushionCyl_RL_Press_TransC_Bar - rCushionCyl_RL_Press_TransA_Bar);

IF (rDelta_RL_AB <= rDiscrepancyLimit_Press_bar) AND (rDelta_RL_BC <= rDiscrepancyLimit_Press_bar) AND (rDelta_RL_CA <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RL_Press_bar := (rCushionCyl_RL_Press_TransA_Bar + rCushionCyl_RL_Press_TransB_Bar + rCushionCyl_RL_Press_TransC_Bar)
                           - MIN(rCushionCyl_RL_Press_TransA_Bar, MIN(rCushionCyl_RL_Press_TransB_Bar, rCushionCyl_RL_Press_TransC_Bar))
                           - MAX(rCushionCyl_RL_Press_TransA_Bar, MAX(rCushionCyl_RL_Press_TransB_Bar, rCushionCyl_RL_Press_TransC_Bar));
    rTimer_Discrepancy_RL_s := MAX(0.0, rTimer_Discrepancy_RL_s - (rCycleTime_s * 2.0));
    bTMR_RL_Degraded := FALSE;
    bTMR_RL_Fault := FALSE;
ELSIF (rDelta_RL_AB <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RL_Press_bar := (rCushionCyl_RL_Press_TransA_Bar + rCushionCyl_RL_Press_TransB_Bar) * 0.50;
    rTimer_Discrepancy_RL_s := rTimer_Discrepancy_RL_s + rCycleTime_s;
    bTMR_RL_Degraded := TRUE;
    IF rTimer_Discrepancy_RL_s >= rDiscrepancyTripTime_s THEN
        bTMR_RL_Fault := TRUE;
    END_IF;
ELSIF (rDelta_RL_BC <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RL_Press_bar := (rCushionCyl_RL_Press_TransB_Bar + rCushionCyl_RL_Press_TransC_Bar) * 0.50;
    rTimer_Discrepancy_RL_s := rTimer_Discrepancy_RL_s + rCycleTime_s;
    bTMR_RL_Degraded := TRUE;
    IF rTimer_Discrepancy_RL_s >= rDiscrepancyTripTime_s THEN
        bTMR_RL_Fault := TRUE;
    END_IF;
ELSIF (rDelta_RL_CA <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RL_Press_bar := (rCushionCyl_RL_Press_TransC_Bar + rCushionCyl_RL_Press_TransA_Bar) * 0.50;
    rTimer_Discrepancy_RL_s := rTimer_Discrepancy_RL_s + rCycleTime_s;
    bTMR_RL_Degraded := TRUE;
    IF rTimer_Discrepancy_RL_s >= rDiscrepancyTripTime_s THEN
        bTMR_RL_Fault := TRUE;
    END_IF;
ELSE
    rVoted_RL_Press_bar := (rCushionCyl_RL_Press_TransA_Bar + rCushionCyl_RL_Press_TransB_Bar + rCushionCyl_RL_Press_TransC_Bar) / 3.0;
    rTimer_Discrepancy_RL_s := rTimer_Discrepancy_RL_s + rCycleTime_s;
    bTMR_RL_Degraded := TRUE;
    bTMR_RL_Fault := TRUE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* CLUSTER 4: REAR-RIGHT (RR) CUSHION CYLINDER PRESSURE 2oo3 VOTER           *)
(* ------------------------------------------------------------------------- *)
rDelta_RR_AB := ABS(rCushionCyl_RR_Press_TransA_Bar - rCushionCyl_RR_Press_TransB_Bar);
rDelta_RR_BC := ABS(rCushionCyl_RR_Press_TransB_Bar - rCushionCyl_RR_Press_TransC_Bar);
rDelta_RR_CA := ABS(rCushionCyl_RR_Press_TransC_Bar - rCushionCyl_RR_Press_TransA_Bar);

IF (rDelta_RR_AB <= rDiscrepancyLimit_Press_bar) AND (rDelta_RR_BC <= rDiscrepancyLimit_Press_bar) AND (rDelta_RR_CA <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RR_Press_bar := (rCushionCyl_RR_Press_TransA_Bar + rCushionCyl_RR_Press_TransB_Bar + rCushionCyl_RR_Press_TransC_Bar)
                           - MIN(rCushionCyl_RR_Press_TransA_Bar, MIN(rCushionCyl_RR_Press_TransB_Bar, rCushionCyl_RR_Press_TransC_Bar))
                           - MAX(rCushionCyl_RR_Press_TransA_Bar, MAX(rCushionCyl_RR_Press_TransB_Bar, rCushionCyl_RR_Press_TransC_Bar));
    rTimer_Discrepancy_RR_s := MAX(0.0, rTimer_Discrepancy_RR_s - (rCycleTime_s * 2.0));
    bTMR_RR_Degraded := FALSE;
    bTMR_RR_Fault := FALSE;
ELSIF (rDelta_RR_AB <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RR_Press_bar := (rCushionCyl_RR_Press_TransA_Bar + rCushionCyl_RR_Press_TransB_Bar) * 0.50;
    rTimer_Discrepancy_RR_s := rTimer_Discrepancy_RR_s + rCycleTime_s;
    bTMR_RR_Degraded := TRUE;
    IF rTimer_Discrepancy_RR_s >= rDiscrepancyTripTime_s THEN
        bTMR_RR_Fault := TRUE;
    END_IF;
ELSIF (rDelta_RR_BC <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RR_Press_bar := (rCushionCyl_RR_Press_TransB_Bar + rCushionCyl_RR_Press_TransC_Bar) * 0.50;
    rTimer_Discrepancy_FR_s := rTimer_Discrepancy_FR_s + rCycleTime_s;
    bTMR_RR_Degraded := TRUE;
    IF rTimer_Discrepancy_RR_s >= rDiscrepancyTripTime_s THEN
        bTMR_RR_Fault := TRUE;
    END_IF;
ELSIF (rDelta_RR_CA <= rDiscrepancyLimit_Press_bar) THEN
    rVoted_RR_Press_bar := (rCushionCyl_RR_Press_TransC_Bar + rCushionCyl_RR_Press_TransA_Bar) * 0.50;
    rTimer_Discrepancy_RR_s := rTimer_Discrepancy_RR_s + rCycleTime_s;
    bTMR_RR_Degraded := TRUE;
    IF rTimer_Discrepancy_RR_s >= rDiscrepancyTripTime_s THEN
        bTMR_RR_Fault := TRUE;
    END_IF;
ELSE
    rVoted_RR_Press_bar := (rCushionCyl_RR_Press_TransA_Bar + rCushionCyl_RR_Press_TransB_Bar + rCushionCyl_RR_Press_TransC_Bar) / 3.0;
    rTimer_Discrepancy_RR_s := rTimer_Discrepancy_RR_s + rCycleTime_s;
    bTMR_RR_Degraded := TRUE;
    bTMR_RR_Fault := TRUE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* CLUSTER 5: MAIN SLIDE UPRIGHT TIE-ROD STRAIN TONNAGE 2oo3 VOTER           *)
(* ------------------------------------------------------------------------- *)
rDelta_Ton_AB := ABS(rMainSlideTonnage_StrainA_kN - rMainSlideTonnage_StrainB_kN);
rDelta_Ton_BC := ABS(rMainSlideTonnage_StrainB_kN - rMainSlideTonnage_StrainC_kN);
rDelta_Ton_CA := ABS(rMainSlideTonnage_StrainC_kN - rMainSlideTonnage_StrainA_kN);

IF (rDelta_Ton_AB <= rDiscrepancyLimit_Tonnage_kN) AND (rDelta_Ton_BC <= rDiscrepancyLimit_Tonnage_kN) AND (rDelta_Ton_CA <= rDiscrepancyLimit_Tonnage_kN) THEN
    rVoted_SlideTonnage_kN := (rMainSlideTonnage_StrainA_kN + rMainSlideTonnage_StrainB_kN + rMainSlideTonnage_StrainC_kN)
                              - MIN(rMainSlideTonnage_StrainA_kN, MIN(rMainSlideTonnage_StrainB_kN, rMainSlideTonnage_StrainC_kN))
                              - MAX(rMainSlideTonnage_StrainA_kN, MAX(rMainSlideTonnage_StrainB_kN, rMainSlideTonnage_StrainC_kN));
    rTimer_Discrepancy_Ton_s := MAX(0.0, rTimer_Discrepancy_Ton_s - (rCycleTime_s * 2.0));
    bTMR_Ton_Degraded := FALSE;
    bTMR_Ton_Fault := FALSE;
ELSIF (rDelta_Ton_AB <= rDiscrepancyLimit_Tonnage_kN) THEN
    rVoted_SlideTonnage_kN := (rMainSlideTonnage_StrainA_kN + rMainSlideTonnage_StrainB_kN) * 0.50;
    rTimer_Discrepancy_Ton_s := rTimer_Discrepancy_Ton_s + rCycleTime_s;
    bTMR_Ton_Degraded := TRUE;
    IF rTimer_Discrepancy_Ton_s >= rDiscrepancyTripTime_s THEN
        bTMR_Ton_Fault := TRUE;
    END_IF;
ELSIF (rDelta_Ton_BC <= rDiscrepancyLimit_Tonnage_kN) THEN
    rVoted_SlideTonnage_kN := (rMainSlideTonnage_StrainB_kN + rMainSlideTonnage_StrainC_kN) * 0.50;
    rTimer_Discrepancy_Ton_s := rTimer_Discrepancy_Ton_s + rCycleTime_s;
    bTMR_Ton_Degraded := TRUE;
    IF rTimer_Discrepancy_Ton_s >= rDiscrepancyTripTime_s THEN
        bTMR_Ton_Fault := TRUE;
    END_IF;
ELSIF (rDelta_Ton_CA <= rDiscrepancyLimit_Tonnage_kN) THEN
    rVoted_SlideTonnage_kN := (rMainSlideTonnage_StrainC_kN + rMainSlideTonnage_StrainA_kN) * 0.50;
    rTimer_Discrepancy_Ton_s := rTimer_Discrepancy_Ton_s + rCycleTime_s;
    bTMR_Ton_Degraded := TRUE;
    IF rTimer_Discrepancy_Ton_s >= rDiscrepancyTripTime_s THEN
        bTMR_Ton_Fault := TRUE;
    END_IF;
ELSE
    rVoted_SlideTonnage_kN := (rMainSlideTonnage_StrainA_kN + rMainSlideTonnage_StrainB_kN + rMainSlideTonnage_StrainC_kN) / 3.0;
    rTimer_Discrepancy_Ton_s := rTimer_Discrepancy_Ton_s + rCycleTime_s;
    bTMR_Ton_Degraded := TRUE;
    bTMR_Ton_Fault := TRUE;
END_IF;

rTotalVotedTonnage_kN := rVoted_SlideTonnage_kN;
"""
    parts.append(phase1)

    # -------------------------------------------------------------------------
    # CODE BODY: PHASE 2 — STATE-SPACE ESTIMATION
    # -------------------------------------------------------------------------
    phase2 = """
(*
====================================================================================================
PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])
====================================================================================================
The die cushion hydraulic fluid-power manifold is modeled as a 4th-order multi-input multi-output
coupled dynamic system. The four state variables represent the cylinder chamber pressures:
    x = [P_FL, P_FR, P_RL, P_RR]^T  in [bar]
The control inputs represent the four Moog proportional servo valve spool commands:
    u = [u_FL, u_FR, u_RL, u_RR]^T  in [%]
Cross-coupling arises from common supply rail impedance, high-pressure fluid inertia, and elastic
mechanical deformation of the press bed bolster under asymmetric blank draw-in forces.
*)

IF NOT bInitialized THEN
    (* ------------------------------------------------------------------------- *)
    (* Initialize State Transition Matrix A (4x4)                                *)
    (* Diagonal terms model pressure decay and valve chamber compressibility;    *)
    (* Off-diagonal terms model hydraulic manifold line fluid-power coupling.    *)
    (* ------------------------------------------------------------------------- *)
    A_Matrix[0, 0] := 0.9420;  A_Matrix[0, 1] := 0.0185;  A_Matrix[0, 2] := 0.0160;  A_Matrix[0, 3] := 0.0055;
    A_Matrix[1, 0] := 0.0185;  A_Matrix[1, 1] := 0.9420;  A_Matrix[1, 2] := 0.0055;  A_Matrix[1, 3] := 0.0160;
    A_Matrix[2, 0] := 0.0160;  A_Matrix[2, 1] := 0.0055;  A_Matrix[2, 2] := 0.9420;  A_Matrix[2, 3] := 0.0185;
    A_Matrix[3, 0] := 0.0055;  A_Matrix[3, 1] := 0.0160;  A_Matrix[3, 2] := 0.0185;  A_Matrix[3, 3] := 0.9420;

    (* ------------------------------------------------------------------------- *)
    (* Initialize Control Input Matrix B (4x4)                                   *)
    (* Primary terms map servo valve spool displacement [%] to dP/dt [bar/cycle] *)
    (* ------------------------------------------------------------------------- *)
    B_Matrix[0, 0] := 0.4850;  B_Matrix[0, 1] := 0.0090;  B_Matrix[0, 2] := 0.0080;  B_Matrix[0, 3] := 0.0020;
    B_Matrix[1, 0] := 0.0090;  B_Matrix[1, 1] := 0.4850;  B_Matrix[1, 2] := 0.0020;  B_Matrix[1, 3] := 0.0080;
    B_Matrix[2, 0] := 0.0080;  B_Matrix[2, 1] := 0.0020;  B_Matrix[2, 2] := 0.4850;  B_Matrix[2, 3] := 0.0090;
    B_Matrix[3, 0] := 0.0020;  B_Matrix[3, 1] := 0.0080;  B_Matrix[3, 2] := 0.0090;  B_Matrix[3, 3] := 0.4850;

    (* ------------------------------------------------------------------------- *)
    (* Initialize Output Matrix C (4x4)                                          *)
    (* Row 0: Total cushion blankholder force [kN] = Area * (P_FL+P_FR+P_RL+P_RR)* 0.1 *)
    (* Row 1: Pitch tilting moment [kNm] = Area * L_y * ((P_FL+P_FR) - (P_RL+P_RR))* 0.1 *)
    (* Row 2: Roll tilting moment [kNm] = Area * L_x * ((P_FL+P_RL) - (P_FR+P_RR))* 0.1  *)
    (* Row 3: Diagonal torsional warp moment [kNm]                                *)
    (* ------------------------------------------------------------------------- *)
    C_Matrix[0, 0] := 31.4159; C_Matrix[0, 1] := 31.4159; C_Matrix[0, 2] := 31.4159; C_Matrix[0, 3] := 31.4159;
    C_Matrix[1, 0] := 54.9778; C_Matrix[1, 1] := 54.9778; C_Matrix[1, 2] := -54.9778;C_Matrix[1, 3] := -54.9778;
    C_Matrix[2, 0] := 39.2699; C_Matrix[2, 1] := -39.2699;C_Matrix[2, 2] := 39.2699; C_Matrix[2, 3] := -39.2699;
    C_Matrix[3, 0] := 25.0000; C_Matrix[3, 1] := -25.0000;C_Matrix[3, 2] := -25.0000;C_Matrix[3, 3] := 25.0000;

    (* Direct Feedthrough Matrix D (4x4) — strictly zero for hydraulic inertia *)
    D_Matrix[0, 0] := 0.0; D_Matrix[0, 1] := 0.0; D_Matrix[0, 2] := 0.0; D_Matrix[0, 3] := 0.0;
    D_Matrix[1, 0] := 0.0; D_Matrix[1, 1] := 0.0; D_Matrix[1, 2] := 0.0; D_Matrix[1, 3] := 0.0;
    D_Matrix[2, 0] := 0.0; D_Matrix[2, 1] := 0.0; D_Matrix[2, 2] := 0.0; D_Matrix[2, 3] := 0.0;
    D_Matrix[3, 0] := 0.0; D_Matrix[3, 1] := 0.0; D_Matrix[3, 2] := 0.0; D_Matrix[3, 3] := 0.0;

    (* MPC Cost Function Weighting Matrices *)
    Q_Weight[0] := 1.250; Q_Weight[1] := 1.250; Q_Weight[2] := 1.250; Q_Weight[3] := 1.250;
    R_Weight[0] := 0.085; R_Weight[1] := 0.085; R_Weight[2] := 0.085; R_Weight[3] := 0.085;
    P_Terminal[0] := 3.500; P_Terminal[1] := 3.500; P_Terminal[2] := 3.500; P_Terminal[3] := 3.500;
    S_RateWeight[0] := 0.150; S_RateWeight[1] := 0.150; S_RateWeight[2] := 0.150; S_RateWeight[3] := 0.150;

    bInitialized := TRUE;
END_IF;

(* Inject voted hydraulic pressures into current state vector x_State *)
x_State[0] := rVoted_FL_Press_bar;
x_State[1] := rVoted_FR_Press_bar;
x_State[2] := rVoted_RL_Press_bar;
x_State[3] := rVoted_RR_Press_bar;

(* Inject previous cycle servo valve flow commands into input vector u_Input *)
u_Input[0] := u_Prev[0];
u_Input[1] := u_Prev[1];
u_Input[2] := u_Prev[2];
u_Input[3] := u_Prev[3];

(* ------------------------------------------------------------------------- *)
(* State Vector Propagation: x[k+1] = A * x[k] + B * u[k]                    *)
(* Explicitly fully expanded matrix multiplication without truncation        *)
(* ------------------------------------------------------------------------- *)
x_State_Next[0] := (A_Matrix[0, 0] * x_State[0]) + (A_Matrix[0, 1] * x_State[1]) + (A_Matrix[0, 2] * x_State[2]) + (A_Matrix[0, 3] * x_State[3])
                 + (B_Matrix[0, 0] * u_Input[0]) + (B_Matrix[0, 1] * u_Input[1]) + (B_Matrix[0, 2] * u_Input[2]) + (B_Matrix[0, 3] * u_Input[3]);

x_State_Next[1] := (A_Matrix[1, 0] * x_State[0]) + (A_Matrix[1, 1] * x_State[1]) + (A_Matrix[1, 2] * x_State[2]) + (A_Matrix[1, 3] * x_State[3])
                 + (B_Matrix[1, 0] * u_Input[0]) + (B_Matrix[1, 1] * u_Input[1]) + (B_Matrix[1, 2] * u_Input[2]) + (B_Matrix[1, 3] * u_Input[3]);

x_State_Next[2] := (A_Matrix[2, 0] * x_State[0]) + (A_Matrix[2, 1] * x_State[1]) + (A_Matrix[2, 2] * x_State[2]) + (A_Matrix[2, 3] * x_State[3])
                 + (B_Matrix[2, 0] * u_Input[0]) + (B_Matrix[2, 1] * u_Input[1]) + (B_Matrix[2, 2] * u_Input[2]) + (B_Matrix[2, 3] * u_Input[3]);

x_State_Next[3] := (A_Matrix[3, 0] * x_State[0]) + (A_Matrix[3, 1] * x_State[1]) + (A_Matrix[3, 2] * x_State[2]) + (A_Matrix[3, 3] * x_State[3])
                 + (B_Matrix[3, 0] * u_Input[0]) + (B_Matrix[3, 1] * u_Input[1]) + (B_Matrix[3, 2] * u_Input[2]) + (B_Matrix[3, 3] * u_Input[3]);

(* ------------------------------------------------------------------------- *)
(* Output Measurement Transformation: y[k] = C * x[k] + D * u[k]             *)
(* ------------------------------------------------------------------------- *)
y_Output[0] := (C_Matrix[0, 0] * x_State[0]) + (C_Matrix[0, 1] * x_State[1]) + (C_Matrix[0, 2] * x_State[2]) + (C_Matrix[0, 3] * x_State[3]);
y_Output[1] := (C_Matrix[1, 0] * x_State[0]) + (C_Matrix[1, 1] * x_State[1]) + (C_Matrix[1, 2] * x_State[2]) + (C_Matrix[1, 3] * x_State[3]);
y_Output[2] := (C_Matrix[2, 0] * x_State[0]) + (C_Matrix[2, 1] * x_State[1]) + (C_Matrix[2, 2] * x_State[2]) + (C_Matrix[2, 3] * x_State[3]);
y_Output[3] := (C_Matrix[3, 0] * x_State[0]) + (C_Matrix[3, 1] * x_State[1]) + (C_Matrix[3, 2] * x_State[2]) + (C_Matrix[3, 3] * x_State[3]);

(* Individual Cylinder Dynamic Force Computation [kN] *)
(* Force = Pressure [bar] * 100 [kPa/bar] * Area [m2] = Pressure [bar] * Area [cm2] * 0.010 *)
rForce_FL_kN := x_State[0] * rPistonArea_cm2 * 0.010;
rForce_FR_kN := x_State[1] * rPistonArea_cm2 * 0.010;
rForce_RL_kN := x_State[2] * rPistonArea_cm2 * 0.010;
rForce_RR_kN := x_State[3] * rPistonArea_cm2 * 0.010;

rInstantaneousCushionForce_kN := rForce_FL_kN + rForce_FR_kN + rForce_RL_kN + rForce_RR_kN;
rCushionMeanDisplacement_mm := (rCushionPos_FL_mm + rCushionPos_FR_mm + rCushionPos_RL_mm + rCushionPos_RR_mm) * 0.250;

(* Pitch and Roll Eccentric Moment Balancing Kinematics *)
rMoment_Pitch_kNm := ((rForce_FL_kN + rForce_FR_kN) - (rForce_RL_kN + rForce_RR_kN)) * rCushionArm_Y_m;
rMoment_Roll_kNm  := ((rForce_FL_kN + rForce_RL_kN) - (rForce_FR_kN + rForce_RR_kN)) * rCushionArm_X_m;
rMoment_Twist_kNm := ((rForce_FL_kN + rForce_RR_kN) - (rForce_FR_kN + rForce_RL_kN)) * SQRT((rCushionArm_X_m * rCushionArm_X_m) + (rCushionArm_Y_m * rCushionArm_Y_m));

(* Dynamic Bolster Angular Tilt Estimation [mrad] *)
rEccentricTilt_Pitch_mrad := rMoment_Pitch_kNm / rBedStiffness_Pitch_kNm_per_mrad;
rEccentricTilt_Roll_mrad  := rMoment_Roll_kNm  / rBedStiffness_Roll_kNm_per_mrad;

(* ------------------------------------------------------------------------- *)
(* Dynamic Fluid Compressibility and Entrained Air Bulk Modulus Derivation  *)
(* Beta_eff(P) = Beta_oil / (1 + (alpha_air * (P_atm / P)^(1/gamma)))         *)
(* ------------------------------------------------------------------------- *)
rEffectiveBulkModulus_FL_GPa := rHydraulicBulkModulus_GPa / (1.0 + ((rAirFraction_pct / 100.0) * (1.013 / MAX(1.0, x_State[0]))));
rEffectiveBulkModulus_FR_GPa := rHydraulicBulkModulus_GPa / (1.0 + ((rAirFraction_pct / 100.0) * (1.013 / MAX(1.0, x_State[1]))));
rEffectiveBulkModulus_RL_GPa := rHydraulicBulkModulus_GPa / (1.0 + ((rAirFraction_pct / 100.0) * (1.013 / MAX(1.0, x_State[2]))));
rEffectiveBulkModulus_RR_GPa := rHydraulicBulkModulus_GPa / (1.0 + ((rAirFraction_pct / 100.0) * (1.013 / MAX(1.0, x_State[3]))));

(* Active Chamber Fluid Volume Kinematics accounting for stroke position *)
rTotalChamberVolume_FL_liters := rDeadVolume_FL_liters + ((rCushionPos_FL_mm * 0.10) * (rPistonArea_cm2 * 0.0010));
rTotalChamberVolume_FR_liters := rDeadVolume_FR_liters + ((rCushionPos_FR_mm * 0.10) * (rPistonArea_cm2 * 0.0010));
rTotalChamberVolume_RL_liters := rDeadVolume_RL_liters + ((rCushionPos_RL_mm * 0.10) * (rPistonArea_cm2 * 0.0010));
rTotalChamberVolume_RR_liters := rDeadVolume_RR_liters + ((rCushionPos_RR_mm * 0.10) * (rPistonArea_cm2 * 0.0010));

(* Bolster 4-Corner Anti-Cocking Level Differential Kinematics *)
rCushionLevel_PitchTilt_mm := ((rCushionPos_FL_mm + rCushionPos_FR_mm) - (rCushionPos_RL_mm + rCushionPos_RR_mm)) * 0.50;
rCushionLevel_RollTilt_mm  := ((rCushionPos_FL_mm + rCushionPos_RL_mm) - (rCushionPos_FR_mm + rCushionPos_RR_mm)) * 0.50;

(* ------------------------------------------------------------------------- *)
(* Fluid-Power Valve Orifice Flow Dynamics (Turbulent Bernoulli Throttle)   *)
(* Q = C_d * A_v * SQRT(2 * Delta_P / rho)                                   *)
(* ------------------------------------------------------------------------- *)
(* FL Valve Flow [L/min] *)
rDeltaP_Bar := ABS(rHydraulicSupplyPressure_bar - x_State[0]);
IF rDeltaP_Bar < 0.10 THEN rDeltaP_Bar := 0.10; END_IF;
rInstantaneousValveFlow_FL_lpm := (rValveDischargeCoeff * (rMaxValveOrificeArea_mm2 * (u_Input[0] / 100.0) * 1.0E-6)
                                 * SQRT((2.0 * (rDeltaP_Bar * 1.0E5)) / rFluidDensity_kg_m3)) * 60000.0;

(* FR Valve Flow [L/min] *)
rDeltaP_Bar := ABS(rHydraulicSupplyPressure_bar - x_State[1]);
IF rDeltaP_Bar < 0.10 THEN rDeltaP_Bar := 0.10; END_IF;
rInstantaneousValveFlow_FR_lpm := (rValveDischargeCoeff * (rMaxValveOrificeArea_mm2 * (u_Input[1] / 100.0) * 1.0E-6)
                                 * SQRT((2.0 * (rDeltaP_Bar * 1.0E5)) / rFluidDensity_kg_m3)) * 60000.0;

(* RL Valve Flow [L/min] *)
rDeltaP_Bar := ABS(rHydraulicSupplyPressure_bar - x_State[2]);
IF rDeltaP_Bar < 0.10 THEN rDeltaP_Bar := 0.10; END_IF;
rInstantaneousValveFlow_RL_lpm := (rValveDischargeCoeff * (rMaxValveOrificeArea_mm2 * (u_Input[2] / 100.0) * 1.0E-6)
                                 * SQRT((2.0 * (rDeltaP_Bar * 1.0E5)) / rFluidDensity_kg_m3)) * 60000.0;

(* RR Valve Flow [L/min] *)
rDeltaP_Bar := ABS(rHydraulicSupplyPressure_bar - x_State[3]);
IF rDeltaP_Bar < 0.10 THEN rDeltaP_Bar := 0.10; END_IF;
rInstantaneousValveFlow_RR_lpm := (rValveDischargeCoeff * (rMaxValveOrificeArea_mm2 * (u_Input[3] / 100.0) * 1.0E-6)
                                 * SQRT((2.0 * (rDeltaP_Bar * 1.0E5)) / rFluidDensity_kg_m3)) * 60000.0;

(* Total Instantaneous Throttle Thermal Dissipation Power [kW] *)
rThermalPowerDissipation_kW := ((rInstantaneousValveFlow_FL_lpm * ABS(rHydraulicSupplyPressure_bar - x_State[0]))
                              + (rInstantaneousValveFlow_FR_lpm * ABS(rHydraulicSupplyPressure_bar - x_State[1]))
                              + (rInstantaneousValveFlow_RL_lpm * ABS(rHydraulicSupplyPressure_bar - x_State[2]))
                              + (rInstantaneousValveFlow_RR_lpm * ABS(rHydraulicSupplyPressure_bar - x_State[3]))) / 600.0;

(* Upright Tie Rod Mechanical Stress & Structural Elongation *)
(* Total Tie Rod Net Steel Cross-Section Area (4 Tie Rods) [mm2] *)
rTieRodNominalStress_MPa := (rTotalVotedTonnage_kN * 1000.0) / (4.0 * (3.14159265 * 0.250 * (rTieRodDiameter_mm * rTieRodDiameter_mm)));
rTieRodElongation_mm := (rTieRodNominalStress_MPa / (rModulusElasticitySteel_GPa * 1000.0)) * rTieRodLength_mm;
"""
    parts.append(phase2)

    # -------------------------------------------------------------------------
    # CODE BODY: PHASE 3 — RECEDING HORIZON MPC WITH PGD
    # -------------------------------------------------------------------------
    phase3 = """
(*
====================================================================================================
PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PGD & SLEW LIMITS
====================================================================================================
Receding-Horizon Model Predictive Control unrolled over a 10-step prediction horizon (N=10).
The objective function penalizes tracking errors against the recipe drawing force profile,
minimizes control effort, and enforces valve spool rate limits:
    J = Sum_{k=0}^{N-1} [ e_k^T Q e_k + u_k^T R u_k + Delta_u_k^T S Delta_u_k ] + e_N^T P e_N
Projected Gradient Descent (PGD) evaluates the adjoint costate vector backward in time:
    lambda_k = A^T * lambda_{k+1} + 2 * Q * (x_k - r_k)
and projects actuator moves within physical valve bounds [0.0% .. 100.0%] subject to slew rate limits.
*)

(* Generate Reference Trajectory across the 10-step prediction horizon *)
FOR iHorizonStep := 0 TO N_HORIZON DO
    (* Calculate target pressure per cylinder based on nominal blankholder recipe *)
    rTempSum := (rTargetBlankHolderForce_kN / 4.0) / (rPistonArea_cm2 * 0.010);
    IF rTempSum < 15.0 THEN
        rTempSum := 15.0; (* Pre-charge floor pressure [bar] *)
    ELSIF rTempSum > 300.0 THEN
        rTempSum := 300.0; (* Hydraulic ceiling limit [bar] *)
    END_IF;

    (* Apply asymmetric tooling offset compensation to balance anticipated drawing draw-in *)
    r_MPC_Ref[iHorizonStep, 0] := rTempSum * 1.050; (* FL bias *)
    r_MPC_Ref[iHorizonStep, 1] := rTempSum * 0.950; (* FR bias *)
    r_MPC_Ref[iHorizonStep, 2] := rTempSum * 1.020; (* RL bias *)
    r_MPC_Ref[iHorizonStep, 3] := rTempSum * 0.980; (* RR bias *)
END_FOR;

(* Initialize MPC Predicted State at step 0 with validated state vector *)
x_MPC_Pred[0, 0] := x_State[0];
x_MPC_Pred[0, 1] := x_State[1];
x_MPC_Pred[0, 2] := x_State[2];
x_MPC_Pred[0, 3] := x_State[3];

(* Seed initial control trajectory from previous solution warm start *)
FOR iHorizonStep := 0 TO 8 DO
    u_MPC_Pred[iHorizonStep, 0] := u_MPC_Pred[iHorizonStep + 1, 0];
    u_MPC_Pred[iHorizonStep, 1] := u_MPC_Pred[iHorizonStep + 1, 1];
    u_MPC_Pred[iHorizonStep, 2] := u_MPC_Pred[iHorizonStep + 1, 2];
    u_MPC_Pred[iHorizonStep, 3] := u_MPC_Pred[iHorizonStep + 1, 3];
END_FOR;
u_MPC_Pred[9, 0] := u_MPC_Pred[8, 0];
u_MPC_Pred[9, 1] := u_MPC_Pred[8, 1];
u_MPC_Pred[9, 2] := u_MPC_Pred[8, 2];
u_MPC_Pred[9, 3] := u_MPC_Pred[8, 3];

(* ------------------------------------------------------------------------- *)
(* Projected Gradient Descent Optimization Loops (MAX_PGD_ITER = 3)          *)
(* ------------------------------------------------------------------------- *)
FOR iIter := 1 TO MAX_PGD_ITER DO

    (* Step 1: Forward State Trajectory Simulation over N=10 Horizon *)
    FOR iHorizonStep := 0 TO 9 DO
        FOR iRow := 0 TO 3 DO
            rTempSum := (A_Matrix[iRow, 0] * x_MPC_Pred[iHorizonStep, 0])
                      + (A_Matrix[iRow, 1] * x_MPC_Pred[iHorizonStep, 1])
                      + (A_Matrix[iRow, 2] * x_MPC_Pred[iHorizonStep, 2])
                      + (A_Matrix[iRow, 3] * x_MPC_Pred[iHorizonStep, 3])
                      + (B_Matrix[iRow, 0] * u_MPC_Pred[iHorizonStep, 0])
                      + (B_Matrix[iRow, 1] * u_MPC_Pred[iHorizonStep, 1])
                      + (B_Matrix[iRow, 2] * u_MPC_Pred[iHorizonStep, 2])
                      + (B_Matrix[iRow, 3] * u_MPC_Pred[iHorizonStep, 3]);

            (* Hydraulic safety physical state saturation *)
            IF rTempSum < 5.0 THEN
                rTempSum := 5.0;
            ELSIF rTempSum > 330.0 THEN
                rTempSum := 330.0;
            END_IF;
            x_MPC_Pred[iHorizonStep + 1, iRow] := rTempSum;
        END_FOR;
    END_FOR;

    (* Step 2: Backward Adjoint Costate Vector Calculation *)
    (* Terminal Costate: lambda_N = 2 * P * (x_N - r_N) *)
    FOR iRow := 0 TO 3 DO
        lambda_Costate[10, iRow] := 2.0 * P_Terminal[iRow] * (x_MPC_Pred[10, iRow] - r_MPC_Ref[10, iRow]);
    END_FOR;

    (* Recursive Backward Propagation: lambda_k = A^T * lambda_{k+1} + 2 * Q * (x_k - r_k) *)
    FOR iHorizonStep := 9 TO 0 BY -1 DO
        FOR iRow := 0 TO 3 DO
            rTempSum := (A_Matrix[0, iRow] * lambda_Costate[iHorizonStep + 1, 0])
                      + (A_Matrix[1, iRow] * lambda_Costate[iHorizonStep + 1, 1])
                      + (A_Matrix[2, iRow] * lambda_Costate[iHorizonStep + 1, 2])
                      + (A_Matrix[3, iRow] * lambda_Costate[iHorizonStep + 1, 3])
                      + (2.0 * Q_Weight[iRow] * (x_MPC_Pred[iHorizonStep, iRow] - r_MPC_Ref[iHorizonStep, iRow]));
            lambda_Costate[iHorizonStep, iRow] := rTempSum;
        END_FOR;
    END_FOR;

    (* Step 3: Gradient Evaluation and Projected Gradient Descent Step *)
    FOR iHorizonStep := 0 TO 9 DO
        FOR iCol := 0 TO 3 DO
            (* Gradient of stage cost: grad = 2*R*u + B^T * lambda_{k+1} + 2*S*(u_k - u_{k-1}) *)
            IF iHorizonStep = 0 THEN
                rTempDelta := u_MPC_Pred[0, iCol] - u_Prev[iCol];
            ELSE
                rTempDelta := u_MPC_Pred[iHorizonStep, iCol] - u_MPC_Pred[iHorizonStep - 1, iCol];
            END_IF;

            rTempGrad := (2.0 * R_Weight[iCol] * u_MPC_Pred[iHorizonStep, iCol])
                       + (B_Matrix[0, iCol] * lambda_Costate[iHorizonStep + 1, 0])
                       + (B_Matrix[1, iCol] * lambda_Costate[iHorizonStep + 1, 1])
                       + (B_Matrix[2, iCol] * lambda_Costate[iHorizonStep + 1, 2])
                       + (B_Matrix[3, iCol] * lambda_Costate[iHorizonStep + 1, 3])
                       + (2.0 * S_RateWeight[iCol] * rTempDelta);

            u_Gradient[iHorizonStep, iCol] := rTempGrad;

            (* Update control input along negative gradient direction *)
            u_MPC_Pred[iHorizonStep, iCol] := u_MPC_Pred[iHorizonStep, iCol] - (rStepSize_Alpha * rTempGrad);

            (* Project onto convex control admissible set: 0.0% to 100.0% *)
            IF u_MPC_Pred[iHorizonStep, iCol] < 0.0 THEN
                u_MPC_Pred[iHorizonStep, iCol] := 0.0;
            ELSIF u_MPC_Pred[iHorizonStep, iCol] > 100.0 THEN
                u_MPC_Pred[iHorizonStep, iCol] := 100.0;
            END_IF;
        END_FOR;
    END_FOR;

END_FOR;

(* Apply First Horizon Control Move u_0 with Maximum Slew Rate Enforcement *)
rMaxDeltaValve := rMaxValveSlew_pct_per_ms * (rCycleTime_s * 1000.0);

FOR iChannel := 0 TO 3 DO
    rTempDelta := u_MPC_Pred[0, iChannel] - u_Prev[iChannel];
    IF rTempDelta > rMaxDeltaValve THEN
        u_Cmd[iChannel] := u_Prev[iChannel] + rMaxDeltaValve;
    ELSIF rTempDelta < -rMaxDeltaValve THEN
        u_Cmd[iChannel] := u_Prev[iChannel] - rMaxDeltaValve;
    ELSE
        u_Cmd[iChannel] := u_MPC_Pred[0, iChannel];
    END_IF;

    (* Absolute hardware spool safety clamps *)
    IF u_Cmd[iChannel] < 0.0 THEN
        u_Cmd[iChannel] := 0.0;
    ELSIF u_Cmd[iChannel] > 100.0 THEN
        u_Cmd[iChannel] := 100.0;
    END_IF;
END_FOR;
"""
    parts.append(phase3)

    # -------------------------------------------------------------------------
    # CODE BODY: PHASE 4 — 14-STAGE DETERMINISTIC PACKML FSM
    # -------------------------------------------------------------------------
    phase4 = """
(*
====================================================================================================
PHASE 4: 14-STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE (ISA-TR88 PackML)
====================================================================================================
Governs the complete cyber-physical stamping press cycle:
- Top Dead Center (TDC) rest hold, safety perimeter and accumulator verification
- Pre-acceleration cushion synchronization matching downward punch velocity
- Rapid servo slide approach under 5th-order jerk-limited polynomial curve
- High-tonnage deep drawing forming with dynamic 4-cylinder eccentric load balancing
- Bottom Dead Center (BDC) coining dwell (180 deg crank angle)
- Fast controlled hydraulic decompression venting
- Cushion hold-down and controlled part stripping lift
- Part transfer presentation and rapid regenerative slide ascent to TDC
*)

(* Global Fault Trip Condition *)
IF (bAlarm_Press_FL_HH OR bAlarm_Press_FR_HH OR bAlarm_Press_RL_HH OR bAlarm_Press_RR_HH
    OR bAlarm_Tonnage_HH OR bAlarm_Tilt_Pitch_HH OR bAlarm_Tilt_Roll_HH
    OR bAlarm_SupplyPress_LL OR bAlarm_OilTemp_HH OR (NOT bEmergencyStopOk)) THEN
    iPressFSM_State := STATE_EMERGENCY_FAULT_HOLD;
END_IF;

(* Advance active state residency timer *)
rStateTimer_s := rStateTimer_s + rCycleTime_s;

CASE iPressFSM_State OF

    (* --------------------------------------------------------------------- *)
    (* STATE 10: TOP DEAD CENTER HOLD (TDC PARK)                             *)
    (* --------------------------------------------------------------------- *)
    STATE_TDC_HOLD:
        bReadyForCycle := bSafetyGateClosed AND bEmergencyStopOk AND (rHydraulicSupplyPressure_bar >= 220.0);
        bCycleActive := FALSE;
        bStrokeCompleted := FALSE;
        bEmergencyStopTriggered := FALSE;

        (* Reset cycle peak telemetry accumulators *)
        rCycleTonnagePeak_kN := 0.0;
        rCycleMinHydraulicSupply_bar := rHydraulicSupplyPressure_bar;
        rCycleMaxEccentricPitch_mrad := 0.0;
        rCycleMaxEccentricRoll_mrad := 0.0;

        (* Servo slide stationary holding position at TDC *)
        rSlideVelocitySetpoint_pct := 0.0;
        rSlideBrakeCommand_pct := 100.0; (* Mechanical holding brake locked *)

        (* Cushion cylinders retracted against upper mechanical bed stop *)
        rServoValveCmd_FL_pct := 5.0;
        rServoValveCmd_FR_pct := 5.0;
        rServoValveCmd_RL_pct := 5.0;
        rServoValveCmd_RR_pct := 5.0;

        (* Manual Jog Handling while at TDC in Setup Mode *)
        IF bManualJogForward AND (NOT bAutoCycleStart) AND bSafetyGateClosed THEN
            rSlideVelocitySetpoint_pct := 5.0; (* 5% crawl descent *)
            rSlideBrakeCommand_pct := 0.0;
        ELSIF bManualJogReverse AND (NOT bAutoCycleStart) AND bSafetyGateClosed THEN
            rSlideVelocitySetpoint_pct := -5.0; (* 5% crawl ascent *)
            rSlideBrakeCommand_pct := 0.0;
        END_IF;

        IF bEnable AND bAutoCycleStart AND bReadyForCycle THEN
            rStateTimer_s := 0.0;
            rCycleDurationTimer_s := 0.0;
            iPressFSM_State := STATE_SAFETY_INTERLOCK_VERIFY;
        ELSE
            iPressFSM_State := STATE_TDC_HOLD;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 12: SAFETY INTERLOCK AND HYDRAULIC ACCUMULATOR VERIFICATION     *)
    (* --------------------------------------------------------------------- *)
    STATE_SAFETY_INTERLOCK_VERIFY:
        bReadyForCycle := TRUE;
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 0.0;
        rSlideBrakeCommand_pct := 100.0;

        (* In-die laser sensor blank nesting verification *)
        bPartSeatedConfirmed := (ABS(rDieProtection_LaserDistance_mm - 50.0) <= rDieProtectionTolerance_mm);

        (* Confirm accumulator bank charged to operational threshold *)
        IF (rHydraulicSupplyPressure_bar >= 240.0) AND (rHydraulicOilTemp_DegC >= 25.0) AND (rHydraulicOilTemp_DegC <= 60.0) AND bPartSeatedConfirmed THEN
            IF rStateTimer_s >= 0.050 THEN
                rStateTimer_s := 0.0;
                iPressFSM_State := STATE_PRE_ACCELERATION_SYNC;
            ELSE
                iPressFSM_State := STATE_SAFETY_INTERLOCK_VERIFY;
            END_IF;
        ELSE
            IF rStateTimer_s >= 2.0 THEN
                iPressFSM_State := STATE_EMERGENCY_FAULT_HOLD;
            ELSE
                iPressFSM_State := STATE_SAFETY_INTERLOCK_VERIFY;
            END_IF;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 15: CUSHION PRE-ACCELERATION SYNCHRONIZATION                    *)
    (* Pre-accelerate cushion cylinders downward prior to upper punch impact  *)
    (* to eliminate violent metal shock and acoustic bang at touch.          *)
    (* --------------------------------------------------------------------- *)
    STATE_PRE_ACCELERATION_SYNC:
        bCycleActive := TRUE;
        rSlideBrakeCommand_pct := 0.0; (* Release holding brakes *)
        rSlideVelocitySetpoint_pct := 35.0; (* Initial slide downward descent *)

        (* Cushion downward pre-stroke velocity tracking *)
        rServoValveCmd_FL_pct := 25.0;
        rServoValveCmd_FR_pct := 25.0;
        rServoValveCmd_RL_pct := 25.0;
        rServoValveCmd_RR_pct := 25.0;

        IF (rSlidePosition_Actual_mm <= (rTouchPoint_mm + rCushionPreAccelerationTravel_mm)) OR (rStateTimer_s >= 0.400) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_RAPID_APPROACH;
        ELSE
            iPressFSM_State := STATE_PRE_ACCELERATION_SYNC;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 20: RAPID DESCENT APPROACH                                      *)
    (* 5th-order jerk-limited trajectory profile descending toward blank     *)
    (* --------------------------------------------------------------------- *)
    STATE_RAPID_APPROACH:
        bCycleActive := TRUE;
        rProfile_T := 0.650;
        rProfile_tau := MIN(1.0, MAX(0.0, rStateTimer_s / rProfile_T));
        (* 5th-order polynomial: s(tau) = 10*tau^3 - 15*tau^4 + 6*tau^5 *)
        rSlideSpeedRef_mms := 400.0 * ((10.0 * rProfile_tau * rProfile_tau * rProfile_tau)
                                     - (15.0 * rProfile_tau * rProfile_tau * rProfile_tau * rProfile_tau)
                                     + (6.0 * rProfile_tau * rProfile_tau * rProfile_tau * rProfile_tau * rProfile_tau));
        rSlideVelocitySetpoint_pct := MIN(100.0, (rSlideSpeedRef_mms / 500.0) * 100.0);

        rServoValveCmd_FL_pct := 20.0;
        rServoValveCmd_FR_pct := 20.0;
        rServoValveCmd_RL_pct := 20.0;
        rServoValveCmd_RR_pct := 20.0;

        IF (rSlidePosition_Actual_mm <= (rTouchPoint_mm + 15.0)) OR (rProfile_tau >= 1.0) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_DIE_ENGAGEMENT_TOUCH;
        ELSE
            iPressFSM_State := STATE_RAPID_APPROACH;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 25: DIE ENGAGEMENT TOUCH IMPACT TRANSITION                      *)
    (* Synchronize punch velocity to match blank holder cushion precisely    *)
    (* --------------------------------------------------------------------- *)
    STATE_DIE_ENGAGEMENT_TOUCH:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 20.0; (* Decelerate to soft impact velocity *)

        (* Pre-load cushion cylinders to recipe contact pressure *)
        rServoValveCmd_FL_pct := 40.0;
        rServoValveCmd_FR_pct := 40.0;
        rServoValveCmd_RL_pct := 40.0;
        rServoValveCmd_RR_pct := 40.0;

        IF (rTotalVotedTonnage_kN >= 250.0) OR (rSlidePosition_Actual_mm <= rTouchPoint_mm) OR (rStateTimer_s >= 0.150) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_TONNAGE_FORMING;
        ELSE
            iPressFSM_State := STATE_DIE_ENGAGEMENT_TOUCH;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 30: HIGH-TONNAGE FORMING WITH DYNAMIC ECCENTRIC TILT BALANCING   *)
    (* Main deep drawing stroke: punch draws sheet metal into lower die      *)
    (* MPC actively modulates 4 Moog valves to counteract eccentric moments  *)
    (* --------------------------------------------------------------------- *)
    STATE_TONNAGE_FORMING:
        bCycleActive := TRUE;
        rFormingTravel_mm := rTouchPoint_mm - rSlidePosition_Actual_mm;
        rSlideVelocitySetpoint_pct := 45.0; (* Controlled constant draw velocity *)

        (* Direct assignment of MPC projected control commands with tilt feedforward *)
        rServoValveCmd_FL_pct := u_Cmd[0] + (rEccentricTilt_Pitch_mrad * 3.50) + (rEccentricTilt_Roll_mrad * 2.80);
        rServoValveCmd_FR_pct := u_Cmd[1] + (rEccentricTilt_Pitch_mrad * 3.50) - (rEccentricTilt_Roll_mrad * 2.80);
        rServoValveCmd_RL_pct := u_Cmd[2] - (rEccentricTilt_Pitch_mrad * 3.50) + (rEccentricTilt_Roll_mrad * 2.80);
        rServoValveCmd_RR_pct := u_Cmd[3] - (rEccentricTilt_Pitch_mrad * 3.50) - (rEccentricTilt_Roll_mrad * 2.80);

        (* Clamp valve commands within safe hardware limits *)
        rServoValveCmd_FL_pct := MIN(100.0, MAX(0.0, rServoValveCmd_FL_pct));
        rServoValveCmd_FR_pct := MIN(100.0, MAX(0.0, rServoValveCmd_FR_pct));
        rServoValveCmd_RL_pct := MIN(100.0, MAX(0.0, rServoValveCmd_RL_pct));
        rServoValveCmd_RR_pct := MIN(100.0, MAX(0.0, rServoValveCmd_RR_pct));

        (* Peak Telemetry Tracking *)
        IF rTotalVotedTonnage_kN > rCycleTonnagePeak_kN THEN
            rCycleTonnagePeak_kN := rTotalVotedTonnage_kN;
        END_IF;
        IF rHydraulicSupplyPressure_bar < rCycleMinHydraulicSupply_bar THEN
            rCycleMinHydraulicSupply_bar := rHydraulicSupplyPressure_bar;
        END_IF;
        IF ABS(rEccentricTilt_Pitch_mrad) > rCycleMaxEccentricPitch_mrad THEN
            rCycleMaxEccentricPitch_mrad := ABS(rEccentricTilt_Pitch_mrad);
        END_IF;
        IF ABS(rEccentricTilt_Roll_mrad) > rCycleMaxEccentricRoll_mrad THEN
            rCycleMaxEccentricRoll_mrad := ABS(rEccentricTilt_Roll_mrad);
        END_IF;

        IF (rEccentricCrankAngle_Deg >= 178.0) OR (rSlidePosition_Actual_mm <= (rBottomDeadCenter_mm + 2.0)) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_BDC_BOTTOM_DEAD_CENTER;
        ELSE
            iPressFSM_State := STATE_TONNAGE_FORMING;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 35: BOTTOM DEAD CENTER (BDC) COINING SIZING DWELL               *)
    (* Hold full coining tonnage for 35 ms to calibrate panel dimensions     *)
    (* --------------------------------------------------------------------- *)
    STATE_BDC_BOTTOM_DEAD_CENTER:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 0.0; (* Zero forward velocity at kinematic reversal *)

        rServoValveCmd_FL_pct := u_Cmd[0];
        rServoValveCmd_FR_pct := u_Cmd[1];
        rServoValveCmd_RL_pct := u_Cmd[2];
        rServoValveCmd_RR_pct := u_Cmd[3];

        IF (rStateTimer_s >= 0.035) OR (rEccentricCrankAngle_Deg >= 182.0) THEN
            rStateTimer_s := 0.0;
            rDecompressionTimer_s := 0.0;
            iPressFSM_State := STATE_DECOMPRESSION_RELIEF;
        ELSE
            iPressFSM_State := STATE_BDC_BOTTOM_DEAD_CENTER;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 40: FAST CONTROLLED DECOMPRESSION RELIEF                        *)
    (* Decompress 4 cushion cylinders from 280 bar to 15 bar in 25 ms        *)
    (* to avoid catastrophic reverse hydraulic shock and pipe rupture.       *)
    (* --------------------------------------------------------------------- *)
    STATE_DECOMPRESSION_RELIEF:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 15.0; (* Slide begins slow ascent *)
        rDecompressionTimer_s := rDecompressionTimer_s + rCycleTime_s;

        (* Open proportional relief path in controlled fashion *)
        rServoValveCmd_FL_pct := 80.0;
        rServoValveCmd_FR_pct := 80.0;
        rServoValveCmd_RL_pct := 80.0;
        rServoValveCmd_RR_pct := 80.0;

        IF (rVoted_FL_Press_bar <= 25.0) AND (rVoted_FR_Press_bar <= 25.0) AND (rVoted_RL_Press_bar <= 25.0) AND (rVoted_RR_Press_bar <= 25.0) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_CUSHION_HOLD_POSITION;
        ELSIF rDecompressionTimer_s >= 0.045 THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_CUSHION_HOLD_POSITION;
        ELSE
            iPressFSM_State := STATE_DECOMPRESSION_RELIEF;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 45: CUSHION HOLD AT BOTTOM TRAVEL                               *)
    (* Lock cushion at bottom dead travel while slide punch retracts upward  *)
    (* --------------------------------------------------------------------- *)
    STATE_CUSHION_HOLD_POSITION:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 50.0; (* Slide accelerates upward *)

        (* Maintain low hold-down pressure *)
        rServoValveCmd_FL_pct := 10.0;
        rServoValveCmd_FR_pct := 10.0;
        rServoValveCmd_RL_pct := 10.0;
        rServoValveCmd_RR_pct := 10.0;

        IF (rSlidePosition_Actual_mm >= (rBottomDeadCenter_mm + 120.0)) OR (rStateTimer_s >= 0.250) THEN
            rStateTimer_s := 0.0;
            rStrippingTimer_s := 0.0;
            iPressFSM_State := STATE_CONTROLLED_STRIP;
        ELSE
            iPressFSM_State := STATE_CUSHION_HOLD_POSITION;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 50: CONTROLLED PART STRIPPING FROM DIE CAVITY                   *)
    (* Cushion gently lifts blank holder at 50 mm/s stripping panel          *)
    (* --------------------------------------------------------------------- *)
    STATE_CONTROLLED_STRIP:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 70.0;
        rStrippingTimer_s := rStrippingTimer_s + rCycleTime_s;

        (* Controlled cushion lift flow *)
        rServoValveCmd_FL_pct := 45.0;
        rServoValveCmd_FR_pct := 45.0;
        rServoValveCmd_RL_pct := 45.0;
        rServoValveCmd_RR_pct := 45.0;

        IF (rCushionMeanDisplacement_mm >= -5.0) OR (rStrippingTimer_s >= 0.450) THEN
            rStateTimer_s := 0.0;
            rEjectionTimer_s := 0.0;
            iPressFSM_State := STATE_PART_LIFT_EJECTION;
        ELSE
            iPressFSM_State := STATE_CONTROLLED_STRIP;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 55: PART LIFT EJECTION PRESENTATION                             *)
    (* Auxiliary lifters present stamping to crossbar automation grippers    *)
    (* --------------------------------------------------------------------- *)
    STATE_PART_LIFT_EJECTION:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 85.0;
        rEjectionTimer_s := rEjectionTimer_s + rCycleTime_s;

        rServoValveCmd_FL_pct := 10.0;
        rServoValveCmd_FR_pct := 10.0;
        rServoValveCmd_RL_pct := 10.0;
        rServoValveCmd_RR_pct := 10.0;

        IF (rDieProtection_LaserDistance_mm >= 45.0) OR (rEjectionTimer_s >= 0.200) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_RETURN_ASCENT;
        ELSE
            iPressFSM_State := STATE_PART_LIFT_EJECTION;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 60: RAPID SLIDE RETURN ASCENT                                   *)
    (* Twin S120 servo motors drive slide to maximum rated velocity (500mm/s)*)
    (* --------------------------------------------------------------------- *)
    STATE_RETURN_ASCENT:
        bCycleActive := TRUE;
        rSlideVelocitySetpoint_pct := 100.0; (* Full speed upward return *)

        rServoValveCmd_FL_pct := 5.0;
        rServoValveCmd_FR_pct := 5.0;
        rServoValveCmd_RL_pct := 5.0;
        rServoValveCmd_RR_pct := 5.0;

        IF (rSlidePosition_Actual_mm >= (rSlideStrokeLength_mm - 60.0)) OR (rEccentricCrankAngle_Deg >= 340.0) THEN
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_CYCLE_DECELERATION_STOP;
        ELSE
            iPressFSM_State := STATE_RETURN_ASCENT;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 65: CYCLE REGENERATIVE DECELERATION AND STOP AT TDC             *)
    (* Smooth deceleration to zero velocity, parking precisely at 0.00 deg   *)
    (* --------------------------------------------------------------------- *)
    STATE_CYCLE_DECELERATION_STOP:
        bCycleActive := TRUE;
        rProfile_T := 0.350;
        rProfile_tau := MIN(1.0, MAX(0.0, rStateTimer_s / rProfile_T));
        rSlideVelocitySetpoint_pct := MAX(0.0, 100.0 * (1.0 - rProfile_tau));

        rServoValveCmd_FL_pct := 0.0;
        rServoValveCmd_FR_pct := 0.0;
        rServoValveCmd_RL_pct := 0.0;
        rServoValveCmd_RR_pct := 0.0;

        IF (rProfile_tau >= 1.0) OR (rSlidePosition_Actual_mm >= (rSlideStrokeLength_mm - 2.0)) THEN
            bStrokeCompleted := TRUE;
            bCycleActive := FALSE;
            rStateTimer_s := 0.0;
            iPressFSM_State := STATE_TDC_HOLD;
        ELSE
            iPressFSM_State := STATE_CYCLE_DECELERATION_STOP;
        END_IF;

    (* --------------------------------------------------------------------- *)
    (* STATE 99: EMERGENCY FAULT HOLD LOCK                                   *)
    (* Safe state: de-energize proportional valves, apply mechanical brakes  *)
    (* --------------------------------------------------------------------- *)
    STATE_EMERGENCY_FAULT_HOLD:
        bReadyForCycle := FALSE;
        bCycleActive := FALSE;
        bEmergencyStopTriggered := TRUE;
        rSlideVelocitySetpoint_pct := 0.0;
        rSlideBrakeCommand_pct := 100.0; (* Full mechanical safety brake lock *)

        (* Moog proportional valves command zero flow fail-safe *)
        rServoValveCmd_FL_pct := 0.0;
        rServoValveCmd_FR_pct := 0.0;
        rServoValveCmd_RL_pct := 0.0;
        rServoValveCmd_RR_pct := 0.0;

        IF bResetAlarms AND bSafetyGateClosed AND bEmergencyStopOk AND (NOT bAlarm_Press_FL_HH) AND (NOT bAlarm_Press_FR_HH) AND (NOT bAlarm_Press_RL_HH) AND (NOT bAlarm_Press_RR_HH) AND (NOT bAlarm_Tonnage_HH) THEN
            rStateTimer_s := 0.0;
            bEmergencyStopTriggered := FALSE;
            iPressFSM_State := STATE_TDC_HOLD;
        ELSE
            iPressFSM_State := STATE_EMERGENCY_FAULT_HOLD;
        END_IF;

ELSE
    (* Fallback failsafe trap *)
    iPressFSM_State := STATE_EMERGENCY_FAULT_HOLD;
END_CASE;
"""
    parts.append(phase4)

    # -------------------------------------------------------------------------
    # CODE BODY: PHASE 5 — ISA-18.2 ALARMS & BIT-PACKED STATUS WORDS
    # -------------------------------------------------------------------------
    phase5 = """
(*
====================================================================================================
PHASE 5: ISA-18.2 MULTI-TIER ALARMS & 32-BIT BIT-PACKED STATUS WORDS
====================================================================================================
Rigorous implementation of ANSI/ISA-18.2 alarm management with deadband hysteresis:
- High-High (HH) Critical Trip: Immediate press cycle interrupt and valve shutoff
- High (H) Warning: Non-latching telemetry advisory indicating process excursion
- Low (L) Warning: Pressure or temperature falling below nominal control envelope
- Low-Low (LL) Critical Trip: Immediate hydraulic cavitation prevention shutdown
- 5.0 bar / 20.0 kN / 0.05 mrad deadband hysteresis prevents chatter at trip boundaries.
All status and alarm bits are packed into standard 32-bit DWORDs for SCADA/MES polling.
*)

(* ------------------------------------------------------------------------- *)
(* FL Cylinder Pressure Alarms with Deadband Hysteresis                      *)
(* ------------------------------------------------------------------------- *)
IF rVoted_FL_Press_bar >= rPress_HH_Limit_bar THEN
    bAlarm_Press_FL_HH := TRUE;
ELSIF rVoted_FL_Press_bar <= (rPress_HH_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_FL_HH := FALSE;
END_IF;

IF rVoted_FL_Press_bar >= rPress_H_Limit_bar THEN
    bAlarm_Press_FL_H := TRUE;
ELSIF rVoted_FL_Press_bar <= (rPress_H_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_FL_H := FALSE;
END_IF;

IF rVoted_FL_Press_bar <= rPress_LL_Limit_bar THEN
    bAlarm_Press_FL_LL := TRUE;
ELSIF rVoted_FL_Press_bar >= (rPress_LL_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_FL_LL := FALSE;
END_IF;

IF rVoted_FL_Press_bar <= rPress_L_Limit_bar THEN
    bAlarm_Press_FL_L := TRUE;
ELSIF rVoted_FL_Press_bar >= (rPress_L_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_FL_L := FALSE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* FR Cylinder Pressure Alarms with Deadband Hysteresis                      *)
(* ------------------------------------------------------------------------- *)
IF rVoted_FR_Press_bar >= rPress_HH_Limit_bar THEN
    bAlarm_Press_FR_HH := TRUE;
ELSIF rVoted_FR_Press_bar <= (rPress_HH_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_FR_HH := FALSE;
END_IF;

IF rVoted_FR_Press_bar >= rPress_H_Limit_bar THEN
    bAlarm_Press_FR_H := TRUE;
ELSIF rVoted_FR_Press_bar <= (rPress_H_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_FR_H := FALSE;
END_IF;

IF rVoted_FR_Press_bar <= rPress_LL_Limit_bar THEN
    bAlarm_Press_FR_LL := TRUE;
ELSIF rVoted_FR_Press_bar >= (rPress_LL_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_FR_LL := FALSE;
END_IF;

IF rVoted_FR_Press_bar <= rPress_L_Limit_bar THEN
    bAlarm_Press_FR_L := TRUE;
ELSIF rVoted_FR_Press_bar >= (rPress_L_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_FR_L := FALSE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* RL Cylinder Pressure Alarms with Deadband Hysteresis                      *)
(* ------------------------------------------------------------------------- *)
IF rVoted_RL_Press_bar >= rPress_HH_Limit_bar THEN
    bAlarm_Press_RL_HH := TRUE;
ELSIF rVoted_RL_Press_bar <= (rPress_HH_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_RL_HH := FALSE;
END_IF;

IF rVoted_RL_Press_bar >= rPress_H_Limit_bar THEN
    bAlarm_Press_RL_H := TRUE;
ELSIF rVoted_RL_Press_bar <= (rPress_H_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_RL_H := FALSE;
END_IF;

IF rVoted_RL_Press_bar <= rPress_LL_Limit_bar THEN
    bAlarm_Press_RL_LL := TRUE;
ELSIF rVoted_RL_Press_bar >= (rPress_LL_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_RL_LL := FALSE;
END_IF;

IF rVoted_RL_Press_bar <= rPress_L_Limit_bar THEN
    bAlarm_Press_RL_L := TRUE;
ELSIF rVoted_RL_Press_bar >= (rPress_L_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_RL_L := FALSE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* RR Cylinder Pressure Alarms with Deadband Hysteresis                      *)
(* ------------------------------------------------------------------------- *)
IF rVoted_RR_Press_bar >= rPress_HH_Limit_bar THEN
    bAlarm_Press_RR_HH := TRUE;
ELSIF rVoted_RR_Press_bar <= (rPress_HH_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_RR_HH := FALSE;
END_IF;

IF rVoted_RR_Press_bar >= rPress_H_Limit_bar THEN
    bAlarm_Press_RR_H := TRUE;
ELSIF rVoted_RR_Press_bar <= (rPress_H_Limit_bar - rPressDeadband_bar) THEN
    bAlarm_Press_RR_H := FALSE;
END_IF;

IF rVoted_RR_Press_bar <= rPress_LL_Limit_bar THEN
    bAlarm_Press_RR_LL := TRUE;
ELSIF rVoted_RR_Press_bar >= (rPress_LL_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_RR_LL := FALSE;
END_IF;

IF rVoted_RR_Press_bar <= rPress_L_Limit_bar THEN
    bAlarm_Press_RR_L := TRUE;
ELSIF rVoted_RR_Press_bar >= (rPress_L_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_Press_RR_L := FALSE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* Press Structural Total Tonnage Alarms with Deadband Hysteresis            *)
(* ------------------------------------------------------------------------- *)
IF rVoted_SlideTonnage_kN >= rTonnage_HH_Limit_kN THEN
    bAlarm_Tonnage_HH := TRUE;
ELSIF rVoted_SlideTonnage_kN <= (rTonnage_HH_Limit_kN - rTonnageDeadband_kN) THEN
    bAlarm_Tonnage_HH := FALSE;
END_IF;

IF rVoted_SlideTonnage_kN >= rTonnage_H_Limit_kN THEN
    bAlarm_Tonnage_H := TRUE;
ELSIF rVoted_SlideTonnage_kN <= (rTonnage_H_Limit_kN - rTonnageDeadband_kN) THEN
    bAlarm_Tonnage_H := FALSE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* Slide Bolster Angular Eccentric Tilt Alarms (Pitch & Roll)                *)
(* ------------------------------------------------------------------------- *)
IF ABS(rEccentricTilt_Pitch_mrad) >= rTilt_HH_Limit_mrad THEN
    bAlarm_Tilt_Pitch_HH := TRUE;
ELSIF ABS(rEccentricTilt_Pitch_mrad) <= (rTilt_HH_Limit_mrad - rTiltDeadband_mrad) THEN
    bAlarm_Tilt_Pitch_HH := FALSE;
END_IF;

IF ABS(rEccentricTilt_Pitch_mrad) >= rTilt_H_Limit_mrad THEN
    bAlarm_Tilt_Pitch_H := TRUE;
ELSIF ABS(rEccentricTilt_Pitch_mrad) <= (rTilt_H_Limit_mrad - rTiltDeadband_mrad) THEN
    bAlarm_Tilt_Pitch_H := FALSE;
END_IF;

IF ABS(rEccentricTilt_Roll_mrad) >= rTilt_HH_Limit_mrad THEN
    bAlarm_Tilt_Roll_HH := TRUE;
ELSIF ABS(rEccentricTilt_Roll_mrad) <= (rTilt_HH_Limit_mrad - rTiltDeadband_mrad) THEN
    bAlarm_Tilt_Roll_HH := FALSE;
END_IF;

IF ABS(rEccentricTilt_Roll_mrad) >= rTilt_H_Limit_mrad THEN
    bAlarm_Tilt_Roll_H := TRUE;
ELSIF ABS(rEccentricTilt_Roll_mrad) <= (rTilt_H_Limit_mrad - rTiltDeadband_mrad) THEN
    bAlarm_Tilt_Roll_H := FALSE;
END_IF;

(* ------------------------------------------------------------------------- *)
(* Hydraulic Supply Pressure and Reservoir Oil Temperature Alarms           *)
(* ------------------------------------------------------------------------- *)
IF rHydraulicSupplyPressure_bar <= rSupplyPress_LL_Limit_bar THEN
    bAlarm_SupplyPress_LL := TRUE;
ELSIF rHydraulicSupplyPressure_bar >= (rSupplyPress_LL_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_SupplyPress_LL := FALSE;
END_IF;

IF rHydraulicSupplyPressure_bar <= rSupplyPress_L_Limit_bar THEN
    bAlarm_SupplyPress_L := TRUE;
ELSIF rHydraulicSupplyPressure_bar >= (rSupplyPress_L_Limit_bar + rPressDeadband_bar) THEN
    bAlarm_SupplyPress_L := FALSE;
END_IF;

IF rHydraulicOilTemp_DegC >= rOilTemp_HH_Limit_DegC THEN
    bAlarm_OilTemp_HH := TRUE;
ELSIF rHydraulicOilTemp_DegC <= (rOilTemp_HH_Limit_DegC - rOilTempDeadband_DegC) THEN
    bAlarm_OilTemp_HH := FALSE;
END_IF;

IF rHydraulicOilTemp_DegC >= rOilTemp_H_Limit_DegC THEN
    bAlarm_OilTemp_H := TRUE;
ELSIF rHydraulicOilTemp_DegC <= (rOilTemp_H_Limit_DegC - rOilTempDeadband_DegC) THEN
    bAlarm_OilTemp_H := FALSE;
END_IF;

IF rHydraulicOilTemp_DegC <= rOilTemp_LL_Limit_DegC THEN
    bAlarm_OilTemp_LL := TRUE;
ELSIF rHydraulicOilTemp_DegC >= (rOilTemp_LL_Limit_DegC + rOilTempDeadband_DegC) THEN
    bAlarm_OilTemp_LL := FALSE;
END_IF;

IF rHydraulicOilTemp_DegC <= rOilTemp_L_Limit_DegC THEN
    bAlarm_OilTemp_L := TRUE;
ELSIF rHydraulicOilTemp_DegC >= (rOilTemp_L_Limit_DegC + rOilTempDeadband_DegC) THEN
    bAlarm_OilTemp_L := FALSE;
END_IF;

(* Telemetry Output Assignments *)
rTieRodMeanStress_MPa := rTieRodNominalStress_MPa;
rTieRodMaxElongation_mm := rTieRodElongation_mm;
rTotalThrottlePower_kW := rThermalPowerDissipation_kW;
rCushionCockLevelPitch_mm := rCushionLevel_PitchTilt_mm;
rCushionCockLevelRoll_mm := rCushionLevel_RollTilt_mm;

(* ------------------------------------------------------------------------- *)
(* Pack 32-bit Bit-Packed Alarm Words                                        *)
(* ------------------------------------------------------------------------- *)
dwAlarmWord_HH := 16#00000000;
IF bAlarm_Press_FL_HH   THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000001; END_IF;
IF bAlarm_Press_FR_HH   THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000002; END_IF;
IF bAlarm_Press_RL_HH   THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000004; END_IF;
IF bAlarm_Press_RR_HH   THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000008; END_IF;
IF bAlarm_Tonnage_HH    THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000010; END_IF;
IF bAlarm_Tilt_Pitch_HH THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000020; END_IF;
IF bAlarm_Tilt_Roll_HH  THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000040; END_IF;
IF bAlarm_SupplyPress_LL THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000080; END_IF;
IF bAlarm_OilTemp_HH    THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000100; END_IF;
IF NOT bEmergencyStopOk THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000200; END_IF;

dwAlarmWord_H := 16#00000000;
IF bAlarm_Press_FL_H    THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000001; END_IF;
IF bAlarm_Press_FR_H    THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000002; END_IF;
IF bAlarm_Press_RL_H    THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000004; END_IF;
IF bAlarm_Press_RR_H    THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000008; END_IF;
IF bAlarm_Tonnage_H     THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000010; END_IF;
IF bAlarm_Tilt_Pitch_H  THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000020; END_IF;
IF bAlarm_Tilt_Roll_H   THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000040; END_IF;
IF bAlarm_OilTemp_H     THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000080; END_IF;

dwAlarmWord_L := 16#00000000;
IF bAlarm_Press_FL_L    THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000001; END_IF;
IF bAlarm_Press_FR_L    THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000002; END_IF;
IF bAlarm_Press_RL_L    THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000004; END_IF;
IF bAlarm_Press_RR_L    THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000008; END_IF;
IF bAlarm_SupplyPress_L THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000010; END_IF;
IF bAlarm_OilTemp_L     THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000020; END_IF;

dwAlarmWord_LL := 16#00000000;
IF bAlarm_Press_FL_LL   THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000001; END_IF;
IF bAlarm_Press_FR_LL   THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000002; END_IF;
IF bAlarm_Press_RL_LL   THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000004; END_IF;
IF bAlarm_Press_RR_LL   THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000008; END_IF;
IF bAlarm_OilTemp_LL    THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000010; END_IF;

(* ------------------------------------------------------------------------- *)
(* Pack 32-bit TMR Discrepancy Status Word                                   *)
(* ------------------------------------------------------------------------- *)
dwTMR_DiscrepancyWord := 16#00000000;
IF bTMR_FL_Degraded THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000001; END_IF;
IF bTMR_FL_Fault    THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000002; END_IF;
IF bTMR_FR_Degraded THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000004; END_IF;
IF bTMR_FR_Fault    THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000008; END_IF;
IF bTMR_RL_Degraded THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000010; END_IF;
IF bTMR_RL_Fault    THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000020; END_IF;
IF bTMR_RR_Degraded THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000040; END_IF;
IF bTMR_RR_Fault    THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000080; END_IF;
IF bTMR_Ton_Degraded THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000100; END_IF;
IF bTMR_Ton_Fault   THEN dwTMR_DiscrepancyWord := dwTMR_DiscrepancyWord OR 16#00000200; END_IF;

(* ------------------------------------------------------------------------- *)
(* Pack 32-bit Operational Status Word                                       *)
(* ------------------------------------------------------------------------- *)
dwStatusWord := 16#00000000;
IF bReadyForCycle               THEN dwStatusWord := dwStatusWord OR 16#00000001; END_IF;
IF bCycleActive                 THEN dwStatusWord := dwStatusWord OR 16#00000002; END_IF;
IF bStrokeCompleted             THEN dwStatusWord := dwStatusWord OR 16#00000004; END_IF;
IF bEmergencyStopTriggered      THEN dwStatusWord := dwStatusWord OR 16#00000008; END_IF;
IF iPressFSM_State = STATE_TDC_HOLD             THEN dwStatusWord := dwStatusWord OR 16#00000010; END_IF;
IF iPressFSM_State = STATE_TONNAGE_FORMING      THEN dwStatusWord := dwStatusWord OR 16#00000020; END_IF;
IF iPressFSM_State = STATE_BDC_BOTTOM_DEAD_CENTER THEN dwStatusWord := dwStatusWord OR 16#00000040; END_IF;
IF iPressFSM_State = STATE_CONTROLLED_STRIP     THEN dwStatusWord := dwStatusWord OR 16#00000080; END_IF;
IF (dwAlarmWord_HH <> 0)        THEN dwStatusWord := dwStatusWord OR 16#00010000; END_IF;
IF (dwAlarmWord_H <> 0)         THEN dwStatusWord := dwStatusWord OR 16#00020000; END_IF;
IF (dwTMR_DiscrepancyWord <> 0) THEN dwStatusWord := dwStatusWord OR 16#00040000; END_IF;

(* Store actuator commands for next-scan rate limiting *)
u_Prev[0] := rServoValveCmd_FL_pct;
u_Prev[1] := rServoValveCmd_FR_pct;
u_Prev[2] := rServoValveCmd_RL_pct;
u_Prev[3] := rServoValveCmd_RR_pct;
"""
    parts.append(phase5)

    # -------------------------------------------------------------------------
    # CLOSING DECLARATION
    # -------------------------------------------------------------------------
    closing = "END_FUNCTION_BLOCK\n"
    parts.append(closing)

    full_code = "\n".join(parts)
    return full_code

if __name__ == "__main__":
    code = generate_code()
    print("Generated code length:", len(code))
