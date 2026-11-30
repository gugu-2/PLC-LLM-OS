# Part 2: VAR Declarations
PART_2_VAR = """VAR
    (* ================================================================================================================ *)
    (* SECTION 1: DISCRETE DETERMINISTIC EXECUTION CONSTANTS & TIME BASE                                                *)
    (* ================================================================================================================ *)
    CYCLE_TIME_S : REAL := 0.001; (* Fixed millisecond deterministic PLC task execution cycle [s] *)
    bFirstRunComplete : BOOL := FALSE; (* First execution cycle cold-start initialization latch flag [boolean] *)

    (* Thermophysical Properties & Optical Constants of OFHC Copper at Wavelengths 450nm & 1070nm *)
    RHO_COPPER_KG_M3 : REAL := 8960.0; (* Solid oxygen-free high-conductivity copper density at 20 [deg C] [kg/m3] *)
    CP_COPPER_J_KG_K : REAL := 385.0; (* Solid copper specific isobaric heat capacity [J/kg/K] *)
    K_COPPER_W_M_K : REAL := 401.0; (* Solid copper thermal conductivity at room temperature [W/m/K] *)
    TLIQ_COPPER_DEGC : REAL := 1085.0; (* Pure copper liquidus melting transition temperature [deg C] *)
    TBOIL_COPPER_DEGC : REAL := 2562.0; (* Pure copper atmospheric boiling vaporization temperature [deg C] *)
    LH_FUSION_COPPER_J_KG : REAL := 205000.0; (* Latent heat of fusion required for phase transition [J/kg] *)
    ETA_BLUE_SOLID : REAL := 0.65; (* 450nm blue diode optical absorption in solid polished copper [-] *)
    ETA_BLUE_LIQUID : REAL := 0.68; (* 450nm blue diode optical absorption in molten liquid copper [-] *)
    ETA_IR_SOLID : REAL := 0.05; (* 1070nm NIR fiber optical absorption in solid polished copper at 20 [deg C] [-] *)
    ETA_IR_LIQUID : REAL := 0.28; (* 1070nm NIR fiber optical absorption in molten keyhole copper pool [-] *)

    (* ================================================================================================================ *)
    (* SECTION 2: 4x4 DISCRETE STATE-SPACE MODEL & KALMAN OBSERVER MATRICES                                             *)
    (* ================================================================================================================ *)
    (* State Vector x[k]:
         x[1] = Indexing table angular tracking error Delta_Theta [mrad]
         x[2] = Dynamic optical Z-focus positioning deviation Delta_Z [um]
         x[3] = Molten copper weld puddle central core temperature T_pool [deg C]
         x[4] = Copper weld nugget fusion penetration depth h_weld [um]
    *)
    aStateX : ARRAY[1..4] OF REAL := [0.0, 0.0, 20.0, 0.0]; (* Instantaneous internal state vector x[k] *)
    aStateX_Next : ARRAY[1..4] OF REAL := [0.0, 0.0, 20.0, 0.0]; (* Predicted one-step ahead state vector x[k+1] *)
    aStateX_Est : ARRAY[1..4] OF REAL := [0.0, 0.0, 20.0, 0.0]; (* Full-order Luenberger/Kalman observer estimated state *)
    aReferenceX : ARRAY[1..4] OF REAL := [0.0, 0.0, 1450.0, 850.0]; (* Dynamic target state reference trajectory vector *)

    (* Control Input Vector u[k]:
         u[1] = Blue diode laser pre-heat / conduction power P_Blue [W]
         u[2] = NIR fiber laser deep penetration welding power P_IR [W]
         u[3] = Galvo dynamic Z-focus voice-coil positioning velocity v_Z [um/s]
         u[4] = Indexing table servo torque / angular acceleration alpha_Theta [mrad/s^2]
    *)
    aInputU : ARRAY[1..4] OF REAL := [0.0, 0.0, 0.0, 0.0]; (* Instantaneous plant control actuation vector u[k] *)
    aInputU_Prev : ARRAY[1..4] OF REAL := [0.0, 0.0, 0.0, 0.0]; (* Previous execution cycle actuation vector u[k-1] *)
    aDeltaU : ARRAY[1..4] OF REAL := [0.0, 0.0, 0.0, 0.0]; (* Control actuation rate of change vector Delta_u[k] *)

    (* Output Metrology Vector y[k]:
         y[1] = Measured indexing table angular position error [mrad]
         y[2] = Measured dynamic Z-focus optical displacement [um]
         y[3] = 2oo3 TMR voted melt pool central core temperature [deg C]
         y[4] = Estimated/calculated weld crown bead fusion depth [um]
    *)
    aOutputY_Meas : ARRAY[1..4] OF REAL := [0.0, 0.0, 20.0, 0.0]; (* Plant sensor measurement vector y[k] *)
    aOutputY_Est : ARRAY[1..4] OF REAL := [0.0, 0.0, 20.0, 0.0]; (* Observer output prediction vector y_est[k] *)
    aInnovation : ARRAY[1..4] OF REAL := [0.0, 0.0, 0.0, 0.0]; (* Measurement innovation error e_y[k] = y_meas - y_est *)

    (* 4x4 Discrete Plant Transition Matrix A_d (Sampling Interval Ts = 1.0 [ms]) *)
    matA : ARRAY[1..4, 1..4] OF REAL := [
        [0.985000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.965000, 0.001500, 0.000000],
        [0.000000, 0.025000, 0.942000, -0.018000],
        [0.000000, -0.012000, 0.048000, 0.981000]
    ];

    (* 4x4 Discrete Plant Input Coupling Matrix B_d *)
    matB : ARRAY[1..4, 1..4] OF REAL := [
        [0.000000, 0.000000, 0.000000, 0.000980],
        [0.000000, 0.000000, 0.000950, 0.000000],
        [0.385000, 0.210000, 0.000000, 0.000000],
        [0.012000, 0.065000, 0.000000, 0.000000]
    ];

    (* 4x4 Output Extraction Matrix C_d *)
    matC : ARRAY[1..4, 1..4] OF REAL := [
        [1.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 1.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 1.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 1.000000]
    ];

    (* 4x4 Direct Feedthrough Matrix D_d *)
    matD : ARRAY[1..4, 1..4] OF REAL := [
        [0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000]
    ];

    (* 4x4 Full-Order Kalman Observer Gain Matrix L_obs *)
    matL_Obs : ARRAY[1..4, 1..4] OF REAL := [
        [0.125000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.142000, 0.001000, 0.000000],
        [0.000000, 0.002000, 0.185000, 0.005000],
        [0.000000, 0.000000, 0.015000, 0.110000]
    ];

    (* ================================================================================================================ *)
    (* SECTION 3: MODEL PREDICTIVE CONTROL (MPC) RECURSIVE OPTIMIZATION STRUCTURES                                      *)
    (* ================================================================================================================ *)
    (* MPC Quadratic Weighting Matrices: Q (State Error), R (Actuator Slew), P (Terminal Error) *)
    matQ : ARRAY[1..4, 1..4] OF REAL := [
        [12.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  8.50000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.04500,  0.00000],
        [ 0.00000,  0.00000,  0.00000, 25.00000]
    ];

    matR : ARRAY[1..4, 1..4] OF REAL := [
        [0.001200, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000800, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.025000, 0.000000],
        [0.000000, 0.000000, 0.000000, 1.500000]
    ];

    matP_Terminal : ARRAY[1..4, 1..4] OF REAL := [
        [35.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000, 22.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.12000,  0.00000],
        [ 0.00000,  0.00000,  0.00000, 68.00000]
    ];

    (* Receding Prediction Horizon (Np = 5 steps) and Control Horizon (Nc = 3 steps) Arrays *)
    aPredX : ARRAY[1..5, 1..4] OF REAL; (* Forward predicted state trajectory across prediction horizon *)
    aPredU : ARRAY[1..3, 1..4] OF REAL; (* Control input sequence across control horizon *)
    aPredDeltaU : ARRAY[1..3, 1..4] OF REAL; (* Control input increment sequence across control horizon *)
    aGradU : ARRAY[1..3, 1..4] OF REAL; (* Analytical gradient of quadratic cost function dJ/du *)

    (* Projected Gradient Descent (PGD) Hyperparameters & Hard Physical Constraints *)
    rAlphaPGD : REAL := 0.0012; (* PGD optimization step size / gradient descent learning rate [-] *)
    rBluePowerSlewMax_W_ms : REAL := 50.0; (* Maximum permissible Blue diode laser slew rate [W/ms] *)
    rIRPowerSlewMax_W_ms : REAL := 100.0; (* Maximum permissible NIR fiber laser slew rate [W/ms] *)
    rZFocusVelSlewMax_um_s : REAL := 25.0; (* Maximum permissible dynamic Z-focus velocity slew rate [um/s] *)
    rIndexerAccelSlewMax_mrad_s2 : REAL := 10.0; (* Maximum permissible rotary table acceleration slew [mrad/s^2] *)

    rBluePowerMin_W : REAL := 0.0; (* Hardware minimum clamp limit for Blue diode laser [W] *)
    rBluePowerMax_W : REAL := 1000.0; (* Hardware maximum clamp limit for Blue diode laser [W] *)
    rIRPowerMin_W : REAL := 0.0; (* Hardware minimum clamp limit for NIR fiber laser [W] *)
    rIRPowerMax_W : REAL := 2200.0; (* Hardware maximum clamp limit for NIR fiber laser [W] *)
    rZFocusOffsetMin_um : REAL := -300.0; (* Optical scanner dynamic Z-travel lower limit [um] *)
    rZFocusOffsetMax_um : REAL := 300.0; (* Optical scanner dynamic Z-travel upper limit [um] *)
    rIndexerAccelMin_mrad_s2 : REAL := -50.0; (* Indexing table servo torque deceleration limit [mrad/s^2] *)
    rIndexerAccelMax_mrad_s2 : REAL := 50.0; (* Indexing table servo torque acceleration limit [mrad/s^2] *)

    (* MPC Real-Time Cost Accumulators *)
    rCostTotal : REAL := 0.0; (* Cumulative objective function evaluation cost J [-] *)
    rCostState : REAL := 0.0; (* Cumulative state tracking error penalty cost J_x [-] *)
    rCostInput : REAL := 0.0; (* Cumulative control effort rate penalty cost J_u [-] *)
    rCostTerminal : REAL := 0.0; (* Terminal state penalty cost J_term [-] *)

    (* ================================================================================================================ *)
    (* SECTION 4: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES                                         *)
    (* ================================================================================================================ *)
    (* TMR Voting Subsystem A: Melt Pool Coaxial Pyrometry & Thermal Vision *)
    rPyroDiscrepancyLimit_DegC : REAL := 120.0; (* Maximum acceptable discrepancy between pyrometry channels [deg C] *)
    rPyroDiscrepancyTripTime_ms : REAL := 45.0; (* Discrepancy accumulation timeout before channel fault declared [ms] *)
    rDiscrepancyPyro_12_DegC : REAL := 0.0; (* Absolute difference |CH1 - CH2| [deg C] *)
    rDiscrepancyPyro_23_DegC : REAL := 0.0; (* Absolute difference |CH2 - CH3| [deg C] *)
    rDiscrepancyPyro_31_DegC : REAL := 0.0; (* Absolute difference |CH3 - CH1| [deg C] *)
    rTimerPyro_12_ms : REAL := 0.0; (* Channel 1 vs 2 discrepancy integration timer accumulator [ms] *)
    rTimerPyro_23_ms : REAL := 0.0; (* Channel 2 vs 3 discrepancy integration timer accumulator [ms] *)
    rTimerPyro_31_ms : REAL := 0.0; (* Channel 3 vs 1 discrepancy integration timer accumulator [ms] *)
    bPyroCh1_Fault : BOOL := FALSE; (* Pyrometer Channel 1 hardware failure / drift latch flag [boolean] *)
    bPyroCh2_Fault : BOOL := FALSE; (* Pyrometer Channel 2 hardware failure / drift latch flag [boolean] *)
    bPyroCh3_Fault : BOOL := FALSE; (* Thermal Camera Channel 3 hardware failure / drift latch flag [boolean] *)
    nPyroHealthyCount : INT := 3; (* Count of active healthy pyrometry channels (3, 2, 1, 0) [-] *)
    rVotedPyroTemp_DegC : REAL := 20.0; (* Final 2oo3 voted melt pool temperature output [deg C] *)

    (* TMR Voting Subsystem B: 3D Vision Profilometry Hairpin Pin-to-Pin Joint Gap *)
    rGapDiscrepancyLimit_um : REAL := 15.0; (* Maximum acceptable discrepancy between gap measurement channels [um] *)
    rGapDiscrepancyTripTime_ms : REAL := 60.0; (* Discrepancy accumulation timeout before gap sensor fault [ms] *)
    rDiscrepancyGap_12_um : REAL := 0.0; (* Absolute difference |Gap1 - Gap2| [um] *)
    rDiscrepancyGap_23_um : REAL := 0.0; (* Absolute difference |Gap2 - Gap3| [um] *)
    rDiscrepancyGap_31_um : REAL := 0.0; (* Absolute difference |Gap3 - Gap1| [um] *)
    rTimerGap_12_ms : REAL := 0.0; (* Gap sensor 1 vs 2 discrepancy timer accumulator [ms] *)
    rTimerGap_23_ms : REAL := 0.0; (* Gap sensor 2 vs 3 discrepancy timer accumulator [ms] *)
    rTimerGap_31_ms : REAL := 0.0; (* Gap sensor 3 vs 1 discrepancy timer accumulator [ms] *)
    bGapCh1_Fault : BOOL := FALSE; (* Gap Sensor Channel 1 failure / out-of-range flag [boolean] *)
    bGapCh2_Fault : BOOL := FALSE; (* Gap Sensor Channel 2 failure / out-of-range flag [boolean] *)
    bGapCh3_Fault : BOOL := FALSE; (* Gap Sensor Channel 3 failure / out-of-range flag [boolean] *)
    nGapHealthyCount : INT := 3; (* Count of active healthy gap sensors (3, 2, 1, 0) [-] *)
    rVotedGap_um : REAL := 0.0; (* Final 2oo3 voted hairpin joint clearance gap output [um] *)

    (* ================================================================================================================ *)
    (* SECTION 5: PACKML 12-STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE (FSM)                                   *)
    (* ================================================================================================================ *)
    (* PackML State Numerical Enumeration Constants *)
    STATE_STANDBY_IDLE : INT := 0; (* System idle, safety interlocks active, waiting for cycle start *)
    STATE_STATOR_CLAMP : INT := 1; (* Pneumatic/hydraulic stator outer ring clamping & reference lock *)
    STATE_VISION_HAIRPIN_PINPOINT : INT := 2; (* 3D optical profilometry scan, pin centroid pinpointing *)
    STATE_GALVO_FOCUS_CALIBRATE : INT := 3; (* Dynamic optical Z-focus voice-coil calibration & beam alignment *)
    STATE_LASER_ENAMEL_STRIP : INT := 4; (* High-speed galvo nanosecond pulse ablation of polyimide insulation *)
    STATE_RESIDUAL_BLOWOFF : INT := 5; (* High-velocity nitrogen knife blow-off & vacuum soot extraction *)
    STATE_HAIRPIN_TWIST_CROWN_FORM : INT := 6; (* Servo crown twisting tool advance, radial hairpin pin compression *)
    STATE_PRE_WELD_GAP_CHECK : INT := 7; (* 2oo3 TMR optical gap verification prior to laser fusion trigger *)
    STATE_HYBRID_LASER_PULSE : INT := 8; (* Coaxial 450nm Blue + 1070nm NIR laser pulse fusion with beam wobble *)
    STATE_MELT_POOL_FREEZE : INT := 9; (* Controlled laser power decay, solidus freeze, shielding gas shroud *)
    STATE_POST_WELD_RESISTANCE_CHECK : INT := 10; (* Four-wire Kelvin micro-ohmmeter contact probe resistance check *)
    STATE_STATOR_INDEX : INT := 11; (* Direct-drive rotary indexing table 7.5 deg circular step to next slot *)
    STATE_CYCLE_COMPLETE : INT := 12; (* Complete 192-pair stator ring finished, unclamp, generate MES batch *)
    STATE_FAULT_HOLD : INT := 13; (* Controlled non-destructive process hold awaiting operator acknowledgement *)
    STATE_EMERGENCY_SAFE_HOLD : INT := 14; (* Instantaneous optical beam dump, safety shutter close, servo STO *)

    (* FSM Execution & Sequencing Control Registers *)
    eCurrentState : INT := 0; (* Instantaneous active PackML state enumeration index [-] *)
    ePreviousState : INT := 0; (* Prior execution cycle PackML state enumeration index [-] *)
    rStateTimer_ms : REAL := 0.0; (* Total continuous elapsed dwell time within active state [ms] *)
    rSubStateTimer_ms : REAL := 0.0; (* Internal sub-sequence phase timer accumulator [ms] *)
    nFSMStepIndex : INT := 0; (* Internal sequential execution phase step index [-] *)
    bStateEntryFlag : BOOL := TRUE; (* Single-cycle pulse flag active on transition into new state [boolean] *)

    (* Cycle Throughput & Kinematic Metrology Timers *)
    rCurrentCycleTimer_s : REAL := 0.0; (* Cumulative cycle duration for complete stator ring processing [s] *)
    rJointProcessingTimer_ms : REAL := 0.0; (* Individual cycle processing duration for active hairpin pair [ms] *)
    rCumulativeWeldTime_ms : REAL := 0.0; (* Cumulative sum of all completed hairpin pair processing times [ms] *)

    (* Galvo Scanner Wobble Trajectory Generation Variables *)
    rWobblePhaseAngle_rad : REAL := 0.0; (* Continuous circular wobble trajectory trigonometric angle [rad] *)
    rGalvoX_WobbleOffset_mm : REAL := 0.0; (* High-frequency circular wobble beam displacement X [mm] *)
    rGalvoY_WobbleOffset_mm : REAL := 0.0; (* High-frequency circular wobble beam displacement Y [mm] *)

    (* ================================================================================================================ *)
    (* SECTION 6: ISA-18.2 MULTI-TIERED ALARM SETPOINTS, HYSTERESIS & STATUS REGISTERS                                 *)
    (* ================================================================================================================ *)
    (* Melt Pool Peak Temperature Alarm Trip Points & Deadband Hysteresis *)
    rMeltTemp_HH_Trip_DegC : REAL := 2150.0; (* Critical high-high melt pool temperature trip limit [deg C] *)
    rMeltTemp_H_Trip_DegC : REAL := 1950.0; (* High warning melt pool temperature advisory limit [deg C] *)
    rMeltTemp_L_Trip_DegC : REAL := 1250.0; (* Low warning conduction pool insufficiency limit [deg C] *)
    rMeltTemp_LL_Trip_DegC : REAL := 1080.0; (* Critical low-low premature freezing / solidus trip [deg C] *)
    rMeltTemp_Deadband_DegC : REAL := 50.0; (* Symmetric clearance deadband hysteresis for temperature [deg C] *)

    (* Hairpin Pin-to-Pin Joint Gap Alarm Trip Points & Deadband Hysteresis *)
    rGap_HH_Trip_um : REAL := 120.0; (* Critical high-high excessive joint clearance trip limit [um] *)
    rGap_H_Trip_um : REAL := 80.0; (* High warning joint gap out-of-nominal advisory limit [um] *)
    rGap_Deadband_um : REAL := 5.0; (* Clearance deadband hysteresis for optical gap (0.005 mm) [um] *)

    (* Four-Wire Kelvin Joint DC Micro-Resistance Alarm Trip Points & Deadband Hysteresis *)
    rResistance_HH_Trip_uOhm : REAL := 3.50; (* Critical high-high cold joint / porosity resistance trip [uOhm] *)
    rResistance_H_Trip_uOhm : REAL := 2.20; (* High warning marginal contact resistance advisory [uOhm] *)
    rResistance_Deadband_uOhm : REAL := 0.10; (* Clearance deadband hysteresis for DC resistance [uOhm] *)

    (* Auxiliary Utility Alarm Trip Points & Deadband Hysteresis *)
    rGasPress_HH_Trip_bar : REAL := 8.5; (* Critical high-high shielding gas supply overpressure [bar] *)
    rGasPress_H_Trip_bar : REAL := 7.0; (* High shielding gas pressure warning [bar] *)
    rGasPress_L_Trip_bar : REAL := 4.0; (* Low shielding gas pressure warning [bar] *)
    rGasPress_LL_Trip_bar : REAL := 2.5; (* Critical low-low shielding gas depletion trip limit [bar] *)
    rGasPress_Deadband_bar : REAL := 0.30; (* Shielding gas pressure clearance deadband [bar] *)

    rChillerTemp_HH_Trip_DegC : REAL := 32.0; (* Critical high-high laser cooling water overtemperature [deg C] *)
    rChillerTemp_H_Trip_DegC : REAL := 28.0; (* High warning laser cooling water temperature [deg C] *)
    rChillerTemp_Deadband_DegC : REAL := 1.5; (* Laser chiller clearance deadband [deg C] *)

    rClampPress_LL_Trip_bar : REAL := 4.5; (* Critical low-low stator ring clamping pressure loss [bar] *)
    rClampPress_Deadband_bar : REAL := 0.50; (* Stator clamping pressure clearance deadband [bar] *)

    rTwistForce_LL_Trip_kN : REAL := 2.0; (* Critical low-low crown twist tool incomplete compression [kN] *)
    rTwistForce_HH_Trip_kN : REAL := 12.0; (* Critical high-high crown twist tool mechanical overload [kN] *)
    rTwistForce_Deadband_kN : REAL := 0.40; (* Crown twist tool force clearance deadband [kN] *)

    rExhaustAir_LL_Trip_m3h : REAL := 150.0; (* Critical low-low insulation ablation soot exhaust airflow [m3/h] *)
    rExhaustAir_Deadband_m3h : REAL := 15.0; (* Ablation exhaust airflow clearance deadband [m3/h] *)

    (* Individual ISA-18.2 Latched Alarm Diagnostic Flags *)
    bAlarm_MeltTemp_HH : BOOL := FALSE; (* Active latched status: Melt pool critical overtemperature HH *)
    bAlarm_MeltTemp_H : BOOL := FALSE; (* Active latched status: Melt pool high temperature warning H *)
    bAlarm_MeltTemp_L : BOOL := FALSE; (* Active latched status: Melt pool low conduction temperature L *)
    bAlarm_MeltTemp_LL : BOOL := FALSE; (* Active latched status: Melt pool critical freeze/solidus LL *)
    bAlarm_Gap_HH : BOOL := FALSE; (* Active latched status: Hairpin pin gap critical excessive HH *)
    bAlarm_Gap_H : BOOL := FALSE; (* Active latched status: Hairpin pin gap high clearance warning H *)
    bAlarm_Resistance_HH : BOOL := FALSE; (* Active latched status: Joint Kelvin micro-resistance critical HH *)
    bAlarm_Resistance_H : BOOL := FALSE; (* Active latched status: Joint Kelvin micro-resistance high H *)
    bAlarm_GasPress_HH : BOOL := FALSE; (* Active latched status: Shielding gas line overpressure HH *)
    bAlarm_GasPress_LL : BOOL := FALSE; (* Active latched status: Shielding gas supply failure LL *)
    bAlarm_ChillerTemp_HH : BOOL := FALSE; (* Active latched status: Laser cooling water critical HH *)
    bAlarm_ClampPress_LL : BOOL := FALSE; (* Active latched status: Stator hydraulic clamp pressure loss LL *)
    bAlarm_TwistForce_Fault : BOOL := FALSE; (* Active latched status: Hairpin crown twist tool force violation *)
    bAlarm_ExhaustAir_LL : BOOL := FALSE; (* Active latched status: Laser ablation exhaust duct airflow loss LL *)
    bAlarm_PyroTMR_Critical : BOOL := FALSE; (* Active latched status: Pyrometry 2oo3 TMR total channel failure *)
    bAlarm_VisionTMR_Critical : BOOL := FALSE; (* Active latched status: 3D vision 2oo3 TMR total sensor failure *)
    bAlarm_IndexingPositionError : BOOL := FALSE; (* Active latched status: Direct-drive rotary indexing position error *)
    bAlarm_GalvoTrackingError : BOOL := FALSE; (* Active latched status: Laser optical galvo mirror dynamic lag error *)

    (* General Mathematical Loop Variables & Scratchpad Registers *)
    idx_i : INT := 1; (* General primary loop row index counter [-] *)
    idx_j : INT := 1; (* General secondary loop column index counter [-] *)
    idx_k : INT := 1; (* General tertiary loop horizon index counter [-] *)
    idx_iter : INT := 1; (* Projected gradient descent iteration loop index counter [-] *)
    rTempScalarA : REAL := 0.0; (* Scratchpad floating-point calculation intermediate variable A *)
    rTempScalarB : REAL := 0.0; (* Scratchpad floating-point calculation intermediate variable B *)
    rTempScalarC : REAL := 0.0; (* Scratchpad floating-point calculation intermediate variable C *)
    rTempScalarD : REAL := 0.0; (* Scratchpad floating-point calculation intermediate variable D *)
    rDeltaTime_ms : REAL := 1.0; (* Discrete cycle sampling interval converted to milliseconds [ms] *)
    rMathPI : REAL := 3.141592653589793; (* Mathematical constant Pi [-] *)
END_VAR
"""

print("Part 2 defined, length:", len(PART_2_VAR))
