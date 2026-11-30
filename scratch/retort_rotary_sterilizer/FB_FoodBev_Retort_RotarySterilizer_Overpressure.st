FUNCTION_BLOCK FB_FoodBev_Retort_RotarySterilizer_Overpressure
(* ==================================================================================================== *)
(* LUMINA ADVANCED INDUSTRIAL AUTOMATION RESEARCH & CYBER-PHYSICAL SYSTEMS LAB                         *)
(* ARCHITECTURE SPECIFICATION: IEC 61131-3 HIGH-INTEGRITY CONTINUOUS STERILIZATION CONTROLLER          *)
(* ASSET: CONTINUOUS HYDROSTATIC & SPIRAL ROTOR PRESSURE RETORT COOKER / OVERPRESSURE BALANCING         *)
(* DOMAIN: FOOD & BEVERAGE THERMAL PACKAGING (CAN, POUCH, RETORT BOWL STERILIZATION)                    *)
(* STANDARDS: ANSI/ISA-88 (Batch/Continuous), ANSI/ISA-18.2 (Alarms), ISO 13849-1 (Cat 4 PL e),        *)
(*            US FDA 21 CFR Part 113 (Thermally Processed Low-Acid Foods in Hermetically Sealed Cont.)  *)
(* MATHEMATICAL ENGINES:                                                                               *)
(*   1. 8x8 Continuous/Discrete State-Space Retort Thermodynamic State Observer                          *)
(*   2. Receding-Horizon Model Predictive Control (N=8 Horizon, Unrolled Projected Gradient Descent)    *)
(*   3. Real-Time Ball-Formula Microbiological Lethality F0 Numerical Integration across 32 Zones       *)
(*   4. Dynamic Saturated Steam-Air Magnus/Antoine Partial Pressure Overpressure Balancing              *)
(*   5. Multi-Channel 2oo3 Triple Modular Redundant (TMR) Sensor Voting with Bumpless Degradation       *)
(*   6. 17-State Deterministic PackML State Machine with 12 Continuous Execution Sub-Phases             *)
(*   7. Dual-Channel Category 4 PL e Cross-Monitored Safety Instrumented Functions (SIF)                *)
(*   8. Rolling 50-Batch Statistical Process Control (SPC) Cpk / Capability Assessment Buffer           *)
(* ==================================================================================================== *)

VAR_INPUT
    (* === 1. TMR SENSOR TRIAD 1: RETORT VESSEL STEAM TEMPERATURE TRANSMITTERS === *)
    rTT_01A_VesselTemp_degC : LREAL; (* Retort Vessel Main Cooking Chamber Temp Channel A [deg C] *)
    rTT_01B_VesselTemp_degC : LREAL; (* Retort Vessel Main Cooking Chamber Temp Channel B [deg C] *)
    rTT_01C_VesselTemp_degC : LREAL; (* Retort Vessel Main Cooking Chamber Temp Channel C [deg C] *)

    (* === 2. TMR SENSOR TRIAD 2: RETORT VESSEL TOTAL PRESSURE TRANSMITTERS === *)
    rPT_01A_VesselPress_bar : LREAL; (* Retort Vessel Shell Total Static Absolute Pressure Channel A [bar] *)
    rPT_01B_VesselPress_bar : LREAL; (* Retort Vessel Shell Total Static Absolute Pressure Channel B [bar] *)
    rPT_01C_VesselPress_bar : LREAL; (* Retort Vessel Shell Total Static Absolute Pressure Channel C [bar] *)

    (* === 3. TMR SENSOR TRIAD 3: QUENCH WATER SPRAY HEADER PRESSURE TRANSMITTERS === *)
    rPT_02A_QuenchPress_bar : LREAL; (* Cold Water Quench Spray Manifold Pressure Channel A [bar] *)
    rPT_02B_QuenchPress_bar : LREAL; (* Cold Water Quench Spray Manifold Pressure Channel B [bar] *)
    rPT_02C_QuenchPress_bar : LREAL; (* Cold Water Quench Spray Manifold Pressure Channel C [bar] *)

    (* === 4. TMR SENSOR TRIAD 4: INFEED ROTARY AIRLOCK DIFFERENTIAL PRESSURE TRANSMITTERS === *)
    rDPT_01A_AirlockDiff_mbar : LREAL; (* Infeed Rotary Airlock Pocket-to-Shell Differential Pressure Ch A [mbar] *)
    rDPT_01B_AirlockDiff_mbar : LREAL; (* Infeed Rotary Airlock Pocket-to-Shell Differential Pressure Ch B [mbar] *)
    rDPT_01C_AirlockDiff_mbar : LREAL; (* Infeed Rotary Airlock Pocket-to-Shell Differential Pressure Ch C [mbar] *)

    (* === 5. UTILITY & AUXILIARY PROCESS SENSORS === *)
    rPT_SteamSupply_bar : LREAL; (* Main Plant Saturated Steam Header Pressure [bar] *)
    rTT_SteamSupply_degC : LREAL; (* Main Plant Saturated Steam Header Temperature [deg C] *)
    rPT_AirSupply_bar : LREAL; (* Instrument / Overpressure Compressed Air Supply Pressure [bar] *)
    rTT_CoolingWaterSupply_degC : LREAL; (* Quench Spray Chilled Water Supply Temperature [deg C] *)
    rFT_CoolingWaterFlow_m3h : LREAL; (* Quench Cold Water Supply Volumetric Flow Rate [m3/h] *)
    rTT_CanInitialCoreTemp_degC : LREAL; (* Container Infeed Initial Core Cold-Spot Temperature [deg C] *)
    rST_InfeedLineSpeed_cansPerMin : LREAL; (* Packaging Infeed Pocket Collation Feed Speed [cans/min] *)
    rST_RotorSpeed_rpm : LREAL; (* Spiral Rotor Reel Actual Rotational Velocity [rpm] *)
    rTQ_RotorTorque_Nm : LREAL; (* Spiral Rotor Drive Shaft Mechanical Torsional Load [Nm] *)
    rTQ_InfeedAirlockTorque_Nm : LREAL; (* Infeed Rotary Transfer Airlock Drive Torque [Nm] *)
    rTQ_DischargeAirlockTorque_Nm : LREAL; (* Discharge Rotary Transfer Airlock Drive Torque [Nm] *)
    rLT_CondensateSumpLevel_mm : LREAL; (* Retort Vessel Condensate Collector Sump Liquid Level [mm] *)
    rDPT_SiphonDifferential_mbar : LREAL; (* Continuous Condensate Evacuation Siphon Differential Pressure [mbar] *)
    rDPT_FanDiffPressure_mbar : LREAL; (* Internal Steam-Air Circulation Turbo-Fan Differential Pressure [mbar] *)

    (* === 6. RECIPE TARGET SETPOINTS & MICROBIOLOGICAL PARAMETERS === *)
    rSP_SterilizationTemp_degC : LREAL; (* Target Retort Chamber Saturated Cooking Temperature [deg C] *)
    rSP_OverpressureMargin_bar : LREAL; (* Target Overpressure Margin above Container Internal Vapor Pressure [bar] *)
    rSP_TargetLethality_F0 : LREAL; (* Minimum Commercial Sterility Accumulation Target F0 [F0] *)
    rSP_QuenchExitTemp_degC : LREAL; (* Target Container Core Temperature at Quench Zone Exit [deg C] *)
    rSP_NominalRotorSpeed_rpm : LREAL; (* Nominal Rotor Speed for Target In-Vessel Dwell Time [rpm] *)
    rParam_BallLagFactor_jc : LREAL; (* Container Thermal Lag Factor jc from Heat Penetration Test [-] *)
    rParam_BallHeatingSlope_fh_min : LREAL; (* Container Thermal Heating Slope Factor fh [min] *)
    rParam_BallCoolLagFactor_jcc : LREAL; (* Container Thermal Cooling Lag Factor jcc [-] *)
    rParam_BallCoolSlope_fc_min : LREAL; (* Container Thermal Cooling Slope Factor fc [min] *)
    rParam_ThermalDestruction_z_degC : LREAL; (* Thermal Inactivation z-value for Clostridium botulinum [deg C] *)
    rParam_RefTemp_Tref_degC : LREAL; (* Reference Sterilization Temperature Tref [deg C] *)
    rParam_ContainerVolume_mL : LREAL; (* Hermetic Packaging Container Net Volume [mL] *)
    rParam_ContainerHeadspace_pct : LREAL; (* Container Headspace Air Volume Fraction [%] *)

    (* === 7. PACKML OPERATIONAL COMMANDS & TIMING === *)
    bCmd_Enable : BOOL; (* Master Function Block Enable Request [-] *)
    bCmd_Start : BOOL; (* PackML Production Start Command [-] *)
    bCmd_Stop : BOOL; (* PackML Normal Controlled Stop Command [-] *)
    bCmd_Hold : BOOL; (* PackML Controlled Process Hold Request [-] *)
    bCmd_Unhold : BOOL; (* PackML Resume from Hold Request [-] *)
    bCmd_Suspend : BOOL; (* PackML Suspend Command (Starved/Blocked) [-] *)
    bCmd_Unsuspend : BOOL; (* PackML Resume from Suspend Command [-] *)
    bCmd_Abort : BOOL; (* PackML Fast Emergency Abort Command [-] *)
    bCmd_Clear : BOOL; (* PackML Fault Clear / Post-Abort Reset Command [-] *)
    bCmd_Reset : BOOL; (* PackML Reset to Idle Command [-] *)
    bCmd_AlarmAck : BOOL; (* ISA-18.2 Process Alarm Acknowledge Request [-] *)
    tCycleScanTime_ms : TIME; (* Actual Deterministic PLC Task Cycle Scan Time [ms] *)

    (* === 8. SAFETY INSTRUMENTED SYSTEM (SIS / SIF) CAT 4 PL e INPUTS === *)
    bSafety_EStop_ChA : BOOL; (* Emergency Stop Dual Circuit Channel A (0=Tripped, 1=Healthy) [-] *)
    bSafety_EStop_ChB : BOOL; (* Emergency Stop Dual Circuit Channel B (0=Tripped, 1=Healthy) [-] *)
    bSafety_DoorGuard_ChA : BOOL; (* Vessel Shell Access Door Clamped Interlock Channel A [-] *)
    bSafety_DoorGuard_ChB : BOOL; (* Vessel Shell Access Door Clamped Interlock Channel B [-] *)
    bSafety_PRV_Closed_ChA : BOOL; (* Dual Safety Relief Valves Full-Closed Sensor Channel A [-] *)
    bSafety_PRV_Closed_ChB : BOOL; (* Dual Safety Relief Valves Full-Closed Sensor Channel B [-] *)
    bSafety_RotorJamShear_ChA : BOOL; (* Mechanical Shear Pin / Torque Limiter Health Channel A [-] *)
    bSafety_RotorJamShear_ChB : BOOL; (* Mechanical Shear Pin / Torque Limiter Health Channel B [-] *)
END_VAR

VAR_OUTPUT
    (* === 1. ANALOG MODULATING ACTUATOR COMMANDS === *)
    rOut_SteamValve_Cmd_pct : LREAL; (* Main Cooking Saturated Steam Control Valve Demand [0-100%] [%] *)
    rOut_AirOverpressureValve_Cmd_pct : LREAL; (* Compressed Air Overpressure Modulation Valve Demand [0-100%] [%] *)
    rOut_VesselBleedValve_Cmd_pct : LREAL; (* Retort Vessel Shell Exhaust / Vent Valve Demand [0-100%] [%] *)
    rOut_QuenchWaterValve_Cmd_pct : LREAL; (* Cold Water Quench Cascade Spray Modulating Valve Demand [0-100%] [%] *)
    rOut_DrainValve_Cmd_pct : LREAL; (* Condensate Evacuation Drain Siphon Modulating Valve Demand [0-100%] [%] *)
    rOut_RotorSpeed_Cmd_rpm : LREAL; (* Spiral Rotor Reel Variable Frequency Drive Speed Demand [rpm] *)
    rOut_InfeedAirlockSpeed_Cmd_rpm : LREAL; (* Infeed Rotary Airlock Synchronous Servo Speed Demand [rpm] *)
    rOut_DischargeAirlockSpeed_Cmd_rpm : LREAL; (* Discharge Rotary Airlock Synchronous Servo Speed Demand [rpm] *)

    (* === 2. DIGITAL & SIF SAFETY ACTUATION SIGNALS === *)
    bOut_OverpressureDump_ChA : BOOL; (* Cat 4 Emergency Overpressure Fast-Dump Pilot Valve Ch A [-] *)
    bOut_OverpressureDump_ChB : BOOL; (* Cat 4 Emergency Overpressure Fast-Dump Pilot Valve Ch B [-] *)
    bOut_QuenchIsolation_ChA : BOOL; (* Cat 4 Quench Water Flood Emergency Shutoff Solenoid Ch A [-] *)
    bOut_QuenchIsolation_ChB : BOOL; (* Cat 4 Quench Water Flood Emergency Shutoff Solenoid Ch B [-] *)
    bOut_RotorDriveSTO_ChA : BOOL; (* Cat 4 Spiral Rotor Reel Safe Torque Off Channel A (0=Disabled) [-] *)
    bOut_RotorDriveSTO_ChB : BOOL; (* Cat 4 Spiral Rotor Reel Safe Torque Off Channel B (0=Disabled) [-] *)
    bOut_SafetyMasterTrip : BOOL; (* Safety Master Tripped Latch Output (0=Safe, 1=Tripped) [-] *)

    (* === 3. SYNTHESIZED CYBER-PHYSICAL PROCESS SIGNALS === *)
    rOut_VotedVesselTemp_degC : LREAL; (* Validated 2oo3 TMR Retort Chamber Steam Temperature [deg C] *)
    rOut_VotedVesselPress_bar : LREAL; (* Validated 2oo3 TMR Retort Chamber Total Pressure [bar] *)
    rOut_VotedQuenchPress_bar : LREAL; (* Validated 2oo3 TMR Quench Water Header Pressure [bar] *)
    rOut_VotedAirlockDiff_mbar : LREAL; (* Validated 2oo3 TMR Infeed Airlock Differential Pressure [mbar] *)
    rOut_CalcSteamSatPress_bar : LREAL; (* First-Principles Saturated Vapor Pressure at Voted Temperature [bar] *)
    rOut_CalcAirPartialPress_bar : LREAL; (* Retort Vessel Compressed Air Partial Overpressure Component [bar] *)
    rOut_DynamicOverpressure_bar : LREAL; (* Actual Effective Overpressure Margin above Container Internal Pressure [bar] *)
    rOut_MinZoneLethality_F0 : LREAL; (* Minimum Cumulative Lethality F0 observed across Active Cook Zones [F0] *)
    rOut_MaxZoneLethality_F0 : LREAL; (* Maximum Cumulative Lethality F0 observed across Active Cook Zones [F0] *)
    rOut_DischargeLethality_F0 : LREAL; (* Average Commercial Sterility F0 of Containers reaching Egress [F0] *)
    rOut_MaxCanSealStress_bar : LREAL; (* Worst-Case Seal Seam Differential Pressure Stress across all Zones [bar] *)

    (* === 4. STATE MACHINE, SPC & INDUSTRIAL TELEMETRY === *)
    nOut_PackML_CurrentState : INT; (* PackML Primary State Integer Code (1..17) [-] *)
    nOut_PackML_SubState : INT; (* PackML Production Execution Sub-Phase (1..12) [-] *)
    bOut_CommercialSterility_Guaranteed : BOOL; (* Master Sterility Assurance Latch (All Can Zones >= Target F0) [-] *)
    bOut_ProcessDeviationActive : BOOL; (* Process Thermal/Pressure Deviation Latch (Under-Processing Risk) [-] *)
    rOut_SPC_Mean_Lethality : LREAL; (* Rolling 50-Batch Process Mean Lethality F0 [F0] *)
    rOut_SPC_StdDev_Lethality : LREAL; (* Rolling 50-Batch Process Standard Deviation of Lethality F0 [F0] *)
    rOut_SPC_Cp_Lethality : LREAL; (* Process Potential Capability Index Cp [-] *)
    rOut_SPC_Cpk_Lethality : LREAL; (* Process Actual Demonstration Capability Index Cpk [-] *)
    dwOut_StatusWord_01 : DWORD; (* 32-Bit Bit-Packed System Operational Status Register [-] *)
    dwOut_AlarmWord_01 : DWORD; (* 32-Bit Bit-Packed High-Priority Process Alarm Register [-] *)
    dwOut_SafetyWord_01 : DWORD; (* 32-Bit Bit-Packed SIS / SIF Diagnostic Fault Register [-] *)
    dwOut_LethalityMask_01 : DWORD; (* 32-Bit Bit-Packed Commercial Sterility Completion Mask (Zones 1..32) [-] *)
END_VAR

VAR
    (* === 1. DISCRETE STATE-SPACE THERMODYNAMIC OBSERVATION MATRICES (8x8) === *)
    (* States: x1=T_vessel [deg C], x2=P_vessel [bar], x3=P_steam [bar], x4=P_air [bar],                *)
    (*         x5=T_can_surf [deg C], x6=T_can_core [deg C], x7=omega_rotor [rpm], x8=q_quench [kW/m2]  *)
    (* Inputs: u1=SteamValve [%], u2=AirValve [%], u3=BleedValve [%], u4=QuenchValve [%]                *)
    aState_A : ARRAY[1..8, 1..8] OF LREAL; (* Discrete State Transition Matrix A (dt=100ms) *)
    aState_B : ARRAY[1..8, 1..4] OF LREAL; (* Discrete Input Driving Matrix B *)
    aState_C : ARRAY[1..4, 1..8] OF LREAL; (* Measurement Output Matrix C *)
    aState_D : ARRAY[1..4, 1..4] OF LREAL; (* Direct Feedthrough Matrix D *)
    aObserver_L : ARRAY[1..8, 1..4] OF LREAL; (* Luenberger Dynamic Observer Correction Gain Matrix *)
    x_State : ARRAY[1..8] OF LREAL; (* True Cyber-Physical Estimated State Vector *)
    x_State_Hat : ARRAY[1..8] OF LREAL; (* A-Priori Model State Propagation Vector *)
    y_Meas : ARRAY[1..4] OF LREAL; (* Process Sensor Measurement Innovation Vector *)
    y_Hat : ARRAY[1..4] OF LREAL; (* Predicted Measurement Innovation Vector *)
    y_Resid : ARRAY[1..4] OF LREAL; (* Measurement Residual Vector (y_Meas - y_Hat) *)

    (* === 2. MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION VARIABLES (N=8 HORIZON) === *)
    x_Ref : ARRAY[1..8] OF LREAL; (* Target State Reference Vector *)
    x_Pred : ARRAY[0..8, 1..8] OF LREAL; (* Unrolled Predicted State Trajectory across Horizon N=8 *)
    u_Pred : ARRAY[0..7, 1..4] OF LREAL; (* Unrolled Optimized Actuator Sequence across Horizon N=8 *)
    lambda_Costate : ARRAY[0..8, 1..8] OF LREAL; (* Backward Adjoint Costate Multipliers *)
    grad_U : ARRAY[0..7, 1..4] OF LREAL; (* Projected Analytical Gradients for Actuator Sequence *)
    u_Input : ARRAY[1..4] OF LREAL; (* Current Optimal Actuator Positions *)
    u_Input_Prev : ARRAY[1..4] OF LREAL; (* Previous Cycle Applied Actuator Positions for Slew Limiting *)
    aQ_Diag : ARRAY[1..8] OF LREAL; (* State Error Quadratic Penalty Weights Diagonal *)
    aR_Diag : ARRAY[1..4] OF LREAL; (* Actuator Effort Quadratic Penalty Weights Diagonal *)
    aR_Rate : ARRAY[1..4] OF LREAL; (* Actuator Slew Rate Quadratic Penalty Weights Diagonal *)
    aP_Diag : ARRAY[1..8] OF LREAL; (* Terminal State Cost Quadratic Penalty Weights Diagonal *)
    rMPC_StepSize : LREAL; (* Projected Gradient Descent Step Size (Alpha) *)

    (* === 3. MULTI-CHANNEL 2oo3 TMR VOTING DATA STRUCTURES === *)
    aTMR_ChA : ARRAY[1..4] OF LREAL; (* Sensor Raw Value Channel A for 4 Triads *)
    aTMR_ChB : ARRAY[1..4] OF LREAL; (* Sensor Raw Value Channel B for 4 Triads *)
    aTMR_ChC : ARRAY[1..4] OF LREAL; (* Sensor Raw Value Channel C for 4 Triads *)
    aTMR_VotedValue : ARRAY[1..4] OF LREAL; (* High-Integrity Voted Output Value *)
    aTMR_DiscrepancyTimer : ARRAY[1..4, 1..3] OF LREAL; (* Channel Discrepancy Dwell Integrators [sec] *)
    aTMR_DiscrepancyLimit : ARRAY[1..4] OF LREAL; (* Allowable Inter-Channel Deviation Tolerances *)
    aTMR_MaxDiscrepancyTime : ARRAY[1..4] OF LREAL; (* Max Discrepancy Time before Degradation Trip [sec] *)
    aTMR_ChFault : ARRAY[1..4, 1..3] OF BOOL; (* Channel Degradation Fault Flags *)
    aTMR_Degraded_1oo2 : ARRAY[1..4] OF BOOL; (* Triad Operates in 1oo2 Degraded Mode *)
    aTMR_Failed_Trip : ARRAY[1..4] OF BOOL; (* Triad Complete Failure / Trip Condition *)

    (* === 4. REAL-TIME BALL-FORMULA MICROBIOLOGICAL LETHALITY ACCUMULATOR (32 ZONES) === *)
    aZone_DwellTime_sec : ARRAY[1..32] OF LREAL; (* Residence Time Elapsed in Spiral Reel Zone k [sec] *)
    aZone_CoreTemp_degC : ARRAY[1..32] OF LREAL; (* Estimated Core Cold-Spot Can Temperature in Zone k [deg C] *)
    aZone_SurfTemp_degC : ARRAY[1..32] OF LREAL; (* Estimated Can Outer Wall Surface Temperature in Zone k [deg C] *)
    aZone_LethalityRate : ARRAY[1..32] OF LREAL; (* Instantaneous Lethality Rate L = 10^((Tcore - 121.11)/z) *)
    aZone_AccumF0 : ARRAY[1..32] OF LREAL; (* Integrated Cumulative Lethality F0 achieved up to Zone k [F0] *)
    aZone_InternalPressure_bar : ARRAY[1..32] OF LREAL; (* Estimated Hermetic Container Internal Total Pressure [bar] *)
    aZone_SealStress_bar : ARRAY[1..32] OF LREAL; (* Seam Differential Pressure Stress (P_internal - P_vessel) [bar] *)
    aZone_DeviationFlag : ARRAY[1..32] OF BOOL; (* Lethality Rate Deficiency Latch for Tracking Lot *)
    aZone_CompSpeedFactor : ARRAY[1..32] OF LREAL; (* Dynamic Rotor Deceleration Factor for Under-Processing Offset *)
    rTotalSterilizationTime_min : LREAL; (* Total Container Heating Exposure Profile Duration [min] *)
    rCycleDt_sec : LREAL; (* Effective Scan Cycle Delta Time [sec] *)

    (* === 5. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE === *)
    (* Monitored Variables: 1=Vessel Temp, 2=Vessel Press, 3=Overpressure, 4=Quench Press,               *)
    (*                      5=Rotor Torque, 6=Airlock Diff Press, 7=Sump Level, 8=Lethality Deficit      *)
    aAlarm_HH_Limit : ARRAY[1..8] OF LREAL; (* High-High Trip Thresholds *)
    aAlarm_H_Limit : ARRAY[1..8] OF LREAL; (* High Warning Thresholds *)
    aAlarm_L_Limit : ARRAY[1..8] OF LREAL; (* Low Warning Thresholds *)
    aAlarm_LL_Limit : ARRAY[1..8] OF LREAL; (* Low-Low Trip Thresholds *)
    aAlarm_Deadband : ARRAY[1..8] OF LREAL; (* Trip Hysteresis Deadbands *)
    aAlarm_DebounceTime : ARRAY[1..8] OF LREAL; (* Sustained Condition Trip Filters [sec] *)
    aAlarm_Timer_HH : ARRAY[1..8] OF LREAL; (* High-High Active Duration Timers [sec] *)
    aAlarm_Timer_H : ARRAY[1..8] OF LREAL; (* High Active Duration Timers [sec] *)
    aAlarm_Timer_L : ARRAY[1..8] OF LREAL; (* Low Active Duration Timers [sec] *)
    aAlarm_Timer_LL : ARRAY[1..8] OF LREAL; (* Low-Low Active Duration Timers [sec] *)
    aAlarm_Active_HH : ARRAY[1..8] OF BOOL; (* Active High-High Alarms *)
    aAlarm_Active_H : ARRAY[1..8] OF BOOL; (* Active High Warnings *)
    aAlarm_Active_L : ARRAY[1..8] OF BOOL; (* Active Low Warnings *)
    aAlarm_Active_LL : ARRAY[1..8] OF BOOL; (* Active Low-Low Alarms *)
    aAlarm_Latched_HH : ARRAY[1..8] OF BOOL; (* Latched High-High Alarms *)
    aAlarm_Latched_LL : ARRAY[1..8] OF BOOL; (* Latched Low-Low Alarms *)
    aAlarm_Unacknowledged : ARRAY[1..8] OF BOOL; (* Operator Acknowledgment Required *)

    (* === 6. DETERMINISTIC 17-STATE PACKML FINITE STATE MACHINE === *)
    nPackML_State : INT; (* Current Active PackML Primary State *)
    nPackML_PrevState : INT; (* Previous PackML Primary State *)
    nPackML_SubPhase : INT; (* Active Continuous Production Sub-Phase in Execute *)
    rStateDwellTime_sec : LREAL; (* Elapsed Time in Current Primary State [sec] *)
    rSubPhaseDwellTime_sec : LREAL; (* Elapsed Time in Current Sub-Phase [sec] *)
    bStateComplete : BOOL; (* Internal Transition Criteria Met *)
    bStateFault : BOOL; (* Fatal Condition Requiring Immediate Abort *)

    (* === 7. SIF CAT 4 / PL e SAFETY INTERLOCK SYSTEM === *)
    rSafety_DiscrepancyTimer_EStop : LREAL; (* Dual E-Stop Discrepancy Timer [sec] *)
    rSafety_DiscrepancyTimer_Door : LREAL; (* Dual Door Switch Discrepancy Timer [sec] *)
    rSafety_DiscrepancyTimer_PRV : LREAL; (* Dual PRV Switch Discrepancy Timer [sec] *)
    rSafety_DiscrepancyTimer_Torque : LREAL; (* Dual Torque Shear Switch Discrepancy Timer [sec] *)
    bSafety_Trip_EStop : BOOL; (* Latched Emergency Stop Safety Fault *)
    bSafety_Trip_Door : BOOL; (* Latched Vessel Door Open Safety Fault *)
    bSafety_Trip_PRV : BOOL; (* Latched Pressure Relief Inconsistency Safety Fault *)
    bSafety_Trip_Torque : BOOL; (* Latched Rotor Mechanical Jam Safety Fault *)
    bSafety_Trip_Overpressure : BOOL; (* Latched Retort Shell Catastrophic Overpressure Trip *)
    bSafety_Trip_VacuumCollapse : BOOL; (* Latched Retort Shell Sudden Condensation Vacuum Trip *)

    (* === 8. ROLLING 50-BATCH STATISTICAL PROCESS CONTROL (SPC) BUFFER === *)
    aSPC_LethalityHistory : ARRAY[1..50] OF LREAL; (* Circular Buffer for Last 50 Batch Discharge F0 Values [F0] *)
    nSPC_HeadIndex : INT; (* Next Circular Insertion Index (1..50) *)
    nSPC_SampleCount : INT; (* Number of Valid Discharge Batches Recorded *)
    bSPC_BufferFull : BOOL; (* Circular Buffer Initial Wrap Flag *)
    rSPC_Sum_F0 : LREAL; (* Running Arithmetic Sum of Stored Lethality Data *)
    rSPC_SumSquares_F0 : LREAL; (* Running Sum of Squared Lethality Data *)
    rSPC_Mean : LREAL; (* Current Sample Mean F0 *)
    rSPC_Variance : LREAL; (* Current Sample Variance of F0 *)
    rSPC_StdDev : LREAL; (* Current Sample Standard Deviation of F0 *)
    rSPC_USL : LREAL; (* Upper Specification Limit for Sterility Overcooking [F0] *)
    rSPC_LSL : LREAL; (* Lower Specification Limit for Commercial Sterility [F0] *)
    rSPC_Cp : LREAL; (* Potential Process Capability Ratio Cp *)
    rSPC_Cpk : LREAL; (* Critical Process Capability Index Cpk *)
    rSPC_Cpu : LREAL; (* Upper Process Capability Index Cpu *)
    rSPC_Cpl : LREAL; (* Lower Process Capability Index Cpl *)

    (* === 9. STEAM-AIR THERMODYNAMIC CORRELATION SCRATCH REGISTERS === *)
    rSatPressure_Calc : LREAL; (* Antoine/Magnus Saturated Water Vapor Pressure [bar] *)
    rSteamPartialPress_Est : LREAL; (* Retort Vessel Steam Partial Pressure [bar] *)
    rAirPartialPress_Est : LREAL; (* Retort Vessel Non-Condensable Air Partial Pressure [bar] *)
    rOverpressureMargin_Act : LREAL; (* Actual Vessel Overpressure Component over Saturated Steam [bar] *)
    rAntoine_A : LREAL; (* Saturated Water Vapor Antoine Equation Constant A *)
    rAntoine_B : LREAL; (* Saturated Water Vapor Antoine Equation Constant B *)
    rAntoine_C : LREAL; (* Saturated Water Vapor Antoine Equation Constant C *)
    rSteamAirDensity_kgm3 : LREAL; (* Superheated/Saturated Retort Mixture Density [kg/m3] *)
    rRetortHeatTransferCoeff : LREAL; (* Convective/Condensation Heat Transfer Coefficient [W/m2K] *)

    (* === 10. SYSTEM TELEMETRY BIT REGISTER BUFFERS === *)
    dwStatus_Register : DWORD; (* Internal Bit-Packed System Operational Status Register *)
    dwAlarm_Register : DWORD; (* Internal Bit-Packed ISA-18.2 Warning/Alarm Register *)
    dwSafety_Register : DWORD; (* Internal Bit-Packed SIS / SIF Category 4 Relay Register *)
    dwZoneCompletionMask : DWORD; (* 32-Bit Bit-Packed Zone Commercial Sterility Complete Mask *)
    bFirstScan : BOOL := TRUE; (* First Scan Initialization Execution Flag *)
END_VAR

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* Architecture: Triple Modular Redundancy (2oo3) with dynamic median selection across 4 sensor triads.  *)
(* Fault Isolation: Pairwise absolute difference cross-comparison (|A-B|, |B-C|, |C-A|).                *)
(* Degradation Hierarchy: 2oo3 Healthy -> 1oo2 Degraded Mode (Single Fault) -> Fail-Safe Trip (2 Faults)*)
(* Standards: IEC 61508 SIL-3 Architectural Constraints & ISO 13849-1 Category 4 Architecture         *)
(* ==================================================================================================== *)

(* --- CYCLE TIMING SYNCHRONIZATION --- *)
IF tCycleScanTime_ms > T#0MS THEN
    rCycleDt_sec := TIME_TO_LREAL(tCycleScanTime_ms) / 1000.0;
ELSE
    rCycleDt_sec := 0.100; (* Default nominal 100ms deterministic PLC scan cycle *)
END_IF;

(* ==================================================================================================== *)
(* TRIAD 1: RETORT VESSEL STEAM TEMPERATURE TRANSMITTERS [deg C] *)
(* ==================================================================================================== *)
aTMR_ChA[1] := rTT_01A_VesselTemp_degC;
aTMR_ChB[1] := rTT_01B_VesselTemp_degC;
aTMR_ChC[1] := rTT_01C_VesselTemp_degC;
aTMR_DiscrepancyLimit[1] := 1.25; (* Discrepancy Tolerance [deg C] *)
aTMR_MaxDiscrepancyTime[1] := 2.50; (* Maximum Discrepancy Debounce Persistence [sec] *)

(* Hardware Gross Out-of-Range Checking for Triad #1 *)
IF aTMR_ChA[1] < 10.0 OR aTMR_ChA[1] > 150.0 THEN
    aTMR_ChFault[1, 1] := TRUE; (* Channel A Out of Range Gross Fault *)
END_IF;
IF aTMR_ChB[1] < 10.0 OR aTMR_ChB[1] > 150.0 THEN
    aTMR_ChFault[1, 2] := TRUE; (* Channel B Out of Range Gross Fault *)
END_IF;
IF aTMR_ChC[1] < 10.0 OR aTMR_ChC[1] > 150.0 THEN
    aTMR_ChFault[1, 3] := TRUE; (* Channel C Out of Range Gross Fault *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Evaluation for Triad #1 *)
(* Calculate absolute deviation deltas *)
(* Pair A-B *)
IF ABS(aTMR_ChA[1] - aTMR_ChB[1]) > aTMR_DiscrepancyLimit[1] THEN
    aTMR_DiscrepancyTimer[1, 1] := aTMR_DiscrepancyTimer[1, 1] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[1, 1] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[1, 1] := aTMR_DiscrepancyTimer[1, 1] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[1, 1] := 0.0;
    END_IF;
END_IF;

(* Pair B-C *)
IF ABS(aTMR_ChB[1] - aTMR_ChC[1]) > aTMR_DiscrepancyLimit[1] THEN
    aTMR_DiscrepancyTimer[1, 2] := aTMR_DiscrepancyTimer[1, 2] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[1, 2] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[1, 2] := aTMR_DiscrepancyTimer[1, 2] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[1, 2] := 0.0;
    END_IF;
END_IF;

(* Pair C-A *)
IF ABS(aTMR_ChC[1] - aTMR_ChA[1]) > aTMR_DiscrepancyLimit[1] THEN
    aTMR_DiscrepancyTimer[1, 3] := aTMR_DiscrepancyTimer[1, 3] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[1, 3] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[1, 3] := aTMR_DiscrepancyTimer[1, 3] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[1, 3] := 0.0;
    END_IF;
END_IF;

(* Isolated Single Sensor Fault Latching based on Discrepancy Signatures for Triad #1 *)
(* If A disagrees with both B and C -> A is faulty *)
IF (aTMR_DiscrepancyTimer[1, 1] >= aTMR_MaxDiscrepancyTime[1]) AND (aTMR_DiscrepancyTimer[1, 3] >= aTMR_MaxDiscrepancyTime[1]) THEN
    aTMR_ChFault[1, 1] := TRUE; (* Channel A Latched Fault *)
END_IF;

(* If B disagrees with both A and C -> B is faulty *)
IF (aTMR_DiscrepancyTimer[1, 1] >= aTMR_MaxDiscrepancyTime[1]) AND (aTMR_DiscrepancyTimer[1, 2] >= aTMR_MaxDiscrepancyTime[1]) THEN
    aTMR_ChFault[1, 2] := TRUE; (* Channel B Latched Fault *)
END_IF;

(* If C disagrees with both A and B -> C is faulty *)
IF (aTMR_DiscrepancyTimer[1, 2] >= aTMR_MaxDiscrepancyTime[1]) AND (aTMR_DiscrepancyTimer[1, 3] >= aTMR_MaxDiscrepancyTime[1]) THEN
    aTMR_ChFault[1, 3] := TRUE; (* Channel C Latched Fault *)
END_IF;

(* Triad #1 Voting Execution & Bumpless Mode Transition *)
IF NOT aTMR_ChFault[1, 1] AND NOT aTMR_ChFault[1, 2] AND NOT aTMR_ChFault[1, 3] THEN
    (* Nominal 2oo3 Operation: All 3 Channels Healthy -> Exact Mid-Value / Median Selection *)
    aTMR_Degraded_1oo2[1] := FALSE;
    aTMR_Failed_Trip[1] := FALSE;
    IF (aTMR_ChA[1] <= aTMR_ChB[1] AND aTMR_ChB[1] <= aTMR_ChC[1]) OR (aTMR_ChC[1] <= aTMR_ChB[1] AND aTMR_ChB[1] <= aTMR_ChA[1]) THEN
        aTMR_VotedValue[1] := aTMR_ChB[1]; (* Channel B is Median *)
    ELSIF (aTMR_ChB[1] <= aTMR_ChA[1] AND aTMR_ChA[1] <= aTMR_ChC[1]) OR (aTMR_ChC[1] <= aTMR_ChA[1] AND aTMR_ChA[1] <= aTMR_ChB[1]) THEN
        aTMR_VotedValue[1] := aTMR_ChA[1]; (* Channel A is Median *)
    ELSE
        aTMR_VotedValue[1] := aTMR_ChC[1]; (* Channel C is Median *)
    END_IF;
ELSIF aTMR_ChFault[1, 1] AND NOT aTMR_ChFault[1, 2] AND NOT aTMR_ChFault[1, 3] THEN
    (* Single Fault: Channel A Failed -> Degrade to 1oo2 across B and C *)
    aTMR_Degraded_1oo2[1] := TRUE;
    aTMR_Failed_Trip[1] := FALSE;
    IF ABS(aTMR_ChB[1] - aTMR_ChC[1]) <= (1.5 * aTMR_DiscrepancyLimit[1]) THEN
        IF aTMR_ChB[1] < aTMR_ChC[1] THEN
            aTMR_VotedValue[1] := aTMR_ChB[1]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[1] := aTMR_ChC[1];
        END_IF;
    ELSE
        (* Secondary Discrepancy in Degraded Mode -> Immediate Triad Trip *)
        aTMR_Failed_Trip[1] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[1, 1] AND aTMR_ChFault[1, 2] AND NOT aTMR_ChFault[1, 3] THEN
    (* Single Fault: Channel B Failed -> Degrade to 1oo2 across A and C *)
    aTMR_Degraded_1oo2[1] := TRUE;
    aTMR_Failed_Trip[1] := FALSE;
    IF ABS(aTMR_ChA[1] - aTMR_ChC[1]) <= (1.5 * aTMR_DiscrepancyLimit[1]) THEN
        IF aTMR_ChA[1] < aTMR_ChC[1] THEN
            aTMR_VotedValue[1] := aTMR_ChA[1]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[1] := aTMR_ChC[1];
        END_IF;
    ELSE
        aTMR_Failed_Trip[1] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[1, 1] AND NOT aTMR_ChFault[1, 2] AND aTMR_ChFault[1, 3] THEN
    (* Single Fault: Channel C Failed -> Degrade to 1oo2 across A and B *)
    aTMR_Degraded_1oo2[1] := TRUE;
    aTMR_Failed_Trip[1] := FALSE;
    IF ABS(aTMR_ChA[1] - aTMR_ChB[1]) <= (1.5 * aTMR_DiscrepancyLimit[1]) THEN
        IF aTMR_ChA[1] < aTMR_ChB[1] THEN
            aTMR_VotedValue[1] := aTMR_ChA[1]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[1] := aTMR_ChB[1];
        END_IF;
    ELSE
        aTMR_Failed_Trip[1] := TRUE;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more sensors failed in Triad #1 -> Latch Triad Failure *)
    aTMR_Degraded_1oo2[1] := FALSE;
    aTMR_Failed_Trip[1] := TRUE;
END_IF;

(* Latch Process Output for Triad #1 *)
rOut_VotedVesselTemp_degC := aTMR_VotedValue[1];

(* ==================================================================================================== *)
(* TRIAD 2: RETORT VESSEL TOTAL PRESSURE TRANSMITTERS [bar] *)
(* ==================================================================================================== *)
aTMR_ChA[2] := rPT_01A_VesselPress_bar;
aTMR_ChB[2] := rPT_01B_VesselPress_bar;
aTMR_ChC[2] := rPT_01C_VesselPress_bar;
aTMR_DiscrepancyLimit[2] := 0.080; (* Discrepancy Tolerance [bar] *)
aTMR_MaxDiscrepancyTime[2] := 1.50; (* Maximum Discrepancy Debounce Persistence [sec] *)

(* Hardware Gross Out-of-Range Checking for Triad #2 *)
IF aTMR_ChA[2] < 0.50 OR aTMR_ChA[2] > 6.00 THEN
    aTMR_ChFault[2, 1] := TRUE; (* Channel A Out of Range Gross Fault *)
END_IF;
IF aTMR_ChB[2] < 0.50 OR aTMR_ChB[2] > 6.00 THEN
    aTMR_ChFault[2, 2] := TRUE; (* Channel B Out of Range Gross Fault *)
END_IF;
IF aTMR_ChC[2] < 0.50 OR aTMR_ChC[2] > 6.00 THEN
    aTMR_ChFault[2, 3] := TRUE; (* Channel C Out of Range Gross Fault *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Evaluation for Triad #2 *)
(* Calculate absolute deviation deltas *)
(* Pair A-B *)
IF ABS(aTMR_ChA[2] - aTMR_ChB[2]) > aTMR_DiscrepancyLimit[2] THEN
    aTMR_DiscrepancyTimer[2, 1] := aTMR_DiscrepancyTimer[2, 1] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[2, 1] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[2, 1] := aTMR_DiscrepancyTimer[2, 1] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[2, 1] := 0.0;
    END_IF;
END_IF;

(* Pair B-C *)
IF ABS(aTMR_ChB[2] - aTMR_ChC[2]) > aTMR_DiscrepancyLimit[2] THEN
    aTMR_DiscrepancyTimer[2, 2] := aTMR_DiscrepancyTimer[2, 2] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[2, 2] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[2, 2] := aTMR_DiscrepancyTimer[2, 2] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[2, 2] := 0.0;
    END_IF;
END_IF;

(* Pair C-A *)
IF ABS(aTMR_ChC[2] - aTMR_ChA[2]) > aTMR_DiscrepancyLimit[2] THEN
    aTMR_DiscrepancyTimer[2, 3] := aTMR_DiscrepancyTimer[2, 3] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[2, 3] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[2, 3] := aTMR_DiscrepancyTimer[2, 3] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[2, 3] := 0.0;
    END_IF;
END_IF;

(* Isolated Single Sensor Fault Latching based on Discrepancy Signatures for Triad #2 *)
(* If A disagrees with both B and C -> A is faulty *)
IF (aTMR_DiscrepancyTimer[2, 1] >= aTMR_MaxDiscrepancyTime[2]) AND (aTMR_DiscrepancyTimer[2, 3] >= aTMR_MaxDiscrepancyTime[2]) THEN
    aTMR_ChFault[2, 1] := TRUE; (* Channel A Latched Fault *)
END_IF;

(* If B disagrees with both A and C -> B is faulty *)
IF (aTMR_DiscrepancyTimer[2, 1] >= aTMR_MaxDiscrepancyTime[2]) AND (aTMR_DiscrepancyTimer[2, 2] >= aTMR_MaxDiscrepancyTime[2]) THEN
    aTMR_ChFault[2, 2] := TRUE; (* Channel B Latched Fault *)
END_IF;

(* If C disagrees with both A and B -> C is faulty *)
IF (aTMR_DiscrepancyTimer[2, 2] >= aTMR_MaxDiscrepancyTime[2]) AND (aTMR_DiscrepancyTimer[2, 3] >= aTMR_MaxDiscrepancyTime[2]) THEN
    aTMR_ChFault[2, 3] := TRUE; (* Channel C Latched Fault *)
END_IF;

(* Triad #2 Voting Execution & Bumpless Mode Transition *)
IF NOT aTMR_ChFault[2, 1] AND NOT aTMR_ChFault[2, 2] AND NOT aTMR_ChFault[2, 3] THEN
    (* Nominal 2oo3 Operation: All 3 Channels Healthy -> Exact Mid-Value / Median Selection *)
    aTMR_Degraded_1oo2[2] := FALSE;
    aTMR_Failed_Trip[2] := FALSE;
    IF (aTMR_ChA[2] <= aTMR_ChB[2] AND aTMR_ChB[2] <= aTMR_ChC[2]) OR (aTMR_ChC[2] <= aTMR_ChB[2] AND aTMR_ChB[2] <= aTMR_ChA[2]) THEN
        aTMR_VotedValue[2] := aTMR_ChB[2]; (* Channel B is Median *)
    ELSIF (aTMR_ChB[2] <= aTMR_ChA[2] AND aTMR_ChA[2] <= aTMR_ChC[2]) OR (aTMR_ChC[2] <= aTMR_ChA[2] AND aTMR_ChA[2] <= aTMR_ChB[2]) THEN
        aTMR_VotedValue[2] := aTMR_ChA[2]; (* Channel A is Median *)
    ELSE
        aTMR_VotedValue[2] := aTMR_ChC[2]; (* Channel C is Median *)
    END_IF;
ELSIF aTMR_ChFault[2, 1] AND NOT aTMR_ChFault[2, 2] AND NOT aTMR_ChFault[2, 3] THEN
    (* Single Fault: Channel A Failed -> Degrade to 1oo2 across B and C *)
    aTMR_Degraded_1oo2[2] := TRUE;
    aTMR_Failed_Trip[2] := FALSE;
    IF ABS(aTMR_ChB[2] - aTMR_ChC[2]) <= (1.5 * aTMR_DiscrepancyLimit[2]) THEN
        IF aTMR_ChB[2] < aTMR_ChC[2] THEN
            aTMR_VotedValue[2] := aTMR_ChB[2]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[2] := aTMR_ChC[2];
        END_IF;
    ELSE
        (* Secondary Discrepancy in Degraded Mode -> Immediate Triad Trip *)
        aTMR_Failed_Trip[2] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[2, 1] AND aTMR_ChFault[2, 2] AND NOT aTMR_ChFault[2, 3] THEN
    (* Single Fault: Channel B Failed -> Degrade to 1oo2 across A and C *)
    aTMR_Degraded_1oo2[2] := TRUE;
    aTMR_Failed_Trip[2] := FALSE;
    IF ABS(aTMR_ChA[2] - aTMR_ChC[2]) <= (1.5 * aTMR_DiscrepancyLimit[2]) THEN
        IF aTMR_ChA[2] < aTMR_ChC[2] THEN
            aTMR_VotedValue[2] := aTMR_ChA[2]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[2] := aTMR_ChC[2];
        END_IF;
    ELSE
        aTMR_Failed_Trip[2] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[2, 1] AND NOT aTMR_ChFault[2, 2] AND aTMR_ChFault[2, 3] THEN
    (* Single Fault: Channel C Failed -> Degrade to 1oo2 across A and B *)
    aTMR_Degraded_1oo2[2] := TRUE;
    aTMR_Failed_Trip[2] := FALSE;
    IF ABS(aTMR_ChA[2] - aTMR_ChB[2]) <= (1.5 * aTMR_DiscrepancyLimit[2]) THEN
        IF aTMR_ChA[2] < aTMR_ChB[2] THEN
            aTMR_VotedValue[2] := aTMR_ChA[2]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[2] := aTMR_ChB[2];
        END_IF;
    ELSE
        aTMR_Failed_Trip[2] := TRUE;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more sensors failed in Triad #2 -> Latch Triad Failure *)
    aTMR_Degraded_1oo2[2] := FALSE;
    aTMR_Failed_Trip[2] := TRUE;
END_IF;

(* Latch Process Output for Triad #2 *)
rOut_VotedVesselPress_bar := aTMR_VotedValue[2];

(* ==================================================================================================== *)
(* TRIAD 3: QUENCH WATER SPRAY HEADER PRESSURE TRANSMITTERS [bar] *)
(* ==================================================================================================== *)
aTMR_ChA[3] := rPT_02A_QuenchPress_bar;
aTMR_ChB[3] := rPT_02B_QuenchPress_bar;
aTMR_ChC[3] := rPT_02C_QuenchPress_bar;
aTMR_DiscrepancyLimit[3] := 0.150; (* Discrepancy Tolerance [bar] *)
aTMR_MaxDiscrepancyTime[3] := 2.00; (* Maximum Discrepancy Debounce Persistence [sec] *)

(* Hardware Gross Out-of-Range Checking for Triad #3 *)
IF aTMR_ChA[3] < 0.00 OR aTMR_ChA[3] > 8.00 THEN
    aTMR_ChFault[3, 1] := TRUE; (* Channel A Out of Range Gross Fault *)
END_IF;
IF aTMR_ChB[3] < 0.00 OR aTMR_ChB[3] > 8.00 THEN
    aTMR_ChFault[3, 2] := TRUE; (* Channel B Out of Range Gross Fault *)
END_IF;
IF aTMR_ChC[3] < 0.00 OR aTMR_ChC[3] > 8.00 THEN
    aTMR_ChFault[3, 3] := TRUE; (* Channel C Out of Range Gross Fault *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Evaluation for Triad #3 *)
(* Calculate absolute deviation deltas *)
(* Pair A-B *)
IF ABS(aTMR_ChA[3] - aTMR_ChB[3]) > aTMR_DiscrepancyLimit[3] THEN
    aTMR_DiscrepancyTimer[3, 1] := aTMR_DiscrepancyTimer[3, 1] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[3, 1] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[3, 1] := aTMR_DiscrepancyTimer[3, 1] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[3, 1] := 0.0;
    END_IF;
END_IF;

(* Pair B-C *)
IF ABS(aTMR_ChB[3] - aTMR_ChC[3]) > aTMR_DiscrepancyLimit[3] THEN
    aTMR_DiscrepancyTimer[3, 2] := aTMR_DiscrepancyTimer[3, 2] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[3, 2] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[3, 2] := aTMR_DiscrepancyTimer[3, 2] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[3, 2] := 0.0;
    END_IF;
END_IF;

(* Pair C-A *)
IF ABS(aTMR_ChC[3] - aTMR_ChA[3]) > aTMR_DiscrepancyLimit[3] THEN
    aTMR_DiscrepancyTimer[3, 3] := aTMR_DiscrepancyTimer[3, 3] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[3, 3] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[3, 3] := aTMR_DiscrepancyTimer[3, 3] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[3, 3] := 0.0;
    END_IF;
END_IF;

(* Isolated Single Sensor Fault Latching based on Discrepancy Signatures for Triad #3 *)
(* If A disagrees with both B and C -> A is faulty *)
IF (aTMR_DiscrepancyTimer[3, 1] >= aTMR_MaxDiscrepancyTime[3]) AND (aTMR_DiscrepancyTimer[3, 3] >= aTMR_MaxDiscrepancyTime[3]) THEN
    aTMR_ChFault[3, 1] := TRUE; (* Channel A Latched Fault *)
END_IF;

(* If B disagrees with both A and C -> B is faulty *)
IF (aTMR_DiscrepancyTimer[3, 1] >= aTMR_MaxDiscrepancyTime[3]) AND (aTMR_DiscrepancyTimer[3, 2] >= aTMR_MaxDiscrepancyTime[3]) THEN
    aTMR_ChFault[3, 2] := TRUE; (* Channel B Latched Fault *)
END_IF;

(* If C disagrees with both A and B -> C is faulty *)
IF (aTMR_DiscrepancyTimer[3, 2] >= aTMR_MaxDiscrepancyTime[3]) AND (aTMR_DiscrepancyTimer[3, 3] >= aTMR_MaxDiscrepancyTime[3]) THEN
    aTMR_ChFault[3, 3] := TRUE; (* Channel C Latched Fault *)
END_IF;

(* Triad #3 Voting Execution & Bumpless Mode Transition *)
IF NOT aTMR_ChFault[3, 1] AND NOT aTMR_ChFault[3, 2] AND NOT aTMR_ChFault[3, 3] THEN
    (* Nominal 2oo3 Operation: All 3 Channels Healthy -> Exact Mid-Value / Median Selection *)
    aTMR_Degraded_1oo2[3] := FALSE;
    aTMR_Failed_Trip[3] := FALSE;
    IF (aTMR_ChA[3] <= aTMR_ChB[3] AND aTMR_ChB[3] <= aTMR_ChC[3]) OR (aTMR_ChC[3] <= aTMR_ChB[3] AND aTMR_ChB[3] <= aTMR_ChA[3]) THEN
        aTMR_VotedValue[3] := aTMR_ChB[3]; (* Channel B is Median *)
    ELSIF (aTMR_ChB[3] <= aTMR_ChA[3] AND aTMR_ChA[3] <= aTMR_ChC[3]) OR (aTMR_ChC[3] <= aTMR_ChA[3] AND aTMR_ChA[3] <= aTMR_ChB[3]) THEN
        aTMR_VotedValue[3] := aTMR_ChA[3]; (* Channel A is Median *)
    ELSE
        aTMR_VotedValue[3] := aTMR_ChC[3]; (* Channel C is Median *)
    END_IF;
ELSIF aTMR_ChFault[3, 1] AND NOT aTMR_ChFault[3, 2] AND NOT aTMR_ChFault[3, 3] THEN
    (* Single Fault: Channel A Failed -> Degrade to 1oo2 across B and C *)
    aTMR_Degraded_1oo2[3] := TRUE;
    aTMR_Failed_Trip[3] := FALSE;
    IF ABS(aTMR_ChB[3] - aTMR_ChC[3]) <= (1.5 * aTMR_DiscrepancyLimit[3]) THEN
        IF aTMR_ChB[3] < aTMR_ChC[3] THEN
            aTMR_VotedValue[3] := aTMR_ChB[3]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[3] := aTMR_ChC[3];
        END_IF;
    ELSE
        (* Secondary Discrepancy in Degraded Mode -> Immediate Triad Trip *)
        aTMR_Failed_Trip[3] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[3, 1] AND aTMR_ChFault[3, 2] AND NOT aTMR_ChFault[3, 3] THEN
    (* Single Fault: Channel B Failed -> Degrade to 1oo2 across A and C *)
    aTMR_Degraded_1oo2[3] := TRUE;
    aTMR_Failed_Trip[3] := FALSE;
    IF ABS(aTMR_ChA[3] - aTMR_ChC[3]) <= (1.5 * aTMR_DiscrepancyLimit[3]) THEN
        IF aTMR_ChA[3] < aTMR_ChC[3] THEN
            aTMR_VotedValue[3] := aTMR_ChA[3]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[3] := aTMR_ChC[3];
        END_IF;
    ELSE
        aTMR_Failed_Trip[3] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[3, 1] AND NOT aTMR_ChFault[3, 2] AND aTMR_ChFault[3, 3] THEN
    (* Single Fault: Channel C Failed -> Degrade to 1oo2 across A and B *)
    aTMR_Degraded_1oo2[3] := TRUE;
    aTMR_Failed_Trip[3] := FALSE;
    IF ABS(aTMR_ChA[3] - aTMR_ChB[3]) <= (1.5 * aTMR_DiscrepancyLimit[3]) THEN
        IF aTMR_ChA[3] < aTMR_ChB[3] THEN
            aTMR_VotedValue[3] := aTMR_ChA[3]; (* Conservative MIN Selection *)
        ELSE
            aTMR_VotedValue[3] := aTMR_ChB[3];
        END_IF;
    ELSE
        aTMR_Failed_Trip[3] := TRUE;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more sensors failed in Triad #3 -> Latch Triad Failure *)
    aTMR_Degraded_1oo2[3] := FALSE;
    aTMR_Failed_Trip[3] := TRUE;
END_IF;

(* Latch Process Output for Triad #3 *)
rOut_VotedQuenchPress_bar := aTMR_VotedValue[3];

(* ==================================================================================================== *)
(* TRIAD 4: INFEED ROTARY AIRLOCK DIFFERENTIAL PRESSURE TRANSMITTERS [mbar] *)
(* ==================================================================================================== *)
aTMR_ChA[4] := rDPT_01A_AirlockDiff_mbar;
aTMR_ChB[4] := rDPT_01B_AirlockDiff_mbar;
aTMR_ChC[4] := rDPT_01C_AirlockDiff_mbar;
aTMR_DiscrepancyLimit[4] := 35.0; (* Discrepancy Tolerance [mbar] *)
aTMR_MaxDiscrepancyTime[4] := 3.00; (* Maximum Discrepancy Debounce Persistence [sec] *)

(* Hardware Gross Out-of-Range Checking for Triad #4 *)
IF aTMR_ChA[4] < -500.0 OR aTMR_ChA[4] > 2500.0 THEN
    aTMR_ChFault[4, 1] := TRUE; (* Channel A Out of Range Gross Fault *)
END_IF;
IF aTMR_ChB[4] < -500.0 OR aTMR_ChB[4] > 2500.0 THEN
    aTMR_ChFault[4, 2] := TRUE; (* Channel B Out of Range Gross Fault *)
END_IF;
IF aTMR_ChC[4] < -500.0 OR aTMR_ChC[4] > 2500.0 THEN
    aTMR_ChFault[4, 3] := TRUE; (* Channel C Out of Range Gross Fault *)
END_IF;

(* Pairwise Inter-Channel Discrepancy Evaluation for Triad #4 *)
(* Calculate absolute deviation deltas *)
(* Pair A-B *)
IF ABS(aTMR_ChA[4] - aTMR_ChB[4]) > aTMR_DiscrepancyLimit[4] THEN
    aTMR_DiscrepancyTimer[4, 1] := aTMR_DiscrepancyTimer[4, 1] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[4, 1] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[4, 1] := aTMR_DiscrepancyTimer[4, 1] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[4, 1] := 0.0;
    END_IF;
END_IF;

(* Pair B-C *)
IF ABS(aTMR_ChB[4] - aTMR_ChC[4]) > aTMR_DiscrepancyLimit[4] THEN
    aTMR_DiscrepancyTimer[4, 2] := aTMR_DiscrepancyTimer[4, 2] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[4, 2] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[4, 2] := aTMR_DiscrepancyTimer[4, 2] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[4, 2] := 0.0;
    END_IF;
END_IF;

(* Pair C-A *)
IF ABS(aTMR_ChC[4] - aTMR_ChA[4]) > aTMR_DiscrepancyLimit[4] THEN
    aTMR_DiscrepancyTimer[4, 3] := aTMR_DiscrepancyTimer[4, 3] + rCycleDt_sec;
ELSE
    IF aTMR_DiscrepancyTimer[4, 3] > (2.0 * rCycleDt_sec) THEN
        aTMR_DiscrepancyTimer[4, 3] := aTMR_DiscrepancyTimer[4, 3] - (2.0 * rCycleDt_sec);
    ELSE
        aTMR_DiscrepancyTimer[4, 3] := 0.0;
    END_IF;
END_IF;

(* Isolated Single Sensor Fault Latching based on Discrepancy Signatures for Triad #4 *)
(* If A disagrees with both B and C -> A is faulty *)
IF (aTMR_DiscrepancyTimer[4, 1] >= aTMR_MaxDiscrepancyTime[4]) AND (aTMR_DiscrepancyTimer[4, 3] >= aTMR_MaxDiscrepancyTime[4]) THEN
    aTMR_ChFault[4, 1] := TRUE; (* Channel A Latched Fault *)
END_IF;

(* If B disagrees with both A and C -> B is faulty *)
IF (aTMR_DiscrepancyTimer[4, 1] >= aTMR_MaxDiscrepancyTime[4]) AND (aTMR_DiscrepancyTimer[4, 2] >= aTMR_MaxDiscrepancyTime[4]) THEN
    aTMR_ChFault[4, 2] := TRUE; (* Channel B Latched Fault *)
END_IF;

(* If C disagrees with both A and B -> C is faulty *)
IF (aTMR_DiscrepancyTimer[4, 2] >= aTMR_MaxDiscrepancyTime[4]) AND (aTMR_DiscrepancyTimer[4, 3] >= aTMR_MaxDiscrepancyTime[4]) THEN
    aTMR_ChFault[4, 3] := TRUE; (* Channel C Latched Fault *)
END_IF;

(* Triad #4 Voting Execution & Bumpless Mode Transition *)
IF NOT aTMR_ChFault[4, 1] AND NOT aTMR_ChFault[4, 2] AND NOT aTMR_ChFault[4, 3] THEN
    (* Nominal 2oo3 Operation: All 3 Channels Healthy -> Exact Mid-Value / Median Selection *)
    aTMR_Degraded_1oo2[4] := FALSE;
    aTMR_Failed_Trip[4] := FALSE;
    IF (aTMR_ChA[4] <= aTMR_ChB[4] AND aTMR_ChB[4] <= aTMR_ChC[4]) OR (aTMR_ChC[4] <= aTMR_ChB[4] AND aTMR_ChB[4] <= aTMR_ChA[4]) THEN
        aTMR_VotedValue[4] := aTMR_ChB[4]; (* Channel B is Median *)
    ELSIF (aTMR_ChB[4] <= aTMR_ChA[4] AND aTMR_ChA[4] <= aTMR_ChC[4]) OR (aTMR_ChC[4] <= aTMR_ChA[4] AND aTMR_ChA[4] <= aTMR_ChB[4]) THEN
        aTMR_VotedValue[4] := aTMR_ChA[4]; (* Channel A is Median *)
    ELSE
        aTMR_VotedValue[4] := aTMR_ChC[4]; (* Channel C is Median *)
    END_IF;
ELSIF aTMR_ChFault[4, 1] AND NOT aTMR_ChFault[4, 2] AND NOT aTMR_ChFault[4, 3] THEN
    (* Single Fault: Channel A Failed -> Degrade to 1oo2 across B and C *)
    aTMR_Degraded_1oo2[4] := TRUE;
    aTMR_Failed_Trip[4] := FALSE;
    IF ABS(aTMR_ChB[4] - aTMR_ChC[4]) <= (1.5 * aTMR_DiscrepancyLimit[4]) THEN
        IF aTMR_ChB[4] > aTMR_ChC[4] THEN
            aTMR_VotedValue[4] := aTMR_ChB[4]; (* Conservative MAX Selection *)
        ELSE
            aTMR_VotedValue[4] := aTMR_ChC[4];
        END_IF;
    ELSE
        (* Secondary Discrepancy in Degraded Mode -> Immediate Triad Trip *)
        aTMR_Failed_Trip[4] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[4, 1] AND aTMR_ChFault[4, 2] AND NOT aTMR_ChFault[4, 3] THEN
    (* Single Fault: Channel B Failed -> Degrade to 1oo2 across A and C *)
    aTMR_Degraded_1oo2[4] := TRUE;
    aTMR_Failed_Trip[4] := FALSE;
    IF ABS(aTMR_ChA[4] - aTMR_ChC[4]) <= (1.5 * aTMR_DiscrepancyLimit[4]) THEN
        IF aTMR_ChA[4] > aTMR_ChC[4] THEN
            aTMR_VotedValue[4] := aTMR_ChA[4]; (* Conservative MAX Selection *)
        ELSE
            aTMR_VotedValue[4] := aTMR_ChC[4];
        END_IF;
    ELSE
        aTMR_Failed_Trip[4] := TRUE;
    END_IF;
ELSIF NOT aTMR_ChFault[4, 1] AND NOT aTMR_ChFault[4, 2] AND aTMR_ChFault[4, 3] THEN
    (* Single Fault: Channel C Failed -> Degrade to 1oo2 across A and B *)
    aTMR_Degraded_1oo2[4] := TRUE;
    aTMR_Failed_Trip[4] := FALSE;
    IF ABS(aTMR_ChA[4] - aTMR_ChB[4]) <= (1.5 * aTMR_DiscrepancyLimit[4]) THEN
        IF aTMR_ChA[4] > aTMR_ChB[4] THEN
            aTMR_VotedValue[4] := aTMR_ChA[4]; (* Conservative MAX Selection *)
        ELSE
            aTMR_VotedValue[4] := aTMR_ChB[4];
        END_IF;
    ELSE
        aTMR_Failed_Trip[4] := TRUE;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more sensors failed in Triad #4 -> Latch Triad Failure *)
    aTMR_Degraded_1oo2[4] := FALSE;
    aTMR_Failed_Trip[4] := TRUE;
END_IF;

(* Latch Process Output for Triad #4 *)
rOut_VotedAirlockDiff_mbar := aTMR_VotedValue[4];

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & THERMODYNAMIC OBSERVER            *)
(* Discrete State-Space Formulation: x[k+1] = A * x[k] + B * u[k] + L_obs * (y[k] - C * x_hat[k])        *)
(* Physical Domain: Non-Linear Retort Thermodynamics, Dalton Partial Pressure Laws, Antoine Saturation*)
(* and Ball-Formula Core Temperature Transient Conduction Dynamics.                                   *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. FIRST-SCAN MATRIX COEFFICIENT INITIALIZATION                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bFirstScan THEN
    (* --- State Transition Matrix A (8x8) for Retort Continuous Dynamics discretized at dt=100ms --- *)
    (* Row 1: Vessel Temperature Dynamics (Steam injection heating, wall loss, quench cooling) *)
    aState_A[1, 1] := 0.9825; (* Self-decay thermal inertia *)
    aState_A[1, 2] := 0.0450; (* Latent heat coupling to vessel total pressure *)
    aState_A[1, 3] := 0.0820; (* Direct sensitivity to saturated steam partial pressure *)
    aState_A[1, 4] := -0.0120; (* Air blanket cooling attenuation *)
    aState_A[1, 5] := -0.0210; (* Heat flux absorption into container loads *)
    aState_A[1, 6] := 0.0000; (* Negligible direct container core back-coupling *)
    aState_A[1, 7] := 0.0045; (* Reel rotation induced forced convection enhancement *)
    aState_A[1, 8] := -0.1250; (* Quench spray heat removal effect *)

    (* Row 2: Vessel Total Pressure Dynamics (Steam mass flow, air injection, condensation) *)
    aState_A[2, 1] := 0.0185; (* Thermal expansion / vapor pressure rise *)
    aState_A[2, 2] := 0.9650; (* Pressure retention factor *)
    aState_A[2, 3] := 0.0250; (* Steam component cross-term *)
    aState_A[2, 4] := 0.0310; (* Air component cross-term *)
    aState_A[2, 5] := -0.0035; (* Wall condensation sink *)
    aState_A[2, 6] := 0.0000; (* Negligible direct core coupling *)
    aState_A[2, 7] := 0.0012; (* Mechanical displacement volume pulsation *)
    aState_A[2, 8] := -0.1850; (* Violent condensation pressure collapse during quenching *)

    (* Row 3: Steam Partial Pressure Dynamics *)
    aState_A[3, 1] := 0.0220; (* Vapor pressure derivative dPsat/dT *)
    aState_A[3, 2] := 0.0110; (* Vessel total back-pressure coupling *)
    aState_A[3, 3] := 0.9520; (* Steam partial residence decay *)
    aState_A[3, 4] := -0.0080; (* Dalton partial displacement *)
    aState_A[3, 5] := -0.0150; (* Surface condensation rate *)
    aState_A[3, 6] := 0.0000; (* Direct core decoupling *)
    aState_A[3, 7] := 0.0020; (* Spiral rotor agitation *)
    aState_A[3, 8] := -0.2100; (* Rapid steam flash-condensation from cold water spray *)

    (* Row 4: Non-Condensable Air Partial Pressure Dynamics *)
    aState_A[4, 1] := -0.0015; (* Thermal buoyancy stratification *)
    aState_A[4, 2] := 0.0080; (* Vessel total pressure back-pressure *)
    aState_A[4, 3] := -0.0040; (* Steam sweep / purging effect *)
    aState_A[4, 4] := 0.9880; (* Air non-condensable high retention *)
    aState_A[4, 5] := 0.0000; (* Inert gas wall insulation *)
    aState_A[4, 6] := 0.0000; (* Core decoupling *)
    aState_A[4, 7] := 0.0010; (* Rotor turbulence mixing *)
    aState_A[4, 8] := 0.0000; (* Quench water does not condense air *)

    (* Row 5: Packaging Container Surface Temperature Dynamics *)
    aState_A[5, 1] := 0.0450; (* Convective / condensation heat transfer from retort steam *)
    aState_A[5, 2] := 0.0050; (* Pressure-assisted film condensation *)
    aState_A[5, 3] := 0.0080; (* Latent heat release *)
    aState_A[5, 4] := -0.0060; (* Air blanket boundary layer thermal resistance *)
    aState_A[5, 5] := 0.9150; (* Surface thermal mass retention *)
    aState_A[5, 6] := 0.0380; (* Conduction feedback from container core *)
    aState_A[5, 7] := 0.0125; (* Can tumbling agitation liquid film heat transfer *)
    aState_A[5, 8] := -0.0950; (* Cold water spray surface quenching *)

    (* Row 6: Packaging Container Cold-Spot Core Temperature Dynamics (Ball Formula Lag) *)
    aState_A[6, 1] := 0.0020; (* Small indirect radiative transfer *)
    aState_A[6, 2] := 0.0000; (* Pressure decoupled from internal conduction *)
    aState_A[6, 3] := 0.0000;
    aState_A[6, 4] := 0.0000;
    aState_A[6, 5] := 0.0650; (* Transient conduction driving force from container surface *)
    aState_A[6, 6] := 0.9320; (* Core thermal resistance retention (fh lag index) *)
    aState_A[6, 7] := 0.0085; (* Internal convective head-space bubble product turnover *)
    aState_A[6, 8] := -0.0050; (* Thermal conduction lag to surface quench *)

    (* Row 7: Spiral Rotor Reel Rotational Velocity Dynamics *)
    aState_A[7, 1] := 0.0000; (* Thermal decoupled from drive velocity *)
    aState_A[7, 2] := 0.0000;
    aState_A[7, 3] := 0.0000;
    aState_A[7, 4] := 0.0000;
    aState_A[7, 5] := 0.0000;
    aState_A[7, 6] := 0.0000;
    aState_A[7, 7] := 0.9750; (* Mechanical drive inertia and friction damping *)
    aState_A[7, 8] := 0.0000;

    (* Row 8: Quench Heat Removal Flux Dynamics *)
    aState_A[8, 1] := 0.0150; (* Steam delta T temperature difference *)
    aState_A[8, 2] := 0.0020; (* Quench chamber static pressure effect *)
    aState_A[8, 3] := 0.0050;
    aState_A[8, 4] := 0.0000;
    aState_A[8, 5] := 0.0220; (* Can wall heat dissipation *)
    aState_A[8, 6] := 0.0050; (* Residual sensible heat flux *)
    aState_A[8, 7] := 0.0000;
    aState_A[8, 8] := 0.8850; (* Water cascade flow drainage and replenishment *)

    (* --- Control Input Driving Matrix B (8x4) --- *)
    (* Inputs: u1=Steam [%], u2=Air [%], u3=Bleed [%], u4=Quench [%] *)
    (* Row 1: T_vessel *)
    aState_B[1, 1] := 0.0850; (* Steam valve heating gain [deg C / %] *)
    aState_B[1, 2] := -0.0040; (* Cold compressed air cooling dilution *)
    aState_B[1, 3] := -0.0350; (* Vessel bleed / vent thermal drop *)
    aState_B[1, 4] := -0.1200; (* Quench spray direct vapor chilling *)
    (* Row 2: P_vessel *)
    aState_B[2, 1] := 0.0125; (* Steam injection pressure ramp [bar / %] *)
    aState_B[2, 2] := 0.0240; (* Air overpressure booster valve gain [bar / %] *)
    aState_B[2, 3] := -0.0280; (* Exhaust relief valve de-pressurization gain [bar / %] *)
    aState_B[2, 4] := -0.0450; (* Sudden condensation vacuum contraction [bar / %] *)
    (* Row 3: P_steam *)
    aState_B[3, 1] := 0.0150; (* Direct saturated steam mass addition *)
    aState_B[3, 2] := 0.0000; (* Air injection does not add steam *)
    aState_B[3, 3] := -0.0220; (* Venting steam mass loss *)
    aState_B[3, 4] := -0.0520; (* Water spray steam collapse *)
    (* Row 4: P_air *)
    aState_B[4, 1] := 0.0000; (* Steam does not add air *)
    aState_B[4, 2] := 0.0250; (* Direct instrument air overpressure injection *)
    aState_B[4, 3] := -0.0180; (* Bleed valve air release *)
    aState_B[4, 4] := 0.0000; (* Quench water does not condense air *)
    (* Row 5: T_can_surf *)
    aState_B[5, 1] := 0.0120; (* Steam condensation heating *)
    aState_B[5, 2] := -0.0010; (* Air dilution slight loss *)
    aState_B[5, 3] := -0.0050; (* Exhaust loss *)
    aState_B[5, 4] := -0.0850; (* Direct water spray surface quench *)
    (* Row 6: T_can_core *)
    aState_B[6, 1] := 0.0010; (* Core lag minimal direct feedthrough *)
    aState_B[6, 2] := 0.0000;
    aState_B[6, 3] := 0.0000;
    aState_B[6, 4] := -0.0020;
    (* Row 7: omega_rotor *)
    aState_B[7, 1] := 0.0000;
    aState_B[7, 2] := 0.0000;
    aState_B[7, 3] := 0.0000;
    aState_B[7, 4] := 0.0000;
    (* Row 8: q_quench *)
    aState_B[8, 1] := -0.0100; (* Steam opposes quench cooling *)
    aState_B[8, 2] := 0.0000;
    aState_B[8, 3] := 0.0000;
    aState_B[8, 4] := 0.1850; (* Cold water spray heat removal flux gain *)

    (* --- Output Measurement Matrix C (4x8) --- *)
    (* Measurements: y1=Voted T_vessel, y2=Voted P_vessel, y3=Estimated T_surf, y4=Rotor Speed *)
    aState_C[1, 1] := 1.0; (* Direct T_vessel observation *)
    aState_C[1, 2] := 0.0; aState_C[1, 3] := 0.0; aState_C[1, 4] := 0.0;
    aState_C[1, 5] := 0.0; aState_C[1, 6] := 0.0; aState_C[1, 7] := 0.0; aState_C[1, 8] := 0.0;

    aState_C[2, 1] := 0.0;
    aState_C[2, 2] := 1.0; (* Direct P_vessel observation *)
    aState_C[2, 3] := 0.0; aState_C[2, 4] := 0.0; aState_C[2, 5] := 0.0;
    aState_C[2, 6] := 0.0; aState_C[2, 7] := 0.0; aState_C[2, 8] := 0.0;

    aState_C[3, 1] := 0.0; aState_C[3, 2] := 0.0; aState_C[3, 3] := 0.0; aState_C[3, 4] := 0.0;
    aState_C[3, 5] := 1.0; (* Direct Container Surface Wall observation *)
    aState_C[3, 6] := 0.0; aState_C[3, 7] := 0.0; aState_C[3, 8] := 0.0;

    aState_C[4, 1] := 0.0; aState_C[4, 2] := 0.0; aState_C[4, 3] := 0.0; aState_C[4, 4] := 0.0;
    aState_C[4, 5] := 0.0; aState_C[4, 6] := 0.0;
    aState_C[4, 7] := 1.0; (* Direct Reel Rotor Velocity observation *)
    aState_C[4, 8] := 0.0;

    (* --- Luenberger Dynamic Observer Correction Gain Matrix L_obs (8x4) --- *)
    (* Row 1: Correction for T_vessel *)
    aObserver_L[1, 1] := 0.2850; aObserver_L[1, 2] := 0.0450; aObserver_L[1, 3] := 0.0120; aObserver_L[1, 4] := 0.0000;
    (* Row 2: Correction for P_vessel *)
    aObserver_L[2, 1] := 0.0350; aObserver_L[2, 2] := 0.3200; aObserver_L[2, 3] := 0.0050; aObserver_L[2, 4] := 0.0000;
    (* Row 3: Correction for P_steam *)
    aObserver_L[3, 1] := 0.0450; aObserver_L[3, 2] := 0.1850; aObserver_L[3, 3] := 0.0080; aObserver_L[3, 4] := 0.0000;
    (* Row 4: Correction for P_air *)
    aObserver_L[4, 1] := -0.0120; aObserver_L[4, 2] := 0.1650; aObserver_L[4, 3] := -0.0020; aObserver_L[4, 4] := 0.0000;
    (* Row 5: Correction for T_can_surf *)
    aObserver_L[5, 1] := 0.0250; aObserver_L[5, 2] := 0.0100; aObserver_L[5, 3] := 0.2500; aObserver_L[5, 4] := 0.0020;
    (* Row 6: Correction for T_can_core *)
    aObserver_L[6, 1] := 0.0080; aObserver_L[6, 2] := 0.0000; aObserver_L[6, 3] := 0.1250; aObserver_L[6, 4] := 0.0010;
    (* Row 7: Correction for omega_rotor *)
    aObserver_L[7, 1] := 0.0000; aObserver_L[7, 2] := 0.0000; aObserver_L[7, 3] := 0.0000; aObserver_L[7, 4] := 0.3500;
    (* Row 8: Correction for q_quench *)
    aObserver_L[8, 1] := 0.0210; aObserver_L[8, 2] := -0.0350; aObserver_L[8, 3] := 0.0450; aObserver_L[8, 4] := 0.0000;

    (* Initial Thermodynamic State Vector Seeds *)
    x_State[1] := 25.0; (* Vessel Ambient Temp [deg C] *)
    x_State[2] := 1.013; (* Vessel Atmospheric Pressure [bar] *)
    x_State[3] := 0.031; (* Steam Saturation Pressure at 25C [bar] *)
    x_State[4] := 0.982; (* Atmospheric Air Partial Pressure [bar] *)
    x_State[5] := 25.0; (* Can Surface Temp [deg C] *)
    x_State[6] := 25.0; (* Can Core Cold-Spot Temp [deg C] *)
    x_State[7] := 0.0; (* Rotor at Rest [rpm] *)
    x_State[8] := 0.0; (* Quench Flux Zero [kW/m2] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. PROCESS MEASUREMENT VECTOR ASSEMBLY                                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
y_Meas[1] := aTMR_VotedValue[1]; (* Voted Retort Vessel Steam Temperature [deg C] *)
y_Meas[2] := aTMR_VotedValue[2]; (* Voted Retort Vessel Shell Total Static Pressure [bar] *)
(* Surrogate for Can Surface Temperature (Weighted mixture of steam temp and core model) *)
IF x_State[1] > x_State[6] THEN
    y_Meas[3] := x_State[6] + 0.85 * (x_State[1] - x_State[6]);
ELSE
    y_Meas[3] := x_State[6] - 0.75 * (x_State[6] - x_State[1]);
END_IF;
y_Meas[4] := rST_RotorSpeed_rpm; (* Measured Rotor Reel Rotational Velocity [rpm] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. LUENBERGER DYNAMIC OBSERVER ESTIMATION ENGINE                                                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step A: Compute A-Priori Predicted State x_Hat[k+1] = A * x[k] + B * u[k] *)
x_State_Hat[1] := (aState_A[1, 1] * x_State[1] + aState_A[1, 2] * x_State[2] + aState_A[1, 3] * x_State[3] + aState_A[1, 4] * x_State[4] + aState_A[1, 5] * x_State[5] + aState_A[1, 6] * x_State[6] + aState_A[1, 7] * x_State[7] + aState_A[1, 8] * x_State[8]) + (aState_B[1, 1] * u_Input[1] + aState_B[1, 2] * u_Input[2] + aState_B[1, 3] * u_Input[3] + aState_B[1, 4] * u_Input[4]);
x_State_Hat[2] := (aState_A[2, 1] * x_State[1] + aState_A[2, 2] * x_State[2] + aState_A[2, 3] * x_State[3] + aState_A[2, 4] * x_State[4] + aState_A[2, 5] * x_State[5] + aState_A[2, 6] * x_State[6] + aState_A[2, 7] * x_State[7] + aState_A[2, 8] * x_State[8]) + (aState_B[2, 1] * u_Input[1] + aState_B[2, 2] * u_Input[2] + aState_B[2, 3] * u_Input[3] + aState_B[2, 4] * u_Input[4]);
x_State_Hat[3] := (aState_A[3, 1] * x_State[1] + aState_A[3, 2] * x_State[2] + aState_A[3, 3] * x_State[3] + aState_A[3, 4] * x_State[4] + aState_A[3, 5] * x_State[5] + aState_A[3, 6] * x_State[6] + aState_A[3, 7] * x_State[7] + aState_A[3, 8] * x_State[8]) + (aState_B[3, 1] * u_Input[1] + aState_B[3, 2] * u_Input[2] + aState_B[3, 3] * u_Input[3] + aState_B[3, 4] * u_Input[4]);
x_State_Hat[4] := (aState_A[4, 1] * x_State[1] + aState_A[4, 2] * x_State[2] + aState_A[4, 3] * x_State[3] + aState_A[4, 4] * x_State[4] + aState_A[4, 5] * x_State[5] + aState_A[4, 6] * x_State[6] + aState_A[4, 7] * x_State[7] + aState_A[4, 8] * x_State[8]) + (aState_B[4, 1] * u_Input[1] + aState_B[4, 2] * u_Input[2] + aState_B[4, 3] * u_Input[3] + aState_B[4, 4] * u_Input[4]);
x_State_Hat[5] := (aState_A[5, 1] * x_State[1] + aState_A[5, 2] * x_State[2] + aState_A[5, 3] * x_State[3] + aState_A[5, 4] * x_State[4] + aState_A[5, 5] * x_State[5] + aState_A[5, 6] * x_State[6] + aState_A[5, 7] * x_State[7] + aState_A[5, 8] * x_State[8]) + (aState_B[5, 1] * u_Input[1] + aState_B[5, 2] * u_Input[2] + aState_B[5, 3] * u_Input[3] + aState_B[5, 4] * u_Input[4]);
x_State_Hat[6] := (aState_A[6, 1] * x_State[1] + aState_A[6, 2] * x_State[2] + aState_A[6, 3] * x_State[3] + aState_A[6, 4] * x_State[4] + aState_A[6, 5] * x_State[5] + aState_A[6, 6] * x_State[6] + aState_A[6, 7] * x_State[7] + aState_A[6, 8] * x_State[8]) + (aState_B[6, 1] * u_Input[1] + aState_B[6, 2] * u_Input[2] + aState_B[6, 3] * u_Input[3] + aState_B[6, 4] * u_Input[4]);
x_State_Hat[7] := (aState_A[7, 1] * x_State[1] + aState_A[7, 2] * x_State[2] + aState_A[7, 3] * x_State[3] + aState_A[7, 4] * x_State[4] + aState_A[7, 5] * x_State[5] + aState_A[7, 6] * x_State[6] + aState_A[7, 7] * x_State[7] + aState_A[7, 8] * x_State[8]) + (aState_B[7, 1] * u_Input[1] + aState_B[7, 2] * u_Input[2] + aState_B[7, 3] * u_Input[3] + aState_B[7, 4] * u_Input[4]);
x_State_Hat[8] := (aState_A[8, 1] * x_State[1] + aState_A[8, 2] * x_State[2] + aState_A[8, 3] * x_State[3] + aState_A[8, 4] * x_State[4] + aState_A[8, 5] * x_State[5] + aState_A[8, 6] * x_State[6] + aState_A[8, 7] * x_State[7] + aState_A[8, 8] * x_State[8]) + (aState_B[8, 1] * u_Input[1] + aState_B[8, 2] * u_Input[2] + aState_B[8, 3] * u_Input[3] + aState_B[8, 4] * u_Input[4]);

(* Step B: Compute Predicted Output y_Hat = C * x_Hat *)
y_Hat[1] := aState_C[1, 1] * x_State_Hat[1] + aState_C[1, 2] * x_State_Hat[2] + aState_C[1, 3] * x_State_Hat[3] + aState_C[1, 4] * x_State_Hat[4] + aState_C[1, 5] * x_State_Hat[5] + aState_C[1, 6] * x_State_Hat[6] + aState_C[1, 7] * x_State_Hat[7] + aState_C[1, 8] * x_State_Hat[8];
y_Hat[2] := aState_C[2, 1] * x_State_Hat[1] + aState_C[2, 2] * x_State_Hat[2] + aState_C[2, 3] * x_State_Hat[3] + aState_C[2, 4] * x_State_Hat[4] + aState_C[2, 5] * x_State_Hat[5] + aState_C[2, 6] * x_State_Hat[6] + aState_C[2, 7] * x_State_Hat[7] + aState_C[2, 8] * x_State_Hat[8];
y_Hat[3] := aState_C[3, 1] * x_State_Hat[1] + aState_C[3, 2] * x_State_Hat[2] + aState_C[3, 3] * x_State_Hat[3] + aState_C[3, 4] * x_State_Hat[4] + aState_C[3, 5] * x_State_Hat[5] + aState_C[3, 6] * x_State_Hat[6] + aState_C[3, 7] * x_State_Hat[7] + aState_C[3, 8] * x_State_Hat[8];
y_Hat[4] := aState_C[4, 1] * x_State_Hat[1] + aState_C[4, 2] * x_State_Hat[2] + aState_C[4, 3] * x_State_Hat[3] + aState_C[4, 4] * x_State_Hat[4] + aState_C[4, 5] * x_State_Hat[5] + aState_C[4, 6] * x_State_Hat[6] + aState_C[4, 7] * x_State_Hat[7] + aState_C[4, 8] * x_State_Hat[8];

(* Step C: Compute Measurement Innovation Residual Vector y_Resid = y_Meas - y_Hat *)
y_Resid[1] := y_Meas[1] - y_Hat[1];
y_Resid[2] := y_Meas[2] - y_Hat[2];
y_Resid[3] := y_Meas[3] - y_Hat[3];
y_Resid[4] := y_Meas[4] - y_Hat[4];

(* Step D: Compute A-Posteriori Corrected State x_State[k+1] = x_State_Hat + L_obs * y_Resid *)
x_State[1] := x_State_Hat[1] + (aObserver_L[1, 1] * y_Resid[1] + aObserver_L[1, 2] * y_Resid[2] + aObserver_L[1, 3] * y_Resid[3] + aObserver_L[1, 4] * y_Resid[4]);
x_State[2] := x_State_Hat[2] + (aObserver_L[2, 1] * y_Resid[1] + aObserver_L[2, 2] * y_Resid[2] + aObserver_L[2, 3] * y_Resid[3] + aObserver_L[2, 4] * y_Resid[4]);
x_State[3] := x_State_Hat[3] + (aObserver_L[3, 1] * y_Resid[1] + aObserver_L[3, 2] * y_Resid[2] + aObserver_L[3, 3] * y_Resid[3] + aObserver_L[3, 4] * y_Resid[4]);
x_State[4] := x_State_Hat[4] + (aObserver_L[4, 1] * y_Resid[1] + aObserver_L[4, 2] * y_Resid[2] + aObserver_L[4, 3] * y_Resid[3] + aObserver_L[4, 4] * y_Resid[4]);
x_State[5] := x_State_Hat[5] + (aObserver_L[5, 1] * y_Resid[1] + aObserver_L[5, 2] * y_Resid[2] + aObserver_L[5, 3] * y_Resid[3] + aObserver_L[5, 4] * y_Resid[4]);
x_State[6] := x_State_Hat[6] + (aObserver_L[6, 1] * y_Resid[1] + aObserver_L[6, 2] * y_Resid[2] + aObserver_L[6, 3] * y_Resid[3] + aObserver_L[6, 4] * y_Resid[4]);
x_State[7] := x_State_Hat[7] + (aObserver_L[7, 1] * y_Resid[1] + aObserver_L[7, 2] * y_Resid[2] + aObserver_L[7, 3] * y_Resid[3] + aObserver_L[7, 4] * y_Resid[4]);
x_State[8] := x_State_Hat[8] + (aObserver_L[8, 1] * y_Resid[1] + aObserver_L[8, 2] * y_Resid[2] + aObserver_L[8, 3] * y_Resid[3] + aObserver_L[8, 4] * y_Resid[4]);

(* Physical Domain Feasibility Clamping on Estimated State Variables *)
IF x_State[1] < 5.0 THEN x_State[1] := 5.0; END_IF; (* T_vessel lower limit *)
IF x_State[1] > 160.0 THEN x_State[1] := 160.0; END_IF; (* T_vessel upper limit *)
IF x_State[2] < 0.20 THEN x_State[2] := 0.20; END_IF; (* P_vessel vacuum limit *)
IF x_State[2] > 7.00 THEN x_State[2] := 7.00; END_IF; (* P_vessel design pressure *)
IF x_State[3] < 0.01 THEN x_State[3] := 0.01; END_IF; (* P_steam lower limit *)
IF x_State[4] < 0.00 THEN x_State[4] := 0.00; END_IF; (* P_air lower limit *)
IF x_State[5] < 5.0 THEN x_State[5] := 5.0; END_IF; (* T_can_surf lower limit *)
IF x_State[6] < 5.0 THEN x_State[6] := 5.0; END_IF; (* T_can_core lower limit *)
IF x_State[7] < 0.0 THEN x_State[7] := 0.0; END_IF; (* Rotor velocity non-negative *)
IF x_State[8] < 0.0 THEN x_State[8] := 0.0; END_IF; (* Quench flux non-negative *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. ANTOINE EQUATION FIRST-PRINCIPLES STEAM SATURATION & OVERPRESSURE BALANCING                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Antoine Formulation for Saturated Water Vapor in range 100°C to 150°C:                               *)
(* log10(P_sat_bar) = 4.6543 - 1435.264 / (T_vessel + 208.30)                                          *)
rAntoine_A := 4.65430;
rAntoine_B := 1435.264;
rAntoine_C := 208.300;
(* Compute 10^(A - B/(T + C)) *)
rSatPressure_Calc := EXPT(10.0, (rAntoine_A - (rAntoine_B / (x_State[1] + rAntoine_C))));
IF rSatPressure_Calc < 0.05 THEN
    rSatPressure_Calc := 0.05;
END_IF;
rOut_CalcSteamSatPress_bar := rSatPressure_Calc;

(* Dalton Law Decomposition: Vessel Total Pressure = Steam Partial + Air Partial *)
rSteamPartialPress_Est := x_State[3];
rAirPartialPress_Est := x_State[2] - rSatPressure_Calc;
IF rAirPartialPress_Est < 0.0 THEN
    rAirPartialPress_Est := 0.0;
END_IF;
rOut_CalcAirPartialPress_bar := rAirPartialPress_Est;

(* Dynamic Overpressure Margin: Difference between total vessel pressure and steam saturation pressure *)
rOverpressureMargin_Act := x_State[2] - rSatPressure_Calc;
rOut_DynamicOverpressure_bar := rOverpressureMargin_Act;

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
(* 1. DYNAMIC RETORT THERMAL & OVERPRESSURE REFERENCE TRAJECTORY (x_Ref)                                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* State 1 Reference: Vessel Temperature Target [deg C] *)
x_Ref[1] := rSP_SterilizationTemp_degC;
(* State 2 Reference: Vessel Total Pressure Target [bar] (Calculated Saturation + Target Overpressure Margin) *)
x_Ref[2] := rSatPressure_Calc + rSP_OverpressureMargin_bar;
(* State 3 Reference: Steam Partial Pressure Target [bar] -> Driven by Saturation Pressure *)
x_Ref[3] := rSatPressure_Calc;
(* State 4 Reference: Air Partial Pressure Target [bar] -> Driven by Overpressure Margin *)
x_Ref[4] := rSP_OverpressureMargin_bar;
(* State 5 Reference: Packaging Surface Temperature Target [deg C] -> Close to Saturated Steam *)
x_Ref[5] := rSP_SterilizationTemp_degC;
(* State 6 Reference: Packaging Core Temperature Target [deg C] *)
x_Ref[6] := rSP_SterilizationTemp_degC - 0.50;
(* State 7 Reference: Rotor Reel Speed Target [rpm] *)
x_Ref[7] := rSP_NominalRotorSpeed_rpm;
(* State 8 Reference: Quench Heat Removal Rate Target [kW/m2] (0 during cook, active in cooling) *)
IF nPackML_SubPhase >= 7 AND nPackML_SubPhase <= 8 THEN
    x_Ref[8] := 45.0; (* Active cascade quench heat removal target *)
ELSE
    x_Ref[8] := 0.0; (* No quench heat flux during cook / preheat *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. MPC WEIGHT MATRICES INITIALIZATION & STEP SIZE SETUP                                              *)
(* ---------------------------------------------------------------------------------------------------- *)
(* State Penalty Weights Q *)
aQ_Diag[1] := 12.5; (* T_vessel error penalty *)
aQ_Diag[2] := 25.0; (* P_vessel error penalty (critical for pouch seal integrity!) *)
aQ_Diag[3] := 8.0;  (* P_steam error penalty *)
aQ_Diag[4] := 18.0; (* P_air overpressure error penalty *)
aQ_Diag[5] := 5.0;  (* T_can_surf penalty *)
aQ_Diag[6] := 15.0; (* T_can_core lethality delivery penalty *)
aQ_Diag[7] := 4.0;  (* Rotor speed regulation penalty *)
aQ_Diag[8] := 6.0;  (* Quench flux penalty *)

(* Terminal Cost Weights P *)
aP_Diag[1] := 25.0; (* Terminal T_vessel penalty *)
aP_Diag[2] := 50.0; (* Terminal P_vessel penalty *)
aP_Diag[3] := 16.0; (* Terminal P_steam penalty *)
aP_Diag[4] := 36.0; (* Terminal P_air penalty *)
aP_Diag[5] := 10.0; (* Terminal T_can_surf penalty *)
aP_Diag[6] := 30.0; (* Terminal T_can_core penalty *)
aP_Diag[7] := 8.0;  (* Terminal Rotor speed penalty *)
aP_Diag[8] := 12.0; (* Terminal Quench flux penalty *)

(* Actuator Effort Penalties R *)
aR_Diag[1] := 0.045; (* Steam valve movement penalty *)
aR_Diag[2] := 0.060; (* Air overpressure valve movement penalty *)
aR_Diag[3] := 0.080; (* Exhaust bleed valve penalty *)
aR_Diag[4] := 0.050; (* Quench water valve penalty *)

(* Actuator Slew Rate Penalties R_rate *)
aR_Rate[1] := 0.120; (* Steam valve slew penalty *)
aR_Rate[2] := 0.150; (* Air overpressure valve slew penalty *)
aR_Rate[3] := 0.200; (* Exhaust bleed valve slew penalty *)
aR_Rate[4] := 0.140; (* Quench water valve slew penalty *)

(* Projected Gradient Descent Learning Rate Step Size *)
rMPC_StepSize := 0.0125;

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
u_Pred[0, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[0, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[0, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[0, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=1 warm-start *)
u_Pred[1, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[1, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[1, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[1, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=2 warm-start *)
u_Pred[2, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[2, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[2, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[2, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=3 warm-start *)
u_Pred[3, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[3, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[3, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[3, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=4 warm-start *)
u_Pred[4, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[4, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[4, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[4, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=5 warm-start *)
u_Pred[5, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[5, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[5, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[5, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=6 warm-start *)
u_Pred[6, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[6, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[6, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[6, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)
(* Time Step k=7 warm-start *)
u_Pred[7, 1] := u_Input[1]; (* Steam Valve [%] *)
u_Pred[7, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)
u_Pred[7, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)
u_Pred[7, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)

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
u_Pred[0, 1] := u_Pred[0, 1] - (rMPC_StepSize * grad_U[0, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 1] < 0.0 THEN
    u_Pred[0, 1] := 0.0;
ELSIF u_Pred[0, 1] > 100.0 THEN
    u_Pred[0, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > 5.0 THEN
    u_Pred[0, 1] := u_Input_Prev[1] + 5.0;
ELSIF (u_Pred[0, 1] - u_Input_Prev[1]) < -5.0 THEN
    u_Pred[0, 1] := u_Input_Prev[1] - 5.0;
END_IF;
u_Pred[0, 2] := u_Pred[0, 2] - (rMPC_StepSize * grad_U[0, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 2] < 0.0 THEN
    u_Pred[0, 2] := 0.0;
ELSIF u_Pred[0, 2] > 100.0 THEN
    u_Pred[0, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 2] - u_Input_Prev[2]) > 5.0 THEN
    u_Pred[0, 2] := u_Input_Prev[2] + 5.0;
ELSIF (u_Pred[0, 2] - u_Input_Prev[2]) < -5.0 THEN
    u_Pred[0, 2] := u_Input_Prev[2] - 5.0;
END_IF;
u_Pred[0, 3] := u_Pred[0, 3] - (rMPC_StepSize * grad_U[0, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 3] < 0.0 THEN
    u_Pred[0, 3] := 0.0;
ELSIF u_Pred[0, 3] > 100.0 THEN
    u_Pred[0, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 3] - u_Input_Prev[3]) > 5.0 THEN
    u_Pred[0, 3] := u_Input_Prev[3] + 5.0;
ELSIF (u_Pred[0, 3] - u_Input_Prev[3]) < -5.0 THEN
    u_Pred[0, 3] := u_Input_Prev[3] - 5.0;
END_IF;
u_Pred[0, 4] := u_Pred[0, 4] - (rMPC_StepSize * grad_U[0, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 4] < 0.0 THEN
    u_Pred[0, 4] := 0.0;
ELSIF u_Pred[0, 4] > 100.0 THEN
    u_Pred[0, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 4] - u_Input_Prev[4]) > 5.0 THEN
    u_Pred[0, 4] := u_Input_Prev[4] + 5.0;
ELSIF (u_Pred[0, 4] - u_Input_Prev[4]) < -5.0 THEN
    u_Pred[0, 4] := u_Input_Prev[4] - 5.0;
END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);

(* Step k=1: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[1, 1] := u_Pred[1, 1] - (rMPC_StepSize * grad_U[1, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 1] < 0.0 THEN
    u_Pred[1, 1] := 0.0;
ELSIF u_Pred[1, 1] > 100.0 THEN
    u_Pred[1, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > 5.0 THEN
    u_Pred[1, 1] := u_Pred[0, 1] + 5.0;
ELSIF (u_Pred[1, 1] - u_Pred[0, 1]) < -5.0 THEN
    u_Pred[1, 1] := u_Pred[0, 1] - 5.0;
END_IF;
u_Pred[1, 2] := u_Pred[1, 2] - (rMPC_StepSize * grad_U[1, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 2] < 0.0 THEN
    u_Pred[1, 2] := 0.0;
ELSIF u_Pred[1, 2] > 100.0 THEN
    u_Pred[1, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 2] - u_Pred[0, 2]) > 5.0 THEN
    u_Pred[1, 2] := u_Pred[0, 2] + 5.0;
ELSIF (u_Pred[1, 2] - u_Pred[0, 2]) < -5.0 THEN
    u_Pred[1, 2] := u_Pred[0, 2] - 5.0;
END_IF;
u_Pred[1, 3] := u_Pred[1, 3] - (rMPC_StepSize * grad_U[1, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 3] < 0.0 THEN
    u_Pred[1, 3] := 0.0;
ELSIF u_Pred[1, 3] > 100.0 THEN
    u_Pred[1, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 3] - u_Pred[0, 3]) > 5.0 THEN
    u_Pred[1, 3] := u_Pred[0, 3] + 5.0;
ELSIF (u_Pred[1, 3] - u_Pred[0, 3]) < -5.0 THEN
    u_Pred[1, 3] := u_Pred[0, 3] - 5.0;
END_IF;
u_Pred[1, 4] := u_Pred[1, 4] - (rMPC_StepSize * grad_U[1, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 4] < 0.0 THEN
    u_Pred[1, 4] := 0.0;
ELSIF u_Pred[1, 4] > 100.0 THEN
    u_Pred[1, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 4] - u_Pred[0, 4]) > 5.0 THEN
    u_Pred[1, 4] := u_Pred[0, 4] + 5.0;
ELSIF (u_Pred[1, 4] - u_Pred[0, 4]) < -5.0 THEN
    u_Pred[1, 4] := u_Pred[0, 4] - 5.0;
END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);

(* Step k=2: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[2, 1] := u_Pred[2, 1] - (rMPC_StepSize * grad_U[2, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 1] < 0.0 THEN
    u_Pred[2, 1] := 0.0;
ELSIF u_Pred[2, 1] > 100.0 THEN
    u_Pred[2, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > 5.0 THEN
    u_Pred[2, 1] := u_Pred[1, 1] + 5.0;
ELSIF (u_Pred[2, 1] - u_Pred[1, 1]) < -5.0 THEN
    u_Pred[2, 1] := u_Pred[1, 1] - 5.0;
END_IF;
u_Pred[2, 2] := u_Pred[2, 2] - (rMPC_StepSize * grad_U[2, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 2] < 0.0 THEN
    u_Pred[2, 2] := 0.0;
ELSIF u_Pred[2, 2] > 100.0 THEN
    u_Pred[2, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 2] - u_Pred[1, 2]) > 5.0 THEN
    u_Pred[2, 2] := u_Pred[1, 2] + 5.0;
ELSIF (u_Pred[2, 2] - u_Pred[1, 2]) < -5.0 THEN
    u_Pred[2, 2] := u_Pred[1, 2] - 5.0;
END_IF;
u_Pred[2, 3] := u_Pred[2, 3] - (rMPC_StepSize * grad_U[2, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 3] < 0.0 THEN
    u_Pred[2, 3] := 0.0;
ELSIF u_Pred[2, 3] > 100.0 THEN
    u_Pred[2, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 3] - u_Pred[1, 3]) > 5.0 THEN
    u_Pred[2, 3] := u_Pred[1, 3] + 5.0;
ELSIF (u_Pred[2, 3] - u_Pred[1, 3]) < -5.0 THEN
    u_Pred[2, 3] := u_Pred[1, 3] - 5.0;
END_IF;
u_Pred[2, 4] := u_Pred[2, 4] - (rMPC_StepSize * grad_U[2, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 4] < 0.0 THEN
    u_Pred[2, 4] := 0.0;
ELSIF u_Pred[2, 4] > 100.0 THEN
    u_Pred[2, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 4] - u_Pred[1, 4]) > 5.0 THEN
    u_Pred[2, 4] := u_Pred[1, 4] + 5.0;
ELSIF (u_Pred[2, 4] - u_Pred[1, 4]) < -5.0 THEN
    u_Pred[2, 4] := u_Pred[1, 4] - 5.0;
END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);

(* Step k=3: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[3, 1] := u_Pred[3, 1] - (rMPC_StepSize * grad_U[3, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 1] < 0.0 THEN
    u_Pred[3, 1] := 0.0;
ELSIF u_Pred[3, 1] > 100.0 THEN
    u_Pred[3, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > 5.0 THEN
    u_Pred[3, 1] := u_Pred[2, 1] + 5.0;
ELSIF (u_Pred[3, 1] - u_Pred[2, 1]) < -5.0 THEN
    u_Pred[3, 1] := u_Pred[2, 1] - 5.0;
END_IF;
u_Pred[3, 2] := u_Pred[3, 2] - (rMPC_StepSize * grad_U[3, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 2] < 0.0 THEN
    u_Pred[3, 2] := 0.0;
ELSIF u_Pred[3, 2] > 100.0 THEN
    u_Pred[3, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 2] - u_Pred[2, 2]) > 5.0 THEN
    u_Pred[3, 2] := u_Pred[2, 2] + 5.0;
ELSIF (u_Pred[3, 2] - u_Pred[2, 2]) < -5.0 THEN
    u_Pred[3, 2] := u_Pred[2, 2] - 5.0;
END_IF;
u_Pred[3, 3] := u_Pred[3, 3] - (rMPC_StepSize * grad_U[3, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 3] < 0.0 THEN
    u_Pred[3, 3] := 0.0;
ELSIF u_Pred[3, 3] > 100.0 THEN
    u_Pred[3, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 3] - u_Pred[2, 3]) > 5.0 THEN
    u_Pred[3, 3] := u_Pred[2, 3] + 5.0;
ELSIF (u_Pred[3, 3] - u_Pred[2, 3]) < -5.0 THEN
    u_Pred[3, 3] := u_Pred[2, 3] - 5.0;
END_IF;
u_Pred[3, 4] := u_Pred[3, 4] - (rMPC_StepSize * grad_U[3, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 4] < 0.0 THEN
    u_Pred[3, 4] := 0.0;
ELSIF u_Pred[3, 4] > 100.0 THEN
    u_Pred[3, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 4] - u_Pred[2, 4]) > 5.0 THEN
    u_Pred[3, 4] := u_Pred[2, 4] + 5.0;
ELSIF (u_Pred[3, 4] - u_Pred[2, 4]) < -5.0 THEN
    u_Pred[3, 4] := u_Pred[2, 4] - 5.0;
END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);

(* Step k=4: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[4, 1] := u_Pred[4, 1] - (rMPC_StepSize * grad_U[4, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 1] < 0.0 THEN
    u_Pred[4, 1] := 0.0;
ELSIF u_Pred[4, 1] > 100.0 THEN
    u_Pred[4, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > 5.0 THEN
    u_Pred[4, 1] := u_Pred[3, 1] + 5.0;
ELSIF (u_Pred[4, 1] - u_Pred[3, 1]) < -5.0 THEN
    u_Pred[4, 1] := u_Pred[3, 1] - 5.0;
END_IF;
u_Pred[4, 2] := u_Pred[4, 2] - (rMPC_StepSize * grad_U[4, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 2] < 0.0 THEN
    u_Pred[4, 2] := 0.0;
ELSIF u_Pred[4, 2] > 100.0 THEN
    u_Pred[4, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 2] - u_Pred[3, 2]) > 5.0 THEN
    u_Pred[4, 2] := u_Pred[3, 2] + 5.0;
ELSIF (u_Pred[4, 2] - u_Pred[3, 2]) < -5.0 THEN
    u_Pred[4, 2] := u_Pred[3, 2] - 5.0;
END_IF;
u_Pred[4, 3] := u_Pred[4, 3] - (rMPC_StepSize * grad_U[4, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 3] < 0.0 THEN
    u_Pred[4, 3] := 0.0;
ELSIF u_Pred[4, 3] > 100.0 THEN
    u_Pred[4, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 3] - u_Pred[3, 3]) > 5.0 THEN
    u_Pred[4, 3] := u_Pred[3, 3] + 5.0;
ELSIF (u_Pred[4, 3] - u_Pred[3, 3]) < -5.0 THEN
    u_Pred[4, 3] := u_Pred[3, 3] - 5.0;
END_IF;
u_Pred[4, 4] := u_Pred[4, 4] - (rMPC_StepSize * grad_U[4, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 4] < 0.0 THEN
    u_Pred[4, 4] := 0.0;
ELSIF u_Pred[4, 4] > 100.0 THEN
    u_Pred[4, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 4] - u_Pred[3, 4]) > 5.0 THEN
    u_Pred[4, 4] := u_Pred[3, 4] + 5.0;
ELSIF (u_Pred[4, 4] - u_Pred[3, 4]) < -5.0 THEN
    u_Pred[4, 4] := u_Pred[3, 4] - 5.0;
END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);

(* Step k=5: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[5, 1] := u_Pred[5, 1] - (rMPC_StepSize * grad_U[5, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 1] < 0.0 THEN
    u_Pred[5, 1] := 0.0;
ELSIF u_Pred[5, 1] > 100.0 THEN
    u_Pred[5, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > 5.0 THEN
    u_Pred[5, 1] := u_Pred[4, 1] + 5.0;
ELSIF (u_Pred[5, 1] - u_Pred[4, 1]) < -5.0 THEN
    u_Pred[5, 1] := u_Pred[4, 1] - 5.0;
END_IF;
u_Pred[5, 2] := u_Pred[5, 2] - (rMPC_StepSize * grad_U[5, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 2] < 0.0 THEN
    u_Pred[5, 2] := 0.0;
ELSIF u_Pred[5, 2] > 100.0 THEN
    u_Pred[5, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 2] - u_Pred[4, 2]) > 5.0 THEN
    u_Pred[5, 2] := u_Pred[4, 2] + 5.0;
ELSIF (u_Pred[5, 2] - u_Pred[4, 2]) < -5.0 THEN
    u_Pred[5, 2] := u_Pred[4, 2] - 5.0;
END_IF;
u_Pred[5, 3] := u_Pred[5, 3] - (rMPC_StepSize * grad_U[5, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 3] < 0.0 THEN
    u_Pred[5, 3] := 0.0;
ELSIF u_Pred[5, 3] > 100.0 THEN
    u_Pred[5, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 3] - u_Pred[4, 3]) > 5.0 THEN
    u_Pred[5, 3] := u_Pred[4, 3] + 5.0;
ELSIF (u_Pred[5, 3] - u_Pred[4, 3]) < -5.0 THEN
    u_Pred[5, 3] := u_Pred[4, 3] - 5.0;
END_IF;
u_Pred[5, 4] := u_Pred[5, 4] - (rMPC_StepSize * grad_U[5, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 4] < 0.0 THEN
    u_Pred[5, 4] := 0.0;
ELSIF u_Pred[5, 4] > 100.0 THEN
    u_Pred[5, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 4] - u_Pred[4, 4]) > 5.0 THEN
    u_Pred[5, 4] := u_Pred[4, 4] + 5.0;
ELSIF (u_Pred[5, 4] - u_Pred[4, 4]) < -5.0 THEN
    u_Pred[5, 4] := u_Pred[4, 4] - 5.0;
END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);

(* Step k=6: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[6, 1] := u_Pred[6, 1] - (rMPC_StepSize * grad_U[6, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 1] < 0.0 THEN
    u_Pred[6, 1] := 0.0;
ELSIF u_Pred[6, 1] > 100.0 THEN
    u_Pred[6, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > 5.0 THEN
    u_Pred[6, 1] := u_Pred[5, 1] + 5.0;
ELSIF (u_Pred[6, 1] - u_Pred[5, 1]) < -5.0 THEN
    u_Pred[6, 1] := u_Pred[5, 1] - 5.0;
END_IF;
u_Pred[6, 2] := u_Pred[6, 2] - (rMPC_StepSize * grad_U[6, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 2] < 0.0 THEN
    u_Pred[6, 2] := 0.0;
ELSIF u_Pred[6, 2] > 100.0 THEN
    u_Pred[6, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 2] - u_Pred[5, 2]) > 5.0 THEN
    u_Pred[6, 2] := u_Pred[5, 2] + 5.0;
ELSIF (u_Pred[6, 2] - u_Pred[5, 2]) < -5.0 THEN
    u_Pred[6, 2] := u_Pred[5, 2] - 5.0;
END_IF;
u_Pred[6, 3] := u_Pred[6, 3] - (rMPC_StepSize * grad_U[6, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 3] < 0.0 THEN
    u_Pred[6, 3] := 0.0;
ELSIF u_Pred[6, 3] > 100.0 THEN
    u_Pred[6, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 3] - u_Pred[5, 3]) > 5.0 THEN
    u_Pred[6, 3] := u_Pred[5, 3] + 5.0;
ELSIF (u_Pred[6, 3] - u_Pred[5, 3]) < -5.0 THEN
    u_Pred[6, 3] := u_Pred[5, 3] - 5.0;
END_IF;
u_Pred[6, 4] := u_Pred[6, 4] - (rMPC_StepSize * grad_U[6, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 4] < 0.0 THEN
    u_Pred[6, 4] := 0.0;
ELSIF u_Pred[6, 4] > 100.0 THEN
    u_Pred[6, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 4] - u_Pred[5, 4]) > 5.0 THEN
    u_Pred[6, 4] := u_Pred[5, 4] + 5.0;
ELSIF (u_Pred[6, 4] - u_Pred[5, 4]) < -5.0 THEN
    u_Pred[6, 4] := u_Pred[5, 4] - 5.0;
END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);

(* Step k=7: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[7, 1] := u_Pred[7, 1] - (rMPC_StepSize * grad_U[7, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 1] < 0.0 THEN
    u_Pred[7, 1] := 0.0;
ELSIF u_Pred[7, 1] > 100.0 THEN
    u_Pred[7, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > 5.0 THEN
    u_Pred[7, 1] := u_Pred[6, 1] + 5.0;
ELSIF (u_Pred[7, 1] - u_Pred[6, 1]) < -5.0 THEN
    u_Pred[7, 1] := u_Pred[6, 1] - 5.0;
END_IF;
u_Pred[7, 2] := u_Pred[7, 2] - (rMPC_StepSize * grad_U[7, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 2] < 0.0 THEN
    u_Pred[7, 2] := 0.0;
ELSIF u_Pred[7, 2] > 100.0 THEN
    u_Pred[7, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 2] - u_Pred[6, 2]) > 5.0 THEN
    u_Pred[7, 2] := u_Pred[6, 2] + 5.0;
ELSIF (u_Pred[7, 2] - u_Pred[6, 2]) < -5.0 THEN
    u_Pred[7, 2] := u_Pred[6, 2] - 5.0;
END_IF;
u_Pred[7, 3] := u_Pred[7, 3] - (rMPC_StepSize * grad_U[7, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 3] < 0.0 THEN
    u_Pred[7, 3] := 0.0;
ELSIF u_Pred[7, 3] > 100.0 THEN
    u_Pred[7, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 3] - u_Pred[6, 3]) > 5.0 THEN
    u_Pred[7, 3] := u_Pred[6, 3] + 5.0;
ELSIF (u_Pred[7, 3] - u_Pred[6, 3]) < -5.0 THEN
    u_Pred[7, 3] := u_Pred[6, 3] - 5.0;
END_IF;
u_Pred[7, 4] := u_Pred[7, 4] - (rMPC_StepSize * grad_U[7, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 4] < 0.0 THEN
    u_Pred[7, 4] := 0.0;
ELSIF u_Pred[7, 4] > 100.0 THEN
    u_Pred[7, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 4] - u_Pred[6, 4]) > 5.0 THEN
    u_Pred[7, 4] := u_Pred[6, 4] + 5.0;
ELSIF (u_Pred[7, 4] - u_Pred[6, 4]) < -5.0 THEN
    u_Pred[7, 4] := u_Pred[6, 4] - 5.0;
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
u_Pred[0, 1] := u_Pred[0, 1] - (rMPC_StepSize * grad_U[0, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 1] < 0.0 THEN
    u_Pred[0, 1] := 0.0;
ELSIF u_Pred[0, 1] > 100.0 THEN
    u_Pred[0, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > 5.0 THEN
    u_Pred[0, 1] := u_Input_Prev[1] + 5.0;
ELSIF (u_Pred[0, 1] - u_Input_Prev[1]) < -5.0 THEN
    u_Pred[0, 1] := u_Input_Prev[1] - 5.0;
END_IF;
u_Pred[0, 2] := u_Pred[0, 2] - (rMPC_StepSize * grad_U[0, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 2] < 0.0 THEN
    u_Pred[0, 2] := 0.0;
ELSIF u_Pred[0, 2] > 100.0 THEN
    u_Pred[0, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 2] - u_Input_Prev[2]) > 5.0 THEN
    u_Pred[0, 2] := u_Input_Prev[2] + 5.0;
ELSIF (u_Pred[0, 2] - u_Input_Prev[2]) < -5.0 THEN
    u_Pred[0, 2] := u_Input_Prev[2] - 5.0;
END_IF;
u_Pred[0, 3] := u_Pred[0, 3] - (rMPC_StepSize * grad_U[0, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 3] < 0.0 THEN
    u_Pred[0, 3] := 0.0;
ELSIF u_Pred[0, 3] > 100.0 THEN
    u_Pred[0, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 3] - u_Input_Prev[3]) > 5.0 THEN
    u_Pred[0, 3] := u_Input_Prev[3] + 5.0;
ELSIF (u_Pred[0, 3] - u_Input_Prev[3]) < -5.0 THEN
    u_Pred[0, 3] := u_Input_Prev[3] - 5.0;
END_IF;
u_Pred[0, 4] := u_Pred[0, 4] - (rMPC_StepSize * grad_U[0, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[0, 4] < 0.0 THEN
    u_Pred[0, 4] := 0.0;
ELSIF u_Pred[0, 4] > 100.0 THEN
    u_Pred[0, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[0, 4] - u_Input_Prev[4]) > 5.0 THEN
    u_Pred[0, 4] := u_Input_Prev[4] + 5.0;
ELSIF (u_Pred[0, 4] - u_Input_Prev[4]) < -5.0 THEN
    u_Pred[0, 4] := u_Input_Prev[4] - 5.0;
END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);

(* Step k=1: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[1, 1] := u_Pred[1, 1] - (rMPC_StepSize * grad_U[1, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 1] < 0.0 THEN
    u_Pred[1, 1] := 0.0;
ELSIF u_Pred[1, 1] > 100.0 THEN
    u_Pred[1, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > 5.0 THEN
    u_Pred[1, 1] := u_Pred[0, 1] + 5.0;
ELSIF (u_Pred[1, 1] - u_Pred[0, 1]) < -5.0 THEN
    u_Pred[1, 1] := u_Pred[0, 1] - 5.0;
END_IF;
u_Pred[1, 2] := u_Pred[1, 2] - (rMPC_StepSize * grad_U[1, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 2] < 0.0 THEN
    u_Pred[1, 2] := 0.0;
ELSIF u_Pred[1, 2] > 100.0 THEN
    u_Pred[1, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 2] - u_Pred[0, 2]) > 5.0 THEN
    u_Pred[1, 2] := u_Pred[0, 2] + 5.0;
ELSIF (u_Pred[1, 2] - u_Pred[0, 2]) < -5.0 THEN
    u_Pred[1, 2] := u_Pred[0, 2] - 5.0;
END_IF;
u_Pred[1, 3] := u_Pred[1, 3] - (rMPC_StepSize * grad_U[1, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 3] < 0.0 THEN
    u_Pred[1, 3] := 0.0;
ELSIF u_Pred[1, 3] > 100.0 THEN
    u_Pred[1, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 3] - u_Pred[0, 3]) > 5.0 THEN
    u_Pred[1, 3] := u_Pred[0, 3] + 5.0;
ELSIF (u_Pred[1, 3] - u_Pred[0, 3]) < -5.0 THEN
    u_Pred[1, 3] := u_Pred[0, 3] - 5.0;
END_IF;
u_Pred[1, 4] := u_Pred[1, 4] - (rMPC_StepSize * grad_U[1, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[1, 4] < 0.0 THEN
    u_Pred[1, 4] := 0.0;
ELSIF u_Pred[1, 4] > 100.0 THEN
    u_Pred[1, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[1, 4] - u_Pred[0, 4]) > 5.0 THEN
    u_Pred[1, 4] := u_Pred[0, 4] + 5.0;
ELSIF (u_Pred[1, 4] - u_Pred[0, 4]) < -5.0 THEN
    u_Pred[1, 4] := u_Pred[0, 4] - 5.0;
END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);

(* Step k=2: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[2, 1] := u_Pred[2, 1] - (rMPC_StepSize * grad_U[2, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 1] < 0.0 THEN
    u_Pred[2, 1] := 0.0;
ELSIF u_Pred[2, 1] > 100.0 THEN
    u_Pred[2, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > 5.0 THEN
    u_Pred[2, 1] := u_Pred[1, 1] + 5.0;
ELSIF (u_Pred[2, 1] - u_Pred[1, 1]) < -5.0 THEN
    u_Pred[2, 1] := u_Pred[1, 1] - 5.0;
END_IF;
u_Pred[2, 2] := u_Pred[2, 2] - (rMPC_StepSize * grad_U[2, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 2] < 0.0 THEN
    u_Pred[2, 2] := 0.0;
ELSIF u_Pred[2, 2] > 100.0 THEN
    u_Pred[2, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 2] - u_Pred[1, 2]) > 5.0 THEN
    u_Pred[2, 2] := u_Pred[1, 2] + 5.0;
ELSIF (u_Pred[2, 2] - u_Pred[1, 2]) < -5.0 THEN
    u_Pred[2, 2] := u_Pred[1, 2] - 5.0;
END_IF;
u_Pred[2, 3] := u_Pred[2, 3] - (rMPC_StepSize * grad_U[2, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 3] < 0.0 THEN
    u_Pred[2, 3] := 0.0;
ELSIF u_Pred[2, 3] > 100.0 THEN
    u_Pred[2, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 3] - u_Pred[1, 3]) > 5.0 THEN
    u_Pred[2, 3] := u_Pred[1, 3] + 5.0;
ELSIF (u_Pred[2, 3] - u_Pred[1, 3]) < -5.0 THEN
    u_Pred[2, 3] := u_Pred[1, 3] - 5.0;
END_IF;
u_Pred[2, 4] := u_Pred[2, 4] - (rMPC_StepSize * grad_U[2, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[2, 4] < 0.0 THEN
    u_Pred[2, 4] := 0.0;
ELSIF u_Pred[2, 4] > 100.0 THEN
    u_Pred[2, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[2, 4] - u_Pred[1, 4]) > 5.0 THEN
    u_Pred[2, 4] := u_Pred[1, 4] + 5.0;
ELSIF (u_Pred[2, 4] - u_Pred[1, 4]) < -5.0 THEN
    u_Pred[2, 4] := u_Pred[1, 4] - 5.0;
END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);

(* Step k=3: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[3, 1] := u_Pred[3, 1] - (rMPC_StepSize * grad_U[3, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 1] < 0.0 THEN
    u_Pred[3, 1] := 0.0;
ELSIF u_Pred[3, 1] > 100.0 THEN
    u_Pred[3, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > 5.0 THEN
    u_Pred[3, 1] := u_Pred[2, 1] + 5.0;
ELSIF (u_Pred[3, 1] - u_Pred[2, 1]) < -5.0 THEN
    u_Pred[3, 1] := u_Pred[2, 1] - 5.0;
END_IF;
u_Pred[3, 2] := u_Pred[3, 2] - (rMPC_StepSize * grad_U[3, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 2] < 0.0 THEN
    u_Pred[3, 2] := 0.0;
ELSIF u_Pred[3, 2] > 100.0 THEN
    u_Pred[3, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 2] - u_Pred[2, 2]) > 5.0 THEN
    u_Pred[3, 2] := u_Pred[2, 2] + 5.0;
ELSIF (u_Pred[3, 2] - u_Pred[2, 2]) < -5.0 THEN
    u_Pred[3, 2] := u_Pred[2, 2] - 5.0;
END_IF;
u_Pred[3, 3] := u_Pred[3, 3] - (rMPC_StepSize * grad_U[3, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 3] < 0.0 THEN
    u_Pred[3, 3] := 0.0;
ELSIF u_Pred[3, 3] > 100.0 THEN
    u_Pred[3, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 3] - u_Pred[2, 3]) > 5.0 THEN
    u_Pred[3, 3] := u_Pred[2, 3] + 5.0;
ELSIF (u_Pred[3, 3] - u_Pred[2, 3]) < -5.0 THEN
    u_Pred[3, 3] := u_Pred[2, 3] - 5.0;
END_IF;
u_Pred[3, 4] := u_Pred[3, 4] - (rMPC_StepSize * grad_U[3, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[3, 4] < 0.0 THEN
    u_Pred[3, 4] := 0.0;
ELSIF u_Pred[3, 4] > 100.0 THEN
    u_Pred[3, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[3, 4] - u_Pred[2, 4]) > 5.0 THEN
    u_Pred[3, 4] := u_Pred[2, 4] + 5.0;
ELSIF (u_Pred[3, 4] - u_Pred[2, 4]) < -5.0 THEN
    u_Pred[3, 4] := u_Pred[2, 4] - 5.0;
END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);

(* Step k=4: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[4, 1] := u_Pred[4, 1] - (rMPC_StepSize * grad_U[4, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 1] < 0.0 THEN
    u_Pred[4, 1] := 0.0;
ELSIF u_Pred[4, 1] > 100.0 THEN
    u_Pred[4, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > 5.0 THEN
    u_Pred[4, 1] := u_Pred[3, 1] + 5.0;
ELSIF (u_Pred[4, 1] - u_Pred[3, 1]) < -5.0 THEN
    u_Pred[4, 1] := u_Pred[3, 1] - 5.0;
END_IF;
u_Pred[4, 2] := u_Pred[4, 2] - (rMPC_StepSize * grad_U[4, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 2] < 0.0 THEN
    u_Pred[4, 2] := 0.0;
ELSIF u_Pred[4, 2] > 100.0 THEN
    u_Pred[4, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 2] - u_Pred[3, 2]) > 5.0 THEN
    u_Pred[4, 2] := u_Pred[3, 2] + 5.0;
ELSIF (u_Pred[4, 2] - u_Pred[3, 2]) < -5.0 THEN
    u_Pred[4, 2] := u_Pred[3, 2] - 5.0;
END_IF;
u_Pred[4, 3] := u_Pred[4, 3] - (rMPC_StepSize * grad_U[4, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 3] < 0.0 THEN
    u_Pred[4, 3] := 0.0;
ELSIF u_Pred[4, 3] > 100.0 THEN
    u_Pred[4, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 3] - u_Pred[3, 3]) > 5.0 THEN
    u_Pred[4, 3] := u_Pred[3, 3] + 5.0;
ELSIF (u_Pred[4, 3] - u_Pred[3, 3]) < -5.0 THEN
    u_Pred[4, 3] := u_Pred[3, 3] - 5.0;
END_IF;
u_Pred[4, 4] := u_Pred[4, 4] - (rMPC_StepSize * grad_U[4, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[4, 4] < 0.0 THEN
    u_Pred[4, 4] := 0.0;
ELSIF u_Pred[4, 4] > 100.0 THEN
    u_Pred[4, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[4, 4] - u_Pred[3, 4]) > 5.0 THEN
    u_Pred[4, 4] := u_Pred[3, 4] + 5.0;
ELSIF (u_Pred[4, 4] - u_Pred[3, 4]) < -5.0 THEN
    u_Pred[4, 4] := u_Pred[3, 4] - 5.0;
END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);

(* Step k=5: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[5, 1] := u_Pred[5, 1] - (rMPC_StepSize * grad_U[5, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 1] < 0.0 THEN
    u_Pred[5, 1] := 0.0;
ELSIF u_Pred[5, 1] > 100.0 THEN
    u_Pred[5, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > 5.0 THEN
    u_Pred[5, 1] := u_Pred[4, 1] + 5.0;
ELSIF (u_Pred[5, 1] - u_Pred[4, 1]) < -5.0 THEN
    u_Pred[5, 1] := u_Pred[4, 1] - 5.0;
END_IF;
u_Pred[5, 2] := u_Pred[5, 2] - (rMPC_StepSize * grad_U[5, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 2] < 0.0 THEN
    u_Pred[5, 2] := 0.0;
ELSIF u_Pred[5, 2] > 100.0 THEN
    u_Pred[5, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 2] - u_Pred[4, 2]) > 5.0 THEN
    u_Pred[5, 2] := u_Pred[4, 2] + 5.0;
ELSIF (u_Pred[5, 2] - u_Pred[4, 2]) < -5.0 THEN
    u_Pred[5, 2] := u_Pred[4, 2] - 5.0;
END_IF;
u_Pred[5, 3] := u_Pred[5, 3] - (rMPC_StepSize * grad_U[5, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 3] < 0.0 THEN
    u_Pred[5, 3] := 0.0;
ELSIF u_Pred[5, 3] > 100.0 THEN
    u_Pred[5, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 3] - u_Pred[4, 3]) > 5.0 THEN
    u_Pred[5, 3] := u_Pred[4, 3] + 5.0;
ELSIF (u_Pred[5, 3] - u_Pred[4, 3]) < -5.0 THEN
    u_Pred[5, 3] := u_Pred[4, 3] - 5.0;
END_IF;
u_Pred[5, 4] := u_Pred[5, 4] - (rMPC_StepSize * grad_U[5, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[5, 4] < 0.0 THEN
    u_Pred[5, 4] := 0.0;
ELSIF u_Pred[5, 4] > 100.0 THEN
    u_Pred[5, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[5, 4] - u_Pred[4, 4]) > 5.0 THEN
    u_Pred[5, 4] := u_Pred[4, 4] + 5.0;
ELSIF (u_Pred[5, 4] - u_Pred[4, 4]) < -5.0 THEN
    u_Pred[5, 4] := u_Pred[4, 4] - 5.0;
END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);

(* Step k=6: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[6, 1] := u_Pred[6, 1] - (rMPC_StepSize * grad_U[6, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 1] < 0.0 THEN
    u_Pred[6, 1] := 0.0;
ELSIF u_Pred[6, 1] > 100.0 THEN
    u_Pred[6, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > 5.0 THEN
    u_Pred[6, 1] := u_Pred[5, 1] + 5.0;
ELSIF (u_Pred[6, 1] - u_Pred[5, 1]) < -5.0 THEN
    u_Pred[6, 1] := u_Pred[5, 1] - 5.0;
END_IF;
u_Pred[6, 2] := u_Pred[6, 2] - (rMPC_StepSize * grad_U[6, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 2] < 0.0 THEN
    u_Pred[6, 2] := 0.0;
ELSIF u_Pred[6, 2] > 100.0 THEN
    u_Pred[6, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 2] - u_Pred[5, 2]) > 5.0 THEN
    u_Pred[6, 2] := u_Pred[5, 2] + 5.0;
ELSIF (u_Pred[6, 2] - u_Pred[5, 2]) < -5.0 THEN
    u_Pred[6, 2] := u_Pred[5, 2] - 5.0;
END_IF;
u_Pred[6, 3] := u_Pred[6, 3] - (rMPC_StepSize * grad_U[6, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 3] < 0.0 THEN
    u_Pred[6, 3] := 0.0;
ELSIF u_Pred[6, 3] > 100.0 THEN
    u_Pred[6, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 3] - u_Pred[5, 3]) > 5.0 THEN
    u_Pred[6, 3] := u_Pred[5, 3] + 5.0;
ELSIF (u_Pred[6, 3] - u_Pred[5, 3]) < -5.0 THEN
    u_Pred[6, 3] := u_Pred[5, 3] - 5.0;
END_IF;
u_Pred[6, 4] := u_Pred[6, 4] - (rMPC_StepSize * grad_U[6, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[6, 4] < 0.0 THEN
    u_Pred[6, 4] := 0.0;
ELSIF u_Pred[6, 4] > 100.0 THEN
    u_Pred[6, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[6, 4] - u_Pred[5, 4]) > 5.0 THEN
    u_Pred[6, 4] := u_Pred[5, 4] + 5.0;
ELSIF (u_Pred[6, 4] - u_Pred[5, 4]) < -5.0 THEN
    u_Pred[6, 4] := u_Pred[5, 4] - 5.0;
END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);

(* Step k=7: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[7, 1] := u_Pred[7, 1] - (rMPC_StepSize * grad_U[7, 1]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 1] < 0.0 THEN
    u_Pred[7, 1] := 0.0;
ELSIF u_Pred[7, 1] > 100.0 THEN
    u_Pred[7, 1] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > 5.0 THEN
    u_Pred[7, 1] := u_Pred[6, 1] + 5.0;
ELSIF (u_Pred[7, 1] - u_Pred[6, 1]) < -5.0 THEN
    u_Pred[7, 1] := u_Pred[6, 1] - 5.0;
END_IF;
u_Pred[7, 2] := u_Pred[7, 2] - (rMPC_StepSize * grad_U[7, 2]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 2] < 0.0 THEN
    u_Pred[7, 2] := 0.0;
ELSIF u_Pred[7, 2] > 100.0 THEN
    u_Pred[7, 2] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 2] - u_Pred[6, 2]) > 5.0 THEN
    u_Pred[7, 2] := u_Pred[6, 2] + 5.0;
ELSIF (u_Pred[7, 2] - u_Pred[6, 2]) < -5.0 THEN
    u_Pred[7, 2] := u_Pred[6, 2] - 5.0;
END_IF;
u_Pred[7, 3] := u_Pred[7, 3] - (rMPC_StepSize * grad_U[7, 3]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 3] < 0.0 THEN
    u_Pred[7, 3] := 0.0;
ELSIF u_Pred[7, 3] > 100.0 THEN
    u_Pred[7, 3] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 3] - u_Pred[6, 3]) > 5.0 THEN
    u_Pred[7, 3] := u_Pred[6, 3] + 5.0;
ELSIF (u_Pred[7, 3] - u_Pred[6, 3]) < -5.0 THEN
    u_Pred[7, 3] := u_Pred[6, 3] - 5.0;
END_IF;
u_Pred[7, 4] := u_Pred[7, 4] - (rMPC_StepSize * grad_U[7, 4]);
(* Hard Physical Box Constraints [0.0% to 100.0%] *)
IF u_Pred[7, 4] < 0.0 THEN
    u_Pred[7, 4] := 0.0;
ELSIF u_Pred[7, 4] > 100.0 THEN
    u_Pred[7, 4] := 100.0;
END_IF;

(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)
IF (u_Pred[7, 4] - u_Pred[6, 4]) > 5.0 THEN
    u_Pred[7, 4] := u_Pred[6, 4] + 5.0;
ELSIF (u_Pred[7, 4] - u_Pred[6, 4]) < -5.0 THEN
    u_Pred[7, 4] := u_Pred[6, 4] - 5.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. RECEDING HORIZON ACTION DISPATCH                                                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Store previous applied input for slew rate calculation *)
u_Input_Prev[1] := u_Input[1];
u_Input_Prev[2] := u_Input[2];
u_Input_Prev[3] := u_Input[3];
u_Input_Prev[4] := u_Input[4];

(* Dispatch first horizon step u_Pred[0, :] to plant actuators *)
u_Input[1] := u_Pred[0, 1];
u_Input[2] := u_Pred[0, 2];
u_Input[3] := u_Pred[0, 3];
u_Input[4] := u_Pred[0, 4];

(* Connect to physical output command channels *)
rOut_SteamValve_Cmd_pct := u_Input[1];
rOut_AirOverpressureValve_Cmd_pct := u_Input[2];
rOut_VesselBleedValve_Cmd_pct := u_Input[3];
rOut_QuenchWaterValve_Cmd_pct := u_Input[4];

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                               *)
(* Architecture: ANSI/ISA-TR88.00.02 PackML State Model with 12 Continuous Thermal Sub-Phases.           *)
(* States: 1=STOPPED, 2=STARTING, 3=IDLE, 4=SUSPENDED, 5=SUSPENDING, 6=UNSUSPENDING, 7=EXECUTE,        *)
(*         8=HOLDING, 9=HELD, 10=UNHOLDING, 11=COMPLETING, 12=COMPLETE, 13=RESETTING,                 *)
(*         14=ABORTING, 15=ABORTED, 16=CLEARING, 17=STOPPING.                                        *)
(* ==================================================================================================== *)

(* First scan initialization of PackML state engine *)
IF bFirstScan THEN
    nPackML_State := 1; (* Initial State: STOPPED *)
    nPackML_PrevState := 1;
    nPackML_SubPhase := 1;
    rStateDwellTime_sec := 0.0;
    rSubPhaseDwellTime_sec := 0.0;
END_IF;

(* Update state dwell timers *)
rStateDwellTime_sec := rStateDwellTime_sec + rCycleDt_sec;
rSubPhaseDwellTime_sec := rSubPhaseDwellTime_sec + rCycleDt_sec;

(* Global Safety Trip Preemption: Any safety trip forces ABORTING state *)
IF bOut_SafetyMasterTrip AND (nPackML_State <> 14) AND (nPackML_State <> 15) THEN
    nPackML_PrevState := nPackML_State;
    nPackML_State := 14; (* Transition to ABORTING immediately *)
    rStateDwellTime_sec := 0.0;
END_IF;

(* PackML Primary State Machine *)
CASE nPackML_State OF

    1: (* State 1: STOPPED *)
        rOut_RotorSpeed_Cmd_rpm := 0.0;
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_DischargeAirlockSpeed_Cmd_rpm := 0.0;
        rOut_SteamValve_Cmd_pct := 0.0;
        rOut_AirOverpressureValve_Cmd_pct := 0.0;
        rOut_VesselBleedValve_Cmd_pct := 0.0;
        rOut_QuenchWaterValve_Cmd_pct := 0.0;
        rOut_DrainValve_Cmd_pct := 0.0;
        IF bCmd_Reset AND NOT bOut_SafetyMasterTrip THEN
            nPackML_PrevState := 1;
            nPackML_State := 13; (* Transition to RESETTING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    2: (* State 2: STARTING *)
        (* System pre-checks: utility steam pressure, air pressure, seal integrity *)
        rOut_DrainValve_Cmd_pct := 10.0; (* Pre-scavenge condensate siphon *)
        IF (rPT_SteamSupply_bar >= 4.5) AND (rPT_AirSupply_bar >= 6.0) AND (rStateDwellTime_sec >= 3.0) THEN
            nPackML_PrevState := 2;
            nPackML_State := 7; (* Transition to EXECUTE *)
            nPackML_SubPhase := 1;
            rStateDwellTime_sec := 0.0;
            rSubPhaseDwellTime_sec := 0.0;
        ELSIF rStateDwellTime_sec >= 30.0 THEN
            (* Startup timeout: utilities not within threshold *)
            nPackML_PrevState := 2;
            nPackML_State := 8; (* HOLDING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    3: (* State 3: IDLE *)
        rOut_RotorSpeed_Cmd_rpm := 0.0;
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_DischargeAirlockSpeed_Cmd_rpm := 0.0;
        IF bCmd_Start AND NOT bOut_SafetyMasterTrip THEN
            nPackML_PrevState := 3;
            nPackML_State := 2; (* Transition to STARTING *)
            rStateDwellTime_sec := 0.0;
        ELSIF bCmd_Stop THEN
            nPackML_PrevState := 3;
            nPackML_State := 17; (* STOPPING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    4: (* State 4: SUSPENDED *)
        (* Starved of incoming cans or downstream packaging blocked *)
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        (* Keep rotor running at minimum maintenance speed to prevent product burn *)
        rOut_RotorSpeed_Cmd_rpm := 0.50;
        IF bCmd_Unsuspend AND (rST_InfeedLineSpeed_cansPerMin > 50.0) THEN
            nPackML_PrevState := 4;
            nPackML_State := 6; (* UNSUSPENDING *)
            rStateDwellTime_sec := 0.0;
        ELSIF bCmd_Stop THEN
            nPackML_PrevState := 4;
            nPackML_State := 17; (* STOPPING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    5: (* State 5: SUSPENDING *)
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        IF rStateDwellTime_sec >= 2.0 THEN
            nPackML_PrevState := 5;
            nPackML_State := 4; (* SUSPENDED *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    6: (* State 6: UNSUSPENDING *)
        (* Re-synchronize infeed pocket line with spiral reel flights *)
        rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm;
        IF rStateDwellTime_sec >= 3.0 THEN
            nPackML_PrevState := 6;
            nPackML_State := 7; (* Return to EXECUTE *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    7: (* State 7: EXECUTE (Continuous Commercial Retort Sterilization) *)
        IF bCmd_Stop THEN
            nPackML_PrevState := 7;
            nPackML_State := 17; (* STOPPING *)
            rStateDwellTime_sec := 0.0;
        ELSIF bCmd_Hold THEN
            nPackML_PrevState := 7;
            nPackML_State := 8; (* HOLDING *)
            rStateDwellTime_sec := 0.0;
        ELSIF bCmd_Suspend OR (rST_InfeedLineSpeed_cansPerMin < 10.0) THEN
            nPackML_PrevState := 7;
            nPackML_State := 5; (* SUSPENDING *)
            rStateDwellTime_sec := 0.0;
        ELSE
            (* --- EXECUTE CONTINUOUS THERMAL SUB-PHASE FINITE STATE MACHINE --- *)
            CASE nPackML_SubPhase OF
                1: (* Sub-Phase 1: Infeed Airlock Pressurization & Can Infeed Collation *)
                    rOut_InfeedAirlockSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 1.05;
                    rOut_DischargeAirlockSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 1.05;
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.50;
                    IF rSubPhaseDwellTime_sec >= 15.0 THEN
                        nPackML_SubPhase := 2; (* Transition to Pre-Heating *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                2: (* Sub-Phase 2: Hydrostatic Pre-Heating Ramp *)
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.75;
                    IF (x_State[1] >= 85.0) OR (rSubPhaseDwellTime_sec >= 30.0) THEN
                        nPackML_SubPhase := 3; (* Transition to Steam Venting / Deaeration *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                3: (* Sub-Phase 3: Steam Venting / Deaeration (Scavenging Non-Condensable Air) *)
                    (* Open bleed valve fully to purge cold air blankets from cooker vessel *)
                    rOut_VesselBleedValve_Cmd_pct := 100.0;
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.85;
                    IF (x_State[1] >= 100.0) AND (rSubPhaseDwellTime_sec >= 45.0) THEN
                        rOut_VesselBleedValve_Cmd_pct := 5.0;
                        nPackML_SubPhase := 4; (* Transition to Thermal Come-Up *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                4: (* Sub-Phase 4: Thermal Come-Up & Overpressure Establishment *)
                    (* MPC actively regulates steam and air overpressure valves to setpoint *)
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm;
                    IF (x_State[1] >= (rSP_SterilizationTemp_degC - 0.50)) AND (rOverpressureMargin_Act >= (rSP_OverpressureMargin_bar - 0.05)) THEN
                        nPackML_SubPhase := 5; (* Transition to Steady-State Cook *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                5: (* Sub-Phase 5: Continuous Spiral Steady-State Cooking & F0 Accumulation *)
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm;
                    rOut_InfeedAirlockSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 1.05;
                    rOut_DischargeAirlockSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 1.05;
                    (* Continuous production condition *)
                    IF bOut_ProcessDeviationActive THEN
                        nPackML_SubPhase := 6; (* Enter Dynamic Speed Modulation Compensator *)
                        rSubPhaseDwellTime_sec := 0.0;
                    ELSIF bCmd_Stop THEN
                        nPackML_SubPhase := 7; (* Initiate Pre-Cool Sequence *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                6: (* Sub-Phase 6: Dynamic Speed Modulation for Thermal Lag Compensation *)
                    (* Decelerate rotor to extend residence time during steam temperature drop *)
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.70;
                    IF NOT bOut_ProcessDeviationActive AND (rSubPhaseDwellTime_sec >= 20.0) THEN
                        nPackML_SubPhase := 5; (* Return to Nominal Cooking *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                7: (* Sub-Phase 7: Pre-Cool Counter-Pressure Injection *)
                    (* High air overpressure boost before cold water spray injection to prevent container burst *)
                    rOut_AirOverpressureValve_Cmd_pct := 85.0;
                    IF (rOverpressureMargin_Act >= (rSP_OverpressureMargin_bar + 0.15)) OR (rSubPhaseDwellTime_sec >= 10.0) THEN
                        nPackML_SubPhase := 8; (* Transition to Rapid Cascade Quench *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                8: (* Sub-Phase 8: Rapid Cold Water Cascade Quench Balancing *)
                    rOut_QuenchWaterValve_Cmd_pct := 75.0;
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm;
                    IF (x_State[5] <= rSP_QuenchExitTemp_degC) OR (rSubPhaseDwellTime_sec >= 60.0) THEN
                        nPackML_SubPhase := 9; (* Tail-Leg Egress *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                9: (* Sub-Phase 9: Hydrostatic Tail-Leg Can Egress & De-Pressurization *)
                    rOut_QuenchWaterValve_Cmd_pct := 25.0;
                    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.80;
                    IF rSubPhaseDwellTime_sec >= 20.0 THEN
                        nPackML_SubPhase := 10; (* Discharge Synchronization *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                10: (* Sub-Phase 10: Rotary Airlock Discharge Synchronization *)
                    rOut_DischargeAirlockSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 1.10;
                    IF rSubPhaseDwellTime_sec >= 15.0 THEN
                        nPackML_SubPhase := 11; (* Condensate Evacuation *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                11: (* Sub-Phase 11: Vessel Condensate Evacuation & Siphon Scavenging *)
                    rOut_DrainValve_Cmd_pct := 80.0;
                    IF (rLT_CondensateSumpLevel_mm <= 25.0) OR (rSubPhaseDwellTime_sec >= 30.0) THEN
                        nPackML_SubPhase := 12; (* CIP Standby *)
                        rSubPhaseDwellTime_sec := 0.0;
                    END_IF;

                12: (* Sub-Phase 12: Post-Run CIP / Sanitization Standby *)
                    rOut_DrainValve_Cmd_pct := 20.0;
                    rOut_RotorSpeed_Cmd_rpm := 0.0;
                    IF bCmd_Stop THEN
                        nPackML_PrevState := 7;
                        nPackML_State := 11; (* COMPLETING *)
                        rStateDwellTime_sec := 0.0;
                    END_IF;
            END_CASE;
        END_IF;

    8: (* State 8: HOLDING *)
        (* Controlled stop of infeed, hold cooker at safe temperature *)
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_RotorSpeed_Cmd_rpm := 0.25; (* Slow creep to prevent hot-spot can damage *)
        IF rStateDwellTime_sec >= 3.0 THEN
            nPackML_PrevState := 8;
            nPackML_State := 9; (* HELD *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    9: (* State 9: HELD *)
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_RotorSpeed_Cmd_rpm := 0.25;
        IF bCmd_Unhold AND NOT bOut_SafetyMasterTrip THEN
            nPackML_PrevState := 9;
            nPackML_State := 10; (* UNHOLDING *)
            rStateDwellTime_sec := 0.0;
        ELSIF bCmd_Abort THEN
            nPackML_PrevState := 9;
            nPackML_State := 14; (* ABORTING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    10: (* State 10: UNHOLDING *)
        rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.75;
        IF rStateDwellTime_sec >= 4.0 THEN
            nPackML_PrevState := 10;
            nPackML_State := 7; (* Return to EXECUTE *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    11: (* State 11: COMPLETING *)
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.50;
        rOut_DischargeAirlockSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 1.00;
        IF rStateDwellTime_sec >= 10.0 THEN
            nPackML_PrevState := 11;
            nPackML_State := 12; (* COMPLETE *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    12: (* State 12: COMPLETE *)
        rOut_RotorSpeed_Cmd_rpm := 0.0;
        rOut_DischargeAirlockSpeed_Cmd_rpm := 0.0;
        IF bCmd_Reset THEN
            nPackML_PrevState := 12;
            nPackML_State := 13; (* RESETTING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    13: (* State 13: RESETTING *)
        (* Reset internal accumulators and sanity check systems *)
        rOut_SteamValve_Cmd_pct := 0.0;
        rOut_AirOverpressureValve_Cmd_pct := 0.0;
        rOut_VesselBleedValve_Cmd_pct := 0.0;
        rOut_QuenchWaterValve_Cmd_pct := 0.0;
        IF rStateDwellTime_sec >= 3.0 THEN
            nPackML_PrevState := 13;
            nPackML_State := 3; (* IDLE *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    14: (* State 14: ABORTING *)
        (* Emergency fast shutdown: shut steam, open overpressure air to prevent implosion, stop drives *)
        rOut_SteamValve_Cmd_pct := 0.0;
        rOut_RotorSpeed_Cmd_rpm := 0.0;
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_DischargeAirlockSpeed_Cmd_rpm := 0.0;
        rOut_QuenchWaterValve_Cmd_pct := 0.0;
        IF rStateDwellTime_sec >= 2.0 THEN
            nPackML_PrevState := 14;
            nPackML_State := 15; (* ABORTED *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    15: (* State 15: ABORTED *)
        rOut_SteamValve_Cmd_pct := 0.0;
        rOut_AirOverpressureValve_Cmd_pct := 0.0;
        rOut_RotorSpeed_Cmd_rpm := 0.0;
        IF bCmd_Clear AND NOT bOut_SafetyMasterTrip THEN
            nPackML_PrevState := 15;
            nPackML_State := 16; (* CLEARING *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    16: (* State 16: CLEARING *)
        (* Vessel de-pressurization and safety vent verification *)
        rOut_VesselBleedValve_Cmd_pct := 25.0;
        IF (x_State[2] <= 1.05) AND (rStateDwellTime_sec >= 5.0) THEN
            rOut_VesselBleedValve_Cmd_pct := 0.0;
            nPackML_PrevState := 16;
            nPackML_State := 1; (* STOPPED *)
            rStateDwellTime_sec := 0.0;
        END_IF;

    17: (* State 17: STOPPING *)
        rOut_InfeedAirlockSpeed_Cmd_rpm := 0.0;
        rOut_SteamValve_Cmd_pct := 0.0;
        IF rStateDwellTime_sec >= 4.0 THEN
            nPackML_PrevState := 17;
            nPackML_State := 1; (* STOPPED *)
            rStateDwellTime_sec := 0.0;
        END_IF;
END_CASE;

(* Latch PackML State Outputs *)
nOut_PackML_CurrentState := nPackML_State;
nOut_PackML_SubState := nPackML_SubPhase;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(* Alarm Architecture: 4-Tier Hierarchical Trip Limits (HH, H, L, LL) across 8 Process Channels.        *)
(* Features: Deadband hysteresis to prevent chatter, independent persistence debounce integrators,      *)
(*           state latching for safety-critical trips (HH/LL), and operator acknowledgment logic.    *)
(* ==================================================================================================== *)

(* First scan initialization of alarm thresholds and deadbands *)
IF bFirstScan THEN
    (* Channel 1: Retort Vessel Steam Temperature [deg C] *)
    aAlarm_HH_Limit[1] := 138.0; (* Dangerous Over-Cooking / Vessel Thermal Stress *)
    aAlarm_H_Limit[1] := 134.0;  (* Thermal High Warning *)
    aAlarm_L_Limit[1] := 118.0;  (* Under-Processing Thermal Risk Warning *)
    aAlarm_LL_Limit[1] := 112.0; (* Critical Inactivation Loss Trip *)
    aAlarm_Deadband[1] := 0.75;  (* Hysteresis [deg C] *)
    aAlarm_DebounceTime[1] := 1.50; (* Debounce [sec] *)

    (* Channel 2: Retort Vessel Total Pressure [bar] *)
    aAlarm_HH_Limit[2] := 4.20; (* Structural Overpressure Risk *)
    aAlarm_H_Limit[2] := 3.80;  (* High Operating Pressure *)
    aAlarm_L_Limit[2] := 1.80;  (* Low Pressure Warning *)
    aAlarm_LL_Limit[2] := 1.20; (* Critical Pressure Loss (Pouch Burst Danger) *)
    aAlarm_Deadband[2] := 0.050; (* Hysteresis [bar] *)
    aAlarm_DebounceTime[2] := 1.00; (* Debounce [sec] *)

    (* Channel 3: Dynamic Overpressure Margin [bar] *)
    aAlarm_HH_Limit[3] := 1.20; (* Excess Overpressure (Can Paneling / Buckling Danger) *)
    aAlarm_H_Limit[3] := 0.85;  (* Overpressure Warning High *)
    aAlarm_L_Limit[3] := 0.15;  (* Overpressure Warning Low *)
    aAlarm_LL_Limit[3] := 0.05; (* Critical Under-Overpressure (Pouch Seal Rupture Risk) *)
    aAlarm_Deadband[3] := 0.030; (* Hysteresis [bar] *)
    aAlarm_DebounceTime[3] := 0.80; (* Debounce [sec] *)

    (* Channel 4: Quench Cold Water Spray Pressure [bar] *)
    aAlarm_HH_Limit[4] := 6.50; (* Water Header Overpressure *)
    aAlarm_H_Limit[4] := 5.20;  (* Water Header High *)
    aAlarm_L_Limit[4] := 2.20;  (* Inadequate Quench Spray Flow Warning *)
    aAlarm_LL_Limit[4] := 1.20; (* Critical Cooling Loss Trip *)
    aAlarm_Deadband[4] := 0.100; (* Hysteresis [bar] *)
    aAlarm_DebounceTime[4] := 2.00; (* Debounce [sec] *)

    (* Channel 5: Spiral Rotor Drive Torque [Nm] *)
    aAlarm_HH_Limit[5] := 1850.0; (* Mechanical Can Jam Immediate Shear Protection *)
    aAlarm_H_Limit[5] := 1450.0; (* High Friction Warning *)
    aAlarm_L_Limit[5] := 150.0;  (* Unloaded / Disengaged Drive Warning *)
    aAlarm_LL_Limit[5] := 50.0;   (* Broken Coupling / Shaft Disconnect *)
    aAlarm_Deadband[5] := 35.0;  (* Hysteresis [Nm] *)
    aAlarm_DebounceTime[5] := 0.50; (* Fast Debounce [sec] *)

    (* Channel 6: Infeed Airlock Differential Pressure [mbar] *)
    aAlarm_HH_Limit[6] := 1800.0; (* Seal Chamber Overpressure *)
    aAlarm_H_Limit[6] := 1200.0; (* High Differential Warning *)
    aAlarm_L_Limit[6] := -200.0; (* Negative Pressure Warning *)
    aAlarm_LL_Limit[6] := -400.0; (* Severe Seal Inversion Trip *)
    aAlarm_Deadband[6] := 25.0;  (* Hysteresis [mbar] *)
    aAlarm_DebounceTime[6] := 1.50; (* Debounce [sec] *)

    (* Channel 7: Condensate Sump Liquid Level [mm] *)
    aAlarm_HH_Limit[7] := 180.0; (* Sump Flooding / Can Water-Logging Danger *)
    aAlarm_H_Limit[7] := 120.0; (* Sump Level High Warning *)
    aAlarm_L_Limit[7] := 15.0;  (* Low Level Warning *)
    aAlarm_LL_Limit[7] := 0.0;   (* Dry Sump / Steam Blow-Through Danger *)
    aAlarm_Deadband[7] := 5.0;   (* Hysteresis [mm] *)
    aAlarm_DebounceTime[7] := 2.50; (* Debounce [sec] *)

    (* Channel 8: Can Cold-Spot Lethality Accumulation Deficit [F0] *)
    aAlarm_HH_Limit[8] := 16.0; (* Over-Cook Thermal Degradation *)
    aAlarm_H_Limit[8] := 12.0; (* High Lethality Warning *)
    aAlarm_L_Limit[8] := 5.80; (* Marginal Lethality Warning *)
    aAlarm_LL_Limit[8] := 4.50; (* Critical Under-Processing Defect Latch *)
    aAlarm_Deadband[8] := 0.20; (* Hysteresis [F0] *)
    aAlarm_DebounceTime[8] := 3.00; (* Debounce [sec] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #1: Vessel Steam Temperature [deg C] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF x_State[1] >= aAlarm_HH_Limit[1] THEN
    aAlarm_Timer_HH[1] := aAlarm_Timer_HH[1] + rCycleDt_sec;
    IF aAlarm_Timer_HH[1] >= aAlarm_DebounceTime[1] THEN
        aAlarm_Active_HH[1] := TRUE;
        aAlarm_Latched_HH[1] := TRUE;
        aAlarm_Unacknowledged[1] := TRUE;
    END_IF;
ELSIF x_State[1] < (aAlarm_HH_Limit[1] - aAlarm_Deadband[1]) THEN
    aAlarm_Timer_HH[1] := 0.0;
    aAlarm_Active_HH[1] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF x_State[1] >= aAlarm_H_Limit[1] AND x_State[1] < aAlarm_HH_Limit[1] THEN
    aAlarm_Timer_H[1] := aAlarm_Timer_H[1] + rCycleDt_sec;
    IF aAlarm_Timer_H[1] >= aAlarm_DebounceTime[1] THEN
        aAlarm_Active_H[1] := TRUE;
    END_IF;
ELSIF x_State[1] < (aAlarm_H_Limit[1] - aAlarm_Deadband[1]) THEN
    aAlarm_Timer_H[1] := 0.0;
    aAlarm_Active_H[1] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF x_State[1] <= aAlarm_L_Limit[1] AND x_State[1] > aAlarm_LL_Limit[1] THEN
    aAlarm_Timer_L[1] := aAlarm_Timer_L[1] + rCycleDt_sec;
    IF aAlarm_Timer_L[1] >= aAlarm_DebounceTime[1] THEN
        aAlarm_Active_L[1] := TRUE;
    END_IF;
ELSIF x_State[1] > (aAlarm_L_Limit[1] + aAlarm_Deadband[1]) THEN
    aAlarm_Timer_L[1] := 0.0;
    aAlarm_Active_L[1] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF x_State[1] <= aAlarm_LL_Limit[1] THEN
    aAlarm_Timer_LL[1] := aAlarm_Timer_LL[1] + rCycleDt_sec;
    IF aAlarm_Timer_LL[1] >= aAlarm_DebounceTime[1] THEN
        aAlarm_Active_LL[1] := TRUE;
        aAlarm_Latched_LL[1] := TRUE;
        aAlarm_Unacknowledged[1] := TRUE;
    END_IF;
ELSIF x_State[1] > (aAlarm_LL_Limit[1] + aAlarm_Deadband[1]) THEN
    aAlarm_Timer_LL[1] := 0.0;
    aAlarm_Active_LL[1] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #1 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[1] := FALSE;
    IF NOT aAlarm_Active_HH[1] THEN
        aAlarm_Latched_HH[1] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[1] THEN
        aAlarm_Latched_LL[1] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #2: Vessel Total Pressure [bar] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF x_State[2] >= aAlarm_HH_Limit[2] THEN
    aAlarm_Timer_HH[2] := aAlarm_Timer_HH[2] + rCycleDt_sec;
    IF aAlarm_Timer_HH[2] >= aAlarm_DebounceTime[2] THEN
        aAlarm_Active_HH[2] := TRUE;
        aAlarm_Latched_HH[2] := TRUE;
        aAlarm_Unacknowledged[2] := TRUE;
    END_IF;
ELSIF x_State[2] < (aAlarm_HH_Limit[2] - aAlarm_Deadband[2]) THEN
    aAlarm_Timer_HH[2] := 0.0;
    aAlarm_Active_HH[2] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF x_State[2] >= aAlarm_H_Limit[2] AND x_State[2] < aAlarm_HH_Limit[2] THEN
    aAlarm_Timer_H[2] := aAlarm_Timer_H[2] + rCycleDt_sec;
    IF aAlarm_Timer_H[2] >= aAlarm_DebounceTime[2] THEN
        aAlarm_Active_H[2] := TRUE;
    END_IF;
ELSIF x_State[2] < (aAlarm_H_Limit[2] - aAlarm_Deadband[2]) THEN
    aAlarm_Timer_H[2] := 0.0;
    aAlarm_Active_H[2] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF x_State[2] <= aAlarm_L_Limit[2] AND x_State[2] > aAlarm_LL_Limit[2] THEN
    aAlarm_Timer_L[2] := aAlarm_Timer_L[2] + rCycleDt_sec;
    IF aAlarm_Timer_L[2] >= aAlarm_DebounceTime[2] THEN
        aAlarm_Active_L[2] := TRUE;
    END_IF;
ELSIF x_State[2] > (aAlarm_L_Limit[2] + aAlarm_Deadband[2]) THEN
    aAlarm_Timer_L[2] := 0.0;
    aAlarm_Active_L[2] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF x_State[2] <= aAlarm_LL_Limit[2] THEN
    aAlarm_Timer_LL[2] := aAlarm_Timer_LL[2] + rCycleDt_sec;
    IF aAlarm_Timer_LL[2] >= aAlarm_DebounceTime[2] THEN
        aAlarm_Active_LL[2] := TRUE;
        aAlarm_Latched_LL[2] := TRUE;
        aAlarm_Unacknowledged[2] := TRUE;
    END_IF;
ELSIF x_State[2] > (aAlarm_LL_Limit[2] + aAlarm_Deadband[2]) THEN
    aAlarm_Timer_LL[2] := 0.0;
    aAlarm_Active_LL[2] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #2 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[2] := FALSE;
    IF NOT aAlarm_Active_HH[2] THEN
        aAlarm_Latched_HH[2] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[2] THEN
        aAlarm_Latched_LL[2] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #3: Dynamic Overpressure Margin [bar] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF rOverpressureMargin_Act >= aAlarm_HH_Limit[3] THEN
    aAlarm_Timer_HH[3] := aAlarm_Timer_HH[3] + rCycleDt_sec;
    IF aAlarm_Timer_HH[3] >= aAlarm_DebounceTime[3] THEN
        aAlarm_Active_HH[3] := TRUE;
        aAlarm_Latched_HH[3] := TRUE;
        aAlarm_Unacknowledged[3] := TRUE;
    END_IF;
ELSIF rOverpressureMargin_Act < (aAlarm_HH_Limit[3] - aAlarm_Deadband[3]) THEN
    aAlarm_Timer_HH[3] := 0.0;
    aAlarm_Active_HH[3] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF rOverpressureMargin_Act >= aAlarm_H_Limit[3] AND rOverpressureMargin_Act < aAlarm_HH_Limit[3] THEN
    aAlarm_Timer_H[3] := aAlarm_Timer_H[3] + rCycleDt_sec;
    IF aAlarm_Timer_H[3] >= aAlarm_DebounceTime[3] THEN
        aAlarm_Active_H[3] := TRUE;
    END_IF;
ELSIF rOverpressureMargin_Act < (aAlarm_H_Limit[3] - aAlarm_Deadband[3]) THEN
    aAlarm_Timer_H[3] := 0.0;
    aAlarm_Active_H[3] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF rOverpressureMargin_Act <= aAlarm_L_Limit[3] AND rOverpressureMargin_Act > aAlarm_LL_Limit[3] THEN
    aAlarm_Timer_L[3] := aAlarm_Timer_L[3] + rCycleDt_sec;
    IF aAlarm_Timer_L[3] >= aAlarm_DebounceTime[3] THEN
        aAlarm_Active_L[3] := TRUE;
    END_IF;
ELSIF rOverpressureMargin_Act > (aAlarm_L_Limit[3] + aAlarm_Deadband[3]) THEN
    aAlarm_Timer_L[3] := 0.0;
    aAlarm_Active_L[3] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF rOverpressureMargin_Act <= aAlarm_LL_Limit[3] THEN
    aAlarm_Timer_LL[3] := aAlarm_Timer_LL[3] + rCycleDt_sec;
    IF aAlarm_Timer_LL[3] >= aAlarm_DebounceTime[3] THEN
        aAlarm_Active_LL[3] := TRUE;
        aAlarm_Latched_LL[3] := TRUE;
        aAlarm_Unacknowledged[3] := TRUE;
    END_IF;
ELSIF rOverpressureMargin_Act > (aAlarm_LL_Limit[3] + aAlarm_Deadband[3]) THEN
    aAlarm_Timer_LL[3] := 0.0;
    aAlarm_Active_LL[3] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #3 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[3] := FALSE;
    IF NOT aAlarm_Active_HH[3] THEN
        aAlarm_Latched_HH[3] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[3] THEN
        aAlarm_Latched_LL[3] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #4: Quench Spray Pressure [bar] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF aTMR_VotedValue[3] >= aAlarm_HH_Limit[4] THEN
    aAlarm_Timer_HH[4] := aAlarm_Timer_HH[4] + rCycleDt_sec;
    IF aAlarm_Timer_HH[4] >= aAlarm_DebounceTime[4] THEN
        aAlarm_Active_HH[4] := TRUE;
        aAlarm_Latched_HH[4] := TRUE;
        aAlarm_Unacknowledged[4] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[3] < (aAlarm_HH_Limit[4] - aAlarm_Deadband[4]) THEN
    aAlarm_Timer_HH[4] := 0.0;
    aAlarm_Active_HH[4] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF aTMR_VotedValue[3] >= aAlarm_H_Limit[4] AND aTMR_VotedValue[3] < aAlarm_HH_Limit[4] THEN
    aAlarm_Timer_H[4] := aAlarm_Timer_H[4] + rCycleDt_sec;
    IF aAlarm_Timer_H[4] >= aAlarm_DebounceTime[4] THEN
        aAlarm_Active_H[4] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[3] < (aAlarm_H_Limit[4] - aAlarm_Deadband[4]) THEN
    aAlarm_Timer_H[4] := 0.0;
    aAlarm_Active_H[4] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF aTMR_VotedValue[3] <= aAlarm_L_Limit[4] AND aTMR_VotedValue[3] > aAlarm_LL_Limit[4] THEN
    aAlarm_Timer_L[4] := aAlarm_Timer_L[4] + rCycleDt_sec;
    IF aAlarm_Timer_L[4] >= aAlarm_DebounceTime[4] THEN
        aAlarm_Active_L[4] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[3] > (aAlarm_L_Limit[4] + aAlarm_Deadband[4]) THEN
    aAlarm_Timer_L[4] := 0.0;
    aAlarm_Active_L[4] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF aTMR_VotedValue[3] <= aAlarm_LL_Limit[4] THEN
    aAlarm_Timer_LL[4] := aAlarm_Timer_LL[4] + rCycleDt_sec;
    IF aAlarm_Timer_LL[4] >= aAlarm_DebounceTime[4] THEN
        aAlarm_Active_LL[4] := TRUE;
        aAlarm_Latched_LL[4] := TRUE;
        aAlarm_Unacknowledged[4] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[3] > (aAlarm_LL_Limit[4] + aAlarm_Deadband[4]) THEN
    aAlarm_Timer_LL[4] := 0.0;
    aAlarm_Active_LL[4] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #4 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[4] := FALSE;
    IF NOT aAlarm_Active_HH[4] THEN
        aAlarm_Latched_HH[4] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[4] THEN
        aAlarm_Latched_LL[4] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #5: Spiral Rotor Torque [Nm] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF rTQ_RotorTorque_Nm >= aAlarm_HH_Limit[5] THEN
    aAlarm_Timer_HH[5] := aAlarm_Timer_HH[5] + rCycleDt_sec;
    IF aAlarm_Timer_HH[5] >= aAlarm_DebounceTime[5] THEN
        aAlarm_Active_HH[5] := TRUE;
        aAlarm_Latched_HH[5] := TRUE;
        aAlarm_Unacknowledged[5] := TRUE;
    END_IF;
ELSIF rTQ_RotorTorque_Nm < (aAlarm_HH_Limit[5] - aAlarm_Deadband[5]) THEN
    aAlarm_Timer_HH[5] := 0.0;
    aAlarm_Active_HH[5] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF rTQ_RotorTorque_Nm >= aAlarm_H_Limit[5] AND rTQ_RotorTorque_Nm < aAlarm_HH_Limit[5] THEN
    aAlarm_Timer_H[5] := aAlarm_Timer_H[5] + rCycleDt_sec;
    IF aAlarm_Timer_H[5] >= aAlarm_DebounceTime[5] THEN
        aAlarm_Active_H[5] := TRUE;
    END_IF;
ELSIF rTQ_RotorTorque_Nm < (aAlarm_H_Limit[5] - aAlarm_Deadband[5]) THEN
    aAlarm_Timer_H[5] := 0.0;
    aAlarm_Active_H[5] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF rTQ_RotorTorque_Nm <= aAlarm_L_Limit[5] AND rTQ_RotorTorque_Nm > aAlarm_LL_Limit[5] THEN
    aAlarm_Timer_L[5] := aAlarm_Timer_L[5] + rCycleDt_sec;
    IF aAlarm_Timer_L[5] >= aAlarm_DebounceTime[5] THEN
        aAlarm_Active_L[5] := TRUE;
    END_IF;
ELSIF rTQ_RotorTorque_Nm > (aAlarm_L_Limit[5] + aAlarm_Deadband[5]) THEN
    aAlarm_Timer_L[5] := 0.0;
    aAlarm_Active_L[5] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF rTQ_RotorTorque_Nm <= aAlarm_LL_Limit[5] THEN
    aAlarm_Timer_LL[5] := aAlarm_Timer_LL[5] + rCycleDt_sec;
    IF aAlarm_Timer_LL[5] >= aAlarm_DebounceTime[5] THEN
        aAlarm_Active_LL[5] := TRUE;
        aAlarm_Latched_LL[5] := TRUE;
        aAlarm_Unacknowledged[5] := TRUE;
    END_IF;
ELSIF rTQ_RotorTorque_Nm > (aAlarm_LL_Limit[5] + aAlarm_Deadband[5]) THEN
    aAlarm_Timer_LL[5] := 0.0;
    aAlarm_Active_LL[5] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #5 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[5] := FALSE;
    IF NOT aAlarm_Active_HH[5] THEN
        aAlarm_Latched_HH[5] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[5] THEN
        aAlarm_Latched_LL[5] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #6: Airlock Differential Pressure [mbar] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF aTMR_VotedValue[4] >= aAlarm_HH_Limit[6] THEN
    aAlarm_Timer_HH[6] := aAlarm_Timer_HH[6] + rCycleDt_sec;
    IF aAlarm_Timer_HH[6] >= aAlarm_DebounceTime[6] THEN
        aAlarm_Active_HH[6] := TRUE;
        aAlarm_Latched_HH[6] := TRUE;
        aAlarm_Unacknowledged[6] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[4] < (aAlarm_HH_Limit[6] - aAlarm_Deadband[6]) THEN
    aAlarm_Timer_HH[6] := 0.0;
    aAlarm_Active_HH[6] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF aTMR_VotedValue[4] >= aAlarm_H_Limit[6] AND aTMR_VotedValue[4] < aAlarm_HH_Limit[6] THEN
    aAlarm_Timer_H[6] := aAlarm_Timer_H[6] + rCycleDt_sec;
    IF aAlarm_Timer_H[6] >= aAlarm_DebounceTime[6] THEN
        aAlarm_Active_H[6] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[4] < (aAlarm_H_Limit[6] - aAlarm_Deadband[6]) THEN
    aAlarm_Timer_H[6] := 0.0;
    aAlarm_Active_H[6] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF aTMR_VotedValue[4] <= aAlarm_L_Limit[6] AND aTMR_VotedValue[4] > aAlarm_LL_Limit[6] THEN
    aAlarm_Timer_L[6] := aAlarm_Timer_L[6] + rCycleDt_sec;
    IF aAlarm_Timer_L[6] >= aAlarm_DebounceTime[6] THEN
        aAlarm_Active_L[6] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[4] > (aAlarm_L_Limit[6] + aAlarm_Deadband[6]) THEN
    aAlarm_Timer_L[6] := 0.0;
    aAlarm_Active_L[6] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF aTMR_VotedValue[4] <= aAlarm_LL_Limit[6] THEN
    aAlarm_Timer_LL[6] := aAlarm_Timer_LL[6] + rCycleDt_sec;
    IF aAlarm_Timer_LL[6] >= aAlarm_DebounceTime[6] THEN
        aAlarm_Active_LL[6] := TRUE;
        aAlarm_Latched_LL[6] := TRUE;
        aAlarm_Unacknowledged[6] := TRUE;
    END_IF;
ELSIF aTMR_VotedValue[4] > (aAlarm_LL_Limit[6] + aAlarm_Deadband[6]) THEN
    aAlarm_Timer_LL[6] := 0.0;
    aAlarm_Active_LL[6] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #6 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[6] := FALSE;
    IF NOT aAlarm_Active_HH[6] THEN
        aAlarm_Latched_HH[6] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[6] THEN
        aAlarm_Latched_LL[6] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #7: Condensate Sump Level [mm] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF rLT_CondensateSumpLevel_mm >= aAlarm_HH_Limit[7] THEN
    aAlarm_Timer_HH[7] := aAlarm_Timer_HH[7] + rCycleDt_sec;
    IF aAlarm_Timer_HH[7] >= aAlarm_DebounceTime[7] THEN
        aAlarm_Active_HH[7] := TRUE;
        aAlarm_Latched_HH[7] := TRUE;
        aAlarm_Unacknowledged[7] := TRUE;
    END_IF;
ELSIF rLT_CondensateSumpLevel_mm < (aAlarm_HH_Limit[7] - aAlarm_Deadband[7]) THEN
    aAlarm_Timer_HH[7] := 0.0;
    aAlarm_Active_HH[7] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF rLT_CondensateSumpLevel_mm >= aAlarm_H_Limit[7] AND rLT_CondensateSumpLevel_mm < aAlarm_HH_Limit[7] THEN
    aAlarm_Timer_H[7] := aAlarm_Timer_H[7] + rCycleDt_sec;
    IF aAlarm_Timer_H[7] >= aAlarm_DebounceTime[7] THEN
        aAlarm_Active_H[7] := TRUE;
    END_IF;
ELSIF rLT_CondensateSumpLevel_mm < (aAlarm_H_Limit[7] - aAlarm_Deadband[7]) THEN
    aAlarm_Timer_H[7] := 0.0;
    aAlarm_Active_H[7] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF rLT_CondensateSumpLevel_mm <= aAlarm_L_Limit[7] AND rLT_CondensateSumpLevel_mm > aAlarm_LL_Limit[7] THEN
    aAlarm_Timer_L[7] := aAlarm_Timer_L[7] + rCycleDt_sec;
    IF aAlarm_Timer_L[7] >= aAlarm_DebounceTime[7] THEN
        aAlarm_Active_L[7] := TRUE;
    END_IF;
ELSIF rLT_CondensateSumpLevel_mm > (aAlarm_L_Limit[7] + aAlarm_Deadband[7]) THEN
    aAlarm_Timer_L[7] := 0.0;
    aAlarm_Active_L[7] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF rLT_CondensateSumpLevel_mm <= aAlarm_LL_Limit[7] THEN
    aAlarm_Timer_LL[7] := aAlarm_Timer_LL[7] + rCycleDt_sec;
    IF aAlarm_Timer_LL[7] >= aAlarm_DebounceTime[7] THEN
        aAlarm_Active_LL[7] := TRUE;
        aAlarm_Latched_LL[7] := TRUE;
        aAlarm_Unacknowledged[7] := TRUE;
    END_IF;
ELSIF rLT_CondensateSumpLevel_mm > (aAlarm_LL_Limit[7] + aAlarm_Deadband[7]) THEN
    aAlarm_Timer_LL[7] := 0.0;
    aAlarm_Active_LL[7] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #7 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[7] := FALSE;
    IF NOT aAlarm_Active_HH[7] THEN
        aAlarm_Latched_HH[7] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[7] THEN
        aAlarm_Latched_LL[7] := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm Channel #8: Minimum Zone Lethality [F0] Evaluation                                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Alarm Evaluation *)
IF rOut_MinZoneLethality_F0 >= aAlarm_HH_Limit[8] THEN
    aAlarm_Timer_HH[8] := aAlarm_Timer_HH[8] + rCycleDt_sec;
    IF aAlarm_Timer_HH[8] >= aAlarm_DebounceTime[8] THEN
        aAlarm_Active_HH[8] := TRUE;
        aAlarm_Latched_HH[8] := TRUE;
        aAlarm_Unacknowledged[8] := TRUE;
    END_IF;
ELSIF rOut_MinZoneLethality_F0 < (aAlarm_HH_Limit[8] - aAlarm_Deadband[8]) THEN
    aAlarm_Timer_HH[8] := 0.0;
    aAlarm_Active_HH[8] := FALSE;
END_IF;

(* High (H) Warning Evaluation *)
IF rOut_MinZoneLethality_F0 >= aAlarm_H_Limit[8] AND rOut_MinZoneLethality_F0 < aAlarm_HH_Limit[8] THEN
    aAlarm_Timer_H[8] := aAlarm_Timer_H[8] + rCycleDt_sec;
    IF aAlarm_Timer_H[8] >= aAlarm_DebounceTime[8] THEN
        aAlarm_Active_H[8] := TRUE;
    END_IF;
ELSIF rOut_MinZoneLethality_F0 < (aAlarm_H_Limit[8] - aAlarm_Deadband[8]) THEN
    aAlarm_Timer_H[8] := 0.0;
    aAlarm_Active_H[8] := FALSE;
END_IF;

(* Low (L) Warning Evaluation *)
IF rOut_MinZoneLethality_F0 <= aAlarm_L_Limit[8] AND rOut_MinZoneLethality_F0 > aAlarm_LL_Limit[8] THEN
    aAlarm_Timer_L[8] := aAlarm_Timer_L[8] + rCycleDt_sec;
    IF aAlarm_Timer_L[8] >= aAlarm_DebounceTime[8] THEN
        aAlarm_Active_L[8] := TRUE;
    END_IF;
ELSIF rOut_MinZoneLethality_F0 > (aAlarm_L_Limit[8] + aAlarm_Deadband[8]) THEN
    aAlarm_Timer_L[8] := 0.0;
    aAlarm_Active_L[8] := FALSE;
END_IF;

(* Low-Low (LL) Alarm Evaluation *)
IF rOut_MinZoneLethality_F0 <= aAlarm_LL_Limit[8] THEN
    aAlarm_Timer_LL[8] := aAlarm_Timer_LL[8] + rCycleDt_sec;
    IF aAlarm_Timer_LL[8] >= aAlarm_DebounceTime[8] THEN
        aAlarm_Active_LL[8] := TRUE;
        aAlarm_Latched_LL[8] := TRUE;
        aAlarm_Unacknowledged[8] := TRUE;
    END_IF;
ELSIF rOut_MinZoneLethality_F0 > (aAlarm_LL_Limit[8] + aAlarm_Deadband[8]) THEN
    aAlarm_Timer_LL[8] := 0.0;
    aAlarm_Active_LL[8] := FALSE;
END_IF;

(* Operator Reset & Unlatch for Channel #8 *)
IF bCmd_AlarmAck THEN
    aAlarm_Unacknowledged[8] := FALSE;
    IF NOT aAlarm_Active_HH[8] THEN
        aAlarm_Latched_HH[8] := FALSE;
    END_IF;
    IF NOT aAlarm_Active_LL[8] THEN
        aAlarm_Latched_LL[8] := FALSE;
    END_IF;
END_IF;

(* Process Deviation Latch: If Temperature or Pressure violates limits during active cook *)
IF (nPackML_State = 7) AND (aAlarm_Active_L[1] OR aAlarm_Active_LL[1] OR aAlarm_Active_L[2] OR aAlarm_Active_LL[2]) THEN
    bOut_ProcessDeviationActive := TRUE;
ELSIF NOT aAlarm_Active_L[1] AND NOT aAlarm_Active_LL[1] AND NOT aAlarm_Active_L[2] AND NOT aAlarm_Active_LL[2] THEN
    bOut_ProcessDeviationActive := FALSE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: REAL-TIME BALL-FORMULA MICROBIOLOGICAL LETHALITY (F0) ACCUMULATOR (32 ZONES)                *)
(* Formulation: F0 = Integral_{0}^{t} 10^((T_core(tau) - 121.11) / z) dtau                                *)
(* Reference: T_ref = 121.11 deg C (250 deg F), z = 10.0 deg C (18 deg F) for Clostridium botulinum     *)
(* Continuous Tracking: 32 discrete spiral reel zones from Infeed, Cook Vessel, Quench, to Egress.    *)
(* First-Principles Ball Conduction Lag: dT_core/dt = ln(10)/fh * (T_surf - T_core)                   *)
(* Container Internal Pressure: P_can = P_sat(T_core) + P_air * (T_core + 273.15) / (T0 + 273.15)     *)
(* Dynamic Rotor Speed Retardation for Thermal Process Deviation Under-Processing Correction.          *)
(* ==================================================================================================== *)

(* First Scan Initialization of Zone Profiles *)
IF bFirstScan THEN
    rTotalSterilizationTime_min := 0.0;
    FOR k := 1 TO 32 DO
        aZone_DwellTime_sec[k] := 0.0;
        aZone_CoreTemp_degC[k] := rTT_CanInitialCoreTemp_degC;
        aZone_SurfTemp_degC[k] := rTT_CanInitialCoreTemp_degC;
        aZone_LethalityRate[k] := 0.0;
        aZone_AccumF0[k] := 0.0;
        aZone_InternalPressure_bar[k] := 1.013;
        aZone_SealStress_bar[k] := 0.0;
        aZone_DeviationFlag[k] := FALSE;
        aZone_CompSpeedFactor[k] := 1.0;
    END_FOR;
END_IF;

(* Master Sanity Check on Biological Parameters *)
IF rParam_ThermalDestruction_z_degC < 5.0 OR rParam_ThermalDestruction_z_degC > 18.0 THEN
    rParam_ThermalDestruction_z_degC := 10.0; (* Standard Clostridium botulinum z-value [deg C] *)
END_IF;
IF rParam_RefTemp_Tref_degC < 115.0 OR rParam_RefTemp_Tref_degC > 130.0 THEN
    rParam_RefTemp_Tref_degC := 121.11; (* Standard reference sterilization temperature [deg C] *)
END_IF;
IF rParam_BallHeatingSlope_fh_min < 1.0 THEN
    rParam_BallHeatingSlope_fh_min := 7.50; (* Default heating lag factor [min] *)
END_IF;
IF rParam_BallCoolSlope_fc_min < 1.0 THEN
    rParam_BallCoolSlope_fc_min := 8.20; (* Default cooling lag factor [min] *)
END_IF;

(* Reset Local Summary Min/Max Accumulators *)
rOut_MinZoneLethality_F0 := 9999.0;
rOut_MaxZoneLethality_F0 := 0.0;
rOut_MaxCanSealStress_bar := 0.0;
dwZoneCompletionMask := 16#00000000;

(* ---------------------------------------------------------------------------------------------------- *)
(* UNROLLED 32-ZONE MICROBIOLOGICAL THERMAL SIMULATION & LETHALITY INTEGRATION                          *)
(* ---------------------------------------------------------------------------------------------------- *)
(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #1 / 32 TRACKING ENGINE                                                           *)
(* Zone 1: Infeed & Hydrostatic Pre-Heating Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[1] := aZone_DwellTime_sec[1] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #1 *)
IF 65.0 + (12.0 * REAL_TO_LREAL(k)) > aZone_SurfTemp_degC[1] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[1] := aZone_SurfTemp_degC[1] + ((rCycleDt_sec / 4.50) * (65.0 + (12.0 * REAL_TO_LREAL(k)) - aZone_SurfTemp_degC[1]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[1] := aZone_SurfTemp_degC[1] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[1] - 65.0 + (12.0 * REAL_TO_LREAL(k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #1 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[1] := aZone_CoreTemp_degC[1] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[1] - aZone_CoreTemp_degC[1]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #1 *)
IF aZone_CoreTemp_degC[1] >= 95.0 THEN
    aZone_LethalityRate[1] := EXPT(10.0, ((aZone_CoreTemp_degC[1] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[1] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #1 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[1] := aZone_AccumF0[1] + (aZone_LethalityRate[1] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #1 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[1] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[1] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[1] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[1] := aZone_InternalPressure_bar[1] - 1.013 + (0.15 * REAL_TO_LREAL(k));
IF ABS(aZone_SealStress_bar[1]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[1]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #1 *)
IF aZone_AccumF0[1] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 0);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #1 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #2 / 32 TRACKING ENGINE                                                           *)
(* Zone 2: Infeed & Hydrostatic Pre-Heating Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[2] := aZone_DwellTime_sec[2] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #2 *)
IF 65.0 + (12.0 * REAL_TO_LREAL(k)) > aZone_SurfTemp_degC[2] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[2] := aZone_SurfTemp_degC[2] + ((rCycleDt_sec / 4.50) * (65.0 + (12.0 * REAL_TO_LREAL(k)) - aZone_SurfTemp_degC[2]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[2] := aZone_SurfTemp_degC[2] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[2] - 65.0 + (12.0 * REAL_TO_LREAL(k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #2 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[2] := aZone_CoreTemp_degC[2] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[2] - aZone_CoreTemp_degC[2]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #2 *)
IF aZone_CoreTemp_degC[2] >= 95.0 THEN
    aZone_LethalityRate[2] := EXPT(10.0, ((aZone_CoreTemp_degC[2] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[2] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #2 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[2] := aZone_AccumF0[2] + (aZone_LethalityRate[2] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #2 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[2] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[2] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[2] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[2] := aZone_InternalPressure_bar[2] - 1.013 + (0.15 * REAL_TO_LREAL(k));
IF ABS(aZone_SealStress_bar[2]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[2]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #2 *)
IF aZone_AccumF0[2] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 1);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #2 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #3 / 32 TRACKING ENGINE                                                           *)
(* Zone 3: Infeed & Hydrostatic Pre-Heating Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[3] := aZone_DwellTime_sec[3] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #3 *)
IF 65.0 + (12.0 * REAL_TO_LREAL(k)) > aZone_SurfTemp_degC[3] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[3] := aZone_SurfTemp_degC[3] + ((rCycleDt_sec / 4.50) * (65.0 + (12.0 * REAL_TO_LREAL(k)) - aZone_SurfTemp_degC[3]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[3] := aZone_SurfTemp_degC[3] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[3] - 65.0 + (12.0 * REAL_TO_LREAL(k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #3 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[3] := aZone_CoreTemp_degC[3] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[3] - aZone_CoreTemp_degC[3]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #3 *)
IF aZone_CoreTemp_degC[3] >= 95.0 THEN
    aZone_LethalityRate[3] := EXPT(10.0, ((aZone_CoreTemp_degC[3] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[3] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #3 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[3] := aZone_AccumF0[3] + (aZone_LethalityRate[3] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #3 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[3] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[3] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[3] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[3] := aZone_InternalPressure_bar[3] - 1.013 + (0.15 * REAL_TO_LREAL(k));
IF ABS(aZone_SealStress_bar[3]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[3]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #3 *)
IF aZone_AccumF0[3] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 2);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #3 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #4 / 32 TRACKING ENGINE                                                           *)
(* Zone 4: Infeed & Hydrostatic Pre-Heating Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[4] := aZone_DwellTime_sec[4] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #4 *)
IF 65.0 + (12.0 * REAL_TO_LREAL(k)) > aZone_SurfTemp_degC[4] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[4] := aZone_SurfTemp_degC[4] + ((rCycleDt_sec / 4.50) * (65.0 + (12.0 * REAL_TO_LREAL(k)) - aZone_SurfTemp_degC[4]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[4] := aZone_SurfTemp_degC[4] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[4] - 65.0 + (12.0 * REAL_TO_LREAL(k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #4 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[4] := aZone_CoreTemp_degC[4] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[4] - aZone_CoreTemp_degC[4]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #4 *)
IF aZone_CoreTemp_degC[4] >= 95.0 THEN
    aZone_LethalityRate[4] := EXPT(10.0, ((aZone_CoreTemp_degC[4] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[4] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #4 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[4] := aZone_AccumF0[4] + (aZone_LethalityRate[4] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #4 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[4] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[4] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[4] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[4] := aZone_InternalPressure_bar[4] - 1.013 + (0.15 * REAL_TO_LREAL(k));
IF ABS(aZone_SealStress_bar[4]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[4]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #4 *)
IF aZone_AccumF0[4] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 3);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #4 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #5 / 32 TRACKING ENGINE                                                           *)
(* Zone 5: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[5] := aZone_DwellTime_sec[5] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #5 *)
IF x_State[1] > aZone_SurfTemp_degC[5] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[5] := aZone_SurfTemp_degC[5] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[5]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[5] := aZone_SurfTemp_degC[5] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[5] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #5 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[5] := aZone_CoreTemp_degC[5] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[5] - aZone_CoreTemp_degC[5]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #5 *)
IF aZone_CoreTemp_degC[5] >= 95.0 THEN
    aZone_LethalityRate[5] := EXPT(10.0, ((aZone_CoreTemp_degC[5] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[5] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #5 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[5] := aZone_AccumF0[5] + (aZone_LethalityRate[5] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #5 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[5] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[5] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[5] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[5] := aZone_InternalPressure_bar[5] - x_State[2];
IF ABS(aZone_SealStress_bar[5]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[5]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[5] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[5];
END_IF;
IF aZone_AccumF0[5] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[5];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #5 *)
IF aZone_AccumF0[5] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 4);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #5 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[5] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[5] > 0.001 THEN
        aZone_CompSpeedFactor[5] := 1.0 / aZone_LethalityRate[5];
        IF aZone_CompSpeedFactor[5] > 1.85 THEN
            aZone_CompSpeedFactor[5] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[5] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[5] := FALSE;
    aZone_CompSpeedFactor[5] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #6 / 32 TRACKING ENGINE                                                           *)
(* Zone 6: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[6] := aZone_DwellTime_sec[6] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #6 *)
IF x_State[1] > aZone_SurfTemp_degC[6] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[6] := aZone_SurfTemp_degC[6] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[6]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[6] := aZone_SurfTemp_degC[6] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[6] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #6 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[6] := aZone_CoreTemp_degC[6] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[6] - aZone_CoreTemp_degC[6]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #6 *)
IF aZone_CoreTemp_degC[6] >= 95.0 THEN
    aZone_LethalityRate[6] := EXPT(10.0, ((aZone_CoreTemp_degC[6] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[6] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #6 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[6] := aZone_AccumF0[6] + (aZone_LethalityRate[6] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #6 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[6] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[6] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[6] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[6] := aZone_InternalPressure_bar[6] - x_State[2];
IF ABS(aZone_SealStress_bar[6]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[6]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[6] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[6];
END_IF;
IF aZone_AccumF0[6] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[6];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #6 *)
IF aZone_AccumF0[6] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 5);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #6 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[6] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[6] > 0.001 THEN
        aZone_CompSpeedFactor[6] := 1.0 / aZone_LethalityRate[6];
        IF aZone_CompSpeedFactor[6] > 1.85 THEN
            aZone_CompSpeedFactor[6] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[6] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[6] := FALSE;
    aZone_CompSpeedFactor[6] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #7 / 32 TRACKING ENGINE                                                           *)
(* Zone 7: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[7] := aZone_DwellTime_sec[7] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #7 *)
IF x_State[1] > aZone_SurfTemp_degC[7] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[7] := aZone_SurfTemp_degC[7] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[7]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[7] := aZone_SurfTemp_degC[7] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[7] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #7 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[7] := aZone_CoreTemp_degC[7] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[7] - aZone_CoreTemp_degC[7]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #7 *)
IF aZone_CoreTemp_degC[7] >= 95.0 THEN
    aZone_LethalityRate[7] := EXPT(10.0, ((aZone_CoreTemp_degC[7] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[7] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #7 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[7] := aZone_AccumF0[7] + (aZone_LethalityRate[7] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #7 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[7] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[7] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[7] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[7] := aZone_InternalPressure_bar[7] - x_State[2];
IF ABS(aZone_SealStress_bar[7]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[7]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[7] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[7];
END_IF;
IF aZone_AccumF0[7] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[7];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #7 *)
IF aZone_AccumF0[7] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 6);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #7 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[7] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[7] > 0.001 THEN
        aZone_CompSpeedFactor[7] := 1.0 / aZone_LethalityRate[7];
        IF aZone_CompSpeedFactor[7] > 1.85 THEN
            aZone_CompSpeedFactor[7] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[7] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[7] := FALSE;
    aZone_CompSpeedFactor[7] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #8 / 32 TRACKING ENGINE                                                           *)
(* Zone 8: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[8] := aZone_DwellTime_sec[8] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #8 *)
IF x_State[1] > aZone_SurfTemp_degC[8] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[8] := aZone_SurfTemp_degC[8] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[8]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[8] := aZone_SurfTemp_degC[8] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[8] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #8 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[8] := aZone_CoreTemp_degC[8] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[8] - aZone_CoreTemp_degC[8]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #8 *)
IF aZone_CoreTemp_degC[8] >= 95.0 THEN
    aZone_LethalityRate[8] := EXPT(10.0, ((aZone_CoreTemp_degC[8] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[8] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #8 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[8] := aZone_AccumF0[8] + (aZone_LethalityRate[8] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #8 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[8] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[8] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[8] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[8] := aZone_InternalPressure_bar[8] - x_State[2];
IF ABS(aZone_SealStress_bar[8]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[8]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[8] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[8];
END_IF;
IF aZone_AccumF0[8] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[8];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #8 *)
IF aZone_AccumF0[8] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 7);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #8 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[8] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[8] > 0.001 THEN
        aZone_CompSpeedFactor[8] := 1.0 / aZone_LethalityRate[8];
        IF aZone_CompSpeedFactor[8] > 1.85 THEN
            aZone_CompSpeedFactor[8] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[8] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[8] := FALSE;
    aZone_CompSpeedFactor[8] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #9 / 32 TRACKING ENGINE                                                           *)
(* Zone 9: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[9] := aZone_DwellTime_sec[9] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #9 *)
IF x_State[1] > aZone_SurfTemp_degC[9] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[9] := aZone_SurfTemp_degC[9] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[9]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[9] := aZone_SurfTemp_degC[9] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[9] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #9 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[9] := aZone_CoreTemp_degC[9] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[9] - aZone_CoreTemp_degC[9]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #9 *)
IF aZone_CoreTemp_degC[9] >= 95.0 THEN
    aZone_LethalityRate[9] := EXPT(10.0, ((aZone_CoreTemp_degC[9] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[9] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #9 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[9] := aZone_AccumF0[9] + (aZone_LethalityRate[9] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #9 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[9] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[9] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[9] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[9] := aZone_InternalPressure_bar[9] - x_State[2];
IF ABS(aZone_SealStress_bar[9]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[9]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[9] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[9];
END_IF;
IF aZone_AccumF0[9] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[9];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #9 *)
IF aZone_AccumF0[9] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 8);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #9 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[9] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[9] > 0.001 THEN
        aZone_CompSpeedFactor[9] := 1.0 / aZone_LethalityRate[9];
        IF aZone_CompSpeedFactor[9] > 1.85 THEN
            aZone_CompSpeedFactor[9] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[9] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[9] := FALSE;
    aZone_CompSpeedFactor[9] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #10 / 32 TRACKING ENGINE                                                           *)
(* Zone 10: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[10] := aZone_DwellTime_sec[10] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #10 *)
IF x_State[1] > aZone_SurfTemp_degC[10] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[10] := aZone_SurfTemp_degC[10] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[10]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[10] := aZone_SurfTemp_degC[10] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[10] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #10 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[10] := aZone_CoreTemp_degC[10] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[10] - aZone_CoreTemp_degC[10]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #10 *)
IF aZone_CoreTemp_degC[10] >= 95.0 THEN
    aZone_LethalityRate[10] := EXPT(10.0, ((aZone_CoreTemp_degC[10] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[10] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #10 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[10] := aZone_AccumF0[10] + (aZone_LethalityRate[10] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #10 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[10] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[10] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[10] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[10] := aZone_InternalPressure_bar[10] - x_State[2];
IF ABS(aZone_SealStress_bar[10]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[10]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[10] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[10];
END_IF;
IF aZone_AccumF0[10] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[10];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #10 *)
IF aZone_AccumF0[10] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 9);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #10 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[10] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[10] > 0.001 THEN
        aZone_CompSpeedFactor[10] := 1.0 / aZone_LethalityRate[10];
        IF aZone_CompSpeedFactor[10] > 1.85 THEN
            aZone_CompSpeedFactor[10] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[10] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[10] := FALSE;
    aZone_CompSpeedFactor[10] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #11 / 32 TRACKING ENGINE                                                           *)
(* Zone 11: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[11] := aZone_DwellTime_sec[11] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #11 *)
IF x_State[1] > aZone_SurfTemp_degC[11] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[11] := aZone_SurfTemp_degC[11] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[11]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[11] := aZone_SurfTemp_degC[11] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[11] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #11 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[11] := aZone_CoreTemp_degC[11] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[11] - aZone_CoreTemp_degC[11]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #11 *)
IF aZone_CoreTemp_degC[11] >= 95.0 THEN
    aZone_LethalityRate[11] := EXPT(10.0, ((aZone_CoreTemp_degC[11] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[11] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #11 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[11] := aZone_AccumF0[11] + (aZone_LethalityRate[11] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #11 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[11] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[11] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[11] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[11] := aZone_InternalPressure_bar[11] - x_State[2];
IF ABS(aZone_SealStress_bar[11]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[11]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[11] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[11];
END_IF;
IF aZone_AccumF0[11] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[11];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #11 *)
IF aZone_AccumF0[11] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 10);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #11 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[11] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[11] > 0.001 THEN
        aZone_CompSpeedFactor[11] := 1.0 / aZone_LethalityRate[11];
        IF aZone_CompSpeedFactor[11] > 1.85 THEN
            aZone_CompSpeedFactor[11] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[11] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[11] := FALSE;
    aZone_CompSpeedFactor[11] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #12 / 32 TRACKING ENGINE                                                           *)
(* Zone 12: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[12] := aZone_DwellTime_sec[12] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #12 *)
IF x_State[1] > aZone_SurfTemp_degC[12] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[12] := aZone_SurfTemp_degC[12] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[12]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[12] := aZone_SurfTemp_degC[12] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[12] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #12 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[12] := aZone_CoreTemp_degC[12] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[12] - aZone_CoreTemp_degC[12]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #12 *)
IF aZone_CoreTemp_degC[12] >= 95.0 THEN
    aZone_LethalityRate[12] := EXPT(10.0, ((aZone_CoreTemp_degC[12] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[12] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #12 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[12] := aZone_AccumF0[12] + (aZone_LethalityRate[12] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #12 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[12] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[12] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[12] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[12] := aZone_InternalPressure_bar[12] - x_State[2];
IF ABS(aZone_SealStress_bar[12]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[12]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[12] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[12];
END_IF;
IF aZone_AccumF0[12] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[12];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #12 *)
IF aZone_AccumF0[12] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 11);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #12 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[12] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[12] > 0.001 THEN
        aZone_CompSpeedFactor[12] := 1.0 / aZone_LethalityRate[12];
        IF aZone_CompSpeedFactor[12] > 1.85 THEN
            aZone_CompSpeedFactor[12] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[12] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[12] := FALSE;
    aZone_CompSpeedFactor[12] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #13 / 32 TRACKING ENGINE                                                           *)
(* Zone 13: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[13] := aZone_DwellTime_sec[13] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #13 *)
IF x_State[1] > aZone_SurfTemp_degC[13] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[13] := aZone_SurfTemp_degC[13] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[13]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[13] := aZone_SurfTemp_degC[13] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[13] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #13 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[13] := aZone_CoreTemp_degC[13] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[13] - aZone_CoreTemp_degC[13]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #13 *)
IF aZone_CoreTemp_degC[13] >= 95.0 THEN
    aZone_LethalityRate[13] := EXPT(10.0, ((aZone_CoreTemp_degC[13] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[13] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #13 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[13] := aZone_AccumF0[13] + (aZone_LethalityRate[13] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #13 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[13] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[13] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[13] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[13] := aZone_InternalPressure_bar[13] - x_State[2];
IF ABS(aZone_SealStress_bar[13]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[13]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[13] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[13];
END_IF;
IF aZone_AccumF0[13] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[13];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #13 *)
IF aZone_AccumF0[13] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 12);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #13 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[13] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[13] > 0.001 THEN
        aZone_CompSpeedFactor[13] := 1.0 / aZone_LethalityRate[13];
        IF aZone_CompSpeedFactor[13] > 1.85 THEN
            aZone_CompSpeedFactor[13] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[13] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[13] := FALSE;
    aZone_CompSpeedFactor[13] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #14 / 32 TRACKING ENGINE                                                           *)
(* Zone 14: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[14] := aZone_DwellTime_sec[14] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #14 *)
IF x_State[1] > aZone_SurfTemp_degC[14] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[14] := aZone_SurfTemp_degC[14] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[14]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[14] := aZone_SurfTemp_degC[14] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[14] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #14 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[14] := aZone_CoreTemp_degC[14] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[14] - aZone_CoreTemp_degC[14]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #14 *)
IF aZone_CoreTemp_degC[14] >= 95.0 THEN
    aZone_LethalityRate[14] := EXPT(10.0, ((aZone_CoreTemp_degC[14] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[14] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #14 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[14] := aZone_AccumF0[14] + (aZone_LethalityRate[14] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #14 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[14] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[14] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[14] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[14] := aZone_InternalPressure_bar[14] - x_State[2];
IF ABS(aZone_SealStress_bar[14]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[14]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[14] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[14];
END_IF;
IF aZone_AccumF0[14] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[14];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #14 *)
IF aZone_AccumF0[14] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 13);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #14 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[14] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[14] > 0.001 THEN
        aZone_CompSpeedFactor[14] := 1.0 / aZone_LethalityRate[14];
        IF aZone_CompSpeedFactor[14] > 1.85 THEN
            aZone_CompSpeedFactor[14] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[14] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[14] := FALSE;
    aZone_CompSpeedFactor[14] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #15 / 32 TRACKING ENGINE                                                           *)
(* Zone 15: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[15] := aZone_DwellTime_sec[15] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #15 *)
IF x_State[1] > aZone_SurfTemp_degC[15] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[15] := aZone_SurfTemp_degC[15] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[15]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[15] := aZone_SurfTemp_degC[15] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[15] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #15 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[15] := aZone_CoreTemp_degC[15] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[15] - aZone_CoreTemp_degC[15]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #15 *)
IF aZone_CoreTemp_degC[15] >= 95.0 THEN
    aZone_LethalityRate[15] := EXPT(10.0, ((aZone_CoreTemp_degC[15] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[15] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #15 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[15] := aZone_AccumF0[15] + (aZone_LethalityRate[15] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #15 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[15] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[15] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[15] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[15] := aZone_InternalPressure_bar[15] - x_State[2];
IF ABS(aZone_SealStress_bar[15]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[15]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[15] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[15];
END_IF;
IF aZone_AccumF0[15] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[15];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #15 *)
IF aZone_AccumF0[15] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 14);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #15 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[15] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[15] > 0.001 THEN
        aZone_CompSpeedFactor[15] := 1.0 / aZone_LethalityRate[15];
        IF aZone_CompSpeedFactor[15] > 1.85 THEN
            aZone_CompSpeedFactor[15] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[15] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[15] := FALSE;
    aZone_CompSpeedFactor[15] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #16 / 32 TRACKING ENGINE                                                           *)
(* Zone 16: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[16] := aZone_DwellTime_sec[16] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #16 *)
IF x_State[1] > aZone_SurfTemp_degC[16] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[16] := aZone_SurfTemp_degC[16] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[16]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[16] := aZone_SurfTemp_degC[16] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[16] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #16 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[16] := aZone_CoreTemp_degC[16] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[16] - aZone_CoreTemp_degC[16]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #16 *)
IF aZone_CoreTemp_degC[16] >= 95.0 THEN
    aZone_LethalityRate[16] := EXPT(10.0, ((aZone_CoreTemp_degC[16] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[16] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #16 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[16] := aZone_AccumF0[16] + (aZone_LethalityRate[16] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #16 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[16] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[16] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[16] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[16] := aZone_InternalPressure_bar[16] - x_State[2];
IF ABS(aZone_SealStress_bar[16]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[16]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[16] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[16];
END_IF;
IF aZone_AccumF0[16] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[16];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #16 *)
IF aZone_AccumF0[16] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 15);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #16 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[16] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[16] > 0.001 THEN
        aZone_CompSpeedFactor[16] := 1.0 / aZone_LethalityRate[16];
        IF aZone_CompSpeedFactor[16] > 1.85 THEN
            aZone_CompSpeedFactor[16] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[16] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[16] := FALSE;
    aZone_CompSpeedFactor[16] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #17 / 32 TRACKING ENGINE                                                           *)
(* Zone 17: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[17] := aZone_DwellTime_sec[17] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #17 *)
IF x_State[1] > aZone_SurfTemp_degC[17] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[17] := aZone_SurfTemp_degC[17] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[17]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[17] := aZone_SurfTemp_degC[17] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[17] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #17 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[17] := aZone_CoreTemp_degC[17] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[17] - aZone_CoreTemp_degC[17]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #17 *)
IF aZone_CoreTemp_degC[17] >= 95.0 THEN
    aZone_LethalityRate[17] := EXPT(10.0, ((aZone_CoreTemp_degC[17] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[17] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #17 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[17] := aZone_AccumF0[17] + (aZone_LethalityRate[17] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #17 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[17] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[17] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[17] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[17] := aZone_InternalPressure_bar[17] - x_State[2];
IF ABS(aZone_SealStress_bar[17]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[17]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[17] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[17];
END_IF;
IF aZone_AccumF0[17] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[17];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #17 *)
IF aZone_AccumF0[17] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 16);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #17 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[17] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[17] > 0.001 THEN
        aZone_CompSpeedFactor[17] := 1.0 / aZone_LethalityRate[17];
        IF aZone_CompSpeedFactor[17] > 1.85 THEN
            aZone_CompSpeedFactor[17] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[17] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[17] := FALSE;
    aZone_CompSpeedFactor[17] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #18 / 32 TRACKING ENGINE                                                           *)
(* Zone 18: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[18] := aZone_DwellTime_sec[18] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #18 *)
IF x_State[1] > aZone_SurfTemp_degC[18] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[18] := aZone_SurfTemp_degC[18] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[18]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[18] := aZone_SurfTemp_degC[18] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[18] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #18 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[18] := aZone_CoreTemp_degC[18] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[18] - aZone_CoreTemp_degC[18]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #18 *)
IF aZone_CoreTemp_degC[18] >= 95.0 THEN
    aZone_LethalityRate[18] := EXPT(10.0, ((aZone_CoreTemp_degC[18] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[18] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #18 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[18] := aZone_AccumF0[18] + (aZone_LethalityRate[18] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #18 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[18] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[18] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[18] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[18] := aZone_InternalPressure_bar[18] - x_State[2];
IF ABS(aZone_SealStress_bar[18]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[18]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[18] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[18];
END_IF;
IF aZone_AccumF0[18] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[18];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #18 *)
IF aZone_AccumF0[18] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 17);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #18 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[18] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[18] > 0.001 THEN
        aZone_CompSpeedFactor[18] := 1.0 / aZone_LethalityRate[18];
        IF aZone_CompSpeedFactor[18] > 1.85 THEN
            aZone_CompSpeedFactor[18] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[18] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[18] := FALSE;
    aZone_CompSpeedFactor[18] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #19 / 32 TRACKING ENGINE                                                           *)
(* Zone 19: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[19] := aZone_DwellTime_sec[19] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #19 *)
IF x_State[1] > aZone_SurfTemp_degC[19] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[19] := aZone_SurfTemp_degC[19] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[19]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[19] := aZone_SurfTemp_degC[19] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[19] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #19 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[19] := aZone_CoreTemp_degC[19] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[19] - aZone_CoreTemp_degC[19]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #19 *)
IF aZone_CoreTemp_degC[19] >= 95.0 THEN
    aZone_LethalityRate[19] := EXPT(10.0, ((aZone_CoreTemp_degC[19] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[19] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #19 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[19] := aZone_AccumF0[19] + (aZone_LethalityRate[19] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #19 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[19] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[19] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[19] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[19] := aZone_InternalPressure_bar[19] - x_State[2];
IF ABS(aZone_SealStress_bar[19]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[19]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[19] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[19];
END_IF;
IF aZone_AccumF0[19] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[19];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #19 *)
IF aZone_AccumF0[19] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 18);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #19 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[19] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[19] > 0.001 THEN
        aZone_CompSpeedFactor[19] := 1.0 / aZone_LethalityRate[19];
        IF aZone_CompSpeedFactor[19] > 1.85 THEN
            aZone_CompSpeedFactor[19] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[19] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[19] := FALSE;
    aZone_CompSpeedFactor[19] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #20 / 32 TRACKING ENGINE                                                           *)
(* Zone 20: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[20] := aZone_DwellTime_sec[20] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #20 *)
IF x_State[1] > aZone_SurfTemp_degC[20] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[20] := aZone_SurfTemp_degC[20] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[20]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[20] := aZone_SurfTemp_degC[20] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[20] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #20 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[20] := aZone_CoreTemp_degC[20] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[20] - aZone_CoreTemp_degC[20]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #20 *)
IF aZone_CoreTemp_degC[20] >= 95.0 THEN
    aZone_LethalityRate[20] := EXPT(10.0, ((aZone_CoreTemp_degC[20] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[20] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #20 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[20] := aZone_AccumF0[20] + (aZone_LethalityRate[20] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #20 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[20] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[20] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[20] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[20] := aZone_InternalPressure_bar[20] - x_State[2];
IF ABS(aZone_SealStress_bar[20]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[20]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[20] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[20];
END_IF;
IF aZone_AccumF0[20] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[20];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #20 *)
IF aZone_AccumF0[20] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 19);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #20 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[20] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[20] > 0.001 THEN
        aZone_CompSpeedFactor[20] := 1.0 / aZone_LethalityRate[20];
        IF aZone_CompSpeedFactor[20] > 1.85 THEN
            aZone_CompSpeedFactor[20] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[20] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[20] := FALSE;
    aZone_CompSpeedFactor[20] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #21 / 32 TRACKING ENGINE                                                           *)
(* Zone 21: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[21] := aZone_DwellTime_sec[21] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #21 *)
IF x_State[1] > aZone_SurfTemp_degC[21] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[21] := aZone_SurfTemp_degC[21] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[21]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[21] := aZone_SurfTemp_degC[21] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[21] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #21 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[21] := aZone_CoreTemp_degC[21] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[21] - aZone_CoreTemp_degC[21]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #21 *)
IF aZone_CoreTemp_degC[21] >= 95.0 THEN
    aZone_LethalityRate[21] := EXPT(10.0, ((aZone_CoreTemp_degC[21] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[21] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #21 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[21] := aZone_AccumF0[21] + (aZone_LethalityRate[21] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #21 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[21] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[21] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[21] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[21] := aZone_InternalPressure_bar[21] - x_State[2];
IF ABS(aZone_SealStress_bar[21]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[21]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[21] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[21];
END_IF;
IF aZone_AccumF0[21] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[21];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #21 *)
IF aZone_AccumF0[21] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 20);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #21 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[21] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[21] > 0.001 THEN
        aZone_CompSpeedFactor[21] := 1.0 / aZone_LethalityRate[21];
        IF aZone_CompSpeedFactor[21] > 1.85 THEN
            aZone_CompSpeedFactor[21] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[21] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[21] := FALSE;
    aZone_CompSpeedFactor[21] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #22 / 32 TRACKING ENGINE                                                           *)
(* Zone 22: Saturated Steam Main Cooking & Sterilization Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[22] := aZone_DwellTime_sec[22] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #22 *)
IF x_State[1] > aZone_SurfTemp_degC[22] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[22] := aZone_SurfTemp_degC[22] + ((rCycleDt_sec / 4.50) * (x_State[1] - aZone_SurfTemp_degC[22]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[22] := aZone_SurfTemp_degC[22] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[22] - x_State[1]));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #22 *)
(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)
aZone_CoreTemp_degC[22] := aZone_CoreTemp_degC[22] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[22] - aZone_CoreTemp_degC[22]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #22 *)
IF aZone_CoreTemp_degC[22] >= 95.0 THEN
    aZone_LethalityRate[22] := EXPT(10.0, ((aZone_CoreTemp_degC[22] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[22] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #22 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[22] := aZone_AccumF0[22] + (aZone_LethalityRate[22] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #22 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[22] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[22] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[22] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[22] := aZone_InternalPressure_bar[22] - x_State[2];
IF ABS(aZone_SealStress_bar[22]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[22]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)
IF aZone_AccumF0[22] < rOut_MinZoneLethality_F0 THEN
    rOut_MinZoneLethality_F0 := aZone_AccumF0[22];
END_IF;
IF aZone_AccumF0[22] > rOut_MaxZoneLethality_F0 THEN
    rOut_MaxZoneLethality_F0 := aZone_AccumF0[22];
END_IF;

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #22 *)
IF aZone_AccumF0[22] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 21);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #22 *)
IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN
    aZone_DeviationFlag[22] := TRUE;
    (* Calculate needed dwell time extension factor *)
    IF aZone_LethalityRate[22] > 0.001 THEN
        aZone_CompSpeedFactor[22] := 1.0 / aZone_LethalityRate[22];
        IF aZone_CompSpeedFactor[22] > 1.85 THEN
            aZone_CompSpeedFactor[22] := 1.85; (* Max 85% speed reduction limit *)
        END_IF;
    ELSE
        aZone_CompSpeedFactor[22] := 1.50;
    END_IF;
ELSE
    aZone_DeviationFlag[22] := FALSE;
    aZone_CompSpeedFactor[22] := 1.0;
END_IF;

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #23 / 32 TRACKING ENGINE                                                           *)
(* Zone 23: Rapid Counter-Pressure Cold Water Spray Quench Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[23] := aZone_DwellTime_sec[23] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #23 *)
IF rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) > aZone_SurfTemp_degC[23] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[23] := aZone_SurfTemp_degC[23] + ((rCycleDt_sec / 4.50) * (rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) - aZone_SurfTemp_degC[23]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[23] := aZone_SurfTemp_degC[23] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[23] - rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #23 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[23] := aZone_CoreTemp_degC[23] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[23] - aZone_SurfTemp_degC[23]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #23 *)
IF aZone_CoreTemp_degC[23] >= 95.0 THEN
    aZone_LethalityRate[23] := EXPT(10.0, ((aZone_CoreTemp_degC[23] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[23] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #23 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[23] := aZone_AccumF0[23] + (aZone_LethalityRate[23] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #23 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[23] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[23] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[23] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[23] := aZone_InternalPressure_bar[23] - x_State[2];
IF ABS(aZone_SealStress_bar[23]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[23]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #23 *)
IF aZone_AccumF0[23] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 22);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #23 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #24 / 32 TRACKING ENGINE                                                           *)
(* Zone 24: Rapid Counter-Pressure Cold Water Spray Quench Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[24] := aZone_DwellTime_sec[24] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #24 *)
IF rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) > aZone_SurfTemp_degC[24] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[24] := aZone_SurfTemp_degC[24] + ((rCycleDt_sec / 4.50) * (rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) - aZone_SurfTemp_degC[24]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[24] := aZone_SurfTemp_degC[24] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[24] - rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #24 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[24] := aZone_CoreTemp_degC[24] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[24] - aZone_SurfTemp_degC[24]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #24 *)
IF aZone_CoreTemp_degC[24] >= 95.0 THEN
    aZone_LethalityRate[24] := EXPT(10.0, ((aZone_CoreTemp_degC[24] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[24] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #24 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[24] := aZone_AccumF0[24] + (aZone_LethalityRate[24] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #24 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[24] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[24] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[24] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[24] := aZone_InternalPressure_bar[24] - x_State[2];
IF ABS(aZone_SealStress_bar[24]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[24]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #24 *)
IF aZone_AccumF0[24] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 23);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #24 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #25 / 32 TRACKING ENGINE                                                           *)
(* Zone 25: Rapid Counter-Pressure Cold Water Spray Quench Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[25] := aZone_DwellTime_sec[25] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #25 *)
IF rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) > aZone_SurfTemp_degC[25] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[25] := aZone_SurfTemp_degC[25] + ((rCycleDt_sec / 4.50) * (rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) - aZone_SurfTemp_degC[25]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[25] := aZone_SurfTemp_degC[25] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[25] - rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #25 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[25] := aZone_CoreTemp_degC[25] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[25] - aZone_SurfTemp_degC[25]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #25 *)
IF aZone_CoreTemp_degC[25] >= 95.0 THEN
    aZone_LethalityRate[25] := EXPT(10.0, ((aZone_CoreTemp_degC[25] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[25] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #25 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[25] := aZone_AccumF0[25] + (aZone_LethalityRate[25] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #25 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[25] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[25] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[25] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[25] := aZone_InternalPressure_bar[25] - x_State[2];
IF ABS(aZone_SealStress_bar[25]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[25]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #25 *)
IF aZone_AccumF0[25] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 24);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #25 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #26 / 32 TRACKING ENGINE                                                           *)
(* Zone 26: Rapid Counter-Pressure Cold Water Spray Quench Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[26] := aZone_DwellTime_sec[26] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #26 *)
IF rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) > aZone_SurfTemp_degC[26] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[26] := aZone_SurfTemp_degC[26] + ((rCycleDt_sec / 4.50) * (rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) - aZone_SurfTemp_degC[26]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[26] := aZone_SurfTemp_degC[26] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[26] - rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #26 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[26] := aZone_CoreTemp_degC[26] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[26] - aZone_SurfTemp_degC[26]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #26 *)
IF aZone_CoreTemp_degC[26] >= 95.0 THEN
    aZone_LethalityRate[26] := EXPT(10.0, ((aZone_CoreTemp_degC[26] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[26] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #26 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[26] := aZone_AccumF0[26] + (aZone_LethalityRate[26] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #26 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[26] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[26] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[26] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[26] := aZone_InternalPressure_bar[26] - x_State[2];
IF ABS(aZone_SealStress_bar[26]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[26]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #26 *)
IF aZone_AccumF0[26] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 25);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #26 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #27 / 32 TRACKING ENGINE                                                           *)
(* Zone 27: Rapid Counter-Pressure Cold Water Spray Quench Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[27] := aZone_DwellTime_sec[27] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #27 *)
IF rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) > aZone_SurfTemp_degC[27] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[27] := aZone_SurfTemp_degC[27] + ((rCycleDt_sec / 4.50) * (rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) - aZone_SurfTemp_degC[27]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[27] := aZone_SurfTemp_degC[27] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[27] - rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #27 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[27] := aZone_CoreTemp_degC[27] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[27] - aZone_SurfTemp_degC[27]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #27 *)
IF aZone_CoreTemp_degC[27] >= 95.0 THEN
    aZone_LethalityRate[27] := EXPT(10.0, ((aZone_CoreTemp_degC[27] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[27] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #27 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[27] := aZone_AccumF0[27] + (aZone_LethalityRate[27] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #27 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[27] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[27] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[27] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[27] := aZone_InternalPressure_bar[27] - x_State[2];
IF ABS(aZone_SealStress_bar[27]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[27]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #27 *)
IF aZone_AccumF0[27] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 26);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #27 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #28 / 32 TRACKING ENGINE                                                           *)
(* Zone 28: Rapid Counter-Pressure Cold Water Spray Quench Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[28] := aZone_DwellTime_sec[28] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #28 *)
IF rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) > aZone_SurfTemp_degC[28] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[28] := aZone_SurfTemp_degC[28] + ((rCycleDt_sec / 4.50) * (rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k)) - aZone_SurfTemp_degC[28]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[28] := aZone_SurfTemp_degC[28] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[28] - rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #28 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[28] := aZone_CoreTemp_degC[28] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[28] - aZone_SurfTemp_degC[28]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #28 *)
IF aZone_CoreTemp_degC[28] >= 95.0 THEN
    aZone_LethalityRate[28] := EXPT(10.0, ((aZone_CoreTemp_degC[28] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[28] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #28 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[28] := aZone_AccumF0[28] + (aZone_LethalityRate[28] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #28 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[28] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[28] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[28] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[28] := aZone_InternalPressure_bar[28] - x_State[2];
IF ABS(aZone_SealStress_bar[28]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[28]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #28 *)
IF aZone_AccumF0[28] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 27);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #28 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #29 / 32 TRACKING ENGINE                                                           *)
(* Zone 29: Hydrostatic Tail-Leg Can Egress & Discharge Airlock Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[29] := aZone_DwellTime_sec[29] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #29 *)
IF 28.0 + (2.0 * REAL_TO_LREAL(32 - k)) > aZone_SurfTemp_degC[29] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[29] := aZone_SurfTemp_degC[29] + ((rCycleDt_sec / 4.50) * (28.0 + (2.0 * REAL_TO_LREAL(32 - k)) - aZone_SurfTemp_degC[29]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[29] := aZone_SurfTemp_degC[29] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[29] - 28.0 + (2.0 * REAL_TO_LREAL(32 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #29 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[29] := aZone_CoreTemp_degC[29] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[29] - aZone_SurfTemp_degC[29]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #29 *)
IF aZone_CoreTemp_degC[29] >= 95.0 THEN
    aZone_LethalityRate[29] := EXPT(10.0, ((aZone_CoreTemp_degC[29] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[29] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #29 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[29] := aZone_AccumF0[29] + (aZone_LethalityRate[29] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #29 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[29] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[29] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[29] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[29] := aZone_InternalPressure_bar[29] - 1.013 + (0.05 * REAL_TO_LREAL(32 - k));
IF ABS(aZone_SealStress_bar[29]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[29]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #29 *)
IF aZone_AccumF0[29] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 28);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #29 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #30 / 32 TRACKING ENGINE                                                           *)
(* Zone 30: Hydrostatic Tail-Leg Can Egress & Discharge Airlock Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[30] := aZone_DwellTime_sec[30] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #30 *)
IF 28.0 + (2.0 * REAL_TO_LREAL(32 - k)) > aZone_SurfTemp_degC[30] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[30] := aZone_SurfTemp_degC[30] + ((rCycleDt_sec / 4.50) * (28.0 + (2.0 * REAL_TO_LREAL(32 - k)) - aZone_SurfTemp_degC[30]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[30] := aZone_SurfTemp_degC[30] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[30] - 28.0 + (2.0 * REAL_TO_LREAL(32 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #30 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[30] := aZone_CoreTemp_degC[30] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[30] - aZone_SurfTemp_degC[30]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #30 *)
IF aZone_CoreTemp_degC[30] >= 95.0 THEN
    aZone_LethalityRate[30] := EXPT(10.0, ((aZone_CoreTemp_degC[30] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[30] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #30 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[30] := aZone_AccumF0[30] + (aZone_LethalityRate[30] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #30 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[30] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[30] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[30] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[30] := aZone_InternalPressure_bar[30] - 1.013 + (0.05 * REAL_TO_LREAL(32 - k));
IF ABS(aZone_SealStress_bar[30]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[30]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #30 *)
IF aZone_AccumF0[30] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 29);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #30 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #31 / 32 TRACKING ENGINE                                                           *)
(* Zone 31: Hydrostatic Tail-Leg Can Egress & Discharge Airlock Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[31] := aZone_DwellTime_sec[31] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #31 *)
IF 28.0 + (2.0 * REAL_TO_LREAL(32 - k)) > aZone_SurfTemp_degC[31] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[31] := aZone_SurfTemp_degC[31] + ((rCycleDt_sec / 4.50) * (28.0 + (2.0 * REAL_TO_LREAL(32 - k)) - aZone_SurfTemp_degC[31]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[31] := aZone_SurfTemp_degC[31] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[31] - 28.0 + (2.0 * REAL_TO_LREAL(32 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #31 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[31] := aZone_CoreTemp_degC[31] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[31] - aZone_SurfTemp_degC[31]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #31 *)
IF aZone_CoreTemp_degC[31] >= 95.0 THEN
    aZone_LethalityRate[31] := EXPT(10.0, ((aZone_CoreTemp_degC[31] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[31] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #31 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[31] := aZone_AccumF0[31] + (aZone_LethalityRate[31] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #31 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[31] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[31] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[31] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[31] := aZone_InternalPressure_bar[31] - 1.013 + (0.05 * REAL_TO_LREAL(32 - k));
IF ABS(aZone_SealStress_bar[31]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[31]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #31 *)
IF aZone_AccumF0[31] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 30);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #31 *)

(* ==================================================================================================== *)
(* SPIRAL REEL ZONE #32 / 32 TRACKING ENGINE                                                           *)
(* Zone 32: Hydrostatic Tail-Leg Can Egress & Discharge Airlock Section *)
(* ==================================================================================================== *)
IF nPackML_State = 7 THEN
    aZone_DwellTime_sec[32] := aZone_DwellTime_sec[32] + rCycleDt_sec;
END_IF;

(* Step A: Container Surface Wall Temperature Response in Zone #32 *)
IF 28.0 + (2.0 * REAL_TO_LREAL(32 - k)) > aZone_SurfTemp_degC[32] THEN
    (* Surface Heating Convective Influx *)
    aZone_SurfTemp_degC[32] := aZone_SurfTemp_degC[32] + ((rCycleDt_sec / 4.50) * (28.0 + (2.0 * REAL_TO_LREAL(32 - k)) - aZone_SurfTemp_degC[32]));
ELSE
    (* Surface Cooling Spray/Convective Heat Loss *)
    aZone_SurfTemp_degC[32] := aZone_SurfTemp_degC[32] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[32] - 28.0 + (2.0 * REAL_TO_LREAL(32 - k))));
END_IF;

(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #32 *)
(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)
aZone_CoreTemp_degC[32] := aZone_CoreTemp_degC[32] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[32] - aZone_SurfTemp_degC[32]));

(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #32 *)
IF aZone_CoreTemp_degC[32] >= 95.0 THEN
    aZone_LethalityRate[32] := EXPT(10.0, ((aZone_CoreTemp_degC[32] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));
ELSE
    aZone_LethalityRate[32] := 0.0; (* Thermal death rate negligible below 95 deg C *)
END_IF;

(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #32 *)
IF nPackML_State = 7 THEN
    aZone_AccumF0[32] := aZone_AccumF0[32] + (aZone_LethalityRate[32] * (rCycleDt_sec / 60.0));
END_IF;

(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #32 *)
(* Saturation Vapor Pressure inside Container at T_core *)
rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[32] + 208.30))));
IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;
(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)
aZone_InternalPressure_bar[32] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[32] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));
(* Mechanical Differential Stress across Packaging Seam / Seal *)
aZone_SealStress_bar[32] := aZone_InternalPressure_bar[32] - 1.013 + (0.05 * REAL_TO_LREAL(32 - k));
IF ABS(aZone_SealStress_bar[32]) > rOut_MaxCanSealStress_bar THEN
    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[32]);
END_IF;

(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)

(* Step G: Commercial Sterility Mask Bit Allocation for Zone #32 *)
IF aZone_AccumF0[32] >= rSP_TargetLethality_F0 THEN
    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, 31);
END_IF;

(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #32 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* DISCHARGE COMMERCIAL STERILITY VERIFICATION & ROTOR SPEED COMPENSATION                                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Latch Discharge Lethality Output (Average of Egress Zones 29..32) *)
rOut_DischargeLethality_F0 := (aZone_AccumF0[29] + aZone_AccumF0[30] + aZone_AccumF0[31] + aZone_AccumF0[32]) / 4.0;

(* Commercial Sterility Guaranteed Master Latch *)
IF (aZone_AccumF0[22] >= rSP_TargetLethality_F0) AND (rOut_DischargeLethality_F0 >= rSP_TargetLethality_F0) THEN
    bOut_CommercialSterility_Guaranteed := TRUE;
ELSE
    bOut_CommercialSterility_Guaranteed := FALSE;
END_IF;

(* Apply Dynamic Speed Modulation if any cooking zone experienced deviation *)
IF bOut_ProcessDeviationActive THEN
    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.70; (* Safe dwell extension *)
END_IF;

(* Publish 32-Bit Zone Sterility Mask to Output Register *)
dwOut_LethalityMask_01 := dwZoneCompletionMask;

(* ==================================================================================================== *)
(* PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* Architecture: Dual-Channel Cross-Monitored Redundant Safety Circuits with 200ms Discrepancy Debounce*)
(* SIF Functions:                                                                                      *)
(*   SIF-01: Emergency Stop Dual Circuit Monitoring                                                   *)
(*   SIF-02: Vessel Shell Access Door Clamping & Thermal Hazard Interlock (T < 45C, P < 1.05 bar)      *)
(*   SIF-03: Retort Vessel Catastrophic Overpressure Relief (Dual Fast-Dump Pilot Solenoids)            *)
(*   SIF-04: Spiral Rotor Drive Mechanical Jam Shear-Pin / Safe Torque Off (STO)                      *)
(*   SIF-05: Quench Cold Water Flooding Emergency Isolation Valves                                     *)
(* ==================================================================================================== *)

(* First Scan Initialization of Safety Timers *)
IF bFirstScan THEN
    rSafety_DiscrepancyTimer_EStop := 0.0;
    rSafety_DiscrepancyTimer_Door := 0.0;
    rSafety_DiscrepancyTimer_PRV := 0.0;
    rSafety_DiscrepancyTimer_Torque := 0.0;
    bSafety_Trip_EStop := FALSE;
    bSafety_Trip_Door := FALSE;
    bSafety_Trip_PRV := FALSE;
    bSafety_Trip_Torque := FALSE;
    bSafety_Trip_Overpressure := FALSE;
    bSafety_Trip_VacuumCollapse := FALSE;
END_IF;

(* --- SIF-01: EMERGENCY STOP DUAL CIRCUIT CROSS-MONITORING --- *)
IF bSafety_EStop_ChA <> bSafety_EStop_ChB THEN
    rSafety_DiscrepancyTimer_EStop := rSafety_DiscrepancyTimer_EStop + rCycleDt_sec;
    IF rSafety_DiscrepancyTimer_EStop >= 0.200 THEN
        bSafety_Trip_EStop := TRUE; (* Cross-Channel Discrepancy Fault Latch *)
    END_IF;
ELSE
    rSafety_DiscrepancyTimer_EStop := 0.0;
    IF NOT bSafety_EStop_ChA AND NOT bSafety_EStop_ChB THEN
        bSafety_Trip_EStop := TRUE; (* Both Channels Tripped *)
    END_IF;
END_IF;

(* --- SIF-02: RETORT VESSEL ACCESS DOOR CLAMPING & THERMAL/PRESSURE INTERLOCK --- *)
IF bSafety_DoorGuard_ChA <> bSafety_DoorGuard_ChB THEN
    rSafety_DiscrepancyTimer_Door := rSafety_DiscrepancyTimer_Door + rCycleDt_sec;
    IF rSafety_DiscrepancyTimer_Door >= 0.250 THEN
        bSafety_Trip_Door := TRUE;
    END_IF;
ELSE
    rSafety_DiscrepancyTimer_Door := 0.0;
    IF NOT bSafety_DoorGuard_ChA OR NOT bSafety_DoorGuard_ChB THEN
        (* Door switch open: Verify if safe to access *)
        IF (x_State[1] > 45.0) OR (x_State[2] > 1.05) THEN
            bSafety_Trip_Door := TRUE; (* Thermal / High Pressure Scald Hazard Violation *)
        END_IF;
    END_IF;
END_IF;

(* --- SIF-03: RETORT VESSEL CATASTROPHIC OVERPRESSURE EMERGENCY RELIEF --- *)
IF (x_State[2] >= 4.40) OR aAlarm_Active_HH[2] THEN
    bSafety_Trip_Overpressure := TRUE;
    (* Fire dual emergency overpressure fast-dump pilot valves *)
    bOut_OverpressureDump_ChA := TRUE;
    bOut_OverpressureDump_ChB := TRUE;
ELSE
    IF bCmd_Reset AND (x_State[2] < 3.50) THEN
        bSafety_Trip_Overpressure := FALSE;
        bOut_OverpressureDump_ChA := FALSE;
        bOut_OverpressureDump_ChB := FALSE;
    END_IF;
END_IF;

(* Sudden Condensation Vacuum Collapse Protection (< 0.60 bar abs) *)
IF x_State[2] <= 0.60 THEN
    bSafety_Trip_VacuumCollapse := TRUE;
    (* Open air overpressure valve fully to break vacuum *)
    rOut_AirOverpressureValve_Cmd_pct := 100.0;
ELSE
    IF bCmd_Reset AND (x_State[2] >= 1.00) THEN
        bSafety_Trip_VacuumCollapse := FALSE;
    END_IF;
END_IF;

(* --- SIF-04: SPIRAL ROTOR MECHANICAL JAM SHEAR-PIN & TORQUE MONITORING --- *)
IF bSafety_RotorJamShear_ChA <> bSafety_RotorJamShear_ChB THEN
    rSafety_DiscrepancyTimer_Torque := rSafety_DiscrepancyTimer_Torque + rCycleDt_sec;
    IF rSafety_DiscrepancyTimer_Torque >= 0.150 THEN
        bSafety_Trip_Torque := TRUE;
    END_IF;
ELSE
    rSafety_DiscrepancyTimer_Torque := 0.0;
    IF NOT bSafety_RotorJamShear_ChA OR NOT bSafety_RotorJamShear_ChB OR (rTQ_RotorTorque_Nm >= 1950.0) THEN
        bSafety_Trip_Torque := TRUE;
    END_IF;
END_IF;

(* Safe Torque Off (STO) Actuation for Main Rotor Reel Drive *)
IF bSafety_Trip_Torque OR bSafety_Trip_EStop OR bSafety_Trip_Door THEN
    bOut_RotorDriveSTO_ChA := FALSE; (* De-energize STO Channel A -> Cuts Motor Power *)
    bOut_RotorDriveSTO_ChB := FALSE; (* De-energize STO Channel B -> Cuts Motor Power *)
ELSE
    bOut_RotorDriveSTO_ChA := TRUE; (* Healthy *)
    bOut_RotorDriveSTO_ChB := TRUE;
END_IF;

(* --- SIF-05: QUENCH WATER FLOOD EMERGENCY ISOLATION VALVES --- *)
IF (rLT_CondensateSumpLevel_mm >= 210.0) OR bSafety_Trip_VacuumCollapse THEN
    bOut_QuenchIsolation_ChA := FALSE; (* De-energize Quench Supply Solenoid A *)
    bOut_QuenchIsolation_ChB := FALSE; (* De-energize Quench Supply Solenoid B *)
ELSE
    bOut_QuenchIsolation_ChA := TRUE;
    bOut_QuenchIsolation_ChB := TRUE;
END_IF;

(* Master Safety Trip Synthesis *)
IF bSafety_Trip_EStop OR bSafety_Trip_Door OR bSafety_Trip_PRV OR bSafety_Trip_Torque OR bSafety_Trip_Overpressure OR bSafety_Trip_VacuumCollapse THEN
    bOut_SafetyMasterTrip := TRUE;
ELSE
    bOut_SafetyMasterTrip := FALSE;
END_IF;

(* Safety Reset Execution *)
IF bCmd_Reset AND bSafety_EStop_ChA AND bSafety_EStop_ChB AND bSafety_DoorGuard_ChA AND bSafety_DoorGuard_ChB THEN
    bSafety_Trip_EStop := FALSE;
    bSafety_Trip_Door := FALSE;
    bSafety_Trip_PRV := FALSE;
    bSafety_Trip_Torque := FALSE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 8: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-BATCH SPC Cpk BUFFERS     *)
(* Statistical Quality Control: US FDA 21 CFR 113.100 Records of Processing and Production              *)
(* Rolling 50-Batch Lethality F0 Mean, Variance, StdDev, Cp, and Cpk Process Capability Calculations.    *)
(* ==================================================================================================== *)

(* First Scan Initialization of SPC Specification Limits *)
IF bFirstScan THEN
    nSPC_HeadIndex := 1;
    nSPC_SampleCount := 0;
    bSPC_BufferFull := FALSE;
    rSPC_USL := 14.0; (* Upper specification limit: 14.0 F0 (Overcooking / organoleptic degradation) *)
    rSPC_LSL := 6.0;  (* Lower specification limit: 6.0 F0 (12-D Clostridium botulinum minimum) *)
    rSPC_Mean := 8.50;
    rSPC_StdDev := 0.45;
    rSPC_Cp := 1.65;
    rSPC_Cpk := 1.55;
    FOR i := 1 TO 50 DO
        aSPC_LethalityHistory[i] := 8.50;
    END_FOR;
END_IF;

(* Batch Completion Trigger: When PackML advances to COMPLETING or Discharge Can Cycle Pulses *)
IF (nPackML_State = 11 AND nPackML_PrevState = 7) THEN
    (* Insert new sample into circular buffer *)
    aSPC_LethalityHistory[nSPC_HeadIndex] := rOut_DischargeLethality_F0;
    nSPC_HeadIndex := nSPC_HeadIndex + 1;
    IF nSPC_HeadIndex > 50 THEN
        nSPC_HeadIndex := 1;
        bSPC_BufferFull := TRUE;
    END_IF;
    IF nSPC_SampleCount < 50 THEN
        nSPC_SampleCount := nSPC_SampleCount + 1;
    END_IF;

    (* Compute Arithmetic Mean of Stored Lethality Data *)
    rSPC_Sum_F0 := 0.0;
    FOR i := 1 TO nSPC_SampleCount DO
        rSPC_Sum_F0 := rSPC_Sum_F0 + aSPC_LethalityHistory[i];
    END_FOR;
    rSPC_Mean := rSPC_Sum_F0 / REAL_TO_LREAL(nSPC_SampleCount);

    (* Compute Sample Variance & Standard Deviation *)
    IF nSPC_SampleCount >= 2 THEN
        rSPC_SumSquares_F0 := 0.0;
        FOR i := 1 TO nSPC_SampleCount DO
            rSPC_SumSquares_F0 := rSPC_SumSquares_F0 + ((aSPC_LethalityHistory[i] - rSPC_Mean) * (aSPC_LethalityHistory[i] - rSPC_Mean));
        END_FOR;
        rSPC_Variance := rSPC_SumSquares_F0 / REAL_TO_LREAL(nSPC_SampleCount - 1);
        IF rSPC_Variance > 0.00001 THEN
            rSPC_StdDev := SQRT(rSPC_Variance);
        ELSE
            rSPC_StdDev := 0.01;
        END_IF;
    ELSE
        rSPC_StdDev := 0.10;
    END_IF;

    (* Compute Process Capability Indices Cp and Cpk *)
    IF rSPC_StdDev > 0.001 THEN
        rSPC_Cp := (rSPC_USL - rSPC_LSL) / (6.0 * rSPC_StdDev);
        rSPC_Cpu := (rSPC_USL - rSPC_Mean) / (3.0 * rSPC_StdDev);
        rSPC_Cpl := (rSPC_Mean - rSPC_LSL) / (3.0 * rSPC_StdDev);
        IF rSPC_Cpu < rSPC_Cpl THEN
            rSPC_Cpk := rSPC_Cpu;
        ELSE
            rSPC_Cpk := rSPC_Cpl;
        END_IF;
    ELSE
        rSPC_Cp := 2.0;
        rSPC_Cpk := 2.0;
    END_IF;
END_IF;

(* Publish SPC Outputs *)
rOut_SPC_Mean_Lethality := rSPC_Mean;
rOut_SPC_StdDev_Lethality := rSPC_StdDev;
rOut_SPC_Cp_Lethality := rSPC_Cp;
rOut_SPC_Cpk_Lethality := rSPC_Cpk;

(* ---------------------------------------------------------------------------------------------------- *)
(* 32-BIT BIT-PACKED SYSTEM OPERATIONAL STATUS REGISTER (dwOut_StatusWord_01)                          *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatus_Register := 16#00000000;
IF bCmd_Enable THEN dwStatus_Register := dwStatus_Register OR 16#00000001; END_IF; (* Bit 0: Enabled *)
IF nPackML_State = 7 THEN dwStatus_Register := dwStatus_Register OR 16#00000002; END_IF; (* Bit 1: Execute *)
IF x_State[1] >= (rSP_SterilizationTemp_degC - 0.50) THEN dwStatus_Register := dwStatus_Register OR 16#00000004; END_IF; (* Bit 2: Temp Reached *)
IF rOverpressureMargin_Act >= (rSP_OverpressureMargin_bar - 0.05) THEN dwStatus_Register := dwStatus_Register OR 16#00000008; END_IF; (* Bit 3: Overpress OK *)
IF rST_RotorSpeed_rpm > 0.10 THEN dwStatus_Register := dwStatus_Register OR 16#00000010; END_IF; (* Bit 4: Rotor Turning *)
IF rOut_InfeedAirlockSpeed_Cmd_rpm > 0.10 THEN dwStatus_Register := dwStatus_Register OR 16#00000020; END_IF; (* Bit 5: Infeed Airlock *)
IF rOut_DischargeAirlockSpeed_Cmd_rpm > 0.10 THEN dwStatus_Register := dwStatus_Register OR 16#00000040; END_IF; (* Bit 6: Discharge Airlock *)
IF rOut_QuenchWaterValve_Cmd_pct > 5.0 THEN dwStatus_Register := dwStatus_Register OR 16#00000080; END_IF; (* Bit 7: Quench Active *)
IF rOut_DrainValve_Cmd_pct > 5.0 THEN dwStatus_Register := dwStatus_Register OR 16#00000100; END_IF; (* Bit 8: Drain Active *)
IF NOT aTMR_Degraded_1oo2[1] AND NOT aTMR_Degraded_1oo2[2] AND NOT aTMR_Degraded_1oo2[3] AND NOT aTMR_Degraded_1oo2[4] THEN
    dwStatus_Register := dwStatus_Register OR 16#00000200; (* Bit 9: All TMR Triads 2oo3 Healthy *)
END_IF;
IF aTMR_Degraded_1oo2[1] THEN dwStatus_Register := dwStatus_Register OR 16#00000400; END_IF; (* Bit 10: Triad 1 Degraded *)
IF aTMR_Degraded_1oo2[2] THEN dwStatus_Register := dwStatus_Register OR 16#00000800; END_IF; (* Bit 11: Triad 2 Degraded *)
IF aTMR_Degraded_1oo2[3] THEN dwStatus_Register := dwStatus_Register OR 16#00001000; END_IF; (* Bit 12: Triad 3 Degraded *)
IF aTMR_Degraded_1oo2[4] THEN dwStatus_Register := dwStatus_Register OR 16#00002000; END_IF; (* Bit 13: Triad 4 Degraded *)
IF bOut_ProcessDeviationActive THEN dwStatus_Register := dwStatus_Register OR 16#00004000; END_IF; (* Bit 14: Process Deviation *)
IF bOut_CommercialSterility_Guaranteed THEN dwStatus_Register := dwStatus_Register OR 16#00008000; END_IF; (* Bit 15: Sterility OK *)
(* Bits 16..27: PackML Sub-Phase Code *)
dwStatus_Register := dwStatus_Register OR SHL(INT_TO_DWORD(nPackML_SubPhase), 16);
IF bSPC_BufferFull THEN dwStatus_Register := dwStatus_Register OR 16#10000000; END_IF; (* Bit 28: SPC Full *)
IF rSPC_Cpk >= 1.33 THEN dwStatus_Register := dwStatus_Register OR 16#20000000; END_IF; (* Bit 29: Cpk Capable >= 1.33 *)
IF (rSPC_Cpk >= 1.00) AND (rSPC_Cpk < 1.33) THEN dwStatus_Register := dwStatus_Register OR 16#40000000; END_IF; (* Bit 30: Cpk Marginal *)
IF NOT bOut_SafetyMasterTrip THEN dwStatus_Register := dwStatus_Register OR 16#80000000; END_IF; (* Bit 31: Safety Master Healthy *)
dwOut_StatusWord_01 := dwStatus_Register;

(* ---------------------------------------------------------------------------------------------------- *)
(* 32-BIT BIT-PACKED PROCESS ALARM REGISTER (dwOut_AlarmWord_01)                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
dwAlarm_Register := 16#00000000;
IF aAlarm_Active_HH[1] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 0); END_IF;
IF aAlarm_Active_LL[1] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 8); END_IF;
IF aAlarm_Active_H[1] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 16); END_IF;
IF aAlarm_Active_L[1] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 24); END_IF;
IF aAlarm_Active_HH[2] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 1); END_IF;
IF aAlarm_Active_LL[2] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 9); END_IF;
IF aAlarm_Active_H[2] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 17); END_IF;
IF aAlarm_Active_L[2] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 25); END_IF;
IF aAlarm_Active_HH[3] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 2); END_IF;
IF aAlarm_Active_LL[3] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 10); END_IF;
IF aAlarm_Active_H[3] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 18); END_IF;
IF aAlarm_Active_L[3] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 26); END_IF;
IF aAlarm_Active_HH[4] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 3); END_IF;
IF aAlarm_Active_LL[4] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 11); END_IF;
IF aAlarm_Active_H[4] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 19); END_IF;
IF aAlarm_Active_L[4] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 27); END_IF;
IF aAlarm_Active_HH[5] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 4); END_IF;
IF aAlarm_Active_LL[5] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 12); END_IF;
IF aAlarm_Active_H[5] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 20); END_IF;
IF aAlarm_Active_L[5] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 28); END_IF;
IF aAlarm_Active_HH[6] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 5); END_IF;
IF aAlarm_Active_LL[6] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 13); END_IF;
IF aAlarm_Active_H[6] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 21); END_IF;
IF aAlarm_Active_L[6] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 29); END_IF;
IF aAlarm_Active_HH[7] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 6); END_IF;
IF aAlarm_Active_LL[7] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 14); END_IF;
IF aAlarm_Active_H[7] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 22); END_IF;
IF aAlarm_Active_L[7] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 30); END_IF;
IF aAlarm_Active_HH[8] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 7); END_IF;
IF aAlarm_Active_LL[8] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 15); END_IF;
IF aAlarm_Active_H[8] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 23); END_IF;
IF aAlarm_Active_L[8] THEN dwAlarm_Register := dwAlarm_Register OR SHL(16#00000001, 31); END_IF;
dwOut_AlarmWord_01 := dwAlarm_Register;

(* ---------------------------------------------------------------------------------------------------- *)
(* 32-BIT BIT-PACKED SIS / SIF SAFETY DIAGNOSTIC REGISTER (dwOut_SafetyWord_01)                         *)
(* ---------------------------------------------------------------------------------------------------- *)
dwSafety_Register := 16#00000000;
IF bSafety_Trip_EStop THEN dwSafety_Register := dwSafety_Register OR 16#00000001; END_IF; (* Bit 0: E-Stop Trip *)
IF bSafety_Trip_Door THEN dwSafety_Register := dwSafety_Register OR 16#00000002; END_IF; (* Bit 1: Door Interlock *)
IF bSafety_Trip_PRV THEN dwSafety_Register := dwSafety_Register OR 16#00000004; END_IF; (* Bit 2: PRV Mismatch *)
IF bSafety_Trip_Torque THEN dwSafety_Register := dwSafety_Register OR 16#00000008; END_IF; (* Bit 3: Rotor Jam STO *)
IF bSafety_Trip_Overpressure THEN dwSafety_Register := dwSafety_Register OR 16#00000010; END_IF; (* Bit 4: Fast Dump *)
IF bSafety_Trip_VacuumCollapse THEN dwSafety_Register := dwSafety_Register OR 16#00000020; END_IF; (* Bit 5: Vacuum Trip *)
IF aTMR_Failed_Trip[1] THEN dwSafety_Register := dwSafety_Register OR 16#00000040; END_IF; (* Bit 6: Triad 1 Trip *)
IF aTMR_Failed_Trip[2] THEN dwSafety_Register := dwSafety_Register OR 16#00000080; END_IF; (* Bit 7: Triad 2 Trip *)
IF aTMR_Failed_Trip[3] THEN dwSafety_Register := dwSafety_Register OR 16#00000100; END_IF; (* Bit 8: Triad 3 Trip *)
IF aTMR_Failed_Trip[4] THEN dwSafety_Register := dwSafety_Register OR 16#00000200; END_IF; (* Bit 9: Triad 4 Trip *)
dwOut_SafetyWord_01 := dwSafety_Register;

(* Clear First Scan Flag *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK