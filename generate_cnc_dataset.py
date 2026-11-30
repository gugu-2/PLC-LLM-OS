# generate_cnc_dataset.py
import os
import sys
import uuid
import json
import re

def build_st_code():
    parts = []
    
    # -------------------------------------------------------------------------
    # TOP-LEVEL DECLARATION & SYSTEM HEADER
    # -------------------------------------------------------------------------
    parts.append("""FUNCTION_BLOCK FB_Machining_5AxisCNC_ThermalExpansionToolWearObserver
(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET V7 MAX-PERSONA
COMMERCIAL PRECISION MECHANICAL TOOLING & CNC MACHINING DIVISION
AEROSPACE & HEAVY DIE-MOLD 5-AXIS GANTRY HIGH-SPEED MACHINING CENTER
========================================================================================================================
SYSTEM SPECIFICATION:
  - Machine Architecture: High-speed 5-axis gantry milling center (X, Y, Z, A-tilt, C-rotary) for aerospace structural
    titanium/Inconel airframe components and hardened tool steel dies.
  - Spindle Subsystem: 24,000 RPM motorized cartridge spindle with front/rear hybrid ceramic ball bearings (Si3N4),
    integrated permanent magnet synchronous motor (PMSM), and closed-loop chilled glycol cooling jacket.
  - Cyber-Physical Coupling:
      1) Thermo-Mechanical: Frictional bearing heating + motor copper/iron losses -> multi-point thermal gradient
         -> axial spindle shaft elongation (Z-axis drift up to 60.0 [um]) and radial tilt error.
      2) Aero-Dynamic & Cutting Dynamics: High-speed end-milling regenerative chatter frequencies (spindle tooth-pass
         harmonics, bending modes of high L/D toolholders) and dynamic cutting force variations.
      3) Optical Metrology: Non-contact focused laser micrometer barrier measuring in-process tool length loss (delta L),
         cutter diameter flank wear (delta D / VB), runout deviation, and catastrophic edge chipping.
========================================================================================================================
MATHEMATICAL FOUNDATIONS & CONTROL ARCHITECTURE:
  - 4x4 Discrete State-Space Thermal Observer:
      x[k+1] = A_d * x[k] + B_d * u[k] + L_obs * (y_meas[k] - C_d * x[k])
      y_est[k] = C_d * x[k] + D_d * u[k]
      where:
        x_1 = Front ceramic bearing cartridge core temperature [deg C]
        x_2 = Rear ceramic bearing cartridge core temperature [deg C]
        x_3 = Spindle stator core & housing structural temperature [deg C]
        x_4 = Total axial spindle shaft elongation / tool tip Z-drift [um]
        u   = [SpindleSpeed_RPM^2, MotorPower_kW, ChillerCooling_kW, AmbientTemp_DegC]^T
  - Dynamic Compensation Offset Injection:
      Offset_Z[k] = -1.0 * x_4[k]
      Filtered through 2nd-order critically damped low-pass filter with strict CNC axis jerk/velocity slew limiting:
      d2(Offset)/dt2 + 2*zeta*wn*d(Offset)/dt + wn^2*Offset = wn^2 * RawOffset
  - Non-Contact Laser Metrology & Tool Wear Observer:
      Continuous laser photodiode occlusion integration during traverse:
      BeamTransmission(z) = (1 / sqrt(2*pi*sigma^2)) * Integral[exp(-(xi - z0)^2 / (2*sigma^2))] dxi
      Flank wear VB(t) dynamic evolution modeled via modified Usui & Taylor cutting energy formulations:
      d(VB)/dt = a_wear * (v_c)^alpha * (f_z)^beta * (F_cut)^gamma * exp(-E_a / (R_gas * T_tip))
  - Receding-Horizon Model Predictive Control (MPC) with Projected Gradient Descent (PGD):
      Cost Function J = Sum_{j=1..Np} [ w_F * (F_cut[k+j] - F_ref)^2 + w_V * Vib_RMS[k+j]^2 + w_T * (T_spindle - T_ref)^2 ]
                      + Sum_{j=0..Nc-1} [ w_du * (delta_Override[k+j])^2 ]
      Subject to box constraints: 50.0% <= FeedrateOverride <= 125.0%, |d(Override)/dt| <= 10.0%/s
  - 2oo3 Triple Modular Redundant (TMR) Sensor Voting:
      Spindle front & rear ceramic bearing RTD arrays (3 sensors each) voted with dynamic median selection,
      discrepancy timers (500 [ms]), sensor drift detection, and bumpless degradation to 1oo2 or fail-safe hold.
  - ISA-18.2 Multi-Tiered Alarm Matrix:
      Four severity tiers (HH, H, L, LL) with deadband hysteresis (2.0 [deg C], 5.0 [um], 0.4 [g], 8.0 [Nm]).
  - PackML 12-Stage Deterministic Production Finite State Machine:
      Complete state transitions between Standby, Tool Call, Laser Calibrate, Thermal Stabilize, Offset Engage,
      Roughing MPC, Chatter Avoidance, Tool Wear Update, Finishing Micro-Tolerance, Ramp Down, Park, and Purge.
========================================================================================================================
*)
VAR_INPUT
    (* Master System Commands & Interlocks *)
    bEnable : BOOL; (* Master execution enable command for observer & compensator block [boolean] *)
    bReset : BOOL; (* Master system fault reset and alarm latch clearance request [boolean] *)
    bLaserCalibrateTrigger : BOOL; (* Semi-automatic laser tool calibration sequence initiate pulse [boolean] *)
    bMcodeOffsetInjectActive : BOOL; (* CNC interpolator M-code active status confirming dynamic offset injection allowed [boolean] *)
    bSpindleDriveReady : BOOL; (* Spindle servo inverter drive ready and healthy interlock [boolean] *)
    bChillerUnitRunning : BOOL; (* Closed-loop spindle glycol chiller circulation unit running healthy [boolean] *)

    (* Spindle Kinematic & Electrical Drive Telemetry *)
    rSpindleActualSpeed_RPM : REAL; (* Spindle motor high-resolution encoder actual rotational speed [rpm] *)
    rSpindleCommandSpeed_RPM : REAL; (* Spindle programmed NC part-program rotational speed setpoint [rpm] *)
    rSpindleMotorTorque_Nm : REAL; (* Spindle servo drive instantaneous electromagnetic torque [Nm] *)
    rSpindleMotorCurrent_A : REAL; (* Spindle drive inverter output active RMS phase current [A] *)
    rSpindleMotorPower_kW : REAL; (* Spindle active electric power consumption [kW] *)

    (* Thermal Environmental & Chiller Diagnostics *)
    rChillerSupplyTemp_DegC : REAL; (* Glycol chiller fluid supply temperature to spindle cooling jacket [deg C] *)
    rChillerReturnTemp_DegC : REAL; (* Glycol chiller fluid return temperature from spindle cooling jacket [deg C] *)
    rChillerSupplyFlow_Lpm : REAL; (* Glycol chiller fluid volumetric flow rate through spindle manifold [l/min] *)
    rChillerSupplyPressure_bar : REAL; (* Glycol chiller fluid delivery manifold pressure [bar] *)
    rGantryAmbientTemp_DegC : REAL; (* CNC machine enclosure ambient structural temperature reference [deg C] *)
    rSpindleNoseHousingTemp_DegC : REAL; (* Machine cast iron spindle nose structural reference temperature [deg C] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Spindle Bearing RTD Arrays *)
    rFrontBearingTemp_CH1_DegC : REAL; (* Spindle front hybrid ceramic bearing Pt100 RTD sensor channel 1 [deg C] *)
    rFrontBearingTemp_CH2_DegC : REAL; (* Spindle front hybrid ceramic bearing Pt100 RTD sensor channel 2 [deg C] *)
    rFrontBearingTemp_CH3_DegC : REAL; (* Spindle front hybrid ceramic bearing Pt100 RTD sensor channel 3 [deg C] *)
    rRearBearingTemp_CH1_DegC : REAL; (* Spindle rear ceramic bearing Pt100 RTD sensor channel 1 [deg C] *)
    rRearBearingTemp_CH2_DegC : REAL; (* Spindle rear ceramic bearing Pt100 RTD sensor channel 2 [deg C] *)
    rRearBearingTemp_CH3_DegC : REAL; (* Spindle rear ceramic bearing Pt100 RTD sensor channel 3 [deg C] *)

    (* Non-Contact Optical Laser Tool Metrology Sensors *)
    rLaserBeamTransmission_Pct : REAL; (* Laser micrometer receiver photodiode optical transmission intensity [%] *)
    rLaserToolTipPosition_Z_mm : REAL; (* CNC linear absolute scale Z-axis coordinate during laser beam interruption [mm] *)
    rLaserToolEdgePosition_X_mm : REAL; (* CNC linear absolute scale X-axis coordinate during laser beam interruption [mm] *)
    bLaserAirCurtainOK : BOOL; (* Laser optical protection pneumatic air barrier pressure switch healthy [boolean] *)
    bLaserOpticsCleanOK : BOOL; (* Laser emitter/receiver optical contamination diagnostic check OK [boolean] *)

    (* High-Bandwidth Vibration & Cutting Force Dynamics *)
    rSpindleVibrationRMS_X_g : REAL; (* Spindle nose piezo-electric accelerometer X-axis RMS vibration [g] *)
    rSpindleVibrationRMS_Y_g : REAL; (* Spindle nose piezo-electric accelerometer Y-axis RMS vibration [g] *)
    rSpindleVibrationRMS_Z_g : REAL; (* Spindle nose piezo-electric accelerometer Z-axis RMS vibration [g] *)
    rChatterPeakFrequency_Hz : REAL; (* Real-time FFT spectral peak dominant frequency detected at tool tip [Hz] *)
    rCuttingForceEstimated_N : REAL; (* Dynamic cutting force resultant magnitude estimated via drive observer [N] *)

    (* CNC Path Interpolator Telemetry *)
    rProgrammedFeedrate_mm_min : REAL; (* CNC part-program baseline path feedrate [mm/min] *)
    rProgrammedToolDiameter_mm : REAL; (* CNC active tool nominal cutting diameter from tool table [mm] *)
    rProgrammedToolLength_mm : REAL; (* CNC active tool nominal gauge length from tool table [mm] *)
    nProgrammedToolFlutes : INT; (* CNC active tool number of cutting flutes [flutes] *)
    rCycleTimeDelta_sec : REAL; (* Deterministic PLC cyclic execution task sample time [s] *)
END_VAR
VAR_OUTPUT
    (* Operational State & Readiness *)
    bSystemReady : BOOL; (* Machining center thermal & tool observer operational status [boolean] *)
    bOffsetValid : BOOL; (* Z-axis dynamic thermal compensation offset validity flag [boolean] *)
    bLaserMeasurementComplete : BOOL; (* Laser non-contact tool profiling cycle finished pulse [boolean] *)
    bAdaptiveFeedOverrideActive : BOOL; (* Model Predictive Control adaptive feedrate override active [boolean] *)
    bChatterSuppressionActive : BOOL; (* Active spindle speed variation / chatter harmonic avoidance engaged [boolean] *)
    bToolLifeExpired : BOOL; (* Non-contact laser wear observer detected tool wear threshold exceeded [boolean] *)
    bEmergencyRetractRequested : BOOL; (* High-priority safety hold / rapid CNC axis retract interrupt request [boolean] *)

    (* Real-Time Axis Compensation & Actuator Commands *)
    rThermalExpansionOffset_Z_um : REAL; (* Real-time Z-axis thermal growth compensation offset injected into CNC position loop [um] *)
    rFilteredCompOffset_Z_mm : REAL; (* Slew-rate and jerk-limited Z-axis compensation offset converted to millimeters [mm] *)
    rCompOffsetVelocity_um_s : REAL; (* Current rate of change of compensation offset [um/s] *)

    (* Laser Metrology & Tool Wear Estimation *)
    rCalculatedFlankWear_VB_um : REAL; (* Estimated cumulative cutting edge flank wear width VB [um] *)
    rToolLengthWear_DeltaZ_um : REAL; (* Measured tool length reduction from initial calibration reference [um] *)
    rToolDiameterWear_DeltaD_um : REAL; (* Measured cutting tool diameter shrinkage from initial nominal radius [um] *)
    rToolDynamicRunout_um : REAL; (* Measured rotational tool edge dynamic runout over spindle revolution [um] *)
    rEstimatedToolRemainingLife_Pct : REAL; (* Remaining useful cutting tool service life percentage [%] *)

    (* Adaptive Override & Modulation Actuation *)
    rAdaptiveFeedrateOverride_Pct : REAL; (* MPC optimal feedrate override command output to CNC interpolator [%] *)
    rSpindleSpeedOverride_Pct : REAL; (* SSV harmonic wobble spindle speed modulation override percentage [%] *)
    rEffectiveCuttingPower_kW : REAL; (* Net estimated mechanical cutting power delivered into workpiece [kW] *)

    (* 2oo3 TMR Voted Diagnostics & Estimated States *)
    rVotedFrontBearingTemp_DegC : REAL; (* 2oo3 TMR voted spindle front bearing package operating temperature [deg C] *)
    rVotedRearBearingTemp_DegC : REAL; (* 2oo3 TMR voted spindle rear bearing package operating temperature [deg C] *)
    rEstimatedSpindleCoreTemp_DegC : REAL; (* State-space observer estimated internal spindle shaft cartridge temperature [deg C] *)
    rEstimatedSpindleStatorTemp_DegC : REAL; (* State-space observer estimated motor stator winding temperature [deg C] *)

    (* Automation Status Words & PackML Diagnostics *)
    wPackMLStateID : WORD; (* Current PackML deterministic machine state identifier [word] *)
    dwMachiningStatusWord : DWORD; (* 32-bit packed industrial automation operational and telemetry status word [dword] *)
    dwISAAlarmStatusWord : DWORD; (* 32-bit packed ISA-18.2 multi-tiered active alarm bitmask word [dword] *)
END_VAR
VAR
    (* =========================================================================
       SECTION 1: DISCRETE STATE-SPACE THERMAL EXPANSION OBSERVER MATRICES (4x4)
       ========================================================================= *)
    (* State vector x = [T_front_bearing, T_rear_bearing, T_stator_core, Z_elongation]^T *)
    (* Discrete State Transition Matrix A (4x4) sample time Ts = 0.050 [s] *)
    A_11 : REAL := 0.998412; (* Front bearing self-cooling thermal decay *)
    A_12 : REAL := 0.000185; (* Conduction coupling from rear bearing *)
    A_13 : REAL := 0.001150; (* Conduction coupling from motor stator core *)
    A_14 : REAL := 0.000000; (* Geometric decoupling from elongation *)

    A_21 : REAL := 0.000210; (* Conduction coupling from front bearing *)
    A_22 : REAL := 0.998120; (* Rear bearing self-cooling thermal decay *)
    A_23 : REAL := 0.001420; (* Conduction coupling from motor stator core *)
    A_24 : REAL := 0.000000; (* Geometric decoupling from elongation *)

    A_31 : REAL := 0.000850; (* Stator thermal diffusion from front bearing *)
    A_32 : REAL := 0.000920; (* Stator thermal diffusion from rear bearing *)
    A_33 : REAL := 0.995800; (* Stator core thermal dissipation to chiller *)
    A_34 : REAL := 0.000000; (* Geometric decoupling from elongation *)

    A_41 : REAL := 0.125000; (* Front bearing thermal expansion coefficient [um/deg C] *)
    A_42 : REAL := 0.085000; (* Rear bearing thermal expansion coefficient [um/deg C] *)
    A_43 : REAL := 0.195000; (* Stator cartridge housing axial expansion [um/deg C] *)
    A_44 : REAL := 0.997200; (* Shaft thermo-elastic recovery decay rate *)

    (* Discrete Input Coupling Matrix B (4x4) *)
    (* Input vector u = [Speed_Squared_Norm, Power_kW, Chiller_Delta_kW, Ambient_Diff_DegC]^T *)
    B_11 : REAL := 0.004250; (* Front bearing frictional heating from speed *)
    B_12 : REAL := 0.000350; (* Front bearing electrical load heating *)
    B_13 : REAL := -0.003100; (* Chiller cooling extraction efficiency front *)
    B_14 : REAL := 0.000420; (* Ambient thermal gradient infiltration *)

    B_21 : REAL := 0.003850; (* Rear bearing frictional heating from speed *)
    B_22 : REAL := 0.000410; (* Rear bearing electrical load heating *)
    B_23 : REAL := -0.002950; (* Chiller cooling extraction efficiency rear *)
    B_24 : REAL := 0.000380; (* Ambient thermal gradient infiltration *)

    B_31 : REAL := 0.000950; (* Stator aerodynamic windage losses *)
    B_32 : REAL := 0.008450; (* Stator electromagnetic copper and iron losses *)
    B_33 : REAL := -0.009800; (* Direct chiller cooling sleeve heat extraction *)
    B_34 : REAL := 0.000650; (* Machine frame ambient coupling *)

    B_41 : REAL := 0.001850; (* High-speed centrifugal shaft dilatation *)
    B_42 : REAL := 0.002450; (* Rotor induction heating axial elongation *)
    B_43 : REAL := -0.004200; (* Chilled core shrinkage compensation *)
    B_44 : REAL := 0.001100; (* External frame thermal drift coefficient *)

    (* Discrete Output Observation Matrix C (1x4) *)
    C_1 : REAL := 0.2850; (* Front bearing weighting on net tool tip Z-drift *)
    C_2 : REAL := 0.1950; (* Rear bearing weighting on net tool tip Z-drift *)
    C_3 : REAL := 0.4200; (* Stator and housing elongation weighting *)
    C_4 : REAL := 1.0000; (* Shaft core thermal expansion integration *)

    (* Discrete Direct Feedforward Matrix D (1x4) *)
    D_1 : REAL := 0.0005; (* High-speed centrifugal immediate tool pull-in *)
    D_2 : REAL := 0.0002; (* Instantaneous magnetic reluctance force axial strain *)
    D_3 : REAL := 0.0000; (* Direct chiller feedforward *)
    D_4 : REAL := 0.0000; (* Ambient feedforward *)

    (* Luenberger Observer Correction Gains L (4x2) for Front and Rear Bearing Measurements *)
    L_11 : REAL := 0.0850; (* Front temp innovation gain to state 1 *)
    L_12 : REAL := 0.0025; (* Rear temp innovation gain to state 1 *)
    L_21 : REAL := 0.0028; (* Front temp innovation gain to state 2 *)
    L_22 : REAL := 0.0820; (* Rear temp innovation gain to state 2 *)
    L_31 : REAL := 0.0350; (* Front temp innovation gain to state 3 *)
    L_32 : REAL := 0.0380; (* Rear temp innovation gain to state 3 *)
    L_41 : REAL := 0.0150; (* Front temp innovation gain to state 4 *)
    L_42 : REAL := 0.0120; (* Rear temp innovation gain to state 4 *)

    (* Observer State Vector Registers *)
    x1_FrontBearing_DegC : REAL := 22.0; (* State 1: Front bearing temperature [deg C] *)
    x2_RearBearing_DegC : REAL := 22.0; (* State 2: Rear bearing temperature [deg C] *)
    x3_StatorCore_DegC : REAL := 22.0; (* State 3: Stator core temperature [deg C] *)
    x4_ShaftElongation_um : REAL := 0.0; (* State 4: Cumulative axial elongation [um] *)

    x1_Next_DegC : REAL := 22.0;
    x2_Next_DegC : REAL := 22.0;
    x3_Next_DegC : REAL := 22.0;
    x4_Next_um : REAL := 0.0;

    (* Normalized Input Vector Registers *)
    u1_SpeedNorm_sq : REAL := 0.0;
    u2_Power_kW : REAL := 0.0;
    u3_Chiller_kW : REAL := 0.0;
    u4_Ambient_DegC : REAL := 0.0;

    (* Observer Innovation Residuals *)
    y_meas_Front_DegC : REAL := 22.0;
    y_meas_Rear_DegC : REAL := 22.0;
    y_innov_Front_DegC : REAL := 0.0;
    y_innov_Rear_DegC : REAL := 0.0;

    (* Slew-Rate & Jerk Limiting 2nd-Order Filter for Dynamic Offset *)
    rRawCompOffset_Z_um : REAL := 0.0;
    rFilteredOffset_Z_um : REAL := 0.0;
    rOffsetVelocity_um_s : REAL := 0.0;
    rOffsetAccel_um_s2 : REAL := 0.0;
    rMaxOffsetVel_um_s : REAL := 20.0; (* Max allowable Z-axis offset injection velocity [um/s] *)
    rMaxOffsetAccel_um_s2 : REAL := 15.0; (* Max allowable Z-axis offset injection acceleration [um/s2] *)
    rFilterOmegaN_rad_s : REAL := 4.5; (* Natural frequency of 2nd-order critically damped filter [rad/s] *)
    rFilterZeta : REAL := 1.0; (* Damping ratio for critically damped transient response [-] *)

    (* =========================================================================
       SECTION 2: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES
       ========================================================================= *)
    (* Front Bearing TMR Structures *)
    rFrontMedian_DegC : REAL := 22.0;
    bFrontCh1_Healthy : BOOL := TRUE;
    bFrontCh2_Healthy : BOOL := TRUE;
    bFrontCh3_Healthy : BOOL := TRUE;
    rFrontDiscrepancyLimit_DegC : REAL := 3.5; (* Maximum allowable deviation between healthy channels [deg C] *)
    tFrontDiscrepancyTimer_Ch1_s : REAL := 0.0;
    tFrontDiscrepancyTimer_Ch2_s : REAL := 0.0;
    tFrontDiscrepancyTimer_Ch3_s : REAL := 0.0;
    tDiscrepancyTripDelay_s : REAL := 0.500; (* Discrepancy persistence time before degrading channel [s] *)
    bFrontTMR_Degraded_1oo2 : BOOL := FALSE;
    bFrontTMR_CriticalFailure : BOOL := FALSE;

    (* Rear Bearing TMR Structures *)
    rRearMedian_DegC : REAL := 22.0;
    bRearCh1_Healthy : BOOL := TRUE;
    bRearCh2_Healthy : BOOL := TRUE;
    bRearCh3_Healthy : BOOL := TRUE;
    rRearDiscrepancyLimit_DegC : REAL := 3.5; (* Maximum allowable deviation between healthy channels [deg C] *)
    tRearDiscrepancyTimer_Ch1_s : REAL := 0.0;
    tRearDiscrepancyTimer_Ch2_s : REAL := 0.0;
    tRearDiscrepancyTimer_Ch3_s : REAL := 0.0;
    bRearTMR_Degraded_1oo2 : BOOL := FALSE;
    bRearTMR_CriticalFailure : BOOL := FALSE;

    (* =========================================================================
       SECTION 3: NON-CONTACT LASER METROLOGY & ADAPTIVE TAYLOR TOOL WEAR MODEL
       ========================================================================= *)
    (* Baseline Calibration Storage Registers *)
    bLaserCalibrated : BOOL := FALSE;
    rRefToolLength_mm : REAL := 150.000; (* Nominal calibrated tool gauge length at zero wear [mm] *)
    rRefToolDiameter_mm : REAL := 16.000; (* Nominal calibrated tool cutting diameter at zero wear [mm] *)
    rLaserEdgeThreshold_Pct : REAL := 50.0; (* Optical beam intensity occlusion trip point [%] *)

    (* Laser Dynamic Measurement Storage *)
    rLaserMeasuredLength_mm : REAL := 150.000;
    rLaserMeasuredDiameter_mm : REAL := 16.000;
    rLaserRunoutMin_mm : REAL := 0.0;
    rLaserRunoutMax_mm : REAL := 0.0;
    nLaserSpindleSamplesCount : INT := 0;
    bLaserScanInProgress : BOOL := FALSE;
    rLaserScanAccumulator : REAL := 0.0;

    (* Taylor / Usui Cutting Tool Wear Model Parameters *)
    rFlankWear_VB_um : REAL := 0.0; (* Current estimated flank wear width [um] *)
    rMaxFlankWear_VB_um : REAL := 180.0; (* Maximum allowable critical flank wear before tool retirement [um] *)
    rCraterWear_KT_um : REAL := 0.0; (* Estimated rake face crater wear depth [um] *)
    rCumulativeCutDistance_m : REAL := 0.0; (* Cumulative linear cutting path distance traversed [m] *)
    rCumulativeCuttingEnergy_kJ : REAL := 0.0; (* Integrated total mechanical energy dissipated in cutting [kJ] *)
    rCuttingSpeed_Vc_m_min : REAL := 0.0; (* Instantaneous surface cutting speed [m/min] *)
    rFeedPerTooth_Fz_mm : REAL := 0.0; (* Instantaneous chip load per tooth [mm] *)

    (* Usui Model Coefficients calibrated for carbide end mill in Ti-6Al-4V *)
    rUsuiA : REAL := 0.000185; (* Pre-exponential wear rate constant *)
    rUsuiB : REAL := 4250.0; (* Activation thermal coefficient [K] *)
    rEstimatedToolTipTemp_K : REAL := 300.0; (* Dynamic cutting edge interface temperature [K] *)

    (* =========================================================================
       SECTION 4: MODEL PREDICTIVE CONTROL (MPC) & CHATTER HARMONIC AVOIDANCE
       ========================================================================= *)
    (* Prediction Horizon Np = 5, Control Horizon Nc = 3 *)
    (* Optimization Weights *)
    w_CuttingForce : REAL := 0.0025; (* Penalty on deviation from optimal cutting force setpoint *)
    w_VibrationRMS : REAL := 45.000; (* Heavy penalty on spindle nose vibration and chatter *)
    w_SpindlePower : REAL := 0.0150; (* Penalty on spindle motor electrical power overload *)
    w_DeltaOverride : REAL := 8.5000; (* Penalty on rapid actuator override slew rate *)

    (* Optimal Setpoints *)
    rTargetCuttingForce_N : REAL := 550.0; (* Target optimum cutting force for titanium roughing [N] *)
    rMaxAllowableVibration_g : REAL := 1.80; (* Critical chatter vibration ceiling [g] *)
    rRatedSpindlePower_kW : REAL := 30.00; (* Spindle rated continuous motor power [kW] *)

    (* Projected Gradient Descent (PGD) Internal Arrays & Registers *)
    rOverrideCmd_U0 : REAL := 100.0; (* Control step 0 override setpoint [%] *)
    rOverrideCmd_U1 : REAL := 100.0; (* Control step 1 override setpoint [%] *)
    rOverrideCmd_U2 : REAL := 100.0; (* Control step 2 override setpoint [%] *)

    rGrad_U0 : REAL := 0.0;
    rGrad_U1 : REAL := 0.0;
    rGrad_U2 : REAL := 0.0;

    rPGD_StepSize : REAL := 0.018; (* Gradient descent learning rate parameter *)
    nPGD_Iteration : INT := 0;
    nMaxPGD_Iterations : INT := 8; (* Constrained deterministic iteration budget *)

    (* Spindle Speed Variation (SSV) Chatter Avoidance Generator *)
    bSSV_Enabled : BOOL := FALSE;
    rSSV_Amplitude_Pct : REAL := 8.0; (* SSV sinusoidal modulation amplitude (+/- 8.0%) [%] *)
    rSSV_Frequency_Hz : REAL := 0.75; (* SSV modulation frequency [Hz] *)
    rSSV_PhaseAccumulator_rad : REAL := 0.0;
    rSSV_SpeedModulation_Pct : REAL := 0.0;

    (* Triaxial Vibration Magnitude Calculation *)
    rTriaxialVibrationMag_g : REAL := 0.0;
    bChatterAlarmTriggered : BOOL := FALSE;

    (* =========================================================================
       SECTION 5: PACKML 12-STAGE PRODUCTION FINITE STATE MACHINE (FSM)
       ========================================================================= *)
    (* PackML State Numerical Constants *)
    STATE_IDLE_STANDBY : WORD := 0;
    STATE_TOOL_CALL_INSPECTION : WORD := 10;
    STATE_LASER_CALIBRATE_PROFILING : WORD := 20;
    STATE_THERMAL_PROBE_READ_STABILIZE : WORD := 30;
    STATE_ACTIVE_OFFSET_COMPENSATE_ENGAGE : WORD := 40;
    STATE_CUT_ROUGHING_ADAPTIVE_MPC : WORD := 50;
    STATE_CHATTER_DETECT_HARMONIC_AVOID : WORD := 60;
    STATE_INTER_PASS_LASER_WEAR_UPDATE : WORD := 70;
    STATE_CUT_FINISHING_MICRO_TOLERANCE : WORD := 80;
    STATE_ACTIVE_OFFSET_RAMP_DOWN : WORD := 90;
    STATE_TOOL_RETRACT_PARK : WORD := 100;
    STATE_CHIP_CLEAR_SPINDLE_AIR_PURGE : WORD := 110;
    STATE_EMERGENCY_SAFE_HOLD : WORD := 999;

    (* FSM Internal Sequence Tracking *)
    eCurrentState : WORD := 0;
    ePreviousState : WORD := 0;
    tStateTimer_sec : REAL := 0.0;
    nStateCycleCount : DINT := 0;
    bStateFirstScan : BOOL := TRUE;

    (* =========================================================================
       SECTION 6: ISA-18.2 MULTI-TIERED ALARMS & DEBOUNCE TIMERS
       ========================================================================= *)
    (* Deadband Hysteresis Constants *)
    DEADBAND_TEMP_DegC : REAL := 2.0; (* Thermal deadband hysteresis [deg C] *)
    DEADBAND_OFFSET_um : REAL := 5.0; (* Thermal offset deadband hysteresis [um] *)
    DEADBAND_VIB_g : REAL := 0.35; (* Vibration RMS deadband hysteresis [g] *)
    DEADBAND_TORQUE_Nm : REAL := 8.0; (* Motor torque deadband hysteresis [Nm] *)
    DEADBAND_WEAR_um : REAL := 10.0; (* Flank wear deadband hysteresis [um] *)

    (* Front Bearing Temperature Alarm Thresholds *)
    ALM_FRONT_TEMP_HH_DegC : REAL := 72.0; (* Critical trip high-high [deg C] *)
    ALM_FRONT_TEMP_H_DegC : REAL := 62.0; (* Warning high [deg C] *)
    ALM_FRONT_TEMP_L_DegC : REAL := 18.0; (* Warning low [deg C] *)
    ALM_FRONT_TEMP_LL_DegC : REAL := 14.0; (* Critical trip low-low [deg C] *)

    (* Rear Bearing Temperature Alarm Thresholds *)
    ALM_REAR_TEMP_HH_DegC : REAL := 68.0; (* Critical trip high-high [deg C] *)
    ALM_REAR_TEMP_H_DegC : REAL := 58.0; (* Warning high [deg C] *)
    ALM_REAR_TEMP_L_DegC : REAL := 18.0; (* Warning low [deg C] *)
    ALM_REAR_TEMP_LL_DegC : REAL := 14.0; (* Critical trip low-low [deg C] *)

    (* Z-Axis Thermal Expansion Offset Alarm Thresholds *)
    ALM_OFFSET_Z_HH_um : REAL := 55.0; (* Critical axis elongation limit [um] *)
    ALM_OFFSET_Z_H_um : REAL := 38.0; (* Excessive expansion warning [um] *)

    (* Spindle Nose Vibration Alarm Thresholds *)
    ALM_VIB_HH_g : REAL := 3.60; (* Catastrophic chatter / spindle crash risk [g] *)
    ALM_VIB_H_g : REAL := 2.20; (* Resonant chatter warning [g] *)

    (* Spindle Drive Torque Overload Thresholds *)
    ALM_TORQUE_HH_Nm : REAL := 155.0; (* Drive thermal breakdown trip [Nm] *)
    ALM_TORQUE_H_Nm : REAL := 125.0; (* Sustained heavy roughing overload [Nm] *)

    (* Cutting Tool Flank Wear Alarm Thresholds *)
    ALM_WEAR_HH_um : REAL := 180.0; (* Tool catastrophic failure risk [um] *)
    ALM_WEAR_H_um : REAL := 130.0; (* Tool life warning replacement needed [um] *)

    (* Chiller Flow Alarm Thresholds *)
    ALM_CHILLER_FLOW_LL_Lpm : REAL := 3.5; (* Loss of coolant trip [l/min] *)
    ALM_CHILLER_FLOW_L_Lpm : REAL := 7.0; (* Restricted flow warning [l/min] *)

    (* ISA-18.2 Debounce Timers *)
    tDebounce_FrontTemp_HH_s : REAL := 0.0;
    tDebounce_FrontTemp_H_s : REAL := 0.0;
    tDebounce_FrontTemp_L_s : REAL := 0.0;
    tDebounce_FrontTemp_LL_s : REAL := 0.0;

    tDebounce_RearTemp_HH_s : REAL := 0.0;
    tDebounce_RearTemp_H_s : REAL := 0.0;
    tDebounce_RearTemp_L_s : REAL := 0.0;
    tDebounce_RearTemp_LL_s : REAL := 0.0;

    tDebounce_Offset_HH_s : REAL := 0.0;
    tDebounce_Offset_H_s : REAL := 0.0;

    tDebounce_Vib_HH_s : REAL := 0.0;
    tDebounce_Vib_H_s : REAL := 0.0;

    tDebounce_Torque_HH_s : REAL := 0.0;
    tDebounce_Torque_H_s : REAL := 0.0;

    tDebounce_Wear_HH_s : REAL := 0.0;
    tDebounce_Wear_H_s : REAL := 0.0;

    tDebounce_Chiller_LL_s : REAL := 0.0;
    tDebounce_Chiller_L_s : REAL := 0.0;

    (* Latched Alarm Flags *)
    bAlm_FrontTemp_HH : BOOL := FALSE;
    bAlm_FrontTemp_H : BOOL := FALSE;
    bAlm_FrontTemp_L : BOOL := FALSE;
    bAlm_FrontTemp_LL : BOOL := FALSE;

    bAlm_RearTemp_HH : BOOL := FALSE;
    bAlm_RearTemp_H : BOOL := FALSE;
    bAlm_RearTemp_L : BOOL := FALSE;
    bAlm_RearTemp_LL : BOOL := FALSE;

    bAlm_Offset_HH : BOOL := FALSE;
    bAlm_Offset_H : BOOL := FALSE;

    bAlm_Vib_HH : BOOL := FALSE;
    bAlm_Vib_H : BOOL := FALSE;

    bAlm_Torque_HH : BOOL := FALSE;
    bAlm_Torque_H : BOOL := FALSE;

    bAlm_Wear_HH : BOOL := FALSE;
    bAlm_Wear_H : BOOL := FALSE;

    bAlm_Chiller_LL : BOOL := FALSE;
    bAlm_Chiller_L : BOOL := FALSE;

    (* General Housekeeping & Math Scratchpad *)
    rTempDiff12 : REAL := 0.0;
    rTempDiff23 : REAL := 0.0;
    rTempDiff31 : REAL := 0.0;
    rIntermediateVal : REAL := 0.0;
    rDeltaTime : REAL := 0.050; (* Normalized calculation step [s] *)
    nLoopIndex : INT := 0;
    bFirstRunComplete : BOOL := FALSE;
    rHeartbeatTimer_s : REAL := 0.0;
    bHeartbeatBit : BOOL := FALSE;
END_VAR
""")

    # -------------------------------------------------------------------------
    # CODE LOGIC BEGINS
    # -------------------------------------------------------------------------

    parts.append("""
(* ====================================================================================================================
   INITIALIZATION & EXECUTION PRE-CONDITIONS
   ==================================================================================================================== *)
IF (NOT bEnable) THEN
    bSystemReady := FALSE;
    bOffsetValid := FALSE;
    bAdaptiveFeedOverrideActive := FALSE;
    bChatterSuppressionActive := FALSE;
    rThermalExpansionOffset_Z_um := 0.0;
    rFilteredCompOffset_Z_mm := 0.0;
    rAdaptiveFeedrateOverride_Pct := 100.0;
    rSpindleSpeedOverride_Pct := 100.0;
    eCurrentState := STATE_IDLE_STANDBY;
    wPackMLStateID := STATE_IDLE_STANDBY;
    dwMachiningStatusWord := 16#0000_0000;
    dwISAAlarmStatusWord := 16#0000_0000;
    RETURN;
END_IF;

(* Protect against zero or negative cycle time input *)
IF (rCycleTimeDelta_sec > 0.0001 AND rCycleTimeDelta_sec < 0.500) THEN
    rDeltaTime := rCycleTimeDelta_sec;
ELSE
    rDeltaTime := 0.050; (* Default nominal 50 ms task cycle [s] *)
END_IF;

(* Heartbeat toggle generator (1.0 Hz period) *)
rHeartbeatTimer_s := rHeartbeatTimer_s + rDeltaTime;
IF (rHeartbeatTimer_s >= 0.500) THEN
    bHeartbeatBit := NOT bHeartbeatBit;
    rHeartbeatTimer_s := 0.0;
END_IF;

(* Master Reset Logic *)
IF (bReset) THEN
    bAlm_FrontTemp_HH := FALSE;
    bAlm_FrontTemp_H := FALSE;
    bAlm_FrontTemp_L := FALSE;
    bAlm_FrontTemp_LL := FALSE;
    bAlm_RearTemp_HH := FALSE;
    bAlm_RearTemp_H := FALSE;
    bAlm_RearTemp_L := FALSE;
    bAlm_RearTemp_LL := FALSE;
    bAlm_Offset_HH := FALSE;
    bAlm_Offset_H := FALSE;
    bAlm_Vib_HH := FALSE;
    bAlm_Vib_H := FALSE;
    bAlm_Torque_HH := FALSE;
    bAlm_Torque_H := FALSE;
    bAlm_Wear_HH := FALSE;
    bAlm_Wear_H := FALSE;
    bAlm_Chiller_LL := FALSE;
    bAlm_Chiller_L := FALSE;
    bEmergencyRetractRequested := FALSE;
    bFrontTMR_CriticalFailure := FALSE;
    bRearTMR_CriticalFailure := FALSE;
    bFrontTMR_Degraded_1oo2 := FALSE;
    bRearTMR_Degraded_1oo2 := FALSE;
    bFrontCh1_Healthy := TRUE;
    bFrontCh2_Healthy := TRUE;
    bFrontCh3_Healthy := TRUE;
    bRearCh1_Healthy := TRUE;
    bRearCh2_Healthy := TRUE;
    bRearCh3_Healthy := TRUE;
    tFrontDiscrepancyTimer_Ch1_s := 0.0;
    tFrontDiscrepancyTimer_Ch2_s := 0.0;
    tFrontDiscrepancyTimer_Ch3_s := 0.0;
    tRearDiscrepancyTimer_Ch1_s := 0.0;
    tRearDiscrepancyTimer_Ch2_s := 0.0;
    tRearDiscrepancyTimer_Ch3_s := 0.0;
    IF (eCurrentState = STATE_EMERGENCY_SAFE_HOLD) THEN
        eCurrentState := STATE_IDLE_STANDBY;
        bStateFirstScan := TRUE;
    END_IF;
END_IF;
""")

    # -------------------------------------------------------------------------
    # PHASE 1: 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS
    # -------------------------------------------------------------------------
    parts.append("""
(* ====================================================================================================================
   PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS
   Spindle Front Hybrid Ceramic Bearings (CH1, CH2, CH3) & Rear Angular Contact Bearings (CH1, CH2, CH3)
   ==================================================================================================================== *)

(* --- SUB-PHASE 1A: SPINDLE FRONT BEARING 2oo3 TMR VOTING --- *)
(* Calculate pairwise absolute temperature differentials *)
rTempDiff12 := ABS(rFrontBearingTemp_CH1_DegC - rFrontBearingTemp_CH2_DegC);
rTempDiff23 := ABS(rFrontBearingTemp_CH2_DegC - rFrontBearingTemp_CH3_DegC);
rTempDiff31 := ABS(rFrontBearingTemp_CH3_DegC - rFrontBearingTemp_CH1_DegC);

(* Channel 1 Discrepancy Evaluation against other channels *)
IF ((rTempDiff12 > rFrontDiscrepancyLimit_DegC) AND (rTempDiff31 > rFrontDiscrepancyLimit_DegC)) THEN
    tFrontDiscrepancyTimer_Ch1_s := tFrontDiscrepancyTimer_Ch1_s + rDeltaTime;
    IF (tFrontDiscrepancyTimer_Ch1_s >= tDiscrepancyTripDelay_s) THEN
        bFrontCh1_Healthy := FALSE;
    END_IF;
ELSE
    IF (tFrontDiscrepancyTimer_Ch1_s > 0.0) THEN
        tFrontDiscrepancyTimer_Ch1_s := tFrontDiscrepancyTimer_Ch1_s - (rDeltaTime * 0.5);
        IF (tFrontDiscrepancyTimer_Ch1_s < 0.0) THEN
            tFrontDiscrepancyTimer_Ch1_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Channel 2 Discrepancy Evaluation against other channels *)
IF ((rTempDiff12 > rFrontDiscrepancyLimit_DegC) AND (rTempDiff23 > rFrontDiscrepancyLimit_DegC)) THEN
    tFrontDiscrepancyTimer_Ch2_s := tFrontDiscrepancyTimer_Ch2_s + rDeltaTime;
    IF (tFrontDiscrepancyTimer_Ch2_s >= tDiscrepancyTripDelay_s) THEN
        bFrontCh2_Healthy := FALSE;
    END_IF;
ELSE
    IF (tFrontDiscrepancyTimer_Ch2_s > 0.0) THEN
        tFrontDiscrepancyTimer_Ch2_s := tFrontDiscrepancyTimer_Ch2_s - (rDeltaTime * 0.5);
        IF (tFrontDiscrepancyTimer_Ch2_s < 0.0) THEN
            tFrontDiscrepancyTimer_Ch2_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Channel 3 Discrepancy Evaluation against other channels *)
IF ((rTempDiff23 > rFrontDiscrepancyLimit_DegC) AND (rTempDiff31 > rFrontDiscrepancyLimit_DegC)) THEN
    tFrontDiscrepancyTimer_Ch3_s := tFrontDiscrepancyTimer_Ch3_s + rDeltaTime;
    IF (tFrontDiscrepancyTimer_Ch3_s >= tDiscrepancyTripDelay_s) THEN
        bFrontCh3_Healthy := FALSE;
    END_IF;
ELSE
    IF (tFrontDiscrepancyTimer_Ch3_s > 0.0) THEN
        tFrontDiscrepancyTimer_Ch3_s := tFrontDiscrepancyTimer_Ch3_s - (rDeltaTime * 0.5);
        IF (tFrontDiscrepancyTimer_Ch3_s < 0.0) THEN
            tFrontDiscrepancyTimer_Ch3_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Dynamic Median Selection & Redundancy Degradation Mode *)
IF (bFrontCh1_Healthy AND bFrontCh2_Healthy AND bFrontCh3_Healthy) THEN
    (* Full 3-channel healthy mode: Exact median selection *)
    bFrontTMR_Degraded_1oo2 := FALSE;
    bFrontTMR_CriticalFailure := FALSE;
    IF ((rFrontBearingTemp_CH1_DegC >= rFrontBearingTemp_CH2_DegC AND rFrontBearingTemp_CH1_DegC <= rFrontBearingTemp_CH3_DegC) OR
        (rFrontBearingTemp_CH1_DegC <= rFrontBearingTemp_CH2_DegC AND rFrontBearingTemp_CH1_DegC >= rFrontBearingTemp_CH3_DegC)) THEN
        rFrontMedian_DegC := rFrontBearingTemp_CH1_DegC;
    ELSIF ((rFrontBearingTemp_CH2_DegC >= rFrontBearingTemp_CH1_DegC AND rFrontBearingTemp_CH2_DegC <= rFrontBearingTemp_CH3_DegC) OR
           (rFrontBearingTemp_CH2_DegC <= rFrontBearingTemp_CH1_DegC AND rFrontBearingTemp_CH2_DegC >= rFrontBearingTemp_CH3_DegC)) THEN
        rFrontMedian_DegC := rFrontBearingTemp_CH2_DegC;
    ELSE
        rFrontMedian_DegC := rFrontBearingTemp_CH3_DegC;
    END_IF;
ELSIF (bFrontCh1_Healthy AND bFrontCh2_Healthy AND NOT bFrontCh3_Healthy) THEN
    (* Channel 3 faulted: Degrade to 1oo2 average of Ch1 and Ch2 *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := FALSE;
    rFrontMedian_DegC := (rFrontBearingTemp_CH1_DegC + rFrontBearingTemp_CH2_DegC) * 0.5;
ELSIF (bFrontCh1_Healthy AND NOT bFrontCh2_Healthy AND bFrontCh3_Healthy) THEN
    (* Channel 2 faulted: Degrade to 1oo2 average of Ch1 and Ch3 *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := FALSE;
    rFrontMedian_DegC := (rFrontBearingTemp_CH1_DegC + rFrontBearingTemp_CH3_DegC) * 0.5;
ELSIF (NOT bFrontCh1_Healthy AND bFrontCh2_Healthy AND bFrontCh3_Healthy) THEN
    (* Channel 1 faulted: Degrade to 1oo2 average of Ch2 and Ch3 *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := FALSE;
    rFrontMedian_DegC := (rFrontBearingTemp_CH2_DegC + rFrontBearingTemp_CH3_DegC) * 0.5;
ELSIF (bFrontCh1_Healthy AND NOT bFrontCh2_Healthy AND NOT bFrontCh3_Healthy) THEN
    (* Only Channel 1 surviving *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := FALSE;
    rFrontMedian_DegC := rFrontBearingTemp_CH1_DegC;
ELSIF (NOT bFrontCh1_Healthy AND bFrontCh2_Healthy AND NOT bFrontCh3_Healthy) THEN
    (* Only Channel 2 surviving *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := FALSE;
    rFrontMedian_DegC := rFrontBearingTemp_CH2_DegC;
ELSIF (NOT bFrontCh1_Healthy AND NOT bFrontCh2_Healthy AND bFrontCh3_Healthy) THEN
    (* Only Channel 3 surviving *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := FALSE;
    rFrontMedian_DegC := rFrontBearingTemp_CH3_DegC;
ELSE
    (* All 3 Front Bearing RTD channels faulted: Critical TMR Failure *)
    bFrontTMR_Degraded_1oo2 := TRUE;
    bFrontTMR_CriticalFailure := TRUE;
    rFrontMedian_DegC := rSpindleNoseHousingTemp_DegC + 10.0; (* Fail-safe synthetic estimation [deg C] *)
END_IF;

rVotedFrontBearingTemp_DegC := rFrontMedian_DegC;


(* --- SUB-PHASE 1B: SPINDLE REAR BEARING 2oo3 TMR VOTING --- *)
rTempDiff12 := ABS(rRearBearingTemp_CH1_DegC - rRearBearingTemp_CH2_DegC);
rTempDiff23 := ABS(rRearBearingTemp_CH2_DegC - rRearBearingTemp_CH3_DegC);
rTempDiff31 := ABS(rRearBearingTemp_CH3_DegC - rRearBearingTemp_CH1_DegC);

(* Rear Channel 1 Discrepancy Evaluation *)
IF ((rTempDiff12 > rRearDiscrepancyLimit_DegC) AND (rTempDiff31 > rRearDiscrepancyLimit_DegC)) THEN
    tRearDiscrepancyTimer_Ch1_s := tRearDiscrepancyTimer_Ch1_s + rDeltaTime;
    IF (tRearDiscrepancyTimer_Ch1_s >= tDiscrepancyTripDelay_s) THEN
        bRearCh1_Healthy := FALSE;
    END_IF;
ELSE
    IF (tRearDiscrepancyTimer_Ch1_s > 0.0) THEN
        tRearDiscrepancyTimer_Ch1_s := tRearDiscrepancyTimer_Ch1_s - (rDeltaTime * 0.5);
        IF (tRearDiscrepancyTimer_Ch1_s < 0.0) THEN
            tRearDiscrepancyTimer_Ch1_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Rear Channel 2 Discrepancy Evaluation *)
IF ((rTempDiff12 > rRearDiscrepancyLimit_DegC) AND (rTempDiff23 > rRearDiscrepancyLimit_DegC)) THEN
    tRearDiscrepancyTimer_Ch2_s := tRearDiscrepancyTimer_Ch2_s + rDeltaTime;
    IF (tRearDiscrepancyTimer_Ch2_s >= tDiscrepancyTripDelay_s) THEN
        bRearCh2_Healthy := FALSE;
    END_IF;
ELSE
    IF (tRearDiscrepancyTimer_Ch2_s > 0.0) THEN
        tRearDiscrepancyTimer_Ch2_s := tRearDiscrepancyTimer_Ch2_s - (rDeltaTime * 0.5);
        IF (tRearDiscrepancyTimer_Ch2_s < 0.0) THEN
            tRearDiscrepancyTimer_Ch2_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Rear Channel 3 Discrepancy Evaluation *)
IF ((rTempDiff23 > rRearDiscrepancyLimit_DegC) AND (rTempDiff31 > rRearDiscrepancyLimit_DegC)) THEN
    tRearDiscrepancyTimer_Ch3_s := tRearDiscrepancyTimer_Ch3_s + rDeltaTime;
    IF (tRearDiscrepancyTimer_Ch3_s >= tDiscrepancyTripDelay_s) THEN
        bRearCh3_Healthy := FALSE;
    END_IF;
ELSE
    IF (tRearDiscrepancyTimer_Ch3_s > 0.0) THEN
        tRearDiscrepancyTimer_Ch3_s := tRearDiscrepancyTimer_Ch3_s - (rDeltaTime * 0.5);
        IF (tRearDiscrepancyTimer_Ch3_s < 0.0) THEN
            tRearDiscrepancyTimer_Ch3_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Dynamic Median Selection & Redundancy Degradation Mode for Rear Bearings *)
IF (bRearCh1_Healthy AND bRearCh2_Healthy AND bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := FALSE;
    bRearTMR_CriticalFailure := FALSE;
    IF ((rRearBearingTemp_CH1_DegC >= rRearBearingTemp_CH2_DegC AND rRearBearingTemp_CH1_DegC <= rRearBearingTemp_CH3_DegC) OR
        (rRearBearingTemp_CH1_DegC <= rRearBearingTemp_CH2_DegC AND rRearBearingTemp_CH1_DegC >= rRearBearingTemp_CH3_DegC)) THEN
        rRearMedian_DegC := rRearBearingTemp_CH1_DegC;
    ELSIF ((rRearBearingTemp_CH2_DegC >= rRearBearingTemp_CH1_DegC AND rRearBearingTemp_CH2_DegC <= rRearBearingTemp_CH3_DegC) OR
           (rRearBearingTemp_CH2_DegC <= rRearBearingTemp_CH1_DegC AND rRearBearingTemp_CH2_DegC >= rRearBearingTemp_CH3_DegC)) THEN
        rRearMedian_DegC := rRearBearingTemp_CH2_DegC;
    ELSE
        rRearMedian_DegC := rRearBearingTemp_CH3_DegC;
    END_IF;
ELSIF (bRearCh1_Healthy AND bRearCh2_Healthy AND NOT bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := FALSE;
    rRearMedian_DegC := (rRearBearingTemp_CH1_DegC + rRearBearingTemp_CH2_DegC) * 0.5;
ELSIF (bRearCh1_Healthy AND NOT bRearCh2_Healthy AND bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := FALSE;
    rRearMedian_DegC := (rRearBearingTemp_CH1_DegC + rRearBearingTemp_CH3_DegC) * 0.5;
ELSIF (NOT bRearCh1_Healthy AND bRearCh2_Healthy AND bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := FALSE;
    rRearMedian_DegC := (rRearBearingTemp_CH2_DegC + rRearBearingTemp_CH3_DegC) * 0.5;
ELSIF (bRearCh1_Healthy AND NOT bRearCh2_Healthy AND NOT bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := FALSE;
    rRearMedian_DegC := rRearBearingTemp_CH1_DegC;
ELSIF (NOT bRearCh1_Healthy AND bRearCh2_Healthy AND NOT bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := FALSE;
    rRearMedian_DegC := rRearBearingTemp_CH2_DegC;
ELSIF (NOT bRearCh1_Healthy AND NOT bRearCh2_Healthy AND bRearCh3_Healthy) THEN
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := FALSE;
    rRearMedian_DegC := rRearBearingTemp_CH3_DegC;
ELSE
    bRearTMR_Degraded_1oo2 := TRUE;
    bRearTMR_CriticalFailure := TRUE;
    rRearMedian_DegC := rSpindleNoseHousingTemp_DegC + 8.0; (* Fail-safe synthetic estimation [deg C] *)
END_IF;

rVotedRearBearingTemp_DegC := rRearMedian_DegC;
""")

    # -------------------------------------------------------------------------
    # PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE THERMAL EXPANSION OBSERVER
    # -------------------------------------------------------------------------
    parts.append("""
(* ====================================================================================================================
   PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE THERMAL EXPANSION OBSERVER
   4x4 Discrete Linear Time-Invariant State Formulation with Luenberger Innovation Feedback
   x[k+1] = A * x[k] + B * u[k] + L * (y_meas[k] - C_sub * x[k])
   ==================================================================================================================== *)

(* Formulate Normalized Continuous-to-Discrete Disturbance Input Vector u *)
(* u1: Quadratic rotational speed friction term: (Speed / 30000.0)^2 *)
rIntermediateVal := rSpindleActualSpeed_RPM / 30000.0;
IF (rIntermediateVal < 0.0) THEN
    rIntermediateVal := 0.0;
ELSIF (rIntermediateVal > 1.2) THEN
    rIntermediateVal := 1.2;
END_IF;
u1_SpeedNorm_sq := rIntermediateVal * rIntermediateVal;

(* u2: Electromagnetic active power loss: Power_kW * (1.0 - Efficiency) *)
IF (rSpindleMotorPower_kW > 0.0) THEN
    u2_Power_kW := rSpindleMotorPower_kW * 0.125; (* Stator copper/iron losses estimated at 12.5% [kW] *)
ELSE
    u2_Power_kW := 0.0;
END_IF;

(* u3: Chiller thermal extraction power in kW: Q = m_dot * Cp * delta_T *)
(* Glycol mixture Cp ~ 3.85 [kJ/(kg*K)], density ~ 1.04 [kg/L], Q[kW] = (L/min / 60) * 1.04 * 3.85 * (T_return - T_supply) *)
IF (rChillerSupplyFlow_Lpm > 0.1 AND rChillerUnitRunning) THEN
    u3_Chiller_kW := (rChillerSupplyFlow_Lpm / 60.0) * 4.004 * (rChillerReturnTemp_DegC - rChillerSupplyTemp_DegC);
    IF (u3_Chiller_kW < 0.0) THEN
        u3_Chiller_kW := 0.0;
    END_IF;
ELSE
    u3_Chiller_kW := 0.0;
END_IF;

(* u4: Ambient environmental offset relative to standard calibration reference 20.0 deg C *)
u4_Ambient_DegC := rGantryAmbientTemp_DegC - 20.0;

(* Sensor Innovation Residuals: Difference between measured voted RTDs and predicted state temperatures *)
y_meas_Front_DegC := rVotedFrontBearingTemp_DegC;
y_meas_Rear_DegC := rVotedRearBearingTemp_DegC;
y_innov_Front_DegC := y_meas_Front_DegC - x1_FrontBearing_DegC;
y_innov_Rear_DegC := y_meas_Rear_DegC - x2_RearBearing_DegC;

(* --- EXPLICIT UNROLLED STATE UPDATE EQUATIONS (x[k+1] = A*x + B*u + L*e) --- *)

(* State 1: Front Hybrid Ceramic Bearing Temperature Estimation [deg C] *)
x1_Next_DegC := (A_11 * x1_FrontBearing_DegC)
              + (A_12 * x2_RearBearing_DegC)
              + (A_13 * x3_StatorCore_DegC)
              + (A_14 * x4_ShaftElongation_um)
              + (B_11 * u1_SpeedNorm_sq)
              + (B_12 * u2_Power_kW)
              + (B_13 * u3_Chiller_kW)
              + (B_14 * u4_Ambient_DegC)
              + (L_11 * y_innov_Front_DegC)
              + (L_12 * y_innov_Rear_DegC);

(* State 2: Rear Hybrid Ceramic Bearing Temperature Estimation [deg C] *)
x2_Next_DegC := (A_21 * x1_FrontBearing_DegC)
              + (A_22 * x2_RearBearing_DegC)
              + (A_23 * x3_StatorCore_DegC)
              + (A_24 * x4_ShaftElongation_um)
              + (B_21 * u1_SpeedNorm_sq)
              + (B_22 * u2_Power_kW)
              + (B_23 * u3_Chiller_kW)
              + (B_24 * u4_Ambient_DegC)
              + (L_21 * y_innov_Front_DegC)
              + (L_22 * y_innov_Rear_DegC);

(* State 3: Motor Stator Core & Housing Temperature Estimation [deg C] *)
x3_Next_DegC := (A_31 * x1_FrontBearing_DegC)
              + (A_32 * x2_RearBearing_DegC)
              + (A_33 * x3_StatorCore_DegC)
              + (A_34 * x4_ShaftElongation_um)
              + (B_31 * u1_SpeedNorm_sq)
              + (B_32 * u2_Power_kW)
              + (B_33 * u3_Chiller_kW)
              + (B_34 * u4_Ambient_DegC)
              + (L_31 * y_innov_Front_DegC)
              + (L_32 * y_innov_Rear_DegC);

(* State 4: Cumulative Shaft Axial Elongation & Tool Tip Drift [um] *)
x4_Next_um := (A_41 * (x1_FrontBearing_DegC - 20.0))
            + (A_42 * (x2_RearBearing_DegC - 20.0))
            + (A_43 * (x3_StatorCore_DegC - 20.0))
            + (A_44 * x4_ShaftElongation_um)
            + (B_41 * u1_SpeedNorm_sq)
            + (B_42 * u2_Power_kW)
            + (B_43 * u3_Chiller_kW)
            + (B_44 * u4_Ambient_DegC)
            + (L_41 * y_innov_Front_DegC)
            + (L_42 * y_innov_Rear_DegC);

(* Bound State-Space Integrations to Realistic Physical Envelopes *)
IF (x1_Next_DegC < 5.0) THEN x1_Next_DegC := 5.0; ELSIF (x1_Next_DegC > 120.0) THEN x1_Next_DegC := 120.0; END_IF;
IF (x2_Next_DegC < 5.0) THEN x2_Next_DegC := 5.0; ELSIF (x2_Next_DegC > 115.0) THEN x2_Next_DegC := 115.0; END_IF;
IF (x3_Next_DegC < 5.0) THEN x3_Next_DegC := 5.0; ELSIF (x3_Next_DegC > 140.0) THEN x3_Next_DegC := 140.0; END_IF;
IF (x4_Next_um < -10.0) THEN x4_Next_um := -10.0; ELSIF (x4_Next_um > 120.0) THEN x4_Next_um := 120.0; END_IF;

(* Latch Next States into Current State Registers *)
x1_FrontBearing_DegC := x1_Next_DegC;
x2_RearBearing_DegC := x2_Next_DegC;
x3_StatorCore_DegC := x3_Next_DegC;
x4_ShaftElongation_um := x4_Next_um;

(* Assign Estimated Telemetry Outputs *)
rEstimatedSpindleCoreTemp_DegC := (x1_FrontBearing_DegC * 0.6) + (x2_RearBearing_DegC * 0.4);
rEstimatedSpindleStatorTemp_DegC := x3_StatorCore_DegC;

(* Compute Raw Unfiltered Z-Axis Thermal Expansion Compensation Target [um] *)
(* Compensation requires negative displacement to cancel thermal expansion: Z_offset = -y_est *)
rRawCompOffset_Z_um := -1.0 * ( (C_1 * (x1_FrontBearing_DegC - 20.0))
                              + (C_2 * (x2_RearBearing_DegC - 20.0))
                              + (C_3 * (x3_StatorCore_DegC - 20.0))
                              + (C_4 * x4_ShaftElongation_um)
                              + (D_1 * u1_SpeedNorm_sq)
                              + (D_2 * u2_Power_kW) );

(* --- 2ND-ORDER CRITICALLY DAMPED ANTI-GOUGING SLEW & JERK LIMITING FILTER --- *)
(* Continuous Model: d2(y)/dt2 + 2*zeta*wn*d(y)/dt + wn^2*y = wn^2 * u_raw *)
(* Discrete Euler Integration: *)
rOffsetAccel_um_s2 := (rFilterOmegaN_rad_s * rFilterOmegaN_rad_s * (rRawCompOffset_Z_um - rFilteredOffset_Z_um))
                    - (2.0 * rFilterZeta * rFilterOmegaN_rad_s * rOffsetVelocity_um_s);

(* Clamp Filter Acceleration to Safe Jerk Envelope *)
IF (rOffsetAccel_um_s2 > rMaxOffsetAccel_um_s2) THEN
    rOffsetAccel_um_s2 := rMaxOffsetAccel_um_s2;
ELSIF (rOffsetAccel_um_s2 < -rMaxOffsetAccel_um_s2) THEN
    rOffsetAccel_um_s2 := -rMaxOffsetAccel_um_s2;
END_IF;

(* Integrate Velocity *)
rOffsetVelocity_um_s := rOffsetVelocity_um_s + (rOffsetAccel_um_s2 * rDeltaTime);

(* Clamp Velocity to Safe Feedrate Injection Envelope *)
IF (rOffsetVelocity_um_s > rMaxOffsetVel_um_s) THEN
    rOffsetVelocity_um_s := rMaxOffsetVel_um_s;
ELSIF (rOffsetVelocity_um_s < -rMaxOffsetVel_um_s) THEN
    rOffsetVelocity_um_s := -rMaxOffsetVel_um_s;
END_IF;

(* Integrate Position Offset *)
rFilteredOffset_Z_um := rFilteredOffset_Z_um + (rOffsetVelocity_um_s * rDeltaTime);

(* Assign Public Compensation Outputs *)
rThermalExpansionOffset_Z_um := rFilteredOffset_Z_um;
rFilteredCompOffset_Z_mm := rFilteredOffset_Z_um / 1000.0; (* Converted to millimeters for CNC interpolation [mm] *)
rCompOffsetVelocity_um_s := rOffsetVelocity_um_s;

IF (ABS(rFilteredOffset_Z_um) < 85.0 AND bMcodeOffsetInjectActive AND NOT bEmergencyRetractRequested) THEN
    bOffsetValid := TRUE;
ELSE
    bOffsetValid := FALSE;
END_IF;
""")

    # -------------------------------------------------------------------------
    # PHASE 3: NON-CONTACT LASER METROLOGY & ADAPTIVE TAYLOR TOOL WEAR MODEL
    # -------------------------------------------------------------------------
    parts.append("""
(* ====================================================================================================================
   PHASE 3: NON-CONTACT LASER METROLOGY & ADAPTIVE TAYLOR TOOL WEAR MODEL
   High-Speed Focused Laser Micrometer Occlusion Profiling & Physical Cutting Wear Accumulation
   ==================================================================================================================== *)

(* Calibration Trigger Execution *)
IF (bLaserCalibrateTrigger AND bLaserAirCurtainOK AND bLaserOpticsCleanOK) THEN
    rRefToolLength_mm := rLaserToolTipPosition_Z_mm;
    rRefToolDiameter_mm := rLaserToolEdgePosition_X_mm * 2.0;
    rFlankWear_VB_um := 0.0;
    rCraterWear_KT_um := 0.0;
    rToolLengthWear_DeltaZ_um := 0.0;
    rToolDiameterWear_DeltaD_um := 0.0;
    rToolDynamicRunout_um := 0.0;
    rCumulativeCutDistance_m := 0.0;
    rCumulativeCuttingEnergy_kJ := 0.0;
    bLaserCalibrated := TRUE;
    bLaserMeasurementComplete := TRUE;
END_IF;

(* Continuous Non-Contact Tool Scanning Evaluation *)
IF (bLaserScanInProgress AND bLaserCalibrated) THEN
    (* Evaluate Photodiode Beam Occlusion Level *)
    IF (rLaserBeamTransmission_Pct <= rLaserEdgeThreshold_Pct) THEN
        rLaserMeasuredLength_mm := rLaserToolTipPosition_Z_mm;
        rLaserMeasuredDiameter_mm := rLaserToolEdgePosition_X_mm * 2.0;

        (* Compute Geometric Loss relative to Initial Calibrated Master *)
        rToolLengthWear_DeltaZ_um := (rRefToolLength_mm - rLaserMeasuredLength_mm) * 1000.0;
        IF (rToolLengthWear_DeltaZ_um < 0.0) THEN
            rToolLengthWear_DeltaZ_um := 0.0; (* Length cannot dynamically grow *)
        END_IF;

        rToolDiameterWear_DeltaD_um := (rRefToolDiameter_mm - rLaserMeasuredDiameter_mm) * 1000.0;
        IF (rToolDiameterWear_DeltaD_um < 0.0) THEN
            rToolDiameterWear_DeltaD_um := 0.0;
        END_IF;

        (* Sample Dynamic Edge Runout across Spindle Rotation *)
        nLaserSpindleSamplesCount := nLaserSpindleSamplesCount + 1;
        IF (nLaserSpindleSamplesCount = 1) THEN
            rLaserRunoutMin_mm := rLaserMeasuredDiameter_mm;
            rLaserRunoutMax_mm := rLaserMeasuredDiameter_mm;
        ELSE
            IF (rLaserMeasuredDiameter_mm < rLaserRunoutMin_mm) THEN
                rLaserRunoutMin_mm := rLaserMeasuredDiameter_mm;
            END_IF;
            IF (rLaserMeasuredDiameter_mm > rLaserRunoutMax_mm) THEN
                rLaserRunoutMax_mm := rLaserMeasuredDiameter_mm;
            END_IF;
        END_IF;

        IF (nLaserSpindleSamplesCount >= 64) THEN
            rToolDynamicRunout_um := (rLaserRunoutMax_mm - rLaserRunoutMin_mm) * 1000.0;
            bLaserScanInProgress := FALSE;
            nLaserSpindleSamplesCount := 0;
            bLaserMeasurementComplete := TRUE;
        END_IF;
    END_IF;
END_IF;

(* --- MODIFIED USUI & TAYLOR CUTTING TOOL WEAR OBSERVER --- *)
(* Surface Cutting Speed: Vc = pi * D * N / 1000 [m/min] *)
IF (rProgrammedToolDiameter_mm > 1.0 AND rSpindleActualSpeed_RPM > 50.0) THEN
    rCuttingSpeed_Vc_m_min := (3.14159265 * rProgrammedToolDiameter_mm * rSpindleActualSpeed_RPM) / 1000.0;
ELSE
    rCuttingSpeed_Vc_m_min := 0.0;
END_IF;

(* Chip Load Per Tooth: fz = Vf / (N * Z) [mm/tooth] *)
IF (nProgrammedToolFlutes >= 1 AND rSpindleActualSpeed_RPM > 100.0) THEN
    rFeedPerTooth_Fz_mm := rProgrammedFeedrate_mm_min / (rSpindleActualSpeed_RPM * INT_TO_REAL(nProgrammedToolFlutes));
ELSE
    rFeedPerTooth_Fz_mm := 0.0;
END_IF;

(* Detect Active Metal Removal State *)
IF (rCuttingForceEstimated_N > 45.0 AND rCuttingSpeed_Vc_m_min > 10.0 AND rFeedPerTooth_Fz_mm > 0.005) THEN
    (* Accumulate Linear Tool Cutting Distance [m] *)
    rCumulativeCutDistance_m := rCumulativeCutDistance_m + ((rProgrammedFeedrate_mm_min / 60.0) * rDeltaTime);

    (* Accumulate Mechanical Cutting Dissipated Energy [kJ] *)
    (* Energy = Force * Distance = F_cut[N] * (Vf[m/s] * dt) / 1000.0 *)
    rCumulativeCuttingEnergy_kJ := rCumulativeCuttingEnergy_kJ + ((rCuttingForceEstimated_N * (rProgrammedFeedrate_mm_min / 60000.0) * rDeltaTime) / 1000.0);

    (* Effective Cutting Power [kW] = F_cut[N] * Vc[m/s] / 1000.0 *)
    rEffectiveCuttingPower_kW := (rCuttingForceEstimated_N * (rCuttingSpeed_Vc_m_min / 60.0)) / 1000.0;

    (* Tool-Tip Cutting Edge Temperature Estimation via Modified Loewen-Shaw Relation [K] *)
    rEstimatedToolTipTemp_K := 293.15 + (18.5 * SQRT(rCuttingSpeed_Vc_m_min * rFeedPerTooth_Fz_mm * 1000.0) * (rCuttingForceEstimated_N / 250.0));
    IF (rEstimatedToolTipTemp_K > 1450.0) THEN
        rEstimatedToolTipTemp_K := 1450.0;
    END_IF;

    (* Usui Flank Wear Rate Equation: d(VB)/dt = A * sigma_contact * Vc * exp(-B / T_tip) *)
    (* Contact normal stress approximated as proportional to cutting force: sigma ~ k_n * F_cut *)
    rIntermediateVal := rUsuiA * (rCuttingForceEstimated_N / 120.0) * (rCuttingSpeed_Vc_m_min / 60.0) * EXP(-1.0 * rUsuiB / rEstimatedToolTipTemp_K);

    (* Integrate Flank Wear Increment [um] *)
    rFlankWear_VB_um := rFlankWear_VB_um + (rIntermediateVal * rDeltaTime * 1000.0);

    (* Reconcile with Measured Laser Diameter Wear if calibrated *)
    IF (rToolDiameterWear_DeltaD_um > 0.0 AND rToolDiameterWear_DeltaD_um > rFlankWear_VB_um) THEN
        (* Blend sensor measurement with observer model: 80% model, 20% measurement update *)
        rFlankWear_VB_um := (rFlankWear_VB_um * 0.8) + (rToolDiameterWear_DeltaD_um * 0.2);
    END_IF;

    (* Estimate Crater Wear Depth KT [um] *)
    rCraterWear_KT_um := rCraterWear_KT_um + (rIntermediateVal * 0.35 * rDeltaTime * 1000.0);
ELSE
    rEffectiveCuttingPower_kW := 0.0;
    rEstimatedToolTipTemp_K := 293.15 + (rVotedFrontBearingTemp_DegC - 20.0);
END_IF;

rCalculatedFlankWear_VB_um := rFlankWear_VB_um;

(* Tool Life Remaining Calculation [%] *)
IF (rMaxFlankWear_VB_um > 1.0) THEN
    rEstimatedToolRemainingLife_Pct := (1.0 - (rFlankWear_VB_um / rMaxFlankWear_VB_um)) * 100.0;
    IF (rEstimatedToolRemainingLife_Pct < 0.0) THEN
        rEstimatedToolRemainingLife_Pct := 0.0;
        bToolLifeExpired := TRUE;
    ELSE
        bToolLifeExpired := FALSE;
    END_IF;
ELSE
    rEstimatedToolRemainingLife_Pct := 100.0;
    bToolLifeExpired := FALSE;
END_IF;
""")

    # -------------------------------------------------------------------------
    # PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION & CHATTER HARMONIC AVOIDANCE
    # -------------------------------------------------------------------------
    parts.append("""
(* ====================================================================================================================
   PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) & CHATTER SUPPRESSION
   Projected Gradient Descent (PGD) Over Horizon Np=5, Nc=3 with Spindle Speed Variation (SSV)
   ==================================================================================================================== *)

(* Compute Triaxial Spindle Nose RMS Vibration Magnitude [g] *)
rTriaxialVibrationMag_g := SQRT((rSpindleVibrationRMS_X_g * rSpindleVibrationRMS_X_g)
                              + (rSpindleVibrationRMS_Y_g * rSpindleVibrationRMS_Y_g)
                              + (rSpindleVibrationRMS_Z_g * rSpindleVibrationRMS_Z_g));

(* Chatter Detection Threshold Logic *)
IF (rTriaxialVibrationMag_g >= rMaxAllowableVibration_g OR rSpindleVibrationRMS_Z_g >= (rMaxAllowableVibration_g * 0.85)) THEN
    bChatterAlarmTriggered := TRUE;
    bSSV_Enabled := TRUE;
ELSE
    IF (rTriaxialVibrationMag_g < (rMaxAllowableVibration_g - DEADBAND_VIB_g)) THEN
        bChatterAlarmTriggered := FALSE;
    END_IF;
END_IF;

(* --- SPINDLE SPEED VARIATION (SSV) CHATTER HARMONIC AVOIDANCE GENERATOR --- *)
IF (bSSV_Enabled AND rSpindleActualSpeed_RPM > 200.0) THEN
    bChatterSuppressionActive := TRUE;
    rSSV_PhaseAccumulator_rad := rSSV_PhaseAccumulator_rad + (2.0 * 3.14159265 * rSSV_Frequency_Hz * rDeltaTime);
    IF (rSSV_PhaseAccumulator_rad >= (2.0 * 3.14159265)) THEN
        rSSV_PhaseAccumulator_rad := rSSV_PhaseAccumulator_rad - (2.0 * 3.14159265);
    END_IF;
    (* Sinusoidal Spindle Speed Modulation Override: Override = 100% + Amp * sin(phi) *)
    rSSV_SpeedModulation_Pct := rSSV_Amplitude_Pct * SIN(rSSV_PhaseAccumulator_rad);
    rSpindleSpeedOverride_Pct := 100.0 + rSSV_SpeedModulation_Pct;
ELSE
    bChatterSuppressionActive := FALSE;
    rSpindleSpeedOverride_Pct := 100.0;
    rSSV_SpeedModulation_Pct := 0.0;
    rSSV_PhaseAccumulator_rad := 0.0;
END_IF;

(* --- RECEDING-HORIZON MPC OPTIMIZER (PROJECTED GRADIENT DESCENT) --- *)
(* Controls Feedrate Override [%] to balance Cutting Force, Chatter Vibration, and Spindle Motor Power *)
IF (eCurrentState = STATE_CUT_ROUGHING_ADAPTIVE_MPC OR eCurrentState = STATE_CHATTER_DETECT_HARMONIC_AVOID) THEN
    bAdaptiveFeedOverrideActive := TRUE;

    (* Constrained PGD Optimization Loop (Deterministic 8 Iterations) *)
    FOR nPGD_Iteration := 1 TO nMaxPGD_Iterations DO
        (* Analytical Gradient Calculation of Cost Function J w.r.t control inputs U0, U1, U2 *)
        (* dJ/dU0 = 2*w_F*(F_pred - F_target)*dF/dU0 + 2*w_V*(Vib_pred)*dVib/dU0 + 2*w_P*(Power_pred)*dPower/dU0 + 2*w_du*(U0 - 100) *)
        rGrad_U0 := (2.0 * w_CuttingForce * (rCuttingForceEstimated_N - rTargetCuttingForce_N) * 4.5)
                  + (2.0 * w_VibrationRMS * rTriaxialVibrationMag_g * 0.025)
                  + (2.0 * w_SpindlePower * (rSpindleMotorPower_kW - rRatedSpindlePower_kW) * 0.15)
                  + (2.0 * w_DeltaOverride * (rOverrideCmd_U0 - 100.0) * 0.05);

        rGrad_U1 := (2.0 * w_CuttingForce * (rCuttingForceEstimated_N - rTargetCuttingForce_N) * 4.2)
                  + (2.0 * w_VibrationRMS * rTriaxialVibrationMag_g * 0.020)
                  + (2.0 * w_SpindlePower * (rSpindleMotorPower_kW - rRatedSpindlePower_kW) * 0.12)
                  + (2.0 * w_DeltaOverride * (rOverrideCmd_U1 - rOverrideCmd_U0) * 0.05);

        rGrad_U2 := (2.0 * w_CuttingForce * (rCuttingForceEstimated_N - rTargetCuttingForce_N) * 3.8)
                  + (2.0 * w_VibrationRMS * rTriaxialVibrationMag_g * 0.015)
                  + (2.0 * w_SpindlePower * (rSpindleMotorPower_kW - rRatedSpindlePower_kW) * 0.10)
                  + (2.0 * w_DeltaOverride * (rOverrideCmd_U2 - rOverrideCmd_U1) * 0.05);

        (* Gradient Descent Step: U = U - gamma * Grad *)
        rOverrideCmd_U0 := rOverrideCmd_U0 - (rPGD_StepSize * rGrad_U0);
        rOverrideCmd_U1 := rOverrideCmd_U1 - (rPGD_StepSize * rGrad_U1);
        rOverrideCmd_U2 := rOverrideCmd_U2 - (rPGD_StepSize * rGrad_U2);

        (* Projection Operator: Box Constraints 50.0% <= Override <= 125.0% *)
        IF (rOverrideCmd_U0 < 50.0) THEN rOverrideCmd_U0 := 50.0; ELSIF (rOverrideCmd_U0 > 125.0) THEN rOverrideCmd_U0 := 125.0; END_IF;
        IF (rOverrideCmd_U1 < 50.0) THEN rOverrideCmd_U1 := 50.0; ELSIF (rOverrideCmd_U1 > 125.0) THEN rOverrideCmd_U1 := 125.0; END_IF;
        IF (rOverrideCmd_U2 < 50.0) THEN rOverrideCmd_U2 := 50.0; ELSIF (rOverrideCmd_U2 > 125.0) THEN rOverrideCmd_U2 := 125.0; END_IF;

        (* Inter-step Slew Rate Constraint between Control Horizons: |U_{j} - U_{j-1}| <= 6.0% *)
        IF ((rOverrideCmd_U1 - rOverrideCmd_U0) > 6.0) THEN
            rOverrideCmd_U1 := rOverrideCmd_U0 + 6.0;
        ELSIF ((rOverrideCmd_U1 - rOverrideCmd_U0) < -6.0) THEN
            rOverrideCmd_U1 := rOverrideCmd_U0 - 6.0;
        END_IF;

        IF ((rOverrideCmd_U2 - rOverrideCmd_U1) > 6.0) THEN
            rOverrideCmd_U2 := rOverrideCmd_U1 + 6.0;
        ELSIF ((rOverrideCmd_U2 - rOverrideCmd_U1) < -6.0) THEN
            rOverrideCmd_U2 := rOverrideCmd_U1 - 6.0;
        END_IF;
    END_FOR;

    (* Apply First Control Step U0 with Dynamic Slew Limiting *)
    IF (bChatterAlarmTriggered) THEN
        (* Rapid backoff: allow fast override reduction up to 25% per second *)
        rAdaptiveFeedrateOverride_Pct := rAdaptiveFeedrateOverride_Pct - (25.0 * rDeltaTime);
        IF (rAdaptiveFeedrateOverride_Pct < rOverrideCmd_U0) THEN
            rAdaptiveFeedrateOverride_Pct := rOverrideCmd_U0;
        END_IF;
    ELSE
        (* Normal smooth approach towards U0 *)
        IF (rAdaptiveFeedrateOverride_Pct < rOverrideCmd_U0) THEN
            rAdaptiveFeedrateOverride_Pct := rAdaptiveFeedrateOverride_Pct + (8.0 * rDeltaTime);
            IF (rAdaptiveFeedrateOverride_Pct > rOverrideCmd_U0) THEN
                rAdaptiveFeedrateOverride_Pct := rOverrideCmd_U0;
            END_IF;
        ELSIF (rAdaptiveFeedrateOverride_Pct > rOverrideCmd_U0) THEN
            rAdaptiveFeedrateOverride_Pct := rAdaptiveFeedrateOverride_Pct - (12.0 * rDeltaTime);
            IF (rAdaptiveFeedrateOverride_Pct < rOverrideCmd_U0) THEN
                rAdaptiveFeedrateOverride_Pct := rOverrideCmd_U0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    bAdaptiveFeedOverrideActive := FALSE;
    rAdaptiveFeedrateOverride_Pct := 100.0;
    rOverrideCmd_U0 := 100.0;
    rOverrideCmd_U1 := 100.0;
    rOverrideCmd_U2 := 100.0;
END_IF;
""")

    # -------------------------------------------------------------------------
    # PHASE 5: 12-STAGE PACKML PRODUCTION FINITE STATE MACHINE (FSM)
    # -------------------------------------------------------------------------
    parts.append("""
(* ====================================================================================================================
   PHASE 5: 12-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE (FSM)
   Deterministic Gantry Machining Center Operational State Sequencing
   ==================================================================================================================== *)

(* State Dwell Time Accumulation *)
tStateTimer_sec := tStateTimer_sec + rDeltaTime;
nStateCycleCount := nStateCycleCount + 1;

CASE eCurrentState OF

    STATE_IDLE_STANDBY:
        (* State 0: Machine in Standby, Spindle Stopped, Background Thermal Observer Active *)
        bSystemReady := TRUE;
        bEmergencyRetractRequested := FALSE;
        rAdaptiveFeedrateOverride_Pct := 100.0;
        rSpindleSpeedOverride_Pct := 100.0;
        bSSV_Enabled := FALSE;

        IF (bLaserCalibrateTrigger) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_TOOL_CALL_INSPECTION;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (bSpindleDriveReady AND bChillerUnitRunning AND rSpindleActualSpeed_RPM > 100.0) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_THERMAL_PROBE_READ_STABILIZE;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_TOOL_CALL_INSPECTION:
        (* State 10: Tool Call Active, Verifying Tool Number, Shutter Opening *)
        IF (bStateFirstScan) THEN
            bLaserMeasurementComplete := FALSE;
            bStateFirstScan := FALSE;
        END_IF;

        IF (bLaserAirCurtainOK AND bLaserOpticsCleanOK AND tStateTimer_sec >= 0.250) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_LASER_CALIBRATE_PROFILING;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (tStateTimer_sec >= 5.000) THEN
            (* Timeout waiting for optical air curtain *)
            ePreviousState := eCurrentState;
            eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_LASER_CALIBRATE_PROFILING:
        (* State 20: Non-Contact Optical Laser Beam Profiling of Length and Diameter *)
        IF (bStateFirstScan) THEN
            bLaserScanInProgress := TRUE;
            nLaserSpindleSamplesCount := 0;
            bStateFirstScan := FALSE;
        END_IF;

        IF (bLaserMeasurementComplete AND tStateTimer_sec >= 0.500) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_THERMAL_PROBE_READ_STABILIZE;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (tStateTimer_sec >= 8.000) THEN
            (* Laser profiling scan timeout *)
            bLaserScanInProgress := FALSE;
            ePreviousState := eCurrentState;
            eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_THERMAL_PROBE_READ_STABILIZE:
        (* State 30: Spindle Running Up, Chiller Verification, 2oo3 TMR Parity Check *)
        IF (bStateFirstScan) THEN
            bStateFirstScan := FALSE;
        END_IF;

        IF (bFrontTMR_CriticalFailure OR bRearTMR_CriticalFailure) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (bMcodeOffsetInjectActive AND rChillerSupplyFlow_Lpm >= ALM_CHILLER_FLOW_L_Lpm AND tStateTimer_sec >= 1.000) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_ACTIVE_OFFSET_COMPENSATE_ENGAGE;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_ACTIVE_OFFSET_COMPENSATE_ENGAGE:
        (* State 40: Ramping Z-Axis Dynamic Thermal Offset into CNC Position Loop *)
        IF (bStateFirstScan) THEN
            bStateFirstScan := FALSE;
        END_IF;

        IF (bOffsetValid AND tStateTimer_sec >= 0.350) THEN
            IF (rCuttingForceEstimated_N > 120.0) THEN
                ePreviousState := eCurrentState;
                eCurrentState := STATE_CUT_ROUGHING_ADAPTIVE_MPC;
                tStateTimer_sec := 0.0;
                bStateFirstScan := TRUE;
            ELSIF (rCuttingForceEstimated_N > 20.0 AND rCuttingForceEstimated_N <= 120.0) THEN
                ePreviousState := eCurrentState;
                eCurrentState := STATE_CUT_FINISHING_MICRO_TOLERANCE;
                tStateTimer_sec := 0.0;
                bStateFirstScan := TRUE;
            END_IF;
        END_IF;

    STATE_CUT_ROUGHING_ADAPTIVE_MPC:
        (* State 50: Heavy Material Roughing, MPC Adaptive Override Optimizing MRR *)
        IF (bStateFirstScan) THEN
            bStateFirstScan := FALSE;
        END_IF;

        IF (bChatterAlarmTriggered) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_CHATTER_DETECT_HARMONIC_AVOID;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (bToolLifeExpired OR rFlankWear_VB_um >= ALM_WEAR_HH_um) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_TOOL_RETRACT_PARK;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (rCuttingForceEstimated_N < 30.0 AND tStateTimer_sec >= 3.000) THEN
            (* Roughing completed, transition to intermediate wear check *)
            ePreviousState := eCurrentState;
            eCurrentState := STATE_INTER_PASS_LASER_WEAR_UPDATE;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_CHATTER_DETECT_HARMONIC_AVOID:
        (* State 60: Resonant Chatter Active, SSV Engaged, Backing Off Feedrate *)
        IF (bStateFirstScan) THEN
            bSSV_Enabled := TRUE;
            bStateFirstScan := FALSE;
        END_IF;

        IF (NOT bChatterAlarmTriggered AND tStateTimer_sec >= 1.500) THEN
            bSSV_Enabled := FALSE;
            ePreviousState := eCurrentState;
            eCurrentState := STATE_CUT_ROUGHING_ADAPTIVE_MPC;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (rTriaxialVibrationMag_g >= ALM_VIB_HH_g AND tStateTimer_sec >= 0.800) THEN
            (* Severe destructive vibration abort *)
            ePreviousState := eCurrentState;
            eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_INTER_PASS_LASER_WEAR_UPDATE:
        (* State 70: Intermediate Retract to Laser Gate to Measure Flank Wear VB *)
        IF (bStateFirstScan) THEN
            bLaserScanInProgress := TRUE;
            bLaserMeasurementComplete := FALSE;
            bStateFirstScan := FALSE;
        END_IF;

        IF (bLaserMeasurementComplete AND tStateTimer_sec >= 0.600) THEN
            IF (bToolLifeExpired) THEN
                ePreviousState := eCurrentState;
                eCurrentState := STATE_TOOL_RETRACT_PARK;
            ELSE
                ePreviousState := eCurrentState;
                eCurrentState := STATE_CUT_FINISHING_MICRO_TOLERANCE;
            END_IF;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (tStateTimer_sec >= 6.000) THEN
            (* Laser timeout *)
            ePreviousState := eCurrentState;
            eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_CUT_FINISHING_MICRO_TOLERANCE:
        (* State 80: High-Precision Finishing, Micron-Level Z-Axis Tracking *)
        IF (bStateFirstScan) THEN
            rAdaptiveFeedrateOverride_Pct := 100.0;
            bAdaptiveFeedOverrideActive := FALSE;
            bStateFirstScan := FALSE;
        END_IF;

        IF (NOT bMcodeOffsetInjectActive OR (rCuttingForceEstimated_N < 10.0 AND tStateTimer_sec >= 2.000)) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_ACTIVE_OFFSET_RAMP_DOWN;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (bChatterAlarmTriggered) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_CHATTER_DETECT_HARMONIC_AVOID;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_ACTIVE_OFFSET_RAMP_DOWN:
        (* State 90: Controlled Ramp-Down of Thermal Compensation Offset to Zero *)
        IF (bStateFirstScan) THEN
            bStateFirstScan := FALSE;
        END_IF;

        IF (ABS(rFilteredCompOffset_Z_mm) < 0.001 AND tStateTimer_sec >= 0.500) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_TOOL_RETRACT_PARK;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        ELSIF (tStateTimer_sec >= 4.000) THEN
            (* Force zero offset on timeout *)
            rFilteredOffset_Z_um := 0.0;
            ePreviousState := eCurrentState;
            eCurrentState := STATE_TOOL_RETRACT_PARK;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_TOOL_RETRACT_PARK:
        (* State 100: Safe Z-Axis Retract to Tool Changer Height *)
        IF (bStateFirstScan) THEN
            bOffsetValid := FALSE;
            bAdaptiveFeedOverrideActive := FALSE;
            bChatterSuppressionActive := FALSE;
            bStateFirstScan := FALSE;
        END_IF;

        IF (rSpindleActualSpeed_RPM < 50.0 AND tStateTimer_sec >= 1.000) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_CHIP_CLEAR_SPINDLE_AIR_PURGE;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_CHIP_CLEAR_SPINDLE_AIR_PURGE:
        (* State 110: Spindle Positive Air Purge Blast & Laser Shutter Protection *)
        IF (bStateFirstScan) THEN
            bStateFirstScan := FALSE;
        END_IF;

        IF (tStateTimer_sec >= 2.000) THEN
            ePreviousState := eCurrentState;
            eCurrentState := STATE_IDLE_STANDBY;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

    STATE_EMERGENCY_SAFE_HOLD:
        (* State 999: Catastrophic Fault / Safe Stop Latched *)
        bEmergencyRetractRequested := TRUE;
        bOffsetValid := FALSE;
        bAdaptiveFeedOverrideActive := FALSE;
        bChatterSuppressionActive := FALSE;
        bSSV_Enabled := FALSE;
        rAdaptiveFeedrateOverride_Pct := 0.0;
        rSpindleSpeedOverride_Pct := 100.0;

        (* Await Operator Reset & Fault Rectification *)
        IF (bReset AND NOT (bFrontTMR_CriticalFailure OR bRearTMR_CriticalFailure OR bAlm_FrontTemp_HH OR bAlm_Vib_HH)) THEN
            bEmergencyRetractRequested := FALSE;
            ePreviousState := eCurrentState;
            eCurrentState := STATE_IDLE_STANDBY;
            tStateTimer_sec := 0.0;
            bStateFirstScan := TRUE;
        END_IF;

ELSE
    (* Invalid State Recovery Trap *)
    eCurrentState := STATE_EMERGENCY_SAFE_HOLD;
    tStateTimer_sec := 0.0;
    bStateFirstScan := TRUE;
END_CASE;

wPackMLStateID := eCurrentState;
""")

    # -------------------------------------------------------------------------
    # PHASE 6: ISA-18.2 MULTI-TIERED ALARMS & BIT-PACKED STATUS WORDS
    # -------------------------------------------------------------------------
    parts.append("""
(* ====================================================================================================================
   PHASE 6: ISA-18.2 MULTI-TIERED ALARMS & BIT-PACKED AUTOMATION STATUS WORDS
   Multi-Tier (HH, H, L, LL) Evaluation with 2.0 [deg C] / 5.0 [um] Deadband Hysteresis
   ==================================================================================================================== *)

(* --- 1. SPINDLE FRONT BEARING TEMPERATURE ALARMS --- *)
(* High-High Critical Trip *)
IF (rVotedFrontBearingTemp_DegC >= ALM_FRONT_TEMP_HH_DegC) THEN
    tDebounce_FrontTemp_HH_s := tDebounce_FrontTemp_HH_s + rDeltaTime;
    IF (tDebounce_FrontTemp_HH_s >= 0.200) THEN
        bAlm_FrontTemp_HH := TRUE;
        bEmergencyRetractRequested := TRUE;
    END_IF;
ELSE
    IF (rVotedFrontBearingTemp_DegC < (ALM_FRONT_TEMP_HH_DegC - DEADBAND_TEMP_DegC)) THEN
        tDebounce_FrontTemp_HH_s := 0.0;
        IF (NOT bReset) THEN
            (* Latch HH alarms until explicit reset according to ISA-18.2 *)
        ELSE
            bAlm_FrontTemp_HH := FALSE;
        END_IF;
    END_IF;
END_IF;

(* High Warning *)
IF (rVotedFrontBearingTemp_DegC >= ALM_FRONT_TEMP_H_DegC) THEN
    tDebounce_FrontTemp_H_s := tDebounce_FrontTemp_H_s + rDeltaTime;
    IF (tDebounce_FrontTemp_H_s >= 0.500) THEN
        bAlm_FrontTemp_H := TRUE;
    END_IF;
ELSE
    IF (rVotedFrontBearingTemp_DegC < (ALM_FRONT_TEMP_H_DegC - DEADBAND_TEMP_DegC)) THEN
        tDebounce_FrontTemp_H_s := 0.0;
        bAlm_FrontTemp_H := FALSE;
    END_IF;
END_IF;

(* Low Warning *)
IF (rVotedFrontBearingTemp_DegC <= ALM_FRONT_TEMP_L_DegC AND bSpindleDriveReady) THEN
    tDebounce_FrontTemp_L_s := tDebounce_FrontTemp_L_s + rDeltaTime;
    IF (tDebounce_FrontTemp_L_s >= 1.000) THEN
        bAlm_FrontTemp_L := TRUE;
    END_IF;
ELSE
    IF (rVotedFrontBearingTemp_DegC > (ALM_FRONT_TEMP_L_DegC + DEADBAND_TEMP_DegC)) THEN
        tDebounce_FrontTemp_L_s := 0.0;
        bAlm_FrontTemp_L := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip *)
IF (rVotedFrontBearingTemp_DegC <= ALM_FRONT_TEMP_LL_DegC AND bSpindleDriveReady) THEN
    tDebounce_FrontTemp_LL_s := tDebounce_FrontTemp_LL_s + rDeltaTime;
    IF (tDebounce_FrontTemp_LL_s >= 0.500) THEN
        bAlm_FrontTemp_LL := TRUE;
    END_IF;
ELSE
    IF (rVotedFrontBearingTemp_DegC > (ALM_FRONT_TEMP_LL_DegC + DEADBAND_TEMP_DegC)) THEN
        tDebounce_FrontTemp_LL_s := 0.0;
        IF (bReset) THEN
            bAlm_FrontTemp_LL := FALSE;
        END_IF;
    END_IF;
END_IF;


(* --- 2. SPINDLE REAR BEARING TEMPERATURE ALARMS --- *)
(* High-High Critical Trip *)
IF (rVotedRearBearingTemp_DegC >= ALM_REAR_TEMP_HH_DegC) THEN
    tDebounce_RearTemp_HH_s := tDebounce_RearTemp_HH_s + rDeltaTime;
    IF (tDebounce_RearTemp_HH_s >= 0.200) THEN
        bAlm_RearTemp_HH := TRUE;
        bEmergencyRetractRequested := TRUE;
    END_IF;
ELSE
    IF (rVotedRearBearingTemp_DegC < (ALM_REAR_TEMP_HH_DegC - DEADBAND_TEMP_DegC)) THEN
        tDebounce_RearTemp_HH_s := 0.0;
        IF (bReset) THEN
            bAlm_RearTemp_HH := FALSE;
        END_IF;
    END_IF;
END_IF;

(* High Warning *)
IF (rVotedRearBearingTemp_DegC >= ALM_REAR_TEMP_H_DegC) THEN
    tDebounce_RearTemp_H_s := tDebounce_RearTemp_H_s + rDeltaTime;
    IF (tDebounce_RearTemp_H_s >= 0.500) THEN
        bAlm_RearTemp_H := TRUE;
    END_IF;
ELSE
    IF (rVotedRearBearingTemp_DegC < (ALM_REAR_TEMP_H_DegC - DEADBAND_TEMP_DegC)) THEN
        tDebounce_RearTemp_H_s := 0.0;
        bAlm_RearTemp_H := FALSE;
    END_IF;
END_IF;

(* Low Warning *)
IF (rVotedRearBearingTemp_DegC <= ALM_REAR_TEMP_L_DegC AND bSpindleDriveReady) THEN
    tDebounce_RearTemp_L_s := tDebounce_RearTemp_L_s + rDeltaTime;
    IF (tDebounce_RearTemp_L_s >= 1.000) THEN
        bAlm_RearTemp_L := TRUE;
    END_IF;
ELSE
    IF (rVotedRearBearingTemp_DegC > (ALM_REAR_TEMP_L_DegC + DEADBAND_TEMP_DegC)) THEN
        tDebounce_RearTemp_L_s := 0.0;
        bAlm_RearTemp_L := FALSE;
    END_IF;
END_IF;

(* Low-Low Critical Trip *)
IF (rVotedRearBearingTemp_DegC <= ALM_REAR_TEMP_LL_DegC AND bSpindleDriveReady) THEN
    tDebounce_RearTemp_LL_s := tDebounce_RearTemp_LL_s + rDeltaTime;
    IF (tDebounce_RearTemp_LL_s >= 0.500) THEN
        bAlm_RearTemp_LL := TRUE;
    END_IF;
ELSE
    IF (rVotedRearBearingTemp_DegC > (ALM_REAR_TEMP_LL_DegC + DEADBAND_TEMP_DegC)) THEN
        tDebounce_RearTemp_LL_s := 0.0;
        IF (bReset) THEN
            bAlm_RearTemp_LL := FALSE;
        END_IF;
    END_IF;
END_IF;


(* --- 3. Z-AXIS THERMAL GROWTH COMPENSATION OFFSET ALARMS --- *)
(* High-High Critical Elongation *)
IF (ABS(rFilteredOffset_Z_um) >= ALM_OFFSET_Z_HH_um) THEN
    tDebounce_Offset_HH_s := tDebounce_Offset_HH_s + rDeltaTime;
    IF (tDebounce_Offset_HH_s >= 0.250) THEN
        bAlm_Offset_HH := TRUE;
    END_IF;
ELSE
    IF (ABS(rFilteredOffset_Z_um) < (ALM_OFFSET_Z_HH_um - DEADBAND_OFFSET_um)) THEN
        tDebounce_Offset_HH_s := 0.0;
        IF (bReset) THEN
            bAlm_Offset_HH := FALSE;
        END_IF;
    END_IF;
END_IF;

(* High Warning *)
IF (ABS(rFilteredOffset_Z_um) >= ALM_OFFSET_Z_H_um) THEN
    tDebounce_Offset_H_s := tDebounce_Offset_H_s + rDeltaTime;
    IF (tDebounce_Offset_H_s >= 0.500) THEN
        bAlm_Offset_H := TRUE;
    END_IF;
ELSE
    IF (ABS(rFilteredOffset_Z_um) < (ALM_OFFSET_Z_H_um - DEADBAND_OFFSET_um)) THEN
        tDebounce_Offset_H_s := 0.0;
        bAlm_Offset_H := FALSE;
    END_IF;
END_IF;


(* --- 4. SPINDLE NOSE TRIAXIAL VIBRATION RMS ALARMS --- *)
(* High-High Catastrophic Chatter / Bearing Damage Risk *)
IF (rTriaxialVibrationMag_g >= ALM_VIB_HH_g) THEN
    tDebounce_Vib_HH_s := tDebounce_Vib_HH_s + rDeltaTime;
    IF (tDebounce_Vib_HH_s >= 0.150) THEN
        bAlm_Vib_HH := TRUE;
        bEmergencyRetractRequested := TRUE;
    END_IF;
ELSE
    IF (rTriaxialVibrationMag_g < (ALM_VIB_HH_g - DEADBAND_VIB_g)) THEN
        tDebounce_Vib_HH_s := 0.0;
        IF (bReset) THEN
            bAlm_Vib_HH := FALSE;
        END_IF;
    END_IF;
END_IF;

(* High Chatter Warning *)
IF (rTriaxialVibrationMag_g >= ALM_VIB_H_g) THEN
    tDebounce_Vib_H_s := tDebounce_Vib_H_s + rDeltaTime;
    IF (tDebounce_Vib_H_s >= 0.300) THEN
        bAlm_Vib_H := TRUE;
    END_IF;
ELSE
    IF (rTriaxialVibrationMag_g < (ALM_VIB_H_g - DEADBAND_VIB_g)) THEN
        tDebounce_Vib_H_s := 0.0;
        bAlm_Vib_H := FALSE;
    END_IF;
END_IF;


(* --- 5. SPINDLE MOTOR DRIVE ELECTROMAGNETIC TORQUE OVERLOAD ALARMS --- *)
(* High-High Severe Overload Trip *)
IF (rSpindleMotorTorque_Nm >= ALM_TORQUE_HH_Nm) THEN
    tDebounce_Torque_HH_s := tDebounce_Torque_HH_s + rDeltaTime;
    IF (tDebounce_Torque_HH_s >= 0.200) THEN
        bAlm_Torque_HH := TRUE;
    END_IF;
ELSE
    IF (rSpindleMotorTorque_Nm < (ALM_TORQUE_HH_Nm - DEADBAND_TORQUE_Nm)) THEN
        tDebounce_Torque_HH_s := 0.0;
        IF (bReset) THEN
            bAlm_Torque_HH := FALSE;
        END_IF;
    END_IF;
END_IF;

(* High Overload Warning *)
IF (rSpindleMotorTorque_Nm >= ALM_TORQUE_H_Nm) THEN
    tDebounce_Torque_H_s := tDebounce_Torque_H_s + rDeltaTime;
    IF (tDebounce_Torque_H_s >= 0.600) THEN
        bAlm_Torque_H := TRUE;
    END_IF;
ELSE
    IF (rSpindleMotorTorque_Nm < (ALM_TORQUE_H_Nm - DEADBAND_TORQUE_Nm)) THEN
        tDebounce_Torque_H_s := 0.0;
        bAlm_Torque_H := FALSE;
    END_IF;
END_IF;


(* --- 6. CUTTING TOOL FLANK WEAR LIMIT ALARMS --- *)
(* High-High Tool Breakage / Chipping Risk *)
IF (rFlankWear_VB_um >= ALM_WEAR_HH_um) THEN
    tDebounce_Wear_HH_s := tDebounce_Wear_HH_s + rDeltaTime;
    IF (tDebounce_Wear_HH_s >= 0.100) THEN
        bAlm_Wear_HH := TRUE;
        bToolLifeExpired := TRUE;
    END_IF;
ELSE
    IF (rFlankWear_VB_um < (ALM_WEAR_HH_um - DEADBAND_WEAR_um)) THEN
        tDebounce_Wear_HH_s := 0.0;
        IF (bReset) THEN
            bAlm_Wear_HH := FALSE;
        END_IF;
    END_IF;
END_IF;

(* High Tool Life Expiry Warning *)
IF (rFlankWear_VB_um >= ALM_WEAR_H_um) THEN
    tDebounce_Wear_H_s := tDebounce_Wear_H_s + rDeltaTime;
    IF (tDebounce_Wear_H_s >= 0.500) THEN
        bAlm_Wear_H := TRUE;
    END_IF;
ELSE
    IF (rFlankWear_VB_um < (ALM_WEAR_H_um - DEADBAND_WEAR_um)) THEN
        tDebounce_Wear_H_s := 0.0;
        bAlm_Wear_H := FALSE;
    END_IF;
END_IF;


(* --- 7. CHILLED GLYCOL SUPPLY FLOW ALARMS --- *)
(* Low-Low Loss of Spindle Cooling Trip *)
IF (rChillerSupplyFlow_Lpm <= ALM_CHILLER_FLOW_LL_Lpm AND bSpindleDriveReady) THEN
    tDebounce_Chiller_LL_s := tDebounce_Chiller_LL_s + rDeltaTime;
    IF (tDebounce_Chiller_LL_s >= 0.400) THEN
        bAlm_Chiller_LL := TRUE;
        bEmergencyRetractRequested := TRUE;
    END_IF;
ELSE
    IF (rChillerSupplyFlow_Lpm > (ALM_CHILLER_FLOW_LL_Lpm + 1.0)) THEN
        tDebounce_Chiller_LL_s := 0.0;
        IF (bReset) THEN
            bAlm_Chiller_LL := FALSE;
        END_IF;
    END_IF;
END_IF;

(* Low Coolant Flow Warning *)
IF (rChillerSupplyFlow_Lpm <= ALM_CHILLER_FLOW_L_Lpm AND bSpindleDriveReady) THEN
    tDebounce_Chiller_L_s := tDebounce_Chiller_L_s + rDeltaTime;
    IF (tDebounce_Chiller_L_s >= 1.000) THEN
        bAlm_Chiller_L := TRUE;
    END_IF;
ELSE
    IF (rChillerSupplyFlow_Lpm > (ALM_CHILLER_FLOW_L_Lpm + 1.0)) THEN
        tDebounce_Chiller_L_s := 0.0;
        bAlm_Chiller_L := FALSE;
    END_IF;
END_IF;


(* ====================================================================================================================
   32-BIT PACKED INDUSTRIAL AUTOMATION STATUS WORD (dwMachiningStatusWord)
   ==================================================================================================================== *)
dwMachiningStatusWord := 16#0000_0000;

IF (bSystemReady) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0001; END_IF; (* Bit 0 *)
IF (bOffsetValid) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0002; END_IF; (* Bit 1 *)
IF (bLaserMeasurementComplete) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0004; END_IF; (* Bit 2 *)
IF (bAdaptiveFeedOverrideActive) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0008; END_IF; (* Bit 3 *)
IF (bChatterSuppressionActive) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0010; END_IF; (* Bit 4 *)
IF (bToolLifeExpired) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0020; END_IF; (* Bit 5 *)
IF (bEmergencyRetractRequested) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0040; END_IF; (* Bit 6 *)
IF (rSpindleActualSpeed_RPM >= (rSpindleCommandSpeed_RPM * 0.95) AND rSpindleCommandSpeed_RPM > 50.0) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0080; (* Bit 7: Spindle At Speed *)
END_IF;
IF (rChillerSupplyFlow_Lpm >= ALM_CHILLER_FLOW_L_Lpm AND bChillerUnitRunning) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0100; (* Bit 8: Coolant Flow Healthy *)
END_IF;
IF (bFrontCh1_Healthy AND bFrontCh2_Healthy AND bFrontCh3_Healthy) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0200; (* Bit 9: Front Bearing TMR 3oo3 Healthy *)
END_IF;
IF (bRearCh1_Healthy AND bRearCh2_Healthy AND bRearCh3_Healthy) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0400; (* Bit 10: Rear Bearing TMR 3oo3 Healthy *)
END_IF;
IF (bFrontTMR_Degraded_1oo2) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_0800; END_IF; (* Bit 11 *)
IF (bRearTMR_Degraded_1oo2) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_1000; END_IF; (* Bit 12 *)
IF (NOT bLaserOpticsCleanOK) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_2000; END_IF; (* Bit 13 *)
IF (bToolDynamicRunout_um > 25.0) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_4000; END_IF; (* Bit 14: Excessive Tool Runout *)
IF (bSSV_Enabled) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0000_8000; END_IF; (* Bit 15: SSV Active *)

(* PackML Active State Mapping in Status Word Bits 16..27 *)
IF (eCurrentState = STATE_IDLE_STANDBY) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0001_0000; END_IF; (* Bit 16 *)
IF (eCurrentState = STATE_TOOL_CALL_INSPECTION) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0002_0000; END_IF; (* Bit 17 *)
IF (eCurrentState = STATE_LASER_CALIBRATE_PROFILING) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0004_0000; END_IF; (* Bit 18 *)
IF (eCurrentState = STATE_THERMAL_PROBE_READ_STABILIZE) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0008_0000; END_IF; (* Bit 19 *)
IF (eCurrentState = STATE_ACTIVE_OFFSET_COMPENSATE_ENGAGE) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0010_0000; END_IF; (* Bit 20 *)
IF (eCurrentState = STATE_CUT_ROUGHING_ADAPTIVE_MPC) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0020_0000; END_IF; (* Bit 21 *)
IF (eCurrentState = STATE_CHATTER_DETECT_HARMONIC_AVOID) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0040_0000; END_IF; (* Bit 22 *)
IF (eCurrentState = STATE_INTER_PASS_LASER_WEAR_UPDATE) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0080_0000; END_IF; (* Bit 23 *)
IF (eCurrentState = STATE_CUT_FINISHING_MICRO_TOLERANCE) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0100_0000; END_IF; (* Bit 24 *)
IF (eCurrentState = STATE_ACTIVE_OFFSET_RAMP_DOWN) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0200_0000; END_IF; (* Bit 25 *)
IF (eCurrentState = STATE_TOOL_RETRACT_PARK) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0400_0000; END_IF; (* Bit 26 *)
IF (eCurrentState = STATE_CHIP_CLEAR_SPINDLE_AIR_PURGE) THEN dwMachiningStatusWord := dwMachiningStatusWord OR 16#0800_0000; END_IF; (* Bit 27 *)

(* Composite Health Status Bits 28..31 *)
IF (bAlm_FrontTemp_H OR bAlm_RearTemp_H OR bAlm_Offset_H OR bAlm_Vib_H OR bAlm_Torque_H OR bAlm_Wear_H OR bAlm_Chiller_L) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#1000_0000; (* Bit 28: Warning Active *)
END_IF;
IF (bAlm_FrontTemp_HH OR bAlm_RearTemp_HH OR bAlm_Offset_HH OR bAlm_Vib_HH OR bAlm_Torque_HH OR bAlm_Wear_HH OR bAlm_Chiller_LL) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#2000_0000; (* Bit 29: Alarm Active *)
END_IF;
IF (eCurrentState = STATE_EMERGENCY_SAFE_HOLD OR bEmergencyRetractRequested) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#4000_0000; (* Bit 30: Critical Trip Latched *)
END_IF;
IF (bHeartbeatBit) THEN
    dwMachiningStatusWord := dwMachiningStatusWord OR 16#8000_0000; (* Bit 31: Heartbeat Diagnostic Toggle *)
END_IF;


(* ====================================================================================================================
   32-BIT PACKED ISA-18.2 ALARM STATUS WORD (dwISAAlarmStatusWord)
   ==================================================================================================================== *)
dwISAAlarmStatusWord := 16#0000_0000;

IF (bAlm_FrontTemp_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0001; END_IF; (* Bit 0 *)
IF (bAlm_FrontTemp_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0002; END_IF; (* Bit 1 *)
IF (bAlm_FrontTemp_L) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0004; END_IF; (* Bit 2 *)
IF (bAlm_FrontTemp_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0008; END_IF; (* Bit 3 *)

IF (bAlm_RearTemp_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0010; END_IF; (* Bit 4 *)
IF (bAlm_RearTemp_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0020; END_IF; (* Bit 5 *)
IF (bAlm_RearTemp_L) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0040; END_IF; (* Bit 6 *)
IF (bAlm_RearTemp_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0080; END_IF; (* Bit 7 *)

IF (bAlm_Offset_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0100; END_IF; (* Bit 8 *)
IF (bAlm_Offset_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0200; END_IF; (* Bit 9 *)

IF (bAlm_Vib_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0400; END_IF; (* Bit 10 *)
IF (bAlm_Vib_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_0800; END_IF; (* Bit 11 *)

IF (bAlm_Torque_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_1000; END_IF; (* Bit 12 *)
IF (bAlm_Torque_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_2000; END_IF; (* Bit 13 *)

IF (bAlm_Wear_H) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_4000; END_IF; (* Bit 14 *)
IF (bAlm_Wear_HH) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0000_8000; END_IF; (* Bit 15 *)

IF (bAlm_Chiller_L) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0001_0000; END_IF; (* Bit 16 *)
IF (bAlm_Chiller_LL) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0002_0000; END_IF; (* Bit 17 *)

IF (bFrontTMR_CriticalFailure) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0004_0000; END_IF; (* Bit 18 *)
IF (bRearTMR_CriticalFailure) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0008_0000; END_IF; (* Bit 19 *)

IF (NOT bLaserAirCurtainOK) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0010_0000; END_IF; (* Bit 20 *)
IF (NOT bLaserOpticsCleanOK) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0020_0000; END_IF; (* Bit 21 *)
IF (bLaserScanInProgress AND tStateTimer_sec > 6.000) THEN
    dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0040_0000; (* Bit 22: Laser Scan Timeout *)
END_IF;
IF (bFrontTMR_Degraded_1oo2 OR bRearTMR_Degraded_1oo2) THEN
    dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0080_0000; (* Bit 23: TMR Degraded to 1oo2 *)
END_IF;
IF (bChatterAlarmTriggered) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0100_0000; END_IF; (* Bit 24 *)
IF (bToolLifeExpired) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0200_0000; END_IF; (* Bit 25 *)
IF (NOT bOffsetValid AND bMcodeOffsetInjectActive) THEN
    dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0400_0000; (* Bit 26: Offset Injection Invalidation *)
END_IF;
IF (rOffsetVelocity_um_s >= rMaxOffsetVel_um_s OR rOffsetVelocity_um_s <= -rMaxOffsetVel_um_s) THEN
    dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#0800_0000; (* Bit 27: Offset Velocity Clamped *)
END_IF;
IF (rOffsetAccel_um_s2 >= rMaxOffsetAccel_um_s2 OR rOffsetAccel_um_s2 <= -rMaxOffsetAccel_um_s2) THEN
    dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#1000_0000; (* Bit 28: Offset Acceleration Clamped *)
END_IF;
IF (rTriaxialVibrationMag_g > 3.00) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#2000_0000; END_IF; (* Bit 29 *)
IF (bEmergencyRetractRequested) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#4000_0000; END_IF; (* Bit 30 *)
IF (eCurrentState = STATE_EMERGENCY_SAFE_HOLD) THEN dwISAAlarmStatusWord := dwISAAlarmStatusWord OR 16#8000_0000; END_IF; (* Bit 31 *)

bFirstRunComplete := TRUE;
END_FUNCTION_BLOCK
""")

    code = "".join(parts)
    return code

if __name__ == "__main__":
    code = build_st_code()
    print("Generated ST Code character count:", len(code))
    
    # Check syntax parity locally
    open_comments = code.count("(*")
    close_comments = code.count("*)")
    print(f"Comments: (* = {open_comments}, *) = {close_comments}")
    
    # Save temporary file to test with validate_iec.py
    with open("temp_cnc_test.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Wrote temp_cnc_test.st")
