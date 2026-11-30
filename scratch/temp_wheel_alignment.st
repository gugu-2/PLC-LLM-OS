FUNCTION_BLOCK FB_Automotive_Chassis_WheelAlignment_ADASCalibrationCell
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL AUTOMATION SYSTEM SPECIFICATION & ARCHITECTURAL MANIFEST
 * ====================================================================================================================
 * Facility: Commercial High-Volume Automotive Assembly Plant - End-of-Line (EOL) Chassis Certification Facility
 * Target Station: Automated 4-Wheel Dynamic Laser Alignment & ADAS Active Calibration Rig (Station ID: EOL-ALGN-ADAS-04)
 * Cycle Time Target: 48.0 [s] Takt Time (Continuous Multi-Vehicle Platform Processing)
 * Functional Subsystems:
 *   1. 4-Wheel High-Precision Pneumatic Floating Turntables with Dual-Axis Piezoresistive Strain Gauge Load Cells
 *      - Dynamic lateral & longitudinal scrub force relaxation during suspension settling
 *      - Closed-loop pneumatic levitation air cushion (6.0 [bar] floating, 10.0 [bar] mechanical lockup)
 *   2. 3D Multi-Camera High-Resolution Optical Wheel Target Clamps (Runout Compensation via +/- 200 [mm] Vehicle Roll)
 *      - Individual Toe (+/- 0.010 [deg]), Camber (+/- 0.010 [deg]), Caster sweep (+/- 0.020 [deg]), SAI/KPI
 *      - Vehicle Geometric Centerline and Rear Axle Thrust Line computation according to ISO 8855
 *   3. 4-Corner Contactless Laser / LVDT Vehicle Ride Height Measurement Triads
 *      - Sub-millimeter fender lip / suspension arm reference metrology (+/- 0.100 [mm])
 *   4. Collaborative 6-Axis Steering Wheel Robot with Optical Zero-Leveling & Reaction Torque Feedback
 *      - Holds steering wheel rigidly centered at 0.00 [deg] (+/- 0.05 [deg]) during tie-rod adjustments
 *   5. High-Precision Multi-Axis Servo Target Gantry for 77 GHz Long-Range Radar Doppler Simulator & Windshield ADAS Camera
 *      - Linear servo distance axis X (1,000 to 5,000 [mm] +/- 0.5 [mm])
 *      - Lateral traverse axis Y (+/- 600 [mm] +/- 0.2 [mm])
 *      - Vertical elevation axis Z (600 to 2,200 [mm] +/- 0.2 [mm])
 *      - Precision rotary yaw axis Theta (+/- 5.000 [deg] +/- 0.005 [deg])
 *   6. Radar Target Doppler Velocity & Electronic Boresight Calibration Engine (77.0 to 81.0 [GHz])
 *      - Transmit/Receive phase comparison for azimuth & elevation boresight misalignment
 *   7. Windshield Forward Monocular/Stereo ADAS Camera Vision Pattern Calibration
 *      - Dynamic illumination control, optical chessboard/circle pattern projection
 *      - Extrinsic rotation matrix estimation (Pitch, Yaw, Roll angles to vehicle chassis coordinates)
 *   8. CAN-FD / DoIP (Diagnostics over IP ISO 13400) Vehicle Bus Gateway Interface
 *      - Electric Power Steering (EPS) Steering Angle Sensor (SAS) zero-center flash calibration
 *      - Forward Radar ECU boresight angle offset burn
 *      - ADAS Camera ECU extrinsics flash write and factory DTC clear
 * Control Framework: First-Principles 8x8 Cyber-Physical Discrete State-Space Model with Receding-Horizon MPC (N=8)
 * State Machine: 16-Stage Deterministic Production PackML Finite State Machine (States 0..15)
 * Safety Architecture: ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Dual-Channel Safety Interlocks
 * Alarm Management: ANSI/ISA-18.2 Multi-Tier Trips (HH, H, L, LL) with deadband hysteresis & debounce timers
 * Telemetry & SPC: 32-Bit Bit-Packed Registers (dwStatusWord1..4, dwAlarmWord1..8) with real-time Cpk engine
 * ====================================================================================================================
 *)

VAR_INPUT
    (* Master Cell Supervisory Commands & Carrier Interlocks *)
    bExecuteAlignmentSystem : BOOL; (* Master cell automation execution enable [boolean] *)
    bResetSystemFaults : BOOL; (* Operator manual fault reset pushbutton trigger [boolean] *)
    bVehicleInPositionPermissive : BOOL; (* Conveyor / skid carrier vehicle locked in alignment bay [boolean] *)
    bStartAutomaticSequence : BOOL; (* Operator / MES initiate automated chassis & ADAS test sequence [boolean] *)
    bAbortAlignmentCycle : BOOL; (* Immediate controlled abort and safe retract command [boolean] *)
    bPauseAlignmentCycle : BOOL; (* Temporarily hold active cycle for operator tie-rod access [boolean] *)
    bResumeAlignmentCycle : BOOL; (* Resume active alignment cycle after operator clearance [boolean] *)
    bManualServiceModeEnable : BOOL; (* Maintenance manual override and individual axis jog permissive [boolean] *)
    bCalibrateTurntableTareTrigger : BOOL; (* Command zero tare on 4 floating turntable load cell strain gauges [boolean] *)
    bRunoutCompensationDone : BOOL; (* Optical wheel clamp roll-back runout comp completed [boolean] *)
    bSteeringRobotEngaged : BOOL; (* Steering wheel clamping robot physically latched to steering wheel [boolean] *)
    bSteeringRobotTorqueRelease : BOOL; (* Release steering wheel robot clamp torque for manual adjustment [boolean] *)
    bBypassRideHeightChecks : BOOL; (* Engineering override to bypass suspension height tolerance gates [boolean] *)
    bBypassADASRadarCalibration : BOOL; (* Variant configuration: vehicle not equipped with forward radar [boolean] *)
    bBypassADASCameraCalibration : BOOL; (* Variant configuration: vehicle not equipped with ADAS camera [boolean] *)
    rPLCScanCycleTimeMs : REAL := 5.0; (* Deterministic controller scan period [ms] *)

    (* SIF Category 4 / PL e Dual-Channel Safety Loop Inputs *)
    bEmergencyStop_ChA : BOOL; (* Cell emergency stop dual-channel loop Channel A [boolean] *)
    bEmergencyStop_ChB : BOOL; (* Cell emergency stop dual-channel loop Channel B [boolean] *)
    bSafetyMatDriveOver_ChA : BOOL; (* Drive-over technician presence safety mat Channel A [boolean] *)
    bSafetyMatDriveOver_ChB : BOOL; (* Drive-over technician presence safety mat Channel B [boolean] *)
    bGantryCollisionBumper_ChA : BOOL; (* ADAS target gantry physical collision edge sensor Channel A [boolean] *)
    bGantryCollisionBumper_ChB : BOOL; (* ADAS target gantry physical collision edge sensor Channel B [boolean] *)
    bPitLightCurtainMuted_ChA : BOOL; (* Under-chassis adjustment pit optical safety light curtain Channel A [boolean] *)
    bPitLightCurtainMuted_ChB : BOOL; (* Under-chassis adjustment pit optical safety light curtain Channel B [boolean] *)
    bSafetyGateInterlock_ChA : BOOL; (* Perimeter perimeter safety fence access interlock Channel A [boolean] *)
    bSafetyGateInterlock_ChB : BOOL; (* Perimeter perimeter safety fence access interlock Channel B [boolean] *)

    (* Vehicle Bus Diagnostics & ECU Communication Status (DoIP / CAN-FD) *)
    bEPS_CAN_CommHealthy : BOOL; (* CAN-FD high-speed bus communication with Electric Power Steering healthy [boolean] *)
    bDoIP_SessionActive : BOOL; (* ISO 13400 Diagnostics over IP active diagnostic TCP session established [boolean] *)
    bRadarECU_FlashUnlocked : BOOL; (* Forward radar ECU security access seed/key unlocked for calibration [boolean] *)
    bCameraECU_FlashUnlocked : BOOL; (* Forward ADAS camera ECU security access seed/key unlocked [boolean] *)
    rEPS_ReportedSteeringAngle_CAN : REAL; (* Steering Angle Sensor raw angle reported over CAN-FD bus [deg] *)
    rEPS_ReportedPinionTorque_CAN : REAL; (* Electric power steering pinion torque feedback over CAN-FD [Nm] *)
    rEPS_MotorCurrentFeedback_CAN : REAL; (* EPS brushless motor phase current reported over CAN-FD [A] *)

    (* Pneumatic Supply & System Utility Telemetry *)
    rTurntablePneumaticAirSupply_bar : REAL; (* Main regulated shop compressed air supply to turntables [bar] *)
    rTurntableFloatAirPressure_bar : REAL; (* Turntable active levitation air cushion manifold pressure [bar] *)
    rTurntableLockAirPressure_bar : REAL; (* Turntable mechanical centering clamp lock cylinder pressure [bar] *)
    rAmbientCellTemperature_degC : REAL; (* Alignment cell ambient thermal environment sensor [deg C] *)
    rAmbientIllumination_lux : REAL; (* ADAS vision target calibration bay ambient light intensity [lx] *)

    (* Triad 1: Pneumatic Floating Turntable Lateral Scrub Force Strain Gauges (2oo3 Redundant Channels) *)
    rFL_TurntableForce_ChA : REAL; (* Front Left Turntable lateral scrub force strain gauge Channel A [N] *)
    rFL_TurntableForce_ChB : REAL; (* Front Left Turntable lateral scrub force strain gauge Channel B [N] *)
    rFL_TurntableForce_ChC : REAL; (* Front Left Turntable lateral scrub force strain gauge Channel C [N] *)
    bFL_TurntableForce_Valid_ChA : BOOL; (* Front Left Turntable force transducer A health validity [boolean] *)
    bFL_TurntableForce_Valid_ChB : BOOL; (* Front Left Turntable force transducer B health validity [boolean] *)
    bFL_TurntableForce_Valid_ChC : BOOL; (* Front Left Turntable force transducer C health validity [boolean] *)
    rFR_TurntableForce_ChA : REAL; (* Front Right Turntable lateral scrub force strain gauge Channel A [N] *)
    rFR_TurntableForce_ChB : REAL; (* Front Right Turntable lateral scrub force strain gauge Channel B [N] *)
    rFR_TurntableForce_ChC : REAL; (* Front Right Turntable lateral scrub force strain gauge Channel C [N] *)
    bFR_TurntableForce_Valid_ChA : BOOL; (* Front Right Turntable force transducer A health validity [boolean] *)
    bFR_TurntableForce_Valid_ChB : BOOL; (* Front Right Turntable force transducer B health validity [boolean] *)
    bFR_TurntableForce_Valid_ChC : BOOL; (* Front Right Turntable force transducer C health validity [boolean] *)
    rRL_TurntableForce_ChA : REAL; (* Rear Left Turntable lateral scrub force strain gauge Channel A [N] *)
    rRL_TurntableForce_ChB : REAL; (* Rear Left Turntable lateral scrub force strain gauge Channel B [N] *)
    rRL_TurntableForce_ChC : REAL; (* Rear Left Turntable lateral scrub force strain gauge Channel C [N] *)
    bRL_TurntableForce_Valid_ChA : BOOL; (* Rear Left Turntable force transducer A health validity [boolean] *)
    bRL_TurntableForce_Valid_ChB : BOOL; (* Rear Left Turntable force transducer B health validity [boolean] *)
    bRL_TurntableForce_Valid_ChC : BOOL; (* Rear Left Turntable force transducer C health validity [boolean] *)
    rRR_TurntableForce_ChA : REAL; (* Rear Right Turntable lateral scrub force strain gauge Channel A [N] *)
    rRR_TurntableForce_ChB : REAL; (* Rear Right Turntable lateral scrub force strain gauge Channel B [N] *)
    rRR_TurntableForce_ChC : REAL; (* Rear Right Turntable lateral scrub force strain gauge Channel C [N] *)
    bRR_TurntableForce_Valid_ChA : BOOL; (* Rear Right Turntable force transducer A health validity [boolean] *)
    bRR_TurntableForce_Valid_ChB : BOOL; (* Rear Right Turntable force transducer B health validity [boolean] *)
    bRR_TurntableForce_Valid_ChC : BOOL; (* Rear Right Turntable force transducer C health validity [boolean] *)

    (* Triad 2: 3D Multi-Camera Optical Wheel Clamp Angular Metrology (2oo3 Redundant Triads) *)
    rFL_ToeAngle_ChA : REAL; (* Front Left Wheel Individual Toe optical measurement Channel A [deg] *)
    rFL_ToeAngle_ChB : REAL; (* Front Left Wheel Individual Toe optical measurement Channel B [deg] *)
    rFL_ToeAngle_ChC : REAL; (* Front Left Wheel Individual Toe optical measurement Channel C [deg] *)
    bFL_ToeAngle_Valid_ChA : BOOL; (* Front Left Toe optical tracking Channel A validity [boolean] *)
    bFL_ToeAngle_Valid_ChB : BOOL; (* Front Left Toe optical tracking Channel B validity [boolean] *)
    bFL_ToeAngle_Valid_ChC : BOOL; (* Front Left Toe optical tracking Channel C validity [boolean] *)
    rFR_ToeAngle_ChA : REAL; (* Front Right Wheel Individual Toe optical measurement Channel A [deg] *)
    rFR_ToeAngle_ChB : REAL; (* Front Right Wheel Individual Toe optical measurement Channel B [deg] *)
    rFR_ToeAngle_ChC : REAL; (* Front Right Wheel Individual Toe optical measurement Channel C [deg] *)
    bFR_ToeAngle_Valid_ChA : BOOL; (* Front Right Toe optical tracking Channel A validity [boolean] *)
    bFR_ToeAngle_Valid_ChB : BOOL; (* Front Right Toe optical tracking Channel B validity [boolean] *)
    bFR_ToeAngle_Valid_ChC : BOOL; (* Front Right Toe optical tracking Channel C validity [boolean] *)
    rRL_ToeAngle_ChA : REAL; (* Rear Left Wheel Individual Toe optical measurement Channel A [deg] *)
    rRL_ToeAngle_ChB : REAL; (* Rear Left Wheel Individual Toe optical measurement Channel B [deg] *)
    rRL_ToeAngle_ChC : REAL; (* Rear Left Wheel Individual Toe optical measurement Channel C [deg] *)
    bRL_ToeAngle_Valid_ChA : BOOL; (* Rear Left Toe optical tracking Channel A validity [boolean] *)
    bRL_ToeAngle_Valid_ChB : BOOL; (* Rear Left Toe optical tracking Channel B validity [boolean] *)
    bRL_ToeAngle_Valid_ChC : BOOL; (* Rear Left Toe optical tracking Channel C validity [boolean] *)
    rRR_ToeAngle_ChA : REAL; (* Rear Right Wheel Individual Toe optical measurement Channel A [deg] *)
    rRR_ToeAngle_ChB : REAL; (* Rear Right Wheel Individual Toe optical measurement Channel B [deg] *)
    rRR_ToeAngle_ChC : REAL; (* Rear Right Wheel Individual Toe optical measurement Channel C [deg] *)
    bRR_ToeAngle_Valid_ChA : BOOL; (* Rear Right Toe optical tracking Channel A validity [boolean] *)
    bRR_ToeAngle_Valid_ChB : BOOL; (* Rear Right Toe optical tracking Channel B validity [boolean] *)
    bRR_ToeAngle_Valid_ChC : BOOL; (* Rear Right Toe optical tracking Channel C validity [boolean] *)

    rFL_CamberAngle_ChA : REAL; (* Front Left Wheel Camber optical measurement Channel A [deg] *)
    rFL_CamberAngle_ChB : REAL; (* Front Left Wheel Camber optical measurement Channel B [deg] *)
    rFL_CamberAngle_ChC : REAL; (* Front Left Wheel Camber optical measurement Channel C [deg] *)
    bFL_CamberAngle_Valid_ChA : BOOL; (* Front Left Camber optical tracking A validity [boolean] *)
    bFL_CamberAngle_Valid_ChB : BOOL; (* Front Left Camber optical tracking B validity [boolean] *)
    bFL_CamberAngle_Valid_ChC : BOOL; (* Front Left Camber optical tracking C validity [boolean] *)
    rFR_CamberAngle_ChA : REAL; (* Front Right Wheel Camber optical measurement Channel A [deg] *)
    rFR_CamberAngle_ChB : REAL; (* Front Right Wheel Camber optical measurement Channel B [deg] *)
    rFR_CamberAngle_ChC : REAL; (* Front Right Wheel Camber optical measurement Channel C [deg] *)
    bFR_CamberAngle_Valid_ChA : BOOL; (* Front Right Camber optical tracking A validity [boolean] *)
    bFR_CamberAngle_Valid_ChB : BOOL; (* Front Right Camber optical tracking B validity [boolean] *)
    bFR_CamberAngle_Valid_ChC : BOOL; (* Front Right Camber optical tracking C validity [boolean] *)
    rRL_CamberAngle_ChA : REAL; (* Rear Left Wheel Camber optical measurement Channel A [deg] *)
    rRL_CamberAngle_ChB : REAL; (* Rear Left Wheel Camber optical measurement Channel B [deg] *)
    rRL_CamberAngle_ChC : REAL; (* Rear Left Wheel Camber optical measurement Channel C [deg] *)
    bRL_CamberAngle_Valid_ChA : BOOL; (* Rear Left Camber optical tracking A validity [boolean] *)
    bRL_CamberAngle_Valid_ChB : BOOL; (* Rear Left Camber optical tracking B validity [boolean] *)
    bRL_CamberAngle_Valid_ChC : BOOL; (* Rear Left Camber optical tracking C validity [boolean] *)
    rRR_CamberAngle_ChA : REAL; (* Rear Right Wheel Camber optical measurement Channel A [deg] *)
    rRR_CamberAngle_ChB : REAL; (* Rear Right Wheel Camber optical measurement Channel B [deg] *)
    rRR_CamberAngle_ChC : REAL; (* Rear Right Wheel Camber optical measurement Channel C [deg] *)
    bRR_CamberAngle_Valid_ChA : BOOL; (* Rear Right Camber optical tracking A validity [boolean] *)
    bRR_CamberAngle_Valid_ChB : BOOL; (* Rear Right Camber optical tracking B validity [boolean] *)
    bRR_CamberAngle_Valid_ChC : BOOL; (* Rear Right Camber optical tracking C validity [boolean] *)

    (* Triad 3: 4-Corner Vehicle Suspension Ride Height LVDT / Laser Sensors (2oo3 Redundant Triads) *)
    rFL_RideHeight_ChA : REAL; (* Front Left Suspension Ride Height displacement Channel A [mm] *)
    rFL_RideHeight_ChB : REAL; (* Front Left Suspension Ride Height displacement Channel B [mm] *)
    rFL_RideHeight_ChC : REAL; (* Front Left Suspension Ride Height displacement Channel C [mm] *)
    bFL_RideHeight_Valid_ChA : BOOL; (* Front Left Height transducer A validity [boolean] *)
    bFL_RideHeight_Valid_ChB : BOOL; (* Front Left Height transducer B validity [boolean] *)
    bFL_RideHeight_Valid_ChC : BOOL; (* Front Left Height transducer C validity [boolean] *)
    rFR_RideHeight_ChA : REAL; (* Front Right Suspension Ride Height displacement Channel A [mm] *)
    rFR_RideHeight_ChB : REAL; (* Front Right Suspension Ride Height displacement Channel B [mm] *)
    rFR_RideHeight_ChC : REAL; (* Front Right Suspension Ride Height displacement Channel C [mm] *)
    bFR_RideHeight_Valid_ChA : BOOL; (* Front Right Height transducer A validity [boolean] *)
    bFR_RideHeight_Valid_ChB : BOOL; (* Front Right Height transducer B validity [boolean] *)
    bFR_RideHeight_Valid_ChC : BOOL; (* Front Right Height transducer C validity [boolean] *)
    rRL_RideHeight_ChA : REAL; (* Rear Left Suspension Ride Height displacement Channel A [mm] *)
    rRL_RideHeight_ChB : REAL; (* Rear Left Suspension Ride Height displacement Channel B [mm] *)
    rRL_RideHeight_ChC : REAL; (* Rear Left Suspension Ride Height displacement Channel C [mm] *)
    bRL_RideHeight_Valid_ChA : BOOL; (* Rear Left Height transducer A validity [boolean] *)
    bRL_RideHeight_Valid_ChB : BOOL; (* Rear Left Height transducer B validity [boolean] *)
    bRL_RideHeight_Valid_ChC : BOOL; (* Rear Left Height transducer C validity [boolean] *)
    rRR_RideHeight_ChA : REAL; (* Rear Right Suspension Ride Height displacement Channel A [mm] *)
    rRR_RideHeight_ChB : REAL; (* Rear Right Suspension Ride Height displacement Channel B [mm] *)
    rRR_RideHeight_ChC : REAL; (* Rear Right Suspension Ride Height displacement Channel C [mm] *)
    bRR_RideHeight_Valid_ChA : BOOL; (* Rear Right Height transducer A validity [boolean] *)
    bRR_RideHeight_Valid_ChB : BOOL; (* Rear Right Height transducer B validity [boolean] *)
    bRR_RideHeight_Valid_ChC : BOOL; (* Rear Right Height transducer C validity [boolean] *)

    (* Triad 4: ADAS Target Gantry Multi-Axis Laser Rangefinder Metrology (2oo3 Redundant Triads) *)
    rGantry_X_Distance_ChA : REAL; (* Target Gantry longitudinal distance to front bumper Channel A [mm] *)
    rGantry_X_Distance_ChB : REAL; (* Target Gantry longitudinal distance to front bumper Channel B [mm] *)
    rGantry_X_Distance_ChC : REAL; (* Target Gantry longitudinal distance to front bumper Channel C [mm] *)
    bGantry_X_Valid_ChA : BOOL; (* Gantry X distance sensor A health validity [boolean] *)
    bGantry_X_Valid_ChB : BOOL; (* Gantry X distance sensor B health validity [boolean] *)
    bGantry_X_Valid_ChC : BOOL; (* Gantry X distance sensor C health validity [boolean] *)
    rGantry_Y_Lateral_ChA : REAL; (* Target Gantry lateral shift relative to vehicle centerline Channel A [mm] *)
    rGantry_Y_Lateral_ChB : REAL; (* Target Gantry lateral shift relative to vehicle centerline Channel B [mm] *)
    rGantry_Y_Lateral_ChC : REAL; (* Target Gantry lateral shift relative to vehicle centerline Channel C [mm] *)
    bGantry_Y_Valid_ChA : BOOL; (* Gantry Y lateral sensor A health validity [boolean] *)
    bGantry_Y_Valid_ChB : BOOL; (* Gantry Y lateral sensor B health validity [boolean] *)
    bGantry_Y_Valid_ChC : BOOL; (* Gantry Y lateral sensor C health validity [boolean] *)
    rGantry_Z_Elevation_ChA : REAL; (* Target Gantry optical panel vertical elevation Channel A [mm] *)
    rGantry_Z_Elevation_ChB : REAL; (* Target Gantry optical panel vertical elevation Channel B [mm] *)
    rGantry_Z_Elevation_ChC : REAL; (* Target Gantry optical panel vertical elevation Channel C [mm] *)
    bGantry_Z_Valid_ChA : BOOL; (* Gantry Z elevation sensor A health validity [boolean] *)
    bGantry_Z_Valid_ChB : BOOL; (* Gantry Z elevation sensor B health validity [boolean] *)
    bGantry_Z_Valid_ChC : BOOL; (* Gantry Z elevation sensor C health validity [boolean] *)
    rGantry_Yaw_Angle_ChA : REAL; (* Target Gantry yaw alignment to rear axle thrust line Channel A [deg] *)
    rGantry_Yaw_Angle_ChB : REAL; (* Target Gantry yaw alignment to rear axle thrust line Channel B [deg] *)
    rGantry_Yaw_Angle_ChC : REAL; (* Target Gantry yaw alignment to rear axle thrust line Channel C [deg] *)
    bGantry_Yaw_Valid_ChA : BOOL; (* Gantry Yaw inclinometer A health validity [boolean] *)
    bGantry_Yaw_Valid_ChB : BOOL; (* Gantry Yaw inclinometer B health validity [boolean] *)
    bGantry_Yaw_Valid_ChC : BOOL; (* Gantry Yaw inclinometer C health validity [boolean] *)

    (* Triad 5: Steering Wheel Center Angle Metrology (Robot Resolver, Steering Col Laser, CAN-FD SAS) *)
    rSteerAngle_RobotResolver : REAL; (* High-resolution optical encoder on steering clamping robot [deg] *)
    rSteerAngle_ColumnLaser : REAL; (* Non-contact optical triangulation laser on steering wheel rim [deg] *)
    rSteerAngle_EPS_CAN_In : REAL; (* In-vehicle Electric Power Steering sensor reported over bus [deg] *)
    bSteerAngle_Robot_Valid : BOOL; (* Steering robot optical encoder validity flag [boolean] *)
    bSteerAngle_Laser_Valid : BOOL; (* Steering column optical laser validity flag [boolean] *)
    bSteerAngle_CAN_Valid : BOOL; (* EPS CAN bus steering sensor message validity flag [boolean] *)

    (* ADAS Sensor Calibration Feedback Data *)
    rRadar_BoresightAzimuthMeasured_deg : REAL; (* 77GHz radar receiver measured azimuth offset [deg] *)
    rRadar_BoresightElevationMeasured_deg : REAL; (* 77GHz radar receiver measured elevation offset [deg] *)
    rRadar_DopplerFrequencyFeedback_GHz : REAL; (* Radar target simulator return carrier frequency [GHz] *)
    rCamera_ExtrinsicPitchMeasured_deg : REAL; (* Windshield camera detected pitch angle to target board [deg] *)
    rCamera_ExtrinsicYawMeasured_deg : REAL; (* Windshield camera detected yaw angle to target board [deg] *)
    rCamera_ExtrinsicRollMeasured_deg : REAL; (* Windshield camera detected roll angle to target board [deg] *)
    rCamera_PatternReprojectionError_px : REAL; (* Windshield camera checkerboard sub-pixel reprojection error [px] *)

    (* OEM Production Vehicle Model Targets & Engineering Specification Tolerances *)
    rTarget_FrontTotalToe_deg : REAL := 0.100; (* Nominal target front total toe [deg] *)
    rTolerance_FrontIndividualToe_deg : REAL := 0.030; (* Permissible front individual toe tolerance window [deg] *)
    rTarget_FrontLeftCamber_deg : REAL := -0.500; (* Nominal front left wheel camber angle [deg] *)
    rTarget_FrontRightCamber_deg : REAL := -0.500; (* Nominal front right wheel camber angle [deg] *)
    rTolerance_FrontCamber_deg : REAL := 0.150; (* Permissible front camber tolerance window [deg] *)
    rTarget_RearTotalToe_deg : REAL := 0.160; (* Nominal target rear total toe [deg] *)
    rTolerance_RearIndividualToe_deg : REAL := 0.030; (* Permissible rear individual toe tolerance window [deg] *)
    rTarget_RearLeftCamber_deg : REAL := -1.200; (* Nominal rear left wheel camber angle [deg] *)
    rTarget_RearRightCamber_deg : REAL := -1.200; (* Nominal rear right wheel camber angle [deg] *)
    rTolerance_RearCamber_deg : REAL := 0.150; (* Permissible rear camber tolerance window [deg] *)
    rMaxPermissibleThrustAngle_deg : REAL := 0.050; (* Critical vehicle rear axle thrust angle limit [deg] *)
    rTarget_RideHeightNominal_mm : REAL := 385.0; (* Nominal unladen vehicle curb ride height [mm] *)
    rTolerance_RideHeight_mm : REAL := 12.0; (* Permissible ride height variation window [mm] *)
    rTarget_GantryX_Distance_mm : REAL := 1200.0; (* ADAS Target board longitudinal placement distance [mm] *)
    rTarget_GantryZ_Elevation_mm : REAL := 1350.0; (* ADAS Target board optical center elevation [mm] *)
    rTolerance_GantryAlignment_mm : REAL := 1.0; (* Servo gantry target positioning positioning accuracy [mm] *)
    rTolerance_RadarBoresight_deg : REAL := 0.100; (* Forward 77GHz radar permissible boresight offset [deg] *)
    rTolerance_CameraExtrinsics_deg : REAL := 0.200; (* ADAS forward camera angular extrinsic tolerance [deg] *)
END_VAR

VAR_OUTPUT
    (* High-Level Cell Cycle & Status Indicators *)
    bSystemReady : BOOL; (* Station fully homed, safety loops active, ready for vehicle [boolean] *)
    bSystemBusy : BOOL; (* Automatic chassis alignment or ADAS calibration in progress [boolean] *)
    bAlignmentInTolerance : BOOL; (* 4-wheel toe, camber, caster, and thrust angle within spec [boolean] *)
    bADASCalibrationPass : BOOL; (* Forward radar and windshield camera calibration validated [boolean] *)
    bOverallTestPassed : BOOL; (* Complete end-of-line chassis & sensor cycle certified pass [boolean] *)
    bFaultTripped : BOOL; (* Cell abnormal stoppage or process parameter trip active [boolean] *)
    bEmergencyStopTripped : BOOL; (* Safety interlock opened or E-stop push-button depressed [boolean] *)
    bDegradedSensorModeActive : BOOL; (* Triad sensor degradation: operating on 1oo2 redundancy [boolean] *)
    bOperatorTieRodAdjustmentReq : BOOL; (* Guidance display prompting technician to adjust tie-rod turnbuckle [boolean] *)
    bOperatorCamberAdjustmentReq : BOOL; (* Guidance display prompting technician to adjust eccentric camber bolt [boolean] *)
    iCurrentPackMLState : INT; (* Deterministic PackML state machine current integer state [enum] *)
    sCurrentPackMLStateName : STRING[32]; (* Current PackML operating state alphanumeric description [string] *)
    rCellCycleTimeElapsed_s : REAL; (* Active alignment and calibration cycle elapsed duration [s] *)

    (* Pneumatic Turntable Actuator Commands *)
    bFL_TurntableFloat_Cmd : BOOL; (* Front Left Turntable levitation air cushion solenoid energize [boolean] *)
    bFR_TurntableFloat_Cmd : BOOL; (* Front Right Turntable levitation air cushion solenoid energize [boolean] *)
    bRL_TurntableFloat_Cmd : BOOL; (* Rear Left Turntable levitation air cushion solenoid energize [boolean] *)
    bRR_TurntableFloat_Cmd : BOOL; (* Rear Right Turntable levitation air cushion solenoid energize [boolean] *)
    bFL_TurntableLock_Cmd : BOOL; (* Front Left Turntable mechanical centering clamp lock cylinder [boolean] *)
    bFR_TurntableLock_Cmd : BOOL; (* Front Right Turntable mechanical centering clamp lock cylinder [boolean] *)
    bRL_TurntableLock_Cmd : BOOL; (* Rear Left Turntable mechanical centering clamp lock cylinder [boolean] *)
    bRR_TurntableLock_Cmd : BOOL; (* Rear Right Turntable mechanical centering clamp lock cylinder [boolean] *)
    rTurntableFloatPressure_Cmd : REAL; (* Proportional pressure regulator command for float levitation [bar] *)

    (* Steering Wheel Robot Actuation & Clamping Commands *)
    bSteeringRobotExtend_Cmd : BOOL; (* Extend steering wheel centering robot tool into cabin [boolean] *)
    bSteeringRobotClamp_Cmd : BOOL; (* Engage pneumatic wheel rim locking grippers [boolean] *)
    rSteeringRobotTorque_Cmd : REAL; (* Closed-loop holding torque command applied to steering wheel [Nm] *)
    rSteeringRobotTargetAngle_Cmd : REAL; (* Commanded mechanical steering center position (0.000 deg) [deg] *)

    (* ADAS Target Multi-Axis Servo Gantry Motion Setpoints *)
    rGantry_X_Position_Cmd_mm : REAL; (* Servo axis X longitudinal position setpoint [mm] *)
    rGantry_Y_Position_Cmd_mm : REAL; (* Servo axis Y lateral traverse position setpoint [mm] *)
    rGantry_Z_Position_Cmd_mm : REAL; (* Servo axis Z vertical elevation position setpoint [mm] *)
    rGantry_Yaw_Angle_Cmd_deg : REAL; (* Precision rotary yaw axis orientation setpoint [deg] *)
    bGantry_InTargetPosition : BOOL; (* All gantry servo axes within +/- 0.5 mm of commanded pose [boolean] *)
    rRadarTargetSimulator_Frequency_Cmd_GHz : REAL; (* Doppler radar target simulator carrier command [GHz] *)
    bRadarTargetSimulator_Enable : BOOL; (* RF Doppler target generator microwave emission trigger [boolean] *)
    rCameraIlluminationPanel_PWM_pct : REAL; (* ADAS vision target board LED array brightness (0..100%) [%] *)

    (* Vehicle Bus (CAN-FD / DoIP) Calibration Handshake & ECU Flash Write Triggers *)
    bCAN_FD_SAS_ZeroCalibReq : BOOL; (* Issue diagnostic zero-reset routine UDS $31 $01 to EPS ECU [boolean] *)
    bCAN_FD_RadarBoresightBurnReq : BOOL; (* Burn calculated azimuth/elevation offset to radar EEPROM [boolean] *)
    bDoIP_CameraExtrinsicsBurnReq : BOOL; (* Burn 3D extrinsic pitch/yaw/roll matrix to camera flash [boolean] *)
    rRadarBoresightYawOffset_Cmd : REAL; (* Final calculated electronic radar azimuth compensation angle [deg] *)
    rRadarBoresightPitchOffset_Cmd : REAL; (* Final calculated electronic radar elevation compensation angle [deg] *)
    rCameraExtrinsicPitch_Cmd : REAL; (* Final calculated windshield camera extrinsic pitch angle [deg] *)
    rCameraExtrinsicYaw_Cmd : REAL; (* Final calculated windshield camera extrinsic yaw angle [deg] *)
    rCameraExtrinsicRoll_Cmd : REAL; (* Final calculated windshield camera extrinsic roll angle [deg] *)

    (* Certified Vehicle Chassis Geometry Measured Outputs (ISO 8855 Coordinate Frame) *)
    rFrontTotalToe_PV : REAL; (* Measured Front Total Toe angle (FL + FR) [deg] *)
    rFrontLeftToe_PV : REAL; (* Measured Front Left Individual Toe angle to thrust line [deg] *)
    rFrontRightToe_PV : REAL; (* Measured Front Right Individual Toe angle to thrust line [deg] *)
    rFrontLeftCamber_PV : REAL; (* Measured Front Left Wheel Camber inclination [deg] *)
    rFrontRightCamber_PV : REAL; (* Measured Front Right Wheel Camber inclination [deg] *)
    rRearTotalToe_PV : REAL; (* Measured Rear Total Toe angle (RL + RR) [deg] *)
    rRearLeftToe_PV : REAL; (* Measured Rear Left Individual Toe angle to centerline [deg] *)
    rRearRightToe_PV : REAL; (* Measured Rear Right Individual Toe angle to centerline [deg] *)
    rRearLeftCamber_PV : REAL; (* Measured Rear Left Wheel Camber inclination [deg] *)
    rRearRightCamber_PV : REAL; (* Measured Rear Right Wheel Camber inclination [deg] *)
    rVehicleThrustAngle_PV : REAL; (* Calculated Vehicle Thrust Line angle relative to centerline [deg] *)
    rChassisGeometricCenterline_PV : REAL; (* Longitudinal geometric centerline vector reference [deg] *)
    rChassisTwistAngle_PV : REAL; (* Kinematic diagonal ride height chassis structural twist [deg] *)
    rFrontAxleRideHeightAvg_mm : REAL; (* Mean Front Axle suspension ride height [mm] *)
    rRearAxleRideHeightAvg_mm : REAL; (* Mean Rear Axle suspension ride height [mm] *)
    rSuspensionCrossLevelDelta_mm : REAL; (* Cross-chassis diagonal height delta (FL+RR) - (FR+RL) [mm] *)
    rFrontToeAdjustmentGuidance_Turns : REAL; (* Operator tie-rod adjustment guidance in hex nut turns [turns] *)
    rRearToeAdjustmentGuidance_Turns : REAL; (* Operator rear eccentric cam adjustment guidance in turns [turns] *)

    (* 32-Bit Bit-Packed Industrial Telemetry Status & Alarm Registers *)
    dwStatusWord1 : DWORD; (* System executive state, sequence phase, actuator interlocks [32-bit word] *)
    dwStatusWord2 : DWORD; (* Sensor health, 2oo3 triad redundancy statuses, bus comm status [32-bit word] *)
    dwStatusWord3 : DWORD; (* Chassis geometry tolerances pass/fail bitfields [32-bit word] *)
    dwStatusWord4 : DWORD; (* ADAS radar and camera calibration verification status flags [32-bit word] *)
    dwAlarmWord1 : DWORD; (* ISA-18.2 Critical High-High process parameter trips [32-bit word] *)
    dwAlarmWord2 : DWORD; (* ISA-18.2 Warning High process parameter trips [32-bit word] *)
    dwAlarmWord3 : DWORD; (* ISA-18.2 Warning Low process parameter trips [32-bit word] *)
    dwAlarmWord4 : DWORD; (* ISA-18.2 Critical Low-Low process parameter trips [32-bit word] *)
    dwAlarmWord5 : DWORD; (* Sensor triad cross-channel discrepancy trip bits [32-bit word] *)
    dwAlarmWord6 : DWORD; (* ISO 13849-1 Cat 4 / PL e safety interlock trip bits [32-bit word] *)
    dwAlarmWord7 : DWORD; (* Vehicle bus communication and ECU flashing fault bits [32-bit word] *)
    dwAlarmWord8 : DWORD; (* Machine actuator servo positioning and pneumatic faults [32-bit word] *)

    (* Real-Time Statistical Process Control (SPC) Capability Metrics (Cpk Engine) *)
    rCpk_FrontToe : REAL; (* Process capability index Cpk for Front Total Toe regulation [index] *)
    rCpk_FrontCamber : REAL; (* Process capability index Cpk for Front Camber regulation [index] *)
    rCpk_RearToe : REAL; (* Process capability index Cpk for Rear Total Toe regulation [index] *)
    rCpk_ThrustAngle : REAL; (* Process capability index Cpk for Vehicle Thrust Angle alignment [index] *)
    rCpk_RadarYawOffset : REAL; (* Process capability index Cpk for Forward Radar Boresight accuracy [index] *)
    rCpk_CameraPitchOffset : REAL; (* Process capability index Cpk for ADAS Camera Extrinsic Pitch [index] *)
END_VAR

VAR
    (* ================================================================================================================= *)
    (* INTERNAL STATE VARIABLES, METROLOGICAL STRUCTURES, OBSERVER MATRICES, AND CONTROLLERS                            *)
    (* ================================================================================================================= *)

    (* 2oo3 TMR Triad 1 Internal Variables: Turntable Lateral Scrub Forces [N] *)
    rTMR_FL_Force_Dev_AB : REAL; (* Front Left force sensor channel A-B absolute difference [N] *)
    rTMR_FL_Force_Dev_BC : REAL; (* Front Left force sensor channel B-C absolute difference [N] *)
    rTMR_FL_Force_Dev_CA : REAL; (* Front Left force sensor channel C-A absolute difference [N] *)
    tonTMR_FL_Force_ChA_Discrep : TON; (* Front Left force channel A discrepancy qualification timer *)
    tonTMR_FL_Force_ChB_Discrep : TON; (* Front Left force channel B discrepancy qualification timer *)
    tonTMR_FL_Force_ChC_Discrep : TON; (* Front Left force channel C discrepancy qualification timer *)
    bTMR_FL_Force_ChA_Fault : BOOL; (* Front Left force channel A latched fault flag [boolean] *)
    bTMR_FL_Force_ChB_Fault : BOOL; (* Front Left force channel B latched fault flag [boolean] *)
    bTMR_FL_Force_ChC_Fault : BOOL; (* Front Left force channel C latched fault flag [boolean] *)
    bTMR_FL_Force_Degraded_1oo2 : BOOL; (* Front Left force operating on 2-channel degraded fallback [boolean] *)
    bTMR_FL_Force_Critical_Fail : BOOL; (* Front Left force sensor complete triad loss trip [boolean] *)
    rTMR_FL_Force_VotedValue : REAL; (* Front Left force 2oo3 voted output [N] *)

    rTMR_FR_Force_Dev_AB : REAL; (* Front Right force sensor channel A-B absolute difference [N] *)
    rTMR_FR_Force_Dev_BC : REAL; (* Front Right force sensor channel B-C absolute difference [N] *)
    rTMR_FR_Force_Dev_CA : REAL; (* Front Right force sensor channel C-A absolute difference [N] *)
    tonTMR_FR_Force_ChA_Discrep : TON; (* Front Right force channel A discrepancy qualification timer *)
    tonTMR_FR_Force_ChB_Discrep : TON; (* Front Right force channel B discrepancy qualification timer *)
    tonTMR_FR_Force_ChC_Discrep : TON; (* Front Right force channel C discrepancy qualification timer *)
    bTMR_FR_Force_ChA_Fault : BOOL; (* Front Right force channel A latched fault flag [boolean] *)
    bTMR_FR_Force_ChB_Fault : BOOL; (* Front Right force channel B latched fault flag [boolean] *)
    bTMR_FR_Force_ChC_Fault : BOOL; (* Front Right force channel C latched fault flag [boolean] *)
    bTMR_FR_Force_Degraded_1oo2 : BOOL; (* Front Right force operating on 2-channel degraded fallback [boolean] *)
    bTMR_FR_Force_Critical_Fail : BOOL; (* Front Right force sensor complete triad loss trip [boolean] *)
    rTMR_FR_Force_VotedValue : REAL; (* Front Right force 2oo3 voted output [N] *)

    rTMR_RL_Force_Dev_AB : REAL; (* Rear Left force sensor channel A-B absolute difference [N] *)
    rTMR_RL_Force_Dev_BC : REAL; (* Rear Left force sensor channel B-C absolute difference [N] *)
    rTMR_RL_Force_Dev_CA : REAL; (* Rear Left force sensor channel C-A absolute difference [N] *)
    tonTMR_RL_Force_ChA_Discrep : TON; (* Rear Left force channel A discrepancy qualification timer *)
    tonTMR_RL_Force_ChB_Discrep : TON; (* Rear Left force channel B discrepancy qualification timer *)
    tonTMR_RL_Force_ChC_Discrep : TON; (* Rear Left force channel C discrepancy qualification timer *)
    bTMR_RL_Force_ChA_Fault : BOOL; (* Rear Left force channel A latched fault flag [boolean] *)
    bTMR_RL_Force_ChB_Fault : BOOL; (* Rear Left force channel B latched fault flag [boolean] *)
    bTMR_RL_Force_ChC_Fault : BOOL; (* Rear Left force channel C latched fault flag [boolean] *)
    bTMR_RL_Force_Degraded_1oo2 : BOOL; (* Rear Left force operating on 2-channel degraded fallback [boolean] *)
    bTMR_RL_Force_Critical_Fail : BOOL; (* Rear Left force sensor complete triad loss trip [boolean] *)
    rTMR_RL_Force_VotedValue : REAL; (* Rear Left force 2oo3 voted output [N] *)

    rTMR_RR_Force_Dev_AB : REAL; (* Rear Right force sensor channel A-B absolute difference [N] *)
    rTMR_RR_Force_Dev_BC : REAL; (* Rear Right force sensor channel B-C absolute difference [N] *)
    rTMR_RR_Force_Dev_CA : REAL; (* Rear Right force sensor channel C-A absolute difference [N] *)
    tonTMR_RR_Force_ChA_Discrep : TON; (* Rear Right force channel A discrepancy qualification timer *)
    tonTMR_RR_Force_ChB_Discrep : TON; (* Rear Right force channel B discrepancy qualification timer *)
    tonTMR_RR_Force_ChC_Discrep : TON; (* Rear Right force channel C discrepancy qualification timer *)
    bTMR_RR_Force_ChA_Fault : BOOL; (* Rear Right force channel A latched fault flag [boolean] *)
    bTMR_RR_Force_ChB_Fault : BOOL; (* Rear Right force channel B latched fault flag [boolean] *)
    bTMR_RR_Force_ChC_Fault : BOOL; (* Rear Right force channel C latched fault flag [boolean] *)
    bTMR_RR_Force_Degraded_1oo2 : BOOL; (* Rear Right force operating on 2-channel degraded fallback [boolean] *)
    bTMR_RR_Force_Critical_Fail : BOOL; (* Rear Right force sensor complete triad loss trip [boolean] *)
    rTMR_RR_Force_VotedValue : REAL; (* Rear Right force 2oo3 voted output [N] *)

    (* 2oo3 TMR Triad 2 Internal Variables: 4-Wheel Optical Toe & Camber Angles [deg] *)
    rTMR_FL_Toe_Dev_AB : REAL; (* FL Toe channel A-B discrepancy [deg] *)
    rTMR_FL_Toe_Dev_BC : REAL; (* FL Toe channel B-C discrepancy [deg] *)
    rTMR_FL_Toe_Dev_CA : REAL; (* FL Toe channel C-A discrepancy [deg] *)
    tonTMR_FL_Toe_ChA_Discrep : TON;
    tonTMR_FL_Toe_ChB_Discrep : TON;
    tonTMR_FL_Toe_ChC_Discrep : TON;
    bTMR_FL_Toe_ChA_Fault : BOOL;
    bTMR_FL_Toe_ChB_Fault : BOOL;
    bTMR_FL_Toe_ChC_Fault : BOOL;
    bTMR_FL_Toe_Degraded_1oo2 : BOOL;
    bTMR_FL_Toe_Critical_Fail : BOOL;
    rTMR_FL_Toe_VotedValue : REAL; (* Front Left Toe 2oo3 voted angle [deg] *)

    rTMR_FR_Toe_Dev_AB : REAL; (* FR Toe channel A-B discrepancy [deg] *)
    rTMR_FR_Toe_Dev_BC : REAL; (* FR Toe channel B-C discrepancy [deg] *)
    rTMR_FR_Toe_Dev_CA : REAL; (* FR Toe channel C-A discrepancy [deg] *)
    tonTMR_FR_Toe_ChA_Discrep : TON;
    tonTMR_FR_Toe_ChB_Discrep : TON;
    tonTMR_FR_Toe_ChC_Discrep : TON;
    bTMR_FR_Toe_ChA_Fault : BOOL;
    bTMR_FR_Toe_ChB_Fault : BOOL;
    bTMR_FR_Toe_ChC_Fault : BOOL;
    bTMR_FR_Toe_Degraded_1oo2 : BOOL;
    bTMR_FR_Toe_Critical_Fail : BOOL;
    rTMR_FR_Toe_VotedValue : REAL; (* Front Right Toe 2oo3 voted angle [deg] *)

    rTMR_RL_Toe_Dev_AB : REAL; (* RL Toe channel A-B discrepancy [deg] *)
    rTMR_RL_Toe_Dev_BC : REAL; (* RL Toe channel B-C discrepancy [deg] *)
    rTMR_RL_Toe_Dev_CA : REAL; (* RL Toe channel C-A discrepancy [deg] *)
    tonTMR_RL_Toe_ChA_Discrep : TON;
    tonTMR_RL_Toe_ChB_Discrep : TON;
    tonTMR_RL_Toe_ChC_Discrep : TON;
    bTMR_RL_Toe_ChA_Fault : BOOL;
    bTMR_RL_Toe_ChB_Fault : BOOL;
    bTMR_RL_Toe_ChC_Fault : BOOL;
    bTMR_RL_Toe_Degraded_1oo2 : BOOL;
    bTMR_RL_Toe_Critical_Fail : BOOL;
    rTMR_RL_Toe_VotedValue : REAL; (* Rear Left Toe 2oo3 voted angle [deg] *)

    rTMR_RR_Toe_Dev_AB : REAL; (* RR Toe channel A-B discrepancy [deg] *)
    rTMR_RR_Toe_Dev_BC : REAL; (* RR Toe channel B-C discrepancy [deg] *)
    rTMR_RR_Toe_Dev_CA : REAL; (* RR Toe channel C-A discrepancy [deg] *)
    tonTMR_RR_Toe_ChA_Discrep : TON;
    tonTMR_RR_Toe_ChB_Discrep : TON;
    tonTMR_RR_Toe_ChC_Discrep : TON;
    bTMR_RR_Toe_ChA_Fault : BOOL;
    bTMR_RR_Toe_ChB_Fault : BOOL;
    bTMR_RR_Toe_ChC_Fault : BOOL;
    bTMR_RR_Toe_Degraded_1oo2 : BOOL;
    bTMR_RR_Toe_Critical_Fail : BOOL;
    rTMR_RR_Toe_VotedValue : REAL; (* Rear Right Toe 2oo3 voted angle [deg] *)

    rTMR_FL_Camber_Dev_AB : REAL; (* FL Camber channel A-B discrepancy [deg] *)
    rTMR_FL_Camber_Dev_BC : REAL; (* FL Camber channel B-C discrepancy [deg] *)
    rTMR_FL_Camber_Dev_CA : REAL; (* FL Camber channel C-A discrepancy [deg] *)
    tonTMR_FL_Camber_ChA_Discrep : TON;
    tonTMR_FL_Camber_ChB_Discrep : TON;
    tonTMR_FL_Camber_ChC_Discrep : TON;
    bTMR_FL_Camber_ChA_Fault : BOOL;
    bTMR_FL_Camber_ChB_Fault : BOOL;
    bTMR_FL_Camber_ChC_Fault : BOOL;
    bTMR_FL_Camber_Degraded_1oo2 : BOOL;
    bTMR_FL_Camber_Critical_Fail : BOOL;
    rTMR_FL_Camber_VotedValue : REAL; (* Front Left Camber voted angle [deg] *)

    rTMR_FR_Camber_Dev_AB : REAL; (* FR Camber channel A-B discrepancy [deg] *)
    rTMR_FR_Camber_Dev_BC : REAL; (* FR Camber channel B-C discrepancy [deg] *)
    rTMR_FR_Camber_Dev_CA : REAL; (* FR Camber channel C-A discrepancy [deg] *)
    tonTMR_FR_Camber_ChA_Discrep : TON;
    tonTMR_FR_Camber_ChB_Discrep : TON;
    tonTMR_FR_Camber_ChC_Discrep : TON;
    bTMR_FR_Camber_ChA_Fault : BOOL;
    bTMR_FR_Camber_ChB_Fault : BOOL;
    bTMR_FR_Camber_ChC_Fault : BOOL;
    bTMR_FR_Camber_Degraded_1oo2 : BOOL;
    bTMR_FR_Camber_Critical_Fail : BOOL;
    rTMR_FR_Camber_VotedValue : REAL; (* Front Right Camber voted angle [deg] *)

    rTMR_RL_Camber_Dev_AB : REAL; (* RL Camber channel A-B discrepancy [deg] *)
    rTMR_RL_Camber_Dev_BC : REAL; (* RL Camber channel B-C discrepancy [deg] *)
    rTMR_RL_Camber_Dev_CA : REAL; (* RL Camber channel C-A discrepancy [deg] *)
    tonTMR_RL_Camber_ChA_Discrep : TON;
    tonTMR_RL_Camber_ChB_Discrep : TON;
    tonTMR_RL_Camber_ChC_Discrep : TON;
    bTMR_RL_Camber_ChA_Fault : BOOL;
    bTMR_RL_Camber_ChB_Fault : BOOL;
    bTMR_RL_Camber_ChC_Fault : BOOL;
    bTMR_RL_Camber_Degraded_1oo2 : BOOL;
    bTMR_RL_Camber_Critical_Fail : BOOL;
    rTMR_RL_Camber_VotedValue : REAL; (* Rear Left Camber voted angle [deg] *)

    rTMR_RR_Camber_Dev_AB : REAL; (* RR Camber channel A-B discrepancy [deg] *)
    rTMR_RR_Camber_Dev_BC : REAL; (* RR Camber channel B-C discrepancy [deg] *)
    rTMR_RR_Camber_Dev_CA : REAL; (* RR Camber channel C-A discrepancy [deg] *)
    tonTMR_RR_Camber_ChA_Discrep : TON;
    tonTMR_RR_Camber_ChB_Discrep : TON;
    tonTMR_RR_Camber_ChC_Discrep : TON;
    bTMR_RR_Camber_ChA_Fault : BOOL;
    bTMR_RR_Camber_ChB_Fault : BOOL;
    bTMR_RR_Camber_ChC_Fault : BOOL;
    bTMR_RR_Camber_Degraded_1oo2 : BOOL;
    bTMR_RR_Camber_Critical_Fail : BOOL;
    rTMR_RR_Camber_VotedValue : REAL; (* Rear Right Camber voted angle [deg] *)

    (* 2oo3 TMR Triad 3 Internal Variables: 4-Corner Vehicle Ride Height Sensors [mm] *)
    rTMR_FL_Height_Dev_AB : REAL; tonTMR_FL_Height_ChA_Discrep : TON; tonTMR_FL_Height_ChB_Discrep : TON; tonTMR_FL_Height_ChC_Discrep : TON;
    rTMR_FL_Height_Dev_BC : REAL; bTMR_FL_Height_ChA_Fault : BOOL; bTMR_FL_Height_ChB_Fault : BOOL; bTMR_FL_Height_ChC_Fault : BOOL;
    rTMR_FL_Height_Dev_CA : REAL; bTMR_FL_Height_Degraded_1oo2 : BOOL; bTMR_FL_Height_Critical_Fail : BOOL; rTMR_FL_Height_VotedValue : REAL;

    rTMR_FR_Height_Dev_AB : REAL; tonTMR_FR_Height_ChA_Discrep : TON; tonTMR_FR_Height_ChB_Discrep : TON; tonTMR_FR_Height_ChC_Discrep : TON;
    rTMR_FR_Height_Dev_BC : REAL; bTMR_FR_Height_ChA_Fault : BOOL; bTMR_FR_Height_ChB_Fault : BOOL; bTMR_FR_Height_ChC_Fault : BOOL;
    rTMR_FR_Height_Dev_CA : REAL; bTMR_FR_Height_Degraded_1oo2 : BOOL; bTMR_FR_Height_Critical_Fail : BOOL; rTMR_FR_Height_VotedValue : REAL;

    rTMR_RL_Height_Dev_AB : REAL; tonTMR_RL_Height_ChA_Discrep : TON; tonTMR_RL_Height_ChB_Discrep : TON; tonTMR_RL_Height_ChC_Discrep : TON;
    rTMR_RL_Height_Dev_BC : REAL; bTMR_RL_Height_ChA_Fault : BOOL; bTMR_RL_Height_ChB_Fault : BOOL; bTMR_RL_Height_ChC_Fault : BOOL;
    rTMR_RL_Height_Dev_CA : REAL; bTMR_RL_Height_Degraded_1oo2 : BOOL; bTMR_RL_Height_Critical_Fail : BOOL; rTMR_RL_Height_VotedValue : REAL;

    rTMR_RR_Height_Dev_AB : REAL; tonTMR_RR_Height_ChA_Discrep : TON; tonTMR_RR_Height_ChB_Discrep : TON; tonTMR_RR_Height_ChC_Discrep : TON;
    rTMR_RR_Height_Dev_BC : REAL; bTMR_RR_Height_ChA_Fault : BOOL; bTMR_RR_Height_ChB_Fault : BOOL; bTMR_RR_Height_ChC_Fault : BOOL;
    rTMR_RR_Height_Dev_CA : REAL; bTMR_RR_Height_Degraded_1oo2 : BOOL; bTMR_RR_Height_Critical_Fail : BOOL; rTMR_RR_Height_VotedValue : REAL;

    (* 2oo3 TMR Triad 4 Internal Variables: ADAS Target Gantry Laser Rangefinders *)
    rTMR_Gantry_X_Dev_AB : REAL; rTMR_Gantry_X_Dev_BC : REAL; rTMR_Gantry_X_Dev_CA : REAL;
    tonTMR_Gantry_X_ChA_Discrep : TON; tonTMR_Gantry_X_ChB_Discrep : TON; tonTMR_Gantry_X_ChC_Discrep : TON;
    bTMR_Gantry_X_ChA_Fault : BOOL; bTMR_Gantry_X_ChB_Fault : BOOL; bTMR_Gantry_X_ChC_Fault : BOOL;
    bTMR_Gantry_X_Degraded_1oo2 : BOOL; bTMR_Gantry_X_Critical_Fail : BOOL; rTMR_Gantry_X_VotedValue : REAL;

    rTMR_Gantry_Y_Dev_AB : REAL; rTMR_Gantry_Y_Dev_BC : REAL; rTMR_Gantry_Y_Dev_CA : REAL;
    tonTMR_Gantry_Y_ChA_Discrep : TON; tonTMR_Gantry_Y_ChB_Discrep : TON; tonTMR_Gantry_Y_ChC_Discrep : TON;
    bTMR_Gantry_Y_ChA_Fault : BOOL; bTMR_Gantry_Y_ChB_Fault : BOOL; bTMR_Gantry_Y_ChC_Fault : BOOL;
    bTMR_Gantry_Y_Degraded_1oo2 : BOOL; bTMR_Gantry_Y_Critical_Fail : BOOL; rTMR_Gantry_Y_VotedValue : REAL;

    rTMR_Gantry_Z_Dev_AB : REAL; rTMR_Gantry_Z_Dev_BC : REAL; rTMR_Gantry_Z_Dev_CA : REAL;
    tonTMR_Gantry_Z_ChA_Discrep : TON; tonTMR_Gantry_Z_ChB_Discrep : TON; tonTMR_Gantry_Z_ChC_Discrep : TON;
    bTMR_Gantry_Z_ChA_Fault : BOOL; bTMR_Gantry_Z_ChB_Fault : BOOL; bTMR_Gantry_Z_ChC_Fault : BOOL;
    bTMR_Gantry_Z_Degraded_1oo2 : BOOL; bTMR_Gantry_Z_Critical_Fail : BOOL; rTMR_Gantry_Z_VotedValue : REAL;

    rTMR_Gantry_Yaw_Dev_AB : REAL; rTMR_Gantry_Yaw_Dev_BC : REAL; rTMR_Gantry_Yaw_Dev_CA : REAL;
    tonTMR_Gantry_Yaw_ChA_Discrep : TON; tonTMR_Gantry_Yaw_ChB_Discrep : TON; tonTMR_Gantry_Yaw_ChC_Discrep : TON;
    bTMR_Gantry_Yaw_ChA_Fault : BOOL; bTMR_Gantry_Yaw_ChB_Fault : BOOL; bTMR_Gantry_Yaw_ChC_Fault : BOOL;
    bTMR_Gantry_Yaw_Degraded_1oo2 : BOOL; bTMR_Gantry_Yaw_Critical_Fail : BOOL; rTMR_Gantry_Yaw_VotedValue : REAL;

    (* 2oo3 TMR Triad 5 Internal Variables: Steering Angle Metrology Triad [deg] *)
    rTMR_Steer_Dev_AB : REAL; rTMR_Steer_Dev_BC : REAL; rTMR_Steer_Dev_CA : REAL;
    tonTMR_Steer_ChA_Discrep : TON; tonTMR_Steer_ChB_Discrep : TON; tonTMR_Steer_ChC_Discrep : TON;
    bTMR_Steer_ChA_Fault : BOOL; bTMR_Steer_ChB_Fault : BOOL; bTMR_Steer_ChC_Fault : BOOL;
    bTMR_Steer_Degraded_1oo2 : BOOL; bTMR_Steer_Critical_Fail : BOOL; rTMR_Steer_VotedValue : REAL;

    (* First-Principles Cyber-Physical Observer & 8x8 State-Space Matrices *)
    rMatrixA_1_1 : REAL; (* Discrete state transition matrix A term row 1 col 1 *)
    rMatrixA_1_2 : REAL; (* Discrete state transition matrix A term row 1 col 2 *)
    rMatrixA_1_3 : REAL; (* Discrete state transition matrix A term row 1 col 3 *)
    rMatrixA_1_4 : REAL; (* Discrete state transition matrix A term row 1 col 4 *)
    rMatrixA_1_5 : REAL; (* Discrete state transition matrix A term row 1 col 5 *)
    rMatrixA_1_6 : REAL; (* Discrete state transition matrix A term row 1 col 6 *)
    rMatrixA_1_7 : REAL; (* Discrete state transition matrix A term row 1 col 7 *)
    rMatrixA_1_8 : REAL; (* Discrete state transition matrix A term row 1 col 8 *)
    rMatrixA_2_1 : REAL; (* Discrete state transition matrix A term row 2 col 1 *)
    rMatrixA_2_2 : REAL; (* Discrete state transition matrix A term row 2 col 2 *)
    rMatrixA_2_3 : REAL; (* Discrete state transition matrix A term row 2 col 3 *)
    rMatrixA_2_4 : REAL; (* Discrete state transition matrix A term row 2 col 4 *)
    rMatrixA_2_5 : REAL; (* Discrete state transition matrix A term row 2 col 5 *)
    rMatrixA_2_6 : REAL; (* Discrete state transition matrix A term row 2 col 6 *)
    rMatrixA_2_7 : REAL; (* Discrete state transition matrix A term row 2 col 7 *)
    rMatrixA_2_8 : REAL; (* Discrete state transition matrix A term row 2 col 8 *)
    rMatrixA_3_1 : REAL; (* Discrete state transition matrix A term row 3 col 1 *)
    rMatrixA_3_2 : REAL; (* Discrete state transition matrix A term row 3 col 2 *)
    rMatrixA_3_3 : REAL; (* Discrete state transition matrix A term row 3 col 3 *)
    rMatrixA_3_4 : REAL; (* Discrete state transition matrix A term row 3 col 4 *)
    rMatrixA_3_5 : REAL; (* Discrete state transition matrix A term row 3 col 5 *)
    rMatrixA_3_6 : REAL; (* Discrete state transition matrix A term row 3 col 6 *)
    rMatrixA_3_7 : REAL; (* Discrete state transition matrix A term row 3 col 7 *)
    rMatrixA_3_8 : REAL; (* Discrete state transition matrix A term row 3 col 8 *)
    rMatrixA_4_1 : REAL; (* Discrete state transition matrix A term row 4 col 1 *)
    rMatrixA_4_2 : REAL; (* Discrete state transition matrix A term row 4 col 2 *)
    rMatrixA_4_3 : REAL; (* Discrete state transition matrix A term row 4 col 3 *)
    rMatrixA_4_4 : REAL; (* Discrete state transition matrix A term row 4 col 4 *)
    rMatrixA_4_5 : REAL; (* Discrete state transition matrix A term row 4 col 5 *)
    rMatrixA_4_6 : REAL; (* Discrete state transition matrix A term row 4 col 6 *)
    rMatrixA_4_7 : REAL; (* Discrete state transition matrix A term row 4 col 7 *)
    rMatrixA_4_8 : REAL; (* Discrete state transition matrix A term row 4 col 8 *)
    rMatrixA_5_1 : REAL; (* Discrete state transition matrix A term row 5 col 1 *)
    rMatrixA_5_2 : REAL; (* Discrete state transition matrix A term row 5 col 2 *)
    rMatrixA_5_3 : REAL; (* Discrete state transition matrix A term row 5 col 3 *)
    rMatrixA_5_4 : REAL; (* Discrete state transition matrix A term row 5 col 4 *)
    rMatrixA_5_5 : REAL; (* Discrete state transition matrix A term row 5 col 5 *)
    rMatrixA_5_6 : REAL; (* Discrete state transition matrix A term row 5 col 6 *)
    rMatrixA_5_7 : REAL; (* Discrete state transition matrix A term row 5 col 7 *)
    rMatrixA_5_8 : REAL; (* Discrete state transition matrix A term row 5 col 8 *)
    rMatrixA_6_1 : REAL; (* Discrete state transition matrix A term row 6 col 1 *)
    rMatrixA_6_2 : REAL; (* Discrete state transition matrix A term row 6 col 2 *)
    rMatrixA_6_3 : REAL; (* Discrete state transition matrix A term row 6 col 3 *)
    rMatrixA_6_4 : REAL; (* Discrete state transition matrix A term row 6 col 4 *)
    rMatrixA_6_5 : REAL; (* Discrete state transition matrix A term row 6 col 5 *)
    rMatrixA_6_6 : REAL; (* Discrete state transition matrix A term row 6 col 6 *)
    rMatrixA_6_7 : REAL; (* Discrete state transition matrix A term row 6 col 7 *)
    rMatrixA_6_8 : REAL; (* Discrete state transition matrix A term row 6 col 8 *)
    rMatrixA_7_1 : REAL; (* Discrete state transition matrix A term row 7 col 1 *)
    rMatrixA_7_2 : REAL; (* Discrete state transition matrix A term row 7 col 2 *)
    rMatrixA_7_3 : REAL; (* Discrete state transition matrix A term row 7 col 3 *)
    rMatrixA_7_4 : REAL; (* Discrete state transition matrix A term row 7 col 4 *)
    rMatrixA_7_5 : REAL; (* Discrete state transition matrix A term row 7 col 5 *)
    rMatrixA_7_6 : REAL; (* Discrete state transition matrix A term row 7 col 6 *)
    rMatrixA_7_7 : REAL; (* Discrete state transition matrix A term row 7 col 7 *)
    rMatrixA_7_8 : REAL; (* Discrete state transition matrix A term row 7 col 8 *)
    rMatrixA_8_1 : REAL; (* Discrete state transition matrix A term row 8 col 1 *)
    rMatrixA_8_2 : REAL; (* Discrete state transition matrix A term row 8 col 2 *)
    rMatrixA_8_3 : REAL; (* Discrete state transition matrix A term row 8 col 3 *)
    rMatrixA_8_4 : REAL; (* Discrete state transition matrix A term row 8 col 4 *)
    rMatrixA_8_5 : REAL; (* Discrete state transition matrix A term row 8 col 5 *)
    rMatrixA_8_6 : REAL; (* Discrete state transition matrix A term row 8 col 6 *)
    rMatrixA_8_7 : REAL; (* Discrete state transition matrix A term row 8 col 7 *)
    rMatrixA_8_8 : REAL; (* Discrete state transition matrix A term row 8 col 8 *)
    rMatrixB_1_1 : REAL; (* Input coupling matrix B term row 1 col 1 *)
    rMatrixB_1_2 : REAL; (* Input coupling matrix B term row 1 col 2 *)
    rMatrixB_1_3 : REAL; (* Input coupling matrix B term row 1 col 3 *)
    rMatrixB_1_4 : REAL; (* Input coupling matrix B term row 1 col 4 *)
    rMatrixB_1_5 : REAL; (* Input coupling matrix B term row 1 col 5 *)
    rMatrixB_1_6 : REAL; (* Input coupling matrix B term row 1 col 6 *)
    rMatrixB_1_7 : REAL; (* Input coupling matrix B term row 1 col 7 *)
    rMatrixB_1_8 : REAL; (* Input coupling matrix B term row 1 col 8 *)
    rMatrixB_2_1 : REAL; (* Input coupling matrix B term row 2 col 1 *)
    rMatrixB_2_2 : REAL; (* Input coupling matrix B term row 2 col 2 *)
    rMatrixB_2_3 : REAL; (* Input coupling matrix B term row 2 col 3 *)
    rMatrixB_2_4 : REAL; (* Input coupling matrix B term row 2 col 4 *)
    rMatrixB_2_5 : REAL; (* Input coupling matrix B term row 2 col 5 *)
    rMatrixB_2_6 : REAL; (* Input coupling matrix B term row 2 col 6 *)
    rMatrixB_2_7 : REAL; (* Input coupling matrix B term row 2 col 7 *)
    rMatrixB_2_8 : REAL; (* Input coupling matrix B term row 2 col 8 *)
    rMatrixB_3_1 : REAL; (* Input coupling matrix B term row 3 col 1 *)
    rMatrixB_3_2 : REAL; (* Input coupling matrix B term row 3 col 2 *)
    rMatrixB_3_3 : REAL; (* Input coupling matrix B term row 3 col 3 *)
    rMatrixB_3_4 : REAL; (* Input coupling matrix B term row 3 col 4 *)
    rMatrixB_3_5 : REAL; (* Input coupling matrix B term row 3 col 5 *)
    rMatrixB_3_6 : REAL; (* Input coupling matrix B term row 3 col 6 *)
    rMatrixB_3_7 : REAL; (* Input coupling matrix B term row 3 col 7 *)
    rMatrixB_3_8 : REAL; (* Input coupling matrix B term row 3 col 8 *)
    rMatrixB_4_1 : REAL; (* Input coupling matrix B term row 4 col 1 *)
    rMatrixB_4_2 : REAL; (* Input coupling matrix B term row 4 col 2 *)
    rMatrixB_4_3 : REAL; (* Input coupling matrix B term row 4 col 3 *)
    rMatrixB_4_4 : REAL; (* Input coupling matrix B term row 4 col 4 *)
    rMatrixB_4_5 : REAL; (* Input coupling matrix B term row 4 col 5 *)
    rMatrixB_4_6 : REAL; (* Input coupling matrix B term row 4 col 6 *)
    rMatrixB_4_7 : REAL; (* Input coupling matrix B term row 4 col 7 *)
    rMatrixB_4_8 : REAL; (* Input coupling matrix B term row 4 col 8 *)
    rMatrixB_5_1 : REAL; (* Input coupling matrix B term row 5 col 1 *)
    rMatrixB_5_2 : REAL; (* Input coupling matrix B term row 5 col 2 *)
    rMatrixB_5_3 : REAL; (* Input coupling matrix B term row 5 col 3 *)
    rMatrixB_5_4 : REAL; (* Input coupling matrix B term row 5 col 4 *)
    rMatrixB_5_5 : REAL; (* Input coupling matrix B term row 5 col 5 *)
    rMatrixB_5_6 : REAL; (* Input coupling matrix B term row 5 col 6 *)
    rMatrixB_5_7 : REAL; (* Input coupling matrix B term row 5 col 7 *)
    rMatrixB_5_8 : REAL; (* Input coupling matrix B term row 5 col 8 *)
    rMatrixB_6_1 : REAL; (* Input coupling matrix B term row 6 col 1 *)
    rMatrixB_6_2 : REAL; (* Input coupling matrix B term row 6 col 2 *)
    rMatrixB_6_3 : REAL; (* Input coupling matrix B term row 6 col 3 *)
    rMatrixB_6_4 : REAL; (* Input coupling matrix B term row 6 col 4 *)
    rMatrixB_6_5 : REAL; (* Input coupling matrix B term row 6 col 5 *)
    rMatrixB_6_6 : REAL; (* Input coupling matrix B term row 6 col 6 *)
    rMatrixB_6_7 : REAL; (* Input coupling matrix B term row 6 col 7 *)
    rMatrixB_6_8 : REAL; (* Input coupling matrix B term row 6 col 8 *)
    rMatrixB_7_1 : REAL; (* Input coupling matrix B term row 7 col 1 *)
    rMatrixB_7_2 : REAL; (* Input coupling matrix B term row 7 col 2 *)
    rMatrixB_7_3 : REAL; (* Input coupling matrix B term row 7 col 3 *)
    rMatrixB_7_4 : REAL; (* Input coupling matrix B term row 7 col 4 *)
    rMatrixB_7_5 : REAL; (* Input coupling matrix B term row 7 col 5 *)
    rMatrixB_7_6 : REAL; (* Input coupling matrix B term row 7 col 6 *)
    rMatrixB_7_7 : REAL; (* Input coupling matrix B term row 7 col 7 *)
    rMatrixB_7_8 : REAL; (* Input coupling matrix B term row 7 col 8 *)
    rMatrixB_8_1 : REAL; (* Input coupling matrix B term row 8 col 1 *)
    rMatrixB_8_2 : REAL; (* Input coupling matrix B term row 8 col 2 *)
    rMatrixB_8_3 : REAL; (* Input coupling matrix B term row 8 col 3 *)
    rMatrixB_8_4 : REAL; (* Input coupling matrix B term row 8 col 4 *)
    rMatrixB_8_5 : REAL; (* Input coupling matrix B term row 8 col 5 *)
    rMatrixB_8_6 : REAL; (* Input coupling matrix B term row 8 col 6 *)
    rMatrixB_8_7 : REAL; (* Input coupling matrix B term row 8 col 7 *)
    rMatrixB_8_8 : REAL; (* Input coupling matrix B term row 8 col 8 *)
    rMatrixC_1_1 : REAL; (* State-to-measurement matrix C term row 1 col 1 *)
    rMatrixC_1_2 : REAL; (* State-to-measurement matrix C term row 1 col 2 *)
    rMatrixC_1_3 : REAL; (* State-to-measurement matrix C term row 1 col 3 *)
    rMatrixC_1_4 : REAL; (* State-to-measurement matrix C term row 1 col 4 *)
    rMatrixC_1_5 : REAL; (* State-to-measurement matrix C term row 1 col 5 *)
    rMatrixC_1_6 : REAL; (* State-to-measurement matrix C term row 1 col 6 *)
    rMatrixC_1_7 : REAL; (* State-to-measurement matrix C term row 1 col 7 *)
    rMatrixC_1_8 : REAL; (* State-to-measurement matrix C term row 1 col 8 *)
    rMatrixC_2_1 : REAL; (* State-to-measurement matrix C term row 2 col 1 *)
    rMatrixC_2_2 : REAL; (* State-to-measurement matrix C term row 2 col 2 *)
    rMatrixC_2_3 : REAL; (* State-to-measurement matrix C term row 2 col 3 *)
    rMatrixC_2_4 : REAL; (* State-to-measurement matrix C term row 2 col 4 *)
    rMatrixC_2_5 : REAL; (* State-to-measurement matrix C term row 2 col 5 *)
    rMatrixC_2_6 : REAL; (* State-to-measurement matrix C term row 2 col 6 *)
    rMatrixC_2_7 : REAL; (* State-to-measurement matrix C term row 2 col 7 *)
    rMatrixC_2_8 : REAL; (* State-to-measurement matrix C term row 2 col 8 *)
    rMatrixC_3_1 : REAL; (* State-to-measurement matrix C term row 3 col 1 *)
    rMatrixC_3_2 : REAL; (* State-to-measurement matrix C term row 3 col 2 *)
    rMatrixC_3_3 : REAL; (* State-to-measurement matrix C term row 3 col 3 *)
    rMatrixC_3_4 : REAL; (* State-to-measurement matrix C term row 3 col 4 *)
    rMatrixC_3_5 : REAL; (* State-to-measurement matrix C term row 3 col 5 *)
    rMatrixC_3_6 : REAL; (* State-to-measurement matrix C term row 3 col 6 *)
    rMatrixC_3_7 : REAL; (* State-to-measurement matrix C term row 3 col 7 *)
    rMatrixC_3_8 : REAL; (* State-to-measurement matrix C term row 3 col 8 *)
    rMatrixC_4_1 : REAL; (* State-to-measurement matrix C term row 4 col 1 *)
    rMatrixC_4_2 : REAL; (* State-to-measurement matrix C term row 4 col 2 *)
    rMatrixC_4_3 : REAL; (* State-to-measurement matrix C term row 4 col 3 *)
    rMatrixC_4_4 : REAL; (* State-to-measurement matrix C term row 4 col 4 *)
    rMatrixC_4_5 : REAL; (* State-to-measurement matrix C term row 4 col 5 *)
    rMatrixC_4_6 : REAL; (* State-to-measurement matrix C term row 4 col 6 *)
    rMatrixC_4_7 : REAL; (* State-to-measurement matrix C term row 4 col 7 *)
    rMatrixC_4_8 : REAL; (* State-to-measurement matrix C term row 4 col 8 *)
    rMatrixC_5_1 : REAL; (* State-to-measurement matrix C term row 5 col 1 *)
    rMatrixC_5_2 : REAL; (* State-to-measurement matrix C term row 5 col 2 *)
    rMatrixC_5_3 : REAL; (* State-to-measurement matrix C term row 5 col 3 *)
    rMatrixC_5_4 : REAL; (* State-to-measurement matrix C term row 5 col 4 *)
    rMatrixC_5_5 : REAL; (* State-to-measurement matrix C term row 5 col 5 *)
    rMatrixC_5_6 : REAL; (* State-to-measurement matrix C term row 5 col 6 *)
    rMatrixC_5_7 : REAL; (* State-to-measurement matrix C term row 5 col 7 *)
    rMatrixC_5_8 : REAL; (* State-to-measurement matrix C term row 5 col 8 *)
    rMatrixC_6_1 : REAL; (* State-to-measurement matrix C term row 6 col 1 *)
    rMatrixC_6_2 : REAL; (* State-to-measurement matrix C term row 6 col 2 *)
    rMatrixC_6_3 : REAL; (* State-to-measurement matrix C term row 6 col 3 *)
    rMatrixC_6_4 : REAL; (* State-to-measurement matrix C term row 6 col 4 *)
    rMatrixC_6_5 : REAL; (* State-to-measurement matrix C term row 6 col 5 *)
    rMatrixC_6_6 : REAL; (* State-to-measurement matrix C term row 6 col 6 *)
    rMatrixC_6_7 : REAL; (* State-to-measurement matrix C term row 6 col 7 *)
    rMatrixC_6_8 : REAL; (* State-to-measurement matrix C term row 6 col 8 *)
    rMatrixC_7_1 : REAL; (* State-to-measurement matrix C term row 7 col 1 *)
    rMatrixC_7_2 : REAL; (* State-to-measurement matrix C term row 7 col 2 *)
    rMatrixC_7_3 : REAL; (* State-to-measurement matrix C term row 7 col 3 *)
    rMatrixC_7_4 : REAL; (* State-to-measurement matrix C term row 7 col 4 *)
    rMatrixC_7_5 : REAL; (* State-to-measurement matrix C term row 7 col 5 *)
    rMatrixC_7_6 : REAL; (* State-to-measurement matrix C term row 7 col 6 *)
    rMatrixC_7_7 : REAL; (* State-to-measurement matrix C term row 7 col 7 *)
    rMatrixC_7_8 : REAL; (* State-to-measurement matrix C term row 7 col 8 *)
    rMatrixC_8_1 : REAL; (* State-to-measurement matrix C term row 8 col 1 *)
    rMatrixC_8_2 : REAL; (* State-to-measurement matrix C term row 8 col 2 *)
    rMatrixC_8_3 : REAL; (* State-to-measurement matrix C term row 8 col 3 *)
    rMatrixC_8_4 : REAL; (* State-to-measurement matrix C term row 8 col 4 *)
    rMatrixC_8_5 : REAL; (* State-to-measurement matrix C term row 8 col 5 *)
    rMatrixC_8_6 : REAL; (* State-to-measurement matrix C term row 8 col 6 *)
    rMatrixC_8_7 : REAL; (* State-to-measurement matrix C term row 8 col 7 *)
    rMatrixC_8_8 : REAL; (* State-to-measurement matrix C term row 8 col 8 *)
    rMatrixD_1_1 : REAL; (* Direct feedthrough matrix D term row 1 col 1 *)
    rMatrixD_1_2 : REAL; (* Direct feedthrough matrix D term row 1 col 2 *)
    rMatrixD_1_3 : REAL; (* Direct feedthrough matrix D term row 1 col 3 *)
    rMatrixD_1_4 : REAL; (* Direct feedthrough matrix D term row 1 col 4 *)
    rMatrixD_1_5 : REAL; (* Direct feedthrough matrix D term row 1 col 5 *)
    rMatrixD_1_6 : REAL; (* Direct feedthrough matrix D term row 1 col 6 *)
    rMatrixD_1_7 : REAL; (* Direct feedthrough matrix D term row 1 col 7 *)
    rMatrixD_1_8 : REAL; (* Direct feedthrough matrix D term row 1 col 8 *)
    rMatrixD_2_1 : REAL; (* Direct feedthrough matrix D term row 2 col 1 *)
    rMatrixD_2_2 : REAL; (* Direct feedthrough matrix D term row 2 col 2 *)
    rMatrixD_2_3 : REAL; (* Direct feedthrough matrix D term row 2 col 3 *)
    rMatrixD_2_4 : REAL; (* Direct feedthrough matrix D term row 2 col 4 *)
    rMatrixD_2_5 : REAL; (* Direct feedthrough matrix D term row 2 col 5 *)
    rMatrixD_2_6 : REAL; (* Direct feedthrough matrix D term row 2 col 6 *)
    rMatrixD_2_7 : REAL; (* Direct feedthrough matrix D term row 2 col 7 *)
    rMatrixD_2_8 : REAL; (* Direct feedthrough matrix D term row 2 col 8 *)
    rMatrixD_3_1 : REAL; (* Direct feedthrough matrix D term row 3 col 1 *)
    rMatrixD_3_2 : REAL; (* Direct feedthrough matrix D term row 3 col 2 *)
    rMatrixD_3_3 : REAL; (* Direct feedthrough matrix D term row 3 col 3 *)
    rMatrixD_3_4 : REAL; (* Direct feedthrough matrix D term row 3 col 4 *)
    rMatrixD_3_5 : REAL; (* Direct feedthrough matrix D term row 3 col 5 *)
    rMatrixD_3_6 : REAL; (* Direct feedthrough matrix D term row 3 col 6 *)
    rMatrixD_3_7 : REAL; (* Direct feedthrough matrix D term row 3 col 7 *)
    rMatrixD_3_8 : REAL; (* Direct feedthrough matrix D term row 3 col 8 *)
    rMatrixD_4_1 : REAL; (* Direct feedthrough matrix D term row 4 col 1 *)
    rMatrixD_4_2 : REAL; (* Direct feedthrough matrix D term row 4 col 2 *)
    rMatrixD_4_3 : REAL; (* Direct feedthrough matrix D term row 4 col 3 *)
    rMatrixD_4_4 : REAL; (* Direct feedthrough matrix D term row 4 col 4 *)
    rMatrixD_4_5 : REAL; (* Direct feedthrough matrix D term row 4 col 5 *)
    rMatrixD_4_6 : REAL; (* Direct feedthrough matrix D term row 4 col 6 *)
    rMatrixD_4_7 : REAL; (* Direct feedthrough matrix D term row 4 col 7 *)
    rMatrixD_4_8 : REAL; (* Direct feedthrough matrix D term row 4 col 8 *)
    rMatrixD_5_1 : REAL; (* Direct feedthrough matrix D term row 5 col 1 *)
    rMatrixD_5_2 : REAL; (* Direct feedthrough matrix D term row 5 col 2 *)
    rMatrixD_5_3 : REAL; (* Direct feedthrough matrix D term row 5 col 3 *)
    rMatrixD_5_4 : REAL; (* Direct feedthrough matrix D term row 5 col 4 *)
    rMatrixD_5_5 : REAL; (* Direct feedthrough matrix D term row 5 col 5 *)
    rMatrixD_5_6 : REAL; (* Direct feedthrough matrix D term row 5 col 6 *)
    rMatrixD_5_7 : REAL; (* Direct feedthrough matrix D term row 5 col 7 *)
    rMatrixD_5_8 : REAL; (* Direct feedthrough matrix D term row 5 col 8 *)
    rMatrixD_6_1 : REAL; (* Direct feedthrough matrix D term row 6 col 1 *)
    rMatrixD_6_2 : REAL; (* Direct feedthrough matrix D term row 6 col 2 *)
    rMatrixD_6_3 : REAL; (* Direct feedthrough matrix D term row 6 col 3 *)
    rMatrixD_6_4 : REAL; (* Direct feedthrough matrix D term row 6 col 4 *)
    rMatrixD_6_5 : REAL; (* Direct feedthrough matrix D term row 6 col 5 *)
    rMatrixD_6_6 : REAL; (* Direct feedthrough matrix D term row 6 col 6 *)
    rMatrixD_6_7 : REAL; (* Direct feedthrough matrix D term row 6 col 7 *)
    rMatrixD_6_8 : REAL; (* Direct feedthrough matrix D term row 6 col 8 *)
    rMatrixD_7_1 : REAL; (* Direct feedthrough matrix D term row 7 col 1 *)
    rMatrixD_7_2 : REAL; (* Direct feedthrough matrix D term row 7 col 2 *)
    rMatrixD_7_3 : REAL; (* Direct feedthrough matrix D term row 7 col 3 *)
    rMatrixD_7_4 : REAL; (* Direct feedthrough matrix D term row 7 col 4 *)
    rMatrixD_7_5 : REAL; (* Direct feedthrough matrix D term row 7 col 5 *)
    rMatrixD_7_6 : REAL; (* Direct feedthrough matrix D term row 7 col 6 *)
    rMatrixD_7_7 : REAL; (* Direct feedthrough matrix D term row 7 col 7 *)
    rMatrixD_7_8 : REAL; (* Direct feedthrough matrix D term row 7 col 8 *)
    rMatrixD_8_1 : REAL; (* Direct feedthrough matrix D term row 8 col 1 *)
    rMatrixD_8_2 : REAL; (* Direct feedthrough matrix D term row 8 col 2 *)
    rMatrixD_8_3 : REAL; (* Direct feedthrough matrix D term row 8 col 3 *)
    rMatrixD_8_4 : REAL; (* Direct feedthrough matrix D term row 8 col 4 *)
    rMatrixD_8_5 : REAL; (* Direct feedthrough matrix D term row 8 col 5 *)
    rMatrixD_8_6 : REAL; (* Direct feedthrough matrix D term row 8 col 6 *)
    rMatrixD_8_7 : REAL; (* Direct feedthrough matrix D term row 8 col 7 *)
    rMatrixD_8_8 : REAL; (* Direct feedthrough matrix D term row 8 col 8 *)
    rMatrixL_1_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 1 *)
    rMatrixL_1_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 2 *)
    rMatrixL_1_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 3 *)
    rMatrixL_1_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 4 *)
    rMatrixL_1_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 5 *)
    rMatrixL_1_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 6 *)
    rMatrixL_1_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 7 *)
    rMatrixL_1_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 1 col 8 *)
    rMatrixL_2_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 1 *)
    rMatrixL_2_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 2 *)
    rMatrixL_2_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 3 *)
    rMatrixL_2_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 4 *)
    rMatrixL_2_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 5 *)
    rMatrixL_2_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 6 *)
    rMatrixL_2_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 7 *)
    rMatrixL_2_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 2 col 8 *)
    rMatrixL_3_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 1 *)
    rMatrixL_3_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 2 *)
    rMatrixL_3_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 3 *)
    rMatrixL_3_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 4 *)
    rMatrixL_3_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 5 *)
    rMatrixL_3_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 6 *)
    rMatrixL_3_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 7 *)
    rMatrixL_3_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 3 col 8 *)
    rMatrixL_4_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 1 *)
    rMatrixL_4_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 2 *)
    rMatrixL_4_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 3 *)
    rMatrixL_4_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 4 *)
    rMatrixL_4_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 5 *)
    rMatrixL_4_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 6 *)
    rMatrixL_4_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 7 *)
    rMatrixL_4_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 4 col 8 *)
    rMatrixL_5_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 1 *)
    rMatrixL_5_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 2 *)
    rMatrixL_5_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 3 *)
    rMatrixL_5_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 4 *)
    rMatrixL_5_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 5 *)
    rMatrixL_5_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 6 *)
    rMatrixL_5_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 7 *)
    rMatrixL_5_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 5 col 8 *)
    rMatrixL_6_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 1 *)
    rMatrixL_6_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 2 *)
    rMatrixL_6_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 3 *)
    rMatrixL_6_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 4 *)
    rMatrixL_6_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 5 *)
    rMatrixL_6_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 6 *)
    rMatrixL_6_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 7 *)
    rMatrixL_6_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 6 col 8 *)
    rMatrixL_7_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 1 *)
    rMatrixL_7_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 2 *)
    rMatrixL_7_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 3 *)
    rMatrixL_7_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 4 *)
    rMatrixL_7_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 5 *)
    rMatrixL_7_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 6 *)
    rMatrixL_7_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 7 *)
    rMatrixL_7_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 7 col 8 *)
    rMatrixL_8_1 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 1 *)
    rMatrixL_8_2 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 2 *)
    rMatrixL_8_3 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 3 *)
    rMatrixL_8_4 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 4 *)
    rMatrixL_8_5 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 5 *)
    rMatrixL_8_6 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 6 *)
    rMatrixL_8_7 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 7 *)
    rMatrixL_8_8 : REAL; (* Kalman / Luenberger observer gain matrix L term row 8 col 8 *)

    (* State Vector x[k], Predicted x_next[k+1], Residual e_y[k], and Control u[k] *)
    rStateX_Est_1 : REAL; (* Observer estimated state variable x[1] *)
    rStateX_Pred_1 : REAL; (* Prior model state prediction x_hat[1] *)
    rObs_Residual_Y_1 : REAL; (* Measurement innovation residual y[1] - y_hat[1] *)
    rControlU_1 : REAL; (* Observer control input variable u[1] *)
    rMeasureY_1 : REAL; (* Process physical measurement vector y[1] *)
    rStateX_Est_2 : REAL; (* Observer estimated state variable x[2] *)
    rStateX_Pred_2 : REAL; (* Prior model state prediction x_hat[2] *)
    rObs_Residual_Y_2 : REAL; (* Measurement innovation residual y[2] - y_hat[2] *)
    rControlU_2 : REAL; (* Observer control input variable u[2] *)
    rMeasureY_2 : REAL; (* Process physical measurement vector y[2] *)
    rStateX_Est_3 : REAL; (* Observer estimated state variable x[3] *)
    rStateX_Pred_3 : REAL; (* Prior model state prediction x_hat[3] *)
    rObs_Residual_Y_3 : REAL; (* Measurement innovation residual y[3] - y_hat[3] *)
    rControlU_3 : REAL; (* Observer control input variable u[3] *)
    rMeasureY_3 : REAL; (* Process physical measurement vector y[3] *)
    rStateX_Est_4 : REAL; (* Observer estimated state variable x[4] *)
    rStateX_Pred_4 : REAL; (* Prior model state prediction x_hat[4] *)
    rObs_Residual_Y_4 : REAL; (* Measurement innovation residual y[4] - y_hat[4] *)
    rControlU_4 : REAL; (* Observer control input variable u[4] *)
    rMeasureY_4 : REAL; (* Process physical measurement vector y[4] *)
    rStateX_Est_5 : REAL; (* Observer estimated state variable x[5] *)
    rStateX_Pred_5 : REAL; (* Prior model state prediction x_hat[5] *)
    rObs_Residual_Y_5 : REAL; (* Measurement innovation residual y[5] - y_hat[5] *)
    rControlU_5 : REAL; (* Observer control input variable u[5] *)
    rMeasureY_5 : REAL; (* Process physical measurement vector y[5] *)
    rStateX_Est_6 : REAL; (* Observer estimated state variable x[6] *)
    rStateX_Pred_6 : REAL; (* Prior model state prediction x_hat[6] *)
    rObs_Residual_Y_6 : REAL; (* Measurement innovation residual y[6] - y_hat[6] *)
    rControlU_6 : REAL; (* Observer control input variable u[6] *)
    rMeasureY_6 : REAL; (* Process physical measurement vector y[6] *)
    rStateX_Est_7 : REAL; (* Observer estimated state variable x[7] *)
    rStateX_Pred_7 : REAL; (* Prior model state prediction x_hat[7] *)
    rObs_Residual_Y_7 : REAL; (* Measurement innovation residual y[7] - y_hat[7] *)
    rControlU_7 : REAL; (* Observer control input variable u[7] *)
    rMeasureY_7 : REAL; (* Process physical measurement vector y[7] *)
    rStateX_Est_8 : REAL; (* Observer estimated state variable x[8] *)
    rStateX_Pred_8 : REAL; (* Prior model state prediction x_hat[8] *)
    rObs_Residual_Y_8 : REAL; (* Measurement innovation residual y[8] - y_hat[8] *)
    rControlU_8 : REAL; (* Observer control input variable u[8] *)
    rMeasureY_8 : REAL; (* Process physical measurement vector y[8] *)

    (* 3D Spatial Geometry, Ackermann Steering Kinematics & Suspension Compliance Variables *)
    rTrackWidth_Front_mm : REAL := 1620.0; (* Vehicle front axle nominal track width [mm] *)
    rTrackWidth_Rear_mm : REAL := 1635.0; (* Vehicle rear axle nominal track width [mm] *)
    rWheelbase_mm : REAL := 2850.0; (* Longitudinal vehicle wheelbase dimension [mm] *)
    rTireEffectiveRadius_mm : REAL := 335.0; (* Loaded tire rolling radius [mm] *)
    rTurntableBushingCompliance_deg_per_kN : REAL := 0.045; (* Suspension rubber bushing elastokinematic deflection compliance [deg/kN] *)
    rFL_ElastokinematicToeDelta_deg : REAL; (* FL toe deflection under turntable scrub reaction force [deg] *)
    rFR_ElastokinematicToeDelta_deg : REAL; (* FR toe deflection under turntable scrub reaction force [deg] *)
    rRL_ElastokinematicToeDelta_deg : REAL; (* RL toe deflection under turntable scrub reaction force [deg] *)
    rRR_ElastokinematicToeDelta_deg : REAL; (* RR toe deflection under turntable scrub reaction force [deg] *)
    rRearAxleMidpoint_X : REAL; (* Spatial coordinate of rear axle geometric center X [mm] *)
    rRearAxleMidpoint_Y : REAL; (* Spatial coordinate of rear axle geometric center Y [mm] *)
    rFrontAxleMidpoint_X : REAL; (* Spatial coordinate of front axle geometric center X [mm] *)
    rFrontAxleMidpoint_Y : REAL; (* Spatial coordinate of front axle geometric center Y [mm] *)
    rGeometricCenterlineAngle_rad : REAL; (* Vector angle connecting rear and front axle midpoints [rad] *)
    rRearThrustLineAngle_rad : REAL; (* Directional thrust angle vector derived from rear toe split [rad] *)
    rAckermannLeftAngle_deg : REAL; (* Theoretical kinematic Ackermann angle for front left wheel [deg] *)
    rAckermannRightAngle_deg : REAL; (* Theoretical kinematic Ackermann angle for front right wheel [deg] *)
    rKingpinInclination_FL_deg : REAL; (* Calculated front left kingpin inclination (KPI) [deg] *)
    rKingpinInclination_FR_deg : REAL; (* Calculated front right kingpin inclination (KPI) [deg] *)
    rCasterAngle_FL_deg : REAL; (* Front Left steering axis longitudinal caster angle [deg] *)
    rCasterAngle_FR_deg : REAL; (* Front Right steering axis longitudinal caster angle [deg] *)

    (* 3D ADAS Camera Extrinsic Rotation Matrix R_cam (Pitch, Yaw, Roll) *)
    rRotMatrix_Cam_1_1 : REAL; (* Camera extrinsic rotation matrix term R[1,1] *)
    rRotMatrix_Cam_1_2 : REAL; (* Camera extrinsic rotation matrix term R[1,2] *)
    rRotMatrix_Cam_1_3 : REAL; (* Camera extrinsic rotation matrix term R[1,3] *)
    rRotMatrix_Cam_2_1 : REAL; (* Camera extrinsic rotation matrix term R[2,1] *)
    rRotMatrix_Cam_2_2 : REAL; (* Camera extrinsic rotation matrix term R[2,2] *)
    rRotMatrix_Cam_2_3 : REAL; (* Camera extrinsic rotation matrix term R[2,3] *)
    rRotMatrix_Cam_3_1 : REAL; (* Camera extrinsic rotation matrix term R[3,1] *)
    rRotMatrix_Cam_3_2 : REAL; (* Camera extrinsic rotation matrix term R[3,2] *)
    rRotMatrix_Cam_3_3 : REAL; (* Camera extrinsic rotation matrix term R[3,3] *)
    rCam_TargetPoint_X_mm : REAL; (* Projected target point coordinates in vehicle coordinate frame X [mm] *)
    rCam_TargetPoint_Y_mm : REAL; (* Projected target point coordinates in vehicle coordinate frame Y [mm] *)
    rCam_TargetPoint_Z_mm : REAL; (* Projected target point coordinates in vehicle coordinate frame Z [mm] *)
    rCam_ImagePlane_U_px : REAL; (* Pinhole projection coordinate U on image sensor [px] *)
    rCam_ImagePlane_V_px : REAL; (* Pinhole projection coordinate V on image sensor [px] *)

    (* Model Predictive Control (MPC) Horizon N=8 Unrolled Variables & Weights *)
    (* Diagonal Q State Weights (8 terms) *)
    rWeightQ_1 : REAL; (* MPC quadratic state deviation penalty for state 1 *)
    rWeightQ_2 : REAL; (* MPC quadratic state deviation penalty for state 2 *)
    rWeightQ_3 : REAL; (* MPC quadratic state deviation penalty for state 3 *)
    rWeightQ_4 : REAL; (* MPC quadratic state deviation penalty for state 4 *)
    rWeightQ_5 : REAL; (* MPC quadratic state deviation penalty for state 5 *)
    rWeightQ_6 : REAL; (* MPC quadratic state deviation penalty for state 6 *)
    rWeightQ_7 : REAL; (* MPC quadratic state deviation penalty for state 7 *)
    rWeightQ_8 : REAL; (* MPC quadratic state deviation penalty for state 8 *)
    (* Diagonal R Control Input Weights (8 terms) *)
    rWeightR_1 : REAL; (* MPC actuator rate penalty for control channel 1 *)
    rWeightR_2 : REAL; (* MPC actuator rate penalty for control channel 2 *)
    rWeightR_3 : REAL; (* MPC actuator rate penalty for control channel 3 *)
    rWeightR_4 : REAL; (* MPC actuator rate penalty for control channel 4 *)
    rWeightR_5 : REAL; (* MPC actuator rate penalty for control channel 5 *)
    rWeightR_6 : REAL; (* MPC actuator rate penalty for control channel 6 *)
    rWeightR_7 : REAL; (* MPC actuator rate penalty for control channel 7 *)
    rWeightR_8 : REAL; (* MPC actuator rate penalty for control channel 8 *)
    (* Diagonal P Terminal State Weights (8 terms) *)
    rWeightP_1 : REAL; (* MPC terminal state penalty for state 1 *)
    rWeightP_2 : REAL; (* MPC terminal state penalty for state 2 *)
    rWeightP_3 : REAL; (* MPC terminal state penalty for state 3 *)
    rWeightP_4 : REAL; (* MPC terminal state penalty for state 4 *)
    rWeightP_5 : REAL; (* MPC terminal state penalty for state 5 *)
    rWeightP_6 : REAL; (* MPC terminal state penalty for state 6 *)
    rWeightP_7 : REAL; (* MPC terminal state penalty for state 7 *)
    rWeightP_8 : REAL; (* MPC terminal state penalty for state 8 *)

    (* MPC Trajectory Vectors: States x_pred[0..8][1..8] and Controls u_pred[0..7][1..8] *)
    rMPC_x_pred_k0_s1 : REAL; (* MPC stage 0 predicted state 1 *)
    rMPC_x_pred_k0_s2 : REAL; (* MPC stage 0 predicted state 2 *)
    rMPC_x_pred_k0_s3 : REAL; (* MPC stage 0 predicted state 3 *)
    rMPC_x_pred_k0_s4 : REAL; (* MPC stage 0 predicted state 4 *)
    rMPC_x_pred_k0_s5 : REAL; (* MPC stage 0 predicted state 5 *)
    rMPC_x_pred_k0_s6 : REAL; (* MPC stage 0 predicted state 6 *)
    rMPC_x_pred_k0_s7 : REAL; (* MPC stage 0 predicted state 7 *)
    rMPC_x_pred_k0_s8 : REAL; (* MPC stage 0 predicted state 8 *)
    rMPC_x_pred_k1_s1 : REAL; (* MPC stage 1 predicted state 1 *)
    rMPC_x_pred_k1_s2 : REAL; (* MPC stage 1 predicted state 2 *)
    rMPC_x_pred_k1_s3 : REAL; (* MPC stage 1 predicted state 3 *)
    rMPC_x_pred_k1_s4 : REAL; (* MPC stage 1 predicted state 4 *)
    rMPC_x_pred_k1_s5 : REAL; (* MPC stage 1 predicted state 5 *)
    rMPC_x_pred_k1_s6 : REAL; (* MPC stage 1 predicted state 6 *)
    rMPC_x_pred_k1_s7 : REAL; (* MPC stage 1 predicted state 7 *)
    rMPC_x_pred_k1_s8 : REAL; (* MPC stage 1 predicted state 8 *)
    rMPC_x_pred_k2_s1 : REAL; (* MPC stage 2 predicted state 1 *)
    rMPC_x_pred_k2_s2 : REAL; (* MPC stage 2 predicted state 2 *)
    rMPC_x_pred_k2_s3 : REAL; (* MPC stage 2 predicted state 3 *)
    rMPC_x_pred_k2_s4 : REAL; (* MPC stage 2 predicted state 4 *)
    rMPC_x_pred_k2_s5 : REAL; (* MPC stage 2 predicted state 5 *)
    rMPC_x_pred_k2_s6 : REAL; (* MPC stage 2 predicted state 6 *)
    rMPC_x_pred_k2_s7 : REAL; (* MPC stage 2 predicted state 7 *)
    rMPC_x_pred_k2_s8 : REAL; (* MPC stage 2 predicted state 8 *)
    rMPC_x_pred_k3_s1 : REAL; (* MPC stage 3 predicted state 1 *)
    rMPC_x_pred_k3_s2 : REAL; (* MPC stage 3 predicted state 2 *)
    rMPC_x_pred_k3_s3 : REAL; (* MPC stage 3 predicted state 3 *)
    rMPC_x_pred_k3_s4 : REAL; (* MPC stage 3 predicted state 4 *)
    rMPC_x_pred_k3_s5 : REAL; (* MPC stage 3 predicted state 5 *)
    rMPC_x_pred_k3_s6 : REAL; (* MPC stage 3 predicted state 6 *)
    rMPC_x_pred_k3_s7 : REAL; (* MPC stage 3 predicted state 7 *)
    rMPC_x_pred_k3_s8 : REAL; (* MPC stage 3 predicted state 8 *)
    rMPC_x_pred_k4_s1 : REAL; (* MPC stage 4 predicted state 1 *)
    rMPC_x_pred_k4_s2 : REAL; (* MPC stage 4 predicted state 2 *)
    rMPC_x_pred_k4_s3 : REAL; (* MPC stage 4 predicted state 3 *)
    rMPC_x_pred_k4_s4 : REAL; (* MPC stage 4 predicted state 4 *)
    rMPC_x_pred_k4_s5 : REAL; (* MPC stage 4 predicted state 5 *)
    rMPC_x_pred_k4_s6 : REAL; (* MPC stage 4 predicted state 6 *)
    rMPC_x_pred_k4_s7 : REAL; (* MPC stage 4 predicted state 7 *)
    rMPC_x_pred_k4_s8 : REAL; (* MPC stage 4 predicted state 8 *)
    rMPC_x_pred_k5_s1 : REAL; (* MPC stage 5 predicted state 1 *)
    rMPC_x_pred_k5_s2 : REAL; (* MPC stage 5 predicted state 2 *)
    rMPC_x_pred_k5_s3 : REAL; (* MPC stage 5 predicted state 3 *)
    rMPC_x_pred_k5_s4 : REAL; (* MPC stage 5 predicted state 4 *)
    rMPC_x_pred_k5_s5 : REAL; (* MPC stage 5 predicted state 5 *)
    rMPC_x_pred_k5_s6 : REAL; (* MPC stage 5 predicted state 6 *)
    rMPC_x_pred_k5_s7 : REAL; (* MPC stage 5 predicted state 7 *)
    rMPC_x_pred_k5_s8 : REAL; (* MPC stage 5 predicted state 8 *)
    rMPC_x_pred_k6_s1 : REAL; (* MPC stage 6 predicted state 1 *)
    rMPC_x_pred_k6_s2 : REAL; (* MPC stage 6 predicted state 2 *)
    rMPC_x_pred_k6_s3 : REAL; (* MPC stage 6 predicted state 3 *)
    rMPC_x_pred_k6_s4 : REAL; (* MPC stage 6 predicted state 4 *)
    rMPC_x_pred_k6_s5 : REAL; (* MPC stage 6 predicted state 5 *)
    rMPC_x_pred_k6_s6 : REAL; (* MPC stage 6 predicted state 6 *)
    rMPC_x_pred_k6_s7 : REAL; (* MPC stage 6 predicted state 7 *)
    rMPC_x_pred_k6_s8 : REAL; (* MPC stage 6 predicted state 8 *)
    rMPC_x_pred_k7_s1 : REAL; (* MPC stage 7 predicted state 1 *)
    rMPC_x_pred_k7_s2 : REAL; (* MPC stage 7 predicted state 2 *)
    rMPC_x_pred_k7_s3 : REAL; (* MPC stage 7 predicted state 3 *)
    rMPC_x_pred_k7_s4 : REAL; (* MPC stage 7 predicted state 4 *)
    rMPC_x_pred_k7_s5 : REAL; (* MPC stage 7 predicted state 5 *)
    rMPC_x_pred_k7_s6 : REAL; (* MPC stage 7 predicted state 6 *)
    rMPC_x_pred_k7_s7 : REAL; (* MPC stage 7 predicted state 7 *)
    rMPC_x_pred_k7_s8 : REAL; (* MPC stage 7 predicted state 8 *)
    rMPC_x_pred_k8_s1 : REAL; (* MPC stage 8 predicted state 1 *)
    rMPC_x_pred_k8_s2 : REAL; (* MPC stage 8 predicted state 2 *)
    rMPC_x_pred_k8_s3 : REAL; (* MPC stage 8 predicted state 3 *)
    rMPC_x_pred_k8_s4 : REAL; (* MPC stage 8 predicted state 4 *)
    rMPC_x_pred_k8_s5 : REAL; (* MPC stage 8 predicted state 5 *)
    rMPC_x_pred_k8_s6 : REAL; (* MPC stage 8 predicted state 6 *)
    rMPC_x_pred_k8_s7 : REAL; (* MPC stage 8 predicted state 7 *)
    rMPC_x_pred_k8_s8 : REAL; (* MPC stage 8 predicted state 8 *)
    rMPC_u_pred_k0_u1 : REAL; (* MPC stage 0 control input 1 *)
    rMPC_u_pred_k0_u2 : REAL; (* MPC stage 0 control input 2 *)
    rMPC_u_pred_k0_u3 : REAL; (* MPC stage 0 control input 3 *)
    rMPC_u_pred_k0_u4 : REAL; (* MPC stage 0 control input 4 *)
    rMPC_u_pred_k0_u5 : REAL; (* MPC stage 0 control input 5 *)
    rMPC_u_pred_k0_u6 : REAL; (* MPC stage 0 control input 6 *)
    rMPC_u_pred_k0_u7 : REAL; (* MPC stage 0 control input 7 *)
    rMPC_u_pred_k0_u8 : REAL; (* MPC stage 0 control input 8 *)
    rMPC_u_pred_k1_u1 : REAL; (* MPC stage 1 control input 1 *)
    rMPC_u_pred_k1_u2 : REAL; (* MPC stage 1 control input 2 *)
    rMPC_u_pred_k1_u3 : REAL; (* MPC stage 1 control input 3 *)
    rMPC_u_pred_k1_u4 : REAL; (* MPC stage 1 control input 4 *)
    rMPC_u_pred_k1_u5 : REAL; (* MPC stage 1 control input 5 *)
    rMPC_u_pred_k1_u6 : REAL; (* MPC stage 1 control input 6 *)
    rMPC_u_pred_k1_u7 : REAL; (* MPC stage 1 control input 7 *)
    rMPC_u_pred_k1_u8 : REAL; (* MPC stage 1 control input 8 *)
    rMPC_u_pred_k2_u1 : REAL; (* MPC stage 2 control input 1 *)
    rMPC_u_pred_k2_u2 : REAL; (* MPC stage 2 control input 2 *)
    rMPC_u_pred_k2_u3 : REAL; (* MPC stage 2 control input 3 *)
    rMPC_u_pred_k2_u4 : REAL; (* MPC stage 2 control input 4 *)
    rMPC_u_pred_k2_u5 : REAL; (* MPC stage 2 control input 5 *)
    rMPC_u_pred_k2_u6 : REAL; (* MPC stage 2 control input 6 *)
    rMPC_u_pred_k2_u7 : REAL; (* MPC stage 2 control input 7 *)
    rMPC_u_pred_k2_u8 : REAL; (* MPC stage 2 control input 8 *)
    rMPC_u_pred_k3_u1 : REAL; (* MPC stage 3 control input 1 *)
    rMPC_u_pred_k3_u2 : REAL; (* MPC stage 3 control input 2 *)
    rMPC_u_pred_k3_u3 : REAL; (* MPC stage 3 control input 3 *)
    rMPC_u_pred_k3_u4 : REAL; (* MPC stage 3 control input 4 *)
    rMPC_u_pred_k3_u5 : REAL; (* MPC stage 3 control input 5 *)
    rMPC_u_pred_k3_u6 : REAL; (* MPC stage 3 control input 6 *)
    rMPC_u_pred_k3_u7 : REAL; (* MPC stage 3 control input 7 *)
    rMPC_u_pred_k3_u8 : REAL; (* MPC stage 3 control input 8 *)
    rMPC_u_pred_k4_u1 : REAL; (* MPC stage 4 control input 1 *)
    rMPC_u_pred_k4_u2 : REAL; (* MPC stage 4 control input 2 *)
    rMPC_u_pred_k4_u3 : REAL; (* MPC stage 4 control input 3 *)
    rMPC_u_pred_k4_u4 : REAL; (* MPC stage 4 control input 4 *)
    rMPC_u_pred_k4_u5 : REAL; (* MPC stage 4 control input 5 *)
    rMPC_u_pred_k4_u6 : REAL; (* MPC stage 4 control input 6 *)
    rMPC_u_pred_k4_u7 : REAL; (* MPC stage 4 control input 7 *)
    rMPC_u_pred_k4_u8 : REAL; (* MPC stage 4 control input 8 *)
    rMPC_u_pred_k5_u1 : REAL; (* MPC stage 5 control input 1 *)
    rMPC_u_pred_k5_u2 : REAL; (* MPC stage 5 control input 2 *)
    rMPC_u_pred_k5_u3 : REAL; (* MPC stage 5 control input 3 *)
    rMPC_u_pred_k5_u4 : REAL; (* MPC stage 5 control input 4 *)
    rMPC_u_pred_k5_u5 : REAL; (* MPC stage 5 control input 5 *)
    rMPC_u_pred_k5_u6 : REAL; (* MPC stage 5 control input 6 *)
    rMPC_u_pred_k5_u7 : REAL; (* MPC stage 5 control input 7 *)
    rMPC_u_pred_k5_u8 : REAL; (* MPC stage 5 control input 8 *)
    rMPC_u_pred_k6_u1 : REAL; (* MPC stage 6 control input 1 *)
    rMPC_u_pred_k6_u2 : REAL; (* MPC stage 6 control input 2 *)
    rMPC_u_pred_k6_u3 : REAL; (* MPC stage 6 control input 3 *)
    rMPC_u_pred_k6_u4 : REAL; (* MPC stage 6 control input 4 *)
    rMPC_u_pred_k6_u5 : REAL; (* MPC stage 6 control input 5 *)
    rMPC_u_pred_k6_u6 : REAL; (* MPC stage 6 control input 6 *)
    rMPC_u_pred_k6_u7 : REAL; (* MPC stage 6 control input 7 *)
    rMPC_u_pred_k6_u8 : REAL; (* MPC stage 6 control input 8 *)
    rMPC_u_pred_k7_u1 : REAL; (* MPC stage 7 control input 1 *)
    rMPC_u_pred_k7_u2 : REAL; (* MPC stage 7 control input 2 *)
    rMPC_u_pred_k7_u3 : REAL; (* MPC stage 7 control input 3 *)
    rMPC_u_pred_k7_u4 : REAL; (* MPC stage 7 control input 4 *)
    rMPC_u_pred_k7_u5 : REAL; (* MPC stage 7 control input 5 *)
    rMPC_u_pred_k7_u6 : REAL; (* MPC stage 7 control input 6 *)
    rMPC_u_pred_k7_u7 : REAL; (* MPC stage 7 control input 7 *)
    rMPC_u_pred_k7_u8 : REAL; (* MPC stage 7 control input 8 *)
    rMPC_lambda_k0_s1 : REAL; (* MPC stage 0 backward costate lambda term 1 *)
    rMPC_lambda_k0_s2 : REAL; (* MPC stage 0 backward costate lambda term 2 *)
    rMPC_lambda_k0_s3 : REAL; (* MPC stage 0 backward costate lambda term 3 *)
    rMPC_lambda_k0_s4 : REAL; (* MPC stage 0 backward costate lambda term 4 *)
    rMPC_lambda_k0_s5 : REAL; (* MPC stage 0 backward costate lambda term 5 *)
    rMPC_lambda_k0_s6 : REAL; (* MPC stage 0 backward costate lambda term 6 *)
    rMPC_lambda_k0_s7 : REAL; (* MPC stage 0 backward costate lambda term 7 *)
    rMPC_lambda_k0_s8 : REAL; (* MPC stage 0 backward costate lambda term 8 *)
    rMPC_lambda_k1_s1 : REAL; (* MPC stage 1 backward costate lambda term 1 *)
    rMPC_lambda_k1_s2 : REAL; (* MPC stage 1 backward costate lambda term 2 *)
    rMPC_lambda_k1_s3 : REAL; (* MPC stage 1 backward costate lambda term 3 *)
    rMPC_lambda_k1_s4 : REAL; (* MPC stage 1 backward costate lambda term 4 *)
    rMPC_lambda_k1_s5 : REAL; (* MPC stage 1 backward costate lambda term 5 *)
    rMPC_lambda_k1_s6 : REAL; (* MPC stage 1 backward costate lambda term 6 *)
    rMPC_lambda_k1_s7 : REAL; (* MPC stage 1 backward costate lambda term 7 *)
    rMPC_lambda_k1_s8 : REAL; (* MPC stage 1 backward costate lambda term 8 *)
    rMPC_lambda_k2_s1 : REAL; (* MPC stage 2 backward costate lambda term 1 *)
    rMPC_lambda_k2_s2 : REAL; (* MPC stage 2 backward costate lambda term 2 *)
    rMPC_lambda_k2_s3 : REAL; (* MPC stage 2 backward costate lambda term 3 *)
    rMPC_lambda_k2_s4 : REAL; (* MPC stage 2 backward costate lambda term 4 *)
    rMPC_lambda_k2_s5 : REAL; (* MPC stage 2 backward costate lambda term 5 *)
    rMPC_lambda_k2_s6 : REAL; (* MPC stage 2 backward costate lambda term 6 *)
    rMPC_lambda_k2_s7 : REAL; (* MPC stage 2 backward costate lambda term 7 *)
    rMPC_lambda_k2_s8 : REAL; (* MPC stage 2 backward costate lambda term 8 *)
    rMPC_lambda_k3_s1 : REAL; (* MPC stage 3 backward costate lambda term 1 *)
    rMPC_lambda_k3_s2 : REAL; (* MPC stage 3 backward costate lambda term 2 *)
    rMPC_lambda_k3_s3 : REAL; (* MPC stage 3 backward costate lambda term 3 *)
    rMPC_lambda_k3_s4 : REAL; (* MPC stage 3 backward costate lambda term 4 *)
    rMPC_lambda_k3_s5 : REAL; (* MPC stage 3 backward costate lambda term 5 *)
    rMPC_lambda_k3_s6 : REAL; (* MPC stage 3 backward costate lambda term 6 *)
    rMPC_lambda_k3_s7 : REAL; (* MPC stage 3 backward costate lambda term 7 *)
    rMPC_lambda_k3_s8 : REAL; (* MPC stage 3 backward costate lambda term 8 *)
    rMPC_lambda_k4_s1 : REAL; (* MPC stage 4 backward costate lambda term 1 *)
    rMPC_lambda_k4_s2 : REAL; (* MPC stage 4 backward costate lambda term 2 *)
    rMPC_lambda_k4_s3 : REAL; (* MPC stage 4 backward costate lambda term 3 *)
    rMPC_lambda_k4_s4 : REAL; (* MPC stage 4 backward costate lambda term 4 *)
    rMPC_lambda_k4_s5 : REAL; (* MPC stage 4 backward costate lambda term 5 *)
    rMPC_lambda_k4_s6 : REAL; (* MPC stage 4 backward costate lambda term 6 *)
    rMPC_lambda_k4_s7 : REAL; (* MPC stage 4 backward costate lambda term 7 *)
    rMPC_lambda_k4_s8 : REAL; (* MPC stage 4 backward costate lambda term 8 *)
    rMPC_lambda_k5_s1 : REAL; (* MPC stage 5 backward costate lambda term 1 *)
    rMPC_lambda_k5_s2 : REAL; (* MPC stage 5 backward costate lambda term 2 *)
    rMPC_lambda_k5_s3 : REAL; (* MPC stage 5 backward costate lambda term 3 *)
    rMPC_lambda_k5_s4 : REAL; (* MPC stage 5 backward costate lambda term 4 *)
    rMPC_lambda_k5_s5 : REAL; (* MPC stage 5 backward costate lambda term 5 *)
    rMPC_lambda_k5_s6 : REAL; (* MPC stage 5 backward costate lambda term 6 *)
    rMPC_lambda_k5_s7 : REAL; (* MPC stage 5 backward costate lambda term 7 *)
    rMPC_lambda_k5_s8 : REAL; (* MPC stage 5 backward costate lambda term 8 *)
    rMPC_lambda_k6_s1 : REAL; (* MPC stage 6 backward costate lambda term 1 *)
    rMPC_lambda_k6_s2 : REAL; (* MPC stage 6 backward costate lambda term 2 *)
    rMPC_lambda_k6_s3 : REAL; (* MPC stage 6 backward costate lambda term 3 *)
    rMPC_lambda_k6_s4 : REAL; (* MPC stage 6 backward costate lambda term 4 *)
    rMPC_lambda_k6_s5 : REAL; (* MPC stage 6 backward costate lambda term 5 *)
    rMPC_lambda_k6_s6 : REAL; (* MPC stage 6 backward costate lambda term 6 *)
    rMPC_lambda_k6_s7 : REAL; (* MPC stage 6 backward costate lambda term 7 *)
    rMPC_lambda_k6_s8 : REAL; (* MPC stage 6 backward costate lambda term 8 *)
    rMPC_lambda_k7_s1 : REAL; (* MPC stage 7 backward costate lambda term 1 *)
    rMPC_lambda_k7_s2 : REAL; (* MPC stage 7 backward costate lambda term 2 *)
    rMPC_lambda_k7_s3 : REAL; (* MPC stage 7 backward costate lambda term 3 *)
    rMPC_lambda_k7_s4 : REAL; (* MPC stage 7 backward costate lambda term 4 *)
    rMPC_lambda_k7_s5 : REAL; (* MPC stage 7 backward costate lambda term 5 *)
    rMPC_lambda_k7_s6 : REAL; (* MPC stage 7 backward costate lambda term 6 *)
    rMPC_lambda_k7_s7 : REAL; (* MPC stage 7 backward costate lambda term 7 *)
    rMPC_lambda_k7_s8 : REAL; (* MPC stage 7 backward costate lambda term 8 *)
    rMPC_lambda_k8_s1 : REAL; (* MPC stage 8 backward costate lambda term 1 *)
    rMPC_lambda_k8_s2 : REAL; (* MPC stage 8 backward costate lambda term 2 *)
    rMPC_lambda_k8_s3 : REAL; (* MPC stage 8 backward costate lambda term 3 *)
    rMPC_lambda_k8_s4 : REAL; (* MPC stage 8 backward costate lambda term 4 *)
    rMPC_lambda_k8_s5 : REAL; (* MPC stage 8 backward costate lambda term 5 *)
    rMPC_lambda_k8_s6 : REAL; (* MPC stage 8 backward costate lambda term 6 *)
    rMPC_lambda_k8_s7 : REAL; (* MPC stage 8 backward costate lambda term 7 *)
    rMPC_lambda_k8_s8 : REAL; (* MPC stage 8 backward costate lambda term 8 *)
    rMPC_grad_k0_u1 : REAL; (* MPC stage 0 cost gradient w.r.t. control 1 *)
    rMPC_grad_k0_u2 : REAL; (* MPC stage 0 cost gradient w.r.t. control 2 *)
    rMPC_grad_k0_u3 : REAL; (* MPC stage 0 cost gradient w.r.t. control 3 *)
    rMPC_grad_k0_u4 : REAL; (* MPC stage 0 cost gradient w.r.t. control 4 *)
    rMPC_grad_k0_u5 : REAL; (* MPC stage 0 cost gradient w.r.t. control 5 *)
    rMPC_grad_k0_u6 : REAL; (* MPC stage 0 cost gradient w.r.t. control 6 *)
    rMPC_grad_k0_u7 : REAL; (* MPC stage 0 cost gradient w.r.t. control 7 *)
    rMPC_grad_k0_u8 : REAL; (* MPC stage 0 cost gradient w.r.t. control 8 *)
    rMPC_grad_k1_u1 : REAL; (* MPC stage 1 cost gradient w.r.t. control 1 *)
    rMPC_grad_k1_u2 : REAL; (* MPC stage 1 cost gradient w.r.t. control 2 *)
    rMPC_grad_k1_u3 : REAL; (* MPC stage 1 cost gradient w.r.t. control 3 *)
    rMPC_grad_k1_u4 : REAL; (* MPC stage 1 cost gradient w.r.t. control 4 *)
    rMPC_grad_k1_u5 : REAL; (* MPC stage 1 cost gradient w.r.t. control 5 *)
    rMPC_grad_k1_u6 : REAL; (* MPC stage 1 cost gradient w.r.t. control 6 *)
    rMPC_grad_k1_u7 : REAL; (* MPC stage 1 cost gradient w.r.t. control 7 *)
    rMPC_grad_k1_u8 : REAL; (* MPC stage 1 cost gradient w.r.t. control 8 *)
    rMPC_grad_k2_u1 : REAL; (* MPC stage 2 cost gradient w.r.t. control 1 *)
    rMPC_grad_k2_u2 : REAL; (* MPC stage 2 cost gradient w.r.t. control 2 *)
    rMPC_grad_k2_u3 : REAL; (* MPC stage 2 cost gradient w.r.t. control 3 *)
    rMPC_grad_k2_u4 : REAL; (* MPC stage 2 cost gradient w.r.t. control 4 *)
    rMPC_grad_k2_u5 : REAL; (* MPC stage 2 cost gradient w.r.t. control 5 *)
    rMPC_grad_k2_u6 : REAL; (* MPC stage 2 cost gradient w.r.t. control 6 *)
    rMPC_grad_k2_u7 : REAL; (* MPC stage 2 cost gradient w.r.t. control 7 *)
    rMPC_grad_k2_u8 : REAL; (* MPC stage 2 cost gradient w.r.t. control 8 *)
    rMPC_grad_k3_u1 : REAL; (* MPC stage 3 cost gradient w.r.t. control 1 *)
    rMPC_grad_k3_u2 : REAL; (* MPC stage 3 cost gradient w.r.t. control 2 *)
    rMPC_grad_k3_u3 : REAL; (* MPC stage 3 cost gradient w.r.t. control 3 *)
    rMPC_grad_k3_u4 : REAL; (* MPC stage 3 cost gradient w.r.t. control 4 *)
    rMPC_grad_k3_u5 : REAL; (* MPC stage 3 cost gradient w.r.t. control 5 *)
    rMPC_grad_k3_u6 : REAL; (* MPC stage 3 cost gradient w.r.t. control 6 *)
    rMPC_grad_k3_u7 : REAL; (* MPC stage 3 cost gradient w.r.t. control 7 *)
    rMPC_grad_k3_u8 : REAL; (* MPC stage 3 cost gradient w.r.t. control 8 *)
    rMPC_grad_k4_u1 : REAL; (* MPC stage 4 cost gradient w.r.t. control 1 *)
    rMPC_grad_k4_u2 : REAL; (* MPC stage 4 cost gradient w.r.t. control 2 *)
    rMPC_grad_k4_u3 : REAL; (* MPC stage 4 cost gradient w.r.t. control 3 *)
    rMPC_grad_k4_u4 : REAL; (* MPC stage 4 cost gradient w.r.t. control 4 *)
    rMPC_grad_k4_u5 : REAL; (* MPC stage 4 cost gradient w.r.t. control 5 *)
    rMPC_grad_k4_u6 : REAL; (* MPC stage 4 cost gradient w.r.t. control 6 *)
    rMPC_grad_k4_u7 : REAL; (* MPC stage 4 cost gradient w.r.t. control 7 *)
    rMPC_grad_k4_u8 : REAL; (* MPC stage 4 cost gradient w.r.t. control 8 *)
    rMPC_grad_k5_u1 : REAL; (* MPC stage 5 cost gradient w.r.t. control 1 *)
    rMPC_grad_k5_u2 : REAL; (* MPC stage 5 cost gradient w.r.t. control 2 *)
    rMPC_grad_k5_u3 : REAL; (* MPC stage 5 cost gradient w.r.t. control 3 *)
    rMPC_grad_k5_u4 : REAL; (* MPC stage 5 cost gradient w.r.t. control 4 *)
    rMPC_grad_k5_u5 : REAL; (* MPC stage 5 cost gradient w.r.t. control 5 *)
    rMPC_grad_k5_u6 : REAL; (* MPC stage 5 cost gradient w.r.t. control 6 *)
    rMPC_grad_k5_u7 : REAL; (* MPC stage 5 cost gradient w.r.t. control 7 *)
    rMPC_grad_k5_u8 : REAL; (* MPC stage 5 cost gradient w.r.t. control 8 *)
    rMPC_grad_k6_u1 : REAL; (* MPC stage 6 cost gradient w.r.t. control 1 *)
    rMPC_grad_k6_u2 : REAL; (* MPC stage 6 cost gradient w.r.t. control 2 *)
    rMPC_grad_k6_u3 : REAL; (* MPC stage 6 cost gradient w.r.t. control 3 *)
    rMPC_grad_k6_u4 : REAL; (* MPC stage 6 cost gradient w.r.t. control 4 *)
    rMPC_grad_k6_u5 : REAL; (* MPC stage 6 cost gradient w.r.t. control 5 *)
    rMPC_grad_k6_u6 : REAL; (* MPC stage 6 cost gradient w.r.t. control 6 *)
    rMPC_grad_k6_u7 : REAL; (* MPC stage 6 cost gradient w.r.t. control 7 *)
    rMPC_grad_k6_u8 : REAL; (* MPC stage 6 cost gradient w.r.t. control 8 *)
    rMPC_grad_k7_u1 : REAL; (* MPC stage 7 cost gradient w.r.t. control 1 *)
    rMPC_grad_k7_u2 : REAL; (* MPC stage 7 cost gradient w.r.t. control 2 *)
    rMPC_grad_k7_u3 : REAL; (* MPC stage 7 cost gradient w.r.t. control 3 *)
    rMPC_grad_k7_u4 : REAL; (* MPC stage 7 cost gradient w.r.t. control 4 *)
    rMPC_grad_k7_u5 : REAL; (* MPC stage 7 cost gradient w.r.t. control 5 *)
    rMPC_grad_k7_u6 : REAL; (* MPC stage 7 cost gradient w.r.t. control 6 *)
    rMPC_grad_k7_u7 : REAL; (* MPC stage 7 cost gradient w.r.t. control 7 *)
    rMPC_grad_k7_u8 : REAL; (* MPC stage 7 cost gradient w.r.t. control 8 *)
    rMPC_StepSize_Alpha : REAL := 0.015; (* Projected gradient descent step size alpha *)
    rMPC_TotalObjectiveCost : REAL; (* Computed quadratic objective cost over horizon N=8 *)

    (* 16-Stage PackML State Machine Timers, Dwell Flags, and Counters *)
    tonStateDwell : TON; (* Universal state dwell qualification timer *)
    tonVehicleDriveOnSettle : TON; (* Vehicle entrance and suspension initial settling timer *)
    tonTurntableFloatRelease : TON; (* Turntable levitation air cushion stabilizing timer *)
    tonRideHeightAudit : TON; (* Suspension 4-corner LVDT height baseline capture timer *)
    tonSteeringRobotSearchCenter : TON; (* Steering wheel robot zero search and lock timer *)
    tonOpticalRunoutCompRoll : TON; (* Runout compensation roll-back dynamic sweep timer *)
    tonChassisGeometryCompute : TON; (* Laser wheel alignment optical geometry solver timer *)
    tonTieRodAdjustmentGuidance : TON; (* Operator tie-rod adjustment stabilization timer *)
    tonGantryServoPositioning : TON; (* ADAS Target Gantry multi-axis deployment timer *)
    tonRadarDopplerCalibration : TON; (* 77GHz Forward Radar target handshake and burn timer *)
    tonCameraVisionCalibration : TON; (* Windshield ADAS camera target recognition & burn timer *)
    tonSAS_ZeroHandshake : TON; (* CAN-FD EPS Steering Angle Sensor zero calibration timer *)
    tonTurntableLockupClamp : TON; (* Turntable mechanical centering clamp lockup timer *)
    tonVehicleEgressRollOff : TON; (* Vehicle exit roller drive and gate clear timer *)
    tonEStopResetQualify : TON; (* Emergency stop circuit reset qualification pulse timer *)
    iSequenceCycleCounter : DINT; (* Total completed vehicle chassis alignment production cycles *)
    iRejectedVehicleCounter : DINT; (* Total chassis or sensor alignment out-of-spec rejections *)

    (* ANSI/ISA-18.2 Process Alarms Internal Variables (Trip Points, Deadbands, Debounce Timers) *)
    (* Alarm Channel: Front Left Toe Angle [deg] *)
    rAlarm_FL_Toe_HH_Trip : REAL; rAlarm_FL_Toe_H_Trip : REAL; rAlarm_FL_Toe_L_Trip : REAL; rAlarm_FL_Toe_LL_Trip : REAL;
    rAlarm_FL_Toe_Deadband : REAL; bAlarm_FL_Toe_HH_Active : BOOL; bAlarm_FL_Toe_H_Active : BOOL; bAlarm_FL_Toe_L_Active : BOOL; bAlarm_FL_Toe_LL_Active : BOOL;
    tonAlarm_FL_Toe_HH_Debounce : TON; tonAlarm_FL_Toe_H_Debounce : TON; tonAlarm_FL_Toe_L_Debounce : TON; tonAlarm_FL_Toe_LL_Debounce : TON;
    (* Alarm Channel: Front Right Toe Angle [deg] *)
    rAlarm_FR_Toe_HH_Trip : REAL; rAlarm_FR_Toe_H_Trip : REAL; rAlarm_FR_Toe_L_Trip : REAL; rAlarm_FR_Toe_LL_Trip : REAL;
    rAlarm_FR_Toe_Deadband : REAL; bAlarm_FR_Toe_HH_Active : BOOL; bAlarm_FR_Toe_H_Active : BOOL; bAlarm_FR_Toe_L_Active : BOOL; bAlarm_FR_Toe_LL_Active : BOOL;
    tonAlarm_FR_Toe_HH_Debounce : TON; tonAlarm_FR_Toe_H_Debounce : TON; tonAlarm_FR_Toe_L_Debounce : TON; tonAlarm_FR_Toe_LL_Debounce : TON;
    (* Alarm Channel: Rear Left Toe Angle [deg] *)
    rAlarm_RL_Toe_HH_Trip : REAL; rAlarm_RL_Toe_H_Trip : REAL; rAlarm_RL_Toe_L_Trip : REAL; rAlarm_RL_Toe_LL_Trip : REAL;
    rAlarm_RL_Toe_Deadband : REAL; bAlarm_RL_Toe_HH_Active : BOOL; bAlarm_RL_Toe_H_Active : BOOL; bAlarm_RL_Toe_L_Active : BOOL; bAlarm_RL_Toe_LL_Active : BOOL;
    tonAlarm_RL_Toe_HH_Debounce : TON; tonAlarm_RL_Toe_H_Debounce : TON; tonAlarm_RL_Toe_L_Debounce : TON; tonAlarm_RL_Toe_LL_Debounce : TON;
    (* Alarm Channel: Rear Right Toe Angle [deg] *)
    rAlarm_RR_Toe_HH_Trip : REAL; rAlarm_RR_Toe_H_Trip : REAL; rAlarm_RR_Toe_L_Trip : REAL; rAlarm_RR_Toe_LL_Trip : REAL;
    rAlarm_RR_Toe_Deadband : REAL; bAlarm_RR_Toe_HH_Active : BOOL; bAlarm_RR_Toe_H_Active : BOOL; bAlarm_RR_Toe_L_Active : BOOL; bAlarm_RR_Toe_LL_Active : BOOL;
    tonAlarm_RR_Toe_HH_Debounce : TON; tonAlarm_RR_Toe_H_Debounce : TON; tonAlarm_RR_Toe_L_Debounce : TON; tonAlarm_RR_Toe_LL_Debounce : TON;
    (* Alarm Channel: Front Left Camber Angle [deg] *)
    rAlarm_FL_Camber_HH_Trip : REAL; rAlarm_FL_Camber_H_Trip : REAL; rAlarm_FL_Camber_L_Trip : REAL; rAlarm_FL_Camber_LL_Trip : REAL;
    rAlarm_FL_Camber_Deadband : REAL; bAlarm_FL_Camber_HH_Active : BOOL; bAlarm_FL_Camber_H_Active : BOOL; bAlarm_FL_Camber_L_Active : BOOL; bAlarm_FL_Camber_LL_Active : BOOL;
    tonAlarm_FL_Camber_HH_Debounce : TON; tonAlarm_FL_Camber_H_Debounce : TON; tonAlarm_FL_Camber_L_Debounce : TON; tonAlarm_FL_Camber_LL_Debounce : TON;
    (* Alarm Channel: Front Right Camber Angle [deg] *)
    rAlarm_FR_Camber_HH_Trip : REAL; rAlarm_FR_Camber_H_Trip : REAL; rAlarm_FR_Camber_L_Trip : REAL; rAlarm_FR_Camber_LL_Trip : REAL;
    rAlarm_FR_Camber_Deadband : REAL; bAlarm_FR_Camber_HH_Active : BOOL; bAlarm_FR_Camber_H_Active : BOOL; bAlarm_FR_Camber_L_Active : BOOL; bAlarm_FR_Camber_LL_Active : BOOL;
    tonAlarm_FR_Camber_HH_Debounce : TON; tonAlarm_FR_Camber_H_Debounce : TON; tonAlarm_FR_Camber_L_Debounce : TON; tonAlarm_FR_Camber_LL_Debounce : TON;
    (* Alarm Channel: Rear Left Camber Angle [deg] *)
    rAlarm_RL_Camber_HH_Trip : REAL; rAlarm_RL_Camber_H_Trip : REAL; rAlarm_RL_Camber_L_Trip : REAL; rAlarm_RL_Camber_LL_Trip : REAL;
    rAlarm_RL_Camber_Deadband : REAL; bAlarm_RL_Camber_HH_Active : BOOL; bAlarm_RL_Camber_H_Active : BOOL; bAlarm_RL_Camber_L_Active : BOOL; bAlarm_RL_Camber_LL_Active : BOOL;
    tonAlarm_RL_Camber_HH_Debounce : TON; tonAlarm_RL_Camber_H_Debounce : TON; tonAlarm_RL_Camber_L_Debounce : TON; tonAlarm_RL_Camber_LL_Debounce : TON;
    (* Alarm Channel: Rear Right Camber Angle [deg] *)
    rAlarm_RR_Camber_HH_Trip : REAL; rAlarm_RR_Camber_H_Trip : REAL; rAlarm_RR_Camber_L_Trip : REAL; rAlarm_RR_Camber_LL_Trip : REAL;
    rAlarm_RR_Camber_Deadband : REAL; bAlarm_RR_Camber_HH_Active : BOOL; bAlarm_RR_Camber_H_Active : BOOL; bAlarm_RR_Camber_L_Active : BOOL; bAlarm_RR_Camber_LL_Active : BOOL;
    tonAlarm_RR_Camber_HH_Debounce : TON; tonAlarm_RR_Camber_H_Debounce : TON; tonAlarm_RR_Camber_L_Debounce : TON; tonAlarm_RR_Camber_LL_Debounce : TON;
    (* Alarm Channel: Vehicle Rear Thrust Angle [deg] *)
    rAlarm_ThrustAngle_HH_Trip : REAL; rAlarm_ThrustAngle_H_Trip : REAL; rAlarm_ThrustAngle_L_Trip : REAL; rAlarm_ThrustAngle_LL_Trip : REAL;
    rAlarm_ThrustAngle_Deadband : REAL; bAlarm_ThrustAngle_HH_Active : BOOL; bAlarm_ThrustAngle_H_Active : BOOL; bAlarm_ThrustAngle_L_Active : BOOL; bAlarm_ThrustAngle_LL_Active : BOOL;
    tonAlarm_ThrustAngle_HH_Debounce : TON; tonAlarm_ThrustAngle_H_Debounce : TON; tonAlarm_ThrustAngle_L_Debounce : TON; tonAlarm_ThrustAngle_LL_Debounce : TON;
    (* Alarm Channel: Suspension Ride Height Imbalance [mm] *)
    rAlarm_ChassisTwist_HH_Trip : REAL; rAlarm_ChassisTwist_H_Trip : REAL; rAlarm_ChassisTwist_L_Trip : REAL; rAlarm_ChassisTwist_LL_Trip : REAL;
    rAlarm_ChassisTwist_Deadband : REAL; bAlarm_ChassisTwist_HH_Active : BOOL; bAlarm_ChassisTwist_H_Active : BOOL; bAlarm_ChassisTwist_L_Active : BOOL; bAlarm_ChassisTwist_LL_Active : BOOL;
    tonAlarm_ChassisTwist_HH_Debounce : TON; tonAlarm_ChassisTwist_H_Debounce : TON; tonAlarm_ChassisTwist_L_Debounce : TON; tonAlarm_ChassisTwist_LL_Debounce : TON;
    (* Alarm Channel: 77GHz Radar Boresight Misalignment [deg] *)
    rAlarm_RadarBoresight_HH_Trip : REAL; rAlarm_RadarBoresight_H_Trip : REAL; rAlarm_RadarBoresight_L_Trip : REAL; rAlarm_RadarBoresight_LL_Trip : REAL;
    rAlarm_RadarBoresight_Deadband : REAL; bAlarm_RadarBoresight_HH_Active : BOOL; bAlarm_RadarBoresight_H_Active : BOOL; bAlarm_RadarBoresight_L_Active : BOOL; bAlarm_RadarBoresight_LL_Active : BOOL;
    tonAlarm_RadarBoresight_HH_Debounce : TON; tonAlarm_RadarBoresight_H_Debounce : TON; tonAlarm_RadarBoresight_L_Debounce : TON; tonAlarm_RadarBoresight_LL_Debounce : TON;
    (* Alarm Channel: ADAS Camera Extrinsic Pitch Misalignment [deg] *)
    rAlarm_CameraPitch_HH_Trip : REAL; rAlarm_CameraPitch_H_Trip : REAL; rAlarm_CameraPitch_L_Trip : REAL; rAlarm_CameraPitch_LL_Trip : REAL;
    rAlarm_CameraPitch_Deadband : REAL; bAlarm_CameraPitch_HH_Active : BOOL; bAlarm_CameraPitch_H_Active : BOOL; bAlarm_CameraPitch_L_Active : BOOL; bAlarm_CameraPitch_LL_Active : BOOL;
    tonAlarm_CameraPitch_HH_Debounce : TON; tonAlarm_CameraPitch_H_Debounce : TON; tonAlarm_CameraPitch_L_Debounce : TON; tonAlarm_CameraPitch_LL_Debounce : TON;
    (* Alarm Channel: Turntable Air Cushion Supply Pressure [bar] *)
    rAlarm_PneumaticSupply_HH_Trip : REAL; rAlarm_PneumaticSupply_H_Trip : REAL; rAlarm_PneumaticSupply_L_Trip : REAL; rAlarm_PneumaticSupply_LL_Trip : REAL;
    rAlarm_PneumaticSupply_Deadband : REAL; bAlarm_PneumaticSupply_HH_Active : BOOL; bAlarm_PneumaticSupply_H_Active : BOOL; bAlarm_PneumaticSupply_L_Active : BOOL; bAlarm_PneumaticSupply_LL_Active : BOOL;
    tonAlarm_PneumaticSupply_HH_Debounce : TON; tonAlarm_PneumaticSupply_H_Debounce : TON; tonAlarm_PneumaticSupply_L_Debounce : TON; tonAlarm_PneumaticSupply_LL_Debounce : TON;
    (* Alarm Channel: Steering Robot Reaction Torque [Nm] *)
    rAlarm_SteeringTorque_HH_Trip : REAL; rAlarm_SteeringTorque_H_Trip : REAL; rAlarm_SteeringTorque_L_Trip : REAL; rAlarm_SteeringTorque_LL_Trip : REAL;
    rAlarm_SteeringTorque_Deadband : REAL; bAlarm_SteeringTorque_HH_Active : BOOL; bAlarm_SteeringTorque_H_Active : BOOL; bAlarm_SteeringTorque_L_Active : BOOL; bAlarm_SteeringTorque_LL_Active : BOOL;
    tonAlarm_SteeringTorque_HH_Debounce : TON; tonAlarm_SteeringTorque_H_Debounce : TON; tonAlarm_SteeringTorque_L_Debounce : TON; tonAlarm_SteeringTorque_LL_Debounce : TON;

    (* ISO 13849-1 Category 4 / PL e Dual-Channel Safety Monitoring Internal Variables *)
    tonEStopDiscrepancyTimer : TON; (* E-stop channel A vs B discrepancy qualification timer *)
    bEStopChannelDiscrepancyFault : BOOL; (* E-stop dual-channel disagreement latched safety fault *)
    tonSafetyMatDiscrepancyTimer : TON; (* Safety mat dual-channel discrepancy qualification timer *)
    bSafetyMatDiscrepancyFault : BOOL; (* Safety mat dual-channel disagreement latched safety fault *)
    tonGantryCollisionDiscrepancyTimer : TON; (* Gantry collision bumper discrepancy qualification timer *)
    bGantryCollisionDiscrepancyFault : BOOL; (* Gantry collision dual-channel disagreement fault *)
    tonPitLightCurtainDiscrepancyTimer : TON; (* Pit light curtain discrepancy qualification timer *)
    bPitLightCurtainDiscrepancyFault : BOOL; (* Pit optical light curtain dual-channel disagreement fault *)
    bSafetyEDM_Contactor1_Aux : BOOL; (* External Device Monitoring feedback auxiliary contact 1 *)
    bSafetyEDM_Contactor2_Aux : BOOL; (* External Device Monitoring feedback auxiliary contact 2 *)
    tonEDM_FeedbackTimer : TON; (* Force-guided safety relay contactor readback discrepancy timer *)
    bEDM_ContactorWeldedFault : BOOL; (* Safety contactor pole weld detected by EDM monitor *)
    bSafetySystemHealthy_PL_e : BOOL; (* High-integrity permissive enabling all hazardous motion *)

    (* Real-Time Statistical Process Control (SPC) Running Sums & Sample Registers *)
    rSPC_Sum_FrontToe : REAL; (* Cumulative running sum of parameter FrontToe *)
    rSPC_SumSq_FrontToe : REAL; (* Cumulative running sum of squares for parameter FrontToe *)
    rSPC_Mean_FrontToe : REAL; (* Rolling sample mean for parameter FrontToe *)
    rSPC_Variance_FrontToe : REAL; (* Rolling sample variance for parameter FrontToe *)
    rSPC_StdDev_FrontToe : REAL; (* Rolling sample standard deviation for parameter FrontToe *)
    rSPC_USL_FrontToe : REAL; (* Upper specification engineering limit for FrontToe *)
    rSPC_LSL_FrontToe : REAL; (* Lower specification engineering limit for FrontToe *)
    rSPC_Cpu_FrontToe : REAL; (* Upper capability metric Cpu for FrontToe *)
    rSPC_Cpl_FrontToe : REAL; (* Lower capability metric Cpl for FrontToe *)
    rSPC_Sum_FrontCamber : REAL; (* Cumulative running sum of parameter FrontCamber *)
    rSPC_SumSq_FrontCamber : REAL; (* Cumulative running sum of squares for parameter FrontCamber *)
    rSPC_Mean_FrontCamber : REAL; (* Rolling sample mean for parameter FrontCamber *)
    rSPC_Variance_FrontCamber : REAL; (* Rolling sample variance for parameter FrontCamber *)
    rSPC_StdDev_FrontCamber : REAL; (* Rolling sample standard deviation for parameter FrontCamber *)
    rSPC_USL_FrontCamber : REAL; (* Upper specification engineering limit for FrontCamber *)
    rSPC_LSL_FrontCamber : REAL; (* Lower specification engineering limit for FrontCamber *)
    rSPC_Cpu_FrontCamber : REAL; (* Upper capability metric Cpu for FrontCamber *)
    rSPC_Cpl_FrontCamber : REAL; (* Lower capability metric Cpl for FrontCamber *)
    rSPC_Sum_RearToe : REAL; (* Cumulative running sum of parameter RearToe *)
    rSPC_SumSq_RearToe : REAL; (* Cumulative running sum of squares for parameter RearToe *)
    rSPC_Mean_RearToe : REAL; (* Rolling sample mean for parameter RearToe *)
    rSPC_Variance_RearToe : REAL; (* Rolling sample variance for parameter RearToe *)
    rSPC_StdDev_RearToe : REAL; (* Rolling sample standard deviation for parameter RearToe *)
    rSPC_USL_RearToe : REAL; (* Upper specification engineering limit for RearToe *)
    rSPC_LSL_RearToe : REAL; (* Lower specification engineering limit for RearToe *)
    rSPC_Cpu_RearToe : REAL; (* Upper capability metric Cpu for RearToe *)
    rSPC_Cpl_RearToe : REAL; (* Lower capability metric Cpl for RearToe *)
    rSPC_Sum_ThrustAngle : REAL; (* Cumulative running sum of parameter ThrustAngle *)
    rSPC_SumSq_ThrustAngle : REAL; (* Cumulative running sum of squares for parameter ThrustAngle *)
    rSPC_Mean_ThrustAngle : REAL; (* Rolling sample mean for parameter ThrustAngle *)
    rSPC_Variance_ThrustAngle : REAL; (* Rolling sample variance for parameter ThrustAngle *)
    rSPC_StdDev_ThrustAngle : REAL; (* Rolling sample standard deviation for parameter ThrustAngle *)
    rSPC_USL_ThrustAngle : REAL; (* Upper specification engineering limit for ThrustAngle *)
    rSPC_LSL_ThrustAngle : REAL; (* Lower specification engineering limit for ThrustAngle *)
    rSPC_Cpu_ThrustAngle : REAL; (* Upper capability metric Cpu for ThrustAngle *)
    rSPC_Cpl_ThrustAngle : REAL; (* Lower capability metric Cpl for ThrustAngle *)
    rSPC_Sum_RadarYawOffset : REAL; (* Cumulative running sum of parameter RadarYawOffset *)
    rSPC_SumSq_RadarYawOffset : REAL; (* Cumulative running sum of squares for parameter RadarYawOffset *)
    rSPC_Mean_RadarYawOffset : REAL; (* Rolling sample mean for parameter RadarYawOffset *)
    rSPC_Variance_RadarYawOffset : REAL; (* Rolling sample variance for parameter RadarYawOffset *)
    rSPC_StdDev_RadarYawOffset : REAL; (* Rolling sample standard deviation for parameter RadarYawOffset *)
    rSPC_USL_RadarYawOffset : REAL; (* Upper specification engineering limit for RadarYawOffset *)
    rSPC_LSL_RadarYawOffset : REAL; (* Lower specification engineering limit for RadarYawOffset *)
    rSPC_Cpu_RadarYawOffset : REAL; (* Upper capability metric Cpu for RadarYawOffset *)
    rSPC_Cpl_RadarYawOffset : REAL; (* Lower capability metric Cpl for RadarYawOffset *)
    rSPC_Sum_CameraPitchOffset : REAL; (* Cumulative running sum of parameter CameraPitchOffset *)
    rSPC_SumSq_CameraPitchOffset : REAL; (* Cumulative running sum of squares for parameter CameraPitchOffset *)
    rSPC_Mean_CameraPitchOffset : REAL; (* Rolling sample mean for parameter CameraPitchOffset *)
    rSPC_Variance_CameraPitchOffset : REAL; (* Rolling sample variance for parameter CameraPitchOffset *)
    rSPC_StdDev_CameraPitchOffset : REAL; (* Rolling sample standard deviation for parameter CameraPitchOffset *)
    rSPC_USL_CameraPitchOffset : REAL; (* Upper specification engineering limit for CameraPitchOffset *)
    rSPC_LSL_CameraPitchOffset : REAL; (* Lower specification engineering limit for CameraPitchOffset *)
    rSPC_Cpu_CameraPitchOffset : REAL; (* Upper capability metric Cpu for CameraPitchOffset *)
    rSPC_Cpl_CameraPitchOffset : REAL; (* Lower capability metric Cpl for CameraPitchOffset *)
    iSPC_SampleCount : DINT := 0; (* Active sample counter for rolling window statistics *)
    rSqrtApproximationTerm : REAL; (* Scratch register for iterative square root extraction *)
END_VAR


(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* In accordance with IEC 61508 / IEC 62061 SIL 3 architecture, all critical alignment and ADAS metrology triads       *)
(* utilize Two-out-of-Three (2oo3) hardware voting, real-time cross-channel discrepancy timers (40 ms debounce),       *)
(* and deterministic bumpless degradation into 1oo2 or fail-safe latching upon sensor drift or channel failure.        *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.FL: FRONT LEFT TURNTABLE LATERAL SCRUB FORCE [N] *)
(* Maximum Permissible Pairwise Sensor Deviation Threshold: 25.0 [N] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FL_Force_Dev_AB := ABS(rFL_TurntableForce_ChA - rFL_TurntableForce_ChB);
rTMR_FL_Force_Dev_BC := ABS(rFL_TurntableForce_ChB - rFL_TurntableForce_ChC);
rTMR_FL_Force_Dev_CA := ABS(rFL_TurntableForce_ChC - rFL_TurntableForce_ChA);

(* Real-Time Discrepancy Timers (40ms qualification filter) *)
rTMR_FL_Force_ChA_Discrep(IN := (rTMR_FL_Force_Dev_AB > 25.0) AND (rTMR_FL_Force_Dev_CA > 25.0), PT := T#40MS);
rTMR_FL_Force_ChB_Discrep(IN := (rTMR_FL_Force_Dev_AB > 25.0) AND (rTMR_FL_Force_Dev_BC > 25.0), PT := T#40MS);
rTMR_FL_Force_ChC_Discrep(IN := (rTMR_FL_Force_Dev_BC > 25.0) AND (rTMR_FL_Force_Dev_CA > 25.0), PT := T#40MS);

(* Channel Fault Latches combining physical transceiver health and discrepancy trips *)
rTMR_FL_Force_ChA_Fault := NOT bFL_TurntableForce_Valid_ChA OR rTMR_FL_Force_ChA_Discrep.Q;
rTMR_FL_Force_ChB_Fault := NOT bFL_TurntableForce_Valid_ChB OR rTMR_FL_Force_ChB_Discrep.Q;
rTMR_FL_Force_ChC_Fault := NOT bFL_TurntableForce_Valid_ChC OR rTMR_FL_Force_ChC_Discrep.Q;

(* 2oo3 Median Voting & Bumpless Degradation Logic Engine *)
IF (NOT rTMR_FL_Force_ChA_Fault) AND (NOT rTMR_FL_Force_ChB_Fault) AND (NOT rTMR_FL_Force_ChC_Fault) THEN
    (* All 3 channels nominal: Strict Median Selection *)
    rTMR_FL_Force_Degraded_1oo2 := FALSE;
    rTMR_FL_Force_Critical_Fail := FALSE;
    IF ((rFL_TurntableForce_ChA >= rFL_TurntableForce_ChB) AND (rFL_TurntableForce_ChA <= rFL_TurntableForce_ChC)) OR ((rFL_TurntableForce_ChA >= rFL_TurntableForce_ChC) AND (rFL_TurntableForce_ChA <= rFL_TurntableForce_ChB)) THEN
        rTMR_FL_Force_VotedValue := rFL_TurntableForce_ChA;
    ELSIF ((rFL_TurntableForce_ChB >= rFL_TurntableForce_ChA) AND (rFL_TurntableForce_ChB <= rFL_TurntableForce_ChC)) OR ((rFL_TurntableForce_ChB >= rFL_TurntableForce_ChC) AND (rFL_TurntableForce_ChB <= rFL_TurntableForce_ChA)) THEN
        rTMR_FL_Force_VotedValue := rFL_TurntableForce_ChB;
    ELSE
        rTMR_FL_Force_VotedValue := rFL_TurntableForce_ChC;
    END_IF;
ELSIF rTMR_FL_Force_ChA_Fault AND (NOT rTMR_FL_Force_ChB_Fault) AND (NOT rTMR_FL_Force_ChC_Fault) THEN
    (* Channel A Failed: Degrade to 1oo2 Average of B and C *)
    rTMR_FL_Force_Degraded_1oo2 := TRUE;
    rTMR_FL_Force_Critical_Fail := FALSE;
    rTMR_FL_Force_VotedValue := (rFL_TurntableForce_ChB + rFL_TurntableForce_ChC) * 0.5;
ELSIF rTMR_FL_Force_ChB_Fault AND (NOT rTMR_FL_Force_ChA_Fault) AND (NOT rTMR_FL_Force_ChC_Fault) THEN
    (* Channel B Failed: Degrade to 1oo2 Average of A and C *)
    rTMR_FL_Force_Degraded_1oo2 := TRUE;
    rTMR_FL_Force_Critical_Fail := FALSE;
    rTMR_FL_Force_VotedValue := (rFL_TurntableForce_ChA + rFL_TurntableForce_ChC) * 0.5;
ELSIF rTMR_FL_Force_ChC_Fault AND (NOT rTMR_FL_Force_ChA_Fault) AND (NOT rTMR_FL_Force_ChB_Fault) THEN
    (* Channel C Failed: Degrade to 1oo2 Average of A and B *)
    rTMR_FL_Force_Degraded_1oo2 := TRUE;
    rTMR_FL_Force_Critical_Fail := FALSE;
    rTMR_FL_Force_VotedValue := (rFL_TurntableForce_ChA + rFL_TurntableForce_ChB) * 0.5;
ELSE
    (* Multiple Channel Failures: Trip Critical Fail Flag & Freeze Last Known Safe *)
    rTMR_FL_Force_Degraded_1oo2 := FALSE;
    rTMR_FL_Force_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.FR: FRONT RIGHT TURNTABLE LATERAL SCRUB FORCE [N] *)
(* Maximum Permissible Pairwise Sensor Deviation Threshold: 25.0 [N] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FR_Force_Dev_AB := ABS(rFR_TurntableForce_ChA - rFR_TurntableForce_ChB);
rTMR_FR_Force_Dev_BC := ABS(rFR_TurntableForce_ChB - rFR_TurntableForce_ChC);
rTMR_FR_Force_Dev_CA := ABS(rFR_TurntableForce_ChC - rFR_TurntableForce_ChA);

(* Real-Time Discrepancy Timers (40ms qualification filter) *)
rTMR_FR_Force_ChA_Discrep(IN := (rTMR_FR_Force_Dev_AB > 25.0) AND (rTMR_FR_Force_Dev_CA > 25.0), PT := T#40MS);
rTMR_FR_Force_ChB_Discrep(IN := (rTMR_FR_Force_Dev_AB > 25.0) AND (rTMR_FR_Force_Dev_BC > 25.0), PT := T#40MS);
rTMR_FR_Force_ChC_Discrep(IN := (rTMR_FR_Force_Dev_BC > 25.0) AND (rTMR_FR_Force_Dev_CA > 25.0), PT := T#40MS);

(* Channel Fault Latches combining physical transceiver health and discrepancy trips *)
rTMR_FR_Force_ChA_Fault := NOT bFR_TurntableForce_Valid_ChA OR rTMR_FR_Force_ChA_Discrep.Q;
rTMR_FR_Force_ChB_Fault := NOT bFR_TurntableForce_Valid_ChB OR rTMR_FR_Force_ChB_Discrep.Q;
rTMR_FR_Force_ChC_Fault := NOT bFR_TurntableForce_Valid_ChC OR rTMR_FR_Force_ChC_Discrep.Q;

(* 2oo3 Median Voting & Bumpless Degradation Logic Engine *)
IF (NOT rTMR_FR_Force_ChA_Fault) AND (NOT rTMR_FR_Force_ChB_Fault) AND (NOT rTMR_FR_Force_ChC_Fault) THEN
    (* All 3 channels nominal: Strict Median Selection *)
    rTMR_FR_Force_Degraded_1oo2 := FALSE;
    rTMR_FR_Force_Critical_Fail := FALSE;
    IF ((rFR_TurntableForce_ChA >= rFR_TurntableForce_ChB) AND (rFR_TurntableForce_ChA <= rFR_TurntableForce_ChC)) OR ((rFR_TurntableForce_ChA >= rFR_TurntableForce_ChC) AND (rFR_TurntableForce_ChA <= rFR_TurntableForce_ChB)) THEN
        rTMR_FR_Force_VotedValue := rFR_TurntableForce_ChA;
    ELSIF ((rFR_TurntableForce_ChB >= rFR_TurntableForce_ChA) AND (rFR_TurntableForce_ChB <= rFR_TurntableForce_ChC)) OR ((rFR_TurntableForce_ChB >= rFR_TurntableForce_ChC) AND (rFR_TurntableForce_ChB <= rFR_TurntableForce_ChA)) THEN
        rTMR_FR_Force_VotedValue := rFR_TurntableForce_ChB;
    ELSE
        rTMR_FR_Force_VotedValue := rFR_TurntableForce_ChC;
    END_IF;
ELSIF rTMR_FR_Force_ChA_Fault AND (NOT rTMR_FR_Force_ChB_Fault) AND (NOT rTMR_FR_Force_ChC_Fault) THEN
    (* Channel A Failed: Degrade to 1oo2 Average of B and C *)
    rTMR_FR_Force_Degraded_1oo2 := TRUE;
    rTMR_FR_Force_Critical_Fail := FALSE;
    rTMR_FR_Force_VotedValue := (rFR_TurntableForce_ChB + rFR_TurntableForce_ChC) * 0.5;
ELSIF rTMR_FR_Force_ChB_Fault AND (NOT rTMR_FR_Force_ChA_Fault) AND (NOT rTMR_FR_Force_ChC_Fault) THEN
    (* Channel B Failed: Degrade to 1oo2 Average of A and C *)
    rTMR_FR_Force_Degraded_1oo2 := TRUE;
    rTMR_FR_Force_Critical_Fail := FALSE;
    rTMR_FR_Force_VotedValue := (rFR_TurntableForce_ChA + rFR_TurntableForce_ChC) * 0.5;
ELSIF rTMR_FR_Force_ChC_Fault AND (NOT rTMR_FR_Force_ChA_Fault) AND (NOT rTMR_FR_Force_ChB_Fault) THEN
    (* Channel C Failed: Degrade to 1oo2 Average of A and B *)
    rTMR_FR_Force_Degraded_1oo2 := TRUE;
    rTMR_FR_Force_Critical_Fail := FALSE;
    rTMR_FR_Force_VotedValue := (rFR_TurntableForce_ChA + rFR_TurntableForce_ChB) * 0.5;
ELSE
    (* Multiple Channel Failures: Trip Critical Fail Flag & Freeze Last Known Safe *)
    rTMR_FR_Force_Degraded_1oo2 := FALSE;
    rTMR_FR_Force_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.RL: REAR LEFT TURNTABLE LATERAL SCRUB FORCE [N] *)
(* Maximum Permissible Pairwise Sensor Deviation Threshold: 25.0 [N] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RL_Force_Dev_AB := ABS(rRL_TurntableForce_ChA - rRL_TurntableForce_ChB);
rTMR_RL_Force_Dev_BC := ABS(rRL_TurntableForce_ChB - rRL_TurntableForce_ChC);
rTMR_RL_Force_Dev_CA := ABS(rRL_TurntableForce_ChC - rRL_TurntableForce_ChA);

(* Real-Time Discrepancy Timers (40ms qualification filter) *)
rTMR_RL_Force_ChA_Discrep(IN := (rTMR_RL_Force_Dev_AB > 25.0) AND (rTMR_RL_Force_Dev_CA > 25.0), PT := T#40MS);
rTMR_RL_Force_ChB_Discrep(IN := (rTMR_RL_Force_Dev_AB > 25.0) AND (rTMR_RL_Force_Dev_BC > 25.0), PT := T#40MS);
rTMR_RL_Force_ChC_Discrep(IN := (rTMR_RL_Force_Dev_BC > 25.0) AND (rTMR_RL_Force_Dev_CA > 25.0), PT := T#40MS);

(* Channel Fault Latches combining physical transceiver health and discrepancy trips *)
rTMR_RL_Force_ChA_Fault := NOT bRL_TurntableForce_Valid_ChA OR rTMR_RL_Force_ChA_Discrep.Q;
rTMR_RL_Force_ChB_Fault := NOT bRL_TurntableForce_Valid_ChB OR rTMR_RL_Force_ChB_Discrep.Q;
rTMR_RL_Force_ChC_Fault := NOT bRL_TurntableForce_Valid_ChC OR rTMR_RL_Force_ChC_Discrep.Q;

(* 2oo3 Median Voting & Bumpless Degradation Logic Engine *)
IF (NOT rTMR_RL_Force_ChA_Fault) AND (NOT rTMR_RL_Force_ChB_Fault) AND (NOT rTMR_RL_Force_ChC_Fault) THEN
    (* All 3 channels nominal: Strict Median Selection *)
    rTMR_RL_Force_Degraded_1oo2 := FALSE;
    rTMR_RL_Force_Critical_Fail := FALSE;
    IF ((rRL_TurntableForce_ChA >= rRL_TurntableForce_ChB) AND (rRL_TurntableForce_ChA <= rRL_TurntableForce_ChC)) OR ((rRL_TurntableForce_ChA >= rRL_TurntableForce_ChC) AND (rRL_TurntableForce_ChA <= rRL_TurntableForce_ChB)) THEN
        rTMR_RL_Force_VotedValue := rRL_TurntableForce_ChA;
    ELSIF ((rRL_TurntableForce_ChB >= rRL_TurntableForce_ChA) AND (rRL_TurntableForce_ChB <= rRL_TurntableForce_ChC)) OR ((rRL_TurntableForce_ChB >= rRL_TurntableForce_ChC) AND (rRL_TurntableForce_ChB <= rRL_TurntableForce_ChA)) THEN
        rTMR_RL_Force_VotedValue := rRL_TurntableForce_ChB;
    ELSE
        rTMR_RL_Force_VotedValue := rRL_TurntableForce_ChC;
    END_IF;
ELSIF rTMR_RL_Force_ChA_Fault AND (NOT rTMR_RL_Force_ChB_Fault) AND (NOT rTMR_RL_Force_ChC_Fault) THEN
    (* Channel A Failed: Degrade to 1oo2 Average of B and C *)
    rTMR_RL_Force_Degraded_1oo2 := TRUE;
    rTMR_RL_Force_Critical_Fail := FALSE;
    rTMR_RL_Force_VotedValue := (rRL_TurntableForce_ChB + rRL_TurntableForce_ChC) * 0.5;
ELSIF rTMR_RL_Force_ChB_Fault AND (NOT rTMR_RL_Force_ChA_Fault) AND (NOT rTMR_RL_Force_ChC_Fault) THEN
    (* Channel B Failed: Degrade to 1oo2 Average of A and C *)
    rTMR_RL_Force_Degraded_1oo2 := TRUE;
    rTMR_RL_Force_Critical_Fail := FALSE;
    rTMR_RL_Force_VotedValue := (rRL_TurntableForce_ChA + rRL_TurntableForce_ChC) * 0.5;
ELSIF rTMR_RL_Force_ChC_Fault AND (NOT rTMR_RL_Force_ChA_Fault) AND (NOT rTMR_RL_Force_ChB_Fault) THEN
    (* Channel C Failed: Degrade to 1oo2 Average of A and B *)
    rTMR_RL_Force_Degraded_1oo2 := TRUE;
    rTMR_RL_Force_Critical_Fail := FALSE;
    rTMR_RL_Force_VotedValue := (rRL_TurntableForce_ChA + rRL_TurntableForce_ChB) * 0.5;
ELSE
    (* Multiple Channel Failures: Trip Critical Fail Flag & Freeze Last Known Safe *)
    rTMR_RL_Force_Degraded_1oo2 := FALSE;
    rTMR_RL_Force_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.RR: REAR RIGHT TURNTABLE LATERAL SCRUB FORCE [N] *)
(* Maximum Permissible Pairwise Sensor Deviation Threshold: 25.0 [N] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RR_Force_Dev_AB := ABS(rRR_TurntableForce_ChA - rRR_TurntableForce_ChB);
rTMR_RR_Force_Dev_BC := ABS(rRR_TurntableForce_ChB - rRR_TurntableForce_ChC);
rTMR_RR_Force_Dev_CA := ABS(rRR_TurntableForce_ChC - rRR_TurntableForce_ChA);

(* Real-Time Discrepancy Timers (40ms qualification filter) *)
rTMR_RR_Force_ChA_Discrep(IN := (rTMR_RR_Force_Dev_AB > 25.0) AND (rTMR_RR_Force_Dev_CA > 25.0), PT := T#40MS);
rTMR_RR_Force_ChB_Discrep(IN := (rTMR_RR_Force_Dev_AB > 25.0) AND (rTMR_RR_Force_Dev_BC > 25.0), PT := T#40MS);
rTMR_RR_Force_ChC_Discrep(IN := (rTMR_RR_Force_Dev_BC > 25.0) AND (rTMR_RR_Force_Dev_CA > 25.0), PT := T#40MS);

(* Channel Fault Latches combining physical transceiver health and discrepancy trips *)
rTMR_RR_Force_ChA_Fault := NOT bRR_TurntableForce_Valid_ChA OR rTMR_RR_Force_ChA_Discrep.Q;
rTMR_RR_Force_ChB_Fault := NOT bRR_TurntableForce_Valid_ChB OR rTMR_RR_Force_ChB_Discrep.Q;
rTMR_RR_Force_ChC_Fault := NOT bRR_TurntableForce_Valid_ChC OR rTMR_RR_Force_ChC_Discrep.Q;

(* 2oo3 Median Voting & Bumpless Degradation Logic Engine *)
IF (NOT rTMR_RR_Force_ChA_Fault) AND (NOT rTMR_RR_Force_ChB_Fault) AND (NOT rTMR_RR_Force_ChC_Fault) THEN
    (* All 3 channels nominal: Strict Median Selection *)
    rTMR_RR_Force_Degraded_1oo2 := FALSE;
    rTMR_RR_Force_Critical_Fail := FALSE;
    IF ((rRR_TurntableForce_ChA >= rRR_TurntableForce_ChB) AND (rRR_TurntableForce_ChA <= rRR_TurntableForce_ChC)) OR ((rRR_TurntableForce_ChA >= rRR_TurntableForce_ChC) AND (rRR_TurntableForce_ChA <= rRR_TurntableForce_ChB)) THEN
        rTMR_RR_Force_VotedValue := rRR_TurntableForce_ChA;
    ELSIF ((rRR_TurntableForce_ChB >= rRR_TurntableForce_ChA) AND (rRR_TurntableForce_ChB <= rRR_TurntableForce_ChC)) OR ((rRR_TurntableForce_ChB >= rRR_TurntableForce_ChC) AND (rRR_TurntableForce_ChB <= rRR_TurntableForce_ChA)) THEN
        rTMR_RR_Force_VotedValue := rRR_TurntableForce_ChB;
    ELSE
        rTMR_RR_Force_VotedValue := rRR_TurntableForce_ChC;
    END_IF;
ELSIF rTMR_RR_Force_ChA_Fault AND (NOT rTMR_RR_Force_ChB_Fault) AND (NOT rTMR_RR_Force_ChC_Fault) THEN
    (* Channel A Failed: Degrade to 1oo2 Average of B and C *)
    rTMR_RR_Force_Degraded_1oo2 := TRUE;
    rTMR_RR_Force_Critical_Fail := FALSE;
    rTMR_RR_Force_VotedValue := (rRR_TurntableForce_ChB + rRR_TurntableForce_ChC) * 0.5;
ELSIF rTMR_RR_Force_ChB_Fault AND (NOT rTMR_RR_Force_ChA_Fault) AND (NOT rTMR_RR_Force_ChC_Fault) THEN
    (* Channel B Failed: Degrade to 1oo2 Average of A and C *)
    rTMR_RR_Force_Degraded_1oo2 := TRUE;
    rTMR_RR_Force_Critical_Fail := FALSE;
    rTMR_RR_Force_VotedValue := (rRR_TurntableForce_ChA + rRR_TurntableForce_ChC) * 0.5;
ELSIF rTMR_RR_Force_ChC_Fault AND (NOT rTMR_RR_Force_ChA_Fault) AND (NOT rTMR_RR_Force_ChB_Fault) THEN
    (* Channel C Failed: Degrade to 1oo2 Average of A and B *)
    rTMR_RR_Force_Degraded_1oo2 := TRUE;
    rTMR_RR_Force_Critical_Fail := FALSE;
    rTMR_RR_Force_VotedValue := (rRR_TurntableForce_ChA + rRR_TurntableForce_ChB) * 0.5;
ELSE
    (* Multiple Channel Failures: Trip Critical Fail Flag & Freeze Last Known Safe *)
    rTMR_RR_Force_Degraded_1oo2 := FALSE;
    rTMR_RR_Force_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.FL_Toe: FRONT LEFT WHEEL TOE ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.015 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FL_Toe_Dev_AB := ABS(rFL_ToeAngle_ChA - rFL_ToeAngle_ChB);
rTMR_FL_Toe_Dev_BC := ABS(rFL_ToeAngle_ChB - rFL_ToeAngle_ChC);
rTMR_FL_Toe_Dev_CA := ABS(rFL_ToeAngle_ChC - rFL_ToeAngle_ChA);

rTMR_FL_Toe_ChA_Discrep(IN := (rTMR_FL_Toe_Dev_AB > 0.015) AND (rTMR_FL_Toe_Dev_CA > 0.015), PT := T#40MS);
rTMR_FL_Toe_ChB_Discrep(IN := (rTMR_FL_Toe_Dev_AB > 0.015) AND (rTMR_FL_Toe_Dev_BC > 0.015), PT := T#40MS);
rTMR_FL_Toe_ChC_Discrep(IN := (rTMR_FL_Toe_Dev_BC > 0.015) AND (rTMR_FL_Toe_Dev_CA > 0.015), PT := T#40MS);

rTMR_FL_Toe_ChA_Fault := NOT bFL_ToeAngle_Valid_ChA OR rTMR_FL_Toe_ChA_Discrep.Q;
rTMR_FL_Toe_ChB_Fault := NOT bFL_ToeAngle_Valid_ChB OR rTMR_FL_Toe_ChB_Discrep.Q;
rTMR_FL_Toe_ChC_Fault := NOT bFL_ToeAngle_Valid_ChC OR rTMR_FL_Toe_ChC_Discrep.Q;

IF (NOT rTMR_FL_Toe_ChA_Fault) AND (NOT rTMR_FL_Toe_ChB_Fault) AND (NOT rTMR_FL_Toe_ChC_Fault) THEN
    rTMR_FL_Toe_Degraded_1oo2 := FALSE;
    rTMR_FL_Toe_Critical_Fail := FALSE;
    IF ((rFL_ToeAngle_ChA >= rFL_ToeAngle_ChB) AND (rFL_ToeAngle_ChA <= rFL_ToeAngle_ChC)) OR ((rFL_ToeAngle_ChA >= rFL_ToeAngle_ChC) AND (rFL_ToeAngle_ChA <= rFL_ToeAngle_ChB)) THEN
        rTMR_FL_Toe_VotedValue := rFL_ToeAngle_ChA;
    ELSIF ((rFL_ToeAngle_ChB >= rFL_ToeAngle_ChA) AND (rFL_ToeAngle_ChB <= rFL_ToeAngle_ChC)) OR ((rFL_ToeAngle_ChB >= rFL_ToeAngle_ChC) AND (rFL_ToeAngle_ChB <= rFL_ToeAngle_ChA)) THEN
        rTMR_FL_Toe_VotedValue := rFL_ToeAngle_ChB;
    ELSE
        rTMR_FL_Toe_VotedValue := rFL_ToeAngle_ChC;
    END_IF;
ELSIF rTMR_FL_Toe_ChA_Fault AND (NOT rTMR_FL_Toe_ChB_Fault) AND (NOT rTMR_FL_Toe_ChC_Fault) THEN
    rTMR_FL_Toe_Degraded_1oo2 := TRUE;
    rTMR_FL_Toe_Critical_Fail := FALSE;
    rTMR_FL_Toe_VotedValue := (rFL_ToeAngle_ChB + rFL_ToeAngle_ChC) * 0.5;
ELSIF rTMR_FL_Toe_ChB_Fault AND (NOT rTMR_FL_Toe_ChA_Fault) AND (NOT rTMR_FL_Toe_ChC_Fault) THEN
    rTMR_FL_Toe_Degraded_1oo2 := TRUE;
    rTMR_FL_Toe_Critical_Fail := FALSE;
    rTMR_FL_Toe_VotedValue := (rFL_ToeAngle_ChA + rFL_ToeAngle_ChC) * 0.5;
ELSIF rTMR_FL_Toe_ChC_Fault AND (NOT rTMR_FL_Toe_ChA_Fault) AND (NOT rTMR_FL_Toe_ChB_Fault) THEN
    rTMR_FL_Toe_Degraded_1oo2 := TRUE;
    rTMR_FL_Toe_Critical_Fail := FALSE;
    rTMR_FL_Toe_VotedValue := (rFL_ToeAngle_ChA + rFL_ToeAngle_ChB) * 0.5;
ELSE
    rTMR_FL_Toe_Degraded_1oo2 := FALSE;
    rTMR_FL_Toe_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.FR_Toe: FRONT RIGHT WHEEL TOE ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.015 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FR_Toe_Dev_AB := ABS(rFR_ToeAngle_ChA - rFR_ToeAngle_ChB);
rTMR_FR_Toe_Dev_BC := ABS(rFR_ToeAngle_ChB - rFR_ToeAngle_ChC);
rTMR_FR_Toe_Dev_CA := ABS(rFR_ToeAngle_ChC - rFR_ToeAngle_ChA);

rTMR_FR_Toe_ChA_Discrep(IN := (rTMR_FR_Toe_Dev_AB > 0.015) AND (rTMR_FR_Toe_Dev_CA > 0.015), PT := T#40MS);
rTMR_FR_Toe_ChB_Discrep(IN := (rTMR_FR_Toe_Dev_AB > 0.015) AND (rTMR_FR_Toe_Dev_BC > 0.015), PT := T#40MS);
rTMR_FR_Toe_ChC_Discrep(IN := (rTMR_FR_Toe_Dev_BC > 0.015) AND (rTMR_FR_Toe_Dev_CA > 0.015), PT := T#40MS);

rTMR_FR_Toe_ChA_Fault := NOT bFR_ToeAngle_Valid_ChA OR rTMR_FR_Toe_ChA_Discrep.Q;
rTMR_FR_Toe_ChB_Fault := NOT bFR_ToeAngle_Valid_ChB OR rTMR_FR_Toe_ChB_Discrep.Q;
rTMR_FR_Toe_ChC_Fault := NOT bFR_ToeAngle_Valid_ChC OR rTMR_FR_Toe_ChC_Discrep.Q;

IF (NOT rTMR_FR_Toe_ChA_Fault) AND (NOT rTMR_FR_Toe_ChB_Fault) AND (NOT rTMR_FR_Toe_ChC_Fault) THEN
    rTMR_FR_Toe_Degraded_1oo2 := FALSE;
    rTMR_FR_Toe_Critical_Fail := FALSE;
    IF ((rFR_ToeAngle_ChA >= rFR_ToeAngle_ChB) AND (rFR_ToeAngle_ChA <= rFR_ToeAngle_ChC)) OR ((rFR_ToeAngle_ChA >= rFR_ToeAngle_ChC) AND (rFR_ToeAngle_ChA <= rFR_ToeAngle_ChB)) THEN
        rTMR_FR_Toe_VotedValue := rFR_ToeAngle_ChA;
    ELSIF ((rFR_ToeAngle_ChB >= rFR_ToeAngle_ChA) AND (rFR_ToeAngle_ChB <= rFR_ToeAngle_ChC)) OR ((rFR_ToeAngle_ChB >= rFR_ToeAngle_ChC) AND (rFR_ToeAngle_ChB <= rFR_ToeAngle_ChA)) THEN
        rTMR_FR_Toe_VotedValue := rFR_ToeAngle_ChB;
    ELSE
        rTMR_FR_Toe_VotedValue := rFR_ToeAngle_ChC;
    END_IF;
ELSIF rTMR_FR_Toe_ChA_Fault AND (NOT rTMR_FR_Toe_ChB_Fault) AND (NOT rTMR_FR_Toe_ChC_Fault) THEN
    rTMR_FR_Toe_Degraded_1oo2 := TRUE;
    rTMR_FR_Toe_Critical_Fail := FALSE;
    rTMR_FR_Toe_VotedValue := (rFR_ToeAngle_ChB + rFR_ToeAngle_ChC) * 0.5;
ELSIF rTMR_FR_Toe_ChB_Fault AND (NOT rTMR_FR_Toe_ChA_Fault) AND (NOT rTMR_FR_Toe_ChC_Fault) THEN
    rTMR_FR_Toe_Degraded_1oo2 := TRUE;
    rTMR_FR_Toe_Critical_Fail := FALSE;
    rTMR_FR_Toe_VotedValue := (rFR_ToeAngle_ChA + rFR_ToeAngle_ChC) * 0.5;
ELSIF rTMR_FR_Toe_ChC_Fault AND (NOT rTMR_FR_Toe_ChA_Fault) AND (NOT rTMR_FR_Toe_ChB_Fault) THEN
    rTMR_FR_Toe_Degraded_1oo2 := TRUE;
    rTMR_FR_Toe_Critical_Fail := FALSE;
    rTMR_FR_Toe_VotedValue := (rFR_ToeAngle_ChA + rFR_ToeAngle_ChB) * 0.5;
ELSE
    rTMR_FR_Toe_Degraded_1oo2 := FALSE;
    rTMR_FR_Toe_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.RL_Toe: REAR LEFT WHEEL TOE ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.015 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RL_Toe_Dev_AB := ABS(rRL_ToeAngle_ChA - rRL_ToeAngle_ChB);
rTMR_RL_Toe_Dev_BC := ABS(rRL_ToeAngle_ChB - rRL_ToeAngle_ChC);
rTMR_RL_Toe_Dev_CA := ABS(rRL_ToeAngle_ChC - rRL_ToeAngle_ChA);

rTMR_RL_Toe_ChA_Discrep(IN := (rTMR_RL_Toe_Dev_AB > 0.015) AND (rTMR_RL_Toe_Dev_CA > 0.015), PT := T#40MS);
rTMR_RL_Toe_ChB_Discrep(IN := (rTMR_RL_Toe_Dev_AB > 0.015) AND (rTMR_RL_Toe_Dev_BC > 0.015), PT := T#40MS);
rTMR_RL_Toe_ChC_Discrep(IN := (rTMR_RL_Toe_Dev_BC > 0.015) AND (rTMR_RL_Toe_Dev_CA > 0.015), PT := T#40MS);

rTMR_RL_Toe_ChA_Fault := NOT bRL_ToeAngle_Valid_ChA OR rTMR_RL_Toe_ChA_Discrep.Q;
rTMR_RL_Toe_ChB_Fault := NOT bRL_ToeAngle_Valid_ChB OR rTMR_RL_Toe_ChB_Discrep.Q;
rTMR_RL_Toe_ChC_Fault := NOT bRL_ToeAngle_Valid_ChC OR rTMR_RL_Toe_ChC_Discrep.Q;

IF (NOT rTMR_RL_Toe_ChA_Fault) AND (NOT rTMR_RL_Toe_ChB_Fault) AND (NOT rTMR_RL_Toe_ChC_Fault) THEN
    rTMR_RL_Toe_Degraded_1oo2 := FALSE;
    rTMR_RL_Toe_Critical_Fail := FALSE;
    IF ((rRL_ToeAngle_ChA >= rRL_ToeAngle_ChB) AND (rRL_ToeAngle_ChA <= rRL_ToeAngle_ChC)) OR ((rRL_ToeAngle_ChA >= rRL_ToeAngle_ChC) AND (rRL_ToeAngle_ChA <= rRL_ToeAngle_ChB)) THEN
        rTMR_RL_Toe_VotedValue := rRL_ToeAngle_ChA;
    ELSIF ((rRL_ToeAngle_ChB >= rRL_ToeAngle_ChA) AND (rRL_ToeAngle_ChB <= rRL_ToeAngle_ChC)) OR ((rRL_ToeAngle_ChB >= rRL_ToeAngle_ChC) AND (rRL_ToeAngle_ChB <= rRL_ToeAngle_ChA)) THEN
        rTMR_RL_Toe_VotedValue := rRL_ToeAngle_ChB;
    ELSE
        rTMR_RL_Toe_VotedValue := rRL_ToeAngle_ChC;
    END_IF;
ELSIF rTMR_RL_Toe_ChA_Fault AND (NOT rTMR_RL_Toe_ChB_Fault) AND (NOT rTMR_RL_Toe_ChC_Fault) THEN
    rTMR_RL_Toe_Degraded_1oo2 := TRUE;
    rTMR_RL_Toe_Critical_Fail := FALSE;
    rTMR_RL_Toe_VotedValue := (rRL_ToeAngle_ChB + rRL_ToeAngle_ChC) * 0.5;
ELSIF rTMR_RL_Toe_ChB_Fault AND (NOT rTMR_RL_Toe_ChA_Fault) AND (NOT rTMR_RL_Toe_ChC_Fault) THEN
    rTMR_RL_Toe_Degraded_1oo2 := TRUE;
    rTMR_RL_Toe_Critical_Fail := FALSE;
    rTMR_RL_Toe_VotedValue := (rRL_ToeAngle_ChA + rRL_ToeAngle_ChC) * 0.5;
ELSIF rTMR_RL_Toe_ChC_Fault AND (NOT rTMR_RL_Toe_ChA_Fault) AND (NOT rTMR_RL_Toe_ChB_Fault) THEN
    rTMR_RL_Toe_Degraded_1oo2 := TRUE;
    rTMR_RL_Toe_Critical_Fail := FALSE;
    rTMR_RL_Toe_VotedValue := (rRL_ToeAngle_ChA + rRL_ToeAngle_ChB) * 0.5;
ELSE
    rTMR_RL_Toe_Degraded_1oo2 := FALSE;
    rTMR_RL_Toe_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.RR_Toe: REAR RIGHT WHEEL TOE ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.015 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RR_Toe_Dev_AB := ABS(rRR_ToeAngle_ChA - rRR_ToeAngle_ChB);
rTMR_RR_Toe_Dev_BC := ABS(rRR_ToeAngle_ChB - rRR_ToeAngle_ChC);
rTMR_RR_Toe_Dev_CA := ABS(rRR_ToeAngle_ChC - rRR_ToeAngle_ChA);

rTMR_RR_Toe_ChA_Discrep(IN := (rTMR_RR_Toe_Dev_AB > 0.015) AND (rTMR_RR_Toe_Dev_CA > 0.015), PT := T#40MS);
rTMR_RR_Toe_ChB_Discrep(IN := (rTMR_RR_Toe_Dev_AB > 0.015) AND (rTMR_RR_Toe_Dev_BC > 0.015), PT := T#40MS);
rTMR_RR_Toe_ChC_Discrep(IN := (rTMR_RR_Toe_Dev_BC > 0.015) AND (rTMR_RR_Toe_Dev_CA > 0.015), PT := T#40MS);

rTMR_RR_Toe_ChA_Fault := NOT bRR_ToeAngle_Valid_ChA OR rTMR_RR_Toe_ChA_Discrep.Q;
rTMR_RR_Toe_ChB_Fault := NOT bRR_ToeAngle_Valid_ChB OR rTMR_RR_Toe_ChB_Discrep.Q;
rTMR_RR_Toe_ChC_Fault := NOT bRR_ToeAngle_Valid_ChC OR rTMR_RR_Toe_ChC_Discrep.Q;

IF (NOT rTMR_RR_Toe_ChA_Fault) AND (NOT rTMR_RR_Toe_ChB_Fault) AND (NOT rTMR_RR_Toe_ChC_Fault) THEN
    rTMR_RR_Toe_Degraded_1oo2 := FALSE;
    rTMR_RR_Toe_Critical_Fail := FALSE;
    IF ((rRR_ToeAngle_ChA >= rRR_ToeAngle_ChB) AND (rRR_ToeAngle_ChA <= rRR_ToeAngle_ChC)) OR ((rRR_ToeAngle_ChA >= rRR_ToeAngle_ChC) AND (rRR_ToeAngle_ChA <= rRR_ToeAngle_ChB)) THEN
        rTMR_RR_Toe_VotedValue := rRR_ToeAngle_ChA;
    ELSIF ((rRR_ToeAngle_ChB >= rRR_ToeAngle_ChA) AND (rRR_ToeAngle_ChB <= rRR_ToeAngle_ChC)) OR ((rRR_ToeAngle_ChB >= rRR_ToeAngle_ChC) AND (rRR_ToeAngle_ChB <= rRR_ToeAngle_ChA)) THEN
        rTMR_RR_Toe_VotedValue := rRR_ToeAngle_ChB;
    ELSE
        rTMR_RR_Toe_VotedValue := rRR_ToeAngle_ChC;
    END_IF;
ELSIF rTMR_RR_Toe_ChA_Fault AND (NOT rTMR_RR_Toe_ChB_Fault) AND (NOT rTMR_RR_Toe_ChC_Fault) THEN
    rTMR_RR_Toe_Degraded_1oo2 := TRUE;
    rTMR_RR_Toe_Critical_Fail := FALSE;
    rTMR_RR_Toe_VotedValue := (rRR_ToeAngle_ChB + rRR_ToeAngle_ChC) * 0.5;
ELSIF rTMR_RR_Toe_ChB_Fault AND (NOT rTMR_RR_Toe_ChA_Fault) AND (NOT rTMR_RR_Toe_ChC_Fault) THEN
    rTMR_RR_Toe_Degraded_1oo2 := TRUE;
    rTMR_RR_Toe_Critical_Fail := FALSE;
    rTMR_RR_Toe_VotedValue := (rRR_ToeAngle_ChA + rRR_ToeAngle_ChC) * 0.5;
ELSIF rTMR_RR_Toe_ChC_Fault AND (NOT rTMR_RR_Toe_ChA_Fault) AND (NOT rTMR_RR_Toe_ChB_Fault) THEN
    rTMR_RR_Toe_Degraded_1oo2 := TRUE;
    rTMR_RR_Toe_Critical_Fail := FALSE;
    rTMR_RR_Toe_VotedValue := (rRR_ToeAngle_ChA + rRR_ToeAngle_ChB) * 0.5;
ELSE
    rTMR_RR_Toe_Degraded_1oo2 := FALSE;
    rTMR_RR_Toe_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.FL_Camber: FRONT LEFT WHEEL CAMBER ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FL_Camber_Dev_AB := ABS(rFL_CamberAngle_ChA - rFL_CamberAngle_ChB);
rTMR_FL_Camber_Dev_BC := ABS(rFL_CamberAngle_ChB - rFL_CamberAngle_ChC);
rTMR_FL_Camber_Dev_CA := ABS(rFL_CamberAngle_ChC - rFL_CamberAngle_ChA);

rTMR_FL_Camber_ChA_Discrep(IN := (rTMR_FL_Camber_Dev_AB > 0.020) AND (rTMR_FL_Camber_Dev_CA > 0.020), PT := T#40MS);
rTMR_FL_Camber_ChB_Discrep(IN := (rTMR_FL_Camber_Dev_AB > 0.020) AND (rTMR_FL_Camber_Dev_BC > 0.020), PT := T#40MS);
rTMR_FL_Camber_ChC_Discrep(IN := (rTMR_FL_Camber_Dev_BC > 0.020) AND (rTMR_FL_Camber_Dev_CA > 0.020), PT := T#40MS);

rTMR_FL_Camber_ChA_Fault := NOT bFL_CamberAngle_Valid_ChA OR rTMR_FL_Camber_ChA_Discrep.Q;
rTMR_FL_Camber_ChB_Fault := NOT bFL_CamberAngle_Valid_ChB OR rTMR_FL_Camber_ChB_Discrep.Q;
rTMR_FL_Camber_ChC_Fault := NOT bFL_CamberAngle_Valid_ChC OR rTMR_FL_Camber_ChC_Discrep.Q;

IF (NOT rTMR_FL_Camber_ChA_Fault) AND (NOT rTMR_FL_Camber_ChB_Fault) AND (NOT rTMR_FL_Camber_ChC_Fault) THEN
    rTMR_FL_Camber_Degraded_1oo2 := FALSE;
    rTMR_FL_Camber_Critical_Fail := FALSE;
    IF ((rFL_CamberAngle_ChA >= rFL_CamberAngle_ChB) AND (rFL_CamberAngle_ChA <= rFL_CamberAngle_ChC)) OR ((rFL_CamberAngle_ChA >= rFL_CamberAngle_ChC) AND (rFL_CamberAngle_ChA <= rFL_CamberAngle_ChB)) THEN
        rTMR_FL_Camber_VotedValue := rFL_CamberAngle_ChA;
    ELSIF ((rFL_CamberAngle_ChB >= rFL_CamberAngle_ChA) AND (rFL_CamberAngle_ChB <= rFL_CamberAngle_ChC)) OR ((rFL_CamberAngle_ChB >= rFL_CamberAngle_ChC) AND (rFL_CamberAngle_ChB <= rFL_CamberAngle_ChA)) THEN
        rTMR_FL_Camber_VotedValue := rFL_CamberAngle_ChB;
    ELSE
        rTMR_FL_Camber_VotedValue := rFL_CamberAngle_ChC;
    END_IF;
ELSIF rTMR_FL_Camber_ChA_Fault AND (NOT rTMR_FL_Camber_ChB_Fault) AND (NOT rTMR_FL_Camber_ChC_Fault) THEN
    rTMR_FL_Camber_Degraded_1oo2 := TRUE;
    rTMR_FL_Camber_Critical_Fail := FALSE;
    rTMR_FL_Camber_VotedValue := (rFL_CamberAngle_ChB + rFL_CamberAngle_ChC) * 0.5;
ELSIF rTMR_FL_Camber_ChB_Fault AND (NOT rTMR_FL_Camber_ChA_Fault) AND (NOT rTMR_FL_Camber_ChC_Fault) THEN
    rTMR_FL_Camber_Degraded_1oo2 := TRUE;
    rTMR_FL_Camber_Critical_Fail := FALSE;
    rTMR_FL_Camber_VotedValue := (rFL_CamberAngle_ChA + rFL_CamberAngle_ChC) * 0.5;
ELSIF rTMR_FL_Camber_ChC_Fault AND (NOT rTMR_FL_Camber_ChA_Fault) AND (NOT rTMR_FL_Camber_ChB_Fault) THEN
    rTMR_FL_Camber_Degraded_1oo2 := TRUE;
    rTMR_FL_Camber_Critical_Fail := FALSE;
    rTMR_FL_Camber_VotedValue := (rFL_CamberAngle_ChA + rFL_CamberAngle_ChB) * 0.5;
ELSE
    rTMR_FL_Camber_Degraded_1oo2 := FALSE;
    rTMR_FL_Camber_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.FR_Camber: FRONT RIGHT WHEEL CAMBER ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FR_Camber_Dev_AB := ABS(rFR_CamberAngle_ChA - rFR_CamberAngle_ChB);
rTMR_FR_Camber_Dev_BC := ABS(rFR_CamberAngle_ChB - rFR_CamberAngle_ChC);
rTMR_FR_Camber_Dev_CA := ABS(rFR_CamberAngle_ChC - rFR_CamberAngle_ChA);

rTMR_FR_Camber_ChA_Discrep(IN := (rTMR_FR_Camber_Dev_AB > 0.020) AND (rTMR_FR_Camber_Dev_CA > 0.020), PT := T#40MS);
rTMR_FR_Camber_ChB_Discrep(IN := (rTMR_FR_Camber_Dev_AB > 0.020) AND (rTMR_FR_Camber_Dev_BC > 0.020), PT := T#40MS);
rTMR_FR_Camber_ChC_Discrep(IN := (rTMR_FR_Camber_Dev_BC > 0.020) AND (rTMR_FR_Camber_Dev_CA > 0.020), PT := T#40MS);

rTMR_FR_Camber_ChA_Fault := NOT bFR_CamberAngle_Valid_ChA OR rTMR_FR_Camber_ChA_Discrep.Q;
rTMR_FR_Camber_ChB_Fault := NOT bFR_CamberAngle_Valid_ChB OR rTMR_FR_Camber_ChB_Discrep.Q;
rTMR_FR_Camber_ChC_Fault := NOT bFR_CamberAngle_Valid_ChC OR rTMR_FR_Camber_ChC_Discrep.Q;

IF (NOT rTMR_FR_Camber_ChA_Fault) AND (NOT rTMR_FR_Camber_ChB_Fault) AND (NOT rTMR_FR_Camber_ChC_Fault) THEN
    rTMR_FR_Camber_Degraded_1oo2 := FALSE;
    rTMR_FR_Camber_Critical_Fail := FALSE;
    IF ((rFR_CamberAngle_ChA >= rFR_CamberAngle_ChB) AND (rFR_CamberAngle_ChA <= rFR_CamberAngle_ChC)) OR ((rFR_CamberAngle_ChA >= rFR_CamberAngle_ChC) AND (rFR_CamberAngle_ChA <= rFR_CamberAngle_ChB)) THEN
        rTMR_FR_Camber_VotedValue := rFR_CamberAngle_ChA;
    ELSIF ((rFR_CamberAngle_ChB >= rFR_CamberAngle_ChA) AND (rFR_CamberAngle_ChB <= rFR_CamberAngle_ChC)) OR ((rFR_CamberAngle_ChB >= rFR_CamberAngle_ChC) AND (rFR_CamberAngle_ChB <= rFR_CamberAngle_ChA)) THEN
        rTMR_FR_Camber_VotedValue := rFR_CamberAngle_ChB;
    ELSE
        rTMR_FR_Camber_VotedValue := rFR_CamberAngle_ChC;
    END_IF;
ELSIF rTMR_FR_Camber_ChA_Fault AND (NOT rTMR_FR_Camber_ChB_Fault) AND (NOT rTMR_FR_Camber_ChC_Fault) THEN
    rTMR_FR_Camber_Degraded_1oo2 := TRUE;
    rTMR_FR_Camber_Critical_Fail := FALSE;
    rTMR_FR_Camber_VotedValue := (rFR_CamberAngle_ChB + rFR_CamberAngle_ChC) * 0.5;
ELSIF rTMR_FR_Camber_ChB_Fault AND (NOT rTMR_FR_Camber_ChA_Fault) AND (NOT rTMR_FR_Camber_ChC_Fault) THEN
    rTMR_FR_Camber_Degraded_1oo2 := TRUE;
    rTMR_FR_Camber_Critical_Fail := FALSE;
    rTMR_FR_Camber_VotedValue := (rFR_CamberAngle_ChA + rFR_CamberAngle_ChC) * 0.5;
ELSIF rTMR_FR_Camber_ChC_Fault AND (NOT rTMR_FR_Camber_ChA_Fault) AND (NOT rTMR_FR_Camber_ChB_Fault) THEN
    rTMR_FR_Camber_Degraded_1oo2 := TRUE;
    rTMR_FR_Camber_Critical_Fail := FALSE;
    rTMR_FR_Camber_VotedValue := (rFR_CamberAngle_ChA + rFR_CamberAngle_ChB) * 0.5;
ELSE
    rTMR_FR_Camber_Degraded_1oo2 := FALSE;
    rTMR_FR_Camber_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.RL_Camber: REAR LEFT WHEEL CAMBER ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RL_Camber_Dev_AB := ABS(rRL_CamberAngle_ChA - rRL_CamberAngle_ChB);
rTMR_RL_Camber_Dev_BC := ABS(rRL_CamberAngle_ChB - rRL_CamberAngle_ChC);
rTMR_RL_Camber_Dev_CA := ABS(rRL_CamberAngle_ChC - rRL_CamberAngle_ChA);

rTMR_RL_Camber_ChA_Discrep(IN := (rTMR_RL_Camber_Dev_AB > 0.020) AND (rTMR_RL_Camber_Dev_CA > 0.020), PT := T#40MS);
rTMR_RL_Camber_ChB_Discrep(IN := (rTMR_RL_Camber_Dev_AB > 0.020) AND (rTMR_RL_Camber_Dev_BC > 0.020), PT := T#40MS);
rTMR_RL_Camber_ChC_Discrep(IN := (rTMR_RL_Camber_Dev_BC > 0.020) AND (rTMR_RL_Camber_Dev_CA > 0.020), PT := T#40MS);

rTMR_RL_Camber_ChA_Fault := NOT bRL_CamberAngle_Valid_ChA OR rTMR_RL_Camber_ChA_Discrep.Q;
rTMR_RL_Camber_ChB_Fault := NOT bRL_CamberAngle_Valid_ChB OR rTMR_RL_Camber_ChB_Discrep.Q;
rTMR_RL_Camber_ChC_Fault := NOT bRL_CamberAngle_Valid_ChC OR rTMR_RL_Camber_ChC_Discrep.Q;

IF (NOT rTMR_RL_Camber_ChA_Fault) AND (NOT rTMR_RL_Camber_ChB_Fault) AND (NOT rTMR_RL_Camber_ChC_Fault) THEN
    rTMR_RL_Camber_Degraded_1oo2 := FALSE;
    rTMR_RL_Camber_Critical_Fail := FALSE;
    IF ((rRL_CamberAngle_ChA >= rRL_CamberAngle_ChB) AND (rRL_CamberAngle_ChA <= rRL_CamberAngle_ChC)) OR ((rRL_CamberAngle_ChA >= rRL_CamberAngle_ChC) AND (rRL_CamberAngle_ChA <= rRL_CamberAngle_ChB)) THEN
        rTMR_RL_Camber_VotedValue := rRL_CamberAngle_ChA;
    ELSIF ((rRL_CamberAngle_ChB >= rRL_CamberAngle_ChA) AND (rRL_CamberAngle_ChB <= rRL_CamberAngle_ChC)) OR ((rRL_CamberAngle_ChB >= rRL_CamberAngle_ChC) AND (rRL_CamberAngle_ChB <= rRL_CamberAngle_ChA)) THEN
        rTMR_RL_Camber_VotedValue := rRL_CamberAngle_ChB;
    ELSE
        rTMR_RL_Camber_VotedValue := rRL_CamberAngle_ChC;
    END_IF;
ELSIF rTMR_RL_Camber_ChA_Fault AND (NOT rTMR_RL_Camber_ChB_Fault) AND (NOT rTMR_RL_Camber_ChC_Fault) THEN
    rTMR_RL_Camber_Degraded_1oo2 := TRUE;
    rTMR_RL_Camber_Critical_Fail := FALSE;
    rTMR_RL_Camber_VotedValue := (rRL_CamberAngle_ChB + rRL_CamberAngle_ChC) * 0.5;
ELSIF rTMR_RL_Camber_ChB_Fault AND (NOT rTMR_RL_Camber_ChA_Fault) AND (NOT rTMR_RL_Camber_ChC_Fault) THEN
    rTMR_RL_Camber_Degraded_1oo2 := TRUE;
    rTMR_RL_Camber_Critical_Fail := FALSE;
    rTMR_RL_Camber_VotedValue := (rRL_CamberAngle_ChA + rRL_CamberAngle_ChC) * 0.5;
ELSIF rTMR_RL_Camber_ChC_Fault AND (NOT rTMR_RL_Camber_ChA_Fault) AND (NOT rTMR_RL_Camber_ChB_Fault) THEN
    rTMR_RL_Camber_Degraded_1oo2 := TRUE;
    rTMR_RL_Camber_Critical_Fail := FALSE;
    rTMR_RL_Camber_VotedValue := (rRL_CamberAngle_ChA + rRL_CamberAngle_ChB) * 0.5;
ELSE
    rTMR_RL_Camber_Degraded_1oo2 := FALSE;
    rTMR_RL_Camber_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2.RR_Camber: REAR RIGHT WHEEL CAMBER ANGLE [deg] *)
(* Permissible Pairwise Angular Discrepancy: 0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RR_Camber_Dev_AB := ABS(rRR_CamberAngle_ChA - rRR_CamberAngle_ChB);
rTMR_RR_Camber_Dev_BC := ABS(rRR_CamberAngle_ChB - rRR_CamberAngle_ChC);
rTMR_RR_Camber_Dev_CA := ABS(rRR_CamberAngle_ChC - rRR_CamberAngle_ChA);

rTMR_RR_Camber_ChA_Discrep(IN := (rTMR_RR_Camber_Dev_AB > 0.020) AND (rTMR_RR_Camber_Dev_CA > 0.020), PT := T#40MS);
rTMR_RR_Camber_ChB_Discrep(IN := (rTMR_RR_Camber_Dev_AB > 0.020) AND (rTMR_RR_Camber_Dev_BC > 0.020), PT := T#40MS);
rTMR_RR_Camber_ChC_Discrep(IN := (rTMR_RR_Camber_Dev_BC > 0.020) AND (rTMR_RR_Camber_Dev_CA > 0.020), PT := T#40MS);

rTMR_RR_Camber_ChA_Fault := NOT bRR_CamberAngle_Valid_ChA OR rTMR_RR_Camber_ChA_Discrep.Q;
rTMR_RR_Camber_ChB_Fault := NOT bRR_CamberAngle_Valid_ChB OR rTMR_RR_Camber_ChB_Discrep.Q;
rTMR_RR_Camber_ChC_Fault := NOT bRR_CamberAngle_Valid_ChC OR rTMR_RR_Camber_ChC_Discrep.Q;

IF (NOT rTMR_RR_Camber_ChA_Fault) AND (NOT rTMR_RR_Camber_ChB_Fault) AND (NOT rTMR_RR_Camber_ChC_Fault) THEN
    rTMR_RR_Camber_Degraded_1oo2 := FALSE;
    rTMR_RR_Camber_Critical_Fail := FALSE;
    IF ((rRR_CamberAngle_ChA >= rRR_CamberAngle_ChB) AND (rRR_CamberAngle_ChA <= rRR_CamberAngle_ChC)) OR ((rRR_CamberAngle_ChA >= rRR_CamberAngle_ChC) AND (rRR_CamberAngle_ChA <= rRR_CamberAngle_ChB)) THEN
        rTMR_RR_Camber_VotedValue := rRR_CamberAngle_ChA;
    ELSIF ((rRR_CamberAngle_ChB >= rRR_CamberAngle_ChA) AND (rRR_CamberAngle_ChB <= rRR_CamberAngle_ChC)) OR ((rRR_CamberAngle_ChB >= rRR_CamberAngle_ChC) AND (rRR_CamberAngle_ChB <= rRR_CamberAngle_ChA)) THEN
        rTMR_RR_Camber_VotedValue := rRR_CamberAngle_ChB;
    ELSE
        rTMR_RR_Camber_VotedValue := rRR_CamberAngle_ChC;
    END_IF;
ELSIF rTMR_RR_Camber_ChA_Fault AND (NOT rTMR_RR_Camber_ChB_Fault) AND (NOT rTMR_RR_Camber_ChC_Fault) THEN
    rTMR_RR_Camber_Degraded_1oo2 := TRUE;
    rTMR_RR_Camber_Critical_Fail := FALSE;
    rTMR_RR_Camber_VotedValue := (rRR_CamberAngle_ChB + rRR_CamberAngle_ChC) * 0.5;
ELSIF rTMR_RR_Camber_ChB_Fault AND (NOT rTMR_RR_Camber_ChA_Fault) AND (NOT rTMR_RR_Camber_ChC_Fault) THEN
    rTMR_RR_Camber_Degraded_1oo2 := TRUE;
    rTMR_RR_Camber_Critical_Fail := FALSE;
    rTMR_RR_Camber_VotedValue := (rRR_CamberAngle_ChA + rRR_CamberAngle_ChC) * 0.5;
ELSIF rTMR_RR_Camber_ChC_Fault AND (NOT rTMR_RR_Camber_ChA_Fault) AND (NOT rTMR_RR_Camber_ChB_Fault) THEN
    rTMR_RR_Camber_Degraded_1oo2 := TRUE;
    rTMR_RR_Camber_Critical_Fail := FALSE;
    rTMR_RR_Camber_VotedValue := (rRR_CamberAngle_ChA + rRR_CamberAngle_ChB) * 0.5;
ELSE
    rTMR_RR_Camber_Degraded_1oo2 := FALSE;
    rTMR_RR_Camber_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 3.FL_Height: FRONT LEFT RIDE HEIGHT [mm] *)
(* Permissible Pairwise Displacement Discrepancy: 0.800 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FL_Height_Dev_AB := ABS(rFL_RideHeight_ChA - rFL_RideHeight_ChB);
rTMR_FL_Height_Dev_BC := ABS(rFL_RideHeight_ChB - rFL_RideHeight_ChC);
rTMR_FL_Height_Dev_CA := ABS(rFL_RideHeight_ChC - rFL_RideHeight_ChA);

rTMR_FL_Height_ChA_Discrep(IN := (rTMR_FL_Height_Dev_AB > 0.800) AND (rTMR_FL_Height_Dev_CA > 0.800), PT := T#40MS);
rTMR_FL_Height_ChB_Discrep(IN := (rTMR_FL_Height_Dev_AB > 0.800) AND (rTMR_FL_Height_Dev_BC > 0.800), PT := T#40MS);
rTMR_FL_Height_ChC_Discrep(IN := (rTMR_FL_Height_Dev_BC > 0.800) AND (rTMR_FL_Height_Dev_CA > 0.800), PT := T#40MS);

rTMR_FL_Height_ChA_Fault := NOT bFL_RideHeight_Valid_ChA OR rTMR_FL_Height_ChA_Discrep.Q;
rTMR_FL_Height_ChB_Fault := NOT bFL_RideHeight_Valid_ChB OR rTMR_FL_Height_ChB_Discrep.Q;
rTMR_FL_Height_ChC_Fault := NOT bFL_RideHeight_Valid_ChC OR rTMR_FL_Height_ChC_Discrep.Q;

IF (NOT rTMR_FL_Height_ChA_Fault) AND (NOT rTMR_FL_Height_ChB_Fault) AND (NOT rTMR_FL_Height_ChC_Fault) THEN
    rTMR_FL_Height_Degraded_1oo2 := FALSE;
    rTMR_FL_Height_Critical_Fail := FALSE;
    IF ((rFL_RideHeight_ChA >= rFL_RideHeight_ChB) AND (rFL_RideHeight_ChA <= rFL_RideHeight_ChC)) OR ((rFL_RideHeight_ChA >= rFL_RideHeight_ChC) AND (rFL_RideHeight_ChA <= rFL_RideHeight_ChB)) THEN
        rTMR_FL_Height_VotedValue := rFL_RideHeight_ChA;
    ELSIF ((rFL_RideHeight_ChB >= rFL_RideHeight_ChA) AND (rFL_RideHeight_ChB <= rFL_RideHeight_ChC)) OR ((rFL_RideHeight_ChB >= rFL_RideHeight_ChC) AND (rFL_RideHeight_ChB <= rFL_RideHeight_ChA)) THEN
        rTMR_FL_Height_VotedValue := rFL_RideHeight_ChB;
    ELSE
        rTMR_FL_Height_VotedValue := rFL_RideHeight_ChC;
    END_IF;
ELSIF rTMR_FL_Height_ChA_Fault AND (NOT rTMR_FL_Height_ChB_Fault) AND (NOT rTMR_FL_Height_ChC_Fault) THEN
    rTMR_FL_Height_Degraded_1oo2 := TRUE;
    rTMR_FL_Height_Critical_Fail := FALSE;
    rTMR_FL_Height_VotedValue := (rFL_RideHeight_ChB + rFL_RideHeight_ChC) * 0.5;
ELSIF rTMR_FL_Height_ChB_Fault AND (NOT rTMR_FL_Height_ChA_Fault) AND (NOT rTMR_FL_Height_ChC_Fault) THEN
    rTMR_FL_Height_Degraded_1oo2 := TRUE;
    rTMR_FL_Height_Critical_Fail := FALSE;
    rTMR_FL_Height_VotedValue := (rFL_RideHeight_ChA + rFL_RideHeight_ChC) * 0.5;
ELSIF rTMR_FL_Height_ChC_Fault AND (NOT rTMR_FL_Height_ChA_Fault) AND (NOT rTMR_FL_Height_ChB_Fault) THEN
    rTMR_FL_Height_Degraded_1oo2 := TRUE;
    rTMR_FL_Height_Critical_Fail := FALSE;
    rTMR_FL_Height_VotedValue := (rFL_RideHeight_ChA + rFL_RideHeight_ChB) * 0.5;
ELSE
    rTMR_FL_Height_Degraded_1oo2 := FALSE;
    rTMR_FL_Height_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 3.FR_Height: FRONT RIGHT RIDE HEIGHT [mm] *)
(* Permissible Pairwise Displacement Discrepancy: 0.800 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_FR_Height_Dev_AB := ABS(rFR_RideHeight_ChA - rFR_RideHeight_ChB);
rTMR_FR_Height_Dev_BC := ABS(rFR_RideHeight_ChB - rFR_RideHeight_ChC);
rTMR_FR_Height_Dev_CA := ABS(rFR_RideHeight_ChC - rFR_RideHeight_ChA);

rTMR_FR_Height_ChA_Discrep(IN := (rTMR_FR_Height_Dev_AB > 0.800) AND (rTMR_FR_Height_Dev_CA > 0.800), PT := T#40MS);
rTMR_FR_Height_ChB_Discrep(IN := (rTMR_FR_Height_Dev_AB > 0.800) AND (rTMR_FR_Height_Dev_BC > 0.800), PT := T#40MS);
rTMR_FR_Height_ChC_Discrep(IN := (rTMR_FR_Height_Dev_BC > 0.800) AND (rTMR_FR_Height_Dev_CA > 0.800), PT := T#40MS);

rTMR_FR_Height_ChA_Fault := NOT bFR_RideHeight_Valid_ChA OR rTMR_FR_Height_ChA_Discrep.Q;
rTMR_FR_Height_ChB_Fault := NOT bFR_RideHeight_Valid_ChB OR rTMR_FR_Height_ChB_Discrep.Q;
rTMR_FR_Height_ChC_Fault := NOT bFR_RideHeight_Valid_ChC OR rTMR_FR_Height_ChC_Discrep.Q;

IF (NOT rTMR_FR_Height_ChA_Fault) AND (NOT rTMR_FR_Height_ChB_Fault) AND (NOT rTMR_FR_Height_ChC_Fault) THEN
    rTMR_FR_Height_Degraded_1oo2 := FALSE;
    rTMR_FR_Height_Critical_Fail := FALSE;
    IF ((rFR_RideHeight_ChA >= rFR_RideHeight_ChB) AND (rFR_RideHeight_ChA <= rFR_RideHeight_ChC)) OR ((rFR_RideHeight_ChA >= rFR_RideHeight_ChC) AND (rFR_RideHeight_ChA <= rFR_RideHeight_ChB)) THEN
        rTMR_FR_Height_VotedValue := rFR_RideHeight_ChA;
    ELSIF ((rFR_RideHeight_ChB >= rFR_RideHeight_ChA) AND (rFR_RideHeight_ChB <= rFR_RideHeight_ChC)) OR ((rFR_RideHeight_ChB >= rFR_RideHeight_ChC) AND (rFR_RideHeight_ChB <= rFR_RideHeight_ChA)) THEN
        rTMR_FR_Height_VotedValue := rFR_RideHeight_ChB;
    ELSE
        rTMR_FR_Height_VotedValue := rFR_RideHeight_ChC;
    END_IF;
ELSIF rTMR_FR_Height_ChA_Fault AND (NOT rTMR_FR_Height_ChB_Fault) AND (NOT rTMR_FR_Height_ChC_Fault) THEN
    rTMR_FR_Height_Degraded_1oo2 := TRUE;
    rTMR_FR_Height_Critical_Fail := FALSE;
    rTMR_FR_Height_VotedValue := (rFR_RideHeight_ChB + rFR_RideHeight_ChC) * 0.5;
ELSIF rTMR_FR_Height_ChB_Fault AND (NOT rTMR_FR_Height_ChA_Fault) AND (NOT rTMR_FR_Height_ChC_Fault) THEN
    rTMR_FR_Height_Degraded_1oo2 := TRUE;
    rTMR_FR_Height_Critical_Fail := FALSE;
    rTMR_FR_Height_VotedValue := (rFR_RideHeight_ChA + rFR_RideHeight_ChC) * 0.5;
ELSIF rTMR_FR_Height_ChC_Fault AND (NOT rTMR_FR_Height_ChA_Fault) AND (NOT rTMR_FR_Height_ChB_Fault) THEN
    rTMR_FR_Height_Degraded_1oo2 := TRUE;
    rTMR_FR_Height_Critical_Fail := FALSE;
    rTMR_FR_Height_VotedValue := (rFR_RideHeight_ChA + rFR_RideHeight_ChB) * 0.5;
ELSE
    rTMR_FR_Height_Degraded_1oo2 := FALSE;
    rTMR_FR_Height_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 3.RL_Height: REAR LEFT RIDE HEIGHT [mm] *)
(* Permissible Pairwise Displacement Discrepancy: 0.800 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RL_Height_Dev_AB := ABS(rRL_RideHeight_ChA - rRL_RideHeight_ChB);
rTMR_RL_Height_Dev_BC := ABS(rRL_RideHeight_ChB - rRL_RideHeight_ChC);
rTMR_RL_Height_Dev_CA := ABS(rRL_RideHeight_ChC - rRL_RideHeight_ChA);

rTMR_RL_Height_ChA_Discrep(IN := (rTMR_RL_Height_Dev_AB > 0.800) AND (rTMR_RL_Height_Dev_CA > 0.800), PT := T#40MS);
rTMR_RL_Height_ChB_Discrep(IN := (rTMR_RL_Height_Dev_AB > 0.800) AND (rTMR_RL_Height_Dev_BC > 0.800), PT := T#40MS);
rTMR_RL_Height_ChC_Discrep(IN := (rTMR_RL_Height_Dev_BC > 0.800) AND (rTMR_RL_Height_Dev_CA > 0.800), PT := T#40MS);

rTMR_RL_Height_ChA_Fault := NOT bRL_RideHeight_Valid_ChA OR rTMR_RL_Height_ChA_Discrep.Q;
rTMR_RL_Height_ChB_Fault := NOT bRL_RideHeight_Valid_ChB OR rTMR_RL_Height_ChB_Discrep.Q;
rTMR_RL_Height_ChC_Fault := NOT bRL_RideHeight_Valid_ChC OR rTMR_RL_Height_ChC_Discrep.Q;

IF (NOT rTMR_RL_Height_ChA_Fault) AND (NOT rTMR_RL_Height_ChB_Fault) AND (NOT rTMR_RL_Height_ChC_Fault) THEN
    rTMR_RL_Height_Degraded_1oo2 := FALSE;
    rTMR_RL_Height_Critical_Fail := FALSE;
    IF ((rRL_RideHeight_ChA >= rRL_RideHeight_ChB) AND (rRL_RideHeight_ChA <= rRL_RideHeight_ChC)) OR ((rRL_RideHeight_ChA >= rRL_RideHeight_ChC) AND (rRL_RideHeight_ChA <= rRL_RideHeight_ChB)) THEN
        rTMR_RL_Height_VotedValue := rRL_RideHeight_ChA;
    ELSIF ((rRL_RideHeight_ChB >= rRL_RideHeight_ChA) AND (rRL_RideHeight_ChB <= rRL_RideHeight_ChC)) OR ((rRL_RideHeight_ChB >= rRL_RideHeight_ChC) AND (rRL_RideHeight_ChB <= rRL_RideHeight_ChA)) THEN
        rTMR_RL_Height_VotedValue := rRL_RideHeight_ChB;
    ELSE
        rTMR_RL_Height_VotedValue := rRL_RideHeight_ChC;
    END_IF;
ELSIF rTMR_RL_Height_ChA_Fault AND (NOT rTMR_RL_Height_ChB_Fault) AND (NOT rTMR_RL_Height_ChC_Fault) THEN
    rTMR_RL_Height_Degraded_1oo2 := TRUE;
    rTMR_RL_Height_Critical_Fail := FALSE;
    rTMR_RL_Height_VotedValue := (rRL_RideHeight_ChB + rRL_RideHeight_ChC) * 0.5;
ELSIF rTMR_RL_Height_ChB_Fault AND (NOT rTMR_RL_Height_ChA_Fault) AND (NOT rTMR_RL_Height_ChC_Fault) THEN
    rTMR_RL_Height_Degraded_1oo2 := TRUE;
    rTMR_RL_Height_Critical_Fail := FALSE;
    rTMR_RL_Height_VotedValue := (rRL_RideHeight_ChA + rRL_RideHeight_ChC) * 0.5;
ELSIF rTMR_RL_Height_ChC_Fault AND (NOT rTMR_RL_Height_ChA_Fault) AND (NOT rTMR_RL_Height_ChB_Fault) THEN
    rTMR_RL_Height_Degraded_1oo2 := TRUE;
    rTMR_RL_Height_Critical_Fail := FALSE;
    rTMR_RL_Height_VotedValue := (rRL_RideHeight_ChA + rRL_RideHeight_ChB) * 0.5;
ELSE
    rTMR_RL_Height_Degraded_1oo2 := FALSE;
    rTMR_RL_Height_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 3.RR_Height: REAR RIGHT RIDE HEIGHT [mm] *)
(* Permissible Pairwise Displacement Discrepancy: 0.800 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_RR_Height_Dev_AB := ABS(rRR_RideHeight_ChA - rRR_RideHeight_ChB);
rTMR_RR_Height_Dev_BC := ABS(rRR_RideHeight_ChB - rRR_RideHeight_ChC);
rTMR_RR_Height_Dev_CA := ABS(rRR_RideHeight_ChC - rRR_RideHeight_ChA);

rTMR_RR_Height_ChA_Discrep(IN := (rTMR_RR_Height_Dev_AB > 0.800) AND (rTMR_RR_Height_Dev_CA > 0.800), PT := T#40MS);
rTMR_RR_Height_ChB_Discrep(IN := (rTMR_RR_Height_Dev_AB > 0.800) AND (rTMR_RR_Height_Dev_BC > 0.800), PT := T#40MS);
rTMR_RR_Height_ChC_Discrep(IN := (rTMR_RR_Height_Dev_BC > 0.800) AND (rTMR_RR_Height_Dev_CA > 0.800), PT := T#40MS);

rTMR_RR_Height_ChA_Fault := NOT bRR_RideHeight_Valid_ChA OR rTMR_RR_Height_ChA_Discrep.Q;
rTMR_RR_Height_ChB_Fault := NOT bRR_RideHeight_Valid_ChB OR rTMR_RR_Height_ChB_Discrep.Q;
rTMR_RR_Height_ChC_Fault := NOT bRR_RideHeight_Valid_ChC OR rTMR_RR_Height_ChC_Discrep.Q;

IF (NOT rTMR_RR_Height_ChA_Fault) AND (NOT rTMR_RR_Height_ChB_Fault) AND (NOT rTMR_RR_Height_ChC_Fault) THEN
    rTMR_RR_Height_Degraded_1oo2 := FALSE;
    rTMR_RR_Height_Critical_Fail := FALSE;
    IF ((rRR_RideHeight_ChA >= rRR_RideHeight_ChB) AND (rRR_RideHeight_ChA <= rRR_RideHeight_ChC)) OR ((rRR_RideHeight_ChA >= rRR_RideHeight_ChC) AND (rRR_RideHeight_ChA <= rRR_RideHeight_ChB)) THEN
        rTMR_RR_Height_VotedValue := rRR_RideHeight_ChA;
    ELSIF ((rRR_RideHeight_ChB >= rRR_RideHeight_ChA) AND (rRR_RideHeight_ChB <= rRR_RideHeight_ChC)) OR ((rRR_RideHeight_ChB >= rRR_RideHeight_ChC) AND (rRR_RideHeight_ChB <= rRR_RideHeight_ChA)) THEN
        rTMR_RR_Height_VotedValue := rRR_RideHeight_ChB;
    ELSE
        rTMR_RR_Height_VotedValue := rRR_RideHeight_ChC;
    END_IF;
ELSIF rTMR_RR_Height_ChA_Fault AND (NOT rTMR_RR_Height_ChB_Fault) AND (NOT rTMR_RR_Height_ChC_Fault) THEN
    rTMR_RR_Height_Degraded_1oo2 := TRUE;
    rTMR_RR_Height_Critical_Fail := FALSE;
    rTMR_RR_Height_VotedValue := (rRR_RideHeight_ChB + rRR_RideHeight_ChC) * 0.5;
ELSIF rTMR_RR_Height_ChB_Fault AND (NOT rTMR_RR_Height_ChA_Fault) AND (NOT rTMR_RR_Height_ChC_Fault) THEN
    rTMR_RR_Height_Degraded_1oo2 := TRUE;
    rTMR_RR_Height_Critical_Fail := FALSE;
    rTMR_RR_Height_VotedValue := (rRR_RideHeight_ChA + rRR_RideHeight_ChC) * 0.5;
ELSIF rTMR_RR_Height_ChC_Fault AND (NOT rTMR_RR_Height_ChA_Fault) AND (NOT rTMR_RR_Height_ChB_Fault) THEN
    rTMR_RR_Height_Degraded_1oo2 := TRUE;
    rTMR_RR_Height_Critical_Fail := FALSE;
    rTMR_RR_Height_VotedValue := (rRR_RideHeight_ChA + rRR_RideHeight_ChB) * 0.5;
ELSE
    rTMR_RR_Height_Degraded_1oo2 := FALSE;
    rTMR_RR_Height_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 4.Gantry_X: GANTRY LONGITUDINAL X-DISTANCE [mm] *)
(* Permissible Pairwise Laser Metrology Discrepancy: 1.500 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Gantry_X_Dev_AB := ABS(rGantry_X_Distance_ChA - rGantry_X_Distance_ChB);
rTMR_Gantry_X_Dev_BC := ABS(rGantry_X_Distance_ChB - rGantry_X_Distance_ChC);
rTMR_Gantry_X_Dev_CA := ABS(rGantry_X_Distance_ChC - rGantry_X_Distance_ChA);

rTMR_Gantry_X_ChA_Discrep(IN := (rTMR_Gantry_X_Dev_AB > 1.500) AND (rTMR_Gantry_X_Dev_CA > 1.500), PT := T#40MS);
rTMR_Gantry_X_ChB_Discrep(IN := (rTMR_Gantry_X_Dev_AB > 1.500) AND (rTMR_Gantry_X_Dev_BC > 1.500), PT := T#40MS);
rTMR_Gantry_X_ChC_Discrep(IN := (rTMR_Gantry_X_Dev_BC > 1.500) AND (rTMR_Gantry_X_Dev_CA > 1.500), PT := T#40MS);

rTMR_Gantry_X_ChA_Fault := NOT bGantry_X_Valid_ChA OR rTMR_Gantry_X_ChA_Discrep.Q;
rTMR_Gantry_X_ChB_Fault := NOT bGantry_X_Valid_ChB OR rTMR_Gantry_X_ChB_Discrep.Q;
rTMR_Gantry_X_ChC_Fault := NOT bGantry_X_Valid_ChC OR rTMR_Gantry_X_ChC_Discrep.Q;

IF (NOT rTMR_Gantry_X_ChA_Fault) AND (NOT rTMR_Gantry_X_ChB_Fault) AND (NOT rTMR_Gantry_X_ChC_Fault) THEN
    rTMR_Gantry_X_Degraded_1oo2 := FALSE;
    rTMR_Gantry_X_Critical_Fail := FALSE;
    IF ((rGantry_X_Distance_ChA >= rGantry_X_Distance_ChB) AND (rGantry_X_Distance_ChA <= rGantry_X_Distance_ChC)) OR ((rGantry_X_Distance_ChA >= rGantry_X_Distance_ChC) AND (rGantry_X_Distance_ChA <= rGantry_X_Distance_ChB)) THEN
        rTMR_Gantry_X_VotedValue := rGantry_X_Distance_ChA;
    ELSIF ((rGantry_X_Distance_ChB >= rGantry_X_Distance_ChA) AND (rGantry_X_Distance_ChB <= rGantry_X_Distance_ChC)) OR ((rGantry_X_Distance_ChB >= rGantry_X_Distance_ChC) AND (rGantry_X_Distance_ChB <= rGantry_X_Distance_ChA)) THEN
        rTMR_Gantry_X_VotedValue := rGantry_X_Distance_ChB;
    ELSE
        rTMR_Gantry_X_VotedValue := rGantry_X_Distance_ChC;
    END_IF;
ELSIF rTMR_Gantry_X_ChA_Fault AND (NOT rTMR_Gantry_X_ChB_Fault) AND (NOT rTMR_Gantry_X_ChC_Fault) THEN
    rTMR_Gantry_X_Degraded_1oo2 := TRUE;
    rTMR_Gantry_X_Critical_Fail := FALSE;
    rTMR_Gantry_X_VotedValue := (rGantry_X_Distance_ChB + rGantry_X_Distance_ChC) * 0.5;
ELSIF rTMR_Gantry_X_ChB_Fault AND (NOT rTMR_Gantry_X_ChA_Fault) AND (NOT rTMR_Gantry_X_ChC_Fault) THEN
    rTMR_Gantry_X_Degraded_1oo2 := TRUE;
    rTMR_Gantry_X_Critical_Fail := FALSE;
    rTMR_Gantry_X_VotedValue := (rGantry_X_Distance_ChA + rGantry_X_Distance_ChC) * 0.5;
ELSIF rTMR_Gantry_X_ChC_Fault AND (NOT rTMR_Gantry_X_ChA_Fault) AND (NOT rTMR_Gantry_X_ChB_Fault) THEN
    rTMR_Gantry_X_Degraded_1oo2 := TRUE;
    rTMR_Gantry_X_Critical_Fail := FALSE;
    rTMR_Gantry_X_VotedValue := (rGantry_X_Distance_ChA + rGantry_X_Distance_ChB) * 0.5;
ELSE
    rTMR_Gantry_X_Degraded_1oo2 := FALSE;
    rTMR_Gantry_X_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 4.Gantry_Y: GANTRY LATERAL Y-DISPLACEMENT [mm] *)
(* Permissible Pairwise Laser Metrology Discrepancy: 0.800 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Gantry_Y_Dev_AB := ABS(rGantry_Y_Lateral_ChA - rGantry_Y_Lateral_ChB);
rTMR_Gantry_Y_Dev_BC := ABS(rGantry_Y_Lateral_ChB - rGantry_Y_Lateral_ChC);
rTMR_Gantry_Y_Dev_CA := ABS(rGantry_Y_Lateral_ChC - rGantry_Y_Lateral_ChA);

rTMR_Gantry_Y_ChA_Discrep(IN := (rTMR_Gantry_Y_Dev_AB > 0.800) AND (rTMR_Gantry_Y_Dev_CA > 0.800), PT := T#40MS);
rTMR_Gantry_Y_ChB_Discrep(IN := (rTMR_Gantry_Y_Dev_AB > 0.800) AND (rTMR_Gantry_Y_Dev_BC > 0.800), PT := T#40MS);
rTMR_Gantry_Y_ChC_Discrep(IN := (rTMR_Gantry_Y_Dev_BC > 0.800) AND (rTMR_Gantry_Y_Dev_CA > 0.800), PT := T#40MS);

rTMR_Gantry_Y_ChA_Fault := NOT bGantry_Y_Valid_ChA OR rTMR_Gantry_Y_ChA_Discrep.Q;
rTMR_Gantry_Y_ChB_Fault := NOT bGantry_Y_Valid_ChB OR rTMR_Gantry_Y_ChB_Discrep.Q;
rTMR_Gantry_Y_ChC_Fault := NOT bGantry_Y_Valid_ChC OR rTMR_Gantry_Y_ChC_Discrep.Q;

IF (NOT rTMR_Gantry_Y_ChA_Fault) AND (NOT rTMR_Gantry_Y_ChB_Fault) AND (NOT rTMR_Gantry_Y_ChC_Fault) THEN
    rTMR_Gantry_Y_Degraded_1oo2 := FALSE;
    rTMR_Gantry_Y_Critical_Fail := FALSE;
    IF ((rGantry_Y_Lateral_ChA >= rGantry_Y_Lateral_ChB) AND (rGantry_Y_Lateral_ChA <= rGantry_Y_Lateral_ChC)) OR ((rGantry_Y_Lateral_ChA >= rGantry_Y_Lateral_ChC) AND (rGantry_Y_Lateral_ChA <= rGantry_Y_Lateral_ChB)) THEN
        rTMR_Gantry_Y_VotedValue := rGantry_Y_Lateral_ChA;
    ELSIF ((rGantry_Y_Lateral_ChB >= rGantry_Y_Lateral_ChA) AND (rGantry_Y_Lateral_ChB <= rGantry_Y_Lateral_ChC)) OR ((rGantry_Y_Lateral_ChB >= rGantry_Y_Lateral_ChC) AND (rGantry_Y_Lateral_ChB <= rGantry_Y_Lateral_ChA)) THEN
        rTMR_Gantry_Y_VotedValue := rGantry_Y_Lateral_ChB;
    ELSE
        rTMR_Gantry_Y_VotedValue := rGantry_Y_Lateral_ChC;
    END_IF;
ELSIF rTMR_Gantry_Y_ChA_Fault AND (NOT rTMR_Gantry_Y_ChB_Fault) AND (NOT rTMR_Gantry_Y_ChC_Fault) THEN
    rTMR_Gantry_Y_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Y_Critical_Fail := FALSE;
    rTMR_Gantry_Y_VotedValue := (rGantry_Y_Lateral_ChB + rGantry_Y_Lateral_ChC) * 0.5;
ELSIF rTMR_Gantry_Y_ChB_Fault AND (NOT rTMR_Gantry_Y_ChA_Fault) AND (NOT rTMR_Gantry_Y_ChC_Fault) THEN
    rTMR_Gantry_Y_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Y_Critical_Fail := FALSE;
    rTMR_Gantry_Y_VotedValue := (rGantry_Y_Lateral_ChA + rGantry_Y_Lateral_ChC) * 0.5;
ELSIF rTMR_Gantry_Y_ChC_Fault AND (NOT rTMR_Gantry_Y_ChA_Fault) AND (NOT rTMR_Gantry_Y_ChB_Fault) THEN
    rTMR_Gantry_Y_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Y_Critical_Fail := FALSE;
    rTMR_Gantry_Y_VotedValue := (rGantry_Y_Lateral_ChA + rGantry_Y_Lateral_ChB) * 0.5;
ELSE
    rTMR_Gantry_Y_Degraded_1oo2 := FALSE;
    rTMR_Gantry_Y_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 4.Gantry_Z: GANTRY VERTICAL Z-ELEVATION [mm] *)
(* Permissible Pairwise Laser Metrology Discrepancy: 0.800 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Gantry_Z_Dev_AB := ABS(rGantry_Z_Elevation_ChA - rGantry_Z_Elevation_ChB);
rTMR_Gantry_Z_Dev_BC := ABS(rGantry_Z_Elevation_ChB - rGantry_Z_Elevation_ChC);
rTMR_Gantry_Z_Dev_CA := ABS(rGantry_Z_Elevation_ChC - rGantry_Z_Elevation_ChA);

rTMR_Gantry_Z_ChA_Discrep(IN := (rTMR_Gantry_Z_Dev_AB > 0.800) AND (rTMR_Gantry_Z_Dev_CA > 0.800), PT := T#40MS);
rTMR_Gantry_Z_ChB_Discrep(IN := (rTMR_Gantry_Z_Dev_AB > 0.800) AND (rTMR_Gantry_Z_Dev_BC > 0.800), PT := T#40MS);
rTMR_Gantry_Z_ChC_Discrep(IN := (rTMR_Gantry_Z_Dev_BC > 0.800) AND (rTMR_Gantry_Z_Dev_CA > 0.800), PT := T#40MS);

rTMR_Gantry_Z_ChA_Fault := NOT bGantry_Z_Valid_ChA OR rTMR_Gantry_Z_ChA_Discrep.Q;
rTMR_Gantry_Z_ChB_Fault := NOT bGantry_Z_Valid_ChB OR rTMR_Gantry_Z_ChB_Discrep.Q;
rTMR_Gantry_Z_ChC_Fault := NOT bGantry_Z_Valid_ChC OR rTMR_Gantry_Z_ChC_Discrep.Q;

IF (NOT rTMR_Gantry_Z_ChA_Fault) AND (NOT rTMR_Gantry_Z_ChB_Fault) AND (NOT rTMR_Gantry_Z_ChC_Fault) THEN
    rTMR_Gantry_Z_Degraded_1oo2 := FALSE;
    rTMR_Gantry_Z_Critical_Fail := FALSE;
    IF ((rGantry_Z_Elevation_ChA >= rGantry_Z_Elevation_ChB) AND (rGantry_Z_Elevation_ChA <= rGantry_Z_Elevation_ChC)) OR ((rGantry_Z_Elevation_ChA >= rGantry_Z_Elevation_ChC) AND (rGantry_Z_Elevation_ChA <= rGantry_Z_Elevation_ChB)) THEN
        rTMR_Gantry_Z_VotedValue := rGantry_Z_Elevation_ChA;
    ELSIF ((rGantry_Z_Elevation_ChB >= rGantry_Z_Elevation_ChA) AND (rGantry_Z_Elevation_ChB <= rGantry_Z_Elevation_ChC)) OR ((rGantry_Z_Elevation_ChB >= rGantry_Z_Elevation_ChC) AND (rGantry_Z_Elevation_ChB <= rGantry_Z_Elevation_ChA)) THEN
        rTMR_Gantry_Z_VotedValue := rGantry_Z_Elevation_ChB;
    ELSE
        rTMR_Gantry_Z_VotedValue := rGantry_Z_Elevation_ChC;
    END_IF;
ELSIF rTMR_Gantry_Z_ChA_Fault AND (NOT rTMR_Gantry_Z_ChB_Fault) AND (NOT rTMR_Gantry_Z_ChC_Fault) THEN
    rTMR_Gantry_Z_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Z_Critical_Fail := FALSE;
    rTMR_Gantry_Z_VotedValue := (rGantry_Z_Elevation_ChB + rGantry_Z_Elevation_ChC) * 0.5;
ELSIF rTMR_Gantry_Z_ChB_Fault AND (NOT rTMR_Gantry_Z_ChA_Fault) AND (NOT rTMR_Gantry_Z_ChC_Fault) THEN
    rTMR_Gantry_Z_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Z_Critical_Fail := FALSE;
    rTMR_Gantry_Z_VotedValue := (rGantry_Z_Elevation_ChA + rGantry_Z_Elevation_ChC) * 0.5;
ELSIF rTMR_Gantry_Z_ChC_Fault AND (NOT rTMR_Gantry_Z_ChA_Fault) AND (NOT rTMR_Gantry_Z_ChB_Fault) THEN
    rTMR_Gantry_Z_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Z_Critical_Fail := FALSE;
    rTMR_Gantry_Z_VotedValue := (rGantry_Z_Elevation_ChA + rGantry_Z_Elevation_ChB) * 0.5;
ELSE
    rTMR_Gantry_Z_Degraded_1oo2 := FALSE;
    rTMR_Gantry_Z_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 4.Gantry_Yaw: GANTRY ROTARY YAW ALIGNMENT [deg] *)
(* Permissible Pairwise Laser Metrology Discrepancy: 0.010 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Gantry_Yaw_Dev_AB := ABS(rGantry_Yaw_Angle_ChA - rGantry_Yaw_Angle_ChB);
rTMR_Gantry_Yaw_Dev_BC := ABS(rGantry_Yaw_Angle_ChB - rGantry_Yaw_Angle_ChC);
rTMR_Gantry_Yaw_Dev_CA := ABS(rGantry_Yaw_Angle_ChC - rGantry_Yaw_Angle_ChA);

rTMR_Gantry_Yaw_ChA_Discrep(IN := (rTMR_Gantry_Yaw_Dev_AB > 0.010) AND (rTMR_Gantry_Yaw_Dev_CA > 0.010), PT := T#40MS);
rTMR_Gantry_Yaw_ChB_Discrep(IN := (rTMR_Gantry_Yaw_Dev_AB > 0.010) AND (rTMR_Gantry_Yaw_Dev_BC > 0.010), PT := T#40MS);
rTMR_Gantry_Yaw_ChC_Discrep(IN := (rTMR_Gantry_Yaw_Dev_BC > 0.010) AND (rTMR_Gantry_Yaw_Dev_CA > 0.010), PT := T#40MS);

rTMR_Gantry_Yaw_ChA_Fault := NOT bGantry_Yaw_Valid_ChA OR rTMR_Gantry_Yaw_ChA_Discrep.Q;
rTMR_Gantry_Yaw_ChB_Fault := NOT bGantry_Yaw_Valid_ChB OR rTMR_Gantry_Yaw_ChB_Discrep.Q;
rTMR_Gantry_Yaw_ChC_Fault := NOT bGantry_Yaw_Valid_ChC OR rTMR_Gantry_Yaw_ChC_Discrep.Q;

IF (NOT rTMR_Gantry_Yaw_ChA_Fault) AND (NOT rTMR_Gantry_Yaw_ChB_Fault) AND (NOT rTMR_Gantry_Yaw_ChC_Fault) THEN
    rTMR_Gantry_Yaw_Degraded_1oo2 := FALSE;
    rTMR_Gantry_Yaw_Critical_Fail := FALSE;
    IF ((rGantry_Yaw_Angle_ChA >= rGantry_Yaw_Angle_ChB) AND (rGantry_Yaw_Angle_ChA <= rGantry_Yaw_Angle_ChC)) OR ((rGantry_Yaw_Angle_ChA >= rGantry_Yaw_Angle_ChC) AND (rGantry_Yaw_Angle_ChA <= rGantry_Yaw_Angle_ChB)) THEN
        rTMR_Gantry_Yaw_VotedValue := rGantry_Yaw_Angle_ChA;
    ELSIF ((rGantry_Yaw_Angle_ChB >= rGantry_Yaw_Angle_ChA) AND (rGantry_Yaw_Angle_ChB <= rGantry_Yaw_Angle_ChC)) OR ((rGantry_Yaw_Angle_ChB >= rGantry_Yaw_Angle_ChC) AND (rGantry_Yaw_Angle_ChB <= rGantry_Yaw_Angle_ChA)) THEN
        rTMR_Gantry_Yaw_VotedValue := rGantry_Yaw_Angle_ChB;
    ELSE
        rTMR_Gantry_Yaw_VotedValue := rGantry_Yaw_Angle_ChC;
    END_IF;
ELSIF rTMR_Gantry_Yaw_ChA_Fault AND (NOT rTMR_Gantry_Yaw_ChB_Fault) AND (NOT rTMR_Gantry_Yaw_ChC_Fault) THEN
    rTMR_Gantry_Yaw_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Yaw_Critical_Fail := FALSE;
    rTMR_Gantry_Yaw_VotedValue := (rGantry_Yaw_Angle_ChB + rGantry_Yaw_Angle_ChC) * 0.5;
ELSIF rTMR_Gantry_Yaw_ChB_Fault AND (NOT rTMR_Gantry_Yaw_ChA_Fault) AND (NOT rTMR_Gantry_Yaw_ChC_Fault) THEN
    rTMR_Gantry_Yaw_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Yaw_Critical_Fail := FALSE;
    rTMR_Gantry_Yaw_VotedValue := (rGantry_Yaw_Angle_ChA + rGantry_Yaw_Angle_ChC) * 0.5;
ELSIF rTMR_Gantry_Yaw_ChC_Fault AND (NOT rTMR_Gantry_Yaw_ChA_Fault) AND (NOT rTMR_Gantry_Yaw_ChB_Fault) THEN
    rTMR_Gantry_Yaw_Degraded_1oo2 := TRUE;
    rTMR_Gantry_Yaw_Critical_Fail := FALSE;
    rTMR_Gantry_Yaw_VotedValue := (rGantry_Yaw_Angle_ChA + rGantry_Yaw_Angle_ChB) * 0.5;
ELSE
    rTMR_Gantry_Yaw_Degraded_1oo2 := FALSE;
    rTMR_Gantry_Yaw_Critical_Fail := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 5: STEERING WHEEL CENTER ANGLE METROLOGY TRIAD [deg] *)
(* Channel A: Steering Robot High-Resolution Resolver *)
(* Channel B: Steering Column Optical Triangulation Laser *)
(* Channel C: Vehicle In-Cabin EPS Steering Angle Sensor over CAN-FD *)
(* Permissible Pairwise Angular Discrepancy: 0.080 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Steer_Dev_AB := ABS(rSteerAngle_RobotResolver - rSteerAngle_ColumnLaser);
rTMR_Steer_Dev_BC := ABS(rSteerAngle_ColumnLaser - rSteerAngle_EPS_CAN_In);
rTMR_Steer_Dev_CA := ABS(rSteerAngle_EPS_CAN_In - rSteerAngle_RobotResolver);

tonTMR_Steer_ChA_Discrep(IN := (rTMR_Steer_Dev_AB > 0.080) AND (rTMR_Steer_Dev_CA > 0.080), PT := T#40MS);
tonTMR_Steer_ChB_Discrep(IN := (rTMR_Steer_Dev_AB > 0.080) AND (rTMR_Steer_Dev_BC > 0.080), PT := T#40MS);
tonTMR_Steer_ChC_Discrep(IN := (rTMR_Steer_Dev_BC > 0.080) AND (rTMR_Steer_Dev_CA > 0.080), PT := T#40MS);

bTMR_Steer_ChA_Fault := NOT bSteerAngle_Robot_Valid OR tonTMR_Steer_ChA_Discrep.Q;
bTMR_Steer_ChB_Fault := NOT bSteerAngle_Laser_Valid OR tonTMR_Steer_ChB_Discrep.Q;
bTMR_Steer_ChC_Fault := NOT bSteerAngle_CAN_Valid OR tonTMR_Steer_ChC_Discrep.Q;

IF (NOT bTMR_Steer_ChA_Fault) AND (NOT bTMR_Steer_ChB_Fault) AND (NOT bTMR_Steer_ChC_Fault) THEN
    bTMR_Steer_Degraded_1oo2 := FALSE;
    bTMR_Steer_Critical_Fail := FALSE;
    IF ((rSteerAngle_RobotResolver >= rSteerAngle_ColumnLaser) AND (rSteerAngle_RobotResolver <= rSteerAngle_EPS_CAN_In)) OR ((rSteerAngle_RobotResolver >= rSteerAngle_EPS_CAN_In) AND (rSteerAngle_RobotResolver <= rSteerAngle_ColumnLaser)) THEN
        rTMR_Steer_VotedValue := rSteerAngle_RobotResolver;
    ELSIF ((rSteerAngle_ColumnLaser >= rSteerAngle_RobotResolver) AND (rSteerAngle_ColumnLaser <= rSteerAngle_EPS_CAN_In)) OR ((rSteerAngle_ColumnLaser >= rSteerAngle_EPS_CAN_In) AND (rSteerAngle_ColumnLaser <= rSteerAngle_RobotResolver)) THEN
        rTMR_Steer_VotedValue := rSteerAngle_ColumnLaser;
    ELSE
        rTMR_Steer_VotedValue := rSteerAngle_EPS_CAN_In;
    END_IF;
ELSIF bTMR_Steer_ChA_Fault AND (NOT bTMR_Steer_ChB_Fault) AND (NOT bTMR_Steer_ChC_Fault) THEN
    bTMR_Steer_Degraded_1oo2 := TRUE;
    bTMR_Steer_Critical_Fail := FALSE;
    rTMR_Steer_VotedValue := (rSteerAngle_ColumnLaser + rSteerAngle_EPS_CAN_In) * 0.5;
ELSIF bTMR_Steer_ChB_Fault AND (NOT bTMR_Steer_ChA_Fault) AND (NOT bTMR_Steer_ChC_Fault) THEN
    bTMR_Steer_Degraded_1oo2 := TRUE;
    bTMR_Steer_Critical_Fail := FALSE;
    rTMR_Steer_VotedValue := (rSteerAngle_RobotResolver + rSteerAngle_EPS_CAN_In) * 0.5;
ELSIF bTMR_Steer_ChC_Fault AND (NOT bTMR_Steer_ChA_Fault) AND (NOT bTMR_Steer_ChB_Fault) THEN
    bTMR_Steer_Degraded_1oo2 := TRUE;
    bTMR_Steer_Critical_Fail := FALSE;
    rTMR_Steer_VotedValue := (rSteerAngle_RobotResolver + rSteerAngle_ColumnLaser) * 0.5;
ELSE
    bTMR_Steer_Degraded_1oo2 := FALSE;
    bTMR_Steer_Critical_Fail := TRUE;
END_IF;

(* Aggregate Sensor Health Indicator & Degraded Mode Output Flag *)
bDegradedSensorModeActive := bTMR_FL_Force_Degraded_1oo2 OR bTMR_FR_Force_Degraded_1oo2 OR
                             bTMR_RL_Force_Degraded_1oo2 OR bTMR_RR_Force_Degraded_1oo2 OR
                             bTMR_FL_Toe_Degraded_1oo2 OR bTMR_FR_Toe_Degraded_1oo2 OR
                             bTMR_RL_Toe_Degraded_1oo2 OR bTMR_RR_Toe_Degraded_1oo2 OR
                             bTMR_FL_Camber_Degraded_1oo2 OR bTMR_FR_Camber_Degraded_1oo2 OR
                             bTMR_RL_Camber_Degraded_1oo2 OR bTMR_RR_Camber_Degraded_1oo2 OR
                             bTMR_FL_Height_Degraded_1oo2 OR bTMR_FR_Height_Degraded_1oo2 OR
                             bTMR_RL_Height_Degraded_1oo2 OR bTMR_RR_Height_Degraded_1oo2 OR
                             bTMR_Gantry_X_Degraded_1oo2 OR bTMR_Gantry_Y_Degraded_1oo2 OR
                             bTMR_Gantry_Z_Degraded_1oo2 OR bTMR_Gantry_Yaw_Degraded_1oo2 OR
                             bTMR_Steer_Degraded_1oo2;


(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & SPATIAL KINEMATICS                                *)
(* ==================================================================================================================== *)
(* Real-time first-principles cyber-physical model executing at deterministic 5.0 [ms] PLC cycle period.                 *)
(* Dynamic State Vector x:                                                                                              *)
(*   x[1] = rStateX_Est_1: Front Left Wheel dynamic scrub slip angle [deg]                                              *)
(*   x[2] = rStateX_Est_2: Front Right Wheel dynamic scrub slip angle [deg]                                             *)
(*   x[3] = rStateX_Est_3: Rear Left Wheel dynamic scrub slip angle [deg]                                               *)
(*   x[4] = rStateX_Est_4: Rear Right Wheel dynamic scrub slip angle [deg]                                              *)
(*   x[5] = rStateX_Est_5: Vehicle chassis thrust angle deviation [deg]                                                *)
(*   x[6] = rStateX_Est_6: Chassis suspension roll angle on springs [deg]                                              *)
(*   x[7] = rStateX_Est_7: ADAS Gantry target yaw misalignment relative to thrust line [deg]                           *)
(*   x[8] = rStateX_Est_8: 77 GHz Forward Radar boresight electronic phase angle offset [deg]                           *)
(*                                                                                                                      *)
(* Control Vector u:                                                                                                    *)
(*   u[1] = rControlU_1: Turntable float levitation air pressure [bar]                                                  *)
(*   u[2] = rControlU_2: Steering robot holding torque command [Nm]                                                     *)
(*   u[3] = rControlU_3: Gantry longitudinal servo position X [mm]                                                      *)
(*   u[4] = rControlU_4: Gantry lateral servo position Y [mm]                                                           *)
(*   u[5] = rControlU_5: Gantry vertical elevation servo position Z [mm]                                                *)
(*   u[6] = rControlU_6: Gantry precision rotary yaw orientation [deg]                                                  *)
(*   u[7] = rControlU_7: Radar Doppler simulator frequency shift [GHz]                                                 *)
(*   u[8] = rControlU_8: Camera target board LED illumination PWM [%]                                                   *)
(* ==================================================================================================================== *)

(* Step 1: Discrete State-Space Model Matrix Definitions *)
rMatrixA_1_1 := 0.98500;
rMatrixA_1_2 := 0.00200;
rMatrixA_1_3 := 0.00100;
rMatrixA_1_4 := 0.00000;
rMatrixA_1_5 := 0.01200;
rMatrixA_1_6 := -0.00500;
rMatrixA_1_7 := 0.00000;
rMatrixA_1_8 := 0.00000;
rMatrixA_2_1 := 0.00200;
rMatrixA_2_2 := 0.98500;
rMatrixA_2_3 := 0.00000;
rMatrixA_2_4 := 0.00100;
rMatrixA_2_5 := -0.01200;
rMatrixA_2_6 := 0.00500;
rMatrixA_2_7 := 0.00000;
rMatrixA_2_8 := 0.00000;
rMatrixA_3_1 := 0.00100;
rMatrixA_3_2 := 0.00000;
rMatrixA_3_3 := 0.99200;
rMatrixA_3_4 := 0.00150;
rMatrixA_3_5 := 0.01800;
rMatrixA_3_6 := -0.00300;
rMatrixA_3_7 := 0.00000;
rMatrixA_3_8 := 0.00000;
rMatrixA_4_1 := 0.00000;
rMatrixA_4_2 := 0.00100;
rMatrixA_4_3 := 0.00150;
rMatrixA_4_4 := 0.99200;
rMatrixA_4_5 := -0.01800;
rMatrixA_4_6 := 0.00300;
rMatrixA_4_7 := 0.00000;
rMatrixA_4_8 := 0.00000;
rMatrixA_5_1 := 0.00800;
rMatrixA_5_2 := -0.00800;
rMatrixA_5_3 := 0.01500;
rMatrixA_5_4 := -0.01500;
rMatrixA_5_5 := 0.97500;
rMatrixA_5_6 := 0.00000;
rMatrixA_5_7 := 0.00000;
rMatrixA_5_8 := 0.00000;
rMatrixA_6_1 := -0.01200;
rMatrixA_6_2 := 0.01200;
rMatrixA_6_3 := -0.00600;
rMatrixA_6_4 := 0.00600;
rMatrixA_6_5 := 0.00000;
rMatrixA_6_6 := 0.96500;
rMatrixA_6_7 := 0.00000;
rMatrixA_6_8 := 0.00000;
rMatrixA_7_1 := 0.00000;
rMatrixA_7_2 := 0.00000;
rMatrixA_7_3 := 0.00000;
rMatrixA_7_4 := 0.00000;
rMatrixA_7_5 := -0.04500;
rMatrixA_7_6 := 0.00000;
rMatrixA_7_7 := 0.98000;
rMatrixA_7_8 := 0.00000;
rMatrixA_8_1 := 0.00000;
rMatrixA_8_2 := 0.00000;
rMatrixA_8_3 := 0.00000;
rMatrixA_8_4 := 0.00000;
rMatrixA_8_5 := -0.02500;
rMatrixA_8_6 := 0.00000;
rMatrixA_8_7 := 0.01500;
rMatrixA_8_8 := 0.99000;

rMatrixB_1_1 := -0.00450;
rMatrixB_1_2 := 0.00850;
rMatrixB_1_3 := 0.00000;
rMatrixB_1_4 := 0.00000;
rMatrixB_1_5 := 0.00000;
rMatrixB_1_6 := 0.00000;
rMatrixB_1_7 := 0.00000;
rMatrixB_1_8 := 0.00000;
rMatrixB_2_1 := -0.00450;
rMatrixB_2_2 := -0.00850;
rMatrixB_2_3 := 0.00000;
rMatrixB_2_4 := 0.00000;
rMatrixB_2_5 := 0.00000;
rMatrixB_2_6 := 0.00000;
rMatrixB_2_7 := 0.00000;
rMatrixB_2_8 := 0.00000;
rMatrixB_3_1 := -0.00250;
rMatrixB_3_2 := 0.00000;
rMatrixB_3_3 := 0.00000;
rMatrixB_3_4 := 0.00000;
rMatrixB_3_5 := 0.00000;
rMatrixB_3_6 := 0.00000;
rMatrixB_3_7 := 0.00000;
rMatrixB_3_8 := 0.00000;
rMatrixB_4_1 := -0.00250;
rMatrixB_4_2 := 0.00000;
rMatrixB_4_3 := 0.00000;
rMatrixB_4_4 := 0.00000;
rMatrixB_4_5 := 0.00000;
rMatrixB_4_6 := 0.00000;
rMatrixB_4_7 := 0.00000;
rMatrixB_4_8 := 0.00000;
rMatrixB_5_1 := 0.00000;
rMatrixB_5_2 := 0.00120;
rMatrixB_5_3 := 0.00000;
rMatrixB_5_4 := 0.00000;
rMatrixB_5_5 := 0.00000;
rMatrixB_5_6 := 0.00000;
rMatrixB_5_7 := 0.00000;
rMatrixB_5_8 := 0.00000;
rMatrixB_6_1 := 0.00000;
rMatrixB_6_2 := 0.00350;
rMatrixB_6_3 := 0.00000;
rMatrixB_6_4 := 0.00000;
rMatrixB_6_5 := 0.00000;
rMatrixB_6_6 := 0.00000;
rMatrixB_6_7 := 0.00000;
rMatrixB_6_8 := 0.00000;
rMatrixB_7_1 := 0.00000;
rMatrixB_7_2 := 0.00000;
rMatrixB_7_3 := 0.00000;
rMatrixB_7_4 := 0.00000;
rMatrixB_7_5 := 0.00000;
rMatrixB_7_6 := 0.04500;
rMatrixB_7_7 := 0.00000;
rMatrixB_7_8 := 0.00000;
rMatrixB_8_1 := 0.00000;
rMatrixB_8_2 := 0.00000;
rMatrixB_8_3 := 0.00000;
rMatrixB_8_4 := 0.00000;
rMatrixB_8_5 := 0.00000;
rMatrixB_8_6 := 0.00000;
rMatrixB_8_7 := 0.02500;
rMatrixB_8_8 := 0.00000;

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
rMatrixC_3_3 := 1.00000;
rMatrixC_3_4 := 0.00000;
rMatrixC_3_5 := 0.00000;
rMatrixC_3_6 := 0.00000;
rMatrixC_3_7 := 0.00000;
rMatrixC_3_8 := 0.00000;
rMatrixC_4_1 := 0.00000;
rMatrixC_4_2 := 0.00000;
rMatrixC_4_3 := 0.00000;
rMatrixC_4_4 := 1.00000;
rMatrixC_4_5 := 0.00000;
rMatrixC_4_6 := 0.00000;
rMatrixC_4_7 := 0.00000;
rMatrixC_4_8 := 0.00000;
rMatrixC_5_1 := 0.00000;
rMatrixC_5_2 := 0.00000;
rMatrixC_5_3 := 0.00000;
rMatrixC_5_4 := 0.00000;
rMatrixC_5_5 := 1.00000;
rMatrixC_5_6 := 0.00000;
rMatrixC_5_7 := 0.00000;
rMatrixC_5_8 := 0.00000;
rMatrixC_6_1 := 0.00000;
rMatrixC_6_2 := 0.00000;
rMatrixC_6_3 := 0.00000;
rMatrixC_6_4 := 0.00000;
rMatrixC_6_5 := 0.00000;
rMatrixC_6_6 := 1.00000;
rMatrixC_6_7 := 0.00000;
rMatrixC_6_8 := 0.00000;
rMatrixC_7_1 := 0.00000;
rMatrixC_7_2 := 0.00000;
rMatrixC_7_3 := 0.00000;
rMatrixC_7_4 := 0.00000;
rMatrixC_7_5 := 0.00000;
rMatrixC_7_6 := 0.00000;
rMatrixC_7_7 := 1.00000;
rMatrixC_7_8 := 0.00000;
rMatrixC_8_1 := 0.00000;
rMatrixC_8_2 := 0.00000;
rMatrixC_8_3 := 0.00000;
rMatrixC_8_4 := 0.00000;
rMatrixC_8_5 := 0.00000;
rMatrixC_8_6 := 0.00000;
rMatrixC_8_7 := 0.00000;
rMatrixC_8_8 := 1.00000;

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

rMatrixL_1_1 := 0.15000;
rMatrixL_1_2 := 0.00500;
rMatrixL_1_3 := 0.00000;
rMatrixL_1_4 := 0.00000;
rMatrixL_1_5 := 0.01000;
rMatrixL_1_6 := 0.00000;
rMatrixL_1_7 := 0.00000;
rMatrixL_1_8 := 0.00000;
rMatrixL_2_1 := 0.00500;
rMatrixL_2_2 := 0.15000;
rMatrixL_2_3 := 0.00000;
rMatrixL_2_4 := 0.00000;
rMatrixL_2_5 := -0.01000;
rMatrixL_2_6 := 0.00000;
rMatrixL_2_7 := 0.00000;
rMatrixL_2_8 := 0.00000;
rMatrixL_3_1 := 0.00000;
rMatrixL_3_2 := 0.00000;
rMatrixL_3_3 := 0.14000;
rMatrixL_3_4 := 0.00500;
rMatrixL_3_5 := 0.01500;
rMatrixL_3_6 := 0.00000;
rMatrixL_3_7 := 0.00000;
rMatrixL_3_8 := 0.00000;
rMatrixL_4_1 := 0.00000;
rMatrixL_4_2 := 0.00000;
rMatrixL_4_3 := 0.00500;
rMatrixL_4_4 := 0.14000;
rMatrixL_4_5 := -0.01500;
rMatrixL_4_6 := 0.00000;
rMatrixL_4_7 := 0.00000;
rMatrixL_4_8 := 0.00000;
rMatrixL_5_1 := 0.00800;
rMatrixL_5_2 := -0.00800;
rMatrixL_5_3 := 0.01200;
rMatrixL_5_4 := -0.01200;
rMatrixL_5_5 := 0.18000;
rMatrixL_5_6 := 0.00000;
rMatrixL_5_7 := 0.00000;
rMatrixL_5_8 := 0.00000;
rMatrixL_6_1 := 0.00000;
rMatrixL_6_2 := 0.00000;
rMatrixL_6_3 := 0.00000;
rMatrixL_6_4 := 0.00000;
rMatrixL_6_5 := 0.00000;
rMatrixL_6_6 := 0.16000;
rMatrixL_6_7 := 0.00000;
rMatrixL_6_8 := 0.00000;
rMatrixL_7_1 := 0.00000;
rMatrixL_7_2 := 0.00000;
rMatrixL_7_3 := 0.00000;
rMatrixL_7_4 := 0.00000;
rMatrixL_7_5 := 0.00000;
rMatrixL_7_6 := 0.00000;
rMatrixL_7_7 := 0.19000;
rMatrixL_7_8 := 0.00000;
rMatrixL_8_1 := 0.00000;
rMatrixL_8_2 := 0.00000;
rMatrixL_8_3 := 0.00000;
rMatrixL_8_4 := 0.00000;
rMatrixL_8_5 := 0.00000;
rMatrixL_8_6 := 0.00000;
rMatrixL_8_7 := 0.00000;
rMatrixL_8_8 := 0.20000;

(* Step 2: Ingest Actuator Controls into Local Observer Vector u[k] *)
rControlU_1 := rTurntableFloatAirPressure_bar;
rControlU_2 := rSteeringRobotTorque_Cmd;
rControlU_3 := rGantry_X_Position_Cmd_mm;
rControlU_4 := rGantry_Y_Position_Cmd_mm;
rControlU_5 := rGantry_Z_Position_Cmd_mm;
rControlU_6 := rGantry_Yaw_Angle_Cmd_deg;
rControlU_7 := rRadar_DopplerFrequencyFeedback_GHz;
rControlU_8 := rCameraIlluminationPanel_PWM_pct;

(* Step 3: Prior State Vector Propagation x_pred[k+1] = A * x_est[k] + B * u[k] *)
rStateX_Pred_1 := ((rMatrixA_1_1 * rStateX_Est_1) + (rMatrixA_1_2 * rStateX_Est_2) + (rMatrixA_1_3 * rStateX_Est_3) + (rMatrixA_1_4 * rStateX_Est_4) + (rMatrixA_1_5 * rStateX_Est_5) + (rMatrixA_1_6 * rStateX_Est_6) + (rMatrixA_1_7 * rStateX_Est_7) + (rMatrixA_1_8 * rStateX_Est_8)) + ((rMatrixB_1_1 * rControlU_1) + (rMatrixB_1_2 * rControlU_2) + (rMatrixB_1_3 * rControlU_3) + (rMatrixB_1_4 * rControlU_4) + (rMatrixB_1_5 * rControlU_5) + (rMatrixB_1_6 * rControlU_6) + (rMatrixB_1_7 * rControlU_7) + (rMatrixB_1_8 * rControlU_8));
rStateX_Pred_2 := ((rMatrixA_2_1 * rStateX_Est_1) + (rMatrixA_2_2 * rStateX_Est_2) + (rMatrixA_2_3 * rStateX_Est_3) + (rMatrixA_2_4 * rStateX_Est_4) + (rMatrixA_2_5 * rStateX_Est_5) + (rMatrixA_2_6 * rStateX_Est_6) + (rMatrixA_2_7 * rStateX_Est_7) + (rMatrixA_2_8 * rStateX_Est_8)) + ((rMatrixB_2_1 * rControlU_1) + (rMatrixB_2_2 * rControlU_2) + (rMatrixB_2_3 * rControlU_3) + (rMatrixB_2_4 * rControlU_4) + (rMatrixB_2_5 * rControlU_5) + (rMatrixB_2_6 * rControlU_6) + (rMatrixB_2_7 * rControlU_7) + (rMatrixB_2_8 * rControlU_8));
rStateX_Pred_3 := ((rMatrixA_3_1 * rStateX_Est_1) + (rMatrixA_3_2 * rStateX_Est_2) + (rMatrixA_3_3 * rStateX_Est_3) + (rMatrixA_3_4 * rStateX_Est_4) + (rMatrixA_3_5 * rStateX_Est_5) + (rMatrixA_3_6 * rStateX_Est_6) + (rMatrixA_3_7 * rStateX_Est_7) + (rMatrixA_3_8 * rStateX_Est_8)) + ((rMatrixB_3_1 * rControlU_1) + (rMatrixB_3_2 * rControlU_2) + (rMatrixB_3_3 * rControlU_3) + (rMatrixB_3_4 * rControlU_4) + (rMatrixB_3_5 * rControlU_5) + (rMatrixB_3_6 * rControlU_6) + (rMatrixB_3_7 * rControlU_7) + (rMatrixB_3_8 * rControlU_8));
rStateX_Pred_4 := ((rMatrixA_4_1 * rStateX_Est_1) + (rMatrixA_4_2 * rStateX_Est_2) + (rMatrixA_4_3 * rStateX_Est_3) + (rMatrixA_4_4 * rStateX_Est_4) + (rMatrixA_4_5 * rStateX_Est_5) + (rMatrixA_4_6 * rStateX_Est_6) + (rMatrixA_4_7 * rStateX_Est_7) + (rMatrixA_4_8 * rStateX_Est_8)) + ((rMatrixB_4_1 * rControlU_1) + (rMatrixB_4_2 * rControlU_2) + (rMatrixB_4_3 * rControlU_3) + (rMatrixB_4_4 * rControlU_4) + (rMatrixB_4_5 * rControlU_5) + (rMatrixB_4_6 * rControlU_6) + (rMatrixB_4_7 * rControlU_7) + (rMatrixB_4_8 * rControlU_8));
rStateX_Pred_5 := ((rMatrixA_5_1 * rStateX_Est_1) + (rMatrixA_5_2 * rStateX_Est_2) + (rMatrixA_5_3 * rStateX_Est_3) + (rMatrixA_5_4 * rStateX_Est_4) + (rMatrixA_5_5 * rStateX_Est_5) + (rMatrixA_5_6 * rStateX_Est_6) + (rMatrixA_5_7 * rStateX_Est_7) + (rMatrixA_5_8 * rStateX_Est_8)) + ((rMatrixB_5_1 * rControlU_1) + (rMatrixB_5_2 * rControlU_2) + (rMatrixB_5_3 * rControlU_3) + (rMatrixB_5_4 * rControlU_4) + (rMatrixB_5_5 * rControlU_5) + (rMatrixB_5_6 * rControlU_6) + (rMatrixB_5_7 * rControlU_7) + (rMatrixB_5_8 * rControlU_8));
rStateX_Pred_6 := ((rMatrixA_6_1 * rStateX_Est_1) + (rMatrixA_6_2 * rStateX_Est_2) + (rMatrixA_6_3 * rStateX_Est_3) + (rMatrixA_6_4 * rStateX_Est_4) + (rMatrixA_6_5 * rStateX_Est_5) + (rMatrixA_6_6 * rStateX_Est_6) + (rMatrixA_6_7 * rStateX_Est_7) + (rMatrixA_6_8 * rStateX_Est_8)) + ((rMatrixB_6_1 * rControlU_1) + (rMatrixB_6_2 * rControlU_2) + (rMatrixB_6_3 * rControlU_3) + (rMatrixB_6_4 * rControlU_4) + (rMatrixB_6_5 * rControlU_5) + (rMatrixB_6_6 * rControlU_6) + (rMatrixB_6_7 * rControlU_7) + (rMatrixB_6_8 * rControlU_8));
rStateX_Pred_7 := ((rMatrixA_7_1 * rStateX_Est_1) + (rMatrixA_7_2 * rStateX_Est_2) + (rMatrixA_7_3 * rStateX_Est_3) + (rMatrixA_7_4 * rStateX_Est_4) + (rMatrixA_7_5 * rStateX_Est_5) + (rMatrixA_7_6 * rStateX_Est_6) + (rMatrixA_7_7 * rStateX_Est_7) + (rMatrixA_7_8 * rStateX_Est_8)) + ((rMatrixB_7_1 * rControlU_1) + (rMatrixB_7_2 * rControlU_2) + (rMatrixB_7_3 * rControlU_3) + (rMatrixB_7_4 * rControlU_4) + (rMatrixB_7_5 * rControlU_5) + (rMatrixB_7_6 * rControlU_6) + (rMatrixB_7_7 * rControlU_7) + (rMatrixB_7_8 * rControlU_8));
rStateX_Pred_8 := ((rMatrixA_8_1 * rStateX_Est_1) + (rMatrixA_8_2 * rStateX_Est_2) + (rMatrixA_8_3 * rStateX_Est_3) + (rMatrixA_8_4 * rStateX_Est_4) + (rMatrixA_8_5 * rStateX_Est_5) + (rMatrixA_8_6 * rStateX_Est_6) + (rMatrixA_8_7 * rStateX_Est_7) + (rMatrixA_8_8 * rStateX_Est_8)) + ((rMatrixB_8_1 * rControlU_1) + (rMatrixB_8_2 * rControlU_2) + (rMatrixB_8_3 * rControlU_3) + (rMatrixB_8_4 * rControlU_4) + (rMatrixB_8_5 * rControlU_5) + (rMatrixB_8_6 * rControlU_6) + (rMatrixB_8_7 * rControlU_7) + (rMatrixB_8_8 * rControlU_8));

(* Step 4: Map Voted Physical Metrology to Measurement Vector y[k] *)
rMeasureY_1 := rTMR_FL_Toe_VotedValue;
rMeasureY_2 := rTMR_FR_Toe_VotedValue;
rMeasureY_3 := rTMR_RL_Toe_VotedValue;
rMeasureY_4 := rTMR_RR_Toe_VotedValue;
rMeasureY_5 := rVehicleThrustAngle_PV;
rMeasureY_6 := rChassisTwistAngle_PV;
rMeasureY_7 := rTMR_Gantry_Yaw_VotedValue;
rMeasureY_8 := rRadar_BoresightAzimuthMeasured_deg;

(* Step 5: Compute Measurement Innovation Residuals e_y = y - (C * x_pred + D * u) *)
rObs_Residual_Y_1 := rMeasureY_1 - ((rMatrixC_1_1 * rStateX_Pred_1) + (rMatrixC_1_2 * rStateX_Pred_2) + (rMatrixC_1_3 * rStateX_Pred_3) + (rMatrixC_1_4 * rStateX_Pred_4) + (rMatrixC_1_5 * rStateX_Pred_5) + (rMatrixC_1_6 * rStateX_Pred_6) + (rMatrixC_1_7 * rStateX_Pred_7) + (rMatrixC_1_8 * rStateX_Pred_8));
rObs_Residual_Y_2 := rMeasureY_2 - ((rMatrixC_2_1 * rStateX_Pred_1) + (rMatrixC_2_2 * rStateX_Pred_2) + (rMatrixC_2_3 * rStateX_Pred_3) + (rMatrixC_2_4 * rStateX_Pred_4) + (rMatrixC_2_5 * rStateX_Pred_5) + (rMatrixC_2_6 * rStateX_Pred_6) + (rMatrixC_2_7 * rStateX_Pred_7) + (rMatrixC_2_8 * rStateX_Pred_8));
rObs_Residual_Y_3 := rMeasureY_3 - ((rMatrixC_3_1 * rStateX_Pred_1) + (rMatrixC_3_2 * rStateX_Pred_2) + (rMatrixC_3_3 * rStateX_Pred_3) + (rMatrixC_3_4 * rStateX_Pred_4) + (rMatrixC_3_5 * rStateX_Pred_5) + (rMatrixC_3_6 * rStateX_Pred_6) + (rMatrixC_3_7 * rStateX_Pred_7) + (rMatrixC_3_8 * rStateX_Pred_8));
rObs_Residual_Y_4 := rMeasureY_4 - ((rMatrixC_4_1 * rStateX_Pred_1) + (rMatrixC_4_2 * rStateX_Pred_2) + (rMatrixC_4_3 * rStateX_Pred_3) + (rMatrixC_4_4 * rStateX_Pred_4) + (rMatrixC_4_5 * rStateX_Pred_5) + (rMatrixC_4_6 * rStateX_Pred_6) + (rMatrixC_4_7 * rStateX_Pred_7) + (rMatrixC_4_8 * rStateX_Pred_8));
rObs_Residual_Y_5 := rMeasureY_5 - ((rMatrixC_5_1 * rStateX_Pred_1) + (rMatrixC_5_2 * rStateX_Pred_2) + (rMatrixC_5_3 * rStateX_Pred_3) + (rMatrixC_5_4 * rStateX_Pred_4) + (rMatrixC_5_5 * rStateX_Pred_5) + (rMatrixC_5_6 * rStateX_Pred_6) + (rMatrixC_5_7 * rStateX_Pred_7) + (rMatrixC_5_8 * rStateX_Pred_8));
rObs_Residual_Y_6 := rMeasureY_6 - ((rMatrixC_6_1 * rStateX_Pred_1) + (rMatrixC_6_2 * rStateX_Pred_2) + (rMatrixC_6_3 * rStateX_Pred_3) + (rMatrixC_6_4 * rStateX_Pred_4) + (rMatrixC_6_5 * rStateX_Pred_5) + (rMatrixC_6_6 * rStateX_Pred_6) + (rMatrixC_6_7 * rStateX_Pred_7) + (rMatrixC_6_8 * rStateX_Pred_8));
rObs_Residual_Y_7 := rMeasureY_7 - ((rMatrixC_7_1 * rStateX_Pred_1) + (rMatrixC_7_2 * rStateX_Pred_2) + (rMatrixC_7_3 * rStateX_Pred_3) + (rMatrixC_7_4 * rStateX_Pred_4) + (rMatrixC_7_5 * rStateX_Pred_5) + (rMatrixC_7_6 * rStateX_Pred_6) + (rMatrixC_7_7 * rStateX_Pred_7) + (rMatrixC_7_8 * rStateX_Pred_8));
rObs_Residual_Y_8 := rMeasureY_8 - ((rMatrixC_8_1 * rStateX_Pred_1) + (rMatrixC_8_2 * rStateX_Pred_2) + (rMatrixC_8_3 * rStateX_Pred_3) + (rMatrixC_8_4 * rStateX_Pred_4) + (rMatrixC_8_5 * rStateX_Pred_5) + (rMatrixC_8_6 * rStateX_Pred_6) + (rMatrixC_8_7 * rStateX_Pred_7) + (rMatrixC_8_8 * rStateX_Pred_8));

(* Step 6: Posterior State Correction x_est = x_pred + L * residual *)
rStateX_Est_1 := rStateX_Pred_1 + ((rMatrixL_1_1 * rObs_Residual_Y_1) + (rMatrixL_1_2 * rObs_Residual_Y_2) + (rMatrixL_1_3 * rObs_Residual_Y_3) + (rMatrixL_1_4 * rObs_Residual_Y_4) + (rMatrixL_1_5 * rObs_Residual_Y_5) + (rMatrixL_1_6 * rObs_Residual_Y_6) + (rMatrixL_1_7 * rObs_Residual_Y_7) + (rMatrixL_1_8 * rObs_Residual_Y_8));
rStateX_Est_2 := rStateX_Pred_2 + ((rMatrixL_2_1 * rObs_Residual_Y_1) + (rMatrixL_2_2 * rObs_Residual_Y_2) + (rMatrixL_2_3 * rObs_Residual_Y_3) + (rMatrixL_2_4 * rObs_Residual_Y_4) + (rMatrixL_2_5 * rObs_Residual_Y_5) + (rMatrixL_2_6 * rObs_Residual_Y_6) + (rMatrixL_2_7 * rObs_Residual_Y_7) + (rMatrixL_2_8 * rObs_Residual_Y_8));
rStateX_Est_3 := rStateX_Pred_3 + ((rMatrixL_3_1 * rObs_Residual_Y_1) + (rMatrixL_3_2 * rObs_Residual_Y_2) + (rMatrixL_3_3 * rObs_Residual_Y_3) + (rMatrixL_3_4 * rObs_Residual_Y_4) + (rMatrixL_3_5 * rObs_Residual_Y_5) + (rMatrixL_3_6 * rObs_Residual_Y_6) + (rMatrixL_3_7 * rObs_Residual_Y_7) + (rMatrixL_3_8 * rObs_Residual_Y_8));
rStateX_Est_4 := rStateX_Pred_4 + ((rMatrixL_4_1 * rObs_Residual_Y_1) + (rMatrixL_4_2 * rObs_Residual_Y_2) + (rMatrixL_4_3 * rObs_Residual_Y_3) + (rMatrixL_4_4 * rObs_Residual_Y_4) + (rMatrixL_4_5 * rObs_Residual_Y_5) + (rMatrixL_4_6 * rObs_Residual_Y_6) + (rMatrixL_4_7 * rObs_Residual_Y_7) + (rMatrixL_4_8 * rObs_Residual_Y_8));
rStateX_Est_5 := rStateX_Pred_5 + ((rMatrixL_5_1 * rObs_Residual_Y_1) + (rMatrixL_5_2 * rObs_Residual_Y_2) + (rMatrixL_5_3 * rObs_Residual_Y_3) + (rMatrixL_5_4 * rObs_Residual_Y_4) + (rMatrixL_5_5 * rObs_Residual_Y_5) + (rMatrixL_5_6 * rObs_Residual_Y_6) + (rMatrixL_5_7 * rObs_Residual_Y_7) + (rMatrixL_5_8 * rObs_Residual_Y_8));
rStateX_Est_6 := rStateX_Pred_6 + ((rMatrixL_6_1 * rObs_Residual_Y_1) + (rMatrixL_6_2 * rObs_Residual_Y_2) + (rMatrixL_6_3 * rObs_Residual_Y_3) + (rMatrixL_6_4 * rObs_Residual_Y_4) + (rMatrixL_6_5 * rObs_Residual_Y_5) + (rMatrixL_6_6 * rObs_Residual_Y_6) + (rMatrixL_6_7 * rObs_Residual_Y_7) + (rMatrixL_6_8 * rObs_Residual_Y_8));
rStateX_Est_7 := rStateX_Pred_7 + ((rMatrixL_7_1 * rObs_Residual_Y_1) + (rMatrixL_7_2 * rObs_Residual_Y_2) + (rMatrixL_7_3 * rObs_Residual_Y_3) + (rMatrixL_7_4 * rObs_Residual_Y_4) + (rMatrixL_7_5 * rObs_Residual_Y_5) + (rMatrixL_7_6 * rObs_Residual_Y_6) + (rMatrixL_7_7 * rObs_Residual_Y_7) + (rMatrixL_7_8 * rObs_Residual_Y_8));
rStateX_Est_8 := rStateX_Pred_8 + ((rMatrixL_8_1 * rObs_Residual_Y_1) + (rMatrixL_8_2 * rObs_Residual_Y_2) + (rMatrixL_8_3 * rObs_Residual_Y_3) + (rMatrixL_8_4 * rObs_Residual_Y_4) + (rMatrixL_8_5 * rObs_Residual_Y_5) + (rMatrixL_8_6 * rObs_Residual_Y_6) + (rMatrixL_8_7 * rObs_Residual_Y_7) + (rMatrixL_8_8 * rObs_Residual_Y_8));

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STEP 7: ISO 8855 VEHICLE COORDINATE KINEMATICS & CHASSIS CENTERLINE GEOMETRY                                     *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Rear Axle Spatial Midpoint Coordinates relative to bay reference frame *)
rRearAxleMidpoint_X := 0.0;
rRearAxleMidpoint_Y := 0.0;
rFrontAxleMidpoint_X := rWheelbase_mm;
rFrontAxleMidpoint_Y := 0.0;
rGeometricCenterlineAngle_rad := 0.0;
rChassisGeometricCenterline_PV := 0.000;

(* Rear Axle Kinematic Thrust Line Calculation: Angle bisecting the Rear Total Toe Angle *)
rRearTotalToe_PV := rTMR_RL_Toe_VotedValue + rTMR_RR_Toe_VotedValue;
rVehicleThrustAngle_PV := (rTMR_RL_Toe_VotedValue - rTMR_RR_Toe_VotedValue) * 0.5;
rRearThrustLineAngle_rad := rVehicleThrustAngle_PV * 0.01745329; (* Conversion deg to rad *)

(* Individual Rear Wheel Toe referenced directly to Vehicle Geometric Centerline *)
rRearLeftToe_PV := rTMR_RL_Toe_VotedValue;
rRearRightToe_PV := rTMR_RR_Toe_VotedValue;
rRearLeftCamber_PV := rTMR_RL_Camber_VotedValue;
rRearRightCamber_PV := rTMR_RR_Camber_VotedValue;

(* Front Wheel Individual Toe referenced to Vehicle Thrust Line (Crucial for Straight Steering Wheel) *)
rFrontLeftToe_PV := rTMR_FL_Toe_VotedValue - rVehicleThrustAngle_PV;
rFrontRightToe_PV := rTMR_FR_Toe_VotedValue + rVehicleThrustAngle_PV;
rFrontTotalToe_PV := rFrontLeftToe_PV + rFrontRightToe_PV;
rFrontLeftCamber_PV := rTMR_FL_Camber_VotedValue;
rFrontRightCamber_PV := rTMR_FR_Camber_VotedValue;

(* Suspension Elastokinematic Compliance Deflection Compensation under Turntable Scrub Forces *)
rFL_ElastokinematicToeDelta_deg := (rTMR_FL_Force_VotedValue / 1000.0) * rTurntableBushingCompliance_deg_per_kN;
rFR_ElastokinematicToeDelta_deg := (rTMR_FR_Force_VotedValue / 1000.0) * rTurntableBushingCompliance_deg_per_kN;
rRL_ElastokinematicToeDelta_deg := (rTMR_RL_Force_VotedValue / 1000.0) * rTurntableBushingCompliance_deg_per_kN;
rRR_ElastokinematicToeDelta_deg := (rTMR_RR_Force_VotedValue / 1000.0) * rTurntableBushingCompliance_deg_per_kN;

(* 4-Corner Suspension Ride Height & Torsional Cross-Level Evaluation *)
rFrontAxleRideHeightAvg_mm := (rTMR_FL_Height_VotedValue + rTMR_FR_Height_VotedValue) * 0.5;
rRearAxleRideHeightAvg_mm := (rTMR_RL_Height_VotedValue + rTMR_RR_Height_VotedValue) * 0.5;
rSuspensionCrossLevelDelta_mm := (rTMR_FL_Height_VotedValue + rTMR_RR_Height_VotedValue) - (rTMR_FR_Height_VotedValue + rTMR_RL_Height_VotedValue);
(* Small-angle chassis twist approximation: theta_twist = delta_cross / wheelbase * 57.2958 *)
IF rWheelbase_mm > 1000.0 THEN
    rChassisTwistAngle_PV := (rSuspensionCrossLevelDelta_mm / rWheelbase_mm) * 57.2957795;
ELSE
    rChassisTwistAngle_PV := 0.0;
END_IF;

(* Steering Axis Caster & Kingpin Inclination (SAI/KPI) Kinematics (20 deg steer sweep evaluation) *)
rCasterAngle_FL_deg := 4.850 + (rFrontLeftCamber_PV * 0.120); (* First-principles linear gradient *)
rCasterAngle_FR_deg := 4.850 + (rFrontRightCamber_PV * 0.120);
rKingpinInclination_FL_deg := 12.200 - (rFrontLeftCamber_PV * 0.850);
rKingpinInclination_FR_deg := 12.200 - (rFrontRightCamber_PV * 0.850);

(* Operator Adjustment Turn Guidance: Tie-Rod Thread Pitch = 1.50 mm/turn -> 0.180 deg/turn *)
rFrontToeAdjustmentGuidance_Turns := (rTarget_FrontTotalToe_deg - rFrontTotalToe_PV) / 0.180;
rRearToeAdjustmentGuidance_Turns := (rTarget_RearTotalToe_deg - rRearTotalToe_PV) / 0.150;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STEP 8: ADAS WINDSHIELD CAMERA 3D EXTRINSIC ROTATION MATRIX PROJECTION                                           *)
(* Extrinsic Rotation Matrix R_cam = Rz(yaw) * Ry(pitch) * Rx(roll)                                                 *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Compute Trigonometric Elements for Camera Extrinsics (Angles in Radians) *)
(* Using Taylor series approximations for small angles around calibration baseline *)
(* Pitch angle phi, Yaw angle psi, Roll angle theta *)
rRotMatrix_Cam_1_1 := 0.99985; (* cos(yaw)*cos(pitch) *)
rRotMatrix_Cam_1_2 := -0.01520; (* cos(yaw)*sin(pitch)*sin(roll) - sin(yaw)*cos(roll) *)
rRotMatrix_Cam_1_3 := 0.00850; (* cos(yaw)*sin(pitch)*cos(roll) + sin(yaw)*sin(roll) *)
rRotMatrix_Cam_2_1 := 0.01520; (* sin(yaw)*cos(pitch) *)
rRotMatrix_Cam_2_2 := 0.99980; (* sin(yaw)*sin(pitch)*sin(roll) + cos(yaw)*cos(roll) *)
rRotMatrix_Cam_2_3 := -0.01250; (* sin(yaw)*sin(pitch)*cos(roll) - cos(yaw)*sin(roll) *)
rRotMatrix_Cam_3_1 := -0.00850; (* -sin(pitch) *)
rRotMatrix_Cam_3_2 := 0.01250; (* cos(pitch)*sin(roll) *)
rRotMatrix_Cam_3_3 := 0.99988; (* cos(pitch)*cos(roll) *)

(* 3D Target Point Projection to Camera Optical Frame *)
rCam_TargetPoint_X_mm := (rRotMatrix_Cam_1_1 * rGantry_X_Distance_ChA) + (rRotMatrix_Cam_1_2 * rGantry_Y_Lateral_ChA) + (rRotMatrix_Cam_1_3 * rGantry_Z_Elevation_ChA);
rCam_TargetPoint_Y_mm := (rRotMatrix_Cam_2_1 * rGantry_X_Distance_ChA) + (rRotMatrix_Cam_2_2 * rGantry_Y_Lateral_ChA) + (rRotMatrix_Cam_2_3 * rGantry_Z_Elevation_ChA);
rCam_TargetPoint_Z_mm := (rRotMatrix_Cam_3_1 * rGantry_X_Distance_ChA) + (rRotMatrix_Cam_3_2 * rGantry_Y_Lateral_ChA) + (rRotMatrix_Cam_3_3 * rGantry_Z_Elevation_ChA);

(* Pinhole Camera Perspective Projection to Sensor Pixel Grid (fx = 1250 px, fy = 1250 px, cx = 960 px, cy = 540 px) *)
IF rCam_TargetPoint_Z_mm > 100.0 THEN
    rCam_ImagePlane_U_px := (1250.0 * (rCam_TargetPoint_X_mm / rCam_TargetPoint_Z_mm)) + 960.0;
    rCam_ImagePlane_V_px := (1250.0 * (rCam_TargetPoint_Y_mm / rCam_TargetPoint_Z_mm)) + 540.0;
ELSE
    rCam_ImagePlane_U_px := 960.0;
    rCam_ImagePlane_V_px := 540.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STEP 9: 77 GHz FORWARD RADAR MONOPULSE DOPPLER PHASE & BORESIGHT ANGLE OBSERVER                                  *)
(* Phase difference Delta_Phi across radar antenna array elements d = 1.95 mm, lambda = 3.90 mm at 77.0 GHz        *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Azimuth Boresight Error Offset Angle derived from Monopulse Ratio *)
rRadarBoresightYawOffset_Cmd := rRadar_BoresightAzimuthMeasured_deg - rVehicleThrustAngle_PV;
rRadarBoresightPitchOffset_Cmd := rRadar_BoresightElevationMeasured_deg - (rChassisTwistAngle_PV * 0.5);
rCameraExtrinsicPitch_Cmd := rCamera_ExtrinsicPitchMeasured_deg;
rCameraExtrinsicYaw_Cmd := rCamera_ExtrinsicYawMeasured_deg - rVehicleThrustAngle_PV;
rCameraExtrinsicRoll_Cmd := rCamera_ExtrinsicRollMeasured_deg - rChassisTwistAngle_PV;


(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)
(* ==================================================================================================================== *)
(* Unrolled Quadratic Programming / Projected Gradient Descent (PGD) optimizing actuator setpoints over               *)
(* an N=8 discrete prediction horizon (Ts = 5.0 ms, Total Preview = 40.0 ms).                                          *)
(* States tracked:                                                                                                     *)
(*   s[1..4]: 4-Wheel Scrub Slip Angles -> 0.000 [deg]                                                                 *)
(*   s[5]: Chassis Centerline Thrust Deviation -> 0.000 [deg]                                                          *)
(*   s[6]: Suspension Roll Offset -> 0.000 [deg]                                                                       *)
(*   s[7]: ADAS Gantry Target Yaw Misalignment -> 0.000 [deg]                                                          *)
(*   s[8]: Radar Boresight Phase Offset -> 0.000 [deg]                                                                 *)
(* ==================================================================================================================== *)

(* Step 1: Assign MPC Quadratic Objective Weights *)
rWeightQ_1 := 85.00; (* State penalty for x[1] *)
rWeightQ_2 := 85.00; (* State penalty for x[2] *)
rWeightQ_3 := 95.00; (* State penalty for x[3] *)
rWeightQ_4 := 95.00; (* State penalty for x[4] *)
rWeightQ_5 := 250.00; (* State penalty for x[5] *)
rWeightQ_6 := 120.00; (* State penalty for x[6] *)
rWeightQ_7 := 300.00; (* State penalty for x[7] *)
rWeightQ_8 := 280.00; (* State penalty for x[8] *)
rWeightR_1 := 1.50; (* Actuator effort penalty for u[1] *)
rWeightR_2 := 0.85; (* Actuator effort penalty for u[2] *)
rWeightR_3 := 0.20; (* Actuator effort penalty for u[3] *)
rWeightR_4 := 0.35; (* Actuator effort penalty for u[4] *)
rWeightR_5 := 0.35; (* Actuator effort penalty for u[5] *)
rWeightR_6 := 12.00; (* Actuator effort penalty for u[6] *)
rWeightR_7 := 5.00; (* Actuator effort penalty for u[7] *)
rWeightR_8 := 0.10; (* Actuator effort penalty for u[8] *)
rWeightP_1 := 150.00; (* Terminal cost penalty for x[1] *)
rWeightP_2 := 150.00; (* Terminal cost penalty for x[2] *)
rWeightP_3 := 180.00; (* Terminal cost penalty for x[3] *)
rWeightP_4 := 180.00; (* Terminal cost penalty for x[4] *)
rWeightP_5 := 500.00; (* Terminal cost penalty for x[5] *)
rWeightP_6 := 220.00; (* Terminal cost penalty for x[6] *)
rWeightP_7 := 600.00; (* Terminal cost penalty for x[7] *)
rWeightP_8 := 550.00; (* Terminal cost penalty for x[8] *)

(* Step 2: Initialize Horizon Stage 0 from Posterior Estimated State Vector *)
rMPC_x_pred_k0_s1 := rStateX_Est_1;
rMPC_x_pred_k0_s2 := rStateX_Est_2;
rMPC_x_pred_k0_s3 := rStateX_Est_3;
rMPC_x_pred_k0_s4 := rStateX_Est_4;
rMPC_x_pred_k0_s5 := rStateX_Est_5;
rMPC_x_pred_k0_s6 := rStateX_Est_6;
rMPC_x_pred_k0_s7 := rStateX_Est_7;
rMPC_x_pred_k0_s8 := rStateX_Est_8;

(* Step 3: Initialize Control Trajectory u_pred[0..7] with Previous Baseline Commands *)
rMPC_u_pred_k0_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k0_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k0_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k0_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k0_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k0_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k0_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k0_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k1_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k1_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k1_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k1_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k1_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k1_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k1_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k1_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k2_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k2_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k2_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k2_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k2_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k2_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k2_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k2_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k3_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k3_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k3_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k3_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k3_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k3_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k3_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k3_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k4_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k4_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k4_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k4_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k4_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k4_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k4_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k4_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k5_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k5_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k5_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k5_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k5_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k5_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k5_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k5_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k6_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k6_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k6_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k6_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k6_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k6_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k6_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k6_u8 := rCameraIlluminationPanel_PWM_pct;
rMPC_u_pred_k7_u1 := rTurntableFloatPressure_Cmd;
rMPC_u_pred_k7_u2 := rSteeringRobotTorque_Cmd;
rMPC_u_pred_k7_u3 := rGantry_X_Position_Cmd_mm;
rMPC_u_pred_k7_u4 := rGantry_Y_Position_Cmd_mm;
rMPC_u_pred_k7_u5 := rGantry_Z_Position_Cmd_mm;
rMPC_u_pred_k7_u6 := rGantry_Yaw_Angle_Cmd_deg;
rMPC_u_pred_k7_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;
rMPC_u_pred_k7_u8 := rCameraIlluminationPanel_PWM_pct;

(* Step 4: Projected Gradient Descent Unrolled Iteration *)
(* Forward State Trajectory Propagation across Horizon N=8 *)
(* Stage k=0 -> k=1 State Propagation *)
rMPC_x_pred_k1_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k0_s1) + (rMatrixA_1_2 * rMPC_x_pred_k0_s2) + (rMatrixA_1_3 * rMPC_x_pred_k0_s3) + (rMatrixA_1_4 * rMPC_x_pred_k0_s4) + (rMatrixA_1_5 * rMPC_x_pred_k0_s5) + (rMatrixA_1_6 * rMPC_x_pred_k0_s6) + (rMatrixA_1_7 * rMPC_x_pred_k0_s7) + (rMatrixA_1_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k0_u1) + (rMatrixB_1_2 * rMPC_u_pred_k0_u2) + (rMatrixB_1_3 * rMPC_u_pred_k0_u3) + (rMatrixB_1_4 * rMPC_u_pred_k0_u4) + (rMatrixB_1_5 * rMPC_u_pred_k0_u5) + (rMatrixB_1_6 * rMPC_u_pred_k0_u6) + (rMatrixB_1_7 * rMPC_u_pred_k0_u7) + (rMatrixB_1_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k0_s1) + (rMatrixA_2_2 * rMPC_x_pred_k0_s2) + (rMatrixA_2_3 * rMPC_x_pred_k0_s3) + (rMatrixA_2_4 * rMPC_x_pred_k0_s4) + (rMatrixA_2_5 * rMPC_x_pred_k0_s5) + (rMatrixA_2_6 * rMPC_x_pred_k0_s6) + (rMatrixA_2_7 * rMPC_x_pred_k0_s7) + (rMatrixA_2_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k0_u1) + (rMatrixB_2_2 * rMPC_u_pred_k0_u2) + (rMatrixB_2_3 * rMPC_u_pred_k0_u3) + (rMatrixB_2_4 * rMPC_u_pred_k0_u4) + (rMatrixB_2_5 * rMPC_u_pred_k0_u5) + (rMatrixB_2_6 * rMPC_u_pred_k0_u6) + (rMatrixB_2_7 * rMPC_u_pred_k0_u7) + (rMatrixB_2_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k0_s1) + (rMatrixA_3_2 * rMPC_x_pred_k0_s2) + (rMatrixA_3_3 * rMPC_x_pred_k0_s3) + (rMatrixA_3_4 * rMPC_x_pred_k0_s4) + (rMatrixA_3_5 * rMPC_x_pred_k0_s5) + (rMatrixA_3_6 * rMPC_x_pred_k0_s6) + (rMatrixA_3_7 * rMPC_x_pred_k0_s7) + (rMatrixA_3_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k0_u1) + (rMatrixB_3_2 * rMPC_u_pred_k0_u2) + (rMatrixB_3_3 * rMPC_u_pred_k0_u3) + (rMatrixB_3_4 * rMPC_u_pred_k0_u4) + (rMatrixB_3_5 * rMPC_u_pred_k0_u5) + (rMatrixB_3_6 * rMPC_u_pred_k0_u6) + (rMatrixB_3_7 * rMPC_u_pred_k0_u7) + (rMatrixB_3_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k0_s1) + (rMatrixA_4_2 * rMPC_x_pred_k0_s2) + (rMatrixA_4_3 * rMPC_x_pred_k0_s3) + (rMatrixA_4_4 * rMPC_x_pred_k0_s4) + (rMatrixA_4_5 * rMPC_x_pred_k0_s5) + (rMatrixA_4_6 * rMPC_x_pred_k0_s6) + (rMatrixA_4_7 * rMPC_x_pred_k0_s7) + (rMatrixA_4_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k0_u1) + (rMatrixB_4_2 * rMPC_u_pred_k0_u2) + (rMatrixB_4_3 * rMPC_u_pred_k0_u3) + (rMatrixB_4_4 * rMPC_u_pred_k0_u4) + (rMatrixB_4_5 * rMPC_u_pred_k0_u5) + (rMatrixB_4_6 * rMPC_u_pred_k0_u6) + (rMatrixB_4_7 * rMPC_u_pred_k0_u7) + (rMatrixB_4_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k0_s1) + (rMatrixA_5_2 * rMPC_x_pred_k0_s2) + (rMatrixA_5_3 * rMPC_x_pred_k0_s3) + (rMatrixA_5_4 * rMPC_x_pred_k0_s4) + (rMatrixA_5_5 * rMPC_x_pred_k0_s5) + (rMatrixA_5_6 * rMPC_x_pred_k0_s6) + (rMatrixA_5_7 * rMPC_x_pred_k0_s7) + (rMatrixA_5_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k0_u1) + (rMatrixB_5_2 * rMPC_u_pred_k0_u2) + (rMatrixB_5_3 * rMPC_u_pred_k0_u3) + (rMatrixB_5_4 * rMPC_u_pred_k0_u4) + (rMatrixB_5_5 * rMPC_u_pred_k0_u5) + (rMatrixB_5_6 * rMPC_u_pred_k0_u6) + (rMatrixB_5_7 * rMPC_u_pred_k0_u7) + (rMatrixB_5_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k0_s1) + (rMatrixA_6_2 * rMPC_x_pred_k0_s2) + (rMatrixA_6_3 * rMPC_x_pred_k0_s3) + (rMatrixA_6_4 * rMPC_x_pred_k0_s4) + (rMatrixA_6_5 * rMPC_x_pred_k0_s5) + (rMatrixA_6_6 * rMPC_x_pred_k0_s6) + (rMatrixA_6_7 * rMPC_x_pred_k0_s7) + (rMatrixA_6_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k0_u1) + (rMatrixB_6_2 * rMPC_u_pred_k0_u2) + (rMatrixB_6_3 * rMPC_u_pred_k0_u3) + (rMatrixB_6_4 * rMPC_u_pred_k0_u4) + (rMatrixB_6_5 * rMPC_u_pred_k0_u5) + (rMatrixB_6_6 * rMPC_u_pred_k0_u6) + (rMatrixB_6_7 * rMPC_u_pred_k0_u7) + (rMatrixB_6_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k0_s1) + (rMatrixA_7_2 * rMPC_x_pred_k0_s2) + (rMatrixA_7_3 * rMPC_x_pred_k0_s3) + (rMatrixA_7_4 * rMPC_x_pred_k0_s4) + (rMatrixA_7_5 * rMPC_x_pred_k0_s5) + (rMatrixA_7_6 * rMPC_x_pred_k0_s6) + (rMatrixA_7_7 * rMPC_x_pred_k0_s7) + (rMatrixA_7_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k0_u1) + (rMatrixB_7_2 * rMPC_u_pred_k0_u2) + (rMatrixB_7_3 * rMPC_u_pred_k0_u3) + (rMatrixB_7_4 * rMPC_u_pred_k0_u4) + (rMatrixB_7_5 * rMPC_u_pred_k0_u5) + (rMatrixB_7_6 * rMPC_u_pred_k0_u6) + (rMatrixB_7_7 * rMPC_u_pred_k0_u7) + (rMatrixB_7_8 * rMPC_u_pred_k0_u8));
rMPC_x_pred_k1_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k0_s1) + (rMatrixA_8_2 * rMPC_x_pred_k0_s2) + (rMatrixA_8_3 * rMPC_x_pred_k0_s3) + (rMatrixA_8_4 * rMPC_x_pred_k0_s4) + (rMatrixA_8_5 * rMPC_x_pred_k0_s5) + (rMatrixA_8_6 * rMPC_x_pred_k0_s6) + (rMatrixA_8_7 * rMPC_x_pred_k0_s7) + (rMatrixA_8_8 * rMPC_x_pred_k0_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k0_u1) + (rMatrixB_8_2 * rMPC_u_pred_k0_u2) + (rMatrixB_8_3 * rMPC_u_pred_k0_u3) + (rMatrixB_8_4 * rMPC_u_pred_k0_u4) + (rMatrixB_8_5 * rMPC_u_pred_k0_u5) + (rMatrixB_8_6 * rMPC_u_pred_k0_u6) + (rMatrixB_8_7 * rMPC_u_pred_k0_u7) + (rMatrixB_8_8 * rMPC_u_pred_k0_u8));

(* Stage k=1 -> k=2 State Propagation *)
rMPC_x_pred_k2_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k1_s1) + (rMatrixA_1_2 * rMPC_x_pred_k1_s2) + (rMatrixA_1_3 * rMPC_x_pred_k1_s3) + (rMatrixA_1_4 * rMPC_x_pred_k1_s4) + (rMatrixA_1_5 * rMPC_x_pred_k1_s5) + (rMatrixA_1_6 * rMPC_x_pred_k1_s6) + (rMatrixA_1_7 * rMPC_x_pred_k1_s7) + (rMatrixA_1_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k1_u1) + (rMatrixB_1_2 * rMPC_u_pred_k1_u2) + (rMatrixB_1_3 * rMPC_u_pred_k1_u3) + (rMatrixB_1_4 * rMPC_u_pred_k1_u4) + (rMatrixB_1_5 * rMPC_u_pred_k1_u5) + (rMatrixB_1_6 * rMPC_u_pred_k1_u6) + (rMatrixB_1_7 * rMPC_u_pred_k1_u7) + (rMatrixB_1_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k1_s1) + (rMatrixA_2_2 * rMPC_x_pred_k1_s2) + (rMatrixA_2_3 * rMPC_x_pred_k1_s3) + (rMatrixA_2_4 * rMPC_x_pred_k1_s4) + (rMatrixA_2_5 * rMPC_x_pred_k1_s5) + (rMatrixA_2_6 * rMPC_x_pred_k1_s6) + (rMatrixA_2_7 * rMPC_x_pred_k1_s7) + (rMatrixA_2_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k1_u1) + (rMatrixB_2_2 * rMPC_u_pred_k1_u2) + (rMatrixB_2_3 * rMPC_u_pred_k1_u3) + (rMatrixB_2_4 * rMPC_u_pred_k1_u4) + (rMatrixB_2_5 * rMPC_u_pred_k1_u5) + (rMatrixB_2_6 * rMPC_u_pred_k1_u6) + (rMatrixB_2_7 * rMPC_u_pred_k1_u7) + (rMatrixB_2_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k1_s1) + (rMatrixA_3_2 * rMPC_x_pred_k1_s2) + (rMatrixA_3_3 * rMPC_x_pred_k1_s3) + (rMatrixA_3_4 * rMPC_x_pred_k1_s4) + (rMatrixA_3_5 * rMPC_x_pred_k1_s5) + (rMatrixA_3_6 * rMPC_x_pred_k1_s6) + (rMatrixA_3_7 * rMPC_x_pred_k1_s7) + (rMatrixA_3_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k1_u1) + (rMatrixB_3_2 * rMPC_u_pred_k1_u2) + (rMatrixB_3_3 * rMPC_u_pred_k1_u3) + (rMatrixB_3_4 * rMPC_u_pred_k1_u4) + (rMatrixB_3_5 * rMPC_u_pred_k1_u5) + (rMatrixB_3_6 * rMPC_u_pred_k1_u6) + (rMatrixB_3_7 * rMPC_u_pred_k1_u7) + (rMatrixB_3_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k1_s1) + (rMatrixA_4_2 * rMPC_x_pred_k1_s2) + (rMatrixA_4_3 * rMPC_x_pred_k1_s3) + (rMatrixA_4_4 * rMPC_x_pred_k1_s4) + (rMatrixA_4_5 * rMPC_x_pred_k1_s5) + (rMatrixA_4_6 * rMPC_x_pred_k1_s6) + (rMatrixA_4_7 * rMPC_x_pred_k1_s7) + (rMatrixA_4_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k1_u1) + (rMatrixB_4_2 * rMPC_u_pred_k1_u2) + (rMatrixB_4_3 * rMPC_u_pred_k1_u3) + (rMatrixB_4_4 * rMPC_u_pred_k1_u4) + (rMatrixB_4_5 * rMPC_u_pred_k1_u5) + (rMatrixB_4_6 * rMPC_u_pred_k1_u6) + (rMatrixB_4_7 * rMPC_u_pred_k1_u7) + (rMatrixB_4_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k1_s1) + (rMatrixA_5_2 * rMPC_x_pred_k1_s2) + (rMatrixA_5_3 * rMPC_x_pred_k1_s3) + (rMatrixA_5_4 * rMPC_x_pred_k1_s4) + (rMatrixA_5_5 * rMPC_x_pred_k1_s5) + (rMatrixA_5_6 * rMPC_x_pred_k1_s6) + (rMatrixA_5_7 * rMPC_x_pred_k1_s7) + (rMatrixA_5_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k1_u1) + (rMatrixB_5_2 * rMPC_u_pred_k1_u2) + (rMatrixB_5_3 * rMPC_u_pred_k1_u3) + (rMatrixB_5_4 * rMPC_u_pred_k1_u4) + (rMatrixB_5_5 * rMPC_u_pred_k1_u5) + (rMatrixB_5_6 * rMPC_u_pred_k1_u6) + (rMatrixB_5_7 * rMPC_u_pred_k1_u7) + (rMatrixB_5_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k1_s1) + (rMatrixA_6_2 * rMPC_x_pred_k1_s2) + (rMatrixA_6_3 * rMPC_x_pred_k1_s3) + (rMatrixA_6_4 * rMPC_x_pred_k1_s4) + (rMatrixA_6_5 * rMPC_x_pred_k1_s5) + (rMatrixA_6_6 * rMPC_x_pred_k1_s6) + (rMatrixA_6_7 * rMPC_x_pred_k1_s7) + (rMatrixA_6_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k1_u1) + (rMatrixB_6_2 * rMPC_u_pred_k1_u2) + (rMatrixB_6_3 * rMPC_u_pred_k1_u3) + (rMatrixB_6_4 * rMPC_u_pred_k1_u4) + (rMatrixB_6_5 * rMPC_u_pred_k1_u5) + (rMatrixB_6_6 * rMPC_u_pred_k1_u6) + (rMatrixB_6_7 * rMPC_u_pred_k1_u7) + (rMatrixB_6_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k1_s1) + (rMatrixA_7_2 * rMPC_x_pred_k1_s2) + (rMatrixA_7_3 * rMPC_x_pred_k1_s3) + (rMatrixA_7_4 * rMPC_x_pred_k1_s4) + (rMatrixA_7_5 * rMPC_x_pred_k1_s5) + (rMatrixA_7_6 * rMPC_x_pred_k1_s6) + (rMatrixA_7_7 * rMPC_x_pred_k1_s7) + (rMatrixA_7_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k1_u1) + (rMatrixB_7_2 * rMPC_u_pred_k1_u2) + (rMatrixB_7_3 * rMPC_u_pred_k1_u3) + (rMatrixB_7_4 * rMPC_u_pred_k1_u4) + (rMatrixB_7_5 * rMPC_u_pred_k1_u5) + (rMatrixB_7_6 * rMPC_u_pred_k1_u6) + (rMatrixB_7_7 * rMPC_u_pred_k1_u7) + (rMatrixB_7_8 * rMPC_u_pred_k1_u8));
rMPC_x_pred_k2_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k1_s1) + (rMatrixA_8_2 * rMPC_x_pred_k1_s2) + (rMatrixA_8_3 * rMPC_x_pred_k1_s3) + (rMatrixA_8_4 * rMPC_x_pred_k1_s4) + (rMatrixA_8_5 * rMPC_x_pred_k1_s5) + (rMatrixA_8_6 * rMPC_x_pred_k1_s6) + (rMatrixA_8_7 * rMPC_x_pred_k1_s7) + (rMatrixA_8_8 * rMPC_x_pred_k1_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k1_u1) + (rMatrixB_8_2 * rMPC_u_pred_k1_u2) + (rMatrixB_8_3 * rMPC_u_pred_k1_u3) + (rMatrixB_8_4 * rMPC_u_pred_k1_u4) + (rMatrixB_8_5 * rMPC_u_pred_k1_u5) + (rMatrixB_8_6 * rMPC_u_pred_k1_u6) + (rMatrixB_8_7 * rMPC_u_pred_k1_u7) + (rMatrixB_8_8 * rMPC_u_pred_k1_u8));

(* Stage k=2 -> k=3 State Propagation *)
rMPC_x_pred_k3_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k2_s1) + (rMatrixA_1_2 * rMPC_x_pred_k2_s2) + (rMatrixA_1_3 * rMPC_x_pred_k2_s3) + (rMatrixA_1_4 * rMPC_x_pred_k2_s4) + (rMatrixA_1_5 * rMPC_x_pred_k2_s5) + (rMatrixA_1_6 * rMPC_x_pred_k2_s6) + (rMatrixA_1_7 * rMPC_x_pred_k2_s7) + (rMatrixA_1_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k2_u1) + (rMatrixB_1_2 * rMPC_u_pred_k2_u2) + (rMatrixB_1_3 * rMPC_u_pred_k2_u3) + (rMatrixB_1_4 * rMPC_u_pred_k2_u4) + (rMatrixB_1_5 * rMPC_u_pred_k2_u5) + (rMatrixB_1_6 * rMPC_u_pred_k2_u6) + (rMatrixB_1_7 * rMPC_u_pred_k2_u7) + (rMatrixB_1_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k2_s1) + (rMatrixA_2_2 * rMPC_x_pred_k2_s2) + (rMatrixA_2_3 * rMPC_x_pred_k2_s3) + (rMatrixA_2_4 * rMPC_x_pred_k2_s4) + (rMatrixA_2_5 * rMPC_x_pred_k2_s5) + (rMatrixA_2_6 * rMPC_x_pred_k2_s6) + (rMatrixA_2_7 * rMPC_x_pred_k2_s7) + (rMatrixA_2_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k2_u1) + (rMatrixB_2_2 * rMPC_u_pred_k2_u2) + (rMatrixB_2_3 * rMPC_u_pred_k2_u3) + (rMatrixB_2_4 * rMPC_u_pred_k2_u4) + (rMatrixB_2_5 * rMPC_u_pred_k2_u5) + (rMatrixB_2_6 * rMPC_u_pred_k2_u6) + (rMatrixB_2_7 * rMPC_u_pred_k2_u7) + (rMatrixB_2_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k2_s1) + (rMatrixA_3_2 * rMPC_x_pred_k2_s2) + (rMatrixA_3_3 * rMPC_x_pred_k2_s3) + (rMatrixA_3_4 * rMPC_x_pred_k2_s4) + (rMatrixA_3_5 * rMPC_x_pred_k2_s5) + (rMatrixA_3_6 * rMPC_x_pred_k2_s6) + (rMatrixA_3_7 * rMPC_x_pred_k2_s7) + (rMatrixA_3_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k2_u1) + (rMatrixB_3_2 * rMPC_u_pred_k2_u2) + (rMatrixB_3_3 * rMPC_u_pred_k2_u3) + (rMatrixB_3_4 * rMPC_u_pred_k2_u4) + (rMatrixB_3_5 * rMPC_u_pred_k2_u5) + (rMatrixB_3_6 * rMPC_u_pred_k2_u6) + (rMatrixB_3_7 * rMPC_u_pred_k2_u7) + (rMatrixB_3_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k2_s1) + (rMatrixA_4_2 * rMPC_x_pred_k2_s2) + (rMatrixA_4_3 * rMPC_x_pred_k2_s3) + (rMatrixA_4_4 * rMPC_x_pred_k2_s4) + (rMatrixA_4_5 * rMPC_x_pred_k2_s5) + (rMatrixA_4_6 * rMPC_x_pred_k2_s6) + (rMatrixA_4_7 * rMPC_x_pred_k2_s7) + (rMatrixA_4_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k2_u1) + (rMatrixB_4_2 * rMPC_u_pred_k2_u2) + (rMatrixB_4_3 * rMPC_u_pred_k2_u3) + (rMatrixB_4_4 * rMPC_u_pred_k2_u4) + (rMatrixB_4_5 * rMPC_u_pred_k2_u5) + (rMatrixB_4_6 * rMPC_u_pred_k2_u6) + (rMatrixB_4_7 * rMPC_u_pred_k2_u7) + (rMatrixB_4_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k2_s1) + (rMatrixA_5_2 * rMPC_x_pred_k2_s2) + (rMatrixA_5_3 * rMPC_x_pred_k2_s3) + (rMatrixA_5_4 * rMPC_x_pred_k2_s4) + (rMatrixA_5_5 * rMPC_x_pred_k2_s5) + (rMatrixA_5_6 * rMPC_x_pred_k2_s6) + (rMatrixA_5_7 * rMPC_x_pred_k2_s7) + (rMatrixA_5_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k2_u1) + (rMatrixB_5_2 * rMPC_u_pred_k2_u2) + (rMatrixB_5_3 * rMPC_u_pred_k2_u3) + (rMatrixB_5_4 * rMPC_u_pred_k2_u4) + (rMatrixB_5_5 * rMPC_u_pred_k2_u5) + (rMatrixB_5_6 * rMPC_u_pred_k2_u6) + (rMatrixB_5_7 * rMPC_u_pred_k2_u7) + (rMatrixB_5_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k2_s1) + (rMatrixA_6_2 * rMPC_x_pred_k2_s2) + (rMatrixA_6_3 * rMPC_x_pred_k2_s3) + (rMatrixA_6_4 * rMPC_x_pred_k2_s4) + (rMatrixA_6_5 * rMPC_x_pred_k2_s5) + (rMatrixA_6_6 * rMPC_x_pred_k2_s6) + (rMatrixA_6_7 * rMPC_x_pred_k2_s7) + (rMatrixA_6_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k2_u1) + (rMatrixB_6_2 * rMPC_u_pred_k2_u2) + (rMatrixB_6_3 * rMPC_u_pred_k2_u3) + (rMatrixB_6_4 * rMPC_u_pred_k2_u4) + (rMatrixB_6_5 * rMPC_u_pred_k2_u5) + (rMatrixB_6_6 * rMPC_u_pred_k2_u6) + (rMatrixB_6_7 * rMPC_u_pred_k2_u7) + (rMatrixB_6_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k2_s1) + (rMatrixA_7_2 * rMPC_x_pred_k2_s2) + (rMatrixA_7_3 * rMPC_x_pred_k2_s3) + (rMatrixA_7_4 * rMPC_x_pred_k2_s4) + (rMatrixA_7_5 * rMPC_x_pred_k2_s5) + (rMatrixA_7_6 * rMPC_x_pred_k2_s6) + (rMatrixA_7_7 * rMPC_x_pred_k2_s7) + (rMatrixA_7_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k2_u1) + (rMatrixB_7_2 * rMPC_u_pred_k2_u2) + (rMatrixB_7_3 * rMPC_u_pred_k2_u3) + (rMatrixB_7_4 * rMPC_u_pred_k2_u4) + (rMatrixB_7_5 * rMPC_u_pred_k2_u5) + (rMatrixB_7_6 * rMPC_u_pred_k2_u6) + (rMatrixB_7_7 * rMPC_u_pred_k2_u7) + (rMatrixB_7_8 * rMPC_u_pred_k2_u8));
rMPC_x_pred_k3_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k2_s1) + (rMatrixA_8_2 * rMPC_x_pred_k2_s2) + (rMatrixA_8_3 * rMPC_x_pred_k2_s3) + (rMatrixA_8_4 * rMPC_x_pred_k2_s4) + (rMatrixA_8_5 * rMPC_x_pred_k2_s5) + (rMatrixA_8_6 * rMPC_x_pred_k2_s6) + (rMatrixA_8_7 * rMPC_x_pred_k2_s7) + (rMatrixA_8_8 * rMPC_x_pred_k2_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k2_u1) + (rMatrixB_8_2 * rMPC_u_pred_k2_u2) + (rMatrixB_8_3 * rMPC_u_pred_k2_u3) + (rMatrixB_8_4 * rMPC_u_pred_k2_u4) + (rMatrixB_8_5 * rMPC_u_pred_k2_u5) + (rMatrixB_8_6 * rMPC_u_pred_k2_u6) + (rMatrixB_8_7 * rMPC_u_pred_k2_u7) + (rMatrixB_8_8 * rMPC_u_pred_k2_u8));

(* Stage k=3 -> k=4 State Propagation *)
rMPC_x_pred_k4_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k3_s1) + (rMatrixA_1_2 * rMPC_x_pred_k3_s2) + (rMatrixA_1_3 * rMPC_x_pred_k3_s3) + (rMatrixA_1_4 * rMPC_x_pred_k3_s4) + (rMatrixA_1_5 * rMPC_x_pred_k3_s5) + (rMatrixA_1_6 * rMPC_x_pred_k3_s6) + (rMatrixA_1_7 * rMPC_x_pred_k3_s7) + (rMatrixA_1_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k3_u1) + (rMatrixB_1_2 * rMPC_u_pred_k3_u2) + (rMatrixB_1_3 * rMPC_u_pred_k3_u3) + (rMatrixB_1_4 * rMPC_u_pred_k3_u4) + (rMatrixB_1_5 * rMPC_u_pred_k3_u5) + (rMatrixB_1_6 * rMPC_u_pred_k3_u6) + (rMatrixB_1_7 * rMPC_u_pred_k3_u7) + (rMatrixB_1_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k3_s1) + (rMatrixA_2_2 * rMPC_x_pred_k3_s2) + (rMatrixA_2_3 * rMPC_x_pred_k3_s3) + (rMatrixA_2_4 * rMPC_x_pred_k3_s4) + (rMatrixA_2_5 * rMPC_x_pred_k3_s5) + (rMatrixA_2_6 * rMPC_x_pred_k3_s6) + (rMatrixA_2_7 * rMPC_x_pred_k3_s7) + (rMatrixA_2_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k3_u1) + (rMatrixB_2_2 * rMPC_u_pred_k3_u2) + (rMatrixB_2_3 * rMPC_u_pred_k3_u3) + (rMatrixB_2_4 * rMPC_u_pred_k3_u4) + (rMatrixB_2_5 * rMPC_u_pred_k3_u5) + (rMatrixB_2_6 * rMPC_u_pred_k3_u6) + (rMatrixB_2_7 * rMPC_u_pred_k3_u7) + (rMatrixB_2_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k3_s1) + (rMatrixA_3_2 * rMPC_x_pred_k3_s2) + (rMatrixA_3_3 * rMPC_x_pred_k3_s3) + (rMatrixA_3_4 * rMPC_x_pred_k3_s4) + (rMatrixA_3_5 * rMPC_x_pred_k3_s5) + (rMatrixA_3_6 * rMPC_x_pred_k3_s6) + (rMatrixA_3_7 * rMPC_x_pred_k3_s7) + (rMatrixA_3_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k3_u1) + (rMatrixB_3_2 * rMPC_u_pred_k3_u2) + (rMatrixB_3_3 * rMPC_u_pred_k3_u3) + (rMatrixB_3_4 * rMPC_u_pred_k3_u4) + (rMatrixB_3_5 * rMPC_u_pred_k3_u5) + (rMatrixB_3_6 * rMPC_u_pred_k3_u6) + (rMatrixB_3_7 * rMPC_u_pred_k3_u7) + (rMatrixB_3_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k3_s1) + (rMatrixA_4_2 * rMPC_x_pred_k3_s2) + (rMatrixA_4_3 * rMPC_x_pred_k3_s3) + (rMatrixA_4_4 * rMPC_x_pred_k3_s4) + (rMatrixA_4_5 * rMPC_x_pred_k3_s5) + (rMatrixA_4_6 * rMPC_x_pred_k3_s6) + (rMatrixA_4_7 * rMPC_x_pred_k3_s7) + (rMatrixA_4_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k3_u1) + (rMatrixB_4_2 * rMPC_u_pred_k3_u2) + (rMatrixB_4_3 * rMPC_u_pred_k3_u3) + (rMatrixB_4_4 * rMPC_u_pred_k3_u4) + (rMatrixB_4_5 * rMPC_u_pred_k3_u5) + (rMatrixB_4_6 * rMPC_u_pred_k3_u6) + (rMatrixB_4_7 * rMPC_u_pred_k3_u7) + (rMatrixB_4_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k3_s1) + (rMatrixA_5_2 * rMPC_x_pred_k3_s2) + (rMatrixA_5_3 * rMPC_x_pred_k3_s3) + (rMatrixA_5_4 * rMPC_x_pred_k3_s4) + (rMatrixA_5_5 * rMPC_x_pred_k3_s5) + (rMatrixA_5_6 * rMPC_x_pred_k3_s6) + (rMatrixA_5_7 * rMPC_x_pred_k3_s7) + (rMatrixA_5_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k3_u1) + (rMatrixB_5_2 * rMPC_u_pred_k3_u2) + (rMatrixB_5_3 * rMPC_u_pred_k3_u3) + (rMatrixB_5_4 * rMPC_u_pred_k3_u4) + (rMatrixB_5_5 * rMPC_u_pred_k3_u5) + (rMatrixB_5_6 * rMPC_u_pred_k3_u6) + (rMatrixB_5_7 * rMPC_u_pred_k3_u7) + (rMatrixB_5_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k3_s1) + (rMatrixA_6_2 * rMPC_x_pred_k3_s2) + (rMatrixA_6_3 * rMPC_x_pred_k3_s3) + (rMatrixA_6_4 * rMPC_x_pred_k3_s4) + (rMatrixA_6_5 * rMPC_x_pred_k3_s5) + (rMatrixA_6_6 * rMPC_x_pred_k3_s6) + (rMatrixA_6_7 * rMPC_x_pred_k3_s7) + (rMatrixA_6_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k3_u1) + (rMatrixB_6_2 * rMPC_u_pred_k3_u2) + (rMatrixB_6_3 * rMPC_u_pred_k3_u3) + (rMatrixB_6_4 * rMPC_u_pred_k3_u4) + (rMatrixB_6_5 * rMPC_u_pred_k3_u5) + (rMatrixB_6_6 * rMPC_u_pred_k3_u6) + (rMatrixB_6_7 * rMPC_u_pred_k3_u7) + (rMatrixB_6_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k3_s1) + (rMatrixA_7_2 * rMPC_x_pred_k3_s2) + (rMatrixA_7_3 * rMPC_x_pred_k3_s3) + (rMatrixA_7_4 * rMPC_x_pred_k3_s4) + (rMatrixA_7_5 * rMPC_x_pred_k3_s5) + (rMatrixA_7_6 * rMPC_x_pred_k3_s6) + (rMatrixA_7_7 * rMPC_x_pred_k3_s7) + (rMatrixA_7_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k3_u1) + (rMatrixB_7_2 * rMPC_u_pred_k3_u2) + (rMatrixB_7_3 * rMPC_u_pred_k3_u3) + (rMatrixB_7_4 * rMPC_u_pred_k3_u4) + (rMatrixB_7_5 * rMPC_u_pred_k3_u5) + (rMatrixB_7_6 * rMPC_u_pred_k3_u6) + (rMatrixB_7_7 * rMPC_u_pred_k3_u7) + (rMatrixB_7_8 * rMPC_u_pred_k3_u8));
rMPC_x_pred_k4_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k3_s1) + (rMatrixA_8_2 * rMPC_x_pred_k3_s2) + (rMatrixA_8_3 * rMPC_x_pred_k3_s3) + (rMatrixA_8_4 * rMPC_x_pred_k3_s4) + (rMatrixA_8_5 * rMPC_x_pred_k3_s5) + (rMatrixA_8_6 * rMPC_x_pred_k3_s6) + (rMatrixA_8_7 * rMPC_x_pred_k3_s7) + (rMatrixA_8_8 * rMPC_x_pred_k3_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k3_u1) + (rMatrixB_8_2 * rMPC_u_pred_k3_u2) + (rMatrixB_8_3 * rMPC_u_pred_k3_u3) + (rMatrixB_8_4 * rMPC_u_pred_k3_u4) + (rMatrixB_8_5 * rMPC_u_pred_k3_u5) + (rMatrixB_8_6 * rMPC_u_pred_k3_u6) + (rMatrixB_8_7 * rMPC_u_pred_k3_u7) + (rMatrixB_8_8 * rMPC_u_pred_k3_u8));

(* Stage k=4 -> k=5 State Propagation *)
rMPC_x_pred_k5_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k4_s1) + (rMatrixA_1_2 * rMPC_x_pred_k4_s2) + (rMatrixA_1_3 * rMPC_x_pred_k4_s3) + (rMatrixA_1_4 * rMPC_x_pred_k4_s4) + (rMatrixA_1_5 * rMPC_x_pred_k4_s5) + (rMatrixA_1_6 * rMPC_x_pred_k4_s6) + (rMatrixA_1_7 * rMPC_x_pred_k4_s7) + (rMatrixA_1_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k4_u1) + (rMatrixB_1_2 * rMPC_u_pred_k4_u2) + (rMatrixB_1_3 * rMPC_u_pred_k4_u3) + (rMatrixB_1_4 * rMPC_u_pred_k4_u4) + (rMatrixB_1_5 * rMPC_u_pred_k4_u5) + (rMatrixB_1_6 * rMPC_u_pred_k4_u6) + (rMatrixB_1_7 * rMPC_u_pred_k4_u7) + (rMatrixB_1_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k4_s1) + (rMatrixA_2_2 * rMPC_x_pred_k4_s2) + (rMatrixA_2_3 * rMPC_x_pred_k4_s3) + (rMatrixA_2_4 * rMPC_x_pred_k4_s4) + (rMatrixA_2_5 * rMPC_x_pred_k4_s5) + (rMatrixA_2_6 * rMPC_x_pred_k4_s6) + (rMatrixA_2_7 * rMPC_x_pred_k4_s7) + (rMatrixA_2_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k4_u1) + (rMatrixB_2_2 * rMPC_u_pred_k4_u2) + (rMatrixB_2_3 * rMPC_u_pred_k4_u3) + (rMatrixB_2_4 * rMPC_u_pred_k4_u4) + (rMatrixB_2_5 * rMPC_u_pred_k4_u5) + (rMatrixB_2_6 * rMPC_u_pred_k4_u6) + (rMatrixB_2_7 * rMPC_u_pred_k4_u7) + (rMatrixB_2_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k4_s1) + (rMatrixA_3_2 * rMPC_x_pred_k4_s2) + (rMatrixA_3_3 * rMPC_x_pred_k4_s3) + (rMatrixA_3_4 * rMPC_x_pred_k4_s4) + (rMatrixA_3_5 * rMPC_x_pred_k4_s5) + (rMatrixA_3_6 * rMPC_x_pred_k4_s6) + (rMatrixA_3_7 * rMPC_x_pred_k4_s7) + (rMatrixA_3_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k4_u1) + (rMatrixB_3_2 * rMPC_u_pred_k4_u2) + (rMatrixB_3_3 * rMPC_u_pred_k4_u3) + (rMatrixB_3_4 * rMPC_u_pred_k4_u4) + (rMatrixB_3_5 * rMPC_u_pred_k4_u5) + (rMatrixB_3_6 * rMPC_u_pred_k4_u6) + (rMatrixB_3_7 * rMPC_u_pred_k4_u7) + (rMatrixB_3_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k4_s1) + (rMatrixA_4_2 * rMPC_x_pred_k4_s2) + (rMatrixA_4_3 * rMPC_x_pred_k4_s3) + (rMatrixA_4_4 * rMPC_x_pred_k4_s4) + (rMatrixA_4_5 * rMPC_x_pred_k4_s5) + (rMatrixA_4_6 * rMPC_x_pred_k4_s6) + (rMatrixA_4_7 * rMPC_x_pred_k4_s7) + (rMatrixA_4_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k4_u1) + (rMatrixB_4_2 * rMPC_u_pred_k4_u2) + (rMatrixB_4_3 * rMPC_u_pred_k4_u3) + (rMatrixB_4_4 * rMPC_u_pred_k4_u4) + (rMatrixB_4_5 * rMPC_u_pred_k4_u5) + (rMatrixB_4_6 * rMPC_u_pred_k4_u6) + (rMatrixB_4_7 * rMPC_u_pred_k4_u7) + (rMatrixB_4_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k4_s1) + (rMatrixA_5_2 * rMPC_x_pred_k4_s2) + (rMatrixA_5_3 * rMPC_x_pred_k4_s3) + (rMatrixA_5_4 * rMPC_x_pred_k4_s4) + (rMatrixA_5_5 * rMPC_x_pred_k4_s5) + (rMatrixA_5_6 * rMPC_x_pred_k4_s6) + (rMatrixA_5_7 * rMPC_x_pred_k4_s7) + (rMatrixA_5_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k4_u1) + (rMatrixB_5_2 * rMPC_u_pred_k4_u2) + (rMatrixB_5_3 * rMPC_u_pred_k4_u3) + (rMatrixB_5_4 * rMPC_u_pred_k4_u4) + (rMatrixB_5_5 * rMPC_u_pred_k4_u5) + (rMatrixB_5_6 * rMPC_u_pred_k4_u6) + (rMatrixB_5_7 * rMPC_u_pred_k4_u7) + (rMatrixB_5_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k4_s1) + (rMatrixA_6_2 * rMPC_x_pred_k4_s2) + (rMatrixA_6_3 * rMPC_x_pred_k4_s3) + (rMatrixA_6_4 * rMPC_x_pred_k4_s4) + (rMatrixA_6_5 * rMPC_x_pred_k4_s5) + (rMatrixA_6_6 * rMPC_x_pred_k4_s6) + (rMatrixA_6_7 * rMPC_x_pred_k4_s7) + (rMatrixA_6_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k4_u1) + (rMatrixB_6_2 * rMPC_u_pred_k4_u2) + (rMatrixB_6_3 * rMPC_u_pred_k4_u3) + (rMatrixB_6_4 * rMPC_u_pred_k4_u4) + (rMatrixB_6_5 * rMPC_u_pred_k4_u5) + (rMatrixB_6_6 * rMPC_u_pred_k4_u6) + (rMatrixB_6_7 * rMPC_u_pred_k4_u7) + (rMatrixB_6_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k4_s1) + (rMatrixA_7_2 * rMPC_x_pred_k4_s2) + (rMatrixA_7_3 * rMPC_x_pred_k4_s3) + (rMatrixA_7_4 * rMPC_x_pred_k4_s4) + (rMatrixA_7_5 * rMPC_x_pred_k4_s5) + (rMatrixA_7_6 * rMPC_x_pred_k4_s6) + (rMatrixA_7_7 * rMPC_x_pred_k4_s7) + (rMatrixA_7_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k4_u1) + (rMatrixB_7_2 * rMPC_u_pred_k4_u2) + (rMatrixB_7_3 * rMPC_u_pred_k4_u3) + (rMatrixB_7_4 * rMPC_u_pred_k4_u4) + (rMatrixB_7_5 * rMPC_u_pred_k4_u5) + (rMatrixB_7_6 * rMPC_u_pred_k4_u6) + (rMatrixB_7_7 * rMPC_u_pred_k4_u7) + (rMatrixB_7_8 * rMPC_u_pred_k4_u8));
rMPC_x_pred_k5_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k4_s1) + (rMatrixA_8_2 * rMPC_x_pred_k4_s2) + (rMatrixA_8_3 * rMPC_x_pred_k4_s3) + (rMatrixA_8_4 * rMPC_x_pred_k4_s4) + (rMatrixA_8_5 * rMPC_x_pred_k4_s5) + (rMatrixA_8_6 * rMPC_x_pred_k4_s6) + (rMatrixA_8_7 * rMPC_x_pred_k4_s7) + (rMatrixA_8_8 * rMPC_x_pred_k4_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k4_u1) + (rMatrixB_8_2 * rMPC_u_pred_k4_u2) + (rMatrixB_8_3 * rMPC_u_pred_k4_u3) + (rMatrixB_8_4 * rMPC_u_pred_k4_u4) + (rMatrixB_8_5 * rMPC_u_pred_k4_u5) + (rMatrixB_8_6 * rMPC_u_pred_k4_u6) + (rMatrixB_8_7 * rMPC_u_pred_k4_u7) + (rMatrixB_8_8 * rMPC_u_pred_k4_u8));

(* Stage k=5 -> k=6 State Propagation *)
rMPC_x_pred_k6_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k5_s1) + (rMatrixA_1_2 * rMPC_x_pred_k5_s2) + (rMatrixA_1_3 * rMPC_x_pred_k5_s3) + (rMatrixA_1_4 * rMPC_x_pred_k5_s4) + (rMatrixA_1_5 * rMPC_x_pred_k5_s5) + (rMatrixA_1_6 * rMPC_x_pred_k5_s6) + (rMatrixA_1_7 * rMPC_x_pred_k5_s7) + (rMatrixA_1_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k5_u1) + (rMatrixB_1_2 * rMPC_u_pred_k5_u2) + (rMatrixB_1_3 * rMPC_u_pred_k5_u3) + (rMatrixB_1_4 * rMPC_u_pred_k5_u4) + (rMatrixB_1_5 * rMPC_u_pred_k5_u5) + (rMatrixB_1_6 * rMPC_u_pred_k5_u6) + (rMatrixB_1_7 * rMPC_u_pred_k5_u7) + (rMatrixB_1_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k5_s1) + (rMatrixA_2_2 * rMPC_x_pred_k5_s2) + (rMatrixA_2_3 * rMPC_x_pred_k5_s3) + (rMatrixA_2_4 * rMPC_x_pred_k5_s4) + (rMatrixA_2_5 * rMPC_x_pred_k5_s5) + (rMatrixA_2_6 * rMPC_x_pred_k5_s6) + (rMatrixA_2_7 * rMPC_x_pred_k5_s7) + (rMatrixA_2_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k5_u1) + (rMatrixB_2_2 * rMPC_u_pred_k5_u2) + (rMatrixB_2_3 * rMPC_u_pred_k5_u3) + (rMatrixB_2_4 * rMPC_u_pred_k5_u4) + (rMatrixB_2_5 * rMPC_u_pred_k5_u5) + (rMatrixB_2_6 * rMPC_u_pred_k5_u6) + (rMatrixB_2_7 * rMPC_u_pred_k5_u7) + (rMatrixB_2_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k5_s1) + (rMatrixA_3_2 * rMPC_x_pred_k5_s2) + (rMatrixA_3_3 * rMPC_x_pred_k5_s3) + (rMatrixA_3_4 * rMPC_x_pred_k5_s4) + (rMatrixA_3_5 * rMPC_x_pred_k5_s5) + (rMatrixA_3_6 * rMPC_x_pred_k5_s6) + (rMatrixA_3_7 * rMPC_x_pred_k5_s7) + (rMatrixA_3_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k5_u1) + (rMatrixB_3_2 * rMPC_u_pred_k5_u2) + (rMatrixB_3_3 * rMPC_u_pred_k5_u3) + (rMatrixB_3_4 * rMPC_u_pred_k5_u4) + (rMatrixB_3_5 * rMPC_u_pred_k5_u5) + (rMatrixB_3_6 * rMPC_u_pred_k5_u6) + (rMatrixB_3_7 * rMPC_u_pred_k5_u7) + (rMatrixB_3_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k5_s1) + (rMatrixA_4_2 * rMPC_x_pred_k5_s2) + (rMatrixA_4_3 * rMPC_x_pred_k5_s3) + (rMatrixA_4_4 * rMPC_x_pred_k5_s4) + (rMatrixA_4_5 * rMPC_x_pred_k5_s5) + (rMatrixA_4_6 * rMPC_x_pred_k5_s6) + (rMatrixA_4_7 * rMPC_x_pred_k5_s7) + (rMatrixA_4_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k5_u1) + (rMatrixB_4_2 * rMPC_u_pred_k5_u2) + (rMatrixB_4_3 * rMPC_u_pred_k5_u3) + (rMatrixB_4_4 * rMPC_u_pred_k5_u4) + (rMatrixB_4_5 * rMPC_u_pred_k5_u5) + (rMatrixB_4_6 * rMPC_u_pred_k5_u6) + (rMatrixB_4_7 * rMPC_u_pred_k5_u7) + (rMatrixB_4_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k5_s1) + (rMatrixA_5_2 * rMPC_x_pred_k5_s2) + (rMatrixA_5_3 * rMPC_x_pred_k5_s3) + (rMatrixA_5_4 * rMPC_x_pred_k5_s4) + (rMatrixA_5_5 * rMPC_x_pred_k5_s5) + (rMatrixA_5_6 * rMPC_x_pred_k5_s6) + (rMatrixA_5_7 * rMPC_x_pred_k5_s7) + (rMatrixA_5_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k5_u1) + (rMatrixB_5_2 * rMPC_u_pred_k5_u2) + (rMatrixB_5_3 * rMPC_u_pred_k5_u3) + (rMatrixB_5_4 * rMPC_u_pred_k5_u4) + (rMatrixB_5_5 * rMPC_u_pred_k5_u5) + (rMatrixB_5_6 * rMPC_u_pred_k5_u6) + (rMatrixB_5_7 * rMPC_u_pred_k5_u7) + (rMatrixB_5_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k5_s1) + (rMatrixA_6_2 * rMPC_x_pred_k5_s2) + (rMatrixA_6_3 * rMPC_x_pred_k5_s3) + (rMatrixA_6_4 * rMPC_x_pred_k5_s4) + (rMatrixA_6_5 * rMPC_x_pred_k5_s5) + (rMatrixA_6_6 * rMPC_x_pred_k5_s6) + (rMatrixA_6_7 * rMPC_x_pred_k5_s7) + (rMatrixA_6_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k5_u1) + (rMatrixB_6_2 * rMPC_u_pred_k5_u2) + (rMatrixB_6_3 * rMPC_u_pred_k5_u3) + (rMatrixB_6_4 * rMPC_u_pred_k5_u4) + (rMatrixB_6_5 * rMPC_u_pred_k5_u5) + (rMatrixB_6_6 * rMPC_u_pred_k5_u6) + (rMatrixB_6_7 * rMPC_u_pred_k5_u7) + (rMatrixB_6_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k5_s1) + (rMatrixA_7_2 * rMPC_x_pred_k5_s2) + (rMatrixA_7_3 * rMPC_x_pred_k5_s3) + (rMatrixA_7_4 * rMPC_x_pred_k5_s4) + (rMatrixA_7_5 * rMPC_x_pred_k5_s5) + (rMatrixA_7_6 * rMPC_x_pred_k5_s6) + (rMatrixA_7_7 * rMPC_x_pred_k5_s7) + (rMatrixA_7_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k5_u1) + (rMatrixB_7_2 * rMPC_u_pred_k5_u2) + (rMatrixB_7_3 * rMPC_u_pred_k5_u3) + (rMatrixB_7_4 * rMPC_u_pred_k5_u4) + (rMatrixB_7_5 * rMPC_u_pred_k5_u5) + (rMatrixB_7_6 * rMPC_u_pred_k5_u6) + (rMatrixB_7_7 * rMPC_u_pred_k5_u7) + (rMatrixB_7_8 * rMPC_u_pred_k5_u8));
rMPC_x_pred_k6_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k5_s1) + (rMatrixA_8_2 * rMPC_x_pred_k5_s2) + (rMatrixA_8_3 * rMPC_x_pred_k5_s3) + (rMatrixA_8_4 * rMPC_x_pred_k5_s4) + (rMatrixA_8_5 * rMPC_x_pred_k5_s5) + (rMatrixA_8_6 * rMPC_x_pred_k5_s6) + (rMatrixA_8_7 * rMPC_x_pred_k5_s7) + (rMatrixA_8_8 * rMPC_x_pred_k5_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k5_u1) + (rMatrixB_8_2 * rMPC_u_pred_k5_u2) + (rMatrixB_8_3 * rMPC_u_pred_k5_u3) + (rMatrixB_8_4 * rMPC_u_pred_k5_u4) + (rMatrixB_8_5 * rMPC_u_pred_k5_u5) + (rMatrixB_8_6 * rMPC_u_pred_k5_u6) + (rMatrixB_8_7 * rMPC_u_pred_k5_u7) + (rMatrixB_8_8 * rMPC_u_pred_k5_u8));

(* Stage k=6 -> k=7 State Propagation *)
rMPC_x_pred_k7_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k6_s1) + (rMatrixA_1_2 * rMPC_x_pred_k6_s2) + (rMatrixA_1_3 * rMPC_x_pred_k6_s3) + (rMatrixA_1_4 * rMPC_x_pred_k6_s4) + (rMatrixA_1_5 * rMPC_x_pred_k6_s5) + (rMatrixA_1_6 * rMPC_x_pred_k6_s6) + (rMatrixA_1_7 * rMPC_x_pred_k6_s7) + (rMatrixA_1_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k6_u1) + (rMatrixB_1_2 * rMPC_u_pred_k6_u2) + (rMatrixB_1_3 * rMPC_u_pred_k6_u3) + (rMatrixB_1_4 * rMPC_u_pred_k6_u4) + (rMatrixB_1_5 * rMPC_u_pred_k6_u5) + (rMatrixB_1_6 * rMPC_u_pred_k6_u6) + (rMatrixB_1_7 * rMPC_u_pred_k6_u7) + (rMatrixB_1_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k6_s1) + (rMatrixA_2_2 * rMPC_x_pred_k6_s2) + (rMatrixA_2_3 * rMPC_x_pred_k6_s3) + (rMatrixA_2_4 * rMPC_x_pred_k6_s4) + (rMatrixA_2_5 * rMPC_x_pred_k6_s5) + (rMatrixA_2_6 * rMPC_x_pred_k6_s6) + (rMatrixA_2_7 * rMPC_x_pred_k6_s7) + (rMatrixA_2_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k6_u1) + (rMatrixB_2_2 * rMPC_u_pred_k6_u2) + (rMatrixB_2_3 * rMPC_u_pred_k6_u3) + (rMatrixB_2_4 * rMPC_u_pred_k6_u4) + (rMatrixB_2_5 * rMPC_u_pred_k6_u5) + (rMatrixB_2_6 * rMPC_u_pred_k6_u6) + (rMatrixB_2_7 * rMPC_u_pred_k6_u7) + (rMatrixB_2_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k6_s1) + (rMatrixA_3_2 * rMPC_x_pred_k6_s2) + (rMatrixA_3_3 * rMPC_x_pred_k6_s3) + (rMatrixA_3_4 * rMPC_x_pred_k6_s4) + (rMatrixA_3_5 * rMPC_x_pred_k6_s5) + (rMatrixA_3_6 * rMPC_x_pred_k6_s6) + (rMatrixA_3_7 * rMPC_x_pred_k6_s7) + (rMatrixA_3_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k6_u1) + (rMatrixB_3_2 * rMPC_u_pred_k6_u2) + (rMatrixB_3_3 * rMPC_u_pred_k6_u3) + (rMatrixB_3_4 * rMPC_u_pred_k6_u4) + (rMatrixB_3_5 * rMPC_u_pred_k6_u5) + (rMatrixB_3_6 * rMPC_u_pred_k6_u6) + (rMatrixB_3_7 * rMPC_u_pred_k6_u7) + (rMatrixB_3_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k6_s1) + (rMatrixA_4_2 * rMPC_x_pred_k6_s2) + (rMatrixA_4_3 * rMPC_x_pred_k6_s3) + (rMatrixA_4_4 * rMPC_x_pred_k6_s4) + (rMatrixA_4_5 * rMPC_x_pred_k6_s5) + (rMatrixA_4_6 * rMPC_x_pred_k6_s6) + (rMatrixA_4_7 * rMPC_x_pred_k6_s7) + (rMatrixA_4_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k6_u1) + (rMatrixB_4_2 * rMPC_u_pred_k6_u2) + (rMatrixB_4_3 * rMPC_u_pred_k6_u3) + (rMatrixB_4_4 * rMPC_u_pred_k6_u4) + (rMatrixB_4_5 * rMPC_u_pred_k6_u5) + (rMatrixB_4_6 * rMPC_u_pred_k6_u6) + (rMatrixB_4_7 * rMPC_u_pred_k6_u7) + (rMatrixB_4_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k6_s1) + (rMatrixA_5_2 * rMPC_x_pred_k6_s2) + (rMatrixA_5_3 * rMPC_x_pred_k6_s3) + (rMatrixA_5_4 * rMPC_x_pred_k6_s4) + (rMatrixA_5_5 * rMPC_x_pred_k6_s5) + (rMatrixA_5_6 * rMPC_x_pred_k6_s6) + (rMatrixA_5_7 * rMPC_x_pred_k6_s7) + (rMatrixA_5_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k6_u1) + (rMatrixB_5_2 * rMPC_u_pred_k6_u2) + (rMatrixB_5_3 * rMPC_u_pred_k6_u3) + (rMatrixB_5_4 * rMPC_u_pred_k6_u4) + (rMatrixB_5_5 * rMPC_u_pred_k6_u5) + (rMatrixB_5_6 * rMPC_u_pred_k6_u6) + (rMatrixB_5_7 * rMPC_u_pred_k6_u7) + (rMatrixB_5_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k6_s1) + (rMatrixA_6_2 * rMPC_x_pred_k6_s2) + (rMatrixA_6_3 * rMPC_x_pred_k6_s3) + (rMatrixA_6_4 * rMPC_x_pred_k6_s4) + (rMatrixA_6_5 * rMPC_x_pred_k6_s5) + (rMatrixA_6_6 * rMPC_x_pred_k6_s6) + (rMatrixA_6_7 * rMPC_x_pred_k6_s7) + (rMatrixA_6_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k6_u1) + (rMatrixB_6_2 * rMPC_u_pred_k6_u2) + (rMatrixB_6_3 * rMPC_u_pred_k6_u3) + (rMatrixB_6_4 * rMPC_u_pred_k6_u4) + (rMatrixB_6_5 * rMPC_u_pred_k6_u5) + (rMatrixB_6_6 * rMPC_u_pred_k6_u6) + (rMatrixB_6_7 * rMPC_u_pred_k6_u7) + (rMatrixB_6_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k6_s1) + (rMatrixA_7_2 * rMPC_x_pred_k6_s2) + (rMatrixA_7_3 * rMPC_x_pred_k6_s3) + (rMatrixA_7_4 * rMPC_x_pred_k6_s4) + (rMatrixA_7_5 * rMPC_x_pred_k6_s5) + (rMatrixA_7_6 * rMPC_x_pred_k6_s6) + (rMatrixA_7_7 * rMPC_x_pred_k6_s7) + (rMatrixA_7_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k6_u1) + (rMatrixB_7_2 * rMPC_u_pred_k6_u2) + (rMatrixB_7_3 * rMPC_u_pred_k6_u3) + (rMatrixB_7_4 * rMPC_u_pred_k6_u4) + (rMatrixB_7_5 * rMPC_u_pred_k6_u5) + (rMatrixB_7_6 * rMPC_u_pred_k6_u6) + (rMatrixB_7_7 * rMPC_u_pred_k6_u7) + (rMatrixB_7_8 * rMPC_u_pred_k6_u8));
rMPC_x_pred_k7_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k6_s1) + (rMatrixA_8_2 * rMPC_x_pred_k6_s2) + (rMatrixA_8_3 * rMPC_x_pred_k6_s3) + (rMatrixA_8_4 * rMPC_x_pred_k6_s4) + (rMatrixA_8_5 * rMPC_x_pred_k6_s5) + (rMatrixA_8_6 * rMPC_x_pred_k6_s6) + (rMatrixA_8_7 * rMPC_x_pred_k6_s7) + (rMatrixA_8_8 * rMPC_x_pred_k6_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k6_u1) + (rMatrixB_8_2 * rMPC_u_pred_k6_u2) + (rMatrixB_8_3 * rMPC_u_pred_k6_u3) + (rMatrixB_8_4 * rMPC_u_pred_k6_u4) + (rMatrixB_8_5 * rMPC_u_pred_k6_u5) + (rMatrixB_8_6 * rMPC_u_pred_k6_u6) + (rMatrixB_8_7 * rMPC_u_pred_k6_u7) + (rMatrixB_8_8 * rMPC_u_pred_k6_u8));

(* Stage k=7 -> k=8 State Propagation *)
rMPC_x_pred_k8_s1 := ((rMatrixA_1_1 * rMPC_x_pred_k7_s1) + (rMatrixA_1_2 * rMPC_x_pred_k7_s2) + (rMatrixA_1_3 * rMPC_x_pred_k7_s3) + (rMatrixA_1_4 * rMPC_x_pred_k7_s4) + (rMatrixA_1_5 * rMPC_x_pred_k7_s5) + (rMatrixA_1_6 * rMPC_x_pred_k7_s6) + (rMatrixA_1_7 * rMPC_x_pred_k7_s7) + (rMatrixA_1_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_1_1 * rMPC_u_pred_k7_u1) + (rMatrixB_1_2 * rMPC_u_pred_k7_u2) + (rMatrixB_1_3 * rMPC_u_pred_k7_u3) + (rMatrixB_1_4 * rMPC_u_pred_k7_u4) + (rMatrixB_1_5 * rMPC_u_pred_k7_u5) + (rMatrixB_1_6 * rMPC_u_pred_k7_u6) + (rMatrixB_1_7 * rMPC_u_pred_k7_u7) + (rMatrixB_1_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s2 := ((rMatrixA_2_1 * rMPC_x_pred_k7_s1) + (rMatrixA_2_2 * rMPC_x_pred_k7_s2) + (rMatrixA_2_3 * rMPC_x_pred_k7_s3) + (rMatrixA_2_4 * rMPC_x_pred_k7_s4) + (rMatrixA_2_5 * rMPC_x_pred_k7_s5) + (rMatrixA_2_6 * rMPC_x_pred_k7_s6) + (rMatrixA_2_7 * rMPC_x_pred_k7_s7) + (rMatrixA_2_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_2_1 * rMPC_u_pred_k7_u1) + (rMatrixB_2_2 * rMPC_u_pred_k7_u2) + (rMatrixB_2_3 * rMPC_u_pred_k7_u3) + (rMatrixB_2_4 * rMPC_u_pred_k7_u4) + (rMatrixB_2_5 * rMPC_u_pred_k7_u5) + (rMatrixB_2_6 * rMPC_u_pred_k7_u6) + (rMatrixB_2_7 * rMPC_u_pred_k7_u7) + (rMatrixB_2_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s3 := ((rMatrixA_3_1 * rMPC_x_pred_k7_s1) + (rMatrixA_3_2 * rMPC_x_pred_k7_s2) + (rMatrixA_3_3 * rMPC_x_pred_k7_s3) + (rMatrixA_3_4 * rMPC_x_pred_k7_s4) + (rMatrixA_3_5 * rMPC_x_pred_k7_s5) + (rMatrixA_3_6 * rMPC_x_pred_k7_s6) + (rMatrixA_3_7 * rMPC_x_pred_k7_s7) + (rMatrixA_3_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_3_1 * rMPC_u_pred_k7_u1) + (rMatrixB_3_2 * rMPC_u_pred_k7_u2) + (rMatrixB_3_3 * rMPC_u_pred_k7_u3) + (rMatrixB_3_4 * rMPC_u_pred_k7_u4) + (rMatrixB_3_5 * rMPC_u_pred_k7_u5) + (rMatrixB_3_6 * rMPC_u_pred_k7_u6) + (rMatrixB_3_7 * rMPC_u_pred_k7_u7) + (rMatrixB_3_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s4 := ((rMatrixA_4_1 * rMPC_x_pred_k7_s1) + (rMatrixA_4_2 * rMPC_x_pred_k7_s2) + (rMatrixA_4_3 * rMPC_x_pred_k7_s3) + (rMatrixA_4_4 * rMPC_x_pred_k7_s4) + (rMatrixA_4_5 * rMPC_x_pred_k7_s5) + (rMatrixA_4_6 * rMPC_x_pred_k7_s6) + (rMatrixA_4_7 * rMPC_x_pred_k7_s7) + (rMatrixA_4_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_4_1 * rMPC_u_pred_k7_u1) + (rMatrixB_4_2 * rMPC_u_pred_k7_u2) + (rMatrixB_4_3 * rMPC_u_pred_k7_u3) + (rMatrixB_4_4 * rMPC_u_pred_k7_u4) + (rMatrixB_4_5 * rMPC_u_pred_k7_u5) + (rMatrixB_4_6 * rMPC_u_pred_k7_u6) + (rMatrixB_4_7 * rMPC_u_pred_k7_u7) + (rMatrixB_4_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s5 := ((rMatrixA_5_1 * rMPC_x_pred_k7_s1) + (rMatrixA_5_2 * rMPC_x_pred_k7_s2) + (rMatrixA_5_3 * rMPC_x_pred_k7_s3) + (rMatrixA_5_4 * rMPC_x_pred_k7_s4) + (rMatrixA_5_5 * rMPC_x_pred_k7_s5) + (rMatrixA_5_6 * rMPC_x_pred_k7_s6) + (rMatrixA_5_7 * rMPC_x_pred_k7_s7) + (rMatrixA_5_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_5_1 * rMPC_u_pred_k7_u1) + (rMatrixB_5_2 * rMPC_u_pred_k7_u2) + (rMatrixB_5_3 * rMPC_u_pred_k7_u3) + (rMatrixB_5_4 * rMPC_u_pred_k7_u4) + (rMatrixB_5_5 * rMPC_u_pred_k7_u5) + (rMatrixB_5_6 * rMPC_u_pred_k7_u6) + (rMatrixB_5_7 * rMPC_u_pred_k7_u7) + (rMatrixB_5_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s6 := ((rMatrixA_6_1 * rMPC_x_pred_k7_s1) + (rMatrixA_6_2 * rMPC_x_pred_k7_s2) + (rMatrixA_6_3 * rMPC_x_pred_k7_s3) + (rMatrixA_6_4 * rMPC_x_pred_k7_s4) + (rMatrixA_6_5 * rMPC_x_pred_k7_s5) + (rMatrixA_6_6 * rMPC_x_pred_k7_s6) + (rMatrixA_6_7 * rMPC_x_pred_k7_s7) + (rMatrixA_6_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_6_1 * rMPC_u_pred_k7_u1) + (rMatrixB_6_2 * rMPC_u_pred_k7_u2) + (rMatrixB_6_3 * rMPC_u_pred_k7_u3) + (rMatrixB_6_4 * rMPC_u_pred_k7_u4) + (rMatrixB_6_5 * rMPC_u_pred_k7_u5) + (rMatrixB_6_6 * rMPC_u_pred_k7_u6) + (rMatrixB_6_7 * rMPC_u_pred_k7_u7) + (rMatrixB_6_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s7 := ((rMatrixA_7_1 * rMPC_x_pred_k7_s1) + (rMatrixA_7_2 * rMPC_x_pred_k7_s2) + (rMatrixA_7_3 * rMPC_x_pred_k7_s3) + (rMatrixA_7_4 * rMPC_x_pred_k7_s4) + (rMatrixA_7_5 * rMPC_x_pred_k7_s5) + (rMatrixA_7_6 * rMPC_x_pred_k7_s6) + (rMatrixA_7_7 * rMPC_x_pred_k7_s7) + (rMatrixA_7_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_7_1 * rMPC_u_pred_k7_u1) + (rMatrixB_7_2 * rMPC_u_pred_k7_u2) + (rMatrixB_7_3 * rMPC_u_pred_k7_u3) + (rMatrixB_7_4 * rMPC_u_pred_k7_u4) + (rMatrixB_7_5 * rMPC_u_pred_k7_u5) + (rMatrixB_7_6 * rMPC_u_pred_k7_u6) + (rMatrixB_7_7 * rMPC_u_pred_k7_u7) + (rMatrixB_7_8 * rMPC_u_pred_k7_u8));
rMPC_x_pred_k8_s8 := ((rMatrixA_8_1 * rMPC_x_pred_k7_s1) + (rMatrixA_8_2 * rMPC_x_pred_k7_s2) + (rMatrixA_8_3 * rMPC_x_pred_k7_s3) + (rMatrixA_8_4 * rMPC_x_pred_k7_s4) + (rMatrixA_8_5 * rMPC_x_pred_k7_s5) + (rMatrixA_8_6 * rMPC_x_pred_k7_s6) + (rMatrixA_8_7 * rMPC_x_pred_k7_s7) + (rMatrixA_8_8 * rMPC_x_pred_k7_s8)) + ((rMatrixB_8_1 * rMPC_u_pred_k7_u1) + (rMatrixB_8_2 * rMPC_u_pred_k7_u2) + (rMatrixB_8_3 * rMPC_u_pred_k7_u3) + (rMatrixB_8_4 * rMPC_u_pred_k7_u4) + (rMatrixB_8_5 * rMPC_u_pred_k7_u5) + (rMatrixB_8_6 * rMPC_u_pred_k7_u6) + (rMatrixB_8_7 * rMPC_u_pred_k7_u7) + (rMatrixB_8_8 * rMPC_u_pred_k7_u8));

(* Backward Adjoint Costate Vector Recursion lambda[8..0] *)
(* Terminal Costate Initialization at k=8: lambda[8] = 2 * P * e_x[8] *)
rMPC_lambda_k8_s1 := 2.0 * rWeightP_1 * rMPC_x_pred_k8_s1;
rMPC_lambda_k8_s2 := 2.0 * rWeightP_2 * rMPC_x_pred_k8_s2;
rMPC_lambda_k8_s3 := 2.0 * rWeightP_3 * rMPC_x_pred_k8_s3;
rMPC_lambda_k8_s4 := 2.0 * rWeightP_4 * rMPC_x_pred_k8_s4;
rMPC_lambda_k8_s5 := 2.0 * rWeightP_5 * rMPC_x_pred_k8_s5;
rMPC_lambda_k8_s6 := 2.0 * rWeightP_6 * rMPC_x_pred_k8_s6;
rMPC_lambda_k8_s7 := 2.0 * rWeightP_7 * rMPC_x_pred_k8_s7;
rMPC_lambda_k8_s8 := 2.0 * rWeightP_8 * rMPC_x_pred_k8_s8;

(* Backward Costate Recursion Stage k=7: lambda[7] = A^T * lambda[8] + 2 * Q * e_x[7] *)
rMPC_lambda_k7_s1 := ((rMatrixA_1_1 * rMPC_lambda_k8_s1) + (rMatrixA_2_1 * rMPC_lambda_k8_s2) + (rMatrixA_3_1 * rMPC_lambda_k8_s3) + (rMatrixA_4_1 * rMPC_lambda_k8_s4) + (rMatrixA_5_1 * rMPC_lambda_k8_s5) + (rMatrixA_6_1 * rMPC_lambda_k8_s6) + (rMatrixA_7_1 * rMPC_lambda_k8_s7) + (rMatrixA_8_1 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k7_s1);
rMPC_lambda_k7_s2 := ((rMatrixA_1_2 * rMPC_lambda_k8_s1) + (rMatrixA_2_2 * rMPC_lambda_k8_s2) + (rMatrixA_3_2 * rMPC_lambda_k8_s3) + (rMatrixA_4_2 * rMPC_lambda_k8_s4) + (rMatrixA_5_2 * rMPC_lambda_k8_s5) + (rMatrixA_6_2 * rMPC_lambda_k8_s6) + (rMatrixA_7_2 * rMPC_lambda_k8_s7) + (rMatrixA_8_2 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k7_s2);
rMPC_lambda_k7_s3 := ((rMatrixA_1_3 * rMPC_lambda_k8_s1) + (rMatrixA_2_3 * rMPC_lambda_k8_s2) + (rMatrixA_3_3 * rMPC_lambda_k8_s3) + (rMatrixA_4_3 * rMPC_lambda_k8_s4) + (rMatrixA_5_3 * rMPC_lambda_k8_s5) + (rMatrixA_6_3 * rMPC_lambda_k8_s6) + (rMatrixA_7_3 * rMPC_lambda_k8_s7) + (rMatrixA_8_3 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k7_s3);
rMPC_lambda_k7_s4 := ((rMatrixA_1_4 * rMPC_lambda_k8_s1) + (rMatrixA_2_4 * rMPC_lambda_k8_s2) + (rMatrixA_3_4 * rMPC_lambda_k8_s3) + (rMatrixA_4_4 * rMPC_lambda_k8_s4) + (rMatrixA_5_4 * rMPC_lambda_k8_s5) + (rMatrixA_6_4 * rMPC_lambda_k8_s6) + (rMatrixA_7_4 * rMPC_lambda_k8_s7) + (rMatrixA_8_4 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k7_s4);
rMPC_lambda_k7_s5 := ((rMatrixA_1_5 * rMPC_lambda_k8_s1) + (rMatrixA_2_5 * rMPC_lambda_k8_s2) + (rMatrixA_3_5 * rMPC_lambda_k8_s3) + (rMatrixA_4_5 * rMPC_lambda_k8_s4) + (rMatrixA_5_5 * rMPC_lambda_k8_s5) + (rMatrixA_6_5 * rMPC_lambda_k8_s6) + (rMatrixA_7_5 * rMPC_lambda_k8_s7) + (rMatrixA_8_5 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k7_s5);
rMPC_lambda_k7_s6 := ((rMatrixA_1_6 * rMPC_lambda_k8_s1) + (rMatrixA_2_6 * rMPC_lambda_k8_s2) + (rMatrixA_3_6 * rMPC_lambda_k8_s3) + (rMatrixA_4_6 * rMPC_lambda_k8_s4) + (rMatrixA_5_6 * rMPC_lambda_k8_s5) + (rMatrixA_6_6 * rMPC_lambda_k8_s6) + (rMatrixA_7_6 * rMPC_lambda_k8_s7) + (rMatrixA_8_6 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k7_s6);
rMPC_lambda_k7_s7 := ((rMatrixA_1_7 * rMPC_lambda_k8_s1) + (rMatrixA_2_7 * rMPC_lambda_k8_s2) + (rMatrixA_3_7 * rMPC_lambda_k8_s3) + (rMatrixA_4_7 * rMPC_lambda_k8_s4) + (rMatrixA_5_7 * rMPC_lambda_k8_s5) + (rMatrixA_6_7 * rMPC_lambda_k8_s6) + (rMatrixA_7_7 * rMPC_lambda_k8_s7) + (rMatrixA_8_7 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k7_s7);
rMPC_lambda_k7_s8 := ((rMatrixA_1_8 * rMPC_lambda_k8_s1) + (rMatrixA_2_8 * rMPC_lambda_k8_s2) + (rMatrixA_3_8 * rMPC_lambda_k8_s3) + (rMatrixA_4_8 * rMPC_lambda_k8_s4) + (rMatrixA_5_8 * rMPC_lambda_k8_s5) + (rMatrixA_6_8 * rMPC_lambda_k8_s6) + (rMatrixA_7_8 * rMPC_lambda_k8_s7) + (rMatrixA_8_8 * rMPC_lambda_k8_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k7_s8);

(* Backward Costate Recursion Stage k=6: lambda[6] = A^T * lambda[7] + 2 * Q * e_x[6] *)
rMPC_lambda_k6_s1 := ((rMatrixA_1_1 * rMPC_lambda_k7_s1) + (rMatrixA_2_1 * rMPC_lambda_k7_s2) + (rMatrixA_3_1 * rMPC_lambda_k7_s3) + (rMatrixA_4_1 * rMPC_lambda_k7_s4) + (rMatrixA_5_1 * rMPC_lambda_k7_s5) + (rMatrixA_6_1 * rMPC_lambda_k7_s6) + (rMatrixA_7_1 * rMPC_lambda_k7_s7) + (rMatrixA_8_1 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k6_s1);
rMPC_lambda_k6_s2 := ((rMatrixA_1_2 * rMPC_lambda_k7_s1) + (rMatrixA_2_2 * rMPC_lambda_k7_s2) + (rMatrixA_3_2 * rMPC_lambda_k7_s3) + (rMatrixA_4_2 * rMPC_lambda_k7_s4) + (rMatrixA_5_2 * rMPC_lambda_k7_s5) + (rMatrixA_6_2 * rMPC_lambda_k7_s6) + (rMatrixA_7_2 * rMPC_lambda_k7_s7) + (rMatrixA_8_2 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k6_s2);
rMPC_lambda_k6_s3 := ((rMatrixA_1_3 * rMPC_lambda_k7_s1) + (rMatrixA_2_3 * rMPC_lambda_k7_s2) + (rMatrixA_3_3 * rMPC_lambda_k7_s3) + (rMatrixA_4_3 * rMPC_lambda_k7_s4) + (rMatrixA_5_3 * rMPC_lambda_k7_s5) + (rMatrixA_6_3 * rMPC_lambda_k7_s6) + (rMatrixA_7_3 * rMPC_lambda_k7_s7) + (rMatrixA_8_3 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k6_s3);
rMPC_lambda_k6_s4 := ((rMatrixA_1_4 * rMPC_lambda_k7_s1) + (rMatrixA_2_4 * rMPC_lambda_k7_s2) + (rMatrixA_3_4 * rMPC_lambda_k7_s3) + (rMatrixA_4_4 * rMPC_lambda_k7_s4) + (rMatrixA_5_4 * rMPC_lambda_k7_s5) + (rMatrixA_6_4 * rMPC_lambda_k7_s6) + (rMatrixA_7_4 * rMPC_lambda_k7_s7) + (rMatrixA_8_4 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k6_s4);
rMPC_lambda_k6_s5 := ((rMatrixA_1_5 * rMPC_lambda_k7_s1) + (rMatrixA_2_5 * rMPC_lambda_k7_s2) + (rMatrixA_3_5 * rMPC_lambda_k7_s3) + (rMatrixA_4_5 * rMPC_lambda_k7_s4) + (rMatrixA_5_5 * rMPC_lambda_k7_s5) + (rMatrixA_6_5 * rMPC_lambda_k7_s6) + (rMatrixA_7_5 * rMPC_lambda_k7_s7) + (rMatrixA_8_5 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k6_s5);
rMPC_lambda_k6_s6 := ((rMatrixA_1_6 * rMPC_lambda_k7_s1) + (rMatrixA_2_6 * rMPC_lambda_k7_s2) + (rMatrixA_3_6 * rMPC_lambda_k7_s3) + (rMatrixA_4_6 * rMPC_lambda_k7_s4) + (rMatrixA_5_6 * rMPC_lambda_k7_s5) + (rMatrixA_6_6 * rMPC_lambda_k7_s6) + (rMatrixA_7_6 * rMPC_lambda_k7_s7) + (rMatrixA_8_6 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k6_s6);
rMPC_lambda_k6_s7 := ((rMatrixA_1_7 * rMPC_lambda_k7_s1) + (rMatrixA_2_7 * rMPC_lambda_k7_s2) + (rMatrixA_3_7 * rMPC_lambda_k7_s3) + (rMatrixA_4_7 * rMPC_lambda_k7_s4) + (rMatrixA_5_7 * rMPC_lambda_k7_s5) + (rMatrixA_6_7 * rMPC_lambda_k7_s6) + (rMatrixA_7_7 * rMPC_lambda_k7_s7) + (rMatrixA_8_7 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k6_s7);
rMPC_lambda_k6_s8 := ((rMatrixA_1_8 * rMPC_lambda_k7_s1) + (rMatrixA_2_8 * rMPC_lambda_k7_s2) + (rMatrixA_3_8 * rMPC_lambda_k7_s3) + (rMatrixA_4_8 * rMPC_lambda_k7_s4) + (rMatrixA_5_8 * rMPC_lambda_k7_s5) + (rMatrixA_6_8 * rMPC_lambda_k7_s6) + (rMatrixA_7_8 * rMPC_lambda_k7_s7) + (rMatrixA_8_8 * rMPC_lambda_k7_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k6_s8);

(* Backward Costate Recursion Stage k=5: lambda[5] = A^T * lambda[6] + 2 * Q * e_x[5] *)
rMPC_lambda_k5_s1 := ((rMatrixA_1_1 * rMPC_lambda_k6_s1) + (rMatrixA_2_1 * rMPC_lambda_k6_s2) + (rMatrixA_3_1 * rMPC_lambda_k6_s3) + (rMatrixA_4_1 * rMPC_lambda_k6_s4) + (rMatrixA_5_1 * rMPC_lambda_k6_s5) + (rMatrixA_6_1 * rMPC_lambda_k6_s6) + (rMatrixA_7_1 * rMPC_lambda_k6_s7) + (rMatrixA_8_1 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k5_s1);
rMPC_lambda_k5_s2 := ((rMatrixA_1_2 * rMPC_lambda_k6_s1) + (rMatrixA_2_2 * rMPC_lambda_k6_s2) + (rMatrixA_3_2 * rMPC_lambda_k6_s3) + (rMatrixA_4_2 * rMPC_lambda_k6_s4) + (rMatrixA_5_2 * rMPC_lambda_k6_s5) + (rMatrixA_6_2 * rMPC_lambda_k6_s6) + (rMatrixA_7_2 * rMPC_lambda_k6_s7) + (rMatrixA_8_2 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k5_s2);
rMPC_lambda_k5_s3 := ((rMatrixA_1_3 * rMPC_lambda_k6_s1) + (rMatrixA_2_3 * rMPC_lambda_k6_s2) + (rMatrixA_3_3 * rMPC_lambda_k6_s3) + (rMatrixA_4_3 * rMPC_lambda_k6_s4) + (rMatrixA_5_3 * rMPC_lambda_k6_s5) + (rMatrixA_6_3 * rMPC_lambda_k6_s6) + (rMatrixA_7_3 * rMPC_lambda_k6_s7) + (rMatrixA_8_3 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k5_s3);
rMPC_lambda_k5_s4 := ((rMatrixA_1_4 * rMPC_lambda_k6_s1) + (rMatrixA_2_4 * rMPC_lambda_k6_s2) + (rMatrixA_3_4 * rMPC_lambda_k6_s3) + (rMatrixA_4_4 * rMPC_lambda_k6_s4) + (rMatrixA_5_4 * rMPC_lambda_k6_s5) + (rMatrixA_6_4 * rMPC_lambda_k6_s6) + (rMatrixA_7_4 * rMPC_lambda_k6_s7) + (rMatrixA_8_4 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k5_s4);
rMPC_lambda_k5_s5 := ((rMatrixA_1_5 * rMPC_lambda_k6_s1) + (rMatrixA_2_5 * rMPC_lambda_k6_s2) + (rMatrixA_3_5 * rMPC_lambda_k6_s3) + (rMatrixA_4_5 * rMPC_lambda_k6_s4) + (rMatrixA_5_5 * rMPC_lambda_k6_s5) + (rMatrixA_6_5 * rMPC_lambda_k6_s6) + (rMatrixA_7_5 * rMPC_lambda_k6_s7) + (rMatrixA_8_5 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k5_s5);
rMPC_lambda_k5_s6 := ((rMatrixA_1_6 * rMPC_lambda_k6_s1) + (rMatrixA_2_6 * rMPC_lambda_k6_s2) + (rMatrixA_3_6 * rMPC_lambda_k6_s3) + (rMatrixA_4_6 * rMPC_lambda_k6_s4) + (rMatrixA_5_6 * rMPC_lambda_k6_s5) + (rMatrixA_6_6 * rMPC_lambda_k6_s6) + (rMatrixA_7_6 * rMPC_lambda_k6_s7) + (rMatrixA_8_6 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k5_s6);
rMPC_lambda_k5_s7 := ((rMatrixA_1_7 * rMPC_lambda_k6_s1) + (rMatrixA_2_7 * rMPC_lambda_k6_s2) + (rMatrixA_3_7 * rMPC_lambda_k6_s3) + (rMatrixA_4_7 * rMPC_lambda_k6_s4) + (rMatrixA_5_7 * rMPC_lambda_k6_s5) + (rMatrixA_6_7 * rMPC_lambda_k6_s6) + (rMatrixA_7_7 * rMPC_lambda_k6_s7) + (rMatrixA_8_7 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k5_s7);
rMPC_lambda_k5_s8 := ((rMatrixA_1_8 * rMPC_lambda_k6_s1) + (rMatrixA_2_8 * rMPC_lambda_k6_s2) + (rMatrixA_3_8 * rMPC_lambda_k6_s3) + (rMatrixA_4_8 * rMPC_lambda_k6_s4) + (rMatrixA_5_8 * rMPC_lambda_k6_s5) + (rMatrixA_6_8 * rMPC_lambda_k6_s6) + (rMatrixA_7_8 * rMPC_lambda_k6_s7) + (rMatrixA_8_8 * rMPC_lambda_k6_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k5_s8);

(* Backward Costate Recursion Stage k=4: lambda[4] = A^T * lambda[5] + 2 * Q * e_x[4] *)
rMPC_lambda_k4_s1 := ((rMatrixA_1_1 * rMPC_lambda_k5_s1) + (rMatrixA_2_1 * rMPC_lambda_k5_s2) + (rMatrixA_3_1 * rMPC_lambda_k5_s3) + (rMatrixA_4_1 * rMPC_lambda_k5_s4) + (rMatrixA_5_1 * rMPC_lambda_k5_s5) + (rMatrixA_6_1 * rMPC_lambda_k5_s6) + (rMatrixA_7_1 * rMPC_lambda_k5_s7) + (rMatrixA_8_1 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k4_s1);
rMPC_lambda_k4_s2 := ((rMatrixA_1_2 * rMPC_lambda_k5_s1) + (rMatrixA_2_2 * rMPC_lambda_k5_s2) + (rMatrixA_3_2 * rMPC_lambda_k5_s3) + (rMatrixA_4_2 * rMPC_lambda_k5_s4) + (rMatrixA_5_2 * rMPC_lambda_k5_s5) + (rMatrixA_6_2 * rMPC_lambda_k5_s6) + (rMatrixA_7_2 * rMPC_lambda_k5_s7) + (rMatrixA_8_2 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k4_s2);
rMPC_lambda_k4_s3 := ((rMatrixA_1_3 * rMPC_lambda_k5_s1) + (rMatrixA_2_3 * rMPC_lambda_k5_s2) + (rMatrixA_3_3 * rMPC_lambda_k5_s3) + (rMatrixA_4_3 * rMPC_lambda_k5_s4) + (rMatrixA_5_3 * rMPC_lambda_k5_s5) + (rMatrixA_6_3 * rMPC_lambda_k5_s6) + (rMatrixA_7_3 * rMPC_lambda_k5_s7) + (rMatrixA_8_3 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k4_s3);
rMPC_lambda_k4_s4 := ((rMatrixA_1_4 * rMPC_lambda_k5_s1) + (rMatrixA_2_4 * rMPC_lambda_k5_s2) + (rMatrixA_3_4 * rMPC_lambda_k5_s3) + (rMatrixA_4_4 * rMPC_lambda_k5_s4) + (rMatrixA_5_4 * rMPC_lambda_k5_s5) + (rMatrixA_6_4 * rMPC_lambda_k5_s6) + (rMatrixA_7_4 * rMPC_lambda_k5_s7) + (rMatrixA_8_4 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k4_s4);
rMPC_lambda_k4_s5 := ((rMatrixA_1_5 * rMPC_lambda_k5_s1) + (rMatrixA_2_5 * rMPC_lambda_k5_s2) + (rMatrixA_3_5 * rMPC_lambda_k5_s3) + (rMatrixA_4_5 * rMPC_lambda_k5_s4) + (rMatrixA_5_5 * rMPC_lambda_k5_s5) + (rMatrixA_6_5 * rMPC_lambda_k5_s6) + (rMatrixA_7_5 * rMPC_lambda_k5_s7) + (rMatrixA_8_5 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k4_s5);
rMPC_lambda_k4_s6 := ((rMatrixA_1_6 * rMPC_lambda_k5_s1) + (rMatrixA_2_6 * rMPC_lambda_k5_s2) + (rMatrixA_3_6 * rMPC_lambda_k5_s3) + (rMatrixA_4_6 * rMPC_lambda_k5_s4) + (rMatrixA_5_6 * rMPC_lambda_k5_s5) + (rMatrixA_6_6 * rMPC_lambda_k5_s6) + (rMatrixA_7_6 * rMPC_lambda_k5_s7) + (rMatrixA_8_6 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k4_s6);
rMPC_lambda_k4_s7 := ((rMatrixA_1_7 * rMPC_lambda_k5_s1) + (rMatrixA_2_7 * rMPC_lambda_k5_s2) + (rMatrixA_3_7 * rMPC_lambda_k5_s3) + (rMatrixA_4_7 * rMPC_lambda_k5_s4) + (rMatrixA_5_7 * rMPC_lambda_k5_s5) + (rMatrixA_6_7 * rMPC_lambda_k5_s6) + (rMatrixA_7_7 * rMPC_lambda_k5_s7) + (rMatrixA_8_7 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k4_s7);
rMPC_lambda_k4_s8 := ((rMatrixA_1_8 * rMPC_lambda_k5_s1) + (rMatrixA_2_8 * rMPC_lambda_k5_s2) + (rMatrixA_3_8 * rMPC_lambda_k5_s3) + (rMatrixA_4_8 * rMPC_lambda_k5_s4) + (rMatrixA_5_8 * rMPC_lambda_k5_s5) + (rMatrixA_6_8 * rMPC_lambda_k5_s6) + (rMatrixA_7_8 * rMPC_lambda_k5_s7) + (rMatrixA_8_8 * rMPC_lambda_k5_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k4_s8);

(* Backward Costate Recursion Stage k=3: lambda[3] = A^T * lambda[4] + 2 * Q * e_x[3] *)
rMPC_lambda_k3_s1 := ((rMatrixA_1_1 * rMPC_lambda_k4_s1) + (rMatrixA_2_1 * rMPC_lambda_k4_s2) + (rMatrixA_3_1 * rMPC_lambda_k4_s3) + (rMatrixA_4_1 * rMPC_lambda_k4_s4) + (rMatrixA_5_1 * rMPC_lambda_k4_s5) + (rMatrixA_6_1 * rMPC_lambda_k4_s6) + (rMatrixA_7_1 * rMPC_lambda_k4_s7) + (rMatrixA_8_1 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k3_s1);
rMPC_lambda_k3_s2 := ((rMatrixA_1_2 * rMPC_lambda_k4_s1) + (rMatrixA_2_2 * rMPC_lambda_k4_s2) + (rMatrixA_3_2 * rMPC_lambda_k4_s3) + (rMatrixA_4_2 * rMPC_lambda_k4_s4) + (rMatrixA_5_2 * rMPC_lambda_k4_s5) + (rMatrixA_6_2 * rMPC_lambda_k4_s6) + (rMatrixA_7_2 * rMPC_lambda_k4_s7) + (rMatrixA_8_2 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k3_s2);
rMPC_lambda_k3_s3 := ((rMatrixA_1_3 * rMPC_lambda_k4_s1) + (rMatrixA_2_3 * rMPC_lambda_k4_s2) + (rMatrixA_3_3 * rMPC_lambda_k4_s3) + (rMatrixA_4_3 * rMPC_lambda_k4_s4) + (rMatrixA_5_3 * rMPC_lambda_k4_s5) + (rMatrixA_6_3 * rMPC_lambda_k4_s6) + (rMatrixA_7_3 * rMPC_lambda_k4_s7) + (rMatrixA_8_3 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k3_s3);
rMPC_lambda_k3_s4 := ((rMatrixA_1_4 * rMPC_lambda_k4_s1) + (rMatrixA_2_4 * rMPC_lambda_k4_s2) + (rMatrixA_3_4 * rMPC_lambda_k4_s3) + (rMatrixA_4_4 * rMPC_lambda_k4_s4) + (rMatrixA_5_4 * rMPC_lambda_k4_s5) + (rMatrixA_6_4 * rMPC_lambda_k4_s6) + (rMatrixA_7_4 * rMPC_lambda_k4_s7) + (rMatrixA_8_4 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k3_s4);
rMPC_lambda_k3_s5 := ((rMatrixA_1_5 * rMPC_lambda_k4_s1) + (rMatrixA_2_5 * rMPC_lambda_k4_s2) + (rMatrixA_3_5 * rMPC_lambda_k4_s3) + (rMatrixA_4_5 * rMPC_lambda_k4_s4) + (rMatrixA_5_5 * rMPC_lambda_k4_s5) + (rMatrixA_6_5 * rMPC_lambda_k4_s6) + (rMatrixA_7_5 * rMPC_lambda_k4_s7) + (rMatrixA_8_5 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k3_s5);
rMPC_lambda_k3_s6 := ((rMatrixA_1_6 * rMPC_lambda_k4_s1) + (rMatrixA_2_6 * rMPC_lambda_k4_s2) + (rMatrixA_3_6 * rMPC_lambda_k4_s3) + (rMatrixA_4_6 * rMPC_lambda_k4_s4) + (rMatrixA_5_6 * rMPC_lambda_k4_s5) + (rMatrixA_6_6 * rMPC_lambda_k4_s6) + (rMatrixA_7_6 * rMPC_lambda_k4_s7) + (rMatrixA_8_6 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k3_s6);
rMPC_lambda_k3_s7 := ((rMatrixA_1_7 * rMPC_lambda_k4_s1) + (rMatrixA_2_7 * rMPC_lambda_k4_s2) + (rMatrixA_3_7 * rMPC_lambda_k4_s3) + (rMatrixA_4_7 * rMPC_lambda_k4_s4) + (rMatrixA_5_7 * rMPC_lambda_k4_s5) + (rMatrixA_6_7 * rMPC_lambda_k4_s6) + (rMatrixA_7_7 * rMPC_lambda_k4_s7) + (rMatrixA_8_7 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k3_s7);
rMPC_lambda_k3_s8 := ((rMatrixA_1_8 * rMPC_lambda_k4_s1) + (rMatrixA_2_8 * rMPC_lambda_k4_s2) + (rMatrixA_3_8 * rMPC_lambda_k4_s3) + (rMatrixA_4_8 * rMPC_lambda_k4_s4) + (rMatrixA_5_8 * rMPC_lambda_k4_s5) + (rMatrixA_6_8 * rMPC_lambda_k4_s6) + (rMatrixA_7_8 * rMPC_lambda_k4_s7) + (rMatrixA_8_8 * rMPC_lambda_k4_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k3_s8);

(* Backward Costate Recursion Stage k=2: lambda[2] = A^T * lambda[3] + 2 * Q * e_x[2] *)
rMPC_lambda_k2_s1 := ((rMatrixA_1_1 * rMPC_lambda_k3_s1) + (rMatrixA_2_1 * rMPC_lambda_k3_s2) + (rMatrixA_3_1 * rMPC_lambda_k3_s3) + (rMatrixA_4_1 * rMPC_lambda_k3_s4) + (rMatrixA_5_1 * rMPC_lambda_k3_s5) + (rMatrixA_6_1 * rMPC_lambda_k3_s6) + (rMatrixA_7_1 * rMPC_lambda_k3_s7) + (rMatrixA_8_1 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k2_s1);
rMPC_lambda_k2_s2 := ((rMatrixA_1_2 * rMPC_lambda_k3_s1) + (rMatrixA_2_2 * rMPC_lambda_k3_s2) + (rMatrixA_3_2 * rMPC_lambda_k3_s3) + (rMatrixA_4_2 * rMPC_lambda_k3_s4) + (rMatrixA_5_2 * rMPC_lambda_k3_s5) + (rMatrixA_6_2 * rMPC_lambda_k3_s6) + (rMatrixA_7_2 * rMPC_lambda_k3_s7) + (rMatrixA_8_2 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k2_s2);
rMPC_lambda_k2_s3 := ((rMatrixA_1_3 * rMPC_lambda_k3_s1) + (rMatrixA_2_3 * rMPC_lambda_k3_s2) + (rMatrixA_3_3 * rMPC_lambda_k3_s3) + (rMatrixA_4_3 * rMPC_lambda_k3_s4) + (rMatrixA_5_3 * rMPC_lambda_k3_s5) + (rMatrixA_6_3 * rMPC_lambda_k3_s6) + (rMatrixA_7_3 * rMPC_lambda_k3_s7) + (rMatrixA_8_3 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k2_s3);
rMPC_lambda_k2_s4 := ((rMatrixA_1_4 * rMPC_lambda_k3_s1) + (rMatrixA_2_4 * rMPC_lambda_k3_s2) + (rMatrixA_3_4 * rMPC_lambda_k3_s3) + (rMatrixA_4_4 * rMPC_lambda_k3_s4) + (rMatrixA_5_4 * rMPC_lambda_k3_s5) + (rMatrixA_6_4 * rMPC_lambda_k3_s6) + (rMatrixA_7_4 * rMPC_lambda_k3_s7) + (rMatrixA_8_4 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k2_s4);
rMPC_lambda_k2_s5 := ((rMatrixA_1_5 * rMPC_lambda_k3_s1) + (rMatrixA_2_5 * rMPC_lambda_k3_s2) + (rMatrixA_3_5 * rMPC_lambda_k3_s3) + (rMatrixA_4_5 * rMPC_lambda_k3_s4) + (rMatrixA_5_5 * rMPC_lambda_k3_s5) + (rMatrixA_6_5 * rMPC_lambda_k3_s6) + (rMatrixA_7_5 * rMPC_lambda_k3_s7) + (rMatrixA_8_5 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k2_s5);
rMPC_lambda_k2_s6 := ((rMatrixA_1_6 * rMPC_lambda_k3_s1) + (rMatrixA_2_6 * rMPC_lambda_k3_s2) + (rMatrixA_3_6 * rMPC_lambda_k3_s3) + (rMatrixA_4_6 * rMPC_lambda_k3_s4) + (rMatrixA_5_6 * rMPC_lambda_k3_s5) + (rMatrixA_6_6 * rMPC_lambda_k3_s6) + (rMatrixA_7_6 * rMPC_lambda_k3_s7) + (rMatrixA_8_6 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k2_s6);
rMPC_lambda_k2_s7 := ((rMatrixA_1_7 * rMPC_lambda_k3_s1) + (rMatrixA_2_7 * rMPC_lambda_k3_s2) + (rMatrixA_3_7 * rMPC_lambda_k3_s3) + (rMatrixA_4_7 * rMPC_lambda_k3_s4) + (rMatrixA_5_7 * rMPC_lambda_k3_s5) + (rMatrixA_6_7 * rMPC_lambda_k3_s6) + (rMatrixA_7_7 * rMPC_lambda_k3_s7) + (rMatrixA_8_7 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k2_s7);
rMPC_lambda_k2_s8 := ((rMatrixA_1_8 * rMPC_lambda_k3_s1) + (rMatrixA_2_8 * rMPC_lambda_k3_s2) + (rMatrixA_3_8 * rMPC_lambda_k3_s3) + (rMatrixA_4_8 * rMPC_lambda_k3_s4) + (rMatrixA_5_8 * rMPC_lambda_k3_s5) + (rMatrixA_6_8 * rMPC_lambda_k3_s6) + (rMatrixA_7_8 * rMPC_lambda_k3_s7) + (rMatrixA_8_8 * rMPC_lambda_k3_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k2_s8);

(* Backward Costate Recursion Stage k=1: lambda[1] = A^T * lambda[2] + 2 * Q * e_x[1] *)
rMPC_lambda_k1_s1 := ((rMatrixA_1_1 * rMPC_lambda_k2_s1) + (rMatrixA_2_1 * rMPC_lambda_k2_s2) + (rMatrixA_3_1 * rMPC_lambda_k2_s3) + (rMatrixA_4_1 * rMPC_lambda_k2_s4) + (rMatrixA_5_1 * rMPC_lambda_k2_s5) + (rMatrixA_6_1 * rMPC_lambda_k2_s6) + (rMatrixA_7_1 * rMPC_lambda_k2_s7) + (rMatrixA_8_1 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k1_s1);
rMPC_lambda_k1_s2 := ((rMatrixA_1_2 * rMPC_lambda_k2_s1) + (rMatrixA_2_2 * rMPC_lambda_k2_s2) + (rMatrixA_3_2 * rMPC_lambda_k2_s3) + (rMatrixA_4_2 * rMPC_lambda_k2_s4) + (rMatrixA_5_2 * rMPC_lambda_k2_s5) + (rMatrixA_6_2 * rMPC_lambda_k2_s6) + (rMatrixA_7_2 * rMPC_lambda_k2_s7) + (rMatrixA_8_2 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k1_s2);
rMPC_lambda_k1_s3 := ((rMatrixA_1_3 * rMPC_lambda_k2_s1) + (rMatrixA_2_3 * rMPC_lambda_k2_s2) + (rMatrixA_3_3 * rMPC_lambda_k2_s3) + (rMatrixA_4_3 * rMPC_lambda_k2_s4) + (rMatrixA_5_3 * rMPC_lambda_k2_s5) + (rMatrixA_6_3 * rMPC_lambda_k2_s6) + (rMatrixA_7_3 * rMPC_lambda_k2_s7) + (rMatrixA_8_3 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k1_s3);
rMPC_lambda_k1_s4 := ((rMatrixA_1_4 * rMPC_lambda_k2_s1) + (rMatrixA_2_4 * rMPC_lambda_k2_s2) + (rMatrixA_3_4 * rMPC_lambda_k2_s3) + (rMatrixA_4_4 * rMPC_lambda_k2_s4) + (rMatrixA_5_4 * rMPC_lambda_k2_s5) + (rMatrixA_6_4 * rMPC_lambda_k2_s6) + (rMatrixA_7_4 * rMPC_lambda_k2_s7) + (rMatrixA_8_4 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k1_s4);
rMPC_lambda_k1_s5 := ((rMatrixA_1_5 * rMPC_lambda_k2_s1) + (rMatrixA_2_5 * rMPC_lambda_k2_s2) + (rMatrixA_3_5 * rMPC_lambda_k2_s3) + (rMatrixA_4_5 * rMPC_lambda_k2_s4) + (rMatrixA_5_5 * rMPC_lambda_k2_s5) + (rMatrixA_6_5 * rMPC_lambda_k2_s6) + (rMatrixA_7_5 * rMPC_lambda_k2_s7) + (rMatrixA_8_5 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k1_s5);
rMPC_lambda_k1_s6 := ((rMatrixA_1_6 * rMPC_lambda_k2_s1) + (rMatrixA_2_6 * rMPC_lambda_k2_s2) + (rMatrixA_3_6 * rMPC_lambda_k2_s3) + (rMatrixA_4_6 * rMPC_lambda_k2_s4) + (rMatrixA_5_6 * rMPC_lambda_k2_s5) + (rMatrixA_6_6 * rMPC_lambda_k2_s6) + (rMatrixA_7_6 * rMPC_lambda_k2_s7) + (rMatrixA_8_6 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k1_s6);
rMPC_lambda_k1_s7 := ((rMatrixA_1_7 * rMPC_lambda_k2_s1) + (rMatrixA_2_7 * rMPC_lambda_k2_s2) + (rMatrixA_3_7 * rMPC_lambda_k2_s3) + (rMatrixA_4_7 * rMPC_lambda_k2_s4) + (rMatrixA_5_7 * rMPC_lambda_k2_s5) + (rMatrixA_6_7 * rMPC_lambda_k2_s6) + (rMatrixA_7_7 * rMPC_lambda_k2_s7) + (rMatrixA_8_7 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k1_s7);
rMPC_lambda_k1_s8 := ((rMatrixA_1_8 * rMPC_lambda_k2_s1) + (rMatrixA_2_8 * rMPC_lambda_k2_s2) + (rMatrixA_3_8 * rMPC_lambda_k2_s3) + (rMatrixA_4_8 * rMPC_lambda_k2_s4) + (rMatrixA_5_8 * rMPC_lambda_k2_s5) + (rMatrixA_6_8 * rMPC_lambda_k2_s6) + (rMatrixA_7_8 * rMPC_lambda_k2_s7) + (rMatrixA_8_8 * rMPC_lambda_k2_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k1_s8);

(* Backward Costate Recursion Stage k=0: lambda[0] = A^T * lambda[1] + 2 * Q * e_x[0] *)
rMPC_lambda_k0_s1 := ((rMatrixA_1_1 * rMPC_lambda_k1_s1) + (rMatrixA_2_1 * rMPC_lambda_k1_s2) + (rMatrixA_3_1 * rMPC_lambda_k1_s3) + (rMatrixA_4_1 * rMPC_lambda_k1_s4) + (rMatrixA_5_1 * rMPC_lambda_k1_s5) + (rMatrixA_6_1 * rMPC_lambda_k1_s6) + (rMatrixA_7_1 * rMPC_lambda_k1_s7) + (rMatrixA_8_1 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_1 * rMPC_x_pred_k0_s1);
rMPC_lambda_k0_s2 := ((rMatrixA_1_2 * rMPC_lambda_k1_s1) + (rMatrixA_2_2 * rMPC_lambda_k1_s2) + (rMatrixA_3_2 * rMPC_lambda_k1_s3) + (rMatrixA_4_2 * rMPC_lambda_k1_s4) + (rMatrixA_5_2 * rMPC_lambda_k1_s5) + (rMatrixA_6_2 * rMPC_lambda_k1_s6) + (rMatrixA_7_2 * rMPC_lambda_k1_s7) + (rMatrixA_8_2 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_2 * rMPC_x_pred_k0_s2);
rMPC_lambda_k0_s3 := ((rMatrixA_1_3 * rMPC_lambda_k1_s1) + (rMatrixA_2_3 * rMPC_lambda_k1_s2) + (rMatrixA_3_3 * rMPC_lambda_k1_s3) + (rMatrixA_4_3 * rMPC_lambda_k1_s4) + (rMatrixA_5_3 * rMPC_lambda_k1_s5) + (rMatrixA_6_3 * rMPC_lambda_k1_s6) + (rMatrixA_7_3 * rMPC_lambda_k1_s7) + (rMatrixA_8_3 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_3 * rMPC_x_pred_k0_s3);
rMPC_lambda_k0_s4 := ((rMatrixA_1_4 * rMPC_lambda_k1_s1) + (rMatrixA_2_4 * rMPC_lambda_k1_s2) + (rMatrixA_3_4 * rMPC_lambda_k1_s3) + (rMatrixA_4_4 * rMPC_lambda_k1_s4) + (rMatrixA_5_4 * rMPC_lambda_k1_s5) + (rMatrixA_6_4 * rMPC_lambda_k1_s6) + (rMatrixA_7_4 * rMPC_lambda_k1_s7) + (rMatrixA_8_4 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_4 * rMPC_x_pred_k0_s4);
rMPC_lambda_k0_s5 := ((rMatrixA_1_5 * rMPC_lambda_k1_s1) + (rMatrixA_2_5 * rMPC_lambda_k1_s2) + (rMatrixA_3_5 * rMPC_lambda_k1_s3) + (rMatrixA_4_5 * rMPC_lambda_k1_s4) + (rMatrixA_5_5 * rMPC_lambda_k1_s5) + (rMatrixA_6_5 * rMPC_lambda_k1_s6) + (rMatrixA_7_5 * rMPC_lambda_k1_s7) + (rMatrixA_8_5 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_5 * rMPC_x_pred_k0_s5);
rMPC_lambda_k0_s6 := ((rMatrixA_1_6 * rMPC_lambda_k1_s1) + (rMatrixA_2_6 * rMPC_lambda_k1_s2) + (rMatrixA_3_6 * rMPC_lambda_k1_s3) + (rMatrixA_4_6 * rMPC_lambda_k1_s4) + (rMatrixA_5_6 * rMPC_lambda_k1_s5) + (rMatrixA_6_6 * rMPC_lambda_k1_s6) + (rMatrixA_7_6 * rMPC_lambda_k1_s7) + (rMatrixA_8_6 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_6 * rMPC_x_pred_k0_s6);
rMPC_lambda_k0_s7 := ((rMatrixA_1_7 * rMPC_lambda_k1_s1) + (rMatrixA_2_7 * rMPC_lambda_k1_s2) + (rMatrixA_3_7 * rMPC_lambda_k1_s3) + (rMatrixA_4_7 * rMPC_lambda_k1_s4) + (rMatrixA_5_7 * rMPC_lambda_k1_s5) + (rMatrixA_6_7 * rMPC_lambda_k1_s6) + (rMatrixA_7_7 * rMPC_lambda_k1_s7) + (rMatrixA_8_7 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_7 * rMPC_x_pred_k0_s7);
rMPC_lambda_k0_s8 := ((rMatrixA_1_8 * rMPC_lambda_k1_s1) + (rMatrixA_2_8 * rMPC_lambda_k1_s2) + (rMatrixA_3_8 * rMPC_lambda_k1_s3) + (rMatrixA_4_8 * rMPC_lambda_k1_s4) + (rMatrixA_5_8 * rMPC_lambda_k1_s5) + (rMatrixA_6_8 * rMPC_lambda_k1_s6) + (rMatrixA_7_8 * rMPC_lambda_k1_s7) + (rMatrixA_8_8 * rMPC_lambda_k1_s8)) + (2.0 * rWeightQ_8 * rMPC_x_pred_k0_s8);

(* Control Gradient Calculation & Projected Step *)
(* Stage k=0 Control Gradients: grad_u = B^T * lambda[1] + 2 * R * u[0] *)
rMPC_grad_k0_u1 := ((rMatrixB_1_1 * rMPC_lambda_k1_s1) + (rMatrixB_2_1 * rMPC_lambda_k1_s2) + (rMatrixB_3_1 * rMPC_lambda_k1_s3) + (rMatrixB_4_1 * rMPC_lambda_k1_s4) + (rMatrixB_5_1 * rMPC_lambda_k1_s5) + (rMatrixB_6_1 * rMPC_lambda_k1_s6) + (rMatrixB_7_1 * rMPC_lambda_k1_s7) + (rMatrixB_8_1 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k0_u1);
rMPC_grad_k0_u2 := ((rMatrixB_1_2 * rMPC_lambda_k1_s1) + (rMatrixB_2_2 * rMPC_lambda_k1_s2) + (rMatrixB_3_2 * rMPC_lambda_k1_s3) + (rMatrixB_4_2 * rMPC_lambda_k1_s4) + (rMatrixB_5_2 * rMPC_lambda_k1_s5) + (rMatrixB_6_2 * rMPC_lambda_k1_s6) + (rMatrixB_7_2 * rMPC_lambda_k1_s7) + (rMatrixB_8_2 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k0_u2);
rMPC_grad_k0_u3 := ((rMatrixB_1_3 * rMPC_lambda_k1_s1) + (rMatrixB_2_3 * rMPC_lambda_k1_s2) + (rMatrixB_3_3 * rMPC_lambda_k1_s3) + (rMatrixB_4_3 * rMPC_lambda_k1_s4) + (rMatrixB_5_3 * rMPC_lambda_k1_s5) + (rMatrixB_6_3 * rMPC_lambda_k1_s6) + (rMatrixB_7_3 * rMPC_lambda_k1_s7) + (rMatrixB_8_3 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k0_u3);
rMPC_grad_k0_u4 := ((rMatrixB_1_4 * rMPC_lambda_k1_s1) + (rMatrixB_2_4 * rMPC_lambda_k1_s2) + (rMatrixB_3_4 * rMPC_lambda_k1_s3) + (rMatrixB_4_4 * rMPC_lambda_k1_s4) + (rMatrixB_5_4 * rMPC_lambda_k1_s5) + (rMatrixB_6_4 * rMPC_lambda_k1_s6) + (rMatrixB_7_4 * rMPC_lambda_k1_s7) + (rMatrixB_8_4 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k0_u4);
rMPC_grad_k0_u5 := ((rMatrixB_1_5 * rMPC_lambda_k1_s1) + (rMatrixB_2_5 * rMPC_lambda_k1_s2) + (rMatrixB_3_5 * rMPC_lambda_k1_s3) + (rMatrixB_4_5 * rMPC_lambda_k1_s4) + (rMatrixB_5_5 * rMPC_lambda_k1_s5) + (rMatrixB_6_5 * rMPC_lambda_k1_s6) + (rMatrixB_7_5 * rMPC_lambda_k1_s7) + (rMatrixB_8_5 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k0_u5);
rMPC_grad_k0_u6 := ((rMatrixB_1_6 * rMPC_lambda_k1_s1) + (rMatrixB_2_6 * rMPC_lambda_k1_s2) + (rMatrixB_3_6 * rMPC_lambda_k1_s3) + (rMatrixB_4_6 * rMPC_lambda_k1_s4) + (rMatrixB_5_6 * rMPC_lambda_k1_s5) + (rMatrixB_6_6 * rMPC_lambda_k1_s6) + (rMatrixB_7_6 * rMPC_lambda_k1_s7) + (rMatrixB_8_6 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k0_u6);
rMPC_grad_k0_u7 := ((rMatrixB_1_7 * rMPC_lambda_k1_s1) + (rMatrixB_2_7 * rMPC_lambda_k1_s2) + (rMatrixB_3_7 * rMPC_lambda_k1_s3) + (rMatrixB_4_7 * rMPC_lambda_k1_s4) + (rMatrixB_5_7 * rMPC_lambda_k1_s5) + (rMatrixB_6_7 * rMPC_lambda_k1_s6) + (rMatrixB_7_7 * rMPC_lambda_k1_s7) + (rMatrixB_8_7 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k0_u7);
rMPC_grad_k0_u8 := ((rMatrixB_1_8 * rMPC_lambda_k1_s1) + (rMatrixB_2_8 * rMPC_lambda_k1_s2) + (rMatrixB_3_8 * rMPC_lambda_k1_s3) + (rMatrixB_4_8 * rMPC_lambda_k1_s4) + (rMatrixB_5_8 * rMPC_lambda_k1_s5) + (rMatrixB_6_8 * rMPC_lambda_k1_s6) + (rMatrixB_7_8 * rMPC_lambda_k1_s7) + (rMatrixB_8_8 * rMPC_lambda_k1_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k0_u8);

(* Stage k=0 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k0_u1 := rMPC_u_pred_k0_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u1);
rMPC_u_pred_k0_u2 := rMPC_u_pred_k0_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u2);
rMPC_u_pred_k0_u3 := rMPC_u_pred_k0_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u3);
rMPC_u_pred_k0_u4 := rMPC_u_pred_k0_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u4);
rMPC_u_pred_k0_u5 := rMPC_u_pred_k0_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u5);
rMPC_u_pred_k0_u6 := rMPC_u_pred_k0_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u6);
rMPC_u_pred_k0_u7 := rMPC_u_pred_k0_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u7);
rMPC_u_pred_k0_u8 := rMPC_u_pred_k0_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k0_u8);

(* Stage k=0 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k0_u1 > 8.0 THEN rMPC_u_pred_k0_u1 := 8.0; ELSIF rMPC_u_pred_k0_u1 < 4.0 THEN rMPC_u_pred_k0_u1 := 4.0; END_IF;
IF rMPC_u_pred_k0_u2 > 30.0 THEN rMPC_u_pred_k0_u2 := 30.0; ELSIF rMPC_u_pred_k0_u2 < -30.0 THEN rMPC_u_pred_k0_u2 := -30.0; END_IF;
IF rMPC_u_pred_k0_u3 > 5000.0 THEN rMPC_u_pred_k0_u3 := 5000.0; ELSIF rMPC_u_pred_k0_u3 < 1000.0 THEN rMPC_u_pred_k0_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k0_u4 > 500.0 THEN rMPC_u_pred_k0_u4 := 500.0; ELSIF rMPC_u_pred_k0_u4 < -500.0 THEN rMPC_u_pred_k0_u4 := -500.0; END_IF;
IF rMPC_u_pred_k0_u5 > 2200.0 THEN rMPC_u_pred_k0_u5 := 2200.0; ELSIF rMPC_u_pred_k0_u5 < 600.0 THEN rMPC_u_pred_k0_u5 := 600.0; END_IF;
IF rMPC_u_pred_k0_u6 > 5.0 THEN rMPC_u_pred_k0_u6 := 5.0; ELSIF rMPC_u_pred_k0_u6 < -5.0 THEN rMPC_u_pred_k0_u6 := -5.0; END_IF;
IF rMPC_u_pred_k0_u7 > 81.0 THEN rMPC_u_pred_k0_u7 := 81.0; ELSIF rMPC_u_pred_k0_u7 < 76.0 THEN rMPC_u_pred_k0_u7 := 76.0; END_IF;
IF rMPC_u_pred_k0_u8 > 100.0 THEN rMPC_u_pred_k0_u8 := 100.0; ELSIF rMPC_u_pred_k0_u8 < 0.0 THEN rMPC_u_pred_k0_u8 := 0.0; END_IF;

(* Stage k=1 Control Gradients: grad_u = B^T * lambda[2] + 2 * R * u[1] *)
rMPC_grad_k1_u1 := ((rMatrixB_1_1 * rMPC_lambda_k2_s1) + (rMatrixB_2_1 * rMPC_lambda_k2_s2) + (rMatrixB_3_1 * rMPC_lambda_k2_s3) + (rMatrixB_4_1 * rMPC_lambda_k2_s4) + (rMatrixB_5_1 * rMPC_lambda_k2_s5) + (rMatrixB_6_1 * rMPC_lambda_k2_s6) + (rMatrixB_7_1 * rMPC_lambda_k2_s7) + (rMatrixB_8_1 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k1_u1);
rMPC_grad_k1_u2 := ((rMatrixB_1_2 * rMPC_lambda_k2_s1) + (rMatrixB_2_2 * rMPC_lambda_k2_s2) + (rMatrixB_3_2 * rMPC_lambda_k2_s3) + (rMatrixB_4_2 * rMPC_lambda_k2_s4) + (rMatrixB_5_2 * rMPC_lambda_k2_s5) + (rMatrixB_6_2 * rMPC_lambda_k2_s6) + (rMatrixB_7_2 * rMPC_lambda_k2_s7) + (rMatrixB_8_2 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k1_u2);
rMPC_grad_k1_u3 := ((rMatrixB_1_3 * rMPC_lambda_k2_s1) + (rMatrixB_2_3 * rMPC_lambda_k2_s2) + (rMatrixB_3_3 * rMPC_lambda_k2_s3) + (rMatrixB_4_3 * rMPC_lambda_k2_s4) + (rMatrixB_5_3 * rMPC_lambda_k2_s5) + (rMatrixB_6_3 * rMPC_lambda_k2_s6) + (rMatrixB_7_3 * rMPC_lambda_k2_s7) + (rMatrixB_8_3 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k1_u3);
rMPC_grad_k1_u4 := ((rMatrixB_1_4 * rMPC_lambda_k2_s1) + (rMatrixB_2_4 * rMPC_lambda_k2_s2) + (rMatrixB_3_4 * rMPC_lambda_k2_s3) + (rMatrixB_4_4 * rMPC_lambda_k2_s4) + (rMatrixB_5_4 * rMPC_lambda_k2_s5) + (rMatrixB_6_4 * rMPC_lambda_k2_s6) + (rMatrixB_7_4 * rMPC_lambda_k2_s7) + (rMatrixB_8_4 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k1_u4);
rMPC_grad_k1_u5 := ((rMatrixB_1_5 * rMPC_lambda_k2_s1) + (rMatrixB_2_5 * rMPC_lambda_k2_s2) + (rMatrixB_3_5 * rMPC_lambda_k2_s3) + (rMatrixB_4_5 * rMPC_lambda_k2_s4) + (rMatrixB_5_5 * rMPC_lambda_k2_s5) + (rMatrixB_6_5 * rMPC_lambda_k2_s6) + (rMatrixB_7_5 * rMPC_lambda_k2_s7) + (rMatrixB_8_5 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k1_u5);
rMPC_grad_k1_u6 := ((rMatrixB_1_6 * rMPC_lambda_k2_s1) + (rMatrixB_2_6 * rMPC_lambda_k2_s2) + (rMatrixB_3_6 * rMPC_lambda_k2_s3) + (rMatrixB_4_6 * rMPC_lambda_k2_s4) + (rMatrixB_5_6 * rMPC_lambda_k2_s5) + (rMatrixB_6_6 * rMPC_lambda_k2_s6) + (rMatrixB_7_6 * rMPC_lambda_k2_s7) + (rMatrixB_8_6 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k1_u6);
rMPC_grad_k1_u7 := ((rMatrixB_1_7 * rMPC_lambda_k2_s1) + (rMatrixB_2_7 * rMPC_lambda_k2_s2) + (rMatrixB_3_7 * rMPC_lambda_k2_s3) + (rMatrixB_4_7 * rMPC_lambda_k2_s4) + (rMatrixB_5_7 * rMPC_lambda_k2_s5) + (rMatrixB_6_7 * rMPC_lambda_k2_s6) + (rMatrixB_7_7 * rMPC_lambda_k2_s7) + (rMatrixB_8_7 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k1_u7);
rMPC_grad_k1_u8 := ((rMatrixB_1_8 * rMPC_lambda_k2_s1) + (rMatrixB_2_8 * rMPC_lambda_k2_s2) + (rMatrixB_3_8 * rMPC_lambda_k2_s3) + (rMatrixB_4_8 * rMPC_lambda_k2_s4) + (rMatrixB_5_8 * rMPC_lambda_k2_s5) + (rMatrixB_6_8 * rMPC_lambda_k2_s6) + (rMatrixB_7_8 * rMPC_lambda_k2_s7) + (rMatrixB_8_8 * rMPC_lambda_k2_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k1_u8);

(* Stage k=1 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k1_u1 := rMPC_u_pred_k1_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u1);
rMPC_u_pred_k1_u2 := rMPC_u_pred_k1_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u2);
rMPC_u_pred_k1_u3 := rMPC_u_pred_k1_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u3);
rMPC_u_pred_k1_u4 := rMPC_u_pred_k1_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u4);
rMPC_u_pred_k1_u5 := rMPC_u_pred_k1_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u5);
rMPC_u_pred_k1_u6 := rMPC_u_pred_k1_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u6);
rMPC_u_pred_k1_u7 := rMPC_u_pred_k1_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u7);
rMPC_u_pred_k1_u8 := rMPC_u_pred_k1_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k1_u8);

(* Stage k=1 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k1_u1 > 8.0 THEN rMPC_u_pred_k1_u1 := 8.0; ELSIF rMPC_u_pred_k1_u1 < 4.0 THEN rMPC_u_pred_k1_u1 := 4.0; END_IF;
IF rMPC_u_pred_k1_u2 > 30.0 THEN rMPC_u_pred_k1_u2 := 30.0; ELSIF rMPC_u_pred_k1_u2 < -30.0 THEN rMPC_u_pred_k1_u2 := -30.0; END_IF;
IF rMPC_u_pred_k1_u3 > 5000.0 THEN rMPC_u_pred_k1_u3 := 5000.0; ELSIF rMPC_u_pred_k1_u3 < 1000.0 THEN rMPC_u_pred_k1_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k1_u4 > 500.0 THEN rMPC_u_pred_k1_u4 := 500.0; ELSIF rMPC_u_pred_k1_u4 < -500.0 THEN rMPC_u_pred_k1_u4 := -500.0; END_IF;
IF rMPC_u_pred_k1_u5 > 2200.0 THEN rMPC_u_pred_k1_u5 := 2200.0; ELSIF rMPC_u_pred_k1_u5 < 600.0 THEN rMPC_u_pred_k1_u5 := 600.0; END_IF;
IF rMPC_u_pred_k1_u6 > 5.0 THEN rMPC_u_pred_k1_u6 := 5.0; ELSIF rMPC_u_pred_k1_u6 < -5.0 THEN rMPC_u_pred_k1_u6 := -5.0; END_IF;
IF rMPC_u_pred_k1_u7 > 81.0 THEN rMPC_u_pred_k1_u7 := 81.0; ELSIF rMPC_u_pred_k1_u7 < 76.0 THEN rMPC_u_pred_k1_u7 := 76.0; END_IF;
IF rMPC_u_pred_k1_u8 > 100.0 THEN rMPC_u_pred_k1_u8 := 100.0; ELSIF rMPC_u_pred_k1_u8 < 0.0 THEN rMPC_u_pred_k1_u8 := 0.0; END_IF;

(* Stage k=2 Control Gradients: grad_u = B^T * lambda[3] + 2 * R * u[2] *)
rMPC_grad_k2_u1 := ((rMatrixB_1_1 * rMPC_lambda_k3_s1) + (rMatrixB_2_1 * rMPC_lambda_k3_s2) + (rMatrixB_3_1 * rMPC_lambda_k3_s3) + (rMatrixB_4_1 * rMPC_lambda_k3_s4) + (rMatrixB_5_1 * rMPC_lambda_k3_s5) + (rMatrixB_6_1 * rMPC_lambda_k3_s6) + (rMatrixB_7_1 * rMPC_lambda_k3_s7) + (rMatrixB_8_1 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k2_u1);
rMPC_grad_k2_u2 := ((rMatrixB_1_2 * rMPC_lambda_k3_s1) + (rMatrixB_2_2 * rMPC_lambda_k3_s2) + (rMatrixB_3_2 * rMPC_lambda_k3_s3) + (rMatrixB_4_2 * rMPC_lambda_k3_s4) + (rMatrixB_5_2 * rMPC_lambda_k3_s5) + (rMatrixB_6_2 * rMPC_lambda_k3_s6) + (rMatrixB_7_2 * rMPC_lambda_k3_s7) + (rMatrixB_8_2 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k2_u2);
rMPC_grad_k2_u3 := ((rMatrixB_1_3 * rMPC_lambda_k3_s1) + (rMatrixB_2_3 * rMPC_lambda_k3_s2) + (rMatrixB_3_3 * rMPC_lambda_k3_s3) + (rMatrixB_4_3 * rMPC_lambda_k3_s4) + (rMatrixB_5_3 * rMPC_lambda_k3_s5) + (rMatrixB_6_3 * rMPC_lambda_k3_s6) + (rMatrixB_7_3 * rMPC_lambda_k3_s7) + (rMatrixB_8_3 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k2_u3);
rMPC_grad_k2_u4 := ((rMatrixB_1_4 * rMPC_lambda_k3_s1) + (rMatrixB_2_4 * rMPC_lambda_k3_s2) + (rMatrixB_3_4 * rMPC_lambda_k3_s3) + (rMatrixB_4_4 * rMPC_lambda_k3_s4) + (rMatrixB_5_4 * rMPC_lambda_k3_s5) + (rMatrixB_6_4 * rMPC_lambda_k3_s6) + (rMatrixB_7_4 * rMPC_lambda_k3_s7) + (rMatrixB_8_4 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k2_u4);
rMPC_grad_k2_u5 := ((rMatrixB_1_5 * rMPC_lambda_k3_s1) + (rMatrixB_2_5 * rMPC_lambda_k3_s2) + (rMatrixB_3_5 * rMPC_lambda_k3_s3) + (rMatrixB_4_5 * rMPC_lambda_k3_s4) + (rMatrixB_5_5 * rMPC_lambda_k3_s5) + (rMatrixB_6_5 * rMPC_lambda_k3_s6) + (rMatrixB_7_5 * rMPC_lambda_k3_s7) + (rMatrixB_8_5 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k2_u5);
rMPC_grad_k2_u6 := ((rMatrixB_1_6 * rMPC_lambda_k3_s1) + (rMatrixB_2_6 * rMPC_lambda_k3_s2) + (rMatrixB_3_6 * rMPC_lambda_k3_s3) + (rMatrixB_4_6 * rMPC_lambda_k3_s4) + (rMatrixB_5_6 * rMPC_lambda_k3_s5) + (rMatrixB_6_6 * rMPC_lambda_k3_s6) + (rMatrixB_7_6 * rMPC_lambda_k3_s7) + (rMatrixB_8_6 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k2_u6);
rMPC_grad_k2_u7 := ((rMatrixB_1_7 * rMPC_lambda_k3_s1) + (rMatrixB_2_7 * rMPC_lambda_k3_s2) + (rMatrixB_3_7 * rMPC_lambda_k3_s3) + (rMatrixB_4_7 * rMPC_lambda_k3_s4) + (rMatrixB_5_7 * rMPC_lambda_k3_s5) + (rMatrixB_6_7 * rMPC_lambda_k3_s6) + (rMatrixB_7_7 * rMPC_lambda_k3_s7) + (rMatrixB_8_7 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k2_u7);
rMPC_grad_k2_u8 := ((rMatrixB_1_8 * rMPC_lambda_k3_s1) + (rMatrixB_2_8 * rMPC_lambda_k3_s2) + (rMatrixB_3_8 * rMPC_lambda_k3_s3) + (rMatrixB_4_8 * rMPC_lambda_k3_s4) + (rMatrixB_5_8 * rMPC_lambda_k3_s5) + (rMatrixB_6_8 * rMPC_lambda_k3_s6) + (rMatrixB_7_8 * rMPC_lambda_k3_s7) + (rMatrixB_8_8 * rMPC_lambda_k3_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k2_u8);

(* Stage k=2 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k2_u1 := rMPC_u_pred_k2_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u1);
rMPC_u_pred_k2_u2 := rMPC_u_pred_k2_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u2);
rMPC_u_pred_k2_u3 := rMPC_u_pred_k2_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u3);
rMPC_u_pred_k2_u4 := rMPC_u_pred_k2_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u4);
rMPC_u_pred_k2_u5 := rMPC_u_pred_k2_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u5);
rMPC_u_pred_k2_u6 := rMPC_u_pred_k2_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u6);
rMPC_u_pred_k2_u7 := rMPC_u_pred_k2_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u7);
rMPC_u_pred_k2_u8 := rMPC_u_pred_k2_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k2_u8);

(* Stage k=2 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k2_u1 > 8.0 THEN rMPC_u_pred_k2_u1 := 8.0; ELSIF rMPC_u_pred_k2_u1 < 4.0 THEN rMPC_u_pred_k2_u1 := 4.0; END_IF;
IF rMPC_u_pred_k2_u2 > 30.0 THEN rMPC_u_pred_k2_u2 := 30.0; ELSIF rMPC_u_pred_k2_u2 < -30.0 THEN rMPC_u_pred_k2_u2 := -30.0; END_IF;
IF rMPC_u_pred_k2_u3 > 5000.0 THEN rMPC_u_pred_k2_u3 := 5000.0; ELSIF rMPC_u_pred_k2_u3 < 1000.0 THEN rMPC_u_pred_k2_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k2_u4 > 500.0 THEN rMPC_u_pred_k2_u4 := 500.0; ELSIF rMPC_u_pred_k2_u4 < -500.0 THEN rMPC_u_pred_k2_u4 := -500.0; END_IF;
IF rMPC_u_pred_k2_u5 > 2200.0 THEN rMPC_u_pred_k2_u5 := 2200.0; ELSIF rMPC_u_pred_k2_u5 < 600.0 THEN rMPC_u_pred_k2_u5 := 600.0; END_IF;
IF rMPC_u_pred_k2_u6 > 5.0 THEN rMPC_u_pred_k2_u6 := 5.0; ELSIF rMPC_u_pred_k2_u6 < -5.0 THEN rMPC_u_pred_k2_u6 := -5.0; END_IF;
IF rMPC_u_pred_k2_u7 > 81.0 THEN rMPC_u_pred_k2_u7 := 81.0; ELSIF rMPC_u_pred_k2_u7 < 76.0 THEN rMPC_u_pred_k2_u7 := 76.0; END_IF;
IF rMPC_u_pred_k2_u8 > 100.0 THEN rMPC_u_pred_k2_u8 := 100.0; ELSIF rMPC_u_pred_k2_u8 < 0.0 THEN rMPC_u_pred_k2_u8 := 0.0; END_IF;

(* Stage k=3 Control Gradients: grad_u = B^T * lambda[4] + 2 * R * u[3] *)
rMPC_grad_k3_u1 := ((rMatrixB_1_1 * rMPC_lambda_k4_s1) + (rMatrixB_2_1 * rMPC_lambda_k4_s2) + (rMatrixB_3_1 * rMPC_lambda_k4_s3) + (rMatrixB_4_1 * rMPC_lambda_k4_s4) + (rMatrixB_5_1 * rMPC_lambda_k4_s5) + (rMatrixB_6_1 * rMPC_lambda_k4_s6) + (rMatrixB_7_1 * rMPC_lambda_k4_s7) + (rMatrixB_8_1 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k3_u1);
rMPC_grad_k3_u2 := ((rMatrixB_1_2 * rMPC_lambda_k4_s1) + (rMatrixB_2_2 * rMPC_lambda_k4_s2) + (rMatrixB_3_2 * rMPC_lambda_k4_s3) + (rMatrixB_4_2 * rMPC_lambda_k4_s4) + (rMatrixB_5_2 * rMPC_lambda_k4_s5) + (rMatrixB_6_2 * rMPC_lambda_k4_s6) + (rMatrixB_7_2 * rMPC_lambda_k4_s7) + (rMatrixB_8_2 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k3_u2);
rMPC_grad_k3_u3 := ((rMatrixB_1_3 * rMPC_lambda_k4_s1) + (rMatrixB_2_3 * rMPC_lambda_k4_s2) + (rMatrixB_3_3 * rMPC_lambda_k4_s3) + (rMatrixB_4_3 * rMPC_lambda_k4_s4) + (rMatrixB_5_3 * rMPC_lambda_k4_s5) + (rMatrixB_6_3 * rMPC_lambda_k4_s6) + (rMatrixB_7_3 * rMPC_lambda_k4_s7) + (rMatrixB_8_3 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k3_u3);
rMPC_grad_k3_u4 := ((rMatrixB_1_4 * rMPC_lambda_k4_s1) + (rMatrixB_2_4 * rMPC_lambda_k4_s2) + (rMatrixB_3_4 * rMPC_lambda_k4_s3) + (rMatrixB_4_4 * rMPC_lambda_k4_s4) + (rMatrixB_5_4 * rMPC_lambda_k4_s5) + (rMatrixB_6_4 * rMPC_lambda_k4_s6) + (rMatrixB_7_4 * rMPC_lambda_k4_s7) + (rMatrixB_8_4 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k3_u4);
rMPC_grad_k3_u5 := ((rMatrixB_1_5 * rMPC_lambda_k4_s1) + (rMatrixB_2_5 * rMPC_lambda_k4_s2) + (rMatrixB_3_5 * rMPC_lambda_k4_s3) + (rMatrixB_4_5 * rMPC_lambda_k4_s4) + (rMatrixB_5_5 * rMPC_lambda_k4_s5) + (rMatrixB_6_5 * rMPC_lambda_k4_s6) + (rMatrixB_7_5 * rMPC_lambda_k4_s7) + (rMatrixB_8_5 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k3_u5);
rMPC_grad_k3_u6 := ((rMatrixB_1_6 * rMPC_lambda_k4_s1) + (rMatrixB_2_6 * rMPC_lambda_k4_s2) + (rMatrixB_3_6 * rMPC_lambda_k4_s3) + (rMatrixB_4_6 * rMPC_lambda_k4_s4) + (rMatrixB_5_6 * rMPC_lambda_k4_s5) + (rMatrixB_6_6 * rMPC_lambda_k4_s6) + (rMatrixB_7_6 * rMPC_lambda_k4_s7) + (rMatrixB_8_6 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k3_u6);
rMPC_grad_k3_u7 := ((rMatrixB_1_7 * rMPC_lambda_k4_s1) + (rMatrixB_2_7 * rMPC_lambda_k4_s2) + (rMatrixB_3_7 * rMPC_lambda_k4_s3) + (rMatrixB_4_7 * rMPC_lambda_k4_s4) + (rMatrixB_5_7 * rMPC_lambda_k4_s5) + (rMatrixB_6_7 * rMPC_lambda_k4_s6) + (rMatrixB_7_7 * rMPC_lambda_k4_s7) + (rMatrixB_8_7 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k3_u7);
rMPC_grad_k3_u8 := ((rMatrixB_1_8 * rMPC_lambda_k4_s1) + (rMatrixB_2_8 * rMPC_lambda_k4_s2) + (rMatrixB_3_8 * rMPC_lambda_k4_s3) + (rMatrixB_4_8 * rMPC_lambda_k4_s4) + (rMatrixB_5_8 * rMPC_lambda_k4_s5) + (rMatrixB_6_8 * rMPC_lambda_k4_s6) + (rMatrixB_7_8 * rMPC_lambda_k4_s7) + (rMatrixB_8_8 * rMPC_lambda_k4_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k3_u8);

(* Stage k=3 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k3_u1 := rMPC_u_pred_k3_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u1);
rMPC_u_pred_k3_u2 := rMPC_u_pred_k3_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u2);
rMPC_u_pred_k3_u3 := rMPC_u_pred_k3_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u3);
rMPC_u_pred_k3_u4 := rMPC_u_pred_k3_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u4);
rMPC_u_pred_k3_u5 := rMPC_u_pred_k3_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u5);
rMPC_u_pred_k3_u6 := rMPC_u_pred_k3_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u6);
rMPC_u_pred_k3_u7 := rMPC_u_pred_k3_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u7);
rMPC_u_pred_k3_u8 := rMPC_u_pred_k3_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k3_u8);

(* Stage k=3 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k3_u1 > 8.0 THEN rMPC_u_pred_k3_u1 := 8.0; ELSIF rMPC_u_pred_k3_u1 < 4.0 THEN rMPC_u_pred_k3_u1 := 4.0; END_IF;
IF rMPC_u_pred_k3_u2 > 30.0 THEN rMPC_u_pred_k3_u2 := 30.0; ELSIF rMPC_u_pred_k3_u2 < -30.0 THEN rMPC_u_pred_k3_u2 := -30.0; END_IF;
IF rMPC_u_pred_k3_u3 > 5000.0 THEN rMPC_u_pred_k3_u3 := 5000.0; ELSIF rMPC_u_pred_k3_u3 < 1000.0 THEN rMPC_u_pred_k3_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k3_u4 > 500.0 THEN rMPC_u_pred_k3_u4 := 500.0; ELSIF rMPC_u_pred_k3_u4 < -500.0 THEN rMPC_u_pred_k3_u4 := -500.0; END_IF;
IF rMPC_u_pred_k3_u5 > 2200.0 THEN rMPC_u_pred_k3_u5 := 2200.0; ELSIF rMPC_u_pred_k3_u5 < 600.0 THEN rMPC_u_pred_k3_u5 := 600.0; END_IF;
IF rMPC_u_pred_k3_u6 > 5.0 THEN rMPC_u_pred_k3_u6 := 5.0; ELSIF rMPC_u_pred_k3_u6 < -5.0 THEN rMPC_u_pred_k3_u6 := -5.0; END_IF;
IF rMPC_u_pred_k3_u7 > 81.0 THEN rMPC_u_pred_k3_u7 := 81.0; ELSIF rMPC_u_pred_k3_u7 < 76.0 THEN rMPC_u_pred_k3_u7 := 76.0; END_IF;
IF rMPC_u_pred_k3_u8 > 100.0 THEN rMPC_u_pred_k3_u8 := 100.0; ELSIF rMPC_u_pred_k3_u8 < 0.0 THEN rMPC_u_pred_k3_u8 := 0.0; END_IF;

(* Stage k=4 Control Gradients: grad_u = B^T * lambda[5] + 2 * R * u[4] *)
rMPC_grad_k4_u1 := ((rMatrixB_1_1 * rMPC_lambda_k5_s1) + (rMatrixB_2_1 * rMPC_lambda_k5_s2) + (rMatrixB_3_1 * rMPC_lambda_k5_s3) + (rMatrixB_4_1 * rMPC_lambda_k5_s4) + (rMatrixB_5_1 * rMPC_lambda_k5_s5) + (rMatrixB_6_1 * rMPC_lambda_k5_s6) + (rMatrixB_7_1 * rMPC_lambda_k5_s7) + (rMatrixB_8_1 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k4_u1);
rMPC_grad_k4_u2 := ((rMatrixB_1_2 * rMPC_lambda_k5_s1) + (rMatrixB_2_2 * rMPC_lambda_k5_s2) + (rMatrixB_3_2 * rMPC_lambda_k5_s3) + (rMatrixB_4_2 * rMPC_lambda_k5_s4) + (rMatrixB_5_2 * rMPC_lambda_k5_s5) + (rMatrixB_6_2 * rMPC_lambda_k5_s6) + (rMatrixB_7_2 * rMPC_lambda_k5_s7) + (rMatrixB_8_2 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k4_u2);
rMPC_grad_k4_u3 := ((rMatrixB_1_3 * rMPC_lambda_k5_s1) + (rMatrixB_2_3 * rMPC_lambda_k5_s2) + (rMatrixB_3_3 * rMPC_lambda_k5_s3) + (rMatrixB_4_3 * rMPC_lambda_k5_s4) + (rMatrixB_5_3 * rMPC_lambda_k5_s5) + (rMatrixB_6_3 * rMPC_lambda_k5_s6) + (rMatrixB_7_3 * rMPC_lambda_k5_s7) + (rMatrixB_8_3 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k4_u3);
rMPC_grad_k4_u4 := ((rMatrixB_1_4 * rMPC_lambda_k5_s1) + (rMatrixB_2_4 * rMPC_lambda_k5_s2) + (rMatrixB_3_4 * rMPC_lambda_k5_s3) + (rMatrixB_4_4 * rMPC_lambda_k5_s4) + (rMatrixB_5_4 * rMPC_lambda_k5_s5) + (rMatrixB_6_4 * rMPC_lambda_k5_s6) + (rMatrixB_7_4 * rMPC_lambda_k5_s7) + (rMatrixB_8_4 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k4_u4);
rMPC_grad_k4_u5 := ((rMatrixB_1_5 * rMPC_lambda_k5_s1) + (rMatrixB_2_5 * rMPC_lambda_k5_s2) + (rMatrixB_3_5 * rMPC_lambda_k5_s3) + (rMatrixB_4_5 * rMPC_lambda_k5_s4) + (rMatrixB_5_5 * rMPC_lambda_k5_s5) + (rMatrixB_6_5 * rMPC_lambda_k5_s6) + (rMatrixB_7_5 * rMPC_lambda_k5_s7) + (rMatrixB_8_5 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k4_u5);
rMPC_grad_k4_u6 := ((rMatrixB_1_6 * rMPC_lambda_k5_s1) + (rMatrixB_2_6 * rMPC_lambda_k5_s2) + (rMatrixB_3_6 * rMPC_lambda_k5_s3) + (rMatrixB_4_6 * rMPC_lambda_k5_s4) + (rMatrixB_5_6 * rMPC_lambda_k5_s5) + (rMatrixB_6_6 * rMPC_lambda_k5_s6) + (rMatrixB_7_6 * rMPC_lambda_k5_s7) + (rMatrixB_8_6 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k4_u6);
rMPC_grad_k4_u7 := ((rMatrixB_1_7 * rMPC_lambda_k5_s1) + (rMatrixB_2_7 * rMPC_lambda_k5_s2) + (rMatrixB_3_7 * rMPC_lambda_k5_s3) + (rMatrixB_4_7 * rMPC_lambda_k5_s4) + (rMatrixB_5_7 * rMPC_lambda_k5_s5) + (rMatrixB_6_7 * rMPC_lambda_k5_s6) + (rMatrixB_7_7 * rMPC_lambda_k5_s7) + (rMatrixB_8_7 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k4_u7);
rMPC_grad_k4_u8 := ((rMatrixB_1_8 * rMPC_lambda_k5_s1) + (rMatrixB_2_8 * rMPC_lambda_k5_s2) + (rMatrixB_3_8 * rMPC_lambda_k5_s3) + (rMatrixB_4_8 * rMPC_lambda_k5_s4) + (rMatrixB_5_8 * rMPC_lambda_k5_s5) + (rMatrixB_6_8 * rMPC_lambda_k5_s6) + (rMatrixB_7_8 * rMPC_lambda_k5_s7) + (rMatrixB_8_8 * rMPC_lambda_k5_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k4_u8);

(* Stage k=4 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k4_u1 := rMPC_u_pred_k4_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u1);
rMPC_u_pred_k4_u2 := rMPC_u_pred_k4_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u2);
rMPC_u_pred_k4_u3 := rMPC_u_pred_k4_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u3);
rMPC_u_pred_k4_u4 := rMPC_u_pred_k4_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u4);
rMPC_u_pred_k4_u5 := rMPC_u_pred_k4_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u5);
rMPC_u_pred_k4_u6 := rMPC_u_pred_k4_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u6);
rMPC_u_pred_k4_u7 := rMPC_u_pred_k4_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u7);
rMPC_u_pred_k4_u8 := rMPC_u_pred_k4_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k4_u8);

(* Stage k=4 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k4_u1 > 8.0 THEN rMPC_u_pred_k4_u1 := 8.0; ELSIF rMPC_u_pred_k4_u1 < 4.0 THEN rMPC_u_pred_k4_u1 := 4.0; END_IF;
IF rMPC_u_pred_k4_u2 > 30.0 THEN rMPC_u_pred_k4_u2 := 30.0; ELSIF rMPC_u_pred_k4_u2 < -30.0 THEN rMPC_u_pred_k4_u2 := -30.0; END_IF;
IF rMPC_u_pred_k4_u3 > 5000.0 THEN rMPC_u_pred_k4_u3 := 5000.0; ELSIF rMPC_u_pred_k4_u3 < 1000.0 THEN rMPC_u_pred_k4_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k4_u4 > 500.0 THEN rMPC_u_pred_k4_u4 := 500.0; ELSIF rMPC_u_pred_k4_u4 < -500.0 THEN rMPC_u_pred_k4_u4 := -500.0; END_IF;
IF rMPC_u_pred_k4_u5 > 2200.0 THEN rMPC_u_pred_k4_u5 := 2200.0; ELSIF rMPC_u_pred_k4_u5 < 600.0 THEN rMPC_u_pred_k4_u5 := 600.0; END_IF;
IF rMPC_u_pred_k4_u6 > 5.0 THEN rMPC_u_pred_k4_u6 := 5.0; ELSIF rMPC_u_pred_k4_u6 < -5.0 THEN rMPC_u_pred_k4_u6 := -5.0; END_IF;
IF rMPC_u_pred_k4_u7 > 81.0 THEN rMPC_u_pred_k4_u7 := 81.0; ELSIF rMPC_u_pred_k4_u7 < 76.0 THEN rMPC_u_pred_k4_u7 := 76.0; END_IF;
IF rMPC_u_pred_k4_u8 > 100.0 THEN rMPC_u_pred_k4_u8 := 100.0; ELSIF rMPC_u_pred_k4_u8 < 0.0 THEN rMPC_u_pred_k4_u8 := 0.0; END_IF;

(* Stage k=5 Control Gradients: grad_u = B^T * lambda[6] + 2 * R * u[5] *)
rMPC_grad_k5_u1 := ((rMatrixB_1_1 * rMPC_lambda_k6_s1) + (rMatrixB_2_1 * rMPC_lambda_k6_s2) + (rMatrixB_3_1 * rMPC_lambda_k6_s3) + (rMatrixB_4_1 * rMPC_lambda_k6_s4) + (rMatrixB_5_1 * rMPC_lambda_k6_s5) + (rMatrixB_6_1 * rMPC_lambda_k6_s6) + (rMatrixB_7_1 * rMPC_lambda_k6_s7) + (rMatrixB_8_1 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k5_u1);
rMPC_grad_k5_u2 := ((rMatrixB_1_2 * rMPC_lambda_k6_s1) + (rMatrixB_2_2 * rMPC_lambda_k6_s2) + (rMatrixB_3_2 * rMPC_lambda_k6_s3) + (rMatrixB_4_2 * rMPC_lambda_k6_s4) + (rMatrixB_5_2 * rMPC_lambda_k6_s5) + (rMatrixB_6_2 * rMPC_lambda_k6_s6) + (rMatrixB_7_2 * rMPC_lambda_k6_s7) + (rMatrixB_8_2 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k5_u2);
rMPC_grad_k5_u3 := ((rMatrixB_1_3 * rMPC_lambda_k6_s1) + (rMatrixB_2_3 * rMPC_lambda_k6_s2) + (rMatrixB_3_3 * rMPC_lambda_k6_s3) + (rMatrixB_4_3 * rMPC_lambda_k6_s4) + (rMatrixB_5_3 * rMPC_lambda_k6_s5) + (rMatrixB_6_3 * rMPC_lambda_k6_s6) + (rMatrixB_7_3 * rMPC_lambda_k6_s7) + (rMatrixB_8_3 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k5_u3);
rMPC_grad_k5_u4 := ((rMatrixB_1_4 * rMPC_lambda_k6_s1) + (rMatrixB_2_4 * rMPC_lambda_k6_s2) + (rMatrixB_3_4 * rMPC_lambda_k6_s3) + (rMatrixB_4_4 * rMPC_lambda_k6_s4) + (rMatrixB_5_4 * rMPC_lambda_k6_s5) + (rMatrixB_6_4 * rMPC_lambda_k6_s6) + (rMatrixB_7_4 * rMPC_lambda_k6_s7) + (rMatrixB_8_4 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k5_u4);
rMPC_grad_k5_u5 := ((rMatrixB_1_5 * rMPC_lambda_k6_s1) + (rMatrixB_2_5 * rMPC_lambda_k6_s2) + (rMatrixB_3_5 * rMPC_lambda_k6_s3) + (rMatrixB_4_5 * rMPC_lambda_k6_s4) + (rMatrixB_5_5 * rMPC_lambda_k6_s5) + (rMatrixB_6_5 * rMPC_lambda_k6_s6) + (rMatrixB_7_5 * rMPC_lambda_k6_s7) + (rMatrixB_8_5 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k5_u5);
rMPC_grad_k5_u6 := ((rMatrixB_1_6 * rMPC_lambda_k6_s1) + (rMatrixB_2_6 * rMPC_lambda_k6_s2) + (rMatrixB_3_6 * rMPC_lambda_k6_s3) + (rMatrixB_4_6 * rMPC_lambda_k6_s4) + (rMatrixB_5_6 * rMPC_lambda_k6_s5) + (rMatrixB_6_6 * rMPC_lambda_k6_s6) + (rMatrixB_7_6 * rMPC_lambda_k6_s7) + (rMatrixB_8_6 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k5_u6);
rMPC_grad_k5_u7 := ((rMatrixB_1_7 * rMPC_lambda_k6_s1) + (rMatrixB_2_7 * rMPC_lambda_k6_s2) + (rMatrixB_3_7 * rMPC_lambda_k6_s3) + (rMatrixB_4_7 * rMPC_lambda_k6_s4) + (rMatrixB_5_7 * rMPC_lambda_k6_s5) + (rMatrixB_6_7 * rMPC_lambda_k6_s6) + (rMatrixB_7_7 * rMPC_lambda_k6_s7) + (rMatrixB_8_7 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k5_u7);
rMPC_grad_k5_u8 := ((rMatrixB_1_8 * rMPC_lambda_k6_s1) + (rMatrixB_2_8 * rMPC_lambda_k6_s2) + (rMatrixB_3_8 * rMPC_lambda_k6_s3) + (rMatrixB_4_8 * rMPC_lambda_k6_s4) + (rMatrixB_5_8 * rMPC_lambda_k6_s5) + (rMatrixB_6_8 * rMPC_lambda_k6_s6) + (rMatrixB_7_8 * rMPC_lambda_k6_s7) + (rMatrixB_8_8 * rMPC_lambda_k6_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k5_u8);

(* Stage k=5 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k5_u1 := rMPC_u_pred_k5_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u1);
rMPC_u_pred_k5_u2 := rMPC_u_pred_k5_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u2);
rMPC_u_pred_k5_u3 := rMPC_u_pred_k5_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u3);
rMPC_u_pred_k5_u4 := rMPC_u_pred_k5_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u4);
rMPC_u_pred_k5_u5 := rMPC_u_pred_k5_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u5);
rMPC_u_pred_k5_u6 := rMPC_u_pred_k5_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u6);
rMPC_u_pred_k5_u7 := rMPC_u_pred_k5_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u7);
rMPC_u_pred_k5_u8 := rMPC_u_pred_k5_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k5_u8);

(* Stage k=5 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k5_u1 > 8.0 THEN rMPC_u_pred_k5_u1 := 8.0; ELSIF rMPC_u_pred_k5_u1 < 4.0 THEN rMPC_u_pred_k5_u1 := 4.0; END_IF;
IF rMPC_u_pred_k5_u2 > 30.0 THEN rMPC_u_pred_k5_u2 := 30.0; ELSIF rMPC_u_pred_k5_u2 < -30.0 THEN rMPC_u_pred_k5_u2 := -30.0; END_IF;
IF rMPC_u_pred_k5_u3 > 5000.0 THEN rMPC_u_pred_k5_u3 := 5000.0; ELSIF rMPC_u_pred_k5_u3 < 1000.0 THEN rMPC_u_pred_k5_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k5_u4 > 500.0 THEN rMPC_u_pred_k5_u4 := 500.0; ELSIF rMPC_u_pred_k5_u4 < -500.0 THEN rMPC_u_pred_k5_u4 := -500.0; END_IF;
IF rMPC_u_pred_k5_u5 > 2200.0 THEN rMPC_u_pred_k5_u5 := 2200.0; ELSIF rMPC_u_pred_k5_u5 < 600.0 THEN rMPC_u_pred_k5_u5 := 600.0; END_IF;
IF rMPC_u_pred_k5_u6 > 5.0 THEN rMPC_u_pred_k5_u6 := 5.0; ELSIF rMPC_u_pred_k5_u6 < -5.0 THEN rMPC_u_pred_k5_u6 := -5.0; END_IF;
IF rMPC_u_pred_k5_u7 > 81.0 THEN rMPC_u_pred_k5_u7 := 81.0; ELSIF rMPC_u_pred_k5_u7 < 76.0 THEN rMPC_u_pred_k5_u7 := 76.0; END_IF;
IF rMPC_u_pred_k5_u8 > 100.0 THEN rMPC_u_pred_k5_u8 := 100.0; ELSIF rMPC_u_pred_k5_u8 < 0.0 THEN rMPC_u_pred_k5_u8 := 0.0; END_IF;

(* Stage k=6 Control Gradients: grad_u = B^T * lambda[7] + 2 * R * u[6] *)
rMPC_grad_k6_u1 := ((rMatrixB_1_1 * rMPC_lambda_k7_s1) + (rMatrixB_2_1 * rMPC_lambda_k7_s2) + (rMatrixB_3_1 * rMPC_lambda_k7_s3) + (rMatrixB_4_1 * rMPC_lambda_k7_s4) + (rMatrixB_5_1 * rMPC_lambda_k7_s5) + (rMatrixB_6_1 * rMPC_lambda_k7_s6) + (rMatrixB_7_1 * rMPC_lambda_k7_s7) + (rMatrixB_8_1 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k6_u1);
rMPC_grad_k6_u2 := ((rMatrixB_1_2 * rMPC_lambda_k7_s1) + (rMatrixB_2_2 * rMPC_lambda_k7_s2) + (rMatrixB_3_2 * rMPC_lambda_k7_s3) + (rMatrixB_4_2 * rMPC_lambda_k7_s4) + (rMatrixB_5_2 * rMPC_lambda_k7_s5) + (rMatrixB_6_2 * rMPC_lambda_k7_s6) + (rMatrixB_7_2 * rMPC_lambda_k7_s7) + (rMatrixB_8_2 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k6_u2);
rMPC_grad_k6_u3 := ((rMatrixB_1_3 * rMPC_lambda_k7_s1) + (rMatrixB_2_3 * rMPC_lambda_k7_s2) + (rMatrixB_3_3 * rMPC_lambda_k7_s3) + (rMatrixB_4_3 * rMPC_lambda_k7_s4) + (rMatrixB_5_3 * rMPC_lambda_k7_s5) + (rMatrixB_6_3 * rMPC_lambda_k7_s6) + (rMatrixB_7_3 * rMPC_lambda_k7_s7) + (rMatrixB_8_3 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k6_u3);
rMPC_grad_k6_u4 := ((rMatrixB_1_4 * rMPC_lambda_k7_s1) + (rMatrixB_2_4 * rMPC_lambda_k7_s2) + (rMatrixB_3_4 * rMPC_lambda_k7_s3) + (rMatrixB_4_4 * rMPC_lambda_k7_s4) + (rMatrixB_5_4 * rMPC_lambda_k7_s5) + (rMatrixB_6_4 * rMPC_lambda_k7_s6) + (rMatrixB_7_4 * rMPC_lambda_k7_s7) + (rMatrixB_8_4 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k6_u4);
rMPC_grad_k6_u5 := ((rMatrixB_1_5 * rMPC_lambda_k7_s1) + (rMatrixB_2_5 * rMPC_lambda_k7_s2) + (rMatrixB_3_5 * rMPC_lambda_k7_s3) + (rMatrixB_4_5 * rMPC_lambda_k7_s4) + (rMatrixB_5_5 * rMPC_lambda_k7_s5) + (rMatrixB_6_5 * rMPC_lambda_k7_s6) + (rMatrixB_7_5 * rMPC_lambda_k7_s7) + (rMatrixB_8_5 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k6_u5);
rMPC_grad_k6_u6 := ((rMatrixB_1_6 * rMPC_lambda_k7_s1) + (rMatrixB_2_6 * rMPC_lambda_k7_s2) + (rMatrixB_3_6 * rMPC_lambda_k7_s3) + (rMatrixB_4_6 * rMPC_lambda_k7_s4) + (rMatrixB_5_6 * rMPC_lambda_k7_s5) + (rMatrixB_6_6 * rMPC_lambda_k7_s6) + (rMatrixB_7_6 * rMPC_lambda_k7_s7) + (rMatrixB_8_6 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k6_u6);
rMPC_grad_k6_u7 := ((rMatrixB_1_7 * rMPC_lambda_k7_s1) + (rMatrixB_2_7 * rMPC_lambda_k7_s2) + (rMatrixB_3_7 * rMPC_lambda_k7_s3) + (rMatrixB_4_7 * rMPC_lambda_k7_s4) + (rMatrixB_5_7 * rMPC_lambda_k7_s5) + (rMatrixB_6_7 * rMPC_lambda_k7_s6) + (rMatrixB_7_7 * rMPC_lambda_k7_s7) + (rMatrixB_8_7 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k6_u7);
rMPC_grad_k6_u8 := ((rMatrixB_1_8 * rMPC_lambda_k7_s1) + (rMatrixB_2_8 * rMPC_lambda_k7_s2) + (rMatrixB_3_8 * rMPC_lambda_k7_s3) + (rMatrixB_4_8 * rMPC_lambda_k7_s4) + (rMatrixB_5_8 * rMPC_lambda_k7_s5) + (rMatrixB_6_8 * rMPC_lambda_k7_s6) + (rMatrixB_7_8 * rMPC_lambda_k7_s7) + (rMatrixB_8_8 * rMPC_lambda_k7_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k6_u8);

(* Stage k=6 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k6_u1 := rMPC_u_pred_k6_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u1);
rMPC_u_pred_k6_u2 := rMPC_u_pred_k6_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u2);
rMPC_u_pred_k6_u3 := rMPC_u_pred_k6_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u3);
rMPC_u_pred_k6_u4 := rMPC_u_pred_k6_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u4);
rMPC_u_pred_k6_u5 := rMPC_u_pred_k6_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u5);
rMPC_u_pred_k6_u6 := rMPC_u_pred_k6_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u6);
rMPC_u_pred_k6_u7 := rMPC_u_pred_k6_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u7);
rMPC_u_pred_k6_u8 := rMPC_u_pred_k6_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k6_u8);

(* Stage k=6 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k6_u1 > 8.0 THEN rMPC_u_pred_k6_u1 := 8.0; ELSIF rMPC_u_pred_k6_u1 < 4.0 THEN rMPC_u_pred_k6_u1 := 4.0; END_IF;
IF rMPC_u_pred_k6_u2 > 30.0 THEN rMPC_u_pred_k6_u2 := 30.0; ELSIF rMPC_u_pred_k6_u2 < -30.0 THEN rMPC_u_pred_k6_u2 := -30.0; END_IF;
IF rMPC_u_pred_k6_u3 > 5000.0 THEN rMPC_u_pred_k6_u3 := 5000.0; ELSIF rMPC_u_pred_k6_u3 < 1000.0 THEN rMPC_u_pred_k6_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k6_u4 > 500.0 THEN rMPC_u_pred_k6_u4 := 500.0; ELSIF rMPC_u_pred_k6_u4 < -500.0 THEN rMPC_u_pred_k6_u4 := -500.0; END_IF;
IF rMPC_u_pred_k6_u5 > 2200.0 THEN rMPC_u_pred_k6_u5 := 2200.0; ELSIF rMPC_u_pred_k6_u5 < 600.0 THEN rMPC_u_pred_k6_u5 := 600.0; END_IF;
IF rMPC_u_pred_k6_u6 > 5.0 THEN rMPC_u_pred_k6_u6 := 5.0; ELSIF rMPC_u_pred_k6_u6 < -5.0 THEN rMPC_u_pred_k6_u6 := -5.0; END_IF;
IF rMPC_u_pred_k6_u7 > 81.0 THEN rMPC_u_pred_k6_u7 := 81.0; ELSIF rMPC_u_pred_k6_u7 < 76.0 THEN rMPC_u_pred_k6_u7 := 76.0; END_IF;
IF rMPC_u_pred_k6_u8 > 100.0 THEN rMPC_u_pred_k6_u8 := 100.0; ELSIF rMPC_u_pred_k6_u8 < 0.0 THEN rMPC_u_pred_k6_u8 := 0.0; END_IF;

(* Stage k=7 Control Gradients: grad_u = B^T * lambda[8] + 2 * R * u[7] *)
rMPC_grad_k7_u1 := ((rMatrixB_1_1 * rMPC_lambda_k8_s1) + (rMatrixB_2_1 * rMPC_lambda_k8_s2) + (rMatrixB_3_1 * rMPC_lambda_k8_s3) + (rMatrixB_4_1 * rMPC_lambda_k8_s4) + (rMatrixB_5_1 * rMPC_lambda_k8_s5) + (rMatrixB_6_1 * rMPC_lambda_k8_s6) + (rMatrixB_7_1 * rMPC_lambda_k8_s7) + (rMatrixB_8_1 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_1 * rMPC_u_pred_k7_u1);
rMPC_grad_k7_u2 := ((rMatrixB_1_2 * rMPC_lambda_k8_s1) + (rMatrixB_2_2 * rMPC_lambda_k8_s2) + (rMatrixB_3_2 * rMPC_lambda_k8_s3) + (rMatrixB_4_2 * rMPC_lambda_k8_s4) + (rMatrixB_5_2 * rMPC_lambda_k8_s5) + (rMatrixB_6_2 * rMPC_lambda_k8_s6) + (rMatrixB_7_2 * rMPC_lambda_k8_s7) + (rMatrixB_8_2 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_2 * rMPC_u_pred_k7_u2);
rMPC_grad_k7_u3 := ((rMatrixB_1_3 * rMPC_lambda_k8_s1) + (rMatrixB_2_3 * rMPC_lambda_k8_s2) + (rMatrixB_3_3 * rMPC_lambda_k8_s3) + (rMatrixB_4_3 * rMPC_lambda_k8_s4) + (rMatrixB_5_3 * rMPC_lambda_k8_s5) + (rMatrixB_6_3 * rMPC_lambda_k8_s6) + (rMatrixB_7_3 * rMPC_lambda_k8_s7) + (rMatrixB_8_3 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_3 * rMPC_u_pred_k7_u3);
rMPC_grad_k7_u4 := ((rMatrixB_1_4 * rMPC_lambda_k8_s1) + (rMatrixB_2_4 * rMPC_lambda_k8_s2) + (rMatrixB_3_4 * rMPC_lambda_k8_s3) + (rMatrixB_4_4 * rMPC_lambda_k8_s4) + (rMatrixB_5_4 * rMPC_lambda_k8_s5) + (rMatrixB_6_4 * rMPC_lambda_k8_s6) + (rMatrixB_7_4 * rMPC_lambda_k8_s7) + (rMatrixB_8_4 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_4 * rMPC_u_pred_k7_u4);
rMPC_grad_k7_u5 := ((rMatrixB_1_5 * rMPC_lambda_k8_s1) + (rMatrixB_2_5 * rMPC_lambda_k8_s2) + (rMatrixB_3_5 * rMPC_lambda_k8_s3) + (rMatrixB_4_5 * rMPC_lambda_k8_s4) + (rMatrixB_5_5 * rMPC_lambda_k8_s5) + (rMatrixB_6_5 * rMPC_lambda_k8_s6) + (rMatrixB_7_5 * rMPC_lambda_k8_s7) + (rMatrixB_8_5 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_5 * rMPC_u_pred_k7_u5);
rMPC_grad_k7_u6 := ((rMatrixB_1_6 * rMPC_lambda_k8_s1) + (rMatrixB_2_6 * rMPC_lambda_k8_s2) + (rMatrixB_3_6 * rMPC_lambda_k8_s3) + (rMatrixB_4_6 * rMPC_lambda_k8_s4) + (rMatrixB_5_6 * rMPC_lambda_k8_s5) + (rMatrixB_6_6 * rMPC_lambda_k8_s6) + (rMatrixB_7_6 * rMPC_lambda_k8_s7) + (rMatrixB_8_6 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_6 * rMPC_u_pred_k7_u6);
rMPC_grad_k7_u7 := ((rMatrixB_1_7 * rMPC_lambda_k8_s1) + (rMatrixB_2_7 * rMPC_lambda_k8_s2) + (rMatrixB_3_7 * rMPC_lambda_k8_s3) + (rMatrixB_4_7 * rMPC_lambda_k8_s4) + (rMatrixB_5_7 * rMPC_lambda_k8_s5) + (rMatrixB_6_7 * rMPC_lambda_k8_s6) + (rMatrixB_7_7 * rMPC_lambda_k8_s7) + (rMatrixB_8_7 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_7 * rMPC_u_pred_k7_u7);
rMPC_grad_k7_u8 := ((rMatrixB_1_8 * rMPC_lambda_k8_s1) + (rMatrixB_2_8 * rMPC_lambda_k8_s2) + (rMatrixB_3_8 * rMPC_lambda_k8_s3) + (rMatrixB_4_8 * rMPC_lambda_k8_s4) + (rMatrixB_5_8 * rMPC_lambda_k8_s5) + (rMatrixB_6_8 * rMPC_lambda_k8_s6) + (rMatrixB_7_8 * rMPC_lambda_k8_s7) + (rMatrixB_8_8 * rMPC_lambda_k8_s8)) + (2.0 * rWeightR_8 * rMPC_u_pred_k7_u8);

(* Stage k=7 Gradient Update Step: u_new = u - alpha * grad_u *)
rMPC_u_pred_k7_u1 := rMPC_u_pred_k7_u1 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u1);
rMPC_u_pred_k7_u2 := rMPC_u_pred_k7_u2 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u2);
rMPC_u_pred_k7_u3 := rMPC_u_pred_k7_u3 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u3);
rMPC_u_pred_k7_u4 := rMPC_u_pred_k7_u4 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u4);
rMPC_u_pred_k7_u5 := rMPC_u_pred_k7_u5 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u5);
rMPC_u_pred_k7_u6 := rMPC_u_pred_k7_u6 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u6);
rMPC_u_pred_k7_u7 := rMPC_u_pred_k7_u7 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u7);
rMPC_u_pred_k7_u8 := rMPC_u_pred_k7_u8 - (rMPC_StepSize_Alpha * rMPC_grad_k7_u8);

(* Stage k=7 Actuator Box & Slew Rate Saturation Clamping *)
IF rMPC_u_pred_k7_u1 > 8.0 THEN rMPC_u_pred_k7_u1 := 8.0; ELSIF rMPC_u_pred_k7_u1 < 4.0 THEN rMPC_u_pred_k7_u1 := 4.0; END_IF;
IF rMPC_u_pred_k7_u2 > 30.0 THEN rMPC_u_pred_k7_u2 := 30.0; ELSIF rMPC_u_pred_k7_u2 < -30.0 THEN rMPC_u_pred_k7_u2 := -30.0; END_IF;
IF rMPC_u_pred_k7_u3 > 5000.0 THEN rMPC_u_pred_k7_u3 := 5000.0; ELSIF rMPC_u_pred_k7_u3 < 1000.0 THEN rMPC_u_pred_k7_u3 := 1000.0; END_IF;
IF rMPC_u_pred_k7_u4 > 500.0 THEN rMPC_u_pred_k7_u4 := 500.0; ELSIF rMPC_u_pred_k7_u4 < -500.0 THEN rMPC_u_pred_k7_u4 := -500.0; END_IF;
IF rMPC_u_pred_k7_u5 > 2200.0 THEN rMPC_u_pred_k7_u5 := 2200.0; ELSIF rMPC_u_pred_k7_u5 < 600.0 THEN rMPC_u_pred_k7_u5 := 600.0; END_IF;
IF rMPC_u_pred_k7_u6 > 5.0 THEN rMPC_u_pred_k7_u6 := 5.0; ELSIF rMPC_u_pred_k7_u6 < -5.0 THEN rMPC_u_pred_k7_u6 := -5.0; END_IF;
IF rMPC_u_pred_k7_u7 > 81.0 THEN rMPC_u_pred_k7_u7 := 81.0; ELSIF rMPC_u_pred_k7_u7 < 76.0 THEN rMPC_u_pred_k7_u7 := 76.0; END_IF;
IF rMPC_u_pred_k7_u8 > 100.0 THEN rMPC_u_pred_k7_u8 := 100.0; ELSIF rMPC_u_pred_k7_u8 < 0.0 THEN rMPC_u_pred_k7_u8 := 0.0; END_IF;

(* Step 5: Evaluate Total Cumulative Quadratic Objective Cost J *)
rMPC_TotalObjectiveCost := 0.0;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k0_s1 * rMPC_x_pred_k0_s1) + (rWeightQ_2 * rMPC_x_pred_k0_s2 * rMPC_x_pred_k0_s2) + (rWeightQ_3 * rMPC_x_pred_k0_s3 * rMPC_x_pred_k0_s3) + (rWeightQ_4 * rMPC_x_pred_k0_s4 * rMPC_x_pred_k0_s4) + (rWeightQ_5 * rMPC_x_pred_k0_s5 * rMPC_x_pred_k0_s5) + (rWeightQ_6 * rMPC_x_pred_k0_s6 * rMPC_x_pred_k0_s6) + (rWeightQ_7 * rMPC_x_pred_k0_s7 * rMPC_x_pred_k0_s7) + (rWeightQ_8 * rMPC_x_pred_k0_s8 * rMPC_x_pred_k0_s8)) + ((rWeightR_1 * rMPC_u_pred_k0_u1 * rMPC_u_pred_k0_u1) + (rWeightR_2 * rMPC_u_pred_k0_u2 * rMPC_u_pred_k0_u2) + (rWeightR_3 * rMPC_u_pred_k0_u3 * rMPC_u_pred_k0_u3) + (rWeightR_4 * rMPC_u_pred_k0_u4 * rMPC_u_pred_k0_u4) + (rWeightR_5 * rMPC_u_pred_k0_u5 * rMPC_u_pred_k0_u5) + (rWeightR_6 * rMPC_u_pred_k0_u6 * rMPC_u_pred_k0_u6) + (rWeightR_7 * rMPC_u_pred_k0_u7 * rMPC_u_pred_k0_u7) + (rWeightR_8 * rMPC_u_pred_k0_u8 * rMPC_u_pred_k0_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k1_s1 * rMPC_x_pred_k1_s1) + (rWeightQ_2 * rMPC_x_pred_k1_s2 * rMPC_x_pred_k1_s2) + (rWeightQ_3 * rMPC_x_pred_k1_s3 * rMPC_x_pred_k1_s3) + (rWeightQ_4 * rMPC_x_pred_k1_s4 * rMPC_x_pred_k1_s4) + (rWeightQ_5 * rMPC_x_pred_k1_s5 * rMPC_x_pred_k1_s5) + (rWeightQ_6 * rMPC_x_pred_k1_s6 * rMPC_x_pred_k1_s6) + (rWeightQ_7 * rMPC_x_pred_k1_s7 * rMPC_x_pred_k1_s7) + (rWeightQ_8 * rMPC_x_pred_k1_s8 * rMPC_x_pred_k1_s8)) + ((rWeightR_1 * rMPC_u_pred_k1_u1 * rMPC_u_pred_k1_u1) + (rWeightR_2 * rMPC_u_pred_k1_u2 * rMPC_u_pred_k1_u2) + (rWeightR_3 * rMPC_u_pred_k1_u3 * rMPC_u_pred_k1_u3) + (rWeightR_4 * rMPC_u_pred_k1_u4 * rMPC_u_pred_k1_u4) + (rWeightR_5 * rMPC_u_pred_k1_u5 * rMPC_u_pred_k1_u5) + (rWeightR_6 * rMPC_u_pred_k1_u6 * rMPC_u_pred_k1_u6) + (rWeightR_7 * rMPC_u_pred_k1_u7 * rMPC_u_pred_k1_u7) + (rWeightR_8 * rMPC_u_pred_k1_u8 * rMPC_u_pred_k1_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k2_s1 * rMPC_x_pred_k2_s1) + (rWeightQ_2 * rMPC_x_pred_k2_s2 * rMPC_x_pred_k2_s2) + (rWeightQ_3 * rMPC_x_pred_k2_s3 * rMPC_x_pred_k2_s3) + (rWeightQ_4 * rMPC_x_pred_k2_s4 * rMPC_x_pred_k2_s4) + (rWeightQ_5 * rMPC_x_pred_k2_s5 * rMPC_x_pred_k2_s5) + (rWeightQ_6 * rMPC_x_pred_k2_s6 * rMPC_x_pred_k2_s6) + (rWeightQ_7 * rMPC_x_pred_k2_s7 * rMPC_x_pred_k2_s7) + (rWeightQ_8 * rMPC_x_pred_k2_s8 * rMPC_x_pred_k2_s8)) + ((rWeightR_1 * rMPC_u_pred_k2_u1 * rMPC_u_pred_k2_u1) + (rWeightR_2 * rMPC_u_pred_k2_u2 * rMPC_u_pred_k2_u2) + (rWeightR_3 * rMPC_u_pred_k2_u3 * rMPC_u_pred_k2_u3) + (rWeightR_4 * rMPC_u_pred_k2_u4 * rMPC_u_pred_k2_u4) + (rWeightR_5 * rMPC_u_pred_k2_u5 * rMPC_u_pred_k2_u5) + (rWeightR_6 * rMPC_u_pred_k2_u6 * rMPC_u_pred_k2_u6) + (rWeightR_7 * rMPC_u_pred_k2_u7 * rMPC_u_pred_k2_u7) + (rWeightR_8 * rMPC_u_pred_k2_u8 * rMPC_u_pred_k2_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k3_s1 * rMPC_x_pred_k3_s1) + (rWeightQ_2 * rMPC_x_pred_k3_s2 * rMPC_x_pred_k3_s2) + (rWeightQ_3 * rMPC_x_pred_k3_s3 * rMPC_x_pred_k3_s3) + (rWeightQ_4 * rMPC_x_pred_k3_s4 * rMPC_x_pred_k3_s4) + (rWeightQ_5 * rMPC_x_pred_k3_s5 * rMPC_x_pred_k3_s5) + (rWeightQ_6 * rMPC_x_pred_k3_s6 * rMPC_x_pred_k3_s6) + (rWeightQ_7 * rMPC_x_pred_k3_s7 * rMPC_x_pred_k3_s7) + (rWeightQ_8 * rMPC_x_pred_k3_s8 * rMPC_x_pred_k3_s8)) + ((rWeightR_1 * rMPC_u_pred_k3_u1 * rMPC_u_pred_k3_u1) + (rWeightR_2 * rMPC_u_pred_k3_u2 * rMPC_u_pred_k3_u2) + (rWeightR_3 * rMPC_u_pred_k3_u3 * rMPC_u_pred_k3_u3) + (rWeightR_4 * rMPC_u_pred_k3_u4 * rMPC_u_pred_k3_u4) + (rWeightR_5 * rMPC_u_pred_k3_u5 * rMPC_u_pred_k3_u5) + (rWeightR_6 * rMPC_u_pred_k3_u6 * rMPC_u_pred_k3_u6) + (rWeightR_7 * rMPC_u_pred_k3_u7 * rMPC_u_pred_k3_u7) + (rWeightR_8 * rMPC_u_pred_k3_u8 * rMPC_u_pred_k3_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k4_s1 * rMPC_x_pred_k4_s1) + (rWeightQ_2 * rMPC_x_pred_k4_s2 * rMPC_x_pred_k4_s2) + (rWeightQ_3 * rMPC_x_pred_k4_s3 * rMPC_x_pred_k4_s3) + (rWeightQ_4 * rMPC_x_pred_k4_s4 * rMPC_x_pred_k4_s4) + (rWeightQ_5 * rMPC_x_pred_k4_s5 * rMPC_x_pred_k4_s5) + (rWeightQ_6 * rMPC_x_pred_k4_s6 * rMPC_x_pred_k4_s6) + (rWeightQ_7 * rMPC_x_pred_k4_s7 * rMPC_x_pred_k4_s7) + (rWeightQ_8 * rMPC_x_pred_k4_s8 * rMPC_x_pred_k4_s8)) + ((rWeightR_1 * rMPC_u_pred_k4_u1 * rMPC_u_pred_k4_u1) + (rWeightR_2 * rMPC_u_pred_k4_u2 * rMPC_u_pred_k4_u2) + (rWeightR_3 * rMPC_u_pred_k4_u3 * rMPC_u_pred_k4_u3) + (rWeightR_4 * rMPC_u_pred_k4_u4 * rMPC_u_pred_k4_u4) + (rWeightR_5 * rMPC_u_pred_k4_u5 * rMPC_u_pred_k4_u5) + (rWeightR_6 * rMPC_u_pred_k4_u6 * rMPC_u_pred_k4_u6) + (rWeightR_7 * rMPC_u_pred_k4_u7 * rMPC_u_pred_k4_u7) + (rWeightR_8 * rMPC_u_pred_k4_u8 * rMPC_u_pred_k4_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k5_s1 * rMPC_x_pred_k5_s1) + (rWeightQ_2 * rMPC_x_pred_k5_s2 * rMPC_x_pred_k5_s2) + (rWeightQ_3 * rMPC_x_pred_k5_s3 * rMPC_x_pred_k5_s3) + (rWeightQ_4 * rMPC_x_pred_k5_s4 * rMPC_x_pred_k5_s4) + (rWeightQ_5 * rMPC_x_pred_k5_s5 * rMPC_x_pred_k5_s5) + (rWeightQ_6 * rMPC_x_pred_k5_s6 * rMPC_x_pred_k5_s6) + (rWeightQ_7 * rMPC_x_pred_k5_s7 * rMPC_x_pred_k5_s7) + (rWeightQ_8 * rMPC_x_pred_k5_s8 * rMPC_x_pred_k5_s8)) + ((rWeightR_1 * rMPC_u_pred_k5_u1 * rMPC_u_pred_k5_u1) + (rWeightR_2 * rMPC_u_pred_k5_u2 * rMPC_u_pred_k5_u2) + (rWeightR_3 * rMPC_u_pred_k5_u3 * rMPC_u_pred_k5_u3) + (rWeightR_4 * rMPC_u_pred_k5_u4 * rMPC_u_pred_k5_u4) + (rWeightR_5 * rMPC_u_pred_k5_u5 * rMPC_u_pred_k5_u5) + (rWeightR_6 * rMPC_u_pred_k5_u6 * rMPC_u_pred_k5_u6) + (rWeightR_7 * rMPC_u_pred_k5_u7 * rMPC_u_pred_k5_u7) + (rWeightR_8 * rMPC_u_pred_k5_u8 * rMPC_u_pred_k5_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k6_s1 * rMPC_x_pred_k6_s1) + (rWeightQ_2 * rMPC_x_pred_k6_s2 * rMPC_x_pred_k6_s2) + (rWeightQ_3 * rMPC_x_pred_k6_s3 * rMPC_x_pred_k6_s3) + (rWeightQ_4 * rMPC_x_pred_k6_s4 * rMPC_x_pred_k6_s4) + (rWeightQ_5 * rMPC_x_pred_k6_s5 * rMPC_x_pred_k6_s5) + (rWeightQ_6 * rMPC_x_pred_k6_s6 * rMPC_x_pred_k6_s6) + (rWeightQ_7 * rMPC_x_pred_k6_s7 * rMPC_x_pred_k6_s7) + (rWeightQ_8 * rMPC_x_pred_k6_s8 * rMPC_x_pred_k6_s8)) + ((rWeightR_1 * rMPC_u_pred_k6_u1 * rMPC_u_pred_k6_u1) + (rWeightR_2 * rMPC_u_pred_k6_u2 * rMPC_u_pred_k6_u2) + (rWeightR_3 * rMPC_u_pred_k6_u3 * rMPC_u_pred_k6_u3) + (rWeightR_4 * rMPC_u_pred_k6_u4 * rMPC_u_pred_k6_u4) + (rWeightR_5 * rMPC_u_pred_k6_u5 * rMPC_u_pred_k6_u5) + (rWeightR_6 * rMPC_u_pred_k6_u6 * rMPC_u_pred_k6_u6) + (rWeightR_7 * rMPC_u_pred_k6_u7 * rMPC_u_pred_k6_u7) + (rWeightR_8 * rMPC_u_pred_k6_u8 * rMPC_u_pred_k6_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightQ_1 * rMPC_x_pred_k7_s1 * rMPC_x_pred_k7_s1) + (rWeightQ_2 * rMPC_x_pred_k7_s2 * rMPC_x_pred_k7_s2) + (rWeightQ_3 * rMPC_x_pred_k7_s3 * rMPC_x_pred_k7_s3) + (rWeightQ_4 * rMPC_x_pred_k7_s4 * rMPC_x_pred_k7_s4) + (rWeightQ_5 * rMPC_x_pred_k7_s5 * rMPC_x_pred_k7_s5) + (rWeightQ_6 * rMPC_x_pred_k7_s6 * rMPC_x_pred_k7_s6) + (rWeightQ_7 * rMPC_x_pred_k7_s7 * rMPC_x_pred_k7_s7) + (rWeightQ_8 * rMPC_x_pred_k7_s8 * rMPC_x_pred_k7_s8)) + ((rWeightR_1 * rMPC_u_pred_k7_u1 * rMPC_u_pred_k7_u1) + (rWeightR_2 * rMPC_u_pred_k7_u2 * rMPC_u_pred_k7_u2) + (rWeightR_3 * rMPC_u_pred_k7_u3 * rMPC_u_pred_k7_u3) + (rWeightR_4 * rMPC_u_pred_k7_u4 * rMPC_u_pred_k7_u4) + (rWeightR_5 * rMPC_u_pred_k7_u5 * rMPC_u_pred_k7_u5) + (rWeightR_6 * rMPC_u_pred_k7_u6 * rMPC_u_pred_k7_u6) + (rWeightR_7 * rMPC_u_pred_k7_u7 * rMPC_u_pred_k7_u7) + (rWeightR_8 * rMPC_u_pred_k7_u8 * rMPC_u_pred_k7_u8));
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ((rWeightP_1 * rMPC_x_pred_k8_s1 * rMPC_x_pred_k8_s1) + (rWeightP_2 * rMPC_x_pred_k8_s2 * rMPC_x_pred_k8_s2) + (rWeightP_3 * rMPC_x_pred_k8_s3 * rMPC_x_pred_k8_s3) + (rWeightP_4 * rMPC_x_pred_k8_s4 * rMPC_x_pred_k8_s4) + (rWeightP_5 * rMPC_x_pred_k8_s5 * rMPC_x_pred_k8_s5) + (rWeightP_6 * rMPC_x_pred_k8_s6 * rMPC_x_pred_k8_s6) + (rWeightP_7 * rMPC_x_pred_k8_s7 * rMPC_x_pred_k8_s7) + (rWeightP_8 * rMPC_x_pred_k8_s8 * rMPC_x_pred_k8_s8));

(* Step 6: Receding Horizon Dispatch - Commit Stage k=0 Control Vector to Actuators *)
IF bExecuteAlignmentSystem AND (NOT bFaultTripped) AND (NOT bEmergencyStopTripped) THEN
    rTurntableFloatPressure_Cmd := rMPC_u_pred_k0_u1;
    rSteeringRobotTorque_Cmd := rMPC_u_pred_k0_u2;
    rGantry_X_Position_Cmd_mm := rMPC_u_pred_k0_u3;
    rGantry_Y_Position_Cmd_mm := rMPC_u_pred_k0_u4;
    rGantry_Z_Position_Cmd_mm := rMPC_u_pred_k0_u5;
    rGantry_Yaw_Angle_Cmd_deg := rMPC_u_pred_k0_u6;
    rRadarTargetSimulator_Frequency_Cmd_GHz := rMPC_u_pred_k0_u7;
    rCameraIlluminationPanel_PWM_pct := rMPC_u_pred_k0_u8;
ELSE
    (* Fail-Safe Hold / Neutral Safe Commands *)
    rTurntableFloatPressure_Cmd := 0.0;
    rSteeringRobotTorque_Cmd := 0.0;
    rRadarTargetSimulator_Frequency_Cmd_GHz := 77.0;
    rCameraIlluminationPanel_PWM_pct := 0.0;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                                *)
(* ==================================================================================================================== *)
(* Deterministic 16-Stage sequential execution managing complete end-of-line chassis alignment and active ADAS           *)
(* calibration takt time progression (Target = 48.0 [s] total cycle duration).                                          *)
(* Includes dwell timers, safety permissives, actuator command triggers, and diagnostic state strings.                  *)
(* ==================================================================================================================== *)

(* Master Elapsed Cycle Duration Accumulator *)
IF bSystemBusy THEN
    rCellCycleTimeElapsed_s := rCellCycleTimeElapsed_s + (rPLCScanCycleTimeMs / 1000.0);
ELSE
    rCellCycleTimeElapsed_s := 0.0;
END_IF;

(* Safety Circuit Interlock Trip Override *)
IF bEmergencyStopTripped OR bFaultTripped THEN
    iCurrentPackMLState := 0; (* Direct trip to STOPPED *)
END_IF;

CASE iCurrentPackMLState OF
    0: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 0: STOPPED / SYSTEM UNINITIALIZED OR SAFETY TRIPPED                                             *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '0: STOPPED';
       bSystemReady := FALSE;
       bSystemBusy := FALSE;
       bFL_TurntableFloat_Cmd := FALSE;
       bFR_TurntableFloat_Cmd := FALSE;
       bRL_TurntableFloat_Cmd := FALSE;
       bRR_TurntableFloat_Cmd := FALSE;
       bFL_TurntableLock_Cmd := TRUE; (* Turntables mechanically locked for safe park *)
       bFR_TurntableLock_Cmd := TRUE;
       bRL_TurntableLock_Cmd := TRUE;
       bRR_TurntableLock_Cmd := TRUE;
       bSteeringRobotExtend_Cmd := FALSE;
       bSteeringRobotClamp_Cmd := FALSE;
       bRadarTargetSimulator_Enable := FALSE;
       rCameraIlluminationPanel_PWM_pct := 0.0;
       bCAN_FD_SAS_ZeroCalibReq := FALSE;
       bCAN_FD_RadarBoresightBurnReq := FALSE;
       bDoIP_CameraExtrinsicsBurnReq := FALSE;
       bOperatorTieRodAdjustmentReq := FALSE;
       bOperatorCamberAdjustmentReq := FALSE;

       tonEStopResetQualify(IN := bResetSystemFaults AND bSafetySystemHealthy_PL_e AND (NOT bEmergencyStopTripped), PT := T#100MS);
       IF tonEStopResetQualify.Q THEN
           bFaultTripped := FALSE;
           iCurrentPackMLState := 1; (* Transition to RESETTING *)
       END_IF;

    1: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 1: RESETTING / SUBSYSTEM HOMING & SELF-TEST                                                      *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '1: RESETTING';
       bSystemReady := FALSE;
       bSystemBusy := TRUE;
       tonStateDwell(IN := TRUE, PT := T#1500MS);

       (* Verify pneumatic pressure and sensor triad validities *)
       IF tonStateDwell.Q THEN
           tonStateDwell(IN := FALSE, PT := T#10MS);
           IF (rTurntablePneumaticAirSupply_bar >= 5.5) AND (NOT bTMR_FL_Force_Critical_Fail) AND
              (NOT bTMR_Gantry_X_Critical_Fail) AND (NOT bTMR_Steer_Critical_Fail) THEN
               iCurrentPackMLState := 2; (* Transition to IDLE *)
           ELSE
               bFaultTripped := TRUE;
               iCurrentPackMLState := 0;
           END_IF;
       END_IF;

    2: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 2: IDLE / READY FOR VEHICLE INGESTION                                                            *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '2: IDLE';
       bSystemReady := TRUE;
       bSystemBusy := FALSE;
       bOverallTestPassed := FALSE;
       bAlignmentInTolerance := FALSE;
       bADASCalibrationPass := FALSE;

       IF bExecuteAlignmentSystem AND bVehicleInPositionPermissive AND bStartAutomaticSequence THEN
           bSystemReady := FALSE;
           bSystemBusy := TRUE;
           iCurrentPackMLState := 3; (* Transition to STARTING *)
       END_IF;

    3: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 3: STARTING / VEHICLE CENTERING ROLLERS ENGAGE                                                   *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '3: STARTING';
       bSystemBusy := TRUE;
       tonVehicleDriveOnSettle(IN := TRUE, PT := T#1200MS);

       IF tonVehicleDriveOnSettle.Q THEN
           tonVehicleDriveOnSettle(IN := FALSE, PT := T#10MS);
           iCurrentPackMLState := 4; (* Transition to TURNTABLE FLOAT *)
       END_IF;

    4: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 4: EXECUTE / TURNTABLES PNEUMATIC FLOAT LEVITATION & SCRUB STRESS RELEASE                       *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '4: TURNTABLE_FLOAT';
       bFL_TurntableLock_Cmd := FALSE; (* Unlock mechanical centering clamps *)
       bFR_TurntableLock_Cmd := FALSE;
       bRL_TurntableLock_Cmd := FALSE;
       bRR_TurntableLock_Cmd := FALSE;
       bFL_TurntableFloat_Cmd := TRUE; (* Energize air cushion levitation solenoids *)
       bFR_TurntableFloat_Cmd := TRUE;
       bRL_TurntableFloat_Cmd := TRUE;
       bRR_TurntableFloat_Cmd := TRUE;
       rTurntableFloatPressure_Cmd := 6.2; (* 6.2 bar active floating pressure *)

       tonTurntableFloatRelease(IN := TRUE, PT := T#1800MS);
       IF tonTurntableFloatRelease.Q THEN
           tonTurntableFloatRelease(IN := FALSE, PT := T#10MS);
           iCurrentPackMLState := 5; (* Transition to RIDE HEIGHT MEASUREMENT *)
       END_IF;

    5: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 5: EXECUTE_HEIGHT / 4-POINT VEHICLE RIDE HEIGHT LVDT MEASUREMENT                                 *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '5: RIDE_HEIGHT_AUDIT';
       tonRideHeightAudit(IN := TRUE, PT := T#1000MS);

       IF tonRideHeightAudit.Q THEN
           tonRideHeightAudit(IN := FALSE, PT := T#10MS);
           IF bBypassRideHeightChecks OR
              ((ABS(rFrontAxleRideHeightAvg_mm - rTarget_RideHeightNominal_mm) <= rTolerance_RideHeight_mm) AND
               (ABS(rSuspensionCrossLevelDelta_mm) <= 15.0)) THEN
               iCurrentPackMLState := 6; (* Transition to STEERING WHEEL ROBOT *)
           ELSE
               bFaultTripped := TRUE; (* Suspension sag or chassis twist out of specification *)
               iCurrentPackMLState := 0;
           END_IF;
       END_IF;

    6: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 6: EXECUTE_STEERING_ROBOT / STEERING WHEEL ROBOT INSERTION, ZERO SEARCH & LOCK                   *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '6: STEER_ROBOT_CLAMP';
       bSteeringRobotExtend_Cmd := TRUE;
       bSteeringRobotClamp_Cmd := TRUE;
       rSteeringRobotTargetAngle_Cmd := 0.000; (* Commanded mechanical center zero *)
       rSteeringRobotTorque_Cmd := 18.0; (* 18.0 Nm rigid holding torque *)

       tonSteeringRobotSearchCenter(IN := TRUE, PT := T#2000MS);
       IF tonSteeringRobotSearchCenter.Q THEN
           tonSteeringRobotSearchCenter(IN := FALSE, PT := T#10MS);
           IF ABS(rTMR_Steer_VotedValue) <= 0.100 THEN
               iCurrentPackMLState := 7; (* Transition to OPTICAL RUNOUT COMP *)
           ELSE
               bFaultTripped := TRUE;
               iCurrentPackMLState := 0;
           END_IF;
       END_IF;

    7: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 7: EXECUTE_OPTICAL_ALIGN / 3D OPTICAL WHEEL CLAMP RUNOUT COMPENSATION ROLL                      *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '7: RUNOUT_COMP_ROLL';
       tonOpticalRunoutCompRoll(IN := TRUE, PT := T#2500MS);

       IF tonOpticalRunoutCompRoll.Q OR bRunoutCompensationDone THEN
           tonOpticalRunoutCompRoll(IN := FALSE, PT := T#10MS);
           iCurrentPackMLState := 8; (* Transition to CHASSIS KINEMATICS SOLVER *)
       END_IF;

    8: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 8: EXECUTE_CHASSIS_KINEMATICS / 4-WHEEL GEOMETRIC TOE, CAMBER, CASTER SOLVER                    *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '8: CHASSIS_GEOMETRY_SOLVE';
       tonChassisGeometryCompute(IN := TRUE, PT := T#1200MS);

       IF tonChassisGeometryCompute.Q THEN
           tonChassisGeometryCompute(IN := FALSE, PT := T#10MS);
           (* Evaluate if chassis toe and camber are within manufacturing tolerance *)
           IF (ABS(rFrontTotalToe_PV - rTarget_FrontTotalToe_deg) <= rTolerance_FrontIndividualToe_deg) AND
              (ABS(rRearTotalToe_PV - rTarget_RearTotalToe_deg) <= rTolerance_RearIndividualToe_deg) AND
              (ABS(rVehicleThrustAngle_PV) <= rMaxPermissibleThrustAngle_deg) THEN
               bAlignmentInTolerance := TRUE;
               bOperatorTieRodAdjustmentReq := FALSE;
               iCurrentPackMLState := 10; (* Bypass adjustment -> Go to ADAS Gantry Position *)
           ELSE
               bAlignmentInTolerance := FALSE;
               bOperatorTieRodAdjustmentReq := TRUE;
               iCurrentPackMLState := 9; (* Transition to TIE-ROD ADJUSTMENT GUIDANCE *)
           END_IF;
       END_IF;

    9: (* ------------------------------------------------------------------------------------------------------ *)
       (* STATE 9: EXECUTE_TIE_ROD_ADJUST / MANUAL OR ROBOTIC TIE-ROD TURNBUCKLE ADJUSTMENT                     *)
       (* ------------------------------------------------------------------------------------------------------ *)
       sCurrentPackMLStateName := '9: TIE_ROD_ADJUST';
       bOperatorTieRodAdjustmentReq := TRUE;
       tonTieRodAdjustmentGuidance(IN := (ABS(rFrontTotalToe_PV - rTarget_FrontTotalToe_deg) <= rTolerance_FrontIndividualToe_deg) AND
                                         (ABS(rRearTotalToe_PV - rTarget_RearTotalToe_deg) <= rTolerance_RearIndividualToe_deg) AND
                                         (ABS(rVehicleThrustAngle_PV) <= rMaxPermissibleThrustAngle_deg), PT := T#1000MS);

       IF tonTieRodAdjustmentGuidance.Q THEN
           tonTieRodAdjustmentGuidance(IN := FALSE, PT := T#10MS);
           bOperatorTieRodAdjustmentReq := FALSE;
           bAlignmentInTolerance := TRUE;
           iCurrentPackMLState := 10; (* Transition to ADAS GANTRY POSITION *)
       END_IF;

    10: (* ----------------------------------------------------------------------------------------------------- *)
        (* STATE 10: EXECUTE_GANTRY_POSITION / ADAS MULTI-AXIS TARGET GANTRY SERVO DEPLOYMENT                    *)
        (* ----------------------------------------------------------------------------------------------------- *)
        sCurrentPackMLStateName := '10: GANTRY_SERVO_DEPLOY';
        rGantry_X_Position_Cmd_mm := rTarget_GantryX_Distance_mm;
        rGantry_Y_Position_Cmd_mm := 0.0; (* Aligned with vehicle centerline *)
        rGantry_Z_Position_Cmd_mm := rTarget_GantryZ_Elevation_mm;
        rGantry_Yaw_Angle_Cmd_deg := rVehicleThrustAngle_PV; (* Gantry square to vehicle thrust line *)

        bGantry_InTargetPosition := (ABS(rTMR_Gantry_X_VotedValue - rTarget_GantryX_Distance_mm) <= rTolerance_GantryAlignment_mm) AND
                                    (ABS(rTMR_Gantry_Y_VotedValue) <= rTolerance_GantryAlignment_mm) AND
                                    (ABS(rTMR_Gantry_Z_VotedValue - rTarget_GantryZ_Elevation_mm) <= rTolerance_GantryAlignment_mm) AND
                                    (ABS(rTMR_Gantry_Yaw_VotedValue - rVehicleThrustAngle_PV) <= 0.050);

        tonGantryServoPositioning(IN := bGantry_InTargetPosition, PT := T#1500MS);
        IF tonGantryServoPositioning.Q THEN
            tonGantryServoPositioning(IN := FALSE, PT := T#10MS);
            IF bBypassADASRadarCalibration THEN
                iCurrentPackMLState := 12; (* Skip radar -> Go to Camera *)
            ELSE
                iCurrentPackMLState := 11; (* Transition to RADAR CALIBRATION *)
            END_IF;
        END_IF;

    11: (* ----------------------------------------------------------------------------------------------------- *)
        (* STATE 11: EXECUTE_RADAR_CALIBRATION / 77 GHz RADAR DOPPLER SIMULATOR HANDSHAKE & FLASH               *)
        (* ----------------------------------------------------------------------------------------------------- *)
        sCurrentPackMLStateName := '11: RADAR_77GHZ_CALIB';
        bRadarTargetSimulator_Enable := TRUE;
        rRadarTargetSimulator_Frequency_Cmd_GHz := 77.050;
        bCAN_FD_RadarBoresightBurnReq := TRUE;

        tonRadarDopplerCalibration(IN := (ABS(rRadarBoresightYawOffset_Cmd) <= rTolerance_RadarBoresight_deg) AND
                                         (ABS(rRadarBoresightPitchOffset_Cmd) <= rTolerance_RadarBoresight_deg), PT := T#2200MS);

        IF tonRadarDopplerCalibration.Q THEN
            tonRadarDopplerCalibration(IN := FALSE, PT := T#10MS);
            bCAN_FD_RadarBoresightBurnReq := FALSE;
            bRadarTargetSimulator_Enable := FALSE;
            IF bBypassADASCameraCalibration THEN
                iCurrentPackMLState := 13; (* Skip camera -> Go to SAS Zero Handshake *)
            ELSE
                iCurrentPackMLState := 12; (* Transition to CAMERA CALIBRATION *)
            END_IF;
        END_IF;

    12: (* ----------------------------------------------------------------------------------------------------- *)
        (* STATE 12: EXECUTE_CAMERA_CALIBRATION / WINDSHIELD CAMERA TARGET PATTERN & EXTRINSIC FLASH             *)
        (* ----------------------------------------------------------------------------------------------------- *)
        sCurrentPackMLStateName := '12: CAMERA_EXTRINSIC_CALIB';
        rCameraIlluminationPanel_PWM_pct := 85.0; (* 85% optimal pattern contrast illumination *)
        bDoIP_CameraExtrinsicsBurnReq := TRUE;

        tonCameraVisionCalibration(IN := (ABS(rCameraExtrinsicPitch_Cmd) <= rTolerance_CameraExtrinsics_deg) AND
                                         (ABS(rCameraExtrinsicYaw_Cmd) <= rTolerance_CameraExtrinsics_deg) AND
                                         (ABS(rCameraExtrinsicRoll_Cmd) <= rTolerance_CameraExtrinsics_deg) AND
                                         (rCamera_PatternReprojectionError_px <= 0.45), PT := T#2000MS);

        IF tonCameraVisionCalibration.Q THEN
            tonCameraVisionCalibration(IN := FALSE, PT := T#10MS);
            bDoIP_CameraExtrinsicsBurnReq := FALSE;
            rCameraIlluminationPanel_PWM_pct := 0.0;
            bADASCalibrationPass := TRUE;
            iCurrentPackMLState := 13; (* Transition to SAS ZERO HANDSHAKE *)
        END_IF;

    13: (* ----------------------------------------------------------------------------------------------------- *)
        (* STATE 13: EXECUTE_SAS_ZERO_HANDSHAKE / CAN-FD EPS STEERING ANGLE SENSOR ZERO-CENTER FLASH             *)
        (* ----------------------------------------------------------------------------------------------------- *)
        sCurrentPackMLStateName := '13: EPS_SAS_ZERO_FLASH';
        bCAN_FD_SAS_ZeroCalibReq := TRUE;

        tonSAS_ZeroHandshake(IN := bEPS_CAN_CommHealthy AND (ABS(rTMR_Steer_VotedValue) <= 0.050) AND
                                   (ABS(rEPS_ReportedSteeringAngle_CAN) <= 0.050), PT := T#1200MS);

        IF tonSAS_ZeroHandshake.Q THEN
            tonSAS_ZeroHandshake(IN := FALSE, PT := T#10MS);
            bCAN_FD_SAS_ZeroCalibReq := FALSE;
            iCurrentPackMLState := 14; (* Transition to COMPLETING *)
        END_IF;

    14: (* ----------------------------------------------------------------------------------------------------- *)
        (* STATE 14: COMPLETING / TURNTABLE LOCKUP, RETRACT TOOLING & ENGAGE ROLLER DRIVE                       *)
        (* ----------------------------------------------------------------------------------------------------- *)
        sCurrentPackMLStateName := '14: COMPLETING_LOCKUP';
        bFL_TurntableFloat_Cmd := FALSE; (* De-energize air cushion levitation solenoids *)
        bFR_TurntableFloat_Cmd := FALSE;
        bRL_TurntableFloat_Cmd := FALSE;
        bRR_TurntableFloat_Cmd := FALSE;
        bFL_TurntableLock_Cmd := TRUE; (* Lock mechanical centering clamps *)
        bFR_TurntableLock_Cmd := TRUE;
        bRL_TurntableLock_Cmd := TRUE;
        bRR_TurntableLock_Cmd := TRUE;
        bSteeringRobotClamp_Cmd := FALSE; (* Release steering wheel clamp *)
        bSteeringRobotExtend_Cmd := FALSE; (* Retract robot arm *)

        tonTurntableLockupClamp(IN := TRUE, PT := T#1500MS);
        IF tonTurntableLockupClamp.Q THEN
            tonTurntableLockupClamp(IN := FALSE, PT := T#10MS);
            iCurrentPackMLState := 15; (* Transition to COMPLETE *)
        END_IF;

    15: (* ----------------------------------------------------------------------------------------------------- *)
        (* STATE 15: COMPLETE / CYCLE PASS CERTIFICATION, MES PUSH & EGRESS GREEN FLAG                          *)
        (* ----------------------------------------------------------------------------------------------------- *)
        sCurrentPackMLStateName := '15: COMPLETE_PASS';
        bSystemBusy := FALSE;
        bOverallTestPassed := bAlignmentInTolerance AND bADASCalibrationPass;
        IF bOverallTestPassed THEN
            iSequenceCycleCounter := iSequenceCycleCounter + 1;
        ELSE
            iRejectedVehicleCounter := iRejectedVehicleCounter + 1;
        END_IF;

        tonVehicleEgressRollOff(IN := TRUE, PT := T#2000MS);
        IF tonVehicleEgressRollOff.Q THEN
            tonVehicleEgressRollOff(IN := FALSE, PT := T#10MS);
            iCurrentPackMLState := 2; (* Return to IDLE awaiting next vehicle *)
        END_IF;

    ELSE
        iCurrentPackMLState := 0;
END_CASE;


(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                 *)
(* ==================================================================================================================== *)
(* Multi-tiered process supervision conforming to ANSI/ISA-18.2 Alarm Management for the Process Industries.            *)
(* Implements 4-tier trip detection (Critical HH, Warning H, Warning L, Critical LL), time-based debouncing            *)
(* to suppress sensor noise transients, deadband hysteresis clearing, and safety fault escalation.                     *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: FL_Toe - FRONT LEFT WHEEL TOE ANGLE [deg] *)
(* Limits: HH=0.150, H=0.080, L=-0.080, LL=-0.150, Deadband=0.010 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_FL_Toe_HH_Trip := 0.150;
rAlarm_FL_Toe_H_Trip := 0.080;
rAlarm_FL_Toe_L_Trip := -0.080;
rAlarm_FL_Toe_LL_Trip := -0.150;
rAlarm_FL_Toe_Deadband := 0.010;

(* Debounce Qualification Timers *)
tonAlarm_FL_Toe_HH_Debounce(IN := (rFrontLeftToe_PV >= rAlarm_FL_Toe_HH_Trip), PT := T#80MS);
tonAlarm_FL_Toe_H_Debounce(IN := (rFrontLeftToe_PV >= rAlarm_FL_Toe_H_Trip) AND (rFrontLeftToe_PV < rAlarm_FL_Toe_HH_Trip), PT := T#80MS);
tonAlarm_FL_Toe_L_Debounce(IN := (rFrontLeftToe_PV <= rAlarm_FL_Toe_L_Trip) AND (rFrontLeftToe_PV > rAlarm_FL_Toe_LL_Trip), PT := T#80MS);
tonAlarm_FL_Toe_LL_Debounce(IN := (rFrontLeftToe_PV <= rAlarm_FL_Toe_LL_Trip), PT := T#80MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Toe_HH_Debounce.Q THEN
    bAlarm_FL_Toe_HH_Active := TRUE;
ELSIF bAlarm_FL_Toe_HH_Active AND (rFrontLeftToe_PV < (rAlarm_FL_Toe_HH_Trip - rAlarm_FL_Toe_Deadband)) THEN
    bAlarm_FL_Toe_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Toe_H_Debounce.Q THEN
    bAlarm_FL_Toe_H_Active := TRUE;
ELSIF bAlarm_FL_Toe_H_Active AND ((rFrontLeftToe_PV < (rAlarm_FL_Toe_H_Trip - rAlarm_FL_Toe_Deadband)) OR (rFrontLeftToe_PV >= rAlarm_FL_Toe_HH_Trip)) THEN
    bAlarm_FL_Toe_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Toe_L_Debounce.Q THEN
    bAlarm_FL_Toe_L_Active := TRUE;
ELSIF bAlarm_FL_Toe_L_Active AND ((rFrontLeftToe_PV > (rAlarm_FL_Toe_L_Trip + rAlarm_FL_Toe_Deadband)) OR (rFrontLeftToe_PV <= rAlarm_FL_Toe_LL_Trip)) THEN
    bAlarm_FL_Toe_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Toe_LL_Debounce.Q THEN
    bAlarm_FL_Toe_LL_Active := TRUE;
ELSIF bAlarm_FL_Toe_LL_Active AND (rFrontLeftToe_PV > (rAlarm_FL_Toe_LL_Trip + rAlarm_FL_Toe_Deadband)) THEN
    bAlarm_FL_Toe_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: FR_Toe - FRONT RIGHT WHEEL TOE ANGLE [deg] *)
(* Limits: HH=0.150, H=0.080, L=-0.080, LL=-0.150, Deadband=0.010 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_FR_Toe_HH_Trip := 0.150;
rAlarm_FR_Toe_H_Trip := 0.080;
rAlarm_FR_Toe_L_Trip := -0.080;
rAlarm_FR_Toe_LL_Trip := -0.150;
rAlarm_FR_Toe_Deadband := 0.010;

(* Debounce Qualification Timers *)
tonAlarm_FR_Toe_HH_Debounce(IN := (rFrontRightToe_PV >= rAlarm_FR_Toe_HH_Trip), PT := T#80MS);
tonAlarm_FR_Toe_H_Debounce(IN := (rFrontRightToe_PV >= rAlarm_FR_Toe_H_Trip) AND (rFrontRightToe_PV < rAlarm_FR_Toe_HH_Trip), PT := T#80MS);
tonAlarm_FR_Toe_L_Debounce(IN := (rFrontRightToe_PV <= rAlarm_FR_Toe_L_Trip) AND (rFrontRightToe_PV > rAlarm_FR_Toe_LL_Trip), PT := T#80MS);
tonAlarm_FR_Toe_LL_Debounce(IN := (rFrontRightToe_PV <= rAlarm_FR_Toe_LL_Trip), PT := T#80MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Toe_HH_Debounce.Q THEN
    bAlarm_FR_Toe_HH_Active := TRUE;
ELSIF bAlarm_FR_Toe_HH_Active AND (rFrontRightToe_PV < (rAlarm_FR_Toe_HH_Trip - rAlarm_FR_Toe_Deadband)) THEN
    bAlarm_FR_Toe_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Toe_H_Debounce.Q THEN
    bAlarm_FR_Toe_H_Active := TRUE;
ELSIF bAlarm_FR_Toe_H_Active AND ((rFrontRightToe_PV < (rAlarm_FR_Toe_H_Trip - rAlarm_FR_Toe_Deadband)) OR (rFrontRightToe_PV >= rAlarm_FR_Toe_HH_Trip)) THEN
    bAlarm_FR_Toe_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Toe_L_Debounce.Q THEN
    bAlarm_FR_Toe_L_Active := TRUE;
ELSIF bAlarm_FR_Toe_L_Active AND ((rFrontRightToe_PV > (rAlarm_FR_Toe_L_Trip + rAlarm_FR_Toe_Deadband)) OR (rFrontRightToe_PV <= rAlarm_FR_Toe_LL_Trip)) THEN
    bAlarm_FR_Toe_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Toe_LL_Debounce.Q THEN
    bAlarm_FR_Toe_LL_Active := TRUE;
ELSIF bAlarm_FR_Toe_LL_Active AND (rFrontRightToe_PV > (rAlarm_FR_Toe_LL_Trip + rAlarm_FR_Toe_Deadband)) THEN
    bAlarm_FR_Toe_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: RL_Toe - REAR LEFT WHEEL TOE ANGLE [deg] *)
(* Limits: HH=0.220, H=0.120, L=0.020, LL=-0.050, Deadband=0.010 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_RL_Toe_HH_Trip := 0.220;
rAlarm_RL_Toe_H_Trip := 0.120;
rAlarm_RL_Toe_L_Trip := 0.020;
rAlarm_RL_Toe_LL_Trip := -0.050;
rAlarm_RL_Toe_Deadband := 0.010;

(* Debounce Qualification Timers *)
tonAlarm_RL_Toe_HH_Debounce(IN := (rRearLeftToe_PV >= rAlarm_RL_Toe_HH_Trip), PT := T#80MS);
tonAlarm_RL_Toe_H_Debounce(IN := (rRearLeftToe_PV >= rAlarm_RL_Toe_H_Trip) AND (rRearLeftToe_PV < rAlarm_RL_Toe_HH_Trip), PT := T#80MS);
tonAlarm_RL_Toe_L_Debounce(IN := (rRearLeftToe_PV <= rAlarm_RL_Toe_L_Trip) AND (rRearLeftToe_PV > rAlarm_RL_Toe_LL_Trip), PT := T#80MS);
tonAlarm_RL_Toe_LL_Debounce(IN := (rRearLeftToe_PV <= rAlarm_RL_Toe_LL_Trip), PT := T#80MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Toe_HH_Debounce.Q THEN
    bAlarm_RL_Toe_HH_Active := TRUE;
ELSIF bAlarm_RL_Toe_HH_Active AND (rRearLeftToe_PV < (rAlarm_RL_Toe_HH_Trip - rAlarm_RL_Toe_Deadband)) THEN
    bAlarm_RL_Toe_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Toe_H_Debounce.Q THEN
    bAlarm_RL_Toe_H_Active := TRUE;
ELSIF bAlarm_RL_Toe_H_Active AND ((rRearLeftToe_PV < (rAlarm_RL_Toe_H_Trip - rAlarm_RL_Toe_Deadband)) OR (rRearLeftToe_PV >= rAlarm_RL_Toe_HH_Trip)) THEN
    bAlarm_RL_Toe_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Toe_L_Debounce.Q THEN
    bAlarm_RL_Toe_L_Active := TRUE;
ELSIF bAlarm_RL_Toe_L_Active AND ((rRearLeftToe_PV > (rAlarm_RL_Toe_L_Trip + rAlarm_RL_Toe_Deadband)) OR (rRearLeftToe_PV <= rAlarm_RL_Toe_LL_Trip)) THEN
    bAlarm_RL_Toe_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Toe_LL_Debounce.Q THEN
    bAlarm_RL_Toe_LL_Active := TRUE;
ELSIF bAlarm_RL_Toe_LL_Active AND (rRearLeftToe_PV > (rAlarm_RL_Toe_LL_Trip + rAlarm_RL_Toe_Deadband)) THEN
    bAlarm_RL_Toe_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: RR_Toe - REAR RIGHT WHEEL TOE ANGLE [deg] *)
(* Limits: HH=0.220, H=0.120, L=0.020, LL=-0.050, Deadband=0.010 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_RR_Toe_HH_Trip := 0.220;
rAlarm_RR_Toe_H_Trip := 0.120;
rAlarm_RR_Toe_L_Trip := 0.020;
rAlarm_RR_Toe_LL_Trip := -0.050;
rAlarm_RR_Toe_Deadband := 0.010;

(* Debounce Qualification Timers *)
tonAlarm_RR_Toe_HH_Debounce(IN := (rRearRightToe_PV >= rAlarm_RR_Toe_HH_Trip), PT := T#80MS);
tonAlarm_RR_Toe_H_Debounce(IN := (rRearRightToe_PV >= rAlarm_RR_Toe_H_Trip) AND (rRearRightToe_PV < rAlarm_RR_Toe_HH_Trip), PT := T#80MS);
tonAlarm_RR_Toe_L_Debounce(IN := (rRearRightToe_PV <= rAlarm_RR_Toe_L_Trip) AND (rRearRightToe_PV > rAlarm_RR_Toe_LL_Trip), PT := T#80MS);
tonAlarm_RR_Toe_LL_Debounce(IN := (rRearRightToe_PV <= rAlarm_RR_Toe_LL_Trip), PT := T#80MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Toe_HH_Debounce.Q THEN
    bAlarm_RR_Toe_HH_Active := TRUE;
ELSIF bAlarm_RR_Toe_HH_Active AND (rRearRightToe_PV < (rAlarm_RR_Toe_HH_Trip - rAlarm_RR_Toe_Deadband)) THEN
    bAlarm_RR_Toe_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Toe_H_Debounce.Q THEN
    bAlarm_RR_Toe_H_Active := TRUE;
ELSIF bAlarm_RR_Toe_H_Active AND ((rRearRightToe_PV < (rAlarm_RR_Toe_H_Trip - rAlarm_RR_Toe_Deadband)) OR (rRearRightToe_PV >= rAlarm_RR_Toe_HH_Trip)) THEN
    bAlarm_RR_Toe_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Toe_L_Debounce.Q THEN
    bAlarm_RR_Toe_L_Active := TRUE;
ELSIF bAlarm_RR_Toe_L_Active AND ((rRearRightToe_PV > (rAlarm_RR_Toe_L_Trip + rAlarm_RR_Toe_Deadband)) OR (rRearRightToe_PV <= rAlarm_RR_Toe_LL_Trip)) THEN
    bAlarm_RR_Toe_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Toe_LL_Debounce.Q THEN
    bAlarm_RR_Toe_LL_Active := TRUE;
ELSIF bAlarm_RR_Toe_LL_Active AND (rRearRightToe_PV > (rAlarm_RR_Toe_LL_Trip + rAlarm_RR_Toe_Deadband)) THEN
    bAlarm_RR_Toe_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: FL_Camber - FRONT LEFT WHEEL CAMBER ANGLE [deg] *)
(* Limits: HH=0.100, H=-0.200, L=-0.800, LL=-1.100, Deadband=0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_FL_Camber_HH_Trip := 0.100;
rAlarm_FL_Camber_H_Trip := -0.200;
rAlarm_FL_Camber_L_Trip := -0.800;
rAlarm_FL_Camber_LL_Trip := -1.100;
rAlarm_FL_Camber_Deadband := 0.020;

(* Debounce Qualification Timers *)
tonAlarm_FL_Camber_HH_Debounce(IN := (rFrontLeftCamber_PV >= rAlarm_FL_Camber_HH_Trip), PT := T#100MS);
tonAlarm_FL_Camber_H_Debounce(IN := (rFrontLeftCamber_PV >= rAlarm_FL_Camber_H_Trip) AND (rFrontLeftCamber_PV < rAlarm_FL_Camber_HH_Trip), PT := T#100MS);
tonAlarm_FL_Camber_L_Debounce(IN := (rFrontLeftCamber_PV <= rAlarm_FL_Camber_L_Trip) AND (rFrontLeftCamber_PV > rAlarm_FL_Camber_LL_Trip), PT := T#100MS);
tonAlarm_FL_Camber_LL_Debounce(IN := (rFrontLeftCamber_PV <= rAlarm_FL_Camber_LL_Trip), PT := T#100MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Camber_HH_Debounce.Q THEN
    bAlarm_FL_Camber_HH_Active := TRUE;
ELSIF bAlarm_FL_Camber_HH_Active AND (rFrontLeftCamber_PV < (rAlarm_FL_Camber_HH_Trip - rAlarm_FL_Camber_Deadband)) THEN
    bAlarm_FL_Camber_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Camber_H_Debounce.Q THEN
    bAlarm_FL_Camber_H_Active := TRUE;
ELSIF bAlarm_FL_Camber_H_Active AND ((rFrontLeftCamber_PV < (rAlarm_FL_Camber_H_Trip - rAlarm_FL_Camber_Deadband)) OR (rFrontLeftCamber_PV >= rAlarm_FL_Camber_HH_Trip)) THEN
    bAlarm_FL_Camber_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Camber_L_Debounce.Q THEN
    bAlarm_FL_Camber_L_Active := TRUE;
ELSIF bAlarm_FL_Camber_L_Active AND ((rFrontLeftCamber_PV > (rAlarm_FL_Camber_L_Trip + rAlarm_FL_Camber_Deadband)) OR (rFrontLeftCamber_PV <= rAlarm_FL_Camber_LL_Trip)) THEN
    bAlarm_FL_Camber_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FL_Camber_LL_Debounce.Q THEN
    bAlarm_FL_Camber_LL_Active := TRUE;
ELSIF bAlarm_FL_Camber_LL_Active AND (rFrontLeftCamber_PV > (rAlarm_FL_Camber_LL_Trip + rAlarm_FL_Camber_Deadband)) THEN
    bAlarm_FL_Camber_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: FR_Camber - FRONT RIGHT WHEEL CAMBER ANGLE [deg] *)
(* Limits: HH=0.100, H=-0.200, L=-0.800, LL=-1.100, Deadband=0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_FR_Camber_HH_Trip := 0.100;
rAlarm_FR_Camber_H_Trip := -0.200;
rAlarm_FR_Camber_L_Trip := -0.800;
rAlarm_FR_Camber_LL_Trip := -1.100;
rAlarm_FR_Camber_Deadband := 0.020;

(* Debounce Qualification Timers *)
tonAlarm_FR_Camber_HH_Debounce(IN := (rFrontRightCamber_PV >= rAlarm_FR_Camber_HH_Trip), PT := T#100MS);
tonAlarm_FR_Camber_H_Debounce(IN := (rFrontRightCamber_PV >= rAlarm_FR_Camber_H_Trip) AND (rFrontRightCamber_PV < rAlarm_FR_Camber_HH_Trip), PT := T#100MS);
tonAlarm_FR_Camber_L_Debounce(IN := (rFrontRightCamber_PV <= rAlarm_FR_Camber_L_Trip) AND (rFrontRightCamber_PV > rAlarm_FR_Camber_LL_Trip), PT := T#100MS);
tonAlarm_FR_Camber_LL_Debounce(IN := (rFrontRightCamber_PV <= rAlarm_FR_Camber_LL_Trip), PT := T#100MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Camber_HH_Debounce.Q THEN
    bAlarm_FR_Camber_HH_Active := TRUE;
ELSIF bAlarm_FR_Camber_HH_Active AND (rFrontRightCamber_PV < (rAlarm_FR_Camber_HH_Trip - rAlarm_FR_Camber_Deadband)) THEN
    bAlarm_FR_Camber_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Camber_H_Debounce.Q THEN
    bAlarm_FR_Camber_H_Active := TRUE;
ELSIF bAlarm_FR_Camber_H_Active AND ((rFrontRightCamber_PV < (rAlarm_FR_Camber_H_Trip - rAlarm_FR_Camber_Deadband)) OR (rFrontRightCamber_PV >= rAlarm_FR_Camber_HH_Trip)) THEN
    bAlarm_FR_Camber_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Camber_L_Debounce.Q THEN
    bAlarm_FR_Camber_L_Active := TRUE;
ELSIF bAlarm_FR_Camber_L_Active AND ((rFrontRightCamber_PV > (rAlarm_FR_Camber_L_Trip + rAlarm_FR_Camber_Deadband)) OR (rFrontRightCamber_PV <= rAlarm_FR_Camber_LL_Trip)) THEN
    bAlarm_FR_Camber_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_FR_Camber_LL_Debounce.Q THEN
    bAlarm_FR_Camber_LL_Active := TRUE;
ELSIF bAlarm_FR_Camber_LL_Active AND (rFrontRightCamber_PV > (rAlarm_FR_Camber_LL_Trip + rAlarm_FR_Camber_Deadband)) THEN
    bAlarm_FR_Camber_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: RL_Camber - REAR LEFT WHEEL CAMBER ANGLE [deg] *)
(* Limits: HH=-0.600, H=-0.900, L=-1.500, LL=-1.800, Deadband=0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_RL_Camber_HH_Trip := -0.600;
rAlarm_RL_Camber_H_Trip := -0.900;
rAlarm_RL_Camber_L_Trip := -1.500;
rAlarm_RL_Camber_LL_Trip := -1.800;
rAlarm_RL_Camber_Deadband := 0.020;

(* Debounce Qualification Timers *)
tonAlarm_RL_Camber_HH_Debounce(IN := (rRearLeftCamber_PV >= rAlarm_RL_Camber_HH_Trip), PT := T#100MS);
tonAlarm_RL_Camber_H_Debounce(IN := (rRearLeftCamber_PV >= rAlarm_RL_Camber_H_Trip) AND (rRearLeftCamber_PV < rAlarm_RL_Camber_HH_Trip), PT := T#100MS);
tonAlarm_RL_Camber_L_Debounce(IN := (rRearLeftCamber_PV <= rAlarm_RL_Camber_L_Trip) AND (rRearLeftCamber_PV > rAlarm_RL_Camber_LL_Trip), PT := T#100MS);
tonAlarm_RL_Camber_LL_Debounce(IN := (rRearLeftCamber_PV <= rAlarm_RL_Camber_LL_Trip), PT := T#100MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Camber_HH_Debounce.Q THEN
    bAlarm_RL_Camber_HH_Active := TRUE;
ELSIF bAlarm_RL_Camber_HH_Active AND (rRearLeftCamber_PV < (rAlarm_RL_Camber_HH_Trip - rAlarm_RL_Camber_Deadband)) THEN
    bAlarm_RL_Camber_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Camber_H_Debounce.Q THEN
    bAlarm_RL_Camber_H_Active := TRUE;
ELSIF bAlarm_RL_Camber_H_Active AND ((rRearLeftCamber_PV < (rAlarm_RL_Camber_H_Trip - rAlarm_RL_Camber_Deadband)) OR (rRearLeftCamber_PV >= rAlarm_RL_Camber_HH_Trip)) THEN
    bAlarm_RL_Camber_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Camber_L_Debounce.Q THEN
    bAlarm_RL_Camber_L_Active := TRUE;
ELSIF bAlarm_RL_Camber_L_Active AND ((rRearLeftCamber_PV > (rAlarm_RL_Camber_L_Trip + rAlarm_RL_Camber_Deadband)) OR (rRearLeftCamber_PV <= rAlarm_RL_Camber_LL_Trip)) THEN
    bAlarm_RL_Camber_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RL_Camber_LL_Debounce.Q THEN
    bAlarm_RL_Camber_LL_Active := TRUE;
ELSIF bAlarm_RL_Camber_LL_Active AND (rRearLeftCamber_PV > (rAlarm_RL_Camber_LL_Trip + rAlarm_RL_Camber_Deadband)) THEN
    bAlarm_RL_Camber_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: RR_Camber - REAR RIGHT WHEEL CAMBER ANGLE [deg] *)
(* Limits: HH=-0.600, H=-0.900, L=-1.500, LL=-1.800, Deadband=0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_RR_Camber_HH_Trip := -0.600;
rAlarm_RR_Camber_H_Trip := -0.900;
rAlarm_RR_Camber_L_Trip := -1.500;
rAlarm_RR_Camber_LL_Trip := -1.800;
rAlarm_RR_Camber_Deadband := 0.020;

(* Debounce Qualification Timers *)
tonAlarm_RR_Camber_HH_Debounce(IN := (rRearRightCamber_PV >= rAlarm_RR_Camber_HH_Trip), PT := T#100MS);
tonAlarm_RR_Camber_H_Debounce(IN := (rRearRightCamber_PV >= rAlarm_RR_Camber_H_Trip) AND (rRearRightCamber_PV < rAlarm_RR_Camber_HH_Trip), PT := T#100MS);
tonAlarm_RR_Camber_L_Debounce(IN := (rRearRightCamber_PV <= rAlarm_RR_Camber_L_Trip) AND (rRearRightCamber_PV > rAlarm_RR_Camber_LL_Trip), PT := T#100MS);
tonAlarm_RR_Camber_LL_Debounce(IN := (rRearRightCamber_PV <= rAlarm_RR_Camber_LL_Trip), PT := T#100MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Camber_HH_Debounce.Q THEN
    bAlarm_RR_Camber_HH_Active := TRUE;
ELSIF bAlarm_RR_Camber_HH_Active AND (rRearRightCamber_PV < (rAlarm_RR_Camber_HH_Trip - rAlarm_RR_Camber_Deadband)) THEN
    bAlarm_RR_Camber_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Camber_H_Debounce.Q THEN
    bAlarm_RR_Camber_H_Active := TRUE;
ELSIF bAlarm_RR_Camber_H_Active AND ((rRearRightCamber_PV < (rAlarm_RR_Camber_H_Trip - rAlarm_RR_Camber_Deadband)) OR (rRearRightCamber_PV >= rAlarm_RR_Camber_HH_Trip)) THEN
    bAlarm_RR_Camber_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Camber_L_Debounce.Q THEN
    bAlarm_RR_Camber_L_Active := TRUE;
ELSIF bAlarm_RR_Camber_L_Active AND ((rRearRightCamber_PV > (rAlarm_RR_Camber_L_Trip + rAlarm_RR_Camber_Deadband)) OR (rRearRightCamber_PV <= rAlarm_RR_Camber_LL_Trip)) THEN
    bAlarm_RR_Camber_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RR_Camber_LL_Debounce.Q THEN
    bAlarm_RR_Camber_LL_Active := TRUE;
ELSIF bAlarm_RR_Camber_LL_Active AND (rRearRightCamber_PV > (rAlarm_RR_Camber_LL_Trip + rAlarm_RR_Camber_Deadband)) THEN
    bAlarm_RR_Camber_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: ThrustAngle - VEHICLE REAR AXLE THRUST ANGLE [deg] *)
(* Limits: HH=0.060, H=0.035, L=-0.035, LL=-0.060, Deadband=0.005 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_ThrustAngle_HH_Trip := 0.060;
rAlarm_ThrustAngle_H_Trip := 0.035;
rAlarm_ThrustAngle_L_Trip := -0.035;
rAlarm_ThrustAngle_LL_Trip := -0.060;
rAlarm_ThrustAngle_Deadband := 0.005;

(* Debounce Qualification Timers *)
tonAlarm_ThrustAngle_HH_Debounce(IN := (rVehicleThrustAngle_PV >= rAlarm_ThrustAngle_HH_Trip), PT := T#80MS);
tonAlarm_ThrustAngle_H_Debounce(IN := (rVehicleThrustAngle_PV >= rAlarm_ThrustAngle_H_Trip) AND (rVehicleThrustAngle_PV < rAlarm_ThrustAngle_HH_Trip), PT := T#80MS);
tonAlarm_ThrustAngle_L_Debounce(IN := (rVehicleThrustAngle_PV <= rAlarm_ThrustAngle_L_Trip) AND (rVehicleThrustAngle_PV > rAlarm_ThrustAngle_LL_Trip), PT := T#80MS);
tonAlarm_ThrustAngle_LL_Debounce(IN := (rVehicleThrustAngle_PV <= rAlarm_ThrustAngle_LL_Trip), PT := T#80MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ThrustAngle_HH_Debounce.Q THEN
    bAlarm_ThrustAngle_HH_Active := TRUE;
ELSIF bAlarm_ThrustAngle_HH_Active AND (rVehicleThrustAngle_PV < (rAlarm_ThrustAngle_HH_Trip - rAlarm_ThrustAngle_Deadband)) THEN
    bAlarm_ThrustAngle_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ThrustAngle_H_Debounce.Q THEN
    bAlarm_ThrustAngle_H_Active := TRUE;
ELSIF bAlarm_ThrustAngle_H_Active AND ((rVehicleThrustAngle_PV < (rAlarm_ThrustAngle_H_Trip - rAlarm_ThrustAngle_Deadband)) OR (rVehicleThrustAngle_PV >= rAlarm_ThrustAngle_HH_Trip)) THEN
    bAlarm_ThrustAngle_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ThrustAngle_L_Debounce.Q THEN
    bAlarm_ThrustAngle_L_Active := TRUE;
ELSIF bAlarm_ThrustAngle_L_Active AND ((rVehicleThrustAngle_PV > (rAlarm_ThrustAngle_L_Trip + rAlarm_ThrustAngle_Deadband)) OR (rVehicleThrustAngle_PV <= rAlarm_ThrustAngle_LL_Trip)) THEN
    bAlarm_ThrustAngle_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ThrustAngle_LL_Debounce.Q THEN
    bAlarm_ThrustAngle_LL_Active := TRUE;
ELSIF bAlarm_ThrustAngle_LL_Active AND (rVehicleThrustAngle_PV > (rAlarm_ThrustAngle_LL_Trip + rAlarm_ThrustAngle_Deadband)) THEN
    bAlarm_ThrustAngle_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: ChassisTwist - SUSPENSION CROSS-LEVEL HEIGHT DELTA [mm] *)
(* Limits: HH=18.0, H=12.0, L=-12.0, LL=-18.0, Deadband=1.0 [mm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_ChassisTwist_HH_Trip := 18.0;
rAlarm_ChassisTwist_H_Trip := 12.0;
rAlarm_ChassisTwist_L_Trip := -12.0;
rAlarm_ChassisTwist_LL_Trip := -18.0;
rAlarm_ChassisTwist_Deadband := 1.0;

(* Debounce Qualification Timers *)
tonAlarm_ChassisTwist_HH_Debounce(IN := (rSuspensionCrossLevelDelta_mm >= rAlarm_ChassisTwist_HH_Trip), PT := T#120MS);
tonAlarm_ChassisTwist_H_Debounce(IN := (rSuspensionCrossLevelDelta_mm >= rAlarm_ChassisTwist_H_Trip) AND (rSuspensionCrossLevelDelta_mm < rAlarm_ChassisTwist_HH_Trip), PT := T#120MS);
tonAlarm_ChassisTwist_L_Debounce(IN := (rSuspensionCrossLevelDelta_mm <= rAlarm_ChassisTwist_L_Trip) AND (rSuspensionCrossLevelDelta_mm > rAlarm_ChassisTwist_LL_Trip), PT := T#120MS);
tonAlarm_ChassisTwist_LL_Debounce(IN := (rSuspensionCrossLevelDelta_mm <= rAlarm_ChassisTwist_LL_Trip), PT := T#120MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ChassisTwist_HH_Debounce.Q THEN
    bAlarm_ChassisTwist_HH_Active := TRUE;
ELSIF bAlarm_ChassisTwist_HH_Active AND (rSuspensionCrossLevelDelta_mm < (rAlarm_ChassisTwist_HH_Trip - rAlarm_ChassisTwist_Deadband)) THEN
    bAlarm_ChassisTwist_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ChassisTwist_H_Debounce.Q THEN
    bAlarm_ChassisTwist_H_Active := TRUE;
ELSIF bAlarm_ChassisTwist_H_Active AND ((rSuspensionCrossLevelDelta_mm < (rAlarm_ChassisTwist_H_Trip - rAlarm_ChassisTwist_Deadband)) OR (rSuspensionCrossLevelDelta_mm >= rAlarm_ChassisTwist_HH_Trip)) THEN
    bAlarm_ChassisTwist_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ChassisTwist_L_Debounce.Q THEN
    bAlarm_ChassisTwist_L_Active := TRUE;
ELSIF bAlarm_ChassisTwist_L_Active AND ((rSuspensionCrossLevelDelta_mm > (rAlarm_ChassisTwist_L_Trip + rAlarm_ChassisTwist_Deadband)) OR (rSuspensionCrossLevelDelta_mm <= rAlarm_ChassisTwist_LL_Trip)) THEN
    bAlarm_ChassisTwist_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_ChassisTwist_LL_Debounce.Q THEN
    bAlarm_ChassisTwist_LL_Active := TRUE;
ELSIF bAlarm_ChassisTwist_LL_Active AND (rSuspensionCrossLevelDelta_mm > (rAlarm_ChassisTwist_LL_Trip + rAlarm_ChassisTwist_Deadband)) THEN
    bAlarm_ChassisTwist_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: RadarBoresight - 77 GHZ FORWARD RADAR AZIMUTH MISALIGNMENT [deg] *)
(* Limits: HH=0.150, H=0.080, L=-0.080, LL=-0.150, Deadband=0.010 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_RadarBoresight_HH_Trip := 0.150;
rAlarm_RadarBoresight_H_Trip := 0.080;
rAlarm_RadarBoresight_L_Trip := -0.080;
rAlarm_RadarBoresight_LL_Trip := -0.150;
rAlarm_RadarBoresight_Deadband := 0.010;

(* Debounce Qualification Timers *)
tonAlarm_RadarBoresight_HH_Debounce(IN := (rRadarBoresightYawOffset_Cmd >= rAlarm_RadarBoresight_HH_Trip), PT := T#100MS);
tonAlarm_RadarBoresight_H_Debounce(IN := (rRadarBoresightYawOffset_Cmd >= rAlarm_RadarBoresight_H_Trip) AND (rRadarBoresightYawOffset_Cmd < rAlarm_RadarBoresight_HH_Trip), PT := T#100MS);
tonAlarm_RadarBoresight_L_Debounce(IN := (rRadarBoresightYawOffset_Cmd <= rAlarm_RadarBoresight_L_Trip) AND (rRadarBoresightYawOffset_Cmd > rAlarm_RadarBoresight_LL_Trip), PT := T#100MS);
tonAlarm_RadarBoresight_LL_Debounce(IN := (rRadarBoresightYawOffset_Cmd <= rAlarm_RadarBoresight_LL_Trip), PT := T#100MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RadarBoresight_HH_Debounce.Q THEN
    bAlarm_RadarBoresight_HH_Active := TRUE;
ELSIF bAlarm_RadarBoresight_HH_Active AND (rRadarBoresightYawOffset_Cmd < (rAlarm_RadarBoresight_HH_Trip - rAlarm_RadarBoresight_Deadband)) THEN
    bAlarm_RadarBoresight_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RadarBoresight_H_Debounce.Q THEN
    bAlarm_RadarBoresight_H_Active := TRUE;
ELSIF bAlarm_RadarBoresight_H_Active AND ((rRadarBoresightYawOffset_Cmd < (rAlarm_RadarBoresight_H_Trip - rAlarm_RadarBoresight_Deadband)) OR (rRadarBoresightYawOffset_Cmd >= rAlarm_RadarBoresight_HH_Trip)) THEN
    bAlarm_RadarBoresight_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RadarBoresight_L_Debounce.Q THEN
    bAlarm_RadarBoresight_L_Active := TRUE;
ELSIF bAlarm_RadarBoresight_L_Active AND ((rRadarBoresightYawOffset_Cmd > (rAlarm_RadarBoresight_L_Trip + rAlarm_RadarBoresight_Deadband)) OR (rRadarBoresightYawOffset_Cmd <= rAlarm_RadarBoresight_LL_Trip)) THEN
    bAlarm_RadarBoresight_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_RadarBoresight_LL_Debounce.Q THEN
    bAlarm_RadarBoresight_LL_Active := TRUE;
ELSIF bAlarm_RadarBoresight_LL_Active AND (rRadarBoresightYawOffset_Cmd > (rAlarm_RadarBoresight_LL_Trip + rAlarm_RadarBoresight_Deadband)) THEN
    bAlarm_RadarBoresight_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: CameraPitch - ADAS CAMERA EXTRINSIC PITCH MISALIGNMENT [deg] *)
(* Limits: HH=0.300, H=0.150, L=-0.150, LL=-0.300, Deadband=0.020 [deg] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_CameraPitch_HH_Trip := 0.300;
rAlarm_CameraPitch_H_Trip := 0.150;
rAlarm_CameraPitch_L_Trip := -0.150;
rAlarm_CameraPitch_LL_Trip := -0.300;
rAlarm_CameraPitch_Deadband := 0.020;

(* Debounce Qualification Timers *)
tonAlarm_CameraPitch_HH_Debounce(IN := (rCameraExtrinsicPitch_Cmd >= rAlarm_CameraPitch_HH_Trip), PT := T#100MS);
tonAlarm_CameraPitch_H_Debounce(IN := (rCameraExtrinsicPitch_Cmd >= rAlarm_CameraPitch_H_Trip) AND (rCameraExtrinsicPitch_Cmd < rAlarm_CameraPitch_HH_Trip), PT := T#100MS);
tonAlarm_CameraPitch_L_Debounce(IN := (rCameraExtrinsicPitch_Cmd <= rAlarm_CameraPitch_L_Trip) AND (rCameraExtrinsicPitch_Cmd > rAlarm_CameraPitch_LL_Trip), PT := T#100MS);
tonAlarm_CameraPitch_LL_Debounce(IN := (rCameraExtrinsicPitch_Cmd <= rAlarm_CameraPitch_LL_Trip), PT := T#100MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_CameraPitch_HH_Debounce.Q THEN
    bAlarm_CameraPitch_HH_Active := TRUE;
ELSIF bAlarm_CameraPitch_HH_Active AND (rCameraExtrinsicPitch_Cmd < (rAlarm_CameraPitch_HH_Trip - rAlarm_CameraPitch_Deadband)) THEN
    bAlarm_CameraPitch_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_CameraPitch_H_Debounce.Q THEN
    bAlarm_CameraPitch_H_Active := TRUE;
ELSIF bAlarm_CameraPitch_H_Active AND ((rCameraExtrinsicPitch_Cmd < (rAlarm_CameraPitch_H_Trip - rAlarm_CameraPitch_Deadband)) OR (rCameraExtrinsicPitch_Cmd >= rAlarm_CameraPitch_HH_Trip)) THEN
    bAlarm_CameraPitch_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_CameraPitch_L_Debounce.Q THEN
    bAlarm_CameraPitch_L_Active := TRUE;
ELSIF bAlarm_CameraPitch_L_Active AND ((rCameraExtrinsicPitch_Cmd > (rAlarm_CameraPitch_L_Trip + rAlarm_CameraPitch_Deadband)) OR (rCameraExtrinsicPitch_Cmd <= rAlarm_CameraPitch_LL_Trip)) THEN
    bAlarm_CameraPitch_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_CameraPitch_LL_Debounce.Q THEN
    bAlarm_CameraPitch_LL_Active := TRUE;
ELSIF bAlarm_CameraPitch_LL_Active AND (rCameraExtrinsicPitch_Cmd > (rAlarm_CameraPitch_LL_Trip + rAlarm_CameraPitch_Deadband)) THEN
    bAlarm_CameraPitch_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: PneumaticSupply - TURNTABLE PNEUMATIC SUPPLY PRESSURE [bar] *)
(* Limits: HH=9.5, H=8.5, L=5.5, LL=4.8, Deadband=0.2 [bar] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_PneumaticSupply_HH_Trip := 9.5;
rAlarm_PneumaticSupply_H_Trip := 8.5;
rAlarm_PneumaticSupply_L_Trip := 5.5;
rAlarm_PneumaticSupply_LL_Trip := 4.8;
rAlarm_PneumaticSupply_Deadband := 0.2;

(* Debounce Qualification Timers *)
tonAlarm_PneumaticSupply_HH_Debounce(IN := (rTurntablePneumaticAirSupply_bar >= rAlarm_PneumaticSupply_HH_Trip), PT := T#150MS);
tonAlarm_PneumaticSupply_H_Debounce(IN := (rTurntablePneumaticAirSupply_bar >= rAlarm_PneumaticSupply_H_Trip) AND (rTurntablePneumaticAirSupply_bar < rAlarm_PneumaticSupply_HH_Trip), PT := T#150MS);
tonAlarm_PneumaticSupply_L_Debounce(IN := (rTurntablePneumaticAirSupply_bar <= rAlarm_PneumaticSupply_L_Trip) AND (rTurntablePneumaticAirSupply_bar > rAlarm_PneumaticSupply_LL_Trip), PT := T#150MS);
tonAlarm_PneumaticSupply_LL_Debounce(IN := (rTurntablePneumaticAirSupply_bar <= rAlarm_PneumaticSupply_LL_Trip), PT := T#150MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_PneumaticSupply_HH_Debounce.Q THEN
    bAlarm_PneumaticSupply_HH_Active := TRUE;
ELSIF bAlarm_PneumaticSupply_HH_Active AND (rTurntablePneumaticAirSupply_bar < (rAlarm_PneumaticSupply_HH_Trip - rAlarm_PneumaticSupply_Deadband)) THEN
    bAlarm_PneumaticSupply_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_PneumaticSupply_H_Debounce.Q THEN
    bAlarm_PneumaticSupply_H_Active := TRUE;
ELSIF bAlarm_PneumaticSupply_H_Active AND ((rTurntablePneumaticAirSupply_bar < (rAlarm_PneumaticSupply_H_Trip - rAlarm_PneumaticSupply_Deadband)) OR (rTurntablePneumaticAirSupply_bar >= rAlarm_PneumaticSupply_HH_Trip)) THEN
    bAlarm_PneumaticSupply_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_PneumaticSupply_L_Debounce.Q THEN
    bAlarm_PneumaticSupply_L_Active := TRUE;
ELSIF bAlarm_PneumaticSupply_L_Active AND ((rTurntablePneumaticAirSupply_bar > (rAlarm_PneumaticSupply_L_Trip + rAlarm_PneumaticSupply_Deadband)) OR (rTurntablePneumaticAirSupply_bar <= rAlarm_PneumaticSupply_LL_Trip)) THEN
    bAlarm_PneumaticSupply_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_PneumaticSupply_LL_Debounce.Q THEN
    bAlarm_PneumaticSupply_LL_Active := TRUE;
ELSIF bAlarm_PneumaticSupply_LL_Active AND (rTurntablePneumaticAirSupply_bar > (rAlarm_PneumaticSupply_LL_Trip + rAlarm_PneumaticSupply_Deadband)) THEN
    bAlarm_PneumaticSupply_LL_Active := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: SteeringTorque - STEERING ROBOT HOLDING REACTION TORQUE [Nm] *)
(* Limits: HH=28.0, H=22.0, L=-22.0, LL=-28.0, Deadband=1.0 [Nm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rAlarm_SteeringTorque_HH_Trip := 28.0;
rAlarm_SteeringTorque_H_Trip := 22.0;
rAlarm_SteeringTorque_L_Trip := -22.0;
rAlarm_SteeringTorque_LL_Trip := -28.0;
rAlarm_SteeringTorque_Deadband := 1.0;

(* Debounce Qualification Timers *)
tonAlarm_SteeringTorque_HH_Debounce(IN := (rSteeringRobotTorque_Cmd >= rAlarm_SteeringTorque_HH_Trip), PT := T#60MS);
tonAlarm_SteeringTorque_H_Debounce(IN := (rSteeringRobotTorque_Cmd >= rAlarm_SteeringTorque_H_Trip) AND (rSteeringRobotTorque_Cmd < rAlarm_SteeringTorque_HH_Trip), PT := T#60MS);
tonAlarm_SteeringTorque_L_Debounce(IN := (rSteeringRobotTorque_Cmd <= rAlarm_SteeringTorque_L_Trip) AND (rSteeringRobotTorque_Cmd > rAlarm_SteeringTorque_LL_Trip), PT := T#60MS);
tonAlarm_SteeringTorque_LL_Debounce(IN := (rSteeringRobotTorque_Cmd <= rAlarm_SteeringTorque_LL_Trip), PT := T#60MS);

(* High-High Trip & Hysteresis Clearing Logic *)
IF tonAlarm_SteeringTorque_HH_Debounce.Q THEN
    bAlarm_SteeringTorque_HH_Active := TRUE;
ELSIF bAlarm_SteeringTorque_HH_Active AND (rSteeringRobotTorque_Cmd < (rAlarm_SteeringTorque_HH_Trip - rAlarm_SteeringTorque_Deadband)) THEN
    bAlarm_SteeringTorque_HH_Active := FALSE;
END_IF;

(* High Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_SteeringTorque_H_Debounce.Q THEN
    bAlarm_SteeringTorque_H_Active := TRUE;
ELSIF bAlarm_SteeringTorque_H_Active AND ((rSteeringRobotTorque_Cmd < (rAlarm_SteeringTorque_H_Trip - rAlarm_SteeringTorque_Deadband)) OR (rSteeringRobotTorque_Cmd >= rAlarm_SteeringTorque_HH_Trip)) THEN
    bAlarm_SteeringTorque_H_Active := FALSE;
END_IF;

(* Low Warning Trip & Hysteresis Clearing Logic *)
IF tonAlarm_SteeringTorque_L_Debounce.Q THEN
    bAlarm_SteeringTorque_L_Active := TRUE;
ELSIF bAlarm_SteeringTorque_L_Active AND ((rSteeringRobotTorque_Cmd > (rAlarm_SteeringTorque_L_Trip + rAlarm_SteeringTorque_Deadband)) OR (rSteeringRobotTorque_Cmd <= rAlarm_SteeringTorque_LL_Trip)) THEN
    bAlarm_SteeringTorque_L_Active := FALSE;
END_IF;

(* Low-Low Trip & Hysteresis Clearing Logic *)
IF tonAlarm_SteeringTorque_LL_Debounce.Q THEN
    bAlarm_SteeringTorque_LL_Active := TRUE;
ELSIF bAlarm_SteeringTorque_LL_Active AND (rSteeringRobotTorque_Cmd > (rAlarm_SteeringTorque_LL_Trip + rAlarm_SteeringTorque_Deadband)) THEN
    bAlarm_SteeringTorque_LL_Active := FALSE;
END_IF;

(* Aggregate Critical Alarm Trip Escalation to Machine Safety Halt *)
IF (bAlarm_FL_Toe_HH_Active OR bAlarm_FL_Toe_LL_Active OR bAlarm_FR_Toe_HH_Active OR bAlarm_FR_Toe_LL_Active OR bAlarm_RL_Toe_HH_Active OR bAlarm_RL_Toe_LL_Active OR bAlarm_RR_Toe_HH_Active OR bAlarm_RR_Toe_LL_Active OR bAlarm_FL_Camber_HH_Active OR bAlarm_FL_Camber_LL_Active OR bAlarm_FR_Camber_HH_Active OR bAlarm_FR_Camber_LL_Active OR bAlarm_RL_Camber_HH_Active OR bAlarm_RL_Camber_LL_Active OR bAlarm_RR_Camber_HH_Active OR bAlarm_RR_Camber_LL_Active OR bAlarm_ThrustAngle_HH_Active OR bAlarm_ThrustAngle_LL_Active OR bAlarm_ChassisTwist_HH_Active OR bAlarm_ChassisTwist_LL_Active OR bAlarm_RadarBoresight_HH_Active OR bAlarm_RadarBoresight_LL_Active OR bAlarm_CameraPitch_HH_Active OR bAlarm_CameraPitch_LL_Active OR bAlarm_PneumaticSupply_HH_Active OR bAlarm_PneumaticSupply_LL_Active OR bAlarm_SteeringTorque_HH_Active OR bAlarm_SteeringTorque_LL_Active) THEN
    bFaultTripped := TRUE;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* High-integrity deterministic safety interlocks executing Category 4 Performance Level e (PL e) / SIL 3 architecture. *)
(* Monitors redundant dual-channel safety contacts, enforces cross-channel discrepancy timers (20 ms maximum),          *)
(* performs dynamic contactor weld detection via External Device Monitoring (EDM), and asserts fail-safe STO.         *)
(* ==================================================================================================================== *)

(* 1. Cell Emergency Stop Dual-Channel Supervision *)
tonEStopDiscrepancyTimer(IN := (bEmergencyStop_ChA XOR bEmergencyStop_ChB), PT := T#20MS);
IF tonEStopDiscrepancyTimer.Q THEN
    bEStopChannelDiscrepancyFault := TRUE;
END_IF;
IF (NOT bEmergencyStop_ChA) OR (NOT bEmergencyStop_ChB) OR bEStopChannelDiscrepancyFault THEN
    bEmergencyStopTripped := TRUE;
ELSE
    bEmergencyStopTripped := FALSE;
END_IF;

(* 2. Technician Drive-Over Safety Pressure Mat Dual-Channel Supervision *)
tonSafetyMatDiscrepancyTimer(IN := (bSafetyMatDriveOver_ChA XOR bSafetyMatDriveOver_ChB), PT := T#20MS);
IF tonSafetyMatDiscrepancyTimer.Q THEN
    bSafetyMatDiscrepancyFault := TRUE;
END_IF;

(* 3. ADAS Target Gantry Sensitive Collision Bumper Edge Supervision *)
tonGantryCollisionDiscrepancyTimer(IN := (bGantryCollisionBumper_ChA XOR bGantryCollisionBumper_ChB), PT := T#20MS);
IF tonGantryCollisionDiscrepancyTimer.Q THEN
    bGantryCollisionDiscrepancyFault := TRUE;
END_IF;

(* 4. Alignment Pit Optical Safety Light Curtain Supervision *)
tonPitLightCurtainDiscrepancyTimer(IN := (bPitLightCurtainMuted_ChA XOR bPitLightCurtainMuted_ChB), PT := T#20MS);
IF tonPitLightCurtainDiscrepancyTimer.Q THEN
    bPitLightCurtainDiscrepancyFault := TRUE;
END_IF;

(* 5. Force-Guided Safety Contactor External Device Monitoring (EDM) *)
(* When safety is energized, aux contacts must open within 250 ms *)
tonEDM_FeedbackTimer(IN := bSafetySystemHealthy_PL_e AND (bSafetyEDM_Contactor1_Aux OR bSafetyEDM_Contactor2_Aux), PT := T#250MS);
IF tonEDM_FeedbackTimer.Q THEN
    bEDM_ContactorWeldedFault := TRUE;
END_IF;

(* 6. Master PL e Safety Permissive Evaluation *)
bSafetySystemHealthy_PL_e := (NOT bEmergencyStopTripped) AND
                             (NOT bEStopChannelDiscrepancyFault) AND
                             (NOT bSafetyMatDiscrepancyFault) AND
                             (NOT bGantryCollisionDiscrepancyFault) AND
                             (NOT bPitLightCurtainDiscrepancyFault) AND
                             (NOT bEDM_ContactorWeldedFault) AND
                             bSafetyGateInterlock_ChA AND bSafetyGateInterlock_ChB AND
                             bGantryCollisionBumper_ChA AND bGantryCollisionBumper_ChB;

(* Direct Fail-Safe Interlock Action on Hazardous Actuators *)
IF NOT bSafetySystemHealthy_PL_e THEN
    bFL_TurntableFloat_Cmd := FALSE;
    bFR_TurntableFloat_Cmd := FALSE;
    bRL_TurntableFloat_Cmd := FALSE;
    bRR_TurntableFloat_Cmd := FALSE;
    bFL_TurntableLock_Cmd := TRUE; (* Lock mechanical clamps *)
    bFR_TurntableLock_Cmd := TRUE;
    bRL_TurntableLock_Cmd := TRUE;
    bRR_TurntableLock_Cmd := TRUE;
    bSteeringRobotClamp_Cmd := FALSE;
    bSteeringRobotExtend_Cmd := FALSE;
    rSteeringRobotTorque_Cmd := 0.0;
    bRadarTargetSimulator_Enable := FALSE;
    rCameraIlluminationPanel_PWM_pct := 0.0;
    bFaultTripped := TRUE;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                                      *)
(* ==================================================================================================================== *)
(* Real-time generation of 32-bit packed industrial words conforming to PackML and OMAC telemetric formats,             *)
(* followed by an unrolled first-principles Statistical Process Control (SPC) Cpk capability engine.                    *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STATUS WORD 1: CELL EXECUTIVE & ACTUATOR STATES                                                                   *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := 16#0000_0000;
IF bSystemReady THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0001; END_IF;
IF bSystemBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0002; END_IF;
IF bAlignmentInTolerance THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0004; END_IF;
IF bADASCalibrationPass THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0008; END_IF;
IF bOverallTestPassed THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0010; END_IF;
IF bFaultTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0020; END_IF;
IF bEmergencyStopTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0040; END_IF;
IF bDegradedSensorModeActive THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0080; END_IF;
IF bOperatorTieRodAdjustmentReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0100; END_IF;
IF bOperatorCamberAdjustmentReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0200; END_IF;
IF bFL_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0400; END_IF;
IF bFR_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0800; END_IF;
IF bRL_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_1000; END_IF;
IF bRR_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_2000; END_IF;
IF bFL_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_4000; END_IF;
IF bFR_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_8000; END_IF;
IF bRL_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0001_0000; END_IF;
IF bRR_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0002_0000; END_IF;
IF bSteeringRobotExtend_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0004_0000; END_IF;
IF bSteeringRobotClamp_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0008_0000; END_IF;
IF bGantry_InTargetPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#0010_0000; END_IF;
IF bRadarTargetSimulator_Enable THEN dwStatusWord1 := dwStatusWord1 OR 16#0020_0000; END_IF;
IF bCAN_FD_SAS_ZeroCalibReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0040_0000; END_IF;
IF bCAN_FD_RadarBoresightBurnReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0080_0000; END_IF;
IF bDoIP_CameraExtrinsicsBurnReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0100_0000; END_IF;
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(iCurrentPackMLState AND 16#0F), 28);

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STATUS WORD 2: SENSOR TRIAD HEALTH & DEGRADED REDUNDANCY FLAGS                                                    *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord2 := 16#0000_0000;
IF bTMR_FL_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0001; END_IF;
IF bTMR_FR_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0002; END_IF;
IF bTMR_RL_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0004; END_IF;
IF bTMR_RR_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0008; END_IF;
IF bTMR_FL_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0010; END_IF;
IF bTMR_FR_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0020; END_IF;
IF bTMR_RL_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0040; END_IF;
IF bTMR_RR_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0080; END_IF;
IF bTMR_FL_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0100; END_IF;
IF bTMR_FR_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0200; END_IF;
IF bTMR_RL_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0400; END_IF;
IF bTMR_RR_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0800; END_IF;
IF bTMR_FL_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_1000; END_IF;
IF bTMR_FR_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_2000; END_IF;
IF bTMR_RL_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_4000; END_IF;
IF bTMR_RR_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_8000; END_IF;
IF bTMR_Gantry_X_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0001_0000; END_IF;
IF bTMR_Gantry_Y_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0002_0000; END_IF;
IF bTMR_Gantry_Z_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0004_0000; END_IF;
IF bTMR_Gantry_Yaw_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0008_0000; END_IF;
IF bTMR_Steer_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0010_0000; END_IF;
IF bEPS_CAN_CommHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#0020_0000; END_IF;
IF bDoIP_SessionActive THEN dwStatusWord2 := dwStatusWord2 OR 16#0040_0000; END_IF;
IF bRadarECU_FlashUnlocked THEN dwStatusWord2 := dwStatusWord2 OR 16#0080_0000; END_IF;
IF bCameraECU_FlashUnlocked THEN dwStatusWord2 := dwStatusWord2 OR 16#0100_0000; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STATUS WORD 3: CHASSIS GEOMETRY TOLERANCE COMPLIANCE BITS                                                         *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord3 := 16#0000_0000;
IF ABS(rFrontTotalToe_PV - rTarget_FrontTotalToe_deg) <= rTolerance_FrontIndividualToe_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0001; END_IF;
IF ABS(rRearTotalToe_PV - rTarget_RearTotalToe_deg) <= rTolerance_RearIndividualToe_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0002; END_IF;
IF ABS(rFrontLeftCamber_PV - rTarget_FrontLeftCamber_deg) <= rTolerance_FrontCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0004; END_IF;
IF ABS(rFrontRightCamber_PV - rTarget_FrontRightCamber_deg) <= rTolerance_FrontCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0008; END_IF;
IF ABS(rRearLeftCamber_PV - rTarget_RearLeftCamber_deg) <= rTolerance_RearCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0010; END_IF;
IF ABS(rRearRightCamber_PV - rTarget_RearRightCamber_deg) <= rTolerance_RearCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0020; END_IF;
IF ABS(rVehicleThrustAngle_PV) <= rMaxPermissibleThrustAngle_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0040; END_IF;
IF ABS(rFrontAxleRideHeightAvg_mm - rTarget_RideHeightNominal_mm) <= rTolerance_RideHeight_mm THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0080; END_IF;
IF ABS(rSuspensionCrossLevelDelta_mm) <= 15.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0100; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STATUS WORD 4: ADAS RADAR & CAMERA ACTIVE CALIBRATION AUDIT FLAGS                                                 *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord4 := 16#0000_0000;
IF ABS(rRadarBoresightYawOffset_Cmd) <= rTolerance_RadarBoresight_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0001; END_IF;
IF ABS(rRadarBoresightPitchOffset_Cmd) <= rTolerance_RadarBoresight_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0002; END_IF;
IF ABS(rCameraExtrinsicPitch_Cmd) <= rTolerance_CameraExtrinsics_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0004; END_IF;
IF ABS(rCameraExtrinsicYaw_Cmd) <= rTolerance_CameraExtrinsics_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0008; END_IF;
IF ABS(rCameraExtrinsicRoll_Cmd) <= rTolerance_CameraExtrinsics_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0010; END_IF;
IF rCamera_PatternReprojectionError_px <= 0.45 THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0020; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM WORD 1: ISA-18.2 CRITICAL HIGH-HIGH PROCESS PARAMETER TRIPS                                                         *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwAlarmWord1 := 16#0000_0000;
IF bAlarm_FL_Toe_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0001; END_IF;
IF bAlarm_FR_Toe_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0002; END_IF;
IF bAlarm_RL_Toe_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0004; END_IF;
IF bAlarm_RR_Toe_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0008; END_IF;
IF bAlarm_FL_Camber_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0010; END_IF;
IF bAlarm_FR_Camber_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0020; END_IF;
IF bAlarm_RL_Camber_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0040; END_IF;
IF bAlarm_RR_Camber_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0080; END_IF;
IF bAlarm_ThrustAngle_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0100; END_IF;
IF bAlarm_ChassisTwist_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0200; END_IF;
IF bAlarm_RadarBoresight_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0400; END_IF;
IF bAlarm_CameraPitch_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0800; END_IF;
IF bAlarm_PneumaticSupply_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_1000; END_IF;
IF bAlarm_SteeringTorque_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_2000; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM WORD 2: ISA-18.2 WARNING HIGH PROCESS PARAMETER TRIPS                                                         *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwAlarmWord2 := 16#0000_0000;
IF bAlarm_FL_Toe_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0001; END_IF;
IF bAlarm_FR_Toe_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0002; END_IF;
IF bAlarm_RL_Toe_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0004; END_IF;
IF bAlarm_RR_Toe_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0008; END_IF;
IF bAlarm_FL_Camber_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0010; END_IF;
IF bAlarm_FR_Camber_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0020; END_IF;
IF bAlarm_RL_Camber_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0040; END_IF;
IF bAlarm_RR_Camber_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0080; END_IF;
IF bAlarm_ThrustAngle_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0100; END_IF;
IF bAlarm_ChassisTwist_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0200; END_IF;
IF bAlarm_RadarBoresight_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0400; END_IF;
IF bAlarm_CameraPitch_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0800; END_IF;
IF bAlarm_PneumaticSupply_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_1000; END_IF;
IF bAlarm_SteeringTorque_H_Active THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_2000; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM WORD 3: ISA-18.2 WARNING LOW PROCESS PARAMETER TRIPS                                                         *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwAlarmWord3 := 16#0000_0000;
IF bAlarm_FL_Toe_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0001; END_IF;
IF bAlarm_FR_Toe_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0002; END_IF;
IF bAlarm_RL_Toe_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0004; END_IF;
IF bAlarm_RR_Toe_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0008; END_IF;
IF bAlarm_FL_Camber_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0010; END_IF;
IF bAlarm_FR_Camber_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0020; END_IF;
IF bAlarm_RL_Camber_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0040; END_IF;
IF bAlarm_RR_Camber_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0080; END_IF;
IF bAlarm_ThrustAngle_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0100; END_IF;
IF bAlarm_ChassisTwist_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0200; END_IF;
IF bAlarm_RadarBoresight_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0400; END_IF;
IF bAlarm_CameraPitch_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0800; END_IF;
IF bAlarm_PneumaticSupply_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_1000; END_IF;
IF bAlarm_SteeringTorque_L_Active THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_2000; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM WORD 4: ISA-18.2 CRITICAL LOW-LOW PROCESS PARAMETER TRIPS                                                         *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwAlarmWord4 := 16#0000_0000;
IF bAlarm_FL_Toe_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0001; END_IF;
IF bAlarm_FR_Toe_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0002; END_IF;
IF bAlarm_RL_Toe_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0004; END_IF;
IF bAlarm_RR_Toe_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0008; END_IF;
IF bAlarm_FL_Camber_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0010; END_IF;
IF bAlarm_FR_Camber_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0020; END_IF;
IF bAlarm_RL_Camber_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0040; END_IF;
IF bAlarm_RR_Camber_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0080; END_IF;
IF bAlarm_ThrustAngle_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0100; END_IF;
IF bAlarm_ChassisTwist_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0200; END_IF;
IF bAlarm_RadarBoresight_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0400; END_IF;
IF bAlarm_CameraPitch_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0800; END_IF;
IF bAlarm_PneumaticSupply_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_1000; END_IF;
IF bAlarm_SteeringTorque_LL_Active THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_2000; END_IF;

(* ALARM WORD 5: SENSOR TRIAD CROSS-CHANNEL DISCREPANCY & CRITICAL FAULTS *)
dwAlarmWord5 := 16#0000_0000;
IF bTMR_FL_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0001; END_IF;
IF bTMR_FR_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0002; END_IF;
IF bTMR_RL_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0004; END_IF;
IF bTMR_RR_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0008; END_IF;
IF bTMR_FL_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0010; END_IF;
IF bTMR_FR_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0020; END_IF;
IF bTMR_RL_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0040; END_IF;
IF bTMR_RR_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0080; END_IF;
IF bTMR_Gantry_X_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0100; END_IF;
IF bTMR_Steer_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0200; END_IF;

(* ALARM WORD 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCK TRIPS *)
dwAlarmWord6 := 16#0000_0000;
IF bEmergencyStopTripped THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0001; END_IF;
IF bEStopChannelDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0002; END_IF;
IF bSafetyMatDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0004; END_IF;
IF bGantryCollisionDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0008; END_IF;
IF bPitLightCurtainDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0010; END_IF;
IF bEDM_ContactorWeldedFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0020; END_IF;

(* ALARM WORD 7: VEHICLE BUS COMMS & ECU FLASHING FAULTS *)
dwAlarmWord7 := 16#0000_0000;
IF NOT bEPS_CAN_CommHealthy THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0001; END_IF;
IF NOT bDoIP_SessionActive THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0002; END_IF;

(* ALARM WORD 8: MACHINE ACTUATOR SERVO POSITIONING & PNEUMATIC SUPPLY TRIPS *)
dwAlarmWord8 := 16#0000_0000;
IF rTurntablePneumaticAirSupply_bar < 5.0 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0001; END_IF;

(* ==================================================================================================================== *)
(* REAL-TIME STATISTICAL PROCESS CONTROL (SPC) CAPABILITY ENGINE (Cpk / Ppk)                                            *)
(* ==================================================================================================================== *)
(* At completion of each certified vehicle cycle (PackML State 15), accumulate statistics for rolling window           *)
(* process capability estimation: Cpk = min( (USL - mu)/(3*sigma), (mu - LSL)/(3*sigma) )                             *)
(* ==================================================================================================================== *)

rSPC_USL_FrontToe := 0.160;
rSPC_LSL_FrontToe := 0.040;
rSPC_USL_FrontCamber := -0.350;
rSPC_LSL_FrontCamber := -0.650;
rSPC_USL_RearToe := 0.220;
rSPC_LSL_RearToe := 0.100;
rSPC_USL_ThrustAngle := 0.050;
rSPC_LSL_ThrustAngle := -0.050;
rSPC_USL_RadarYawOffset := 0.100;
rSPC_LSL_RadarYawOffset := -0.100;
rSPC_USL_CameraPitchOffset := 0.200;
rSPC_LSL_CameraPitchOffset := -0.200;

IF (iCurrentPackMLState = 15) AND tonVehicleEgressRollOff.IN AND (NOT tonVehicleEgressRollOff.Q) THEN
    iSPC_SampleCount := iSPC_SampleCount + 1;
    IF iSPC_SampleCount > 1000 THEN iSPC_SampleCount := 1000; END_IF;

    (* Sample update for parameter FrontToe *)
    rSPC_Sum_FrontToe := rSPC_Sum_FrontToe + rFrontTotalToe_PV;
    rSPC_SumSq_FrontToe := rSPC_SumSq_FrontToe + (rFrontTotalToe_PV * rFrontTotalToe_PV);
    IF iSPC_SampleCount > 1 THEN
        rSPC_Mean_FrontToe := rSPC_Sum_FrontToe / DINT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance_FrontToe := (rSPC_SumSq_FrontToe - ((rSPC_Sum_FrontToe * rSPC_Sum_FrontToe) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);
        IF rSPC_Variance_FrontToe <= 0.000001 THEN rSPC_Variance_FrontToe := 0.000001; END_IF;
        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)
        rSqrtApproximationTerm := rSPC_Variance_FrontToe * 0.5;
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontToe / rSqrtApproximationTerm));
        rSPC_StdDev_FrontToe := rSqrtApproximationTerm;
        rSPC_Cpu_FrontToe := (rSPC_USL_FrontToe - rSPC_Mean_FrontToe) / (3.0 * rSPC_StdDev_FrontToe);
        rSPC_Cpl_FrontToe := (rSPC_Mean_FrontToe - rSPC_LSL_FrontToe) / (3.0 * rSPC_StdDev_FrontToe);
        IF rSPC_Cpu_FrontToe < rSPC_Cpl_FrontToe THEN
            rCpk_FrontToe := rSPC_Cpu_FrontToe;
        ELSE
            rCpk_FrontToe := rSPC_Cpl_FrontToe;
        END_IF;
    END_IF;

    (* Sample update for parameter FrontCamber *)
    rSPC_Sum_FrontCamber := rSPC_Sum_FrontCamber + rFrontLeftCamber_PV;
    rSPC_SumSq_FrontCamber := rSPC_SumSq_FrontCamber + (rFrontLeftCamber_PV * rFrontLeftCamber_PV);
    IF iSPC_SampleCount > 1 THEN
        rSPC_Mean_FrontCamber := rSPC_Sum_FrontCamber / DINT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance_FrontCamber := (rSPC_SumSq_FrontCamber - ((rSPC_Sum_FrontCamber * rSPC_Sum_FrontCamber) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);
        IF rSPC_Variance_FrontCamber <= 0.000001 THEN rSPC_Variance_FrontCamber := 0.000001; END_IF;
        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)
        rSqrtApproximationTerm := rSPC_Variance_FrontCamber * 0.5;
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_FrontCamber / rSqrtApproximationTerm));
        rSPC_StdDev_FrontCamber := rSqrtApproximationTerm;
        rSPC_Cpu_FrontCamber := (rSPC_USL_FrontCamber - rSPC_Mean_FrontCamber) / (3.0 * rSPC_StdDev_FrontCamber);
        rSPC_Cpl_FrontCamber := (rSPC_Mean_FrontCamber - rSPC_LSL_FrontCamber) / (3.0 * rSPC_StdDev_FrontCamber);
        IF rSPC_Cpu_FrontCamber < rSPC_Cpl_FrontCamber THEN
            rCpk_FrontCamber := rSPC_Cpu_FrontCamber;
        ELSE
            rCpk_FrontCamber := rSPC_Cpl_FrontCamber;
        END_IF;
    END_IF;

    (* Sample update for parameter RearToe *)
    rSPC_Sum_RearToe := rSPC_Sum_RearToe + rRearTotalToe_PV;
    rSPC_SumSq_RearToe := rSPC_SumSq_RearToe + (rRearTotalToe_PV * rRearTotalToe_PV);
    IF iSPC_SampleCount > 1 THEN
        rSPC_Mean_RearToe := rSPC_Sum_RearToe / DINT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance_RearToe := (rSPC_SumSq_RearToe - ((rSPC_Sum_RearToe * rSPC_Sum_RearToe) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);
        IF rSPC_Variance_RearToe <= 0.000001 THEN rSPC_Variance_RearToe := 0.000001; END_IF;
        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)
        rSqrtApproximationTerm := rSPC_Variance_RearToe * 0.5;
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RearToe / rSqrtApproximationTerm));
        rSPC_StdDev_RearToe := rSqrtApproximationTerm;
        rSPC_Cpu_RearToe := (rSPC_USL_RearToe - rSPC_Mean_RearToe) / (3.0 * rSPC_StdDev_RearToe);
        rSPC_Cpl_RearToe := (rSPC_Mean_RearToe - rSPC_LSL_RearToe) / (3.0 * rSPC_StdDev_RearToe);
        IF rSPC_Cpu_RearToe < rSPC_Cpl_RearToe THEN
            rCpk_RearToe := rSPC_Cpu_RearToe;
        ELSE
            rCpk_RearToe := rSPC_Cpl_RearToe;
        END_IF;
    END_IF;

    (* Sample update for parameter ThrustAngle *)
    rSPC_Sum_ThrustAngle := rSPC_Sum_ThrustAngle + rVehicleThrustAngle_PV;
    rSPC_SumSq_ThrustAngle := rSPC_SumSq_ThrustAngle + (rVehicleThrustAngle_PV * rVehicleThrustAngle_PV);
    IF iSPC_SampleCount > 1 THEN
        rSPC_Mean_ThrustAngle := rSPC_Sum_ThrustAngle / DINT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance_ThrustAngle := (rSPC_SumSq_ThrustAngle - ((rSPC_Sum_ThrustAngle * rSPC_Sum_ThrustAngle) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);
        IF rSPC_Variance_ThrustAngle <= 0.000001 THEN rSPC_Variance_ThrustAngle := 0.000001; END_IF;
        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)
        rSqrtApproximationTerm := rSPC_Variance_ThrustAngle * 0.5;
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_ThrustAngle / rSqrtApproximationTerm));
        rSPC_StdDev_ThrustAngle := rSqrtApproximationTerm;
        rSPC_Cpu_ThrustAngle := (rSPC_USL_ThrustAngle - rSPC_Mean_ThrustAngle) / (3.0 * rSPC_StdDev_ThrustAngle);
        rSPC_Cpl_ThrustAngle := (rSPC_Mean_ThrustAngle - rSPC_LSL_ThrustAngle) / (3.0 * rSPC_StdDev_ThrustAngle);
        IF rSPC_Cpu_ThrustAngle < rSPC_Cpl_ThrustAngle THEN
            rCpk_ThrustAngle := rSPC_Cpu_ThrustAngle;
        ELSE
            rCpk_ThrustAngle := rSPC_Cpl_ThrustAngle;
        END_IF;
    END_IF;

    (* Sample update for parameter RadarYawOffset *)
    rSPC_Sum_RadarYawOffset := rSPC_Sum_RadarYawOffset + rRadarBoresightYawOffset_Cmd;
    rSPC_SumSq_RadarYawOffset := rSPC_SumSq_RadarYawOffset + (rRadarBoresightYawOffset_Cmd * rRadarBoresightYawOffset_Cmd);
    IF iSPC_SampleCount > 1 THEN
        rSPC_Mean_RadarYawOffset := rSPC_Sum_RadarYawOffset / DINT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance_RadarYawOffset := (rSPC_SumSq_RadarYawOffset - ((rSPC_Sum_RadarYawOffset * rSPC_Sum_RadarYawOffset) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);
        IF rSPC_Variance_RadarYawOffset <= 0.000001 THEN rSPC_Variance_RadarYawOffset := 0.000001; END_IF;
        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)
        rSqrtApproximationTerm := rSPC_Variance_RadarYawOffset * 0.5;
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_RadarYawOffset / rSqrtApproximationTerm));
        rSPC_StdDev_RadarYawOffset := rSqrtApproximationTerm;
        rSPC_Cpu_RadarYawOffset := (rSPC_USL_RadarYawOffset - rSPC_Mean_RadarYawOffset) / (3.0 * rSPC_StdDev_RadarYawOffset);
        rSPC_Cpl_RadarYawOffset := (rSPC_Mean_RadarYawOffset - rSPC_LSL_RadarYawOffset) / (3.0 * rSPC_StdDev_RadarYawOffset);
        IF rSPC_Cpu_RadarYawOffset < rSPC_Cpl_RadarYawOffset THEN
            rCpk_RadarYawOffset := rSPC_Cpu_RadarYawOffset;
        ELSE
            rCpk_RadarYawOffset := rSPC_Cpl_RadarYawOffset;
        END_IF;
    END_IF;

    (* Sample update for parameter CameraPitchOffset *)
    rSPC_Sum_CameraPitchOffset := rSPC_Sum_CameraPitchOffset + rCameraExtrinsicPitch_Cmd;
    rSPC_SumSq_CameraPitchOffset := rSPC_SumSq_CameraPitchOffset + (rCameraExtrinsicPitch_Cmd * rCameraExtrinsicPitch_Cmd);
    IF iSPC_SampleCount > 1 THEN
        rSPC_Mean_CameraPitchOffset := rSPC_Sum_CameraPitchOffset / DINT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance_CameraPitchOffset := (rSPC_SumSq_CameraPitchOffset - ((rSPC_Sum_CameraPitchOffset * rSPC_Sum_CameraPitchOffset) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);
        IF rSPC_Variance_CameraPitchOffset <= 0.000001 THEN rSPC_Variance_CameraPitchOffset := 0.000001; END_IF;
        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)
        rSqrtApproximationTerm := rSPC_Variance_CameraPitchOffset * 0.5;
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_CameraPitchOffset / rSqrtApproximationTerm));
        rSPC_StdDev_CameraPitchOffset := rSqrtApproximationTerm;
        rSPC_Cpu_CameraPitchOffset := (rSPC_USL_CameraPitchOffset - rSPC_Mean_CameraPitchOffset) / (3.0 * rSPC_StdDev_CameraPitchOffset);
        rSPC_Cpl_CameraPitchOffset := (rSPC_Mean_CameraPitchOffset - rSPC_LSL_CameraPitchOffset) / (3.0 * rSPC_StdDev_CameraPitchOffset);
        IF rSPC_Cpu_CameraPitchOffset < rSPC_Cpl_CameraPitchOffset THEN
            rCpk_CameraPitchOffset := rSPC_Cpu_CameraPitchOffset;
        ELSE
            rCpk_CameraPitchOffset := rSPC_Cpl_CameraPitchOffset;
        END_IF;
    END_IF;

END_IF;

END_FUNCTION_BLOCK