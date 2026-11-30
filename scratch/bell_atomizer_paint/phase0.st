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
