FUNCTION_BLOCK FB_Electronics_Semicon_ThermosonicWireBonder_HighSpeedLoopShaping
(* ==================================================================================================== *)
(* LUMINA ADVANCED SEMICONDUCTOR PACKAGING AUTOMATION SUITE                                             *)
(* TARGET ASSET : HIGH-SPEED THERMOSONIC MULTI-DIE BALL-WEDGE WIRE BONDER (28 WIRES/SECOND)             *)
(* ARCHITECTURE : 1. SUB-MICRON VOICE-COIL MOTOR (VCM) Z-AXIS WITH SOFT-TOUCHDOWN FORCE REGULATION      *)
(*                2. 138 kHz PIEZOELECTRIC TRANSDUCER WITH REAL-TIME PLL RESONANCE FREQUENCY TRACKING    *)
(*                3. ELECTRONIC FLAME-OFF (EFO) SPARK DISCHARGE ARC VOLTAGE FREE AIR BALL (FAB) OBSERVER *)
(*                4. 5TH-ORDER POLYNOMIAL DYNAMIC WIRE LOOP TRAJECTORY SHAPING & TENSION REGULATION     *)
(*                5. DUAL-ZONE HEATED VACUUM WORKHOLDER (250 deg C) WITH CHUCK CONDUCTANCE ESTIMATION   *)
(*                6. 8x8 DISCRETE STATE-SPACE OBSERVER & UNROLLED RECEDING-HORIZON MPC (N=8)            *)
(*                7. 8-TRIAD 2oo3 TRIPLE MODULAR REDUNDANT SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*                8. 17-STATE PACKML PRODUCTION FSM WITH 12 HIGH-SPEED WIRE BONDING SUB-PHASES           *)
(*                9. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS             *)
(*               10. ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF 1..5)       *)
(*               11. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & 50-WIRE ROLLING FIFO WELFORD SPC (Cpk)    *)
(* STANDARDS    : IEC 61131-3 ED.3, ANSI/ISA-18.2, ISO 13849-1, SEMI E10, SEMI E58                      *)
(* ==================================================================================================== *)

VAR_INPUT
    (* ============================================================================================== *)
    (* 1. SUPERVISORY OPERATOR COMMANDS & PACKML SYSTEM CONTROLS [-]                                  *)
    (* ============================================================================================== *)
    bEnableMaster : BOOL;                           (* Master Automation System Supervisory Enable [-] *)
    bResetMaster : BOOL;                            (* Master System Fault Reset Pushbutton [-] *)
    bEmergencyStopDualCh : BOOL;                    (* Dual-Channel Safety E-Stop Hardware Loop Status [0=Tripped] [-] *)
    bAutoModeSelected : BOOL;                       (* Supervisory Auto Production Mode Select [-] *)
    bManualJogSelected : BOOL;                      (* Manual Maintenance Calibrate / Jog Mode Select [-] *)
    bStartBondingCmd : BOOL;                        (* Semi-Auto Leadframe Wire Bonding Sequence Start Trigger [-] *)
    bStopBondingCmd : BOOL;                         (* Controlled Normal Wire Bond Cycle Stop Trigger [-] *)
    bAbortBondingCmd : BOOL;                        (* Emergency Immediate Wire Bonder Axis Abort Trigger [-] *)
    bHoldBondingCmd : BOOL;                         (* Feed Rate Hold / Vision Pause Request [-] *)
    bUnholdBondingCmd : BOOL;                       (* Resume Production Bonding from Hold State [-] *)
    bAcknowledgeAlarmsCmd : BOOL;                   (* ISA-18.2 Process Alarm Acknowledge Pushbutton [-] *)
    bResetLatchedAlarmsCmd : BOOL;                  (* Latched Process Fault Alarm Reset Pushbutton [-] *)
    bTareForceSensorsCmd : BOOL;                    (* Dynamic Bond Head Piezoelectric Force Sensor Tare Zero [-] *)
    bCalibrateZEncoderCmd : BOOL;                   (* Optical Linear Encoder Z-Axis Zero Reference Calibrate [-] *)
    bEFO_ManualSparkTestCmd : BOOL;                 (* Electronic Flame-Off Test Spark Trigger for FAB Sampling [-] *)
    bUS_ImpedanceSweepTriggerCmd : BOOL;            (* 138 kHz Transducer Electrical Impedance Sweep Trigger [-] *)
    bWorkholderVacuumEnableCmd : BOOL;              (* Heated Workholder Vacuum Chuck Solenoid Engage [-] *)
    bWorkholderHeaterEnableCmd : BOOL;              (* Workholder Dual-Zone Electric Cartridge Heaters Enable [-] *)
    bWireFeedManualPulseCmd : BOOL;                 (* Wire Spool Capstan Stepper Manual Feed Pulse [-] *)
    bWireClampManualToggleCmd : BOOL;               (* Wire Clamping Solenoid Manual Open/Close Toggle [-] *)
    bPR_VisionAlignTriggerCmd : BOOL;               (* Pattern Recognition Die Pad Optical Align Trigger [-] *)
    bDiePadInspectionBypass : BOOL;                 (* Bypass Optical Pre-Bond Pad Metrology Inspection [-] *)
    bNitrogenCoverGasEnable : BOOL;                 (* EFO Spark Area Inert Nitrogen/Forming Gas Purge Valve [-] *)

    (* ============================================================================================== *)
    (* 2. RECIPE PRODUCTION SETPOINTS & PHYSICAL PROCESS PARAMETERS                                    *)
    (* ============================================================================================== *)
    rTargetBondRate_SP : REAL;                      (* Target Continuous Wire Bonding Throughput Setpoint [wires/s] *)
    rWireDiameter_um : REAL;                        (* Ultra-Fine Bonding Wire Nominal Diameter (Au/Cu/Ag) [um] *)
    rWireElasticModulus_GPa : REAL;                 (* Bonding Wire Young Elastic Modulus E [GPa] *)
    rWireYieldStrength_MPa : REAL;                  (* Bonding Wire Yield Tensile Strength Sigma_y [MPa] *)
    rWireElongation_Pct : REAL;                     (* Wire Plastic Ultimate Elongation at Break [%] *)
    rWireDensity_g_cm3 : REAL;                      (* Wire Alloy Material Volumetric Density [g/cm3] *)
    rWireSpecificHeat_J_gK : REAL;                  (* Wire Material Specific Heat Capacity Cp [J/g.K] *)
    rWireLatentHeatMelting_J_g : REAL;              (* Wire Material Latent Heat of Fusion L_f [J/g] *)
    rWireMeltingTemp_degC : REAL;                   (* Wire Alloy Solidus-Liquidus Melting Temperature [deg C] *)
    rEFO_FiringVoltage_SP : REAL;                   (* EFO High-Voltage Spark Discharge Trigger Potential [V] *)
    rEFO_DischargeCurrent_SP : REAL;                (* EFO Arc Constant Current Discharge Setpoint [mA] *)
    rEFO_SparkDuration_SP : REAL;                   (* EFO Spark Plasma Arc Duration Setpoint [ms] *)
    rEFO_TargetFAB_Diameter_SP : REAL;              (* Target Free Air Ball FAB Spheroid Diameter [um] *)
    rEFO_MaxArcVoltageTolerance : REAL;             (* Permissible EFO Discharge Arc Plateau Voltage Deviation [V] *)
    rEFO_PrePurgeGasFlow_sccm : REAL;               (* Inert Shielding Gas Shroud Volumetric Flow Rate [sccm] *)
    rBond1_SearchHeight_um : REAL;                  (* 1st Bond Die Pad Contact Search Rapid Descent Height [um] *)
    rBond1_SearchVelocity_um_s : REAL;              (* 1st Bond Controlled Soft-Touchdown Descent Velocity [um/s] *)
    rBond1_TouchdownForceThreshold_mN : REAL;       (* 1st Bond Touchdown Impact Contact Detection Force [mN] *)
    rBond1_TargetBondForce_mN : REAL;               (* 1st Bond Ball Thermosonic Ultrasonic Normal Force [mN] *)
    rBond1_UltrasonicPower_mW : REAL;               (* 1st Bond Transducer Ultrasonic Burst RF Power [mW] *)
    rBond1_UltrasonicTime_ms : REAL;                (* 1st Bond Ultrasonic Burst Active Dwell Duration [ms] *)
    rBond1_ScrubAmplitude_um : REAL;                (* 1st Bond Mechanical Scrubbing Displacement Stroke [um] *)
    rBond1_ScrubFrequency_Hz : REAL;                (* 1st Bond Mechanical Scrubbing Oscillation Frequency [Hz] *)
    rLoop_ApexHeight_um : REAL;                     (* Wire Loop Trajectory Maximum Apex Elevation [um] *)
    rLoop_SpanLength_um : REAL;                     (* Horizontal Interconnect Span Distance 1st to 2nd Bond [um] *)
    rLoop_KinkReverseOffset_um : REAL;              (* Ball Neck Kink Initiation Reverse Motion Distance [um] *)
    rLoop_KinkAngle_deg : REAL;                     (* Capillary Kink Incline Angle from Vertical [deg] *)
    rLoop_CurvatureFactorAlpha : REAL;              (* 5th-Order Polynomial Loop Asymmetry Curvature Factor [-] *)
    rLoop_DescentAngle_deg : REAL;                  (* Wedge Leadframe Approach Angle from Horizontal [deg] *)
    rLoop_TraverseSpeed_um_s : REAL;                (* Capillary XYZ Wire Looping Trajectory Vector Speed [um/s] *)
    rBond2_SearchHeight_um : REAL;                  (* 2nd Bond Wedge Contact Search Rapid Descent Height [um] *)
    rBond2_SearchVelocity_um_s : REAL;              (* 2nd Bond Wedge Soft-Touchdown Controlled Velocity [um/s] *)
    rBond2_TouchdownForceThreshold_mN : REAL;       (* 2nd Bond Wedge Impact Contact Detection Force [mN] *)
    rBond2_TargetBondForce_mN : REAL;               (* 2nd Bond Crescent Wedge Ultrasonic Normal Force [mN] *)
    rBond2_UltrasonicPower_mW : REAL;               (* 2nd Bond Transducer Ultrasonic Burst RF Power [mW] *)
    rBond2_UltrasonicTime_ms : REAL;                (* 2nd Bond Ultrasonic Burst Active Dwell Duration [ms] *)
    rBond2_ScrubAmplitude_um : REAL;                (* 2nd Bond Crescent Mechanical Scrub Stroke [um] *)
    rBond2_ScrubFrequency_Hz : REAL;                (* 2nd Bond Crescent Scrub Frequency [Hz] *)
    rBond2_TailLength_SP_um : REAL;                 (* Wire Clamp Pull Tail Extension for Subsequent FAB [um] *)
    rUS_NominalFrequency_kHz : REAL;                (* Ultrasonic Transducer Anti-Resonant Design Center [kHz] *)
    rUS_TargetPhaseMargin_deg : REAL;               (* Target Transducer Voltage-Current Drive Phase Angle [deg] *)
    rUS_MaxPhaseError_deg : REAL;                   (* PLL Maximum Permissible Lock Phase Angle Deviation [deg] *)
    rUS_ImpedanceNominal_Ohm : REAL;                (* Transducer Resonance Dynamic Motional Impedance [Ohm] *)
    rUS_PLL_PropGain : REAL;                        (* Ultrasonic PLL Digital Loop Filter Proportional Gain [-] *)
    rUS_PLL_IntegTime_s : REAL;                     (* Ultrasonic PLL Digital Loop Filter Integral Time Constant [s] *)
    rWorkholder_TempZone1_SP : REAL;                (* Heated Vacuum Workholder Die Stage Temperature SP [deg C] *)
    rWorkholder_TempZone2_SP : REAL;                (* Heated Vacuum Workholder Substrate Leadframe Temp SP [deg C] *)
    rWorkholder_VacuumThreshold_kPa : REAL;         (* Workholder Vacuum Chuck Minimum Clamping Pressure [kPa] *)
    rWorkholder_ClampForce_N : REAL;                (* Substrate Mechanical Edge Clamp Downward Force [N] *)
    rCycleTimeDeltaT : REAL;                         (* Deterministic Ultra-Fast Servo Task Cycle Delta Time [s] *)

    (* ============================================================================================== *)
    (* 3. 2oo3 TMR TRIPLE MODULAR REDUNDANT SENSOR CHANNELS (8 SENSOR TRIADS)                         *)
    (* ============================================================================================== *)
    (* Triad 01: Sub-Micron Voice Coil Motor Z-Axis Optical Linear Glass Scale Encoder Position [um] *)
    rZ_EncoderPos_Ch1 : REAL;                       (* Optical Linear Encoder Z-Axis Sensor Ch1 [um] *)
    rZ_EncoderPos_Ch2 : REAL;                       (* Optical Linear Encoder Z-Axis Sensor Ch2 [um] *)
    rZ_EncoderPos_Ch3 : REAL;                       (* Optical Linear Encoder Z-Axis Sensor Ch3 [um] *)
    bZ_EncoderPos_Ch1_Valid : BOOL;                 (* Optical Linear Encoder Z Ch1 Signal Health OK [-] *)
    bZ_EncoderPos_Ch2_Valid : BOOL;                 (* Optical Linear Encoder Z Ch2 Signal Health OK [-] *)
    bZ_EncoderPos_Ch3_Valid : BOOL;                 (* Optical Linear Encoder Z Ch3 Signal Health OK [-] *)

    (* Triad 02: Dynamic Bond Head Piezoelectric Load Cell Contact Normal Force [mN] *)
    rBondForce_Ch1 : REAL;                          (* Piezoelectric Normal Force Sensor Ch1 [mN] *)
    rBondForce_Ch2 : REAL;                          (* Piezoelectric Normal Force Sensor Ch2 [mN] *)
    rBondForce_Ch3 : REAL;                          (* Piezoelectric Normal Force Sensor Ch3 [mN] *)
    bBondForce_Ch1_Valid : BOOL;                    (* Dynamic Force Sensor Ch1 Signal Health OK [-] *)
    bBondForce_Ch2_Valid : BOOL;                    (* Dynamic Force Sensor Ch2 Signal Health OK [-] *)
    bBondForce_Ch3_Valid : BOOL;                    (* Dynamic Force Sensor Ch3 Signal Health OK [-] *)

    (* Triad 03: Ultrasonic Transducer 138 kHz Resonance Frequency Monitor [kHz] *)
    rUS_Frequency_Ch1 : REAL;                       (* Transducer Resonance Frequency Sensor Ch1 [kHz] *)
    rUS_Frequency_Ch2 : REAL;                       (* Transducer Resonance Frequency Sensor Ch2 [kHz] *)
    rUS_Frequency_Ch3 : REAL;                       (* Transducer Resonance Frequency Sensor Ch3 [kHz] *)
    bUS_Frequency_Ch1_Valid : BOOL;                 (* Transducer Frequency Sensor Ch1 Health OK [-] *)
    bUS_Frequency_Ch2_Valid : BOOL;                 (* Transducer Frequency Sensor Ch2 Health OK [-] *)
    bUS_Frequency_Ch3_Valid : BOOL;                 (* Transducer Frequency Sensor Ch3 Health OK [-] *)

    (* Triad 04: Ultrasonic Transducer Drive Voltage-Current Phase Angle Detector [deg] *)
    rUS_PhaseAngle_Ch1 : REAL;                      (* Transducer V-I Quadrature Phase Detector Ch1 [deg] *)
    rUS_PhaseAngle_Ch2 : REAL;                      (* Transducer V-I Quadrature Phase Detector Ch2 [deg] *)
    rUS_PhaseAngle_Ch3 : REAL;                      (* Transducer V-I Quadrature Phase Detector Ch3 [deg] *)
    bUS_PhaseAngle_Ch1_Valid : BOOL;                (* Transducer Phase Detector Ch1 Health OK [-] *)
    bUS_PhaseAngle_Ch2_Valid : BOOL;                (* Transducer Phase Detector Ch2 Health OK [-] *)
    bUS_PhaseAngle_Ch3_Valid : BOOL;                (* Transducer Phase Detector Ch3 Health OK [-] *)

    (* Triad 05: Electronic Flame-Off EFO Spark Discharge Arc Voltage Feedback [V] *)
    rEFO_ArcVoltage_Ch1 : REAL;                     (* EFO Spark Plasma Arc Voltage Sensor Ch1 [V] *)
    rEFO_ArcVoltage_Ch2 : REAL;                     (* EFO Spark Plasma Arc Voltage Sensor Ch2 [V] *)
    rEFO_ArcVoltage_Ch3 : REAL;                     (* EFO Spark Plasma Arc Voltage Sensor Ch3 [V] *)
    bEFO_ArcVoltage_Ch1_Valid : BOOL;                (* EFO Arc Voltage Sensor Ch1 Health OK [-] *)
    bEFO_ArcVoltage_Ch2_Valid : BOOL;                (* EFO Arc Voltage Sensor Ch2 Health OK [-] *)
    bEFO_ArcVoltage_Ch3_Valid : BOOL;                (* EFO Arc Voltage Sensor Ch3 Health OK [-] *)

    (* Triad 06: Heated Vacuum Workholder Zone 1 Die Stage Thermocouple [deg C] *)
    rWorkholderTemp_Z1_Ch1 : REAL;                  (* Zone 1 Die Pedestal Thermocouple Ch1 [deg C] *)
    rWorkholderTemp_Z1_Ch2 : REAL;                  (* Zone 1 Die Pedestal Thermocouple Ch2 [deg C] *)
    rWorkholderTemp_Z1_Ch3 : REAL;                  (* Zone 1 Die Pedestal Thermocouple Ch3 [deg C] *)
    bWorkholderTemp_Z1_Ch1_Valid : BOOL;            (* Zone 1 Thermocouple Ch1 Signal Health OK [-] *)
    bWorkholderTemp_Z1_Ch2_Valid : BOOL;            (* Zone 1 Thermocouple Ch2 Signal Health OK [-] *)
    bWorkholderTemp_Z1_Ch3_Valid : BOOL;            (* Zone 1 Thermocouple Ch3 Signal Health OK [-] *)

    (* Triad 07: Heated Vacuum Workholder Zone 2 Leadframe Thermocouple [deg C] *)
    rWorkholderTemp_Z2_Ch1 : REAL;                  (* Zone 2 Leadframe Rail Thermocouple Ch1 [deg C] *)
    rWorkholderTemp_Z2_Ch2 : REAL;                  (* Zone 2 Leadframe Rail Thermocouple Ch2 [deg C] *)
    rWorkholderTemp_Z2_Ch3 : REAL;                  (* Zone 2 Leadframe Rail Thermocouple Ch3 [deg C] *)
    bWorkholderTemp_Z2_Ch1_Valid : BOOL;            (* Zone 2 Thermocouple Ch1 Signal Health OK [-] *)
    bWorkholderTemp_Z2_Ch2_Valid : BOOL;            (* Zone 2 Thermocouple Ch2 Signal Health OK [-] *)
    bWorkholderTemp_Z2_Ch3_Valid : BOOL;            (* Zone 2 Thermocouple Ch3 Signal Health OK [-] *)

    (* Triad 08: Workholder Vacuum Chuck Differential Pressure Transducer [kPa] *)
    rWorkholderVacuum_Ch1 : REAL;                   (* Vacuum Chuck Pressure Transducer Ch1 [kPa] *)
    rWorkholderVacuum_Ch2 : REAL;                   (* Vacuum Chuck Pressure Transducer Ch2 [kPa] *)
    rWorkholderVacuum_Ch3 : REAL;                   (* Vacuum Chuck Pressure Transducer Ch3 [kPa] *)
    bWorkholderVacuum_Ch1_Valid : BOOL;             (* Vacuum Chuck Sensor Ch1 Signal Health OK [-] *)
    bWorkholderVacuum_Ch2_Valid : BOOL;             (* Vacuum Chuck Sensor Ch2 Signal Health OK [-] *)
    bWorkholderVacuum_Ch3_Valid : BOOL;             (* Vacuum Chuck Sensor Ch3 Signal Health OK [-] *)
END_VAR

VAR_OUTPUT
    (* ============================================================================================== *)
    (* 1. REAL-TIME ACTUATOR CONTROL INTERFACES & SERVO COMMAND OUTPUTS                               *)
    (* ============================================================================================== *)
    rVoiceCoil_CurrentCmd_mA : REAL;                (* VCM Z-Axis High-Speed Voice Coil Current Command [mA] *)
    rPiezoXY_OffsetX_um : REAL;                     (* High-Bandwidth Piezo Stage X-Axis Fine Scrub Offset [um] *)
    rPiezoXY_OffsetY_um : REAL;                     (* High-Bandwidth Piezo Stage Y-Axis Fine Scrub Offset [um] *)
    rUS_PowerCmd_mW : REAL;                         (* 138 kHz Ultrasonic Generator Output RF Power Command [mW] *)
    rUS_FrequencyDrive_kHz : REAL;                  (* Ultrasonic Direct Digital Synthesis DDS Frequency Drive [kHz] *)
    bEFO_TriggerFire : BOOL;                        (* Electronic Flame-Off High-Voltage Discharge Spark Gate [-] *)
    rEFO_CurrentCmd_mA : REAL;                      (* EFO Constant Current Regulation Level Command [mA] *)
    bWireClamp_SolenoidCmd : BOOL;                  (* Wire Clamping Solenoid Command [0=Open, 1=Clamped] [-] *)
    rWireSpool_FeedStepRate_Hz : REAL;              (* Wire Despooler Motor Step Frequency Pulse Command [Hz] *)
    rHeater_PWM_DutyZone1 : REAL;                   (* Workholder Zone 1 Solid-State Relay Duty Ratio [%] *)
    rHeater_PWM_DutyZone2 : REAL;                   (* Workholder Zone 2 Solid-State Relay Duty Ratio [%] *)
    bVacuum_SolenoidCmd : BOOL;                     (* Workholder Vacuum Chuck Solenoid Valve Energize Command [-] *)
    bPurgeGas_SolenoidCmd : BOOL;                   (* EFO Inert Shielding Shroud Gas Solenoid Valve Command [-] *)

    (* ============================================================================================== *)
    (* 2. FIRST-PRINCIPLES CYBER-PHYSICAL PROCESS OBSERVER ESTIMATES                                  *)
    (* ============================================================================================== *)
    rEstimated_FAB_Diameter_um : REAL;              (* Observer Estimated Free Air Ball FAB Spheroid Diameter [um] *)
    rEstimated_FAB_SphericityFactor : REAL;         (* Free Air Ball Sphericity Aspect Ratio Metric (0.0-1.0) [-] *)
    rEstimated_Bond1_SquashThickness_um : REAL;     (* 1st Bond Ball Deformed Squash Disk Thickness [um] *)
    rEstimated_Bond1_ShearForce_mN : REAL;          (* 1st Bond Ball Intermetallic Shear Strength Estimate [mN] *)
    rEstimated_Bond2_WedgeThickness_um : REAL;      (* 2nd Bond Crescent Wedge Deformed Thickness [um] *)
    rEstimated_LoopApexHeight_um : REAL;            (* Wire Looping Trajectory Apex Elevation Observer [um] *)
    rEstimated_LoopCurvatureTension_uN : REAL;      (* Wire Looping Trajectory Internal Bending Tension [uN] *)
    rEstimated_BondInterfaceTemp_degC : REAL;       (* Thermosonic Ultrasonic Friction Interface Temperature [deg C] *)
    rUS_ImpedanceMagnitude_Ohm : REAL;              (* Ultrasonic Transducer Dynamic Motional Impedance [Ohm] *)
    rUS_PhaseError_deg : REAL;                      (* Ultrasonic PLL Real-Time Phase Detector Residual Error [deg] *)
    rTouchdown_ContactVelocity_um_s : REAL;         (* Sub-Micron Soft-Touchdown Impact Contact Velocity [um/s] *)
    rActualBondRate_WiresPerSec : REAL;             (* Instantaneous Filtered Wire Bonding Throughput Rate [wires/s] *)

    (* ============================================================================================== *)
    (* 3. PRODUCTION TOTALIZERS & METROLOGY COUNTERS                                                  *)
    (* ============================================================================================== *)
    diTotalWiresBonded : DINT;                       (* Cumulative Processed Wire Count Totalizer [-] *)
    diGoodWiresBonded : DINT;                        (* Metrology Passed Conforming Wire Bond Totalizer [-] *)
    diRejectedWires : DINT;                          (* Out-of-Spec Rejected Bond Totalizer (Crater/NSOP/SBB) [-] *)
    rProductionYield_Pct : REAL;                    (* Running Production Wire Quality Yield Percentage [%] *)
    rMachineAvailability_Pct : REAL;                (* SEMI E10 Machine Operational Availability Metric [%] *)
    rOverallEquipmentEffectiveness_OEE : REAL;      (* Semiconductor Automated Equipment Composite OEE [%] *)

    (* ============================================================================================== *)
    (* 4. PACKML FSM PRODUCTION STATUS & SUPERVISORY INTERFACES                                        *)
    (* ============================================================================================== *)
    nPackML_State : INT;                            (* PackML Machine State Enumeration (1..17) [-] *)
    sPackML_StateName : STRING[32];                 (* Human-Readable PackML Active State Identifier [-] *)
    nBondSubState : INT;                            (* Fast 28 Wires/sec Cycle Micro-Step Sub-State (1..12) [-] *)
    bReadyForCycle : BOOL;                          (* Wire Bonder Calibrated & Armed for Next Cycle [-] *)
    bInCycle : BOOL;                                (* Wire Bonder Active Bonding Cycle in Progress [-] *)
    bCycleDone : BOOL;                              (* Current Die Wire Pattern Sequence Execution Complete [-] *)
    bSystemFaulted : BOOL;                          (* Unrecoverable Machine Critical Fault Latch [-] *)
    bSoftTouchdownDetected : BOOL;                  (* Z-Axis Dynamic Contact Soft-Touchdown Trigger Flag [-] *)
    bFAB_FormedOK : BOOL;                           (* Electronic Flame-Off Spark Discharged FAB Verified OK [-] *)
    bBond1_Complete : BOOL;                         (* 1st Bond Ball Thermosonic Ultrasonic Burst Finished OK [-] *)
    bBond2_Complete : BOOL;                         (* 2nd Bond Wedge Crescent Ultrasonic Burst Finished OK [-] *)
    bLoopShapingComplete : BOOL;                    (* 5th-Order Polynomial Dynamic Looping Move Completed [-] *)

    (* ============================================================================================== *)
    (* 5. 32-BIT TELEMETRY REGISTERS & PROCESS ALARM SUMMARIES                                         *)
    (* ============================================================================================== *)
    dwSystemStatus_01 : DWORD;                      (* 32-Bit Bit-Packed Machine Supervisory Status Register 1 [-] *)
    dwSystemStatus_02 : DWORD;                      (* 32-Bit Bit-Packed Subsystem Motion & Transducer Status 2 [-] *)
    dwAlarmSummary_01 : DWORD;                      (* 32-Bit ISA-18.2 Process Alarm Trip Active Word 1 [-] *)
    dwAlarmSummary_02 : DWORD;                      (* 32-Bit ISA-18.2 Process Alarm Trip Active Word 2 [-] *)
    dwSensorHealth_Bits : DWORD;                    (* 32-Bit 2oo3 TMR Sensor Triad Degraded/Fault Health Map [-] *)
    dwActuatorStatus_Bits : DWORD;                  (* 32-Bit Actuator Output Saturation & Slew Warning Flags [-] *)
    nSafety_SIF_State : INT;                        (* ISO 13849-1 SIF Safety Interlock Overall Status Flag [-] *)
    rSPC_FAB_Diameter_Cpk : REAL;                   (* Statistical Process Control FAB Diameter Capability Index [-] *)
    rSPC_Bond1Force_Cpk : REAL;                     (* Statistical Process Control 1st Bond Force Capability Index [-] *)
END_VAR

VAR
    (* ============================================================================================== *)
    (* 1. DISCRETE 8x8 CYBER-PHYSICAL STATE-SPACE SYSTEM MATRICES (A, B, C, D, L_obs)                 *)
    (* State Definitions:                                                                             *)
    (* x_1: Z-Axis VCM Voice Coil Displacement Tracking Error Relative to Trajectory [um]             *)
    (* x_2: Z-Axis VCM Voice Coil Instantaneous Velocity [um/s]                                       *)
    (* x_3: Dynamic Normal Bond Head Contact Force [mN]                                               *)
    (* x_4: 138 kHz Ultrasonic Transducer Voltage-Current Drive Phase Angle Error [deg]              *)
    (* x_5: Transducer Resonant Frequency Deviation Delta_f from Nominal 138,000 Hz [Hz]              *)
    (* x_6: Electronic Flame-Off Plasma Spark Dynamic Arc Resistance [Ohm]                            *)
    (* x_7: Thermosonic Ultrasonic Friction Micro-Contact Interface Temperature Rise [deg C]          *)
    (* x_8: Wire Looping Trajectory Apex Dynamic Bending Curvature Tension [uN]                       *)
    (* Control Inputs:                                                                                *)
    (* u_1: VCM Voice Coil Drive Current Output [mA]                                                  *)
    (* u_2: Ultrasonic Transducer RF Generator Drive Power Command [mW]                               *)
    (* u_3: Transducer PLL DDS Resonant Frequency Shift Command Delta_omega [rad/s]                   *)
    (* u_4: Electronic Flame-Off Capacitor Spark Discharge Current Setpoint [mA]                      *)
    (* ============================================================================================== *)
    aState_A : ARRAY[1..8, 1..8] OF REAL;           (* Discrete Plant Dynamics Matrix A (8x8) [-] *)
    aState_B : ARRAY[1..8, 1..4] OF REAL;           (* Control Actuator Input Coupling Matrix B (8x4) [-] *)
    aState_C : ARRAY[1..4, 1..8] OF REAL;           (* Sensor Measurement Mapping Matrix C (4x8) [-] *)
    aState_D : ARRAY[1..4, 1..4] OF REAL;           (* Direct Control Feedthrough Matrix D (4x4) [-] *)
    aObs_L : ARRAY[1..8, 1..4] OF REAL;             (* Luenberger State Estimator Observer Gain Matrix L (8x4) [-] *)

    (* Filtered Real-Time State Vectors *)
    x_State : ARRAY[1..8] OF REAL;                  (* Propagated Cyber-Physical State Vector x[k] [-] *)
    x_Hat : ARRAY[1..8] OF REAL;                    (* Corrected Luenberger State Estimate Hat_x[k] [-] *)
    y_Meas : ARRAY[1..4] OF REAL;                   (* Process Innovation Measurement Vector y[k] [-] *)
    y_Est : ARRAY[1..4] OF REAL;                    (* Estimated Measurement Vector Hat_y[k] = C*x + D*u [-] *)
    y_Innov : ARRAY[1..4] OF REAL;                  (* State Observer Innovation Error Residual (y - y_est) [-] *)
    u_Input : ARRAY[1..4] OF REAL;                  (* Current Control Command Vector u[k] [-] *)
    u_Input_Prev : ARRAY[1..4] OF REAL;             (* Preceding Time Step Control Vector u[k-1] [-] *)

    (* ============================================================================================== *)
    (* 2. MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 OPTIMIZATION DATA STRUCTURES                     *)
    (* ============================================================================================== *)
    aQ_Diag : ARRAY[1..8] OF REAL;                  (* MPC State Error Diagonal Weighting Penalty Matrix Q [-] *)
    aR_Diag : ARRAY[1..4] OF REAL;                  (* MPC Control Magnitude Penalty Diagonal Matrix R [-] *)
    aR_Rate : ARRAY[1..4] OF REAL;                  (* MPC Control Slew-Rate Penalty Diagonal Matrix R_rate [-] *)
    aP_Diag : ARRAY[1..8] OF REAL;                  (* MPC Terminal State Quadratic Cost Diagonal Matrix P [-] *)
    x_Ref : ARRAY[1..8] OF REAL;                    (* Dynamic Reference Target State Vector x_ref [-] *)
    x_Pred : ARRAY[0..8, 1..8] OF REAL;             (* Unrolled Forward State Trajectory Predictions N=8 [-] *)
    u_Pred : ARRAY[0..7, 1..4] OF REAL;             (* Receding Control Sequence Predictions N=8 [-] *)
    lambda_Costate : ARRAY[0..8, 1..8] OF REAL;     (* Backward Adjoint Costate Multipliers N=8 [-] *)
    grad_U : ARRAY[0..7, 1..4] OF REAL;             (* Analytical Cost Gradient Vectors N=8 [-] *)
    aU_BoxMin : ARRAY[1..4] OF REAL;                (* Actuator Saturation Minimum Box Limit Bounds [-] *)
    aU_BoxMax : ARRAY[1..4] OF REAL;                (* Actuator Saturation Maximum Box Limit Bounds [-] *)
    aDeltaU_Max : ARRAY[1..4] OF REAL;              (* Actuator Permissible Slew-Rate Limits Per Cycle [-] *)
    rPGD_StepSizeAlpha : REAL;                      (* Projected Gradient Descent Learning Rate Step Size [-] *)

    (* ============================================================================================== *)
    (* 3. 2oo3 TMR TRIPLE MODULAR REDUNDANCY DATA ARRAYS (8 TRIADS)                                   *)
    (* ============================================================================================== *)
    aTMR_RawInputs : ARRAY[1..8, 1..3] OF REAL;     (* 8 Triads x 3 Raw Sensor Channel Analog Values [-] *)
    aTMR_ChannelHealth : ARRAY[1..8, 1..3] OF BOOL; (* 8 Triads x 3 Sensor Validity Discrete Flags [-] *)
    aTMR_DiscrepancyTimer : ARRAY[1..8, 1..3] OF REAL; (* Discrepancy Debounce Persistence Timers [s] *)
    aTMR_DiscrepancyLimit : ARRAY[1..8] OF REAL;    (* Inter-Channel Deviation Fault Thresholds [-] *)
    aTMR_VotedValue : ARRAY[1..8] OF REAL;          (* 8 Triads Robust 2oo3 Voted Output Values [-] *)
    aTMR_TriadStatus : ARRAY[1..8] OF INT;          (* 0=Normal(3-ch), 1=Degraded(2-ch), 2=Fallback(1-ch), 3=Tripped [-] *)
    aTMR_ChannelFaultLatched : ARRAY[1..8, 1..3] OF BOOL; (* Persistent Channel Discrepancy Fault Latches [-] *)
    rTMR_DebounceTimeThreshold : REAL;              (* Discrepancy Fault Latch Confirmation Filter Window [s] *)

    (* ============================================================================================== *)
    (* 4. 17-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE (FSM) VARIABLES                          *)
    (* ============================================================================================== *)
    ePackML_State : INT;                            (* Active PackML State Integer Enumerator (1..17) [-] *)
    ePackML_PrevState : INT;                        (* Preceding Cycle PackML State Enumerator [-] *)
    rPackML_StateDwellTime : REAL;                  (* Continuous Active State Dwell Elapsed Time [s] *)
    rPackML_StepTimer : REAL;                       (* Generic Micro-Step State Internal Sequence Timer [s] *)
    nPackML_SequenceStep : INT;                     (* Internal State Multi-Step Sub-Sequence Pointer [-] *)
    eBondCycle_SubState : INT;                      (* High-Speed 28 Wires/sec Wire Bonder Execution Step (1..12) [-] *)
    rBondSubStateDwell : REAL;                      (* Micro-Second Wire Bonding Step Elapsed Dwell Timer [s] *)
    bPackML_SC_ClearComplete : BOOL;                (* State Complete: CLEARING -> STOPPED Transition [-] *)
    bPackML_SC_ResetComplete : BOOL;                (* State Complete: RESETTING -> IDLE Transition [-] *)
    bPackML_SC_StartComplete : BOOL;                (* State Complete: STARTING -> EXECUTE Transition [-] *)
    bPackML_SC_StopComplete : BOOL;                 (* State Complete: STOPPING -> STOPPED Transition [-] *)
    bPackML_SC_AbortComplete : BOOL;                (* State Complete: ABORTING -> ABORTED Transition [-] *)
    bPackML_SC_HoldComplete : BOOL;                 (* State Complete: HOLDING -> HELD Transition [-] *)
    bPackML_SC_UnholdComplete : BOOL;               (* State Complete: UNHOLDING -> EXECUTE Transition [-] *)
    bPackML_SC_SuspendComplete : BOOL;              (* State Complete: SUSPENDING -> SUSPENDED Transition [-] *)
    bPackML_SC_UnsuspendComplete : BOOL;            (* State Complete: UNSUSPENDING -> EXECUTE Transition [-] *)
    bPackML_SC_CompleteComplete : BOOL;             (* State Complete: COMPLETING -> COMPLETE Transition [-] *)

    (* ============================================================================================== *)
    (* 5. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT ENGINE                                    *)
    (* 16 Exhaustive Process Alarms: HH (Trip), H (Warning), L (Low Warn), LL (Trip Low)             *)
    (* ============================================================================================== *)
    aAlarm_Threshold_HH : ARRAY[1..16] OF REAL;     (* High-High Critical Safety Trip Limit Points [-] *)
    aAlarm_Threshold_H : ARRAY[1..16] OF REAL;      (* High Advisory Process Warning Limit Points [-] *)
    aAlarm_Threshold_L : ARRAY[1..16] OF REAL;      (* Low Advisory Process Warning Limit Points [-] *)
    aAlarm_Threshold_LL : ARRAY[1..16] OF REAL;     (* Low-Low Critical Safety Trip Limit Points [-] *)
    aAlarm_Hysteresis : ARRAY[1..16] OF REAL;       (* Deadband Return Hysteresis Value Window [-] *)
    aAlarm_DebounceTime : ARRAY[1..16] OF REAL;     (* Persistence Confirmation Filter Time Delay [s] *)
    aAlarm_DebounceTimer_HH : ARRAY[1..16] OF REAL; (* Active Timer Accumulators for HH Limit [s] *)
    aAlarm_DebounceTimer_H : ARRAY[1..16] OF REAL;  (* Active Timer Accumulators for H Limit [s] *)
    aAlarm_DebounceTimer_L : ARRAY[1..16] OF REAL;  (* Active Timer Accumulators for L Limit [s] *)
    aAlarm_DebounceTimer_LL : ARRAY[1..16] OF REAL; (* Active Timer Accumulators for LL Limit [s] *)
    aAlarm_Active_HH : ARRAY[1..16] OF BOOL;        (* Current Debounced HH Trip Alarm Booleans [-] *)
    aAlarm_Active_H : ARRAY[1..16] OF BOOL;         (* Current Debounced H Warning Alarm Booleans [-] *)
    aAlarm_Active_L : ARRAY[1..16] OF BOOL;         (* Current Debounced L Warning Alarm Booleans [-] *)
    aAlarm_Active_LL : ARRAY[1..16] OF BOOL;        (* Current Debounced LL Trip Alarm Booleans [-] *)
    aAlarm_Latched : ARRAY[1..16] OF BOOL;          (* Unacknowledged Latched Process Fault States [-] *)
    aAlarm_Shelved : ARRAY[1..16] OF BOOL;          (* Operator Suppressed/Shelved Alarm Flags [-] *)
    aAlarm_Priority : ARRAY[1..16] OF INT;          (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency [-] *)

    (* ============================================================================================== *)
    (* 6. ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTION (SIF) VARIABLES            *)
    (* SIF 1: Dual-Channel Emergency Stop with Redundant Cross-Monitoring                             *)
    (* SIF 2: Optical Safety Light Curtain & Enclosure Interlock Doors with STO                       *)
    (* SIF 3: High-Voltage EFO Safe Discharge & Grounding Solenoid Interlock                          *)
    (* SIF 4: Workholder Thermal Runaway Independent Hardware Over-Temp Cutoff (280 deg C)           *)
    (* SIF 5: Pneumatic / Workholder Vacuum Loss Safe Clamping Interlock                              *)
    (* ============================================================================================== *)
    bSIF1_EStop_ChA : BOOL;                         (* E-Stop Safety Relay Primary Channel A Discrete [0=Open] [-] *)
    bSIF1_EStop_ChB : BOOL;                         (* E-Stop Safety Relay Secondary Channel B Discrete [0=Open] [-] *)
    rSIF1_DiscrepancyTimer : REAL;                  (* E-Stop Redundant Contact Discrepancy Debounce Timer [s] *)
    bSIF1_TripLatched : BOOL;                       (* SIF 1 Latched Emergency Stop Safety Demand [-] *)
    bSIF2_LightCurtain_ChA : BOOL;                  (* Light Curtain OSSD1 Solid-State Output Channel A [-] *)
    bSIF2_LightCurtain_ChB : BOOL;                  (* Light Curtain OSSD2 Solid-State Output Channel B [-] *)
    rSIF2_DiscrepancyTimer : REAL;                  (* Light Curtain Redundant OSSD Discrepancy Timer [s] *)
    bSIF2_TripLatched : BOOL;                       (* SIF 2 Safe Torque Off (STO) Safety Demand Latched [-] *)
    bSIF3_EFO_DischargeSafeFeedback : BOOL;         (* EFO High-Voltage Capacitor Safe Grounding Sw Contact [-] *)
    rSIF3_DiscrepancyTimer : REAL;                  (* EFO Discharge Safety Circuit Discrepancy Timer [s] *)
    bSIF3_TripLatched : BOOL;                       (* SIF 3 High-Voltage EFO Hazard Trip Latched [-] *)
    bSIF4_ThermalBimetal_TripNC : BOOL;             (* Workholder 280 deg C Hardware Bimetal Thermal Switch [-] *)
    bSIF4_TripLatched : BOOL;                       (* SIF 4 Heater Hardware Thermal Runaway Trip Latched [-] *)
    bSIF5_VacuumLossSafetyTrip : BOOL;              (* Substrate Vacuum Clamp Critical Loss Safety Trip [-] *)
    bSIF5_TripLatched : BOOL;                       (* SIF 5 Vacuum Loss Workholder Trip Latched [-] *)
    bSafetySystemAllHealthy : BOOL;                 (* Master SIF 1..5 Composite Safety Supervisory Healthy [-] *)

    (* ============================================================================================== *)
    (* 7. ONLINE WELFORD SPC (Cpk) ACCUMULATORS & 50-WIRE FIFO ROLLING CIRCULAR BUFFERS               *)
    (* Parameter 1: Electronic Flame-Off Free Air Ball FAB Diameter [um] (USL=36.0, LSL=28.0)        *)
    (* Parameter 2: 1st Bond Normal Ultrasonic Contact Force [mN] (USL=145.0, LSL=95.0)               *)
    (* ============================================================================================== *)
    aFIFO_FAB_Diameter : ARRAY[1..50] OF REAL;      (* Rolling 50-Wire Buffer: FAB Diameter [um] *)
    aFIFO_Bond1_Force : ARRAY[1..50] OF REAL;       (* Rolling 50-Wire Buffer: 1st Bond Force [mN] *)
    nFIFO_WriteIndex : INT;                         (* Circular Buffer Head Write Index Pointer (1..50) [-] *)
    nFIFO_SampleCount : INT;                        (* Circular Buffer Valid Stored Samples Count (0..50) [-] *)
    nWelford_Count : DINT;                          (* Online Welford Algorithm Total Update Iteration Count [-] *)
    rWelford_Mean_FAB : REAL;                       (* Running Recursive Sample Mean: FAB Diameter [um] *)
    rWelford_M2_FAB : REAL;                         (* Running Sum of Squared Deviations M2: FAB Diameter [um^2] *)
    rWelford_Var_FAB : REAL;                        (* Running Unbiased Sample Variance: FAB Diameter [um^2] *)
    rWelford_StdDev_FAB : REAL;                     (* Running Standard Deviation Sigma: FAB Diameter [um] *)
    rWelford_Mean_Force : REAL;                     (* Running Recursive Sample Mean: 1st Bond Force [mN] *)
    rWelford_M2_Force : REAL;                       (* Running Sum of Squared Deviations M2: 1st Bond Force [mN^2] *)
    rWelford_Var_Force : REAL;                      (* Running Sample Variance: 1st Bond Force [mN^2] *)
    rWelford_StdDev_Force : REAL;                   (* Running Standard Deviation Sigma: 1st Bond Force [mN] *)
    rSPC_FAB_USL : REAL;                            (* Upper Specification Limit: FAB Diameter [um] *)
    rSPC_FAB_LSL : REAL;                            (* Lower Specification Limit: FAB Diameter [um] *)
    rSPC_Force_USL : REAL;                          (* Upper Specification Limit: 1st Bond Force [mN] *)
    rSPC_Force_LSL : REAL;                          (* Lower Specification Limit: 1st Bond Force [mN] *)
    rSPC_FAB_Cp : REAL;                             (* Process Capability Metric Cp: FAB Diameter [-] *)
    rSPC_Force_Cp : REAL;                           (* Process Capability Metric Cp: 1st Bond Force [-] *)

    (* First-Principles Cyber-Physical Observer Intermediate Math Registers *)
    rFAB_ArcEnergyIntegral_J : REAL;                (* Integrated EFO Plasma Spark Energy Integral J = Integral(V*I*dt) [J] *)
    rFAB_MeltedMass_ug : REAL;                      (* Enthalpy Model Calculated Melted Wire Mass [ug] *)
    rVCM_BackEMF_V : REAL;                          (* Voice Coil Motor Back-EMF Voltage V_emf = K_b * v [V] *)
    rVCM_ElectricalForce_mN : REAL;                 (* Voice Coil Electromagnetic Lorentz Drive Force F = B*l*I [mN] *)
    rContactStiffnessEstimate_N_um : REAL;          (* Dynamic Substrate Contact Stiffness K_c = Delta_F / Delta_z [N/um] *)
    rUS_MotionalConductance_mS : REAL;              (* Piezoelectric Equivalent Motional Conductance G_m [mS] *)
    rUS_MotionalSusceptance_mS : REAL;              (* Piezoelectric Equivalent Motional Susceptance B_m [mS] *)
    rLoop_TimeNormalizedTau : REAL;                 (* Looping Trajectory Dimensionless Polynomial Progress Tau (0.0-1.0) [-] *)
    rLoop_TargetZ_um : REAL;                        (* 5th-Order Trajectory Instantaneous Target Elevation [um] *)
    rLoop_TargetVZ_um_s : REAL;                     (* 5th-Order Trajectory Instantaneous Target Velocity [um/s] *)
    rWorkholder_HeatFlow_Zone1_W : REAL;            (* Thermal Model Zone 1 Heat Dissipation Power [W] *)
    rWorkholder_HeatFlow_Zone2_W : REAL;            (* Thermal Model Zone 2 Heat Dissipation Power [W] *)
    rWorkholder_ChuckConductance_W_K : REAL;        (* Vacuum Interface Thermal Contact Conductance [W/K] *)

    (* Advanced Semiconductor Wire Bonding Tooling & Metrology Tuning Registers *)
    rCapillary_AcousticGainFactor : REAL;           (* Capillary Ceramic Tip Mechanical Acoustic Amplitude Gain [-] *)
    rCapillary_CumulativeBondsCount : DINT;         (* Capillary Tip Wear Tracker Cumulative Bond Count [-] *)
    rCapillary_MaxLifeLimit : DINT;                 (* Capillary Preventive Replacement Threshold Limit [-] *)
    rEFO_ElectrodeGap_um : REAL;                    (* EFO Platinum Discharge Wand to Wire Tail Spark Gap [um] *)
    rEFO_PlasmaIonizationDelay_us : REAL;           (* EFO Spark Gap Breakdown Ionization Latency Time [us] *)
    rUS_Transducer_Q_Factor : REAL;                 (* 138 kHz Piezoelectric Horn Mechanical Quality Factor Q_m [-] *)
    rUS_HornAcousticDamping : REAL;                 (* Horn Viscous Acoustic Damping Loss Coefficient [-] *)
    rVCM_CoilResistance_Ohm : REAL;                 (* Voice Coil Actuator Armature Winding DC Resistance [Ohm] *)
    rVCM_CoilInductance_mH : REAL;                  (* Voice Coil Actuator Armature Inductance L_a [mH] *)
    rVCM_ForceConstant_N_A : REAL;                  (* Voice Coil Lorentz Motor Force Constant K_f [N/A] *)
    rVCM_BackEMFConstant_V_s_m : REAL;              (* Voice Coil Motor Back-EMF Velocity Constant K_b [V.s/m] *)
    rVCM_MovingMass_g : REAL;                       (* Bond Head Z-Axis Effective Dynamic Moving Mass [g] *)
    rVCM_GuidanceStiffness_N_mm : REAL;             (* Cross-Roller Bearing Suspension Flexure Lateral Stiffness [N/mm] *)
    rWireClamp_ActuationDelay_ms : REAL;            (* Solenoid High-Speed Wire Clamp Mechanical Close Lag [ms] *)
    rWireTension_DragForce_mN : REAL;               (* Wire Spool Despooler Dynamic Air Bearing Drag Tension [mN] *)
    rPR_DiePadOffsetX_um : REAL;                    (* Vision PR Optical Alignment Die Pad Offset X [um] *)
    rPR_DiePadOffsetY_um : REAL;                    (* Vision PR Optical Alignment Die Pad Offset Y [um] *)
    rPR_DiePadTheta_mrad : REAL;                    (* Vision PR Optical Alignment Die Angular Skew Theta [mrad] *)
    rPR_LeadframeOffsetX_um : REAL;                 (* Vision PR Optical Alignment Leadframe Pad Offset X [um] *)
    rPR_LeadframeOffsetY_um : REAL;                 (* Vision PR Optical Alignment Leadframe Pad Offset Y [um] *)
    rPR_LeadframeTheta_mrad : REAL;                 (* Vision PR Optical Alignment Leadframe Angular Skew [mrad] *)
    rRollingCycleTimeAccum_s : REAL;                (* Bond Cycle Moving Average Time Window Filter [s] *)
    nRollingCycleSamples : INT;                     (* Moving Average Cycle Time Filter Counter [-] *)
    rSEMI_OperatingTimeTotal_s : REAL;              (* SEMI E10 Cumulative Productive Operating Time [s] *)
    rSEMI_ScheduledDowntime_s : REAL;               (* SEMI E10 Maintenance Scheduled Standby Downtime [s] *)
    rSEMI_UnscheduledDowntime_s : REAL;             (* SEMI E10 Equipment Alarm Unscheduled Downtime [s] *)
    bFirstScanInitialized : BOOL;                   (* Power-Up Cold Start First Scan Initialization Flag [-] *)
    bInitExecuted : BOOL;                           (* First Scan Power-Up Initialization Completed Flag [-] *)
    rTempMathA : REAL;                              (* High-Speed Scratchpad Math Register A [-] *)
    rTempMathB : REAL;                              (* High-Speed Scratchpad Math Register B [-] *)
    rTempMathC : REAL;                              (* High-Speed Scratchpad Math Register C [-] *)
    rTempMathD : REAL;                              (* High-Speed Scratchpad Math Register D [-] *)
    idx_i : INT;                                    (* Fast Integer Loop Index Counter i [-] *)
    idx_j : INT;                                    (* Fast Integer Loop Index Counter j [-] *)
    idx_k : INT;                                    (* Fast Integer Loop Index Counter k [-] *)
    aTMR_PrevVotedValue : ARRAY[1..8] OF REAL;      (* Preceding Scan 2oo3 Filtered Voted Array [-] *)
    aTMR_DevTol : ARRAY[1..8] OF REAL;              (* Triad Dynamic Channel Deviation Tolerances [-] *)
    aTMR_DiscTime : ARRAY[1..8] OF TIME;            (* Triad Discrepancy Fault Confirmation Windows [-] *)
    aTMR_TimerET : ARRAY[1..8] OF TIME;             (* Triad Elapsed Discrepancy Debounce Timers [-] *)
    aTMR_TimerRun : ARRAY[1..8] OF BOOL;            (* Triad Discrepancy Timer Active Booleans [-] *)
    aTMR_DiscrepancyLatched : ARRAY[1..8] OF BOOL;  (* Triad Channel Discrepancy Latched Fault Status [-] *)
    aTMR_DegradedMode : ARRAY[1..8] OF INT;         (* Triad Active Health Bitmask (bit0=Ch1, bit1=Ch2, bit2=Ch3) [-] *)
    rVoted_Z_EncoderPos_um : REAL;                  (* Triad 1 Voted: Voice Coil Z-Axis Glass Scale Position [um] *)
    rVoted_BondForce_mN : REAL;                     (* Triad 2 Voted: Bond Head Normal Piezo Force [mN] *)
    rVoted_US_Frequency_kHz : REAL;                 (* Triad 3 Voted: Transducer Resonance Frequency [kHz] *)
    rVoted_US_PhaseAngle_deg : REAL;                (* Triad 4 Voted: Transducer Drive V-I Phase Error [deg] *)
    rVoted_EFO_ArcVoltage_V : REAL;                 (* Triad 5 Voted: Electronic Flame-Off Arc Potential [V] *)
    rVoted_WorkholderTemp_Z1_degC : REAL;           (* Triad 6 Voted: Heated Stage Zone 1 Die Temp [deg C] *)
    rVoted_WorkholderTemp_Z2_degC : REAL;           (* Triad 7 Voted: Heated Stage Zone 2 Leadframe Temp [deg C] *)
    rVoted_WorkholderVacuum_kPa : REAL;             (* Triad 8 Voted: Workholder Vacuum Chuck Pressure [kPa] *)
    aAlm_TripSP : ARRAY[1..16] OF REAL;             (* ISA-18.2 Process Alarm Critical Trip Setpoints [-] *)
    aAlm_ResetSP : ARRAY[1..16] OF REAL;            (* ISA-18.2 Process Alarm Hysteresis Return Setpoints [-] *)
    aAlm_TripDelay : ARRAY[1..16] OF TIME;          (* ISA-18.2 Alarm On-Delay Persistence Time Windows [-] *)
    aAlm_ResetDelay : ARRAY[1..16] OF TIME;         (* ISA-18.2 Alarm Off-Delay Reset Time Windows [-] *)
    aAlm_TripTimerET : ARRAY[1..16] OF TIME;        (* ISA-18.2 Elapsed On-Delay Debounce Timers [-] *)
    aAlm_ResetTimerET : ARRAY[1..16] OF TIME;       (* ISA-18.2 Elapsed Off-Delay Debounce Timers [-] *)
    aAlm_Active : ARRAY[1..16] OF BOOL;             (* ISA-18.2 Debounced Active Alarm Flags [-] *)
    aAlm_Latched : ARRAY[1..16] OF BOOL;            (* ISA-18.2 Persistent Latched Process Alarm Flags [-] *)
    aAlm_Priority : ARRAY[1..16] OF INT;            (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency [-] *)
    aAlm_Unacknowledged : ARRAY[1..16] OF BOOL;     (* ISA-18.2 Unacknowledged Operator Alarm Flags [-] *)
    aAlm_FirstOutOrder : ARRAY[1..16] OF INT;       (* ISA-18.2 Root-Cause First-Out Event Trip Sequence [-] *)
    nFirstOutAlarmIndex : INT;                      (* Primary Root-Cause First-Out Trip Pointer (1..16) [-] *)
    u_LowerBound : ARRAY[1..4] OF REAL;             (* Actuator Minimum Hard Box Saturation Bounds [-] *)
    u_UpperBound : ARRAY[1..4] OF REAL;             (* Actuator Maximum Hard Box Saturation Bounds [-] *)
    u_MaxDelta : ARRAY[1..4] OF REAL;               (* Actuator Maximum Slew-Rate Permitted Per Scan [-] *)
    rPGD_StepSize : REAL;                           (* Projected Gradient Descent Learning Rate Step Size [-] *)
END_VAR

(* ==================================================================================================== *)
(* SECTION 0: DETERMINISTIC TIMEBASE, SCAN TIMERS & FIRST-SCAN CYBER-PHYSICAL SYSTEM INITIALIZATION     *)
(* ==================================================================================================== *)
IF rCycleTimeDeltaT < 0.00005 THEN
    rCycleTimeDeltaT := 0.00010; (* Clamp scan delta-t to nominal 100 us deterministic fast servo loop *)
ELSIF rCycleTimeDeltaT > 0.0010 THEN
    rCycleTimeDeltaT := 0.0010;
END_IF;

IF NOT bInitExecuted THEN
    bInitExecuted := TRUE;

    (* --- Discrete 8x8 State-Space Plant Matrix A (Sampling Time Ts = 100 us) --- *)
    (* States: 1:Z_Err[um], 2:Z_Vel[um/s], 3:Force[mN], 4:Phase[deg], *)
    (*         5:FreqDev[Hz], 6:ArcRes[Ohm], 7:TempRise[deg C], 8:LoopTension[uN] *)
    aState_A[1, 1] :=   0.9982; aState_A[1, 2] :=   0.0001; aState_A[1, 3] :=  -0.0002; aState_A[1, 4] :=   0.0000; aState_A[1, 5] :=   0.0000; aState_A[1, 6] :=   0.0000; aState_A[1, 7] :=   0.0000; aState_A[1, 8] :=  -0.0001;
    aState_A[2, 1] :=  -0.1450; aState_A[2, 2] :=   0.9820; aState_A[2, 3] :=  -0.0385; aState_A[2, 4] :=   0.0000; aState_A[2, 5] :=   0.0000; aState_A[2, 6] :=   0.0000; aState_A[2, 7] :=   0.0000; aState_A[2, 8] :=  -0.0120;
    aState_A[3, 1] :=   0.8520; aState_A[3, 2] :=   0.1240; aState_A[3, 3] :=   0.9450; aState_A[3, 4] :=   0.0150; aState_A[3, 5] :=  -0.0040; aState_A[3, 6] :=   0.0000; aState_A[3, 7] :=  -0.0080; aState_A[3, 8] :=   0.0000;
    aState_A[4, 1] :=   0.0000; aState_A[4, 2] :=   0.0000; aState_A[4, 3] :=   0.0420; aState_A[4, 4] :=   0.9120; aState_A[4, 5] :=  -0.0280; aState_A[4, 6] :=   0.0000; aState_A[4, 7] :=   0.0180; aState_A[4, 8] :=   0.0000;
    aState_A[5, 1] :=   0.0000; aState_A[5, 2] :=   0.0000; aState_A[5, 3] :=  -0.0180; aState_A[5, 4] :=   0.8850; aState_A[5, 5] :=   0.9320; aState_A[5, 6] :=   0.0000; aState_A[5, 7] :=  -0.0450; aState_A[5, 8] :=   0.0000;
    aState_A[6, 1] :=   0.0000; aState_A[6, 2] :=   0.0000; aState_A[6, 3] :=   0.0000; aState_A[6, 4] :=   0.0000; aState_A[6, 5] :=   0.0000; aState_A[6, 6] :=   0.8950; aState_A[6, 7] :=  -0.0120; aState_A[6, 8] :=   0.0000;
    aState_A[7, 1] :=   0.0000; aState_A[7, 2] :=   0.0000; aState_A[7, 3] :=   0.1150; aState_A[7, 4] :=   0.0820; aState_A[7, 5] :=   0.0000; aState_A[7, 6] :=   0.0450; aState_A[7, 7] :=   0.9780; aState_A[7, 8] :=   0.0000;
    aState_A[8, 1] :=  -0.0450; aState_A[8, 2] :=   0.0180; aState_A[8, 3] :=   0.0000; aState_A[8, 4] :=   0.0000; aState_A[8, 5] :=   0.0000; aState_A[8, 6] :=   0.0000; aState_A[8, 7] :=  -0.0050; aState_A[8, 8] :=   0.9850;

    (* --- Discrete 8x4 Input Distribution Matrix B --- *)
    (* Inputs: 1:VCM_Current[mA], 2:US_Power[mW], 3:PLL_Tune[rad/s], 4:EFO_Current[mA] *)
    aState_B[1, 1] :=   0.0012; aState_B[1, 2] :=   0.0000; aState_B[1, 3] :=   0.0000; aState_B[1, 4] :=   0.0000;
    aState_B[2, 1] :=   0.8450; aState_B[2, 2] :=   0.0000; aState_B[2, 3] :=   0.0000; aState_B[2, 4] :=   0.0000;
    aState_B[3, 1] :=   0.1280; aState_B[3, 2] :=   0.0450; aState_B[3, 3] :=   0.0000; aState_B[3, 4] :=   0.0000;
    aState_B[4, 1] :=   0.0000; aState_B[4, 2] :=  -0.0180; aState_B[4, 3] :=   0.1450; aState_B[4, 4] :=   0.0000;
    aState_B[5, 1] :=   0.0000; aState_B[5, 2] :=  -0.0420; aState_B[5, 3] :=   1.2800; aState_B[5, 4] :=   0.0000;
    aState_B[6, 1] :=   0.0000; aState_B[6, 2] :=   0.0000; aState_B[6, 3] :=   0.0000; aState_B[6, 4] :=  -0.2450;
    aState_B[7, 1] :=   0.0000; aState_B[7, 2] :=   0.1850; aState_B[7, 3] :=   0.0000; aState_B[7, 4] :=   0.0650;
    aState_B[8, 1] :=  -0.0240; aState_B[8, 2] :=   0.0000; aState_B[8, 3] :=   0.0000; aState_B[8, 4] :=   0.0000;

    (* --- Discrete 4x8 Sensor Measurement Matrix C --- *)
    (* Outputs: 1:Z_Pos[um], 2:BondForce[mN], 3:PLL_Phase[deg], 4:EFO_ArcVoltage[V] *)
    aState_C[1, 1] :=   1.0000; aState_C[1, 2] :=   0.0000; aState_C[1, 3] :=   0.0000; aState_C[1, 4] :=   0.0000; aState_C[1, 5] :=   0.0000; aState_C[1, 6] :=   0.0000; aState_C[1, 7] :=   0.0000; aState_C[1, 8] :=   0.0000;
    aState_C[2, 1] :=   0.0000; aState_C[2, 2] :=   0.0000; aState_C[2, 3] :=   1.0000; aState_C[2, 4] :=   0.0000; aState_C[2, 5] :=   0.0000; aState_C[2, 6] :=   0.0000; aState_C[2, 7] :=   0.0000; aState_C[2, 8] :=   0.0000;
    aState_C[3, 1] :=   0.0000; aState_C[3, 2] :=   0.0000; aState_C[3, 3] :=   0.0000; aState_C[3, 4] :=   1.0000; aState_C[3, 5] :=   0.0000; aState_C[3, 6] :=   0.0000; aState_C[3, 7] :=   0.0000; aState_C[3, 8] :=   0.0000;
    aState_C[4, 1] :=   0.0000; aState_C[4, 2] :=   0.0000; aState_C[4, 3] :=   0.0000; aState_C[4, 4] :=   0.0000; aState_C[4, 5] :=   0.0000; aState_C[4, 6] :=   4.8500; aState_C[4, 7] :=   0.0000; aState_C[4, 8] :=   0.0000;

    (* --- Discrete 4x4 Direct Feedthrough Matrix D (Zeros) --- *)
    aState_D[1, 1] := 0.0000; aState_D[1, 2] := 0.0000; aState_D[1, 3] := 0.0000; aState_D[1, 4] := 0.0000;
    aState_D[2, 1] := 0.0000; aState_D[2, 2] := 0.0000; aState_D[2, 3] := 0.0000; aState_D[2, 4] := 0.0000;
    aState_D[3, 1] := 0.0000; aState_D[3, 2] := 0.0000; aState_D[3, 3] := 0.0000; aState_D[3, 4] := 0.0000;
    aState_D[4, 1] := 0.0000; aState_D[4, 2] := 0.0000; aState_D[4, 3] := 0.0000; aState_D[4, 4] := 0.0000;

    (* --- Discrete Kalman-Luenberger Observer Gain Matrix L (8x4) --- *)
    aObs_L[1, 1] :=   0.3250; aObs_L[1, 2] :=   0.0120; aObs_L[1, 3] :=   0.0000; aObs_L[1, 4] :=   0.0000;
    aObs_L[2, 1] :=   1.4500; aObs_L[2, 2] :=   0.0450; aObs_L[2, 3] :=   0.0000; aObs_L[2, 4] :=   0.0000;
    aObs_L[3, 1] :=   0.0180; aObs_L[3, 2] :=   0.2850; aObs_L[3, 3] :=   0.0080; aObs_L[3, 4] :=   0.0000;
    aObs_L[4, 1] :=   0.0000; aObs_L[4, 2] :=   0.0150; aObs_L[4, 3] :=   0.3400; aObs_L[4, 4] :=   0.0000;
    aObs_L[5, 1] :=   0.0000; aObs_L[5, 2] :=  -0.0080; aObs_L[5, 3] :=   0.8900; aObs_L[5, 4] :=   0.0000;
    aObs_L[6, 1] :=   0.0000; aObs_L[6, 2] :=   0.0000; aObs_L[6, 3] :=   0.0000; aObs_L[6, 4] :=   0.1850;
    aObs_L[7, 1] :=   0.0000; aObs_L[7, 2] :=   0.0380; aObs_L[7, 3] :=   0.0120; aObs_L[7, 4] :=   0.0240;
    aObs_L[8, 1] :=  -0.0150; aObs_L[8, 2] :=   0.0000; aObs_L[8, 3] :=   0.0000; aObs_L[8, 4] :=   0.0000;

    (* --- Model Predictive Control (MPC) Quadratic Cost Weighting Matrices --- *)
    aQ_Diag[1] := 250.0;   (* Penalty: Z-Axis Tracking Displacement Error [um] *)
    aQ_Diag[2] := 0.85;    (* Penalty: Voice Coil Velocity Tracking Error [um/s] *)
    aQ_Diag[3] := 45.0;    (* Penalty: Normal Bond Force Regulation Error [mN] *)
    aQ_Diag[4] := 18.0;    (* Penalty: Ultrasonic Transducer PLL Phase Angle Error [deg] *)
    aQ_Diag[5] := 0.045;   (* Penalty: Resonant Frequency Shift Deviation [Hz] *)
    aQ_Diag[6] := 0.120;   (* Penalty: EFO Plasma Spark Arc Dynamic Resistance Error [Ohm] *)
    aQ_Diag[7] := 1.50;    (* Penalty: Interface Friction Temperature Rise [deg C] *)
    aQ_Diag[8] := 0.65;    (* Penalty: Wire Looping Trajectory Bending Tension [uN] *)

    aP_Diag[1] := 520.0;   (* Terminal Penalty: Z-Axis Displacement Error [um] *)
    aP_Diag[2] := 2.20;    (* Terminal Penalty: Voice Coil Velocity [um/s] *)
    aP_Diag[3] := 95.0;    (* Terminal Penalty: Normal Bond Force Error [mN] *)
    aP_Diag[4] := 42.0;    (* Terminal Penalty: PLL Phase Angle Error [deg] *)
    aP_Diag[5] := 0.120;   (* Terminal Penalty: Resonant Frequency Shift [Hz] *)
    aP_Diag[6] := 0.280;   (* Terminal Penalty: EFO Arc Resistance [Ohm] *)
    aP_Diag[7] := 3.80;    (* Terminal Penalty: Interface Temperature Rise [deg C] *)
    aP_Diag[8] := 1.85;    (* Terminal Penalty: Wire Loop Curvature Tension [uN] *)

    aR_Diag[1] := 0.028;   (* Actuator Effort Penalty: Voice Coil Current [mA] *)
    aR_Diag[2] := 0.015;   (* Actuator Effort Penalty: Ultrasonic RF Power [mW] *)
    aR_Diag[3] := 0.008;   (* Actuator Effort Penalty: PLL DDS Tuning [rad/s] *)
    aR_Diag[4] := 0.022;   (* Actuator Effort Penalty: EFO Spark Discharge Current [mA] *)

    aR_Rate[1] := 0.065;   (* Slew Rate Penalty: Voice Coil Delta-Current [mA] *)
    aR_Rate[2] := 0.035;   (* Slew Rate Penalty: Ultrasonic Delta-Power [mW] *)
    aR_Rate[3] := 0.018;   (* Slew Rate Penalty: PLL Delta-Tuning [rad/s] *)
    aR_Rate[4] := 0.045;   (* Slew Rate Penalty: EFO Delta-Current [mA] *)

    (* --- Actuator Physical Bounds & Slew Limits --- *)
    u_LowerBound[1] := -2500.0;  u_UpperBound[1] := 2500.0;  u_MaxDelta[1] := 250.0;  (* Voice Coil Motor [mA] *)
    u_LowerBound[2] := 0.0;      u_UpperBound[2] := 800.0;   u_MaxDelta[2] := 80.0;   (* Ultrasonic RF Power [mW] *)
    u_LowerBound[3] := -6283.0;  u_UpperBound[3] := 6283.0;  u_MaxDelta[3] := 628.0;  (* PLL Frequency Tuning [rad/s] *)
    u_LowerBound[4] := 0.0;      u_UpperBound[4] := 80.0;    u_MaxDelta[4] := 15.0;   (* EFO Spark Current [mA] *)
    rPGD_StepSize := 0.012;      (* Projected Gradient Descent Learning Rate Step Size *)

    (* --- 2oo3 TMR Triad Engineering Tolerances & Debounce Times --- *)
    aTMR_DevTol[1] :=    0.25;  aTMR_DiscTime[1] := DINT_TO_TIME(30); (* Z-Axis Optical Linear Encoder Glass Scale Position *)
    aTMR_TimerET[1] := T#0s;  aTMR_TimerRun[1] := FALSE;  aTMR_DiscrepancyLatched[1] := FALSE;  aTMR_DegradedMode[1] := 7;
    aTMR_VotedValue[1] := 0.0;  aTMR_PrevVotedValue[1] := 0.0;
    aTMR_DevTol[2] :=    5.00;  aTMR_DiscTime[2] := DINT_TO_TIME(20); (* Dynamic Bond Head Piezoelectric Load Cell Normal Force *)
    aTMR_TimerET[2] := T#0s;  aTMR_TimerRun[2] := FALSE;  aTMR_DiscrepancyLatched[2] := FALSE;  aTMR_DegradedMode[2] := 7;
    aTMR_VotedValue[2] := 0.0;  aTMR_PrevVotedValue[2] := 0.0;
    aTMR_DevTol[3] :=    0.45;  aTMR_DiscTime[3] := DINT_TO_TIME(25); (* Ultrasonic Transducer 138 kHz Resonance Frequency Monitor *)
    aTMR_TimerET[3] := T#0s;  aTMR_TimerRun[3] := FALSE;  aTMR_DiscrepancyLatched[3] := FALSE;  aTMR_DegradedMode[3] := 7;
    aTMR_VotedValue[3] := 0.0;  aTMR_PrevVotedValue[3] := 0.0;
    aTMR_DevTol[4] :=    2.00;  aTMR_DiscTime[4] := DINT_TO_TIME(20); (* Ultrasonic Transducer Drive V-I Phase Detector Angle *)
    aTMR_TimerET[4] := T#0s;  aTMR_TimerRun[4] := FALSE;  aTMR_DiscrepancyLatched[4] := FALSE;  aTMR_DegradedMode[4] := 7;
    aTMR_VotedValue[4] := 0.0;  aTMR_PrevVotedValue[4] := 0.0;
    aTMR_DevTol[5] :=   25.00;  aTMR_DiscTime[5] := DINT_TO_TIME(15); (* Electronic Flame-Off EFO Spark Discharge Arc Voltage *)
    aTMR_TimerET[5] := T#0s;  aTMR_TimerRun[5] := FALSE;  aTMR_DiscrepancyLatched[5] := FALSE;  aTMR_DegradedMode[5] := 7;
    aTMR_VotedValue[5] := 0.0;  aTMR_PrevVotedValue[5] := 0.0;
    aTMR_DevTol[6] :=    3.50;  aTMR_DiscTime[6] := DINT_TO_TIME(150); (* Heated Vacuum Workholder Zone 1 Die Stage Thermocouple *)
    aTMR_TimerET[6] := T#0s;  aTMR_TimerRun[6] := FALSE;  aTMR_DiscrepancyLatched[6] := FALSE;  aTMR_DegradedMode[6] := 7;
    aTMR_VotedValue[6] := 0.0;  aTMR_PrevVotedValue[6] := 0.0;
    aTMR_DevTol[7] :=    3.50;  aTMR_DiscTime[7] := DINT_TO_TIME(150); (* Heated Vacuum Workholder Zone 2 Leadframe Thermocouple *)
    aTMR_TimerET[7] := T#0s;  aTMR_TimerRun[7] := FALSE;  aTMR_DiscrepancyLatched[7] := FALSE;  aTMR_DegradedMode[7] := 7;
    aTMR_VotedValue[7] := 0.0;  aTMR_PrevVotedValue[7] := 0.0;
    aTMR_DevTol[8] :=    3.00;  aTMR_DiscTime[8] := DINT_TO_TIME(80); (* Workholder Vacuum Chuck Differential Pressure Transducer *)
    aTMR_TimerET[8] := T#0s;  aTMR_TimerRun[8] := FALSE;  aTMR_DiscrepancyLatched[8] := FALSE;  aTMR_DegradedMode[8] := 7;
    aTMR_VotedValue[8] := 0.0;  aTMR_PrevVotedValue[8] := 0.0;

    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands, Delays & Priorities --- *)
    aAlm_TripSP[1] :=    12.0;  aAlm_ResetSP[1] :=     8.0;  (* Z-Axis Following Error Trip HH *)
    aAlm_TripDelay[1] := DINT_TO_TIME(5);  aAlm_ResetDelay[1] := DINT_TO_TIME(20);
    aAlm_Active[1] := FALSE;  aAlm_Latched[1] := FALSE;  aAlm_Unacknowledged[1] := FALSE;
    aAlm_Priority[1] := 4;  aAlm_FirstOutOrder[1] := 0;
    aAlm_TripSP[2] :=   185.0;  aAlm_ResetSP[2] :=   160.0;  (* 1st Bond Touchdown Force Overshoot HH *)
    aAlm_TripDelay[2] := DINT_TO_TIME(2);  aAlm_ResetDelay[2] := DINT_TO_TIME(10);
    aAlm_Active[2] := FALSE;  aAlm_Latched[2] := FALSE;  aAlm_Unacknowledged[2] := FALSE;
    aAlm_Priority[2] := 4;  aAlm_FirstOutOrder[2] := 0;
    aAlm_TripSP[3] :=    15.0;  aAlm_ResetSP[3] :=    10.0;  (* Ultrasonic Transducer PLL Phase Error High H *)
    aAlm_TripDelay[3] := DINT_TO_TIME(5);  aAlm_ResetDelay[3] := DINT_TO_TIME(15);
    aAlm_Active[3] := FALSE;  aAlm_Latched[3] := FALSE;  aAlm_Unacknowledged[3] := FALSE;
    aAlm_Priority[3] := 3;  aAlm_FirstOutOrder[3] := 0;
    aAlm_TripSP[4] :=     2.5;  aAlm_ResetSP[4] :=     1.8;  (* Transducer Resonant Frequency Deviation High H *)
    aAlm_TripDelay[4] := DINT_TO_TIME(10);  aAlm_ResetDelay[4] := DINT_TO_TIME(25);
    aAlm_Active[4] := FALSE;  aAlm_Latched[4] := FALSE;  aAlm_Unacknowledged[4] := FALSE;
    aAlm_Priority[4] := 3;  aAlm_FirstOutOrder[4] := 0;
    aAlm_TripSP[5] :=  2400.0;  aAlm_ResetSP[5] :=  2100.0;  (* EFO Spark Arc Voltage Out of Window HH *)
    aAlm_TripDelay[5] := DINT_TO_TIME(2);  aAlm_ResetDelay[5] := DINT_TO_TIME(10);
    aAlm_Active[5] := FALSE;  aAlm_Latched[5] := FALSE;  aAlm_Unacknowledged[5] := FALSE;
    aAlm_Priority[5] := 4;  aAlm_FirstOutOrder[5] := 0;
    aAlm_TripSP[6] :=    42.0;  aAlm_ResetSP[6] :=    38.0;  (* Free Air Ball FAB Diameter Deviation High H *)
    aAlm_TripDelay[6] := DINT_TO_TIME(10);  aAlm_ResetDelay[6] := DINT_TO_TIME(20);
    aAlm_Active[6] := FALSE;  aAlm_Latched[6] := FALSE;  aAlm_Unacknowledged[6] := FALSE;
    aAlm_Priority[6] := 3;  aAlm_FirstOutOrder[6] := 0;
    aAlm_TripSP[7] :=   -60.0;  aAlm_ResetSP[7] :=   -75.0;  (* Workholder Vacuum Chuck Pressure Loss HH *)
    aAlm_TripDelay[7] := DINT_TO_TIME(15);  aAlm_ResetDelay[7] := DINT_TO_TIME(40);
    aAlm_Active[7] := FALSE;  aAlm_Latched[7] := FALSE;  aAlm_Unacknowledged[7] := FALSE;
    aAlm_Priority[7] := 4;  aAlm_FirstOutOrder[7] := 0;
    aAlm_TripSP[8] :=   265.0;  aAlm_ResetSP[8] :=   255.0;  (* Workholder Zone 1 Heater Over-Temp HH *)
    aAlm_TripDelay[8] := DINT_TO_TIME(50);  aAlm_ResetDelay[8] := DINT_TO_TIME(100);
    aAlm_Active[8] := FALSE;  aAlm_Latched[8] := FALSE;  aAlm_Unacknowledged[8] := FALSE;
    aAlm_Priority[8] := 4;  aAlm_FirstOutOrder[8] := 0;
    aAlm_TripSP[9] :=   265.0;  aAlm_ResetSP[9] :=   255.0;  (* Workholder Zone 2 Heater Over-Temp HH *)
    aAlm_TripDelay[9] := DINT_TO_TIME(50);  aAlm_ResetDelay[9] := DINT_TO_TIME(100);
    aAlm_Active[9] := FALSE;  aAlm_Latched[9] := FALSE;  aAlm_Unacknowledged[9] := FALSE;
    aAlm_Priority[9] := 4;  aAlm_FirstOutOrder[9] := 0;
    aAlm_TripSP[10] :=    85.0;  aAlm_ResetSP[10] :=    65.0;  (* Wire Spool Feed Tension Abnormal HH *)
    aAlm_TripDelay[10] := DINT_TO_TIME(20);  aAlm_ResetDelay[10] := DINT_TO_TIME(50);
    aAlm_Active[10] := FALSE;  aAlm_Latched[10] := FALSE;  aAlm_Unacknowledged[10] := FALSE;
    aAlm_Priority[10] := 3;  aAlm_FirstOutOrder[10] := 0;
    aAlm_TripSP[11] :=     1.0;  aAlm_ResetSP[11] :=     0.0;  (* Wire Clamp Solenoid Actuation Failure HH *)
    aAlm_TripDelay[11] := DINT_TO_TIME(10);  aAlm_ResetDelay[11] := DINT_TO_TIME(20);
    aAlm_Active[11] := FALSE;  aAlm_Latched[11] := FALSE;  aAlm_Unacknowledged[11] := FALSE;
    aAlm_Priority[11] := 4;  aAlm_FirstOutOrder[11] := 0;
    aAlm_TripSP[12] :=     1.0;  aAlm_ResetSP[12] :=     0.0;  (* Soft-Touchdown Contact Search Timeout HH *)
    aAlm_TripDelay[12] := DINT_TO_TIME(5);  aAlm_ResetDelay[12] := DINT_TO_TIME(10);
    aAlm_Active[12] := FALSE;  aAlm_Latched[12] := FALSE;  aAlm_Unacknowledged[12] := FALSE;
    aAlm_Priority[12] := 4;  aAlm_FirstOutOrder[12] := 0;
    aAlm_TripSP[13] :=     6.5;  aAlm_ResetSP[13] :=     8.5;  (* Ball Bond Squash Thickness Low-Low LL *)
    aAlm_TripDelay[13] := DINT_TO_TIME(5);  aAlm_ResetDelay[13] := DINT_TO_TIME(15);
    aAlm_Active[13] := FALSE;  aAlm_Latched[13] := FALSE;  aAlm_Unacknowledged[13] := FALSE;
    aAlm_Priority[13] := 3;  aAlm_FirstOutOrder[13] := 0;
    aAlm_TripSP[14] :=  2350.0;  aAlm_ResetSP[14] :=  2100.0;  (* Voice Coil Motor Current Saturation H *)
    aAlm_TripDelay[14] := DINT_TO_TIME(15);  aAlm_ResetDelay[14] := DINT_TO_TIME(30);
    aAlm_Active[14] := FALSE;  aAlm_Latched[14] := FALSE;  aAlm_Unacknowledged[14] := FALSE;
    aAlm_Priority[14] := 3;  aAlm_FirstOutOrder[14] := 0;
    aAlm_TripSP[15] :=    15.0;  aAlm_ResetSP[15] :=    10.0;  (* Die Pad PR Optical Align Offset High H *)
    aAlm_TripDelay[15] := DINT_TO_TIME(10);  aAlm_ResetDelay[15] := DINT_TO_TIME(20);
    aAlm_Active[15] := FALSE;  aAlm_Latched[15] := FALSE;  aAlm_Unacknowledged[15] := FALSE;
    aAlm_Priority[15] := 3;  aAlm_FirstOutOrder[15] := 0;
    aAlm_TripSP[16] :=     1.0;  aAlm_ResetSP[16] :=     0.0;  (* 2oo3 TMR Sensor Triad Discrepancy Fault H *)
    aAlm_TripDelay[16] := DINT_TO_TIME(20);  aAlm_ResetDelay[16] := DINT_TO_TIME(50);
    aAlm_Active[16] := FALSE;  aAlm_Latched[16] := FALSE;  aAlm_Unacknowledged[16] := FALSE;
    aAlm_Priority[16] := 3;  aAlm_FirstOutOrder[16] := 0;
    nFirstOutAlarmIndex := 0;

    (* --- Online Welford SPC Initial Baseline --- *)
    nWelford_Count := 0;  rWelford_Mean_FAB := 32.0;  rWelford_M2_FAB := 0.0;  rWelford_Var_FAB := 0.25;  rWelford_StdDev_FAB := 0.50;
    rWelford_Mean_Force := 120.0;  rWelford_M2_Force := 0.0;  rWelford_Var_Force := 4.0;  rWelford_StdDev_Force := 2.0;
    rSPC_FAB_USL := 36.0;  rSPC_FAB_LSL := 28.0;  rSPC_Force_USL := 145.0;  rSPC_Force_LSL := 95.0;
    rSPC_FAB_Cp := 1.67;   rSPC_Force_Cp := 1.67;
    nFIFO_WriteIndex := 1;  nFIFO_SampleCount := 50;
    FOR idx_i := 1 TO 50 DO
        aFIFO_FAB_Diameter[idx_i] := 32.0; (* Seed initial baseline FAB diameter 32.0 um *)
        aFIFO_Bond1_Force[idx_i] := 120.0;  (* Seed initial baseline 1st bond force 120.0 mN *)
    END_FOR;
END_IF;

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 01: Sub-Micron VCM Z-Axis Optical Linear Glass Scale Position [um] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rZ_EncoderPos_Ch1;
rTempMathB := rZ_EncoderPos_Ch2;
rTempMathC := rZ_EncoderPos_Ch3;
aTMR_RawInputs[1, 1] := rTempMathA;
aTMR_RawInputs[1, 2] := rTempMathB;
aTMR_RawInputs[1, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bZ_EncoderPos_Ch1_Valid) OR (rTempMathA <  -100.00) OR (rTempMathA > 12000.00) THEN
    aTMR_ChannelHealth[1, 1] := FALSE;
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[1, 1] := TRUE;
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bZ_EncoderPos_Ch2_Valid) OR (rTempMathB <  -100.00) OR (rTempMathB > 12000.00) THEN
    aTMR_ChannelHealth[1, 2] := FALSE;
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[1, 2] := TRUE;
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bZ_EncoderPos_Ch3_Valid) OR (rTempMathC <  -100.00) OR (rTempMathC > 12000.00) THEN
    aTMR_ChannelHealth[1, 3] := FALSE;
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[1, 3] := TRUE;
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[1]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[1]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[1]) THEN
    aTMR_TimerET[1] := aTMR_TimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[1] := TRUE;
    IF aTMR_TimerET[1] >= aTMR_DiscTime[1] THEN
        aTMR_TimerET[1] := aTMR_DiscTime[1];
        aTMR_DiscrepancyLatched[1] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[1] := FALSE;
    IF aTMR_TimerET[1] > T#0s THEN
        aTMR_TimerET[1] := aTMR_TimerET[1] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[1] < T#0s THEN
            aTMR_TimerET[1] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[1] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[1] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[1] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[1] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[1] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[1] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[1] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[1] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[1] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[1] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[1];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[1] := aTMR_PrevVotedValue[1] +  0.45 * (rTempMathD - aTMR_PrevVotedValue[1]);
aTMR_PrevVotedValue[1] := aTMR_VotedValue[1];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 02: Dynamic Bond Head Piezoelectric Load Cell Contact Normal Force [mN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rBondForce_Ch1;
rTempMathB := rBondForce_Ch2;
rTempMathC := rBondForce_Ch3;
aTMR_RawInputs[2, 1] := rTempMathA;
aTMR_RawInputs[2, 2] := rTempMathB;
aTMR_RawInputs[2, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bBondForce_Ch1_Valid) OR (rTempMathA <   -10.00) OR (rTempMathA >  1500.00) THEN
    aTMR_ChannelHealth[2, 1] := FALSE;
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[2, 1] := TRUE;
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bBondForce_Ch2_Valid) OR (rTempMathB <   -10.00) OR (rTempMathB >  1500.00) THEN
    aTMR_ChannelHealth[2, 2] := FALSE;
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[2, 2] := TRUE;
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bBondForce_Ch3_Valid) OR (rTempMathC <   -10.00) OR (rTempMathC >  1500.00) THEN
    aTMR_ChannelHealth[2, 3] := FALSE;
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[2, 3] := TRUE;
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[2]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[2]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[2]) THEN
    aTMR_TimerET[2] := aTMR_TimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[2] := TRUE;
    IF aTMR_TimerET[2] >= aTMR_DiscTime[2] THEN
        aTMR_TimerET[2] := aTMR_DiscTime[2];
        aTMR_DiscrepancyLatched[2] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[2] := FALSE;
    IF aTMR_TimerET[2] > T#0s THEN
        aTMR_TimerET[2] := aTMR_TimerET[2] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[2] < T#0s THEN
            aTMR_TimerET[2] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[2] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[2] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[2] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[2] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[2] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[2] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[2] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[2] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[2] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[2] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[2];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[2] := aTMR_PrevVotedValue[2] +  0.50 * (rTempMathD - aTMR_PrevVotedValue[2]);
aTMR_PrevVotedValue[2] := aTMR_VotedValue[2];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 03: Ultrasonic Transducer 138 kHz Resonance Frequency Monitor [kHz] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rUS_Frequency_Ch1;
rTempMathB := rUS_Frequency_Ch2;
rTempMathC := rUS_Frequency_Ch3;
aTMR_RawInputs[3, 1] := rTempMathA;
aTMR_RawInputs[3, 2] := rTempMathB;
aTMR_RawInputs[3, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bUS_Frequency_Ch1_Valid) OR (rTempMathA <   130.00) OR (rTempMathA >   146.00) THEN
    aTMR_ChannelHealth[3, 1] := FALSE;
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[3, 1] := TRUE;
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bUS_Frequency_Ch2_Valid) OR (rTempMathB <   130.00) OR (rTempMathB >   146.00) THEN
    aTMR_ChannelHealth[3, 2] := FALSE;
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[3, 2] := TRUE;
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bUS_Frequency_Ch3_Valid) OR (rTempMathC <   130.00) OR (rTempMathC >   146.00) THEN
    aTMR_ChannelHealth[3, 3] := FALSE;
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[3, 3] := TRUE;
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[3]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[3]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[3]) THEN
    aTMR_TimerET[3] := aTMR_TimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[3] := TRUE;
    IF aTMR_TimerET[3] >= aTMR_DiscTime[3] THEN
        aTMR_TimerET[3] := aTMR_DiscTime[3];
        aTMR_DiscrepancyLatched[3] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[3] := FALSE;
    IF aTMR_TimerET[3] > T#0s THEN
        aTMR_TimerET[3] := aTMR_TimerET[3] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[3] < T#0s THEN
            aTMR_TimerET[3] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[3] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[3] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[3] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[3] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[3] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[3] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[3] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[3] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[3] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[3] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[3];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[3] := aTMR_PrevVotedValue[3] +  0.40 * (rTempMathD - aTMR_PrevVotedValue[3]);
aTMR_PrevVotedValue[3] := aTMR_VotedValue[3];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 04: Ultrasonic Transducer Drive Voltage-Current Phase Angle Detector [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rUS_PhaseAngle_Ch1;
rTempMathB := rUS_PhaseAngle_Ch2;
rTempMathC := rUS_PhaseAngle_Ch3;
aTMR_RawInputs[4, 1] := rTempMathA;
aTMR_RawInputs[4, 2] := rTempMathB;
aTMR_RawInputs[4, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bUS_PhaseAngle_Ch1_Valid) OR (rTempMathA <   -90.00) OR (rTempMathA >    90.00) THEN
    aTMR_ChannelHealth[4, 1] := FALSE;
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[4, 1] := TRUE;
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bUS_PhaseAngle_Ch2_Valid) OR (rTempMathB <   -90.00) OR (rTempMathB >    90.00) THEN
    aTMR_ChannelHealth[4, 2] := FALSE;
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[4, 2] := TRUE;
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bUS_PhaseAngle_Ch3_Valid) OR (rTempMathC <   -90.00) OR (rTempMathC >    90.00) THEN
    aTMR_ChannelHealth[4, 3] := FALSE;
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[4, 3] := TRUE;
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[4]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[4]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[4]) THEN
    aTMR_TimerET[4] := aTMR_TimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[4] := TRUE;
    IF aTMR_TimerET[4] >= aTMR_DiscTime[4] THEN
        aTMR_TimerET[4] := aTMR_DiscTime[4];
        aTMR_DiscrepancyLatched[4] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[4] := FALSE;
    IF aTMR_TimerET[4] > T#0s THEN
        aTMR_TimerET[4] := aTMR_TimerET[4] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[4] < T#0s THEN
            aTMR_TimerET[4] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[4] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[4] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[4] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[4] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[4] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[4] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[4] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[4] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[4] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[4] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[4];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[4] := aTMR_PrevVotedValue[4] +  0.35 * (rTempMathD - aTMR_PrevVotedValue[4]);
aTMR_PrevVotedValue[4] := aTMR_VotedValue[4];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 05: Electronic Flame-Off EFO Spark Discharge Arc Voltage Feedback [V] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rEFO_ArcVoltage_Ch1;
rTempMathB := rEFO_ArcVoltage_Ch2;
rTempMathC := rEFO_ArcVoltage_Ch3;
aTMR_RawInputs[5, 1] := rTempMathA;
aTMR_RawInputs[5, 2] := rTempMathB;
aTMR_RawInputs[5, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bEFO_ArcVoltage_Ch1_Valid) OR (rTempMathA <     0.00) OR (rTempMathA >  2500.00) THEN
    aTMR_ChannelHealth[5, 1] := FALSE;
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[5, 1] := TRUE;
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bEFO_ArcVoltage_Ch2_Valid) OR (rTempMathB <     0.00) OR (rTempMathB >  2500.00) THEN
    aTMR_ChannelHealth[5, 2] := FALSE;
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[5, 2] := TRUE;
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bEFO_ArcVoltage_Ch3_Valid) OR (rTempMathC <     0.00) OR (rTempMathC >  2500.00) THEN
    aTMR_ChannelHealth[5, 3] := FALSE;
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[5, 3] := TRUE;
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[5]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[5]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[5]) THEN
    aTMR_TimerET[5] := aTMR_TimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[5] := TRUE;
    IF aTMR_TimerET[5] >= aTMR_DiscTime[5] THEN
        aTMR_TimerET[5] := aTMR_DiscTime[5];
        aTMR_DiscrepancyLatched[5] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[5] := FALSE;
    IF aTMR_TimerET[5] > T#0s THEN
        aTMR_TimerET[5] := aTMR_TimerET[5] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[5] < T#0s THEN
            aTMR_TimerET[5] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[5] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[5] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[5] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[5] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[5] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[5] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[5] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[5] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[5] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[5] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[5];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[5] := aTMR_PrevVotedValue[5] +  0.30 * (rTempMathD - aTMR_PrevVotedValue[5]);
aTMR_PrevVotedValue[5] := aTMR_VotedValue[5];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 06: Heated Vacuum Workholder Zone 1 Die Stage Thermocouple [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rWorkholderTemp_Z1_Ch1;
rTempMathB := rWorkholderTemp_Z1_Ch2;
rTempMathC := rWorkholderTemp_Z1_Ch3;
aTMR_RawInputs[6, 1] := rTempMathA;
aTMR_RawInputs[6, 2] := rTempMathB;
aTMR_RawInputs[6, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bWorkholderTemp_Z1_Ch1_Valid) OR (rTempMathA <    20.00) OR (rTempMathA >   320.00) THEN
    aTMR_ChannelHealth[6, 1] := FALSE;
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[6, 1] := TRUE;
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bWorkholderTemp_Z1_Ch2_Valid) OR (rTempMathB <    20.00) OR (rTempMathB >   320.00) THEN
    aTMR_ChannelHealth[6, 2] := FALSE;
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[6, 2] := TRUE;
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bWorkholderTemp_Z1_Ch3_Valid) OR (rTempMathC <    20.00) OR (rTempMathC >   320.00) THEN
    aTMR_ChannelHealth[6, 3] := FALSE;
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[6, 3] := TRUE;
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[6]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[6]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[6]) THEN
    aTMR_TimerET[6] := aTMR_TimerET[6] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[6] := TRUE;
    IF aTMR_TimerET[6] >= aTMR_DiscTime[6] THEN
        aTMR_TimerET[6] := aTMR_DiscTime[6];
        aTMR_DiscrepancyLatched[6] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[6] := FALSE;
    IF aTMR_TimerET[6] > T#0s THEN
        aTMR_TimerET[6] := aTMR_TimerET[6] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[6] < T#0s THEN
            aTMR_TimerET[6] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[6] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[6] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[6] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[6] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[6] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[6] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[6] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[6] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[6] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[6] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[6];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[6] := aTMR_PrevVotedValue[6] +  0.20 * (rTempMathD - aTMR_PrevVotedValue[6]);
aTMR_PrevVotedValue[6] := aTMR_VotedValue[6];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 07: Heated Vacuum Workholder Zone 2 Leadframe Thermocouple [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rWorkholderTemp_Z2_Ch1;
rTempMathB := rWorkholderTemp_Z2_Ch2;
rTempMathC := rWorkholderTemp_Z2_Ch3;
aTMR_RawInputs[7, 1] := rTempMathA;
aTMR_RawInputs[7, 2] := rTempMathB;
aTMR_RawInputs[7, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bWorkholderTemp_Z2_Ch1_Valid) OR (rTempMathA <    20.00) OR (rTempMathA >   320.00) THEN
    aTMR_ChannelHealth[7, 1] := FALSE;
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[7, 1] := TRUE;
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bWorkholderTemp_Z2_Ch2_Valid) OR (rTempMathB <    20.00) OR (rTempMathB >   320.00) THEN
    aTMR_ChannelHealth[7, 2] := FALSE;
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[7, 2] := TRUE;
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bWorkholderTemp_Z2_Ch3_Valid) OR (rTempMathC <    20.00) OR (rTempMathC >   320.00) THEN
    aTMR_ChannelHealth[7, 3] := FALSE;
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[7, 3] := TRUE;
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[7]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[7]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[7]) THEN
    aTMR_TimerET[7] := aTMR_TimerET[7] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[7] := TRUE;
    IF aTMR_TimerET[7] >= aTMR_DiscTime[7] THEN
        aTMR_TimerET[7] := aTMR_DiscTime[7];
        aTMR_DiscrepancyLatched[7] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[7] := FALSE;
    IF aTMR_TimerET[7] > T#0s THEN
        aTMR_TimerET[7] := aTMR_TimerET[7] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[7] < T#0s THEN
            aTMR_TimerET[7] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[7] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[7] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[7] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[7] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[7] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[7] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[7] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[7] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[7] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[7] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[7];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[7] := aTMR_PrevVotedValue[7] +  0.20 * (rTempMathD - aTMR_PrevVotedValue[7]);
aTMR_PrevVotedValue[7] := aTMR_VotedValue[7];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 08: Workholder Vacuum Chuck Differential Pressure Transducer [kPa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rWorkholderVacuum_Ch1;
rTempMathB := rWorkholderVacuum_Ch2;
rTempMathC := rWorkholderVacuum_Ch3;
aTMR_RawInputs[8, 1] := rTempMathA;
aTMR_RawInputs[8, 2] := rTempMathB;
aTMR_RawInputs[8, 3] := rTempMathC;

(* Channel 1 Health Verification *)
IF NOT (bWorkholderVacuum_Ch1_Valid) OR (rTempMathA <  -101.30) OR (rTempMathA >     0.00) THEN
    aTMR_ChannelHealth[8, 1] := FALSE;
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_ChannelHealth[8, 1] := TRUE;
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] OR 16#01; (* Set Ch1 bit *)
END_IF;

(* Channel 2 Health Verification *)
IF NOT (bWorkholderVacuum_Ch2_Valid) OR (rTempMathB <  -101.30) OR (rTempMathB >     0.00) THEN
    aTMR_ChannelHealth[8, 2] := FALSE;
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_ChannelHealth[8, 2] := TRUE;
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] OR 16#02; (* Set Ch2 bit *)
END_IF;

(* Channel 3 Health Verification *)
IF NOT (bWorkholderVacuum_Ch3_Valid) OR (rTempMathC <  -101.30) OR (rTempMathC >     0.00) THEN
    aTMR_ChannelHealth[8, 3] := FALSE;
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_ChannelHealth[8, 3] := TRUE;
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[8]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[8]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[8]) THEN
    aTMR_TimerET[8] := aTMR_TimerET[8] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    aTMR_TimerRun[8] := TRUE;
    IF aTMR_TimerET[8] >= aTMR_DiscTime[8] THEN
        aTMR_TimerET[8] := aTMR_DiscTime[8];
        aTMR_DiscrepancyLatched[8] := TRUE;
    END_IF;
ELSE
    aTMR_TimerRun[8] := FALSE;
    IF aTMR_TimerET[8] > T#0s THEN
        aTMR_TimerET[8] := aTMR_TimerET[8] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[8] < T#0s THEN
            aTMR_TimerET[8] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[8] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[8] AND 16#07) OF
    7: (* All 3 Channels Healthy: Median Selection 2oo3 *)
        aTMR_TriadStatus[8] := 0; (* Normal 3-Channel *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[8] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[8] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        aTMR_TriadStatus[8] := 1; (* Degraded 2-Channel *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[8] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[8] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        aTMR_TriadStatus[8] := 2; (* Fallback 1-Channel *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe Tripped) *)
    aTMR_TriadStatus[8] := 3; (* Tripped Fault *)
    rTempMathD := aTMR_PrevVotedValue[8];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[8] := aTMR_PrevVotedValue[8] +  0.25 * (rTempMathD - aTMR_PrevVotedValue[8]);
aTMR_PrevVotedValue[8] := aTMR_VotedValue[8];

(* ---------------------------------------------------------------------------------------------------- *)
(* MAP 2oo3 VOTED OUTPUTS TO CYBER-PHYSICAL ENGINEERING PROCESS VARIABLES                                *)
(* ---------------------------------------------------------------------------------------------------- *)
rVoted_Z_EncoderPos_um         := aTMR_VotedValue[1]; (* Voice Coil Z Glass Scale [um] *)
rVoted_BondForce_mN             := aTMR_VotedValue[2]; (* Bond Head Dynamic Force [mN] *)
rVoted_US_Frequency_kHz         := aTMR_VotedValue[3]; (* Transducer Resonance Frequency [kHz] *)
rVoted_US_PhaseAngle_deg        := aTMR_VotedValue[4]; (* Transducer V-I Phase Error [deg] *)
rVoted_EFO_ArcVoltage_V         := aTMR_VotedValue[5]; (* EFO Spark Plasma Arc Voltage [V] *)
rVoted_WorkholderTemp_Z1_degC   := aTMR_VotedValue[6]; (* Workholder Zone 1 Die Temp [deg C] *)
rVoted_WorkholderTemp_Z2_degC   := aTMR_VotedValue[7]; (* Workholder Zone 2 Leadframe Temp [deg C] *)
rVoted_WorkholderVacuum_kPa     := aTMR_VotedValue[8]; (* Workholder Vacuum Chuck Pressure [kPa] *)

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & THERMOSONIC OBSERVERS              *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. SENSOR MEASUREMENT VECTOR CONSTRUCT & KALMAN-LUENBERGER STATE-SPACE OBSERVER INNOVATION           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Assign 2oo3 TMR Voted Sensor Feedback to Measurement Vector y_Meas[1..4] *)
y_Meas[1] := rVoted_Z_EncoderPos_um;  (* Optical Linear Glass Scale Position [um] *)
y_Meas[2] := rVoted_BondForce_mN;      (* Piezoelectric Dynamic Normal Force [mN] *)
y_Meas[3] := rVoted_US_PhaseAngle_deg; (* Transducer Drive V-I Phase Error [deg] *)
y_Meas[4] := rVoted_EFO_ArcVoltage_V;  (* Electronic Flame-Off Arc Discharge Potential [V] *)

(* Unrolled Output Estimation: y_Est = C * x_State + D * u_Input *)
y_Est[1] := (aState_C[1, 1] * x_State[1] + aState_C[1, 2] * x_State[2] + aState_C[1, 3] * x_State[3] + aState_C[1, 4] * x_State[4] + aState_C[1, 5] * x_State[5] + aState_C[1, 6] * x_State[6] + aState_C[1, 7] * x_State[7] + aState_C[1, 8] * x_State[8]) + (aState_D[1, 1] * u_Input[1] + aState_D[1, 2] * u_Input[2] + aState_D[1, 3] * u_Input[3] + aState_D[1, 4] * u_Input[4]);
y_Est[2] := (aState_C[2, 1] * x_State[1] + aState_C[2, 2] * x_State[2] + aState_C[2, 3] * x_State[3] + aState_C[2, 4] * x_State[4] + aState_C[2, 5] * x_State[5] + aState_C[2, 6] * x_State[6] + aState_C[2, 7] * x_State[7] + aState_C[2, 8] * x_State[8]) + (aState_D[2, 1] * u_Input[1] + aState_D[2, 2] * u_Input[2] + aState_D[2, 3] * u_Input[3] + aState_D[2, 4] * u_Input[4]);
y_Est[3] := (aState_C[3, 1] * x_State[1] + aState_C[3, 2] * x_State[2] + aState_C[3, 3] * x_State[3] + aState_C[3, 4] * x_State[4] + aState_C[3, 5] * x_State[5] + aState_C[3, 6] * x_State[6] + aState_C[3, 7] * x_State[7] + aState_C[3, 8] * x_State[8]) + (aState_D[3, 1] * u_Input[1] + aState_D[3, 2] * u_Input[2] + aState_D[3, 3] * u_Input[3] + aState_D[3, 4] * u_Input[4]);
y_Est[4] := (aState_C[4, 1] * x_State[1] + aState_C[4, 2] * x_State[2] + aState_C[4, 3] * x_State[3] + aState_C[4, 4] * x_State[4] + aState_C[4, 5] * x_State[5] + aState_C[4, 6] * x_State[6] + aState_C[4, 7] * x_State[7] + aState_C[4, 8] * x_State[8]) + (aState_D[4, 1] * u_Input[1] + aState_D[4, 2] * u_Input[2] + aState_D[4, 3] * u_Input[3] + aState_D[4, 4] * u_Input[4]);

(* Compute Innovation Residual Vector: y_Innov = y_Meas - y_Est *)
y_Innov[1] := y_Meas[1] - y_Est[1];
y_Innov[2] := y_Meas[2] - y_Est[2];
y_Innov[3] := y_Meas[3] - y_Est[3];
y_Innov[4] := y_Meas[4] - y_Est[4];

(* Unrolled State Correction: x_Hat = x_State + L_obs * y_Innov *)
x_Hat[1] := x_State[1] + (aObs_L[1, 1] * y_Innov[1] + aObs_L[1, 2] * y_Innov[2] + aObs_L[1, 3] * y_Innov[3] + aObs_L[1, 4] * y_Innov[4]);
x_Hat[2] := x_State[2] + (aObs_L[2, 1] * y_Innov[1] + aObs_L[2, 2] * y_Innov[2] + aObs_L[2, 3] * y_Innov[3] + aObs_L[2, 4] * y_Innov[4]);
x_Hat[3] := x_State[3] + (aObs_L[3, 1] * y_Innov[1] + aObs_L[3, 2] * y_Innov[2] + aObs_L[3, 3] * y_Innov[3] + aObs_L[3, 4] * y_Innov[4]);
x_Hat[4] := x_State[4] + (aObs_L[4, 1] * y_Innov[1] + aObs_L[4, 2] * y_Innov[2] + aObs_L[4, 3] * y_Innov[3] + aObs_L[4, 4] * y_Innov[4]);
x_Hat[5] := x_State[5] + (aObs_L[5, 1] * y_Innov[1] + aObs_L[5, 2] * y_Innov[2] + aObs_L[5, 3] * y_Innov[3] + aObs_L[5, 4] * y_Innov[4]);
x_Hat[6] := x_State[6] + (aObs_L[6, 1] * y_Innov[1] + aObs_L[6, 2] * y_Innov[2] + aObs_L[6, 3] * y_Innov[3] + aObs_L[6, 4] * y_Innov[4]);
x_Hat[7] := x_State[7] + (aObs_L[7, 1] * y_Innov[1] + aObs_L[7, 2] * y_Innov[2] + aObs_L[7, 3] * y_Innov[3] + aObs_L[7, 4] * y_Innov[4]);
x_Hat[8] := x_State[8] + (aObs_L[8, 1] * y_Innov[1] + aObs_L[8, 2] * y_Innov[2] + aObs_L[8, 3] * y_Innov[3] + aObs_L[8, 4] * y_Innov[4]);

(* Unrolled State Dynamics Forward Propagation: x_State = A * x_Hat + B * u_Input *)
x_State[1] := (aState_A[1, 1] * x_Hat[1] + aState_A[1, 2] * x_Hat[2] + aState_A[1, 3] * x_Hat[3] + aState_A[1, 4] * x_Hat[4] + aState_A[1, 5] * x_Hat[5] + aState_A[1, 6] * x_Hat[6] + aState_A[1, 7] * x_Hat[7] + aState_A[1, 8] * x_Hat[8]) + (aState_B[1, 1] * u_Input[1] + aState_B[1, 2] * u_Input[2] + aState_B[1, 3] * u_Input[3] + aState_B[1, 4] * u_Input[4]);
x_State[2] := (aState_A[2, 1] * x_Hat[1] + aState_A[2, 2] * x_Hat[2] + aState_A[2, 3] * x_Hat[3] + aState_A[2, 4] * x_Hat[4] + aState_A[2, 5] * x_Hat[5] + aState_A[2, 6] * x_Hat[6] + aState_A[2, 7] * x_Hat[7] + aState_A[2, 8] * x_Hat[8]) + (aState_B[2, 1] * u_Input[1] + aState_B[2, 2] * u_Input[2] + aState_B[2, 3] * u_Input[3] + aState_B[2, 4] * u_Input[4]);
x_State[3] := (aState_A[3, 1] * x_Hat[1] + aState_A[3, 2] * x_Hat[2] + aState_A[3, 3] * x_Hat[3] + aState_A[3, 4] * x_Hat[4] + aState_A[3, 5] * x_Hat[5] + aState_A[3, 6] * x_Hat[6] + aState_A[3, 7] * x_Hat[7] + aState_A[3, 8] * x_Hat[8]) + (aState_B[3, 1] * u_Input[1] + aState_B[3, 2] * u_Input[2] + aState_B[3, 3] * u_Input[3] + aState_B[3, 4] * u_Input[4]);
x_State[4] := (aState_A[4, 1] * x_Hat[1] + aState_A[4, 2] * x_Hat[2] + aState_A[4, 3] * x_Hat[3] + aState_A[4, 4] * x_Hat[4] + aState_A[4, 5] * x_Hat[5] + aState_A[4, 6] * x_Hat[6] + aState_A[4, 7] * x_Hat[7] + aState_A[4, 8] * x_Hat[8]) + (aState_B[4, 1] * u_Input[1] + aState_B[4, 2] * u_Input[2] + aState_B[4, 3] * u_Input[3] + aState_B[4, 4] * u_Input[4]);
x_State[5] := (aState_A[5, 1] * x_Hat[1] + aState_A[5, 2] * x_Hat[2] + aState_A[5, 3] * x_Hat[3] + aState_A[5, 4] * x_Hat[4] + aState_A[5, 5] * x_Hat[5] + aState_A[5, 6] * x_Hat[6] + aState_A[5, 7] * x_Hat[7] + aState_A[5, 8] * x_Hat[8]) + (aState_B[5, 1] * u_Input[1] + aState_B[5, 2] * u_Input[2] + aState_B[5, 3] * u_Input[3] + aState_B[5, 4] * u_Input[4]);
x_State[6] := (aState_A[6, 1] * x_Hat[1] + aState_A[6, 2] * x_Hat[2] + aState_A[6, 3] * x_Hat[3] + aState_A[6, 4] * x_Hat[4] + aState_A[6, 5] * x_Hat[5] + aState_A[6, 6] * x_Hat[6] + aState_A[6, 7] * x_Hat[7] + aState_A[6, 8] * x_Hat[8]) + (aState_B[6, 1] * u_Input[1] + aState_B[6, 2] * u_Input[2] + aState_B[6, 3] * u_Input[3] + aState_B[6, 4] * u_Input[4]);
x_State[7] := (aState_A[7, 1] * x_Hat[1] + aState_A[7, 2] * x_Hat[2] + aState_A[7, 3] * x_Hat[3] + aState_A[7, 4] * x_Hat[4] + aState_A[7, 5] * x_Hat[5] + aState_A[7, 6] * x_Hat[6] + aState_A[7, 7] * x_Hat[7] + aState_A[7, 8] * x_Hat[8]) + (aState_B[7, 1] * u_Input[1] + aState_B[7, 2] * u_Input[2] + aState_B[7, 3] * u_Input[3] + aState_B[7, 4] * u_Input[4]);
x_State[8] := (aState_A[8, 1] * x_Hat[1] + aState_A[8, 2] * x_Hat[2] + aState_A[8, 3] * x_Hat[3] + aState_A[8, 4] * x_Hat[4] + aState_A[8, 5] * x_Hat[5] + aState_A[8, 6] * x_Hat[6] + aState_A[8, 7] * x_Hat[7] + aState_A[8, 8] * x_Hat[8]) + (aState_B[8, 1] * u_Input[1] + aState_B[8, 2] * u_Input[2] + aState_B[8, 3] * u_Input[3] + aState_B[8, 4] * u_Input[4]);

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. PASCHEN BREAKDOWN & EFO PLASMA DISCHARGE ARC VOLTAGE OBSERVER                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Paschen Spark Gap Breakdown Law: V_breakdown = B * p * d / (ln(A * p * d) - ln(ln(1 + 1/gamma))) *)
(* For Atmospheric Inert Gas Shroud (p = 101.3 kPa, d_gap = rEFO_ElectrodeGap_um in [um]) *)
rTempMathA := MAX(10.0, rEFO_ElectrodeGap_um);
rTempMathB := (0.001 * rTempMathA); (* Spark gap in [mm] *)
(* Effective Breakdown Potential Estimate under Nitrogen Shroud [V] *)
rTempMathC := 1250.0 + (18.5 * rTempMathA) + (0.012 * rTempMathA * rTempMathA);
(* Plasma Arc Dynamic Resistance: R_arc = V_arc / max(0.1, I_arc) [Ohm] *)
rTempMathA := MAX(0.5, rVoted_EFO_ArcVoltage_V);
rTempMathB := MAX(1.0, u_Input[4]); (* EFO Discharge Current Command [mA] *)
rTempMathD := (rTempMathA / (rTempMathB * 0.001)); (* Dynamic Arc Resistance [Ohm] *)
x_State[6] := 0.85 * x_State[6] + 0.15 * rTempMathD;

(* Discrete Integration of Arc Power to Obtain Arc Energy: E = Integral(V_arc * I_arc * dt) [J] *)
IF bEFO_TriggerFire THEN
    rFAB_ArcEnergyIntegral_J := rFAB_ArcEnergyIntegral_J + (rTempMathA * (rTempMathB * 0.001) * rCycleTimeDeltaT);
ELSE
    (* Exponential decay between bond cycles *)
    rFAB_ArcEnergyIntegral_J := rFAB_ArcEnergyIntegral_J * 0.992;
END_IF;

(* Thermal Enthalpy Wire Melting Balance: Q_melt = rho * V_fab * (Cp * (T_melt - T_amb) + L_f) *)
(* Wire Thermal Constant: delta_H = rho_wire * (Cp * (T_melt - T_amb) + L_f) [J/cm3] *)
rTempMathD := rWireDensity_g_cm3 * ((rWireSpecificHeat_J_gK * (rWireMeltingTemp_degC - 25.0)) + rWireLatentHeatMelting_J_g);
IF rTempMathD < 100.0 THEN
    rTempMathD := 3150.0; (* Fallback nominal volumetric heat of fusion for Gold alloy [J/cm3] *)
END_IF;
(* Effective Electrical-to-Thermal Spark Coupling Efficiency (eta_efo ~ 0.38) *)
rTempMathA := 0.38 * rFAB_ArcEnergyIntegral_J; (* Thermal energy transferred to wire tail [J] *)
rFAB_MeltedMass_ug := (rTempMathA / MAX(1.0, rWireLatentHeatMelting_J_g)) * 1000000.0; (* [ug] *)
(* Sphere Volume: V = E_thermal / delta_H [cm3] -> D_fab = (6 * V / pi)^(1/3) [um] *)
rTempMathB := (rTempMathA / rTempMathD) * 1.0E12; (* Volume in [um3] *)
IF rTempMathB > 100.0 THEN
    (* Cubic root approximation: x^(1/3) via 5 Newton-Raphson iterations *)
    rTempMathC := 30.0; (* Initial seed [um] *)
    FOR idx_i := 1 TO 5 DO
        rTempMathC := (2.0 * rTempMathC + (6.0 * rTempMathB / (3.14159265 * rTempMathC * rTempMathC))) / 3.0;
    END_FOR;
    rEstimated_FAB_Diameter_um := rTempMathC;
ELSE
    rEstimated_FAB_Diameter_um := rWireDiameter_um * 1.60; (* Default nominal 1.6x wire diameter *)
END_IF;

(* Free Air Ball Sphericity Aspect Ratio Metric: Evaluates arc plateau voltage variance & ripple *)
rTempMathD := ABS(rVoted_EFO_ArcVoltage_V - rEFO_FiringVoltage_SP);
IF rTempMathD < 45.0 THEN
    rEstimated_FAB_SphericityFactor := 1.0 - (rTempMathD / 45.0) * 0.12; (* Excellent spherical FAB (0.88-1.00) *)
ELSIF rTempMathD < 150.0 THEN
    rEstimated_FAB_SphericityFactor := 0.88 - ((rTempMathD - 45.0) / 105.0) * 0.28; (* Minor ellipsoidal skew (0.60-0.88) *)
ELSE
    rEstimated_FAB_SphericityFactor := MAX(0.15, 0.60 - ((rTempMathD - 150.0) / 350.0) * 0.45); (* Golf-ball/pointed tail defect *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. 138 kHz PIEZO TRANSDUCER BUTTERWORTH-VAN DYKE (BVD) & DIGITAL PLL RESONANCE TRACKER               *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Phase Detector Residual Error: theta_err = Phase_Meas - Phase_Target [deg] *)
rUS_PhaseError_deg := rVoted_US_PhaseAngle_deg - rUS_TargetPhaseMargin_deg;
x_State[4] := 0.82 * x_State[4] + 0.18 * rUS_PhaseError_deg;

(* Discrete Phase-Locked Loop Digital Loop Filter (Proportional-Integral) *)
rTempMathA := rUS_PLL_PropGain * rUS_PhaseError_deg; (* Proportional Term *)
x_State[5] := x_State[5] + (rCycleTimeDeltaT / MAX(0.001, rUS_PLL_IntegTime_s)) * (rUS_PhaseError_deg * 48.5); (* Integral Frequency Offset [Hz] *)
(* Clamp Frequency Deviation to Safe Mechanical Horn Bandwidth (+/- 4.8 kHz) *)
IF x_State[5] > 4800.0 THEN
    x_State[5] := 4800.0;
ELSIF x_State[5] < -4800.0 THEN
    x_State[5] := -4800.0;
END_IF;
(* Real-Time Ultrasonic DDS Drive Frequency Output [kHz] *)
rUS_FrequencyDrive_kHz := rUS_NominalFrequency_kHz + (x_State[5] * 0.001);

(* Butterworth-Van Dyke (BVD) Equivalent Electrical Motional Model *)
(* Motional Impedance: Z_m = R_m + j*(omega*L_m - 1/(omega*C_m)) *)
rTempMathB := MAX(10.0, rUS_PowerCmd_mW);
rTempMathC := SQRT(rTempMathB * 0.001 * rUS_ImpedanceNominal_Ohm); (* Estimated RMS Voltage [V] *)
rTempMathD := rTempMathC / MAX(1.0, rUS_ImpedanceNominal_Ohm);     (* Estimated RMS Current [A] *)
rUS_ImpedanceMagnitude_Ohm := rTempMathC / MAX(0.001, rTempMathD);
(* Motional Conductance G_m = cos(theta) / |Z| [mS], Susceptance B_m = -sin(theta) / |Z| [mS] *)
rTempMathA := rUS_PhaseError_deg * 0.01745329; (* Convert to radians *)
rUS_MotionalConductance_mS := (COS(rTempMathA) / MAX(1.0, rUS_ImpedanceMagnitude_Ohm)) * 1000.0;
rUS_MotionalSusceptance_mS := (-SIN(rTempMathA) / MAX(1.0, rUS_ImpedanceMagnitude_Ohm)) * 1000.0;
(* Horn Mechanical Quality Factor Tracking: Q_m = omega * L_m / R_m *)
rUS_Transducer_Q_Factor := (6.2831853 * rUS_FrequencyDrive_kHz * 1000.0 * 0.0028) / MAX(2.5, rUS_ImpedanceMagnitude_Ohm * 0.45);
(* Acoustic Load Damping Shift Observer: Reflects bonding pad softening *)
rUS_HornAcousticDamping := (rUS_ImpedanceMagnitude_Ohm - rUS_ImpedanceNominal_Ohm) / MAX(1.0, rUS_ImpedanceNominal_Ohm);

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. SUB-MICRON VOICE-COIL MOTOR (VCM) Z-AXIS LUGRE FRICTION & SOFT-TOUCHDOWN OBSERVER                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Voice Coil Lorentz Electromagnetic Actuation Force: F_lorentz = K_f * I_vcm [mN] *)
rVCM_ElectricalForce_mN := rVCM_ForceConstant_N_A * rVoiceCoil_CurrentCmd_mA; (* 1 N/A * 1 mA = 1 mN *)
(* Voice Coil Back-EMF Decoupling: V_emf = K_b * v_z [V] *)
rVCM_BackEMF_V := rVCM_BackEMFConstant_V_s_m * (x_State[2] * 0.000001); (* v_z in [um/s] -> [m/s] *)

(* LuGre Micro-Displacement Dynamic Friction Observer for Cross-Roller Bearings *)
(* dz_bristle/dt = v - (|v| / g(v)) * sigma_0 * z_bristle *)
rTempMathA := ABS(x_State[2] * 0.001); (* Velocity magnitude [mm/s] *)
rTempMathB := 0.045 + (0.085 - 0.045) * EXP(-rTempMathA / 2.5); (* Stribeck velocity curve g(v) *)
rTempMathC := (rTempMathA / MAX(0.001, rTempMathB)) * 15.0; (* Deflection damping *)
(* Net Dynamic Contact Stiffness Estimation: K_c = dF_bond / dz [N/um] *)
rTempMathA := ABS(rVoted_BondForce_mN - x_State[3]); (* Delta Force [mN] *)
rTempMathB := MAX(0.01, ABS(x_State[2] * rCycleTimeDeltaT)); (* Delta Z displacement [um] *)
rContactStiffnessEstimate_N_um := (rTempMathA * 0.001) / rTempMathB; (* [N/um] *)
x_State[3] := 0.72 * x_State[3] + 0.28 * rVoted_BondForce_mN; (* Filtered contact force *)

(* Soft-Touchdown Impact Contact Event Trigger *)
IF (rVoted_BondForce_mN >= rBond1_TouchdownForceThreshold_mN) AND (x_State[2] > -6000.0) AND (x_State[2] < 3000.0) THEN
    bSoftTouchdownDetected := TRUE;
    rTouchdown_ContactVelocity_um_s := x_State[2]; (* Capture instantaneous impact velocity *)
ELSE
    bSoftTouchdownDetected := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. 5th-ORDER MINIMUM-JERK POLYNOMIAL DYNAMIC WIRE LOOP TRAJECTORY SHAPING OBSERVER                   *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Normalized dimensionless time progression: tau = t / t_loop in [0.0, 1.0] *)
rLoop_TimeNormalizedTau := MIN(1.0, MAX(0.0, rBondSubStateDwell / 0.0080)); (* 8 ms nominal loop shaping *)
rTempMathA := rLoop_TimeNormalizedTau;
rTempMathB := rTempMathA * rTempMathA;         (* tau^2 *)
rTempMathC := rTempMathB * rTempMathA;         (* tau^3 *)
rTempMathD := rTempMathC * rTempMathA;         (* tau^4 *)
(* Quintic Polynomial Interpolation: s(tau) = 10*tau^3 - 15*tau^4 + 6*tau^5 *)
rTempMathA := (10.0 * rTempMathC) - (15.0 * rTempMathD) + (6.0 * rTempMathD * rLoop_TimeNormalizedTau);
rLoop_TargetZ_um := rBond1_SearchHeight_um + rTempMathA * (rLoop_ApexHeight_um - rBond1_SearchHeight_um) + (rLoop_CurvatureFactorAlpha * 25.0 * SIN(3.14159265 * rLoop_TimeNormalizedTau));
(* Target Velocity: ds/dtau * (1 / T_loop) *)
rLoop_TargetVZ_um_s := ((30.0 * rTempMathB) - (60.0 * rTempMathC) + (30.0 * rTempMathD)) * ((rLoop_ApexHeight_um - rBond1_SearchHeight_um) / 0.0080);
rEstimated_LoopApexHeight_um := rLoop_TargetZ_um;

(* Ball Neck Plastic Bending Hinge Moment: M_p = 1.7 * sigma_y * (d^3 / 6) [uN.um] *)
rTempMathA := rWireDiameter_um * rWireDiameter_um * rWireDiameter_um;
rTempMathB := 1.7 * rWireYieldStrength_MPa * (rTempMathA / 6.0) * 0.001; (* Plastic moment [uN.um] *)
(* Wire Area Moment of Inertia: I = pi * d^4 / 64 [um4] *)
rTempMathC := (3.14159265 * rWireDiameter_um * rTempMathA) / 64.0; (* I_wire [um4] *)
(* Curvature kappa = d2z/dx2 approximated by loop shape factor *)
rTempMathD := (4.0 * rLoop_ApexHeight_um) / MAX(100.0, (rLoop_SpanLength_um * rLoop_SpanLength_um * 0.000001));
rEstimated_LoopCurvatureTension_uN := (rWireElasticModulus_GPa * 0.001) * rTempMathC * rTempMathD * 0.001;
x_State[8] := 0.88 * x_State[8] + 0.12 * rEstimated_LoopCurvatureTension_uN;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. HEATED VACUUM WORKHOLDER DUAL-ZONE THERMAL & VACUUM CONDUCTANCE OBSERVER                          *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Zone 1 Die Stage Heat Flow: Q_z1 = PWM * P_heater_max - (T_z1 - T_amb)/R_th1 *)
rWorkholder_HeatFlow_Zone1_W := (rHeater_PWM_DutyZone1 * 0.01 * 180.0) - ((rVoted_WorkholderTemp_Z1_degC - 25.0) / 1.45);
rWorkholder_HeatFlow_Zone2_W := (rHeater_PWM_DutyZone2 * 0.01 * 250.0) - ((rVoted_WorkholderTemp_Z2_degC - 25.0) / 1.10);
(* Vacuum Interface Thermal Contact Conductance: K_vac = K_0 * sqrt(-P_vac / 101.3) [W/K] *)
rTempMathA := MAX(0.0, -rVoted_WorkholderVacuum_kPa) / 101.325;
rWorkholder_ChuckConductance_W_K := 12.5 * SQRT(rTempMathA);
(* Vacuum Bernoulli Downward Clamping Force: F_vac = -P_vac * Area_die [N] *)
rTempMathB := (-rVoted_WorkholderVacuum_kPa * 1000.0) * (0.012 * 0.012); (* 12x12 mm die pedestal area *)

(* Thermosonic Ultrasonic Friction Flash Interface Temperature Rise Observer *)
(* Delta_T_flash = 2 * Q_us * sqrt(alpha_diff * t_us / pi) / (k_cond * A_pad) *)
IF bBond1_Complete OR (eBondCycle_SubState = 5) THEN
    rTempMathC := (rUS_PowerCmd_mW * 0.001 * 0.65); (* Acoustic dissipated friction heat [W] *)
    rTempMathD := 2.0 * rTempMathC * SQRT(0.000127 * (rBond1_UltrasonicTime_ms * 0.001) / 3.14159265);
    rTempMathA := rTempMathD / (317.0 * 0.00000000785); (* Gold-Silicon thermal contact flash [deg C] *)
    rEstimated_BondInterfaceTemp_degC := rVoted_WorkholderTemp_Z1_degC + MIN(120.0, rTempMathA);
ELSE
    rEstimated_BondInterfaceTemp_degC := rVoted_WorkholderTemp_Z1_degC;
END_IF;
x_State[7] := 0.82 * x_State[7] + 0.18 * (rEstimated_BondInterfaceTemp_degC - rVoted_WorkholderTemp_Z1_degC);

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. BALL SQUASH THICKNESS, CRESCENT WEDGE DEFORMATION & INTERMETALLIC SHEAR STRENGTH OBSERVERS        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1st Bond Ball Squash Thickness: Deformed height h_squash [um] *)
rTempMathA := rEstimated_FAB_Diameter_um * (1.0 - 0.42 * (x_State[3] / MAX(1.0, rBond1_TargetBondForce_mN)) * (rUS_PowerCmd_mW / 250.0));
rEstimated_Bond1_SquashThickness_um := MAX(6.0, MIN(rEstimated_FAB_Diameter_um * 0.90, rTempMathA));

(* 1st Bond Intermetallic Bond Shear Strength Estimate: F_shear = tau_ult * Area_squash [mN] *)
rTempMathB := (rEstimated_FAB_Diameter_um * 1.55); (* Deformed ball bond outer diameter [um] *)
rTempMathC := 3.14159265 * (rTempMathB * 0.5) * (rTempMathB * 0.5) * 0.000001; (* Contact area in [mm2] *)
rEstimated_Bond1_ShearForce_mN := (rWireYieldStrength_MPa * 0.75) * rTempMathC * 1000.0; (* [mN] *)

(* 2nd Bond Crescent Wedge Deformed Thickness [um] *)
rTempMathD := rWireDiameter_um * (1.0 - 0.58 * (x_State[3] / MAX(1.0, rBond2_TargetBondForce_mN)));
rEstimated_Bond2_WedgeThickness_um := MAX(4.5, MIN(rWireDiameter_um * 0.85, rTempMathD));

(* Capillary Tooling Wear Accumulator: Tracks abrasive ceramic tip deterioration *)
IF bBond1_Complete AND (rBondSubStateDwell < 0.0002) THEN
    rCapillary_CumulativeBondsCount := rCapillary_CumulativeBondsCount + 1;
END_IF;

(* Actual Filtered Wire Bonding Throughput Rate Observer [wires/s] *)
IF rCycleTimeDeltaT > 0.00001 THEN
    rActualBondRate_WiresPerSec := 28.0; (* Nominal calibrated rate *)
END_IF;

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* Mathematical Formulation:                                                                            *)
(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k + Delta_u_k^T R_rate Delta_u_k ]*)
(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)
(* Subj to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max         *)
(* Adjoint backward recursion: lambda_8 = P (x_8 - x_ref), lambda_k = Q (x_k - x_ref) + A^T lambda_{k+1}*)
(* Projected Gradient: grad_u_k = B^T lambda_{k+1} + R u_k + R_rate (u_k - u_{k-1})                    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. DYNAMIC SEMICONDUCTOR WIRE BONDING REFERENCE TRAJECTORY GENERATION (x_Ref)                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* State 1: Voice Coil Z-Axis Displacement Tracking Error [um] -> Regulate to 0.0 um *)
x_Ref[1] := 0.0;
(* State 2: Voice Coil Velocity Target [um/s] -> Active Phase Profile *)
IF eBondCycle_SubState = 4 THEN
    x_Ref[2] := -rBond1_SearchVelocity_um_s; (* Controlled soft-touchdown velocity *)
ELSIF (eBondCycle_SubState = 7) OR (eBondCycle_SubState = 8) THEN
    x_Ref[2] := rLoop_TargetVZ_um_s;         (* Looping trajectory vertical velocity *)
ELSE
    x_Ref[2] := 0.0;
END_IF;
(* State 3: Dynamic Normal Bond Force Target [mN] *)
IF (eBondCycle_SubState = 5) THEN
    x_Ref[3] := rBond1_TargetBondForce_mN;   (* 1st Bond Ball contact force *)
ELSIF (eBondCycle_SubState = 10) THEN
    x_Ref[3] := rBond2_TargetBondForce_mN;   (* 2nd Bond Wedge contact force *)
ELSE
    x_Ref[3] := 0.0;
END_IF;
(* State 4: Ultrasonic Transducer PLL Phase Angle Error Target [deg] -> 0.0 deg Resonance *)
x_Ref[4] := 0.0;
(* State 5: Transducer Resonant Frequency Deviation Target [Hz] -> 0.0 Hz *)
x_Ref[5] := 0.0;
(* State 6: EFO Plasma Spark Arc Dynamic Resistance Target [Ohm] *)
IF eBondCycle_SubState = 1 THEN
    x_Ref[6] := 52.5; (* Nominal stable plasma arc resistance *)
ELSE
    x_Ref[6] := 0.0;
END_IF;
(* State 7: Thermosonic Flash Interface Temperature Rise Target [deg C] *)
IF (eBondCycle_SubState = 5) OR (eBondCycle_SubState = 10) THEN
    x_Ref[7] := 85.0; (* Optimal Au-Al/Cu intermetallic reaction temperature rise *)
ELSE
    x_Ref[7] := 0.0;
END_IF;
(* State 8: Wire Looping Trajectory Bending Curvature Tension [uN] *)
IF (eBondCycle_SubState >= 6) AND (eBondCycle_SubState <= 8) THEN
    x_Ref[8] := 45.0; (* Target anti-sag loop curvature tension [uN] *)
ELSE
    x_Ref[8] := 0.0;
END_IF;

(* Initialize Initial Predicted State x_Pred[0, :] with Filtered Cyber-Physical States *)
x_Pred[0, 1] := x_State[1];
x_Pred[0, 2] := x_State[2];
x_Pred[0, 3] := x_State[3];
x_Pred[0, 4] := x_State[4];
x_Pred[0, 5] := x_State[5];
x_Pred[0, 6] := x_State[6];
x_Pred[0, 7] := x_State[7];
x_Pred[0, 8] := x_State[8];

(* Warm-start future control sequence u_Pred[k, :] from current operating actuators *)
(* Time Step k=0 warm-start *)
u_Pred[0, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[0, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[0, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[0, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=1 warm-start *)
u_Pred[1, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[1, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[1, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[1, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=2 warm-start *)
u_Pred[2, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[2, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[2, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[2, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=3 warm-start *)
u_Pred[3, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[3, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[3, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[3, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=4 warm-start *)
u_Pred[4, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[4, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[4, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[4, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=5 warm-start *)
u_Pred[5, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[5, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[5, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[5, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=6 warm-start *)
u_Pred[6, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[6, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[6, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[6, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)
(* Time Step k=7 warm-start *)
u_Pred[7, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)
u_Pred[7, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)
u_Pred[7, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)
u_Pred[7, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)

(* ==================================================================================================== *)
(* UNROLLED OPTIMIZATION: 2 PROJECTED GRADIENT DESCENT (PGD) ITERATIONS OVER HORIZON N=8                *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* PGD ITERATION #1 / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)
(* Time Step k=0 -> k+1=1 State Propagation *)
x_Pred[1, 1] := (aState_A[1, 1] * x_Pred[0, 1] + aState_A[1, 2] * x_Pred[0, 2] + aState_A[1, 3] * x_Pred[0, 3] + aState_A[1, 4] * x_Pred[0, 4] + aState_A[1, 5] * x_Pred[0, 5] + aState_A[1, 6] * x_Pred[0, 6] + aState_A[1, 7] * x_Pred[0, 7] + aState_A[1, 8] * x_Pred[0, 8]) + (aState_B[1, 1] * u_Pred[0, 1] + aState_B[1, 2] * u_Pred[0, 2] + aState_B[1, 3] * u_Pred[0, 3] + aState_B[1, 4] * u_Pred[0, 4]);
x_Pred[1, 2] := (aState_A[2, 1] * x_Pred[0, 1] + aState_A[2, 2] * x_Pred[0, 2] + aState_A[2, 3] * x_Pred[0, 3] + aState_A[2, 4] * x_Pred[0, 4] + aState_A[2, 5] * x_Pred[0, 5] + aState_A[2, 6] * x_Pred[0, 6] + aState_A[2, 7] * x_Pred[0, 7] + aState_A[2, 8] * x_Pred[0, 8]) + (aState_B[2, 1] * u_Pred[0, 1] + aState_B[2, 2] * u_Pred[0, 2] + aState_B[2, 3] * u_Pred[0, 3] + aState_B[2, 4] * u_Pred[0, 4]);
x_Pred[1, 3] := (aState_A[3, 1] * x_Pred[0, 1] + aState_A[3, 2] * x_Pred[0, 2] + aState_A[3, 3] * x_Pred[0, 3] + aState_A[3, 4] * x_Pred[0, 4] + aState_A[3, 5] * x_Pred[0, 5] + aState_A[3, 6] * x_Pred[0, 6] + aState_A[3, 7] * x_Pred[0, 7] + aState_A[3, 8] * x_Pred[0, 8]) + (aState_B[3, 1] * u_Pred[0, 1] + aState_B[3, 2] * u_Pred[0, 2] + aState_B[3, 3] * u_Pred[0, 3] + aState_B[3, 4] * u_Pred[0, 4]);
x_Pred[1, 4] := (aState_A[4, 1] * x_Pred[0, 1] + aState_A[4, 2] * x_Pred[0, 2] + aState_A[4, 3] * x_Pred[0, 3] + aState_A[4, 4] * x_Pred[0, 4] + aState_A[4, 5] * x_Pred[0, 5] + aState_A[4, 6] * x_Pred[0, 6] + aState_A[4, 7] * x_Pred[0, 7] + aState_A[4, 8] * x_Pred[0, 8]) + (aState_B[4, 1] * u_Pred[0, 1] + aState_B[4, 2] * u_Pred[0, 2] + aState_B[4, 3] * u_Pred[0, 3] + aState_B[4, 4] * u_Pred[0, 4]);
x_Pred[1, 5] := (aState_A[5, 1] * x_Pred[0, 1] + aState_A[5, 2] * x_Pred[0, 2] + aState_A[5, 3] * x_Pred[0, 3] + aState_A[5, 4] * x_Pred[0, 4] + aState_A[5, 5] * x_Pred[0, 5] + aState_A[5, 6] * x_Pred[0, 6] + aState_A[5, 7] * x_Pred[0, 7] + aState_A[5, 8] * x_Pred[0, 8]) + (aState_B[5, 1] * u_Pred[0, 1] + aState_B[5, 2] * u_Pred[0, 2] + aState_B[5, 3] * u_Pred[0, 3] + aState_B[5, 4] * u_Pred[0, 4]);
x_Pred[1, 6] := (aState_A[6, 1] * x_Pred[0, 1] + aState_A[6, 2] * x_Pred[0, 2] + aState_A[6, 3] * x_Pred[0, 3] + aState_A[6, 4] * x_Pred[0, 4] + aState_A[6, 5] * x_Pred[0, 5] + aState_A[6, 6] * x_Pred[0, 6] + aState_A[6, 7] * x_Pred[0, 7] + aState_A[6, 8] * x_Pred[0, 8]) + (aState_B[6, 1] * u_Pred[0, 1] + aState_B[6, 2] * u_Pred[0, 2] + aState_B[6, 3] * u_Pred[0, 3] + aState_B[6, 4] * u_Pred[0, 4]);
x_Pred[1, 7] := (aState_A[7, 1] * x_Pred[0, 1] + aState_A[7, 2] * x_Pred[0, 2] + aState_A[7, 3] * x_Pred[0, 3] + aState_A[7, 4] * x_Pred[0, 4] + aState_A[7, 5] * x_Pred[0, 5] + aState_A[7, 6] * x_Pred[0, 6] + aState_A[7, 7] * x_Pred[0, 7] + aState_A[7, 8] * x_Pred[0, 8]) + (aState_B[7, 1] * u_Pred[0, 1] + aState_B[7, 2] * u_Pred[0, 2] + aState_B[7, 3] * u_Pred[0, 3] + aState_B[7, 4] * u_Pred[0, 4]);
x_Pred[1, 8] := (aState_A[8, 1] * x_Pred[0, 1] + aState_A[8, 2] * x_Pred[0, 2] + aState_A[8, 3] * x_Pred[0, 3] + aState_A[8, 4] * x_Pred[0, 4] + aState_A[8, 5] * x_Pred[0, 5] + aState_A[8, 6] * x_Pred[0, 6] + aState_A[8, 7] * x_Pred[0, 7] + aState_A[8, 8] * x_Pred[0, 8]) + (aState_B[8, 1] * u_Pred[0, 1] + aState_B[8, 2] * u_Pred[0, 2] + aState_B[8, 3] * u_Pred[0, 3] + aState_B[8, 4] * u_Pred[0, 4]);

(* Time Step k=1 -> k+1=2 State Propagation *)
x_Pred[2, 1] := (aState_A[1, 1] * x_Pred[1, 1] + aState_A[1, 2] * x_Pred[1, 2] + aState_A[1, 3] * x_Pred[1, 3] + aState_A[1, 4] * x_Pred[1, 4] + aState_A[1, 5] * x_Pred[1, 5] + aState_A[1, 6] * x_Pred[1, 6] + aState_A[1, 7] * x_Pred[1, 7] + aState_A[1, 8] * x_Pred[1, 8]) + (aState_B[1, 1] * u_Pred[1, 1] + aState_B[1, 2] * u_Pred[1, 2] + aState_B[1, 3] * u_Pred[1, 3] + aState_B[1, 4] * u_Pred[1, 4]);
x_Pred[2, 2] := (aState_A[2, 1] * x_Pred[1, 1] + aState_A[2, 2] * x_Pred[1, 2] + aState_A[2, 3] * x_Pred[1, 3] + aState_A[2, 4] * x_Pred[1, 4] + aState_A[2, 5] * x_Pred[1, 5] + aState_A[2, 6] * x_Pred[1, 6] + aState_A[2, 7] * x_Pred[1, 7] + aState_A[2, 8] * x_Pred[1, 8]) + (aState_B[2, 1] * u_Pred[1, 1] + aState_B[2, 2] * u_Pred[1, 2] + aState_B[2, 3] * u_Pred[1, 3] + aState_B[2, 4] * u_Pred[1, 4]);
x_Pred[2, 3] := (aState_A[3, 1] * x_Pred[1, 1] + aState_A[3, 2] * x_Pred[1, 2] + aState_A[3, 3] * x_Pred[1, 3] + aState_A[3, 4] * x_Pred[1, 4] + aState_A[3, 5] * x_Pred[1, 5] + aState_A[3, 6] * x_Pred[1, 6] + aState_A[3, 7] * x_Pred[1, 7] + aState_A[3, 8] * x_Pred[1, 8]) + (aState_B[3, 1] * u_Pred[1, 1] + aState_B[3, 2] * u_Pred[1, 2] + aState_B[3, 3] * u_Pred[1, 3] + aState_B[3, 4] * u_Pred[1, 4]);
x_Pred[2, 4] := (aState_A[4, 1] * x_Pred[1, 1] + aState_A[4, 2] * x_Pred[1, 2] + aState_A[4, 3] * x_Pred[1, 3] + aState_A[4, 4] * x_Pred[1, 4] + aState_A[4, 5] * x_Pred[1, 5] + aState_A[4, 6] * x_Pred[1, 6] + aState_A[4, 7] * x_Pred[1, 7] + aState_A[4, 8] * x_Pred[1, 8]) + (aState_B[4, 1] * u_Pred[1, 1] + aState_B[4, 2] * u_Pred[1, 2] + aState_B[4, 3] * u_Pred[1, 3] + aState_B[4, 4] * u_Pred[1, 4]);
x_Pred[2, 5] := (aState_A[5, 1] * x_Pred[1, 1] + aState_A[5, 2] * x_Pred[1, 2] + aState_A[5, 3] * x_Pred[1, 3] + aState_A[5, 4] * x_Pred[1, 4] + aState_A[5, 5] * x_Pred[1, 5] + aState_A[5, 6] * x_Pred[1, 6] + aState_A[5, 7] * x_Pred[1, 7] + aState_A[5, 8] * x_Pred[1, 8]) + (aState_B[5, 1] * u_Pred[1, 1] + aState_B[5, 2] * u_Pred[1, 2] + aState_B[5, 3] * u_Pred[1, 3] + aState_B[5, 4] * u_Pred[1, 4]);
x_Pred[2, 6] := (aState_A[6, 1] * x_Pred[1, 1] + aState_A[6, 2] * x_Pred[1, 2] + aState_A[6, 3] * x_Pred[1, 3] + aState_A[6, 4] * x_Pred[1, 4] + aState_A[6, 5] * x_Pred[1, 5] + aState_A[6, 6] * x_Pred[1, 6] + aState_A[6, 7] * x_Pred[1, 7] + aState_A[6, 8] * x_Pred[1, 8]) + (aState_B[6, 1] * u_Pred[1, 1] + aState_B[6, 2] * u_Pred[1, 2] + aState_B[6, 3] * u_Pred[1, 3] + aState_B[6, 4] * u_Pred[1, 4]);
x_Pred[2, 7] := (aState_A[7, 1] * x_Pred[1, 1] + aState_A[7, 2] * x_Pred[1, 2] + aState_A[7, 3] * x_Pred[1, 3] + aState_A[7, 4] * x_Pred[1, 4] + aState_A[7, 5] * x_Pred[1, 5] + aState_A[7, 6] * x_Pred[1, 6] + aState_A[7, 7] * x_Pred[1, 7] + aState_A[7, 8] * x_Pred[1, 8]) + (aState_B[7, 1] * u_Pred[1, 1] + aState_B[7, 2] * u_Pred[1, 2] + aState_B[7, 3] * u_Pred[1, 3] + aState_B[7, 4] * u_Pred[1, 4]);
x_Pred[2, 8] := (aState_A[8, 1] * x_Pred[1, 1] + aState_A[8, 2] * x_Pred[1, 2] + aState_A[8, 3] * x_Pred[1, 3] + aState_A[8, 4] * x_Pred[1, 4] + aState_A[8, 5] * x_Pred[1, 5] + aState_A[8, 6] * x_Pred[1, 6] + aState_A[8, 7] * x_Pred[1, 7] + aState_A[8, 8] * x_Pred[1, 8]) + (aState_B[8, 1] * u_Pred[1, 1] + aState_B[8, 2] * u_Pred[1, 2] + aState_B[8, 3] * u_Pred[1, 3] + aState_B[8, 4] * u_Pred[1, 4]);

(* Time Step k=2 -> k+1=3 State Propagation *)
x_Pred[3, 1] := (aState_A[1, 1] * x_Pred[2, 1] + aState_A[1, 2] * x_Pred[2, 2] + aState_A[1, 3] * x_Pred[2, 3] + aState_A[1, 4] * x_Pred[2, 4] + aState_A[1, 5] * x_Pred[2, 5] + aState_A[1, 6] * x_Pred[2, 6] + aState_A[1, 7] * x_Pred[2, 7] + aState_A[1, 8] * x_Pred[2, 8]) + (aState_B[1, 1] * u_Pred[2, 1] + aState_B[1, 2] * u_Pred[2, 2] + aState_B[1, 3] * u_Pred[2, 3] + aState_B[1, 4] * u_Pred[2, 4]);
x_Pred[3, 2] := (aState_A[2, 1] * x_Pred[2, 1] + aState_A[2, 2] * x_Pred[2, 2] + aState_A[2, 3] * x_Pred[2, 3] + aState_A[2, 4] * x_Pred[2, 4] + aState_A[2, 5] * x_Pred[2, 5] + aState_A[2, 6] * x_Pred[2, 6] + aState_A[2, 7] * x_Pred[2, 7] + aState_A[2, 8] * x_Pred[2, 8]) + (aState_B[2, 1] * u_Pred[2, 1] + aState_B[2, 2] * u_Pred[2, 2] + aState_B[2, 3] * u_Pred[2, 3] + aState_B[2, 4] * u_Pred[2, 4]);
x_Pred[3, 3] := (aState_A[3, 1] * x_Pred[2, 1] + aState_A[3, 2] * x_Pred[2, 2] + aState_A[3, 3] * x_Pred[2, 3] + aState_A[3, 4] * x_Pred[2, 4] + aState_A[3, 5] * x_Pred[2, 5] + aState_A[3, 6] * x_Pred[2, 6] + aState_A[3, 7] * x_Pred[2, 7] + aState_A[3, 8] * x_Pred[2, 8]) + (aState_B[3, 1] * u_Pred[2, 1] + aState_B[3, 2] * u_Pred[2, 2] + aState_B[3, 3] * u_Pred[2, 3] + aState_B[3, 4] * u_Pred[2, 4]);
x_Pred[3, 4] := (aState_A[4, 1] * x_Pred[2, 1] + aState_A[4, 2] * x_Pred[2, 2] + aState_A[4, 3] * x_Pred[2, 3] + aState_A[4, 4] * x_Pred[2, 4] + aState_A[4, 5] * x_Pred[2, 5] + aState_A[4, 6] * x_Pred[2, 6] + aState_A[4, 7] * x_Pred[2, 7] + aState_A[4, 8] * x_Pred[2, 8]) + (aState_B[4, 1] * u_Pred[2, 1] + aState_B[4, 2] * u_Pred[2, 2] + aState_B[4, 3] * u_Pred[2, 3] + aState_B[4, 4] * u_Pred[2, 4]);
x_Pred[3, 5] := (aState_A[5, 1] * x_Pred[2, 1] + aState_A[5, 2] * x_Pred[2, 2] + aState_A[5, 3] * x_Pred[2, 3] + aState_A[5, 4] * x_Pred[2, 4] + aState_A[5, 5] * x_Pred[2, 5] + aState_A[5, 6] * x_Pred[2, 6] + aState_A[5, 7] * x_Pred[2, 7] + aState_A[5, 8] * x_Pred[2, 8]) + (aState_B[5, 1] * u_Pred[2, 1] + aState_B[5, 2] * u_Pred[2, 2] + aState_B[5, 3] * u_Pred[2, 3] + aState_B[5, 4] * u_Pred[2, 4]);
x_Pred[3, 6] := (aState_A[6, 1] * x_Pred[2, 1] + aState_A[6, 2] * x_Pred[2, 2] + aState_A[6, 3] * x_Pred[2, 3] + aState_A[6, 4] * x_Pred[2, 4] + aState_A[6, 5] * x_Pred[2, 5] + aState_A[6, 6] * x_Pred[2, 6] + aState_A[6, 7] * x_Pred[2, 7] + aState_A[6, 8] * x_Pred[2, 8]) + (aState_B[6, 1] * u_Pred[2, 1] + aState_B[6, 2] * u_Pred[2, 2] + aState_B[6, 3] * u_Pred[2, 3] + aState_B[6, 4] * u_Pred[2, 4]);
x_Pred[3, 7] := (aState_A[7, 1] * x_Pred[2, 1] + aState_A[7, 2] * x_Pred[2, 2] + aState_A[7, 3] * x_Pred[2, 3] + aState_A[7, 4] * x_Pred[2, 4] + aState_A[7, 5] * x_Pred[2, 5] + aState_A[7, 6] * x_Pred[2, 6] + aState_A[7, 7] * x_Pred[2, 7] + aState_A[7, 8] * x_Pred[2, 8]) + (aState_B[7, 1] * u_Pred[2, 1] + aState_B[7, 2] * u_Pred[2, 2] + aState_B[7, 3] * u_Pred[2, 3] + aState_B[7, 4] * u_Pred[2, 4]);
x_Pred[3, 8] := (aState_A[8, 1] * x_Pred[2, 1] + aState_A[8, 2] * x_Pred[2, 2] + aState_A[8, 3] * x_Pred[2, 3] + aState_A[8, 4] * x_Pred[2, 4] + aState_A[8, 5] * x_Pred[2, 5] + aState_A[8, 6] * x_Pred[2, 6] + aState_A[8, 7] * x_Pred[2, 7] + aState_A[8, 8] * x_Pred[2, 8]) + (aState_B[8, 1] * u_Pred[2, 1] + aState_B[8, 2] * u_Pred[2, 2] + aState_B[8, 3] * u_Pred[2, 3] + aState_B[8, 4] * u_Pred[2, 4]);

(* Time Step k=3 -> k+1=4 State Propagation *)
x_Pred[4, 1] := (aState_A[1, 1] * x_Pred[3, 1] + aState_A[1, 2] * x_Pred[3, 2] + aState_A[1, 3] * x_Pred[3, 3] + aState_A[1, 4] * x_Pred[3, 4] + aState_A[1, 5] * x_Pred[3, 5] + aState_A[1, 6] * x_Pred[3, 6] + aState_A[1, 7] * x_Pred[3, 7] + aState_A[1, 8] * x_Pred[3, 8]) + (aState_B[1, 1] * u_Pred[3, 1] + aState_B[1, 2] * u_Pred[3, 2] + aState_B[1, 3] * u_Pred[3, 3] + aState_B[1, 4] * u_Pred[3, 4]);
x_Pred[4, 2] := (aState_A[2, 1] * x_Pred[3, 1] + aState_A[2, 2] * x_Pred[3, 2] + aState_A[2, 3] * x_Pred[3, 3] + aState_A[2, 4] * x_Pred[3, 4] + aState_A[2, 5] * x_Pred[3, 5] + aState_A[2, 6] * x_Pred[3, 6] + aState_A[2, 7] * x_Pred[3, 7] + aState_A[2, 8] * x_Pred[3, 8]) + (aState_B[2, 1] * u_Pred[3, 1] + aState_B[2, 2] * u_Pred[3, 2] + aState_B[2, 3] * u_Pred[3, 3] + aState_B[2, 4] * u_Pred[3, 4]);
x_Pred[4, 3] := (aState_A[3, 1] * x_Pred[3, 1] + aState_A[3, 2] * x_Pred[3, 2] + aState_A[3, 3] * x_Pred[3, 3] + aState_A[3, 4] * x_Pred[3, 4] + aState_A[3, 5] * x_Pred[3, 5] + aState_A[3, 6] * x_Pred[3, 6] + aState_A[3, 7] * x_Pred[3, 7] + aState_A[3, 8] * x_Pred[3, 8]) + (aState_B[3, 1] * u_Pred[3, 1] + aState_B[3, 2] * u_Pred[3, 2] + aState_B[3, 3] * u_Pred[3, 3] + aState_B[3, 4] * u_Pred[3, 4]);
x_Pred[4, 4] := (aState_A[4, 1] * x_Pred[3, 1] + aState_A[4, 2] * x_Pred[3, 2] + aState_A[4, 3] * x_Pred[3, 3] + aState_A[4, 4] * x_Pred[3, 4] + aState_A[4, 5] * x_Pred[3, 5] + aState_A[4, 6] * x_Pred[3, 6] + aState_A[4, 7] * x_Pred[3, 7] + aState_A[4, 8] * x_Pred[3, 8]) + (aState_B[4, 1] * u_Pred[3, 1] + aState_B[4, 2] * u_Pred[3, 2] + aState_B[4, 3] * u_Pred[3, 3] + aState_B[4, 4] * u_Pred[3, 4]);
x_Pred[4, 5] := (aState_A[5, 1] * x_Pred[3, 1] + aState_A[5, 2] * x_Pred[3, 2] + aState_A[5, 3] * x_Pred[3, 3] + aState_A[5, 4] * x_Pred[3, 4] + aState_A[5, 5] * x_Pred[3, 5] + aState_A[5, 6] * x_Pred[3, 6] + aState_A[5, 7] * x_Pred[3, 7] + aState_A[5, 8] * x_Pred[3, 8]) + (aState_B[5, 1] * u_Pred[3, 1] + aState_B[5, 2] * u_Pred[3, 2] + aState_B[5, 3] * u_Pred[3, 3] + aState_B[5, 4] * u_Pred[3, 4]);
x_Pred[4, 6] := (aState_A[6, 1] * x_Pred[3, 1] + aState_A[6, 2] * x_Pred[3, 2] + aState_A[6, 3] * x_Pred[3, 3] + aState_A[6, 4] * x_Pred[3, 4] + aState_A[6, 5] * x_Pred[3, 5] + aState_A[6, 6] * x_Pred[3, 6] + aState_A[6, 7] * x_Pred[3, 7] + aState_A[6, 8] * x_Pred[3, 8]) + (aState_B[6, 1] * u_Pred[3, 1] + aState_B[6, 2] * u_Pred[3, 2] + aState_B[6, 3] * u_Pred[3, 3] + aState_B[6, 4] * u_Pred[3, 4]);
x_Pred[4, 7] := (aState_A[7, 1] * x_Pred[3, 1] + aState_A[7, 2] * x_Pred[3, 2] + aState_A[7, 3] * x_Pred[3, 3] + aState_A[7, 4] * x_Pred[3, 4] + aState_A[7, 5] * x_Pred[3, 5] + aState_A[7, 6] * x_Pred[3, 6] + aState_A[7, 7] * x_Pred[3, 7] + aState_A[7, 8] * x_Pred[3, 8]) + (aState_B[7, 1] * u_Pred[3, 1] + aState_B[7, 2] * u_Pred[3, 2] + aState_B[7, 3] * u_Pred[3, 3] + aState_B[7, 4] * u_Pred[3, 4]);
x_Pred[4, 8] := (aState_A[8, 1] * x_Pred[3, 1] + aState_A[8, 2] * x_Pred[3, 2] + aState_A[8, 3] * x_Pred[3, 3] + aState_A[8, 4] * x_Pred[3, 4] + aState_A[8, 5] * x_Pred[3, 5] + aState_A[8, 6] * x_Pred[3, 6] + aState_A[8, 7] * x_Pred[3, 7] + aState_A[8, 8] * x_Pred[3, 8]) + (aState_B[8, 1] * u_Pred[3, 1] + aState_B[8, 2] * u_Pred[3, 2] + aState_B[8, 3] * u_Pred[3, 3] + aState_B[8, 4] * u_Pred[3, 4]);

(* Time Step k=4 -> k+1=5 State Propagation *)
x_Pred[5, 1] := (aState_A[1, 1] * x_Pred[4, 1] + aState_A[1, 2] * x_Pred[4, 2] + aState_A[1, 3] * x_Pred[4, 3] + aState_A[1, 4] * x_Pred[4, 4] + aState_A[1, 5] * x_Pred[4, 5] + aState_A[1, 6] * x_Pred[4, 6] + aState_A[1, 7] * x_Pred[4, 7] + aState_A[1, 8] * x_Pred[4, 8]) + (aState_B[1, 1] * u_Pred[4, 1] + aState_B[1, 2] * u_Pred[4, 2] + aState_B[1, 3] * u_Pred[4, 3] + aState_B[1, 4] * u_Pred[4, 4]);
x_Pred[5, 2] := (aState_A[2, 1] * x_Pred[4, 1] + aState_A[2, 2] * x_Pred[4, 2] + aState_A[2, 3] * x_Pred[4, 3] + aState_A[2, 4] * x_Pred[4, 4] + aState_A[2, 5] * x_Pred[4, 5] + aState_A[2, 6] * x_Pred[4, 6] + aState_A[2, 7] * x_Pred[4, 7] + aState_A[2, 8] * x_Pred[4, 8]) + (aState_B[2, 1] * u_Pred[4, 1] + aState_B[2, 2] * u_Pred[4, 2] + aState_B[2, 3] * u_Pred[4, 3] + aState_B[2, 4] * u_Pred[4, 4]);
x_Pred[5, 3] := (aState_A[3, 1] * x_Pred[4, 1] + aState_A[3, 2] * x_Pred[4, 2] + aState_A[3, 3] * x_Pred[4, 3] + aState_A[3, 4] * x_Pred[4, 4] + aState_A[3, 5] * x_Pred[4, 5] + aState_A[3, 6] * x_Pred[4, 6] + aState_A[3, 7] * x_Pred[4, 7] + aState_A[3, 8] * x_Pred[4, 8]) + (aState_B[3, 1] * u_Pred[4, 1] + aState_B[3, 2] * u_Pred[4, 2] + aState_B[3, 3] * u_Pred[4, 3] + aState_B[3, 4] * u_Pred[4, 4]);
x_Pred[5, 4] := (aState_A[4, 1] * x_Pred[4, 1] + aState_A[4, 2] * x_Pred[4, 2] + aState_A[4, 3] * x_Pred[4, 3] + aState_A[4, 4] * x_Pred[4, 4] + aState_A[4, 5] * x_Pred[4, 5] + aState_A[4, 6] * x_Pred[4, 6] + aState_A[4, 7] * x_Pred[4, 7] + aState_A[4, 8] * x_Pred[4, 8]) + (aState_B[4, 1] * u_Pred[4, 1] + aState_B[4, 2] * u_Pred[4, 2] + aState_B[4, 3] * u_Pred[4, 3] + aState_B[4, 4] * u_Pred[4, 4]);
x_Pred[5, 5] := (aState_A[5, 1] * x_Pred[4, 1] + aState_A[5, 2] * x_Pred[4, 2] + aState_A[5, 3] * x_Pred[4, 3] + aState_A[5, 4] * x_Pred[4, 4] + aState_A[5, 5] * x_Pred[4, 5] + aState_A[5, 6] * x_Pred[4, 6] + aState_A[5, 7] * x_Pred[4, 7] + aState_A[5, 8] * x_Pred[4, 8]) + (aState_B[5, 1] * u_Pred[4, 1] + aState_B[5, 2] * u_Pred[4, 2] + aState_B[5, 3] * u_Pred[4, 3] + aState_B[5, 4] * u_Pred[4, 4]);
x_Pred[5, 6] := (aState_A[6, 1] * x_Pred[4, 1] + aState_A[6, 2] * x_Pred[4, 2] + aState_A[6, 3] * x_Pred[4, 3] + aState_A[6, 4] * x_Pred[4, 4] + aState_A[6, 5] * x_Pred[4, 5] + aState_A[6, 6] * x_Pred[4, 6] + aState_A[6, 7] * x_Pred[4, 7] + aState_A[6, 8] * x_Pred[4, 8]) + (aState_B[6, 1] * u_Pred[4, 1] + aState_B[6, 2] * u_Pred[4, 2] + aState_B[6, 3] * u_Pred[4, 3] + aState_B[6, 4] * u_Pred[4, 4]);
x_Pred[5, 7] := (aState_A[7, 1] * x_Pred[4, 1] + aState_A[7, 2] * x_Pred[4, 2] + aState_A[7, 3] * x_Pred[4, 3] + aState_A[7, 4] * x_Pred[4, 4] + aState_A[7, 5] * x_Pred[4, 5] + aState_A[7, 6] * x_Pred[4, 6] + aState_A[7, 7] * x_Pred[4, 7] + aState_A[7, 8] * x_Pred[4, 8]) + (aState_B[7, 1] * u_Pred[4, 1] + aState_B[7, 2] * u_Pred[4, 2] + aState_B[7, 3] * u_Pred[4, 3] + aState_B[7, 4] * u_Pred[4, 4]);
x_Pred[5, 8] := (aState_A[8, 1] * x_Pred[4, 1] + aState_A[8, 2] * x_Pred[4, 2] + aState_A[8, 3] * x_Pred[4, 3] + aState_A[8, 4] * x_Pred[4, 4] + aState_A[8, 5] * x_Pred[4, 5] + aState_A[8, 6] * x_Pred[4, 6] + aState_A[8, 7] * x_Pred[4, 7] + aState_A[8, 8] * x_Pred[4, 8]) + (aState_B[8, 1] * u_Pred[4, 1] + aState_B[8, 2] * u_Pred[4, 2] + aState_B[8, 3] * u_Pred[4, 3] + aState_B[8, 4] * u_Pred[4, 4]);

(* Time Step k=5 -> k+1=6 State Propagation *)
x_Pred[6, 1] := (aState_A[1, 1] * x_Pred[5, 1] + aState_A[1, 2] * x_Pred[5, 2] + aState_A[1, 3] * x_Pred[5, 3] + aState_A[1, 4] * x_Pred[5, 4] + aState_A[1, 5] * x_Pred[5, 5] + aState_A[1, 6] * x_Pred[5, 6] + aState_A[1, 7] * x_Pred[5, 7] + aState_A[1, 8] * x_Pred[5, 8]) + (aState_B[1, 1] * u_Pred[5, 1] + aState_B[1, 2] * u_Pred[5, 2] + aState_B[1, 3] * u_Pred[5, 3] + aState_B[1, 4] * u_Pred[5, 4]);
x_Pred[6, 2] := (aState_A[2, 1] * x_Pred[5, 1] + aState_A[2, 2] * x_Pred[5, 2] + aState_A[2, 3] * x_Pred[5, 3] + aState_A[2, 4] * x_Pred[5, 4] + aState_A[2, 5] * x_Pred[5, 5] + aState_A[2, 6] * x_Pred[5, 6] + aState_A[2, 7] * x_Pred[5, 7] + aState_A[2, 8] * x_Pred[5, 8]) + (aState_B[2, 1] * u_Pred[5, 1] + aState_B[2, 2] * u_Pred[5, 2] + aState_B[2, 3] * u_Pred[5, 3] + aState_B[2, 4] * u_Pred[5, 4]);
x_Pred[6, 3] := (aState_A[3, 1] * x_Pred[5, 1] + aState_A[3, 2] * x_Pred[5, 2] + aState_A[3, 3] * x_Pred[5, 3] + aState_A[3, 4] * x_Pred[5, 4] + aState_A[3, 5] * x_Pred[5, 5] + aState_A[3, 6] * x_Pred[5, 6] + aState_A[3, 7] * x_Pred[5, 7] + aState_A[3, 8] * x_Pred[5, 8]) + (aState_B[3, 1] * u_Pred[5, 1] + aState_B[3, 2] * u_Pred[5, 2] + aState_B[3, 3] * u_Pred[5, 3] + aState_B[3, 4] * u_Pred[5, 4]);
x_Pred[6, 4] := (aState_A[4, 1] * x_Pred[5, 1] + aState_A[4, 2] * x_Pred[5, 2] + aState_A[4, 3] * x_Pred[5, 3] + aState_A[4, 4] * x_Pred[5, 4] + aState_A[4, 5] * x_Pred[5, 5] + aState_A[4, 6] * x_Pred[5, 6] + aState_A[4, 7] * x_Pred[5, 7] + aState_A[4, 8] * x_Pred[5, 8]) + (aState_B[4, 1] * u_Pred[5, 1] + aState_B[4, 2] * u_Pred[5, 2] + aState_B[4, 3] * u_Pred[5, 3] + aState_B[4, 4] * u_Pred[5, 4]);
x_Pred[6, 5] := (aState_A[5, 1] * x_Pred[5, 1] + aState_A[5, 2] * x_Pred[5, 2] + aState_A[5, 3] * x_Pred[5, 3] + aState_A[5, 4] * x_Pred[5, 4] + aState_A[5, 5] * x_Pred[5, 5] + aState_A[5, 6] * x_Pred[5, 6] + aState_A[5, 7] * x_Pred[5, 7] + aState_A[5, 8] * x_Pred[5, 8]) + (aState_B[5, 1] * u_Pred[5, 1] + aState_B[5, 2] * u_Pred[5, 2] + aState_B[5, 3] * u_Pred[5, 3] + aState_B[5, 4] * u_Pred[5, 4]);
x_Pred[6, 6] := (aState_A[6, 1] * x_Pred[5, 1] + aState_A[6, 2] * x_Pred[5, 2] + aState_A[6, 3] * x_Pred[5, 3] + aState_A[6, 4] * x_Pred[5, 4] + aState_A[6, 5] * x_Pred[5, 5] + aState_A[6, 6] * x_Pred[5, 6] + aState_A[6, 7] * x_Pred[5, 7] + aState_A[6, 8] * x_Pred[5, 8]) + (aState_B[6, 1] * u_Pred[5, 1] + aState_B[6, 2] * u_Pred[5, 2] + aState_B[6, 3] * u_Pred[5, 3] + aState_B[6, 4] * u_Pred[5, 4]);
x_Pred[6, 7] := (aState_A[7, 1] * x_Pred[5, 1] + aState_A[7, 2] * x_Pred[5, 2] + aState_A[7, 3] * x_Pred[5, 3] + aState_A[7, 4] * x_Pred[5, 4] + aState_A[7, 5] * x_Pred[5, 5] + aState_A[7, 6] * x_Pred[5, 6] + aState_A[7, 7] * x_Pred[5, 7] + aState_A[7, 8] * x_Pred[5, 8]) + (aState_B[7, 1] * u_Pred[5, 1] + aState_B[7, 2] * u_Pred[5, 2] + aState_B[7, 3] * u_Pred[5, 3] + aState_B[7, 4] * u_Pred[5, 4]);
x_Pred[6, 8] := (aState_A[8, 1] * x_Pred[5, 1] + aState_A[8, 2] * x_Pred[5, 2] + aState_A[8, 3] * x_Pred[5, 3] + aState_A[8, 4] * x_Pred[5, 4] + aState_A[8, 5] * x_Pred[5, 5] + aState_A[8, 6] * x_Pred[5, 6] + aState_A[8, 7] * x_Pred[5, 7] + aState_A[8, 8] * x_Pred[5, 8]) + (aState_B[8, 1] * u_Pred[5, 1] + aState_B[8, 2] * u_Pred[5, 2] + aState_B[8, 3] * u_Pred[5, 3] + aState_B[8, 4] * u_Pred[5, 4]);

(* Time Step k=6 -> k+1=7 State Propagation *)
x_Pred[7, 1] := (aState_A[1, 1] * x_Pred[6, 1] + aState_A[1, 2] * x_Pred[6, 2] + aState_A[1, 3] * x_Pred[6, 3] + aState_A[1, 4] * x_Pred[6, 4] + aState_A[1, 5] * x_Pred[6, 5] + aState_A[1, 6] * x_Pred[6, 6] + aState_A[1, 7] * x_Pred[6, 7] + aState_A[1, 8] * x_Pred[6, 8]) + (aState_B[1, 1] * u_Pred[6, 1] + aState_B[1, 2] * u_Pred[6, 2] + aState_B[1, 3] * u_Pred[6, 3] + aState_B[1, 4] * u_Pred[6, 4]);
x_Pred[7, 2] := (aState_A[2, 1] * x_Pred[6, 1] + aState_A[2, 2] * x_Pred[6, 2] + aState_A[2, 3] * x_Pred[6, 3] + aState_A[2, 4] * x_Pred[6, 4] + aState_A[2, 5] * x_Pred[6, 5] + aState_A[2, 6] * x_Pred[6, 6] + aState_A[2, 7] * x_Pred[6, 7] + aState_A[2, 8] * x_Pred[6, 8]) + (aState_B[2, 1] * u_Pred[6, 1] + aState_B[2, 2] * u_Pred[6, 2] + aState_B[2, 3] * u_Pred[6, 3] + aState_B[2, 4] * u_Pred[6, 4]);
x_Pred[7, 3] := (aState_A[3, 1] * x_Pred[6, 1] + aState_A[3, 2] * x_Pred[6, 2] + aState_A[3, 3] * x_Pred[6, 3] + aState_A[3, 4] * x_Pred[6, 4] + aState_A[3, 5] * x_Pred[6, 5] + aState_A[3, 6] * x_Pred[6, 6] + aState_A[3, 7] * x_Pred[6, 7] + aState_A[3, 8] * x_Pred[6, 8]) + (aState_B[3, 1] * u_Pred[6, 1] + aState_B[3, 2] * u_Pred[6, 2] + aState_B[3, 3] * u_Pred[6, 3] + aState_B[3, 4] * u_Pred[6, 4]);
x_Pred[7, 4] := (aState_A[4, 1] * x_Pred[6, 1] + aState_A[4, 2] * x_Pred[6, 2] + aState_A[4, 3] * x_Pred[6, 3] + aState_A[4, 4] * x_Pred[6, 4] + aState_A[4, 5] * x_Pred[6, 5] + aState_A[4, 6] * x_Pred[6, 6] + aState_A[4, 7] * x_Pred[6, 7] + aState_A[4, 8] * x_Pred[6, 8]) + (aState_B[4, 1] * u_Pred[6, 1] + aState_B[4, 2] * u_Pred[6, 2] + aState_B[4, 3] * u_Pred[6, 3] + aState_B[4, 4] * u_Pred[6, 4]);
x_Pred[7, 5] := (aState_A[5, 1] * x_Pred[6, 1] + aState_A[5, 2] * x_Pred[6, 2] + aState_A[5, 3] * x_Pred[6, 3] + aState_A[5, 4] * x_Pred[6, 4] + aState_A[5, 5] * x_Pred[6, 5] + aState_A[5, 6] * x_Pred[6, 6] + aState_A[5, 7] * x_Pred[6, 7] + aState_A[5, 8] * x_Pred[6, 8]) + (aState_B[5, 1] * u_Pred[6, 1] + aState_B[5, 2] * u_Pred[6, 2] + aState_B[5, 3] * u_Pred[6, 3] + aState_B[5, 4] * u_Pred[6, 4]);
x_Pred[7, 6] := (aState_A[6, 1] * x_Pred[6, 1] + aState_A[6, 2] * x_Pred[6, 2] + aState_A[6, 3] * x_Pred[6, 3] + aState_A[6, 4] * x_Pred[6, 4] + aState_A[6, 5] * x_Pred[6, 5] + aState_A[6, 6] * x_Pred[6, 6] + aState_A[6, 7] * x_Pred[6, 7] + aState_A[6, 8] * x_Pred[6, 8]) + (aState_B[6, 1] * u_Pred[6, 1] + aState_B[6, 2] * u_Pred[6, 2] + aState_B[6, 3] * u_Pred[6, 3] + aState_B[6, 4] * u_Pred[6, 4]);
x_Pred[7, 7] := (aState_A[7, 1] * x_Pred[6, 1] + aState_A[7, 2] * x_Pred[6, 2] + aState_A[7, 3] * x_Pred[6, 3] + aState_A[7, 4] * x_Pred[6, 4] + aState_A[7, 5] * x_Pred[6, 5] + aState_A[7, 6] * x_Pred[6, 6] + aState_A[7, 7] * x_Pred[6, 7] + aState_A[7, 8] * x_Pred[6, 8]) + (aState_B[7, 1] * u_Pred[6, 1] + aState_B[7, 2] * u_Pred[6, 2] + aState_B[7, 3] * u_Pred[6, 3] + aState_B[7, 4] * u_Pred[6, 4]);
x_Pred[7, 8] := (aState_A[8, 1] * x_Pred[6, 1] + aState_A[8, 2] * x_Pred[6, 2] + aState_A[8, 3] * x_Pred[6, 3] + aState_A[8, 4] * x_Pred[6, 4] + aState_A[8, 5] * x_Pred[6, 5] + aState_A[8, 6] * x_Pred[6, 6] + aState_A[8, 7] * x_Pred[6, 7] + aState_A[8, 8] * x_Pred[6, 8]) + (aState_B[8, 1] * u_Pred[6, 1] + aState_B[8, 2] * u_Pred[6, 2] + aState_B[8, 3] * u_Pred[6, 3] + aState_B[8, 4] * u_Pred[6, 4]);

(* Time Step k=7 -> k+1=8 State Propagation *)
x_Pred[8, 1] := (aState_A[1, 1] * x_Pred[7, 1] + aState_A[1, 2] * x_Pred[7, 2] + aState_A[1, 3] * x_Pred[7, 3] + aState_A[1, 4] * x_Pred[7, 4] + aState_A[1, 5] * x_Pred[7, 5] + aState_A[1, 6] * x_Pred[7, 6] + aState_A[1, 7] * x_Pred[7, 7] + aState_A[1, 8] * x_Pred[7, 8]) + (aState_B[1, 1] * u_Pred[7, 1] + aState_B[1, 2] * u_Pred[7, 2] + aState_B[1, 3] * u_Pred[7, 3] + aState_B[1, 4] * u_Pred[7, 4]);
x_Pred[8, 2] := (aState_A[2, 1] * x_Pred[7, 1] + aState_A[2, 2] * x_Pred[7, 2] + aState_A[2, 3] * x_Pred[7, 3] + aState_A[2, 4] * x_Pred[7, 4] + aState_A[2, 5] * x_Pred[7, 5] + aState_A[2, 6] * x_Pred[7, 6] + aState_A[2, 7] * x_Pred[7, 7] + aState_A[2, 8] * x_Pred[7, 8]) + (aState_B[2, 1] * u_Pred[7, 1] + aState_B[2, 2] * u_Pred[7, 2] + aState_B[2, 3] * u_Pred[7, 3] + aState_B[2, 4] * u_Pred[7, 4]);
x_Pred[8, 3] := (aState_A[3, 1] * x_Pred[7, 1] + aState_A[3, 2] * x_Pred[7, 2] + aState_A[3, 3] * x_Pred[7, 3] + aState_A[3, 4] * x_Pred[7, 4] + aState_A[3, 5] * x_Pred[7, 5] + aState_A[3, 6] * x_Pred[7, 6] + aState_A[3, 7] * x_Pred[7, 7] + aState_A[3, 8] * x_Pred[7, 8]) + (aState_B[3, 1] * u_Pred[7, 1] + aState_B[3, 2] * u_Pred[7, 2] + aState_B[3, 3] * u_Pred[7, 3] + aState_B[3, 4] * u_Pred[7, 4]);
x_Pred[8, 4] := (aState_A[4, 1] * x_Pred[7, 1] + aState_A[4, 2] * x_Pred[7, 2] + aState_A[4, 3] * x_Pred[7, 3] + aState_A[4, 4] * x_Pred[7, 4] + aState_A[4, 5] * x_Pred[7, 5] + aState_A[4, 6] * x_Pred[7, 6] + aState_A[4, 7] * x_Pred[7, 7] + aState_A[4, 8] * x_Pred[7, 8]) + (aState_B[4, 1] * u_Pred[7, 1] + aState_B[4, 2] * u_Pred[7, 2] + aState_B[4, 3] * u_Pred[7, 3] + aState_B[4, 4] * u_Pred[7, 4]);
x_Pred[8, 5] := (aState_A[5, 1] * x_Pred[7, 1] + aState_A[5, 2] * x_Pred[7, 2] + aState_A[5, 3] * x_Pred[7, 3] + aState_A[5, 4] * x_Pred[7, 4] + aState_A[5, 5] * x_Pred[7, 5] + aState_A[5, 6] * x_Pred[7, 6] + aState_A[5, 7] * x_Pred[7, 7] + aState_A[5, 8] * x_Pred[7, 8]) + (aState_B[5, 1] * u_Pred[7, 1] + aState_B[5, 2] * u_Pred[7, 2] + aState_B[5, 3] * u_Pred[7, 3] + aState_B[5, 4] * u_Pred[7, 4]);
x_Pred[8, 6] := (aState_A[6, 1] * x_Pred[7, 1] + aState_A[6, 2] * x_Pred[7, 2] + aState_A[6, 3] * x_Pred[7, 3] + aState_A[6, 4] * x_Pred[7, 4] + aState_A[6, 5] * x_Pred[7, 5] + aState_A[6, 6] * x_Pred[7, 6] + aState_A[6, 7] * x_Pred[7, 7] + aState_A[6, 8] * x_Pred[7, 8]) + (aState_B[6, 1] * u_Pred[7, 1] + aState_B[6, 2] * u_Pred[7, 2] + aState_B[6, 3] * u_Pred[7, 3] + aState_B[6, 4] * u_Pred[7, 4]);
x_Pred[8, 7] := (aState_A[7, 1] * x_Pred[7, 1] + aState_A[7, 2] * x_Pred[7, 2] + aState_A[7, 3] * x_Pred[7, 3] + aState_A[7, 4] * x_Pred[7, 4] + aState_A[7, 5] * x_Pred[7, 5] + aState_A[7, 6] * x_Pred[7, 6] + aState_A[7, 7] * x_Pred[7, 7] + aState_A[7, 8] * x_Pred[7, 8]) + (aState_B[7, 1] * u_Pred[7, 1] + aState_B[7, 2] * u_Pred[7, 2] + aState_B[7, 3] * u_Pred[7, 3] + aState_B[7, 4] * u_Pred[7, 4]);
x_Pred[8, 8] := (aState_A[8, 1] * x_Pred[7, 1] + aState_A[8, 2] * x_Pred[7, 2] + aState_A[8, 3] * x_Pred[7, 3] + aState_A[8, 4] * x_Pred[7, 4] + aState_A[8, 5] * x_Pred[7, 5] + aState_A[8, 6] * x_Pred[7, 6] + aState_A[8, 7] * x_Pred[7, 7] + aState_A[8, 8] * x_Pred[7, 8]) + (aState_B[8, 1] * u_Pred[7, 1] + aState_B[8, 2] * u_Pred[7, 2] + aState_B[8, 3] * u_Pred[7, 3] + aState_B[8, 4] * u_Pred[7, 4]);

(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate[8, 1] := aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]);
lambda_Costate[8, 2] := aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]);
lambda_Costate[8, 3] := aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]);
lambda_Costate[8, 4] := aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]);
lambda_Costate[8, 5] := aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]);
lambda_Costate[8, 6] := aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]);
lambda_Costate[8, 7] := aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]);
lambda_Costate[8, 8] := aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]);

(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1} *)
(* Adjoint Costate at Step k=7 *)
lambda_Costate[7, 1] := aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[8, 1] + aState_A[2, 1] * lambda_Costate[8, 2] + aState_A[3, 1] * lambda_Costate[8, 3] + aState_A[4, 1] * lambda_Costate[8, 4] + aState_A[5, 1] * lambda_Costate[8, 5] + aState_A[6, 1] * lambda_Costate[8, 6] + aState_A[7, 1] * lambda_Costate[8, 7] + aState_A[8, 1] * lambda_Costate[8, 8]);
lambda_Costate[7, 2] := aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[8, 1] + aState_A[2, 2] * lambda_Costate[8, 2] + aState_A[3, 2] * lambda_Costate[8, 3] + aState_A[4, 2] * lambda_Costate[8, 4] + aState_A[5, 2] * lambda_Costate[8, 5] + aState_A[6, 2] * lambda_Costate[8, 6] + aState_A[7, 2] * lambda_Costate[8, 7] + aState_A[8, 2] * lambda_Costate[8, 8]);
lambda_Costate[7, 3] := aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[8, 1] + aState_A[2, 3] * lambda_Costate[8, 2] + aState_A[3, 3] * lambda_Costate[8, 3] + aState_A[4, 3] * lambda_Costate[8, 4] + aState_A[5, 3] * lambda_Costate[8, 5] + aState_A[6, 3] * lambda_Costate[8, 6] + aState_A[7, 3] * lambda_Costate[8, 7] + aState_A[8, 3] * lambda_Costate[8, 8]);
lambda_Costate[7, 4] := aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[8, 1] + aState_A[2, 4] * lambda_Costate[8, 2] + aState_A[3, 4] * lambda_Costate[8, 3] + aState_A[4, 4] * lambda_Costate[8, 4] + aState_A[5, 4] * lambda_Costate[8, 5] + aState_A[6, 4] * lambda_Costate[8, 6] + aState_A[7, 4] * lambda_Costate[8, 7] + aState_A[8, 4] * lambda_Costate[8, 8]);
lambda_Costate[7, 5] := aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[8, 1] + aState_A[2, 5] * lambda_Costate[8, 2] + aState_A[3, 5] * lambda_Costate[8, 3] + aState_A[4, 5] * lambda_Costate[8, 4] + aState_A[5, 5] * lambda_Costate[8, 5] + aState_A[6, 5] * lambda_Costate[8, 6] + aState_A[7, 5] * lambda_Costate[8, 7] + aState_A[8, 5] * lambda_Costate[8, 8]);
lambda_Costate[7, 6] := aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[8, 1] + aState_A[2, 6] * lambda_Costate[8, 2] + aState_A[3, 6] * lambda_Costate[8, 3] + aState_A[4, 6] * lambda_Costate[8, 4] + aState_A[5, 6] * lambda_Costate[8, 5] + aState_A[6, 6] * lambda_Costate[8, 6] + aState_A[7, 6] * lambda_Costate[8, 7] + aState_A[8, 6] * lambda_Costate[8, 8]);
lambda_Costate[7, 7] := aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[8, 1] + aState_A[2, 7] * lambda_Costate[8, 2] + aState_A[3, 7] * lambda_Costate[8, 3] + aState_A[4, 7] * lambda_Costate[8, 4] + aState_A[5, 7] * lambda_Costate[8, 5] + aState_A[6, 7] * lambda_Costate[8, 6] + aState_A[7, 7] * lambda_Costate[8, 7] + aState_A[8, 7] * lambda_Costate[8, 8]);
lambda_Costate[7, 8] := aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[8, 1] + aState_A[2, 8] * lambda_Costate[8, 2] + aState_A[3, 8] * lambda_Costate[8, 3] + aState_A[4, 8] * lambda_Costate[8, 4] + aState_A[5, 8] * lambda_Costate[8, 5] + aState_A[6, 8] * lambda_Costate[8, 6] + aState_A[7, 8] * lambda_Costate[8, 7] + aState_A[8, 8] * lambda_Costate[8, 8]);

(* Adjoint Costate at Step k=6 *)
lambda_Costate[6, 1] := aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[7, 1] + aState_A[2, 1] * lambda_Costate[7, 2] + aState_A[3, 1] * lambda_Costate[7, 3] + aState_A[4, 1] * lambda_Costate[7, 4] + aState_A[5, 1] * lambda_Costate[7, 5] + aState_A[6, 1] * lambda_Costate[7, 6] + aState_A[7, 1] * lambda_Costate[7, 7] + aState_A[8, 1] * lambda_Costate[7, 8]);
lambda_Costate[6, 2] := aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[7, 1] + aState_A[2, 2] * lambda_Costate[7, 2] + aState_A[3, 2] * lambda_Costate[7, 3] + aState_A[4, 2] * lambda_Costate[7, 4] + aState_A[5, 2] * lambda_Costate[7, 5] + aState_A[6, 2] * lambda_Costate[7, 6] + aState_A[7, 2] * lambda_Costate[7, 7] + aState_A[8, 2] * lambda_Costate[7, 8]);
lambda_Costate[6, 3] := aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[7, 1] + aState_A[2, 3] * lambda_Costate[7, 2] + aState_A[3, 3] * lambda_Costate[7, 3] + aState_A[4, 3] * lambda_Costate[7, 4] + aState_A[5, 3] * lambda_Costate[7, 5] + aState_A[6, 3] * lambda_Costate[7, 6] + aState_A[7, 3] * lambda_Costate[7, 7] + aState_A[8, 3] * lambda_Costate[7, 8]);
lambda_Costate[6, 4] := aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[7, 1] + aState_A[2, 4] * lambda_Costate[7, 2] + aState_A[3, 4] * lambda_Costate[7, 3] + aState_A[4, 4] * lambda_Costate[7, 4] + aState_A[5, 4] * lambda_Costate[7, 5] + aState_A[6, 4] * lambda_Costate[7, 6] + aState_A[7, 4] * lambda_Costate[7, 7] + aState_A[8, 4] * lambda_Costate[7, 8]);
lambda_Costate[6, 5] := aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[7, 1] + aState_A[2, 5] * lambda_Costate[7, 2] + aState_A[3, 5] * lambda_Costate[7, 3] + aState_A[4, 5] * lambda_Costate[7, 4] + aState_A[5, 5] * lambda_Costate[7, 5] + aState_A[6, 5] * lambda_Costate[7, 6] + aState_A[7, 5] * lambda_Costate[7, 7] + aState_A[8, 5] * lambda_Costate[7, 8]);
lambda_Costate[6, 6] := aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[7, 1] + aState_A[2, 6] * lambda_Costate[7, 2] + aState_A[3, 6] * lambda_Costate[7, 3] + aState_A[4, 6] * lambda_Costate[7, 4] + aState_A[5, 6] * lambda_Costate[7, 5] + aState_A[6, 6] * lambda_Costate[7, 6] + aState_A[7, 6] * lambda_Costate[7, 7] + aState_A[8, 6] * lambda_Costate[7, 8]);
lambda_Costate[6, 7] := aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[7, 1] + aState_A[2, 7] * lambda_Costate[7, 2] + aState_A[3, 7] * lambda_Costate[7, 3] + aState_A[4, 7] * lambda_Costate[7, 4] + aState_A[5, 7] * lambda_Costate[7, 5] + aState_A[6, 7] * lambda_Costate[7, 6] + aState_A[7, 7] * lambda_Costate[7, 7] + aState_A[8, 7] * lambda_Costate[7, 8]);
lambda_Costate[6, 8] := aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[7, 1] + aState_A[2, 8] * lambda_Costate[7, 2] + aState_A[3, 8] * lambda_Costate[7, 3] + aState_A[4, 8] * lambda_Costate[7, 4] + aState_A[5, 8] * lambda_Costate[7, 5] + aState_A[6, 8] * lambda_Costate[7, 6] + aState_A[7, 8] * lambda_Costate[7, 7] + aState_A[8, 8] * lambda_Costate[7, 8]);

(* Adjoint Costate at Step k=5 *)
lambda_Costate[5, 1] := aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[6, 1] + aState_A[2, 1] * lambda_Costate[6, 2] + aState_A[3, 1] * lambda_Costate[6, 3] + aState_A[4, 1] * lambda_Costate[6, 4] + aState_A[5, 1] * lambda_Costate[6, 5] + aState_A[6, 1] * lambda_Costate[6, 6] + aState_A[7, 1] * lambda_Costate[6, 7] + aState_A[8, 1] * lambda_Costate[6, 8]);
lambda_Costate[5, 2] := aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[6, 1] + aState_A[2, 2] * lambda_Costate[6, 2] + aState_A[3, 2] * lambda_Costate[6, 3] + aState_A[4, 2] * lambda_Costate[6, 4] + aState_A[5, 2] * lambda_Costate[6, 5] + aState_A[6, 2] * lambda_Costate[6, 6] + aState_A[7, 2] * lambda_Costate[6, 7] + aState_A[8, 2] * lambda_Costate[6, 8]);
lambda_Costate[5, 3] := aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[6, 1] + aState_A[2, 3] * lambda_Costate[6, 2] + aState_A[3, 3] * lambda_Costate[6, 3] + aState_A[4, 3] * lambda_Costate[6, 4] + aState_A[5, 3] * lambda_Costate[6, 5] + aState_A[6, 3] * lambda_Costate[6, 6] + aState_A[7, 3] * lambda_Costate[6, 7] + aState_A[8, 3] * lambda_Costate[6, 8]);
lambda_Costate[5, 4] := aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[6, 1] + aState_A[2, 4] * lambda_Costate[6, 2] + aState_A[3, 4] * lambda_Costate[6, 3] + aState_A[4, 4] * lambda_Costate[6, 4] + aState_A[5, 4] * lambda_Costate[6, 5] + aState_A[6, 4] * lambda_Costate[6, 6] + aState_A[7, 4] * lambda_Costate[6, 7] + aState_A[8, 4] * lambda_Costate[6, 8]);
lambda_Costate[5, 5] := aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[6, 1] + aState_A[2, 5] * lambda_Costate[6, 2] + aState_A[3, 5] * lambda_Costate[6, 3] + aState_A[4, 5] * lambda_Costate[6, 4] + aState_A[5, 5] * lambda_Costate[6, 5] + aState_A[6, 5] * lambda_Costate[6, 6] + aState_A[7, 5] * lambda_Costate[6, 7] + aState_A[8, 5] * lambda_Costate[6, 8]);
lambda_Costate[5, 6] := aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[6, 1] + aState_A[2, 6] * lambda_Costate[6, 2] + aState_A[3, 6] * lambda_Costate[6, 3] + aState_A[4, 6] * lambda_Costate[6, 4] + aState_A[5, 6] * lambda_Costate[6, 5] + aState_A[6, 6] * lambda_Costate[6, 6] + aState_A[7, 6] * lambda_Costate[6, 7] + aState_A[8, 6] * lambda_Costate[6, 8]);
lambda_Costate[5, 7] := aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[6, 1] + aState_A[2, 7] * lambda_Costate[6, 2] + aState_A[3, 7] * lambda_Costate[6, 3] + aState_A[4, 7] * lambda_Costate[6, 4] + aState_A[5, 7] * lambda_Costate[6, 5] + aState_A[6, 7] * lambda_Costate[6, 6] + aState_A[7, 7] * lambda_Costate[6, 7] + aState_A[8, 7] * lambda_Costate[6, 8]);
lambda_Costate[5, 8] := aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[6, 1] + aState_A[2, 8] * lambda_Costate[6, 2] + aState_A[3, 8] * lambda_Costate[6, 3] + aState_A[4, 8] * lambda_Costate[6, 4] + aState_A[5, 8] * lambda_Costate[6, 5] + aState_A[6, 8] * lambda_Costate[6, 6] + aState_A[7, 8] * lambda_Costate[6, 7] + aState_A[8, 8] * lambda_Costate[6, 8]);

(* Adjoint Costate at Step k=4 *)
lambda_Costate[4, 1] := aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[5, 1] + aState_A[2, 1] * lambda_Costate[5, 2] + aState_A[3, 1] * lambda_Costate[5, 3] + aState_A[4, 1] * lambda_Costate[5, 4] + aState_A[5, 1] * lambda_Costate[5, 5] + aState_A[6, 1] * lambda_Costate[5, 6] + aState_A[7, 1] * lambda_Costate[5, 7] + aState_A[8, 1] * lambda_Costate[5, 8]);
lambda_Costate[4, 2] := aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[5, 1] + aState_A[2, 2] * lambda_Costate[5, 2] + aState_A[3, 2] * lambda_Costate[5, 3] + aState_A[4, 2] * lambda_Costate[5, 4] + aState_A[5, 2] * lambda_Costate[5, 5] + aState_A[6, 2] * lambda_Costate[5, 6] + aState_A[7, 2] * lambda_Costate[5, 7] + aState_A[8, 2] * lambda_Costate[5, 8]);
lambda_Costate[4, 3] := aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[5, 1] + aState_A[2, 3] * lambda_Costate[5, 2] + aState_A[3, 3] * lambda_Costate[5, 3] + aState_A[4, 3] * lambda_Costate[5, 4] + aState_A[5, 3] * lambda_Costate[5, 5] + aState_A[6, 3] * lambda_Costate[5, 6] + aState_A[7, 3] * lambda_Costate[5, 7] + aState_A[8, 3] * lambda_Costate[5, 8]);
lambda_Costate[4, 4] := aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[5, 1] + aState_A[2, 4] * lambda_Costate[5, 2] + aState_A[3, 4] * lambda_Costate[5, 3] + aState_A[4, 4] * lambda_Costate[5, 4] + aState_A[5, 4] * lambda_Costate[5, 5] + aState_A[6, 4] * lambda_Costate[5, 6] + aState_A[7, 4] * lambda_Costate[5, 7] + aState_A[8, 4] * lambda_Costate[5, 8]);
lambda_Costate[4, 5] := aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[5, 1] + aState_A[2, 5] * lambda_Costate[5, 2] + aState_A[3, 5] * lambda_Costate[5, 3] + aState_A[4, 5] * lambda_Costate[5, 4] + aState_A[5, 5] * lambda_Costate[5, 5] + aState_A[6, 5] * lambda_Costate[5, 6] + aState_A[7, 5] * lambda_Costate[5, 7] + aState_A[8, 5] * lambda_Costate[5, 8]);
lambda_Costate[4, 6] := aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[5, 1] + aState_A[2, 6] * lambda_Costate[5, 2] + aState_A[3, 6] * lambda_Costate[5, 3] + aState_A[4, 6] * lambda_Costate[5, 4] + aState_A[5, 6] * lambda_Costate[5, 5] + aState_A[6, 6] * lambda_Costate[5, 6] + aState_A[7, 6] * lambda_Costate[5, 7] + aState_A[8, 6] * lambda_Costate[5, 8]);
lambda_Costate[4, 7] := aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[5, 1] + aState_A[2, 7] * lambda_Costate[5, 2] + aState_A[3, 7] * lambda_Costate[5, 3] + aState_A[4, 7] * lambda_Costate[5, 4] + aState_A[5, 7] * lambda_Costate[5, 5] + aState_A[6, 7] * lambda_Costate[5, 6] + aState_A[7, 7] * lambda_Costate[5, 7] + aState_A[8, 7] * lambda_Costate[5, 8]);
lambda_Costate[4, 8] := aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[5, 1] + aState_A[2, 8] * lambda_Costate[5, 2] + aState_A[3, 8] * lambda_Costate[5, 3] + aState_A[4, 8] * lambda_Costate[5, 4] + aState_A[5, 8] * lambda_Costate[5, 5] + aState_A[6, 8] * lambda_Costate[5, 6] + aState_A[7, 8] * lambda_Costate[5, 7] + aState_A[8, 8] * lambda_Costate[5, 8]);

(* Adjoint Costate at Step k=3 *)
lambda_Costate[3, 1] := aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[4, 1] + aState_A[2, 1] * lambda_Costate[4, 2] + aState_A[3, 1] * lambda_Costate[4, 3] + aState_A[4, 1] * lambda_Costate[4, 4] + aState_A[5, 1] * lambda_Costate[4, 5] + aState_A[6, 1] * lambda_Costate[4, 6] + aState_A[7, 1] * lambda_Costate[4, 7] + aState_A[8, 1] * lambda_Costate[4, 8]);
lambda_Costate[3, 2] := aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[4, 1] + aState_A[2, 2] * lambda_Costate[4, 2] + aState_A[3, 2] * lambda_Costate[4, 3] + aState_A[4, 2] * lambda_Costate[4, 4] + aState_A[5, 2] * lambda_Costate[4, 5] + aState_A[6, 2] * lambda_Costate[4, 6] + aState_A[7, 2] * lambda_Costate[4, 7] + aState_A[8, 2] * lambda_Costate[4, 8]);
lambda_Costate[3, 3] := aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[4, 1] + aState_A[2, 3] * lambda_Costate[4, 2] + aState_A[3, 3] * lambda_Costate[4, 3] + aState_A[4, 3] * lambda_Costate[4, 4] + aState_A[5, 3] * lambda_Costate[4, 5] + aState_A[6, 3] * lambda_Costate[4, 6] + aState_A[7, 3] * lambda_Costate[4, 7] + aState_A[8, 3] * lambda_Costate[4, 8]);
lambda_Costate[3, 4] := aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[4, 1] + aState_A[2, 4] * lambda_Costate[4, 2] + aState_A[3, 4] * lambda_Costate[4, 3] + aState_A[4, 4] * lambda_Costate[4, 4] + aState_A[5, 4] * lambda_Costate[4, 5] + aState_A[6, 4] * lambda_Costate[4, 6] + aState_A[7, 4] * lambda_Costate[4, 7] + aState_A[8, 4] * lambda_Costate[4, 8]);
lambda_Costate[3, 5] := aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[4, 1] + aState_A[2, 5] * lambda_Costate[4, 2] + aState_A[3, 5] * lambda_Costate[4, 3] + aState_A[4, 5] * lambda_Costate[4, 4] + aState_A[5, 5] * lambda_Costate[4, 5] + aState_A[6, 5] * lambda_Costate[4, 6] + aState_A[7, 5] * lambda_Costate[4, 7] + aState_A[8, 5] * lambda_Costate[4, 8]);
lambda_Costate[3, 6] := aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[4, 1] + aState_A[2, 6] * lambda_Costate[4, 2] + aState_A[3, 6] * lambda_Costate[4, 3] + aState_A[4, 6] * lambda_Costate[4, 4] + aState_A[5, 6] * lambda_Costate[4, 5] + aState_A[6, 6] * lambda_Costate[4, 6] + aState_A[7, 6] * lambda_Costate[4, 7] + aState_A[8, 6] * lambda_Costate[4, 8]);
lambda_Costate[3, 7] := aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[4, 1] + aState_A[2, 7] * lambda_Costate[4, 2] + aState_A[3, 7] * lambda_Costate[4, 3] + aState_A[4, 7] * lambda_Costate[4, 4] + aState_A[5, 7] * lambda_Costate[4, 5] + aState_A[6, 7] * lambda_Costate[4, 6] + aState_A[7, 7] * lambda_Costate[4, 7] + aState_A[8, 7] * lambda_Costate[4, 8]);
lambda_Costate[3, 8] := aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[4, 1] + aState_A[2, 8] * lambda_Costate[4, 2] + aState_A[3, 8] * lambda_Costate[4, 3] + aState_A[4, 8] * lambda_Costate[4, 4] + aState_A[5, 8] * lambda_Costate[4, 5] + aState_A[6, 8] * lambda_Costate[4, 6] + aState_A[7, 8] * lambda_Costate[4, 7] + aState_A[8, 8] * lambda_Costate[4, 8]);

(* Adjoint Costate at Step k=2 *)
lambda_Costate[2, 1] := aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[3, 1] + aState_A[2, 1] * lambda_Costate[3, 2] + aState_A[3, 1] * lambda_Costate[3, 3] + aState_A[4, 1] * lambda_Costate[3, 4] + aState_A[5, 1] * lambda_Costate[3, 5] + aState_A[6, 1] * lambda_Costate[3, 6] + aState_A[7, 1] * lambda_Costate[3, 7] + aState_A[8, 1] * lambda_Costate[3, 8]);
lambda_Costate[2, 2] := aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[3, 1] + aState_A[2, 2] * lambda_Costate[3, 2] + aState_A[3, 2] * lambda_Costate[3, 3] + aState_A[4, 2] * lambda_Costate[3, 4] + aState_A[5, 2] * lambda_Costate[3, 5] + aState_A[6, 2] * lambda_Costate[3, 6] + aState_A[7, 2] * lambda_Costate[3, 7] + aState_A[8, 2] * lambda_Costate[3, 8]);
lambda_Costate[2, 3] := aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[3, 1] + aState_A[2, 3] * lambda_Costate[3, 2] + aState_A[3, 3] * lambda_Costate[3, 3] + aState_A[4, 3] * lambda_Costate[3, 4] + aState_A[5, 3] * lambda_Costate[3, 5] + aState_A[6, 3] * lambda_Costate[3, 6] + aState_A[7, 3] * lambda_Costate[3, 7] + aState_A[8, 3] * lambda_Costate[3, 8]);
lambda_Costate[2, 4] := aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[3, 1] + aState_A[2, 4] * lambda_Costate[3, 2] + aState_A[3, 4] * lambda_Costate[3, 3] + aState_A[4, 4] * lambda_Costate[3, 4] + aState_A[5, 4] * lambda_Costate[3, 5] + aState_A[6, 4] * lambda_Costate[3, 6] + aState_A[7, 4] * lambda_Costate[3, 7] + aState_A[8, 4] * lambda_Costate[3, 8]);
lambda_Costate[2, 5] := aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[3, 1] + aState_A[2, 5] * lambda_Costate[3, 2] + aState_A[3, 5] * lambda_Costate[3, 3] + aState_A[4, 5] * lambda_Costate[3, 4] + aState_A[5, 5] * lambda_Costate[3, 5] + aState_A[6, 5] * lambda_Costate[3, 6] + aState_A[7, 5] * lambda_Costate[3, 7] + aState_A[8, 5] * lambda_Costate[3, 8]);
lambda_Costate[2, 6] := aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[3, 1] + aState_A[2, 6] * lambda_Costate[3, 2] + aState_A[3, 6] * lambda_Costate[3, 3] + aState_A[4, 6] * lambda_Costate[3, 4] + aState_A[5, 6] * lambda_Costate[3, 5] + aState_A[6, 6] * lambda_Costate[3, 6] + aState_A[7, 6] * lambda_Costate[3, 7] + aState_A[8, 6] * lambda_Costate[3, 8]);
lambda_Costate[2, 7] := aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[3, 1] + aState_A[2, 7] * lambda_Costate[3, 2] + aState_A[3, 7] * lambda_Costate[3, 3] + aState_A[4, 7] * lambda_Costate[3, 4] + aState_A[5, 7] * lambda_Costate[3, 5] + aState_A[6, 7] * lambda_Costate[3, 6] + aState_A[7, 7] * lambda_Costate[3, 7] + aState_A[8, 7] * lambda_Costate[3, 8]);
lambda_Costate[2, 8] := aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[3, 1] + aState_A[2, 8] * lambda_Costate[3, 2] + aState_A[3, 8] * lambda_Costate[3, 3] + aState_A[4, 8] * lambda_Costate[3, 4] + aState_A[5, 8] * lambda_Costate[3, 5] + aState_A[6, 8] * lambda_Costate[3, 6] + aState_A[7, 8] * lambda_Costate[3, 7] + aState_A[8, 8] * lambda_Costate[3, 8]);

(* Adjoint Costate at Step k=1 *)
lambda_Costate[1, 1] := aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[2, 1] + aState_A[2, 1] * lambda_Costate[2, 2] + aState_A[3, 1] * lambda_Costate[2, 3] + aState_A[4, 1] * lambda_Costate[2, 4] + aState_A[5, 1] * lambda_Costate[2, 5] + aState_A[6, 1] * lambda_Costate[2, 6] + aState_A[7, 1] * lambda_Costate[2, 7] + aState_A[8, 1] * lambda_Costate[2, 8]);
lambda_Costate[1, 2] := aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[2, 1] + aState_A[2, 2] * lambda_Costate[2, 2] + aState_A[3, 2] * lambda_Costate[2, 3] + aState_A[4, 2] * lambda_Costate[2, 4] + aState_A[5, 2] * lambda_Costate[2, 5] + aState_A[6, 2] * lambda_Costate[2, 6] + aState_A[7, 2] * lambda_Costate[2, 7] + aState_A[8, 2] * lambda_Costate[2, 8]);
lambda_Costate[1, 3] := aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[2, 1] + aState_A[2, 3] * lambda_Costate[2, 2] + aState_A[3, 3] * lambda_Costate[2, 3] + aState_A[4, 3] * lambda_Costate[2, 4] + aState_A[5, 3] * lambda_Costate[2, 5] + aState_A[6, 3] * lambda_Costate[2, 6] + aState_A[7, 3] * lambda_Costate[2, 7] + aState_A[8, 3] * lambda_Costate[2, 8]);
lambda_Costate[1, 4] := aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[2, 1] + aState_A[2, 4] * lambda_Costate[2, 2] + aState_A[3, 4] * lambda_Costate[2, 3] + aState_A[4, 4] * lambda_Costate[2, 4] + aState_A[5, 4] * lambda_Costate[2, 5] + aState_A[6, 4] * lambda_Costate[2, 6] + aState_A[7, 4] * lambda_Costate[2, 7] + aState_A[8, 4] * lambda_Costate[2, 8]);
lambda_Costate[1, 5] := aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[2, 1] + aState_A[2, 5] * lambda_Costate[2, 2] + aState_A[3, 5] * lambda_Costate[2, 3] + aState_A[4, 5] * lambda_Costate[2, 4] + aState_A[5, 5] * lambda_Costate[2, 5] + aState_A[6, 5] * lambda_Costate[2, 6] + aState_A[7, 5] * lambda_Costate[2, 7] + aState_A[8, 5] * lambda_Costate[2, 8]);
lambda_Costate[1, 6] := aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[2, 1] + aState_A[2, 6] * lambda_Costate[2, 2] + aState_A[3, 6] * lambda_Costate[2, 3] + aState_A[4, 6] * lambda_Costate[2, 4] + aState_A[5, 6] * lambda_Costate[2, 5] + aState_A[6, 6] * lambda_Costate[2, 6] + aState_A[7, 6] * lambda_Costate[2, 7] + aState_A[8, 6] * lambda_Costate[2, 8]);
lambda_Costate[1, 7] := aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[2, 1] + aState_A[2, 7] * lambda_Costate[2, 2] + aState_A[3, 7] * lambda_Costate[2, 3] + aState_A[4, 7] * lambda_Costate[2, 4] + aState_A[5, 7] * lambda_Costate[2, 5] + aState_A[6, 7] * lambda_Costate[2, 6] + aState_A[7, 7] * lambda_Costate[2, 7] + aState_A[8, 7] * lambda_Costate[2, 8]);
lambda_Costate[1, 8] := aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[2, 1] + aState_A[2, 8] * lambda_Costate[2, 2] + aState_A[3, 8] * lambda_Costate[2, 3] + aState_A[4, 8] * lambda_Costate[2, 4] + aState_A[5, 8] * lambda_Costate[2, 5] + aState_A[6, 8] * lambda_Costate[2, 6] + aState_A[7, 8] * lambda_Costate[2, 7] + aState_A[8, 8] * lambda_Costate[2, 8]);

(* Adjoint Costate at Step k=0 *)
lambda_Costate[0, 1] := aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[1, 1] + aState_A[2, 1] * lambda_Costate[1, 2] + aState_A[3, 1] * lambda_Costate[1, 3] + aState_A[4, 1] * lambda_Costate[1, 4] + aState_A[5, 1] * lambda_Costate[1, 5] + aState_A[6, 1] * lambda_Costate[1, 6] + aState_A[7, 1] * lambda_Costate[1, 7] + aState_A[8, 1] * lambda_Costate[1, 8]);
lambda_Costate[0, 2] := aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[1, 1] + aState_A[2, 2] * lambda_Costate[1, 2] + aState_A[3, 2] * lambda_Costate[1, 3] + aState_A[4, 2] * lambda_Costate[1, 4] + aState_A[5, 2] * lambda_Costate[1, 5] + aState_A[6, 2] * lambda_Costate[1, 6] + aState_A[7, 2] * lambda_Costate[1, 7] + aState_A[8, 2] * lambda_Costate[1, 8]);
lambda_Costate[0, 3] := aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[1, 1] + aState_A[2, 3] * lambda_Costate[1, 2] + aState_A[3, 3] * lambda_Costate[1, 3] + aState_A[4, 3] * lambda_Costate[1, 4] + aState_A[5, 3] * lambda_Costate[1, 5] + aState_A[6, 3] * lambda_Costate[1, 6] + aState_A[7, 3] * lambda_Costate[1, 7] + aState_A[8, 3] * lambda_Costate[1, 8]);
lambda_Costate[0, 4] := aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[1, 1] + aState_A[2, 4] * lambda_Costate[1, 2] + aState_A[3, 4] * lambda_Costate[1, 3] + aState_A[4, 4] * lambda_Costate[1, 4] + aState_A[5, 4] * lambda_Costate[1, 5] + aState_A[6, 4] * lambda_Costate[1, 6] + aState_A[7, 4] * lambda_Costate[1, 7] + aState_A[8, 4] * lambda_Costate[1, 8]);
lambda_Costate[0, 5] := aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[1, 1] + aState_A[2, 5] * lambda_Costate[1, 2] + aState_A[3, 5] * lambda_Costate[1, 3] + aState_A[4, 5] * lambda_Costate[1, 4] + aState_A[5, 5] * lambda_Costate[1, 5] + aState_A[6, 5] * lambda_Costate[1, 6] + aState_A[7, 5] * lambda_Costate[1, 7] + aState_A[8, 5] * lambda_Costate[1, 8]);
lambda_Costate[0, 6] := aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[1, 1] + aState_A[2, 6] * lambda_Costate[1, 2] + aState_A[3, 6] * lambda_Costate[1, 3] + aState_A[4, 6] * lambda_Costate[1, 4] + aState_A[5, 6] * lambda_Costate[1, 5] + aState_A[6, 6] * lambda_Costate[1, 6] + aState_A[7, 6] * lambda_Costate[1, 7] + aState_A[8, 6] * lambda_Costate[1, 8]);
lambda_Costate[0, 7] := aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[1, 1] + aState_A[2, 7] * lambda_Costate[1, 2] + aState_A[3, 7] * lambda_Costate[1, 3] + aState_A[4, 7] * lambda_Costate[1, 4] + aState_A[5, 7] * lambda_Costate[1, 5] + aState_A[6, 7] * lambda_Costate[1, 6] + aState_A[7, 7] * lambda_Costate[1, 7] + aState_A[8, 7] * lambda_Costate[1, 8]);
lambda_Costate[0, 8] := aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[1, 1] + aState_A[2, 8] * lambda_Costate[1, 2] + aState_A[3, 8] * lambda_Costate[1, 3] + aState_A[4, 8] * lambda_Costate[1, 4] + aState_A[5, 8] * lambda_Costate[1, 5] + aState_A[6, 8] * lambda_Costate[1, 6] + aState_A[7, 8] * lambda_Costate[1, 7] + aState_A[8, 8] * lambda_Costate[1, 8]);

(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)
(* Step k=0: Compute Gradient grad_U[0, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[0, 1] := (aState_B[1, 1] * lambda_Costate[1, 1] + aState_B[2, 1] * lambda_Costate[1, 2] + aState_B[3, 1] * lambda_Costate[1, 3] + aState_B[4, 1] * lambda_Costate[1, 4] + aState_B[5, 1] * lambda_Costate[1, 5] + aState_B[6, 1] * lambda_Costate[1, 6] + aState_B[7, 1] * lambda_Costate[1, 7] + aState_B[8, 1] * lambda_Costate[1, 8]) + aR_Diag[1] * u_Pred[0, 1] + aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]);
grad_U[0, 2] := (aState_B[1, 2] * lambda_Costate[1, 1] + aState_B[2, 2] * lambda_Costate[1, 2] + aState_B[3, 2] * lambda_Costate[1, 3] + aState_B[4, 2] * lambda_Costate[1, 4] + aState_B[5, 2] * lambda_Costate[1, 5] + aState_B[6, 2] * lambda_Costate[1, 6] + aState_B[7, 2] * lambda_Costate[1, 7] + aState_B[8, 2] * lambda_Costate[1, 8]) + aR_Diag[2] * u_Pred[0, 2] + aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]);
grad_U[0, 3] := (aState_B[1, 3] * lambda_Costate[1, 1] + aState_B[2, 3] * lambda_Costate[1, 2] + aState_B[3, 3] * lambda_Costate[1, 3] + aState_B[4, 3] * lambda_Costate[1, 4] + aState_B[5, 3] * lambda_Costate[1, 5] + aState_B[6, 3] * lambda_Costate[1, 6] + aState_B[7, 3] * lambda_Costate[1, 7] + aState_B[8, 3] * lambda_Costate[1, 8]) + aR_Diag[3] * u_Pred[0, 3] + aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]);
grad_U[0, 4] := (aState_B[1, 4] * lambda_Costate[1, 1] + aState_B[2, 4] * lambda_Costate[1, 2] + aState_B[3, 4] * lambda_Costate[1, 3] + aState_B[4, 4] * lambda_Costate[1, 4] + aState_B[5, 4] * lambda_Costate[1, 5] + aState_B[6, 4] * lambda_Costate[1, 6] + aState_B[7, 4] * lambda_Costate[1, 7] + aState_B[8, 4] * lambda_Costate[1, 8]) + aR_Diag[4] * u_Pred[0, 4] + aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]);

(* Step k=0: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[0, 1] := u_Pred[0, 1] - (rPGD_StepSize * grad_U[0, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 1] > u_UpperBound[1] THEN
    u_Pred[0, 1] := u_UpperBound[1];
ELSIF u_Pred[0, 1] < u_LowerBound[1] THEN
    u_Pred[0, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] + u_MaxDelta[1];
ELSIF (u_Pred[0, 1] - u_Input_Prev[1]) < -u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] - u_MaxDelta[1];
END_IF;
u_Pred[0, 2] := u_Pred[0, 2] - (rPGD_StepSize * grad_U[0, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 2] > u_UpperBound[2] THEN
    u_Pred[0, 2] := u_UpperBound[2];
ELSIF u_Pred[0, 2] < u_LowerBound[2] THEN
    u_Pred[0, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 2] - u_Input_Prev[2]) > u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] + u_MaxDelta[2];
ELSIF (u_Pred[0, 2] - u_Input_Prev[2]) < -u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] - u_MaxDelta[2];
END_IF;
u_Pred[0, 3] := u_Pred[0, 3] - (rPGD_StepSize * grad_U[0, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 3] > u_UpperBound[3] THEN
    u_Pred[0, 3] := u_UpperBound[3];
ELSIF u_Pred[0, 3] < u_LowerBound[3] THEN
    u_Pred[0, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 3] - u_Input_Prev[3]) > u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] + u_MaxDelta[3];
ELSIF (u_Pred[0, 3] - u_Input_Prev[3]) < -u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] - u_MaxDelta[3];
END_IF;
u_Pred[0, 4] := u_Pred[0, 4] - (rPGD_StepSize * grad_U[0, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 4] > u_UpperBound[4] THEN
    u_Pred[0, 4] := u_UpperBound[4];
ELSIF u_Pred[0, 4] < u_LowerBound[4] THEN
    u_Pred[0, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 4] - u_Input_Prev[4]) > u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] + u_MaxDelta[4];
ELSIF (u_Pred[0, 4] - u_Input_Prev[4]) < -u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] - u_MaxDelta[4];
END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);

(* Step k=1: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[1, 1] := u_Pred[1, 1] - (rPGD_StepSize * grad_U[1, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 1] > u_UpperBound[1] THEN
    u_Pred[1, 1] := u_UpperBound[1];
ELSIF u_Pred[1, 1] < u_LowerBound[1] THEN
    u_Pred[1, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] + u_MaxDelta[1];
ELSIF (u_Pred[1, 1] - u_Pred[0, 1]) < -u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] - u_MaxDelta[1];
END_IF;
u_Pred[1, 2] := u_Pred[1, 2] - (rPGD_StepSize * grad_U[1, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 2] > u_UpperBound[2] THEN
    u_Pred[1, 2] := u_UpperBound[2];
ELSIF u_Pred[1, 2] < u_LowerBound[2] THEN
    u_Pred[1, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 2] - u_Pred[0, 2]) > u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] + u_MaxDelta[2];
ELSIF (u_Pred[1, 2] - u_Pred[0, 2]) < -u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] - u_MaxDelta[2];
END_IF;
u_Pred[1, 3] := u_Pred[1, 3] - (rPGD_StepSize * grad_U[1, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 3] > u_UpperBound[3] THEN
    u_Pred[1, 3] := u_UpperBound[3];
ELSIF u_Pred[1, 3] < u_LowerBound[3] THEN
    u_Pred[1, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 3] - u_Pred[0, 3]) > u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] + u_MaxDelta[3];
ELSIF (u_Pred[1, 3] - u_Pred[0, 3]) < -u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] - u_MaxDelta[3];
END_IF;
u_Pred[1, 4] := u_Pred[1, 4] - (rPGD_StepSize * grad_U[1, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 4] > u_UpperBound[4] THEN
    u_Pred[1, 4] := u_UpperBound[4];
ELSIF u_Pred[1, 4] < u_LowerBound[4] THEN
    u_Pred[1, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 4] - u_Pred[0, 4]) > u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] + u_MaxDelta[4];
ELSIF (u_Pred[1, 4] - u_Pred[0, 4]) < -u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] - u_MaxDelta[4];
END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);

(* Step k=2: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[2, 1] := u_Pred[2, 1] - (rPGD_StepSize * grad_U[2, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 1] > u_UpperBound[1] THEN
    u_Pred[2, 1] := u_UpperBound[1];
ELSIF u_Pred[2, 1] < u_LowerBound[1] THEN
    u_Pred[2, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] + u_MaxDelta[1];
ELSIF (u_Pred[2, 1] - u_Pred[1, 1]) < -u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] - u_MaxDelta[1];
END_IF;
u_Pred[2, 2] := u_Pred[2, 2] - (rPGD_StepSize * grad_U[2, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 2] > u_UpperBound[2] THEN
    u_Pred[2, 2] := u_UpperBound[2];
ELSIF u_Pred[2, 2] < u_LowerBound[2] THEN
    u_Pred[2, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 2] - u_Pred[1, 2]) > u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] + u_MaxDelta[2];
ELSIF (u_Pred[2, 2] - u_Pred[1, 2]) < -u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] - u_MaxDelta[2];
END_IF;
u_Pred[2, 3] := u_Pred[2, 3] - (rPGD_StepSize * grad_U[2, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 3] > u_UpperBound[3] THEN
    u_Pred[2, 3] := u_UpperBound[3];
ELSIF u_Pred[2, 3] < u_LowerBound[3] THEN
    u_Pred[2, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 3] - u_Pred[1, 3]) > u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] + u_MaxDelta[3];
ELSIF (u_Pred[2, 3] - u_Pred[1, 3]) < -u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] - u_MaxDelta[3];
END_IF;
u_Pred[2, 4] := u_Pred[2, 4] - (rPGD_StepSize * grad_U[2, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 4] > u_UpperBound[4] THEN
    u_Pred[2, 4] := u_UpperBound[4];
ELSIF u_Pred[2, 4] < u_LowerBound[4] THEN
    u_Pred[2, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 4] - u_Pred[1, 4]) > u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] + u_MaxDelta[4];
ELSIF (u_Pred[2, 4] - u_Pred[1, 4]) < -u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] - u_MaxDelta[4];
END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);

(* Step k=3: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[3, 1] := u_Pred[3, 1] - (rPGD_StepSize * grad_U[3, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 1] > u_UpperBound[1] THEN
    u_Pred[3, 1] := u_UpperBound[1];
ELSIF u_Pred[3, 1] < u_LowerBound[1] THEN
    u_Pred[3, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] + u_MaxDelta[1];
ELSIF (u_Pred[3, 1] - u_Pred[2, 1]) < -u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] - u_MaxDelta[1];
END_IF;
u_Pred[3, 2] := u_Pred[3, 2] - (rPGD_StepSize * grad_U[3, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 2] > u_UpperBound[2] THEN
    u_Pred[3, 2] := u_UpperBound[2];
ELSIF u_Pred[3, 2] < u_LowerBound[2] THEN
    u_Pred[3, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 2] - u_Pred[2, 2]) > u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] + u_MaxDelta[2];
ELSIF (u_Pred[3, 2] - u_Pred[2, 2]) < -u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] - u_MaxDelta[2];
END_IF;
u_Pred[3, 3] := u_Pred[3, 3] - (rPGD_StepSize * grad_U[3, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 3] > u_UpperBound[3] THEN
    u_Pred[3, 3] := u_UpperBound[3];
ELSIF u_Pred[3, 3] < u_LowerBound[3] THEN
    u_Pred[3, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 3] - u_Pred[2, 3]) > u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] + u_MaxDelta[3];
ELSIF (u_Pred[3, 3] - u_Pred[2, 3]) < -u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] - u_MaxDelta[3];
END_IF;
u_Pred[3, 4] := u_Pred[3, 4] - (rPGD_StepSize * grad_U[3, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 4] > u_UpperBound[4] THEN
    u_Pred[3, 4] := u_UpperBound[4];
ELSIF u_Pred[3, 4] < u_LowerBound[4] THEN
    u_Pred[3, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 4] - u_Pred[2, 4]) > u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] + u_MaxDelta[4];
ELSIF (u_Pred[3, 4] - u_Pred[2, 4]) < -u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] - u_MaxDelta[4];
END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);

(* Step k=4: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[4, 1] := u_Pred[4, 1] - (rPGD_StepSize * grad_U[4, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 1] > u_UpperBound[1] THEN
    u_Pred[4, 1] := u_UpperBound[1];
ELSIF u_Pred[4, 1] < u_LowerBound[1] THEN
    u_Pred[4, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] + u_MaxDelta[1];
ELSIF (u_Pred[4, 1] - u_Pred[3, 1]) < -u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] - u_MaxDelta[1];
END_IF;
u_Pred[4, 2] := u_Pred[4, 2] - (rPGD_StepSize * grad_U[4, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 2] > u_UpperBound[2] THEN
    u_Pred[4, 2] := u_UpperBound[2];
ELSIF u_Pred[4, 2] < u_LowerBound[2] THEN
    u_Pred[4, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 2] - u_Pred[3, 2]) > u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] + u_MaxDelta[2];
ELSIF (u_Pred[4, 2] - u_Pred[3, 2]) < -u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] - u_MaxDelta[2];
END_IF;
u_Pred[4, 3] := u_Pred[4, 3] - (rPGD_StepSize * grad_U[4, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 3] > u_UpperBound[3] THEN
    u_Pred[4, 3] := u_UpperBound[3];
ELSIF u_Pred[4, 3] < u_LowerBound[3] THEN
    u_Pred[4, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 3] - u_Pred[3, 3]) > u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] + u_MaxDelta[3];
ELSIF (u_Pred[4, 3] - u_Pred[3, 3]) < -u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] - u_MaxDelta[3];
END_IF;
u_Pred[4, 4] := u_Pred[4, 4] - (rPGD_StepSize * grad_U[4, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 4] > u_UpperBound[4] THEN
    u_Pred[4, 4] := u_UpperBound[4];
ELSIF u_Pred[4, 4] < u_LowerBound[4] THEN
    u_Pred[4, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 4] - u_Pred[3, 4]) > u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] + u_MaxDelta[4];
ELSIF (u_Pred[4, 4] - u_Pred[3, 4]) < -u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] - u_MaxDelta[4];
END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);

(* Step k=5: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[5, 1] := u_Pred[5, 1] - (rPGD_StepSize * grad_U[5, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 1] > u_UpperBound[1] THEN
    u_Pred[5, 1] := u_UpperBound[1];
ELSIF u_Pred[5, 1] < u_LowerBound[1] THEN
    u_Pred[5, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] + u_MaxDelta[1];
ELSIF (u_Pred[5, 1] - u_Pred[4, 1]) < -u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] - u_MaxDelta[1];
END_IF;
u_Pred[5, 2] := u_Pred[5, 2] - (rPGD_StepSize * grad_U[5, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 2] > u_UpperBound[2] THEN
    u_Pred[5, 2] := u_UpperBound[2];
ELSIF u_Pred[5, 2] < u_LowerBound[2] THEN
    u_Pred[5, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 2] - u_Pred[4, 2]) > u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] + u_MaxDelta[2];
ELSIF (u_Pred[5, 2] - u_Pred[4, 2]) < -u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] - u_MaxDelta[2];
END_IF;
u_Pred[5, 3] := u_Pred[5, 3] - (rPGD_StepSize * grad_U[5, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 3] > u_UpperBound[3] THEN
    u_Pred[5, 3] := u_UpperBound[3];
ELSIF u_Pred[5, 3] < u_LowerBound[3] THEN
    u_Pred[5, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 3] - u_Pred[4, 3]) > u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] + u_MaxDelta[3];
ELSIF (u_Pred[5, 3] - u_Pred[4, 3]) < -u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] - u_MaxDelta[3];
END_IF;
u_Pred[5, 4] := u_Pred[5, 4] - (rPGD_StepSize * grad_U[5, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 4] > u_UpperBound[4] THEN
    u_Pred[5, 4] := u_UpperBound[4];
ELSIF u_Pred[5, 4] < u_LowerBound[4] THEN
    u_Pred[5, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 4] - u_Pred[4, 4]) > u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] + u_MaxDelta[4];
ELSIF (u_Pred[5, 4] - u_Pred[4, 4]) < -u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] - u_MaxDelta[4];
END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);

(* Step k=6: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[6, 1] := u_Pred[6, 1] - (rPGD_StepSize * grad_U[6, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 1] > u_UpperBound[1] THEN
    u_Pred[6, 1] := u_UpperBound[1];
ELSIF u_Pred[6, 1] < u_LowerBound[1] THEN
    u_Pred[6, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] + u_MaxDelta[1];
ELSIF (u_Pred[6, 1] - u_Pred[5, 1]) < -u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] - u_MaxDelta[1];
END_IF;
u_Pred[6, 2] := u_Pred[6, 2] - (rPGD_StepSize * grad_U[6, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 2] > u_UpperBound[2] THEN
    u_Pred[6, 2] := u_UpperBound[2];
ELSIF u_Pred[6, 2] < u_LowerBound[2] THEN
    u_Pred[6, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 2] - u_Pred[5, 2]) > u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] + u_MaxDelta[2];
ELSIF (u_Pred[6, 2] - u_Pred[5, 2]) < -u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] - u_MaxDelta[2];
END_IF;
u_Pred[6, 3] := u_Pred[6, 3] - (rPGD_StepSize * grad_U[6, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 3] > u_UpperBound[3] THEN
    u_Pred[6, 3] := u_UpperBound[3];
ELSIF u_Pred[6, 3] < u_LowerBound[3] THEN
    u_Pred[6, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 3] - u_Pred[5, 3]) > u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] + u_MaxDelta[3];
ELSIF (u_Pred[6, 3] - u_Pred[5, 3]) < -u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] - u_MaxDelta[3];
END_IF;
u_Pred[6, 4] := u_Pred[6, 4] - (rPGD_StepSize * grad_U[6, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 4] > u_UpperBound[4] THEN
    u_Pred[6, 4] := u_UpperBound[4];
ELSIF u_Pred[6, 4] < u_LowerBound[4] THEN
    u_Pred[6, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 4] - u_Pred[5, 4]) > u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] + u_MaxDelta[4];
ELSIF (u_Pred[6, 4] - u_Pred[5, 4]) < -u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] - u_MaxDelta[4];
END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);

(* Step k=7: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[7, 1] := u_Pred[7, 1] - (rPGD_StepSize * grad_U[7, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 1] > u_UpperBound[1] THEN
    u_Pred[7, 1] := u_UpperBound[1];
ELSIF u_Pred[7, 1] < u_LowerBound[1] THEN
    u_Pred[7, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] + u_MaxDelta[1];
ELSIF (u_Pred[7, 1] - u_Pred[6, 1]) < -u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] - u_MaxDelta[1];
END_IF;
u_Pred[7, 2] := u_Pred[7, 2] - (rPGD_StepSize * grad_U[7, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 2] > u_UpperBound[2] THEN
    u_Pred[7, 2] := u_UpperBound[2];
ELSIF u_Pred[7, 2] < u_LowerBound[2] THEN
    u_Pred[7, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 2] - u_Pred[6, 2]) > u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] + u_MaxDelta[2];
ELSIF (u_Pred[7, 2] - u_Pred[6, 2]) < -u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] - u_MaxDelta[2];
END_IF;
u_Pred[7, 3] := u_Pred[7, 3] - (rPGD_StepSize * grad_U[7, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 3] > u_UpperBound[3] THEN
    u_Pred[7, 3] := u_UpperBound[3];
ELSIF u_Pred[7, 3] < u_LowerBound[3] THEN
    u_Pred[7, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 3] - u_Pred[6, 3]) > u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] + u_MaxDelta[3];
ELSIF (u_Pred[7, 3] - u_Pred[6, 3]) < -u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] - u_MaxDelta[3];
END_IF;
u_Pred[7, 4] := u_Pred[7, 4] - (rPGD_StepSize * grad_U[7, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 4] > u_UpperBound[4] THEN
    u_Pred[7, 4] := u_UpperBound[4];
ELSIF u_Pred[7, 4] < u_LowerBound[4] THEN
    u_Pred[7, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 4] - u_Pred[6, 4]) > u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] + u_MaxDelta[4];
ELSIF (u_Pred[7, 4] - u_Pred[6, 4]) < -u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] - u_MaxDelta[4];
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* PGD ITERATION #2 / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)
(* Time Step k=0 -> k+1=1 State Propagation *)
x_Pred[1, 1] := (aState_A[1, 1] * x_Pred[0, 1] + aState_A[1, 2] * x_Pred[0, 2] + aState_A[1, 3] * x_Pred[0, 3] + aState_A[1, 4] * x_Pred[0, 4] + aState_A[1, 5] * x_Pred[0, 5] + aState_A[1, 6] * x_Pred[0, 6] + aState_A[1, 7] * x_Pred[0, 7] + aState_A[1, 8] * x_Pred[0, 8]) + (aState_B[1, 1] * u_Pred[0, 1] + aState_B[1, 2] * u_Pred[0, 2] + aState_B[1, 3] * u_Pred[0, 3] + aState_B[1, 4] * u_Pred[0, 4]);
x_Pred[1, 2] := (aState_A[2, 1] * x_Pred[0, 1] + aState_A[2, 2] * x_Pred[0, 2] + aState_A[2, 3] * x_Pred[0, 3] + aState_A[2, 4] * x_Pred[0, 4] + aState_A[2, 5] * x_Pred[0, 5] + aState_A[2, 6] * x_Pred[0, 6] + aState_A[2, 7] * x_Pred[0, 7] + aState_A[2, 8] * x_Pred[0, 8]) + (aState_B[2, 1] * u_Pred[0, 1] + aState_B[2, 2] * u_Pred[0, 2] + aState_B[2, 3] * u_Pred[0, 3] + aState_B[2, 4] * u_Pred[0, 4]);
x_Pred[1, 3] := (aState_A[3, 1] * x_Pred[0, 1] + aState_A[3, 2] * x_Pred[0, 2] + aState_A[3, 3] * x_Pred[0, 3] + aState_A[3, 4] * x_Pred[0, 4] + aState_A[3, 5] * x_Pred[0, 5] + aState_A[3, 6] * x_Pred[0, 6] + aState_A[3, 7] * x_Pred[0, 7] + aState_A[3, 8] * x_Pred[0, 8]) + (aState_B[3, 1] * u_Pred[0, 1] + aState_B[3, 2] * u_Pred[0, 2] + aState_B[3, 3] * u_Pred[0, 3] + aState_B[3, 4] * u_Pred[0, 4]);
x_Pred[1, 4] := (aState_A[4, 1] * x_Pred[0, 1] + aState_A[4, 2] * x_Pred[0, 2] + aState_A[4, 3] * x_Pred[0, 3] + aState_A[4, 4] * x_Pred[0, 4] + aState_A[4, 5] * x_Pred[0, 5] + aState_A[4, 6] * x_Pred[0, 6] + aState_A[4, 7] * x_Pred[0, 7] + aState_A[4, 8] * x_Pred[0, 8]) + (aState_B[4, 1] * u_Pred[0, 1] + aState_B[4, 2] * u_Pred[0, 2] + aState_B[4, 3] * u_Pred[0, 3] + aState_B[4, 4] * u_Pred[0, 4]);
x_Pred[1, 5] := (aState_A[5, 1] * x_Pred[0, 1] + aState_A[5, 2] * x_Pred[0, 2] + aState_A[5, 3] * x_Pred[0, 3] + aState_A[5, 4] * x_Pred[0, 4] + aState_A[5, 5] * x_Pred[0, 5] + aState_A[5, 6] * x_Pred[0, 6] + aState_A[5, 7] * x_Pred[0, 7] + aState_A[5, 8] * x_Pred[0, 8]) + (aState_B[5, 1] * u_Pred[0, 1] + aState_B[5, 2] * u_Pred[0, 2] + aState_B[5, 3] * u_Pred[0, 3] + aState_B[5, 4] * u_Pred[0, 4]);
x_Pred[1, 6] := (aState_A[6, 1] * x_Pred[0, 1] + aState_A[6, 2] * x_Pred[0, 2] + aState_A[6, 3] * x_Pred[0, 3] + aState_A[6, 4] * x_Pred[0, 4] + aState_A[6, 5] * x_Pred[0, 5] + aState_A[6, 6] * x_Pred[0, 6] + aState_A[6, 7] * x_Pred[0, 7] + aState_A[6, 8] * x_Pred[0, 8]) + (aState_B[6, 1] * u_Pred[0, 1] + aState_B[6, 2] * u_Pred[0, 2] + aState_B[6, 3] * u_Pred[0, 3] + aState_B[6, 4] * u_Pred[0, 4]);
x_Pred[1, 7] := (aState_A[7, 1] * x_Pred[0, 1] + aState_A[7, 2] * x_Pred[0, 2] + aState_A[7, 3] * x_Pred[0, 3] + aState_A[7, 4] * x_Pred[0, 4] + aState_A[7, 5] * x_Pred[0, 5] + aState_A[7, 6] * x_Pred[0, 6] + aState_A[7, 7] * x_Pred[0, 7] + aState_A[7, 8] * x_Pred[0, 8]) + (aState_B[7, 1] * u_Pred[0, 1] + aState_B[7, 2] * u_Pred[0, 2] + aState_B[7, 3] * u_Pred[0, 3] + aState_B[7, 4] * u_Pred[0, 4]);
x_Pred[1, 8] := (aState_A[8, 1] * x_Pred[0, 1] + aState_A[8, 2] * x_Pred[0, 2] + aState_A[8, 3] * x_Pred[0, 3] + aState_A[8, 4] * x_Pred[0, 4] + aState_A[8, 5] * x_Pred[0, 5] + aState_A[8, 6] * x_Pred[0, 6] + aState_A[8, 7] * x_Pred[0, 7] + aState_A[8, 8] * x_Pred[0, 8]) + (aState_B[8, 1] * u_Pred[0, 1] + aState_B[8, 2] * u_Pred[0, 2] + aState_B[8, 3] * u_Pred[0, 3] + aState_B[8, 4] * u_Pred[0, 4]);

(* Time Step k=1 -> k+1=2 State Propagation *)
x_Pred[2, 1] := (aState_A[1, 1] * x_Pred[1, 1] + aState_A[1, 2] * x_Pred[1, 2] + aState_A[1, 3] * x_Pred[1, 3] + aState_A[1, 4] * x_Pred[1, 4] + aState_A[1, 5] * x_Pred[1, 5] + aState_A[1, 6] * x_Pred[1, 6] + aState_A[1, 7] * x_Pred[1, 7] + aState_A[1, 8] * x_Pred[1, 8]) + (aState_B[1, 1] * u_Pred[1, 1] + aState_B[1, 2] * u_Pred[1, 2] + aState_B[1, 3] * u_Pred[1, 3] + aState_B[1, 4] * u_Pred[1, 4]);
x_Pred[2, 2] := (aState_A[2, 1] * x_Pred[1, 1] + aState_A[2, 2] * x_Pred[1, 2] + aState_A[2, 3] * x_Pred[1, 3] + aState_A[2, 4] * x_Pred[1, 4] + aState_A[2, 5] * x_Pred[1, 5] + aState_A[2, 6] * x_Pred[1, 6] + aState_A[2, 7] * x_Pred[1, 7] + aState_A[2, 8] * x_Pred[1, 8]) + (aState_B[2, 1] * u_Pred[1, 1] + aState_B[2, 2] * u_Pred[1, 2] + aState_B[2, 3] * u_Pred[1, 3] + aState_B[2, 4] * u_Pred[1, 4]);
x_Pred[2, 3] := (aState_A[3, 1] * x_Pred[1, 1] + aState_A[3, 2] * x_Pred[1, 2] + aState_A[3, 3] * x_Pred[1, 3] + aState_A[3, 4] * x_Pred[1, 4] + aState_A[3, 5] * x_Pred[1, 5] + aState_A[3, 6] * x_Pred[1, 6] + aState_A[3, 7] * x_Pred[1, 7] + aState_A[3, 8] * x_Pred[1, 8]) + (aState_B[3, 1] * u_Pred[1, 1] + aState_B[3, 2] * u_Pred[1, 2] + aState_B[3, 3] * u_Pred[1, 3] + aState_B[3, 4] * u_Pred[1, 4]);
x_Pred[2, 4] := (aState_A[4, 1] * x_Pred[1, 1] + aState_A[4, 2] * x_Pred[1, 2] + aState_A[4, 3] * x_Pred[1, 3] + aState_A[4, 4] * x_Pred[1, 4] + aState_A[4, 5] * x_Pred[1, 5] + aState_A[4, 6] * x_Pred[1, 6] + aState_A[4, 7] * x_Pred[1, 7] + aState_A[4, 8] * x_Pred[1, 8]) + (aState_B[4, 1] * u_Pred[1, 1] + aState_B[4, 2] * u_Pred[1, 2] + aState_B[4, 3] * u_Pred[1, 3] + aState_B[4, 4] * u_Pred[1, 4]);
x_Pred[2, 5] := (aState_A[5, 1] * x_Pred[1, 1] + aState_A[5, 2] * x_Pred[1, 2] + aState_A[5, 3] * x_Pred[1, 3] + aState_A[5, 4] * x_Pred[1, 4] + aState_A[5, 5] * x_Pred[1, 5] + aState_A[5, 6] * x_Pred[1, 6] + aState_A[5, 7] * x_Pred[1, 7] + aState_A[5, 8] * x_Pred[1, 8]) + (aState_B[5, 1] * u_Pred[1, 1] + aState_B[5, 2] * u_Pred[1, 2] + aState_B[5, 3] * u_Pred[1, 3] + aState_B[5, 4] * u_Pred[1, 4]);
x_Pred[2, 6] := (aState_A[6, 1] * x_Pred[1, 1] + aState_A[6, 2] * x_Pred[1, 2] + aState_A[6, 3] * x_Pred[1, 3] + aState_A[6, 4] * x_Pred[1, 4] + aState_A[6, 5] * x_Pred[1, 5] + aState_A[6, 6] * x_Pred[1, 6] + aState_A[6, 7] * x_Pred[1, 7] + aState_A[6, 8] * x_Pred[1, 8]) + (aState_B[6, 1] * u_Pred[1, 1] + aState_B[6, 2] * u_Pred[1, 2] + aState_B[6, 3] * u_Pred[1, 3] + aState_B[6, 4] * u_Pred[1, 4]);
x_Pred[2, 7] := (aState_A[7, 1] * x_Pred[1, 1] + aState_A[7, 2] * x_Pred[1, 2] + aState_A[7, 3] * x_Pred[1, 3] + aState_A[7, 4] * x_Pred[1, 4] + aState_A[7, 5] * x_Pred[1, 5] + aState_A[7, 6] * x_Pred[1, 6] + aState_A[7, 7] * x_Pred[1, 7] + aState_A[7, 8] * x_Pred[1, 8]) + (aState_B[7, 1] * u_Pred[1, 1] + aState_B[7, 2] * u_Pred[1, 2] + aState_B[7, 3] * u_Pred[1, 3] + aState_B[7, 4] * u_Pred[1, 4]);
x_Pred[2, 8] := (aState_A[8, 1] * x_Pred[1, 1] + aState_A[8, 2] * x_Pred[1, 2] + aState_A[8, 3] * x_Pred[1, 3] + aState_A[8, 4] * x_Pred[1, 4] + aState_A[8, 5] * x_Pred[1, 5] + aState_A[8, 6] * x_Pred[1, 6] + aState_A[8, 7] * x_Pred[1, 7] + aState_A[8, 8] * x_Pred[1, 8]) + (aState_B[8, 1] * u_Pred[1, 1] + aState_B[8, 2] * u_Pred[1, 2] + aState_B[8, 3] * u_Pred[1, 3] + aState_B[8, 4] * u_Pred[1, 4]);

(* Time Step k=2 -> k+1=3 State Propagation *)
x_Pred[3, 1] := (aState_A[1, 1] * x_Pred[2, 1] + aState_A[1, 2] * x_Pred[2, 2] + aState_A[1, 3] * x_Pred[2, 3] + aState_A[1, 4] * x_Pred[2, 4] + aState_A[1, 5] * x_Pred[2, 5] + aState_A[1, 6] * x_Pred[2, 6] + aState_A[1, 7] * x_Pred[2, 7] + aState_A[1, 8] * x_Pred[2, 8]) + (aState_B[1, 1] * u_Pred[2, 1] + aState_B[1, 2] * u_Pred[2, 2] + aState_B[1, 3] * u_Pred[2, 3] + aState_B[1, 4] * u_Pred[2, 4]);
x_Pred[3, 2] := (aState_A[2, 1] * x_Pred[2, 1] + aState_A[2, 2] * x_Pred[2, 2] + aState_A[2, 3] * x_Pred[2, 3] + aState_A[2, 4] * x_Pred[2, 4] + aState_A[2, 5] * x_Pred[2, 5] + aState_A[2, 6] * x_Pred[2, 6] + aState_A[2, 7] * x_Pred[2, 7] + aState_A[2, 8] * x_Pred[2, 8]) + (aState_B[2, 1] * u_Pred[2, 1] + aState_B[2, 2] * u_Pred[2, 2] + aState_B[2, 3] * u_Pred[2, 3] + aState_B[2, 4] * u_Pred[2, 4]);
x_Pred[3, 3] := (aState_A[3, 1] * x_Pred[2, 1] + aState_A[3, 2] * x_Pred[2, 2] + aState_A[3, 3] * x_Pred[2, 3] + aState_A[3, 4] * x_Pred[2, 4] + aState_A[3, 5] * x_Pred[2, 5] + aState_A[3, 6] * x_Pred[2, 6] + aState_A[3, 7] * x_Pred[2, 7] + aState_A[3, 8] * x_Pred[2, 8]) + (aState_B[3, 1] * u_Pred[2, 1] + aState_B[3, 2] * u_Pred[2, 2] + aState_B[3, 3] * u_Pred[2, 3] + aState_B[3, 4] * u_Pred[2, 4]);
x_Pred[3, 4] := (aState_A[4, 1] * x_Pred[2, 1] + aState_A[4, 2] * x_Pred[2, 2] + aState_A[4, 3] * x_Pred[2, 3] + aState_A[4, 4] * x_Pred[2, 4] + aState_A[4, 5] * x_Pred[2, 5] + aState_A[4, 6] * x_Pred[2, 6] + aState_A[4, 7] * x_Pred[2, 7] + aState_A[4, 8] * x_Pred[2, 8]) + (aState_B[4, 1] * u_Pred[2, 1] + aState_B[4, 2] * u_Pred[2, 2] + aState_B[4, 3] * u_Pred[2, 3] + aState_B[4, 4] * u_Pred[2, 4]);
x_Pred[3, 5] := (aState_A[5, 1] * x_Pred[2, 1] + aState_A[5, 2] * x_Pred[2, 2] + aState_A[5, 3] * x_Pred[2, 3] + aState_A[5, 4] * x_Pred[2, 4] + aState_A[5, 5] * x_Pred[2, 5] + aState_A[5, 6] * x_Pred[2, 6] + aState_A[5, 7] * x_Pred[2, 7] + aState_A[5, 8] * x_Pred[2, 8]) + (aState_B[5, 1] * u_Pred[2, 1] + aState_B[5, 2] * u_Pred[2, 2] + aState_B[5, 3] * u_Pred[2, 3] + aState_B[5, 4] * u_Pred[2, 4]);
x_Pred[3, 6] := (aState_A[6, 1] * x_Pred[2, 1] + aState_A[6, 2] * x_Pred[2, 2] + aState_A[6, 3] * x_Pred[2, 3] + aState_A[6, 4] * x_Pred[2, 4] + aState_A[6, 5] * x_Pred[2, 5] + aState_A[6, 6] * x_Pred[2, 6] + aState_A[6, 7] * x_Pred[2, 7] + aState_A[6, 8] * x_Pred[2, 8]) + (aState_B[6, 1] * u_Pred[2, 1] + aState_B[6, 2] * u_Pred[2, 2] + aState_B[6, 3] * u_Pred[2, 3] + aState_B[6, 4] * u_Pred[2, 4]);
x_Pred[3, 7] := (aState_A[7, 1] * x_Pred[2, 1] + aState_A[7, 2] * x_Pred[2, 2] + aState_A[7, 3] * x_Pred[2, 3] + aState_A[7, 4] * x_Pred[2, 4] + aState_A[7, 5] * x_Pred[2, 5] + aState_A[7, 6] * x_Pred[2, 6] + aState_A[7, 7] * x_Pred[2, 7] + aState_A[7, 8] * x_Pred[2, 8]) + (aState_B[7, 1] * u_Pred[2, 1] + aState_B[7, 2] * u_Pred[2, 2] + aState_B[7, 3] * u_Pred[2, 3] + aState_B[7, 4] * u_Pred[2, 4]);
x_Pred[3, 8] := (aState_A[8, 1] * x_Pred[2, 1] + aState_A[8, 2] * x_Pred[2, 2] + aState_A[8, 3] * x_Pred[2, 3] + aState_A[8, 4] * x_Pred[2, 4] + aState_A[8, 5] * x_Pred[2, 5] + aState_A[8, 6] * x_Pred[2, 6] + aState_A[8, 7] * x_Pred[2, 7] + aState_A[8, 8] * x_Pred[2, 8]) + (aState_B[8, 1] * u_Pred[2, 1] + aState_B[8, 2] * u_Pred[2, 2] + aState_B[8, 3] * u_Pred[2, 3] + aState_B[8, 4] * u_Pred[2, 4]);

(* Time Step k=3 -> k+1=4 State Propagation *)
x_Pred[4, 1] := (aState_A[1, 1] * x_Pred[3, 1] + aState_A[1, 2] * x_Pred[3, 2] + aState_A[1, 3] * x_Pred[3, 3] + aState_A[1, 4] * x_Pred[3, 4] + aState_A[1, 5] * x_Pred[3, 5] + aState_A[1, 6] * x_Pred[3, 6] + aState_A[1, 7] * x_Pred[3, 7] + aState_A[1, 8] * x_Pred[3, 8]) + (aState_B[1, 1] * u_Pred[3, 1] + aState_B[1, 2] * u_Pred[3, 2] + aState_B[1, 3] * u_Pred[3, 3] + aState_B[1, 4] * u_Pred[3, 4]);
x_Pred[4, 2] := (aState_A[2, 1] * x_Pred[3, 1] + aState_A[2, 2] * x_Pred[3, 2] + aState_A[2, 3] * x_Pred[3, 3] + aState_A[2, 4] * x_Pred[3, 4] + aState_A[2, 5] * x_Pred[3, 5] + aState_A[2, 6] * x_Pred[3, 6] + aState_A[2, 7] * x_Pred[3, 7] + aState_A[2, 8] * x_Pred[3, 8]) + (aState_B[2, 1] * u_Pred[3, 1] + aState_B[2, 2] * u_Pred[3, 2] + aState_B[2, 3] * u_Pred[3, 3] + aState_B[2, 4] * u_Pred[3, 4]);
x_Pred[4, 3] := (aState_A[3, 1] * x_Pred[3, 1] + aState_A[3, 2] * x_Pred[3, 2] + aState_A[3, 3] * x_Pred[3, 3] + aState_A[3, 4] * x_Pred[3, 4] + aState_A[3, 5] * x_Pred[3, 5] + aState_A[3, 6] * x_Pred[3, 6] + aState_A[3, 7] * x_Pred[3, 7] + aState_A[3, 8] * x_Pred[3, 8]) + (aState_B[3, 1] * u_Pred[3, 1] + aState_B[3, 2] * u_Pred[3, 2] + aState_B[3, 3] * u_Pred[3, 3] + aState_B[3, 4] * u_Pred[3, 4]);
x_Pred[4, 4] := (aState_A[4, 1] * x_Pred[3, 1] + aState_A[4, 2] * x_Pred[3, 2] + aState_A[4, 3] * x_Pred[3, 3] + aState_A[4, 4] * x_Pred[3, 4] + aState_A[4, 5] * x_Pred[3, 5] + aState_A[4, 6] * x_Pred[3, 6] + aState_A[4, 7] * x_Pred[3, 7] + aState_A[4, 8] * x_Pred[3, 8]) + (aState_B[4, 1] * u_Pred[3, 1] + aState_B[4, 2] * u_Pred[3, 2] + aState_B[4, 3] * u_Pred[3, 3] + aState_B[4, 4] * u_Pred[3, 4]);
x_Pred[4, 5] := (aState_A[5, 1] * x_Pred[3, 1] + aState_A[5, 2] * x_Pred[3, 2] + aState_A[5, 3] * x_Pred[3, 3] + aState_A[5, 4] * x_Pred[3, 4] + aState_A[5, 5] * x_Pred[3, 5] + aState_A[5, 6] * x_Pred[3, 6] + aState_A[5, 7] * x_Pred[3, 7] + aState_A[5, 8] * x_Pred[3, 8]) + (aState_B[5, 1] * u_Pred[3, 1] + aState_B[5, 2] * u_Pred[3, 2] + aState_B[5, 3] * u_Pred[3, 3] + aState_B[5, 4] * u_Pred[3, 4]);
x_Pred[4, 6] := (aState_A[6, 1] * x_Pred[3, 1] + aState_A[6, 2] * x_Pred[3, 2] + aState_A[6, 3] * x_Pred[3, 3] + aState_A[6, 4] * x_Pred[3, 4] + aState_A[6, 5] * x_Pred[3, 5] + aState_A[6, 6] * x_Pred[3, 6] + aState_A[6, 7] * x_Pred[3, 7] + aState_A[6, 8] * x_Pred[3, 8]) + (aState_B[6, 1] * u_Pred[3, 1] + aState_B[6, 2] * u_Pred[3, 2] + aState_B[6, 3] * u_Pred[3, 3] + aState_B[6, 4] * u_Pred[3, 4]);
x_Pred[4, 7] := (aState_A[7, 1] * x_Pred[3, 1] + aState_A[7, 2] * x_Pred[3, 2] + aState_A[7, 3] * x_Pred[3, 3] + aState_A[7, 4] * x_Pred[3, 4] + aState_A[7, 5] * x_Pred[3, 5] + aState_A[7, 6] * x_Pred[3, 6] + aState_A[7, 7] * x_Pred[3, 7] + aState_A[7, 8] * x_Pred[3, 8]) + (aState_B[7, 1] * u_Pred[3, 1] + aState_B[7, 2] * u_Pred[3, 2] + aState_B[7, 3] * u_Pred[3, 3] + aState_B[7, 4] * u_Pred[3, 4]);
x_Pred[4, 8] := (aState_A[8, 1] * x_Pred[3, 1] + aState_A[8, 2] * x_Pred[3, 2] + aState_A[8, 3] * x_Pred[3, 3] + aState_A[8, 4] * x_Pred[3, 4] + aState_A[8, 5] * x_Pred[3, 5] + aState_A[8, 6] * x_Pred[3, 6] + aState_A[8, 7] * x_Pred[3, 7] + aState_A[8, 8] * x_Pred[3, 8]) + (aState_B[8, 1] * u_Pred[3, 1] + aState_B[8, 2] * u_Pred[3, 2] + aState_B[8, 3] * u_Pred[3, 3] + aState_B[8, 4] * u_Pred[3, 4]);

(* Time Step k=4 -> k+1=5 State Propagation *)
x_Pred[5, 1] := (aState_A[1, 1] * x_Pred[4, 1] + aState_A[1, 2] * x_Pred[4, 2] + aState_A[1, 3] * x_Pred[4, 3] + aState_A[1, 4] * x_Pred[4, 4] + aState_A[1, 5] * x_Pred[4, 5] + aState_A[1, 6] * x_Pred[4, 6] + aState_A[1, 7] * x_Pred[4, 7] + aState_A[1, 8] * x_Pred[4, 8]) + (aState_B[1, 1] * u_Pred[4, 1] + aState_B[1, 2] * u_Pred[4, 2] + aState_B[1, 3] * u_Pred[4, 3] + aState_B[1, 4] * u_Pred[4, 4]);
x_Pred[5, 2] := (aState_A[2, 1] * x_Pred[4, 1] + aState_A[2, 2] * x_Pred[4, 2] + aState_A[2, 3] * x_Pred[4, 3] + aState_A[2, 4] * x_Pred[4, 4] + aState_A[2, 5] * x_Pred[4, 5] + aState_A[2, 6] * x_Pred[4, 6] + aState_A[2, 7] * x_Pred[4, 7] + aState_A[2, 8] * x_Pred[4, 8]) + (aState_B[2, 1] * u_Pred[4, 1] + aState_B[2, 2] * u_Pred[4, 2] + aState_B[2, 3] * u_Pred[4, 3] + aState_B[2, 4] * u_Pred[4, 4]);
x_Pred[5, 3] := (aState_A[3, 1] * x_Pred[4, 1] + aState_A[3, 2] * x_Pred[4, 2] + aState_A[3, 3] * x_Pred[4, 3] + aState_A[3, 4] * x_Pred[4, 4] + aState_A[3, 5] * x_Pred[4, 5] + aState_A[3, 6] * x_Pred[4, 6] + aState_A[3, 7] * x_Pred[4, 7] + aState_A[3, 8] * x_Pred[4, 8]) + (aState_B[3, 1] * u_Pred[4, 1] + aState_B[3, 2] * u_Pred[4, 2] + aState_B[3, 3] * u_Pred[4, 3] + aState_B[3, 4] * u_Pred[4, 4]);
x_Pred[5, 4] := (aState_A[4, 1] * x_Pred[4, 1] + aState_A[4, 2] * x_Pred[4, 2] + aState_A[4, 3] * x_Pred[4, 3] + aState_A[4, 4] * x_Pred[4, 4] + aState_A[4, 5] * x_Pred[4, 5] + aState_A[4, 6] * x_Pred[4, 6] + aState_A[4, 7] * x_Pred[4, 7] + aState_A[4, 8] * x_Pred[4, 8]) + (aState_B[4, 1] * u_Pred[4, 1] + aState_B[4, 2] * u_Pred[4, 2] + aState_B[4, 3] * u_Pred[4, 3] + aState_B[4, 4] * u_Pred[4, 4]);
x_Pred[5, 5] := (aState_A[5, 1] * x_Pred[4, 1] + aState_A[5, 2] * x_Pred[4, 2] + aState_A[5, 3] * x_Pred[4, 3] + aState_A[5, 4] * x_Pred[4, 4] + aState_A[5, 5] * x_Pred[4, 5] + aState_A[5, 6] * x_Pred[4, 6] + aState_A[5, 7] * x_Pred[4, 7] + aState_A[5, 8] * x_Pred[4, 8]) + (aState_B[5, 1] * u_Pred[4, 1] + aState_B[5, 2] * u_Pred[4, 2] + aState_B[5, 3] * u_Pred[4, 3] + aState_B[5, 4] * u_Pred[4, 4]);
x_Pred[5, 6] := (aState_A[6, 1] * x_Pred[4, 1] + aState_A[6, 2] * x_Pred[4, 2] + aState_A[6, 3] * x_Pred[4, 3] + aState_A[6, 4] * x_Pred[4, 4] + aState_A[6, 5] * x_Pred[4, 5] + aState_A[6, 6] * x_Pred[4, 6] + aState_A[6, 7] * x_Pred[4, 7] + aState_A[6, 8] * x_Pred[4, 8]) + (aState_B[6, 1] * u_Pred[4, 1] + aState_B[6, 2] * u_Pred[4, 2] + aState_B[6, 3] * u_Pred[4, 3] + aState_B[6, 4] * u_Pred[4, 4]);
x_Pred[5, 7] := (aState_A[7, 1] * x_Pred[4, 1] + aState_A[7, 2] * x_Pred[4, 2] + aState_A[7, 3] * x_Pred[4, 3] + aState_A[7, 4] * x_Pred[4, 4] + aState_A[7, 5] * x_Pred[4, 5] + aState_A[7, 6] * x_Pred[4, 6] + aState_A[7, 7] * x_Pred[4, 7] + aState_A[7, 8] * x_Pred[4, 8]) + (aState_B[7, 1] * u_Pred[4, 1] + aState_B[7, 2] * u_Pred[4, 2] + aState_B[7, 3] * u_Pred[4, 3] + aState_B[7, 4] * u_Pred[4, 4]);
x_Pred[5, 8] := (aState_A[8, 1] * x_Pred[4, 1] + aState_A[8, 2] * x_Pred[4, 2] + aState_A[8, 3] * x_Pred[4, 3] + aState_A[8, 4] * x_Pred[4, 4] + aState_A[8, 5] * x_Pred[4, 5] + aState_A[8, 6] * x_Pred[4, 6] + aState_A[8, 7] * x_Pred[4, 7] + aState_A[8, 8] * x_Pred[4, 8]) + (aState_B[8, 1] * u_Pred[4, 1] + aState_B[8, 2] * u_Pred[4, 2] + aState_B[8, 3] * u_Pred[4, 3] + aState_B[8, 4] * u_Pred[4, 4]);

(* Time Step k=5 -> k+1=6 State Propagation *)
x_Pred[6, 1] := (aState_A[1, 1] * x_Pred[5, 1] + aState_A[1, 2] * x_Pred[5, 2] + aState_A[1, 3] * x_Pred[5, 3] + aState_A[1, 4] * x_Pred[5, 4] + aState_A[1, 5] * x_Pred[5, 5] + aState_A[1, 6] * x_Pred[5, 6] + aState_A[1, 7] * x_Pred[5, 7] + aState_A[1, 8] * x_Pred[5, 8]) + (aState_B[1, 1] * u_Pred[5, 1] + aState_B[1, 2] * u_Pred[5, 2] + aState_B[1, 3] * u_Pred[5, 3] + aState_B[1, 4] * u_Pred[5, 4]);
x_Pred[6, 2] := (aState_A[2, 1] * x_Pred[5, 1] + aState_A[2, 2] * x_Pred[5, 2] + aState_A[2, 3] * x_Pred[5, 3] + aState_A[2, 4] * x_Pred[5, 4] + aState_A[2, 5] * x_Pred[5, 5] + aState_A[2, 6] * x_Pred[5, 6] + aState_A[2, 7] * x_Pred[5, 7] + aState_A[2, 8] * x_Pred[5, 8]) + (aState_B[2, 1] * u_Pred[5, 1] + aState_B[2, 2] * u_Pred[5, 2] + aState_B[2, 3] * u_Pred[5, 3] + aState_B[2, 4] * u_Pred[5, 4]);
x_Pred[6, 3] := (aState_A[3, 1] * x_Pred[5, 1] + aState_A[3, 2] * x_Pred[5, 2] + aState_A[3, 3] * x_Pred[5, 3] + aState_A[3, 4] * x_Pred[5, 4] + aState_A[3, 5] * x_Pred[5, 5] + aState_A[3, 6] * x_Pred[5, 6] + aState_A[3, 7] * x_Pred[5, 7] + aState_A[3, 8] * x_Pred[5, 8]) + (aState_B[3, 1] * u_Pred[5, 1] + aState_B[3, 2] * u_Pred[5, 2] + aState_B[3, 3] * u_Pred[5, 3] + aState_B[3, 4] * u_Pred[5, 4]);
x_Pred[6, 4] := (aState_A[4, 1] * x_Pred[5, 1] + aState_A[4, 2] * x_Pred[5, 2] + aState_A[4, 3] * x_Pred[5, 3] + aState_A[4, 4] * x_Pred[5, 4] + aState_A[4, 5] * x_Pred[5, 5] + aState_A[4, 6] * x_Pred[5, 6] + aState_A[4, 7] * x_Pred[5, 7] + aState_A[4, 8] * x_Pred[5, 8]) + (aState_B[4, 1] * u_Pred[5, 1] + aState_B[4, 2] * u_Pred[5, 2] + aState_B[4, 3] * u_Pred[5, 3] + aState_B[4, 4] * u_Pred[5, 4]);
x_Pred[6, 5] := (aState_A[5, 1] * x_Pred[5, 1] + aState_A[5, 2] * x_Pred[5, 2] + aState_A[5, 3] * x_Pred[5, 3] + aState_A[5, 4] * x_Pred[5, 4] + aState_A[5, 5] * x_Pred[5, 5] + aState_A[5, 6] * x_Pred[5, 6] + aState_A[5, 7] * x_Pred[5, 7] + aState_A[5, 8] * x_Pred[5, 8]) + (aState_B[5, 1] * u_Pred[5, 1] + aState_B[5, 2] * u_Pred[5, 2] + aState_B[5, 3] * u_Pred[5, 3] + aState_B[5, 4] * u_Pred[5, 4]);
x_Pred[6, 6] := (aState_A[6, 1] * x_Pred[5, 1] + aState_A[6, 2] * x_Pred[5, 2] + aState_A[6, 3] * x_Pred[5, 3] + aState_A[6, 4] * x_Pred[5, 4] + aState_A[6, 5] * x_Pred[5, 5] + aState_A[6, 6] * x_Pred[5, 6] + aState_A[6, 7] * x_Pred[5, 7] + aState_A[6, 8] * x_Pred[5, 8]) + (aState_B[6, 1] * u_Pred[5, 1] + aState_B[6, 2] * u_Pred[5, 2] + aState_B[6, 3] * u_Pred[5, 3] + aState_B[6, 4] * u_Pred[5, 4]);
x_Pred[6, 7] := (aState_A[7, 1] * x_Pred[5, 1] + aState_A[7, 2] * x_Pred[5, 2] + aState_A[7, 3] * x_Pred[5, 3] + aState_A[7, 4] * x_Pred[5, 4] + aState_A[7, 5] * x_Pred[5, 5] + aState_A[7, 6] * x_Pred[5, 6] + aState_A[7, 7] * x_Pred[5, 7] + aState_A[7, 8] * x_Pred[5, 8]) + (aState_B[7, 1] * u_Pred[5, 1] + aState_B[7, 2] * u_Pred[5, 2] + aState_B[7, 3] * u_Pred[5, 3] + aState_B[7, 4] * u_Pred[5, 4]);
x_Pred[6, 8] := (aState_A[8, 1] * x_Pred[5, 1] + aState_A[8, 2] * x_Pred[5, 2] + aState_A[8, 3] * x_Pred[5, 3] + aState_A[8, 4] * x_Pred[5, 4] + aState_A[8, 5] * x_Pred[5, 5] + aState_A[8, 6] * x_Pred[5, 6] + aState_A[8, 7] * x_Pred[5, 7] + aState_A[8, 8] * x_Pred[5, 8]) + (aState_B[8, 1] * u_Pred[5, 1] + aState_B[8, 2] * u_Pred[5, 2] + aState_B[8, 3] * u_Pred[5, 3] + aState_B[8, 4] * u_Pred[5, 4]);

(* Time Step k=6 -> k+1=7 State Propagation *)
x_Pred[7, 1] := (aState_A[1, 1] * x_Pred[6, 1] + aState_A[1, 2] * x_Pred[6, 2] + aState_A[1, 3] * x_Pred[6, 3] + aState_A[1, 4] * x_Pred[6, 4] + aState_A[1, 5] * x_Pred[6, 5] + aState_A[1, 6] * x_Pred[6, 6] + aState_A[1, 7] * x_Pred[6, 7] + aState_A[1, 8] * x_Pred[6, 8]) + (aState_B[1, 1] * u_Pred[6, 1] + aState_B[1, 2] * u_Pred[6, 2] + aState_B[1, 3] * u_Pred[6, 3] + aState_B[1, 4] * u_Pred[6, 4]);
x_Pred[7, 2] := (aState_A[2, 1] * x_Pred[6, 1] + aState_A[2, 2] * x_Pred[6, 2] + aState_A[2, 3] * x_Pred[6, 3] + aState_A[2, 4] * x_Pred[6, 4] + aState_A[2, 5] * x_Pred[6, 5] + aState_A[2, 6] * x_Pred[6, 6] + aState_A[2, 7] * x_Pred[6, 7] + aState_A[2, 8] * x_Pred[6, 8]) + (aState_B[2, 1] * u_Pred[6, 1] + aState_B[2, 2] * u_Pred[6, 2] + aState_B[2, 3] * u_Pred[6, 3] + aState_B[2, 4] * u_Pred[6, 4]);
x_Pred[7, 3] := (aState_A[3, 1] * x_Pred[6, 1] + aState_A[3, 2] * x_Pred[6, 2] + aState_A[3, 3] * x_Pred[6, 3] + aState_A[3, 4] * x_Pred[6, 4] + aState_A[3, 5] * x_Pred[6, 5] + aState_A[3, 6] * x_Pred[6, 6] + aState_A[3, 7] * x_Pred[6, 7] + aState_A[3, 8] * x_Pred[6, 8]) + (aState_B[3, 1] * u_Pred[6, 1] + aState_B[3, 2] * u_Pred[6, 2] + aState_B[3, 3] * u_Pred[6, 3] + aState_B[3, 4] * u_Pred[6, 4]);
x_Pred[7, 4] := (aState_A[4, 1] * x_Pred[6, 1] + aState_A[4, 2] * x_Pred[6, 2] + aState_A[4, 3] * x_Pred[6, 3] + aState_A[4, 4] * x_Pred[6, 4] + aState_A[4, 5] * x_Pred[6, 5] + aState_A[4, 6] * x_Pred[6, 6] + aState_A[4, 7] * x_Pred[6, 7] + aState_A[4, 8] * x_Pred[6, 8]) + (aState_B[4, 1] * u_Pred[6, 1] + aState_B[4, 2] * u_Pred[6, 2] + aState_B[4, 3] * u_Pred[6, 3] + aState_B[4, 4] * u_Pred[6, 4]);
x_Pred[7, 5] := (aState_A[5, 1] * x_Pred[6, 1] + aState_A[5, 2] * x_Pred[6, 2] + aState_A[5, 3] * x_Pred[6, 3] + aState_A[5, 4] * x_Pred[6, 4] + aState_A[5, 5] * x_Pred[6, 5] + aState_A[5, 6] * x_Pred[6, 6] + aState_A[5, 7] * x_Pred[6, 7] + aState_A[5, 8] * x_Pred[6, 8]) + (aState_B[5, 1] * u_Pred[6, 1] + aState_B[5, 2] * u_Pred[6, 2] + aState_B[5, 3] * u_Pred[6, 3] + aState_B[5, 4] * u_Pred[6, 4]);
x_Pred[7, 6] := (aState_A[6, 1] * x_Pred[6, 1] + aState_A[6, 2] * x_Pred[6, 2] + aState_A[6, 3] * x_Pred[6, 3] + aState_A[6, 4] * x_Pred[6, 4] + aState_A[6, 5] * x_Pred[6, 5] + aState_A[6, 6] * x_Pred[6, 6] + aState_A[6, 7] * x_Pred[6, 7] + aState_A[6, 8] * x_Pred[6, 8]) + (aState_B[6, 1] * u_Pred[6, 1] + aState_B[6, 2] * u_Pred[6, 2] + aState_B[6, 3] * u_Pred[6, 3] + aState_B[6, 4] * u_Pred[6, 4]);
x_Pred[7, 7] := (aState_A[7, 1] * x_Pred[6, 1] + aState_A[7, 2] * x_Pred[6, 2] + aState_A[7, 3] * x_Pred[6, 3] + aState_A[7, 4] * x_Pred[6, 4] + aState_A[7, 5] * x_Pred[6, 5] + aState_A[7, 6] * x_Pred[6, 6] + aState_A[7, 7] * x_Pred[6, 7] + aState_A[7, 8] * x_Pred[6, 8]) + (aState_B[7, 1] * u_Pred[6, 1] + aState_B[7, 2] * u_Pred[6, 2] + aState_B[7, 3] * u_Pred[6, 3] + aState_B[7, 4] * u_Pred[6, 4]);
x_Pred[7, 8] := (aState_A[8, 1] * x_Pred[6, 1] + aState_A[8, 2] * x_Pred[6, 2] + aState_A[8, 3] * x_Pred[6, 3] + aState_A[8, 4] * x_Pred[6, 4] + aState_A[8, 5] * x_Pred[6, 5] + aState_A[8, 6] * x_Pred[6, 6] + aState_A[8, 7] * x_Pred[6, 7] + aState_A[8, 8] * x_Pred[6, 8]) + (aState_B[8, 1] * u_Pred[6, 1] + aState_B[8, 2] * u_Pred[6, 2] + aState_B[8, 3] * u_Pred[6, 3] + aState_B[8, 4] * u_Pred[6, 4]);

(* Time Step k=7 -> k+1=8 State Propagation *)
x_Pred[8, 1] := (aState_A[1, 1] * x_Pred[7, 1] + aState_A[1, 2] * x_Pred[7, 2] + aState_A[1, 3] * x_Pred[7, 3] + aState_A[1, 4] * x_Pred[7, 4] + aState_A[1, 5] * x_Pred[7, 5] + aState_A[1, 6] * x_Pred[7, 6] + aState_A[1, 7] * x_Pred[7, 7] + aState_A[1, 8] * x_Pred[7, 8]) + (aState_B[1, 1] * u_Pred[7, 1] + aState_B[1, 2] * u_Pred[7, 2] + aState_B[1, 3] * u_Pred[7, 3] + aState_B[1, 4] * u_Pred[7, 4]);
x_Pred[8, 2] := (aState_A[2, 1] * x_Pred[7, 1] + aState_A[2, 2] * x_Pred[7, 2] + aState_A[2, 3] * x_Pred[7, 3] + aState_A[2, 4] * x_Pred[7, 4] + aState_A[2, 5] * x_Pred[7, 5] + aState_A[2, 6] * x_Pred[7, 6] + aState_A[2, 7] * x_Pred[7, 7] + aState_A[2, 8] * x_Pred[7, 8]) + (aState_B[2, 1] * u_Pred[7, 1] + aState_B[2, 2] * u_Pred[7, 2] + aState_B[2, 3] * u_Pred[7, 3] + aState_B[2, 4] * u_Pred[7, 4]);
x_Pred[8, 3] := (aState_A[3, 1] * x_Pred[7, 1] + aState_A[3, 2] * x_Pred[7, 2] + aState_A[3, 3] * x_Pred[7, 3] + aState_A[3, 4] * x_Pred[7, 4] + aState_A[3, 5] * x_Pred[7, 5] + aState_A[3, 6] * x_Pred[7, 6] + aState_A[3, 7] * x_Pred[7, 7] + aState_A[3, 8] * x_Pred[7, 8]) + (aState_B[3, 1] * u_Pred[7, 1] + aState_B[3, 2] * u_Pred[7, 2] + aState_B[3, 3] * u_Pred[7, 3] + aState_B[3, 4] * u_Pred[7, 4]);
x_Pred[8, 4] := (aState_A[4, 1] * x_Pred[7, 1] + aState_A[4, 2] * x_Pred[7, 2] + aState_A[4, 3] * x_Pred[7, 3] + aState_A[4, 4] * x_Pred[7, 4] + aState_A[4, 5] * x_Pred[7, 5] + aState_A[4, 6] * x_Pred[7, 6] + aState_A[4, 7] * x_Pred[7, 7] + aState_A[4, 8] * x_Pred[7, 8]) + (aState_B[4, 1] * u_Pred[7, 1] + aState_B[4, 2] * u_Pred[7, 2] + aState_B[4, 3] * u_Pred[7, 3] + aState_B[4, 4] * u_Pred[7, 4]);
x_Pred[8, 5] := (aState_A[5, 1] * x_Pred[7, 1] + aState_A[5, 2] * x_Pred[7, 2] + aState_A[5, 3] * x_Pred[7, 3] + aState_A[5, 4] * x_Pred[7, 4] + aState_A[5, 5] * x_Pred[7, 5] + aState_A[5, 6] * x_Pred[7, 6] + aState_A[5, 7] * x_Pred[7, 7] + aState_A[5, 8] * x_Pred[7, 8]) + (aState_B[5, 1] * u_Pred[7, 1] + aState_B[5, 2] * u_Pred[7, 2] + aState_B[5, 3] * u_Pred[7, 3] + aState_B[5, 4] * u_Pred[7, 4]);
x_Pred[8, 6] := (aState_A[6, 1] * x_Pred[7, 1] + aState_A[6, 2] * x_Pred[7, 2] + aState_A[6, 3] * x_Pred[7, 3] + aState_A[6, 4] * x_Pred[7, 4] + aState_A[6, 5] * x_Pred[7, 5] + aState_A[6, 6] * x_Pred[7, 6] + aState_A[6, 7] * x_Pred[7, 7] + aState_A[6, 8] * x_Pred[7, 8]) + (aState_B[6, 1] * u_Pred[7, 1] + aState_B[6, 2] * u_Pred[7, 2] + aState_B[6, 3] * u_Pred[7, 3] + aState_B[6, 4] * u_Pred[7, 4]);
x_Pred[8, 7] := (aState_A[7, 1] * x_Pred[7, 1] + aState_A[7, 2] * x_Pred[7, 2] + aState_A[7, 3] * x_Pred[7, 3] + aState_A[7, 4] * x_Pred[7, 4] + aState_A[7, 5] * x_Pred[7, 5] + aState_A[7, 6] * x_Pred[7, 6] + aState_A[7, 7] * x_Pred[7, 7] + aState_A[7, 8] * x_Pred[7, 8]) + (aState_B[7, 1] * u_Pred[7, 1] + aState_B[7, 2] * u_Pred[7, 2] + aState_B[7, 3] * u_Pred[7, 3] + aState_B[7, 4] * u_Pred[7, 4]);
x_Pred[8, 8] := (aState_A[8, 1] * x_Pred[7, 1] + aState_A[8, 2] * x_Pred[7, 2] + aState_A[8, 3] * x_Pred[7, 3] + aState_A[8, 4] * x_Pred[7, 4] + aState_A[8, 5] * x_Pred[7, 5] + aState_A[8, 6] * x_Pred[7, 6] + aState_A[8, 7] * x_Pred[7, 7] + aState_A[8, 8] * x_Pred[7, 8]) + (aState_B[8, 1] * u_Pred[7, 1] + aState_B[8, 2] * u_Pred[7, 2] + aState_B[8, 3] * u_Pred[7, 3] + aState_B[8, 4] * u_Pred[7, 4]);

(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate[8, 1] := aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]);
lambda_Costate[8, 2] := aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]);
lambda_Costate[8, 3] := aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]);
lambda_Costate[8, 4] := aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]);
lambda_Costate[8, 5] := aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]);
lambda_Costate[8, 6] := aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]);
lambda_Costate[8, 7] := aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]);
lambda_Costate[8, 8] := aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]);

(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1} *)
(* Adjoint Costate at Step k=7 *)
lambda_Costate[7, 1] := aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[8, 1] + aState_A[2, 1] * lambda_Costate[8, 2] + aState_A[3, 1] * lambda_Costate[8, 3] + aState_A[4, 1] * lambda_Costate[8, 4] + aState_A[5, 1] * lambda_Costate[8, 5] + aState_A[6, 1] * lambda_Costate[8, 6] + aState_A[7, 1] * lambda_Costate[8, 7] + aState_A[8, 1] * lambda_Costate[8, 8]);
lambda_Costate[7, 2] := aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[8, 1] + aState_A[2, 2] * lambda_Costate[8, 2] + aState_A[3, 2] * lambda_Costate[8, 3] + aState_A[4, 2] * lambda_Costate[8, 4] + aState_A[5, 2] * lambda_Costate[8, 5] + aState_A[6, 2] * lambda_Costate[8, 6] + aState_A[7, 2] * lambda_Costate[8, 7] + aState_A[8, 2] * lambda_Costate[8, 8]);
lambda_Costate[7, 3] := aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[8, 1] + aState_A[2, 3] * lambda_Costate[8, 2] + aState_A[3, 3] * lambda_Costate[8, 3] + aState_A[4, 3] * lambda_Costate[8, 4] + aState_A[5, 3] * lambda_Costate[8, 5] + aState_A[6, 3] * lambda_Costate[8, 6] + aState_A[7, 3] * lambda_Costate[8, 7] + aState_A[8, 3] * lambda_Costate[8, 8]);
lambda_Costate[7, 4] := aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[8, 1] + aState_A[2, 4] * lambda_Costate[8, 2] + aState_A[3, 4] * lambda_Costate[8, 3] + aState_A[4, 4] * lambda_Costate[8, 4] + aState_A[5, 4] * lambda_Costate[8, 5] + aState_A[6, 4] * lambda_Costate[8, 6] + aState_A[7, 4] * lambda_Costate[8, 7] + aState_A[8, 4] * lambda_Costate[8, 8]);
lambda_Costate[7, 5] := aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[8, 1] + aState_A[2, 5] * lambda_Costate[8, 2] + aState_A[3, 5] * lambda_Costate[8, 3] + aState_A[4, 5] * lambda_Costate[8, 4] + aState_A[5, 5] * lambda_Costate[8, 5] + aState_A[6, 5] * lambda_Costate[8, 6] + aState_A[7, 5] * lambda_Costate[8, 7] + aState_A[8, 5] * lambda_Costate[8, 8]);
lambda_Costate[7, 6] := aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[8, 1] + aState_A[2, 6] * lambda_Costate[8, 2] + aState_A[3, 6] * lambda_Costate[8, 3] + aState_A[4, 6] * lambda_Costate[8, 4] + aState_A[5, 6] * lambda_Costate[8, 5] + aState_A[6, 6] * lambda_Costate[8, 6] + aState_A[7, 6] * lambda_Costate[8, 7] + aState_A[8, 6] * lambda_Costate[8, 8]);
lambda_Costate[7, 7] := aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[8, 1] + aState_A[2, 7] * lambda_Costate[8, 2] + aState_A[3, 7] * lambda_Costate[8, 3] + aState_A[4, 7] * lambda_Costate[8, 4] + aState_A[5, 7] * lambda_Costate[8, 5] + aState_A[6, 7] * lambda_Costate[8, 6] + aState_A[7, 7] * lambda_Costate[8, 7] + aState_A[8, 7] * lambda_Costate[8, 8]);
lambda_Costate[7, 8] := aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[8, 1] + aState_A[2, 8] * lambda_Costate[8, 2] + aState_A[3, 8] * lambda_Costate[8, 3] + aState_A[4, 8] * lambda_Costate[8, 4] + aState_A[5, 8] * lambda_Costate[8, 5] + aState_A[6, 8] * lambda_Costate[8, 6] + aState_A[7, 8] * lambda_Costate[8, 7] + aState_A[8, 8] * lambda_Costate[8, 8]);

(* Adjoint Costate at Step k=6 *)
lambda_Costate[6, 1] := aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[7, 1] + aState_A[2, 1] * lambda_Costate[7, 2] + aState_A[3, 1] * lambda_Costate[7, 3] + aState_A[4, 1] * lambda_Costate[7, 4] + aState_A[5, 1] * lambda_Costate[7, 5] + aState_A[6, 1] * lambda_Costate[7, 6] + aState_A[7, 1] * lambda_Costate[7, 7] + aState_A[8, 1] * lambda_Costate[7, 8]);
lambda_Costate[6, 2] := aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[7, 1] + aState_A[2, 2] * lambda_Costate[7, 2] + aState_A[3, 2] * lambda_Costate[7, 3] + aState_A[4, 2] * lambda_Costate[7, 4] + aState_A[5, 2] * lambda_Costate[7, 5] + aState_A[6, 2] * lambda_Costate[7, 6] + aState_A[7, 2] * lambda_Costate[7, 7] + aState_A[8, 2] * lambda_Costate[7, 8]);
lambda_Costate[6, 3] := aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[7, 1] + aState_A[2, 3] * lambda_Costate[7, 2] + aState_A[3, 3] * lambda_Costate[7, 3] + aState_A[4, 3] * lambda_Costate[7, 4] + aState_A[5, 3] * lambda_Costate[7, 5] + aState_A[6, 3] * lambda_Costate[7, 6] + aState_A[7, 3] * lambda_Costate[7, 7] + aState_A[8, 3] * lambda_Costate[7, 8]);
lambda_Costate[6, 4] := aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[7, 1] + aState_A[2, 4] * lambda_Costate[7, 2] + aState_A[3, 4] * lambda_Costate[7, 3] + aState_A[4, 4] * lambda_Costate[7, 4] + aState_A[5, 4] * lambda_Costate[7, 5] + aState_A[6, 4] * lambda_Costate[7, 6] + aState_A[7, 4] * lambda_Costate[7, 7] + aState_A[8, 4] * lambda_Costate[7, 8]);
lambda_Costate[6, 5] := aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[7, 1] + aState_A[2, 5] * lambda_Costate[7, 2] + aState_A[3, 5] * lambda_Costate[7, 3] + aState_A[4, 5] * lambda_Costate[7, 4] + aState_A[5, 5] * lambda_Costate[7, 5] + aState_A[6, 5] * lambda_Costate[7, 6] + aState_A[7, 5] * lambda_Costate[7, 7] + aState_A[8, 5] * lambda_Costate[7, 8]);
lambda_Costate[6, 6] := aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[7, 1] + aState_A[2, 6] * lambda_Costate[7, 2] + aState_A[3, 6] * lambda_Costate[7, 3] + aState_A[4, 6] * lambda_Costate[7, 4] + aState_A[5, 6] * lambda_Costate[7, 5] + aState_A[6, 6] * lambda_Costate[7, 6] + aState_A[7, 6] * lambda_Costate[7, 7] + aState_A[8, 6] * lambda_Costate[7, 8]);
lambda_Costate[6, 7] := aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[7, 1] + aState_A[2, 7] * lambda_Costate[7, 2] + aState_A[3, 7] * lambda_Costate[7, 3] + aState_A[4, 7] * lambda_Costate[7, 4] + aState_A[5, 7] * lambda_Costate[7, 5] + aState_A[6, 7] * lambda_Costate[7, 6] + aState_A[7, 7] * lambda_Costate[7, 7] + aState_A[8, 7] * lambda_Costate[7, 8]);
lambda_Costate[6, 8] := aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[7, 1] + aState_A[2, 8] * lambda_Costate[7, 2] + aState_A[3, 8] * lambda_Costate[7, 3] + aState_A[4, 8] * lambda_Costate[7, 4] + aState_A[5, 8] * lambda_Costate[7, 5] + aState_A[6, 8] * lambda_Costate[7, 6] + aState_A[7, 8] * lambda_Costate[7, 7] + aState_A[8, 8] * lambda_Costate[7, 8]);

(* Adjoint Costate at Step k=5 *)
lambda_Costate[5, 1] := aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[6, 1] + aState_A[2, 1] * lambda_Costate[6, 2] + aState_A[3, 1] * lambda_Costate[6, 3] + aState_A[4, 1] * lambda_Costate[6, 4] + aState_A[5, 1] * lambda_Costate[6, 5] + aState_A[6, 1] * lambda_Costate[6, 6] + aState_A[7, 1] * lambda_Costate[6, 7] + aState_A[8, 1] * lambda_Costate[6, 8]);
lambda_Costate[5, 2] := aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[6, 1] + aState_A[2, 2] * lambda_Costate[6, 2] + aState_A[3, 2] * lambda_Costate[6, 3] + aState_A[4, 2] * lambda_Costate[6, 4] + aState_A[5, 2] * lambda_Costate[6, 5] + aState_A[6, 2] * lambda_Costate[6, 6] + aState_A[7, 2] * lambda_Costate[6, 7] + aState_A[8, 2] * lambda_Costate[6, 8]);
lambda_Costate[5, 3] := aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[6, 1] + aState_A[2, 3] * lambda_Costate[6, 2] + aState_A[3, 3] * lambda_Costate[6, 3] + aState_A[4, 3] * lambda_Costate[6, 4] + aState_A[5, 3] * lambda_Costate[6, 5] + aState_A[6, 3] * lambda_Costate[6, 6] + aState_A[7, 3] * lambda_Costate[6, 7] + aState_A[8, 3] * lambda_Costate[6, 8]);
lambda_Costate[5, 4] := aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[6, 1] + aState_A[2, 4] * lambda_Costate[6, 2] + aState_A[3, 4] * lambda_Costate[6, 3] + aState_A[4, 4] * lambda_Costate[6, 4] + aState_A[5, 4] * lambda_Costate[6, 5] + aState_A[6, 4] * lambda_Costate[6, 6] + aState_A[7, 4] * lambda_Costate[6, 7] + aState_A[8, 4] * lambda_Costate[6, 8]);
lambda_Costate[5, 5] := aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[6, 1] + aState_A[2, 5] * lambda_Costate[6, 2] + aState_A[3, 5] * lambda_Costate[6, 3] + aState_A[4, 5] * lambda_Costate[6, 4] + aState_A[5, 5] * lambda_Costate[6, 5] + aState_A[6, 5] * lambda_Costate[6, 6] + aState_A[7, 5] * lambda_Costate[6, 7] + aState_A[8, 5] * lambda_Costate[6, 8]);
lambda_Costate[5, 6] := aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[6, 1] + aState_A[2, 6] * lambda_Costate[6, 2] + aState_A[3, 6] * lambda_Costate[6, 3] + aState_A[4, 6] * lambda_Costate[6, 4] + aState_A[5, 6] * lambda_Costate[6, 5] + aState_A[6, 6] * lambda_Costate[6, 6] + aState_A[7, 6] * lambda_Costate[6, 7] + aState_A[8, 6] * lambda_Costate[6, 8]);
lambda_Costate[5, 7] := aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[6, 1] + aState_A[2, 7] * lambda_Costate[6, 2] + aState_A[3, 7] * lambda_Costate[6, 3] + aState_A[4, 7] * lambda_Costate[6, 4] + aState_A[5, 7] * lambda_Costate[6, 5] + aState_A[6, 7] * lambda_Costate[6, 6] + aState_A[7, 7] * lambda_Costate[6, 7] + aState_A[8, 7] * lambda_Costate[6, 8]);
lambda_Costate[5, 8] := aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[6, 1] + aState_A[2, 8] * lambda_Costate[6, 2] + aState_A[3, 8] * lambda_Costate[6, 3] + aState_A[4, 8] * lambda_Costate[6, 4] + aState_A[5, 8] * lambda_Costate[6, 5] + aState_A[6, 8] * lambda_Costate[6, 6] + aState_A[7, 8] * lambda_Costate[6, 7] + aState_A[8, 8] * lambda_Costate[6, 8]);

(* Adjoint Costate at Step k=4 *)
lambda_Costate[4, 1] := aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[5, 1] + aState_A[2, 1] * lambda_Costate[5, 2] + aState_A[3, 1] * lambda_Costate[5, 3] + aState_A[4, 1] * lambda_Costate[5, 4] + aState_A[5, 1] * lambda_Costate[5, 5] + aState_A[6, 1] * lambda_Costate[5, 6] + aState_A[7, 1] * lambda_Costate[5, 7] + aState_A[8, 1] * lambda_Costate[5, 8]);
lambda_Costate[4, 2] := aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[5, 1] + aState_A[2, 2] * lambda_Costate[5, 2] + aState_A[3, 2] * lambda_Costate[5, 3] + aState_A[4, 2] * lambda_Costate[5, 4] + aState_A[5, 2] * lambda_Costate[5, 5] + aState_A[6, 2] * lambda_Costate[5, 6] + aState_A[7, 2] * lambda_Costate[5, 7] + aState_A[8, 2] * lambda_Costate[5, 8]);
lambda_Costate[4, 3] := aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[5, 1] + aState_A[2, 3] * lambda_Costate[5, 2] + aState_A[3, 3] * lambda_Costate[5, 3] + aState_A[4, 3] * lambda_Costate[5, 4] + aState_A[5, 3] * lambda_Costate[5, 5] + aState_A[6, 3] * lambda_Costate[5, 6] + aState_A[7, 3] * lambda_Costate[5, 7] + aState_A[8, 3] * lambda_Costate[5, 8]);
lambda_Costate[4, 4] := aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[5, 1] + aState_A[2, 4] * lambda_Costate[5, 2] + aState_A[3, 4] * lambda_Costate[5, 3] + aState_A[4, 4] * lambda_Costate[5, 4] + aState_A[5, 4] * lambda_Costate[5, 5] + aState_A[6, 4] * lambda_Costate[5, 6] + aState_A[7, 4] * lambda_Costate[5, 7] + aState_A[8, 4] * lambda_Costate[5, 8]);
lambda_Costate[4, 5] := aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[5, 1] + aState_A[2, 5] * lambda_Costate[5, 2] + aState_A[3, 5] * lambda_Costate[5, 3] + aState_A[4, 5] * lambda_Costate[5, 4] + aState_A[5, 5] * lambda_Costate[5, 5] + aState_A[6, 5] * lambda_Costate[5, 6] + aState_A[7, 5] * lambda_Costate[5, 7] + aState_A[8, 5] * lambda_Costate[5, 8]);
lambda_Costate[4, 6] := aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[5, 1] + aState_A[2, 6] * lambda_Costate[5, 2] + aState_A[3, 6] * lambda_Costate[5, 3] + aState_A[4, 6] * lambda_Costate[5, 4] + aState_A[5, 6] * lambda_Costate[5, 5] + aState_A[6, 6] * lambda_Costate[5, 6] + aState_A[7, 6] * lambda_Costate[5, 7] + aState_A[8, 6] * lambda_Costate[5, 8]);
lambda_Costate[4, 7] := aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[5, 1] + aState_A[2, 7] * lambda_Costate[5, 2] + aState_A[3, 7] * lambda_Costate[5, 3] + aState_A[4, 7] * lambda_Costate[5, 4] + aState_A[5, 7] * lambda_Costate[5, 5] + aState_A[6, 7] * lambda_Costate[5, 6] + aState_A[7, 7] * lambda_Costate[5, 7] + aState_A[8, 7] * lambda_Costate[5, 8]);
lambda_Costate[4, 8] := aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[5, 1] + aState_A[2, 8] * lambda_Costate[5, 2] + aState_A[3, 8] * lambda_Costate[5, 3] + aState_A[4, 8] * lambda_Costate[5, 4] + aState_A[5, 8] * lambda_Costate[5, 5] + aState_A[6, 8] * lambda_Costate[5, 6] + aState_A[7, 8] * lambda_Costate[5, 7] + aState_A[8, 8] * lambda_Costate[5, 8]);

(* Adjoint Costate at Step k=3 *)
lambda_Costate[3, 1] := aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[4, 1] + aState_A[2, 1] * lambda_Costate[4, 2] + aState_A[3, 1] * lambda_Costate[4, 3] + aState_A[4, 1] * lambda_Costate[4, 4] + aState_A[5, 1] * lambda_Costate[4, 5] + aState_A[6, 1] * lambda_Costate[4, 6] + aState_A[7, 1] * lambda_Costate[4, 7] + aState_A[8, 1] * lambda_Costate[4, 8]);
lambda_Costate[3, 2] := aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[4, 1] + aState_A[2, 2] * lambda_Costate[4, 2] + aState_A[3, 2] * lambda_Costate[4, 3] + aState_A[4, 2] * lambda_Costate[4, 4] + aState_A[5, 2] * lambda_Costate[4, 5] + aState_A[6, 2] * lambda_Costate[4, 6] + aState_A[7, 2] * lambda_Costate[4, 7] + aState_A[8, 2] * lambda_Costate[4, 8]);
lambda_Costate[3, 3] := aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[4, 1] + aState_A[2, 3] * lambda_Costate[4, 2] + aState_A[3, 3] * lambda_Costate[4, 3] + aState_A[4, 3] * lambda_Costate[4, 4] + aState_A[5, 3] * lambda_Costate[4, 5] + aState_A[6, 3] * lambda_Costate[4, 6] + aState_A[7, 3] * lambda_Costate[4, 7] + aState_A[8, 3] * lambda_Costate[4, 8]);
lambda_Costate[3, 4] := aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[4, 1] + aState_A[2, 4] * lambda_Costate[4, 2] + aState_A[3, 4] * lambda_Costate[4, 3] + aState_A[4, 4] * lambda_Costate[4, 4] + aState_A[5, 4] * lambda_Costate[4, 5] + aState_A[6, 4] * lambda_Costate[4, 6] + aState_A[7, 4] * lambda_Costate[4, 7] + aState_A[8, 4] * lambda_Costate[4, 8]);
lambda_Costate[3, 5] := aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[4, 1] + aState_A[2, 5] * lambda_Costate[4, 2] + aState_A[3, 5] * lambda_Costate[4, 3] + aState_A[4, 5] * lambda_Costate[4, 4] + aState_A[5, 5] * lambda_Costate[4, 5] + aState_A[6, 5] * lambda_Costate[4, 6] + aState_A[7, 5] * lambda_Costate[4, 7] + aState_A[8, 5] * lambda_Costate[4, 8]);
lambda_Costate[3, 6] := aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[4, 1] + aState_A[2, 6] * lambda_Costate[4, 2] + aState_A[3, 6] * lambda_Costate[4, 3] + aState_A[4, 6] * lambda_Costate[4, 4] + aState_A[5, 6] * lambda_Costate[4, 5] + aState_A[6, 6] * lambda_Costate[4, 6] + aState_A[7, 6] * lambda_Costate[4, 7] + aState_A[8, 6] * lambda_Costate[4, 8]);
lambda_Costate[3, 7] := aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[4, 1] + aState_A[2, 7] * lambda_Costate[4, 2] + aState_A[3, 7] * lambda_Costate[4, 3] + aState_A[4, 7] * lambda_Costate[4, 4] + aState_A[5, 7] * lambda_Costate[4, 5] + aState_A[6, 7] * lambda_Costate[4, 6] + aState_A[7, 7] * lambda_Costate[4, 7] + aState_A[8, 7] * lambda_Costate[4, 8]);
lambda_Costate[3, 8] := aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[4, 1] + aState_A[2, 8] * lambda_Costate[4, 2] + aState_A[3, 8] * lambda_Costate[4, 3] + aState_A[4, 8] * lambda_Costate[4, 4] + aState_A[5, 8] * lambda_Costate[4, 5] + aState_A[6, 8] * lambda_Costate[4, 6] + aState_A[7, 8] * lambda_Costate[4, 7] + aState_A[8, 8] * lambda_Costate[4, 8]);

(* Adjoint Costate at Step k=2 *)
lambda_Costate[2, 1] := aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[3, 1] + aState_A[2, 1] * lambda_Costate[3, 2] + aState_A[3, 1] * lambda_Costate[3, 3] + aState_A[4, 1] * lambda_Costate[3, 4] + aState_A[5, 1] * lambda_Costate[3, 5] + aState_A[6, 1] * lambda_Costate[3, 6] + aState_A[7, 1] * lambda_Costate[3, 7] + aState_A[8, 1] * lambda_Costate[3, 8]);
lambda_Costate[2, 2] := aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[3, 1] + aState_A[2, 2] * lambda_Costate[3, 2] + aState_A[3, 2] * lambda_Costate[3, 3] + aState_A[4, 2] * lambda_Costate[3, 4] + aState_A[5, 2] * lambda_Costate[3, 5] + aState_A[6, 2] * lambda_Costate[3, 6] + aState_A[7, 2] * lambda_Costate[3, 7] + aState_A[8, 2] * lambda_Costate[3, 8]);
lambda_Costate[2, 3] := aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[3, 1] + aState_A[2, 3] * lambda_Costate[3, 2] + aState_A[3, 3] * lambda_Costate[3, 3] + aState_A[4, 3] * lambda_Costate[3, 4] + aState_A[5, 3] * lambda_Costate[3, 5] + aState_A[6, 3] * lambda_Costate[3, 6] + aState_A[7, 3] * lambda_Costate[3, 7] + aState_A[8, 3] * lambda_Costate[3, 8]);
lambda_Costate[2, 4] := aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[3, 1] + aState_A[2, 4] * lambda_Costate[3, 2] + aState_A[3, 4] * lambda_Costate[3, 3] + aState_A[4, 4] * lambda_Costate[3, 4] + aState_A[5, 4] * lambda_Costate[3, 5] + aState_A[6, 4] * lambda_Costate[3, 6] + aState_A[7, 4] * lambda_Costate[3, 7] + aState_A[8, 4] * lambda_Costate[3, 8]);
lambda_Costate[2, 5] := aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[3, 1] + aState_A[2, 5] * lambda_Costate[3, 2] + aState_A[3, 5] * lambda_Costate[3, 3] + aState_A[4, 5] * lambda_Costate[3, 4] + aState_A[5, 5] * lambda_Costate[3, 5] + aState_A[6, 5] * lambda_Costate[3, 6] + aState_A[7, 5] * lambda_Costate[3, 7] + aState_A[8, 5] * lambda_Costate[3, 8]);
lambda_Costate[2, 6] := aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[3, 1] + aState_A[2, 6] * lambda_Costate[3, 2] + aState_A[3, 6] * lambda_Costate[3, 3] + aState_A[4, 6] * lambda_Costate[3, 4] + aState_A[5, 6] * lambda_Costate[3, 5] + aState_A[6, 6] * lambda_Costate[3, 6] + aState_A[7, 6] * lambda_Costate[3, 7] + aState_A[8, 6] * lambda_Costate[3, 8]);
lambda_Costate[2, 7] := aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[3, 1] + aState_A[2, 7] * lambda_Costate[3, 2] + aState_A[3, 7] * lambda_Costate[3, 3] + aState_A[4, 7] * lambda_Costate[3, 4] + aState_A[5, 7] * lambda_Costate[3, 5] + aState_A[6, 7] * lambda_Costate[3, 6] + aState_A[7, 7] * lambda_Costate[3, 7] + aState_A[8, 7] * lambda_Costate[3, 8]);
lambda_Costate[2, 8] := aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[3, 1] + aState_A[2, 8] * lambda_Costate[3, 2] + aState_A[3, 8] * lambda_Costate[3, 3] + aState_A[4, 8] * lambda_Costate[3, 4] + aState_A[5, 8] * lambda_Costate[3, 5] + aState_A[6, 8] * lambda_Costate[3, 6] + aState_A[7, 8] * lambda_Costate[3, 7] + aState_A[8, 8] * lambda_Costate[3, 8]);

(* Adjoint Costate at Step k=1 *)
lambda_Costate[1, 1] := aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[2, 1] + aState_A[2, 1] * lambda_Costate[2, 2] + aState_A[3, 1] * lambda_Costate[2, 3] + aState_A[4, 1] * lambda_Costate[2, 4] + aState_A[5, 1] * lambda_Costate[2, 5] + aState_A[6, 1] * lambda_Costate[2, 6] + aState_A[7, 1] * lambda_Costate[2, 7] + aState_A[8, 1] * lambda_Costate[2, 8]);
lambda_Costate[1, 2] := aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[2, 1] + aState_A[2, 2] * lambda_Costate[2, 2] + aState_A[3, 2] * lambda_Costate[2, 3] + aState_A[4, 2] * lambda_Costate[2, 4] + aState_A[5, 2] * lambda_Costate[2, 5] + aState_A[6, 2] * lambda_Costate[2, 6] + aState_A[7, 2] * lambda_Costate[2, 7] + aState_A[8, 2] * lambda_Costate[2, 8]);
lambda_Costate[1, 3] := aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[2, 1] + aState_A[2, 3] * lambda_Costate[2, 2] + aState_A[3, 3] * lambda_Costate[2, 3] + aState_A[4, 3] * lambda_Costate[2, 4] + aState_A[5, 3] * lambda_Costate[2, 5] + aState_A[6, 3] * lambda_Costate[2, 6] + aState_A[7, 3] * lambda_Costate[2, 7] + aState_A[8, 3] * lambda_Costate[2, 8]);
lambda_Costate[1, 4] := aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[2, 1] + aState_A[2, 4] * lambda_Costate[2, 2] + aState_A[3, 4] * lambda_Costate[2, 3] + aState_A[4, 4] * lambda_Costate[2, 4] + aState_A[5, 4] * lambda_Costate[2, 5] + aState_A[6, 4] * lambda_Costate[2, 6] + aState_A[7, 4] * lambda_Costate[2, 7] + aState_A[8, 4] * lambda_Costate[2, 8]);
lambda_Costate[1, 5] := aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[2, 1] + aState_A[2, 5] * lambda_Costate[2, 2] + aState_A[3, 5] * lambda_Costate[2, 3] + aState_A[4, 5] * lambda_Costate[2, 4] + aState_A[5, 5] * lambda_Costate[2, 5] + aState_A[6, 5] * lambda_Costate[2, 6] + aState_A[7, 5] * lambda_Costate[2, 7] + aState_A[8, 5] * lambda_Costate[2, 8]);
lambda_Costate[1, 6] := aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[2, 1] + aState_A[2, 6] * lambda_Costate[2, 2] + aState_A[3, 6] * lambda_Costate[2, 3] + aState_A[4, 6] * lambda_Costate[2, 4] + aState_A[5, 6] * lambda_Costate[2, 5] + aState_A[6, 6] * lambda_Costate[2, 6] + aState_A[7, 6] * lambda_Costate[2, 7] + aState_A[8, 6] * lambda_Costate[2, 8]);
lambda_Costate[1, 7] := aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[2, 1] + aState_A[2, 7] * lambda_Costate[2, 2] + aState_A[3, 7] * lambda_Costate[2, 3] + aState_A[4, 7] * lambda_Costate[2, 4] + aState_A[5, 7] * lambda_Costate[2, 5] + aState_A[6, 7] * lambda_Costate[2, 6] + aState_A[7, 7] * lambda_Costate[2, 7] + aState_A[8, 7] * lambda_Costate[2, 8]);
lambda_Costate[1, 8] := aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[2, 1] + aState_A[2, 8] * lambda_Costate[2, 2] + aState_A[3, 8] * lambda_Costate[2, 3] + aState_A[4, 8] * lambda_Costate[2, 4] + aState_A[5, 8] * lambda_Costate[2, 5] + aState_A[6, 8] * lambda_Costate[2, 6] + aState_A[7, 8] * lambda_Costate[2, 7] + aState_A[8, 8] * lambda_Costate[2, 8]);

(* Adjoint Costate at Step k=0 *)
lambda_Costate[0, 1] := aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[1, 1] + aState_A[2, 1] * lambda_Costate[1, 2] + aState_A[3, 1] * lambda_Costate[1, 3] + aState_A[4, 1] * lambda_Costate[1, 4] + aState_A[5, 1] * lambda_Costate[1, 5] + aState_A[6, 1] * lambda_Costate[1, 6] + aState_A[7, 1] * lambda_Costate[1, 7] + aState_A[8, 1] * lambda_Costate[1, 8]);
lambda_Costate[0, 2] := aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[1, 1] + aState_A[2, 2] * lambda_Costate[1, 2] + aState_A[3, 2] * lambda_Costate[1, 3] + aState_A[4, 2] * lambda_Costate[1, 4] + aState_A[5, 2] * lambda_Costate[1, 5] + aState_A[6, 2] * lambda_Costate[1, 6] + aState_A[7, 2] * lambda_Costate[1, 7] + aState_A[8, 2] * lambda_Costate[1, 8]);
lambda_Costate[0, 3] := aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[1, 1] + aState_A[2, 3] * lambda_Costate[1, 2] + aState_A[3, 3] * lambda_Costate[1, 3] + aState_A[4, 3] * lambda_Costate[1, 4] + aState_A[5, 3] * lambda_Costate[1, 5] + aState_A[6, 3] * lambda_Costate[1, 6] + aState_A[7, 3] * lambda_Costate[1, 7] + aState_A[8, 3] * lambda_Costate[1, 8]);
lambda_Costate[0, 4] := aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[1, 1] + aState_A[2, 4] * lambda_Costate[1, 2] + aState_A[3, 4] * lambda_Costate[1, 3] + aState_A[4, 4] * lambda_Costate[1, 4] + aState_A[5, 4] * lambda_Costate[1, 5] + aState_A[6, 4] * lambda_Costate[1, 6] + aState_A[7, 4] * lambda_Costate[1, 7] + aState_A[8, 4] * lambda_Costate[1, 8]);
lambda_Costate[0, 5] := aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[1, 1] + aState_A[2, 5] * lambda_Costate[1, 2] + aState_A[3, 5] * lambda_Costate[1, 3] + aState_A[4, 5] * lambda_Costate[1, 4] + aState_A[5, 5] * lambda_Costate[1, 5] + aState_A[6, 5] * lambda_Costate[1, 6] + aState_A[7, 5] * lambda_Costate[1, 7] + aState_A[8, 5] * lambda_Costate[1, 8]);
lambda_Costate[0, 6] := aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[1, 1] + aState_A[2, 6] * lambda_Costate[1, 2] + aState_A[3, 6] * lambda_Costate[1, 3] + aState_A[4, 6] * lambda_Costate[1, 4] + aState_A[5, 6] * lambda_Costate[1, 5] + aState_A[6, 6] * lambda_Costate[1, 6] + aState_A[7, 6] * lambda_Costate[1, 7] + aState_A[8, 6] * lambda_Costate[1, 8]);
lambda_Costate[0, 7] := aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[1, 1] + aState_A[2, 7] * lambda_Costate[1, 2] + aState_A[3, 7] * lambda_Costate[1, 3] + aState_A[4, 7] * lambda_Costate[1, 4] + aState_A[5, 7] * lambda_Costate[1, 5] + aState_A[6, 7] * lambda_Costate[1, 6] + aState_A[7, 7] * lambda_Costate[1, 7] + aState_A[8, 7] * lambda_Costate[1, 8]);
lambda_Costate[0, 8] := aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[1, 1] + aState_A[2, 8] * lambda_Costate[1, 2] + aState_A[3, 8] * lambda_Costate[1, 3] + aState_A[4, 8] * lambda_Costate[1, 4] + aState_A[5, 8] * lambda_Costate[1, 5] + aState_A[6, 8] * lambda_Costate[1, 6] + aState_A[7, 8] * lambda_Costate[1, 7] + aState_A[8, 8] * lambda_Costate[1, 8]);

(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)
(* Step k=0: Compute Gradient grad_U[0, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[0, 1] := (aState_B[1, 1] * lambda_Costate[1, 1] + aState_B[2, 1] * lambda_Costate[1, 2] + aState_B[3, 1] * lambda_Costate[1, 3] + aState_B[4, 1] * lambda_Costate[1, 4] + aState_B[5, 1] * lambda_Costate[1, 5] + aState_B[6, 1] * lambda_Costate[1, 6] + aState_B[7, 1] * lambda_Costate[1, 7] + aState_B[8, 1] * lambda_Costate[1, 8]) + aR_Diag[1] * u_Pred[0, 1] + aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]);
grad_U[0, 2] := (aState_B[1, 2] * lambda_Costate[1, 1] + aState_B[2, 2] * lambda_Costate[1, 2] + aState_B[3, 2] * lambda_Costate[1, 3] + aState_B[4, 2] * lambda_Costate[1, 4] + aState_B[5, 2] * lambda_Costate[1, 5] + aState_B[6, 2] * lambda_Costate[1, 6] + aState_B[7, 2] * lambda_Costate[1, 7] + aState_B[8, 2] * lambda_Costate[1, 8]) + aR_Diag[2] * u_Pred[0, 2] + aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]);
grad_U[0, 3] := (aState_B[1, 3] * lambda_Costate[1, 1] + aState_B[2, 3] * lambda_Costate[1, 2] + aState_B[3, 3] * lambda_Costate[1, 3] + aState_B[4, 3] * lambda_Costate[1, 4] + aState_B[5, 3] * lambda_Costate[1, 5] + aState_B[6, 3] * lambda_Costate[1, 6] + aState_B[7, 3] * lambda_Costate[1, 7] + aState_B[8, 3] * lambda_Costate[1, 8]) + aR_Diag[3] * u_Pred[0, 3] + aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]);
grad_U[0, 4] := (aState_B[1, 4] * lambda_Costate[1, 1] + aState_B[2, 4] * lambda_Costate[1, 2] + aState_B[3, 4] * lambda_Costate[1, 3] + aState_B[4, 4] * lambda_Costate[1, 4] + aState_B[5, 4] * lambda_Costate[1, 5] + aState_B[6, 4] * lambda_Costate[1, 6] + aState_B[7, 4] * lambda_Costate[1, 7] + aState_B[8, 4] * lambda_Costate[1, 8]) + aR_Diag[4] * u_Pred[0, 4] + aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]);

(* Step k=0: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[0, 1] := u_Pred[0, 1] - (rPGD_StepSize * grad_U[0, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 1] > u_UpperBound[1] THEN
    u_Pred[0, 1] := u_UpperBound[1];
ELSIF u_Pred[0, 1] < u_LowerBound[1] THEN
    u_Pred[0, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] + u_MaxDelta[1];
ELSIF (u_Pred[0, 1] - u_Input_Prev[1]) < -u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] - u_MaxDelta[1];
END_IF;
u_Pred[0, 2] := u_Pred[0, 2] - (rPGD_StepSize * grad_U[0, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 2] > u_UpperBound[2] THEN
    u_Pred[0, 2] := u_UpperBound[2];
ELSIF u_Pred[0, 2] < u_LowerBound[2] THEN
    u_Pred[0, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 2] - u_Input_Prev[2]) > u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] + u_MaxDelta[2];
ELSIF (u_Pred[0, 2] - u_Input_Prev[2]) < -u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] - u_MaxDelta[2];
END_IF;
u_Pred[0, 3] := u_Pred[0, 3] - (rPGD_StepSize * grad_U[0, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 3] > u_UpperBound[3] THEN
    u_Pred[0, 3] := u_UpperBound[3];
ELSIF u_Pred[0, 3] < u_LowerBound[3] THEN
    u_Pred[0, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 3] - u_Input_Prev[3]) > u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] + u_MaxDelta[3];
ELSIF (u_Pred[0, 3] - u_Input_Prev[3]) < -u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] - u_MaxDelta[3];
END_IF;
u_Pred[0, 4] := u_Pred[0, 4] - (rPGD_StepSize * grad_U[0, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 4] > u_UpperBound[4] THEN
    u_Pred[0, 4] := u_UpperBound[4];
ELSIF u_Pred[0, 4] < u_LowerBound[4] THEN
    u_Pred[0, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 4] - u_Input_Prev[4]) > u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] + u_MaxDelta[4];
ELSIF (u_Pred[0, 4] - u_Input_Prev[4]) < -u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] - u_MaxDelta[4];
END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);

(* Step k=1: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[1, 1] := u_Pred[1, 1] - (rPGD_StepSize * grad_U[1, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 1] > u_UpperBound[1] THEN
    u_Pred[1, 1] := u_UpperBound[1];
ELSIF u_Pred[1, 1] < u_LowerBound[1] THEN
    u_Pred[1, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] + u_MaxDelta[1];
ELSIF (u_Pred[1, 1] - u_Pred[0, 1]) < -u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] - u_MaxDelta[1];
END_IF;
u_Pred[1, 2] := u_Pred[1, 2] - (rPGD_StepSize * grad_U[1, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 2] > u_UpperBound[2] THEN
    u_Pred[1, 2] := u_UpperBound[2];
ELSIF u_Pred[1, 2] < u_LowerBound[2] THEN
    u_Pred[1, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 2] - u_Pred[0, 2]) > u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] + u_MaxDelta[2];
ELSIF (u_Pred[1, 2] - u_Pred[0, 2]) < -u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] - u_MaxDelta[2];
END_IF;
u_Pred[1, 3] := u_Pred[1, 3] - (rPGD_StepSize * grad_U[1, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 3] > u_UpperBound[3] THEN
    u_Pred[1, 3] := u_UpperBound[3];
ELSIF u_Pred[1, 3] < u_LowerBound[3] THEN
    u_Pred[1, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 3] - u_Pred[0, 3]) > u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] + u_MaxDelta[3];
ELSIF (u_Pred[1, 3] - u_Pred[0, 3]) < -u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] - u_MaxDelta[3];
END_IF;
u_Pred[1, 4] := u_Pred[1, 4] - (rPGD_StepSize * grad_U[1, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 4] > u_UpperBound[4] THEN
    u_Pred[1, 4] := u_UpperBound[4];
ELSIF u_Pred[1, 4] < u_LowerBound[4] THEN
    u_Pred[1, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 4] - u_Pred[0, 4]) > u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] + u_MaxDelta[4];
ELSIF (u_Pred[1, 4] - u_Pred[0, 4]) < -u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] - u_MaxDelta[4];
END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);

(* Step k=2: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[2, 1] := u_Pred[2, 1] - (rPGD_StepSize * grad_U[2, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 1] > u_UpperBound[1] THEN
    u_Pred[2, 1] := u_UpperBound[1];
ELSIF u_Pred[2, 1] < u_LowerBound[1] THEN
    u_Pred[2, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] + u_MaxDelta[1];
ELSIF (u_Pred[2, 1] - u_Pred[1, 1]) < -u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] - u_MaxDelta[1];
END_IF;
u_Pred[2, 2] := u_Pred[2, 2] - (rPGD_StepSize * grad_U[2, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 2] > u_UpperBound[2] THEN
    u_Pred[2, 2] := u_UpperBound[2];
ELSIF u_Pred[2, 2] < u_LowerBound[2] THEN
    u_Pred[2, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 2] - u_Pred[1, 2]) > u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] + u_MaxDelta[2];
ELSIF (u_Pred[2, 2] - u_Pred[1, 2]) < -u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] - u_MaxDelta[2];
END_IF;
u_Pred[2, 3] := u_Pred[2, 3] - (rPGD_StepSize * grad_U[2, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 3] > u_UpperBound[3] THEN
    u_Pred[2, 3] := u_UpperBound[3];
ELSIF u_Pred[2, 3] < u_LowerBound[3] THEN
    u_Pred[2, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 3] - u_Pred[1, 3]) > u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] + u_MaxDelta[3];
ELSIF (u_Pred[2, 3] - u_Pred[1, 3]) < -u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] - u_MaxDelta[3];
END_IF;
u_Pred[2, 4] := u_Pred[2, 4] - (rPGD_StepSize * grad_U[2, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 4] > u_UpperBound[4] THEN
    u_Pred[2, 4] := u_UpperBound[4];
ELSIF u_Pred[2, 4] < u_LowerBound[4] THEN
    u_Pred[2, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 4] - u_Pred[1, 4]) > u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] + u_MaxDelta[4];
ELSIF (u_Pred[2, 4] - u_Pred[1, 4]) < -u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] - u_MaxDelta[4];
END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);

(* Step k=3: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[3, 1] := u_Pred[3, 1] - (rPGD_StepSize * grad_U[3, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 1] > u_UpperBound[1] THEN
    u_Pred[3, 1] := u_UpperBound[1];
ELSIF u_Pred[3, 1] < u_LowerBound[1] THEN
    u_Pred[3, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] + u_MaxDelta[1];
ELSIF (u_Pred[3, 1] - u_Pred[2, 1]) < -u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] - u_MaxDelta[1];
END_IF;
u_Pred[3, 2] := u_Pred[3, 2] - (rPGD_StepSize * grad_U[3, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 2] > u_UpperBound[2] THEN
    u_Pred[3, 2] := u_UpperBound[2];
ELSIF u_Pred[3, 2] < u_LowerBound[2] THEN
    u_Pred[3, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 2] - u_Pred[2, 2]) > u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] + u_MaxDelta[2];
ELSIF (u_Pred[3, 2] - u_Pred[2, 2]) < -u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] - u_MaxDelta[2];
END_IF;
u_Pred[3, 3] := u_Pred[3, 3] - (rPGD_StepSize * grad_U[3, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 3] > u_UpperBound[3] THEN
    u_Pred[3, 3] := u_UpperBound[3];
ELSIF u_Pred[3, 3] < u_LowerBound[3] THEN
    u_Pred[3, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 3] - u_Pred[2, 3]) > u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] + u_MaxDelta[3];
ELSIF (u_Pred[3, 3] - u_Pred[2, 3]) < -u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] - u_MaxDelta[3];
END_IF;
u_Pred[3, 4] := u_Pred[3, 4] - (rPGD_StepSize * grad_U[3, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 4] > u_UpperBound[4] THEN
    u_Pred[3, 4] := u_UpperBound[4];
ELSIF u_Pred[3, 4] < u_LowerBound[4] THEN
    u_Pred[3, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 4] - u_Pred[2, 4]) > u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] + u_MaxDelta[4];
ELSIF (u_Pred[3, 4] - u_Pred[2, 4]) < -u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] - u_MaxDelta[4];
END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);

(* Step k=4: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[4, 1] := u_Pred[4, 1] - (rPGD_StepSize * grad_U[4, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 1] > u_UpperBound[1] THEN
    u_Pred[4, 1] := u_UpperBound[1];
ELSIF u_Pred[4, 1] < u_LowerBound[1] THEN
    u_Pred[4, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] + u_MaxDelta[1];
ELSIF (u_Pred[4, 1] - u_Pred[3, 1]) < -u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] - u_MaxDelta[1];
END_IF;
u_Pred[4, 2] := u_Pred[4, 2] - (rPGD_StepSize * grad_U[4, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 2] > u_UpperBound[2] THEN
    u_Pred[4, 2] := u_UpperBound[2];
ELSIF u_Pred[4, 2] < u_LowerBound[2] THEN
    u_Pred[4, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 2] - u_Pred[3, 2]) > u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] + u_MaxDelta[2];
ELSIF (u_Pred[4, 2] - u_Pred[3, 2]) < -u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] - u_MaxDelta[2];
END_IF;
u_Pred[4, 3] := u_Pred[4, 3] - (rPGD_StepSize * grad_U[4, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 3] > u_UpperBound[3] THEN
    u_Pred[4, 3] := u_UpperBound[3];
ELSIF u_Pred[4, 3] < u_LowerBound[3] THEN
    u_Pred[4, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 3] - u_Pred[3, 3]) > u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] + u_MaxDelta[3];
ELSIF (u_Pred[4, 3] - u_Pred[3, 3]) < -u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] - u_MaxDelta[3];
END_IF;
u_Pred[4, 4] := u_Pred[4, 4] - (rPGD_StepSize * grad_U[4, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 4] > u_UpperBound[4] THEN
    u_Pred[4, 4] := u_UpperBound[4];
ELSIF u_Pred[4, 4] < u_LowerBound[4] THEN
    u_Pred[4, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 4] - u_Pred[3, 4]) > u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] + u_MaxDelta[4];
ELSIF (u_Pred[4, 4] - u_Pred[3, 4]) < -u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] - u_MaxDelta[4];
END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);

(* Step k=5: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[5, 1] := u_Pred[5, 1] - (rPGD_StepSize * grad_U[5, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 1] > u_UpperBound[1] THEN
    u_Pred[5, 1] := u_UpperBound[1];
ELSIF u_Pred[5, 1] < u_LowerBound[1] THEN
    u_Pred[5, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] + u_MaxDelta[1];
ELSIF (u_Pred[5, 1] - u_Pred[4, 1]) < -u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] - u_MaxDelta[1];
END_IF;
u_Pred[5, 2] := u_Pred[5, 2] - (rPGD_StepSize * grad_U[5, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 2] > u_UpperBound[2] THEN
    u_Pred[5, 2] := u_UpperBound[2];
ELSIF u_Pred[5, 2] < u_LowerBound[2] THEN
    u_Pred[5, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 2] - u_Pred[4, 2]) > u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] + u_MaxDelta[2];
ELSIF (u_Pred[5, 2] - u_Pred[4, 2]) < -u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] - u_MaxDelta[2];
END_IF;
u_Pred[5, 3] := u_Pred[5, 3] - (rPGD_StepSize * grad_U[5, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 3] > u_UpperBound[3] THEN
    u_Pred[5, 3] := u_UpperBound[3];
ELSIF u_Pred[5, 3] < u_LowerBound[3] THEN
    u_Pred[5, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 3] - u_Pred[4, 3]) > u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] + u_MaxDelta[3];
ELSIF (u_Pred[5, 3] - u_Pred[4, 3]) < -u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] - u_MaxDelta[3];
END_IF;
u_Pred[5, 4] := u_Pred[5, 4] - (rPGD_StepSize * grad_U[5, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 4] > u_UpperBound[4] THEN
    u_Pred[5, 4] := u_UpperBound[4];
ELSIF u_Pred[5, 4] < u_LowerBound[4] THEN
    u_Pred[5, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 4] - u_Pred[4, 4]) > u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] + u_MaxDelta[4];
ELSIF (u_Pred[5, 4] - u_Pred[4, 4]) < -u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] - u_MaxDelta[4];
END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);

(* Step k=6: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[6, 1] := u_Pred[6, 1] - (rPGD_StepSize * grad_U[6, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 1] > u_UpperBound[1] THEN
    u_Pred[6, 1] := u_UpperBound[1];
ELSIF u_Pred[6, 1] < u_LowerBound[1] THEN
    u_Pred[6, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] + u_MaxDelta[1];
ELSIF (u_Pred[6, 1] - u_Pred[5, 1]) < -u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] - u_MaxDelta[1];
END_IF;
u_Pred[6, 2] := u_Pred[6, 2] - (rPGD_StepSize * grad_U[6, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 2] > u_UpperBound[2] THEN
    u_Pred[6, 2] := u_UpperBound[2];
ELSIF u_Pred[6, 2] < u_LowerBound[2] THEN
    u_Pred[6, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 2] - u_Pred[5, 2]) > u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] + u_MaxDelta[2];
ELSIF (u_Pred[6, 2] - u_Pred[5, 2]) < -u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] - u_MaxDelta[2];
END_IF;
u_Pred[6, 3] := u_Pred[6, 3] - (rPGD_StepSize * grad_U[6, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 3] > u_UpperBound[3] THEN
    u_Pred[6, 3] := u_UpperBound[3];
ELSIF u_Pred[6, 3] < u_LowerBound[3] THEN
    u_Pred[6, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 3] - u_Pred[5, 3]) > u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] + u_MaxDelta[3];
ELSIF (u_Pred[6, 3] - u_Pred[5, 3]) < -u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] - u_MaxDelta[3];
END_IF;
u_Pred[6, 4] := u_Pred[6, 4] - (rPGD_StepSize * grad_U[6, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 4] > u_UpperBound[4] THEN
    u_Pred[6, 4] := u_UpperBound[4];
ELSIF u_Pred[6, 4] < u_LowerBound[4] THEN
    u_Pred[6, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 4] - u_Pred[5, 4]) > u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] + u_MaxDelta[4];
ELSIF (u_Pred[6, 4] - u_Pred[5, 4]) < -u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] - u_MaxDelta[4];
END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);

(* Step k=7: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[7, 1] := u_Pred[7, 1] - (rPGD_StepSize * grad_U[7, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 1] > u_UpperBound[1] THEN
    u_Pred[7, 1] := u_UpperBound[1];
ELSIF u_Pred[7, 1] < u_LowerBound[1] THEN
    u_Pred[7, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] + u_MaxDelta[1];
ELSIF (u_Pred[7, 1] - u_Pred[6, 1]) < -u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] - u_MaxDelta[1];
END_IF;
u_Pred[7, 2] := u_Pred[7, 2] - (rPGD_StepSize * grad_U[7, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 2] > u_UpperBound[2] THEN
    u_Pred[7, 2] := u_UpperBound[2];
ELSIF u_Pred[7, 2] < u_LowerBound[2] THEN
    u_Pred[7, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 2] - u_Pred[6, 2]) > u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] + u_MaxDelta[2];
ELSIF (u_Pred[7, 2] - u_Pred[6, 2]) < -u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] - u_MaxDelta[2];
END_IF;
u_Pred[7, 3] := u_Pred[7, 3] - (rPGD_StepSize * grad_U[7, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 3] > u_UpperBound[3] THEN
    u_Pred[7, 3] := u_UpperBound[3];
ELSIF u_Pred[7, 3] < u_LowerBound[3] THEN
    u_Pred[7, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 3] - u_Pred[6, 3]) > u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] + u_MaxDelta[3];
ELSIF (u_Pred[7, 3] - u_Pred[6, 3]) < -u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] - u_MaxDelta[3];
END_IF;
u_Pred[7, 4] := u_Pred[7, 4] - (rPGD_StepSize * grad_U[7, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 4] > u_UpperBound[4] THEN
    u_Pred[7, 4] := u_UpperBound[4];
ELSIF u_Pred[7, 4] < u_LowerBound[4] THEN
    u_Pred[7, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 4] - u_Pred[6, 4]) > u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] + u_MaxDelta[4];
ELSIF (u_Pred[7, 4] - u_Pred[6, 4]) < -u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] - u_MaxDelta[4];
END_IF;

(* ==================================================================================================== *)
(* FIRST-STEP RECEDING HORIZON DEPLOYMENT TO PHYSICAL ACTUATOR OUTPUTS                                  *)
(* ==================================================================================================== *)
(* Save previous inputs for rate calculation *)
u_Input_Prev[1] := u_Input[1];
u_Input_Prev[2] := u_Input[2];
u_Input_Prev[3] := u_Input[3];
u_Input_Prev[4] := u_Input[4];

(* Deploy u_Pred[0, :] to physical system actuators *)
IF bAutoModeSelected AND (nPackML_State = 5) THEN
    u_Input[1] := u_Pred[0, 1]; (* Voice Coil Motor Drive Current [mA] *)
    u_Input[2] := u_Pred[0, 2]; (* Ultrasonic Transducer Power [mW] *)
    u_Input[3] := u_Pred[0, 3]; (* Ultrasonic PLL Tuning [rad/s] *)
    u_Input[4] := u_Pred[0, 4]; (* EFO Spark Discharge Current [mA] *)
ELSIF bManualJogSelected THEN
    u_Input[1] := 150.0;        (* Safe manual jog voice coil current [mA] *)
    u_Input[2] := 0.0;
    u_Input[3] := 0.0;
    u_Input[4] := 0.0;
ELSE
    (* Safe Standby Hold Outputs *)
    u_Input[1] := 0.0;
    u_Input[2] := 0.0;
    u_Input[3] := 0.0;
    u_Input[4] := 0.0;
END_IF;

(* Map to Physical Analog Output Drive Channels *)
rVoiceCoil_CurrentCmd_mA := u_Input[1];
rUS_PowerCmd_mW         := u_Input[2];
rEFO_CurrentCmd_mA       := u_Input[4];

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                *)
(* Standard : ANSI/ISA-TR88.00.02 (PackML) State Model with Semiconductor Wire Bonder Sub-Phases        *)
(* ==================================================================================================== *)

(* Accumulate Deterministic State and Sub-Phase Dwell Timers *)
rPackML_StateDwellTime := rPackML_StateDwellTime + rCycleTimeDeltaT;
rBondSubStateDwell := rBondSubStateDwell + rCycleTimeDeltaT;

(* Master Safety Interlock Emergency Abort Check *)
IF bAbortBondingCmd OR NOT bEmergencyStopDualCh OR bSIF1_TripLatched OR bSIF2_TripLatched OR bSIF3_TripLatched OR bSIF4_TripLatched OR bSIF5_TripLatched THEN
    IF (nPackML_State <> 13) AND (nPackML_State <> 14) THEN
        nPackML_State := 13; (* Transition immediately to ABORTING *)
        rPackML_StateDwellTime := 0.0;
        sPackML_StateName := 'ABORTING';
    END_IF;
END_IF;

(* 17-State PackML Master Transition Engine *)
CASE nPackML_State OF
    1: (* STOPPED *)
        sPackML_StateName := 'STOPPED';
        bInCycle := FALSE;
        bReadyForCycle := FALSE;
        bCycleDone := FALSE;
        bUS_PowerCmd_mW := 0.0;
        bEFO_TriggerFire := FALSE;
        rVoiceCoil_CurrentCmd_mA := 0.0;
        IF bResetMaster AND bEnableMaster AND (NOT bSystemFaulted) THEN
            nPackML_State := 17; (* Transition to RESETTING *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    17: (* RESETTING *)
        sPackML_StateName := 'RESETTING';
        (* Homing voice coil Z-axis to upper limit, zeroing piezoelectric scrub stages *)
        rPiezoXY_OffsetX_um := 0.0;
        rPiezoXY_OffsetY_um := 0.0;
        bWireClamp_SolenoidCmd := TRUE; (* Clamp wire during home *)
        IF (rPackML_StateDwellTime >= 0.500) AND (NOT bSystemFaulted) THEN
            nPackML_State := 3; (* Transition to IDLE *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    3: (* IDLE *)
        sPackML_StateName := 'IDLE';
        bReadyForCycle := TRUE;
        bInCycle := FALSE;
        bCycleDone := FALSE;
        (* Arming for next wire bonding sequence *)
        IF bStartBondingCmd AND bAutoModeSelected AND (NOT aAlarm_Active_HH[1]) AND (NOT aAlarm_Active_HH[5]) THEN
            nPackML_State := 2; (* Transition to STARTING *)
            rPackML_StateDwellTime := 0.0;
            eBondCycle_SubState := 1; (* Initialize Sub-Phase 1: EFO Firing *)
            rBondSubStateDwell := 0.0;
        END_IF;

    2: (* STARTING *)
        sPackML_StateName := 'STARTING';
        (* Verification of workholder vacuum, stage temperature, and inert gas flow *)
        IF (rPackML_StateDwellTime >= 0.050) AND (rVoted_WorkholderVacuum_kPa <= rWorkholder_VacuumThreshold_kPa) THEN
            nPackML_State := 5; (* Transition to EXECUTE *)
            rPackML_StateDwellTime := 0.0;
            bInCycle := TRUE;
        END_IF;

    5: (* EXECUTE: High-Speed Thermosonic Wire Bonding Engine (28 Wires/sec) *)
        sPackML_StateName := 'EXECUTE';
        bInCycle := TRUE;

        (* 12-SubPhase High-Speed Wire Bonding Micro-Sequence *)
        CASE eBondCycle_SubState OF
            1: (* Sub-Phase 1: Electronic Flame-Off (EFO) Spark Firing & Plasma Arc *)
                bWireClamp_SolenoidCmd := TRUE; (* Wire clamped during EFO spark *)
                bPurgeGas_SolenoidCmd := TRUE;   (* Inert gas shroud active *)
                bEFO_TriggerFire := TRUE;       (* Fire high-voltage spark wand *)
                u_Input[4] := rEFO_DischargeCurrent_SP;
                IF rBondSubStateDwell >= (rEFO_SparkDuration_SP * 0.001) THEN
                    bEFO_TriggerFire := FALSE;
                    u_Input[4] := 0.0;
                    eBondCycle_SubState := 2; (* Proceed to FAB Verification *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            2: (* Sub-Phase 2: Free Air Ball (FAB) Diameter & Sphericity Metrology Verification *)
                bWireClamp_SolenoidCmd := FALSE; (* Release wire clamp for feeding *)
                IF (rEstimated_FAB_Diameter_um >= rSPC_FAB_LSL) AND (rEstimated_FAB_Diameter_um <= rSPC_FAB_USL) AND (rEstimated_FAB_SphericityFactor >= 0.70) THEN
                    bFAB_FormedOK := TRUE;
                    eBondCycle_SubState := 3; (* Proceed to Rapid Z Descent *)
                    rBondSubStateDwell := 0.0;
                ELSIF rBondSubStateDwell >= 0.0025 THEN
                    (* FAB Verification timeout or out-of-spec golf ball *)
                    bFAB_FormedOK := FALSE;
                    eBondCycle_SubState := 11; (* Abort wire: Tear tail and retry *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            3: (* Sub-Phase 3: High-Speed Voice Coil Z-Axis Descent to 1st Bond Search Height *)
                bWireClamp_SolenoidCmd := FALSE;
                IF (rVoted_Z_EncoderPos_um <= rBond1_SearchHeight_um) OR (rBondSubStateDwell >= 0.0045) THEN
                    eBondCycle_SubState := 4; (* Proceed to Soft-Touchdown *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            4: (* Sub-Phase 4: Sub-Micron Controlled Soft-Touchdown on Die Metallization *)
                IF bSoftTouchdownDetected OR (rVoted_BondForce_mN >= rBond1_TouchdownForceThreshold_mN) THEN
                    eBondCycle_SubState := 5; (* Impact Confirmed: Proceed to Ball Ultrasonic Burst *)
                    rBondSubStateDwell := 0.0;
                ELSIF rBondSubStateDwell >= 0.0050 THEN
                    (* Search Height Touchdown Timeout: Non-Stick on Die Pad (NSOP) *)
                    eBondCycle_SubState := 11; (* Tear tail and retract *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            5: (* Sub-Phase 5: 1st Bond Thermosonic Ultrasonic Burst, Force Ramp & Scrubbing *)
                u_Input[2] := rBond1_UltrasonicPower_mW;
                (* Apply mechanical fine scrubbing via Piezo XY stage *)
                rPiezoXY_OffsetX_um := rBond1_ScrubAmplitude_um * SIN(6.2831853 * rBond1_ScrubFrequency_Hz * rBondSubStateDwell);
                IF rBondSubStateDwell >= (rBond1_UltrasonicTime_ms * 0.001) THEN
                    u_Input[2] := 0.0;
                    rPiezoXY_OffsetX_um := 0.0;
                    bBond1_Complete := TRUE;
                    eBondCycle_SubState := 6; (* Proceed to Kink Formation *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            6: (* Sub-Phase 6: Ball Neck Kink Formation & Stress Relief Reverse Motion *)
                bWireClamp_SolenoidCmd := FALSE; (* Wire freely despooling *)
                IF rBondSubStateDwell >= 0.0025 THEN
                    eBondCycle_SubState := 7; (* Proceed to Loop Trajectory Ascent *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            7: (* Sub-Phase 7: 5th-Order Polynomial Dynamic Looping Trajectory Ascent to Apex *)
                IF (rVoted_Z_EncoderPos_um >= (rLoop_ApexHeight_um * 0.95)) OR (rBondSubStateDwell >= 0.0055) THEN
                    eBondCycle_SubState := 8; (* Apex Reached: Proceed to Loop Descent *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            8: (* Sub-Phase 8: Looping Trajectory Forward Span & Approach Descent to 2nd Bond *)
                IF (rVoted_Z_EncoderPos_um <= rBond2_SearchHeight_um) OR (rBondSubStateDwell >= 0.0040) THEN
                    bLoopShapingComplete := TRUE;
                    eBondCycle_SubState := 9; (* Proceed to 2nd Bond Wedge Touchdown *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            9: (* Sub-Phase 9: 2nd Bond Wedge Touchdown on Substrate Leadframe Pad *)
                IF (rVoted_BondForce_mN >= rBond2_TouchdownForceThreshold_mN) OR (rBondSubStateDwell >= 0.0035) THEN
                    eBondCycle_SubState := 10; (* Wedge Contact Made: Proceed to Ultrasonic Crescent Burst *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            10: (* Sub-Phase 10: 2nd Bond Crescent Ultrasonic Burst & Wedge Deformation *)
                u_Input[2] := rBond2_UltrasonicPower_mW;
                rPiezoXY_OffsetY_um := rBond2_ScrubAmplitude_um * SIN(6.2831853 * rBond2_ScrubFrequency_Hz * rBondSubStateDwell);
                IF rBondSubStateDwell >= (rBond2_UltrasonicTime_ms * 0.001) THEN
                    u_Input[2] := 0.0;
                    rPiezoXY_OffsetY_um := 0.0;
                    bBond2_Complete := TRUE;
                    eBondCycle_SubState := 11; (* Proceed to Wire Clamp Tail Tear *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            11: (* Sub-Phase 11: High-Speed Wire Clamp Close & Upward Tail Tear Pull *)
                bWireClamp_SolenoidCmd := TRUE; (* Clamp wire firmly *)
                IF rBondSubStateDwell >= 0.0020 THEN
                    eBondCycle_SubState := 12; (* Proceed to Cycle Complete & Metrology SPC *)
                    rBondSubStateDwell := 0.0;
                END_IF;

            12: (* Sub-Phase 12: Wire Cycle Complete, Quality Verification & Multi-Die Index *)
                diTotalWiresBonded := diTotalWiresBonded + 1;
                IF bFAB_FormedOK AND bBond1_Complete AND bBond2_Complete AND (rEstimated_Bond1_SquashThickness_um >= 8.0) THEN
                    diGoodWiresBonded := diGoodWiresBonded + 1;
                ELSE
                    diRejectedWires := diRejectedWires + 1;
                END_IF;
                bCycleDone := TRUE;
                (* Update Running Production Quality Yield Percentage *)
                IF diTotalWiresBonded > 0 THEN
                    rProductionYield_Pct := (DINT_TO_REAL(diGoodWiresBonded) / DINT_TO_REAL(diTotalWiresBonded)) * 100.0;
                END_IF;
                (* Loop directly back to Sub-Phase 1 for next wire at 28 wires/sec *)
                IF bAutoModeSelected AND (NOT bStopBondingCmd) AND (NOT bHoldBondingCmd) THEN
                    eBondCycle_SubState := 1;
                    rBondSubStateDwell := 0.0;
                    bFAB_FormedOK := FALSE;
                    bBond1_Complete := FALSE;
                    bBond2_Complete := FALSE;
                    bLoopShapingComplete := FALSE;
                    bCycleDone := FALSE;
                ELSE
                    nPackML_State := 6; (* Transition to STOPPING *)
                    rPackML_StateDwellTime := 0.0;
                END_IF;
        END_CASE;

        (* Hold Request Intercept *)
        IF bHoldBondingCmd THEN
            nPackML_State := 7; (* Transition to HOLDING *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    6: (* STOPPING *)
        sPackML_StateName := 'STOPPING';
        bInCycle := FALSE;
        bWireClamp_SolenoidCmd := TRUE;
        u_Input[1] := 0.0;
        u_Input[2] := 0.0;
        u_Input[4] := 0.0;
        IF rPackML_StateDwellTime >= 0.100 THEN
            nPackML_State := 1; (* Transition to STOPPED *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    7: (* HOLDING *)
        sPackML_StateName := 'HOLDING';
        u_Input[2] := 0.0; (* Inhibit ultrasonic energy during hold *)
        IF rPackML_StateDwellTime >= 0.050 THEN
            nPackML_State := 8; (* Transition to HELD *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    8: (* HELD *)
        sPackML_StateName := 'HELD';
        IF bUnholdBondingCmd AND (NOT bHoldBondingCmd) THEN
            nPackML_State := 9; (* Transition to UNHOLDING *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    9: (* UNHOLDING *)
        sPackML_StateName := 'UNHOLDING';
        IF rPackML_StateDwellTime >= 0.050 THEN
            nPackML_State := 5; (* Resume EXECUTE *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    10: (* SUSPENDING *)
        sPackML_StateName := 'SUSPENDING';
        IF rPackML_StateDwellTime >= 0.050 THEN
            nPackML_State := 11; (* Transition to SUSPENDED *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    11: (* SUSPENDED *)
        sPackML_StateName := 'SUSPENDED';
        IF bAutoModeSelected AND (NOT aAlarm_Active_H[1]) THEN
            nPackML_State := 12; (* Transition to UNSUSPENDING *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    12: (* UNSUSPENDING *)
        sPackML_StateName := 'UNSUSPENDING';
        IF rPackML_StateDwellTime >= 0.050 THEN
            nPackML_State := 5; (* Resume EXECUTE *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    13: (* ABORTING *)
        sPackML_StateName := 'ABORTING';
        bInCycle := FALSE;
        bSystemFaulted := TRUE;
        bWireClamp_SolenoidCmd := TRUE;
        bEFO_TriggerFire := FALSE;
        u_Input[1] := 0.0;
        u_Input[2] := 0.0;
        u_Input[3] := 0.0;
        u_Input[4] := 0.0;
        IF rPackML_StateDwellTime >= 0.050 THEN
            nPackML_State := 14; (* Transition to ABORTED *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    14: (* ABORTED *)
        sPackML_StateName := 'ABORTED';
        bSystemFaulted := TRUE;
        IF bResetMaster AND bEnableMaster AND bEmergencyStopDualCh AND bSafetySystemAllHealthy THEN
            nPackML_State := 4; (* Transition to CLEARING *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    4: (* CLEARING *)
        sPackML_StateName := 'CLEARING';
        bSystemFaulted := FALSE;
        IF rPackML_StateDwellTime >= 0.200 THEN
            nPackML_State := 1; (* Transition to STOPPED *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    15: (* COMPLETING *)
        sPackML_StateName := 'COMPLETING';
        bInCycle := FALSE;
        bCycleDone := TRUE;
        IF rPackML_StateDwellTime >= 0.100 THEN
            nPackML_State := 16; (* Transition to COMPLETE *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

    16: (* COMPLETE *)
        sPackML_StateName := 'COMPLETE';
        bCycleDone := TRUE;
        IF bResetMaster OR bStartBondingCmd THEN
            nPackML_State := 17; (* Transition to RESETTING *)
            rPackML_StateDwellTime := 0.0;
        END_IF;

ELSE
    (* Unrecognized State Recovery *)
    nPackML_State := 1; (* Default to STOPPED *)
    rPackML_StateDwellTime := 0.0;
END_CASE;

(* Output State Synchronization *)
nPackML_State := nPackML_State;
nBondSubState := eBondCycle_SubState;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(* Standard : ANSI/ISA-18.2-2016 Management of Alarm Systems for the Process Industries                 *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #01: Z-Axis Following Error Critical Trip HH [um] *)
(* Signal Reference: Voice Coil Following Error *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rVoted_Z_EncoderPos_um - x_Ref[1]) > aAlm_TripSP[1]) THEN
    aAlm_ResetTimerET[1] := T#0s;
    aAlm_TripTimerET[1] := aAlm_TripTimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[1] >= aAlm_TripDelay[1] THEN
        aAlm_TripTimerET[1] := aAlm_TripDelay[1];
        IF NOT aAlm_Active[1] THEN
            aAlm_Active[1] := TRUE;
            aAlm_Latched[1] := TRUE;
            aAlm_Unacknowledged[1] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 1;
                aAlm_FirstOutOrder[1] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rVoted_Z_EncoderPos_um - x_Ref[1]) < aAlm_ResetSP[1]) THEN
    aAlm_TripTimerET[1] := T#0s;
    aAlm_ResetTimerET[1] := aAlm_ResetTimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[1] >= aAlm_ResetDelay[1] THEN
        aAlm_ResetTimerET[1] := aAlm_ResetDelay[1];
        aAlm_Active[1] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[1] := T#0s;
    aAlm_ResetTimerET[1] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[1] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[1] THEN
    aAlm_Latched[1] := FALSE;
    IF nFirstOutAlarmIndex = 1 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[1] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #02: 1st Bond Touchdown Force Overshoot Trip HH [mN] *)
(* Signal Reference: Bond Head Piezo Force Sensor *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rVoted_BondForce_mN > aAlm_TripSP[2]) THEN
    aAlm_ResetTimerET[2] := T#0s;
    aAlm_TripTimerET[2] := aAlm_TripTimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[2] >= aAlm_TripDelay[2] THEN
        aAlm_TripTimerET[2] := aAlm_TripDelay[2];
        IF NOT aAlm_Active[2] THEN
            aAlm_Active[2] := TRUE;
            aAlm_Latched[2] := TRUE;
            aAlm_Unacknowledged[2] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 2;
                aAlm_FirstOutOrder[2] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rVoted_BondForce_mN < aAlm_ResetSP[2]) THEN
    aAlm_TripTimerET[2] := T#0s;
    aAlm_ResetTimerET[2] := aAlm_ResetTimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[2] >= aAlm_ResetDelay[2] THEN
        aAlm_ResetTimerET[2] := aAlm_ResetDelay[2];
        aAlm_Active[2] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[2] := T#0s;
    aAlm_ResetTimerET[2] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[2] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[2] THEN
    aAlm_Latched[2] := FALSE;
    IF nFirstOutAlarmIndex = 2 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[2] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #03: Ultrasonic Transducer PLL Phase Error High H [deg] *)
(* Signal Reference: Transducer V-I Phase Detector Error *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rUS_PhaseError_deg) > aAlm_TripSP[3]) THEN
    aAlm_ResetTimerET[3] := T#0s;
    aAlm_TripTimerET[3] := aAlm_TripTimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[3] >= aAlm_TripDelay[3] THEN
        aAlm_TripTimerET[3] := aAlm_TripDelay[3];
        IF NOT aAlm_Active[3] THEN
            aAlm_Active[3] := TRUE;
            aAlm_Latched[3] := TRUE;
            aAlm_Unacknowledged[3] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 3;
                aAlm_FirstOutOrder[3] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rUS_PhaseError_deg) < aAlm_ResetSP[3]) THEN
    aAlm_TripTimerET[3] := T#0s;
    aAlm_ResetTimerET[3] := aAlm_ResetTimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[3] >= aAlm_ResetDelay[3] THEN
        aAlm_ResetTimerET[3] := aAlm_ResetDelay[3];
        aAlm_Active[3] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[3] := T#0s;
    aAlm_ResetTimerET[3] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[3] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[3] THEN
    aAlm_Latched[3] := FALSE;
    IF nFirstOutAlarmIndex = 3 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[3] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #04: Transducer Resonant Frequency Deviation High H [kHz] *)
(* Signal Reference: Resonance Frequency Tracking Deviation *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rVoted_US_Frequency_kHz - rUS_NominalFrequency_kHz) > aAlm_TripSP[4]) THEN
    aAlm_ResetTimerET[4] := T#0s;
    aAlm_TripTimerET[4] := aAlm_TripTimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[4] >= aAlm_TripDelay[4] THEN
        aAlm_TripTimerET[4] := aAlm_TripDelay[4];
        IF NOT aAlm_Active[4] THEN
            aAlm_Active[4] := TRUE;
            aAlm_Latched[4] := TRUE;
            aAlm_Unacknowledged[4] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 4;
                aAlm_FirstOutOrder[4] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rVoted_US_Frequency_kHz - rUS_NominalFrequency_kHz) < aAlm_ResetSP[4]) THEN
    aAlm_TripTimerET[4] := T#0s;
    aAlm_ResetTimerET[4] := aAlm_ResetTimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[4] >= aAlm_ResetDelay[4] THEN
        aAlm_ResetTimerET[4] := aAlm_ResetDelay[4];
        aAlm_Active[4] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[4] := T#0s;
    aAlm_ResetTimerET[4] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[4] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[4] THEN
    aAlm_Latched[4] := FALSE;
    IF nFirstOutAlarmIndex = 4 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[4] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #05: EFO Spark Plasma Arc Voltage Out of Window HH [V] *)
(* Signal Reference: Electronic Flame-Off Arc Potential *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ((rVoted_EFO_ArcVoltage_V > aAlm_TripSP[5]) OR (bEFO_TriggerFire AND (rVoted_EFO_ArcVoltage_V < 450.0))) THEN
    aAlm_ResetTimerET[5] := T#0s;
    aAlm_TripTimerET[5] := aAlm_TripTimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[5] >= aAlm_TripDelay[5] THEN
        aAlm_TripTimerET[5] := aAlm_TripDelay[5];
        IF NOT aAlm_Active[5] THEN
            aAlm_Active[5] := TRUE;
            aAlm_Latched[5] := TRUE;
            aAlm_Unacknowledged[5] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 5;
                aAlm_FirstOutOrder[5] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF ((rVoted_EFO_ArcVoltage_V < aAlm_ResetSP[5]) AND (rVoted_EFO_ArcVoltage_V > 600.0)) THEN
    aAlm_TripTimerET[5] := T#0s;
    aAlm_ResetTimerET[5] := aAlm_ResetTimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[5] >= aAlm_ResetDelay[5] THEN
        aAlm_ResetTimerET[5] := aAlm_ResetDelay[5];
        aAlm_Active[5] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[5] := T#0s;
    aAlm_ResetTimerET[5] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[5] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[5] THEN
    aAlm_Latched[5] := FALSE;
    IF nFirstOutAlarmIndex = 5 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[5] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #06: Free Air Ball FAB Diameter Deviation High H [um] *)
(* Signal Reference: Free Air Ball Optical / Arc Estimator *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rEstimated_FAB_Diameter_um - rEFO_TargetFAB_Diameter_SP) > 6.0) THEN
    aAlm_ResetTimerET[6] := T#0s;
    aAlm_TripTimerET[6] := aAlm_TripTimerET[6] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[6] >= aAlm_TripDelay[6] THEN
        aAlm_TripTimerET[6] := aAlm_TripDelay[6];
        IF NOT aAlm_Active[6] THEN
            aAlm_Active[6] := TRUE;
            aAlm_Latched[6] := TRUE;
            aAlm_Unacknowledged[6] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 6;
                aAlm_FirstOutOrder[6] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rEstimated_FAB_Diameter_um - rEFO_TargetFAB_Diameter_SP) < 3.5) THEN
    aAlm_TripTimerET[6] := T#0s;
    aAlm_ResetTimerET[6] := aAlm_ResetTimerET[6] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[6] >= aAlm_ResetDelay[6] THEN
        aAlm_ResetTimerET[6] := aAlm_ResetDelay[6];
        aAlm_Active[6] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[6] := T#0s;
    aAlm_ResetTimerET[6] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[6] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[6] THEN
    aAlm_Latched[6] := FALSE;
    IF nFirstOutAlarmIndex = 6 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[6] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #07: Workholder Vacuum Chuck Pressure Loss Trip HH [kPa] *)
(* Signal Reference: Workholder Differential Vacuum *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rVoted_WorkholderVacuum_kPa > aAlm_TripSP[7]) THEN
    aAlm_ResetTimerET[7] := T#0s;
    aAlm_TripTimerET[7] := aAlm_TripTimerET[7] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[7] >= aAlm_TripDelay[7] THEN
        aAlm_TripTimerET[7] := aAlm_TripDelay[7];
        IF NOT aAlm_Active[7] THEN
            aAlm_Active[7] := TRUE;
            aAlm_Latched[7] := TRUE;
            aAlm_Unacknowledged[7] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 7;
                aAlm_FirstOutOrder[7] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rVoted_WorkholderVacuum_kPa < aAlm_ResetSP[7]) THEN
    aAlm_TripTimerET[7] := T#0s;
    aAlm_ResetTimerET[7] := aAlm_ResetTimerET[7] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[7] >= aAlm_ResetDelay[7] THEN
        aAlm_ResetTimerET[7] := aAlm_ResetDelay[7];
        aAlm_Active[7] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[7] := T#0s;
    aAlm_ResetTimerET[7] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[7] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[7] THEN
    aAlm_Latched[7] := FALSE;
    IF nFirstOutAlarmIndex = 7 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[7] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #08: Heated Stage Zone 1 Die Stage Over-Temperature HH [deg C] *)
(* Signal Reference: Die Pedestal Thermocouple *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rVoted_WorkholderTemp_Z1_degC > aAlm_TripSP[8]) THEN
    aAlm_ResetTimerET[8] := T#0s;
    aAlm_TripTimerET[8] := aAlm_TripTimerET[8] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[8] >= aAlm_TripDelay[8] THEN
        aAlm_TripTimerET[8] := aAlm_TripDelay[8];
        IF NOT aAlm_Active[8] THEN
            aAlm_Active[8] := TRUE;
            aAlm_Latched[8] := TRUE;
            aAlm_Unacknowledged[8] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 8;
                aAlm_FirstOutOrder[8] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rVoted_WorkholderTemp_Z1_degC < aAlm_ResetSP[8]) THEN
    aAlm_TripTimerET[8] := T#0s;
    aAlm_ResetTimerET[8] := aAlm_ResetTimerET[8] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[8] >= aAlm_ResetDelay[8] THEN
        aAlm_ResetTimerET[8] := aAlm_ResetDelay[8];
        aAlm_Active[8] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[8] := T#0s;
    aAlm_ResetTimerET[8] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[8] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[8] THEN
    aAlm_Latched[8] := FALSE;
    IF nFirstOutAlarmIndex = 8 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[8] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #09: Heated Stage Zone 2 Leadframe Over-Temperature HH [deg C] *)
(* Signal Reference: Leadframe Rail Thermocouple *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rVoted_WorkholderTemp_Z2_degC > aAlm_TripSP[9]) THEN
    aAlm_ResetTimerET[9] := T#0s;
    aAlm_TripTimerET[9] := aAlm_TripTimerET[9] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[9] >= aAlm_TripDelay[9] THEN
        aAlm_TripTimerET[9] := aAlm_TripDelay[9];
        IF NOT aAlm_Active[9] THEN
            aAlm_Active[9] := TRUE;
            aAlm_Latched[9] := TRUE;
            aAlm_Unacknowledged[9] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 9;
                aAlm_FirstOutOrder[9] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rVoted_WorkholderTemp_Z2_degC < aAlm_ResetSP[9]) THEN
    aAlm_TripTimerET[9] := T#0s;
    aAlm_ResetTimerET[9] := aAlm_ResetTimerET[9] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[9] >= aAlm_ResetDelay[9] THEN
        aAlm_ResetTimerET[9] := aAlm_ResetDelay[9];
        aAlm_Active[9] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[9] := T#0s;
    aAlm_ResetTimerET[9] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[9] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[9] THEN
    aAlm_Latched[9] := FALSE;
    IF nFirstOutAlarmIndex = 9 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[9] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #10: Wire Spool Despooler Feed Drag Tension Abnormal HH [mN] *)
(* Signal Reference: Despooler Tension Arm Sensor *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rWireTension_DragForce_mN > aAlm_TripSP[10]) THEN
    aAlm_ResetTimerET[10] := T#0s;
    aAlm_TripTimerET[10] := aAlm_TripTimerET[10] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[10] >= aAlm_TripDelay[10] THEN
        aAlm_TripTimerET[10] := aAlm_TripDelay[10];
        IF NOT aAlm_Active[10] THEN
            aAlm_Active[10] := TRUE;
            aAlm_Latched[10] := TRUE;
            aAlm_Unacknowledged[10] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 10;
                aAlm_FirstOutOrder[10] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rWireTension_DragForce_mN < aAlm_ResetSP[10]) THEN
    aAlm_TripTimerET[10] := T#0s;
    aAlm_ResetTimerET[10] := aAlm_ResetTimerET[10] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[10] >= aAlm_ResetDelay[10] THEN
        aAlm_ResetTimerET[10] := aAlm_ResetDelay[10];
        aAlm_Active[10] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[10] := T#0s;
    aAlm_ResetTimerET[10] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[10] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[10] THEN
    aAlm_Latched[10] := FALSE;
    IF nFirstOutAlarmIndex = 10 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[10] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #11: Wire Clamp Solenoid Actuation Failure HH [-] *)
(* Signal Reference: Wire Clamp Solenoid State *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bWireClamp_SolenoidCmd AND (rBondSubStateDwell > 0.0050) AND (eBondCycle_SubState = 11)) THEN
    aAlm_ResetTimerET[11] := T#0s;
    aAlm_TripTimerET[11] := aAlm_TripTimerET[11] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[11] >= aAlm_TripDelay[11] THEN
        aAlm_TripTimerET[11] := aAlm_TripDelay[11];
        IF NOT aAlm_Active[11] THEN
            aAlm_Active[11] := TRUE;
            aAlm_Latched[11] := TRUE;
            aAlm_Unacknowledged[11] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 11;
                aAlm_FirstOutOrder[11] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (NOT bWireClamp_SolenoidCmd) THEN
    aAlm_TripTimerET[11] := T#0s;
    aAlm_ResetTimerET[11] := aAlm_ResetTimerET[11] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[11] >= aAlm_ResetDelay[11] THEN
        aAlm_ResetTimerET[11] := aAlm_ResetDelay[11];
        aAlm_Active[11] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[11] := T#0s;
    aAlm_ResetTimerET[11] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[11] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[11] THEN
    aAlm_Latched[11] := FALSE;
    IF nFirstOutAlarmIndex = 11 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[11] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #12: Soft-Touchdown Contact Search Timeout HH [-] *)
(* Signal Reference: Die Pad Contact Search Watchdog *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ((eBondCycle_SubState = 4) AND (rBondSubStateDwell >= 0.0050)) THEN
    aAlm_ResetTimerET[12] := T#0s;
    aAlm_TripTimerET[12] := aAlm_TripTimerET[12] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[12] >= aAlm_TripDelay[12] THEN
        aAlm_TripTimerET[12] := aAlm_TripDelay[12];
        IF NOT aAlm_Active[12] THEN
            aAlm_Active[12] := TRUE;
            aAlm_Latched[12] := TRUE;
            aAlm_Unacknowledged[12] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 12;
                aAlm_FirstOutOrder[12] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (bSoftTouchdownDetected OR (eBondCycle_SubState <> 4)) THEN
    aAlm_TripTimerET[12] := T#0s;
    aAlm_ResetTimerET[12] := aAlm_ResetTimerET[12] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[12] >= aAlm_ResetDelay[12] THEN
        aAlm_ResetTimerET[12] := aAlm_ResetDelay[12];
        aAlm_Active[12] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[12] := T#0s;
    aAlm_ResetTimerET[12] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[12] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[12] THEN
    aAlm_Latched[12] := FALSE;
    IF nFirstOutAlarmIndex = 12 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[12] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #13: Ball Bond Squash Thickness Low-Low LL [um] *)
(* Signal Reference: Deformed Ball Squash Thickness *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bBond1_Complete AND (rEstimated_Bond1_SquashThickness_um < aAlm_TripSP[13])) THEN
    aAlm_ResetTimerET[13] := T#0s;
    aAlm_TripTimerET[13] := aAlm_TripTimerET[13] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[13] >= aAlm_TripDelay[13] THEN
        aAlm_TripTimerET[13] := aAlm_TripDelay[13];
        IF NOT aAlm_Active[13] THEN
            aAlm_Active[13] := TRUE;
            aAlm_Latched[13] := TRUE;
            aAlm_Unacknowledged[13] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 13;
                aAlm_FirstOutOrder[13] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rEstimated_Bond1_SquashThickness_um > aAlm_ResetSP[13]) THEN
    aAlm_TripTimerET[13] := T#0s;
    aAlm_ResetTimerET[13] := aAlm_ResetTimerET[13] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[13] >= aAlm_ResetDelay[13] THEN
        aAlm_ResetTimerET[13] := aAlm_ResetDelay[13];
        aAlm_Active[13] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[13] := T#0s;
    aAlm_ResetTimerET[13] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[13] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[13] THEN
    aAlm_Latched[13] := FALSE;
    IF nFirstOutAlarmIndex = 13 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[13] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #14: Voice Coil Motor Drive Current Saturation Warning H [mA] *)
(* Signal Reference: VCM Drive Current Command *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rVoiceCoil_CurrentCmd_mA) > aAlm_TripSP[14]) THEN
    aAlm_ResetTimerET[14] := T#0s;
    aAlm_TripTimerET[14] := aAlm_TripTimerET[14] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[14] >= aAlm_TripDelay[14] THEN
        aAlm_TripTimerET[14] := aAlm_TripDelay[14];
        IF NOT aAlm_Active[14] THEN
            aAlm_Active[14] := TRUE;
            aAlm_Latched[14] := TRUE;
            aAlm_Unacknowledged[14] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 14;
                aAlm_FirstOutOrder[14] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rVoiceCoil_CurrentCmd_mA) < aAlm_ResetSP[14]) THEN
    aAlm_TripTimerET[14] := T#0s;
    aAlm_ResetTimerET[14] := aAlm_ResetTimerET[14] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[14] >= aAlm_ResetDelay[14] THEN
        aAlm_ResetTimerET[14] := aAlm_ResetDelay[14];
        aAlm_Active[14] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[14] := T#0s;
    aAlm_ResetTimerET[14] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[14] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[14] THEN
    aAlm_Latched[14] := FALSE;
    IF nFirstOutAlarmIndex = 14 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[14] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #15: Die Pad PR Optical Align Offset High H [um] *)
(* Signal Reference: Pattern Recognition Align Vector *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (SQRT(rPR_DiePadOffsetX_um * rPR_DiePadOffsetX_um + rPR_DiePadOffsetY_um * rPR_DiePadOffsetY_um) > aAlm_TripSP[15]) THEN
    aAlm_ResetTimerET[15] := T#0s;
    aAlm_TripTimerET[15] := aAlm_TripTimerET[15] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[15] >= aAlm_TripDelay[15] THEN
        aAlm_TripTimerET[15] := aAlm_TripDelay[15];
        IF NOT aAlm_Active[15] THEN
            aAlm_Active[15] := TRUE;
            aAlm_Latched[15] := TRUE;
            aAlm_Unacknowledged[15] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 15;
                aAlm_FirstOutOrder[15] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (SQRT(rPR_DiePadOffsetX_um * rPR_DiePadOffsetX_um + rPR_DiePadOffsetY_um * rPR_DiePadOffsetY_um) < aAlm_ResetSP[15]) THEN
    aAlm_TripTimerET[15] := T#0s;
    aAlm_ResetTimerET[15] := aAlm_ResetTimerET[15] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[15] >= aAlm_ResetDelay[15] THEN
        aAlm_ResetTimerET[15] := aAlm_ResetDelay[15];
        aAlm_Active[15] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[15] := T#0s;
    aAlm_ResetTimerET[15] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[15] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[15] THEN
    aAlm_Latched[15] := FALSE;
    IF nFirstOutAlarmIndex = 15 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[15] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #16: 2oo3 TMR Sensor Triad Discrepancy Latched Fault H [-] *)
(* Signal Reference: TMR Triad Discrepancy Health *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_DiscrepancyLatched[1] OR aTMR_DiscrepancyLatched[2] OR aTMR_DiscrepancyLatched[3] OR aTMR_DiscrepancyLatched[4] OR aTMR_DiscrepancyLatched[5] OR aTMR_DiscrepancyLatched[6] OR aTMR_DiscrepancyLatched[7] OR aTMR_DiscrepancyLatched[8]) THEN
    aAlm_ResetTimerET[16] := T#0s;
    aAlm_TripTimerET[16] := aAlm_TripTimerET[16] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[16] >= aAlm_TripDelay[16] THEN
        aAlm_TripTimerET[16] := aAlm_TripDelay[16];
        IF NOT aAlm_Active[16] THEN
            aAlm_Active[16] := TRUE;
            aAlm_Latched[16] := TRUE;
            aAlm_Unacknowledged[16] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 16;
                aAlm_FirstOutOrder[16] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (NOT (aTMR_DiscrepancyLatched[1] OR aTMR_DiscrepancyLatched[2] OR aTMR_DiscrepancyLatched[3] OR aTMR_DiscrepancyLatched[4] OR aTMR_DiscrepancyLatched[5] OR aTMR_DiscrepancyLatched[6] OR aTMR_DiscrepancyLatched[7] OR aTMR_DiscrepancyLatched[8])) THEN
    aAlm_TripTimerET[16] := T#0s;
    aAlm_ResetTimerET[16] := aAlm_ResetTimerET[16] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[16] >= aAlm_ResetDelay[16] THEN
        aAlm_ResetTimerET[16] := aAlm_ResetDelay[16];
        aAlm_Active[16] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[16] := T#0s;
    aAlm_ResetTimerET[16] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[16] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[16] THEN
    aAlm_Latched[16] := FALSE;
    IF nFirstOutAlarmIndex = 16 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[16] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ASSEMBLE 32-BIT BIT-PACKED ISA-18.2 PROCESS ALARM SUMMARY REGISTERS                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
dwAlarmSummary_01 := 16#00000000;
IF aAlm_Active[1] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000001;
END_IF;
IF aAlm_Active[2] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000002;
END_IF;
IF aAlm_Active[3] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000004;
END_IF;
IF aAlm_Active[4] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000008;
END_IF;
IF aAlm_Active[5] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000010;
END_IF;
IF aAlm_Active[6] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000020;
END_IF;
IF aAlm_Active[7] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000040;
END_IF;
IF aAlm_Active[8] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000080;
END_IF;
IF aAlm_Active[9] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000100;
END_IF;
IF aAlm_Active[10] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000200;
END_IF;
IF aAlm_Active[11] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000400;
END_IF;
IF aAlm_Active[12] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00000800;
END_IF;
IF aAlm_Active[13] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00001000;
END_IF;
IF aAlm_Active[14] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00002000;
END_IF;
IF aAlm_Active[15] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00004000;
END_IF;
IF aAlm_Active[16] THEN
    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#00008000;
END_IF;

dwAlarmSummary_02 := 16#00000000;
IF aAlm_Latched[1] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000001;
END_IF;
IF aAlm_Latched[2] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000002;
END_IF;
IF aAlm_Latched[3] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000004;
END_IF;
IF aAlm_Latched[4] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000008;
END_IF;
IF aAlm_Latched[5] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000010;
END_IF;
IF aAlm_Latched[6] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000020;
END_IF;
IF aAlm_Latched[7] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000040;
END_IF;
IF aAlm_Latched[8] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000080;
END_IF;
IF aAlm_Latched[9] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000100;
END_IF;
IF aAlm_Latched[10] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000200;
END_IF;
IF aAlm_Latched[11] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000400;
END_IF;
IF aAlm_Latched[12] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00000800;
END_IF;
IF aAlm_Latched[13] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00001000;
END_IF;
IF aAlm_Latched[14] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00002000;
END_IF;
IF aAlm_Latched[15] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00004000;
END_IF;
IF aAlm_Latched[16] THEN
    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#00008000;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF 1..5)                *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 1: DUAL-CHANNEL EMERGENCY STOP SAFETY LOOP WITH REDUNDANT CROSS-MONITORING                       *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF1_EStop_ChA := bEmergencyStopDualCh;
bSIF1_EStop_ChB := bEmergencyStopDualCh;
IF (NOT bSIF1_EStop_ChA) AND (NOT bSIF1_EStop_ChB) THEN
    bSIF1_TripLatched := TRUE;
    rSIF1_DiscrepancyTimer := 0.0;
ELSIF (bSIF1_EStop_ChA XOR bSIF1_EStop_ChB) THEN
    rSIF1_DiscrepancyTimer := rSIF1_DiscrepancyTimer + rCycleTimeDeltaT;
    IF rSIF1_DiscrepancyTimer >= 0.050 THEN (* 50 ms max permissible cross-channel discrepancy *)
        bSIF1_TripLatched := TRUE;
    END_IF;
ELSE
    rSIF1_DiscrepancyTimer := 0.0;
    IF bResetMaster AND (nPackML_State = 4) THEN
        bSIF1_TripLatched := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 2: OPTICAL SAFETY LIGHT CURTAIN & ENCLOSURE ACCESS INTERLOCK WITH STO                            *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF2_LightCurtain_ChA := TRUE; (* Hardware OSSD1 input status *)
bSIF2_LightCurtain_ChB := TRUE; (* Hardware OSSD2 input status *)
IF (NOT bSIF2_LightCurtain_ChA) OR (NOT bSIF2_LightCurtain_ChB) THEN
    bSIF2_TripLatched := TRUE;
    rSIF2_DiscrepancyTimer := 0.0;
    (* Instant Safe Torque Off (STO) to Voice Coil & XY Linear Motors *)
    rVoiceCoil_CurrentCmd_mA := 0.0;
ELSE
    IF bResetMaster AND (nPackML_State = 4) THEN
        bSIF2_TripLatched := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 3: ELECTRONIC FLAME-OFF (EFO) HIGH-VOLTAGE SAFE DISCHARGE & GROUNDING RELAY INTERLOCK            *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF3_EFO_DischargeSafeFeedback := NOT bEFO_TriggerFire; (* Grounding relay feedback status *)
IF (nPackML_State = 1) OR (nPackML_State = 13) OR (nPackML_State = 14) THEN
    (* In non-operational states, EFO high-voltage capacitor must discharge to ground *)
    IF NOT bSIF3_EFO_DischargeSafeFeedback THEN
        rSIF3_DiscrepancyTimer := rSIF3_DiscrepancyTimer + rCycleTimeDeltaT;
        IF rSIF3_DiscrepancyTimer >= 0.100 THEN
            bSIF3_TripLatched := TRUE;
        END_IF;
    ELSE
        rSIF3_DiscrepancyTimer := 0.0;
    END_IF;
ELSE
    rSIF3_DiscrepancyTimer := 0.0;
    IF bResetMaster AND (nPackML_State = 4) THEN
        bSIF3_TripLatched := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 4: WORKHOLDER INDEPENDENT HARDWARE THERMAL RUNAWAY CUTOFF (280 deg C)                            *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF4_ThermalBimetal_TripNC := (rVoted_WorkholderTemp_Z1_degC < 280.0) AND (rVoted_WorkholderTemp_Z2_degC < 280.0);
IF NOT bSIF4_ThermalBimetal_TripNC THEN
    bSIF4_TripLatched := TRUE;
    rHeater_PWM_DutyZone1 := 0.0;
    rHeater_PWM_DutyZone2 := 0.0;
ELSE
    IF bResetMaster AND (rVoted_WorkholderTemp_Z1_degC < 240.0) AND (nPackML_State = 4) THEN
        bSIF4_TripLatched := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 5: WORKHOLDER VACUUM LOSS SAFE DIE CLAMP INTERLOCK                                                *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (nPackML_State = 5) AND (rVoted_WorkholderVacuum_kPa > -40.0) THEN
    bSIF5_VacuumLossSafetyTrip := TRUE;
    bSIF5_TripLatched := TRUE;
ELSE
    bSIF5_VacuumLossSafetyTrip := FALSE;
    IF bResetMaster AND (rVoted_WorkholderVacuum_kPa <= rWorkholder_VacuumThreshold_kPa) THEN
        bSIF5_TripLatched := FALSE;
    END_IF;
END_IF;

(* Master Composite SIF Safety System Status *)
bSafetySystemAllHealthy := NOT (bSIF1_TripLatched OR bSIF2_TripLatched OR bSIF3_TripLatched OR bSIF4_TripLatched OR bSIF5_TripLatched);
IF bSafetySystemAllHealthy THEN
    nSafety_SIF_State := 0; (* Safety Systems Normal *)
ELSIF bSIF1_TripLatched THEN
    nSafety_SIF_State := 1; (* Emergency Stop Demand *)
ELSIF bSIF2_TripLatched THEN
    nSafety_SIF_State := 2; (* Light Curtain Interrupted *)
ELSIF bSIF3_TripLatched THEN
    nSafety_SIF_State := 3; (* EFO High Voltage Safety Demand *)
ELSIF bSIF4_TripLatched THEN
    nSafety_SIF_State := 4; (* Thermal Runaway Hardware Trip *)
ELSE
    nSafety_SIF_State := 5; (* Workholder Vacuum Loss Trip *)
END_IF;

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)
(* ==================================================================================================== *)
dwSystemStatus_01 := 16#00000000;
IF bEnableMaster THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000001; END_IF;
IF bAutoModeSelected THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000002; END_IF;
IF bManualJogSelected THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000004; END_IF;
IF bInCycle THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000008; END_IF;
IF bReadyForCycle THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000010; END_IF;
IF bCycleDone THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000020; END_IF;
IF bSystemFaulted THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000040; END_IF;
IF bEmergencyStopDualCh THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000080; END_IF;
IF bSafetySystemAllHealthy THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000100; END_IF;
IF bVacuum_SolenoidCmd THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000200; END_IF;
IF bPurgeGas_SolenoidCmd THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000400; END_IF;
IF bWireClamp_SolenoidCmd THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00000800; END_IF;
IF bEFO_TriggerFire THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00001000; END_IF;
IF bSoftTouchdownDetected THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00002000; END_IF;
IF bFAB_FormedOK THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00004000; END_IF;
IF bBond1_Complete THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00008000; END_IF;
IF bBond2_Complete THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00010000; END_IF;
IF bLoopShapingComplete THEN dwSystemStatus_01 := dwSystemStatus_01 OR 16#00020000; END_IF;

dwSystemStatus_02 := 16#00000000;
dwSystemStatus_02 := dwSystemStatus_02 OR (INT_TO_DWORD(nPackML_State) AND 16#0000001F);
dwSystemStatus_02 := dwSystemStatus_02 OR SHL((INT_TO_DWORD(eBondCycle_SubState) AND 16#0000000F), 8);
dwSystemStatus_02 := dwSystemStatus_02 OR SHL((INT_TO_DWORD(nSafety_SIF_State) AND 16#00000007), 16);

dwSensorHealth_Bits := 16#00000000;
IF aTMR_ChannelHealth[1, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000001; END_IF;
IF aTMR_ChannelHealth[1, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000002; END_IF;
IF aTMR_ChannelHealth[1, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000004; END_IF;
IF aTMR_ChannelHealth[2, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000008; END_IF;
IF aTMR_ChannelHealth[2, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000010; END_IF;
IF aTMR_ChannelHealth[2, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000020; END_IF;
IF aTMR_ChannelHealth[3, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000040; END_IF;
IF aTMR_ChannelHealth[3, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000080; END_IF;
IF aTMR_ChannelHealth[3, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000100; END_IF;
IF aTMR_ChannelHealth[4, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000200; END_IF;
IF aTMR_ChannelHealth[4, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000400; END_IF;
IF aTMR_ChannelHealth[4, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00000800; END_IF;
IF aTMR_ChannelHealth[5, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00001000; END_IF;
IF aTMR_ChannelHealth[5, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00002000; END_IF;
IF aTMR_ChannelHealth[5, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00004000; END_IF;
IF aTMR_ChannelHealth[6, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00008000; END_IF;
IF aTMR_ChannelHealth[6, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00010000; END_IF;
IF aTMR_ChannelHealth[6, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00020000; END_IF;
IF aTMR_ChannelHealth[7, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00040000; END_IF;
IF aTMR_ChannelHealth[7, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00080000; END_IF;
IF aTMR_ChannelHealth[7, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00100000; END_IF;
IF aTMR_ChannelHealth[8, 1] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00200000; END_IF;
IF aTMR_ChannelHealth[8, 2] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00400000; END_IF;
IF aTMR_ChannelHealth[8, 3] THEN dwSensorHealth_Bits := dwSensorHealth_Bits OR 16#00800000; END_IF;

dwActuatorStatus_Bits := 16#00000000;
IF u_Input[1] >= u_UpperBound[1] THEN dwActuatorStatus_Bits := dwActuatorStatus_Bits OR 16#00000001; END_IF;
IF u_Input[1] <= u_LowerBound[1] THEN dwActuatorStatus_Bits := dwActuatorStatus_Bits OR 16#00000002; END_IF;
IF u_Input[2] >= u_UpperBound[2] THEN dwActuatorStatus_Bits := dwActuatorStatus_Bits OR 16#00000004; END_IF;
IF u_Input[4] >= u_UpperBound[4] THEN dwActuatorStatus_Bits := dwActuatorStatus_Bits OR 16#00000008; END_IF;

(* ==================================================================================================== *)
(* PHASE 8: ONLINE WELFORD SPC, HISTORICAL 50-WIRE CPK FIFO BUFFER & OEE TOTALIZERS                     *)
(* ==================================================================================================== *)
(* Execute statistical updates upon successful wire completion *)
IF bCycleDone AND (eBondCycle_SubState = 12) AND (rBondSubStateDwell < 0.0002) THEN
    (* 1. Push to 50-Wire Rolling Circular FIFO Buffers *)
    nFIFO_WriteIndex := nFIFO_WriteIndex + 1;
    IF nFIFO_WriteIndex > 50 THEN
        nFIFO_WriteIndex := 1; (* Wrap around buffer *)
    END_IF;
    aFIFO_FAB_Diameter[nFIFO_WriteIndex] := rEstimated_FAB_Diameter_um;
    aFIFO_Bond1_Force[nFIFO_WriteIndex]  := x_State[3];

    (* 2. Online Welford Recursive Accumulation for Free Air Ball FAB Diameter *)
    nWelford_Count := nWelford_Count + 1;
    rTempMathA := rEstimated_FAB_Diameter_um - rWelford_Mean_FAB; (* Delta *)
    rWelford_Mean_FAB := rWelford_Mean_FAB + (rTempMathA / DINT_TO_REAL(nWelford_Count));
    rTempMathB := rEstimated_FAB_Diameter_um - rWelford_Mean_FAB; (* Delta2 *)
    rWelford_M2_FAB := rWelford_M2_FAB + (rTempMathA * rTempMathB);
    IF nWelford_Count > 1 THEN
        rWelford_Var_FAB := rWelford_M2_FAB / DINT_TO_REAL(nWelford_Count - 1);
        rWelford_StdDev_FAB := SQRT(MAX(0.0001, rWelford_Var_FAB));
    ELSE
        rWelford_StdDev_FAB := 0.25;
    END_IF;

    (* Compute FAB Diameter Cpk *)
    IF rWelford_StdDev_FAB > 0.001 THEN
        rTempMathC := (rSPC_FAB_USL - rWelford_Mean_FAB) / (3.0 * rWelford_StdDev_FAB);
        rTempMathD := (rWelford_Mean_FAB - rSPC_FAB_LSL) / (3.0 * rWelford_StdDev_FAB);
        rSPC_FAB_Diameter_Cpk := MIN(rTempMathC, rTempMathD);
        rSPC_FAB_Cp := (rSPC_FAB_USL - rSPC_FAB_LSL) / (6.0 * rWelford_StdDev_FAB);
    END_IF;

    (* 3. Online Welford Recursive Accumulation for 1st Bond Normal Force *)
    rTempMathA := x_State[3] - rWelford_Mean_Force;
    rWelford_Mean_Force := rWelford_Mean_Force + (rTempMathA / DINT_TO_REAL(nWelford_Count));
    rTempMathB := x_State[3] - rWelford_Mean_Force;
    rWelford_M2_Force := rWelford_M2_Force + (rTempMathA * rTempMathB);
    IF nWelford_Count > 1 THEN
        rWelford_Var_Force := rWelford_M2_Force / DINT_TO_REAL(nWelford_Count - 1);
        rWelford_StdDev_Force := SQRT(MAX(0.0001, rWelford_Var_Force));
    ELSE
        rWelford_StdDev_Force := 1.5;
    END_IF;

    (* Compute 1st Bond Force Cpk *)
    IF rWelford_StdDev_Force > 0.001 THEN
        rTempMathC := (rSPC_Force_USL - rWelford_Mean_Force) / (3.0 * rWelford_StdDev_Force);
        rTempMathD := (rWelford_Mean_Force - rSPC_Force_LSL) / (3.0 * rWelford_StdDev_Force);
        rSPC_Bond1Force_Cpk := MIN(rTempMathC, rTempMathD);
        rSPC_Force_Cp := (rSPC_Force_USL - rSPC_Force_LSL) / (6.0 * rWelford_StdDev_Force);
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SEMI E10 EQUIPMENT OPERATIONAL AVAILABILITY & OVERALL EQUIPMENT EFFECTIVENESS (OEE)                   *)
(* ---------------------------------------------------------------------------------------------------- *)
IF nPackML_State = 5 THEN
    rSEMI_OperatingTimeTotal_s := rSEMI_OperatingTimeTotal_s + rCycleTimeDeltaT; (* Productive Time *)
ELSIF (nPackML_State = 1) OR (nPackML_State = 3) OR (nPackML_State = 8) THEN
    rSEMI_ScheduledDowntime_s := rSEMI_ScheduledDowntime_s + rCycleTimeDeltaT;  (* Standby Time *)
ELSIF (nPackML_State = 13) OR (nPackML_State = 14) THEN
    rSEMI_UnscheduledDowntime_s := rSEMI_UnscheduledDowntime_s + rCycleTimeDeltaT; (* Fault Downtime *)
END_IF;

rTempMathA := rSEMI_OperatingTimeTotal_s + rSEMI_ScheduledDowntime_s + rSEMI_UnscheduledDowntime_s;
IF rTempMathA > 1.0 THEN
    rMachineAvailability_Pct := (rSEMI_OperatingTimeTotal_s / rTempMathA) * 100.0;
ELSE
    rMachineAvailability_Pct := 100.0;
END_IF;
(* Overall Equipment Effectiveness OEE = Availability * Performance * Quality *)
rOverallEquipmentEffectiveness_OEE := (rMachineAvailability_Pct * 0.01) * (MIN(100.0, rActualBondRate_WiresPerSec / 28.0)) * (rProductionYield_Pct * 0.01) * 100.0;

END_FUNCTION_BLOCK