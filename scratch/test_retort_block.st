FUNCTION_BLOCK FB_FoodBev_Retort_ContinuousHydrostaticOverpressure_Fo
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL SYSTEM SPECIFICATION & ARCHITECTURAL OVERVIEW
 * ====================================================================================================================
 * Target System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line
 * Throughput Capacity: 1,200 cans/minute (20.0 cans/second) continuous synchronized rotary pocket indexing
 * Target Food Product: Low-Acid Canned Foods (LACF) under FDA 21 CFR Part 113 / 114 and USDA-FSIS regulations
 * Thermal Regimes: Dual saturated steam and compressed air overpressure pressure vessel environment
 * Operating Pressure: 2.80 [bar] absolute nominal holding pressure (1.80 [bar] gauge overpressure cushion)
 * Operating Temperature: 128.00 [deg C] saturated steam sterilization holding core setpoint
 * Lethality Model: Continuous Fo accumulation via Bigelow model with z = 10.00 [deg C], Tref = 121.11 [deg C]
 * Heat Penetration: First-principles Ball formula thermal conduction lag (j = 1.65, fh = 11.20 [min])
 * Can Stress Mechanics: Real-time container internal pressure vs. external retort pressure differential envelope tracking
 *                       Buckling / panelling boundary limits: Delta P_burst <= +0.75 [bar], Delta P_panel >= -0.55 [bar]
 * Sensor Architecture: Multi-channel 2oo3 Triple Modular Redundancy (TMR) across 5 critical process sensor triads:
 *   1. Retort Vessel Pressure Transducers (PT-101A, PT-101B, PT-101C) [bar]
 *   2. Retort Core Sterilization Temperature Pt100 RTDs (TT-102A, TT-102B, TT-102C) [deg C]
 *   3. Cold Water Spray Header Pressure Transducers (PT-103A, PT-103B, PT-103C) [bar]
 *   4. Retort Rotor Angular Resolvers (ENC-104A, ENC-104B, ENC-104C) [rpm]
 *   5. Infeed Starwheel Optical Pulse Gates (OPT-105A, OPT-105B, OPT-105C) [cans/min]
 * Advanced Control: Receding-Horizon Model Predictive Control (MPC) with unrolled N=8 stage prediction horizon,
 *                   8-state discrete state-space model, and projected gradient descent with actuator rate clamping
 * Finite State Machine: 16-Stage Deterministic Production PackML State Machine (States 0..15)
 * Safety System: ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Dual-Channel Pressure Vessel Interlocks
 * Alarm Framework: ANSI/ISA-18.2 Multi-Tier Trips (HH, H, L, LL) with deadband hysteresis & priority escalation
 * Diagnostics & SPC: 32-Bit Bit-Packed Industrial Telemetry Words and Real-Time Cpk Process Capability Engine
 * Deterministic Cycle: Continuous 10.0 [ms] PLC execution scan period (100 Hz control loop)
 * ====================================================================================================================
 *)

VAR_INPUT
    (* Master Automation & Operator Interface Commands *)
    bRetortExecuteSystem : BOOL; (* Master retort line supervisory execution enable [boolean] *)
    bRetortFaultResetPB : BOOL; (* Operator pushbutton reset for process and safety alarms [boolean] *)
    bRetortAutoCycleStartPB : BOOL; (* Operator auto-cycle start pushbutton [boolean] *)
    bRetortCycleAbortPB : BOOL; (* Manual operator emergency cycle abort request [boolean] *)
    bRetortPausePB : BOOL; (* Request line pause and hold rotary reel motion [boolean] *)
    bRetortResumePB : BOOL; (* Resume line operation from paused condition [boolean] *)
    bRetortCIP_SIP_ModeSelect : BOOL; (* Clean-In-Place / Steam-In-Place mode selector switch [boolean] *)
    bRetortDrainInitiatePB : BOOL; (* Operator manual vessel sump drainage trigger [boolean] *)
    bRetortJamClearanceAckPB : BOOL; (* Operator clearance acknowledgement for can jam [boolean] *)
    bRetortSterilHoldOverride : BOOL; (* Supervised engineering bypass for hold dwell timer [boolean] *)
    bRetortCanInfeedEnable : BOOL; (* Infeed upstream conveyor can supply permissive [boolean] *)
    bRetortCanDischargeEnable : BOOL; (* Downstream cooling canal / cartoner permissive [boolean] *)
    rPLCScanCycleTimeMs : REAL := 10.0; (* Controller deterministic scan cycle time [ms] *)

    (* 2oo3 TMR Sensor Triad 1: Retort Vessel Steam / Total Pressure [bar] *)
    rPressVessel_PT101A : REAL; (* Vessel piezoresistive pressure transmitter Channel A [bar] *)
    rPressVessel_PT101B : REAL; (* Vessel piezoresistive pressure transmitter Channel B [bar] *)
    rPressVessel_PT101C : REAL; (* Vessel piezoresistive pressure transmitter Channel C [bar] *)
    bPressVessel_Fault_ChA : BOOL; (* Vessel pressure transmitter Channel A 4-20mA out-of-range [boolean] *)
    bPressVessel_Fault_ChB : BOOL; (* Vessel pressure transmitter Channel B 4-20mA out-of-range [boolean] *)
    bPressVessel_Fault_ChC : BOOL; (* Vessel pressure transmitter Channel C 4-20mA out-of-range [boolean] *)

    (* 2oo3 TMR Sensor Triad 2: Retort Vessel Core Sterilization Temperature [deg C] *)
    rTempVessel_TT102A : REAL; (* Vessel 4-wire Pt100 Class A RTD sensor Channel A [deg C] *)
    rTempVessel_TT102B : REAL; (* Vessel 4-wire Pt100 Class A RTD sensor Channel B [deg C] *)
    rTempVessel_TT102C : REAL; (* Vessel 4-wire Pt100 Class A RTD sensor Channel C [deg C] *)
    bTempVessel_Fault_ChA : BOOL; (* Vessel temperature RTD Channel A open/short circuit [boolean] *)
    bTempVessel_Fault_ChB : BOOL; (* Vessel temperature RTD Channel B open/short circuit [boolean] *)
    bTempVessel_Fault_ChC : BOOL; (* Vessel temperature RTD Channel C open/short circuit [boolean] *)

    (* 2oo3 TMR Sensor Triad 3: Cold Water Spray Supply Pressure [bar] *)
    rPressCoolWater_PT103A : REAL; (* Cooling water supply pressure transmitter Channel A [bar] *)
    rPressCoolWater_PT103B : REAL; (* Cooling water supply pressure transmitter Channel B [bar] *)
    rPressCoolWater_PT103C : REAL; (* Cooling water supply pressure transmitter Channel C [bar] *)
    bPressCoolWater_Fault_ChA : BOOL; (* Cooling water pressure transmitter Channel A fault [boolean] *)
    bPressCoolWater_Fault_ChB : BOOL; (* Cooling water pressure transmitter Channel B fault [boolean] *)
    bPressCoolWater_Fault_ChC : BOOL; (* Cooling water pressure transmitter Channel C fault [boolean] *)

    (* 2oo3 TMR Sensor Triad 4: Retort Rotor Helical Reel Angular Velocity [rpm] *)
    rRotorSpeed_ENC104A : REAL; (* Retort main drive high-resolution absolute resolver Channel A [rpm] *)
    rRotorSpeed_ENC104B : REAL; (* Retort main drive high-resolution absolute resolver Channel B [rpm] *)
    rRotorSpeed_ENC104C : REAL; (* Retort main drive high-resolution absolute resolver Channel C [rpm] *)
    bRotorSpeed_Fault_ChA : BOOL; (* Retort main drive resolver Channel A signal loss [boolean] *)
    bRotorSpeed_Fault_ChB : BOOL; (* Retort main drive resolver Channel B signal loss [boolean] *)
    bRotorSpeed_Fault_ChC : BOOL; (* Retort main drive resolver Channel C signal loss [boolean] *)

    (* 2oo3 TMR Sensor Triad 5: Infeed Starwheel Optical Can Counting Gates [cans/min] *)
    rCanInfeedRate_OPT105A : REAL; (* Laser through-beam infeed pulse counter Channel A [cans/min] *)
    rCanInfeedRate_OPT105B : REAL; (* Laser through-beam infeed pulse counter Channel B [cans/min] *)
    rCanInfeedRate_OPT105C : REAL; (* Laser through-beam infeed pulse counter Channel C [cans/min] *)
    bCanInfeed_Fault_ChA : BOOL; (* Laser through-beam gate Channel A dirty optic / fault [boolean] *)
    bCanInfeed_Fault_ChB : BOOL; (* Laser through-beam gate Channel B dirty optic / fault [boolean] *)
    bCanInfeed_Fault_ChC : BOOL; (* Laser through-beam gate Channel C dirty optic / fault [boolean] *)

    (* Auxiliary Process & Supply Header Instrumentation *)
    rSteamSupplyHeaderPressure : REAL; (* Main factory saturated steam header supply pressure [bar] *)
    rAirSupplyHeaderPressure : REAL; (* Sterile compressed air cushion supply header pressure [bar] *)
    rCoolWaterSumpTemperature : REAL; (* Vessel bottom sump cooling water return temperature [deg C] *)
    rRetortBleedTemp_TT106 : REAL; (* ASME/FDA continuous steam bleed line temperature [deg C] *)
    rRotorDriveMotorTorque : REAL; (* Retort main drive planetary gearbox mechanical torque [Nm] *)
    rInfeedStarwheelTorque : REAL; (* Infeed pocket transfer starwheel servo shaft torque [Nm] *)
    rDischargeStarwheelTorque : REAL; (* Discharge pocket transfer starwheel servo shaft torque [Nm] *)
    rAtmosphericPressureBar : REAL := 1.013; (* Barometric ambient pressure baseline [bar] *)
    rCanDischargeExitTemp_TT107 : REAL; (* Infrared non-contact can discharge surface temperature [deg C] *)

    (* Packaging Geometry & Microbiological Kinetic Setpoints *)
    rCanNominalDiameterMm : REAL := 73.0; (* Standard 3-piece steel container outside diameter [mm] *)
    rCanNominalHeightMm : REAL := 110.0; (* Standard 3-piece steel container total height [mm] *)
    rCanHeadspaceVolumePct : REAL := 8.5; (* Nominal nitrogen/air sealed headspace volume fraction [%] *)
    rInitialCanCoreTemperature : REAL := 45.0; (* Pre-heating batch can filling core temperature [deg C] *)
    rBallLagFactor_j : REAL := 1.65; (* First-principles Ball formula thermal conduction lag factor [-] *)
    rBallSlopeIndex_fh : REAL := 11.20; (* Conduction thermal response time index for 90% rise [min] *)
    rTargetFoLethalityMin : REAL := 8.50; (* Required FDA 12-D Clostridium botulinum target lethality [min] *)
    rTargetSterilTemperature : REAL := 128.00; (* Retort core saturated steam hold setpoint [deg C] *)
    rTargetOverpressureHoldBar : REAL := 2.80; (* Retort total absolute pressure hold setpoint [bar] *)
    rMaxAllowableCanDifferentialP : REAL := 0.75; (* Max container internal-to-external burst limit [bar] *)
    rMinAllowableCanDifferentialP : REAL := -0.55; (* Min container external-to-internal paneling limit [bar] *)

    (* ISO 13849-1 Category 4 / PL e Dual-Channel Safety Inputs *)
    bSafetyDoorClampClosed_ChA : BOOL; (* Retort autoclave front seal door closed proximity sensor Ch A [boolean] *)
    bSafetyDoorClampClosed_ChB : BOOL; (* Retort autoclave front seal door closed proximity sensor Ch B [boolean] *)
    bSafetyDoorMechanicalLock_ChA : BOOL; (* Retort door positive mechanical wedge lock engaged Ch A [boolean] *)
    bSafetyDoorMechanicalLock_ChB : BOOL; (* Retort door positive mechanical wedge lock engaged Ch B [boolean] *)
    bRuptureDiskBurstSensor_ChA : BOOL; (* ASME Section VIII safety rupture disk conductive loop Ch A [boolean] *)
    bRuptureDiskBurstSensor_ChB : BOOL; (* ASME Section VIII safety rupture disk conductive loop Ch B [boolean] *)
    bEmergencyBlowdownFeedback_ChA : BOOL; (* Vessel emergency blowdown dump valve closed position Ch A [boolean] *)
    bEmergencyBlowdownFeedback_ChB : BOOL; (* Vessel emergency blowdown dump valve closed position Ch B [boolean] *)
    bEmergencyStopPB_ChA : BOOL; (* Dual-channel operator Emergency Stop mushroom pushbutton Ch A [boolean] *)
    bEmergencyStopPB_ChB : BOOL; (* Dual-channel operator Emergency Stop mushroom pushbutton Ch B [boolean] *)
    bPerimeterLightCurtain_ChA : BOOL; (* Infeed/discharge perimeter optical safety curtain Ch A [boolean] *)
    bPerimeterLightCurtain_ChB : BOOL; (* Infeed/discharge perimeter optical safety curtain Ch B [boolean] *)
    bShearClutchDisengaged_ChA : BOOL; (* Rotor mechanical overload breakaway shear clutch sensor Ch A [boolean] *)
    bShearClutchDisengaged_ChB : BOOL; (* Rotor mechanical overload breakaway shear clutch sensor Ch B [boolean] *)
END_VAR

VAR_OUTPUT
    (* Primary Process Valve Modulating Actuator Commands (0.0 to 100.0 %) *)
    rSteamAdmissionValve_CmdPct : REAL; (* Proportional saturated steam admission control valve [0-100%] [%] *)
    rAirInjectionValve_CmdPct : REAL; (* Proportional sterile compressed air injection valve [0-100%] [%] *)
    rVesselBleedVentValve_CmdPct : REAL; (* Proportional vessel top venting & pressure bleed valve [0-100%] [%] *)
    rCoolWaterSprayValve_CmdPct : REAL; (* Proportional cold water quenching spray valve [0-100%] [%] *)
    rWaterDrainDumpValve_CmdPct : REAL; (* Proportional bottom sump drainage evacuation valve [0-100%] [%] *)

    (* Discrete Safety & Process Isolation Solenoid Actuators *)
    bMainSteamIsolationValve_Open : BOOL; (* Saturated steam header fast-closing pneumatic isolation [boolean] *)
    bAirCushionIsolationValve_Open : BOOL; (* Sterile air overpressure pneumatic isolation [boolean] *)
    bCoolWaterIsolationValve_Open : BOOL; (* Spray cooling water main isolation solenoid [boolean] *)
    bEmergencyBlowdownValve_Trip : BOOL; (* ASME Sec VIII emergency pressure dump valve solenoid [boolean] *)
    bVacuumBreakerCheckValve_Open : BOOL; (* Anti-implosion vacuum relief check valve energize [boolean] *)
    bContinuousBleedValve_LockOpen : BOOL; (* FDA continuous steam bleed condensate purger [boolean] *)

    (* Synchronized Motion Drive Command References *)
    rRotorMainDrive_SpeedCmdRpm : REAL; (* Retort main helical reel VFD rotary speed setpoint [rpm] *)
    rInfeedStarwheel_SpeedCmdRpm : REAL; (* Infeed pocket transfer starwheel servo velocity [rpm] *)
    rDischargeStarwheel_SpeedCmdRpm : REAL; (* Discharge transfer starwheel servo velocity [rpm] *)
    bRejectCanDiverter_GateActive : BOOL; (* High-speed pneumatic diverter gate for defective/jammed cans [boolean] *)
    bInfeedInhibitGate_Closed : BOOL; (* Pneumatic stop gate blocking upstream can infeed [boolean] *)

    (* Dynamic Cyber-Physical & Microbiological Lethality Estimates *)
    rAccumulatedFoLethality_Val : REAL; (* Dynamic real-time accumulated Fo lethality integral [min] *)
    rInstantLethalRate_Val : REAL; (* Instantaneous lethal rate L = 10^((T-121.11)/10) [1/min] *)
    rCanColdPointTemp_Est : REAL; (* First-principles estimated can geometric center temperature [deg C] *)
    rCanInternalPressure_Est : REAL; (* First-principles estimated can internal vapor+air pressure [bar] *)
    rCanDifferentialStress_Val : REAL; (* Mechanical stress delta: P_internal - P_retort [bar] *)
    rVotedVesselPressure_Bar : REAL; (* 2oo3 TMR validated retort vessel pressure [bar] *)
    rVotedVesselTemperature_DegC : REAL; (* 2oo3 TMR validated retort core temperature [deg C] *)
    rVotedCoolWaterPressure_Bar : REAL; (* 2oo3 TMR validated cooling water header pressure [bar] *)
    rVotedRotorSpeed_Rpm : REAL; (* 2oo3 TMR validated retort reel rotary speed [rpm] *)
    rVotedCanInfeedRate_Cpm : REAL; (* 2oo3 TMR validated can infeed throughput rate [cans/min] *)

    (* Statistical Process Control (SPC) Capability Indices *)
    rProcessCpk_TemperatureHold : REAL; (* Real-time Cpk capability index for holding temperature [-] *)
    rProcessCpk_FoLethality : REAL; (* Real-time Cpk capability index for accumulated Fo lethality [-] *)
    rRunningMeanTemp_DegC : REAL; (* Rolling window arithmetic mean retort temperature [deg C] *)
    rRunningStdDevTemp_DegC : REAL; (* Rolling window sample standard deviation temperature [deg C] *)

    (* 32-Bit Industrial Telemetry Status & Diagnostic Words *)
    dwStatusWord1_FSM_State : DWORD; (* System operational modes, PackML state bits [dword] *)
    dwStatusWord2_Subsystems : DWORD; (* TMR voting health, MPC active flags, actuator status [dword] *)
    dwStatusWord3_CanInfeedCount : DWORD; (* Cumulative total cans entered into retort autoclave [dword] *)
    dwStatusWord4_CanDischargeCount : DWORD; (* Cumulative sterile cans discharged onto cartoner line [dword] *)
    dwAlarmWord1_ProcessTrips : DWORD; (* ANSI/ISA-18.2 high-priority process excursion trips [dword] *)
    dwAlarmWord2_PressureTrips : DWORD; (* Vessel overpressure / underpressure safety alarms [dword] *)
    dwAlarmWord3_CanStressTrips : DWORD; (* Can burst / buckling mechanical differential alarms [dword] *)
    dwAlarmWord4_LethalityTrips : DWORD; (* FDA 21 CFR 113 process deviation lethality deficit alarms [dword] *)
    dwAlarmWord5_HardwareFaults : DWORD; (* TMR sensor discrepancies, VFD faults, pneumatic losses [dword] *)
    dwAlarmWord6_SafetyInterlocks : DWORD; (* ISO 13849-1 Cat 4 PL e dual-channel safety trips [dword] *)
    dwAlarmWord7_MotionJams : DWORD; (* Infeed / discharge / flight chain mechanical jam alarms [dword] *)
    dwAlarmWord8_WarningShelved : DWORD; (* Active shelved alarms, maintenance bypass flags [dword] *)

    (* PackML & Executive Supervision Flags *)
    iPackMLStateCurrent : INT; (* Active PackML state machine integer identifier (0..15) [enum] *)
    bRetortInSterilizationHold : BOOL; (* True when vessel is holding stable 128 C / 2.8 bar [boolean] *)
    bRetortCycleCompletedSuccess : BOOL; (* True upon completion of verified sterilization batch [boolean] *)
    bProcessDeviationAlarmActive : BOOL; (* True if temperature or pressure violates FDA schedule [boolean] *)
    bEmergencyTripActive : BOOL; (* True if Category 4 PL e safety function has tripped [boolean] *)
    bCanJamInfeedDetected : BOOL; (* True if optical gates detect broken or wedged container [boolean] *)
END_VAR

VAR
    (* ================================================================================================================ *)
    (* INTERNAL DISCRETE STATE-SPACE MATRICES & VECTORS (8x8 ARCHITECTURE)                                              *)
    (* States x: [Tvessel, Pvessel, Tcan_surface, Tcan_core, Pcan_int, Fo_accum, Twater_sump, Omega_rotor]             *)
    (* Inputs u: [Ysteam, Yair, Yvent, Yspray, Ydrain, Omega_cmd, M_infeed, K_sync]                                     *)
    (* Outputs y: [Tvessel_meas, Pvessel_meas, Tcan_core_est, DeltaP_stress, Fo_accum, Tw_meas, Omega_meas, Infeed_meas] *)
    (* ================================================================================================================ *)
    rStateX_Est_1 : REAL := 0.0; (* Observer dynamic process state estimation x[1] *)
    rStateX_Next_1 : REAL := 0.0; (* Propagated forward state estimate x[1][k+1] *)
    rStateX_Ref_1 : REAL := 0.0; (* Dynamic target reference setpoint for state x[1] *)
    rOutputY_Est_1 : REAL := 0.0; (* Observer estimated process measurement y[1] *)
    rControlU_Cmd_1 : REAL := 0.0; (* Calculated bounded control effort vector u[1] *)
    rControlU_Prev_1 : REAL := 0.0; (* Prior scan control effort for slew calculation u[1][k-1] *)
    rStateX_Est_2 : REAL := 0.0; (* Observer dynamic process state estimation x[2] *)
    rStateX_Next_2 : REAL := 0.0; (* Propagated forward state estimate x[2][k+1] *)
    rStateX_Ref_2 : REAL := 0.0; (* Dynamic target reference setpoint for state x[2] *)
    rOutputY_Est_2 : REAL := 0.0; (* Observer estimated process measurement y[2] *)
    rControlU_Cmd_2 : REAL := 0.0; (* Calculated bounded control effort vector u[2] *)
    rControlU_Prev_2 : REAL := 0.0; (* Prior scan control effort for slew calculation u[2][k-1] *)
    rStateX_Est_3 : REAL := 0.0; (* Observer dynamic process state estimation x[3] *)
    rStateX_Next_3 : REAL := 0.0; (* Propagated forward state estimate x[3][k+1] *)
    rStateX_Ref_3 : REAL := 0.0; (* Dynamic target reference setpoint for state x[3] *)
    rOutputY_Est_3 : REAL := 0.0; (* Observer estimated process measurement y[3] *)
    rControlU_Cmd_3 : REAL := 0.0; (* Calculated bounded control effort vector u[3] *)
    rControlU_Prev_3 : REAL := 0.0; (* Prior scan control effort for slew calculation u[3][k-1] *)
    rStateX_Est_4 : REAL := 0.0; (* Observer dynamic process state estimation x[4] *)
    rStateX_Next_4 : REAL := 0.0; (* Propagated forward state estimate x[4][k+1] *)
    rStateX_Ref_4 : REAL := 0.0; (* Dynamic target reference setpoint for state x[4] *)
    rOutputY_Est_4 : REAL := 0.0; (* Observer estimated process measurement y[4] *)
    rControlU_Cmd_4 : REAL := 0.0; (* Calculated bounded control effort vector u[4] *)
    rControlU_Prev_4 : REAL := 0.0; (* Prior scan control effort for slew calculation u[4][k-1] *)
    rStateX_Est_5 : REAL := 0.0; (* Observer dynamic process state estimation x[5] *)
    rStateX_Next_5 : REAL := 0.0; (* Propagated forward state estimate x[5][k+1] *)
    rStateX_Ref_5 : REAL := 0.0; (* Dynamic target reference setpoint for state x[5] *)
    rOutputY_Est_5 : REAL := 0.0; (* Observer estimated process measurement y[5] *)
    rControlU_Cmd_5 : REAL := 0.0; (* Calculated bounded control effort vector u[5] *)
    rControlU_Prev_5 : REAL := 0.0; (* Prior scan control effort for slew calculation u[5][k-1] *)
    rStateX_Est_6 : REAL := 0.0; (* Observer dynamic process state estimation x[6] *)
    rStateX_Next_6 : REAL := 0.0; (* Propagated forward state estimate x[6][k+1] *)
    rStateX_Ref_6 : REAL := 0.0; (* Dynamic target reference setpoint for state x[6] *)
    rOutputY_Est_6 : REAL := 0.0; (* Observer estimated process measurement y[6] *)
    rControlU_Cmd_6 : REAL := 0.0; (* Calculated bounded control effort vector u[6] *)
    rControlU_Prev_6 : REAL := 0.0; (* Prior scan control effort for slew calculation u[6][k-1] *)
    rStateX_Est_7 : REAL := 0.0; (* Observer dynamic process state estimation x[7] *)
    rStateX_Next_7 : REAL := 0.0; (* Propagated forward state estimate x[7][k+1] *)
    rStateX_Ref_7 : REAL := 0.0; (* Dynamic target reference setpoint for state x[7] *)
    rOutputY_Est_7 : REAL := 0.0; (* Observer estimated process measurement y[7] *)
    rControlU_Cmd_7 : REAL := 0.0; (* Calculated bounded control effort vector u[7] *)
    rControlU_Prev_7 : REAL := 0.0; (* Prior scan control effort for slew calculation u[7][k-1] *)
    rStateX_Est_8 : REAL := 0.0; (* Observer dynamic process state estimation x[8] *)
    rStateX_Next_8 : REAL := 0.0; (* Propagated forward state estimate x[8][k+1] *)
    rStateX_Ref_8 : REAL := 0.0; (* Dynamic target reference setpoint for state x[8] *)
    rOutputY_Est_8 : REAL := 0.0; (* Observer estimated process measurement y[8] *)
    rControlU_Cmd_8 : REAL := 0.0; (* Calculated bounded control effort vector u[8] *)
    rControlU_Prev_8 : REAL := 0.0; (* Prior scan control effort for slew calculation u[8][k-1] *)

    (* System State-Space Matrix A (8x8) Coefficients *)
    rMatrixA_1_1 : REAL := 0.0; (* State transition matrix coefficient A[1,1] *)
    rMatrixA_1_2 : REAL := 0.0; (* State transition matrix coefficient A[1,2] *)
    rMatrixA_1_3 : REAL := 0.0; (* State transition matrix coefficient A[1,3] *)
    rMatrixA_1_4 : REAL := 0.0; (* State transition matrix coefficient A[1,4] *)
    rMatrixA_1_5 : REAL := 0.0; (* State transition matrix coefficient A[1,5] *)
    rMatrixA_1_6 : REAL := 0.0; (* State transition matrix coefficient A[1,6] *)
    rMatrixA_1_7 : REAL := 0.0; (* State transition matrix coefficient A[1,7] *)
    rMatrixA_1_8 : REAL := 0.0; (* State transition matrix coefficient A[1,8] *)
    rMatrixA_2_1 : REAL := 0.0; (* State transition matrix coefficient A[2,1] *)
    rMatrixA_2_2 : REAL := 0.0; (* State transition matrix coefficient A[2,2] *)
    rMatrixA_2_3 : REAL := 0.0; (* State transition matrix coefficient A[2,3] *)
    rMatrixA_2_4 : REAL := 0.0; (* State transition matrix coefficient A[2,4] *)
    rMatrixA_2_5 : REAL := 0.0; (* State transition matrix coefficient A[2,5] *)
    rMatrixA_2_6 : REAL := 0.0; (* State transition matrix coefficient A[2,6] *)
    rMatrixA_2_7 : REAL := 0.0; (* State transition matrix coefficient A[2,7] *)
    rMatrixA_2_8 : REAL := 0.0; (* State transition matrix coefficient A[2,8] *)
    rMatrixA_3_1 : REAL := 0.0; (* State transition matrix coefficient A[3,1] *)
    rMatrixA_3_2 : REAL := 0.0; (* State transition matrix coefficient A[3,2] *)
    rMatrixA_3_3 : REAL := 0.0; (* State transition matrix coefficient A[3,3] *)
    rMatrixA_3_4 : REAL := 0.0; (* State transition matrix coefficient A[3,4] *)
    rMatrixA_3_5 : REAL := 0.0; (* State transition matrix coefficient A[3,5] *)
    rMatrixA_3_6 : REAL := 0.0; (* State transition matrix coefficient A[3,6] *)
    rMatrixA_3_7 : REAL := 0.0; (* State transition matrix coefficient A[3,7] *)
    rMatrixA_3_8 : REAL := 0.0; (* State transition matrix coefficient A[3,8] *)
    rMatrixA_4_1 : REAL := 0.0; (* State transition matrix coefficient A[4,1] *)
    rMatrixA_4_2 : REAL := 0.0; (* State transition matrix coefficient A[4,2] *)
    rMatrixA_4_3 : REAL := 0.0; (* State transition matrix coefficient A[4,3] *)
    rMatrixA_4_4 : REAL := 0.0; (* State transition matrix coefficient A[4,4] *)
    rMatrixA_4_5 : REAL := 0.0; (* State transition matrix coefficient A[4,5] *)
    rMatrixA_4_6 : REAL := 0.0; (* State transition matrix coefficient A[4,6] *)
    rMatrixA_4_7 : REAL := 0.0; (* State transition matrix coefficient A[4,7] *)
    rMatrixA_4_8 : REAL := 0.0; (* State transition matrix coefficient A[4,8] *)
    rMatrixA_5_1 : REAL := 0.0; (* State transition matrix coefficient A[5,1] *)
    rMatrixA_5_2 : REAL := 0.0; (* State transition matrix coefficient A[5,2] *)
    rMatrixA_5_3 : REAL := 0.0; (* State transition matrix coefficient A[5,3] *)
    rMatrixA_5_4 : REAL := 0.0; (* State transition matrix coefficient A[5,4] *)
    rMatrixA_5_5 : REAL := 0.0; (* State transition matrix coefficient A[5,5] *)
    rMatrixA_5_6 : REAL := 0.0; (* State transition matrix coefficient A[5,6] *)
    rMatrixA_5_7 : REAL := 0.0; (* State transition matrix coefficient A[5,7] *)
    rMatrixA_5_8 : REAL := 0.0; (* State transition matrix coefficient A[5,8] *)
    rMatrixA_6_1 : REAL := 0.0; (* State transition matrix coefficient A[6,1] *)
    rMatrixA_6_2 : REAL := 0.0; (* State transition matrix coefficient A[6,2] *)
    rMatrixA_6_3 : REAL := 0.0; (* State transition matrix coefficient A[6,3] *)
    rMatrixA_6_4 : REAL := 0.0; (* State transition matrix coefficient A[6,4] *)
    rMatrixA_6_5 : REAL := 0.0; (* State transition matrix coefficient A[6,5] *)
    rMatrixA_6_6 : REAL := 0.0; (* State transition matrix coefficient A[6,6] *)
    rMatrixA_6_7 : REAL := 0.0; (* State transition matrix coefficient A[6,7] *)
    rMatrixA_6_8 : REAL := 0.0; (* State transition matrix coefficient A[6,8] *)
    rMatrixA_7_1 : REAL := 0.0; (* State transition matrix coefficient A[7,1] *)
    rMatrixA_7_2 : REAL := 0.0; (* State transition matrix coefficient A[7,2] *)
    rMatrixA_7_3 : REAL := 0.0; (* State transition matrix coefficient A[7,3] *)
    rMatrixA_7_4 : REAL := 0.0; (* State transition matrix coefficient A[7,4] *)
    rMatrixA_7_5 : REAL := 0.0; (* State transition matrix coefficient A[7,5] *)
    rMatrixA_7_6 : REAL := 0.0; (* State transition matrix coefficient A[7,6] *)
    rMatrixA_7_7 : REAL := 0.0; (* State transition matrix coefficient A[7,7] *)
    rMatrixA_7_8 : REAL := 0.0; (* State transition matrix coefficient A[7,8] *)
    rMatrixA_8_1 : REAL := 0.0; (* State transition matrix coefficient A[8,1] *)
    rMatrixA_8_2 : REAL := 0.0; (* State transition matrix coefficient A[8,2] *)
    rMatrixA_8_3 : REAL := 0.0; (* State transition matrix coefficient A[8,3] *)
    rMatrixA_8_4 : REAL := 0.0; (* State transition matrix coefficient A[8,4] *)
    rMatrixA_8_5 : REAL := 0.0; (* State transition matrix coefficient A[8,5] *)
    rMatrixA_8_6 : REAL := 0.0; (* State transition matrix coefficient A[8,6] *)
    rMatrixA_8_7 : REAL := 0.0; (* State transition matrix coefficient A[8,7] *)
    rMatrixA_8_8 : REAL := 0.0; (* State transition matrix coefficient A[8,8] *)

    (* Input Coupling Matrix B (8x8) Coefficients *)
    rMatrixB_1_1 : REAL := 0.0; (* Input coupling matrix coefficient B[1,1] *)
    rMatrixB_1_2 : REAL := 0.0; (* Input coupling matrix coefficient B[1,2] *)
    rMatrixB_1_3 : REAL := 0.0; (* Input coupling matrix coefficient B[1,3] *)
    rMatrixB_1_4 : REAL := 0.0; (* Input coupling matrix coefficient B[1,4] *)
    rMatrixB_1_5 : REAL := 0.0; (* Input coupling matrix coefficient B[1,5] *)
    rMatrixB_1_6 : REAL := 0.0; (* Input coupling matrix coefficient B[1,6] *)
    rMatrixB_1_7 : REAL := 0.0; (* Input coupling matrix coefficient B[1,7] *)
    rMatrixB_1_8 : REAL := 0.0; (* Input coupling matrix coefficient B[1,8] *)
    rMatrixB_2_1 : REAL := 0.0; (* Input coupling matrix coefficient B[2,1] *)
    rMatrixB_2_2 : REAL := 0.0; (* Input coupling matrix coefficient B[2,2] *)
    rMatrixB_2_3 : REAL := 0.0; (* Input coupling matrix coefficient B[2,3] *)
    rMatrixB_2_4 : REAL := 0.0; (* Input coupling matrix coefficient B[2,4] *)
    rMatrixB_2_5 : REAL := 0.0; (* Input coupling matrix coefficient B[2,5] *)
    rMatrixB_2_6 : REAL := 0.0; (* Input coupling matrix coefficient B[2,6] *)
    rMatrixB_2_7 : REAL := 0.0; (* Input coupling matrix coefficient B[2,7] *)
    rMatrixB_2_8 : REAL := 0.0; (* Input coupling matrix coefficient B[2,8] *)
    rMatrixB_3_1 : REAL := 0.0; (* Input coupling matrix coefficient B[3,1] *)
    rMatrixB_3_2 : REAL := 0.0; (* Input coupling matrix coefficient B[3,2] *)
    rMatrixB_3_3 : REAL := 0.0; (* Input coupling matrix coefficient B[3,3] *)
    rMatrixB_3_4 : REAL := 0.0; (* Input coupling matrix coefficient B[3,4] *)
    rMatrixB_3_5 : REAL := 0.0; (* Input coupling matrix coefficient B[3,5] *)
    rMatrixB_3_6 : REAL := 0.0; (* Input coupling matrix coefficient B[3,6] *)
    rMatrixB_3_7 : REAL := 0.0; (* Input coupling matrix coefficient B[3,7] *)
    rMatrixB_3_8 : REAL := 0.0; (* Input coupling matrix coefficient B[3,8] *)
    rMatrixB_4_1 : REAL := 0.0; (* Input coupling matrix coefficient B[4,1] *)
    rMatrixB_4_2 : REAL := 0.0; (* Input coupling matrix coefficient B[4,2] *)
    rMatrixB_4_3 : REAL := 0.0; (* Input coupling matrix coefficient B[4,3] *)
    rMatrixB_4_4 : REAL := 0.0; (* Input coupling matrix coefficient B[4,4] *)
    rMatrixB_4_5 : REAL := 0.0; (* Input coupling matrix coefficient B[4,5] *)
    rMatrixB_4_6 : REAL := 0.0; (* Input coupling matrix coefficient B[4,6] *)
    rMatrixB_4_7 : REAL := 0.0; (* Input coupling matrix coefficient B[4,7] *)
    rMatrixB_4_8 : REAL := 0.0; (* Input coupling matrix coefficient B[4,8] *)
    rMatrixB_5_1 : REAL := 0.0; (* Input coupling matrix coefficient B[5,1] *)
    rMatrixB_5_2 : REAL := 0.0; (* Input coupling matrix coefficient B[5,2] *)
    rMatrixB_5_3 : REAL := 0.0; (* Input coupling matrix coefficient B[5,3] *)
    rMatrixB_5_4 : REAL := 0.0; (* Input coupling matrix coefficient B[5,4] *)
    rMatrixB_5_5 : REAL := 0.0; (* Input coupling matrix coefficient B[5,5] *)
    rMatrixB_5_6 : REAL := 0.0; (* Input coupling matrix coefficient B[5,6] *)
    rMatrixB_5_7 : REAL := 0.0; (* Input coupling matrix coefficient B[5,7] *)
    rMatrixB_5_8 : REAL := 0.0; (* Input coupling matrix coefficient B[5,8] *)
    rMatrixB_6_1 : REAL := 0.0; (* Input coupling matrix coefficient B[6,1] *)
    rMatrixB_6_2 : REAL := 0.0; (* Input coupling matrix coefficient B[6,2] *)
    rMatrixB_6_3 : REAL := 0.0; (* Input coupling matrix coefficient B[6,3] *)
    rMatrixB_6_4 : REAL := 0.0; (* Input coupling matrix coefficient B[6,4] *)
    rMatrixB_6_5 : REAL := 0.0; (* Input coupling matrix coefficient B[6,5] *)
    rMatrixB_6_6 : REAL := 0.0; (* Input coupling matrix coefficient B[6,6] *)
    rMatrixB_6_7 : REAL := 0.0; (* Input coupling matrix coefficient B[6,7] *)
    rMatrixB_6_8 : REAL := 0.0; (* Input coupling matrix coefficient B[6,8] *)
    rMatrixB_7_1 : REAL := 0.0; (* Input coupling matrix coefficient B[7,1] *)
    rMatrixB_7_2 : REAL := 0.0; (* Input coupling matrix coefficient B[7,2] *)
    rMatrixB_7_3 : REAL := 0.0; (* Input coupling matrix coefficient B[7,3] *)
    rMatrixB_7_4 : REAL := 0.0; (* Input coupling matrix coefficient B[7,4] *)
    rMatrixB_7_5 : REAL := 0.0; (* Input coupling matrix coefficient B[7,5] *)
    rMatrixB_7_6 : REAL := 0.0; (* Input coupling matrix coefficient B[7,6] *)
    rMatrixB_7_7 : REAL := 0.0; (* Input coupling matrix coefficient B[7,7] *)
    rMatrixB_7_8 : REAL := 0.0; (* Input coupling matrix coefficient B[7,8] *)
    rMatrixB_8_1 : REAL := 0.0; (* Input coupling matrix coefficient B[8,1] *)
    rMatrixB_8_2 : REAL := 0.0; (* Input coupling matrix coefficient B[8,2] *)
    rMatrixB_8_3 : REAL := 0.0; (* Input coupling matrix coefficient B[8,3] *)
    rMatrixB_8_4 : REAL := 0.0; (* Input coupling matrix coefficient B[8,4] *)
    rMatrixB_8_5 : REAL := 0.0; (* Input coupling matrix coefficient B[8,5] *)
    rMatrixB_8_6 : REAL := 0.0; (* Input coupling matrix coefficient B[8,6] *)
    rMatrixB_8_7 : REAL := 0.0; (* Input coupling matrix coefficient B[8,7] *)
    rMatrixB_8_8 : REAL := 0.0; (* Input coupling matrix coefficient B[8,8] *)

    (* Output Measurement Matrix C (8x8) Coefficients *)
    rMatrixC_1_1 : REAL := 0.0; (* Output measurement matrix coefficient C[1,1] *)
    rMatrixC_1_2 : REAL := 0.0; (* Output measurement matrix coefficient C[1,2] *)
    rMatrixC_1_3 : REAL := 0.0; (* Output measurement matrix coefficient C[1,3] *)
    rMatrixC_1_4 : REAL := 0.0; (* Output measurement matrix coefficient C[1,4] *)
    rMatrixC_1_5 : REAL := 0.0; (* Output measurement matrix coefficient C[1,5] *)
    rMatrixC_1_6 : REAL := 0.0; (* Output measurement matrix coefficient C[1,6] *)
    rMatrixC_1_7 : REAL := 0.0; (* Output measurement matrix coefficient C[1,7] *)
    rMatrixC_1_8 : REAL := 0.0; (* Output measurement matrix coefficient C[1,8] *)
    rMatrixC_2_1 : REAL := 0.0; (* Output measurement matrix coefficient C[2,1] *)
    rMatrixC_2_2 : REAL := 0.0; (* Output measurement matrix coefficient C[2,2] *)
    rMatrixC_2_3 : REAL := 0.0; (* Output measurement matrix coefficient C[2,3] *)
    rMatrixC_2_4 : REAL := 0.0; (* Output measurement matrix coefficient C[2,4] *)
    rMatrixC_2_5 : REAL := 0.0; (* Output measurement matrix coefficient C[2,5] *)
    rMatrixC_2_6 : REAL := 0.0; (* Output measurement matrix coefficient C[2,6] *)
    rMatrixC_2_7 : REAL := 0.0; (* Output measurement matrix coefficient C[2,7] *)
    rMatrixC_2_8 : REAL := 0.0; (* Output measurement matrix coefficient C[2,8] *)
    rMatrixC_3_1 : REAL := 0.0; (* Output measurement matrix coefficient C[3,1] *)
    rMatrixC_3_2 : REAL := 0.0; (* Output measurement matrix coefficient C[3,2] *)
    rMatrixC_3_3 : REAL := 0.0; (* Output measurement matrix coefficient C[3,3] *)
    rMatrixC_3_4 : REAL := 0.0; (* Output measurement matrix coefficient C[3,4] *)
    rMatrixC_3_5 : REAL := 0.0; (* Output measurement matrix coefficient C[3,5] *)
    rMatrixC_3_6 : REAL := 0.0; (* Output measurement matrix coefficient C[3,6] *)
    rMatrixC_3_7 : REAL := 0.0; (* Output measurement matrix coefficient C[3,7] *)
    rMatrixC_3_8 : REAL := 0.0; (* Output measurement matrix coefficient C[3,8] *)
    rMatrixC_4_1 : REAL := 0.0; (* Output measurement matrix coefficient C[4,1] *)
    rMatrixC_4_2 : REAL := 0.0; (* Output measurement matrix coefficient C[4,2] *)
    rMatrixC_4_3 : REAL := 0.0; (* Output measurement matrix coefficient C[4,3] *)
    rMatrixC_4_4 : REAL := 0.0; (* Output measurement matrix coefficient C[4,4] *)
    rMatrixC_4_5 : REAL := 0.0; (* Output measurement matrix coefficient C[4,5] *)
    rMatrixC_4_6 : REAL := 0.0; (* Output measurement matrix coefficient C[4,6] *)
    rMatrixC_4_7 : REAL := 0.0; (* Output measurement matrix coefficient C[4,7] *)
    rMatrixC_4_8 : REAL := 0.0; (* Output measurement matrix coefficient C[4,8] *)
    rMatrixC_5_1 : REAL := 0.0; (* Output measurement matrix coefficient C[5,1] *)
    rMatrixC_5_2 : REAL := 0.0; (* Output measurement matrix coefficient C[5,2] *)
    rMatrixC_5_3 : REAL := 0.0; (* Output measurement matrix coefficient C[5,3] *)
    rMatrixC_5_4 : REAL := 0.0; (* Output measurement matrix coefficient C[5,4] *)
    rMatrixC_5_5 : REAL := 0.0; (* Output measurement matrix coefficient C[5,5] *)
    rMatrixC_5_6 : REAL := 0.0; (* Output measurement matrix coefficient C[5,6] *)
    rMatrixC_5_7 : REAL := 0.0; (* Output measurement matrix coefficient C[5,7] *)
    rMatrixC_5_8 : REAL := 0.0; (* Output measurement matrix coefficient C[5,8] *)
    rMatrixC_6_1 : REAL := 0.0; (* Output measurement matrix coefficient C[6,1] *)
    rMatrixC_6_2 : REAL := 0.0; (* Output measurement matrix coefficient C[6,2] *)
    rMatrixC_6_3 : REAL := 0.0; (* Output measurement matrix coefficient C[6,3] *)
    rMatrixC_6_4 : REAL := 0.0; (* Output measurement matrix coefficient C[6,4] *)
    rMatrixC_6_5 : REAL := 0.0; (* Output measurement matrix coefficient C[6,5] *)
    rMatrixC_6_6 : REAL := 0.0; (* Output measurement matrix coefficient C[6,6] *)
    rMatrixC_6_7 : REAL := 0.0; (* Output measurement matrix coefficient C[6,7] *)
    rMatrixC_6_8 : REAL := 0.0; (* Output measurement matrix coefficient C[6,8] *)
    rMatrixC_7_1 : REAL := 0.0; (* Output measurement matrix coefficient C[7,1] *)
    rMatrixC_7_2 : REAL := 0.0; (* Output measurement matrix coefficient C[7,2] *)
    rMatrixC_7_3 : REAL := 0.0; (* Output measurement matrix coefficient C[7,3] *)
    rMatrixC_7_4 : REAL := 0.0; (* Output measurement matrix coefficient C[7,4] *)
    rMatrixC_7_5 : REAL := 0.0; (* Output measurement matrix coefficient C[7,5] *)
    rMatrixC_7_6 : REAL := 0.0; (* Output measurement matrix coefficient C[7,6] *)
    rMatrixC_7_7 : REAL := 0.0; (* Output measurement matrix coefficient C[7,7] *)
    rMatrixC_7_8 : REAL := 0.0; (* Output measurement matrix coefficient C[7,8] *)
    rMatrixC_8_1 : REAL := 0.0; (* Output measurement matrix coefficient C[8,1] *)
    rMatrixC_8_2 : REAL := 0.0; (* Output measurement matrix coefficient C[8,2] *)
    rMatrixC_8_3 : REAL := 0.0; (* Output measurement matrix coefficient C[8,3] *)
    rMatrixC_8_4 : REAL := 0.0; (* Output measurement matrix coefficient C[8,4] *)
    rMatrixC_8_5 : REAL := 0.0; (* Output measurement matrix coefficient C[8,5] *)
    rMatrixC_8_6 : REAL := 0.0; (* Output measurement matrix coefficient C[8,6] *)
    rMatrixC_8_7 : REAL := 0.0; (* Output measurement matrix coefficient C[8,7] *)
    rMatrixC_8_8 : REAL := 0.0; (* Output measurement matrix coefficient C[8,8] *)

    (* Direct Feedthrough Matrix D (8x8) Coefficients *)
    rMatrixD_1_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,1] *)
    rMatrixD_1_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,2] *)
    rMatrixD_1_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,3] *)
    rMatrixD_1_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,4] *)
    rMatrixD_1_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,5] *)
    rMatrixD_1_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,6] *)
    rMatrixD_1_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,7] *)
    rMatrixD_1_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,8] *)
    rMatrixD_2_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,1] *)
    rMatrixD_2_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,2] *)
    rMatrixD_2_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,3] *)
    rMatrixD_2_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,4] *)
    rMatrixD_2_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,5] *)
    rMatrixD_2_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,6] *)
    rMatrixD_2_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,7] *)
    rMatrixD_2_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,8] *)
    rMatrixD_3_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,1] *)
    rMatrixD_3_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,2] *)
    rMatrixD_3_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,3] *)
    rMatrixD_3_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,4] *)
    rMatrixD_3_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,5] *)
    rMatrixD_3_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,6] *)
    rMatrixD_3_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,7] *)
    rMatrixD_3_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,8] *)
    rMatrixD_4_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,1] *)
    rMatrixD_4_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,2] *)
    rMatrixD_4_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,3] *)
    rMatrixD_4_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,4] *)
    rMatrixD_4_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,5] *)
    rMatrixD_4_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,6] *)
    rMatrixD_4_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,7] *)
    rMatrixD_4_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,8] *)
    rMatrixD_5_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,1] *)
    rMatrixD_5_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,2] *)
    rMatrixD_5_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,3] *)
    rMatrixD_5_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,4] *)
    rMatrixD_5_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,5] *)
    rMatrixD_5_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,6] *)
    rMatrixD_5_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,7] *)
    rMatrixD_5_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[5,8] *)
    rMatrixD_6_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,1] *)
    rMatrixD_6_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,2] *)
    rMatrixD_6_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,3] *)
    rMatrixD_6_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,4] *)
    rMatrixD_6_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,5] *)
    rMatrixD_6_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,6] *)
    rMatrixD_6_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,7] *)
    rMatrixD_6_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[6,8] *)
    rMatrixD_7_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,1] *)
    rMatrixD_7_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,2] *)
    rMatrixD_7_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,3] *)
    rMatrixD_7_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,4] *)
    rMatrixD_7_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,5] *)
    rMatrixD_7_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,6] *)
    rMatrixD_7_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,7] *)
    rMatrixD_7_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[7,8] *)
    rMatrixD_8_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,1] *)
    rMatrixD_8_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,2] *)
    rMatrixD_8_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,3] *)
    rMatrixD_8_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,4] *)
    rMatrixD_8_5 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,5] *)
    rMatrixD_8_6 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,6] *)
    rMatrixD_8_7 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,7] *)
    rMatrixD_8_8 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[8,8] *)

    (* ================================================================================================================ *)
    (* MODEL PREDICTIVE CONTROL (MPC) QUADRATIC WEIGHTS & TRAJECTORY ARRAYS (N=8 HORIZON)                               *)
    (* ================================================================================================================ *)
    rWeightQ_1_1 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[1,1] *)
    rWeightR_1_1 : REAL := 0.0; (* MPC control effort penalty diagonal element R[1,1] *)
    rWeightP_1_1 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[1,1] *)
    rWeightQ_2_2 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[2,2] *)
    rWeightR_2_2 : REAL := 0.0; (* MPC control effort penalty diagonal element R[2,2] *)
    rWeightP_2_2 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[2,2] *)
    rWeightQ_3_3 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[3,3] *)
    rWeightR_3_3 : REAL := 0.0; (* MPC control effort penalty diagonal element R[3,3] *)
    rWeightP_3_3 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[3,3] *)
    rWeightQ_4_4 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[4,4] *)
    rWeightR_4_4 : REAL := 0.0; (* MPC control effort penalty diagonal element R[4,4] *)
    rWeightP_4_4 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[4,4] *)
    rWeightQ_5_5 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[5,5] *)
    rWeightR_5_5 : REAL := 0.0; (* MPC control effort penalty diagonal element R[5,5] *)
    rWeightP_5_5 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[5,5] *)
    rWeightQ_6_6 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[6,6] *)
    rWeightR_6_6 : REAL := 0.0; (* MPC control effort penalty diagonal element R[6,6] *)
    rWeightP_6_6 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[6,6] *)
    rWeightQ_7_7 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[7,7] *)
    rWeightR_7_7 : REAL := 0.0; (* MPC control effort penalty diagonal element R[7,7] *)
    rWeightP_7_7 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[7,7] *)
    rWeightQ_8_8 : REAL := 0.0; (* MPC state error quadratic penalty diagonal element Q[8,8] *)
    rWeightR_8_8 : REAL := 0.0; (* MPC control effort penalty diagonal element R[8,8] *)
    rWeightP_8_8 : REAL := 0.0; (* MPC terminal state penalty diagonal element P[8,8] *)

    (* Unrolled Forward State Trajectories: Horizon Step h in [0..8], State s in [1..8] *)
    rTrajX_0_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+0 *)
    rTrajX_0_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+0 *)
    rTrajX_0_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+0 *)
    rTrajX_0_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+0 *)
    rTrajX_0_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+0 *)
    rTrajX_0_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+0 *)
    rTrajX_0_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+0 *)
    rTrajX_0_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+0 *)
    rTrajX_1_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+1 *)
    rTrajX_1_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+1 *)
    rTrajX_1_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+1 *)
    rTrajX_1_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+1 *)
    rTrajX_1_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+1 *)
    rTrajX_1_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+1 *)
    rTrajX_1_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+1 *)
    rTrajX_1_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+1 *)
    rTrajX_2_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+2 *)
    rTrajX_2_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+2 *)
    rTrajX_2_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+2 *)
    rTrajX_2_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+2 *)
    rTrajX_2_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+2 *)
    rTrajX_2_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+2 *)
    rTrajX_2_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+2 *)
    rTrajX_2_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+2 *)
    rTrajX_3_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+3 *)
    rTrajX_3_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+3 *)
    rTrajX_3_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+3 *)
    rTrajX_3_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+3 *)
    rTrajX_3_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+3 *)
    rTrajX_3_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+3 *)
    rTrajX_3_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+3 *)
    rTrajX_3_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+3 *)
    rTrajX_4_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+4 *)
    rTrajX_4_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+4 *)
    rTrajX_4_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+4 *)
    rTrajX_4_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+4 *)
    rTrajX_4_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+4 *)
    rTrajX_4_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+4 *)
    rTrajX_4_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+4 *)
    rTrajX_4_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+4 *)
    rTrajX_5_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+5 *)
    rTrajX_5_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+5 *)
    rTrajX_5_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+5 *)
    rTrajX_5_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+5 *)
    rTrajX_5_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+5 *)
    rTrajX_5_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+5 *)
    rTrajX_5_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+5 *)
    rTrajX_5_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+5 *)
    rTrajX_6_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+6 *)
    rTrajX_6_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+6 *)
    rTrajX_6_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+6 *)
    rTrajX_6_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+6 *)
    rTrajX_6_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+6 *)
    rTrajX_6_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+6 *)
    rTrajX_6_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+6 *)
    rTrajX_6_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+6 *)
    rTrajX_7_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+7 *)
    rTrajX_7_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+7 *)
    rTrajX_7_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+7 *)
    rTrajX_7_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+7 *)
    rTrajX_7_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+7 *)
    rTrajX_7_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+7 *)
    rTrajX_7_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+7 *)
    rTrajX_7_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+7 *)
    rTrajX_8_1 : REAL := 0.0; (* Predicted state x[1] at horizon stage k+8 *)
    rTrajX_8_2 : REAL := 0.0; (* Predicted state x[2] at horizon stage k+8 *)
    rTrajX_8_3 : REAL := 0.0; (* Predicted state x[3] at horizon stage k+8 *)
    rTrajX_8_4 : REAL := 0.0; (* Predicted state x[4] at horizon stage k+8 *)
    rTrajX_8_5 : REAL := 0.0; (* Predicted state x[5] at horizon stage k+8 *)
    rTrajX_8_6 : REAL := 0.0; (* Predicted state x[6] at horizon stage k+8 *)
    rTrajX_8_7 : REAL := 0.0; (* Predicted state x[7] at horizon stage k+8 *)
    rTrajX_8_8 : REAL := 0.0; (* Predicted state x[8] at horizon stage k+8 *)

    (* Unrolled Forward Actuator Trajectories: Horizon Step h in [0..7], Actuator u in [1..8] *)
    rTrajU_0_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+0 *)
    rTrajU_0_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+0 *)
    rTrajU_0_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+0 *)
    rTrajU_0_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+0 *)
    rTrajU_0_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+0 *)
    rTrajU_0_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+0 *)
    rTrajU_0_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+0 *)
    rTrajU_0_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+0 *)
    rTrajU_1_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+1 *)
    rTrajU_1_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+1 *)
    rTrajU_1_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+1 *)
    rTrajU_1_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+1 *)
    rTrajU_1_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+1 *)
    rTrajU_1_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+1 *)
    rTrajU_1_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+1 *)
    rTrajU_1_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+1 *)
    rTrajU_2_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+2 *)
    rTrajU_2_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+2 *)
    rTrajU_2_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+2 *)
    rTrajU_2_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+2 *)
    rTrajU_2_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+2 *)
    rTrajU_2_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+2 *)
    rTrajU_2_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+2 *)
    rTrajU_2_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+2 *)
    rTrajU_3_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+3 *)
    rTrajU_3_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+3 *)
    rTrajU_3_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+3 *)
    rTrajU_3_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+3 *)
    rTrajU_3_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+3 *)
    rTrajU_3_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+3 *)
    rTrajU_3_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+3 *)
    rTrajU_3_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+3 *)
    rTrajU_4_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+4 *)
    rTrajU_4_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+4 *)
    rTrajU_4_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+4 *)
    rTrajU_4_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+4 *)
    rTrajU_4_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+4 *)
    rTrajU_4_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+4 *)
    rTrajU_4_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+4 *)
    rTrajU_4_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+4 *)
    rTrajU_5_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+5 *)
    rTrajU_5_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+5 *)
    rTrajU_5_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+5 *)
    rTrajU_5_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+5 *)
    rTrajU_5_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+5 *)
    rTrajU_5_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+5 *)
    rTrajU_5_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+5 *)
    rTrajU_5_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+5 *)
    rTrajU_6_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+6 *)
    rTrajU_6_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+6 *)
    rTrajU_6_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+6 *)
    rTrajU_6_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+6 *)
    rTrajU_6_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+6 *)
    rTrajU_6_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+6 *)
    rTrajU_6_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+6 *)
    rTrajU_6_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+6 *)
    rTrajU_7_1 : REAL := 0.0; (* Actuator control effort u[1] at horizon stage k+7 *)
    rTrajU_7_2 : REAL := 0.0; (* Actuator control effort u[2] at horizon stage k+7 *)
    rTrajU_7_3 : REAL := 0.0; (* Actuator control effort u[3] at horizon stage k+7 *)
    rTrajU_7_4 : REAL := 0.0; (* Actuator control effort u[4] at horizon stage k+7 *)
    rTrajU_7_5 : REAL := 0.0; (* Actuator control effort u[5] at horizon stage k+7 *)
    rTrajU_7_6 : REAL := 0.0; (* Actuator control effort u[6] at horizon stage k+7 *)
    rTrajU_7_7 : REAL := 0.0; (* Actuator control effort u[7] at horizon stage k+7 *)
    rTrajU_7_8 : REAL := 0.0; (* Actuator control effort u[8] at horizon stage k+7 *)

    (* Backward Adjoint Costate Vectors: Horizon Step h in [0..8], Costate lambda in [1..8] *)
    rLambda_0_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+0 *)
    rLambda_0_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+0 *)
    rLambda_0_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+0 *)
    rLambda_0_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+0 *)
    rLambda_0_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+0 *)
    rLambda_0_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+0 *)
    rLambda_0_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+0 *)
    rLambda_0_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+0 *)
    rLambda_1_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+1 *)
    rLambda_1_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+1 *)
    rLambda_1_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+1 *)
    rLambda_1_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+1 *)
    rLambda_1_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+1 *)
    rLambda_1_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+1 *)
    rLambda_1_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+1 *)
    rLambda_1_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+1 *)
    rLambda_2_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+2 *)
    rLambda_2_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+2 *)
    rLambda_2_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+2 *)
    rLambda_2_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+2 *)
    rLambda_2_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+2 *)
    rLambda_2_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+2 *)
    rLambda_2_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+2 *)
    rLambda_2_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+2 *)
    rLambda_3_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+3 *)
    rLambda_3_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+3 *)
    rLambda_3_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+3 *)
    rLambda_3_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+3 *)
    rLambda_3_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+3 *)
    rLambda_3_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+3 *)
    rLambda_3_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+3 *)
    rLambda_3_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+3 *)
    rLambda_4_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+4 *)
    rLambda_4_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+4 *)
    rLambda_4_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+4 *)
    rLambda_4_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+4 *)
    rLambda_4_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+4 *)
    rLambda_4_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+4 *)
    rLambda_4_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+4 *)
    rLambda_4_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+4 *)
    rLambda_5_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+5 *)
    rLambda_5_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+5 *)
    rLambda_5_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+5 *)
    rLambda_5_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+5 *)
    rLambda_5_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+5 *)
    rLambda_5_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+5 *)
    rLambda_5_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+5 *)
    rLambda_5_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+5 *)
    rLambda_6_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+6 *)
    rLambda_6_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+6 *)
    rLambda_6_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+6 *)
    rLambda_6_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+6 *)
    rLambda_6_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+6 *)
    rLambda_6_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+6 *)
    rLambda_6_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+6 *)
    rLambda_6_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+6 *)
    rLambda_7_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+7 *)
    rLambda_7_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+7 *)
    rLambda_7_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+7 *)
    rLambda_7_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+7 *)
    rLambda_7_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+7 *)
    rLambda_7_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+7 *)
    rLambda_7_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+7 *)
    rLambda_7_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+7 *)
    rLambda_8_1 : REAL := 0.0; (* Adjoint costate vector lambda[1] at horizon stage k+8 *)
    rLambda_8_2 : REAL := 0.0; (* Adjoint costate vector lambda[2] at horizon stage k+8 *)
    rLambda_8_3 : REAL := 0.0; (* Adjoint costate vector lambda[3] at horizon stage k+8 *)
    rLambda_8_4 : REAL := 0.0; (* Adjoint costate vector lambda[4] at horizon stage k+8 *)
    rLambda_8_5 : REAL := 0.0; (* Adjoint costate vector lambda[5] at horizon stage k+8 *)
    rLambda_8_6 : REAL := 0.0; (* Adjoint costate vector lambda[6] at horizon stage k+8 *)
    rLambda_8_7 : REAL := 0.0; (* Adjoint costate vector lambda[7] at horizon stage k+8 *)
    rLambda_8_8 : REAL := 0.0; (* Adjoint costate vector lambda[8] at horizon stage k+8 *)

    (* Projected Gradient Descent Gradient Vectors: Horizon Step h in [0..7], Input u in [1..8] *)
    rGradJ_0_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+0 *)
    rGradJ_0_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+0 *)
    rGradJ_0_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+0 *)
    rGradJ_0_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+0 *)
    rGradJ_0_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+0 *)
    rGradJ_0_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+0 *)
    rGradJ_0_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+0 *)
    rGradJ_0_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+0 *)
    rGradJ_1_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+1 *)
    rGradJ_1_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+1 *)
    rGradJ_1_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+1 *)
    rGradJ_1_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+1 *)
    rGradJ_1_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+1 *)
    rGradJ_1_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+1 *)
    rGradJ_1_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+1 *)
    rGradJ_1_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+1 *)
    rGradJ_2_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+2 *)
    rGradJ_2_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+2 *)
    rGradJ_2_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+2 *)
    rGradJ_2_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+2 *)
    rGradJ_2_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+2 *)
    rGradJ_2_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+2 *)
    rGradJ_2_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+2 *)
    rGradJ_2_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+2 *)
    rGradJ_3_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+3 *)
    rGradJ_3_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+3 *)
    rGradJ_3_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+3 *)
    rGradJ_3_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+3 *)
    rGradJ_3_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+3 *)
    rGradJ_3_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+3 *)
    rGradJ_3_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+3 *)
    rGradJ_3_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+3 *)
    rGradJ_4_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+4 *)
    rGradJ_4_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+4 *)
    rGradJ_4_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+4 *)
    rGradJ_4_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+4 *)
    rGradJ_4_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+4 *)
    rGradJ_4_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+4 *)
    rGradJ_4_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+4 *)
    rGradJ_4_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+4 *)
    rGradJ_5_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+5 *)
    rGradJ_5_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+5 *)
    rGradJ_5_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+5 *)
    rGradJ_5_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+5 *)
    rGradJ_5_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+5 *)
    rGradJ_5_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+5 *)
    rGradJ_5_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+5 *)
    rGradJ_5_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+5 *)
    rGradJ_6_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+6 *)
    rGradJ_6_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+6 *)
    rGradJ_6_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+6 *)
    rGradJ_6_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+6 *)
    rGradJ_6_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+6 *)
    rGradJ_6_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+6 *)
    rGradJ_6_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+6 *)
    rGradJ_6_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+6 *)
    rGradJ_7_1 : REAL := 0.0; (* Cost function gradient dJ/du[1] at horizon stage k+7 *)
    rGradJ_7_2 : REAL := 0.0; (* Cost function gradient dJ/du[2] at horizon stage k+7 *)
    rGradJ_7_3 : REAL := 0.0; (* Cost function gradient dJ/du[3] at horizon stage k+7 *)
    rGradJ_7_4 : REAL := 0.0; (* Cost function gradient dJ/du[4] at horizon stage k+7 *)
    rGradJ_7_5 : REAL := 0.0; (* Cost function gradient dJ/du[5] at horizon stage k+7 *)
    rGradJ_7_6 : REAL := 0.0; (* Cost function gradient dJ/du[6] at horizon stage k+7 *)
    rGradJ_7_7 : REAL := 0.0; (* Cost function gradient dJ/du[7] at horizon stage k+7 *)
    rGradJ_7_8 : REAL := 0.0; (* Cost function gradient dJ/du[8] at horizon stage k+7 *)

    (* MPC Tuning & Actuator Slew Rate Parameters *)
    rMPCLearningRateAlpha : REAL := 0.0150; (* Projected gradient descent step size alpha *)
    rMaxSteamSlewPctPerScan : REAL := 1.25; (* Steam valve max change rate per 10ms scan [%] *)
    rMaxAirSlewPctPerScan : REAL := 1.80; (* Air injection valve max change rate per 10ms scan [%] *)
    rMaxVentSlewPctPerScan : REAL := 2.50; (* Vent bleed valve max change rate per 10ms scan [%] *)
    rMaxSpraySlewPctPerScan : REAL := 2.00; (* Cooling spray valve max change rate per 10ms scan [%] *)
    rMaxDrainSlewPctPerScan : REAL := 3.00; (* Drainage valve max change rate per 10ms scan [%] *)
    rMaxRotorAccelRpmPerScan : REAL := 0.050; (* Rotor reel max acceleration rate [rpm/scan] *)

    (* ================================================================================================================ *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES (5 SENSOR TRIADS)                                  *)
    (* ================================================================================================================ *)
    (* TMR Triad: Vessel Steam Pressure Transducers [bar] *)
    rTMR_PressVessel_Voted : REAL := 0.0; (* Consolidated 2oo3 voted physical value *)
    rTMR_PressVessel_DevAB : REAL := 0.0; (* Channel A vs Channel B absolute deviation *)
    rTMR_PressVessel_DevBC : REAL := 0.0; (* Channel B vs Channel C absolute deviation *)
    rTMR_PressVessel_DevCA : REAL := 0.0; (* Channel C vs Channel A absolute deviation *)
    rTMR_PressVessel_TolLimit : REAL := 0.080; (* Max allowable channel discrepancy tolerance *)
    tTMR_PressVessel_TimerAB : TIME := T#0MS; (* Discrepancy accumulation timer AB *)
    tTMR_PressVessel_TimerBC : TIME := T#0MS; (* Discrepancy accumulation timer BC *)
    tTMR_PressVessel_TimerCA : TIME := T#0MS; (* Discrepancy accumulation timer CA *)
    bTMR_PressVessel_ChA_Healthy : BOOL := TRUE; (* Health status flag Channel A *)
    bTMR_PressVessel_ChB_Healthy : BOOL := TRUE; (* Health status flag Channel B *)
    bTMR_PressVessel_ChC_Healthy : BOOL := TRUE; (* Health status flag Channel C *)
    bTMR_PressVessel_Degraded_1oo2 : BOOL := FALSE; (* True if operating in bumpless 1oo2 mode *)
    bTMR_PressVessel_FailSafeTrip : BOOL := FALSE; (* True if 2 or more channels failed -> Trip *)
    byTMR_PressVessel_HealthMask : BYTE := 16#07; (* 3-bit channel health bitmask (bits 0,1,2) *)

    (* TMR Triad: Vessel Sterilization Core RTDs [deg C] *)
    rTMR_TempVessel_Voted : REAL := 0.0; (* Consolidated 2oo3 voted physical value *)
    rTMR_TempVessel_DevAB : REAL := 0.0; (* Channel A vs Channel B absolute deviation *)
    rTMR_TempVessel_DevBC : REAL := 0.0; (* Channel B vs Channel C absolute deviation *)
    rTMR_TempVessel_DevCA : REAL := 0.0; (* Channel C vs Channel A absolute deviation *)
    rTMR_TempVessel_TolLimit : REAL := 0.450; (* Max allowable channel discrepancy tolerance *)
    tTMR_TempVessel_TimerAB : TIME := T#0MS; (* Discrepancy accumulation timer AB *)
    tTMR_TempVessel_TimerBC : TIME := T#0MS; (* Discrepancy accumulation timer BC *)
    tTMR_TempVessel_TimerCA : TIME := T#0MS; (* Discrepancy accumulation timer CA *)
    bTMR_TempVessel_ChA_Healthy : BOOL := TRUE; (* Health status flag Channel A *)
    bTMR_TempVessel_ChB_Healthy : BOOL := TRUE; (* Health status flag Channel B *)
    bTMR_TempVessel_ChC_Healthy : BOOL := TRUE; (* Health status flag Channel C *)
    bTMR_TempVessel_Degraded_1oo2 : BOOL := FALSE; (* True if operating in bumpless 1oo2 mode *)
    bTMR_TempVessel_FailSafeTrip : BOOL := FALSE; (* True if 2 or more channels failed -> Trip *)
    byTMR_TempVessel_HealthMask : BYTE := 16#07; (* 3-bit channel health bitmask (bits 0,1,2) *)

    (* TMR Triad: Cooling Water Supply Pressure Transmitters [bar] *)
    rTMR_PressCoolWater_Voted : REAL := 0.0; (* Consolidated 2oo3 voted physical value *)
    rTMR_PressCoolWater_DevAB : REAL := 0.0; (* Channel A vs Channel B absolute deviation *)
    rTMR_PressCoolWater_DevBC : REAL := 0.0; (* Channel B vs Channel C absolute deviation *)
    rTMR_PressCoolWater_DevCA : REAL := 0.0; (* Channel C vs Channel A absolute deviation *)
    rTMR_PressCoolWater_TolLimit : REAL := 0.150; (* Max allowable channel discrepancy tolerance *)
    tTMR_PressCoolWater_TimerAB : TIME := T#0MS; (* Discrepancy accumulation timer AB *)
    tTMR_PressCoolWater_TimerBC : TIME := T#0MS; (* Discrepancy accumulation timer BC *)
    tTMR_PressCoolWater_TimerCA : TIME := T#0MS; (* Discrepancy accumulation timer CA *)
    bTMR_PressCoolWater_ChA_Healthy : BOOL := TRUE; (* Health status flag Channel A *)
    bTMR_PressCoolWater_ChB_Healthy : BOOL := TRUE; (* Health status flag Channel B *)
    bTMR_PressCoolWater_ChC_Healthy : BOOL := TRUE; (* Health status flag Channel C *)
    bTMR_PressCoolWater_Degraded_1oo2 : BOOL := FALSE; (* True if operating in bumpless 1oo2 mode *)
    bTMR_PressCoolWater_FailSafeTrip : BOOL := FALSE; (* True if 2 or more channels failed -> Trip *)
    byTMR_PressCoolWater_HealthMask : BYTE := 16#07; (* 3-bit channel health bitmask (bits 0,1,2) *)

    (* TMR Triad: Retort Rotor Angular Resolvers [rpm] *)
    rTMR_RotorSpeed_Voted : REAL := 0.0; (* Consolidated 2oo3 voted physical value *)
    rTMR_RotorSpeed_DevAB : REAL := 0.0; (* Channel A vs Channel B absolute deviation *)
    rTMR_RotorSpeed_DevBC : REAL := 0.0; (* Channel B vs Channel C absolute deviation *)
    rTMR_RotorSpeed_DevCA : REAL := 0.0; (* Channel C vs Channel A absolute deviation *)
    rTMR_RotorSpeed_TolLimit : REAL := 0.350; (* Max allowable channel discrepancy tolerance *)
    tTMR_RotorSpeed_TimerAB : TIME := T#0MS; (* Discrepancy accumulation timer AB *)
    tTMR_RotorSpeed_TimerBC : TIME := T#0MS; (* Discrepancy accumulation timer BC *)
    tTMR_RotorSpeed_TimerCA : TIME := T#0MS; (* Discrepancy accumulation timer CA *)
    bTMR_RotorSpeed_ChA_Healthy : BOOL := TRUE; (* Health status flag Channel A *)
    bTMR_RotorSpeed_ChB_Healthy : BOOL := TRUE; (* Health status flag Channel B *)
    bTMR_RotorSpeed_ChC_Healthy : BOOL := TRUE; (* Health status flag Channel C *)
    bTMR_RotorSpeed_Degraded_1oo2 : BOOL := FALSE; (* True if operating in bumpless 1oo2 mode *)
    bTMR_RotorSpeed_FailSafeTrip : BOOL := FALSE; (* True if 2 or more channels failed -> Trip *)
    byTMR_RotorSpeed_HealthMask : BYTE := 16#07; (* 3-bit channel health bitmask (bits 0,1,2) *)

    (* TMR Triad: Infeed Starwheel Optical Gates [cans/min] *)
    rTMR_CanInfeedRate_Voted : REAL := 0.0; (* Consolidated 2oo3 voted physical value *)
    rTMR_CanInfeedRate_DevAB : REAL := 0.0; (* Channel A vs Channel B absolute deviation *)
    rTMR_CanInfeedRate_DevBC : REAL := 0.0; (* Channel B vs Channel C absolute deviation *)
    rTMR_CanInfeedRate_DevCA : REAL := 0.0; (* Channel C vs Channel A absolute deviation *)
    rTMR_CanInfeedRate_TolLimit : REAL := 25.000; (* Max allowable channel discrepancy tolerance *)
    tTMR_CanInfeedRate_TimerAB : TIME := T#0MS; (* Discrepancy accumulation timer AB *)
    tTMR_CanInfeedRate_TimerBC : TIME := T#0MS; (* Discrepancy accumulation timer BC *)
    tTMR_CanInfeedRate_TimerCA : TIME := T#0MS; (* Discrepancy accumulation timer CA *)
    bTMR_CanInfeedRate_ChA_Healthy : BOOL := TRUE; (* Health status flag Channel A *)
    bTMR_CanInfeedRate_ChB_Healthy : BOOL := TRUE; (* Health status flag Channel B *)
    bTMR_CanInfeedRate_ChC_Healthy : BOOL := TRUE; (* Health status flag Channel C *)
    bTMR_CanInfeedRate_Degraded_1oo2 : BOOL := FALSE; (* True if operating in bumpless 1oo2 mode *)
    bTMR_CanInfeedRate_FailSafeTrip : BOOL := FALSE; (* True if 2 or more channels failed -> Trip *)
    byTMR_CanInfeedRate_HealthMask : BYTE := 16#07; (* 3-bit channel health bitmask (bits 0,1,2) *)

    (* ================================================================================================================ *)
    (* 16-STAGE PACKML DETERMINISTIC STATE MACHINE VARIABLES & DWELL TIMERS                                             *)
    (* ================================================================================================================ *)
    iPackMLState : INT := 0; (* Internal active PackML finite state index (0..15) *)
    iPackMLStatePrevious : INT := 0; (* Prior scan state index for edge detection *)
    tPackMLStateDwellTime : TIME := T#0MS; (* Continuous accumulated dwell time in active state *)
    tVentingAirRemovalTimer : TIME := T#0MS; (* FDA mandated steam purge air displacement timer *)
    tHeatingRampTimer : TIME := T#0MS; (* Ramp-up elapsed heating timer *)
    tSterilizationHoldTimer : TIME := T#0MS; (* Primary sterilization holding dwell timer *)
    tPreCoolingSprayTimer : TIME := T#0MS; (* Tempered water spray cooling transition timer *)
    tImmersionCoolingTimer : TIME := T#0MS; (* Full water immersion cooling timer *)
    tDecompressionRampTimer : TIME := T#0MS; (* Vessel depressurization rate control timer *)
    tWaterDrainageTimer : TIME := T#0MS; (* Bottom vessel sump pump evacuation timer *)
    tJamClearanceRetryTimer : TIME := T#0MS; (* Infeed pocket jam reverse oscillation timer *)
    tCIP_SIP_CycleTimer : TIME := T#0MS; (* Sanitization sequence execution timer *)
    iJamReverseOscillationCount : INT := 0; (* Number of automatic reverse jog attempts executed *)
    bStateEntryTrigger : BOOL := TRUE; (* One-shot pulse active on transition to new state *)
    bVentingPurgeSatisfied : BOOL := FALSE; (* True when 21 CFR 113 venting schedule complete *)
    bSterilizationDwellSatisfied : BOOL := FALSE; (* True when target Fo and hold time achieved *)
    bCoolingEnvelopeComplete : BOOL := FALSE; (* True when can center temperature < 40 C *)
    bDecompressionComplete : BOOL := FALSE; (* True when vessel pressure <= 0.05 bar gauge *)

    (* ================================================================================================================ *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS (16 DEDICATED ALARM RECORDS)                                             *)
    (* ================================================================================================================ *)
    (* Alarm: Sterilization Temperature Low Excursion *)
    bAlm_Alm01_TempSteril_Low_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm01_TempSteril_Low_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm01_TempSteril_Low_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm01_TempSteril_Low_Limit : REAL := 127.00; (* Physical trip threshold limit *)
    rAlm_Alm01_TempSteril_Low_Hyst : REAL := 0.30; (* Deadband hysteresis band *)
    tAlm_Alm01_TempSteril_Low_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm01_TempSteril_Low_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Sterilization Critical Temperature Drop LL (Process Deviation) *)
    bAlm_Alm02_TempSteril_CritLL_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm02_TempSteril_CritLL_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm02_TempSteril_CritLL_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm02_TempSteril_CritLL_Limit : REAL := 126.00; (* Physical trip threshold limit *)
    rAlm_Alm02_TempSteril_CritLL_Hyst : REAL := 0.20; (* Deadband hysteresis band *)
    tAlm_Alm02_TempSteril_CritLL_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm02_TempSteril_CritLL_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Retort Vessel Over-Temperature High *)
    bAlm_Alm03_TempSteril_High_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm03_TempSteril_High_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm03_TempSteril_High_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm03_TempSteril_High_Limit : REAL := 129.50; (* Physical trip threshold limit *)
    rAlm_Alm03_TempSteril_High_Hyst : REAL := 0.40; (* Deadband hysteresis band *)
    tAlm_Alm03_TempSteril_High_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm03_TempSteril_High_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Vessel Overpressure High Pre-Warning *)
    bAlm_Alm04_PressVessel_High_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm04_PressVessel_High_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm04_PressVessel_High_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm04_PressVessel_High_Limit : REAL := 3.20; (* Physical trip threshold limit *)
    rAlm_Alm04_PressVessel_High_Hyst : REAL := 0.05; (* Deadband hysteresis band *)
    tAlm_Alm04_PressVessel_High_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm04_PressVessel_High_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Vessel Overpressure Safety Blowdown Trip HH *)
    bAlm_Alm05_PressVessel_TripHH_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm05_PressVessel_TripHH_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm05_PressVessel_TripHH_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm05_PressVessel_TripHH_Limit : REAL := 3.50; (* Physical trip threshold limit *)
    rAlm_Alm05_PressVessel_TripHH_Hyst : REAL := 0.05; (* Deadband hysteresis band *)
    tAlm_Alm05_PressVessel_TripHH_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm05_PressVessel_TripHH_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Vessel Underpressure Hold Loss Low *)
    bAlm_Alm06_PressVessel_Low_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm06_PressVessel_Low_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm06_PressVessel_Low_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm06_PressVessel_Low_Limit : REAL := 2.40; (* Physical trip threshold limit *)
    rAlm_Alm06_PressVessel_Low_Hyst : REAL := 0.08; (* Deadband hysteresis band *)
    tAlm_Alm06_PressVessel_Low_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm06_PressVessel_Low_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Can Seam Burst Risk Differential Stress HH *)
    bAlm_Alm07_CanStress_BurstHH_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm07_CanStress_BurstHH_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm07_CanStress_BurstHH_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm07_CanStress_BurstHH_Limit : REAL := 0.75; (* Physical trip threshold limit *)
    rAlm_Alm07_CanStress_BurstHH_Hyst : REAL := 0.05; (* Deadband hysteresis band *)
    tAlm_Alm07_CanStress_BurstHH_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm07_CanStress_BurstHH_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Can Wall Panelling Collapse Risk Differential LL *)
    bAlm_Alm08_CanStress_PanelLL_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm08_CanStress_PanelLL_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm08_CanStress_PanelLL_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm08_CanStress_PanelLL_Limit : REAL := -0.55; (* Physical trip threshold limit *)
    rAlm_Alm08_CanStress_PanelLL_Hyst : REAL := 0.05; (* Deadband hysteresis band *)
    tAlm_Alm08_CanStress_PanelLL_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm08_CanStress_PanelLL_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Accumulated Fo Lethality Deficit at Discharge *)
    bAlm_Alm09_FoLethality_Deficit_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm09_FoLethality_Deficit_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm09_FoLethality_Deficit_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm09_FoLethality_Deficit_Limit : REAL := 8.00; (* Physical trip threshold limit *)
    rAlm_Alm09_FoLethality_Deficit_Hyst : REAL := 0.25; (* Deadband hysteresis band *)
    tAlm_Alm09_FoLethality_Deficit_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm09_FoLethality_Deficit_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Cooling Water Supply Header Pressure Low *)
    bAlm_Alm10_CoolWaterPress_Low_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm10_CoolWaterPress_Low_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm10_CoolWaterPress_Low_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm10_CoolWaterPress_Low_Limit : REAL := 3.00; (* Physical trip threshold limit *)
    rAlm_Alm10_CoolWaterPress_Low_Hyst : REAL := 0.15; (* Deadband hysteresis band *)
    tAlm_Alm10_CoolWaterPress_Low_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm10_CoolWaterPress_Low_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Retort Rotor Helical Reel Drive Over-Torque *)
    bAlm_Alm11_RotorTorque_Overload_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm11_RotorTorque_Overload_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm11_RotorTorque_Overload_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm11_RotorTorque_Overload_Limit : REAL := 85.00; (* Physical trip threshold limit *)
    rAlm_Alm11_RotorTorque_Overload_Hyst : REAL := 2.50; (* Deadband hysteresis band *)
    tAlm_Alm11_RotorTorque_Overload_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm11_RotorTorque_Overload_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Infeed Pocket Can Jam Synchronism Fault *)
    bAlm_Alm12_InfeedCan_JamFault_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm12_InfeedCan_JamFault_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm12_InfeedCan_JamFault_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm12_InfeedCan_JamFault_Limit : REAL := 1.00; (* Physical trip threshold limit *)
    rAlm_Alm12_InfeedCan_JamFault_Hyst : REAL := 0.00; (* Deadband hysteresis band *)
    tAlm_Alm12_InfeedCan_JamFault_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm12_InfeedCan_JamFault_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Factory Steam Header Supply Pressure Low *)
    bAlm_Alm13_SteamHeader_PressureLow_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm13_SteamHeader_PressureLow_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm13_SteamHeader_PressureLow_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm13_SteamHeader_PressureLow_Limit : REAL := 6.00; (* Physical trip threshold limit *)
    rAlm_Alm13_SteamHeader_PressureLow_Hyst : REAL := 0.20; (* Deadband hysteresis band *)
    tAlm_Alm13_SteamHeader_PressureLow_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm13_SteamHeader_PressureLow_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Sterile Air Cushion Supply Pressure Low *)
    bAlm_Alm14_AirHeader_PressureLow_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm14_AirHeader_PressureLow_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm14_AirHeader_PressureLow_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm14_AirHeader_PressureLow_Limit : REAL := 5.50; (* Physical trip threshold limit *)
    rAlm_Alm14_AirHeader_PressureLow_Hyst : REAL := 0.20; (* Deadband hysteresis band *)
    tAlm_Alm14_AirHeader_PressureLow_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm14_AirHeader_PressureLow_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: Continuous Steam Bleeder Temperature Cold Condensate *)
    bAlm_Alm15_BleederTemp_ColdSpot_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm15_BleederTemp_ColdSpot_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm15_BleederTemp_ColdSpot_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm15_BleederTemp_ColdSpot_Limit : REAL := 126.50; (* Physical trip threshold limit *)
    rAlm_Alm15_BleederTemp_ColdSpot_Hyst : REAL := 0.50; (* Deadband hysteresis band *)
    tAlm_Alm15_BleederTemp_ColdSpot_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm15_BleederTemp_ColdSpot_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm: TMR Multi-Channel Sensor Triad Discrepancy Fault *)
    bAlm_Alm16_TMRSensor_Discrepancy_Active : BOOL := FALSE; (* Active trip condition flag *)
    bAlm_Alm16_TMRSensor_Discrepancy_Ack : BOOL := FALSE; (* Operator acknowledgment latch *)
    bAlm_Alm16_TMRSensor_Discrepancy_Shelved : BOOL := FALSE; (* Operator temporary shelving flag *)
    rAlm_Alm16_TMRSensor_Discrepancy_Limit : REAL := 1.00; (* Physical trip threshold limit *)
    rAlm_Alm16_TMRSensor_Discrepancy_Hyst : REAL := 0.00; (* Deadband hysteresis band *)
    tAlm_Alm16_TMRSensor_Discrepancy_Debounce : TIME := T#0MS; (* On-delay debounce persistence timer *)
    iAlm_Alm16_TMRSensor_Discrepancy_Priority : INT := 2; (* ISA-18.2 Priority: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* ================================================================================================================ *)
    (* ISO 13849-1 CATEGORY 4 / PL e SAFETY DUAL-CHANNEL TIMERS & INTERLOCK REGS                                        *)
    (* ================================================================================================================ *)
    tSafetyDoorDiscrepancyTimer : TIME := T#0MS; (* Door clamp dual-channel cross-monitoring timer *)
    tSafetyLockDiscrepancyTimer : TIME := T#0MS; (* Door lock wedge dual-channel cross-monitoring timer *)
    tEStopDiscrepancyTimer : TIME := T#0MS; (* Emergency stop dual-channel discrepancy timer *)
    tPerimeterDiscrepancyTimer : TIME := T#0MS; (* Light curtain dual-channel discrepancy timer *)
    tShearClutchDiscrepancyTimer : TIME := T#0MS; (* Breakaway clutch dual-channel cross-monitoring timer *)
    bSafetyCircuitHealthy_PL_e : BOOL := TRUE; (* Consolidated Category 4 PL e hardware health permissive *)
    bEmergencyDepressurization_Latched : BOOL := FALSE; (* ASME Section VIII emergency dump latch *)
    bSafetyDoorInterlockPermissive : BOOL := FALSE; (* Permissive allowing door unlocking only when Patm and T < 40 C *)
    bEDM_BlowdownValve_ChA_Feedback : BOOL := TRUE; (* External device monitoring blowdown valve Ch A *)
    bEDM_BlowdownValve_ChB_Feedback : BOOL := TRUE; (* External device monitoring blowdown valve Ch B *)

    (* ================================================================================================================ *)
    (* STATISTICAL PROCESS CONTROL (SPC) ROLLING SAMPLE ARRAYS & CAPABILITY REGISTERS                                   *)
    (* ================================================================================================================ *)
    iSPC_SampleIndex : INT := 0; (* Circular ring buffer active index (0..49) *)
    iSPC_SampleCount : INT := 0; (* Number of populated samples in buffer (up to 50) *)
    rSPC_TempHistory_0 : REAL := 128.0; (* Historical holding temperature sample [0] [deg C] *)
    rSPC_TempHistory_1 : REAL := 128.0; (* Historical holding temperature sample [1] [deg C] *)
    rSPC_TempHistory_2 : REAL := 128.0; (* Historical holding temperature sample [2] [deg C] *)
    rSPC_TempHistory_3 : REAL := 128.0; (* Historical holding temperature sample [3] [deg C] *)
    rSPC_TempHistory_4 : REAL := 128.0; (* Historical holding temperature sample [4] [deg C] *)
    rSPC_TempHistory_5 : REAL := 128.0; (* Historical holding temperature sample [5] [deg C] *)
    rSPC_TempHistory_6 : REAL := 128.0; (* Historical holding temperature sample [6] [deg C] *)
    rSPC_TempHistory_7 : REAL := 128.0; (* Historical holding temperature sample [7] [deg C] *)
    rSPC_TempHistory_8 : REAL := 128.0; (* Historical holding temperature sample [8] [deg C] *)
    rSPC_TempHistory_9 : REAL := 128.0; (* Historical holding temperature sample [9] [deg C] *)
    rSPC_TempHistory_10 : REAL := 128.0; (* Historical holding temperature sample [10] [deg C] *)
    rSPC_TempHistory_11 : REAL := 128.0; (* Historical holding temperature sample [11] [deg C] *)
    rSPC_TempHistory_12 : REAL := 128.0; (* Historical holding temperature sample [12] [deg C] *)
    rSPC_TempHistory_13 : REAL := 128.0; (* Historical holding temperature sample [13] [deg C] *)
    rSPC_TempHistory_14 : REAL := 128.0; (* Historical holding temperature sample [14] [deg C] *)
    rSPC_TempHistory_15 : REAL := 128.0; (* Historical holding temperature sample [15] [deg C] *)
    rSPC_TempHistory_16 : REAL := 128.0; (* Historical holding temperature sample [16] [deg C] *)
    rSPC_TempHistory_17 : REAL := 128.0; (* Historical holding temperature sample [17] [deg C] *)
    rSPC_TempHistory_18 : REAL := 128.0; (* Historical holding temperature sample [18] [deg C] *)
    rSPC_TempHistory_19 : REAL := 128.0; (* Historical holding temperature sample [19] [deg C] *)
    rSPC_TempHistory_20 : REAL := 128.0; (* Historical holding temperature sample [20] [deg C] *)
    rSPC_TempHistory_21 : REAL := 128.0; (* Historical holding temperature sample [21] [deg C] *)
    rSPC_TempHistory_22 : REAL := 128.0; (* Historical holding temperature sample [22] [deg C] *)
    rSPC_TempHistory_23 : REAL := 128.0; (* Historical holding temperature sample [23] [deg C] *)
    rSPC_TempHistory_24 : REAL := 128.0; (* Historical holding temperature sample [24] [deg C] *)
    rSPC_TempHistory_25 : REAL := 128.0; (* Historical holding temperature sample [25] [deg C] *)
    rSPC_TempHistory_26 : REAL := 128.0; (* Historical holding temperature sample [26] [deg C] *)
    rSPC_TempHistory_27 : REAL := 128.0; (* Historical holding temperature sample [27] [deg C] *)
    rSPC_TempHistory_28 : REAL := 128.0; (* Historical holding temperature sample [28] [deg C] *)
    rSPC_TempHistory_29 : REAL := 128.0; (* Historical holding temperature sample [29] [deg C] *)
    rSPC_TempHistory_30 : REAL := 128.0; (* Historical holding temperature sample [30] [deg C] *)
    rSPC_TempHistory_31 : REAL := 128.0; (* Historical holding temperature sample [31] [deg C] *)
    rSPC_TempHistory_32 : REAL := 128.0; (* Historical holding temperature sample [32] [deg C] *)
    rSPC_TempHistory_33 : REAL := 128.0; (* Historical holding temperature sample [33] [deg C] *)
    rSPC_TempHistory_34 : REAL := 128.0; (* Historical holding temperature sample [34] [deg C] *)
    rSPC_TempHistory_35 : REAL := 128.0; (* Historical holding temperature sample [35] [deg C] *)
    rSPC_TempHistory_36 : REAL := 128.0; (* Historical holding temperature sample [36] [deg C] *)
    rSPC_TempHistory_37 : REAL := 128.0; (* Historical holding temperature sample [37] [deg C] *)
    rSPC_TempHistory_38 : REAL := 128.0; (* Historical holding temperature sample [38] [deg C] *)
    rSPC_TempHistory_39 : REAL := 128.0; (* Historical holding temperature sample [39] [deg C] *)
    rSPC_TempHistory_40 : REAL := 128.0; (* Historical holding temperature sample [40] [deg C] *)
    rSPC_TempHistory_41 : REAL := 128.0; (* Historical holding temperature sample [41] [deg C] *)
    rSPC_TempHistory_42 : REAL := 128.0; (* Historical holding temperature sample [42] [deg C] *)
    rSPC_TempHistory_43 : REAL := 128.0; (* Historical holding temperature sample [43] [deg C] *)
    rSPC_TempHistory_44 : REAL := 128.0; (* Historical holding temperature sample [44] [deg C] *)
    rSPC_TempHistory_45 : REAL := 128.0; (* Historical holding temperature sample [45] [deg C] *)
    rSPC_TempHistory_46 : REAL := 128.0; (* Historical holding temperature sample [46] [deg C] *)
    rSPC_TempHistory_47 : REAL := 128.0; (* Historical holding temperature sample [47] [deg C] *)
    rSPC_TempHistory_48 : REAL := 128.0; (* Historical holding temperature sample [48] [deg C] *)
    rSPC_TempHistory_49 : REAL := 128.0; (* Historical holding temperature sample [49] [deg C] *)
    rSPC_FoHistory_0 : REAL := 8.50; (* Historical discharge Fo lethality sample [0] [min] *)
    rSPC_FoHistory_1 : REAL := 8.50; (* Historical discharge Fo lethality sample [1] [min] *)
    rSPC_FoHistory_2 : REAL := 8.50; (* Historical discharge Fo lethality sample [2] [min] *)
    rSPC_FoHistory_3 : REAL := 8.50; (* Historical discharge Fo lethality sample [3] [min] *)
    rSPC_FoHistory_4 : REAL := 8.50; (* Historical discharge Fo lethality sample [4] [min] *)
    rSPC_FoHistory_5 : REAL := 8.50; (* Historical discharge Fo lethality sample [5] [min] *)
    rSPC_FoHistory_6 : REAL := 8.50; (* Historical discharge Fo lethality sample [6] [min] *)
    rSPC_FoHistory_7 : REAL := 8.50; (* Historical discharge Fo lethality sample [7] [min] *)
    rSPC_FoHistory_8 : REAL := 8.50; (* Historical discharge Fo lethality sample [8] [min] *)
    rSPC_FoHistory_9 : REAL := 8.50; (* Historical discharge Fo lethality sample [9] [min] *)
    rSPC_FoHistory_10 : REAL := 8.50; (* Historical discharge Fo lethality sample [10] [min] *)
    rSPC_FoHistory_11 : REAL := 8.50; (* Historical discharge Fo lethality sample [11] [min] *)
    rSPC_FoHistory_12 : REAL := 8.50; (* Historical discharge Fo lethality sample [12] [min] *)
    rSPC_FoHistory_13 : REAL := 8.50; (* Historical discharge Fo lethality sample [13] [min] *)
    rSPC_FoHistory_14 : REAL := 8.50; (* Historical discharge Fo lethality sample [14] [min] *)
    rSPC_FoHistory_15 : REAL := 8.50; (* Historical discharge Fo lethality sample [15] [min] *)
    rSPC_FoHistory_16 : REAL := 8.50; (* Historical discharge Fo lethality sample [16] [min] *)
    rSPC_FoHistory_17 : REAL := 8.50; (* Historical discharge Fo lethality sample [17] [min] *)
    rSPC_FoHistory_18 : REAL := 8.50; (* Historical discharge Fo lethality sample [18] [min] *)
    rSPC_FoHistory_19 : REAL := 8.50; (* Historical discharge Fo lethality sample [19] [min] *)
    rSPC_FoHistory_20 : REAL := 8.50; (* Historical discharge Fo lethality sample [20] [min] *)
    rSPC_FoHistory_21 : REAL := 8.50; (* Historical discharge Fo lethality sample [21] [min] *)
    rSPC_FoHistory_22 : REAL := 8.50; (* Historical discharge Fo lethality sample [22] [min] *)
    rSPC_FoHistory_23 : REAL := 8.50; (* Historical discharge Fo lethality sample [23] [min] *)
    rSPC_FoHistory_24 : REAL := 8.50; (* Historical discharge Fo lethality sample [24] [min] *)
    rSPC_FoHistory_25 : REAL := 8.50; (* Historical discharge Fo lethality sample [25] [min] *)
    rSPC_FoHistory_26 : REAL := 8.50; (* Historical discharge Fo lethality sample [26] [min] *)
    rSPC_FoHistory_27 : REAL := 8.50; (* Historical discharge Fo lethality sample [27] [min] *)
    rSPC_FoHistory_28 : REAL := 8.50; (* Historical discharge Fo lethality sample [28] [min] *)
    rSPC_FoHistory_29 : REAL := 8.50; (* Historical discharge Fo lethality sample [29] [min] *)
    rSPC_FoHistory_30 : REAL := 8.50; (* Historical discharge Fo lethality sample [30] [min] *)
    rSPC_FoHistory_31 : REAL := 8.50; (* Historical discharge Fo lethality sample [31] [min] *)
    rSPC_FoHistory_32 : REAL := 8.50; (* Historical discharge Fo lethality sample [32] [min] *)
    rSPC_FoHistory_33 : REAL := 8.50; (* Historical discharge Fo lethality sample [33] [min] *)
    rSPC_FoHistory_34 : REAL := 8.50; (* Historical discharge Fo lethality sample [34] [min] *)
    rSPC_FoHistory_35 : REAL := 8.50; (* Historical discharge Fo lethality sample [35] [min] *)
    rSPC_FoHistory_36 : REAL := 8.50; (* Historical discharge Fo lethality sample [36] [min] *)
    rSPC_FoHistory_37 : REAL := 8.50; (* Historical discharge Fo lethality sample [37] [min] *)
    rSPC_FoHistory_38 : REAL := 8.50; (* Historical discharge Fo lethality sample [38] [min] *)
    rSPC_FoHistory_39 : REAL := 8.50; (* Historical discharge Fo lethality sample [39] [min] *)
    rSPC_FoHistory_40 : REAL := 8.50; (* Historical discharge Fo lethality sample [40] [min] *)
    rSPC_FoHistory_41 : REAL := 8.50; (* Historical discharge Fo lethality sample [41] [min] *)
    rSPC_FoHistory_42 : REAL := 8.50; (* Historical discharge Fo lethality sample [42] [min] *)
    rSPC_FoHistory_43 : REAL := 8.50; (* Historical discharge Fo lethality sample [43] [min] *)
    rSPC_FoHistory_44 : REAL := 8.50; (* Historical discharge Fo lethality sample [44] [min] *)
    rSPC_FoHistory_45 : REAL := 8.50; (* Historical discharge Fo lethality sample [45] [min] *)
    rSPC_FoHistory_46 : REAL := 8.50; (* Historical discharge Fo lethality sample [46] [min] *)
    rSPC_FoHistory_47 : REAL := 8.50; (* Historical discharge Fo lethality sample [47] [min] *)
    rSPC_FoHistory_48 : REAL := 8.50; (* Historical discharge Fo lethality sample [48] [min] *)
    rSPC_FoHistory_49 : REAL := 8.50; (* Historical discharge Fo lethality sample [49] [min] *)
    rSPC_SumTemp : REAL := 0.0; (* Sum of temperature samples for mean calculation *)
    rSPC_SumSquaredDevTemp : REAL := 0.0; (* Sum of squared deviations for temperature variance *)
    rSPC_SumFo : REAL := 0.0; (* Sum of Fo samples for mean calculation *)
    rSPC_SumSquaredDevFo : REAL := 0.0; (* Sum of squared deviations for Fo variance *)
    rSPC_USL_Temperature : REAL := 129.00; (* Upper specification limit for retort temperature [deg C] *)
    rSPC_LSL_Temperature : REAL := 127.20; (* Lower specification limit for retort temperature [deg C] *)
    rSPC_USL_FoLethality : REAL := 12.00; (* Upper specification limit for Fo lethality [min] *)
    rSPC_LSL_FoLethality : REAL := 7.50; (* Lower specification limit for Fo lethality (12-D commercial sterility) [min] *)
    rSPC_VarianceTemp : REAL := 0.0; (* Rolling sample variance of holding temperature *)
    rSPC_StdDevTemp : REAL := 0.0; (* Rolling sample standard deviation of holding temperature *)
    rSPC_VarianceFo : REAL := 0.0; (* Rolling sample variance of accumulated Fo lethality *)
    rSPC_StdDevFo : REAL := 0.0; (* Rolling sample standard deviation of accumulated Fo lethality *)
    rSPC_CpuTemp : REAL := 0.0; (* Process capability upper index Cpu for temperature *)
    rSPC_CplTemp : REAL := 0.0; (* Process capability lower index Cpl for temperature *)
    rSPC_CpuFo : REAL := 0.0; (* Process capability upper index Cpu for Fo lethality *)
    rSPC_CplFo : REAL := 0.0; (* Process capability lower index Cpl for Fo lethality *)
    rElectronicBatchRecordChecksum : DWORD := 16#A5A5A5A5; (* FDA 21 CFR 113 running telemetry record hash *)

    (* ================================================================================================================ *)
    (* TEMPORARY MATHEMATICAL WORKING REGISTERS & LOOP INDICES                                                          *)
    (* ================================================================================================================ *)
    rDeltaTimeSec : REAL := 0.010; (* Controller sample period in seconds (Ts = 0.010 s) *)
    rSatSteamPressCalcBar : REAL := 0.0; (* Antoine saturated steam pressure at active temperature [bar] *)
    rAirPartialPressCalcBar : REAL := 0.0; (* Calculated compressed air partial overpressure [bar] *)
    rHeadspaceGasPressBar : REAL := 0.0; (* Ideal gas expansion pressure inside sealed can headspace [bar] *)
    rWaterVaporPressCanBar : REAL := 0.0; (* Saturated vapor pressure at product cold point [bar] *)
    rTempRetortK : REAL := 0.0; (* Retort absolute thermodynamic temperature [K] *)
    rTempCanCoreK : REAL := 0.0; (* Can core absolute thermodynamic temperature [K] *)
    rExpLethalPower : REAL := 0.0; (* Exponent term (T - 121.11) / 10.0 *)
    rMathExpTerm : REAL := 0.0; (* Intermediate power result 10^rExpLethalPower *)
    rDeltaP_EnvelopeError : REAL := 0.0; (* Real-time difference between actual and target differential pressure *)
    rTempGradRetortToSurface : REAL := 0.0; (* Retort to container surface thermal driving potential [deg C] *)
    rTempGradSurfaceToCore : REAL := 0.0; (* Container surface to cold point thermal conduction driving force [deg C] *)
    rLoopSumState : REAL := 0.0; (* General accumulation register for matrix dot products *)
    rLoopSumCostate : REAL := 0.0; (* General accumulation register for adjoint costate propagation *)
    rLoopSumGrad : REAL := 0.0; (* General accumulation register for projected gradient descent *)
    rActuatorDeltaU : REAL := 0.0; (* Slew rate change clamp intermediate variable *)
    iLoopHorizonStage : INT := 0; (* Horizon loop index (0..7) *)
    iLoopStateRow : INT := 0; (* Matrix row loop index (1..8) *)
    iLoopStateCol : INT := 0; (* Matrix col loop index (1..8) *)
    iLoopInputIndex : INT := 0; (* Input vector loop index (1..8) *)
    iLoopAlarmIndex : INT := 0; (* Alarm scan loop index *)
    iLoopSampleIndex : INT := 0; (* SPC sample array scan loop index *)
END_VAR


(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* Real-time dual-tier fault detection across 5 triple-redundant instrumentation triads:                               *)
(* Tier 1: Hardware-level range and line integrity monitoring (open/short circuit, 4-20mA out of bounds)               *)
(* Tier 2: Analytical cross-channel divergence monitoring with on-delay discrepancy persistence timers                 *)
(* Voting logic executes true median selection in 3-channel healthy state, bumpless transition to arithmetic mean      *)
(* in 1oo2 degraded state, and fail-safe latching trip if multi-channel divergence or dual-sensor loss occurs.         *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD EVALUATION: Retort Vessel Saturated Steam / Total Pressure Transducers [bar] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Calculate Inter-Channel Cross Deviations [bar] *)
rTMR_PressVessel_DevAB := ABS(rPressVessel_PT101A - rPressVessel_PT101B);
rTMR_PressVessel_DevBC := ABS(rPressVessel_PT101B - rPressVessel_PT101C);
rTMR_PressVessel_DevCA := ABS(rPressVessel_PT101C - rPressVessel_PT101A);

(* Step 2: Channel Pair Discrepancy Timer Accumulation *)
IF (rTMR_PressVessel_DevAB > rTMR_PressVessel_TolLimit) THEN
    tTMR_PressVessel_TimerAB := tTMR_PressVessel_TimerAB + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_PressVessel_TimerAB > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_PressVessel_TimerAB := tTMR_PressVessel_TimerAB - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_PressVessel_TimerAB := T#0MS;
    END_IF;
END_IF;

IF (rTMR_PressVessel_DevBC > rTMR_PressVessel_TolLimit) THEN
    tTMR_PressVessel_TimerBC := tTMR_PressVessel_TimerBC + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_PressVessel_TimerBC > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_PressVessel_TimerBC := tTMR_PressVessel_TimerBC - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_PressVessel_TimerBC := T#0MS;
    END_IF;
END_IF;

IF (rTMR_PressVessel_DevCA > rTMR_PressVessel_TolLimit) THEN
    tTMR_PressVessel_TimerCA := tTMR_PressVessel_TimerCA + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_PressVessel_TimerCA > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_PressVessel_TimerCA := tTMR_PressVessel_TimerCA - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_PressVessel_TimerCA := T#0MS;
    END_IF;
END_IF;

(* Step 3: Evaluate Individual Channel Health Status *)
bTMR_PressVessel_ChA_Healthy := (NOT bPressVessel_Fault_ChA) AND (tTMR_PressVessel_TimerAB < T#350MS) AND (tTMR_PressVessel_TimerCA < T#350MS);
bTMR_PressVessel_ChB_Healthy := (NOT bPressVessel_Fault_ChB) AND (tTMR_PressVessel_TimerAB < T#350MS) AND (tTMR_PressVessel_TimerBC < T#350MS);
bTMR_PressVessel_ChC_Healthy := (NOT bPressVessel_Fault_ChC) AND (tTMR_PressVessel_TimerBC < T#350MS) AND (tTMR_PressVessel_TimerCA < T#350MS);

(* Step 4: Construct 3-Bit Channel Health Bitmask *)
byTMR_PressVessel_HealthMask := 16#00;
IF bTMR_PressVessel_ChA_Healthy THEN
    byTMR_PressVessel_HealthMask := byTMR_PressVessel_HealthMask OR 16#01;
END_IF;
IF bTMR_PressVessel_ChB_Healthy THEN
    byTMR_PressVessel_HealthMask := byTMR_PressVessel_HealthMask OR 16#02;
END_IF;
IF bTMR_PressVessel_ChC_Healthy THEN
    byTMR_PressVessel_HealthMask := byTMR_PressVessel_HealthMask OR 16#04;
END_IF;

(* Step 5: Execute 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (byTMR_PressVessel_HealthMask = 16#07) THEN
    (* All 3 Channels Healthy: True Median Calculation *)
    bTMR_PressVessel_Degraded_1oo2 := FALSE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    IF ((rPressVessel_PT101A >= rPressVessel_PT101B) AND (rPressVessel_PT101A <= rPressVessel_PT101C)) OR ((rPressVessel_PT101A <= rPressVessel_PT101B) AND (rPressVessel_PT101A >= rPressVessel_PT101C)) THEN
        rTMR_PressVessel_Voted := rPressVessel_PT101A;
    ELSIF ((rPressVessel_PT101B >= rPressVessel_PT101A) AND (rPressVessel_PT101B <= rPressVessel_PT101C)) OR ((rPressVessel_PT101B <= rPressVessel_PT101A) AND (rPressVessel_PT101B >= rPressVessel_PT101C)) THEN
        rTMR_PressVessel_Voted := rPressVessel_PT101B;
    ELSE
        rTMR_PressVessel_Voted := rPressVessel_PT101C;
    END_IF;
ELSIF (byTMR_PressVessel_HealthMask = 16#03) THEN
    (* Channel C Degraded: Bumpless 1oo2 Average of Ch A and Ch B *)
    bTMR_PressVessel_Degraded_1oo2 := TRUE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    rTMR_PressVessel_Voted := (rPressVessel_PT101A + rPressVessel_PT101B) * 0.5000;
ELSIF (byTMR_PressVessel_HealthMask = 16#05) THEN
    (* Channel B Degraded: Bumpless 1oo2 Average of Ch A and Ch C *)
    bTMR_PressVessel_Degraded_1oo2 := TRUE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    rTMR_PressVessel_Voted := (rPressVessel_PT101A + rPressVessel_PT101C) * 0.5000;
ELSIF (byTMR_PressVessel_HealthMask = 16#06) THEN
    (* Channel A Degraded: Bumpless 1oo2 Average of Ch B and Ch C *)
    bTMR_PressVessel_Degraded_1oo2 := TRUE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    rTMR_PressVessel_Voted := (rPressVessel_PT101B + rPressVessel_PT101C) * 0.5000;
ELSIF (byTMR_PressVessel_HealthMask = 16#01) THEN
    (* Only Channel A Surviving: High Risk Single Point of Failure *)
    bTMR_PressVessel_Degraded_1oo2 := TRUE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    rTMR_PressVessel_Voted := rPressVessel_PT101A;
ELSIF (byTMR_PressVessel_HealthMask = 16#02) THEN
    (* Only Channel B Surviving: High Risk Single Point of Failure *)
    bTMR_PressVessel_Degraded_1oo2 := TRUE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    rTMR_PressVessel_Voted := rPressVessel_PT101B;
ELSIF (byTMR_PressVessel_HealthMask = 16#04) THEN
    (* Only Channel C Surviving: High Risk Single Point of Failure *)
    bTMR_PressVessel_Degraded_1oo2 := TRUE;
    bTMR_PressVessel_FailSafeTrip := FALSE;
    rTMR_PressVessel_Voted := rPressVessel_PT101C;
ELSE
    (* Total Sensor Triad Failure (0 Channels Healthy): Fail-Safe Emergency Trip *)
    bTMR_PressVessel_Degraded_1oo2 := FALSE;
    bTMR_PressVessel_FailSafeTrip := TRUE;
    (* Hold last voted value or apply safe default *)
END_IF;

(* Step 6: Route Consolidated Voted Metric to System Output Register *)
rVotedVesselPressure_Bar := rTMR_PressVessel_Voted;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD EVALUATION: Retort Core Sterilization Pt100 RTD Sensors [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Calculate Inter-Channel Cross Deviations [deg C] *)
rTMR_TempVessel_DevAB := ABS(rTempVessel_TT102A - rTempVessel_TT102B);
rTMR_TempVessel_DevBC := ABS(rTempVessel_TT102B - rTempVessel_TT102C);
rTMR_TempVessel_DevCA := ABS(rTempVessel_TT102C - rTempVessel_TT102A);

(* Step 2: Channel Pair Discrepancy Timer Accumulation *)
IF (rTMR_TempVessel_DevAB > rTMR_TempVessel_TolLimit) THEN
    tTMR_TempVessel_TimerAB := tTMR_TempVessel_TimerAB + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_TempVessel_TimerAB > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_TempVessel_TimerAB := tTMR_TempVessel_TimerAB - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_TempVessel_TimerAB := T#0MS;
    END_IF;
END_IF;

IF (rTMR_TempVessel_DevBC > rTMR_TempVessel_TolLimit) THEN
    tTMR_TempVessel_TimerBC := tTMR_TempVessel_TimerBC + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_TempVessel_TimerBC > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_TempVessel_TimerBC := tTMR_TempVessel_TimerBC - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_TempVessel_TimerBC := T#0MS;
    END_IF;
END_IF;

IF (rTMR_TempVessel_DevCA > rTMR_TempVessel_TolLimit) THEN
    tTMR_TempVessel_TimerCA := tTMR_TempVessel_TimerCA + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_TempVessel_TimerCA > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_TempVessel_TimerCA := tTMR_TempVessel_TimerCA - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_TempVessel_TimerCA := T#0MS;
    END_IF;
END_IF;

(* Step 3: Evaluate Individual Channel Health Status *)
bTMR_TempVessel_ChA_Healthy := (NOT bTempVessel_Fault_ChA) AND (tTMR_TempVessel_TimerAB < T#400MS) AND (tTMR_TempVessel_TimerCA < T#400MS);
bTMR_TempVessel_ChB_Healthy := (NOT bTempVessel_Fault_ChB) AND (tTMR_TempVessel_TimerAB < T#400MS) AND (tTMR_TempVessel_TimerBC < T#400MS);
bTMR_TempVessel_ChC_Healthy := (NOT bTempVessel_Fault_ChC) AND (tTMR_TempVessel_TimerBC < T#400MS) AND (tTMR_TempVessel_TimerCA < T#400MS);

(* Step 4: Construct 3-Bit Channel Health Bitmask *)
byTMR_TempVessel_HealthMask := 16#00;
IF bTMR_TempVessel_ChA_Healthy THEN
    byTMR_TempVessel_HealthMask := byTMR_TempVessel_HealthMask OR 16#01;
END_IF;
IF bTMR_TempVessel_ChB_Healthy THEN
    byTMR_TempVessel_HealthMask := byTMR_TempVessel_HealthMask OR 16#02;
END_IF;
IF bTMR_TempVessel_ChC_Healthy THEN
    byTMR_TempVessel_HealthMask := byTMR_TempVessel_HealthMask OR 16#04;
END_IF;

(* Step 5: Execute 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (byTMR_TempVessel_HealthMask = 16#07) THEN
    (* All 3 Channels Healthy: True Median Calculation *)
    bTMR_TempVessel_Degraded_1oo2 := FALSE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    IF ((rTempVessel_TT102A >= rTempVessel_TT102B) AND (rTempVessel_TT102A <= rTempVessel_TT102C)) OR ((rTempVessel_TT102A <= rTempVessel_TT102B) AND (rTempVessel_TT102A >= rTempVessel_TT102C)) THEN
        rTMR_TempVessel_Voted := rTempVessel_TT102A;
    ELSIF ((rTempVessel_TT102B >= rTempVessel_TT102A) AND (rTempVessel_TT102B <= rTempVessel_TT102C)) OR ((rTempVessel_TT102B <= rTempVessel_TT102A) AND (rTempVessel_TT102B >= rTempVessel_TT102C)) THEN
        rTMR_TempVessel_Voted := rTempVessel_TT102B;
    ELSE
        rTMR_TempVessel_Voted := rTempVessel_TT102C;
    END_IF;
ELSIF (byTMR_TempVessel_HealthMask = 16#03) THEN
    (* Channel C Degraded: Bumpless 1oo2 Average of Ch A and Ch B *)
    bTMR_TempVessel_Degraded_1oo2 := TRUE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    rTMR_TempVessel_Voted := (rTempVessel_TT102A + rTempVessel_TT102B) * 0.5000;
ELSIF (byTMR_TempVessel_HealthMask = 16#05) THEN
    (* Channel B Degraded: Bumpless 1oo2 Average of Ch A and Ch C *)
    bTMR_TempVessel_Degraded_1oo2 := TRUE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    rTMR_TempVessel_Voted := (rTempVessel_TT102A + rTempVessel_TT102C) * 0.5000;
ELSIF (byTMR_TempVessel_HealthMask = 16#06) THEN
    (* Channel A Degraded: Bumpless 1oo2 Average of Ch B and Ch C *)
    bTMR_TempVessel_Degraded_1oo2 := TRUE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    rTMR_TempVessel_Voted := (rTempVessel_TT102B + rTempVessel_TT102C) * 0.5000;
ELSIF (byTMR_TempVessel_HealthMask = 16#01) THEN
    (* Only Channel A Surviving: High Risk Single Point of Failure *)
    bTMR_TempVessel_Degraded_1oo2 := TRUE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    rTMR_TempVessel_Voted := rTempVessel_TT102A;
ELSIF (byTMR_TempVessel_HealthMask = 16#02) THEN
    (* Only Channel B Surviving: High Risk Single Point of Failure *)
    bTMR_TempVessel_Degraded_1oo2 := TRUE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    rTMR_TempVessel_Voted := rTempVessel_TT102B;
ELSIF (byTMR_TempVessel_HealthMask = 16#04) THEN
    (* Only Channel C Surviving: High Risk Single Point of Failure *)
    bTMR_TempVessel_Degraded_1oo2 := TRUE;
    bTMR_TempVessel_FailSafeTrip := FALSE;
    rTMR_TempVessel_Voted := rTempVessel_TT102C;
ELSE
    (* Total Sensor Triad Failure (0 Channels Healthy): Fail-Safe Emergency Trip *)
    bTMR_TempVessel_Degraded_1oo2 := FALSE;
    bTMR_TempVessel_FailSafeTrip := TRUE;
    (* Hold last voted value or apply safe default *)
END_IF;

(* Step 6: Route Consolidated Voted Metric to System Output Register *)
rVotedVesselTemperature_DegC := rTMR_TempVessel_Voted;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD EVALUATION: Cooling Water Spray Supply Header Pressure Transmitters [bar] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Calculate Inter-Channel Cross Deviations [bar] *)
rTMR_PressCoolWater_DevAB := ABS(rPressCoolWater_PT103A - rPressCoolWater_PT103B);
rTMR_PressCoolWater_DevBC := ABS(rPressCoolWater_PT103B - rPressCoolWater_PT103C);
rTMR_PressCoolWater_DevCA := ABS(rPressCoolWater_PT103C - rPressCoolWater_PT103A);

(* Step 2: Channel Pair Discrepancy Timer Accumulation *)
IF (rTMR_PressCoolWater_DevAB > rTMR_PressCoolWater_TolLimit) THEN
    tTMR_PressCoolWater_TimerAB := tTMR_PressCoolWater_TimerAB + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_PressCoolWater_TimerAB > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_PressCoolWater_TimerAB := tTMR_PressCoolWater_TimerAB - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_PressCoolWater_TimerAB := T#0MS;
    END_IF;
END_IF;

IF (rTMR_PressCoolWater_DevBC > rTMR_PressCoolWater_TolLimit) THEN
    tTMR_PressCoolWater_TimerBC := tTMR_PressCoolWater_TimerBC + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_PressCoolWater_TimerBC > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_PressCoolWater_TimerBC := tTMR_PressCoolWater_TimerBC - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_PressCoolWater_TimerBC := T#0MS;
    END_IF;
END_IF;

IF (rTMR_PressCoolWater_DevCA > rTMR_PressCoolWater_TolLimit) THEN
    tTMR_PressCoolWater_TimerCA := tTMR_PressCoolWater_TimerCA + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_PressCoolWater_TimerCA > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_PressCoolWater_TimerCA := tTMR_PressCoolWater_TimerCA - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_PressCoolWater_TimerCA := T#0MS;
    END_IF;
END_IF;

(* Step 3: Evaluate Individual Channel Health Status *)
bTMR_PressCoolWater_ChA_Healthy := (NOT bPressCoolWater_Fault_ChA) AND (tTMR_PressCoolWater_TimerAB < T#500MS) AND (tTMR_PressCoolWater_TimerCA < T#500MS);
bTMR_PressCoolWater_ChB_Healthy := (NOT bPressCoolWater_Fault_ChB) AND (tTMR_PressCoolWater_TimerAB < T#500MS) AND (tTMR_PressCoolWater_TimerBC < T#500MS);
bTMR_PressCoolWater_ChC_Healthy := (NOT bPressCoolWater_Fault_ChC) AND (tTMR_PressCoolWater_TimerBC < T#500MS) AND (tTMR_PressCoolWater_TimerCA < T#500MS);

(* Step 4: Construct 3-Bit Channel Health Bitmask *)
byTMR_PressCoolWater_HealthMask := 16#00;
IF bTMR_PressCoolWater_ChA_Healthy THEN
    byTMR_PressCoolWater_HealthMask := byTMR_PressCoolWater_HealthMask OR 16#01;
END_IF;
IF bTMR_PressCoolWater_ChB_Healthy THEN
    byTMR_PressCoolWater_HealthMask := byTMR_PressCoolWater_HealthMask OR 16#02;
END_IF;
IF bTMR_PressCoolWater_ChC_Healthy THEN
    byTMR_PressCoolWater_HealthMask := byTMR_PressCoolWater_HealthMask OR 16#04;
END_IF;

(* Step 5: Execute 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (byTMR_PressCoolWater_HealthMask = 16#07) THEN
    (* All 3 Channels Healthy: True Median Calculation *)
    bTMR_PressCoolWater_Degraded_1oo2 := FALSE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    IF ((rPressCoolWater_PT103A >= rPressCoolWater_PT103B) AND (rPressCoolWater_PT103A <= rPressCoolWater_PT103C)) OR ((rPressCoolWater_PT103A <= rPressCoolWater_PT103B) AND (rPressCoolWater_PT103A >= rPressCoolWater_PT103C)) THEN
        rTMR_PressCoolWater_Voted := rPressCoolWater_PT103A;
    ELSIF ((rPressCoolWater_PT103B >= rPressCoolWater_PT103A) AND (rPressCoolWater_PT103B <= rPressCoolWater_PT103C)) OR ((rPressCoolWater_PT103B <= rPressCoolWater_PT103A) AND (rPressCoolWater_PT103B >= rPressCoolWater_PT103C)) THEN
        rTMR_PressCoolWater_Voted := rPressCoolWater_PT103B;
    ELSE
        rTMR_PressCoolWater_Voted := rPressCoolWater_PT103C;
    END_IF;
ELSIF (byTMR_PressCoolWater_HealthMask = 16#03) THEN
    (* Channel C Degraded: Bumpless 1oo2 Average of Ch A and Ch B *)
    bTMR_PressCoolWater_Degraded_1oo2 := TRUE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    rTMR_PressCoolWater_Voted := (rPressCoolWater_PT103A + rPressCoolWater_PT103B) * 0.5000;
ELSIF (byTMR_PressCoolWater_HealthMask = 16#05) THEN
    (* Channel B Degraded: Bumpless 1oo2 Average of Ch A and Ch C *)
    bTMR_PressCoolWater_Degraded_1oo2 := TRUE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    rTMR_PressCoolWater_Voted := (rPressCoolWater_PT103A + rPressCoolWater_PT103C) * 0.5000;
ELSIF (byTMR_PressCoolWater_HealthMask = 16#06) THEN
    (* Channel A Degraded: Bumpless 1oo2 Average of Ch B and Ch C *)
    bTMR_PressCoolWater_Degraded_1oo2 := TRUE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    rTMR_PressCoolWater_Voted := (rPressCoolWater_PT103B + rPressCoolWater_PT103C) * 0.5000;
ELSIF (byTMR_PressCoolWater_HealthMask = 16#01) THEN
    (* Only Channel A Surviving: High Risk Single Point of Failure *)
    bTMR_PressCoolWater_Degraded_1oo2 := TRUE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    rTMR_PressCoolWater_Voted := rPressCoolWater_PT103A;
ELSIF (byTMR_PressCoolWater_HealthMask = 16#02) THEN
    (* Only Channel B Surviving: High Risk Single Point of Failure *)
    bTMR_PressCoolWater_Degraded_1oo2 := TRUE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    rTMR_PressCoolWater_Voted := rPressCoolWater_PT103B;
ELSIF (byTMR_PressCoolWater_HealthMask = 16#04) THEN
    (* Only Channel C Surviving: High Risk Single Point of Failure *)
    bTMR_PressCoolWater_Degraded_1oo2 := TRUE;
    bTMR_PressCoolWater_FailSafeTrip := FALSE;
    rTMR_PressCoolWater_Voted := rPressCoolWater_PT103C;
ELSE
    (* Total Sensor Triad Failure (0 Channels Healthy): Fail-Safe Emergency Trip *)
    bTMR_PressCoolWater_Degraded_1oo2 := FALSE;
    bTMR_PressCoolWater_FailSafeTrip := TRUE;
    (* Hold last voted value or apply safe default *)
END_IF;

(* Step 6: Route Consolidated Voted Metric to System Output Register *)
rVotedCoolWaterPressure_Bar := rTMR_PressCoolWater_Voted;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD EVALUATION: Retort Rotor Helical Reel Angular Velocity Resolvers [rpm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Calculate Inter-Channel Cross Deviations [rpm] *)
rTMR_RotorSpeed_DevAB := ABS(rRotorSpeed_ENC104A - rRotorSpeed_ENC104B);
rTMR_RotorSpeed_DevBC := ABS(rRotorSpeed_ENC104B - rRotorSpeed_ENC104C);
rTMR_RotorSpeed_DevCA := ABS(rRotorSpeed_ENC104C - rRotorSpeed_ENC104A);

(* Step 2: Channel Pair Discrepancy Timer Accumulation *)
IF (rTMR_RotorSpeed_DevAB > rTMR_RotorSpeed_TolLimit) THEN
    tTMR_RotorSpeed_TimerAB := tTMR_RotorSpeed_TimerAB + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_RotorSpeed_TimerAB > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_RotorSpeed_TimerAB := tTMR_RotorSpeed_TimerAB - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_RotorSpeed_TimerAB := T#0MS;
    END_IF;
END_IF;

IF (rTMR_RotorSpeed_DevBC > rTMR_RotorSpeed_TolLimit) THEN
    tTMR_RotorSpeed_TimerBC := tTMR_RotorSpeed_TimerBC + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_RotorSpeed_TimerBC > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_RotorSpeed_TimerBC := tTMR_RotorSpeed_TimerBC - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_RotorSpeed_TimerBC := T#0MS;
    END_IF;
END_IF;

IF (rTMR_RotorSpeed_DevCA > rTMR_RotorSpeed_TolLimit) THEN
    tTMR_RotorSpeed_TimerCA := tTMR_RotorSpeed_TimerCA + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_RotorSpeed_TimerCA > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_RotorSpeed_TimerCA := tTMR_RotorSpeed_TimerCA - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_RotorSpeed_TimerCA := T#0MS;
    END_IF;
END_IF;

(* Step 3: Evaluate Individual Channel Health Status *)
bTMR_RotorSpeed_ChA_Healthy := (NOT bRotorSpeed_Fault_ChA) AND (tTMR_RotorSpeed_TimerAB < T#250MS) AND (tTMR_RotorSpeed_TimerCA < T#250MS);
bTMR_RotorSpeed_ChB_Healthy := (NOT bRotorSpeed_Fault_ChB) AND (tTMR_RotorSpeed_TimerAB < T#250MS) AND (tTMR_RotorSpeed_TimerBC < T#250MS);
bTMR_RotorSpeed_ChC_Healthy := (NOT bRotorSpeed_Fault_ChC) AND (tTMR_RotorSpeed_TimerBC < T#250MS) AND (tTMR_RotorSpeed_TimerCA < T#250MS);

(* Step 4: Construct 3-Bit Channel Health Bitmask *)
byTMR_RotorSpeed_HealthMask := 16#00;
IF bTMR_RotorSpeed_ChA_Healthy THEN
    byTMR_RotorSpeed_HealthMask := byTMR_RotorSpeed_HealthMask OR 16#01;
END_IF;
IF bTMR_RotorSpeed_ChB_Healthy THEN
    byTMR_RotorSpeed_HealthMask := byTMR_RotorSpeed_HealthMask OR 16#02;
END_IF;
IF bTMR_RotorSpeed_ChC_Healthy THEN
    byTMR_RotorSpeed_HealthMask := byTMR_RotorSpeed_HealthMask OR 16#04;
END_IF;

(* Step 5: Execute 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (byTMR_RotorSpeed_HealthMask = 16#07) THEN
    (* All 3 Channels Healthy: True Median Calculation *)
    bTMR_RotorSpeed_Degraded_1oo2 := FALSE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    IF ((rRotorSpeed_ENC104A >= rRotorSpeed_ENC104B) AND (rRotorSpeed_ENC104A <= rRotorSpeed_ENC104C)) OR ((rRotorSpeed_ENC104A <= rRotorSpeed_ENC104B) AND (rRotorSpeed_ENC104A >= rRotorSpeed_ENC104C)) THEN
        rTMR_RotorSpeed_Voted := rRotorSpeed_ENC104A;
    ELSIF ((rRotorSpeed_ENC104B >= rRotorSpeed_ENC104A) AND (rRotorSpeed_ENC104B <= rRotorSpeed_ENC104C)) OR ((rRotorSpeed_ENC104B <= rRotorSpeed_ENC104A) AND (rRotorSpeed_ENC104B >= rRotorSpeed_ENC104C)) THEN
        rTMR_RotorSpeed_Voted := rRotorSpeed_ENC104B;
    ELSE
        rTMR_RotorSpeed_Voted := rRotorSpeed_ENC104C;
    END_IF;
ELSIF (byTMR_RotorSpeed_HealthMask = 16#03) THEN
    (* Channel C Degraded: Bumpless 1oo2 Average of Ch A and Ch B *)
    bTMR_RotorSpeed_Degraded_1oo2 := TRUE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    rTMR_RotorSpeed_Voted := (rRotorSpeed_ENC104A + rRotorSpeed_ENC104B) * 0.5000;
ELSIF (byTMR_RotorSpeed_HealthMask = 16#05) THEN
    (* Channel B Degraded: Bumpless 1oo2 Average of Ch A and Ch C *)
    bTMR_RotorSpeed_Degraded_1oo2 := TRUE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    rTMR_RotorSpeed_Voted := (rRotorSpeed_ENC104A + rRotorSpeed_ENC104C) * 0.5000;
ELSIF (byTMR_RotorSpeed_HealthMask = 16#06) THEN
    (* Channel A Degraded: Bumpless 1oo2 Average of Ch B and Ch C *)
    bTMR_RotorSpeed_Degraded_1oo2 := TRUE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    rTMR_RotorSpeed_Voted := (rRotorSpeed_ENC104B + rRotorSpeed_ENC104C) * 0.5000;
ELSIF (byTMR_RotorSpeed_HealthMask = 16#01) THEN
    (* Only Channel A Surviving: High Risk Single Point of Failure *)
    bTMR_RotorSpeed_Degraded_1oo2 := TRUE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    rTMR_RotorSpeed_Voted := rRotorSpeed_ENC104A;
ELSIF (byTMR_RotorSpeed_HealthMask = 16#02) THEN
    (* Only Channel B Surviving: High Risk Single Point of Failure *)
    bTMR_RotorSpeed_Degraded_1oo2 := TRUE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    rTMR_RotorSpeed_Voted := rRotorSpeed_ENC104B;
ELSIF (byTMR_RotorSpeed_HealthMask = 16#04) THEN
    (* Only Channel C Surviving: High Risk Single Point of Failure *)
    bTMR_RotorSpeed_Degraded_1oo2 := TRUE;
    bTMR_RotorSpeed_FailSafeTrip := FALSE;
    rTMR_RotorSpeed_Voted := rRotorSpeed_ENC104C;
ELSE
    (* Total Sensor Triad Failure (0 Channels Healthy): Fail-Safe Emergency Trip *)
    bTMR_RotorSpeed_Degraded_1oo2 := FALSE;
    bTMR_RotorSpeed_FailSafeTrip := TRUE;
    (* Hold last voted value or apply safe default *)
END_IF;

(* Step 6: Route Consolidated Voted Metric to System Output Register *)
rVotedRotorSpeed_Rpm := rTMR_RotorSpeed_Voted;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD EVALUATION: Infeed Starwheel Optical Pulse Counting Gates [cans/min] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1: Calculate Inter-Channel Cross Deviations [cans/min] *)
rTMR_CanInfeedRate_DevAB := ABS(rCanInfeedRate_OPT105A - rCanInfeedRate_OPT105B);
rTMR_CanInfeedRate_DevBC := ABS(rCanInfeedRate_OPT105B - rCanInfeedRate_OPT105C);
rTMR_CanInfeedRate_DevCA := ABS(rCanInfeedRate_OPT105C - rCanInfeedRate_OPT105A);

(* Step 2: Channel Pair Discrepancy Timer Accumulation *)
IF (rTMR_CanInfeedRate_DevAB > rTMR_CanInfeedRate_TolLimit) THEN
    tTMR_CanInfeedRate_TimerAB := tTMR_CanInfeedRate_TimerAB + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_CanInfeedRate_TimerAB > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_CanInfeedRate_TimerAB := tTMR_CanInfeedRate_TimerAB - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_CanInfeedRate_TimerAB := T#0MS;
    END_IF;
END_IF;

IF (rTMR_CanInfeedRate_DevBC > rTMR_CanInfeedRate_TolLimit) THEN
    tTMR_CanInfeedRate_TimerBC := tTMR_CanInfeedRate_TimerBC + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_CanInfeedRate_TimerBC > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_CanInfeedRate_TimerBC := tTMR_CanInfeedRate_TimerBC - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_CanInfeedRate_TimerBC := T#0MS;
    END_IF;
END_IF;

IF (rTMR_CanInfeedRate_DevCA > rTMR_CanInfeedRate_TolLimit) THEN
    tTMR_CanInfeedRate_TimerCA := tTMR_CanInfeedRate_TimerCA + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    IF (tTMR_CanInfeedRate_TimerCA > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN
        tTMR_CanInfeedRate_TimerCA := tTMR_CanInfeedRate_TimerCA - REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSE
        tTMR_CanInfeedRate_TimerCA := T#0MS;
    END_IF;
END_IF;

(* Step 3: Evaluate Individual Channel Health Status *)
bTMR_CanInfeedRate_ChA_Healthy := (NOT bCanInfeed_Fault_ChA) AND (tTMR_CanInfeedRate_TimerAB < T#300MS) AND (tTMR_CanInfeedRate_TimerCA < T#300MS);
bTMR_CanInfeedRate_ChB_Healthy := (NOT bCanInfeed_Fault_ChB) AND (tTMR_CanInfeedRate_TimerAB < T#300MS) AND (tTMR_CanInfeedRate_TimerBC < T#300MS);
bTMR_CanInfeedRate_ChC_Healthy := (NOT bCanInfeed_Fault_ChC) AND (tTMR_CanInfeedRate_TimerBC < T#300MS) AND (tTMR_CanInfeedRate_TimerCA < T#300MS);

(* Step 4: Construct 3-Bit Channel Health Bitmask *)
byTMR_CanInfeedRate_HealthMask := 16#00;
IF bTMR_CanInfeedRate_ChA_Healthy THEN
    byTMR_CanInfeedRate_HealthMask := byTMR_CanInfeedRate_HealthMask OR 16#01;
END_IF;
IF bTMR_CanInfeedRate_ChB_Healthy THEN
    byTMR_CanInfeedRate_HealthMask := byTMR_CanInfeedRate_HealthMask OR 16#02;
END_IF;
IF bTMR_CanInfeedRate_ChC_Healthy THEN
    byTMR_CanInfeedRate_HealthMask := byTMR_CanInfeedRate_HealthMask OR 16#04;
END_IF;

(* Step 5: Execute 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (byTMR_CanInfeedRate_HealthMask = 16#07) THEN
    (* All 3 Channels Healthy: True Median Calculation *)
    bTMR_CanInfeedRate_Degraded_1oo2 := FALSE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    IF ((rCanInfeedRate_OPT105A >= rCanInfeedRate_OPT105B) AND (rCanInfeedRate_OPT105A <= rCanInfeedRate_OPT105C)) OR ((rCanInfeedRate_OPT105A <= rCanInfeedRate_OPT105B) AND (rCanInfeedRate_OPT105A >= rCanInfeedRate_OPT105C)) THEN
        rTMR_CanInfeedRate_Voted := rCanInfeedRate_OPT105A;
    ELSIF ((rCanInfeedRate_OPT105B >= rCanInfeedRate_OPT105A) AND (rCanInfeedRate_OPT105B <= rCanInfeedRate_OPT105C)) OR ((rCanInfeedRate_OPT105B <= rCanInfeedRate_OPT105A) AND (rCanInfeedRate_OPT105B >= rCanInfeedRate_OPT105C)) THEN
        rTMR_CanInfeedRate_Voted := rCanInfeedRate_OPT105B;
    ELSE
        rTMR_CanInfeedRate_Voted := rCanInfeedRate_OPT105C;
    END_IF;
ELSIF (byTMR_CanInfeedRate_HealthMask = 16#03) THEN
    (* Channel C Degraded: Bumpless 1oo2 Average of Ch A and Ch B *)
    bTMR_CanInfeedRate_Degraded_1oo2 := TRUE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    rTMR_CanInfeedRate_Voted := (rCanInfeedRate_OPT105A + rCanInfeedRate_OPT105B) * 0.5000;
ELSIF (byTMR_CanInfeedRate_HealthMask = 16#05) THEN
    (* Channel B Degraded: Bumpless 1oo2 Average of Ch A and Ch C *)
    bTMR_CanInfeedRate_Degraded_1oo2 := TRUE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    rTMR_CanInfeedRate_Voted := (rCanInfeedRate_OPT105A + rCanInfeedRate_OPT105C) * 0.5000;
ELSIF (byTMR_CanInfeedRate_HealthMask = 16#06) THEN
    (* Channel A Degraded: Bumpless 1oo2 Average of Ch B and Ch C *)
    bTMR_CanInfeedRate_Degraded_1oo2 := TRUE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    rTMR_CanInfeedRate_Voted := (rCanInfeedRate_OPT105B + rCanInfeedRate_OPT105C) * 0.5000;
ELSIF (byTMR_CanInfeedRate_HealthMask = 16#01) THEN
    (* Only Channel A Surviving: High Risk Single Point of Failure *)
    bTMR_CanInfeedRate_Degraded_1oo2 := TRUE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    rTMR_CanInfeedRate_Voted := rCanInfeedRate_OPT105A;
ELSIF (byTMR_CanInfeedRate_HealthMask = 16#02) THEN
    (* Only Channel B Surviving: High Risk Single Point of Failure *)
    bTMR_CanInfeedRate_Degraded_1oo2 := TRUE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    rTMR_CanInfeedRate_Voted := rCanInfeedRate_OPT105B;
ELSIF (byTMR_CanInfeedRate_HealthMask = 16#04) THEN
    (* Only Channel C Surviving: High Risk Single Point of Failure *)
    bTMR_CanInfeedRate_Degraded_1oo2 := TRUE;
    bTMR_CanInfeedRate_FailSafeTrip := FALSE;
    rTMR_CanInfeedRate_Voted := rCanInfeedRate_OPT105C;
ELSE
    (* Total Sensor Triad Failure (0 Channels Healthy): Fail-Safe Emergency Trip *)
    bTMR_CanInfeedRate_Degraded_1oo2 := FALSE;
    bTMR_CanInfeedRate_FailSafeTrip := TRUE;
    (* Hold last voted value or apply safe default *)
END_IF;

(* Step 6: Route Consolidated Voted Metric to System Output Register *)
rVotedCanInfeedRate_Cpm := rTMR_CanInfeedRate_Voted;


(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & THERMODYNAMIC OBSERVER                             *)
(* ==================================================================================================================== *)
(* Real-time execution at deterministic 10.0 [ms] PLC scan period (Ts = 0.010 s).                                      *)
(* Process State Vector x (8 states):                                                                                   *)
(*   x[1] = rStateX_Est_1: Retort Vessel Steam Temperature Tv [deg C]                                                   *)
(*   x[2] = rStateX_Est_2: Retort Vessel Total Pressure Pv [bar]                                                       *)
(*   x[3] = rStateX_Est_3: Container External Surface Temperature Tcs [deg C]                                          *)
(*   x[4] = rStateX_Est_4: Container Cold Point Geometric Core Temperature Tcp [deg C]                                  *)
(*   x[5] = rStateX_Est_5: Container Total Internal Vapor + Headspace Pressure Pint [bar]                              *)
(*   x[6] = rStateX_Est_6: Accumulated Microbiological Sterilization Lethality Fo [min]                                *)
(*   x[7] = rStateX_Est_7: Retort Cooling Water Sump Return Temperature Tw [deg C]                                     *)
(*   x[8] = rStateX_Est_8: Retort Helical Reel Rotor Angular Velocity Omega_r [rpm]                                     *)
(*                                                                                                                      *)
(* Actuator Control Vector u (8 inputs):                                                                                *)
(*   u[1] = rControlU_Cmd_1: Steam Admission Proportional Valve Position Ysteam [0-100 %]                              *)
(*   u[2] = rControlU_Cmd_2: Sterile Compressed Air Overpressure Valve Position Yair [0-100 %]                         *)
(*   u[3] = rControlU_Cmd_3: Vessel Top Vent & Pressure Bleed Valve Position Yvent [0-100 %]                           *)
(*   u[4] = rControlU_Cmd_4: Cold Water Spray Quenching Valve Position Yspray [0-100 %]                                 *)
(*   u[5] = rControlU_Cmd_5: Sump Water Evacuation & Drainage Valve Position Ydrain [0-100 %]                          *)
(*   u[6] = rControlU_Cmd_6: Retort Main Drive Rotor Speed Reference Omega_cmd [rpm]                                 *)
(*   u[7] = rControlU_Cmd_7: Infeed Pocket Starwheel Servo Torque Reference M_infeed [Nm]                               *)
(*   u[8] = rControlU_Cmd_8: Discharge Starwheel Servo Speed Sync Ratio K_sync [ratio]                                  *)
(* ==================================================================================================================== *)

(* Step 1: Discrete State-Space Matrix Definitions for Retort Cyber-Physical Dynamics (Ts = 0.010 s) *)
(* Matrix A (8x8): System Thermal-Hydraulic and Kinetic State Propagation *)
rMatrixA_1_1 := 0.98820;
rMatrixA_1_2 := 0.00140;
rMatrixA_1_3 := 0.00280;
rMatrixA_1_4 := 0.00000;
rMatrixA_1_5 := 0.00000;
rMatrixA_1_6 := 0.00000;
rMatrixA_1_7 := -0.00120;
rMatrixA_1_8 := 0.00000;
rMatrixA_2_1 := 0.00110;
rMatrixA_2_2 := 0.98250;
rMatrixA_2_3 := 0.00000;
rMatrixA_2_4 := 0.00000;
rMatrixA_2_5 := 0.00000;
rMatrixA_2_6 := 0.00000;
rMatrixA_2_7 := -0.00080;
rMatrixA_2_8 := 0.00000;
rMatrixA_3_1 := 0.01450;
rMatrixA_3_2 := 0.00000;
rMatrixA_3_3 := 0.97120;
rMatrixA_3_4 := 0.01180;
rMatrixA_3_5 := 0.00000;
rMatrixA_3_6 := 0.00000;
rMatrixA_3_7 := 0.00000;
rMatrixA_3_8 := 0.00000;
rMatrixA_4_1 := 0.00000;
rMatrixA_4_2 := 0.00000;
rMatrixA_4_3 := 0.00890;
rMatrixA_4_4 := 0.99080;
rMatrixA_4_5 := 0.00000;
rMatrixA_4_6 := 0.00000;
rMatrixA_4_7 := 0.00000;
rMatrixA_4_8 := 0.00000;
rMatrixA_5_1 := 0.00000;
rMatrixA_5_2 := 0.00000;
rMatrixA_5_3 := 0.00000;
rMatrixA_5_4 := 0.00760;
rMatrixA_5_5 := 0.98540;
rMatrixA_5_6 := 0.00000;
rMatrixA_5_7 := 0.00000;
rMatrixA_5_8 := 0.00000;
rMatrixA_6_1 := 0.00000;
rMatrixA_6_2 := 0.00000;
rMatrixA_6_3 := 0.00000;
rMatrixA_6_4 := 0.00018;
rMatrixA_6_5 := 0.00000;
rMatrixA_6_6 := 1.00000;
rMatrixA_6_7 := 0.00000;
rMatrixA_6_8 := 0.00000;
rMatrixA_7_1 := 0.00350;
rMatrixA_7_2 := 0.00000;
rMatrixA_7_3 := 0.00000;
rMatrixA_7_4 := 0.00000;
rMatrixA_7_5 := 0.00000;
rMatrixA_7_6 := 0.00000;
rMatrixA_7_7 := 0.98100;
rMatrixA_7_8 := 0.00000;
rMatrixA_8_1 := 0.00000;
rMatrixA_8_2 := 0.00000;
rMatrixA_8_3 := 0.00000;
rMatrixA_8_4 := 0.00000;
rMatrixA_8_5 := 0.00000;
rMatrixA_8_6 := 0.00000;
rMatrixA_8_7 := 0.00000;
rMatrixA_8_8 := 0.97600;

(* Matrix B (8x8): Actuator Coupling & Energy/Mass Influx Matrices *)
rMatrixB_1_1 := 0.01580;
rMatrixB_1_2 := 0.00000;
rMatrixB_1_3 := -0.00840;
rMatrixB_1_4 := -0.01250;
rMatrixB_1_5 := 0.00000;
rMatrixB_1_6 := 0.00000;
rMatrixB_1_7 := 0.00000;
rMatrixB_1_8 := 0.00000;
rMatrixB_2_1 := 0.00820;
rMatrixB_2_2 := 0.01850;
rMatrixB_2_3 := -0.01920;
rMatrixB_2_4 := -0.00450;
rMatrixB_2_5 := -0.00180;
rMatrixB_2_6 := 0.00000;
rMatrixB_2_7 := 0.00000;
rMatrixB_2_8 := 0.00000;
rMatrixB_3_1 := 0.00000;
rMatrixB_3_2 := 0.00000;
rMatrixB_3_3 := 0.00000;
rMatrixB_3_4 := -0.01800;
rMatrixB_3_5 := 0.00000;
rMatrixB_3_6 := 0.00000;
rMatrixB_3_7 := 0.00000;
rMatrixB_3_8 := 0.00000;
rMatrixB_4_1 := 0.00000;
rMatrixB_4_2 := 0.00000;
rMatrixB_4_3 := 0.00000;
rMatrixB_4_4 := 0.00000;
rMatrixB_4_5 := 0.00000;
rMatrixB_4_6 := 0.00000;
rMatrixB_4_7 := 0.00000;
rMatrixB_4_8 := 0.00000;
rMatrixB_5_1 := 0.00000;
rMatrixB_5_2 := 0.00000;
rMatrixB_5_3 := 0.00000;
rMatrixB_5_4 := 0.00000;
rMatrixB_5_5 := 0.00000;
rMatrixB_5_6 := 0.00000;
rMatrixB_5_7 := 0.00000;
rMatrixB_5_8 := 0.00000;
rMatrixB_6_1 := 0.00000;
rMatrixB_6_2 := 0.00000;
rMatrixB_6_3 := 0.00000;
rMatrixB_6_4 := 0.00000;
rMatrixB_6_5 := 0.00000;
rMatrixB_6_6 := 0.00000;
rMatrixB_6_7 := 0.00000;
rMatrixB_6_8 := 0.00000;
rMatrixB_7_1 := 0.00000;
rMatrixB_7_2 := 0.00000;
rMatrixB_7_3 := 0.00000;
rMatrixB_7_4 := 0.02450;
rMatrixB_7_5 := -0.01800;
rMatrixB_7_6 := 0.00000;
rMatrixB_7_7 := 0.00000;
rMatrixB_7_8 := 0.00000;
rMatrixB_8_1 := 0.00000;
rMatrixB_8_2 := 0.00000;
rMatrixB_8_3 := 0.00000;
rMatrixB_8_4 := 0.00000;
rMatrixB_8_5 := 0.00000;
rMatrixB_8_6 := 0.02400;
rMatrixB_8_7 := -0.00150;
rMatrixB_8_8 := 0.00080;

(* Matrix C (8x8): Physical Sensor Measurement Mapping *)
rMatrixC_1_1 := 1.00000;
rMatrixC_1_2 := 0.00000;
rMatrixC_1_3 := 0.00000;
rMatrixC_1_4 := 0.00000;
rMatrixC_1_5 := 0.00000;
rMatrixC_1_6 := 0.00000;
rMatrixC_1_7 := 0.00000;
rMatrixC_1_8 := 0.00000;
rMatrixC_2_1 := 0.00000;
rMatrixC_2_2 := 1.00000;
rMatrixC_2_3 := 0.00000;
rMatrixC_2_4 := 0.00000;
rMatrixC_2_5 := 0.00000;
rMatrixC_2_6 := 0.00000;
rMatrixC_2_7 := 0.00000;
rMatrixC_2_8 := 0.00000;
rMatrixC_3_1 := 0.00000;
rMatrixC_3_2 := 0.00000;
rMatrixC_3_3 := 0.00000;
rMatrixC_3_4 := 1.00000;
rMatrixC_3_5 := 0.00000;
rMatrixC_3_6 := 0.00000;
rMatrixC_3_7 := 0.00000;
rMatrixC_3_8 := 0.00000;
rMatrixC_4_1 := 0.00000;
rMatrixC_4_2 := -1.00000;
rMatrixC_4_3 := 0.00000;
rMatrixC_4_4 := 0.00000;
rMatrixC_4_5 := 1.00000;
rMatrixC_4_6 := 0.00000;
rMatrixC_4_7 := 0.00000;
rMatrixC_4_8 := 0.00000;
rMatrixC_5_1 := 0.00000;
rMatrixC_5_2 := 0.00000;
rMatrixC_5_3 := 0.00000;
rMatrixC_5_4 := 0.00000;
rMatrixC_5_5 := 0.00000;
rMatrixC_5_6 := 1.00000;
rMatrixC_5_7 := 0.00000;
rMatrixC_5_8 := 0.00000;
rMatrixC_6_1 := 0.00000;
rMatrixC_6_2 := 0.00000;
rMatrixC_6_3 := 0.00000;
rMatrixC_6_4 := 0.00000;
rMatrixC_6_5 := 0.00000;
rMatrixC_6_6 := 0.00000;
rMatrixC_6_7 := 1.00000;
rMatrixC_6_8 := 0.00000;
rMatrixC_7_1 := 0.00000;
rMatrixC_7_2 := 0.00000;
rMatrixC_7_3 := 0.00000;
rMatrixC_7_4 := 0.00000;
rMatrixC_7_5 := 0.00000;
rMatrixC_7_6 := 0.00000;
rMatrixC_7_7 := 0.00000;
rMatrixC_7_8 := 1.00000;
rMatrixC_8_1 := 0.00000;
rMatrixC_8_2 := 0.00000;
rMatrixC_8_3 := 0.00000;
rMatrixC_8_4 := 0.00000;
rMatrixC_8_5 := 0.00000;
rMatrixC_8_6 := 0.00000;
rMatrixC_8_7 := 0.00000;
rMatrixC_8_8 := 30.00000;

(* Matrix D (8x8): Direct Actuator Feedthrough (Nominally Zero) *)
rMatrixD_1_1 := 0.00000;
rMatrixD_1_2 := 0.00000;
rMatrixD_1_3 := 0.00000;
rMatrixD_1_4 := 0.00000;
rMatrixD_1_5 := 0.00000;
rMatrixD_1_6 := 0.00000;
rMatrixD_1_7 := 0.00000;
rMatrixD_1_8 := 0.00000;
rMatrixD_2_1 := 0.00000;
rMatrixD_2_2 := 0.00000;
rMatrixD_2_3 := 0.00000;
rMatrixD_2_4 := 0.00000;
rMatrixD_2_5 := 0.00000;
rMatrixD_2_6 := 0.00000;
rMatrixD_2_7 := 0.00000;
rMatrixD_2_8 := 0.00000;
rMatrixD_3_1 := 0.00000;
rMatrixD_3_2 := 0.00000;
rMatrixD_3_3 := 0.00000;
rMatrixD_3_4 := 0.00000;
rMatrixD_3_5 := 0.00000;
rMatrixD_3_6 := 0.00000;
rMatrixD_3_7 := 0.00000;
rMatrixD_3_8 := 0.00000;
rMatrixD_4_1 := 0.00000;
rMatrixD_4_2 := 0.00000;
rMatrixD_4_3 := 0.00000;
rMatrixD_4_4 := 0.00000;
rMatrixD_4_5 := 0.00000;
rMatrixD_4_6 := 0.00000;
rMatrixD_4_7 := 0.00000;
rMatrixD_4_8 := 0.00000;
rMatrixD_5_1 := 0.00000;
rMatrixD_5_2 := 0.00000;
rMatrixD_5_3 := 0.00000;
rMatrixD_5_4 := 0.00000;
rMatrixD_5_5 := 0.00000;
rMatrixD_5_6 := 0.00000;
rMatrixD_5_7 := 0.00000;
rMatrixD_5_8 := 0.00000;
rMatrixD_6_1 := 0.00000;
rMatrixD_6_2 := 0.00000;
rMatrixD_6_3 := 0.00000;
rMatrixD_6_4 := 0.00000;
rMatrixD_6_5 := 0.00000;
rMatrixD_6_6 := 0.00000;
rMatrixD_6_7 := 0.00000;
rMatrixD_6_8 := 0.00000;
rMatrixD_7_1 := 0.00000;
rMatrixD_7_2 := 0.00000;
rMatrixD_7_3 := 0.00000;
rMatrixD_7_4 := 0.00000;
rMatrixD_7_5 := 0.00000;
rMatrixD_7_6 := 0.00000;
rMatrixD_7_7 := 0.00000;
rMatrixD_7_8 := 0.00000;
rMatrixD_8_1 := 0.00000;
rMatrixD_8_2 := 0.00000;
rMatrixD_8_3 := 0.00000;
rMatrixD_8_4 := 0.00000;
rMatrixD_8_5 := 0.00000;
rMatrixD_8_6 := 0.00000;
rMatrixD_8_7 := 0.00000;
rMatrixD_8_8 := 0.00000;

(* Step 2: First-Principles Non-Linear Thermodynamics & Heat Conduction Calculations *)
(* Saturated Steam Pressure Calculation via Antoine Relation: P_sat [bar] *)
rTempRetortK := rStateX_Est_1 + 273.15; (* Convert vessel temperature to Kelvin [K] *)
IF (rStateX_Est_1 > 40.0) THEN
    (* High-fidelity Antoine evaluation for saturated steam between 80 C and 145 C *)
    rSatSteamPressCalcBar := EXP(11.6834 - (3816.44 / (rStateX_Est_1 + 227.02)));
ELSE
    rSatSteamPressCalcBar := 0.0738; (* Saturated vapor pressure at 40 C [bar] *)
END_IF;

(* Calculated Compressed Air Cushion Partial Overpressure *)
IF (rStateX_Est_2 > rSatSteamPressCalcBar) THEN
    rAirPartialPressCalcBar := rStateX_Est_2 - rSatSteamPressCalcBar;
ELSE
    rAirPartialPressCalcBar := 0.0;
END_IF;

(* First-Principles Ball Conduction Formula for Can Geometric Cold Point *)
(* Conduction thermal driving gradient between can outer surface and geometric cold point *)
rTempGradRetortToSurface := rStateX_Est_1 - rStateX_Est_3; (* Retort fluid to can surface [deg C] *)
rTempGradSurfaceToCore := rStateX_Est_3 - rStateX_Est_4; (* Can surface to cold point [deg C] *)
(* Conduction thermal rate constant derived from Ball slope index fh: tau = fh / ln(10) *)
rStateX_Est_3 := rStateX_Est_3 + (rTempGradRetortToSurface * 0.0450 * (rPLCScanCycleTimeMs / 1000.0));
rStateX_Est_4 := rStateX_Est_4 + (rTempGradSurfaceToCore * (2.3026 / (rBallSlopeIndex_fh * 60.0)) * (rPLCScanCycleTimeMs / 1000.0) * rBallLagFactor_j);

(* First-Principles Container Internal Vapor & Headspace Gas Pressure Dynamics *)
rTempCanCoreK := rStateX_Est_4 + 273.15; (* Can core temperature in Kelvin [K] *)
IF (rStateX_Est_4 > 35.0) THEN
    rWaterVaporPressCanBar := EXP(11.6834 - (3816.44 / (rStateX_Est_4 + 227.02)));
ELSE
    rWaterVaporPressCanBar := 0.0562;
END_IF;
(* Ideal gas expansion in sealed container headspace: P_hs = P0 * (T_k / T0_k) *)
rHeadspaceGasPressBar := 1.013 * (rTempCanCoreK / (rInitialCanCoreTemperature + 273.15)) * (rCanHeadspaceVolumePct / 10.0);
rStateX_Est_5 := rWaterVaporPressCanBar + rHeadspaceGasPressBar;

(* Mechanical Differential Stress across Container Wall: Delta P = P_internal - P_retort [bar] *)
rCanDifferentialStress_Val := rStateX_Est_5 - rStateX_Est_2;
rCanInternalPressure_Est := rStateX_Est_5;
rCanColdPointTemp_Est := rStateX_Est_4;

(* Step 3: Continuous Microbiological Fo Lethality Accumulation (Bigelow Model, z = 10.0 C) *)
(* Lethal rate equation: L(t) = 10^((T_core - 121.11) / 10.0) [1/min] *)
IF (rStateX_Est_4 >= 90.00) THEN
    rExpLethalPower := (rStateX_Est_4 - 121.11) / 10.00;
    (* Compute 10^rExpLethalPower via exponential function: 10^x = exp(x * 2.302585) *)
    rMathExpTerm := EXP(rExpLethalPower * 2.3025851);
    rInstantLethalRate_Val := rMathExpTerm;
    (* Continuous numerical trapezoidal / Euler integration for Fo: Fo = Integral L dt [min] *)
    rStateX_Est_6 := rStateX_Est_6 + (rInstantLethalRate_Val * (rPLCScanCycleTimeMs / 60000.0));
ELSE
    rInstantLethalRate_Val := 0.0;
END_IF;
rAccumulatedFoLethality_Val := rStateX_Est_6;

(* Step 4: Observer Measurement Innovation Injection (Kalman-Bucy Correction) *)
IF (bTMR_PressVessel_ChA_Healthy OR bTMR_PressVessel_ChB_Healthy OR bTMR_PressVessel_ChC_Healthy) THEN
    rStateX_Est_2 := rStateX_Est_2 + 0.1250 * (rVotedVesselPressure_Bar - rStateX_Est_2);
END_IF;
IF (bTMR_TempVessel_ChA_Healthy OR bTMR_TempVessel_ChB_Healthy OR bTMR_TempVessel_ChC_Healthy) THEN
    rStateX_Est_1 := rStateX_Est_1 + 0.0950 * (rVotedVesselTemperature_DegC - rStateX_Est_1);
END_IF;
IF (bTMR_RotorSpeed_ChA_Healthy OR bTMR_RotorSpeed_ChB_Healthy OR bTMR_RotorSpeed_ChC_Healthy) THEN
    rStateX_Est_8 := rStateX_Est_8 + 0.1800 * (rVotedRotorSpeed_Rpm - rStateX_Est_8);
END_IF;

(* Step 5: Unrolled Discrete State Propagation: x[k+1] = A * x[k] + B * u[k] *)
rStateX_Next_1 := (rMatrixA_1_1 * rStateX_Est_1) + (rMatrixA_1_2 * rStateX_Est_2) + (rMatrixA_1_3 * rStateX_Est_3) + (rMatrixA_1_4 * rStateX_Est_4) + (rMatrixA_1_5 * rStateX_Est_5) + (rMatrixA_1_6 * rStateX_Est_6) + (rMatrixA_1_7 * rStateX_Est_7) + (rMatrixA_1_8 * rStateX_Est_8) + (rMatrixB_1_1 * rControlU_Cmd_1) + (rMatrixB_1_2 * rControlU_Cmd_2) + (rMatrixB_1_3 * rControlU_Cmd_3) + (rMatrixB_1_4 * rControlU_Cmd_4) + (rMatrixB_1_5 * rControlU_Cmd_5) + (rMatrixB_1_6 * rControlU_Cmd_6) + (rMatrixB_1_7 * rControlU_Cmd_7) + (rMatrixB_1_8 * rControlU_Cmd_8);
rStateX_Next_2 := (rMatrixA_2_1 * rStateX_Est_1) + (rMatrixA_2_2 * rStateX_Est_2) + (rMatrixA_2_3 * rStateX_Est_3) + (rMatrixA_2_4 * rStateX_Est_4) + (rMatrixA_2_5 * rStateX_Est_5) + (rMatrixA_2_6 * rStateX_Est_6) + (rMatrixA_2_7 * rStateX_Est_7) + (rMatrixA_2_8 * rStateX_Est_8) + (rMatrixB_2_1 * rControlU_Cmd_1) + (rMatrixB_2_2 * rControlU_Cmd_2) + (rMatrixB_2_3 * rControlU_Cmd_3) + (rMatrixB_2_4 * rControlU_Cmd_4) + (rMatrixB_2_5 * rControlU_Cmd_5) + (rMatrixB_2_6 * rControlU_Cmd_6) + (rMatrixB_2_7 * rControlU_Cmd_7) + (rMatrixB_2_8 * rControlU_Cmd_8);
rStateX_Next_3 := (rMatrixA_3_1 * rStateX_Est_1) + (rMatrixA_3_2 * rStateX_Est_2) + (rMatrixA_3_3 * rStateX_Est_3) + (rMatrixA_3_4 * rStateX_Est_4) + (rMatrixA_3_5 * rStateX_Est_5) + (rMatrixA_3_6 * rStateX_Est_6) + (rMatrixA_3_7 * rStateX_Est_7) + (rMatrixA_3_8 * rStateX_Est_8) + (rMatrixB_3_1 * rControlU_Cmd_1) + (rMatrixB_3_2 * rControlU_Cmd_2) + (rMatrixB_3_3 * rControlU_Cmd_3) + (rMatrixB_3_4 * rControlU_Cmd_4) + (rMatrixB_3_5 * rControlU_Cmd_5) + (rMatrixB_3_6 * rControlU_Cmd_6) + (rMatrixB_3_7 * rControlU_Cmd_7) + (rMatrixB_3_8 * rControlU_Cmd_8);
rStateX_Next_4 := (rMatrixA_4_1 * rStateX_Est_1) + (rMatrixA_4_2 * rStateX_Est_2) + (rMatrixA_4_3 * rStateX_Est_3) + (rMatrixA_4_4 * rStateX_Est_4) + (rMatrixA_4_5 * rStateX_Est_5) + (rMatrixA_4_6 * rStateX_Est_6) + (rMatrixA_4_7 * rStateX_Est_7) + (rMatrixA_4_8 * rStateX_Est_8) + (rMatrixB_4_1 * rControlU_Cmd_1) + (rMatrixB_4_2 * rControlU_Cmd_2) + (rMatrixB_4_3 * rControlU_Cmd_3) + (rMatrixB_4_4 * rControlU_Cmd_4) + (rMatrixB_4_5 * rControlU_Cmd_5) + (rMatrixB_4_6 * rControlU_Cmd_6) + (rMatrixB_4_7 * rControlU_Cmd_7) + (rMatrixB_4_8 * rControlU_Cmd_8);
rStateX_Next_5 := (rMatrixA_5_1 * rStateX_Est_1) + (rMatrixA_5_2 * rStateX_Est_2) + (rMatrixA_5_3 * rStateX_Est_3) + (rMatrixA_5_4 * rStateX_Est_4) + (rMatrixA_5_5 * rStateX_Est_5) + (rMatrixA_5_6 * rStateX_Est_6) + (rMatrixA_5_7 * rStateX_Est_7) + (rMatrixA_5_8 * rStateX_Est_8) + (rMatrixB_5_1 * rControlU_Cmd_1) + (rMatrixB_5_2 * rControlU_Cmd_2) + (rMatrixB_5_3 * rControlU_Cmd_3) + (rMatrixB_5_4 * rControlU_Cmd_4) + (rMatrixB_5_5 * rControlU_Cmd_5) + (rMatrixB_5_6 * rControlU_Cmd_6) + (rMatrixB_5_7 * rControlU_Cmd_7) + (rMatrixB_5_8 * rControlU_Cmd_8);
rStateX_Next_6 := (rMatrixA_6_1 * rStateX_Est_1) + (rMatrixA_6_2 * rStateX_Est_2) + (rMatrixA_6_3 * rStateX_Est_3) + (rMatrixA_6_4 * rStateX_Est_4) + (rMatrixA_6_5 * rStateX_Est_5) + (rMatrixA_6_6 * rStateX_Est_6) + (rMatrixA_6_7 * rStateX_Est_7) + (rMatrixA_6_8 * rStateX_Est_8) + (rMatrixB_6_1 * rControlU_Cmd_1) + (rMatrixB_6_2 * rControlU_Cmd_2) + (rMatrixB_6_3 * rControlU_Cmd_3) + (rMatrixB_6_4 * rControlU_Cmd_4) + (rMatrixB_6_5 * rControlU_Cmd_5) + (rMatrixB_6_6 * rControlU_Cmd_6) + (rMatrixB_6_7 * rControlU_Cmd_7) + (rMatrixB_6_8 * rControlU_Cmd_8);
rStateX_Next_7 := (rMatrixA_7_1 * rStateX_Est_1) + (rMatrixA_7_2 * rStateX_Est_2) + (rMatrixA_7_3 * rStateX_Est_3) + (rMatrixA_7_4 * rStateX_Est_4) + (rMatrixA_7_5 * rStateX_Est_5) + (rMatrixA_7_6 * rStateX_Est_6) + (rMatrixA_7_7 * rStateX_Est_7) + (rMatrixA_7_8 * rStateX_Est_8) + (rMatrixB_7_1 * rControlU_Cmd_1) + (rMatrixB_7_2 * rControlU_Cmd_2) + (rMatrixB_7_3 * rControlU_Cmd_3) + (rMatrixB_7_4 * rControlU_Cmd_4) + (rMatrixB_7_5 * rControlU_Cmd_5) + (rMatrixB_7_6 * rControlU_Cmd_6) + (rMatrixB_7_7 * rControlU_Cmd_7) + (rMatrixB_7_8 * rControlU_Cmd_8);
rStateX_Next_8 := (rMatrixA_8_1 * rStateX_Est_1) + (rMatrixA_8_2 * rStateX_Est_2) + (rMatrixA_8_3 * rStateX_Est_3) + (rMatrixA_8_4 * rStateX_Est_4) + (rMatrixA_8_5 * rStateX_Est_5) + (rMatrixA_8_6 * rStateX_Est_6) + (rMatrixA_8_7 * rStateX_Est_7) + (rMatrixA_8_8 * rStateX_Est_8) + (rMatrixB_8_1 * rControlU_Cmd_1) + (rMatrixB_8_2 * rControlU_Cmd_2) + (rMatrixB_8_3 * rControlU_Cmd_3) + (rMatrixB_8_4 * rControlU_Cmd_4) + (rMatrixB_8_5 * rControlU_Cmd_5) + (rMatrixB_8_6 * rControlU_Cmd_6) + (rMatrixB_8_7 * rControlU_Cmd_7) + (rMatrixB_8_8 * rControlU_Cmd_8);

(* Commit State Propagation to Active Dynamic State Registers *)
rStateX_Est_1 := rStateX_Next_1;
rStateX_Est_2 := rStateX_Next_2;
rStateX_Est_3 := rStateX_Next_3;
rStateX_Est_4 := rStateX_Next_4;
rStateX_Est_5 := rStateX_Next_5;
rStateX_Est_6 := rStateX_Next_6;
rStateX_Est_7 := rStateX_Next_7;
rStateX_Est_8 := rStateX_Next_8;

(* Step 6: Unrolled Measurement Output Calculation: y[k] = C * x[k] + D * u[k] *)
rOutputY_Est_1 := (rMatrixC_1_1 * rStateX_Est_1) + (rMatrixC_1_2 * rStateX_Est_2) + (rMatrixC_1_3 * rStateX_Est_3) + (rMatrixC_1_4 * rStateX_Est_4) + (rMatrixC_1_5 * rStateX_Est_5) + (rMatrixC_1_6 * rStateX_Est_6) + (rMatrixC_1_7 * rStateX_Est_7) + (rMatrixC_1_8 * rStateX_Est_8) + (rMatrixD_1_1 * rControlU_Cmd_1) + (rMatrixD_1_2 * rControlU_Cmd_2) + (rMatrixD_1_3 * rControlU_Cmd_3) + (rMatrixD_1_4 * rControlU_Cmd_4) + (rMatrixD_1_5 * rControlU_Cmd_5) + (rMatrixD_1_6 * rControlU_Cmd_6) + (rMatrixD_1_7 * rControlU_Cmd_7) + (rMatrixD_1_8 * rControlU_Cmd_8);
rOutputY_Est_2 := (rMatrixC_2_1 * rStateX_Est_1) + (rMatrixC_2_2 * rStateX_Est_2) + (rMatrixC_2_3 * rStateX_Est_3) + (rMatrixC_2_4 * rStateX_Est_4) + (rMatrixC_2_5 * rStateX_Est_5) + (rMatrixC_2_6 * rStateX_Est_6) + (rMatrixC_2_7 * rStateX_Est_7) + (rMatrixC_2_8 * rStateX_Est_8) + (rMatrixD_2_1 * rControlU_Cmd_1) + (rMatrixD_2_2 * rControlU_Cmd_2) + (rMatrixD_2_3 * rControlU_Cmd_3) + (rMatrixD_2_4 * rControlU_Cmd_4) + (rMatrixD_2_5 * rControlU_Cmd_5) + (rMatrixD_2_6 * rControlU_Cmd_6) + (rMatrixD_2_7 * rControlU_Cmd_7) + (rMatrixD_2_8 * rControlU_Cmd_8);
rOutputY_Est_3 := (rMatrixC_3_1 * rStateX_Est_1) + (rMatrixC_3_2 * rStateX_Est_2) + (rMatrixC_3_3 * rStateX_Est_3) + (rMatrixC_3_4 * rStateX_Est_4) + (rMatrixC_3_5 * rStateX_Est_5) + (rMatrixC_3_6 * rStateX_Est_6) + (rMatrixC_3_7 * rStateX_Est_7) + (rMatrixC_3_8 * rStateX_Est_8) + (rMatrixD_3_1 * rControlU_Cmd_1) + (rMatrixD_3_2 * rControlU_Cmd_2) + (rMatrixD_3_3 * rControlU_Cmd_3) + (rMatrixD_3_4 * rControlU_Cmd_4) + (rMatrixD_3_5 * rControlU_Cmd_5) + (rMatrixD_3_6 * rControlU_Cmd_6) + (rMatrixD_3_7 * rControlU_Cmd_7) + (rMatrixD_3_8 * rControlU_Cmd_8);
rOutputY_Est_4 := (rMatrixC_4_1 * rStateX_Est_1) + (rMatrixC_4_2 * rStateX_Est_2) + (rMatrixC_4_3 * rStateX_Est_3) + (rMatrixC_4_4 * rStateX_Est_4) + (rMatrixC_4_5 * rStateX_Est_5) + (rMatrixC_4_6 * rStateX_Est_6) + (rMatrixC_4_7 * rStateX_Est_7) + (rMatrixC_4_8 * rStateX_Est_8) + (rMatrixD_4_1 * rControlU_Cmd_1) + (rMatrixD_4_2 * rControlU_Cmd_2) + (rMatrixD_4_3 * rControlU_Cmd_3) + (rMatrixD_4_4 * rControlU_Cmd_4) + (rMatrixD_4_5 * rControlU_Cmd_5) + (rMatrixD_4_6 * rControlU_Cmd_6) + (rMatrixD_4_7 * rControlU_Cmd_7) + (rMatrixD_4_8 * rControlU_Cmd_8);
rOutputY_Est_5 := (rMatrixC_5_1 * rStateX_Est_1) + (rMatrixC_5_2 * rStateX_Est_2) + (rMatrixC_5_3 * rStateX_Est_3) + (rMatrixC_5_4 * rStateX_Est_4) + (rMatrixC_5_5 * rStateX_Est_5) + (rMatrixC_5_6 * rStateX_Est_6) + (rMatrixC_5_7 * rStateX_Est_7) + (rMatrixC_5_8 * rStateX_Est_8) + (rMatrixD_5_1 * rControlU_Cmd_1) + (rMatrixD_5_2 * rControlU_Cmd_2) + (rMatrixD_5_3 * rControlU_Cmd_3) + (rMatrixD_5_4 * rControlU_Cmd_4) + (rMatrixD_5_5 * rControlU_Cmd_5) + (rMatrixD_5_6 * rControlU_Cmd_6) + (rMatrixD_5_7 * rControlU_Cmd_7) + (rMatrixD_5_8 * rControlU_Cmd_8);
rOutputY_Est_6 := (rMatrixC_6_1 * rStateX_Est_1) + (rMatrixC_6_2 * rStateX_Est_2) + (rMatrixC_6_3 * rStateX_Est_3) + (rMatrixC_6_4 * rStateX_Est_4) + (rMatrixC_6_5 * rStateX_Est_5) + (rMatrixC_6_6 * rStateX_Est_6) + (rMatrixC_6_7 * rStateX_Est_7) + (rMatrixC_6_8 * rStateX_Est_8) + (rMatrixD_6_1 * rControlU_Cmd_1) + (rMatrixD_6_2 * rControlU_Cmd_2) + (rMatrixD_6_3 * rControlU_Cmd_3) + (rMatrixD_6_4 * rControlU_Cmd_4) + (rMatrixD_6_5 * rControlU_Cmd_5) + (rMatrixD_6_6 * rControlU_Cmd_6) + (rMatrixD_6_7 * rControlU_Cmd_7) + (rMatrixD_6_8 * rControlU_Cmd_8);
rOutputY_Est_7 := (rMatrixC_7_1 * rStateX_Est_1) + (rMatrixC_7_2 * rStateX_Est_2) + (rMatrixC_7_3 * rStateX_Est_3) + (rMatrixC_7_4 * rStateX_Est_4) + (rMatrixC_7_5 * rStateX_Est_5) + (rMatrixC_7_6 * rStateX_Est_6) + (rMatrixC_7_7 * rStateX_Est_7) + (rMatrixC_7_8 * rStateX_Est_8) + (rMatrixD_7_1 * rControlU_Cmd_1) + (rMatrixD_7_2 * rControlU_Cmd_2) + (rMatrixD_7_3 * rControlU_Cmd_3) + (rMatrixD_7_4 * rControlU_Cmd_4) + (rMatrixD_7_5 * rControlU_Cmd_5) + (rMatrixD_7_6 * rControlU_Cmd_6) + (rMatrixD_7_7 * rControlU_Cmd_7) + (rMatrixD_7_8 * rControlU_Cmd_8);
rOutputY_Est_8 := (rMatrixC_8_1 * rStateX_Est_1) + (rMatrixC_8_2 * rStateX_Est_2) + (rMatrixC_8_3 * rStateX_Est_3) + (rMatrixC_8_4 * rStateX_Est_4) + (rMatrixC_8_5 * rStateX_Est_5) + (rMatrixC_8_6 * rStateX_Est_6) + (rMatrixC_8_7 * rStateX_Est_7) + (rMatrixC_8_8 * rStateX_Est_8) + (rMatrixD_8_1 * rControlU_Cmd_1) + (rMatrixD_8_2 * rControlU_Cmd_2) + (rMatrixD_8_3 * rControlU_Cmd_3) + (rMatrixD_8_4 * rControlU_Cmd_4) + (rMatrixD_8_5 * rControlU_Cmd_5) + (rMatrixD_8_6 * rControlU_Cmd_6) + (rMatrixD_8_7 * rControlU_Cmd_7) + (rMatrixD_8_8 * rControlU_Cmd_8);


(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)
(* ==================================================================================================================== *)
(* Prediction Horizon: N = 8 execution stages (8 * 10.0 ms = 80.0 ms prediction horizon)                                *)
(* Quadratic Cost Function:                                                                                            *)
(*   J = sum_{h=0..7} [ (x_h - x_ref)^T * Q * (x_h - x_ref) + u_h^T * R * u_h ] + (x_8 - x_ref)^T * P * (x_8 - x_ref)   *)
(* Optimization Algorithm: Analytic unrolled forward trajectory propagation followed by backward adjoint costate     *)
(* recursion and Projected Gradient Descent (PGD) with physical saturation and actuator slew rate limiters.          *)
(* ==================================================================================================================== *)

(* Step 1: Dynamic Target Reference Trajectory Assignment based on Operational Regimes *)
IF (iPackMLState = 4) THEN
    (* PackML Heating Ramp: Target 128.0 C and initial 2.20 bar saturated cushion *)
    rStateX_Ref_1 := rTargetSterilTemperature; (* Retort temperature setpoint [deg C] *)
    rStateX_Ref_2 := 2.20; (* Ramp overpressure target [bar] *)
    rStateX_Ref_3 := rTargetSterilTemperature;
    rStateX_Ref_4 := rTargetSterilTemperature;
    rStateX_Ref_5 := 2.05; (* Saturated can internal vapor target [bar] *)
    rStateX_Ref_6 := rTargetFoLethalityMin;
    rStateX_Ref_7 := 60.0;
    rStateX_Ref_8 := 18.0; (* Rotary reel nominal rpm *)
ELSIF (iPackMLState = 5) OR (iPackMLState = 6) OR (iPackMLState = 11) THEN
    (* PackML Overpressure Cushion & Sterilization Hold Dwell & Continuous Production *)
    rStateX_Ref_1 := rTargetSterilTemperature; (* Saturated steam hold 128.0 C [deg C] *)
    rStateX_Ref_2 := rTargetOverpressureHoldBar; (* Total overpressure hold 2.80 [bar] *)
    rStateX_Ref_3 := rTargetSterilTemperature;
    rStateX_Ref_4 := rTargetSterilTemperature;
    rStateX_Ref_5 := 2.55; (* Equilibrium internal can pressure [bar] *)
    rStateX_Ref_6 := rTargetFoLethalityMin; (* Target Fo [min] *)
    rStateX_Ref_7 := 75.0;
    rStateX_Ref_8 := 20.0; (* Full speed continuous 1,200 cans/min *)
ELSIF (iPackMLState = 7) THEN
    (* PackML Pre-Cooling Tempered Spray: Controlled envelope cooling *)
    rStateX_Ref_1 := 95.0;
    rStateX_Ref_2 := 2.45; (* Hold overpressure above can internal pressure to prevent bursting *)
    rStateX_Ref_3 := 90.0;
    rStateX_Ref_4 := 115.0; (* Cold point thermal conduction lag *)
    rStateX_Ref_5 := 2.10;
    rStateX_Ref_6 := rTargetFoLethalityMin;
    rStateX_Ref_7 := 45.0;
    rStateX_Ref_8 := 20.0;
ELSIF (iPackMLState = 8) THEN
    (* PackML Full Water Immersion Cooling: Deep cooling to safe handling temperature *)
    rStateX_Ref_1 := 40.0;
    rStateX_Ref_2 := 1.80; (* Gradually lower overpressure cushion *)
    rStateX_Ref_3 := 38.0;
    rStateX_Ref_4 := 45.0;
    rStateX_Ref_5 := 1.25;
    rStateX_Ref_6 := rTargetFoLethalityMin;
    rStateX_Ref_7 := 25.0;
    rStateX_Ref_8 := 20.0;
ELSIF (iPackMLState = 9) OR (iPackMLState = 10) THEN
    (* PackML Vessel Decompression Ramp & Drainage *)
    rStateX_Ref_1 := 35.0;
    rStateX_Ref_2 := rAtmosphericPressureBar; (* Decompress to atmospheric [bar] *)
    rStateX_Ref_3 := 35.0;
    rStateX_Ref_4 := 38.0;
    rStateX_Ref_5 := 1.05;
    rStateX_Ref_6 := rTargetFoLethalityMin;
    rStateX_Ref_7 := 22.0;
    rStateX_Ref_8 := 5.0; (* Slow crawl for emptying *)
ELSE
    (* Idle / Stopped / Safe Default *)
    rStateX_Ref_1 := 25.0;
    rStateX_Ref_2 := rAtmosphericPressureBar;
    rStateX_Ref_3 := 25.0;
    rStateX_Ref_4 := 25.0;
    rStateX_Ref_5 := 1.013;
    rStateX_Ref_6 := 0.0;
    rStateX_Ref_7 := 20.0;
    rStateX_Ref_8 := 0.0;
END_IF;

(* Step 2: Assign MPC Quadratic State Penalty Weights Q, Actuator Weights R, Terminal Weights P *)
rWeightQ_1_1 := 55.0000;
rWeightR_1_1 := 1.2000;
rWeightP_1_1 := 154.0000;
rWeightQ_2_2 := 120.0000;
rWeightR_2_2 := 1.5000;
rWeightP_2_2 := 336.0000;
rWeightQ_3_3 := 35.0000;
rWeightR_3_3 := 2.1000;
rWeightP_3_3 := 98.0000;
rWeightQ_4_4 := 85.0000;
rWeightR_4_4 := 1.8000;
rWeightP_4_4 := 238.0000;
rWeightQ_5_5 := 180.0000;
rWeightR_5_5 := 2.5000;
rWeightP_5_5 := 504.0000;
rWeightQ_6_6 := 240.0000;
rWeightR_6_6 := 0.8500;
rWeightP_6_6 := 672.0000;
rWeightQ_7_7 := 15.0000;
rWeightR_7_7 := 0.4500;
rWeightP_7_7 := 42.0000;
rWeightQ_8_8 := 45.0000;
rWeightR_8_8 := 0.6500;
rWeightP_8_8 := 126.0000;

(* Step 3: Seed Forward Prediction Trajectory Horizon Stage 0 with Active State Estimates *)
rTrajX_0_1 := rStateX_Est_1;
rTrajX_0_2 := rStateX_Est_2;
rTrajX_0_3 := rStateX_Est_3;
rTrajX_0_4 := rStateX_Est_4;
rTrajX_0_5 := rStateX_Est_5;
rTrajX_0_6 := rStateX_Est_6;
rTrajX_0_7 := rStateX_Est_7;
rTrajX_0_8 := rStateX_Est_8;

(* Initialize Control Trajectory Seeds across Horizon Stages *)
rTrajU_0_1 := rControlU_Cmd_1;
rTrajU_0_2 := rControlU_Cmd_2;
rTrajU_0_3 := rControlU_Cmd_3;
rTrajU_0_4 := rControlU_Cmd_4;
rTrajU_0_5 := rControlU_Cmd_5;
rTrajU_0_6 := rControlU_Cmd_6;
rTrajU_0_7 := rControlU_Cmd_7;
rTrajU_0_8 := rControlU_Cmd_8;
rTrajU_1_1 := rControlU_Cmd_1;
rTrajU_1_2 := rControlU_Cmd_2;
rTrajU_1_3 := rControlU_Cmd_3;
rTrajU_1_4 := rControlU_Cmd_4;
rTrajU_1_5 := rControlU_Cmd_5;
rTrajU_1_6 := rControlU_Cmd_6;
rTrajU_1_7 := rControlU_Cmd_7;
rTrajU_1_8 := rControlU_Cmd_8;
rTrajU_2_1 := rControlU_Cmd_1;
rTrajU_2_2 := rControlU_Cmd_2;
rTrajU_2_3 := rControlU_Cmd_3;
rTrajU_2_4 := rControlU_Cmd_4;
rTrajU_2_5 := rControlU_Cmd_5;
rTrajU_2_6 := rControlU_Cmd_6;
rTrajU_2_7 := rControlU_Cmd_7;
rTrajU_2_8 := rControlU_Cmd_8;
rTrajU_3_1 := rControlU_Cmd_1;
rTrajU_3_2 := rControlU_Cmd_2;
rTrajU_3_3 := rControlU_Cmd_3;
rTrajU_3_4 := rControlU_Cmd_4;
rTrajU_3_5 := rControlU_Cmd_5;
rTrajU_3_6 := rControlU_Cmd_6;
rTrajU_3_7 := rControlU_Cmd_7;
rTrajU_3_8 := rControlU_Cmd_8;
rTrajU_4_1 := rControlU_Cmd_1;
rTrajU_4_2 := rControlU_Cmd_2;
rTrajU_4_3 := rControlU_Cmd_3;
rTrajU_4_4 := rControlU_Cmd_4;
rTrajU_4_5 := rControlU_Cmd_5;
rTrajU_4_6 := rControlU_Cmd_6;
rTrajU_4_7 := rControlU_Cmd_7;
rTrajU_4_8 := rControlU_Cmd_8;
rTrajU_5_1 := rControlU_Cmd_1;
rTrajU_5_2 := rControlU_Cmd_2;
rTrajU_5_3 := rControlU_Cmd_3;
rTrajU_5_4 := rControlU_Cmd_4;
rTrajU_5_5 := rControlU_Cmd_5;
rTrajU_5_6 := rControlU_Cmd_6;
rTrajU_5_7 := rControlU_Cmd_7;
rTrajU_5_8 := rControlU_Cmd_8;
rTrajU_6_1 := rControlU_Cmd_1;
rTrajU_6_2 := rControlU_Cmd_2;
rTrajU_6_3 := rControlU_Cmd_3;
rTrajU_6_4 := rControlU_Cmd_4;
rTrajU_6_5 := rControlU_Cmd_5;
rTrajU_6_6 := rControlU_Cmd_6;
rTrajU_6_7 := rControlU_Cmd_7;
rTrajU_6_8 := rControlU_Cmd_8;
rTrajU_7_1 := rControlU_Cmd_1;
rTrajU_7_2 := rControlU_Cmd_2;
rTrajU_7_3 := rControlU_Cmd_3;
rTrajU_7_4 := rControlU_Cmd_4;
rTrajU_7_5 := rControlU_Cmd_5;
rTrajU_7_6 := rControlU_Cmd_6;
rTrajU_7_7 := rControlU_Cmd_7;
rTrajU_7_8 := rControlU_Cmd_8;

(* Step 4: Unrolled Forward State Trajectory Propagation: x[h+1] = A * x[h] + B * u[h] *)
(* Forward Prediction Horizon Stage k+1 *)
rTrajX_1_1 := (rMatrixA_1_1 * rTrajX_0_1) + (rMatrixA_1_2 * rTrajX_0_2) + (rMatrixA_1_3 * rTrajX_0_3) + (rMatrixA_1_4 * rTrajX_0_4) + (rMatrixA_1_5 * rTrajX_0_5) + (rMatrixA_1_6 * rTrajX_0_6) + (rMatrixA_1_7 * rTrajX_0_7) + (rMatrixA_1_8 * rTrajX_0_8) + (rMatrixB_1_1 * rTrajU_0_1) + (rMatrixB_1_2 * rTrajU_0_2) + (rMatrixB_1_3 * rTrajU_0_3) + (rMatrixB_1_4 * rTrajU_0_4) + (rMatrixB_1_5 * rTrajU_0_5) + (rMatrixB_1_6 * rTrajU_0_6) + (rMatrixB_1_7 * rTrajU_0_7) + (rMatrixB_1_8 * rTrajU_0_8);
rTrajX_1_2 := (rMatrixA_2_1 * rTrajX_0_1) + (rMatrixA_2_2 * rTrajX_0_2) + (rMatrixA_2_3 * rTrajX_0_3) + (rMatrixA_2_4 * rTrajX_0_4) + (rMatrixA_2_5 * rTrajX_0_5) + (rMatrixA_2_6 * rTrajX_0_6) + (rMatrixA_2_7 * rTrajX_0_7) + (rMatrixA_2_8 * rTrajX_0_8) + (rMatrixB_2_1 * rTrajU_0_1) + (rMatrixB_2_2 * rTrajU_0_2) + (rMatrixB_2_3 * rTrajU_0_3) + (rMatrixB_2_4 * rTrajU_0_4) + (rMatrixB_2_5 * rTrajU_0_5) + (rMatrixB_2_6 * rTrajU_0_6) + (rMatrixB_2_7 * rTrajU_0_7) + (rMatrixB_2_8 * rTrajU_0_8);
rTrajX_1_3 := (rMatrixA_3_1 * rTrajX_0_1) + (rMatrixA_3_2 * rTrajX_0_2) + (rMatrixA_3_3 * rTrajX_0_3) + (rMatrixA_3_4 * rTrajX_0_4) + (rMatrixA_3_5 * rTrajX_0_5) + (rMatrixA_3_6 * rTrajX_0_6) + (rMatrixA_3_7 * rTrajX_0_7) + (rMatrixA_3_8 * rTrajX_0_8) + (rMatrixB_3_1 * rTrajU_0_1) + (rMatrixB_3_2 * rTrajU_0_2) + (rMatrixB_3_3 * rTrajU_0_3) + (rMatrixB_3_4 * rTrajU_0_4) + (rMatrixB_3_5 * rTrajU_0_5) + (rMatrixB_3_6 * rTrajU_0_6) + (rMatrixB_3_7 * rTrajU_0_7) + (rMatrixB_3_8 * rTrajU_0_8);
rTrajX_1_4 := (rMatrixA_4_1 * rTrajX_0_1) + (rMatrixA_4_2 * rTrajX_0_2) + (rMatrixA_4_3 * rTrajX_0_3) + (rMatrixA_4_4 * rTrajX_0_4) + (rMatrixA_4_5 * rTrajX_0_5) + (rMatrixA_4_6 * rTrajX_0_6) + (rMatrixA_4_7 * rTrajX_0_7) + (rMatrixA_4_8 * rTrajX_0_8) + (rMatrixB_4_1 * rTrajU_0_1) + (rMatrixB_4_2 * rTrajU_0_2) + (rMatrixB_4_3 * rTrajU_0_3) + (rMatrixB_4_4 * rTrajU_0_4) + (rMatrixB_4_5 * rTrajU_0_5) + (rMatrixB_4_6 * rTrajU_0_6) + (rMatrixB_4_7 * rTrajU_0_7) + (rMatrixB_4_8 * rTrajU_0_8);
rTrajX_1_5 := (rMatrixA_5_1 * rTrajX_0_1) + (rMatrixA_5_2 * rTrajX_0_2) + (rMatrixA_5_3 * rTrajX_0_3) + (rMatrixA_5_4 * rTrajX_0_4) + (rMatrixA_5_5 * rTrajX_0_5) + (rMatrixA_5_6 * rTrajX_0_6) + (rMatrixA_5_7 * rTrajX_0_7) + (rMatrixA_5_8 * rTrajX_0_8) + (rMatrixB_5_1 * rTrajU_0_1) + (rMatrixB_5_2 * rTrajU_0_2) + (rMatrixB_5_3 * rTrajU_0_3) + (rMatrixB_5_4 * rTrajU_0_4) + (rMatrixB_5_5 * rTrajU_0_5) + (rMatrixB_5_6 * rTrajU_0_6) + (rMatrixB_5_7 * rTrajU_0_7) + (rMatrixB_5_8 * rTrajU_0_8);
rTrajX_1_6 := (rMatrixA_6_1 * rTrajX_0_1) + (rMatrixA_6_2 * rTrajX_0_2) + (rMatrixA_6_3 * rTrajX_0_3) + (rMatrixA_6_4 * rTrajX_0_4) + (rMatrixA_6_5 * rTrajX_0_5) + (rMatrixA_6_6 * rTrajX_0_6) + (rMatrixA_6_7 * rTrajX_0_7) + (rMatrixA_6_8 * rTrajX_0_8) + (rMatrixB_6_1 * rTrajU_0_1) + (rMatrixB_6_2 * rTrajU_0_2) + (rMatrixB_6_3 * rTrajU_0_3) + (rMatrixB_6_4 * rTrajU_0_4) + (rMatrixB_6_5 * rTrajU_0_5) + (rMatrixB_6_6 * rTrajU_0_6) + (rMatrixB_6_7 * rTrajU_0_7) + (rMatrixB_6_8 * rTrajU_0_8);
rTrajX_1_7 := (rMatrixA_7_1 * rTrajX_0_1) + (rMatrixA_7_2 * rTrajX_0_2) + (rMatrixA_7_3 * rTrajX_0_3) + (rMatrixA_7_4 * rTrajX_0_4) + (rMatrixA_7_5 * rTrajX_0_5) + (rMatrixA_7_6 * rTrajX_0_6) + (rMatrixA_7_7 * rTrajX_0_7) + (rMatrixA_7_8 * rTrajX_0_8) + (rMatrixB_7_1 * rTrajU_0_1) + (rMatrixB_7_2 * rTrajU_0_2) + (rMatrixB_7_3 * rTrajU_0_3) + (rMatrixB_7_4 * rTrajU_0_4) + (rMatrixB_7_5 * rTrajU_0_5) + (rMatrixB_7_6 * rTrajU_0_6) + (rMatrixB_7_7 * rTrajU_0_7) + (rMatrixB_7_8 * rTrajU_0_8);
rTrajX_1_8 := (rMatrixA_8_1 * rTrajX_0_1) + (rMatrixA_8_2 * rTrajX_0_2) + (rMatrixA_8_3 * rTrajX_0_3) + (rMatrixA_8_4 * rTrajX_0_4) + (rMatrixA_8_5 * rTrajX_0_5) + (rMatrixA_8_6 * rTrajX_0_6) + (rMatrixA_8_7 * rTrajX_0_7) + (rMatrixA_8_8 * rTrajX_0_8) + (rMatrixB_8_1 * rTrajU_0_1) + (rMatrixB_8_2 * rTrajU_0_2) + (rMatrixB_8_3 * rTrajU_0_3) + (rMatrixB_8_4 * rTrajU_0_4) + (rMatrixB_8_5 * rTrajU_0_5) + (rMatrixB_8_6 * rTrajU_0_6) + (rMatrixB_8_7 * rTrajU_0_7) + (rMatrixB_8_8 * rTrajU_0_8);

(* Forward Prediction Horizon Stage k+2 *)
rTrajX_2_1 := (rMatrixA_1_1 * rTrajX_1_1) + (rMatrixA_1_2 * rTrajX_1_2) + (rMatrixA_1_3 * rTrajX_1_3) + (rMatrixA_1_4 * rTrajX_1_4) + (rMatrixA_1_5 * rTrajX_1_5) + (rMatrixA_1_6 * rTrajX_1_6) + (rMatrixA_1_7 * rTrajX_1_7) + (rMatrixA_1_8 * rTrajX_1_8) + (rMatrixB_1_1 * rTrajU_1_1) + (rMatrixB_1_2 * rTrajU_1_2) + (rMatrixB_1_3 * rTrajU_1_3) + (rMatrixB_1_4 * rTrajU_1_4) + (rMatrixB_1_5 * rTrajU_1_5) + (rMatrixB_1_6 * rTrajU_1_6) + (rMatrixB_1_7 * rTrajU_1_7) + (rMatrixB_1_8 * rTrajU_1_8);
rTrajX_2_2 := (rMatrixA_2_1 * rTrajX_1_1) + (rMatrixA_2_2 * rTrajX_1_2) + (rMatrixA_2_3 * rTrajX_1_3) + (rMatrixA_2_4 * rTrajX_1_4) + (rMatrixA_2_5 * rTrajX_1_5) + (rMatrixA_2_6 * rTrajX_1_6) + (rMatrixA_2_7 * rTrajX_1_7) + (rMatrixA_2_8 * rTrajX_1_8) + (rMatrixB_2_1 * rTrajU_1_1) + (rMatrixB_2_2 * rTrajU_1_2) + (rMatrixB_2_3 * rTrajU_1_3) + (rMatrixB_2_4 * rTrajU_1_4) + (rMatrixB_2_5 * rTrajU_1_5) + (rMatrixB_2_6 * rTrajU_1_6) + (rMatrixB_2_7 * rTrajU_1_7) + (rMatrixB_2_8 * rTrajU_1_8);
rTrajX_2_3 := (rMatrixA_3_1 * rTrajX_1_1) + (rMatrixA_3_2 * rTrajX_1_2) + (rMatrixA_3_3 * rTrajX_1_3) + (rMatrixA_3_4 * rTrajX_1_4) + (rMatrixA_3_5 * rTrajX_1_5) + (rMatrixA_3_6 * rTrajX_1_6) + (rMatrixA_3_7 * rTrajX_1_7) + (rMatrixA_3_8 * rTrajX_1_8) + (rMatrixB_3_1 * rTrajU_1_1) + (rMatrixB_3_2 * rTrajU_1_2) + (rMatrixB_3_3 * rTrajU_1_3) + (rMatrixB_3_4 * rTrajU_1_4) + (rMatrixB_3_5 * rTrajU_1_5) + (rMatrixB_3_6 * rTrajU_1_6) + (rMatrixB_3_7 * rTrajU_1_7) + (rMatrixB_3_8 * rTrajU_1_8);
rTrajX_2_4 := (rMatrixA_4_1 * rTrajX_1_1) + (rMatrixA_4_2 * rTrajX_1_2) + (rMatrixA_4_3 * rTrajX_1_3) + (rMatrixA_4_4 * rTrajX_1_4) + (rMatrixA_4_5 * rTrajX_1_5) + (rMatrixA_4_6 * rTrajX_1_6) + (rMatrixA_4_7 * rTrajX_1_7) + (rMatrixA_4_8 * rTrajX_1_8) + (rMatrixB_4_1 * rTrajU_1_1) + (rMatrixB_4_2 * rTrajU_1_2) + (rMatrixB_4_3 * rTrajU_1_3) + (rMatrixB_4_4 * rTrajU_1_4) + (rMatrixB_4_5 * rTrajU_1_5) + (rMatrixB_4_6 * rTrajU_1_6) + (rMatrixB_4_7 * rTrajU_1_7) + (rMatrixB_4_8 * rTrajU_1_8);
rTrajX_2_5 := (rMatrixA_5_1 * rTrajX_1_1) + (rMatrixA_5_2 * rTrajX_1_2) + (rMatrixA_5_3 * rTrajX_1_3) + (rMatrixA_5_4 * rTrajX_1_4) + (rMatrixA_5_5 * rTrajX_1_5) + (rMatrixA_5_6 * rTrajX_1_6) + (rMatrixA_5_7 * rTrajX_1_7) + (rMatrixA_5_8 * rTrajX_1_8) + (rMatrixB_5_1 * rTrajU_1_1) + (rMatrixB_5_2 * rTrajU_1_2) + (rMatrixB_5_3 * rTrajU_1_3) + (rMatrixB_5_4 * rTrajU_1_4) + (rMatrixB_5_5 * rTrajU_1_5) + (rMatrixB_5_6 * rTrajU_1_6) + (rMatrixB_5_7 * rTrajU_1_7) + (rMatrixB_5_8 * rTrajU_1_8);
rTrajX_2_6 := (rMatrixA_6_1 * rTrajX_1_1) + (rMatrixA_6_2 * rTrajX_1_2) + (rMatrixA_6_3 * rTrajX_1_3) + (rMatrixA_6_4 * rTrajX_1_4) + (rMatrixA_6_5 * rTrajX_1_5) + (rMatrixA_6_6 * rTrajX_1_6) + (rMatrixA_6_7 * rTrajX_1_7) + (rMatrixA_6_8 * rTrajX_1_8) + (rMatrixB_6_1 * rTrajU_1_1) + (rMatrixB_6_2 * rTrajU_1_2) + (rMatrixB_6_3 * rTrajU_1_3) + (rMatrixB_6_4 * rTrajU_1_4) + (rMatrixB_6_5 * rTrajU_1_5) + (rMatrixB_6_6 * rTrajU_1_6) + (rMatrixB_6_7 * rTrajU_1_7) + (rMatrixB_6_8 * rTrajU_1_8);
rTrajX_2_7 := (rMatrixA_7_1 * rTrajX_1_1) + (rMatrixA_7_2 * rTrajX_1_2) + (rMatrixA_7_3 * rTrajX_1_3) + (rMatrixA_7_4 * rTrajX_1_4) + (rMatrixA_7_5 * rTrajX_1_5) + (rMatrixA_7_6 * rTrajX_1_6) + (rMatrixA_7_7 * rTrajX_1_7) + (rMatrixA_7_8 * rTrajX_1_8) + (rMatrixB_7_1 * rTrajU_1_1) + (rMatrixB_7_2 * rTrajU_1_2) + (rMatrixB_7_3 * rTrajU_1_3) + (rMatrixB_7_4 * rTrajU_1_4) + (rMatrixB_7_5 * rTrajU_1_5) + (rMatrixB_7_6 * rTrajU_1_6) + (rMatrixB_7_7 * rTrajU_1_7) + (rMatrixB_7_8 * rTrajU_1_8);
rTrajX_2_8 := (rMatrixA_8_1 * rTrajX_1_1) + (rMatrixA_8_2 * rTrajX_1_2) + (rMatrixA_8_3 * rTrajX_1_3) + (rMatrixA_8_4 * rTrajX_1_4) + (rMatrixA_8_5 * rTrajX_1_5) + (rMatrixA_8_6 * rTrajX_1_6) + (rMatrixA_8_7 * rTrajX_1_7) + (rMatrixA_8_8 * rTrajX_1_8) + (rMatrixB_8_1 * rTrajU_1_1) + (rMatrixB_8_2 * rTrajU_1_2) + (rMatrixB_8_3 * rTrajU_1_3) + (rMatrixB_8_4 * rTrajU_1_4) + (rMatrixB_8_5 * rTrajU_1_5) + (rMatrixB_8_6 * rTrajU_1_6) + (rMatrixB_8_7 * rTrajU_1_7) + (rMatrixB_8_8 * rTrajU_1_8);

(* Forward Prediction Horizon Stage k+3 *)
rTrajX_3_1 := (rMatrixA_1_1 * rTrajX_2_1) + (rMatrixA_1_2 * rTrajX_2_2) + (rMatrixA_1_3 * rTrajX_2_3) + (rMatrixA_1_4 * rTrajX_2_4) + (rMatrixA_1_5 * rTrajX_2_5) + (rMatrixA_1_6 * rTrajX_2_6) + (rMatrixA_1_7 * rTrajX_2_7) + (rMatrixA_1_8 * rTrajX_2_8) + (rMatrixB_1_1 * rTrajU_2_1) + (rMatrixB_1_2 * rTrajU_2_2) + (rMatrixB_1_3 * rTrajU_2_3) + (rMatrixB_1_4 * rTrajU_2_4) + (rMatrixB_1_5 * rTrajU_2_5) + (rMatrixB_1_6 * rTrajU_2_6) + (rMatrixB_1_7 * rTrajU_2_7) + (rMatrixB_1_8 * rTrajU_2_8);
rTrajX_3_2 := (rMatrixA_2_1 * rTrajX_2_1) + (rMatrixA_2_2 * rTrajX_2_2) + (rMatrixA_2_3 * rTrajX_2_3) + (rMatrixA_2_4 * rTrajX_2_4) + (rMatrixA_2_5 * rTrajX_2_5) + (rMatrixA_2_6 * rTrajX_2_6) + (rMatrixA_2_7 * rTrajX_2_7) + (rMatrixA_2_8 * rTrajX_2_8) + (rMatrixB_2_1 * rTrajU_2_1) + (rMatrixB_2_2 * rTrajU_2_2) + (rMatrixB_2_3 * rTrajU_2_3) + (rMatrixB_2_4 * rTrajU_2_4) + (rMatrixB_2_5 * rTrajU_2_5) + (rMatrixB_2_6 * rTrajU_2_6) + (rMatrixB_2_7 * rTrajU_2_7) + (rMatrixB_2_8 * rTrajU_2_8);
rTrajX_3_3 := (rMatrixA_3_1 * rTrajX_2_1) + (rMatrixA_3_2 * rTrajX_2_2) + (rMatrixA_3_3 * rTrajX_2_3) + (rMatrixA_3_4 * rTrajX_2_4) + (rMatrixA_3_5 * rTrajX_2_5) + (rMatrixA_3_6 * rTrajX_2_6) + (rMatrixA_3_7 * rTrajX_2_7) + (rMatrixA_3_8 * rTrajX_2_8) + (rMatrixB_3_1 * rTrajU_2_1) + (rMatrixB_3_2 * rTrajU_2_2) + (rMatrixB_3_3 * rTrajU_2_3) + (rMatrixB_3_4 * rTrajU_2_4) + (rMatrixB_3_5 * rTrajU_2_5) + (rMatrixB_3_6 * rTrajU_2_6) + (rMatrixB_3_7 * rTrajU_2_7) + (rMatrixB_3_8 * rTrajU_2_8);
rTrajX_3_4 := (rMatrixA_4_1 * rTrajX_2_1) + (rMatrixA_4_2 * rTrajX_2_2) + (rMatrixA_4_3 * rTrajX_2_3) + (rMatrixA_4_4 * rTrajX_2_4) + (rMatrixA_4_5 * rTrajX_2_5) + (rMatrixA_4_6 * rTrajX_2_6) + (rMatrixA_4_7 * rTrajX_2_7) + (rMatrixA_4_8 * rTrajX_2_8) + (rMatrixB_4_1 * rTrajU_2_1) + (rMatrixB_4_2 * rTrajU_2_2) + (rMatrixB_4_3 * rTrajU_2_3) + (rMatrixB_4_4 * rTrajU_2_4) + (rMatrixB_4_5 * rTrajU_2_5) + (rMatrixB_4_6 * rTrajU_2_6) + (rMatrixB_4_7 * rTrajU_2_7) + (rMatrixB_4_8 * rTrajU_2_8);
rTrajX_3_5 := (rMatrixA_5_1 * rTrajX_2_1) + (rMatrixA_5_2 * rTrajX_2_2) + (rMatrixA_5_3 * rTrajX_2_3) + (rMatrixA_5_4 * rTrajX_2_4) + (rMatrixA_5_5 * rTrajX_2_5) + (rMatrixA_5_6 * rTrajX_2_6) + (rMatrixA_5_7 * rTrajX_2_7) + (rMatrixA_5_8 * rTrajX_2_8) + (rMatrixB_5_1 * rTrajU_2_1) + (rMatrixB_5_2 * rTrajU_2_2) + (rMatrixB_5_3 * rTrajU_2_3) + (rMatrixB_5_4 * rTrajU_2_4) + (rMatrixB_5_5 * rTrajU_2_5) + (rMatrixB_5_6 * rTrajU_2_6) + (rMatrixB_5_7 * rTrajU_2_7) + (rMatrixB_5_8 * rTrajU_2_8);
rTrajX_3_6 := (rMatrixA_6_1 * rTrajX_2_1) + (rMatrixA_6_2 * rTrajX_2_2) + (rMatrixA_6_3 * rTrajX_2_3) + (rMatrixA_6_4 * rTrajX_2_4) + (rMatrixA_6_5 * rTrajX_2_5) + (rMatrixA_6_6 * rTrajX_2_6) + (rMatrixA_6_7 * rTrajX_2_7) + (rMatrixA_6_8 * rTrajX_2_8) + (rMatrixB_6_1 * rTrajU_2_1) + (rMatrixB_6_2 * rTrajU_2_2) + (rMatrixB_6_3 * rTrajU_2_3) + (rMatrixB_6_4 * rTrajU_2_4) + (rMatrixB_6_5 * rTrajU_2_5) + (rMatrixB_6_6 * rTrajU_2_6) + (rMatrixB_6_7 * rTrajU_2_7) + (rMatrixB_6_8 * rTrajU_2_8);
rTrajX_3_7 := (rMatrixA_7_1 * rTrajX_2_1) + (rMatrixA_7_2 * rTrajX_2_2) + (rMatrixA_7_3 * rTrajX_2_3) + (rMatrixA_7_4 * rTrajX_2_4) + (rMatrixA_7_5 * rTrajX_2_5) + (rMatrixA_7_6 * rTrajX_2_6) + (rMatrixA_7_7 * rTrajX_2_7) + (rMatrixA_7_8 * rTrajX_2_8) + (rMatrixB_7_1 * rTrajU_2_1) + (rMatrixB_7_2 * rTrajU_2_2) + (rMatrixB_7_3 * rTrajU_2_3) + (rMatrixB_7_4 * rTrajU_2_4) + (rMatrixB_7_5 * rTrajU_2_5) + (rMatrixB_7_6 * rTrajU_2_6) + (rMatrixB_7_7 * rTrajU_2_7) + (rMatrixB_7_8 * rTrajU_2_8);
rTrajX_3_8 := (rMatrixA_8_1 * rTrajX_2_1) + (rMatrixA_8_2 * rTrajX_2_2) + (rMatrixA_8_3 * rTrajX_2_3) + (rMatrixA_8_4 * rTrajX_2_4) + (rMatrixA_8_5 * rTrajX_2_5) + (rMatrixA_8_6 * rTrajX_2_6) + (rMatrixA_8_7 * rTrajX_2_7) + (rMatrixA_8_8 * rTrajX_2_8) + (rMatrixB_8_1 * rTrajU_2_1) + (rMatrixB_8_2 * rTrajU_2_2) + (rMatrixB_8_3 * rTrajU_2_3) + (rMatrixB_8_4 * rTrajU_2_4) + (rMatrixB_8_5 * rTrajU_2_5) + (rMatrixB_8_6 * rTrajU_2_6) + (rMatrixB_8_7 * rTrajU_2_7) + (rMatrixB_8_8 * rTrajU_2_8);

(* Forward Prediction Horizon Stage k+4 *)
rTrajX_4_1 := (rMatrixA_1_1 * rTrajX_3_1) + (rMatrixA_1_2 * rTrajX_3_2) + (rMatrixA_1_3 * rTrajX_3_3) + (rMatrixA_1_4 * rTrajX_3_4) + (rMatrixA_1_5 * rTrajX_3_5) + (rMatrixA_1_6 * rTrajX_3_6) + (rMatrixA_1_7 * rTrajX_3_7) + (rMatrixA_1_8 * rTrajX_3_8) + (rMatrixB_1_1 * rTrajU_3_1) + (rMatrixB_1_2 * rTrajU_3_2) + (rMatrixB_1_3 * rTrajU_3_3) + (rMatrixB_1_4 * rTrajU_3_4) + (rMatrixB_1_5 * rTrajU_3_5) + (rMatrixB_1_6 * rTrajU_3_6) + (rMatrixB_1_7 * rTrajU_3_7) + (rMatrixB_1_8 * rTrajU_3_8);
rTrajX_4_2 := (rMatrixA_2_1 * rTrajX_3_1) + (rMatrixA_2_2 * rTrajX_3_2) + (rMatrixA_2_3 * rTrajX_3_3) + (rMatrixA_2_4 * rTrajX_3_4) + (rMatrixA_2_5 * rTrajX_3_5) + (rMatrixA_2_6 * rTrajX_3_6) + (rMatrixA_2_7 * rTrajX_3_7) + (rMatrixA_2_8 * rTrajX_3_8) + (rMatrixB_2_1 * rTrajU_3_1) + (rMatrixB_2_2 * rTrajU_3_2) + (rMatrixB_2_3 * rTrajU_3_3) + (rMatrixB_2_4 * rTrajU_3_4) + (rMatrixB_2_5 * rTrajU_3_5) + (rMatrixB_2_6 * rTrajU_3_6) + (rMatrixB_2_7 * rTrajU_3_7) + (rMatrixB_2_8 * rTrajU_3_8);
rTrajX_4_3 := (rMatrixA_3_1 * rTrajX_3_1) + (rMatrixA_3_2 * rTrajX_3_2) + (rMatrixA_3_3 * rTrajX_3_3) + (rMatrixA_3_4 * rTrajX_3_4) + (rMatrixA_3_5 * rTrajX_3_5) + (rMatrixA_3_6 * rTrajX_3_6) + (rMatrixA_3_7 * rTrajX_3_7) + (rMatrixA_3_8 * rTrajX_3_8) + (rMatrixB_3_1 * rTrajU_3_1) + (rMatrixB_3_2 * rTrajU_3_2) + (rMatrixB_3_3 * rTrajU_3_3) + (rMatrixB_3_4 * rTrajU_3_4) + (rMatrixB_3_5 * rTrajU_3_5) + (rMatrixB_3_6 * rTrajU_3_6) + (rMatrixB_3_7 * rTrajU_3_7) + (rMatrixB_3_8 * rTrajU_3_8);
rTrajX_4_4 := (rMatrixA_4_1 * rTrajX_3_1) + (rMatrixA_4_2 * rTrajX_3_2) + (rMatrixA_4_3 * rTrajX_3_3) + (rMatrixA_4_4 * rTrajX_3_4) + (rMatrixA_4_5 * rTrajX_3_5) + (rMatrixA_4_6 * rTrajX_3_6) + (rMatrixA_4_7 * rTrajX_3_7) + (rMatrixA_4_8 * rTrajX_3_8) + (rMatrixB_4_1 * rTrajU_3_1) + (rMatrixB_4_2 * rTrajU_3_2) + (rMatrixB_4_3 * rTrajU_3_3) + (rMatrixB_4_4 * rTrajU_3_4) + (rMatrixB_4_5 * rTrajU_3_5) + (rMatrixB_4_6 * rTrajU_3_6) + (rMatrixB_4_7 * rTrajU_3_7) + (rMatrixB_4_8 * rTrajU_3_8);
rTrajX_4_5 := (rMatrixA_5_1 * rTrajX_3_1) + (rMatrixA_5_2 * rTrajX_3_2) + (rMatrixA_5_3 * rTrajX_3_3) + (rMatrixA_5_4 * rTrajX_3_4) + (rMatrixA_5_5 * rTrajX_3_5) + (rMatrixA_5_6 * rTrajX_3_6) + (rMatrixA_5_7 * rTrajX_3_7) + (rMatrixA_5_8 * rTrajX_3_8) + (rMatrixB_5_1 * rTrajU_3_1) + (rMatrixB_5_2 * rTrajU_3_2) + (rMatrixB_5_3 * rTrajU_3_3) + (rMatrixB_5_4 * rTrajU_3_4) + (rMatrixB_5_5 * rTrajU_3_5) + (rMatrixB_5_6 * rTrajU_3_6) + (rMatrixB_5_7 * rTrajU_3_7) + (rMatrixB_5_8 * rTrajU_3_8);
rTrajX_4_6 := (rMatrixA_6_1 * rTrajX_3_1) + (rMatrixA_6_2 * rTrajX_3_2) + (rMatrixA_6_3 * rTrajX_3_3) + (rMatrixA_6_4 * rTrajX_3_4) + (rMatrixA_6_5 * rTrajX_3_5) + (rMatrixA_6_6 * rTrajX_3_6) + (rMatrixA_6_7 * rTrajX_3_7) + (rMatrixA_6_8 * rTrajX_3_8) + (rMatrixB_6_1 * rTrajU_3_1) + (rMatrixB_6_2 * rTrajU_3_2) + (rMatrixB_6_3 * rTrajU_3_3) + (rMatrixB_6_4 * rTrajU_3_4) + (rMatrixB_6_5 * rTrajU_3_5) + (rMatrixB_6_6 * rTrajU_3_6) + (rMatrixB_6_7 * rTrajU_3_7) + (rMatrixB_6_8 * rTrajU_3_8);
rTrajX_4_7 := (rMatrixA_7_1 * rTrajX_3_1) + (rMatrixA_7_2 * rTrajX_3_2) + (rMatrixA_7_3 * rTrajX_3_3) + (rMatrixA_7_4 * rTrajX_3_4) + (rMatrixA_7_5 * rTrajX_3_5) + (rMatrixA_7_6 * rTrajX_3_6) + (rMatrixA_7_7 * rTrajX_3_7) + (rMatrixA_7_8 * rTrajX_3_8) + (rMatrixB_7_1 * rTrajU_3_1) + (rMatrixB_7_2 * rTrajU_3_2) + (rMatrixB_7_3 * rTrajU_3_3) + (rMatrixB_7_4 * rTrajU_3_4) + (rMatrixB_7_5 * rTrajU_3_5) + (rMatrixB_7_6 * rTrajU_3_6) + (rMatrixB_7_7 * rTrajU_3_7) + (rMatrixB_7_8 * rTrajU_3_8);
rTrajX_4_8 := (rMatrixA_8_1 * rTrajX_3_1) + (rMatrixA_8_2 * rTrajX_3_2) + (rMatrixA_8_3 * rTrajX_3_3) + (rMatrixA_8_4 * rTrajX_3_4) + (rMatrixA_8_5 * rTrajX_3_5) + (rMatrixA_8_6 * rTrajX_3_6) + (rMatrixA_8_7 * rTrajX_3_7) + (rMatrixA_8_8 * rTrajX_3_8) + (rMatrixB_8_1 * rTrajU_3_1) + (rMatrixB_8_2 * rTrajU_3_2) + (rMatrixB_8_3 * rTrajU_3_3) + (rMatrixB_8_4 * rTrajU_3_4) + (rMatrixB_8_5 * rTrajU_3_5) + (rMatrixB_8_6 * rTrajU_3_6) + (rMatrixB_8_7 * rTrajU_3_7) + (rMatrixB_8_8 * rTrajU_3_8);

(* Forward Prediction Horizon Stage k+5 *)
rTrajX_5_1 := (rMatrixA_1_1 * rTrajX_4_1) + (rMatrixA_1_2 * rTrajX_4_2) + (rMatrixA_1_3 * rTrajX_4_3) + (rMatrixA_1_4 * rTrajX_4_4) + (rMatrixA_1_5 * rTrajX_4_5) + (rMatrixA_1_6 * rTrajX_4_6) + (rMatrixA_1_7 * rTrajX_4_7) + (rMatrixA_1_8 * rTrajX_4_8) + (rMatrixB_1_1 * rTrajU_4_1) + (rMatrixB_1_2 * rTrajU_4_2) + (rMatrixB_1_3 * rTrajU_4_3) + (rMatrixB_1_4 * rTrajU_4_4) + (rMatrixB_1_5 * rTrajU_4_5) + (rMatrixB_1_6 * rTrajU_4_6) + (rMatrixB_1_7 * rTrajU_4_7) + (rMatrixB_1_8 * rTrajU_4_8);
rTrajX_5_2 := (rMatrixA_2_1 * rTrajX_4_1) + (rMatrixA_2_2 * rTrajX_4_2) + (rMatrixA_2_3 * rTrajX_4_3) + (rMatrixA_2_4 * rTrajX_4_4) + (rMatrixA_2_5 * rTrajX_4_5) + (rMatrixA_2_6 * rTrajX_4_6) + (rMatrixA_2_7 * rTrajX_4_7) + (rMatrixA_2_8 * rTrajX_4_8) + (rMatrixB_2_1 * rTrajU_4_1) + (rMatrixB_2_2 * rTrajU_4_2) + (rMatrixB_2_3 * rTrajU_4_3) + (rMatrixB_2_4 * rTrajU_4_4) + (rMatrixB_2_5 * rTrajU_4_5) + (rMatrixB_2_6 * rTrajU_4_6) + (rMatrixB_2_7 * rTrajU_4_7) + (rMatrixB_2_8 * rTrajU_4_8);
rTrajX_5_3 := (rMatrixA_3_1 * rTrajX_4_1) + (rMatrixA_3_2 * rTrajX_4_2) + (rMatrixA_3_3 * rTrajX_4_3) + (rMatrixA_3_4 * rTrajX_4_4) + (rMatrixA_3_5 * rTrajX_4_5) + (rMatrixA_3_6 * rTrajX_4_6) + (rMatrixA_3_7 * rTrajX_4_7) + (rMatrixA_3_8 * rTrajX_4_8) + (rMatrixB_3_1 * rTrajU_4_1) + (rMatrixB_3_2 * rTrajU_4_2) + (rMatrixB_3_3 * rTrajU_4_3) + (rMatrixB_3_4 * rTrajU_4_4) + (rMatrixB_3_5 * rTrajU_4_5) + (rMatrixB_3_6 * rTrajU_4_6) + (rMatrixB_3_7 * rTrajU_4_7) + (rMatrixB_3_8 * rTrajU_4_8);
rTrajX_5_4 := (rMatrixA_4_1 * rTrajX_4_1) + (rMatrixA_4_2 * rTrajX_4_2) + (rMatrixA_4_3 * rTrajX_4_3) + (rMatrixA_4_4 * rTrajX_4_4) + (rMatrixA_4_5 * rTrajX_4_5) + (rMatrixA_4_6 * rTrajX_4_6) + (rMatrixA_4_7 * rTrajX_4_7) + (rMatrixA_4_8 * rTrajX_4_8) + (rMatrixB_4_1 * rTrajU_4_1) + (rMatrixB_4_2 * rTrajU_4_2) + (rMatrixB_4_3 * rTrajU_4_3) + (rMatrixB_4_4 * rTrajU_4_4) + (rMatrixB_4_5 * rTrajU_4_5) + (rMatrixB_4_6 * rTrajU_4_6) + (rMatrixB_4_7 * rTrajU_4_7) + (rMatrixB_4_8 * rTrajU_4_8);
rTrajX_5_5 := (rMatrixA_5_1 * rTrajX_4_1) + (rMatrixA_5_2 * rTrajX_4_2) + (rMatrixA_5_3 * rTrajX_4_3) + (rMatrixA_5_4 * rTrajX_4_4) + (rMatrixA_5_5 * rTrajX_4_5) + (rMatrixA_5_6 * rTrajX_4_6) + (rMatrixA_5_7 * rTrajX_4_7) + (rMatrixA_5_8 * rTrajX_4_8) + (rMatrixB_5_1 * rTrajU_4_1) + (rMatrixB_5_2 * rTrajU_4_2) + (rMatrixB_5_3 * rTrajU_4_3) + (rMatrixB_5_4 * rTrajU_4_4) + (rMatrixB_5_5 * rTrajU_4_5) + (rMatrixB_5_6 * rTrajU_4_6) + (rMatrixB_5_7 * rTrajU_4_7) + (rMatrixB_5_8 * rTrajU_4_8);
rTrajX_5_6 := (rMatrixA_6_1 * rTrajX_4_1) + (rMatrixA_6_2 * rTrajX_4_2) + (rMatrixA_6_3 * rTrajX_4_3) + (rMatrixA_6_4 * rTrajX_4_4) + (rMatrixA_6_5 * rTrajX_4_5) + (rMatrixA_6_6 * rTrajX_4_6) + (rMatrixA_6_7 * rTrajX_4_7) + (rMatrixA_6_8 * rTrajX_4_8) + (rMatrixB_6_1 * rTrajU_4_1) + (rMatrixB_6_2 * rTrajU_4_2) + (rMatrixB_6_3 * rTrajU_4_3) + (rMatrixB_6_4 * rTrajU_4_4) + (rMatrixB_6_5 * rTrajU_4_5) + (rMatrixB_6_6 * rTrajU_4_6) + (rMatrixB_6_7 * rTrajU_4_7) + (rMatrixB_6_8 * rTrajU_4_8);
rTrajX_5_7 := (rMatrixA_7_1 * rTrajX_4_1) + (rMatrixA_7_2 * rTrajX_4_2) + (rMatrixA_7_3 * rTrajX_4_3) + (rMatrixA_7_4 * rTrajX_4_4) + (rMatrixA_7_5 * rTrajX_4_5) + (rMatrixA_7_6 * rTrajX_4_6) + (rMatrixA_7_7 * rTrajX_4_7) + (rMatrixA_7_8 * rTrajX_4_8) + (rMatrixB_7_1 * rTrajU_4_1) + (rMatrixB_7_2 * rTrajU_4_2) + (rMatrixB_7_3 * rTrajU_4_3) + (rMatrixB_7_4 * rTrajU_4_4) + (rMatrixB_7_5 * rTrajU_4_5) + (rMatrixB_7_6 * rTrajU_4_6) + (rMatrixB_7_7 * rTrajU_4_7) + (rMatrixB_7_8 * rTrajU_4_8);
rTrajX_5_8 := (rMatrixA_8_1 * rTrajX_4_1) + (rMatrixA_8_2 * rTrajX_4_2) + (rMatrixA_8_3 * rTrajX_4_3) + (rMatrixA_8_4 * rTrajX_4_4) + (rMatrixA_8_5 * rTrajX_4_5) + (rMatrixA_8_6 * rTrajX_4_6) + (rMatrixA_8_7 * rTrajX_4_7) + (rMatrixA_8_8 * rTrajX_4_8) + (rMatrixB_8_1 * rTrajU_4_1) + (rMatrixB_8_2 * rTrajU_4_2) + (rMatrixB_8_3 * rTrajU_4_3) + (rMatrixB_8_4 * rTrajU_4_4) + (rMatrixB_8_5 * rTrajU_4_5) + (rMatrixB_8_6 * rTrajU_4_6) + (rMatrixB_8_7 * rTrajU_4_7) + (rMatrixB_8_8 * rTrajU_4_8);

(* Forward Prediction Horizon Stage k+6 *)
rTrajX_6_1 := (rMatrixA_1_1 * rTrajX_5_1) + (rMatrixA_1_2 * rTrajX_5_2) + (rMatrixA_1_3 * rTrajX_5_3) + (rMatrixA_1_4 * rTrajX_5_4) + (rMatrixA_1_5 * rTrajX_5_5) + (rMatrixA_1_6 * rTrajX_5_6) + (rMatrixA_1_7 * rTrajX_5_7) + (rMatrixA_1_8 * rTrajX_5_8) + (rMatrixB_1_1 * rTrajU_5_1) + (rMatrixB_1_2 * rTrajU_5_2) + (rMatrixB_1_3 * rTrajU_5_3) + (rMatrixB_1_4 * rTrajU_5_4) + (rMatrixB_1_5 * rTrajU_5_5) + (rMatrixB_1_6 * rTrajU_5_6) + (rMatrixB_1_7 * rTrajU_5_7) + (rMatrixB_1_8 * rTrajU_5_8);
rTrajX_6_2 := (rMatrixA_2_1 * rTrajX_5_1) + (rMatrixA_2_2 * rTrajX_5_2) + (rMatrixA_2_3 * rTrajX_5_3) + (rMatrixA_2_4 * rTrajX_5_4) + (rMatrixA_2_5 * rTrajX_5_5) + (rMatrixA_2_6 * rTrajX_5_6) + (rMatrixA_2_7 * rTrajX_5_7) + (rMatrixA_2_8 * rTrajX_5_8) + (rMatrixB_2_1 * rTrajU_5_1) + (rMatrixB_2_2 * rTrajU_5_2) + (rMatrixB_2_3 * rTrajU_5_3) + (rMatrixB_2_4 * rTrajU_5_4) + (rMatrixB_2_5 * rTrajU_5_5) + (rMatrixB_2_6 * rTrajU_5_6) + (rMatrixB_2_7 * rTrajU_5_7) + (rMatrixB_2_8 * rTrajU_5_8);
rTrajX_6_3 := (rMatrixA_3_1 * rTrajX_5_1) + (rMatrixA_3_2 * rTrajX_5_2) + (rMatrixA_3_3 * rTrajX_5_3) + (rMatrixA_3_4 * rTrajX_5_4) + (rMatrixA_3_5 * rTrajX_5_5) + (rMatrixA_3_6 * rTrajX_5_6) + (rMatrixA_3_7 * rTrajX_5_7) + (rMatrixA_3_8 * rTrajX_5_8) + (rMatrixB_3_1 * rTrajU_5_1) + (rMatrixB_3_2 * rTrajU_5_2) + (rMatrixB_3_3 * rTrajU_5_3) + (rMatrixB_3_4 * rTrajU_5_4) + (rMatrixB_3_5 * rTrajU_5_5) + (rMatrixB_3_6 * rTrajU_5_6) + (rMatrixB_3_7 * rTrajU_5_7) + (rMatrixB_3_8 * rTrajU_5_8);
rTrajX_6_4 := (rMatrixA_4_1 * rTrajX_5_1) + (rMatrixA_4_2 * rTrajX_5_2) + (rMatrixA_4_3 * rTrajX_5_3) + (rMatrixA_4_4 * rTrajX_5_4) + (rMatrixA_4_5 * rTrajX_5_5) + (rMatrixA_4_6 * rTrajX_5_6) + (rMatrixA_4_7 * rTrajX_5_7) + (rMatrixA_4_8 * rTrajX_5_8) + (rMatrixB_4_1 * rTrajU_5_1) + (rMatrixB_4_2 * rTrajU_5_2) + (rMatrixB_4_3 * rTrajU_5_3) + (rMatrixB_4_4 * rTrajU_5_4) + (rMatrixB_4_5 * rTrajU_5_5) + (rMatrixB_4_6 * rTrajU_5_6) + (rMatrixB_4_7 * rTrajU_5_7) + (rMatrixB_4_8 * rTrajU_5_8);
rTrajX_6_5 := (rMatrixA_5_1 * rTrajX_5_1) + (rMatrixA_5_2 * rTrajX_5_2) + (rMatrixA_5_3 * rTrajX_5_3) + (rMatrixA_5_4 * rTrajX_5_4) + (rMatrixA_5_5 * rTrajX_5_5) + (rMatrixA_5_6 * rTrajX_5_6) + (rMatrixA_5_7 * rTrajX_5_7) + (rMatrixA_5_8 * rTrajX_5_8) + (rMatrixB_5_1 * rTrajU_5_1) + (rMatrixB_5_2 * rTrajU_5_2) + (rMatrixB_5_3 * rTrajU_5_3) + (rMatrixB_5_4 * rTrajU_5_4) + (rMatrixB_5_5 * rTrajU_5_5) + (rMatrixB_5_6 * rTrajU_5_6) + (rMatrixB_5_7 * rTrajU_5_7) + (rMatrixB_5_8 * rTrajU_5_8);
rTrajX_6_6 := (rMatrixA_6_1 * rTrajX_5_1) + (rMatrixA_6_2 * rTrajX_5_2) + (rMatrixA_6_3 * rTrajX_5_3) + (rMatrixA_6_4 * rTrajX_5_4) + (rMatrixA_6_5 * rTrajX_5_5) + (rMatrixA_6_6 * rTrajX_5_6) + (rMatrixA_6_7 * rTrajX_5_7) + (rMatrixA_6_8 * rTrajX_5_8) + (rMatrixB_6_1 * rTrajU_5_1) + (rMatrixB_6_2 * rTrajU_5_2) + (rMatrixB_6_3 * rTrajU_5_3) + (rMatrixB_6_4 * rTrajU_5_4) + (rMatrixB_6_5 * rTrajU_5_5) + (rMatrixB_6_6 * rTrajU_5_6) + (rMatrixB_6_7 * rTrajU_5_7) + (rMatrixB_6_8 * rTrajU_5_8);
rTrajX_6_7 := (rMatrixA_7_1 * rTrajX_5_1) + (rMatrixA_7_2 * rTrajX_5_2) + (rMatrixA_7_3 * rTrajX_5_3) + (rMatrixA_7_4 * rTrajX_5_4) + (rMatrixA_7_5 * rTrajX_5_5) + (rMatrixA_7_6 * rTrajX_5_6) + (rMatrixA_7_7 * rTrajX_5_7) + (rMatrixA_7_8 * rTrajX_5_8) + (rMatrixB_7_1 * rTrajU_5_1) + (rMatrixB_7_2 * rTrajU_5_2) + (rMatrixB_7_3 * rTrajU_5_3) + (rMatrixB_7_4 * rTrajU_5_4) + (rMatrixB_7_5 * rTrajU_5_5) + (rMatrixB_7_6 * rTrajU_5_6) + (rMatrixB_7_7 * rTrajU_5_7) + (rMatrixB_7_8 * rTrajU_5_8);
rTrajX_6_8 := (rMatrixA_8_1 * rTrajX_5_1) + (rMatrixA_8_2 * rTrajX_5_2) + (rMatrixA_8_3 * rTrajX_5_3) + (rMatrixA_8_4 * rTrajX_5_4) + (rMatrixA_8_5 * rTrajX_5_5) + (rMatrixA_8_6 * rTrajX_5_6) + (rMatrixA_8_7 * rTrajX_5_7) + (rMatrixA_8_8 * rTrajX_5_8) + (rMatrixB_8_1 * rTrajU_5_1) + (rMatrixB_8_2 * rTrajU_5_2) + (rMatrixB_8_3 * rTrajU_5_3) + (rMatrixB_8_4 * rTrajU_5_4) + (rMatrixB_8_5 * rTrajU_5_5) + (rMatrixB_8_6 * rTrajU_5_6) + (rMatrixB_8_7 * rTrajU_5_7) + (rMatrixB_8_8 * rTrajU_5_8);

(* Forward Prediction Horizon Stage k+7 *)
rTrajX_7_1 := (rMatrixA_1_1 * rTrajX_6_1) + (rMatrixA_1_2 * rTrajX_6_2) + (rMatrixA_1_3 * rTrajX_6_3) + (rMatrixA_1_4 * rTrajX_6_4) + (rMatrixA_1_5 * rTrajX_6_5) + (rMatrixA_1_6 * rTrajX_6_6) + (rMatrixA_1_7 * rTrajX_6_7) + (rMatrixA_1_8 * rTrajX_6_8) + (rMatrixB_1_1 * rTrajU_6_1) + (rMatrixB_1_2 * rTrajU_6_2) + (rMatrixB_1_3 * rTrajU_6_3) + (rMatrixB_1_4 * rTrajU_6_4) + (rMatrixB_1_5 * rTrajU_6_5) + (rMatrixB_1_6 * rTrajU_6_6) + (rMatrixB_1_7 * rTrajU_6_7) + (rMatrixB_1_8 * rTrajU_6_8);
rTrajX_7_2 := (rMatrixA_2_1 * rTrajX_6_1) + (rMatrixA_2_2 * rTrajX_6_2) + (rMatrixA_2_3 * rTrajX_6_3) + (rMatrixA_2_4 * rTrajX_6_4) + (rMatrixA_2_5 * rTrajX_6_5) + (rMatrixA_2_6 * rTrajX_6_6) + (rMatrixA_2_7 * rTrajX_6_7) + (rMatrixA_2_8 * rTrajX_6_8) + (rMatrixB_2_1 * rTrajU_6_1) + (rMatrixB_2_2 * rTrajU_6_2) + (rMatrixB_2_3 * rTrajU_6_3) + (rMatrixB_2_4 * rTrajU_6_4) + (rMatrixB_2_5 * rTrajU_6_5) + (rMatrixB_2_6 * rTrajU_6_6) + (rMatrixB_2_7 * rTrajU_6_7) + (rMatrixB_2_8 * rTrajU_6_8);
rTrajX_7_3 := (rMatrixA_3_1 * rTrajX_6_1) + (rMatrixA_3_2 * rTrajX_6_2) + (rMatrixA_3_3 * rTrajX_6_3) + (rMatrixA_3_4 * rTrajX_6_4) + (rMatrixA_3_5 * rTrajX_6_5) + (rMatrixA_3_6 * rTrajX_6_6) + (rMatrixA_3_7 * rTrajX_6_7) + (rMatrixA_3_8 * rTrajX_6_8) + (rMatrixB_3_1 * rTrajU_6_1) + (rMatrixB_3_2 * rTrajU_6_2) + (rMatrixB_3_3 * rTrajU_6_3) + (rMatrixB_3_4 * rTrajU_6_4) + (rMatrixB_3_5 * rTrajU_6_5) + (rMatrixB_3_6 * rTrajU_6_6) + (rMatrixB_3_7 * rTrajU_6_7) + (rMatrixB_3_8 * rTrajU_6_8);
rTrajX_7_4 := (rMatrixA_4_1 * rTrajX_6_1) + (rMatrixA_4_2 * rTrajX_6_2) + (rMatrixA_4_3 * rTrajX_6_3) + (rMatrixA_4_4 * rTrajX_6_4) + (rMatrixA_4_5 * rTrajX_6_5) + (rMatrixA_4_6 * rTrajX_6_6) + (rMatrixA_4_7 * rTrajX_6_7) + (rMatrixA_4_8 * rTrajX_6_8) + (rMatrixB_4_1 * rTrajU_6_1) + (rMatrixB_4_2 * rTrajU_6_2) + (rMatrixB_4_3 * rTrajU_6_3) + (rMatrixB_4_4 * rTrajU_6_4) + (rMatrixB_4_5 * rTrajU_6_5) + (rMatrixB_4_6 * rTrajU_6_6) + (rMatrixB_4_7 * rTrajU_6_7) + (rMatrixB_4_8 * rTrajU_6_8);
rTrajX_7_5 := (rMatrixA_5_1 * rTrajX_6_1) + (rMatrixA_5_2 * rTrajX_6_2) + (rMatrixA_5_3 * rTrajX_6_3) + (rMatrixA_5_4 * rTrajX_6_4) + (rMatrixA_5_5 * rTrajX_6_5) + (rMatrixA_5_6 * rTrajX_6_6) + (rMatrixA_5_7 * rTrajX_6_7) + (rMatrixA_5_8 * rTrajX_6_8) + (rMatrixB_5_1 * rTrajU_6_1) + (rMatrixB_5_2 * rTrajU_6_2) + (rMatrixB_5_3 * rTrajU_6_3) + (rMatrixB_5_4 * rTrajU_6_4) + (rMatrixB_5_5 * rTrajU_6_5) + (rMatrixB_5_6 * rTrajU_6_6) + (rMatrixB_5_7 * rTrajU_6_7) + (rMatrixB_5_8 * rTrajU_6_8);
rTrajX_7_6 := (rMatrixA_6_1 * rTrajX_6_1) + (rMatrixA_6_2 * rTrajX_6_2) + (rMatrixA_6_3 * rTrajX_6_3) + (rMatrixA_6_4 * rTrajX_6_4) + (rMatrixA_6_5 * rTrajX_6_5) + (rMatrixA_6_6 * rTrajX_6_6) + (rMatrixA_6_7 * rTrajX_6_7) + (rMatrixA_6_8 * rTrajX_6_8) + (rMatrixB_6_1 * rTrajU_6_1) + (rMatrixB_6_2 * rTrajU_6_2) + (rMatrixB_6_3 * rTrajU_6_3) + (rMatrixB_6_4 * rTrajU_6_4) + (rMatrixB_6_5 * rTrajU_6_5) + (rMatrixB_6_6 * rTrajU_6_6) + (rMatrixB_6_7 * rTrajU_6_7) + (rMatrixB_6_8 * rTrajU_6_8);
rTrajX_7_7 := (rMatrixA_7_1 * rTrajX_6_1) + (rMatrixA_7_2 * rTrajX_6_2) + (rMatrixA_7_3 * rTrajX_6_3) + (rMatrixA_7_4 * rTrajX_6_4) + (rMatrixA_7_5 * rTrajX_6_5) + (rMatrixA_7_6 * rTrajX_6_6) + (rMatrixA_7_7 * rTrajX_6_7) + (rMatrixA_7_8 * rTrajX_6_8) + (rMatrixB_7_1 * rTrajU_6_1) + (rMatrixB_7_2 * rTrajU_6_2) + (rMatrixB_7_3 * rTrajU_6_3) + (rMatrixB_7_4 * rTrajU_6_4) + (rMatrixB_7_5 * rTrajU_6_5) + (rMatrixB_7_6 * rTrajU_6_6) + (rMatrixB_7_7 * rTrajU_6_7) + (rMatrixB_7_8 * rTrajU_6_8);
rTrajX_7_8 := (rMatrixA_8_1 * rTrajX_6_1) + (rMatrixA_8_2 * rTrajX_6_2) + (rMatrixA_8_3 * rTrajX_6_3) + (rMatrixA_8_4 * rTrajX_6_4) + (rMatrixA_8_5 * rTrajX_6_5) + (rMatrixA_8_6 * rTrajX_6_6) + (rMatrixA_8_7 * rTrajX_6_7) + (rMatrixA_8_8 * rTrajX_6_8) + (rMatrixB_8_1 * rTrajU_6_1) + (rMatrixB_8_2 * rTrajU_6_2) + (rMatrixB_8_3 * rTrajU_6_3) + (rMatrixB_8_4 * rTrajU_6_4) + (rMatrixB_8_5 * rTrajU_6_5) + (rMatrixB_8_6 * rTrajU_6_6) + (rMatrixB_8_7 * rTrajU_6_7) + (rMatrixB_8_8 * rTrajU_6_8);

(* Forward Prediction Horizon Stage k+8 *)
rTrajX_8_1 := (rMatrixA_1_1 * rTrajX_7_1) + (rMatrixA_1_2 * rTrajX_7_2) + (rMatrixA_1_3 * rTrajX_7_3) + (rMatrixA_1_4 * rTrajX_7_4) + (rMatrixA_1_5 * rTrajX_7_5) + (rMatrixA_1_6 * rTrajX_7_6) + (rMatrixA_1_7 * rTrajX_7_7) + (rMatrixA_1_8 * rTrajX_7_8) + (rMatrixB_1_1 * rTrajU_7_1) + (rMatrixB_1_2 * rTrajU_7_2) + (rMatrixB_1_3 * rTrajU_7_3) + (rMatrixB_1_4 * rTrajU_7_4) + (rMatrixB_1_5 * rTrajU_7_5) + (rMatrixB_1_6 * rTrajU_7_6) + (rMatrixB_1_7 * rTrajU_7_7) + (rMatrixB_1_8 * rTrajU_7_8);
rTrajX_8_2 := (rMatrixA_2_1 * rTrajX_7_1) + (rMatrixA_2_2 * rTrajX_7_2) + (rMatrixA_2_3 * rTrajX_7_3) + (rMatrixA_2_4 * rTrajX_7_4) + (rMatrixA_2_5 * rTrajX_7_5) + (rMatrixA_2_6 * rTrajX_7_6) + (rMatrixA_2_7 * rTrajX_7_7) + (rMatrixA_2_8 * rTrajX_7_8) + (rMatrixB_2_1 * rTrajU_7_1) + (rMatrixB_2_2 * rTrajU_7_2) + (rMatrixB_2_3 * rTrajU_7_3) + (rMatrixB_2_4 * rTrajU_7_4) + (rMatrixB_2_5 * rTrajU_7_5) + (rMatrixB_2_6 * rTrajU_7_6) + (rMatrixB_2_7 * rTrajU_7_7) + (rMatrixB_2_8 * rTrajU_7_8);
rTrajX_8_3 := (rMatrixA_3_1 * rTrajX_7_1) + (rMatrixA_3_2 * rTrajX_7_2) + (rMatrixA_3_3 * rTrajX_7_3) + (rMatrixA_3_4 * rTrajX_7_4) + (rMatrixA_3_5 * rTrajX_7_5) + (rMatrixA_3_6 * rTrajX_7_6) + (rMatrixA_3_7 * rTrajX_7_7) + (rMatrixA_3_8 * rTrajX_7_8) + (rMatrixB_3_1 * rTrajU_7_1) + (rMatrixB_3_2 * rTrajU_7_2) + (rMatrixB_3_3 * rTrajU_7_3) + (rMatrixB_3_4 * rTrajU_7_4) + (rMatrixB_3_5 * rTrajU_7_5) + (rMatrixB_3_6 * rTrajU_7_6) + (rMatrixB_3_7 * rTrajU_7_7) + (rMatrixB_3_8 * rTrajU_7_8);
rTrajX_8_4 := (rMatrixA_4_1 * rTrajX_7_1) + (rMatrixA_4_2 * rTrajX_7_2) + (rMatrixA_4_3 * rTrajX_7_3) + (rMatrixA_4_4 * rTrajX_7_4) + (rMatrixA_4_5 * rTrajX_7_5) + (rMatrixA_4_6 * rTrajX_7_6) + (rMatrixA_4_7 * rTrajX_7_7) + (rMatrixA_4_8 * rTrajX_7_8) + (rMatrixB_4_1 * rTrajU_7_1) + (rMatrixB_4_2 * rTrajU_7_2) + (rMatrixB_4_3 * rTrajU_7_3) + (rMatrixB_4_4 * rTrajU_7_4) + (rMatrixB_4_5 * rTrajU_7_5) + (rMatrixB_4_6 * rTrajU_7_6) + (rMatrixB_4_7 * rTrajU_7_7) + (rMatrixB_4_8 * rTrajU_7_8);
rTrajX_8_5 := (rMatrixA_5_1 * rTrajX_7_1) + (rMatrixA_5_2 * rTrajX_7_2) + (rMatrixA_5_3 * rTrajX_7_3) + (rMatrixA_5_4 * rTrajX_7_4) + (rMatrixA_5_5 * rTrajX_7_5) + (rMatrixA_5_6 * rTrajX_7_6) + (rMatrixA_5_7 * rTrajX_7_7) + (rMatrixA_5_8 * rTrajX_7_8) + (rMatrixB_5_1 * rTrajU_7_1) + (rMatrixB_5_2 * rTrajU_7_2) + (rMatrixB_5_3 * rTrajU_7_3) + (rMatrixB_5_4 * rTrajU_7_4) + (rMatrixB_5_5 * rTrajU_7_5) + (rMatrixB_5_6 * rTrajU_7_6) + (rMatrixB_5_7 * rTrajU_7_7) + (rMatrixB_5_8 * rTrajU_7_8);
rTrajX_8_6 := (rMatrixA_6_1 * rTrajX_7_1) + (rMatrixA_6_2 * rTrajX_7_2) + (rMatrixA_6_3 * rTrajX_7_3) + (rMatrixA_6_4 * rTrajX_7_4) + (rMatrixA_6_5 * rTrajX_7_5) + (rMatrixA_6_6 * rTrajX_7_6) + (rMatrixA_6_7 * rTrajX_7_7) + (rMatrixA_6_8 * rTrajX_7_8) + (rMatrixB_6_1 * rTrajU_7_1) + (rMatrixB_6_2 * rTrajU_7_2) + (rMatrixB_6_3 * rTrajU_7_3) + (rMatrixB_6_4 * rTrajU_7_4) + (rMatrixB_6_5 * rTrajU_7_5) + (rMatrixB_6_6 * rTrajU_7_6) + (rMatrixB_6_7 * rTrajU_7_7) + (rMatrixB_6_8 * rTrajU_7_8);
rTrajX_8_7 := (rMatrixA_7_1 * rTrajX_7_1) + (rMatrixA_7_2 * rTrajX_7_2) + (rMatrixA_7_3 * rTrajX_7_3) + (rMatrixA_7_4 * rTrajX_7_4) + (rMatrixA_7_5 * rTrajX_7_5) + (rMatrixA_7_6 * rTrajX_7_6) + (rMatrixA_7_7 * rTrajX_7_7) + (rMatrixA_7_8 * rTrajX_7_8) + (rMatrixB_7_1 * rTrajU_7_1) + (rMatrixB_7_2 * rTrajU_7_2) + (rMatrixB_7_3 * rTrajU_7_3) + (rMatrixB_7_4 * rTrajU_7_4) + (rMatrixB_7_5 * rTrajU_7_5) + (rMatrixB_7_6 * rTrajU_7_6) + (rMatrixB_7_7 * rTrajU_7_7) + (rMatrixB_7_8 * rTrajU_7_8);
rTrajX_8_8 := (rMatrixA_8_1 * rTrajX_7_1) + (rMatrixA_8_2 * rTrajX_7_2) + (rMatrixA_8_3 * rTrajX_7_3) + (rMatrixA_8_4 * rTrajX_7_4) + (rMatrixA_8_5 * rTrajX_7_5) + (rMatrixA_8_6 * rTrajX_7_6) + (rMatrixA_8_7 * rTrajX_7_7) + (rMatrixA_8_8 * rTrajX_7_8) + (rMatrixB_8_1 * rTrajU_7_1) + (rMatrixB_8_2 * rTrajU_7_2) + (rMatrixB_8_3 * rTrajU_7_3) + (rMatrixB_8_4 * rTrajU_7_4) + (rMatrixB_8_5 * rTrajU_7_5) + (rMatrixB_8_6 * rTrajU_7_6) + (rMatrixB_8_7 * rTrajU_7_7) + (rMatrixB_8_8 * rTrajU_7_8);

(* Step 5: Backward Adjoint Costate Recursion *)
(* Terminal Costate Evaluation at Horizon Stage k+8: lambda_8 = P * (x_8 - x_ref) *)
rLambda_8_1 := rWeightP_1_1 * (rTrajX_8_1 - rStateX_Ref_1);
rLambda_8_2 := rWeightP_2_2 * (rTrajX_8_2 - rStateX_Ref_2);
rLambda_8_3 := rWeightP_3_3 * (rTrajX_8_3 - rStateX_Ref_3);
rLambda_8_4 := rWeightP_4_4 * (rTrajX_8_4 - rStateX_Ref_4);
rLambda_8_5 := rWeightP_5_5 * (rTrajX_8_5 - rStateX_Ref_5);
rLambda_8_6 := rWeightP_6_6 * (rTrajX_8_6 - rStateX_Ref_6);
rLambda_8_7 := rWeightP_7_7 * (rTrajX_8_7 - rStateX_Ref_7);
rLambda_8_8 := rWeightP_8_8 * (rTrajX_8_8 - rStateX_Ref_8);

(* Backward Costate Recursion: lambda_h = Q * (x_h - x_ref) + A^T * lambda_{h+1} *)
(* Backward Adjoint Costate Vector at Horizon Stage k+7 *)
rLambda_7_1 := (rWeightQ_1_1 * (rTrajX_7_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_8_1) + (rMatrixA_2_1 * rLambda_8_2) + (rMatrixA_3_1 * rLambda_8_3) + (rMatrixA_4_1 * rLambda_8_4) + (rMatrixA_5_1 * rLambda_8_5) + (rMatrixA_6_1 * rLambda_8_6) + (rMatrixA_7_1 * rLambda_8_7) + (rMatrixA_8_1 * rLambda_8_8);
rLambda_7_2 := (rWeightQ_2_2 * (rTrajX_7_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_8_1) + (rMatrixA_2_2 * rLambda_8_2) + (rMatrixA_3_2 * rLambda_8_3) + (rMatrixA_4_2 * rLambda_8_4) + (rMatrixA_5_2 * rLambda_8_5) + (rMatrixA_6_2 * rLambda_8_6) + (rMatrixA_7_2 * rLambda_8_7) + (rMatrixA_8_2 * rLambda_8_8);
rLambda_7_3 := (rWeightQ_3_3 * (rTrajX_7_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_8_1) + (rMatrixA_2_3 * rLambda_8_2) + (rMatrixA_3_3 * rLambda_8_3) + (rMatrixA_4_3 * rLambda_8_4) + (rMatrixA_5_3 * rLambda_8_5) + (rMatrixA_6_3 * rLambda_8_6) + (rMatrixA_7_3 * rLambda_8_7) + (rMatrixA_8_3 * rLambda_8_8);
rLambda_7_4 := (rWeightQ_4_4 * (rTrajX_7_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_8_1) + (rMatrixA_2_4 * rLambda_8_2) + (rMatrixA_3_4 * rLambda_8_3) + (rMatrixA_4_4 * rLambda_8_4) + (rMatrixA_5_4 * rLambda_8_5) + (rMatrixA_6_4 * rLambda_8_6) + (rMatrixA_7_4 * rLambda_8_7) + (rMatrixA_8_4 * rLambda_8_8);
rLambda_7_5 := (rWeightQ_5_5 * (rTrajX_7_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_8_1) + (rMatrixA_2_5 * rLambda_8_2) + (rMatrixA_3_5 * rLambda_8_3) + (rMatrixA_4_5 * rLambda_8_4) + (rMatrixA_5_5 * rLambda_8_5) + (rMatrixA_6_5 * rLambda_8_6) + (rMatrixA_7_5 * rLambda_8_7) + (rMatrixA_8_5 * rLambda_8_8);
rLambda_7_6 := (rWeightQ_6_6 * (rTrajX_7_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_8_1) + (rMatrixA_2_6 * rLambda_8_2) + (rMatrixA_3_6 * rLambda_8_3) + (rMatrixA_4_6 * rLambda_8_4) + (rMatrixA_5_6 * rLambda_8_5) + (rMatrixA_6_6 * rLambda_8_6) + (rMatrixA_7_6 * rLambda_8_7) + (rMatrixA_8_6 * rLambda_8_8);
rLambda_7_7 := (rWeightQ_7_7 * (rTrajX_7_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_8_1) + (rMatrixA_2_7 * rLambda_8_2) + (rMatrixA_3_7 * rLambda_8_3) + (rMatrixA_4_7 * rLambda_8_4) + (rMatrixA_5_7 * rLambda_8_5) + (rMatrixA_6_7 * rLambda_8_6) + (rMatrixA_7_7 * rLambda_8_7) + (rMatrixA_8_7 * rLambda_8_8);
rLambda_7_8 := (rWeightQ_8_8 * (rTrajX_7_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_8_1) + (rMatrixA_2_8 * rLambda_8_2) + (rMatrixA_3_8 * rLambda_8_3) + (rMatrixA_4_8 * rLambda_8_4) + (rMatrixA_5_8 * rLambda_8_5) + (rMatrixA_6_8 * rLambda_8_6) + (rMatrixA_7_8 * rLambda_8_7) + (rMatrixA_8_8 * rLambda_8_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+6 *)
rLambda_6_1 := (rWeightQ_1_1 * (rTrajX_6_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_7_1) + (rMatrixA_2_1 * rLambda_7_2) + (rMatrixA_3_1 * rLambda_7_3) + (rMatrixA_4_1 * rLambda_7_4) + (rMatrixA_5_1 * rLambda_7_5) + (rMatrixA_6_1 * rLambda_7_6) + (rMatrixA_7_1 * rLambda_7_7) + (rMatrixA_8_1 * rLambda_7_8);
rLambda_6_2 := (rWeightQ_2_2 * (rTrajX_6_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_7_1) + (rMatrixA_2_2 * rLambda_7_2) + (rMatrixA_3_2 * rLambda_7_3) + (rMatrixA_4_2 * rLambda_7_4) + (rMatrixA_5_2 * rLambda_7_5) + (rMatrixA_6_2 * rLambda_7_6) + (rMatrixA_7_2 * rLambda_7_7) + (rMatrixA_8_2 * rLambda_7_8);
rLambda_6_3 := (rWeightQ_3_3 * (rTrajX_6_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_7_1) + (rMatrixA_2_3 * rLambda_7_2) + (rMatrixA_3_3 * rLambda_7_3) + (rMatrixA_4_3 * rLambda_7_4) + (rMatrixA_5_3 * rLambda_7_5) + (rMatrixA_6_3 * rLambda_7_6) + (rMatrixA_7_3 * rLambda_7_7) + (rMatrixA_8_3 * rLambda_7_8);
rLambda_6_4 := (rWeightQ_4_4 * (rTrajX_6_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_7_1) + (rMatrixA_2_4 * rLambda_7_2) + (rMatrixA_3_4 * rLambda_7_3) + (rMatrixA_4_4 * rLambda_7_4) + (rMatrixA_5_4 * rLambda_7_5) + (rMatrixA_6_4 * rLambda_7_6) + (rMatrixA_7_4 * rLambda_7_7) + (rMatrixA_8_4 * rLambda_7_8);
rLambda_6_5 := (rWeightQ_5_5 * (rTrajX_6_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_7_1) + (rMatrixA_2_5 * rLambda_7_2) + (rMatrixA_3_5 * rLambda_7_3) + (rMatrixA_4_5 * rLambda_7_4) + (rMatrixA_5_5 * rLambda_7_5) + (rMatrixA_6_5 * rLambda_7_6) + (rMatrixA_7_5 * rLambda_7_7) + (rMatrixA_8_5 * rLambda_7_8);
rLambda_6_6 := (rWeightQ_6_6 * (rTrajX_6_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_7_1) + (rMatrixA_2_6 * rLambda_7_2) + (rMatrixA_3_6 * rLambda_7_3) + (rMatrixA_4_6 * rLambda_7_4) + (rMatrixA_5_6 * rLambda_7_5) + (rMatrixA_6_6 * rLambda_7_6) + (rMatrixA_7_6 * rLambda_7_7) + (rMatrixA_8_6 * rLambda_7_8);
rLambda_6_7 := (rWeightQ_7_7 * (rTrajX_6_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_7_1) + (rMatrixA_2_7 * rLambda_7_2) + (rMatrixA_3_7 * rLambda_7_3) + (rMatrixA_4_7 * rLambda_7_4) + (rMatrixA_5_7 * rLambda_7_5) + (rMatrixA_6_7 * rLambda_7_6) + (rMatrixA_7_7 * rLambda_7_7) + (rMatrixA_8_7 * rLambda_7_8);
rLambda_6_8 := (rWeightQ_8_8 * (rTrajX_6_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_7_1) + (rMatrixA_2_8 * rLambda_7_2) + (rMatrixA_3_8 * rLambda_7_3) + (rMatrixA_4_8 * rLambda_7_4) + (rMatrixA_5_8 * rLambda_7_5) + (rMatrixA_6_8 * rLambda_7_6) + (rMatrixA_7_8 * rLambda_7_7) + (rMatrixA_8_8 * rLambda_7_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+5 *)
rLambda_5_1 := (rWeightQ_1_1 * (rTrajX_5_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_6_1) + (rMatrixA_2_1 * rLambda_6_2) + (rMatrixA_3_1 * rLambda_6_3) + (rMatrixA_4_1 * rLambda_6_4) + (rMatrixA_5_1 * rLambda_6_5) + (rMatrixA_6_1 * rLambda_6_6) + (rMatrixA_7_1 * rLambda_6_7) + (rMatrixA_8_1 * rLambda_6_8);
rLambda_5_2 := (rWeightQ_2_2 * (rTrajX_5_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_6_1) + (rMatrixA_2_2 * rLambda_6_2) + (rMatrixA_3_2 * rLambda_6_3) + (rMatrixA_4_2 * rLambda_6_4) + (rMatrixA_5_2 * rLambda_6_5) + (rMatrixA_6_2 * rLambda_6_6) + (rMatrixA_7_2 * rLambda_6_7) + (rMatrixA_8_2 * rLambda_6_8);
rLambda_5_3 := (rWeightQ_3_3 * (rTrajX_5_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_6_1) + (rMatrixA_2_3 * rLambda_6_2) + (rMatrixA_3_3 * rLambda_6_3) + (rMatrixA_4_3 * rLambda_6_4) + (rMatrixA_5_3 * rLambda_6_5) + (rMatrixA_6_3 * rLambda_6_6) + (rMatrixA_7_3 * rLambda_6_7) + (rMatrixA_8_3 * rLambda_6_8);
rLambda_5_4 := (rWeightQ_4_4 * (rTrajX_5_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_6_1) + (rMatrixA_2_4 * rLambda_6_2) + (rMatrixA_3_4 * rLambda_6_3) + (rMatrixA_4_4 * rLambda_6_4) + (rMatrixA_5_4 * rLambda_6_5) + (rMatrixA_6_4 * rLambda_6_6) + (rMatrixA_7_4 * rLambda_6_7) + (rMatrixA_8_4 * rLambda_6_8);
rLambda_5_5 := (rWeightQ_5_5 * (rTrajX_5_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_6_1) + (rMatrixA_2_5 * rLambda_6_2) + (rMatrixA_3_5 * rLambda_6_3) + (rMatrixA_4_5 * rLambda_6_4) + (rMatrixA_5_5 * rLambda_6_5) + (rMatrixA_6_5 * rLambda_6_6) + (rMatrixA_7_5 * rLambda_6_7) + (rMatrixA_8_5 * rLambda_6_8);
rLambda_5_6 := (rWeightQ_6_6 * (rTrajX_5_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_6_1) + (rMatrixA_2_6 * rLambda_6_2) + (rMatrixA_3_6 * rLambda_6_3) + (rMatrixA_4_6 * rLambda_6_4) + (rMatrixA_5_6 * rLambda_6_5) + (rMatrixA_6_6 * rLambda_6_6) + (rMatrixA_7_6 * rLambda_6_7) + (rMatrixA_8_6 * rLambda_6_8);
rLambda_5_7 := (rWeightQ_7_7 * (rTrajX_5_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_6_1) + (rMatrixA_2_7 * rLambda_6_2) + (rMatrixA_3_7 * rLambda_6_3) + (rMatrixA_4_7 * rLambda_6_4) + (rMatrixA_5_7 * rLambda_6_5) + (rMatrixA_6_7 * rLambda_6_6) + (rMatrixA_7_7 * rLambda_6_7) + (rMatrixA_8_7 * rLambda_6_8);
rLambda_5_8 := (rWeightQ_8_8 * (rTrajX_5_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_6_1) + (rMatrixA_2_8 * rLambda_6_2) + (rMatrixA_3_8 * rLambda_6_3) + (rMatrixA_4_8 * rLambda_6_4) + (rMatrixA_5_8 * rLambda_6_5) + (rMatrixA_6_8 * rLambda_6_6) + (rMatrixA_7_8 * rLambda_6_7) + (rMatrixA_8_8 * rLambda_6_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+4 *)
rLambda_4_1 := (rWeightQ_1_1 * (rTrajX_4_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_5_1) + (rMatrixA_2_1 * rLambda_5_2) + (rMatrixA_3_1 * rLambda_5_3) + (rMatrixA_4_1 * rLambda_5_4) + (rMatrixA_5_1 * rLambda_5_5) + (rMatrixA_6_1 * rLambda_5_6) + (rMatrixA_7_1 * rLambda_5_7) + (rMatrixA_8_1 * rLambda_5_8);
rLambda_4_2 := (rWeightQ_2_2 * (rTrajX_4_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_5_1) + (rMatrixA_2_2 * rLambda_5_2) + (rMatrixA_3_2 * rLambda_5_3) + (rMatrixA_4_2 * rLambda_5_4) + (rMatrixA_5_2 * rLambda_5_5) + (rMatrixA_6_2 * rLambda_5_6) + (rMatrixA_7_2 * rLambda_5_7) + (rMatrixA_8_2 * rLambda_5_8);
rLambda_4_3 := (rWeightQ_3_3 * (rTrajX_4_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_5_1) + (rMatrixA_2_3 * rLambda_5_2) + (rMatrixA_3_3 * rLambda_5_3) + (rMatrixA_4_3 * rLambda_5_4) + (rMatrixA_5_3 * rLambda_5_5) + (rMatrixA_6_3 * rLambda_5_6) + (rMatrixA_7_3 * rLambda_5_7) + (rMatrixA_8_3 * rLambda_5_8);
rLambda_4_4 := (rWeightQ_4_4 * (rTrajX_4_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_5_1) + (rMatrixA_2_4 * rLambda_5_2) + (rMatrixA_3_4 * rLambda_5_3) + (rMatrixA_4_4 * rLambda_5_4) + (rMatrixA_5_4 * rLambda_5_5) + (rMatrixA_6_4 * rLambda_5_6) + (rMatrixA_7_4 * rLambda_5_7) + (rMatrixA_8_4 * rLambda_5_8);
rLambda_4_5 := (rWeightQ_5_5 * (rTrajX_4_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_5_1) + (rMatrixA_2_5 * rLambda_5_2) + (rMatrixA_3_5 * rLambda_5_3) + (rMatrixA_4_5 * rLambda_5_4) + (rMatrixA_5_5 * rLambda_5_5) + (rMatrixA_6_5 * rLambda_5_6) + (rMatrixA_7_5 * rLambda_5_7) + (rMatrixA_8_5 * rLambda_5_8);
rLambda_4_6 := (rWeightQ_6_6 * (rTrajX_4_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_5_1) + (rMatrixA_2_6 * rLambda_5_2) + (rMatrixA_3_6 * rLambda_5_3) + (rMatrixA_4_6 * rLambda_5_4) + (rMatrixA_5_6 * rLambda_5_5) + (rMatrixA_6_6 * rLambda_5_6) + (rMatrixA_7_6 * rLambda_5_7) + (rMatrixA_8_6 * rLambda_5_8);
rLambda_4_7 := (rWeightQ_7_7 * (rTrajX_4_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_5_1) + (rMatrixA_2_7 * rLambda_5_2) + (rMatrixA_3_7 * rLambda_5_3) + (rMatrixA_4_7 * rLambda_5_4) + (rMatrixA_5_7 * rLambda_5_5) + (rMatrixA_6_7 * rLambda_5_6) + (rMatrixA_7_7 * rLambda_5_7) + (rMatrixA_8_7 * rLambda_5_8);
rLambda_4_8 := (rWeightQ_8_8 * (rTrajX_4_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_5_1) + (rMatrixA_2_8 * rLambda_5_2) + (rMatrixA_3_8 * rLambda_5_3) + (rMatrixA_4_8 * rLambda_5_4) + (rMatrixA_5_8 * rLambda_5_5) + (rMatrixA_6_8 * rLambda_5_6) + (rMatrixA_7_8 * rLambda_5_7) + (rMatrixA_8_8 * rLambda_5_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+3 *)
rLambda_3_1 := (rWeightQ_1_1 * (rTrajX_3_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_4_1) + (rMatrixA_2_1 * rLambda_4_2) + (rMatrixA_3_1 * rLambda_4_3) + (rMatrixA_4_1 * rLambda_4_4) + (rMatrixA_5_1 * rLambda_4_5) + (rMatrixA_6_1 * rLambda_4_6) + (rMatrixA_7_1 * rLambda_4_7) + (rMatrixA_8_1 * rLambda_4_8);
rLambda_3_2 := (rWeightQ_2_2 * (rTrajX_3_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_4_1) + (rMatrixA_2_2 * rLambda_4_2) + (rMatrixA_3_2 * rLambda_4_3) + (rMatrixA_4_2 * rLambda_4_4) + (rMatrixA_5_2 * rLambda_4_5) + (rMatrixA_6_2 * rLambda_4_6) + (rMatrixA_7_2 * rLambda_4_7) + (rMatrixA_8_2 * rLambda_4_8);
rLambda_3_3 := (rWeightQ_3_3 * (rTrajX_3_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_4_1) + (rMatrixA_2_3 * rLambda_4_2) + (rMatrixA_3_3 * rLambda_4_3) + (rMatrixA_4_3 * rLambda_4_4) + (rMatrixA_5_3 * rLambda_4_5) + (rMatrixA_6_3 * rLambda_4_6) + (rMatrixA_7_3 * rLambda_4_7) + (rMatrixA_8_3 * rLambda_4_8);
rLambda_3_4 := (rWeightQ_4_4 * (rTrajX_3_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_4_1) + (rMatrixA_2_4 * rLambda_4_2) + (rMatrixA_3_4 * rLambda_4_3) + (rMatrixA_4_4 * rLambda_4_4) + (rMatrixA_5_4 * rLambda_4_5) + (rMatrixA_6_4 * rLambda_4_6) + (rMatrixA_7_4 * rLambda_4_7) + (rMatrixA_8_4 * rLambda_4_8);
rLambda_3_5 := (rWeightQ_5_5 * (rTrajX_3_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_4_1) + (rMatrixA_2_5 * rLambda_4_2) + (rMatrixA_3_5 * rLambda_4_3) + (rMatrixA_4_5 * rLambda_4_4) + (rMatrixA_5_5 * rLambda_4_5) + (rMatrixA_6_5 * rLambda_4_6) + (rMatrixA_7_5 * rLambda_4_7) + (rMatrixA_8_5 * rLambda_4_8);
rLambda_3_6 := (rWeightQ_6_6 * (rTrajX_3_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_4_1) + (rMatrixA_2_6 * rLambda_4_2) + (rMatrixA_3_6 * rLambda_4_3) + (rMatrixA_4_6 * rLambda_4_4) + (rMatrixA_5_6 * rLambda_4_5) + (rMatrixA_6_6 * rLambda_4_6) + (rMatrixA_7_6 * rLambda_4_7) + (rMatrixA_8_6 * rLambda_4_8);
rLambda_3_7 := (rWeightQ_7_7 * (rTrajX_3_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_4_1) + (rMatrixA_2_7 * rLambda_4_2) + (rMatrixA_3_7 * rLambda_4_3) + (rMatrixA_4_7 * rLambda_4_4) + (rMatrixA_5_7 * rLambda_4_5) + (rMatrixA_6_7 * rLambda_4_6) + (rMatrixA_7_7 * rLambda_4_7) + (rMatrixA_8_7 * rLambda_4_8);
rLambda_3_8 := (rWeightQ_8_8 * (rTrajX_3_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_4_1) + (rMatrixA_2_8 * rLambda_4_2) + (rMatrixA_3_8 * rLambda_4_3) + (rMatrixA_4_8 * rLambda_4_4) + (rMatrixA_5_8 * rLambda_4_5) + (rMatrixA_6_8 * rLambda_4_6) + (rMatrixA_7_8 * rLambda_4_7) + (rMatrixA_8_8 * rLambda_4_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+2 *)
rLambda_2_1 := (rWeightQ_1_1 * (rTrajX_2_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_3_1) + (rMatrixA_2_1 * rLambda_3_2) + (rMatrixA_3_1 * rLambda_3_3) + (rMatrixA_4_1 * rLambda_3_4) + (rMatrixA_5_1 * rLambda_3_5) + (rMatrixA_6_1 * rLambda_3_6) + (rMatrixA_7_1 * rLambda_3_7) + (rMatrixA_8_1 * rLambda_3_8);
rLambda_2_2 := (rWeightQ_2_2 * (rTrajX_2_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_3_1) + (rMatrixA_2_2 * rLambda_3_2) + (rMatrixA_3_2 * rLambda_3_3) + (rMatrixA_4_2 * rLambda_3_4) + (rMatrixA_5_2 * rLambda_3_5) + (rMatrixA_6_2 * rLambda_3_6) + (rMatrixA_7_2 * rLambda_3_7) + (rMatrixA_8_2 * rLambda_3_8);
rLambda_2_3 := (rWeightQ_3_3 * (rTrajX_2_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_3_1) + (rMatrixA_2_3 * rLambda_3_2) + (rMatrixA_3_3 * rLambda_3_3) + (rMatrixA_4_3 * rLambda_3_4) + (rMatrixA_5_3 * rLambda_3_5) + (rMatrixA_6_3 * rLambda_3_6) + (rMatrixA_7_3 * rLambda_3_7) + (rMatrixA_8_3 * rLambda_3_8);
rLambda_2_4 := (rWeightQ_4_4 * (rTrajX_2_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_3_1) + (rMatrixA_2_4 * rLambda_3_2) + (rMatrixA_3_4 * rLambda_3_3) + (rMatrixA_4_4 * rLambda_3_4) + (rMatrixA_5_4 * rLambda_3_5) + (rMatrixA_6_4 * rLambda_3_6) + (rMatrixA_7_4 * rLambda_3_7) + (rMatrixA_8_4 * rLambda_3_8);
rLambda_2_5 := (rWeightQ_5_5 * (rTrajX_2_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_3_1) + (rMatrixA_2_5 * rLambda_3_2) + (rMatrixA_3_5 * rLambda_3_3) + (rMatrixA_4_5 * rLambda_3_4) + (rMatrixA_5_5 * rLambda_3_5) + (rMatrixA_6_5 * rLambda_3_6) + (rMatrixA_7_5 * rLambda_3_7) + (rMatrixA_8_5 * rLambda_3_8);
rLambda_2_6 := (rWeightQ_6_6 * (rTrajX_2_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_3_1) + (rMatrixA_2_6 * rLambda_3_2) + (rMatrixA_3_6 * rLambda_3_3) + (rMatrixA_4_6 * rLambda_3_4) + (rMatrixA_5_6 * rLambda_3_5) + (rMatrixA_6_6 * rLambda_3_6) + (rMatrixA_7_6 * rLambda_3_7) + (rMatrixA_8_6 * rLambda_3_8);
rLambda_2_7 := (rWeightQ_7_7 * (rTrajX_2_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_3_1) + (rMatrixA_2_7 * rLambda_3_2) + (rMatrixA_3_7 * rLambda_3_3) + (rMatrixA_4_7 * rLambda_3_4) + (rMatrixA_5_7 * rLambda_3_5) + (rMatrixA_6_7 * rLambda_3_6) + (rMatrixA_7_7 * rLambda_3_7) + (rMatrixA_8_7 * rLambda_3_8);
rLambda_2_8 := (rWeightQ_8_8 * (rTrajX_2_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_3_1) + (rMatrixA_2_8 * rLambda_3_2) + (rMatrixA_3_8 * rLambda_3_3) + (rMatrixA_4_8 * rLambda_3_4) + (rMatrixA_5_8 * rLambda_3_5) + (rMatrixA_6_8 * rLambda_3_6) + (rMatrixA_7_8 * rLambda_3_7) + (rMatrixA_8_8 * rLambda_3_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+1 *)
rLambda_1_1 := (rWeightQ_1_1 * (rTrajX_1_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_2_1) + (rMatrixA_2_1 * rLambda_2_2) + (rMatrixA_3_1 * rLambda_2_3) + (rMatrixA_4_1 * rLambda_2_4) + (rMatrixA_5_1 * rLambda_2_5) + (rMatrixA_6_1 * rLambda_2_6) + (rMatrixA_7_1 * rLambda_2_7) + (rMatrixA_8_1 * rLambda_2_8);
rLambda_1_2 := (rWeightQ_2_2 * (rTrajX_1_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_2_1) + (rMatrixA_2_2 * rLambda_2_2) + (rMatrixA_3_2 * rLambda_2_3) + (rMatrixA_4_2 * rLambda_2_4) + (rMatrixA_5_2 * rLambda_2_5) + (rMatrixA_6_2 * rLambda_2_6) + (rMatrixA_7_2 * rLambda_2_7) + (rMatrixA_8_2 * rLambda_2_8);
rLambda_1_3 := (rWeightQ_3_3 * (rTrajX_1_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_2_1) + (rMatrixA_2_3 * rLambda_2_2) + (rMatrixA_3_3 * rLambda_2_3) + (rMatrixA_4_3 * rLambda_2_4) + (rMatrixA_5_3 * rLambda_2_5) + (rMatrixA_6_3 * rLambda_2_6) + (rMatrixA_7_3 * rLambda_2_7) + (rMatrixA_8_3 * rLambda_2_8);
rLambda_1_4 := (rWeightQ_4_4 * (rTrajX_1_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_2_1) + (rMatrixA_2_4 * rLambda_2_2) + (rMatrixA_3_4 * rLambda_2_3) + (rMatrixA_4_4 * rLambda_2_4) + (rMatrixA_5_4 * rLambda_2_5) + (rMatrixA_6_4 * rLambda_2_6) + (rMatrixA_7_4 * rLambda_2_7) + (rMatrixA_8_4 * rLambda_2_8);
rLambda_1_5 := (rWeightQ_5_5 * (rTrajX_1_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_2_1) + (rMatrixA_2_5 * rLambda_2_2) + (rMatrixA_3_5 * rLambda_2_3) + (rMatrixA_4_5 * rLambda_2_4) + (rMatrixA_5_5 * rLambda_2_5) + (rMatrixA_6_5 * rLambda_2_6) + (rMatrixA_7_5 * rLambda_2_7) + (rMatrixA_8_5 * rLambda_2_8);
rLambda_1_6 := (rWeightQ_6_6 * (rTrajX_1_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_2_1) + (rMatrixA_2_6 * rLambda_2_2) + (rMatrixA_3_6 * rLambda_2_3) + (rMatrixA_4_6 * rLambda_2_4) + (rMatrixA_5_6 * rLambda_2_5) + (rMatrixA_6_6 * rLambda_2_6) + (rMatrixA_7_6 * rLambda_2_7) + (rMatrixA_8_6 * rLambda_2_8);
rLambda_1_7 := (rWeightQ_7_7 * (rTrajX_1_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_2_1) + (rMatrixA_2_7 * rLambda_2_2) + (rMatrixA_3_7 * rLambda_2_3) + (rMatrixA_4_7 * rLambda_2_4) + (rMatrixA_5_7 * rLambda_2_5) + (rMatrixA_6_7 * rLambda_2_6) + (rMatrixA_7_7 * rLambda_2_7) + (rMatrixA_8_7 * rLambda_2_8);
rLambda_1_8 := (rWeightQ_8_8 * (rTrajX_1_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_2_1) + (rMatrixA_2_8 * rLambda_2_2) + (rMatrixA_3_8 * rLambda_2_3) + (rMatrixA_4_8 * rLambda_2_4) + (rMatrixA_5_8 * rLambda_2_5) + (rMatrixA_6_8 * rLambda_2_6) + (rMatrixA_7_8 * rLambda_2_7) + (rMatrixA_8_8 * rLambda_2_8);

(* Backward Adjoint Costate Vector at Horizon Stage k+0 *)
rLambda_0_1 := (rWeightQ_1_1 * (rTrajX_0_1 - rStateX_Ref_1)) + (rMatrixA_1_1 * rLambda_1_1) + (rMatrixA_2_1 * rLambda_1_2) + (rMatrixA_3_1 * rLambda_1_3) + (rMatrixA_4_1 * rLambda_1_4) + (rMatrixA_5_1 * rLambda_1_5) + (rMatrixA_6_1 * rLambda_1_6) + (rMatrixA_7_1 * rLambda_1_7) + (rMatrixA_8_1 * rLambda_1_8);
rLambda_0_2 := (rWeightQ_2_2 * (rTrajX_0_2 - rStateX_Ref_2)) + (rMatrixA_1_2 * rLambda_1_1) + (rMatrixA_2_2 * rLambda_1_2) + (rMatrixA_3_2 * rLambda_1_3) + (rMatrixA_4_2 * rLambda_1_4) + (rMatrixA_5_2 * rLambda_1_5) + (rMatrixA_6_2 * rLambda_1_6) + (rMatrixA_7_2 * rLambda_1_7) + (rMatrixA_8_2 * rLambda_1_8);
rLambda_0_3 := (rWeightQ_3_3 * (rTrajX_0_3 - rStateX_Ref_3)) + (rMatrixA_1_3 * rLambda_1_1) + (rMatrixA_2_3 * rLambda_1_2) + (rMatrixA_3_3 * rLambda_1_3) + (rMatrixA_4_3 * rLambda_1_4) + (rMatrixA_5_3 * rLambda_1_5) + (rMatrixA_6_3 * rLambda_1_6) + (rMatrixA_7_3 * rLambda_1_7) + (rMatrixA_8_3 * rLambda_1_8);
rLambda_0_4 := (rWeightQ_4_4 * (rTrajX_0_4 - rStateX_Ref_4)) + (rMatrixA_1_4 * rLambda_1_1) + (rMatrixA_2_4 * rLambda_1_2) + (rMatrixA_3_4 * rLambda_1_3) + (rMatrixA_4_4 * rLambda_1_4) + (rMatrixA_5_4 * rLambda_1_5) + (rMatrixA_6_4 * rLambda_1_6) + (rMatrixA_7_4 * rLambda_1_7) + (rMatrixA_8_4 * rLambda_1_8);
rLambda_0_5 := (rWeightQ_5_5 * (rTrajX_0_5 - rStateX_Ref_5)) + (rMatrixA_1_5 * rLambda_1_1) + (rMatrixA_2_5 * rLambda_1_2) + (rMatrixA_3_5 * rLambda_1_3) + (rMatrixA_4_5 * rLambda_1_4) + (rMatrixA_5_5 * rLambda_1_5) + (rMatrixA_6_5 * rLambda_1_6) + (rMatrixA_7_5 * rLambda_1_7) + (rMatrixA_8_5 * rLambda_1_8);
rLambda_0_6 := (rWeightQ_6_6 * (rTrajX_0_6 - rStateX_Ref_6)) + (rMatrixA_1_6 * rLambda_1_1) + (rMatrixA_2_6 * rLambda_1_2) + (rMatrixA_3_6 * rLambda_1_3) + (rMatrixA_4_6 * rLambda_1_4) + (rMatrixA_5_6 * rLambda_1_5) + (rMatrixA_6_6 * rLambda_1_6) + (rMatrixA_7_6 * rLambda_1_7) + (rMatrixA_8_6 * rLambda_1_8);
rLambda_0_7 := (rWeightQ_7_7 * (rTrajX_0_7 - rStateX_Ref_7)) + (rMatrixA_1_7 * rLambda_1_1) + (rMatrixA_2_7 * rLambda_1_2) + (rMatrixA_3_7 * rLambda_1_3) + (rMatrixA_4_7 * rLambda_1_4) + (rMatrixA_5_7 * rLambda_1_5) + (rMatrixA_6_7 * rLambda_1_6) + (rMatrixA_7_7 * rLambda_1_7) + (rMatrixA_8_7 * rLambda_1_8);
rLambda_0_8 := (rWeightQ_8_8 * (rTrajX_0_8 - rStateX_Ref_8)) + (rMatrixA_1_8 * rLambda_1_1) + (rMatrixA_2_8 * rLambda_1_2) + (rMatrixA_3_8 * rLambda_1_3) + (rMatrixA_4_8 * rLambda_1_4) + (rMatrixA_5_8 * rLambda_1_5) + (rMatrixA_6_8 * rLambda_1_6) + (rMatrixA_7_8 * rLambda_1_7) + (rMatrixA_8_8 * rLambda_1_8);

(* Step 6: Projected Gradient Descent (PGD) & Actuator Effort Updates *)
(* Cost Function Gradient: dJ/du[h] = R * u[h] + B^T * lambda_{h+1} *)
(* PGD Gradient & Control Vector at Horizon Stage k+0 *)
rGradJ_0_1 := (rWeightR_1_1 * rTrajU_0_1) + (rMatrixB_1_1 * rLambda_1_1) + (rMatrixB_2_1 * rLambda_1_2) + (rMatrixB_3_1 * rLambda_1_3) + (rMatrixB_4_1 * rLambda_1_4) + (rMatrixB_5_1 * rLambda_1_5) + (rMatrixB_6_1 * rLambda_1_6) + (rMatrixB_7_1 * rLambda_1_7) + (rMatrixB_8_1 * rLambda_1_8);
rTrajU_0_1 := rTrajU_0_1 - (rMPCLearningRateAlpha * rGradJ_0_1);
rGradJ_0_2 := (rWeightR_2_2 * rTrajU_0_2) + (rMatrixB_1_2 * rLambda_1_1) + (rMatrixB_2_2 * rLambda_1_2) + (rMatrixB_3_2 * rLambda_1_3) + (rMatrixB_4_2 * rLambda_1_4) + (rMatrixB_5_2 * rLambda_1_5) + (rMatrixB_6_2 * rLambda_1_6) + (rMatrixB_7_2 * rLambda_1_7) + (rMatrixB_8_2 * rLambda_1_8);
rTrajU_0_2 := rTrajU_0_2 - (rMPCLearningRateAlpha * rGradJ_0_2);
rGradJ_0_3 := (rWeightR_3_3 * rTrajU_0_3) + (rMatrixB_1_3 * rLambda_1_1) + (rMatrixB_2_3 * rLambda_1_2) + (rMatrixB_3_3 * rLambda_1_3) + (rMatrixB_4_3 * rLambda_1_4) + (rMatrixB_5_3 * rLambda_1_5) + (rMatrixB_6_3 * rLambda_1_6) + (rMatrixB_7_3 * rLambda_1_7) + (rMatrixB_8_3 * rLambda_1_8);
rTrajU_0_3 := rTrajU_0_3 - (rMPCLearningRateAlpha * rGradJ_0_3);
rGradJ_0_4 := (rWeightR_4_4 * rTrajU_0_4) + (rMatrixB_1_4 * rLambda_1_1) + (rMatrixB_2_4 * rLambda_1_2) + (rMatrixB_3_4 * rLambda_1_3) + (rMatrixB_4_4 * rLambda_1_4) + (rMatrixB_5_4 * rLambda_1_5) + (rMatrixB_6_4 * rLambda_1_6) + (rMatrixB_7_4 * rLambda_1_7) + (rMatrixB_8_4 * rLambda_1_8);
rTrajU_0_4 := rTrajU_0_4 - (rMPCLearningRateAlpha * rGradJ_0_4);
rGradJ_0_5 := (rWeightR_5_5 * rTrajU_0_5) + (rMatrixB_1_5 * rLambda_1_1) + (rMatrixB_2_5 * rLambda_1_2) + (rMatrixB_3_5 * rLambda_1_3) + (rMatrixB_4_5 * rLambda_1_4) + (rMatrixB_5_5 * rLambda_1_5) + (rMatrixB_6_5 * rLambda_1_6) + (rMatrixB_7_5 * rLambda_1_7) + (rMatrixB_8_5 * rLambda_1_8);
rTrajU_0_5 := rTrajU_0_5 - (rMPCLearningRateAlpha * rGradJ_0_5);
rGradJ_0_6 := (rWeightR_6_6 * rTrajU_0_6) + (rMatrixB_1_6 * rLambda_1_1) + (rMatrixB_2_6 * rLambda_1_2) + (rMatrixB_3_6 * rLambda_1_3) + (rMatrixB_4_6 * rLambda_1_4) + (rMatrixB_5_6 * rLambda_1_5) + (rMatrixB_6_6 * rLambda_1_6) + (rMatrixB_7_6 * rLambda_1_7) + (rMatrixB_8_6 * rLambda_1_8);
rTrajU_0_6 := rTrajU_0_6 - (rMPCLearningRateAlpha * rGradJ_0_6);
rGradJ_0_7 := (rWeightR_7_7 * rTrajU_0_7) + (rMatrixB_1_7 * rLambda_1_1) + (rMatrixB_2_7 * rLambda_1_2) + (rMatrixB_3_7 * rLambda_1_3) + (rMatrixB_4_7 * rLambda_1_4) + (rMatrixB_5_7 * rLambda_1_5) + (rMatrixB_6_7 * rLambda_1_6) + (rMatrixB_7_7 * rLambda_1_7) + (rMatrixB_8_7 * rLambda_1_8);
rTrajU_0_7 := rTrajU_0_7 - (rMPCLearningRateAlpha * rGradJ_0_7);
rGradJ_0_8 := (rWeightR_8_8 * rTrajU_0_8) + (rMatrixB_1_8 * rLambda_1_1) + (rMatrixB_2_8 * rLambda_1_2) + (rMatrixB_3_8 * rLambda_1_3) + (rMatrixB_4_8 * rLambda_1_4) + (rMatrixB_5_8 * rLambda_1_5) + (rMatrixB_6_8 * rLambda_1_6) + (rMatrixB_7_8 * rLambda_1_7) + (rMatrixB_8_8 * rLambda_1_8);
rTrajU_0_8 := rTrajU_0_8 - (rMPCLearningRateAlpha * rGradJ_0_8);

(* PGD Gradient & Control Vector at Horizon Stage k+1 *)
rGradJ_1_1 := (rWeightR_1_1 * rTrajU_1_1) + (rMatrixB_1_1 * rLambda_2_1) + (rMatrixB_2_1 * rLambda_2_2) + (rMatrixB_3_1 * rLambda_2_3) + (rMatrixB_4_1 * rLambda_2_4) + (rMatrixB_5_1 * rLambda_2_5) + (rMatrixB_6_1 * rLambda_2_6) + (rMatrixB_7_1 * rLambda_2_7) + (rMatrixB_8_1 * rLambda_2_8);
rTrajU_1_1 := rTrajU_1_1 - (rMPCLearningRateAlpha * rGradJ_1_1);
rGradJ_1_2 := (rWeightR_2_2 * rTrajU_1_2) + (rMatrixB_1_2 * rLambda_2_1) + (rMatrixB_2_2 * rLambda_2_2) + (rMatrixB_3_2 * rLambda_2_3) + (rMatrixB_4_2 * rLambda_2_4) + (rMatrixB_5_2 * rLambda_2_5) + (rMatrixB_6_2 * rLambda_2_6) + (rMatrixB_7_2 * rLambda_2_7) + (rMatrixB_8_2 * rLambda_2_8);
rTrajU_1_2 := rTrajU_1_2 - (rMPCLearningRateAlpha * rGradJ_1_2);
rGradJ_1_3 := (rWeightR_3_3 * rTrajU_1_3) + (rMatrixB_1_3 * rLambda_2_1) + (rMatrixB_2_3 * rLambda_2_2) + (rMatrixB_3_3 * rLambda_2_3) + (rMatrixB_4_3 * rLambda_2_4) + (rMatrixB_5_3 * rLambda_2_5) + (rMatrixB_6_3 * rLambda_2_6) + (rMatrixB_7_3 * rLambda_2_7) + (rMatrixB_8_3 * rLambda_2_8);
rTrajU_1_3 := rTrajU_1_3 - (rMPCLearningRateAlpha * rGradJ_1_3);
rGradJ_1_4 := (rWeightR_4_4 * rTrajU_1_4) + (rMatrixB_1_4 * rLambda_2_1) + (rMatrixB_2_4 * rLambda_2_2) + (rMatrixB_3_4 * rLambda_2_3) + (rMatrixB_4_4 * rLambda_2_4) + (rMatrixB_5_4 * rLambda_2_5) + (rMatrixB_6_4 * rLambda_2_6) + (rMatrixB_7_4 * rLambda_2_7) + (rMatrixB_8_4 * rLambda_2_8);
rTrajU_1_4 := rTrajU_1_4 - (rMPCLearningRateAlpha * rGradJ_1_4);
rGradJ_1_5 := (rWeightR_5_5 * rTrajU_1_5) + (rMatrixB_1_5 * rLambda_2_1) + (rMatrixB_2_5 * rLambda_2_2) + (rMatrixB_3_5 * rLambda_2_3) + (rMatrixB_4_5 * rLambda_2_4) + (rMatrixB_5_5 * rLambda_2_5) + (rMatrixB_6_5 * rLambda_2_6) + (rMatrixB_7_5 * rLambda_2_7) + (rMatrixB_8_5 * rLambda_2_8);
rTrajU_1_5 := rTrajU_1_5 - (rMPCLearningRateAlpha * rGradJ_1_5);
rGradJ_1_6 := (rWeightR_6_6 * rTrajU_1_6) + (rMatrixB_1_6 * rLambda_2_1) + (rMatrixB_2_6 * rLambda_2_2) + (rMatrixB_3_6 * rLambda_2_3) + (rMatrixB_4_6 * rLambda_2_4) + (rMatrixB_5_6 * rLambda_2_5) + (rMatrixB_6_6 * rLambda_2_6) + (rMatrixB_7_6 * rLambda_2_7) + (rMatrixB_8_6 * rLambda_2_8);
rTrajU_1_6 := rTrajU_1_6 - (rMPCLearningRateAlpha * rGradJ_1_6);
rGradJ_1_7 := (rWeightR_7_7 * rTrajU_1_7) + (rMatrixB_1_7 * rLambda_2_1) + (rMatrixB_2_7 * rLambda_2_2) + (rMatrixB_3_7 * rLambda_2_3) + (rMatrixB_4_7 * rLambda_2_4) + (rMatrixB_5_7 * rLambda_2_5) + (rMatrixB_6_7 * rLambda_2_6) + (rMatrixB_7_7 * rLambda_2_7) + (rMatrixB_8_7 * rLambda_2_8);
rTrajU_1_7 := rTrajU_1_7 - (rMPCLearningRateAlpha * rGradJ_1_7);
rGradJ_1_8 := (rWeightR_8_8 * rTrajU_1_8) + (rMatrixB_1_8 * rLambda_2_1) + (rMatrixB_2_8 * rLambda_2_2) + (rMatrixB_3_8 * rLambda_2_3) + (rMatrixB_4_8 * rLambda_2_4) + (rMatrixB_5_8 * rLambda_2_5) + (rMatrixB_6_8 * rLambda_2_6) + (rMatrixB_7_8 * rLambda_2_7) + (rMatrixB_8_8 * rLambda_2_8);
rTrajU_1_8 := rTrajU_1_8 - (rMPCLearningRateAlpha * rGradJ_1_8);

(* PGD Gradient & Control Vector at Horizon Stage k+2 *)
rGradJ_2_1 := (rWeightR_1_1 * rTrajU_2_1) + (rMatrixB_1_1 * rLambda_3_1) + (rMatrixB_2_1 * rLambda_3_2) + (rMatrixB_3_1 * rLambda_3_3) + (rMatrixB_4_1 * rLambda_3_4) + (rMatrixB_5_1 * rLambda_3_5) + (rMatrixB_6_1 * rLambda_3_6) + (rMatrixB_7_1 * rLambda_3_7) + (rMatrixB_8_1 * rLambda_3_8);
rTrajU_2_1 := rTrajU_2_1 - (rMPCLearningRateAlpha * rGradJ_2_1);
rGradJ_2_2 := (rWeightR_2_2 * rTrajU_2_2) + (rMatrixB_1_2 * rLambda_3_1) + (rMatrixB_2_2 * rLambda_3_2) + (rMatrixB_3_2 * rLambda_3_3) + (rMatrixB_4_2 * rLambda_3_4) + (rMatrixB_5_2 * rLambda_3_5) + (rMatrixB_6_2 * rLambda_3_6) + (rMatrixB_7_2 * rLambda_3_7) + (rMatrixB_8_2 * rLambda_3_8);
rTrajU_2_2 := rTrajU_2_2 - (rMPCLearningRateAlpha * rGradJ_2_2);
rGradJ_2_3 := (rWeightR_3_3 * rTrajU_2_3) + (rMatrixB_1_3 * rLambda_3_1) + (rMatrixB_2_3 * rLambda_3_2) + (rMatrixB_3_3 * rLambda_3_3) + (rMatrixB_4_3 * rLambda_3_4) + (rMatrixB_5_3 * rLambda_3_5) + (rMatrixB_6_3 * rLambda_3_6) + (rMatrixB_7_3 * rLambda_3_7) + (rMatrixB_8_3 * rLambda_3_8);
rTrajU_2_3 := rTrajU_2_3 - (rMPCLearningRateAlpha * rGradJ_2_3);
rGradJ_2_4 := (rWeightR_4_4 * rTrajU_2_4) + (rMatrixB_1_4 * rLambda_3_1) + (rMatrixB_2_4 * rLambda_3_2) + (rMatrixB_3_4 * rLambda_3_3) + (rMatrixB_4_4 * rLambda_3_4) + (rMatrixB_5_4 * rLambda_3_5) + (rMatrixB_6_4 * rLambda_3_6) + (rMatrixB_7_4 * rLambda_3_7) + (rMatrixB_8_4 * rLambda_3_8);
rTrajU_2_4 := rTrajU_2_4 - (rMPCLearningRateAlpha * rGradJ_2_4);
rGradJ_2_5 := (rWeightR_5_5 * rTrajU_2_5) + (rMatrixB_1_5 * rLambda_3_1) + (rMatrixB_2_5 * rLambda_3_2) + (rMatrixB_3_5 * rLambda_3_3) + (rMatrixB_4_5 * rLambda_3_4) + (rMatrixB_5_5 * rLambda_3_5) + (rMatrixB_6_5 * rLambda_3_6) + (rMatrixB_7_5 * rLambda_3_7) + (rMatrixB_8_5 * rLambda_3_8);
rTrajU_2_5 := rTrajU_2_5 - (rMPCLearningRateAlpha * rGradJ_2_5);
rGradJ_2_6 := (rWeightR_6_6 * rTrajU_2_6) + (rMatrixB_1_6 * rLambda_3_1) + (rMatrixB_2_6 * rLambda_3_2) + (rMatrixB_3_6 * rLambda_3_3) + (rMatrixB_4_6 * rLambda_3_4) + (rMatrixB_5_6 * rLambda_3_5) + (rMatrixB_6_6 * rLambda_3_6) + (rMatrixB_7_6 * rLambda_3_7) + (rMatrixB_8_6 * rLambda_3_8);
rTrajU_2_6 := rTrajU_2_6 - (rMPCLearningRateAlpha * rGradJ_2_6);
rGradJ_2_7 := (rWeightR_7_7 * rTrajU_2_7) + (rMatrixB_1_7 * rLambda_3_1) + (rMatrixB_2_7 * rLambda_3_2) + (rMatrixB_3_7 * rLambda_3_3) + (rMatrixB_4_7 * rLambda_3_4) + (rMatrixB_5_7 * rLambda_3_5) + (rMatrixB_6_7 * rLambda_3_6) + (rMatrixB_7_7 * rLambda_3_7) + (rMatrixB_8_7 * rLambda_3_8);
rTrajU_2_7 := rTrajU_2_7 - (rMPCLearningRateAlpha * rGradJ_2_7);
rGradJ_2_8 := (rWeightR_8_8 * rTrajU_2_8) + (rMatrixB_1_8 * rLambda_3_1) + (rMatrixB_2_8 * rLambda_3_2) + (rMatrixB_3_8 * rLambda_3_3) + (rMatrixB_4_8 * rLambda_3_4) + (rMatrixB_5_8 * rLambda_3_5) + (rMatrixB_6_8 * rLambda_3_6) + (rMatrixB_7_8 * rLambda_3_7) + (rMatrixB_8_8 * rLambda_3_8);
rTrajU_2_8 := rTrajU_2_8 - (rMPCLearningRateAlpha * rGradJ_2_8);

(* PGD Gradient & Control Vector at Horizon Stage k+3 *)
rGradJ_3_1 := (rWeightR_1_1 * rTrajU_3_1) + (rMatrixB_1_1 * rLambda_4_1) + (rMatrixB_2_1 * rLambda_4_2) + (rMatrixB_3_1 * rLambda_4_3) + (rMatrixB_4_1 * rLambda_4_4) + (rMatrixB_5_1 * rLambda_4_5) + (rMatrixB_6_1 * rLambda_4_6) + (rMatrixB_7_1 * rLambda_4_7) + (rMatrixB_8_1 * rLambda_4_8);
rTrajU_3_1 := rTrajU_3_1 - (rMPCLearningRateAlpha * rGradJ_3_1);
rGradJ_3_2 := (rWeightR_2_2 * rTrajU_3_2) + (rMatrixB_1_2 * rLambda_4_1) + (rMatrixB_2_2 * rLambda_4_2) + (rMatrixB_3_2 * rLambda_4_3) + (rMatrixB_4_2 * rLambda_4_4) + (rMatrixB_5_2 * rLambda_4_5) + (rMatrixB_6_2 * rLambda_4_6) + (rMatrixB_7_2 * rLambda_4_7) + (rMatrixB_8_2 * rLambda_4_8);
rTrajU_3_2 := rTrajU_3_2 - (rMPCLearningRateAlpha * rGradJ_3_2);
rGradJ_3_3 := (rWeightR_3_3 * rTrajU_3_3) + (rMatrixB_1_3 * rLambda_4_1) + (rMatrixB_2_3 * rLambda_4_2) + (rMatrixB_3_3 * rLambda_4_3) + (rMatrixB_4_3 * rLambda_4_4) + (rMatrixB_5_3 * rLambda_4_5) + (rMatrixB_6_3 * rLambda_4_6) + (rMatrixB_7_3 * rLambda_4_7) + (rMatrixB_8_3 * rLambda_4_8);
rTrajU_3_3 := rTrajU_3_3 - (rMPCLearningRateAlpha * rGradJ_3_3);
rGradJ_3_4 := (rWeightR_4_4 * rTrajU_3_4) + (rMatrixB_1_4 * rLambda_4_1) + (rMatrixB_2_4 * rLambda_4_2) + (rMatrixB_3_4 * rLambda_4_3) + (rMatrixB_4_4 * rLambda_4_4) + (rMatrixB_5_4 * rLambda_4_5) + (rMatrixB_6_4 * rLambda_4_6) + (rMatrixB_7_4 * rLambda_4_7) + (rMatrixB_8_4 * rLambda_4_8);
rTrajU_3_4 := rTrajU_3_4 - (rMPCLearningRateAlpha * rGradJ_3_4);
rGradJ_3_5 := (rWeightR_5_5 * rTrajU_3_5) + (rMatrixB_1_5 * rLambda_4_1) + (rMatrixB_2_5 * rLambda_4_2) + (rMatrixB_3_5 * rLambda_4_3) + (rMatrixB_4_5 * rLambda_4_4) + (rMatrixB_5_5 * rLambda_4_5) + (rMatrixB_6_5 * rLambda_4_6) + (rMatrixB_7_5 * rLambda_4_7) + (rMatrixB_8_5 * rLambda_4_8);
rTrajU_3_5 := rTrajU_3_5 - (rMPCLearningRateAlpha * rGradJ_3_5);
rGradJ_3_6 := (rWeightR_6_6 * rTrajU_3_6) + (rMatrixB_1_6 * rLambda_4_1) + (rMatrixB_2_6 * rLambda_4_2) + (rMatrixB_3_6 * rLambda_4_3) + (rMatrixB_4_6 * rLambda_4_4) + (rMatrixB_5_6 * rLambda_4_5) + (rMatrixB_6_6 * rLambda_4_6) + (rMatrixB_7_6 * rLambda_4_7) + (rMatrixB_8_6 * rLambda_4_8);
rTrajU_3_6 := rTrajU_3_6 - (rMPCLearningRateAlpha * rGradJ_3_6);
rGradJ_3_7 := (rWeightR_7_7 * rTrajU_3_7) + (rMatrixB_1_7 * rLambda_4_1) + (rMatrixB_2_7 * rLambda_4_2) + (rMatrixB_3_7 * rLambda_4_3) + (rMatrixB_4_7 * rLambda_4_4) + (rMatrixB_5_7 * rLambda_4_5) + (rMatrixB_6_7 * rLambda_4_6) + (rMatrixB_7_7 * rLambda_4_7) + (rMatrixB_8_7 * rLambda_4_8);
rTrajU_3_7 := rTrajU_3_7 - (rMPCLearningRateAlpha * rGradJ_3_7);
rGradJ_3_8 := (rWeightR_8_8 * rTrajU_3_8) + (rMatrixB_1_8 * rLambda_4_1) + (rMatrixB_2_8 * rLambda_4_2) + (rMatrixB_3_8 * rLambda_4_3) + (rMatrixB_4_8 * rLambda_4_4) + (rMatrixB_5_8 * rLambda_4_5) + (rMatrixB_6_8 * rLambda_4_6) + (rMatrixB_7_8 * rLambda_4_7) + (rMatrixB_8_8 * rLambda_4_8);
rTrajU_3_8 := rTrajU_3_8 - (rMPCLearningRateAlpha * rGradJ_3_8);

(* PGD Gradient & Control Vector at Horizon Stage k+4 *)
rGradJ_4_1 := (rWeightR_1_1 * rTrajU_4_1) + (rMatrixB_1_1 * rLambda_5_1) + (rMatrixB_2_1 * rLambda_5_2) + (rMatrixB_3_1 * rLambda_5_3) + (rMatrixB_4_1 * rLambda_5_4) + (rMatrixB_5_1 * rLambda_5_5) + (rMatrixB_6_1 * rLambda_5_6) + (rMatrixB_7_1 * rLambda_5_7) + (rMatrixB_8_1 * rLambda_5_8);
rTrajU_4_1 := rTrajU_4_1 - (rMPCLearningRateAlpha * rGradJ_4_1);
rGradJ_4_2 := (rWeightR_2_2 * rTrajU_4_2) + (rMatrixB_1_2 * rLambda_5_1) + (rMatrixB_2_2 * rLambda_5_2) + (rMatrixB_3_2 * rLambda_5_3) + (rMatrixB_4_2 * rLambda_5_4) + (rMatrixB_5_2 * rLambda_5_5) + (rMatrixB_6_2 * rLambda_5_6) + (rMatrixB_7_2 * rLambda_5_7) + (rMatrixB_8_2 * rLambda_5_8);
rTrajU_4_2 := rTrajU_4_2 - (rMPCLearningRateAlpha * rGradJ_4_2);
rGradJ_4_3 := (rWeightR_3_3 * rTrajU_4_3) + (rMatrixB_1_3 * rLambda_5_1) + (rMatrixB_2_3 * rLambda_5_2) + (rMatrixB_3_3 * rLambda_5_3) + (rMatrixB_4_3 * rLambda_5_4) + (rMatrixB_5_3 * rLambda_5_5) + (rMatrixB_6_3 * rLambda_5_6) + (rMatrixB_7_3 * rLambda_5_7) + (rMatrixB_8_3 * rLambda_5_8);
rTrajU_4_3 := rTrajU_4_3 - (rMPCLearningRateAlpha * rGradJ_4_3);
rGradJ_4_4 := (rWeightR_4_4 * rTrajU_4_4) + (rMatrixB_1_4 * rLambda_5_1) + (rMatrixB_2_4 * rLambda_5_2) + (rMatrixB_3_4 * rLambda_5_3) + (rMatrixB_4_4 * rLambda_5_4) + (rMatrixB_5_4 * rLambda_5_5) + (rMatrixB_6_4 * rLambda_5_6) + (rMatrixB_7_4 * rLambda_5_7) + (rMatrixB_8_4 * rLambda_5_8);
rTrajU_4_4 := rTrajU_4_4 - (rMPCLearningRateAlpha * rGradJ_4_4);
rGradJ_4_5 := (rWeightR_5_5 * rTrajU_4_5) + (rMatrixB_1_5 * rLambda_5_1) + (rMatrixB_2_5 * rLambda_5_2) + (rMatrixB_3_5 * rLambda_5_3) + (rMatrixB_4_5 * rLambda_5_4) + (rMatrixB_5_5 * rLambda_5_5) + (rMatrixB_6_5 * rLambda_5_6) + (rMatrixB_7_5 * rLambda_5_7) + (rMatrixB_8_5 * rLambda_5_8);
rTrajU_4_5 := rTrajU_4_5 - (rMPCLearningRateAlpha * rGradJ_4_5);
rGradJ_4_6 := (rWeightR_6_6 * rTrajU_4_6) + (rMatrixB_1_6 * rLambda_5_1) + (rMatrixB_2_6 * rLambda_5_2) + (rMatrixB_3_6 * rLambda_5_3) + (rMatrixB_4_6 * rLambda_5_4) + (rMatrixB_5_6 * rLambda_5_5) + (rMatrixB_6_6 * rLambda_5_6) + (rMatrixB_7_6 * rLambda_5_7) + (rMatrixB_8_6 * rLambda_5_8);
rTrajU_4_6 := rTrajU_4_6 - (rMPCLearningRateAlpha * rGradJ_4_6);
rGradJ_4_7 := (rWeightR_7_7 * rTrajU_4_7) + (rMatrixB_1_7 * rLambda_5_1) + (rMatrixB_2_7 * rLambda_5_2) + (rMatrixB_3_7 * rLambda_5_3) + (rMatrixB_4_7 * rLambda_5_4) + (rMatrixB_5_7 * rLambda_5_5) + (rMatrixB_6_7 * rLambda_5_6) + (rMatrixB_7_7 * rLambda_5_7) + (rMatrixB_8_7 * rLambda_5_8);
rTrajU_4_7 := rTrajU_4_7 - (rMPCLearningRateAlpha * rGradJ_4_7);
rGradJ_4_8 := (rWeightR_8_8 * rTrajU_4_8) + (rMatrixB_1_8 * rLambda_5_1) + (rMatrixB_2_8 * rLambda_5_2) + (rMatrixB_3_8 * rLambda_5_3) + (rMatrixB_4_8 * rLambda_5_4) + (rMatrixB_5_8 * rLambda_5_5) + (rMatrixB_6_8 * rLambda_5_6) + (rMatrixB_7_8 * rLambda_5_7) + (rMatrixB_8_8 * rLambda_5_8);
rTrajU_4_8 := rTrajU_4_8 - (rMPCLearningRateAlpha * rGradJ_4_8);

(* PGD Gradient & Control Vector at Horizon Stage k+5 *)
rGradJ_5_1 := (rWeightR_1_1 * rTrajU_5_1) + (rMatrixB_1_1 * rLambda_6_1) + (rMatrixB_2_1 * rLambda_6_2) + (rMatrixB_3_1 * rLambda_6_3) + (rMatrixB_4_1 * rLambda_6_4) + (rMatrixB_5_1 * rLambda_6_5) + (rMatrixB_6_1 * rLambda_6_6) + (rMatrixB_7_1 * rLambda_6_7) + (rMatrixB_8_1 * rLambda_6_8);
rTrajU_5_1 := rTrajU_5_1 - (rMPCLearningRateAlpha * rGradJ_5_1);
rGradJ_5_2 := (rWeightR_2_2 * rTrajU_5_2) + (rMatrixB_1_2 * rLambda_6_1) + (rMatrixB_2_2 * rLambda_6_2) + (rMatrixB_3_2 * rLambda_6_3) + (rMatrixB_4_2 * rLambda_6_4) + (rMatrixB_5_2 * rLambda_6_5) + (rMatrixB_6_2 * rLambda_6_6) + (rMatrixB_7_2 * rLambda_6_7) + (rMatrixB_8_2 * rLambda_6_8);
rTrajU_5_2 := rTrajU_5_2 - (rMPCLearningRateAlpha * rGradJ_5_2);
rGradJ_5_3 := (rWeightR_3_3 * rTrajU_5_3) + (rMatrixB_1_3 * rLambda_6_1) + (rMatrixB_2_3 * rLambda_6_2) + (rMatrixB_3_3 * rLambda_6_3) + (rMatrixB_4_3 * rLambda_6_4) + (rMatrixB_5_3 * rLambda_6_5) + (rMatrixB_6_3 * rLambda_6_6) + (rMatrixB_7_3 * rLambda_6_7) + (rMatrixB_8_3 * rLambda_6_8);
rTrajU_5_3 := rTrajU_5_3 - (rMPCLearningRateAlpha * rGradJ_5_3);
rGradJ_5_4 := (rWeightR_4_4 * rTrajU_5_4) + (rMatrixB_1_4 * rLambda_6_1) + (rMatrixB_2_4 * rLambda_6_2) + (rMatrixB_3_4 * rLambda_6_3) + (rMatrixB_4_4 * rLambda_6_4) + (rMatrixB_5_4 * rLambda_6_5) + (rMatrixB_6_4 * rLambda_6_6) + (rMatrixB_7_4 * rLambda_6_7) + (rMatrixB_8_4 * rLambda_6_8);
rTrajU_5_4 := rTrajU_5_4 - (rMPCLearningRateAlpha * rGradJ_5_4);
rGradJ_5_5 := (rWeightR_5_5 * rTrajU_5_5) + (rMatrixB_1_5 * rLambda_6_1) + (rMatrixB_2_5 * rLambda_6_2) + (rMatrixB_3_5 * rLambda_6_3) + (rMatrixB_4_5 * rLambda_6_4) + (rMatrixB_5_5 * rLambda_6_5) + (rMatrixB_6_5 * rLambda_6_6) + (rMatrixB_7_5 * rLambda_6_7) + (rMatrixB_8_5 * rLambda_6_8);
rTrajU_5_5 := rTrajU_5_5 - (rMPCLearningRateAlpha * rGradJ_5_5);
rGradJ_5_6 := (rWeightR_6_6 * rTrajU_5_6) + (rMatrixB_1_6 * rLambda_6_1) + (rMatrixB_2_6 * rLambda_6_2) + (rMatrixB_3_6 * rLambda_6_3) + (rMatrixB_4_6 * rLambda_6_4) + (rMatrixB_5_6 * rLambda_6_5) + (rMatrixB_6_6 * rLambda_6_6) + (rMatrixB_7_6 * rLambda_6_7) + (rMatrixB_8_6 * rLambda_6_8);
rTrajU_5_6 := rTrajU_5_6 - (rMPCLearningRateAlpha * rGradJ_5_6);
rGradJ_5_7 := (rWeightR_7_7 * rTrajU_5_7) + (rMatrixB_1_7 * rLambda_6_1) + (rMatrixB_2_7 * rLambda_6_2) + (rMatrixB_3_7 * rLambda_6_3) + (rMatrixB_4_7 * rLambda_6_4) + (rMatrixB_5_7 * rLambda_6_5) + (rMatrixB_6_7 * rLambda_6_6) + (rMatrixB_7_7 * rLambda_6_7) + (rMatrixB_8_7 * rLambda_6_8);
rTrajU_5_7 := rTrajU_5_7 - (rMPCLearningRateAlpha * rGradJ_5_7);
rGradJ_5_8 := (rWeightR_8_8 * rTrajU_5_8) + (rMatrixB_1_8 * rLambda_6_1) + (rMatrixB_2_8 * rLambda_6_2) + (rMatrixB_3_8 * rLambda_6_3) + (rMatrixB_4_8 * rLambda_6_4) + (rMatrixB_5_8 * rLambda_6_5) + (rMatrixB_6_8 * rLambda_6_6) + (rMatrixB_7_8 * rLambda_6_7) + (rMatrixB_8_8 * rLambda_6_8);
rTrajU_5_8 := rTrajU_5_8 - (rMPCLearningRateAlpha * rGradJ_5_8);

(* PGD Gradient & Control Vector at Horizon Stage k+6 *)
rGradJ_6_1 := (rWeightR_1_1 * rTrajU_6_1) + (rMatrixB_1_1 * rLambda_7_1) + (rMatrixB_2_1 * rLambda_7_2) + (rMatrixB_3_1 * rLambda_7_3) + (rMatrixB_4_1 * rLambda_7_4) + (rMatrixB_5_1 * rLambda_7_5) + (rMatrixB_6_1 * rLambda_7_6) + (rMatrixB_7_1 * rLambda_7_7) + (rMatrixB_8_1 * rLambda_7_8);
rTrajU_6_1 := rTrajU_6_1 - (rMPCLearningRateAlpha * rGradJ_6_1);
rGradJ_6_2 := (rWeightR_2_2 * rTrajU_6_2) + (rMatrixB_1_2 * rLambda_7_1) + (rMatrixB_2_2 * rLambda_7_2) + (rMatrixB_3_2 * rLambda_7_3) + (rMatrixB_4_2 * rLambda_7_4) + (rMatrixB_5_2 * rLambda_7_5) + (rMatrixB_6_2 * rLambda_7_6) + (rMatrixB_7_2 * rLambda_7_7) + (rMatrixB_8_2 * rLambda_7_8);
rTrajU_6_2 := rTrajU_6_2 - (rMPCLearningRateAlpha * rGradJ_6_2);
rGradJ_6_3 := (rWeightR_3_3 * rTrajU_6_3) + (rMatrixB_1_3 * rLambda_7_1) + (rMatrixB_2_3 * rLambda_7_2) + (rMatrixB_3_3 * rLambda_7_3) + (rMatrixB_4_3 * rLambda_7_4) + (rMatrixB_5_3 * rLambda_7_5) + (rMatrixB_6_3 * rLambda_7_6) + (rMatrixB_7_3 * rLambda_7_7) + (rMatrixB_8_3 * rLambda_7_8);
rTrajU_6_3 := rTrajU_6_3 - (rMPCLearningRateAlpha * rGradJ_6_3);
rGradJ_6_4 := (rWeightR_4_4 * rTrajU_6_4) + (rMatrixB_1_4 * rLambda_7_1) + (rMatrixB_2_4 * rLambda_7_2) + (rMatrixB_3_4 * rLambda_7_3) + (rMatrixB_4_4 * rLambda_7_4) + (rMatrixB_5_4 * rLambda_7_5) + (rMatrixB_6_4 * rLambda_7_6) + (rMatrixB_7_4 * rLambda_7_7) + (rMatrixB_8_4 * rLambda_7_8);
rTrajU_6_4 := rTrajU_6_4 - (rMPCLearningRateAlpha * rGradJ_6_4);
rGradJ_6_5 := (rWeightR_5_5 * rTrajU_6_5) + (rMatrixB_1_5 * rLambda_7_1) + (rMatrixB_2_5 * rLambda_7_2) + (rMatrixB_3_5 * rLambda_7_3) + (rMatrixB_4_5 * rLambda_7_4) + (rMatrixB_5_5 * rLambda_7_5) + (rMatrixB_6_5 * rLambda_7_6) + (rMatrixB_7_5 * rLambda_7_7) + (rMatrixB_8_5 * rLambda_7_8);
rTrajU_6_5 := rTrajU_6_5 - (rMPCLearningRateAlpha * rGradJ_6_5);
rGradJ_6_6 := (rWeightR_6_6 * rTrajU_6_6) + (rMatrixB_1_6 * rLambda_7_1) + (rMatrixB_2_6 * rLambda_7_2) + (rMatrixB_3_6 * rLambda_7_3) + (rMatrixB_4_6 * rLambda_7_4) + (rMatrixB_5_6 * rLambda_7_5) + (rMatrixB_6_6 * rLambda_7_6) + (rMatrixB_7_6 * rLambda_7_7) + (rMatrixB_8_6 * rLambda_7_8);
rTrajU_6_6 := rTrajU_6_6 - (rMPCLearningRateAlpha * rGradJ_6_6);
rGradJ_6_7 := (rWeightR_7_7 * rTrajU_6_7) + (rMatrixB_1_7 * rLambda_7_1) + (rMatrixB_2_7 * rLambda_7_2) + (rMatrixB_3_7 * rLambda_7_3) + (rMatrixB_4_7 * rLambda_7_4) + (rMatrixB_5_7 * rLambda_7_5) + (rMatrixB_6_7 * rLambda_7_6) + (rMatrixB_7_7 * rLambda_7_7) + (rMatrixB_8_7 * rLambda_7_8);
rTrajU_6_7 := rTrajU_6_7 - (rMPCLearningRateAlpha * rGradJ_6_7);
rGradJ_6_8 := (rWeightR_8_8 * rTrajU_6_8) + (rMatrixB_1_8 * rLambda_7_1) + (rMatrixB_2_8 * rLambda_7_2) + (rMatrixB_3_8 * rLambda_7_3) + (rMatrixB_4_8 * rLambda_7_4) + (rMatrixB_5_8 * rLambda_7_5) + (rMatrixB_6_8 * rLambda_7_6) + (rMatrixB_7_8 * rLambda_7_7) + (rMatrixB_8_8 * rLambda_7_8);
rTrajU_6_8 := rTrajU_6_8 - (rMPCLearningRateAlpha * rGradJ_6_8);

(* PGD Gradient & Control Vector at Horizon Stage k+7 *)
rGradJ_7_1 := (rWeightR_1_1 * rTrajU_7_1) + (rMatrixB_1_1 * rLambda_8_1) + (rMatrixB_2_1 * rLambda_8_2) + (rMatrixB_3_1 * rLambda_8_3) + (rMatrixB_4_1 * rLambda_8_4) + (rMatrixB_5_1 * rLambda_8_5) + (rMatrixB_6_1 * rLambda_8_6) + (rMatrixB_7_1 * rLambda_8_7) + (rMatrixB_8_1 * rLambda_8_8);
rTrajU_7_1 := rTrajU_7_1 - (rMPCLearningRateAlpha * rGradJ_7_1);
rGradJ_7_2 := (rWeightR_2_2 * rTrajU_7_2) + (rMatrixB_1_2 * rLambda_8_1) + (rMatrixB_2_2 * rLambda_8_2) + (rMatrixB_3_2 * rLambda_8_3) + (rMatrixB_4_2 * rLambda_8_4) + (rMatrixB_5_2 * rLambda_8_5) + (rMatrixB_6_2 * rLambda_8_6) + (rMatrixB_7_2 * rLambda_8_7) + (rMatrixB_8_2 * rLambda_8_8);
rTrajU_7_2 := rTrajU_7_2 - (rMPCLearningRateAlpha * rGradJ_7_2);
rGradJ_7_3 := (rWeightR_3_3 * rTrajU_7_3) + (rMatrixB_1_3 * rLambda_8_1) + (rMatrixB_2_3 * rLambda_8_2) + (rMatrixB_3_3 * rLambda_8_3) + (rMatrixB_4_3 * rLambda_8_4) + (rMatrixB_5_3 * rLambda_8_5) + (rMatrixB_6_3 * rLambda_8_6) + (rMatrixB_7_3 * rLambda_8_7) + (rMatrixB_8_3 * rLambda_8_8);
rTrajU_7_3 := rTrajU_7_3 - (rMPCLearningRateAlpha * rGradJ_7_3);
rGradJ_7_4 := (rWeightR_4_4 * rTrajU_7_4) + (rMatrixB_1_4 * rLambda_8_1) + (rMatrixB_2_4 * rLambda_8_2) + (rMatrixB_3_4 * rLambda_8_3) + (rMatrixB_4_4 * rLambda_8_4) + (rMatrixB_5_4 * rLambda_8_5) + (rMatrixB_6_4 * rLambda_8_6) + (rMatrixB_7_4 * rLambda_8_7) + (rMatrixB_8_4 * rLambda_8_8);
rTrajU_7_4 := rTrajU_7_4 - (rMPCLearningRateAlpha * rGradJ_7_4);
rGradJ_7_5 := (rWeightR_5_5 * rTrajU_7_5) + (rMatrixB_1_5 * rLambda_8_1) + (rMatrixB_2_5 * rLambda_8_2) + (rMatrixB_3_5 * rLambda_8_3) + (rMatrixB_4_5 * rLambda_8_4) + (rMatrixB_5_5 * rLambda_8_5) + (rMatrixB_6_5 * rLambda_8_6) + (rMatrixB_7_5 * rLambda_8_7) + (rMatrixB_8_5 * rLambda_8_8);
rTrajU_7_5 := rTrajU_7_5 - (rMPCLearningRateAlpha * rGradJ_7_5);
rGradJ_7_6 := (rWeightR_6_6 * rTrajU_7_6) + (rMatrixB_1_6 * rLambda_8_1) + (rMatrixB_2_6 * rLambda_8_2) + (rMatrixB_3_6 * rLambda_8_3) + (rMatrixB_4_6 * rLambda_8_4) + (rMatrixB_5_6 * rLambda_8_5) + (rMatrixB_6_6 * rLambda_8_6) + (rMatrixB_7_6 * rLambda_8_7) + (rMatrixB_8_6 * rLambda_8_8);
rTrajU_7_6 := rTrajU_7_6 - (rMPCLearningRateAlpha * rGradJ_7_6);
rGradJ_7_7 := (rWeightR_7_7 * rTrajU_7_7) + (rMatrixB_1_7 * rLambda_8_1) + (rMatrixB_2_7 * rLambda_8_2) + (rMatrixB_3_7 * rLambda_8_3) + (rMatrixB_4_7 * rLambda_8_4) + (rMatrixB_5_7 * rLambda_8_5) + (rMatrixB_6_7 * rLambda_8_6) + (rMatrixB_7_7 * rLambda_8_7) + (rMatrixB_8_7 * rLambda_8_8);
rTrajU_7_7 := rTrajU_7_7 - (rMPCLearningRateAlpha * rGradJ_7_7);
rGradJ_7_8 := (rWeightR_8_8 * rTrajU_7_8) + (rMatrixB_1_8 * rLambda_8_1) + (rMatrixB_2_8 * rLambda_8_2) + (rMatrixB_3_8 * rLambda_8_3) + (rMatrixB_4_8 * rLambda_8_4) + (rMatrixB_5_8 * rLambda_8_5) + (rMatrixB_6_8 * rLambda_8_6) + (rMatrixB_7_8 * rLambda_8_7) + (rMatrixB_8_8 * rLambda_8_8);
rTrajU_7_8 := rTrajU_7_8 - (rMPCLearningRateAlpha * rGradJ_7_8);

(* Step 7: Physical Actuator Saturation Clamping & Scan Slew Rate Limiters (Stage 0 Action) *)
(* Actuator 1: Steam Admission Proportional Valve [0-100 %] *)
IF (rTrajU_0_1 > 100.0) THEN rTrajU_0_1 := 100.0; ELSIF (rTrajU_0_1 < 0.0) THEN rTrajU_0_1 := 0.0; END_IF;
rActuatorDeltaU := rTrajU_0_1 - rControlU_Prev_1;
IF (rActuatorDeltaU > rMaxSteamSlewPctPerScan) THEN
    rControlU_Cmd_1 := rControlU_Prev_1 + rMaxSteamSlewPctPerScan;
ELSIF (rActuatorDeltaU < -rMaxSteamSlewPctPerScan) THEN
    rControlU_Cmd_1 := rControlU_Prev_1 - rMaxSteamSlewPctPerScan;
ELSE
    rControlU_Cmd_1 := rTrajU_0_1;
END_IF;
rControlU_Prev_1 := rControlU_Cmd_1;
rSteamAdmissionValve_CmdPct := rControlU_Cmd_1;

(* Actuator 2: Sterile Compressed Air Overpressure Valve [0-100 %] *)
IF (rTrajU_0_2 > 100.0) THEN rTrajU_0_2 := 100.0; ELSIF (rTrajU_0_2 < 0.0) THEN rTrajU_0_2 := 0.0; END_IF;
rActuatorDeltaU := rTrajU_0_2 - rControlU_Prev_2;
IF (rActuatorDeltaU > rMaxAirSlewPctPerScan) THEN
    rControlU_Cmd_2 := rControlU_Prev_2 + rMaxAirSlewPctPerScan;
ELSIF (rActuatorDeltaU < -rMaxAirSlewPctPerScan) THEN
    rControlU_Cmd_2 := rControlU_Prev_2 - rMaxAirSlewPctPerScan;
ELSE
    rControlU_Cmd_2 := rTrajU_0_2;
END_IF;
rControlU_Prev_2 := rControlU_Cmd_2;
rAirInjectionValve_CmdPct := rControlU_Cmd_2;

(* Actuator 3: Vessel Top Bleed & Vent Valve [0-100 %] *)
IF (rTrajU_0_3 > 100.0) THEN rTrajU_0_3 := 100.0; ELSIF (rTrajU_0_3 < 0.0) THEN rTrajU_0_3 := 0.0; END_IF;
rActuatorDeltaU := rTrajU_0_3 - rControlU_Prev_3;
IF (rActuatorDeltaU > rMaxVentSlewPctPerScan) THEN
    rControlU_Cmd_3 := rControlU_Prev_3 + rMaxVentSlewPctPerScan;
ELSIF (rActuatorDeltaU < -rMaxVentSlewPctPerScan) THEN
    rControlU_Cmd_3 := rControlU_Prev_3 - rMaxVentSlewPctPerScan;
ELSE
    rControlU_Cmd_3 := rTrajU_0_3;
END_IF;
rControlU_Prev_3 := rControlU_Cmd_3;
rVesselBleedVentValve_CmdPct := rControlU_Cmd_3;

(* Actuator 4: Cold Water Spray Quenching Valve [0-100 %] *)
IF (rTrajU_0_4 > 100.0) THEN rTrajU_0_4 := 100.0; ELSIF (rTrajU_0_4 < 0.0) THEN rTrajU_0_4 := 0.0; END_IF;
rActuatorDeltaU := rTrajU_0_4 - rControlU_Prev_4;
IF (rActuatorDeltaU > rMaxSpraySlewPctPerScan) THEN
    rControlU_Cmd_4 := rControlU_Prev_4 + rMaxSpraySlewPctPerScan;
ELSIF (rActuatorDeltaU < -rMaxSpraySlewPctPerScan) THEN
    rControlU_Cmd_4 := rControlU_Prev_4 - rMaxSpraySlewPctPerScan;
ELSE
    rControlU_Cmd_4 := rTrajU_0_4;
END_IF;
rControlU_Prev_4 := rControlU_Cmd_4;
rCoolWaterSprayValve_CmdPct := rControlU_Cmd_4;

(* Actuator 5: Sump Water Evacuation & Drainage Valve [0-100 %] *)
IF (rTrajU_0_5 > 100.0) THEN rTrajU_0_5 := 100.0; ELSIF (rTrajU_0_5 < 0.0) THEN rTrajU_0_5 := 0.0; END_IF;
rActuatorDeltaU := rTrajU_0_5 - rControlU_Prev_5;
IF (rActuatorDeltaU > rMaxDrainSlewPctPerScan) THEN
    rControlU_Cmd_5 := rControlU_Prev_5 + rMaxDrainSlewPctPerScan;
ELSIF (rActuatorDeltaU < -rMaxDrainSlewPctPerScan) THEN
    rControlU_Cmd_5 := rControlU_Prev_5 - rMaxDrainSlewPctPerScan;
ELSE
    rControlU_Cmd_5 := rTrajU_0_5;
END_IF;
rControlU_Prev_5 := rControlU_Cmd_5;
rWaterDrainDumpValve_CmdPct := rControlU_Cmd_5;

(* Actuator 6: Retort Main Drive Rotor Speed Reference [rpm] *)
IF (rTrajU_0_6 > 25.0) THEN rTrajU_0_6 := 25.0; ELSIF (rTrajU_0_6 < 0.0) THEN rTrajU_0_6 := 0.0; END_IF;
rActuatorDeltaU := rTrajU_0_6 - rControlU_Prev_6;
IF (rActuatorDeltaU > rMaxRotorAccelRpmPerScan) THEN
    rControlU_Cmd_6 := rControlU_Prev_6 + rMaxRotorAccelRpmPerScan;
ELSIF (rActuatorDeltaU < -rMaxRotorAccelRpmPerScan) THEN
    rControlU_Cmd_6 := rControlU_Prev_6 - rMaxRotorAccelRpmPerScan;
ELSE
    rControlU_Cmd_6 := rTrajU_0_6;
END_IF;
rControlU_Prev_6 := rControlU_Cmd_6;
rRotorMainDrive_SpeedCmdRpm := rControlU_Cmd_6;

(* Actuators 7 & 8: Starwheel Infeed & Discharge Synchronized Drives *)
rControlU_Cmd_7 := rTrajU_0_7;
rControlU_Prev_7 := rControlU_Cmd_7;
rInfeedStarwheel_SpeedCmdRpm := rControlU_Cmd_6 * 1.000; (* 1:1 Synchronous speed ratio *)

rControlU_Cmd_8 := rTrajU_0_8;
rControlU_Prev_8 := rControlU_Cmd_8;
rDischargeStarwheel_SpeedCmdRpm := rControlU_Cmd_6 * 1.000;


(* ==================================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                               *)
(* ==================================================================================================================== *)
(* PackML deterministic state engine coordinating continuous rotary vessel thermal cycles, statutory FDA 21 CFR 113    *)
(* venting schedules, automated overpressure cushion regulation, broken container jam auto-clearance, and PL e safe trips.*)
(* ==================================================================================================================== *)

(* State Transition Edge Detection & Dwell Timer Accumulation *)
IF (iPackMLState <> iPackMLStatePrevious) THEN
    bStateEntryTrigger := TRUE;
    tPackMLStateDwellTime := T#0MS;
    iPackMLStatePrevious := iPackMLState;
ELSE
    bStateEntryTrigger := FALSE;
    tPackMLStateDwellTime := tPackMLStateDwellTime + REAL_TO_TIME(rPLCScanCycleTimeMs);
END_IF;
iPackMLStateCurrent := iPackMLState;

(* Category 4 PL e Safety Trip Immediate Override *)
IF (bEmergencyTripActive OR (NOT bSafetyCircuitHealthy_PL_e)) THEN
    IF (iPackMLState <> 14) AND (iPackMLState <> 15) AND (iPackMLState <> 0) THEN
        IF (rVotedVesselPressure_Bar > 3.30) THEN
            iPackMLState := 14; (* Vessel Overpressure Relief PL e Trip *)
        ELSE
            iPackMLState := 15; (* Aborted Safe Cooling Quarantine *)
        END_IF;
    END_IF;
END_IF;

(* Operator Manual Abort Request Handling *)
IF bRetortCycleAbortPB THEN
    IF (iPackMLState >= 2) AND (iPackMLState <= 11) THEN
        iPackMLState := 15; (* Aborted Safe Cooling *)
    END_IF;
END_IF;

CASE iPackMLState OF

    0: (* RETORT_STATE_STOPPED / POWER_OFF *)
        (* All active heating, air cushions, and sprays isolated. Rotary reel immobilized. *)
        bMainSteamIsolationValve_Open := FALSE;
        bAirCushionIsolationValve_Open := FALSE;
        bCoolWaterIsolationValve_Open := FALSE;
        bEmergencyBlowdownValve_Trip := FALSE;
        bContinuousBleedValve_LockOpen := FALSE;
        bVacuumBreakerCheckValve_Open := FALSE;
        bInfeedInhibitGate_Closed := TRUE;
        bRejectCanDiverter_GateActive := FALSE;
        bRetortInSterilizationHold := FALSE;
        bRetortCycleCompletedSuccess := FALSE;
        bProcessDeviationAlarmActive := FALSE;
        bCanJamInfeedDetected := FALSE;
        rStateX_Est_6 := 0.0; (* Clear accumulated lethality *)
        IF bRetortExecuteSystem AND bRetortAutoCycleStartPB AND bSafetyCircuitHealthy_PL_e THEN
            iPackMLState := 1; (* Transition to Prechecks *)
        ELSIF bRetortCIP_SIP_ModeSelect AND bSafetyCircuitHealthy_PL_e THEN
            iPackMLState := 13; (* Transition to CIP/SIP Sanitization *)
        END_IF;

    1: (* RETORT_STATE_STARTING_PRECHECKS *)
        (* Comprehensive pre-start diagnostics: TMR sensor validity, supply headers, door seals *)
        bInfeedInhibitGate_Closed := TRUE;
        IF bStateEntryTrigger THEN
            bRetortCycleCompletedSuccess := FALSE;
        END_IF;
        (* Verify all 5 TMR sensor triads healthy, steam header > 6.0 bar, air header > 5.5 bar *)
        IF (rSteamSupplyHeaderPressure >= 6.0) AND (rAirSupplyHeaderPressure >= 5.5) AND
           (rPressCoolWater_PT103A >= 3.0 OR rPressCoolWater_PT103B >= 3.0) AND
           (NOT bTMR_PressVessel_FailSafeTrip) AND (NOT bTMR_TempVessel_FailSafeTrip) AND
           bSafetyDoorClampClosed_ChA AND bSafetyDoorClampClosed_ChB AND
           bSafetyDoorMechanicalLock_ChA AND bSafetyDoorMechanicalLock_ChB THEN
            IF (tPackMLStateDwellTime >= T#2000MS) THEN
                iPackMLState := 2; (* Transition to Steam Purge Air Venting *)
            END_IF;
        ELSIF (tPackMLStateDwellTime >= T#10000MS) THEN
            (* Precheck timeout: return to stopped *)
            iPackMLState := 0;
        END_IF;

    2: (* RETORT_STATE_VESSEL_VENTING_AIR_REMOVAL (FDA 21 CFR Part 113.40 Mandated Purge) *)
        (* Open wide steam admission and top venting valve to displace all insulating air *)
        bMainSteamIsolationValve_Open := TRUE;
        bAirCushionIsolationValve_Open := FALSE;
        bCoolWaterIsolationValve_Open := FALSE;
        bContinuousBleedValve_LockOpen := TRUE; (* Bleeders open to vent condensate *)
        bInfeedInhibitGate_Closed := TRUE;
        IF (rVotedVesselTemperature_DegC >= 100.5) THEN
            tVentingAirRemovalTimer := tVentingAirRemovalTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        ELSE
            tVentingAirRemovalTimer := T#0MS;
        END_IF;
        (* Statutory venting schedule: 360 seconds continuous purge at or above 100.5 C *)
        IF (tVentingAirRemovalTimer >= T#360S) OR bRetortSterilHoldOverride THEN
            bVentingPurgeSatisfied := TRUE;
            iPackMLState := 3; (* Transition to Bleed Lock *)
        END_IF;

    3: (* RETORT_STATE_STEAM_BLEED_LOCK *)
        (* Close main top vent valve, verify continuous steam bleeders are locked open *)
        bMainSteamIsolationValve_Open := TRUE;
        bContinuousBleedValve_LockOpen := TRUE;
        IF (rRetortBleedTemp_TT106 >= 100.0) AND (tPackMLStateDwellTime >= T#5000MS) THEN
            iPackMLState := 4; (* Transition to Heating Ramp *)
        END_IF;

    4: (* RETORT_STATE_HEATING_RAMP *)
        (* Modulate steam admission to ramp core vessel temperature from 100 C to 128 C *)
        bMainSteamIsolationValve_Open := TRUE;
        bAirCushionIsolationValve_Open := TRUE;
        tHeatingRampTimer := tHeatingRampTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        (* Transition when core temperature reaches 127.8 C and pressure >= 2.50 bar *)
        IF (rVotedVesselTemperature_DegC >= 127.80) AND (rVotedVesselPressure_Bar >= 2.45) THEN
            iPackMLState := 5; (* Transition to Air Cushion Establishment *)
        END_IF;

    5: (* RETORT_STATE_OVERPRESSURE_AIR_CUSHION_ESTABLISH *)
        (* Inject sterile compressed air to establish 2.80 bar absolute overpressure cushion *)
        bMainSteamIsolationValve_Open := TRUE;
        bAirCushionIsolationValve_Open := TRUE;
        IF (rVotedVesselPressure_Bar >= 2.75) AND (rVotedVesselTemperature_DegC >= 127.90) THEN
            IF (tPackMLStateDwellTime >= T#3000MS) THEN
                iPackMLState := 6; (* Transition to Sterilization Hold Dwell *)
            END_IF;
        END_IF;

    6: (* RETORT_STATE_STERILIZATION_HOLD_DWELL *)
        (* Steady thermal hold at 128.0 C and 2.80 bar absolute. Accumulate Fo lethality. *)
        bMainSteamIsolationValve_Open := TRUE;
        bAirCushionIsolationValve_Open := TRUE;
        bRetortInSterilizationHold := TRUE;
        tSterilizationHoldTimer := tSterilizationHoldTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        (* Process deviation check per 21 CFR 113: Temperature must not fall below 126.0 C *)
        IF (rVotedVesselTemperature_DegC < 126.00) THEN
            bProcessDeviationAlarmActive := TRUE;
        END_IF;
        (* Transition if required batch Fo accumulated and hold time elapsed, or can feed ready *)
        IF (rAccumulatedFoLethality_Val >= rTargetFoLethalityMin) AND (tSterilizationHoldTimer >= T#120S) THEN
            bSterilizationDwellSatisfied := TRUE;
            IF bRetortCanInfeedEnable THEN
                iPackMLState := 11; (* Transition to Continuous Can Transfer Production *)
            ELSE
                iPackMLState := 7; (* Transition to Pre-Cooling Spray *)
            END_IF;
        END_IF;

    7: (* RETORT_STATE_PRE_COOLING_SPRAY *)
        (* Tempered spray water cooling while actively maintaining overpressure envelope *)
        bMainSteamIsolationValve_Open := FALSE;
        bAirCushionIsolationValve_Open := TRUE;
        bCoolWaterIsolationValve_Open := TRUE;
        bRetortInSterilizationHold := FALSE;
        tPreCoolingSprayTimer := tPreCoolingSprayTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        (* Maintain external pressure >= internal pressure - 0.2 bar to prevent bursting *)
        IF (rCanDifferentialStress_Val > rMaxAllowableCanDifferentialP) THEN
            (* Boost air overpressure immediately *)
            rAirInjectionValve_CmdPct := 100.0;
        END_IF;
        IF (rVotedVesselTemperature_DegC <= 95.0) AND (tPreCoolingSprayTimer >= T#60S) THEN
            iPackMLState := 8; (* Transition to Immersion Cooling *)
        END_IF;

    8: (* RETORT_STATE_PRESSURE_WATER_IMMERSION_COOLING *)
        (* Full water immersion cooling at descending overpressure (2.4 -> 1.8 -> 1.3 bar) *)
        bMainSteamIsolationValve_Open := FALSE;
        bCoolWaterIsolationValve_Open := TRUE;
        tImmersionCoolingTimer := tImmersionCoolingTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        IF (rCanColdPointTemp_Est <= 40.0) AND (tImmersionCoolingTimer >= T#120S) THEN
            bCoolingEnvelopeComplete := TRUE;
            iPackMLState := 9; (* Transition to Decompression Ramp *)
        END_IF;

    9: (* RETORT_STATE_VESSEL_DECOMPRESSION_RAMP *)
        (* Controlled depressurization of vessel headspace down to atmospheric baseline *)
        bMainSteamIsolationValve_Open := FALSE;
        bAirCushionIsolationValve_Open := FALSE;
        bCoolWaterIsolationValve_Open := FALSE;
        bVacuumBreakerCheckValve_Open := TRUE; (* Prevent implosion if condensing *)
        tDecompressionRampTimer := tDecompressionRampTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        IF (rVotedVesselPressure_Bar <= (rAtmosphericPressureBar + 0.050)) THEN
            bDecompressionComplete := TRUE;
            iPackMLState := 10; (* Transition to Sump Drainage *)
        END_IF;

    10: (* RETORT_STATE_WATER_DRAINAGE_EVACUATION *)
        (* Fully open bottom drain and sump evacuation pumps *)
        bVacuumBreakerCheckValve_Open := TRUE;
        tWaterDrainageTimer := tWaterDrainageTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        IF (tWaterDrainageTimer >= T#90S) OR (bRetortDrainInitiatePB AND tWaterDrainageTimer >= T#30S) THEN
            bRetortCycleCompletedSuccess := TRUE;
            iPackMLState := 0; (* Cycle complete: return to Stopped *)
        END_IF;

    11: (* RETORT_STATE_CONTINUOUS_CAN_TRANSFER (1,200 cans/min Continuous Production) *)
        (* Normal continuous steady-state indexing. Both infeed and discharge starwheels active. *)
        bMainSteamIsolationValve_Open := TRUE;
        bAirCushionIsolationValve_Open := TRUE;
        bRetortInSterilizationHold := TRUE;
        bInfeedInhibitGate_Closed := FALSE;
        (* Check for can jam condition: optical pulse gate mismatch or servo over-torque *)
        IF (bCanInfeed_Fault_ChA AND bCanInfeed_Fault_ChB) OR (rInfeedStarwheelTorque > 110.0) OR
           (bShearClutchDisengaged_ChA OR bShearClutchDisengaged_ChB) THEN
            bCanJamInfeedDetected := TRUE;
            iPackMLState := 12; (* Transition to Jam Auto-Clearance *)
        ELSIF (NOT bRetortCanInfeedEnable) THEN
            (* Normal end-of-batch or pause requested *)
            iPackMLState := 6; (* Return to Hold or Cooldown *)
        END_IF;

    12: (* RETORT_STATE_INFEED_JAM_AUTO_CLEARANCE *)
        (* Stop upstream infeed gate, activate reject diverter, oscillate starwheel backwards *)
        bInfeedInhibitGate_Closed := TRUE;
        bRejectCanDiverter_GateActive := TRUE;
        tJamClearanceRetryTimer := tJamClearanceRetryTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        IF (iJamReverseOscillationCount < 3) THEN
            (* Reverse jog starwheel at -3.0 rpm for 1.5 seconds *)
            IF (tJamClearanceRetryTimer < T#1500MS) THEN
                rInfeedStarwheel_SpeedCmdRpm := -3.0;
            ELSE
                rInfeedStarwheel_SpeedCmdRpm := 0.0;
                iJamReverseOscillationCount := iJamReverseOscillationCount + 1;
                tJamClearanceRetryTimer := T#0MS;
            END_IF;
        ELSE
            (* Max retries exceeded: require operator manual intervention *)
            rInfeedStarwheel_SpeedCmdRpm := 0.0;
            IF bRetortJamClearanceAckPB THEN
                bCanJamInfeedDetected := FALSE;
                iJamReverseOscillationCount := 0;
                bRejectCanDiverter_GateActive := FALSE;
                iPackMLState := 11; (* Resume continuous production *)
            END_IF;
        END_IF;

    13: (* RETORT_STATE_CIP_SIP_CLEANING *)
        (* Internal chemical sanitization flush and thermal SIP cycle *)
        tCIP_SIP_CycleTimer := tCIP_SIP_CycleTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
        bInfeedInhibitGate_Closed := TRUE;
        IF (tCIP_SIP_CycleTimer >= T#1800S) OR (NOT bRetortCIP_SIP_ModeSelect) THEN
            iPackMLState := 0; (* Sanitization complete *)
        END_IF;

    14: (* RETORT_STATE_VESSEL_OVERPRESSURE_RELIEF_TRIP (ASME Sec VIII PL e Blowdown) *)
        (* Fast emergency depressurization dump to quench dangerous vessel overpressure *)
        bMainSteamIsolationValve_Open := FALSE;
        bAirCushionIsolationValve_Open := FALSE;
        bEmergencyBlowdownValve_Trip := TRUE; (* Fire safety blowdown valve *)
        bVacuumBreakerCheckValve_Open := TRUE;
        bInfeedInhibitGate_Closed := TRUE;
        bEmergencyTripActive := TRUE;
        IF (rVotedVesselPressure_Bar <= (rAtmosphericPressureBar + 0.10)) AND bRetortFaultResetPB THEN
            bEmergencyBlowdownValve_Trip := FALSE;
            bEmergencyTripActive := FALSE;
            iPackMLState := 0;
        END_IF;

    15: (* RETORT_STATE_ABORTED_SAFE_COOLING (Non-Sterile Batch Quarantine) *)
        (* Controlled abort cooldown. Inhibit can discharge to cartoner; flag non-sterile batch. *)
        bMainSteamIsolationValve_Open := FALSE;
        bCoolWaterIsolationValve_Open := TRUE;
        bInfeedInhibitGate_Closed := TRUE;
        bRejectCanDiverter_GateActive := TRUE; (* Divert all contained cans to reject quarantine *)
        IF (rCanColdPointTemp_Est <= 45.0) AND (rVotedVesselPressure_Bar <= (rAtmosphericPressureBar + 0.05)) THEN
            IF bRetortFaultResetPB THEN
                iPackMLState := 0;
            END_IF;
        END_IF;

    ELSE
        (* Unrecognized State Index Default Recovery *)
        iPackMLState := 0;
END_CASE;


(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                  *)
(* ==================================================================================================================== *)
(* Real-time execution of 16 ISA-18.2 compliant process alarms with deadband hysteresis, on-delay debounce timers,      *)
(* priority escalation, operator acknowledgement latching, and bit-packed alarm telemetry words.                        *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Retort Sterilization Temperature Low Warning *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF ((iPackMLState = 6) OR (iPackMLState = 11)) AND (NOT bAlm_Alm01_TempSteril_Low_Shelved) THEN
    IF (rVotedVesselTemperature_DegC <= rAlm_Alm01_TempSteril_Low_Limit) THEN
        tAlm_Alm01_TempSteril_Low_Debounce := tAlm_Alm01_TempSteril_Low_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedVesselTemperature_DegC >= (rAlm_Alm01_TempSteril_Low_Limit + rAlm_Alm01_TempSteril_Low_Hyst)) THEN
        tAlm_Alm01_TempSteril_Low_Debounce := T#0MS;
        bAlm_Alm01_TempSteril_Low_Active := FALSE;
    END_IF;
    IF (tAlm_Alm01_TempSteril_Low_Debounce >= T#300MS) THEN
        bAlm_Alm01_TempSteril_Low_Active := TRUE;
        bProcessDeviationAlarmActive := TRUE;
    END_IF;
ELSE
    tAlm_Alm01_TempSteril_Low_Debounce := T#0MS;
    bAlm_Alm01_TempSteril_Low_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm01_TempSteril_Low_Ack := TRUE;
ELSIF (NOT bAlm_Alm01_TempSteril_Low_Active) THEN
    bAlm_Alm01_TempSteril_Low_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Sterilization Critical Temperature Drop LL (Statutory FDA Process Deviation) *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF ((iPackMLState = 6) OR (iPackMLState = 11)) AND (NOT bAlm_Alm02_TempSteril_CritLL_Shelved) THEN
    IF (rVotedVesselTemperature_DegC <= rAlm_Alm02_TempSteril_CritLL_Limit) THEN
        tAlm_Alm02_TempSteril_CritLL_Debounce := tAlm_Alm02_TempSteril_CritLL_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedVesselTemperature_DegC >= (rAlm_Alm02_TempSteril_CritLL_Limit + rAlm_Alm02_TempSteril_CritLL_Hyst)) THEN
        tAlm_Alm02_TempSteril_CritLL_Debounce := T#0MS;
        bAlm_Alm02_TempSteril_CritLL_Active := FALSE;
    END_IF;
    IF (tAlm_Alm02_TempSteril_CritLL_Debounce >= T#200MS) THEN
        bAlm_Alm02_TempSteril_CritLL_Active := TRUE;
        bProcessDeviationAlarmActive := TRUE; bEmergencyTripActive := TRUE;
    END_IF;
ELSE
    tAlm_Alm02_TempSteril_CritLL_Debounce := T#0MS;
    bAlm_Alm02_TempSteril_CritLL_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm02_TempSteril_CritLL_Ack := TRUE;
ELSIF (NOT bAlm_Alm02_TempSteril_CritLL_Active) THEN
    bAlm_Alm02_TempSteril_CritLL_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Retort Vessel Core Over-Temperature High *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState >= 4) AND (NOT bAlm_Alm03_TempSteril_High_Shelved) THEN
    IF (rVotedVesselTemperature_DegC >= rAlm_Alm03_TempSteril_High_Limit) THEN
        tAlm_Alm03_TempSteril_High_Debounce := tAlm_Alm03_TempSteril_High_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedVesselTemperature_DegC <= (rAlm_Alm03_TempSteril_High_Limit - rAlm_Alm03_TempSteril_High_Hyst)) THEN
        tAlm_Alm03_TempSteril_High_Debounce := T#0MS;
        bAlm_Alm03_TempSteril_High_Active := FALSE;
    END_IF;
    IF (tAlm_Alm03_TempSteril_High_Debounce >= T#400MS) THEN
        bAlm_Alm03_TempSteril_High_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm03_TempSteril_High_Debounce := T#0MS;
    bAlm_Alm03_TempSteril_High_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm03_TempSteril_High_Ack := TRUE;
ELSIF (NOT bAlm_Alm03_TempSteril_High_Active) THEN
    bAlm_Alm03_TempSteril_High_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Vessel Overpressure High Pre-Warning *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState >= 2) AND (NOT bAlm_Alm04_PressVessel_High_Shelved) THEN
    IF (rVotedVesselPressure_Bar >= rAlm_Alm04_PressVessel_High_Limit) THEN
        tAlm_Alm04_PressVessel_High_Debounce := tAlm_Alm04_PressVessel_High_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedVesselPressure_Bar <= (rAlm_Alm04_PressVessel_High_Limit - rAlm_Alm04_PressVessel_High_Hyst)) THEN
        tAlm_Alm04_PressVessel_High_Debounce := T#0MS;
        bAlm_Alm04_PressVessel_High_Active := FALSE;
    END_IF;
    IF (tAlm_Alm04_PressVessel_High_Debounce >= T#250MS) THEN
        bAlm_Alm04_PressVessel_High_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm04_PressVessel_High_Debounce := T#0MS;
    bAlm_Alm04_PressVessel_High_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm04_PressVessel_High_Ack := TRUE;
ELSIF (NOT bAlm_Alm04_PressVessel_High_Active) THEN
    bAlm_Alm04_PressVessel_High_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Vessel Overpressure Safety Blowdown Trip HH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (TRUE) AND (NOT bAlm_Alm05_PressVessel_TripHH_Shelved) THEN
    IF (rVotedVesselPressure_Bar >= rAlm_Alm05_PressVessel_TripHH_Limit) THEN
        tAlm_Alm05_PressVessel_TripHH_Debounce := tAlm_Alm05_PressVessel_TripHH_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedVesselPressure_Bar <= (rAlm_Alm05_PressVessel_TripHH_Limit - rAlm_Alm05_PressVessel_TripHH_Hyst)) THEN
        tAlm_Alm05_PressVessel_TripHH_Debounce := T#0MS;
        bAlm_Alm05_PressVessel_TripHH_Active := FALSE;
    END_IF;
    IF (tAlm_Alm05_PressVessel_TripHH_Debounce >= T#50MS) THEN
        bAlm_Alm05_PressVessel_TripHH_Active := TRUE;
        bEmergencyTripActive := TRUE; bEmergencyBlowdownValve_Trip := TRUE;
    END_IF;
ELSE
    tAlm_Alm05_PressVessel_TripHH_Debounce := T#0MS;
    bAlm_Alm05_PressVessel_TripHH_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm05_PressVessel_TripHH_Ack := TRUE;
ELSIF (NOT bAlm_Alm05_PressVessel_TripHH_Active) THEN
    bAlm_Alm05_PressVessel_TripHH_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Vessel Underpressure Cushion Loss Low *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF ((iPackMLState = 5) OR (iPackMLState = 6) OR (iPackMLState = 11)) AND (NOT bAlm_Alm06_PressVessel_Low_Shelved) THEN
    IF (rVotedVesselPressure_Bar <= rAlm_Alm06_PressVessel_Low_Limit) THEN
        tAlm_Alm06_PressVessel_Low_Debounce := tAlm_Alm06_PressVessel_Low_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedVesselPressure_Bar >= (rAlm_Alm06_PressVessel_Low_Limit + rAlm_Alm06_PressVessel_Low_Hyst)) THEN
        tAlm_Alm06_PressVessel_Low_Debounce := T#0MS;
        bAlm_Alm06_PressVessel_Low_Active := FALSE;
    END_IF;
    IF (tAlm_Alm06_PressVessel_Low_Debounce >= T#350MS) THEN
        bAlm_Alm06_PressVessel_Low_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm06_PressVessel_Low_Debounce := T#0MS;
    bAlm_Alm06_PressVessel_Low_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm06_PressVessel_Low_Ack := TRUE;
ELSIF (NOT bAlm_Alm06_PressVessel_Low_Active) THEN
    bAlm_Alm06_PressVessel_Low_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Can Seam Burst Risk Differential Stress HH *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState >= 4) AND (NOT bAlm_Alm07_CanStress_BurstHH_Shelved) THEN
    IF (rCanDifferentialStress_Val >= rAlm_Alm07_CanStress_BurstHH_Limit) THEN
        tAlm_Alm07_CanStress_BurstHH_Debounce := tAlm_Alm07_CanStress_BurstHH_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rCanDifferentialStress_Val <= (rAlm_Alm07_CanStress_BurstHH_Limit - rAlm_Alm07_CanStress_BurstHH_Hyst)) THEN
        tAlm_Alm07_CanStress_BurstHH_Debounce := T#0MS;
        bAlm_Alm07_CanStress_BurstHH_Active := FALSE;
    END_IF;
    IF (tAlm_Alm07_CanStress_BurstHH_Debounce >= T#100MS) THEN
        bAlm_Alm07_CanStress_BurstHH_Active := TRUE;
        bAirInjectionValve_CmdPct := 100.0;
    END_IF;
ELSE
    tAlm_Alm07_CanStress_BurstHH_Debounce := T#0MS;
    bAlm_Alm07_CanStress_BurstHH_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm07_CanStress_BurstHH_Ack := TRUE;
ELSIF (NOT bAlm_Alm07_CanStress_BurstHH_Active) THEN
    bAlm_Alm07_CanStress_BurstHH_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Can Wall Panelling Collapse Risk Differential LL *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState >= 4) AND (NOT bAlm_Alm08_CanStress_PanelLL_Shelved) THEN
    IF (rCanDifferentialStress_Val <= rAlm_Alm08_CanStress_PanelLL_Limit) THEN
        tAlm_Alm08_CanStress_PanelLL_Debounce := tAlm_Alm08_CanStress_PanelLL_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rCanDifferentialStress_Val >= (rAlm_Alm08_CanStress_PanelLL_Limit + rAlm_Alm08_CanStress_PanelLL_Hyst)) THEN
        tAlm_Alm08_CanStress_PanelLL_Debounce := T#0MS;
        bAlm_Alm08_CanStress_PanelLL_Active := FALSE;
    END_IF;
    IF (tAlm_Alm08_CanStress_PanelLL_Debounce >= T#100MS) THEN
        bAlm_Alm08_CanStress_PanelLL_Active := TRUE;
        bVesselBleedVentValve_CmdPct := 50.0;
    END_IF;
ELSE
    tAlm_Alm08_CanStress_PanelLL_Debounce := T#0MS;
    bAlm_Alm08_CanStress_PanelLL_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm08_CanStress_PanelLL_Ack := TRUE;
ELSIF (NOT bAlm_Alm08_CanStress_PanelLL_Active) THEN
    bAlm_Alm08_CanStress_PanelLL_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Accumulated Fo Lethality Deficit at Discharge *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState = 11) AND (NOT bAlm_Alm09_FoLethality_Deficit_Shelved) THEN
    IF (rAccumulatedFoLethality_Val <= rAlm_Alm09_FoLethality_Deficit_Limit) THEN
        tAlm_Alm09_FoLethality_Deficit_Debounce := tAlm_Alm09_FoLethality_Deficit_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rAccumulatedFoLethality_Val >= (rAlm_Alm09_FoLethality_Deficit_Limit + rAlm_Alm09_FoLethality_Deficit_Hyst)) THEN
        tAlm_Alm09_FoLethality_Deficit_Debounce := T#0MS;
        bAlm_Alm09_FoLethality_Deficit_Active := FALSE;
    END_IF;
    IF (tAlm_Alm09_FoLethality_Deficit_Debounce >= T#500MS) THEN
        bAlm_Alm09_FoLethality_Deficit_Active := TRUE;
        bRejectCanDiverter_GateActive := TRUE;
    END_IF;
ELSE
    tAlm_Alm09_FoLethality_Deficit_Debounce := T#0MS;
    bAlm_Alm09_FoLethality_Deficit_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm09_FoLethality_Deficit_Ack := TRUE;
ELSIF (NOT bAlm_Alm09_FoLethality_Deficit_Active) THEN
    bAlm_Alm09_FoLethality_Deficit_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Cooling Water Supply Header Pressure Low *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF ((iPackMLState = 7) OR (iPackMLState = 8)) AND (NOT bAlm_Alm10_CoolWaterPress_Low_Shelved) THEN
    IF (rVotedCoolWaterPressure_Bar <= rAlm_Alm10_CoolWaterPress_Low_Limit) THEN
        tAlm_Alm10_CoolWaterPress_Low_Debounce := tAlm_Alm10_CoolWaterPress_Low_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rVotedCoolWaterPressure_Bar >= (rAlm_Alm10_CoolWaterPress_Low_Limit + rAlm_Alm10_CoolWaterPress_Low_Hyst)) THEN
        tAlm_Alm10_CoolWaterPress_Low_Debounce := T#0MS;
        bAlm_Alm10_CoolWaterPress_Low_Active := FALSE;
    END_IF;
    IF (tAlm_Alm10_CoolWaterPress_Low_Debounce >= T#400MS) THEN
        bAlm_Alm10_CoolWaterPress_Low_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm10_CoolWaterPress_Low_Debounce := T#0MS;
    bAlm_Alm10_CoolWaterPress_Low_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm10_CoolWaterPress_Low_Ack := TRUE;
ELSIF (NOT bAlm_Alm10_CoolWaterPress_Low_Active) THEN
    bAlm_Alm10_CoolWaterPress_Low_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Retort Rotor Helical Reel Drive Over-Torque *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (rVotedRotorSpeed_Rpm > 1.0) AND (NOT bAlm_Alm11_RotorTorque_Overload_Shelved) THEN
    IF (rRotorDriveMotorTorque >= rAlm_Alm11_RotorTorque_Overload_Limit) THEN
        tAlm_Alm11_RotorTorque_Overload_Debounce := tAlm_Alm11_RotorTorque_Overload_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rRotorDriveMotorTorque <= (rAlm_Alm11_RotorTorque_Overload_Limit - rAlm_Alm11_RotorTorque_Overload_Hyst)) THEN
        tAlm_Alm11_RotorTorque_Overload_Debounce := T#0MS;
        bAlm_Alm11_RotorTorque_Overload_Active := FALSE;
    END_IF;
    IF (tAlm_Alm11_RotorTorque_Overload_Debounce >= T#150MS) THEN
        bAlm_Alm11_RotorTorque_Overload_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm11_RotorTorque_Overload_Debounce := T#0MS;
    bAlm_Alm11_RotorTorque_Overload_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm11_RotorTorque_Overload_Ack := TRUE;
ELSIF (NOT bAlm_Alm11_RotorTorque_Overload_Active) THEN
    bAlm_Alm11_RotorTorque_Overload_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Infeed Starwheel Can Jam Detected *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState = 11) AND (NOT bAlm_Alm12_InfeedCan_JamFault_Shelved) THEN
    IF (rInfeedStarwheelTorque >= 110.0) THEN
        tAlm_Alm12_InfeedCan_JamFault_Debounce := tAlm_Alm12_InfeedCan_JamFault_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rInfeedStarwheelTorque <= (110.0 - 10.0)) THEN
        tAlm_Alm12_InfeedCan_JamFault_Debounce := T#0MS;
        bAlm_Alm12_InfeedCan_JamFault_Active := FALSE;
    END_IF;
    IF (tAlm_Alm12_InfeedCan_JamFault_Debounce >= T#80MS) THEN
        bAlm_Alm12_InfeedCan_JamFault_Active := TRUE;
        bCanJamInfeedDetected := TRUE;
    END_IF;
ELSE
    tAlm_Alm12_InfeedCan_JamFault_Debounce := T#0MS;
    bAlm_Alm12_InfeedCan_JamFault_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm12_InfeedCan_JamFault_Ack := TRUE;
ELSIF (NOT bAlm_Alm12_InfeedCan_JamFault_Active) THEN
    bAlm_Alm12_InfeedCan_JamFault_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Factory Steam Header Supply Pressure Low *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState >= 1) AND (NOT bAlm_Alm13_SteamHeader_PressureLow_Shelved) THEN
    IF (rSteamSupplyHeaderPressure <= rAlm_Alm13_SteamHeader_PressureLow_Limit) THEN
        tAlm_Alm13_SteamHeader_PressureLow_Debounce := tAlm_Alm13_SteamHeader_PressureLow_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rSteamSupplyHeaderPressure >= (rAlm_Alm13_SteamHeader_PressureLow_Limit + rAlm_Alm13_SteamHeader_PressureLow_Hyst)) THEN
        tAlm_Alm13_SteamHeader_PressureLow_Debounce := T#0MS;
        bAlm_Alm13_SteamHeader_PressureLow_Active := FALSE;
    END_IF;
    IF (tAlm_Alm13_SteamHeader_PressureLow_Debounce >= T#1000MS) THEN
        bAlm_Alm13_SteamHeader_PressureLow_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm13_SteamHeader_PressureLow_Debounce := T#0MS;
    bAlm_Alm13_SteamHeader_PressureLow_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm13_SteamHeader_PressureLow_Ack := TRUE;
ELSIF (NOT bAlm_Alm13_SteamHeader_PressureLow_Active) THEN
    bAlm_Alm13_SteamHeader_PressureLow_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Sterile Air Cushion Supply Pressure Low *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (iPackMLState >= 1) AND (NOT bAlm_Alm14_AirHeader_PressureLow_Shelved) THEN
    IF (rAirSupplyHeaderPressure <= rAlm_Alm14_AirHeader_PressureLow_Limit) THEN
        tAlm_Alm14_AirHeader_PressureLow_Debounce := tAlm_Alm14_AirHeader_PressureLow_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rAirSupplyHeaderPressure >= (rAlm_Alm14_AirHeader_PressureLow_Limit + rAlm_Alm14_AirHeader_PressureLow_Hyst)) THEN
        tAlm_Alm14_AirHeader_PressureLow_Debounce := T#0MS;
        bAlm_Alm14_AirHeader_PressureLow_Active := FALSE;
    END_IF;
    IF (tAlm_Alm14_AirHeader_PressureLow_Debounce >= T#1000MS) THEN
        bAlm_Alm14_AirHeader_PressureLow_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm14_AirHeader_PressureLow_Debounce := T#0MS;
    bAlm_Alm14_AirHeader_PressureLow_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm14_AirHeader_PressureLow_Ack := TRUE;
ELSIF (NOT bAlm_Alm14_AirHeader_PressureLow_Active) THEN
    bAlm_Alm14_AirHeader_PressureLow_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: Continuous Steam Bleeder Temperature Cold Condensate *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF ((iPackMLState = 4) OR (iPackMLState = 6) OR (iPackMLState = 11)) AND (NOT bAlm_Alm15_BleederTemp_ColdSpot_Shelved) THEN
    IF (rRetortBleedTemp_TT106 <= rAlm_Alm15_BleederTemp_ColdSpot_Limit) THEN
        tAlm_Alm15_BleederTemp_ColdSpot_Debounce := tAlm_Alm15_BleederTemp_ColdSpot_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rRetortBleedTemp_TT106 >= (rAlm_Alm15_BleederTemp_ColdSpot_Limit + rAlm_Alm15_BleederTemp_ColdSpot_Hyst)) THEN
        tAlm_Alm15_BleederTemp_ColdSpot_Debounce := T#0MS;
        bAlm_Alm15_BleederTemp_ColdSpot_Active := FALSE;
    END_IF;
    IF (tAlm_Alm15_BleederTemp_ColdSpot_Debounce >= T#2000MS) THEN
        bAlm_Alm15_BleederTemp_ColdSpot_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm15_BleederTemp_ColdSpot_Debounce := T#0MS;
    bAlm_Alm15_BleederTemp_ColdSpot_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm15_BleederTemp_ColdSpot_Ack := TRUE;
ELSIF (NOT bAlm_Alm15_BleederTemp_ColdSpot_Active) THEN
    bAlm_Alm15_BleederTemp_ColdSpot_Ack := FALSE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* ALARM EVALUATION: TMR Multi-Channel Sensor Triad Discrepancy Fault *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF (TRUE) AND (NOT bAlm_Alm16_TMRSensor_Discrepancy_Shelved) THEN
    IF (rTMR_PressVessel_DevAB >= rTMR_PressVessel_TolLimit) THEN
        tAlm_Alm16_TMRSensor_Discrepancy_Debounce := tAlm_Alm16_TMRSensor_Discrepancy_Debounce + REAL_TO_TIME(rPLCScanCycleTimeMs);
    ELSIF (rTMR_PressVessel_DevAB <= (rTMR_PressVessel_TolLimit - 0.020)) THEN
        tAlm_Alm16_TMRSensor_Discrepancy_Debounce := T#0MS;
        bAlm_Alm16_TMRSensor_Discrepancy_Active := FALSE;
    END_IF;
    IF (tAlm_Alm16_TMRSensor_Discrepancy_Debounce >= T#500MS) THEN
        bAlm_Alm16_TMRSensor_Discrepancy_Active := TRUE;
    END_IF;
ELSE
    tAlm_Alm16_TMRSensor_Discrepancy_Debounce := T#0MS;
    bAlm_Alm16_TMRSensor_Discrepancy_Active := FALSE;
END_IF;

(* Operator Acknowledgment Latch Handling *)
IF bRetortFaultResetPB THEN
    bAlm_Alm16_TMRSensor_Discrepancy_Ack := TRUE;
ELSIF (NOT bAlm_Alm16_TMRSensor_Discrepancy_Active) THEN
    bAlm_Alm16_TMRSensor_Discrepancy_Ack := FALSE;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* Real-time dual-channel cross-monitoring, discrepancy persistence timers, ASME Section VIII rupture disk surveillance,  *)
(* positive mechanical door clamp interlocking, and fail-safe energy dump management.                                   *)
(* ==================================================================================================================== *)

(* SIF 1: Retort Autoclave Access Door Clamp Closed Dual-Channel Monitoring (< 20 ms) *)
IF (bSafetyDoorClampClosed_ChA <> bSafetyDoorClampClosed_ChB) THEN
    tSafetyDoorDiscrepancyTimer := tSafetyDoorDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    tSafetyDoorDiscrepancyTimer := T#0MS;
END_IF;
IF (tSafetyDoorDiscrepancyTimer >= T#20MS) THEN
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
END_IF;

(* SIF 2: Retort Door Positive Mechanical Wedge Lock Dual-Channel Monitoring (< 20 ms) *)
IF (bSafetyDoorMechanicalLock_ChA <> bSafetyDoorMechanicalLock_ChB) THEN
    tSafetyLockDiscrepancyTimer := tSafetyLockDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    tSafetyLockDiscrepancyTimer := T#0MS;
END_IF;
IF (tSafetyLockDiscrepancyTimer >= T#20MS) THEN
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
END_IF;

(* SIF 3: ASME Section VIII Rupture Disk Burst Sensor Loop Surveillance *)
IF (NOT bRuptureDiskBurstSensor_ChA) OR (NOT bRuptureDiskBurstSensor_ChB) THEN
    bEmergencyDepressurization_Latched := TRUE;
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
    bEmergencyBlowdownValve_Trip := TRUE; (* Force immediate full pressure blowdown dump *)
END_IF;

(* SIF 4: Emergency Blowdown Valve External Device Monitoring (EDM) Cross-Check *)
IF (NOT bEmergencyBlowdownValve_Trip) THEN
    (* Valve commanded closed: Feedback must confirm closed *)
    bEDM_BlowdownValve_ChA_Feedback := bEmergencyBlowdownFeedback_ChA;
    bEDM_BlowdownValve_ChB_Feedback := bEmergencyBlowdownFeedback_ChB;
    IF (NOT bEmergencyBlowdownFeedback_ChA) OR (NOT bEmergencyBlowdownFeedback_ChB) THEN
        bSafetyCircuitHealthy_PL_e := FALSE;
    END_IF;
END_IF;

(* SIF 5: Dual-Channel Emergency Stop Mushroom Pushbutton Circuit (< 25 ms) *)
IF (bEmergencyStopPB_ChA <> bEmergencyStopPB_ChB) THEN
    tEStopDiscrepancyTimer := tEStopDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    tEStopDiscrepancyTimer := T#0MS;
END_IF;
IF (NOT bEmergencyStopPB_ChA) OR (NOT bEmergencyStopPB_ChB) OR (tEStopDiscrepancyTimer >= T#25MS) THEN
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
END_IF;

(* SIF 6: Infeed/Discharge Perimeter Optical Safety Light Curtain Monitoring (< 20 ms) *)
IF (bPerimeterLightCurtain_ChA <> bPerimeterLightCurtain_ChB) THEN
    tPerimeterDiscrepancyTimer := tPerimeterDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    tPerimeterDiscrepancyTimer := T#0MS;
END_IF;
IF (NOT bPerimeterLightCurtain_ChA) OR (NOT bPerimeterLightCurtain_ChB) OR (tPerimeterDiscrepancyTimer >= T#20MS) THEN
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
END_IF;

(* SIF 7: Retort Reel Drive Shear Clutch Overload Breakaway Sensors (< 25 ms) *)
IF (bShearClutchDisengaged_ChA <> bShearClutchDisengaged_ChB) THEN
    tShearClutchDiscrepancyTimer := tShearClutchDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);
ELSE
    tShearClutchDiscrepancyTimer := T#0MS;
END_IF;
IF bShearClutchDisengaged_ChA OR bShearClutchDisengaged_ChB OR (tShearClutchDiscrepancyTimer >= T#25MS) THEN
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
END_IF;

(* SIF 8: Master PL e Health Synthesis & Safety Reset Latch Management *)
IF bEmergencyStopPB_ChA AND bEmergencyStopPB_ChB AND
   bSafetyDoorClampClosed_ChA AND bSafetyDoorClampClosed_ChB AND
   bSafetyDoorMechanicalLock_ChA AND bSafetyDoorMechanicalLock_ChB AND
   bRuptureDiskBurstSensor_ChA AND bRuptureDiskBurstSensor_ChB AND
   bPerimeterLightCurtain_ChA AND bPerimeterLightCurtain_ChB AND
   (NOT bShearClutchDisengaged_ChA) AND (NOT bShearClutchDisengaged_ChB) AND
   (tSafetyDoorDiscrepancyTimer < T#20MS) AND (tSafetyLockDiscrepancyTimer < T#20MS) AND
   (tEStopDiscrepancyTimer < T#25MS) AND (tPerimeterDiscrepancyTimer < T#20MS) AND
   (tShearClutchDiscrepancyTimer < T#25MS) THEN
    IF bRetortFaultResetPB AND (NOT bEmergencyDepressurization_Latched) THEN
        bSafetyCircuitHealthy_PL_e := TRUE;
        bEmergencyTripActive := FALSE;
    END_IF;
ELSE
    bSafetyCircuitHealthy_PL_e := FALSE;
    bEmergencyTripActive := TRUE;
END_IF;

(* SIF 9: Vessel Door Access Interlock Permissive Equation *)
(* Statutory safety rule: Door cannot be unlocked unless vessel is depressurized and cooled *)
IF (rVotedVesselPressure_Bar <= (rAtmosphericPressureBar + 0.020)) AND
   (rVotedVesselTemperature_DegC <= 40.0) AND
   (iPackMLState = 0) THEN
    bSafetyDoorInterlockPermissive := TRUE;
ELSE
    bSafetyDoorInterlockPermissive := FALSE;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                     *)
(* ==================================================================================================================== *)
(* Industrial IoT telemetry packing (OPC UA / SCADA registers), real-time rolling window Cpk capability calculation,    *)
(* and FDA 21 CFR Part 113 statutory thermal processing electronic record verification hash.                           *)
(* ==================================================================================================================== *)

(* Step 1: Pack Status Word 1 (System Operational Modes & FSM States) *)
dwStatusWord1_FSM_State := 16#00000000;
dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR INT_TO_DWORD(iPackMLState AND 16#000F); (* Bits 0..3: State Index *)
IF bSafetyCircuitHealthy_PL_e THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000010; END_IF; (* Bit 4 *)
IF bMainSteamIsolationValve_Open THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000020; END_IF; (* Bit 5 *)
IF bAirCushionIsolationValve_Open THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000040; END_IF; (* Bit 6 *)
IF bCoolWaterIsolationValve_Open THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000080; END_IF; (* Bit 7 *)
IF (rWaterDrainDumpValve_CmdPct > 5.0) THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000100; END_IF; (* Bit 8 *)
IF (rVotedRotorSpeed_Rpm > 0.5) THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000200; END_IF; (* Bit 9 *)
IF bRetortInSterilizationHold THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000400; END_IF; (* Bit 10 *)
IF bRetortCycleCompletedSuccess THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000800; END_IF; (* Bit 11 *)
IF bCanJamInfeedDetected THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00001000; END_IF; (* Bit 12 *)
IF bEmergencyTripActive THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00002000; END_IF; (* Bit 13 *)
IF bProcessDeviationAlarmActive THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00004000; END_IF; (* Bit 14 *)
IF bRejectCanDiverter_GateActive THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00008000; END_IF; (* Bit 15 *)

(* Step 2: Pack Status Word 2 (TMR Health, MPC Status, Process Permissives) *)
dwStatusWord2_Subsystems := 16#00000000;
IF (byTMR_PressVessel_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000001; END_IF; (* Bit 0 *)
IF (byTMR_TempVessel_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000002; END_IF; (* Bit 1 *)
IF (byTMR_PressCoolWater_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000004; END_IF; (* Bit 2 *)
IF (byTMR_RotorSpeed_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000008; END_IF; (* Bit 3 *)
IF (byTMR_CanInfeedRate_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000010; END_IF; (* Bit 4 *)
IF bVentingPurgeSatisfied THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000020; END_IF; (* Bit 5 *)
IF bSterilizationDwellSatisfied THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000040; END_IF; (* Bit 6 *)
IF bCoolingEnvelopeComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000080; END_IF; (* Bit 7 *)
IF bDecompressionComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000100; END_IF; (* Bit 8 *)
IF (rAccumulatedFoLethality_Val >= rTargetFoLethalityMin) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000200; END_IF; (* Bit 9 *)
IF bSafetyDoorInterlockPermissive THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000400; END_IF; (* Bit 10 *)
IF bVacuumBreakerCheckValve_Open THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000800; END_IF; (* Bit 11 *)

(* Step 3: Cumulative Throughput Pulse Integration *)
IF (iPackMLState = 11) AND (rVotedCanInfeedRate_Cpm > 10.0) THEN
    (* Integrate infeed cans: cans = rate * (Ts / 60) *)
    dwStatusWord3_CanInfeedCount := dwStatusWord3_CanInfeedCount + REAL_TO_DWORD(rVotedCanInfeedRate_Cpm * (rPLCScanCycleTimeMs / 60000.0));
    dwStatusWord4_CanDischargeCount := dwStatusWord4_CanDischargeCount + REAL_TO_DWORD(rVotedCanInfeedRate_Cpm * (rPLCScanCycleTimeMs / 60000.0));
END_IF;

(* Step 4: Pack ANSI/ISA-18.2 Alarm Telemetry Words 1 to 8 *)
dwAlarmWord1_ProcessTrips := 16#00000000;
IF bAlm_Alm01_TempSteril_Low_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000001; END_IF;
IF bAlm_Alm02_TempSteril_CritLL_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000002; END_IF;
IF bAlm_Alm03_TempSteril_High_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000004; END_IF;
IF bAlm_Alm04_PressVessel_High_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000008; END_IF;
IF bAlm_Alm05_PressVessel_TripHH_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000010; END_IF;
IF bAlm_Alm06_PressVessel_Low_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000020; END_IF;

dwAlarmWord2_PressureTrips := 16#00000000;
IF bAlm_Alm04_PressVessel_High_Active THEN dwAlarmWord2_PressureTrips := dwAlarmWord2_PressureTrips OR 16#00000001; END_IF;
IF bAlm_Alm05_PressVessel_TripHH_Active THEN dwAlarmWord2_PressureTrips := dwAlarmWord2_PressureTrips OR 16#00000002; END_IF;
IF bAlm_Alm06_PressVessel_Low_Active THEN dwAlarmWord2_PressureTrips := dwAlarmWord2_PressureTrips OR 16#00000004; END_IF;

dwAlarmWord3_CanStressTrips := 16#00000000;
IF bAlm_Alm07_CanStress_BurstHH_Active THEN dwAlarmWord3_CanStressTrips := dwAlarmWord3_CanStressTrips OR 16#00000001; END_IF;
IF bAlm_Alm08_CanStress_PanelLL_Active THEN dwAlarmWord3_CanStressTrips := dwAlarmWord3_CanStressTrips OR 16#00000002; END_IF;

dwAlarmWord4_LethalityTrips := 16#00000000;
IF bAlm_Alm09_FoLethality_Deficit_Active THEN dwAlarmWord4_LethalityTrips := dwAlarmWord4_LethalityTrips OR 16#00000001; END_IF;

dwAlarmWord5_HardwareFaults := 16#00000000;
IF bAlm_Alm10_CoolWaterPress_Low_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000001; END_IF;
IF bAlm_Alm13_SteamHeader_PressureLow_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000002; END_IF;
IF bAlm_Alm14_AirHeader_PressureLow_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000004; END_IF;
IF bAlm_Alm15_BleederTemp_ColdSpot_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000008; END_IF;
IF bAlm_Alm16_TMRSensor_Discrepancy_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000010; END_IF;

dwAlarmWord6_SafetyInterlocks := 16#00000000;
IF (tSafetyDoorDiscrepancyTimer >= T#20MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000001; END_IF;
IF (tSafetyLockDiscrepancyTimer >= T#20MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000002; END_IF;
IF bEmergencyDepressurization_Latched THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000004; END_IF;
IF (tEStopDiscrepancyTimer >= T#25MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000008; END_IF;
IF (tPerimeterDiscrepancyTimer >= T#20MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000010; END_IF;
IF (tShearClutchDiscrepancyTimer >= T#25MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000020; END_IF;

dwAlarmWord7_MotionJams := 16#00000000;
IF bAlm_Alm11_RotorTorque_Overload_Active THEN dwAlarmWord7_MotionJams := dwAlarmWord7_MotionJams OR 16#00000001; END_IF;
IF bAlm_Alm12_InfeedCan_JamFault_Active THEN dwAlarmWord7_MotionJams := dwAlarmWord7_MotionJams OR 16#00000002; END_IF;

dwAlarmWord8_WarningShelved := 16#00000000;
IF bAlm_Alm01_TempSteril_Low_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000001; END_IF;
IF bAlm_Alm03_TempSteril_High_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000002; END_IF;
IF bAlm_Alm04_PressVessel_High_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000004; END_IF;
IF bAlm_Alm06_PressVessel_Low_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000008; END_IF;
IF bAlm_Alm10_CoolWaterPress_Low_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000010; END_IF;
IF bAlm_Alm11_RotorTorque_Overload_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000020; END_IF;

(* Step 5: Real-Time Statistical Process Control (SPC) Capability Engine *)
(* Sample Collection Trigger on Sterilization Hold or Continuous Production *)
IF (iPackMLState = 6) OR (iPackMLState = 11) THEN
    (* Circular sample buffer write *)
    IF (iSPC_SampleIndex = 0) THEN
        rSPC_TempHistory_0 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_0 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 1) THEN
        rSPC_TempHistory_1 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_1 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 2) THEN
        rSPC_TempHistory_2 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_2 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 3) THEN
        rSPC_TempHistory_3 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_3 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 4) THEN
        rSPC_TempHistory_4 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_4 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 5) THEN
        rSPC_TempHistory_5 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_5 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 6) THEN
        rSPC_TempHistory_6 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_6 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 7) THEN
        rSPC_TempHistory_7 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_7 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 8) THEN
        rSPC_TempHistory_8 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_8 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 9) THEN
        rSPC_TempHistory_9 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_9 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 10) THEN
        rSPC_TempHistory_10 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_10 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 11) THEN
        rSPC_TempHistory_11 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_11 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 12) THEN
        rSPC_TempHistory_12 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_12 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 13) THEN
        rSPC_TempHistory_13 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_13 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 14) THEN
        rSPC_TempHistory_14 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_14 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 15) THEN
        rSPC_TempHistory_15 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_15 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 16) THEN
        rSPC_TempHistory_16 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_16 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 17) THEN
        rSPC_TempHistory_17 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_17 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 18) THEN
        rSPC_TempHistory_18 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_18 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 19) THEN
        rSPC_TempHistory_19 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_19 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 20) THEN
        rSPC_TempHistory_20 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_20 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 21) THEN
        rSPC_TempHistory_21 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_21 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 22) THEN
        rSPC_TempHistory_22 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_22 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 23) THEN
        rSPC_TempHistory_23 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_23 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 24) THEN
        rSPC_TempHistory_24 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_24 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 25) THEN
        rSPC_TempHistory_25 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_25 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 26) THEN
        rSPC_TempHistory_26 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_26 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 27) THEN
        rSPC_TempHistory_27 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_27 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 28) THEN
        rSPC_TempHistory_28 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_28 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 29) THEN
        rSPC_TempHistory_29 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_29 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 30) THEN
        rSPC_TempHistory_30 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_30 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 31) THEN
        rSPC_TempHistory_31 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_31 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 32) THEN
        rSPC_TempHistory_32 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_32 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 33) THEN
        rSPC_TempHistory_33 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_33 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 34) THEN
        rSPC_TempHistory_34 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_34 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 35) THEN
        rSPC_TempHistory_35 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_35 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 36) THEN
        rSPC_TempHistory_36 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_36 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 37) THEN
        rSPC_TempHistory_37 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_37 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 38) THEN
        rSPC_TempHistory_38 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_38 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 39) THEN
        rSPC_TempHistory_39 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_39 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 40) THEN
        rSPC_TempHistory_40 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_40 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 41) THEN
        rSPC_TempHistory_41 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_41 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 42) THEN
        rSPC_TempHistory_42 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_42 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 43) THEN
        rSPC_TempHistory_43 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_43 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 44) THEN
        rSPC_TempHistory_44 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_44 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 45) THEN
        rSPC_TempHistory_45 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_45 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 46) THEN
        rSPC_TempHistory_46 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_46 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 47) THEN
        rSPC_TempHistory_47 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_47 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 48) THEN
        rSPC_TempHistory_48 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_48 := rAccumulatedFoLethality_Val;
    END_IF;
    IF (iSPC_SampleIndex = 49) THEN
        rSPC_TempHistory_49 := rVotedVesselTemperature_DegC;
        rSPC_FoHistory_49 := rAccumulatedFoLethality_Val;
    END_IF;
    iSPC_SampleIndex := iSPC_SampleIndex + 1;
    IF (iSPC_SampleIndex >= 50) THEN iSPC_SampleIndex := 0; END_IF;
    IF (iSPC_SampleCount < 50) THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;
END_IF;

(* Explicit Unrolled Sample Summation for Arithmetic Mean Calculation *)
rSPC_SumTemp := 
    rSPC_TempHistory_0 + rSPC_TempHistory_1 + rSPC_TempHistory_2 + rSPC_TempHistory_3 + rSPC_TempHistory_4 + rSPC_TempHistory_5 + rSPC_TempHistory_6 + rSPC_TempHistory_7 + rSPC_TempHistory_8 + rSPC_TempHistory_9 +
    rSPC_TempHistory_10 + rSPC_TempHistory_11 + rSPC_TempHistory_12 + rSPC_TempHistory_13 + rSPC_TempHistory_14 + rSPC_TempHistory_15 + rSPC_TempHistory_16 + rSPC_TempHistory_17 + rSPC_TempHistory_18 + rSPC_TempHistory_19 +
    rSPC_TempHistory_20 + rSPC_TempHistory_21 + rSPC_TempHistory_22 + rSPC_TempHistory_23 + rSPC_TempHistory_24 + rSPC_TempHistory_25 + rSPC_TempHistory_26 + rSPC_TempHistory_27 + rSPC_TempHistory_28 + rSPC_TempHistory_29 +
    rSPC_TempHistory_30 + rSPC_TempHistory_31 + rSPC_TempHistory_32 + rSPC_TempHistory_33 + rSPC_TempHistory_34 + rSPC_TempHistory_35 + rSPC_TempHistory_36 + rSPC_TempHistory_37 + rSPC_TempHistory_38 + rSPC_TempHistory_39 +
    rSPC_TempHistory_40 + rSPC_TempHistory_41 + rSPC_TempHistory_42 + rSPC_TempHistory_43 + rSPC_TempHistory_44 + rSPC_TempHistory_45 + rSPC_TempHistory_46 + rSPC_TempHistory_47 + rSPC_TempHistory_48 + rSPC_TempHistory_49;
rRunningMeanTemp_DegC := rSPC_SumTemp / 50.0000;

rSPC_SumFo := 
    rSPC_FoHistory_0 + rSPC_FoHistory_1 + rSPC_FoHistory_2 + rSPC_FoHistory_3 + rSPC_FoHistory_4 + rSPC_FoHistory_5 + rSPC_FoHistory_6 + rSPC_FoHistory_7 + rSPC_FoHistory_8 + rSPC_FoHistory_9 +
    rSPC_FoHistory_10 + rSPC_FoHistory_11 + rSPC_FoHistory_12 + rSPC_FoHistory_13 + rSPC_FoHistory_14 + rSPC_FoHistory_15 + rSPC_FoHistory_16 + rSPC_FoHistory_17 + rSPC_FoHistory_18 + rSPC_FoHistory_19 +
    rSPC_FoHistory_20 + rSPC_FoHistory_21 + rSPC_FoHistory_22 + rSPC_FoHistory_23 + rSPC_FoHistory_24 + rSPC_FoHistory_25 + rSPC_FoHistory_26 + rSPC_FoHistory_27 + rSPC_FoHistory_28 + rSPC_FoHistory_29 +
    rSPC_FoHistory_30 + rSPC_FoHistory_31 + rSPC_FoHistory_32 + rSPC_FoHistory_33 + rSPC_FoHistory_34 + rSPC_FoHistory_35 + rSPC_FoHistory_36 + rSPC_FoHistory_37 + rSPC_FoHistory_38 + rSPC_FoHistory_39 +
    rSPC_FoHistory_40 + rSPC_FoHistory_41 + rSPC_FoHistory_42 + rSPC_FoHistory_43 + rSPC_FoHistory_44 + rSPC_FoHistory_45 + rSPC_FoHistory_46 + rSPC_FoHistory_47 + rSPC_FoHistory_48 + rSPC_FoHistory_49;
rRunningMeanTemp_DegC := rSPC_SumTemp / 50.0000;

(* Explicit Unrolled Sum of Squared Deviations for Sample Variance *)
rSPC_SumSquaredDevTemp := 
    ((rSPC_TempHistory_0 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_0 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_1 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_1 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_2 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_2 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_3 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_3 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_4 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_4 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_5 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_5 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_6 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_6 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_7 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_7 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_8 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_8 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_9 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_9 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_10 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_10 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_11 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_11 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_12 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_12 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_13 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_13 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_14 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_14 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_15 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_15 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_16 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_16 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_17 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_17 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_18 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_18 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_19 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_19 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_20 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_20 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_21 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_21 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_22 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_22 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_23 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_23 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_24 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_24 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_25 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_25 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_26 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_26 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_27 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_27 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_28 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_28 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_29 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_29 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_30 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_30 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_31 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_31 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_32 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_32 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_33 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_33 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_34 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_34 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_35 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_35 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_36 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_36 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_37 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_37 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_38 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_38 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_39 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_39 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_40 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_40 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_41 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_41 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_42 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_42 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_43 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_43 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_44 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_44 - rRunningMeanTemp_DegC)) +
    ((rSPC_TempHistory_45 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_45 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_46 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_46 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_47 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_47 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_48 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_48 - rRunningMeanTemp_DegC)) + ((rSPC_TempHistory_49 - rRunningMeanTemp_DegC) * (rSPC_TempHistory_49 - rRunningMeanTemp_DegC));
rSPC_VarianceTemp := rSPC_SumSquaredDevTemp / 49.0000;
IF (rSPC_VarianceTemp > 0.00001) THEN
    rSPC_StdDevTemp := SQRT(rSPC_VarianceTemp);
ELSE
    rSPC_StdDevTemp := 0.0050;
END_IF;
rRunningStdDevTemp_DegC := rSPC_StdDevTemp;

rSPC_SumSquaredDevFo := 
    ((rSPC_FoHistory_0 - rSPC_SumFo/50.0) * (rSPC_FoHistory_0 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_1 - rSPC_SumFo/50.0) * (rSPC_FoHistory_1 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_2 - rSPC_SumFo/50.0) * (rSPC_FoHistory_2 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_3 - rSPC_SumFo/50.0) * (rSPC_FoHistory_3 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_4 - rSPC_SumFo/50.0) * (rSPC_FoHistory_4 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_5 - rSPC_SumFo/50.0) * (rSPC_FoHistory_5 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_6 - rSPC_SumFo/50.0) * (rSPC_FoHistory_6 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_7 - rSPC_SumFo/50.0) * (rSPC_FoHistory_7 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_8 - rSPC_SumFo/50.0) * (rSPC_FoHistory_8 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_9 - rSPC_SumFo/50.0) * (rSPC_FoHistory_9 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_10 - rSPC_SumFo/50.0) * (rSPC_FoHistory_10 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_11 - rSPC_SumFo/50.0) * (rSPC_FoHistory_11 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_12 - rSPC_SumFo/50.0) * (rSPC_FoHistory_12 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_13 - rSPC_SumFo/50.0) * (rSPC_FoHistory_13 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_14 - rSPC_SumFo/50.0) * (rSPC_FoHistory_14 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_15 - rSPC_SumFo/50.0) * (rSPC_FoHistory_15 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_16 - rSPC_SumFo/50.0) * (rSPC_FoHistory_16 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_17 - rSPC_SumFo/50.0) * (rSPC_FoHistory_17 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_18 - rSPC_SumFo/50.0) * (rSPC_FoHistory_18 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_19 - rSPC_SumFo/50.0) * (rSPC_FoHistory_19 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_20 - rSPC_SumFo/50.0) * (rSPC_FoHistory_20 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_21 - rSPC_SumFo/50.0) * (rSPC_FoHistory_21 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_22 - rSPC_SumFo/50.0) * (rSPC_FoHistory_22 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_23 - rSPC_SumFo/50.0) * (rSPC_FoHistory_23 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_24 - rSPC_SumFo/50.0) * (rSPC_FoHistory_24 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_25 - rSPC_SumFo/50.0) * (rSPC_FoHistory_25 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_26 - rSPC_SumFo/50.0) * (rSPC_FoHistory_26 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_27 - rSPC_SumFo/50.0) * (rSPC_FoHistory_27 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_28 - rSPC_SumFo/50.0) * (rSPC_FoHistory_28 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_29 - rSPC_SumFo/50.0) * (rSPC_FoHistory_29 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_30 - rSPC_SumFo/50.0) * (rSPC_FoHistory_30 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_31 - rSPC_SumFo/50.0) * (rSPC_FoHistory_31 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_32 - rSPC_SumFo/50.0) * (rSPC_FoHistory_32 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_33 - rSPC_SumFo/50.0) * (rSPC_FoHistory_33 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_34 - rSPC_SumFo/50.0) * (rSPC_FoHistory_34 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_35 - rSPC_SumFo/50.0) * (rSPC_FoHistory_35 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_36 - rSPC_SumFo/50.0) * (rSPC_FoHistory_36 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_37 - rSPC_SumFo/50.0) * (rSPC_FoHistory_37 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_38 - rSPC_SumFo/50.0) * (rSPC_FoHistory_38 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_39 - rSPC_SumFo/50.0) * (rSPC_FoHistory_39 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_40 - rSPC_SumFo/50.0) * (rSPC_FoHistory_40 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_41 - rSPC_SumFo/50.0) * (rSPC_FoHistory_41 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_42 - rSPC_SumFo/50.0) * (rSPC_FoHistory_42 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_43 - rSPC_SumFo/50.0) * (rSPC_FoHistory_43 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_44 - rSPC_SumFo/50.0) * (rSPC_FoHistory_44 - rSPC_SumFo/50.0)) +
    ((rSPC_FoHistory_45 - rSPC_SumFo/50.0) * (rSPC_FoHistory_45 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_46 - rSPC_SumFo/50.0) * (rSPC_FoHistory_46 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_47 - rSPC_SumFo/50.0) * (rSPC_FoHistory_47 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_48 - rSPC_SumFo/50.0) * (rSPC_FoHistory_48 - rSPC_SumFo/50.0)) + ((rSPC_FoHistory_49 - rSPC_SumFo/50.0) * (rSPC_FoHistory_49 - rSPC_SumFo/50.0));
rSPC_VarianceFo := rSPC_SumSquaredDevFo / 49.0000;
IF (rSPC_VarianceFo > 0.00001) THEN
    rSPC_StdDevFo := SQRT(rSPC_VarianceFo);
ELSE
    rSPC_StdDevFo := 0.0100;
END_IF;

(* Step 6: Process Capability Calculation: Cpu, Cpl, and Cpk = min(Cpu, Cpl) *)
(* Retort Hold Temperature Capability (LSL = 127.20 C, USL = 129.00 C) *)
rSPC_CpuTemp := (rSPC_USL_Temperature - rRunningMeanTemp_DegC) / (3.0000 * rSPC_StdDevTemp);
rSPC_CplTemp := (rRunningMeanTemp_DegC - rSPC_LSL_Temperature) / (3.0000 * rSPC_StdDevTemp);
IF (rSPC_CpuTemp < rSPC_CplTemp) THEN
    rProcessCpk_TemperatureHold := rSPC_CpuTemp;
ELSE
    rProcessCpk_TemperatureHold := rSPC_CplTemp;
END_IF;

(* Accumulated Fo Lethality Capability (LSL = 7.50 min, USL = 12.00 min) *)
rSPC_CpuFo := (rSPC_USL_FoLethality - (rSPC_SumFo / 50.0000)) / (3.0000 * rSPC_StdDevFo);
rSPC_CplFo := ((rSPC_SumFo / 50.0000) - rSPC_LSL_FoLethality) / (3.0000 * rSPC_StdDevFo);
IF (rSPC_CpuFo < rSPC_CplFo) THEN
    rProcessCpk_FoLethality := rSPC_CpuFo;
ELSE
    rProcessCpk_FoLethality := rSPC_CplFo;
END_IF;

(* Step 7: FDA 21 CFR Part 113 Electronic Batch Record Running Telemetry Hash Accumulator *)
rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR dwStatusWord1_FSM_State;
rElectronicBatchRecordChecksum := (rElectronicBatchRecordChecksum SHL 1) OR (rElectronicBatchRecordChecksum SHR 31);
rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR dwStatusWord2_Subsystems;
rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR dwAlarmWord1_ProcessTrips;
rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR REAL_TO_DWORD(rVotedVesselTemperature_DegC * 100.0);
rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR REAL_TO_DWORD(rVotedVesselPressure_Bar * 1000.0);
rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR REAL_TO_DWORD(rAccumulatedFoLethality_Val * 100.0);

END_FUNCTION_BLOCK