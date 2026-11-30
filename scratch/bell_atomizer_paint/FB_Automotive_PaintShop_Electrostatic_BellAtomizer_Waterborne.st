FUNCTION_BLOCK FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne
(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET V7 MAX-PERSONA
COMMERCIAL DOMAIN: AUTOMOTIVE & COMMERCIAL VEHICLES - AUTOMATED ROBOTIC PAINT APPLICATION
SYSTEM: HIGH-TRANSFER-EFFICIENCY ROTARY BELL ATOMIZER FOR WATERBORNE BASECOAT & CLEARCOAT
========================================================================================================================
ARCHITECTURAL & FIRST-PRINCIPLES CYBER-PHYSICAL SPECIFICATION:
  1. High-Speed Air-Bearing Spindle Turbine:
     - Titanium 65mm serrated bell cup spinning at 15,000 to 70,000 RPM.
     - Dual-circuit proportional pneumatic throttle: drive air acceleration and active counter-thrust braking air.
     - Aerostatic porous carbon air bearings monitored for dynamic supply pressure [bar] and radial runout.
  2. Direct Cockcroft-Walton Cascade High-Voltage Electrostatic Generator:
     - Negative high potential (0 to -90 kV) with closed-loop corona space-charge current regulation (0 to 250 uA).
     - High-speed micro-spark detection circuit with dI/dt arc-quenching thyristor crowbar firing in < 150 microseconds.
     - Continuous vehicle skid-to-earth impedance loop tester (< 10 Ohm) preventing static panel flashover.
  3. Dual-Component Waterborne Closed-Loop Paint Metering:
     - Precision positive-displacement servo gear pump with Coriolis mass flow transmitter feedback [cc/min].
     - Rheological film dynamics: Couette-Poiseuille shearing at bell cup serrated edge generating fine droplet
       aerosol Sauter Mean Diameter (SMD D32: 12 to 35 um).
  4. Eco-Shaping Air Dual-Ring Shroud Aerodynamics:
     - SA1 Inner Shaping Air Focus Ring (1.0 to 5.5 bar) for spray pattern width collimation (150 mm to 480 mm).
     - SA2 Outer Shaping Air Vortex Ring (0.5 to 3.8 bar) generating an enveloping aerodynamic curtain preventing
       droplet bounce-back and booth wall overspray fouling.
  5. Downdraft Recirculating Airflow & Environmental Booth Control:
     - Uniform laminar downdraft air velocity (0.35 to 0.55 m/s) with relative humidity stabilization (60% to 70% RH).
     - Psychrometric dew-point and wet-bulb tracking maintaining evaporation rate of waterborne co-solvents.
  6. 24-Way Fast Color Change Valve (CCV) Manifold with Push-Out Solvent Purge:
     - Micro-valve block delivering basecoat color change in < 8.5 seconds with air-solvent chop pulse sequences.
  7. Cyber-Physical 8x8 Discrete State-Space (Luenberger Observer) & Horizon-8 Receding-Horizon MPC:
     - States: Spindle speed, film thickness, Sauter droplet diameter, flow rate, fluid tip pressure, vortex velocity,
       electrostatic field gradient, and panel wet film thickness.
     - Unrolled Projected Gradient Descent (PGD) optimizer enforcing input box constraints and actuator slew limits.
  8. 17-State Deterministic Production PackML Finite State Machine (TR88.00.02).
  9. ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix (64 Dedicated Alarms: HH, H, L, LL).
 10. Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks & 32-Bit Telemetry Words.
========================================================================================================================
*)

VAR_INPUT
    (* ==================== SUPERVISORY PERMISSIVES & SAFETY INTERLOCKS ==================== *)
    bSupervisoryEnable                : BOOL := FALSE;    (* Master Spray Booth Paint Cell Supervisory Permissive [BOOL] *)
    bEmergencyStopDualCh_NC           : BOOL := TRUE;     (* Category 4 Dual-Channel E-Stop Circuit Normally Closed [BOOL] *)
    bSafetyGateInterlock_NC           : BOOL := TRUE;     (* Paint Robot Cell Enclosure Safety Access Interlock [BOOL] *)
    bPurgeDockPositionEngaged         : BOOL := FALSE;    (* Robot Bell Cup Docked Inside Cleaning Purge Funnel [BOOL] *)
    bSkidGroundClampVerified          : BOOL := TRUE;     (* Conveyor Skid-to-Panel Dedicated Earth Ground Loop Closed [BOOL] *)
    bResetFaultCmd                    : BOOL := FALSE;    (* Master Operator Alarm Acknowledge and Fault Latch Reset [BOOL] *)
    bAutoModePermissive               : BOOL := TRUE;     (* Autonomous Production Execution Mode Permissive [BOOL] *)
    bTriggerColorChangeCycle          : BOOL := FALSE;    (* High-Level Request to Execute Rapid Color Purge Cycle [BOOL] *)
    nTargetColorSelection             : INT := 1;         (* Requested Color Valve Channel from CCV Manifold (1..24) [count] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 1: TURBINE SPINDLE SPEED [rpm] ==================== *)
    rTurbineSpeedSensor_ChA           : REAL := 0.0;      (* Spindle Speed Magnetic Pickup Channel A [rpm] *)
    rTurbineSpeedSensor_ChB           : REAL := 0.0;      (* Spindle Speed Fiber-Optic Sensor Channel B [rpm] *)
    rTurbineSpeedSensor_ChC           : REAL := 0.0;      (* Spindle Speed Inductive Sensor Channel C [rpm] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 2: CORIOLIS PAINT MASS FLOW [cc/min] ==================== *)
    rPaintFlowRate_ChA                : REAL := 0.0;      (* Coriolis Resonant Tube Flow Channel A [cc/min] *)
    rPaintFlowRate_ChB                : REAL := 0.0;      (* Coriolis Resonant Tube Flow Channel B [cc/min] *)
    rPaintFlowRate_ChC                : REAL := 0.0;      (* Coriolis Resonant Tube Flow Channel C [cc/min] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 3: INNER SHAPING AIR SA1 PRESSURE [bar] ==================== *)
    rInnerShapingAirPress_ChA         : REAL := 0.0;      (* SA1 Inner Shroud Focus Ring Pressure Transducer A [bar] *)
    rInnerShapingAirPress_ChB         : REAL := 0.0;      (* SA1 Inner Shroud Focus Ring Pressure Transducer B [bar] *)
    rInnerShapingAirPress_ChC         : REAL := 0.0;      (* SA1 Inner Shroud Focus Ring Pressure Transducer C [bar] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 4: BOOTH DOWNDRAFT VELOCITY [m/s] ==================== *)
    rBoothDowndraftVel_ChA            : REAL := 0.45;     (* Downflow Recirculation Hot-Wire Anemometer A [m/s] *)
    rBoothDowndraftVel_ChB            : REAL := 0.45;     (* Downflow Recirculation Hot-Wire Anemometer B [m/s] *)
    rBoothDowndraftVel_ChC            : REAL := 0.45;     (* Downflow Recirculation Hot-Wire Anemometer C [m/s] *)

    (* ==================== ELECTROSTATIC HIGH VOLTAGE & FIELD SENSORS ==================== *)
    rHighVoltageFeedback_kV           : REAL := 0.0;      (* Cockcroft-Walton Cascade Measured Negative Potential [-kV] *)
    rElectrostaticCurrent_uA          : REAL := 0.0;      (* Total Corona Ionization & Space Charge Leakage Current [uA] *)
    rHighVoltageSparkRate_di_dt       : REAL := 0.0;      (* Cascade Current Slew Rate for Pre-Arc Micro-Spark Quenching [uA/us] *)
    rSkidGroundResistance_Ohm         : REAL := 2.4;      (* Chassis Skid Earth Loop Impedance Feedback [Ohm] *)
    rTargetPanelDistance_mm           : REAL := 250.0;    (* Optical Laser Bell-to-Automotive Panel Separation [mm] *)

    (* ==================== COATING FLUID & SHAPING AIR PROCESS SENSORS ==================== *)
    rOuterShapingAirPress_bar         : REAL := 1.8;      (* SA2 Outer Ring Aerodynamic Vortex Envelope Pressure [bar] *)
    rBearingAirSupplyPress_bar        : REAL := 5.8;      (* Aerostatic Spindle Air Bearing Supply Pressure [bar] *)
    rFluidDeliveryPress_bar           : REAL := 4.2;      (* Paint Fluid Tip Manifold Feed Pressure [bar] *)
    rSolventPurgeSupplyPress_bar      : REAL := 6.5;      (* Color Change Fast Flush Manifold Solvent Supply Pressure [bar] *)
    rChopAirSupplyPress_bar           : REAL := 6.0;      (* Fast Color Change Compressed Air Pulse Blow Pressure [bar] *)
    rPaintFluidTemperature_degC       : REAL := 22.5;     (* Temperature of Recirculating Waterborne Paint [deg C] *)
    rPaintViscosityDynamic_mPas       : REAL := 115.0;    (* In-Line Viscometer Dynamic Shear Viscosity [mPa*s] *)
    rPaintDensity_kg_m3               : REAL := 1120.0;   (* Waterborne Basecoat Fluid Density [kg/m3] *)
    rPaintSurfaceTension_mN_m         : REAL := 29.5;     (* Fluid Static Surface Tension Parameter [mN/m] *)

    (* ==================== ENVIRONMENTAL & AIR HANDLING INPUTS ==================== *)
    rBoothDryBulbTemp_degC            : REAL := 21.8;     (* Spray Booth Recirculating Zone Dry Bulb Temperature [deg C] *)
    rBoothRelativeHumidity_Pct        : REAL := 65.2;     (* Spray Booth Process Relative Humidity [%RH] *)
    rFilterPlenumPressureDiff_Pa      : REAL := 125.0;    (* Differential Pressure Across Ceiling HEPA Filter Media [Pa] *)
    rLelVaporConcentration_PctLEL      : REAL := 4.5;      (* Flame-Proof Combustible Solvent Vapor Concentration [%LEL] *)
    rSpindleVibrationRms_mm_s         : REAL := 0.45;     (* Spindle Bearing High-Frequency Piezo Vibration Velocity [mm/s] *)

    (* ==================== ROBOT MOTION & RECIPE TARGET SETPOINTS ==================== *)
    rRobotTcpSpeed_mm_s               : REAL := 750.0;    (* Robot Tool Center Point Kinematic Velocity Over Vehicle Skin [mm/s] *)
    rTargetWetFilmThickness_um        : REAL := 32.5;     (* Desired Uniform Wet Paint Thickness Target [um] *)
    rTargetPatternDiameter_mm         : REAL := 340.0;    (* Commanded Spray Fan Pattern Footprint on Panel [mm] *)
    rSet_TargetTurbineSpeed_rpm       : REAL := 55000.0;  (* Recipe Spindle Speed Setpoint [rpm] *)
    rSet_TargetHighVoltage_kV         : REAL := -75.0;    (* Recipe Cascade Electrostatic Potential Setpoint [-kV] *)
    rSet_TargetPaintFlow_cc_min       : REAL := 280.0;    (* Recipe Fluid Delivery Rate Setpoint [cc/min] *)
    rCycleScanDeltaTime_s             : REAL := 0.002;    (* Discrete Task Execution Loop Delta Time (2ms) [s] *)
END_VAR

VAR_OUTPUT
    (* ==================== PNEUMATIC & SERVO ACTUATOR REGULATOR OUTPUTS ==================== *)
    rCmd_TurbineDriveAirValve_bar     : REAL := 0.0;      (* Commanded Proportional Drive Air Pressure Setpoint [bar] *)
    rCmd_TurbineBrakingAirValve_bar   : REAL := 0.0;      (* Commanded Proportional Dynamic Braking Air Pressure [bar] *)
    rCmd_DosingServoPumpSpeed_rpm     : REAL := 0.0;      (* Precision Fluid Metering Servo Gear Pump Rotational Speed [rpm] *)
    rCmd_InnerShapingAirValve_bar     : REAL := 0.0;      (* SA1 Inner Focus Ring Proportional Air Valve Target [bar] *)
    rCmd_OuterShapingAirValve_bar     : REAL := 0.0;      (* SA2 Outer Envelope Vortex Shroud Valve Target [bar] *)
    rCmd_HighVoltageReference_kV      : REAL := 0.0;      (* Cockcroft-Walton Cascade High-Voltage Reference [-kV] *)
    rCmd_BoothDowndraftFanVfd_Hz      : REAL := 48.5;     (* Recirculating Plenum VFD Fan Speed Output [Hz] *)

    (* ==================== RAPID COLOR CHANGE & FLUID MANIFOLD VALVES ==================== *)
    bCmd_ColorTriggerValves           : ARRAY[1..24] OF BOOL; (* Discrete Pilot Solenoid Valves for Paint Colors 1..24 [BOOL] *)
    bCmd_SolventFlushValve            : BOOL := FALSE;    (* Fast Purge High-Pressure Solvent Flushing Valve [BOOL] *)
    bCmd_ChopAirPulseValve            : BOOL := FALSE;    (* Compressed Air Chop Pulse Drying Valve [BOOL] *)
    bCmd_DumpDrainValve               : BOOL := FALSE;    (* Purge Recovery Dump and Drain Line Recirculation Valve [BOOL] *)
    bCmd_PaintPrechargeBleedValve     : BOOL := FALSE;    (* Zero-Dead-Volume Fluid Pre-Charge Bleed Solenoid [BOOL] *)
    bCmd_BellOuterCupRinseValve       : BOOL := FALSE;    (* External Rotary Bell Serration Outer Solvent Rinse Ring [BOOL] *)

    (* ==================== SYSTEM SUPERVISORY, PACKML & TELEMETRY ==================== *)
    nActivePackMLState                : INT := 1;         (* Current ANSI/ISA-TR88.00.02 PackML State Enumeration [count] *)
    nActiveColorChannel               : INT := 1;         (* Current Connected Fluid Color Pipeline Index [count] *)
    bSystemReadyToPaint               : BOOL := FALSE;    (* Interlocked Bell Atomizer Ready to Apply Coating [BOOL] *)
    bElectrostaticActive              : BOOL := FALSE;    (* High-Voltage Corona Cascade Energized & Closed-Loop Active [BOOL] *)
    bSparkArcQuenchTriggered          : BOOL := FALSE;    (* Fast Thyristor Crowbar Quench Circuit Discharged [BOOL] *)
    bColorChangeCycleActive           : BOOL := FALSE;    (* Rapid Flush and Color Change Routine in Progress [BOOL] *)
    bSafetyTripInterlockOpen          : BOOL := FALSE;    (* SIS Cat 4 PL e Dual-Channel Safety Relay De-Energized [BOOL] *)
    bTmrDegradedModeActive            : BOOL := FALSE;    (* One or More 2oo3 Sensor Triads Operating in Degraded 1oo2 [BOOL] *)

    (* ==================== ESTIMATED CYBER-PHYSICAL STATE OUTPUTS ==================== *)
    rEst_FilmThickness_um             : REAL := 0.0;      (* Luenberger Observed Bell Cup Liquid Film Thickness [um] *)
    rEst_SauterMeanDiameter_um        : REAL := 0.0;      (* First-Principles Sauter Droplet Diameter D32 Estimate [um] *)
    rEst_WetFilmThickness_um          : REAL := 0.0;      (* Predicted Deposited Paint Wet Film Layer on Panel [um] *)
    rEst_TransferEfficiency_Pct       : REAL := 0.0;      (* Calculated Vehicle Body Electrostatic Deposition Yield [%] *)

    (* ==================== SPC QUALITY METRICS & 32-BIT TELEMETRY REGISTERS ==================== *)
    rSpc_WetFilmMean_um               : REAL := 32.5;     (* 50-Panel Rolling Mean Wet Film Thickness [um] *)
    rSpc_WetFilmSigma_um              : REAL := 0.85;     (* 50-Panel Rolling Standard Deviation [um] *)
    rSpc_CapabilityCp                 : REAL := 1.75;     (* Process Capability Index Cp [ratio] *)
    rSpc_CapabilityCpk                : REAL := 1.62;     (* Minimum Process Capability Metric Cpk [ratio] *)
    dwTelemetryStatus_Word1           : DWORD := 16#00000000; (* Bit-Packed Real-Time Actuator and Interlock Telemetry *)
    dwTelemetryStatus_Word2           : DWORD := 16#00000000; (* Bit-Packed PackML State, Color Index and FSM Telemetry *)
    dwAlarmStatus_Word1               : DWORD := 16#00000000; (* ISA-18.2 Process Trip Alarms 01..32 Latched Register *)
    dwAlarmStatus_Word2               : DWORD := 16#00000000; (* ISA-18.2 Process Trip Alarms 33..64 Latched Register *)
END_VAR

VAR
    (* ==================== SYSTEM TIMEKEEPING & SCAN CONTROLS ==================== *)
    bFirstScanDone                    : BOOL := FALSE;    (* First-Scan Initialization Flag *)
    dt_s                              : REAL := 0.002;    (* Discrete Execution Step Clamped Interval [s] *)
    rScanTimerAccum_s                 : REAL := 0.0;      (* Total Cumulative Execution Time Base [s] *)
    iLoop                             : INT := 1;         (* Generic Index Counter *)
    jLoop                             : INT := 1;         (* Generic Row/Column Matrix Counter *)
    kLoop                             : INT := 1;         (* Receding-Horizon Stage Index *)
    nLoop                             : INT := 1;         (* General Iterator Counter *)
    iterLoop                          : INT := 1;         (* MPC Projected Gradient Descent Iteration Counter *)

    (* ==================== 8x8 CYBER-PHYSICAL STATE-SPACE MATRICES ==================== *)
    (* States: 1=TurbineSpeed[rpm], 2=CupFilmThick[um], 3=SauterD32[um], 4=PaintFlow[cc/min], *)
    (*         5=TipPressure[bar], 6=VortexVel[m/s], 7=FieldGrad[kV/cm], 8=WetFilmThick[um] *)
    (* Inputs: 1=DriveAir[bar], 2=PumpSpeed[rpm], 3=SA_Ratio[bar], 4=CascadeHV[-kV] *)
    (* Outputs: 1=VotedSpeed[rpm], 2=VotedFlow[cc/min], 3=VotedSA1[bar], 4=SpaceCurrent[uA] *)
    aMat_A                            : ARRAY[1..8, 1..8] OF REAL; (* Discrete State Transition Matrix A *)
    bMat_B                            : ARRAY[1..8, 1..4] OF REAL; (* Discrete Control Input Matrix B *)
    cMat_C                            : ARRAY[1..4, 1..8] OF REAL; (* Discrete Output Measurement Matrix C *)
    dMat_D                            : ARRAY[1..4, 1..4] OF REAL; (* Direct Feedthrough Matrix D *)
    lMat_L                            : ARRAY[1..8, 1..4] OF REAL; (* Discrete Luenberger Observer Gain Matrix L *)
    x_hat                             : ARRAY[1..8] OF REAL;       (* Filtered State Vector Estimate *)
    x_hat_next                        : ARRAY[1..8] OF REAL;       (* Prior Propagated State Vector *)
    y_hat                             : ARRAY[1..4] OF REAL;       (* Predicted Output Vector *)
    y_meas                            : ARRAY[1..4] OF REAL;       (* Physical Voted Measurement Vector *)
    y_innov                           : ARRAY[1..4] OF REAL;       (* Observer Innovation Residual Vector *)

    (* ==================== MPC RECEDING-HORIZON OPTIMIZER DATA STRUCTURES ==================== *)
    mpc_Q_Weights                     : ARRAY[1..8] OF REAL;       (* Quadratic State Penalty Diagonal Matrix Q *)
    mpc_R_Weights                     : ARRAY[1..4] OF REAL;       (* Quadratic Actuator Effort Penalty Matrix R *)
    mpc_P_TerminalWeights             : ARRAY[1..8] OF REAL;       (* Terminal Horizon State Penalty Matrix P *)
    mpc_S_SlewWeights                 : ARRAY[1..4] OF REAL;       (* Actuator Rate-of-Change Slew Penalty Matrix S *)
    mpc_StateSetpoint                 : ARRAY[1..8] OF REAL;       (* Target State Trajectory Reference Vector *)
    mpc_InputSetpoint                 : ARRAY[1..4] OF REAL;       (* Target Steady-State Actuator Vector *)
    mpc_U_Trajectory                  : ARRAY[1..8, 1..4] OF REAL; (* Unrolled Control Horizon Trajectory (N=8) *)
    mpc_X_Trajectory                  : ARRAY[1..8, 1..8] OF REAL; (* Unrolled State Prediction Horizon (N=8) *)
    mpc_Grad_Cost                     : ARRAY[1..8, 1..4] OF REAL; (* Analytic Gradient Vector dJ/dU *)
    mpc_DeltaU                        : ARRAY[1..8, 1..4] OF REAL; (* Actuator Step Slew Matrix *)
    mpc_U_MinBox                      : ARRAY[1..4] OF REAL;       (* Hard Lower Actuator Box Limits *)
    mpc_U_MaxBox                      : ARRAY[1..4] OF REAL;       (* Hard Upper Actuator Box Limits *)
    mpc_SlewMax                       : ARRAY[1..4] OF REAL;       (* Maximum Allowable Slew Rate Per Scan *)
    rMpc_StepSizeAlpha                : REAL := 0.035;             (* PGD Relaxation Optimization Step Size *)
    rMpc_ObjectiveCostJ               : REAL := 0.0;               (* Evaluated Quadratic Cost Function Value *)

    (* ==================== 2oo3 TMR SENSOR VOTING STRUCTURES ==================== *)
    (* Triad 1: Spindle Speed *)
    tmr_Speed_TriadRaw                : ARRAY[1..3] OF REAL;
    tmr_Speed_DiscrepTimer_s          : ARRAY[1..3] OF REAL;
    tmr_Speed_ChannelFault            : ARRAY[1..3] OF BOOL;
    tmr_Speed_HealthyCount            : INT := 3;
    rVoted_TurbineSpeed_rpm           : REAL := 0.0;
    (* Triad 2: Coriolis Paint Flow *)
    tmr_Flow_TriadRaw                 : ARRAY[1..3] OF REAL;
    tmr_Flow_DiscrepTimer_s           : ARRAY[1..3] OF REAL;
    tmr_Flow_ChannelFault             : ARRAY[1..3] OF BOOL;
    tmr_Flow_HealthyCount             : INT := 3;
    rVoted_PaintFlow_cc_min           : REAL := 0.0;
    (* Triad 3: SA1 Shaping Air Pressure *)
    tmr_Sa1_TriadRaw                  : ARRAY[1..3] OF REAL;
    tmr_Sa1_DiscrepTimer_s            : ARRAY[1..3] OF REAL;
    tmr_Sa1_ChannelFault              : ARRAY[1..3] OF BOOL;
    tmr_Sa1_HealthyCount              : INT := 3;
    rVoted_InnerShapingAir_bar        : REAL := 0.0;
    (* Triad 4: Booth Downdraft Velocity *)
    tmr_Draft_TriadRaw                : ARRAY[1..3] OF REAL;
    tmr_Draft_DiscrepTimer_s          : ARRAY[1..3] OF REAL;
    tmr_Draft_ChannelFault            : ARRAY[1..3] OF BOOL;
    tmr_Draft_HealthyCount            : INT := 3;
    rVoted_BoothDowndraft_m_s         : REAL := 0.45;
    (* TMR Discrepancy Thresholds *)
    rTol_SpeedDiscrep_rpm             : REAL := 1200.0;   (* Turbine Speed Allowable Discrepancy [rpm] *)
    rTol_FlowDiscrep_cc_min           : REAL := 15.0;     (* Paint Mass Flow Allowable Discrepancy [cc/min] *)
    rTol_Sa1Discrep_bar               : REAL := 0.25;     (* Shaping Air Pressure Allowable Discrepancy [bar] *)
    rTol_DraftDiscrep_m_s             : REAL := 0.08;     (* Downdraft Velocity Allowable Discrepancy [m/s] *)
    rDiscrepancyPersistLimit_s        : REAL := 0.150;    (* Discrepancy Debounce Persistence Timer [s] *)

    (* ==================== PACKML FINITE STATE MACHINE VARIABLES ==================== *)
    ePackMLCurrentState               : INT := 1;         (* 1=Stopped, 2=Starting, 3=Idle, 4=Execute, etc. *)
    ePackMLPreviousState              : INT := 1;         (* Tracking Previous State for Edge Transitions *)
    rStateDwellTimer_s                : REAL := 0.0;      (* Dwell Duration Accumulator Within Active State [s] *)
    bStateEntryFlag                   : BOOL := TRUE;     (* One-Shot Pulse on State Entry *)
    (* Fast Color Change Sequence Sub-FSM *)
    eColorChangeStep                  : INT := 0;         (* 0=Idle, 1=Dump, 2=Solvent1, 3=Chop1, 4=Solvent2, 5=Chop2, 6=Precharge *)
    rColorStepTimer_s                 : REAL := 0.0;      (* Color Change Sequence Step Timer [s] *)
    rTargetColorStepDuration_s        : REAL := 0.0;      (* Active Color Sub-Step Prescribed Duration [s] *)

    (* ==================== ANSI/ISA-18.2 ALARM MANAGEMENT VARIABLES ==================== *)
    Alm_TripPoint                     : ARRAY[1..64] OF REAL; (* 64 Process Alarm Trip Limits *)
    Alm_Hysteresis                    : ARRAY[1..64] OF REAL; (* Deadband Hysteresis Offsets *)
    Alm_OnDelayPreset_s               : ARRAY[1..64] OF REAL; (* Activation Debounce Presets [s] *)
    Alm_OffDelayPreset_s              : ARRAY[1..64] OF REAL; (* De-activation Clear Debounce Presets [s] *)
    Alm_OnDelayTmr_s                  : ARRAY[1..64] OF REAL; (* Active Timer Accumulators [s] *)
    Alm_OffDelayTmr_s                 : ARRAY[1..64] OF REAL; (* Inactive Clear Timer Accumulators [s] *)
    Alm_Active                        : ARRAY[1..64] OF BOOL; (* Current Condition Exceeds Threshold *)
    Alm_Latched                       : ARRAY[1..64] OF BOOL; (* Latched Alarm State Requiring Reset *)
    Alm_Acked                         : ARRAY[1..64] OF BOOL; (* Operator Acknowledged State *)
    Alm_Shelved                       : ARRAY[1..64] OF BOOL; (* Maintenance Shelved Inhibit Flag *)
    Alm_Escalated                     : ARRAY[1..64] OF BOOL; (* Unacknowledged Time Escalation Flag *)
    Alm_UnackTmr_s                    : ARRAY[1..64] OF REAL; (* Unacknowledged Duration Accumulator [s] *)
    Alm_Priority                      : ARRAY[1..64] OF INT;  (* 1=Diagnostic, 2=Low, 3=Medium, 4=Critical Trip *)
    iFirstOut_AlarmID                 : INT := 0;             (* Root Cause First-Out Alarm Index (1..64) *)

    (* ==================== SAFETY INSTRUMENTED SYSTEM (SIS / SIF) REGISTERS ==================== *)
    bSif_DualChannelMismatch          : BOOL := FALSE;    (* Cat 4 E-Stop Channel Discrepancy Fault *)
    rSif_DiscrepancyTimer_s           : REAL := 0.0;      (* Channel Skew Debounce Accumulator [s] *)
    bSif_SkidGroundImpedanceFault     : BOOL := FALSE;    (* Vehicle Panel Ground Impedance > 10 Ohm Trip *)
    bSif_PurgeDockMismatch            : BOOL := FALSE;    (* Purge Funnel Interlock Violation During Spray *)
    bSif_CombustibleVaporTrip         : BOOL := FALSE;    (* LEL Concentration Exceeded Safe Level Trip *)
    bSif_ThyristorCrowbarFired        : BOOL := FALSE;    (* Electrostatic Arc Quench Discharged *)
    rSif_ArcQuenchRecoveryTimer_s     : REAL := 0.0;      (* High-Voltage Recovery Holdoff Timer [s] *)

    (* ==================== STATISTICAL PROCESS CONTROL (SPC) BUFFERS ==================== *)
    spc_Buffer_WetFilm                : ARRAY[1..50] OF REAL; (* Rolling 50-Panel Wet Film Buffer [um] *)
    spc_Buffer_FlowRate               : ARRAY[1..50] OF REAL; (* Rolling 50-Panel Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed           : ARRAY[1..50] OF REAL; (* Rolling 50-Panel Spindle Speed Buffer [rpm] *)
    nSpc_SampleCount                  : INT := 0;             (* Total Registered Paint Panels in Buffer *)
    nSpc_BufferIndex                  : INT := 1;             (* Circular FIFO Write Pointer *)
    rSpc_SumAccum                     : REAL := 0.0;          (* Arithmetic Sum Accumulator *)
    rSpc_VarianceAccum                : REAL := 0.0;          (* Second-Moment Variance Accumulator *)
    rSpc_Usl_WetFilm_um               : REAL := 37.0;         (* Upper Specification Limit for Wet Film [um] *)
    rSpc_Lsl_WetFilm_um               : REAL := 28.0;         (* Lower Specification Limit for Wet Film [um] *)
END_VAR

(* =================================================================================================== *)
(* PHASE 0: DETERMINISTIC SCAN-PERIOD CLAMPING & FIRST-SCAN CYBER-PHYSICAL INITIALIZATION            *)
(* =================================================================================================== *)
IF rCycleScanDeltaTime_s < 0.0005 THEN
    dt_s := 0.0005; (* Clamped Lower Bound for Numerical Integration Stability [s] *)
ELSIF rCycleScanDeltaTime_s > 0.0200 THEN
    dt_s := 0.0200; (* Clamped Upper Bound for Discrete Task Loop [s] *)
ELSE
    dt_s := rCycleScanDeltaTime_s;
END_IF;

rScanTimerAccum_s := rScanTimerAccum_s + dt_s;

IF NOT bFirstScanDone THEN
    (* ==================== 8x8 DISCRETE STATE TRANSITION MATRIX A (Ts = 2 ms) ==================== *)
    (* Physics coupling between Spindle Aerodynamics, Droplet Breakup, Electrostatic Drift & Film Deposition *)
    aMat_A[1,1] := 0.982500; (* Coupling TurbineSpeed[rpm] <- TurbineSpeed[rpm] *)
    aMat_A[1,2] := -0.015200; (* Coupling TurbineSpeed[rpm] <- CupFilmThick[um] *)
    aMat_A[1,3] := -0.008400; (* Coupling TurbineSpeed[rpm] <- SauterD32[um] *)
    aMat_A[1,4] := 0.012500; (* Coupling TurbineSpeed[rpm] <- PaintFlow[cc/min] *)
    aMat_A[1,5] := 0.004200; (* Coupling TurbineSpeed[rpm] <- TipPressure[bar] *)
    aMat_A[1,6] := 0.001800; (* Coupling TurbineSpeed[rpm] <- VortexVel[m/s] *)
    aMat_A[1,7] := 0.000000; (* Coupling TurbineSpeed[rpm] <- FieldGrad[kV/cm] *)
    aMat_A[1,8] := 0.000000; (* Coupling TurbineSpeed[rpm] <- WetFilmThick[um] *)
    aMat_A[2,1] := 0.003400; (* Coupling CupFilmThick[um] <- TurbineSpeed[rpm] *)
    aMat_A[2,2] := 0.945000; (* Coupling CupFilmThick[um] <- CupFilmThick[um] *)
    aMat_A[2,3] := 0.011200; (* Coupling CupFilmThick[um] <- SauterD32[um] *)
    aMat_A[2,4] := 0.028500; (* Coupling CupFilmThick[um] <- PaintFlow[cc/min] *)
    aMat_A[2,5] := 0.009400; (* Coupling CupFilmThick[um] <- TipPressure[bar] *)
    aMat_A[2,6] := -0.006200; (* Coupling CupFilmThick[um] <- VortexVel[m/s] *)
    aMat_A[2,7] := 0.000000; (* Coupling CupFilmThick[um] <- FieldGrad[kV/cm] *)
    aMat_A[2,8] := 0.000000; (* Coupling CupFilmThick[um] <- WetFilmThick[um] *)
    aMat_A[3,1] := -0.012500; (* Coupling SauterD32[um] <- TurbineSpeed[rpm] *)
    aMat_A[3,2] := 0.045000; (* Coupling SauterD32[um] <- CupFilmThick[um] *)
    aMat_A[3,3] := 0.922000; (* Coupling SauterD32[um] <- SauterD32[um] *)
    aMat_A[3,4] := 0.016500; (* Coupling SauterD32[um] <- PaintFlow[cc/min] *)
    aMat_A[3,5] := -0.008200; (* Coupling SauterD32[um] <- TipPressure[bar] *)
    aMat_A[3,6] := -0.014500; (* Coupling SauterD32[um] <- VortexVel[m/s] *)
    aMat_A[3,7] := -0.005500; (* Coupling SauterD32[um] <- FieldGrad[kV/cm] *)
    aMat_A[3,8] := 0.000000; (* Coupling SauterD32[um] <- WetFilmThick[um] *)
    aMat_A[4,1] := 0.000000; (* Coupling PaintFlow[cc/min] <- TurbineSpeed[rpm] *)
    aMat_A[4,2] := 0.002500; (* Coupling PaintFlow[cc/min] <- CupFilmThick[um] *)
    aMat_A[4,3] := 0.000000; (* Coupling PaintFlow[cc/min] <- SauterD32[um] *)
    aMat_A[4,4] := 0.968000; (* Coupling PaintFlow[cc/min] <- PaintFlow[cc/min] *)
    aMat_A[4,5] := 0.038500; (* Coupling PaintFlow[cc/min] <- TipPressure[bar] *)
    aMat_A[4,6] := 0.000000; (* Coupling PaintFlow[cc/min] <- VortexVel[m/s] *)
    aMat_A[4,7] := 0.000000; (* Coupling PaintFlow[cc/min] <- FieldGrad[kV/cm] *)
    aMat_A[4,8] := 0.000000; (* Coupling PaintFlow[cc/min] <- WetFilmThick[um] *)
    aMat_A[5,1] := 0.001200; (* Coupling TipPressure[bar] <- TurbineSpeed[rpm] *)
    aMat_A[5,2] := 0.000000; (* Coupling TipPressure[bar] <- CupFilmThick[um] *)
    aMat_A[5,3] := 0.000000; (* Coupling TipPressure[bar] <- SauterD32[um] *)
    aMat_A[5,4] := -0.018500; (* Coupling TipPressure[bar] <- PaintFlow[cc/min] *)
    aMat_A[5,5] := 0.932000; (* Coupling TipPressure[bar] <- TipPressure[bar] *)
    aMat_A[5,6] := 0.004500; (* Coupling TipPressure[bar] <- VortexVel[m/s] *)
    aMat_A[5,7] := 0.000000; (* Coupling TipPressure[bar] <- FieldGrad[kV/cm] *)
    aMat_A[5,8] := 0.000000; (* Coupling TipPressure[bar] <- WetFilmThick[um] *)
    aMat_A[6,1] := 0.008500; (* Coupling VortexVel[m/s] <- TurbineSpeed[rpm] *)
    aMat_A[6,2] := -0.004200; (* Coupling VortexVel[m/s] <- CupFilmThick[um] *)
    aMat_A[6,3] := -0.006500; (* Coupling VortexVel[m/s] <- SauterD32[um] *)
    aMat_A[6,4] := 0.000000; (* Coupling VortexVel[m/s] <- PaintFlow[cc/min] *)
    aMat_A[6,5] := 0.000000; (* Coupling VortexVel[m/s] <- TipPressure[bar] *)
    aMat_A[6,6] := 0.954000; (* Coupling VortexVel[m/s] <- VortexVel[m/s] *)
    aMat_A[6,7] := 0.001200; (* Coupling VortexVel[m/s] <- FieldGrad[kV/cm] *)
    aMat_A[6,8] := 0.000000; (* Coupling VortexVel[m/s] <- WetFilmThick[um] *)
    aMat_A[7,1] := 0.000000; (* Coupling FieldGrad[kV/cm] <- TurbineSpeed[rpm] *)
    aMat_A[7,2] := 0.000000; (* Coupling FieldGrad[kV/cm] <- CupFilmThick[um] *)
    aMat_A[7,3] := 0.002200; (* Coupling FieldGrad[kV/cm] <- SauterD32[um] *)
    aMat_A[7,4] := 0.001500; (* Coupling FieldGrad[kV/cm] <- PaintFlow[cc/min] *)
    aMat_A[7,5] := 0.000000; (* Coupling FieldGrad[kV/cm] <- TipPressure[bar] *)
    aMat_A[7,6] := 0.000800; (* Coupling FieldGrad[kV/cm] <- VortexVel[m/s] *)
    aMat_A[7,7] := 0.975000; (* Coupling FieldGrad[kV/cm] <- FieldGrad[kV/cm] *)
    aMat_A[7,8] := 0.000000; (* Coupling FieldGrad[kV/cm] <- WetFilmThick[um] *)
    aMat_A[8,1] := 0.004500; (* Coupling WetFilmThick[um] <- TurbineSpeed[rpm] *)
    aMat_A[8,2] := 0.018500; (* Coupling WetFilmThick[um] <- CupFilmThick[um] *)
    aMat_A[8,3] := -0.024500; (* Coupling WetFilmThick[um] <- SauterD32[um] *)
    aMat_A[8,4] := 0.042500; (* Coupling WetFilmThick[um] <- PaintFlow[cc/min] *)
    aMat_A[8,5] := 0.006500; (* Coupling WetFilmThick[um] <- TipPressure[bar] *)
    aMat_A[8,6] := 0.018200; (* Coupling WetFilmThick[um] <- VortexVel[m/s] *)
    aMat_A[8,7] := 0.038500; (* Coupling WetFilmThick[um] <- FieldGrad[kV/cm] *)
    aMat_A[8,8] := 0.915000; (* Coupling WetFilmThick[um] <- WetFilmThick[um] *)

    (* ==================== 8x4 CONTROL INPUT COUPLING MATRIX B ==================== *)
    (* Inputs: 1=DriveAir[bar], 2=PumpSpeed[rpm], 3=SA_Ratio[bar], 4=CascadeHV[-kV] *)
    bMat_B[1,1] := 425.500000; (* Transfer TurbineSpeed[rpm] <- DriveAir[bar] *)
    bMat_B[1,2] := 0.000000; (* Transfer TurbineSpeed[rpm] <- PumpSpeed[rpm] *)
    bMat_B[1,3] := -8.500000; (* Transfer TurbineSpeed[rpm] <- SA_Ratio[bar] *)
    bMat_B[1,4] := 0.000000; (* Transfer TurbineSpeed[rpm] <- CascadeHV[-kV] *)
    bMat_B[2,1] := -0.125000; (* Transfer CupFilmThick[um] <- DriveAir[bar] *)
    bMat_B[2,2] := 0.045200; (* Transfer CupFilmThick[um] <- PumpSpeed[rpm] *)
    bMat_B[2,3] := -0.018500; (* Transfer CupFilmThick[um] <- SA_Ratio[bar] *)
    bMat_B[2,4] := 0.000000; (* Transfer CupFilmThick[um] <- CascadeHV[-kV] *)
    bMat_B[3,1] := -0.450000; (* Transfer SauterD32[um] <- DriveAir[bar] *)
    bMat_B[3,2] := 0.018500; (* Transfer SauterD32[um] <- PumpSpeed[rpm] *)
    bMat_B[3,3] := -0.142000; (* Transfer SauterD32[um] <- SA_Ratio[bar] *)
    bMat_B[3,4] := -0.028500; (* Transfer SauterD32[um] <- CascadeHV[-kV] *)
    bMat_B[4,1] := 0.000000; (* Transfer PaintFlow[cc/min] <- DriveAir[bar] *)
    bMat_B[4,2] := 1.854000; (* Transfer PaintFlow[cc/min] <- PumpSpeed[rpm] *)
    bMat_B[4,3] := 0.000000; (* Transfer PaintFlow[cc/min] <- SA_Ratio[bar] *)
    bMat_B[4,4] := 0.000000; (* Transfer PaintFlow[cc/min] <- CascadeHV[-kV] *)
    bMat_B[5,1] := 0.000000; (* Transfer TipPressure[bar] <- DriveAir[bar] *)
    bMat_B[5,2] := 0.038500; (* Transfer TipPressure[bar] <- PumpSpeed[rpm] *)
    bMat_B[5,3] := 0.000000; (* Transfer TipPressure[bar] <- SA_Ratio[bar] *)
    bMat_B[5,4] := 0.000000; (* Transfer TipPressure[bar] <- CascadeHV[-kV] *)
    bMat_B[6,1] := 1.450000; (* Transfer VortexVel[m/s] <- DriveAir[bar] *)
    bMat_B[6,2] := 0.000000; (* Transfer VortexVel[m/s] <- PumpSpeed[rpm] *)
    bMat_B[6,3] := 4.850000; (* Transfer VortexVel[m/s] <- SA_Ratio[bar] *)
    bMat_B[6,4] := 0.000000; (* Transfer VortexVel[m/s] <- CascadeHV[-kV] *)
    bMat_B[7,1] := 0.000000; (* Transfer FieldGrad[kV/cm] <- DriveAir[bar] *)
    bMat_B[7,2] := 0.000000; (* Transfer FieldGrad[kV/cm] <- PumpSpeed[rpm] *)
    bMat_B[7,3] := 0.000000; (* Transfer FieldGrad[kV/cm] <- SA_Ratio[bar] *)
    bMat_B[7,4] := 0.485000; (* Transfer FieldGrad[kV/cm] <- CascadeHV[-kV] *)
    bMat_B[8,1] := 0.025000; (* Transfer WetFilmThick[um] <- DriveAir[bar] *)
    bMat_B[8,2] := 0.082500; (* Transfer WetFilmThick[um] <- PumpSpeed[rpm] *)
    bMat_B[8,3] := 0.014500; (* Transfer WetFilmThick[um] <- SA_Ratio[bar] *)
    bMat_B[8,4] := 0.095000; (* Transfer WetFilmThick[um] <- CascadeHV[-kV] *)

    (* ==================== 4x8 MEASUREMENT OUTPUT MATRIX C ==================== *)
    (* Measurements: 1=VotedSpeed[rpm], 2=VotedFlow[cc/min], 3=VotedSA1[bar], 4=SpaceCurrent[uA] *)
    cMat_C[1,1] := 1.000000; (* Output VotedSpeed[rpm] <- TurbineSpeed[rpm] *)
    cMat_C[1,2] := 0.000000; (* Output VotedSpeed[rpm] <- CupFilmThick[um] *)
    cMat_C[1,3] := 0.000000; (* Output VotedSpeed[rpm] <- SauterD32[um] *)
    cMat_C[1,4] := 0.000000; (* Output VotedSpeed[rpm] <- PaintFlow[cc/min] *)
    cMat_C[1,5] := 0.000000; (* Output VotedSpeed[rpm] <- TipPressure[bar] *)
    cMat_C[1,6] := 0.000000; (* Output VotedSpeed[rpm] <- VortexVel[m/s] *)
    cMat_C[1,7] := 0.000000; (* Output VotedSpeed[rpm] <- FieldGrad[kV/cm] *)
    cMat_C[1,8] := 0.000000; (* Output VotedSpeed[rpm] <- WetFilmThick[um] *)
    cMat_C[2,1] := 0.000000; (* Output VotedFlow[cc/min] <- TurbineSpeed[rpm] *)
    cMat_C[2,2] := 0.000000; (* Output VotedFlow[cc/min] <- CupFilmThick[um] *)
    cMat_C[2,3] := 0.000000; (* Output VotedFlow[cc/min] <- SauterD32[um] *)
    cMat_C[2,4] := 1.000000; (* Output VotedFlow[cc/min] <- PaintFlow[cc/min] *)
    cMat_C[2,5] := 0.000000; (* Output VotedFlow[cc/min] <- TipPressure[bar] *)
    cMat_C[2,6] := 0.000000; (* Output VotedFlow[cc/min] <- VortexVel[m/s] *)
    cMat_C[2,7] := 0.000000; (* Output VotedFlow[cc/min] <- FieldGrad[kV/cm] *)
    cMat_C[2,8] := 0.000000; (* Output VotedFlow[cc/min] <- WetFilmThick[um] *)
    cMat_C[3,1] := 0.000000; (* Output VotedSA1[bar] <- TurbineSpeed[rpm] *)
    cMat_C[3,2] := 0.000000; (* Output VotedSA1[bar] <- CupFilmThick[um] *)
    cMat_C[3,3] := 0.000000; (* Output VotedSA1[bar] <- SauterD32[um] *)
    cMat_C[3,4] := 0.000000; (* Output VotedSA1[bar] <- PaintFlow[cc/min] *)
    cMat_C[3,5] := 0.000000; (* Output VotedSA1[bar] <- TipPressure[bar] *)
    cMat_C[3,6] := 0.285000; (* Output VotedSA1[bar] <- VortexVel[m/s] *)
    cMat_C[3,7] := 0.000000; (* Output VotedSA1[bar] <- FieldGrad[kV/cm] *)
    cMat_C[3,8] := 0.000000; (* Output VotedSA1[bar] <- WetFilmThick[um] *)
    cMat_C[4,1] := 0.000000; (* Output SpaceCurrent[uA] <- TurbineSpeed[rpm] *)
    cMat_C[4,2] := 0.000000; (* Output SpaceCurrent[uA] <- CupFilmThick[um] *)
    cMat_C[4,3] := 0.000000; (* Output SpaceCurrent[uA] <- SauterD32[um] *)
    cMat_C[4,4] := 0.000000; (* Output SpaceCurrent[uA] <- PaintFlow[cc/min] *)
    cMat_C[4,5] := 0.000000; (* Output SpaceCurrent[uA] <- TipPressure[bar] *)
    cMat_C[4,6] := 0.000000; (* Output SpaceCurrent[uA] <- VortexVel[m/s] *)
    cMat_C[4,7] := 2.450000; (* Output SpaceCurrent[uA] <- FieldGrad[kV/cm] *)
    cMat_C[4,8] := 0.000000; (* Output SpaceCurrent[uA] <- WetFilmThick[um] *)

    (* ==================== 4x4 DIRECT FEEDTHROUGH MATRIX D ==================== *)
    dMat_D[1,1] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[1,2] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[1,3] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[1,4] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[2,1] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[2,2] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[2,3] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[2,4] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[3,1] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[3,2] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[3,3] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[3,4] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[4,1] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[4,2] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[4,3] := 0.000000; (* Direct Feedthrough Isolation *)
    dMat_D[4,4] := 0.000000; (* Direct Feedthrough Isolation *)

    (* ==================== 8x4 LUENBERGER OBSERVER GAIN MATRIX L ==================== *)
    lMat_L[1,1] := 0.185000; (* Observer Gain TurbineSpeed[rpm] <- VotedSpeed[rpm] *)
    lMat_L[1,2] := 0.000000; (* Observer Gain TurbineSpeed[rpm] <- VotedFlow[cc/min] *)
    lMat_L[1,3] := 0.000000; (* Observer Gain TurbineSpeed[rpm] <- VotedSA1[bar] *)
    lMat_L[1,4] := 0.000000; (* Observer Gain TurbineSpeed[rpm] <- SpaceCurrent[uA] *)
    lMat_L[2,1] := 0.001200; (* Observer Gain CupFilmThick[um] <- VotedSpeed[rpm] *)
    lMat_L[2,2] := 0.008500; (* Observer Gain CupFilmThick[um] <- VotedFlow[cc/min] *)
    lMat_L[2,3] := 0.000000; (* Observer Gain CupFilmThick[um] <- VotedSA1[bar] *)
    lMat_L[2,4] := 0.000000; (* Observer Gain CupFilmThick[um] <- SpaceCurrent[uA] *)
    lMat_L[3,1] := -0.004500; (* Observer Gain SauterD32[um] <- VotedSpeed[rpm] *)
    lMat_L[3,2] := 0.004200; (* Observer Gain SauterD32[um] <- VotedFlow[cc/min] *)
    lMat_L[3,3] := -0.012500; (* Observer Gain SauterD32[um] <- VotedSA1[bar] *)
    lMat_L[3,4] := -0.001800; (* Observer Gain SauterD32[um] <- SpaceCurrent[uA] *)
    lMat_L[4,1] := 0.000000; (* Observer Gain PaintFlow[cc/min] <- VotedSpeed[rpm] *)
    lMat_L[4,2] := 0.245000; (* Observer Gain PaintFlow[cc/min] <- VotedFlow[cc/min] *)
    lMat_L[4,3] := 0.000000; (* Observer Gain PaintFlow[cc/min] <- VotedSA1[bar] *)
    lMat_L[4,4] := 0.000000; (* Observer Gain PaintFlow[cc/min] <- SpaceCurrent[uA] *)
    lMat_L[5,1] := 0.000000; (* Observer Gain TipPressure[bar] <- VotedSpeed[rpm] *)
    lMat_L[5,2] := 0.015000; (* Observer Gain TipPressure[bar] <- VotedFlow[cc/min] *)
    lMat_L[5,3] := 0.000000; (* Observer Gain TipPressure[bar] <- VotedSA1[bar] *)
    lMat_L[5,4] := 0.000000; (* Observer Gain TipPressure[bar] <- SpaceCurrent[uA] *)
    lMat_L[6,1] := 0.002800; (* Observer Gain VortexVel[m/s] <- VotedSpeed[rpm] *)
    lMat_L[6,2] := 0.000000; (* Observer Gain VortexVel[m/s] <- VotedFlow[cc/min] *)
    lMat_L[6,3] := 0.315000; (* Observer Gain VortexVel[m/s] <- VotedSA1[bar] *)
    lMat_L[6,4] := 0.000000; (* Observer Gain VortexVel[m/s] <- SpaceCurrent[uA] *)
    lMat_L[7,1] := 0.000000; (* Observer Gain FieldGrad[kV/cm] <- VotedSpeed[rpm] *)
    lMat_L[7,2] := 0.000000; (* Observer Gain FieldGrad[kV/cm] <- VotedFlow[cc/min] *)
    lMat_L[7,3] := 0.000000; (* Observer Gain FieldGrad[kV/cm] <- VotedSA1[bar] *)
    lMat_L[7,4] := 0.195000; (* Observer Gain FieldGrad[kV/cm] <- SpaceCurrent[uA] *)
    lMat_L[8,1] := 0.000800; (* Observer Gain WetFilmThick[um] <- VotedSpeed[rpm] *)
    lMat_L[8,2] := 0.012000; (* Observer Gain WetFilmThick[um] <- VotedFlow[cc/min] *)
    lMat_L[8,3] := 0.008500; (* Observer Gain WetFilmThick[um] <- VotedSA1[bar] *)
    lMat_L[8,4] := 0.024500; (* Observer Gain WetFilmThick[um] <- SpaceCurrent[uA] *)

    (* ==================== MPC QUADRATIC COST PENALTY MATRICES (Q, R, P, S) ==================== *)
    mpc_Q_Weights[1] := 0.015000; (* State Penalty Q[1]: TurbineSpeed[rpm] *)
    mpc_Q_Weights[2] := 2.500000; (* State Penalty Q[2]: CupFilmThick[um] *)
    mpc_Q_Weights[3] := 4.800000; (* State Penalty Q[3]: SauterD32[um] *)
    mpc_Q_Weights[4] := 1.250000; (* State Penalty Q[4]: PaintFlow[cc/min] *)
    mpc_Q_Weights[5] := 3.400000; (* State Penalty Q[5]: TipPressure[bar] *)
    mpc_Q_Weights[6] := 1.850000; (* State Penalty Q[6]: VortexVel[m/s] *)
    mpc_Q_Weights[7] := 5.200000; (* State Penalty Q[7]: FieldGrad[kV/cm] *)
    mpc_Q_Weights[8] := 18.500000; (* State Penalty Q[8]: WetFilmThick[um] *)
    mpc_R_Weights[1] := 0.450000; (* Actuator Effort Penalty R[1]: DriveAir[bar] *)
    mpc_R_Weights[2] := 0.150000; (* Actuator Effort Penalty R[2]: PumpSpeed[rpm] *)
    mpc_R_Weights[3] := 0.850000; (* Actuator Effort Penalty R[3]: SA_Ratio[bar] *)
    mpc_R_Weights[4] := 0.250000; (* Actuator Effort Penalty R[4]: CascadeHV[-kV] *)
    mpc_P_TerminalWeights[1] := 0.035000; (* Terminal Cost P[1]: TurbineSpeed[rpm] *)
    mpc_P_TerminalWeights[2] := 5.200000; (* Terminal Cost P[2]: CupFilmThick[um] *)
    mpc_P_TerminalWeights[3] := 9.600000; (* Terminal Cost P[3]: SauterD32[um] *)
    mpc_P_TerminalWeights[4] := 2.800000; (* Terminal Cost P[4]: PaintFlow[cc/min] *)
    mpc_P_TerminalWeights[5] := 6.500000; (* Terminal Cost P[5]: TipPressure[bar] *)
    mpc_P_TerminalWeights[6] := 3.750000; (* Terminal Cost P[6]: VortexVel[m/s] *)
    mpc_P_TerminalWeights[7] := 10.400000; (* Terminal Cost P[7]: FieldGrad[kV/cm] *)
    mpc_P_TerminalWeights[8] := 45.000000; (* Terminal Cost P[8]: WetFilmThick[um] *)
    mpc_S_SlewWeights[1] := 1.250000; (* Slew Rate Penalty S[1]: DriveAir[bar] *)
    mpc_S_SlewWeights[2] := 0.550000; (* Slew Rate Penalty S[2]: PumpSpeed[rpm] *)
    mpc_S_SlewWeights[3] := 2.100000; (* Slew Rate Penalty S[3]: SA_Ratio[bar] *)
    mpc_S_SlewWeights[4] := 0.850000; (* Slew Rate Penalty S[4]: CascadeHV[-kV] *)

    (* ==================== MPC ACTUATOR HARD BOX CONSTRAINTS & SLEW LIMITS ==================== *)
    mpc_U_MinBox[1] := 0.50; (* Actuator DriveAir[bar] Minimum Safe Hard Limit *)
    mpc_U_MaxBox[1] := 6.50; (* Actuator DriveAir[bar] Maximum Safe Hard Limit *)
    mpc_SlewMax[1] := 0.25; (* Actuator DriveAir[bar] Slew Rate Limit Per Scan *)
    mpc_U_MinBox[2] := 5.00; (* Actuator PumpSpeed[rpm] Minimum Safe Hard Limit *)
    mpc_U_MaxBox[2] := 95.00; (* Actuator PumpSpeed[rpm] Maximum Safe Hard Limit *)
    mpc_SlewMax[2] := 4.50; (* Actuator PumpSpeed[rpm] Slew Rate Limit Per Scan *)
    mpc_U_MinBox[3] := 0.20; (* Actuator SA_Ratio[bar] Minimum Safe Hard Limit *)
    mpc_U_MaxBox[3] := 5.80; (* Actuator SA_Ratio[bar] Maximum Safe Hard Limit *)
    mpc_SlewMax[3] := 0.20; (* Actuator SA_Ratio[bar] Slew Rate Limit Per Scan *)
    mpc_U_MinBox[4] := -90.00; (* Actuator CascadeHV[-kV] Minimum Safe Hard Limit *)
    mpc_U_MaxBox[4] := 0.00; (* Actuator CascadeHV[-kV] Maximum Safe Hard Limit *)
    mpc_SlewMax[4] := 3.50; (* Actuator CascadeHV[-kV] Slew Rate Limit Per Scan *)

    (* ==================== MPC TRAJECTORY INITIALIZATION ==================== *)
    mpc_U_Trajectory[1,1] := 0.0; (* Warm-Start Control Horizon Stage k=1, Input 1 *)
    mpc_U_Trajectory[1,2] := 0.0; (* Warm-Start Control Horizon Stage k=1, Input 2 *)
    mpc_U_Trajectory[1,3] := 0.0; (* Warm-Start Control Horizon Stage k=1, Input 3 *)
    mpc_U_Trajectory[1,4] := 0.0; (* Warm-Start Control Horizon Stage k=1, Input 4 *)
    mpc_X_Trajectory[1,1] := 0.0; (* State Prediction Horizon Stage k=1, State 1 *)
    mpc_X_Trajectory[1,2] := 0.0; (* State Prediction Horizon Stage k=1, State 2 *)
    mpc_X_Trajectory[1,3] := 0.0; (* State Prediction Horizon Stage k=1, State 3 *)
    mpc_X_Trajectory[1,4] := 0.0; (* State Prediction Horizon Stage k=1, State 4 *)
    mpc_X_Trajectory[1,5] := 0.0; (* State Prediction Horizon Stage k=1, State 5 *)
    mpc_X_Trajectory[1,6] := 0.0; (* State Prediction Horizon Stage k=1, State 6 *)
    mpc_X_Trajectory[1,7] := 0.0; (* State Prediction Horizon Stage k=1, State 7 *)
    mpc_X_Trajectory[1,8] := 0.0; (* State Prediction Horizon Stage k=1, State 8 *)
    mpc_U_Trajectory[2,1] := 0.0; (* Warm-Start Control Horizon Stage k=2, Input 1 *)
    mpc_U_Trajectory[2,2] := 0.0; (* Warm-Start Control Horizon Stage k=2, Input 2 *)
    mpc_U_Trajectory[2,3] := 0.0; (* Warm-Start Control Horizon Stage k=2, Input 3 *)
    mpc_U_Trajectory[2,4] := 0.0; (* Warm-Start Control Horizon Stage k=2, Input 4 *)
    mpc_X_Trajectory[2,1] := 0.0; (* State Prediction Horizon Stage k=2, State 1 *)
    mpc_X_Trajectory[2,2] := 0.0; (* State Prediction Horizon Stage k=2, State 2 *)
    mpc_X_Trajectory[2,3] := 0.0; (* State Prediction Horizon Stage k=2, State 3 *)
    mpc_X_Trajectory[2,4] := 0.0; (* State Prediction Horizon Stage k=2, State 4 *)
    mpc_X_Trajectory[2,5] := 0.0; (* State Prediction Horizon Stage k=2, State 5 *)
    mpc_X_Trajectory[2,6] := 0.0; (* State Prediction Horizon Stage k=2, State 6 *)
    mpc_X_Trajectory[2,7] := 0.0; (* State Prediction Horizon Stage k=2, State 7 *)
    mpc_X_Trajectory[2,8] := 0.0; (* State Prediction Horizon Stage k=2, State 8 *)
    mpc_U_Trajectory[3,1] := 0.0; (* Warm-Start Control Horizon Stage k=3, Input 1 *)
    mpc_U_Trajectory[3,2] := 0.0; (* Warm-Start Control Horizon Stage k=3, Input 2 *)
    mpc_U_Trajectory[3,3] := 0.0; (* Warm-Start Control Horizon Stage k=3, Input 3 *)
    mpc_U_Trajectory[3,4] := 0.0; (* Warm-Start Control Horizon Stage k=3, Input 4 *)
    mpc_X_Trajectory[3,1] := 0.0; (* State Prediction Horizon Stage k=3, State 1 *)
    mpc_X_Trajectory[3,2] := 0.0; (* State Prediction Horizon Stage k=3, State 2 *)
    mpc_X_Trajectory[3,3] := 0.0; (* State Prediction Horizon Stage k=3, State 3 *)
    mpc_X_Trajectory[3,4] := 0.0; (* State Prediction Horizon Stage k=3, State 4 *)
    mpc_X_Trajectory[3,5] := 0.0; (* State Prediction Horizon Stage k=3, State 5 *)
    mpc_X_Trajectory[3,6] := 0.0; (* State Prediction Horizon Stage k=3, State 6 *)
    mpc_X_Trajectory[3,7] := 0.0; (* State Prediction Horizon Stage k=3, State 7 *)
    mpc_X_Trajectory[3,8] := 0.0; (* State Prediction Horizon Stage k=3, State 8 *)
    mpc_U_Trajectory[4,1] := 0.0; (* Warm-Start Control Horizon Stage k=4, Input 1 *)
    mpc_U_Trajectory[4,2] := 0.0; (* Warm-Start Control Horizon Stage k=4, Input 2 *)
    mpc_U_Trajectory[4,3] := 0.0; (* Warm-Start Control Horizon Stage k=4, Input 3 *)
    mpc_U_Trajectory[4,4] := 0.0; (* Warm-Start Control Horizon Stage k=4, Input 4 *)
    mpc_X_Trajectory[4,1] := 0.0; (* State Prediction Horizon Stage k=4, State 1 *)
    mpc_X_Trajectory[4,2] := 0.0; (* State Prediction Horizon Stage k=4, State 2 *)
    mpc_X_Trajectory[4,3] := 0.0; (* State Prediction Horizon Stage k=4, State 3 *)
    mpc_X_Trajectory[4,4] := 0.0; (* State Prediction Horizon Stage k=4, State 4 *)
    mpc_X_Trajectory[4,5] := 0.0; (* State Prediction Horizon Stage k=4, State 5 *)
    mpc_X_Trajectory[4,6] := 0.0; (* State Prediction Horizon Stage k=4, State 6 *)
    mpc_X_Trajectory[4,7] := 0.0; (* State Prediction Horizon Stage k=4, State 7 *)
    mpc_X_Trajectory[4,8] := 0.0; (* State Prediction Horizon Stage k=4, State 8 *)
    mpc_U_Trajectory[5,1] := 0.0; (* Warm-Start Control Horizon Stage k=5, Input 1 *)
    mpc_U_Trajectory[5,2] := 0.0; (* Warm-Start Control Horizon Stage k=5, Input 2 *)
    mpc_U_Trajectory[5,3] := 0.0; (* Warm-Start Control Horizon Stage k=5, Input 3 *)
    mpc_U_Trajectory[5,4] := 0.0; (* Warm-Start Control Horizon Stage k=5, Input 4 *)
    mpc_X_Trajectory[5,1] := 0.0; (* State Prediction Horizon Stage k=5, State 1 *)
    mpc_X_Trajectory[5,2] := 0.0; (* State Prediction Horizon Stage k=5, State 2 *)
    mpc_X_Trajectory[5,3] := 0.0; (* State Prediction Horizon Stage k=5, State 3 *)
    mpc_X_Trajectory[5,4] := 0.0; (* State Prediction Horizon Stage k=5, State 4 *)
    mpc_X_Trajectory[5,5] := 0.0; (* State Prediction Horizon Stage k=5, State 5 *)
    mpc_X_Trajectory[5,6] := 0.0; (* State Prediction Horizon Stage k=5, State 6 *)
    mpc_X_Trajectory[5,7] := 0.0; (* State Prediction Horizon Stage k=5, State 7 *)
    mpc_X_Trajectory[5,8] := 0.0; (* State Prediction Horizon Stage k=5, State 8 *)
    mpc_U_Trajectory[6,1] := 0.0; (* Warm-Start Control Horizon Stage k=6, Input 1 *)
    mpc_U_Trajectory[6,2] := 0.0; (* Warm-Start Control Horizon Stage k=6, Input 2 *)
    mpc_U_Trajectory[6,3] := 0.0; (* Warm-Start Control Horizon Stage k=6, Input 3 *)
    mpc_U_Trajectory[6,4] := 0.0; (* Warm-Start Control Horizon Stage k=6, Input 4 *)
    mpc_X_Trajectory[6,1] := 0.0; (* State Prediction Horizon Stage k=6, State 1 *)
    mpc_X_Trajectory[6,2] := 0.0; (* State Prediction Horizon Stage k=6, State 2 *)
    mpc_X_Trajectory[6,3] := 0.0; (* State Prediction Horizon Stage k=6, State 3 *)
    mpc_X_Trajectory[6,4] := 0.0; (* State Prediction Horizon Stage k=6, State 4 *)
    mpc_X_Trajectory[6,5] := 0.0; (* State Prediction Horizon Stage k=6, State 5 *)
    mpc_X_Trajectory[6,6] := 0.0; (* State Prediction Horizon Stage k=6, State 6 *)
    mpc_X_Trajectory[6,7] := 0.0; (* State Prediction Horizon Stage k=6, State 7 *)
    mpc_X_Trajectory[6,8] := 0.0; (* State Prediction Horizon Stage k=6, State 8 *)
    mpc_U_Trajectory[7,1] := 0.0; (* Warm-Start Control Horizon Stage k=7, Input 1 *)
    mpc_U_Trajectory[7,2] := 0.0; (* Warm-Start Control Horizon Stage k=7, Input 2 *)
    mpc_U_Trajectory[7,3] := 0.0; (* Warm-Start Control Horizon Stage k=7, Input 3 *)
    mpc_U_Trajectory[7,4] := 0.0; (* Warm-Start Control Horizon Stage k=7, Input 4 *)
    mpc_X_Trajectory[7,1] := 0.0; (* State Prediction Horizon Stage k=7, State 1 *)
    mpc_X_Trajectory[7,2] := 0.0; (* State Prediction Horizon Stage k=7, State 2 *)
    mpc_X_Trajectory[7,3] := 0.0; (* State Prediction Horizon Stage k=7, State 3 *)
    mpc_X_Trajectory[7,4] := 0.0; (* State Prediction Horizon Stage k=7, State 4 *)
    mpc_X_Trajectory[7,5] := 0.0; (* State Prediction Horizon Stage k=7, State 5 *)
    mpc_X_Trajectory[7,6] := 0.0; (* State Prediction Horizon Stage k=7, State 6 *)
    mpc_X_Trajectory[7,7] := 0.0; (* State Prediction Horizon Stage k=7, State 7 *)
    mpc_X_Trajectory[7,8] := 0.0; (* State Prediction Horizon Stage k=7, State 8 *)
    mpc_U_Trajectory[8,1] := 0.0; (* Warm-Start Control Horizon Stage k=8, Input 1 *)
    mpc_U_Trajectory[8,2] := 0.0; (* Warm-Start Control Horizon Stage k=8, Input 2 *)
    mpc_U_Trajectory[8,3] := 0.0; (* Warm-Start Control Horizon Stage k=8, Input 3 *)
    mpc_U_Trajectory[8,4] := 0.0; (* Warm-Start Control Horizon Stage k=8, Input 4 *)
    mpc_X_Trajectory[8,1] := 0.0; (* State Prediction Horizon Stage k=8, State 1 *)
    mpc_X_Trajectory[8,2] := 0.0; (* State Prediction Horizon Stage k=8, State 2 *)
    mpc_X_Trajectory[8,3] := 0.0; (* State Prediction Horizon Stage k=8, State 3 *)
    mpc_X_Trajectory[8,4] := 0.0; (* State Prediction Horizon Stage k=8, State 4 *)
    mpc_X_Trajectory[8,5] := 0.0; (* State Prediction Horizon Stage k=8, State 5 *)
    mpc_X_Trajectory[8,6] := 0.0; (* State Prediction Horizon Stage k=8, State 6 *)
    mpc_X_Trajectory[8,7] := 0.0; (* State Prediction Horizon Stage k=8, State 7 *)
    mpc_X_Trajectory[8,8] := 0.0; (* State Prediction Horizon Stage k=8, State 8 *)

    (* ==================== ANSI/ISA-18.2 ALARM PARAMETERS INITIALIZATION (64 ALARMS) ==================== *)
    (* Alarm 01: Spindle Overspeed Trip HH *)
    Alm_TripPoint[1] := 71000.000;
    Alm_Hysteresis[1] := 500.000;
    Alm_OnDelayPreset_s[1] := 0.050;
    Alm_OffDelayPreset_s[1] := 0.100;
    Alm_Priority[1] := 4;
    Alm_Active[1] := FALSE;
    Alm_Latched[1] := FALSE;
    Alm_Acked[1] := TRUE;
    Alm_Shelved[1] := FALSE;
    Alm_Escalated[1] := FALSE;
    Alm_OnDelayTmr_s[1] := 0.0;
    Alm_OffDelayTmr_s[1] := 0.0;
    Alm_UnackTmr_s[1] := 0.0;
    (* Alarm 02: Spindle High Warning H *)
    Alm_TripPoint[2] := 66000.000;
    Alm_Hysteresis[2] := 500.000;
    Alm_OnDelayPreset_s[2] := 0.200;
    Alm_OffDelayPreset_s[2] := 0.200;
    Alm_Priority[2] := 3;
    Alm_Active[2] := FALSE;
    Alm_Latched[2] := FALSE;
    Alm_Acked[2] := TRUE;
    Alm_Shelved[2] := FALSE;
    Alm_Escalated[2] := FALSE;
    Alm_OnDelayTmr_s[2] := 0.0;
    Alm_OffDelayTmr_s[2] := 0.0;
    Alm_UnackTmr_s[2] := 0.0;
    (* Alarm 03: Spindle Low Warning L *)
    Alm_TripPoint[3] := 18000.000;
    Alm_Hysteresis[3] := 500.000;
    Alm_OnDelayPreset_s[3] := 0.200;
    Alm_OffDelayPreset_s[3] := 0.200;
    Alm_Priority[3] := 2;
    Alm_Active[3] := FALSE;
    Alm_Latched[3] := FALSE;
    Alm_Acked[3] := TRUE;
    Alm_Shelved[3] := FALSE;
    Alm_Escalated[3] := FALSE;
    Alm_OnDelayTmr_s[3] := 0.0;
    Alm_OffDelayTmr_s[3] := 0.0;
    Alm_UnackTmr_s[3] := 0.0;
    (* Alarm 04: Spindle Stall Underspeed Trip LL *)
    Alm_TripPoint[4] := 12000.000;
    Alm_Hysteresis[4] := 500.000;
    Alm_OnDelayPreset_s[4] := 0.050;
    Alm_OffDelayPreset_s[4] := 0.100;
    Alm_Priority[4] := 4;
    Alm_Active[4] := FALSE;
    Alm_Latched[4] := FALSE;
    Alm_Acked[4] := TRUE;
    Alm_Shelved[4] := FALSE;
    Alm_Escalated[4] := FALSE;
    Alm_OnDelayTmr_s[4] := 0.0;
    Alm_OffDelayTmr_s[4] := 0.0;
    Alm_UnackTmr_s[4] := 0.0;
    (* Alarm 05: Bearing Air Overpressure Trip HH *)
    Alm_TripPoint[5] := 7.500;
    Alm_Hysteresis[5] := 0.200;
    Alm_OnDelayPreset_s[5] := 0.100;
    Alm_OffDelayPreset_s[5] := 0.100;
    Alm_Priority[5] := 3;
    Alm_Active[5] := FALSE;
    Alm_Latched[5] := FALSE;
    Alm_Acked[5] := TRUE;
    Alm_Shelved[5] := FALSE;
    Alm_Escalated[5] := FALSE;
    Alm_OnDelayTmr_s[5] := 0.0;
    Alm_OffDelayTmr_s[5] := 0.0;
    Alm_UnackTmr_s[5] := 0.0;
    (* Alarm 06: Bearing Air High Warning H *)
    Alm_TripPoint[6] := 6.800;
    Alm_Hysteresis[6] := 0.200;
    Alm_OnDelayPreset_s[6] := 0.250;
    Alm_OffDelayPreset_s[6] := 0.200;
    Alm_Priority[6] := 2;
    Alm_Active[6] := FALSE;
    Alm_Latched[6] := FALSE;
    Alm_Acked[6] := TRUE;
    Alm_Shelved[6] := FALSE;
    Alm_Escalated[6] := FALSE;
    Alm_OnDelayTmr_s[6] := 0.0;
    Alm_OffDelayTmr_s[6] := 0.0;
    Alm_UnackTmr_s[6] := 0.0;
    (* Alarm 07: Bearing Air Low Warning L *)
    Alm_TripPoint[7] := 5.200;
    Alm_Hysteresis[7] := 0.200;
    Alm_OnDelayPreset_s[7] := 0.250;
    Alm_OffDelayPreset_s[7] := 0.200;
    Alm_Priority[7] := 3;
    Alm_Active[7] := FALSE;
    Alm_Latched[7] := FALSE;
    Alm_Acked[7] := TRUE;
    Alm_Shelved[7] := FALSE;
    Alm_Escalated[7] := FALSE;
    Alm_OnDelayTmr_s[7] := 0.0;
    Alm_OffDelayTmr_s[7] := 0.0;
    Alm_UnackTmr_s[7] := 0.0;
    (* Alarm 08: Bearing Air Depressurization Trip LL *)
    Alm_TripPoint[8] := 4.600;
    Alm_Hysteresis[8] := 0.200;
    Alm_OnDelayPreset_s[8] := 0.050;
    Alm_OffDelayPreset_s[8] := 0.100;
    Alm_Priority[8] := 4;
    Alm_Active[8] := FALSE;
    Alm_Latched[8] := FALSE;
    Alm_Acked[8] := TRUE;
    Alm_Shelved[8] := FALSE;
    Alm_Escalated[8] := FALSE;
    Alm_OnDelayTmr_s[8] := 0.0;
    Alm_OffDelayTmr_s[8] := 0.0;
    Alm_UnackTmr_s[8] := 0.0;
    (* Alarm 09: Paint Flow Overdosing Trip HH *)
    Alm_TripPoint[9] := 520.000;
    Alm_Hysteresis[9] := 10.000;
    Alm_OnDelayPreset_s[9] := 0.080;
    Alm_OffDelayPreset_s[9] := 0.100;
    Alm_Priority[9] := 4;
    Alm_Active[9] := FALSE;
    Alm_Latched[9] := FALSE;
    Alm_Acked[9] := TRUE;
    Alm_Shelved[9] := FALSE;
    Alm_Escalated[9] := FALSE;
    Alm_OnDelayTmr_s[9] := 0.0;
    Alm_OffDelayTmr_s[9] := 0.0;
    Alm_UnackTmr_s[9] := 0.0;
    (* Alarm 10: Paint Flow High Warning H *)
    Alm_TripPoint[10] := 450.000;
    Alm_Hysteresis[10] := 10.000;
    Alm_OnDelayPreset_s[10] := 0.200;
    Alm_OffDelayPreset_s[10] := 0.200;
    Alm_Priority[10] := 2;
    Alm_Active[10] := FALSE;
    Alm_Latched[10] := FALSE;
    Alm_Acked[10] := TRUE;
    Alm_Shelved[10] := FALSE;
    Alm_Escalated[10] := FALSE;
    Alm_OnDelayTmr_s[10] := 0.0;
    Alm_OffDelayTmr_s[10] := 0.0;
    Alm_UnackTmr_s[10] := 0.0;
    (* Alarm 11: Paint Flow Low Warning L *)
    Alm_TripPoint[11] := 80.000;
    Alm_Hysteresis[11] := 10.000;
    Alm_OnDelayPreset_s[11] := 0.200;
    Alm_OffDelayPreset_s[11] := 0.200;
    Alm_Priority[11] := 2;
    Alm_Active[11] := FALSE;
    Alm_Latched[11] := FALSE;
    Alm_Acked[11] := TRUE;
    Alm_Shelved[11] := FALSE;
    Alm_Escalated[11] := FALSE;
    Alm_OnDelayTmr_s[11] := 0.0;
    Alm_OffDelayTmr_s[11] := 0.0;
    Alm_UnackTmr_s[11] := 0.0;
    (* Alarm 12: Paint Flow Underdosing Blockage Trip LL *)
    Alm_TripPoint[12] := 35.000;
    Alm_Hysteresis[12] := 5.000;
    Alm_OnDelayPreset_s[12] := 0.080;
    Alm_OffDelayPreset_s[12] := 0.100;
    Alm_Priority[12] := 4;
    Alm_Active[12] := FALSE;
    Alm_Latched[12] := FALSE;
    Alm_Acked[12] := TRUE;
    Alm_Shelved[12] := FALSE;
    Alm_Escalated[12] := FALSE;
    Alm_OnDelayTmr_s[12] := 0.0;
    Alm_OffDelayTmr_s[12] := 0.0;
    Alm_UnackTmr_s[12] := 0.0;
    (* Alarm 13: Fluid Tip Overpressure Trip HH *)
    Alm_TripPoint[13] := 8.500;
    Alm_Hysteresis[13] := 0.200;
    Alm_OnDelayPreset_s[13] := 0.050;
    Alm_OffDelayPreset_s[13] := 0.100;
    Alm_Priority[13] := 4;
    Alm_Active[13] := FALSE;
    Alm_Latched[13] := FALSE;
    Alm_Acked[13] := TRUE;
    Alm_Shelved[13] := FALSE;
    Alm_Escalated[13] := FALSE;
    Alm_OnDelayTmr_s[13] := 0.0;
    Alm_OffDelayTmr_s[13] := 0.0;
    Alm_UnackTmr_s[13] := 0.0;
    (* Alarm 14: Fluid Tip Pressure High Warning H *)
    Alm_TripPoint[14] := 7.200;
    Alm_Hysteresis[14] := 0.200;
    Alm_OnDelayPreset_s[14] := 0.200;
    Alm_OffDelayPreset_s[14] := 0.200;
    Alm_Priority[14] := 2;
    Alm_Active[14] := FALSE;
    Alm_Latched[14] := FALSE;
    Alm_Acked[14] := TRUE;
    Alm_Shelved[14] := FALSE;
    Alm_Escalated[14] := FALSE;
    Alm_OnDelayTmr_s[14] := 0.0;
    Alm_OffDelayTmr_s[14] := 0.0;
    Alm_UnackTmr_s[14] := 0.0;
    (* Alarm 15: Fluid Tip Pressure Low Warning L *)
    Alm_TripPoint[15] := 2.200;
    Alm_Hysteresis[15] := 0.200;
    Alm_OnDelayPreset_s[15] := 0.200;
    Alm_OffDelayPreset_s[15] := 0.200;
    Alm_Priority[15] := 2;
    Alm_Active[15] := FALSE;
    Alm_Latched[15] := FALSE;
    Alm_Acked[15] := TRUE;
    Alm_Shelved[15] := FALSE;
    Alm_Escalated[15] := FALSE;
    Alm_OnDelayTmr_s[15] := 0.0;
    Alm_OffDelayTmr_s[15] := 0.0;
    Alm_UnackTmr_s[15] := 0.0;
    (* Alarm 16: Fluid Tip Cavitation Loss Trip LL *)
    Alm_TripPoint[16] := 1.400;
    Alm_Hysteresis[16] := 0.200;
    Alm_OnDelayPreset_s[16] := 0.050;
    Alm_OffDelayPreset_s[16] := 0.100;
    Alm_Priority[16] := 4;
    Alm_Active[16] := FALSE;
    Alm_Latched[16] := FALSE;
    Alm_Acked[16] := TRUE;
    Alm_Shelved[16] := FALSE;
    Alm_Escalated[16] := FALSE;
    Alm_OnDelayTmr_s[16] := 0.0;
    Alm_OffDelayTmr_s[16] := 0.0;
    Alm_UnackTmr_s[16] := 0.0;
    (* Alarm 17: SA1 Inner Shroud Overpressure Trip HH *)
    Alm_TripPoint[17] := 6.200;
    Alm_Hysteresis[17] := 0.150;
    Alm_OnDelayPreset_s[17] := 0.080;
    Alm_OffDelayPreset_s[17] := 0.100;
    Alm_Priority[17] := 3;
    Alm_Active[17] := FALSE;
    Alm_Latched[17] := FALSE;
    Alm_Acked[17] := TRUE;
    Alm_Shelved[17] := FALSE;
    Alm_Escalated[17] := FALSE;
    Alm_OnDelayTmr_s[17] := 0.0;
    Alm_OffDelayTmr_s[17] := 0.0;
    Alm_UnackTmr_s[17] := 0.0;
    (* Alarm 18: SA1 Inner Shroud High Warning H *)
    Alm_TripPoint[18] := 5.600;
    Alm_Hysteresis[18] := 0.150;
    Alm_OnDelayPreset_s[18] := 0.200;
    Alm_OffDelayPreset_s[18] := 0.200;
    Alm_Priority[18] := 2;
    Alm_Active[18] := FALSE;
    Alm_Latched[18] := FALSE;
    Alm_Acked[18] := TRUE;
    Alm_Shelved[18] := FALSE;
    Alm_Escalated[18] := FALSE;
    Alm_OnDelayTmr_s[18] := 0.0;
    Alm_OffDelayTmr_s[18] := 0.0;
    Alm_UnackTmr_s[18] := 0.0;
    (* Alarm 19: SA1 Inner Shroud Low Warning L *)
    Alm_TripPoint[19] := 0.900;
    Alm_Hysteresis[19] := 0.150;
    Alm_OnDelayPreset_s[19] := 0.200;
    Alm_OffDelayPreset_s[19] := 0.200;
    Alm_Priority[19] := 2;
    Alm_Active[19] := FALSE;
    Alm_Latched[19] := FALSE;
    Alm_Acked[19] := TRUE;
    Alm_Shelved[19] := FALSE;
    Alm_Escalated[19] := FALSE;
    Alm_OnDelayTmr_s[19] := 0.0;
    Alm_OffDelayTmr_s[19] := 0.0;
    Alm_UnackTmr_s[19] := 0.0;
    (* Alarm 20: SA1 Inner Shroud Air Loss Trip LL *)
    Alm_TripPoint[20] := 0.400;
    Alm_Hysteresis[20] := 0.100;
    Alm_OnDelayPreset_s[20] := 0.080;
    Alm_OffDelayPreset_s[20] := 0.100;
    Alm_Priority[20] := 4;
    Alm_Active[20] := FALSE;
    Alm_Latched[20] := FALSE;
    Alm_Acked[20] := TRUE;
    Alm_Shelved[20] := FALSE;
    Alm_Escalated[20] := FALSE;
    Alm_OnDelayTmr_s[20] := 0.0;
    Alm_OffDelayTmr_s[20] := 0.0;
    Alm_UnackTmr_s[20] := 0.0;
    (* Alarm 21: SA2 Outer Shroud Overpressure Trip HH *)
    Alm_TripPoint[21] := 4.800;
    Alm_Hysteresis[21] := 0.150;
    Alm_OnDelayPreset_s[21] := 0.080;
    Alm_OffDelayPreset_s[21] := 0.100;
    Alm_Priority[21] := 3;
    Alm_Active[21] := FALSE;
    Alm_Latched[21] := FALSE;
    Alm_Acked[21] := TRUE;
    Alm_Shelved[21] := FALSE;
    Alm_Escalated[21] := FALSE;
    Alm_OnDelayTmr_s[21] := 0.0;
    Alm_OffDelayTmr_s[21] := 0.0;
    Alm_UnackTmr_s[21] := 0.0;
    (* Alarm 22: SA2 Outer Shroud High Warning H *)
    Alm_TripPoint[22] := 4.200;
    Alm_Hysteresis[22] := 0.150;
    Alm_OnDelayPreset_s[22] := 0.200;
    Alm_OffDelayPreset_s[22] := 0.200;
    Alm_Priority[22] := 2;
    Alm_Active[22] := FALSE;
    Alm_Latched[22] := FALSE;
    Alm_Acked[22] := TRUE;
    Alm_Shelved[22] := FALSE;
    Alm_Escalated[22] := FALSE;
    Alm_OnDelayTmr_s[22] := 0.0;
    Alm_OffDelayTmr_s[22] := 0.0;
    Alm_UnackTmr_s[22] := 0.0;
    (* Alarm 23: SA2 Outer Shroud Low Warning L *)
    Alm_TripPoint[23] := 0.700;
    Alm_Hysteresis[23] := 0.100;
    Alm_OnDelayPreset_s[23] := 0.200;
    Alm_OffDelayPreset_s[23] := 0.200;
    Alm_Priority[23] := 2;
    Alm_Active[23] := FALSE;
    Alm_Latched[23] := FALSE;
    Alm_Acked[23] := TRUE;
    Alm_Shelved[23] := FALSE;
    Alm_Escalated[23] := FALSE;
    Alm_OnDelayTmr_s[23] := 0.0;
    Alm_OffDelayTmr_s[23] := 0.0;
    Alm_UnackTmr_s[23] := 0.0;
    (* Alarm 24: SA2 Outer Shroud Vortex Loss Trip LL *)
    Alm_TripPoint[24] := 0.300;
    Alm_Hysteresis[24] := 0.100;
    Alm_OnDelayPreset_s[24] := 0.080;
    Alm_OffDelayPreset_s[24] := 0.100;
    Alm_Priority[24] := 4;
    Alm_Active[24] := FALSE;
    Alm_Latched[24] := FALSE;
    Alm_Acked[24] := TRUE;
    Alm_Shelved[24] := FALSE;
    Alm_Escalated[24] := FALSE;
    Alm_OnDelayTmr_s[24] := 0.0;
    Alm_OffDelayTmr_s[24] := 0.0;
    Alm_UnackTmr_s[24] := 0.0;
    (* Alarm 25: Cascade High Voltage Overvoltage Trip HH *)
    Alm_TripPoint[25] := -93.000;
    Alm_Hysteresis[25] := 1.500;
    Alm_OnDelayPreset_s[25] := 0.020;
    Alm_OffDelayPreset_s[25] := 0.050;
    Alm_Priority[25] := 4;
    Alm_Active[25] := FALSE;
    Alm_Latched[25] := FALSE;
    Alm_Acked[25] := TRUE;
    Alm_Shelved[25] := FALSE;
    Alm_Escalated[25] := FALSE;
    Alm_OnDelayTmr_s[25] := 0.0;
    Alm_OffDelayTmr_s[25] := 0.0;
    Alm_UnackTmr_s[25] := 0.0;
    (* Alarm 26: Cascade High Voltage High Warning H *)
    Alm_TripPoint[26] := -88.000;
    Alm_Hysteresis[26] := 1.500;
    Alm_OnDelayPreset_s[26] := 0.100;
    Alm_OffDelayPreset_s[26] := 0.100;
    Alm_Priority[26] := 2;
    Alm_Active[26] := FALSE;
    Alm_Latched[26] := FALSE;
    Alm_Acked[26] := TRUE;
    Alm_Shelved[26] := FALSE;
    Alm_Escalated[26] := FALSE;
    Alm_OnDelayTmr_s[26] := 0.0;
    Alm_OffDelayTmr_s[26] := 0.0;
    Alm_UnackTmr_s[26] := 0.0;
    (* Alarm 27: Cascade High Voltage Low Warning L *)
    Alm_TripPoint[27] := -45.000;
    Alm_Hysteresis[27] := 1.500;
    Alm_OnDelayPreset_s[27] := 0.200;
    Alm_OffDelayPreset_s[27] := 0.200;
    Alm_Priority[27] := 2;
    Alm_Active[27] := FALSE;
    Alm_Latched[27] := FALSE;
    Alm_Acked[27] := TRUE;
    Alm_Shelved[27] := FALSE;
    Alm_Escalated[27] := FALSE;
    Alm_OnDelayTmr_s[27] := 0.0;
    Alm_OffDelayTmr_s[27] := 0.0;
    Alm_UnackTmr_s[27] := 0.0;
    (* Alarm 28: Cascade High Voltage Undervoltage Trip LL *)
    Alm_TripPoint[28] := -25.000;
    Alm_Hysteresis[28] := 1.500;
    Alm_OnDelayPreset_s[28] := 0.050;
    Alm_OffDelayPreset_s[28] := 0.100;
    Alm_Priority[28] := 4;
    Alm_Active[28] := FALSE;
    Alm_Latched[28] := FALSE;
    Alm_Acked[28] := TRUE;
    Alm_Shelved[28] := FALSE;
    Alm_Escalated[28] := FALSE;
    Alm_OnDelayTmr_s[28] := 0.0;
    Alm_OffDelayTmr_s[28] := 0.0;
    Alm_UnackTmr_s[28] := 0.0;
    (* Alarm 29: Electrostatic Leakage Overcurrent Trip HH *)
    Alm_TripPoint[29] := 240.000;
    Alm_Hysteresis[29] := 5.000;
    Alm_OnDelayPreset_s[29] := 0.010;
    Alm_OffDelayPreset_s[29] := 0.050;
    Alm_Priority[29] := 4;
    Alm_Active[29] := FALSE;
    Alm_Latched[29] := FALSE;
    Alm_Acked[29] := TRUE;
    Alm_Shelved[29] := FALSE;
    Alm_Escalated[29] := FALSE;
    Alm_OnDelayTmr_s[29] := 0.0;
    Alm_OffDelayTmr_s[29] := 0.0;
    Alm_UnackTmr_s[29] := 0.0;
    (* Alarm 30: Electrostatic Current High Warning H *)
    Alm_TripPoint[30] := 200.000;
    Alm_Hysteresis[30] := 5.000;
    Alm_OnDelayPreset_s[30] := 0.100;
    Alm_OffDelayPreset_s[30] := 0.100;
    Alm_Priority[30] := 3;
    Alm_Active[30] := FALSE;
    Alm_Latched[30] := FALSE;
    Alm_Acked[30] := TRUE;
    Alm_Shelved[30] := FALSE;
    Alm_Escalated[30] := FALSE;
    Alm_OnDelayTmr_s[30] := 0.0;
    Alm_OffDelayTmr_s[30] := 0.0;
    Alm_UnackTmr_s[30] := 0.0;
    (* Alarm 31: Electrostatic Current Low Warning L *)
    Alm_TripPoint[31] := 12.000;
    Alm_Hysteresis[31] := 2.000;
    Alm_OnDelayPreset_s[31] := 0.200;
    Alm_OffDelayPreset_s[31] := 0.200;
    Alm_Priority[31] := 2;
    Alm_Active[31] := FALSE;
    Alm_Latched[31] := FALSE;
    Alm_Acked[31] := TRUE;
    Alm_Shelved[31] := FALSE;
    Alm_Escalated[31] := FALSE;
    Alm_OnDelayTmr_s[31] := 0.0;
    Alm_OffDelayTmr_s[31] := 0.0;
    Alm_UnackTmr_s[31] := 0.0;
    (* Alarm 32: Electrostatic Open-Circuit Loss Trip LL *)
    Alm_TripPoint[32] := 3.000;
    Alm_Hysteresis[32] := 1.000;
    Alm_OnDelayPreset_s[32] := 0.100;
    Alm_OffDelayPreset_s[32] := 0.100;
    Alm_Priority[32] := 3;
    Alm_Active[32] := FALSE;
    Alm_Latched[32] := FALSE;
    Alm_Acked[32] := TRUE;
    Alm_Shelved[32] := FALSE;
    Alm_Escalated[32] := FALSE;
    Alm_OnDelayTmr_s[32] := 0.0;
    Alm_OffDelayTmr_s[32] := 0.0;
    Alm_UnackTmr_s[32] := 0.0;
    (* Alarm 33: Skid Earth Ground Open Fault Trip HH *)
    Alm_TripPoint[33] := 12.000;
    Alm_Hysteresis[33] := 0.500;
    Alm_OnDelayPreset_s[33] := 0.030;
    Alm_OffDelayPreset_s[33] := 0.100;
    Alm_Priority[33] := 4;
    Alm_Active[33] := FALSE;
    Alm_Latched[33] := FALSE;
    Alm_Acked[33] := TRUE;
    Alm_Shelved[33] := FALSE;
    Alm_Escalated[33] := FALSE;
    Alm_OnDelayTmr_s[33] := 0.0;
    Alm_OffDelayTmr_s[33] := 0.0;
    Alm_UnackTmr_s[33] := 0.0;
    (* Alarm 34: Skid Earth Ground Resistance High Warning H *)
    Alm_TripPoint[34] := 8.500;
    Alm_Hysteresis[34] := 0.500;
    Alm_OnDelayPreset_s[34] := 0.150;
    Alm_OffDelayPreset_s[34] := 0.200;
    Alm_Priority[34] := 3;
    Alm_Active[34] := FALSE;
    Alm_Latched[34] := FALSE;
    Alm_Acked[34] := TRUE;
    Alm_Shelved[34] := FALSE;
    Alm_Escalated[34] := FALSE;
    Alm_OnDelayTmr_s[34] := 0.0;
    Alm_OffDelayTmr_s[34] := 0.0;
    Alm_UnackTmr_s[34] := 0.0;
    (* Alarm 35: Skid Earth Ground Resistance Low Diagnostic L *)
    Alm_TripPoint[35] := 0.400;
    Alm_Hysteresis[35] := 0.100;
    Alm_OnDelayPreset_s[35] := 0.500;
    Alm_OffDelayPreset_s[35] := 0.500;
    Alm_Priority[35] := 1;
    Alm_Active[35] := FALSE;
    Alm_Latched[35] := FALSE;
    Alm_Acked[35] := TRUE;
    Alm_Shelved[35] := FALSE;
    Alm_Escalated[35] := FALSE;
    Alm_OnDelayTmr_s[35] := 0.0;
    Alm_OffDelayTmr_s[35] := 0.0;
    Alm_UnackTmr_s[35] := 0.0;
    (* Alarm 36: Skid Earth Ground Shorted Sensor Fault LL *)
    Alm_TripPoint[36] := 0.050;
    Alm_Hysteresis[36] := 0.020;
    Alm_OnDelayPreset_s[36] := 0.500;
    Alm_OffDelayPreset_s[36] := 0.500;
    Alm_Priority[36] := 1;
    Alm_Active[36] := FALSE;
    Alm_Latched[36] := FALSE;
    Alm_Acked[36] := TRUE;
    Alm_Shelved[36] := FALSE;
    Alm_Escalated[36] := FALSE;
    Alm_OnDelayTmr_s[36] := 0.0;
    Alm_OffDelayTmr_s[36] := 0.0;
    Alm_UnackTmr_s[36] := 0.0;
    (* Alarm 37: Plenum Downdraft High Velocity Warning HH *)
    Alm_TripPoint[37] := 0.680;
    Alm_Hysteresis[37] := 0.030;
    Alm_OnDelayPreset_s[37] := 0.200;
    Alm_OffDelayPreset_s[37] := 0.300;
    Alm_Priority[37] := 3;
    Alm_Active[37] := FALSE;
    Alm_Latched[37] := FALSE;
    Alm_Acked[37] := TRUE;
    Alm_Shelved[37] := FALSE;
    Alm_Escalated[37] := FALSE;
    Alm_OnDelayTmr_s[37] := 0.0;
    Alm_OffDelayTmr_s[37] := 0.0;
    Alm_UnackTmr_s[37] := 0.0;
    (* Alarm 38: Plenum Downdraft Velocity High H *)
    Alm_TripPoint[38] := 0.580;
    Alm_Hysteresis[38] := 0.030;
    Alm_OnDelayPreset_s[38] := 0.400;
    Alm_OffDelayPreset_s[38] := 0.400;
    Alm_Priority[38] := 2;
    Alm_Active[38] := FALSE;
    Alm_Latched[38] := FALSE;
    Alm_Acked[38] := TRUE;
    Alm_Shelved[38] := FALSE;
    Alm_Escalated[38] := FALSE;
    Alm_OnDelayTmr_s[38] := 0.0;
    Alm_OffDelayTmr_s[38] := 0.0;
    Alm_UnackTmr_s[38] := 0.0;
    (* Alarm 39: Plenum Downdraft Velocity Low Warning L *)
    Alm_TripPoint[39] := 0.320;
    Alm_Hysteresis[39] := 0.030;
    Alm_OnDelayPreset_s[39] := 0.400;
    Alm_OffDelayPreset_s[39] := 0.400;
    Alm_Priority[39] := 3;
    Alm_Active[39] := FALSE;
    Alm_Latched[39] := FALSE;
    Alm_Acked[39] := TRUE;
    Alm_Shelved[39] := FALSE;
    Alm_Escalated[39] := FALSE;
    Alm_OnDelayTmr_s[39] := 0.0;
    Alm_OffDelayTmr_s[39] := 0.0;
    Alm_UnackTmr_s[39] := 0.0;
    (* Alarm 40: Plenum Downdraft Airflow Stoppage Trip LL *)
    Alm_TripPoint[40] := 0.240;
    Alm_Hysteresis[40] := 0.020;
    Alm_OnDelayPreset_s[40] := 0.100;
    Alm_OffDelayPreset_s[40] := 0.200;
    Alm_Priority[40] := 4;
    Alm_Active[40] := FALSE;
    Alm_Latched[40] := FALSE;
    Alm_Acked[40] := TRUE;
    Alm_Shelved[40] := FALSE;
    Alm_Escalated[40] := FALSE;
    Alm_OnDelayTmr_s[40] := 0.0;
    Alm_OffDelayTmr_s[40] := 0.0;
    Alm_UnackTmr_s[40] := 0.0;
    (* Alarm 41: Booth Enclosure Thermal Runaway Trip HH *)
    Alm_TripPoint[41] := 28.500;
    Alm_Hysteresis[41] := 0.500;
    Alm_OnDelayPreset_s[41] := 0.500;
    Alm_OffDelayPreset_s[41] := 0.500;
    Alm_Priority[41] := 4;
    Alm_Active[41] := FALSE;
    Alm_Latched[41] := FALSE;
    Alm_Acked[41] := TRUE;
    Alm_Shelved[41] := FALSE;
    Alm_Escalated[41] := FALSE;
    Alm_OnDelayTmr_s[41] := 0.0;
    Alm_OffDelayTmr_s[41] := 0.0;
    Alm_UnackTmr_s[41] := 0.0;
    (* Alarm 42: Booth Temperature High Warning H *)
    Alm_TripPoint[42] := 25.000;
    Alm_Hysteresis[42] := 0.500;
    Alm_OnDelayPreset_s[42] := 1.000;
    Alm_OffDelayPreset_s[42] := 1.000;
    Alm_Priority[42] := 2;
    Alm_Active[42] := FALSE;
    Alm_Latched[42] := FALSE;
    Alm_Acked[42] := TRUE;
    Alm_Shelved[42] := FALSE;
    Alm_Escalated[42] := FALSE;
    Alm_OnDelayTmr_s[42] := 0.0;
    Alm_OffDelayTmr_s[42] := 0.0;
    Alm_UnackTmr_s[42] := 0.0;
    (* Alarm 43: Booth Temperature Low Warning L *)
    Alm_TripPoint[43] := 18.500;
    Alm_Hysteresis[43] := 0.500;
    Alm_OnDelayPreset_s[43] := 1.000;
    Alm_OffDelayPreset_s[43] := 1.000;
    Alm_Priority[43] := 2;
    Alm_Active[43] := FALSE;
    Alm_Latched[43] := FALSE;
    Alm_Acked[43] := TRUE;
    Alm_Shelved[43] := FALSE;
    Alm_Escalated[43] := FALSE;
    Alm_OnDelayTmr_s[43] := 0.0;
    Alm_OffDelayTmr_s[43] := 0.0;
    Alm_UnackTmr_s[43] := 0.0;
    (* Alarm 44: Booth Chilling Freeze Protection Trip LL *)
    Alm_TripPoint[44] := 15.000;
    Alm_Hysteresis[44] := 0.500;
    Alm_OnDelayPreset_s[44] := 0.500;
    Alm_OffDelayPreset_s[44] := 0.500;
    Alm_Priority[44] := 4;
    Alm_Active[44] := FALSE;
    Alm_Latched[44] := FALSE;
    Alm_Acked[44] := TRUE;
    Alm_Shelved[44] := FALSE;
    Alm_Escalated[44] := FALSE;
    Alm_OnDelayTmr_s[44] := 0.0;
    Alm_OffDelayTmr_s[44] := 0.0;
    Alm_UnackTmr_s[44] := 0.0;
    (* Alarm 45: Booth High Humidity Paint Sagging Warning HH *)
    Alm_TripPoint[45] := 78.000;
    Alm_Hysteresis[45] := 1.000;
    Alm_OnDelayPreset_s[45] := 0.500;
    Alm_OffDelayPreset_s[45] := 0.500;
    Alm_Priority[45] := 3;
    Alm_Active[45] := FALSE;
    Alm_Latched[45] := FALSE;
    Alm_Acked[45] := TRUE;
    Alm_Shelved[45] := FALSE;
    Alm_Escalated[45] := FALSE;
    Alm_OnDelayTmr_s[45] := 0.0;
    Alm_OffDelayTmr_s[45] := 0.0;
    Alm_UnackTmr_s[45] := 0.0;
    (* Alarm 46: Booth Relative Humidity High Warning H *)
    Alm_TripPoint[46] := 72.000;
    Alm_Hysteresis[46] := 1.000;
    Alm_OnDelayPreset_s[46] := 1.000;
    Alm_OffDelayPreset_s[46] := 1.000;
    Alm_Priority[46] := 2;
    Alm_Active[46] := FALSE;
    Alm_Latched[46] := FALSE;
    Alm_Acked[46] := TRUE;
    Alm_Shelved[46] := FALSE;
    Alm_Escalated[46] := FALSE;
    Alm_OnDelayTmr_s[46] := 0.0;
    Alm_OffDelayTmr_s[46] := 0.0;
    Alm_UnackTmr_s[46] := 0.0;
    (* Alarm 47: Booth Relative Humidity Low Warning L *)
    Alm_TripPoint[47] := 55.000;
    Alm_Hysteresis[47] := 1.000;
    Alm_OnDelayPreset_s[47] := 1.000;
    Alm_OffDelayPreset_s[47] := 1.000;
    Alm_Priority[47] := 2;
    Alm_Active[47] := FALSE;
    Alm_Latched[47] := FALSE;
    Alm_Acked[47] := TRUE;
    Alm_Shelved[47] := FALSE;
    Alm_Escalated[47] := FALSE;
    Alm_OnDelayTmr_s[47] := 0.0;
    Alm_OffDelayTmr_s[47] := 0.0;
    Alm_UnackTmr_s[47] := 0.0;
    (* Alarm 48: Booth Low Humidity Solvent Flash Trip LL *)
    Alm_TripPoint[48] := 48.000;
    Alm_Hysteresis[48] := 1.000;
    Alm_OnDelayPreset_s[48] := 0.500;
    Alm_OffDelayPreset_s[48] := 0.500;
    Alm_Priority[48] := 4;
    Alm_Active[48] := FALSE;
    Alm_Latched[48] := FALSE;
    Alm_Acked[48] := TRUE;
    Alm_Shelved[48] := FALSE;
    Alm_Escalated[48] := FALSE;
    Alm_OnDelayTmr_s[48] := 0.0;
    Alm_OffDelayTmr_s[48] := 0.0;
    Alm_UnackTmr_s[48] := 0.0;
    (* Alarm 49: Solvent Purge Line Overpressure Trip HH *)
    Alm_TripPoint[49] := 8.800;
    Alm_Hysteresis[49] := 0.200;
    Alm_OnDelayPreset_s[49] := 0.050;
    Alm_OffDelayPreset_s[49] := 0.100;
    Alm_Priority[49] := 4;
    Alm_Active[49] := FALSE;
    Alm_Latched[49] := FALSE;
    Alm_Acked[49] := TRUE;
    Alm_Shelved[49] := FALSE;
    Alm_Escalated[49] := FALSE;
    Alm_OnDelayTmr_s[49] := 0.0;
    Alm_OffDelayTmr_s[49] := 0.0;
    Alm_UnackTmr_s[49] := 0.0;
    (* Alarm 50: Solvent Purge Pressure High Warning H *)
    Alm_TripPoint[50] := 7.800;
    Alm_Hysteresis[50] := 0.200;
    Alm_OnDelayPreset_s[50] := 0.150;
    Alm_OffDelayPreset_s[50] := 0.200;
    Alm_Priority[50] := 2;
    Alm_Active[50] := FALSE;
    Alm_Latched[50] := FALSE;
    Alm_Acked[50] := TRUE;
    Alm_Shelved[50] := FALSE;
    Alm_Escalated[50] := FALSE;
    Alm_OnDelayTmr_s[50] := 0.0;
    Alm_OffDelayTmr_s[50] := 0.0;
    Alm_UnackTmr_s[50] := 0.0;
    (* Alarm 51: Solvent Purge Pressure Low Warning L *)
    Alm_TripPoint[51] := 5.200;
    Alm_Hysteresis[51] := 0.200;
    Alm_OnDelayPreset_s[51] := 0.150;
    Alm_OffDelayPreset_s[51] := 0.200;
    Alm_Priority[51] := 2;
    Alm_Active[51] := FALSE;
    Alm_Latched[51] := FALSE;
    Alm_Acked[51] := TRUE;
    Alm_Shelved[51] := FALSE;
    Alm_Escalated[51] := FALSE;
    Alm_OnDelayTmr_s[51] := 0.0;
    Alm_OffDelayTmr_s[51] := 0.0;
    Alm_UnackTmr_s[51] := 0.0;
    (* Alarm 52: Solvent Purge Flow Loss Trip LL *)
    Alm_TripPoint[52] := 4.000;
    Alm_Hysteresis[52] := 0.200;
    Alm_OnDelayPreset_s[52] := 0.050;
    Alm_OffDelayPreset_s[52] := 0.100;
    Alm_Priority[52] := 4;
    Alm_Active[52] := FALSE;
    Alm_Latched[52] := FALSE;
    Alm_Acked[52] := TRUE;
    Alm_Shelved[52] := FALSE;
    Alm_Escalated[52] := FALSE;
    Alm_OnDelayTmr_s[52] := 0.0;
    Alm_OffDelayTmr_s[52] := 0.0;
    Alm_UnackTmr_s[52] := 0.0;
    (* Alarm 53: Spindle Unbalance Destruction Trip HH *)
    Alm_TripPoint[53] := 1.850;
    Alm_Hysteresis[53] := 0.050;
    Alm_OnDelayPreset_s[53] := 0.040;
    Alm_OffDelayPreset_s[53] := 0.100;
    Alm_Priority[53] := 4;
    Alm_Active[53] := FALSE;
    Alm_Latched[53] := FALSE;
    Alm_Acked[53] := TRUE;
    Alm_Shelved[53] := FALSE;
    Alm_Escalated[53] := FALSE;
    Alm_OnDelayTmr_s[53] := 0.0;
    Alm_OffDelayTmr_s[53] := 0.0;
    Alm_UnackTmr_s[53] := 0.0;
    (* Alarm 54: Spindle Vibration High Severity Warning H *)
    Alm_TripPoint[54] := 1.200;
    Alm_Hysteresis[54] := 0.050;
    Alm_OnDelayPreset_s[54] := 0.150;
    Alm_OffDelayPreset_s[54] := 0.200;
    Alm_Priority[54] := 3;
    Alm_Active[54] := FALSE;
    Alm_Latched[54] := FALSE;
    Alm_Acked[54] := TRUE;
    Alm_Shelved[54] := FALSE;
    Alm_Escalated[54] := FALSE;
    Alm_OnDelayTmr_s[54] := 0.0;
    Alm_OffDelayTmr_s[54] := 0.0;
    Alm_UnackTmr_s[54] := 0.0;
    (* Alarm 55: Spindle Low Baseline Vibration Diagnostic L *)
    Alm_TripPoint[55] := 0.080;
    Alm_Hysteresis[55] := 0.020;
    Alm_OnDelayPreset_s[55] := 1.000;
    Alm_OffDelayPreset_s[55] := 1.000;
    Alm_Priority[55] := 1;
    Alm_Active[55] := FALSE;
    Alm_Latched[55] := FALSE;
    Alm_Acked[55] := TRUE;
    Alm_Shelved[55] := FALSE;
    Alm_Escalated[55] := FALSE;
    Alm_OnDelayTmr_s[55] := 0.0;
    Alm_OffDelayTmr_s[55] := 0.0;
    Alm_UnackTmr_s[55] := 0.0;
    (* Alarm 56: Spindle Sensor Detachment Fault LL *)
    Alm_TripPoint[56] := 0.010;
    Alm_Hysteresis[56] := 0.005;
    Alm_OnDelayPreset_s[56] := 1.000;
    Alm_OffDelayPreset_s[56] := 1.000;
    Alm_Priority[56] := 1;
    Alm_Active[56] := FALSE;
    Alm_Latched[56] := FALSE;
    Alm_Acked[56] := TRUE;
    Alm_Shelved[56] := FALSE;
    Alm_Escalated[56] := FALSE;
    Alm_OnDelayTmr_s[56] := 0.0;
    Alm_OffDelayTmr_s[56] := 0.0;
    Alm_UnackTmr_s[56] := 0.0;
    (* Alarm 57: Panel Collision Imminent Emergency Trip HH *)
    Alm_TripPoint[57] := 420.000;
    Alm_Hysteresis[57] := 5.000;
    Alm_OnDelayPreset_s[57] := 0.200;
    Alm_OffDelayPreset_s[57] := 0.200;
    Alm_Priority[57] := 2;
    Alm_Active[57] := FALSE;
    Alm_Latched[57] := FALSE;
    Alm_Acked[57] := TRUE;
    Alm_Shelved[57] := FALSE;
    Alm_Escalated[57] := FALSE;
    Alm_OnDelayTmr_s[57] := 0.0;
    Alm_OffDelayTmr_s[57] := 0.0;
    Alm_UnackTmr_s[57] := 0.0;
    (* Alarm 58: Panel Distance Greater than Optimal H *)
    Alm_TripPoint[58] := 350.000;
    Alm_Hysteresis[58] := 5.000;
    Alm_OnDelayPreset_s[58] := 0.200;
    Alm_OffDelayPreset_s[58] := 0.200;
    Alm_Priority[58] := 2;
    Alm_Active[58] := FALSE;
    Alm_Latched[58] := FALSE;
    Alm_Acked[58] := TRUE;
    Alm_Shelved[58] := FALSE;
    Alm_Escalated[58] := FALSE;
    Alm_OnDelayTmr_s[58] := 0.0;
    Alm_OffDelayTmr_s[58] := 0.0;
    Alm_UnackTmr_s[58] := 0.0;
    (* Alarm 59: Panel Proximity Warning Zone L *)
    Alm_TripPoint[59] := 175.000;
    Alm_Hysteresis[59] := 5.000;
    Alm_OnDelayPreset_s[59] := 0.050;
    Alm_OffDelayPreset_s[59] := 0.100;
    Alm_Priority[59] := 3;
    Alm_Active[59] := FALSE;
    Alm_Latched[59] := FALSE;
    Alm_Acked[59] := TRUE;
    Alm_Shelved[59] := FALSE;
    Alm_Escalated[59] := FALSE;
    Alm_OnDelayTmr_s[59] := 0.0;
    Alm_OffDelayTmr_s[59] := 0.0;
    Alm_UnackTmr_s[59] := 0.0;
    (* Alarm 60: Panel Crash Avoidance E-Stop Trip LL *)
    Alm_TripPoint[60] := 130.000;
    Alm_Hysteresis[60] := 5.000;
    Alm_OnDelayPreset_s[60] := 0.010;
    Alm_OffDelayPreset_s[60] := 0.050;
    Alm_Priority[60] := 4;
    Alm_Active[60] := FALSE;
    Alm_Latched[60] := FALSE;
    Alm_Acked[60] := TRUE;
    Alm_Shelved[60] := FALSE;
    Alm_Escalated[60] := FALSE;
    Alm_OnDelayTmr_s[60] := 0.0;
    Alm_OffDelayTmr_s[60] := 0.0;
    Alm_UnackTmr_s[60] := 0.0;
    (* Alarm 61: Solvent Vapor Explosive Mixture Trip HH *)
    Alm_TripPoint[61] := 20.000;
    Alm_Hysteresis[61] := 0.500;
    Alm_OnDelayPreset_s[61] := 0.020;
    Alm_OffDelayPreset_s[61] := 0.050;
    Alm_Priority[61] := 4;
    Alm_Active[61] := FALSE;
    Alm_Latched[61] := FALSE;
    Alm_Acked[61] := TRUE;
    Alm_Shelved[61] := FALSE;
    Alm_Escalated[61] := FALSE;
    Alm_OnDelayTmr_s[61] := 0.0;
    Alm_OffDelayTmr_s[61] := 0.0;
    Alm_UnackTmr_s[61] := 0.0;
    (* Alarm 62: Solvent Vapor High Warning H *)
    Alm_TripPoint[62] := 12.000;
    Alm_Hysteresis[62] := 0.500;
    Alm_OnDelayPreset_s[62] := 0.100;
    Alm_OffDelayPreset_s[62] := 0.200;
    Alm_Priority[62] := 3;
    Alm_Active[62] := FALSE;
    Alm_Latched[62] := FALSE;
    Alm_Acked[62] := TRUE;
    Alm_Shelved[62] := FALSE;
    Alm_Escalated[62] := FALSE;
    Alm_OnDelayTmr_s[62] := 0.0;
    Alm_OffDelayTmr_s[62] := 0.0;
    Alm_UnackTmr_s[62] := 0.0;
    (* Alarm 63: Solvent Vapor Drift Above Baseline L *)
    Alm_TripPoint[63] := 2.000;
    Alm_Hysteresis[63] := 0.200;
    Alm_OnDelayPreset_s[63] := 0.500;
    Alm_OffDelayPreset_s[63] := 0.500;
    Alm_Priority[63] := 1;
    Alm_Active[63] := FALSE;
    Alm_Latched[63] := FALSE;
    Alm_Acked[63] := TRUE;
    Alm_Shelved[63] := FALSE;
    Alm_Escalated[63] := FALSE;
    Alm_OnDelayTmr_s[63] := 0.0;
    Alm_OffDelayTmr_s[63] := 0.0;
    Alm_UnackTmr_s[63] := 0.0;
    (* Alarm 64: LEL Gas Sniffer Sensor Zero Fail LL *)
    Alm_TripPoint[64] := 0.050;
    Alm_Hysteresis[64] := 0.020;
    Alm_OnDelayPreset_s[64] := 1.000;
    Alm_OffDelayPreset_s[64] := 1.000;
    Alm_Priority[64] := 1;
    Alm_Active[64] := FALSE;
    Alm_Latched[64] := FALSE;
    Alm_Acked[64] := TRUE;
    Alm_Shelved[64] := FALSE;
    Alm_Escalated[64] := FALSE;
    Alm_OnDelayTmr_s[64] := 0.0;
    Alm_OffDelayTmr_s[64] := 0.0;
    Alm_UnackTmr_s[64] := 0.0;

    (* ==================== SPC BUFFER ZERO INITIALIZATION ==================== *)
    spc_Buffer_WetFilm[1] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[1] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[1] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[2] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[2] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[2] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[3] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[3] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[3] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[4] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[4] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[4] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[5] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[5] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[5] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[6] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[6] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[6] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[7] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[7] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[7] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[8] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[8] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[8] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[9] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[9] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[9] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[10] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[10] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[10] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[11] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[11] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[11] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[12] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[12] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[12] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[13] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[13] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[13] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[14] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[14] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[14] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[15] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[15] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[15] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[16] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[16] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[16] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[17] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[17] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[17] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[18] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[18] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[18] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[19] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[19] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[19] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[20] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[20] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[20] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[21] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[21] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[21] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[22] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[22] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[22] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[23] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[23] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[23] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[24] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[24] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[24] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[25] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[25] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[25] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[26] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[26] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[26] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[27] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[27] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[27] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[28] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[28] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[28] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[29] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[29] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[29] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[30] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[30] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[30] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[31] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[31] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[31] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[32] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[32] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[32] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[33] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[33] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[33] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[34] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[34] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[34] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[35] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[35] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[35] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[36] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[36] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[36] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[37] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[37] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[37] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[38] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[38] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[38] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[39] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[39] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[39] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[40] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[40] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[40] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[41] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[41] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[41] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[42] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[42] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[42] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[43] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[43] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[43] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[44] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[44] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[44] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[45] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[45] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[45] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[46] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[46] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[46] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[47] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[47] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[47] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[48] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[48] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[48] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[49] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[49] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[49] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)
    spc_Buffer_WetFilm[50] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)
    spc_Buffer_FlowRate[50] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)
    spc_Buffer_TurbineSpeed[50] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)

    (* ==================== TMR DISCREPANCY TIMER ZERO INITIALIZATION ==================== *)
    tmr_Speed_DiscrepTimer_s[1] := 0.0;
    tmr_Speed_ChannelFault[1] := FALSE;
    tmr_Flow_DiscrepTimer_s[1] := 0.0;
    tmr_Flow_ChannelFault[1] := FALSE;
    tmr_Sa1_DiscrepTimer_s[1] := 0.0;
    tmr_Sa1_ChannelFault[1] := FALSE;
    tmr_Draft_DiscrepTimer_s[1] := 0.0;
    tmr_Draft_ChannelFault[1] := FALSE;
    tmr_Speed_DiscrepTimer_s[2] := 0.0;
    tmr_Speed_ChannelFault[2] := FALSE;
    tmr_Flow_DiscrepTimer_s[2] := 0.0;
    tmr_Flow_ChannelFault[2] := FALSE;
    tmr_Sa1_DiscrepTimer_s[2] := 0.0;
    tmr_Sa1_ChannelFault[2] := FALSE;
    tmr_Draft_DiscrepTimer_s[2] := 0.0;
    tmr_Draft_ChannelFault[2] := FALSE;
    tmr_Speed_DiscrepTimer_s[3] := 0.0;
    tmr_Speed_ChannelFault[3] := FALSE;
    tmr_Flow_DiscrepTimer_s[3] := 0.0;
    tmr_Flow_ChannelFault[3] := FALSE;
    tmr_Sa1_DiscrepTimer_s[3] := 0.0;
    tmr_Sa1_ChannelFault[3] := FALSE;
    tmr_Draft_DiscrepTimer_s[3] := 0.0;
    tmr_Draft_ChannelFault[3] := FALSE;

    bFirstScanDone := TRUE; (* Complete Phase 0 Matrix and System Initializations *)
END_IF;

(* =================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(*          FOUR SENSOR TRIADS: SPINDLE SPEED, CORIOLIS FLOW, SA1 SHAPING AIR, BOOTH DOWNDRAFT      *)
(* =================================================================================================== *)

bTmrDegradedModeActive := FALSE; (* Reset Degraded Mode Flag Each Scan *)

(* ==================== TRIAD 1: HIGH-SPEED TURBINE SPINDLE SPEED PICKUPS [rpm] ==================== *)
tmr_Speed_TriadRaw[1] := rTurbineSpeedSensor_ChA;
tmr_Speed_TriadRaw[2] := rTurbineSpeedSensor_ChB;
tmr_Speed_TriadRaw[3] := rTurbineSpeedSensor_ChC;

(* Range Plausibility Pre-Screening [10,000 to 75,000 rpm] *)
IF (tmr_Speed_TriadRaw[1] < 0.0) OR (tmr_Speed_TriadRaw[1] > 75000.0) THEN
    tmr_Speed_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Speed_TriadRaw[2] < 0.0) OR (tmr_Speed_TriadRaw[2] > 75000.0) THEN
    tmr_Speed_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Speed_TriadRaw[3] < 0.0) OR (tmr_Speed_TriadRaw[3] > 75000.0) THEN
    tmr_Speed_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Speed_TriadRaw[1] - tmr_Speed_TriadRaw[2]) > rTol_SpeedDiscrep_rpm THEN
    IF ABS(tmr_Speed_TriadRaw[1] - tmr_Speed_TriadRaw[3]) > rTol_SpeedDiscrep_rpm THEN
        tmr_Speed_DiscrepTimer_s[1] := tmr_Speed_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Speed_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Speed_TriadRaw[2] - tmr_Speed_TriadRaw[3]) > rTol_SpeedDiscrep_rpm THEN
        tmr_Speed_DiscrepTimer_s[2] := tmr_Speed_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Speed_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Speed_DiscrepTimer_s[1] := 0.0;
    tmr_Speed_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Speed_TriadRaw[3] - tmr_Speed_TriadRaw[1]) > rTol_SpeedDiscrep_rpm) AND 
   (ABS(tmr_Speed_TriadRaw[3] - tmr_Speed_TriadRaw[2]) > rTol_SpeedDiscrep_rpm) THEN
    tmr_Speed_DiscrepTimer_s[3] := tmr_Speed_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Speed_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Speed_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Speed_ChannelFault[1] := TRUE; (* Latch Channel 1 Discrepancy Failure *)
END_IF;
IF tmr_Speed_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Speed_ChannelFault[2] := TRUE; (* Latch Channel 2 Discrepancy Failure *)
END_IF;
IF tmr_Speed_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Speed_ChannelFault[3] := TRUE; (* Latch Channel 3 Discrepancy Failure *)
END_IF;

(* Healthy Channel Count *)
tmr_Speed_HealthyCount := 0;
IF NOT tmr_Speed_ChannelFault[1] THEN
    tmr_Speed_HealthyCount := tmr_Speed_HealthyCount + 1;
END_IF;
IF NOT tmr_Speed_ChannelFault[2] THEN
    tmr_Speed_HealthyCount := tmr_Speed_HealthyCount + 1;
END_IF;
IF NOT tmr_Speed_ChannelFault[3] THEN
    tmr_Speed_HealthyCount := tmr_Speed_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Speed_HealthyCount = 3 THEN
    (* Full 2oo3 Triple Modular Redundancy - Mid-Value Selection *)
    IF (tmr_Speed_TriadRaw[1] >= tmr_Speed_TriadRaw[2] AND tmr_Speed_TriadRaw[1] <= tmr_Speed_TriadRaw[3]) OR
       (tmr_Speed_TriadRaw[1] >= tmr_Speed_TriadRaw[3] AND tmr_Speed_TriadRaw[1] <= tmr_Speed_TriadRaw[2]) THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[1];
    ELSIF (tmr_Speed_TriadRaw[2] >= tmr_Speed_TriadRaw[1] AND tmr_Speed_TriadRaw[2] <= tmr_Speed_TriadRaw[3]) OR
          (tmr_Speed_TriadRaw[2] >= tmr_Speed_TriadRaw[3] AND tmr_Speed_TriadRaw[2] <= tmr_Speed_TriadRaw[1]) THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[2];
    ELSE
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[3];
    END_IF;
ELSIF tmr_Speed_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual Modular Redundancy - Arithmetic Mean *)
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Speed_ChannelFault[1] AND NOT tmr_Speed_ChannelFault[2] THEN
        rVoted_TurbineSpeed_rpm := (tmr_Speed_TriadRaw[1] + tmr_Speed_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Speed_ChannelFault[1] AND NOT tmr_Speed_ChannelFault[3] THEN
        rVoted_TurbineSpeed_rpm := (tmr_Speed_TriadRaw[1] + tmr_Speed_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_TurbineSpeed_rpm := (tmr_Speed_TriadRaw[2] + tmr_Speed_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Speed_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Channel Fallback *)
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Speed_ChannelFault[1] THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[1];
    ELSIF NOT tmr_Speed_ChannelFault[2] THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[2];
    ELSE
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[3];
    END_IF;
ELSE
    (* Total Triad Failure - Hold Last Value and Assert Safety Condition *)
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* ==================== TRIAD 2: CORIOLIS PAINT MASS FLOW TRANSDUCERS [cc/min] ==================== *)
tmr_Flow_TriadRaw[1] := rPaintFlowRate_ChA;
tmr_Flow_TriadRaw[2] := rPaintFlowRate_ChB;
tmr_Flow_TriadRaw[3] := rPaintFlowRate_ChC;

(* Range Plausibility Pre-Screening [0.0 to 600.0 cc/min] *)
IF (tmr_Flow_TriadRaw[1] < -5.0) OR (tmr_Flow_TriadRaw[1] > 600.0) THEN
    tmr_Flow_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Flow_TriadRaw[2] < -5.0) OR (tmr_Flow_TriadRaw[2] > 600.0) THEN
    tmr_Flow_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Flow_TriadRaw[3] < -5.0) OR (tmr_Flow_TriadRaw[3] > 600.0) THEN
    tmr_Flow_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Flow_TriadRaw[1] - tmr_Flow_TriadRaw[2]) > rTol_FlowDiscrep_cc_min THEN
    IF ABS(tmr_Flow_TriadRaw[1] - tmr_Flow_TriadRaw[3]) > rTol_FlowDiscrep_cc_min THEN
        tmr_Flow_DiscrepTimer_s[1] := tmr_Flow_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Flow_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Flow_TriadRaw[2] - tmr_Flow_TriadRaw[3]) > rTol_FlowDiscrep_cc_min THEN
        tmr_Flow_DiscrepTimer_s[2] := tmr_Flow_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Flow_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Flow_DiscrepTimer_s[1] := 0.0;
    tmr_Flow_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Flow_TriadRaw[3] - tmr_Flow_TriadRaw[1]) > rTol_FlowDiscrep_cc_min) AND 
   (ABS(tmr_Flow_TriadRaw[3] - tmr_Flow_TriadRaw[2]) > rTol_FlowDiscrep_cc_min) THEN
    tmr_Flow_DiscrepTimer_s[3] := tmr_Flow_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Flow_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Flow_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Flow_ChannelFault[1] := TRUE;
END_IF;
IF tmr_Flow_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Flow_ChannelFault[2] := TRUE;
END_IF;
IF tmr_Flow_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Flow_ChannelFault[3] := TRUE;
END_IF;

(* Healthy Channel Count *)
tmr_Flow_HealthyCount := 0;
IF NOT tmr_Flow_ChannelFault[1] THEN
    tmr_Flow_HealthyCount := tmr_Flow_HealthyCount + 1;
END_IF;
IF NOT tmr_Flow_ChannelFault[2] THEN
    tmr_Flow_HealthyCount := tmr_Flow_HealthyCount + 1;
END_IF;
IF NOT tmr_Flow_ChannelFault[3] THEN
    tmr_Flow_HealthyCount := tmr_Flow_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Flow_HealthyCount = 3 THEN
    IF (tmr_Flow_TriadRaw[1] >= tmr_Flow_TriadRaw[2] AND tmr_Flow_TriadRaw[1] <= tmr_Flow_TriadRaw[3]) OR
       (tmr_Flow_TriadRaw[1] >= tmr_Flow_TriadRaw[3] AND tmr_Flow_TriadRaw[1] <= tmr_Flow_TriadRaw[2]) THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[1];
    ELSIF (tmr_Flow_TriadRaw[2] >= tmr_Flow_TriadRaw[1] AND tmr_Flow_TriadRaw[2] <= tmr_Flow_TriadRaw[3]) OR
          (tmr_Flow_TriadRaw[2] >= tmr_Flow_TriadRaw[3] AND tmr_Flow_TriadRaw[2] <= tmr_Flow_TriadRaw[1]) THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[2];
    ELSE
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[3];
    END_IF;
ELSIF tmr_Flow_HealthyCount = 2 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Flow_ChannelFault[1] AND NOT tmr_Flow_ChannelFault[2] THEN
        rVoted_PaintFlow_cc_min := (tmr_Flow_TriadRaw[1] + tmr_Flow_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Flow_ChannelFault[1] AND NOT tmr_Flow_ChannelFault[3] THEN
        rVoted_PaintFlow_cc_min := (tmr_Flow_TriadRaw[1] + tmr_Flow_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_PaintFlow_cc_min := (tmr_Flow_TriadRaw[2] + tmr_Flow_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Flow_HealthyCount = 1 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Flow_ChannelFault[1] THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[1];
    ELSIF NOT tmr_Flow_ChannelFault[2] THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[2];
    ELSE
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[3];
    END_IF;
ELSE
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* ==================== TRIAD 3: SA1 INNER SHROUD FOCUS AIR PRESSURE [bar] ==================== *)
tmr_Sa1_TriadRaw[1] := rInnerShapingAirPress_ChA;
tmr_Sa1_TriadRaw[2] := rInnerShapingAirPress_ChB;
tmr_Sa1_TriadRaw[3] := rInnerShapingAirPress_ChC;

(* Range Plausibility Pre-Screening [0.0 to 7.0 bar] *)
IF (tmr_Sa1_TriadRaw[1] < -0.1) OR (tmr_Sa1_TriadRaw[1] > 7.0) THEN
    tmr_Sa1_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Sa1_TriadRaw[2] < -0.1) OR (tmr_Sa1_TriadRaw[2] > 7.0) THEN
    tmr_Sa1_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Sa1_TriadRaw[3] < -0.1) OR (tmr_Sa1_TriadRaw[3] > 7.0) THEN
    tmr_Sa1_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Sa1_TriadRaw[1] - tmr_Sa1_TriadRaw[2]) > rTol_Sa1Discrep_bar THEN
    IF ABS(tmr_Sa1_TriadRaw[1] - tmr_Sa1_TriadRaw[3]) > rTol_Sa1Discrep_bar THEN
        tmr_Sa1_DiscrepTimer_s[1] := tmr_Sa1_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Sa1_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Sa1_TriadRaw[2] - tmr_Sa1_TriadRaw[3]) > rTol_Sa1Discrep_bar THEN
        tmr_Sa1_DiscrepTimer_s[2] := tmr_Sa1_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Sa1_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Sa1_DiscrepTimer_s[1] := 0.0;
    tmr_Sa1_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Sa1_TriadRaw[3] - tmr_Sa1_TriadRaw[1]) > rTol_Sa1Discrep_bar) AND 
   (ABS(tmr_Sa1_TriadRaw[3] - tmr_Sa1_TriadRaw[2]) > rTol_Sa1Discrep_bar) THEN
    tmr_Sa1_DiscrepTimer_s[3] := tmr_Sa1_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Sa1_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Sa1_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Sa1_ChannelFault[1] := TRUE;
END_IF;
IF tmr_Sa1_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Sa1_ChannelFault[2] := TRUE;
END_IF;
IF tmr_Sa1_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Sa1_ChannelFault[3] := TRUE;
END_IF;

(* Healthy Channel Count *)
tmr_Sa1_HealthyCount := 0;
IF NOT tmr_Sa1_ChannelFault[1] THEN
    tmr_Sa1_HealthyCount := tmr_Sa1_HealthyCount + 1;
END_IF;
IF NOT tmr_Sa1_ChannelFault[2] THEN
    tmr_Sa1_HealthyCount := tmr_Sa1_HealthyCount + 1;
END_IF;
IF NOT tmr_Sa1_ChannelFault[3] THEN
    tmr_Sa1_HealthyCount := tmr_Sa1_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Sa1_HealthyCount = 3 THEN
    IF (tmr_Sa1_TriadRaw[1] >= tmr_Sa1_TriadRaw[2] AND tmr_Sa1_TriadRaw[1] <= tmr_Sa1_TriadRaw[3]) OR
       (tmr_Sa1_TriadRaw[1] >= tmr_Sa1_TriadRaw[3] AND tmr_Sa1_TriadRaw[1] <= tmr_Sa1_TriadRaw[2]) THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[1];
    ELSIF (tmr_Sa1_TriadRaw[2] >= tmr_Sa1_TriadRaw[1] AND tmr_Sa1_TriadRaw[2] <= tmr_Sa1_TriadRaw[3]) OR
          (tmr_Sa1_TriadRaw[2] >= tmr_Sa1_TriadRaw[3] AND tmr_Sa1_TriadRaw[2] <= tmr_Sa1_TriadRaw[1]) THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[2];
    ELSE
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[3];
    END_IF;
ELSIF tmr_Sa1_HealthyCount = 2 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Sa1_ChannelFault[1] AND NOT tmr_Sa1_ChannelFault[2] THEN
        rVoted_InnerShapingAir_bar := (tmr_Sa1_TriadRaw[1] + tmr_Sa1_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Sa1_ChannelFault[1] AND NOT tmr_Sa1_ChannelFault[3] THEN
        rVoted_InnerShapingAir_bar := (tmr_Sa1_TriadRaw[1] + tmr_Sa1_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_InnerShapingAir_bar := (tmr_Sa1_TriadRaw[2] + tmr_Sa1_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Sa1_HealthyCount = 1 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Sa1_ChannelFault[1] THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[1];
    ELSIF NOT tmr_Sa1_ChannelFault[2] THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[2];
    ELSE
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[3];
    END_IF;
ELSE
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* ==================== TRIAD 4: BOOTH DOWNDRAFT VELOCITY ANEMOMETERS [m/s] ==================== *)
tmr_Draft_TriadRaw[1] := rBoothDowndraftVel_ChA;
tmr_Draft_TriadRaw[2] := rBoothDowndraftVel_ChB;
tmr_Draft_TriadRaw[3] := rBoothDowndraftVel_ChC;

(* Range Plausibility Pre-Screening [0.0 to 1.5 m/s] *)
IF (tmr_Draft_TriadRaw[1] < 0.0) OR (tmr_Draft_TriadRaw[1] > 1.5) THEN
    tmr_Draft_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Draft_TriadRaw[2] < 0.0) OR (tmr_Draft_TriadRaw[2] > 1.5) THEN
    tmr_Draft_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Draft_TriadRaw[3] < 0.0) OR (tmr_Draft_TriadRaw[3] > 1.5) THEN
    tmr_Draft_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Draft_TriadRaw[1] - tmr_Draft_TriadRaw[2]) > rTol_DraftDiscrep_m_s THEN
    IF ABS(tmr_Draft_TriadRaw[1] - tmr_Draft_TriadRaw[3]) > rTol_DraftDiscrep_m_s THEN
        tmr_Draft_DiscrepTimer_s[1] := tmr_Draft_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Draft_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Draft_TriadRaw[2] - tmr_Draft_TriadRaw[3]) > rTol_DraftDiscrep_m_s THEN
        tmr_Draft_DiscrepTimer_s[2] := tmr_Draft_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Draft_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Draft_DiscrepTimer_s[1] := 0.0;
    tmr_Draft_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Draft_TriadRaw[3] - tmr_Draft_TriadRaw[1]) > rTol_DraftDiscrep_m_s) AND 
   (ABS(tmr_Draft_TriadRaw[3] - tmr_Draft_TriadRaw[2]) > rTol_DraftDiscrep_m_s) THEN
    tmr_Draft_DiscrepTimer_s[3] := tmr_Draft_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Draft_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Draft_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Draft_ChannelFault[1] := TRUE;
END_IF;
IF tmr_Draft_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Draft_ChannelFault[2] := TRUE;
END_IF;
IF tmr_Draft_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Draft_ChannelFault[3] := TRUE;
END_IF;

(* Healthy Channel Count *)
tmr_Draft_HealthyCount := 0;
IF NOT tmr_Draft_ChannelFault[1] THEN
    tmr_Draft_HealthyCount := tmr_Draft_HealthyCount + 1;
END_IF;
IF NOT tmr_Draft_ChannelFault[2] THEN
    tmr_Draft_HealthyCount := tmr_Draft_HealthyCount + 1;
END_IF;
IF NOT tmr_Draft_ChannelFault[3] THEN
    tmr_Draft_HealthyCount := tmr_Draft_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Draft_HealthyCount = 3 THEN
    IF (tmr_Draft_TriadRaw[1] >= tmr_Draft_TriadRaw[2] AND tmr_Draft_TriadRaw[1] <= tmr_Draft_TriadRaw[3]) OR
       (tmr_Draft_TriadRaw[1] >= tmr_Draft_TriadRaw[3] AND tmr_Draft_TriadRaw[1] <= tmr_Draft_TriadRaw[2]) THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[1];
    ELSIF (tmr_Draft_TriadRaw[2] >= tmr_Draft_TriadRaw[1] AND tmr_Draft_TriadRaw[2] <= tmr_Draft_TriadRaw[3]) OR
          (tmr_Draft_TriadRaw[2] >= tmr_Draft_TriadRaw[3] AND tmr_Draft_TriadRaw[2] <= tmr_Draft_TriadRaw[1]) THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[2];
    ELSE
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[3];
    END_IF;
ELSIF tmr_Draft_HealthyCount = 2 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Draft_ChannelFault[1] AND NOT tmr_Draft_ChannelFault[2] THEN
        rVoted_BoothDowndraft_m_s := (tmr_Draft_TriadRaw[1] + tmr_Draft_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Draft_ChannelFault[1] AND NOT tmr_Draft_ChannelFault[3] THEN
        rVoted_BoothDowndraft_m_s := (tmr_Draft_TriadRaw[1] + tmr_Draft_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_BoothDowndraft_m_s := (tmr_Draft_TriadRaw[2] + tmr_Draft_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Draft_HealthyCount = 1 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Draft_ChannelFault[1] THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[1];
    ELSIF NOT tmr_Draft_ChannelFault[2] THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[2];
    ELSE
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[3];
    END_IF;
ELSE
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* =================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & LUENBERGER OBSERVER          *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])                                     *)
(* =================================================================================================== *)

(* 1. Assemble Voted Measurement Vector y_meas (m=4) *)
y_meas[1] := rVoted_TurbineSpeed_rpm;      (* Physical Turbine Speed [rpm] *)
y_meas[2] := rVoted_PaintFlow_cc_min;      (* Physical Coriolis Paint Flow [cc/min] *)
y_meas[3] := rVoted_InnerShapingAir_bar;    (* Physical SA1 Shaping Air Pressure [bar] *)
y_meas[4] := rElectrostaticCurrent_uA;     (* Space Corona Discharge Leakage Current [uA] *)

(* 2. Assemble Current Control Input Vector u_curr (p=4) *)
(* Input 1: Proportional Drive Air Pressure [bar] *)
mpc_U_Trajectory[1,1] := rCmd_TurbineDriveAirValve_bar;
(* Input 2: Servo Dosing Gear Pump Speed [rpm] *)
mpc_U_Trajectory[1,2] := rCmd_DosingServoPumpSpeed_rpm;
(* Input 3: Shaping Air Core/Vortex Ratio Pressure [bar] *)
IF rCmd_OuterShapingAirValve_bar > 0.1 THEN
    mpc_U_Trajectory[1,3] := rCmd_InnerShapingAirValve_bar / rCmd_OuterShapingAirValve_bar;
ELSE
    mpc_U_Trajectory[1,3] := rCmd_InnerShapingAirValve_bar;
END_IF;
(* Input 4: 90kV Cascade Negative Potential Setpoint [-kV] *)
mpc_U_Trajectory[1,4] := rCmd_HighVoltageReference_kV;

(* 3. Compute Predicted Measurement y_hat = C * x_hat + D * u *)
y_hat[1] := cMat_C[1,1] * x_hat[1] + cMat_C[1,2] * x_hat[2] + cMat_C[1,3] * x_hat[3] + cMat_C[1,4] * x_hat[4] + cMat_C[1,5] * x_hat[5] + cMat_C[1,6] * x_hat[6] + cMat_C[1,7] * x_hat[7] + cMat_C[1,8] * x_hat[8] + dMat_D[1,1] * mpc_U_Trajectory[1,1] + dMat_D[1,2] * mpc_U_Trajectory[1,2] + dMat_D[1,3] * mpc_U_Trajectory[1,3] + dMat_D[1,4] * mpc_U_Trajectory[1,4];
y_hat[2] := cMat_C[2,1] * x_hat[1] + cMat_C[2,2] * x_hat[2] + cMat_C[2,3] * x_hat[3] + cMat_C[2,4] * x_hat[4] + cMat_C[2,5] * x_hat[5] + cMat_C[2,6] * x_hat[6] + cMat_C[2,7] * x_hat[7] + cMat_C[2,8] * x_hat[8] + dMat_D[2,1] * mpc_U_Trajectory[1,1] + dMat_D[2,2] * mpc_U_Trajectory[1,2] + dMat_D[2,3] * mpc_U_Trajectory[1,3] + dMat_D[2,4] * mpc_U_Trajectory[1,4];
y_hat[3] := cMat_C[3,1] * x_hat[1] + cMat_C[3,2] * x_hat[2] + cMat_C[3,3] * x_hat[3] + cMat_C[3,4] * x_hat[4] + cMat_C[3,5] * x_hat[5] + cMat_C[3,6] * x_hat[6] + cMat_C[3,7] * x_hat[7] + cMat_C[3,8] * x_hat[8] + dMat_D[3,1] * mpc_U_Trajectory[1,1] + dMat_D[3,2] * mpc_U_Trajectory[1,2] + dMat_D[3,3] * mpc_U_Trajectory[1,3] + dMat_D[3,4] * mpc_U_Trajectory[1,4];
y_hat[4] := cMat_C[4,1] * x_hat[1] + cMat_C[4,2] * x_hat[2] + cMat_C[4,3] * x_hat[3] + cMat_C[4,4] * x_hat[4] + cMat_C[4,5] * x_hat[5] + cMat_C[4,6] * x_hat[6] + cMat_C[4,7] * x_hat[7] + cMat_C[4,8] * x_hat[8] + dMat_D[4,1] * mpc_U_Trajectory[1,1] + dMat_D[4,2] * mpc_U_Trajectory[1,2] + dMat_D[4,3] * mpc_U_Trajectory[1,3] + dMat_D[4,4] * mpc_U_Trajectory[1,4];

(* 4. Compute Observer Innovation Residual y_innov = y_meas - y_hat *)
y_innov[1] := y_meas[1] - y_hat[1];
y_innov[2] := y_meas[2] - y_hat[2];
y_innov[3] := y_meas[3] - y_hat[3];
y_innov[4] := y_meas[4] - y_hat[4];

(* 5. Full First-Principles State Propagation with Explicit Unrolled Arithmetic: *)
(*    x_hat_next[i] = Sum_j(A[i,j]*x_hat[j]) + Sum_k(B[i,k]*u[k]) + Sum_m(L[i,m]*y_innov[m]) *)
(* State 1: Turbine Spindle Speed [rpm] *)
x_hat_next[1] := (aMat_A[1,1] * x_hat[1] + aMat_A[1,2] * x_hat[2] + aMat_A[1,3] * x_hat[3] + aMat_A[1,4] * x_hat[4] + aMat_A[1,5] * x_hat[5] + aMat_A[1,6] * x_hat[6] + aMat_A[1,7] * x_hat[7] + aMat_A[1,8] * x_hat[8])
                + (bMat_B[1,1] * mpc_U_Trajectory[1,1] + bMat_B[1,2] * mpc_U_Trajectory[1,2] + bMat_B[1,3] * mpc_U_Trajectory[1,3] + bMat_B[1,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[1,1] * y_innov[1] + lMat_L[1,2] * y_innov[2] + lMat_L[1,3] * y_innov[3] + lMat_L[1,4] * y_innov[4]);

(* State 2: Bell Cup Liquid Film Couette-Poiseuille Thickness [um] *)
x_hat_next[2] := (aMat_A[2,1] * x_hat[1] + aMat_A[2,2] * x_hat[2] + aMat_A[2,3] * x_hat[3] + aMat_A[2,4] * x_hat[4] + aMat_A[2,5] * x_hat[5] + aMat_A[2,6] * x_hat[6] + aMat_A[2,7] * x_hat[7] + aMat_A[2,8] * x_hat[8])
                + (bMat_B[2,1] * mpc_U_Trajectory[1,1] + bMat_B[2,2] * mpc_U_Trajectory[1,2] + bMat_B[2,3] * mpc_U_Trajectory[1,3] + bMat_B[2,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[2,1] * y_innov[1] + lMat_L[2,2] * y_innov[2] + lMat_L[2,3] * y_innov[3] + lMat_L[2,4] * y_innov[4]);

(* State 3: Aerosol Sauter Mean Droplet Diameter D32 [um] *)
x_hat_next[3] := (aMat_A[3,1] * x_hat[1] + aMat_A[3,2] * x_hat[2] + aMat_A[3,3] * x_hat[3] + aMat_A[3,4] * x_hat[4] + aMat_A[3,5] * x_hat[5] + aMat_A[3,6] * x_hat[6] + aMat_A[3,7] * x_hat[7] + aMat_A[3,8] * x_hat[8])
                + (bMat_B[3,1] * mpc_U_Trajectory[1,1] + bMat_B[3,2] * mpc_U_Trajectory[1,2] + bMat_B[3,3] * mpc_U_Trajectory[1,3] + bMat_B[3,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[3,1] * y_innov[1] + lMat_L[3,2] * y_innov[2] + lMat_L[3,3] * y_innov[3] + lMat_L[3,4] * y_innov[4]);

(* State 4: Dynamic Coriolis Paint Mass Flow Rate [cc/min] *)
x_hat_next[4] := (aMat_A[4,1] * x_hat[1] + aMat_A[4,2] * x_hat[2] + aMat_A[4,3] * x_hat[3] + aMat_A[4,4] * x_hat[4] + aMat_A[4,5] * x_hat[5] + aMat_A[4,6] * x_hat[6] + aMat_A[4,7] * x_hat[7] + aMat_A[4,8] * x_hat[8])
                + (bMat_B[4,1] * mpc_U_Trajectory[1,1] + bMat_B[4,2] * mpc_U_Trajectory[1,2] + bMat_B[4,3] * mpc_U_Trajectory[1,3] + bMat_B[4,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[4,1] * y_innov[1] + lMat_L[4,2] * y_innov[2] + lMat_L[4,3] * y_innov[3] + lMat_L[4,4] * y_innov[4]);

(* State 5: Atomizer Bell Fluid Delivery Tip Pressure [bar] *)
x_hat_next[5] := (aMat_A[5,1] * x_hat[1] + aMat_A[5,2] * x_hat[2] + aMat_A[5,3] * x_hat[3] + aMat_A[5,4] * x_hat[4] + aMat_A[5,5] * x_hat[5] + aMat_A[5,6] * x_hat[6] + aMat_A[5,7] * x_hat[7] + aMat_A[5,8] * x_hat[8])
                + (bMat_B[5,1] * mpc_U_Trajectory[1,1] + bMat_B[5,2] * mpc_U_Trajectory[1,2] + bMat_B[5,3] * mpc_U_Trajectory[1,3] + bMat_B[5,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[5,1] * y_innov[1] + lMat_L[5,2] * y_innov[2] + lMat_L[5,3] * y_innov[3] + lMat_L[5,4] * y_innov[4]);

(* State 6: Eco-Shaping Air Inner Vortex Velocity [m/s] *)
x_hat_next[6] := (aMat_A[6,1] * x_hat[1] + aMat_A[6,2] * x_hat[2] + aMat_A[6,3] * x_hat[3] + aMat_A[6,4] * x_hat[4] + aMat_A[6,5] * x_hat[5] + aMat_A[6,6] * x_hat[6] + aMat_A[6,7] * x_hat[7] + aMat_A[6,8] * x_hat[8])
                + (bMat_B[6,1] * mpc_U_Trajectory[1,1] + bMat_B[6,2] * mpc_U_Trajectory[1,2] + bMat_B[6,3] * mpc_U_Trajectory[1,3] + bMat_B[6,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[6,1] * y_innov[1] + lMat_L[6,2] * y_innov[2] + lMat_L[6,3] * y_innov[3] + lMat_L[6,4] * y_innov[4]);

(* State 7: Electrostatic Space Charge Drift Potential Gradient [kV/cm] *)
x_hat_next[7] := (aMat_A[7,1] * x_hat[1] + aMat_A[7,2] * x_hat[2] + aMat_A[7,3] * x_hat[3] + aMat_A[7,4] * x_hat[4] + aMat_A[7,5] * x_hat[5] + aMat_A[7,6] * x_hat[6] + aMat_A[7,7] * x_hat[7] + aMat_A[7,8] * x_hat[8])
                + (bMat_B[7,1] * mpc_U_Trajectory[1,1] + bMat_B[7,2] * mpc_U_Trajectory[1,2] + bMat_B[7,3] * mpc_U_Trajectory[1,3] + bMat_B[7,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[7,1] * y_innov[1] + lMat_L[7,2] * y_innov[2] + lMat_L[7,3] * y_innov[3] + lMat_L[7,4] * y_innov[4]);

(* State 8: Automotive Body Panel Deposited Wet Film Thickness [um] *)
x_hat_next[8] := (aMat_A[8,1] * x_hat[1] + aMat_A[8,2] * x_hat[2] + aMat_A[8,3] * x_hat[3] + aMat_A[8,4] * x_hat[4] + aMat_A[8,5] * x_hat[5] + aMat_A[8,6] * x_hat[6] + aMat_A[8,7] * x_hat[7] + aMat_A[8,8] * x_hat[8])
                + (bMat_B[8,1] * mpc_U_Trajectory[1,1] + bMat_B[8,2] * mpc_U_Trajectory[1,2] + bMat_B[8,3] * mpc_U_Trajectory[1,3] + bMat_B[8,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[8,1] * y_innov[1] + lMat_L[8,2] * y_innov[2] + lMat_L[8,3] * y_innov[3] + lMat_L[8,4] * y_innov[4]);

(* 6. Physical Conservation Law Bounding & Saturation Clamping *)
IF x_hat_next[1] < 0.0 THEN
    x_hat[1] := 0.0; (* Clamp Minimum Safe Physical Limit: Spindle Speed [rpm] *)
ELSIF x_hat_next[1] > 75000.0 THEN
    x_hat[1] := 75000.0; (* Clamp Maximum Physical Limit: Spindle Speed [rpm] *)
ELSE
    x_hat[1] := x_hat_next[1];
END_IF;
IF x_hat_next[2] < 0.1 THEN
    x_hat[2] := 0.1; (* Clamp Minimum Safe Physical Limit: Cup Liquid Film Thickness [um] *)
ELSIF x_hat_next[2] > 150.0 THEN
    x_hat[2] := 150.0; (* Clamp Maximum Physical Limit: Cup Liquid Film Thickness [um] *)
ELSE
    x_hat[2] := x_hat_next[2];
END_IF;
IF x_hat_next[3] < 5.0 THEN
    x_hat[3] := 5.0; (* Clamp Minimum Safe Physical Limit: Sauter Droplet Diameter D32 [um] *)
ELSIF x_hat_next[3] > 80.0 THEN
    x_hat[3] := 80.0; (* Clamp Maximum Physical Limit: Sauter Droplet Diameter D32 [um] *)
ELSE
    x_hat[3] := x_hat_next[3];
END_IF;
IF x_hat_next[4] < 0.0 THEN
    x_hat[4] := 0.0; (* Clamp Minimum Safe Physical Limit: Paint Flow Rate [cc/min] *)
ELSIF x_hat_next[4] > 600.0 THEN
    x_hat[4] := 600.0; (* Clamp Maximum Physical Limit: Paint Flow Rate [cc/min] *)
ELSE
    x_hat[4] := x_hat_next[4];
END_IF;
IF x_hat_next[5] < 0.0 THEN
    x_hat[5] := 0.0; (* Clamp Minimum Safe Physical Limit: Fluid Tip Pressure [bar] *)
ELSIF x_hat_next[5] > 10.0 THEN
    x_hat[5] := 10.0; (* Clamp Maximum Physical Limit: Fluid Tip Pressure [bar] *)
ELSE
    x_hat[5] := x_hat_next[5];
END_IF;
IF x_hat_next[6] < 0.0 THEN
    x_hat[6] := 0.0; (* Clamp Minimum Safe Physical Limit: Vortex Velocity [m/s] *)
ELSIF x_hat_next[6] > 35.0 THEN
    x_hat[6] := 35.0; (* Clamp Maximum Physical Limit: Vortex Velocity [m/s] *)
ELSE
    x_hat[6] := x_hat_next[6];
END_IF;
IF x_hat_next[7] < 0.0 THEN
    x_hat[7] := 0.0; (* Clamp Minimum Safe Physical Limit: Electrostatic Drift Field [kV/cm] *)
ELSIF x_hat_next[7] > 8.0 THEN
    x_hat[7] := 8.0; (* Clamp Maximum Physical Limit: Electrostatic Drift Field [kV/cm] *)
ELSE
    x_hat[7] := x_hat_next[7];
END_IF;
IF x_hat_next[8] < 0.0 THEN
    x_hat[8] := 0.0; (* Clamp Minimum Safe Physical Limit: Panel Wet Film Thickness [um] *)
ELSIF x_hat_next[8] > 80.0 THEN
    x_hat[8] := 80.0; (* Clamp Maximum Physical Limit: Panel Wet Film Thickness [um] *)
ELSE
    x_hat[8] := x_hat_next[8];
END_IF;

(* 7. Update Cyber-Physical Observation Telemetry Outputs *)
rEst_FilmThickness_um := x_hat[2];
rEst_SauterMeanDiameter_um := x_hat[3];
rEst_WetFilmThickness_um := x_hat[8];

(* First-Principles Transfer Efficiency Calculation: *)
(* Function of Electrostatic Potential, Droplet Inertia (Stokes Number) & Air Downdraft *)
IF rRobotTcpSpeed_mm_s > 10.0 AND rPaintDensity_kg_m3 > 500.0 THEN
    rEst_TransferEfficiency_Pct := 65.0 
        + (ABS(rHighVoltageFeedback_kV) * 0.28)
        - (rVoted_BoothDowndraft_m_s * 8.5)
        - (x_hat[3] * 0.12)
        + (rTargetPanelDistance_mm * 0.02);
    IF rEst_TransferEfficiency_Pct > 96.5 THEN
        rEst_TransferEfficiency_Pct := 96.5;
    ELSIF rEst_TransferEfficiency_Pct < 45.0 THEN
        rEst_TransferEfficiency_Pct := 45.0;
    END_IF;
ELSE
    rEst_TransferEfficiency_Pct := 0.0;
END_IF;

(* =================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME PGD                      *)
(*          QUADRATIC COST MINIMIZATION OVER ROTATIONAL SPEED, FLUID DELIVERY, SHAPING AIR & HV      *)
(* =================================================================================================== *)

IF bAutonomousMpcPermissive AND bAutoModePermissive AND (ePackMLCurrentState = 4) THEN
    (* 1. Setpoint Trajectory Construction from Recipe Parameters *)
    mpc_StateSetpoint[1] := rSet_TargetTurbineSpeed_rpm;   (* State 1: Spindle Speed Target [rpm] *)
    mpc_StateSetpoint[2] := 24.5;                          (* State 2: Bell Cup Ideal Film Thickness [um] *)
    mpc_StateSetpoint[3] := 22.0;                          (* State 3: Target Droplet Sauter Mean Diameter D32 [um] *)
    mpc_StateSetpoint[4] := rSet_TargetPaintFlow_cc_min;   (* State 4: Coriolis Paint Mass Flow Target [cc/min] *)
    mpc_StateSetpoint[5] := 4.2;                           (* State 5: Optimum Fluid Delivery Pressure [bar] *)
    mpc_StateSetpoint[6] := 18.5;                          (* State 6: Eco-Shaping Air Vortex Velocity [m/s] *)
    mpc_StateSetpoint[7] := 4.8;                           (* State 7: Space Electrostatic Potential Gradient [kV/cm] *)
    mpc_StateSetpoint[8] := rTargetWetFilmThickness_um;    (* State 8: Target Uniform Wet Film Thickness [um] *)

    mpc_InputSetpoint[1] := 4.2;                           (* Input 1: Nominal Drive Air Valve [bar] *)
    mpc_InputSetpoint[2] := rSet_TargetPaintFlow_cc_min / 3.15; (* Input 2: Nominal Servo Gear Pump Speed [rpm] *)
    mpc_InputSetpoint[3] := 1.45;                          (* Input 3: Nominal Shaping Air Ratio [bar] *)
    mpc_InputSetpoint[4] := rSet_TargetHighVoltage_kV;     (* Input 4: Nominal Cascade Negative Potential [-kV] *)

    (* 2. Receding Horizon Shift: Warm-Start Trajectory with Predecessor Horizon (k -> k-1) *)
    mpc_U_Trajectory[1,1] := mpc_U_Trajectory[2,1];
    mpc_U_Trajectory[1,2] := mpc_U_Trajectory[2,2];
    mpc_U_Trajectory[1,3] := mpc_U_Trajectory[2,3];
    mpc_U_Trajectory[1,4] := mpc_U_Trajectory[2,4];
    mpc_U_Trajectory[2,1] := mpc_U_Trajectory[3,1];
    mpc_U_Trajectory[2,2] := mpc_U_Trajectory[3,2];
    mpc_U_Trajectory[2,3] := mpc_U_Trajectory[3,3];
    mpc_U_Trajectory[2,4] := mpc_U_Trajectory[3,4];
    mpc_U_Trajectory[3,1] := mpc_U_Trajectory[4,1];
    mpc_U_Trajectory[3,2] := mpc_U_Trajectory[4,2];
    mpc_U_Trajectory[3,3] := mpc_U_Trajectory[4,3];
    mpc_U_Trajectory[3,4] := mpc_U_Trajectory[4,4];
    mpc_U_Trajectory[4,1] := mpc_U_Trajectory[5,1];
    mpc_U_Trajectory[4,2] := mpc_U_Trajectory[5,2];
    mpc_U_Trajectory[4,3] := mpc_U_Trajectory[5,3];
    mpc_U_Trajectory[4,4] := mpc_U_Trajectory[5,4];
    mpc_U_Trajectory[5,1] := mpc_U_Trajectory[6,1];
    mpc_U_Trajectory[5,2] := mpc_U_Trajectory[6,2];
    mpc_U_Trajectory[5,3] := mpc_U_Trajectory[6,3];
    mpc_U_Trajectory[5,4] := mpc_U_Trajectory[6,4];
    mpc_U_Trajectory[6,1] := mpc_U_Trajectory[7,1];
    mpc_U_Trajectory[6,2] := mpc_U_Trajectory[7,2];
    mpc_U_Trajectory[6,3] := mpc_U_Trajectory[7,3];
    mpc_U_Trajectory[6,4] := mpc_U_Trajectory[7,4];
    mpc_U_Trajectory[7,1] := mpc_U_Trajectory[8,1];
    mpc_U_Trajectory[7,2] := mpc_U_Trajectory[8,2];
    mpc_U_Trajectory[7,3] := mpc_U_Trajectory[8,3];
    mpc_U_Trajectory[7,4] := mpc_U_Trajectory[8,4];
    mpc_U_Trajectory[8,1] := mpc_InputSetpoint[1]; (* Terminal Stage Input Default *)
    mpc_U_Trajectory[8,2] := mpc_InputSetpoint[2]; (* Terminal Stage Input Default *)
    mpc_U_Trajectory[8,3] := mpc_InputSetpoint[3]; (* Terminal Stage Input Default *)
    mpc_U_Trajectory[8,4] := mpc_InputSetpoint[4]; (* Terminal Stage Input Default *)

    (* 3. Real-Time Iterative Projected Gradient Descent (PGD) Optimizations (2 Iteration) *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 1 OF 2: FORWARD TRAJECTORY PREDICTION (k=1 TO 8)                                *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Stage k=1: State Prediction from Current Observed State x_hat *)
    mpc_X_Trajectory[1,1] := (aMat_A[1,1] * x_hat[1] + aMat_A[1,2] * x_hat[2] + aMat_A[1,3] * x_hat[3] + aMat_A[1,4] * x_hat[4] + aMat_A[1,5] * x_hat[5] + aMat_A[1,6] * x_hat[6] + aMat_A[1,7] * x_hat[7] + aMat_A[1,8] * x_hat[8]) + (bMat_B[1,1] * mpc_U_Trajectory[1,1] + bMat_B[1,2] * mpc_U_Trajectory[1,2] + bMat_B[1,3] * mpc_U_Trajectory[1,3] + bMat_B[1,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,2] := (aMat_A[2,1] * x_hat[1] + aMat_A[2,2] * x_hat[2] + aMat_A[2,3] * x_hat[3] + aMat_A[2,4] * x_hat[4] + aMat_A[2,5] * x_hat[5] + aMat_A[2,6] * x_hat[6] + aMat_A[2,7] * x_hat[7] + aMat_A[2,8] * x_hat[8]) + (bMat_B[2,1] * mpc_U_Trajectory[1,1] + bMat_B[2,2] * mpc_U_Trajectory[1,2] + bMat_B[2,3] * mpc_U_Trajectory[1,3] + bMat_B[2,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,3] := (aMat_A[3,1] * x_hat[1] + aMat_A[3,2] * x_hat[2] + aMat_A[3,3] * x_hat[3] + aMat_A[3,4] * x_hat[4] + aMat_A[3,5] * x_hat[5] + aMat_A[3,6] * x_hat[6] + aMat_A[3,7] * x_hat[7] + aMat_A[3,8] * x_hat[8]) + (bMat_B[3,1] * mpc_U_Trajectory[1,1] + bMat_B[3,2] * mpc_U_Trajectory[1,2] + bMat_B[3,3] * mpc_U_Trajectory[1,3] + bMat_B[3,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,4] := (aMat_A[4,1] * x_hat[1] + aMat_A[4,2] * x_hat[2] + aMat_A[4,3] * x_hat[3] + aMat_A[4,4] * x_hat[4] + aMat_A[4,5] * x_hat[5] + aMat_A[4,6] * x_hat[6] + aMat_A[4,7] * x_hat[7] + aMat_A[4,8] * x_hat[8]) + (bMat_B[4,1] * mpc_U_Trajectory[1,1] + bMat_B[4,2] * mpc_U_Trajectory[1,2] + bMat_B[4,3] * mpc_U_Trajectory[1,3] + bMat_B[4,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,5] := (aMat_A[5,1] * x_hat[1] + aMat_A[5,2] * x_hat[2] + aMat_A[5,3] * x_hat[3] + aMat_A[5,4] * x_hat[4] + aMat_A[5,5] * x_hat[5] + aMat_A[5,6] * x_hat[6] + aMat_A[5,7] * x_hat[7] + aMat_A[5,8] * x_hat[8]) + (bMat_B[5,1] * mpc_U_Trajectory[1,1] + bMat_B[5,2] * mpc_U_Trajectory[1,2] + bMat_B[5,3] * mpc_U_Trajectory[1,3] + bMat_B[5,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,6] := (aMat_A[6,1] * x_hat[1] + aMat_A[6,2] * x_hat[2] + aMat_A[6,3] * x_hat[3] + aMat_A[6,4] * x_hat[4] + aMat_A[6,5] * x_hat[5] + aMat_A[6,6] * x_hat[6] + aMat_A[6,7] * x_hat[7] + aMat_A[6,8] * x_hat[8]) + (bMat_B[6,1] * mpc_U_Trajectory[1,1] + bMat_B[6,2] * mpc_U_Trajectory[1,2] + bMat_B[6,3] * mpc_U_Trajectory[1,3] + bMat_B[6,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,7] := (aMat_A[7,1] * x_hat[1] + aMat_A[7,2] * x_hat[2] + aMat_A[7,3] * x_hat[3] + aMat_A[7,4] * x_hat[4] + aMat_A[7,5] * x_hat[5] + aMat_A[7,6] * x_hat[6] + aMat_A[7,7] * x_hat[7] + aMat_A[7,8] * x_hat[8]) + (bMat_B[7,1] * mpc_U_Trajectory[1,1] + bMat_B[7,2] * mpc_U_Trajectory[1,2] + bMat_B[7,3] * mpc_U_Trajectory[1,3] + bMat_B[7,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,8] := (aMat_A[8,1] * x_hat[1] + aMat_A[8,2] * x_hat[2] + aMat_A[8,3] * x_hat[3] + aMat_A[8,4] * x_hat[4] + aMat_A[8,5] * x_hat[5] + aMat_A[8,6] * x_hat[6] + aMat_A[8,7] * x_hat[7] + aMat_A[8,8] * x_hat[8]) + (bMat_B[8,1] * mpc_U_Trajectory[1,1] + bMat_B[8,2] * mpc_U_Trajectory[1,2] + bMat_B[8,3] * mpc_U_Trajectory[1,3] + bMat_B[8,4] * mpc_U_Trajectory[1,4]);

    (* Stage k=2: State Prediction from Predecessor Stage k=1 *)
    mpc_X_Trajectory[2,1] := (aMat_A[1,1] * mpc_X_Trajectory[1,1] + aMat_A[1,2] * mpc_X_Trajectory[1,2] + aMat_A[1,3] * mpc_X_Trajectory[1,3] + aMat_A[1,4] * mpc_X_Trajectory[1,4] + aMat_A[1,5] * mpc_X_Trajectory[1,5] + aMat_A[1,6] * mpc_X_Trajectory[1,6] + aMat_A[1,7] * mpc_X_Trajectory[1,7] + aMat_A[1,8] * mpc_X_Trajectory[1,8]) + (bMat_B[1,1] * mpc_U_Trajectory[2,1] + bMat_B[1,2] * mpc_U_Trajectory[2,2] + bMat_B[1,3] * mpc_U_Trajectory[2,3] + bMat_B[1,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,2] := (aMat_A[2,1] * mpc_X_Trajectory[1,1] + aMat_A[2,2] * mpc_X_Trajectory[1,2] + aMat_A[2,3] * mpc_X_Trajectory[1,3] + aMat_A[2,4] * mpc_X_Trajectory[1,4] + aMat_A[2,5] * mpc_X_Trajectory[1,5] + aMat_A[2,6] * mpc_X_Trajectory[1,6] + aMat_A[2,7] * mpc_X_Trajectory[1,7] + aMat_A[2,8] * mpc_X_Trajectory[1,8]) + (bMat_B[2,1] * mpc_U_Trajectory[2,1] + bMat_B[2,2] * mpc_U_Trajectory[2,2] + bMat_B[2,3] * mpc_U_Trajectory[2,3] + bMat_B[2,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,3] := (aMat_A[3,1] * mpc_X_Trajectory[1,1] + aMat_A[3,2] * mpc_X_Trajectory[1,2] + aMat_A[3,3] * mpc_X_Trajectory[1,3] + aMat_A[3,4] * mpc_X_Trajectory[1,4] + aMat_A[3,5] * mpc_X_Trajectory[1,5] + aMat_A[3,6] * mpc_X_Trajectory[1,6] + aMat_A[3,7] * mpc_X_Trajectory[1,7] + aMat_A[3,8] * mpc_X_Trajectory[1,8]) + (bMat_B[3,1] * mpc_U_Trajectory[2,1] + bMat_B[3,2] * mpc_U_Trajectory[2,2] + bMat_B[3,3] * mpc_U_Trajectory[2,3] + bMat_B[3,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,4] := (aMat_A[4,1] * mpc_X_Trajectory[1,1] + aMat_A[4,2] * mpc_X_Trajectory[1,2] + aMat_A[4,3] * mpc_X_Trajectory[1,3] + aMat_A[4,4] * mpc_X_Trajectory[1,4] + aMat_A[4,5] * mpc_X_Trajectory[1,5] + aMat_A[4,6] * mpc_X_Trajectory[1,6] + aMat_A[4,7] * mpc_X_Trajectory[1,7] + aMat_A[4,8] * mpc_X_Trajectory[1,8]) + (bMat_B[4,1] * mpc_U_Trajectory[2,1] + bMat_B[4,2] * mpc_U_Trajectory[2,2] + bMat_B[4,3] * mpc_U_Trajectory[2,3] + bMat_B[4,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,5] := (aMat_A[5,1] * mpc_X_Trajectory[1,1] + aMat_A[5,2] * mpc_X_Trajectory[1,2] + aMat_A[5,3] * mpc_X_Trajectory[1,3] + aMat_A[5,4] * mpc_X_Trajectory[1,4] + aMat_A[5,5] * mpc_X_Trajectory[1,5] + aMat_A[5,6] * mpc_X_Trajectory[1,6] + aMat_A[5,7] * mpc_X_Trajectory[1,7] + aMat_A[5,8] * mpc_X_Trajectory[1,8]) + (bMat_B[5,1] * mpc_U_Trajectory[2,1] + bMat_B[5,2] * mpc_U_Trajectory[2,2] + bMat_B[5,3] * mpc_U_Trajectory[2,3] + bMat_B[5,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,6] := (aMat_A[6,1] * mpc_X_Trajectory[1,1] + aMat_A[6,2] * mpc_X_Trajectory[1,2] + aMat_A[6,3] * mpc_X_Trajectory[1,3] + aMat_A[6,4] * mpc_X_Trajectory[1,4] + aMat_A[6,5] * mpc_X_Trajectory[1,5] + aMat_A[6,6] * mpc_X_Trajectory[1,6] + aMat_A[6,7] * mpc_X_Trajectory[1,7] + aMat_A[6,8] * mpc_X_Trajectory[1,8]) + (bMat_B[6,1] * mpc_U_Trajectory[2,1] + bMat_B[6,2] * mpc_U_Trajectory[2,2] + bMat_B[6,3] * mpc_U_Trajectory[2,3] + bMat_B[6,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,7] := (aMat_A[7,1] * mpc_X_Trajectory[1,1] + aMat_A[7,2] * mpc_X_Trajectory[1,2] + aMat_A[7,3] * mpc_X_Trajectory[1,3] + aMat_A[7,4] * mpc_X_Trajectory[1,4] + aMat_A[7,5] * mpc_X_Trajectory[1,5] + aMat_A[7,6] * mpc_X_Trajectory[1,6] + aMat_A[7,7] * mpc_X_Trajectory[1,7] + aMat_A[7,8] * mpc_X_Trajectory[1,8]) + (bMat_B[7,1] * mpc_U_Trajectory[2,1] + bMat_B[7,2] * mpc_U_Trajectory[2,2] + bMat_B[7,3] * mpc_U_Trajectory[2,3] + bMat_B[7,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,8] := (aMat_A[8,1] * mpc_X_Trajectory[1,1] + aMat_A[8,2] * mpc_X_Trajectory[1,2] + aMat_A[8,3] * mpc_X_Trajectory[1,3] + aMat_A[8,4] * mpc_X_Trajectory[1,4] + aMat_A[8,5] * mpc_X_Trajectory[1,5] + aMat_A[8,6] * mpc_X_Trajectory[1,6] + aMat_A[8,7] * mpc_X_Trajectory[1,7] + aMat_A[8,8] * mpc_X_Trajectory[1,8]) + (bMat_B[8,1] * mpc_U_Trajectory[2,1] + bMat_B[8,2] * mpc_U_Trajectory[2,2] + bMat_B[8,3] * mpc_U_Trajectory[2,3] + bMat_B[8,4] * mpc_U_Trajectory[2,4]);

    (* Stage k=3: State Prediction from Predecessor Stage k=2 *)
    mpc_X_Trajectory[3,1] := (aMat_A[1,1] * mpc_X_Trajectory[2,1] + aMat_A[1,2] * mpc_X_Trajectory[2,2] + aMat_A[1,3] * mpc_X_Trajectory[2,3] + aMat_A[1,4] * mpc_X_Trajectory[2,4] + aMat_A[1,5] * mpc_X_Trajectory[2,5] + aMat_A[1,6] * mpc_X_Trajectory[2,6] + aMat_A[1,7] * mpc_X_Trajectory[2,7] + aMat_A[1,8] * mpc_X_Trajectory[2,8]) + (bMat_B[1,1] * mpc_U_Trajectory[3,1] + bMat_B[1,2] * mpc_U_Trajectory[3,2] + bMat_B[1,3] * mpc_U_Trajectory[3,3] + bMat_B[1,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,2] := (aMat_A[2,1] * mpc_X_Trajectory[2,1] + aMat_A[2,2] * mpc_X_Trajectory[2,2] + aMat_A[2,3] * mpc_X_Trajectory[2,3] + aMat_A[2,4] * mpc_X_Trajectory[2,4] + aMat_A[2,5] * mpc_X_Trajectory[2,5] + aMat_A[2,6] * mpc_X_Trajectory[2,6] + aMat_A[2,7] * mpc_X_Trajectory[2,7] + aMat_A[2,8] * mpc_X_Trajectory[2,8]) + (bMat_B[2,1] * mpc_U_Trajectory[3,1] + bMat_B[2,2] * mpc_U_Trajectory[3,2] + bMat_B[2,3] * mpc_U_Trajectory[3,3] + bMat_B[2,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,3] := (aMat_A[3,1] * mpc_X_Trajectory[2,1] + aMat_A[3,2] * mpc_X_Trajectory[2,2] + aMat_A[3,3] * mpc_X_Trajectory[2,3] + aMat_A[3,4] * mpc_X_Trajectory[2,4] + aMat_A[3,5] * mpc_X_Trajectory[2,5] + aMat_A[3,6] * mpc_X_Trajectory[2,6] + aMat_A[3,7] * mpc_X_Trajectory[2,7] + aMat_A[3,8] * mpc_X_Trajectory[2,8]) + (bMat_B[3,1] * mpc_U_Trajectory[3,1] + bMat_B[3,2] * mpc_U_Trajectory[3,2] + bMat_B[3,3] * mpc_U_Trajectory[3,3] + bMat_B[3,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,4] := (aMat_A[4,1] * mpc_X_Trajectory[2,1] + aMat_A[4,2] * mpc_X_Trajectory[2,2] + aMat_A[4,3] * mpc_X_Trajectory[2,3] + aMat_A[4,4] * mpc_X_Trajectory[2,4] + aMat_A[4,5] * mpc_X_Trajectory[2,5] + aMat_A[4,6] * mpc_X_Trajectory[2,6] + aMat_A[4,7] * mpc_X_Trajectory[2,7] + aMat_A[4,8] * mpc_X_Trajectory[2,8]) + (bMat_B[4,1] * mpc_U_Trajectory[3,1] + bMat_B[4,2] * mpc_U_Trajectory[3,2] + bMat_B[4,3] * mpc_U_Trajectory[3,3] + bMat_B[4,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,5] := (aMat_A[5,1] * mpc_X_Trajectory[2,1] + aMat_A[5,2] * mpc_X_Trajectory[2,2] + aMat_A[5,3] * mpc_X_Trajectory[2,3] + aMat_A[5,4] * mpc_X_Trajectory[2,4] + aMat_A[5,5] * mpc_X_Trajectory[2,5] + aMat_A[5,6] * mpc_X_Trajectory[2,6] + aMat_A[5,7] * mpc_X_Trajectory[2,7] + aMat_A[5,8] * mpc_X_Trajectory[2,8]) + (bMat_B[5,1] * mpc_U_Trajectory[3,1] + bMat_B[5,2] * mpc_U_Trajectory[3,2] + bMat_B[5,3] * mpc_U_Trajectory[3,3] + bMat_B[5,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,6] := (aMat_A[6,1] * mpc_X_Trajectory[2,1] + aMat_A[6,2] * mpc_X_Trajectory[2,2] + aMat_A[6,3] * mpc_X_Trajectory[2,3] + aMat_A[6,4] * mpc_X_Trajectory[2,4] + aMat_A[6,5] * mpc_X_Trajectory[2,5] + aMat_A[6,6] * mpc_X_Trajectory[2,6] + aMat_A[6,7] * mpc_X_Trajectory[2,7] + aMat_A[6,8] * mpc_X_Trajectory[2,8]) + (bMat_B[6,1] * mpc_U_Trajectory[3,1] + bMat_B[6,2] * mpc_U_Trajectory[3,2] + bMat_B[6,3] * mpc_U_Trajectory[3,3] + bMat_B[6,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,7] := (aMat_A[7,1] * mpc_X_Trajectory[2,1] + aMat_A[7,2] * mpc_X_Trajectory[2,2] + aMat_A[7,3] * mpc_X_Trajectory[2,3] + aMat_A[7,4] * mpc_X_Trajectory[2,4] + aMat_A[7,5] * mpc_X_Trajectory[2,5] + aMat_A[7,6] * mpc_X_Trajectory[2,6] + aMat_A[7,7] * mpc_X_Trajectory[2,7] + aMat_A[7,8] * mpc_X_Trajectory[2,8]) + (bMat_B[7,1] * mpc_U_Trajectory[3,1] + bMat_B[7,2] * mpc_U_Trajectory[3,2] + bMat_B[7,3] * mpc_U_Trajectory[3,3] + bMat_B[7,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,8] := (aMat_A[8,1] * mpc_X_Trajectory[2,1] + aMat_A[8,2] * mpc_X_Trajectory[2,2] + aMat_A[8,3] * mpc_X_Trajectory[2,3] + aMat_A[8,4] * mpc_X_Trajectory[2,4] + aMat_A[8,5] * mpc_X_Trajectory[2,5] + aMat_A[8,6] * mpc_X_Trajectory[2,6] + aMat_A[8,7] * mpc_X_Trajectory[2,7] + aMat_A[8,8] * mpc_X_Trajectory[2,8]) + (bMat_B[8,1] * mpc_U_Trajectory[3,1] + bMat_B[8,2] * mpc_U_Trajectory[3,2] + bMat_B[8,3] * mpc_U_Trajectory[3,3] + bMat_B[8,4] * mpc_U_Trajectory[3,4]);

    (* Stage k=4: State Prediction from Predecessor Stage k=3 *)
    mpc_X_Trajectory[4,1] := (aMat_A[1,1] * mpc_X_Trajectory[3,1] + aMat_A[1,2] * mpc_X_Trajectory[3,2] + aMat_A[1,3] * mpc_X_Trajectory[3,3] + aMat_A[1,4] * mpc_X_Trajectory[3,4] + aMat_A[1,5] * mpc_X_Trajectory[3,5] + aMat_A[1,6] * mpc_X_Trajectory[3,6] + aMat_A[1,7] * mpc_X_Trajectory[3,7] + aMat_A[1,8] * mpc_X_Trajectory[3,8]) + (bMat_B[1,1] * mpc_U_Trajectory[4,1] + bMat_B[1,2] * mpc_U_Trajectory[4,2] + bMat_B[1,3] * mpc_U_Trajectory[4,3] + bMat_B[1,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,2] := (aMat_A[2,1] * mpc_X_Trajectory[3,1] + aMat_A[2,2] * mpc_X_Trajectory[3,2] + aMat_A[2,3] * mpc_X_Trajectory[3,3] + aMat_A[2,4] * mpc_X_Trajectory[3,4] + aMat_A[2,5] * mpc_X_Trajectory[3,5] + aMat_A[2,6] * mpc_X_Trajectory[3,6] + aMat_A[2,7] * mpc_X_Trajectory[3,7] + aMat_A[2,8] * mpc_X_Trajectory[3,8]) + (bMat_B[2,1] * mpc_U_Trajectory[4,1] + bMat_B[2,2] * mpc_U_Trajectory[4,2] + bMat_B[2,3] * mpc_U_Trajectory[4,3] + bMat_B[2,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,3] := (aMat_A[3,1] * mpc_X_Trajectory[3,1] + aMat_A[3,2] * mpc_X_Trajectory[3,2] + aMat_A[3,3] * mpc_X_Trajectory[3,3] + aMat_A[3,4] * mpc_X_Trajectory[3,4] + aMat_A[3,5] * mpc_X_Trajectory[3,5] + aMat_A[3,6] * mpc_X_Trajectory[3,6] + aMat_A[3,7] * mpc_X_Trajectory[3,7] + aMat_A[3,8] * mpc_X_Trajectory[3,8]) + (bMat_B[3,1] * mpc_U_Trajectory[4,1] + bMat_B[3,2] * mpc_U_Trajectory[4,2] + bMat_B[3,3] * mpc_U_Trajectory[4,3] + bMat_B[3,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,4] := (aMat_A[4,1] * mpc_X_Trajectory[3,1] + aMat_A[4,2] * mpc_X_Trajectory[3,2] + aMat_A[4,3] * mpc_X_Trajectory[3,3] + aMat_A[4,4] * mpc_X_Trajectory[3,4] + aMat_A[4,5] * mpc_X_Trajectory[3,5] + aMat_A[4,6] * mpc_X_Trajectory[3,6] + aMat_A[4,7] * mpc_X_Trajectory[3,7] + aMat_A[4,8] * mpc_X_Trajectory[3,8]) + (bMat_B[4,1] * mpc_U_Trajectory[4,1] + bMat_B[4,2] * mpc_U_Trajectory[4,2] + bMat_B[4,3] * mpc_U_Trajectory[4,3] + bMat_B[4,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,5] := (aMat_A[5,1] * mpc_X_Trajectory[3,1] + aMat_A[5,2] * mpc_X_Trajectory[3,2] + aMat_A[5,3] * mpc_X_Trajectory[3,3] + aMat_A[5,4] * mpc_X_Trajectory[3,4] + aMat_A[5,5] * mpc_X_Trajectory[3,5] + aMat_A[5,6] * mpc_X_Trajectory[3,6] + aMat_A[5,7] * mpc_X_Trajectory[3,7] + aMat_A[5,8] * mpc_X_Trajectory[3,8]) + (bMat_B[5,1] * mpc_U_Trajectory[4,1] + bMat_B[5,2] * mpc_U_Trajectory[4,2] + bMat_B[5,3] * mpc_U_Trajectory[4,3] + bMat_B[5,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,6] := (aMat_A[6,1] * mpc_X_Trajectory[3,1] + aMat_A[6,2] * mpc_X_Trajectory[3,2] + aMat_A[6,3] * mpc_X_Trajectory[3,3] + aMat_A[6,4] * mpc_X_Trajectory[3,4] + aMat_A[6,5] * mpc_X_Trajectory[3,5] + aMat_A[6,6] * mpc_X_Trajectory[3,6] + aMat_A[6,7] * mpc_X_Trajectory[3,7] + aMat_A[6,8] * mpc_X_Trajectory[3,8]) + (bMat_B[6,1] * mpc_U_Trajectory[4,1] + bMat_B[6,2] * mpc_U_Trajectory[4,2] + bMat_B[6,3] * mpc_U_Trajectory[4,3] + bMat_B[6,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,7] := (aMat_A[7,1] * mpc_X_Trajectory[3,1] + aMat_A[7,2] * mpc_X_Trajectory[3,2] + aMat_A[7,3] * mpc_X_Trajectory[3,3] + aMat_A[7,4] * mpc_X_Trajectory[3,4] + aMat_A[7,5] * mpc_X_Trajectory[3,5] + aMat_A[7,6] * mpc_X_Trajectory[3,6] + aMat_A[7,7] * mpc_X_Trajectory[3,7] + aMat_A[7,8] * mpc_X_Trajectory[3,8]) + (bMat_B[7,1] * mpc_U_Trajectory[4,1] + bMat_B[7,2] * mpc_U_Trajectory[4,2] + bMat_B[7,3] * mpc_U_Trajectory[4,3] + bMat_B[7,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,8] := (aMat_A[8,1] * mpc_X_Trajectory[3,1] + aMat_A[8,2] * mpc_X_Trajectory[3,2] + aMat_A[8,3] * mpc_X_Trajectory[3,3] + aMat_A[8,4] * mpc_X_Trajectory[3,4] + aMat_A[8,5] * mpc_X_Trajectory[3,5] + aMat_A[8,6] * mpc_X_Trajectory[3,6] + aMat_A[8,7] * mpc_X_Trajectory[3,7] + aMat_A[8,8] * mpc_X_Trajectory[3,8]) + (bMat_B[8,1] * mpc_U_Trajectory[4,1] + bMat_B[8,2] * mpc_U_Trajectory[4,2] + bMat_B[8,3] * mpc_U_Trajectory[4,3] + bMat_B[8,4] * mpc_U_Trajectory[4,4]);

    (* Stage k=5: State Prediction from Predecessor Stage k=4 *)
    mpc_X_Trajectory[5,1] := (aMat_A[1,1] * mpc_X_Trajectory[4,1] + aMat_A[1,2] * mpc_X_Trajectory[4,2] + aMat_A[1,3] * mpc_X_Trajectory[4,3] + aMat_A[1,4] * mpc_X_Trajectory[4,4] + aMat_A[1,5] * mpc_X_Trajectory[4,5] + aMat_A[1,6] * mpc_X_Trajectory[4,6] + aMat_A[1,7] * mpc_X_Trajectory[4,7] + aMat_A[1,8] * mpc_X_Trajectory[4,8]) + (bMat_B[1,1] * mpc_U_Trajectory[5,1] + bMat_B[1,2] * mpc_U_Trajectory[5,2] + bMat_B[1,3] * mpc_U_Trajectory[5,3] + bMat_B[1,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,2] := (aMat_A[2,1] * mpc_X_Trajectory[4,1] + aMat_A[2,2] * mpc_X_Trajectory[4,2] + aMat_A[2,3] * mpc_X_Trajectory[4,3] + aMat_A[2,4] * mpc_X_Trajectory[4,4] + aMat_A[2,5] * mpc_X_Trajectory[4,5] + aMat_A[2,6] * mpc_X_Trajectory[4,6] + aMat_A[2,7] * mpc_X_Trajectory[4,7] + aMat_A[2,8] * mpc_X_Trajectory[4,8]) + (bMat_B[2,1] * mpc_U_Trajectory[5,1] + bMat_B[2,2] * mpc_U_Trajectory[5,2] + bMat_B[2,3] * mpc_U_Trajectory[5,3] + bMat_B[2,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,3] := (aMat_A[3,1] * mpc_X_Trajectory[4,1] + aMat_A[3,2] * mpc_X_Trajectory[4,2] + aMat_A[3,3] * mpc_X_Trajectory[4,3] + aMat_A[3,4] * mpc_X_Trajectory[4,4] + aMat_A[3,5] * mpc_X_Trajectory[4,5] + aMat_A[3,6] * mpc_X_Trajectory[4,6] + aMat_A[3,7] * mpc_X_Trajectory[4,7] + aMat_A[3,8] * mpc_X_Trajectory[4,8]) + (bMat_B[3,1] * mpc_U_Trajectory[5,1] + bMat_B[3,2] * mpc_U_Trajectory[5,2] + bMat_B[3,3] * mpc_U_Trajectory[5,3] + bMat_B[3,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,4] := (aMat_A[4,1] * mpc_X_Trajectory[4,1] + aMat_A[4,2] * mpc_X_Trajectory[4,2] + aMat_A[4,3] * mpc_X_Trajectory[4,3] + aMat_A[4,4] * mpc_X_Trajectory[4,4] + aMat_A[4,5] * mpc_X_Trajectory[4,5] + aMat_A[4,6] * mpc_X_Trajectory[4,6] + aMat_A[4,7] * mpc_X_Trajectory[4,7] + aMat_A[4,8] * mpc_X_Trajectory[4,8]) + (bMat_B[4,1] * mpc_U_Trajectory[5,1] + bMat_B[4,2] * mpc_U_Trajectory[5,2] + bMat_B[4,3] * mpc_U_Trajectory[5,3] + bMat_B[4,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,5] := (aMat_A[5,1] * mpc_X_Trajectory[4,1] + aMat_A[5,2] * mpc_X_Trajectory[4,2] + aMat_A[5,3] * mpc_X_Trajectory[4,3] + aMat_A[5,4] * mpc_X_Trajectory[4,4] + aMat_A[5,5] * mpc_X_Trajectory[4,5] + aMat_A[5,6] * mpc_X_Trajectory[4,6] + aMat_A[5,7] * mpc_X_Trajectory[4,7] + aMat_A[5,8] * mpc_X_Trajectory[4,8]) + (bMat_B[5,1] * mpc_U_Trajectory[5,1] + bMat_B[5,2] * mpc_U_Trajectory[5,2] + bMat_B[5,3] * mpc_U_Trajectory[5,3] + bMat_B[5,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,6] := (aMat_A[6,1] * mpc_X_Trajectory[4,1] + aMat_A[6,2] * mpc_X_Trajectory[4,2] + aMat_A[6,3] * mpc_X_Trajectory[4,3] + aMat_A[6,4] * mpc_X_Trajectory[4,4] + aMat_A[6,5] * mpc_X_Trajectory[4,5] + aMat_A[6,6] * mpc_X_Trajectory[4,6] + aMat_A[6,7] * mpc_X_Trajectory[4,7] + aMat_A[6,8] * mpc_X_Trajectory[4,8]) + (bMat_B[6,1] * mpc_U_Trajectory[5,1] + bMat_B[6,2] * mpc_U_Trajectory[5,2] + bMat_B[6,3] * mpc_U_Trajectory[5,3] + bMat_B[6,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,7] := (aMat_A[7,1] * mpc_X_Trajectory[4,1] + aMat_A[7,2] * mpc_X_Trajectory[4,2] + aMat_A[7,3] * mpc_X_Trajectory[4,3] + aMat_A[7,4] * mpc_X_Trajectory[4,4] + aMat_A[7,5] * mpc_X_Trajectory[4,5] + aMat_A[7,6] * mpc_X_Trajectory[4,6] + aMat_A[7,7] * mpc_X_Trajectory[4,7] + aMat_A[7,8] * mpc_X_Trajectory[4,8]) + (bMat_B[7,1] * mpc_U_Trajectory[5,1] + bMat_B[7,2] * mpc_U_Trajectory[5,2] + bMat_B[7,3] * mpc_U_Trajectory[5,3] + bMat_B[7,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,8] := (aMat_A[8,1] * mpc_X_Trajectory[4,1] + aMat_A[8,2] * mpc_X_Trajectory[4,2] + aMat_A[8,3] * mpc_X_Trajectory[4,3] + aMat_A[8,4] * mpc_X_Trajectory[4,4] + aMat_A[8,5] * mpc_X_Trajectory[4,5] + aMat_A[8,6] * mpc_X_Trajectory[4,6] + aMat_A[8,7] * mpc_X_Trajectory[4,7] + aMat_A[8,8] * mpc_X_Trajectory[4,8]) + (bMat_B[8,1] * mpc_U_Trajectory[5,1] + bMat_B[8,2] * mpc_U_Trajectory[5,2] + bMat_B[8,3] * mpc_U_Trajectory[5,3] + bMat_B[8,4] * mpc_U_Trajectory[5,4]);

    (* Stage k=6: State Prediction from Predecessor Stage k=5 *)
    mpc_X_Trajectory[6,1] := (aMat_A[1,1] * mpc_X_Trajectory[5,1] + aMat_A[1,2] * mpc_X_Trajectory[5,2] + aMat_A[1,3] * mpc_X_Trajectory[5,3] + aMat_A[1,4] * mpc_X_Trajectory[5,4] + aMat_A[1,5] * mpc_X_Trajectory[5,5] + aMat_A[1,6] * mpc_X_Trajectory[5,6] + aMat_A[1,7] * mpc_X_Trajectory[5,7] + aMat_A[1,8] * mpc_X_Trajectory[5,8]) + (bMat_B[1,1] * mpc_U_Trajectory[6,1] + bMat_B[1,2] * mpc_U_Trajectory[6,2] + bMat_B[1,3] * mpc_U_Trajectory[6,3] + bMat_B[1,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,2] := (aMat_A[2,1] * mpc_X_Trajectory[5,1] + aMat_A[2,2] * mpc_X_Trajectory[5,2] + aMat_A[2,3] * mpc_X_Trajectory[5,3] + aMat_A[2,4] * mpc_X_Trajectory[5,4] + aMat_A[2,5] * mpc_X_Trajectory[5,5] + aMat_A[2,6] * mpc_X_Trajectory[5,6] + aMat_A[2,7] * mpc_X_Trajectory[5,7] + aMat_A[2,8] * mpc_X_Trajectory[5,8]) + (bMat_B[2,1] * mpc_U_Trajectory[6,1] + bMat_B[2,2] * mpc_U_Trajectory[6,2] + bMat_B[2,3] * mpc_U_Trajectory[6,3] + bMat_B[2,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,3] := (aMat_A[3,1] * mpc_X_Trajectory[5,1] + aMat_A[3,2] * mpc_X_Trajectory[5,2] + aMat_A[3,3] * mpc_X_Trajectory[5,3] + aMat_A[3,4] * mpc_X_Trajectory[5,4] + aMat_A[3,5] * mpc_X_Trajectory[5,5] + aMat_A[3,6] * mpc_X_Trajectory[5,6] + aMat_A[3,7] * mpc_X_Trajectory[5,7] + aMat_A[3,8] * mpc_X_Trajectory[5,8]) + (bMat_B[3,1] * mpc_U_Trajectory[6,1] + bMat_B[3,2] * mpc_U_Trajectory[6,2] + bMat_B[3,3] * mpc_U_Trajectory[6,3] + bMat_B[3,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,4] := (aMat_A[4,1] * mpc_X_Trajectory[5,1] + aMat_A[4,2] * mpc_X_Trajectory[5,2] + aMat_A[4,3] * mpc_X_Trajectory[5,3] + aMat_A[4,4] * mpc_X_Trajectory[5,4] + aMat_A[4,5] * mpc_X_Trajectory[5,5] + aMat_A[4,6] * mpc_X_Trajectory[5,6] + aMat_A[4,7] * mpc_X_Trajectory[5,7] + aMat_A[4,8] * mpc_X_Trajectory[5,8]) + (bMat_B[4,1] * mpc_U_Trajectory[6,1] + bMat_B[4,2] * mpc_U_Trajectory[6,2] + bMat_B[4,3] * mpc_U_Trajectory[6,3] + bMat_B[4,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,5] := (aMat_A[5,1] * mpc_X_Trajectory[5,1] + aMat_A[5,2] * mpc_X_Trajectory[5,2] + aMat_A[5,3] * mpc_X_Trajectory[5,3] + aMat_A[5,4] * mpc_X_Trajectory[5,4] + aMat_A[5,5] * mpc_X_Trajectory[5,5] + aMat_A[5,6] * mpc_X_Trajectory[5,6] + aMat_A[5,7] * mpc_X_Trajectory[5,7] + aMat_A[5,8] * mpc_X_Trajectory[5,8]) + (bMat_B[5,1] * mpc_U_Trajectory[6,1] + bMat_B[5,2] * mpc_U_Trajectory[6,2] + bMat_B[5,3] * mpc_U_Trajectory[6,3] + bMat_B[5,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,6] := (aMat_A[6,1] * mpc_X_Trajectory[5,1] + aMat_A[6,2] * mpc_X_Trajectory[5,2] + aMat_A[6,3] * mpc_X_Trajectory[5,3] + aMat_A[6,4] * mpc_X_Trajectory[5,4] + aMat_A[6,5] * mpc_X_Trajectory[5,5] + aMat_A[6,6] * mpc_X_Trajectory[5,6] + aMat_A[6,7] * mpc_X_Trajectory[5,7] + aMat_A[6,8] * mpc_X_Trajectory[5,8]) + (bMat_B[6,1] * mpc_U_Trajectory[6,1] + bMat_B[6,2] * mpc_U_Trajectory[6,2] + bMat_B[6,3] * mpc_U_Trajectory[6,3] + bMat_B[6,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,7] := (aMat_A[7,1] * mpc_X_Trajectory[5,1] + aMat_A[7,2] * mpc_X_Trajectory[5,2] + aMat_A[7,3] * mpc_X_Trajectory[5,3] + aMat_A[7,4] * mpc_X_Trajectory[5,4] + aMat_A[7,5] * mpc_X_Trajectory[5,5] + aMat_A[7,6] * mpc_X_Trajectory[5,6] + aMat_A[7,7] * mpc_X_Trajectory[5,7] + aMat_A[7,8] * mpc_X_Trajectory[5,8]) + (bMat_B[7,1] * mpc_U_Trajectory[6,1] + bMat_B[7,2] * mpc_U_Trajectory[6,2] + bMat_B[7,3] * mpc_U_Trajectory[6,3] + bMat_B[7,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,8] := (aMat_A[8,1] * mpc_X_Trajectory[5,1] + aMat_A[8,2] * mpc_X_Trajectory[5,2] + aMat_A[8,3] * mpc_X_Trajectory[5,3] + aMat_A[8,4] * mpc_X_Trajectory[5,4] + aMat_A[8,5] * mpc_X_Trajectory[5,5] + aMat_A[8,6] * mpc_X_Trajectory[5,6] + aMat_A[8,7] * mpc_X_Trajectory[5,7] + aMat_A[8,8] * mpc_X_Trajectory[5,8]) + (bMat_B[8,1] * mpc_U_Trajectory[6,1] + bMat_B[8,2] * mpc_U_Trajectory[6,2] + bMat_B[8,3] * mpc_U_Trajectory[6,3] + bMat_B[8,4] * mpc_U_Trajectory[6,4]);

    (* Stage k=7: State Prediction from Predecessor Stage k=6 *)
    mpc_X_Trajectory[7,1] := (aMat_A[1,1] * mpc_X_Trajectory[6,1] + aMat_A[1,2] * mpc_X_Trajectory[6,2] + aMat_A[1,3] * mpc_X_Trajectory[6,3] + aMat_A[1,4] * mpc_X_Trajectory[6,4] + aMat_A[1,5] * mpc_X_Trajectory[6,5] + aMat_A[1,6] * mpc_X_Trajectory[6,6] + aMat_A[1,7] * mpc_X_Trajectory[6,7] + aMat_A[1,8] * mpc_X_Trajectory[6,8]) + (bMat_B[1,1] * mpc_U_Trajectory[7,1] + bMat_B[1,2] * mpc_U_Trajectory[7,2] + bMat_B[1,3] * mpc_U_Trajectory[7,3] + bMat_B[1,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,2] := (aMat_A[2,1] * mpc_X_Trajectory[6,1] + aMat_A[2,2] * mpc_X_Trajectory[6,2] + aMat_A[2,3] * mpc_X_Trajectory[6,3] + aMat_A[2,4] * mpc_X_Trajectory[6,4] + aMat_A[2,5] * mpc_X_Trajectory[6,5] + aMat_A[2,6] * mpc_X_Trajectory[6,6] + aMat_A[2,7] * mpc_X_Trajectory[6,7] + aMat_A[2,8] * mpc_X_Trajectory[6,8]) + (bMat_B[2,1] * mpc_U_Trajectory[7,1] + bMat_B[2,2] * mpc_U_Trajectory[7,2] + bMat_B[2,3] * mpc_U_Trajectory[7,3] + bMat_B[2,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,3] := (aMat_A[3,1] * mpc_X_Trajectory[6,1] + aMat_A[3,2] * mpc_X_Trajectory[6,2] + aMat_A[3,3] * mpc_X_Trajectory[6,3] + aMat_A[3,4] * mpc_X_Trajectory[6,4] + aMat_A[3,5] * mpc_X_Trajectory[6,5] + aMat_A[3,6] * mpc_X_Trajectory[6,6] + aMat_A[3,7] * mpc_X_Trajectory[6,7] + aMat_A[3,8] * mpc_X_Trajectory[6,8]) + (bMat_B[3,1] * mpc_U_Trajectory[7,1] + bMat_B[3,2] * mpc_U_Trajectory[7,2] + bMat_B[3,3] * mpc_U_Trajectory[7,3] + bMat_B[3,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,4] := (aMat_A[4,1] * mpc_X_Trajectory[6,1] + aMat_A[4,2] * mpc_X_Trajectory[6,2] + aMat_A[4,3] * mpc_X_Trajectory[6,3] + aMat_A[4,4] * mpc_X_Trajectory[6,4] + aMat_A[4,5] * mpc_X_Trajectory[6,5] + aMat_A[4,6] * mpc_X_Trajectory[6,6] + aMat_A[4,7] * mpc_X_Trajectory[6,7] + aMat_A[4,8] * mpc_X_Trajectory[6,8]) + (bMat_B[4,1] * mpc_U_Trajectory[7,1] + bMat_B[4,2] * mpc_U_Trajectory[7,2] + bMat_B[4,3] * mpc_U_Trajectory[7,3] + bMat_B[4,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,5] := (aMat_A[5,1] * mpc_X_Trajectory[6,1] + aMat_A[5,2] * mpc_X_Trajectory[6,2] + aMat_A[5,3] * mpc_X_Trajectory[6,3] + aMat_A[5,4] * mpc_X_Trajectory[6,4] + aMat_A[5,5] * mpc_X_Trajectory[6,5] + aMat_A[5,6] * mpc_X_Trajectory[6,6] + aMat_A[5,7] * mpc_X_Trajectory[6,7] + aMat_A[5,8] * mpc_X_Trajectory[6,8]) + (bMat_B[5,1] * mpc_U_Trajectory[7,1] + bMat_B[5,2] * mpc_U_Trajectory[7,2] + bMat_B[5,3] * mpc_U_Trajectory[7,3] + bMat_B[5,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,6] := (aMat_A[6,1] * mpc_X_Trajectory[6,1] + aMat_A[6,2] * mpc_X_Trajectory[6,2] + aMat_A[6,3] * mpc_X_Trajectory[6,3] + aMat_A[6,4] * mpc_X_Trajectory[6,4] + aMat_A[6,5] * mpc_X_Trajectory[6,5] + aMat_A[6,6] * mpc_X_Trajectory[6,6] + aMat_A[6,7] * mpc_X_Trajectory[6,7] + aMat_A[6,8] * mpc_X_Trajectory[6,8]) + (bMat_B[6,1] * mpc_U_Trajectory[7,1] + bMat_B[6,2] * mpc_U_Trajectory[7,2] + bMat_B[6,3] * mpc_U_Trajectory[7,3] + bMat_B[6,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,7] := (aMat_A[7,1] * mpc_X_Trajectory[6,1] + aMat_A[7,2] * mpc_X_Trajectory[6,2] + aMat_A[7,3] * mpc_X_Trajectory[6,3] + aMat_A[7,4] * mpc_X_Trajectory[6,4] + aMat_A[7,5] * mpc_X_Trajectory[6,5] + aMat_A[7,6] * mpc_X_Trajectory[6,6] + aMat_A[7,7] * mpc_X_Trajectory[6,7] + aMat_A[7,8] * mpc_X_Trajectory[6,8]) + (bMat_B[7,1] * mpc_U_Trajectory[7,1] + bMat_B[7,2] * mpc_U_Trajectory[7,2] + bMat_B[7,3] * mpc_U_Trajectory[7,3] + bMat_B[7,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,8] := (aMat_A[8,1] * mpc_X_Trajectory[6,1] + aMat_A[8,2] * mpc_X_Trajectory[6,2] + aMat_A[8,3] * mpc_X_Trajectory[6,3] + aMat_A[8,4] * mpc_X_Trajectory[6,4] + aMat_A[8,5] * mpc_X_Trajectory[6,5] + aMat_A[8,6] * mpc_X_Trajectory[6,6] + aMat_A[8,7] * mpc_X_Trajectory[6,7] + aMat_A[8,8] * mpc_X_Trajectory[6,8]) + (bMat_B[8,1] * mpc_U_Trajectory[7,1] + bMat_B[8,2] * mpc_U_Trajectory[7,2] + bMat_B[8,3] * mpc_U_Trajectory[7,3] + bMat_B[8,4] * mpc_U_Trajectory[7,4]);

    (* Stage k=8: State Prediction from Predecessor Stage k=7 *)
    mpc_X_Trajectory[8,1] := (aMat_A[1,1] * mpc_X_Trajectory[7,1] + aMat_A[1,2] * mpc_X_Trajectory[7,2] + aMat_A[1,3] * mpc_X_Trajectory[7,3] + aMat_A[1,4] * mpc_X_Trajectory[7,4] + aMat_A[1,5] * mpc_X_Trajectory[7,5] + aMat_A[1,6] * mpc_X_Trajectory[7,6] + aMat_A[1,7] * mpc_X_Trajectory[7,7] + aMat_A[1,8] * mpc_X_Trajectory[7,8]) + (bMat_B[1,1] * mpc_U_Trajectory[8,1] + bMat_B[1,2] * mpc_U_Trajectory[8,2] + bMat_B[1,3] * mpc_U_Trajectory[8,3] + bMat_B[1,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,2] := (aMat_A[2,1] * mpc_X_Trajectory[7,1] + aMat_A[2,2] * mpc_X_Trajectory[7,2] + aMat_A[2,3] * mpc_X_Trajectory[7,3] + aMat_A[2,4] * mpc_X_Trajectory[7,4] + aMat_A[2,5] * mpc_X_Trajectory[7,5] + aMat_A[2,6] * mpc_X_Trajectory[7,6] + aMat_A[2,7] * mpc_X_Trajectory[7,7] + aMat_A[2,8] * mpc_X_Trajectory[7,8]) + (bMat_B[2,1] * mpc_U_Trajectory[8,1] + bMat_B[2,2] * mpc_U_Trajectory[8,2] + bMat_B[2,3] * mpc_U_Trajectory[8,3] + bMat_B[2,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,3] := (aMat_A[3,1] * mpc_X_Trajectory[7,1] + aMat_A[3,2] * mpc_X_Trajectory[7,2] + aMat_A[3,3] * mpc_X_Trajectory[7,3] + aMat_A[3,4] * mpc_X_Trajectory[7,4] + aMat_A[3,5] * mpc_X_Trajectory[7,5] + aMat_A[3,6] * mpc_X_Trajectory[7,6] + aMat_A[3,7] * mpc_X_Trajectory[7,7] + aMat_A[3,8] * mpc_X_Trajectory[7,8]) + (bMat_B[3,1] * mpc_U_Trajectory[8,1] + bMat_B[3,2] * mpc_U_Trajectory[8,2] + bMat_B[3,3] * mpc_U_Trajectory[8,3] + bMat_B[3,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,4] := (aMat_A[4,1] * mpc_X_Trajectory[7,1] + aMat_A[4,2] * mpc_X_Trajectory[7,2] + aMat_A[4,3] * mpc_X_Trajectory[7,3] + aMat_A[4,4] * mpc_X_Trajectory[7,4] + aMat_A[4,5] * mpc_X_Trajectory[7,5] + aMat_A[4,6] * mpc_X_Trajectory[7,6] + aMat_A[4,7] * mpc_X_Trajectory[7,7] + aMat_A[4,8] * mpc_X_Trajectory[7,8]) + (bMat_B[4,1] * mpc_U_Trajectory[8,1] + bMat_B[4,2] * mpc_U_Trajectory[8,2] + bMat_B[4,3] * mpc_U_Trajectory[8,3] + bMat_B[4,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,5] := (aMat_A[5,1] * mpc_X_Trajectory[7,1] + aMat_A[5,2] * mpc_X_Trajectory[7,2] + aMat_A[5,3] * mpc_X_Trajectory[7,3] + aMat_A[5,4] * mpc_X_Trajectory[7,4] + aMat_A[5,5] * mpc_X_Trajectory[7,5] + aMat_A[5,6] * mpc_X_Trajectory[7,6] + aMat_A[5,7] * mpc_X_Trajectory[7,7] + aMat_A[5,8] * mpc_X_Trajectory[7,8]) + (bMat_B[5,1] * mpc_U_Trajectory[8,1] + bMat_B[5,2] * mpc_U_Trajectory[8,2] + bMat_B[5,3] * mpc_U_Trajectory[8,3] + bMat_B[5,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,6] := (aMat_A[6,1] * mpc_X_Trajectory[7,1] + aMat_A[6,2] * mpc_X_Trajectory[7,2] + aMat_A[6,3] * mpc_X_Trajectory[7,3] + aMat_A[6,4] * mpc_X_Trajectory[7,4] + aMat_A[6,5] * mpc_X_Trajectory[7,5] + aMat_A[6,6] * mpc_X_Trajectory[7,6] + aMat_A[6,7] * mpc_X_Trajectory[7,7] + aMat_A[6,8] * mpc_X_Trajectory[7,8]) + (bMat_B[6,1] * mpc_U_Trajectory[8,1] + bMat_B[6,2] * mpc_U_Trajectory[8,2] + bMat_B[6,3] * mpc_U_Trajectory[8,3] + bMat_B[6,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,7] := (aMat_A[7,1] * mpc_X_Trajectory[7,1] + aMat_A[7,2] * mpc_X_Trajectory[7,2] + aMat_A[7,3] * mpc_X_Trajectory[7,3] + aMat_A[7,4] * mpc_X_Trajectory[7,4] + aMat_A[7,5] * mpc_X_Trajectory[7,5] + aMat_A[7,6] * mpc_X_Trajectory[7,6] + aMat_A[7,7] * mpc_X_Trajectory[7,7] + aMat_A[7,8] * mpc_X_Trajectory[7,8]) + (bMat_B[7,1] * mpc_U_Trajectory[8,1] + bMat_B[7,2] * mpc_U_Trajectory[8,2] + bMat_B[7,3] * mpc_U_Trajectory[8,3] + bMat_B[7,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,8] := (aMat_A[8,1] * mpc_X_Trajectory[7,1] + aMat_A[8,2] * mpc_X_Trajectory[7,2] + aMat_A[8,3] * mpc_X_Trajectory[7,3] + aMat_A[8,4] * mpc_X_Trajectory[7,4] + aMat_A[8,5] * mpc_X_Trajectory[7,5] + aMat_A[8,6] * mpc_X_Trajectory[7,6] + aMat_A[8,7] * mpc_X_Trajectory[7,7] + aMat_A[8,8] * mpc_X_Trajectory[7,8]) + (bMat_B[8,1] * mpc_U_Trajectory[8,1] + bMat_B[8,2] * mpc_U_Trajectory[8,2] + bMat_B[8,3] * mpc_U_Trajectory[8,3] + bMat_B[8,4] * mpc_U_Trajectory[8,4]);

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 1 OF 2: BACKWARD ADJOINT RECURSION & COST GRADIENTS (k=8 DOWNTO 1)              *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Gradient Evaluation for Stage k=8 Control Inputs *)
    mpc_Grad_Cost[8,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]);
    mpc_Grad_Cost[8,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]);
    mpc_Grad_Cost[8,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]);
    mpc_Grad_Cost[8,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]);

    (* Gradient Evaluation for Stage k=7 Control Inputs *)
    mpc_Grad_Cost[7,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]);
    mpc_Grad_Cost[7,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]);
    mpc_Grad_Cost[7,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]);
    mpc_Grad_Cost[7,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]);

    (* Gradient Evaluation for Stage k=6 Control Inputs *)
    mpc_Grad_Cost[6,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]);
    mpc_Grad_Cost[6,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]);
    mpc_Grad_Cost[6,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]);
    mpc_Grad_Cost[6,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]);

    (* Gradient Evaluation for Stage k=5 Control Inputs *)
    mpc_Grad_Cost[5,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]);
    mpc_Grad_Cost[5,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]);
    mpc_Grad_Cost[5,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]);
    mpc_Grad_Cost[5,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]);

    (* Gradient Evaluation for Stage k=4 Control Inputs *)
    mpc_Grad_Cost[4,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]);
    mpc_Grad_Cost[4,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]);
    mpc_Grad_Cost[4,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]);
    mpc_Grad_Cost[4,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]);

    (* Gradient Evaluation for Stage k=3 Control Inputs *)
    mpc_Grad_Cost[3,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]);
    mpc_Grad_Cost[3,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]);
    mpc_Grad_Cost[3,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]);
    mpc_Grad_Cost[3,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]);

    (* Gradient Evaluation for Stage k=2 Control Inputs *)
    mpc_Grad_Cost[2,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]);
    mpc_Grad_Cost[2,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]);
    mpc_Grad_Cost[2,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]);
    mpc_Grad_Cost[2,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]);

    (* Gradient Evaluation for Stage k=1 Control Inputs *)
    mpc_Grad_Cost[1,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[1,1] - mpc_U_Trajectory[1,1]);
    mpc_Grad_Cost[1,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[1,2] - mpc_U_Trajectory[1,2]);
    mpc_Grad_Cost[1,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[1,3] - mpc_U_Trajectory[1,3]);
    mpc_Grad_Cost[1,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[1,4] - mpc_U_Trajectory[1,4]);

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 1 OF 2: PROJECTED GRADIENT DESCENT UPDATE WITH BOX & SLEW BOUNDS                 *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Update Input 1 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,1] := mpc_U_Trajectory[1,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,1]);
    IF mpc_U_Trajectory[1,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[1,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[1,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[1,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,2] := mpc_U_Trajectory[1,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,2]);
    IF mpc_U_Trajectory[1,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[1,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[1,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[1,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,3] := mpc_U_Trajectory[1,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,3]);
    IF mpc_U_Trajectory[1,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[1,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[1,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[1,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,4] := mpc_U_Trajectory[1,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,4]);
    IF mpc_U_Trajectory[1,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[1,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[1,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[1,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,1] := mpc_U_Trajectory[2,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,1]);
    IF (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_Trajectory[1,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_Trajectory[1,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[2,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[2,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,2] := mpc_U_Trajectory[2,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,2]);
    IF (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_Trajectory[1,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_Trajectory[1,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[2,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[2,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,3] := mpc_U_Trajectory[2,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,3]);
    IF (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_Trajectory[1,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_Trajectory[1,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[2,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[2,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,4] := mpc_U_Trajectory[2,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,4]);
    IF (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_Trajectory[1,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_Trajectory[1,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[2,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[2,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,1] := mpc_U_Trajectory[3,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,1]);
    IF (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_Trajectory[2,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_Trajectory[2,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[3,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[3,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,2] := mpc_U_Trajectory[3,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,2]);
    IF (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_Trajectory[2,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_Trajectory[2,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[3,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[3,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,3] := mpc_U_Trajectory[3,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,3]);
    IF (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_Trajectory[2,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_Trajectory[2,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[3,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[3,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,4] := mpc_U_Trajectory[3,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,4]);
    IF (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_Trajectory[2,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_Trajectory[2,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[3,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[3,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,1] := mpc_U_Trajectory[4,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,1]);
    IF (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_Trajectory[3,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_Trajectory[3,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[4,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[4,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,2] := mpc_U_Trajectory[4,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,2]);
    IF (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_Trajectory[3,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_Trajectory[3,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[4,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[4,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,3] := mpc_U_Trajectory[4,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,3]);
    IF (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_Trajectory[3,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_Trajectory[3,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[4,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[4,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,4] := mpc_U_Trajectory[4,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,4]);
    IF (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_Trajectory[3,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_Trajectory[3,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[4,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[4,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,1] := mpc_U_Trajectory[5,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,1]);
    IF (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_Trajectory[4,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_Trajectory[4,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[5,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[5,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,2] := mpc_U_Trajectory[5,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,2]);
    IF (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_Trajectory[4,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_Trajectory[4,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[5,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[5,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,3] := mpc_U_Trajectory[5,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,3]);
    IF (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_Trajectory[4,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_Trajectory[4,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[5,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[5,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,4] := mpc_U_Trajectory[5,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,4]);
    IF (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_Trajectory[4,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_Trajectory[4,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[5,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[5,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,1] := mpc_U_Trajectory[6,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,1]);
    IF (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_Trajectory[5,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_Trajectory[5,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[6,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[6,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,2] := mpc_U_Trajectory[6,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,2]);
    IF (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_Trajectory[5,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_Trajectory[5,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[6,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[6,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,3] := mpc_U_Trajectory[6,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,3]);
    IF (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_Trajectory[5,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_Trajectory[5,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[6,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[6,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,4] := mpc_U_Trajectory[6,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,4]);
    IF (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_Trajectory[5,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_Trajectory[5,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[6,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[6,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,1] := mpc_U_Trajectory[7,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,1]);
    IF (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_Trajectory[6,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_Trajectory[6,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[7,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[7,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,2] := mpc_U_Trajectory[7,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,2]);
    IF (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_Trajectory[6,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_Trajectory[6,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[7,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[7,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,3] := mpc_U_Trajectory[7,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,3]);
    IF (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_Trajectory[6,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_Trajectory[6,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[7,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[7,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,4] := mpc_U_Trajectory[7,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,4]);
    IF (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_Trajectory[6,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_Trajectory[6,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[7,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[7,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,1] := mpc_U_Trajectory[8,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,1]);
    IF (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_Trajectory[7,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_Trajectory[7,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[8,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[8,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,2] := mpc_U_Trajectory[8,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,2]);
    IF (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_Trajectory[7,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_Trajectory[7,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[8,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[8,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,3] := mpc_U_Trajectory[8,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,3]);
    IF (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_Trajectory[7,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_Trajectory[7,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[8,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[8,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,4] := mpc_U_Trajectory[8,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,4]);
    IF (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_Trajectory[7,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_Trajectory[7,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[8,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[8,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_MaxBox[4];
    END_IF;

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 2 OF 2: FORWARD TRAJECTORY PREDICTION (k=1 TO 8)                                *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Stage k=1: State Prediction from Current Observed State x_hat *)
    mpc_X_Trajectory[1,1] := (aMat_A[1,1] * x_hat[1] + aMat_A[1,2] * x_hat[2] + aMat_A[1,3] * x_hat[3] + aMat_A[1,4] * x_hat[4] + aMat_A[1,5] * x_hat[5] + aMat_A[1,6] * x_hat[6] + aMat_A[1,7] * x_hat[7] + aMat_A[1,8] * x_hat[8]) + (bMat_B[1,1] * mpc_U_Trajectory[1,1] + bMat_B[1,2] * mpc_U_Trajectory[1,2] + bMat_B[1,3] * mpc_U_Trajectory[1,3] + bMat_B[1,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,2] := (aMat_A[2,1] * x_hat[1] + aMat_A[2,2] * x_hat[2] + aMat_A[2,3] * x_hat[3] + aMat_A[2,4] * x_hat[4] + aMat_A[2,5] * x_hat[5] + aMat_A[2,6] * x_hat[6] + aMat_A[2,7] * x_hat[7] + aMat_A[2,8] * x_hat[8]) + (bMat_B[2,1] * mpc_U_Trajectory[1,1] + bMat_B[2,2] * mpc_U_Trajectory[1,2] + bMat_B[2,3] * mpc_U_Trajectory[1,3] + bMat_B[2,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,3] := (aMat_A[3,1] * x_hat[1] + aMat_A[3,2] * x_hat[2] + aMat_A[3,3] * x_hat[3] + aMat_A[3,4] * x_hat[4] + aMat_A[3,5] * x_hat[5] + aMat_A[3,6] * x_hat[6] + aMat_A[3,7] * x_hat[7] + aMat_A[3,8] * x_hat[8]) + (bMat_B[3,1] * mpc_U_Trajectory[1,1] + bMat_B[3,2] * mpc_U_Trajectory[1,2] + bMat_B[3,3] * mpc_U_Trajectory[1,3] + bMat_B[3,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,4] := (aMat_A[4,1] * x_hat[1] + aMat_A[4,2] * x_hat[2] + aMat_A[4,3] * x_hat[3] + aMat_A[4,4] * x_hat[4] + aMat_A[4,5] * x_hat[5] + aMat_A[4,6] * x_hat[6] + aMat_A[4,7] * x_hat[7] + aMat_A[4,8] * x_hat[8]) + (bMat_B[4,1] * mpc_U_Trajectory[1,1] + bMat_B[4,2] * mpc_U_Trajectory[1,2] + bMat_B[4,3] * mpc_U_Trajectory[1,3] + bMat_B[4,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,5] := (aMat_A[5,1] * x_hat[1] + aMat_A[5,2] * x_hat[2] + aMat_A[5,3] * x_hat[3] + aMat_A[5,4] * x_hat[4] + aMat_A[5,5] * x_hat[5] + aMat_A[5,6] * x_hat[6] + aMat_A[5,7] * x_hat[7] + aMat_A[5,8] * x_hat[8]) + (bMat_B[5,1] * mpc_U_Trajectory[1,1] + bMat_B[5,2] * mpc_U_Trajectory[1,2] + bMat_B[5,3] * mpc_U_Trajectory[1,3] + bMat_B[5,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,6] := (aMat_A[6,1] * x_hat[1] + aMat_A[6,2] * x_hat[2] + aMat_A[6,3] * x_hat[3] + aMat_A[6,4] * x_hat[4] + aMat_A[6,5] * x_hat[5] + aMat_A[6,6] * x_hat[6] + aMat_A[6,7] * x_hat[7] + aMat_A[6,8] * x_hat[8]) + (bMat_B[6,1] * mpc_U_Trajectory[1,1] + bMat_B[6,2] * mpc_U_Trajectory[1,2] + bMat_B[6,3] * mpc_U_Trajectory[1,3] + bMat_B[6,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,7] := (aMat_A[7,1] * x_hat[1] + aMat_A[7,2] * x_hat[2] + aMat_A[7,3] * x_hat[3] + aMat_A[7,4] * x_hat[4] + aMat_A[7,5] * x_hat[5] + aMat_A[7,6] * x_hat[6] + aMat_A[7,7] * x_hat[7] + aMat_A[7,8] * x_hat[8]) + (bMat_B[7,1] * mpc_U_Trajectory[1,1] + bMat_B[7,2] * mpc_U_Trajectory[1,2] + bMat_B[7,3] * mpc_U_Trajectory[1,3] + bMat_B[7,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,8] := (aMat_A[8,1] * x_hat[1] + aMat_A[8,2] * x_hat[2] + aMat_A[8,3] * x_hat[3] + aMat_A[8,4] * x_hat[4] + aMat_A[8,5] * x_hat[5] + aMat_A[8,6] * x_hat[6] + aMat_A[8,7] * x_hat[7] + aMat_A[8,8] * x_hat[8]) + (bMat_B[8,1] * mpc_U_Trajectory[1,1] + bMat_B[8,2] * mpc_U_Trajectory[1,2] + bMat_B[8,3] * mpc_U_Trajectory[1,3] + bMat_B[8,4] * mpc_U_Trajectory[1,4]);

    (* Stage k=2: State Prediction from Predecessor Stage k=1 *)
    mpc_X_Trajectory[2,1] := (aMat_A[1,1] * mpc_X_Trajectory[1,1] + aMat_A[1,2] * mpc_X_Trajectory[1,2] + aMat_A[1,3] * mpc_X_Trajectory[1,3] + aMat_A[1,4] * mpc_X_Trajectory[1,4] + aMat_A[1,5] * mpc_X_Trajectory[1,5] + aMat_A[1,6] * mpc_X_Trajectory[1,6] + aMat_A[1,7] * mpc_X_Trajectory[1,7] + aMat_A[1,8] * mpc_X_Trajectory[1,8]) + (bMat_B[1,1] * mpc_U_Trajectory[2,1] + bMat_B[1,2] * mpc_U_Trajectory[2,2] + bMat_B[1,3] * mpc_U_Trajectory[2,3] + bMat_B[1,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,2] := (aMat_A[2,1] * mpc_X_Trajectory[1,1] + aMat_A[2,2] * mpc_X_Trajectory[1,2] + aMat_A[2,3] * mpc_X_Trajectory[1,3] + aMat_A[2,4] * mpc_X_Trajectory[1,4] + aMat_A[2,5] * mpc_X_Trajectory[1,5] + aMat_A[2,6] * mpc_X_Trajectory[1,6] + aMat_A[2,7] * mpc_X_Trajectory[1,7] + aMat_A[2,8] * mpc_X_Trajectory[1,8]) + (bMat_B[2,1] * mpc_U_Trajectory[2,1] + bMat_B[2,2] * mpc_U_Trajectory[2,2] + bMat_B[2,3] * mpc_U_Trajectory[2,3] + bMat_B[2,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,3] := (aMat_A[3,1] * mpc_X_Trajectory[1,1] + aMat_A[3,2] * mpc_X_Trajectory[1,2] + aMat_A[3,3] * mpc_X_Trajectory[1,3] + aMat_A[3,4] * mpc_X_Trajectory[1,4] + aMat_A[3,5] * mpc_X_Trajectory[1,5] + aMat_A[3,6] * mpc_X_Trajectory[1,6] + aMat_A[3,7] * mpc_X_Trajectory[1,7] + aMat_A[3,8] * mpc_X_Trajectory[1,8]) + (bMat_B[3,1] * mpc_U_Trajectory[2,1] + bMat_B[3,2] * mpc_U_Trajectory[2,2] + bMat_B[3,3] * mpc_U_Trajectory[2,3] + bMat_B[3,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,4] := (aMat_A[4,1] * mpc_X_Trajectory[1,1] + aMat_A[4,2] * mpc_X_Trajectory[1,2] + aMat_A[4,3] * mpc_X_Trajectory[1,3] + aMat_A[4,4] * mpc_X_Trajectory[1,4] + aMat_A[4,5] * mpc_X_Trajectory[1,5] + aMat_A[4,6] * mpc_X_Trajectory[1,6] + aMat_A[4,7] * mpc_X_Trajectory[1,7] + aMat_A[4,8] * mpc_X_Trajectory[1,8]) + (bMat_B[4,1] * mpc_U_Trajectory[2,1] + bMat_B[4,2] * mpc_U_Trajectory[2,2] + bMat_B[4,3] * mpc_U_Trajectory[2,3] + bMat_B[4,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,5] := (aMat_A[5,1] * mpc_X_Trajectory[1,1] + aMat_A[5,2] * mpc_X_Trajectory[1,2] + aMat_A[5,3] * mpc_X_Trajectory[1,3] + aMat_A[5,4] * mpc_X_Trajectory[1,4] + aMat_A[5,5] * mpc_X_Trajectory[1,5] + aMat_A[5,6] * mpc_X_Trajectory[1,6] + aMat_A[5,7] * mpc_X_Trajectory[1,7] + aMat_A[5,8] * mpc_X_Trajectory[1,8]) + (bMat_B[5,1] * mpc_U_Trajectory[2,1] + bMat_B[5,2] * mpc_U_Trajectory[2,2] + bMat_B[5,3] * mpc_U_Trajectory[2,3] + bMat_B[5,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,6] := (aMat_A[6,1] * mpc_X_Trajectory[1,1] + aMat_A[6,2] * mpc_X_Trajectory[1,2] + aMat_A[6,3] * mpc_X_Trajectory[1,3] + aMat_A[6,4] * mpc_X_Trajectory[1,4] + aMat_A[6,5] * mpc_X_Trajectory[1,5] + aMat_A[6,6] * mpc_X_Trajectory[1,6] + aMat_A[6,7] * mpc_X_Trajectory[1,7] + aMat_A[6,8] * mpc_X_Trajectory[1,8]) + (bMat_B[6,1] * mpc_U_Trajectory[2,1] + bMat_B[6,2] * mpc_U_Trajectory[2,2] + bMat_B[6,3] * mpc_U_Trajectory[2,3] + bMat_B[6,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,7] := (aMat_A[7,1] * mpc_X_Trajectory[1,1] + aMat_A[7,2] * mpc_X_Trajectory[1,2] + aMat_A[7,3] * mpc_X_Trajectory[1,3] + aMat_A[7,4] * mpc_X_Trajectory[1,4] + aMat_A[7,5] * mpc_X_Trajectory[1,5] + aMat_A[7,6] * mpc_X_Trajectory[1,6] + aMat_A[7,7] * mpc_X_Trajectory[1,7] + aMat_A[7,8] * mpc_X_Trajectory[1,8]) + (bMat_B[7,1] * mpc_U_Trajectory[2,1] + bMat_B[7,2] * mpc_U_Trajectory[2,2] + bMat_B[7,3] * mpc_U_Trajectory[2,3] + bMat_B[7,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,8] := (aMat_A[8,1] * mpc_X_Trajectory[1,1] + aMat_A[8,2] * mpc_X_Trajectory[1,2] + aMat_A[8,3] * mpc_X_Trajectory[1,3] + aMat_A[8,4] * mpc_X_Trajectory[1,4] + aMat_A[8,5] * mpc_X_Trajectory[1,5] + aMat_A[8,6] * mpc_X_Trajectory[1,6] + aMat_A[8,7] * mpc_X_Trajectory[1,7] + aMat_A[8,8] * mpc_X_Trajectory[1,8]) + (bMat_B[8,1] * mpc_U_Trajectory[2,1] + bMat_B[8,2] * mpc_U_Trajectory[2,2] + bMat_B[8,3] * mpc_U_Trajectory[2,3] + bMat_B[8,4] * mpc_U_Trajectory[2,4]);

    (* Stage k=3: State Prediction from Predecessor Stage k=2 *)
    mpc_X_Trajectory[3,1] := (aMat_A[1,1] * mpc_X_Trajectory[2,1] + aMat_A[1,2] * mpc_X_Trajectory[2,2] + aMat_A[1,3] * mpc_X_Trajectory[2,3] + aMat_A[1,4] * mpc_X_Trajectory[2,4] + aMat_A[1,5] * mpc_X_Trajectory[2,5] + aMat_A[1,6] * mpc_X_Trajectory[2,6] + aMat_A[1,7] * mpc_X_Trajectory[2,7] + aMat_A[1,8] * mpc_X_Trajectory[2,8]) + (bMat_B[1,1] * mpc_U_Trajectory[3,1] + bMat_B[1,2] * mpc_U_Trajectory[3,2] + bMat_B[1,3] * mpc_U_Trajectory[3,3] + bMat_B[1,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,2] := (aMat_A[2,1] * mpc_X_Trajectory[2,1] + aMat_A[2,2] * mpc_X_Trajectory[2,2] + aMat_A[2,3] * mpc_X_Trajectory[2,3] + aMat_A[2,4] * mpc_X_Trajectory[2,4] + aMat_A[2,5] * mpc_X_Trajectory[2,5] + aMat_A[2,6] * mpc_X_Trajectory[2,6] + aMat_A[2,7] * mpc_X_Trajectory[2,7] + aMat_A[2,8] * mpc_X_Trajectory[2,8]) + (bMat_B[2,1] * mpc_U_Trajectory[3,1] + bMat_B[2,2] * mpc_U_Trajectory[3,2] + bMat_B[2,3] * mpc_U_Trajectory[3,3] + bMat_B[2,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,3] := (aMat_A[3,1] * mpc_X_Trajectory[2,1] + aMat_A[3,2] * mpc_X_Trajectory[2,2] + aMat_A[3,3] * mpc_X_Trajectory[2,3] + aMat_A[3,4] * mpc_X_Trajectory[2,4] + aMat_A[3,5] * mpc_X_Trajectory[2,5] + aMat_A[3,6] * mpc_X_Trajectory[2,6] + aMat_A[3,7] * mpc_X_Trajectory[2,7] + aMat_A[3,8] * mpc_X_Trajectory[2,8]) + (bMat_B[3,1] * mpc_U_Trajectory[3,1] + bMat_B[3,2] * mpc_U_Trajectory[3,2] + bMat_B[3,3] * mpc_U_Trajectory[3,3] + bMat_B[3,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,4] := (aMat_A[4,1] * mpc_X_Trajectory[2,1] + aMat_A[4,2] * mpc_X_Trajectory[2,2] + aMat_A[4,3] * mpc_X_Trajectory[2,3] + aMat_A[4,4] * mpc_X_Trajectory[2,4] + aMat_A[4,5] * mpc_X_Trajectory[2,5] + aMat_A[4,6] * mpc_X_Trajectory[2,6] + aMat_A[4,7] * mpc_X_Trajectory[2,7] + aMat_A[4,8] * mpc_X_Trajectory[2,8]) + (bMat_B[4,1] * mpc_U_Trajectory[3,1] + bMat_B[4,2] * mpc_U_Trajectory[3,2] + bMat_B[4,3] * mpc_U_Trajectory[3,3] + bMat_B[4,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,5] := (aMat_A[5,1] * mpc_X_Trajectory[2,1] + aMat_A[5,2] * mpc_X_Trajectory[2,2] + aMat_A[5,3] * mpc_X_Trajectory[2,3] + aMat_A[5,4] * mpc_X_Trajectory[2,4] + aMat_A[5,5] * mpc_X_Trajectory[2,5] + aMat_A[5,6] * mpc_X_Trajectory[2,6] + aMat_A[5,7] * mpc_X_Trajectory[2,7] + aMat_A[5,8] * mpc_X_Trajectory[2,8]) + (bMat_B[5,1] * mpc_U_Trajectory[3,1] + bMat_B[5,2] * mpc_U_Trajectory[3,2] + bMat_B[5,3] * mpc_U_Trajectory[3,3] + bMat_B[5,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,6] := (aMat_A[6,1] * mpc_X_Trajectory[2,1] + aMat_A[6,2] * mpc_X_Trajectory[2,2] + aMat_A[6,3] * mpc_X_Trajectory[2,3] + aMat_A[6,4] * mpc_X_Trajectory[2,4] + aMat_A[6,5] * mpc_X_Trajectory[2,5] + aMat_A[6,6] * mpc_X_Trajectory[2,6] + aMat_A[6,7] * mpc_X_Trajectory[2,7] + aMat_A[6,8] * mpc_X_Trajectory[2,8]) + (bMat_B[6,1] * mpc_U_Trajectory[3,1] + bMat_B[6,2] * mpc_U_Trajectory[3,2] + bMat_B[6,3] * mpc_U_Trajectory[3,3] + bMat_B[6,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,7] := (aMat_A[7,1] * mpc_X_Trajectory[2,1] + aMat_A[7,2] * mpc_X_Trajectory[2,2] + aMat_A[7,3] * mpc_X_Trajectory[2,3] + aMat_A[7,4] * mpc_X_Trajectory[2,4] + aMat_A[7,5] * mpc_X_Trajectory[2,5] + aMat_A[7,6] * mpc_X_Trajectory[2,6] + aMat_A[7,7] * mpc_X_Trajectory[2,7] + aMat_A[7,8] * mpc_X_Trajectory[2,8]) + (bMat_B[7,1] * mpc_U_Trajectory[3,1] + bMat_B[7,2] * mpc_U_Trajectory[3,2] + bMat_B[7,3] * mpc_U_Trajectory[3,3] + bMat_B[7,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,8] := (aMat_A[8,1] * mpc_X_Trajectory[2,1] + aMat_A[8,2] * mpc_X_Trajectory[2,2] + aMat_A[8,3] * mpc_X_Trajectory[2,3] + aMat_A[8,4] * mpc_X_Trajectory[2,4] + aMat_A[8,5] * mpc_X_Trajectory[2,5] + aMat_A[8,6] * mpc_X_Trajectory[2,6] + aMat_A[8,7] * mpc_X_Trajectory[2,7] + aMat_A[8,8] * mpc_X_Trajectory[2,8]) + (bMat_B[8,1] * mpc_U_Trajectory[3,1] + bMat_B[8,2] * mpc_U_Trajectory[3,2] + bMat_B[8,3] * mpc_U_Trajectory[3,3] + bMat_B[8,4] * mpc_U_Trajectory[3,4]);

    (* Stage k=4: State Prediction from Predecessor Stage k=3 *)
    mpc_X_Trajectory[4,1] := (aMat_A[1,1] * mpc_X_Trajectory[3,1] + aMat_A[1,2] * mpc_X_Trajectory[3,2] + aMat_A[1,3] * mpc_X_Trajectory[3,3] + aMat_A[1,4] * mpc_X_Trajectory[3,4] + aMat_A[1,5] * mpc_X_Trajectory[3,5] + aMat_A[1,6] * mpc_X_Trajectory[3,6] + aMat_A[1,7] * mpc_X_Trajectory[3,7] + aMat_A[1,8] * mpc_X_Trajectory[3,8]) + (bMat_B[1,1] * mpc_U_Trajectory[4,1] + bMat_B[1,2] * mpc_U_Trajectory[4,2] + bMat_B[1,3] * mpc_U_Trajectory[4,3] + bMat_B[1,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,2] := (aMat_A[2,1] * mpc_X_Trajectory[3,1] + aMat_A[2,2] * mpc_X_Trajectory[3,2] + aMat_A[2,3] * mpc_X_Trajectory[3,3] + aMat_A[2,4] * mpc_X_Trajectory[3,4] + aMat_A[2,5] * mpc_X_Trajectory[3,5] + aMat_A[2,6] * mpc_X_Trajectory[3,6] + aMat_A[2,7] * mpc_X_Trajectory[3,7] + aMat_A[2,8] * mpc_X_Trajectory[3,8]) + (bMat_B[2,1] * mpc_U_Trajectory[4,1] + bMat_B[2,2] * mpc_U_Trajectory[4,2] + bMat_B[2,3] * mpc_U_Trajectory[4,3] + bMat_B[2,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,3] := (aMat_A[3,1] * mpc_X_Trajectory[3,1] + aMat_A[3,2] * mpc_X_Trajectory[3,2] + aMat_A[3,3] * mpc_X_Trajectory[3,3] + aMat_A[3,4] * mpc_X_Trajectory[3,4] + aMat_A[3,5] * mpc_X_Trajectory[3,5] + aMat_A[3,6] * mpc_X_Trajectory[3,6] + aMat_A[3,7] * mpc_X_Trajectory[3,7] + aMat_A[3,8] * mpc_X_Trajectory[3,8]) + (bMat_B[3,1] * mpc_U_Trajectory[4,1] + bMat_B[3,2] * mpc_U_Trajectory[4,2] + bMat_B[3,3] * mpc_U_Trajectory[4,3] + bMat_B[3,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,4] := (aMat_A[4,1] * mpc_X_Trajectory[3,1] + aMat_A[4,2] * mpc_X_Trajectory[3,2] + aMat_A[4,3] * mpc_X_Trajectory[3,3] + aMat_A[4,4] * mpc_X_Trajectory[3,4] + aMat_A[4,5] * mpc_X_Trajectory[3,5] + aMat_A[4,6] * mpc_X_Trajectory[3,6] + aMat_A[4,7] * mpc_X_Trajectory[3,7] + aMat_A[4,8] * mpc_X_Trajectory[3,8]) + (bMat_B[4,1] * mpc_U_Trajectory[4,1] + bMat_B[4,2] * mpc_U_Trajectory[4,2] + bMat_B[4,3] * mpc_U_Trajectory[4,3] + bMat_B[4,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,5] := (aMat_A[5,1] * mpc_X_Trajectory[3,1] + aMat_A[5,2] * mpc_X_Trajectory[3,2] + aMat_A[5,3] * mpc_X_Trajectory[3,3] + aMat_A[5,4] * mpc_X_Trajectory[3,4] + aMat_A[5,5] * mpc_X_Trajectory[3,5] + aMat_A[5,6] * mpc_X_Trajectory[3,6] + aMat_A[5,7] * mpc_X_Trajectory[3,7] + aMat_A[5,8] * mpc_X_Trajectory[3,8]) + (bMat_B[5,1] * mpc_U_Trajectory[4,1] + bMat_B[5,2] * mpc_U_Trajectory[4,2] + bMat_B[5,3] * mpc_U_Trajectory[4,3] + bMat_B[5,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,6] := (aMat_A[6,1] * mpc_X_Trajectory[3,1] + aMat_A[6,2] * mpc_X_Trajectory[3,2] + aMat_A[6,3] * mpc_X_Trajectory[3,3] + aMat_A[6,4] * mpc_X_Trajectory[3,4] + aMat_A[6,5] * mpc_X_Trajectory[3,5] + aMat_A[6,6] * mpc_X_Trajectory[3,6] + aMat_A[6,7] * mpc_X_Trajectory[3,7] + aMat_A[6,8] * mpc_X_Trajectory[3,8]) + (bMat_B[6,1] * mpc_U_Trajectory[4,1] + bMat_B[6,2] * mpc_U_Trajectory[4,2] + bMat_B[6,3] * mpc_U_Trajectory[4,3] + bMat_B[6,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,7] := (aMat_A[7,1] * mpc_X_Trajectory[3,1] + aMat_A[7,2] * mpc_X_Trajectory[3,2] + aMat_A[7,3] * mpc_X_Trajectory[3,3] + aMat_A[7,4] * mpc_X_Trajectory[3,4] + aMat_A[7,5] * mpc_X_Trajectory[3,5] + aMat_A[7,6] * mpc_X_Trajectory[3,6] + aMat_A[7,7] * mpc_X_Trajectory[3,7] + aMat_A[7,8] * mpc_X_Trajectory[3,8]) + (bMat_B[7,1] * mpc_U_Trajectory[4,1] + bMat_B[7,2] * mpc_U_Trajectory[4,2] + bMat_B[7,3] * mpc_U_Trajectory[4,3] + bMat_B[7,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,8] := (aMat_A[8,1] * mpc_X_Trajectory[3,1] + aMat_A[8,2] * mpc_X_Trajectory[3,2] + aMat_A[8,3] * mpc_X_Trajectory[3,3] + aMat_A[8,4] * mpc_X_Trajectory[3,4] + aMat_A[8,5] * mpc_X_Trajectory[3,5] + aMat_A[8,6] * mpc_X_Trajectory[3,6] + aMat_A[8,7] * mpc_X_Trajectory[3,7] + aMat_A[8,8] * mpc_X_Trajectory[3,8]) + (bMat_B[8,1] * mpc_U_Trajectory[4,1] + bMat_B[8,2] * mpc_U_Trajectory[4,2] + bMat_B[8,3] * mpc_U_Trajectory[4,3] + bMat_B[8,4] * mpc_U_Trajectory[4,4]);

    (* Stage k=5: State Prediction from Predecessor Stage k=4 *)
    mpc_X_Trajectory[5,1] := (aMat_A[1,1] * mpc_X_Trajectory[4,1] + aMat_A[1,2] * mpc_X_Trajectory[4,2] + aMat_A[1,3] * mpc_X_Trajectory[4,3] + aMat_A[1,4] * mpc_X_Trajectory[4,4] + aMat_A[1,5] * mpc_X_Trajectory[4,5] + aMat_A[1,6] * mpc_X_Trajectory[4,6] + aMat_A[1,7] * mpc_X_Trajectory[4,7] + aMat_A[1,8] * mpc_X_Trajectory[4,8]) + (bMat_B[1,1] * mpc_U_Trajectory[5,1] + bMat_B[1,2] * mpc_U_Trajectory[5,2] + bMat_B[1,3] * mpc_U_Trajectory[5,3] + bMat_B[1,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,2] := (aMat_A[2,1] * mpc_X_Trajectory[4,1] + aMat_A[2,2] * mpc_X_Trajectory[4,2] + aMat_A[2,3] * mpc_X_Trajectory[4,3] + aMat_A[2,4] * mpc_X_Trajectory[4,4] + aMat_A[2,5] * mpc_X_Trajectory[4,5] + aMat_A[2,6] * mpc_X_Trajectory[4,6] + aMat_A[2,7] * mpc_X_Trajectory[4,7] + aMat_A[2,8] * mpc_X_Trajectory[4,8]) + (bMat_B[2,1] * mpc_U_Trajectory[5,1] + bMat_B[2,2] * mpc_U_Trajectory[5,2] + bMat_B[2,3] * mpc_U_Trajectory[5,3] + bMat_B[2,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,3] := (aMat_A[3,1] * mpc_X_Trajectory[4,1] + aMat_A[3,2] * mpc_X_Trajectory[4,2] + aMat_A[3,3] * mpc_X_Trajectory[4,3] + aMat_A[3,4] * mpc_X_Trajectory[4,4] + aMat_A[3,5] * mpc_X_Trajectory[4,5] + aMat_A[3,6] * mpc_X_Trajectory[4,6] + aMat_A[3,7] * mpc_X_Trajectory[4,7] + aMat_A[3,8] * mpc_X_Trajectory[4,8]) + (bMat_B[3,1] * mpc_U_Trajectory[5,1] + bMat_B[3,2] * mpc_U_Trajectory[5,2] + bMat_B[3,3] * mpc_U_Trajectory[5,3] + bMat_B[3,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,4] := (aMat_A[4,1] * mpc_X_Trajectory[4,1] + aMat_A[4,2] * mpc_X_Trajectory[4,2] + aMat_A[4,3] * mpc_X_Trajectory[4,3] + aMat_A[4,4] * mpc_X_Trajectory[4,4] + aMat_A[4,5] * mpc_X_Trajectory[4,5] + aMat_A[4,6] * mpc_X_Trajectory[4,6] + aMat_A[4,7] * mpc_X_Trajectory[4,7] + aMat_A[4,8] * mpc_X_Trajectory[4,8]) + (bMat_B[4,1] * mpc_U_Trajectory[5,1] + bMat_B[4,2] * mpc_U_Trajectory[5,2] + bMat_B[4,3] * mpc_U_Trajectory[5,3] + bMat_B[4,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,5] := (aMat_A[5,1] * mpc_X_Trajectory[4,1] + aMat_A[5,2] * mpc_X_Trajectory[4,2] + aMat_A[5,3] * mpc_X_Trajectory[4,3] + aMat_A[5,4] * mpc_X_Trajectory[4,4] + aMat_A[5,5] * mpc_X_Trajectory[4,5] + aMat_A[5,6] * mpc_X_Trajectory[4,6] + aMat_A[5,7] * mpc_X_Trajectory[4,7] + aMat_A[5,8] * mpc_X_Trajectory[4,8]) + (bMat_B[5,1] * mpc_U_Trajectory[5,1] + bMat_B[5,2] * mpc_U_Trajectory[5,2] + bMat_B[5,3] * mpc_U_Trajectory[5,3] + bMat_B[5,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,6] := (aMat_A[6,1] * mpc_X_Trajectory[4,1] + aMat_A[6,2] * mpc_X_Trajectory[4,2] + aMat_A[6,3] * mpc_X_Trajectory[4,3] + aMat_A[6,4] * mpc_X_Trajectory[4,4] + aMat_A[6,5] * mpc_X_Trajectory[4,5] + aMat_A[6,6] * mpc_X_Trajectory[4,6] + aMat_A[6,7] * mpc_X_Trajectory[4,7] + aMat_A[6,8] * mpc_X_Trajectory[4,8]) + (bMat_B[6,1] * mpc_U_Trajectory[5,1] + bMat_B[6,2] * mpc_U_Trajectory[5,2] + bMat_B[6,3] * mpc_U_Trajectory[5,3] + bMat_B[6,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,7] := (aMat_A[7,1] * mpc_X_Trajectory[4,1] + aMat_A[7,2] * mpc_X_Trajectory[4,2] + aMat_A[7,3] * mpc_X_Trajectory[4,3] + aMat_A[7,4] * mpc_X_Trajectory[4,4] + aMat_A[7,5] * mpc_X_Trajectory[4,5] + aMat_A[7,6] * mpc_X_Trajectory[4,6] + aMat_A[7,7] * mpc_X_Trajectory[4,7] + aMat_A[7,8] * mpc_X_Trajectory[4,8]) + (bMat_B[7,1] * mpc_U_Trajectory[5,1] + bMat_B[7,2] * mpc_U_Trajectory[5,2] + bMat_B[7,3] * mpc_U_Trajectory[5,3] + bMat_B[7,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,8] := (aMat_A[8,1] * mpc_X_Trajectory[4,1] + aMat_A[8,2] * mpc_X_Trajectory[4,2] + aMat_A[8,3] * mpc_X_Trajectory[4,3] + aMat_A[8,4] * mpc_X_Trajectory[4,4] + aMat_A[8,5] * mpc_X_Trajectory[4,5] + aMat_A[8,6] * mpc_X_Trajectory[4,6] + aMat_A[8,7] * mpc_X_Trajectory[4,7] + aMat_A[8,8] * mpc_X_Trajectory[4,8]) + (bMat_B[8,1] * mpc_U_Trajectory[5,1] + bMat_B[8,2] * mpc_U_Trajectory[5,2] + bMat_B[8,3] * mpc_U_Trajectory[5,3] + bMat_B[8,4] * mpc_U_Trajectory[5,4]);

    (* Stage k=6: State Prediction from Predecessor Stage k=5 *)
    mpc_X_Trajectory[6,1] := (aMat_A[1,1] * mpc_X_Trajectory[5,1] + aMat_A[1,2] * mpc_X_Trajectory[5,2] + aMat_A[1,3] * mpc_X_Trajectory[5,3] + aMat_A[1,4] * mpc_X_Trajectory[5,4] + aMat_A[1,5] * mpc_X_Trajectory[5,5] + aMat_A[1,6] * mpc_X_Trajectory[5,6] + aMat_A[1,7] * mpc_X_Trajectory[5,7] + aMat_A[1,8] * mpc_X_Trajectory[5,8]) + (bMat_B[1,1] * mpc_U_Trajectory[6,1] + bMat_B[1,2] * mpc_U_Trajectory[6,2] + bMat_B[1,3] * mpc_U_Trajectory[6,3] + bMat_B[1,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,2] := (aMat_A[2,1] * mpc_X_Trajectory[5,1] + aMat_A[2,2] * mpc_X_Trajectory[5,2] + aMat_A[2,3] * mpc_X_Trajectory[5,3] + aMat_A[2,4] * mpc_X_Trajectory[5,4] + aMat_A[2,5] * mpc_X_Trajectory[5,5] + aMat_A[2,6] * mpc_X_Trajectory[5,6] + aMat_A[2,7] * mpc_X_Trajectory[5,7] + aMat_A[2,8] * mpc_X_Trajectory[5,8]) + (bMat_B[2,1] * mpc_U_Trajectory[6,1] + bMat_B[2,2] * mpc_U_Trajectory[6,2] + bMat_B[2,3] * mpc_U_Trajectory[6,3] + bMat_B[2,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,3] := (aMat_A[3,1] * mpc_X_Trajectory[5,1] + aMat_A[3,2] * mpc_X_Trajectory[5,2] + aMat_A[3,3] * mpc_X_Trajectory[5,3] + aMat_A[3,4] * mpc_X_Trajectory[5,4] + aMat_A[3,5] * mpc_X_Trajectory[5,5] + aMat_A[3,6] * mpc_X_Trajectory[5,6] + aMat_A[3,7] * mpc_X_Trajectory[5,7] + aMat_A[3,8] * mpc_X_Trajectory[5,8]) + (bMat_B[3,1] * mpc_U_Trajectory[6,1] + bMat_B[3,2] * mpc_U_Trajectory[6,2] + bMat_B[3,3] * mpc_U_Trajectory[6,3] + bMat_B[3,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,4] := (aMat_A[4,1] * mpc_X_Trajectory[5,1] + aMat_A[4,2] * mpc_X_Trajectory[5,2] + aMat_A[4,3] * mpc_X_Trajectory[5,3] + aMat_A[4,4] * mpc_X_Trajectory[5,4] + aMat_A[4,5] * mpc_X_Trajectory[5,5] + aMat_A[4,6] * mpc_X_Trajectory[5,6] + aMat_A[4,7] * mpc_X_Trajectory[5,7] + aMat_A[4,8] * mpc_X_Trajectory[5,8]) + (bMat_B[4,1] * mpc_U_Trajectory[6,1] + bMat_B[4,2] * mpc_U_Trajectory[6,2] + bMat_B[4,3] * mpc_U_Trajectory[6,3] + bMat_B[4,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,5] := (aMat_A[5,1] * mpc_X_Trajectory[5,1] + aMat_A[5,2] * mpc_X_Trajectory[5,2] + aMat_A[5,3] * mpc_X_Trajectory[5,3] + aMat_A[5,4] * mpc_X_Trajectory[5,4] + aMat_A[5,5] * mpc_X_Trajectory[5,5] + aMat_A[5,6] * mpc_X_Trajectory[5,6] + aMat_A[5,7] * mpc_X_Trajectory[5,7] + aMat_A[5,8] * mpc_X_Trajectory[5,8]) + (bMat_B[5,1] * mpc_U_Trajectory[6,1] + bMat_B[5,2] * mpc_U_Trajectory[6,2] + bMat_B[5,3] * mpc_U_Trajectory[6,3] + bMat_B[5,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,6] := (aMat_A[6,1] * mpc_X_Trajectory[5,1] + aMat_A[6,2] * mpc_X_Trajectory[5,2] + aMat_A[6,3] * mpc_X_Trajectory[5,3] + aMat_A[6,4] * mpc_X_Trajectory[5,4] + aMat_A[6,5] * mpc_X_Trajectory[5,5] + aMat_A[6,6] * mpc_X_Trajectory[5,6] + aMat_A[6,7] * mpc_X_Trajectory[5,7] + aMat_A[6,8] * mpc_X_Trajectory[5,8]) + (bMat_B[6,1] * mpc_U_Trajectory[6,1] + bMat_B[6,2] * mpc_U_Trajectory[6,2] + bMat_B[6,3] * mpc_U_Trajectory[6,3] + bMat_B[6,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,7] := (aMat_A[7,1] * mpc_X_Trajectory[5,1] + aMat_A[7,2] * mpc_X_Trajectory[5,2] + aMat_A[7,3] * mpc_X_Trajectory[5,3] + aMat_A[7,4] * mpc_X_Trajectory[5,4] + aMat_A[7,5] * mpc_X_Trajectory[5,5] + aMat_A[7,6] * mpc_X_Trajectory[5,6] + aMat_A[7,7] * mpc_X_Trajectory[5,7] + aMat_A[7,8] * mpc_X_Trajectory[5,8]) + (bMat_B[7,1] * mpc_U_Trajectory[6,1] + bMat_B[7,2] * mpc_U_Trajectory[6,2] + bMat_B[7,3] * mpc_U_Trajectory[6,3] + bMat_B[7,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,8] := (aMat_A[8,1] * mpc_X_Trajectory[5,1] + aMat_A[8,2] * mpc_X_Trajectory[5,2] + aMat_A[8,3] * mpc_X_Trajectory[5,3] + aMat_A[8,4] * mpc_X_Trajectory[5,4] + aMat_A[8,5] * mpc_X_Trajectory[5,5] + aMat_A[8,6] * mpc_X_Trajectory[5,6] + aMat_A[8,7] * mpc_X_Trajectory[5,7] + aMat_A[8,8] * mpc_X_Trajectory[5,8]) + (bMat_B[8,1] * mpc_U_Trajectory[6,1] + bMat_B[8,2] * mpc_U_Trajectory[6,2] + bMat_B[8,3] * mpc_U_Trajectory[6,3] + bMat_B[8,4] * mpc_U_Trajectory[6,4]);

    (* Stage k=7: State Prediction from Predecessor Stage k=6 *)
    mpc_X_Trajectory[7,1] := (aMat_A[1,1] * mpc_X_Trajectory[6,1] + aMat_A[1,2] * mpc_X_Trajectory[6,2] + aMat_A[1,3] * mpc_X_Trajectory[6,3] + aMat_A[1,4] * mpc_X_Trajectory[6,4] + aMat_A[1,5] * mpc_X_Trajectory[6,5] + aMat_A[1,6] * mpc_X_Trajectory[6,6] + aMat_A[1,7] * mpc_X_Trajectory[6,7] + aMat_A[1,8] * mpc_X_Trajectory[6,8]) + (bMat_B[1,1] * mpc_U_Trajectory[7,1] + bMat_B[1,2] * mpc_U_Trajectory[7,2] + bMat_B[1,3] * mpc_U_Trajectory[7,3] + bMat_B[1,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,2] := (aMat_A[2,1] * mpc_X_Trajectory[6,1] + aMat_A[2,2] * mpc_X_Trajectory[6,2] + aMat_A[2,3] * mpc_X_Trajectory[6,3] + aMat_A[2,4] * mpc_X_Trajectory[6,4] + aMat_A[2,5] * mpc_X_Trajectory[6,5] + aMat_A[2,6] * mpc_X_Trajectory[6,6] + aMat_A[2,7] * mpc_X_Trajectory[6,7] + aMat_A[2,8] * mpc_X_Trajectory[6,8]) + (bMat_B[2,1] * mpc_U_Trajectory[7,1] + bMat_B[2,2] * mpc_U_Trajectory[7,2] + bMat_B[2,3] * mpc_U_Trajectory[7,3] + bMat_B[2,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,3] := (aMat_A[3,1] * mpc_X_Trajectory[6,1] + aMat_A[3,2] * mpc_X_Trajectory[6,2] + aMat_A[3,3] * mpc_X_Trajectory[6,3] + aMat_A[3,4] * mpc_X_Trajectory[6,4] + aMat_A[3,5] * mpc_X_Trajectory[6,5] + aMat_A[3,6] * mpc_X_Trajectory[6,6] + aMat_A[3,7] * mpc_X_Trajectory[6,7] + aMat_A[3,8] * mpc_X_Trajectory[6,8]) + (bMat_B[3,1] * mpc_U_Trajectory[7,1] + bMat_B[3,2] * mpc_U_Trajectory[7,2] + bMat_B[3,3] * mpc_U_Trajectory[7,3] + bMat_B[3,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,4] := (aMat_A[4,1] * mpc_X_Trajectory[6,1] + aMat_A[4,2] * mpc_X_Trajectory[6,2] + aMat_A[4,3] * mpc_X_Trajectory[6,3] + aMat_A[4,4] * mpc_X_Trajectory[6,4] + aMat_A[4,5] * mpc_X_Trajectory[6,5] + aMat_A[4,6] * mpc_X_Trajectory[6,6] + aMat_A[4,7] * mpc_X_Trajectory[6,7] + aMat_A[4,8] * mpc_X_Trajectory[6,8]) + (bMat_B[4,1] * mpc_U_Trajectory[7,1] + bMat_B[4,2] * mpc_U_Trajectory[7,2] + bMat_B[4,3] * mpc_U_Trajectory[7,3] + bMat_B[4,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,5] := (aMat_A[5,1] * mpc_X_Trajectory[6,1] + aMat_A[5,2] * mpc_X_Trajectory[6,2] + aMat_A[5,3] * mpc_X_Trajectory[6,3] + aMat_A[5,4] * mpc_X_Trajectory[6,4] + aMat_A[5,5] * mpc_X_Trajectory[6,5] + aMat_A[5,6] * mpc_X_Trajectory[6,6] + aMat_A[5,7] * mpc_X_Trajectory[6,7] + aMat_A[5,8] * mpc_X_Trajectory[6,8]) + (bMat_B[5,1] * mpc_U_Trajectory[7,1] + bMat_B[5,2] * mpc_U_Trajectory[7,2] + bMat_B[5,3] * mpc_U_Trajectory[7,3] + bMat_B[5,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,6] := (aMat_A[6,1] * mpc_X_Trajectory[6,1] + aMat_A[6,2] * mpc_X_Trajectory[6,2] + aMat_A[6,3] * mpc_X_Trajectory[6,3] + aMat_A[6,4] * mpc_X_Trajectory[6,4] + aMat_A[6,5] * mpc_X_Trajectory[6,5] + aMat_A[6,6] * mpc_X_Trajectory[6,6] + aMat_A[6,7] * mpc_X_Trajectory[6,7] + aMat_A[6,8] * mpc_X_Trajectory[6,8]) + (bMat_B[6,1] * mpc_U_Trajectory[7,1] + bMat_B[6,2] * mpc_U_Trajectory[7,2] + bMat_B[6,3] * mpc_U_Trajectory[7,3] + bMat_B[6,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,7] := (aMat_A[7,1] * mpc_X_Trajectory[6,1] + aMat_A[7,2] * mpc_X_Trajectory[6,2] + aMat_A[7,3] * mpc_X_Trajectory[6,3] + aMat_A[7,4] * mpc_X_Trajectory[6,4] + aMat_A[7,5] * mpc_X_Trajectory[6,5] + aMat_A[7,6] * mpc_X_Trajectory[6,6] + aMat_A[7,7] * mpc_X_Trajectory[6,7] + aMat_A[7,8] * mpc_X_Trajectory[6,8]) + (bMat_B[7,1] * mpc_U_Trajectory[7,1] + bMat_B[7,2] * mpc_U_Trajectory[7,2] + bMat_B[7,3] * mpc_U_Trajectory[7,3] + bMat_B[7,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,8] := (aMat_A[8,1] * mpc_X_Trajectory[6,1] + aMat_A[8,2] * mpc_X_Trajectory[6,2] + aMat_A[8,3] * mpc_X_Trajectory[6,3] + aMat_A[8,4] * mpc_X_Trajectory[6,4] + aMat_A[8,5] * mpc_X_Trajectory[6,5] + aMat_A[8,6] * mpc_X_Trajectory[6,6] + aMat_A[8,7] * mpc_X_Trajectory[6,7] + aMat_A[8,8] * mpc_X_Trajectory[6,8]) + (bMat_B[8,1] * mpc_U_Trajectory[7,1] + bMat_B[8,2] * mpc_U_Trajectory[7,2] + bMat_B[8,3] * mpc_U_Trajectory[7,3] + bMat_B[8,4] * mpc_U_Trajectory[7,4]);

    (* Stage k=8: State Prediction from Predecessor Stage k=7 *)
    mpc_X_Trajectory[8,1] := (aMat_A[1,1] * mpc_X_Trajectory[7,1] + aMat_A[1,2] * mpc_X_Trajectory[7,2] + aMat_A[1,3] * mpc_X_Trajectory[7,3] + aMat_A[1,4] * mpc_X_Trajectory[7,4] + aMat_A[1,5] * mpc_X_Trajectory[7,5] + aMat_A[1,6] * mpc_X_Trajectory[7,6] + aMat_A[1,7] * mpc_X_Trajectory[7,7] + aMat_A[1,8] * mpc_X_Trajectory[7,8]) + (bMat_B[1,1] * mpc_U_Trajectory[8,1] + bMat_B[1,2] * mpc_U_Trajectory[8,2] + bMat_B[1,3] * mpc_U_Trajectory[8,3] + bMat_B[1,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,2] := (aMat_A[2,1] * mpc_X_Trajectory[7,1] + aMat_A[2,2] * mpc_X_Trajectory[7,2] + aMat_A[2,3] * mpc_X_Trajectory[7,3] + aMat_A[2,4] * mpc_X_Trajectory[7,4] + aMat_A[2,5] * mpc_X_Trajectory[7,5] + aMat_A[2,6] * mpc_X_Trajectory[7,6] + aMat_A[2,7] * mpc_X_Trajectory[7,7] + aMat_A[2,8] * mpc_X_Trajectory[7,8]) + (bMat_B[2,1] * mpc_U_Trajectory[8,1] + bMat_B[2,2] * mpc_U_Trajectory[8,2] + bMat_B[2,3] * mpc_U_Trajectory[8,3] + bMat_B[2,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,3] := (aMat_A[3,1] * mpc_X_Trajectory[7,1] + aMat_A[3,2] * mpc_X_Trajectory[7,2] + aMat_A[3,3] * mpc_X_Trajectory[7,3] + aMat_A[3,4] * mpc_X_Trajectory[7,4] + aMat_A[3,5] * mpc_X_Trajectory[7,5] + aMat_A[3,6] * mpc_X_Trajectory[7,6] + aMat_A[3,7] * mpc_X_Trajectory[7,7] + aMat_A[3,8] * mpc_X_Trajectory[7,8]) + (bMat_B[3,1] * mpc_U_Trajectory[8,1] + bMat_B[3,2] * mpc_U_Trajectory[8,2] + bMat_B[3,3] * mpc_U_Trajectory[8,3] + bMat_B[3,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,4] := (aMat_A[4,1] * mpc_X_Trajectory[7,1] + aMat_A[4,2] * mpc_X_Trajectory[7,2] + aMat_A[4,3] * mpc_X_Trajectory[7,3] + aMat_A[4,4] * mpc_X_Trajectory[7,4] + aMat_A[4,5] * mpc_X_Trajectory[7,5] + aMat_A[4,6] * mpc_X_Trajectory[7,6] + aMat_A[4,7] * mpc_X_Trajectory[7,7] + aMat_A[4,8] * mpc_X_Trajectory[7,8]) + (bMat_B[4,1] * mpc_U_Trajectory[8,1] + bMat_B[4,2] * mpc_U_Trajectory[8,2] + bMat_B[4,3] * mpc_U_Trajectory[8,3] + bMat_B[4,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,5] := (aMat_A[5,1] * mpc_X_Trajectory[7,1] + aMat_A[5,2] * mpc_X_Trajectory[7,2] + aMat_A[5,3] * mpc_X_Trajectory[7,3] + aMat_A[5,4] * mpc_X_Trajectory[7,4] + aMat_A[5,5] * mpc_X_Trajectory[7,5] + aMat_A[5,6] * mpc_X_Trajectory[7,6] + aMat_A[5,7] * mpc_X_Trajectory[7,7] + aMat_A[5,8] * mpc_X_Trajectory[7,8]) + (bMat_B[5,1] * mpc_U_Trajectory[8,1] + bMat_B[5,2] * mpc_U_Trajectory[8,2] + bMat_B[5,3] * mpc_U_Trajectory[8,3] + bMat_B[5,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,6] := (aMat_A[6,1] * mpc_X_Trajectory[7,1] + aMat_A[6,2] * mpc_X_Trajectory[7,2] + aMat_A[6,3] * mpc_X_Trajectory[7,3] + aMat_A[6,4] * mpc_X_Trajectory[7,4] + aMat_A[6,5] * mpc_X_Trajectory[7,5] + aMat_A[6,6] * mpc_X_Trajectory[7,6] + aMat_A[6,7] * mpc_X_Trajectory[7,7] + aMat_A[6,8] * mpc_X_Trajectory[7,8]) + (bMat_B[6,1] * mpc_U_Trajectory[8,1] + bMat_B[6,2] * mpc_U_Trajectory[8,2] + bMat_B[6,3] * mpc_U_Trajectory[8,3] + bMat_B[6,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,7] := (aMat_A[7,1] * mpc_X_Trajectory[7,1] + aMat_A[7,2] * mpc_X_Trajectory[7,2] + aMat_A[7,3] * mpc_X_Trajectory[7,3] + aMat_A[7,4] * mpc_X_Trajectory[7,4] + aMat_A[7,5] * mpc_X_Trajectory[7,5] + aMat_A[7,6] * mpc_X_Trajectory[7,6] + aMat_A[7,7] * mpc_X_Trajectory[7,7] + aMat_A[7,8] * mpc_X_Trajectory[7,8]) + (bMat_B[7,1] * mpc_U_Trajectory[8,1] + bMat_B[7,2] * mpc_U_Trajectory[8,2] + bMat_B[7,3] * mpc_U_Trajectory[8,3] + bMat_B[7,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,8] := (aMat_A[8,1] * mpc_X_Trajectory[7,1] + aMat_A[8,2] * mpc_X_Trajectory[7,2] + aMat_A[8,3] * mpc_X_Trajectory[7,3] + aMat_A[8,4] * mpc_X_Trajectory[7,4] + aMat_A[8,5] * mpc_X_Trajectory[7,5] + aMat_A[8,6] * mpc_X_Trajectory[7,6] + aMat_A[8,7] * mpc_X_Trajectory[7,7] + aMat_A[8,8] * mpc_X_Trajectory[7,8]) + (bMat_B[8,1] * mpc_U_Trajectory[8,1] + bMat_B[8,2] * mpc_U_Trajectory[8,2] + bMat_B[8,3] * mpc_U_Trajectory[8,3] + bMat_B[8,4] * mpc_U_Trajectory[8,4]);

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 2 OF 2: BACKWARD ADJOINT RECURSION & COST GRADIENTS (k=8 DOWNTO 1)              *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Gradient Evaluation for Stage k=8 Control Inputs *)
    mpc_Grad_Cost[8,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]);
    mpc_Grad_Cost[8,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]);
    mpc_Grad_Cost[8,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]);
    mpc_Grad_Cost[8,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]);

    (* Gradient Evaluation for Stage k=7 Control Inputs *)
    mpc_Grad_Cost[7,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]);
    mpc_Grad_Cost[7,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]);
    mpc_Grad_Cost[7,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]);
    mpc_Grad_Cost[7,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]);

    (* Gradient Evaluation for Stage k=6 Control Inputs *)
    mpc_Grad_Cost[6,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]);
    mpc_Grad_Cost[6,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]);
    mpc_Grad_Cost[6,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]);
    mpc_Grad_Cost[6,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]);

    (* Gradient Evaluation for Stage k=5 Control Inputs *)
    mpc_Grad_Cost[5,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]);
    mpc_Grad_Cost[5,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]);
    mpc_Grad_Cost[5,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]);
    mpc_Grad_Cost[5,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]);

    (* Gradient Evaluation for Stage k=4 Control Inputs *)
    mpc_Grad_Cost[4,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]);
    mpc_Grad_Cost[4,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]);
    mpc_Grad_Cost[4,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]);
    mpc_Grad_Cost[4,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]);

    (* Gradient Evaluation for Stage k=3 Control Inputs *)
    mpc_Grad_Cost[3,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]);
    mpc_Grad_Cost[3,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]);
    mpc_Grad_Cost[3,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]);
    mpc_Grad_Cost[3,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]);

    (* Gradient Evaluation for Stage k=2 Control Inputs *)
    mpc_Grad_Cost[2,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]);
    mpc_Grad_Cost[2,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]);
    mpc_Grad_Cost[2,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]);
    mpc_Grad_Cost[2,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]);

    (* Gradient Evaluation for Stage k=1 Control Inputs *)
    mpc_Grad_Cost[1,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[1,1] - mpc_U_Trajectory[1,1]);
    mpc_Grad_Cost[1,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[1,2] - mpc_U_Trajectory[1,2]);
    mpc_Grad_Cost[1,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[1,3] - mpc_U_Trajectory[1,3]);
    mpc_Grad_Cost[1,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[1,4] - mpc_U_Trajectory[1,4]);

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 2 OF 2: PROJECTED GRADIENT DESCENT UPDATE WITH BOX & SLEW BOUNDS                 *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Update Input 1 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,1] := mpc_U_Trajectory[1,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,1]);
    IF mpc_U_Trajectory[1,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[1,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[1,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[1,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,2] := mpc_U_Trajectory[1,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,2]);
    IF mpc_U_Trajectory[1,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[1,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[1,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[1,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,3] := mpc_U_Trajectory[1,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,3]);
    IF mpc_U_Trajectory[1,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[1,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[1,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[1,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,4] := mpc_U_Trajectory[1,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,4]);
    IF mpc_U_Trajectory[1,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[1,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[1,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[1,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,1] := mpc_U_Trajectory[2,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,1]);
    IF (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_Trajectory[1,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_Trajectory[1,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[2,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[2,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,2] := mpc_U_Trajectory[2,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,2]);
    IF (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_Trajectory[1,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_Trajectory[1,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[2,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[2,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,3] := mpc_U_Trajectory[2,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,3]);
    IF (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_Trajectory[1,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_Trajectory[1,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[2,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[2,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,4] := mpc_U_Trajectory[2,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,4]);
    IF (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_Trajectory[1,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_Trajectory[1,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[2,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[2,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,1] := mpc_U_Trajectory[3,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,1]);
    IF (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_Trajectory[2,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_Trajectory[2,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[3,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[3,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,2] := mpc_U_Trajectory[3,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,2]);
    IF (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_Trajectory[2,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_Trajectory[2,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[3,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[3,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,3] := mpc_U_Trajectory[3,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,3]);
    IF (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_Trajectory[2,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_Trajectory[2,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[3,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[3,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,4] := mpc_U_Trajectory[3,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,4]);
    IF (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_Trajectory[2,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_Trajectory[2,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[3,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[3,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,1] := mpc_U_Trajectory[4,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,1]);
    IF (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_Trajectory[3,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_Trajectory[3,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[4,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[4,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,2] := mpc_U_Trajectory[4,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,2]);
    IF (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_Trajectory[3,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_Trajectory[3,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[4,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[4,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,3] := mpc_U_Trajectory[4,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,3]);
    IF (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_Trajectory[3,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_Trajectory[3,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[4,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[4,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,4] := mpc_U_Trajectory[4,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,4]);
    IF (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_Trajectory[3,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_Trajectory[3,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[4,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[4,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,1] := mpc_U_Trajectory[5,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,1]);
    IF (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_Trajectory[4,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_Trajectory[4,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[5,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[5,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,2] := mpc_U_Trajectory[5,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,2]);
    IF (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_Trajectory[4,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_Trajectory[4,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[5,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[5,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,3] := mpc_U_Trajectory[5,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,3]);
    IF (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_Trajectory[4,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_Trajectory[4,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[5,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[5,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,4] := mpc_U_Trajectory[5,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,4]);
    IF (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_Trajectory[4,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_Trajectory[4,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[5,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[5,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,1] := mpc_U_Trajectory[6,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,1]);
    IF (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_Trajectory[5,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_Trajectory[5,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[6,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[6,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,2] := mpc_U_Trajectory[6,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,2]);
    IF (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_Trajectory[5,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_Trajectory[5,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[6,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[6,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,3] := mpc_U_Trajectory[6,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,3]);
    IF (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_Trajectory[5,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_Trajectory[5,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[6,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[6,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,4] := mpc_U_Trajectory[6,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,4]);
    IF (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_Trajectory[5,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_Trajectory[5,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[6,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[6,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,1] := mpc_U_Trajectory[7,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,1]);
    IF (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_Trajectory[6,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_Trajectory[6,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[7,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[7,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,2] := mpc_U_Trajectory[7,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,2]);
    IF (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_Trajectory[6,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_Trajectory[6,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[7,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[7,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,3] := mpc_U_Trajectory[7,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,3]);
    IF (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_Trajectory[6,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_Trajectory[6,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[7,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[7,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,4] := mpc_U_Trajectory[7,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,4]);
    IF (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_Trajectory[6,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_Trajectory[6,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[7,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[7,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,1] := mpc_U_Trajectory[8,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,1]);
    IF (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_Trajectory[7,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_Trajectory[7,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[8,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[8,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,2] := mpc_U_Trajectory[8,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,2]);
    IF (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_Trajectory[7,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_Trajectory[7,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[8,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[8,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,3] := mpc_U_Trajectory[8,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,3]);
    IF (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_Trajectory[7,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_Trajectory[7,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[8,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[8,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,4] := mpc_U_Trajectory[8,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,4]);
    IF (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_Trajectory[7,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_Trajectory[7,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[8,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[8,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_MaxBox[4];
    END_IF;

    (* 4. Evaluate Total Quadratic Objective Cost Function J *)
    rMpc_ObjectiveCostJ := 0.0;
    (* Stage k=1 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4]));
    (* Stage k=2 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4]));
    (* Stage k=3 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4]));
    (* Stage k=4 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4]));
    (* Stage k=5 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4]));
    (* Stage k=6 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4]));
    (* Stage k=7 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4]));
    (* Stage k=8 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]));

    (* 5. Actuator Command Dispatch from First Receding Horizon Stage (k=1) *)
    rCmd_TurbineDriveAirValve_bar   := mpc_U_Trajectory[1,1];
    rCmd_DosingServoPumpSpeed_rpm   := mpc_U_Trajectory[1,2];
    rCmd_InnerShapingAirValve_bar   := mpc_U_Trajectory[1,3] * 1.5;
    rCmd_OuterShapingAirValve_bar   := mpc_U_Trajectory[1,3] * 0.9;
    rCmd_HighVoltageReference_kV    := mpc_U_Trajectory[1,4];
    rCmd_TurbineBrakingAirValve_bar := 0.0; (* Dynamic Braking Disengaged During Normal Spray *)

ELSE
    (* MPC Inactive / Standby or Safety Hold Fallback *)
    IF (ePackMLCurrentState <> 4) THEN
        (* Idle / Stopped / Standby Setpoints *)
        rCmd_TurbineDriveAirValve_bar   := 0.8;  (* Low Purge Air [bar] *)
        rCmd_TurbineBrakingAirValve_bar := 0.0;
        rCmd_DosingServoPumpSpeed_rpm   := 0.0;  (* Zero Paint Flow *)
        rCmd_InnerShapingAirValve_bar   := 0.5;
        rCmd_OuterShapingAirValve_bar   := 0.5;
        rCmd_HighVoltageReference_kV    := 0.0;  (* HV Grounded / Zero *)
    END_IF;
END_IF;

(* =================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (TR88.00.02)                 *)
(*          INCORPORATING RAPID 24-COLOR CCV MANIFOLD FLUSH & SOLVENT-CHOP SUB-SEQUENCE              *)
(* =================================================================================================== *)

(* Detect State Transition Edges & Reset Dwell Timers *)
IF ePackMLCurrentState <> ePackMLPreviousState THEN
    bStateEntryFlag := TRUE;
    rStateDwellTimer_s := 0.0;
    ePackMLPreviousState := ePackMLCurrentState;
ELSE
    bStateEntryFlag := FALSE;
    rStateDwellTimer_s := rStateDwellTimer_s + dt_s;
END_IF;

CASE ePackMLCurrentState OF
    1: (* State 1: STOPPED *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 0.0;
        rCmd_TurbineBrakingAirValve_bar := 2.5; (* Counter-Flow Braking Air to Rest *)
        rCmd_InnerShapingAirValve_bar := 0.2;
        rCmd_OuterShapingAirValve_bar := 0.2;
        bCmd_SolventFlushValve := FALSE;
        bCmd_ChopAirPulseValve := FALSE;
        bCmd_DumpDrainValve := FALSE;
        bCmd_PaintPrechargeBleedValve := FALSE;
        bCmd_BellOuterCupRinseValve := FALSE;
        FOR iLoop := 1 TO 24 DO
            bCmd_ColorTriggerValves[iLoop] := FALSE;
        END_FOR;
        IF bResetFaultCmd AND bSupervisoryEnable AND (NOT bSafetyTripInterlockOpen) THEN
            ePackMLCurrentState := 7; (* Transition to Resetting *)
        END_IF;

    2: (* State 2: STARTING *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_TurbineBrakingAirValve_bar := 0.0;
        rCmd_TurbineDriveAirValve_bar := 1.5; (* Spindle Gentle Spin-up *)
        rCmd_InnerShapingAirValve_bar := 0.8;
        rCmd_OuterShapingAirValve_bar := 0.8;
        IF (rStateDwellTimer_s >= 3.0) AND (rVoted_TurbineSpeed_rpm >= 15000.0) THEN
            ePackMLCurrentState := 3; (* Transition to Idle *)
        ELSIF bSafetyTripInterlockOpen THEN
            ePackMLCurrentState := 14; (* Transition to Aborting *)
        END_IF;

    3: (* State 3: IDLE *)
        bSystemReadyToPaint := TRUE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 2.2; (* Standby Speed ~25,000 rpm *)
        rCmd_InnerShapingAirValve_bar := 1.0;
        rCmd_OuterShapingAirValve_bar := 1.0;
        IF bAutoModePermissive AND bSupervisoryEnable AND (NOT bTriggerColorChangeCycle) THEN
            ePackMLCurrentState := 4; (* Transition to Execute *)
        ELSIF bTriggerColorChangeCycle THEN
            ePackMLCurrentState := 11; (* Transition to Suspending for Color Change *)
        ELSIF NOT bSupervisoryEnable THEN
            ePackMLCurrentState := 17; (* Transition to Stopping *)
        END_IF;

    4: (* State 4: EXECUTE (Active High-Voltage Coating Application) *)
        bSystemReadyToPaint := TRUE;
        bElectrostaticActive := TRUE;
        (* Ensure Color Valve Engaged *)
        IF (nTargetColorSelection >= 1) AND (nTargetColorSelection <= 24) THEN
            nActiveColorChannel := nTargetColorSelection;
            FOR iLoop := 1 TO 24 DO
                bCmd_ColorTriggerValves[iLoop] := (iLoop = nActiveColorChannel);
            END_FOR;
        END_IF;
        (* Interlock Monitoring *)
        IF bTriggerColorChangeCycle THEN
            ePackMLCurrentState := 11; (* Suspend for Color Change *)
        ELSIF bSafetyTripInterlockOpen OR bSif_ThyristorCrowbarFired THEN
            ePackMLCurrentState := 14; (* Abort on Safety Interlock or Arc Quench *)
        ELSIF NOT bAutoModePermissive THEN
            ePackMLCurrentState := 8; (* Hold *)
        END_IF;

    5: (* State 5: COMPLETING *)
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        IF rStateDwellTimer_s >= 1.5 THEN
            ePackMLCurrentState := 6; (* Transition to Complete *)
        END_IF;

    6: (* State 6: COMPLETE *)
        bSystemReadyToPaint := FALSE;
        IF bResetFaultCmd THEN
            ePackMLCurrentState := 7; (* Transition to Resetting *)
        END_IF;

    7: (* State 7: RESETTING *)
        bSafetyTripInterlockOpen := FALSE;
        bSif_ThyristorCrowbarFired := FALSE;
        iFirstOut_AlarmID := 0;
        FOR iLoop := 1 TO 64 DO
            Alm_Latched[iLoop] := FALSE;
            Alm_Escalated[iLoop] := FALSE;
            Alm_UnackTmr_s[iLoop] := 0.0;
        END_FOR;
        IF rStateDwellTimer_s >= 2.0 THEN
            ePackMLCurrentState := 2; (* Transition to Starting *)
        END_IF;

    8: (* State 8: HOLDING *)
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        IF rStateDwellTimer_s >= 0.5 THEN
            ePackMLCurrentState := 9; (* Transition to Held *)
        END_IF;

    9: (* State 9: HELD *)
        bSystemReadyToPaint := FALSE;
        rCmd_TurbineDriveAirValve_bar := 1.8; (* Idle Spindle *)
        IF bAutoModePermissive AND (NOT bSafetyTripInterlockOpen) THEN
            ePackMLCurrentState := 10; (* Transition to Unholding *)
        END_IF;

    10: (* State 10: UNHOLDING *)
        rCmd_TurbineDriveAirValve_bar := 3.5;
        IF (rStateDwellTimer_s >= 1.0) AND (rVoted_TurbineSpeed_rpm >= 45000.0) THEN
            ePackMLCurrentState := 4; (* Resume Execute *)
        END_IF;

    11: (* State 11: SUSPENDING (Prepare Fast Color Change Flush) *)
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        bColorChangeCycleActive := TRUE;
        eColorChangeStep := 1; (* Start Color Change Sub-Sequence *)
        rColorStepTimer_s := 0.0;
        ePackMLCurrentState := 12; (* Transition to Suspended *)

    12: (* State 12: SUSPENDED (Rapid Color Change Cycle in Progress) *)
        rColorStepTimer_s := rColorStepTimer_s + dt_s;
        CASE eColorChangeStep OF
            1: (* Step 1: Push-Out & Dump Residual Paint (0.8s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := FALSE;
                bCmd_ChopAirPulseValve := TRUE; (* Air Chop Push *)
                FOR iLoop := 1 TO 24 DO bCmd_ColorTriggerValves[iLoop] := FALSE; END_FOR;
                IF rColorStepTimer_s >= 0.8 THEN
                    eColorChangeStep := 2;
                    rColorStepTimer_s := 0.0;
                END_IF;

            2: (* Step 2: High-Pressure Solvent Flush 1 (2.2s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := TRUE;
                bCmd_ChopAirPulseValve := FALSE;
                bCmd_BellOuterCupRinseValve := TRUE;
                rCmd_TurbineDriveAirValve_bar := 2.5; (* Spin at 30,000 rpm for Centrifugal Cleaning *)
                IF rColorStepTimer_s >= 2.2 THEN
                    eColorChangeStep := 3;
                    rColorStepTimer_s := 0.0;
                END_IF;

            3: (* Step 3: Compressed Air Pulse Chop 1 (1.2s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := FALSE;
                bCmd_ChopAirPulseValve := TRUE;
                bCmd_BellOuterCupRinseValve := FALSE;
                IF rColorStepTimer_s >= 1.2 THEN
                    eColorChangeStep := 4;
                    rColorStepTimer_s := 0.0;
                END_IF;

            4: (* Step 4: High-Pressure Solvent Flush 2 (1.8s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := TRUE;
                bCmd_ChopAirPulseValve := FALSE;
                bCmd_BellOuterCupRinseValve := TRUE;
                IF rColorStepTimer_s >= 1.8 THEN
                    eColorChangeStep := 5;
                    rColorStepTimer_s := 0.0;
                END_IF;

            5: (* Step 5: Compressed Air Pulse Chop Drying 2 (1.5s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := FALSE;
                bCmd_ChopAirPulseValve := TRUE;
                bCmd_BellOuterCupRinseValve := FALSE;
                IF rColorStepTimer_s >= 1.5 THEN
                    eColorChangeStep := 6;
                    rColorStepTimer_s := 0.0;
                END_IF;

            6: (* Step 6: New Color Paint Precharge & Bleed (1.0s) *)
                bCmd_DumpDrainValve := FALSE;
                bCmd_ChopAirPulseValve := FALSE;
                bCmd_PaintPrechargeBleedValve := TRUE;
                IF (nTargetColorSelection >= 1) AND (nTargetColorSelection <= 24) THEN
                    nActiveColorChannel := nTargetColorSelection;
                    FOR iLoop := 1 TO 24 DO bCmd_ColorTriggerValves[iLoop] := (iLoop = nActiveColorChannel); END_FOR;
                END_IF;
                rCmd_DosingServoPumpSpeed_rpm := 35.0; (* Precharge Speed *)
                IF rColorStepTimer_s >= 1.0 THEN
                    bCmd_PaintPrechargeBleedValve := FALSE;
                    rCmd_DosingServoPumpSpeed_rpm := 0.0;
                    eColorChangeStep := 0; (* Color Change Finished *)
                    bColorChangeCycleActive := FALSE;
                    ePackMLCurrentState := 13; (* Transition to Unsuspending *)
                END_IF;
        END_CASE;

    13: (* State 13: UNSUSPENDING *)
        rCmd_TurbineDriveAirValve_bar := 3.8; (* Accelerate Spindle to Process Speed *)
        rCmd_InnerShapingAirValve_bar := 2.5;
        rCmd_OuterShapingAirValve_bar := 1.8;
        IF (rStateDwellTimer_s >= 1.2) AND (rVoted_TurbineSpeed_rpm >= 50000.0) THEN
            ePackMLCurrentState := 4; (* Return to Active Coating Execute *)
        END_IF;

    14: (* State 14: ABORTING *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 0.0;
        rCmd_TurbineBrakingAirValve_bar := 4.5; (* Full Braking Air Counter-Thrust *)
        bCmd_SolventFlushValve := FALSE;
        bCmd_ChopAirPulseValve := FALSE;
        bCmd_DumpDrainValve := FALSE;
        FOR iLoop := 1 TO 24 DO bCmd_ColorTriggerValves[iLoop] := FALSE; END_FOR;
        IF (rStateDwellTimer_s >= 1.0) OR (rVoted_TurbineSpeed_rpm <= 1000.0) THEN
            ePackMLCurrentState := 15; (* Transition to Aborted *)
        END_IF;

    15: (* State 15: ABORTED *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_TurbineBrakingAirValve_bar := 0.5; (* Holding Brake Air *)
        IF bResetFaultCmd AND (NOT bSafetyTripInterlockOpen) THEN
            ePackMLCurrentState := 16; (* Transition to Clearing *)
        END_IF;

    16: (* State 16: CLEARING *)
        rCmd_TurbineBrakingAirValve_bar := 0.0;
        IF rStateDwellTimer_s >= 1.5 THEN
            ePackMLCurrentState := 1; (* Transition to Stopped *)
        END_IF;

    17: (* State 17: STOPPING *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 0.0;
        rCmd_TurbineBrakingAirValve_bar := 3.0;
        IF (rStateDwellTimer_s >= 2.0) OR (rVoted_TurbineSpeed_rpm <= 2000.0) THEN
            ePackMLCurrentState := 1; (* Transition to Stopped *)
        END_IF;

END_CASE;

nActivePackMLState := ePackMLCurrentState;

(* =================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(*          64 DEDICATED PROCESS ALARMS: HIGH-HIGH TRIPS, HIGH WARNINGS, LOW WARNINGS, LOW-LOW TRIPS   *)
(* =================================================================================================== *)

(* Operator Fault Reset & Alarm Acknowledge Handler *)
IF bResetFaultCmd THEN
    FOR iLoop := 1 TO 64 DO
        IF Alm_Acked[iLoop] AND (NOT Alm_Active[iLoop]) THEN
            Alm_Latched[iLoop] := FALSE;
            Alm_Escalated[iLoop] := FALSE;
            Alm_UnackTmr_s[iLoop] := 0.0;
        ELSE
            Alm_Acked[iLoop] := TRUE; (* Acknowledge Active Alarm *)
        END_IF;
    END_FOR;
    IF iFirstOut_AlarmID > 0 THEN
        IF NOT Alm_Active[iFirstOut_AlarmID] THEN
            iFirstOut_AlarmID := 0;
        END_IF;
    END_IF;
END_IF;

(* --- Alarm 01: Spindle Overspeed Trip HH [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm >= Alm_TripPoint[1]) THEN
    Alm_OnDelayTmr_s[1] := Alm_OnDelayTmr_s[1] + dt_s;
    Alm_OffDelayTmr_s[1] := 0.0;
    IF (Alm_OnDelayTmr_s[1] >= Alm_OnDelayPreset_s[1]) AND (NOT Alm_Shelved[1]) THEN
        Alm_Active[1] := TRUE;
        Alm_Latched[1] := TRUE;
        Alm_Acked[1] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 1; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm <= (Alm_TripPoint[1] - Alm_Hysteresis[1])) THEN
    Alm_OffDelayTmr_s[1] := Alm_OffDelayTmr_s[1] + dt_s;
    Alm_OnDelayTmr_s[1] := 0.0;
    IF (Alm_OffDelayTmr_s[1] >= Alm_OffDelayPreset_s[1]) THEN
        Alm_Active[1] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[1] := 0.0;
    Alm_OffDelayTmr_s[1] := 0.0;
END_IF;
IF Alm_Latched[1] AND (NOT Alm_Acked[1]) THEN
    Alm_UnackTmr_s[1] := Alm_UnackTmr_s[1] + dt_s;
    IF Alm_UnackTmr_s[1] >= 30.0 THEN
        Alm_Escalated[1] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[1] := 0.0;
END_IF;
IF Alm_Active[1] AND (Alm_Priority[1] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 02: Spindle High Warning H [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm >= Alm_TripPoint[2]) THEN
    Alm_OnDelayTmr_s[2] := Alm_OnDelayTmr_s[2] + dt_s;
    Alm_OffDelayTmr_s[2] := 0.0;
    IF (Alm_OnDelayTmr_s[2] >= Alm_OnDelayPreset_s[2]) AND (NOT Alm_Shelved[2]) THEN
        Alm_Active[2] := TRUE;
        Alm_Latched[2] := TRUE;
        Alm_Acked[2] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 2; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm <= (Alm_TripPoint[2] - Alm_Hysteresis[2])) THEN
    Alm_OffDelayTmr_s[2] := Alm_OffDelayTmr_s[2] + dt_s;
    Alm_OnDelayTmr_s[2] := 0.0;
    IF (Alm_OffDelayTmr_s[2] >= Alm_OffDelayPreset_s[2]) THEN
        Alm_Active[2] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[2] := 0.0;
    Alm_OffDelayTmr_s[2] := 0.0;
END_IF;
IF Alm_Latched[2] AND (NOT Alm_Acked[2]) THEN
    Alm_UnackTmr_s[2] := Alm_UnackTmr_s[2] + dt_s;
    IF Alm_UnackTmr_s[2] >= 30.0 THEN
        Alm_Escalated[2] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[2] := 0.0;
END_IF;
IF Alm_Active[2] AND (Alm_Priority[2] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 03: Spindle Low Warning L [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm <= Alm_TripPoint[3]) THEN
    Alm_OnDelayTmr_s[3] := Alm_OnDelayTmr_s[3] + dt_s;
    Alm_OffDelayTmr_s[3] := 0.0;
    IF (Alm_OnDelayTmr_s[3] >= Alm_OnDelayPreset_s[3]) AND (NOT Alm_Shelved[3]) THEN
        Alm_Active[3] := TRUE;
        Alm_Latched[3] := TRUE;
        Alm_Acked[3] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 3;
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm >= (Alm_TripPoint[3] + Alm_Hysteresis[3])) THEN
    Alm_OffDelayTmr_s[3] := Alm_OffDelayTmr_s[3] + dt_s;
    Alm_OnDelayTmr_s[3] := 0.0;
    IF (Alm_OffDelayTmr_s[3] >= Alm_OffDelayPreset_s[3]) THEN
        Alm_Active[3] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[3] := 0.0;
    Alm_OffDelayTmr_s[3] := 0.0;
END_IF;
IF Alm_Latched[3] AND (NOT Alm_Acked[3]) THEN
    Alm_UnackTmr_s[3] := Alm_UnackTmr_s[3] + dt_s;
    IF Alm_UnackTmr_s[3] >= 30.0 THEN
        Alm_Escalated[3] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[3] := 0.0;
END_IF;
IF Alm_Active[3] AND (Alm_Priority[3] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 04: Spindle Stall Underspeed Trip LL [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm <= Alm_TripPoint[4]) THEN
    Alm_OnDelayTmr_s[4] := Alm_OnDelayTmr_s[4] + dt_s;
    Alm_OffDelayTmr_s[4] := 0.0;
    IF (Alm_OnDelayTmr_s[4] >= Alm_OnDelayPreset_s[4]) AND (NOT Alm_Shelved[4]) THEN
        Alm_Active[4] := TRUE;
        Alm_Latched[4] := TRUE;
        Alm_Acked[4] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 4;
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm >= (Alm_TripPoint[4] + Alm_Hysteresis[4])) THEN
    Alm_OffDelayTmr_s[4] := Alm_OffDelayTmr_s[4] + dt_s;
    Alm_OnDelayTmr_s[4] := 0.0;
    IF (Alm_OffDelayTmr_s[4] >= Alm_OffDelayPreset_s[4]) THEN
        Alm_Active[4] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[4] := 0.0;
    Alm_OffDelayTmr_s[4] := 0.0;
END_IF;
IF Alm_Latched[4] AND (NOT Alm_Acked[4]) THEN
    Alm_UnackTmr_s[4] := Alm_UnackTmr_s[4] + dt_s;
    IF Alm_UnackTmr_s[4] >= 30.0 THEN
        Alm_Escalated[4] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[4] := 0.0;
END_IF;
IF Alm_Active[4] AND (Alm_Priority[4] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 05: Bearing Air Overpressure Trip HH [bar] --- *)
IF (rBearingAirSupplyPress_bar >= Alm_TripPoint[5]) THEN
    Alm_OnDelayTmr_s[5] := Alm_OnDelayTmr_s[5] + dt_s;
    Alm_OffDelayTmr_s[5] := 0.0;
    IF (Alm_OnDelayTmr_s[5] >= Alm_OnDelayPreset_s[5]) AND (NOT Alm_Shelved[5]) THEN
        Alm_Active[5] := TRUE;
        Alm_Latched[5] := TRUE;
        Alm_Acked[5] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 5; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar <= (Alm_TripPoint[5] - Alm_Hysteresis[5])) THEN
    Alm_OffDelayTmr_s[5] := Alm_OffDelayTmr_s[5] + dt_s;
    Alm_OnDelayTmr_s[5] := 0.0;
    IF (Alm_OffDelayTmr_s[5] >= Alm_OffDelayPreset_s[5]) THEN
        Alm_Active[5] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[5] := 0.0;
    Alm_OffDelayTmr_s[5] := 0.0;
END_IF;
IF Alm_Latched[5] AND (NOT Alm_Acked[5]) THEN
    Alm_UnackTmr_s[5] := Alm_UnackTmr_s[5] + dt_s;
    IF Alm_UnackTmr_s[5] >= 30.0 THEN
        Alm_Escalated[5] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[5] := 0.0;
END_IF;
IF Alm_Active[5] AND (Alm_Priority[5] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 06: Bearing Air High Warning H [bar] --- *)
IF (rBearingAirSupplyPress_bar >= Alm_TripPoint[6]) THEN
    Alm_OnDelayTmr_s[6] := Alm_OnDelayTmr_s[6] + dt_s;
    Alm_OffDelayTmr_s[6] := 0.0;
    IF (Alm_OnDelayTmr_s[6] >= Alm_OnDelayPreset_s[6]) AND (NOT Alm_Shelved[6]) THEN
        Alm_Active[6] := TRUE;
        Alm_Latched[6] := TRUE;
        Alm_Acked[6] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 6; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar <= (Alm_TripPoint[6] - Alm_Hysteresis[6])) THEN
    Alm_OffDelayTmr_s[6] := Alm_OffDelayTmr_s[6] + dt_s;
    Alm_OnDelayTmr_s[6] := 0.0;
    IF (Alm_OffDelayTmr_s[6] >= Alm_OffDelayPreset_s[6]) THEN
        Alm_Active[6] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[6] := 0.0;
    Alm_OffDelayTmr_s[6] := 0.0;
END_IF;
IF Alm_Latched[6] AND (NOT Alm_Acked[6]) THEN
    Alm_UnackTmr_s[6] := Alm_UnackTmr_s[6] + dt_s;
    IF Alm_UnackTmr_s[6] >= 30.0 THEN
        Alm_Escalated[6] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[6] := 0.0;
END_IF;
IF Alm_Active[6] AND (Alm_Priority[6] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 07: Bearing Air Low Warning L [bar] --- *)
IF (rBearingAirSupplyPress_bar <= Alm_TripPoint[7]) THEN
    Alm_OnDelayTmr_s[7] := Alm_OnDelayTmr_s[7] + dt_s;
    Alm_OffDelayTmr_s[7] := 0.0;
    IF (Alm_OnDelayTmr_s[7] >= Alm_OnDelayPreset_s[7]) AND (NOT Alm_Shelved[7]) THEN
        Alm_Active[7] := TRUE;
        Alm_Latched[7] := TRUE;
        Alm_Acked[7] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 7;
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar >= (Alm_TripPoint[7] + Alm_Hysteresis[7])) THEN
    Alm_OffDelayTmr_s[7] := Alm_OffDelayTmr_s[7] + dt_s;
    Alm_OnDelayTmr_s[7] := 0.0;
    IF (Alm_OffDelayTmr_s[7] >= Alm_OffDelayPreset_s[7]) THEN
        Alm_Active[7] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[7] := 0.0;
    Alm_OffDelayTmr_s[7] := 0.0;
END_IF;
IF Alm_Latched[7] AND (NOT Alm_Acked[7]) THEN
    Alm_UnackTmr_s[7] := Alm_UnackTmr_s[7] + dt_s;
    IF Alm_UnackTmr_s[7] >= 30.0 THEN
        Alm_Escalated[7] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[7] := 0.0;
END_IF;
IF Alm_Active[7] AND (Alm_Priority[7] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 08: Bearing Air Depressurization Trip LL [bar] --- *)
IF (rBearingAirSupplyPress_bar <= Alm_TripPoint[8]) THEN
    Alm_OnDelayTmr_s[8] := Alm_OnDelayTmr_s[8] + dt_s;
    Alm_OffDelayTmr_s[8] := 0.0;
    IF (Alm_OnDelayTmr_s[8] >= Alm_OnDelayPreset_s[8]) AND (NOT Alm_Shelved[8]) THEN
        Alm_Active[8] := TRUE;
        Alm_Latched[8] := TRUE;
        Alm_Acked[8] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 8;
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar >= (Alm_TripPoint[8] + Alm_Hysteresis[8])) THEN
    Alm_OffDelayTmr_s[8] := Alm_OffDelayTmr_s[8] + dt_s;
    Alm_OnDelayTmr_s[8] := 0.0;
    IF (Alm_OffDelayTmr_s[8] >= Alm_OffDelayPreset_s[8]) THEN
        Alm_Active[8] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[8] := 0.0;
    Alm_OffDelayTmr_s[8] := 0.0;
END_IF;
IF Alm_Latched[8] AND (NOT Alm_Acked[8]) THEN
    Alm_UnackTmr_s[8] := Alm_UnackTmr_s[8] + dt_s;
    IF Alm_UnackTmr_s[8] >= 30.0 THEN
        Alm_Escalated[8] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[8] := 0.0;
END_IF;
IF Alm_Active[8] AND (Alm_Priority[8] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 09: Paint Flow Overdosing Trip HH [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min >= Alm_TripPoint[9]) THEN
    Alm_OnDelayTmr_s[9] := Alm_OnDelayTmr_s[9] + dt_s;
    Alm_OffDelayTmr_s[9] := 0.0;
    IF (Alm_OnDelayTmr_s[9] >= Alm_OnDelayPreset_s[9]) AND (NOT Alm_Shelved[9]) THEN
        Alm_Active[9] := TRUE;
        Alm_Latched[9] := TRUE;
        Alm_Acked[9] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 9; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min <= (Alm_TripPoint[9] - Alm_Hysteresis[9])) THEN
    Alm_OffDelayTmr_s[9] := Alm_OffDelayTmr_s[9] + dt_s;
    Alm_OnDelayTmr_s[9] := 0.0;
    IF (Alm_OffDelayTmr_s[9] >= Alm_OffDelayPreset_s[9]) THEN
        Alm_Active[9] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[9] := 0.0;
    Alm_OffDelayTmr_s[9] := 0.0;
END_IF;
IF Alm_Latched[9] AND (NOT Alm_Acked[9]) THEN
    Alm_UnackTmr_s[9] := Alm_UnackTmr_s[9] + dt_s;
    IF Alm_UnackTmr_s[9] >= 30.0 THEN
        Alm_Escalated[9] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[9] := 0.0;
END_IF;
IF Alm_Active[9] AND (Alm_Priority[9] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 10: Paint Flow High Warning H [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min >= Alm_TripPoint[10]) THEN
    Alm_OnDelayTmr_s[10] := Alm_OnDelayTmr_s[10] + dt_s;
    Alm_OffDelayTmr_s[10] := 0.0;
    IF (Alm_OnDelayTmr_s[10] >= Alm_OnDelayPreset_s[10]) AND (NOT Alm_Shelved[10]) THEN
        Alm_Active[10] := TRUE;
        Alm_Latched[10] := TRUE;
        Alm_Acked[10] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 10; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min <= (Alm_TripPoint[10] - Alm_Hysteresis[10])) THEN
    Alm_OffDelayTmr_s[10] := Alm_OffDelayTmr_s[10] + dt_s;
    Alm_OnDelayTmr_s[10] := 0.0;
    IF (Alm_OffDelayTmr_s[10] >= Alm_OffDelayPreset_s[10]) THEN
        Alm_Active[10] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[10] := 0.0;
    Alm_OffDelayTmr_s[10] := 0.0;
END_IF;
IF Alm_Latched[10] AND (NOT Alm_Acked[10]) THEN
    Alm_UnackTmr_s[10] := Alm_UnackTmr_s[10] + dt_s;
    IF Alm_UnackTmr_s[10] >= 30.0 THEN
        Alm_Escalated[10] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[10] := 0.0;
END_IF;
IF Alm_Active[10] AND (Alm_Priority[10] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 11: Paint Flow Low Warning L [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min <= Alm_TripPoint[11]) THEN
    Alm_OnDelayTmr_s[11] := Alm_OnDelayTmr_s[11] + dt_s;
    Alm_OffDelayTmr_s[11] := 0.0;
    IF (Alm_OnDelayTmr_s[11] >= Alm_OnDelayPreset_s[11]) AND (NOT Alm_Shelved[11]) THEN
        Alm_Active[11] := TRUE;
        Alm_Latched[11] := TRUE;
        Alm_Acked[11] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 11;
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min >= (Alm_TripPoint[11] + Alm_Hysteresis[11])) THEN
    Alm_OffDelayTmr_s[11] := Alm_OffDelayTmr_s[11] + dt_s;
    Alm_OnDelayTmr_s[11] := 0.0;
    IF (Alm_OffDelayTmr_s[11] >= Alm_OffDelayPreset_s[11]) THEN
        Alm_Active[11] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[11] := 0.0;
    Alm_OffDelayTmr_s[11] := 0.0;
END_IF;
IF Alm_Latched[11] AND (NOT Alm_Acked[11]) THEN
    Alm_UnackTmr_s[11] := Alm_UnackTmr_s[11] + dt_s;
    IF Alm_UnackTmr_s[11] >= 30.0 THEN
        Alm_Escalated[11] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[11] := 0.0;
END_IF;
IF Alm_Active[11] AND (Alm_Priority[11] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 12: Paint Flow Underdosing Blockage Trip LL [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min <= Alm_TripPoint[12]) THEN
    Alm_OnDelayTmr_s[12] := Alm_OnDelayTmr_s[12] + dt_s;
    Alm_OffDelayTmr_s[12] := 0.0;
    IF (Alm_OnDelayTmr_s[12] >= Alm_OnDelayPreset_s[12]) AND (NOT Alm_Shelved[12]) THEN
        Alm_Active[12] := TRUE;
        Alm_Latched[12] := TRUE;
        Alm_Acked[12] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 12;
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min >= (Alm_TripPoint[12] + Alm_Hysteresis[12])) THEN
    Alm_OffDelayTmr_s[12] := Alm_OffDelayTmr_s[12] + dt_s;
    Alm_OnDelayTmr_s[12] := 0.0;
    IF (Alm_OffDelayTmr_s[12] >= Alm_OffDelayPreset_s[12]) THEN
        Alm_Active[12] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[12] := 0.0;
    Alm_OffDelayTmr_s[12] := 0.0;
END_IF;
IF Alm_Latched[12] AND (NOT Alm_Acked[12]) THEN
    Alm_UnackTmr_s[12] := Alm_UnackTmr_s[12] + dt_s;
    IF Alm_UnackTmr_s[12] >= 30.0 THEN
        Alm_Escalated[12] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[12] := 0.0;
END_IF;
IF Alm_Active[12] AND (Alm_Priority[12] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 13: Fluid Tip Overpressure Trip HH [bar] --- *)
IF (rFluidDeliveryPress_bar >= Alm_TripPoint[13]) THEN
    Alm_OnDelayTmr_s[13] := Alm_OnDelayTmr_s[13] + dt_s;
    Alm_OffDelayTmr_s[13] := 0.0;
    IF (Alm_OnDelayTmr_s[13] >= Alm_OnDelayPreset_s[13]) AND (NOT Alm_Shelved[13]) THEN
        Alm_Active[13] := TRUE;
        Alm_Latched[13] := TRUE;
        Alm_Acked[13] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 13; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar <= (Alm_TripPoint[13] - Alm_Hysteresis[13])) THEN
    Alm_OffDelayTmr_s[13] := Alm_OffDelayTmr_s[13] + dt_s;
    Alm_OnDelayTmr_s[13] := 0.0;
    IF (Alm_OffDelayTmr_s[13] >= Alm_OffDelayPreset_s[13]) THEN
        Alm_Active[13] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[13] := 0.0;
    Alm_OffDelayTmr_s[13] := 0.0;
END_IF;
IF Alm_Latched[13] AND (NOT Alm_Acked[13]) THEN
    Alm_UnackTmr_s[13] := Alm_UnackTmr_s[13] + dt_s;
    IF Alm_UnackTmr_s[13] >= 30.0 THEN
        Alm_Escalated[13] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[13] := 0.0;
END_IF;
IF Alm_Active[13] AND (Alm_Priority[13] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 14: Fluid Tip Pressure High Warning H [bar] --- *)
IF (rFluidDeliveryPress_bar >= Alm_TripPoint[14]) THEN
    Alm_OnDelayTmr_s[14] := Alm_OnDelayTmr_s[14] + dt_s;
    Alm_OffDelayTmr_s[14] := 0.0;
    IF (Alm_OnDelayTmr_s[14] >= Alm_OnDelayPreset_s[14]) AND (NOT Alm_Shelved[14]) THEN
        Alm_Active[14] := TRUE;
        Alm_Latched[14] := TRUE;
        Alm_Acked[14] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 14; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar <= (Alm_TripPoint[14] - Alm_Hysteresis[14])) THEN
    Alm_OffDelayTmr_s[14] := Alm_OffDelayTmr_s[14] + dt_s;
    Alm_OnDelayTmr_s[14] := 0.0;
    IF (Alm_OffDelayTmr_s[14] >= Alm_OffDelayPreset_s[14]) THEN
        Alm_Active[14] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[14] := 0.0;
    Alm_OffDelayTmr_s[14] := 0.0;
END_IF;
IF Alm_Latched[14] AND (NOT Alm_Acked[14]) THEN
    Alm_UnackTmr_s[14] := Alm_UnackTmr_s[14] + dt_s;
    IF Alm_UnackTmr_s[14] >= 30.0 THEN
        Alm_Escalated[14] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[14] := 0.0;
END_IF;
IF Alm_Active[14] AND (Alm_Priority[14] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 15: Fluid Tip Pressure Low Warning L [bar] --- *)
IF (rFluidDeliveryPress_bar <= Alm_TripPoint[15]) THEN
    Alm_OnDelayTmr_s[15] := Alm_OnDelayTmr_s[15] + dt_s;
    Alm_OffDelayTmr_s[15] := 0.0;
    IF (Alm_OnDelayTmr_s[15] >= Alm_OnDelayPreset_s[15]) AND (NOT Alm_Shelved[15]) THEN
        Alm_Active[15] := TRUE;
        Alm_Latched[15] := TRUE;
        Alm_Acked[15] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 15;
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar >= (Alm_TripPoint[15] + Alm_Hysteresis[15])) THEN
    Alm_OffDelayTmr_s[15] := Alm_OffDelayTmr_s[15] + dt_s;
    Alm_OnDelayTmr_s[15] := 0.0;
    IF (Alm_OffDelayTmr_s[15] >= Alm_OffDelayPreset_s[15]) THEN
        Alm_Active[15] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[15] := 0.0;
    Alm_OffDelayTmr_s[15] := 0.0;
END_IF;
IF Alm_Latched[15] AND (NOT Alm_Acked[15]) THEN
    Alm_UnackTmr_s[15] := Alm_UnackTmr_s[15] + dt_s;
    IF Alm_UnackTmr_s[15] >= 30.0 THEN
        Alm_Escalated[15] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[15] := 0.0;
END_IF;
IF Alm_Active[15] AND (Alm_Priority[15] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 16: Fluid Tip Cavitation Loss Trip LL [bar] --- *)
IF (rFluidDeliveryPress_bar <= Alm_TripPoint[16]) THEN
    Alm_OnDelayTmr_s[16] := Alm_OnDelayTmr_s[16] + dt_s;
    Alm_OffDelayTmr_s[16] := 0.0;
    IF (Alm_OnDelayTmr_s[16] >= Alm_OnDelayPreset_s[16]) AND (NOT Alm_Shelved[16]) THEN
        Alm_Active[16] := TRUE;
        Alm_Latched[16] := TRUE;
        Alm_Acked[16] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 16;
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar >= (Alm_TripPoint[16] + Alm_Hysteresis[16])) THEN
    Alm_OffDelayTmr_s[16] := Alm_OffDelayTmr_s[16] + dt_s;
    Alm_OnDelayTmr_s[16] := 0.0;
    IF (Alm_OffDelayTmr_s[16] >= Alm_OffDelayPreset_s[16]) THEN
        Alm_Active[16] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[16] := 0.0;
    Alm_OffDelayTmr_s[16] := 0.0;
END_IF;
IF Alm_Latched[16] AND (NOT Alm_Acked[16]) THEN
    Alm_UnackTmr_s[16] := Alm_UnackTmr_s[16] + dt_s;
    IF Alm_UnackTmr_s[16] >= 30.0 THEN
        Alm_Escalated[16] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[16] := 0.0;
END_IF;
IF Alm_Active[16] AND (Alm_Priority[16] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 17: SA1 Inner Shroud Overpressure Trip HH [bar] --- *)
IF (rVoted_InnerShapingAir_bar >= Alm_TripPoint[17]) THEN
    Alm_OnDelayTmr_s[17] := Alm_OnDelayTmr_s[17] + dt_s;
    Alm_OffDelayTmr_s[17] := 0.0;
    IF (Alm_OnDelayTmr_s[17] >= Alm_OnDelayPreset_s[17]) AND (NOT Alm_Shelved[17]) THEN
        Alm_Active[17] := TRUE;
        Alm_Latched[17] := TRUE;
        Alm_Acked[17] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 17; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar <= (Alm_TripPoint[17] - Alm_Hysteresis[17])) THEN
    Alm_OffDelayTmr_s[17] := Alm_OffDelayTmr_s[17] + dt_s;
    Alm_OnDelayTmr_s[17] := 0.0;
    IF (Alm_OffDelayTmr_s[17] >= Alm_OffDelayPreset_s[17]) THEN
        Alm_Active[17] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[17] := 0.0;
    Alm_OffDelayTmr_s[17] := 0.0;
END_IF;
IF Alm_Latched[17] AND (NOT Alm_Acked[17]) THEN
    Alm_UnackTmr_s[17] := Alm_UnackTmr_s[17] + dt_s;
    IF Alm_UnackTmr_s[17] >= 30.0 THEN
        Alm_Escalated[17] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[17] := 0.0;
END_IF;
IF Alm_Active[17] AND (Alm_Priority[17] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 18: SA1 Inner Shroud High Warning H [bar] --- *)
IF (rVoted_InnerShapingAir_bar >= Alm_TripPoint[18]) THEN
    Alm_OnDelayTmr_s[18] := Alm_OnDelayTmr_s[18] + dt_s;
    Alm_OffDelayTmr_s[18] := 0.0;
    IF (Alm_OnDelayTmr_s[18] >= Alm_OnDelayPreset_s[18]) AND (NOT Alm_Shelved[18]) THEN
        Alm_Active[18] := TRUE;
        Alm_Latched[18] := TRUE;
        Alm_Acked[18] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 18; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar <= (Alm_TripPoint[18] - Alm_Hysteresis[18])) THEN
    Alm_OffDelayTmr_s[18] := Alm_OffDelayTmr_s[18] + dt_s;
    Alm_OnDelayTmr_s[18] := 0.0;
    IF (Alm_OffDelayTmr_s[18] >= Alm_OffDelayPreset_s[18]) THEN
        Alm_Active[18] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[18] := 0.0;
    Alm_OffDelayTmr_s[18] := 0.0;
END_IF;
IF Alm_Latched[18] AND (NOT Alm_Acked[18]) THEN
    Alm_UnackTmr_s[18] := Alm_UnackTmr_s[18] + dt_s;
    IF Alm_UnackTmr_s[18] >= 30.0 THEN
        Alm_Escalated[18] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[18] := 0.0;
END_IF;
IF Alm_Active[18] AND (Alm_Priority[18] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 19: SA1 Inner Shroud Low Warning L [bar] --- *)
IF (rVoted_InnerShapingAir_bar <= Alm_TripPoint[19]) THEN
    Alm_OnDelayTmr_s[19] := Alm_OnDelayTmr_s[19] + dt_s;
    Alm_OffDelayTmr_s[19] := 0.0;
    IF (Alm_OnDelayTmr_s[19] >= Alm_OnDelayPreset_s[19]) AND (NOT Alm_Shelved[19]) THEN
        Alm_Active[19] := TRUE;
        Alm_Latched[19] := TRUE;
        Alm_Acked[19] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 19;
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar >= (Alm_TripPoint[19] + Alm_Hysteresis[19])) THEN
    Alm_OffDelayTmr_s[19] := Alm_OffDelayTmr_s[19] + dt_s;
    Alm_OnDelayTmr_s[19] := 0.0;
    IF (Alm_OffDelayTmr_s[19] >= Alm_OffDelayPreset_s[19]) THEN
        Alm_Active[19] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[19] := 0.0;
    Alm_OffDelayTmr_s[19] := 0.0;
END_IF;
IF Alm_Latched[19] AND (NOT Alm_Acked[19]) THEN
    Alm_UnackTmr_s[19] := Alm_UnackTmr_s[19] + dt_s;
    IF Alm_UnackTmr_s[19] >= 30.0 THEN
        Alm_Escalated[19] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[19] := 0.0;
END_IF;
IF Alm_Active[19] AND (Alm_Priority[19] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 20: SA1 Inner Shroud Air Loss Trip LL [bar] --- *)
IF (rVoted_InnerShapingAir_bar <= Alm_TripPoint[20]) THEN
    Alm_OnDelayTmr_s[20] := Alm_OnDelayTmr_s[20] + dt_s;
    Alm_OffDelayTmr_s[20] := 0.0;
    IF (Alm_OnDelayTmr_s[20] >= Alm_OnDelayPreset_s[20]) AND (NOT Alm_Shelved[20]) THEN
        Alm_Active[20] := TRUE;
        Alm_Latched[20] := TRUE;
        Alm_Acked[20] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 20;
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar >= (Alm_TripPoint[20] + Alm_Hysteresis[20])) THEN
    Alm_OffDelayTmr_s[20] := Alm_OffDelayTmr_s[20] + dt_s;
    Alm_OnDelayTmr_s[20] := 0.0;
    IF (Alm_OffDelayTmr_s[20] >= Alm_OffDelayPreset_s[20]) THEN
        Alm_Active[20] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[20] := 0.0;
    Alm_OffDelayTmr_s[20] := 0.0;
END_IF;
IF Alm_Latched[20] AND (NOT Alm_Acked[20]) THEN
    Alm_UnackTmr_s[20] := Alm_UnackTmr_s[20] + dt_s;
    IF Alm_UnackTmr_s[20] >= 30.0 THEN
        Alm_Escalated[20] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[20] := 0.0;
END_IF;
IF Alm_Active[20] AND (Alm_Priority[20] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 21: SA2 Outer Shroud Overpressure Trip HH [bar] --- *)
IF (rOuterShapingAirPress_bar >= Alm_TripPoint[21]) THEN
    Alm_OnDelayTmr_s[21] := Alm_OnDelayTmr_s[21] + dt_s;
    Alm_OffDelayTmr_s[21] := 0.0;
    IF (Alm_OnDelayTmr_s[21] >= Alm_OnDelayPreset_s[21]) AND (NOT Alm_Shelved[21]) THEN
        Alm_Active[21] := TRUE;
        Alm_Latched[21] := TRUE;
        Alm_Acked[21] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 21; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar <= (Alm_TripPoint[21] - Alm_Hysteresis[21])) THEN
    Alm_OffDelayTmr_s[21] := Alm_OffDelayTmr_s[21] + dt_s;
    Alm_OnDelayTmr_s[21] := 0.0;
    IF (Alm_OffDelayTmr_s[21] >= Alm_OffDelayPreset_s[21]) THEN
        Alm_Active[21] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[21] := 0.0;
    Alm_OffDelayTmr_s[21] := 0.0;
END_IF;
IF Alm_Latched[21] AND (NOT Alm_Acked[21]) THEN
    Alm_UnackTmr_s[21] := Alm_UnackTmr_s[21] + dt_s;
    IF Alm_UnackTmr_s[21] >= 30.0 THEN
        Alm_Escalated[21] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[21] := 0.0;
END_IF;
IF Alm_Active[21] AND (Alm_Priority[21] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 22: SA2 Outer Shroud High Warning H [bar] --- *)
IF (rOuterShapingAirPress_bar >= Alm_TripPoint[22]) THEN
    Alm_OnDelayTmr_s[22] := Alm_OnDelayTmr_s[22] + dt_s;
    Alm_OffDelayTmr_s[22] := 0.0;
    IF (Alm_OnDelayTmr_s[22] >= Alm_OnDelayPreset_s[22]) AND (NOT Alm_Shelved[22]) THEN
        Alm_Active[22] := TRUE;
        Alm_Latched[22] := TRUE;
        Alm_Acked[22] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 22; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar <= (Alm_TripPoint[22] - Alm_Hysteresis[22])) THEN
    Alm_OffDelayTmr_s[22] := Alm_OffDelayTmr_s[22] + dt_s;
    Alm_OnDelayTmr_s[22] := 0.0;
    IF (Alm_OffDelayTmr_s[22] >= Alm_OffDelayPreset_s[22]) THEN
        Alm_Active[22] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[22] := 0.0;
    Alm_OffDelayTmr_s[22] := 0.0;
END_IF;
IF Alm_Latched[22] AND (NOT Alm_Acked[22]) THEN
    Alm_UnackTmr_s[22] := Alm_UnackTmr_s[22] + dt_s;
    IF Alm_UnackTmr_s[22] >= 30.0 THEN
        Alm_Escalated[22] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[22] := 0.0;
END_IF;
IF Alm_Active[22] AND (Alm_Priority[22] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 23: SA2 Outer Shroud Low Warning L [bar] --- *)
IF (rOuterShapingAirPress_bar <= Alm_TripPoint[23]) THEN
    Alm_OnDelayTmr_s[23] := Alm_OnDelayTmr_s[23] + dt_s;
    Alm_OffDelayTmr_s[23] := 0.0;
    IF (Alm_OnDelayTmr_s[23] >= Alm_OnDelayPreset_s[23]) AND (NOT Alm_Shelved[23]) THEN
        Alm_Active[23] := TRUE;
        Alm_Latched[23] := TRUE;
        Alm_Acked[23] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 23;
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar >= (Alm_TripPoint[23] + Alm_Hysteresis[23])) THEN
    Alm_OffDelayTmr_s[23] := Alm_OffDelayTmr_s[23] + dt_s;
    Alm_OnDelayTmr_s[23] := 0.0;
    IF (Alm_OffDelayTmr_s[23] >= Alm_OffDelayPreset_s[23]) THEN
        Alm_Active[23] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[23] := 0.0;
    Alm_OffDelayTmr_s[23] := 0.0;
END_IF;
IF Alm_Latched[23] AND (NOT Alm_Acked[23]) THEN
    Alm_UnackTmr_s[23] := Alm_UnackTmr_s[23] + dt_s;
    IF Alm_UnackTmr_s[23] >= 30.0 THEN
        Alm_Escalated[23] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[23] := 0.0;
END_IF;
IF Alm_Active[23] AND (Alm_Priority[23] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 24: SA2 Outer Shroud Vortex Loss Trip LL [bar] --- *)
IF (rOuterShapingAirPress_bar <= Alm_TripPoint[24]) THEN
    Alm_OnDelayTmr_s[24] := Alm_OnDelayTmr_s[24] + dt_s;
    Alm_OffDelayTmr_s[24] := 0.0;
    IF (Alm_OnDelayTmr_s[24] >= Alm_OnDelayPreset_s[24]) AND (NOT Alm_Shelved[24]) THEN
        Alm_Active[24] := TRUE;
        Alm_Latched[24] := TRUE;
        Alm_Acked[24] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 24;
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar >= (Alm_TripPoint[24] + Alm_Hysteresis[24])) THEN
    Alm_OffDelayTmr_s[24] := Alm_OffDelayTmr_s[24] + dt_s;
    Alm_OnDelayTmr_s[24] := 0.0;
    IF (Alm_OffDelayTmr_s[24] >= Alm_OffDelayPreset_s[24]) THEN
        Alm_Active[24] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[24] := 0.0;
    Alm_OffDelayTmr_s[24] := 0.0;
END_IF;
IF Alm_Latched[24] AND (NOT Alm_Acked[24]) THEN
    Alm_UnackTmr_s[24] := Alm_UnackTmr_s[24] + dt_s;
    IF Alm_UnackTmr_s[24] >= 30.0 THEN
        Alm_Escalated[24] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[24] := 0.0;
END_IF;
IF Alm_Active[24] AND (Alm_Priority[24] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 25: Cascade High Voltage Overvoltage Trip HH [-kV] --- *)
IF (rHighVoltageFeedback_kV >= Alm_TripPoint[25]) THEN
    Alm_OnDelayTmr_s[25] := Alm_OnDelayTmr_s[25] + dt_s;
    Alm_OffDelayTmr_s[25] := 0.0;
    IF (Alm_OnDelayTmr_s[25] >= Alm_OnDelayPreset_s[25]) AND (NOT Alm_Shelved[25]) THEN
        Alm_Active[25] := TRUE;
        Alm_Latched[25] := TRUE;
        Alm_Acked[25] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 25; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV <= (Alm_TripPoint[25] - Alm_Hysteresis[25])) THEN
    Alm_OffDelayTmr_s[25] := Alm_OffDelayTmr_s[25] + dt_s;
    Alm_OnDelayTmr_s[25] := 0.0;
    IF (Alm_OffDelayTmr_s[25] >= Alm_OffDelayPreset_s[25]) THEN
        Alm_Active[25] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[25] := 0.0;
    Alm_OffDelayTmr_s[25] := 0.0;
END_IF;
IF Alm_Latched[25] AND (NOT Alm_Acked[25]) THEN
    Alm_UnackTmr_s[25] := Alm_UnackTmr_s[25] + dt_s;
    IF Alm_UnackTmr_s[25] >= 30.0 THEN
        Alm_Escalated[25] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[25] := 0.0;
END_IF;
IF Alm_Active[25] AND (Alm_Priority[25] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 26: Cascade High Voltage High Warning H [-kV] --- *)
IF (rHighVoltageFeedback_kV >= Alm_TripPoint[26]) THEN
    Alm_OnDelayTmr_s[26] := Alm_OnDelayTmr_s[26] + dt_s;
    Alm_OffDelayTmr_s[26] := 0.0;
    IF (Alm_OnDelayTmr_s[26] >= Alm_OnDelayPreset_s[26]) AND (NOT Alm_Shelved[26]) THEN
        Alm_Active[26] := TRUE;
        Alm_Latched[26] := TRUE;
        Alm_Acked[26] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 26; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV <= (Alm_TripPoint[26] - Alm_Hysteresis[26])) THEN
    Alm_OffDelayTmr_s[26] := Alm_OffDelayTmr_s[26] + dt_s;
    Alm_OnDelayTmr_s[26] := 0.0;
    IF (Alm_OffDelayTmr_s[26] >= Alm_OffDelayPreset_s[26]) THEN
        Alm_Active[26] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[26] := 0.0;
    Alm_OffDelayTmr_s[26] := 0.0;
END_IF;
IF Alm_Latched[26] AND (NOT Alm_Acked[26]) THEN
    Alm_UnackTmr_s[26] := Alm_UnackTmr_s[26] + dt_s;
    IF Alm_UnackTmr_s[26] >= 30.0 THEN
        Alm_Escalated[26] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[26] := 0.0;
END_IF;
IF Alm_Active[26] AND (Alm_Priority[26] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 27: Cascade High Voltage Low Warning L [-kV] --- *)
IF (rHighVoltageFeedback_kV <= Alm_TripPoint[27]) THEN
    Alm_OnDelayTmr_s[27] := Alm_OnDelayTmr_s[27] + dt_s;
    Alm_OffDelayTmr_s[27] := 0.0;
    IF (Alm_OnDelayTmr_s[27] >= Alm_OnDelayPreset_s[27]) AND (NOT Alm_Shelved[27]) THEN
        Alm_Active[27] := TRUE;
        Alm_Latched[27] := TRUE;
        Alm_Acked[27] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 27;
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV >= (Alm_TripPoint[27] + Alm_Hysteresis[27])) THEN
    Alm_OffDelayTmr_s[27] := Alm_OffDelayTmr_s[27] + dt_s;
    Alm_OnDelayTmr_s[27] := 0.0;
    IF (Alm_OffDelayTmr_s[27] >= Alm_OffDelayPreset_s[27]) THEN
        Alm_Active[27] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[27] := 0.0;
    Alm_OffDelayTmr_s[27] := 0.0;
END_IF;
IF Alm_Latched[27] AND (NOT Alm_Acked[27]) THEN
    Alm_UnackTmr_s[27] := Alm_UnackTmr_s[27] + dt_s;
    IF Alm_UnackTmr_s[27] >= 30.0 THEN
        Alm_Escalated[27] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[27] := 0.0;
END_IF;
IF Alm_Active[27] AND (Alm_Priority[27] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 28: Cascade High Voltage Undervoltage Trip LL [-kV] --- *)
IF (rHighVoltageFeedback_kV <= Alm_TripPoint[28]) THEN
    Alm_OnDelayTmr_s[28] := Alm_OnDelayTmr_s[28] + dt_s;
    Alm_OffDelayTmr_s[28] := 0.0;
    IF (Alm_OnDelayTmr_s[28] >= Alm_OnDelayPreset_s[28]) AND (NOT Alm_Shelved[28]) THEN
        Alm_Active[28] := TRUE;
        Alm_Latched[28] := TRUE;
        Alm_Acked[28] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 28;
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV >= (Alm_TripPoint[28] + Alm_Hysteresis[28])) THEN
    Alm_OffDelayTmr_s[28] := Alm_OffDelayTmr_s[28] + dt_s;
    Alm_OnDelayTmr_s[28] := 0.0;
    IF (Alm_OffDelayTmr_s[28] >= Alm_OffDelayPreset_s[28]) THEN
        Alm_Active[28] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[28] := 0.0;
    Alm_OffDelayTmr_s[28] := 0.0;
END_IF;
IF Alm_Latched[28] AND (NOT Alm_Acked[28]) THEN
    Alm_UnackTmr_s[28] := Alm_UnackTmr_s[28] + dt_s;
    IF Alm_UnackTmr_s[28] >= 30.0 THEN
        Alm_Escalated[28] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[28] := 0.0;
END_IF;
IF Alm_Active[28] AND (Alm_Priority[28] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 29: Electrostatic Leakage Overcurrent Trip HH [uA] --- *)
IF (rElectrostaticCurrent_uA >= Alm_TripPoint[29]) THEN
    Alm_OnDelayTmr_s[29] := Alm_OnDelayTmr_s[29] + dt_s;
    Alm_OffDelayTmr_s[29] := 0.0;
    IF (Alm_OnDelayTmr_s[29] >= Alm_OnDelayPreset_s[29]) AND (NOT Alm_Shelved[29]) THEN
        Alm_Active[29] := TRUE;
        Alm_Latched[29] := TRUE;
        Alm_Acked[29] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 29; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA <= (Alm_TripPoint[29] - Alm_Hysteresis[29])) THEN
    Alm_OffDelayTmr_s[29] := Alm_OffDelayTmr_s[29] + dt_s;
    Alm_OnDelayTmr_s[29] := 0.0;
    IF (Alm_OffDelayTmr_s[29] >= Alm_OffDelayPreset_s[29]) THEN
        Alm_Active[29] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[29] := 0.0;
    Alm_OffDelayTmr_s[29] := 0.0;
END_IF;
IF Alm_Latched[29] AND (NOT Alm_Acked[29]) THEN
    Alm_UnackTmr_s[29] := Alm_UnackTmr_s[29] + dt_s;
    IF Alm_UnackTmr_s[29] >= 30.0 THEN
        Alm_Escalated[29] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[29] := 0.0;
END_IF;
IF Alm_Active[29] AND (Alm_Priority[29] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 30: Electrostatic Current High Warning H [uA] --- *)
IF (rElectrostaticCurrent_uA >= Alm_TripPoint[30]) THEN
    Alm_OnDelayTmr_s[30] := Alm_OnDelayTmr_s[30] + dt_s;
    Alm_OffDelayTmr_s[30] := 0.0;
    IF (Alm_OnDelayTmr_s[30] >= Alm_OnDelayPreset_s[30]) AND (NOT Alm_Shelved[30]) THEN
        Alm_Active[30] := TRUE;
        Alm_Latched[30] := TRUE;
        Alm_Acked[30] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 30; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA <= (Alm_TripPoint[30] - Alm_Hysteresis[30])) THEN
    Alm_OffDelayTmr_s[30] := Alm_OffDelayTmr_s[30] + dt_s;
    Alm_OnDelayTmr_s[30] := 0.0;
    IF (Alm_OffDelayTmr_s[30] >= Alm_OffDelayPreset_s[30]) THEN
        Alm_Active[30] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[30] := 0.0;
    Alm_OffDelayTmr_s[30] := 0.0;
END_IF;
IF Alm_Latched[30] AND (NOT Alm_Acked[30]) THEN
    Alm_UnackTmr_s[30] := Alm_UnackTmr_s[30] + dt_s;
    IF Alm_UnackTmr_s[30] >= 30.0 THEN
        Alm_Escalated[30] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[30] := 0.0;
END_IF;
IF Alm_Active[30] AND (Alm_Priority[30] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 31: Electrostatic Current Low Warning L [uA] --- *)
IF (rElectrostaticCurrent_uA <= Alm_TripPoint[31]) THEN
    Alm_OnDelayTmr_s[31] := Alm_OnDelayTmr_s[31] + dt_s;
    Alm_OffDelayTmr_s[31] := 0.0;
    IF (Alm_OnDelayTmr_s[31] >= Alm_OnDelayPreset_s[31]) AND (NOT Alm_Shelved[31]) THEN
        Alm_Active[31] := TRUE;
        Alm_Latched[31] := TRUE;
        Alm_Acked[31] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 31;
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA >= (Alm_TripPoint[31] + Alm_Hysteresis[31])) THEN
    Alm_OffDelayTmr_s[31] := Alm_OffDelayTmr_s[31] + dt_s;
    Alm_OnDelayTmr_s[31] := 0.0;
    IF (Alm_OffDelayTmr_s[31] >= Alm_OffDelayPreset_s[31]) THEN
        Alm_Active[31] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[31] := 0.0;
    Alm_OffDelayTmr_s[31] := 0.0;
END_IF;
IF Alm_Latched[31] AND (NOT Alm_Acked[31]) THEN
    Alm_UnackTmr_s[31] := Alm_UnackTmr_s[31] + dt_s;
    IF Alm_UnackTmr_s[31] >= 30.0 THEN
        Alm_Escalated[31] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[31] := 0.0;
END_IF;
IF Alm_Active[31] AND (Alm_Priority[31] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 32: Electrostatic Open-Circuit Loss Trip LL [uA] --- *)
IF (rElectrostaticCurrent_uA <= Alm_TripPoint[32]) THEN
    Alm_OnDelayTmr_s[32] := Alm_OnDelayTmr_s[32] + dt_s;
    Alm_OffDelayTmr_s[32] := 0.0;
    IF (Alm_OnDelayTmr_s[32] >= Alm_OnDelayPreset_s[32]) AND (NOT Alm_Shelved[32]) THEN
        Alm_Active[32] := TRUE;
        Alm_Latched[32] := TRUE;
        Alm_Acked[32] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 32;
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA >= (Alm_TripPoint[32] + Alm_Hysteresis[32])) THEN
    Alm_OffDelayTmr_s[32] := Alm_OffDelayTmr_s[32] + dt_s;
    Alm_OnDelayTmr_s[32] := 0.0;
    IF (Alm_OffDelayTmr_s[32] >= Alm_OffDelayPreset_s[32]) THEN
        Alm_Active[32] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[32] := 0.0;
    Alm_OffDelayTmr_s[32] := 0.0;
END_IF;
IF Alm_Latched[32] AND (NOT Alm_Acked[32]) THEN
    Alm_UnackTmr_s[32] := Alm_UnackTmr_s[32] + dt_s;
    IF Alm_UnackTmr_s[32] >= 30.0 THEN
        Alm_Escalated[32] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[32] := 0.0;
END_IF;
IF Alm_Active[32] AND (Alm_Priority[32] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 33: Skid Earth Ground Open Fault Trip HH [Ohm] --- *)
IF (rSkidGroundResistance_Ohm >= Alm_TripPoint[33]) THEN
    Alm_OnDelayTmr_s[33] := Alm_OnDelayTmr_s[33] + dt_s;
    Alm_OffDelayTmr_s[33] := 0.0;
    IF (Alm_OnDelayTmr_s[33] >= Alm_OnDelayPreset_s[33]) AND (NOT Alm_Shelved[33]) THEN
        Alm_Active[33] := TRUE;
        Alm_Latched[33] := TRUE;
        Alm_Acked[33] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 33; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm <= (Alm_TripPoint[33] - Alm_Hysteresis[33])) THEN
    Alm_OffDelayTmr_s[33] := Alm_OffDelayTmr_s[33] + dt_s;
    Alm_OnDelayTmr_s[33] := 0.0;
    IF (Alm_OffDelayTmr_s[33] >= Alm_OffDelayPreset_s[33]) THEN
        Alm_Active[33] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[33] := 0.0;
    Alm_OffDelayTmr_s[33] := 0.0;
END_IF;
IF Alm_Latched[33] AND (NOT Alm_Acked[33]) THEN
    Alm_UnackTmr_s[33] := Alm_UnackTmr_s[33] + dt_s;
    IF Alm_UnackTmr_s[33] >= 30.0 THEN
        Alm_Escalated[33] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[33] := 0.0;
END_IF;
IF Alm_Active[33] AND (Alm_Priority[33] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 34: Skid Earth Ground Resistance High Warning H [Ohm] --- *)
IF (rSkidGroundResistance_Ohm >= Alm_TripPoint[34]) THEN
    Alm_OnDelayTmr_s[34] := Alm_OnDelayTmr_s[34] + dt_s;
    Alm_OffDelayTmr_s[34] := 0.0;
    IF (Alm_OnDelayTmr_s[34] >= Alm_OnDelayPreset_s[34]) AND (NOT Alm_Shelved[34]) THEN
        Alm_Active[34] := TRUE;
        Alm_Latched[34] := TRUE;
        Alm_Acked[34] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 34; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm <= (Alm_TripPoint[34] - Alm_Hysteresis[34])) THEN
    Alm_OffDelayTmr_s[34] := Alm_OffDelayTmr_s[34] + dt_s;
    Alm_OnDelayTmr_s[34] := 0.0;
    IF (Alm_OffDelayTmr_s[34] >= Alm_OffDelayPreset_s[34]) THEN
        Alm_Active[34] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[34] := 0.0;
    Alm_OffDelayTmr_s[34] := 0.0;
END_IF;
IF Alm_Latched[34] AND (NOT Alm_Acked[34]) THEN
    Alm_UnackTmr_s[34] := Alm_UnackTmr_s[34] + dt_s;
    IF Alm_UnackTmr_s[34] >= 30.0 THEN
        Alm_Escalated[34] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[34] := 0.0;
END_IF;
IF Alm_Active[34] AND (Alm_Priority[34] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 35: Skid Earth Ground Resistance Low Diagnostic L [Ohm] --- *)
IF (rSkidGroundResistance_Ohm <= Alm_TripPoint[35]) THEN
    Alm_OnDelayTmr_s[35] := Alm_OnDelayTmr_s[35] + dt_s;
    Alm_OffDelayTmr_s[35] := 0.0;
    IF (Alm_OnDelayTmr_s[35] >= Alm_OnDelayPreset_s[35]) AND (NOT Alm_Shelved[35]) THEN
        Alm_Active[35] := TRUE;
        Alm_Latched[35] := TRUE;
        Alm_Acked[35] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 35;
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm >= (Alm_TripPoint[35] + Alm_Hysteresis[35])) THEN
    Alm_OffDelayTmr_s[35] := Alm_OffDelayTmr_s[35] + dt_s;
    Alm_OnDelayTmr_s[35] := 0.0;
    IF (Alm_OffDelayTmr_s[35] >= Alm_OffDelayPreset_s[35]) THEN
        Alm_Active[35] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[35] := 0.0;
    Alm_OffDelayTmr_s[35] := 0.0;
END_IF;
IF Alm_Latched[35] AND (NOT Alm_Acked[35]) THEN
    Alm_UnackTmr_s[35] := Alm_UnackTmr_s[35] + dt_s;
    IF Alm_UnackTmr_s[35] >= 30.0 THEN
        Alm_Escalated[35] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[35] := 0.0;
END_IF;
IF Alm_Active[35] AND (Alm_Priority[35] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 36: Skid Earth Ground Shorted Sensor Fault LL [Ohm] --- *)
IF (rSkidGroundResistance_Ohm <= Alm_TripPoint[36]) THEN
    Alm_OnDelayTmr_s[36] := Alm_OnDelayTmr_s[36] + dt_s;
    Alm_OffDelayTmr_s[36] := 0.0;
    IF (Alm_OnDelayTmr_s[36] >= Alm_OnDelayPreset_s[36]) AND (NOT Alm_Shelved[36]) THEN
        Alm_Active[36] := TRUE;
        Alm_Latched[36] := TRUE;
        Alm_Acked[36] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 36;
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm >= (Alm_TripPoint[36] + Alm_Hysteresis[36])) THEN
    Alm_OffDelayTmr_s[36] := Alm_OffDelayTmr_s[36] + dt_s;
    Alm_OnDelayTmr_s[36] := 0.0;
    IF (Alm_OffDelayTmr_s[36] >= Alm_OffDelayPreset_s[36]) THEN
        Alm_Active[36] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[36] := 0.0;
    Alm_OffDelayTmr_s[36] := 0.0;
END_IF;
IF Alm_Latched[36] AND (NOT Alm_Acked[36]) THEN
    Alm_UnackTmr_s[36] := Alm_UnackTmr_s[36] + dt_s;
    IF Alm_UnackTmr_s[36] >= 30.0 THEN
        Alm_Escalated[36] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[36] := 0.0;
END_IF;
IF Alm_Active[36] AND (Alm_Priority[36] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 37: Plenum Downdraft High Velocity Warning HH [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s >= Alm_TripPoint[37]) THEN
    Alm_OnDelayTmr_s[37] := Alm_OnDelayTmr_s[37] + dt_s;
    Alm_OffDelayTmr_s[37] := 0.0;
    IF (Alm_OnDelayTmr_s[37] >= Alm_OnDelayPreset_s[37]) AND (NOT Alm_Shelved[37]) THEN
        Alm_Active[37] := TRUE;
        Alm_Latched[37] := TRUE;
        Alm_Acked[37] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 37; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s <= (Alm_TripPoint[37] - Alm_Hysteresis[37])) THEN
    Alm_OffDelayTmr_s[37] := Alm_OffDelayTmr_s[37] + dt_s;
    Alm_OnDelayTmr_s[37] := 0.0;
    IF (Alm_OffDelayTmr_s[37] >= Alm_OffDelayPreset_s[37]) THEN
        Alm_Active[37] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[37] := 0.0;
    Alm_OffDelayTmr_s[37] := 0.0;
END_IF;
IF Alm_Latched[37] AND (NOT Alm_Acked[37]) THEN
    Alm_UnackTmr_s[37] := Alm_UnackTmr_s[37] + dt_s;
    IF Alm_UnackTmr_s[37] >= 30.0 THEN
        Alm_Escalated[37] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[37] := 0.0;
END_IF;
IF Alm_Active[37] AND (Alm_Priority[37] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 38: Plenum Downdraft Velocity High H [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s >= Alm_TripPoint[38]) THEN
    Alm_OnDelayTmr_s[38] := Alm_OnDelayTmr_s[38] + dt_s;
    Alm_OffDelayTmr_s[38] := 0.0;
    IF (Alm_OnDelayTmr_s[38] >= Alm_OnDelayPreset_s[38]) AND (NOT Alm_Shelved[38]) THEN
        Alm_Active[38] := TRUE;
        Alm_Latched[38] := TRUE;
        Alm_Acked[38] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 38; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s <= (Alm_TripPoint[38] - Alm_Hysteresis[38])) THEN
    Alm_OffDelayTmr_s[38] := Alm_OffDelayTmr_s[38] + dt_s;
    Alm_OnDelayTmr_s[38] := 0.0;
    IF (Alm_OffDelayTmr_s[38] >= Alm_OffDelayPreset_s[38]) THEN
        Alm_Active[38] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[38] := 0.0;
    Alm_OffDelayTmr_s[38] := 0.0;
END_IF;
IF Alm_Latched[38] AND (NOT Alm_Acked[38]) THEN
    Alm_UnackTmr_s[38] := Alm_UnackTmr_s[38] + dt_s;
    IF Alm_UnackTmr_s[38] >= 30.0 THEN
        Alm_Escalated[38] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[38] := 0.0;
END_IF;
IF Alm_Active[38] AND (Alm_Priority[38] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 39: Plenum Downdraft Velocity Low Warning L [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s <= Alm_TripPoint[39]) THEN
    Alm_OnDelayTmr_s[39] := Alm_OnDelayTmr_s[39] + dt_s;
    Alm_OffDelayTmr_s[39] := 0.0;
    IF (Alm_OnDelayTmr_s[39] >= Alm_OnDelayPreset_s[39]) AND (NOT Alm_Shelved[39]) THEN
        Alm_Active[39] := TRUE;
        Alm_Latched[39] := TRUE;
        Alm_Acked[39] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 39;
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s >= (Alm_TripPoint[39] + Alm_Hysteresis[39])) THEN
    Alm_OffDelayTmr_s[39] := Alm_OffDelayTmr_s[39] + dt_s;
    Alm_OnDelayTmr_s[39] := 0.0;
    IF (Alm_OffDelayTmr_s[39] >= Alm_OffDelayPreset_s[39]) THEN
        Alm_Active[39] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[39] := 0.0;
    Alm_OffDelayTmr_s[39] := 0.0;
END_IF;
IF Alm_Latched[39] AND (NOT Alm_Acked[39]) THEN
    Alm_UnackTmr_s[39] := Alm_UnackTmr_s[39] + dt_s;
    IF Alm_UnackTmr_s[39] >= 30.0 THEN
        Alm_Escalated[39] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[39] := 0.0;
END_IF;
IF Alm_Active[39] AND (Alm_Priority[39] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 40: Plenum Downdraft Airflow Stoppage Trip LL [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s <= Alm_TripPoint[40]) THEN
    Alm_OnDelayTmr_s[40] := Alm_OnDelayTmr_s[40] + dt_s;
    Alm_OffDelayTmr_s[40] := 0.0;
    IF (Alm_OnDelayTmr_s[40] >= Alm_OnDelayPreset_s[40]) AND (NOT Alm_Shelved[40]) THEN
        Alm_Active[40] := TRUE;
        Alm_Latched[40] := TRUE;
        Alm_Acked[40] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 40;
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s >= (Alm_TripPoint[40] + Alm_Hysteresis[40])) THEN
    Alm_OffDelayTmr_s[40] := Alm_OffDelayTmr_s[40] + dt_s;
    Alm_OnDelayTmr_s[40] := 0.0;
    IF (Alm_OffDelayTmr_s[40] >= Alm_OffDelayPreset_s[40]) THEN
        Alm_Active[40] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[40] := 0.0;
    Alm_OffDelayTmr_s[40] := 0.0;
END_IF;
IF Alm_Latched[40] AND (NOT Alm_Acked[40]) THEN
    Alm_UnackTmr_s[40] := Alm_UnackTmr_s[40] + dt_s;
    IF Alm_UnackTmr_s[40] >= 30.0 THEN
        Alm_Escalated[40] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[40] := 0.0;
END_IF;
IF Alm_Active[40] AND (Alm_Priority[40] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 41: Booth Enclosure Thermal Runaway Trip HH [deg C] --- *)
IF (rBoothDryBulbTemp_degC >= Alm_TripPoint[41]) THEN
    Alm_OnDelayTmr_s[41] := Alm_OnDelayTmr_s[41] + dt_s;
    Alm_OffDelayTmr_s[41] := 0.0;
    IF (Alm_OnDelayTmr_s[41] >= Alm_OnDelayPreset_s[41]) AND (NOT Alm_Shelved[41]) THEN
        Alm_Active[41] := TRUE;
        Alm_Latched[41] := TRUE;
        Alm_Acked[41] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 41; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC <= (Alm_TripPoint[41] - Alm_Hysteresis[41])) THEN
    Alm_OffDelayTmr_s[41] := Alm_OffDelayTmr_s[41] + dt_s;
    Alm_OnDelayTmr_s[41] := 0.0;
    IF (Alm_OffDelayTmr_s[41] >= Alm_OffDelayPreset_s[41]) THEN
        Alm_Active[41] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[41] := 0.0;
    Alm_OffDelayTmr_s[41] := 0.0;
END_IF;
IF Alm_Latched[41] AND (NOT Alm_Acked[41]) THEN
    Alm_UnackTmr_s[41] := Alm_UnackTmr_s[41] + dt_s;
    IF Alm_UnackTmr_s[41] >= 30.0 THEN
        Alm_Escalated[41] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[41] := 0.0;
END_IF;
IF Alm_Active[41] AND (Alm_Priority[41] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 42: Booth Temperature High Warning H [deg C] --- *)
IF (rBoothDryBulbTemp_degC >= Alm_TripPoint[42]) THEN
    Alm_OnDelayTmr_s[42] := Alm_OnDelayTmr_s[42] + dt_s;
    Alm_OffDelayTmr_s[42] := 0.0;
    IF (Alm_OnDelayTmr_s[42] >= Alm_OnDelayPreset_s[42]) AND (NOT Alm_Shelved[42]) THEN
        Alm_Active[42] := TRUE;
        Alm_Latched[42] := TRUE;
        Alm_Acked[42] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 42; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC <= (Alm_TripPoint[42] - Alm_Hysteresis[42])) THEN
    Alm_OffDelayTmr_s[42] := Alm_OffDelayTmr_s[42] + dt_s;
    Alm_OnDelayTmr_s[42] := 0.0;
    IF (Alm_OffDelayTmr_s[42] >= Alm_OffDelayPreset_s[42]) THEN
        Alm_Active[42] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[42] := 0.0;
    Alm_OffDelayTmr_s[42] := 0.0;
END_IF;
IF Alm_Latched[42] AND (NOT Alm_Acked[42]) THEN
    Alm_UnackTmr_s[42] := Alm_UnackTmr_s[42] + dt_s;
    IF Alm_UnackTmr_s[42] >= 30.0 THEN
        Alm_Escalated[42] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[42] := 0.0;
END_IF;
IF Alm_Active[42] AND (Alm_Priority[42] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 43: Booth Temperature Low Warning L [deg C] --- *)
IF (rBoothDryBulbTemp_degC <= Alm_TripPoint[43]) THEN
    Alm_OnDelayTmr_s[43] := Alm_OnDelayTmr_s[43] + dt_s;
    Alm_OffDelayTmr_s[43] := 0.0;
    IF (Alm_OnDelayTmr_s[43] >= Alm_OnDelayPreset_s[43]) AND (NOT Alm_Shelved[43]) THEN
        Alm_Active[43] := TRUE;
        Alm_Latched[43] := TRUE;
        Alm_Acked[43] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 43;
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC >= (Alm_TripPoint[43] + Alm_Hysteresis[43])) THEN
    Alm_OffDelayTmr_s[43] := Alm_OffDelayTmr_s[43] + dt_s;
    Alm_OnDelayTmr_s[43] := 0.0;
    IF (Alm_OffDelayTmr_s[43] >= Alm_OffDelayPreset_s[43]) THEN
        Alm_Active[43] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[43] := 0.0;
    Alm_OffDelayTmr_s[43] := 0.0;
END_IF;
IF Alm_Latched[43] AND (NOT Alm_Acked[43]) THEN
    Alm_UnackTmr_s[43] := Alm_UnackTmr_s[43] + dt_s;
    IF Alm_UnackTmr_s[43] >= 30.0 THEN
        Alm_Escalated[43] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[43] := 0.0;
END_IF;
IF Alm_Active[43] AND (Alm_Priority[43] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 44: Booth Chilling Freeze Protection Trip LL [deg C] --- *)
IF (rBoothDryBulbTemp_degC <= Alm_TripPoint[44]) THEN
    Alm_OnDelayTmr_s[44] := Alm_OnDelayTmr_s[44] + dt_s;
    Alm_OffDelayTmr_s[44] := 0.0;
    IF (Alm_OnDelayTmr_s[44] >= Alm_OnDelayPreset_s[44]) AND (NOT Alm_Shelved[44]) THEN
        Alm_Active[44] := TRUE;
        Alm_Latched[44] := TRUE;
        Alm_Acked[44] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 44;
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC >= (Alm_TripPoint[44] + Alm_Hysteresis[44])) THEN
    Alm_OffDelayTmr_s[44] := Alm_OffDelayTmr_s[44] + dt_s;
    Alm_OnDelayTmr_s[44] := 0.0;
    IF (Alm_OffDelayTmr_s[44] >= Alm_OffDelayPreset_s[44]) THEN
        Alm_Active[44] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[44] := 0.0;
    Alm_OffDelayTmr_s[44] := 0.0;
END_IF;
IF Alm_Latched[44] AND (NOT Alm_Acked[44]) THEN
    Alm_UnackTmr_s[44] := Alm_UnackTmr_s[44] + dt_s;
    IF Alm_UnackTmr_s[44] >= 30.0 THEN
        Alm_Escalated[44] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[44] := 0.0;
END_IF;
IF Alm_Active[44] AND (Alm_Priority[44] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 45: Booth High Humidity Paint Sagging Warning HH [%RH] --- *)
IF (rBoothRelativeHumidity_Pct >= Alm_TripPoint[45]) THEN
    Alm_OnDelayTmr_s[45] := Alm_OnDelayTmr_s[45] + dt_s;
    Alm_OffDelayTmr_s[45] := 0.0;
    IF (Alm_OnDelayTmr_s[45] >= Alm_OnDelayPreset_s[45]) AND (NOT Alm_Shelved[45]) THEN
        Alm_Active[45] := TRUE;
        Alm_Latched[45] := TRUE;
        Alm_Acked[45] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 45; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct <= (Alm_TripPoint[45] - Alm_Hysteresis[45])) THEN
    Alm_OffDelayTmr_s[45] := Alm_OffDelayTmr_s[45] + dt_s;
    Alm_OnDelayTmr_s[45] := 0.0;
    IF (Alm_OffDelayTmr_s[45] >= Alm_OffDelayPreset_s[45]) THEN
        Alm_Active[45] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[45] := 0.0;
    Alm_OffDelayTmr_s[45] := 0.0;
END_IF;
IF Alm_Latched[45] AND (NOT Alm_Acked[45]) THEN
    Alm_UnackTmr_s[45] := Alm_UnackTmr_s[45] + dt_s;
    IF Alm_UnackTmr_s[45] >= 30.0 THEN
        Alm_Escalated[45] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[45] := 0.0;
END_IF;
IF Alm_Active[45] AND (Alm_Priority[45] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 46: Booth Relative Humidity High Warning H [%RH] --- *)
IF (rBoothRelativeHumidity_Pct >= Alm_TripPoint[46]) THEN
    Alm_OnDelayTmr_s[46] := Alm_OnDelayTmr_s[46] + dt_s;
    Alm_OffDelayTmr_s[46] := 0.0;
    IF (Alm_OnDelayTmr_s[46] >= Alm_OnDelayPreset_s[46]) AND (NOT Alm_Shelved[46]) THEN
        Alm_Active[46] := TRUE;
        Alm_Latched[46] := TRUE;
        Alm_Acked[46] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 46; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct <= (Alm_TripPoint[46] - Alm_Hysteresis[46])) THEN
    Alm_OffDelayTmr_s[46] := Alm_OffDelayTmr_s[46] + dt_s;
    Alm_OnDelayTmr_s[46] := 0.0;
    IF (Alm_OffDelayTmr_s[46] >= Alm_OffDelayPreset_s[46]) THEN
        Alm_Active[46] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[46] := 0.0;
    Alm_OffDelayTmr_s[46] := 0.0;
END_IF;
IF Alm_Latched[46] AND (NOT Alm_Acked[46]) THEN
    Alm_UnackTmr_s[46] := Alm_UnackTmr_s[46] + dt_s;
    IF Alm_UnackTmr_s[46] >= 30.0 THEN
        Alm_Escalated[46] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[46] := 0.0;
END_IF;
IF Alm_Active[46] AND (Alm_Priority[46] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 47: Booth Relative Humidity Low Warning L [%RH] --- *)
IF (rBoothRelativeHumidity_Pct <= Alm_TripPoint[47]) THEN
    Alm_OnDelayTmr_s[47] := Alm_OnDelayTmr_s[47] + dt_s;
    Alm_OffDelayTmr_s[47] := 0.0;
    IF (Alm_OnDelayTmr_s[47] >= Alm_OnDelayPreset_s[47]) AND (NOT Alm_Shelved[47]) THEN
        Alm_Active[47] := TRUE;
        Alm_Latched[47] := TRUE;
        Alm_Acked[47] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 47;
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct >= (Alm_TripPoint[47] + Alm_Hysteresis[47])) THEN
    Alm_OffDelayTmr_s[47] := Alm_OffDelayTmr_s[47] + dt_s;
    Alm_OnDelayTmr_s[47] := 0.0;
    IF (Alm_OffDelayTmr_s[47] >= Alm_OffDelayPreset_s[47]) THEN
        Alm_Active[47] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[47] := 0.0;
    Alm_OffDelayTmr_s[47] := 0.0;
END_IF;
IF Alm_Latched[47] AND (NOT Alm_Acked[47]) THEN
    Alm_UnackTmr_s[47] := Alm_UnackTmr_s[47] + dt_s;
    IF Alm_UnackTmr_s[47] >= 30.0 THEN
        Alm_Escalated[47] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[47] := 0.0;
END_IF;
IF Alm_Active[47] AND (Alm_Priority[47] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 48: Booth Low Humidity Solvent Flash Trip LL [%RH] --- *)
IF (rBoothRelativeHumidity_Pct <= Alm_TripPoint[48]) THEN
    Alm_OnDelayTmr_s[48] := Alm_OnDelayTmr_s[48] + dt_s;
    Alm_OffDelayTmr_s[48] := 0.0;
    IF (Alm_OnDelayTmr_s[48] >= Alm_OnDelayPreset_s[48]) AND (NOT Alm_Shelved[48]) THEN
        Alm_Active[48] := TRUE;
        Alm_Latched[48] := TRUE;
        Alm_Acked[48] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 48;
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct >= (Alm_TripPoint[48] + Alm_Hysteresis[48])) THEN
    Alm_OffDelayTmr_s[48] := Alm_OffDelayTmr_s[48] + dt_s;
    Alm_OnDelayTmr_s[48] := 0.0;
    IF (Alm_OffDelayTmr_s[48] >= Alm_OffDelayPreset_s[48]) THEN
        Alm_Active[48] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[48] := 0.0;
    Alm_OffDelayTmr_s[48] := 0.0;
END_IF;
IF Alm_Latched[48] AND (NOT Alm_Acked[48]) THEN
    Alm_UnackTmr_s[48] := Alm_UnackTmr_s[48] + dt_s;
    IF Alm_UnackTmr_s[48] >= 30.0 THEN
        Alm_Escalated[48] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[48] := 0.0;
END_IF;
IF Alm_Active[48] AND (Alm_Priority[48] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 49: Solvent Purge Line Overpressure Trip HH [bar] --- *)
IF (rSolventPurgeSupplyPress_bar >= Alm_TripPoint[49]) THEN
    Alm_OnDelayTmr_s[49] := Alm_OnDelayTmr_s[49] + dt_s;
    Alm_OffDelayTmr_s[49] := 0.0;
    IF (Alm_OnDelayTmr_s[49] >= Alm_OnDelayPreset_s[49]) AND (NOT Alm_Shelved[49]) THEN
        Alm_Active[49] := TRUE;
        Alm_Latched[49] := TRUE;
        Alm_Acked[49] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 49; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar <= (Alm_TripPoint[49] - Alm_Hysteresis[49])) THEN
    Alm_OffDelayTmr_s[49] := Alm_OffDelayTmr_s[49] + dt_s;
    Alm_OnDelayTmr_s[49] := 0.0;
    IF (Alm_OffDelayTmr_s[49] >= Alm_OffDelayPreset_s[49]) THEN
        Alm_Active[49] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[49] := 0.0;
    Alm_OffDelayTmr_s[49] := 0.0;
END_IF;
IF Alm_Latched[49] AND (NOT Alm_Acked[49]) THEN
    Alm_UnackTmr_s[49] := Alm_UnackTmr_s[49] + dt_s;
    IF Alm_UnackTmr_s[49] >= 30.0 THEN
        Alm_Escalated[49] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[49] := 0.0;
END_IF;
IF Alm_Active[49] AND (Alm_Priority[49] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 50: Solvent Purge Pressure High Warning H [bar] --- *)
IF (rSolventPurgeSupplyPress_bar >= Alm_TripPoint[50]) THEN
    Alm_OnDelayTmr_s[50] := Alm_OnDelayTmr_s[50] + dt_s;
    Alm_OffDelayTmr_s[50] := 0.0;
    IF (Alm_OnDelayTmr_s[50] >= Alm_OnDelayPreset_s[50]) AND (NOT Alm_Shelved[50]) THEN
        Alm_Active[50] := TRUE;
        Alm_Latched[50] := TRUE;
        Alm_Acked[50] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 50; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar <= (Alm_TripPoint[50] - Alm_Hysteresis[50])) THEN
    Alm_OffDelayTmr_s[50] := Alm_OffDelayTmr_s[50] + dt_s;
    Alm_OnDelayTmr_s[50] := 0.0;
    IF (Alm_OffDelayTmr_s[50] >= Alm_OffDelayPreset_s[50]) THEN
        Alm_Active[50] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[50] := 0.0;
    Alm_OffDelayTmr_s[50] := 0.0;
END_IF;
IF Alm_Latched[50] AND (NOT Alm_Acked[50]) THEN
    Alm_UnackTmr_s[50] := Alm_UnackTmr_s[50] + dt_s;
    IF Alm_UnackTmr_s[50] >= 30.0 THEN
        Alm_Escalated[50] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[50] := 0.0;
END_IF;
IF Alm_Active[50] AND (Alm_Priority[50] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 51: Solvent Purge Pressure Low Warning L [bar] --- *)
IF (rSolventPurgeSupplyPress_bar <= Alm_TripPoint[51]) THEN
    Alm_OnDelayTmr_s[51] := Alm_OnDelayTmr_s[51] + dt_s;
    Alm_OffDelayTmr_s[51] := 0.0;
    IF (Alm_OnDelayTmr_s[51] >= Alm_OnDelayPreset_s[51]) AND (NOT Alm_Shelved[51]) THEN
        Alm_Active[51] := TRUE;
        Alm_Latched[51] := TRUE;
        Alm_Acked[51] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 51;
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar >= (Alm_TripPoint[51] + Alm_Hysteresis[51])) THEN
    Alm_OffDelayTmr_s[51] := Alm_OffDelayTmr_s[51] + dt_s;
    Alm_OnDelayTmr_s[51] := 0.0;
    IF (Alm_OffDelayTmr_s[51] >= Alm_OffDelayPreset_s[51]) THEN
        Alm_Active[51] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[51] := 0.0;
    Alm_OffDelayTmr_s[51] := 0.0;
END_IF;
IF Alm_Latched[51] AND (NOT Alm_Acked[51]) THEN
    Alm_UnackTmr_s[51] := Alm_UnackTmr_s[51] + dt_s;
    IF Alm_UnackTmr_s[51] >= 30.0 THEN
        Alm_Escalated[51] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[51] := 0.0;
END_IF;
IF Alm_Active[51] AND (Alm_Priority[51] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 52: Solvent Purge Flow Loss Trip LL [bar] --- *)
IF (rSolventPurgeSupplyPress_bar <= Alm_TripPoint[52]) THEN
    Alm_OnDelayTmr_s[52] := Alm_OnDelayTmr_s[52] + dt_s;
    Alm_OffDelayTmr_s[52] := 0.0;
    IF (Alm_OnDelayTmr_s[52] >= Alm_OnDelayPreset_s[52]) AND (NOT Alm_Shelved[52]) THEN
        Alm_Active[52] := TRUE;
        Alm_Latched[52] := TRUE;
        Alm_Acked[52] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 52;
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar >= (Alm_TripPoint[52] + Alm_Hysteresis[52])) THEN
    Alm_OffDelayTmr_s[52] := Alm_OffDelayTmr_s[52] + dt_s;
    Alm_OnDelayTmr_s[52] := 0.0;
    IF (Alm_OffDelayTmr_s[52] >= Alm_OffDelayPreset_s[52]) THEN
        Alm_Active[52] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[52] := 0.0;
    Alm_OffDelayTmr_s[52] := 0.0;
END_IF;
IF Alm_Latched[52] AND (NOT Alm_Acked[52]) THEN
    Alm_UnackTmr_s[52] := Alm_UnackTmr_s[52] + dt_s;
    IF Alm_UnackTmr_s[52] >= 30.0 THEN
        Alm_Escalated[52] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[52] := 0.0;
END_IF;
IF Alm_Active[52] AND (Alm_Priority[52] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 53: Spindle Unbalance Destruction Trip HH [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s >= Alm_TripPoint[53]) THEN
    Alm_OnDelayTmr_s[53] := Alm_OnDelayTmr_s[53] + dt_s;
    Alm_OffDelayTmr_s[53] := 0.0;
    IF (Alm_OnDelayTmr_s[53] >= Alm_OnDelayPreset_s[53]) AND (NOT Alm_Shelved[53]) THEN
        Alm_Active[53] := TRUE;
        Alm_Latched[53] := TRUE;
        Alm_Acked[53] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 53; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s <= (Alm_TripPoint[53] - Alm_Hysteresis[53])) THEN
    Alm_OffDelayTmr_s[53] := Alm_OffDelayTmr_s[53] + dt_s;
    Alm_OnDelayTmr_s[53] := 0.0;
    IF (Alm_OffDelayTmr_s[53] >= Alm_OffDelayPreset_s[53]) THEN
        Alm_Active[53] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[53] := 0.0;
    Alm_OffDelayTmr_s[53] := 0.0;
END_IF;
IF Alm_Latched[53] AND (NOT Alm_Acked[53]) THEN
    Alm_UnackTmr_s[53] := Alm_UnackTmr_s[53] + dt_s;
    IF Alm_UnackTmr_s[53] >= 30.0 THEN
        Alm_Escalated[53] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[53] := 0.0;
END_IF;
IF Alm_Active[53] AND (Alm_Priority[53] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 54: Spindle Vibration High Severity Warning H [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s >= Alm_TripPoint[54]) THEN
    Alm_OnDelayTmr_s[54] := Alm_OnDelayTmr_s[54] + dt_s;
    Alm_OffDelayTmr_s[54] := 0.0;
    IF (Alm_OnDelayTmr_s[54] >= Alm_OnDelayPreset_s[54]) AND (NOT Alm_Shelved[54]) THEN
        Alm_Active[54] := TRUE;
        Alm_Latched[54] := TRUE;
        Alm_Acked[54] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 54; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s <= (Alm_TripPoint[54] - Alm_Hysteresis[54])) THEN
    Alm_OffDelayTmr_s[54] := Alm_OffDelayTmr_s[54] + dt_s;
    Alm_OnDelayTmr_s[54] := 0.0;
    IF (Alm_OffDelayTmr_s[54] >= Alm_OffDelayPreset_s[54]) THEN
        Alm_Active[54] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[54] := 0.0;
    Alm_OffDelayTmr_s[54] := 0.0;
END_IF;
IF Alm_Latched[54] AND (NOT Alm_Acked[54]) THEN
    Alm_UnackTmr_s[54] := Alm_UnackTmr_s[54] + dt_s;
    IF Alm_UnackTmr_s[54] >= 30.0 THEN
        Alm_Escalated[54] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[54] := 0.0;
END_IF;
IF Alm_Active[54] AND (Alm_Priority[54] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 55: Spindle Low Baseline Vibration Diagnostic L [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s <= Alm_TripPoint[55]) THEN
    Alm_OnDelayTmr_s[55] := Alm_OnDelayTmr_s[55] + dt_s;
    Alm_OffDelayTmr_s[55] := 0.0;
    IF (Alm_OnDelayTmr_s[55] >= Alm_OnDelayPreset_s[55]) AND (NOT Alm_Shelved[55]) THEN
        Alm_Active[55] := TRUE;
        Alm_Latched[55] := TRUE;
        Alm_Acked[55] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 55;
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s >= (Alm_TripPoint[55] + Alm_Hysteresis[55])) THEN
    Alm_OffDelayTmr_s[55] := Alm_OffDelayTmr_s[55] + dt_s;
    Alm_OnDelayTmr_s[55] := 0.0;
    IF (Alm_OffDelayTmr_s[55] >= Alm_OffDelayPreset_s[55]) THEN
        Alm_Active[55] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[55] := 0.0;
    Alm_OffDelayTmr_s[55] := 0.0;
END_IF;
IF Alm_Latched[55] AND (NOT Alm_Acked[55]) THEN
    Alm_UnackTmr_s[55] := Alm_UnackTmr_s[55] + dt_s;
    IF Alm_UnackTmr_s[55] >= 30.0 THEN
        Alm_Escalated[55] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[55] := 0.0;
END_IF;
IF Alm_Active[55] AND (Alm_Priority[55] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 56: Spindle Sensor Detachment Fault LL [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s <= Alm_TripPoint[56]) THEN
    Alm_OnDelayTmr_s[56] := Alm_OnDelayTmr_s[56] + dt_s;
    Alm_OffDelayTmr_s[56] := 0.0;
    IF (Alm_OnDelayTmr_s[56] >= Alm_OnDelayPreset_s[56]) AND (NOT Alm_Shelved[56]) THEN
        Alm_Active[56] := TRUE;
        Alm_Latched[56] := TRUE;
        Alm_Acked[56] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 56;
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s >= (Alm_TripPoint[56] + Alm_Hysteresis[56])) THEN
    Alm_OffDelayTmr_s[56] := Alm_OffDelayTmr_s[56] + dt_s;
    Alm_OnDelayTmr_s[56] := 0.0;
    IF (Alm_OffDelayTmr_s[56] >= Alm_OffDelayPreset_s[56]) THEN
        Alm_Active[56] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[56] := 0.0;
    Alm_OffDelayTmr_s[56] := 0.0;
END_IF;
IF Alm_Latched[56] AND (NOT Alm_Acked[56]) THEN
    Alm_UnackTmr_s[56] := Alm_UnackTmr_s[56] + dt_s;
    IF Alm_UnackTmr_s[56] >= 30.0 THEN
        Alm_Escalated[56] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[56] := 0.0;
END_IF;
IF Alm_Active[56] AND (Alm_Priority[56] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 57: Panel Collision Imminent Emergency Trip HH [mm] --- *)
IF (rTargetPanelDistance_mm >= Alm_TripPoint[57]) THEN
    Alm_OnDelayTmr_s[57] := Alm_OnDelayTmr_s[57] + dt_s;
    Alm_OffDelayTmr_s[57] := 0.0;
    IF (Alm_OnDelayTmr_s[57] >= Alm_OnDelayPreset_s[57]) AND (NOT Alm_Shelved[57]) THEN
        Alm_Active[57] := TRUE;
        Alm_Latched[57] := TRUE;
        Alm_Acked[57] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 57; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm <= (Alm_TripPoint[57] - Alm_Hysteresis[57])) THEN
    Alm_OffDelayTmr_s[57] := Alm_OffDelayTmr_s[57] + dt_s;
    Alm_OnDelayTmr_s[57] := 0.0;
    IF (Alm_OffDelayTmr_s[57] >= Alm_OffDelayPreset_s[57]) THEN
        Alm_Active[57] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[57] := 0.0;
    Alm_OffDelayTmr_s[57] := 0.0;
END_IF;
IF Alm_Latched[57] AND (NOT Alm_Acked[57]) THEN
    Alm_UnackTmr_s[57] := Alm_UnackTmr_s[57] + dt_s;
    IF Alm_UnackTmr_s[57] >= 30.0 THEN
        Alm_Escalated[57] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[57] := 0.0;
END_IF;
IF Alm_Active[57] AND (Alm_Priority[57] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 58: Panel Distance Greater than Optimal H [mm] --- *)
IF (rTargetPanelDistance_mm >= Alm_TripPoint[58]) THEN
    Alm_OnDelayTmr_s[58] := Alm_OnDelayTmr_s[58] + dt_s;
    Alm_OffDelayTmr_s[58] := 0.0;
    IF (Alm_OnDelayTmr_s[58] >= Alm_OnDelayPreset_s[58]) AND (NOT Alm_Shelved[58]) THEN
        Alm_Active[58] := TRUE;
        Alm_Latched[58] := TRUE;
        Alm_Acked[58] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 58; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm <= (Alm_TripPoint[58] - Alm_Hysteresis[58])) THEN
    Alm_OffDelayTmr_s[58] := Alm_OffDelayTmr_s[58] + dt_s;
    Alm_OnDelayTmr_s[58] := 0.0;
    IF (Alm_OffDelayTmr_s[58] >= Alm_OffDelayPreset_s[58]) THEN
        Alm_Active[58] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[58] := 0.0;
    Alm_OffDelayTmr_s[58] := 0.0;
END_IF;
IF Alm_Latched[58] AND (NOT Alm_Acked[58]) THEN
    Alm_UnackTmr_s[58] := Alm_UnackTmr_s[58] + dt_s;
    IF Alm_UnackTmr_s[58] >= 30.0 THEN
        Alm_Escalated[58] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[58] := 0.0;
END_IF;
IF Alm_Active[58] AND (Alm_Priority[58] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 59: Panel Proximity Warning Zone L [mm] --- *)
IF (rTargetPanelDistance_mm <= Alm_TripPoint[59]) THEN
    Alm_OnDelayTmr_s[59] := Alm_OnDelayTmr_s[59] + dt_s;
    Alm_OffDelayTmr_s[59] := 0.0;
    IF (Alm_OnDelayTmr_s[59] >= Alm_OnDelayPreset_s[59]) AND (NOT Alm_Shelved[59]) THEN
        Alm_Active[59] := TRUE;
        Alm_Latched[59] := TRUE;
        Alm_Acked[59] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 59;
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm >= (Alm_TripPoint[59] + Alm_Hysteresis[59])) THEN
    Alm_OffDelayTmr_s[59] := Alm_OffDelayTmr_s[59] + dt_s;
    Alm_OnDelayTmr_s[59] := 0.0;
    IF (Alm_OffDelayTmr_s[59] >= Alm_OffDelayPreset_s[59]) THEN
        Alm_Active[59] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[59] := 0.0;
    Alm_OffDelayTmr_s[59] := 0.0;
END_IF;
IF Alm_Latched[59] AND (NOT Alm_Acked[59]) THEN
    Alm_UnackTmr_s[59] := Alm_UnackTmr_s[59] + dt_s;
    IF Alm_UnackTmr_s[59] >= 30.0 THEN
        Alm_Escalated[59] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[59] := 0.0;
END_IF;
IF Alm_Active[59] AND (Alm_Priority[59] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 60: Panel Crash Avoidance E-Stop Trip LL [mm] --- *)
IF (rTargetPanelDistance_mm <= Alm_TripPoint[60]) THEN
    Alm_OnDelayTmr_s[60] := Alm_OnDelayTmr_s[60] + dt_s;
    Alm_OffDelayTmr_s[60] := 0.0;
    IF (Alm_OnDelayTmr_s[60] >= Alm_OnDelayPreset_s[60]) AND (NOT Alm_Shelved[60]) THEN
        Alm_Active[60] := TRUE;
        Alm_Latched[60] := TRUE;
        Alm_Acked[60] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 60;
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm >= (Alm_TripPoint[60] + Alm_Hysteresis[60])) THEN
    Alm_OffDelayTmr_s[60] := Alm_OffDelayTmr_s[60] + dt_s;
    Alm_OnDelayTmr_s[60] := 0.0;
    IF (Alm_OffDelayTmr_s[60] >= Alm_OffDelayPreset_s[60]) THEN
        Alm_Active[60] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[60] := 0.0;
    Alm_OffDelayTmr_s[60] := 0.0;
END_IF;
IF Alm_Latched[60] AND (NOT Alm_Acked[60]) THEN
    Alm_UnackTmr_s[60] := Alm_UnackTmr_s[60] + dt_s;
    IF Alm_UnackTmr_s[60] >= 30.0 THEN
        Alm_Escalated[60] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[60] := 0.0;
END_IF;
IF Alm_Active[60] AND (Alm_Priority[60] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 61: Solvent Vapor Explosive Mixture Trip HH [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL >= Alm_TripPoint[61]) THEN
    Alm_OnDelayTmr_s[61] := Alm_OnDelayTmr_s[61] + dt_s;
    Alm_OffDelayTmr_s[61] := 0.0;
    IF (Alm_OnDelayTmr_s[61] >= Alm_OnDelayPreset_s[61]) AND (NOT Alm_Shelved[61]) THEN
        Alm_Active[61] := TRUE;
        Alm_Latched[61] := TRUE;
        Alm_Acked[61] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 61; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL <= (Alm_TripPoint[61] - Alm_Hysteresis[61])) THEN
    Alm_OffDelayTmr_s[61] := Alm_OffDelayTmr_s[61] + dt_s;
    Alm_OnDelayTmr_s[61] := 0.0;
    IF (Alm_OffDelayTmr_s[61] >= Alm_OffDelayPreset_s[61]) THEN
        Alm_Active[61] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[61] := 0.0;
    Alm_OffDelayTmr_s[61] := 0.0;
END_IF;
IF Alm_Latched[61] AND (NOT Alm_Acked[61]) THEN
    Alm_UnackTmr_s[61] := Alm_UnackTmr_s[61] + dt_s;
    IF Alm_UnackTmr_s[61] >= 30.0 THEN
        Alm_Escalated[61] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[61] := 0.0;
END_IF;
IF Alm_Active[61] AND (Alm_Priority[61] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 62: Solvent Vapor High Warning H [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL >= Alm_TripPoint[62]) THEN
    Alm_OnDelayTmr_s[62] := Alm_OnDelayTmr_s[62] + dt_s;
    Alm_OffDelayTmr_s[62] := 0.0;
    IF (Alm_OnDelayTmr_s[62] >= Alm_OnDelayPreset_s[62]) AND (NOT Alm_Shelved[62]) THEN
        Alm_Active[62] := TRUE;
        Alm_Latched[62] := TRUE;
        Alm_Acked[62] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 62; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL <= (Alm_TripPoint[62] - Alm_Hysteresis[62])) THEN
    Alm_OffDelayTmr_s[62] := Alm_OffDelayTmr_s[62] + dt_s;
    Alm_OnDelayTmr_s[62] := 0.0;
    IF (Alm_OffDelayTmr_s[62] >= Alm_OffDelayPreset_s[62]) THEN
        Alm_Active[62] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[62] := 0.0;
    Alm_OffDelayTmr_s[62] := 0.0;
END_IF;
IF Alm_Latched[62] AND (NOT Alm_Acked[62]) THEN
    Alm_UnackTmr_s[62] := Alm_UnackTmr_s[62] + dt_s;
    IF Alm_UnackTmr_s[62] >= 30.0 THEN
        Alm_Escalated[62] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[62] := 0.0;
END_IF;
IF Alm_Active[62] AND (Alm_Priority[62] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 63: Solvent Vapor Drift Above Baseline L [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL <= Alm_TripPoint[63]) THEN
    Alm_OnDelayTmr_s[63] := Alm_OnDelayTmr_s[63] + dt_s;
    Alm_OffDelayTmr_s[63] := 0.0;
    IF (Alm_OnDelayTmr_s[63] >= Alm_OnDelayPreset_s[63]) AND (NOT Alm_Shelved[63]) THEN
        Alm_Active[63] := TRUE;
        Alm_Latched[63] := TRUE;
        Alm_Acked[63] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 63;
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL >= (Alm_TripPoint[63] + Alm_Hysteresis[63])) THEN
    Alm_OffDelayTmr_s[63] := Alm_OffDelayTmr_s[63] + dt_s;
    Alm_OnDelayTmr_s[63] := 0.0;
    IF (Alm_OffDelayTmr_s[63] >= Alm_OffDelayPreset_s[63]) THEN
        Alm_Active[63] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[63] := 0.0;
    Alm_OffDelayTmr_s[63] := 0.0;
END_IF;
IF Alm_Latched[63] AND (NOT Alm_Acked[63]) THEN
    Alm_UnackTmr_s[63] := Alm_UnackTmr_s[63] + dt_s;
    IF Alm_UnackTmr_s[63] >= 30.0 THEN
        Alm_Escalated[63] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[63] := 0.0;
END_IF;
IF Alm_Active[63] AND (Alm_Priority[63] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 64: LEL Gas Sniffer Sensor Zero Fail LL [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL <= Alm_TripPoint[64]) THEN
    Alm_OnDelayTmr_s[64] := Alm_OnDelayTmr_s[64] + dt_s;
    Alm_OffDelayTmr_s[64] := 0.0;
    IF (Alm_OnDelayTmr_s[64] >= Alm_OnDelayPreset_s[64]) AND (NOT Alm_Shelved[64]) THEN
        Alm_Active[64] := TRUE;
        Alm_Latched[64] := TRUE;
        Alm_Acked[64] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 64;
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL >= (Alm_TripPoint[64] + Alm_Hysteresis[64])) THEN
    Alm_OffDelayTmr_s[64] := Alm_OffDelayTmr_s[64] + dt_s;
    Alm_OnDelayTmr_s[64] := 0.0;
    IF (Alm_OffDelayTmr_s[64] >= Alm_OffDelayPreset_s[64]) THEN
        Alm_Active[64] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[64] := 0.0;
    Alm_OffDelayTmr_s[64] := 0.0;
END_IF;
IF Alm_Latched[64] AND (NOT Alm_Acked[64]) THEN
    Alm_UnackTmr_s[64] := Alm_UnackTmr_s[64] + dt_s;
    IF Alm_UnackTmr_s[64] >= 30.0 THEN
        Alm_Escalated[64] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[64] := 0.0;
END_IF;
IF Alm_Active[64] AND (Alm_Priority[64] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* =================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(*          HIGH-SPEED MICRO-SPARK ARC QUENCHING, SKID GROUNDING LOOP & EXPLOSION-PROOF TRIPS       *)
(* =================================================================================================== *)

(* SIF 01: Dual-Channel Emergency Stop & Enclosure Access Gate Cross-Monitoring *)
IF (NOT bEmergencyStopDualCh_NC) OR (NOT bSafetyGateInterlock_NC) THEN
    bSafetyTripInterlockOpen := TRUE;
    rCmd_HighVoltageReference_kV := 0.0;    (* Immediate High-Voltage De-Energization *)
    rCmd_DosingServoPumpSpeed_rpm := 0.0;   (* Immediate Paint Flow Cutoff *)
    rCmd_TurbineDriveAirValve_bar := 0.0;   (* Immediate Spindle Drive Air Cutoff *)
    rCmd_TurbineBrakingAirValve_bar := 5.0; (* Full Dynamic Braking Counter-Thrust *)
END_IF;

(* SIF 02: High-Speed Micro-Spark Pre-Arc Quenching Circuit (< 150 us Reaction Time) *)
(* Detect Pre-Discharge Ionization Current Surge or Critical di/dt Slew *)
IF (rHighVoltageSparkRate_di_dt > 12.5) OR (rElectrostaticCurrent_uA > 225.0) THEN
    bSif_ThyristorCrowbarFired := TRUE;
    bSparkArcQuenchTriggered := TRUE;
    rCmd_HighVoltageReference_kV := 0.0; (* Thyristor Short to Earth *)
    rSif_ArcQuenchRecoveryTimer_s := 0.0;
END_IF;

(* Micro-Spark Recovery Holdoff Timer *)
IF bSif_ThyristorCrowbarFired THEN
    rSif_ArcQuenchRecoveryTimer_s := rSif_ArcQuenchRecoveryTimer_s + dt_s;
    IF rSif_ArcQuenchRecoveryTimer_s >= 0.250 THEN
        (* Recover High-Voltage After 250ms Spark Suppression Window *)
        bSif_ThyristorCrowbarFired := FALSE;
        bSparkArcQuenchTriggered := FALSE;
        rSif_ArcQuenchRecoveryTimer_s := 0.0;
    END_IF;
END_IF;

(* SIF 03: Vehicle Chassis Grounding Dedicated Impedance Loop Interlock (< 10 Ohm) *)
IF (rSkidGroundResistance_Ohm > 10.0) OR (NOT bSkidGroundClampVerified) THEN
    bSif_SkidGroundImpedanceFault := TRUE;
    bSafetyTripInterlockOpen := TRUE;
    rCmd_HighVoltageReference_kV := 0.0; (* Inhibit Electrostatics on Floating Car Body *)
ELSE
    bSif_SkidGroundImpedanceFault := FALSE;
END_IF;

(* SIF 04: Aerostatic Porous Air Bearing Supply Pressure Interlock (Prevent Metal Seizure) *)
IF rBearingAirSupplyPress_bar < 4.8 THEN
    bSafetyTripInterlockOpen := TRUE;
    rCmd_TurbineDriveAirValve_bar := 0.0;
    rCmd_TurbineBrakingAirValve_bar := 5.0;
    rCmd_DosingServoPumpSpeed_rpm := 0.0;
END_IF;

(* SIF 05: Combustible Solvent Vapor Explosion-Proof Interlock (> 20% LEL) *)
IF rLelVaporConcentration_PctLEL > 20.0 THEN
    bSif_CombustibleVaporTrip := TRUE;
    bSafetyTripInterlockOpen := TRUE;
    rCmd_HighVoltageReference_kV := 0.0;
    rCmd_DosingServoPumpSpeed_rpm := 0.0;
    rCmd_BoothDowndraftFanVfd_Hz := 60.0; (* Maximum Exhaust Ventilation Purge *)
ELSE
    bSif_CombustibleVaporTrip := FALSE;
END_IF;

(* SIF 06: Purge Funnel Docking Safety Position *)
IF bColorChangeCycleActive AND (NOT bPurgeDockPositionEngaged) THEN
    bSif_PurgeDockMismatch := TRUE;
    bCmd_SolventFlushValve := FALSE; (* Inhibit Solvent Discharge Outside Dock *)
    bCmd_ChopAirPulseValve := FALSE;
ELSE
    bSif_PurgeDockMismatch := FALSE;
END_IF;

(* =================================================================================================== *)
(* PHASE 7: ROLLING 50-PANEL STATISTICAL PROCESS CONTROL (SPC Cp / Cpk) & BIT-PACKED TELEMETRY         *)
(* =================================================================================================== *)

(* Register Sample into 50-Panel Circular FIFO on Coating Completion Edge *)
IF (ePackMLCurrentState = 5) AND (ePackMLPreviousState = 4) THEN
    spc_Buffer_WetFilm[nSpc_BufferIndex] := rEst_WetFilmThickness_um;
    spc_Buffer_FlowRate[nSpc_BufferIndex] := rVoted_PaintFlow_cc_min;
    spc_Buffer_TurbineSpeed[nSpc_BufferIndex] := rVoted_TurbineSpeed_rpm;
    nSpc_BufferIndex := nSpc_BufferIndex + 1;
    IF nSpc_BufferIndex > 50 THEN
        nSpc_BufferIndex := 1; (* Wrap Around Circular Pointer *)
    END_IF;
    IF nSpc_SampleCount < 50 THEN
        nSpc_SampleCount := nSpc_SampleCount + 1;
    END_IF;
END_IF;

(* Compute 50-Panel Rolling Statistical Mean *)
rSpc_SumAccum := 0.0;
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[1];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[2];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[3];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[4];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[5];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[6];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[7];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[8];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[9];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[10];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[11];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[12];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[13];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[14];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[15];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[16];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[17];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[18];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[19];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[20];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[21];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[22];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[23];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[24];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[25];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[26];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[27];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[28];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[29];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[30];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[31];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[32];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[33];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[34];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[35];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[36];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[37];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[38];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[39];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[40];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[41];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[42];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[43];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[44];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[45];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[46];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[47];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[48];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[49];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[50];
rSpc_WetFilmMean_um := rSpc_SumAccum / 50.0;

(* Compute 50-Panel Second-Moment Sample Variance *)
rSpc_VarianceAccum := 0.0;
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[1] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[1] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[2] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[2] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[3] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[3] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[4] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[4] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[5] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[5] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[6] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[6] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[7] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[7] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[8] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[8] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[9] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[9] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[10] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[10] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[11] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[11] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[12] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[12] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[13] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[13] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[14] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[14] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[15] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[15] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[16] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[16] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[17] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[17] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[18] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[18] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[19] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[19] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[20] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[20] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[21] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[21] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[22] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[22] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[23] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[23] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[24] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[24] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[25] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[25] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[26] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[26] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[27] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[27] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[28] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[28] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[29] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[29] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[30] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[30] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[31] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[31] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[32] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[32] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[33] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[33] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[34] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[34] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[35] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[35] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[36] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[36] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[37] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[37] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[38] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[38] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[39] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[39] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[40] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[40] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[41] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[41] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[42] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[42] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[43] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[43] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[44] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[44] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[45] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[45] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[46] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[46] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[47] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[47] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[48] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[48] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[49] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[49] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[50] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[50] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum / 49.0;

(* Newton-Raphson 4th-Order Square Root Approximation for Standard Deviation *)
IF rSpc_VarianceAccum > 0.0001 THEN
    rSpc_WetFilmSigma_um := rSpc_VarianceAccum * 0.5; (* Initial Guess *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 1 *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 2 *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 3 *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 4 *)
ELSE
    rSpc_WetFilmSigma_um := 0.01;
END_IF;

(* Process Capability Metrics (Cp and Cpk) *)
IF rSpc_WetFilmSigma_um > 0.005 THEN
    rSpc_CapabilityCp := (rSpc_Usl_WetFilm_um - rSpc_Lsl_WetFilm_um) / (6.0 * rSpc_WetFilmSigma_um);
    (* Cpk Evaluation: Minimum of Upper and Lower Capability Tails *)
    IF (rSpc_Usl_WetFilm_um - rSpc_WetFilmMean_um) < (rSpc_WetFilmMean_um - rSpc_Lsl_WetFilm_um) THEN
        rSpc_CapabilityCpk := (rSpc_Usl_WetFilm_um - rSpc_WetFilmMean_um) / (3.0 * rSpc_WetFilmSigma_um);
    ELSE
        rSpc_CapabilityCpk := (rSpc_WetFilmMean_um - rSpc_Lsl_WetFilm_um) / (3.0 * rSpc_WetFilmSigma_um);
    END_IF;
ELSE
    rSpc_CapabilityCp := 2.0;
    rSpc_CapabilityCpk := 2.0;
END_IF;

(* ==================== 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS ==================== *)
dwTelemetryStatus_Word1 := 16#00000000;
IF bSupervisoryEnable            THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000001; END_IF;
IF bAutoModePermissive           THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000002; END_IF;
IF bSystemReadyToPaint           THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000004; END_IF;
IF bElectrostaticActive          THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000008; END_IF;
IF bSparkArcQuenchTriggered      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000010; END_IF;
IF bColorChangeCycleActive       THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000020; END_IF;
IF bTmrDegradedModeActive        THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000040; END_IF;
IF bSafetyTripInterlockOpen      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000080; END_IF;
IF bSkidGroundClampVerified      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000100; END_IF;
IF bPurgeDockPositionEngaged     THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000200; END_IF;
IF (rBearingAirSupplyPress_bar >= 4.8) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000400; END_IF;
IF (rVoted_BoothDowndraft_m_s >= 0.30) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000800; END_IF;
IF (rLelVaporConcentration_PctLEL <= 15.0) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00001000; END_IF;
IF (rCmd_TurbineDriveAirValve_bar > 0.5) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00002000; END_IF;
IF (rCmd_TurbineBrakingAirValve_bar > 0.5) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00004000; END_IF;
IF (rCmd_DosingServoPumpSpeed_rpm > 1.0) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00008000; END_IF;
dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR SHL(INT_TO_DWORD(nActiveColorChannel), 16);

dwTelemetryStatus_Word2 := 16#00000000;
dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR INT_TO_DWORD(ePackMLCurrentState);
dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR SHL(INT_TO_DWORD(eColorChangeStep), 8);
dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR SHL(INT_TO_DWORD(iFirstOut_AlarmID), 16);

(* Bit-Packed ISA-18.2 Latched Alarms 01..32 *)
dwAlarmStatus_Word1 := 16#00000000;
IF Alm_Latched[1] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000001; END_IF;
IF Alm_Latched[2] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000002; END_IF;
IF Alm_Latched[3] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000004; END_IF;
IF Alm_Latched[4] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000008; END_IF;
IF Alm_Latched[5] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000010; END_IF;
IF Alm_Latched[6] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000020; END_IF;
IF Alm_Latched[7] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000040; END_IF;
IF Alm_Latched[8] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000080; END_IF;
IF Alm_Latched[9] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000100; END_IF;
IF Alm_Latched[10] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000200; END_IF;
IF Alm_Latched[11] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000400; END_IF;
IF Alm_Latched[12] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000800; END_IF;
IF Alm_Latched[13] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00001000; END_IF;
IF Alm_Latched[14] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00002000; END_IF;
IF Alm_Latched[15] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00004000; END_IF;
IF Alm_Latched[16] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00008000; END_IF;
IF Alm_Latched[17] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00010000; END_IF;
IF Alm_Latched[18] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00020000; END_IF;
IF Alm_Latched[19] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00040000; END_IF;
IF Alm_Latched[20] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00080000; END_IF;
IF Alm_Latched[21] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00100000; END_IF;
IF Alm_Latched[22] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00200000; END_IF;
IF Alm_Latched[23] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00400000; END_IF;
IF Alm_Latched[24] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00800000; END_IF;
IF Alm_Latched[25] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#01000000; END_IF;
IF Alm_Latched[26] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#02000000; END_IF;
IF Alm_Latched[27] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#04000000; END_IF;
IF Alm_Latched[28] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#08000000; END_IF;
IF Alm_Latched[29] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#10000000; END_IF;
IF Alm_Latched[30] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#20000000; END_IF;
IF Alm_Latched[31] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#40000000; END_IF;
IF Alm_Latched[32] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#80000000; END_IF;

(* Bit-Packed ISA-18.2 Latched Alarms 33..64 *)
dwAlarmStatus_Word2 := 16#00000000;
IF Alm_Latched[33] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000001; END_IF;
IF Alm_Latched[34] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000002; END_IF;
IF Alm_Latched[35] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000004; END_IF;
IF Alm_Latched[36] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000008; END_IF;
IF Alm_Latched[37] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000010; END_IF;
IF Alm_Latched[38] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000020; END_IF;
IF Alm_Latched[39] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000040; END_IF;
IF Alm_Latched[40] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000080; END_IF;
IF Alm_Latched[41] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000100; END_IF;
IF Alm_Latched[42] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000200; END_IF;
IF Alm_Latched[43] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000400; END_IF;
IF Alm_Latched[44] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000800; END_IF;
IF Alm_Latched[45] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00001000; END_IF;
IF Alm_Latched[46] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00002000; END_IF;
IF Alm_Latched[47] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00004000; END_IF;
IF Alm_Latched[48] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00008000; END_IF;
IF Alm_Latched[49] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00010000; END_IF;
IF Alm_Latched[50] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00020000; END_IF;
IF Alm_Latched[51] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00040000; END_IF;
IF Alm_Latched[52] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00080000; END_IF;
IF Alm_Latched[53] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00100000; END_IF;
IF Alm_Latched[54] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00200000; END_IF;
IF Alm_Latched[55] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00400000; END_IF;
IF Alm_Latched[56] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00800000; END_IF;
IF Alm_Latched[57] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#01000000; END_IF;
IF Alm_Latched[58] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#02000000; END_IF;
IF Alm_Latched[59] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#04000000; END_IF;
IF Alm_Latched[60] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#08000000; END_IF;
IF Alm_Latched[61] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#10000000; END_IF;
IF Alm_Latched[62] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#20000000; END_IF;
IF Alm_Latched[63] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#40000000; END_IF;
IF Alm_Latched[64] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#80000000; END_IF;

END_FUNCTION_BLOCK
