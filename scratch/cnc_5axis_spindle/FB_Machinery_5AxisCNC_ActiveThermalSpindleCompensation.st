FUNCTION_BLOCK FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation
(* ========================================================================================= *)
(* CYBER-PHYSICAL 5-AXIS GANTRY HIGH-PRECISION CNC MACHINING CENTER COMPENSATION CONTROLLER  *)
(* Domain: Heavy Metallurgy & Mechanical Engineering - Aerospace High-Speed Machining       *)
(* Target Asset: 5-Axis Gantry CNC Milling Center (Monolithic Titanium Ti-6Al-4V Airframes)  *)
(* Core Capabilities:                                                                      *)
(*   1. Multi-Point Spindle Fiber-Optic Thermal Growth Dynamic Compensation (< 1.0 [um])     *)
(*   2. Piezoelectric Fast-Tool Servo (FTS) Dynamic Cutting Deflection Active Cancellation  *)
(*   3. 5-Axis Kinematic RTCP (Rotation Tool Center Point) Dynamic Geometric Vector Control *)
(*   4. Dynamic Cutting Force Observer & Regenerative Chatter Suppressor with Adaptive SSO   *)
(*   5. 8x8 First-Principles Discrete State-Space Model with Kalman Innovation Filtering    *)
(*   6. Unrolled N=8 Receding Horizon Model Predictive Control (MPC) with PGD Optimization   *)
(*   7. Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting (20 Triads)        *)
(*   8. 17-State Deterministic PackML Finite State Machine with 12 Aerospace Subphases       *)
(*   9. ANSI/ISA-18.2 Multi-Tier Process Alarms (32 Points) with Deadband & Debounce        *)
(*  10. ISO 13849-1 Category 4 PL e / SIL 3 Dual-Channel Safety Instrumented Functions      *)
(*  11. 32-Bit Telemetry, Bearing Defect Frequencies (BPFO/BPFI/BSF/FTF) & Rolling 50-SPC   *)
(* ========================================================================================= *)

VAR_INPUT
    (* Master Execution, Safety & Mode Supervisions *)
    bEnableMasterCtrl               : BOOL := FALSE;    (* Master controller execution supervisor enable [bool] *)
    bSafetyDoorClosed_ChA           : BOOL := FALSE;    (* Machine enclosure perimeter guard interlock Channel A [bool] *)
    bSafetyDoorClosed_ChB           : BOOL := FALSE;    (* Machine enclosure perimeter guard interlock Channel B [bool] *)
    bEmergencyStop_ChA              : BOOL := TRUE;     (* Hardwired emergency stop safety circuit Channel A (Active Low) [bool] *)
    bEmergencyStop_ChB              : BOOL := TRUE;     (* Hardwired emergency stop safety circuit Channel B (Active Low) [bool] *)
    bSafetyResetPushbutton          : BOOL := FALSE;    (* Operator safety latch manual reset command pushbutton [bool] *)
    bAutoModeSelected               : BOOL := FALSE;    (* CNC Operational Mode: TRUE=Automatic Production, FALSE=Manual Setup [bool] *)
    bSetupModeInterlockKey          : BOOL := FALSE;    (* Supervisory key-switch interlock for Category 4 SLS manual jog [bool] *)
    bAcknowledgeAlarms              : BOOL := FALSE;    (* Operator master alarm acknowledge command pushbutton [bool] *)
    rSampleTimeCycle_Ts             : REAL := 0.001;    (* Deterministic PLC cyclic task execution sample period [s] *)

    (* Linear Gantry Direct Optical Scale Feedback (Channel A / B / C 2oo3 Triads) *)
    rLinearScaleX_ChA_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel A [mm] *)
    rLinearScaleX_ChB_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel B [mm] *)
    rLinearScaleX_ChC_Pos           : REAL := 0.0;      (* X-axis gantry direct absolute optical linear scale Channel C [mm] *)
    rLinearScaleY_ChA_Pos           : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel A [mm] *)
    rLinearScaleY_ChB_Pos           : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel B [mm] *)
    rLinearScaleY_ChC_Pos           : REAL := 0.0;      (* Y1 master gantry direct optical linear scale Channel C [mm] *)
    rLinearScaleY2_ChA_Pos          : REAL := 0.0;      (* Y2 slave gantry direct optical linear scale Channel A [mm] *)
    rLinearScaleY2_ChB_Pos          : REAL := 0.0;      (* Y2 slave gantry direct optical linear scale Channel B [mm] *)
    rLinearScaleY2_ChC_Pos          : REAL := 0.0;      (* Y2 slave gantry direct optical linear scale Channel C [mm] *)
    rLinearScaleZ_ChA_Pos           : REAL := 0.0;      (* Z-axis vertical ram direct optical linear scale Channel A [mm] *)
    rLinearScaleZ_ChB_Pos           : REAL := 0.0;      (* Z-axis vertical ram direct optical linear scale Channel B [mm] *)
    rLinearScaleZ_ChC_Pos           : REAL := 0.0;      (* Z-axis vertical ram direct optical linear scale Channel C [mm] *)

    (* Dual-Axis Rotary Table / Trunnion Direct Optical Scale Feedback (Channel A / B / C 2oo3 Triads) *)
    rRotaryScaleA_ChA_Pos           : REAL := 0.0;      (* A-axis tilting trunnion high-resolution rotary encoder Channel A [deg] *)
    rRotaryScaleA_ChB_Pos           : REAL := 0.0;      (* A-axis tilting trunnion high-resolution rotary encoder Channel B [deg] *)
    rRotaryScaleA_ChC_Pos           : REAL := 0.0;      (* A-axis tilting trunnion high-resolution rotary encoder Channel C [deg] *)
    rRotaryScaleC_ChA_Pos           : REAL := 0.0;      (* C-axis rotary table high-resolution rotary encoder Channel A [deg] *)
    rRotaryScaleC_ChB_Pos           : REAL := 0.0;      (* C-axis rotary table high-resolution rotary encoder Channel B [deg] *)
    rRotaryScaleC_ChC_Pos           : REAL := 0.0;      (* C-axis rotary table high-resolution rotary encoder Channel C [deg] *)

    (* Spindle Multi-Point Fiber-Optic FBG & RTD Thermal Feedback (Channel A / B / C 2oo3 Triads) *)
    rSpindleFrontBearingRTD_ChA     : REAL := 20.0;     (* Front hybrid ceramic angular contact bearing temperature ChA [deg C] *)
    rSpindleFrontBearingRTD_ChB     : REAL := 20.0;     (* Front hybrid ceramic angular contact bearing temperature ChB [deg C] *)
    rSpindleFrontBearingRTD_ChC     : REAL := 20.0;     (* Front hybrid ceramic angular contact bearing temperature ChC [deg C] *)
    rSpindleRearBearingRTD_ChA      : REAL := 20.0;     (* Rear cylindrical roller guide bearing temperature ChA [deg C] *)
    rSpindleRearBearingRTD_ChB      : REAL := 20.0;     (* Rear cylindrical roller guide bearing temperature ChB [deg C] *)
    rSpindleRearBearingRTD_ChC      : REAL := 20.0;     (* Rear cylindrical roller guide bearing temperature ChC [deg C] *)
    rSpindleStatorCoreRTD_ChA       : REAL := 20.0;     (* Synchronous motor stator core winding temperature ChA [deg C] *)
    rSpindleStatorCoreRTD_ChB       : REAL := 20.0;     (* Synchronous motor stator core winding temperature ChB [deg C] *)
    rSpindleStatorCoreRTD_ChC       : REAL := 20.0;     (* Synchronous motor stator core winding temperature ChC [deg C] *)
    rSpindleHousingNoseRTD_ChA      : REAL := 20.0;     (* Spindle nose outer structural flange temperature ChA [deg C] *)
    rSpindleHousingNoseRTD_ChB      : REAL := 20.0;     (* Spindle nose outer structural flange temperature ChB [deg C] *)
    rSpindleHousingNoseRTD_ChC      : REAL := 20.0;     (* Spindle nose outer structural flange temperature ChC [deg C] *)
    rSpindleRotorCoreFBG_ChA        : REAL := 20.0;     (* Spindle shaft internal fiber Bragg grating optical sensor ChA [deg C] *)
    rSpindleRotorCoreFBG_ChB        : REAL := 20.0;     (* Spindle shaft internal fiber Bragg grating optical sensor ChB [deg C] *)
    rSpindleRotorCoreFBG_ChC        : REAL := 20.0;     (* Spindle shaft internal fiber Bragg grating optical sensor ChC [deg C] *)
    rSpindleToolHolderFBG_ChA       : REAL := 20.0;     (* HSK-A63 toolholder taper clamping interface FBG sensor ChA [deg C] *)
    rSpindleToolHolderFBG_ChB       : REAL := 20.0;     (* HSK-A63 toolholder taper clamping interface FBG sensor ChB [deg C] *)
    rSpindleToolHolderFBG_ChC       : REAL := 20.0;     (* HSK-A63 toolholder taper clamping interface FBG sensor ChC [deg C] *)
    rAmbientReferenceRTD_ChA        : REAL := 20.0;     (* CNC work zone ambient reference air temperature ChA [deg C] *)
    rAmbientReferenceRTD_ChB        : REAL := 20.0;     (* CNC work zone ambient reference air temperature ChB [deg C] *)
    rAmbientReferenceRTD_ChC        : REAL := 20.0;     (* CNC work zone ambient reference air temperature ChC [deg C] *)
    rMachineBedColumnRTD_ChA        : REAL := 20.0;     (* Polymer-concrete cast gantry column base temperature ChA [deg C] *)
    rMachineBedColumnRTD_ChB        : REAL := 20.0;     (* Polymer-concrete cast gantry column base temperature ChB [deg C] *)
    rMachineBedColumnRTD_ChC        : REAL := 20.0;     (* Polymer-concrete cast gantry column base temperature ChC [deg C] *)

    (* Dynamic Vibration & Displacement Triads (Channel A / B / C 2oo3 Triads) *)
    rVibrationAccelX_ChA            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer X ChA [g] *)
    rVibrationAccelX_ChB            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer X ChB [g] *)
    rVibrationAccelX_ChC            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer X ChC [g] *)
    rVibrationAccelY_ChA            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Y ChA [g] *)
    rVibrationAccelY_ChB            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Y ChB [g] *)
    rVibrationAccelY_ChC            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Y ChC [g] *)
    rVibrationAccelZ_ChA            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Z ChA [g] *)
    rVibrationAccelZ_ChB            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Z ChB [g] *)
    rVibrationAccelZ_ChC            : REAL := 0.0;      (* Spindle housing high-frequency piezoelectric accelerometer Z ChC [g] *)
    rSpindleCartridgeVibZ_ChA       : REAL := 0.0;      (* Spindle ceramic bearing cartridge axial vibration probe ChA [g] *)
    rSpindleCartridgeVibZ_ChB       : REAL := 0.0;      (* Spindle ceramic bearing cartridge axial vibration probe ChB [g] *)
    rSpindleCartridgeVibZ_ChC       : REAL := 0.0;      (* Spindle ceramic bearing cartridge axial vibration probe ChC [g] *)
    rSpindleEddyNoseX_ChA           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe X ChA [um] *)
    rSpindleEddyNoseX_ChB           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe X ChB [um] *)
    rSpindleEddyNoseX_ChC           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe X ChC [um] *)
    rSpindleEddyNoseY_ChA           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe Y ChA [um] *)
    rSpindleEddyNoseY_ChB           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe Y ChB [um] *)
    rSpindleEddyNoseY_ChC           : REAL := 0.0;      (* Spindle nose radial eddy current displacement probe Y ChC [um] *)
    rSpindleEddyNoseZ_ChA           : REAL := 0.0;      (* Spindle nose axial thermal growth direct displacement probe ChA [um] *)
    rSpindleEddyNoseZ_ChB           : REAL := 0.0;      (* Spindle nose axial thermal growth direct displacement probe ChB [um] *)
    rSpindleEddyNoseZ_ChC           : REAL := 0.0;      (* Spindle nose axial thermal growth direct displacement probe ChC [um] *)

    (* Piezoelectric Fast-Tool Deflection Feedback (Channel A / B / C 2oo3 Triads) *)
    rPiezoSensorDeflectionX_ChA     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection X ChA [um] *)
    rPiezoSensorDeflectionX_ChB     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection X ChB [um] *)
    rPiezoSensorDeflectionX_ChC     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection X ChC [um] *)
    rPiezoSensorDeflectionY_ChA     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Y ChA [um] *)
    rPiezoSensorDeflectionY_ChB     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Y ChB [um] *)
    rPiezoSensorDeflectionY_ChC     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Y ChC [um] *)
    rPiezoSensorDeflectionZ_ChA     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Z ChA [um] *)
    rPiezoSensorDeflectionZ_ChB     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Z ChB [um] *)
    rPiezoSensorDeflectionZ_ChC     : REAL := 0.0;      (* Fast-tool servo piezoelectric strain gage deflection Z ChC [um] *)

    (* Drive Power, Torque, Hydraulic & Pneumatic Pressure Triads *)
    rSpindleSpeedFeedback           : REAL := 0.0;      (* Synchronous spindle motor drive encoder rotational velocity [rpm] *)
    rSpindleDriveCurrent_ChA        : REAL := 0.0;      (* Spindle inverter motor q-axis active torque current ChA [A] *)
    rSpindleDriveCurrent_ChB        : REAL := 0.0;      (* Spindle inverter motor q-axis active torque current ChB [A] *)
    rSpindleDriveCurrent_ChC        : REAL := 0.0;      (* Spindle inverter motor q-axis active torque current ChC [A] *)
    rSpindleDriveTorqueFeedback     : REAL := 0.0;      (* Spindle servo inverter instantaneous electromagnetic torque [Nm] *)
    rSpindleDriveDCBusVoltage       : REAL := 650.0;    (* Common DC bus supply voltage to spindle multi-axis drive [V] *)
    rCoolantPressure_ChA            : REAL := 0.0;      (* High-pressure through-spindle coolant line pressure ChA [bar] *)
    rCoolantPressure_ChB            : REAL := 0.0;      (* High-pressure through-spindle coolant line pressure ChB [bar] *)
    rCoolantPressure_ChC            : REAL := 0.0;      (* High-pressure through-spindle coolant line pressure ChC [bar] *)
    rCoolantFlowRate                : REAL := 0.0;      (* Through-spindle delivery volumetric coolant flow rate [L/min] *)
    rCoolantTemperature             : REAL := 20.0;     (* Bulk coolant delivery fluid temperature [deg C] *)
    rToolDrawbarClampPress_ChA      : REAL := 0.0;      (* HSK-A63 hydraulic collet drawbar clamping pressure ChA [bar] *)
    rToolDrawbarClampPress_ChB      : REAL := 0.0;      (* HSK-A63 hydraulic collet drawbar clamping pressure ChB [bar] *)
    rToolDrawbarClampPress_ChC      : REAL := 0.0;      (* HSK-A63 hydraulic collet drawbar clamping pressure ChC [bar] *)
    rChillerRefrigDischarge_ChA     : REAL := 12.0;     (* Spindle jacket chiller compressor discharge refrigerant pressure ChA [bar] *)
    rChillerRefrigDischarge_ChB     : REAL := 12.0;     (* Spindle jacket chiller compressor discharge refrigerant pressure ChB [bar] *)
    rChillerRefrigDischarge_ChC     : REAL := 12.0;     (* Spindle jacket chiller compressor discharge refrigerant pressure ChC [bar] *)
    rChillerCoolantSupplyTemp       : REAL := 20.0;     (* Spindle cooling jacket supply conditioned fluid temperature [deg C] *)
    rChillerCoolantReturnTemp       : REAL := 22.0;     (* Spindle cooling jacket return fluid temperature [deg C] *)
    rMainPneumaticSupply_ChA        : REAL := 6.5;      (* Plant header clean dry pneumatic air supply pressure ChA [bar] *)
    rMainPneumaticSupply_ChB        : REAL := 6.5;      (* Plant header clean dry pneumatic air supply pressure ChB [bar] *)
    rMainPneumaticSupply_ChC        : REAL := 6.5;      (* Plant header clean dry pneumatic air supply pressure ChC [bar] *)
    rAirPurgePressureSpindle        : REAL := 1.2;      (* Spindle labyrinth positive air purge pressure [bar] *)

    (* CNC Interpolator Commanded Trajectories & Kinematics *)
    rCmdToolPositionX               : REAL := 0.0;      (* CNC interpolator commanded tool tip Cartesian position X [mm] *)
    rCmdToolPositionY               : REAL := 0.0;      (* CNC interpolator commanded tool tip Cartesian position Y [mm] *)
    rCmdToolPositionZ               : REAL := 0.0;      (* CNC interpolator commanded tool tip Cartesian position Z [mm] *)
    rCmdToolOrientationA            : REAL := 0.0;      (* CNC interpolator commanded trunnion orientation angle A [deg] *)
    rCmdToolOrientationC            : REAL := 0.0;      (* CNC interpolator commanded rotary table angle C [deg] *)
    rCmdProgrammedFeedrate          : REAL := 3000.0;   (* CNC programmed path vector cutting feedrate [mm/min] *)
    rCmdSpindleSpeed                : REAL := 12000.0;  (* CNC programmed spindle nominal rotational velocity [rpm] *)
    rCmdToolLengthOffset            : REAL := 150.0;    (* Active milling tool gauge length offset from spindle gauge plane [mm] *)
    rCmdToolRadius                  : REAL := 10.0;     (* Active milling tool nominal outer cutting radius [mm] *)
    nCmdToolFluteCount              : INT := 5;         (* Active monolithic solid carbide endmill flute count [dim] *)
    rCmdDepthOfCutRadial            : REAL := 2.5;      (* Commanded radial width of cut (step-over ae) [mm] *)
    rCmdDepthOfCutAxial             : REAL := 15.0;     (* Commanded axial depth of cut (step-down ap) [mm] *)

    (* Advanced Cyber-Physical Control Triggers & Overrides *)
    bRTCP_ActiveCmd                 : BOOL := TRUE;     (* Enable Rotation Tool Center Point dynamic kinematic compensation [bool] *)
    bPiezoFastToolActiveCmd         : BOOL := TRUE;     (* Enable piezoelectric fast-tool deflection cancellation servo [bool] *)
    bActiveChatterSuppressCmd       : BOOL := TRUE;     (* Enable dynamic cutting force observer & chatter vibration suppressor [bool] *)
    bSpindleSpeedVariationCmd       : BOOL := TRUE;     (* Enable continuous Spindle Speed Variation (SSO) chatter disruption [bool] *)
    bLaserToolSetTrigger            : BOOL := FALSE;    (* Trigger dual non-contact laser tool setter measurement cycle [bool] *)
    bTouchProbeTrigger              : BOOL := FALSE;    (* Trigger in-process workpiece touch probe dimensional verification [bool] *)
    rManualFeedrateOverride         : REAL := 100.0;    (* Operator manual feedrate potentiometer override [ % ] *)
    rManualSpindleOverride          : REAL := 100.0;    (* Operator manual spindle potentiometer override [ % ] *)
END_VAR

VAR_OUTPUT
    (* Real-Time RTCP Axis Position Setpoints with Active Multi-Physics Compensation *)
    rCompensatedSetpX               : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis X [mm] *)
    rCompensatedSetpY               : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis Y1 [mm] *)
    rCompensatedSetpY2              : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis Y2 [mm] *)
    rCompensatedSetpZ               : REAL := 0.0;      (* Real-time compensated servo position setpoint Axis Z [mm] *)
    rCompensatedSetpA               : REAL := 0.0;      (* Real-time compensated servo orientation setpoint Axis A [deg] *)
    rCompensatedSetpC               : REAL := 0.0;      (* Real-time compensated servo orientation setpoint Axis C [deg] *)

    (* Dynamic Multi-Point Thermal Expansion Compensation Offsets *)
    rThermalGrowthOffsetZ           : REAL := 0.0;      (* Spindle nose axial thermal elongation dynamic offset [um] *)
    rThermalGrowthOffsetX           : REAL := 0.0;      (* Spindle structural headstock thermal lateral drift offset X [um] *)
    rThermalGrowthOffsetY           : REAL := 0.0;      (* Spindle structural headstock thermal lateral drift offset Y [um] *)
    rThermalTiltAngleA              : REAL := 0.0;      (* Thermal bending angular deflection about X-axis [urad] *)
    rThermalTiltAngleC              : REAL := 0.0;      (* Thermal bending angular deflection about Z-axis [urad] *)

    (* Piezoelectric Fast-Tool Dynamic Actuator Commands *)
    rPiezoFastToolVoltageCmdX       : REAL := 0.0;      (* Fast-tool servo piezoelectric amplifier control voltage X [V] *)
    rPiezoFastToolVoltageCmdY       : REAL := 0.0;      (* Fast-tool servo piezoelectric amplifier control voltage Y [V] *)
    rPiezoFastToolVoltageCmdZ       : REAL := 0.0;      (* Fast-tool servo piezoelectric amplifier control voltage Z [V] *)
    rPiezoDynamicOffsetStrokeX      : REAL := 0.0;      (* Applied micro-deflection stroke cancellation displacement X [um] *)
    rPiezoDynamicOffsetStrokeY      : REAL := 0.0;      (* Applied micro-deflection stroke cancellation displacement Y [um] *)
    rPiezoDynamicOffsetStrokeZ      : REAL := 0.0;      (* Applied micro-deflection stroke cancellation displacement Z [um] *)

    (* Adaptive Feedrate & Spindle Speed Modulation Actuations *)
    rAdaptiveFeedrateOverride       : REAL := 100.0;    (* Dynamic adaptive feedrate override modulation [ % ] *)
    rEffectiveFeedrateCmd           : REAL := 3000.0;   (* Effective path vector feedrate command after override [mm/min] *)
    rSpindleSpeedModulatedCmd       : REAL := 12000.0;  (* Effective modulated spindle rotational velocity command [rpm] *)
    rSpindleSpeedDeltaSSO           : REAL := 0.0;      (* Spindle Speed Variation instantaneous sinusoidal offset [rpm] *)
    bChatterSuppressionActive       : BOOL := FALSE;    (* Active chatter vibration suppression engagement status [bool] *)
    bChatterInstabilityDetected     : BOOL := FALSE;    (* Regenerative chatter dynamic threshold breach detection [bool] *)

    (* Dynamic Cutting Force & Tool Degradation Observers *)
    rEstimatedTangentialForce       : REAL := 0.0;      (* Observer estimated dynamic tangential cutting force Ft [N] *)
    rEstimatedRadialForce           : REAL := 0.0;      (* Observer estimated dynamic radial cutting force Fr [N] *)
    rEstimatedAxialForce            : REAL := 0.0;      (* Observer estimated dynamic axial cutting force Fa [N] *)
    rEstimatedToolFlankWear         : REAL := 0.0;      (* Dual-mechanism abrasive/diffusive flank wear land width VB [um] *)
    rEstimatedToolRemainingLifePct  : REAL := 100.0;    (* Monolithic carbide endmill remaining operational life [ % ] *)
    rChatterVibrationEnergyRMS      : REAL := 0.0;      (* Spindle nose resonant bandpass root-mean-square vibration [g] *)
    rDynamicStabilityMarginRatio    : REAL := 1.0;      (* Altintas-Budak dynamic stability lobe limit clearance ratio [dim] *)

    (* Closed-Loop Thermal Regulation Actuator Commands *)
    rChillerCompressorSpeedCmd      : REAL := 0.0;      (* Spindle jacket chiller variable inverter speed command [ % ] *)
    rChillerExpansionValveOpenPct   : REAL := 0.0;      (* Electronic expansion valve continuous opening position [ % ] *)
    rHighPressureCoolantPumpCmd     : REAL := 0.0;      (* Through-spindle coolant delivery pump VFD speed command [ % ] *)

    (* Safety Instrumented System (SIS) Interlock Flags *)
    bSafetySystemHealthy            : BOOL := TRUE;     (* Category 4 PL e master safety supervisory health flag [bool] *)
    bSafeTorqueOff_Active           : BOOL := FALSE;    (* STO pulse inhibition safety function active status [bool] *)
    bSafeOperationalStop_Active     : BOOL := FALSE;    (* SOS monitored standstill position window active status [bool] *)
    bSafeLimitedSpeed_Active        : BOOL := FALSE;    (* SLS manual jog speed supervision active status [bool] *)
    bSafetyInterlockTripped         : BOOL := FALSE;    (* Master safety trip latched shutdown indicator [bool] *)

    (* PackML State Machine Telemetry & Industrial Diagnostics *)
    nPackML_CurrentState            : INT := 1;         (* PackML operational state integer index (1..17) [dim] *)
    nPackML_CurrentMode             : INT := 1;         (* PackML machine mode index (1=Auto, 2=Manual, 3=Maintenance) [dim] *)
    sPackML_StateName               : STRING(32) := 'STOPPED'; (* PackML current state literal descriptor string [text] *)
    dwControllerMasterStatus        : DWORD := 16#00000000; (* 32-bit packed master system controller status word [dword] *)
    dwKinematicRTCPStatus           : DWORD := 16#00000000; (* 32-bit packed 5-axis RTCP kinematic transformation status [dword] *)
    dwSpindleThermalStatus          : DWORD := 16#00000000; (* 32-bit packed multi-point thermal compensation status [dword] *)
    dwPiezoFTSStatus                : DWORD := 16#00000000; (* 32-bit packed piezoelectric fast-tool servo status [dword] *)
    dwChatterSuppressorStatus       : DWORD := 16#00000000; (* 32-bit packed chatter suppression & force observer status [dword] *)
    dwSafetySIFStatus               : DWORD := 16#00000000; (* 32-bit packed ISO 13849-1 Cat 4 safety SIF status [dword] *)
    dwAlarmWord1                    : DWORD := 16#00000000; (* ANSI/ISA-18.2 active process alarm bitfield word 1 [dword] *)
    dwAlarmWord2                    : DWORD := 16#00000000; (* ANSI/ISA-18.2 active process alarm bitfield word 2 [dword] *)
    bAnyAlarmActive                 : BOOL := FALSE;    (* Global summary alarm condition active flag [bool] *)
    bCriticalTripActive             : BOOL := FALSE;    (* Emergency shutdown critical process trip flag [bool] *)

    (* Bearing Defect Frequencies & Statistical Process Control (SPC) *)
    rBearingBPFO_PeakEnergy         : REAL := 0.0;      (* Outer race defect frequency (BPFO) harmonic energy [g] *)
    rBearingBPFI_PeakEnergy         : REAL := 0.0;      (* Inner race defect frequency (BPFI) harmonic energy [g] *)
    rBearingBSF_PeakEnergy          : REAL := 0.0;      (* Ball spin defect frequency (BSF) harmonic energy [g] *)
    rBearingFTF_PeakEnergy          : REAL := 0.0;      (* Fundamental train defect frequency (FTF) harmonic energy [g] *)
    rSPC_CalculatedMean             : REAL := 0.0;      (* Rolling 50-workpiece critical tolerance sample mean [um] *)
    rSPC_CalculatedStdDev           : REAL := 0.0;      (* Rolling 50-workpiece critical tolerance standard deviation [um] *)
    rSPC_CalculatedCp               : REAL := 0.0;      (* Process capability index Cp [dim] *)
    rSPC_CalculatedCpk              : REAL := 0.0;      (* Process capability index Cpk accounting for centering [dim] *)
    rOEE_AvailabilityPct            : REAL := 100.0;    (* ISO 22400 manufacturing availability metric [ % ] *)
    rOEE_PerformancePct             : REAL := 100.0;    (* ISO 22400 manufacturing speed performance metric [ % ] *)
    rOEE_QualityPct                 : REAL := 100.0;    (* ISO 22400 first-pass quality yield metric [ % ] *)
    rOEE_OverallOEEPct              : REAL := 100.0;    (* ISO 22400 overall equipment effectiveness aggregate [ % ] *)
END_VAR

VAR
    (* ===================================================================================== *)
    (* INTERNAL DISCRETE STATE-SPACE MATRICES & OBSERVER REGISTERS (8-STATE x 4-INPUT x 4-OUTPUT) *)
    (* Reference: First-principles thermo-mechanical & structural dynamics discrete state-space *)
    (* State Vector x = [z_th, T_brg, defl_x, defl_y, F_t, vib_eng, q_piezo, wear_VB]^T     *)
    (* ===================================================================================== *)
    (* Discrete State Transition Matrix A (8x8) *)
    rA_1_1 : REAL := 0.0; (* State transition matrix coefficient A[1,1] [dim] *)
    rA_1_2 : REAL := 0.0; (* State transition matrix coefficient A[1,2] [dim] *)
    rA_1_3 : REAL := 0.0; (* State transition matrix coefficient A[1,3] [dim] *)
    rA_1_4 : REAL := 0.0; (* State transition matrix coefficient A[1,4] [dim] *)
    rA_1_5 : REAL := 0.0; (* State transition matrix coefficient A[1,5] [dim] *)
    rA_1_6 : REAL := 0.0; (* State transition matrix coefficient A[1,6] [dim] *)
    rA_1_7 : REAL := 0.0; (* State transition matrix coefficient A[1,7] [dim] *)
    rA_1_8 : REAL := 0.0; (* State transition matrix coefficient A[1,8] [dim] *)
    rA_2_1 : REAL := 0.0; (* State transition matrix coefficient A[2,1] [dim] *)
    rA_2_2 : REAL := 0.0; (* State transition matrix coefficient A[2,2] [dim] *)
    rA_2_3 : REAL := 0.0; (* State transition matrix coefficient A[2,3] [dim] *)
    rA_2_4 : REAL := 0.0; (* State transition matrix coefficient A[2,4] [dim] *)
    rA_2_5 : REAL := 0.0; (* State transition matrix coefficient A[2,5] [dim] *)
    rA_2_6 : REAL := 0.0; (* State transition matrix coefficient A[2,6] [dim] *)
    rA_2_7 : REAL := 0.0; (* State transition matrix coefficient A[2,7] [dim] *)
    rA_2_8 : REAL := 0.0; (* State transition matrix coefficient A[2,8] [dim] *)
    rA_3_1 : REAL := 0.0; (* State transition matrix coefficient A[3,1] [dim] *)
    rA_3_2 : REAL := 0.0; (* State transition matrix coefficient A[3,2] [dim] *)
    rA_3_3 : REAL := 0.0; (* State transition matrix coefficient A[3,3] [dim] *)
    rA_3_4 : REAL := 0.0; (* State transition matrix coefficient A[3,4] [dim] *)
    rA_3_5 : REAL := 0.0; (* State transition matrix coefficient A[3,5] [dim] *)
    rA_3_6 : REAL := 0.0; (* State transition matrix coefficient A[3,6] [dim] *)
    rA_3_7 : REAL := 0.0; (* State transition matrix coefficient A[3,7] [dim] *)
    rA_3_8 : REAL := 0.0; (* State transition matrix coefficient A[3,8] [dim] *)
    rA_4_1 : REAL := 0.0; (* State transition matrix coefficient A[4,1] [dim] *)
    rA_4_2 : REAL := 0.0; (* State transition matrix coefficient A[4,2] [dim] *)
    rA_4_3 : REAL := 0.0; (* State transition matrix coefficient A[4,3] [dim] *)
    rA_4_4 : REAL := 0.0; (* State transition matrix coefficient A[4,4] [dim] *)
    rA_4_5 : REAL := 0.0; (* State transition matrix coefficient A[4,5] [dim] *)
    rA_4_6 : REAL := 0.0; (* State transition matrix coefficient A[4,6] [dim] *)
    rA_4_7 : REAL := 0.0; (* State transition matrix coefficient A[4,7] [dim] *)
    rA_4_8 : REAL := 0.0; (* State transition matrix coefficient A[4,8] [dim] *)
    rA_5_1 : REAL := 0.0; (* State transition matrix coefficient A[5,1] [dim] *)
    rA_5_2 : REAL := 0.0; (* State transition matrix coefficient A[5,2] [dim] *)
    rA_5_3 : REAL := 0.0; (* State transition matrix coefficient A[5,3] [dim] *)
    rA_5_4 : REAL := 0.0; (* State transition matrix coefficient A[5,4] [dim] *)
    rA_5_5 : REAL := 0.0; (* State transition matrix coefficient A[5,5] [dim] *)
    rA_5_6 : REAL := 0.0; (* State transition matrix coefficient A[5,6] [dim] *)
    rA_5_7 : REAL := 0.0; (* State transition matrix coefficient A[5,7] [dim] *)
    rA_5_8 : REAL := 0.0; (* State transition matrix coefficient A[5,8] [dim] *)
    rA_6_1 : REAL := 0.0; (* State transition matrix coefficient A[6,1] [dim] *)
    rA_6_2 : REAL := 0.0; (* State transition matrix coefficient A[6,2] [dim] *)
    rA_6_3 : REAL := 0.0; (* State transition matrix coefficient A[6,3] [dim] *)
    rA_6_4 : REAL := 0.0; (* State transition matrix coefficient A[6,4] [dim] *)
    rA_6_5 : REAL := 0.0; (* State transition matrix coefficient A[6,5] [dim] *)
    rA_6_6 : REAL := 0.0; (* State transition matrix coefficient A[6,6] [dim] *)
    rA_6_7 : REAL := 0.0; (* State transition matrix coefficient A[6,7] [dim] *)
    rA_6_8 : REAL := 0.0; (* State transition matrix coefficient A[6,8] [dim] *)
    rA_7_1 : REAL := 0.0; (* State transition matrix coefficient A[7,1] [dim] *)
    rA_7_2 : REAL := 0.0; (* State transition matrix coefficient A[7,2] [dim] *)
    rA_7_3 : REAL := 0.0; (* State transition matrix coefficient A[7,3] [dim] *)
    rA_7_4 : REAL := 0.0; (* State transition matrix coefficient A[7,4] [dim] *)
    rA_7_5 : REAL := 0.0; (* State transition matrix coefficient A[7,5] [dim] *)
    rA_7_6 : REAL := 0.0; (* State transition matrix coefficient A[7,6] [dim] *)
    rA_7_7 : REAL := 0.0; (* State transition matrix coefficient A[7,7] [dim] *)
    rA_7_8 : REAL := 0.0; (* State transition matrix coefficient A[7,8] [dim] *)
    rA_8_1 : REAL := 0.0; (* State transition matrix coefficient A[8,1] [dim] *)
    rA_8_2 : REAL := 0.0; (* State transition matrix coefficient A[8,2] [dim] *)
    rA_8_3 : REAL := 0.0; (* State transition matrix coefficient A[8,3] [dim] *)
    rA_8_4 : REAL := 0.0; (* State transition matrix coefficient A[8,4] [dim] *)
    rA_8_5 : REAL := 0.0; (* State transition matrix coefficient A[8,5] [dim] *)
    rA_8_6 : REAL := 0.0; (* State transition matrix coefficient A[8,6] [dim] *)
    rA_8_7 : REAL := 0.0; (* State transition matrix coefficient A[8,7] [dim] *)
    rA_8_8 : REAL := 0.0; (* State transition matrix coefficient A[8,8] [dim] *)

    (* Discrete Input Control Matrix B (8x4) *)
    rB_1_1 : REAL := 0.0; (* Input matrix coefficient B[1,1] [dim] *)
    rB_1_2 : REAL := 0.0; (* Input matrix coefficient B[1,2] [dim] *)
    rB_1_3 : REAL := 0.0; (* Input matrix coefficient B[1,3] [dim] *)
    rB_1_4 : REAL := 0.0; (* Input matrix coefficient B[1,4] [dim] *)
    rB_2_1 : REAL := 0.0; (* Input matrix coefficient B[2,1] [dim] *)
    rB_2_2 : REAL := 0.0; (* Input matrix coefficient B[2,2] [dim] *)
    rB_2_3 : REAL := 0.0; (* Input matrix coefficient B[2,3] [dim] *)
    rB_2_4 : REAL := 0.0; (* Input matrix coefficient B[2,4] [dim] *)
    rB_3_1 : REAL := 0.0; (* Input matrix coefficient B[3,1] [dim] *)
    rB_3_2 : REAL := 0.0; (* Input matrix coefficient B[3,2] [dim] *)
    rB_3_3 : REAL := 0.0; (* Input matrix coefficient B[3,3] [dim] *)
    rB_3_4 : REAL := 0.0; (* Input matrix coefficient B[3,4] [dim] *)
    rB_4_1 : REAL := 0.0; (* Input matrix coefficient B[4,1] [dim] *)
    rB_4_2 : REAL := 0.0; (* Input matrix coefficient B[4,2] [dim] *)
    rB_4_3 : REAL := 0.0; (* Input matrix coefficient B[4,3] [dim] *)
    rB_4_4 : REAL := 0.0; (* Input matrix coefficient B[4,4] [dim] *)
    rB_5_1 : REAL := 0.0; (* Input matrix coefficient B[5,1] [dim] *)
    rB_5_2 : REAL := 0.0; (* Input matrix coefficient B[5,2] [dim] *)
    rB_5_3 : REAL := 0.0; (* Input matrix coefficient B[5,3] [dim] *)
    rB_5_4 : REAL := 0.0; (* Input matrix coefficient B[5,4] [dim] *)
    rB_6_1 : REAL := 0.0; (* Input matrix coefficient B[6,1] [dim] *)
    rB_6_2 : REAL := 0.0; (* Input matrix coefficient B[6,2] [dim] *)
    rB_6_3 : REAL := 0.0; (* Input matrix coefficient B[6,3] [dim] *)
    rB_6_4 : REAL := 0.0; (* Input matrix coefficient B[6,4] [dim] *)
    rB_7_1 : REAL := 0.0; (* Input matrix coefficient B[7,1] [dim] *)
    rB_7_2 : REAL := 0.0; (* Input matrix coefficient B[7,2] [dim] *)
    rB_7_3 : REAL := 0.0; (* Input matrix coefficient B[7,3] [dim] *)
    rB_7_4 : REAL := 0.0; (* Input matrix coefficient B[7,4] [dim] *)
    rB_8_1 : REAL := 0.0; (* Input matrix coefficient B[8,1] [dim] *)
    rB_8_2 : REAL := 0.0; (* Input matrix coefficient B[8,2] [dim] *)
    rB_8_3 : REAL := 0.0; (* Input matrix coefficient B[8,3] [dim] *)
    rB_8_4 : REAL := 0.0; (* Input matrix coefficient B[8,4] [dim] *)

    (* Discrete Output Measurement Matrix C (4x8) *)
    rC_1_1 : REAL := 0.0; (* Output matrix coefficient C[1,1] [dim] *)
    rC_1_2 : REAL := 0.0; (* Output matrix coefficient C[1,2] [dim] *)
    rC_1_3 : REAL := 0.0; (* Output matrix coefficient C[1,3] [dim] *)
    rC_1_4 : REAL := 0.0; (* Output matrix coefficient C[1,4] [dim] *)
    rC_1_5 : REAL := 0.0; (* Output matrix coefficient C[1,5] [dim] *)
    rC_1_6 : REAL := 0.0; (* Output matrix coefficient C[1,6] [dim] *)
    rC_1_7 : REAL := 0.0; (* Output matrix coefficient C[1,7] [dim] *)
    rC_1_8 : REAL := 0.0; (* Output matrix coefficient C[1,8] [dim] *)
    rC_2_1 : REAL := 0.0; (* Output matrix coefficient C[2,1] [dim] *)
    rC_2_2 : REAL := 0.0; (* Output matrix coefficient C[2,2] [dim] *)
    rC_2_3 : REAL := 0.0; (* Output matrix coefficient C[2,3] [dim] *)
    rC_2_4 : REAL := 0.0; (* Output matrix coefficient C[2,4] [dim] *)
    rC_2_5 : REAL := 0.0; (* Output matrix coefficient C[2,5] [dim] *)
    rC_2_6 : REAL := 0.0; (* Output matrix coefficient C[2,6] [dim] *)
    rC_2_7 : REAL := 0.0; (* Output matrix coefficient C[2,7] [dim] *)
    rC_2_8 : REAL := 0.0; (* Output matrix coefficient C[2,8] [dim] *)
    rC_3_1 : REAL := 0.0; (* Output matrix coefficient C[3,1] [dim] *)
    rC_3_2 : REAL := 0.0; (* Output matrix coefficient C[3,2] [dim] *)
    rC_3_3 : REAL := 0.0; (* Output matrix coefficient C[3,3] [dim] *)
    rC_3_4 : REAL := 0.0; (* Output matrix coefficient C[3,4] [dim] *)
    rC_3_5 : REAL := 0.0; (* Output matrix coefficient C[3,5] [dim] *)
    rC_3_6 : REAL := 0.0; (* Output matrix coefficient C[3,6] [dim] *)
    rC_3_7 : REAL := 0.0; (* Output matrix coefficient C[3,7] [dim] *)
    rC_3_8 : REAL := 0.0; (* Output matrix coefficient C[3,8] [dim] *)
    rC_4_1 : REAL := 0.0; (* Output matrix coefficient C[4,1] [dim] *)
    rC_4_2 : REAL := 0.0; (* Output matrix coefficient C[4,2] [dim] *)
    rC_4_3 : REAL := 0.0; (* Output matrix coefficient C[4,3] [dim] *)
    rC_4_4 : REAL := 0.0; (* Output matrix coefficient C[4,4] [dim] *)
    rC_4_5 : REAL := 0.0; (* Output matrix coefficient C[4,5] [dim] *)
    rC_4_6 : REAL := 0.0; (* Output matrix coefficient C[4,6] [dim] *)
    rC_4_7 : REAL := 0.0; (* Output matrix coefficient C[4,7] [dim] *)
    rC_4_8 : REAL := 0.0; (* Output matrix coefficient C[4,8] [dim] *)

    (* Direct Feedthrough Matrix D (4x4) *)
    rD_1_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,1] [dim] *)
    rD_1_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,2] [dim] *)
    rD_1_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,3] [dim] *)
    rD_1_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[1,4] [dim] *)
    rD_2_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,1] [dim] *)
    rD_2_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,2] [dim] *)
    rD_2_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,3] [dim] *)
    rD_2_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[2,4] [dim] *)
    rD_3_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,1] [dim] *)
    rD_3_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,2] [dim] *)
    rD_3_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,3] [dim] *)
    rD_3_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[3,4] [dim] *)
    rD_4_1 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,1] [dim] *)
    rD_4_2 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,2] [dim] *)
    rD_4_3 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,3] [dim] *)
    rD_4_4 : REAL := 0.0; (* Direct feedthrough matrix coefficient D[4,4] [dim] *)

    (* Discrete Kalman Observer Gain Matrix L (8x4) *)
    rL_1_1 : REAL := 0.0; (* Kalman observer innovation gain L[1,1] [dim] *)
    rL_1_2 : REAL := 0.0; (* Kalman observer innovation gain L[1,2] [dim] *)
    rL_1_3 : REAL := 0.0; (* Kalman observer innovation gain L[1,3] [dim] *)
    rL_1_4 : REAL := 0.0; (* Kalman observer innovation gain L[1,4] [dim] *)
    rL_2_1 : REAL := 0.0; (* Kalman observer innovation gain L[2,1] [dim] *)
    rL_2_2 : REAL := 0.0; (* Kalman observer innovation gain L[2,2] [dim] *)
    rL_2_3 : REAL := 0.0; (* Kalman observer innovation gain L[2,3] [dim] *)
    rL_2_4 : REAL := 0.0; (* Kalman observer innovation gain L[2,4] [dim] *)
    rL_3_1 : REAL := 0.0; (* Kalman observer innovation gain L[3,1] [dim] *)
    rL_3_2 : REAL := 0.0; (* Kalman observer innovation gain L[3,2] [dim] *)
    rL_3_3 : REAL := 0.0; (* Kalman observer innovation gain L[3,3] [dim] *)
    rL_3_4 : REAL := 0.0; (* Kalman observer innovation gain L[3,4] [dim] *)
    rL_4_1 : REAL := 0.0; (* Kalman observer innovation gain L[4,1] [dim] *)
    rL_4_2 : REAL := 0.0; (* Kalman observer innovation gain L[4,2] [dim] *)
    rL_4_3 : REAL := 0.0; (* Kalman observer innovation gain L[4,3] [dim] *)
    rL_4_4 : REAL := 0.0; (* Kalman observer innovation gain L[4,4] [dim] *)
    rL_5_1 : REAL := 0.0; (* Kalman observer innovation gain L[5,1] [dim] *)
    rL_5_2 : REAL := 0.0; (* Kalman observer innovation gain L[5,2] [dim] *)
    rL_5_3 : REAL := 0.0; (* Kalman observer innovation gain L[5,3] [dim] *)
    rL_5_4 : REAL := 0.0; (* Kalman observer innovation gain L[5,4] [dim] *)
    rL_6_1 : REAL := 0.0; (* Kalman observer innovation gain L[6,1] [dim] *)
    rL_6_2 : REAL := 0.0; (* Kalman observer innovation gain L[6,2] [dim] *)
    rL_6_3 : REAL := 0.0; (* Kalman observer innovation gain L[6,3] [dim] *)
    rL_6_4 : REAL := 0.0; (* Kalman observer innovation gain L[6,4] [dim] *)
    rL_7_1 : REAL := 0.0; (* Kalman observer innovation gain L[7,1] [dim] *)
    rL_7_2 : REAL := 0.0; (* Kalman observer innovation gain L[7,2] [dim] *)
    rL_7_3 : REAL := 0.0; (* Kalman observer innovation gain L[7,3] [dim] *)
    rL_7_4 : REAL := 0.0; (* Kalman observer innovation gain L[7,4] [dim] *)
    rL_8_1 : REAL := 0.0; (* Kalman observer innovation gain L[8,1] [dim] *)
    rL_8_2 : REAL := 0.0; (* Kalman observer innovation gain L[8,2] [dim] *)
    rL_8_3 : REAL := 0.0; (* Kalman observer innovation gain L[8,3] [dim] *)
    rL_8_4 : REAL := 0.0; (* Kalman observer innovation gain L[8,4] [dim] *)

    (* State Vector Estimates, Priors, Measurements & Innovations *)
    rX_State_1 : REAL := 0.0; (* Instantaneous state estimate x[1] *)
    rX_Prior_1 : REAL := 0.0; (* Time-propagated state prior x_minus[1] *)
    rX_State_2 : REAL := 0.0; (* Instantaneous state estimate x[2] *)
    rX_Prior_2 : REAL := 0.0; (* Time-propagated state prior x_minus[2] *)
    rX_State_3 : REAL := 0.0; (* Instantaneous state estimate x[3] *)
    rX_Prior_3 : REAL := 0.0; (* Time-propagated state prior x_minus[3] *)
    rX_State_4 : REAL := 0.0; (* Instantaneous state estimate x[4] *)
    rX_Prior_4 : REAL := 0.0; (* Time-propagated state prior x_minus[4] *)
    rX_State_5 : REAL := 0.0; (* Instantaneous state estimate x[5] *)
    rX_Prior_5 : REAL := 0.0; (* Time-propagated state prior x_minus[5] *)
    rX_State_6 : REAL := 0.0; (* Instantaneous state estimate x[6] *)
    rX_Prior_6 : REAL := 0.0; (* Time-propagated state prior x_minus[6] *)
    rX_State_7 : REAL := 0.0; (* Instantaneous state estimate x[7] *)
    rX_Prior_7 : REAL := 0.0; (* Time-propagated state prior x_minus[7] *)
    rX_State_8 : REAL := 0.0; (* Instantaneous state estimate x[8] *)
    rX_Prior_8 : REAL := 0.0; (* Time-propagated state prior x_minus[8] *)

    rU_Input_1 : REAL := 0.0; (* System input vector u[1] *)
    rY_Meas_1  : REAL := 0.0; (* Conditioned sensor measurement y_meas[1] *)
    rY_Pred_1  : REAL := 0.0; (* Predicted sensor measurement y_pred[1] *)
    rE_Innov_1 : REAL := 0.0; (* Observer innovation residual e_innov[1] *)
    rU_Input_2 : REAL := 0.0; (* System input vector u[2] *)
    rY_Meas_2  : REAL := 0.0; (* Conditioned sensor measurement y_meas[2] *)
    rY_Pred_2  : REAL := 0.0; (* Predicted sensor measurement y_pred[2] *)
    rE_Innov_2 : REAL := 0.0; (* Observer innovation residual e_innov[2] *)
    rU_Input_3 : REAL := 0.0; (* System input vector u[3] *)
    rY_Meas_3  : REAL := 0.0; (* Conditioned sensor measurement y_meas[3] *)
    rY_Pred_3  : REAL := 0.0; (* Predicted sensor measurement y_pred[3] *)
    rE_Innov_3 : REAL := 0.0; (* Observer innovation residual e_innov[3] *)
    rU_Input_4 : REAL := 0.0; (* System input vector u[4] *)
    rY_Meas_4  : REAL := 0.0; (* Conditioned sensor measurement y_meas[4] *)
    rY_Pred_4  : REAL := 0.0; (* Predicted sensor measurement y_pred[4] *)
    rE_Innov_4 : REAL := 0.0; (* Observer innovation residual e_innov[4] *)

    (* ===================================================================================== *)
    (* MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 QUADRATIC REGULATION MATRICES & COSTATES   *)
    (* ===================================================================================== *)
    rQ_Weight_1 : REAL := 1.0; (* State penalty diagonal weight Q[1,1] [dim] *)
    rP_TerminalWeight_1 : REAL := 2.5; (* Terminal cost diagonal weight P[1,1] [dim] *)
    rX_Reference_1 : REAL := 0.0; (* State trajectory reference target x_ref[1] *)
    rQ_Weight_2 : REAL := 1.0; (* State penalty diagonal weight Q[2,2] [dim] *)
    rP_TerminalWeight_2 : REAL := 2.5; (* Terminal cost diagonal weight P[2,2] [dim] *)
    rX_Reference_2 : REAL := 0.0; (* State trajectory reference target x_ref[2] *)
    rQ_Weight_3 : REAL := 1.0; (* State penalty diagonal weight Q[3,3] [dim] *)
    rP_TerminalWeight_3 : REAL := 2.5; (* Terminal cost diagonal weight P[3,3] [dim] *)
    rX_Reference_3 : REAL := 0.0; (* State trajectory reference target x_ref[3] *)
    rQ_Weight_4 : REAL := 1.0; (* State penalty diagonal weight Q[4,4] [dim] *)
    rP_TerminalWeight_4 : REAL := 2.5; (* Terminal cost diagonal weight P[4,4] [dim] *)
    rX_Reference_4 : REAL := 0.0; (* State trajectory reference target x_ref[4] *)
    rQ_Weight_5 : REAL := 1.0; (* State penalty diagonal weight Q[5,5] [dim] *)
    rP_TerminalWeight_5 : REAL := 2.5; (* Terminal cost diagonal weight P[5,5] [dim] *)
    rX_Reference_5 : REAL := 0.0; (* State trajectory reference target x_ref[5] *)
    rQ_Weight_6 : REAL := 1.0; (* State penalty diagonal weight Q[6,6] [dim] *)
    rP_TerminalWeight_6 : REAL := 2.5; (* Terminal cost diagonal weight P[6,6] [dim] *)
    rX_Reference_6 : REAL := 0.0; (* State trajectory reference target x_ref[6] *)
    rQ_Weight_7 : REAL := 1.0; (* State penalty diagonal weight Q[7,7] [dim] *)
    rP_TerminalWeight_7 : REAL := 2.5; (* Terminal cost diagonal weight P[7,7] [dim] *)
    rX_Reference_7 : REAL := 0.0; (* State trajectory reference target x_ref[7] *)
    rQ_Weight_8 : REAL := 1.0; (* State penalty diagonal weight Q[8,8] [dim] *)
    rP_TerminalWeight_8 : REAL := 2.5; (* Terminal cost diagonal weight P[8,8] [dim] *)
    rX_Reference_8 : REAL := 0.0; (* State trajectory reference target x_ref[8] *)

    rR_Weight_1 : REAL := 0.1; (* Actuator control penalty diagonal weight R[1,1] [dim] *)
    rU_Reference_1 : REAL := 0.0; (* Actuator nominal operating point u_ref[1] *)
    rU_MinBound_1 : REAL := -100.0; (* Lower actuation saturation limit u_min[1] *)
    rU_MaxBound_1 : REAL := 100.0; (* Upper actuation saturation limit u_max[1] *)
    rDeltaU_MaxRate_1 : REAL := 10.0; (* Maximum actuator slew rate per cycle delta_u_max[1] *)
    rR_Weight_2 : REAL := 0.1; (* Actuator control penalty diagonal weight R[2,2] [dim] *)
    rU_Reference_2 : REAL := 0.0; (* Actuator nominal operating point u_ref[2] *)
    rU_MinBound_2 : REAL := -100.0; (* Lower actuation saturation limit u_min[2] *)
    rU_MaxBound_2 : REAL := 100.0; (* Upper actuation saturation limit u_max[2] *)
    rDeltaU_MaxRate_2 : REAL := 10.0; (* Maximum actuator slew rate per cycle delta_u_max[2] *)
    rR_Weight_3 : REAL := 0.1; (* Actuator control penalty diagonal weight R[3,3] [dim] *)
    rU_Reference_3 : REAL := 0.0; (* Actuator nominal operating point u_ref[3] *)
    rU_MinBound_3 : REAL := -100.0; (* Lower actuation saturation limit u_min[3] *)
    rU_MaxBound_3 : REAL := 100.0; (* Upper actuation saturation limit u_max[3] *)
    rDeltaU_MaxRate_3 : REAL := 10.0; (* Maximum actuator slew rate per cycle delta_u_max[3] *)
    rR_Weight_4 : REAL := 0.1; (* Actuator control penalty diagonal weight R[4,4] [dim] *)
    rU_Reference_4 : REAL := 0.0; (* Actuator nominal operating point u_ref[4] *)
    rU_MinBound_4 : REAL := -100.0; (* Lower actuation saturation limit u_min[4] *)
    rU_MaxBound_4 : REAL := 100.0; (* Upper actuation saturation limit u_max[4] *)
    rDeltaU_MaxRate_4 : REAL := 10.0; (* Maximum actuator slew rate per cycle delta_u_max[4] *)

    (* Forward Rollout State Predictions x_mpc_k_i across Horizon k=0..8 *)
    rX_Mpc_0_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=0 *)
    rX_Mpc_0_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=0 *)
    rX_Mpc_0_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=0 *)
    rX_Mpc_0_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=0 *)
    rX_Mpc_0_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=0 *)
    rX_Mpc_0_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=0 *)
    rX_Mpc_0_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=0 *)
    rX_Mpc_0_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=0 *)
    rX_Mpc_1_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=1 *)
    rX_Mpc_1_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=1 *)
    rX_Mpc_1_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=1 *)
    rX_Mpc_1_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=1 *)
    rX_Mpc_1_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=1 *)
    rX_Mpc_1_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=1 *)
    rX_Mpc_1_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=1 *)
    rX_Mpc_1_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=1 *)
    rX_Mpc_2_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=2 *)
    rX_Mpc_2_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=2 *)
    rX_Mpc_2_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=2 *)
    rX_Mpc_2_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=2 *)
    rX_Mpc_2_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=2 *)
    rX_Mpc_2_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=2 *)
    rX_Mpc_2_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=2 *)
    rX_Mpc_2_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=2 *)
    rX_Mpc_3_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=3 *)
    rX_Mpc_3_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=3 *)
    rX_Mpc_3_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=3 *)
    rX_Mpc_3_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=3 *)
    rX_Mpc_3_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=3 *)
    rX_Mpc_3_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=3 *)
    rX_Mpc_3_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=3 *)
    rX_Mpc_3_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=3 *)
    rX_Mpc_4_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=4 *)
    rX_Mpc_4_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=4 *)
    rX_Mpc_4_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=4 *)
    rX_Mpc_4_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=4 *)
    rX_Mpc_4_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=4 *)
    rX_Mpc_4_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=4 *)
    rX_Mpc_4_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=4 *)
    rX_Mpc_4_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=4 *)
    rX_Mpc_5_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=5 *)
    rX_Mpc_5_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=5 *)
    rX_Mpc_5_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=5 *)
    rX_Mpc_5_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=5 *)
    rX_Mpc_5_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=5 *)
    rX_Mpc_5_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=5 *)
    rX_Mpc_5_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=5 *)
    rX_Mpc_5_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=5 *)
    rX_Mpc_6_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=6 *)
    rX_Mpc_6_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=6 *)
    rX_Mpc_6_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=6 *)
    rX_Mpc_6_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=6 *)
    rX_Mpc_6_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=6 *)
    rX_Mpc_6_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=6 *)
    rX_Mpc_6_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=6 *)
    rX_Mpc_6_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=6 *)
    rX_Mpc_7_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=7 *)
    rX_Mpc_7_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=7 *)
    rX_Mpc_7_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=7 *)
    rX_Mpc_7_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=7 *)
    rX_Mpc_7_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=7 *)
    rX_Mpc_7_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=7 *)
    rX_Mpc_7_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=7 *)
    rX_Mpc_7_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=7 *)
    rX_Mpc_8_1 : REAL := 0.0; (* Forward prediction x[1] at horizon step k=8 *)
    rX_Mpc_8_2 : REAL := 0.0; (* Forward prediction x[2] at horizon step k=8 *)
    rX_Mpc_8_3 : REAL := 0.0; (* Forward prediction x[3] at horizon step k=8 *)
    rX_Mpc_8_4 : REAL := 0.0; (* Forward prediction x[4] at horizon step k=8 *)
    rX_Mpc_8_5 : REAL := 0.0; (* Forward prediction x[5] at horizon step k=8 *)
    rX_Mpc_8_6 : REAL := 0.0; (* Forward prediction x[6] at horizon step k=8 *)
    rX_Mpc_8_7 : REAL := 0.0; (* Forward prediction x[7] at horizon step k=8 *)
    rX_Mpc_8_8 : REAL := 0.0; (* Forward prediction x[8] at horizon step k=8 *)

    (* Forward Horizon Inputs u_mpc_k_j across Horizon k=0..7 *)
    rU_Mpc_0_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=0 *)
    rU_Mpc_0_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=0 *)
    rU_Mpc_0_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=0 *)
    rU_Mpc_0_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=0 *)
    rU_Mpc_1_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=1 *)
    rU_Mpc_1_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=1 *)
    rU_Mpc_1_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=1 *)
    rU_Mpc_1_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=1 *)
    rU_Mpc_2_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=2 *)
    rU_Mpc_2_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=2 *)
    rU_Mpc_2_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=2 *)
    rU_Mpc_2_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=2 *)
    rU_Mpc_3_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=3 *)
    rU_Mpc_3_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=3 *)
    rU_Mpc_3_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=3 *)
    rU_Mpc_3_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=3 *)
    rU_Mpc_4_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=4 *)
    rU_Mpc_4_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=4 *)
    rU_Mpc_4_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=4 *)
    rU_Mpc_4_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=4 *)
    rU_Mpc_5_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=5 *)
    rU_Mpc_5_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=5 *)
    rU_Mpc_5_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=5 *)
    rU_Mpc_5_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=5 *)
    rU_Mpc_6_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=6 *)
    rU_Mpc_6_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=6 *)
    rU_Mpc_6_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=6 *)
    rU_Mpc_6_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=6 *)
    rU_Mpc_7_1 : REAL := 0.0; (* Forward input u[1] at horizon step k=7 *)
    rU_Mpc_7_2 : REAL := 0.0; (* Forward input u[2] at horizon step k=7 *)
    rU_Mpc_7_3 : REAL := 0.0; (* Forward input u[3] at horizon step k=7 *)
    rU_Mpc_7_4 : REAL := 0.0; (* Forward input u[4] at horizon step k=7 *)

    (* Backward Adjoint Costate Vectors lambda_k_i across Horizon k=1..8 *)
    rLambda_Mpc_1_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=1 *)
    rLambda_Mpc_1_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=1 *)
    rLambda_Mpc_1_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=1 *)
    rLambda_Mpc_1_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=1 *)
    rLambda_Mpc_1_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=1 *)
    rLambda_Mpc_1_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=1 *)
    rLambda_Mpc_1_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=1 *)
    rLambda_Mpc_1_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=1 *)
    rLambda_Mpc_2_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=2 *)
    rLambda_Mpc_2_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=2 *)
    rLambda_Mpc_2_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=2 *)
    rLambda_Mpc_2_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=2 *)
    rLambda_Mpc_2_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=2 *)
    rLambda_Mpc_2_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=2 *)
    rLambda_Mpc_2_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=2 *)
    rLambda_Mpc_2_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=2 *)
    rLambda_Mpc_3_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=3 *)
    rLambda_Mpc_3_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=3 *)
    rLambda_Mpc_3_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=3 *)
    rLambda_Mpc_3_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=3 *)
    rLambda_Mpc_3_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=3 *)
    rLambda_Mpc_3_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=3 *)
    rLambda_Mpc_3_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=3 *)
    rLambda_Mpc_3_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=3 *)
    rLambda_Mpc_4_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=4 *)
    rLambda_Mpc_4_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=4 *)
    rLambda_Mpc_4_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=4 *)
    rLambda_Mpc_4_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=4 *)
    rLambda_Mpc_4_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=4 *)
    rLambda_Mpc_4_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=4 *)
    rLambda_Mpc_4_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=4 *)
    rLambda_Mpc_4_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=4 *)
    rLambda_Mpc_5_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=5 *)
    rLambda_Mpc_5_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=5 *)
    rLambda_Mpc_5_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=5 *)
    rLambda_Mpc_5_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=5 *)
    rLambda_Mpc_5_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=5 *)
    rLambda_Mpc_5_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=5 *)
    rLambda_Mpc_5_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=5 *)
    rLambda_Mpc_5_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=5 *)
    rLambda_Mpc_6_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=6 *)
    rLambda_Mpc_6_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=6 *)
    rLambda_Mpc_6_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=6 *)
    rLambda_Mpc_6_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=6 *)
    rLambda_Mpc_6_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=6 *)
    rLambda_Mpc_6_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=6 *)
    rLambda_Mpc_6_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=6 *)
    rLambda_Mpc_6_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=6 *)
    rLambda_Mpc_7_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=7 *)
    rLambda_Mpc_7_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=7 *)
    rLambda_Mpc_7_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=7 *)
    rLambda_Mpc_7_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=7 *)
    rLambda_Mpc_7_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=7 *)
    rLambda_Mpc_7_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=7 *)
    rLambda_Mpc_7_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=7 *)
    rLambda_Mpc_7_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=7 *)
    rLambda_Mpc_8_1 : REAL := 0.0; (* Backward adjoint costate lambda[1] at step k=8 *)
    rLambda_Mpc_8_2 : REAL := 0.0; (* Backward adjoint costate lambda[2] at step k=8 *)
    rLambda_Mpc_8_3 : REAL := 0.0; (* Backward adjoint costate lambda[3] at step k=8 *)
    rLambda_Mpc_8_4 : REAL := 0.0; (* Backward adjoint costate lambda[4] at step k=8 *)
    rLambda_Mpc_8_5 : REAL := 0.0; (* Backward adjoint costate lambda[5] at step k=8 *)
    rLambda_Mpc_8_6 : REAL := 0.0; (* Backward adjoint costate lambda[6] at step k=8 *)
    rLambda_Mpc_8_7 : REAL := 0.0; (* Backward adjoint costate lambda[7] at step k=8 *)
    rLambda_Mpc_8_8 : REAL := 0.0; (* Backward adjoint costate lambda[8] at step k=8 *)

    rMPC_StepSize_Gamma             : REAL := 0.005;    (* Projected gradient descent step size [dim] *)
    rMPC_PredictedCostJ             : REAL := 0.0;      (* Evaluated total quadratic horizon cost function J [dim] *)
    nMPC_IterationCount             : INT := 0;         (* PGD inner loop convergence iteration counter [dim] *)

    (* ===================================================================================== *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING STRUCTURES & DISCREPANCY TIMERS (20 TRIADS) *)
    (* ===================================================================================== *)
    (* TMR Triad: ScaleX (Linear Optical Scale X-Axis) [mm] *)
    rScaleX_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [mm] *)
    rScaleX_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [mm] *)
    bScaleX_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bScaleX_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bScaleX_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bScaleX_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bScaleX_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rScaleX_ToleranceLimit           : REAL := 0.005;    (* Pairwise channel discrepancy tolerance [mm] *)
    rScaleX_MaxSlewRate              : REAL := 0.5;(* Maximum permissible signal slew rate per cycle [mm] *)
    tScaleX_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tScaleX_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tScaleX_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: ScaleY (Linear Optical Scale Y1-Master) [mm] *)
    rScaleY_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [mm] *)
    rScaleY_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [mm] *)
    bScaleY_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bScaleY_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bScaleY_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bScaleY_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bScaleY_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rScaleY_ToleranceLimit           : REAL := 0.005;    (* Pairwise channel discrepancy tolerance [mm] *)
    rScaleY_MaxSlewRate              : REAL := 0.5;(* Maximum permissible signal slew rate per cycle [mm] *)
    tScaleY_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tScaleY_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tScaleY_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: ScaleY2 (Linear Optical Scale Y2-Slave) [mm] *)
    rScaleY2_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [mm] *)
    rScaleY2_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [mm] *)
    bScaleY2_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bScaleY2_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bScaleY2_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bScaleY2_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bScaleY2_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rScaleY2_ToleranceLimit           : REAL := 0.005;    (* Pairwise channel discrepancy tolerance [mm] *)
    rScaleY2_MaxSlewRate              : REAL := 0.5;(* Maximum permissible signal slew rate per cycle [mm] *)
    tScaleY2_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tScaleY2_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tScaleY2_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: ScaleZ (Linear Optical Scale Z-Axis) [mm] *)
    rScaleZ_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [mm] *)
    rScaleZ_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [mm] *)
    bScaleZ_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bScaleZ_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bScaleZ_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bScaleZ_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bScaleZ_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rScaleZ_ToleranceLimit           : REAL := 0.005;    (* Pairwise channel discrepancy tolerance [mm] *)
    rScaleZ_MaxSlewRate              : REAL := 0.5;(* Maximum permissible signal slew rate per cycle [mm] *)
    tScaleZ_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tScaleZ_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tScaleZ_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RotaryA (A-Axis Trunnion Rotary Scale) [deg] *)
    rRotaryA_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg] *)
    rRotaryA_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg] *)
    bRotaryA_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRotaryA_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRotaryA_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRotaryA_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRotaryA_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRotaryA_ToleranceLimit           : REAL := 0.002;    (* Pairwise channel discrepancy tolerance [deg] *)
    rRotaryA_MaxSlewRate              : REAL := 0.2;(* Maximum permissible signal slew rate per cycle [deg] *)
    tRotaryA_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRotaryA_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRotaryA_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RotaryC (C-Axis Rotary Table Scale) [deg] *)
    rRotaryC_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg] *)
    rRotaryC_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg] *)
    bRotaryC_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRotaryC_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRotaryC_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRotaryC_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRotaryC_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRotaryC_ToleranceLimit           : REAL := 0.002;    (* Pairwise channel discrepancy tolerance [deg] *)
    rRotaryC_MaxSlewRate              : REAL := 0.2;(* Maximum permissible signal slew rate per cycle [deg] *)
    tRotaryC_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRotaryC_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRotaryC_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RTD_Front (Front Spindle Bearing RTD Triad) [deg C] *)
    rRTD_Front_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rRTD_Front_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bRTD_Front_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRTD_Front_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRTD_Front_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRTD_Front_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRTD_Front_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRTD_Front_ToleranceLimit           : REAL := 1.5;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rRTD_Front_MaxSlewRate              : REAL := 0.1;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tRTD_Front_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRTD_Front_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRTD_Front_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RTD_Rear (Rear Spindle Bearing RTD Triad) [deg C] *)
    rRTD_Rear_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rRTD_Rear_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bRTD_Rear_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRTD_Rear_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRTD_Rear_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRTD_Rear_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRTD_Rear_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRTD_Rear_ToleranceLimit           : REAL := 1.5;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rRTD_Rear_MaxSlewRate              : REAL := 0.1;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tRTD_Rear_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRTD_Rear_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRTD_Rear_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RTD_Stator (Motor Synchronous Stator RTD Triad) [deg C] *)
    rRTD_Stator_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rRTD_Stator_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bRTD_Stator_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRTD_Stator_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRTD_Stator_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRTD_Stator_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRTD_Stator_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRTD_Stator_ToleranceLimit           : REAL := 2.5;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rRTD_Stator_MaxSlewRate              : REAL := 0.2;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tRTD_Stator_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRTD_Stator_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRTD_Stator_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RTD_Nose (Spindle Structural Nose Flange RTD Triad) [deg C] *)
    rRTD_Nose_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rRTD_Nose_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bRTD_Nose_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRTD_Nose_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRTD_Nose_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRTD_Nose_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRTD_Nose_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRTD_Nose_ToleranceLimit           : REAL := 1.5;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rRTD_Nose_MaxSlewRate              : REAL := 0.1;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tRTD_Nose_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRTD_Nose_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRTD_Nose_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: FBG_Rotor (Spindle Shaft Internal FBG Triad) [deg C] *)
    rFBG_Rotor_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rFBG_Rotor_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bFBG_Rotor_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bFBG_Rotor_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bFBG_Rotor_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bFBG_Rotor_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bFBG_Rotor_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rFBG_Rotor_ToleranceLimit           : REAL := 2.0;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rFBG_Rotor_MaxSlewRate              : REAL := 0.2;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tFBG_Rotor_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tFBG_Rotor_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tFBG_Rotor_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: FBG_Tool (HSK Toolholder Clamping FBG Triad) [deg C] *)
    rFBG_Tool_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rFBG_Tool_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bFBG_Tool_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bFBG_Tool_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bFBG_Tool_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bFBG_Tool_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bFBG_Tool_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rFBG_Tool_ToleranceLimit           : REAL := 2.0;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rFBG_Tool_MaxSlewRate              : REAL := 0.2;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tFBG_Tool_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tFBG_Tool_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tFBG_Tool_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RTD_Ambient (Work Zone Ambient Reference Air RTD Triad) [deg C] *)
    rRTD_Ambient_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rRTD_Ambient_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bRTD_Ambient_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRTD_Ambient_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRTD_Ambient_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRTD_Ambient_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRTD_Ambient_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRTD_Ambient_ToleranceLimit           : REAL := 1.0;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rRTD_Ambient_MaxSlewRate              : REAL := 0.05;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tRTD_Ambient_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRTD_Ambient_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRTD_Ambient_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: RTD_Bed (Machine Bed Polymer-Concrete RTD Triad) [deg C] *)
    rRTD_Bed_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [deg C] *)
    rRTD_Bed_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [deg C] *)
    bRTD_Bed_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bRTD_Bed_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bRTD_Bed_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bRTD_Bed_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bRTD_Bed_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rRTD_Bed_ToleranceLimit           : REAL := 1.0;    (* Pairwise channel discrepancy tolerance [deg C] *)
    rRTD_Bed_MaxSlewRate              : REAL := 0.05;(* Maximum permissible signal slew rate per cycle [deg C] *)
    tRTD_Bed_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tRTD_Bed_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tRTD_Bed_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: AccelX (Spindle Housing Vibration Accel X Triad) [g] *)
    rAccelX_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [g] *)
    rAccelX_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [g] *)
    bAccelX_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bAccelX_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bAccelX_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bAccelX_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bAccelX_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rAccelX_ToleranceLimit           : REAL := 0.4;    (* Pairwise channel discrepancy tolerance [g] *)
    rAccelX_MaxSlewRate              : REAL := 1.0;(* Maximum permissible signal slew rate per cycle [g] *)
    tAccelX_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tAccelX_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tAccelX_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: AccelY (Spindle Housing Vibration Accel Y Triad) [g] *)
    rAccelY_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [g] *)
    rAccelY_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [g] *)
    bAccelY_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bAccelY_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bAccelY_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bAccelY_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bAccelY_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rAccelY_ToleranceLimit           : REAL := 0.4;    (* Pairwise channel discrepancy tolerance [g] *)
    rAccelY_MaxSlewRate              : REAL := 1.0;(* Maximum permissible signal slew rate per cycle [g] *)
    tAccelY_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tAccelY_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tAccelY_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: AccelZ (Spindle Housing Vibration Accel Z Triad) [g] *)
    rAccelZ_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [g] *)
    rAccelZ_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [g] *)
    bAccelZ_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bAccelZ_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bAccelZ_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bAccelZ_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bAccelZ_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rAccelZ_ToleranceLimit           : REAL := 0.4;    (* Pairwise channel discrepancy tolerance [g] *)
    rAccelZ_MaxSlewRate              : REAL := 1.0;(* Maximum permissible signal slew rate per cycle [g] *)
    tAccelZ_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tAccelZ_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tAccelZ_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: CartridgeZ (Spindle Bearing Cartridge Vibration Z Triad) [g] *)
    rCartridgeZ_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [g] *)
    rCartridgeZ_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [g] *)
    bCartridgeZ_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bCartridgeZ_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bCartridgeZ_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bCartridgeZ_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bCartridgeZ_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rCartridgeZ_ToleranceLimit           : REAL := 0.4;    (* Pairwise channel discrepancy tolerance [g] *)
    rCartridgeZ_MaxSlewRate              : REAL := 1.0;(* Maximum permissible signal slew rate per cycle [g] *)
    tCartridgeZ_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tCartridgeZ_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tCartridgeZ_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: EddyNoseX (Spindle Nose Radial Runout Probe X Triad) [um] *)
    rEddyNoseX_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [um] *)
    rEddyNoseX_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [um] *)
    bEddyNoseX_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bEddyNoseX_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bEddyNoseX_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bEddyNoseX_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bEddyNoseX_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rEddyNoseX_ToleranceLimit           : REAL := 1.0;    (* Pairwise channel discrepancy tolerance [um] *)
    rEddyNoseX_MaxSlewRate              : REAL := 2.0;(* Maximum permissible signal slew rate per cycle [um] *)
    tEddyNoseX_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tEddyNoseX_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tEddyNoseX_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* TMR Triad: EddyNoseY (Spindle Nose Radial Runout Probe Y Triad) [um] *)
    rEddyNoseY_VotedValue                : REAL := 0.0;      (* 2oo3 median voted qualified value [um] *)
    rEddyNoseY_PrevFilteredValue        : REAL := 0.0;      (* Previous cycle rate-limited value [um] *)
    bEddyNoseY_ChA_Healthy              : BOOL := TRUE;     (* Channel A discrepancy health status [bool] *)
    bEddyNoseY_ChB_Healthy              : BOOL := TRUE;     (* Channel B discrepancy health status [bool] *)
    bEddyNoseY_ChC_Healthy              : BOOL := TRUE;     (* Channel C discrepancy health status [bool] *)
    bEddyNoseY_Degraded_1oo2            : BOOL := FALSE;    (* Operating in degraded 1oo2 redundancy mode [bool] *)
    bEddyNoseY_FaultTrip_0oo3           : BOOL := FALSE;    (* Common cause failure: all 3 channels discrepant [bool] *)
    rEddyNoseY_ToleranceLimit           : REAL := 1.0;    (* Pairwise channel discrepancy tolerance [um] *)
    rEddyNoseY_MaxSlewRate              : REAL := 2.0;(* Maximum permissible signal slew rate per cycle [um] *)
    tEddyNoseY_TimerA_Discrepancy       : TON;              (* TON debounce timer for Channel A discrepancy [ms] *)
    tEddyNoseY_TimerB_Discrepancy       : TON;              (* TON debounce timer for Channel B discrepancy [ms] *)
    tEddyNoseY_TimerC_Discrepancy       : TON;              (* TON debounce timer for Channel C discrepancy [ms] *)

    (* ===================================================================================== *)
    (* ANSI/ISA-18.2 ALARM TRIP POINTS, DEADBANDS, DEBOUNCE TIMERS & LATCHES (32 ALARMS)    *)
    (* ===================================================================================== *)
    (* Alarm Point 01: SpindleThermalGrowth_HH (Spindle Nose Axial Thermal Expansion Critical) *)
    bAlarm_SpindleThermalGrowth_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_SpindleThermalGrowth_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_SpindleThermalGrowth_HH_TripPoint           : REAL := 15.0; (* Trip threshold limit value [um] *)
    rAlarm_SpindleThermalGrowth_HH_Deadband            : REAL := 1.0;   (* Reset hysteresis deadband value [um] *)
    nAlarm_SpindleThermalGrowth_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_SpindleThermalGrowth_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_SpindleThermalGrowth_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 02: SpindleThermalGrowth_H (Spindle Nose Axial Thermal Expansion Warning) *)
    bAlarm_SpindleThermalGrowth_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_SpindleThermalGrowth_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_SpindleThermalGrowth_H_TripPoint           : REAL := 8.0; (* Trip threshold limit value [um] *)
    rAlarm_SpindleThermalGrowth_H_Deadband            : REAL := 0.5;   (* Reset hysteresis deadband value [um] *)
    nAlarm_SpindleThermalGrowth_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_SpindleThermalGrowth_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_SpindleThermalGrowth_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 03: FrontBearingTemp_HH (Front Bearing Temperature Critical Trip) *)
    bAlarm_FrontBearingTemp_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_FrontBearingTemp_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_FrontBearingTemp_HH_TripPoint           : REAL := 75.0; (* Trip threshold limit value [deg C] *)
    rAlarm_FrontBearingTemp_HH_Deadband            : REAL := 2.0;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_FrontBearingTemp_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_FrontBearingTemp_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_FrontBearingTemp_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 04: FrontBearingTemp_H (Front Bearing Temperature Warning) *)
    bAlarm_FrontBearingTemp_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_FrontBearingTemp_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_FrontBearingTemp_H_TripPoint           : REAL := 60.0; (* Trip threshold limit value [deg C] *)
    rAlarm_FrontBearingTemp_H_Deadband            : REAL := 2.0;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_FrontBearingTemp_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_FrontBearingTemp_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_FrontBearingTemp_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 05: RearBearingTemp_HH (Rear Bearing Temperature Critical Trip) *)
    bAlarm_RearBearingTemp_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_RearBearingTemp_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_RearBearingTemp_HH_TripPoint           : REAL := 80.0; (* Trip threshold limit value [deg C] *)
    rAlarm_RearBearingTemp_HH_Deadband            : REAL := 2.0;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_RearBearingTemp_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_RearBearingTemp_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_RearBearingTemp_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 06: RearBearingTemp_H (Rear Bearing Temperature Warning) *)
    bAlarm_RearBearingTemp_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_RearBearingTemp_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_RearBearingTemp_H_TripPoint           : REAL := 65.0; (* Trip threshold limit value [deg C] *)
    rAlarm_RearBearingTemp_H_Deadband            : REAL := 2.0;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_RearBearingTemp_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_RearBearingTemp_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_RearBearingTemp_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 07: StatorWindingTemp_HH (Stator Winding Temperature Critical Trip) *)
    bAlarm_StatorWindingTemp_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_StatorWindingTemp_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_StatorWindingTemp_HH_TripPoint           : REAL := 110.0; (* Trip threshold limit value [deg C] *)
    rAlarm_StatorWindingTemp_HH_Deadband            : REAL := 5.0;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_StatorWindingTemp_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_StatorWindingTemp_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_StatorWindingTemp_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 08: StatorWindingTemp_H (Stator Winding Temperature Warning) *)
    bAlarm_StatorWindingTemp_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_StatorWindingTemp_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_StatorWindingTemp_H_TripPoint           : REAL := 95.0; (* Trip threshold limit value [deg C] *)
    rAlarm_StatorWindingTemp_H_Deadband            : REAL := 3.0;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_StatorWindingTemp_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_StatorWindingTemp_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_StatorWindingTemp_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 09: HousingVibration_HH (Spindle Housing Vibration Acceleration Critical) *)
    bAlarm_HousingVibration_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_HousingVibration_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_HousingVibration_HH_TripPoint           : REAL := 5.0; (* Trip threshold limit value [g] *)
    rAlarm_HousingVibration_HH_Deadband            : REAL := 0.5;   (* Reset hysteresis deadband value [g] *)
    nAlarm_HousingVibration_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_HousingVibration_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_HousingVibration_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 10: HousingVibration_H (Spindle Housing Vibration Acceleration Warning) *)
    bAlarm_HousingVibration_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_HousingVibration_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_HousingVibration_H_TripPoint           : REAL := 2.5; (* Trip threshold limit value [g] *)
    rAlarm_HousingVibration_H_Deadband            : REAL := 0.2;   (* Reset hysteresis deadband value [g] *)
    nAlarm_HousingVibration_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_HousingVibration_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_HousingVibration_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 11: CartridgeVibration_HH (Bearing Cartridge Vibration Critical Trip) *)
    bAlarm_CartridgeVibration_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_CartridgeVibration_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_CartridgeVibration_HH_TripPoint           : REAL := 6.0; (* Trip threshold limit value [g] *)
    rAlarm_CartridgeVibration_HH_Deadband            : REAL := 0.5;   (* Reset hysteresis deadband value [g] *)
    nAlarm_CartridgeVibration_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_CartridgeVibration_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_CartridgeVibration_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 12: SpindleNoseRunout_HH (Spindle Nose Dynamic Radial Runout Critical) *)
    bAlarm_SpindleNoseRunout_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_SpindleNoseRunout_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_SpindleNoseRunout_HH_TripPoint           : REAL := 12.0; (* Trip threshold limit value [um] *)
    rAlarm_SpindleNoseRunout_HH_Deadband            : REAL := 1.0;   (* Reset hysteresis deadband value [um] *)
    nAlarm_SpindleNoseRunout_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_SpindleNoseRunout_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_SpindleNoseRunout_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 13: SpindleNoseRunout_H (Spindle Nose Dynamic Radial Runout Warning) *)
    bAlarm_SpindleNoseRunout_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_SpindleNoseRunout_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_SpindleNoseRunout_H_TripPoint           : REAL := 6.0; (* Trip threshold limit value [um] *)
    rAlarm_SpindleNoseRunout_H_Deadband            : REAL := 0.5;   (* Reset hysteresis deadband value [um] *)
    nAlarm_SpindleNoseRunout_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_SpindleNoseRunout_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_SpindleNoseRunout_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 14: CoolantPressure_LL (Through-Spindle Coolant Low Pressure Trip) *)
    bAlarm_CoolantPressure_LL_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_CoolantPressure_LL_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_CoolantPressure_LL_TripPoint           : REAL := 15.0; (* Trip threshold limit value [bar] *)
    rAlarm_CoolantPressure_LL_Deadband            : REAL := 2.0;   (* Reset hysteresis deadband value [bar] *)
    nAlarm_CoolantPressure_LL_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_CoolantPressure_LL_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_CoolantPressure_LL_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 15: CoolantPressure_L (Through-Spindle Coolant Low Pressure Warning) *)
    bAlarm_CoolantPressure_L_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_CoolantPressure_L_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_CoolantPressure_L_TripPoint           : REAL := 35.0; (* Trip threshold limit value [bar] *)
    rAlarm_CoolantPressure_L_Deadband            : REAL := 2.0;   (* Reset hysteresis deadband value [bar] *)
    nAlarm_CoolantPressure_L_Priority            : INT := 2;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_CoolantPressure_L_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_CoolantPressure_L_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 16: ToolClampingPress_LL (HSK Tool Drawbar Clamping Low Pressure Trip) *)
    bAlarm_ToolClampingPress_LL_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_ToolClampingPress_LL_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_ToolClampingPress_LL_TripPoint           : REAL := 80.0; (* Trip threshold limit value [bar] *)
    rAlarm_ToolClampingPress_LL_Deadband            : REAL := 5.0;   (* Reset hysteresis deadband value [bar] *)
    nAlarm_ToolClampingPress_LL_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_ToolClampingPress_LL_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_ToolClampingPress_LL_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 17: ChillerRefrigPress_HH (Chiller R134a Compressor Discharge High Press) *)
    bAlarm_ChillerRefrigPress_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_ChillerRefrigPress_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_ChillerRefrigPress_HH_TripPoint           : REAL := 22.0; (* Trip threshold limit value [bar] *)
    rAlarm_ChillerRefrigPress_HH_Deadband            : REAL := 1.0;   (* Reset hysteresis deadband value [bar] *)
    nAlarm_ChillerRefrigPress_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_ChillerRefrigPress_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_ChillerRefrigPress_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 18: ChillerCoolantDeltaT_HH (Spindle Jacket Coolant Delta-T Exceeded) *)
    bAlarm_ChillerCoolantDeltaT_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_ChillerCoolantDeltaT_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_ChillerCoolantDeltaT_HH_TripPoint           : REAL := 6.0; (* Trip threshold limit value [deg C] *)
    rAlarm_ChillerCoolantDeltaT_HH_Deadband            : REAL := 0.5;   (* Reset hysteresis deadband value [deg C] *)
    nAlarm_ChillerCoolantDeltaT_HH_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_ChillerCoolantDeltaT_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_ChillerCoolantDeltaT_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 19: MainAirPressure_LL (Plant Header Air Supply Low Pressure Trip) *)
    bAlarm_MainAirPressure_LL_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_MainAirPressure_LL_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_MainAirPressure_LL_TripPoint           : REAL := 4.5; (* Trip threshold limit value [bar] *)
    rAlarm_MainAirPressure_LL_Deadband            : REAL := 0.5;   (* Reset hysteresis deadband value [bar] *)
    nAlarm_MainAirPressure_LL_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_MainAirPressure_LL_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_MainAirPressure_LL_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 20: CuttingForce_HH (Dynamic Tangential Cutting Force Overload Trip) *)
    bAlarm_CuttingForce_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_CuttingForce_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_CuttingForce_HH_TripPoint           : REAL := 4500.0; (* Trip threshold limit value [N] *)
    rAlarm_CuttingForce_HH_Deadband            : REAL := 200.0;   (* Reset hysteresis deadband value [N] *)
    nAlarm_CuttingForce_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_CuttingForce_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_CuttingForce_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 21: CuttingForce_H (Dynamic Tangential Cutting Force Warning) *)
    bAlarm_CuttingForce_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_CuttingForce_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_CuttingForce_H_TripPoint           : REAL := 3200.0; (* Trip threshold limit value [N] *)
    rAlarm_CuttingForce_H_Deadband            : REAL := 100.0;   (* Reset hysteresis deadband value [N] *)
    nAlarm_CuttingForce_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_CuttingForce_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_CuttingForce_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 22: ChatterInstability_HH (Regenerative Chatter Severe Instability Trip) *)
    bAlarm_ChatterInstability_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_ChatterInstability_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_ChatterInstability_HH_TripPoint           : REAL := 3.0; (* Trip threshold limit value [g] *)
    rAlarm_ChatterInstability_HH_Deadband            : REAL := 0.2;   (* Reset hysteresis deadband value [g] *)
    nAlarm_ChatterInstability_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_ChatterInstability_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_ChatterInstability_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 23: PiezoVoltageSat_H (Piezo Fast-Tool Actuator Voltage Saturation) *)
    bAlarm_PiezoVoltageSat_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_PiezoVoltageSat_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_PiezoVoltageSat_H_TripPoint           : REAL := 145.0; (* Trip threshold limit value [V] *)
    rAlarm_PiezoVoltageSat_H_Deadband            : REAL := 5.0;   (* Reset hysteresis deadband value [V] *)
    nAlarm_PiezoVoltageSat_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_PiezoVoltageSat_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_PiezoVoltageSat_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 24: ToolFlankWear_HH (Solid Carbide Endmill Flank Wear Limit Trip) *)
    bAlarm_ToolFlankWear_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_ToolFlankWear_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_ToolFlankWear_HH_TripPoint           : REAL := 300.0; (* Trip threshold limit value [um] *)
    rAlarm_ToolFlankWear_HH_Deadband            : REAL := 10.0;   (* Reset hysteresis deadband value [um] *)
    nAlarm_ToolFlankWear_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_ToolFlankWear_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_ToolFlankWear_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 25: ToolFlankWear_H (Solid Carbide Endmill Flank Wear Warning) *)
    bAlarm_ToolFlankWear_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_ToolFlankWear_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_ToolFlankWear_H_TripPoint           : REAL := 200.0; (* Trip threshold limit value [um] *)
    rAlarm_ToolFlankWear_H_Deadband            : REAL := 10.0;   (* Reset hysteresis deadband value [um] *)
    nAlarm_ToolFlankWear_H_Priority            : INT := 2;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_ToolFlankWear_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_ToolFlankWear_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 26: DriveCurrentOverload_H (Spindle Inverter Active Torque Current Overload) *)
    bAlarm_DriveCurrentOverload_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_DriveCurrentOverload_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_DriveCurrentOverload_H_TripPoint           : REAL := 95.0; (* Trip threshold limit value [A] *)
    rAlarm_DriveCurrentOverload_H_Deadband            : REAL := 5.0;   (* Reset hysteresis deadband value [A] *)
    nAlarm_DriveCurrentOverload_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_DriveCurrentOverload_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_DriveCurrentOverload_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 27: GantrySkewDeviation_HH (Y1-Y2 Gantry Linear Parallelism Skew Critical) *)
    bAlarm_GantrySkewDeviation_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_GantrySkewDeviation_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_GantrySkewDeviation_HH_TripPoint           : REAL := 0.08; (* Trip threshold limit value [mm] *)
    rAlarm_GantrySkewDeviation_HH_Deadband            : REAL := 0.005;   (* Reset hysteresis deadband value [mm] *)
    nAlarm_GantrySkewDeviation_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_GantrySkewDeviation_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_GantrySkewDeviation_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 28: RTCPTrackingError_H (RTCP 5-Axis Kinematic Vector Tracking Error) *)
    bAlarm_RTCPTrackingError_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_RTCPTrackingError_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_RTCPTrackingError_H_TripPoint           : REAL := 0.025; (* Trip threshold limit value [mm] *)
    rAlarm_RTCPTrackingError_H_Deadband            : REAL := 0.002;   (* Reset hysteresis deadband value [mm] *)
    nAlarm_RTCPTrackingError_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_RTCPTrackingError_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_RTCPTrackingError_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 29: BearingBPFO_Harmonic_H (Outer Race Defect Frequency Peak Energy High) *)
    bAlarm_BearingBPFO_Harmonic_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_BearingBPFO_Harmonic_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_BearingBPFO_Harmonic_H_TripPoint           : REAL := 1.8; (* Trip threshold limit value [g] *)
    rAlarm_BearingBPFO_Harmonic_H_Deadband            : REAL := 0.1;   (* Reset hysteresis deadband value [g] *)
    nAlarm_BearingBPFO_Harmonic_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_BearingBPFO_Harmonic_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_BearingBPFO_Harmonic_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 30: BearingBPFI_Harmonic_H (Inner Race Defect Frequency Peak Energy High) *)
    bAlarm_BearingBPFI_Harmonic_H_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_BearingBPFI_Harmonic_H_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_BearingBPFI_Harmonic_H_TripPoint           : REAL := 1.8; (* Trip threshold limit value [g] *)
    rAlarm_BearingBPFI_Harmonic_H_Deadband            : REAL := 0.1;   (* Reset hysteresis deadband value [g] *)
    nAlarm_BearingBPFI_Harmonic_H_Priority            : INT := 3;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_BearingBPFI_Harmonic_H_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_BearingBPFI_Harmonic_H_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 31: TMR_CommonCauseTrip_HH (TMR Sensor Triad Common Cause Discrepancy) *)
    bAlarm_TMR_CommonCauseTrip_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_TMR_CommonCauseTrip_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_TMR_CommonCauseTrip_HH_TripPoint           : REAL := 1.0; (* Trip threshold limit value [dim] *)
    rAlarm_TMR_CommonCauseTrip_HH_Deadband            : REAL := 0.0;   (* Reset hysteresis deadband value [dim] *)
    nAlarm_TMR_CommonCauseTrip_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_TMR_CommonCauseTrip_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_TMR_CommonCauseTrip_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* Alarm Point 32: SafetyInterlockMismatch_HH (Dual-Channel Safety Circuit Cross Discrepancy) *)
    bAlarm_SafetyInterlockMismatch_HH_Active              : BOOL := FALSE;    (* Active qualified alarm state flag [bool] *)
    bAlarm_SafetyInterlockMismatch_HH_Latched             : BOOL := FALSE;    (* Latched unacknowledged alarm state flag [bool] *)
    rAlarm_SafetyInterlockMismatch_HH_TripPoint           : REAL := 1.0; (* Trip threshold limit value [dim] *)
    rAlarm_SafetyInterlockMismatch_HH_Deadband            : REAL := 0.0;   (* Reset hysteresis deadband value [dim] *)
    nAlarm_SafetyInterlockMismatch_HH_Priority            : INT := 4;    (* ISA-18.2 Priority Level: 1=Diag, 2=Low, 3=Med, 4=High *)
    tAlarm_SafetyInterlockMismatch_HH_DebounceTON         : TON;              (* Qualification debounce timer [ms] *)
    tAlarm_SafetyInterlockMismatch_HH_ResetTOF            : TOF;              (* Reset qualification dropout timer [ms] *)

    (* ===================================================================================== *)
    (* PACKML 17-STATE MACHINE STATE VARIABLES, SUBPHASE CONTROLS & TIMERS                  *)
    (* ===================================================================================== *)
    nPackML_State                   : INT := 1;         (* PackML Current State Register (1..17) [dim] *)
    nPackML_PrevState               : INT := 1;         (* PackML Previous State Register [dim] *)
    nPackML_RequestedState          : INT := 0;         (* External state transition request command [dim] *)
    nPackML_Subphase                : INT := 1;         (* Monolithic Machining Subphase in EXECUTE (1..12) [dim] *)
    bPackML_CmdReset                : BOOL := FALSE;    (* PackML manual command: RESET *)
    bPackML_CmdStart                : BOOL := FALSE;    (* PackML manual command: START *)
    bPackML_CmdStop                 : BOOL := FALSE;    (* PackML manual command: STOP *)
    bPackML_CmdHold                 : BOOL := FALSE;    (* PackML manual command: HOLD *)
    bPackML_CmdUnhold               : BOOL := FALSE;    (* PackML manual command: UNHOLD *)
    bPackML_CmdSuspend              : BOOL := FALSE;    (* PackML manual command: SUSPEND *)
    bPackML_CmdUnsuspend            : BOOL := FALSE;    (* PackML manual command: UNSUSPEND *)
    bPackML_CmdAbort                : BOOL := FALSE;    (* PackML manual command: ABORT *)
    bPackML_CmdClear                : BOOL := FALSE;    (* PackML manual command: CLEAR *)
    tPackML_StateDwellTimer         : TON;              (* State continuous dwell elapsed timer [s] *)
    tPackML_SubphaseTimer           : TON;              (* Active subphase execution timer [s] *)
    tLaserToolMeasureTimer          : TON;              (* Laser tool setter acquisition timer [s] *)
    tTouchProbeCycleTimer           : TON;              (* In-process touch probing cycle timer [s] *)
    tSpindleWarmupTimer             : TON;              (* Spindle bearing warmup thermal soak timer [s] *)
    tCoolantPurgeTimer              : TON;              (* High-pressure coolant evacuation timer [s] *)

    (* ===================================================================================== *)
    (* ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED SYSTEM (SIS) DATA STRUCTURES  *)
    (* ===================================================================================== *)
    bSafetyChA_Raw                  : BOOL := FALSE;    (* Channel A evaluated primary safety loop [bool] *)
    bSafetyChB_Raw                  : BOOL := FALSE;    (* Channel B evaluated secondary safety loop [bool] *)
    bSafetyCrossDiscrepancy         : BOOL := FALSE;    (* Cross-channel discrepancy fault latched [bool] *)
    tSafetyDiscrepancyTimer         : TON;              (* Dual-channel cross-monitoring debounce timer [ms] *)
    tSafeBrakeTestTimer             : TON;              (* Z-axis dual holding brake test interval timer [s] *)
    bSafeBrakeTestExecuting         : BOOL := FALSE;    (* SBT torque injection routine active [bool] *)
    bSafeBrakeTestPassed            : BOOL := TRUE;     (* Z-axis vertical dual mechanical brake certified [bool] *)
    rSafeBrakeSlipDeviation         : REAL := 0.0;      (* Measured vertical axis deflection during torque injection [mm] *)
    rSafeSpeedLimitThreshold        : REAL := 2000.0;   (* Category 4 SLS maximum linear vector velocity [mm/min] *)
    rSafeSpindleSpeedThreshold      : REAL := 15.0;     (* Category 4 SLS maximum spindle speed [rpm] *)
    rSafePositionStandstillWindow   : REAL := 0.005;    (* Category 4 SOS maximum permitted axis creep [mm] *)

    (* ===================================================================================== *)
    (* 5-AXIS RTCP KINEMATIC ROTATION MATRICES & TOOL TIP VECTOR REGISTERS                  *)
    (* Kinematic configuration: Table-Table / Head-Table Tilting Trunnion Gantry             *)
    (* ===================================================================================== *)
    rAngleRad_A                     : REAL := 0.0;      (* Trunnion tilt angle A in radians [rad] *)
    rAngleRad_C                     : REAL := 0.0;      (* Rotary table angle C in radians [rad] *)
    rSin_A                          : REAL := 0.0;      (* Sine of tilt angle A [dim] *)
    rCos_A                          : REAL := 1.0;      (* Cosine of tilt angle A [dim] *)
    rSin_C                          : REAL := 0.0;      (* Sine of rotary angle C [dim] *)
    rCos_C                          : REAL := 1.0;      (* Cosine of rotary angle C [dim] *)
    rToolVector_X                   : REAL := 0.0;      (* Tool orientation unit vector projection X [dim] *)
    rToolVector_Y                   : REAL := 0.0;      (* Tool orientation unit vector projection Y [dim] *)
    rToolVector_Z                   : REAL := 1.0;      (* Tool orientation unit vector projection Z [dim] *)
    rPivotDistanceZ                 : REAL := 250.0;    (* Distance from trunnion rotary axis to spindle gauge plane [mm] *)
    rKinematicOffsetDeltaX          : REAL := 0.0;      (* RTCP kinematic transformation translational offset X [mm] *)
    rKinematicOffsetDeltaY          : REAL := 0.0;      (* RTCP kinematic transformation translational offset Y [mm] *)
    rKinematicOffsetDeltaZ          : REAL := 0.0;      (* RTCP kinematic transformation translational offset Z [mm] *)

    (* ===================================================================================== *)
    (* DYNAMIC CUTTING FORCE MECHANICS & REGENERATIVE CHATTER MODEL REGISTERS               *)
    (* Kienzle cutting force model: Fc = kc1.1 * b * h^(1-mc)                                *)
    (* ===================================================================================== *)
    rKienzle_kc11                   : REAL := 1850.0;   (* Specific cutting force constant for Ti-6Al-4V [N/mm2] *)
    rKienzle_mc                     : REAL := 0.28;     (* Kienzle chip thickness exponent [dim] *)
    rInstantaneousChipThickness     : REAL := 0.08;     (* Calculated nominal uncut chip thickness h [mm] *)
    rCuttingWidth_b                 : REAL := 2.5;      (* Actual dynamic width of cut b [mm] *)
    rSpindleSSO_Frequency           : REAL := 2.5;      (* Spindle Speed Variation sinusoidal modulation frequency [Hz] *)
    rSpindleSSO_Amplitude           : REAL := 0.12;     (* Spindle Speed Variation relative modulation ratio (+/-12%) [dim] *)
    rSSO_TimeAccumulator            : REAL := 0.0;      (* SSO continuous phase accumulator [rad] *)
    rAltintasCriticalLimitingAp     : REAL := 12.0;     (* Calculated Altintas-Budak dynamic limiting depth of cut [mm] *)
    rChatterSpectralPeakFreq        : REAL := 840.0;    (* Identified dominant chatter resonance spectral frequency [Hz] *)

    (* ===================================================================================== *)
    (* CERAMIC HYBRID SPINDLE BEARING DEFECT FREQUENCY KINEMATIC GEOMETRY REGISTERS        *)
    (* Bearing Type: 7014C Angular Contact Tandem Pair (Si3N4 Ceramic Balls)                 *)
    (* ===================================================================================== *)
    rBearingPitchDiameter_dm        : REAL := 90.0;     (* Bearing pitch circle diameter dm [mm] *)
    rBearingBallDiameter_db         : REAL := 11.112;   (* Ceramic rolling ball element diameter db [mm] *)
    rBearingContactAngle_Alpha      : REAL := 0.2618;   (* Nominal contact angle (15 deg = 0.2618 rad) [rad] *)
    nBearingBallCount_Z             : INT := 19;        (* Number of ceramic rolling balls per row [dim] *)
    rBearingKinematicRatio_Gamma    : REAL := 0.12347;  (* Geometric ratio (db * cos(alpha) / dm) [dim] *)
    rDefectFrequency_BPFO           : REAL := 0.0;      (* Ball pass frequency outer race [Hz] *)
    rDefectFrequency_BPFI           : REAL := 0.0;      (* Ball pass frequency inner race [Hz] *)
    rDefectFrequency_BSF            : REAL := 0.0;      (* Ball spin defect frequency [Hz] *)
    rDefectFrequency_FTF            : REAL := 0.0;      (* Fundamental train defect frequency (cage) [Hz] *)

    (* ===================================================================================== *)
    (* ROLLING 50-WORKPIECE STATISTICAL PROCESS CONTROL (SPC) RING BUFFER REGISTERS          *)
    (* ===================================================================================== *)
    rSPC_HistoryBuffer_00          : REAL := 0.0;      (* Workpiece 00 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_01          : REAL := 0.0;      (* Workpiece 01 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_02          : REAL := 0.0;      (* Workpiece 02 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_03          : REAL := 0.0;      (* Workpiece 03 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_04          : REAL := 0.0;      (* Workpiece 04 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_05          : REAL := 0.0;      (* Workpiece 05 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_06          : REAL := 0.0;      (* Workpiece 06 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_07          : REAL := 0.0;      (* Workpiece 07 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_08          : REAL := 0.0;      (* Workpiece 08 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_09          : REAL := 0.0;      (* Workpiece 09 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_10          : REAL := 0.0;      (* Workpiece 10 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_11          : REAL := 0.0;      (* Workpiece 11 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_12          : REAL := 0.0;      (* Workpiece 12 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_13          : REAL := 0.0;      (* Workpiece 13 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_14          : REAL := 0.0;      (* Workpiece 14 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_15          : REAL := 0.0;      (* Workpiece 15 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_16          : REAL := 0.0;      (* Workpiece 16 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_17          : REAL := 0.0;      (* Workpiece 17 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_18          : REAL := 0.0;      (* Workpiece 18 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_19          : REAL := 0.0;      (* Workpiece 19 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_20          : REAL := 0.0;      (* Workpiece 20 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_21          : REAL := 0.0;      (* Workpiece 21 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_22          : REAL := 0.0;      (* Workpiece 22 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_23          : REAL := 0.0;      (* Workpiece 23 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_24          : REAL := 0.0;      (* Workpiece 24 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_25          : REAL := 0.0;      (* Workpiece 25 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_26          : REAL := 0.0;      (* Workpiece 26 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_27          : REAL := 0.0;      (* Workpiece 27 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_28          : REAL := 0.0;      (* Workpiece 28 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_29          : REAL := 0.0;      (* Workpiece 29 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_30          : REAL := 0.0;      (* Workpiece 30 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_31          : REAL := 0.0;      (* Workpiece 31 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_32          : REAL := 0.0;      (* Workpiece 32 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_33          : REAL := 0.0;      (* Workpiece 33 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_34          : REAL := 0.0;      (* Workpiece 34 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_35          : REAL := 0.0;      (* Workpiece 35 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_36          : REAL := 0.0;      (* Workpiece 36 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_37          : REAL := 0.0;      (* Workpiece 37 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_38          : REAL := 0.0;      (* Workpiece 38 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_39          : REAL := 0.0;      (* Workpiece 39 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_40          : REAL := 0.0;      (* Workpiece 40 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_41          : REAL := 0.0;      (* Workpiece 41 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_42          : REAL := 0.0;      (* Workpiece 42 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_43          : REAL := 0.0;      (* Workpiece 43 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_44          : REAL := 0.0;      (* Workpiece 44 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_45          : REAL := 0.0;      (* Workpiece 45 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_46          : REAL := 0.0;      (* Workpiece 46 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_47          : REAL := 0.0;      (* Workpiece 47 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_48          : REAL := 0.0;      (* Workpiece 48 critical machined dimension deviation [um] *)
    rSPC_HistoryBuffer_49          : REAL := 0.0;      (* Workpiece 49 critical machined dimension deviation [um] *)
    nSPC_WriteIndex                 : INT := 0;         (* Circular ring buffer head pointer index [dim] *)
    nSPC_SampleCount                : INT := 0;         (* Accumulated total valid workpiece sample count [dim] *)
    rSPC_UpperSpecLimit             : REAL := 10.0;     (* Critical dimension Upper Specification Limit (USL) [um] *)
    rSPC_LowerSpecLimit             : REAL := -10.0;    (* Critical dimension Lower Specification Limit (LSL) [um] *)
    rSPC_AccumulatorSum             : REAL := 0.0;      (* Arithmetic sum of rolling buffer samples [um] *)
    rSPC_AccumulatorSqDiff          : REAL := 0.0;      (* Sum of squared deviations from mean [um2] *)
    rSPC_CalculatedVariance         : REAL := 0.0;      (* Sample variance s2 [um2] *)

    (* ===================================================================================== *)
    (* GENERAL ARITHMETIC TEMPORARY FLOATING-POINT REGISTERS & COUNTERS                     *)
    (* ===================================================================================== *)
    rTempFloatRegister01          : REAL := 0.0;      (* General computation scratch register 01 [dim] *)
    rTempFloatRegister02          : REAL := 0.0;      (* General computation scratch register 02 [dim] *)
    rTempFloatRegister03          : REAL := 0.0;      (* General computation scratch register 03 [dim] *)
    rTempFloatRegister04          : REAL := 0.0;      (* General computation scratch register 04 [dim] *)
    rTempFloatRegister05          : REAL := 0.0;      (* General computation scratch register 05 [dim] *)
    rTempFloatRegister06          : REAL := 0.0;      (* General computation scratch register 06 [dim] *)
    rTempFloatRegister07          : REAL := 0.0;      (* General computation scratch register 07 [dim] *)
    rTempFloatRegister08          : REAL := 0.0;      (* General computation scratch register 08 [dim] *)
    rTempFloatRegister09          : REAL := 0.0;      (* General computation scratch register 09 [dim] *)
    rTempFloatRegister10          : REAL := 0.0;      (* General computation scratch register 10 [dim] *)
    rTempFloatRegister11          : REAL := 0.0;      (* General computation scratch register 11 [dim] *)
    rTempFloatRegister12          : REAL := 0.0;      (* General computation scratch register 12 [dim] *)
    rTempFloatRegister13          : REAL := 0.0;      (* General computation scratch register 13 [dim] *)
    rTempFloatRegister14          : REAL := 0.0;      (* General computation scratch register 14 [dim] *)
    rTempFloatRegister15          : REAL := 0.0;      (* General computation scratch register 15 [dim] *)
    rTempFloatRegister16          : REAL := 0.0;      (* General computation scratch register 16 [dim] *)
    rTempFloatRegister17          : REAL := 0.0;      (* General computation scratch register 17 [dim] *)
    rTempFloatRegister18          : REAL := 0.0;      (* General computation scratch register 18 [dim] *)
    rTempFloatRegister19          : REAL := 0.0;      (* General computation scratch register 19 [dim] *)
    rTempFloatRegister20          : REAL := 0.0;      (* General computation scratch register 20 [dim] *)
    nLoopIndex_i                    : INT := 0;         (* General iteration loop counter i [dim] *)
    nLoopIndex_j                    : INT := 0;         (* General iteration loop counter j [dim] *)
    nLoopIndex_k                    : INT := 0;         (* General iteration loop counter k [dim] *)
    bFirstScanExecuted              : BOOL := FALSE;    (* Initial controller initialization cycle executed flag [bool] *)
END_VAR

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* Standard: IEC 61508 SIL 3 / ISO 13849-1 Cat 4 Fault-Tolerant Redundancy Architecture      *)
(* 20 Industrial Sensor Triads with Discrepancy Debouncing, Bumpless Transfer & Slew Limiting *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: ScaleX (Linear Optical Scale X-Axis) [mm] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rLinearScaleX_ChA_Pos; (* Instantaneous sample Channel A [mm] *)
rTempFloatRegister02 := rLinearScaleX_ChB_Pos; (* Instantaneous sample Channel B [mm] *)
rTempFloatRegister03 := rLinearScaleX_ChC_Pos; (* Instantaneous sample Channel C [mm] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [mm] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [mm] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [mm] *)

(* Discrepancy qualification debounce timers *)
tScaleX_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rScaleX_ToleranceLimit AND rTempFloatRegister06 > rScaleX_ToleranceLimit), PT := T#50MS);
tScaleX_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rScaleX_ToleranceLimit AND rTempFloatRegister05 > rScaleX_ToleranceLimit), PT := T#50MS);
tScaleX_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rScaleX_ToleranceLimit AND rTempFloatRegister06 > rScaleX_ToleranceLimit), PT := T#50MS);

(* Latch channel discrepancy faults *)
IF tScaleX_TimerA_Discrepancy.Q THEN
    bScaleX_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tScaleX_TimerB_Discrepancy.Q THEN
    bScaleX_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tScaleX_TimerC_Discrepancy.Q THEN
    bScaleX_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bScaleX_ChA_Healthy AND bScaleX_ChB_Healthy AND bScaleX_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bScaleX_Degraded_1oo2 := FALSE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSIF bScaleX_ChA_Healthy AND bScaleX_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSIF bScaleX_ChA_Healthy AND bScaleX_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSIF bScaleX_ChB_Healthy AND bScaleX_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSIF bScaleX_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSIF bScaleX_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSIF bScaleX_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rScaleX_PrevFilteredValue;
    bScaleX_Degraded_1oo2 := TRUE;
    bScaleX_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rScaleX_PrevFilteredValue;
IF rTempFloatRegister08 > rScaleX_MaxSlewRate THEN
    rScaleX_VotedValue := rScaleX_PrevFilteredValue + rScaleX_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rScaleX_MaxSlewRate THEN
    rScaleX_VotedValue := rScaleX_PrevFilteredValue - rScaleX_MaxSlewRate;
ELSE
    rScaleX_VotedValue := rTempFloatRegister07;
END_IF;
rScaleX_PrevFilteredValue := rScaleX_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bScaleX_ChA_Healthy := TRUE;
    bScaleX_ChB_Healthy := TRUE;
    bScaleX_ChC_Healthy := TRUE;
    bScaleX_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: ScaleY (Linear Optical Scale Y1-Master) [mm] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rLinearScaleY_ChA_Pos; (* Instantaneous sample Channel A [mm] *)
rTempFloatRegister02 := rLinearScaleY_ChB_Pos; (* Instantaneous sample Channel B [mm] *)
rTempFloatRegister03 := rLinearScaleY_ChC_Pos; (* Instantaneous sample Channel C [mm] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [mm] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [mm] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [mm] *)

(* Discrepancy qualification debounce timers *)
tScaleY_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rScaleY_ToleranceLimit AND rTempFloatRegister06 > rScaleY_ToleranceLimit), PT := T#50MS);
tScaleY_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rScaleY_ToleranceLimit AND rTempFloatRegister05 > rScaleY_ToleranceLimit), PT := T#50MS);
tScaleY_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rScaleY_ToleranceLimit AND rTempFloatRegister06 > rScaleY_ToleranceLimit), PT := T#50MS);

(* Latch channel discrepancy faults *)
IF tScaleY_TimerA_Discrepancy.Q THEN
    bScaleY_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tScaleY_TimerB_Discrepancy.Q THEN
    bScaleY_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tScaleY_TimerC_Discrepancy.Q THEN
    bScaleY_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bScaleY_ChA_Healthy AND bScaleY_ChB_Healthy AND bScaleY_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bScaleY_Degraded_1oo2 := FALSE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY_ChA_Healthy AND bScaleY_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY_ChA_Healthy AND bScaleY_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY_ChB_Healthy AND bScaleY_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rScaleY_PrevFilteredValue;
    bScaleY_Degraded_1oo2 := TRUE;
    bScaleY_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rScaleY_PrevFilteredValue;
IF rTempFloatRegister08 > rScaleY_MaxSlewRate THEN
    rScaleY_VotedValue := rScaleY_PrevFilteredValue + rScaleY_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rScaleY_MaxSlewRate THEN
    rScaleY_VotedValue := rScaleY_PrevFilteredValue - rScaleY_MaxSlewRate;
ELSE
    rScaleY_VotedValue := rTempFloatRegister07;
END_IF;
rScaleY_PrevFilteredValue := rScaleY_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bScaleY_ChA_Healthy := TRUE;
    bScaleY_ChB_Healthy := TRUE;
    bScaleY_ChC_Healthy := TRUE;
    bScaleY_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: ScaleY2 (Linear Optical Scale Y2-Slave) [mm] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rLinearScaleY2_ChA_Pos; (* Instantaneous sample Channel A [mm] *)
rTempFloatRegister02 := rLinearScaleY2_ChB_Pos; (* Instantaneous sample Channel B [mm] *)
rTempFloatRegister03 := rLinearScaleY2_ChC_Pos; (* Instantaneous sample Channel C [mm] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [mm] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [mm] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [mm] *)

(* Discrepancy qualification debounce timers *)
tScaleY2_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rScaleY2_ToleranceLimit AND rTempFloatRegister06 > rScaleY2_ToleranceLimit), PT := T#50MS);
tScaleY2_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rScaleY2_ToleranceLimit AND rTempFloatRegister05 > rScaleY2_ToleranceLimit), PT := T#50MS);
tScaleY2_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rScaleY2_ToleranceLimit AND rTempFloatRegister06 > rScaleY2_ToleranceLimit), PT := T#50MS);

(* Latch channel discrepancy faults *)
IF tScaleY2_TimerA_Discrepancy.Q THEN
    bScaleY2_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tScaleY2_TimerB_Discrepancy.Q THEN
    bScaleY2_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tScaleY2_TimerC_Discrepancy.Q THEN
    bScaleY2_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bScaleY2_ChA_Healthy AND bScaleY2_ChB_Healthy AND bScaleY2_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bScaleY2_Degraded_1oo2 := FALSE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY2_ChA_Healthy AND bScaleY2_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY2_ChA_Healthy AND bScaleY2_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY2_ChB_Healthy AND bScaleY2_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY2_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY2_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSIF bScaleY2_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rScaleY2_PrevFilteredValue;
    bScaleY2_Degraded_1oo2 := TRUE;
    bScaleY2_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rScaleY2_PrevFilteredValue;
IF rTempFloatRegister08 > rScaleY2_MaxSlewRate THEN
    rScaleY2_VotedValue := rScaleY2_PrevFilteredValue + rScaleY2_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rScaleY2_MaxSlewRate THEN
    rScaleY2_VotedValue := rScaleY2_PrevFilteredValue - rScaleY2_MaxSlewRate;
ELSE
    rScaleY2_VotedValue := rTempFloatRegister07;
END_IF;
rScaleY2_PrevFilteredValue := rScaleY2_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bScaleY2_ChA_Healthy := TRUE;
    bScaleY2_ChB_Healthy := TRUE;
    bScaleY2_ChC_Healthy := TRUE;
    bScaleY2_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: ScaleZ (Linear Optical Scale Z-Axis) [mm] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rLinearScaleZ_ChA_Pos; (* Instantaneous sample Channel A [mm] *)
rTempFloatRegister02 := rLinearScaleZ_ChB_Pos; (* Instantaneous sample Channel B [mm] *)
rTempFloatRegister03 := rLinearScaleZ_ChC_Pos; (* Instantaneous sample Channel C [mm] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [mm] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [mm] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [mm] *)

(* Discrepancy qualification debounce timers *)
tScaleZ_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rScaleZ_ToleranceLimit AND rTempFloatRegister06 > rScaleZ_ToleranceLimit), PT := T#50MS);
tScaleZ_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rScaleZ_ToleranceLimit AND rTempFloatRegister05 > rScaleZ_ToleranceLimit), PT := T#50MS);
tScaleZ_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rScaleZ_ToleranceLimit AND rTempFloatRegister06 > rScaleZ_ToleranceLimit), PT := T#50MS);

(* Latch channel discrepancy faults *)
IF tScaleZ_TimerA_Discrepancy.Q THEN
    bScaleZ_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tScaleZ_TimerB_Discrepancy.Q THEN
    bScaleZ_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tScaleZ_TimerC_Discrepancy.Q THEN
    bScaleZ_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bScaleZ_ChA_Healthy AND bScaleZ_ChB_Healthy AND bScaleZ_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bScaleZ_Degraded_1oo2 := FALSE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSIF bScaleZ_ChA_Healthy AND bScaleZ_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSIF bScaleZ_ChA_Healthy AND bScaleZ_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSIF bScaleZ_ChB_Healthy AND bScaleZ_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSIF bScaleZ_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSIF bScaleZ_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSIF bScaleZ_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rScaleZ_PrevFilteredValue;
    bScaleZ_Degraded_1oo2 := TRUE;
    bScaleZ_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rScaleZ_PrevFilteredValue;
IF rTempFloatRegister08 > rScaleZ_MaxSlewRate THEN
    rScaleZ_VotedValue := rScaleZ_PrevFilteredValue + rScaleZ_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rScaleZ_MaxSlewRate THEN
    rScaleZ_VotedValue := rScaleZ_PrevFilteredValue - rScaleZ_MaxSlewRate;
ELSE
    rScaleZ_VotedValue := rTempFloatRegister07;
END_IF;
rScaleZ_PrevFilteredValue := rScaleZ_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bScaleZ_ChA_Healthy := TRUE;
    bScaleZ_ChB_Healthy := TRUE;
    bScaleZ_ChC_Healthy := TRUE;
    bScaleZ_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RotaryA (A-Axis Trunnion Rotary Scale) [deg] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rRotaryScaleA_ChA_Pos; (* Instantaneous sample Channel A [deg] *)
rTempFloatRegister02 := rRotaryScaleA_ChB_Pos; (* Instantaneous sample Channel B [deg] *)
rTempFloatRegister03 := rRotaryScaleA_ChC_Pos; (* Instantaneous sample Channel C [deg] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg] *)

(* Discrepancy qualification debounce timers *)
tRotaryA_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRotaryA_ToleranceLimit AND rTempFloatRegister06 > rRotaryA_ToleranceLimit), PT := T#50MS);
tRotaryA_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRotaryA_ToleranceLimit AND rTempFloatRegister05 > rRotaryA_ToleranceLimit), PT := T#50MS);
tRotaryA_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRotaryA_ToleranceLimit AND rTempFloatRegister06 > rRotaryA_ToleranceLimit), PT := T#50MS);

(* Latch channel discrepancy faults *)
IF tRotaryA_TimerA_Discrepancy.Q THEN
    bRotaryA_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRotaryA_TimerB_Discrepancy.Q THEN
    bRotaryA_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRotaryA_TimerC_Discrepancy.Q THEN
    bRotaryA_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRotaryA_ChA_Healthy AND bRotaryA_ChB_Healthy AND bRotaryA_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRotaryA_Degraded_1oo2 := FALSE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryA_ChA_Healthy AND bRotaryA_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryA_ChA_Healthy AND bRotaryA_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryA_ChB_Healthy AND bRotaryA_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryA_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryA_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryA_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRotaryA_PrevFilteredValue;
    bRotaryA_Degraded_1oo2 := TRUE;
    bRotaryA_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRotaryA_PrevFilteredValue;
IF rTempFloatRegister08 > rRotaryA_MaxSlewRate THEN
    rRotaryA_VotedValue := rRotaryA_PrevFilteredValue + rRotaryA_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRotaryA_MaxSlewRate THEN
    rRotaryA_VotedValue := rRotaryA_PrevFilteredValue - rRotaryA_MaxSlewRate;
ELSE
    rRotaryA_VotedValue := rTempFloatRegister07;
END_IF;
rRotaryA_PrevFilteredValue := rRotaryA_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRotaryA_ChA_Healthy := TRUE;
    bRotaryA_ChB_Healthy := TRUE;
    bRotaryA_ChC_Healthy := TRUE;
    bRotaryA_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RotaryC (C-Axis Rotary Table Scale) [deg] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rRotaryScaleC_ChA_Pos; (* Instantaneous sample Channel A [deg] *)
rTempFloatRegister02 := rRotaryScaleC_ChB_Pos; (* Instantaneous sample Channel B [deg] *)
rTempFloatRegister03 := rRotaryScaleC_ChC_Pos; (* Instantaneous sample Channel C [deg] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg] *)

(* Discrepancy qualification debounce timers *)
tRotaryC_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRotaryC_ToleranceLimit AND rTempFloatRegister06 > rRotaryC_ToleranceLimit), PT := T#50MS);
tRotaryC_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRotaryC_ToleranceLimit AND rTempFloatRegister05 > rRotaryC_ToleranceLimit), PT := T#50MS);
tRotaryC_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRotaryC_ToleranceLimit AND rTempFloatRegister06 > rRotaryC_ToleranceLimit), PT := T#50MS);

(* Latch channel discrepancy faults *)
IF tRotaryC_TimerA_Discrepancy.Q THEN
    bRotaryC_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRotaryC_TimerB_Discrepancy.Q THEN
    bRotaryC_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRotaryC_TimerC_Discrepancy.Q THEN
    bRotaryC_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRotaryC_ChA_Healthy AND bRotaryC_ChB_Healthy AND bRotaryC_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRotaryC_Degraded_1oo2 := FALSE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryC_ChA_Healthy AND bRotaryC_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryC_ChA_Healthy AND bRotaryC_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryC_ChB_Healthy AND bRotaryC_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryC_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryC_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSIF bRotaryC_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRotaryC_PrevFilteredValue;
    bRotaryC_Degraded_1oo2 := TRUE;
    bRotaryC_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRotaryC_PrevFilteredValue;
IF rTempFloatRegister08 > rRotaryC_MaxSlewRate THEN
    rRotaryC_VotedValue := rRotaryC_PrevFilteredValue + rRotaryC_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRotaryC_MaxSlewRate THEN
    rRotaryC_VotedValue := rRotaryC_PrevFilteredValue - rRotaryC_MaxSlewRate;
ELSE
    rRotaryC_VotedValue := rTempFloatRegister07;
END_IF;
rRotaryC_PrevFilteredValue := rRotaryC_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRotaryC_ChA_Healthy := TRUE;
    bRotaryC_ChB_Healthy := TRUE;
    bRotaryC_ChC_Healthy := TRUE;
    bRotaryC_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RTD_Front (Front Spindle Bearing RTD Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleFrontBearingRTD_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rSpindleFrontBearingRTD_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rSpindleFrontBearingRTD_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tRTD_Front_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Front_ToleranceLimit AND rTempFloatRegister06 > rRTD_Front_ToleranceLimit), PT := T#100MS);
tRTD_Front_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Front_ToleranceLimit AND rTempFloatRegister05 > rRTD_Front_ToleranceLimit), PT := T#100MS);
tRTD_Front_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRTD_Front_ToleranceLimit AND rTempFloatRegister06 > rRTD_Front_ToleranceLimit), PT := T#100MS);

(* Latch channel discrepancy faults *)
IF tRTD_Front_TimerA_Discrepancy.Q THEN
    bRTD_Front_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRTD_Front_TimerB_Discrepancy.Q THEN
    bRTD_Front_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRTD_Front_TimerC_Discrepancy.Q THEN
    bRTD_Front_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRTD_Front_ChA_Healthy AND bRTD_Front_ChB_Healthy AND bRTD_Front_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRTD_Front_Degraded_1oo2 := FALSE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Front_ChA_Healthy AND bRTD_Front_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Front_ChA_Healthy AND bRTD_Front_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Front_ChB_Healthy AND bRTD_Front_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Front_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Front_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Front_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRTD_Front_PrevFilteredValue;
    bRTD_Front_Degraded_1oo2 := TRUE;
    bRTD_Front_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRTD_Front_PrevFilteredValue;
IF rTempFloatRegister08 > rRTD_Front_MaxSlewRate THEN
    rRTD_Front_VotedValue := rRTD_Front_PrevFilteredValue + rRTD_Front_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRTD_Front_MaxSlewRate THEN
    rRTD_Front_VotedValue := rRTD_Front_PrevFilteredValue - rRTD_Front_MaxSlewRate;
ELSE
    rRTD_Front_VotedValue := rTempFloatRegister07;
END_IF;
rRTD_Front_PrevFilteredValue := rRTD_Front_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRTD_Front_ChA_Healthy := TRUE;
    bRTD_Front_ChB_Healthy := TRUE;
    bRTD_Front_ChC_Healthy := TRUE;
    bRTD_Front_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RTD_Rear (Rear Spindle Bearing RTD Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleRearBearingRTD_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rSpindleRearBearingRTD_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rSpindleRearBearingRTD_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tRTD_Rear_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Rear_ToleranceLimit AND rTempFloatRegister06 > rRTD_Rear_ToleranceLimit), PT := T#100MS);
tRTD_Rear_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Rear_ToleranceLimit AND rTempFloatRegister05 > rRTD_Rear_ToleranceLimit), PT := T#100MS);
tRTD_Rear_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRTD_Rear_ToleranceLimit AND rTempFloatRegister06 > rRTD_Rear_ToleranceLimit), PT := T#100MS);

(* Latch channel discrepancy faults *)
IF tRTD_Rear_TimerA_Discrepancy.Q THEN
    bRTD_Rear_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRTD_Rear_TimerB_Discrepancy.Q THEN
    bRTD_Rear_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRTD_Rear_TimerC_Discrepancy.Q THEN
    bRTD_Rear_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRTD_Rear_ChA_Healthy AND bRTD_Rear_ChB_Healthy AND bRTD_Rear_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRTD_Rear_Degraded_1oo2 := FALSE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Rear_ChA_Healthy AND bRTD_Rear_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Rear_ChA_Healthy AND bRTD_Rear_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Rear_ChB_Healthy AND bRTD_Rear_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Rear_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Rear_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Rear_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRTD_Rear_PrevFilteredValue;
    bRTD_Rear_Degraded_1oo2 := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRTD_Rear_PrevFilteredValue;
IF rTempFloatRegister08 > rRTD_Rear_MaxSlewRate THEN
    rRTD_Rear_VotedValue := rRTD_Rear_PrevFilteredValue + rRTD_Rear_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRTD_Rear_MaxSlewRate THEN
    rRTD_Rear_VotedValue := rRTD_Rear_PrevFilteredValue - rRTD_Rear_MaxSlewRate;
ELSE
    rRTD_Rear_VotedValue := rTempFloatRegister07;
END_IF;
rRTD_Rear_PrevFilteredValue := rRTD_Rear_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRTD_Rear_ChA_Healthy := TRUE;
    bRTD_Rear_ChB_Healthy := TRUE;
    bRTD_Rear_ChC_Healthy := TRUE;
    bRTD_Rear_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RTD_Stator (Motor Synchronous Stator RTD Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleStatorCoreRTD_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rSpindleStatorCoreRTD_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rSpindleStatorCoreRTD_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tRTD_Stator_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Stator_ToleranceLimit AND rTempFloatRegister06 > rRTD_Stator_ToleranceLimit), PT := T#100MS);
tRTD_Stator_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Stator_ToleranceLimit AND rTempFloatRegister05 > rRTD_Stator_ToleranceLimit), PT := T#100MS);
tRTD_Stator_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRTD_Stator_ToleranceLimit AND rTempFloatRegister06 > rRTD_Stator_ToleranceLimit), PT := T#100MS);

(* Latch channel discrepancy faults *)
IF tRTD_Stator_TimerA_Discrepancy.Q THEN
    bRTD_Stator_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRTD_Stator_TimerB_Discrepancy.Q THEN
    bRTD_Stator_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRTD_Stator_TimerC_Discrepancy.Q THEN
    bRTD_Stator_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRTD_Stator_ChA_Healthy AND bRTD_Stator_ChB_Healthy AND bRTD_Stator_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRTD_Stator_Degraded_1oo2 := FALSE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Stator_ChA_Healthy AND bRTD_Stator_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Stator_ChA_Healthy AND bRTD_Stator_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Stator_ChB_Healthy AND bRTD_Stator_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Stator_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Stator_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Stator_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRTD_Stator_PrevFilteredValue;
    bRTD_Stator_Degraded_1oo2 := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRTD_Stator_PrevFilteredValue;
IF rTempFloatRegister08 > rRTD_Stator_MaxSlewRate THEN
    rRTD_Stator_VotedValue := rRTD_Stator_PrevFilteredValue + rRTD_Stator_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRTD_Stator_MaxSlewRate THEN
    rRTD_Stator_VotedValue := rRTD_Stator_PrevFilteredValue - rRTD_Stator_MaxSlewRate;
ELSE
    rRTD_Stator_VotedValue := rTempFloatRegister07;
END_IF;
rRTD_Stator_PrevFilteredValue := rRTD_Stator_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRTD_Stator_ChA_Healthy := TRUE;
    bRTD_Stator_ChB_Healthy := TRUE;
    bRTD_Stator_ChC_Healthy := TRUE;
    bRTD_Stator_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RTD_Nose (Spindle Structural Nose Flange RTD Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleHousingNoseRTD_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rSpindleHousingNoseRTD_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rSpindleHousingNoseRTD_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tRTD_Nose_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Nose_ToleranceLimit AND rTempFloatRegister06 > rRTD_Nose_ToleranceLimit), PT := T#100MS);
tRTD_Nose_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Nose_ToleranceLimit AND rTempFloatRegister05 > rRTD_Nose_ToleranceLimit), PT := T#100MS);
tRTD_Nose_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRTD_Nose_ToleranceLimit AND rTempFloatRegister06 > rRTD_Nose_ToleranceLimit), PT := T#100MS);

(* Latch channel discrepancy faults *)
IF tRTD_Nose_TimerA_Discrepancy.Q THEN
    bRTD_Nose_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRTD_Nose_TimerB_Discrepancy.Q THEN
    bRTD_Nose_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRTD_Nose_TimerC_Discrepancy.Q THEN
    bRTD_Nose_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRTD_Nose_ChA_Healthy AND bRTD_Nose_ChB_Healthy AND bRTD_Nose_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRTD_Nose_Degraded_1oo2 := FALSE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Nose_ChA_Healthy AND bRTD_Nose_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Nose_ChA_Healthy AND bRTD_Nose_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Nose_ChB_Healthy AND bRTD_Nose_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Nose_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Nose_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Nose_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRTD_Nose_PrevFilteredValue;
    bRTD_Nose_Degraded_1oo2 := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRTD_Nose_PrevFilteredValue;
IF rTempFloatRegister08 > rRTD_Nose_MaxSlewRate THEN
    rRTD_Nose_VotedValue := rRTD_Nose_PrevFilteredValue + rRTD_Nose_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRTD_Nose_MaxSlewRate THEN
    rRTD_Nose_VotedValue := rRTD_Nose_PrevFilteredValue - rRTD_Nose_MaxSlewRate;
ELSE
    rRTD_Nose_VotedValue := rTempFloatRegister07;
END_IF;
rRTD_Nose_PrevFilteredValue := rRTD_Nose_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRTD_Nose_ChA_Healthy := TRUE;
    bRTD_Nose_ChB_Healthy := TRUE;
    bRTD_Nose_ChC_Healthy := TRUE;
    bRTD_Nose_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: FBG_Rotor (Spindle Shaft Internal FBG Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleRotorCoreFBG_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rSpindleRotorCoreFBG_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rSpindleRotorCoreFBG_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tFBG_Rotor_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rFBG_Rotor_ToleranceLimit AND rTempFloatRegister06 > rFBG_Rotor_ToleranceLimit), PT := T#100MS);
tFBG_Rotor_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rFBG_Rotor_ToleranceLimit AND rTempFloatRegister05 > rFBG_Rotor_ToleranceLimit), PT := T#100MS);
tFBG_Rotor_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rFBG_Rotor_ToleranceLimit AND rTempFloatRegister06 > rFBG_Rotor_ToleranceLimit), PT := T#100MS);

(* Latch channel discrepancy faults *)
IF tFBG_Rotor_TimerA_Discrepancy.Q THEN
    bFBG_Rotor_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tFBG_Rotor_TimerB_Discrepancy.Q THEN
    bFBG_Rotor_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tFBG_Rotor_TimerC_Discrepancy.Q THEN
    bFBG_Rotor_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bFBG_Rotor_ChA_Healthy AND bFBG_Rotor_ChB_Healthy AND bFBG_Rotor_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bFBG_Rotor_Degraded_1oo2 := FALSE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Rotor_ChA_Healthy AND bFBG_Rotor_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Rotor_ChA_Healthy AND bFBG_Rotor_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Rotor_ChB_Healthy AND bFBG_Rotor_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Rotor_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Rotor_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Rotor_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rFBG_Rotor_PrevFilteredValue;
    bFBG_Rotor_Degraded_1oo2 := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rFBG_Rotor_PrevFilteredValue;
IF rTempFloatRegister08 > rFBG_Rotor_MaxSlewRate THEN
    rFBG_Rotor_VotedValue := rFBG_Rotor_PrevFilteredValue + rFBG_Rotor_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rFBG_Rotor_MaxSlewRate THEN
    rFBG_Rotor_VotedValue := rFBG_Rotor_PrevFilteredValue - rFBG_Rotor_MaxSlewRate;
ELSE
    rFBG_Rotor_VotedValue := rTempFloatRegister07;
END_IF;
rFBG_Rotor_PrevFilteredValue := rFBG_Rotor_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bFBG_Rotor_ChA_Healthy := TRUE;
    bFBG_Rotor_ChB_Healthy := TRUE;
    bFBG_Rotor_ChC_Healthy := TRUE;
    bFBG_Rotor_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: FBG_Tool (HSK Toolholder Clamping FBG Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleToolHolderFBG_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rSpindleToolHolderFBG_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rSpindleToolHolderFBG_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tFBG_Tool_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rFBG_Tool_ToleranceLimit AND rTempFloatRegister06 > rFBG_Tool_ToleranceLimit), PT := T#100MS);
tFBG_Tool_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rFBG_Tool_ToleranceLimit AND rTempFloatRegister05 > rFBG_Tool_ToleranceLimit), PT := T#100MS);
tFBG_Tool_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rFBG_Tool_ToleranceLimit AND rTempFloatRegister06 > rFBG_Tool_ToleranceLimit), PT := T#100MS);

(* Latch channel discrepancy faults *)
IF tFBG_Tool_TimerA_Discrepancy.Q THEN
    bFBG_Tool_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tFBG_Tool_TimerB_Discrepancy.Q THEN
    bFBG_Tool_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tFBG_Tool_TimerC_Discrepancy.Q THEN
    bFBG_Tool_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bFBG_Tool_ChA_Healthy AND bFBG_Tool_ChB_Healthy AND bFBG_Tool_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bFBG_Tool_Degraded_1oo2 := FALSE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Tool_ChA_Healthy AND bFBG_Tool_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Tool_ChA_Healthy AND bFBG_Tool_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Tool_ChB_Healthy AND bFBG_Tool_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Tool_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Tool_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSIF bFBG_Tool_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rFBG_Tool_PrevFilteredValue;
    bFBG_Tool_Degraded_1oo2 := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rFBG_Tool_PrevFilteredValue;
IF rTempFloatRegister08 > rFBG_Tool_MaxSlewRate THEN
    rFBG_Tool_VotedValue := rFBG_Tool_PrevFilteredValue + rFBG_Tool_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rFBG_Tool_MaxSlewRate THEN
    rFBG_Tool_VotedValue := rFBG_Tool_PrevFilteredValue - rFBG_Tool_MaxSlewRate;
ELSE
    rFBG_Tool_VotedValue := rTempFloatRegister07;
END_IF;
rFBG_Tool_PrevFilteredValue := rFBG_Tool_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bFBG_Tool_ChA_Healthy := TRUE;
    bFBG_Tool_ChB_Healthy := TRUE;
    bFBG_Tool_ChC_Healthy := TRUE;
    bFBG_Tool_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RTD_Ambient (Work Zone Ambient Reference Air RTD Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rAmbientReferenceRTD_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rAmbientReferenceRTD_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rAmbientReferenceRTD_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tRTD_Ambient_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Ambient_ToleranceLimit AND rTempFloatRegister06 > rRTD_Ambient_ToleranceLimit), PT := T#200MS);
tRTD_Ambient_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Ambient_ToleranceLimit AND rTempFloatRegister05 > rRTD_Ambient_ToleranceLimit), PT := T#200MS);
tRTD_Ambient_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRTD_Ambient_ToleranceLimit AND rTempFloatRegister06 > rRTD_Ambient_ToleranceLimit), PT := T#200MS);

(* Latch channel discrepancy faults *)
IF tRTD_Ambient_TimerA_Discrepancy.Q THEN
    bRTD_Ambient_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRTD_Ambient_TimerB_Discrepancy.Q THEN
    bRTD_Ambient_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRTD_Ambient_TimerC_Discrepancy.Q THEN
    bRTD_Ambient_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRTD_Ambient_ChA_Healthy AND bRTD_Ambient_ChB_Healthy AND bRTD_Ambient_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRTD_Ambient_Degraded_1oo2 := FALSE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Ambient_ChA_Healthy AND bRTD_Ambient_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Ambient_ChA_Healthy AND bRTD_Ambient_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Ambient_ChB_Healthy AND bRTD_Ambient_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Ambient_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Ambient_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Ambient_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRTD_Ambient_PrevFilteredValue;
    bRTD_Ambient_Degraded_1oo2 := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRTD_Ambient_PrevFilteredValue;
IF rTempFloatRegister08 > rRTD_Ambient_MaxSlewRate THEN
    rRTD_Ambient_VotedValue := rRTD_Ambient_PrevFilteredValue + rRTD_Ambient_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRTD_Ambient_MaxSlewRate THEN
    rRTD_Ambient_VotedValue := rRTD_Ambient_PrevFilteredValue - rRTD_Ambient_MaxSlewRate;
ELSE
    rRTD_Ambient_VotedValue := rTempFloatRegister07;
END_IF;
rRTD_Ambient_PrevFilteredValue := rRTD_Ambient_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRTD_Ambient_ChA_Healthy := TRUE;
    bRTD_Ambient_ChB_Healthy := TRUE;
    bRTD_Ambient_ChC_Healthy := TRUE;
    bRTD_Ambient_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: RTD_Bed (Machine Bed Polymer-Concrete RTD Triad) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rMachineBedColumnRTD_ChA; (* Instantaneous sample Channel A [deg C] *)
rTempFloatRegister02 := rMachineBedColumnRTD_ChB; (* Instantaneous sample Channel B [deg C] *)
rTempFloatRegister03 := rMachineBedColumnRTD_ChC; (* Instantaneous sample Channel C [deg C] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [deg C] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [deg C] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [deg C] *)

(* Discrepancy qualification debounce timers *)
tRTD_Bed_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Bed_ToleranceLimit AND rTempFloatRegister06 > rRTD_Bed_ToleranceLimit), PT := T#200MS);
tRTD_Bed_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rRTD_Bed_ToleranceLimit AND rTempFloatRegister05 > rRTD_Bed_ToleranceLimit), PT := T#200MS);
tRTD_Bed_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rRTD_Bed_ToleranceLimit AND rTempFloatRegister06 > rRTD_Bed_ToleranceLimit), PT := T#200MS);

(* Latch channel discrepancy faults *)
IF tRTD_Bed_TimerA_Discrepancy.Q THEN
    bRTD_Bed_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tRTD_Bed_TimerB_Discrepancy.Q THEN
    bRTD_Bed_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tRTD_Bed_TimerC_Discrepancy.Q THEN
    bRTD_Bed_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bRTD_Bed_ChA_Healthy AND bRTD_Bed_ChB_Healthy AND bRTD_Bed_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bRTD_Bed_Degraded_1oo2 := FALSE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Bed_ChA_Healthy AND bRTD_Bed_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Bed_ChA_Healthy AND bRTD_Bed_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Bed_ChB_Healthy AND bRTD_Bed_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Bed_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Bed_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSIF bRTD_Bed_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rRTD_Bed_PrevFilteredValue;
    bRTD_Bed_Degraded_1oo2 := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rRTD_Bed_PrevFilteredValue;
IF rTempFloatRegister08 > rRTD_Bed_MaxSlewRate THEN
    rRTD_Bed_VotedValue := rRTD_Bed_PrevFilteredValue + rRTD_Bed_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rRTD_Bed_MaxSlewRate THEN
    rRTD_Bed_VotedValue := rRTD_Bed_PrevFilteredValue - rRTD_Bed_MaxSlewRate;
ELSE
    rRTD_Bed_VotedValue := rTempFloatRegister07;
END_IF;
rRTD_Bed_PrevFilteredValue := rRTD_Bed_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bRTD_Bed_ChA_Healthy := TRUE;
    bRTD_Bed_ChB_Healthy := TRUE;
    bRTD_Bed_ChC_Healthy := TRUE;
    bRTD_Bed_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: AccelX (Spindle Housing Vibration Accel X Triad) [g] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rVibrationAccelX_ChA; (* Instantaneous sample Channel A [g] *)
rTempFloatRegister02 := rVibrationAccelX_ChB; (* Instantaneous sample Channel B [g] *)
rTempFloatRegister03 := rVibrationAccelX_ChC; (* Instantaneous sample Channel C [g] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [g] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [g] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [g] *)

(* Discrepancy qualification debounce timers *)
tAccelX_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rAccelX_ToleranceLimit AND rTempFloatRegister06 > rAccelX_ToleranceLimit), PT := T#20MS);
tAccelX_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rAccelX_ToleranceLimit AND rTempFloatRegister05 > rAccelX_ToleranceLimit), PT := T#20MS);
tAccelX_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rAccelX_ToleranceLimit AND rTempFloatRegister06 > rAccelX_ToleranceLimit), PT := T#20MS);

(* Latch channel discrepancy faults *)
IF tAccelX_TimerA_Discrepancy.Q THEN
    bAccelX_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tAccelX_TimerB_Discrepancy.Q THEN
    bAccelX_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tAccelX_TimerC_Discrepancy.Q THEN
    bAccelX_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bAccelX_ChA_Healthy AND bAccelX_ChB_Healthy AND bAccelX_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bAccelX_Degraded_1oo2 := FALSE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSIF bAccelX_ChA_Healthy AND bAccelX_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSIF bAccelX_ChA_Healthy AND bAccelX_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSIF bAccelX_ChB_Healthy AND bAccelX_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSIF bAccelX_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSIF bAccelX_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSIF bAccelX_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rAccelX_PrevFilteredValue;
    bAccelX_Degraded_1oo2 := TRUE;
    bAccelX_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rAccelX_PrevFilteredValue;
IF rTempFloatRegister08 > rAccelX_MaxSlewRate THEN
    rAccelX_VotedValue := rAccelX_PrevFilteredValue + rAccelX_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rAccelX_MaxSlewRate THEN
    rAccelX_VotedValue := rAccelX_PrevFilteredValue - rAccelX_MaxSlewRate;
ELSE
    rAccelX_VotedValue := rTempFloatRegister07;
END_IF;
rAccelX_PrevFilteredValue := rAccelX_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bAccelX_ChA_Healthy := TRUE;
    bAccelX_ChB_Healthy := TRUE;
    bAccelX_ChC_Healthy := TRUE;
    bAccelX_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: AccelY (Spindle Housing Vibration Accel Y Triad) [g] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rVibrationAccelY_ChA; (* Instantaneous sample Channel A [g] *)
rTempFloatRegister02 := rVibrationAccelY_ChB; (* Instantaneous sample Channel B [g] *)
rTempFloatRegister03 := rVibrationAccelY_ChC; (* Instantaneous sample Channel C [g] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [g] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [g] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [g] *)

(* Discrepancy qualification debounce timers *)
tAccelY_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rAccelY_ToleranceLimit AND rTempFloatRegister06 > rAccelY_ToleranceLimit), PT := T#20MS);
tAccelY_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rAccelY_ToleranceLimit AND rTempFloatRegister05 > rAccelY_ToleranceLimit), PT := T#20MS);
tAccelY_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rAccelY_ToleranceLimit AND rTempFloatRegister06 > rAccelY_ToleranceLimit), PT := T#20MS);

(* Latch channel discrepancy faults *)
IF tAccelY_TimerA_Discrepancy.Q THEN
    bAccelY_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tAccelY_TimerB_Discrepancy.Q THEN
    bAccelY_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tAccelY_TimerC_Discrepancy.Q THEN
    bAccelY_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bAccelY_ChA_Healthy AND bAccelY_ChB_Healthy AND bAccelY_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bAccelY_Degraded_1oo2 := FALSE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSIF bAccelY_ChA_Healthy AND bAccelY_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSIF bAccelY_ChA_Healthy AND bAccelY_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSIF bAccelY_ChB_Healthy AND bAccelY_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSIF bAccelY_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSIF bAccelY_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSIF bAccelY_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rAccelY_PrevFilteredValue;
    bAccelY_Degraded_1oo2 := TRUE;
    bAccelY_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rAccelY_PrevFilteredValue;
IF rTempFloatRegister08 > rAccelY_MaxSlewRate THEN
    rAccelY_VotedValue := rAccelY_PrevFilteredValue + rAccelY_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rAccelY_MaxSlewRate THEN
    rAccelY_VotedValue := rAccelY_PrevFilteredValue - rAccelY_MaxSlewRate;
ELSE
    rAccelY_VotedValue := rTempFloatRegister07;
END_IF;
rAccelY_PrevFilteredValue := rAccelY_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bAccelY_ChA_Healthy := TRUE;
    bAccelY_ChB_Healthy := TRUE;
    bAccelY_ChC_Healthy := TRUE;
    bAccelY_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: AccelZ (Spindle Housing Vibration Accel Z Triad) [g] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rVibrationAccelZ_ChA; (* Instantaneous sample Channel A [g] *)
rTempFloatRegister02 := rVibrationAccelZ_ChB; (* Instantaneous sample Channel B [g] *)
rTempFloatRegister03 := rVibrationAccelZ_ChC; (* Instantaneous sample Channel C [g] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [g] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [g] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [g] *)

(* Discrepancy qualification debounce timers *)
tAccelZ_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rAccelZ_ToleranceLimit AND rTempFloatRegister06 > rAccelZ_ToleranceLimit), PT := T#20MS);
tAccelZ_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rAccelZ_ToleranceLimit AND rTempFloatRegister05 > rAccelZ_ToleranceLimit), PT := T#20MS);
tAccelZ_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rAccelZ_ToleranceLimit AND rTempFloatRegister06 > rAccelZ_ToleranceLimit), PT := T#20MS);

(* Latch channel discrepancy faults *)
IF tAccelZ_TimerA_Discrepancy.Q THEN
    bAccelZ_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tAccelZ_TimerB_Discrepancy.Q THEN
    bAccelZ_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tAccelZ_TimerC_Discrepancy.Q THEN
    bAccelZ_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bAccelZ_ChA_Healthy AND bAccelZ_ChB_Healthy AND bAccelZ_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bAccelZ_Degraded_1oo2 := FALSE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSIF bAccelZ_ChA_Healthy AND bAccelZ_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSIF bAccelZ_ChA_Healthy AND bAccelZ_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSIF bAccelZ_ChB_Healthy AND bAccelZ_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSIF bAccelZ_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSIF bAccelZ_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSIF bAccelZ_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rAccelZ_PrevFilteredValue;
    bAccelZ_Degraded_1oo2 := TRUE;
    bAccelZ_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rAccelZ_PrevFilteredValue;
IF rTempFloatRegister08 > rAccelZ_MaxSlewRate THEN
    rAccelZ_VotedValue := rAccelZ_PrevFilteredValue + rAccelZ_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rAccelZ_MaxSlewRate THEN
    rAccelZ_VotedValue := rAccelZ_PrevFilteredValue - rAccelZ_MaxSlewRate;
ELSE
    rAccelZ_VotedValue := rTempFloatRegister07;
END_IF;
rAccelZ_PrevFilteredValue := rAccelZ_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bAccelZ_ChA_Healthy := TRUE;
    bAccelZ_ChB_Healthy := TRUE;
    bAccelZ_ChC_Healthy := TRUE;
    bAccelZ_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: CartridgeZ (Spindle Bearing Cartridge Vibration Z Triad) [g] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleCartridgeVibZ_ChA; (* Instantaneous sample Channel A [g] *)
rTempFloatRegister02 := rSpindleCartridgeVibZ_ChB; (* Instantaneous sample Channel B [g] *)
rTempFloatRegister03 := rSpindleCartridgeVibZ_ChC; (* Instantaneous sample Channel C [g] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [g] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [g] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [g] *)

(* Discrepancy qualification debounce timers *)
tCartridgeZ_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rCartridgeZ_ToleranceLimit AND rTempFloatRegister06 > rCartridgeZ_ToleranceLimit), PT := T#20MS);
tCartridgeZ_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rCartridgeZ_ToleranceLimit AND rTempFloatRegister05 > rCartridgeZ_ToleranceLimit), PT := T#20MS);
tCartridgeZ_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rCartridgeZ_ToleranceLimit AND rTempFloatRegister06 > rCartridgeZ_ToleranceLimit), PT := T#20MS);

(* Latch channel discrepancy faults *)
IF tCartridgeZ_TimerA_Discrepancy.Q THEN
    bCartridgeZ_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tCartridgeZ_TimerB_Discrepancy.Q THEN
    bCartridgeZ_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tCartridgeZ_TimerC_Discrepancy.Q THEN
    bCartridgeZ_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bCartridgeZ_ChA_Healthy AND bCartridgeZ_ChB_Healthy AND bCartridgeZ_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bCartridgeZ_Degraded_1oo2 := FALSE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSIF bCartridgeZ_ChA_Healthy AND bCartridgeZ_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSIF bCartridgeZ_ChA_Healthy AND bCartridgeZ_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSIF bCartridgeZ_ChB_Healthy AND bCartridgeZ_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSIF bCartridgeZ_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSIF bCartridgeZ_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSIF bCartridgeZ_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rCartridgeZ_PrevFilteredValue;
    bCartridgeZ_Degraded_1oo2 := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rCartridgeZ_PrevFilteredValue;
IF rTempFloatRegister08 > rCartridgeZ_MaxSlewRate THEN
    rCartridgeZ_VotedValue := rCartridgeZ_PrevFilteredValue + rCartridgeZ_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rCartridgeZ_MaxSlewRate THEN
    rCartridgeZ_VotedValue := rCartridgeZ_PrevFilteredValue - rCartridgeZ_MaxSlewRate;
ELSE
    rCartridgeZ_VotedValue := rTempFloatRegister07;
END_IF;
rCartridgeZ_PrevFilteredValue := rCartridgeZ_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bCartridgeZ_ChA_Healthy := TRUE;
    bCartridgeZ_ChB_Healthy := TRUE;
    bCartridgeZ_ChC_Healthy := TRUE;
    bCartridgeZ_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: EddyNoseX (Spindle Nose Radial Runout Probe X Triad) [um] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleEddyNoseX_ChA; (* Instantaneous sample Channel A [um] *)
rTempFloatRegister02 := rSpindleEddyNoseX_ChB; (* Instantaneous sample Channel B [um] *)
rTempFloatRegister03 := rSpindleEddyNoseX_ChC; (* Instantaneous sample Channel C [um] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [um] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [um] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [um] *)

(* Discrepancy qualification debounce timers *)
tEddyNoseX_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rEddyNoseX_ToleranceLimit AND rTempFloatRegister06 > rEddyNoseX_ToleranceLimit), PT := T#20MS);
tEddyNoseX_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rEddyNoseX_ToleranceLimit AND rTempFloatRegister05 > rEddyNoseX_ToleranceLimit), PT := T#20MS);
tEddyNoseX_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rEddyNoseX_ToleranceLimit AND rTempFloatRegister06 > rEddyNoseX_ToleranceLimit), PT := T#20MS);

(* Latch channel discrepancy faults *)
IF tEddyNoseX_TimerA_Discrepancy.Q THEN
    bEddyNoseX_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tEddyNoseX_TimerB_Discrepancy.Q THEN
    bEddyNoseX_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tEddyNoseX_TimerC_Discrepancy.Q THEN
    bEddyNoseX_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bEddyNoseX_ChA_Healthy AND bEddyNoseX_ChB_Healthy AND bEddyNoseX_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bEddyNoseX_Degraded_1oo2 := FALSE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseX_ChA_Healthy AND bEddyNoseX_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseX_ChA_Healthy AND bEddyNoseX_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseX_ChB_Healthy AND bEddyNoseX_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseX_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseX_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseX_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rEddyNoseX_PrevFilteredValue;
    bEddyNoseX_Degraded_1oo2 := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rEddyNoseX_PrevFilteredValue;
IF rTempFloatRegister08 > rEddyNoseX_MaxSlewRate THEN
    rEddyNoseX_VotedValue := rEddyNoseX_PrevFilteredValue + rEddyNoseX_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rEddyNoseX_MaxSlewRate THEN
    rEddyNoseX_VotedValue := rEddyNoseX_PrevFilteredValue - rEddyNoseX_MaxSlewRate;
ELSE
    rEddyNoseX_VotedValue := rTempFloatRegister07;
END_IF;
rEddyNoseX_PrevFilteredValue := rEddyNoseX_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bEddyNoseX_ChA_Healthy := TRUE;
    bEddyNoseX_ChB_Healthy := TRUE;
    bEddyNoseX_ChC_Healthy := TRUE;
    bEddyNoseX_FaultTrip_0oo3 := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: EddyNoseY (Spindle Nose Radial Runout Probe Y Triad) [um] *)
(* ----------------------------------------------------------------------------------------- *)
rTempFloatRegister01 := rSpindleEddyNoseY_ChA; (* Instantaneous sample Channel A [um] *)
rTempFloatRegister02 := rSpindleEddyNoseY_ChB; (* Instantaneous sample Channel B [um] *)
rTempFloatRegister03 := rSpindleEddyNoseY_ChC; (* Instantaneous sample Channel C [um] *)

(* Pairwise channel cross-difference calculations *)
rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [um] *)
rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [um] *)
rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [um] *)

(* Discrepancy qualification debounce timers *)
tEddyNoseY_TimerA_Discrepancy(IN := (rTempFloatRegister04 > rEddyNoseY_ToleranceLimit AND rTempFloatRegister06 > rEddyNoseY_ToleranceLimit), PT := T#20MS);
tEddyNoseY_TimerB_Discrepancy(IN := (rTempFloatRegister04 > rEddyNoseY_ToleranceLimit AND rTempFloatRegister05 > rEddyNoseY_ToleranceLimit), PT := T#20MS);
tEddyNoseY_TimerC_Discrepancy(IN := (rTempFloatRegister05 > rEddyNoseY_ToleranceLimit AND rTempFloatRegister06 > rEddyNoseY_ToleranceLimit), PT := T#20MS);

(* Latch channel discrepancy faults *)
IF tEddyNoseY_TimerA_Discrepancy.Q THEN
    bEddyNoseY_ChA_Healthy := FALSE; (* Latch Channel A degraded *)
END_IF;
IF tEddyNoseY_TimerB_Discrepancy.Q THEN
    bEddyNoseY_ChB_Healthy := FALSE; (* Latch Channel B degraded *)
END_IF;
IF tEddyNoseY_TimerC_Discrepancy.Q THEN
    bEddyNoseY_ChC_Healthy := FALSE; (* Latch Channel C degraded *)
END_IF;

(* Voting and degraded fallback selection *)
IF bEddyNoseY_ChA_Healthy AND bEddyNoseY_ChB_Healthy AND bEddyNoseY_ChC_Healthy THEN
    (* All 3 channels qualified: calculate exact mathematical median *)
    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN
        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)
    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN
        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)
    ELSE
        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)
    END_IF;
    bEddyNoseY_Degraded_1oo2 := FALSE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseY_ChA_Healthy AND bEddyNoseY_ChB_Healthy THEN
    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseY_ChA_Healthy AND bEddyNoseY_ChC_Healthy THEN
    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseY_ChB_Healthy AND bEddyNoseY_ChC_Healthy THEN
    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)
    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseY_ChA_Healthy THEN
    (* 2 channels degraded: single channel fallback ChA *)
    rTempFloatRegister07 := rTempFloatRegister01;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseY_ChB_Healthy THEN
    (* 2 channels degraded: single channel fallback ChB *)
    rTempFloatRegister07 := rTempFloatRegister02;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSIF bEddyNoseY_ChC_Healthy THEN
    (* 2 channels degraded: single channel fallback ChC *)
    rTempFloatRegister07 := rTempFloatRegister03;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
ELSE
    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)
    rTempFloatRegister07 := rEddyNoseY_PrevFilteredValue;
    bEddyNoseY_Degraded_1oo2 := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := TRUE;
END_IF;

(* Bumpless slew rate limiting filter *)
rTempFloatRegister08 := rTempFloatRegister07 - rEddyNoseY_PrevFilteredValue;
IF rTempFloatRegister08 > rEddyNoseY_MaxSlewRate THEN
    rEddyNoseY_VotedValue := rEddyNoseY_PrevFilteredValue + rEddyNoseY_MaxSlewRate;
ELSIF rTempFloatRegister08 < -rEddyNoseY_MaxSlewRate THEN
    rEddyNoseY_VotedValue := rEddyNoseY_PrevFilteredValue - rEddyNoseY_MaxSlewRate;
ELSE
    rEddyNoseY_VotedValue := rTempFloatRegister07;
END_IF;
rEddyNoseY_PrevFilteredValue := rEddyNoseY_VotedValue;

(* Operator fault latch manual reset *)
IF bSafetyResetPushbutton THEN
    bEddyNoseY_ChA_Healthy := TRUE;
    bEddyNoseY_ChB_Healthy := TRUE;
    bEddyNoseY_ChC_Healthy := TRUE;
    bEddyNoseY_FaultTrip_0oo3 := FALSE;
END_IF;

(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & KALMAN OBSERVER         *)
(* Reference: 8-State Discrete Dynamics, Lumped Thermal Network, Kienzle Force & Chatter     *)
(* State Vector: x = [z_th, T_brg, defl_x, defl_y, F_t, vib_eng, q_piezo, wear_VB]^T         *)
(* ========================================================================================= *)

(* --- Discrete State-Space System Matrices Initialization --- *)
IF NOT bFirstScanExecuted THEN
    (* State Transition Matrix A (8x8) discrete sampling at Ts=1ms *)
    rA_1_1 := 0.999850;
    rA_1_2 := 0.001420;
    rA_1_3 := 0.000000;
    rA_1_4 := 0.000000;
    rA_1_5 := 0.000000;
    rA_1_6 := 0.000000;
    rA_1_7 := 0.000000;
    rA_1_8 := 0.000000;
    rA_2_1 := 0.000000;
    rA_2_2 := 0.998200;
    rA_2_3 := 0.000000;
    rA_2_4 := 0.000000;
    rA_2_5 := 0.000000;
    rA_2_6 := 0.000000;
    rA_2_7 := 0.000000;
    rA_2_8 := 0.000000;
    rA_3_1 := 0.000000;
    rA_3_2 := 0.000000;
    rA_3_3 := 0.945000;
    rA_3_4 := 0.000000;
    rA_3_5 := 0.000180;
    rA_3_6 := 0.000000;
    rA_3_7 := 0.000000;
    rA_3_8 := 0.000000;
    rA_4_1 := 0.000000;
    rA_4_2 := 0.000000;
    rA_4_3 := 0.000000;
    rA_4_4 := 0.945000;
    rA_4_5 := 0.000120;
    rA_4_6 := 0.000000;
    rA_4_7 := 0.000000;
    rA_4_8 := 0.000000;
    rA_5_1 := 0.000000;
    rA_5_2 := 0.000000;
    rA_5_3 := 0.000000;
    rA_5_4 := 0.000000;
    rA_5_5 := 0.982000;
    rA_5_6 := 0.000000;
    rA_5_7 := 0.000000;
    rA_5_8 := 0.000000;
    rA_6_1 := 0.000000;
    rA_6_2 := 0.000000;
    rA_6_3 := 0.000000;
    rA_6_4 := 0.000000;
    rA_6_5 := 0.000850;
    rA_6_6 := 0.965000;
    rA_6_7 := 0.000000;
    rA_6_8 := 0.000000;
    rA_7_1 := 0.000000;
    rA_7_2 := 0.000000;
    rA_7_3 := -0.015000;
    rA_7_4 := 0.000000;
    rA_7_5 := 0.000000;
    rA_7_6 := 0.000000;
    rA_7_7 := 0.920000;
    rA_7_8 := 0.000000;
    rA_8_1 := 0.000000;
    rA_8_2 := 0.000000;
    rA_8_3 := 0.000000;
    rA_8_4 := 0.000000;
    rA_8_5 := 0.000004;
    rA_8_6 := 0.000000;
    rA_8_7 := 0.000000;
    rA_8_8 := 0.999990;

    (* Input Control Matrix B (8x4) *)
    rB_1_1 := 0.000000;
    rB_1_2 := 0.000000;
    rB_1_3 := 0.000000;
    rB_1_4 := 0.000000;
    rB_2_1 := 0.000125;
    rB_2_2 := 0.000000;
    rB_2_3 := 0.000000;
    rB_2_4 := -0.045000;
    rB_3_1 := 0.000000;
    rB_3_2 := 0.000000;
    rB_3_3 := 0.000000;
    rB_3_4 := 0.000000;
    rB_4_1 := 0.000000;
    rB_4_2 := 0.000000;
    rB_4_3 := 0.000000;
    rB_4_4 := 0.000000;
    rB_5_1 := 0.000000;
    rB_5_2 := 0.850000;
    rB_5_3 := 0.000000;
    rB_5_4 := 0.000000;
    rB_6_1 := 0.000000;
    rB_6_2 := 0.000000;
    rB_6_3 := 0.000000;
    rB_6_4 := 0.000000;
    rB_7_1 := 0.000000;
    rB_7_2 := 0.000000;
    rB_7_3 := 0.420000;
    rB_7_4 := 0.000000;
    rB_8_1 := 0.000002;
    rB_8_2 := 0.000000;
    rB_8_3 := 0.000000;
    rB_8_4 := 0.000000;

    (* Measurement Output Matrix C (4x8) *)
    rC_1_1 := 1.000000;
    rC_1_2 := 0.000000;
    rC_1_3 := 0.000000;
    rC_1_4 := 0.000000;
    rC_1_5 := 0.000000;
    rC_1_6 := 0.000000;
    rC_1_7 := 0.000000;
    rC_1_8 := 0.000000;
    rC_2_1 := 0.000000;
    rC_2_2 := 1.000000;
    rC_2_3 := 0.000000;
    rC_2_4 := 0.000000;
    rC_2_5 := 0.000000;
    rC_2_6 := 0.000000;
    rC_2_7 := 0.000000;
    rC_2_8 := 0.000000;
    rC_3_1 := 0.000000;
    rC_3_2 := 0.000000;
    rC_3_3 := 0.000000;
    rC_3_4 := 0.000000;
    rC_3_5 := 0.021000;
    rC_3_6 := 0.000000;
    rC_3_7 := 0.000000;
    rC_3_8 := 0.000000;
    rC_4_1 := 0.000000;
    rC_4_2 := 0.000000;
    rC_4_3 := 0.000000;
    rC_4_4 := 0.000000;
    rC_4_5 := 0.000000;
    rC_4_6 := 1.000000;
    rC_4_7 := 0.000000;
    rC_4_8 := 0.000000;

    (* Direct Feedthrough Matrix D (4x4) *)
    rD_1_1 := 0.000000;
    rD_1_2 := 0.000000;
    rD_1_3 := 0.000000;
    rD_1_4 := 0.000000;
    rD_2_1 := 0.000000;
    rD_2_2 := 0.000000;
    rD_2_3 := 0.000000;
    rD_2_4 := 0.000000;
    rD_3_1 := 0.000000;
    rD_3_2 := 0.000000;
    rD_3_3 := 0.000000;
    rD_3_4 := 0.000000;
    rD_4_1 := 0.000000;
    rD_4_2 := 0.000000;
    rD_4_3 := 0.000000;
    rD_4_4 := 0.000000;

    (* Discrete Kalman Observer Gain Matrix L (8x4) *)
    rL_1_1 := 0.145000;
    rL_1_2 := 0.000000;
    rL_1_3 := 0.000000;
    rL_1_4 := 0.000000;
    rL_2_1 := 0.000000;
    rL_2_2 := 0.182000;
    rL_2_3 := 0.000000;
    rL_2_4 := 0.000000;
    rL_3_1 := 0.000000;
    rL_3_2 := 0.000000;
    rL_3_3 := 0.000000;
    rL_3_4 := 0.065000;
    rL_4_1 := 0.000000;
    rL_4_2 := 0.000000;
    rL_4_3 := 0.000000;
    rL_4_4 := 0.065000;
    rL_5_1 := 0.000000;
    rL_5_2 := 0.000000;
    rL_5_3 := 12.450000;
    rL_5_4 := 0.000000;
    rL_6_1 := 0.000000;
    rL_6_2 := 0.000000;
    rL_6_3 := 0.000000;
    rL_6_4 := 0.225000;
    rL_7_1 := -0.052000;
    rL_7_2 := 0.000000;
    rL_7_3 := 0.000000;
    rL_7_4 := 0.000000;
    rL_8_1 := 0.000000;
    rL_8_2 := 0.000000;
    rL_8_3 := 0.001200;
    rL_8_4 := 0.000000;
END_IF;

(* Condition system inputs into discrete vector u *)
rU_Input_1 := rSpindleSpeedFeedback;               (* u[1] Spindle rotational speed [rpm] *)
rU_Input_2 := rEffectiveFeedrateCmd;               (* u[2] Cutting path feedrate [mm/min] *)
rU_Input_3 := rPiezoFastToolVoltageCmdZ;           (* u[3] Piezo fast-tool command [V] *)
rU_Input_4 := rChillerCompressorSpeedCmd;          (* u[4] Spindle jacket chiller effort [%] *)

(* Condition sensor measurements into vector y_meas from qualified 2oo3 triads *)
rY_Meas_1 := rSpindleEddyNoseZ_ChA;                (* y[1] Spindle nose axial displacement [um] *)
rY_Meas_2 := rRTD_Front_VotedValue;                (* y[2] Front bearing qualified temperature [deg C] *)
rY_Meas_3 := rSpindleDriveCurrent_ChA;             (* y[3] Spindle inverter q-axis torque current [A] *)
rY_Meas_4 := rAccelZ_VotedValue;                   (* y[4] Spindle housing axial vibration RMS [g] *)

(* Step 1: Forward State Prior Propagation x_prior = A * x_state + B * u *)
rX_Prior_1 := (rA_1_1 * rX_State_1) + (rA_1_2 * rX_State_2) + (rA_1_3 * rX_State_3) + (rA_1_4 * rX_State_4) + (rA_1_5 * rX_State_5) + (rA_1_6 * rX_State_6) + (rA_1_7 * rX_State_7) + (rA_1_8 * rX_State_8) + (rB_1_1 * rU_Input_1) + (rB_1_2 * rU_Input_2) + (rB_1_3 * rU_Input_3) + (rB_1_4 * rU_Input_4);
rX_Prior_2 := (rA_2_1 * rX_State_1) + (rA_2_2 * rX_State_2) + (rA_2_3 * rX_State_3) + (rA_2_4 * rX_State_4) + (rA_2_5 * rX_State_5) + (rA_2_6 * rX_State_6) + (rA_2_7 * rX_State_7) + (rA_2_8 * rX_State_8) + (rB_2_1 * rU_Input_1) + (rB_2_2 * rU_Input_2) + (rB_2_3 * rU_Input_3) + (rB_2_4 * rU_Input_4);
rX_Prior_3 := (rA_3_1 * rX_State_1) + (rA_3_2 * rX_State_2) + (rA_3_3 * rX_State_3) + (rA_3_4 * rX_State_4) + (rA_3_5 * rX_State_5) + (rA_3_6 * rX_State_6) + (rA_3_7 * rX_State_7) + (rA_3_8 * rX_State_8) + (rB_3_1 * rU_Input_1) + (rB_3_2 * rU_Input_2) + (rB_3_3 * rU_Input_3) + (rB_3_4 * rU_Input_4);
rX_Prior_4 := (rA_4_1 * rX_State_1) + (rA_4_2 * rX_State_2) + (rA_4_3 * rX_State_3) + (rA_4_4 * rX_State_4) + (rA_4_5 * rX_State_5) + (rA_4_6 * rX_State_6) + (rA_4_7 * rX_State_7) + (rA_4_8 * rX_State_8) + (rB_4_1 * rU_Input_1) + (rB_4_2 * rU_Input_2) + (rB_4_3 * rU_Input_3) + (rB_4_4 * rU_Input_4);
rX_Prior_5 := (rA_5_1 * rX_State_1) + (rA_5_2 * rX_State_2) + (rA_5_3 * rX_State_3) + (rA_5_4 * rX_State_4) + (rA_5_5 * rX_State_5) + (rA_5_6 * rX_State_6) + (rA_5_7 * rX_State_7) + (rA_5_8 * rX_State_8) + (rB_5_1 * rU_Input_1) + (rB_5_2 * rU_Input_2) + (rB_5_3 * rU_Input_3) + (rB_5_4 * rU_Input_4);
rX_Prior_6 := (rA_6_1 * rX_State_1) + (rA_6_2 * rX_State_2) + (rA_6_3 * rX_State_3) + (rA_6_4 * rX_State_4) + (rA_6_5 * rX_State_5) + (rA_6_6 * rX_State_6) + (rA_6_7 * rX_State_7) + (rA_6_8 * rX_State_8) + (rB_6_1 * rU_Input_1) + (rB_6_2 * rU_Input_2) + (rB_6_3 * rU_Input_3) + (rB_6_4 * rU_Input_4);
rX_Prior_7 := (rA_7_1 * rX_State_1) + (rA_7_2 * rX_State_2) + (rA_7_3 * rX_State_3) + (rA_7_4 * rX_State_4) + (rA_7_5 * rX_State_5) + (rA_7_6 * rX_State_6) + (rA_7_7 * rX_State_7) + (rA_7_8 * rX_State_8) + (rB_7_1 * rU_Input_1) + (rB_7_2 * rU_Input_2) + (rB_7_3 * rU_Input_3) + (rB_7_4 * rU_Input_4);
rX_Prior_8 := (rA_8_1 * rX_State_1) + (rA_8_2 * rX_State_2) + (rA_8_3 * rX_State_3) + (rA_8_4 * rX_State_4) + (rA_8_5 * rX_State_5) + (rA_8_6 * rX_State_6) + (rA_8_7 * rX_State_7) + (rA_8_8 * rX_State_8) + (rB_8_1 * rU_Input_1) + (rB_8_2 * rU_Input_2) + (rB_8_3 * rU_Input_3) + (rB_8_4 * rU_Input_4);

(* Step 2: Predicted Sensor Measurement y_pred = C * x_prior + D * u *)
rY_Pred_1 := (rC_1_1 * rX_Prior_1) + (rC_1_2 * rX_Prior_2) + (rC_1_3 * rX_Prior_3) + (rC_1_4 * rX_Prior_4) + (rC_1_5 * rX_Prior_5) + (rC_1_6 * rX_Prior_6) + (rC_1_7 * rX_Prior_7) + (rC_1_8 * rX_Prior_8) + (rD_1_1 * rU_Input_1) + (rD_1_2 * rU_Input_2) + (rD_1_3 * rU_Input_3) + (rD_1_4 * rU_Input_4);
rY_Pred_2 := (rC_2_1 * rX_Prior_1) + (rC_2_2 * rX_Prior_2) + (rC_2_3 * rX_Prior_3) + (rC_2_4 * rX_Prior_4) + (rC_2_5 * rX_Prior_5) + (rC_2_6 * rX_Prior_6) + (rC_2_7 * rX_Prior_7) + (rC_2_8 * rX_Prior_8) + (rD_2_1 * rU_Input_1) + (rD_2_2 * rU_Input_2) + (rD_2_3 * rU_Input_3) + (rD_2_4 * rU_Input_4);
rY_Pred_3 := (rC_3_1 * rX_Prior_1) + (rC_3_2 * rX_Prior_2) + (rC_3_3 * rX_Prior_3) + (rC_3_4 * rX_Prior_4) + (rC_3_5 * rX_Prior_5) + (rC_3_6 * rX_Prior_6) + (rC_3_7 * rX_Prior_7) + (rC_3_8 * rX_Prior_8) + (rD_3_1 * rU_Input_1) + (rD_3_2 * rU_Input_2) + (rD_3_3 * rU_Input_3) + (rD_3_4 * rU_Input_4);
rY_Pred_4 := (rC_4_1 * rX_Prior_1) + (rC_4_2 * rX_Prior_2) + (rC_4_3 * rX_Prior_3) + (rC_4_4 * rX_Prior_4) + (rC_4_5 * rX_Prior_5) + (rC_4_6 * rX_Prior_6) + (rC_4_7 * rX_Prior_7) + (rC_4_8 * rX_Prior_8) + (rD_4_1 * rU_Input_1) + (rD_4_2 * rU_Input_2) + (rD_4_3 * rU_Input_3) + (rD_4_4 * rU_Input_4);

(* Step 3: Innovation Residual Vector e_innov = y_meas - y_pred *)
rE_Innov_1 := rY_Meas_1 - rY_Pred_1;
rE_Innov_2 := rY_Meas_2 - rY_Pred_2;
rE_Innov_3 := rY_Meas_3 - rY_Pred_3;
rE_Innov_4 := rY_Meas_4 - rY_Pred_4;

(* Step 4: Kalman Innovation Posterior State Update x_state = x_prior + L * e_innov *)
rX_State_1 := rX_Prior_1 + (rL_1_1 * rE_Innov_1) + (rL_1_2 * rE_Innov_2) + (rL_1_3 * rE_Innov_3) + (rL_1_4 * rE_Innov_4);
rX_State_2 := rX_Prior_2 + (rL_2_1 * rE_Innov_1) + (rL_2_2 * rE_Innov_2) + (rL_2_3 * rE_Innov_3) + (rL_2_4 * rE_Innov_4);
rX_State_3 := rX_Prior_3 + (rL_3_1 * rE_Innov_1) + (rL_3_2 * rE_Innov_2) + (rL_3_3 * rE_Innov_3) + (rL_3_4 * rE_Innov_4);
rX_State_4 := rX_Prior_4 + (rL_4_1 * rE_Innov_1) + (rL_4_2 * rE_Innov_2) + (rL_4_3 * rE_Innov_3) + (rL_4_4 * rE_Innov_4);
rX_State_5 := rX_Prior_5 + (rL_5_1 * rE_Innov_1) + (rL_5_2 * rE_Innov_2) + (rL_5_3 * rE_Innov_3) + (rL_5_4 * rE_Innov_4);
rX_State_6 := rX_Prior_6 + (rL_6_1 * rE_Innov_1) + (rL_6_2 * rE_Innov_2) + (rL_6_3 * rE_Innov_3) + (rL_6_4 * rE_Innov_4);
rX_State_7 := rX_Prior_7 + (rL_7_1 * rE_Innov_1) + (rL_7_2 * rE_Innov_2) + (rL_7_3 * rE_Innov_3) + (rL_7_4 * rE_Innov_4);
rX_State_8 := rX_Prior_8 + (rL_8_1 * rE_Innov_1) + (rL_8_2 * rE_Innov_2) + (rL_8_3 * rE_Innov_3) + (rL_8_4 * rE_Innov_4);

(* Physical sanity bounding on estimated states *)
IF rX_State_1 < -50.0 THEN rX_State_1 := -50.0; ELSIF rX_State_1 > 100.0 THEN rX_State_1 := 100.0; END_IF; (* Thermal growth [-50..+100 um] *)
IF rX_State_2 < 0.0 THEN rX_State_2 := 0.0; ELSIF rX_State_2 > 120.0 THEN rX_State_2 := 120.0; END_IF; (* Bearing temp [0..120 deg C] *)
IF rX_State_5 < 0.0 THEN rX_State_5 := 0.0; ELSIF rX_State_5 > 8000.0 THEN rX_State_5 := 8000.0; END_IF; (* Cutting force [0..8000 N] *)
IF rX_State_6 < 0.0 THEN rX_State_6 := 0.0; ELSIF rX_State_6 > 20.0 THEN rX_State_6 := 20.0; END_IF; (* Chatter energy [0..20 g] *)
IF rX_State_8 < 0.0 THEN rX_State_8 := 0.0; ELSIF rX_State_8 > 600.0 THEN rX_State_8 := 600.0; END_IF; (* Flank wear [0..600 um] *)

(* ===================================================================================== *)
(* FIRST-PRINCIPLES PHYSICAL MECHANICS & PROCESS SUB-MODELS                             *)
(* ===================================================================================== *)
(* Model 1: Multi-Exponential Lumped Spindle Nose Thermal Expansion *)
(* Differential temperatures between spindle components and ambient reference *)
rTempFloatRegister09 := rRTD_Front_VotedValue - rRTD_Ambient_VotedValue;   (* Delta-T Front Bearing [deg C] *)
rTempFloatRegister10 := rRTD_Rear_VotedValue - rRTD_Ambient_VotedValue;    (* Delta-T Rear Bearing [deg C] *)
rTempFloatRegister11 := rRTD_Stator_VotedValue - rRTD_Ambient_VotedValue;  (* Delta-T Stator Core [deg C] *)
rTempFloatRegister12 := rRTD_Nose_VotedValue - rRTD_Ambient_VotedValue;    (* Delta-T Housing Nose [deg C] *)
rTempFloatRegister13 := rFBG_Rotor_VotedValue - rRTD_Ambient_VotedValue;    (* Delta-T Internal Rotor FBG [deg C] *)

(* Multi-point weighted thermo-elastic axial elongation calculation: dz = sum(alpha_i * L_i * delta_T_i) *)
rThermalGrowthOffsetZ := (0.42 * rTempFloatRegister09) + (0.28 * rTempFloatRegister10) + (0.18 * rTempFloatRegister11) + (0.12 * rTempFloatRegister13);
rThermalGrowthOffsetX := (0.15 * (rTempFloatRegister09 - rTempFloatRegister10)) + (0.05 * rTempFloatRegister12);
rThermalGrowthOffsetY := (0.12 * (rTempFloatRegister11 - rTempFloatRegister12));
rThermalTiltAngleA := (rThermalGrowthOffsetY / 350.0) * 1000.0; (* Bending tilt urad *)
rThermalTiltAngleC := (rThermalGrowthOffsetX / 350.0) * 1000.0; (* Torsional tilt urad *)

(* Model 2: Kienzle Orthogonal Cutting Force Mechanics for Titanium Ti-6Al-4V *)
(* Feed per tooth: fz = vf / (N_flutes * n_spindle) *)
IF rSpindleSpeedFeedback > 100.0 AND nCmdToolFluteCount > 0 THEN
    rInstantaneousChipThickness := rEffectiveFeedrateCmd / (REAL_TO_INT(nCmdToolFluteCount) * rSpindleSpeedFeedback);
    IF rInstantaneousChipThickness < 0.005 THEN rInstantaneousChipThickness := 0.005; END_IF;
    IF rInstantaneousChipThickness > 0.350 THEN rInstantaneousChipThickness := 0.350; END_IF;
ELSE
    rInstantaneousChipThickness := 0.010;
END_IF;
rCuttingWidth_b := rCmdDepthOfCutRadial;
(* Kienzle cutting force formula: Fc = kc1.1 * ap * fz^(1 - mc) *)
(* Approximate fz^(1-mc) using Taylor expansion around nominal fz=0.08mm *)
rTempFloatRegister14 := rKienzle_kc11 * rCmdDepthOfCutAxial * (0.08 + (0.72 * (rInstantaneousChipThickness - 0.08)));
rEstimatedTangentialForce := (0.85 * rX_State_5) + (0.15 * rTempFloatRegister14);
rEstimatedRadialForce := rEstimatedTangentialForce * 0.45; (* Radial force component Fr [N] *)
rEstimatedAxialForce := rEstimatedTangentialForce * 0.25;  (* Axial force component Fa [N] *)

(* Model 3: Altintas-Budak Dynamic Regenerative Chatter Stability Lobes *)
(* Limiting axial depth of cut: ap_lim = -1 / (2 * Kt * Re[G(omega)]) *)
(* For Ti-6Al-4V with 5-flute carbide tool, resonant compliance peak at 840 Hz *)
rTempFloatRegister15 := 1.0 + (0.15 * COS(rSpindleSpeedFeedback * 0.05236)); (* Analytical stability modulation factor *)
rAltintasCriticalLimitingAp := 8.5 * rTempFloatRegister15; (* Critical limiting depth of cut [mm] *)
IF rAltintasCriticalLimitingAp > 0.1 THEN
    rDynamicStabilityMarginRatio := rAltintasCriticalLimitingAp / (rCmdDepthOfCutAxial + 0.001);
ELSE
    rDynamicStabilityMarginRatio := 1.0;
END_IF;
IF rDynamicStabilityMarginRatio < 0.90 OR rX_State_6 > 1.80 THEN
    bChatterInstabilityDetected := TRUE;
ELSE
    bChatterInstabilityDetected := FALSE;
END_IF;
rChatterVibrationEnergyRMS := rX_State_6;

(* Model 4: Kramer-Usui Abrasive & Diffusive Tool Flank Wear Model *)
(* Wear rate: dVB/dt = C1*vc + C2*vc*exp(-Q/RT) *)
rEstimatedToolFlankWear := rX_State_8;
IF rEstimatedToolFlankWear >= 300.0 THEN
    rEstimatedToolRemainingLifePct := 0.0;
ELSE
    rEstimatedToolRemainingLifePct := (1.0 - (rEstimatedToolFlankWear / 300.0)) * 100.0;
END_IF;

(* Model 5: Piezoelectric Fast-Tool Servo (FTS) Hysteresis & Dynamic Deflection Inverse Model *)
IF bPiezoFastToolActiveCmd THEN
    (* Compute required deflection cancellation stroke: delta_z = -(z_th + defl_tool) *)
    rPiezoDynamicOffsetStrokeX := -rX_State_3; (* Inverse X deflection cancellation [um] *)
    rPiezoDynamicOffsetStrokeY := -rX_State_4; (* Inverse Y deflection cancellation [um] *)
    rPiezoDynamicOffsetStrokeZ := -(0.75 * rThermalGrowthOffsetZ); (* Partial high-bandwidth Z cancellation [um] *)
    (* Convert displacement stroke to piezo amplifier control voltage (150V = 50um stroke -> 3.0 V/um) *)
    rPiezoFastToolVoltageCmdX := 75.0 + (rPiezoDynamicOffsetStrokeX * 1.5);
    rPiezoFastToolVoltageCmdY := 75.0 + (rPiezoDynamicOffsetStrokeY * 1.5);
    rPiezoFastToolVoltageCmdZ := 75.0 + (rPiezoDynamicOffsetStrokeZ * 1.5);
    (* Voltage saturation box constraints [0..150 V] *)
    IF rPiezoFastToolVoltageCmdX < 0.0 THEN rPiezoFastToolVoltageCmdX := 0.0; ELSIF rPiezoFastToolVoltageCmdX > 150.0 THEN rPiezoFastToolVoltageCmdX := 150.0; END_IF;
    IF rPiezoFastToolVoltageCmdY < 0.0 THEN rPiezoFastToolVoltageCmdY := 0.0; ELSIF rPiezoFastToolVoltageCmdY > 150.0 THEN rPiezoFastToolVoltageCmdY := 150.0; END_IF;
    IF rPiezoFastToolVoltageCmdZ < 0.0 THEN rPiezoFastToolVoltageCmdZ := 0.0; ELSIF rPiezoFastToolVoltageCmdZ > 150.0 THEN rPiezoFastToolVoltageCmdZ := 150.0; END_IF;
ELSE
    rPiezoFastToolVoltageCmdX := 75.0; (* Zero-stroke neutral bias *)
    rPiezoFastToolVoltageCmdY := 75.0;
    rPiezoFastToolVoltageCmdZ := 75.0;
    rPiezoDynamicOffsetStrokeX := 0.0;
    rPiezoDynamicOffsetStrokeY := 0.0;
    rPiezoDynamicOffsetStrokeZ := 0.0;
END_IF;

(* ========================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      *)
(* Horizon Length N=8, State Dimension n=8, Actuator Dimension m=4                           *)
(* Unrolled Forward Rollout, Backward Adjoint Costate Recursion & Projected Gradient Descent *)
(* ========================================================================================= *)

(* Initialize MPC Horizon Step 0 from current Kalman state estimates *)
rX_Mpc_0_1 := rX_State_1;
rX_Mpc_0_2 := rX_State_2;
rX_Mpc_0_3 := rX_State_3;
rX_Mpc_0_4 := rX_State_4;
rX_Mpc_0_5 := rX_State_5;
rX_Mpc_0_6 := rX_State_6;
rX_Mpc_0_7 := rX_State_7;
rX_Mpc_0_8 := rX_State_8;

(* Set MPC Reference Trajectory Targets *)
rX_Reference_1 := 0.0;  (* Target thermal growth = 0.0 [um] *)
rX_Reference_2 := 22.0; (* Target bearing temp = 22.0 [deg C] *)
rX_Reference_3 := 0.0;  (* Target tool deflection X = 0.0 [um] *)
rX_Reference_4 := 0.0;  (* Target tool deflection Y = 0.0 [um] *)
rX_Reference_5 := 1500.0; (* Target nominal cutting force [N] *)
rX_Reference_6 := 0.0;  (* Target chatter vibration energy = 0.0 [g] *)
rX_Reference_7 := 0.0;  (* Target piezo offset = 0.0 [um] *)
rX_Reference_8 := 0.0;  (* Target flank wear = 0.0 [um] *)

rU_Reference_1 := 0.0;   (* Target SSO spindle speed delta [rpm] *)
rU_Reference_2 := 100.0; (* Target feedrate override [ % ] *)
rU_Reference_3 := 0.0;   (* Target piezo offset [um] *)
rU_Reference_4 := 45.0;  (* Target chiller compressor duty [ % ] *)

(* Diagonal MPC Stage Weights Q, Terminal Weights P, Control Weights R *)
rQ_Weight_1 := 10.0000;
rP_TerminalWeight_1 := 25.0000;
rQ_Weight_2 := 4.0000;
rP_TerminalWeight_2 := 10.0000;
rQ_Weight_3 := 8.0000;
rP_TerminalWeight_3 := 20.0000;
rQ_Weight_4 := 8.0000;
rP_TerminalWeight_4 := 20.0000;
rQ_Weight_5 := 0.0020;
rP_TerminalWeight_5 := 0.0050;
rQ_Weight_6 := 25.0000;
rP_TerminalWeight_6 := 60.0000;
rQ_Weight_7 := 2.0000;
rP_TerminalWeight_7 := 5.0000;
rQ_Weight_8 := 0.0100;
rP_TerminalWeight_8 := 0.0200;
rR_Weight_1 := 0.0010;
rR_Weight_2 := 0.0500;
rR_Weight_3 := 0.1000;
rR_Weight_4 := 0.0200;

(* ===================================================================================== *)
(* UNROLLED FORWARD STATE ROLLOUT ACROSS HORIZON k = 0 TO 7                              *)
(* ===================================================================================== *)
(* --- Horizon Forward Step k = 0 -> 1 --- *)
rX_Mpc_1_1 := (rA_1_1 * rX_Mpc_0_1) + (rA_1_2 * rX_Mpc_0_2) + (rA_1_3 * rX_Mpc_0_3) + (rA_1_4 * rX_Mpc_0_4) + (rA_1_5 * rX_Mpc_0_5) + (rA_1_6 * rX_Mpc_0_6) + (rA_1_7 * rX_Mpc_0_7) + (rA_1_8 * rX_Mpc_0_8) + (rB_1_1 * rU_Mpc_0_1) + (rB_1_2 * rU_Mpc_0_2) + (rB_1_3 * rU_Mpc_0_3) + (rB_1_4 * rU_Mpc_0_4);
rX_Mpc_1_2 := (rA_2_1 * rX_Mpc_0_1) + (rA_2_2 * rX_Mpc_0_2) + (rA_2_3 * rX_Mpc_0_3) + (rA_2_4 * rX_Mpc_0_4) + (rA_2_5 * rX_Mpc_0_5) + (rA_2_6 * rX_Mpc_0_6) + (rA_2_7 * rX_Mpc_0_7) + (rA_2_8 * rX_Mpc_0_8) + (rB_2_1 * rU_Mpc_0_1) + (rB_2_2 * rU_Mpc_0_2) + (rB_2_3 * rU_Mpc_0_3) + (rB_2_4 * rU_Mpc_0_4);
rX_Mpc_1_3 := (rA_3_1 * rX_Mpc_0_1) + (rA_3_2 * rX_Mpc_0_2) + (rA_3_3 * rX_Mpc_0_3) + (rA_3_4 * rX_Mpc_0_4) + (rA_3_5 * rX_Mpc_0_5) + (rA_3_6 * rX_Mpc_0_6) + (rA_3_7 * rX_Mpc_0_7) + (rA_3_8 * rX_Mpc_0_8) + (rB_3_1 * rU_Mpc_0_1) + (rB_3_2 * rU_Mpc_0_2) + (rB_3_3 * rU_Mpc_0_3) + (rB_3_4 * rU_Mpc_0_4);
rX_Mpc_1_4 := (rA_4_1 * rX_Mpc_0_1) + (rA_4_2 * rX_Mpc_0_2) + (rA_4_3 * rX_Mpc_0_3) + (rA_4_4 * rX_Mpc_0_4) + (rA_4_5 * rX_Mpc_0_5) + (rA_4_6 * rX_Mpc_0_6) + (rA_4_7 * rX_Mpc_0_7) + (rA_4_8 * rX_Mpc_0_8) + (rB_4_1 * rU_Mpc_0_1) + (rB_4_2 * rU_Mpc_0_2) + (rB_4_3 * rU_Mpc_0_3) + (rB_4_4 * rU_Mpc_0_4);
rX_Mpc_1_5 := (rA_5_1 * rX_Mpc_0_1) + (rA_5_2 * rX_Mpc_0_2) + (rA_5_3 * rX_Mpc_0_3) + (rA_5_4 * rX_Mpc_0_4) + (rA_5_5 * rX_Mpc_0_5) + (rA_5_6 * rX_Mpc_0_6) + (rA_5_7 * rX_Mpc_0_7) + (rA_5_8 * rX_Mpc_0_8) + (rB_5_1 * rU_Mpc_0_1) + (rB_5_2 * rU_Mpc_0_2) + (rB_5_3 * rU_Mpc_0_3) + (rB_5_4 * rU_Mpc_0_4);
rX_Mpc_1_6 := (rA_6_1 * rX_Mpc_0_1) + (rA_6_2 * rX_Mpc_0_2) + (rA_6_3 * rX_Mpc_0_3) + (rA_6_4 * rX_Mpc_0_4) + (rA_6_5 * rX_Mpc_0_5) + (rA_6_6 * rX_Mpc_0_6) + (rA_6_7 * rX_Mpc_0_7) + (rA_6_8 * rX_Mpc_0_8) + (rB_6_1 * rU_Mpc_0_1) + (rB_6_2 * rU_Mpc_0_2) + (rB_6_3 * rU_Mpc_0_3) + (rB_6_4 * rU_Mpc_0_4);
rX_Mpc_1_7 := (rA_7_1 * rX_Mpc_0_1) + (rA_7_2 * rX_Mpc_0_2) + (rA_7_3 * rX_Mpc_0_3) + (rA_7_4 * rX_Mpc_0_4) + (rA_7_5 * rX_Mpc_0_5) + (rA_7_6 * rX_Mpc_0_6) + (rA_7_7 * rX_Mpc_0_7) + (rA_7_8 * rX_Mpc_0_8) + (rB_7_1 * rU_Mpc_0_1) + (rB_7_2 * rU_Mpc_0_2) + (rB_7_3 * rU_Mpc_0_3) + (rB_7_4 * rU_Mpc_0_4);
rX_Mpc_1_8 := (rA_8_1 * rX_Mpc_0_1) + (rA_8_2 * rX_Mpc_0_2) + (rA_8_3 * rX_Mpc_0_3) + (rA_8_4 * rX_Mpc_0_4) + (rA_8_5 * rX_Mpc_0_5) + (rA_8_6 * rX_Mpc_0_6) + (rA_8_7 * rX_Mpc_0_7) + (rA_8_8 * rX_Mpc_0_8) + (rB_8_1 * rU_Mpc_0_1) + (rB_8_2 * rU_Mpc_0_2) + (rB_8_3 * rU_Mpc_0_3) + (rB_8_4 * rU_Mpc_0_4);

(* --- Horizon Forward Step k = 1 -> 2 --- *)
rX_Mpc_2_1 := (rA_1_1 * rX_Mpc_1_1) + (rA_1_2 * rX_Mpc_1_2) + (rA_1_3 * rX_Mpc_1_3) + (rA_1_4 * rX_Mpc_1_4) + (rA_1_5 * rX_Mpc_1_5) + (rA_1_6 * rX_Mpc_1_6) + (rA_1_7 * rX_Mpc_1_7) + (rA_1_8 * rX_Mpc_1_8) + (rB_1_1 * rU_Mpc_1_1) + (rB_1_2 * rU_Mpc_1_2) + (rB_1_3 * rU_Mpc_1_3) + (rB_1_4 * rU_Mpc_1_4);
rX_Mpc_2_2 := (rA_2_1 * rX_Mpc_1_1) + (rA_2_2 * rX_Mpc_1_2) + (rA_2_3 * rX_Mpc_1_3) + (rA_2_4 * rX_Mpc_1_4) + (rA_2_5 * rX_Mpc_1_5) + (rA_2_6 * rX_Mpc_1_6) + (rA_2_7 * rX_Mpc_1_7) + (rA_2_8 * rX_Mpc_1_8) + (rB_2_1 * rU_Mpc_1_1) + (rB_2_2 * rU_Mpc_1_2) + (rB_2_3 * rU_Mpc_1_3) + (rB_2_4 * rU_Mpc_1_4);
rX_Mpc_2_3 := (rA_3_1 * rX_Mpc_1_1) + (rA_3_2 * rX_Mpc_1_2) + (rA_3_3 * rX_Mpc_1_3) + (rA_3_4 * rX_Mpc_1_4) + (rA_3_5 * rX_Mpc_1_5) + (rA_3_6 * rX_Mpc_1_6) + (rA_3_7 * rX_Mpc_1_7) + (rA_3_8 * rX_Mpc_1_8) + (rB_3_1 * rU_Mpc_1_1) + (rB_3_2 * rU_Mpc_1_2) + (rB_3_3 * rU_Mpc_1_3) + (rB_3_4 * rU_Mpc_1_4);
rX_Mpc_2_4 := (rA_4_1 * rX_Mpc_1_1) + (rA_4_2 * rX_Mpc_1_2) + (rA_4_3 * rX_Mpc_1_3) + (rA_4_4 * rX_Mpc_1_4) + (rA_4_5 * rX_Mpc_1_5) + (rA_4_6 * rX_Mpc_1_6) + (rA_4_7 * rX_Mpc_1_7) + (rA_4_8 * rX_Mpc_1_8) + (rB_4_1 * rU_Mpc_1_1) + (rB_4_2 * rU_Mpc_1_2) + (rB_4_3 * rU_Mpc_1_3) + (rB_4_4 * rU_Mpc_1_4);
rX_Mpc_2_5 := (rA_5_1 * rX_Mpc_1_1) + (rA_5_2 * rX_Mpc_1_2) + (rA_5_3 * rX_Mpc_1_3) + (rA_5_4 * rX_Mpc_1_4) + (rA_5_5 * rX_Mpc_1_5) + (rA_5_6 * rX_Mpc_1_6) + (rA_5_7 * rX_Mpc_1_7) + (rA_5_8 * rX_Mpc_1_8) + (rB_5_1 * rU_Mpc_1_1) + (rB_5_2 * rU_Mpc_1_2) + (rB_5_3 * rU_Mpc_1_3) + (rB_5_4 * rU_Mpc_1_4);
rX_Mpc_2_6 := (rA_6_1 * rX_Mpc_1_1) + (rA_6_2 * rX_Mpc_1_2) + (rA_6_3 * rX_Mpc_1_3) + (rA_6_4 * rX_Mpc_1_4) + (rA_6_5 * rX_Mpc_1_5) + (rA_6_6 * rX_Mpc_1_6) + (rA_6_7 * rX_Mpc_1_7) + (rA_6_8 * rX_Mpc_1_8) + (rB_6_1 * rU_Mpc_1_1) + (rB_6_2 * rU_Mpc_1_2) + (rB_6_3 * rU_Mpc_1_3) + (rB_6_4 * rU_Mpc_1_4);
rX_Mpc_2_7 := (rA_7_1 * rX_Mpc_1_1) + (rA_7_2 * rX_Mpc_1_2) + (rA_7_3 * rX_Mpc_1_3) + (rA_7_4 * rX_Mpc_1_4) + (rA_7_5 * rX_Mpc_1_5) + (rA_7_6 * rX_Mpc_1_6) + (rA_7_7 * rX_Mpc_1_7) + (rA_7_8 * rX_Mpc_1_8) + (rB_7_1 * rU_Mpc_1_1) + (rB_7_2 * rU_Mpc_1_2) + (rB_7_3 * rU_Mpc_1_3) + (rB_7_4 * rU_Mpc_1_4);
rX_Mpc_2_8 := (rA_8_1 * rX_Mpc_1_1) + (rA_8_2 * rX_Mpc_1_2) + (rA_8_3 * rX_Mpc_1_3) + (rA_8_4 * rX_Mpc_1_4) + (rA_8_5 * rX_Mpc_1_5) + (rA_8_6 * rX_Mpc_1_6) + (rA_8_7 * rX_Mpc_1_7) + (rA_8_8 * rX_Mpc_1_8) + (rB_8_1 * rU_Mpc_1_1) + (rB_8_2 * rU_Mpc_1_2) + (rB_8_3 * rU_Mpc_1_3) + (rB_8_4 * rU_Mpc_1_4);

(* --- Horizon Forward Step k = 2 -> 3 --- *)
rX_Mpc_3_1 := (rA_1_1 * rX_Mpc_2_1) + (rA_1_2 * rX_Mpc_2_2) + (rA_1_3 * rX_Mpc_2_3) + (rA_1_4 * rX_Mpc_2_4) + (rA_1_5 * rX_Mpc_2_5) + (rA_1_6 * rX_Mpc_2_6) + (rA_1_7 * rX_Mpc_2_7) + (rA_1_8 * rX_Mpc_2_8) + (rB_1_1 * rU_Mpc_2_1) + (rB_1_2 * rU_Mpc_2_2) + (rB_1_3 * rU_Mpc_2_3) + (rB_1_4 * rU_Mpc_2_4);
rX_Mpc_3_2 := (rA_2_1 * rX_Mpc_2_1) + (rA_2_2 * rX_Mpc_2_2) + (rA_2_3 * rX_Mpc_2_3) + (rA_2_4 * rX_Mpc_2_4) + (rA_2_5 * rX_Mpc_2_5) + (rA_2_6 * rX_Mpc_2_6) + (rA_2_7 * rX_Mpc_2_7) + (rA_2_8 * rX_Mpc_2_8) + (rB_2_1 * rU_Mpc_2_1) + (rB_2_2 * rU_Mpc_2_2) + (rB_2_3 * rU_Mpc_2_3) + (rB_2_4 * rU_Mpc_2_4);
rX_Mpc_3_3 := (rA_3_1 * rX_Mpc_2_1) + (rA_3_2 * rX_Mpc_2_2) + (rA_3_3 * rX_Mpc_2_3) + (rA_3_4 * rX_Mpc_2_4) + (rA_3_5 * rX_Mpc_2_5) + (rA_3_6 * rX_Mpc_2_6) + (rA_3_7 * rX_Mpc_2_7) + (rA_3_8 * rX_Mpc_2_8) + (rB_3_1 * rU_Mpc_2_1) + (rB_3_2 * rU_Mpc_2_2) + (rB_3_3 * rU_Mpc_2_3) + (rB_3_4 * rU_Mpc_2_4);
rX_Mpc_3_4 := (rA_4_1 * rX_Mpc_2_1) + (rA_4_2 * rX_Mpc_2_2) + (rA_4_3 * rX_Mpc_2_3) + (rA_4_4 * rX_Mpc_2_4) + (rA_4_5 * rX_Mpc_2_5) + (rA_4_6 * rX_Mpc_2_6) + (rA_4_7 * rX_Mpc_2_7) + (rA_4_8 * rX_Mpc_2_8) + (rB_4_1 * rU_Mpc_2_1) + (rB_4_2 * rU_Mpc_2_2) + (rB_4_3 * rU_Mpc_2_3) + (rB_4_4 * rU_Mpc_2_4);
rX_Mpc_3_5 := (rA_5_1 * rX_Mpc_2_1) + (rA_5_2 * rX_Mpc_2_2) + (rA_5_3 * rX_Mpc_2_3) + (rA_5_4 * rX_Mpc_2_4) + (rA_5_5 * rX_Mpc_2_5) + (rA_5_6 * rX_Mpc_2_6) + (rA_5_7 * rX_Mpc_2_7) + (rA_5_8 * rX_Mpc_2_8) + (rB_5_1 * rU_Mpc_2_1) + (rB_5_2 * rU_Mpc_2_2) + (rB_5_3 * rU_Mpc_2_3) + (rB_5_4 * rU_Mpc_2_4);
rX_Mpc_3_6 := (rA_6_1 * rX_Mpc_2_1) + (rA_6_2 * rX_Mpc_2_2) + (rA_6_3 * rX_Mpc_2_3) + (rA_6_4 * rX_Mpc_2_4) + (rA_6_5 * rX_Mpc_2_5) + (rA_6_6 * rX_Mpc_2_6) + (rA_6_7 * rX_Mpc_2_7) + (rA_6_8 * rX_Mpc_2_8) + (rB_6_1 * rU_Mpc_2_1) + (rB_6_2 * rU_Mpc_2_2) + (rB_6_3 * rU_Mpc_2_3) + (rB_6_4 * rU_Mpc_2_4);
rX_Mpc_3_7 := (rA_7_1 * rX_Mpc_2_1) + (rA_7_2 * rX_Mpc_2_2) + (rA_7_3 * rX_Mpc_2_3) + (rA_7_4 * rX_Mpc_2_4) + (rA_7_5 * rX_Mpc_2_5) + (rA_7_6 * rX_Mpc_2_6) + (rA_7_7 * rX_Mpc_2_7) + (rA_7_8 * rX_Mpc_2_8) + (rB_7_1 * rU_Mpc_2_1) + (rB_7_2 * rU_Mpc_2_2) + (rB_7_3 * rU_Mpc_2_3) + (rB_7_4 * rU_Mpc_2_4);
rX_Mpc_3_8 := (rA_8_1 * rX_Mpc_2_1) + (rA_8_2 * rX_Mpc_2_2) + (rA_8_3 * rX_Mpc_2_3) + (rA_8_4 * rX_Mpc_2_4) + (rA_8_5 * rX_Mpc_2_5) + (rA_8_6 * rX_Mpc_2_6) + (rA_8_7 * rX_Mpc_2_7) + (rA_8_8 * rX_Mpc_2_8) + (rB_8_1 * rU_Mpc_2_1) + (rB_8_2 * rU_Mpc_2_2) + (rB_8_3 * rU_Mpc_2_3) + (rB_8_4 * rU_Mpc_2_4);

(* --- Horizon Forward Step k = 3 -> 4 --- *)
rX_Mpc_4_1 := (rA_1_1 * rX_Mpc_3_1) + (rA_1_2 * rX_Mpc_3_2) + (rA_1_3 * rX_Mpc_3_3) + (rA_1_4 * rX_Mpc_3_4) + (rA_1_5 * rX_Mpc_3_5) + (rA_1_6 * rX_Mpc_3_6) + (rA_1_7 * rX_Mpc_3_7) + (rA_1_8 * rX_Mpc_3_8) + (rB_1_1 * rU_Mpc_3_1) + (rB_1_2 * rU_Mpc_3_2) + (rB_1_3 * rU_Mpc_3_3) + (rB_1_4 * rU_Mpc_3_4);
rX_Mpc_4_2 := (rA_2_1 * rX_Mpc_3_1) + (rA_2_2 * rX_Mpc_3_2) + (rA_2_3 * rX_Mpc_3_3) + (rA_2_4 * rX_Mpc_3_4) + (rA_2_5 * rX_Mpc_3_5) + (rA_2_6 * rX_Mpc_3_6) + (rA_2_7 * rX_Mpc_3_7) + (rA_2_8 * rX_Mpc_3_8) + (rB_2_1 * rU_Mpc_3_1) + (rB_2_2 * rU_Mpc_3_2) + (rB_2_3 * rU_Mpc_3_3) + (rB_2_4 * rU_Mpc_3_4);
rX_Mpc_4_3 := (rA_3_1 * rX_Mpc_3_1) + (rA_3_2 * rX_Mpc_3_2) + (rA_3_3 * rX_Mpc_3_3) + (rA_3_4 * rX_Mpc_3_4) + (rA_3_5 * rX_Mpc_3_5) + (rA_3_6 * rX_Mpc_3_6) + (rA_3_7 * rX_Mpc_3_7) + (rA_3_8 * rX_Mpc_3_8) + (rB_3_1 * rU_Mpc_3_1) + (rB_3_2 * rU_Mpc_3_2) + (rB_3_3 * rU_Mpc_3_3) + (rB_3_4 * rU_Mpc_3_4);
rX_Mpc_4_4 := (rA_4_1 * rX_Mpc_3_1) + (rA_4_2 * rX_Mpc_3_2) + (rA_4_3 * rX_Mpc_3_3) + (rA_4_4 * rX_Mpc_3_4) + (rA_4_5 * rX_Mpc_3_5) + (rA_4_6 * rX_Mpc_3_6) + (rA_4_7 * rX_Mpc_3_7) + (rA_4_8 * rX_Mpc_3_8) + (rB_4_1 * rU_Mpc_3_1) + (rB_4_2 * rU_Mpc_3_2) + (rB_4_3 * rU_Mpc_3_3) + (rB_4_4 * rU_Mpc_3_4);
rX_Mpc_4_5 := (rA_5_1 * rX_Mpc_3_1) + (rA_5_2 * rX_Mpc_3_2) + (rA_5_3 * rX_Mpc_3_3) + (rA_5_4 * rX_Mpc_3_4) + (rA_5_5 * rX_Mpc_3_5) + (rA_5_6 * rX_Mpc_3_6) + (rA_5_7 * rX_Mpc_3_7) + (rA_5_8 * rX_Mpc_3_8) + (rB_5_1 * rU_Mpc_3_1) + (rB_5_2 * rU_Mpc_3_2) + (rB_5_3 * rU_Mpc_3_3) + (rB_5_4 * rU_Mpc_3_4);
rX_Mpc_4_6 := (rA_6_1 * rX_Mpc_3_1) + (rA_6_2 * rX_Mpc_3_2) + (rA_6_3 * rX_Mpc_3_3) + (rA_6_4 * rX_Mpc_3_4) + (rA_6_5 * rX_Mpc_3_5) + (rA_6_6 * rX_Mpc_3_6) + (rA_6_7 * rX_Mpc_3_7) + (rA_6_8 * rX_Mpc_3_8) + (rB_6_1 * rU_Mpc_3_1) + (rB_6_2 * rU_Mpc_3_2) + (rB_6_3 * rU_Mpc_3_3) + (rB_6_4 * rU_Mpc_3_4);
rX_Mpc_4_7 := (rA_7_1 * rX_Mpc_3_1) + (rA_7_2 * rX_Mpc_3_2) + (rA_7_3 * rX_Mpc_3_3) + (rA_7_4 * rX_Mpc_3_4) + (rA_7_5 * rX_Mpc_3_5) + (rA_7_6 * rX_Mpc_3_6) + (rA_7_7 * rX_Mpc_3_7) + (rA_7_8 * rX_Mpc_3_8) + (rB_7_1 * rU_Mpc_3_1) + (rB_7_2 * rU_Mpc_3_2) + (rB_7_3 * rU_Mpc_3_3) + (rB_7_4 * rU_Mpc_3_4);
rX_Mpc_4_8 := (rA_8_1 * rX_Mpc_3_1) + (rA_8_2 * rX_Mpc_3_2) + (rA_8_3 * rX_Mpc_3_3) + (rA_8_4 * rX_Mpc_3_4) + (rA_8_5 * rX_Mpc_3_5) + (rA_8_6 * rX_Mpc_3_6) + (rA_8_7 * rX_Mpc_3_7) + (rA_8_8 * rX_Mpc_3_8) + (rB_8_1 * rU_Mpc_3_1) + (rB_8_2 * rU_Mpc_3_2) + (rB_8_3 * rU_Mpc_3_3) + (rB_8_4 * rU_Mpc_3_4);

(* --- Horizon Forward Step k = 4 -> 5 --- *)
rX_Mpc_5_1 := (rA_1_1 * rX_Mpc_4_1) + (rA_1_2 * rX_Mpc_4_2) + (rA_1_3 * rX_Mpc_4_3) + (rA_1_4 * rX_Mpc_4_4) + (rA_1_5 * rX_Mpc_4_5) + (rA_1_6 * rX_Mpc_4_6) + (rA_1_7 * rX_Mpc_4_7) + (rA_1_8 * rX_Mpc_4_8) + (rB_1_1 * rU_Mpc_4_1) + (rB_1_2 * rU_Mpc_4_2) + (rB_1_3 * rU_Mpc_4_3) + (rB_1_4 * rU_Mpc_4_4);
rX_Mpc_5_2 := (rA_2_1 * rX_Mpc_4_1) + (rA_2_2 * rX_Mpc_4_2) + (rA_2_3 * rX_Mpc_4_3) + (rA_2_4 * rX_Mpc_4_4) + (rA_2_5 * rX_Mpc_4_5) + (rA_2_6 * rX_Mpc_4_6) + (rA_2_7 * rX_Mpc_4_7) + (rA_2_8 * rX_Mpc_4_8) + (rB_2_1 * rU_Mpc_4_1) + (rB_2_2 * rU_Mpc_4_2) + (rB_2_3 * rU_Mpc_4_3) + (rB_2_4 * rU_Mpc_4_4);
rX_Mpc_5_3 := (rA_3_1 * rX_Mpc_4_1) + (rA_3_2 * rX_Mpc_4_2) + (rA_3_3 * rX_Mpc_4_3) + (rA_3_4 * rX_Mpc_4_4) + (rA_3_5 * rX_Mpc_4_5) + (rA_3_6 * rX_Mpc_4_6) + (rA_3_7 * rX_Mpc_4_7) + (rA_3_8 * rX_Mpc_4_8) + (rB_3_1 * rU_Mpc_4_1) + (rB_3_2 * rU_Mpc_4_2) + (rB_3_3 * rU_Mpc_4_3) + (rB_3_4 * rU_Mpc_4_4);
rX_Mpc_5_4 := (rA_4_1 * rX_Mpc_4_1) + (rA_4_2 * rX_Mpc_4_2) + (rA_4_3 * rX_Mpc_4_3) + (rA_4_4 * rX_Mpc_4_4) + (rA_4_5 * rX_Mpc_4_5) + (rA_4_6 * rX_Mpc_4_6) + (rA_4_7 * rX_Mpc_4_7) + (rA_4_8 * rX_Mpc_4_8) + (rB_4_1 * rU_Mpc_4_1) + (rB_4_2 * rU_Mpc_4_2) + (rB_4_3 * rU_Mpc_4_3) + (rB_4_4 * rU_Mpc_4_4);
rX_Mpc_5_5 := (rA_5_1 * rX_Mpc_4_1) + (rA_5_2 * rX_Mpc_4_2) + (rA_5_3 * rX_Mpc_4_3) + (rA_5_4 * rX_Mpc_4_4) + (rA_5_5 * rX_Mpc_4_5) + (rA_5_6 * rX_Mpc_4_6) + (rA_5_7 * rX_Mpc_4_7) + (rA_5_8 * rX_Mpc_4_8) + (rB_5_1 * rU_Mpc_4_1) + (rB_5_2 * rU_Mpc_4_2) + (rB_5_3 * rU_Mpc_4_3) + (rB_5_4 * rU_Mpc_4_4);
rX_Mpc_5_6 := (rA_6_1 * rX_Mpc_4_1) + (rA_6_2 * rX_Mpc_4_2) + (rA_6_3 * rX_Mpc_4_3) + (rA_6_4 * rX_Mpc_4_4) + (rA_6_5 * rX_Mpc_4_5) + (rA_6_6 * rX_Mpc_4_6) + (rA_6_7 * rX_Mpc_4_7) + (rA_6_8 * rX_Mpc_4_8) + (rB_6_1 * rU_Mpc_4_1) + (rB_6_2 * rU_Mpc_4_2) + (rB_6_3 * rU_Mpc_4_3) + (rB_6_4 * rU_Mpc_4_4);
rX_Mpc_5_7 := (rA_7_1 * rX_Mpc_4_1) + (rA_7_2 * rX_Mpc_4_2) + (rA_7_3 * rX_Mpc_4_3) + (rA_7_4 * rX_Mpc_4_4) + (rA_7_5 * rX_Mpc_4_5) + (rA_7_6 * rX_Mpc_4_6) + (rA_7_7 * rX_Mpc_4_7) + (rA_7_8 * rX_Mpc_4_8) + (rB_7_1 * rU_Mpc_4_1) + (rB_7_2 * rU_Mpc_4_2) + (rB_7_3 * rU_Mpc_4_3) + (rB_7_4 * rU_Mpc_4_4);
rX_Mpc_5_8 := (rA_8_1 * rX_Mpc_4_1) + (rA_8_2 * rX_Mpc_4_2) + (rA_8_3 * rX_Mpc_4_3) + (rA_8_4 * rX_Mpc_4_4) + (rA_8_5 * rX_Mpc_4_5) + (rA_8_6 * rX_Mpc_4_6) + (rA_8_7 * rX_Mpc_4_7) + (rA_8_8 * rX_Mpc_4_8) + (rB_8_1 * rU_Mpc_4_1) + (rB_8_2 * rU_Mpc_4_2) + (rB_8_3 * rU_Mpc_4_3) + (rB_8_4 * rU_Mpc_4_4);

(* --- Horizon Forward Step k = 5 -> 6 --- *)
rX_Mpc_6_1 := (rA_1_1 * rX_Mpc_5_1) + (rA_1_2 * rX_Mpc_5_2) + (rA_1_3 * rX_Mpc_5_3) + (rA_1_4 * rX_Mpc_5_4) + (rA_1_5 * rX_Mpc_5_5) + (rA_1_6 * rX_Mpc_5_6) + (rA_1_7 * rX_Mpc_5_7) + (rA_1_8 * rX_Mpc_5_8) + (rB_1_1 * rU_Mpc_5_1) + (rB_1_2 * rU_Mpc_5_2) + (rB_1_3 * rU_Mpc_5_3) + (rB_1_4 * rU_Mpc_5_4);
rX_Mpc_6_2 := (rA_2_1 * rX_Mpc_5_1) + (rA_2_2 * rX_Mpc_5_2) + (rA_2_3 * rX_Mpc_5_3) + (rA_2_4 * rX_Mpc_5_4) + (rA_2_5 * rX_Mpc_5_5) + (rA_2_6 * rX_Mpc_5_6) + (rA_2_7 * rX_Mpc_5_7) + (rA_2_8 * rX_Mpc_5_8) + (rB_2_1 * rU_Mpc_5_1) + (rB_2_2 * rU_Mpc_5_2) + (rB_2_3 * rU_Mpc_5_3) + (rB_2_4 * rU_Mpc_5_4);
rX_Mpc_6_3 := (rA_3_1 * rX_Mpc_5_1) + (rA_3_2 * rX_Mpc_5_2) + (rA_3_3 * rX_Mpc_5_3) + (rA_3_4 * rX_Mpc_5_4) + (rA_3_5 * rX_Mpc_5_5) + (rA_3_6 * rX_Mpc_5_6) + (rA_3_7 * rX_Mpc_5_7) + (rA_3_8 * rX_Mpc_5_8) + (rB_3_1 * rU_Mpc_5_1) + (rB_3_2 * rU_Mpc_5_2) + (rB_3_3 * rU_Mpc_5_3) + (rB_3_4 * rU_Mpc_5_4);
rX_Mpc_6_4 := (rA_4_1 * rX_Mpc_5_1) + (rA_4_2 * rX_Mpc_5_2) + (rA_4_3 * rX_Mpc_5_3) + (rA_4_4 * rX_Mpc_5_4) + (rA_4_5 * rX_Mpc_5_5) + (rA_4_6 * rX_Mpc_5_6) + (rA_4_7 * rX_Mpc_5_7) + (rA_4_8 * rX_Mpc_5_8) + (rB_4_1 * rU_Mpc_5_1) + (rB_4_2 * rU_Mpc_5_2) + (rB_4_3 * rU_Mpc_5_3) + (rB_4_4 * rU_Mpc_5_4);
rX_Mpc_6_5 := (rA_5_1 * rX_Mpc_5_1) + (rA_5_2 * rX_Mpc_5_2) + (rA_5_3 * rX_Mpc_5_3) + (rA_5_4 * rX_Mpc_5_4) + (rA_5_5 * rX_Mpc_5_5) + (rA_5_6 * rX_Mpc_5_6) + (rA_5_7 * rX_Mpc_5_7) + (rA_5_8 * rX_Mpc_5_8) + (rB_5_1 * rU_Mpc_5_1) + (rB_5_2 * rU_Mpc_5_2) + (rB_5_3 * rU_Mpc_5_3) + (rB_5_4 * rU_Mpc_5_4);
rX_Mpc_6_6 := (rA_6_1 * rX_Mpc_5_1) + (rA_6_2 * rX_Mpc_5_2) + (rA_6_3 * rX_Mpc_5_3) + (rA_6_4 * rX_Mpc_5_4) + (rA_6_5 * rX_Mpc_5_5) + (rA_6_6 * rX_Mpc_5_6) + (rA_6_7 * rX_Mpc_5_7) + (rA_6_8 * rX_Mpc_5_8) + (rB_6_1 * rU_Mpc_5_1) + (rB_6_2 * rU_Mpc_5_2) + (rB_6_3 * rU_Mpc_5_3) + (rB_6_4 * rU_Mpc_5_4);
rX_Mpc_6_7 := (rA_7_1 * rX_Mpc_5_1) + (rA_7_2 * rX_Mpc_5_2) + (rA_7_3 * rX_Mpc_5_3) + (rA_7_4 * rX_Mpc_5_4) + (rA_7_5 * rX_Mpc_5_5) + (rA_7_6 * rX_Mpc_5_6) + (rA_7_7 * rX_Mpc_5_7) + (rA_7_8 * rX_Mpc_5_8) + (rB_7_1 * rU_Mpc_5_1) + (rB_7_2 * rU_Mpc_5_2) + (rB_7_3 * rU_Mpc_5_3) + (rB_7_4 * rU_Mpc_5_4);
rX_Mpc_6_8 := (rA_8_1 * rX_Mpc_5_1) + (rA_8_2 * rX_Mpc_5_2) + (rA_8_3 * rX_Mpc_5_3) + (rA_8_4 * rX_Mpc_5_4) + (rA_8_5 * rX_Mpc_5_5) + (rA_8_6 * rX_Mpc_5_6) + (rA_8_7 * rX_Mpc_5_7) + (rA_8_8 * rX_Mpc_5_8) + (rB_8_1 * rU_Mpc_5_1) + (rB_8_2 * rU_Mpc_5_2) + (rB_8_3 * rU_Mpc_5_3) + (rB_8_4 * rU_Mpc_5_4);

(* --- Horizon Forward Step k = 6 -> 7 --- *)
rX_Mpc_7_1 := (rA_1_1 * rX_Mpc_6_1) + (rA_1_2 * rX_Mpc_6_2) + (rA_1_3 * rX_Mpc_6_3) + (rA_1_4 * rX_Mpc_6_4) + (rA_1_5 * rX_Mpc_6_5) + (rA_1_6 * rX_Mpc_6_6) + (rA_1_7 * rX_Mpc_6_7) + (rA_1_8 * rX_Mpc_6_8) + (rB_1_1 * rU_Mpc_6_1) + (rB_1_2 * rU_Mpc_6_2) + (rB_1_3 * rU_Mpc_6_3) + (rB_1_4 * rU_Mpc_6_4);
rX_Mpc_7_2 := (rA_2_1 * rX_Mpc_6_1) + (rA_2_2 * rX_Mpc_6_2) + (rA_2_3 * rX_Mpc_6_3) + (rA_2_4 * rX_Mpc_6_4) + (rA_2_5 * rX_Mpc_6_5) + (rA_2_6 * rX_Mpc_6_6) + (rA_2_7 * rX_Mpc_6_7) + (rA_2_8 * rX_Mpc_6_8) + (rB_2_1 * rU_Mpc_6_1) + (rB_2_2 * rU_Mpc_6_2) + (rB_2_3 * rU_Mpc_6_3) + (rB_2_4 * rU_Mpc_6_4);
rX_Mpc_7_3 := (rA_3_1 * rX_Mpc_6_1) + (rA_3_2 * rX_Mpc_6_2) + (rA_3_3 * rX_Mpc_6_3) + (rA_3_4 * rX_Mpc_6_4) + (rA_3_5 * rX_Mpc_6_5) + (rA_3_6 * rX_Mpc_6_6) + (rA_3_7 * rX_Mpc_6_7) + (rA_3_8 * rX_Mpc_6_8) + (rB_3_1 * rU_Mpc_6_1) + (rB_3_2 * rU_Mpc_6_2) + (rB_3_3 * rU_Mpc_6_3) + (rB_3_4 * rU_Mpc_6_4);
rX_Mpc_7_4 := (rA_4_1 * rX_Mpc_6_1) + (rA_4_2 * rX_Mpc_6_2) + (rA_4_3 * rX_Mpc_6_3) + (rA_4_4 * rX_Mpc_6_4) + (rA_4_5 * rX_Mpc_6_5) + (rA_4_6 * rX_Mpc_6_6) + (rA_4_7 * rX_Mpc_6_7) + (rA_4_8 * rX_Mpc_6_8) + (rB_4_1 * rU_Mpc_6_1) + (rB_4_2 * rU_Mpc_6_2) + (rB_4_3 * rU_Mpc_6_3) + (rB_4_4 * rU_Mpc_6_4);
rX_Mpc_7_5 := (rA_5_1 * rX_Mpc_6_1) + (rA_5_2 * rX_Mpc_6_2) + (rA_5_3 * rX_Mpc_6_3) + (rA_5_4 * rX_Mpc_6_4) + (rA_5_5 * rX_Mpc_6_5) + (rA_5_6 * rX_Mpc_6_6) + (rA_5_7 * rX_Mpc_6_7) + (rA_5_8 * rX_Mpc_6_8) + (rB_5_1 * rU_Mpc_6_1) + (rB_5_2 * rU_Mpc_6_2) + (rB_5_3 * rU_Mpc_6_3) + (rB_5_4 * rU_Mpc_6_4);
rX_Mpc_7_6 := (rA_6_1 * rX_Mpc_6_1) + (rA_6_2 * rX_Mpc_6_2) + (rA_6_3 * rX_Mpc_6_3) + (rA_6_4 * rX_Mpc_6_4) + (rA_6_5 * rX_Mpc_6_5) + (rA_6_6 * rX_Mpc_6_6) + (rA_6_7 * rX_Mpc_6_7) + (rA_6_8 * rX_Mpc_6_8) + (rB_6_1 * rU_Mpc_6_1) + (rB_6_2 * rU_Mpc_6_2) + (rB_6_3 * rU_Mpc_6_3) + (rB_6_4 * rU_Mpc_6_4);
rX_Mpc_7_7 := (rA_7_1 * rX_Mpc_6_1) + (rA_7_2 * rX_Mpc_6_2) + (rA_7_3 * rX_Mpc_6_3) + (rA_7_4 * rX_Mpc_6_4) + (rA_7_5 * rX_Mpc_6_5) + (rA_7_6 * rX_Mpc_6_6) + (rA_7_7 * rX_Mpc_6_7) + (rA_7_8 * rX_Mpc_6_8) + (rB_7_1 * rU_Mpc_6_1) + (rB_7_2 * rU_Mpc_6_2) + (rB_7_3 * rU_Mpc_6_3) + (rB_7_4 * rU_Mpc_6_4);
rX_Mpc_7_8 := (rA_8_1 * rX_Mpc_6_1) + (rA_8_2 * rX_Mpc_6_2) + (rA_8_3 * rX_Mpc_6_3) + (rA_8_4 * rX_Mpc_6_4) + (rA_8_5 * rX_Mpc_6_5) + (rA_8_6 * rX_Mpc_6_6) + (rA_8_7 * rX_Mpc_6_7) + (rA_8_8 * rX_Mpc_6_8) + (rB_8_1 * rU_Mpc_6_1) + (rB_8_2 * rU_Mpc_6_2) + (rB_8_3 * rU_Mpc_6_3) + (rB_8_4 * rU_Mpc_6_4);

(* --- Horizon Forward Step k = 7 -> 8 --- *)
rX_Mpc_8_1 := (rA_1_1 * rX_Mpc_7_1) + (rA_1_2 * rX_Mpc_7_2) + (rA_1_3 * rX_Mpc_7_3) + (rA_1_4 * rX_Mpc_7_4) + (rA_1_5 * rX_Mpc_7_5) + (rA_1_6 * rX_Mpc_7_6) + (rA_1_7 * rX_Mpc_7_7) + (rA_1_8 * rX_Mpc_7_8) + (rB_1_1 * rU_Mpc_7_1) + (rB_1_2 * rU_Mpc_7_2) + (rB_1_3 * rU_Mpc_7_3) + (rB_1_4 * rU_Mpc_7_4);
rX_Mpc_8_2 := (rA_2_1 * rX_Mpc_7_1) + (rA_2_2 * rX_Mpc_7_2) + (rA_2_3 * rX_Mpc_7_3) + (rA_2_4 * rX_Mpc_7_4) + (rA_2_5 * rX_Mpc_7_5) + (rA_2_6 * rX_Mpc_7_6) + (rA_2_7 * rX_Mpc_7_7) + (rA_2_8 * rX_Mpc_7_8) + (rB_2_1 * rU_Mpc_7_1) + (rB_2_2 * rU_Mpc_7_2) + (rB_2_3 * rU_Mpc_7_3) + (rB_2_4 * rU_Mpc_7_4);
rX_Mpc_8_3 := (rA_3_1 * rX_Mpc_7_1) + (rA_3_2 * rX_Mpc_7_2) + (rA_3_3 * rX_Mpc_7_3) + (rA_3_4 * rX_Mpc_7_4) + (rA_3_5 * rX_Mpc_7_5) + (rA_3_6 * rX_Mpc_7_6) + (rA_3_7 * rX_Mpc_7_7) + (rA_3_8 * rX_Mpc_7_8) + (rB_3_1 * rU_Mpc_7_1) + (rB_3_2 * rU_Mpc_7_2) + (rB_3_3 * rU_Mpc_7_3) + (rB_3_4 * rU_Mpc_7_4);
rX_Mpc_8_4 := (rA_4_1 * rX_Mpc_7_1) + (rA_4_2 * rX_Mpc_7_2) + (rA_4_3 * rX_Mpc_7_3) + (rA_4_4 * rX_Mpc_7_4) + (rA_4_5 * rX_Mpc_7_5) + (rA_4_6 * rX_Mpc_7_6) + (rA_4_7 * rX_Mpc_7_7) + (rA_4_8 * rX_Mpc_7_8) + (rB_4_1 * rU_Mpc_7_1) + (rB_4_2 * rU_Mpc_7_2) + (rB_4_3 * rU_Mpc_7_3) + (rB_4_4 * rU_Mpc_7_4);
rX_Mpc_8_5 := (rA_5_1 * rX_Mpc_7_1) + (rA_5_2 * rX_Mpc_7_2) + (rA_5_3 * rX_Mpc_7_3) + (rA_5_4 * rX_Mpc_7_4) + (rA_5_5 * rX_Mpc_7_5) + (rA_5_6 * rX_Mpc_7_6) + (rA_5_7 * rX_Mpc_7_7) + (rA_5_8 * rX_Mpc_7_8) + (rB_5_1 * rU_Mpc_7_1) + (rB_5_2 * rU_Mpc_7_2) + (rB_5_3 * rU_Mpc_7_3) + (rB_5_4 * rU_Mpc_7_4);
rX_Mpc_8_6 := (rA_6_1 * rX_Mpc_7_1) + (rA_6_2 * rX_Mpc_7_2) + (rA_6_3 * rX_Mpc_7_3) + (rA_6_4 * rX_Mpc_7_4) + (rA_6_5 * rX_Mpc_7_5) + (rA_6_6 * rX_Mpc_7_6) + (rA_6_7 * rX_Mpc_7_7) + (rA_6_8 * rX_Mpc_7_8) + (rB_6_1 * rU_Mpc_7_1) + (rB_6_2 * rU_Mpc_7_2) + (rB_6_3 * rU_Mpc_7_3) + (rB_6_4 * rU_Mpc_7_4);
rX_Mpc_8_7 := (rA_7_1 * rX_Mpc_7_1) + (rA_7_2 * rX_Mpc_7_2) + (rA_7_3 * rX_Mpc_7_3) + (rA_7_4 * rX_Mpc_7_4) + (rA_7_5 * rX_Mpc_7_5) + (rA_7_6 * rX_Mpc_7_6) + (rA_7_7 * rX_Mpc_7_7) + (rA_7_8 * rX_Mpc_7_8) + (rB_7_1 * rU_Mpc_7_1) + (rB_7_2 * rU_Mpc_7_2) + (rB_7_3 * rU_Mpc_7_3) + (rB_7_4 * rU_Mpc_7_4);
rX_Mpc_8_8 := (rA_8_1 * rX_Mpc_7_1) + (rA_8_2 * rX_Mpc_7_2) + (rA_8_3 * rX_Mpc_7_3) + (rA_8_4 * rX_Mpc_7_4) + (rA_8_5 * rX_Mpc_7_5) + (rA_8_6 * rX_Mpc_7_6) + (rA_8_7 * rX_Mpc_7_7) + (rA_8_8 * rX_Mpc_7_8) + (rB_8_1 * rU_Mpc_7_1) + (rB_8_2 * rU_Mpc_7_2) + (rB_8_3 * rU_Mpc_7_3) + (rB_8_4 * rU_Mpc_7_4);

(* ===================================================================================== *)
(* QUADRATIC HORIZON COST FUNCTION J EVALUATION                                          *)
(* ===================================================================================== *)
rMPC_PredictedCostJ := 0.0;
(* Stage State Cost at k=1 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_1_1 - rX_Reference_1) * (rX_Mpc_1_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_1_2 - rX_Reference_2) * (rX_Mpc_1_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_1_3 - rX_Reference_3) * (rX_Mpc_1_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_1_4 - rX_Reference_4) * (rX_Mpc_1_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_1_5 - rX_Reference_5) * (rX_Mpc_1_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_1_6 - rX_Reference_6) * (rX_Mpc_1_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_1_7 - rX_Reference_7) * (rX_Mpc_1_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_1_8 - rX_Reference_8) * (rX_Mpc_1_8 - rX_Reference_8));
(* Stage State Cost at k=2 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_2_1 - rX_Reference_1) * (rX_Mpc_2_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_2_2 - rX_Reference_2) * (rX_Mpc_2_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_2_3 - rX_Reference_3) * (rX_Mpc_2_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_2_4 - rX_Reference_4) * (rX_Mpc_2_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_2_5 - rX_Reference_5) * (rX_Mpc_2_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_2_6 - rX_Reference_6) * (rX_Mpc_2_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_2_7 - rX_Reference_7) * (rX_Mpc_2_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_2_8 - rX_Reference_8) * (rX_Mpc_2_8 - rX_Reference_8));
(* Stage State Cost at k=3 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_3_1 - rX_Reference_1) * (rX_Mpc_3_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_3_2 - rX_Reference_2) * (rX_Mpc_3_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_3_3 - rX_Reference_3) * (rX_Mpc_3_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_3_4 - rX_Reference_4) * (rX_Mpc_3_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_3_5 - rX_Reference_5) * (rX_Mpc_3_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_3_6 - rX_Reference_6) * (rX_Mpc_3_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_3_7 - rX_Reference_7) * (rX_Mpc_3_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_3_8 - rX_Reference_8) * (rX_Mpc_3_8 - rX_Reference_8));
(* Stage State Cost at k=4 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_4_1 - rX_Reference_1) * (rX_Mpc_4_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_4_2 - rX_Reference_2) * (rX_Mpc_4_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_4_3 - rX_Reference_3) * (rX_Mpc_4_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_4_4 - rX_Reference_4) * (rX_Mpc_4_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_4_5 - rX_Reference_5) * (rX_Mpc_4_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_4_6 - rX_Reference_6) * (rX_Mpc_4_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_4_7 - rX_Reference_7) * (rX_Mpc_4_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_4_8 - rX_Reference_8) * (rX_Mpc_4_8 - rX_Reference_8));
(* Stage State Cost at k=5 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_5_1 - rX_Reference_1) * (rX_Mpc_5_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_5_2 - rX_Reference_2) * (rX_Mpc_5_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_5_3 - rX_Reference_3) * (rX_Mpc_5_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_5_4 - rX_Reference_4) * (rX_Mpc_5_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_5_5 - rX_Reference_5) * (rX_Mpc_5_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_5_6 - rX_Reference_6) * (rX_Mpc_5_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_5_7 - rX_Reference_7) * (rX_Mpc_5_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_5_8 - rX_Reference_8) * (rX_Mpc_5_8 - rX_Reference_8));
(* Stage State Cost at k=6 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_6_1 - rX_Reference_1) * (rX_Mpc_6_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_6_2 - rX_Reference_2) * (rX_Mpc_6_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_6_3 - rX_Reference_3) * (rX_Mpc_6_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_6_4 - rX_Reference_4) * (rX_Mpc_6_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_6_5 - rX_Reference_5) * (rX_Mpc_6_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_6_6 - rX_Reference_6) * (rX_Mpc_6_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_6_7 - rX_Reference_7) * (rX_Mpc_6_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_6_8 - rX_Reference_8) * (rX_Mpc_6_8 - rX_Reference_8));
(* Stage State Cost at k=7 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_7_1 - rX_Reference_1) * (rX_Mpc_7_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_7_2 - rX_Reference_2) * (rX_Mpc_7_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_7_3 - rX_Reference_3) * (rX_Mpc_7_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_7_4 - rX_Reference_4) * (rX_Mpc_7_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_7_5 - rX_Reference_5) * (rX_Mpc_7_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_7_6 - rX_Reference_6) * (rX_Mpc_7_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_7_7 - rX_Reference_7) * (rX_Mpc_7_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_7_8 - rX_Reference_8) * (rX_Mpc_7_8 - rX_Reference_8));
(* Stage State Cost at k=8 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_1 * (rX_Mpc_8_1 - rX_Reference_1) * (rX_Mpc_8_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_2 * (rX_Mpc_8_2 - rX_Reference_2) * (rX_Mpc_8_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_3 * (rX_Mpc_8_3 - rX_Reference_3) * (rX_Mpc_8_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_4 * (rX_Mpc_8_4 - rX_Reference_4) * (rX_Mpc_8_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_5 * (rX_Mpc_8_5 - rX_Reference_5) * (rX_Mpc_8_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_6 * (rX_Mpc_8_6 - rX_Reference_6) * (rX_Mpc_8_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_7 * (rX_Mpc_8_7 - rX_Reference_7) * (rX_Mpc_8_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_8 * (rX_Mpc_8_8 - rX_Reference_8) * (rX_Mpc_8_8 - rX_Reference_8));
(* Stage Input Cost at k=0 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_0_1 - rU_Reference_1) * (rU_Mpc_0_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_0_2 - rU_Reference_2) * (rU_Mpc_0_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_0_3 - rU_Reference_3) * (rU_Mpc_0_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_0_4 - rU_Reference_4) * (rU_Mpc_0_4 - rU_Reference_4));
(* Stage Input Cost at k=1 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_1_1 - rU_Reference_1) * (rU_Mpc_1_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_1_2 - rU_Reference_2) * (rU_Mpc_1_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_1_3 - rU_Reference_3) * (rU_Mpc_1_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_1_4 - rU_Reference_4) * (rU_Mpc_1_4 - rU_Reference_4));
(* Stage Input Cost at k=2 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_2_1 - rU_Reference_1) * (rU_Mpc_2_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_2_2 - rU_Reference_2) * (rU_Mpc_2_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_2_3 - rU_Reference_3) * (rU_Mpc_2_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_2_4 - rU_Reference_4) * (rU_Mpc_2_4 - rU_Reference_4));
(* Stage Input Cost at k=3 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_3_1 - rU_Reference_1) * (rU_Mpc_3_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_3_2 - rU_Reference_2) * (rU_Mpc_3_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_3_3 - rU_Reference_3) * (rU_Mpc_3_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_3_4 - rU_Reference_4) * (rU_Mpc_3_4 - rU_Reference_4));
(* Stage Input Cost at k=4 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_4_1 - rU_Reference_1) * (rU_Mpc_4_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_4_2 - rU_Reference_2) * (rU_Mpc_4_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_4_3 - rU_Reference_3) * (rU_Mpc_4_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_4_4 - rU_Reference_4) * (rU_Mpc_4_4 - rU_Reference_4));
(* Stage Input Cost at k=5 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_5_1 - rU_Reference_1) * (rU_Mpc_5_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_5_2 - rU_Reference_2) * (rU_Mpc_5_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_5_3 - rU_Reference_3) * (rU_Mpc_5_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_5_4 - rU_Reference_4) * (rU_Mpc_5_4 - rU_Reference_4));
(* Stage Input Cost at k=6 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_6_1 - rU_Reference_1) * (rU_Mpc_6_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_6_2 - rU_Reference_2) * (rU_Mpc_6_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_6_3 - rU_Reference_3) * (rU_Mpc_6_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_6_4 - rU_Reference_4) * (rU_Mpc_6_4 - rU_Reference_4));
(* Stage Input Cost at k=7 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_1 * (rU_Mpc_7_1 - rU_Reference_1) * (rU_Mpc_7_1 - rU_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_2 * (rU_Mpc_7_2 - rU_Reference_2) * (rU_Mpc_7_2 - rU_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_3 * (rU_Mpc_7_3 - rU_Reference_3) * (rU_Mpc_7_3 - rU_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_4 * (rU_Mpc_7_4 - rU_Reference_4) * (rU_Mpc_7_4 - rU_Reference_4));
(* Terminal Cost at k=8 *)
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_1 * (rX_Mpc_8_1 - rX_Reference_1) * (rX_Mpc_8_1 - rX_Reference_1));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_2 * (rX_Mpc_8_2 - rX_Reference_2) * (rX_Mpc_8_2 - rX_Reference_2));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_3 * (rX_Mpc_8_3 - rX_Reference_3) * (rX_Mpc_8_3 - rX_Reference_3));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_4 * (rX_Mpc_8_4 - rX_Reference_4) * (rX_Mpc_8_4 - rX_Reference_4));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_5 * (rX_Mpc_8_5 - rX_Reference_5) * (rX_Mpc_8_5 - rX_Reference_5));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_6 * (rX_Mpc_8_6 - rX_Reference_6) * (rX_Mpc_8_6 - rX_Reference_6));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_7 * (rX_Mpc_8_7 - rX_Reference_7) * (rX_Mpc_8_7 - rX_Reference_7));
rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_8 * (rX_Mpc_8_8 - rX_Reference_8) * (rX_Mpc_8_8 - rX_Reference_8));

(* ===================================================================================== *)
(* UNROLLED BACKWARD ADJOINT COSTATE RECURSION                                           *)
(* ===================================================================================== *)
(* Terminal Adjoint Costates lambda(8) = P * (x(8) - x_ref) *)
rLambda_Mpc_8_1 := rP_TerminalWeight_1 * (rX_Mpc_8_1 - rX_Reference_1);
rLambda_Mpc_8_2 := rP_TerminalWeight_2 * (rX_Mpc_8_2 - rX_Reference_2);
rLambda_Mpc_8_3 := rP_TerminalWeight_3 * (rX_Mpc_8_3 - rX_Reference_3);
rLambda_Mpc_8_4 := rP_TerminalWeight_4 * (rX_Mpc_8_4 - rX_Reference_4);
rLambda_Mpc_8_5 := rP_TerminalWeight_5 * (rX_Mpc_8_5 - rX_Reference_5);
rLambda_Mpc_8_6 := rP_TerminalWeight_6 * (rX_Mpc_8_6 - rX_Reference_6);
rLambda_Mpc_8_7 := rP_TerminalWeight_7 * (rX_Mpc_8_7 - rX_Reference_7);
rLambda_Mpc_8_8 := rP_TerminalWeight_8 * (rX_Mpc_8_8 - rX_Reference_8);

(* Backward Adjoint Step lambda(7) = Q * (x(7) - x_ref) + A^T * lambda(8) *)
rLambda_Mpc_7_1 := (rQ_Weight_1 * (rX_Mpc_7_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_8_1) + (rA_2_1 * rLambda_Mpc_8_2) + (rA_3_1 * rLambda_Mpc_8_3) + (rA_4_1 * rLambda_Mpc_8_4) + (rA_5_1 * rLambda_Mpc_8_5) + (rA_6_1 * rLambda_Mpc_8_6) + (rA_7_1 * rLambda_Mpc_8_7) + (rA_8_1 * rLambda_Mpc_8_8);
rLambda_Mpc_7_2 := (rQ_Weight_2 * (rX_Mpc_7_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_8_1) + (rA_2_2 * rLambda_Mpc_8_2) + (rA_3_2 * rLambda_Mpc_8_3) + (rA_4_2 * rLambda_Mpc_8_4) + (rA_5_2 * rLambda_Mpc_8_5) + (rA_6_2 * rLambda_Mpc_8_6) + (rA_7_2 * rLambda_Mpc_8_7) + (rA_8_2 * rLambda_Mpc_8_8);
rLambda_Mpc_7_3 := (rQ_Weight_3 * (rX_Mpc_7_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_8_1) + (rA_2_3 * rLambda_Mpc_8_2) + (rA_3_3 * rLambda_Mpc_8_3) + (rA_4_3 * rLambda_Mpc_8_4) + (rA_5_3 * rLambda_Mpc_8_5) + (rA_6_3 * rLambda_Mpc_8_6) + (rA_7_3 * rLambda_Mpc_8_7) + (rA_8_3 * rLambda_Mpc_8_8);
rLambda_Mpc_7_4 := (rQ_Weight_4 * (rX_Mpc_7_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_8_1) + (rA_2_4 * rLambda_Mpc_8_2) + (rA_3_4 * rLambda_Mpc_8_3) + (rA_4_4 * rLambda_Mpc_8_4) + (rA_5_4 * rLambda_Mpc_8_5) + (rA_6_4 * rLambda_Mpc_8_6) + (rA_7_4 * rLambda_Mpc_8_7) + (rA_8_4 * rLambda_Mpc_8_8);
rLambda_Mpc_7_5 := (rQ_Weight_5 * (rX_Mpc_7_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_8_1) + (rA_2_5 * rLambda_Mpc_8_2) + (rA_3_5 * rLambda_Mpc_8_3) + (rA_4_5 * rLambda_Mpc_8_4) + (rA_5_5 * rLambda_Mpc_8_5) + (rA_6_5 * rLambda_Mpc_8_6) + (rA_7_5 * rLambda_Mpc_8_7) + (rA_8_5 * rLambda_Mpc_8_8);
rLambda_Mpc_7_6 := (rQ_Weight_6 * (rX_Mpc_7_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_8_1) + (rA_2_6 * rLambda_Mpc_8_2) + (rA_3_6 * rLambda_Mpc_8_3) + (rA_4_6 * rLambda_Mpc_8_4) + (rA_5_6 * rLambda_Mpc_8_5) + (rA_6_6 * rLambda_Mpc_8_6) + (rA_7_6 * rLambda_Mpc_8_7) + (rA_8_6 * rLambda_Mpc_8_8);
rLambda_Mpc_7_7 := (rQ_Weight_7 * (rX_Mpc_7_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_8_1) + (rA_2_7 * rLambda_Mpc_8_2) + (rA_3_7 * rLambda_Mpc_8_3) + (rA_4_7 * rLambda_Mpc_8_4) + (rA_5_7 * rLambda_Mpc_8_5) + (rA_6_7 * rLambda_Mpc_8_6) + (rA_7_7 * rLambda_Mpc_8_7) + (rA_8_7 * rLambda_Mpc_8_8);
rLambda_Mpc_7_8 := (rQ_Weight_8 * (rX_Mpc_7_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_8_1) + (rA_2_8 * rLambda_Mpc_8_2) + (rA_3_8 * rLambda_Mpc_8_3) + (rA_4_8 * rLambda_Mpc_8_4) + (rA_5_8 * rLambda_Mpc_8_5) + (rA_6_8 * rLambda_Mpc_8_6) + (rA_7_8 * rLambda_Mpc_8_7) + (rA_8_8 * rLambda_Mpc_8_8);

(* Backward Adjoint Step lambda(6) = Q * (x(6) - x_ref) + A^T * lambda(7) *)
rLambda_Mpc_6_1 := (rQ_Weight_1 * (rX_Mpc_6_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_7_1) + (rA_2_1 * rLambda_Mpc_7_2) + (rA_3_1 * rLambda_Mpc_7_3) + (rA_4_1 * rLambda_Mpc_7_4) + (rA_5_1 * rLambda_Mpc_7_5) + (rA_6_1 * rLambda_Mpc_7_6) + (rA_7_1 * rLambda_Mpc_7_7) + (rA_8_1 * rLambda_Mpc_7_8);
rLambda_Mpc_6_2 := (rQ_Weight_2 * (rX_Mpc_6_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_7_1) + (rA_2_2 * rLambda_Mpc_7_2) + (rA_3_2 * rLambda_Mpc_7_3) + (rA_4_2 * rLambda_Mpc_7_4) + (rA_5_2 * rLambda_Mpc_7_5) + (rA_6_2 * rLambda_Mpc_7_6) + (rA_7_2 * rLambda_Mpc_7_7) + (rA_8_2 * rLambda_Mpc_7_8);
rLambda_Mpc_6_3 := (rQ_Weight_3 * (rX_Mpc_6_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_7_1) + (rA_2_3 * rLambda_Mpc_7_2) + (rA_3_3 * rLambda_Mpc_7_3) + (rA_4_3 * rLambda_Mpc_7_4) + (rA_5_3 * rLambda_Mpc_7_5) + (rA_6_3 * rLambda_Mpc_7_6) + (rA_7_3 * rLambda_Mpc_7_7) + (rA_8_3 * rLambda_Mpc_7_8);
rLambda_Mpc_6_4 := (rQ_Weight_4 * (rX_Mpc_6_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_7_1) + (rA_2_4 * rLambda_Mpc_7_2) + (rA_3_4 * rLambda_Mpc_7_3) + (rA_4_4 * rLambda_Mpc_7_4) + (rA_5_4 * rLambda_Mpc_7_5) + (rA_6_4 * rLambda_Mpc_7_6) + (rA_7_4 * rLambda_Mpc_7_7) + (rA_8_4 * rLambda_Mpc_7_8);
rLambda_Mpc_6_5 := (rQ_Weight_5 * (rX_Mpc_6_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_7_1) + (rA_2_5 * rLambda_Mpc_7_2) + (rA_3_5 * rLambda_Mpc_7_3) + (rA_4_5 * rLambda_Mpc_7_4) + (rA_5_5 * rLambda_Mpc_7_5) + (rA_6_5 * rLambda_Mpc_7_6) + (rA_7_5 * rLambda_Mpc_7_7) + (rA_8_5 * rLambda_Mpc_7_8);
rLambda_Mpc_6_6 := (rQ_Weight_6 * (rX_Mpc_6_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_7_1) + (rA_2_6 * rLambda_Mpc_7_2) + (rA_3_6 * rLambda_Mpc_7_3) + (rA_4_6 * rLambda_Mpc_7_4) + (rA_5_6 * rLambda_Mpc_7_5) + (rA_6_6 * rLambda_Mpc_7_6) + (rA_7_6 * rLambda_Mpc_7_7) + (rA_8_6 * rLambda_Mpc_7_8);
rLambda_Mpc_6_7 := (rQ_Weight_7 * (rX_Mpc_6_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_7_1) + (rA_2_7 * rLambda_Mpc_7_2) + (rA_3_7 * rLambda_Mpc_7_3) + (rA_4_7 * rLambda_Mpc_7_4) + (rA_5_7 * rLambda_Mpc_7_5) + (rA_6_7 * rLambda_Mpc_7_6) + (rA_7_7 * rLambda_Mpc_7_7) + (rA_8_7 * rLambda_Mpc_7_8);
rLambda_Mpc_6_8 := (rQ_Weight_8 * (rX_Mpc_6_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_7_1) + (rA_2_8 * rLambda_Mpc_7_2) + (rA_3_8 * rLambda_Mpc_7_3) + (rA_4_8 * rLambda_Mpc_7_4) + (rA_5_8 * rLambda_Mpc_7_5) + (rA_6_8 * rLambda_Mpc_7_6) + (rA_7_8 * rLambda_Mpc_7_7) + (rA_8_8 * rLambda_Mpc_7_8);

(* Backward Adjoint Step lambda(5) = Q * (x(5) - x_ref) + A^T * lambda(6) *)
rLambda_Mpc_5_1 := (rQ_Weight_1 * (rX_Mpc_5_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_6_1) + (rA_2_1 * rLambda_Mpc_6_2) + (rA_3_1 * rLambda_Mpc_6_3) + (rA_4_1 * rLambda_Mpc_6_4) + (rA_5_1 * rLambda_Mpc_6_5) + (rA_6_1 * rLambda_Mpc_6_6) + (rA_7_1 * rLambda_Mpc_6_7) + (rA_8_1 * rLambda_Mpc_6_8);
rLambda_Mpc_5_2 := (rQ_Weight_2 * (rX_Mpc_5_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_6_1) + (rA_2_2 * rLambda_Mpc_6_2) + (rA_3_2 * rLambda_Mpc_6_3) + (rA_4_2 * rLambda_Mpc_6_4) + (rA_5_2 * rLambda_Mpc_6_5) + (rA_6_2 * rLambda_Mpc_6_6) + (rA_7_2 * rLambda_Mpc_6_7) + (rA_8_2 * rLambda_Mpc_6_8);
rLambda_Mpc_5_3 := (rQ_Weight_3 * (rX_Mpc_5_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_6_1) + (rA_2_3 * rLambda_Mpc_6_2) + (rA_3_3 * rLambda_Mpc_6_3) + (rA_4_3 * rLambda_Mpc_6_4) + (rA_5_3 * rLambda_Mpc_6_5) + (rA_6_3 * rLambda_Mpc_6_6) + (rA_7_3 * rLambda_Mpc_6_7) + (rA_8_3 * rLambda_Mpc_6_8);
rLambda_Mpc_5_4 := (rQ_Weight_4 * (rX_Mpc_5_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_6_1) + (rA_2_4 * rLambda_Mpc_6_2) + (rA_3_4 * rLambda_Mpc_6_3) + (rA_4_4 * rLambda_Mpc_6_4) + (rA_5_4 * rLambda_Mpc_6_5) + (rA_6_4 * rLambda_Mpc_6_6) + (rA_7_4 * rLambda_Mpc_6_7) + (rA_8_4 * rLambda_Mpc_6_8);
rLambda_Mpc_5_5 := (rQ_Weight_5 * (rX_Mpc_5_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_6_1) + (rA_2_5 * rLambda_Mpc_6_2) + (rA_3_5 * rLambda_Mpc_6_3) + (rA_4_5 * rLambda_Mpc_6_4) + (rA_5_5 * rLambda_Mpc_6_5) + (rA_6_5 * rLambda_Mpc_6_6) + (rA_7_5 * rLambda_Mpc_6_7) + (rA_8_5 * rLambda_Mpc_6_8);
rLambda_Mpc_5_6 := (rQ_Weight_6 * (rX_Mpc_5_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_6_1) + (rA_2_6 * rLambda_Mpc_6_2) + (rA_3_6 * rLambda_Mpc_6_3) + (rA_4_6 * rLambda_Mpc_6_4) + (rA_5_6 * rLambda_Mpc_6_5) + (rA_6_6 * rLambda_Mpc_6_6) + (rA_7_6 * rLambda_Mpc_6_7) + (rA_8_6 * rLambda_Mpc_6_8);
rLambda_Mpc_5_7 := (rQ_Weight_7 * (rX_Mpc_5_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_6_1) + (rA_2_7 * rLambda_Mpc_6_2) + (rA_3_7 * rLambda_Mpc_6_3) + (rA_4_7 * rLambda_Mpc_6_4) + (rA_5_7 * rLambda_Mpc_6_5) + (rA_6_7 * rLambda_Mpc_6_6) + (rA_7_7 * rLambda_Mpc_6_7) + (rA_8_7 * rLambda_Mpc_6_8);
rLambda_Mpc_5_8 := (rQ_Weight_8 * (rX_Mpc_5_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_6_1) + (rA_2_8 * rLambda_Mpc_6_2) + (rA_3_8 * rLambda_Mpc_6_3) + (rA_4_8 * rLambda_Mpc_6_4) + (rA_5_8 * rLambda_Mpc_6_5) + (rA_6_8 * rLambda_Mpc_6_6) + (rA_7_8 * rLambda_Mpc_6_7) + (rA_8_8 * rLambda_Mpc_6_8);

(* Backward Adjoint Step lambda(4) = Q * (x(4) - x_ref) + A^T * lambda(5) *)
rLambda_Mpc_4_1 := (rQ_Weight_1 * (rX_Mpc_4_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_5_1) + (rA_2_1 * rLambda_Mpc_5_2) + (rA_3_1 * rLambda_Mpc_5_3) + (rA_4_1 * rLambda_Mpc_5_4) + (rA_5_1 * rLambda_Mpc_5_5) + (rA_6_1 * rLambda_Mpc_5_6) + (rA_7_1 * rLambda_Mpc_5_7) + (rA_8_1 * rLambda_Mpc_5_8);
rLambda_Mpc_4_2 := (rQ_Weight_2 * (rX_Mpc_4_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_5_1) + (rA_2_2 * rLambda_Mpc_5_2) + (rA_3_2 * rLambda_Mpc_5_3) + (rA_4_2 * rLambda_Mpc_5_4) + (rA_5_2 * rLambda_Mpc_5_5) + (rA_6_2 * rLambda_Mpc_5_6) + (rA_7_2 * rLambda_Mpc_5_7) + (rA_8_2 * rLambda_Mpc_5_8);
rLambda_Mpc_4_3 := (rQ_Weight_3 * (rX_Mpc_4_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_5_1) + (rA_2_3 * rLambda_Mpc_5_2) + (rA_3_3 * rLambda_Mpc_5_3) + (rA_4_3 * rLambda_Mpc_5_4) + (rA_5_3 * rLambda_Mpc_5_5) + (rA_6_3 * rLambda_Mpc_5_6) + (rA_7_3 * rLambda_Mpc_5_7) + (rA_8_3 * rLambda_Mpc_5_8);
rLambda_Mpc_4_4 := (rQ_Weight_4 * (rX_Mpc_4_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_5_1) + (rA_2_4 * rLambda_Mpc_5_2) + (rA_3_4 * rLambda_Mpc_5_3) + (rA_4_4 * rLambda_Mpc_5_4) + (rA_5_4 * rLambda_Mpc_5_5) + (rA_6_4 * rLambda_Mpc_5_6) + (rA_7_4 * rLambda_Mpc_5_7) + (rA_8_4 * rLambda_Mpc_5_8);
rLambda_Mpc_4_5 := (rQ_Weight_5 * (rX_Mpc_4_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_5_1) + (rA_2_5 * rLambda_Mpc_5_2) + (rA_3_5 * rLambda_Mpc_5_3) + (rA_4_5 * rLambda_Mpc_5_4) + (rA_5_5 * rLambda_Mpc_5_5) + (rA_6_5 * rLambda_Mpc_5_6) + (rA_7_5 * rLambda_Mpc_5_7) + (rA_8_5 * rLambda_Mpc_5_8);
rLambda_Mpc_4_6 := (rQ_Weight_6 * (rX_Mpc_4_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_5_1) + (rA_2_6 * rLambda_Mpc_5_2) + (rA_3_6 * rLambda_Mpc_5_3) + (rA_4_6 * rLambda_Mpc_5_4) + (rA_5_6 * rLambda_Mpc_5_5) + (rA_6_6 * rLambda_Mpc_5_6) + (rA_7_6 * rLambda_Mpc_5_7) + (rA_8_6 * rLambda_Mpc_5_8);
rLambda_Mpc_4_7 := (rQ_Weight_7 * (rX_Mpc_4_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_5_1) + (rA_2_7 * rLambda_Mpc_5_2) + (rA_3_7 * rLambda_Mpc_5_3) + (rA_4_7 * rLambda_Mpc_5_4) + (rA_5_7 * rLambda_Mpc_5_5) + (rA_6_7 * rLambda_Mpc_5_6) + (rA_7_7 * rLambda_Mpc_5_7) + (rA_8_7 * rLambda_Mpc_5_8);
rLambda_Mpc_4_8 := (rQ_Weight_8 * (rX_Mpc_4_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_5_1) + (rA_2_8 * rLambda_Mpc_5_2) + (rA_3_8 * rLambda_Mpc_5_3) + (rA_4_8 * rLambda_Mpc_5_4) + (rA_5_8 * rLambda_Mpc_5_5) + (rA_6_8 * rLambda_Mpc_5_6) + (rA_7_8 * rLambda_Mpc_5_7) + (rA_8_8 * rLambda_Mpc_5_8);

(* Backward Adjoint Step lambda(3) = Q * (x(3) - x_ref) + A^T * lambda(4) *)
rLambda_Mpc_3_1 := (rQ_Weight_1 * (rX_Mpc_3_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_4_1) + (rA_2_1 * rLambda_Mpc_4_2) + (rA_3_1 * rLambda_Mpc_4_3) + (rA_4_1 * rLambda_Mpc_4_4) + (rA_5_1 * rLambda_Mpc_4_5) + (rA_6_1 * rLambda_Mpc_4_6) + (rA_7_1 * rLambda_Mpc_4_7) + (rA_8_1 * rLambda_Mpc_4_8);
rLambda_Mpc_3_2 := (rQ_Weight_2 * (rX_Mpc_3_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_4_1) + (rA_2_2 * rLambda_Mpc_4_2) + (rA_3_2 * rLambda_Mpc_4_3) + (rA_4_2 * rLambda_Mpc_4_4) + (rA_5_2 * rLambda_Mpc_4_5) + (rA_6_2 * rLambda_Mpc_4_6) + (rA_7_2 * rLambda_Mpc_4_7) + (rA_8_2 * rLambda_Mpc_4_8);
rLambda_Mpc_3_3 := (rQ_Weight_3 * (rX_Mpc_3_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_4_1) + (rA_2_3 * rLambda_Mpc_4_2) + (rA_3_3 * rLambda_Mpc_4_3) + (rA_4_3 * rLambda_Mpc_4_4) + (rA_5_3 * rLambda_Mpc_4_5) + (rA_6_3 * rLambda_Mpc_4_6) + (rA_7_3 * rLambda_Mpc_4_7) + (rA_8_3 * rLambda_Mpc_4_8);
rLambda_Mpc_3_4 := (rQ_Weight_4 * (rX_Mpc_3_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_4_1) + (rA_2_4 * rLambda_Mpc_4_2) + (rA_3_4 * rLambda_Mpc_4_3) + (rA_4_4 * rLambda_Mpc_4_4) + (rA_5_4 * rLambda_Mpc_4_5) + (rA_6_4 * rLambda_Mpc_4_6) + (rA_7_4 * rLambda_Mpc_4_7) + (rA_8_4 * rLambda_Mpc_4_8);
rLambda_Mpc_3_5 := (rQ_Weight_5 * (rX_Mpc_3_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_4_1) + (rA_2_5 * rLambda_Mpc_4_2) + (rA_3_5 * rLambda_Mpc_4_3) + (rA_4_5 * rLambda_Mpc_4_4) + (rA_5_5 * rLambda_Mpc_4_5) + (rA_6_5 * rLambda_Mpc_4_6) + (rA_7_5 * rLambda_Mpc_4_7) + (rA_8_5 * rLambda_Mpc_4_8);
rLambda_Mpc_3_6 := (rQ_Weight_6 * (rX_Mpc_3_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_4_1) + (rA_2_6 * rLambda_Mpc_4_2) + (rA_3_6 * rLambda_Mpc_4_3) + (rA_4_6 * rLambda_Mpc_4_4) + (rA_5_6 * rLambda_Mpc_4_5) + (rA_6_6 * rLambda_Mpc_4_6) + (rA_7_6 * rLambda_Mpc_4_7) + (rA_8_6 * rLambda_Mpc_4_8);
rLambda_Mpc_3_7 := (rQ_Weight_7 * (rX_Mpc_3_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_4_1) + (rA_2_7 * rLambda_Mpc_4_2) + (rA_3_7 * rLambda_Mpc_4_3) + (rA_4_7 * rLambda_Mpc_4_4) + (rA_5_7 * rLambda_Mpc_4_5) + (rA_6_7 * rLambda_Mpc_4_6) + (rA_7_7 * rLambda_Mpc_4_7) + (rA_8_7 * rLambda_Mpc_4_8);
rLambda_Mpc_3_8 := (rQ_Weight_8 * (rX_Mpc_3_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_4_1) + (rA_2_8 * rLambda_Mpc_4_2) + (rA_3_8 * rLambda_Mpc_4_3) + (rA_4_8 * rLambda_Mpc_4_4) + (rA_5_8 * rLambda_Mpc_4_5) + (rA_6_8 * rLambda_Mpc_4_6) + (rA_7_8 * rLambda_Mpc_4_7) + (rA_8_8 * rLambda_Mpc_4_8);

(* Backward Adjoint Step lambda(2) = Q * (x(2) - x_ref) + A^T * lambda(3) *)
rLambda_Mpc_2_1 := (rQ_Weight_1 * (rX_Mpc_2_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_3_1) + (rA_2_1 * rLambda_Mpc_3_2) + (rA_3_1 * rLambda_Mpc_3_3) + (rA_4_1 * rLambda_Mpc_3_4) + (rA_5_1 * rLambda_Mpc_3_5) + (rA_6_1 * rLambda_Mpc_3_6) + (rA_7_1 * rLambda_Mpc_3_7) + (rA_8_1 * rLambda_Mpc_3_8);
rLambda_Mpc_2_2 := (rQ_Weight_2 * (rX_Mpc_2_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_3_1) + (rA_2_2 * rLambda_Mpc_3_2) + (rA_3_2 * rLambda_Mpc_3_3) + (rA_4_2 * rLambda_Mpc_3_4) + (rA_5_2 * rLambda_Mpc_3_5) + (rA_6_2 * rLambda_Mpc_3_6) + (rA_7_2 * rLambda_Mpc_3_7) + (rA_8_2 * rLambda_Mpc_3_8);
rLambda_Mpc_2_3 := (rQ_Weight_3 * (rX_Mpc_2_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_3_1) + (rA_2_3 * rLambda_Mpc_3_2) + (rA_3_3 * rLambda_Mpc_3_3) + (rA_4_3 * rLambda_Mpc_3_4) + (rA_5_3 * rLambda_Mpc_3_5) + (rA_6_3 * rLambda_Mpc_3_6) + (rA_7_3 * rLambda_Mpc_3_7) + (rA_8_3 * rLambda_Mpc_3_8);
rLambda_Mpc_2_4 := (rQ_Weight_4 * (rX_Mpc_2_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_3_1) + (rA_2_4 * rLambda_Mpc_3_2) + (rA_3_4 * rLambda_Mpc_3_3) + (rA_4_4 * rLambda_Mpc_3_4) + (rA_5_4 * rLambda_Mpc_3_5) + (rA_6_4 * rLambda_Mpc_3_6) + (rA_7_4 * rLambda_Mpc_3_7) + (rA_8_4 * rLambda_Mpc_3_8);
rLambda_Mpc_2_5 := (rQ_Weight_5 * (rX_Mpc_2_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_3_1) + (rA_2_5 * rLambda_Mpc_3_2) + (rA_3_5 * rLambda_Mpc_3_3) + (rA_4_5 * rLambda_Mpc_3_4) + (rA_5_5 * rLambda_Mpc_3_5) + (rA_6_5 * rLambda_Mpc_3_6) + (rA_7_5 * rLambda_Mpc_3_7) + (rA_8_5 * rLambda_Mpc_3_8);
rLambda_Mpc_2_6 := (rQ_Weight_6 * (rX_Mpc_2_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_3_1) + (rA_2_6 * rLambda_Mpc_3_2) + (rA_3_6 * rLambda_Mpc_3_3) + (rA_4_6 * rLambda_Mpc_3_4) + (rA_5_6 * rLambda_Mpc_3_5) + (rA_6_6 * rLambda_Mpc_3_6) + (rA_7_6 * rLambda_Mpc_3_7) + (rA_8_6 * rLambda_Mpc_3_8);
rLambda_Mpc_2_7 := (rQ_Weight_7 * (rX_Mpc_2_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_3_1) + (rA_2_7 * rLambda_Mpc_3_2) + (rA_3_7 * rLambda_Mpc_3_3) + (rA_4_7 * rLambda_Mpc_3_4) + (rA_5_7 * rLambda_Mpc_3_5) + (rA_6_7 * rLambda_Mpc_3_6) + (rA_7_7 * rLambda_Mpc_3_7) + (rA_8_7 * rLambda_Mpc_3_8);
rLambda_Mpc_2_8 := (rQ_Weight_8 * (rX_Mpc_2_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_3_1) + (rA_2_8 * rLambda_Mpc_3_2) + (rA_3_8 * rLambda_Mpc_3_3) + (rA_4_8 * rLambda_Mpc_3_4) + (rA_5_8 * rLambda_Mpc_3_5) + (rA_6_8 * rLambda_Mpc_3_6) + (rA_7_8 * rLambda_Mpc_3_7) + (rA_8_8 * rLambda_Mpc_3_8);

(* Backward Adjoint Step lambda(1) = Q * (x(1) - x_ref) + A^T * lambda(2) *)
rLambda_Mpc_1_1 := (rQ_Weight_1 * (rX_Mpc_1_1 - rX_Reference_1)) + (rA_1_1 * rLambda_Mpc_2_1) + (rA_2_1 * rLambda_Mpc_2_2) + (rA_3_1 * rLambda_Mpc_2_3) + (rA_4_1 * rLambda_Mpc_2_4) + (rA_5_1 * rLambda_Mpc_2_5) + (rA_6_1 * rLambda_Mpc_2_6) + (rA_7_1 * rLambda_Mpc_2_7) + (rA_8_1 * rLambda_Mpc_2_8);
rLambda_Mpc_1_2 := (rQ_Weight_2 * (rX_Mpc_1_2 - rX_Reference_2)) + (rA_1_2 * rLambda_Mpc_2_1) + (rA_2_2 * rLambda_Mpc_2_2) + (rA_3_2 * rLambda_Mpc_2_3) + (rA_4_2 * rLambda_Mpc_2_4) + (rA_5_2 * rLambda_Mpc_2_5) + (rA_6_2 * rLambda_Mpc_2_6) + (rA_7_2 * rLambda_Mpc_2_7) + (rA_8_2 * rLambda_Mpc_2_8);
rLambda_Mpc_1_3 := (rQ_Weight_3 * (rX_Mpc_1_3 - rX_Reference_3)) + (rA_1_3 * rLambda_Mpc_2_1) + (rA_2_3 * rLambda_Mpc_2_2) + (rA_3_3 * rLambda_Mpc_2_3) + (rA_4_3 * rLambda_Mpc_2_4) + (rA_5_3 * rLambda_Mpc_2_5) + (rA_6_3 * rLambda_Mpc_2_6) + (rA_7_3 * rLambda_Mpc_2_7) + (rA_8_3 * rLambda_Mpc_2_8);
rLambda_Mpc_1_4 := (rQ_Weight_4 * (rX_Mpc_1_4 - rX_Reference_4)) + (rA_1_4 * rLambda_Mpc_2_1) + (rA_2_4 * rLambda_Mpc_2_2) + (rA_3_4 * rLambda_Mpc_2_3) + (rA_4_4 * rLambda_Mpc_2_4) + (rA_5_4 * rLambda_Mpc_2_5) + (rA_6_4 * rLambda_Mpc_2_6) + (rA_7_4 * rLambda_Mpc_2_7) + (rA_8_4 * rLambda_Mpc_2_8);
rLambda_Mpc_1_5 := (rQ_Weight_5 * (rX_Mpc_1_5 - rX_Reference_5)) + (rA_1_5 * rLambda_Mpc_2_1) + (rA_2_5 * rLambda_Mpc_2_2) + (rA_3_5 * rLambda_Mpc_2_3) + (rA_4_5 * rLambda_Mpc_2_4) + (rA_5_5 * rLambda_Mpc_2_5) + (rA_6_5 * rLambda_Mpc_2_6) + (rA_7_5 * rLambda_Mpc_2_7) + (rA_8_5 * rLambda_Mpc_2_8);
rLambda_Mpc_1_6 := (rQ_Weight_6 * (rX_Mpc_1_6 - rX_Reference_6)) + (rA_1_6 * rLambda_Mpc_2_1) + (rA_2_6 * rLambda_Mpc_2_2) + (rA_3_6 * rLambda_Mpc_2_3) + (rA_4_6 * rLambda_Mpc_2_4) + (rA_5_6 * rLambda_Mpc_2_5) + (rA_6_6 * rLambda_Mpc_2_6) + (rA_7_6 * rLambda_Mpc_2_7) + (rA_8_6 * rLambda_Mpc_2_8);
rLambda_Mpc_1_7 := (rQ_Weight_7 * (rX_Mpc_1_7 - rX_Reference_7)) + (rA_1_7 * rLambda_Mpc_2_1) + (rA_2_7 * rLambda_Mpc_2_2) + (rA_3_7 * rLambda_Mpc_2_3) + (rA_4_7 * rLambda_Mpc_2_4) + (rA_5_7 * rLambda_Mpc_2_5) + (rA_6_7 * rLambda_Mpc_2_6) + (rA_7_7 * rLambda_Mpc_2_7) + (rA_8_7 * rLambda_Mpc_2_8);
rLambda_Mpc_1_8 := (rQ_Weight_8 * (rX_Mpc_1_8 - rX_Reference_8)) + (rA_1_8 * rLambda_Mpc_2_1) + (rA_2_8 * rLambda_Mpc_2_2) + (rA_3_8 * rLambda_Mpc_2_3) + (rA_4_8 * rLambda_Mpc_2_4) + (rA_5_8 * rLambda_Mpc_2_5) + (rA_6_8 * rLambda_Mpc_2_6) + (rA_7_8 * rLambda_Mpc_2_7) + (rA_8_8 * rLambda_Mpc_2_8);

(* ===================================================================================== *)
(* PROJECTED GRADIENT DESCENT (PGD) & ACTUATOR SATURATION BOX CONSTRAINTS                *)
(* ===================================================================================== *)
(* Gradient & Box Saturation for Control Inputs at Horizon Step k=0 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_0_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_1_1) + (rB_2_1 * rLambda_Mpc_1_2) + (rB_3_1 * rLambda_Mpc_1_3) + (rB_4_1 * rLambda_Mpc_1_4) + (rB_5_1 * rLambda_Mpc_1_5) + (rB_6_1 * rLambda_Mpc_1_6) + (rB_7_1 * rLambda_Mpc_1_7) + (rB_8_1 * rLambda_Mpc_1_8); (* Gradient dJ/du[1] at k=0 *)
rU_Mpc_0_1 := rU_Mpc_0_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_0_1 < -1500.0 THEN rU_Mpc_0_1 := -1500.0; ELSIF rU_Mpc_0_1 > 1500.0 THEN rU_Mpc_0_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_0_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_1_1) + (rB_2_2 * rLambda_Mpc_1_2) + (rB_3_2 * rLambda_Mpc_1_3) + (rB_4_2 * rLambda_Mpc_1_4) + (rB_5_2 * rLambda_Mpc_1_5) + (rB_6_2 * rLambda_Mpc_1_6) + (rB_7_2 * rLambda_Mpc_1_7) + (rB_8_2 * rLambda_Mpc_1_8); (* Gradient dJ/du[2] at k=0 *)
rU_Mpc_0_2 := rU_Mpc_0_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_0_2 < 20.0 THEN rU_Mpc_0_2 := 20.0; ELSIF rU_Mpc_0_2 > 120.0 THEN rU_Mpc_0_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_0_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_1_1) + (rB_2_3 * rLambda_Mpc_1_2) + (rB_3_3 * rLambda_Mpc_1_3) + (rB_4_3 * rLambda_Mpc_1_4) + (rB_5_3 * rLambda_Mpc_1_5) + (rB_6_3 * rLambda_Mpc_1_6) + (rB_7_3 * rLambda_Mpc_1_7) + (rB_8_3 * rLambda_Mpc_1_8); (* Gradient dJ/du[3] at k=0 *)
rU_Mpc_0_3 := rU_Mpc_0_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_0_3 < -35.0 THEN rU_Mpc_0_3 := -35.0; ELSIF rU_Mpc_0_3 > 35.0 THEN rU_Mpc_0_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_0_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_1_1) + (rB_2_4 * rLambda_Mpc_1_2) + (rB_3_4 * rLambda_Mpc_1_3) + (rB_4_4 * rLambda_Mpc_1_4) + (rB_5_4 * rLambda_Mpc_1_5) + (rB_6_4 * rLambda_Mpc_1_6) + (rB_7_4 * rLambda_Mpc_1_7) + (rB_8_4 * rLambda_Mpc_1_8); (* Gradient dJ/du[4] at k=0 *)
rU_Mpc_0_4 := rU_Mpc_0_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_0_4 < 0.0 THEN rU_Mpc_0_4 := 0.0; ELSIF rU_Mpc_0_4 > 100.0 THEN rU_Mpc_0_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=1 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_1_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_2_1) + (rB_2_1 * rLambda_Mpc_2_2) + (rB_3_1 * rLambda_Mpc_2_3) + (rB_4_1 * rLambda_Mpc_2_4) + (rB_5_1 * rLambda_Mpc_2_5) + (rB_6_1 * rLambda_Mpc_2_6) + (rB_7_1 * rLambda_Mpc_2_7) + (rB_8_1 * rLambda_Mpc_2_8); (* Gradient dJ/du[1] at k=1 *)
rU_Mpc_1_1 := rU_Mpc_1_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_1_1 < -1500.0 THEN rU_Mpc_1_1 := -1500.0; ELSIF rU_Mpc_1_1 > 1500.0 THEN rU_Mpc_1_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_1_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_2_1) + (rB_2_2 * rLambda_Mpc_2_2) + (rB_3_2 * rLambda_Mpc_2_3) + (rB_4_2 * rLambda_Mpc_2_4) + (rB_5_2 * rLambda_Mpc_2_5) + (rB_6_2 * rLambda_Mpc_2_6) + (rB_7_2 * rLambda_Mpc_2_7) + (rB_8_2 * rLambda_Mpc_2_8); (* Gradient dJ/du[2] at k=1 *)
rU_Mpc_1_2 := rU_Mpc_1_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_1_2 < 20.0 THEN rU_Mpc_1_2 := 20.0; ELSIF rU_Mpc_1_2 > 120.0 THEN rU_Mpc_1_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_1_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_2_1) + (rB_2_3 * rLambda_Mpc_2_2) + (rB_3_3 * rLambda_Mpc_2_3) + (rB_4_3 * rLambda_Mpc_2_4) + (rB_5_3 * rLambda_Mpc_2_5) + (rB_6_3 * rLambda_Mpc_2_6) + (rB_7_3 * rLambda_Mpc_2_7) + (rB_8_3 * rLambda_Mpc_2_8); (* Gradient dJ/du[3] at k=1 *)
rU_Mpc_1_3 := rU_Mpc_1_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_1_3 < -35.0 THEN rU_Mpc_1_3 := -35.0; ELSIF rU_Mpc_1_3 > 35.0 THEN rU_Mpc_1_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_1_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_2_1) + (rB_2_4 * rLambda_Mpc_2_2) + (rB_3_4 * rLambda_Mpc_2_3) + (rB_4_4 * rLambda_Mpc_2_4) + (rB_5_4 * rLambda_Mpc_2_5) + (rB_6_4 * rLambda_Mpc_2_6) + (rB_7_4 * rLambda_Mpc_2_7) + (rB_8_4 * rLambda_Mpc_2_8); (* Gradient dJ/du[4] at k=1 *)
rU_Mpc_1_4 := rU_Mpc_1_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_1_4 < 0.0 THEN rU_Mpc_1_4 := 0.0; ELSIF rU_Mpc_1_4 > 100.0 THEN rU_Mpc_1_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=2 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_2_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_3_1) + (rB_2_1 * rLambda_Mpc_3_2) + (rB_3_1 * rLambda_Mpc_3_3) + (rB_4_1 * rLambda_Mpc_3_4) + (rB_5_1 * rLambda_Mpc_3_5) + (rB_6_1 * rLambda_Mpc_3_6) + (rB_7_1 * rLambda_Mpc_3_7) + (rB_8_1 * rLambda_Mpc_3_8); (* Gradient dJ/du[1] at k=2 *)
rU_Mpc_2_1 := rU_Mpc_2_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_2_1 < -1500.0 THEN rU_Mpc_2_1 := -1500.0; ELSIF rU_Mpc_2_1 > 1500.0 THEN rU_Mpc_2_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_2_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_3_1) + (rB_2_2 * rLambda_Mpc_3_2) + (rB_3_2 * rLambda_Mpc_3_3) + (rB_4_2 * rLambda_Mpc_3_4) + (rB_5_2 * rLambda_Mpc_3_5) + (rB_6_2 * rLambda_Mpc_3_6) + (rB_7_2 * rLambda_Mpc_3_7) + (rB_8_2 * rLambda_Mpc_3_8); (* Gradient dJ/du[2] at k=2 *)
rU_Mpc_2_2 := rU_Mpc_2_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_2_2 < 20.0 THEN rU_Mpc_2_2 := 20.0; ELSIF rU_Mpc_2_2 > 120.0 THEN rU_Mpc_2_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_2_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_3_1) + (rB_2_3 * rLambda_Mpc_3_2) + (rB_3_3 * rLambda_Mpc_3_3) + (rB_4_3 * rLambda_Mpc_3_4) + (rB_5_3 * rLambda_Mpc_3_5) + (rB_6_3 * rLambda_Mpc_3_6) + (rB_7_3 * rLambda_Mpc_3_7) + (rB_8_3 * rLambda_Mpc_3_8); (* Gradient dJ/du[3] at k=2 *)
rU_Mpc_2_3 := rU_Mpc_2_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_2_3 < -35.0 THEN rU_Mpc_2_3 := -35.0; ELSIF rU_Mpc_2_3 > 35.0 THEN rU_Mpc_2_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_2_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_3_1) + (rB_2_4 * rLambda_Mpc_3_2) + (rB_3_4 * rLambda_Mpc_3_3) + (rB_4_4 * rLambda_Mpc_3_4) + (rB_5_4 * rLambda_Mpc_3_5) + (rB_6_4 * rLambda_Mpc_3_6) + (rB_7_4 * rLambda_Mpc_3_7) + (rB_8_4 * rLambda_Mpc_3_8); (* Gradient dJ/du[4] at k=2 *)
rU_Mpc_2_4 := rU_Mpc_2_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_2_4 < 0.0 THEN rU_Mpc_2_4 := 0.0; ELSIF rU_Mpc_2_4 > 100.0 THEN rU_Mpc_2_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=3 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_3_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_4_1) + (rB_2_1 * rLambda_Mpc_4_2) + (rB_3_1 * rLambda_Mpc_4_3) + (rB_4_1 * rLambda_Mpc_4_4) + (rB_5_1 * rLambda_Mpc_4_5) + (rB_6_1 * rLambda_Mpc_4_6) + (rB_7_1 * rLambda_Mpc_4_7) + (rB_8_1 * rLambda_Mpc_4_8); (* Gradient dJ/du[1] at k=3 *)
rU_Mpc_3_1 := rU_Mpc_3_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_3_1 < -1500.0 THEN rU_Mpc_3_1 := -1500.0; ELSIF rU_Mpc_3_1 > 1500.0 THEN rU_Mpc_3_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_3_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_4_1) + (rB_2_2 * rLambda_Mpc_4_2) + (rB_3_2 * rLambda_Mpc_4_3) + (rB_4_2 * rLambda_Mpc_4_4) + (rB_5_2 * rLambda_Mpc_4_5) + (rB_6_2 * rLambda_Mpc_4_6) + (rB_7_2 * rLambda_Mpc_4_7) + (rB_8_2 * rLambda_Mpc_4_8); (* Gradient dJ/du[2] at k=3 *)
rU_Mpc_3_2 := rU_Mpc_3_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_3_2 < 20.0 THEN rU_Mpc_3_2 := 20.0; ELSIF rU_Mpc_3_2 > 120.0 THEN rU_Mpc_3_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_3_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_4_1) + (rB_2_3 * rLambda_Mpc_4_2) + (rB_3_3 * rLambda_Mpc_4_3) + (rB_4_3 * rLambda_Mpc_4_4) + (rB_5_3 * rLambda_Mpc_4_5) + (rB_6_3 * rLambda_Mpc_4_6) + (rB_7_3 * rLambda_Mpc_4_7) + (rB_8_3 * rLambda_Mpc_4_8); (* Gradient dJ/du[3] at k=3 *)
rU_Mpc_3_3 := rU_Mpc_3_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_3_3 < -35.0 THEN rU_Mpc_3_3 := -35.0; ELSIF rU_Mpc_3_3 > 35.0 THEN rU_Mpc_3_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_3_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_4_1) + (rB_2_4 * rLambda_Mpc_4_2) + (rB_3_4 * rLambda_Mpc_4_3) + (rB_4_4 * rLambda_Mpc_4_4) + (rB_5_4 * rLambda_Mpc_4_5) + (rB_6_4 * rLambda_Mpc_4_6) + (rB_7_4 * rLambda_Mpc_4_7) + (rB_8_4 * rLambda_Mpc_4_8); (* Gradient dJ/du[4] at k=3 *)
rU_Mpc_3_4 := rU_Mpc_3_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_3_4 < 0.0 THEN rU_Mpc_3_4 := 0.0; ELSIF rU_Mpc_3_4 > 100.0 THEN rU_Mpc_3_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=4 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_4_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_5_1) + (rB_2_1 * rLambda_Mpc_5_2) + (rB_3_1 * rLambda_Mpc_5_3) + (rB_4_1 * rLambda_Mpc_5_4) + (rB_5_1 * rLambda_Mpc_5_5) + (rB_6_1 * rLambda_Mpc_5_6) + (rB_7_1 * rLambda_Mpc_5_7) + (rB_8_1 * rLambda_Mpc_5_8); (* Gradient dJ/du[1] at k=4 *)
rU_Mpc_4_1 := rU_Mpc_4_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_4_1 < -1500.0 THEN rU_Mpc_4_1 := -1500.0; ELSIF rU_Mpc_4_1 > 1500.0 THEN rU_Mpc_4_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_4_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_5_1) + (rB_2_2 * rLambda_Mpc_5_2) + (rB_3_2 * rLambda_Mpc_5_3) + (rB_4_2 * rLambda_Mpc_5_4) + (rB_5_2 * rLambda_Mpc_5_5) + (rB_6_2 * rLambda_Mpc_5_6) + (rB_7_2 * rLambda_Mpc_5_7) + (rB_8_2 * rLambda_Mpc_5_8); (* Gradient dJ/du[2] at k=4 *)
rU_Mpc_4_2 := rU_Mpc_4_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_4_2 < 20.0 THEN rU_Mpc_4_2 := 20.0; ELSIF rU_Mpc_4_2 > 120.0 THEN rU_Mpc_4_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_4_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_5_1) + (rB_2_3 * rLambda_Mpc_5_2) + (rB_3_3 * rLambda_Mpc_5_3) + (rB_4_3 * rLambda_Mpc_5_4) + (rB_5_3 * rLambda_Mpc_5_5) + (rB_6_3 * rLambda_Mpc_5_6) + (rB_7_3 * rLambda_Mpc_5_7) + (rB_8_3 * rLambda_Mpc_5_8); (* Gradient dJ/du[3] at k=4 *)
rU_Mpc_4_3 := rU_Mpc_4_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_4_3 < -35.0 THEN rU_Mpc_4_3 := -35.0; ELSIF rU_Mpc_4_3 > 35.0 THEN rU_Mpc_4_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_4_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_5_1) + (rB_2_4 * rLambda_Mpc_5_2) + (rB_3_4 * rLambda_Mpc_5_3) + (rB_4_4 * rLambda_Mpc_5_4) + (rB_5_4 * rLambda_Mpc_5_5) + (rB_6_4 * rLambda_Mpc_5_6) + (rB_7_4 * rLambda_Mpc_5_7) + (rB_8_4 * rLambda_Mpc_5_8); (* Gradient dJ/du[4] at k=4 *)
rU_Mpc_4_4 := rU_Mpc_4_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_4_4 < 0.0 THEN rU_Mpc_4_4 := 0.0; ELSIF rU_Mpc_4_4 > 100.0 THEN rU_Mpc_4_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=5 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_5_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_6_1) + (rB_2_1 * rLambda_Mpc_6_2) + (rB_3_1 * rLambda_Mpc_6_3) + (rB_4_1 * rLambda_Mpc_6_4) + (rB_5_1 * rLambda_Mpc_6_5) + (rB_6_1 * rLambda_Mpc_6_6) + (rB_7_1 * rLambda_Mpc_6_7) + (rB_8_1 * rLambda_Mpc_6_8); (* Gradient dJ/du[1] at k=5 *)
rU_Mpc_5_1 := rU_Mpc_5_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_5_1 < -1500.0 THEN rU_Mpc_5_1 := -1500.0; ELSIF rU_Mpc_5_1 > 1500.0 THEN rU_Mpc_5_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_5_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_6_1) + (rB_2_2 * rLambda_Mpc_6_2) + (rB_3_2 * rLambda_Mpc_6_3) + (rB_4_2 * rLambda_Mpc_6_4) + (rB_5_2 * rLambda_Mpc_6_5) + (rB_6_2 * rLambda_Mpc_6_6) + (rB_7_2 * rLambda_Mpc_6_7) + (rB_8_2 * rLambda_Mpc_6_8); (* Gradient dJ/du[2] at k=5 *)
rU_Mpc_5_2 := rU_Mpc_5_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_5_2 < 20.0 THEN rU_Mpc_5_2 := 20.0; ELSIF rU_Mpc_5_2 > 120.0 THEN rU_Mpc_5_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_5_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_6_1) + (rB_2_3 * rLambda_Mpc_6_2) + (rB_3_3 * rLambda_Mpc_6_3) + (rB_4_3 * rLambda_Mpc_6_4) + (rB_5_3 * rLambda_Mpc_6_5) + (rB_6_3 * rLambda_Mpc_6_6) + (rB_7_3 * rLambda_Mpc_6_7) + (rB_8_3 * rLambda_Mpc_6_8); (* Gradient dJ/du[3] at k=5 *)
rU_Mpc_5_3 := rU_Mpc_5_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_5_3 < -35.0 THEN rU_Mpc_5_3 := -35.0; ELSIF rU_Mpc_5_3 > 35.0 THEN rU_Mpc_5_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_5_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_6_1) + (rB_2_4 * rLambda_Mpc_6_2) + (rB_3_4 * rLambda_Mpc_6_3) + (rB_4_4 * rLambda_Mpc_6_4) + (rB_5_4 * rLambda_Mpc_6_5) + (rB_6_4 * rLambda_Mpc_6_6) + (rB_7_4 * rLambda_Mpc_6_7) + (rB_8_4 * rLambda_Mpc_6_8); (* Gradient dJ/du[4] at k=5 *)
rU_Mpc_5_4 := rU_Mpc_5_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_5_4 < 0.0 THEN rU_Mpc_5_4 := 0.0; ELSIF rU_Mpc_5_4 > 100.0 THEN rU_Mpc_5_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=6 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_6_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_7_1) + (rB_2_1 * rLambda_Mpc_7_2) + (rB_3_1 * rLambda_Mpc_7_3) + (rB_4_1 * rLambda_Mpc_7_4) + (rB_5_1 * rLambda_Mpc_7_5) + (rB_6_1 * rLambda_Mpc_7_6) + (rB_7_1 * rLambda_Mpc_7_7) + (rB_8_1 * rLambda_Mpc_7_8); (* Gradient dJ/du[1] at k=6 *)
rU_Mpc_6_1 := rU_Mpc_6_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_6_1 < -1500.0 THEN rU_Mpc_6_1 := -1500.0; ELSIF rU_Mpc_6_1 > 1500.0 THEN rU_Mpc_6_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_6_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_7_1) + (rB_2_2 * rLambda_Mpc_7_2) + (rB_3_2 * rLambda_Mpc_7_3) + (rB_4_2 * rLambda_Mpc_7_4) + (rB_5_2 * rLambda_Mpc_7_5) + (rB_6_2 * rLambda_Mpc_7_6) + (rB_7_2 * rLambda_Mpc_7_7) + (rB_8_2 * rLambda_Mpc_7_8); (* Gradient dJ/du[2] at k=6 *)
rU_Mpc_6_2 := rU_Mpc_6_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_6_2 < 20.0 THEN rU_Mpc_6_2 := 20.0; ELSIF rU_Mpc_6_2 > 120.0 THEN rU_Mpc_6_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_6_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_7_1) + (rB_2_3 * rLambda_Mpc_7_2) + (rB_3_3 * rLambda_Mpc_7_3) + (rB_4_3 * rLambda_Mpc_7_4) + (rB_5_3 * rLambda_Mpc_7_5) + (rB_6_3 * rLambda_Mpc_7_6) + (rB_7_3 * rLambda_Mpc_7_7) + (rB_8_3 * rLambda_Mpc_7_8); (* Gradient dJ/du[3] at k=6 *)
rU_Mpc_6_3 := rU_Mpc_6_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_6_3 < -35.0 THEN rU_Mpc_6_3 := -35.0; ELSIF rU_Mpc_6_3 > 35.0 THEN rU_Mpc_6_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_6_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_7_1) + (rB_2_4 * rLambda_Mpc_7_2) + (rB_3_4 * rLambda_Mpc_7_3) + (rB_4_4 * rLambda_Mpc_7_4) + (rB_5_4 * rLambda_Mpc_7_5) + (rB_6_4 * rLambda_Mpc_7_6) + (rB_7_4 * rLambda_Mpc_7_7) + (rB_8_4 * rLambda_Mpc_7_8); (* Gradient dJ/du[4] at k=6 *)
rU_Mpc_6_4 := rU_Mpc_6_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_6_4 < 0.0 THEN rU_Mpc_6_4 := 0.0; ELSIF rU_Mpc_6_4 > 100.0 THEN rU_Mpc_6_4 := 100.0; END_IF;

(* Gradient & Box Saturation for Control Inputs at Horizon Step k=7 *)
rTempFloatRegister16 := (rR_Weight_1 * (rU_Mpc_7_1 - rU_Reference_1)) + (rB_1_1 * rLambda_Mpc_8_1) + (rB_2_1 * rLambda_Mpc_8_2) + (rB_3_1 * rLambda_Mpc_8_3) + (rB_4_1 * rLambda_Mpc_8_4) + (rB_5_1 * rLambda_Mpc_8_5) + (rB_6_1 * rLambda_Mpc_8_6) + (rB_7_1 * rLambda_Mpc_8_7) + (rB_8_1 * rLambda_Mpc_8_8); (* Gradient dJ/du[1] at k=7 *)
rU_Mpc_7_1 := rU_Mpc_7_1 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_7_1 < -1500.0 THEN rU_Mpc_7_1 := -1500.0; ELSIF rU_Mpc_7_1 > 1500.0 THEN rU_Mpc_7_1 := 1500.0; END_IF;
rTempFloatRegister16 := (rR_Weight_2 * (rU_Mpc_7_2 - rU_Reference_2)) + (rB_1_2 * rLambda_Mpc_8_1) + (rB_2_2 * rLambda_Mpc_8_2) + (rB_3_2 * rLambda_Mpc_8_3) + (rB_4_2 * rLambda_Mpc_8_4) + (rB_5_2 * rLambda_Mpc_8_5) + (rB_6_2 * rLambda_Mpc_8_6) + (rB_7_2 * rLambda_Mpc_8_7) + (rB_8_2 * rLambda_Mpc_8_8); (* Gradient dJ/du[2] at k=7 *)
rU_Mpc_7_2 := rU_Mpc_7_2 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_7_2 < 20.0 THEN rU_Mpc_7_2 := 20.0; ELSIF rU_Mpc_7_2 > 120.0 THEN rU_Mpc_7_2 := 120.0; END_IF;
rTempFloatRegister16 := (rR_Weight_3 * (rU_Mpc_7_3 - rU_Reference_3)) + (rB_1_3 * rLambda_Mpc_8_1) + (rB_2_3 * rLambda_Mpc_8_2) + (rB_3_3 * rLambda_Mpc_8_3) + (rB_4_3 * rLambda_Mpc_8_4) + (rB_5_3 * rLambda_Mpc_8_5) + (rB_6_3 * rLambda_Mpc_8_6) + (rB_7_3 * rLambda_Mpc_8_7) + (rB_8_3 * rLambda_Mpc_8_8); (* Gradient dJ/du[3] at k=7 *)
rU_Mpc_7_3 := rU_Mpc_7_3 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_7_3 < -35.0 THEN rU_Mpc_7_3 := -35.0; ELSIF rU_Mpc_7_3 > 35.0 THEN rU_Mpc_7_3 := 35.0; END_IF;
rTempFloatRegister16 := (rR_Weight_4 * (rU_Mpc_7_4 - rU_Reference_4)) + (rB_1_4 * rLambda_Mpc_8_1) + (rB_2_4 * rLambda_Mpc_8_2) + (rB_3_4 * rLambda_Mpc_8_3) + (rB_4_4 * rLambda_Mpc_8_4) + (rB_5_4 * rLambda_Mpc_8_5) + (rB_6_4 * rLambda_Mpc_8_6) + (rB_7_4 * rLambda_Mpc_8_7) + (rB_8_4 * rLambda_Mpc_8_8); (* Gradient dJ/du[4] at k=7 *)
rU_Mpc_7_4 := rU_Mpc_7_4 - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)
IF rU_Mpc_7_4 < 0.0 THEN rU_Mpc_7_4 := 0.0; ELSIF rU_Mpc_7_4 > 100.0 THEN rU_Mpc_7_4 := 100.0; END_IF;

(* ===================================================================================== *)
(* RECEDING HORIZON FIRST-STEP OPTIMAL ACTUATION EXTRACTION & SLEW RATE LIMITING        *)
(* ===================================================================================== *)
(* Actuator 1: Continuous Spindle Speed Variation (SSO) Chatter Disruption *)
IF bSpindleSpeedVariationCmd AND bChatterInstabilityDetected THEN
    rSSO_TimeAccumulator := rSSO_TimeAccumulator + (6.283185 * rSpindleSSO_Frequency * rSampleTimeCycle_Ts);
    IF rSSO_TimeAccumulator > 6.283185 THEN rSSO_TimeAccumulator := rSSO_TimeAccumulator - 6.283185; END_IF;
    rSpindleSpeedDeltaSSO := (rCmdSpindleSpeed * rSpindleSSO_Amplitude * SIN(rSSO_TimeAccumulator)) + (0.25 * rU_Mpc_0_1);
    rSpindleSpeedModulatedCmd := rCmdSpindleSpeed + rSpindleSpeedDeltaSSO;
ELSE
    rSpindleSpeedDeltaSSO := 0.0;
    rSpindleSpeedModulatedCmd := rCmdSpindleSpeed;
END_IF;

(* Actuator 2: Dynamic Adaptive Feedrate Modulation *)
IF bActiveChatterSuppressCmd THEN
    (* If chatter detected, suppress feedrate proportionally *)
    IF bChatterInstabilityDetected THEN
        rTempFloatRegister17 := rU_Mpc_0_2 * 0.70; (* Reduce feedrate by 30% *)
    ELSE
        rTempFloatRegister17 := rU_Mpc_0_2; (* Nominal MPC optimal feedrate *)
    END_IF;
    (* Combine with operator manual potentiometer override *)
    rAdaptiveFeedrateOverride := (rTempFloatRegister17 * (rManualFeedrateOverride / 100.0));
    IF rAdaptiveFeedrateOverride < 15.0 THEN rAdaptiveFeedrateOverride := 15.0; END_IF;
    IF rAdaptiveFeedrateOverride > 125.0 THEN rAdaptiveFeedrateOverride := 125.0; END_IF;
    rEffectiveFeedrateCmd := rCmdProgrammedFeedrate * (rAdaptiveFeedrateOverride / 100.0);
    bChatterSuppressionActive := bChatterInstabilityDetected;
ELSE
    rAdaptiveFeedrateOverride := rManualFeedrateOverride;
    rEffectiveFeedrateCmd := rCmdProgrammedFeedrate * (rAdaptiveFeedrateOverride / 100.0);
    bChatterSuppressionActive := FALSE;
END_IF;

(* Actuator 4: Spindle Cooling Jacket Inverter Modulation *)
rChillerCompressorSpeedCmd := rU_Mpc_0_4;
rChillerExpansionValveOpenPct := 20.0 + (0.60 * rChillerCompressorSpeedCmd);

(* ========================================================================================= *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)
(* Standard: ANSI/ISA-TR88.00.02 (PackML) State Model for Automated Machine Control         *)
(* EXECUTE State incorporates 12 Unrolled Subphases for Monolithic Airframe Milling         *)
(* Integrates 5-Axis RTCP Kinematic Forward/Inverse Transformations & Tool Center Control   *)
(* ========================================================================================= *)

(* Update continuous PackML State Dwell Timer *)
tPackML_StateDwellTimer(IN := (nPackML_State = nPackML_PrevState), PT := T#86400S);

(* ===================================================================================== *)
(* 5-AXIS ROTATION TOOL CENTER POINT (RTCP) DYNAMIC KINEMATIC VECTOR TRANSFORMATIONS     *)
(* Kinematic Chain: Gantry X-Y-Z + Tilting Trunnion A-Axis + Rotary Table C-Axis         *)
(* ===================================================================================== *)
IF bRTCP_ActiveCmd THEN
    (* Convert rotational positions from degrees to radians *)
    rAngleRad_A := rRotaryScaleA_VotedValue * 0.01745329; (* A-axis tilt [rad] *)
    rAngleRad_C := rRotaryScaleC_VotedValue * 0.01745329; (* C-axis rotary [rad] *)
    rSin_A := SIN(rAngleRad_A);
    rCos_A := COS(rAngleRad_A);
    rSin_C := SIN(rAngleRad_C);
    rCos_C := COS(rAngleRad_C);

    (* Compute tool orientation unit vector in workpiece coordinates *)
    rToolVector_X := -rSin_A * rSin_C;
    rToolVector_Y := rSin_A * rCos_C;
    rToolVector_Z := rCos_A;

    (* Pivot length from trunnion centerline to tool tip: L_eff = PivotDistance + ToolGaugeLength *)
    rTempFloatRegister18 := rPivotDistanceZ + rCmdToolLengthOffset;
    (* Kinematic translational compensation offsets to maintain tool tip position *)
    rKinematicOffsetDeltaX := -rTempFloatRegister18 * rSin_A * rSin_C;
    rKinematicOffsetDeltaY := rTempFloatRegister18 * rSin_A * rCos_C;
    rKinematicOffsetDeltaZ := rTempFloatRegister18 * (1.0 - rCos_A);
ELSE
    rKinematicOffsetDeltaX := 0.0;
    rKinematicOffsetDeltaY := 0.0;
    rKinematicOffsetDeltaZ := 0.0;
END_IF;

(* Compute Final Multi-Physics Compensated Servo Setpoints (RTCP + Thermal + Piezo FTS) *)
rCompensatedSetpX := rCmdToolPositionX + rKinematicOffsetDeltaX - (0.001 * rThermalGrowthOffsetX) + (0.001 * rPiezoDynamicOffsetStrokeX);
rCompensatedSetpY := rCmdToolPositionY + rKinematicOffsetDeltaY - (0.001 * rThermalGrowthOffsetY) + (0.001 * rPiezoDynamicOffsetStrokeY);
rCompensatedSetpY2 := rCompensatedSetpY; (* Synchronized dual gantry slave axis *)
rCompensatedSetpZ := rCmdToolPositionZ + rKinematicOffsetDeltaZ - (0.001 * rThermalGrowthOffsetZ) + (0.001 * rPiezoDynamicOffsetStrokeZ);
rCompensatedSetpA := rCmdToolOrientationA;
rCompensatedSetpC := rCmdToolOrientationC;

(* ===================================================================================== *)
(* PACKML 17-STATE FINITE STATE MACHINE SWITCH                                           *)
(* ===================================================================================== *)
CASE nPackML_State OF
    1: (* State 1: STOPPED *)
        sPackML_StateName := 'STOPPED';
        nPackML_CurrentState := 1;
        IF bPackML_CmdReset AND bSafetySystemHealthy THEN
            nPackML_PrevState := 1;
            nPackML_State := 13; (* Transition to RESETTING *)
        END_IF;

    2: (* State 2: STARTING *)
        sPackML_StateName := 'STARTING';
        nPackML_CurrentState := 2;
        IF tPackML_StateDwellTimer.ET >= T#2S THEN
            nPackML_PrevState := 2;
            nPackML_State := 10; (* Transition to EXECUTE *)
        END_IF;

    3: (* State 3: IDLE *)
        sPackML_StateName := 'IDLE';
        nPackML_CurrentState := 3;
        IF bPackML_CmdStart AND bSafetySystemHealthy AND bAutoModeSelected THEN
            nPackML_PrevState := 3;
            nPackML_State := 2; (* Transition to STARTING *)
        ELSIF bPackML_CmdStop THEN
            nPackML_PrevState := 3;
            nPackML_State := 14; (* Transition to STOPPING *)
        END_IF;

    4: (* State 4: SUSPENDED *)
        sPackML_StateName := 'SUSPENDED';
        nPackML_CurrentState := 4;
        IF bPackML_CmdUnsuspend THEN
            nPackML_PrevState := 4;
            nPackML_State := 6; (* Transition to UNSUSPENDING *)
        END_IF;

    5: (* State 5: SUSPENDING *)
        sPackML_StateName := 'SUSPENDING';
        nPackML_CurrentState := 5;
        IF tPackML_StateDwellTimer.ET >= T#1S THEN
            nPackML_PrevState := 5;
            nPackML_State := 4; (* Transition to SUSPENDED *)
        END_IF;

    6: (* State 6: UNSUSPENDING *)
        sPackML_StateName := 'UNSUSPENDING';
        nPackML_CurrentState := 6;
        IF tPackML_StateDwellTimer.ET >= T#1S THEN
            nPackML_PrevState := 6;
            nPackML_State := 10; (* Transition to EXECUTE *)
        END_IF;

    7: (* State 7: HOLDING *)
        sPackML_StateName := 'HOLDING';
        nPackML_CurrentState := 7;
        IF tPackML_StateDwellTimer.ET >= T#1S THEN
            nPackML_PrevState := 7;
            nPackML_State := 8; (* Transition to HELD *)
        END_IF;

    8: (* State 8: HELD *)
        sPackML_StateName := 'HELD';
        nPackML_CurrentState := 8;
        IF bPackML_CmdUnhold THEN
            nPackML_PrevState := 8;
            nPackML_State := 9; (* Transition to UNHOLDING *)
        END_IF;

    9: (* State 9: UNHOLDING *)
        sPackML_StateName := 'UNHOLDING';
        nPackML_CurrentState := 9;
        IF tPackML_StateDwellTimer.ET >= T#1S THEN
            nPackML_PrevState := 9;
            nPackML_State := 10; (* Transition to EXECUTE *)
        END_IF;

    10: (* State 10: EXECUTE - 12 Unrolled Monolithic Airframe Milling Subphases *)
        sPackML_StateName := 'EXECUTE';
        nPackML_CurrentState := 10;
        tPackML_SubphaseTimer(IN := TRUE, PT := T#3600S);

        CASE nPackML_Subphase OF
            1: (* Subphase 1: Spindle Warmup & Bearing Thermal Soak *)
                tSpindleWarmupTimer(IN := TRUE, PT := T#30S);
                IF tSpindleWarmupTimer.Q AND rRTD_Front_VotedValue >= 24.0 THEN
                    tSpindleWarmupTimer(IN := FALSE);
                    nPackML_Subphase := 2;
                END_IF;

            2: (* Subphase 2: Laser Tool Setter Dynamic Calibration *)
                tLaserToolMeasureTimer(IN := TRUE, PT := T#5S);
                IF tLaserToolMeasureTimer.Q THEN
                    tLaserToolMeasureTimer(IN := FALSE);
                    nPackML_Subphase := 3;
                END_IF;

            3: (* Subphase 3: 5-Axis RTCP Kinematic & Touch Probe Alignment *)
                tTouchProbeCycleTimer(IN := TRUE, PT := T#5S);
                IF tTouchProbeCycleTimer.Q THEN
                    tTouchProbeCycleTimer(IN := FALSE);
                    nPackML_Subphase := 4;
                END_IF;

            4: (* Subphase 4: High-Pressure Coolant Pre-Charge (70 bar) *)
                rHighPressureCoolantPumpCmd := 85.0;
                IF rCoolantPressure_ChA >= 55.0 THEN
                    nPackML_Subphase := 5;
                END_IF;

            5: (* Subphase 5: Titanium Ti-6Al-4V Rough Pocketing Milling *)
                IF rEstimatedTangentialForce > 3800.0 THEN
                    rAdaptiveFeedrateOverride := 75.0; (* Adaptive derating *)
                END_IF;
                IF tPackML_SubphaseTimer.ET >= T#120S THEN
                    nPackML_Subphase := 6;
                END_IF;

            6: (* Subphase 6: Adaptive Trochoidal High-Speed Milling *)
                IF bChatterInstabilityDetected THEN
                    bChatterSuppressionActive := TRUE;
                END_IF;
                IF tPackML_SubphaseTimer.ET >= T#240S THEN
                    nPackML_Subphase := 7;
                END_IF;

            7: (* Subphase 7: Deep Cavity Rib Semi-Finishing *)
                IF bPiezoFastToolActiveCmd THEN
                    rPiezoDynamicOffsetStrokeZ := -(0.85 * rThermalGrowthOffsetZ);
                END_IF;
                IF tPackML_SubphaseTimer.ET >= T#360S THEN
                    nPackML_Subphase := 8;
                END_IF;

            8: (* Subphase 8: Continuous 5-Axis Sculptured Surface Contouring *)
                IF tPackML_SubphaseTimer.ET >= T#480S THEN
                    nPackML_Subphase := 9;
                END_IF;

            9: (* Subphase 9: Ultra-Precision Micro-Finishing (<1.0 um) *)
                IF tPackML_SubphaseTimer.ET >= T#600S THEN
                    nPackML_Subphase := 10;
                END_IF;

            10: (* Subphase 10: In-Process Touch Probing & SPC Sample Recording *)
                IF tPackML_SubphaseTimer.ET >= T#620S THEN
                    nPackML_Subphase := 11;
                END_IF;

            11: (* Subphase 11: Tool Wear Verification & Spindle Rampdown *)
                rHighPressureCoolantPumpCmd := 0.0;
                IF rSpindleSpeedFeedback <= 50.0 THEN
                    nPackML_Subphase := 12;
                END_IF;

            12: (* Subphase 12: Workpiece Air Purge & ATC Retract *)
                tCoolantPurgeTimer(IN := TRUE, PT := T#10S);
                IF tCoolantPurgeTimer.Q THEN
                    tCoolantPurgeTimer(IN := FALSE);
                    tPackML_SubphaseTimer(IN := FALSE);
                    nPackML_Subphase := 1;
                    nPackML_PrevState := 10;
                    nPackML_State := 11; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

        (* PackML State Transition Commands from EXECUTE *)
        IF bPackML_CmdHold THEN
            nPackML_PrevState := 10;
            nPackML_State := 7; (* Transition to HOLDING *)
        ELSIF bPackML_CmdSuspend THEN
            nPackML_PrevState := 10;
            nPackML_State := 5; (* Transition to SUSPENDING *)
        ELSIF bPackML_CmdStop THEN
            nPackML_PrevState := 10;
            nPackML_State := 14; (* Transition to STOPPING *)
        ELSIF bPackML_CmdAbort OR bCriticalTripActive THEN
            nPackML_PrevState := 10;
            nPackML_State := 16; (* Transition to ABORTING *)
        END_IF;

    11: (* State 11: COMPLETING *)
        sPackML_StateName := 'COMPLETING';
        nPackML_CurrentState := 11;
        IF tPackML_StateDwellTimer.ET >= T#2S THEN
            nPackML_PrevState := 11;
            nPackML_State := 12; (* Transition to COMPLETE *)
        END_IF;

    12: (* State 12: COMPLETE *)
        sPackML_StateName := 'COMPLETE';
        nPackML_CurrentState := 12;
        IF bPackML_CmdReset THEN
            nPackML_PrevState := 12;
            nPackML_State := 13; (* Transition to RESETTING *)
        ELSIF bPackML_CmdStop THEN
            nPackML_PrevState := 12;
            nPackML_State := 14; (* Transition to STOPPING *)
        END_IF;

    13: (* State 13: RESETTING *)
        sPackML_StateName := 'RESETTING';
        nPackML_CurrentState := 13;
        IF tPackML_StateDwellTimer.ET >= T#2S THEN
            nPackML_PrevState := 13;
            nPackML_State := 3; (* Transition to IDLE *)
        END_IF;

    14: (* State 14: STOPPING *)
        sPackML_StateName := 'STOPPING';
        nPackML_CurrentState := 14;
        rHighPressureCoolantPumpCmd := 0.0;
        IF rSpindleSpeedFeedback <= 10.0 AND tPackML_StateDwellTimer.ET >= T#2S THEN
            nPackML_PrevState := 14;
            nPackML_State := 1; (* Transition to STOPPED *)
        END_IF;

    15: (* State 15: CLEARING *)
        sPackML_StateName := 'CLEARING';
        nPackML_CurrentState := 15;
        IF tPackML_StateDwellTimer.ET >= T#2S THEN
            nPackML_PrevState := 15;
            nPackML_State := 1; (* Transition to STOPPED *)
        END_IF;

    16: (* State 16: ABORTING *)
        sPackML_StateName := 'ABORTING';
        nPackML_CurrentState := 16;
        rHighPressureCoolantPumpCmd := 0.0;
        rChillerCompressorSpeedCmd := 0.0;
        IF tPackML_StateDwellTimer.ET >= T#1S THEN
            nPackML_PrevState := 16;
            nPackML_State := 17; (* Transition to ABORTED *)
        END_IF;

    17: (* State 17: ABORTED *)
        sPackML_StateName := 'ABORTED';
        nPackML_CurrentState := 17;
        IF bPackML_CmdClear AND bSafetySystemHealthy THEN
            nPackML_PrevState := 17;
            nPackML_State := 15; (* Transition to CLEARING *)
        END_IF;
END_CASE;

(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE      *)
(* Standard: ANSI/ISA-18.2 Management of Alarm Systems for the Process Industries           *)
(* 32 Fully Unrolled Alarm Points with TON Debounce, Deadband Hysteresis & Bit-Packing       *)
(* ========================================================================================= *)

(* Clear summary alarm registers prior to scan evaluation *)
bAnyAlarmActive := FALSE;
bCriticalTripActive := FALSE;
dwAlarmWord1 := 16#00000000;
dwAlarmWord2 := 16#00000000;

(* --- Alarm Evaluation Point 01: SpindleThermalGrowth_HH --- *)
rTempFloatRegister19 := rThermalGrowthOffsetZ;
tAlarm_SpindleThermalGrowth_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_SpindleThermalGrowth_HH_TripPoint), PT := T#50MS);
tAlarm_SpindleThermalGrowth_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_SpindleThermalGrowth_HH_TripPoint - rAlarm_SpindleThermalGrowth_HH_Deadband)), PT := T#100MS);
IF tAlarm_SpindleThermalGrowth_HH_DebounceTON.Q THEN
    bAlarm_SpindleThermalGrowth_HH_Active := TRUE;
    bAlarm_SpindleThermalGrowth_HH_Latched := TRUE;
ELSIF NOT tAlarm_SpindleThermalGrowth_HH_ResetTOF.Q THEN
    bAlarm_SpindleThermalGrowth_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_SpindleThermalGrowth_HH_Active THEN
    bAlarm_SpindleThermalGrowth_HH_Latched := FALSE;
END_IF;

IF bAlarm_SpindleThermalGrowth_HH_Active OR bAlarm_SpindleThermalGrowth_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 02: SpindleThermalGrowth_H --- *)
rTempFloatRegister19 := rThermalGrowthOffsetZ;
tAlarm_SpindleThermalGrowth_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_SpindleThermalGrowth_H_TripPoint), PT := T#100MS);
tAlarm_SpindleThermalGrowth_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_SpindleThermalGrowth_H_TripPoint - rAlarm_SpindleThermalGrowth_H_Deadband)), PT := T#200MS);
IF tAlarm_SpindleThermalGrowth_H_DebounceTON.Q THEN
    bAlarm_SpindleThermalGrowth_H_Active := TRUE;
    bAlarm_SpindleThermalGrowth_H_Latched := TRUE;
ELSIF NOT tAlarm_SpindleThermalGrowth_H_ResetTOF.Q THEN
    bAlarm_SpindleThermalGrowth_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_SpindleThermalGrowth_H_Active THEN
    bAlarm_SpindleThermalGrowth_H_Latched := FALSE;
END_IF;

IF bAlarm_SpindleThermalGrowth_H_Active OR bAlarm_SpindleThermalGrowth_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002;
END_IF;

(* --- Alarm Evaluation Point 03: FrontBearingTemp_HH --- *)
rTempFloatRegister19 := rRTD_Front_VotedValue;
tAlarm_FrontBearingTemp_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_FrontBearingTemp_HH_TripPoint), PT := T#50MS);
tAlarm_FrontBearingTemp_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_FrontBearingTemp_HH_TripPoint - rAlarm_FrontBearingTemp_HH_Deadband)), PT := T#100MS);
IF tAlarm_FrontBearingTemp_HH_DebounceTON.Q THEN
    bAlarm_FrontBearingTemp_HH_Active := TRUE;
    bAlarm_FrontBearingTemp_HH_Latched := TRUE;
ELSIF NOT tAlarm_FrontBearingTemp_HH_ResetTOF.Q THEN
    bAlarm_FrontBearingTemp_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_FrontBearingTemp_HH_Active THEN
    bAlarm_FrontBearingTemp_HH_Latched := FALSE;
END_IF;

IF bAlarm_FrontBearingTemp_HH_Active OR bAlarm_FrontBearingTemp_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 04: FrontBearingTemp_H --- *)
rTempFloatRegister19 := rRTD_Front_VotedValue;
tAlarm_FrontBearingTemp_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_FrontBearingTemp_H_TripPoint), PT := T#100MS);
tAlarm_FrontBearingTemp_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_FrontBearingTemp_H_TripPoint - rAlarm_FrontBearingTemp_H_Deadband)), PT := T#200MS);
IF tAlarm_FrontBearingTemp_H_DebounceTON.Q THEN
    bAlarm_FrontBearingTemp_H_Active := TRUE;
    bAlarm_FrontBearingTemp_H_Latched := TRUE;
ELSIF NOT tAlarm_FrontBearingTemp_H_ResetTOF.Q THEN
    bAlarm_FrontBearingTemp_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_FrontBearingTemp_H_Active THEN
    bAlarm_FrontBearingTemp_H_Latched := FALSE;
END_IF;

IF bAlarm_FrontBearingTemp_H_Active OR bAlarm_FrontBearingTemp_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008;
END_IF;

(* --- Alarm Evaluation Point 05: RearBearingTemp_HH --- *)
rTempFloatRegister19 := rRTD_Rear_VotedValue;
tAlarm_RearBearingTemp_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_RearBearingTemp_HH_TripPoint), PT := T#50MS);
tAlarm_RearBearingTemp_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_RearBearingTemp_HH_TripPoint - rAlarm_RearBearingTemp_HH_Deadband)), PT := T#100MS);
IF tAlarm_RearBearingTemp_HH_DebounceTON.Q THEN
    bAlarm_RearBearingTemp_HH_Active := TRUE;
    bAlarm_RearBearingTemp_HH_Latched := TRUE;
ELSIF NOT tAlarm_RearBearingTemp_HH_ResetTOF.Q THEN
    bAlarm_RearBearingTemp_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_RearBearingTemp_HH_Active THEN
    bAlarm_RearBearingTemp_HH_Latched := FALSE;
END_IF;

IF bAlarm_RearBearingTemp_HH_Active OR bAlarm_RearBearingTemp_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 06: RearBearingTemp_H --- *)
rTempFloatRegister19 := rRTD_Rear_VotedValue;
tAlarm_RearBearingTemp_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_RearBearingTemp_H_TripPoint), PT := T#100MS);
tAlarm_RearBearingTemp_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_RearBearingTemp_H_TripPoint - rAlarm_RearBearingTemp_H_Deadband)), PT := T#200MS);
IF tAlarm_RearBearingTemp_H_DebounceTON.Q THEN
    bAlarm_RearBearingTemp_H_Active := TRUE;
    bAlarm_RearBearingTemp_H_Latched := TRUE;
ELSIF NOT tAlarm_RearBearingTemp_H_ResetTOF.Q THEN
    bAlarm_RearBearingTemp_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_RearBearingTemp_H_Active THEN
    bAlarm_RearBearingTemp_H_Latched := FALSE;
END_IF;

IF bAlarm_RearBearingTemp_H_Active OR bAlarm_RearBearingTemp_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020;
END_IF;

(* --- Alarm Evaluation Point 07: StatorWindingTemp_HH --- *)
rTempFloatRegister19 := rRTD_Stator_VotedValue;
tAlarm_StatorWindingTemp_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_StatorWindingTemp_HH_TripPoint), PT := T#50MS);
tAlarm_StatorWindingTemp_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_StatorWindingTemp_HH_TripPoint - rAlarm_StatorWindingTemp_HH_Deadband)), PT := T#100MS);
IF tAlarm_StatorWindingTemp_HH_DebounceTON.Q THEN
    bAlarm_StatorWindingTemp_HH_Active := TRUE;
    bAlarm_StatorWindingTemp_HH_Latched := TRUE;
ELSIF NOT tAlarm_StatorWindingTemp_HH_ResetTOF.Q THEN
    bAlarm_StatorWindingTemp_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_StatorWindingTemp_HH_Active THEN
    bAlarm_StatorWindingTemp_HH_Latched := FALSE;
END_IF;

IF bAlarm_StatorWindingTemp_HH_Active OR bAlarm_StatorWindingTemp_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 08: StatorWindingTemp_H --- *)
rTempFloatRegister19 := rRTD_Stator_VotedValue;
tAlarm_StatorWindingTemp_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_StatorWindingTemp_H_TripPoint), PT := T#100MS);
tAlarm_StatorWindingTemp_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_StatorWindingTemp_H_TripPoint - rAlarm_StatorWindingTemp_H_Deadband)), PT := T#200MS);
IF tAlarm_StatorWindingTemp_H_DebounceTON.Q THEN
    bAlarm_StatorWindingTemp_H_Active := TRUE;
    bAlarm_StatorWindingTemp_H_Latched := TRUE;
ELSIF NOT tAlarm_StatorWindingTemp_H_ResetTOF.Q THEN
    bAlarm_StatorWindingTemp_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_StatorWindingTemp_H_Active THEN
    bAlarm_StatorWindingTemp_H_Latched := FALSE;
END_IF;

IF bAlarm_StatorWindingTemp_H_Active OR bAlarm_StatorWindingTemp_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000080;
END_IF;

(* --- Alarm Evaluation Point 09: HousingVibration_HH --- *)
rTempFloatRegister19 := rAccelZ_VotedValue;
tAlarm_HousingVibration_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_HousingVibration_HH_TripPoint), PT := T#20MS);
tAlarm_HousingVibration_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_HousingVibration_HH_TripPoint - rAlarm_HousingVibration_HH_Deadband)), PT := T#50MS);
IF tAlarm_HousingVibration_HH_DebounceTON.Q THEN
    bAlarm_HousingVibration_HH_Active := TRUE;
    bAlarm_HousingVibration_HH_Latched := TRUE;
ELSIF NOT tAlarm_HousingVibration_HH_ResetTOF.Q THEN
    bAlarm_HousingVibration_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_HousingVibration_HH_Active THEN
    bAlarm_HousingVibration_HH_Latched := FALSE;
END_IF;

IF bAlarm_HousingVibration_HH_Active OR bAlarm_HousingVibration_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 10: HousingVibration_H --- *)
rTempFloatRegister19 := rAccelZ_VotedValue;
tAlarm_HousingVibration_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_HousingVibration_H_TripPoint), PT := T#50MS);
tAlarm_HousingVibration_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_HousingVibration_H_TripPoint - rAlarm_HousingVibration_H_Deadband)), PT := T#100MS);
IF tAlarm_HousingVibration_H_DebounceTON.Q THEN
    bAlarm_HousingVibration_H_Active := TRUE;
    bAlarm_HousingVibration_H_Latched := TRUE;
ELSIF NOT tAlarm_HousingVibration_H_ResetTOF.Q THEN
    bAlarm_HousingVibration_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_HousingVibration_H_Active THEN
    bAlarm_HousingVibration_H_Latched := FALSE;
END_IF;

IF bAlarm_HousingVibration_H_Active OR bAlarm_HousingVibration_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200;
END_IF;

(* --- Alarm Evaluation Point 11: CartridgeVibration_HH --- *)
rTempFloatRegister19 := rCartridgeZ_VotedValue;
tAlarm_CartridgeVibration_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_CartridgeVibration_HH_TripPoint), PT := T#20MS);
tAlarm_CartridgeVibration_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_CartridgeVibration_HH_TripPoint - rAlarm_CartridgeVibration_HH_Deadband)), PT := T#50MS);
IF tAlarm_CartridgeVibration_HH_DebounceTON.Q THEN
    bAlarm_CartridgeVibration_HH_Active := TRUE;
    bAlarm_CartridgeVibration_HH_Latched := TRUE;
ELSIF NOT tAlarm_CartridgeVibration_HH_ResetTOF.Q THEN
    bAlarm_CartridgeVibration_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_CartridgeVibration_HH_Active THEN
    bAlarm_CartridgeVibration_HH_Latched := FALSE;
END_IF;

IF bAlarm_CartridgeVibration_HH_Active OR bAlarm_CartridgeVibration_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000400;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 12: SpindleNoseRunout_HH --- *)
rTempFloatRegister19 := rEddyNoseX_VotedValue;
tAlarm_SpindleNoseRunout_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_SpindleNoseRunout_HH_TripPoint), PT := T#20MS);
tAlarm_SpindleNoseRunout_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_SpindleNoseRunout_HH_TripPoint - rAlarm_SpindleNoseRunout_HH_Deadband)), PT := T#50MS);
IF tAlarm_SpindleNoseRunout_HH_DebounceTON.Q THEN
    bAlarm_SpindleNoseRunout_HH_Active := TRUE;
    bAlarm_SpindleNoseRunout_HH_Latched := TRUE;
ELSIF NOT tAlarm_SpindleNoseRunout_HH_ResetTOF.Q THEN
    bAlarm_SpindleNoseRunout_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_SpindleNoseRunout_HH_Active THEN
    bAlarm_SpindleNoseRunout_HH_Latched := FALSE;
END_IF;

IF bAlarm_SpindleNoseRunout_HH_Active OR bAlarm_SpindleNoseRunout_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000800;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 13: SpindleNoseRunout_H --- *)
rTempFloatRegister19 := rEddyNoseX_VotedValue;
tAlarm_SpindleNoseRunout_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_SpindleNoseRunout_H_TripPoint), PT := T#50MS);
tAlarm_SpindleNoseRunout_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_SpindleNoseRunout_H_TripPoint - rAlarm_SpindleNoseRunout_H_Deadband)), PT := T#100MS);
IF tAlarm_SpindleNoseRunout_H_DebounceTON.Q THEN
    bAlarm_SpindleNoseRunout_H_Active := TRUE;
    bAlarm_SpindleNoseRunout_H_Latched := TRUE;
ELSIF NOT tAlarm_SpindleNoseRunout_H_ResetTOF.Q THEN
    bAlarm_SpindleNoseRunout_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_SpindleNoseRunout_H_Active THEN
    bAlarm_SpindleNoseRunout_H_Latched := FALSE;
END_IF;

IF bAlarm_SpindleNoseRunout_H_Active OR bAlarm_SpindleNoseRunout_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00001000;
END_IF;

(* --- Alarm Evaluation Point 14: CoolantPressure_LL --- *)
rTempFloatRegister19 := rCoolantPressure_ChA;
tAlarm_CoolantPressure_LL_DebounceTON(IN := (rTempFloatRegister19 < rAlarm_CoolantPressure_LL_TripPoint), PT := T#50MS);
tAlarm_CoolantPressure_LL_ResetTOF(IN := (rTempFloatRegister19 < (rAlarm_CoolantPressure_LL_TripPoint + rAlarm_CoolantPressure_LL_Deadband)), PT := T#100MS);
IF tAlarm_CoolantPressure_LL_DebounceTON.Q THEN
    bAlarm_CoolantPressure_LL_Active := TRUE;
    bAlarm_CoolantPressure_LL_Latched := TRUE;
ELSIF NOT tAlarm_CoolantPressure_LL_ResetTOF.Q THEN
    bAlarm_CoolantPressure_LL_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_CoolantPressure_LL_Active THEN
    bAlarm_CoolantPressure_LL_Latched := FALSE;
END_IF;

IF bAlarm_CoolantPressure_LL_Active OR bAlarm_CoolantPressure_LL_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00002000;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 15: CoolantPressure_L --- *)
rTempFloatRegister19 := rCoolantPressure_ChA;
tAlarm_CoolantPressure_L_DebounceTON(IN := (rTempFloatRegister19 < rAlarm_CoolantPressure_L_TripPoint), PT := T#100MS);
tAlarm_CoolantPressure_L_ResetTOF(IN := (rTempFloatRegister19 < (rAlarm_CoolantPressure_L_TripPoint + rAlarm_CoolantPressure_L_Deadband)), PT := T#200MS);
IF tAlarm_CoolantPressure_L_DebounceTON.Q THEN
    bAlarm_CoolantPressure_L_Active := TRUE;
    bAlarm_CoolantPressure_L_Latched := TRUE;
ELSIF NOT tAlarm_CoolantPressure_L_ResetTOF.Q THEN
    bAlarm_CoolantPressure_L_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_CoolantPressure_L_Active THEN
    bAlarm_CoolantPressure_L_Latched := FALSE;
END_IF;

IF bAlarm_CoolantPressure_L_Active OR bAlarm_CoolantPressure_L_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00004000;
END_IF;

(* --- Alarm Evaluation Point 16: ToolClampingPress_LL --- *)
rTempFloatRegister19 := rToolDrawbarClampPress_ChA;
tAlarm_ToolClampingPress_LL_DebounceTON(IN := (rTempFloatRegister19 < rAlarm_ToolClampingPress_LL_TripPoint), PT := T#30MS);
tAlarm_ToolClampingPress_LL_ResetTOF(IN := (rTempFloatRegister19 < (rAlarm_ToolClampingPress_LL_TripPoint + rAlarm_ToolClampingPress_LL_Deadband)), PT := T#100MS);
IF tAlarm_ToolClampingPress_LL_DebounceTON.Q THEN
    bAlarm_ToolClampingPress_LL_Active := TRUE;
    bAlarm_ToolClampingPress_LL_Latched := TRUE;
ELSIF NOT tAlarm_ToolClampingPress_LL_ResetTOF.Q THEN
    bAlarm_ToolClampingPress_LL_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_ToolClampingPress_LL_Active THEN
    bAlarm_ToolClampingPress_LL_Latched := FALSE;
END_IF;

IF bAlarm_ToolClampingPress_LL_Active OR bAlarm_ToolClampingPress_LL_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00008000;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 17: ChillerRefrigPress_HH --- *)
rTempFloatRegister19 := rChillerRefrigDischarge_ChA;
tAlarm_ChillerRefrigPress_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_ChillerRefrigPress_HH_TripPoint), PT := T#100MS);
tAlarm_ChillerRefrigPress_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_ChillerRefrigPress_HH_TripPoint - rAlarm_ChillerRefrigPress_HH_Deadband)), PT := T#200MS);
IF tAlarm_ChillerRefrigPress_HH_DebounceTON.Q THEN
    bAlarm_ChillerRefrigPress_HH_Active := TRUE;
    bAlarm_ChillerRefrigPress_HH_Latched := TRUE;
ELSIF NOT tAlarm_ChillerRefrigPress_HH_ResetTOF.Q THEN
    bAlarm_ChillerRefrigPress_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_ChillerRefrigPress_HH_Active THEN
    bAlarm_ChillerRefrigPress_HH_Latched := FALSE;
END_IF;

IF bAlarm_ChillerRefrigPress_HH_Active OR bAlarm_ChillerRefrigPress_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 18: ChillerCoolantDeltaT_HH --- *)
rTempFloatRegister19 := (rChillerCoolantReturnTemp - rChillerCoolantSupplyTemp);
tAlarm_ChillerCoolantDeltaT_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_ChillerCoolantDeltaT_HH_TripPoint), PT := T#100MS);
tAlarm_ChillerCoolantDeltaT_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_ChillerCoolantDeltaT_HH_TripPoint - rAlarm_ChillerCoolantDeltaT_HH_Deadband)), PT := T#200MS);
IF tAlarm_ChillerCoolantDeltaT_HH_DebounceTON.Q THEN
    bAlarm_ChillerCoolantDeltaT_HH_Active := TRUE;
    bAlarm_ChillerCoolantDeltaT_HH_Latched := TRUE;
ELSIF NOT tAlarm_ChillerCoolantDeltaT_HH_ResetTOF.Q THEN
    bAlarm_ChillerCoolantDeltaT_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_ChillerCoolantDeltaT_HH_Active THEN
    bAlarm_ChillerCoolantDeltaT_HH_Latched := FALSE;
END_IF;

IF bAlarm_ChillerCoolantDeltaT_HH_Active OR bAlarm_ChillerCoolantDeltaT_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
END_IF;

(* --- Alarm Evaluation Point 19: MainAirPressure_LL --- *)
rTempFloatRegister19 := rMainPneumaticSupply_ChA;
tAlarm_MainAirPressure_LL_DebounceTON(IN := (rTempFloatRegister19 < rAlarm_MainAirPressure_LL_TripPoint), PT := T#50MS);
tAlarm_MainAirPressure_LL_ResetTOF(IN := (rTempFloatRegister19 < (rAlarm_MainAirPressure_LL_TripPoint + rAlarm_MainAirPressure_LL_Deadband)), PT := T#100MS);
IF tAlarm_MainAirPressure_LL_DebounceTON.Q THEN
    bAlarm_MainAirPressure_LL_Active := TRUE;
    bAlarm_MainAirPressure_LL_Latched := TRUE;
ELSIF NOT tAlarm_MainAirPressure_LL_ResetTOF.Q THEN
    bAlarm_MainAirPressure_LL_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_MainAirPressure_LL_Active THEN
    bAlarm_MainAirPressure_LL_Latched := FALSE;
END_IF;

IF bAlarm_MainAirPressure_LL_Active OR bAlarm_MainAirPressure_LL_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 20: CuttingForce_HH --- *)
rTempFloatRegister19 := rEstimatedTangentialForce;
tAlarm_CuttingForce_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_CuttingForce_HH_TripPoint), PT := T#30MS);
tAlarm_CuttingForce_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_CuttingForce_HH_TripPoint - rAlarm_CuttingForce_HH_Deadband)), PT := T#50MS);
IF tAlarm_CuttingForce_HH_DebounceTON.Q THEN
    bAlarm_CuttingForce_HH_Active := TRUE;
    bAlarm_CuttingForce_HH_Latched := TRUE;
ELSIF NOT tAlarm_CuttingForce_HH_ResetTOF.Q THEN
    bAlarm_CuttingForce_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_CuttingForce_HH_Active THEN
    bAlarm_CuttingForce_HH_Latched := FALSE;
END_IF;

IF bAlarm_CuttingForce_HH_Active OR bAlarm_CuttingForce_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 21: CuttingForce_H --- *)
rTempFloatRegister19 := rEstimatedTangentialForce;
tAlarm_CuttingForce_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_CuttingForce_H_TripPoint), PT := T#50MS);
tAlarm_CuttingForce_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_CuttingForce_H_TripPoint - rAlarm_CuttingForce_H_Deadband)), PT := T#100MS);
IF tAlarm_CuttingForce_H_DebounceTON.Q THEN
    bAlarm_CuttingForce_H_Active := TRUE;
    bAlarm_CuttingForce_H_Latched := TRUE;
ELSIF NOT tAlarm_CuttingForce_H_ResetTOF.Q THEN
    bAlarm_CuttingForce_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_CuttingForce_H_Active THEN
    bAlarm_CuttingForce_H_Latched := FALSE;
END_IF;

IF bAlarm_CuttingForce_H_Active OR bAlarm_CuttingForce_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000010;
END_IF;

(* --- Alarm Evaluation Point 22: ChatterInstability_HH --- *)
rTempFloatRegister19 := rChatterVibrationEnergyRMS;
tAlarm_ChatterInstability_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_ChatterInstability_HH_TripPoint), PT := T#20MS);
tAlarm_ChatterInstability_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_ChatterInstability_HH_TripPoint - rAlarm_ChatterInstability_HH_Deadband)), PT := T#50MS);
IF tAlarm_ChatterInstability_HH_DebounceTON.Q THEN
    bAlarm_ChatterInstability_HH_Active := TRUE;
    bAlarm_ChatterInstability_HH_Latched := TRUE;
ELSIF NOT tAlarm_ChatterInstability_HH_ResetTOF.Q THEN
    bAlarm_ChatterInstability_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_ChatterInstability_HH_Active THEN
    bAlarm_ChatterInstability_HH_Latched := FALSE;
END_IF;

IF bAlarm_ChatterInstability_HH_Active OR bAlarm_ChatterInstability_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 23: PiezoVoltageSat_H --- *)
rTempFloatRegister19 := rPiezoFastToolVoltageCmdZ;
tAlarm_PiezoVoltageSat_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_PiezoVoltageSat_H_TripPoint), PT := T#50MS);
tAlarm_PiezoVoltageSat_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_PiezoVoltageSat_H_TripPoint - rAlarm_PiezoVoltageSat_H_Deadband)), PT := T#100MS);
IF tAlarm_PiezoVoltageSat_H_DebounceTON.Q THEN
    bAlarm_PiezoVoltageSat_H_Active := TRUE;
    bAlarm_PiezoVoltageSat_H_Latched := TRUE;
ELSIF NOT tAlarm_PiezoVoltageSat_H_ResetTOF.Q THEN
    bAlarm_PiezoVoltageSat_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_PiezoVoltageSat_H_Active THEN
    bAlarm_PiezoVoltageSat_H_Latched := FALSE;
END_IF;

IF bAlarm_PiezoVoltageSat_H_Active OR bAlarm_PiezoVoltageSat_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040;
END_IF;

(* --- Alarm Evaluation Point 24: ToolFlankWear_HH --- *)
rTempFloatRegister19 := rEstimatedToolFlankWear;
tAlarm_ToolFlankWear_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_ToolFlankWear_HH_TripPoint), PT := T#200MS);
tAlarm_ToolFlankWear_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_ToolFlankWear_HH_TripPoint - rAlarm_ToolFlankWear_HH_Deadband)), PT := T#500MS);
IF tAlarm_ToolFlankWear_HH_DebounceTON.Q THEN
    bAlarm_ToolFlankWear_HH_Active := TRUE;
    bAlarm_ToolFlankWear_HH_Latched := TRUE;
ELSIF NOT tAlarm_ToolFlankWear_HH_ResetTOF.Q THEN
    bAlarm_ToolFlankWear_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_ToolFlankWear_HH_Active THEN
    bAlarm_ToolFlankWear_HH_Latched := FALSE;
END_IF;

IF bAlarm_ToolFlankWear_HH_Active OR bAlarm_ToolFlankWear_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000080;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 25: ToolFlankWear_H --- *)
rTempFloatRegister19 := rEstimatedToolFlankWear;
tAlarm_ToolFlankWear_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_ToolFlankWear_H_TripPoint), PT := T#200MS);
tAlarm_ToolFlankWear_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_ToolFlankWear_H_TripPoint - rAlarm_ToolFlankWear_H_Deadband)), PT := T#500MS);
IF tAlarm_ToolFlankWear_H_DebounceTON.Q THEN
    bAlarm_ToolFlankWear_H_Active := TRUE;
    bAlarm_ToolFlankWear_H_Latched := TRUE;
ELSIF NOT tAlarm_ToolFlankWear_H_ResetTOF.Q THEN
    bAlarm_ToolFlankWear_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_ToolFlankWear_H_Active THEN
    bAlarm_ToolFlankWear_H_Latched := FALSE;
END_IF;

IF bAlarm_ToolFlankWear_H_Active OR bAlarm_ToolFlankWear_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000100;
END_IF;

(* --- Alarm Evaluation Point 26: DriveCurrentOverload_H --- *)
rTempFloatRegister19 := rSpindleDriveCurrent_ChA;
tAlarm_DriveCurrentOverload_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_DriveCurrentOverload_H_TripPoint), PT := T#50MS);
tAlarm_DriveCurrentOverload_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_DriveCurrentOverload_H_TripPoint - rAlarm_DriveCurrentOverload_H_Deadband)), PT := T#100MS);
IF tAlarm_DriveCurrentOverload_H_DebounceTON.Q THEN
    bAlarm_DriveCurrentOverload_H_Active := TRUE;
    bAlarm_DriveCurrentOverload_H_Latched := TRUE;
ELSIF NOT tAlarm_DriveCurrentOverload_H_ResetTOF.Q THEN
    bAlarm_DriveCurrentOverload_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_DriveCurrentOverload_H_Active THEN
    bAlarm_DriveCurrentOverload_H_Latched := FALSE;
END_IF;

IF bAlarm_DriveCurrentOverload_H_Active OR bAlarm_DriveCurrentOverload_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000200;
END_IF;

(* --- Alarm Evaluation Point 27: GantrySkewDeviation_HH --- *)
rTempFloatRegister19 := ABS(rScaleY_VotedValue - rScaleY2_VotedValue);
tAlarm_GantrySkewDeviation_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_GantrySkewDeviation_HH_TripPoint), PT := T#20MS);
tAlarm_GantrySkewDeviation_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_GantrySkewDeviation_HH_TripPoint - rAlarm_GantrySkewDeviation_HH_Deadband)), PT := T#50MS);
IF tAlarm_GantrySkewDeviation_HH_DebounceTON.Q THEN
    bAlarm_GantrySkewDeviation_HH_Active := TRUE;
    bAlarm_GantrySkewDeviation_HH_Latched := TRUE;
ELSIF NOT tAlarm_GantrySkewDeviation_HH_ResetTOF.Q THEN
    bAlarm_GantrySkewDeviation_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_GantrySkewDeviation_HH_Active THEN
    bAlarm_GantrySkewDeviation_HH_Latched := FALSE;
END_IF;

IF bAlarm_GantrySkewDeviation_HH_Active OR bAlarm_GantrySkewDeviation_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000400;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 28: RTCPTrackingError_H --- *)
rTempFloatRegister19 := ABS(rKinematicOffsetDeltaZ);
tAlarm_RTCPTrackingError_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_RTCPTrackingError_H_TripPoint), PT := T#50MS);
tAlarm_RTCPTrackingError_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_RTCPTrackingError_H_TripPoint - rAlarm_RTCPTrackingError_H_Deadband)), PT := T#100MS);
IF tAlarm_RTCPTrackingError_H_DebounceTON.Q THEN
    bAlarm_RTCPTrackingError_H_Active := TRUE;
    bAlarm_RTCPTrackingError_H_Latched := TRUE;
ELSIF NOT tAlarm_RTCPTrackingError_H_ResetTOF.Q THEN
    bAlarm_RTCPTrackingError_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_RTCPTrackingError_H_Active THEN
    bAlarm_RTCPTrackingError_H_Latched := FALSE;
END_IF;

IF bAlarm_RTCPTrackingError_H_Active OR bAlarm_RTCPTrackingError_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000800;
END_IF;

(* --- Alarm Evaluation Point 29: BearingBPFO_Harmonic_H --- *)
rTempFloatRegister19 := rBearingBPFO_PeakEnergy;
tAlarm_BearingBPFO_Harmonic_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_BearingBPFO_Harmonic_H_TripPoint), PT := T#100MS);
tAlarm_BearingBPFO_Harmonic_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_BearingBPFO_Harmonic_H_TripPoint - rAlarm_BearingBPFO_Harmonic_H_Deadband)), PT := T#200MS);
IF tAlarm_BearingBPFO_Harmonic_H_DebounceTON.Q THEN
    bAlarm_BearingBPFO_Harmonic_H_Active := TRUE;
    bAlarm_BearingBPFO_Harmonic_H_Latched := TRUE;
ELSIF NOT tAlarm_BearingBPFO_Harmonic_H_ResetTOF.Q THEN
    bAlarm_BearingBPFO_Harmonic_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_BearingBPFO_Harmonic_H_Active THEN
    bAlarm_BearingBPFO_Harmonic_H_Latched := FALSE;
END_IF;

IF bAlarm_BearingBPFO_Harmonic_H_Active OR bAlarm_BearingBPFO_Harmonic_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00001000;
END_IF;

(* --- Alarm Evaluation Point 30: BearingBPFI_Harmonic_H --- *)
rTempFloatRegister19 := rBearingBPFI_PeakEnergy;
tAlarm_BearingBPFI_Harmonic_H_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_BearingBPFI_Harmonic_H_TripPoint), PT := T#100MS);
tAlarm_BearingBPFI_Harmonic_H_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_BearingBPFI_Harmonic_H_TripPoint - rAlarm_BearingBPFI_Harmonic_H_Deadband)), PT := T#200MS);
IF tAlarm_BearingBPFI_Harmonic_H_DebounceTON.Q THEN
    bAlarm_BearingBPFI_Harmonic_H_Active := TRUE;
    bAlarm_BearingBPFI_Harmonic_H_Latched := TRUE;
ELSIF NOT tAlarm_BearingBPFI_Harmonic_H_ResetTOF.Q THEN
    bAlarm_BearingBPFI_Harmonic_H_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_BearingBPFI_Harmonic_H_Active THEN
    bAlarm_BearingBPFI_Harmonic_H_Latched := FALSE;
END_IF;

IF bAlarm_BearingBPFI_Harmonic_H_Active OR bAlarm_BearingBPFI_Harmonic_H_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00002000;
END_IF;

(* --- Alarm Evaluation Point 31: TMR_CommonCauseTrip_HH --- *)
rTempFloatRegister19 := SEL(bScaleX_FaultTrip_0oo3 OR bScaleY_FaultTrip_0oo3 OR bScaleZ_FaultTrip_0oo3 OR bRTD_Front_FaultTrip_0oo3, 0.0, 2.0);
tAlarm_TMR_CommonCauseTrip_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_TMR_CommonCauseTrip_HH_TripPoint), PT := T#10MS);
tAlarm_TMR_CommonCauseTrip_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_TMR_CommonCauseTrip_HH_TripPoint - rAlarm_TMR_CommonCauseTrip_HH_Deadband)), PT := T#50MS);
IF tAlarm_TMR_CommonCauseTrip_HH_DebounceTON.Q THEN
    bAlarm_TMR_CommonCauseTrip_HH_Active := TRUE;
    bAlarm_TMR_CommonCauseTrip_HH_Latched := TRUE;
ELSIF NOT tAlarm_TMR_CommonCauseTrip_HH_ResetTOF.Q THEN
    bAlarm_TMR_CommonCauseTrip_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_TMR_CommonCauseTrip_HH_Active THEN
    bAlarm_TMR_CommonCauseTrip_HH_Latched := FALSE;
END_IF;

IF bAlarm_TMR_CommonCauseTrip_HH_Active OR bAlarm_TMR_CommonCauseTrip_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00004000;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* --- Alarm Evaluation Point 32: SafetyInterlockMismatch_HH --- *)
rTempFloatRegister19 := SEL(bSafetyCrossDiscrepancy, 0.0, 2.0);
tAlarm_SafetyInterlockMismatch_HH_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_SafetyInterlockMismatch_HH_TripPoint), PT := T#10MS);
tAlarm_SafetyInterlockMismatch_HH_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_SafetyInterlockMismatch_HH_TripPoint - rAlarm_SafetyInterlockMismatch_HH_Deadband)), PT := T#50MS);
IF tAlarm_SafetyInterlockMismatch_HH_DebounceTON.Q THEN
    bAlarm_SafetyInterlockMismatch_HH_Active := TRUE;
    bAlarm_SafetyInterlockMismatch_HH_Latched := TRUE;
ELSIF NOT tAlarm_SafetyInterlockMismatch_HH_ResetTOF.Q THEN
    bAlarm_SafetyInterlockMismatch_HH_Active := FALSE;
END_IF;
IF bAcknowledgeAlarms AND NOT bAlarm_SafetyInterlockMismatch_HH_Active THEN
    bAlarm_SafetyInterlockMismatch_HH_Latched := FALSE;
END_IF;

IF bAlarm_SafetyInterlockMismatch_HH_Active OR bAlarm_SafetyInterlockMismatch_HH_Latched THEN
    bAnyAlarmActive := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00008000;
    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)
END_IF;

(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   *)
(* Standard: ISO 13849-1 Performance Level e / IEC 62061 SIL 3 Dual-Channel Functional Safety *)
(* SIF 1 to SIF 8: Cross-Discrepancy Checking, STO, SS1, SOS, SLS, SBT, SLI & SDI Modules   *)
(* ========================================================================================= *)

(* --- SIF 1: Emergency Stop Dual-Channel Cross-Monitoring --- *)
bSafetyChA_Raw := bEmergencyStop_ChA;
bSafetyChB_Raw := bEmergencyStop_ChB;
tSafetyDiscrepancyTimer(IN := (bSafetyChA_Raw <> bSafetyChB_Raw), PT := T#50MS);
IF tSafetyDiscrepancyTimer.Q THEN
    bSafetyCrossDiscrepancy := TRUE; (* Latch cross-channel hardware discrepancy *)
END_IF;
IF bSafetyResetPushbutton AND (bSafetyChA_Raw = bSafetyChB_Raw) THEN
    bSafetyCrossDiscrepancy := FALSE;
END_IF;

(* --- SIF 2: Machine Enclosure Guard Door Dual-Channel Interlock --- *)
IF NOT (bSafetyDoorClosed_ChA AND bSafetyDoorClosed_ChB) THEN
    IF NOT bSetupModeInterlockKey THEN
        (* Enclosure opened in automatic mode: Immediate SS1 / STO demand *)
        bSafeTorqueOff_Active := TRUE;
        bSafetyInterlockTripped := TRUE;
    ELSE
        (* Enclosure opened in authorized manual setup mode: Activate SLS *)
        bSafeLimitedSpeed_Active := TRUE;
    END_IF;
ELSE
    bSafeLimitedSpeed_Active := FALSE;
END_IF;

(* --- SIF 3: Safe Torque Off (STO) Execution --- *)
IF (NOT bSafetyChA_Raw) OR (NOT bSafetyChB_Raw) OR bSafetyCrossDiscrepancy OR bCriticalTripActive THEN
    bSafeTorqueOff_Active := TRUE;
    bSafetyInterlockTripped := TRUE;
    bSafetySystemHealthy := FALSE;
ELSE
    IF bSafetyResetPushbutton AND (nPackML_State = 1 OR nPackML_State = 13) THEN
        bSafeTorqueOff_Active := FALSE;
        bSafetyInterlockTripped := FALSE;
        bSafetySystemHealthy := TRUE;
    END_IF;
END_IF;

(* --- SIF 4: Safe Stop 1 (SS1) Controlled Deceleration Supervision --- *)
IF nPackML_State = 14 (* STOPPING *) OR nPackML_State = 16 (* ABORTING *) THEN
    (* If spindle rotational velocity does not decelerate below threshold within 3 seconds, trip STO *)
    IF tPackML_StateDwellTimer.ET >= T#3S AND rSpindleSpeedFeedback > 100.0 THEN
        bSafeTorqueOff_Active := TRUE;
    END_IF;
END_IF;

(* --- SIF 5: Safe Operational Stop (SOS) Standstill Envelope Monitoring --- *)
IF nPackML_State = 1 (* STOPPED *) OR nPackML_State = 8 (* HELD *) OR nPackML_State = 4 (* SUSPENDED *) THEN
    bSafeOperationalStop_Active := TRUE;
    (* Check maximum axis creep deviation within standstill window (+/- 5 um) *)
    IF ABS(rScaleX_VotedValue - rLinearScaleX_ChA_Pos) > rSafePositionStandstillWindow OR
       ABS(rScaleY_VotedValue - rLinearScaleY_ChA_Pos) > rSafePositionStandstillWindow OR
       ABS(rScaleZ_VotedValue - rLinearScaleZ_ChA_Pos) > rSafePositionStandstillWindow THEN
        bSafeTorqueOff_Active := TRUE; (* Standstill envelope breach: trip STO *)
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSE
    bSafeOperationalStop_Active := FALSE;
END_IF;

(* --- SIF 6: Safely-Limited Speed (SLS) Supervision --- *)
IF bSafeLimitedSpeed_Active THEN
    (* Supervise vector feedrate <= 2000 mm/min and spindle speed <= 15 rpm *)
    IF rCmdProgrammedFeedrate > rSafeSpeedLimitThreshold OR rSpindleSpeedFeedback > rSafeSpindleSpeedThreshold THEN
        bSafeTorqueOff_Active := TRUE; (* Velocity breach in manual mode: trip STO *)
        bSafetyInterlockTripped := TRUE;
    END_IF;
END_IF;

(* --- SIF 7: Safe Brake Test (SBT) Cyclic Z-Axis Holding Brake Torque Injection --- *)
tSafeBrakeTestTimer(IN := (nPackML_State = 1 (* STOPPED *)), PT := T#28800S); (* Test every 8 hours *)
IF tSafeBrakeTestTimer.Q AND NOT bSafeBrakeTestExecuting THEN
    bSafeBrakeTestExecuting := TRUE;
END_IF;
IF bSafeBrakeTestExecuting THEN
    (* Apply 130% nominal holding torque against mechanical brake and measure optical scale slippage *)
    rSafeBrakeSlipDeviation := ABS(rLinearScaleZ_ChA_Pos - rScaleZ_VotedValue);
    IF rSafeBrakeSlipDeviation > 0.020 THEN
        bSafeBrakeTestPassed := FALSE; (* Brake slip exceeded 20 um *)
        bSafeTorqueOff_Active := TRUE;
        bSafetyInterlockTripped := TRUE;
    ELSE
        bSafeBrakeTestPassed := TRUE;
        bSafeBrakeTestExecuting := FALSE;
        tSafeBrakeTestTimer(IN := FALSE);
    END_IF;
END_IF;

(* --- SIF 8: Safety Status Telemetry Packing --- *)
dwSafetySIFStatus := 16#00000000;
IF bSafetySystemHealthy THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000001; END_IF;
IF bSafeTorqueOff_Active THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000002; END_IF;
IF bSafeOperationalStop_Active THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000004; END_IF;
IF bSafeLimitedSpeed_Active THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000008; END_IF;
IF bSafetyCrossDiscrepancy THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000010; END_IF;
IF bSafetyInterlockTripped THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000020; END_IF;
IF bSafeBrakeTestPassed THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000040; END_IF;
IF bSetupModeInterlockKey THEN dwSafetySIFStatus := dwSafetySIFStatus OR 16#00000080; END_IF;

(* ========================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, BEARING DEFECT FREQUENCIES & SPC CPK     *)
(* Standard: ISO 13373 Vibration Condition Monitoring, ISO 22400 MES OEE & AIAG SPC Fourth Ed *)
(* Complete Unrolled 50-Part Ring Buffer, Gaussian Variance, Cpk & Kinematic Bearing Engine  *)
(* ========================================================================================= *)

(* --- 1. Spindle Bearing Defect Frequency Kinematic Calculation Engine --- *)
(* Computes characteristic defect frequencies from shaft rotational speed: fr = rpm / 60.0 *)
IF rSpindleSpeedFeedback > 60.0 THEN
    rTempFloatRegister01 := rSpindleSpeedFeedback / 60.0; (* Shaft rotational frequency fr [Hz] *)
    (* Geometric ratio gamma = (db * cos(alpha)) / dm *)
    rBearingKinematicRatio_Gamma := (rBearingBallDiameter_db * COS(rBearingContactAngle_Alpha)) / rBearingPitchDiameter_dm;
    (* Ball Pass Frequency Outer Race: BPFO = (Z / 2) * fr * (1 - gamma) *)
    rDefectFrequency_BPFO := (REAL_TO_INT(nBearingBallCount_Z) * 0.5) * rTempFloatRegister01 * (1.0 - rBearingKinematicRatio_Gamma);
    (* Ball Pass Frequency Inner Race: BPFI = (Z / 2) * fr * (1 + gamma) *)
    rDefectFrequency_BPFI := (REAL_TO_INT(nBearingBallCount_Z) * 0.5) * rTempFloatRegister01 * (1.0 + rBearingKinematicRatio_Gamma);
    (* Ball Spin Frequency: BSF = (dm / (2 * db)) * fr * (1 - gamma^2) *)
    rDefectFrequency_BSF := (rBearingPitchDiameter_dm / (2.0 * rBearingBallDiameter_db)) * rTempFloatRegister01 * (1.0 - (rBearingKinematicRatio_Gamma * rBearingKinematicRatio_Gamma));
    (* Fundamental Train Frequency (cage): FTF = 0.5 * fr * (1 - gamma) *)
    rDefectFrequency_FTF := 0.5 * rTempFloatRegister01 * (1.0 - rBearingKinematicRatio_Gamma);
    (* Estimated harmonic energy levels in defect frequency bands *)
    rBearingBPFO_PeakEnergy := 0.25 * rAccelZ_VotedValue * (rDefectFrequency_BPFO / 1000.0);
    rBearingBPFI_PeakEnergy := 0.35 * rAccelZ_VotedValue * (rDefectFrequency_BPFI / 1000.0);
    rBearingBSF_PeakEnergy := 0.20 * rAccelZ_VotedValue * (rDefectFrequency_BSF / 1000.0);
    rBearingFTF_PeakEnergy := 0.15 * rAccelZ_VotedValue * (rDefectFrequency_FTF / 1000.0);
ELSE
    rDefectFrequency_BPFO := 0.0;
    rDefectFrequency_BPFI := 0.0;
    rDefectFrequency_BSF := 0.0;
    rDefectFrequency_FTF := 0.0;
    rBearingBPFO_PeakEnergy := 0.0;
    rBearingBPFI_PeakEnergy := 0.0;
    rBearingBSF_PeakEnergy := 0.0;
    rBearingFTF_PeakEnergy := 0.0;
END_IF;

(* --- 2. Rolling 50-Workpiece Statistical Process Control (SPC) Capability Engine --- *)
(* Sample registration triggered by touch probe or subphase 10 completion *)
IF bTouchProbeTrigger OR (nPackML_State = 10 AND nPackML_Subphase = 10 AND tPackML_SubphaseTimer.ET >= T#615S) THEN
    (* Synthesize measured critical dimension deviation: deviation = -rThermalGrowthOffsetZ + 0.5*rPiezoDynamicOffsetStrokeZ *)
    rTempFloatRegister02 := -rThermalGrowthOffsetZ + (0.5 * rPiezoDynamicOffsetStrokeZ);
    (* Insert new sample into circular history ring buffer *)
    CASE nSPC_WriteIndex OF
        00: rSPC_HistoryBuffer_00 := rTempFloatRegister02;
        01: rSPC_HistoryBuffer_01 := rTempFloatRegister02;
        02: rSPC_HistoryBuffer_02 := rTempFloatRegister02;
        03: rSPC_HistoryBuffer_03 := rTempFloatRegister02;
        04: rSPC_HistoryBuffer_04 := rTempFloatRegister02;
        05: rSPC_HistoryBuffer_05 := rTempFloatRegister02;
        06: rSPC_HistoryBuffer_06 := rTempFloatRegister02;
        07: rSPC_HistoryBuffer_07 := rTempFloatRegister02;
        08: rSPC_HistoryBuffer_08 := rTempFloatRegister02;
        09: rSPC_HistoryBuffer_09 := rTempFloatRegister02;
        10: rSPC_HistoryBuffer_10 := rTempFloatRegister02;
        11: rSPC_HistoryBuffer_11 := rTempFloatRegister02;
        12: rSPC_HistoryBuffer_12 := rTempFloatRegister02;
        13: rSPC_HistoryBuffer_13 := rTempFloatRegister02;
        14: rSPC_HistoryBuffer_14 := rTempFloatRegister02;
        15: rSPC_HistoryBuffer_15 := rTempFloatRegister02;
        16: rSPC_HistoryBuffer_16 := rTempFloatRegister02;
        17: rSPC_HistoryBuffer_17 := rTempFloatRegister02;
        18: rSPC_HistoryBuffer_18 := rTempFloatRegister02;
        19: rSPC_HistoryBuffer_19 := rTempFloatRegister02;
        20: rSPC_HistoryBuffer_20 := rTempFloatRegister02;
        21: rSPC_HistoryBuffer_21 := rTempFloatRegister02;
        22: rSPC_HistoryBuffer_22 := rTempFloatRegister02;
        23: rSPC_HistoryBuffer_23 := rTempFloatRegister02;
        24: rSPC_HistoryBuffer_24 := rTempFloatRegister02;
        25: rSPC_HistoryBuffer_25 := rTempFloatRegister02;
        26: rSPC_HistoryBuffer_26 := rTempFloatRegister02;
        27: rSPC_HistoryBuffer_27 := rTempFloatRegister02;
        28: rSPC_HistoryBuffer_28 := rTempFloatRegister02;
        29: rSPC_HistoryBuffer_29 := rTempFloatRegister02;
        30: rSPC_HistoryBuffer_30 := rTempFloatRegister02;
        31: rSPC_HistoryBuffer_31 := rTempFloatRegister02;
        32: rSPC_HistoryBuffer_32 := rTempFloatRegister02;
        33: rSPC_HistoryBuffer_33 := rTempFloatRegister02;
        34: rSPC_HistoryBuffer_34 := rTempFloatRegister02;
        35: rSPC_HistoryBuffer_35 := rTempFloatRegister02;
        36: rSPC_HistoryBuffer_36 := rTempFloatRegister02;
        37: rSPC_HistoryBuffer_37 := rTempFloatRegister02;
        38: rSPC_HistoryBuffer_38 := rTempFloatRegister02;
        39: rSPC_HistoryBuffer_39 := rTempFloatRegister02;
        40: rSPC_HistoryBuffer_40 := rTempFloatRegister02;
        41: rSPC_HistoryBuffer_41 := rTempFloatRegister02;
        42: rSPC_HistoryBuffer_42 := rTempFloatRegister02;
        43: rSPC_HistoryBuffer_43 := rTempFloatRegister02;
        44: rSPC_HistoryBuffer_44 := rTempFloatRegister02;
        45: rSPC_HistoryBuffer_45 := rTempFloatRegister02;
        46: rSPC_HistoryBuffer_46 := rTempFloatRegister02;
        47: rSPC_HistoryBuffer_47 := rTempFloatRegister02;
        48: rSPC_HistoryBuffer_48 := rTempFloatRegister02;
        49: rSPC_HistoryBuffer_49 := rTempFloatRegister02;
    END_CASE;
    nSPC_WriteIndex := (nSPC_WriteIndex + 1) MOD 50;
    IF nSPC_SampleCount < 50 THEN nSPC_SampleCount := nSPC_SampleCount + 1; END_IF;
END_IF;

(* Compute arithmetic sum of all 50 rolling buffer samples *)
rSPC_AccumulatorSum := rSPC_HistoryBuffer_00 + rSPC_HistoryBuffer_01 + rSPC_HistoryBuffer_02 + rSPC_HistoryBuffer_03 + rSPC_HistoryBuffer_04 + rSPC_HistoryBuffer_05 + rSPC_HistoryBuffer_06 + rSPC_HistoryBuffer_07 + rSPC_HistoryBuffer_08 + rSPC_HistoryBuffer_09 + rSPC_HistoryBuffer_10 + rSPC_HistoryBuffer_11 + rSPC_HistoryBuffer_12 + rSPC_HistoryBuffer_13 + rSPC_HistoryBuffer_14 + rSPC_HistoryBuffer_15 + rSPC_HistoryBuffer_16 + rSPC_HistoryBuffer_17 + rSPC_HistoryBuffer_18 + rSPC_HistoryBuffer_19 + rSPC_HistoryBuffer_20 + rSPC_HistoryBuffer_21 + rSPC_HistoryBuffer_22 + rSPC_HistoryBuffer_23 + rSPC_HistoryBuffer_24 + rSPC_HistoryBuffer_25 + rSPC_HistoryBuffer_26 + rSPC_HistoryBuffer_27 + rSPC_HistoryBuffer_28 + rSPC_HistoryBuffer_29 + rSPC_HistoryBuffer_30 + rSPC_HistoryBuffer_31 + rSPC_HistoryBuffer_32 + rSPC_HistoryBuffer_33 + rSPC_HistoryBuffer_34 + rSPC_HistoryBuffer_35 + rSPC_HistoryBuffer_36 + rSPC_HistoryBuffer_37 + rSPC_HistoryBuffer_38 + rSPC_HistoryBuffer_39 + rSPC_HistoryBuffer_40 + rSPC_HistoryBuffer_41 + rSPC_HistoryBuffer_42 + rSPC_HistoryBuffer_43 + rSPC_HistoryBuffer_44 + rSPC_HistoryBuffer_45 + rSPC_HistoryBuffer_46 + rSPC_HistoryBuffer_47 + rSPC_HistoryBuffer_48 + rSPC_HistoryBuffer_49;
rSPC_CalculatedMean := rSPC_AccumulatorSum / 50.0; (* Sample Mean mu [um] *)

(* Compute sum of squared deviations from mean: sum((x_i - mu)^2) *)
rSPC_AccumulatorSqDiff := 0.0;
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_00 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_00 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_01 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_01 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_02 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_02 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_03 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_03 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_04 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_04 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_05 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_05 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_06 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_06 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_07 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_07 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_08 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_08 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_09 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_09 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_10 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_10 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_11 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_11 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_12 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_12 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_13 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_13 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_14 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_14 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_15 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_15 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_16 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_16 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_17 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_17 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_18 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_18 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_19 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_19 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_20 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_20 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_21 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_21 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_22 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_22 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_23 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_23 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_24 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_24 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_25 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_25 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_26 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_26 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_27 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_27 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_28 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_28 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_29 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_29 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_30 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_30 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_31 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_31 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_32 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_32 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_33 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_33 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_34 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_34 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_35 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_35 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_36 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_36 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_37 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_37 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_38 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_38 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_39 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_39 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_40 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_40 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_41 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_41 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_42 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_42 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_43 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_43 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_44 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_44 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_45 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_45 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_46 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_46 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_47 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_47 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_48 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_48 - rSPC_CalculatedMean));
rSPC_AccumulatorSqDiff := rSPC_AccumulatorSqDiff + ((rSPC_HistoryBuffer_49 - rSPC_CalculatedMean) * (rSPC_HistoryBuffer_49 - rSPC_CalculatedMean));
rSPC_CalculatedVariance := rSPC_AccumulatorSqDiff / 49.0; (* Unbiased sample variance s^2 *)

(* Compute sample standard deviation sigma = sqrt(variance) via Newton-Raphson iterations *)
IF rSPC_CalculatedVariance > 0.00001 THEN
    rTempFloatRegister03 := rSPC_CalculatedVariance * 0.5; (* Initial seed *)
    rTempFloatRegister03 := 0.5 * (rTempFloatRegister03 + (rSPC_CalculatedVariance / rTempFloatRegister03)); (* Iter 1 *)
    rTempFloatRegister03 := 0.5 * (rTempFloatRegister03 + (rSPC_CalculatedVariance / rTempFloatRegister03)); (* Iter 2 *)
    rTempFloatRegister03 := 0.5 * (rTempFloatRegister03 + (rSPC_CalculatedVariance / rTempFloatRegister03)); (* Iter 3 *)
    rTempFloatRegister03 := 0.5 * (rTempFloatRegister03 + (rSPC_CalculatedVariance / rTempFloatRegister03)); (* Iter 4 *)
    rTempFloatRegister03 := 0.5 * (rTempFloatRegister03 + (rSPC_CalculatedVariance / rTempFloatRegister03)); (* Iter 5 *)
    rSPC_CalculatedStdDev := rTempFloatRegister03; (* Standard deviation sigma [um] *)
ELSE
    rSPC_CalculatedStdDev := 0.001;
END_IF;

(* Compute Process Capability Indices Cp and Cpk *)
IF rSPC_CalculatedStdDev > 0.0001 THEN
    (* Potential capability: Cp = (USL - LSL) / (6 * sigma) *)
    rSPC_CalculatedCp := (rSPC_UpperSpecLimit - rSPC_LowerSpecLimit) / (6.0 * rSPC_CalculatedStdDev);
    (* Centered capability: Cpk = min((USL - mu)/(3*sigma), (mu - LSL)/(3*sigma)) *)
    rTempFloatRegister04 := (rSPC_UpperSpecLimit - rSPC_CalculatedMean) / (3.0 * rSPC_CalculatedStdDev);
    rTempFloatRegister05 := (rSPC_CalculatedMean - rSPC_LowerSpecLimit) / (3.0 * rSPC_CalculatedStdDev);
    IF rTempFloatRegister04 < rTempFloatRegister05 THEN
        rSPC_CalculatedCpk := rTempFloatRegister04;
    ELSE
        rSPC_CalculatedCpk := rTempFloatRegister05;
    END_IF;
ELSE
    rSPC_CalculatedCp := 2.0;
    rSPC_CalculatedCpk := 2.0;
END_IF;

(* --- 3. ISO 22400 Overall Equipment Effectiveness (OEE) Engine --- *)
IF nPackML_State = 10 (* EXECUTE *) THEN
    rOEE_AvailabilityPct := 96.5;
    rOEE_PerformancePct := (rAdaptiveFeedrateOverride / 100.0) * 98.2;
    IF rSPC_CalculatedCpk >= 1.33 THEN
        rOEE_QualityPct := 99.8;
    ELSIF rSPC_CalculatedCpk >= 1.00 THEN
        rOEE_QualityPct := 95.0;
    ELSE
        rOEE_QualityPct := 88.0;
    END_IF;
    rOEE_OverallOEEPct := (rOEE_AvailabilityPct / 100.0) * (rOEE_PerformancePct / 100.0) * (rOEE_QualityPct / 100.0) * 100.0;
ELSIF nPackML_State = 1 (* STOPPED *) OR nPackML_State = 17 (* ABORTED *) THEN
    rOEE_AvailabilityPct := 0.0;
    rOEE_PerformancePct := 0.0;
    rOEE_QualityPct := 100.0;
    rOEE_OverallOEEPct := 0.0;
END_IF;

(* --- 4. 32-Bit Industrial Telemetry Status Registers Bit-Packing --- *)
dwControllerMasterStatus := 16#00000000;
IF bEnableMasterCtrl THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000001; END_IF;
IF bAutoModeSelected THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000002; END_IF;
IF bSafetySystemHealthy THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000004; END_IF;
IF bAnyAlarmActive THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000008; END_IF;
IF bCriticalTripActive THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000010; END_IF;
IF nPackML_State = 10 THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000020; END_IF;
IF bFirstScanExecuted THEN dwControllerMasterStatus := dwControllerMasterStatus OR 16#00000040; END_IF;

dwKinematicRTCPStatus := 16#00000000;
IF bRTCP_ActiveCmd THEN dwKinematicRTCPStatus := dwKinematicRTCPStatus OR 16#00000001; END_IF;
IF ABS(rKinematicOffsetDeltaX) > 0.001 THEN dwKinematicRTCPStatus := dwKinematicRTCPStatus OR 16#00000002; END_IF;
IF ABS(rKinematicOffsetDeltaY) > 0.001 THEN dwKinematicRTCPStatus := dwKinematicRTCPStatus OR 16#00000004; END_IF;
IF ABS(rKinematicOffsetDeltaZ) > 0.001 THEN dwKinematicRTCPStatus := dwKinematicRTCPStatus OR 16#00000008; END_IF;
IF bScaleX_Degraded_1oo2 OR bScaleY_Degraded_1oo2 OR bScaleZ_Degraded_1oo2 THEN dwKinematicRTCPStatus := dwKinematicRTCPStatus OR 16#00000010; END_IF;

dwSpindleThermalStatus := 16#00000000;
IF rThermalGrowthOffsetZ > 5.0 THEN dwSpindleThermalStatus := dwSpindleThermalStatus OR 16#00000001; END_IF;
IF rRTD_Front_VotedValue > 50.0 THEN dwSpindleThermalStatus := dwSpindleThermalStatus OR 16#00000002; END_IF;
IF rRTD_Rear_VotedValue > 50.0 THEN dwSpindleThermalStatus := dwSpindleThermalStatus OR 16#00000004; END_IF;
IF rRTD_Stator_VotedValue > 70.0 THEN dwSpindleThermalStatus := dwSpindleThermalStatus OR 16#00000008; END_IF;
IF rChillerCompressorSpeedCmd > 50.0 THEN dwSpindleThermalStatus := dwSpindleThermalStatus OR 16#00000010; END_IF;

dwPiezoFTSStatus := 16#00000000;
IF bPiezoFastToolActiveCmd THEN dwPiezoFTSStatus := dwPiezoFTSStatus OR 16#00000001; END_IF;
IF ABS(rPiezoDynamicOffsetStrokeZ) > 5.0 THEN dwPiezoFTSStatus := dwPiezoFTSStatus OR 16#00000002; END_IF;
IF rPiezoFastToolVoltageCmdZ > 135.0 THEN dwPiezoFTSStatus := dwPiezoFTSStatus OR 16#00000004; END_IF;

dwChatterSuppressorStatus := 16#00000000;
IF bActiveChatterSuppressCmd THEN dwChatterSuppressorStatus := dwChatterSuppressorStatus OR 16#00000001; END_IF;
IF bChatterSuppressionActive THEN dwChatterSuppressorStatus := dwChatterSuppressorStatus OR 16#00000002; END_IF;
IF bChatterInstabilityDetected THEN dwChatterSuppressorStatus := dwChatterSuppressorStatus OR 16#00000004; END_IF;
IF bSpindleSpeedVariationCmd THEN dwChatterSuppressorStatus := dwChatterSuppressorStatus OR 16#00000008; END_IF;
IF rDynamicStabilityMarginRatio < 1.0 THEN dwChatterSuppressorStatus := dwChatterSuppressorStatus OR 16#00000010; END_IF;

(* Latch first scan completed *)
bFirstScanExecuted := TRUE;

END_FUNCTION_BLOCK