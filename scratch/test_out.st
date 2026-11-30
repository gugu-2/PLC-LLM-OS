FUNCTION_BLOCK FB_Automotive_BIW_RollerHemmingFramingStation
(*
====================================================================================================
 AUTOMOTIVE BODY-IN-WHITE (BIW) GEOMETRICAL FRAMING & HIGH-SPEED ROLLER HEMMING SYSTEM
 Architecture: Dual-Robot Cooperative Cell (Side Outer Panels, Wheelhouse, Door Sash & Roof Bows)
 Tooling: Active Dynamic Piezoelectric Normal Force Roller Tool & High-Speed Optical Seam Tracking
 Compliance Standards:
   - IEC 61131-3 3rd Edition (Deterministic Industrial Automation Control Programming)
   - ISO 13849-1:2023 Category 4, Performance Level e (Dual-Channel Monitored Safety Interlocks)
   - ANSI/ISA-18.2-2016 (Management of Alarm Systems for the Process & Manufacturing Industries)
   - ANSI/RIA R15.06-2012 / ISO 10218-1/2:2011 (Industrial Robots and Robot Systems - Safety)
   - DIN EN ISO 14555 / VDMA 24582 (Automotive Sheet Metal Hemming & Joining Quality Specifications)
 First-Principles Cyber-Physical Model:
   - 8-State Discrete State-Space Formulation: x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - y_est[k])
   - Receding Horizon Model Predictive Control (MPC): Horizon N=8 unrolled forward-backward adjoint
   - Plastic hinge bending moment (Mp = sigma_y * t^2 / 4) with strain hardening and roll-in creep
   - 2oo3 Triple Modular Redundancy (TMR) across 4 sensor triads with bumpless degradation
====================================================================================================
*)
VAR_INPUT
    (* --- Station Master Controls & Operating Modes --- *)
    bEnable : BOOL; (* Master station execution enable command [-] *)
    bReset : BOOL; (* System fault reset command [-] *)
    bAutoMode : BOOL; (* Station automatic cycle mode request [-] *)
    bManualMode : BOOL; (* Station manual jog/setup mode request [-] *)
    bCycleStart : BOOL; (* Production sequence cycle start pulse [-] *)
    bCycleHalt : BOOL; (* Sequence cycle hold/pause request [-] *)
    bAckFault : BOOL; (* Operator alarm acknowledge push button [-] *)
    bOperatorPresence : BOOL; (* Operator cell manual loading presence verification [-] *)
    bDryRunMode : BOOL; (* Dry cycle simulation mode without material clamping [-] *)
    bTeachModeActive : BOOL; (* Robot path lead-through teach mode active [-] *)
    bSkidInPosition : BOOL; (* Tooling skid pallet locked in framing station datum [-] *)
    bVehicleBodyPresent : BOOL; (* Optical laser presence verification of vehicle body shell [-] *)
    nVehicleModelID : DINT; (* Vehicle architecture platform variant ID: 101=Sedan, 102=SUV, 103=EV_Crossover [-] *)

    (* --- Functional Safety ISO 13849-1 Cat 4 / PL e Dual-Channel Inputs --- *)
    bEmergencyStop_ChA : BOOL; (* Dual-channel emergency stop circuit Channel A [-] *)
    bEmergencyStop_ChB : BOOL; (* Dual-channel emergency stop circuit Channel B [-] *)
    bSafetyGate_ChA : BOOL; (* Dual-channel cell perimeter safety interlock gate Channel A [-] *)
    bSafetyGate_ChB : BOOL; (* Dual-channel cell perimeter safety interlock gate Channel B [-] *)
    bLightCurtain_ChA : BOOL; (* Optical muting perimeter safety light curtain Channel A [-] *)
    bLightCurtain_ChB : BOOL; (* Optical muting perimeter safety light curtain Channel B [-] *)
    bSafetyDumpValveSpool_Feedback : BOOL; (* Monitored safety pneumatic dump valve spool position [-] *)
    bRobotA_SafetyFeedback : BOOL; (* Robot A Safe Operation Stop (SOS) channel feedback [-] *)
    bRobotB_SafetyFeedback : BOOL; (* Robot B Safe Operation Stop (SOS) channel feedback [-] *)
    bMutingSensor1 : BOOL; (* Optical muting entry sensor 1 for skid conveyor infeed [-] *)
    bMutingSensor2 : BOOL; (* Optical muting entry sensor 2 for skid conveyor infeed [-] *)

    (* --- 2oo3 TMR Triad 1: Roller Tool Normal Force Transducers --- *)
    rRollerForce_ChA : REAL; (* Piezo quartz force transducer Channel A [kN] *)
    rRollerForce_ChB : REAL; (* Piezo quartz force transducer Channel B [kN] *)
    rRollerForce_ChC : REAL; (* Piezo quartz force transducer Channel C [kN] *)

    (* --- 2oo3 TMR Triad 2: 6-Axis Robot TCP Position Feedback --- *)
    rRobotTCP_Z_ChA : REAL; (* High-precision secondary encoder Z-height Channel A [mm] *)
    rRobotTCP_Z_ChB : REAL; (* High-precision secondary encoder Z-height Channel B [mm] *)
    rRobotTCP_Z_ChC : REAL; (* High-precision secondary encoder Z-height Channel C [mm] *)

    (* --- 2oo3 TMR Triad 3: Framing Geo-Clamp Main Header Pressure --- *)
    rClampPressure_ChA : REAL; (* Main pneumatic clamping manifold pressure sensor A [bar] *)
    rClampPressure_ChB : REAL; (* Main pneumatic clamping manifold pressure sensor B [bar] *)
    rClampPressure_ChC : REAL; (* Main pneumatic clamping manifold pressure sensor C [bar] *)

    (* --- 2oo3 TMR Triad 4: High-Speed Laser Gap & Flushness Triangulation --- *)
    rLaserGap_ChA : REAL; (* Optical blue laser seam triangulation sensor A [mm] *)
    rLaserGap_ChB : REAL; (* Optical blue laser seam triangulation sensor B [mm] *)
    rLaserGap_ChC : REAL; (* Optical blue laser seam triangulation sensor C [mm] *)

    (* --- Material Rheology & Geometrical Properties --- *)
    rSheetThickness_Nominal : REAL; (* Programmed outer sheet metal nominal thickness [mm] *)
    rSheetYieldStrength_Mpa : REAL; (* Flange steel/aluminum yield strength Rp0.2 [MPa] *)
    rSheetElasticModulus_GPa : REAL; (* Material Young modulus of elasticity [GPa] *)
    rSheetHardeningExponent_n : REAL; (* Hollomon strain hardening exponent n [-] *)
    rSheetAnisotropy_r0 : REAL; (* Lankford plastic strain ratio r0 at 0 deg rolling direction [-] *)
    rSheetAnisotropy_r90 : REAL; (* Lankford plastic strain ratio r90 at 90 deg rolling direction [-] *)
    rSheetCoatingWeight_gsm : REAL; (* Zinc/galvannealed anti-corrosion coating mass [g/m2] *)
    rFlangeInitialAngle_deg : REAL; (* Upstanding flange pre-bend angle before hemming [deg] *)
    rFlangeLength_mm : REAL; (* Nominal flange standing height along panel contour [mm] *)
    rFlangeTargetRadius_mm : REAL; (* Finished hemming outer corner bend radius [mm] *)

    (* --- Process Parameters & Sensor Telemetry --- *)
    rHemmingPathFeedrate_Set : REAL; (* Programmed roller hemming linear travel feedrate [m/min] *)
    rPiezoActuatorTemp_degC : REAL; (* Roller head active dynamic piezo actuator core temperature [deg C] *)
    rRollerSpindleVibration_RMS : REAL; (* Accelerometer RMS vibration velocity on hemming roller spindle [mm/s] *)
    rVisionFlangeAngle_deg : REAL; (* 3D stereo vision measured live flange profile orientation [deg] *)
    rLaserBrazingSeamGap_mm : REAL; (* Roof ditch laser brazing joint optical seam gap clearance [mm] *)
    rLaserWireFeedSpeed_mpm : REAL; (* Cold-wire feeder actual wire feed speed [m/min] *)
    rLaserOpticTemperature_degC : REAL; (* Laser processing head protective glass temperature [deg C] *)
    rRobotTrackingLag_mm : REAL; (* Real-time difference between robot target trajectory and encoder position [mm] *)

    (* --- Robot A 6-Axis Servo Motor Currents --- *)
    rRobotA_JointCurrent_A1 : REAL; (* Robot A Joint 1 motor current [A] *)
    rRobotA_JointCurrent_A2 : REAL; (* Robot A Joint 2 motor current [A] *)
    rRobotA_JointCurrent_A3 : REAL; (* Robot A Joint 3 motor current [A] *)
    rRobotA_JointCurrent_A4 : REAL; (* Robot A Joint 4 motor current [A] *)
    rRobotA_JointCurrent_A5 : REAL; (* Robot A Joint 5 motor current [A] *)
    rRobotA_JointCurrent_A6 : REAL; (* Robot A Joint 6 motor current [A] *)

    (* --- Robot B 6-Axis Servo Motor Currents --- *)
    rRobotB_JointCurrent_A1 : REAL; (* Robot B Joint 1 motor current [A] *)
    rRobotB_JointCurrent_A2 : REAL; (* Robot B Joint 2 motor current [A] *)
    rRobotB_JointCurrent_A3 : REAL; (* Robot B Joint 3 motor current [A] *)
    rRobotB_JointCurrent_A4 : REAL; (* Robot B Joint 4 motor current [A] *)
    rRobotB_JointCurrent_A5 : REAL; (* Robot B Joint 5 motor current [A] *)
    rRobotB_JointCurrent_A6 : REAL; (* Robot B Joint 6 motor current [A] *)

    (* --- 32 Framing Geo-Clamp Position Proximity Sensors --- *)
    bClampClosedSensor_01 : BOOL; (* Proximity sensor for pneumatic geo-clamp 01 closed [-] *)
    bClampOpenedSensor_01 : BOOL; (* Proximity sensor for pneumatic geo-clamp 01 opened [-] *)
    bClampClosedSensor_02 : BOOL; (* Proximity sensor for pneumatic geo-clamp 02 closed [-] *)
    bClampOpenedSensor_02 : BOOL; (* Proximity sensor for pneumatic geo-clamp 02 opened [-] *)
    bClampClosedSensor_03 : BOOL; (* Proximity sensor for pneumatic geo-clamp 03 closed [-] *)
    bClampOpenedSensor_03 : BOOL; (* Proximity sensor for pneumatic geo-clamp 03 opened [-] *)
    bClampClosedSensor_04 : BOOL; (* Proximity sensor for pneumatic geo-clamp 04 closed [-] *)
    bClampOpenedSensor_04 : BOOL; (* Proximity sensor for pneumatic geo-clamp 04 opened [-] *)
    bClampClosedSensor_05 : BOOL; (* Proximity sensor for pneumatic geo-clamp 05 closed [-] *)
    bClampOpenedSensor_05 : BOOL; (* Proximity sensor for pneumatic geo-clamp 05 opened [-] *)
    bClampClosedSensor_06 : BOOL; (* Proximity sensor for pneumatic geo-clamp 06 closed [-] *)
    bClampOpenedSensor_06 : BOOL; (* Proximity sensor for pneumatic geo-clamp 06 opened [-] *)
    bClampClosedSensor_07 : BOOL; (* Proximity sensor for pneumatic geo-clamp 07 closed [-] *)
    bClampOpenedSensor_07 : BOOL; (* Proximity sensor for pneumatic geo-clamp 07 opened [-] *)
    bClampClosedSensor_08 : BOOL; (* Proximity sensor for pneumatic geo-clamp 08 closed [-] *)
    bClampOpenedSensor_08 : BOOL; (* Proximity sensor for pneumatic geo-clamp 08 opened [-] *)
    bClampClosedSensor_09 : BOOL; (* Proximity sensor for pneumatic geo-clamp 09 closed [-] *)
    bClampOpenedSensor_09 : BOOL; (* Proximity sensor for pneumatic geo-clamp 09 opened [-] *)
    bClampClosedSensor_10 : BOOL; (* Proximity sensor for pneumatic geo-clamp 10 closed [-] *)
    bClampOpenedSensor_10 : BOOL; (* Proximity sensor for pneumatic geo-clamp 10 opened [-] *)
    bClampClosedSensor_11 : BOOL; (* Proximity sensor for pneumatic geo-clamp 11 closed [-] *)
    bClampOpenedSensor_11 : BOOL; (* Proximity sensor for pneumatic geo-clamp 11 opened [-] *)
    bClampClosedSensor_12 : BOOL; (* Proximity sensor for pneumatic geo-clamp 12 closed [-] *)
    bClampOpenedSensor_12 : BOOL; (* Proximity sensor for pneumatic geo-clamp 12 opened [-] *)
    bClampClosedSensor_13 : BOOL; (* Proximity sensor for pneumatic geo-clamp 13 closed [-] *)
    bClampOpenedSensor_13 : BOOL; (* Proximity sensor for pneumatic geo-clamp 13 opened [-] *)
    bClampClosedSensor_14 : BOOL; (* Proximity sensor for pneumatic geo-clamp 14 closed [-] *)
    bClampOpenedSensor_14 : BOOL; (* Proximity sensor for pneumatic geo-clamp 14 opened [-] *)
    bClampClosedSensor_15 : BOOL; (* Proximity sensor for pneumatic geo-clamp 15 closed [-] *)
    bClampOpenedSensor_15 : BOOL; (* Proximity sensor for pneumatic geo-clamp 15 opened [-] *)
    bClampClosedSensor_16 : BOOL; (* Proximity sensor for pneumatic geo-clamp 16 closed [-] *)
    bClampOpenedSensor_16 : BOOL; (* Proximity sensor for pneumatic geo-clamp 16 opened [-] *)
    bClampClosedSensor_17 : BOOL; (* Proximity sensor for pneumatic geo-clamp 17 closed [-] *)
    bClampOpenedSensor_17 : BOOL; (* Proximity sensor for pneumatic geo-clamp 17 opened [-] *)
    bClampClosedSensor_18 : BOOL; (* Proximity sensor for pneumatic geo-clamp 18 closed [-] *)
    bClampOpenedSensor_18 : BOOL; (* Proximity sensor for pneumatic geo-clamp 18 opened [-] *)
    bClampClosedSensor_19 : BOOL; (* Proximity sensor for pneumatic geo-clamp 19 closed [-] *)
    bClampOpenedSensor_19 : BOOL; (* Proximity sensor for pneumatic geo-clamp 19 opened [-] *)
    bClampClosedSensor_20 : BOOL; (* Proximity sensor for pneumatic geo-clamp 20 closed [-] *)
    bClampOpenedSensor_20 : BOOL; (* Proximity sensor for pneumatic geo-clamp 20 opened [-] *)
    bClampClosedSensor_21 : BOOL; (* Proximity sensor for pneumatic geo-clamp 21 closed [-] *)
    bClampOpenedSensor_21 : BOOL; (* Proximity sensor for pneumatic geo-clamp 21 opened [-] *)
    bClampClosedSensor_22 : BOOL; (* Proximity sensor for pneumatic geo-clamp 22 closed [-] *)
    bClampOpenedSensor_22 : BOOL; (* Proximity sensor for pneumatic geo-clamp 22 opened [-] *)
    bClampClosedSensor_23 : BOOL; (* Proximity sensor for pneumatic geo-clamp 23 closed [-] *)
    bClampOpenedSensor_23 : BOOL; (* Proximity sensor for pneumatic geo-clamp 23 opened [-] *)
    bClampClosedSensor_24 : BOOL; (* Proximity sensor for pneumatic geo-clamp 24 closed [-] *)
    bClampOpenedSensor_24 : BOOL; (* Proximity sensor for pneumatic geo-clamp 24 opened [-] *)
    bClampClosedSensor_25 : BOOL; (* Proximity sensor for pneumatic geo-clamp 25 closed [-] *)
    bClampOpenedSensor_25 : BOOL; (* Proximity sensor for pneumatic geo-clamp 25 opened [-] *)
    bClampClosedSensor_26 : BOOL; (* Proximity sensor for pneumatic geo-clamp 26 closed [-] *)
    bClampOpenedSensor_26 : BOOL; (* Proximity sensor for pneumatic geo-clamp 26 opened [-] *)
    bClampClosedSensor_27 : BOOL; (* Proximity sensor for pneumatic geo-clamp 27 closed [-] *)
    bClampOpenedSensor_27 : BOOL; (* Proximity sensor for pneumatic geo-clamp 27 opened [-] *)
    bClampClosedSensor_28 : BOOL; (* Proximity sensor for pneumatic geo-clamp 28 closed [-] *)
    bClampOpenedSensor_28 : BOOL; (* Proximity sensor for pneumatic geo-clamp 28 opened [-] *)
    bClampClosedSensor_29 : BOOL; (* Proximity sensor for pneumatic geo-clamp 29 closed [-] *)
    bClampOpenedSensor_29 : BOOL; (* Proximity sensor for pneumatic geo-clamp 29 opened [-] *)
    bClampClosedSensor_30 : BOOL; (* Proximity sensor for pneumatic geo-clamp 30 closed [-] *)
    bClampOpenedSensor_30 : BOOL; (* Proximity sensor for pneumatic geo-clamp 30 opened [-] *)
    bClampClosedSensor_31 : BOOL; (* Proximity sensor for pneumatic geo-clamp 31 closed [-] *)
    bClampOpenedSensor_31 : BOOL; (* Proximity sensor for pneumatic geo-clamp 31 opened [-] *)
    bClampClosedSensor_32 : BOOL; (* Proximity sensor for pneumatic geo-clamp 32 closed [-] *)
    bClampOpenedSensor_32 : BOOL; (* Proximity sensor for pneumatic geo-clamp 32 opened [-] *)

    (* --- 8 Geo-Locating Pin Proximity Sensors --- *)
    bPinRaisedSensor_01 : BOOL; (* Proximity sensor for underbody locating pin cylinder 01 extended [-] *)
    bPinLoweredSensor_01 : BOOL; (* Proximity sensor for underbody locating pin cylinder 01 retracted [-] *)
    bPinRaisedSensor_02 : BOOL; (* Proximity sensor for underbody locating pin cylinder 02 extended [-] *)
    bPinLoweredSensor_02 : BOOL; (* Proximity sensor for underbody locating pin cylinder 02 retracted [-] *)
    bPinRaisedSensor_03 : BOOL; (* Proximity sensor for underbody locating pin cylinder 03 extended [-] *)
    bPinLoweredSensor_03 : BOOL; (* Proximity sensor for underbody locating pin cylinder 03 retracted [-] *)
    bPinRaisedSensor_04 : BOOL; (* Proximity sensor for underbody locating pin cylinder 04 extended [-] *)
    bPinLoweredSensor_04 : BOOL; (* Proximity sensor for underbody locating pin cylinder 04 retracted [-] *)
    bPinRaisedSensor_05 : BOOL; (* Proximity sensor for underbody locating pin cylinder 05 extended [-] *)
    bPinLoweredSensor_05 : BOOL; (* Proximity sensor for underbody locating pin cylinder 05 retracted [-] *)
    bPinRaisedSensor_06 : BOOL; (* Proximity sensor for underbody locating pin cylinder 06 extended [-] *)
    bPinLoweredSensor_06 : BOOL; (* Proximity sensor for underbody locating pin cylinder 06 retracted [-] *)
    bPinRaisedSensor_07 : BOOL; (* Proximity sensor for underbody locating pin cylinder 07 extended [-] *)
    bPinLoweredSensor_07 : BOOL; (* Proximity sensor for underbody locating pin cylinder 07 retracted [-] *)
    bPinRaisedSensor_08 : BOOL; (* Proximity sensor for underbody locating pin cylinder 08 extended [-] *)
    bPinLoweredSensor_08 : BOOL; (* Proximity sensor for underbody locating pin cylinder 08 retracted [-] *)

    (* --- Deterministic PLC Task Cycle Time --- *)
    tTaskCycleTime : TIME; (* PLC deterministic scan cycle execution period [ms] *)
END_VAR

VAR_OUTPUT
    (* --- Dynamic Tool Actuation & Closed-Loop Motion Commands --- *)
    rRollerNormalForce_Cmd : REAL; (* Dynamic piezo force regulator command [kN] *)
    rRobotFeedrateOverride_Pct : REAL; (* Real-time adaptive path feedrate velocity override [%] *)
    rLaserSeamTracker_Y_Offset : REAL; (* Cross-seam lateral tracking position correction offset [mm] *)
    rLaserSeamTracker_Z_Offset : REAL; (* Tool standoff height compensation tracking offset [mm] *)
    bLaserBrazingEnable : BOOL; (* Laser optic head wire feeder and brazing beam enable [-] *)
    rLaserPower_kW_Cmd : REAL; (* Co-axial laser diode source power command [kW] *)
    rLaserWireFeedRate_Cmd : REAL; (* Filler wire drive servo feedrate [m/min] *)
    bRollerCoolingSolenoid : BOOL; (* Chilled air / lubrication solenoid valve for roller bearing [-] *)
    bFlangeHeaterInductionEnable : BOOL; (* Pre-heating high-frequency induction coil enable [-] *)
    rFlangeHeaterPower_Pct : REAL; (* Induction generator duty cycle output [%] *)

    (* --- Functional Safety Cat 4 / PL e Actuator Commands --- *)
    bSafetyDumpValve_Energize : BOOL; (* Monitored safety dump valve dual-coil pilot enable [-] *)
    bRobotA_SafeStop_STO : BOOL; (* Robot A Safe Torque Off functional safety command [-] *)
    bRobotB_SafeStop_STO : BOOL; (* Robot B Safe Torque Off functional safety command [-] *)
    bRobotA_SafeOperatingStop_SOS : BOOL; (* Robot A Safe Operating Stop monitored standstill [-] *)
    bRobotB_SafeOperatingStop_SOS : BOOL; (* Robot B Safe Operating Stop monitored standstill [-] *)
    bSafetyZoneClear_Lamp : BOOL; (* Cell visual perimeter safety green indicator [-] *)
    bSafetyFault_AudibleAlarm : BOOL; (* Emergency Category 4 safety audible siren [-] *)

    (* --- 32 Framing Geo-Clamp Solenoid Valve Actuators --- *)
    bClampExtend_Cmd_01 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 01 [-] *)
    bClampRetract_Cmd_01 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 01 [-] *)
    bClampExtend_Cmd_02 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 02 [-] *)
    bClampRetract_Cmd_02 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 02 [-] *)
    bClampExtend_Cmd_03 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 03 [-] *)
    bClampRetract_Cmd_03 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 03 [-] *)
    bClampExtend_Cmd_04 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 04 [-] *)
    bClampRetract_Cmd_04 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 04 [-] *)
    bClampExtend_Cmd_05 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 05 [-] *)
    bClampRetract_Cmd_05 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 05 [-] *)
    bClampExtend_Cmd_06 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 06 [-] *)
    bClampRetract_Cmd_06 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 06 [-] *)
    bClampExtend_Cmd_07 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 07 [-] *)
    bClampRetract_Cmd_07 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 07 [-] *)
    bClampExtend_Cmd_08 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 08 [-] *)
    bClampRetract_Cmd_08 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 08 [-] *)
    bClampExtend_Cmd_09 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 09 [-] *)
    bClampRetract_Cmd_09 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 09 [-] *)
    bClampExtend_Cmd_10 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 10 [-] *)
    bClampRetract_Cmd_10 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 10 [-] *)
    bClampExtend_Cmd_11 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 11 [-] *)
    bClampRetract_Cmd_11 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 11 [-] *)
    bClampExtend_Cmd_12 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 12 [-] *)
    bClampRetract_Cmd_12 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 12 [-] *)
    bClampExtend_Cmd_13 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 13 [-] *)
    bClampRetract_Cmd_13 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 13 [-] *)
    bClampExtend_Cmd_14 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 14 [-] *)
    bClampRetract_Cmd_14 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 14 [-] *)
    bClampExtend_Cmd_15 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 15 [-] *)
    bClampRetract_Cmd_15 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 15 [-] *)
    bClampExtend_Cmd_16 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 16 [-] *)
    bClampRetract_Cmd_16 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 16 [-] *)
    bClampExtend_Cmd_17 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 17 [-] *)
    bClampRetract_Cmd_17 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 17 [-] *)
    bClampExtend_Cmd_18 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 18 [-] *)
    bClampRetract_Cmd_18 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 18 [-] *)
    bClampExtend_Cmd_19 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 19 [-] *)
    bClampRetract_Cmd_19 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 19 [-] *)
    bClampExtend_Cmd_20 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 20 [-] *)
    bClampRetract_Cmd_20 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 20 [-] *)
    bClampExtend_Cmd_21 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 21 [-] *)
    bClampRetract_Cmd_21 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 21 [-] *)
    bClampExtend_Cmd_22 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 22 [-] *)
    bClampRetract_Cmd_22 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 22 [-] *)
    bClampExtend_Cmd_23 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 23 [-] *)
    bClampRetract_Cmd_23 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 23 [-] *)
    bClampExtend_Cmd_24 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 24 [-] *)
    bClampRetract_Cmd_24 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 24 [-] *)
    bClampExtend_Cmd_25 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 25 [-] *)
    bClampRetract_Cmd_25 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 25 [-] *)
    bClampExtend_Cmd_26 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 26 [-] *)
    bClampRetract_Cmd_26 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 26 [-] *)
    bClampExtend_Cmd_27 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 27 [-] *)
    bClampRetract_Cmd_27 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 27 [-] *)
    bClampExtend_Cmd_28 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 28 [-] *)
    bClampRetract_Cmd_28 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 28 [-] *)
    bClampExtend_Cmd_29 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 29 [-] *)
    bClampRetract_Cmd_29 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 29 [-] *)
    bClampExtend_Cmd_30 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 30 [-] *)
    bClampRetract_Cmd_30 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 30 [-] *)
    bClampExtend_Cmd_31 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 31 [-] *)
    bClampRetract_Cmd_31 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 31 [-] *)
    bClampExtend_Cmd_32 : BOOL; (* Solenoid valve command to close pneumatic geo-clamp 32 [-] *)
    bClampRetract_Cmd_32 : BOOL; (* Solenoid valve command to open pneumatic geo-clamp 32 [-] *)

    (* --- 8 Geo-Locating Pin Solenoid Valve Actuators --- *)
    bPinLiftExtend_Cmd_01 : BOOL; (* Solenoid valve command to lift locating pin 01 [-] *)
    bPinLiftRetract_Cmd_01 : BOOL; (* Solenoid valve command to retract locating pin 01 [-] *)
    bPinLiftExtend_Cmd_02 : BOOL; (* Solenoid valve command to lift locating pin 02 [-] *)
    bPinLiftRetract_Cmd_02 : BOOL; (* Solenoid valve command to retract locating pin 02 [-] *)
    bPinLiftExtend_Cmd_03 : BOOL; (* Solenoid valve command to lift locating pin 03 [-] *)
    bPinLiftRetract_Cmd_03 : BOOL; (* Solenoid valve command to retract locating pin 03 [-] *)
    bPinLiftExtend_Cmd_04 : BOOL; (* Solenoid valve command to lift locating pin 04 [-] *)
    bPinLiftRetract_Cmd_04 : BOOL; (* Solenoid valve command to retract locating pin 04 [-] *)
    bPinLiftExtend_Cmd_05 : BOOL; (* Solenoid valve command to lift locating pin 05 [-] *)
    bPinLiftRetract_Cmd_05 : BOOL; (* Solenoid valve command to retract locating pin 05 [-] *)
    bPinLiftExtend_Cmd_06 : BOOL; (* Solenoid valve command to lift locating pin 06 [-] *)
    bPinLiftRetract_Cmd_06 : BOOL; (* Solenoid valve command to retract locating pin 06 [-] *)
    bPinLiftExtend_Cmd_07 : BOOL; (* Solenoid valve command to lift locating pin 07 [-] *)
    bPinLiftRetract_Cmd_07 : BOOL; (* Solenoid valve command to retract locating pin 07 [-] *)
    bPinLiftExtend_Cmd_08 : BOOL; (* Solenoid valve command to lift locating pin 08 [-] *)
    bPinLiftRetract_Cmd_08 : BOOL; (* Solenoid valve command to retract locating pin 08 [-] *)

    (* --- TMR Voted Sensor Values --- *)
    rVoted_RollerForce_kN : REAL; (* TMR 2oo3 validated roller normal force [kN] *)
    rVoted_RobotTCP_Z_mm : REAL; (* TMR 2oo3 validated robot tool center point position [mm] *)
    rVoted_ClampPressure_bar : REAL; (* TMR 2oo3 validated clamping header pressure [bar] *)
    rVoted_LaserGap_mm : REAL; (* TMR 2oo3 validated seam optical gap [mm] *)

    (* --- Cyber-Physical Estimated State Vector Outputs --- *)
    rEstimated_FlangeAngle_deg : REAL; (* Cyber-physical state-space observed flange angle [deg] *)
    rEstimated_RollIn_mm : REAL; (* Cyber-physical state-space observed roll-in displacement [mm] *)
    rEstimated_Springback_deg : REAL; (* Cyber-physical state-space observed elastic springback [deg] *)
    rEstimated_HingeMoment_Nm : REAL; (* Calculated plastic bending hinge moment [N*m] *)
    rEstimated_ContactStress_Mpa : REAL; (* Roller Hertzian peak contact compressive stress [MPa] *)
    rEstimated_WristDeflection_mm : REAL; (* Robot mechanical wrist compliant deflection [mm] *)

    (* --- Geometrical Quality Metrics & Metrology Evaluation --- *)
    rQuality_FlushnessDeviation_mm : REAL; (* Finished hemming edge flushness error [mm] *)
    rQuality_WrinklingWavinessIndex : REAL; (* Surface profilometry high-frequency waviness index [-] *)
    rQuality_SeamLaserGap_mm : REAL; (* Final inspected roof ditch joint seam gap [mm] *)
    rQuality_CoiningDepth_mm : REAL; (* Corner miter localized coining penetration depth [mm] *)

    (* --- Process Execution Status & Production Handshakes --- *)
    nPackML_State : DINT; (* Current 16-stage PackML finite state machine index [-] *)
    bHemmingCycleComplete : BOOL; (* Station automatic cycle complete handshake [-] *)
    bPartQualityPass : BOOL; (* Hemmed BIW subassembly geometrical quality validation pass [-] *)
    bStationBusy : BOOL; (* Station active cycle execution in progress [-] *)
    bStationFault : BOOL; (* General critical station fault active [-] *)
    bToolInspectionRequired : BOOL; (* Automatic calibration flag for roller runout inspection [-] *)

    (* --- 32-Bit Bit-Packed Industrial Telemetry & Status Registers --- *)
    dwStatusWord1 : DWORD; (* Operational state and subsystem handshake telemetry [-] *)
    dwStatusWord2 : DWORD; (* TMR sensor health, degradation modes, and drift flags [-] *)
    dwStatusWord3 : DWORD; (* ISO 13849-1 Cat 4 / PL e functional safety circuit status [-] *)
    dwStatusWord4 : DWORD; (* Finished part metrology and geometrical quality evaluation [-] *)
    dwAlarmWord1 : DWORD; (* ISA-18.2 Critical Emergency & High-High (HH) process trip alarms [-] *)
    dwAlarmWord2 : DWORD; (* ISA-18.2 High (H) process boundary warning alarms [-] *)
    dwAlarmWord3 : DWORD; (* ISA-18.2 Low (L) process boundary warning alarms [-] *)
    dwAlarmWord4 : DWORD; (* ISA-18.2 Low-Low (LL) process trip alarms [-] *)
    dwAlarmWord5 : DWORD; (* TMR sensor discrepancy, voting split, and drift alarms [-] *)
    dwAlarmWord6 : DWORD; (* ISO 13849-1 Cat 4 / PL e safety circuit fault alarms [-] *)
    dwAlarmWord7 : DWORD; (* 32 Pneumatic Geo-Clamp & 8 Locating Pin actuator failure alarms [-] *)
    dwAlarmWord8 : DWORD; (* Robotic kinematic tracking, laser brazing, and thermal alarms [-] *)
END_VAR

VAR
    (* ==================================================================== *)
    (* INTERNAL DISCRETE STATE-SPACE MATRICES (8x8 State, 4 Input, 4 Meas) *)
    (* ==================================================================== *)
    aA : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A [-] *)
    aB : ARRAY[1..8, 1..4] OF REAL; (* Discrete input distribution matrix B [-] *)
    aC : ARRAY[1..4, 1..8] OF REAL; (* Discrete measurement observation matrix C [-] *)
    aD : ARRAY[1..4, 1..4] OF REAL; (* Discrete feedthrough matrix D [-] *)
    aL_Observer : ARRAY[1..8, 1..4] OF REAL; (* Kalman / Luenberger innovation gain matrix L [-] *)
    axState : ARRAY[1..8] OF REAL; (* Current estimated state vector x[k] *)
    axState_Next : ARRAY[1..8] OF REAL; (* Propagated state vector x[k+1] *)
    ayEst : ARRAY[1..4] OF REAL; (* Estimated measurement vector y_est[k] *)
    ayMeas : ARRAY[1..4] OF REAL; (* Actual voted measurement vector y_meas[k] *)
    ayInnov : ARRAY[1..4] OF REAL; (* Measurement innovation error y_meas - y_est *)
    au : ARRAY[1..4] OF REAL; (* Local control input vector *)
    bStateSpaceInitialized : BOOL := FALSE; (* One-shot matrix initialization flag [-] *)

    (* ==================================================================== *)
    (* MODEL PREDICTIVE CONTROL (MPC) RECEDING HORIZON (N=8 UNROLLED)       *)
    (* ==================================================================== *)
    ax_pred : ARRAY[0..8, 1..8] OF REAL; (* Predicted state trajectory over horizon N=8 *)
    au_pred : ARRAY[0..7, 1..4] OF REAL; (* Control sequence over prediction horizon *)
    aCostate_lambda : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate trajectory *)
    aGrad_J : ARRAY[0..7, 1..4] OF REAL; (* Projected gradient of quadratic cost function *)
    aQ_diag : ARRAY[1..8] OF REAL; (* State deviation penalty diagonal weights *)
    aR_diag : ARRAY[1..4] OF REAL; (* Control effort rate penalty diagonal weights *)
    aP_diag : ARRAY[1..8] OF REAL; (* Terminal state penalty diagonal weights *)
    ax_ref : ARRAY[1..8] OF REAL; (* Reference target state trajectory vector *)
    rAlpha_PGD : REAL := 0.0125; (* Projected gradient descent step size learning rate [-] *)
    rCost_Total : REAL; (* Total accumulated quadratic stage + terminal cost [-] *)
    nPGD_Iter : DINT; (* PGD solver iteration index [-] *)
    rSlewRate_Force : REAL := 0.250; (* Normal force actuator rate limit [kN/scan] *)
    rSlewRate_Feedrate : REAL := 5.0; (* Feedrate override rate limit [%/scan] *)
    rTargetForce_kN : REAL := 0.0; (* Pre-slew target normal force [kN] *)
    rDeltaForce : REAL := 0.0; (* Slew delta step for force [kN] *)
    rTargetFeedrate_Pct : REAL := 100.0; (* Pre-slew target feedrate override [%] *)
    rDeltaFeedrate : REAL := 0.0; (* Slew delta step for feedrate [%] *)

    (* ==================================================================== *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) INTERNAL STRUCTURES & TIMERS    *)
    (* ==================================================================== *)
    (* Triad 1: Roller Normal Force *)
    rDiff_Force_AB : REAL; (* Force ChA vs ChB delta [kN] *)
    rDiff_Force_BC : REAL; (* Force ChB vs ChC delta [kN] *)
    rDiff_Force_CA : REAL; (* Force ChC vs ChA delta [kN] *)
    bAgree_Force_AB : BOOL; (* Force ChA and ChB within tolerance [-] *)
    bAgree_Force_BC : BOOL; (* Force ChB and ChC within tolerance [-] *)
    bAgree_Force_CA : BOOL; (* Force ChC and ChA within tolerance [-] *)
    bValid_Force_A : BOOL := FALSE; (* Force ChA within physical range [-] *)
    bValid_Force_B : BOOL := FALSE; (* Force ChB within physical range [-] *)
    bValid_Force_C : BOOL := FALSE; (* Force ChC within physical range [-] *)
    tDiscrep_Timer_Force_A : TIME := T#0MS; (* Discrepancy accumulation timer ChA [ms] *)
    tDiscrep_Timer_Force_B : TIME := T#0MS; (* Discrepancy accumulation timer ChB [ms] *)
    tDiscrep_Timer_Force_C : TIME := T#0MS; (* Discrepancy accumulation timer ChC [ms] *)
    bTMR_Force_Degraded_AB : BOOL := FALSE; (* Force TMR degraded to ChA/ChB 1oo2 [-] *)
    bTMR_Force_Degraded_BC : BOOL := FALSE; (* Force TMR degraded to ChB/ChC 1oo2 [-] *)
    bTMR_Force_Degraded_CA : BOOL := FALSE; (* Force TMR degraded to ChC/ChA 1oo2 [-] *)
    bTMR_Force_Tripped : BOOL := FALSE; (* Force TMR all 3 channels deviated critical trip [-] *)
    rTMR_Force_Tolerance : REAL := 0.350; (* Allowable force transducer channel delta [kN] *)
    rPrev_Force_ChA : REAL := 0.0; (* Force ChA previous scan sample [kN] *)
    rPrev_Force_ChB : REAL := 0.0; (* Force ChB previous scan sample [kN] *)
    rPrev_Force_ChC : REAL := 0.0; (* Force ChC previous scan sample [kN] *)
    rDriftRate_Force_ChA : REAL := 0.0; (* Force ChA rate of change drift [kN/s] *)
    rDriftRate_Force_ChB : REAL := 0.0; (* Force ChB rate of change drift [kN/s] *)
    rDriftRate_Force_ChC : REAL := 0.0; (* Force ChC rate of change drift [kN/s] *)
    bDriftFault_Force_A : BOOL := FALSE; (* Force ChA excessive drift fault [-] *)
    bDriftFault_Force_B : BOOL := FALSE; (* Force ChB excessive drift fault [-] *)
    bDriftFault_Force_C : BOOL := FALSE; (* Force ChC excessive drift fault [-] *)
    rTare_Offset_Force_ChA : REAL := 0.0; (* Auto-zero calibration tare offset ChA [kN] *)
    rTare_Offset_Force_ChB : REAL := 0.0; (* Auto-zero calibration tare offset ChB [kN] *)
    rTare_Offset_Force_ChC : REAL := 0.0; (* Auto-zero calibration tare offset ChC [kN] *)
    rCorr_Force_ChA : REAL := 0.0; (* Tare corrected force ChA [kN] *)
    rCorr_Force_ChB : REAL := 0.0; (* Tare corrected force ChB [kN] *)
    rCorr_Force_ChC : REAL := 0.0; (* Tare corrected force ChC [kN] *)

    (* Triad 2: Robot TCP Z Height *)
    rDiff_TCP_AB : REAL; (* TCP ChA vs ChB delta [mm] *)
    rDiff_TCP_BC : REAL; (* TCP ChB vs ChC delta [mm] *)
    rDiff_TCP_CA : REAL; (* TCP ChC vs ChA delta [mm] *)
    bAgree_TCP_AB : BOOL; (* TCP ChA and ChB within tolerance [-] *)
    bAgree_TCP_BC : BOOL; (* TCP ChB and ChC within tolerance [-] *)
    bAgree_TCP_CA : BOOL; (* TCP ChC and ChA within tolerance [-] *)
    bValid_TCP_A : BOOL := FALSE; (* TCP ChA within physical range [-] *)
    bValid_TCP_B : BOOL := FALSE; (* TCP ChB within physical range [-] *)
    bValid_TCP_C : BOOL := FALSE; (* TCP ChC within physical range [-] *)
    tDiscrep_Timer_TCP_A : TIME := T#0MS; (* Discrepancy accumulation timer ChA [ms] *)
    tDiscrep_Timer_TCP_B : TIME := T#0MS; (* Discrepancy accumulation timer ChB [ms] *)
    tDiscrep_Timer_TCP_C : TIME := T#0MS; (* Discrepancy accumulation timer ChC [ms] *)
    bTMR_TCP_Degraded_AB : BOOL := FALSE; (* TCP TMR degraded to ChA/ChB 1oo2 [-] *)
    bTMR_TCP_Degraded_BC : BOOL := FALSE; (* TCP TMR degraded to ChB/ChC 1oo2 [-] *)
    bTMR_TCP_Degraded_CA : BOOL := FALSE; (* TCP TMR degraded to ChC/ChA 1oo2 [-] *)
    bTMR_TCP_Tripped : BOOL := FALSE; (* TCP TMR all channels deviated critical trip [-] *)
    rTMR_TCP_Tolerance : REAL := 0.250; (* Allowable TCP encoder channel delta [mm] *)
    rPrev_TCP_ChA : REAL := 0.0; (* TCP ChA previous scan sample [mm] *)
    rPrev_TCP_ChB : REAL := 0.0; (* TCP ChB previous scan sample [mm] *)
    rPrev_TCP_ChC : REAL := 0.0; (* TCP ChC previous scan sample [mm] *)
    rDriftRate_TCP_ChA : REAL := 0.0; (* TCP ChA rate of change drift [mm/s] *)
    rDriftRate_TCP_ChB : REAL := 0.0; (* TCP ChB rate of change drift [mm/s] *)
    rDriftRate_TCP_ChC : REAL := 0.0; (* TCP ChC rate of change drift [mm/s] *)
    bDriftFault_TCP_A : BOOL := FALSE; (* TCP ChA excessive drift fault [-] *)
    bDriftFault_TCP_B : BOOL := FALSE; (* TCP ChB excessive drift fault [-] *)
    bDriftFault_TCP_C : BOOL := FALSE; (* TCP ChC excessive drift fault [-] *)

    (* Triad 3: Clamp Manifold Pressure *)
    rDiff_Clamp_AB : REAL; (* Clamp ChA vs ChB delta [bar] *)
    rDiff_Clamp_BC : REAL; (* Clamp ChB vs ChC delta [bar] *)
    rDiff_Clamp_CA : REAL; (* Clamp ChC vs ChA delta [bar] *)
    bAgree_Clamp_AB : BOOL; (* Clamp ChA and ChB within tolerance [-] *)
    bAgree_Clamp_BC : BOOL; (* Clamp ChB and ChC within tolerance [-] *)
    bAgree_Clamp_CA : BOOL; (* Clamp ChC and ChA within tolerance [-] *)
    bValid_Clamp_A : BOOL := FALSE; (* Clamp ChA within physical range [-] *)
    bValid_Clamp_B : BOOL := FALSE; (* Clamp ChB within physical range [-] *)
    bValid_Clamp_C : BOOL := FALSE; (* Clamp ChC within physical range [-] *)
    tDiscrep_Timer_Clamp_A : TIME := T#0MS; (* Discrepancy accumulation timer ChA [ms] *)
    tDiscrep_Timer_Clamp_B : TIME := T#0MS; (* Discrepancy accumulation timer ChB [ms] *)
    tDiscrep_Timer_Clamp_C : TIME := T#0MS; (* Discrepancy accumulation timer ChC [ms] *)
    bTMR_Clamp_Degraded_AB : BOOL := FALSE; (* Clamp TMR degraded to ChA/ChB 1oo2 [-] *)
    bTMR_Clamp_Degraded_BC : BOOL := FALSE; (* Clamp TMR degraded to ChB/ChC 1oo2 [-] *)
    bTMR_Clamp_Degraded_CA : BOOL := FALSE; (* Clamp TMR degraded to ChC/ChA 1oo2 [-] *)
    bTMR_Clamp_Tripped : BOOL := FALSE; (* Clamp TMR all channels deviated critical trip [-] *)
    rTMR_Clamp_Tolerance : REAL := 0.400; (* Allowable clamp pressure sensor delta [bar] *)
    rPrev_Clamp_ChA : REAL := 0.0; (* Clamp ChA previous scan sample [bar] *)
    rPrev_Clamp_ChB : REAL := 0.0; (* Clamp ChB previous scan sample [bar] *)
    rPrev_Clamp_ChC : REAL := 0.0; (* Clamp ChC previous scan sample [bar] *)
    rDriftRate_Clamp_ChA : REAL := 0.0; (* Clamp ChA rate of change drift [bar/s] *)
    rDriftRate_Clamp_ChB : REAL := 0.0; (* Clamp ChB rate of change drift [bar/s] *)
    rDriftRate_Clamp_ChC : REAL := 0.0; (* Clamp ChC rate of change drift [bar/s] *)
    bDriftFault_Clamp_A : BOOL := FALSE; (* Clamp ChA excessive drift fault [-] *)
    bDriftFault_Clamp_B : BOOL := FALSE; (* Clamp ChB excessive drift fault [-] *)
    bDriftFault_Clamp_C : BOOL := FALSE; (* Clamp ChC excessive drift fault [-] *)

    (* Triad 4: High-Speed Laser Gap *)
    rDiff_Laser_AB : REAL; (* Laser ChA vs ChB delta [mm] *)
    rDiff_Laser_BC : REAL; (* Laser ChB vs ChC delta [mm] *)
    rDiff_Laser_CA : REAL; (* Laser ChC vs ChA delta [mm] *)
    bAgree_Laser_AB : BOOL; (* Laser ChA and ChB within tolerance [-] *)
    bAgree_Laser_BC : BOOL; (* Laser ChB and ChC within tolerance [-] *)
    bAgree_Laser_CA : BOOL; (* Laser ChC and ChA within tolerance [-] *)
    bValid_Laser_A : BOOL := FALSE; (* Laser ChA within physical range [-] *)
    bValid_Laser_B : BOOL := FALSE; (* Laser ChB within physical range [-] *)
    bValid_Laser_C : BOOL := FALSE; (* Laser ChC within physical range [-] *)
    tDiscrep_Timer_Laser_A : TIME := T#0MS; (* Discrepancy accumulation timer ChA [ms] *)
    tDiscrep_Timer_Laser_B : TIME := T#0MS; (* Discrepancy accumulation timer ChB [ms] *)
    tDiscrep_Timer_Laser_C : TIME := T#0MS; (* Discrepancy accumulation timer ChC [ms] *)
    bTMR_Laser_Degraded_AB : BOOL := FALSE; (* Laser TMR degraded to ChA/ChB 1oo2 [-] *)
    bTMR_Laser_Degraded_BC : BOOL := FALSE; (* Laser TMR degraded to ChB/ChC 1oo2 [-] *)
    bTMR_Laser_Degraded_CA : BOOL := FALSE; (* Laser TMR degraded to ChC/ChA 1oo2 [-] *)
    bTMR_Laser_Tripped : BOOL := FALSE; (* Laser TMR all channels deviated critical trip [-] *)
    rTMR_Laser_Tolerance : REAL := 0.180; (* Allowable laser gap sensor delta [mm] *)
    rPrev_Laser_ChA : REAL := 0.0; (* Laser ChA previous scan sample [mm] *)
    rPrev_Laser_ChB : REAL := 0.0; (* Laser ChB previous scan sample [mm] *)
    rPrev_Laser_ChC : REAL := 0.0; (* Laser ChC previous scan sample [mm] *)
    rDriftRate_Laser_ChA : REAL := 0.0; (* Laser ChA rate of change drift [mm/s] *)
    rDriftRate_Laser_ChB : REAL := 0.0; (* Laser ChB rate of change drift [mm/s] *)
    rDriftRate_Laser_ChC : REAL := 0.0; (* Laser ChC rate of change drift [mm/s] *)
    bDriftFault_Laser_A : BOOL := FALSE; (* Laser ChA excessive drift fault [-] *)
    bDriftFault_Laser_B : BOOL := FALSE; (* Laser ChB excessive drift fault [-] *)
    bDriftFault_Laser_C : BOOL := FALSE; (* Laser ChC excessive drift fault [-] *)
    tTMR_Discrepancy_Limit : TIME := T#150MS; (* Maximum tolerable TMR divergence dwell time [ms] *)

    (* ==================================================================== *)
    (* MATERIAL MECHANICS & CYBER-PHYSICAL OBSERVER PARAMETERS              *)
    (* ==================================================================== *)
    rPlasticMoment_Mp : REAL; (* Fully plastic hinge bending moment [N*mm] *)
    rEffectiveCurvature_K : REAL; (* Flange bend curvature [1/mm] *)
    rSpringbackFactor_Ks : REAL; (* Springback ratio factor theta_unloaded / theta_loaded [-] *)
    rRollInKinematic_Delta : REAL; (* Kinematic flange edge roll-in pull-in [mm] *)
    rRollerRadius_mm : REAL := 45.0; (* Pre-hem / final hem roller wheel outer radius [mm] *)
    rRobotWristStiffness_k : REAL := 12500.0; (* Robot articulated wrist stiffness [N/mm] *)
    rRobotWristDamping_c : REAL := 450.0; (* Robot articulated wrist structural damping [N*s/mm] *)
    rHertzianContactWidth_b : REAL; (* Roller-sheet cylindrical contact semi-width [mm] *)
    rEffectiveThickness_t : REAL; (* Base metal plus zinc coating thickness [mm] *)
    rHardeningModulus_H : REAL; (* Plastic tangent hardening modulus [MPa] *)
    rWrinkling_Energy_Integral : REAL := 0.0; (* Accumulated force high-frequency variance [-] *)
    rPrev_Voted_Force : REAL := 0.0; (* Filtered force sample for derivative calculation [kN] *)
    rForce_Derivative : REAL := 0.0; (* Dynamic rate of force variation [kN/s] *)
    rScanCycleSeconds : REAL := 0.010; (* Scan period in seconds [s] *)

    (* ==================================================================== *)
    (* 32 FRAMING GEO-CLAMP INDIVIDUAL DIAGNOSTICS & TIMERS                 *)
    (* ==================================================================== *)
    tClampExtendTimer_01 : TIME := T#0MS; (* Clamp 01 extend motion dwell timer [ms] *)
    tClampRetractTimer_01 : TIME := T#0MS; (* Clamp 01 retract motion dwell timer [ms] *)
    bClampExtendFault_01 : BOOL := FALSE; (* Clamp 01 failed to close in time limit [-] *)
    bClampRetractFault_01 : BOOL := FALSE; (* Clamp 01 failed to open in time limit [-] *)
    nClampCycleCount_01 : DINT := 0; (* Clamp 01 cumulative actuation counter [-] *)
    tClampExtendTimer_02 : TIME := T#0MS; (* Clamp 02 extend motion dwell timer [ms] *)
    tClampRetractTimer_02 : TIME := T#0MS; (* Clamp 02 retract motion dwell timer [ms] *)
    bClampExtendFault_02 : BOOL := FALSE; (* Clamp 02 failed to close in time limit [-] *)
    bClampRetractFault_02 : BOOL := FALSE; (* Clamp 02 failed to open in time limit [-] *)
    nClampCycleCount_02 : DINT := 0; (* Clamp 02 cumulative actuation counter [-] *)
    tClampExtendTimer_03 : TIME := T#0MS; (* Clamp 03 extend motion dwell timer [ms] *)
    tClampRetractTimer_03 : TIME := T#0MS; (* Clamp 03 retract motion dwell timer [ms] *)
    bClampExtendFault_03 : BOOL := FALSE; (* Clamp 03 failed to close in time limit [-] *)
    bClampRetractFault_03 : BOOL := FALSE; (* Clamp 03 failed to open in time limit [-] *)
    nClampCycleCount_03 : DINT := 0; (* Clamp 03 cumulative actuation counter [-] *)
    tClampExtendTimer_04 : TIME := T#0MS; (* Clamp 04 extend motion dwell timer [ms] *)
    tClampRetractTimer_04 : TIME := T#0MS; (* Clamp 04 retract motion dwell timer [ms] *)
    bClampExtendFault_04 : BOOL := FALSE; (* Clamp 04 failed to close in time limit [-] *)
    bClampRetractFault_04 : BOOL := FALSE; (* Clamp 04 failed to open in time limit [-] *)
    nClampCycleCount_04 : DINT := 0; (* Clamp 04 cumulative actuation counter [-] *)
    tClampExtendTimer_05 : TIME := T#0MS; (* Clamp 05 extend motion dwell timer [ms] *)
    tClampRetractTimer_05 : TIME := T#0MS; (* Clamp 05 retract motion dwell timer [ms] *)
    bClampExtendFault_05 : BOOL := FALSE; (* Clamp 05 failed to close in time limit [-] *)
    bClampRetractFault_05 : BOOL := FALSE; (* Clamp 05 failed to open in time limit [-] *)
    nClampCycleCount_05 : DINT := 0; (* Clamp 05 cumulative actuation counter [-] *)
    tClampExtendTimer_06 : TIME := T#0MS; (* Clamp 06 extend motion dwell timer [ms] *)
    tClampRetractTimer_06 : TIME := T#0MS; (* Clamp 06 retract motion dwell timer [ms] *)
    bClampExtendFault_06 : BOOL := FALSE; (* Clamp 06 failed to close in time limit [-] *)
    bClampRetractFault_06 : BOOL := FALSE; (* Clamp 06 failed to open in time limit [-] *)
    nClampCycleCount_06 : DINT := 0; (* Clamp 06 cumulative actuation counter [-] *)
    tClampExtendTimer_07 : TIME := T#0MS; (* Clamp 07 extend motion dwell timer [ms] *)
    tClampRetractTimer_07 : TIME := T#0MS; (* Clamp 07 retract motion dwell timer [ms] *)
    bClampExtendFault_07 : BOOL := FALSE; (* Clamp 07 failed to close in time limit [-] *)
    bClampRetractFault_07 : BOOL := FALSE; (* Clamp 07 failed to open in time limit [-] *)
    nClampCycleCount_07 : DINT := 0; (* Clamp 07 cumulative actuation counter [-] *)
    tClampExtendTimer_08 : TIME := T#0MS; (* Clamp 08 extend motion dwell timer [ms] *)
    tClampRetractTimer_08 : TIME := T#0MS; (* Clamp 08 retract motion dwell timer [ms] *)
    bClampExtendFault_08 : BOOL := FALSE; (* Clamp 08 failed to close in time limit [-] *)
    bClampRetractFault_08 : BOOL := FALSE; (* Clamp 08 failed to open in time limit [-] *)
    nClampCycleCount_08 : DINT := 0; (* Clamp 08 cumulative actuation counter [-] *)
    tClampExtendTimer_09 : TIME := T#0MS; (* Clamp 09 extend motion dwell timer [ms] *)
    tClampRetractTimer_09 : TIME := T#0MS; (* Clamp 09 retract motion dwell timer [ms] *)
    bClampExtendFault_09 : BOOL := FALSE; (* Clamp 09 failed to close in time limit [-] *)
    bClampRetractFault_09 : BOOL := FALSE; (* Clamp 09 failed to open in time limit [-] *)
    nClampCycleCount_09 : DINT := 0; (* Clamp 09 cumulative actuation counter [-] *)
    tClampExtendTimer_10 : TIME := T#0MS; (* Clamp 10 extend motion dwell timer [ms] *)
    tClampRetractTimer_10 : TIME := T#0MS; (* Clamp 10 retract motion dwell timer [ms] *)
    bClampExtendFault_10 : BOOL := FALSE; (* Clamp 10 failed to close in time limit [-] *)
    bClampRetractFault_10 : BOOL := FALSE; (* Clamp 10 failed to open in time limit [-] *)
    nClampCycleCount_10 : DINT := 0; (* Clamp 10 cumulative actuation counter [-] *)
    tClampExtendTimer_11 : TIME := T#0MS; (* Clamp 11 extend motion dwell timer [ms] *)
    tClampRetractTimer_11 : TIME := T#0MS; (* Clamp 11 retract motion dwell timer [ms] *)
    bClampExtendFault_11 : BOOL := FALSE; (* Clamp 11 failed to close in time limit [-] *)
    bClampRetractFault_11 : BOOL := FALSE; (* Clamp 11 failed to open in time limit [-] *)
    nClampCycleCount_11 : DINT := 0; (* Clamp 11 cumulative actuation counter [-] *)
    tClampExtendTimer_12 : TIME := T#0MS; (* Clamp 12 extend motion dwell timer [ms] *)
    tClampRetractTimer_12 : TIME := T#0MS; (* Clamp 12 retract motion dwell timer [ms] *)
    bClampExtendFault_12 : BOOL := FALSE; (* Clamp 12 failed to close in time limit [-] *)
    bClampRetractFault_12 : BOOL := FALSE; (* Clamp 12 failed to open in time limit [-] *)
    nClampCycleCount_12 : DINT := 0; (* Clamp 12 cumulative actuation counter [-] *)
    tClampExtendTimer_13 : TIME := T#0MS; (* Clamp 13 extend motion dwell timer [ms] *)
    tClampRetractTimer_13 : TIME := T#0MS; (* Clamp 13 retract motion dwell timer [ms] *)
    bClampExtendFault_13 : BOOL := FALSE; (* Clamp 13 failed to close in time limit [-] *)
    bClampRetractFault_13 : BOOL := FALSE; (* Clamp 13 failed to open in time limit [-] *)
    nClampCycleCount_13 : DINT := 0; (* Clamp 13 cumulative actuation counter [-] *)
    tClampExtendTimer_14 : TIME := T#0MS; (* Clamp 14 extend motion dwell timer [ms] *)
    tClampRetractTimer_14 : TIME := T#0MS; (* Clamp 14 retract motion dwell timer [ms] *)
    bClampExtendFault_14 : BOOL := FALSE; (* Clamp 14 failed to close in time limit [-] *)
    bClampRetractFault_14 : BOOL := FALSE; (* Clamp 14 failed to open in time limit [-] *)
    nClampCycleCount_14 : DINT := 0; (* Clamp 14 cumulative actuation counter [-] *)
    tClampExtendTimer_15 : TIME := T#0MS; (* Clamp 15 extend motion dwell timer [ms] *)
    tClampRetractTimer_15 : TIME := T#0MS; (* Clamp 15 retract motion dwell timer [ms] *)
    bClampExtendFault_15 : BOOL := FALSE; (* Clamp 15 failed to close in time limit [-] *)
    bClampRetractFault_15 : BOOL := FALSE; (* Clamp 15 failed to open in time limit [-] *)
    nClampCycleCount_15 : DINT := 0; (* Clamp 15 cumulative actuation counter [-] *)
    tClampExtendTimer_16 : TIME := T#0MS; (* Clamp 16 extend motion dwell timer [ms] *)
    tClampRetractTimer_16 : TIME := T#0MS; (* Clamp 16 retract motion dwell timer [ms] *)
    bClampExtendFault_16 : BOOL := FALSE; (* Clamp 16 failed to close in time limit [-] *)
    bClampRetractFault_16 : BOOL := FALSE; (* Clamp 16 failed to open in time limit [-] *)
    nClampCycleCount_16 : DINT := 0; (* Clamp 16 cumulative actuation counter [-] *)
    tClampExtendTimer_17 : TIME := T#0MS; (* Clamp 17 extend motion dwell timer [ms] *)
    tClampRetractTimer_17 : TIME := T#0MS; (* Clamp 17 retract motion dwell timer [ms] *)
    bClampExtendFault_17 : BOOL := FALSE; (* Clamp 17 failed to close in time limit [-] *)
    bClampRetractFault_17 : BOOL := FALSE; (* Clamp 17 failed to open in time limit [-] *)
    nClampCycleCount_17 : DINT := 0; (* Clamp 17 cumulative actuation counter [-] *)
    tClampExtendTimer_18 : TIME := T#0MS; (* Clamp 18 extend motion dwell timer [ms] *)
    tClampRetractTimer_18 : TIME := T#0MS; (* Clamp 18 retract motion dwell timer [ms] *)
    bClampExtendFault_18 : BOOL := FALSE; (* Clamp 18 failed to close in time limit [-] *)
    bClampRetractFault_18 : BOOL := FALSE; (* Clamp 18 failed to open in time limit [-] *)
    nClampCycleCount_18 : DINT := 0; (* Clamp 18 cumulative actuation counter [-] *)
    tClampExtendTimer_19 : TIME := T#0MS; (* Clamp 19 extend motion dwell timer [ms] *)
    tClampRetractTimer_19 : TIME := T#0MS; (* Clamp 19 retract motion dwell timer [ms] *)
    bClampExtendFault_19 : BOOL := FALSE; (* Clamp 19 failed to close in time limit [-] *)
    bClampRetractFault_19 : BOOL := FALSE; (* Clamp 19 failed to open in time limit [-] *)
    nClampCycleCount_19 : DINT := 0; (* Clamp 19 cumulative actuation counter [-] *)
    tClampExtendTimer_20 : TIME := T#0MS; (* Clamp 20 extend motion dwell timer [ms] *)
    tClampRetractTimer_20 : TIME := T#0MS; (* Clamp 20 retract motion dwell timer [ms] *)
    bClampExtendFault_20 : BOOL := FALSE; (* Clamp 20 failed to close in time limit [-] *)
    bClampRetractFault_20 : BOOL := FALSE; (* Clamp 20 failed to open in time limit [-] *)
    nClampCycleCount_20 : DINT := 0; (* Clamp 20 cumulative actuation counter [-] *)
    tClampExtendTimer_21 : TIME := T#0MS; (* Clamp 21 extend motion dwell timer [ms] *)
    tClampRetractTimer_21 : TIME := T#0MS; (* Clamp 21 retract motion dwell timer [ms] *)
    bClampExtendFault_21 : BOOL := FALSE; (* Clamp 21 failed to close in time limit [-] *)
    bClampRetractFault_21 : BOOL := FALSE; (* Clamp 21 failed to open in time limit [-] *)
    nClampCycleCount_21 : DINT := 0; (* Clamp 21 cumulative actuation counter [-] *)
    tClampExtendTimer_22 : TIME := T#0MS; (* Clamp 22 extend motion dwell timer [ms] *)
    tClampRetractTimer_22 : TIME := T#0MS; (* Clamp 22 retract motion dwell timer [ms] *)
    bClampExtendFault_22 : BOOL := FALSE; (* Clamp 22 failed to close in time limit [-] *)
    bClampRetractFault_22 : BOOL := FALSE; (* Clamp 22 failed to open in time limit [-] *)
    nClampCycleCount_22 : DINT := 0; (* Clamp 22 cumulative actuation counter [-] *)
    tClampExtendTimer_23 : TIME := T#0MS; (* Clamp 23 extend motion dwell timer [ms] *)
    tClampRetractTimer_23 : TIME := T#0MS; (* Clamp 23 retract motion dwell timer [ms] *)
    bClampExtendFault_23 : BOOL := FALSE; (* Clamp 23 failed to close in time limit [-] *)
    bClampRetractFault_23 : BOOL := FALSE; (* Clamp 23 failed to open in time limit [-] *)
    nClampCycleCount_23 : DINT := 0; (* Clamp 23 cumulative actuation counter [-] *)
    tClampExtendTimer_24 : TIME := T#0MS; (* Clamp 24 extend motion dwell timer [ms] *)
    tClampRetractTimer_24 : TIME := T#0MS; (* Clamp 24 retract motion dwell timer [ms] *)
    bClampExtendFault_24 : BOOL := FALSE; (* Clamp 24 failed to close in time limit [-] *)
    bClampRetractFault_24 : BOOL := FALSE; (* Clamp 24 failed to open in time limit [-] *)
    nClampCycleCount_24 : DINT := 0; (* Clamp 24 cumulative actuation counter [-] *)
    tClampExtendTimer_25 : TIME := T#0MS; (* Clamp 25 extend motion dwell timer [ms] *)
    tClampRetractTimer_25 : TIME := T#0MS; (* Clamp 25 retract motion dwell timer [ms] *)
    bClampExtendFault_25 : BOOL := FALSE; (* Clamp 25 failed to close in time limit [-] *)
    bClampRetractFault_25 : BOOL := FALSE; (* Clamp 25 failed to open in time limit [-] *)
    nClampCycleCount_25 : DINT := 0; (* Clamp 25 cumulative actuation counter [-] *)
    tClampExtendTimer_26 : TIME := T#0MS; (* Clamp 26 extend motion dwell timer [ms] *)
    tClampRetractTimer_26 : TIME := T#0MS; (* Clamp 26 retract motion dwell timer [ms] *)
    bClampExtendFault_26 : BOOL := FALSE; (* Clamp 26 failed to close in time limit [-] *)
    bClampRetractFault_26 : BOOL := FALSE; (* Clamp 26 failed to open in time limit [-] *)
    nClampCycleCount_26 : DINT := 0; (* Clamp 26 cumulative actuation counter [-] *)
    tClampExtendTimer_27 : TIME := T#0MS; (* Clamp 27 extend motion dwell timer [ms] *)
    tClampRetractTimer_27 : TIME := T#0MS; (* Clamp 27 retract motion dwell timer [ms] *)
    bClampExtendFault_27 : BOOL := FALSE; (* Clamp 27 failed to close in time limit [-] *)
    bClampRetractFault_27 : BOOL := FALSE; (* Clamp 27 failed to open in time limit [-] *)
    nClampCycleCount_27 : DINT := 0; (* Clamp 27 cumulative actuation counter [-] *)
    tClampExtendTimer_28 : TIME := T#0MS; (* Clamp 28 extend motion dwell timer [ms] *)
    tClampRetractTimer_28 : TIME := T#0MS; (* Clamp 28 retract motion dwell timer [ms] *)
    bClampExtendFault_28 : BOOL := FALSE; (* Clamp 28 failed to close in time limit [-] *)
    bClampRetractFault_28 : BOOL := FALSE; (* Clamp 28 failed to open in time limit [-] *)
    nClampCycleCount_28 : DINT := 0; (* Clamp 28 cumulative actuation counter [-] *)
    tClampExtendTimer_29 : TIME := T#0MS; (* Clamp 29 extend motion dwell timer [ms] *)
    tClampRetractTimer_29 : TIME := T#0MS; (* Clamp 29 retract motion dwell timer [ms] *)
    bClampExtendFault_29 : BOOL := FALSE; (* Clamp 29 failed to close in time limit [-] *)
    bClampRetractFault_29 : BOOL := FALSE; (* Clamp 29 failed to open in time limit [-] *)
    nClampCycleCount_29 : DINT := 0; (* Clamp 29 cumulative actuation counter [-] *)
    tClampExtendTimer_30 : TIME := T#0MS; (* Clamp 30 extend motion dwell timer [ms] *)
    tClampRetractTimer_30 : TIME := T#0MS; (* Clamp 30 retract motion dwell timer [ms] *)
    bClampExtendFault_30 : BOOL := FALSE; (* Clamp 30 failed to close in time limit [-] *)
    bClampRetractFault_30 : BOOL := FALSE; (* Clamp 30 failed to open in time limit [-] *)
    nClampCycleCount_30 : DINT := 0; (* Clamp 30 cumulative actuation counter [-] *)
    tClampExtendTimer_31 : TIME := T#0MS; (* Clamp 31 extend motion dwell timer [ms] *)
    tClampRetractTimer_31 : TIME := T#0MS; (* Clamp 31 retract motion dwell timer [ms] *)
    bClampExtendFault_31 : BOOL := FALSE; (* Clamp 31 failed to close in time limit [-] *)
    bClampRetractFault_31 : BOOL := FALSE; (* Clamp 31 failed to open in time limit [-] *)
    nClampCycleCount_31 : DINT := 0; (* Clamp 31 cumulative actuation counter [-] *)
    tClampExtendTimer_32 : TIME := T#0MS; (* Clamp 32 extend motion dwell timer [ms] *)
    tClampRetractTimer_32 : TIME := T#0MS; (* Clamp 32 retract motion dwell timer [ms] *)
    bClampExtendFault_32 : BOOL := FALSE; (* Clamp 32 failed to close in time limit [-] *)
    bClampRetractFault_32 : BOOL := FALSE; (* Clamp 32 failed to open in time limit [-] *)
    nClampCycleCount_32 : DINT := 0; (* Clamp 32 cumulative actuation counter [-] *)
    tClampTimeoutLimit : TIME := T#2200MS; (* Maximum allowable pneumatic clamp travel time [ms] *)

    (* ==================================================================== *)
    (* 8 GEO-LOCATING PIN INDIVIDUAL DIAGNOSTICS & TIMERS                   *)
    (* ==================================================================== *)
    tPinLiftTimer_01 : TIME := T#0MS; (* Pin 01 lift extension dwell timer [ms] *)
    tPinRetractTimer_01 : TIME := T#0MS; (* Pin 01 retract motion dwell timer [ms] *)
    bPinLiftFault_01 : BOOL := FALSE; (* Pin 01 failed to raise in time limit [-] *)
    bPinRetractFault_01 : BOOL := FALSE; (* Pin 01 failed to lower in time limit [-] *)
    nPinCycleCount_01 : DINT := 0; (* Pin 01 cumulative lift counter [-] *)
    tPinLiftTimer_02 : TIME := T#0MS; (* Pin 02 lift extension dwell timer [ms] *)
    tPinRetractTimer_02 : TIME := T#0MS; (* Pin 02 retract motion dwell timer [ms] *)
    bPinLiftFault_02 : BOOL := FALSE; (* Pin 02 failed to raise in time limit [-] *)
    bPinRetractFault_02 : BOOL := FALSE; (* Pin 02 failed to lower in time limit [-] *)
    nPinCycleCount_02 : DINT := 0; (* Pin 02 cumulative lift counter [-] *)
    tPinLiftTimer_03 : TIME := T#0MS; (* Pin 03 lift extension dwell timer [ms] *)
    tPinRetractTimer_03 : TIME := T#0MS; (* Pin 03 retract motion dwell timer [ms] *)
    bPinLiftFault_03 : BOOL := FALSE; (* Pin 03 failed to raise in time limit [-] *)
    bPinRetractFault_03 : BOOL := FALSE; (* Pin 03 failed to lower in time limit [-] *)
    nPinCycleCount_03 : DINT := 0; (* Pin 03 cumulative lift counter [-] *)
    tPinLiftTimer_04 : TIME := T#0MS; (* Pin 04 lift extension dwell timer [ms] *)
    tPinRetractTimer_04 : TIME := T#0MS; (* Pin 04 retract motion dwell timer [ms] *)
    bPinLiftFault_04 : BOOL := FALSE; (* Pin 04 failed to raise in time limit [-] *)
    bPinRetractFault_04 : BOOL := FALSE; (* Pin 04 failed to lower in time limit [-] *)
    nPinCycleCount_04 : DINT := 0; (* Pin 04 cumulative lift counter [-] *)
    tPinLiftTimer_05 : TIME := T#0MS; (* Pin 05 lift extension dwell timer [ms] *)
    tPinRetractTimer_05 : TIME := T#0MS; (* Pin 05 retract motion dwell timer [ms] *)
    bPinLiftFault_05 : BOOL := FALSE; (* Pin 05 failed to raise in time limit [-] *)
    bPinRetractFault_05 : BOOL := FALSE; (* Pin 05 failed to lower in time limit [-] *)
    nPinCycleCount_05 : DINT := 0; (* Pin 05 cumulative lift counter [-] *)
    tPinLiftTimer_06 : TIME := T#0MS; (* Pin 06 lift extension dwell timer [ms] *)
    tPinRetractTimer_06 : TIME := T#0MS; (* Pin 06 retract motion dwell timer [ms] *)
    bPinLiftFault_06 : BOOL := FALSE; (* Pin 06 failed to raise in time limit [-] *)
    bPinRetractFault_06 : BOOL := FALSE; (* Pin 06 failed to lower in time limit [-] *)
    nPinCycleCount_06 : DINT := 0; (* Pin 06 cumulative lift counter [-] *)
    tPinLiftTimer_07 : TIME := T#0MS; (* Pin 07 lift extension dwell timer [ms] *)
    tPinRetractTimer_07 : TIME := T#0MS; (* Pin 07 retract motion dwell timer [ms] *)
    bPinLiftFault_07 : BOOL := FALSE; (* Pin 07 failed to raise in time limit [-] *)
    bPinRetractFault_07 : BOOL := FALSE; (* Pin 07 failed to lower in time limit [-] *)
    nPinCycleCount_07 : DINT := 0; (* Pin 07 cumulative lift counter [-] *)
    tPinLiftTimer_08 : TIME := T#0MS; (* Pin 08 lift extension dwell timer [ms] *)
    tPinRetractTimer_08 : TIME := T#0MS; (* Pin 08 retract motion dwell timer [ms] *)
    bPinLiftFault_08 : BOOL := FALSE; (* Pin 08 failed to raise in time limit [-] *)
    bPinRetractFault_08 : BOOL := FALSE; (* Pin 08 failed to lower in time limit [-] *)
    nPinCycleCount_08 : DINT := 0; (* Pin 08 cumulative lift counter [-] *)
    tPinTimeoutLimit : TIME := T#1800MS; (* Maximum allowable pin lift cylinder travel time [ms] *)

    (* ==================================================================== *)
    (* 16-STAGE PACKML DETERMINISTIC STATE MACHINE VARIABLES & TIMERS       *)
    (* ==================================================================== *)
    iPackML_State_Current : DINT := 0; (* Active PackML operational stage index [-] *)
    iPackML_State_Next : DINT := 0; (* Target pending PackML operational stage index [-] *)
    tStateDwellTimer : TIME := T#0MS; (* Active PackML state elapsed execution timer [ms] *)
    tPathSegmentTimer : TIME := T#0MS; (* Robotic trajectory contour segment execution timer [ms] *)
    rPathDistanceTraveled_mm : REAL := 0.0; (* Accumulated hemming tool contact path travel [mm] *)
    rTotalPathLength_mm : REAL := 2850.0; (* Total continuous roller hemming perimeter contour [mm] *)
    bPreHemPassDone : BOOL := FALSE; (* Pre-hemming 45 deg pass complete flag [-] *)
    bFinalHemPassDone : BOOL := FALSE; (* Final flat hemming pass complete flag [-] *)
    bCoiningPassDone : BOOL := FALSE; (* Corner miter localized coining pass complete flag [-] *)
    bLaserTraceDone : BOOL := FALSE; (* Roof ditch laser brazing joint inspection complete [-] *)
    bAllClampsConfirmedClosed : BOOL := FALSE; (* Aggregated 32 geo-clamps closed validation flag [-] *)
    bAllClampsConfirmedOpened : BOOL := FALSE; (* Aggregated 32 geo-clamps opened validation flag [-] *)
    bAllPinsConfirmedRaised : BOOL := FALSE; (* Aggregated 8 locating pins raised validation flag [-] *)
    bAllPinsConfirmedLowered : BOOL := FALSE; (* Aggregated 8 locating pins retracted validation flag [-] *)
    rApproachDetectForce_kN : REAL := 0.500; (* Touch sensing contact threshold [kN] *)
    rSeamBrazingWireFeed_mpm : REAL := 2.800; (* Laser brazing wire feed setpoint [m/min] *)
    nCoiningCornerIndex : DINT := 1; (* Active corner index for coining dwell [-] *)
    tVisionPreScanDwellTimer : TIME := T#0MS; (* Dwell timer for vision pre-scan [ms] *)
    tVisionPreScanDwellLimit : TIME := T#850MS; (* Vision pre-scan duration [ms] *)
    tIntermediateScanDwellTimer : TIME := T#0MS; (* Dwell timer for intermediate scan [ms] *)
    tIntermediateScanDwellLimit : TIME := T#600MS; (* Intermediate scan duration [ms] *)
    tCoiningDwellTimer : TIME := T#0MS; (* Dwell timer for localized coining [ms] *)
    tCoiningDwellLimit : TIME := T#450MS; (* Coining hold duration per corner [ms] *)
    tLaserBrazingDwellTimer : TIME := T#0MS; (* Dwell timer for roof ditch brazing [ms] *)
    tLaserBrazingDwellLimit : TIME := T#3500MS; (* Laser joint trace duration [ms] *)
    tRetractDwellTimer : TIME := T#0MS; (* Dwell timer for robot retract to home [ms] *)
    tRetractDwellLimit : TIME := T#1200MS; (* Robot retract clearance duration [ms] *)
    tTransferDwellTimer : TIME := T#0MS; (* Dwell timer for transfer outfeed [ms] *)
    tTransferDwellLimit : TIME := T#1000MS; (* Transfer outfeed handshake duration [ms] *)
    tCalibrationDwellTimer : TIME := T#0MS; (* Dwell timer for tool calibration [ms] *)
    tCalibrationDwellLimit : TIME := T#2000MS; (* Automated tool calibration duration [ms] *)

    (* ==================================================================== *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM CHANNELS & DEBOUNCE STRUCTURES*)
    (* ==================================================================== *)
    rRobotA_MaxCurrent_A : REAL := 0.0; (* Robot A maximum servo current [A] *)
    rRobotB_MaxCurrent_A : REAL := 0.0; (* Robot B maximum servo current [A] *)
    (* Alarm Channel: RollerForce (Roller tool normal force) *)
    rLimit_HH_RollerForce : REAL := 9.000; (* High-High critical trip setpoint [kN] *)
    rLimit_H_RollerForce : REAL := 8.200; (* High process warning setpoint [kN] *)
    rLimit_L_RollerForce : REAL := 1.400; (* Low process warning setpoint [kN] *)
    rLimit_LL_RollerForce : REAL := 0.800; (* Low-Low critical trip setpoint [kN] *)
    rDeadband_RollerForce : REAL := 0.150; (* Hysteresis recovery deadband [kN] *)
    bTrip_HH_RollerForce : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_RollerForce : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_RollerForce : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_RollerForce : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_RollerForce : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_RollerForce : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_RollerForce : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_RollerForce : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_RollerForce : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_RollerForce : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_RollerForce : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_RollerForce : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_RollerForce : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_RollerForce : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: FlangeRollIn (Flange roll-in pull-in defect) *)
    rLimit_HH_FlangeRollIn : REAL := 0.500; (* High-High critical trip setpoint [mm] *)
    rLimit_H_FlangeRollIn : REAL := 0.350; (* High process warning setpoint [mm] *)
    rLimit_L_FlangeRollIn : REAL := -0.200; (* Low process warning setpoint [mm] *)
    rLimit_LL_FlangeRollIn : REAL := -0.400; (* Low-Low critical trip setpoint [mm] *)
    rDeadband_FlangeRollIn : REAL := 0.030; (* Hysteresis recovery deadband [mm] *)
    bTrip_HH_FlangeRollIn : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_FlangeRollIn : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_FlangeRollIn : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_FlangeRollIn : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_FlangeRollIn : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_FlangeRollIn : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_FlangeRollIn : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_FlangeRollIn : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_FlangeRollIn : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_FlangeRollIn : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_FlangeRollIn : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_FlangeRollIn : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_FlangeRollIn : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_FlangeRollIn : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: RobotTrackingLag (Robot cooperative trajectory tracking lag) *)
    rLimit_HH_RobotTrackingLag : REAL := 1.250; (* High-High critical trip setpoint [mm] *)
    rLimit_H_RobotTrackingLag : REAL := 0.800; (* High process warning setpoint [mm] *)
    rLimit_L_RobotTrackingLag : REAL := 0.000; (* Low process warning setpoint [mm] *)
    rLimit_LL_RobotTrackingLag : REAL := 0.000; (* Low-Low critical trip setpoint [mm] *)
    rDeadband_RobotTrackingLag : REAL := 0.050; (* Hysteresis recovery deadband [mm] *)
    bTrip_HH_RobotTrackingLag : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_RobotTrackingLag : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_RobotTrackingLag : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_RobotTrackingLag : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_RobotTrackingLag : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_RobotTrackingLag : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_RobotTrackingLag : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_RobotTrackingLag : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_RobotTrackingLag : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_RobotTrackingLag : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_RobotTrackingLag : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_RobotTrackingLag : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_RobotTrackingLag : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_RobotTrackingLag : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: ClampPressure (Pneumatic geo-clamp header pressure) *)
    rLimit_HH_ClampPressure : REAL := 8.200; (* High-High critical trip setpoint [bar] *)
    rLimit_H_ClampPressure : REAL := 7.500; (* High process warning setpoint [bar] *)
    rLimit_L_ClampPressure : REAL := 5.200; (* Low process warning setpoint [bar] *)
    rLimit_LL_ClampPressure : REAL := 4.200; (* Low-Low critical trip setpoint [bar] *)
    rDeadband_ClampPressure : REAL := 0.250; (* Hysteresis recovery deadband [bar] *)
    bTrip_HH_ClampPressure : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_ClampPressure : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_ClampPressure : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_ClampPressure : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_ClampPressure : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_ClampPressure : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_ClampPressure : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_ClampPressure : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_ClampPressure : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_ClampPressure : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_ClampPressure : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_ClampPressure : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_ClampPressure : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_ClampPressure : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: SpindleVibration (Roller spindle bearing RMS vibration) *)
    rLimit_HH_SpindleVibration : REAL := 18.500; (* High-High critical trip setpoint [mm/s] *)
    rLimit_H_SpindleVibration : REAL := 12.000; (* High process warning setpoint [mm/s] *)
    rLimit_L_SpindleVibration : REAL := 0.000; (* Low process warning setpoint [mm/s] *)
    rLimit_LL_SpindleVibration : REAL := 0.000; (* Low-Low critical trip setpoint [mm/s] *)
    rDeadband_SpindleVibration : REAL := 1.000; (* Hysteresis recovery deadband [mm/s] *)
    bTrip_HH_SpindleVibration : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_SpindleVibration : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_SpindleVibration : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_SpindleVibration : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_SpindleVibration : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_SpindleVibration : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_SpindleVibration : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_SpindleVibration : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_SpindleVibration : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_SpindleVibration : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_SpindleVibration : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_SpindleVibration : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_SpindleVibration : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_SpindleVibration : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: SheetThickness (Sheet metal thickness variation) *)
    rLimit_HH_SheetThickness : REAL := 1.700; (* High-High critical trip setpoint [mm] *)
    rLimit_H_SheetThickness : REAL := 1.550; (* High process warning setpoint [mm] *)
    rLimit_L_SheetThickness : REAL := 0.650; (* Low process warning setpoint [mm] *)
    rLimit_LL_SheetThickness : REAL := 0.520; (* Low-Low critical trip setpoint [mm] *)
    rDeadband_SheetThickness : REAL := 0.040; (* Hysteresis recovery deadband [mm] *)
    bTrip_HH_SheetThickness : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_SheetThickness : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_SheetThickness : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_SheetThickness : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_SheetThickness : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_SheetThickness : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_SheetThickness : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_SheetThickness : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_SheetThickness : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_SheetThickness : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_SheetThickness : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_SheetThickness : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_SheetThickness : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_SheetThickness : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: LaserBrazingGap (Roof ditch seam brazing optical gap) *)
    rLimit_HH_LaserBrazingGap : REAL := 0.700; (* High-High critical trip setpoint [mm] *)
    rLimit_H_LaserBrazingGap : REAL := 0.450; (* High process warning setpoint [mm] *)
    rLimit_L_LaserBrazingGap : REAL := 0.100; (* Low process warning setpoint [mm] *)
    rLimit_LL_LaserBrazingGap : REAL := 0.050; (* Low-Low critical trip setpoint [mm] *)
    rDeadband_LaserBrazingGap : REAL := 0.030; (* Hysteresis recovery deadband [mm] *)
    bTrip_HH_LaserBrazingGap : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_LaserBrazingGap : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_LaserBrazingGap : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_LaserBrazingGap : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_LaserBrazingGap : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_LaserBrazingGap : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_LaserBrazingGap : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_LaserBrazingGap : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_LaserBrazingGap : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_LaserBrazingGap : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_LaserBrazingGap : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_LaserBrazingGap : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_LaserBrazingGap : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_LaserBrazingGap : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: PiezoTemperature (Piezo dynamic force actuator core temperature) *)
    rLimit_HH_PiezoTemperature : REAL := 85.000; (* High-High critical trip setpoint [deg C] *)
    rLimit_H_PiezoTemperature : REAL := 72.000; (* High process warning setpoint [deg C] *)
    rLimit_L_PiezoTemperature : REAL := 0.000; (* Low process warning setpoint [deg C] *)
    rLimit_LL_PiezoTemperature : REAL := 0.000; (* Low-Low critical trip setpoint [deg C] *)
    rDeadband_PiezoTemperature : REAL := 3.000; (* Hysteresis recovery deadband [deg C] *)
    bTrip_HH_PiezoTemperature : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_PiezoTemperature : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_PiezoTemperature : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_PiezoTemperature : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_PiezoTemperature : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_PiezoTemperature : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_PiezoTemperature : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_PiezoTemperature : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_PiezoTemperature : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_PiezoTemperature : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_PiezoTemperature : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_PiezoTemperature : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_PiezoTemperature : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_PiezoTemperature : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: RobotA_Current (Robot A Joint maximum servo current) *)
    rLimit_HH_RobotA_Current : REAL := 42.000; (* High-High critical trip setpoint [A] *)
    rLimit_H_RobotA_Current : REAL := 34.000; (* High process warning setpoint [A] *)
    rLimit_L_RobotA_Current : REAL := 0.000; (* Low process warning setpoint [A] *)
    rLimit_LL_RobotA_Current : REAL := 0.000; (* Low-Low critical trip setpoint [A] *)
    rDeadband_RobotA_Current : REAL := 2.000; (* Hysteresis recovery deadband [A] *)
    bTrip_HH_RobotA_Current : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_RobotA_Current : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_RobotA_Current : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_RobotA_Current : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_RobotA_Current : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_RobotA_Current : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_RobotA_Current : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_RobotA_Current : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_RobotA_Current : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_RobotA_Current : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_RobotA_Current : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_RobotA_Current : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_RobotA_Current : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_RobotA_Current : BOOL := FALSE; (* Audible escalation flag [-] *)
    (* Alarm Channel: RobotB_Current (Robot B Joint maximum servo current) *)
    rLimit_HH_RobotB_Current : REAL := 42.000; (* High-High critical trip setpoint [A] *)
    rLimit_H_RobotB_Current : REAL := 34.000; (* High process warning setpoint [A] *)
    rLimit_L_RobotB_Current : REAL := 0.000; (* Low process warning setpoint [A] *)
    rLimit_LL_RobotB_Current : REAL := 0.000; (* Low-Low critical trip setpoint [A] *)
    rDeadband_RobotB_Current : REAL := 2.000; (* Hysteresis recovery deadband [A] *)
    bTrip_HH_RobotB_Current : BOOL := FALSE; (* High-High active trip status [-] *)
    bTrip_H_RobotB_Current : BOOL := FALSE; (* High active warning status [-] *)
    bTrip_L_RobotB_Current : BOOL := FALSE; (* Low active warning status [-] *)
    bTrip_LL_RobotB_Current : BOOL := FALSE; (* Low-Low active trip status [-] *)
    bAck_HH_RobotB_Current : BOOL := FALSE; (* Acknowledged latch flag HH [-] *)
    bAck_H_RobotB_Current : BOOL := FALSE; (* Acknowledged latch flag H [-] *)
    bAck_L_RobotB_Current : BOOL := FALSE; (* Acknowledged latch flag L [-] *)
    bAck_LL_RobotB_Current : BOOL := FALSE; (* Acknowledged latch flag LL [-] *)
    tDebounceTimer_HH_RobotB_Current : TIME := T#0MS; (* On-delay debounce timer HH [ms] *)
    tDebounceTimer_H_RobotB_Current : TIME := T#0MS; (* On-delay debounce timer H [ms] *)
    tDebounceTimer_L_RobotB_Current : TIME := T#0MS; (* On-delay debounce timer L [ms] *)
    tDebounceTimer_LL_RobotB_Current : TIME := T#0MS; (* On-delay debounce timer LL [ms] *)
    tEscalationTimer_RobotB_Current : TIME := T#0MS; (* Priority escalation timer [ms] *)
    bEscalated_RobotB_Current : BOOL := FALSE; (* Audible escalation flag [-] *)
    tAlarmDebounceLimit : TIME := T#80MS; (* Standard on-delay debounce filter time [ms] *)
    tAlarmEscalationLimit : TIME := T#5000MS; (* Unacknowledged alarm escalation period [ms] *)

    (* ==================================================================== *)
    (* ISO 13849-1 CAT 4 / PL e SAFETY CIRCUIT INTERNAL LOGIC & PULSES     *)
    (* ==================================================================== *)
    bSafetyHealthy_Master : BOOL := FALSE; (* Aggregated Cat 4 safety system healthy [-] *)
    bEStopHealthy : BOOL := FALSE; (* Dual-channel E-Stop loop healthy [-] *)
    bSafetyGatesHealthy : BOOL := FALSE; (* Dual-channel safety gate interlocks healthy [-] *)
    bLightCurtainHealthy : BOOL := FALSE; (* Optical safety light curtains clear [-] *)
    bDumpValveSpoolHealthy : BOOL := FALSE; (* Safety pneumatic dump valve spool position healthy [-] *)
    tDiscrepancy_EStop : TIME := T#0MS; (* E-Stop cross-channel discrepancy timer [ms] *)
    tDiscrepancy_Gate : TIME := T#0MS; (* Gate cross-channel discrepancy timer [ms] *)
    tDiscrepancy_Curtain : TIME := T#0MS; (* Light curtain cross-channel discrepancy timer [ms] *)
    tDumpValveSpoolTravelTimer : TIME := T#0MS; (* Dump valve feedback shift timer [ms] *)
    tSafetyPulseTimer : TIME := T#0MS; (* Dynamic cross-circuit test pulse clock timer [ms] *)
    bTestPulse_A : BOOL := TRUE; (* Dynamic test pulse signal Channel A [-] *)
    bTestPulse_B : BOOL := TRUE; (* Dynamic test pulse signal Channel B [-] *)
    bSafetyCrossFault_EStop : BOOL := FALSE; (* Cross-circuit short circuit detected on E-Stop [-] *)
    bSafetyCrossFault_Gate : BOOL := FALSE; (* Cross-circuit short circuit detected on Gate [-] *)
    bSafetyCrossFault_Curtain : BOOL := FALSE; (* Cross-circuit short detected on Light Curtain [-] *)
    bDumpValveSpoolStuckFault : BOOL := FALSE; (* Safety dump valve mechanical spool stuck fault [-] *)
    bSafetyManualResetLatched : BOOL := FALSE; (* Safety circuit reset push button latched [-] *)
    bResetPush_Prev : BOOL := FALSE; (* Previous scan reset button state [-] *)
    bResetPush_RisingEdge : BOOL := FALSE; (* Detected rising edge on safety reset [-] *)
    tSafetyResetPushTimer : TIME := T#0MS; (* Reset button continuous depression qualification timer [ms] *)
    tSafetyDiscrepancyLimit : TIME := T#40MS; (* ISO 13849-1 maximum dual-channel discrepancy time [ms] *)
    tDumpValveShiftLimit : TIME := T#120MS; (* Monitored safety valve maximum spool travel time [ms] *)

    (* ==================================================================== *)
    (* BIT-PACKED TELEMETRY & CLAMP DIAGNOSTIC WORDS                       *)
    (* ==================================================================== *)
    dwClampClosedWord_1_32 : DWORD := 16#00000000; (* Bitwise status of clamps 1-32 closed [-] *)
    dwClampOpenedWord_1_32 : DWORD := 16#00000000; (* Bitwise status of clamps 1-32 opened [-] *)
    dwPinRaisedWord_1_8 : DWORD := 16#00000000; (* Bitwise status of pins 1-8 raised [-] *)
    dwPinLoweredWord_1_8 : DWORD := 16#00000000; (* Bitwise status of pins 1-8 lowered [-] *)
    dwClampFaultWord_1_32 : DWORD := 16#00000000; (* Bitwise status of clamp travel faults 1-32 [-] *)
    dwPinFaultWord_1_8 : DWORD := 16#00000000; (* Bitwise status of pin travel faults 1-8 [-] *)
END_VAR

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* Sensors: Roller Force Transducers, Robot TCP Encoders, Clamp Header Pressure, Laser Seam Gap         *)
(* ==================================================================================================== *)

(* Convert PLC deterministic scan period to real seconds *)
rScanCycleSeconds := TIME_TO_REAL(tTaskCycleTime) / 1000.0;
IF rScanCycleSeconds <= 0.0001 THEN
    rScanCycleSeconds := 0.010; (* Fallback 10 ms deterministic scan *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR VOTING LOGIC: FORCE TRANSDUCER TRIAD [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Auto-tare offset compensation for Force zero-point drift *)
rCorr_Force_ChA := rRollerForce_ChA - rTare_Offset_Force_ChA;
rCorr_Force_ChB := rRollerForce_ChB - rTare_Offset_Force_ChB;
rCorr_Force_ChC := rRollerForce_ChC - rTare_Offset_Force_ChC;
(* Physical range plausibility boundary verification *)
bValid_Force_A := (rCorr_Force_ChA >= -0.200) AND (rCorr_Force_ChA <= 12.500);
bValid_Force_B := (rCorr_Force_ChB >= -0.200) AND (rCorr_Force_ChB <= 12.500);
bValid_Force_C := (rCorr_Force_ChC >= -0.200) AND (rCorr_Force_ChC <= 12.500);

(* Compute absolute pairwise differential magnitudes *)
rDiff_Force_AB := ABS(rCorr_Force_ChA - rCorr_Force_ChB);
rDiff_Force_BC := ABS(rCorr_Force_ChB - rCorr_Force_ChC);
rDiff_Force_CA := ABS(rCorr_Force_ChC - rCorr_Force_ChA);

(* Evaluate pairwise channel tolerance agreement *)
bAgree_Force_AB := (rDiff_Force_AB <= rTMR_Force_Tolerance) AND bValid_Force_A AND bValid_Force_B;
bAgree_Force_BC := (rDiff_Force_BC <= rTMR_Force_Tolerance) AND bValid_Force_B AND bValid_Force_C;
bAgree_Force_CA := (rDiff_Force_CA <= rTMR_Force_Tolerance) AND bValid_Force_C AND bValid_Force_A;

(* Dynamic temporal rate-of-change drift detection *)
rDriftRate_Force_ChA := ABS(rCorr_Force_ChA - rPrev_Force_ChA) / rScanCycleSeconds;
rDriftRate_Force_ChB := ABS(rCorr_Force_ChB - rPrev_Force_ChB) / rScanCycleSeconds;
rDriftRate_Force_ChC := ABS(rCorr_Force_ChC - rPrev_Force_ChC) / rScanCycleSeconds;
rPrev_Force_ChA := rCorr_Force_ChA;
rPrev_Force_ChB := rCorr_Force_ChB;
rPrev_Force_ChC := rCorr_Force_ChC;
bDriftFault_Force_A := (rDriftRate_Force_ChA > 25.0);
bDriftFault_Force_B := (rDriftRate_Force_ChB > 25.0);
bDriftFault_Force_C := (rDriftRate_Force_ChC > 25.0);

(* 2oo3 Decision Matrix with Bumpless Degradation & Discrepancy Timers *)
IF bAgree_Force_AB AND bAgree_Force_BC AND bAgree_Force_CA THEN
    (* Nominal 2oo3 Condition: All 3 channels congruent -> Median / Mean of 3 *)
    rVoted_RollerForce_kN := (rCorr_Force_ChA + rCorr_Force_ChB + rCorr_Force_ChC) / 3.0;
    tDiscrep_Timer_Force_A := T#0MS;
    tDiscrep_Timer_Force_B := T#0MS;
    tDiscrep_Timer_Force_C := T#0MS;
    bTMR_Force_Degraded_AB := FALSE;
    bTMR_Force_Degraded_BC := FALSE;
    bTMR_Force_Degraded_CA := FALSE;
    bTMR_Force_Tripped := FALSE;
ELSIF bAgree_Force_AB AND NOT bAgree_Force_BC AND NOT bAgree_Force_CA THEN
    (* Channels A & B agree; Channel C deviates *)
    rVoted_RollerForce_kN := (rCorr_Force_ChA + rCorr_Force_ChB) / 2.0;
    tDiscrep_Timer_Force_C := tDiscrep_Timer_Force_C + tTaskCycleTime;
    tDiscrep_Timer_Force_A := T#0MS;
    tDiscrep_Timer_Force_B := T#0MS;
    IF tDiscrep_Timer_Force_C >= tTMR_Discrepancy_Limit THEN
        bTMR_Force_Degraded_AB := TRUE;
    END_IF;
ELSIF bAgree_Force_BC AND NOT bAgree_Force_AB AND NOT bAgree_Force_CA THEN
    (* Channels B & C agree; Channel A deviates *)
    rVoted_RollerForce_kN := (rCorr_Force_ChB + rCorr_Force_ChC) / 2.0;
    tDiscrep_Timer_Force_A := tDiscrep_Timer_Force_A + tTaskCycleTime;
    tDiscrep_Timer_Force_B := T#0MS;
    tDiscrep_Timer_Force_C := T#0MS;
    IF tDiscrep_Timer_Force_A >= tTMR_Discrepancy_Limit THEN
        bTMR_Force_Degraded_BC := TRUE;
    END_IF;
ELSIF bAgree_Force_CA AND NOT bAgree_Force_AB AND NOT bAgree_Force_BC THEN
    (* Channels C & A agree; Channel B deviates *)
    rVoted_RollerForce_kN := (rCorr_Force_ChC + rCorr_Force_ChA) / 2.0;
    tDiscrep_Timer_Force_B := tDiscrep_Timer_Force_B + tTaskCycleTime;
    tDiscrep_Timer_Force_A := T#0MS;
    tDiscrep_Timer_Force_C := T#0MS;
    IF tDiscrep_Timer_Force_B >= tTMR_Discrepancy_Limit THEN
        bTMR_Force_Degraded_CA := TRUE;
    END_IF;
ELSE
    (* Critical Discrepancy: No two channels agree within tolerance *)
    tDiscrep_Timer_Force_A := tDiscrep_Timer_Force_A + tTaskCycleTime;
    tDiscrep_Timer_Force_B := tDiscrep_Timer_Force_B + tTaskCycleTime;
    tDiscrep_Timer_Force_C := tDiscrep_Timer_Force_C + tTaskCycleTime;
    IF (tDiscrep_Timer_Force_A >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_Force_B >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_Force_C >= tTMR_Discrepancy_Limit) THEN
        bTMR_Force_Tripped := TRUE;
    END_IF;
    (* Bumpless hold: Maintain previous valid voted output value *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR VOTING LOGIC: TCP TRANSDUCER TRIAD [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Physical range plausibility boundary verification *)
bValid_TCP_A := (rRobotTCP_Z_ChA >= -100.000) AND (rRobotTCP_Z_ChA <= 800.000);
bValid_TCP_B := (rRobotTCP_Z_ChB >= -100.000) AND (rRobotTCP_Z_ChB <= 800.000);
bValid_TCP_C := (rRobotTCP_Z_ChC >= -100.000) AND (rRobotTCP_Z_ChC <= 800.000);

(* Compute absolute pairwise differential magnitudes *)
rDiff_TCP_AB := ABS(rRobotTCP_Z_ChA - rRobotTCP_Z_ChB);
rDiff_TCP_BC := ABS(rRobotTCP_Z_ChB - rRobotTCP_Z_ChC);
rDiff_TCP_CA := ABS(rRobotTCP_Z_ChC - rRobotTCP_Z_ChA);

(* Evaluate pairwise channel tolerance agreement *)
bAgree_TCP_AB := (rDiff_TCP_AB <= rTMR_TCP_Tolerance) AND bValid_TCP_A AND bValid_TCP_B;
bAgree_TCP_BC := (rDiff_TCP_BC <= rTMR_TCP_Tolerance) AND bValid_TCP_B AND bValid_TCP_C;
bAgree_TCP_CA := (rDiff_TCP_CA <= rTMR_TCP_Tolerance) AND bValid_TCP_C AND bValid_TCP_A;

(* Dynamic temporal rate-of-change drift detection *)
rDriftRate_TCP_ChA := ABS(rRobotTCP_Z_ChA - rPrev_TCP_ChA) / rScanCycleSeconds;
rDriftRate_TCP_ChB := ABS(rRobotTCP_Z_ChB - rPrev_TCP_ChB) / rScanCycleSeconds;
rDriftRate_TCP_ChC := ABS(rRobotTCP_Z_ChC - rPrev_TCP_ChC) / rScanCycleSeconds;
rPrev_TCP_ChA := rRobotTCP_Z_ChA;
rPrev_TCP_ChB := rRobotTCP_Z_ChB;
rPrev_TCP_ChC := rRobotTCP_Z_ChC;
bDriftFault_TCP_A := (rDriftRate_TCP_ChA > 150.0);
bDriftFault_TCP_B := (rDriftRate_TCP_ChB > 150.0);
bDriftFault_TCP_C := (rDriftRate_TCP_ChC > 150.0);

(* 2oo3 Decision Matrix with Bumpless Degradation & Discrepancy Timers *)
IF bAgree_TCP_AB AND bAgree_TCP_BC AND bAgree_TCP_CA THEN
    (* Nominal 2oo3 Condition: All 3 channels congruent -> Median / Mean of 3 *)
    rVoted_RobotTCP_Z_mm := (rRobotTCP_Z_ChA + rRobotTCP_Z_ChB + rRobotTCP_Z_ChC) / 3.0;
    tDiscrep_Timer_TCP_A := T#0MS;
    tDiscrep_Timer_TCP_B := T#0MS;
    tDiscrep_Timer_TCP_C := T#0MS;
    bTMR_TCP_Degraded_AB := FALSE;
    bTMR_TCP_Degraded_BC := FALSE;
    bTMR_TCP_Degraded_CA := FALSE;
    bTMR_TCP_Tripped := FALSE;
ELSIF bAgree_TCP_AB AND NOT bAgree_TCP_BC AND NOT bAgree_TCP_CA THEN
    (* Channels A & B agree; Channel C deviates *)
    rVoted_RobotTCP_Z_mm := (rRobotTCP_Z_ChA + rRobotTCP_Z_ChB) / 2.0;
    tDiscrep_Timer_TCP_C := tDiscrep_Timer_TCP_C + tTaskCycleTime;
    tDiscrep_Timer_TCP_A := T#0MS;
    tDiscrep_Timer_TCP_B := T#0MS;
    IF tDiscrep_Timer_TCP_C >= tTMR_Discrepancy_Limit THEN
        bTMR_TCP_Degraded_AB := TRUE;
    END_IF;
ELSIF bAgree_TCP_BC AND NOT bAgree_TCP_AB AND NOT bAgree_TCP_CA THEN
    (* Channels B & C agree; Channel A deviates *)
    rVoted_RobotTCP_Z_mm := (rRobotTCP_Z_ChB + rRobotTCP_Z_ChC) / 2.0;
    tDiscrep_Timer_TCP_A := tDiscrep_Timer_TCP_A + tTaskCycleTime;
    tDiscrep_Timer_TCP_B := T#0MS;
    tDiscrep_Timer_TCP_C := T#0MS;
    IF tDiscrep_Timer_TCP_A >= tTMR_Discrepancy_Limit THEN
        bTMR_TCP_Degraded_BC := TRUE;
    END_IF;
ELSIF bAgree_TCP_CA AND NOT bAgree_TCP_AB AND NOT bAgree_TCP_BC THEN
    (* Channels C & A agree; Channel B deviates *)
    rVoted_RobotTCP_Z_mm := (rRobotTCP_Z_ChC + rRobotTCP_Z_ChA) / 2.0;
    tDiscrep_Timer_TCP_B := tDiscrep_Timer_TCP_B + tTaskCycleTime;
    tDiscrep_Timer_TCP_A := T#0MS;
    tDiscrep_Timer_TCP_C := T#0MS;
    IF tDiscrep_Timer_TCP_B >= tTMR_Discrepancy_Limit THEN
        bTMR_TCP_Degraded_CA := TRUE;
    END_IF;
ELSE
    (* Critical Discrepancy: No two channels agree within tolerance *)
    tDiscrep_Timer_TCP_A := tDiscrep_Timer_TCP_A + tTaskCycleTime;
    tDiscrep_Timer_TCP_B := tDiscrep_Timer_TCP_B + tTaskCycleTime;
    tDiscrep_Timer_TCP_C := tDiscrep_Timer_TCP_C + tTaskCycleTime;
    IF (tDiscrep_Timer_TCP_A >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_TCP_B >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_TCP_C >= tTMR_Discrepancy_Limit) THEN
        bTMR_TCP_Tripped := TRUE;
    END_IF;
    (* Bumpless hold: Maintain previous valid voted output value *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR VOTING LOGIC: CLAMP TRANSDUCER TRIAD [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Physical range plausibility boundary verification *)
bValid_Clamp_A := (rClampPressure_ChA >= 0.000) AND (rClampPressure_ChA <= 12.000);
bValid_Clamp_B := (rClampPressure_ChB >= 0.000) AND (rClampPressure_ChB <= 12.000);
bValid_Clamp_C := (rClampPressure_ChC >= 0.000) AND (rClampPressure_ChC <= 12.000);

(* Compute absolute pairwise differential magnitudes *)
rDiff_Clamp_AB := ABS(rClampPressure_ChA - rClampPressure_ChB);
rDiff_Clamp_BC := ABS(rClampPressure_ChB - rClampPressure_ChC);
rDiff_Clamp_CA := ABS(rClampPressure_ChC - rClampPressure_ChA);

(* Evaluate pairwise channel tolerance agreement *)
bAgree_Clamp_AB := (rDiff_Clamp_AB <= rTMR_Clamp_Tolerance) AND bValid_Clamp_A AND bValid_Clamp_B;
bAgree_Clamp_BC := (rDiff_Clamp_BC <= rTMR_Clamp_Tolerance) AND bValid_Clamp_B AND bValid_Clamp_C;
bAgree_Clamp_CA := (rDiff_Clamp_CA <= rTMR_Clamp_Tolerance) AND bValid_Clamp_C AND bValid_Clamp_A;

(* Dynamic temporal rate-of-change drift detection *)
rDriftRate_Clamp_ChA := ABS(rClampPressure_ChA - rPrev_Clamp_ChA) / rScanCycleSeconds;
rDriftRate_Clamp_ChB := ABS(rClampPressure_ChB - rPrev_Clamp_ChB) / rScanCycleSeconds;
rDriftRate_Clamp_ChC := ABS(rClampPressure_ChC - rPrev_Clamp_ChC) / rScanCycleSeconds;
rPrev_Clamp_ChA := rClampPressure_ChA;
rPrev_Clamp_ChB := rClampPressure_ChB;
rPrev_Clamp_ChC := rClampPressure_ChC;
bDriftFault_Clamp_A := (rDriftRate_Clamp_ChA > 15.0);
bDriftFault_Clamp_B := (rDriftRate_Clamp_ChB > 15.0);
bDriftFault_Clamp_C := (rDriftRate_Clamp_ChC > 15.0);

(* 2oo3 Decision Matrix with Bumpless Degradation & Discrepancy Timers *)
IF bAgree_Clamp_AB AND bAgree_Clamp_BC AND bAgree_Clamp_CA THEN
    (* Nominal 2oo3 Condition: All 3 channels congruent -> Median / Mean of 3 *)
    rVoted_ClampPressure_bar := (rClampPressure_ChA + rClampPressure_ChB + rClampPressure_ChC) / 3.0;
    tDiscrep_Timer_Clamp_A := T#0MS;
    tDiscrep_Timer_Clamp_B := T#0MS;
    tDiscrep_Timer_Clamp_C := T#0MS;
    bTMR_Clamp_Degraded_AB := FALSE;
    bTMR_Clamp_Degraded_BC := FALSE;
    bTMR_Clamp_Degraded_CA := FALSE;
    bTMR_Clamp_Tripped := FALSE;
ELSIF bAgree_Clamp_AB AND NOT bAgree_Clamp_BC AND NOT bAgree_Clamp_CA THEN
    (* Channels A & B agree; Channel C deviates *)
    rVoted_ClampPressure_bar := (rClampPressure_ChA + rClampPressure_ChB) / 2.0;
    tDiscrep_Timer_Clamp_C := tDiscrep_Timer_Clamp_C + tTaskCycleTime;
    tDiscrep_Timer_Clamp_A := T#0MS;
    tDiscrep_Timer_Clamp_B := T#0MS;
    IF tDiscrep_Timer_Clamp_C >= tTMR_Discrepancy_Limit THEN
        bTMR_Clamp_Degraded_AB := TRUE;
    END_IF;
ELSIF bAgree_Clamp_BC AND NOT bAgree_Clamp_AB AND NOT bAgree_Clamp_CA THEN
    (* Channels B & C agree; Channel A deviates *)
    rVoted_ClampPressure_bar := (rClampPressure_ChB + rClampPressure_ChC) / 2.0;
    tDiscrep_Timer_Clamp_A := tDiscrep_Timer_Clamp_A + tTaskCycleTime;
    tDiscrep_Timer_Clamp_B := T#0MS;
    tDiscrep_Timer_Clamp_C := T#0MS;
    IF tDiscrep_Timer_Clamp_A >= tTMR_Discrepancy_Limit THEN
        bTMR_Clamp_Degraded_BC := TRUE;
    END_IF;
ELSIF bAgree_Clamp_CA AND NOT bAgree_Clamp_AB AND NOT bAgree_Clamp_BC THEN
    (* Channels C & A agree; Channel B deviates *)
    rVoted_ClampPressure_bar := (rClampPressure_ChC + rClampPressure_ChA) / 2.0;
    tDiscrep_Timer_Clamp_B := tDiscrep_Timer_Clamp_B + tTaskCycleTime;
    tDiscrep_Timer_Clamp_A := T#0MS;
    tDiscrep_Timer_Clamp_C := T#0MS;
    IF tDiscrep_Timer_Clamp_B >= tTMR_Discrepancy_Limit THEN
        bTMR_Clamp_Degraded_CA := TRUE;
    END_IF;
ELSE
    (* Critical Discrepancy: No two channels agree within tolerance *)
    tDiscrep_Timer_Clamp_A := tDiscrep_Timer_Clamp_A + tTaskCycleTime;
    tDiscrep_Timer_Clamp_B := tDiscrep_Timer_Clamp_B + tTaskCycleTime;
    tDiscrep_Timer_Clamp_C := tDiscrep_Timer_Clamp_C + tTaskCycleTime;
    IF (tDiscrep_Timer_Clamp_A >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_Clamp_B >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_Clamp_C >= tTMR_Discrepancy_Limit) THEN
        bTMR_Clamp_Tripped := TRUE;
    END_IF;
    (* Bumpless hold: Maintain previous valid voted output value *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR VOTING LOGIC: LASER TRANSDUCER TRIAD [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Physical range plausibility boundary verification *)
bValid_Laser_A := (rLaserGap_ChA >= 0.000) AND (rLaserGap_ChA <= 8.000);
bValid_Laser_B := (rLaserGap_ChB >= 0.000) AND (rLaserGap_ChB <= 8.000);
bValid_Laser_C := (rLaserGap_ChC >= 0.000) AND (rLaserGap_ChC <= 8.000);

(* Compute absolute pairwise differential magnitudes *)
rDiff_Laser_AB := ABS(rLaserGap_ChA - rLaserGap_ChB);
rDiff_Laser_BC := ABS(rLaserGap_ChB - rLaserGap_ChC);
rDiff_Laser_CA := ABS(rLaserGap_ChC - rLaserGap_ChA);

(* Evaluate pairwise channel tolerance agreement *)
bAgree_Laser_AB := (rDiff_Laser_AB <= rTMR_Laser_Tolerance) AND bValid_Laser_A AND bValid_Laser_B;
bAgree_Laser_BC := (rDiff_Laser_BC <= rTMR_Laser_Tolerance) AND bValid_Laser_B AND bValid_Laser_C;
bAgree_Laser_CA := (rDiff_Laser_CA <= rTMR_Laser_Tolerance) AND bValid_Laser_C AND bValid_Laser_A;

(* Dynamic temporal rate-of-change drift detection *)
rDriftRate_Laser_ChA := ABS(rLaserGap_ChA - rPrev_Laser_ChA) / rScanCycleSeconds;
rDriftRate_Laser_ChB := ABS(rLaserGap_ChB - rPrev_Laser_ChB) / rScanCycleSeconds;
rDriftRate_Laser_ChC := ABS(rLaserGap_ChC - rPrev_Laser_ChC) / rScanCycleSeconds;
rPrev_Laser_ChA := rLaserGap_ChA;
rPrev_Laser_ChB := rLaserGap_ChB;
rPrev_Laser_ChC := rLaserGap_ChC;
bDriftFault_Laser_A := (rDriftRate_Laser_ChA > 50.0);
bDriftFault_Laser_B := (rDriftRate_Laser_ChB > 50.0);
bDriftFault_Laser_C := (rDriftRate_Laser_ChC > 50.0);

(* 2oo3 Decision Matrix with Bumpless Degradation & Discrepancy Timers *)
IF bAgree_Laser_AB AND bAgree_Laser_BC AND bAgree_Laser_CA THEN
    (* Nominal 2oo3 Condition: All 3 channels congruent -> Median / Mean of 3 *)
    rVoted_LaserGap_mm := (rLaserGap_ChA + rLaserGap_ChB + rLaserGap_ChC) / 3.0;
    tDiscrep_Timer_Laser_A := T#0MS;
    tDiscrep_Timer_Laser_B := T#0MS;
    tDiscrep_Timer_Laser_C := T#0MS;
    bTMR_Laser_Degraded_AB := FALSE;
    bTMR_Laser_Degraded_BC := FALSE;
    bTMR_Laser_Degraded_CA := FALSE;
    bTMR_Laser_Tripped := FALSE;
ELSIF bAgree_Laser_AB AND NOT bAgree_Laser_BC AND NOT bAgree_Laser_CA THEN
    (* Channels A & B agree; Channel C deviates *)
    rVoted_LaserGap_mm := (rLaserGap_ChA + rLaserGap_ChB) / 2.0;
    tDiscrep_Timer_Laser_C := tDiscrep_Timer_Laser_C + tTaskCycleTime;
    tDiscrep_Timer_Laser_A := T#0MS;
    tDiscrep_Timer_Laser_B := T#0MS;
    IF tDiscrep_Timer_Laser_C >= tTMR_Discrepancy_Limit THEN
        bTMR_Laser_Degraded_AB := TRUE;
    END_IF;
ELSIF bAgree_Laser_BC AND NOT bAgree_Laser_AB AND NOT bAgree_Laser_CA THEN
    (* Channels B & C agree; Channel A deviates *)
    rVoted_LaserGap_mm := (rLaserGap_ChB + rLaserGap_ChC) / 2.0;
    tDiscrep_Timer_Laser_A := tDiscrep_Timer_Laser_A + tTaskCycleTime;
    tDiscrep_Timer_Laser_B := T#0MS;
    tDiscrep_Timer_Laser_C := T#0MS;
    IF tDiscrep_Timer_Laser_A >= tTMR_Discrepancy_Limit THEN
        bTMR_Laser_Degraded_BC := TRUE;
    END_IF;
ELSIF bAgree_Laser_CA AND NOT bAgree_Laser_AB AND NOT bAgree_Laser_BC THEN
    (* Channels C & A agree; Channel B deviates *)
    rVoted_LaserGap_mm := (rLaserGap_ChC + rLaserGap_ChA) / 2.0;
    tDiscrep_Timer_Laser_B := tDiscrep_Timer_Laser_B + tTaskCycleTime;
    tDiscrep_Timer_Laser_A := T#0MS;
    tDiscrep_Timer_Laser_C := T#0MS;
    IF tDiscrep_Timer_Laser_B >= tTMR_Discrepancy_Limit THEN
        bTMR_Laser_Degraded_CA := TRUE;
    END_IF;
ELSE
    (* Critical Discrepancy: No two channels agree within tolerance *)
    tDiscrep_Timer_Laser_A := tDiscrep_Timer_Laser_A + tTaskCycleTime;
    tDiscrep_Timer_Laser_B := tDiscrep_Timer_Laser_B + tTaskCycleTime;
    tDiscrep_Timer_Laser_C := tDiscrep_Timer_Laser_C + tTaskCycleTime;
    IF (tDiscrep_Timer_Laser_A >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_Laser_B >= tTMR_Discrepancy_Limit) OR
       (tDiscrep_Timer_Laser_C >= tTMR_Discrepancy_Limit) THEN
        bTMR_Laser_Tripped := TRUE;
    END_IF;
    (* Bumpless hold: Maintain previous valid voted output value *)
END_IF;

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & SHEET METAL PLASTICITY MECHANICS    *)
(* Observer Architecture: 8 States, 4 Inputs, 4 Observed Outputs with Luenberger Innovation Gains        *)
(* ==================================================================================================== *)

(* --- First-Principles Elastic-Plastic Sheet Metal Mechanics --- *)
rEffectiveThickness_t := rSheetThickness_Nominal + (rSheetCoatingWeight_gsm / 7140.0) * 1.0E-3;
IF rEffectiveThickness_t < 0.400 THEN
    rEffectiveThickness_t := 0.850; (* Default gauge safety baseline *)
END_IF;

(* Tangent strain hardening modulus from Hollomon law: sigma = K * eps^n *)
rHardeningModulus_H := rSheetYieldStrength_Mpa * rSheetHardeningExponent_n;

(* Plastic hinge bending moment per unit bend width [N*mm/mm] *)
rPlasticMoment_Mp := (rSheetYieldStrength_Mpa * (rEffectiveThickness_t * rEffectiveThickness_t) / 4.0) *
                     (1.0 + (rSheetHardeningExponent_n / (1.0 + rSheetHardeningExponent_n)) *
                      EXPT((rEffectiveThickness_t / (2.0 * rRollerRadius_mm)), rSheetHardeningExponent_n));

(* Flange curvature at roll contact zone [1/mm] *)
rEffectiveCurvature_K := 1.0 / (rRollerRadius_mm + rEffectiveThickness_t / 2.0);

(* Non-linear elastic springback factor Ks = theta_unloaded / theta_loaded *)
rSpringbackFactor_Ks := 1.0 - (3.0 * ((rSheetYieldStrength_Mpa * rRollerRadius_mm) / (rSheetElasticModulus_GPa * 1000.0 * rEffectiveThickness_t))) +
                        (4.0 * EXPT(((rSheetYieldStrength_Mpa * rRollerRadius_mm) / (rSheetElasticModulus_GPa * 1000.0 * rEffectiveThickness_t)), 3.0));
IF rSpringbackFactor_Ks < 0.800 THEN
    rSpringbackFactor_Ks := 0.800;
ELSIF rSpringbackFactor_Ks > 0.995 THEN
    rSpringbackFactor_Ks := 0.995;
END_IF;

(* Flange edge roll-in pull-in kinematic displacement [mm] *)
rRollInKinematic_Delta := 0.385 * (1.0 - COS(rVisionFlangeAngle_deg * 0.01745329)) * rEffectiveThickness_t +
                          0.045 * SQRT(MAX(0.0, rVoted_RollerForce_kN) / 6.5);

(* Hertzian cylindrical contact semi-width and peak compressive stress *)
rHertzianContactWidth_b := SQRT((4.0 * (rVoted_RollerForce_kN * 1000.0) * rRollerRadius_mm) /
                                (3.14159265 * 15.0 * (rSheetElasticModulus_GPa * 1000.0 / (1.0 - 0.09))));
rEstimated_ContactStress_Mpa := SQRT((rVoted_RollerForce_kN * 1000.0 * rSheetElasticModulus_GPa * 1000.0) /
                                     (3.14159265 * rRollerRadius_mm * 15.0));

(* Robot articulated wrist compliant deflection model: z = F/k + c/k * dF/dt *)
rForce_Derivative := (rVoted_RollerForce_kN - rPrev_Voted_Force) / rScanCycleSeconds;
rPrev_Voted_Force := rVoted_RollerForce_kN;
rEstimated_WristDeflection_mm := (rVoted_RollerForce_kN * 1000.0 / rRobotWristStiffness_k) +
                                 (rRobotWristDamping_c / rRobotWristStiffness_k) * (rForce_Derivative * 1000.0);

(* One-shot Initialization of Discrete State-Space Matrices *)
IF NOT bStateSpaceInitialized THEN
    aA[1, 1] := 0.8845;
    aA[1, 2] := 0.0120;
    aA[1, 3] := -0.0050;
    aA[1, 4] := 0.0010;
    aA[1, 5] := -0.0250;
    aA[1, 6] := 0.0005;
    aA[1, 7] := 0.0000;
    aA[1, 8] := 0.0150;
    aA[2, 1] := -0.0035;
    aA[2, 2] := 0.9250;
    aA[2, 3] := -0.0180;
    aA[2, 4] := 0.0450;
    aA[2, 5] := 0.0020;
    aA[2, 6] := -0.0010;
    aA[2, 7] := 0.0000;
    aA[2, 8] := 0.0000;
    aA[3, 1] := 0.0012;
    aA[3, 2] := 0.0085;
    aA[3, 3] := 0.9420;
    aA[3, 4] := -0.0060;
    aA[3, 5] := 0.0005;
    aA[3, 6] := 0.0000;
    aA[3, 7] := -0.0120;
    aA[3, 8] := 0.0000;
    aA[4, 1] := -0.0008;
    aA[4, 2] := 0.0350;
    aA[4, 3] := -0.0025;
    aA[4, 4] := 0.8950;
    aA[4, 5] := 0.0010;
    aA[4, 6] := 0.0000;
    aA[4, 7] := 0.0000;
    aA[4, 8] := 0.0000;
    aA[5, 1] := 0.0045;
    aA[5, 2] := -0.0010;
    aA[5, 3] := 0.0000;
    aA[5, 4] := 0.0000;
    aA[5, 5] := 0.8650;
    aA[5, 6] := -0.0150;
    aA[5, 7] := 0.0000;
    aA[5, 8] := 0.0000;
    aA[6, 1] := 0.0120;
    aA[6, 2] := -0.0050;
    aA[6, 3] := 0.0000;
    aA[6, 4] := 0.0000;
    aA[6, 5] := 0.0250;
    aA[6, 6] := 0.7850;
    aA[6, 7] := 0.0000;
    aA[6, 8] := 0.0000;
    aA[7, 1] := -0.0015;
    aA[7, 2] := -0.0120;
    aA[7, 3] := 0.0350;
    aA[7, 4] := 0.0050;
    aA[7, 5] := 0.0000;
    aA[7, 6] := 0.0000;
    aA[7, 7] := 0.9150;
    aA[7, 8] := 0.0000;
    aA[8, 1] := 0.0000;
    aA[8, 2] := 0.0000;
    aA[8, 3] := 0.0000;
    aA[8, 4] := 0.0000;
    aA[8, 5] := 0.0000;
    aA[8, 6] := 0.0000;
    aA[8, 7] := 0.0000;
    aA[8, 8] := 0.9550;
    aB[1, 1] := 0.1155;
    aB[1, 2] := 0.0025;
    aB[1, 3] := -0.0150;
    aB[1, 4] := 0.0000;
    aB[2, 1] := -0.0045;
    aB[2, 2] := -0.0250;
    aB[2, 3] := 0.0120;
    aB[2, 4] := 0.0010;
    aB[3, 1] := 0.0018;
    aB[3, 2] := 0.0080;
    aB[3, 3] := -0.0050;
    aB[3, 4] := 0.0000;
    aB[4, 1] := -0.0010;
    aB[4, 2] := -0.0040;
    aB[4, 3] := 0.0020;
    aB[4, 4] := 0.0000;
    aB[5, 1] := 0.0035;
    aB[5, 2] := 0.0000;
    aB[5, 3] := 0.0850;
    aB[5, 4] := 0.0000;
    aB[6, 1] := 0.0080;
    aB[6, 2] := 0.0150;
    aB[6, 3] := 0.0120;
    aB[6, 4] := 0.0000;
    aB[7, 1] := -0.0020;
    aB[7, 2] := -0.0100;
    aB[7, 3] := 0.0050;
    aB[7, 4] := 0.0045;
    aB[8, 1] := 0.0000;
    aB[8, 2] := 0.0000;
    aB[8, 3] := 0.0000;
    aB[8, 4] := 0.0000;
    aC[1, 1] := 1.0000;
    aC[1, 2] := 0.0000;
    aC[1, 3] := 0.0000;
    aC[1, 4] := 0.0000;
    aC[1, 5] := 0.0000;
    aC[1, 6] := 0.0000;
    aC[1, 7] := 0.0000;
    aC[1, 8] := 0.0000;
    aC[2, 1] := 0.0000;
    aC[2, 2] := 1.0000;
    aC[2, 3] := 0.0000;
    aC[2, 4] := 0.0000;
    aC[2, 5] := 0.0000;
    aC[2, 6] := 0.0000;
    aC[2, 7] := 0.0000;
    aC[2, 8] := 0.0000;
    aC[3, 1] := 0.0000;
    aC[3, 2] := 0.0000;
    aC[3, 3] := 0.0000;
    aC[3, 4] := 0.0000;
    aC[3, 5] := 0.0000;
    aC[3, 6] := 0.0000;
    aC[3, 7] := 1.0000;
    aC[3, 8] := 0.0000;
    aC[4, 1] := 0.0000;
    aC[4, 2] := 0.0000;
    aC[4, 3] := 0.0000;
    aC[4, 4] := 0.0000;
    aC[4, 5] := 0.0000;
    aC[4, 6] := 1.0000;
    aC[4, 7] := 0.0000;
    aC[4, 8] := 0.0000;
    aD[1, 1] := 0.0000;
    aD[1, 2] := 0.0000;
    aD[1, 3] := 0.0000;
    aD[1, 4] := 0.0000;
    aD[2, 1] := 0.0000;
    aD[2, 2] := 0.0000;
    aD[2, 3] := 0.0000;
    aD[2, 4] := 0.0000;
    aD[3, 1] := 0.0000;
    aD[3, 2] := 0.0000;
    aD[3, 3] := 0.0000;
    aD[3, 4] := 0.0000;
    aD[4, 1] := 0.0000;
    aD[4, 2] := 0.0000;
    aD[4, 3] := 0.0000;
    aD[4, 4] := 0.0000;
    aL_Observer[1, 1] := 0.1850;
    aL_Observer[1, 2] := -0.0020;
    aL_Observer[1, 3] := 0.0005;
    aL_Observer[1, 4] := 0.0120;
    aL_Observer[2, 1] := -0.0015;
    aL_Observer[2, 2] := 0.2250;
    aL_Observer[2, 3] := -0.0080;
    aL_Observer[2, 4] := -0.0040;
    aL_Observer[3, 1] := 0.0008;
    aL_Observer[3, 2] := 0.0120;
    aL_Observer[3, 3] := 0.1950;
    aL_Observer[3, 4] := 0.0000;
    aL_Observer[4, 1] := -0.0005;
    aL_Observer[4, 2] := 0.0450;
    aL_Observer[4, 3] := 0.0050;
    aL_Observer[4, 4] := 0.0000;
    aL_Observer[5, 1] := 0.0025;
    aL_Observer[5, 2] := 0.0010;
    aL_Observer[5, 3] := 0.0000;
    aL_Observer[5, 4] := -0.0150;
    aL_Observer[6, 1] := 0.0085;
    aL_Observer[6, 2] := -0.0050;
    aL_Observer[6, 3] := 0.0000;
    aL_Observer[6, 4] := 0.2850;
    aL_Observer[7, 1] := -0.0012;
    aL_Observer[7, 2] := -0.0150;
    aL_Observer[7, 3] := 0.2450;
    aL_Observer[7, 4] := 0.0000;
    aL_Observer[8, 1] := 0.0000;
    aL_Observer[8, 2] := 0.0000;
    aL_Observer[8, 3] := 0.0000;
    aL_Observer[8, 4] := 0.0000;
    bStateSpaceInitialized := TRUE;
END_IF;

(* Assemble Plant Vector Measurements & Current Control Commands *)
ayMeas[1] := rVoted_RollerForce_kN * 1000.0; (* Transducer force [N] *)
ayMeas[2] := rVisionFlangeAngle_deg;         (* 3D vision measured flange angle [deg] *)
ayMeas[3] := rVoted_LaserGap_mm;             (* Voted laser seam clearance gap [mm] *)
ayMeas[4] := rRollerSpindleVibration_RMS;     (* Spindle accelerometer RMS [mm/s] *)

au[1] := rRollerNormalForce_Cmd * 1000.0;     (* Piezo normal force actuator [N] *)
au[2] := rRobotFeedrateOverride_Pct;         (* Adaptive path feedrate override [%] *)
au[3] := rLaserSeamTracker_Z_Offset;         (* Robot tool path standoff offset [mm] *)
au[4] := rLaserPower_kW_Cmd;                 (* Laser optical heat input [kW] *)

(* Output Estimation: y_est = C * x + D * u (Unrolled Term by Term) *)
ayEst[1] := aC[1, 1] * axState[1] + aC[1, 2] * axState[2] + aC[1, 3] * axState[3] + aC[1, 4] * axState[4] + aC[1, 5] * axState[5] + aC[1, 6] * axState[6] + aC[1, 7] * axState[7] + aC[1, 8] * axState[8] + aD[1, 1] * au[1] + aD[1, 2] * au[2] + aD[1, 3] * au[3] + aD[1, 4] * au[4];
ayEst[2] := aC[2, 1] * axState[1] + aC[2, 2] * axState[2] + aC[2, 3] * axState[3] + aC[2, 4] * axState[4] + aC[2, 5] * axState[5] + aC[2, 6] * axState[6] + aC[2, 7] * axState[7] + aC[2, 8] * axState[8] + aD[2, 1] * au[1] + aD[2, 2] * au[2] + aD[2, 3] * au[3] + aD[2, 4] * au[4];
ayEst[3] := aC[3, 1] * axState[1] + aC[3, 2] * axState[2] + aC[3, 3] * axState[3] + aC[3, 4] * axState[4] + aC[3, 5] * axState[5] + aC[3, 6] * axState[6] + aC[3, 7] * axState[7] + aC[3, 8] * axState[8] + aD[3, 1] * au[1] + aD[3, 2] * au[2] + aD[3, 3] * au[3] + aD[3, 4] * au[4];
ayEst[4] := aC[4, 1] * axState[1] + aC[4, 2] * axState[2] + aC[4, 3] * axState[3] + aC[4, 4] * axState[4] + aC[4, 5] * axState[5] + aC[4, 6] * axState[6] + aC[4, 7] * axState[7] + aC[4, 8] * axState[8] + aD[4, 1] * au[1] + aD[4, 2] * au[2] + aD[4, 3] * au[3] + aD[4, 4] * au[4];

(* Compute Measurement Innovations (y_meas - y_est) *)
ayInnov[1] := ayMeas[1] - ayEst[1];
ayInnov[2] := ayMeas[2] - ayEst[2];
ayInnov[3] := ayMeas[3] - ayEst[3];
ayInnov[4] := ayMeas[4] - ayEst[4];

(* State Propagation: x[k+1] = A * x[k] + B * u[k] + L * y_innov (Unrolled Term by Term) *)
axState_Next[1] := aA[1, 1] * axState[1] + aA[1, 2] * axState[2] + aA[1, 3] * axState[3] + aA[1, 4] * axState[4] + aA[1, 5] * axState[5] + aA[1, 6] * axState[6] + aA[1, 7] * axState[7] + aA[1, 8] * axState[8] +
                      aB[1, 1] * au[1] + aB[1, 2] * au[2] + aB[1, 3] * au[3] + aB[1, 4] * au[4] +
                      aL_Observer[1, 1] * ayInnov[1] + aL_Observer[1, 2] * ayInnov[2] + aL_Observer[1, 3] * ayInnov[3] + aL_Observer[1, 4] * ayInnov[4];
axState_Next[2] := aA[2, 1] * axState[1] + aA[2, 2] * axState[2] + aA[2, 3] * axState[3] + aA[2, 4] * axState[4] + aA[2, 5] * axState[5] + aA[2, 6] * axState[6] + aA[2, 7] * axState[7] + aA[2, 8] * axState[8] +
                      aB[2, 1] * au[1] + aB[2, 2] * au[2] + aB[2, 3] * au[3] + aB[2, 4] * au[4] +
                      aL_Observer[2, 1] * ayInnov[1] + aL_Observer[2, 2] * ayInnov[2] + aL_Observer[2, 3] * ayInnov[3] + aL_Observer[2, 4] * ayInnov[4];
axState_Next[3] := aA[3, 1] * axState[1] + aA[3, 2] * axState[2] + aA[3, 3] * axState[3] + aA[3, 4] * axState[4] + aA[3, 5] * axState[5] + aA[3, 6] * axState[6] + aA[3, 7] * axState[7] + aA[3, 8] * axState[8] +
                      aB[3, 1] * au[1] + aB[3, 2] * au[2] + aB[3, 3] * au[3] + aB[3, 4] * au[4] +
                      aL_Observer[3, 1] * ayInnov[1] + aL_Observer[3, 2] * ayInnov[2] + aL_Observer[3, 3] * ayInnov[3] + aL_Observer[3, 4] * ayInnov[4];
axState_Next[4] := aA[4, 1] * axState[1] + aA[4, 2] * axState[2] + aA[4, 3] * axState[3] + aA[4, 4] * axState[4] + aA[4, 5] * axState[5] + aA[4, 6] * axState[6] + aA[4, 7] * axState[7] + aA[4, 8] * axState[8] +
                      aB[4, 1] * au[1] + aB[4, 2] * au[2] + aB[4, 3] * au[3] + aB[4, 4] * au[4] +
                      aL_Observer[4, 1] * ayInnov[1] + aL_Observer[4, 2] * ayInnov[2] + aL_Observer[4, 3] * ayInnov[3] + aL_Observer[4, 4] * ayInnov[4];
axState_Next[5] := aA[5, 1] * axState[1] + aA[5, 2] * axState[2] + aA[5, 3] * axState[3] + aA[5, 4] * axState[4] + aA[5, 5] * axState[5] + aA[5, 6] * axState[6] + aA[5, 7] * axState[7] + aA[5, 8] * axState[8] +
                      aB[5, 1] * au[1] + aB[5, 2] * au[2] + aB[5, 3] * au[3] + aB[5, 4] * au[4] +
                      aL_Observer[5, 1] * ayInnov[1] + aL_Observer[5, 2] * ayInnov[2] + aL_Observer[5, 3] * ayInnov[3] + aL_Observer[5, 4] * ayInnov[4];
axState_Next[6] := aA[6, 1] * axState[1] + aA[6, 2] * axState[2] + aA[6, 3] * axState[3] + aA[6, 4] * axState[4] + aA[6, 5] * axState[5] + aA[6, 6] * axState[6] + aA[6, 7] * axState[7] + aA[6, 8] * axState[8] +
                      aB[6, 1] * au[1] + aB[6, 2] * au[2] + aB[6, 3] * au[3] + aB[6, 4] * au[4] +
                      aL_Observer[6, 1] * ayInnov[1] + aL_Observer[6, 2] * ayInnov[2] + aL_Observer[6, 3] * ayInnov[3] + aL_Observer[6, 4] * ayInnov[4];
axState_Next[7] := aA[7, 1] * axState[1] + aA[7, 2] * axState[2] + aA[7, 3] * axState[3] + aA[7, 4] * axState[4] + aA[7, 5] * axState[5] + aA[7, 6] * axState[6] + aA[7, 7] * axState[7] + aA[7, 8] * axState[8] +
                      aB[7, 1] * au[1] + aB[7, 2] * au[2] + aB[7, 3] * au[3] + aB[7, 4] * au[4] +
                      aL_Observer[7, 1] * ayInnov[1] + aL_Observer[7, 2] * ayInnov[2] + aL_Observer[7, 3] * ayInnov[3] + aL_Observer[7, 4] * ayInnov[4];
axState_Next[8] := aA[8, 1] * axState[1] + aA[8, 2] * axState[2] + aA[8, 3] * axState[3] + aA[8, 4] * axState[4] + aA[8, 5] * axState[5] + aA[8, 6] * axState[6] + aA[8, 7] * axState[7] + aA[8, 8] * axState[8] +
                      aB[8, 1] * au[1] + aB[8, 2] * au[2] + aB[8, 3] * au[3] + aB[8, 4] * au[4] +
                      aL_Observer[8, 1] * ayInnov[1] + aL_Observer[8, 2] * ayInnov[2] + aL_Observer[8, 3] * ayInnov[3] + aL_Observer[8, 4] * ayInnov[4];

(* State Update with Physical Saturation & Boundary Clamping *)
axState[1] := axState_Next[1];
axState[2] := axState_Next[2];
axState[3] := axState_Next[3];
axState[4] := axState_Next[4];
axState[5] := axState_Next[5];
axState[6] := axState_Next[6];
axState[7] := axState_Next[7];
axState[8] := axState_Next[8];

IF axState[1] < 0.0 THEN axState[1] := 0.0; END_IF; (* Normal force >= 0 N *)
IF axState[2] < 0.0 THEN axState[2] := 0.0; ELSIF axState[2] > 95.0 THEN axState[2] := 95.0; END_IF; (* Flange angle 0-95 deg *)
IF axState[3] < 0.0 THEN axState[3] := 0.0; ELSIF axState[3] > 3.00 THEN axState[3] := 3.00; END_IF; (* Roll-in 0-3 mm *)
IF axState[7] < 0.0 THEN axState[7] := 0.0; ELSIF axState[7] > 5.00 THEN axState[7] := 5.00; END_IF; (* Seam gap 0-5 mm *)

(* Assign Estimated Physical State Variables to Outputs *)
rEstimated_FlangeAngle_deg := axState[2];
rEstimated_RollIn_mm := axState[3];
rEstimated_Springback_deg := axState[4];
rEstimated_HingeMoment_Nm := rPlasticMoment_Mp / 1000.0;

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (UNROLLED HORIZON N=8)         *)
(* Quadratic Cost Formulation: Min J = Sum(e^T*Q*e + u^T*R*u) + e_N^T*P*e_N with Adjoint Backward Recursion*)
(* ==================================================================================================== *)

(* Setup MPC Reference State Vector [x_ref] Based on Operational State *)
IF iPackML_State_Current = 5 THEN
    (* Pre-hemming 45 deg pass setpoint *)
    ax_ref[1] := 2800.0; (* Roller target normal force [N] *)
    ax_ref[2] := 45.0;   (* Flange target angle [deg] *)
    ax_ref[3] := 0.45;   (* Expected roll-in pull-in [mm] *)
    ax_ref[4] := 1.20;   (* Expected springback angle [deg] *)
    ax_ref[5] := 0.00;   (* Robot TCP deflection target [mm] *)
    ax_ref[6] := 2.50;   (* Vibration threshold limit [m/s2] *)
    ax_ref[7] := 0.80;   (* Seam clearance gap [mm] *)
    ax_ref[8] := 12.0;   (* Clamping reaction load [kN] *)
ELSIF iPackML_State_Current = 7 THEN
    (* Final flat hemming 0 deg pass setpoint *)
    ax_ref[1] := 6500.0; (* Roller target normal force [N] *)
    ax_ref[2] := 0.0;    (* Flange target angle [deg] *)
    ax_ref[3] := 0.75;   (* Expected roll-in pull-in [mm] *)
    ax_ref[4] := 0.35;   (* Expected springback angle [deg] *)
    ax_ref[5] := 0.00;   (* Robot TCP deflection target [mm] *)
    ax_ref[6] := 3.80;   (* Vibration threshold limit [m/s2] *)
    ax_ref[7] := 0.20;   (* Seam clearance gap [mm] *)
    ax_ref[8] := 12.0;   (* Clamping reaction load [kN] *)
ELSIF iPackML_State_Current = 8 THEN
    (* Corner miter coining setpoint *)
    ax_ref[1] := 7800.0; (* Localized coining force [N] *)
    ax_ref[2] := 0.0;    (* Flange target angle [deg] *)
    ax_ref[3] := 0.85;   (* Expected roll-in pull-in [mm] *)
    ax_ref[4] := 0.15;   (* Expected springback angle [deg] *)
    ax_ref[5] := 0.00;   (* Robot TCP deflection target [mm] *)
    ax_ref[6] := 1.50;   (* Vibration threshold limit [m/s2] *)
    ax_ref[7] := 0.10;   (* Seam clearance gap [mm] *)
    ax_ref[8] := 14.0;   (* Clamping reaction load [kN] *)
ELSE
    (* Standby / Idle Reference Setpoints *)
    ax_ref[1] := 0.0;    (* No tool force [N] *)
    ax_ref[2] := 90.0;   (* Unformed flange baseline [deg] *)
    ax_ref[3] := 0.0;    (* Zero roll-in [mm] *)
    ax_ref[4] := 0.0;    (* Zero springback [deg] *)
    ax_ref[5] := 0.0;    (* Zero TCP deflection [mm] *)
    ax_ref[6] := 0.0;    (* Zero vibration [m/s2] *)
    ax_ref[7] := 1.50;   (* Nominal open seam gap [mm] *)
    ax_ref[8] := 0.0;    (* Zero clamp load [kN] *)
END_IF;

(* Initialize MPC Diagonal Penalty Weights Q, R, P *)
aQ_diag[1] := 0.0025; (* Normal force tracking penalty *)
aQ_diag[2] := 1.8500; (* Flange angle orientation penalty *)
aQ_diag[3] := 45.000; (* Roll-in defect penalty *)
aQ_diag[4] := 12.500; (* Elastic springback penalty *)
aQ_diag[5] := 85.000; (* Robot TCP deflection penalty *)
aQ_diag[6] := 0.5000; (* Roller tool vibration penalty *)
aQ_diag[7] := 35.000; (* Seam clearance gap penalty *)
aQ_diag[8] := 0.0100; (* Clamp reaction force penalty *)

aR_diag[1] := 0.0001; (* Piezo force control effort penalty *)
aR_diag[2] := 0.0050; (* Feedrate override rate penalty *)
aR_diag[3] := 25.000; (* Tool Z standoff offset penalty *)
aR_diag[4] := 0.0800; (* Laser optical power penalty *)

aP_diag[1] := 0.0050; (* Terminal state penalties *)
aP_diag[2] := 3.5000;
aP_diag[3] := 80.000;
aP_diag[4] := 25.000;
aP_diag[5] := 150.00;
aP_diag[6] := 1.0000;
aP_diag[7] := 65.000;
aP_diag[8] := 0.0200;

(* Step 0: Initialize State Trajectory at Horizon Start *)
ax_pred[0, 1] := axState[1];
ax_pred[0, 2] := axState[2];
ax_pred[0, 3] := axState[3];
ax_pred[0, 4] := axState[4];
ax_pred[0, 5] := axState[5];
ax_pred[0, 6] := axState[6];
ax_pred[0, 7] := axState[7];
ax_pred[0, 8] := axState[8];

(* Step 1: Forward State Trajectory Simulation Over Horizon N=8 (Fully Unrolled) *)
(* --- Horizon Forward Step k = 0 -> 1 --- *)
ax_pred[1, 1] := aA[1, 1] * ax_pred[0, 1] + aA[1, 2] * ax_pred[0, 2] + aA[1, 3] * ax_pred[0, 3] + aA[1, 4] * ax_pred[0, 4] + aA[1, 5] * ax_pred[0, 5] + aA[1, 6] * ax_pred[0, 6] + aA[1, 7] * ax_pred[0, 7] + aA[1, 8] * ax_pred[0, 8] +
                       aB[1, 1] * au_pred[0, 1] + aB[1, 2] * au_pred[0, 2] + aB[1, 3] * au_pred[0, 3] + aB[1, 4] * au_pred[0, 4];
ax_pred[1, 2] := aA[2, 1] * ax_pred[0, 1] + aA[2, 2] * ax_pred[0, 2] + aA[2, 3] * ax_pred[0, 3] + aA[2, 4] * ax_pred[0, 4] + aA[2, 5] * ax_pred[0, 5] + aA[2, 6] * ax_pred[0, 6] + aA[2, 7] * ax_pred[0, 7] + aA[2, 8] * ax_pred[0, 8] +
                       aB[2, 1] * au_pred[0, 1] + aB[2, 2] * au_pred[0, 2] + aB[2, 3] * au_pred[0, 3] + aB[2, 4] * au_pred[0, 4];
ax_pred[1, 3] := aA[3, 1] * ax_pred[0, 1] + aA[3, 2] * ax_pred[0, 2] + aA[3, 3] * ax_pred[0, 3] + aA[3, 4] * ax_pred[0, 4] + aA[3, 5] * ax_pred[0, 5] + aA[3, 6] * ax_pred[0, 6] + aA[3, 7] * ax_pred[0, 7] + aA[3, 8] * ax_pred[0, 8] +
                       aB[3, 1] * au_pred[0, 1] + aB[3, 2] * au_pred[0, 2] + aB[3, 3] * au_pred[0, 3] + aB[3, 4] * au_pred[0, 4];
ax_pred[1, 4] := aA[4, 1] * ax_pred[0, 1] + aA[4, 2] * ax_pred[0, 2] + aA[4, 3] * ax_pred[0, 3] + aA[4, 4] * ax_pred[0, 4] + aA[4, 5] * ax_pred[0, 5] + aA[4, 6] * ax_pred[0, 6] + aA[4, 7] * ax_pred[0, 7] + aA[4, 8] * ax_pred[0, 8] +
                       aB[4, 1] * au_pred[0, 1] + aB[4, 2] * au_pred[0, 2] + aB[4, 3] * au_pred[0, 3] + aB[4, 4] * au_pred[0, 4];
ax_pred[1, 5] := aA[5, 1] * ax_pred[0, 1] + aA[5, 2] * ax_pred[0, 2] + aA[5, 3] * ax_pred[0, 3] + aA[5, 4] * ax_pred[0, 4] + aA[5, 5] * ax_pred[0, 5] + aA[5, 6] * ax_pred[0, 6] + aA[5, 7] * ax_pred[0, 7] + aA[5, 8] * ax_pred[0, 8] +
                       aB[5, 1] * au_pred[0, 1] + aB[5, 2] * au_pred[0, 2] + aB[5, 3] * au_pred[0, 3] + aB[5, 4] * au_pred[0, 4];
ax_pred[1, 6] := aA[6, 1] * ax_pred[0, 1] + aA[6, 2] * ax_pred[0, 2] + aA[6, 3] * ax_pred[0, 3] + aA[6, 4] * ax_pred[0, 4] + aA[6, 5] * ax_pred[0, 5] + aA[6, 6] * ax_pred[0, 6] + aA[6, 7] * ax_pred[0, 7] + aA[6, 8] * ax_pred[0, 8] +
                       aB[6, 1] * au_pred[0, 1] + aB[6, 2] * au_pred[0, 2] + aB[6, 3] * au_pred[0, 3] + aB[6, 4] * au_pred[0, 4];
ax_pred[1, 7] := aA[7, 1] * ax_pred[0, 1] + aA[7, 2] * ax_pred[0, 2] + aA[7, 3] * ax_pred[0, 3] + aA[7, 4] * ax_pred[0, 4] + aA[7, 5] * ax_pred[0, 5] + aA[7, 6] * ax_pred[0, 6] + aA[7, 7] * ax_pred[0, 7] + aA[7, 8] * ax_pred[0, 8] +
                       aB[7, 1] * au_pred[0, 1] + aB[7, 2] * au_pred[0, 2] + aB[7, 3] * au_pred[0, 3] + aB[7, 4] * au_pred[0, 4];
ax_pred[1, 8] := aA[8, 1] * ax_pred[0, 1] + aA[8, 2] * ax_pred[0, 2] + aA[8, 3] * ax_pred[0, 3] + aA[8, 4] * ax_pred[0, 4] + aA[8, 5] * ax_pred[0, 5] + aA[8, 6] * ax_pred[0, 6] + aA[8, 7] * ax_pred[0, 7] + aA[8, 8] * ax_pred[0, 8] +
                       aB[8, 1] * au_pred[0, 1] + aB[8, 2] * au_pred[0, 2] + aB[8, 3] * au_pred[0, 3] + aB[8, 4] * au_pred[0, 4];
(* --- Horizon Forward Step k = 1 -> 2 --- *)
ax_pred[2, 1] := aA[1, 1] * ax_pred[1, 1] + aA[1, 2] * ax_pred[1, 2] + aA[1, 3] * ax_pred[1, 3] + aA[1, 4] * ax_pred[1, 4] + aA[1, 5] * ax_pred[1, 5] + aA[1, 6] * ax_pred[1, 6] + aA[1, 7] * ax_pred[1, 7] + aA[1, 8] * ax_pred[1, 8] +
                       aB[1, 1] * au_pred[1, 1] + aB[1, 2] * au_pred[1, 2] + aB[1, 3] * au_pred[1, 3] + aB[1, 4] * au_pred[1, 4];
ax_pred[2, 2] := aA[2, 1] * ax_pred[1, 1] + aA[2, 2] * ax_pred[1, 2] + aA[2, 3] * ax_pred[1, 3] + aA[2, 4] * ax_pred[1, 4] + aA[2, 5] * ax_pred[1, 5] + aA[2, 6] * ax_pred[1, 6] + aA[2, 7] * ax_pred[1, 7] + aA[2, 8] * ax_pred[1, 8] +
                       aB[2, 1] * au_pred[1, 1] + aB[2, 2] * au_pred[1, 2] + aB[2, 3] * au_pred[1, 3] + aB[2, 4] * au_pred[1, 4];
ax_pred[2, 3] := aA[3, 1] * ax_pred[1, 1] + aA[3, 2] * ax_pred[1, 2] + aA[3, 3] * ax_pred[1, 3] + aA[3, 4] * ax_pred[1, 4] + aA[3, 5] * ax_pred[1, 5] + aA[3, 6] * ax_pred[1, 6] + aA[3, 7] * ax_pred[1, 7] + aA[3, 8] * ax_pred[1, 8] +
                       aB[3, 1] * au_pred[1, 1] + aB[3, 2] * au_pred[1, 2] + aB[3, 3] * au_pred[1, 3] + aB[3, 4] * au_pred[1, 4];
ax_pred[2, 4] := aA[4, 1] * ax_pred[1, 1] + aA[4, 2] * ax_pred[1, 2] + aA[4, 3] * ax_pred[1, 3] + aA[4, 4] * ax_pred[1, 4] + aA[4, 5] * ax_pred[1, 5] + aA[4, 6] * ax_pred[1, 6] + aA[4, 7] * ax_pred[1, 7] + aA[4, 8] * ax_pred[1, 8] +
                       aB[4, 1] * au_pred[1, 1] + aB[4, 2] * au_pred[1, 2] + aB[4, 3] * au_pred[1, 3] + aB[4, 4] * au_pred[1, 4];
ax_pred[2, 5] := aA[5, 1] * ax_pred[1, 1] + aA[5, 2] * ax_pred[1, 2] + aA[5, 3] * ax_pred[1, 3] + aA[5, 4] * ax_pred[1, 4] + aA[5, 5] * ax_pred[1, 5] + aA[5, 6] * ax_pred[1, 6] + aA[5, 7] * ax_pred[1, 7] + aA[5, 8] * ax_pred[1, 8] +
                       aB[5, 1] * au_pred[1, 1] + aB[5, 2] * au_pred[1, 2] + aB[5, 3] * au_pred[1, 3] + aB[5, 4] * au_pred[1, 4];
ax_pred[2, 6] := aA[6, 1] * ax_pred[1, 1] + aA[6, 2] * ax_pred[1, 2] + aA[6, 3] * ax_pred[1, 3] + aA[6, 4] * ax_pred[1, 4] + aA[6, 5] * ax_pred[1, 5] + aA[6, 6] * ax_pred[1, 6] + aA[6, 7] * ax_pred[1, 7] + aA[6, 8] * ax_pred[1, 8] +
                       aB[6, 1] * au_pred[1, 1] + aB[6, 2] * au_pred[1, 2] + aB[6, 3] * au_pred[1, 3] + aB[6, 4] * au_pred[1, 4];
ax_pred[2, 7] := aA[7, 1] * ax_pred[1, 1] + aA[7, 2] * ax_pred[1, 2] + aA[7, 3] * ax_pred[1, 3] + aA[7, 4] * ax_pred[1, 4] + aA[7, 5] * ax_pred[1, 5] + aA[7, 6] * ax_pred[1, 6] + aA[7, 7] * ax_pred[1, 7] + aA[7, 8] * ax_pred[1, 8] +
                       aB[7, 1] * au_pred[1, 1] + aB[7, 2] * au_pred[1, 2] + aB[7, 3] * au_pred[1, 3] + aB[7, 4] * au_pred[1, 4];
ax_pred[2, 8] := aA[8, 1] * ax_pred[1, 1] + aA[8, 2] * ax_pred[1, 2] + aA[8, 3] * ax_pred[1, 3] + aA[8, 4] * ax_pred[1, 4] + aA[8, 5] * ax_pred[1, 5] + aA[8, 6] * ax_pred[1, 6] + aA[8, 7] * ax_pred[1, 7] + aA[8, 8] * ax_pred[1, 8] +
                       aB[8, 1] * au_pred[1, 1] + aB[8, 2] * au_pred[1, 2] + aB[8, 3] * au_pred[1, 3] + aB[8, 4] * au_pred[1, 4];
(* --- Horizon Forward Step k = 2 -> 3 --- *)
ax_pred[3, 1] := aA[1, 1] * ax_pred[2, 1] + aA[1, 2] * ax_pred[2, 2] + aA[1, 3] * ax_pred[2, 3] + aA[1, 4] * ax_pred[2, 4] + aA[1, 5] * ax_pred[2, 5] + aA[1, 6] * ax_pred[2, 6] + aA[1, 7] * ax_pred[2, 7] + aA[1, 8] * ax_pred[2, 8] +
                       aB[1, 1] * au_pred[2, 1] + aB[1, 2] * au_pred[2, 2] + aB[1, 3] * au_pred[2, 3] + aB[1, 4] * au_pred[2, 4];
ax_pred[3, 2] := aA[2, 1] * ax_pred[2, 1] + aA[2, 2] * ax_pred[2, 2] + aA[2, 3] * ax_pred[2, 3] + aA[2, 4] * ax_pred[2, 4] + aA[2, 5] * ax_pred[2, 5] + aA[2, 6] * ax_pred[2, 6] + aA[2, 7] * ax_pred[2, 7] + aA[2, 8] * ax_pred[2, 8] +
                       aB[2, 1] * au_pred[2, 1] + aB[2, 2] * au_pred[2, 2] + aB[2, 3] * au_pred[2, 3] + aB[2, 4] * au_pred[2, 4];
ax_pred[3, 3] := aA[3, 1] * ax_pred[2, 1] + aA[3, 2] * ax_pred[2, 2] + aA[3, 3] * ax_pred[2, 3] + aA[3, 4] * ax_pred[2, 4] + aA[3, 5] * ax_pred[2, 5] + aA[3, 6] * ax_pred[2, 6] + aA[3, 7] * ax_pred[2, 7] + aA[3, 8] * ax_pred[2, 8] +
                       aB[3, 1] * au_pred[2, 1] + aB[3, 2] * au_pred[2, 2] + aB[3, 3] * au_pred[2, 3] + aB[3, 4] * au_pred[2, 4];
ax_pred[3, 4] := aA[4, 1] * ax_pred[2, 1] + aA[4, 2] * ax_pred[2, 2] + aA[4, 3] * ax_pred[2, 3] + aA[4, 4] * ax_pred[2, 4] + aA[4, 5] * ax_pred[2, 5] + aA[4, 6] * ax_pred[2, 6] + aA[4, 7] * ax_pred[2, 7] + aA[4, 8] * ax_pred[2, 8] +
                       aB[4, 1] * au_pred[2, 1] + aB[4, 2] * au_pred[2, 2] + aB[4, 3] * au_pred[2, 3] + aB[4, 4] * au_pred[2, 4];
ax_pred[3, 5] := aA[5, 1] * ax_pred[2, 1] + aA[5, 2] * ax_pred[2, 2] + aA[5, 3] * ax_pred[2, 3] + aA[5, 4] * ax_pred[2, 4] + aA[5, 5] * ax_pred[2, 5] + aA[5, 6] * ax_pred[2, 6] + aA[5, 7] * ax_pred[2, 7] + aA[5, 8] * ax_pred[2, 8] +
                       aB[5, 1] * au_pred[2, 1] + aB[5, 2] * au_pred[2, 2] + aB[5, 3] * au_pred[2, 3] + aB[5, 4] * au_pred[2, 4];
ax_pred[3, 6] := aA[6, 1] * ax_pred[2, 1] + aA[6, 2] * ax_pred[2, 2] + aA[6, 3] * ax_pred[2, 3] + aA[6, 4] * ax_pred[2, 4] + aA[6, 5] * ax_pred[2, 5] + aA[6, 6] * ax_pred[2, 6] + aA[6, 7] * ax_pred[2, 7] + aA[6, 8] * ax_pred[2, 8] +
                       aB[6, 1] * au_pred[2, 1] + aB[6, 2] * au_pred[2, 2] + aB[6, 3] * au_pred[2, 3] + aB[6, 4] * au_pred[2, 4];
ax_pred[3, 7] := aA[7, 1] * ax_pred[2, 1] + aA[7, 2] * ax_pred[2, 2] + aA[7, 3] * ax_pred[2, 3] + aA[7, 4] * ax_pred[2, 4] + aA[7, 5] * ax_pred[2, 5] + aA[7, 6] * ax_pred[2, 6] + aA[7, 7] * ax_pred[2, 7] + aA[7, 8] * ax_pred[2, 8] +
                       aB[7, 1] * au_pred[2, 1] + aB[7, 2] * au_pred[2, 2] + aB[7, 3] * au_pred[2, 3] + aB[7, 4] * au_pred[2, 4];
ax_pred[3, 8] := aA[8, 1] * ax_pred[2, 1] + aA[8, 2] * ax_pred[2, 2] + aA[8, 3] * ax_pred[2, 3] + aA[8, 4] * ax_pred[2, 4] + aA[8, 5] * ax_pred[2, 5] + aA[8, 6] * ax_pred[2, 6] + aA[8, 7] * ax_pred[2, 7] + aA[8, 8] * ax_pred[2, 8] +
                       aB[8, 1] * au_pred[2, 1] + aB[8, 2] * au_pred[2, 2] + aB[8, 3] * au_pred[2, 3] + aB[8, 4] * au_pred[2, 4];
(* --- Horizon Forward Step k = 3 -> 4 --- *)
ax_pred[4, 1] := aA[1, 1] * ax_pred[3, 1] + aA[1, 2] * ax_pred[3, 2] + aA[1, 3] * ax_pred[3, 3] + aA[1, 4] * ax_pred[3, 4] + aA[1, 5] * ax_pred[3, 5] + aA[1, 6] * ax_pred[3, 6] + aA[1, 7] * ax_pred[3, 7] + aA[1, 8] * ax_pred[3, 8] +
                       aB[1, 1] * au_pred[3, 1] + aB[1, 2] * au_pred[3, 2] + aB[1, 3] * au_pred[3, 3] + aB[1, 4] * au_pred[3, 4];
ax_pred[4, 2] := aA[2, 1] * ax_pred[3, 1] + aA[2, 2] * ax_pred[3, 2] + aA[2, 3] * ax_pred[3, 3] + aA[2, 4] * ax_pred[3, 4] + aA[2, 5] * ax_pred[3, 5] + aA[2, 6] * ax_pred[3, 6] + aA[2, 7] * ax_pred[3, 7] + aA[2, 8] * ax_pred[3, 8] +
                       aB[2, 1] * au_pred[3, 1] + aB[2, 2] * au_pred[3, 2] + aB[2, 3] * au_pred[3, 3] + aB[2, 4] * au_pred[3, 4];
ax_pred[4, 3] := aA[3, 1] * ax_pred[3, 1] + aA[3, 2] * ax_pred[3, 2] + aA[3, 3] * ax_pred[3, 3] + aA[3, 4] * ax_pred[3, 4] + aA[3, 5] * ax_pred[3, 5] + aA[3, 6] * ax_pred[3, 6] + aA[3, 7] * ax_pred[3, 7] + aA[3, 8] * ax_pred[3, 8] +
                       aB[3, 1] * au_pred[3, 1] + aB[3, 2] * au_pred[3, 2] + aB[3, 3] * au_pred[3, 3] + aB[3, 4] * au_pred[3, 4];
ax_pred[4, 4] := aA[4, 1] * ax_pred[3, 1] + aA[4, 2] * ax_pred[3, 2] + aA[4, 3] * ax_pred[3, 3] + aA[4, 4] * ax_pred[3, 4] + aA[4, 5] * ax_pred[3, 5] + aA[4, 6] * ax_pred[3, 6] + aA[4, 7] * ax_pred[3, 7] + aA[4, 8] * ax_pred[3, 8] +
                       aB[4, 1] * au_pred[3, 1] + aB[4, 2] * au_pred[3, 2] + aB[4, 3] * au_pred[3, 3] + aB[4, 4] * au_pred[3, 4];
ax_pred[4, 5] := aA[5, 1] * ax_pred[3, 1] + aA[5, 2] * ax_pred[3, 2] + aA[5, 3] * ax_pred[3, 3] + aA[5, 4] * ax_pred[3, 4] + aA[5, 5] * ax_pred[3, 5] + aA[5, 6] * ax_pred[3, 6] + aA[5, 7] * ax_pred[3, 7] + aA[5, 8] * ax_pred[3, 8] +
                       aB[5, 1] * au_pred[3, 1] + aB[5, 2] * au_pred[3, 2] + aB[5, 3] * au_pred[3, 3] + aB[5, 4] * au_pred[3, 4];
ax_pred[4, 6] := aA[6, 1] * ax_pred[3, 1] + aA[6, 2] * ax_pred[3, 2] + aA[6, 3] * ax_pred[3, 3] + aA[6, 4] * ax_pred[3, 4] + aA[6, 5] * ax_pred[3, 5] + aA[6, 6] * ax_pred[3, 6] + aA[6, 7] * ax_pred[3, 7] + aA[6, 8] * ax_pred[3, 8] +
                       aB[6, 1] * au_pred[3, 1] + aB[6, 2] * au_pred[3, 2] + aB[6, 3] * au_pred[3, 3] + aB[6, 4] * au_pred[3, 4];
ax_pred[4, 7] := aA[7, 1] * ax_pred[3, 1] + aA[7, 2] * ax_pred[3, 2] + aA[7, 3] * ax_pred[3, 3] + aA[7, 4] * ax_pred[3, 4] + aA[7, 5] * ax_pred[3, 5] + aA[7, 6] * ax_pred[3, 6] + aA[7, 7] * ax_pred[3, 7] + aA[7, 8] * ax_pred[3, 8] +
                       aB[7, 1] * au_pred[3, 1] + aB[7, 2] * au_pred[3, 2] + aB[7, 3] * au_pred[3, 3] + aB[7, 4] * au_pred[3, 4];
ax_pred[4, 8] := aA[8, 1] * ax_pred[3, 1] + aA[8, 2] * ax_pred[3, 2] + aA[8, 3] * ax_pred[3, 3] + aA[8, 4] * ax_pred[3, 4] + aA[8, 5] * ax_pred[3, 5] + aA[8, 6] * ax_pred[3, 6] + aA[8, 7] * ax_pred[3, 7] + aA[8, 8] * ax_pred[3, 8] +
                       aB[8, 1] * au_pred[3, 1] + aB[8, 2] * au_pred[3, 2] + aB[8, 3] * au_pred[3, 3] + aB[8, 4] * au_pred[3, 4];
(* --- Horizon Forward Step k = 4 -> 5 --- *)
ax_pred[5, 1] := aA[1, 1] * ax_pred[4, 1] + aA[1, 2] * ax_pred[4, 2] + aA[1, 3] * ax_pred[4, 3] + aA[1, 4] * ax_pred[4, 4] + aA[1, 5] * ax_pred[4, 5] + aA[1, 6] * ax_pred[4, 6] + aA[1, 7] * ax_pred[4, 7] + aA[1, 8] * ax_pred[4, 8] +
                       aB[1, 1] * au_pred[4, 1] + aB[1, 2] * au_pred[4, 2] + aB[1, 3] * au_pred[4, 3] + aB[1, 4] * au_pred[4, 4];
ax_pred[5, 2] := aA[2, 1] * ax_pred[4, 1] + aA[2, 2] * ax_pred[4, 2] + aA[2, 3] * ax_pred[4, 3] + aA[2, 4] * ax_pred[4, 4] + aA[2, 5] * ax_pred[4, 5] + aA[2, 6] * ax_pred[4, 6] + aA[2, 7] * ax_pred[4, 7] + aA[2, 8] * ax_pred[4, 8] +
                       aB[2, 1] * au_pred[4, 1] + aB[2, 2] * au_pred[4, 2] + aB[2, 3] * au_pred[4, 3] + aB[2, 4] * au_pred[4, 4];
ax_pred[5, 3] := aA[3, 1] * ax_pred[4, 1] + aA[3, 2] * ax_pred[4, 2] + aA[3, 3] * ax_pred[4, 3] + aA[3, 4] * ax_pred[4, 4] + aA[3, 5] * ax_pred[4, 5] + aA[3, 6] * ax_pred[4, 6] + aA[3, 7] * ax_pred[4, 7] + aA[3, 8] * ax_pred[4, 8] +
                       aB[3, 1] * au_pred[4, 1] + aB[3, 2] * au_pred[4, 2] + aB[3, 3] * au_pred[4, 3] + aB[3, 4] * au_pred[4, 4];
ax_pred[5, 4] := aA[4, 1] * ax_pred[4, 1] + aA[4, 2] * ax_pred[4, 2] + aA[4, 3] * ax_pred[4, 3] + aA[4, 4] * ax_pred[4, 4] + aA[4, 5] * ax_pred[4, 5] + aA[4, 6] * ax_pred[4, 6] + aA[4, 7] * ax_pred[4, 7] + aA[4, 8] * ax_pred[4, 8] +
                       aB[4, 1] * au_pred[4, 1] + aB[4, 2] * au_pred[4, 2] + aB[4, 3] * au_pred[4, 3] + aB[4, 4] * au_pred[4, 4];
ax_pred[5, 5] := aA[5, 1] * ax_pred[4, 1] + aA[5, 2] * ax_pred[4, 2] + aA[5, 3] * ax_pred[4, 3] + aA[5, 4] * ax_pred[4, 4] + aA[5, 5] * ax_pred[4, 5] + aA[5, 6] * ax_pred[4, 6] + aA[5, 7] * ax_pred[4, 7] + aA[5, 8] * ax_pred[4, 8] +
                       aB[5, 1] * au_pred[4, 1] + aB[5, 2] * au_pred[4, 2] + aB[5, 3] * au_pred[4, 3] + aB[5, 4] * au_pred[4, 4];
ax_pred[5, 6] := aA[6, 1] * ax_pred[4, 1] + aA[6, 2] * ax_pred[4, 2] + aA[6, 3] * ax_pred[4, 3] + aA[6, 4] * ax_pred[4, 4] + aA[6, 5] * ax_pred[4, 5] + aA[6, 6] * ax_pred[4, 6] + aA[6, 7] * ax_pred[4, 7] + aA[6, 8] * ax_pred[4, 8] +
                       aB[6, 1] * au_pred[4, 1] + aB[6, 2] * au_pred[4, 2] + aB[6, 3] * au_pred[4, 3] + aB[6, 4] * au_pred[4, 4];
ax_pred[5, 7] := aA[7, 1] * ax_pred[4, 1] + aA[7, 2] * ax_pred[4, 2] + aA[7, 3] * ax_pred[4, 3] + aA[7, 4] * ax_pred[4, 4] + aA[7, 5] * ax_pred[4, 5] + aA[7, 6] * ax_pred[4, 6] + aA[7, 7] * ax_pred[4, 7] + aA[7, 8] * ax_pred[4, 8] +
                       aB[7, 1] * au_pred[4, 1] + aB[7, 2] * au_pred[4, 2] + aB[7, 3] * au_pred[4, 3] + aB[7, 4] * au_pred[4, 4];
ax_pred[5, 8] := aA[8, 1] * ax_pred[4, 1] + aA[8, 2] * ax_pred[4, 2] + aA[8, 3] * ax_pred[4, 3] + aA[8, 4] * ax_pred[4, 4] + aA[8, 5] * ax_pred[4, 5] + aA[8, 6] * ax_pred[4, 6] + aA[8, 7] * ax_pred[4, 7] + aA[8, 8] * ax_pred[4, 8] +
                       aB[8, 1] * au_pred[4, 1] + aB[8, 2] * au_pred[4, 2] + aB[8, 3] * au_pred[4, 3] + aB[8, 4] * au_pred[4, 4];
(* --- Horizon Forward Step k = 5 -> 6 --- *)
ax_pred[6, 1] := aA[1, 1] * ax_pred[5, 1] + aA[1, 2] * ax_pred[5, 2] + aA[1, 3] * ax_pred[5, 3] + aA[1, 4] * ax_pred[5, 4] + aA[1, 5] * ax_pred[5, 5] + aA[1, 6] * ax_pred[5, 6] + aA[1, 7] * ax_pred[5, 7] + aA[1, 8] * ax_pred[5, 8] +
                       aB[1, 1] * au_pred[5, 1] + aB[1, 2] * au_pred[5, 2] + aB[1, 3] * au_pred[5, 3] + aB[1, 4] * au_pred[5, 4];
ax_pred[6, 2] := aA[2, 1] * ax_pred[5, 1] + aA[2, 2] * ax_pred[5, 2] + aA[2, 3] * ax_pred[5, 3] + aA[2, 4] * ax_pred[5, 4] + aA[2, 5] * ax_pred[5, 5] + aA[2, 6] * ax_pred[5, 6] + aA[2, 7] * ax_pred[5, 7] + aA[2, 8] * ax_pred[5, 8] +
                       aB[2, 1] * au_pred[5, 1] + aB[2, 2] * au_pred[5, 2] + aB[2, 3] * au_pred[5, 3] + aB[2, 4] * au_pred[5, 4];
ax_pred[6, 3] := aA[3, 1] * ax_pred[5, 1] + aA[3, 2] * ax_pred[5, 2] + aA[3, 3] * ax_pred[5, 3] + aA[3, 4] * ax_pred[5, 4] + aA[3, 5] * ax_pred[5, 5] + aA[3, 6] * ax_pred[5, 6] + aA[3, 7] * ax_pred[5, 7] + aA[3, 8] * ax_pred[5, 8] +
                       aB[3, 1] * au_pred[5, 1] + aB[3, 2] * au_pred[5, 2] + aB[3, 3] * au_pred[5, 3] + aB[3, 4] * au_pred[5, 4];
ax_pred[6, 4] := aA[4, 1] * ax_pred[5, 1] + aA[4, 2] * ax_pred[5, 2] + aA[4, 3] * ax_pred[5, 3] + aA[4, 4] * ax_pred[5, 4] + aA[4, 5] * ax_pred[5, 5] + aA[4, 6] * ax_pred[5, 6] + aA[4, 7] * ax_pred[5, 7] + aA[4, 8] * ax_pred[5, 8] +
                       aB[4, 1] * au_pred[5, 1] + aB[4, 2] * au_pred[5, 2] + aB[4, 3] * au_pred[5, 3] + aB[4, 4] * au_pred[5, 4];
ax_pred[6, 5] := aA[5, 1] * ax_pred[5, 1] + aA[5, 2] * ax_pred[5, 2] + aA[5, 3] * ax_pred[5, 3] + aA[5, 4] * ax_pred[5, 4] + aA[5, 5] * ax_pred[5, 5] + aA[5, 6] * ax_pred[5, 6] + aA[5, 7] * ax_pred[5, 7] + aA[5, 8] * ax_pred[5, 8] +
                       aB[5, 1] * au_pred[5, 1] + aB[5, 2] * au_pred[5, 2] + aB[5, 3] * au_pred[5, 3] + aB[5, 4] * au_pred[5, 4];
ax_pred[6, 6] := aA[6, 1] * ax_pred[5, 1] + aA[6, 2] * ax_pred[5, 2] + aA[6, 3] * ax_pred[5, 3] + aA[6, 4] * ax_pred[5, 4] + aA[6, 5] * ax_pred[5, 5] + aA[6, 6] * ax_pred[5, 6] + aA[6, 7] * ax_pred[5, 7] + aA[6, 8] * ax_pred[5, 8] +
                       aB[6, 1] * au_pred[5, 1] + aB[6, 2] * au_pred[5, 2] + aB[6, 3] * au_pred[5, 3] + aB[6, 4] * au_pred[5, 4];
ax_pred[6, 7] := aA[7, 1] * ax_pred[5, 1] + aA[7, 2] * ax_pred[5, 2] + aA[7, 3] * ax_pred[5, 3] + aA[7, 4] * ax_pred[5, 4] + aA[7, 5] * ax_pred[5, 5] + aA[7, 6] * ax_pred[5, 6] + aA[7, 7] * ax_pred[5, 7] + aA[7, 8] * ax_pred[5, 8] +
                       aB[7, 1] * au_pred[5, 1] + aB[7, 2] * au_pred[5, 2] + aB[7, 3] * au_pred[5, 3] + aB[7, 4] * au_pred[5, 4];
ax_pred[6, 8] := aA[8, 1] * ax_pred[5, 1] + aA[8, 2] * ax_pred[5, 2] + aA[8, 3] * ax_pred[5, 3] + aA[8, 4] * ax_pred[5, 4] + aA[8, 5] * ax_pred[5, 5] + aA[8, 6] * ax_pred[5, 6] + aA[8, 7] * ax_pred[5, 7] + aA[8, 8] * ax_pred[5, 8] +
                       aB[8, 1] * au_pred[5, 1] + aB[8, 2] * au_pred[5, 2] + aB[8, 3] * au_pred[5, 3] + aB[8, 4] * au_pred[5, 4];
(* --- Horizon Forward Step k = 6 -> 7 --- *)
ax_pred[7, 1] := aA[1, 1] * ax_pred[6, 1] + aA[1, 2] * ax_pred[6, 2] + aA[1, 3] * ax_pred[6, 3] + aA[1, 4] * ax_pred[6, 4] + aA[1, 5] * ax_pred[6, 5] + aA[1, 6] * ax_pred[6, 6] + aA[1, 7] * ax_pred[6, 7] + aA[1, 8] * ax_pred[6, 8] +
                       aB[1, 1] * au_pred[6, 1] + aB[1, 2] * au_pred[6, 2] + aB[1, 3] * au_pred[6, 3] + aB[1, 4] * au_pred[6, 4];
ax_pred[7, 2] := aA[2, 1] * ax_pred[6, 1] + aA[2, 2] * ax_pred[6, 2] + aA[2, 3] * ax_pred[6, 3] + aA[2, 4] * ax_pred[6, 4] + aA[2, 5] * ax_pred[6, 5] + aA[2, 6] * ax_pred[6, 6] + aA[2, 7] * ax_pred[6, 7] + aA[2, 8] * ax_pred[6, 8] +
                       aB[2, 1] * au_pred[6, 1] + aB[2, 2] * au_pred[6, 2] + aB[2, 3] * au_pred[6, 3] + aB[2, 4] * au_pred[6, 4];
ax_pred[7, 3] := aA[3, 1] * ax_pred[6, 1] + aA[3, 2] * ax_pred[6, 2] + aA[3, 3] * ax_pred[6, 3] + aA[3, 4] * ax_pred[6, 4] + aA[3, 5] * ax_pred[6, 5] + aA[3, 6] * ax_pred[6, 6] + aA[3, 7] * ax_pred[6, 7] + aA[3, 8] * ax_pred[6, 8] +
                       aB[3, 1] * au_pred[6, 1] + aB[3, 2] * au_pred[6, 2] + aB[3, 3] * au_pred[6, 3] + aB[3, 4] * au_pred[6, 4];
ax_pred[7, 4] := aA[4, 1] * ax_pred[6, 1] + aA[4, 2] * ax_pred[6, 2] + aA[4, 3] * ax_pred[6, 3] + aA[4, 4] * ax_pred[6, 4] + aA[4, 5] * ax_pred[6, 5] + aA[4, 6] * ax_pred[6, 6] + aA[4, 7] * ax_pred[6, 7] + aA[4, 8] * ax_pred[6, 8] +
                       aB[4, 1] * au_pred[6, 1] + aB[4, 2] * au_pred[6, 2] + aB[4, 3] * au_pred[6, 3] + aB[4, 4] * au_pred[6, 4];
ax_pred[7, 5] := aA[5, 1] * ax_pred[6, 1] + aA[5, 2] * ax_pred[6, 2] + aA[5, 3] * ax_pred[6, 3] + aA[5, 4] * ax_pred[6, 4] + aA[5, 5] * ax_pred[6, 5] + aA[5, 6] * ax_pred[6, 6] + aA[5, 7] * ax_pred[6, 7] + aA[5, 8] * ax_pred[6, 8] +
                       aB[5, 1] * au_pred[6, 1] + aB[5, 2] * au_pred[6, 2] + aB[5, 3] * au_pred[6, 3] + aB[5, 4] * au_pred[6, 4];
ax_pred[7, 6] := aA[6, 1] * ax_pred[6, 1] + aA[6, 2] * ax_pred[6, 2] + aA[6, 3] * ax_pred[6, 3] + aA[6, 4] * ax_pred[6, 4] + aA[6, 5] * ax_pred[6, 5] + aA[6, 6] * ax_pred[6, 6] + aA[6, 7] * ax_pred[6, 7] + aA[6, 8] * ax_pred[6, 8] +
                       aB[6, 1] * au_pred[6, 1] + aB[6, 2] * au_pred[6, 2] + aB[6, 3] * au_pred[6, 3] + aB[6, 4] * au_pred[6, 4];
ax_pred[7, 7] := aA[7, 1] * ax_pred[6, 1] + aA[7, 2] * ax_pred[6, 2] + aA[7, 3] * ax_pred[6, 3] + aA[7, 4] * ax_pred[6, 4] + aA[7, 5] * ax_pred[6, 5] + aA[7, 6] * ax_pred[6, 6] + aA[7, 7] * ax_pred[6, 7] + aA[7, 8] * ax_pred[6, 8] +
                       aB[7, 1] * au_pred[6, 1] + aB[7, 2] * au_pred[6, 2] + aB[7, 3] * au_pred[6, 3] + aB[7, 4] * au_pred[6, 4];
ax_pred[7, 8] := aA[8, 1] * ax_pred[6, 1] + aA[8, 2] * ax_pred[6, 2] + aA[8, 3] * ax_pred[6, 3] + aA[8, 4] * ax_pred[6, 4] + aA[8, 5] * ax_pred[6, 5] + aA[8, 6] * ax_pred[6, 6] + aA[8, 7] * ax_pred[6, 7] + aA[8, 8] * ax_pred[6, 8] +
                       aB[8, 1] * au_pred[6, 1] + aB[8, 2] * au_pred[6, 2] + aB[8, 3] * au_pred[6, 3] + aB[8, 4] * au_pred[6, 4];
(* --- Horizon Forward Step k = 7 -> 8 --- *)
ax_pred[8, 1] := aA[1, 1] * ax_pred[7, 1] + aA[1, 2] * ax_pred[7, 2] + aA[1, 3] * ax_pred[7, 3] + aA[1, 4] * ax_pred[7, 4] + aA[1, 5] * ax_pred[7, 5] + aA[1, 6] * ax_pred[7, 6] + aA[1, 7] * ax_pred[7, 7] + aA[1, 8] * ax_pred[7, 8] +
                       aB[1, 1] * au_pred[7, 1] + aB[1, 2] * au_pred[7, 2] + aB[1, 3] * au_pred[7, 3] + aB[1, 4] * au_pred[7, 4];
ax_pred[8, 2] := aA[2, 1] * ax_pred[7, 1] + aA[2, 2] * ax_pred[7, 2] + aA[2, 3] * ax_pred[7, 3] + aA[2, 4] * ax_pred[7, 4] + aA[2, 5] * ax_pred[7, 5] + aA[2, 6] * ax_pred[7, 6] + aA[2, 7] * ax_pred[7, 7] + aA[2, 8] * ax_pred[7, 8] +
                       aB[2, 1] * au_pred[7, 1] + aB[2, 2] * au_pred[7, 2] + aB[2, 3] * au_pred[7, 3] + aB[2, 4] * au_pred[7, 4];
ax_pred[8, 3] := aA[3, 1] * ax_pred[7, 1] + aA[3, 2] * ax_pred[7, 2] + aA[3, 3] * ax_pred[7, 3] + aA[3, 4] * ax_pred[7, 4] + aA[3, 5] * ax_pred[7, 5] + aA[3, 6] * ax_pred[7, 6] + aA[3, 7] * ax_pred[7, 7] + aA[3, 8] * ax_pred[7, 8] +
                       aB[3, 1] * au_pred[7, 1] + aB[3, 2] * au_pred[7, 2] + aB[3, 3] * au_pred[7, 3] + aB[3, 4] * au_pred[7, 4];
ax_pred[8, 4] := aA[4, 1] * ax_pred[7, 1] + aA[4, 2] * ax_pred[7, 2] + aA[4, 3] * ax_pred[7, 3] + aA[4, 4] * ax_pred[7, 4] + aA[4, 5] * ax_pred[7, 5] + aA[4, 6] * ax_pred[7, 6] + aA[4, 7] * ax_pred[7, 7] + aA[4, 8] * ax_pred[7, 8] +
                       aB[4, 1] * au_pred[7, 1] + aB[4, 2] * au_pred[7, 2] + aB[4, 3] * au_pred[7, 3] + aB[4, 4] * au_pred[7, 4];
ax_pred[8, 5] := aA[5, 1] * ax_pred[7, 1] + aA[5, 2] * ax_pred[7, 2] + aA[5, 3] * ax_pred[7, 3] + aA[5, 4] * ax_pred[7, 4] + aA[5, 5] * ax_pred[7, 5] + aA[5, 6] * ax_pred[7, 6] + aA[5, 7] * ax_pred[7, 7] + aA[5, 8] * ax_pred[7, 8] +
                       aB[5, 1] * au_pred[7, 1] + aB[5, 2] * au_pred[7, 2] + aB[5, 3] * au_pred[7, 3] + aB[5, 4] * au_pred[7, 4];
ax_pred[8, 6] := aA[6, 1] * ax_pred[7, 1] + aA[6, 2] * ax_pred[7, 2] + aA[6, 3] * ax_pred[7, 3] + aA[6, 4] * ax_pred[7, 4] + aA[6, 5] * ax_pred[7, 5] + aA[6, 6] * ax_pred[7, 6] + aA[6, 7] * ax_pred[7, 7] + aA[6, 8] * ax_pred[7, 8] +
                       aB[6, 1] * au_pred[7, 1] + aB[6, 2] * au_pred[7, 2] + aB[6, 3] * au_pred[7, 3] + aB[6, 4] * au_pred[7, 4];
ax_pred[8, 7] := aA[7, 1] * ax_pred[7, 1] + aA[7, 2] * ax_pred[7, 2] + aA[7, 3] * ax_pred[7, 3] + aA[7, 4] * ax_pred[7, 4] + aA[7, 5] * ax_pred[7, 5] + aA[7, 6] * ax_pred[7, 6] + aA[7, 7] * ax_pred[7, 7] + aA[7, 8] * ax_pred[7, 8] +
                       aB[7, 1] * au_pred[7, 1] + aB[7, 2] * au_pred[7, 2] + aB[7, 3] * au_pred[7, 3] + aB[7, 4] * au_pred[7, 4];
ax_pred[8, 8] := aA[8, 1] * ax_pred[7, 1] + aA[8, 2] * ax_pred[7, 2] + aA[8, 3] * ax_pred[7, 3] + aA[8, 4] * ax_pred[7, 4] + aA[8, 5] * ax_pred[7, 5] + aA[8, 6] * ax_pred[7, 6] + aA[8, 7] * ax_pred[7, 7] + aA[8, 8] * ax_pred[7, 8] +
                       aB[8, 1] * au_pred[7, 1] + aB[8, 2] * au_pred[7, 2] + aB[8, 3] * au_pred[7, 3] + aB[8, 4] * au_pred[7, 4];

(* Step 2: Accumulate Quadratic Cost J *)
rCost_Total := 0.0;
(* Stage cost at k = 0 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[0, 1] - ax_ref[1]) * (ax_pred[0, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[0, 2] - ax_ref[2]) * (ax_pred[0, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[0, 3] - ax_ref[3]) * (ax_pred[0, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[0, 4] - ax_ref[4]) * (ax_pred[0, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[0, 5] - ax_ref[5]) * (ax_pred[0, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[0, 6] - ax_ref[6]) * (ax_pred[0, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[0, 7] - ax_ref[7]) * (ax_pred[0, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[0, 8] - ax_ref[8]) * (ax_pred[0, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[0, 1] * au_pred[0, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[0, 2] * au_pred[0, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[0, 3] * au_pred[0, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[0, 4] * au_pred[0, 4];
(* Stage cost at k = 1 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[1, 1] - ax_ref[1]) * (ax_pred[1, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[1, 2] - ax_ref[2]) * (ax_pred[1, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[1, 3] - ax_ref[3]) * (ax_pred[1, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[1, 4] - ax_ref[4]) * (ax_pred[1, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[1, 5] - ax_ref[5]) * (ax_pred[1, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[1, 6] - ax_ref[6]) * (ax_pred[1, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[1, 7] - ax_ref[7]) * (ax_pred[1, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[1, 8] - ax_ref[8]) * (ax_pred[1, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[1, 1] * au_pred[1, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[1, 2] * au_pred[1, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[1, 3] * au_pred[1, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[1, 4] * au_pred[1, 4];
(* Stage cost at k = 2 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[2, 1] - ax_ref[1]) * (ax_pred[2, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[2, 2] - ax_ref[2]) * (ax_pred[2, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[2, 3] - ax_ref[3]) * (ax_pred[2, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[2, 4] - ax_ref[4]) * (ax_pred[2, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[2, 5] - ax_ref[5]) * (ax_pred[2, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[2, 6] - ax_ref[6]) * (ax_pred[2, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[2, 7] - ax_ref[7]) * (ax_pred[2, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[2, 8] - ax_ref[8]) * (ax_pred[2, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[2, 1] * au_pred[2, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[2, 2] * au_pred[2, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[2, 3] * au_pred[2, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[2, 4] * au_pred[2, 4];
(* Stage cost at k = 3 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[3, 1] - ax_ref[1]) * (ax_pred[3, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[3, 2] - ax_ref[2]) * (ax_pred[3, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[3, 3] - ax_ref[3]) * (ax_pred[3, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[3, 4] - ax_ref[4]) * (ax_pred[3, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[3, 5] - ax_ref[5]) * (ax_pred[3, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[3, 6] - ax_ref[6]) * (ax_pred[3, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[3, 7] - ax_ref[7]) * (ax_pred[3, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[3, 8] - ax_ref[8]) * (ax_pred[3, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[3, 1] * au_pred[3, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[3, 2] * au_pred[3, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[3, 3] * au_pred[3, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[3, 4] * au_pred[3, 4];
(* Stage cost at k = 4 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[4, 1] - ax_ref[1]) * (ax_pred[4, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[4, 2] - ax_ref[2]) * (ax_pred[4, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[4, 3] - ax_ref[3]) * (ax_pred[4, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[4, 4] - ax_ref[4]) * (ax_pred[4, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[4, 5] - ax_ref[5]) * (ax_pred[4, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[4, 6] - ax_ref[6]) * (ax_pred[4, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[4, 7] - ax_ref[7]) * (ax_pred[4, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[4, 8] - ax_ref[8]) * (ax_pred[4, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[4, 1] * au_pred[4, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[4, 2] * au_pred[4, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[4, 3] * au_pred[4, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[4, 4] * au_pred[4, 4];
(* Stage cost at k = 5 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[5, 1] - ax_ref[1]) * (ax_pred[5, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[5, 2] - ax_ref[2]) * (ax_pred[5, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[5, 3] - ax_ref[3]) * (ax_pred[5, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[5, 4] - ax_ref[4]) * (ax_pred[5, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[5, 5] - ax_ref[5]) * (ax_pred[5, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[5, 6] - ax_ref[6]) * (ax_pred[5, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[5, 7] - ax_ref[7]) * (ax_pred[5, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[5, 8] - ax_ref[8]) * (ax_pred[5, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[5, 1] * au_pred[5, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[5, 2] * au_pred[5, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[5, 3] * au_pred[5, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[5, 4] * au_pred[5, 4];
(* Stage cost at k = 6 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[6, 1] - ax_ref[1]) * (ax_pred[6, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[6, 2] - ax_ref[2]) * (ax_pred[6, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[6, 3] - ax_ref[3]) * (ax_pred[6, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[6, 4] - ax_ref[4]) * (ax_pred[6, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[6, 5] - ax_ref[5]) * (ax_pred[6, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[6, 6] - ax_ref[6]) * (ax_pred[6, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[6, 7] - ax_ref[7]) * (ax_pred[6, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[6, 8] - ax_ref[8]) * (ax_pred[6, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[6, 1] * au_pred[6, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[6, 2] * au_pred[6, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[6, 3] * au_pred[6, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[6, 4] * au_pred[6, 4];
(* Stage cost at k = 7 *)
rCost_Total := rCost_Total + aQ_diag[1] * (ax_pred[7, 1] - ax_ref[1]) * (ax_pred[7, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aQ_diag[2] * (ax_pred[7, 2] - ax_ref[2]) * (ax_pred[7, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aQ_diag[3] * (ax_pred[7, 3] - ax_ref[3]) * (ax_pred[7, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aQ_diag[4] * (ax_pred[7, 4] - ax_ref[4]) * (ax_pred[7, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aQ_diag[5] * (ax_pred[7, 5] - ax_ref[5]) * (ax_pred[7, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aQ_diag[6] * (ax_pred[7, 6] - ax_ref[6]) * (ax_pred[7, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aQ_diag[7] * (ax_pred[7, 7] - ax_ref[7]) * (ax_pred[7, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aQ_diag[8] * (ax_pred[7, 8] - ax_ref[8]) * (ax_pred[7, 8] - ax_ref[8]);
rCost_Total := rCost_Total + aR_diag[1] * au_pred[7, 1] * au_pred[7, 1];
rCost_Total := rCost_Total + aR_diag[2] * au_pred[7, 2] * au_pred[7, 2];
rCost_Total := rCost_Total + aR_diag[3] * au_pred[7, 3] * au_pred[7, 3];
rCost_Total := rCost_Total + aR_diag[4] * au_pred[7, 4] * au_pred[7, 4];
(* Terminal cost at k = 8 *)
rCost_Total := rCost_Total + aP_diag[1] * (ax_pred[8, 1] - ax_ref[1]) * (ax_pred[8, 1] - ax_ref[1]);
rCost_Total := rCost_Total + aP_diag[2] * (ax_pred[8, 2] - ax_ref[2]) * (ax_pred[8, 2] - ax_ref[2]);
rCost_Total := rCost_Total + aP_diag[3] * (ax_pred[8, 3] - ax_ref[3]) * (ax_pred[8, 3] - ax_ref[3]);
rCost_Total := rCost_Total + aP_diag[4] * (ax_pred[8, 4] - ax_ref[4]) * (ax_pred[8, 4] - ax_ref[4]);
rCost_Total := rCost_Total + aP_diag[5] * (ax_pred[8, 5] - ax_ref[5]) * (ax_pred[8, 5] - ax_ref[5]);
rCost_Total := rCost_Total + aP_diag[6] * (ax_pred[8, 6] - ax_ref[6]) * (ax_pred[8, 6] - ax_ref[6]);
rCost_Total := rCost_Total + aP_diag[7] * (ax_pred[8, 7] - ax_ref[7]) * (ax_pred[8, 7] - ax_ref[7]);
rCost_Total := rCost_Total + aP_diag[8] * (ax_pred[8, 8] - ax_ref[8]) * (ax_pred[8, 8] - ax_ref[8]);

(* Step 3: Backward Adjoint Costate Recursion (lambda_k = A^T * lambda_{k+1} + 2*Q*(x_k - x_ref)) *)
(* Terminal Costate at k = 8 *)
aCostate_lambda[8, 1] := 2.0 * aP_diag[1] * (ax_pred[8, 1] - ax_ref[1]);
aCostate_lambda[8, 2] := 2.0 * aP_diag[2] * (ax_pred[8, 2] - ax_ref[2]);
aCostate_lambda[8, 3] := 2.0 * aP_diag[3] * (ax_pred[8, 3] - ax_ref[3]);
aCostate_lambda[8, 4] := 2.0 * aP_diag[4] * (ax_pred[8, 4] - ax_ref[4]);
aCostate_lambda[8, 5] := 2.0 * aP_diag[5] * (ax_pred[8, 5] - ax_ref[5]);
aCostate_lambda[8, 6] := 2.0 * aP_diag[6] * (ax_pred[8, 6] - ax_ref[6]);
aCostate_lambda[8, 7] := 2.0 * aP_diag[7] * (ax_pred[8, 7] - ax_ref[7]);
aCostate_lambda[8, 8] := 2.0 * aP_diag[8] * (ax_pred[8, 8] - ax_ref[8]);

(* --- Backward Adjoint Step k = 7 --- *)
aCostate_lambda[7, 1] := aA[1, 1] * aCostate_lambda[8, 1] + aA[2, 1] * aCostate_lambda[8, 2] + aA[3, 1] * aCostate_lambda[8, 3] + aA[4, 1] * aCostate_lambda[8, 4] + aA[5, 1] * aCostate_lambda[8, 5] + aA[6, 1] * aCostate_lambda[8, 6] + aA[7, 1] * aCostate_lambda[8, 7] + aA[8, 1] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[1] * (ax_pred[7, 1] - ax_ref[1]);
aCostate_lambda[7, 2] := aA[1, 2] * aCostate_lambda[8, 1] + aA[2, 2] * aCostate_lambda[8, 2] + aA[3, 2] * aCostate_lambda[8, 3] + aA[4, 2] * aCostate_lambda[8, 4] + aA[5, 2] * aCostate_lambda[8, 5] + aA[6, 2] * aCostate_lambda[8, 6] + aA[7, 2] * aCostate_lambda[8, 7] + aA[8, 2] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[2] * (ax_pred[7, 2] - ax_ref[2]);
aCostate_lambda[7, 3] := aA[1, 3] * aCostate_lambda[8, 1] + aA[2, 3] * aCostate_lambda[8, 2] + aA[3, 3] * aCostate_lambda[8, 3] + aA[4, 3] * aCostate_lambda[8, 4] + aA[5, 3] * aCostate_lambda[8, 5] + aA[6, 3] * aCostate_lambda[8, 6] + aA[7, 3] * aCostate_lambda[8, 7] + aA[8, 3] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[3] * (ax_pred[7, 3] - ax_ref[3]);
aCostate_lambda[7, 4] := aA[1, 4] * aCostate_lambda[8, 1] + aA[2, 4] * aCostate_lambda[8, 2] + aA[3, 4] * aCostate_lambda[8, 3] + aA[4, 4] * aCostate_lambda[8, 4] + aA[5, 4] * aCostate_lambda[8, 5] + aA[6, 4] * aCostate_lambda[8, 6] + aA[7, 4] * aCostate_lambda[8, 7] + aA[8, 4] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[4] * (ax_pred[7, 4] - ax_ref[4]);
aCostate_lambda[7, 5] := aA[1, 5] * aCostate_lambda[8, 1] + aA[2, 5] * aCostate_lambda[8, 2] + aA[3, 5] * aCostate_lambda[8, 3] + aA[4, 5] * aCostate_lambda[8, 4] + aA[5, 5] * aCostate_lambda[8, 5] + aA[6, 5] * aCostate_lambda[8, 6] + aA[7, 5] * aCostate_lambda[8, 7] + aA[8, 5] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[5] * (ax_pred[7, 5] - ax_ref[5]);
aCostate_lambda[7, 6] := aA[1, 6] * aCostate_lambda[8, 1] + aA[2, 6] * aCostate_lambda[8, 2] + aA[3, 6] * aCostate_lambda[8, 3] + aA[4, 6] * aCostate_lambda[8, 4] + aA[5, 6] * aCostate_lambda[8, 5] + aA[6, 6] * aCostate_lambda[8, 6] + aA[7, 6] * aCostate_lambda[8, 7] + aA[8, 6] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[6] * (ax_pred[7, 6] - ax_ref[6]);
aCostate_lambda[7, 7] := aA[1, 7] * aCostate_lambda[8, 1] + aA[2, 7] * aCostate_lambda[8, 2] + aA[3, 7] * aCostate_lambda[8, 3] + aA[4, 7] * aCostate_lambda[8, 4] + aA[5, 7] * aCostate_lambda[8, 5] + aA[6, 7] * aCostate_lambda[8, 6] + aA[7, 7] * aCostate_lambda[8, 7] + aA[8, 7] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[7] * (ax_pred[7, 7] - ax_ref[7]);
aCostate_lambda[7, 8] := aA[1, 8] * aCostate_lambda[8, 1] + aA[2, 8] * aCostate_lambda[8, 2] + aA[3, 8] * aCostate_lambda[8, 3] + aA[4, 8] * aCostate_lambda[8, 4] + aA[5, 8] * aCostate_lambda[8, 5] + aA[6, 8] * aCostate_lambda[8, 6] + aA[7, 8] * aCostate_lambda[8, 7] + aA[8, 8] * aCostate_lambda[8, 8] + 2.0 * aQ_diag[8] * (ax_pred[7, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 6 --- *)
aCostate_lambda[6, 1] := aA[1, 1] * aCostate_lambda[7, 1] + aA[2, 1] * aCostate_lambda[7, 2] + aA[3, 1] * aCostate_lambda[7, 3] + aA[4, 1] * aCostate_lambda[7, 4] + aA[5, 1] * aCostate_lambda[7, 5] + aA[6, 1] * aCostate_lambda[7, 6] + aA[7, 1] * aCostate_lambda[7, 7] + aA[8, 1] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[1] * (ax_pred[6, 1] - ax_ref[1]);
aCostate_lambda[6, 2] := aA[1, 2] * aCostate_lambda[7, 1] + aA[2, 2] * aCostate_lambda[7, 2] + aA[3, 2] * aCostate_lambda[7, 3] + aA[4, 2] * aCostate_lambda[7, 4] + aA[5, 2] * aCostate_lambda[7, 5] + aA[6, 2] * aCostate_lambda[7, 6] + aA[7, 2] * aCostate_lambda[7, 7] + aA[8, 2] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[2] * (ax_pred[6, 2] - ax_ref[2]);
aCostate_lambda[6, 3] := aA[1, 3] * aCostate_lambda[7, 1] + aA[2, 3] * aCostate_lambda[7, 2] + aA[3, 3] * aCostate_lambda[7, 3] + aA[4, 3] * aCostate_lambda[7, 4] + aA[5, 3] * aCostate_lambda[7, 5] + aA[6, 3] * aCostate_lambda[7, 6] + aA[7, 3] * aCostate_lambda[7, 7] + aA[8, 3] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[3] * (ax_pred[6, 3] - ax_ref[3]);
aCostate_lambda[6, 4] := aA[1, 4] * aCostate_lambda[7, 1] + aA[2, 4] * aCostate_lambda[7, 2] + aA[3, 4] * aCostate_lambda[7, 3] + aA[4, 4] * aCostate_lambda[7, 4] + aA[5, 4] * aCostate_lambda[7, 5] + aA[6, 4] * aCostate_lambda[7, 6] + aA[7, 4] * aCostate_lambda[7, 7] + aA[8, 4] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[4] * (ax_pred[6, 4] - ax_ref[4]);
aCostate_lambda[6, 5] := aA[1, 5] * aCostate_lambda[7, 1] + aA[2, 5] * aCostate_lambda[7, 2] + aA[3, 5] * aCostate_lambda[7, 3] + aA[4, 5] * aCostate_lambda[7, 4] + aA[5, 5] * aCostate_lambda[7, 5] + aA[6, 5] * aCostate_lambda[7, 6] + aA[7, 5] * aCostate_lambda[7, 7] + aA[8, 5] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[5] * (ax_pred[6, 5] - ax_ref[5]);
aCostate_lambda[6, 6] := aA[1, 6] * aCostate_lambda[7, 1] + aA[2, 6] * aCostate_lambda[7, 2] + aA[3, 6] * aCostate_lambda[7, 3] + aA[4, 6] * aCostate_lambda[7, 4] + aA[5, 6] * aCostate_lambda[7, 5] + aA[6, 6] * aCostate_lambda[7, 6] + aA[7, 6] * aCostate_lambda[7, 7] + aA[8, 6] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[6] * (ax_pred[6, 6] - ax_ref[6]);
aCostate_lambda[6, 7] := aA[1, 7] * aCostate_lambda[7, 1] + aA[2, 7] * aCostate_lambda[7, 2] + aA[3, 7] * aCostate_lambda[7, 3] + aA[4, 7] * aCostate_lambda[7, 4] + aA[5, 7] * aCostate_lambda[7, 5] + aA[6, 7] * aCostate_lambda[7, 6] + aA[7, 7] * aCostate_lambda[7, 7] + aA[8, 7] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[7] * (ax_pred[6, 7] - ax_ref[7]);
aCostate_lambda[6, 8] := aA[1, 8] * aCostate_lambda[7, 1] + aA[2, 8] * aCostate_lambda[7, 2] + aA[3, 8] * aCostate_lambda[7, 3] + aA[4, 8] * aCostate_lambda[7, 4] + aA[5, 8] * aCostate_lambda[7, 5] + aA[6, 8] * aCostate_lambda[7, 6] + aA[7, 8] * aCostate_lambda[7, 7] + aA[8, 8] * aCostate_lambda[7, 8] + 2.0 * aQ_diag[8] * (ax_pred[6, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 5 --- *)
aCostate_lambda[5, 1] := aA[1, 1] * aCostate_lambda[6, 1] + aA[2, 1] * aCostate_lambda[6, 2] + aA[3, 1] * aCostate_lambda[6, 3] + aA[4, 1] * aCostate_lambda[6, 4] + aA[5, 1] * aCostate_lambda[6, 5] + aA[6, 1] * aCostate_lambda[6, 6] + aA[7, 1] * aCostate_lambda[6, 7] + aA[8, 1] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[1] * (ax_pred[5, 1] - ax_ref[1]);
aCostate_lambda[5, 2] := aA[1, 2] * aCostate_lambda[6, 1] + aA[2, 2] * aCostate_lambda[6, 2] + aA[3, 2] * aCostate_lambda[6, 3] + aA[4, 2] * aCostate_lambda[6, 4] + aA[5, 2] * aCostate_lambda[6, 5] + aA[6, 2] * aCostate_lambda[6, 6] + aA[7, 2] * aCostate_lambda[6, 7] + aA[8, 2] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[2] * (ax_pred[5, 2] - ax_ref[2]);
aCostate_lambda[5, 3] := aA[1, 3] * aCostate_lambda[6, 1] + aA[2, 3] * aCostate_lambda[6, 2] + aA[3, 3] * aCostate_lambda[6, 3] + aA[4, 3] * aCostate_lambda[6, 4] + aA[5, 3] * aCostate_lambda[6, 5] + aA[6, 3] * aCostate_lambda[6, 6] + aA[7, 3] * aCostate_lambda[6, 7] + aA[8, 3] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[3] * (ax_pred[5, 3] - ax_ref[3]);
aCostate_lambda[5, 4] := aA[1, 4] * aCostate_lambda[6, 1] + aA[2, 4] * aCostate_lambda[6, 2] + aA[3, 4] * aCostate_lambda[6, 3] + aA[4, 4] * aCostate_lambda[6, 4] + aA[5, 4] * aCostate_lambda[6, 5] + aA[6, 4] * aCostate_lambda[6, 6] + aA[7, 4] * aCostate_lambda[6, 7] + aA[8, 4] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[4] * (ax_pred[5, 4] - ax_ref[4]);
aCostate_lambda[5, 5] := aA[1, 5] * aCostate_lambda[6, 1] + aA[2, 5] * aCostate_lambda[6, 2] + aA[3, 5] * aCostate_lambda[6, 3] + aA[4, 5] * aCostate_lambda[6, 4] + aA[5, 5] * aCostate_lambda[6, 5] + aA[6, 5] * aCostate_lambda[6, 6] + aA[7, 5] * aCostate_lambda[6, 7] + aA[8, 5] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[5] * (ax_pred[5, 5] - ax_ref[5]);
aCostate_lambda[5, 6] := aA[1, 6] * aCostate_lambda[6, 1] + aA[2, 6] * aCostate_lambda[6, 2] + aA[3, 6] * aCostate_lambda[6, 3] + aA[4, 6] * aCostate_lambda[6, 4] + aA[5, 6] * aCostate_lambda[6, 5] + aA[6, 6] * aCostate_lambda[6, 6] + aA[7, 6] * aCostate_lambda[6, 7] + aA[8, 6] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[6] * (ax_pred[5, 6] - ax_ref[6]);
aCostate_lambda[5, 7] := aA[1, 7] * aCostate_lambda[6, 1] + aA[2, 7] * aCostate_lambda[6, 2] + aA[3, 7] * aCostate_lambda[6, 3] + aA[4, 7] * aCostate_lambda[6, 4] + aA[5, 7] * aCostate_lambda[6, 5] + aA[6, 7] * aCostate_lambda[6, 6] + aA[7, 7] * aCostate_lambda[6, 7] + aA[8, 7] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[7] * (ax_pred[5, 7] - ax_ref[7]);
aCostate_lambda[5, 8] := aA[1, 8] * aCostate_lambda[6, 1] + aA[2, 8] * aCostate_lambda[6, 2] + aA[3, 8] * aCostate_lambda[6, 3] + aA[4, 8] * aCostate_lambda[6, 4] + aA[5, 8] * aCostate_lambda[6, 5] + aA[6, 8] * aCostate_lambda[6, 6] + aA[7, 8] * aCostate_lambda[6, 7] + aA[8, 8] * aCostate_lambda[6, 8] + 2.0 * aQ_diag[8] * (ax_pred[5, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 4 --- *)
aCostate_lambda[4, 1] := aA[1, 1] * aCostate_lambda[5, 1] + aA[2, 1] * aCostate_lambda[5, 2] + aA[3, 1] * aCostate_lambda[5, 3] + aA[4, 1] * aCostate_lambda[5, 4] + aA[5, 1] * aCostate_lambda[5, 5] + aA[6, 1] * aCostate_lambda[5, 6] + aA[7, 1] * aCostate_lambda[5, 7] + aA[8, 1] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[1] * (ax_pred[4, 1] - ax_ref[1]);
aCostate_lambda[4, 2] := aA[1, 2] * aCostate_lambda[5, 1] + aA[2, 2] * aCostate_lambda[5, 2] + aA[3, 2] * aCostate_lambda[5, 3] + aA[4, 2] * aCostate_lambda[5, 4] + aA[5, 2] * aCostate_lambda[5, 5] + aA[6, 2] * aCostate_lambda[5, 6] + aA[7, 2] * aCostate_lambda[5, 7] + aA[8, 2] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[2] * (ax_pred[4, 2] - ax_ref[2]);
aCostate_lambda[4, 3] := aA[1, 3] * aCostate_lambda[5, 1] + aA[2, 3] * aCostate_lambda[5, 2] + aA[3, 3] * aCostate_lambda[5, 3] + aA[4, 3] * aCostate_lambda[5, 4] + aA[5, 3] * aCostate_lambda[5, 5] + aA[6, 3] * aCostate_lambda[5, 6] + aA[7, 3] * aCostate_lambda[5, 7] + aA[8, 3] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[3] * (ax_pred[4, 3] - ax_ref[3]);
aCostate_lambda[4, 4] := aA[1, 4] * aCostate_lambda[5, 1] + aA[2, 4] * aCostate_lambda[5, 2] + aA[3, 4] * aCostate_lambda[5, 3] + aA[4, 4] * aCostate_lambda[5, 4] + aA[5, 4] * aCostate_lambda[5, 5] + aA[6, 4] * aCostate_lambda[5, 6] + aA[7, 4] * aCostate_lambda[5, 7] + aA[8, 4] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[4] * (ax_pred[4, 4] - ax_ref[4]);
aCostate_lambda[4, 5] := aA[1, 5] * aCostate_lambda[5, 1] + aA[2, 5] * aCostate_lambda[5, 2] + aA[3, 5] * aCostate_lambda[5, 3] + aA[4, 5] * aCostate_lambda[5, 4] + aA[5, 5] * aCostate_lambda[5, 5] + aA[6, 5] * aCostate_lambda[5, 6] + aA[7, 5] * aCostate_lambda[5, 7] + aA[8, 5] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[5] * (ax_pred[4, 5] - ax_ref[5]);
aCostate_lambda[4, 6] := aA[1, 6] * aCostate_lambda[5, 1] + aA[2, 6] * aCostate_lambda[5, 2] + aA[3, 6] * aCostate_lambda[5, 3] + aA[4, 6] * aCostate_lambda[5, 4] + aA[5, 6] * aCostate_lambda[5, 5] + aA[6, 6] * aCostate_lambda[5, 6] + aA[7, 6] * aCostate_lambda[5, 7] + aA[8, 6] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[6] * (ax_pred[4, 6] - ax_ref[6]);
aCostate_lambda[4, 7] := aA[1, 7] * aCostate_lambda[5, 1] + aA[2, 7] * aCostate_lambda[5, 2] + aA[3, 7] * aCostate_lambda[5, 3] + aA[4, 7] * aCostate_lambda[5, 4] + aA[5, 7] * aCostate_lambda[5, 5] + aA[6, 7] * aCostate_lambda[5, 6] + aA[7, 7] * aCostate_lambda[5, 7] + aA[8, 7] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[7] * (ax_pred[4, 7] - ax_ref[7]);
aCostate_lambda[4, 8] := aA[1, 8] * aCostate_lambda[5, 1] + aA[2, 8] * aCostate_lambda[5, 2] + aA[3, 8] * aCostate_lambda[5, 3] + aA[4, 8] * aCostate_lambda[5, 4] + aA[5, 8] * aCostate_lambda[5, 5] + aA[6, 8] * aCostate_lambda[5, 6] + aA[7, 8] * aCostate_lambda[5, 7] + aA[8, 8] * aCostate_lambda[5, 8] + 2.0 * aQ_diag[8] * (ax_pred[4, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 3 --- *)
aCostate_lambda[3, 1] := aA[1, 1] * aCostate_lambda[4, 1] + aA[2, 1] * aCostate_lambda[4, 2] + aA[3, 1] * aCostate_lambda[4, 3] + aA[4, 1] * aCostate_lambda[4, 4] + aA[5, 1] * aCostate_lambda[4, 5] + aA[6, 1] * aCostate_lambda[4, 6] + aA[7, 1] * aCostate_lambda[4, 7] + aA[8, 1] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[1] * (ax_pred[3, 1] - ax_ref[1]);
aCostate_lambda[3, 2] := aA[1, 2] * aCostate_lambda[4, 1] + aA[2, 2] * aCostate_lambda[4, 2] + aA[3, 2] * aCostate_lambda[4, 3] + aA[4, 2] * aCostate_lambda[4, 4] + aA[5, 2] * aCostate_lambda[4, 5] + aA[6, 2] * aCostate_lambda[4, 6] + aA[7, 2] * aCostate_lambda[4, 7] + aA[8, 2] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[2] * (ax_pred[3, 2] - ax_ref[2]);
aCostate_lambda[3, 3] := aA[1, 3] * aCostate_lambda[4, 1] + aA[2, 3] * aCostate_lambda[4, 2] + aA[3, 3] * aCostate_lambda[4, 3] + aA[4, 3] * aCostate_lambda[4, 4] + aA[5, 3] * aCostate_lambda[4, 5] + aA[6, 3] * aCostate_lambda[4, 6] + aA[7, 3] * aCostate_lambda[4, 7] + aA[8, 3] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[3] * (ax_pred[3, 3] - ax_ref[3]);
aCostate_lambda[3, 4] := aA[1, 4] * aCostate_lambda[4, 1] + aA[2, 4] * aCostate_lambda[4, 2] + aA[3, 4] * aCostate_lambda[4, 3] + aA[4, 4] * aCostate_lambda[4, 4] + aA[5, 4] * aCostate_lambda[4, 5] + aA[6, 4] * aCostate_lambda[4, 6] + aA[7, 4] * aCostate_lambda[4, 7] + aA[8, 4] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[4] * (ax_pred[3, 4] - ax_ref[4]);
aCostate_lambda[3, 5] := aA[1, 5] * aCostate_lambda[4, 1] + aA[2, 5] * aCostate_lambda[4, 2] + aA[3, 5] * aCostate_lambda[4, 3] + aA[4, 5] * aCostate_lambda[4, 4] + aA[5, 5] * aCostate_lambda[4, 5] + aA[6, 5] * aCostate_lambda[4, 6] + aA[7, 5] * aCostate_lambda[4, 7] + aA[8, 5] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[5] * (ax_pred[3, 5] - ax_ref[5]);
aCostate_lambda[3, 6] := aA[1, 6] * aCostate_lambda[4, 1] + aA[2, 6] * aCostate_lambda[4, 2] + aA[3, 6] * aCostate_lambda[4, 3] + aA[4, 6] * aCostate_lambda[4, 4] + aA[5, 6] * aCostate_lambda[4, 5] + aA[6, 6] * aCostate_lambda[4, 6] + aA[7, 6] * aCostate_lambda[4, 7] + aA[8, 6] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[6] * (ax_pred[3, 6] - ax_ref[6]);
aCostate_lambda[3, 7] := aA[1, 7] * aCostate_lambda[4, 1] + aA[2, 7] * aCostate_lambda[4, 2] + aA[3, 7] * aCostate_lambda[4, 3] + aA[4, 7] * aCostate_lambda[4, 4] + aA[5, 7] * aCostate_lambda[4, 5] + aA[6, 7] * aCostate_lambda[4, 6] + aA[7, 7] * aCostate_lambda[4, 7] + aA[8, 7] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[7] * (ax_pred[3, 7] - ax_ref[7]);
aCostate_lambda[3, 8] := aA[1, 8] * aCostate_lambda[4, 1] + aA[2, 8] * aCostate_lambda[4, 2] + aA[3, 8] * aCostate_lambda[4, 3] + aA[4, 8] * aCostate_lambda[4, 4] + aA[5, 8] * aCostate_lambda[4, 5] + aA[6, 8] * aCostate_lambda[4, 6] + aA[7, 8] * aCostate_lambda[4, 7] + aA[8, 8] * aCostate_lambda[4, 8] + 2.0 * aQ_diag[8] * (ax_pred[3, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 2 --- *)
aCostate_lambda[2, 1] := aA[1, 1] * aCostate_lambda[3, 1] + aA[2, 1] * aCostate_lambda[3, 2] + aA[3, 1] * aCostate_lambda[3, 3] + aA[4, 1] * aCostate_lambda[3, 4] + aA[5, 1] * aCostate_lambda[3, 5] + aA[6, 1] * aCostate_lambda[3, 6] + aA[7, 1] * aCostate_lambda[3, 7] + aA[8, 1] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[1] * (ax_pred[2, 1] - ax_ref[1]);
aCostate_lambda[2, 2] := aA[1, 2] * aCostate_lambda[3, 1] + aA[2, 2] * aCostate_lambda[3, 2] + aA[3, 2] * aCostate_lambda[3, 3] + aA[4, 2] * aCostate_lambda[3, 4] + aA[5, 2] * aCostate_lambda[3, 5] + aA[6, 2] * aCostate_lambda[3, 6] + aA[7, 2] * aCostate_lambda[3, 7] + aA[8, 2] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[2] * (ax_pred[2, 2] - ax_ref[2]);
aCostate_lambda[2, 3] := aA[1, 3] * aCostate_lambda[3, 1] + aA[2, 3] * aCostate_lambda[3, 2] + aA[3, 3] * aCostate_lambda[3, 3] + aA[4, 3] * aCostate_lambda[3, 4] + aA[5, 3] * aCostate_lambda[3, 5] + aA[6, 3] * aCostate_lambda[3, 6] + aA[7, 3] * aCostate_lambda[3, 7] + aA[8, 3] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[3] * (ax_pred[2, 3] - ax_ref[3]);
aCostate_lambda[2, 4] := aA[1, 4] * aCostate_lambda[3, 1] + aA[2, 4] * aCostate_lambda[3, 2] + aA[3, 4] * aCostate_lambda[3, 3] + aA[4, 4] * aCostate_lambda[3, 4] + aA[5, 4] * aCostate_lambda[3, 5] + aA[6, 4] * aCostate_lambda[3, 6] + aA[7, 4] * aCostate_lambda[3, 7] + aA[8, 4] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[4] * (ax_pred[2, 4] - ax_ref[4]);
aCostate_lambda[2, 5] := aA[1, 5] * aCostate_lambda[3, 1] + aA[2, 5] * aCostate_lambda[3, 2] + aA[3, 5] * aCostate_lambda[3, 3] + aA[4, 5] * aCostate_lambda[3, 4] + aA[5, 5] * aCostate_lambda[3, 5] + aA[6, 5] * aCostate_lambda[3, 6] + aA[7, 5] * aCostate_lambda[3, 7] + aA[8, 5] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[5] * (ax_pred[2, 5] - ax_ref[5]);
aCostate_lambda[2, 6] := aA[1, 6] * aCostate_lambda[3, 1] + aA[2, 6] * aCostate_lambda[3, 2] + aA[3, 6] * aCostate_lambda[3, 3] + aA[4, 6] * aCostate_lambda[3, 4] + aA[5, 6] * aCostate_lambda[3, 5] + aA[6, 6] * aCostate_lambda[3, 6] + aA[7, 6] * aCostate_lambda[3, 7] + aA[8, 6] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[6] * (ax_pred[2, 6] - ax_ref[6]);
aCostate_lambda[2, 7] := aA[1, 7] * aCostate_lambda[3, 1] + aA[2, 7] * aCostate_lambda[3, 2] + aA[3, 7] * aCostate_lambda[3, 3] + aA[4, 7] * aCostate_lambda[3, 4] + aA[5, 7] * aCostate_lambda[3, 5] + aA[6, 7] * aCostate_lambda[3, 6] + aA[7, 7] * aCostate_lambda[3, 7] + aA[8, 7] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[7] * (ax_pred[2, 7] - ax_ref[7]);
aCostate_lambda[2, 8] := aA[1, 8] * aCostate_lambda[3, 1] + aA[2, 8] * aCostate_lambda[3, 2] + aA[3, 8] * aCostate_lambda[3, 3] + aA[4, 8] * aCostate_lambda[3, 4] + aA[5, 8] * aCostate_lambda[3, 5] + aA[6, 8] * aCostate_lambda[3, 6] + aA[7, 8] * aCostate_lambda[3, 7] + aA[8, 8] * aCostate_lambda[3, 8] + 2.0 * aQ_diag[8] * (ax_pred[2, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 1 --- *)
aCostate_lambda[1, 1] := aA[1, 1] * aCostate_lambda[2, 1] + aA[2, 1] * aCostate_lambda[2, 2] + aA[3, 1] * aCostate_lambda[2, 3] + aA[4, 1] * aCostate_lambda[2, 4] + aA[5, 1] * aCostate_lambda[2, 5] + aA[6, 1] * aCostate_lambda[2, 6] + aA[7, 1] * aCostate_lambda[2, 7] + aA[8, 1] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[1] * (ax_pred[1, 1] - ax_ref[1]);
aCostate_lambda[1, 2] := aA[1, 2] * aCostate_lambda[2, 1] + aA[2, 2] * aCostate_lambda[2, 2] + aA[3, 2] * aCostate_lambda[2, 3] + aA[4, 2] * aCostate_lambda[2, 4] + aA[5, 2] * aCostate_lambda[2, 5] + aA[6, 2] * aCostate_lambda[2, 6] + aA[7, 2] * aCostate_lambda[2, 7] + aA[8, 2] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[2] * (ax_pred[1, 2] - ax_ref[2]);
aCostate_lambda[1, 3] := aA[1, 3] * aCostate_lambda[2, 1] + aA[2, 3] * aCostate_lambda[2, 2] + aA[3, 3] * aCostate_lambda[2, 3] + aA[4, 3] * aCostate_lambda[2, 4] + aA[5, 3] * aCostate_lambda[2, 5] + aA[6, 3] * aCostate_lambda[2, 6] + aA[7, 3] * aCostate_lambda[2, 7] + aA[8, 3] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[3] * (ax_pred[1, 3] - ax_ref[3]);
aCostate_lambda[1, 4] := aA[1, 4] * aCostate_lambda[2, 1] + aA[2, 4] * aCostate_lambda[2, 2] + aA[3, 4] * aCostate_lambda[2, 3] + aA[4, 4] * aCostate_lambda[2, 4] + aA[5, 4] * aCostate_lambda[2, 5] + aA[6, 4] * aCostate_lambda[2, 6] + aA[7, 4] * aCostate_lambda[2, 7] + aA[8, 4] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[4] * (ax_pred[1, 4] - ax_ref[4]);
aCostate_lambda[1, 5] := aA[1, 5] * aCostate_lambda[2, 1] + aA[2, 5] * aCostate_lambda[2, 2] + aA[3, 5] * aCostate_lambda[2, 3] + aA[4, 5] * aCostate_lambda[2, 4] + aA[5, 5] * aCostate_lambda[2, 5] + aA[6, 5] * aCostate_lambda[2, 6] + aA[7, 5] * aCostate_lambda[2, 7] + aA[8, 5] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[5] * (ax_pred[1, 5] - ax_ref[5]);
aCostate_lambda[1, 6] := aA[1, 6] * aCostate_lambda[2, 1] + aA[2, 6] * aCostate_lambda[2, 2] + aA[3, 6] * aCostate_lambda[2, 3] + aA[4, 6] * aCostate_lambda[2, 4] + aA[5, 6] * aCostate_lambda[2, 5] + aA[6, 6] * aCostate_lambda[2, 6] + aA[7, 6] * aCostate_lambda[2, 7] + aA[8, 6] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[6] * (ax_pred[1, 6] - ax_ref[6]);
aCostate_lambda[1, 7] := aA[1, 7] * aCostate_lambda[2, 1] + aA[2, 7] * aCostate_lambda[2, 2] + aA[3, 7] * aCostate_lambda[2, 3] + aA[4, 7] * aCostate_lambda[2, 4] + aA[5, 7] * aCostate_lambda[2, 5] + aA[6, 7] * aCostate_lambda[2, 6] + aA[7, 7] * aCostate_lambda[2, 7] + aA[8, 7] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[7] * (ax_pred[1, 7] - ax_ref[7]);
aCostate_lambda[1, 8] := aA[1, 8] * aCostate_lambda[2, 1] + aA[2, 8] * aCostate_lambda[2, 2] + aA[3, 8] * aCostate_lambda[2, 3] + aA[4, 8] * aCostate_lambda[2, 4] + aA[5, 8] * aCostate_lambda[2, 5] + aA[6, 8] * aCostate_lambda[2, 6] + aA[7, 8] * aCostate_lambda[2, 7] + aA[8, 8] * aCostate_lambda[2, 8] + 2.0 * aQ_diag[8] * (ax_pred[1, 8] - ax_ref[8]);
(* --- Backward Adjoint Step k = 0 --- *)
aCostate_lambda[0, 1] := aA[1, 1] * aCostate_lambda[1, 1] + aA[2, 1] * aCostate_lambda[1, 2] + aA[3, 1] * aCostate_lambda[1, 3] + aA[4, 1] * aCostate_lambda[1, 4] + aA[5, 1] * aCostate_lambda[1, 5] + aA[6, 1] * aCostate_lambda[1, 6] + aA[7, 1] * aCostate_lambda[1, 7] + aA[8, 1] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[1] * (ax_pred[0, 1] - ax_ref[1]);
aCostate_lambda[0, 2] := aA[1, 2] * aCostate_lambda[1, 1] + aA[2, 2] * aCostate_lambda[1, 2] + aA[3, 2] * aCostate_lambda[1, 3] + aA[4, 2] * aCostate_lambda[1, 4] + aA[5, 2] * aCostate_lambda[1, 5] + aA[6, 2] * aCostate_lambda[1, 6] + aA[7, 2] * aCostate_lambda[1, 7] + aA[8, 2] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[2] * (ax_pred[0, 2] - ax_ref[2]);
aCostate_lambda[0, 3] := aA[1, 3] * aCostate_lambda[1, 1] + aA[2, 3] * aCostate_lambda[1, 2] + aA[3, 3] * aCostate_lambda[1, 3] + aA[4, 3] * aCostate_lambda[1, 4] + aA[5, 3] * aCostate_lambda[1, 5] + aA[6, 3] * aCostate_lambda[1, 6] + aA[7, 3] * aCostate_lambda[1, 7] + aA[8, 3] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[3] * (ax_pred[0, 3] - ax_ref[3]);
aCostate_lambda[0, 4] := aA[1, 4] * aCostate_lambda[1, 1] + aA[2, 4] * aCostate_lambda[1, 2] + aA[3, 4] * aCostate_lambda[1, 3] + aA[4, 4] * aCostate_lambda[1, 4] + aA[5, 4] * aCostate_lambda[1, 5] + aA[6, 4] * aCostate_lambda[1, 6] + aA[7, 4] * aCostate_lambda[1, 7] + aA[8, 4] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[4] * (ax_pred[0, 4] - ax_ref[4]);
aCostate_lambda[0, 5] := aA[1, 5] * aCostate_lambda[1, 1] + aA[2, 5] * aCostate_lambda[1, 2] + aA[3, 5] * aCostate_lambda[1, 3] + aA[4, 5] * aCostate_lambda[1, 4] + aA[5, 5] * aCostate_lambda[1, 5] + aA[6, 5] * aCostate_lambda[1, 6] + aA[7, 5] * aCostate_lambda[1, 7] + aA[8, 5] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[5] * (ax_pred[0, 5] - ax_ref[5]);
aCostate_lambda[0, 6] := aA[1, 6] * aCostate_lambda[1, 1] + aA[2, 6] * aCostate_lambda[1, 2] + aA[3, 6] * aCostate_lambda[1, 3] + aA[4, 6] * aCostate_lambda[1, 4] + aA[5, 6] * aCostate_lambda[1, 5] + aA[6, 6] * aCostate_lambda[1, 6] + aA[7, 6] * aCostate_lambda[1, 7] + aA[8, 6] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[6] * (ax_pred[0, 6] - ax_ref[6]);
aCostate_lambda[0, 7] := aA[1, 7] * aCostate_lambda[1, 1] + aA[2, 7] * aCostate_lambda[1, 2] + aA[3, 7] * aCostate_lambda[1, 3] + aA[4, 7] * aCostate_lambda[1, 4] + aA[5, 7] * aCostate_lambda[1, 5] + aA[6, 7] * aCostate_lambda[1, 6] + aA[7, 7] * aCostate_lambda[1, 7] + aA[8, 7] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[7] * (ax_pred[0, 7] - ax_ref[7]);
aCostate_lambda[0, 8] := aA[1, 8] * aCostate_lambda[1, 1] + aA[2, 8] * aCostate_lambda[1, 2] + aA[3, 8] * aCostate_lambda[1, 3] + aA[4, 8] * aCostate_lambda[1, 4] + aA[5, 8] * aCostate_lambda[1, 5] + aA[6, 8] * aCostate_lambda[1, 6] + aA[7, 8] * aCostate_lambda[1, 7] + aA[8, 8] * aCostate_lambda[1, 8] + 2.0 * aQ_diag[8] * (ax_pred[0, 8] - ax_ref[8]);

(* Step 4: Adjoint Gradient Evaluation w.r.t Control Inputs u_k (grad_J = B^T * lambda_{k+1} + 2*R*u_k) *)
(* Gradient at Step k = 0 *)
aGrad_J[0, 1] := aB[1, 1] * aCostate_lambda[1, 1] + aB[2, 1] * aCostate_lambda[1, 2] + aB[3, 1] * aCostate_lambda[1, 3] + aB[4, 1] * aCostate_lambda[1, 4] + aB[5, 1] * aCostate_lambda[1, 5] + aB[6, 1] * aCostate_lambda[1, 6] + aB[7, 1] * aCostate_lambda[1, 7] + aB[8, 1] * aCostate_lambda[1, 8] + 2.0 * aR_diag[1] * au_pred[0, 1];
aGrad_J[0, 2] := aB[1, 2] * aCostate_lambda[1, 1] + aB[2, 2] * aCostate_lambda[1, 2] + aB[3, 2] * aCostate_lambda[1, 3] + aB[4, 2] * aCostate_lambda[1, 4] + aB[5, 2] * aCostate_lambda[1, 5] + aB[6, 2] * aCostate_lambda[1, 6] + aB[7, 2] * aCostate_lambda[1, 7] + aB[8, 2] * aCostate_lambda[1, 8] + 2.0 * aR_diag[2] * au_pred[0, 2];
aGrad_J[0, 3] := aB[1, 3] * aCostate_lambda[1, 1] + aB[2, 3] * aCostate_lambda[1, 2] + aB[3, 3] * aCostate_lambda[1, 3] + aB[4, 3] * aCostate_lambda[1, 4] + aB[5, 3] * aCostate_lambda[1, 5] + aB[6, 3] * aCostate_lambda[1, 6] + aB[7, 3] * aCostate_lambda[1, 7] + aB[8, 3] * aCostate_lambda[1, 8] + 2.0 * aR_diag[3] * au_pred[0, 3];
aGrad_J[0, 4] := aB[1, 4] * aCostate_lambda[1, 1] + aB[2, 4] * aCostate_lambda[1, 2] + aB[3, 4] * aCostate_lambda[1, 3] + aB[4, 4] * aCostate_lambda[1, 4] + aB[5, 4] * aCostate_lambda[1, 5] + aB[6, 4] * aCostate_lambda[1, 6] + aB[7, 4] * aCostate_lambda[1, 7] + aB[8, 4] * aCostate_lambda[1, 8] + 2.0 * aR_diag[4] * au_pred[0, 4];
(* Gradient at Step k = 1 *)
aGrad_J[1, 1] := aB[1, 1] * aCostate_lambda[2, 1] + aB[2, 1] * aCostate_lambda[2, 2] + aB[3, 1] * aCostate_lambda[2, 3] + aB[4, 1] * aCostate_lambda[2, 4] + aB[5, 1] * aCostate_lambda[2, 5] + aB[6, 1] * aCostate_lambda[2, 6] + aB[7, 1] * aCostate_lambda[2, 7] + aB[8, 1] * aCostate_lambda[2, 8] + 2.0 * aR_diag[1] * au_pred[1, 1];
aGrad_J[1, 2] := aB[1, 2] * aCostate_lambda[2, 1] + aB[2, 2] * aCostate_lambda[2, 2] + aB[3, 2] * aCostate_lambda[2, 3] + aB[4, 2] * aCostate_lambda[2, 4] + aB[5, 2] * aCostate_lambda[2, 5] + aB[6, 2] * aCostate_lambda[2, 6] + aB[7, 2] * aCostate_lambda[2, 7] + aB[8, 2] * aCostate_lambda[2, 8] + 2.0 * aR_diag[2] * au_pred[1, 2];
aGrad_J[1, 3] := aB[1, 3] * aCostate_lambda[2, 1] + aB[2, 3] * aCostate_lambda[2, 2] + aB[3, 3] * aCostate_lambda[2, 3] + aB[4, 3] * aCostate_lambda[2, 4] + aB[5, 3] * aCostate_lambda[2, 5] + aB[6, 3] * aCostate_lambda[2, 6] + aB[7, 3] * aCostate_lambda[2, 7] + aB[8, 3] * aCostate_lambda[2, 8] + 2.0 * aR_diag[3] * au_pred[1, 3];
aGrad_J[1, 4] := aB[1, 4] * aCostate_lambda[2, 1] + aB[2, 4] * aCostate_lambda[2, 2] + aB[3, 4] * aCostate_lambda[2, 3] + aB[4, 4] * aCostate_lambda[2, 4] + aB[5, 4] * aCostate_lambda[2, 5] + aB[6, 4] * aCostate_lambda[2, 6] + aB[7, 4] * aCostate_lambda[2, 7] + aB[8, 4] * aCostate_lambda[2, 8] + 2.0 * aR_diag[4] * au_pred[1, 4];
(* Gradient at Step k = 2 *)
aGrad_J[2, 1] := aB[1, 1] * aCostate_lambda[3, 1] + aB[2, 1] * aCostate_lambda[3, 2] + aB[3, 1] * aCostate_lambda[3, 3] + aB[4, 1] * aCostate_lambda[3, 4] + aB[5, 1] * aCostate_lambda[3, 5] + aB[6, 1] * aCostate_lambda[3, 6] + aB[7, 1] * aCostate_lambda[3, 7] + aB[8, 1] * aCostate_lambda[3, 8] + 2.0 * aR_diag[1] * au_pred[2, 1];
aGrad_J[2, 2] := aB[1, 2] * aCostate_lambda[3, 1] + aB[2, 2] * aCostate_lambda[3, 2] + aB[3, 2] * aCostate_lambda[3, 3] + aB[4, 2] * aCostate_lambda[3, 4] + aB[5, 2] * aCostate_lambda[3, 5] + aB[6, 2] * aCostate_lambda[3, 6] + aB[7, 2] * aCostate_lambda[3, 7] + aB[8, 2] * aCostate_lambda[3, 8] + 2.0 * aR_diag[2] * au_pred[2, 2];
aGrad_J[2, 3] := aB[1, 3] * aCostate_lambda[3, 1] + aB[2, 3] * aCostate_lambda[3, 2] + aB[3, 3] * aCostate_lambda[3, 3] + aB[4, 3] * aCostate_lambda[3, 4] + aB[5, 3] * aCostate_lambda[3, 5] + aB[6, 3] * aCostate_lambda[3, 6] + aB[7, 3] * aCostate_lambda[3, 7] + aB[8, 3] * aCostate_lambda[3, 8] + 2.0 * aR_diag[3] * au_pred[2, 3];
aGrad_J[2, 4] := aB[1, 4] * aCostate_lambda[3, 1] + aB[2, 4] * aCostate_lambda[3, 2] + aB[3, 4] * aCostate_lambda[3, 3] + aB[4, 4] * aCostate_lambda[3, 4] + aB[5, 4] * aCostate_lambda[3, 5] + aB[6, 4] * aCostate_lambda[3, 6] + aB[7, 4] * aCostate_lambda[3, 7] + aB[8, 4] * aCostate_lambda[3, 8] + 2.0 * aR_diag[4] * au_pred[2, 4];
(* Gradient at Step k = 3 *)
aGrad_J[3, 1] := aB[1, 1] * aCostate_lambda[4, 1] + aB[2, 1] * aCostate_lambda[4, 2] + aB[3, 1] * aCostate_lambda[4, 3] + aB[4, 1] * aCostate_lambda[4, 4] + aB[5, 1] * aCostate_lambda[4, 5] + aB[6, 1] * aCostate_lambda[4, 6] + aB[7, 1] * aCostate_lambda[4, 7] + aB[8, 1] * aCostate_lambda[4, 8] + 2.0 * aR_diag[1] * au_pred[3, 1];
aGrad_J[3, 2] := aB[1, 2] * aCostate_lambda[4, 1] + aB[2, 2] * aCostate_lambda[4, 2] + aB[3, 2] * aCostate_lambda[4, 3] + aB[4, 2] * aCostate_lambda[4, 4] + aB[5, 2] * aCostate_lambda[4, 5] + aB[6, 2] * aCostate_lambda[4, 6] + aB[7, 2] * aCostate_lambda[4, 7] + aB[8, 2] * aCostate_lambda[4, 8] + 2.0 * aR_diag[2] * au_pred[3, 2];
aGrad_J[3, 3] := aB[1, 3] * aCostate_lambda[4, 1] + aB[2, 3] * aCostate_lambda[4, 2] + aB[3, 3] * aCostate_lambda[4, 3] + aB[4, 3] * aCostate_lambda[4, 4] + aB[5, 3] * aCostate_lambda[4, 5] + aB[6, 3] * aCostate_lambda[4, 6] + aB[7, 3] * aCostate_lambda[4, 7] + aB[8, 3] * aCostate_lambda[4, 8] + 2.0 * aR_diag[3] * au_pred[3, 3];
aGrad_J[3, 4] := aB[1, 4] * aCostate_lambda[4, 1] + aB[2, 4] * aCostate_lambda[4, 2] + aB[3, 4] * aCostate_lambda[4, 3] + aB[4, 4] * aCostate_lambda[4, 4] + aB[5, 4] * aCostate_lambda[4, 5] + aB[6, 4] * aCostate_lambda[4, 6] + aB[7, 4] * aCostate_lambda[4, 7] + aB[8, 4] * aCostate_lambda[4, 8] + 2.0 * aR_diag[4] * au_pred[3, 4];
(* Gradient at Step k = 4 *)
aGrad_J[4, 1] := aB[1, 1] * aCostate_lambda[5, 1] + aB[2, 1] * aCostate_lambda[5, 2] + aB[3, 1] * aCostate_lambda[5, 3] + aB[4, 1] * aCostate_lambda[5, 4] + aB[5, 1] * aCostate_lambda[5, 5] + aB[6, 1] * aCostate_lambda[5, 6] + aB[7, 1] * aCostate_lambda[5, 7] + aB[8, 1] * aCostate_lambda[5, 8] + 2.0 * aR_diag[1] * au_pred[4, 1];
aGrad_J[4, 2] := aB[1, 2] * aCostate_lambda[5, 1] + aB[2, 2] * aCostate_lambda[5, 2] + aB[3, 2] * aCostate_lambda[5, 3] + aB[4, 2] * aCostate_lambda[5, 4] + aB[5, 2] * aCostate_lambda[5, 5] + aB[6, 2] * aCostate_lambda[5, 6] + aB[7, 2] * aCostate_lambda[5, 7] + aB[8, 2] * aCostate_lambda[5, 8] + 2.0 * aR_diag[2] * au_pred[4, 2];
aGrad_J[4, 3] := aB[1, 3] * aCostate_lambda[5, 1] + aB[2, 3] * aCostate_lambda[5, 2] + aB[3, 3] * aCostate_lambda[5, 3] + aB[4, 3] * aCostate_lambda[5, 4] + aB[5, 3] * aCostate_lambda[5, 5] + aB[6, 3] * aCostate_lambda[5, 6] + aB[7, 3] * aCostate_lambda[5, 7] + aB[8, 3] * aCostate_lambda[5, 8] + 2.0 * aR_diag[3] * au_pred[4, 3];
aGrad_J[4, 4] := aB[1, 4] * aCostate_lambda[5, 1] + aB[2, 4] * aCostate_lambda[5, 2] + aB[3, 4] * aCostate_lambda[5, 3] + aB[4, 4] * aCostate_lambda[5, 4] + aB[5, 4] * aCostate_lambda[5, 5] + aB[6, 4] * aCostate_lambda[5, 6] + aB[7, 4] * aCostate_lambda[5, 7] + aB[8, 4] * aCostate_lambda[5, 8] + 2.0 * aR_diag[4] * au_pred[4, 4];
(* Gradient at Step k = 5 *)
aGrad_J[5, 1] := aB[1, 1] * aCostate_lambda[6, 1] + aB[2, 1] * aCostate_lambda[6, 2] + aB[3, 1] * aCostate_lambda[6, 3] + aB[4, 1] * aCostate_lambda[6, 4] + aB[5, 1] * aCostate_lambda[6, 5] + aB[6, 1] * aCostate_lambda[6, 6] + aB[7, 1] * aCostate_lambda[6, 7] + aB[8, 1] * aCostate_lambda[6, 8] + 2.0 * aR_diag[1] * au_pred[5, 1];
aGrad_J[5, 2] := aB[1, 2] * aCostate_lambda[6, 1] + aB[2, 2] * aCostate_lambda[6, 2] + aB[3, 2] * aCostate_lambda[6, 3] + aB[4, 2] * aCostate_lambda[6, 4] + aB[5, 2] * aCostate_lambda[6, 5] + aB[6, 2] * aCostate_lambda[6, 6] + aB[7, 2] * aCostate_lambda[6, 7] + aB[8, 2] * aCostate_lambda[6, 8] + 2.0 * aR_diag[2] * au_pred[5, 2];
aGrad_J[5, 3] := aB[1, 3] * aCostate_lambda[6, 1] + aB[2, 3] * aCostate_lambda[6, 2] + aB[3, 3] * aCostate_lambda[6, 3] + aB[4, 3] * aCostate_lambda[6, 4] + aB[5, 3] * aCostate_lambda[6, 5] + aB[6, 3] * aCostate_lambda[6, 6] + aB[7, 3] * aCostate_lambda[6, 7] + aB[8, 3] * aCostate_lambda[6, 8] + 2.0 * aR_diag[3] * au_pred[5, 3];
aGrad_J[5, 4] := aB[1, 4] * aCostate_lambda[6, 1] + aB[2, 4] * aCostate_lambda[6, 2] + aB[3, 4] * aCostate_lambda[6, 3] + aB[4, 4] * aCostate_lambda[6, 4] + aB[5, 4] * aCostate_lambda[6, 5] + aB[6, 4] * aCostate_lambda[6, 6] + aB[7, 4] * aCostate_lambda[6, 7] + aB[8, 4] * aCostate_lambda[6, 8] + 2.0 * aR_diag[4] * au_pred[5, 4];
(* Gradient at Step k = 6 *)
aGrad_J[6, 1] := aB[1, 1] * aCostate_lambda[7, 1] + aB[2, 1] * aCostate_lambda[7, 2] + aB[3, 1] * aCostate_lambda[7, 3] + aB[4, 1] * aCostate_lambda[7, 4] + aB[5, 1] * aCostate_lambda[7, 5] + aB[6, 1] * aCostate_lambda[7, 6] + aB[7, 1] * aCostate_lambda[7, 7] + aB[8, 1] * aCostate_lambda[7, 8] + 2.0 * aR_diag[1] * au_pred[6, 1];
aGrad_J[6, 2] := aB[1, 2] * aCostate_lambda[7, 1] + aB[2, 2] * aCostate_lambda[7, 2] + aB[3, 2] * aCostate_lambda[7, 3] + aB[4, 2] * aCostate_lambda[7, 4] + aB[5, 2] * aCostate_lambda[7, 5] + aB[6, 2] * aCostate_lambda[7, 6] + aB[7, 2] * aCostate_lambda[7, 7] + aB[8, 2] * aCostate_lambda[7, 8] + 2.0 * aR_diag[2] * au_pred[6, 2];
aGrad_J[6, 3] := aB[1, 3] * aCostate_lambda[7, 1] + aB[2, 3] * aCostate_lambda[7, 2] + aB[3, 3] * aCostate_lambda[7, 3] + aB[4, 3] * aCostate_lambda[7, 4] + aB[5, 3] * aCostate_lambda[7, 5] + aB[6, 3] * aCostate_lambda[7, 6] + aB[7, 3] * aCostate_lambda[7, 7] + aB[8, 3] * aCostate_lambda[7, 8] + 2.0 * aR_diag[3] * au_pred[6, 3];
aGrad_J[6, 4] := aB[1, 4] * aCostate_lambda[7, 1] + aB[2, 4] * aCostate_lambda[7, 2] + aB[3, 4] * aCostate_lambda[7, 3] + aB[4, 4] * aCostate_lambda[7, 4] + aB[5, 4] * aCostate_lambda[7, 5] + aB[6, 4] * aCostate_lambda[7, 6] + aB[7, 4] * aCostate_lambda[7, 7] + aB[8, 4] * aCostate_lambda[7, 8] + 2.0 * aR_diag[4] * au_pred[6, 4];
(* Gradient at Step k = 7 *)
aGrad_J[7, 1] := aB[1, 1] * aCostate_lambda[8, 1] + aB[2, 1] * aCostate_lambda[8, 2] + aB[3, 1] * aCostate_lambda[8, 3] + aB[4, 1] * aCostate_lambda[8, 4] + aB[5, 1] * aCostate_lambda[8, 5] + aB[6, 1] * aCostate_lambda[8, 6] + aB[7, 1] * aCostate_lambda[8, 7] + aB[8, 1] * aCostate_lambda[8, 8] + 2.0 * aR_diag[1] * au_pred[7, 1];
aGrad_J[7, 2] := aB[1, 2] * aCostate_lambda[8, 1] + aB[2, 2] * aCostate_lambda[8, 2] + aB[3, 2] * aCostate_lambda[8, 3] + aB[4, 2] * aCostate_lambda[8, 4] + aB[5, 2] * aCostate_lambda[8, 5] + aB[6, 2] * aCostate_lambda[8, 6] + aB[7, 2] * aCostate_lambda[8, 7] + aB[8, 2] * aCostate_lambda[8, 8] + 2.0 * aR_diag[2] * au_pred[7, 2];
aGrad_J[7, 3] := aB[1, 3] * aCostate_lambda[8, 1] + aB[2, 3] * aCostate_lambda[8, 2] + aB[3, 3] * aCostate_lambda[8, 3] + aB[4, 3] * aCostate_lambda[8, 4] + aB[5, 3] * aCostate_lambda[8, 5] + aB[6, 3] * aCostate_lambda[8, 6] + aB[7, 3] * aCostate_lambda[8, 7] + aB[8, 3] * aCostate_lambda[8, 8] + 2.0 * aR_diag[3] * au_pred[7, 3];
aGrad_J[7, 4] := aB[1, 4] * aCostate_lambda[8, 1] + aB[2, 4] * aCostate_lambda[8, 2] + aB[3, 4] * aCostate_lambda[8, 3] + aB[4, 4] * aCostate_lambda[8, 4] + aB[5, 4] * aCostate_lambda[8, 5] + aB[6, 4] * aCostate_lambda[8, 6] + aB[7, 4] * aCostate_lambda[8, 7] + aB[8, 4] * aCostate_lambda[8, 8] + 2.0 * aR_diag[4] * au_pred[7, 4];

(* Step 5: Projected Gradient Descent (PGD) Update with Physical Constraint Clamping *)
(* PGD Step k = 0 *)
au_pred[0, 1] := au_pred[0, 1] - rAlpha_PGD * aGrad_J[0, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[0, 1] > 8000.0 THEN
        au_pred[0, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[0, 1] < 1500.0 THEN
        au_pred[0, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[0, 1] := 0.0;
END_IF;
au_pred[0, 2] := au_pred[0, 2] - rAlpha_PGD * aGrad_J[0, 2];
IF au_pred[0, 2] > 120.0 THEN
    au_pred[0, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[0, 2] < 20.0 THEN
    au_pred[0, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[0, 3] := au_pred[0, 3] - rAlpha_PGD * aGrad_J[0, 3];
IF au_pred[0, 3] > 2.00 THEN
    au_pred[0, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[0, 3] < -2.00 THEN
    au_pred[0, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[0, 4] := au_pred[0, 4] - rAlpha_PGD * aGrad_J[0, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[0, 4] > 4.50 THEN
        au_pred[0, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[0, 4] < 0.50 THEN
        au_pred[0, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[0, 4] := 0.0;
END_IF;
(* PGD Step k = 1 *)
au_pred[1, 1] := au_pred[1, 1] - rAlpha_PGD * aGrad_J[1, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[1, 1] > 8000.0 THEN
        au_pred[1, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[1, 1] < 1500.0 THEN
        au_pred[1, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[1, 1] := 0.0;
END_IF;
au_pred[1, 2] := au_pred[1, 2] - rAlpha_PGD * aGrad_J[1, 2];
IF au_pred[1, 2] > 120.0 THEN
    au_pred[1, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[1, 2] < 20.0 THEN
    au_pred[1, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[1, 3] := au_pred[1, 3] - rAlpha_PGD * aGrad_J[1, 3];
IF au_pred[1, 3] > 2.00 THEN
    au_pred[1, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[1, 3] < -2.00 THEN
    au_pred[1, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[1, 4] := au_pred[1, 4] - rAlpha_PGD * aGrad_J[1, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[1, 4] > 4.50 THEN
        au_pred[1, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[1, 4] < 0.50 THEN
        au_pred[1, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[1, 4] := 0.0;
END_IF;
(* PGD Step k = 2 *)
au_pred[2, 1] := au_pred[2, 1] - rAlpha_PGD * aGrad_J[2, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[2, 1] > 8000.0 THEN
        au_pred[2, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[2, 1] < 1500.0 THEN
        au_pred[2, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[2, 1] := 0.0;
END_IF;
au_pred[2, 2] := au_pred[2, 2] - rAlpha_PGD * aGrad_J[2, 2];
IF au_pred[2, 2] > 120.0 THEN
    au_pred[2, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[2, 2] < 20.0 THEN
    au_pred[2, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[2, 3] := au_pred[2, 3] - rAlpha_PGD * aGrad_J[2, 3];
IF au_pred[2, 3] > 2.00 THEN
    au_pred[2, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[2, 3] < -2.00 THEN
    au_pred[2, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[2, 4] := au_pred[2, 4] - rAlpha_PGD * aGrad_J[2, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[2, 4] > 4.50 THEN
        au_pred[2, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[2, 4] < 0.50 THEN
        au_pred[2, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[2, 4] := 0.0;
END_IF;
(* PGD Step k = 3 *)
au_pred[3, 1] := au_pred[3, 1] - rAlpha_PGD * aGrad_J[3, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[3, 1] > 8000.0 THEN
        au_pred[3, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[3, 1] < 1500.0 THEN
        au_pred[3, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[3, 1] := 0.0;
END_IF;
au_pred[3, 2] := au_pred[3, 2] - rAlpha_PGD * aGrad_J[3, 2];
IF au_pred[3, 2] > 120.0 THEN
    au_pred[3, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[3, 2] < 20.0 THEN
    au_pred[3, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[3, 3] := au_pred[3, 3] - rAlpha_PGD * aGrad_J[3, 3];
IF au_pred[3, 3] > 2.00 THEN
    au_pred[3, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[3, 3] < -2.00 THEN
    au_pred[3, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[3, 4] := au_pred[3, 4] - rAlpha_PGD * aGrad_J[3, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[3, 4] > 4.50 THEN
        au_pred[3, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[3, 4] < 0.50 THEN
        au_pred[3, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[3, 4] := 0.0;
END_IF;
(* PGD Step k = 4 *)
au_pred[4, 1] := au_pred[4, 1] - rAlpha_PGD * aGrad_J[4, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[4, 1] > 8000.0 THEN
        au_pred[4, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[4, 1] < 1500.0 THEN
        au_pred[4, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[4, 1] := 0.0;
END_IF;
au_pred[4, 2] := au_pred[4, 2] - rAlpha_PGD * aGrad_J[4, 2];
IF au_pred[4, 2] > 120.0 THEN
    au_pred[4, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[4, 2] < 20.0 THEN
    au_pred[4, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[4, 3] := au_pred[4, 3] - rAlpha_PGD * aGrad_J[4, 3];
IF au_pred[4, 3] > 2.00 THEN
    au_pred[4, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[4, 3] < -2.00 THEN
    au_pred[4, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[4, 4] := au_pred[4, 4] - rAlpha_PGD * aGrad_J[4, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[4, 4] > 4.50 THEN
        au_pred[4, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[4, 4] < 0.50 THEN
        au_pred[4, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[4, 4] := 0.0;
END_IF;
(* PGD Step k = 5 *)
au_pred[5, 1] := au_pred[5, 1] - rAlpha_PGD * aGrad_J[5, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[5, 1] > 8000.0 THEN
        au_pred[5, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[5, 1] < 1500.0 THEN
        au_pred[5, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[5, 1] := 0.0;
END_IF;
au_pred[5, 2] := au_pred[5, 2] - rAlpha_PGD * aGrad_J[5, 2];
IF au_pred[5, 2] > 120.0 THEN
    au_pred[5, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[5, 2] < 20.0 THEN
    au_pred[5, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[5, 3] := au_pred[5, 3] - rAlpha_PGD * aGrad_J[5, 3];
IF au_pred[5, 3] > 2.00 THEN
    au_pred[5, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[5, 3] < -2.00 THEN
    au_pred[5, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[5, 4] := au_pred[5, 4] - rAlpha_PGD * aGrad_J[5, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[5, 4] > 4.50 THEN
        au_pred[5, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[5, 4] < 0.50 THEN
        au_pred[5, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[5, 4] := 0.0;
END_IF;
(* PGD Step k = 6 *)
au_pred[6, 1] := au_pred[6, 1] - rAlpha_PGD * aGrad_J[6, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[6, 1] > 8000.0 THEN
        au_pred[6, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[6, 1] < 1500.0 THEN
        au_pred[6, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[6, 1] := 0.0;
END_IF;
au_pred[6, 2] := au_pred[6, 2] - rAlpha_PGD * aGrad_J[6, 2];
IF au_pred[6, 2] > 120.0 THEN
    au_pred[6, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[6, 2] < 20.0 THEN
    au_pred[6, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[6, 3] := au_pred[6, 3] - rAlpha_PGD * aGrad_J[6, 3];
IF au_pred[6, 3] > 2.00 THEN
    au_pred[6, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[6, 3] < -2.00 THEN
    au_pred[6, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[6, 4] := au_pred[6, 4] - rAlpha_PGD * aGrad_J[6, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[6, 4] > 4.50 THEN
        au_pred[6, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[6, 4] < 0.50 THEN
        au_pred[6, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[6, 4] := 0.0;
END_IF;
(* PGD Step k = 7 *)
au_pred[7, 1] := au_pred[7, 1] - rAlpha_PGD * aGrad_J[7, 1];
IF (iPackML_State_Current = 5) OR (iPackML_State_Current = 7) OR (iPackML_State_Current = 8) THEN
    IF au_pred[7, 1] > 8000.0 THEN
        au_pred[7, 1] := 8000.0; (* Upper force limit 8.0 kN *)
    ELSIF au_pred[7, 1] < 1500.0 THEN
        au_pred[7, 1] := 1500.0; (* Minimum forming threshold 1.5 kN *)
    END_IF;
ELSE
    au_pred[7, 1] := 0.0;
END_IF;
au_pred[7, 2] := au_pred[7, 2] - rAlpha_PGD * aGrad_J[7, 2];
IF au_pred[7, 2] > 120.0 THEN
    au_pred[7, 2] := 120.0; (* Max 120% override *)
ELSIF au_pred[7, 2] < 20.0 THEN
    au_pred[7, 2] := 20.0;  (* Min 20% override *)
END_IF;
au_pred[7, 3] := au_pred[7, 3] - rAlpha_PGD * aGrad_J[7, 3];
IF au_pred[7, 3] > 2.00 THEN
    au_pred[7, 3] := 2.00; (* Standoff limit +2.0 mm *)
ELSIF au_pred[7, 3] < -2.00 THEN
    au_pred[7, 3] := -2.00; (* Standoff limit -2.0 mm *)
END_IF;
au_pred[7, 4] := au_pred[7, 4] - rAlpha_PGD * aGrad_J[7, 4];
IF iPackML_State_Current = 9 THEN
    IF au_pred[7, 4] > 4.50 THEN
        au_pred[7, 4] := 4.50; (* Max 4.5 kW *)
    ELSIF au_pred[7, 4] < 0.50 THEN
        au_pred[7, 4] := 0.50; (* Min 0.5 kW *)
    END_IF;
ELSE
    au_pred[7, 4] := 0.0;
END_IF;

(* Step 6: Receding Horizon Actuator Dispatch with Rate Limiting *)
rTargetForce_kN := au_pred[0, 1] / 1000.0; (* Convert N to kN *)
rDeltaForce := rTargetForce_kN - rRollerNormalForce_Cmd;
IF rDeltaForce > rSlewRate_Force THEN
    rRollerNormalForce_Cmd := rRollerNormalForce_Cmd + rSlewRate_Force;
ELSIF rDeltaForce < -rSlewRate_Force THEN
    rRollerNormalForce_Cmd := rRollerNormalForce_Cmd - rSlewRate_Force;
ELSE
    rRollerNormalForce_Cmd := rTargetForce_kN;
END_IF;

rTargetFeedrate_Pct := au_pred[0, 2];
rDeltaFeedrate := rTargetFeedrate_Pct - rRobotFeedrateOverride_Pct;
IF rDeltaFeedrate > rSlewRate_Feedrate THEN
    rRobotFeedrateOverride_Pct := rRobotFeedrateOverride_Pct + rSlewRate_Feedrate;
ELSIF rDeltaFeedrate < -rSlewRate_Feedrate THEN
    rRobotFeedrateOverride_Pct := rRobotFeedrateOverride_Pct - rSlewRate_Feedrate;
ELSE
    rRobotFeedrateOverride_Pct := rTargetFeedrate_Pct;
END_IF;

rLaserSeamTracker_Z_Offset := au_pred[0, 3];
rLaserPower_kW_Cmd := au_pred[0, 4];

(* ==================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                               *)
(* Sequencing: Locating Pin Lift -> 32 Clamps -> Pre-Hem -> Intermediate Scan -> Flat Hem -> Coining   *)
(* ==================================================================================================== *)

(* Update PackML Current State Execution Timer *)
tStateDwellTimer := tStateDwellTimer + tTaskCycleTime;
nPackML_State := iPackML_State_Current;

CASE iPackML_State_Current OF

    (* ==================================================================== *)
    (* STATE 0: CLEARED_IDLE (Cell Standby, Safety Verification & Infeed)   *)
    (* ==================================================================== *)
    0: (* CLEARED_IDLE *)
        bStationBusy := FALSE;
        bHemmingCycleComplete := FALSE;
        rRollerNormalForce_Cmd := 0.0;
        rRobotFeedrateOverride_Pct := 100.0;
        rLaserPower_kW_Cmd := 0.0;
        bLaserBrazingEnable := FALSE;
        bFlangeHeaterInductionEnable := FALSE;
        rPathDistanceTraveled_mm := 0.0;
        bPreHemPassDone := FALSE;
        bFinalHemPassDone := FALSE;
        bCoiningPassDone := FALSE;
        bLaserTraceDone := FALSE;

        (* Enforce All 32 Geo-Clamps Retracted/Open *)
        bClampExtend_Cmd_01 := FALSE;
        bClampRetract_Cmd_01 := TRUE;
        bClampExtend_Cmd_02 := FALSE;
        bClampRetract_Cmd_02 := TRUE;
        bClampExtend_Cmd_03 := FALSE;
        bClampRetract_Cmd_03 := TRUE;
        bClampExtend_Cmd_04 := FALSE;
        bClampRetract_Cmd_04 := TRUE;
        bClampExtend_Cmd_05 := FALSE;
        bClampRetract_Cmd_05 := TRUE;
        bClampExtend_Cmd_06 := FALSE;
        bClampRetract_Cmd_06 := TRUE;
        bClampExtend_Cmd_07 := FALSE;
        bClampRetract_Cmd_07 := TRUE;
        bClampExtend_Cmd_08 := FALSE;
        bClampRetract_Cmd_08 := TRUE;
        bClampExtend_Cmd_09 := FALSE;
        bClampRetract_Cmd_09 := TRUE;
        bClampExtend_Cmd_10 := FALSE;
        bClampRetract_Cmd_10 := TRUE;
        bClampExtend_Cmd_11 := FALSE;
        bClampRetract_Cmd_11 := TRUE;
        bClampExtend_Cmd_12 := FALSE;
        bClampRetract_Cmd_12 := TRUE;
        bClampExtend_Cmd_13 := FALSE;
        bClampRetract_Cmd_13 := TRUE;
        bClampExtend_Cmd_14 := FALSE;
        bClampRetract_Cmd_14 := TRUE;
        bClampExtend_Cmd_15 := FALSE;
        bClampRetract_Cmd_15 := TRUE;
        bClampExtend_Cmd_16 := FALSE;
        bClampRetract_Cmd_16 := TRUE;
        bClampExtend_Cmd_17 := FALSE;
        bClampRetract_Cmd_17 := TRUE;
        bClampExtend_Cmd_18 := FALSE;
        bClampRetract_Cmd_18 := TRUE;
        bClampExtend_Cmd_19 := FALSE;
        bClampRetract_Cmd_19 := TRUE;
        bClampExtend_Cmd_20 := FALSE;
        bClampRetract_Cmd_20 := TRUE;
        bClampExtend_Cmd_21 := FALSE;
        bClampRetract_Cmd_21 := TRUE;
        bClampExtend_Cmd_22 := FALSE;
        bClampRetract_Cmd_22 := TRUE;
        bClampExtend_Cmd_23 := FALSE;
        bClampRetract_Cmd_23 := TRUE;
        bClampExtend_Cmd_24 := FALSE;
        bClampRetract_Cmd_24 := TRUE;
        bClampExtend_Cmd_25 := FALSE;
        bClampRetract_Cmd_25 := TRUE;
        bClampExtend_Cmd_26 := FALSE;
        bClampRetract_Cmd_26 := TRUE;
        bClampExtend_Cmd_27 := FALSE;
        bClampRetract_Cmd_27 := TRUE;
        bClampExtend_Cmd_28 := FALSE;
        bClampRetract_Cmd_28 := TRUE;
        bClampExtend_Cmd_29 := FALSE;
        bClampRetract_Cmd_29 := TRUE;
        bClampExtend_Cmd_30 := FALSE;
        bClampRetract_Cmd_30 := TRUE;
        bClampExtend_Cmd_31 := FALSE;
        bClampRetract_Cmd_31 := TRUE;
        bClampExtend_Cmd_32 := FALSE;
        bClampRetract_Cmd_32 := TRUE;

        (* Enforce All 8 Underbody Locating Pins Lowered *)
        bPinLiftExtend_Cmd_01 := FALSE;
        bPinLiftRetract_Cmd_01 := TRUE;
        bPinLiftExtend_Cmd_02 := FALSE;
        bPinLiftRetract_Cmd_02 := TRUE;
        bPinLiftExtend_Cmd_03 := FALSE;
        bPinLiftRetract_Cmd_03 := TRUE;
        bPinLiftExtend_Cmd_04 := FALSE;
        bPinLiftRetract_Cmd_04 := TRUE;
        bPinLiftExtend_Cmd_05 := FALSE;
        bPinLiftRetract_Cmd_05 := TRUE;
        bPinLiftExtend_Cmd_06 := FALSE;
        bPinLiftRetract_Cmd_06 := TRUE;
        bPinLiftExtend_Cmd_07 := FALSE;
        bPinLiftRetract_Cmd_07 := TRUE;
        bPinLiftExtend_Cmd_08 := FALSE;
        bPinLiftRetract_Cmd_08 := TRUE;

        (* Tool Inspection Calibration Request Transition *)
        IF bToolInspectionRequired THEN
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 14; (* Transition to TOOL_INSPECTION_CALIBRATION *)
        (* Production Cycle Initiation Condition *)
        ELSIF bAutoMode AND bCycleStart AND bSkidInPosition AND bVehicleBodyPresent AND bSafetyHealthy_Master AND NOT bStationFault THEN
            bStationBusy := TRUE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 1; (* Advance to FRAMING_GEO_LOCATING_PIN_LIFT *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 1: FRAMING_GEO_LOCATING_PIN_LIFT (Engage Underbody Datum Holes)*)
    (* ==================================================================== *)
    1: (* FRAMING_GEO_LOCATING_PIN_LIFT *)
        bStationBusy := TRUE;
        (* Command All 8 Pin Cylinders to Extend *)
        bPinLiftExtend_Cmd_01 := TRUE;
        bPinLiftRetract_Cmd_01 := FALSE;
        IF NOT bPinRaisedSensor_01 THEN
            tPinLiftTimer_01 := tPinLiftTimer_01 + tTaskCycleTime;
            IF tPinLiftTimer_01 >= tPinTimeoutLimit THEN
                bPinLiftFault_01 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_01 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_02 := TRUE;
        bPinLiftRetract_Cmd_02 := FALSE;
        IF NOT bPinRaisedSensor_02 THEN
            tPinLiftTimer_02 := tPinLiftTimer_02 + tTaskCycleTime;
            IF tPinLiftTimer_02 >= tPinTimeoutLimit THEN
                bPinLiftFault_02 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_02 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_03 := TRUE;
        bPinLiftRetract_Cmd_03 := FALSE;
        IF NOT bPinRaisedSensor_03 THEN
            tPinLiftTimer_03 := tPinLiftTimer_03 + tTaskCycleTime;
            IF tPinLiftTimer_03 >= tPinTimeoutLimit THEN
                bPinLiftFault_03 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_03 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_04 := TRUE;
        bPinLiftRetract_Cmd_04 := FALSE;
        IF NOT bPinRaisedSensor_04 THEN
            tPinLiftTimer_04 := tPinLiftTimer_04 + tTaskCycleTime;
            IF tPinLiftTimer_04 >= tPinTimeoutLimit THEN
                bPinLiftFault_04 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_04 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_05 := TRUE;
        bPinLiftRetract_Cmd_05 := FALSE;
        IF NOT bPinRaisedSensor_05 THEN
            tPinLiftTimer_05 := tPinLiftTimer_05 + tTaskCycleTime;
            IF tPinLiftTimer_05 >= tPinTimeoutLimit THEN
                bPinLiftFault_05 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_05 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_06 := TRUE;
        bPinLiftRetract_Cmd_06 := FALSE;
        IF NOT bPinRaisedSensor_06 THEN
            tPinLiftTimer_06 := tPinLiftTimer_06 + tTaskCycleTime;
            IF tPinLiftTimer_06 >= tPinTimeoutLimit THEN
                bPinLiftFault_06 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_06 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_07 := TRUE;
        bPinLiftRetract_Cmd_07 := FALSE;
        IF NOT bPinRaisedSensor_07 THEN
            tPinLiftTimer_07 := tPinLiftTimer_07 + tTaskCycleTime;
            IF tPinLiftTimer_07 >= tPinTimeoutLimit THEN
                bPinLiftFault_07 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_07 := T#0MS;
        END_IF;
        bPinLiftExtend_Cmd_08 := TRUE;
        bPinLiftRetract_Cmd_08 := FALSE;
        IF NOT bPinRaisedSensor_08 THEN
            tPinLiftTimer_08 := tPinLiftTimer_08 + tTaskCycleTime;
            IF tPinLiftTimer_08 >= tPinTimeoutLimit THEN
                bPinLiftFault_08 := TRUE;
            END_IF;
        ELSE
            tPinLiftTimer_08 := T#0MS;
        END_IF;

        (* Evaluate Aggregated Pin Position Feedback *)
        bAllPinsConfirmedRaised := bPinRaisedSensor_01 AND bPinRaisedSensor_02 AND bPinRaisedSensor_03 AND bPinRaisedSensor_04 AND bPinRaisedSensor_05 AND bPinRaisedSensor_06 AND bPinRaisedSensor_07 AND bPinRaisedSensor_08;
        IF (bPinLiftFault_01 OR bPinLiftFault_02 OR bPinLiftFault_03 OR bPinLiftFault_04 OR bPinLiftFault_05 OR bPinLiftFault_06 OR bPinLiftFault_07 OR bPinLiftFault_08) THEN
            bStationFault := TRUE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 15; (* Abort due to pin engagement failure *)
        ELSIF bAllPinsConfirmedRaised AND (tStateDwellTimer >= T#250MS) THEN
            nPinCycleCount_01 := nPinCycleCount_01 + 1;
            nPinCycleCount_02 := nPinCycleCount_02 + 1;
            nPinCycleCount_03 := nPinCycleCount_03 + 1;
            nPinCycleCount_04 := nPinCycleCount_04 + 1;
            nPinCycleCount_05 := nPinCycleCount_05 + 1;
            nPinCycleCount_06 := nPinCycleCount_06 + 1;
            nPinCycleCount_07 := nPinCycleCount_07 + 1;
            nPinCycleCount_08 := nPinCycleCount_08 + 1;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 2; (* Advance to BODY_SHELL_CLAMPING *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 2: BODY_SHELL_CLAMPING (Engage 32 Pneumatic Geo-Clamps)        *)
    (* ==================================================================== *)
    2: (* BODY_SHELL_CLAMPING *)
        bStationBusy := TRUE;
        (* Command 32 Framing Geo-Clamps to Extend/Close *)
        bClampExtend_Cmd_01 := TRUE;
        bClampRetract_Cmd_01 := FALSE;
        IF NOT bClampClosedSensor_01 THEN
            tClampExtendTimer_01 := tClampExtendTimer_01 + tTaskCycleTime;
            IF tClampExtendTimer_01 >= tClampTimeoutLimit THEN
                bClampExtendFault_01 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_01 := T#0MS;
        END_IF;
        bClampExtend_Cmd_02 := TRUE;
        bClampRetract_Cmd_02 := FALSE;
        IF NOT bClampClosedSensor_02 THEN
            tClampExtendTimer_02 := tClampExtendTimer_02 + tTaskCycleTime;
            IF tClampExtendTimer_02 >= tClampTimeoutLimit THEN
                bClampExtendFault_02 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_02 := T#0MS;
        END_IF;
        bClampExtend_Cmd_03 := TRUE;
        bClampRetract_Cmd_03 := FALSE;
        IF NOT bClampClosedSensor_03 THEN
            tClampExtendTimer_03 := tClampExtendTimer_03 + tTaskCycleTime;
            IF tClampExtendTimer_03 >= tClampTimeoutLimit THEN
                bClampExtendFault_03 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_03 := T#0MS;
        END_IF;
        bClampExtend_Cmd_04 := TRUE;
        bClampRetract_Cmd_04 := FALSE;
        IF NOT bClampClosedSensor_04 THEN
            tClampExtendTimer_04 := tClampExtendTimer_04 + tTaskCycleTime;
            IF tClampExtendTimer_04 >= tClampTimeoutLimit THEN
                bClampExtendFault_04 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_04 := T#0MS;
        END_IF;
        bClampExtend_Cmd_05 := TRUE;
        bClampRetract_Cmd_05 := FALSE;
        IF NOT bClampClosedSensor_05 THEN
            tClampExtendTimer_05 := tClampExtendTimer_05 + tTaskCycleTime;
            IF tClampExtendTimer_05 >= tClampTimeoutLimit THEN
                bClampExtendFault_05 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_05 := T#0MS;
        END_IF;
        bClampExtend_Cmd_06 := TRUE;
        bClampRetract_Cmd_06 := FALSE;
        IF NOT bClampClosedSensor_06 THEN
            tClampExtendTimer_06 := tClampExtendTimer_06 + tTaskCycleTime;
            IF tClampExtendTimer_06 >= tClampTimeoutLimit THEN
                bClampExtendFault_06 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_06 := T#0MS;
        END_IF;
        bClampExtend_Cmd_07 := TRUE;
        bClampRetract_Cmd_07 := FALSE;
        IF NOT bClampClosedSensor_07 THEN
            tClampExtendTimer_07 := tClampExtendTimer_07 + tTaskCycleTime;
            IF tClampExtendTimer_07 >= tClampTimeoutLimit THEN
                bClampExtendFault_07 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_07 := T#0MS;
        END_IF;
        bClampExtend_Cmd_08 := TRUE;
        bClampRetract_Cmd_08 := FALSE;
        IF NOT bClampClosedSensor_08 THEN
            tClampExtendTimer_08 := tClampExtendTimer_08 + tTaskCycleTime;
            IF tClampExtendTimer_08 >= tClampTimeoutLimit THEN
                bClampExtendFault_08 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_08 := T#0MS;
        END_IF;
        bClampExtend_Cmd_09 := TRUE;
        bClampRetract_Cmd_09 := FALSE;
        IF NOT bClampClosedSensor_09 THEN
            tClampExtendTimer_09 := tClampExtendTimer_09 + tTaskCycleTime;
            IF tClampExtendTimer_09 >= tClampTimeoutLimit THEN
                bClampExtendFault_09 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_09 := T#0MS;
        END_IF;
        bClampExtend_Cmd_10 := TRUE;
        bClampRetract_Cmd_10 := FALSE;
        IF NOT bClampClosedSensor_10 THEN
            tClampExtendTimer_10 := tClampExtendTimer_10 + tTaskCycleTime;
            IF tClampExtendTimer_10 >= tClampTimeoutLimit THEN
                bClampExtendFault_10 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_10 := T#0MS;
        END_IF;
        bClampExtend_Cmd_11 := TRUE;
        bClampRetract_Cmd_11 := FALSE;
        IF NOT bClampClosedSensor_11 THEN
            tClampExtendTimer_11 := tClampExtendTimer_11 + tTaskCycleTime;
            IF tClampExtendTimer_11 >= tClampTimeoutLimit THEN
                bClampExtendFault_11 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_11 := T#0MS;
        END_IF;
        bClampExtend_Cmd_12 := TRUE;
        bClampRetract_Cmd_12 := FALSE;
        IF NOT bClampClosedSensor_12 THEN
            tClampExtendTimer_12 := tClampExtendTimer_12 + tTaskCycleTime;
            IF tClampExtendTimer_12 >= tClampTimeoutLimit THEN
                bClampExtendFault_12 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_12 := T#0MS;
        END_IF;
        bClampExtend_Cmd_13 := TRUE;
        bClampRetract_Cmd_13 := FALSE;
        IF NOT bClampClosedSensor_13 THEN
            tClampExtendTimer_13 := tClampExtendTimer_13 + tTaskCycleTime;
            IF tClampExtendTimer_13 >= tClampTimeoutLimit THEN
                bClampExtendFault_13 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_13 := T#0MS;
        END_IF;
        bClampExtend_Cmd_14 := TRUE;
        bClampRetract_Cmd_14 := FALSE;
        IF NOT bClampClosedSensor_14 THEN
            tClampExtendTimer_14 := tClampExtendTimer_14 + tTaskCycleTime;
            IF tClampExtendTimer_14 >= tClampTimeoutLimit THEN
                bClampExtendFault_14 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_14 := T#0MS;
        END_IF;
        bClampExtend_Cmd_15 := TRUE;
        bClampRetract_Cmd_15 := FALSE;
        IF NOT bClampClosedSensor_15 THEN
            tClampExtendTimer_15 := tClampExtendTimer_15 + tTaskCycleTime;
            IF tClampExtendTimer_15 >= tClampTimeoutLimit THEN
                bClampExtendFault_15 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_15 := T#0MS;
        END_IF;
        bClampExtend_Cmd_16 := TRUE;
        bClampRetract_Cmd_16 := FALSE;
        IF NOT bClampClosedSensor_16 THEN
            tClampExtendTimer_16 := tClampExtendTimer_16 + tTaskCycleTime;
            IF tClampExtendTimer_16 >= tClampTimeoutLimit THEN
                bClampExtendFault_16 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_16 := T#0MS;
        END_IF;
        bClampExtend_Cmd_17 := TRUE;
        bClampRetract_Cmd_17 := FALSE;
        IF NOT bClampClosedSensor_17 THEN
            tClampExtendTimer_17 := tClampExtendTimer_17 + tTaskCycleTime;
            IF tClampExtendTimer_17 >= tClampTimeoutLimit THEN
                bClampExtendFault_17 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_17 := T#0MS;
        END_IF;
        bClampExtend_Cmd_18 := TRUE;
        bClampRetract_Cmd_18 := FALSE;
        IF NOT bClampClosedSensor_18 THEN
            tClampExtendTimer_18 := tClampExtendTimer_18 + tTaskCycleTime;
            IF tClampExtendTimer_18 >= tClampTimeoutLimit THEN
                bClampExtendFault_18 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_18 := T#0MS;
        END_IF;
        bClampExtend_Cmd_19 := TRUE;
        bClampRetract_Cmd_19 := FALSE;
        IF NOT bClampClosedSensor_19 THEN
            tClampExtendTimer_19 := tClampExtendTimer_19 + tTaskCycleTime;
            IF tClampExtendTimer_19 >= tClampTimeoutLimit THEN
                bClampExtendFault_19 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_19 := T#0MS;
        END_IF;
        bClampExtend_Cmd_20 := TRUE;
        bClampRetract_Cmd_20 := FALSE;
        IF NOT bClampClosedSensor_20 THEN
            tClampExtendTimer_20 := tClampExtendTimer_20 + tTaskCycleTime;
            IF tClampExtendTimer_20 >= tClampTimeoutLimit THEN
                bClampExtendFault_20 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_20 := T#0MS;
        END_IF;
        bClampExtend_Cmd_21 := TRUE;
        bClampRetract_Cmd_21 := FALSE;
        IF NOT bClampClosedSensor_21 THEN
            tClampExtendTimer_21 := tClampExtendTimer_21 + tTaskCycleTime;
            IF tClampExtendTimer_21 >= tClampTimeoutLimit THEN
                bClampExtendFault_21 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_21 := T#0MS;
        END_IF;
        bClampExtend_Cmd_22 := TRUE;
        bClampRetract_Cmd_22 := FALSE;
        IF NOT bClampClosedSensor_22 THEN
            tClampExtendTimer_22 := tClampExtendTimer_22 + tTaskCycleTime;
            IF tClampExtendTimer_22 >= tClampTimeoutLimit THEN
                bClampExtendFault_22 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_22 := T#0MS;
        END_IF;
        bClampExtend_Cmd_23 := TRUE;
        bClampRetract_Cmd_23 := FALSE;
        IF NOT bClampClosedSensor_23 THEN
            tClampExtendTimer_23 := tClampExtendTimer_23 + tTaskCycleTime;
            IF tClampExtendTimer_23 >= tClampTimeoutLimit THEN
                bClampExtendFault_23 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_23 := T#0MS;
        END_IF;
        bClampExtend_Cmd_24 := TRUE;
        bClampRetract_Cmd_24 := FALSE;
        IF NOT bClampClosedSensor_24 THEN
            tClampExtendTimer_24 := tClampExtendTimer_24 + tTaskCycleTime;
            IF tClampExtendTimer_24 >= tClampTimeoutLimit THEN
                bClampExtendFault_24 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_24 := T#0MS;
        END_IF;
        bClampExtend_Cmd_25 := TRUE;
        bClampRetract_Cmd_25 := FALSE;
        IF NOT bClampClosedSensor_25 THEN
            tClampExtendTimer_25 := tClampExtendTimer_25 + tTaskCycleTime;
            IF tClampExtendTimer_25 >= tClampTimeoutLimit THEN
                bClampExtendFault_25 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_25 := T#0MS;
        END_IF;
        bClampExtend_Cmd_26 := TRUE;
        bClampRetract_Cmd_26 := FALSE;
        IF NOT bClampClosedSensor_26 THEN
            tClampExtendTimer_26 := tClampExtendTimer_26 + tTaskCycleTime;
            IF tClampExtendTimer_26 >= tClampTimeoutLimit THEN
                bClampExtendFault_26 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_26 := T#0MS;
        END_IF;
        bClampExtend_Cmd_27 := TRUE;
        bClampRetract_Cmd_27 := FALSE;
        IF NOT bClampClosedSensor_27 THEN
            tClampExtendTimer_27 := tClampExtendTimer_27 + tTaskCycleTime;
            IF tClampExtendTimer_27 >= tClampTimeoutLimit THEN
                bClampExtendFault_27 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_27 := T#0MS;
        END_IF;
        bClampExtend_Cmd_28 := TRUE;
        bClampRetract_Cmd_28 := FALSE;
        IF NOT bClampClosedSensor_28 THEN
            tClampExtendTimer_28 := tClampExtendTimer_28 + tTaskCycleTime;
            IF tClampExtendTimer_28 >= tClampTimeoutLimit THEN
                bClampExtendFault_28 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_28 := T#0MS;
        END_IF;
        bClampExtend_Cmd_29 := TRUE;
        bClampRetract_Cmd_29 := FALSE;
        IF NOT bClampClosedSensor_29 THEN
            tClampExtendTimer_29 := tClampExtendTimer_29 + tTaskCycleTime;
            IF tClampExtendTimer_29 >= tClampTimeoutLimit THEN
                bClampExtendFault_29 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_29 := T#0MS;
        END_IF;
        bClampExtend_Cmd_30 := TRUE;
        bClampRetract_Cmd_30 := FALSE;
        IF NOT bClampClosedSensor_30 THEN
            tClampExtendTimer_30 := tClampExtendTimer_30 + tTaskCycleTime;
            IF tClampExtendTimer_30 >= tClampTimeoutLimit THEN
                bClampExtendFault_30 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_30 := T#0MS;
        END_IF;
        bClampExtend_Cmd_31 := TRUE;
        bClampRetract_Cmd_31 := FALSE;
        IF NOT bClampClosedSensor_31 THEN
            tClampExtendTimer_31 := tClampExtendTimer_31 + tTaskCycleTime;
            IF tClampExtendTimer_31 >= tClampTimeoutLimit THEN
                bClampExtendFault_31 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_31 := T#0MS;
        END_IF;
        bClampExtend_Cmd_32 := TRUE;
        bClampRetract_Cmd_32 := FALSE;
        IF NOT bClampClosedSensor_32 THEN
            tClampExtendTimer_32 := tClampExtendTimer_32 + tTaskCycleTime;
            IF tClampExtendTimer_32 >= tClampTimeoutLimit THEN
                bClampExtendFault_32 := TRUE;
            END_IF;
        ELSE
            tClampExtendTimer_32 := T#0MS;
        END_IF;

        (* Evaluate Aggregated Clamp Feedback & Pneumatic Pressure *)
        bAllClampsConfirmedClosed := bClampClosedSensor_01 AND bClampClosedSensor_02 AND bClampClosedSensor_03 AND bClampClosedSensor_04 AND bClampClosedSensor_05 AND bClampClosedSensor_06 AND bClampClosedSensor_07 AND bClampClosedSensor_08 AND bClampClosedSensor_09 AND bClampClosedSensor_10 AND bClampClosedSensor_11 AND bClampClosedSensor_12 AND bClampClosedSensor_13 AND bClampClosedSensor_14 AND bClampClosedSensor_15 AND bClampClosedSensor_16 AND bClampClosedSensor_17 AND bClampClosedSensor_18 AND bClampClosedSensor_19 AND bClampClosedSensor_20 AND bClampClosedSensor_21 AND bClampClosedSensor_22 AND bClampClosedSensor_23 AND bClampClosedSensor_24 AND bClampClosedSensor_25 AND bClampClosedSensor_26 AND bClampClosedSensor_27 AND bClampClosedSensor_28 AND bClampClosedSensor_29 AND bClampClosedSensor_30 AND bClampClosedSensor_31 AND bClampClosedSensor_32;
        IF (bClampExtendFault_01 OR bClampExtendFault_02 OR bClampExtendFault_03 OR bClampExtendFault_04 OR bClampExtendFault_05 OR bClampExtendFault_06 OR bClampExtendFault_07 OR bClampExtendFault_08 OR bClampExtendFault_09 OR bClampExtendFault_10 OR bClampExtendFault_11 OR bClampExtendFault_12 OR bClampExtendFault_13 OR bClampExtendFault_14 OR bClampExtendFault_15 OR bClampExtendFault_16 OR bClampExtendFault_17 OR bClampExtendFault_18 OR bClampExtendFault_19 OR bClampExtendFault_20 OR bClampExtendFault_21 OR bClampExtendFault_22 OR bClampExtendFault_23 OR bClampExtendFault_24 OR bClampExtendFault_25 OR bClampExtendFault_26 OR bClampExtendFault_27 OR bClampExtendFault_28 OR bClampExtendFault_29 OR bClampExtendFault_30 OR bClampExtendFault_31 OR bClampExtendFault_32) THEN
            bStationFault := TRUE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 15; (* Abort due to clamp extension failure *)
        ELSIF bAllClampsConfirmedClosed AND (rVoted_ClampPressure_bar >= 5.50) AND (tStateDwellTimer >= T#350MS) THEN
            nClampCycleCount_01 := nClampCycleCount_01 + 1;
            nClampCycleCount_02 := nClampCycleCount_02 + 1;
            nClampCycleCount_03 := nClampCycleCount_03 + 1;
            nClampCycleCount_04 := nClampCycleCount_04 + 1;
            nClampCycleCount_05 := nClampCycleCount_05 + 1;
            nClampCycleCount_06 := nClampCycleCount_06 + 1;
            nClampCycleCount_07 := nClampCycleCount_07 + 1;
            nClampCycleCount_08 := nClampCycleCount_08 + 1;
            nClampCycleCount_09 := nClampCycleCount_09 + 1;
            nClampCycleCount_10 := nClampCycleCount_10 + 1;
            nClampCycleCount_11 := nClampCycleCount_11 + 1;
            nClampCycleCount_12 := nClampCycleCount_12 + 1;
            nClampCycleCount_13 := nClampCycleCount_13 + 1;
            nClampCycleCount_14 := nClampCycleCount_14 + 1;
            nClampCycleCount_15 := nClampCycleCount_15 + 1;
            nClampCycleCount_16 := nClampCycleCount_16 + 1;
            nClampCycleCount_17 := nClampCycleCount_17 + 1;
            nClampCycleCount_18 := nClampCycleCount_18 + 1;
            nClampCycleCount_19 := nClampCycleCount_19 + 1;
            nClampCycleCount_20 := nClampCycleCount_20 + 1;
            nClampCycleCount_21 := nClampCycleCount_21 + 1;
            nClampCycleCount_22 := nClampCycleCount_22 + 1;
            nClampCycleCount_23 := nClampCycleCount_23 + 1;
            nClampCycleCount_24 := nClampCycleCount_24 + 1;
            nClampCycleCount_25 := nClampCycleCount_25 + 1;
            nClampCycleCount_26 := nClampCycleCount_26 + 1;
            nClampCycleCount_27 := nClampCycleCount_27 + 1;
            nClampCycleCount_28 := nClampCycleCount_28 + 1;
            nClampCycleCount_29 := nClampCycleCount_29 + 1;
            nClampCycleCount_30 := nClampCycleCount_30 + 1;
            nClampCycleCount_31 := nClampCycleCount_31 + 1;
            nClampCycleCount_32 := nClampCycleCount_32 + 1;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 3; (* Advance to VISION_3D_FLANGE_GAP_PRESCAN *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 3: VISION_3D_FLANGE_GAP_PRESCAN (Optical Flange Verification)  *)
    (* ==================================================================== *)
    3: (* VISION_3D_FLANGE_GAP_PRESCAN *)
        bStationBusy := TRUE;
        (* Optical Laser Profilometer Triangulation Acquisition *)
        tVisionPreScanDwellTimer := tVisionPreScanDwellTimer + tTaskCycleTime;
        IF tVisionPreScanDwellTimer >= tVisionPreScanDwellLimit THEN
            (* Check Pre-Scan Geometrical Tolerances *)
            IF (rVisionFlangeAngle_deg >= 80.0) AND (rVisionFlangeAngle_deg <= 95.0) AND
               (rVoted_LaserGap_mm >= 0.40) AND (rVoted_LaserGap_mm <= 2.20) THEN
                tVisionPreScanDwellTimer := T#0MS;
                tStateDwellTimer := T#0MS;
                iPackML_State_Current := 4; (* Advance to ROBOT_COOPERATIVE_APPROACH *)
            ELSE
                bStationFault := TRUE;
                tStateDwellTimer := T#0MS;
                iPackML_State_Current := 15; (* Flange geometry out of tolerance *)
            END_IF;
        END_IF;

    (* ==================================================================== *)
    (* STATE 4: ROBOT_COOPERATIVE_APPROACH (Touch-Sensing Contact Detection)*)
    (* ==================================================================== *)
    4: (* ROBOT_COOPERATIVE_APPROACH *)
        bStationBusy := TRUE;
        rRobotFeedrateOverride_Pct := 35.0; (* Creep feedrate during initial approach *)
        (* Detect Roller Physical Contact via Normal Force Sensor Threshold *)
        IF rVoted_RollerForce_kN >= rApproachDetectForce_kN THEN
            rPathDistanceTraveled_mm := 0.0;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 5; (* Advance to PRE_HEMMING_PASS_1 *)
        ELSIF tStateDwellTimer >= T#3000MS THEN
            bStationFault := TRUE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 15; (* Approach contact timeout *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 5: PRE_HEMMING_PASS_1 (45-Deg Flange Roll with Active Force)   *)
    (* ==================================================================== *)
    5: (* PRE_HEMMING_PASS_1 *)
        bStationBusy := TRUE;
        bRollerCoolingSolenoid := TRUE;
        (* Accumulate Linear Tool Travel Along 3D Perimeter Contour *)
        rPathDistanceTraveled_mm := rPathDistanceTraveled_mm +
                                   (rHemmingPathFeedrate_Set * 1000.0 / 60.0) * (rRobotFeedrateOverride_Pct / 100.0) * rScanCycleSeconds;
        (* High-Frequency Normal Force Wrinkling Accumulator *)
        rWrinkling_Energy_Integral := rWrinkling_Energy_Integral + ABS(rVoted_RollerForce_kN - 2.800) * rScanCycleSeconds;
        IF rPathDistanceTraveled_mm >= rTotalPathLength_mm THEN
            bPreHemPassDone := TRUE;
            rPathDistanceTraveled_mm := 0.0;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 6; (* Advance to INTERMEDIATE_SPRINGBACK_OPTICAL_SCAN *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 6: INTERMEDIATE_SPRINGBACK_OPTICAL_SCAN (In-Situ 45-Deg Scan)  *)
    (* ==================================================================== *)
    6: (* INTERMEDIATE_SPRINGBACK_OPTICAL_SCAN *)
        bStationBusy := TRUE;
        rRollerNormalForce_Cmd := 0.0;
        tIntermediateScanDwellTimer := tIntermediateScanDwellTimer + tTaskCycleTime;
        IF tIntermediateScanDwellTimer >= tIntermediateScanDwellLimit THEN
            tIntermediateScanDwellTimer := T#0MS;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 7; (* Advance to FINAL_HEMMING_PASS_2 *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 7: FINAL_HEMMING_PASS_2 (0-Deg Flat Hem with 6.5 kN Normal Load*)
    (* ==================================================================== *)
    7: (* FINAL_HEMMING_PASS_2 *)
        bStationBusy := TRUE;
        bRollerCoolingSolenoid := TRUE;
        (* Accumulate Reverse/Forward Hemming Contour Distance *)
        rPathDistanceTraveled_mm := rPathDistanceTraveled_mm +
                                   (rHemmingPathFeedrate_Set * 1000.0 / 60.0) * (rRobotFeedrateOverride_Pct / 100.0) * rScanCycleSeconds;
        IF rPathDistanceTraveled_mm >= rTotalPathLength_mm THEN
            bFinalHemPassDone := TRUE;
            rPathDistanceTraveled_mm := 0.0;
            nCoiningCornerIndex := 1;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 8; (* Advance to CORNER_MITER_FLANGE_COINING *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 8: CORNER_MITER_FLANGE_COINING (Localized 7.8 kN Coin at Sash) *)
    (* ==================================================================== *)
    8: (* CORNER_MITER_FLANGE_COINING *)
        bStationBusy := TRUE;
        tCoiningDwellTimer := tCoiningDwellTimer + tTaskCycleTime;
        IF tCoiningDwellTimer >= tCoiningDwellLimit THEN
            tCoiningDwellTimer := T#0MS;
            nCoiningCornerIndex := nCoiningCornerIndex + 1;
            IF nCoiningCornerIndex > 4 THEN
                bCoiningPassDone := TRUE;
                tStateDwellTimer := T#0MS;
                iPackML_State_Current := 9; (* Advance to ROOF_DITCH_LASER_SEAM_JOINT_TRACE *)
            END_IF;
        END_IF;

    (* ==================================================================== *)
    (* STATE 9: ROOF_DITCH_LASER_SEAM_JOINT_TRACE (Laser Brazing Inspection)*)
    (* ==================================================================== *)
    9: (* ROOF_DITCH_LASER_SEAM_JOINT_TRACE *)
        bStationBusy := TRUE;
        bLaserBrazingEnable := TRUE;
        rLaserWireFeedRate_Cmd := rSeamBrazingWireFeed_mpm;
        tLaserBrazingDwellTimer := tLaserBrazingDwellTimer + tTaskCycleTime;
        IF tLaserBrazingDwellTimer >= tLaserBrazingDwellLimit THEN
            bLaserBrazingEnable := FALSE;
            rLaserPower_kW_Cmd := 0.0;
            rLaserWireFeedRate_Cmd := 0.0;
            tLaserBrazingDwellTimer := T#0MS;
            bLaserTraceDone := TRUE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 10; (* Advance to POST_HEM_FLANGE_QUALITY_EVALUATION *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 10: POST_HEM_FLANGE_QUALITY_EVALUATION (Metrology Tolerances)  *)
    (* ==================================================================== *)
    10: (* POST_HEM_FLANGE_QUALITY_EVALUATION *)
        bStationBusy := TRUE;
        rQuality_FlushnessDeviation_mm := ABS(rEstimated_FlangeAngle_deg) * 0.0125;
        rQuality_WrinklingWavinessIndex := rWrinkling_Energy_Integral / (rTotalPathLength_mm + 0.001);
        rQuality_SeamLaserGap_mm := rVoted_LaserGap_mm;
        rQuality_CoiningDepth_mm := 0.420;

        (* Evaluate Strict Automotive OEM Quality Gate *)
        IF (rQuality_FlushnessDeviation_mm <= 0.350) AND
           (rQuality_WrinklingWavinessIndex <= 0.085) AND
           (rQuality_SeamLaserGap_mm <= 0.350) THEN
            bPartQualityPass := TRUE;
        ELSE
            bPartQualityPass := FALSE;
        END_IF;
        tStateDwellTimer := T#0MS;
        iPackML_State_Current := 11; (* Advance to ROBOT_RETRACT_TO_HOME *)

    (* ==================================================================== *)
    (* STATE 11: ROBOT_RETRACT_TO_HOME (Synchronized Clearance Trajectory)  *)
    (* ==================================================================== *)
    11: (* ROBOT_RETRACT_TO_HOME *)
        bStationBusy := TRUE;
        rRollerNormalForce_Cmd := 0.0;
        bRollerCoolingSolenoid := FALSE;
        tRetractDwellTimer := tRetractDwellTimer + tTaskCycleTime;
        IF tRetractDwellTimer >= tRetractDwellLimit THEN
            tRetractDwellTimer := T#0MS;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 12; (* Advance to CLAMP_RELEASE_AND_PIN_RETRACT *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 12: CLAMP_RELEASE_AND_PIN_RETRACT (32 Clamps Open, 8 Pins Down)*)
    (* ==================================================================== *)
    12: (* CLAMP_RELEASE_AND_PIN_RETRACT *)
        bStationBusy := TRUE;
        (* Step A: De-energize 32 Clamps and Command Retract/Open *)
        bClampExtend_Cmd_01 := FALSE;
        bClampRetract_Cmd_01 := TRUE;
        IF NOT bClampOpenedSensor_01 THEN
            tClampRetractTimer_01 := tClampRetractTimer_01 + tTaskCycleTime;
            IF tClampRetractTimer_01 >= tClampTimeoutLimit THEN
                bClampRetractFault_01 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_01 := T#0MS;
        END_IF;
        bClampExtend_Cmd_02 := FALSE;
        bClampRetract_Cmd_02 := TRUE;
        IF NOT bClampOpenedSensor_02 THEN
            tClampRetractTimer_02 := tClampRetractTimer_02 + tTaskCycleTime;
            IF tClampRetractTimer_02 >= tClampTimeoutLimit THEN
                bClampRetractFault_02 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_02 := T#0MS;
        END_IF;
        bClampExtend_Cmd_03 := FALSE;
        bClampRetract_Cmd_03 := TRUE;
        IF NOT bClampOpenedSensor_03 THEN
            tClampRetractTimer_03 := tClampRetractTimer_03 + tTaskCycleTime;
            IF tClampRetractTimer_03 >= tClampTimeoutLimit THEN
                bClampRetractFault_03 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_03 := T#0MS;
        END_IF;
        bClampExtend_Cmd_04 := FALSE;
        bClampRetract_Cmd_04 := TRUE;
        IF NOT bClampOpenedSensor_04 THEN
            tClampRetractTimer_04 := tClampRetractTimer_04 + tTaskCycleTime;
            IF tClampRetractTimer_04 >= tClampTimeoutLimit THEN
                bClampRetractFault_04 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_04 := T#0MS;
        END_IF;
        bClampExtend_Cmd_05 := FALSE;
        bClampRetract_Cmd_05 := TRUE;
        IF NOT bClampOpenedSensor_05 THEN
            tClampRetractTimer_05 := tClampRetractTimer_05 + tTaskCycleTime;
            IF tClampRetractTimer_05 >= tClampTimeoutLimit THEN
                bClampRetractFault_05 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_05 := T#0MS;
        END_IF;
        bClampExtend_Cmd_06 := FALSE;
        bClampRetract_Cmd_06 := TRUE;
        IF NOT bClampOpenedSensor_06 THEN
            tClampRetractTimer_06 := tClampRetractTimer_06 + tTaskCycleTime;
            IF tClampRetractTimer_06 >= tClampTimeoutLimit THEN
                bClampRetractFault_06 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_06 := T#0MS;
        END_IF;
        bClampExtend_Cmd_07 := FALSE;
        bClampRetract_Cmd_07 := TRUE;
        IF NOT bClampOpenedSensor_07 THEN
            tClampRetractTimer_07 := tClampRetractTimer_07 + tTaskCycleTime;
            IF tClampRetractTimer_07 >= tClampTimeoutLimit THEN
                bClampRetractFault_07 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_07 := T#0MS;
        END_IF;
        bClampExtend_Cmd_08 := FALSE;
        bClampRetract_Cmd_08 := TRUE;
        IF NOT bClampOpenedSensor_08 THEN
            tClampRetractTimer_08 := tClampRetractTimer_08 + tTaskCycleTime;
            IF tClampRetractTimer_08 >= tClampTimeoutLimit THEN
                bClampRetractFault_08 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_08 := T#0MS;
        END_IF;
        bClampExtend_Cmd_09 := FALSE;
        bClampRetract_Cmd_09 := TRUE;
        IF NOT bClampOpenedSensor_09 THEN
            tClampRetractTimer_09 := tClampRetractTimer_09 + tTaskCycleTime;
            IF tClampRetractTimer_09 >= tClampTimeoutLimit THEN
                bClampRetractFault_09 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_09 := T#0MS;
        END_IF;
        bClampExtend_Cmd_10 := FALSE;
        bClampRetract_Cmd_10 := TRUE;
        IF NOT bClampOpenedSensor_10 THEN
            tClampRetractTimer_10 := tClampRetractTimer_10 + tTaskCycleTime;
            IF tClampRetractTimer_10 >= tClampTimeoutLimit THEN
                bClampRetractFault_10 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_10 := T#0MS;
        END_IF;
        bClampExtend_Cmd_11 := FALSE;
        bClampRetract_Cmd_11 := TRUE;
        IF NOT bClampOpenedSensor_11 THEN
            tClampRetractTimer_11 := tClampRetractTimer_11 + tTaskCycleTime;
            IF tClampRetractTimer_11 >= tClampTimeoutLimit THEN
                bClampRetractFault_11 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_11 := T#0MS;
        END_IF;
        bClampExtend_Cmd_12 := FALSE;
        bClampRetract_Cmd_12 := TRUE;
        IF NOT bClampOpenedSensor_12 THEN
            tClampRetractTimer_12 := tClampRetractTimer_12 + tTaskCycleTime;
            IF tClampRetractTimer_12 >= tClampTimeoutLimit THEN
                bClampRetractFault_12 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_12 := T#0MS;
        END_IF;
        bClampExtend_Cmd_13 := FALSE;
        bClampRetract_Cmd_13 := TRUE;
        IF NOT bClampOpenedSensor_13 THEN
            tClampRetractTimer_13 := tClampRetractTimer_13 + tTaskCycleTime;
            IF tClampRetractTimer_13 >= tClampTimeoutLimit THEN
                bClampRetractFault_13 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_13 := T#0MS;
        END_IF;
        bClampExtend_Cmd_14 := FALSE;
        bClampRetract_Cmd_14 := TRUE;
        IF NOT bClampOpenedSensor_14 THEN
            tClampRetractTimer_14 := tClampRetractTimer_14 + tTaskCycleTime;
            IF tClampRetractTimer_14 >= tClampTimeoutLimit THEN
                bClampRetractFault_14 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_14 := T#0MS;
        END_IF;
        bClampExtend_Cmd_15 := FALSE;
        bClampRetract_Cmd_15 := TRUE;
        IF NOT bClampOpenedSensor_15 THEN
            tClampRetractTimer_15 := tClampRetractTimer_15 + tTaskCycleTime;
            IF tClampRetractTimer_15 >= tClampTimeoutLimit THEN
                bClampRetractFault_15 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_15 := T#0MS;
        END_IF;
        bClampExtend_Cmd_16 := FALSE;
        bClampRetract_Cmd_16 := TRUE;
        IF NOT bClampOpenedSensor_16 THEN
            tClampRetractTimer_16 := tClampRetractTimer_16 + tTaskCycleTime;
            IF tClampRetractTimer_16 >= tClampTimeoutLimit THEN
                bClampRetractFault_16 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_16 := T#0MS;
        END_IF;
        bClampExtend_Cmd_17 := FALSE;
        bClampRetract_Cmd_17 := TRUE;
        IF NOT bClampOpenedSensor_17 THEN
            tClampRetractTimer_17 := tClampRetractTimer_17 + tTaskCycleTime;
            IF tClampRetractTimer_17 >= tClampTimeoutLimit THEN
                bClampRetractFault_17 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_17 := T#0MS;
        END_IF;
        bClampExtend_Cmd_18 := FALSE;
        bClampRetract_Cmd_18 := TRUE;
        IF NOT bClampOpenedSensor_18 THEN
            tClampRetractTimer_18 := tClampRetractTimer_18 + tTaskCycleTime;
            IF tClampRetractTimer_18 >= tClampTimeoutLimit THEN
                bClampRetractFault_18 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_18 := T#0MS;
        END_IF;
        bClampExtend_Cmd_19 := FALSE;
        bClampRetract_Cmd_19 := TRUE;
        IF NOT bClampOpenedSensor_19 THEN
            tClampRetractTimer_19 := tClampRetractTimer_19 + tTaskCycleTime;
            IF tClampRetractTimer_19 >= tClampTimeoutLimit THEN
                bClampRetractFault_19 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_19 := T#0MS;
        END_IF;
        bClampExtend_Cmd_20 := FALSE;
        bClampRetract_Cmd_20 := TRUE;
        IF NOT bClampOpenedSensor_20 THEN
            tClampRetractTimer_20 := tClampRetractTimer_20 + tTaskCycleTime;
            IF tClampRetractTimer_20 >= tClampTimeoutLimit THEN
                bClampRetractFault_20 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_20 := T#0MS;
        END_IF;
        bClampExtend_Cmd_21 := FALSE;
        bClampRetract_Cmd_21 := TRUE;
        IF NOT bClampOpenedSensor_21 THEN
            tClampRetractTimer_21 := tClampRetractTimer_21 + tTaskCycleTime;
            IF tClampRetractTimer_21 >= tClampTimeoutLimit THEN
                bClampRetractFault_21 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_21 := T#0MS;
        END_IF;
        bClampExtend_Cmd_22 := FALSE;
        bClampRetract_Cmd_22 := TRUE;
        IF NOT bClampOpenedSensor_22 THEN
            tClampRetractTimer_22 := tClampRetractTimer_22 + tTaskCycleTime;
            IF tClampRetractTimer_22 >= tClampTimeoutLimit THEN
                bClampRetractFault_22 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_22 := T#0MS;
        END_IF;
        bClampExtend_Cmd_23 := FALSE;
        bClampRetract_Cmd_23 := TRUE;
        IF NOT bClampOpenedSensor_23 THEN
            tClampRetractTimer_23 := tClampRetractTimer_23 + tTaskCycleTime;
            IF tClampRetractTimer_23 >= tClampTimeoutLimit THEN
                bClampRetractFault_23 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_23 := T#0MS;
        END_IF;
        bClampExtend_Cmd_24 := FALSE;
        bClampRetract_Cmd_24 := TRUE;
        IF NOT bClampOpenedSensor_24 THEN
            tClampRetractTimer_24 := tClampRetractTimer_24 + tTaskCycleTime;
            IF tClampRetractTimer_24 >= tClampTimeoutLimit THEN
                bClampRetractFault_24 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_24 := T#0MS;
        END_IF;
        bClampExtend_Cmd_25 := FALSE;
        bClampRetract_Cmd_25 := TRUE;
        IF NOT bClampOpenedSensor_25 THEN
            tClampRetractTimer_25 := tClampRetractTimer_25 + tTaskCycleTime;
            IF tClampRetractTimer_25 >= tClampTimeoutLimit THEN
                bClampRetractFault_25 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_25 := T#0MS;
        END_IF;
        bClampExtend_Cmd_26 := FALSE;
        bClampRetract_Cmd_26 := TRUE;
        IF NOT bClampOpenedSensor_26 THEN
            tClampRetractTimer_26 := tClampRetractTimer_26 + tTaskCycleTime;
            IF tClampRetractTimer_26 >= tClampTimeoutLimit THEN
                bClampRetractFault_26 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_26 := T#0MS;
        END_IF;
        bClampExtend_Cmd_27 := FALSE;
        bClampRetract_Cmd_27 := TRUE;
        IF NOT bClampOpenedSensor_27 THEN
            tClampRetractTimer_27 := tClampRetractTimer_27 + tTaskCycleTime;
            IF tClampRetractTimer_27 >= tClampTimeoutLimit THEN
                bClampRetractFault_27 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_27 := T#0MS;
        END_IF;
        bClampExtend_Cmd_28 := FALSE;
        bClampRetract_Cmd_28 := TRUE;
        IF NOT bClampOpenedSensor_28 THEN
            tClampRetractTimer_28 := tClampRetractTimer_28 + tTaskCycleTime;
            IF tClampRetractTimer_28 >= tClampTimeoutLimit THEN
                bClampRetractFault_28 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_28 := T#0MS;
        END_IF;
        bClampExtend_Cmd_29 := FALSE;
        bClampRetract_Cmd_29 := TRUE;
        IF NOT bClampOpenedSensor_29 THEN
            tClampRetractTimer_29 := tClampRetractTimer_29 + tTaskCycleTime;
            IF tClampRetractTimer_29 >= tClampTimeoutLimit THEN
                bClampRetractFault_29 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_29 := T#0MS;
        END_IF;
        bClampExtend_Cmd_30 := FALSE;
        bClampRetract_Cmd_30 := TRUE;
        IF NOT bClampOpenedSensor_30 THEN
            tClampRetractTimer_30 := tClampRetractTimer_30 + tTaskCycleTime;
            IF tClampRetractTimer_30 >= tClampTimeoutLimit THEN
                bClampRetractFault_30 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_30 := T#0MS;
        END_IF;
        bClampExtend_Cmd_31 := FALSE;
        bClampRetract_Cmd_31 := TRUE;
        IF NOT bClampOpenedSensor_31 THEN
            tClampRetractTimer_31 := tClampRetractTimer_31 + tTaskCycleTime;
            IF tClampRetractTimer_31 >= tClampTimeoutLimit THEN
                bClampRetractFault_31 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_31 := T#0MS;
        END_IF;
        bClampExtend_Cmd_32 := FALSE;
        bClampRetract_Cmd_32 := TRUE;
        IF NOT bClampOpenedSensor_32 THEN
            tClampRetractTimer_32 := tClampRetractTimer_32 + tTaskCycleTime;
            IF tClampRetractTimer_32 >= tClampTimeoutLimit THEN
                bClampRetractFault_32 := TRUE;
            END_IF;
        ELSE
            tClampRetractTimer_32 := T#0MS;
        END_IF;

        bAllClampsConfirmedOpened := bClampOpenedSensor_01 AND bClampOpenedSensor_02 AND bClampOpenedSensor_03 AND bClampOpenedSensor_04 AND bClampOpenedSensor_05 AND bClampOpenedSensor_06 AND bClampOpenedSensor_07 AND bClampOpenedSensor_08 AND bClampOpenedSensor_09 AND bClampOpenedSensor_10 AND bClampOpenedSensor_11 AND bClampOpenedSensor_12 AND bClampOpenedSensor_13 AND bClampOpenedSensor_14 AND bClampOpenedSensor_15 AND bClampOpenedSensor_16 AND bClampOpenedSensor_17 AND bClampOpenedSensor_18 AND bClampOpenedSensor_19 AND bClampOpenedSensor_20 AND bClampOpenedSensor_21 AND bClampOpenedSensor_22 AND bClampOpenedSensor_23 AND bClampOpenedSensor_24 AND bClampOpenedSensor_25 AND bClampOpenedSensor_26 AND bClampOpenedSensor_27 AND bClampOpenedSensor_28 AND bClampOpenedSensor_29 AND bClampOpenedSensor_30 AND bClampOpenedSensor_31 AND bClampOpenedSensor_32;
        (* Step B: Once All 32 Clamps Confirmed Opened, Retract 8 Underbody Pins *)
        IF bAllClampsConfirmedOpened THEN
            bPinLiftExtend_Cmd_01 := FALSE;
            bPinLiftRetract_Cmd_01 := TRUE;
            IF NOT bPinLoweredSensor_01 THEN
                tPinRetractTimer_01 := tPinRetractTimer_01 + tTaskCycleTime;
                IF tPinRetractTimer_01 >= tPinTimeoutLimit THEN
                    bPinRetractFault_01 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_01 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_02 := FALSE;
            bPinLiftRetract_Cmd_02 := TRUE;
            IF NOT bPinLoweredSensor_02 THEN
                tPinRetractTimer_02 := tPinRetractTimer_02 + tTaskCycleTime;
                IF tPinRetractTimer_02 >= tPinTimeoutLimit THEN
                    bPinRetractFault_02 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_02 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_03 := FALSE;
            bPinLiftRetract_Cmd_03 := TRUE;
            IF NOT bPinLoweredSensor_03 THEN
                tPinRetractTimer_03 := tPinRetractTimer_03 + tTaskCycleTime;
                IF tPinRetractTimer_03 >= tPinTimeoutLimit THEN
                    bPinRetractFault_03 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_03 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_04 := FALSE;
            bPinLiftRetract_Cmd_04 := TRUE;
            IF NOT bPinLoweredSensor_04 THEN
                tPinRetractTimer_04 := tPinRetractTimer_04 + tTaskCycleTime;
                IF tPinRetractTimer_04 >= tPinTimeoutLimit THEN
                    bPinRetractFault_04 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_04 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_05 := FALSE;
            bPinLiftRetract_Cmd_05 := TRUE;
            IF NOT bPinLoweredSensor_05 THEN
                tPinRetractTimer_05 := tPinRetractTimer_05 + tTaskCycleTime;
                IF tPinRetractTimer_05 >= tPinTimeoutLimit THEN
                    bPinRetractFault_05 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_05 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_06 := FALSE;
            bPinLiftRetract_Cmd_06 := TRUE;
            IF NOT bPinLoweredSensor_06 THEN
                tPinRetractTimer_06 := tPinRetractTimer_06 + tTaskCycleTime;
                IF tPinRetractTimer_06 >= tPinTimeoutLimit THEN
                    bPinRetractFault_06 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_06 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_07 := FALSE;
            bPinLiftRetract_Cmd_07 := TRUE;
            IF NOT bPinLoweredSensor_07 THEN
                tPinRetractTimer_07 := tPinRetractTimer_07 + tTaskCycleTime;
                IF tPinRetractTimer_07 >= tPinTimeoutLimit THEN
                    bPinRetractFault_07 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_07 := T#0MS;
            END_IF;
            bPinLiftExtend_Cmd_08 := FALSE;
            bPinLiftRetract_Cmd_08 := TRUE;
            IF NOT bPinLoweredSensor_08 THEN
                tPinRetractTimer_08 := tPinRetractTimer_08 + tTaskCycleTime;
                IF tPinRetractTimer_08 >= tPinTimeoutLimit THEN
                    bPinRetractFault_08 := TRUE;
                END_IF;
            ELSE
                tPinRetractTimer_08 := T#0MS;
            END_IF;
        END_IF;

        bAllPinsConfirmedLowered := bPinLoweredSensor_01 AND bPinLoweredSensor_02 AND bPinLoweredSensor_03 AND bPinLoweredSensor_04 AND bPinLoweredSensor_05 AND bPinLoweredSensor_06 AND bPinLoweredSensor_07 AND bPinLoweredSensor_08;
        IF bAllClampsConfirmedOpened AND bAllPinsConfirmedLowered THEN
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 13; (* Advance to TRANSFER_OUTFEED_HANDSHAKE *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 13: TRANSFER_OUTFEED_HANDSHAKE (Line Conveyor Skid Dispatch)   *)
    (* ==================================================================== *)
    13: (* TRANSFER_OUTFEED_HANDSHAKE *)
        bHemmingCycleComplete := TRUE;
        bStationBusy := FALSE;
        tTransferDwellTimer := tTransferDwellTimer + tTaskCycleTime;
        IF tTransferDwellTimer >= tTransferDwellLimit THEN
            tTransferDwellTimer := T#0MS;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 0; (* Return to CLEARED_IDLE *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 14: TOOL_INSPECTION_CALIBRATION (Roller Runout & Tare Tare)    *)
    (* ==================================================================== *)
    14: (* TOOL_INSPECTION_CALIBRATION *)
        bStationBusy := TRUE;
        rRollerNormalForce_Cmd := 0.0;
        tCalibrationDwellTimer := tCalibrationDwellTimer + tTaskCycleTime;
        (* Calibrate auto-tare zero points *)
        rTare_Offset_Force_ChA := rRollerForce_ChA;
        rTare_Offset_Force_ChB := rRollerForce_ChB;
        rTare_Offset_Force_ChC := rRollerForce_ChC;
        IF tCalibrationDwellTimer >= tCalibrationDwellLimit THEN
            tCalibrationDwellTimer := T#0MS;
            bToolInspectionRequired := FALSE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 0; (* Return to CLEARED_IDLE *)
        END_IF;

    (* ==================================================================== *)
    (* STATE 15: PL_E_TOOL_INCURSION_ABORT (Category 4 PL e Emergency Stop)  *)
    (* ==================================================================== *)
    15: (* PL_E_TOOL_INCURSION_ABORT *)
        bStationBusy := FALSE;
        bStationFault := TRUE;
        rRollerNormalForce_Cmd := 0.0;
        rRobotFeedrateOverride_Pct := 0.0;
        rLaserPower_kW_Cmd := 0.0;
        bLaserBrazingEnable := FALSE;
        bRollerCoolingSolenoid := FALSE;
        bFlangeHeaterInductionEnable := FALSE;
        bRobotA_SafeOperatingStop_SOS := TRUE;
        bRobotB_SafeOperatingStop_SOS := TRUE;
        bSafetyDumpValve_Energize := FALSE; (* Dump pneumatic manifold *)
        bSafetyFault_AudibleAlarm := TRUE;
        (* Manual Fault Clear and Reset Handshake *)
        IF bReset AND bSafetyHealthy_Master AND NOT bEmergencyStop_ChA AND NOT bEmergencyStop_ChB THEN
            bStationFault := FALSE;
            bSafetyFault_AudibleAlarm := FALSE;
            bClampExtendFault_01 := FALSE;
            bClampRetractFault_01 := FALSE;
            bClampExtendFault_02 := FALSE;
            bClampRetractFault_02 := FALSE;
            bClampExtendFault_03 := FALSE;
            bClampRetractFault_03 := FALSE;
            bClampExtendFault_04 := FALSE;
            bClampRetractFault_04 := FALSE;
            bClampExtendFault_05 := FALSE;
            bClampRetractFault_05 := FALSE;
            bClampExtendFault_06 := FALSE;
            bClampRetractFault_06 := FALSE;
            bClampExtendFault_07 := FALSE;
            bClampRetractFault_07 := FALSE;
            bClampExtendFault_08 := FALSE;
            bClampRetractFault_08 := FALSE;
            bClampExtendFault_09 := FALSE;
            bClampRetractFault_09 := FALSE;
            bClampExtendFault_10 := FALSE;
            bClampRetractFault_10 := FALSE;
            bClampExtendFault_11 := FALSE;
            bClampRetractFault_11 := FALSE;
            bClampExtendFault_12 := FALSE;
            bClampRetractFault_12 := FALSE;
            bClampExtendFault_13 := FALSE;
            bClampRetractFault_13 := FALSE;
            bClampExtendFault_14 := FALSE;
            bClampRetractFault_14 := FALSE;
            bClampExtendFault_15 := FALSE;
            bClampRetractFault_15 := FALSE;
            bClampExtendFault_16 := FALSE;
            bClampRetractFault_16 := FALSE;
            bClampExtendFault_17 := FALSE;
            bClampRetractFault_17 := FALSE;
            bClampExtendFault_18 := FALSE;
            bClampRetractFault_18 := FALSE;
            bClampExtendFault_19 := FALSE;
            bClampRetractFault_19 := FALSE;
            bClampExtendFault_20 := FALSE;
            bClampRetractFault_20 := FALSE;
            bClampExtendFault_21 := FALSE;
            bClampRetractFault_21 := FALSE;
            bClampExtendFault_22 := FALSE;
            bClampRetractFault_22 := FALSE;
            bClampExtendFault_23 := FALSE;
            bClampRetractFault_23 := FALSE;
            bClampExtendFault_24 := FALSE;
            bClampRetractFault_24 := FALSE;
            bClampExtendFault_25 := FALSE;
            bClampRetractFault_25 := FALSE;
            bClampExtendFault_26 := FALSE;
            bClampRetractFault_26 := FALSE;
            bClampExtendFault_27 := FALSE;
            bClampRetractFault_27 := FALSE;
            bClampExtendFault_28 := FALSE;
            bClampRetractFault_28 := FALSE;
            bClampExtendFault_29 := FALSE;
            bClampRetractFault_29 := FALSE;
            bClampExtendFault_30 := FALSE;
            bClampRetractFault_30 := FALSE;
            bClampExtendFault_31 := FALSE;
            bClampRetractFault_31 := FALSE;
            bClampExtendFault_32 := FALSE;
            bClampRetractFault_32 := FALSE;
            bPinLiftFault_01 := FALSE;
            bPinRetractFault_01 := FALSE;
            bPinLiftFault_02 := FALSE;
            bPinRetractFault_02 := FALSE;
            bPinLiftFault_03 := FALSE;
            bPinRetractFault_03 := FALSE;
            bPinLiftFault_04 := FALSE;
            bPinRetractFault_04 := FALSE;
            bPinLiftFault_05 := FALSE;
            bPinRetractFault_05 := FALSE;
            bPinLiftFault_06 := FALSE;
            bPinRetractFault_06 := FALSE;
            bPinLiftFault_07 := FALSE;
            bPinRetractFault_07 := FALSE;
            bPinLiftFault_08 := FALSE;
            bPinRetractFault_08 := FALSE;
            tStateDwellTimer := T#0MS;
            iPackML_State_Current := 0; (* Reset to CLEARED_IDLE *)
        END_IF;

ELSE
    (* Illegal State Trap -> Immediate Abort *)
    iPackML_State_Current := 15;
END_CASE;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE       *)
(* Tiers: Critical Emergency / High-High (HH), High (H), Low (L), Low-Low (LL), Priority Escalation   *)
(* ==================================================================================================== *)

(* Pre-process Peak Servo Motor Currents across 6 Robot Articulation Axes *)
rRobotA_MaxCurrent_A := MAX(rRobotA_JointCurrent_A1,
                        MAX(rRobotA_JointCurrent_A2,
                        MAX(rRobotA_JointCurrent_A3,
                        MAX(rRobotA_JointCurrent_A4,
                        MAX(rRobotA_JointCurrent_A5, rRobotA_JointCurrent_A6)))));

rRobotB_MaxCurrent_A := MAX(rRobotB_JointCurrent_A1,
                        MAX(rRobotB_JointCurrent_A2,
                        MAX(rRobotB_JointCurrent_A3,
                        MAX(rRobotB_JointCurrent_A4,
                        MAX(rRobotB_JointCurrent_A5, rRobotB_JointCurrent_A6)))));

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: ROLLERFORCE (Normal forming force boundary monitoring) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rVoted_RollerForce_kN >= rLimit_HH_RollerForce THEN
    tDebounceTimer_HH_RollerForce := tDebounceTimer_HH_RollerForce + tTaskCycleTime;
    IF tDebounceTimer_HH_RollerForce >= tAlarmDebounceLimit THEN
        bTrip_HH_RollerForce := TRUE;
    END_IF;
ELSIF rVoted_RollerForce_kN < (rLimit_HH_RollerForce - rDeadband_RollerForce) THEN
    tDebounceTimer_HH_RollerForce := T#0MS;
    IF bAck_HH_RollerForce THEN
        bTrip_HH_RollerForce := FALSE;
        bAck_HH_RollerForce := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rVoted_RollerForce_kN >= rLimit_H_RollerForce THEN
    tDebounceTimer_H_RollerForce := tDebounceTimer_H_RollerForce + tTaskCycleTime;
    IF tDebounceTimer_H_RollerForce >= tAlarmDebounceLimit THEN
        bTrip_H_RollerForce := TRUE;
    END_IF;
ELSIF rVoted_RollerForce_kN < (rLimit_H_RollerForce - rDeadband_RollerForce) THEN
    tDebounceTimer_H_RollerForce := T#0MS;
    IF bAck_H_RollerForce THEN
        bTrip_H_RollerForce := FALSE;
        bAck_H_RollerForce := FALSE;
    END_IF;
END_IF;

(* Low (L) Process Warning with Debounce & Deadband Hysteresis *)
IF rVoted_RollerForce_kN <= rLimit_L_RollerForce THEN
    tDebounceTimer_L_RollerForce := tDebounceTimer_L_RollerForce + tTaskCycleTime;
    IF tDebounceTimer_L_RollerForce >= tAlarmDebounceLimit THEN
        bTrip_L_RollerForce := TRUE;
    END_IF;
ELSIF rVoted_RollerForce_kN > (rLimit_L_RollerForce + rDeadband_RollerForce) THEN
    tDebounceTimer_L_RollerForce := T#0MS;
    IF bAck_L_RollerForce THEN
        bTrip_L_RollerForce := FALSE;
        bAck_L_RollerForce := FALSE;
    END_IF;
END_IF;

(* Low-Low (LL) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rVoted_RollerForce_kN <= rLimit_LL_RollerForce THEN
    tDebounceTimer_LL_RollerForce := tDebounceTimer_LL_RollerForce + tTaskCycleTime;
    IF tDebounceTimer_LL_RollerForce >= tAlarmDebounceLimit THEN
        bTrip_LL_RollerForce := TRUE;
    END_IF;
ELSIF rVoted_RollerForce_kN > (rLimit_LL_RollerForce + rDeadband_RollerForce) THEN
    tDebounceTimer_LL_RollerForce := T#0MS;
    IF bAck_LL_RollerForce THEN
        bTrip_LL_RollerForce := FALSE;
        bAck_LL_RollerForce := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on RollerForce *)
IF (bTrip_HH_RollerForce AND NOT bAck_HH_RollerForce) OR (bTrip_LL_RollerForce AND NOT bAck_LL_RollerForce) THEN
    tEscalationTimer_RollerForce := tEscalationTimer_RollerForce + tTaskCycleTime;
    IF tEscalationTimer_RollerForce >= tAlarmEscalationLimit THEN
        bEscalated_RollerForce := TRUE;
    END_IF;
ELSE
    tEscalationTimer_RollerForce := T#0MS;
    bEscalated_RollerForce := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for RollerForce *)
IF bAckFault THEN
    bAck_HH_RollerForce := TRUE;
    bAck_H_RollerForce := TRUE;
    bAck_L_RollerForce := TRUE;
    bAck_LL_RollerForce := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: FLANGEROLLIN (Flange roll-in edge pull-in defect) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rEstimated_RollIn_mm >= rLimit_HH_FlangeRollIn THEN
    tDebounceTimer_HH_FlangeRollIn := tDebounceTimer_HH_FlangeRollIn + tTaskCycleTime;
    IF tDebounceTimer_HH_FlangeRollIn >= tAlarmDebounceLimit THEN
        bTrip_HH_FlangeRollIn := TRUE;
    END_IF;
ELSIF rEstimated_RollIn_mm < (rLimit_HH_FlangeRollIn - rDeadband_FlangeRollIn) THEN
    tDebounceTimer_HH_FlangeRollIn := T#0MS;
    IF bAck_HH_FlangeRollIn THEN
        bTrip_HH_FlangeRollIn := FALSE;
        bAck_HH_FlangeRollIn := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rEstimated_RollIn_mm >= rLimit_H_FlangeRollIn THEN
    tDebounceTimer_H_FlangeRollIn := tDebounceTimer_H_FlangeRollIn + tTaskCycleTime;
    IF tDebounceTimer_H_FlangeRollIn >= tAlarmDebounceLimit THEN
        bTrip_H_FlangeRollIn := TRUE;
    END_IF;
ELSIF rEstimated_RollIn_mm < (rLimit_H_FlangeRollIn - rDeadband_FlangeRollIn) THEN
    tDebounceTimer_H_FlangeRollIn := T#0MS;
    IF bAck_H_FlangeRollIn THEN
        bTrip_H_FlangeRollIn := FALSE;
        bAck_H_FlangeRollIn := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on FlangeRollIn *)
IF (bTrip_HH_FlangeRollIn AND NOT bAck_HH_FlangeRollIn) OR (bTrip_LL_FlangeRollIn AND NOT bAck_LL_FlangeRollIn) THEN
    tEscalationTimer_FlangeRollIn := tEscalationTimer_FlangeRollIn + tTaskCycleTime;
    IF tEscalationTimer_FlangeRollIn >= tAlarmEscalationLimit THEN
        bEscalated_FlangeRollIn := TRUE;
    END_IF;
ELSE
    tEscalationTimer_FlangeRollIn := T#0MS;
    bEscalated_FlangeRollIn := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for FlangeRollIn *)
IF bAckFault THEN
    bAck_HH_FlangeRollIn := TRUE;
    bAck_H_FlangeRollIn := TRUE;
    bAck_L_FlangeRollIn := TRUE;
    bAck_LL_FlangeRollIn := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: ROBOTTRACKINGLAG (Robot cooperative trajectory tracking error) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rRobotTrackingLag_mm >= rLimit_HH_RobotTrackingLag THEN
    tDebounceTimer_HH_RobotTrackingLag := tDebounceTimer_HH_RobotTrackingLag + tTaskCycleTime;
    IF tDebounceTimer_HH_RobotTrackingLag >= tAlarmDebounceLimit THEN
        bTrip_HH_RobotTrackingLag := TRUE;
    END_IF;
ELSIF rRobotTrackingLag_mm < (rLimit_HH_RobotTrackingLag - rDeadband_RobotTrackingLag) THEN
    tDebounceTimer_HH_RobotTrackingLag := T#0MS;
    IF bAck_HH_RobotTrackingLag THEN
        bTrip_HH_RobotTrackingLag := FALSE;
        bAck_HH_RobotTrackingLag := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rRobotTrackingLag_mm >= rLimit_H_RobotTrackingLag THEN
    tDebounceTimer_H_RobotTrackingLag := tDebounceTimer_H_RobotTrackingLag + tTaskCycleTime;
    IF tDebounceTimer_H_RobotTrackingLag >= tAlarmDebounceLimit THEN
        bTrip_H_RobotTrackingLag := TRUE;
    END_IF;
ELSIF rRobotTrackingLag_mm < (rLimit_H_RobotTrackingLag - rDeadband_RobotTrackingLag) THEN
    tDebounceTimer_H_RobotTrackingLag := T#0MS;
    IF bAck_H_RobotTrackingLag THEN
        bTrip_H_RobotTrackingLag := FALSE;
        bAck_H_RobotTrackingLag := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on RobotTrackingLag *)
IF (bTrip_HH_RobotTrackingLag AND NOT bAck_HH_RobotTrackingLag) OR (bTrip_LL_RobotTrackingLag AND NOT bAck_LL_RobotTrackingLag) THEN
    tEscalationTimer_RobotTrackingLag := tEscalationTimer_RobotTrackingLag + tTaskCycleTime;
    IF tEscalationTimer_RobotTrackingLag >= tAlarmEscalationLimit THEN
        bEscalated_RobotTrackingLag := TRUE;
    END_IF;
ELSE
    tEscalationTimer_RobotTrackingLag := T#0MS;
    bEscalated_RobotTrackingLag := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for RobotTrackingLag *)
IF bAckFault THEN
    bAck_HH_RobotTrackingLag := TRUE;
    bAck_H_RobotTrackingLag := TRUE;
    bAck_L_RobotTrackingLag := TRUE;
    bAck_LL_RobotTrackingLag := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: CLAMPPRESSURE (Framing geo-clamp manifold hydraulic/pneumatic pressure) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rVoted_ClampPressure_bar >= rLimit_HH_ClampPressure THEN
    tDebounceTimer_HH_ClampPressure := tDebounceTimer_HH_ClampPressure + tTaskCycleTime;
    IF tDebounceTimer_HH_ClampPressure >= tAlarmDebounceLimit THEN
        bTrip_HH_ClampPressure := TRUE;
    END_IF;
ELSIF rVoted_ClampPressure_bar < (rLimit_HH_ClampPressure - rDeadband_ClampPressure) THEN
    tDebounceTimer_HH_ClampPressure := T#0MS;
    IF bAck_HH_ClampPressure THEN
        bTrip_HH_ClampPressure := FALSE;
        bAck_HH_ClampPressure := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rVoted_ClampPressure_bar >= rLimit_H_ClampPressure THEN
    tDebounceTimer_H_ClampPressure := tDebounceTimer_H_ClampPressure + tTaskCycleTime;
    IF tDebounceTimer_H_ClampPressure >= tAlarmDebounceLimit THEN
        bTrip_H_ClampPressure := TRUE;
    END_IF;
ELSIF rVoted_ClampPressure_bar < (rLimit_H_ClampPressure - rDeadband_ClampPressure) THEN
    tDebounceTimer_H_ClampPressure := T#0MS;
    IF bAck_H_ClampPressure THEN
        bTrip_H_ClampPressure := FALSE;
        bAck_H_ClampPressure := FALSE;
    END_IF;
END_IF;

(* Low (L) Process Warning with Debounce & Deadband Hysteresis *)
IF rVoted_ClampPressure_bar <= rLimit_L_ClampPressure THEN
    tDebounceTimer_L_ClampPressure := tDebounceTimer_L_ClampPressure + tTaskCycleTime;
    IF tDebounceTimer_L_ClampPressure >= tAlarmDebounceLimit THEN
        bTrip_L_ClampPressure := TRUE;
    END_IF;
ELSIF rVoted_ClampPressure_bar > (rLimit_L_ClampPressure + rDeadband_ClampPressure) THEN
    tDebounceTimer_L_ClampPressure := T#0MS;
    IF bAck_L_ClampPressure THEN
        bTrip_L_ClampPressure := FALSE;
        bAck_L_ClampPressure := FALSE;
    END_IF;
END_IF;

(* Low-Low (LL) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rVoted_ClampPressure_bar <= rLimit_LL_ClampPressure THEN
    tDebounceTimer_LL_ClampPressure := tDebounceTimer_LL_ClampPressure + tTaskCycleTime;
    IF tDebounceTimer_LL_ClampPressure >= tAlarmDebounceLimit THEN
        bTrip_LL_ClampPressure := TRUE;
    END_IF;
ELSIF rVoted_ClampPressure_bar > (rLimit_LL_ClampPressure + rDeadband_ClampPressure) THEN
    tDebounceTimer_LL_ClampPressure := T#0MS;
    IF bAck_LL_ClampPressure THEN
        bTrip_LL_ClampPressure := FALSE;
        bAck_LL_ClampPressure := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on ClampPressure *)
IF (bTrip_HH_ClampPressure AND NOT bAck_HH_ClampPressure) OR (bTrip_LL_ClampPressure AND NOT bAck_LL_ClampPressure) THEN
    tEscalationTimer_ClampPressure := tEscalationTimer_ClampPressure + tTaskCycleTime;
    IF tEscalationTimer_ClampPressure >= tAlarmEscalationLimit THEN
        bEscalated_ClampPressure := TRUE;
    END_IF;
ELSE
    tEscalationTimer_ClampPressure := T#0MS;
    bEscalated_ClampPressure := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for ClampPressure *)
IF bAckFault THEN
    bAck_HH_ClampPressure := TRUE;
    bAck_H_ClampPressure := TRUE;
    bAck_L_ClampPressure := TRUE;
    bAck_LL_ClampPressure := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: SPINDLEVIBRATION (Roller wheel spindle bearing vibration velocity) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rRollerSpindleVibration_RMS >= rLimit_HH_SpindleVibration THEN
    tDebounceTimer_HH_SpindleVibration := tDebounceTimer_HH_SpindleVibration + tTaskCycleTime;
    IF tDebounceTimer_HH_SpindleVibration >= tAlarmDebounceLimit THEN
        bTrip_HH_SpindleVibration := TRUE;
    END_IF;
ELSIF rRollerSpindleVibration_RMS < (rLimit_HH_SpindleVibration - rDeadband_SpindleVibration) THEN
    tDebounceTimer_HH_SpindleVibration := T#0MS;
    IF bAck_HH_SpindleVibration THEN
        bTrip_HH_SpindleVibration := FALSE;
        bAck_HH_SpindleVibration := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rRollerSpindleVibration_RMS >= rLimit_H_SpindleVibration THEN
    tDebounceTimer_H_SpindleVibration := tDebounceTimer_H_SpindleVibration + tTaskCycleTime;
    IF tDebounceTimer_H_SpindleVibration >= tAlarmDebounceLimit THEN
        bTrip_H_SpindleVibration := TRUE;
    END_IF;
ELSIF rRollerSpindleVibration_RMS < (rLimit_H_SpindleVibration - rDeadband_SpindleVibration) THEN
    tDebounceTimer_H_SpindleVibration := T#0MS;
    IF bAck_H_SpindleVibration THEN
        bTrip_H_SpindleVibration := FALSE;
        bAck_H_SpindleVibration := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on SpindleVibration *)
IF (bTrip_HH_SpindleVibration AND NOT bAck_HH_SpindleVibration) OR (bTrip_LL_SpindleVibration AND NOT bAck_LL_SpindleVibration) THEN
    tEscalationTimer_SpindleVibration := tEscalationTimer_SpindleVibration + tTaskCycleTime;
    IF tEscalationTimer_SpindleVibration >= tAlarmEscalationLimit THEN
        bEscalated_SpindleVibration := TRUE;
    END_IF;
ELSE
    tEscalationTimer_SpindleVibration := T#0MS;
    bEscalated_SpindleVibration := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for SpindleVibration *)
IF bAckFault THEN
    bAck_HH_SpindleVibration := TRUE;
    bAck_H_SpindleVibration := TRUE;
    bAck_L_SpindleVibration := TRUE;
    bAck_LL_SpindleVibration := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: SHEETTHICKNESS (Outer sheet metal thickness variation) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rEffectiveThickness_t >= rLimit_HH_SheetThickness THEN
    tDebounceTimer_HH_SheetThickness := tDebounceTimer_HH_SheetThickness + tTaskCycleTime;
    IF tDebounceTimer_HH_SheetThickness >= tAlarmDebounceLimit THEN
        bTrip_HH_SheetThickness := TRUE;
    END_IF;
ELSIF rEffectiveThickness_t < (rLimit_HH_SheetThickness - rDeadband_SheetThickness) THEN
    tDebounceTimer_HH_SheetThickness := T#0MS;
    IF bAck_HH_SheetThickness THEN
        bTrip_HH_SheetThickness := FALSE;
        bAck_HH_SheetThickness := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rEffectiveThickness_t >= rLimit_H_SheetThickness THEN
    tDebounceTimer_H_SheetThickness := tDebounceTimer_H_SheetThickness + tTaskCycleTime;
    IF tDebounceTimer_H_SheetThickness >= tAlarmDebounceLimit THEN
        bTrip_H_SheetThickness := TRUE;
    END_IF;
ELSIF rEffectiveThickness_t < (rLimit_H_SheetThickness - rDeadband_SheetThickness) THEN
    tDebounceTimer_H_SheetThickness := T#0MS;
    IF bAck_H_SheetThickness THEN
        bTrip_H_SheetThickness := FALSE;
        bAck_H_SheetThickness := FALSE;
    END_IF;
END_IF;

(* Low (L) Process Warning with Debounce & Deadband Hysteresis *)
IF rEffectiveThickness_t <= rLimit_L_SheetThickness THEN
    tDebounceTimer_L_SheetThickness := tDebounceTimer_L_SheetThickness + tTaskCycleTime;
    IF tDebounceTimer_L_SheetThickness >= tAlarmDebounceLimit THEN
        bTrip_L_SheetThickness := TRUE;
    END_IF;
ELSIF rEffectiveThickness_t > (rLimit_L_SheetThickness + rDeadband_SheetThickness) THEN
    tDebounceTimer_L_SheetThickness := T#0MS;
    IF bAck_L_SheetThickness THEN
        bTrip_L_SheetThickness := FALSE;
        bAck_L_SheetThickness := FALSE;
    END_IF;
END_IF;

(* Low-Low (LL) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rEffectiveThickness_t <= rLimit_LL_SheetThickness THEN
    tDebounceTimer_LL_SheetThickness := tDebounceTimer_LL_SheetThickness + tTaskCycleTime;
    IF tDebounceTimer_LL_SheetThickness >= tAlarmDebounceLimit THEN
        bTrip_LL_SheetThickness := TRUE;
    END_IF;
ELSIF rEffectiveThickness_t > (rLimit_LL_SheetThickness + rDeadband_SheetThickness) THEN
    tDebounceTimer_LL_SheetThickness := T#0MS;
    IF bAck_LL_SheetThickness THEN
        bTrip_LL_SheetThickness := FALSE;
        bAck_LL_SheetThickness := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on SheetThickness *)
IF (bTrip_HH_SheetThickness AND NOT bAck_HH_SheetThickness) OR (bTrip_LL_SheetThickness AND NOT bAck_LL_SheetThickness) THEN
    tEscalationTimer_SheetThickness := tEscalationTimer_SheetThickness + tTaskCycleTime;
    IF tEscalationTimer_SheetThickness >= tAlarmEscalationLimit THEN
        bEscalated_SheetThickness := TRUE;
    END_IF;
ELSE
    tEscalationTimer_SheetThickness := T#0MS;
    bEscalated_SheetThickness := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for SheetThickness *)
IF bAckFault THEN
    bAck_HH_SheetThickness := TRUE;
    bAck_H_SheetThickness := TRUE;
    bAck_L_SheetThickness := TRUE;
    bAck_LL_SheetThickness := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: LASERBRAZINGGAP (Roof ditch laser brazing joint optical seam gap) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rVoted_LaserGap_mm >= rLimit_HH_LaserBrazingGap THEN
    tDebounceTimer_HH_LaserBrazingGap := tDebounceTimer_HH_LaserBrazingGap + tTaskCycleTime;
    IF tDebounceTimer_HH_LaserBrazingGap >= tAlarmDebounceLimit THEN
        bTrip_HH_LaserBrazingGap := TRUE;
    END_IF;
ELSIF rVoted_LaserGap_mm < (rLimit_HH_LaserBrazingGap - rDeadband_LaserBrazingGap) THEN
    tDebounceTimer_HH_LaserBrazingGap := T#0MS;
    IF bAck_HH_LaserBrazingGap THEN
        bTrip_HH_LaserBrazingGap := FALSE;
        bAck_HH_LaserBrazingGap := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rVoted_LaserGap_mm >= rLimit_H_LaserBrazingGap THEN
    tDebounceTimer_H_LaserBrazingGap := tDebounceTimer_H_LaserBrazingGap + tTaskCycleTime;
    IF tDebounceTimer_H_LaserBrazingGap >= tAlarmDebounceLimit THEN
        bTrip_H_LaserBrazingGap := TRUE;
    END_IF;
ELSIF rVoted_LaserGap_mm < (rLimit_H_LaserBrazingGap - rDeadband_LaserBrazingGap) THEN
    tDebounceTimer_H_LaserBrazingGap := T#0MS;
    IF bAck_H_LaserBrazingGap THEN
        bTrip_H_LaserBrazingGap := FALSE;
        bAck_H_LaserBrazingGap := FALSE;
    END_IF;
END_IF;

(* Low (L) Process Warning with Debounce & Deadband Hysteresis *)
IF rVoted_LaserGap_mm <= rLimit_L_LaserBrazingGap THEN
    tDebounceTimer_L_LaserBrazingGap := tDebounceTimer_L_LaserBrazingGap + tTaskCycleTime;
    IF tDebounceTimer_L_LaserBrazingGap >= tAlarmDebounceLimit THEN
        bTrip_L_LaserBrazingGap := TRUE;
    END_IF;
ELSIF rVoted_LaserGap_mm > (rLimit_L_LaserBrazingGap + rDeadband_LaserBrazingGap) THEN
    tDebounceTimer_L_LaserBrazingGap := T#0MS;
    IF bAck_L_LaserBrazingGap THEN
        bTrip_L_LaserBrazingGap := FALSE;
        bAck_L_LaserBrazingGap := FALSE;
    END_IF;
END_IF;

(* Low-Low (LL) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rVoted_LaserGap_mm <= rLimit_LL_LaserBrazingGap THEN
    tDebounceTimer_LL_LaserBrazingGap := tDebounceTimer_LL_LaserBrazingGap + tTaskCycleTime;
    IF tDebounceTimer_LL_LaserBrazingGap >= tAlarmDebounceLimit THEN
        bTrip_LL_LaserBrazingGap := TRUE;
    END_IF;
ELSIF rVoted_LaserGap_mm > (rLimit_LL_LaserBrazingGap + rDeadband_LaserBrazingGap) THEN
    tDebounceTimer_LL_LaserBrazingGap := T#0MS;
    IF bAck_LL_LaserBrazingGap THEN
        bTrip_LL_LaserBrazingGap := FALSE;
        bAck_LL_LaserBrazingGap := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on LaserBrazingGap *)
IF (bTrip_HH_LaserBrazingGap AND NOT bAck_HH_LaserBrazingGap) OR (bTrip_LL_LaserBrazingGap AND NOT bAck_LL_LaserBrazingGap) THEN
    tEscalationTimer_LaserBrazingGap := tEscalationTimer_LaserBrazingGap + tTaskCycleTime;
    IF tEscalationTimer_LaserBrazingGap >= tAlarmEscalationLimit THEN
        bEscalated_LaserBrazingGap := TRUE;
    END_IF;
ELSE
    tEscalationTimer_LaserBrazingGap := T#0MS;
    bEscalated_LaserBrazingGap := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for LaserBrazingGap *)
IF bAckFault THEN
    bAck_HH_LaserBrazingGap := TRUE;
    bAck_H_LaserBrazingGap := TRUE;
    bAck_L_LaserBrazingGap := TRUE;
    bAck_LL_LaserBrazingGap := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: PIEZOTEMPERATURE (Active dynamic piezo force actuator core temperature) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rPiezoActuatorTemp_degC >= rLimit_HH_PiezoTemperature THEN
    tDebounceTimer_HH_PiezoTemperature := tDebounceTimer_HH_PiezoTemperature + tTaskCycleTime;
    IF tDebounceTimer_HH_PiezoTemperature >= tAlarmDebounceLimit THEN
        bTrip_HH_PiezoTemperature := TRUE;
    END_IF;
ELSIF rPiezoActuatorTemp_degC < (rLimit_HH_PiezoTemperature - rDeadband_PiezoTemperature) THEN
    tDebounceTimer_HH_PiezoTemperature := T#0MS;
    IF bAck_HH_PiezoTemperature THEN
        bTrip_HH_PiezoTemperature := FALSE;
        bAck_HH_PiezoTemperature := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rPiezoActuatorTemp_degC >= rLimit_H_PiezoTemperature THEN
    tDebounceTimer_H_PiezoTemperature := tDebounceTimer_H_PiezoTemperature + tTaskCycleTime;
    IF tDebounceTimer_H_PiezoTemperature >= tAlarmDebounceLimit THEN
        bTrip_H_PiezoTemperature := TRUE;
    END_IF;
ELSIF rPiezoActuatorTemp_degC < (rLimit_H_PiezoTemperature - rDeadband_PiezoTemperature) THEN
    tDebounceTimer_H_PiezoTemperature := T#0MS;
    IF bAck_H_PiezoTemperature THEN
        bTrip_H_PiezoTemperature := FALSE;
        bAck_H_PiezoTemperature := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on PiezoTemperature *)
IF (bTrip_HH_PiezoTemperature AND NOT bAck_HH_PiezoTemperature) OR (bTrip_LL_PiezoTemperature AND NOT bAck_LL_PiezoTemperature) THEN
    tEscalationTimer_PiezoTemperature := tEscalationTimer_PiezoTemperature + tTaskCycleTime;
    IF tEscalationTimer_PiezoTemperature >= tAlarmEscalationLimit THEN
        bEscalated_PiezoTemperature := TRUE;
    END_IF;
ELSE
    tEscalationTimer_PiezoTemperature := T#0MS;
    bEscalated_PiezoTemperature := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for PiezoTemperature *)
IF bAckFault THEN
    bAck_HH_PiezoTemperature := TRUE;
    bAck_H_PiezoTemperature := TRUE;
    bAck_L_PiezoTemperature := TRUE;
    bAck_LL_PiezoTemperature := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: ROBOTA_CURRENT (Lead hemming robot 6-axis servo drive maximum phase current) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rRobotA_MaxCurrent_A >= rLimit_HH_RobotA_Current THEN
    tDebounceTimer_HH_RobotA_Current := tDebounceTimer_HH_RobotA_Current + tTaskCycleTime;
    IF tDebounceTimer_HH_RobotA_Current >= tAlarmDebounceLimit THEN
        bTrip_HH_RobotA_Current := TRUE;
    END_IF;
ELSIF rRobotA_MaxCurrent_A < (rLimit_HH_RobotA_Current - rDeadband_RobotA_Current) THEN
    tDebounceTimer_HH_RobotA_Current := T#0MS;
    IF bAck_HH_RobotA_Current THEN
        bTrip_HH_RobotA_Current := FALSE;
        bAck_HH_RobotA_Current := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rRobotA_MaxCurrent_A >= rLimit_H_RobotA_Current THEN
    tDebounceTimer_H_RobotA_Current := tDebounceTimer_H_RobotA_Current + tTaskCycleTime;
    IF tDebounceTimer_H_RobotA_Current >= tAlarmDebounceLimit THEN
        bTrip_H_RobotA_Current := TRUE;
    END_IF;
ELSIF rRobotA_MaxCurrent_A < (rLimit_H_RobotA_Current - rDeadband_RobotA_Current) THEN
    tDebounceTimer_H_RobotA_Current := T#0MS;
    IF bAck_H_RobotA_Current THEN
        bTrip_H_RobotA_Current := FALSE;
        bAck_H_RobotA_Current := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on RobotA_Current *)
IF (bTrip_HH_RobotA_Current AND NOT bAck_HH_RobotA_Current) OR (bTrip_LL_RobotA_Current AND NOT bAck_LL_RobotA_Current) THEN
    tEscalationTimer_RobotA_Current := tEscalationTimer_RobotA_Current + tTaskCycleTime;
    IF tEscalationTimer_RobotA_Current >= tAlarmEscalationLimit THEN
        bEscalated_RobotA_Current := TRUE;
    END_IF;
ELSE
    tEscalationTimer_RobotA_Current := T#0MS;
    bEscalated_RobotA_Current := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for RobotA_Current *)
IF bAckFault THEN
    bAck_HH_RobotA_Current := TRUE;
    bAck_H_RobotA_Current := TRUE;
    bAck_L_RobotA_Current := TRUE;
    bAck_LL_RobotA_Current := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM CHANNEL: ROBOTB_CURRENT (Follower seam tracking robot 6-axis servo drive current) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)
IF rRobotB_MaxCurrent_A >= rLimit_HH_RobotB_Current THEN
    tDebounceTimer_HH_RobotB_Current := tDebounceTimer_HH_RobotB_Current + tTaskCycleTime;
    IF tDebounceTimer_HH_RobotB_Current >= tAlarmDebounceLimit THEN
        bTrip_HH_RobotB_Current := TRUE;
    END_IF;
ELSIF rRobotB_MaxCurrent_A < (rLimit_HH_RobotB_Current - rDeadband_RobotB_Current) THEN
    tDebounceTimer_HH_RobotB_Current := T#0MS;
    IF bAck_HH_RobotB_Current THEN
        bTrip_HH_RobotB_Current := FALSE;
        bAck_HH_RobotB_Current := FALSE;
    END_IF;
END_IF;

(* High (H) Process Warning with Debounce & Deadband Hysteresis *)
IF rRobotB_MaxCurrent_A >= rLimit_H_RobotB_Current THEN
    tDebounceTimer_H_RobotB_Current := tDebounceTimer_H_RobotB_Current + tTaskCycleTime;
    IF tDebounceTimer_H_RobotB_Current >= tAlarmDebounceLimit THEN
        bTrip_H_RobotB_Current := TRUE;
    END_IF;
ELSIF rRobotB_MaxCurrent_A < (rLimit_H_RobotB_Current - rDeadband_RobotB_Current) THEN
    tDebounceTimer_H_RobotB_Current := T#0MS;
    IF bAck_H_RobotB_Current THEN
        bTrip_H_RobotB_Current := FALSE;
        bAck_H_RobotB_Current := FALSE;
    END_IF;
END_IF;

(* Priority Escalation Timer for Unacknowledged Alarms on RobotB_Current *)
IF (bTrip_HH_RobotB_Current AND NOT bAck_HH_RobotB_Current) OR (bTrip_LL_RobotB_Current AND NOT bAck_LL_RobotB_Current) THEN
    tEscalationTimer_RobotB_Current := tEscalationTimer_RobotB_Current + tTaskCycleTime;
    IF tEscalationTimer_RobotB_Current >= tAlarmEscalationLimit THEN
        bEscalated_RobotB_Current := TRUE;
    END_IF;
ELSE
    tEscalationTimer_RobotB_Current := T#0MS;
    bEscalated_RobotB_Current := FALSE;
END_IF;

(* Operator Pushbutton Alarm Acknowledgment Latch for RobotB_Current *)
IF bAckFault THEN
    bAck_HH_RobotB_Current := TRUE;
    bAck_H_RobotB_Current := TRUE;
    bAck_L_RobotB_Current := TRUE;
    bAck_LL_RobotB_Current := TRUE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* Dual-Channel Cross-Monitoring, Discrepancy Fault Latches, Monitored Dump Valve & STO / SOS Controls  *)
(* ==================================================================================================== *)

(* Dynamic Test Pulse Generator for Cross-Circuit Detection *)
tSafetyPulseTimer := tSafetyPulseTimer + tTaskCycleTime;
IF tSafetyPulseTimer >= T#200MS THEN
    tSafetyPulseTimer := T#0MS;
    bTestPulse_A := NOT bTestPulse_A;
    bTestPulse_B := NOT bTestPulse_B;
END_IF;

(* --- Circuit 1: Dual-Channel Emergency Stop Monitoring --- *)
IF bEmergencyStop_ChA <> bEmergencyStop_ChB THEN
    tDiscrepancy_EStop := tDiscrepancy_EStop + tTaskCycleTime;
    IF tDiscrepancy_EStop >= tSafetyDiscrepancyLimit THEN
        bSafetyCrossFault_EStop := TRUE;
    END_IF;
ELSE
    tDiscrepancy_EStop := T#0MS;
END_IF;
bEStopHealthy := bEmergencyStop_ChA AND bEmergencyStop_ChB AND NOT bSafetyCrossFault_EStop;

(* --- Circuit 2: Dual-Channel Perimeter Safety Gates Monitoring --- *)
IF bSafetyGate_ChA <> bSafetyGate_ChB THEN
    tDiscrepancy_Gate := tDiscrepancy_Gate + tTaskCycleTime;
    IF tDiscrepancy_Gate >= tSafetyDiscrepancyLimit THEN
        bSafetyCrossFault_Gate := TRUE;
    END_IF;
ELSE
    tDiscrepancy_Gate := T#0MS;
END_IF;
bSafetyGatesHealthy := bSafetyGate_ChA AND bSafetyGate_ChB AND NOT bSafetyCrossFault_Gate;

(* --- Circuit 3: Dual-Channel Optical Safety Light Curtain with Skid Muting --- *)
IF bLightCurtain_ChA <> bLightCurtain_ChB THEN
    tDiscrepancy_Curtain := tDiscrepancy_Curtain + tTaskCycleTime;
    IF tDiscrepancy_Curtain >= tSafetyDiscrepancyLimit THEN
        bSafetyCrossFault_Curtain := TRUE;
    END_IF;
ELSE
    tDiscrepancy_Curtain := T#0MS;
END_IF;
(* Muting logic: Valid entry muting sensors override light curtain trip during skid transfer *)
bLightCurtainHealthy := (bLightCurtain_ChA AND bLightCurtain_ChB AND NOT bSafetyCrossFault_Curtain) OR (bMutingSensor1 AND bMutingSensor2);

(* --- Circuit 4: Monitored Pneumatic Safety Dump Valve Spool Feedback --- *)
IF bSafetyDumpValve_Energize THEN
    IF NOT bSafetyDumpValveSpool_Feedback THEN
        tDumpValveSpoolTravelTimer := tDumpValveSpoolTravelTimer + tTaskCycleTime;
        IF tDumpValveSpoolTravelTimer >= tDumpValveShiftLimit THEN
            bDumpValveSpoolStuckFault := TRUE;
        END_IF;
    ELSE
        tDumpValveSpoolTravelTimer := T#0MS;
    END_IF;
ELSE
    IF bSafetyDumpValveSpool_Feedback THEN
        tDumpValveSpoolTravelTimer := tDumpValveSpoolTravelTimer + tTaskCycleTime;
        IF tDumpValveSpoolTravelTimer >= tDumpValveShiftLimit THEN
            bDumpValveSpoolStuckFault := TRUE;
        END_IF;
    ELSE
        tDumpValveSpoolTravelTimer := T#0MS;
    END_IF;
END_IF;
bDumpValveSpoolHealthy := NOT bDumpValveSpoolStuckFault;

(* Master Aggregated ISO 13849-1 Category 4 Safety State *)
bSafetyHealthy_Master := bEStopHealthy AND
                         bSafetyGatesHealthy AND
                         bLightCurtainHealthy AND
                         bDumpValveSpoolHealthy AND
                         bRobotA_SafetyFeedback AND
                         bRobotB_SafetyFeedback;

(* Fail-Safe Shutdown Action & Reset Handshake Execution *)
IF NOT bSafetyHealthy_Master THEN
    bRobotA_SafeStop_STO := TRUE;
    bRobotB_SafeStop_STO := TRUE;
    bRobotA_SafeOperatingStop_SOS := TRUE;
    bRobotB_SafeOperatingStop_SOS := TRUE;
    bSafetyDumpValve_Energize := FALSE;
    bSafetyZoneClear_Lamp := FALSE;
    bSafetyFault_AudibleAlarm := TRUE;
    iPackML_State_Current := 15; (* Force immediate emergency safe abort *)
ELSE
    (* Monitored Rising-Edge Reset Sequence *)
    IF bReset AND NOT bResetPush_Prev THEN
        bResetPush_RisingEdge := TRUE;
    ELSE
        bResetPush_RisingEdge := FALSE;
    END_IF;
    bResetPush_Prev := bReset;

    IF bResetPush_RisingEdge THEN
        bSafetyCrossFault_EStop := FALSE;
        bSafetyCrossFault_Gate := FALSE;
        bSafetyCrossFault_Curtain := FALSE;
        bDumpValveSpoolStuckFault := FALSE;
        bRobotA_SafeStop_STO := FALSE;
        bRobotB_SafeStop_STO := FALSE;
        bRobotA_SafeOperatingStop_SOS := FALSE;
        bRobotB_SafeOperatingStop_SOS := FALSE;
        bSafetyDumpValve_Energize := TRUE;
        bSafetyZoneClear_Lamp := TRUE;
        bSafetyFault_AudibleAlarm := FALSE;
    END_IF;
END_IF;

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)
(* Registers: dwStatusWord1..4, dwAlarmWord1..8, Clamp and Pin Bitfield Diagnostic Arrays             *)
(* ==================================================================================================== *)

(* --- Register 1: dwStatusWord1 (Operational State & Production Handshakes) --- *)
dwStatusWord1 := 16#00000000;
IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0 *)
IF bManualMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1 *)
IF bStationBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2 *)
IF bHemmingCycleComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3 *)
IF bSkidInPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4 *)
IF bVehicleBodyPresent THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5 *)
IF bAllPinsConfirmedRaised THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6 *)
IF bAllClampsConfirmedClosed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7 *)
IF bPreHemPassDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8 *)
IF bFinalHemPassDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9 *)
IF bCoiningPassDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10 *)
IF bLaserTraceDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11 *)
IF bLaserBrazingEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12 *)
IF bRollerCoolingSolenoid THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13 *)
IF bFlangeHeaterInductionEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF; (* Bit 14 *)
IF bToolInspectionRequired THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF; (* Bit 15 *)
dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(iPackML_State_Current AND 16#FF), 16); (* Bits 16..23: PackML State *)
IF bStationFault THEN dwStatusWord1 := dwStatusWord1 OR 16#01000000; END_IF; (* Bit 24 *)

(* --- Register 2: dwStatusWord2 (TMR Sensor Subsystem Health & Drift Flags) --- *)
dwStatusWord2 := 16#00000000;
IF bTMR_Force_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0 *)
IF bTMR_Force_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1 *)
IF bTMR_Force_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2 *)
IF bTMR_Force_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3 *)
IF bTMR_TCP_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4 *)
IF bTMR_TCP_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5 *)
IF bTMR_TCP_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF; (* Bit 6 *)
IF bTMR_TCP_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF; (* Bit 7 *)
IF bTMR_Clamp_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF; (* Bit 8 *)
IF bTMR_Clamp_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF; (* Bit 9 *)
IF bTMR_Clamp_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF; (* Bit 10 *)
IF bTMR_Clamp_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF; (* Bit 11 *)
IF bTMR_Laser_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF; (* Bit 12 *)
IF bTMR_Laser_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF; (* Bit 13 *)
IF bTMR_Laser_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF; (* Bit 14 *)
IF bTMR_Laser_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF; (* Bit 15 *)
IF bDriftFault_Force_A THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF; (* Bit 16 *)
IF bDriftFault_Force_B THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF; (* Bit 17 *)
IF bDriftFault_Force_C THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF; (* Bit 18 *)
IF bDriftFault_TCP_A THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF; (* Bit 19 *)
IF bDriftFault_TCP_B THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF; (* Bit 20 *)
IF bDriftFault_TCP_C THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF; (* Bit 21 *)
IF bDriftFault_Clamp_A THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF; (* Bit 22 *)
IF bDriftFault_Clamp_B THEN dwStatusWord2 := dwStatusWord2 OR 16#00800000; END_IF; (* Bit 23 *)
IF bDriftFault_Clamp_C THEN dwStatusWord2 := dwStatusWord2 OR 16#01000000; END_IF; (* Bit 24 *)
IF bDriftFault_Laser_A THEN dwStatusWord2 := dwStatusWord2 OR 16#02000000; END_IF; (* Bit 25 *)
IF bDriftFault_Laser_B THEN dwStatusWord2 := dwStatusWord2 OR 16#04000000; END_IF; (* Bit 26 *)
IF bDriftFault_Laser_C THEN dwStatusWord2 := dwStatusWord2 OR 16#08000000; END_IF; (* Bit 27 *)

(* --- Register 3: dwStatusWord3 (ISO 13849-1 Cat 4 / PL e Functional Safety) --- *)
dwStatusWord3 := 16#00000000;
IF bSafetyHealthy_Master THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0 *)
IF bEStopHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1 *)
IF bSafetyGatesHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2 *)
IF bLightCurtainHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3 *)
IF bDumpValveSpoolHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4 *)
IF bSafetyDumpValve_Energize THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5 *)
IF bRobotA_SafeStop_STO THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF; (* Bit 6 *)
IF bRobotB_SafeStop_STO THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF; (* Bit 7 *)
IF bRobotA_SafeOperatingStop_SOS THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF; (* Bit 8 *)
IF bRobotB_SafeOperatingStop_SOS THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF; (* Bit 9 *)
IF bSafetyCrossFault_EStop THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF; (* Bit 10 *)
IF bSafetyCrossFault_Gate THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF; (* Bit 11 *)
IF bSafetyCrossFault_Curtain THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF; (* Bit 12 *)
IF bDumpValveSpoolStuckFault THEN dwStatusWord3 := dwStatusWord3 OR 16#00002000; END_IF; (* Bit 13 *)
IF bMutingSensor1 THEN dwStatusWord3 := dwStatusWord3 OR 16#00004000; END_IF; (* Bit 14 *)
IF bMutingSensor2 THEN dwStatusWord3 := dwStatusWord3 OR 16#00008000; END_IF; (* Bit 15 *)

(* --- Register 4: dwStatusWord4 (Finished BIW Geometrical Quality Gate) --- *)
dwStatusWord4 := 16#00000000;
IF bPartQualityPass THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0 *)
IF (rQuality_FlushnessDeviation_mm <= 0.350) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1 *)
IF (rQuality_WrinklingWavinessIndex <= 0.085) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2 *)
IF (rQuality_SeamLaserGap_mm <= 0.350) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3 *)
IF (rQuality_CoiningDepth_mm >= 0.350) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4 *)

(* --- Register 5: dwAlarmWord1 (ISA-18.2 Critical Emergency & High-High Trips) --- *)
dwAlarmWord1 := 16#00000000;
IF bTrip_HH_RollerForce THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 0); END_IF; (* Bit 0: HH RollerForce *)
IF bTrip_HH_FlangeRollIn THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 1); END_IF; (* Bit 1: HH FlangeRollIn *)
IF bTrip_HH_RobotTrackingLag THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 2); END_IF; (* Bit 2: HH RobotTrackingLag *)
IF bTrip_HH_ClampPressure THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 3); END_IF; (* Bit 3: HH ClampPressure *)
IF bTrip_HH_SpindleVibration THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 4); END_IF; (* Bit 4: HH SpindleVibration *)
IF bTrip_HH_SheetThickness THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 5); END_IF; (* Bit 5: HH SheetThickness *)
IF bTrip_HH_LaserBrazingGap THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 6); END_IF; (* Bit 6: HH LaserBrazingGap *)
IF bTrip_HH_PiezoTemperature THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 7); END_IF; (* Bit 7: HH PiezoTemperature *)
IF bTrip_HH_RobotA_Current THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 8); END_IF; (* Bit 8: HH RobotA_Current *)
IF bTrip_HH_RobotB_Current THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 9); END_IF; (* Bit 9: HH RobotB_Current *)

(* --- Register 6: dwAlarmWord2 (ISA-18.2 High Process Boundary Warnings) --- *)
dwAlarmWord2 := 16#00000000;
IF bTrip_H_RollerForce THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 0); END_IF; (* Bit 0: H RollerForce *)
IF bTrip_H_FlangeRollIn THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 1); END_IF; (* Bit 1: H FlangeRollIn *)
IF bTrip_H_RobotTrackingLag THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 2); END_IF; (* Bit 2: H RobotTrackingLag *)
IF bTrip_H_ClampPressure THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 3); END_IF; (* Bit 3: H ClampPressure *)
IF bTrip_H_SpindleVibration THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 4); END_IF; (* Bit 4: H SpindleVibration *)
IF bTrip_H_SheetThickness THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 5); END_IF; (* Bit 5: H SheetThickness *)
IF bTrip_H_LaserBrazingGap THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 6); END_IF; (* Bit 6: H LaserBrazingGap *)
IF bTrip_H_PiezoTemperature THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 7); END_IF; (* Bit 7: H PiezoTemperature *)
IF bTrip_H_RobotA_Current THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 8); END_IF; (* Bit 8: H RobotA_Current *)
IF bTrip_H_RobotB_Current THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 9); END_IF; (* Bit 9: H RobotB_Current *)

(* --- Register 7: dwAlarmWord3 (ISA-18.2 Low Process Boundary Warnings) --- *)
dwAlarmWord3 := 16#00000000;
IF bTrip_L_RollerForce THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 0); END_IF; (* Bit 0: L RollerForce *)
IF bTrip_L_FlangeRollIn THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 1); END_IF; (* Bit 1: L FlangeRollIn *)
IF bTrip_L_RobotTrackingLag THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 2); END_IF; (* Bit 2: L RobotTrackingLag *)
IF bTrip_L_ClampPressure THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 3); END_IF; (* Bit 3: L ClampPressure *)
IF bTrip_L_SpindleVibration THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 4); END_IF; (* Bit 4: L SpindleVibration *)
IF bTrip_L_SheetThickness THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 5); END_IF; (* Bit 5: L SheetThickness *)
IF bTrip_L_LaserBrazingGap THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 6); END_IF; (* Bit 6: L LaserBrazingGap *)
IF bTrip_L_PiezoTemperature THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 7); END_IF; (* Bit 7: L PiezoTemperature *)
IF bTrip_L_RobotA_Current THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 8); END_IF; (* Bit 8: L RobotA_Current *)
IF bTrip_L_RobotB_Current THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 9); END_IF; (* Bit 9: L RobotB_Current *)

(* --- Register 8: dwAlarmWord4 (ISA-18.2 Low-Low Critical Process Trips) --- *)
dwAlarmWord4 := 16#00000000;
IF bTrip_LL_RollerForce THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 0); END_IF; (* Bit 0: LL RollerForce *)
IF bTrip_LL_FlangeRollIn THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 1); END_IF; (* Bit 1: LL FlangeRollIn *)
IF bTrip_LL_RobotTrackingLag THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 2); END_IF; (* Bit 2: LL RobotTrackingLag *)
IF bTrip_LL_ClampPressure THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 3); END_IF; (* Bit 3: LL ClampPressure *)
IF bTrip_LL_SpindleVibration THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 4); END_IF; (* Bit 4: LL SpindleVibration *)
IF bTrip_LL_SheetThickness THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 5); END_IF; (* Bit 5: LL SheetThickness *)
IF bTrip_LL_LaserBrazingGap THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 6); END_IF; (* Bit 6: LL LaserBrazingGap *)
IF bTrip_LL_PiezoTemperature THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 7); END_IF; (* Bit 7: LL PiezoTemperature *)
IF bTrip_LL_RobotA_Current THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 8); END_IF; (* Bit 8: LL RobotA_Current *)
IF bTrip_LL_RobotB_Current THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 9); END_IF; (* Bit 9: LL RobotB_Current *)

(* --- Register 9: dwAlarmWord5 (ISA-18.2 Priority Escalation Flags) --- *)
dwAlarmWord5 := 16#00000000;
IF bEscalated_RollerForce THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 0); END_IF; (* Bit 0: Escalated RollerForce *)
IF bEscalated_FlangeRollIn THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 1); END_IF; (* Bit 1: Escalated FlangeRollIn *)
IF bEscalated_RobotTrackingLag THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 2); END_IF; (* Bit 2: Escalated RobotTrackingLag *)
IF bEscalated_ClampPressure THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 3); END_IF; (* Bit 3: Escalated ClampPressure *)
IF bEscalated_SpindleVibration THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 4); END_IF; (* Bit 4: Escalated SpindleVibration *)
IF bEscalated_SheetThickness THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 5); END_IF; (* Bit 5: Escalated SheetThickness *)
IF bEscalated_LaserBrazingGap THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 6); END_IF; (* Bit 6: Escalated LaserBrazingGap *)
IF bEscalated_PiezoTemperature THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 7); END_IF; (* Bit 7: Escalated PiezoTemperature *)
IF bEscalated_RobotA_Current THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 8); END_IF; (* Bit 8: Escalated RobotA_Current *)
IF bEscalated_RobotB_Current THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 9); END_IF; (* Bit 9: Escalated RobotB_Current *)

(* --- Register 10: dwAlarmWord6 (ISO 13849-1 Hardware Safety Faults) --- *)
dwAlarmWord6 := 16#00000000;
IF bSafetyCrossFault_EStop THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF bSafetyCrossFault_Gate THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF bSafetyCrossFault_Curtain THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF bDumpValveSpoolStuckFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;

(* --- Register 11: dwAlarmWord7 (32 Pneumatic Geo-Clamp Actuation Faults) --- *)
dwAlarmWord7 := 16#00000000;
IF bClampExtendFault_01 OR bClampRetractFault_01 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 0); END_IF;
IF bClampExtendFault_02 OR bClampRetractFault_02 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 1); END_IF;
IF bClampExtendFault_03 OR bClampRetractFault_03 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 2); END_IF;
IF bClampExtendFault_04 OR bClampRetractFault_04 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 3); END_IF;
IF bClampExtendFault_05 OR bClampRetractFault_05 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 4); END_IF;
IF bClampExtendFault_06 OR bClampRetractFault_06 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 5); END_IF;
IF bClampExtendFault_07 OR bClampRetractFault_07 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 6); END_IF;
IF bClampExtendFault_08 OR bClampRetractFault_08 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 7); END_IF;
IF bClampExtendFault_09 OR bClampRetractFault_09 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 8); END_IF;
IF bClampExtendFault_10 OR bClampRetractFault_10 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 9); END_IF;
IF bClampExtendFault_11 OR bClampRetractFault_11 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 10); END_IF;
IF bClampExtendFault_12 OR bClampRetractFault_12 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 11); END_IF;
IF bClampExtendFault_13 OR bClampRetractFault_13 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 12); END_IF;
IF bClampExtendFault_14 OR bClampRetractFault_14 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 13); END_IF;
IF bClampExtendFault_15 OR bClampRetractFault_15 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 14); END_IF;
IF bClampExtendFault_16 OR bClampRetractFault_16 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 15); END_IF;
IF bClampExtendFault_17 OR bClampRetractFault_17 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 16); END_IF;
IF bClampExtendFault_18 OR bClampRetractFault_18 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 17); END_IF;
IF bClampExtendFault_19 OR bClampRetractFault_19 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 18); END_IF;
IF bClampExtendFault_20 OR bClampRetractFault_20 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 19); END_IF;
IF bClampExtendFault_21 OR bClampRetractFault_21 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 20); END_IF;
IF bClampExtendFault_22 OR bClampRetractFault_22 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 21); END_IF;
IF bClampExtendFault_23 OR bClampRetractFault_23 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 22); END_IF;
IF bClampExtendFault_24 OR bClampRetractFault_24 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 23); END_IF;
IF bClampExtendFault_25 OR bClampRetractFault_25 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 24); END_IF;
IF bClampExtendFault_26 OR bClampRetractFault_26 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 25); END_IF;
IF bClampExtendFault_27 OR bClampRetractFault_27 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 26); END_IF;
IF bClampExtendFault_28 OR bClampRetractFault_28 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 27); END_IF;
IF bClampExtendFault_29 OR bClampRetractFault_29 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 28); END_IF;
IF bClampExtendFault_30 OR bClampRetractFault_30 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 29); END_IF;
IF bClampExtendFault_31 OR bClampRetractFault_31 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 30); END_IF;
IF bClampExtendFault_32 OR bClampRetractFault_32 THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, 31); END_IF;

(* --- Register 12: dwAlarmWord8 (8 Pin Faults & Tool Calibration) --- *)
dwAlarmWord8 := 16#00000000;
IF bPinLiftFault_01 OR bPinRetractFault_01 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 0); END_IF;
IF bPinLiftFault_02 OR bPinRetractFault_02 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 1); END_IF;
IF bPinLiftFault_03 OR bPinRetractFault_03 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 2); END_IF;
IF bPinLiftFault_04 OR bPinRetractFault_04 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 3); END_IF;
IF bPinLiftFault_05 OR bPinRetractFault_05 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 4); END_IF;
IF bPinLiftFault_06 OR bPinRetractFault_06 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 5); END_IF;
IF bPinLiftFault_07 OR bPinRetractFault_07 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 6); END_IF;
IF bPinLiftFault_08 OR bPinRetractFault_08 THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, 7); END_IF;
IF bToolInspectionRequired THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; END_IF;

(* --- 32-Bit Word Packing for 32 Clamps Position Feedback Arrays --- *)
dwClampClosedWord_1_32 := 16#00000000;
dwClampOpenedWord_1_32 := 16#00000000;
dwClampFaultWord_1_32 := 16#00000000;
IF bClampClosedSensor_01 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 0); END_IF;
IF bClampOpenedSensor_01 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 0); END_IF;
IF bClampExtendFault_01 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 0); END_IF;
IF bClampClosedSensor_02 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 1); END_IF;
IF bClampOpenedSensor_02 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 1); END_IF;
IF bClampExtendFault_02 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 1); END_IF;
IF bClampClosedSensor_03 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 2); END_IF;
IF bClampOpenedSensor_03 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 2); END_IF;
IF bClampExtendFault_03 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 2); END_IF;
IF bClampClosedSensor_04 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 3); END_IF;
IF bClampOpenedSensor_04 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 3); END_IF;
IF bClampExtendFault_04 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 3); END_IF;
IF bClampClosedSensor_05 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 4); END_IF;
IF bClampOpenedSensor_05 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 4); END_IF;
IF bClampExtendFault_05 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 4); END_IF;
IF bClampClosedSensor_06 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 5); END_IF;
IF bClampOpenedSensor_06 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 5); END_IF;
IF bClampExtendFault_06 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 5); END_IF;
IF bClampClosedSensor_07 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 6); END_IF;
IF bClampOpenedSensor_07 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 6); END_IF;
IF bClampExtendFault_07 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 6); END_IF;
IF bClampClosedSensor_08 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 7); END_IF;
IF bClampOpenedSensor_08 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 7); END_IF;
IF bClampExtendFault_08 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 7); END_IF;
IF bClampClosedSensor_09 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 8); END_IF;
IF bClampOpenedSensor_09 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 8); END_IF;
IF bClampExtendFault_09 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 8); END_IF;
IF bClampClosedSensor_10 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 9); END_IF;
IF bClampOpenedSensor_10 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 9); END_IF;
IF bClampExtendFault_10 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 9); END_IF;
IF bClampClosedSensor_11 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 10); END_IF;
IF bClampOpenedSensor_11 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 10); END_IF;
IF bClampExtendFault_11 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 10); END_IF;
IF bClampClosedSensor_12 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 11); END_IF;
IF bClampOpenedSensor_12 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 11); END_IF;
IF bClampExtendFault_12 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 11); END_IF;
IF bClampClosedSensor_13 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 12); END_IF;
IF bClampOpenedSensor_13 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 12); END_IF;
IF bClampExtendFault_13 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 12); END_IF;
IF bClampClosedSensor_14 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 13); END_IF;
IF bClampOpenedSensor_14 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 13); END_IF;
IF bClampExtendFault_14 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 13); END_IF;
IF bClampClosedSensor_15 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 14); END_IF;
IF bClampOpenedSensor_15 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 14); END_IF;
IF bClampExtendFault_15 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 14); END_IF;
IF bClampClosedSensor_16 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 15); END_IF;
IF bClampOpenedSensor_16 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 15); END_IF;
IF bClampExtendFault_16 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 15); END_IF;
IF bClampClosedSensor_17 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 16); END_IF;
IF bClampOpenedSensor_17 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 16); END_IF;
IF bClampExtendFault_17 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 16); END_IF;
IF bClampClosedSensor_18 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 17); END_IF;
IF bClampOpenedSensor_18 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 17); END_IF;
IF bClampExtendFault_18 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 17); END_IF;
IF bClampClosedSensor_19 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 18); END_IF;
IF bClampOpenedSensor_19 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 18); END_IF;
IF bClampExtendFault_19 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 18); END_IF;
IF bClampClosedSensor_20 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 19); END_IF;
IF bClampOpenedSensor_20 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 19); END_IF;
IF bClampExtendFault_20 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 19); END_IF;
IF bClampClosedSensor_21 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 20); END_IF;
IF bClampOpenedSensor_21 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 20); END_IF;
IF bClampExtendFault_21 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 20); END_IF;
IF bClampClosedSensor_22 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 21); END_IF;
IF bClampOpenedSensor_22 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 21); END_IF;
IF bClampExtendFault_22 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 21); END_IF;
IF bClampClosedSensor_23 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 22); END_IF;
IF bClampOpenedSensor_23 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 22); END_IF;
IF bClampExtendFault_23 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 22); END_IF;
IF bClampClosedSensor_24 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 23); END_IF;
IF bClampOpenedSensor_24 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 23); END_IF;
IF bClampExtendFault_24 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 23); END_IF;
IF bClampClosedSensor_25 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 24); END_IF;
IF bClampOpenedSensor_25 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 24); END_IF;
IF bClampExtendFault_25 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 24); END_IF;
IF bClampClosedSensor_26 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 25); END_IF;
IF bClampOpenedSensor_26 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 25); END_IF;
IF bClampExtendFault_26 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 25); END_IF;
IF bClampClosedSensor_27 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 26); END_IF;
IF bClampOpenedSensor_27 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 26); END_IF;
IF bClampExtendFault_27 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 26); END_IF;
IF bClampClosedSensor_28 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 27); END_IF;
IF bClampOpenedSensor_28 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 27); END_IF;
IF bClampExtendFault_28 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 27); END_IF;
IF bClampClosedSensor_29 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 28); END_IF;
IF bClampOpenedSensor_29 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 28); END_IF;
IF bClampExtendFault_29 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 28); END_IF;
IF bClampClosedSensor_30 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 29); END_IF;
IF bClampOpenedSensor_30 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 29); END_IF;
IF bClampExtendFault_30 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 29); END_IF;
IF bClampClosedSensor_31 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 30); END_IF;
IF bClampOpenedSensor_31 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 30); END_IF;
IF bClampExtendFault_31 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 30); END_IF;
IF bClampClosedSensor_32 THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, 31); END_IF;
IF bClampOpenedSensor_32 THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, 31); END_IF;
IF bClampExtendFault_32 THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, 31); END_IF;

(* --- 8-Bit Word Packing for 8 Locating Pins Position Feedback Arrays --- *)
dwPinRaisedWord_1_8 := 16#00000000;
dwPinLoweredWord_1_8 := 16#00000000;
dwPinFaultWord_1_8 := 16#00000000;
IF bPinRaisedSensor_01 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 0); END_IF;
IF bPinLoweredSensor_01 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 0); END_IF;
IF bPinLiftFault_01 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 0); END_IF;
IF bPinRaisedSensor_02 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 1); END_IF;
IF bPinLoweredSensor_02 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 1); END_IF;
IF bPinLiftFault_02 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 1); END_IF;
IF bPinRaisedSensor_03 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 2); END_IF;
IF bPinLoweredSensor_03 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 2); END_IF;
IF bPinLiftFault_03 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 2); END_IF;
IF bPinRaisedSensor_04 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 3); END_IF;
IF bPinLoweredSensor_04 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 3); END_IF;
IF bPinLiftFault_04 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 3); END_IF;
IF bPinRaisedSensor_05 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 4); END_IF;
IF bPinLoweredSensor_05 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 4); END_IF;
IF bPinLiftFault_05 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 4); END_IF;
IF bPinRaisedSensor_06 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 5); END_IF;
IF bPinLoweredSensor_06 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 5); END_IF;
IF bPinLiftFault_06 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 5); END_IF;
IF bPinRaisedSensor_07 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 6); END_IF;
IF bPinLoweredSensor_07 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 6); END_IF;
IF bPinLiftFault_07 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 6); END_IF;
IF bPinRaisedSensor_08 THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, 7); END_IF;
IF bPinLoweredSensor_08 THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, 7); END_IF;
IF bPinLiftFault_08 THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, 7); END_IF;

END_FUNCTION_BLOCK