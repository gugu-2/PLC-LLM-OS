"""
gen_p0_declarations.py - Generates Header, VAR_INPUT, VAR_OUTPUT, VAR, and Phase 0 First-Scan Initialization
for FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.
"""

def generate_p0():
    lines = []
    
    # Opening declaration
    lines.append("FUNCTION_BLOCK FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne")
    lines.append("(*")
    lines.append("========================================================================================================================")
    lines.append("LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET V7 MAX-PERSONA")
    lines.append("COMMERCIAL DOMAIN: AUTOMOTIVE & COMMERCIAL VEHICLES - AUTOMATED ROBOTIC PAINT APPLICATION")
    lines.append("SYSTEM: HIGH-TRANSFER-EFFICIENCY ROTARY BELL ATOMIZER FOR WATERBORNE BASECOAT & CLEARCOAT")
    lines.append("========================================================================================================================")
    lines.append("ARCHITECTURAL & FIRST-PRINCIPLES CYBER-PHYSICAL SPECIFICATION:")
    lines.append("  1. High-Speed Air-Bearing Spindle Turbine:")
    lines.append("     - Titanium 65mm serrated bell cup spinning at 15,000 to 70,000 RPM.")
    lines.append("     - Dual-circuit proportional pneumatic throttle: drive air acceleration and active counter-thrust braking air.")
    lines.append("     - Aerostatic porous carbon air bearings monitored for dynamic supply pressure [bar] and radial runout.")
    lines.append("  2. Direct Cockcroft-Walton Cascade High-Voltage Electrostatic Generator:")
    lines.append("     - Negative high potential (0 to -90 kV) with closed-loop corona space-charge current regulation (0 to 250 uA).")
    lines.append("     - High-speed micro-spark detection circuit with dI/dt arc-quenching thyristor crowbar firing in < 150 microseconds.")
    lines.append("     - Continuous vehicle skid-to-earth impedance loop tester (< 10 Ohm) preventing static panel flashover.")
    lines.append("  3. Dual-Component Waterborne Closed-Loop Paint Metering:")
    lines.append("     - Precision positive-displacement servo gear pump with Coriolis mass flow transmitter feedback [cc/min].")
    lines.append("     - Rheological film dynamics: Couette-Poiseuille shearing at bell cup serrated edge generating fine droplet")
    lines.append("       aerosol Sauter Mean Diameter (SMD D32: 12 to 35 um).")
    lines.append("  4. Eco-Shaping Air Dual-Ring Shroud Aerodynamics:")
    lines.append("     - SA1 Inner Shaping Air Focus Ring (1.0 to 5.5 bar) for spray pattern width collimation (150 mm to 480 mm).")
    lines.append("     - SA2 Outer Shaping Air Vortex Ring (0.5 to 3.8 bar) generating an enveloping aerodynamic curtain preventing")
    lines.append("       droplet bounce-back and booth wall overspray fouling.")
    lines.append("  5. Downdraft Recirculating Airflow & Environmental Booth Control:")
    lines.append("     - Uniform laminar downdraft air velocity (0.35 to 0.55 m/s) with relative humidity stabilization (60% to 70% RH).")
    lines.append("     - Psychrometric dew-point and wet-bulb tracking maintaining evaporation rate of waterborne co-solvents.")
    lines.append("  6. 24-Way Fast Color Change Valve (CCV) Manifold with Push-Out Solvent Purge:")
    lines.append("     - Micro-valve block delivering basecoat color change in < 8.5 seconds with air-solvent chop pulse sequences.")
    lines.append("  7. Cyber-Physical 8x8 Discrete State-Space (Luenberger Observer) & Horizon-8 Receding-Horizon MPC:")
    lines.append("     - States: Spindle speed, film thickness, Sauter droplet diameter, flow rate, fluid tip pressure, vortex velocity,")
    lines.append("       electrostatic field gradient, and panel wet film thickness.")
    lines.append("     - Unrolled Projected Gradient Descent (PGD) optimizer enforcing input box constraints and actuator slew limits.")
    lines.append("  8. 17-State Deterministic Production PackML Finite State Machine (TR88.00.02).")
    lines.append("  9. ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix (64 Dedicated Alarms: HH, H, L, LL).")
    lines.append(" 10. Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks & 32-Bit Telemetry Words.")
    lines.append("========================================================================================================================")
    lines.append("*)")
    lines.append("")
    
    # VAR_INPUT
    lines.append("VAR_INPUT")
    lines.append("    (* ==================== SUPERVISORY PERMISSIVES & SAFETY INTERLOCKS ==================== *)")
    lines.append("    bSupervisoryEnable                : BOOL := FALSE;    (* Master Spray Booth Paint Cell Supervisory Permissive [BOOL] *)")
    lines.append("    bEmergencyStopDualCh_NC           : BOOL := TRUE;     (* Category 4 Dual-Channel E-Stop Circuit Normally Closed [BOOL] *)")
    lines.append("    bSafetyGateInterlock_NC           : BOOL := TRUE;     (* Paint Robot Cell Enclosure Safety Access Interlock [BOOL] *)")
    lines.append("    bPurgeDockPositionEngaged         : BOOL := FALSE;    (* Robot Bell Cup Docked Inside Cleaning Purge Funnel [BOOL] *)")
    lines.append("    bSkidGroundClampVerified          : BOOL := TRUE;     (* Conveyor Skid-to-Panel Dedicated Earth Ground Loop Closed [BOOL] *)")
    lines.append("    bResetFaultCmd                    : BOOL := FALSE;    (* Master Operator Alarm Acknowledge and Fault Latch Reset [BOOL] *)")
    lines.append("    bAutoModePermissive               : BOOL := TRUE;     (* Autonomous Production Execution Mode Permissive [BOOL] *)")
    lines.append("    bTriggerColorChangeCycle          : BOOL := FALSE;    (* High-Level Request to Execute Rapid Color Purge Cycle [BOOL] *)")
    lines.append("    nTargetColorSelection             : INT := 1;         (* Requested Color Valve Channel from CCV Manifold (1..24) [count] *)")
    lines.append("")
    lines.append("    (* ==================== 2oo3 TMR SENSOR TRIAD 1: TURBINE SPINDLE SPEED [rpm] ==================== *)")
    lines.append("    rTurbineSpeedSensor_ChA           : REAL := 0.0;      (* Spindle Speed Magnetic Pickup Channel A [rpm] *)")
    lines.append("    rTurbineSpeedSensor_ChB           : REAL := 0.0;      (* Spindle Speed Fiber-Optic Sensor Channel B [rpm] *)")
    lines.append("    rTurbineSpeedSensor_ChC           : REAL := 0.0;      (* Spindle Speed Inductive Sensor Channel C [rpm] *)")
    lines.append("")
    lines.append("    (* ==================== 2oo3 TMR SENSOR TRIAD 2: CORIOLIS PAINT MASS FLOW [cc/min] ==================== *)")
    lines.append("    rPaintFlowRate_ChA                : REAL := 0.0;      (* Coriolis Resonant Tube Flow Channel A [cc/min] *)")
    lines.append("    rPaintFlowRate_ChB                : REAL := 0.0;      (* Coriolis Resonant Tube Flow Channel B [cc/min] *)")
    lines.append("    rPaintFlowRate_ChC                : REAL := 0.0;      (* Coriolis Resonant Tube Flow Channel C [cc/min] *)")
    lines.append("")
    lines.append("    (* ==================== 2oo3 TMR SENSOR TRIAD 3: INNER SHAPING AIR SA1 PRESSURE [bar] ==================== *)")
    lines.append("    rInnerShapingAirPress_ChA         : REAL := 0.0;      (* SA1 Inner Shroud Focus Ring Pressure Transducer A [bar] *)")
    lines.append("    rInnerShapingAirPress_ChB         : REAL := 0.0;      (* SA1 Inner Shroud Focus Ring Pressure Transducer B [bar] *)")
    lines.append("    rInnerShapingAirPress_ChC         : REAL := 0.0;      (* SA1 Inner Shroud Focus Ring Pressure Transducer C [bar] *)")
    lines.append("")
    lines.append("    (* ==================== 2oo3 TMR SENSOR TRIAD 4: BOOTH DOWNDRAFT VELOCITY [m/s] ==================== *)")
    lines.append("    rBoothDowndraftVel_ChA            : REAL := 0.45;     (* Downflow Recirculation Hot-Wire Anemometer A [m/s] *)")
    lines.append("    rBoothDowndraftVel_ChB            : REAL := 0.45;     (* Downflow Recirculation Hot-Wire Anemometer B [m/s] *)")
    lines.append("    rBoothDowndraftVel_ChC            : REAL := 0.45;     (* Downflow Recirculation Hot-Wire Anemometer C [m/s] *)")
    lines.append("")
    lines.append("    (* ==================== ELECTROSTATIC HIGH VOLTAGE & FIELD SENSORS ==================== *)")
    lines.append("    rHighVoltageFeedback_kV           : REAL := 0.0;      (* Cockcroft-Walton Cascade Measured Negative Potential [-kV] *)")
    lines.append("    rElectrostaticCurrent_uA          : REAL := 0.0;      (* Total Corona Ionization & Space Charge Leakage Current [uA] *)")
    lines.append("    rHighVoltageSparkRate_di_dt       : REAL := 0.0;      (* Cascade Current Slew Rate for Pre-Arc Micro-Spark Quenching [uA/us] *)")
    lines.append("    rSkidGroundResistance_Ohm         : REAL := 2.4;      (* Chassis Skid Earth Loop Impedance Feedback [Ohm] *)")
    lines.append("    rTargetPanelDistance_mm           : REAL := 250.0;    (* Optical Laser Bell-to-Automotive Panel Separation [mm] *)")
    lines.append("")
    lines.append("    (* ==================== COATING FLUID & SHAPING AIR PROCESS SENSORS ==================== *)")
    lines.append("    rOuterShapingAirPress_bar         : REAL := 1.8;      (* SA2 Outer Ring Aerodynamic Vortex Envelope Pressure [bar] *)")
    lines.append("    rBearingAirSupplyPress_bar        : REAL := 5.8;      (* Aerostatic Spindle Air Bearing Supply Pressure [bar] *)")
    lines.append("    rFluidDeliveryPress_bar           : REAL := 4.2;      (* Paint Fluid Tip Manifold Feed Pressure [bar] *)")
    lines.append("    rSolventPurgeSupplyPress_bar      : REAL := 6.5;      (* Color Change Fast Flush Manifold Solvent Supply Pressure [bar] *)")
    lines.append("    rChopAirSupplyPress_bar           : REAL := 6.0;      (* Fast Color Change Compressed Air Pulse Blow Pressure [bar] *)")
    lines.append("    rPaintFluidTemperature_degC       : REAL := 22.5;     (* Temperature of Recirculating Waterborne Paint [deg C] *)")
    lines.append("    rPaintViscosityDynamic_mPas       : REAL := 115.0;    (* In-Line Viscometer Dynamic Shear Viscosity [mPa*s] *)")
    lines.append("    rPaintDensity_kg_m3               : REAL := 1120.0;   (* Waterborne Basecoat Fluid Density [kg/m3] *)")
    lines.append("    rPaintSurfaceTension_mN_m         : REAL := 29.5;     (* Fluid Static Surface Tension Parameter [mN/m] *)")
    lines.append("")
    lines.append("    (* ==================== ENVIRONMENTAL & AIR HANDLING INPUTS ==================== *)")
    lines.append("    rBoothDryBulbTemp_degC            : REAL := 21.8;     (* Spray Booth Recirculating Zone Dry Bulb Temperature [deg C] *)")
    lines.append("    rBoothRelativeHumidity_Pct        : REAL := 65.2;     (* Spray Booth Process Relative Humidity [%RH] *)")
    lines.append("    rFilterPlenumPressureDiff_Pa      : REAL := 125.0;    (* Differential Pressure Across Ceiling HEPA Filter Media [Pa] *)")
    lines.append("    rLelVaporConcentration_PctLEL      : REAL := 4.5;      (* Flame-Proof Combustible Solvent Vapor Concentration [%LEL] *)")
    lines.append("    rSpindleVibrationRms_mm_s         : REAL := 0.45;     (* Spindle Bearing High-Frequency Piezo Vibration Velocity [mm/s] *)")
    lines.append("")
    lines.append("    (* ==================== ROBOT MOTION & RECIPE TARGET SETPOINTS ==================== *)")
    lines.append("    rRobotTcpSpeed_mm_s               : REAL := 750.0;    (* Robot Tool Center Point Kinematic Velocity Over Vehicle Skin [mm/s] *)")
    lines.append("    rTargetWetFilmThickness_um        : REAL := 32.5;     (* Desired Uniform Wet Paint Thickness Target [um] *)")
    lines.append("    rTargetPatternDiameter_mm         : REAL := 340.0;    (* Commanded Spray Fan Pattern Footprint on Panel [mm] *)")
    lines.append("    rSet_TargetTurbineSpeed_rpm       : REAL := 55000.0;  (* Recipe Spindle Speed Setpoint [rpm] *)")
    lines.append("    rSet_TargetHighVoltage_kV         : REAL := -75.0;    (* Recipe Cascade Electrostatic Potential Setpoint [-kV] *)")
    lines.append("    rSet_TargetPaintFlow_cc_min       : REAL := 280.0;    (* Recipe Fluid Delivery Rate Setpoint [cc/min] *)")
    lines.append("    rCycleScanDeltaTime_s             : REAL := 0.002;    (* Discrete Task Execution Loop Delta Time (2ms) [s] *)")
    lines.append("END_VAR")
    lines.append("")
    
    # VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    lines.append("    (* ==================== PNEUMATIC & SERVO ACTUATOR REGULATOR OUTPUTS ==================== *)")
    lines.append("    rCmd_TurbineDriveAirValve_bar     : REAL := 0.0;      (* Commanded Proportional Drive Air Pressure Setpoint [bar] *)")
    lines.append("    rCmd_TurbineBrakingAirValve_bar   : REAL := 0.0;      (* Commanded Proportional Dynamic Braking Air Pressure [bar] *)")
    lines.append("    rCmd_DosingServoPumpSpeed_rpm     : REAL := 0.0;      (* Precision Fluid Metering Servo Gear Pump Rotational Speed [rpm] *)")
    lines.append("    rCmd_InnerShapingAirValve_bar     : REAL := 0.0;      (* SA1 Inner Focus Ring Proportional Air Valve Target [bar] *)")
    lines.append("    rCmd_OuterShapingAirValve_bar     : REAL := 0.0;      (* SA2 Outer Envelope Vortex Shroud Valve Target [bar] *)")
    lines.append("    rCmd_HighVoltageReference_kV      : REAL := 0.0;      (* Cockcroft-Walton Cascade High-Voltage Reference [-kV] *)")
    lines.append("    rCmd_BoothDowndraftFanVfd_Hz      : REAL := 48.5;     (* Recirculating Plenum VFD Fan Speed Output [Hz] *)")
    lines.append("")
    lines.append("    (* ==================== RAPID COLOR CHANGE & FLUID MANIFOLD VALVES ==================== *)")
    lines.append("    bCmd_ColorTriggerValves           : ARRAY[1..24] OF BOOL; (* Discrete Pilot Solenoid Valves for Paint Colors 1..24 [BOOL] *)")
    lines.append("    bCmd_SolventFlushValve            : BOOL := FALSE;    (* Fast Purge High-Pressure Solvent Flushing Valve [BOOL] *)")
    lines.append("    bCmd_ChopAirPulseValve            : BOOL := FALSE;    (* Compressed Air Chop Pulse Drying Valve [BOOL] *)")
    lines.append("    bCmd_DumpDrainValve               : BOOL := FALSE;    (* Purge Recovery Dump and Drain Line Recirculation Valve [BOOL] *)")
    lines.append("    bCmd_PaintPrechargeBleedValve     : BOOL := FALSE;    (* Zero-Dead-Volume Fluid Pre-Charge Bleed Solenoid [BOOL] *)")
    lines.append("    bCmd_BellOuterCupRinseValve       : BOOL := FALSE;    (* External Rotary Bell Serration Outer Solvent Rinse Ring [BOOL] *)")
    lines.append("")
    lines.append("    (* ==================== SYSTEM SUPERVISORY, PACKML & TELEMETRY ==================== *)")
    lines.append("    nActivePackMLState                : INT := 1;         (* Current ANSI/ISA-TR88.00.02 PackML State Enumeration [count] *)")
    lines.append("    nActiveColorChannel               : INT := 1;         (* Current Connected Fluid Color Pipeline Index [count] *)")
    lines.append("    bSystemReadyToPaint               : BOOL := FALSE;    (* Interlocked Bell Atomizer Ready to Apply Coating [BOOL] *)")
    lines.append("    bElectrostaticActive              : BOOL := FALSE;    (* High-Voltage Corona Cascade Energized & Closed-Loop Active [BOOL] *)")
    lines.append("    bSparkArcQuenchTriggered          : BOOL := FALSE;    (* Fast Thyristor Crowbar Quench Circuit Discharged [BOOL] *)")
    lines.append("    bColorChangeCycleActive           : BOOL := FALSE;    (* Rapid Flush and Color Change Routine in Progress [BOOL] *)")
    lines.append("    bSafetyTripInterlockOpen          : BOOL := FALSE;    (* SIS Cat 4 PL e Dual-Channel Safety Relay De-Energized [BOOL] *)")
    lines.append("    bTmrDegradedModeActive            : BOOL := FALSE;    (* One or More 2oo3 Sensor Triads Operating in Degraded 1oo2 [BOOL] *)")
    lines.append("")
    lines.append("    (* ==================== ESTIMATED CYBER-PHYSICAL STATE OUTPUTS ==================== *)")
    lines.append("    rEst_FilmThickness_um             : REAL := 0.0;      (* Luenberger Observed Bell Cup Liquid Film Thickness [um] *)")
    lines.append("    rEst_SauterMeanDiameter_um        : REAL := 0.0;      (* First-Principles Sauter Droplet Diameter D32 Estimate [um] *)")
    lines.append("    rEst_WetFilmThickness_um          : REAL := 0.0;      (* Predicted Deposited Paint Wet Film Layer on Panel [um] *)")
    lines.append("    rEst_TransferEfficiency_Pct       : REAL := 0.0;      (* Calculated Vehicle Body Electrostatic Deposition Yield [%] *)")
    lines.append("")
    lines.append("    (* ==================== SPC QUALITY METRICS & 32-BIT TELEMETRY REGISTERS ==================== *)")
    lines.append("    rSpc_WetFilmMean_um               : REAL := 32.5;     (* 50-Panel Rolling Mean Wet Film Thickness [um] *)")
    lines.append("    rSpc_WetFilmSigma_um              : REAL := 0.85;     (* 50-Panel Rolling Standard Deviation [um] *)")
    lines.append("    rSpc_CapabilityCp                 : REAL := 1.75;     (* Process Capability Index Cp [ratio] *)")
    lines.append("    rSpc_CapabilityCpk                : REAL := 1.62;     (* Minimum Process Capability Metric Cpk [ratio] *)")
    lines.append("    dwTelemetryStatus_Word1           : DWORD := 16#00000000; (* Bit-Packed Real-Time Actuator and Interlock Telemetry *)")
    lines.append("    dwTelemetryStatus_Word2           : DWORD := 16#00000000; (* Bit-Packed PackML State, Color Index and FSM Telemetry *)")
    lines.append("    dwAlarmStatus_Word1               : DWORD := 16#00000000; (* ISA-18.2 Process Trip Alarms 01..32 Latched Register *)")
    lines.append("    dwAlarmStatus_Word2               : DWORD := 16#00000000; (* ISA-18.2 Process Trip Alarms 33..64 Latched Register *)")
    lines.append("END_VAR")
    lines.append("")
    
    # VAR block
    lines.append("VAR")
    lines.append("    (* ==================== SYSTEM TIMEKEEPING & SCAN CONTROLS ==================== *)")
    lines.append("    bFirstScanDone                    : BOOL := FALSE;    (* First-Scan Initialization Flag *)")
    lines.append("    dt_s                              : REAL := 0.002;    (* Discrete Execution Step Clamped Interval [s] *)")
    lines.append("    rScanTimerAccum_s                 : REAL := 0.0;      (* Total Cumulative Execution Time Base [s] *)")
    lines.append("    iLoop                             : INT := 1;         (* Generic Index Counter *)")
    lines.append("    jLoop                             : INT := 1;         (* Generic Row/Column Matrix Counter *)")
    lines.append("    kLoop                             : INT := 1;         (* Receding-Horizon Stage Index *)")
    lines.append("    nLoop                             : INT := 1;         (* General Iterator Counter *)")
    lines.append("    iterLoop                          : INT := 1;         (* MPC Projected Gradient Descent Iteration Counter *)")
    lines.append("")
    lines.append("    (* ==================== 8x8 CYBER-PHYSICAL STATE-SPACE MATRICES ==================== *)")
    lines.append("    (* States: 1=TurbineSpeed[rpm], 2=CupFilmThick[um], 3=SauterD32[um], 4=PaintFlow[cc/min], *)")
    lines.append("    (*         5=TipPressure[bar], 6=VortexVel[m/s], 7=FieldGrad[kV/cm], 8=WetFilmThick[um] *)")
    lines.append("    (* Inputs: 1=DriveAir[bar], 2=PumpSpeed[rpm], 3=SA_Ratio[bar], 4=CascadeHV[-kV] *)")
    lines.append("    (* Outputs: 1=VotedSpeed[rpm], 2=VotedFlow[cc/min], 3=VotedSA1[bar], 4=SpaceCurrent[uA] *)")
    lines.append("    aMat_A                            : ARRAY[1..8, 1..8] OF REAL; (* Discrete State Transition Matrix A *)")
    lines.append("    bMat_B                            : ARRAY[1..8, 1..4] OF REAL; (* Discrete Control Input Matrix B *)")
    lines.append("    cMat_C                            : ARRAY[1..4, 1..8] OF REAL; (* Discrete Output Measurement Matrix C *)")
    lines.append("    dMat_D                            : ARRAY[1..4, 1..4] OF REAL; (* Direct Feedthrough Matrix D *)")
    lines.append("    lMat_L                            : ARRAY[1..8, 1..4] OF REAL; (* Discrete Luenberger Observer Gain Matrix L *)")
    lines.append("    x_hat                             : ARRAY[1..8] OF REAL;       (* Filtered State Vector Estimate *)")
    lines.append("    x_hat_next                        : ARRAY[1..8] OF REAL;       (* Prior Propagated State Vector *)")
    lines.append("    y_hat                             : ARRAY[1..4] OF REAL;       (* Predicted Output Vector *)")
    lines.append("    y_meas                            : ARRAY[1..4] OF REAL;       (* Physical Voted Measurement Vector *)")
    lines.append("    y_innov                           : ARRAY[1..4] OF REAL;       (* Observer Innovation Residual Vector *)")
    lines.append("")
    lines.append("    (* ==================== MPC RECEDING-HORIZON OPTIMIZER DATA STRUCTURES ==================== *)")
    lines.append("    mpc_Q_Weights                     : ARRAY[1..8] OF REAL;       (* Quadratic State Penalty Diagonal Matrix Q *)")
    lines.append("    mpc_R_Weights                     : ARRAY[1..4] OF REAL;       (* Quadratic Actuator Effort Penalty Matrix R *)")
    lines.append("    mpc_P_TerminalWeights             : ARRAY[1..8] OF REAL;       (* Terminal Horizon State Penalty Matrix P *)")
    lines.append("    mpc_S_SlewWeights                 : ARRAY[1..4] OF REAL;       (* Actuator Rate-of-Change Slew Penalty Matrix S *)")
    lines.append("    mpc_StateSetpoint                 : ARRAY[1..8] OF REAL;       (* Target State Trajectory Reference Vector *)")
    lines.append("    mpc_InputSetpoint                 : ARRAY[1..4] OF REAL;       (* Target Steady-State Actuator Vector *)")
    lines.append("    mpc_U_Trajectory                  : ARRAY[1..8, 1..4] OF REAL; (* Unrolled Control Horizon Trajectory (N=8) *)")
    lines.append("    mpc_X_Trajectory                  : ARRAY[1..8, 1..8] OF REAL; (* Unrolled State Prediction Horizon (N=8) *)")
    lines.append("    mpc_Grad_Cost                     : ARRAY[1..8, 1..4] OF REAL; (* Analytic Gradient Vector dJ/dU *)")
    lines.append("    mpc_DeltaU                        : ARRAY[1..8, 1..4] OF REAL; (* Actuator Step Slew Matrix *)")
    lines.append("    mpc_U_MinBox                      : ARRAY[1..4] OF REAL;       (* Hard Lower Actuator Box Limits *)")
    lines.append("    mpc_U_MaxBox                      : ARRAY[1..4] OF REAL;       (* Hard Upper Actuator Box Limits *)")
    lines.append("    mpc_SlewMax                       : ARRAY[1..4] OF REAL;       (* Maximum Allowable Slew Rate Per Scan *)")
    lines.append("    rMpc_StepSizeAlpha                : REAL := 0.035;             (* PGD Relaxation Optimization Step Size *)")
    lines.append("    rMpc_ObjectiveCostJ               : REAL := 0.0;               (* Evaluated Quadratic Cost Function Value *)")
    lines.append("")
    lines.append("    (* ==================== 2oo3 TMR SENSOR VOTING STRUCTURES ==================== *)")
    lines.append("    (* Triad 1: Spindle Speed *)")
    lines.append("    tmr_Speed_TriadRaw                : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Speed_DiscrepTimer_s          : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Speed_ChannelFault            : ARRAY[1..3] OF BOOL;")
    lines.append("    tmr_Speed_HealthyCount            : INT := 3;")
    lines.append("    rVoted_TurbineSpeed_rpm           : REAL := 0.0;")
    lines.append("    (* Triad 2: Coriolis Paint Flow *)")
    lines.append("    tmr_Flow_TriadRaw                 : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Flow_DiscrepTimer_s           : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Flow_ChannelFault             : ARRAY[1..3] OF BOOL;")
    lines.append("    tmr_Flow_HealthyCount             : INT := 3;")
    lines.append("    rVoted_PaintFlow_cc_min           : REAL := 0.0;")
    lines.append("    (* Triad 3: SA1 Shaping Air Pressure *)")
    lines.append("    tmr_Sa1_TriadRaw                  : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Sa1_DiscrepTimer_s            : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Sa1_ChannelFault              : ARRAY[1..3] OF BOOL;")
    lines.append("    tmr_Sa1_HealthyCount              : INT := 3;")
    lines.append("    rVoted_InnerShapingAir_bar        : REAL := 0.0;")
    lines.append("    (* Triad 4: Booth Downdraft Velocity *)")
    lines.append("    tmr_Draft_TriadRaw                : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Draft_DiscrepTimer_s          : ARRAY[1..3] OF REAL;")
    lines.append("    tmr_Draft_ChannelFault            : ARRAY[1..3] OF BOOL;")
    lines.append("    tmr_Draft_HealthyCount            : INT := 3;")
    lines.append("    rVoted_BoothDowndraft_m_s         : REAL := 0.45;")
    lines.append("    (* TMR Discrepancy Thresholds *)")
    lines.append("    rTol_SpeedDiscrep_rpm             : REAL := 1200.0;   (* Turbine Speed Allowable Discrepancy [rpm] *)")
    lines.append("    rTol_FlowDiscrep_cc_min           : REAL := 15.0;     (* Paint Mass Flow Allowable Discrepancy [cc/min] *)")
    lines.append("    rTol_Sa1Discrep_bar               : REAL := 0.25;     (* Shaping Air Pressure Allowable Discrepancy [bar] *)")
    lines.append("    rTol_DraftDiscrep_m_s             : REAL := 0.08;     (* Downdraft Velocity Allowable Discrepancy [m/s] *)")
    lines.append("    rDiscrepancyPersistLimit_s        : REAL := 0.150;    (* Discrepancy Debounce Persistence Timer [s] *)")
    lines.append("")
    lines.append("    (* ==================== PACKML FINITE STATE MACHINE VARIABLES ==================== *)")
    lines.append("    ePackMLCurrentState               : INT := 1;         (* 1=Stopped, 2=Starting, 3=Idle, 4=Execute, etc. *)")
    lines.append("    ePackMLPreviousState              : INT := 1;         (* Tracking Previous State for Edge Transitions *)")
    lines.append("    rStateDwellTimer_s                : REAL := 0.0;      (* Dwell Duration Accumulator Within Active State [s] *)")
    lines.append("    bStateEntryFlag                   : BOOL := TRUE;     (* One-Shot Pulse on State Entry *)")
    lines.append("    (* Fast Color Change Sequence Sub-FSM *)")
    lines.append("    eColorChangeStep                  : INT := 0;         (* 0=Idle, 1=Dump, 2=Solvent1, 3=Chop1, 4=Solvent2, 5=Chop2, 6=Precharge *)")
    lines.append("    rColorStepTimer_s                 : REAL := 0.0;      (* Color Change Sequence Step Timer [s] *)")
    lines.append("    rTargetColorStepDuration_s        : REAL := 0.0;      (* Active Color Sub-Step Prescribed Duration [s] *)")
    lines.append("")
    lines.append("    (* ==================== ANSI/ISA-18.2 ALARM MANAGEMENT VARIABLES ==================== *)")
    lines.append("    Alm_TripPoint                     : ARRAY[1..64] OF REAL; (* 64 Process Alarm Trip Limits *)")
    lines.append("    Alm_Hysteresis                    : ARRAY[1..64] OF REAL; (* Deadband Hysteresis Offsets *)")
    lines.append("    Alm_OnDelayPreset_s               : ARRAY[1..64] OF REAL; (* Activation Debounce Presets [s] *)")
    lines.append("    Alm_OffDelayPreset_s              : ARRAY[1..64] OF REAL; (* De-activation Clear Debounce Presets [s] *)")
    lines.append("    Alm_OnDelayTmr_s                  : ARRAY[1..64] OF REAL; (* Active Timer Accumulators [s] *)")
    lines.append("    Alm_OffDelayTmr_s                 : ARRAY[1..64] OF REAL; (* Inactive Clear Timer Accumulators [s] *)")
    lines.append("    Alm_Active                        : ARRAY[1..64] OF BOOL; (* Current Condition Exceeds Threshold *)")
    lines.append("    Alm_Latched                       : ARRAY[1..64] OF BOOL; (* Latched Alarm State Requiring Reset *)")
    lines.append("    Alm_Acked                         : ARRAY[1..64] OF BOOL; (* Operator Acknowledged State *)")
    lines.append("    Alm_Shelved                       : ARRAY[1..64] OF BOOL; (* Maintenance Shelved Inhibit Flag *)")
    lines.append("    Alm_Escalated                     : ARRAY[1..64] OF BOOL; (* Unacknowledged Time Escalation Flag *)")
    lines.append("    Alm_UnackTmr_s                    : ARRAY[1..64] OF REAL; (* Unacknowledged Duration Accumulator [s] *)")
    lines.append("    Alm_Priority                      : ARRAY[1..64] OF INT;  (* 1=Diagnostic, 2=Low, 3=Medium, 4=Critical Trip *)")
    lines.append("    iFirstOut_AlarmID                 : INT := 0;             (* Root Cause First-Out Alarm Index (1..64) *)")
    lines.append("")
    lines.append("    (* ==================== SAFETY INSTRUMENTED SYSTEM (SIS / SIF) REGISTERS ==================== *)")
    lines.append("    bSif_DualChannelMismatch          : BOOL := FALSE;    (* Cat 4 E-Stop Channel Discrepancy Fault *)")
    lines.append("    rSif_DiscrepancyTimer_s           : REAL := 0.0;      (* Channel Skew Debounce Accumulator [s] *)")
    lines.append("    bSif_SkidGroundImpedanceFault     : BOOL := FALSE;    (* Vehicle Panel Ground Impedance > 10 Ohm Trip *)")
    lines.append("    bSif_PurgeDockMismatch            : BOOL := FALSE;    (* Purge Funnel Interlock Violation During Spray *)")
    lines.append("    bSif_CombustibleVaporTrip         : BOOL := FALSE;    (* LEL Concentration Exceeded Safe Level Trip *)")
    lines.append("    bSif_ThyristorCrowbarFired        : BOOL := FALSE;    (* Electrostatic Arc Quench Discharged *)")
    lines.append("    rSif_ArcQuenchRecoveryTimer_s     : REAL := 0.0;      (* High-Voltage Recovery Holdoff Timer [s] *)")
    lines.append("")
    lines.append("    (* ==================== STATISTICAL PROCESS CONTROL (SPC) BUFFERS ==================== *)")
    lines.append("    spc_Buffer_WetFilm                : ARRAY[1..50] OF REAL; (* Rolling 50-Panel Wet Film Buffer [um] *)")
    lines.append("    spc_Buffer_FlowRate               : ARRAY[1..50] OF REAL; (* Rolling 50-Panel Flow Rate Buffer [cc/min] *)")
    lines.append("    spc_Buffer_TurbineSpeed           : ARRAY[1..50] OF REAL; (* Rolling 50-Panel Spindle Speed Buffer [rpm] *)")
    lines.append("    nSpc_SampleCount                  : INT := 0;             (* Total Registered Paint Panels in Buffer *)")
    lines.append("    nSpc_BufferIndex                  : INT := 1;             (* Circular FIFO Write Pointer *)")
    lines.append("    rSpc_SumAccum                     : REAL := 0.0;          (* Arithmetic Sum Accumulator *)")
    lines.append("    rSpc_VarianceAccum                : REAL := 0.0;          (* Second-Moment Variance Accumulator *)")
    lines.append("    rSpc_Usl_WetFilm_um               : REAL := 37.0;         (* Upper Specification Limit for Wet Film [um] *)")
    lines.append("    rSpc_Lsl_WetFilm_um               : REAL := 28.0;         (* Lower Specification Limit for Wet Film [um] *)")
    lines.append("END_VAR")
    lines.append("")
    
    # Phase 0 Initialization
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 0: DETERMINISTIC SCAN-PERIOD CLAMPING & FIRST-SCAN CYBER-PHYSICAL INITIALIZATION            *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("IF rCycleScanDeltaTime_s < 0.0005 THEN")
    lines.append("    dt_s := 0.0005; (* Clamped Lower Bound for Numerical Integration Stability [s] *)")
    lines.append("ELSIF rCycleScanDeltaTime_s > 0.0200 THEN")
    lines.append("    dt_s := 0.0200; (* Clamped Upper Bound for Discrete Task Loop [s] *)")
    lines.append("ELSE")
    lines.append("    dt_s := rCycleScanDeltaTime_s;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rScanTimerAccum_s := rScanTimerAccum_s + dt_s;")
    lines.append("")
    lines.append("IF NOT bFirstScanDone THEN")
    lines.append("    (* ==================== 8x8 DISCRETE STATE TRANSITION MATRIX A (Ts = 2 ms) ==================== *)")
    lines.append("    (* Physics coupling between Spindle Aerodynamics, Droplet Breakup, Electrostatic Drift & Film Deposition *)")
    
    # A Matrix 8x8
    a_values = [
        [0.982500, -0.015200, -0.008400,  0.012500,  0.004200,  0.001800,  0.000000,  0.000000],
        [0.003400,  0.945000,  0.011200,  0.028500,  0.009400, -0.006200,  0.000000,  0.000000],
        [-0.01250,  0.045000,  0.922000,  0.016500, -0.008200, -0.014500, -0.005500,  0.000000],
        [0.000000,  0.002500,  0.000000,  0.968000,  0.038500,  0.000000,  0.000000,  0.000000],
        [0.001200,  0.000000,  0.000000, -0.018500,  0.932000,  0.004500,  0.000000,  0.000000],
        [0.008500, -0.004200, -0.006500,  0.000000,  0.000000,  0.954000,  0.001200,  0.000000],
        [0.000000,  0.000000,  0.002200,  0.001500,  0.000000,  0.000800,  0.975000,  0.000000],
        [0.004500,  0.018500, -0.024500,  0.042500,  0.006500,  0.018200,  0.038500,  0.915000]
    ]
    state_names = [
        "TurbineSpeed[rpm]", "CupFilmThick[um]", "SauterD32[um]", "PaintFlow[cc/min]",
        "TipPressure[bar]", "VortexVel[m/s]", "FieldGrad[kV/cm]", "WetFilmThick[um]"
    ]
    for row in range(1, 9):
        for col in range(1, 9):
            val = a_values[row-1][col-1]
            lines.append(f"    aMat_A[{row},{col}] := {val:.6f}; (* Coupling {state_names[row-1]} <- {state_names[col-1]} *)")
            
    lines.append("")
    lines.append("    (* ==================== 8x4 CONTROL INPUT COUPLING MATRIX B ==================== *)")
    lines.append("    (* Inputs: 1=DriveAir[bar], 2=PumpSpeed[rpm], 3=SA_Ratio[bar], 4=CascadeHV[-kV] *)")
    b_values = [
        [ 425.500000,    0.000000,   -8.500000,    0.000000],
        [  -0.125000,    0.045200,   -0.018500,    0.000000],
        [  -0.450000,    0.018500,   -0.142000,   -0.028500],
        [   0.000000,    1.854000,    0.000000,    0.000000],
        [   0.000000,    0.038500,    0.000000,    0.000000],
        [   1.450000,    0.000000,    4.850000,    0.000000],
        [   0.000000,    0.000000,    0.000000,    0.485000],
        [   0.025000,    0.082500,    0.014500,    0.095000]
    ]
    input_names = ["DriveAir[bar]", "PumpSpeed[rpm]", "SA_Ratio[bar]", "CascadeHV[-kV]"]
    for row in range(1, 9):
        for col in range(1, 5):
            val = b_values[row-1][col-1]
            lines.append(f"    bMat_B[{row},{col}] := {val:.6f}; (* Transfer {state_names[row-1]} <- {input_names[col-1]} *)")

    lines.append("")
    lines.append("    (* ==================== 4x8 MEASUREMENT OUTPUT MATRIX C ==================== *)")
    lines.append("    (* Measurements: 1=VotedSpeed[rpm], 2=VotedFlow[cc/min], 3=VotedSA1[bar], 4=SpaceCurrent[uA] *)")
    c_values = [
        [ 1.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  1.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.285000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  2.450000,  0.000000]
    ]
    meas_names = ["VotedSpeed[rpm]", "VotedFlow[cc/min]", "VotedSA1[bar]", "SpaceCurrent[uA]"]
    for row in range(1, 5):
        for col in range(1, 9):
            val = c_values[row-1][col-1]
            lines.append(f"    cMat_C[{row},{col}] := {val:.6f}; (* Output {meas_names[row-1]} <- {state_names[col-1]} *)")

    lines.append("")
    lines.append("    (* ==================== 4x4 DIRECT FEEDTHROUGH MATRIX D ==================== *)")
    for row in range(1, 5):
        for col in range(1, 5):
            lines.append(f"    dMat_D[{row},{col}] := 0.000000; (* Direct Feedthrough Isolation *)")

    lines.append("")
    lines.append("    (* ==================== 8x4 LUENBERGER OBSERVER GAIN MATRIX L ==================== *)")
    l_values = [
        [ 0.185000,  0.000000,  0.000000,  0.000000],
        [ 0.001200,  0.008500,  0.000000,  0.000000],
        [-0.004500,  0.004200, -0.012500, -0.001800],
        [ 0.000000,  0.245000,  0.000000,  0.000000],
        [ 0.000000,  0.015000,  0.000000,  0.000000],
        [ 0.002800,  0.000000,  0.315000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.195000],
        [ 0.000800,  0.012000,  0.008500,  0.024500]
    ]
    for row in range(1, 9):
        for col in range(1, 5):
            val = l_values[row-1][col-1]
            lines.append(f"    lMat_L[{row},{col}] := {val:.6f}; (* Observer Gain {state_names[row-1]} <- {meas_names[col-1]} *)")

    lines.append("")
    lines.append("    (* ==================== MPC QUADRATIC COST PENALTY MATRICES (Q, R, P, S) ==================== *)")
    q_diag = [0.015000, 2.500000, 4.800000, 1.250000, 3.400000, 1.850000, 5.200000, 18.500000]
    r_diag = [0.450000, 0.150000, 0.850000, 0.250000]
    p_diag = [0.035000, 5.200000, 9.600000, 2.800000, 6.500000, 3.750000, 10.400000, 45.000000]
    s_diag = [1.250000, 0.550000, 2.100000, 0.850000]

    for i in range(1, 9):
        lines.append(f"    mpc_Q_Weights[{i}] := {q_diag[i-1]:.6f}; (* State Penalty Q[{i}]: {state_names[i-1]} *)")
    for i in range(1, 5):
        lines.append(f"    mpc_R_Weights[{i}] := {r_diag[i-1]:.6f}; (* Actuator Effort Penalty R[{i}]: {input_names[i-1]} *)")
    for i in range(1, 9):
        lines.append(f"    mpc_P_TerminalWeights[{i}] := {p_diag[i-1]:.6f}; (* Terminal Cost P[{i}]: {state_names[i-1]} *)")
    for i in range(1, 5):
        lines.append(f"    mpc_S_SlewWeights[{i}] := {s_diag[i-1]:.6f}; (* Slew Rate Penalty S[{i}]: {input_names[i-1]} *)")

    lines.append("")
    lines.append("    (* ==================== MPC ACTUATOR HARD BOX CONSTRAINTS & SLEW LIMITS ==================== *)")
    u_min = [0.5, 5.0, 0.2, -90.0]
    u_max = [6.5, 95.0, 5.8,   0.0]
    slew_max = [0.25, 4.5, 0.20, 3.5]
    for i in range(1, 5):
        lines.append(f"    mpc_U_MinBox[{i}] := {u_min[i-1]:.2f}; (* Actuator {input_names[i-1]} Minimum Safe Hard Limit *)")
        lines.append(f"    mpc_U_MaxBox[{i}] := {u_max[i-1]:.2f}; (* Actuator {input_names[i-1]} Maximum Safe Hard Limit *)")
        lines.append(f"    mpc_SlewMax[{i}] := {slew_max[i-1]:.2f}; (* Actuator {input_names[i-1]} Slew Rate Limit Per Scan *)")

    lines.append("")
    lines.append("    (* ==================== MPC TRAJECTORY INITIALIZATION ==================== *)")
    for k in range(1, 9):
        for i in range(1, 5):
            lines.append(f"    mpc_U_Trajectory[{k},{i}] := 0.0; (* Warm-Start Control Horizon Stage k={k}, Input {i} *)")
        for i in range(1, 9):
            lines.append(f"    mpc_X_Trajectory[{k},{i}] := 0.0; (* State Prediction Horizon Stage k={k}, State {i} *)")

    lines.append("")
    lines.append("    (* ==================== ANSI/ISA-18.2 ALARM PARAMETERS INITIALIZATION (64 ALARMS) ==================== *)")
    
    # 64 alarms definition
    # 16 process variables x 4 alarms (HH, H, L, LL) = 64 alarms!
    alarm_specs = [
        # Var 1: Spindle Speed [rpm]
        ("Spindle Overspeed Trip HH", 71000.0, 500.0, 0.050, 0.100, 4),
        ("Spindle High Warning H", 66000.0, 500.0, 0.200, 0.200, 3),
        ("Spindle Low Warning L", 18000.0, 500.0, 0.200, 0.200, 2),
        ("Spindle Stall Underspeed Trip LL", 12000.0, 500.0, 0.050, 0.100, 4),
        
        # Var 2: Porous Air Bearing Supply Pressure [bar]
        ("Bearing Air Overpressure Trip HH", 7.5, 0.2, 0.100, 0.100, 3),
        ("Bearing Air High Warning H", 6.8, 0.2, 0.250, 0.200, 2),
        ("Bearing Air Low Warning L", 5.2, 0.2, 0.250, 0.200, 3),
        ("Bearing Air Depressurization Trip LL", 4.6, 0.2, 0.050, 0.100, 4),
        
        # Var 3: Coriolis Mass Paint Flow [cc/min]
        ("Paint Flow Overdosing Trip HH", 520.0, 10.0, 0.080, 0.100, 4),
        ("Paint Flow High Warning H", 450.0, 10.0, 0.200, 0.200, 2),
        ("Paint Flow Low Warning L", 80.0, 10.0, 0.200, 0.200, 2),
        ("Paint Flow Underdosing Blockage Trip LL", 35.0, 5.0, 0.080, 0.100, 4),
        
        # Var 4: Paint Fluid Delivery Tip Pressure [bar]
        ("Fluid Tip Overpressure Trip HH", 8.5, 0.2, 0.050, 0.100, 4),
        ("Fluid Tip Pressure High Warning H", 7.2, 0.2, 0.200, 0.200, 2),
        ("Fluid Tip Pressure Low Warning L", 2.2, 0.2, 0.200, 0.200, 2),
        ("Fluid Tip Cavitation Loss Trip LL", 1.4, 0.2, 0.050, 0.100, 4),
        
        # Var 5: SA1 Inner Shaping Air Pressure [bar]
        ("SA1 Inner Shroud Overpressure Trip HH", 6.2, 0.15, 0.080, 0.100, 3),
        ("SA1 Inner Shroud High Warning H", 5.6, 0.15, 0.200, 0.200, 2),
        ("SA1 Inner Shroud Low Warning L", 0.9, 0.15, 0.200, 0.200, 2),
        ("SA1 Inner Shroud Air Loss Trip LL", 0.4, 0.10, 0.080, 0.100, 4),
        
        # Var 6: SA2 Outer Shaping Air Pressure [bar]
        ("SA2 Outer Shroud Overpressure Trip HH", 4.8, 0.15, 0.080, 0.100, 3),
        ("SA2 Outer Shroud High Warning H", 4.2, 0.15, 0.200, 0.200, 2),
        ("SA2 Outer Shroud Low Warning L", 0.7, 0.10, 0.200, 0.200, 2),
        ("SA2 Outer Shroud Vortex Loss Trip LL", 0.3, 0.10, 0.080, 0.100, 4),
        
        # Var 7: Electrostatic Negative High Voltage [-kV]
        ("Cascade High Voltage Overvoltage Trip HH", -93.0, 1.5, 0.020, 0.050, 4),
        ("Cascade High Voltage High Warning H", -88.0, 1.5, 0.100, 0.100, 2),
        ("Cascade High Voltage Low Warning L", -45.0, 1.5, 0.200, 0.200, 2),
        ("Cascade High Voltage Undervoltage Trip LL", -25.0, 1.5, 0.050, 0.100, 4),
        
        # Var 8: Corona Space Charge Current [uA]
        ("Electrostatic Leakage Overcurrent Trip HH", 240.0, 5.0, 0.010, 0.050, 4),
        ("Electrostatic Current High Warning H", 200.0, 5.0, 0.100, 0.100, 3),
        ("Electrostatic Current Low Warning L", 12.0, 2.0, 0.200, 0.200, 2),
        ("Electrostatic Open-Circuit Loss Trip LL", 3.0, 1.0, 0.100, 0.100, 3),
        
        # Var 9: Vehicle Body Ground Impedance [Ohm]
        ("Skid Earth Ground Open Fault Trip HH", 12.0, 0.5, 0.030, 0.100, 4),
        ("Skid Earth Ground Resistance High Warning H", 8.5, 0.5, 0.150, 0.200, 3),
        ("Skid Earth Ground Resistance Low Diagnostic L", 0.4, 0.1, 0.500, 0.500, 1),
        ("Skid Earth Ground Shorted Sensor Fault LL", 0.05, 0.02, 0.500, 0.500, 1),
        
        # Var 10: Booth Downdraft Velocity [m/s]
        ("Plenum Downdraft High Velocity Warning HH", 0.68, 0.03, 0.200, 0.300, 3),
        ("Plenum Downdraft Velocity High H", 0.58, 0.03, 0.400, 0.400, 2),
        ("Plenum Downdraft Velocity Low Warning L", 0.32, 0.03, 0.400, 0.400, 3),
        ("Plenum Downdraft Airflow Stoppage Trip LL", 0.24, 0.02, 0.100, 0.200, 4),
        
        # Var 11: Booth Recirculating Dry Bulb Temperature [deg C]
        ("Booth Enclosure Thermal Runaway Trip HH", 28.5, 0.5, 0.500, 0.500, 4),
        ("Booth Temperature High Warning H", 25.0, 0.5, 1.000, 1.000, 2),
        ("Booth Temperature Low Warning L", 18.5, 0.5, 1.000, 1.000, 2),
        ("Booth Chilling Freeze Protection Trip LL", 15.0, 0.5, 0.500, 0.500, 4),
        
        # Var 12: Booth Process Relative Humidity [%RH]
        ("Booth High Humidity Paint Sagging Warning HH", 78.0, 1.0, 0.500, 0.500, 3),
        ("Booth Relative Humidity High Warning H", 72.0, 1.0, 1.000, 1.000, 2),
        ("Booth Relative Humidity Low Warning L", 55.0, 1.0, 1.000, 1.000, 2),
        ("Booth Low Humidity Solvent Flash Trip LL", 48.0, 1.0, 0.500, 0.500, 4),
        
        # Var 13: Fast Color Change Solvent Flush Pressure [bar]
        ("Solvent Purge Line Overpressure Trip HH", 8.8, 0.2, 0.050, 0.100, 4),
        ("Solvent Purge Pressure High Warning H", 7.8, 0.2, 0.150, 0.200, 2),
        ("Solvent Purge Pressure Low Warning L", 5.2, 0.2, 0.150, 0.200, 2),
        ("Solvent Purge Flow Loss Trip LL", 4.0, 0.2, 0.050, 0.100, 4),
        
        # Var 14: Spindle Porous Bearing Vibration RMS [mm/s]
        ("Spindle Unbalance Destruction Trip HH", 1.85, 0.05, 0.040, 0.100, 4),
        ("Spindle Vibration High Severity Warning H", 1.20, 0.05, 0.150, 0.200, 3),
        ("Spindle Low Baseline Vibration Diagnostic L", 0.08, 0.02, 1.000, 1.000, 1),
        ("Spindle Sensor Detachment Fault LL", 0.01, 0.005, 1.000, 1.000, 1),
        
        # Var 15: Optical Bell Cup Clearance to Vehicle Body [mm]
        ("Panel Collision Imminent Emergency Trip HH", 420.0, 5.0, 0.200, 0.200, 2),
        ("Panel Distance Greater than Optimal H", 350.0, 5.0, 0.200, 0.200, 2),
        ("Panel Proximity Warning Zone L", 175.0, 5.0, 0.050, 0.100, 3),
        ("Panel Crash Avoidance E-Stop Trip LL", 130.0, 5.0, 0.010, 0.050, 4),
        
        # Var 16: LEL Combustible Solvent Vapor Concentration [%LEL]
        ("Solvent Vapor Explosive Mixture Trip HH", 20.0, 0.5, 0.020, 0.050, 4),
        ("Solvent Vapor High Warning H", 12.0, 0.5, 0.100, 0.200, 3),
        ("Solvent Vapor Drift Above Baseline L", 2.0, 0.2, 0.500, 0.500, 1),
        ("LEL Gas Sniffer Sensor Zero Fail LL", 0.05, 0.02, 1.000, 1.000, 1)
    ]
    
    for idx, (desc, trip, hyst, on_d, off_d, prio) in enumerate(alarm_specs, start=1):
        lines.append(f"    (* Alarm {idx:02d}: {desc} *)")
        lines.append(f"    Alm_TripPoint[{idx}] := {trip:.3f};")
        lines.append(f"    Alm_Hysteresis[{idx}] := {hyst:.3f};")
        lines.append(f"    Alm_OnDelayPreset_s[{idx}] := {on_d:.3f};")
        lines.append(f"    Alm_OffDelayPreset_s[{idx}] := {off_d:.3f};")
        lines.append(f"    Alm_Priority[{idx}] := {prio};")
        lines.append(f"    Alm_Active[{idx}] := FALSE;")
        lines.append(f"    Alm_Latched[{idx}] := FALSE;")
        lines.append(f"    Alm_Acked[{idx}] := TRUE;")
        lines.append(f"    Alm_Shelved[{idx}] := FALSE;")
        lines.append(f"    Alm_Escalated[{idx}] := FALSE;")
        lines.append(f"    Alm_OnDelayTmr_s[{idx}] := 0.0;")
        lines.append(f"    Alm_OffDelayTmr_s[{idx}] := 0.0;")
        lines.append(f"    Alm_UnackTmr_s[{idx}] := 0.0;")

    lines.append("")
    lines.append("    (* ==================== SPC BUFFER ZERO INITIALIZATION ==================== *)")
    for i in range(1, 51):
        lines.append(f"    spc_Buffer_WetFilm[{i}] := 32.5; (* Pre-Fill Baseline Quality Historical Buffer [um] *)")
        lines.append(f"    spc_Buffer_FlowRate[{i}] := 280.0; (* Baseline Flow Rate Buffer [cc/min] *)")
        lines.append(f"    spc_Buffer_TurbineSpeed[{i}] := 55000.0; (* Baseline Turbine Speed Buffer [rpm] *)")

    lines.append("")
    lines.append("    (* ==================== TMR DISCREPANCY TIMER ZERO INITIALIZATION ==================== *)")
    for ch in range(1, 4):
        lines.append(f"    tmr_Speed_DiscrepTimer_s[{ch}] := 0.0;")
        lines.append(f"    tmr_Speed_ChannelFault[{ch}] := FALSE;")
        lines.append(f"    tmr_Flow_DiscrepTimer_s[{ch}] := 0.0;")
        lines.append(f"    tmr_Flow_ChannelFault[{ch}] := FALSE;")
        lines.append(f"    tmr_Sa1_DiscrepTimer_s[{ch}] := 0.0;")
        lines.append(f"    tmr_Sa1_ChannelFault[{ch}] := FALSE;")
        lines.append(f"    tmr_Draft_DiscrepTimer_s[{ch}] := 0.0;")
        lines.append(f"    tmr_Draft_ChannelFault[{ch}] := FALSE;")

    lines.append("")
    lines.append("    bFirstScanDone := TRUE; (* Complete Phase 0 Matrix and System Initializations *)")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p0()
    print(f"Generated Phase 0: {len(content)} characters, {len(content.splitlines())} lines")
    with open("scratch/bell_atomizer_paint/phase0.st", "w", encoding="utf-8") as f:
        f.write(content)
