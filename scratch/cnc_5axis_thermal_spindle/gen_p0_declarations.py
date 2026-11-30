"""
scratch/cnc_5axis_thermal_spindle/gen_p0_declarations.py
Generates the complete Function Block header, documentation comments,
and exhaustive VAR_INPUT, VAR_OUTPUT, and VAR declarations with bracketed physical units.
Target size: ~70,000 - 80,000 characters.
"""

def generate_p0():
    lines = []
    lines.append("FUNCTION_BLOCK FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation")
    lines.append("(* ========================================================================================= *)")
    lines.append("(* CYBER-PHYSICAL 5-AXIS GANTRY HIGH-PRECISION CNC MACHINING CENTER COMPENSATION CONTROLLER  *)")
    lines.append("(* Domain: Heavy Metallurgy & Mechanical Engineering - Precision Aerospace Gantry Machining *)")
    lines.append("(* Target Asset: 5-Axis Gantry High-Speed Machining Center (Monolithic Titanium Ti-6Al-4V)   *)")
    lines.append("(* Spindle Specification: 24,000 [rpm], 45.0 [kW] Synchronous Motor Spindle, 35.0 [Nm]       *)")
    lines.append("(* Embedded Instrumentation:                                                               *)")
    lines.append("(*   - 16-Zone Embedded Thermal Observers: 8 Dual-Element RTD Triads + 8 FBG Bragg Gratings *)")
    lines.append("(*   - Real-Time 3D Volumetric Tool Center Point (TCP) Kinematic Error Mapping using HTM    *)")
    lines.append("(*   - High-Speed Dual-Bridge Piezoelectric Micro-Actuator Spindle Tilt Correction (X/Y)    *)")
    lines.append("(*   - 70-bar High-Pressure Through-Spindle Coolant (TSC) Pressure & Temperature Cascade PID *)")
    lines.append("(*   - Dynamic Triaxial Cutting Force (Fx, Fy, Fz) & Vibration (Ax, Ay, Az) Observers      *)")
    lines.append("(*   - Automatic Laser Tool Setter with Sub-Micron Runout & Wear Compensation Measurement  *)")
    lines.append("(*   - Altintas-Budak Dynamic Regenerative Chatter Stability Lobes & Spindle Speed Override *)")
    lines.append("(*   - First-Principles 8x8 Discrete State-Space Model with Kalman Innovation Filtering     *)")
    lines.append("(*   - Receding-Horizon Model Predictive Control (MPC) with Unrolled N=8 Horizon & PGD      *)")
    lines.append("(*   - Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting (22 Triads)         *)")
    lines.append("(*   - 17-State Deterministic PackML FSM with 12 Aerospace Monolithic Titanium Subphases    *)")
    lines.append("(*   - ANSI/ISA-18.2 Multi-Tier Process Alarms (32 Points) with Deadband & Debounce         *)")
    lines.append("(*   - ISO 13849-1 Category 4 Performance Level e (PL e) / SIL 3 Safety Instrumented System *)")
    lines.append("(*   - 32-Bit Telemetry, Bearing Defect Frequencies (BPFO/BPFI/BSF/FTF) & Rolling 50-SPC    *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # ------------------ VAR_INPUT ------------------
    lines.append("VAR_INPUT")
    lines.append("    (* Master Execution, Safety & Mode Supervisions *)")
    lines.append("    bEnableMasterCtrl               : BOOL := FALSE;    (* Master controller execution supervisor enable [bool] *)")
    lines.append("    bSafetyDoorClosed_ChA           : BOOL := FALSE;    (* Machine enclosure perimeter guard interlock Channel A [bool] *)")
    lines.append("    bSafetyDoorClosed_ChB           : BOOL := FALSE;    (* Machine enclosure perimeter guard interlock Channel B [bool] *)")
    lines.append("    bEmergencyStop_ChA              : BOOL := TRUE;     (* Hardwired emergency stop safety circuit Channel A (Active Low) [bool] *)")
    lines.append("    bEmergencyStop_ChB              : BOOL := TRUE;     (* Hardwired emergency stop safety circuit Channel B (Active Low) [bool] *)")
    lines.append("    bSafetyResetPushbutton          : BOOL := FALSE;    (* Operator safety latch manual reset command pushbutton [bool] *)")
    lines.append("    bAutoModeSelected               : BOOL := FALSE;    (* CNC Operational Mode: TRUE=Automatic Production, FALSE=Manual Setup [bool] *)")
    lines.append("    bSetupModeInterlockKey          : BOOL := FALSE;    (* Supervisory key-switch interlock for Category 4 SLS manual jog [bool] *)")
    lines.append("    bAcknowledgeAlarms              : BOOL := FALSE;    (* Operator master alarm acknowledge command pushbutton [bool] *)")
    lines.append("    rSampleTimeCycle_Ts             : REAL := 0.001;    (* Deterministic PLC cyclic task execution sample period [s] *)")
    lines.append("    bFeedHoldCmd                    : BOOL := FALSE;    (* Operator / NC program feed hold active command [bool] *)")
    lines.append("    bSpindleEnableCmd               : BOOL := FALSE;    (* Spindle synchronous motor drive enable command [bool] *)")
    lines.append("    bThroughSpindleCoolantEnable    : BOOL := FALSE;    (* 70-bar high pressure through spindle coolant enable [bool] *)")
    lines.append("    bLaserToolSetterEnable          : BOOL := FALSE;    (* Non-contact laser tool setter automated measurement enable [bool] *)")
    lines.append("    bActiveCompensationEnable       : BOOL := TRUE;     (* Real-time 3D volumetric thermal TCP compensation enable [bool] *)")
    lines.append("    bPiezoMicroActuatorEnable       : BOOL := TRUE;     (* High-speed dual-bridge piezo tilt actuator enable [bool] *)")
    lines.append("    bChatterSuppressionEnable       : BOOL := TRUE;     (* Altintas-Budak dynamic regenerative chatter suppression enable [bool] *)")
    lines.append("")

    lines.append("    (* Linear Gantry Direct Absolute Optical Scale Feedback (Channel A / B / C 2oo3 Triads) *)")
    lines.append("    rLinearScaleX_ChA_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel A [mm] *)")
    lines.append("    rLinearScaleX_ChB_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel B [mm] *)")
    lines.append("    rLinearScaleX_ChC_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel C [mm] *)")
    lines.append("    rLinearScaleY1_ChA_Pos          : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel A [mm] *)")
    lines.append("    rLinearScaleY1_ChB_Pos          : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel B [mm] *)")
    lines.append("    rLinearScaleY1_ChC_Pos          : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel C [mm] *)")
    lines.append("    rLinearScaleY2_ChA_Pos          : REAL := 0.0;      (* Y2 slave gantry direct optical linear scale Channel A [mm] *)")
    lines.append("    rLinearScaleY2_ChB_Pos          : REAL := 0.0;      (* Y2 slave gantry direct optical linear scale Channel B [mm] *)")
    lines.append("    rLinearScaleY2_ChC_Pos          : REAL := 0.0;      (* Y2 slave gantry direct optical linear scale Channel C [mm] *)")
    lines.append("    rLinearScaleZ_ChA_Pos           : REAL := 0.0;      (* Z-axis vertical ram direct optical linear scale Channel A [mm] *)")
    lines.append("    rLinearScaleZ_ChB_Pos           : REAL := 0.0;      (* Z-axis vertical ram direct optical linear scale Channel B [mm] *)")
    lines.append("    rLinearScaleZ_ChC_Pos           : REAL := 0.0;      (* Z-axis vertical ram direct optical linear scale Channel C [mm] *)")
    lines.append("")

    lines.append("    (* Dual-Axis Rotary Table / Trunnion Direct Optical Scale Feedback (Channel A / B / C 2oo3 Triads) *)")
    lines.append("    rRotaryScaleA_ChA_Pos           : REAL := 0.0;      (* A-axis tilting trunnion high-resolution rotary encoder Channel A [deg] *)")
    lines.append("    rRotaryScaleA_ChB_Pos           : REAL := 0.0;      (* A-axis tilting trunnion high-resolution rotary encoder Channel B [deg] *)")
    lines.append("    rRotaryScaleA_ChC_Pos           : REAL := 0.0;      (* A-axis tilting trunnion high-resolution rotary encoder Channel C [deg] *)")
    lines.append("    rRotaryScaleC_ChA_Pos           : REAL := 0.0;      (* C-axis rotary table high-resolution rotary encoder Channel A [deg] *)")
    lines.append("    rRotaryScaleC_ChB_Pos           : REAL := 0.0;      (* C-axis rotary table high-resolution rotary encoder Channel B [deg] *)")
    lines.append("    rRotaryScaleC_ChC_Pos           : REAL := 0.0;      (* C-axis rotary table high-resolution rotary encoder Channel C [deg] *)")
    lines.append("")

    lines.append("    (* 16-Zone Embedded Resistance Temperature Detector (RTD) Sensor Triads (ChA / ChB / ChC) *)")
    rtd_zones = [
        ("FrontBrgUpper", "Front hybrid ceramic bearing outer ring upper sector RTD"),
        ("FrontBrgLower", "Front hybrid ceramic bearing outer ring lower sector RTD"),
        ("RearBrg", "Rear high-precision cylindrical roller bearing RTD"),
        ("StatorCoreFront", "Spindle synchronous motor stator core front winding RTD"),
        ("StatorCoreMid", "Spindle synchronous motor stator core central iron RTD"),
        ("StatorCoreRear", "Spindle synchronous motor stator core rear winding RTD"),
        ("RotorCoolingSleeve", "Spindle internal liquid cooling jacket return sleeve RTD"),
        ("ColumnBaseRef", "Machine tool heavy cast-iron column foundation reference RTD")
    ]
    for tag, desc in rtd_zones:
        lines.append(f"    rRTD_{tag}_ChA                  : REAL := 20.0;     (* {desc} Channel A [deg C] *)")
        lines.append(f"    rRTD_{tag}_ChB                  : REAL := 20.0;     (* {desc} Channel B [deg C] *)")
        lines.append(f"    rRTD_{tag}_ChC                  : REAL := 20.0;     (* {desc} Channel C [deg C] *)")
    lines.append("")

    lines.append("    (* 16-Zone Embedded Fiber Bragg Grating (FBG) Optical Interrogator Sensors *)")
    fbg_zones = [
        ("Axial_FBG1", "Spindle outer housing axial strain-isolated FBG node 1"),
        ("Axial_FBG2", "Spindle outer housing axial strain-isolated FBG node 2"),
        ("Axial_FBG3", "Spindle outer housing axial strain-isolated FBG node 3"),
        ("Axial_FBG4", "Spindle outer housing axial strain-isolated FBG node 4"),
        ("Radial_FBG5", "Spindle nose radial circumference 0 deg FBG node 5"),
        ("Radial_FBG6", "Spindle nose radial circumference 90 deg FBG node 6"),
        ("Radial_FBG7", "Spindle nose radial circumference 180 deg FBG node 7"),
        ("Radial_FBG8", "Spindle nose radial circumference 270 deg FBG node 8")
    ]
    for tag, desc in fbg_zones:
        lines.append(f"    rFBG_Wavelength_{tag}           : REAL := 1550.000; (* {desc} Bragg center wavelength [nm] *)")
        lines.append(f"    rFBG_TempEquiv_{tag}            : REAL := 20.0;     (* {desc} interrogator calibrated temp [deg C] *)")
    lines.append("")

    lines.append("    (* Dynamic Triaxial Cutting Force Piezoelectric Dynamometer (ChA / ChB / ChC Triads) *)")
    lines.append("    rCuttingForceFx_ChA             : REAL := 0.0;      (* Spindle nose cutting force component Fx Channel A [N] *)")
    lines.append("    rCuttingForceFx_ChB             : REAL := 0.0;      (* Spindle nose cutting force component Fx Channel B [N] *)")
    lines.append("    rCuttingForceFx_ChC             : REAL := 0.0;      (* Spindle nose cutting force component Fx Channel C [N] *)")
    lines.append("    rCuttingForceFy_ChA             : REAL := 0.0;      (* Spindle nose cutting force component Fy Channel A [N] *)")
    lines.append("    rCuttingForceFy_ChB             : REAL := 0.0;      (* Spindle nose cutting force component Fy Channel B [N] *)")
    lines.append("    rCuttingForceFy_ChC             : REAL := 0.0;      (* Spindle nose cutting force component Fy Channel C [N] *)")
    lines.append("    rCuttingForceFz_ChA             : REAL := 0.0;      (* Spindle nose cutting force component Fz Channel A [N] *)")
    lines.append("    rCuttingForceFz_ChB             : REAL := 0.0;      (* Spindle nose cutting force component Fz Channel B [N] *)")
    lines.append("    rCuttingForceFz_ChC             : REAL := 0.0;      (* Spindle nose cutting force component Fz Channel C [N] *)")
    lines.append("")

    lines.append("    (* Dynamic Spindle High-Frequency Triaxial Vibration Accelerometers (ChA / ChB / ChC Triads) *)")
    lines.append("    rSpindleAccelAx_ChA             : REAL := 0.0;      (* High-frequency piezo accelerometer Ax Channel A [g] *)")
    lines.append("    rSpindleAccelAx_ChB             : REAL := 0.0;      (* High-frequency piezo accelerometer Ax Channel B [g] *)")
    lines.append("    rSpindleAccelAx_ChC             : REAL := 0.0;      (* High-frequency piezo accelerometer Ax Channel C [g] *)")
    lines.append("    rSpindleAccelAy_ChA             : REAL := 0.0;      (* High-frequency piezo accelerometer Ay Channel A [g] *)")
    lines.append("    rSpindleAccelAy_ChB             : REAL := 0.0;      (* High-frequency piezo accelerometer Ay Channel B [g] *)")
    lines.append("    rSpindleAccelAy_ChC             : REAL := 0.0;      (* High-frequency piezo accelerometer Ay Channel C [g] *)")
    lines.append("    rSpindleAccelAz_ChA             : REAL := 0.0;      (* High-frequency piezo accelerometer Az Channel A [g] *)")
    lines.append("    rSpindleAccelAz_ChB             : REAL := 0.0;      (* High-frequency piezo accelerometer Az Channel B [g] *)")
    lines.append("    rSpindleAccelAz_ChC             : REAL := 0.0;      (* High-frequency piezo accelerometer Az Channel C [g] *)")
    lines.append("")

    lines.append("    (* 70-bar High-Pressure Through-Spindle Coolant (TSC) Instrumentation *)")
    lines.append("    rTSCDeliveryPressure_ChA        : REAL := 0.0;      (* 70-bar TSC pump manifold pressure Channel A [bar] *)")
    lines.append("    rTSCDeliveryPressure_ChB        : REAL := 0.0;      (* 70-bar TSC pump manifold pressure Channel B [bar] *)")
    lines.append("    rTSCDeliveryPressure_ChC        : REAL := 0.0;      (* 70-bar TSC pump manifold pressure Channel C [bar] *)")
    lines.append("    rTSCCoolantTemp_ChA             : REAL := 20.0;     (* TSC chiller delivery supply coolant temperature ChA [deg C] *)")
    lines.append("    rTSCCoolantTemp_ChB             : REAL := 20.0;     (* TSC chiller delivery supply coolant temperature ChB [deg C] *)")
    lines.append("    rTSCCoolantTemp_ChC             : REAL := 20.0;     (* TSC chiller delivery supply coolant temperature ChC [deg C] *)")
    lines.append("    rTSCReturnFlowRate              : REAL := 0.0;      (* TSC coolant return turbine volumetric flow rate [L/min] *)")
    lines.append("    rTSCFilterDifferentialPressure  : REAL := 0.0;      (* TSC 5-micron suction duplex filter differential pressure [bar] *)")
    lines.append("")

    lines.append("    (* Spindle Synchronous Motor Drive Telemetry & Mechanical Clamping Interlocks *)")
    lines.append("    rSpindleActualSpeed_rpm         : REAL := 0.0;      (* Spindle actual synchronous rotational speed [rpm] *)")
    lines.append("    rSpindleMotorCurrent_Arms       : REAL := 0.0;      (* Synchronous motor inverter RMS output phase current [A] *)")
    lines.append("    rSpindleOutputTorque_Nm         : REAL := 0.0;      (* Spindle shaft active electromagnetic torque [Nm] *)")
    lines.append("    rInverterHeatSinkTemp_degC      : REAL := 25.0;     (* Spindle regenerative inverter IGBT heat sink temperature [deg C] *)")
    lines.append("    rDrawbarClampingForce_kN        : REAL := 18.0;     (* HSK-A63 / HSK-A100 hydraulic tool retention drawbar force [kN] *)")
    lines.append("    rSpindleAirSealPurgePressure_bar: REAL := 1.5;      (* Spindle labyrinth positive pressure air seal purge [bar] *)")
    lines.append("")

    lines.append("    (* Automatic Non-Contact Laser Tool Setter with Sub-Micron Runout Measurement *)")
    lines.append("    bLaserBeamOccluded              : BOOL := FALSE;    (* Optical laser micro-beam interruption trigger flag [bool] *)")
    lines.append("    rLaserMeasuredRunout_um         : REAL := 0.0;      (* Sub-micron dynamic tool runout at 3,000 rpm calibration [um] *)")
    lines.append("    rLaserMeasuredToolLength_mm     : REAL := 150.0;    (* Calibrated absolute tool reference gage length [mm] *)")
    lines.append("    rLaserMeasuredToolRadius_mm     : REAL := 10.0;     (* Calibrated absolute tool cutting radius [mm] *)")
    lines.append("")

    lines.append("    (* High-Speed Dual-Bridge Piezoelectric Micro-Actuators Feedback *)")
    lines.append("    rPiezoTiltActualX_um            : REAL := 0.0;      (* Piezo bridge X-axis direct capacitive displacement sensor [um] *)")
    lines.append("    rPiezoTiltActualY_um            : REAL := 0.0;      (* Piezo bridge Y-axis direct capacitive displacement sensor [um] *)")
    lines.append("    rPiezoSupplyVoltage_V           : REAL := 0.0;      (* High-voltage operational amplifier rail DC bus voltage [V] *)")
    lines.append("")

    lines.append("    (* Programmed NC Trajectory Setpoints & Operational Targets *)")
    lines.append("    rProgrammedFeedrate_mm_min      : REAL := 1000.0;   (* Active NC interpolated path programmed cutting feedrate [mm/min] *)")
    lines.append("    rProgrammedSpindleSpeed_rpm     : REAL := 12000.0;  (* Active NC programmed spindle rotational speed setpoint [rpm] *)")
    lines.append("    rNominalTSC_PressureSetpoint_bar: REAL := 70.0;     (* Programmed through-spindle coolant target pressure [bar] *)")
    lines.append("    rTargetCoolantTempSetpoint_degC : REAL := 20.0;     (* Active chiller precision coolant temperature setpoint [deg C] *)")
    lines.append("    rVolumetricCompGainScale        : REAL := 1.0;      (* Volumetric error vector injection scaling gain factor [ratio] *)")
    lines.append("END_VAR")
    lines.append("")

    # ------------------ VAR_OUTPUT ------------------
    lines.append("VAR_OUTPUT")
    lines.append("    (* Master Controller & Supervisory Status Flags *)")
    lines.append("    bControllerReady                : BOOL := FALSE;    (* All safety preconditions qualified and controller initialized [bool] *)")
    lines.append("    bControllerActive               : BOOL := FALSE;    (* Thermal compensation and active control loops operational [bool] *)")
    lines.append("    bControllerError                : BOOL := FALSE;    (* Critical fault latched requiring manual acknowledge [bool] *)")
    lines.append("    bSafetyCircuitOK                : BOOL := FALSE;    (* ISO 13849-1 Category 4 dual-channel safety loops closed [bool] *)")
    lines.append("    bAlarmActive                    : BOOL := FALSE;    (* ANSI/ISA-18.2 unacknowledged or un-cleared active alarm flag [bool] *)")
    lines.append("    bEStopTripped                   : BOOL := FALSE;    (* Emergency stop circuit activated (latched safety state) [bool] *)")
    lines.append("")

    lines.append("    (* Real-Time 3D Volumetric Tool Center Point (TCP) Spatial Compensation Offsets *)")
    lines.append("    rCompensatedOffsetTCP_X         : REAL := 0.0;      (* Real-time dynamic TCP spatial correction offset X-axis [um] *)")
    lines.append("    rCompensatedOffsetTCP_Y         : REAL := 0.0;      (* Real-time dynamic TCP spatial correction offset Y-axis [um] *)")
    lines.append("    rCompensatedOffsetTCP_Z         : REAL := 0.0;      (* Real-time dynamic TCP spatial correction offset Z-axis [um] *)")
    lines.append("    rCompensatedOffsetTilt_A        : REAL := 0.0;      (* Real-time dynamic trunnion angular correction offset A-axis [mdeg] *)")
    lines.append("    rCompensatedOffsetRot_C         : REAL := 0.0;      (* Real-time dynamic rotary table angular correction offset C-axis [mdeg] *)")
    lines.append("")

    lines.append("    (* Spindle Multi-Point Thermal Expansion & Structural Drift Diagnostics *)")
    lines.append("    rSpindleAxialThermalGrowth_um   : REAL := 0.0;      (* Calculated total spindle shaft axial elongation [um] *)")
    lines.append("    rSpindleRadialThermalDriftX_um  : REAL := 0.0;      (* Calculated spindle housing radial thermal drift X-axis [um] *)")
    lines.append("    rSpindleRadialThermalDriftY_um  : REAL := 0.0;      (* Calculated spindle housing radial thermal drift Y-axis [um] *)")
    lines.append("    rMaxObservedThermalGradient_degC: REAL := 0.0;      (* Maximum spatial thermal gradient across 16 sensor zones [deg C] *)")
    lines.append("    bSpindleThermalStabilized       : BOOL := FALSE;    (* Spindle thermal rate of change below 0.05 deg C / min [bool] *)")
    lines.append("")

    lines.append("    (* High-Speed Dual-Bridge Piezoelectric Micro-Actuator Command Signals *)")
    lines.append("    rPiezoCommandVoltageX_V         : REAL := 0.0;      (* High-voltage amplifier command voltage for piezo bridge X [V] *)")
    lines.append("    rPiezoCommandVoltageY_V         : REAL := 0.0;      (* High-voltage amplifier command voltage for piezo bridge Y [V] *)")
    lines.append("    rPiezoTargetOffset_X_um         : REAL := 0.0;      (* Piezo commanded micro-deflection cancellation offset X [um] *)")
    lines.append("    rPiezoTargetOffset_Y_um         : REAL := 0.0;      (* Piezo commanded micro-deflection cancellation offset Y [um] *)")
    lines.append("    bPiezoActuatorSaturated         : BOOL := FALSE;    (* Piezo stroke saturation alert (> 48.0 um out of 50.0 um) [bool] *)")
    lines.append("")

    lines.append("    (* 70-bar High-Pressure Through-Spindle Coolant (TSC) Actuator Command Cascades *)")
    lines.append("    rTSCHighPressurePumpSpeedCmd_pct: REAL := 0.0;      (* TSC variable frequency drive (VFD) speed command percentage [ % ] *)")
    lines.append("    rTSCProportionalPressureValveCmd: REAL := 0.0;      (* TSC proportional pressure bypass valve servo command [ % ] *)")
    lines.append("    rTSCChillerMixingValveCmd_pct   : REAL := 0.0;      (* TSC chiller thermal bypass proportional mixing valve [ % ] *)")
    lines.append("    rTSCActualPressure_bar          : REAL := 0.0;      (* Voted delivery pressure across TSC manifold [bar] *)")
    lines.append("    bTSCCoolantFlowActive           : BOOL := FALSE;    (* TSC delivery verified above minimum threshold [bool] *)")
    lines.append("")

    lines.append("    (* Altintas-Budak Regenerative Chatter Suppressor & Adaptive Overrides *)")
    lines.append("    rAdaptiveSpindleSpeedOverride_rpm: REAL := 0.0;     (* Dynamic spindle speed oscillation (SSO) delta command [rpm] *)")
    lines.append("    rAdaptiveFeedrateOverride_pct   : REAL := 100.0;    (* Dynamic adaptive feedrate override command percentage [ % ] *)")
    lines.append("    bRegenerativeChatterDetected    : BOOL := FALSE;    (* High-frequency chatter spectral energy threshold exceeded [bool] *)")
    lines.append("    rChatterSpectralRatio           : REAL := 0.0;      (* Ratio of chatter spectral power to tooth-passing frequency [ratio] *)")
    lines.append("")

    lines.append("    (* In-Process Tool Health, Runout & Wear Compensation *)")
    lines.append("    rMeasuredToolRunout_um          : REAL := 0.0;      (* Latched laser tool runout measurement [um] *)")
    lines.append("    rToolWearFlankCompensation_um   : REAL := 0.0;      (* Usui-Kramer dynamic tool flank wear axial compensation [um] *)")
    lines.append("    bToolWearLimitExceeded          : BOOL := FALSE;    (* Tool flank wear VB exceeds maximum allowable threshold [bool] *)")
    lines.append("    bLaserMeasurementCompleted      : BOOL := FALSE;    (* Laser tool setting calibration sequence finished [bool] *)")
    lines.append("")

    lines.append("    (* Deterministic PackML Finite State Machine Telemetry *)")
    lines.append("    nPackML_StateCurrent            : DINT := 0;        (* Current PackML state enumeration index [DINT] *)")
    lines.append("    sPackML_StateName               : STRING(32) := 'UNDEFINED'; (* Human-readable PackML state name descriptor [STRING] *)")
    lines.append("    nMachiningSubphase              : DINT := 0;        (* Active aerospace monolithic titanium machining subphase [DINT] *)")
    lines.append("    rPackML_StateDwellTime_s        : REAL := 0.0;      (* Continuous elapsed dwell timer in current PackML state [s] *)")
    lines.append("")

    lines.append("    (* ANSI/ISA-18.2 Process Alarm Trip Summary Words *)")
    lines.append("    dwAlarmTripRegister1            : DWORD := 16#00000000; (* Alarm Trip Register 1: Spindle thermal & bearing trips [dword] *)")
    lines.append("    dwAlarmTripRegister2            : DWORD := 16#00000000; (* Alarm Trip Register 2: TSC pressure & piezo saturation [dword] *)")
    lines.append("    dwAlarmTripRegister3            : DWORD := 16#00000000; (* Alarm Trip Register 3: Force, chatter & tool wear alarms [dword] *)")
    lines.append("    dwAlarmTripRegister4            : DWORD := 16#00000000; (* Alarm Trip Register 4: Gantry yaw skew & scale discrepancy [dword] *)")
    lines.append("    bAlarmUnacknowledgedPresent     : BOOL := FALSE;    (* Flag indicating unacknowledged active alarms present [bool] *)")
    lines.append("    bAlarmPriorityEscalated         : BOOL := FALSE;    (* Latched priority escalation due to operator timeout [bool] *)")
    lines.append("")

    lines.append("    (* ISO 13849-1 Category 4 PL e Safety Instrumented Functions (SIFs) Status *)")
    lines.append("    bSIF1_EStop_Safe                : BOOL := FALSE;    (* SIF 1: Dual-channel emergency stop circuit healthy [bool] *)")
    lines.append("    bSIF2_PerimeterDoor_Safe        : BOOL := FALSE;    (* SIF 2: Machine enclosure safety interlock door locked [bool] *)")
    lines.append("    bSIF3_SOS_Active                : BOOL := FALSE;    (* SIF 3: Safe Operational Stop (SOS) standstill monitoring active [bool] *)")
    lines.append("    bSIF4_SLS_Active                : BOOL := FALSE;    (* SIF 4: Safe Limited Speed (SLS) supervised (< 2 m/min) [bool] *)")
    lines.append("    bSIF5_STO_Tripped               : BOOL := FALSE;    (* SIF 5: Safe Torque Off (STO) inverter pulse block activated [bool] *)")
    lines.append("    bSIF6_SS1_Active                : BOOL := FALSE;    (* SIF 6: Safe Stop 1 (SS1) controlled ramp deceleration active [bool] *)")
    lines.append("    bSIF7_SBT_Passed                : BOOL := FALSE;    (* SIF 7: Safe Brake Test (SBT) dual vertical ram brakes verified [bool] *)")
    lines.append("    bSIF8_DrawbarClamped_Safe       : BOOL := FALSE;    (* SIF 8: Tool retention drawbar force fully qualified [bool] *)")
    lines.append("")

    lines.append("    (* 32-Bit Bit-Packed Industrial Telemetry & Real-Time SPC Engine Analytics *)")
    lines.append("    dwTelemetryReg1_SpindleDrive    : DWORD := 16#00000000; (* Bit-packed telemetry register 1: Spindle speed, torque, load [dword] *)")
    lines.append("    dwTelemetryReg2_ThermalPiezo    : DWORD := 16#00000000; (* Bit-packed telemetry register 2: Thermal growth & piezo state [dword] *)")
    lines.append("    dwTelemetryReg3_TSC_Tool        : DWORD := 16#00000000; (* Bit-packed telemetry register 3: TSC pressure & tool wear [dword] *)")
    lines.append("    dwTelemetryReg4_SafetyPackML    : DWORD := 16#00000000; (* Bit-packed telemetry register 4: Safety & PackML state word [dword] *)")
    lines.append("    rBearingFaultFreq_BPFO_Hz       : REAL := 0.0;      (* Ceramic ball bearing outer race defect frequency BPFO [Hz] *)")
    lines.append("    rBearingFaultFreq_BPFI_Hz       : REAL := 0.0;      (* Ceramic ball bearing inner race defect frequency BPFI [Hz] *)")
    lines.append("    rBearingFaultFreq_BSF_Hz        : REAL := 0.0;      (* Ceramic ball bearing ball spin defect frequency BSF [Hz] *)")
    lines.append("    rBearingFaultFreq_FTF_Hz        : REAL := 0.0;      (* Ceramic ball bearing cage fundamental train frequency FTF [Hz] *)")
    lines.append("    rSPC_VolumetricError_Mean_um    : REAL := 0.0;      (* Rolling 50-part sample mean volumetric TCP error [um] *)")
    lines.append("    rSPC_VolumetricError_StdDev_um  : REAL := 0.0;      (* Rolling 50-part sample standard deviation volumetric error [um] *)")
    lines.append("    rSPC_Capability_Cp              : REAL := 0.0;      (* Rolling 50-part short-term process capability index Cp [ratio] *)")
    lines.append("    rSPC_Capability_Cpk             : REAL := 0.0;      (* Rolling 50-part minimum process capability index Cpk [ratio] *)")
    lines.append("END_VAR")
    lines.append("")

    # ------------------ VAR (Internal Variables) ------------------
    lines.append("VAR")
    lines.append("    (* Execution Supervision & Scan Cycle Timers *)")
    lines.append("    bFirstScanExecuted              : BOOL := FALSE;    (* Cold start initialization latch bit [bool] *)")
    lines.append("    nCycleCounter                   : UDINT := 0;       (* Continuous PLC deterministic scan loop counter [counts] *)")
    lines.append("    rScanTimeSec                    : REAL := 0.001;    (* Filtered scan period measured [s] *)")
    lines.append("")

    lines.append("    (* 2oo3 Sensor Voting Structures across 22 Triads *)")
    triad_names = [
        ("ScaleX", "Linear scale X-axis position", "mm", 0.005),
        ("ScaleY1", "Linear scale Y1 master gantry position", "mm", 0.005),
        ("ScaleY2", "Linear scale Y2 slave gantry position", "mm", 0.005),
        ("ScaleZ", "Linear scale Z vertical ram position", "mm", 0.005),
        ("ScaleA", "Rotary scale A-axis trunnion position", "deg", 0.002),
        ("ScaleC", "Rotary scale C-axis rotary table position", "deg", 0.002),
        ("RTD_FrontBrgUpper", "Front bearing upper RTD temp", "deg C", 2.0),
        ("RTD_FrontBrgLower", "Front bearing lower RTD temp", "deg C", 2.0),
        ("RTD_RearBrg", "Rear bearing RTD temp", "deg C", 2.0),
        ("RTD_StatorFront", "Stator core front winding RTD temp", "deg C", 3.0),
        ("RTD_StatorMid", "Stator core central iron RTD temp", "deg C", 3.0),
        ("RTD_StatorRear", "Stator core rear winding RTD temp", "deg C", 3.0),
        ("RTD_CoolingSleeve", "Rotor cooling return sleeve RTD temp", "deg C", 1.5),
        ("RTD_ColumnBase", "Column base reference RTD temp", "deg C", 1.0),
        ("Force_Fx", "Cutting force component Fx", "N", 50.0),
        ("Force_Fy", "Cutting force component Fy", "N", 50.0),
        ("Force_Fz", "Cutting force component Fz", "N", 50.0),
        ("Vib_Ax", "Vibration accelerometer Ax", "g", 0.2),
        ("Vib_Ay", "Vibration accelerometer Ay", "g", 0.2),
        ("Vib_Az", "Vibration accelerometer Az", "g", 0.2),
        ("TSC_Pressure", "TSC delivery line coolant pressure", "bar", 3.0),
        ("TSC_Temp", "TSC delivery line coolant temperature", "deg C", 1.5)
    ]
    for tag, desc, unit, tol in triad_names:
        lines.append(f"    (* Triad: {tag} - {desc} [{unit}] *)")
        lines.append(f"    rVoted_{tag}                    : REAL := 0.0;      (* Voted 2oo3 median output [{unit}] *)")
        lines.append(f"    rPrevVoted_{tag}                : REAL := 0.0;      (* Previous scan voted output [{unit}] *)")
        lines.append(f"    bDiscrepancyAB_{tag}            : BOOL := FALSE;    (* Pairwise discrepancy ChA vs ChB [bool] *)")
        lines.append(f"    bDiscrepancyBC_{tag}            : BOOL := FALSE;    (* Pairwise discrepancy ChB vs ChC [bool] *)")
        lines.append(f"    bDiscrepancyCA_{tag}            : BOOL := FALSE;    (* Pairwise discrepancy ChC vs ChA [bool] *)")
        lines.append(f"    rTimerDiscrepancyA_{tag}        : REAL := 0.0;      (* Channel A discrepancy debounce qualification timer [s] *)")
        lines.append(f"    rTimerDiscrepancyB_{tag}        : REAL := 0.0;      (* Channel B discrepancy debounce qualification timer [s] *)")
        lines.append(f"    rTimerDiscrepancyC_{tag}        : REAL := 0.0;      (* Channel C discrepancy debounce qualification timer [s] *)")
        lines.append(f"    bFaultChannelA_{tag}            : BOOL := FALSE;    (* Latched hardware sensor fault Channel A [bool] *)")
        lines.append(f"    bFaultChannelB_{tag}            : BOOL := FALSE;    (* Latched hardware sensor fault Channel B [bool] *)")
        lines.append(f"    bFaultChannelC_{tag}            : BOOL := FALSE;    (* Latched hardware sensor fault Channel C [bool] *)")
        lines.append(f"    nHealthStatus_{tag}             : INT := 3;         (* 3=Triple healthy, 2=Dual degraded, 1=Single fallback, 0=Failed [int] *)")
        lines.append(f"    cTolDiscrepancy_{tag}           : REAL := {tol};    (* Pairwise discrepancy tolerance threshold [{unit}] *)")
    lines.append("")

    lines.append("    (* First-Principles Cyber-Physical Discrete State-Space Model Matrices (8x8) *)")
    lines.append("    (* States: x1=z_th [um], x2=tilt_x [mdeg], x3=tilt_y [mdeg], x4=Fc_res [N], x5=vib_chatter [g], x6=piezo_x [um], x7=piezo_y [um], x8=flank_wear [um] *)")
    for i in range(1, 9):
        for j in range(1, 9):
            lines.append(f"    rA_{i}_{j}                       : REAL := 0.0;      (* State transition matrix A element [{i},{j}] [ratio] *)")
    lines.append("")
    lines.append("    (* Input Control Matrix B (8x4) *)")
    lines.append("    (* Inputs: u1=delta_rpm_SSO [rpm], u2=feed_override [%], u3=u_piezo_x [V], u4=u_piezo_y [V] *)")
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"    rB_{i}_{j}                       : REAL := 0.0;      (* Input matrix B element [{i},{j}] [ratio] *)")
    lines.append("")
    lines.append("    (* Measurement Output Matrix C (4x8) *)")
    lines.append("    (* Measurements: y1=axial_growth [um], y2=tilt_x_obs [mdeg], y3=force_res [N], y4=vib_rms [g] *)")
    for i in range(1, 5):
        for j in range(1, 9):
            lines.append(f"    rC_{i}_{j}                       : REAL := 0.0;      (* Output matrix C element [{i},{j}] [ratio] *)")
    lines.append("")
    lines.append("    (* Direct Feedthrough Matrix D (4x4) *)")
    for i in range(1, 5):
        for j in range(1, 5):
            lines.append(f"    rD_{i}_{j}                       : REAL := 0.0;      (* Feedthrough matrix D element [{i},{j}] [ratio] *)")
    lines.append("")
    lines.append("    (* Kalman Filter Observer Gain Matrix L (8x4) *)")
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"    rL_Kalman_{i}_{j}                : REAL := 0.0;      (* Kalman observer gain matrix L element [{i},{j}] [ratio] *)")
    lines.append("")

    lines.append("    (* State Space Vectors (Current Estimate, Prediction, and Innovations) *)")
    for i in range(1, 9):
        lines.append(f"    rX_State_{i}                     : REAL := 0.0;      (* Current Kalman state estimate x_hat[{i}] *)")
        lines.append(f"    rX_Pred_{i}                      : REAL := 0.0;      (* Prior state prediction x_prior[{i}] *)")
    for j in range(1, 5):
        lines.append(f"    rU_Control_{j}                   : REAL := 0.0;      (* Control input vector u[{j}] *)")
        lines.append(f"    rY_Meas_{j}                      : REAL := 0.0;      (* Sensor measurement vector y[{j}] *)")
        lines.append(f"    rY_Est_{j}                       : REAL := 0.0;      (* Model output prediction y_hat[{j}] *)")
        lines.append(f"    rY_Innov_{j}                     : REAL := 0.0;      (* Measurement innovation residual y_tilde[{j}] *)")
    lines.append("")

    lines.append("    (* 16-Zone Lumped Parameter Thermal Network States & Heat Balance *)")
    for i in range(1, 17):
        lines.append(f"    rT_Node_{i}                      : REAL := 20.0;     (* Lumped thermal node {i} temperature state [deg C] *)")
        lines.append(f"    rQ_HeatGen_{i}                   : REAL := 0.0;      (* Lumped thermal node {i} internal heat generation [W] *)")
        lines.append(f"    rC_ThermalCap_{i}                : REAL := 1500.0;   (* Lumped thermal capacitance C_th[{i}] [J/K] *)")
    for i in range(1, 17):
        lines.append(f"    rR_ThermalRes_{i}                : REAL := 0.25;     (* Thermal resistance to cooling jacket / ambient R_th[{i}] [K/W] *)")
    lines.append("")

    lines.append("    (* 5-Axis Homogeneous Transformation Matrices (4x4) for Kinematic RTCP & TCP Volumetric Mapping *)")
    lines.append("    (* Coordinates: 0=Base, 1=Gantry X, 2=Saddle Y, 3=Ram Z, 4=Spindle Head, 5=Piezo Bridge, 6=Tool Holder, 7=TCP *)")
    htm_names = ["T_Base_Gantry", "T_Gantry_Saddle", "T_Saddle_Ram", "T_Ram_Spindle", "T_Spindle_Piezo", "T_Piezo_Tool", "T_Tool_TCP", "T_Base_TCP_Nominal", "T_Base_TCP_Actual"]
    for htm in htm_names:
        for r in range(1, 5):
            for c in range(1, 5):
                lines.append(f"    r{htm}_{r}_{c}                : REAL := 0.0;      (* Matrix {htm} element [{r},{c}] *)")
    lines.append("")

    lines.append("    (* Receding-Horizon Model Predictive Control (MPC) Horizon N=8 Variables *)")
    lines.append("    (* States x_mpc across k=0..8 (8 states each = 72 variables) *)")
    for k in range(0, 9):
        for i in range(1, 9):
            lines.append(f"    rX_Mpc_{k}_{i}                   : REAL := 0.0;      (* MPC horizon step k={k} state x[{i}] *)")
    lines.append("    (* Inputs u_mpc across k=0..7 (4 inputs each = 32 variables) *)")
    for k in range(0, 8):
        for j in range(1, 5):
            lines.append(f"    rU_Mpc_{k}_{j}                   : REAL := 0.0;      (* MPC horizon step k={k} control u[{j}] *)")
    lines.append("    (* Costate Adjoint lambda across k=0..8 (8 costates each = 72 variables) *)")
    for k in range(0, 9):
        for i in range(1, 9):
            lines.append(f"    rLambda_Mpc_{k}_{i}              : REAL := 0.0;      (* MPC adjoint costate step k={k} lambda[{i}] *)")
    lines.append("    (* Gradient g_mpc across k=0..7 (4 gradients each = 32 variables) *)")
    for k in range(0, 8):
        for j in range(1, 5):
            lines.append(f"    rGrad_Mpc_{k}_{j}                : REAL := 0.0;      (* MPC cost gradient step k={k} grad_u[{j}] *)")
    lines.append("")
    lines.append("    (* MPC Reference Targets & Quadratic Penalty Weights *)")
    for i in range(1, 9):
        lines.append(f"    rX_Reference_{i}                 : REAL := 0.0;      (* MPC state target setpoint x_ref[{i}] *)")
        lines.append(f"    rQ_Weight_{i}                    : REAL := 1.0;      (* MPC quadratic state tracking penalty Q[{i}] *)")
        lines.append(f"    rP_TerminalWeight_{i}            : REAL := 2.5;      (* MPC terminal state penalty P[{i}] *)")
    for j in range(1, 5):
        lines.append(f"    rU_Reference_{j}                 : REAL := 0.0;      (* MPC actuator baseline target u_ref[{j}] *)")
        lines.append(f"    rR_Weight_{j}                    : REAL := 0.1;      (* MPC quadratic actuator effort penalty R[{j}] *)")
        lines.append(f"    rR_DeltaWeight_{j}               : REAL := 0.5;      (* MPC quadratic actuator slew rate penalty R_delta[{j}] *)")
    lines.append("    rMPC_StepSizeAlpha              : REAL := 0.015;    (* Projected Gradient Descent line search step size [ratio] *)")
    lines.append("    rMPC_PredictedCostJ             : REAL := 0.0;      (* Calculated total quadratic horizon cost J *)")
    lines.append("")

    lines.append("    (* 70-bar Through-Spindle Coolant Closed-Loop Cascade PID Controllers *)")
    lines.append("    rTSC_PressureErrIntegral        : REAL := 0.0;      (* Pressure outer loop error integrator [bar*s] *)")
    lines.append("    rTSC_PressureErrPrev            : REAL := 0.0;      (* Previous scan pressure error for derivative [bar] *)")
    lines.append("    rTSC_TempErrIntegral            : REAL := 0.0;      (* Chiller temperature mixing loop error integrator [deg C*s] *)")
    lines.append("    rTSC_TempErrPrev                : REAL := 0.0;      (* Previous scan chiller temperature error [deg C] *)")
    lines.append("    rTSC_Kp_Press                   : REAL := 1.25;     (* Pressure proportional gain [ % / bar ] *)")
    lines.append("    rTSC_Ki_Press                   : REAL := 0.45;     (* Pressure integral gain [ % / (bar*s) ] *)")
    lines.append("    rTSC_Kd_Press                   : REAL := 0.08;     (* Pressure derivative gain [ % * s / bar ] *)")
    lines.append("    rTSC_Kp_Temp                    : REAL := 3.50;     (* Temperature proportional gain [ % / deg C ] *)")
    lines.append("    rTSC_Ki_Temp                    : REAL := 0.65;     (* Temperature integral gain [ % / (deg C*s) ] *)")
    lines.append("")

    lines.append("    (* Altintas-Budak Chatter Suppressor & Harmonic Waveform Generator *)")
    lines.append("    rChatterOscillationPhase        : REAL := 0.0;      (* Continuous phase angle for spindle speed oscillation [rad] *)")
    lines.append("    rChatterOscillationFreq_Hz      : REAL := 2.5;      (* Spindle speed oscillation modulation frequency [Hz] *)")
    lines.append("    rChatterOscillationAmp_rpm      : REAL := 350.0;    (* Spindle speed oscillation modulation amplitude [rpm] *)")
    lines.append("    rKienzle_kc11                   : REAL := 1850.0;   (* Ti-6Al-4V specific cutting force constant kc1.1 [N/mm2] *)")
    lines.append("    rKienzle_mc                     : REAL := 0.28;     (* Ti-6Al-4V chip thickness exponent mc [ratio] *)")
    lines.append("")

    lines.append("    (* Automatic Laser Tool Setter Harmonic Decomposition & Filtering *)")
    lines.append("    rLaserBufferRunout[1..16]       : ARRAY[1..16] OF REAL := [16(0.0)]; (* Circular rotary runout samples [um] *)")
    lines.append("    nLaserSampleIndex               : INT := 1;         (* Laser angular sample ring counter [int] *)")
    lines.append("    rLaserFilteredRunout            : REAL := 0.0;      (* Fourier 1st harmonic fitted peak-to-peak runout [um] *)")
    lines.append("")

    lines.append("    (* PackML Finite State Machine State & Subphase Variables *)")
    lines.append("    nPackML_StateTarget             : DINT := 1;        (* Commanded PackML target state index [DINT] *)")
    lines.append("    bPackML_StateComplete           : BOOL := FALSE;    (* Transition handshake completion flag [bool] *)")
    lines.append("    rPackML_Timer_s                 : REAL := 0.0;      (* PackML dwell execution accumulation timer [s] *)")
    lines.append("    nMachiningSubphaseTarget        : DINT := 100;      (* Active aerospace milling subphase target index [DINT] *)")
    lines.append("    bSubphaseComplete               : BOOL := FALSE;    (* Subphase step complete handshake [bool] *)")
    lines.append("    rSubphaseDwell_s                : REAL := 0.0;      (* Subphase step dwell timer [s] *)")
    lines.append("")

    lines.append("    (* ANSI/ISA-18.2 Alarm Trip Points (32 Points), Deadbands & Debounce Timers *)")
    for i in range(1, 33):
        lines.append(f"    bAlarmTrip_{i}                   : BOOL := FALSE;    (* ISA-18.2 Alarm point {i} raw trip flag [bool] *)")
        lines.append(f"    bAlarmLatched_{i}                : BOOL := FALSE;    (* ISA-18.2 Alarm point {i} qualified latched state [bool] *)")
        lines.append(f"    bAlarmAcked_{i}                  : BOOL := FALSE;    (* ISA-18.2 Alarm point {i} operator acknowledged [bool] *)")
        lines.append(f"    rAlarmTimer_{i}                  : REAL := 0.0;      (* ISA-18.2 Alarm point {i} debounce qualification timer [s] *)")
        lines.append(f"    rAlarmDebounceLimit_{i}          : REAL := 0.250;    (* ISA-18.2 Alarm point {i} qualification time threshold [s] *)")
        lines.append(f"    rAlarmLimitVal_{i}               : REAL := 100.0;    (* ISA-18.2 Alarm point {i} engineering trip limit *)")
        lines.append(f"    rAlarmDeadbandVal_{i}            : REAL := 2.0;      (* ISA-18.2 Alarm point {i} hysteresis deadband value *)")
    lines.append("")

    lines.append("    (* ISO 13849-1 Category 4 PL e Dual-Channel Cross-Monitoring Timers *)")
    lines.append("    rTimerDiscrepancyEStop          : REAL := 0.0;      (* Emergency stop dual-channel discrepancy timer [s] *)")
    lines.append("    rTimerDiscrepancyDoor           : REAL := 0.0;      (* Perimeter safety guard dual-channel discrepancy timer [s] *)")
    lines.append("    bSafetyDualChannelFaultEStop    : BOOL := FALSE;    (* Latched discrepancy fault on E-Stop circuit [bool] *)")
    lines.append("    bSafetyDualChannelFaultDoor     : BOOL := FALSE;    (* Latched discrepancy fault on safety gate circuit [bool] *)")
    lines.append("    rSafeLimitedSpeedSetpoint       : REAL := 2000.0;   (* SLS maximum allowable manual jogging speed [mm/min] *)")
    lines.append("    rSafeSpindleSpeedSetpoint       : REAL := 50.0;     (* SLS maximum allowable manual spindle speed [rpm] *)")
    lines.append("")

    lines.append("    (* Rolling 50-Part Statistical Process Control (SPC) Buffer & Gaussian Registers *)")
    lines.append("    arrSPC_VolumetricError[1..50]   : ARRAY[1..50] OF REAL := [50(0.0)]; (* Historical 50-part peak TCP volumetric error [um] *)")
    lines.append("    nSPC_BufferPointer              : INT := 1;         (* Rolling circular buffer index pointer [1..50] *)")
    lines.append("    nSPC_SampleCount                : INT := 0;         (* Total accumulated parts counted in SPC buffer [counts] *)")
    lines.append("    rSPC_Sum                        : REAL := 0.0;      (* Sum of 50-part buffer samples [um] *)")
    lines.append("    rSPC_SumSquareDiff              : REAL := 0.0;      (* Sum of squared deviations for sample variance *)")
    lines.append("    rSPC_UpperSpecLimit_um          : REAL := 3.0;      (* Part tolerance Upper Specification Limit USL [um] *)")
    lines.append("    rSPC_LowerSpecLimit_um          : REAL := -3.0;     (* Part tolerance Lower Specification Limit LSL [um] *)")
    lines.append("    rSqrtEstimator                  : REAL := 0.0;      (* Newton-Raphson standard deviation root estimator *)")
    lines.append("END_VAR")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p0()
    print(f"P0 character count: {len(s):,}")
