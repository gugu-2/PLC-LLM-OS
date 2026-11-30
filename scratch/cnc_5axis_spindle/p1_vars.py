"""
scratch/cnc_5axis_spindle/p1_vars.py
Generates Phase 1: FUNCTION_BLOCK FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation
and complete VAR_INPUT, VAR_OUTPUT, and VAR declarations.
Embeds bracketed engineering physical units across all declared variables.
"""

def generate_phase1():
    lines = []
    lines.append("FUNCTION_BLOCK FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation")
    lines.append("(* ========================================================================================= *)")
    lines.append("(* CYBER-PHYSICAL 5-AXIS GANTRY HIGH-PRECISION CNC MACHINING CENTER COMPENSATION CONTROLLER  *)")
    lines.append("(* Domain: Heavy Metallurgy & Mechanical Engineering - Aerospace High-Speed Machining       *)")
    lines.append("(* Target Asset: 5-Axis Gantry CNC Milling Center (Monolithic Titanium Ti-6Al-4V Airframes)  *)")
    lines.append("(* Core Capabilities:                                                                      *)")
    lines.append("(*   1. Multi-Point Spindle Fiber-Optic Thermal Growth Dynamic Compensation (< 1.0 [um])     *)")
    lines.append("(*   2. Piezoelectric Fast-Tool Servo (FTS) Dynamic Cutting Deflection Active Cancellation  *)")
    lines.append("(*   3. 5-Axis Kinematic RTCP (Rotation Tool Center Point) Dynamic Geometric Vector Control *)")
    lines.append("(*   4. Dynamic Cutting Force Observer & Regenerative Chatter Suppressor with Adaptive SSO   *)")
    lines.append("(*   5. 8x8 First-Principles Discrete State-Space Model with Kalman Innovation Filtering    *)")
    lines.append("(*   6. Unrolled N=8 Receding Horizon Model Predictive Control (MPC) with PGD Optimization   *)")
    lines.append("(*   7. Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting (20 Triads)        *)")
    lines.append("(*   8. 17-State Deterministic PackML Finite State Machine with 12 Aerospace Subphases       *)")
    lines.append("(*   9. ANSI/ISA-18.2 Multi-Tier Process Alarms (32 Points) with Deadband & Debounce        *)")
    lines.append("(*  10. ISO 13849-1 Category 4 PL e / SIL 3 Dual-Channel Safety Instrumented Functions      *)")
    lines.append("(*  11. 32-Bit Telemetry, Bearing Defect Frequencies (BPFO/BPFI/BSF/FTF) & Rolling 50-SPC   *)")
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
    lines.append("")
    lines.append("    (* Linear Gantry Direct Optical Scale Feedback (Channel A / B / C 2oo3 Triads) *)")
    lines.append("    rLinearScaleX_ChA_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel A [mm] *)")
    lines.append("    rLinearScaleX_ChB_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel B [mm] *)")
    lines.append("    rLinearScaleX_ChC_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel C [mm] *)")
    lines.append("    rLinearScaleY_ChA_Pos           : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel A [mm] *)")
    lines.append("    rLinearScaleY_ChB_Pos           : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel B [mm] *)")
    lines.append("    rLinearScaleY_ChC_Pos           : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel C [mm] *)")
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
    lines.append("    (* Spindle Multi-Point Fiber-Optic FBG & RTD Thermal Feedback (Channel A / B / C 2oo3 Triads) *)")
    lines.append("    rSpindleFrontBearingRTD_ChA     : REAL := 20.0;     (* Front hybrid ceramic angular contact bearing temperature ChA [deg C] *)")
    lines.append("    rSpindleFrontBearingRTD_ChB     : REAL := 20.0;     (* Front hybrid ceramic angular contact bearing temperature ChB [deg C] *)")
    lines.append("    rSpindleFrontBearingRTD_ChC     : REAL := 20.0;     (* Front hybrid ceramic angular contact bearing temperature ChC [deg C] *)")
    lines.append("    rSpindleRearBearingRTD_ChA      : REAL := 20.0;     (* Rear cylindrical roller guide bearing temperature ChA [deg C] *)")
    lines.append("    rSpindleRearBearingRTD_ChB      : REAL := 20.0;     (* Rear cylindrical roller guide bearing temperature ChB [deg C] *)")
    lines.append("    rSpindleRearBearingRTD_ChC      : REAL := 20.0;     (* Rear cylindrical roller guide bearing temperature ChC [deg C] *)")
    lines.append("    rSpindleStatorCoreRTD_ChA       : REAL := 20.0;     (* Synchronous motor stator core winding temperature ChA [deg C] *)")
    lines.append("    rSpindleStatorCoreRTD_ChB       : REAL := 20.0;     (* Synchronous motor stator core winding temperature ChB [deg C] *)")
    lines.append("    rSpindleStatorCoreRTD_ChC       : REAL := 20.0;     (* Synchronous motor stator core winding temperature ChC [deg C] *)")
    lines.append("    rSpindleHousingNoseRTD_ChA      : REAL := 20.0;     (* Spindle nose outer structural flange temperature ChA [deg C] *)")
    lines.append("    rSpindleHousingNoseRTD_ChB      : REAL := 20.0;     (* Spindle nose outer structural flange temperature ChB [deg C] *)")
    lines.append("    rSpindleHousingNoseRTD_ChC      : REAL := 20.0;     (* Spindle nose outer structural flange temperature ChC [deg C] *)")
    lines.append("    rSpindleRotorCoreFBG_ChA        : REAL := 20.0;     (* Spindle shaft internal fiber Bragg grating optical sensor ChA [deg C] *)")
    lines.append("    rSpindleRotorCoreFBG_ChB        : REAL := 20.0;     (* Spindle shaft internal fiber Bragg grating optical sensor ChB [deg C] *)")
    lines.append("    rSpindleRotorCoreFBG_ChC        : REAL := 20.0;     (* Spindle shaft internal fiber Bragg grating optical sensor ChC [deg C] *)")
    lines.append("    rSpindleToolHolderFBG_ChA       : REAL := 20.0;     (* HSK-A63 toolholder taper clamping interface FBG sensor ChA [deg C] *)")
    lines.append("    rSpindleToolHolderFBG_ChB       : REAL := 20.0;     (* HSK-A63 toolholder taper clamping interface FBG sensor ChB [deg C] *)")
    lines.append("    rSpindleToolHolderFBG_ChC       : REAL := 20.0;     (* HSK-A63 toolholder taper clamping interface FBG sensor ChC [deg C] *)")
    lines.append("    rAmbientReferenceRTD_ChA        : REAL := 20.0;     (* CNC work zone ambient reference air temperature ChA [deg C] *)")
    lines.append("    rAmbientReferenceRTD_ChB        : REAL := 20.0;     (* CNC work zone ambient reference air temperature ChB [deg C] *)")
    lines.append("    rAmbientReferenceRTD_ChC        : REAL := 20.0;     (* CNC work zone ambient reference air temperature ChC [deg C] *)")
    lines.append("    rMachineBedColumnRTD_ChA        : REAL := 20.0;     (* Polymer-concrete cast gantry column base temperature ChA [deg C] *)")
    lines.append("    rMachineBedColumnRTD_ChB        : REAL := 20.0;     (* Polymer-concrete cast gantry column base temperature ChB [deg C] *)")
    lines.append("    rMachineBedColumnRTD_ChC        : REAL := 20.0;     (* Polymer-concrete cast gantry column base temperature ChC [deg C] *)")
    lines.append("")
    lines.append("    (* Dynamic Vibration & Displacement Triads (Channel A / B / C 2oo3 Triads) *)")
    lines.append("    rVibrationAccelX_ChA            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer X ChA [g] *)")
    lines.append("    rVibrationAccelX_ChB            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer X ChB [g] *)")
    lines.append("    rVibrationAccelX_ChC            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer X ChC [g] *)")
    lines.append("    rVibrationAccelY_ChA            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Y ChA [g] *)")
    lines.append("    rVibrationAccelY_ChB            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Y ChB [g] *)")
    lines.append("    rVibrationAccelY_ChC            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Y ChC [g] *)")
    lines.append("    rVibrationAccelZ_ChA            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Z ChA [g] *)")
    lines.append("    rVibrationAccelZ_ChB            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Z ChB [g] *)")
    lines.append("    rVibrationAccelZ_ChC            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Z ChC [g] *)")
    lines.append("    rSpindleCartridgeVibZ_ChA       : REAL := 0.0;      (* Spindle ceramic bearing cartridge axial vibration probe ChA [g] *)")
    lines.append("    rSpindleCartridgeVibZ_ChB       : REAL := 0.0;      (* Spindle ceramic bearing cartridge axial vibration probe ChB [g] *)")
    lines.append("    rSpindleCartridgeVibZ_ChC       : REAL := 0.0;      (* Spindle ceramic bearing cartridge axial vibration probe ChC [g] *)")
    lines.append("    rSpindleEddyNoseX_ChA           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe X ChA [um] *)")
    lines.append("    rSpindleEddyNoseX_ChB           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe X ChB [um] *)")
    lines.append("    rSpindleEddyNoseX_ChC           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe X ChC [um] *)")
    lines.append("    rSpindleEddyNoseY_ChA           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe Y ChA [um] *)")
    lines.append("    rSpindleEddyNoseY_ChB           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe Y ChB [um] *)")
    lines.append("    rSpindleEddyNoseY_ChC           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe Y ChC [um] *)")
    lines.append("    rSpindleEddyNoseZ_ChA           : REAL := 0.0;      (* Spindle nose axial thermal growth direct displacement probe ChA [um] *)")
    lines.append("    rSpindleEddyNoseZ_ChB           : REAL := 0.0;      (* Spindle nose axial thermal growth direct displacement probe ChB [um] *)")
    lines.append("    rSpindleEddyNoseZ_ChC           : REAL := 0.0;      (* Spindle nose axial thermal growth direct displacement probe ChC [um] *)")
    lines.append("")
    lines.append("    (* Piezoelectric Fast-Tool Deflection Feedback (Channel A / B / C 2oo3 Triads) *)")
    lines.append("    rPiezoSensorDeflectionX_ChA     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection X ChA [um] *)")
    lines.append("    rPiezoSensorDeflectionX_ChB     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection X ChB [um] *)")
    lines.append("    rPiezoSensorDeflectionX_ChC     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection X ChC [um] *)")
    lines.append("    rPiezoSensorDeflectionY_ChA     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Y ChA [um] *)")
    lines.append("    rPiezoSensorDeflectionY_ChB     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Y ChB [um] *)")
    lines.append("    rPiezoSensorDeflectionY_ChC     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Y ChC [um] *)")
    lines.append("    rPiezoSensorDeflectionZ_ChA     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Z ChA [um] *)")
    lines.append("    rPiezoSensorDeflectionZ_ChB     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Z ChB [um] *)")
    lines.append("    rPiezoSensorDeflectionZ_ChC     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Z ChC [um] *)")
    lines.append("")
    lines.append("    (* Drive Power, Torque, Hydraulic & Pneumatic Pressure Triads *)")
    lines.append("    rSpindleSpeedFeedback           : REAL := 0.0;      (* Synchronous spindle motor drive encoder rotational velocity [rpm] *)")
    lines.append("    rSpindleDriveCurrent_ChA        : REAL := 0.0;      (* Spindle inverter motor q-axis active torque current ChA [A] *)")
    lines.append("    rSpindleDriveCurrent_ChB        : REAL := 0.0;      (* Spindle inverter motor q-axis active torque current ChB [A] *)")
    lines.append("    rSpindleDriveCurrent_ChC        : REAL := 0.0;      (* Spindle inverter motor q-axis active torque current ChC [A] *)")
    lines.append("    rSpindleDriveTorqueFeedback     : REAL := 0.0;      (* Spindle servo inverter instantaneous electromagnetic torque [Nm] *)")
    lines.append("    rSpindleDriveDCBusVoltage       : REAL := 650.0;    (* Common DC bus supply voltage to spindle multi-axis drive [V] *)")
    lines.append("    rCoolantPressure_ChA            : REAL := 0.0;      (* High-pressure through-spindle coolant line pressure ChA [bar] *)")
    lines.append("    rCoolantPressure_ChB            : REAL := 0.0;      (* High-pressure through-spindle coolant line pressure ChB [bar] *)")
    lines.append("    rCoolantPressure_ChC            : REAL := 0.0;      (* High-pressure through-spindle coolant line pressure ChC [bar] *)")
    lines.append("    rCoolantFlowRate                : REAL := 0.0;      (* Through-spindle delivery volumetric coolant flow rate [L/min] *)")
    lines.append("    rCoolantTemperature             : REAL := 20.0;     (* Bulk coolant delivery fluid temperature [deg C] *)")
    lines.append("    rToolDrawbarClampPress_ChA      : REAL := 0.0;      (* HSK-A63 hydraulic collet drawbar clamping pressure ChA [bar] *)")
    lines.append("    rToolDrawbarClampPress_ChB      : REAL := 0.0;      (* HSK-A63 hydraulic collet drawbar clamping pressure ChB [bar] *)")
    lines.append("    rToolDrawbarClampPress_ChC      : REAL := 0.0;      (* HSK-A63 hydraulic collet drawbar clamping pressure ChC [bar] *)")
    lines.append("    rChillerRefrigDischarge_ChA     : REAL := 12.0;     (* Spindle jacket chiller compressor discharge refrigerant pressure ChA [bar] *)")
    lines.append("    rChillerRefrigDischarge_ChB     : REAL := 12.0;     (* Spindle jacket chiller compressor discharge refrigerant pressure ChB [bar] *)")
    lines.append("    rChillerRefrigDischarge_ChC     : REAL := 12.0;     (* Spindle jacket chiller compressor discharge refrigerant pressure ChC [bar] *)")
    lines.append("    rChillerCoolantSupplyTemp       : REAL := 20.0;     (* Spindle cooling jacket supply conditioned fluid temperature [deg C] *)")
    lines.append("    rChillerCoolantReturnTemp       : REAL := 22.0;     (* Spindle cooling jacket return fluid temperature [deg C] *)")
    lines.append("    rMainPneumaticSupply_ChA        : REAL := 6.5;      (* Plant header clean dry pneumatic air supply pressure ChA [bar] *)")
    lines.append("    rMainPneumaticSupply_ChB        : REAL := 6.5;      (* Plant header clean dry pneumatic air supply pressure ChB [bar] *)")
    lines.append("    rMainPneumaticSupply_ChC        : REAL := 6.5;      (* Plant header clean dry pneumatic air supply pressure ChC [bar] *)")
    lines.append("    rAirPurgePressureSpindle        : REAL := 1.2;      (* Spindle labyrinth positive air purge pressure [bar] *)")
    lines.append("")
    lines.append("    (* CNC Interpolator Commanded Trajectories & Kinematics *)")
    lines.append("    rCmdToolPositionX               : REAL := 0.0;      (* CNC interpolator commanded tool tip Cartesian position X [mm] *)")
    lines.append("    rCmdToolPositionY               : REAL := 0.0;      (* CNC interpolator commanded tool tip Cartesian position Y [mm] *)")
    lines.append("    rCmdToolPositionZ               : REAL := 0.0;      (* CNC interpolator commanded tool tip Cartesian position Z [mm] *)")
    lines.append("    rCmdToolOrientationA            : REAL := 0.0;      (* CNC interpolator commanded trunnion orientation angle A [deg] *)")
    lines.append("    rCmdToolOrientationC            : REAL := 0.0;      (* CNC interpolator commanded rotary table angle C [deg] *)")
    lines.append("    rCmdProgrammedFeedrate          : REAL := 3000.0;   (* CNC programmed path vector cutting feedrate [mm/min] *)")
    lines.append("    rCmdSpindleSpeed                : REAL := 12000.0;  (* CNC programmed spindle nominal rotational velocity [rpm] *)")
    lines.append("    rCmdToolLengthOffset            : REAL := 150.0;    (* Active milling tool gauge length offset from spindle gauge plane [mm] *)")
    lines.append("    rCmdToolRadius                  : REAL := 10.0;     (* Active milling tool nominal outer cutting radius [mm] *)")
    lines.append("    nCmdToolFluteCount              : INT := 5;         (* Active monolithic solid carbide endmill flute count [dim] *)")
    lines.append("    rCmdDepthOfCutRadial            : REAL := 2.5;      (* Commanded radial width of cut (step-over ae) [mm] *)")
    lines.append("    rCmdDepthOfCutAxial             : REAL := 15.0;     (* Commanded axial depth of cut (step-down ap) [mm] *)")
    lines.append("")
    lines.append("    (* Advanced Cyber-Physical Control Triggers & Overrides *)")
    lines.append("    bRTCP_ActiveCmd                 : BOOL := TRUE;     (* Enable Rotation Tool Center Point dynamic kinematic compensation [bool] *)")
    lines.append("    bPiezoFastToolActiveCmd         : BOOL := TRUE;     (* Enable piezoelectric fast-tool deflection cancellation servo [bool] *)")
    lines.append("    bActiveChatterSuppressCmd       : BOOL := TRUE;     (* Enable dynamic cutting force observer & chatter vibration suppressor [bool] *)")
    lines.append("    bSpindleSpeedVariationCmd       : BOOL := TRUE;     (* Enable continuous Spindle Speed Variation (SSO) chatter disruption [bool] *)")
    lines.append("    bLaserToolSetTrigger            : BOOL := FALSE;    (* Trigger dual non-contact laser tool setter measurement cycle [bool] *)")
    lines.append("    bTouchProbeTrigger              : BOOL := FALSE;    (* Trigger in-process workpiece touch probe dimensional verification [bool] *)")
    lines.append("    rManualFeedrateOverride         : REAL := 100.0;    (* Operator manual feedrate potentiometer override [ % ] *)")
    lines.append("    rManualSpindleOverride          : REAL := 100.0;    (* Operator manual spindle potentiometer override [ % ] *)")
    lines.append("END_VAR")
    lines.append("")

    # ------------------ VAR_OUTPUT ------------------
    lines.append("VAR_OUTPUT")
    lines.append("    (* Real-Time RTCP Axis Position Setpoints with Active Multi-Physics Compensation *)")
    lines.append("    rCompensatedSetpX               : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis X [mm] *)")
    lines.append("    rCompensatedSetpY               : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis Y1 [mm] *)")
    lines.append("    rCompensatedSetpY2              : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis Y2 [mm] *)")
    lines.append("    rCompensatedSetpZ               : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis Z [mm] *)")
    lines.append("    rCompensatedSetpA               : REAL := 0.0;      (* Real-time compensated servo orientation setpoint Axis A [deg] *)")
    lines.append("    rCompensatedSetpC               : REAL := 0.0;      (* Real-time compensated servo orientation setpoint Axis C [deg] *)")
    lines.append("")
    lines.append("    (* Dynamic Multi-Point Thermal Expansion Compensation Offsets *)")
    lines.append("    rThermalGrowthOffsetZ           : REAL := 0.0;      (* Spindle nose axial thermal elongation dynamic offset [um] *)")
    lines.append("    rThermalGrowthOffsetX           : REAL := 0.0;      (* Spindle structural headstock thermal lateral drift offset X [um] *)")
    lines.append("    rThermalGrowthOffsetY           : REAL := 0.0;      (* Spindle structural headstock thermal lateral drift offset Y [um] *)")
    lines.append("    rThermalTiltAngleA              : REAL := 0.0;      (* Thermal bending angular deflection about X-axis [urad] *)")
    lines.append("    rThermalTiltAngleC              : REAL := 0.0;      (* Thermal bending angular deflection about Z-axis [urad] *)")
    lines.append("")
    lines.append("    (* Piezoelectric Fast-Tool Dynamic Actuator Commands *)")
    lines.append("    rPiezoFastToolVoltageCmdX       : REAL := 0.0;      (* Fast-tool servo piezoelectric amplifier control voltage X [V] *)")
    lines.append("    rPiezoFastToolVoltageCmdY       : REAL := 0.0;      (* Fast-tool servo piezoelectric amplifier control voltage Y [V] *)")
    lines.append("    rPiezoFastToolVoltageCmdZ       : REAL := 0.0;      (* Fast-tool servo piezoelectric amplifier control voltage Z [V] *)")
    lines.append("    rPiezoDynamicOffsetStrokeX      : REAL := 0.0;      (* Applied micro-deflection stroke cancellation displacement X [um] *)")
    lines.append("    rPiezoDynamicOffsetStrokeY      : REAL := 0.0;      (* Applied micro-deflection stroke cancellation displacement Y [um] *)")
    lines.append("    rPiezoDynamicOffsetStrokeZ      : REAL := 0.0;      (* Applied micro-deflection stroke cancellation displacement Z [um] *)")
    lines.append("")
    lines.append("    (* Adaptive Feedrate & Spindle Speed Modulation Actuations *)")
    lines.append("    rAdaptiveFeedrateOverride       : REAL := 100.0;    (* Dynamic adaptive feedrate override modulation [ % ] *)")
    lines.append("    rEffectiveFeedrateCmd           : REAL := 3000.0;   (* Effective path vector feedrate command after override [mm/min] *)")
    lines.append("    rSpindleSpeedModulatedCmd       : REAL := 12000.0;  (* Effective modulated spindle rotational velocity command [rpm] *)")
    lines.append("    rSpindleSpeedDeltaSSO           : REAL := 0.0;      (* Spindle Speed Variation instantaneous sinusoidal offset [rpm] *)")
    lines.append("    bChatterSuppressionActive       : BOOL := FALSE;    (* Active chatter vibration suppression engagement status [bool] *)")
    lines.append("    bChatterInstabilityDetected     : BOOL := FALSE;    (* Regenerative chatter dynamic threshold breach detection [bool] *)")
    lines.append("")
    lines.append("    (* Dynamic Cutting Force & Tool Degradation Observers *)")
    lines.append("    rEstimatedTangentialForce       : REAL := 0.0;      (* Observer estimated dynamic tangential cutting force Ft [N] *)")
    lines.append("    rEstimatedRadialForce           : REAL := 0.0;      (* Observer estimated dynamic radial cutting force Fr [N] *)")
    lines.append("    rEstimatedAxialForce            : REAL := 0.0;      (* Observer estimated dynamic axial cutting force Fa [N] *)")
    lines.append("    rEstimatedToolFlankWear         : REAL := 0.0;      (* Dual-mechanism abrasive/diffusive flank wear land width VB [um] *)")
    lines.append("    rEstimatedToolRemainingLifePct  : REAL := 100.0;    (* Monolithic carbide endmill remaining operational life [ % ] *)")
    lines.append("    rChatterVibrationEnergyRMS      : REAL := 0.0;      (* Spindle nose resonant bandpass root-mean-square vibration [g] *)")
    lines.append("    rDynamicStabilityMarginRatio    : REAL := 1.0;      (* Altintas-Budak dynamic stability lobe limit clearance ratio [dim] *)")
    lines.append("")
    lines.append("    (* Closed-Loop Thermal Regulation Actuator Commands *)")
    lines.append("    rChillerCompressorSpeedCmd      : REAL := 0.0;      (* Spindle jacket chiller variable inverter speed command [ % ] *)")
    lines.append("    rChillerExpansionValveOpenPct   : REAL := 0.0;      (* Electronic expansion valve continuous opening position [ % ] *)")
    lines.append("    rHighPressureCoolantPumpCmd     : REAL := 0.0;      (* Through-spindle coolant delivery pump VFD speed command [ % ] *)")
    lines.append("")
    lines.append("    (* Safety Instrumented System (SIS) Interlock Flags *)")
    lines.append("    bSafetySystemHealthy            : BOOL := TRUE;     (* Category 4 PL e master safety supervisory health flag [bool] *)")
    lines.append("    bSafeTorqueOff_Active           : BOOL := FALSE;    (* STO pulse inhibition safety function active status [bool] *)")
    lines.append("    bSafeOperationalStop_Active     : BOOL := FALSE;    (* SOS monitored standstill position window active status [bool] *)")
    lines.append("    bSafeLimitedSpeed_Active        : BOOL := FALSE;    (* SLS manual jog speed supervision active status [bool] *)")
    lines.append("    bSafetyInterlockTripped         : BOOL := FALSE;    (* Master safety trip latched shutdown indicator [bool] *)")
    lines.append("")
    lines.append("    (* PackML State Machine Telemetry & Industrial Diagnostics *)")
    lines.append("    nPackML_CurrentState            : INT := 1;         (* PackML operational state integer index (1..17) [dim] *)")
    lines.append("    nPackML_CurrentMode             : INT := 1;         (* PackML machine mode index (1=Auto, 2=Manual, 3=Maintenance) [dim] *)")
    lines.append("    sPackML_StateName               : STRING(32) := 'STOPPED'; (* PackML current state literal descriptor string [text] *)")
    lines.append("    dwControllerMasterStatus        : DWORD := 16#00000000; (* 32-bit packed master system controller status word [dword] *)")
    lines.append("    dwKinematicRTCPStatus           : DWORD := 16#00000000; (* 32-bit packed 5-axis RTCP kinematic transformation status [dword] *)")
    lines.append("    dwSpindleThermalStatus          : DWORD := 16#00000000; (* 32-bit packed multi-point thermal compensation status [dword] *)")
    lines.append("    dwPiezoFTSStatus                : DWORD := 16#00000000; (* 32-bit packed piezoelectric fast-tool servo status [dword] *)")
    lines.append("    dwChatterSuppressorStatus       : DWORD := 16#00000000; (* 32-bit packed chatter suppression & force observer status [dword] *)")
    lines.append("    dwSafetySIFStatus               : DWORD := 16#00000000; (* 32-bit packed ISO 13849-1 Cat 4 safety SIF status [dword] *)")
    lines.append("    dwAlarmWord1                    : DWORD := 16#00000000; (* ANSI/ISA-18.2 active process alarm bitfield word 1 [dword] *)")
    lines.append("    dwAlarmWord2                    : DWORD := 16#00000000; (* ANSI/ISA-18.2 active process alarm bitfield word 2 [dword] *)")
    lines.append("    bAnyAlarmActive                 : BOOL := FALSE;    (* Global summary alarm condition active flag [bool] *)")
    lines.append("    bCriticalTripActive             : BOOL := FALSE;    (* Emergency shutdown critical process trip flag [bool] *)")
    lines.append("")
    lines.append("    (* Bearing Defect Frequencies & Statistical Process Control (SPC) *)")
    lines.append("    rBearingBPFO_PeakEnergy         : REAL := 0.0;      (* Outer race defect frequency (BPFO) harmonic energy [g] *)")
    lines.append("    rBearingBPFI_PeakEnergy         : REAL := 0.0;      (* Inner race defect frequency (BPFI) harmonic energy [g] *)")
    lines.append("    rBearingBSF_PeakEnergy          : REAL := 0.0;      (* Ball spin defect frequency (BSF) harmonic energy [g] *)")
    lines.append("    rBearingFTF_PeakEnergy          : REAL := 0.0;      (* Fundamental train defect frequency (FTF) harmonic energy [g] *)")
    lines.append("    rSPC_CalculatedMean             : REAL := 0.0;      (* Rolling 50-workpiece critical tolerance sample mean [um] *)")
    lines.append("    rSPC_CalculatedStdDev           : REAL := 0.0;      (* Rolling 50-workpiece critical tolerance standard deviation [um] *)")
    lines.append("    rSPC_CalculatedCp               : REAL := 0.0;      (* Process capability index Cp [dim] *)")
    lines.append("    rSPC_CalculatedCpk              : REAL := 0.0;      (* Process capability index Cpk accounting for centering [dim] *)")
    lines.append("    rOEE_AvailabilityPct            : REAL := 100.0;    (* ISO 22400 manufacturing availability metric [ % ] *)")
    lines.append("    rOEE_PerformancePct             : REAL := 100.0;    (* ISO 22400 manufacturing speed performance metric [ % ] *)")
    lines.append("    rOEE_QualityPct                 : REAL := 100.0;    (* ISO 22400 first-pass quality yield metric [ % ] *)")
    lines.append("    rOEE_OverallOEEPct              : REAL := 100.0;    (* ISO 22400 overall equipment effectiveness aggregate [ % ] *)")
    lines.append("END_VAR")
    lines.append("")

    # ------------------ VAR ------------------
    lines.append("VAR")
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* INTERNAL DISCRETE STATE-SPACE MATRICES & OBSERVER REGISTERS (8-STATE x 4-INPUT x 4-OUTPUT) *)")
    lines.append("    (* Reference: First-principles thermo-mechanical & structural dynamics discrete state-space *)")
    lines.append("    (* State Vector x = [z_th, T_brg, defl_x, defl_y, F_t, vib_eng, q_piezo, wear_VB]^T     *)")
    lines.append("    (* ===================================================================================== *)")
    
    # Declare 8x8 matrix A coefficients
    lines.append("    (* Discrete State Transition Matrix A (8x8) *)")
    for i in range(1, 9):
        for j in range(1, 9):
            lines.append(f"    rA_{i}_{j} : REAL := 0.0; (* State transition matrix coefficient A[{i},{j}] [dim] *)")
    lines.append("")

    # Declare 8x4 matrix B coefficients
    lines.append("    (* Discrete Input Control Matrix B (8x4) *)")
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"    rB_{i}_{j} : REAL := 0.0; (* Input matrix coefficient B[{i},{j}] [dim] *)")
    lines.append("")

    # Declare 4x8 matrix C coefficients
    lines.append("    (* Discrete Output Measurement Matrix C (4x8) *)")
    for i in range(1, 5):
        for j in range(1, 9):
            lines.append(f"    rC_{i}_{j} : REAL := 0.0; (* Output matrix coefficient C[{i},{j}] [dim] *)")
    lines.append("")

    # Declare 4x4 matrix D coefficients
    lines.append("    (* Direct Feedthrough Matrix D (4x4) *)")
    for i in range(1, 5):
        for j in range(1, 5):
            lines.append(f"    rD_{i}_{j} : REAL := 0.0; (* Direct feedthrough matrix coefficient D[{i},{j}] [dim] *)")
    lines.append("")

    # Declare 8x4 Kalman Observer Gain Matrix L
    lines.append("    (* Discrete Kalman Observer Gain Matrix L (8x4) *)")
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"    rL_{i}_{j} : REAL := 0.0; (* Kalman observer innovation gain L[{i},{j}] [dim] *)")
    lines.append("")

    # Declare internal state vectors
    lines.append("    (* State Vector Estimates, Priors, Measurements & Innovations *)")
    for i in range(1, 9):
        lines.append(f"    rX_State_{i} : REAL := 0.0; (* Instantaneous state estimate x[{i}] *)")
        lines.append(f"    rX_Prior_{i} : REAL := 0.0; (* Time-propagated state prior x_minus[{i}] *)")
    lines.append("")
    for i in range(1, 5):
        lines.append(f"    rU_Input_{i} : REAL := 0.0; (* System input vector u[{i}] *)")
        lines.append(f"    rY_Meas_{i}  : REAL := 0.0; (* Conditioned sensor measurement y_meas[{i}] *)")
        lines.append(f"    rY_Pred_{i}  : REAL := 0.0; (* Predicted sensor measurement y_pred[{i}] *)")
        lines.append(f"    rE_Innov_{i} : REAL := 0.0; (* Observer innovation residual e_innov[{i}] *)")
    lines.append("")

    # Declare MPC parameters and unrolled horizon variables
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 QUADRATIC REGULATION MATRICES & COSTATES   *)")
    lines.append("    (* ===================================================================================== *)")
    for i in range(1, 9):
        lines.append(f"    rQ_Weight_{i} : REAL := 1.0; (* State penalty diagonal weight Q[{i},{i}] [dim] *)")
        lines.append(f"    rP_TerminalWeight_{i} : REAL := 2.5; (* Terminal cost diagonal weight P[{i},{i}] [dim] *)")
        lines.append(f"    rX_Reference_{i} : REAL := 0.0; (* State trajectory reference target x_ref[{i}] *)")
    lines.append("")
    for i in range(1, 5):
        lines.append(f"    rR_Weight_{i} : REAL := 0.1; (* Actuator control penalty diagonal weight R[{i},{i}] [dim] *)")
        lines.append(f"    rU_Reference_{i} : REAL := 0.0; (* Actuator nominal operating point u_ref[{i}] *)")
        lines.append(f"    rU_MinBound_{i} : REAL := -100.0; (* Lower actuation saturation limit u_min[{i}] *)")
        lines.append(f"    rU_MaxBound_{i} : REAL := 100.0; (* Upper actuation saturation limit u_max[{i}] *)")
        lines.append(f"    rDeltaU_MaxRate_{i} : REAL := 10.0; (* Maximum actuator slew rate per cycle delta_u_max[{i}] *)")
    lines.append("")

    # Unrolled MPC Horizon States x_mpc_k_i
    lines.append("    (* Forward Rollout State Predictions x_mpc_k_i across Horizon k=0..8 *)")
    for k in range(0, 9):
        for i in range(1, 9):
            lines.append(f"    rX_Mpc_{k}_{i} : REAL := 0.0; (* Forward prediction x[{i}] at horizon step k={k} *)")
    lines.append("")

    # Unrolled MPC Horizon Inputs u_mpc_k_j
    lines.append("    (* Forward Horizon Inputs u_mpc_k_j across Horizon k=0..7 *)")
    for k in range(0, 8):
        for j in range(1, 5):
            lines.append(f"    rU_Mpc_{k}_{j} : REAL := 0.0; (* Forward input u[{j}] at horizon step k={k} *)")
    lines.append("")

    # Unrolled MPC Backward Adjoint Costates lambda_k_i
    lines.append("    (* Backward Adjoint Costate Vectors lambda_k_i across Horizon k=1..8 *)")
    for k in range(1, 9):
        for i in range(1, 9):
            lines.append(f"    rLambda_Mpc_{k}_{i} : REAL := 0.0; (* Backward adjoint costate lambda[{i}] at step k={k} *)")
    lines.append("")

    # MPC Gradient descent parameters
    lines.append("    rMPC_StepSize_Gamma             : REAL := 0.005;    (* Projected gradient descent step size [dim] *)")
    lines.append("    rMPC_PredictedCostJ             : REAL := 0.0;      (* Evaluated total quadratic horizon cost function J [dim] *)")
    lines.append("    nMPC_IterationCount             : INT := 0;         (* PGD inner loop convergence iteration counter [dim] *)")
    lines.append("")

    # ------------------ 20 TMR SENSOR TRIADS DATA STRUCTURES ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING STRUCTURES & DISCREPANCY TIMERS (20 TRIADS) *)")
    lines.append("    (* ===================================================================================== *)")
    
    triad_tags = [
        ("ScaleX", "Linear Optical Scale X-Axis", "mm", 0.005, 0.5),
        ("ScaleY", "Linear Optical Scale Y1-Master", "mm", 0.005, 0.5),
        ("ScaleY2", "Linear Optical Scale Y2-Slave", "mm", 0.005, 0.5),
        ("ScaleZ", "Linear Optical Scale Z-Axis", "mm", 0.005, 0.5),
        ("RotaryA", "A-Axis Trunnion Rotary Scale", "deg", 0.002, 0.2),
        ("RotaryC", "C-Axis Rotary Table Scale", "deg", 0.002, 0.2),
        ("RTD_Front", "Front Spindle Bearing RTD Triad", "deg C", 1.5, 0.1),
        ("RTD_Rear", "Rear Spindle Bearing RTD Triad", "deg C", 1.5, 0.1),
        ("RTD_Stator", "Motor Synchronous Stator RTD Triad", "deg C", 2.5, 0.2),
        ("RTD_Nose", "Spindle Structural Nose Flange RTD Triad", "deg C", 1.5, 0.1),
        ("FBG_Rotor", "Spindle Shaft Internal FBG Triad", "deg C", 2.0, 0.2),
        ("FBG_Tool", "HSK Toolholder Clamping FBG Triad", "deg C", 2.0, 0.2),
        ("RTD_Ambient", "Work Zone Ambient Reference Air RTD Triad", "deg C", 1.0, 0.05),
        ("RTD_Bed", "Machine Bed Polymer-Concrete RTD Triad", "deg C", 1.0, 0.05),
        ("AccelX", "Spindle Housing Vibration Accel X Triad", "g", 0.4, 1.0),
        ("AccelY", "Spindle Housing Vibration Accel Y Triad", "g", 0.4, 1.0),
        ("AccelZ", "Spindle Housing Vibration Accel Z Triad", "g", 0.4, 1.0),
        ("CartridgeZ", "Spindle Bearing Cartridge Vibration Z Triad", "g", 0.4, 1.0),
        ("EddyNoseX", "Spindle Nose Radial Runout Probe X Triad", "um", 1.0, 2.0),
        ("EddyNoseY", "Spindle Nose Radial Runout Probe Y Triad", "um", 1.0, 2.0),
    ]

    for tag, desc, unit, tol, maxSlew in triad_tags:
        lines.append(f"    (* TMR Triad: {tag} ({desc}) [{unit}] *)")
        lines.append(f"    r{tag}_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [{unit}] *)")
        lines.append(f"    r{tag}_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [{unit}] *)")
        lines.append(f"    b{tag}_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)")
        lines.append(f"    b{tag}_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)")
        lines.append(f"    b{tag}_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)")
        lines.append(f"    b{tag}_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)")
        lines.append(f"    b{tag}_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)")
        lines.append(f"    r{tag}_ToleranceLimit           : REAL := {tol};    (* Pairwise channel discrepancy tolerance [{unit}] *)")
        lines.append(f"    r{tag}_MaxSlewRate              : REAL := {maxSlew};(* Maximum permissible signal slew rate per cycle [{unit}] *)")
        lines.append(f"    t{tag}_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)")
        lines.append(f"    t{tag}_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)")
        lines.append(f"    t{tag}_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)")
        lines.append("")

    # ------------------ 32 ISA-18.2 ALARMS DATA STRUCTURES ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* ANSI/ISA-18.2 ALARM TRIP POINTS, DEADBANDS, DEBOUNCE TIMERS & LATCHES (32 ALARMS)    *)")
    lines.append("    (* ===================================================================================== *)")
    
    alarm_tags = [
        (1, "SpindleThermalGrowth_HH", "Spindle Nose Axial Thermal Expansion Critical", "um", 15.0, 1.0, 4),
        (2, "SpindleThermalGrowth_H", "Spindle Nose Axial Thermal Expansion Warning", "um", 8.0, 0.5, 3),
        (3, "FrontBearingTemp_HH", "Front Bearing Temperature Critical Trip", "deg C", 75.0, 2.0, 4),
        (4, "FrontBearingTemp_H", "Front Bearing Temperature Warning", "deg C", 60.0, 2.0, 3),
        (5, "RearBearingTemp_HH", "Rear Bearing Temperature Critical Trip", "deg C", 80.0, 2.0, 4),
        (6, "RearBearingTemp_H", "Rear Bearing Temperature Warning", "deg C", 65.0, 2.0, 3),
        (7, "StatorWindingTemp_HH", "Stator Winding Temperature Critical Trip", "deg C", 110.0, 5.0, 4),
        (8, "StatorWindingTemp_H", "Stator Winding Temperature Warning", "deg C", 95.0, 3.0, 3),
        (9, "HousingVibration_HH", "Spindle Housing Vibration Acceleration Critical", "g", 5.0, 0.5, 4),
        (10, "HousingVibration_H", "Spindle Housing Vibration Acceleration Warning", "g", 2.5, 0.2, 3),
        (11, "CartridgeVibration_HH", "Bearing Cartridge Vibration Critical Trip", "g", 6.0, 0.5, 4),
        (12, "SpindleNoseRunout_HH", "Spindle Nose Dynamic Radial Runout Critical", "um", 12.0, 1.0, 4),
        (13, "SpindleNoseRunout_H", "Spindle Nose Dynamic Radial Runout Warning", "um", 6.0, 0.5, 3),
        (14, "CoolantPressure_LL", "Through-Spindle Coolant Low Pressure Trip", "bar", 15.0, 2.0, 4),
        (15, "CoolantPressure_L", "Through-Spindle Coolant Low Pressure Warning", "bar", 35.0, 2.0, 2),
        (16, "ToolClampingPress_LL", "HSK Tool Drawbar Clamping Low Pressure Trip", "bar", 80.0, 5.0, 4),
        (17, "ChillerRefrigPress_HH", "Chiller R134a Compressor Discharge High Press", "bar", 22.0, 1.0, 4),
        (18, "ChillerCoolantDeltaT_HH", "Spindle Jacket Coolant Delta-T Exceeded", "deg C", 6.0, 0.5, 3),
        (19, "MainAirPressure_LL", "Plant Header Air Supply Low Pressure Trip", "bar", 4.5, 0.5, 4),
        (20, "CuttingForce_HH", "Dynamic Tangential Cutting Force Overload Trip", "N", 4500.0, 200.0, 4),
        (21, "CuttingForce_H", "Dynamic Tangential Cutting Force Warning", "N", 3200.0, 100.0, 3),
        (22, "ChatterInstability_HH", "Regenerative Chatter Severe Instability Trip", "g", 3.0, 0.2, 4),
        (23, "PiezoVoltageSat_H", "Piezo Fast-Tool Actuator Voltage Saturation", "V", 145.0, 5.0, 3),
        (24, "ToolFlankWear_HH", "Solid Carbide Endmill Flank Wear Limit Trip", "um", 300.0, 10.0, 4),
        (25, "ToolFlankWear_H", "Solid Carbide Endmill Flank Wear Warning", "um", 200.0, 10.0, 2),
        (26, "DriveCurrentOverload_H", "Spindle Inverter Active Torque Current Overload", "A", 95.0, 5.0, 3),
        (27, "GantrySkewDeviation_HH", "Y1-Y2 Gantry Linear Parallelism Skew Critical", "mm", 0.080, 0.005, 4),
        (28, "RTCPTrackingError_H", "RTCP 5-Axis Kinematic Vector Tracking Error", "mm", 0.025, 0.002, 3),
        (29, "BearingBPFO_Harmonic_H", "Outer Race Defect Frequency Peak Energy High", "g", 1.8, 0.1, 3),
        (30, "BearingBPFI_Harmonic_H", "Inner Race Defect Frequency Peak Energy High", "g", 1.8, 0.1, 3),
        (31, "TMR_CommonCauseTrip_HH", "TMR Sensor Triad Common Cause Discrepancy", "dim", 1.0, 0.0, 4),
        (32, "SafetyInterlockMismatch_HH", "Dual-Channel Safety Circuit Cross Discrepancy", "dim", 1.0, 0.0, 4)
    ]

    for idx, tag, desc, unit, trip, db, prio in alarm_tags:
        lines.append(f"    (* Alarm Point {idx:02d}: {tag} ({desc}) *)")
        lines.append(f"    bAlarm_{tag}_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)")
        lines.append(f"    bAlarm_{tag}_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)")
        lines.append(f"    rAlarm_{tag}_TripPoint           : REAL := {trip}; (* Trip threshold limit value [{unit}] *)")
        lines.append(f"    rAlarm_{tag}_Deadband            : REAL := {db};   (* Reset hysteresis deadband value [{unit}] *)")
        lines.append(f"    nAlarm_{tag}_Priority            : INT := {prio};    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)")
        lines.append(f"    tAlarm_{tag}_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)")
        lines.append(f"    tAlarm_{tag}_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)")
        lines.append("")

    # ------------------ PackML & Process Execution Variables ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* PACKML 17-STATE MACHINE STATE VARIABLES, SUBPHASE CONTROLS & TIMERS                  *)")
    lines.append("    (* ===================================================================================== *)")
    lines.append("    nPackML_State                   : INT := 1;         (* PackML Current State Register (1..17) [dim] *)")
    lines.append("    nPackML_PrevState               : INT := 1;         (* PackML Previous State Register [dim] *)")
    lines.append("    nPackML_RequestedState          : INT := 0;         (* External state transition request command [dim] *)")
    lines.append("    nPackML_Subphase                : INT := 1;         (* Monolithic Machining Subphase in EXECUTE (1..12) [dim] *)")
    lines.append("    bPackML_CmdReset                : BOOL := FALSE;    (* PackML manual command: RESET *)")
    lines.append("    bPackML_CmdStart                : BOOL := FALSE;    (* PackML manual command: START *)")
    lines.append("    bPackML_CmdStop                 : BOOL := FALSE;    (* PackML manual command: STOP *)")
    lines.append("    bPackML_CmdHold                 : BOOL := FALSE;    (* PackML manual command: HOLD *)")
    lines.append("    bPackML_CmdUnhold               : BOOL := FALSE;    (* PackML manual command: UNHOLD *)")
    lines.append("    bPackML_CmdSuspend              : BOOL := FALSE;    (* PackML manual command: SUSPEND *)")
    lines.append("    bPackML_CmdUnsuspend            : BOOL := FALSE;    (* PackML manual command: UNSUSPEND *)")
    lines.append("    bPackML_CmdAbort                : BOOL := FALSE;    (* PackML manual command: ABORT *)")
    lines.append("    bPackML_CmdClear                : BOOL := FALSE;    (* PackML manual command: CLEAR *)")
    lines.append("    tPackML_StateDwellTimer         : TON;              (* State continuous dwell elapsed timer [s] *)")
    lines.append("    tPackML_SubphaseTimer           : TON;              (* Active subphase execution timer [s] *)")
    lines.append("    tLaserToolMeasureTimer          : TON;              (* Laser tool setter acquisition timer [s] *)")
    lines.append("    tTouchProbeCycleTimer           : TON;              (* In-process touch probing cycle timer [s] *)")
    lines.append("    tSpindleWarmupTimer             : TON;              (* Spindle bearing warmup thermal soak timer [s] *)")
    lines.append("    tCoolantPurgeTimer              : TON;              (* High-pressure coolant evacuation timer [s] *)")
    lines.append("")

    # ------------------ ISO 13849-1 Safety Instrumented Variables ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED SYSTEM (SIS) DATA STRUCTURES  *)")
    lines.append("    (* ===================================================================================== *)")
    lines.append("    bSafetyChA_Raw                  : BOOL := FALSE;    (* Channel A evaluated primary safety loop [bool] *)")
    lines.append("    bSafetyChB_Raw                  : BOOL := FALSE;    (* Channel B evaluated secondary safety loop [bool] *)")
    lines.append("    bSafetyCrossDiscrepancy         : BOOL := FALSE;    (* Cross-channel discrepancy fault latched [bool] *)")
    lines.append("    tSafetyDiscrepancyTimer         : TON;              (* Dual-channel cross-monitoring debounce timer [ms] *)")
    lines.append("    tSafeBrakeTestTimer             : TON;              (* Z-axis dual holding brake test interval timer [s] *)")
    lines.append("    bSafeBrakeTestExecuting         : BOOL := FALSE;    (* SBT torque injection routine active [bool] *)")
    lines.append("    bSafeBrakeTestPassed            : BOOL := TRUE;     (* Z-axis vertical dual mechanical brake certified [bool] *)")
    lines.append("    rSafeBrakeSlipDeviation         : REAL := 0.0;      (* Measured vertical axis deflection during torque injection [mm] *)")
    lines.append("    rSafeSpeedLimitThreshold        : REAL := 2000.0;   (* Category 4 SLS maximum linear vector velocity [mm/min] *)")
    lines.append("    rSafeSpindleSpeedThreshold      : REAL := 15.0;     (* Category 4 SLS maximum spindle speed [rpm] *)")
    lines.append("    rSafePositionStandstillWindow   : REAL := 0.005;    (* Category 4 SOS maximum permitted axis creep [mm] *)")
    lines.append("")

    # ------------------ RTCP Kinematic & Tool Vector Registers ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* 5-AXIS RTCP KINEMATIC ROTATION MATRICES & TOOL TIP VECTOR REGISTERS                  *)")
    lines.append("    (* Kinematic configuration: Table-Table / Head-Table Tilting Trunnion Gantry             *)")
    lines.append("    (* ===================================================================================== *)")
    lines.append("    rAngleRad_A                     : REAL := 0.0;      (* Trunnion tilt angle A in radians [rad] *)")
    lines.append("    rAngleRad_C                     : REAL := 0.0;      (* Rotary table angle C in radians [rad] *)")
    lines.append("    rSin_A                          : REAL := 0.0;      (* Sine of tilt angle A [dim] *)")
    lines.append("    rCos_A                          : REAL := 1.0;      (* Cosine of tilt angle A [dim] *)")
    lines.append("    rSin_C                          : REAL := 0.0;      (* Sine of rotary angle C [dim] *)")
    lines.append("    rCos_C                          : REAL := 1.0;      (* Cosine of rotary angle C [dim] *)")
    lines.append("    rToolVector_X                   : REAL := 0.0;      (* Tool orientation unit vector projection X [dim] *)")
    lines.append("    rToolVector_Y                   : REAL := 0.0;      (* Tool orientation unit vector projection Y [dim] *)")
    lines.append("    rToolVector_Z                   : REAL := 1.0;      (* Tool orientation unit vector projection Z [dim] *)")
    lines.append("    rPivotDistanceZ                 : REAL := 250.0;    (* Distance from trunnion rotary axis to spindle gauge plane [mm] *)")
    lines.append("    rKinematicOffsetDeltaX          : REAL := 0.0;      (* RTCP kinematic transformation translational offset X [mm] *)")
    lines.append("    rKinematicOffsetDeltaY          : REAL := 0.0;      (* RTCP kinematic transformation translational offset Y [mm] *)")
    lines.append("    rKinematicOffsetDeltaZ          : REAL := 0.0;      (* RTCP kinematic transformation translational offset Z [mm] *)")
    lines.append("")

    # ------------------ Dynamic Chatter & Kienzle Force Model Registers ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* DYNAMIC CUTTING FORCE MECHANICS & REGENERATIVE CHATTER MODEL REGISTERS               *)")
    lines.append("    (* Kienzle cutting force model: Fc = kc1.1 * b * h^(1-mc)                                *)")
    lines.append("    (* ===================================================================================== *)")
    lines.append("    rKienzle_kc11                   : REAL := 1850.0;   (* Specific cutting force constant for Ti-6Al-4V [N/mm2] *)")
    lines.append("    rKienzle_mc                     : REAL := 0.28;     (* Kienzle chip thickness exponent [dim] *)")
    lines.append("    rInstantaneousChipThickness     : REAL := 0.08;     (* Calculated nominal uncut chip thickness h [mm] *)")
    lines.append("    rCuttingWidth_b                 : REAL := 2.5;      (* Actual dynamic width of cut b [mm] *)")
    lines.append("    rSpindleSSO_Frequency           : REAL := 2.5;      (* Spindle Speed Variation sinusoidal modulation frequency [Hz] *)")
    lines.append("    rSpindleSSO_Amplitude           : REAL := 0.12;     (* Spindle Speed Variation relative modulation ratio (+/-12%) [dim] *)")
    lines.append("    rSSO_TimeAccumulator            : REAL := 0.0;      (* SSO continuous phase accumulator [rad] *)")
    lines.append("    rAltintasCriticalLimitingAp     : REAL := 12.0;     (* Calculated Altintas-Budak dynamic limiting depth of cut [mm] *)")
    lines.append("    rChatterSpectralPeakFreq        : REAL := 840.0;    (* Identified dominant chatter resonance spectral frequency [Hz] *)")
    lines.append("")

    # ------------------ Bearing Defect Frequency Kinematic Parameters ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* CERAMIC HYBRID SPINDLE BEARING DEFECT FREQUENCY KINEMATIC GEOMETRY REGISTERS        *)")
    lines.append("    (* Bearing Type: 7014C Angular Contact Tandem Pair (Si3N4 Ceramic Balls)                 *)")
    lines.append("    (* ===================================================================================== *)")
    lines.append("    rBearingPitchDiameter_dm        : REAL := 90.0;     (* Bearing pitch circle diameter dm [mm] *)")
    lines.append("    rBearingBallDiameter_db         : REAL := 11.112;   (* Ceramic rolling ball element diameter db [mm] *)")
    lines.append("    rBearingContactAngle_Alpha      : REAL := 0.2618;   (* Nominal contact angle (15 deg = 0.2618 rad) [rad] *)")
    lines.append("    nBearingBallCount_Z             : INT := 19;        (* Number of ceramic rolling balls per row [dim] *)")
    lines.append("    rBearingKinematicRatio_Gamma    : REAL := 0.12347;  (* Geometric ratio (db * cos(alpha) / dm) [dim] *)")
    lines.append("    rDefectFrequency_BPFO           : REAL := 0.0;      (* Ball pass frequency outer race [Hz] *)")
    lines.append("    rDefectFrequency_BPFI           : REAL := 0.0;      (* Ball pass frequency inner race [Hz] *)")
    lines.append("    rDefectFrequency_BSF            : REAL := 0.0;      (* Ball spin defect frequency [Hz] *)")
    lines.append("    rDefectFrequency_FTF            : REAL := 0.0;      (* Fundamental train defect frequency (cage) [Hz] *)")
    lines.append("")

    # ------------------ Rolling 50-Part SPC Buffer Registers ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* ROLLING 50-WORKPIECE STATISTICAL PROCESS CONTROL (SPC) RING BUFFER REGISTERS          *)")
    lines.append("    (* ===================================================================================== *)")
    for idx in range(0, 50):
        lines.append(f"    rSPC_HistoryBuffer_{idx:02d}          : REAL := 0.0;      (* Workpiece {idx:02d} critical machined dimension deviation [um] *)")
    lines.append("    nSPC_WriteIndex                 : INT := 0;         (* Circular ring buffer head pointer index [dim] *)")
    lines.append("    nSPC_SampleCount                : INT := 0;         (* Accumulated total valid workpiece sample count [dim] *)")
    lines.append("    rSPC_UpperSpecLimit             : REAL := 10.0;     (* Critical dimension Upper Specification Limit (USL) [um] *)")
    lines.append("    rSPC_LowerSpecLimit             : REAL := -10.0;    (* Critical dimension Lower Specification Limit (LSL) [um] *)")
    lines.append("    rSPC_AccumulatorSum             : REAL := 0.0;      (* Arithmetic sum of rolling buffer samples [um] *)")
    lines.append("    rSPC_AccumulatorSqDiff          : REAL := 0.0;      (* Sum of squared deviations from mean [um2] *)")
    lines.append("    rSPC_CalculatedVariance         : REAL := 0.0;      (* Sample variance s2 [um2] *)")
    lines.append("")

    # ------------------ Temporary Arithmetic Scratch Registers ------------------
    lines.append("    (* ===================================================================================== *)")
    lines.append("    (* GENERAL ARITHMETIC TEMPORARY FLOATING-POINT REGISTERS & COUNTERS                     *)")
    lines.append("    (* ===================================================================================== *)")
    for idx in range(1, 21):
        lines.append(f"    rTempFloatRegister{idx:02d}          : REAL := 0.0;      (* General computation scratch register {idx:02d} [dim] *)")
    lines.append("    nLoopIndex_i                    : INT := 0;         (* General iteration loop counter i [dim] *)")
    lines.append("    nLoopIndex_j                    : INT := 0;         (* General iteration loop counter j [dim] *)")
    lines.append("    nLoopIndex_k                    : INT := 0;         (* General iteration loop counter k [dim] *)")
    lines.append("    bFirstScanExecuted              : BOOL := FALSE;    (* Initial controller initialization cycle executed flag [bool] *)")
    lines.append("END_VAR")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p1 = generate_phase1()
    print(f"Phase 1 generated. Character count: {len(p1):,}")
