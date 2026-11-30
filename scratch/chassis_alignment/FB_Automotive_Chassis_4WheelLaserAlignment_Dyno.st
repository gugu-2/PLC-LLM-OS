FUNCTION_BLOCK FB_Automotive_Chassis_4WheelLaserAlignment_Dyno
(* ============================================================================ *)
(* LUMINA V7 PRINCIPAL AUTOMATION FELLOW - CYBER-PHYSICAL SYSTEMS ARCHITECTURE  *)
(* Asset      : Automated EOL 4-Wheel Laser Geometric Alignment & Dynamic Dyno *)
(* Domain     : Automotive & Commercial Vehicle Final Assembly End-of-Line     *)
(* Standards  : IEC 61131-3 Ed.3, OMAC PackML (17-State), ANSI/ISA-18.2,       *)
(*              ISO 13849-1 Cat 4 PL e, IEC 61508 SIL 3, SAE J670 Chassis Math *)
(* Dynamics   : 8x8 Discrete State-Space Observer + N=8 Unrolled Receding MPC  *)
(* Redundancy : 6x 2oo3 TMR Sensor Triads with Discrepancy Timers & Bumpless    *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Master Control & Cycle Scheduling Inputs --- *)
    bEnableCell                  : BOOL;     (* Master cell enable command [bool] *)
    bCmdStartCycle               : BOOL;     (* PackML cycle start command [bool] *)
    bCmdStopCycle                : BOOL;     (* PackML controlled stop command [bool] *)
    bCmdHoldCycle                : BOOL;     (* PackML hold command [bool] *)
    bCmdUnholdCycle              : BOOL;     (* PackML unhold resume command [bool] *)
    bCmdSuspendCycle             : BOOL;     (* PackML external suspend command [bool] *)
    bCmdUnsuspendCycle           : BOOL;     (* PackML unsuspend command [bool] *)
    bCmdResetFaults              : BOOL;     (* PackML reset/clear fault command [bool] *)
    bCmdAbortCell                : BOOL;     (* PackML immediate abort command [bool] *)
    bAlarmAckGlobal              : BOOL;     (* ISA-18.2 global operator alarm acknowledge [bool] *)
    rScanCycleTime_ms            : LREAL;    (* Deterministic PLC scan period Ts [ms] *)
    iVehicleModelID              : DINT;     (* Recipe selector ID from MES barcode/RFID [id] *)
    rTargetWheelbase_mm          : LREAL;    (* Target vehicle wheelbase L_wb [mm] *)
    rTargetTrackFront_mm         : LREAL;    (* Target front axle track width W_f [mm] *)
    rTargetTrackRear_mm          : LREAL;    (* Target rear axle track width W_r [mm] *)
    rTargetDynoSpeed_kmh         : LREAL;    (* Target roller dynamometer road speed [km/h] *)
    rVehicleMass_kg              : LREAL;    (* Gross vehicle test mass from weighbridge [kg] *)

    (* --- 3D Laser Triangulation Pod Measurements: Front Left (FL) --- *)
    rLaser_FL_Toe_deg            : LREAL;    (* FL laser triangulation individual toe angle [deg] *)
    rLaser_FL_Camber_deg         : LREAL;    (* FL laser triangulation camber angle [deg] *)
    rLaser_FL_Caster_deg         : LREAL;    (* FL swept kingpin caster angle [deg] *)
    rLaser_FL_Setback_mm         : LREAL;    (* FL longitudinal wheel center setback [mm] *)
    rLaser_FL_Runout_mm          : LREAL;    (* FL radial rim runout compensation [mm] *)
    bLaser_FL_SignalValid        : BOOL;     (* FL laser triangulation optical lock valid [bool] *)

    (* --- 3D Laser Triangulation Pod Measurements: Front Right (FR) --- *)
    rLaser_FR_Toe_deg            : LREAL;    (* FR laser triangulation individual toe angle [deg] *)
    rLaser_FR_Camber_deg         : LREAL;    (* FR laser triangulation camber angle [deg] *)
    rLaser_FR_Caster_deg         : LREAL;    (* FR swept kingpin caster angle [deg] *)
    rLaser_FR_Setback_mm         : LREAL;    (* FR longitudinal wheel center setback [mm] *)
    rLaser_FR_Runout_mm          : LREAL;    (* FR radial rim runout compensation [mm] *)
    bLaser_FR_SignalValid        : BOOL;     (* FR laser triangulation optical lock valid [bool] *)

    (* --- 3D Laser Triangulation Pod Measurements: Rear Left (RL) --- *)
    rLaser_RL_Toe_deg            : LREAL;    (* RL laser triangulation individual toe angle [deg] *)
    rLaser_RL_Camber_deg         : LREAL;    (* RL laser triangulation camber angle [deg] *)
    rLaser_RL_Setback_mm         : LREAL;    (* RL longitudinal wheel center setback [mm] *)
    rLaser_RL_Runout_mm          : LREAL;    (* RL radial rim runout compensation [mm] *)
    bLaser_RL_SignalValid        : BOOL;     (* RL laser triangulation optical lock valid [bool] *)

    (* --- 3D Laser Triangulation Pod Measurements: Rear Right (RR) --- *)
    rLaser_RR_Toe_deg            : LREAL;    (* RR laser triangulation individual toe angle [deg] *)
    rLaser_RR_Camber_deg         : LREAL;    (* RR laser triangulation camber angle [deg] *)
    rLaser_RR_Setback_mm         : LREAL;    (* RR longitudinal wheel center setback [mm] *)
    rLaser_RR_Runout_mm          : LREAL;    (* RR radial rim runout compensation [mm] *)
    bLaser_RR_SignalValid        : BOOL;     (* RR laser triangulation optical lock valid [bool] *)

    (* --- Dual-Axle AC Servo Roller Dynamometer Feedbacks (0..120 km/h) --- *)
    rRoller_FL_Speed_kmh         : LREAL;    (* FL AC servo roller peripheral speed [km/h] *)
    rRoller_FR_Speed_kmh         : LREAL;    (* FR AC servo roller peripheral speed [km/h] *)
    rRoller_RL_Speed_kmh         : LREAL;    (* RL AC servo roller peripheral speed [km/h] *)
    rRoller_RR_Speed_kmh         : LREAL;    (* RR AC servo roller peripheral speed [km/h] *)
    rRoller_FL_Torque_Nm         : LREAL;    (* FL AC servo roller shaft reaction torque [Nm] *)
    rRoller_FR_Torque_Nm         : LREAL;    (* FR AC servo roller shaft reaction torque [Nm] *)
    rRoller_RL_Torque_Nm         : LREAL;    (* RL AC servo roller shaft reaction torque [Nm] *)
    rRoller_RR_Torque_Nm         : LREAL;    (* RR AC servo roller shaft reaction torque [Nm] *)
    rDyno_DCBusVoltage_V         : LREAL;    (* Common regenerative inverter DC bus voltage [V] *)
    rDyno_DriveTemp_degC         : LREAL;    (* AC servo IGBT heatsink temperature [deg C] *)
    rWheelbaseServoPos_mm        : LREAL;    (* Rear roller carriage wheelbase linear encoder [mm] *)
    bWheelbaseServoInPos         : BOOL;     (* Rear roller carriage servo in-position [bool] *)

    (* --- Robotic Steering Wheel Lock & Torque Sensor Handshake --- *)
    rSteerRobot_Angle_deg        : LREAL;    (* Steering wheel robot rotary angle encoder [deg] *)
    rSteerRobot_Torque_Nm        : LREAL;    (* Steering wheel robot reaction torque [Nm] *)
    bSteerRobot_Clamped          : BOOL;     (* Steering wheel spoke clamp engaged [bool] *)
    bSteerRobot_Ready            : BOOL;     (* Steering wheel robot controller ready [bool] *)
    bSteerRobot_Fault            : BOOL;     (* Steering wheel robot internal fault [bool] *)

    (* --- 2oo3 TMR Sensor Triad Inputs (6 Redundant Triads x 3 Channels) --- *)
    (* Triad 1: Pneumatic Left Wheel Centering LVDT Position [mm] *)
    rTMR1_CenterLVDT_L_ChA_mm    : LREAL;    (* Triad 1 ChA left centering LVDT displacement [mm] *)
    rTMR1_CenterLVDT_L_ChB_mm    : LREAL;    (* Triad 1 ChB left centering LVDT displacement [mm] *)
    rTMR1_CenterLVDT_L_ChC_mm    : LREAL;    (* Triad 1 ChC left centering LVDT displacement [mm] *)
    bTMR1_ChA_Health             : BOOL;     (* Triad 1 ChA hardware loop health [bool] *)
    bTMR1_ChB_Health             : BOOL;     (* Triad 1 ChB hardware loop health [bool] *)
    bTMR1_ChC_Health             : BOOL;     (* Triad 1 ChC hardware loop health [bool] *)
    (* Triad 2: Pneumatic Right Wheel Centering LVDT Position [mm] *)
    rTMR2_CenterLVDT_R_ChA_mm    : LREAL;    (* Triad 2 ChA right centering LVDT displacement [mm] *)
    rTMR2_CenterLVDT_R_ChB_mm    : LREAL;    (* Triad 2 ChB right centering LVDT displacement [mm] *)
    rTMR2_CenterLVDT_R_ChC_mm    : LREAL;    (* Triad 2 ChC right centering LVDT displacement [mm] *)
    bTMR2_ChA_Health             : BOOL;     (* Triad 2 ChA hardware loop health [bool] *)
    bTMR2_ChB_Health             : BOOL;     (* Triad 2 ChB hardware loop health [bool] *)
    bTMR2_ChC_Health             : BOOL;     (* Triad 2 ChC hardware loop health [bool] *)
    (* Triad 3: Pneumatic Main Manifold Clamp Air Pressure [bar] *)
    rTMR3_AirPress_ChA_bar       : LREAL;    (* Triad 3 ChA clamp header air pressure [bar] *)
    rTMR3_AirPress_ChB_bar       : LREAL;    (* Triad 3 ChB clamp header air pressure [bar] *)
    rTMR3_AirPress_ChC_bar       : LREAL;    (* Triad 3 ChC clamp header air pressure [bar] *)
    bTMR3_ChA_Health             : BOOL;     (* Triad 3 ChA pressure transducer health [bool] *)
    bTMR3_ChB_Health             : BOOL;     (* Triad 3 ChB pressure transducer health [bool] *)
    bTMR3_ChC_Health             : BOOL;     (* Triad 3 ChC pressure transducer health [bool] *)
    (* Triad 4: Front-Axle Master Roller Dyno Tachometer Speed [km/h] *)
    rTMR4_FrontTach_ChA_kmh      : LREAL;    (* Triad 4 ChA front dyno redundant tach speed [km/h] *)
    rTMR4_FrontTach_ChB_kmh      : LREAL;    (* Triad 4 ChB front dyno redundant tach speed [km/h] *)
    rTMR4_FrontTach_ChC_kmh      : LREAL;    (* Triad 4 ChC front dyno redundant tach speed [km/h] *)
    bTMR4_ChA_Health             : BOOL;     (* Triad 4 ChA optical encoder health [bool] *)
    bTMR4_ChB_Health             : BOOL;     (* Triad 4 ChB optical encoder health [bool] *)
    bTMR4_ChC_Health             : BOOL;     (* Triad 4 ChC magnetic resolver health [bool] *)
    (* Triad 5: Rear-Axle Master Roller Dyno Tachometer Speed [km/h] *)
    rTMR5_RearTach_ChA_kmh       : LREAL;    (* Triad 5 ChA rear dyno redundant tach speed [km/h] *)
    rTMR5_RearTach_ChB_kmh       : LREAL;    (* Triad 5 ChB rear dyno redundant tach speed [km/h] *)
    rTMR5_RearTach_ChC_kmh       : LREAL;    (* Triad 5 ChC rear dyno redundant tach speed [km/h] *)
    bTMR5_ChA_Health             : BOOL;     (* Triad 5 ChA optical encoder health [bool] *)
    bTMR5_ChB_Health             : BOOL;     (* Triad 5 ChB optical encoder health [bool] *)
    bTMR5_ChC_Health             : BOOL;     (* Triad 5 ChC magnetic resolver health [bool] *)
    (* Triad 6: Steering Robot Dual-Bridge Reaction Torque [Nm] *)
    rTMR6_SteerTrq_ChA_Nm        : LREAL;    (* Triad 6 ChA steering strain gauge bridge [Nm] *)
    rTMR6_SteerTrq_ChB_Nm        : LREAL;    (* Triad 6 ChB steering strain gauge bridge [Nm] *)
    rTMR6_SteerTrq_ChC_Nm        : LREAL;    (* Triad 6 ChC motor current torque observer [Nm] *)
    bTMR6_ChA_Health             : BOOL;     (* Triad 6 ChA bridge health [bool] *)
    bTMR6_ChB_Health             : BOOL;     (* Triad 6 ChB bridge health [bool] *)
    bTMR6_ChC_Health             : BOOL;     (* Triad 6 ChC current observer health [bool] *)

    (* --- Pneumatic Clamp, Lift Table & Hydraulic Roller Brake Feedbacks --- *)
    rPneumatic_ClampForce_kN     : LREAL;    (* Aggregate centering arm lateral clamp force [kN] *)
    rRollerLift_HydPress_bar     : LREAL;    (* Center lift bridge hydraulic pressure [bar] *)
    bWheelChockFrontLocked       : BOOL;     (* Front safety wheel restraint chock locked [bool] *)
    bWheelChockRearLocked        : BOOL;     (* Rear safety wheel restraint chock locked [bool] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Interlock Inputs --- *)
    bSafe_EStop_ChA              : BOOL;     (* Cell perimeter E-Stop loop Channel A (NC) [bool] *)
    bSafe_EStop_ChB              : BOOL;     (* Cell perimeter E-Stop loop Channel B (NC) [bool] *)
    bSafe_LightCurtain_ChA       : BOOL;     (* Entry/Exit safety light curtain ChA [bool] *)
    bSafe_LightCurtain_ChB       : BOOL;     (* Entry/Exit safety light curtain ChB [bool] *)
    bSafe_PitGate_ChA            : BOOL;     (* Under-chassis inspection pit door guard ChA [bool] *)
    bSafe_PitGate_ChB            : BOOL;     (* Under-chassis inspection pit door guard ChB [bool] *)
    bSafe_WheelCapture_ChA       : BOOL;     (* Vehicle tire-in-roller-pocket sensor ChA [bool] *)
    bSafe_WheelCapture_ChB       : BOOL;     (* Vehicle tire-in-roller-pocket sensor ChB [bool] *)
    bSafe_STO_EDM_Feedback       : BOOL;     (* Dual-contactor STO/SS1 External Device Monitor [bool] *)
    bSafe_SafetyResetBtn         : BOOL;     (* Two-hand/keyed safety relay reset button [bool] *)
END_VAR

VAR_OUTPUT
    (* --- Dual-Axle AC Servo Roller Dynamometer Commands --- *)
    rCmd_Roller_FL_Torque_Nm     : LREAL;    (* MPC FL roller drive torque command [Nm] *)
    rCmd_Roller_FR_Torque_Nm     : LREAL;    (* MPC FR roller drive torque command [Nm] *)
    rCmd_Roller_RL_Torque_Nm     : LREAL;    (* MPC RL roller drive torque command [Nm] *)
    rCmd_Roller_RR_Torque_Nm     : LREAL;    (* MPC RR roller drive torque command [Nm] *)
    rCmd_Roller_FL_SpeedRef_kmh  : LREAL;    (* FL roller speed reference [km/h] *)
    rCmd_Roller_FR_SpeedRef_kmh  : LREAL;    (* FR roller speed reference [km/h] *)
    rCmd_Roller_RL_SpeedRef_kmh  : LREAL;    (* RL roller speed reference [km/h] *)
    rCmd_Roller_RR_SpeedRef_kmh  : LREAL;    (* RR roller speed reference [km/h] *)
    rCmd_WheelbaseServoPos_mm    : LREAL;    (* Rear carriage wheelbase servo target [mm] *)
    bCmd_DynoServoEnable         : BOOL;     (* Master inverter drive run enable [bool] *)
    bCmd_RollerLiftRaise         : BOOL;     (* Raise central roller capture lift bridge [bool] *)
    bCmd_RollerBrakeRelease      : BOOL;     (* Release roller fail-safe spring brake [bool] *)

    (* --- Pneumatic Wheel Centering & Clamping Valve Outputs --- *)
    bCmd_PneumaticCenterExtend   : BOOL;     (* Extend 4-corner wheel centering rollers [bool] *)
    bCmd_PneumaticClampEngage    : BOOL;     (* Engage high-force wheel clamping jaws [bool] *)
    rCmd_ClampPressureProp_bar   : LREAL;    (* Proportional clamp regulator setpoint [bar] *)
    bCmd_LaserShutterOpen        : BOOL;     (* Open 4x 3D laser triangulation pod shutters [bool] *)
    bCmd_LaserCalibrateZero      : BOOL;     (* Trigger laser optical reference calibration [bool] *)

    (* --- Robotic Steering Wheel Lock Handshake Outputs --- *)
    bCmd_SteerRobot_Engage       : BOOL;     (* Command robot to capture steering wheel [bool] *)
    bCmd_SteerRobot_LockZero     : BOOL;     (* Command robot to lock steering at 0 deg [bool] *)
    rCmd_SteerRobot_Target_deg   : LREAL;    (* Target steering wheel angle command [deg] *)
    rCmd_SteerRobot_MaxTrq_Nm    : LREAL;    (* Steering robot torque limit ceiling [Nm] *)

    (* --- Computed Geometric Alignment & Dynamic Chassis KPIs --- *)
    rOut_FrontTotalToe_deg       : LREAL;    (* Filtered front axle total toe [deg] *)
    rOut_FrontTotalToe_mrad      : LREAL;    (* Filtered front axle total toe [mrad] *)
    rOut_RearTotalToe_deg        : LREAL;    (* Filtered rear axle total toe [deg] *)
    rOut_RearTotalToe_mrad       : LREAL;    (* Filtered rear axle total toe [mrad] *)
    rOut_ThrustAngle_deg         : LREAL;    (* Geometric rear axle thrust angle [deg] *)
    rOut_FrontCrossCamber_deg    : LREAL;    (* Front left-to-right cross camber [deg] *)
    rOut_RearCrossCamber_deg     : LREAL;    (* Rear left-to-right cross camber [deg] *)
    rOut_FrontCrossCaster_deg    : LREAL;    (* Front left-to-right cross caster [deg] *)
    rOut_ChassisSkewAngle_mrad   : LREAL;    (* Dynamic observer chassis skew angle [mrad] *)
    rOut_AxleSetbackDiff_mm      : LREAL;    (* Front vs rear axle setback differential [mm] *)
    rOut_DynoMeanSpeed_kmh       : LREAL;    (* 4-roller mean dynamic road speed [km/h] *)
    rOut_DynoSyncError_kmh       : LREAL;    (* Peak inter-axle speed sync error [km/h] *)
    bOut_GeometryPass            : BOOL;     (* EOL geometric alignment within tolerance [bool] *)
    bOut_DynoDynamicPass         : BOOL;     (* EOL 120 km/h dynamic roll test pass [bool] *)

    (* --- PackML, Safety, Alarm & SPC Telemetry Outputs --- *)
    iOut_PackML_State            : DINT;     (* Current OMAC PackML state (0..16) [enum] *)
    iOut_PackML_SubStep          : DINT;     (* Deterministic sub-step index [step] *)
    bOut_SafetyHealthy_PLe       : BOOL;     (* ISO 13849-1 Cat 4 PL e chain healthy [bool] *)
    bOut_SafeTorqueOff_STO       : BOOL;     (* Active Safe Torque Off command (active low) [bool] *)
    bOut_SafeStop1_SS1           : BOOL;     (* Active Safe Stop 1 ramp command [bool] *)
    iOut_HighestAlarmPriority    : DINT;     (* ISA-18.2 highest active priority 0..4 [prio] *)
    iOut_ActiveAlarmCount        : DINT;     (* Total active unacknowledged/active alarms [cnt] *)
    rOut_SPC_Cpk_FrontToe        : LREAL;    (* 50-vehicle rolling Cpk for front total toe [idx] *)
    rOut_SPC_Cpk_ThrustAngle     : LREAL;    (* 50-vehicle rolling Cpk for thrust angle [idx] *)
    rOut_SPC_Cpk_DynoSync        : LREAL;    (* 50-vehicle rolling Cpk for 120 km/h sync [idx] *)
    dwTelemetry_StatusWord0      : DWORD;    (* 32-bit packed PackML & Drive status [bits] *)
    dwTelemetry_StatusWord1      : DWORD;    (* 32-bit packed TMR & Sensor health [bits] *)
    dwTelemetry_AlarmWord0       : DWORD;    (* 32-bit packed ISA-18.2 active alarm map [bits] *)
    dwTelemetry_SafetyWord0      : DWORD;    (* 32-bit packed Cat 4 PL e safety matrix [bits] *)
END_VAR

VAR
    (* --- Initialization Flag & Scan Timing --- *)
    bInitialized                 : BOOL := FALSE; (* First-scan cold-start init flag [bool] *)
    rTs                          : LREAL := 0.010; (* Clamped PLC sample interval [s] *)
    rCycleElapsed_ms             : LREAL := 0.0;  (* Current vehicle test cycle time [ms] *)
    rMPC_ObjectiveJ              : LREAL := 0.0;  (* Instantaneous receding-horizon cost [cost] *)
    iScanCounter                 : DINT := 0;     (* Monotonic PLC scan counter [cnt] *)
    iTotalVehiclesTested         : DINT := 0;     (* Cumulative tested vehicle counter [cnt] *)
    iTotalVehiclesPassed         : DINT := 0;     (* Cumulative first-time-through pass [cnt] *)

    (* --- Physical Plant Constants (Dual-Axle 4-Roller Dyno & Vehicle) --- *)
    rRollerRadius_m              : LREAL := 0.254; (* Dyno steel knurled drum radius [m] *)
    rRollerInertia_kgm2          : LREAL := 18.5;  (* Equivalent roller + motor rotor inertia [kgm2] *)
    rTireRollingRadius_m         : LREAL := 0.325; (* Nominal passenger/SUV tire rolling radius [m] *)
    rCorneringStiffF_Nrad        : LREAL := 68000.0; (* Front axle effective cornering stiffness [N/rad] *)
    rCorneringStiffR_Nrad        : LREAL := 72000.0; (* Rear axle effective cornering stiffness [N/rad] *)
    rSteerRatioNominal           : LREAL := 15.2;  (* Rack-and-pinion overall steering ratio [ratio] *)
    rMaxRollerTorque_Nm          : LREAL := 850.0; (* Peak continuous AC servo shaft torque [Nm] *)
    rMaxTorqueSlew_Nm_s          : LREAL := 2400.0; (* MPC actuator slew rate limit [Nm/s] *)
    rDegToMrad                   : LREAL := 17.453292519943295; (* Conversion deg to mrad [mrad/deg] *)
    rDegToRad                    : LREAL := 0.017453292519943295; (* Conversion deg to rad [rad/deg] *)
    rRadToDeg                    : LREAL := 57.29577951308232;  (* Conversion rad to deg [deg/rad] *)
    rKmhToMs                     : LREAL := 0.2777777777777778; (* Conversion km/h to m/s [m/s] *)
    rMsToKmh                     : LREAL := 3.6;   (* Conversion m/s to km/h [km/h] *)

    (* --- Phase 1: 2oo3 TMR Voting Structures (6 Redundant Sensor Triads) --- *)
    arrTMR_VotedVal              : ARRAY[1..6] OF LREAL; (* Voted physical measurement per triad [eng] *)
    arrTMR_PrevVoted             : ARRAY[1..6] OF LREAL; (* Previous scan voted value for bumpless [eng] *)
    arrTMR_Mode                  : ARRAY[1..6] OF DINT;  (* 3=2oo3, 2=1oo2, 1=1oo1, 0=FAULT [mode] *)
    arrTMR_DiscrepLimit          : ARRAY[1..6] OF LREAL := [1.5, 1.5, 0.35, 1.2, 1.2, 2.5]; (* Pairwise tolerance [eng] *)
    arrTMR_DiscTimerAB_ms        : ARRAY[1..6] OF LREAL; (* Discrepancy timer ChA vs ChB [ms] *)
    arrTMR_DiscTimerBC_ms        : ARRAY[1..6] OF LREAL; (* Discrepancy timer ChB vs ChC [ms] *)
    arrTMR_DiscTimerCA_ms        : ARRAY[1..6] OF LREAL; (* Discrepancy timer ChC vs ChA [ms] *)
    arrTMR_DiscTripTime_ms       : LREAL := 120.0;       (* Discrepancy debounce threshold [ms] *)
    arrTMR_FaultChA              : ARRAY[1..6] OF BOOL;  (* Latched ChA voting fault [bool] *)
    arrTMR_FaultChB              : ARRAY[1..6] OF BOOL;  (* Latched ChB voting fault [bool] *)
    arrTMR_FaultChC              : ARRAY[1..6] OF BOOL;  (* Latched ChC voting fault [bool] *)
    arrTMR_Degraded              : ARRAY[1..6] OF BOOL;  (* Triad operating in 1oo2/1oo1 degraded [bool] *)
    arrTMR_TotalFault            : ARRAY[1..6] OF BOOL;  (* Triad total loss of measurement [bool] *)
    arrTMR_BumplessOffset        : ARRAY[1..6] OF LREAL; (* Bumpless step-suppression bias [eng] *)
    arrTMR_MaxSlewPerScan        : ARRAY[1..6] OF LREAL := [0.8, 0.8, 0.25, 2.0, 2.0, 3.0]; (* Max step [eng] *)

    (* --- Phase 2: 8x8 Discrete State-Space Cyber-Physical Observer Matrices --- *)
    (* State Vector x[1..8]: *)
    (*   x[1]: Front-Left Roller Linear Speed [km/h] *)
    (*   x[2]: Front-Right Roller Linear Speed [km/h] *)
    (*   x[3]: Rear-Left Roller Linear Speed [km/h] *)
    (*   x[4]: Rear-Right Roller Linear Speed [km/h] *)
    (*   x[5]: Dynamic Chassis Yaw Skew Angle [mrad] *)
    (*   x[6]: Dynamic Chassis Yaw Skew Rate [mrad/s] *)
    (*   x[7]: Front-Rear Axle Setback Slip Differential [mm] *)
    (*   x[8]: Steering Rack Compliance Torque State [Nm] *)
    (* Control Vector u[1..4]: *)
    (*   u[1]: FL Roller AC Servo Torque [Nm] *)
    (*   u[2]: FR Roller AC Servo Torque [Nm] *)
    (*   u[3]: RL Roller AC Servo Torque [Nm] *)
    (*   u[4]: RR Roller AC Servo Torque [Nm] *)
    matA                         : ARRAY[1..8, 1..8] OF LREAL; (* Discrete state matrix A (8x8) [dimless] *)
    matB                         : ARRAY[1..8, 1..4] OF LREAL; (* Discrete input matrix B (8x4) [eng/Nm] *)
    matC                         : ARRAY[1..8, 1..8] OF LREAL; (* Output observation matrix C (8x8) [dimless] *)
    matD                         : ARRAY[1..8, 1..4] OF LREAL; (* Direct feedthrough matrix D (8x4) [eng/Nm] *)
    matL_Obs                     : ARRAY[1..8, 1..8] OF LREAL; (* Luenberger observer gain L (8x8) [dimless] *)
    vecX_hat                     : ARRAY[1..8] OF LREAL;       (* Estimated state vector x[k] [eng] *)
    vecX_pred_k1                 : ARRAY[1..8] OF LREAL;       (* Propagated state x[k+1] [eng] *)
    vecU_applied                 : ARRAY[1..4] OF LREAL;       (* Applied roller torque vector u[k] [Nm] *)
    vecY_meas                    : ARRAY[1..8] OF LREAL;       (* Sensor measurement vector y_m[k] [eng] *)
    vecY_hat                     : ARRAY[1..8] OF LREAL;       (* Predicted output vector y_hat[k] [eng] *)
    vecY_innov                   : ARRAY[1..8] OF LREAL;       (* Observer innovation y_m - y_hat [eng] *)
    vecX_ref                     : ARRAY[1..8] OF LREAL;       (* Dynamic reference target x_ref [eng] *)

    (* --- 3D Laser Kinematics & Geometry Computation Variables --- *)
    rCalc_FrontLeftToe_deg       : LREAL := 0.0;  (* Runout-compensated FL toe [deg] *)
    rCalc_FrontRightToe_deg      : LREAL := 0.0;  (* Runout-compensated FR toe [deg] *)
    rCalc_RearLeftToe_deg        : LREAL := 0.0;  (* Runout-compensated RL toe [deg] *)
    rCalc_RearRightToe_deg       : LREAL := 0.0;  (* Runout-compensated RR toe [deg] *)
    rCalc_FrontTotalToe_deg      : LREAL := 0.0;  (* Computed front total toe [deg] *)
    rCalc_RearTotalToe_deg       : LREAL := 0.0;  (* Computed rear total toe [deg] *)
    rCalc_ThrustAngle_deg        : LREAL := 0.0;  (* Computed geometric thrust line [deg] *)
    rCalc_FrontSetback_mm        : LREAL := 0.0;  (* Computed front axle setback [mm] *)
    rCalc_RearSetback_mm         : LREAL := 0.0;  (* Computed rear axle setback [mm] *)
    rCalc_TrackSkewFront_mrad    : LREAL := 0.0;  (* Front laser plane skew angle [mrad] *)
    rCalc_TrackSkewRear_mrad     : LREAL := 0.0;  (* Rear laser plane skew angle [mrad] *)
    rCalc_AckermannErr_deg       : LREAL := 0.0;  (* Steer sweep Ackermann divergence [deg] *)
    rCalc_TireSlipRatioF_pct     : LREAL := 0.0;  (* Front axle longitudinal tire slip [%] *)
    rCalc_TireSlipRatioR_pct     : LREAL := 0.0;  (* Rear axle longitudinal tire slip [%] *)
    rCalc_LatLoadTransfer_N      : LREAL := 0.0;  (* Dynamic lateral load transfer [N] *)

    (* --- Phase 3: Receding-Horizon MPC (N=8) Cost & Gradient Arrays --- *)
    matQ                         : ARRAY[1..8, 1..8] OF LREAL; (* State quadratic penalty Q [cost] *)
    matR                         : ARRAY[1..4, 1..4] OF LREAL; (* Actuator quadratic penalty R [cost] *)
    matP_Term                    : ARRAY[1..8, 1..8] OF LREAL; (* Terminal Riccati penalty P [cost] *)
    mpcX                         : ARRAY[0..8, 1..8] OF LREAL; (* Unrolled horizon states x[0..8] [eng] *)
    mpcU                         : ARRAY[0..7, 1..4] OF LREAL; (* Unrolled horizon inputs u[0..7] [Nm] *)
    mpcLambda                    : ARRAY[0..8, 1..8] OF LREAL; (* Adjoint costates lambda[0..8] [cost] *)
    mpcGradU                     : ARRAY[0..7, 1..4] OF LREAL; (* Input cost gradients dJ/du[0..7] [cost/Nm] *)
    mpcU_Prev                    : ARRAY[1..4] OF LREAL;       (* Previous cycle applied torque [Nm] *)
    rMPC_PGD_Alpha               : LREAL := 0.018;             (* PGD fixed step size alpha [Nm/cost] *)
    rMPC_StageCost               : LREAL := 0.0;               (* Accumulated stage cost [cost] *)
    rMPC_TerminalCost            : LREAL := 0.0;               (* Horizon terminal cost [cost] *)
    iMPC_PGD_Iter                : DINT := 0;                  (* PGD iteration index [iter] *)

    (* --- Phase 4: 17-State OMAC PackML FSM Variables & Dwell Timers --- *)
    iPackML_State                : DINT := 16;   (* Initial PackML STOPPED (16) [enum] *)
    iPackML_PrevState            : DINT := 16;   (* Previous PackML state [enum] *)
    iPackML_SubStep              : DINT := 0;    (* Execute sequence step (0..90) [step] *)
    rPackML_DwellTimer_ms        : LREAL := 0.0; (* State dwell timer [ms] *)
    rSubStep_Timer_ms            : LREAL := 0.0; (* Sub-step timeout/dwell timer [ms] *)
    rDynoRampTarget_kmh          : LREAL := 0.0; (* Ramped speed reference [km/h] *)
    bLatch_VehicleCaptured       : BOOL := FALSE; (* Vehicle wheels seated in rollers [bool] *)
    bLatch_StaticLaserDone       : BOOL := FALSE; (* Static 3D geometric sweep done [bool] *)
    bLatch_SteerLockDone         : BOOL := FALSE; (* Steering robot locked at 0 deg [bool] *)
    bLatch_DynamicTestDone       : BOOL := FALSE; (* 120 km/h dynamic roll test done [bool] *)
    bLatch_CoastDownDone         : BOOL := FALSE; (* Coast-down drag & NVH check done [bool] *)

    (* --- Phase 5: ANSI/ISA-18.2 16-Tag Multi-Tiered Alarm Matrix --- *)
    (* Tags 1..16: *)
    (*  1: Front Total Toe [deg], 2: Rear Total Toe [deg], 3: Thrust Angle [deg], *)
    (*  4: Front Cross Camber [deg], 5: Front Cross Caster [deg], 6: Axle Setback [mm], *)
    (*  7: Mean Dyno Speed [km/h], 8: Inter-Axle Speed Sync Err [km/h], *)
    (*  9: Clamp Air Pressure [bar], 10: Centering LVDT Left [mm], *)
    (* 11: Centering LVDT Right [mm], 12: Steering Robot Torque [Nm], *)
    (* 13: Dyno IGBT Drive Temp [deg C], 14: Dyno DC Bus Voltage [V], *)
    (* 15: Hydraulic Lift Pressure [bar], 16: Wheelbase Servo Pos Err [mm] *)
    arrAlm_PV                    : ARRAY[1..16] OF LREAL; (* Live process variable [eng] *)
    arrAlm_HH_SP                 : ARRAY[1..16] OF LREAL; (* High-High trip setpoint [eng] *)
    arrAlm_H_SP                  : ARRAY[1..16] OF LREAL; (* High trip setpoint [eng] *)
    arrAlm_L_SP                  : ARRAY[1..16] OF LREAL; (* Low trip setpoint [eng] *)
    arrAlm_LL_SP                 : ARRAY[1..16] OF LREAL; (* Low-Low trip setpoint [eng] *)
    arrAlm_Deadband              : ARRAY[1..16] OF LREAL; (* Hysteresis deadband [eng] *)
    arrAlm_HH_Active             : ARRAY[1..16] OF BOOL;  (* Active HH alarm flag [bool] *)
    arrAlm_H_Active              : ARRAY[1..16] OF BOOL;  (* Active H alarm flag [bool] *)
    arrAlm_L_Active              : ARRAY[1..16] OF BOOL;  (* Active L alarm flag [bool] *)
    arrAlm_LL_Active             : ARRAY[1..16] OF BOOL;  (* Active LL alarm flag [bool] *)
    arrAlm_Acked                 : ARRAY[1..16] OF BOOL;  (* Operator acknowledge flag [bool] *)
    arrAlm_Shelved               : ARRAY[1..16] OF BOOL;  (* Maintenance shelf active [bool] *)
    arrAlm_OnTimer_ms            : ARRAY[1..16] OF LREAL; (* Debounce on-delay timer [ms] *)
    arrAlm_OffTimer_ms           : ARRAY[1..16] OF LREAL; (* Debounce off-delay timer [ms] *)
    arrAlm_Priority              : ARRAY[1..16] OF DINT;  (* Dynamic priority 0..4 [prio] *)
    rAlm_DebounceOn_ms           : LREAL := 80.0;         (* Standard ISA-18.2 on debounce [ms] *)
    rAlm_DebounceOff_ms          : LREAL := 250.0;        (* Standard ISA-18.2 off debounce [ms] *)
    bAlm_ChatterDetected         : ARRAY[1..16] OF BOOL;  (* Alarm chattering flag [bool] *)
    arrAlm_TransitionCnt         : ARRAY[1..16] OF DINT;  (* Transition counter for chatter [cnt] *)

    (* --- Phase 6: ISO 13849-1 Cat 4 PL e Safety Interlock Variables --- *)
    bSafetyChainHealthy          : BOOL := FALSE; (* Master Cat 4 PL e chain status [bool] *)
    bSafetyLatchedTrip           : BOOL := FALSE; (* Latched safety fault needing reset [bool] *)
    rSafe_EStop_Disc_ms          : LREAL := 0.0;  (* E-Stop ChA/ChB discrepancy timer [ms] *)
    rSafe_Curtain_Disc_ms        : LREAL := 0.0;  (* Light curtain ChA/ChB discrepancy [ms] *)
    rSafe_PitGate_Disc_ms        : LREAL := 0.0;  (* Pit gate ChA/ChB discrepancy [ms] *)
    rSafe_WheelCap_Disc_ms       : LREAL := 0.0;  (* Wheel capture ChA/ChB discrepancy [ms] *)
    rSafe_EDM_Timer_ms           : LREAL := 0.0;  (* STO contactor EDM monitor timer [ms] *)
    rSafe_SS1_RampTimer_ms       : LREAL := 0.0;  (* Safe Stop 1 controlled deceleration [ms] *)
    bSafe_Fault_EStop            : BOOL := FALSE; (* E-Stop channel or trip fault [bool] *)
    bSafe_Fault_Curtain          : BOOL := FALSE; (* Light curtain breach or discrepancy [bool] *)
    bSafe_Fault_PitGate          : BOOL := FALSE; (* Inspection pit door open/mismatch [bool] *)
    bSafe_Fault_Overspeed        : BOOL := FALSE; (* Dyno roller > 132 km/h PL e trip [bool] *)
    bSafe_Fault_EDM              : BOOL := FALSE; (* Welded contactor EDM fault [bool] *)
    bSafe_Fault_ClampLoss        : BOOL := FALSE; (* Clamp pressure loss during spin [bool] *)

    (* --- Phase 7: Rolling 50-Vehicle SPC Cpk Buffers & Telemetry --- *)
    arrSPC_FrontToe              : ARRAY[1..50] OF LREAL; (* Ring buffer: Front Total Toe [deg] *)
    arrSPC_ThrustAngle           : ARRAY[1..50] OF LREAL; (* Ring buffer: Thrust Angle [deg] *)
    arrSPC_DynoSyncErr           : ARRAY[1..50] OF LREAL; (* Ring buffer: Dyno Sync Err [km/h] *)
    arrSPC_RearToe               : ARRAY[1..50] OF LREAL; (* Ring buffer: Rear Total Toe [deg] *)
    arrSPC_CrossCamber           : ARRAY[1..50] OF LREAL; (* Ring buffer: Front Cross Camber [deg] *)
    arrSPC_SteerTrq              : ARRAY[1..50] OF LREAL; (* Ring buffer: Steer Center Trq [Nm] *)
    iSPC_WriteIdx                : DINT := 1;     (* Circular ring write index 1..50 [idx] *)
    iSPC_SampleCount             : DINT := 0;     (* Populated ring samples 0..50 [cnt] *)
    bSPC_PrevRecordEdge          : BOOL := FALSE; (* Rising-edge trigger for SPC log [bool] *)
    rSPC_Mean_FT                 : LREAL := 0.0;  (* Front Toe sample mean [deg] *)
    rSPC_Std_FT                  : LREAL := 0.0;  (* Front Toe sample sigma [deg] *)
    rSPC_Mean_TA                 : LREAL := 0.0;  (* Thrust Angle sample mean [deg] *)
    rSPC_Std_TA                  : LREAL := 0.0;  (* Thrust Angle sample sigma [deg] *)
    rSPC_Mean_DS                 : LREAL := 0.0;  (* Dyno Sync sample mean [km/h] *)
    rSPC_Std_DS                  : LREAL := 0.0;  (* Dyno Sync sample sigma [km/h] *)
    rSPC_Cpk_RearToe             : LREAL := 0.0;  (* Rear Total Toe Cpk index [idx] *)
    rSPC_Cpk_CrossCamber         : LREAL := 0.0;  (* Front Cross Camber Cpk index [idx] *)
    rSPC_Cpk_SteerTrq            : LREAL := 0.0;  (* Steer Centering Torque Cpk index [idx] *)
END_VAR

(* ============================================================================ *)
(* PHASE 0: COLD-START DETERMINISTIC MATRIX & PARAMETER INITIALIZATION          *)
(* ============================================================================ *)
iScanCounter := iScanCounter + 1;
IF rScanCycleTime_ms < 1.0 THEN
    rTs := 0.001; (* Clamp minimum scan period [s] *)
ELSIF rScanCycleTime_ms > 50.0 THEN
    rTs := 0.050; (* Clamp maximum deterministic scan period [s] *)
ELSE
    rTs := rScanCycleTime_ms * 0.001; (* Convert [ms] to [s] *)
END_IF;

IF NOT bInitialized THEN
    (* Initialize 8x8 Discrete State-Space Matrix A (Ts = 10 ms coupled dyno + chassis) *)
    matA[1,1] := 0.984000; (* State coupling A[1,1] [dimless] *)
    matA[1,2] := 0.004500; (* State coupling A[1,2] [dimless] *)
    matA[1,3] := 0.002000; (* State coupling A[1,3] [dimless] *)
    matA[1,4] := 0.000500; (* State coupling A[1,4] [dimless] *)
    matA[1,5] := -0.012000; (* State coupling A[1,5] [dimless] *)
    matA[1,6] := -0.001500; (* State coupling A[1,6] [dimless] *)
    matA[1,7] := 0.003000; (* State coupling A[1,7] [dimless] *)
    matA[1,8] := 0.000200; (* State coupling A[1,8] [dimless] *)
    matA[2,1] := 0.004500; (* State coupling A[2,1] [dimless] *)
    matA[2,2] := 0.984000; (* State coupling A[2,2] [dimless] *)
    matA[2,3] := 0.000500; (* State coupling A[2,3] [dimless] *)
    matA[2,4] := 0.002000; (* State coupling A[2,4] [dimless] *)
    matA[2,5] := 0.012000; (* State coupling A[2,5] [dimless] *)
    matA[2,6] := 0.001500; (* State coupling A[2,6] [dimless] *)
    matA[2,7] := -0.003000; (* State coupling A[2,7] [dimless] *)
    matA[2,8] := -0.000200; (* State coupling A[2,8] [dimless] *)
    matA[3,1] := 0.002000; (* State coupling A[3,1] [dimless] *)
    matA[3,2] := 0.000500; (* State coupling A[3,2] [dimless] *)
    matA[3,3] := 0.985000; (* State coupling A[3,3] [dimless] *)
    matA[3,4] := 0.004000; (* State coupling A[3,4] [dimless] *)
    matA[3,5] := -0.009500; (* State coupling A[3,5] [dimless] *)
    matA[3,6] := -0.001000; (* State coupling A[3,6] [dimless] *)
    matA[3,7] := -0.004000; (* State coupling A[3,7] [dimless] *)
    matA[3,8] := 0.000100; (* State coupling A[3,8] [dimless] *)
    matA[4,1] := 0.000500; (* State coupling A[4,1] [dimless] *)
    matA[4,2] := 0.002000; (* State coupling A[4,2] [dimless] *)
    matA[4,3] := 0.004000; (* State coupling A[4,3] [dimless] *)
    matA[4,4] := 0.985000; (* State coupling A[4,4] [dimless] *)
    matA[4,5] := 0.009500; (* State coupling A[4,5] [dimless] *)
    matA[4,6] := 0.001000; (* State coupling A[4,6] [dimless] *)
    matA[4,7] := 0.004000; (* State coupling A[4,7] [dimless] *)
    matA[4,8] := -0.000100; (* State coupling A[4,8] [dimless] *)
    matA[5,1] := -0.008000; (* State coupling A[5,1] [dimless] *)
    matA[5,2] := 0.008000; (* State coupling A[5,2] [dimless] *)
    matA[5,3] := -0.005000; (* State coupling A[5,3] [dimless] *)
    matA[5,4] := 0.005000; (* State coupling A[5,4] [dimless] *)
    matA[5,5] := 0.991000; (* State coupling A[5,5] [dimless] *)
    matA[5,6] := 0.009800; (* State coupling A[5,6] [dimless] *)
    matA[5,7] := 0.001200; (* State coupling A[5,7] [dimless] *)
    matA[5,8] := -0.000600; (* State coupling A[5,8] [dimless] *)
    matA[6,1] := -0.025000; (* State coupling A[6,1] [dimless] *)
    matA[6,2] := 0.025000; (* State coupling A[6,2] [dimless] *)
    matA[6,3] := -0.015000; (* State coupling A[6,3] [dimless] *)
    matA[6,4] := 0.015000; (* State coupling A[6,4] [dimless] *)
    matA[6,5] := -0.145000; (* State coupling A[6,5] [dimless] *)
    matA[6,6] := 0.942000; (* State coupling A[6,6] [dimless] *)
    matA[6,7] := 0.004500; (* State coupling A[6,7] [dimless] *)
    matA[6,8] := -0.003500; (* State coupling A[6,8] [dimless] *)
    matA[7,1] := 0.006000; (* State coupling A[7,1] [dimless] *)
    matA[7,2] := -0.006000; (* State coupling A[7,2] [dimless] *)
    matA[7,3] := -0.006000; (* State coupling A[7,3] [dimless] *)
    matA[7,4] := 0.006000; (* State coupling A[7,4] [dimless] *)
    matA[7,5] := 0.003000; (* State coupling A[7,5] [dimless] *)
    matA[7,6] := 0.000500; (* State coupling A[7,6] [dimless] *)
    matA[7,7] := 0.978000; (* State coupling A[7,7] [dimless] *)
    matA[7,8] := 0.000800; (* State coupling A[7,8] [dimless] *)
    matA[8,1] := 0.001500; (* State coupling A[8,1] [dimless] *)
    matA[8,2] := -0.001500; (* State coupling A[8,2] [dimless] *)
    matA[8,3] := 0.000500; (* State coupling A[8,3] [dimless] *)
    matA[8,4] := -0.000500; (* State coupling A[8,4] [dimless] *)
    matA[8,5] := 0.042000; (* State coupling A[8,5] [dimless] *)
    matA[8,6] := 0.011000; (* State coupling A[8,6] [dimless] *)
    matA[8,7] := 0.002200; (* State coupling A[8,7] [dimless] *)
    matA[8,8] := 0.965000; (* State coupling A[8,8] [dimless] *)

    (* Initialize 8x4 Discrete Input Matrix B (Torque [Nm] -> States) *)
    matB[1,1] := 0.014200; (* Input coupling B[1,1] [eng/Nm] *)
    matB[1,2] := 0.000400; (* Input coupling B[1,2] [eng/Nm] *)
    matB[1,3] := 0.000150; (* Input coupling B[1,3] [eng/Nm] *)
    matB[1,4] := 0.000050; (* Input coupling B[1,4] [eng/Nm] *)
    matB[2,1] := 0.000400; (* Input coupling B[2,1] [eng/Nm] *)
    matB[2,2] := 0.014200; (* Input coupling B[2,2] [eng/Nm] *)
    matB[2,3] := 0.000050; (* Input coupling B[2,3] [eng/Nm] *)
    matB[2,4] := 0.000150; (* Input coupling B[2,4] [eng/Nm] *)
    matB[3,1] := 0.000150; (* Input coupling B[3,1] [eng/Nm] *)
    matB[3,2] := 0.000050; (* Input coupling B[3,2] [eng/Nm] *)
    matB[3,3] := 0.014100; (* Input coupling B[3,3] [eng/Nm] *)
    matB[3,4] := 0.000350; (* Input coupling B[3,4] [eng/Nm] *)
    matB[4,1] := 0.000050; (* Input coupling B[4,1] [eng/Nm] *)
    matB[4,2] := 0.000150; (* Input coupling B[4,2] [eng/Nm] *)
    matB[4,3] := 0.000350; (* Input coupling B[4,3] [eng/Nm] *)
    matB[4,4] := 0.014100; (* Input coupling B[4,4] [eng/Nm] *)
    matB[5,1] := -0.000450; (* Input coupling B[5,1] [eng/Nm] *)
    matB[5,2] := 0.000450; (* Input coupling B[5,2] [eng/Nm] *)
    matB[5,3] := -0.000300; (* Input coupling B[5,3] [eng/Nm] *)
    matB[5,4] := 0.000300; (* Input coupling B[5,4] [eng/Nm] *)
    matB[6,1] := -0.002800; (* Input coupling B[6,1] [eng/Nm] *)
    matB[6,2] := 0.002800; (* Input coupling B[6,2] [eng/Nm] *)
    matB[6,3] := -0.001900; (* Input coupling B[6,3] [eng/Nm] *)
    matB[6,4] := 0.001900; (* Input coupling B[6,4] [eng/Nm] *)
    matB[7,1] := 0.000550; (* Input coupling B[7,1] [eng/Nm] *)
    matB[7,2] := -0.000550; (* Input coupling B[7,2] [eng/Nm] *)
    matB[7,3] := -0.000550; (* Input coupling B[7,3] [eng/Nm] *)
    matB[7,4] := 0.000550; (* Input coupling B[7,4] [eng/Nm] *)
    matB[8,1] := 0.001200; (* Input coupling B[8,1] [eng/Nm] *)
    matB[8,2] := -0.001200; (* Input coupling B[8,2] [eng/Nm] *)
    matB[8,3] := 0.000300; (* Input coupling B[8,3] [eng/Nm] *)
    matB[8,4] := -0.000300; (* Input coupling B[8,4] [eng/Nm] *)

    (* Initialize 8x8 Output Observation Matrix C & Direct Feedthrough Matrix D *)
    matC[1,1] := 1.000000; (* Output observation C[1,1] [dimless] *)
    matC[1,2] := 0.000000; (* Output observation C[1,2] [dimless] *)
    matC[1,3] := 0.000000; (* Output observation C[1,3] [dimless] *)
    matC[1,4] := 0.000000; (* Output observation C[1,4] [dimless] *)
    matC[1,5] := 0.000000; (* Output observation C[1,5] [dimless] *)
    matC[1,6] := 0.000000; (* Output observation C[1,6] [dimless] *)
    matC[1,7] := 0.000000; (* Output observation C[1,7] [dimless] *)
    matC[1,8] := 0.000000; (* Output observation C[1,8] [dimless] *)
    matC[2,1] := 0.000000; (* Output observation C[2,1] [dimless] *)
    matC[2,2] := 1.000000; (* Output observation C[2,2] [dimless] *)
    matC[2,3] := 0.000000; (* Output observation C[2,3] [dimless] *)
    matC[2,4] := 0.000000; (* Output observation C[2,4] [dimless] *)
    matC[2,5] := 0.000000; (* Output observation C[2,5] [dimless] *)
    matC[2,6] := 0.000000; (* Output observation C[2,6] [dimless] *)
    matC[2,7] := 0.000000; (* Output observation C[2,7] [dimless] *)
    matC[2,8] := 0.000000; (* Output observation C[2,8] [dimless] *)
    matC[3,1] := 0.000000; (* Output observation C[3,1] [dimless] *)
    matC[3,2] := 0.000000; (* Output observation C[3,2] [dimless] *)
    matC[3,3] := 1.000000; (* Output observation C[3,3] [dimless] *)
    matC[3,4] := 0.000000; (* Output observation C[3,4] [dimless] *)
    matC[3,5] := 0.000000; (* Output observation C[3,5] [dimless] *)
    matC[3,6] := 0.000000; (* Output observation C[3,6] [dimless] *)
    matC[3,7] := 0.000000; (* Output observation C[3,7] [dimless] *)
    matC[3,8] := 0.000000; (* Output observation C[3,8] [dimless] *)
    matC[4,1] := 0.000000; (* Output observation C[4,1] [dimless] *)
    matC[4,2] := 0.000000; (* Output observation C[4,2] [dimless] *)
    matC[4,3] := 0.000000; (* Output observation C[4,3] [dimless] *)
    matC[4,4] := 1.000000; (* Output observation C[4,4] [dimless] *)
    matC[4,5] := 0.000000; (* Output observation C[4,5] [dimless] *)
    matC[4,6] := 0.000000; (* Output observation C[4,6] [dimless] *)
    matC[4,7] := 0.000000; (* Output observation C[4,7] [dimless] *)
    matC[4,8] := 0.000000; (* Output observation C[4,8] [dimless] *)
    matC[5,1] := 0.000000; (* Output observation C[5,1] [dimless] *)
    matC[5,2] := 0.000000; (* Output observation C[5,2] [dimless] *)
    matC[5,3] := 0.000000; (* Output observation C[5,3] [dimless] *)
    matC[5,4] := 0.000000; (* Output observation C[5,4] [dimless] *)
    matC[5,5] := 1.000000; (* Output observation C[5,5] [dimless] *)
    matC[5,6] := 0.000000; (* Output observation C[5,6] [dimless] *)
    matC[5,7] := 0.015000; (* Output observation C[5,7] [dimless] *)
    matC[5,8] := 0.000000; (* Output observation C[5,8] [dimless] *)
    matC[6,1] := 0.000000; (* Output observation C[6,1] [dimless] *)
    matC[6,2] := 0.000000; (* Output observation C[6,2] [dimless] *)
    matC[6,3] := 0.000000; (* Output observation C[6,3] [dimless] *)
    matC[6,4] := 0.000000; (* Output observation C[6,4] [dimless] *)
    matC[6,5] := 0.000000; (* Output observation C[6,5] [dimless] *)
    matC[6,6] := 1.000000; (* Output observation C[6,6] [dimless] *)
    matC[6,7] := 0.000000; (* Output observation C[6,7] [dimless] *)
    matC[6,8] := 0.000000; (* Output observation C[6,8] [dimless] *)
    matC[7,1] := 0.000000; (* Output observation C[7,1] [dimless] *)
    matC[7,2] := 0.000000; (* Output observation C[7,2] [dimless] *)
    matC[7,3] := 0.000000; (* Output observation C[7,3] [dimless] *)
    matC[7,4] := 0.000000; (* Output observation C[7,4] [dimless] *)
    matC[7,5] := 0.000000; (* Output observation C[7,5] [dimless] *)
    matC[7,6] := 0.000000; (* Output observation C[7,6] [dimless] *)
    matC[7,7] := 1.000000; (* Output observation C[7,7] [dimless] *)
    matC[7,8] := 0.000000; (* Output observation C[7,8] [dimless] *)
    matC[8,1] := 0.000000; (* Output observation C[8,1] [dimless] *)
    matC[8,2] := 0.000000; (* Output observation C[8,2] [dimless] *)
    matC[8,3] := 0.000000; (* Output observation C[8,3] [dimless] *)
    matC[8,4] := 0.000000; (* Output observation C[8,4] [dimless] *)
    matC[8,5] := 0.000000; (* Output observation C[8,5] [dimless] *)
    matC[8,6] := 0.000000; (* Output observation C[8,6] [dimless] *)
    matC[8,7] := 0.000000; (* Output observation C[8,7] [dimless] *)
    matC[8,8] := 1.000000; (* Output observation C[8,8] [dimless] *)
    matD[1,1] := 0.000000; (* Direct feedthrough D[1,1] [eng/Nm] *)
    matD[1,2] := 0.000000; (* Direct feedthrough D[1,2] [eng/Nm] *)
    matD[1,3] := 0.000000; (* Direct feedthrough D[1,3] [eng/Nm] *)
    matD[1,4] := 0.000000; (* Direct feedthrough D[1,4] [eng/Nm] *)
    matD[2,1] := 0.000000; (* Direct feedthrough D[2,1] [eng/Nm] *)
    matD[2,2] := 0.000000; (* Direct feedthrough D[2,2] [eng/Nm] *)
    matD[2,3] := 0.000000; (* Direct feedthrough D[2,3] [eng/Nm] *)
    matD[2,4] := 0.000000; (* Direct feedthrough D[2,4] [eng/Nm] *)
    matD[3,1] := 0.000000; (* Direct feedthrough D[3,1] [eng/Nm] *)
    matD[3,2] := 0.000000; (* Direct feedthrough D[3,2] [eng/Nm] *)
    matD[3,3] := 0.000000; (* Direct feedthrough D[3,3] [eng/Nm] *)
    matD[3,4] := 0.000000; (* Direct feedthrough D[3,4] [eng/Nm] *)
    matD[4,1] := 0.000000; (* Direct feedthrough D[4,1] [eng/Nm] *)
    matD[4,2] := 0.000000; (* Direct feedthrough D[4,2] [eng/Nm] *)
    matD[4,3] := 0.000000; (* Direct feedthrough D[4,3] [eng/Nm] *)
    matD[4,4] := 0.000000; (* Direct feedthrough D[4,4] [eng/Nm] *)
    matD[5,1] := 0.000000; (* Direct feedthrough D[5,1] [eng/Nm] *)
    matD[5,2] := 0.000000; (* Direct feedthrough D[5,2] [eng/Nm] *)
    matD[5,3] := 0.000000; (* Direct feedthrough D[5,3] [eng/Nm] *)
    matD[5,4] := 0.000000; (* Direct feedthrough D[5,4] [eng/Nm] *)
    matD[6,1] := 0.000000; (* Direct feedthrough D[6,1] [eng/Nm] *)
    matD[6,2] := 0.000000; (* Direct feedthrough D[6,2] [eng/Nm] *)
    matD[6,3] := 0.000000; (* Direct feedthrough D[6,3] [eng/Nm] *)
    matD[6,4] := 0.000000; (* Direct feedthrough D[6,4] [eng/Nm] *)
    matD[7,1] := 0.000000; (* Direct feedthrough D[7,1] [eng/Nm] *)
    matD[7,2] := 0.000000; (* Direct feedthrough D[7,2] [eng/Nm] *)
    matD[7,3] := 0.000000; (* Direct feedthrough D[7,3] [eng/Nm] *)
    matD[7,4] := 0.000000; (* Direct feedthrough D[7,4] [eng/Nm] *)
    matD[8,1] := 0.000250; (* Direct feedthrough D[8,1] [eng/Nm] *)
    matD[8,2] := -0.000250; (* Direct feedthrough D[8,2] [eng/Nm] *)
    matD[8,3] := 0.000000; (* Direct feedthrough D[8,3] [eng/Nm] *)
    matD[8,4] := 0.000000; (* Direct feedthrough D[8,4] [eng/Nm] *)

    (* Initialize 8x8 Luenberger Observer Gain Matrix L_obs *)
    matL_Obs[1,1] := 0.380000; (* Observer gain L[1,1] [dimless] *)
    matL_Obs[1,2] := 0.040000; (* Observer gain L[1,2] [dimless] *)
    matL_Obs[1,3] := 0.000000; (* Observer gain L[1,3] [dimless] *)
    matL_Obs[1,4] := 0.000000; (* Observer gain L[1,4] [dimless] *)
    matL_Obs[1,5] := 0.000000; (* Observer gain L[1,5] [dimless] *)
    matL_Obs[1,6] := 0.000000; (* Observer gain L[1,6] [dimless] *)
    matL_Obs[1,7] := 0.000000; (* Observer gain L[1,7] [dimless] *)
    matL_Obs[1,8] := 0.000000; (* Observer gain L[1,8] [dimless] *)
    matL_Obs[2,1] := 0.040000; (* Observer gain L[2,1] [dimless] *)
    matL_Obs[2,2] := 0.380000; (* Observer gain L[2,2] [dimless] *)
    matL_Obs[2,3] := 0.040000; (* Observer gain L[2,3] [dimless] *)
    matL_Obs[2,4] := 0.000000; (* Observer gain L[2,4] [dimless] *)
    matL_Obs[2,5] := 0.000000; (* Observer gain L[2,5] [dimless] *)
    matL_Obs[2,6] := 0.000000; (* Observer gain L[2,6] [dimless] *)
    matL_Obs[2,7] := 0.000000; (* Observer gain L[2,7] [dimless] *)
    matL_Obs[2,8] := 0.000000; (* Observer gain L[2,8] [dimless] *)
    matL_Obs[3,1] := 0.000000; (* Observer gain L[3,1] [dimless] *)
    matL_Obs[3,2] := 0.040000; (* Observer gain L[3,2] [dimless] *)
    matL_Obs[3,3] := 0.380000; (* Observer gain L[3,3] [dimless] *)
    matL_Obs[3,4] := 0.040000; (* Observer gain L[3,4] [dimless] *)
    matL_Obs[3,5] := 0.000000; (* Observer gain L[3,5] [dimless] *)
    matL_Obs[3,6] := 0.000000; (* Observer gain L[3,6] [dimless] *)
    matL_Obs[3,7] := 0.000000; (* Observer gain L[3,7] [dimless] *)
    matL_Obs[3,8] := 0.000000; (* Observer gain L[3,8] [dimless] *)
    matL_Obs[4,1] := 0.000000; (* Observer gain L[4,1] [dimless] *)
    matL_Obs[4,2] := 0.000000; (* Observer gain L[4,2] [dimless] *)
    matL_Obs[4,3] := 0.040000; (* Observer gain L[4,3] [dimless] *)
    matL_Obs[4,4] := 0.380000; (* Observer gain L[4,4] [dimless] *)
    matL_Obs[4,5] := 0.000000; (* Observer gain L[4,5] [dimless] *)
    matL_Obs[4,6] := 0.000000; (* Observer gain L[4,6] [dimless] *)
    matL_Obs[4,7] := 0.000000; (* Observer gain L[4,7] [dimless] *)
    matL_Obs[4,8] := 0.000000; (* Observer gain L[4,8] [dimless] *)
    matL_Obs[5,1] := 0.000000; (* Observer gain L[5,1] [dimless] *)
    matL_Obs[5,2] := 0.000000; (* Observer gain L[5,2] [dimless] *)
    matL_Obs[5,3] := 0.000000; (* Observer gain L[5,3] [dimless] *)
    matL_Obs[5,4] := 0.000000; (* Observer gain L[5,4] [dimless] *)
    matL_Obs[5,5] := 0.280000; (* Observer gain L[5,5] [dimless] *)
    matL_Obs[5,6] := 0.000000; (* Observer gain L[5,6] [dimless] *)
    matL_Obs[5,7] := 0.000000; (* Observer gain L[5,7] [dimless] *)
    matL_Obs[5,8] := 0.000000; (* Observer gain L[5,8] [dimless] *)
    matL_Obs[6,1] := 0.000000; (* Observer gain L[6,1] [dimless] *)
    matL_Obs[6,2] := 0.000000; (* Observer gain L[6,2] [dimless] *)
    matL_Obs[6,3] := 0.000000; (* Observer gain L[6,3] [dimless] *)
    matL_Obs[6,4] := 0.000000; (* Observer gain L[6,4] [dimless] *)
    matL_Obs[6,5] := 0.120000; (* Observer gain L[6,5] [dimless] *)
    matL_Obs[6,6] := 0.280000; (* Observer gain L[6,6] [dimless] *)
    matL_Obs[6,7] := 0.000000; (* Observer gain L[6,7] [dimless] *)
    matL_Obs[6,8] := 0.000000; (* Observer gain L[6,8] [dimless] *)
    matL_Obs[7,1] := 0.000000; (* Observer gain L[7,1] [dimless] *)
    matL_Obs[7,2] := 0.000000; (* Observer gain L[7,2] [dimless] *)
    matL_Obs[7,3] := 0.000000; (* Observer gain L[7,3] [dimless] *)
    matL_Obs[7,4] := 0.000000; (* Observer gain L[7,4] [dimless] *)
    matL_Obs[7,5] := 0.000000; (* Observer gain L[7,5] [dimless] *)
    matL_Obs[7,6] := 0.000000; (* Observer gain L[7,6] [dimless] *)
    matL_Obs[7,7] := 0.240000; (* Observer gain L[7,7] [dimless] *)
    matL_Obs[7,8] := 0.000000; (* Observer gain L[7,8] [dimless] *)
    matL_Obs[8,1] := 0.000000; (* Observer gain L[8,1] [dimless] *)
    matL_Obs[8,2] := 0.000000; (* Observer gain L[8,2] [dimless] *)
    matL_Obs[8,3] := 0.000000; (* Observer gain L[8,3] [dimless] *)
    matL_Obs[8,4] := 0.000000; (* Observer gain L[8,4] [dimless] *)
    matL_Obs[8,5] := 0.000000; (* Observer gain L[8,5] [dimless] *)
    matL_Obs[8,6] := 0.000000; (* Observer gain L[8,6] [dimless] *)
    matL_Obs[8,7] := 0.000000; (* Observer gain L[8,7] [dimless] *)
    matL_Obs[8,8] := 0.240000; (* Observer gain L[8,8] [dimless] *)

    (* Initialize MPC Weighting Matrices Q (8x8), R (4x4), and Terminal P (8x8) *)
    matQ[1,1] := 45.000000; (* MPC state weight Q[1,1] [cost] *)
    matQ[1,2] := -8.000000; (* MPC state weight Q[1,2] [cost] *)
    matQ[1,3] := -8.000000; (* MPC state weight Q[1,3] [cost] *)
    matQ[1,4] := -8.000000; (* MPC state weight Q[1,4] [cost] *)
    matQ[1,5] := 0.000000; (* MPC state weight Q[1,5] [cost] *)
    matQ[1,6] := 0.000000; (* MPC state weight Q[1,6] [cost] *)
    matQ[1,7] := 0.000000; (* MPC state weight Q[1,7] [cost] *)
    matQ[1,8] := 0.000000; (* MPC state weight Q[1,8] [cost] *)
    matQ[2,1] := -8.000000; (* MPC state weight Q[2,1] [cost] *)
    matQ[2,2] := 45.000000; (* MPC state weight Q[2,2] [cost] *)
    matQ[2,3] := -8.000000; (* MPC state weight Q[2,3] [cost] *)
    matQ[2,4] := -8.000000; (* MPC state weight Q[2,4] [cost] *)
    matQ[2,5] := 0.000000; (* MPC state weight Q[2,5] [cost] *)
    matQ[2,6] := 0.000000; (* MPC state weight Q[2,6] [cost] *)
    matQ[2,7] := 0.000000; (* MPC state weight Q[2,7] [cost] *)
    matQ[2,8] := 0.000000; (* MPC state weight Q[2,8] [cost] *)
    matQ[3,1] := -8.000000; (* MPC state weight Q[3,1] [cost] *)
    matQ[3,2] := -8.000000; (* MPC state weight Q[3,2] [cost] *)
    matQ[3,3] := 45.000000; (* MPC state weight Q[3,3] [cost] *)
    matQ[3,4] := -8.000000; (* MPC state weight Q[3,4] [cost] *)
    matQ[3,5] := 0.000000; (* MPC state weight Q[3,5] [cost] *)
    matQ[3,6] := 0.000000; (* MPC state weight Q[3,6] [cost] *)
    matQ[3,7] := 0.000000; (* MPC state weight Q[3,7] [cost] *)
    matQ[3,8] := 0.000000; (* MPC state weight Q[3,8] [cost] *)
    matQ[4,1] := -8.000000; (* MPC state weight Q[4,1] [cost] *)
    matQ[4,2] := -8.000000; (* MPC state weight Q[4,2] [cost] *)
    matQ[4,3] := -8.000000; (* MPC state weight Q[4,3] [cost] *)
    matQ[4,4] := 45.000000; (* MPC state weight Q[4,4] [cost] *)
    matQ[4,5] := 0.000000; (* MPC state weight Q[4,5] [cost] *)
    matQ[4,6] := 0.000000; (* MPC state weight Q[4,6] [cost] *)
    matQ[4,7] := 0.000000; (* MPC state weight Q[4,7] [cost] *)
    matQ[4,8] := 0.000000; (* MPC state weight Q[4,8] [cost] *)
    matQ[5,1] := 0.000000; (* MPC state weight Q[5,1] [cost] *)
    matQ[5,2] := 0.000000; (* MPC state weight Q[5,2] [cost] *)
    matQ[5,3] := 0.000000; (* MPC state weight Q[5,3] [cost] *)
    matQ[5,4] := 0.000000; (* MPC state weight Q[5,4] [cost] *)
    matQ[5,5] := 120.000000; (* MPC state weight Q[5,5] [cost] *)
    matQ[5,6] := 0.000000; (* MPC state weight Q[5,6] [cost] *)
    matQ[5,7] := 0.000000; (* MPC state weight Q[5,7] [cost] *)
    matQ[5,8] := 0.000000; (* MPC state weight Q[5,8] [cost] *)
    matQ[6,1] := 0.000000; (* MPC state weight Q[6,1] [cost] *)
    matQ[6,2] := 0.000000; (* MPC state weight Q[6,2] [cost] *)
    matQ[6,3] := 0.000000; (* MPC state weight Q[6,3] [cost] *)
    matQ[6,4] := 0.000000; (* MPC state weight Q[6,4] [cost] *)
    matQ[6,5] := 0.000000; (* MPC state weight Q[6,5] [cost] *)
    matQ[6,6] := 18.000000; (* MPC state weight Q[6,6] [cost] *)
    matQ[6,7] := 0.000000; (* MPC state weight Q[6,7] [cost] *)
    matQ[6,8] := 0.000000; (* MPC state weight Q[6,8] [cost] *)
    matQ[7,1] := 0.000000; (* MPC state weight Q[7,1] [cost] *)
    matQ[7,2] := 0.000000; (* MPC state weight Q[7,2] [cost] *)
    matQ[7,3] := 0.000000; (* MPC state weight Q[7,3] [cost] *)
    matQ[7,4] := 0.000000; (* MPC state weight Q[7,4] [cost] *)
    matQ[7,5] := 0.000000; (* MPC state weight Q[7,5] [cost] *)
    matQ[7,6] := 0.000000; (* MPC state weight Q[7,6] [cost] *)
    matQ[7,7] := 65.000000; (* MPC state weight Q[7,7] [cost] *)
    matQ[7,8] := 0.000000; (* MPC state weight Q[7,8] [cost] *)
    matQ[8,1] := 0.000000; (* MPC state weight Q[8,1] [cost] *)
    matQ[8,2] := 0.000000; (* MPC state weight Q[8,2] [cost] *)
    matQ[8,3] := 0.000000; (* MPC state weight Q[8,3] [cost] *)
    matQ[8,4] := 0.000000; (* MPC state weight Q[8,4] [cost] *)
    matQ[8,5] := 0.000000; (* MPC state weight Q[8,5] [cost] *)
    matQ[8,6] := 0.000000; (* MPC state weight Q[8,6] [cost] *)
    matQ[8,7] := 0.000000; (* MPC state weight Q[8,7] [cost] *)
    matQ[8,8] := 12.000000; (* MPC state weight Q[8,8] [cost] *)
    matR[1,1] := 0.085000; (* MPC control weight R[1,1] [cost] *)
    matR[1,2] := -0.005000; (* MPC control weight R[1,2] [cost] *)
    matR[1,3] := -0.005000; (* MPC control weight R[1,3] [cost] *)
    matR[1,4] := -0.005000; (* MPC control weight R[1,4] [cost] *)
    matR[2,1] := -0.005000; (* MPC control weight R[2,1] [cost] *)
    matR[2,2] := 0.085000; (* MPC control weight R[2,2] [cost] *)
    matR[2,3] := -0.005000; (* MPC control weight R[2,3] [cost] *)
    matR[2,4] := -0.005000; (* MPC control weight R[2,4] [cost] *)
    matR[3,1] := -0.005000; (* MPC control weight R[3,1] [cost] *)
    matR[3,2] := -0.005000; (* MPC control weight R[3,2] [cost] *)
    matR[3,3] := 0.085000; (* MPC control weight R[3,3] [cost] *)
    matR[3,4] := -0.005000; (* MPC control weight R[3,4] [cost] *)
    matR[4,1] := -0.005000; (* MPC control weight R[4,1] [cost] *)
    matR[4,2] := -0.005000; (* MPC control weight R[4,2] [cost] *)
    matR[4,3] := -0.005000; (* MPC control weight R[4,3] [cost] *)
    matR[4,4] := 0.085000; (* MPC control weight R[4,4] [cost] *)
    matP_Term[1,1] := 108.000000; (* MPC terminal weight P[1,1] [cost] *)
    matP_Term[1,2] := -14.000000; (* MPC terminal weight P[1,2] [cost] *)
    matP_Term[1,3] := -14.000000; (* MPC terminal weight P[1,3] [cost] *)
    matP_Term[1,4] := -14.000000; (* MPC terminal weight P[1,4] [cost] *)
    matP_Term[1,5] := 0.000000; (* MPC terminal weight P[1,5] [cost] *)
    matP_Term[1,6] := 0.000000; (* MPC terminal weight P[1,6] [cost] *)
    matP_Term[1,7] := 0.000000; (* MPC terminal weight P[1,7] [cost] *)
    matP_Term[1,8] := 0.000000; (* MPC terminal weight P[1,8] [cost] *)
    matP_Term[2,1] := -14.000000; (* MPC terminal weight P[2,1] [cost] *)
    matP_Term[2,2] := 108.000000; (* MPC terminal weight P[2,2] [cost] *)
    matP_Term[2,3] := -14.000000; (* MPC terminal weight P[2,3] [cost] *)
    matP_Term[2,4] := -14.000000; (* MPC terminal weight P[2,4] [cost] *)
    matP_Term[2,5] := 0.000000; (* MPC terminal weight P[2,5] [cost] *)
    matP_Term[2,6] := 0.000000; (* MPC terminal weight P[2,6] [cost] *)
    matP_Term[2,7] := 0.000000; (* MPC terminal weight P[2,7] [cost] *)
    matP_Term[2,8] := 0.000000; (* MPC terminal weight P[2,8] [cost] *)
    matP_Term[3,1] := -14.000000; (* MPC terminal weight P[3,1] [cost] *)
    matP_Term[3,2] := -14.000000; (* MPC terminal weight P[3,2] [cost] *)
    matP_Term[3,3] := 108.000000; (* MPC terminal weight P[3,3] [cost] *)
    matP_Term[3,4] := -14.000000; (* MPC terminal weight P[3,4] [cost] *)
    matP_Term[3,5] := 0.000000; (* MPC terminal weight P[3,5] [cost] *)
    matP_Term[3,6] := 0.000000; (* MPC terminal weight P[3,6] [cost] *)
    matP_Term[3,7] := 0.000000; (* MPC terminal weight P[3,7] [cost] *)
    matP_Term[3,8] := 0.000000; (* MPC terminal weight P[3,8] [cost] *)
    matP_Term[4,1] := -14.000000; (* MPC terminal weight P[4,1] [cost] *)
    matP_Term[4,2] := -14.000000; (* MPC terminal weight P[4,2] [cost] *)
    matP_Term[4,3] := -14.000000; (* MPC terminal weight P[4,3] [cost] *)
    matP_Term[4,4] := 108.000000; (* MPC terminal weight P[4,4] [cost] *)
    matP_Term[4,5] := 0.000000; (* MPC terminal weight P[4,5] [cost] *)
    matP_Term[4,6] := 0.000000; (* MPC terminal weight P[4,6] [cost] *)
    matP_Term[4,7] := 0.000000; (* MPC terminal weight P[4,7] [cost] *)
    matP_Term[4,8] := 0.000000; (* MPC terminal weight P[4,8] [cost] *)
    matP_Term[5,1] := 0.000000; (* MPC terminal weight P[5,1] [cost] *)
    matP_Term[5,2] := 0.000000; (* MPC terminal weight P[5,2] [cost] *)
    matP_Term[5,3] := 0.000000; (* MPC terminal weight P[5,3] [cost] *)
    matP_Term[5,4] := 0.000000; (* MPC terminal weight P[5,4] [cost] *)
    matP_Term[5,5] := 288.000000; (* MPC terminal weight P[5,5] [cost] *)
    matP_Term[5,6] := 0.000000; (* MPC terminal weight P[5,6] [cost] *)
    matP_Term[5,7] := 0.000000; (* MPC terminal weight P[5,7] [cost] *)
    matP_Term[5,8] := 0.000000; (* MPC terminal weight P[5,8] [cost] *)
    matP_Term[6,1] := 0.000000; (* MPC terminal weight P[6,1] [cost] *)
    matP_Term[6,2] := 0.000000; (* MPC terminal weight P[6,2] [cost] *)
    matP_Term[6,3] := 0.000000; (* MPC terminal weight P[6,3] [cost] *)
    matP_Term[6,4] := 0.000000; (* MPC terminal weight P[6,4] [cost] *)
    matP_Term[6,5] := 0.000000; (* MPC terminal weight P[6,5] [cost] *)
    matP_Term[6,6] := 43.200000; (* MPC terminal weight P[6,6] [cost] *)
    matP_Term[6,7] := 0.000000; (* MPC terminal weight P[6,7] [cost] *)
    matP_Term[6,8] := 0.000000; (* MPC terminal weight P[6,8] [cost] *)
    matP_Term[7,1] := 0.000000; (* MPC terminal weight P[7,1] [cost] *)
    matP_Term[7,2] := 0.000000; (* MPC terminal weight P[7,2] [cost] *)
    matP_Term[7,3] := 0.000000; (* MPC terminal weight P[7,3] [cost] *)
    matP_Term[7,4] := 0.000000; (* MPC terminal weight P[7,4] [cost] *)
    matP_Term[7,5] := 0.000000; (* MPC terminal weight P[7,5] [cost] *)
    matP_Term[7,6] := 0.000000; (* MPC terminal weight P[7,6] [cost] *)
    matP_Term[7,7] := 156.000000; (* MPC terminal weight P[7,7] [cost] *)
    matP_Term[7,8] := 0.000000; (* MPC terminal weight P[7,8] [cost] *)
    matP_Term[8,1] := 0.000000; (* MPC terminal weight P[8,1] [cost] *)
    matP_Term[8,2] := 0.000000; (* MPC terminal weight P[8,2] [cost] *)
    matP_Term[8,3] := 0.000000; (* MPC terminal weight P[8,3] [cost] *)
    matP_Term[8,4] := 0.000000; (* MPC terminal weight P[8,4] [cost] *)
    matP_Term[8,5] := 0.000000; (* MPC terminal weight P[8,5] [cost] *)
    matP_Term[8,6] := 0.000000; (* MPC terminal weight P[8,6] [cost] *)
    matP_Term[8,7] := 0.000000; (* MPC terminal weight P[8,7] [cost] *)
    matP_Term[8,8] := 28.800000; (* MPC terminal weight P[8,8] [cost] *)

    (* Initialize ANSI/ISA-18.2 16-Tag Alarm Trip Points & Deadbands *)
    (* Alarm Tag 01: Front Total Toe [deg] *)
    arrAlm_HH_SP[1] := 0.450; (* HH Trip Front Total Toe [deg] *)
    arrAlm_H_SP[1]  := 0.250; (* H Trip Front Total Toe [deg] *)
    arrAlm_L_SP[1]  := -0.250; (* L Trip Front Total Toe [deg] *)
    arrAlm_LL_SP[1] := -0.450; (* LL Trip Front Total Toe [deg] *)
    arrAlm_Deadband[1] := 0.030; (* Hysteresis deadband Front Total Toe [deg] *)
    arrAlm_Acked[1] := TRUE;
    (* Alarm Tag 02: Rear Total Toe [deg] *)
    arrAlm_HH_SP[2] := 0.400; (* HH Trip Rear Total Toe [deg] *)
    arrAlm_H_SP[2]  := 0.220; (* H Trip Rear Total Toe [deg] *)
    arrAlm_L_SP[2]  := -0.220; (* L Trip Rear Total Toe [deg] *)
    arrAlm_LL_SP[2] := -0.400; (* LL Trip Rear Total Toe [deg] *)
    arrAlm_Deadband[2] := 0.030; (* Hysteresis deadband Rear Total Toe [deg] *)
    arrAlm_Acked[2] := TRUE;
    (* Alarm Tag 03: Geometric Thrust Angle [deg] *)
    arrAlm_HH_SP[3] := 0.300; (* HH Trip Geometric Thrust Angle [deg] *)
    arrAlm_H_SP[3]  := 0.150; (* H Trip Geometric Thrust Angle [deg] *)
    arrAlm_L_SP[3]  := -0.150; (* L Trip Geometric Thrust Angle [deg] *)
    arrAlm_LL_SP[3] := -0.300; (* LL Trip Geometric Thrust Angle [deg] *)
    arrAlm_Deadband[3] := 0.020; (* Hysteresis deadband Geometric Thrust Angle [deg] *)
    arrAlm_Acked[3] := TRUE;
    (* Alarm Tag 04: Front Cross Camber [deg] *)
    arrAlm_HH_SP[4] := 0.800; (* HH Trip Front Cross Camber [deg] *)
    arrAlm_H_SP[4]  := 0.500; (* H Trip Front Cross Camber [deg] *)
    arrAlm_L_SP[4]  := -0.500; (* L Trip Front Cross Camber [deg] *)
    arrAlm_LL_SP[4] := -0.800; (* LL Trip Front Cross Camber [deg] *)
    arrAlm_Deadband[4] := 0.040; (* Hysteresis deadband Front Cross Camber [deg] *)
    arrAlm_Acked[4] := TRUE;
    (* Alarm Tag 05: Front Cross Caster [deg] *)
    arrAlm_HH_SP[5] := 1.000; (* HH Trip Front Cross Caster [deg] *)
    arrAlm_H_SP[5]  := 0.650; (* H Trip Front Cross Caster [deg] *)
    arrAlm_L_SP[5]  := -0.650; (* L Trip Front Cross Caster [deg] *)
    arrAlm_LL_SP[5] := -1.000; (* LL Trip Front Cross Caster [deg] *)
    arrAlm_Deadband[5] := 0.050; (* Hysteresis deadband Front Cross Caster [deg] *)
    arrAlm_Acked[5] := TRUE;
    (* Alarm Tag 06: Axle Setback Diff [mm] *)
    arrAlm_HH_SP[6] := 6.000; (* HH Trip Axle Setback Diff [mm] *)
    arrAlm_H_SP[6]  := 3.500; (* H Trip Axle Setback Diff [mm] *)
    arrAlm_L_SP[6]  := -3.500; (* L Trip Axle Setback Diff [mm] *)
    arrAlm_LL_SP[6] := -6.000; (* LL Trip Axle Setback Diff [mm] *)
    arrAlm_Deadband[6] := 0.250; (* Hysteresis deadband Axle Setback Diff [mm] *)
    arrAlm_Acked[6] := TRUE;
    (* Alarm Tag 07: Dyno Mean Speed [km/h] *)
    arrAlm_HH_SP[7] := 128.000; (* HH Trip Dyno Mean Speed [km/h] *)
    arrAlm_H_SP[7]  := 122.500; (* H Trip Dyno Mean Speed [km/h] *)
    arrAlm_L_SP[7]  := -2.000; (* L Trip Dyno Mean Speed [km/h] *)
    arrAlm_LL_SP[7] := -5.000; (* LL Trip Dyno Mean Speed [km/h] *)
    arrAlm_Deadband[7] := 1.000; (* Hysteresis deadband Dyno Mean Speed [km/h] *)
    arrAlm_Acked[7] := TRUE;
    (* Alarm Tag 08: Inter-Axle Sync Error [km/h] *)
    arrAlm_HH_SP[8] := 2.500; (* HH Trip Inter-Axle Sync Error [km/h] *)
    arrAlm_H_SP[8]  := 1.200; (* H Trip Inter-Axle Sync Error [km/h] *)
    arrAlm_L_SP[8]  := -1.200; (* L Trip Inter-Axle Sync Error [km/h] *)
    arrAlm_LL_SP[8] := -2.500; (* LL Trip Inter-Axle Sync Error [km/h] *)
    arrAlm_Deadband[8] := 0.150; (* Hysteresis deadband Inter-Axle Sync Error [km/h] *)
    arrAlm_Acked[8] := TRUE;
    (* Alarm Tag 09: Pneumatic Clamp Air [bar] *)
    arrAlm_HH_SP[9] := 8.800; (* HH Trip Pneumatic Clamp Air [bar] *)
    arrAlm_H_SP[9]  := 8.200; (* H Trip Pneumatic Clamp Air [bar] *)
    arrAlm_L_SP[9]  := 5.500; (* L Trip Pneumatic Clamp Air [bar] *)
    arrAlm_LL_SP[9] := 4.800; (* LL Trip Pneumatic Clamp Air [bar] *)
    arrAlm_Deadband[9] := 0.200; (* Hysteresis deadband Pneumatic Clamp Air [bar] *)
    arrAlm_Acked[9] := TRUE;
    (* Alarm Tag 10: Centering LVDT Left [mm] *)
    arrAlm_HH_SP[10] := 145.000; (* HH Trip Centering LVDT Left [mm] *)
    arrAlm_H_SP[10]  := 138.000; (* H Trip Centering LVDT Left [mm] *)
    arrAlm_L_SP[10]  := 2.000; (* L Trip Centering LVDT Left [mm] *)
    arrAlm_LL_SP[10] := -2.000; (* LL Trip Centering LVDT Left [mm] *)
    arrAlm_Deadband[10] := 1.000; (* Hysteresis deadband Centering LVDT Left [mm] *)
    arrAlm_Acked[10] := TRUE;
    (* Alarm Tag 11: Centering LVDT Right [mm] *)
    arrAlm_HH_SP[11] := 145.000; (* HH Trip Centering LVDT Right [mm] *)
    arrAlm_H_SP[11]  := 138.000; (* H Trip Centering LVDT Right [mm] *)
    arrAlm_L_SP[11]  := 2.000; (* L Trip Centering LVDT Right [mm] *)
    arrAlm_LL_SP[11] := -2.000; (* LL Trip Centering LVDT Right [mm] *)
    arrAlm_Deadband[11] := 1.000; (* Hysteresis deadband Centering LVDT Right [mm] *)
    arrAlm_Acked[11] := TRUE;
    (* Alarm Tag 12: Steering Robot Torque [Nm] *)
    arrAlm_HH_SP[12] := 35.000; (* HH Trip Steering Robot Torque [Nm] *)
    arrAlm_H_SP[12]  := 22.000; (* H Trip Steering Robot Torque [Nm] *)
    arrAlm_L_SP[12]  := -22.000; (* L Trip Steering Robot Torque [Nm] *)
    arrAlm_LL_SP[12] := -35.000; (* LL Trip Steering Robot Torque [Nm] *)
    arrAlm_Deadband[12] := 1.500; (* Hysteresis deadband Steering Robot Torque [Nm] *)
    arrAlm_Acked[12] := TRUE;
    (* Alarm Tag 13: Dyno IGBT Temp [deg C] *)
    arrAlm_HH_SP[13] := 92.000; (* HH Trip Dyno IGBT Temp [deg C] *)
    arrAlm_H_SP[13]  := 78.000; (* H Trip Dyno IGBT Temp [deg C] *)
    arrAlm_L_SP[13]  := 10.000; (* L Trip Dyno IGBT Temp [deg C] *)
    arrAlm_LL_SP[13] := 0.000; (* LL Trip Dyno IGBT Temp [deg C] *)
    arrAlm_Deadband[13] := 2.500; (* Hysteresis deadband Dyno IGBT Temp [deg C] *)
    arrAlm_Acked[13] := TRUE;
    (* Alarm Tag 14: Dyno DC Bus Voltage [V] *)
    arrAlm_HH_SP[14] := 760.000; (* HH Trip Dyno DC Bus Voltage [V] *)
    arrAlm_H_SP[14]  := 725.000; (* H Trip Dyno DC Bus Voltage [V] *)
    arrAlm_L_SP[14]  := 560.000; (* L Trip Dyno DC Bus Voltage [V] *)
    arrAlm_LL_SP[14] := 510.000; (* LL Trip Dyno DC Bus Voltage [V] *)
    arrAlm_Deadband[14] := 8.000; (* Hysteresis deadband Dyno DC Bus Voltage [V] *)
    arrAlm_Acked[14] := TRUE;
    (* Alarm Tag 15: Hydraulic Lift Press [bar] *)
    arrAlm_HH_SP[15] := 195.000; (* HH Trip Hydraulic Lift Press [bar] *)
    arrAlm_H_SP[15]  := 175.000; (* H Trip Hydraulic Lift Press [bar] *)
    arrAlm_L_SP[15]  := 85.000; (* L Trip Hydraulic Lift Press [bar] *)
    arrAlm_LL_SP[15] := 60.000; (* LL Trip Hydraulic Lift Press [bar] *)
    arrAlm_Deadband[15] := 4.000; (* Hysteresis deadband Hydraulic Lift Press [bar] *)
    arrAlm_Acked[15] := TRUE;
    (* Alarm Tag 16: Wheelbase Servo Err [mm] *)
    arrAlm_HH_SP[16] := 4.000; (* HH Trip Wheelbase Servo Err [mm] *)
    arrAlm_H_SP[16]  := 2.000; (* H Trip Wheelbase Servo Err [mm] *)
    arrAlm_L_SP[16]  := -2.000; (* L Trip Wheelbase Servo Err [mm] *)
    arrAlm_LL_SP[16] := -4.000; (* LL Trip Wheelbase Servo Err [mm] *)
    arrAlm_Deadband[16] := 0.200; (* Hysteresis deadband Wheelbase Servo Err [mm] *)
    arrAlm_Acked[16] := TRUE;

    (* Reset State Vectors, MPC Horizons & 50-Vehicle SPC Ring Buffers *)
    vecX_hat[1] := 0.0; vecX_pred_k1[1] := 0.0; vecY_meas[1] := 0.0; vecY_hat[1] := 0.0; vecX_ref[1] := 0.0;
    vecX_hat[2] := 0.0; vecX_pred_k1[2] := 0.0; vecY_meas[2] := 0.0; vecY_hat[2] := 0.0; vecX_ref[2] := 0.0;
    vecX_hat[3] := 0.0; vecX_pred_k1[3] := 0.0; vecY_meas[3] := 0.0; vecY_hat[3] := 0.0; vecX_ref[3] := 0.0;
    vecX_hat[4] := 0.0; vecX_pred_k1[4] := 0.0; vecY_meas[4] := 0.0; vecY_hat[4] := 0.0; vecX_ref[4] := 0.0;
    vecX_hat[5] := 0.0; vecX_pred_k1[5] := 0.0; vecY_meas[5] := 0.0; vecY_hat[5] := 0.0; vecX_ref[5] := 0.0;
    vecX_hat[6] := 0.0; vecX_pred_k1[6] := 0.0; vecY_meas[6] := 0.0; vecY_hat[6] := 0.0; vecX_ref[6] := 0.0;
    vecX_hat[7] := 0.0; vecX_pred_k1[7] := 0.0; vecY_meas[7] := 0.0; vecY_hat[7] := 0.0; vecX_ref[7] := 0.0;
    vecX_hat[8] := 0.0; vecX_pred_k1[8] := 0.0; vecY_meas[8] := 0.0; vecY_hat[8] := 0.0; vecX_ref[8] := 0.0;
    vecU_applied[1] := 0.0; mpcU_Prev[1] := 0.0;
    vecU_applied[2] := 0.0; mpcU_Prev[2] := 0.0;
    vecU_applied[3] := 0.0; mpcU_Prev[3] := 0.0;
    vecU_applied[4] := 0.0; mpcU_Prev[4] := 0.0;
    arrSPC_FrontToe[1] := 0.0; arrSPC_ThrustAngle[1] := 0.0; arrSPC_DynoSyncErr[1] := 0.0;
    arrSPC_RearToe[1] := 0.0; arrSPC_CrossCamber[1] := 0.0; arrSPC_SteerTrq[1] := 0.0;
    arrSPC_FrontToe[2] := 0.0; arrSPC_ThrustAngle[2] := 0.0; arrSPC_DynoSyncErr[2] := 0.0;
    arrSPC_RearToe[2] := 0.0; arrSPC_CrossCamber[2] := 0.0; arrSPC_SteerTrq[2] := 0.0;
    arrSPC_FrontToe[3] := 0.0; arrSPC_ThrustAngle[3] := 0.0; arrSPC_DynoSyncErr[3] := 0.0;
    arrSPC_RearToe[3] := 0.0; arrSPC_CrossCamber[3] := 0.0; arrSPC_SteerTrq[3] := 0.0;
    arrSPC_FrontToe[4] := 0.0; arrSPC_ThrustAngle[4] := 0.0; arrSPC_DynoSyncErr[4] := 0.0;
    arrSPC_RearToe[4] := 0.0; arrSPC_CrossCamber[4] := 0.0; arrSPC_SteerTrq[4] := 0.0;
    arrSPC_FrontToe[5] := 0.0; arrSPC_ThrustAngle[5] := 0.0; arrSPC_DynoSyncErr[5] := 0.0;
    arrSPC_RearToe[5] := 0.0; arrSPC_CrossCamber[5] := 0.0; arrSPC_SteerTrq[5] := 0.0;
    arrSPC_FrontToe[6] := 0.0; arrSPC_ThrustAngle[6] := 0.0; arrSPC_DynoSyncErr[6] := 0.0;
    arrSPC_RearToe[6] := 0.0; arrSPC_CrossCamber[6] := 0.0; arrSPC_SteerTrq[6] := 0.0;
    arrSPC_FrontToe[7] := 0.0; arrSPC_ThrustAngle[7] := 0.0; arrSPC_DynoSyncErr[7] := 0.0;
    arrSPC_RearToe[7] := 0.0; arrSPC_CrossCamber[7] := 0.0; arrSPC_SteerTrq[7] := 0.0;
    arrSPC_FrontToe[8] := 0.0; arrSPC_ThrustAngle[8] := 0.0; arrSPC_DynoSyncErr[8] := 0.0;
    arrSPC_RearToe[8] := 0.0; arrSPC_CrossCamber[8] := 0.0; arrSPC_SteerTrq[8] := 0.0;
    arrSPC_FrontToe[9] := 0.0; arrSPC_ThrustAngle[9] := 0.0; arrSPC_DynoSyncErr[9] := 0.0;
    arrSPC_RearToe[9] := 0.0; arrSPC_CrossCamber[9] := 0.0; arrSPC_SteerTrq[9] := 0.0;
    arrSPC_FrontToe[10] := 0.0; arrSPC_ThrustAngle[10] := 0.0; arrSPC_DynoSyncErr[10] := 0.0;
    arrSPC_RearToe[10] := 0.0; arrSPC_CrossCamber[10] := 0.0; arrSPC_SteerTrq[10] := 0.0;
    arrSPC_FrontToe[11] := 0.0; arrSPC_ThrustAngle[11] := 0.0; arrSPC_DynoSyncErr[11] := 0.0;
    arrSPC_RearToe[11] := 0.0; arrSPC_CrossCamber[11] := 0.0; arrSPC_SteerTrq[11] := 0.0;
    arrSPC_FrontToe[12] := 0.0; arrSPC_ThrustAngle[12] := 0.0; arrSPC_DynoSyncErr[12] := 0.0;
    arrSPC_RearToe[12] := 0.0; arrSPC_CrossCamber[12] := 0.0; arrSPC_SteerTrq[12] := 0.0;
    arrSPC_FrontToe[13] := 0.0; arrSPC_ThrustAngle[13] := 0.0; arrSPC_DynoSyncErr[13] := 0.0;
    arrSPC_RearToe[13] := 0.0; arrSPC_CrossCamber[13] := 0.0; arrSPC_SteerTrq[13] := 0.0;
    arrSPC_FrontToe[14] := 0.0; arrSPC_ThrustAngle[14] := 0.0; arrSPC_DynoSyncErr[14] := 0.0;
    arrSPC_RearToe[14] := 0.0; arrSPC_CrossCamber[14] := 0.0; arrSPC_SteerTrq[14] := 0.0;
    arrSPC_FrontToe[15] := 0.0; arrSPC_ThrustAngle[15] := 0.0; arrSPC_DynoSyncErr[15] := 0.0;
    arrSPC_RearToe[15] := 0.0; arrSPC_CrossCamber[15] := 0.0; arrSPC_SteerTrq[15] := 0.0;
    arrSPC_FrontToe[16] := 0.0; arrSPC_ThrustAngle[16] := 0.0; arrSPC_DynoSyncErr[16] := 0.0;
    arrSPC_RearToe[16] := 0.0; arrSPC_CrossCamber[16] := 0.0; arrSPC_SteerTrq[16] := 0.0;
    arrSPC_FrontToe[17] := 0.0; arrSPC_ThrustAngle[17] := 0.0; arrSPC_DynoSyncErr[17] := 0.0;
    arrSPC_RearToe[17] := 0.0; arrSPC_CrossCamber[17] := 0.0; arrSPC_SteerTrq[17] := 0.0;
    arrSPC_FrontToe[18] := 0.0; arrSPC_ThrustAngle[18] := 0.0; arrSPC_DynoSyncErr[18] := 0.0;
    arrSPC_RearToe[18] := 0.0; arrSPC_CrossCamber[18] := 0.0; arrSPC_SteerTrq[18] := 0.0;
    arrSPC_FrontToe[19] := 0.0; arrSPC_ThrustAngle[19] := 0.0; arrSPC_DynoSyncErr[19] := 0.0;
    arrSPC_RearToe[19] := 0.0; arrSPC_CrossCamber[19] := 0.0; arrSPC_SteerTrq[19] := 0.0;
    arrSPC_FrontToe[20] := 0.0; arrSPC_ThrustAngle[20] := 0.0; arrSPC_DynoSyncErr[20] := 0.0;
    arrSPC_RearToe[20] := 0.0; arrSPC_CrossCamber[20] := 0.0; arrSPC_SteerTrq[20] := 0.0;
    arrSPC_FrontToe[21] := 0.0; arrSPC_ThrustAngle[21] := 0.0; arrSPC_DynoSyncErr[21] := 0.0;
    arrSPC_RearToe[21] := 0.0; arrSPC_CrossCamber[21] := 0.0; arrSPC_SteerTrq[21] := 0.0;
    arrSPC_FrontToe[22] := 0.0; arrSPC_ThrustAngle[22] := 0.0; arrSPC_DynoSyncErr[22] := 0.0;
    arrSPC_RearToe[22] := 0.0; arrSPC_CrossCamber[22] := 0.0; arrSPC_SteerTrq[22] := 0.0;
    arrSPC_FrontToe[23] := 0.0; arrSPC_ThrustAngle[23] := 0.0; arrSPC_DynoSyncErr[23] := 0.0;
    arrSPC_RearToe[23] := 0.0; arrSPC_CrossCamber[23] := 0.0; arrSPC_SteerTrq[23] := 0.0;
    arrSPC_FrontToe[24] := 0.0; arrSPC_ThrustAngle[24] := 0.0; arrSPC_DynoSyncErr[24] := 0.0;
    arrSPC_RearToe[24] := 0.0; arrSPC_CrossCamber[24] := 0.0; arrSPC_SteerTrq[24] := 0.0;
    arrSPC_FrontToe[25] := 0.0; arrSPC_ThrustAngle[25] := 0.0; arrSPC_DynoSyncErr[25] := 0.0;
    arrSPC_RearToe[25] := 0.0; arrSPC_CrossCamber[25] := 0.0; arrSPC_SteerTrq[25] := 0.0;
    arrSPC_FrontToe[26] := 0.0; arrSPC_ThrustAngle[26] := 0.0; arrSPC_DynoSyncErr[26] := 0.0;
    arrSPC_RearToe[26] := 0.0; arrSPC_CrossCamber[26] := 0.0; arrSPC_SteerTrq[26] := 0.0;
    arrSPC_FrontToe[27] := 0.0; arrSPC_ThrustAngle[27] := 0.0; arrSPC_DynoSyncErr[27] := 0.0;
    arrSPC_RearToe[27] := 0.0; arrSPC_CrossCamber[27] := 0.0; arrSPC_SteerTrq[27] := 0.0;
    arrSPC_FrontToe[28] := 0.0; arrSPC_ThrustAngle[28] := 0.0; arrSPC_DynoSyncErr[28] := 0.0;
    arrSPC_RearToe[28] := 0.0; arrSPC_CrossCamber[28] := 0.0; arrSPC_SteerTrq[28] := 0.0;
    arrSPC_FrontToe[29] := 0.0; arrSPC_ThrustAngle[29] := 0.0; arrSPC_DynoSyncErr[29] := 0.0;
    arrSPC_RearToe[29] := 0.0; arrSPC_CrossCamber[29] := 0.0; arrSPC_SteerTrq[29] := 0.0;
    arrSPC_FrontToe[30] := 0.0; arrSPC_ThrustAngle[30] := 0.0; arrSPC_DynoSyncErr[30] := 0.0;
    arrSPC_RearToe[30] := 0.0; arrSPC_CrossCamber[30] := 0.0; arrSPC_SteerTrq[30] := 0.0;
    arrSPC_FrontToe[31] := 0.0; arrSPC_ThrustAngle[31] := 0.0; arrSPC_DynoSyncErr[31] := 0.0;
    arrSPC_RearToe[31] := 0.0; arrSPC_CrossCamber[31] := 0.0; arrSPC_SteerTrq[31] := 0.0;
    arrSPC_FrontToe[32] := 0.0; arrSPC_ThrustAngle[32] := 0.0; arrSPC_DynoSyncErr[32] := 0.0;
    arrSPC_RearToe[32] := 0.0; arrSPC_CrossCamber[32] := 0.0; arrSPC_SteerTrq[32] := 0.0;
    arrSPC_FrontToe[33] := 0.0; arrSPC_ThrustAngle[33] := 0.0; arrSPC_DynoSyncErr[33] := 0.0;
    arrSPC_RearToe[33] := 0.0; arrSPC_CrossCamber[33] := 0.0; arrSPC_SteerTrq[33] := 0.0;
    arrSPC_FrontToe[34] := 0.0; arrSPC_ThrustAngle[34] := 0.0; arrSPC_DynoSyncErr[34] := 0.0;
    arrSPC_RearToe[34] := 0.0; arrSPC_CrossCamber[34] := 0.0; arrSPC_SteerTrq[34] := 0.0;
    arrSPC_FrontToe[35] := 0.0; arrSPC_ThrustAngle[35] := 0.0; arrSPC_DynoSyncErr[35] := 0.0;
    arrSPC_RearToe[35] := 0.0; arrSPC_CrossCamber[35] := 0.0; arrSPC_SteerTrq[35] := 0.0;
    arrSPC_FrontToe[36] := 0.0; arrSPC_ThrustAngle[36] := 0.0; arrSPC_DynoSyncErr[36] := 0.0;
    arrSPC_RearToe[36] := 0.0; arrSPC_CrossCamber[36] := 0.0; arrSPC_SteerTrq[36] := 0.0;
    arrSPC_FrontToe[37] := 0.0; arrSPC_ThrustAngle[37] := 0.0; arrSPC_DynoSyncErr[37] := 0.0;
    arrSPC_RearToe[37] := 0.0; arrSPC_CrossCamber[37] := 0.0; arrSPC_SteerTrq[37] := 0.0;
    arrSPC_FrontToe[38] := 0.0; arrSPC_ThrustAngle[38] := 0.0; arrSPC_DynoSyncErr[38] := 0.0;
    arrSPC_RearToe[38] := 0.0; arrSPC_CrossCamber[38] := 0.0; arrSPC_SteerTrq[38] := 0.0;
    arrSPC_FrontToe[39] := 0.0; arrSPC_ThrustAngle[39] := 0.0; arrSPC_DynoSyncErr[39] := 0.0;
    arrSPC_RearToe[39] := 0.0; arrSPC_CrossCamber[39] := 0.0; arrSPC_SteerTrq[39] := 0.0;
    arrSPC_FrontToe[40] := 0.0; arrSPC_ThrustAngle[40] := 0.0; arrSPC_DynoSyncErr[40] := 0.0;
    arrSPC_RearToe[40] := 0.0; arrSPC_CrossCamber[40] := 0.0; arrSPC_SteerTrq[40] := 0.0;
    arrSPC_FrontToe[41] := 0.0; arrSPC_ThrustAngle[41] := 0.0; arrSPC_DynoSyncErr[41] := 0.0;
    arrSPC_RearToe[41] := 0.0; arrSPC_CrossCamber[41] := 0.0; arrSPC_SteerTrq[41] := 0.0;
    arrSPC_FrontToe[42] := 0.0; arrSPC_ThrustAngle[42] := 0.0; arrSPC_DynoSyncErr[42] := 0.0;
    arrSPC_RearToe[42] := 0.0; arrSPC_CrossCamber[42] := 0.0; arrSPC_SteerTrq[42] := 0.0;
    arrSPC_FrontToe[43] := 0.0; arrSPC_ThrustAngle[43] := 0.0; arrSPC_DynoSyncErr[43] := 0.0;
    arrSPC_RearToe[43] := 0.0; arrSPC_CrossCamber[43] := 0.0; arrSPC_SteerTrq[43] := 0.0;
    arrSPC_FrontToe[44] := 0.0; arrSPC_ThrustAngle[44] := 0.0; arrSPC_DynoSyncErr[44] := 0.0;
    arrSPC_RearToe[44] := 0.0; arrSPC_CrossCamber[44] := 0.0; arrSPC_SteerTrq[44] := 0.0;
    arrSPC_FrontToe[45] := 0.0; arrSPC_ThrustAngle[45] := 0.0; arrSPC_DynoSyncErr[45] := 0.0;
    arrSPC_RearToe[45] := 0.0; arrSPC_CrossCamber[45] := 0.0; arrSPC_SteerTrq[45] := 0.0;
    arrSPC_FrontToe[46] := 0.0; arrSPC_ThrustAngle[46] := 0.0; arrSPC_DynoSyncErr[46] := 0.0;
    arrSPC_RearToe[46] := 0.0; arrSPC_CrossCamber[46] := 0.0; arrSPC_SteerTrq[46] := 0.0;
    arrSPC_FrontToe[47] := 0.0; arrSPC_ThrustAngle[47] := 0.0; arrSPC_DynoSyncErr[47] := 0.0;
    arrSPC_RearToe[47] := 0.0; arrSPC_CrossCamber[47] := 0.0; arrSPC_SteerTrq[47] := 0.0;
    arrSPC_FrontToe[48] := 0.0; arrSPC_ThrustAngle[48] := 0.0; arrSPC_DynoSyncErr[48] := 0.0;
    arrSPC_RearToe[48] := 0.0; arrSPC_CrossCamber[48] := 0.0; arrSPC_SteerTrq[48] := 0.0;
    arrSPC_FrontToe[49] := 0.0; arrSPC_ThrustAngle[49] := 0.0; arrSPC_DynoSyncErr[49] := 0.0;
    arrSPC_RearToe[49] := 0.0; arrSPC_CrossCamber[49] := 0.0; arrSPC_SteerTrq[49] := 0.0;
    arrSPC_FrontToe[50] := 0.0; arrSPC_ThrustAngle[50] := 0.0; arrSPC_DynoSyncErr[50] := 0.0;
    arrSPC_RearToe[50] := 0.0; arrSPC_CrossCamber[50] := 0.0; arrSPC_SteerTrq[50] := 0.0;
    bInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          AND BUMPLESS DEGRADATION (6 REDUNDANT SENSOR TRIADS)                *)
(* ============================================================================ *)
(* --- TMR TRIAD 1: Left Wheel Centering LVDT Displacement [mm] --- *)
(* Step 1.1.1: Out-of-Range & Hardware Loop Health Screening [mm] *)
IF (NOT bTMR1_ChA_Health) OR (rTMR1_CenterLVDT_L_ChA_mm < -5.00) OR (rTMR1_CenterLVDT_L_ChA_mm > 160.00) THEN
    arrTMR_FaultChA[1] := TRUE;
ELSIF bCmdResetFaults AND bTMR1_ChA_Health AND (rTMR1_CenterLVDT_L_ChA_mm >= -5.00) AND (rTMR1_CenterLVDT_L_ChA_mm <= 160.00) THEN
    arrTMR_FaultChA[1] := FALSE;
END_IF;

IF (NOT bTMR1_ChB_Health) OR (rTMR1_CenterLVDT_L_ChB_mm < -5.00) OR (rTMR1_CenterLVDT_L_ChB_mm > 160.00) THEN
    arrTMR_FaultChB[1] := TRUE;
ELSIF bCmdResetFaults AND bTMR1_ChB_Health AND (rTMR1_CenterLVDT_L_ChB_mm >= -5.00) AND (rTMR1_CenterLVDT_L_ChB_mm <= 160.00) THEN
    arrTMR_FaultChB[1] := FALSE;
END_IF;

IF (NOT bTMR1_ChC_Health) OR (rTMR1_CenterLVDT_L_ChC_mm < -5.00) OR (rTMR1_CenterLVDT_L_ChC_mm > 160.00) THEN
    arrTMR_FaultChC[1] := TRUE;
ELSIF bCmdResetFaults AND bTMR1_ChC_Health AND (rTMR1_CenterLVDT_L_ChC_mm >= -5.00) AND (rTMR1_CenterLVDT_L_ChC_mm <= 160.00) THEN
    arrTMR_FaultChC[1] := FALSE;
END_IF;

(* Step 1.1.2: Pairwise Discrepancy Timing (AB, BC, CA) [ms] *)
IF (NOT arrTMR_FaultChA[1]) AND (NOT arrTMR_FaultChB[1]) THEN
    IF ABS(rTMR1_CenterLVDT_L_ChA_mm - rTMR1_CenterLVDT_L_ChB_mm) > arrTMR_DiscrepLimit[1] THEN
        arrTMR_DiscTimerAB_ms[1] := arrTMR_DiscTimerAB_ms[1] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerAB_ms[1] := MAX(0.0, arrTMR_DiscTimerAB_ms[1] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerAB_ms[1] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChB[1]) AND (NOT arrTMR_FaultChC[1]) THEN
    IF ABS(rTMR1_CenterLVDT_L_ChB_mm - rTMR1_CenterLVDT_L_ChC_mm) > arrTMR_DiscrepLimit[1] THEN
        arrTMR_DiscTimerBC_ms[1] := arrTMR_DiscTimerBC_ms[1] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerBC_ms[1] := MAX(0.0, arrTMR_DiscTimerBC_ms[1] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerBC_ms[1] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChC[1]) AND (NOT arrTMR_FaultChA[1]) THEN
    IF ABS(rTMR1_CenterLVDT_L_ChC_mm - rTMR1_CenterLVDT_L_ChA_mm) > arrTMR_DiscrepLimit[1] THEN
        arrTMR_DiscTimerCA_ms[1] := arrTMR_DiscTimerCA_ms[1] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerCA_ms[1] := MAX(0.0, arrTMR_DiscTimerCA_ms[1] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerCA_ms[1] := 0.0;
END_IF;

(* Step 1.1.3: Majority Isolation of Rogue Channel via Pairwise Consensus *)
IF (arrTMR_DiscTimerAB_ms[1] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[1] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[1] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChA[1] := TRUE; (* ChA isolated by B-C consensus [mm] *)
END_IF;
IF (arrTMR_DiscTimerAB_ms[1] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[1] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[1] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChB[1] := TRUE; (* ChB isolated by C-A consensus [mm] *)
END_IF;
IF (arrTMR_DiscTimerBC_ms[1] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[1] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerAB_ms[1] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChC[1] := TRUE; (* ChC isolated by A-B consensus [mm] *)
END_IF;

(* Step 1.1.4: Dynamic 2oo3 -> 1oo2 -> 1oo1 Voting & Bumpless Slew Protection *)
arrTMR_PrevVoted[1] := arrTMR_VotedVal[1];
IF (NOT arrTMR_FaultChA[1]) AND (NOT arrTMR_FaultChB[1]) AND (NOT arrTMR_FaultChC[1]) THEN
    (* Healthy 2oo3 Median Selection Algorithm [mm] *)
    arrTMR_Mode[1] := 3;
    arrTMR_Degraded[1] := FALSE;
    arrTMR_TotalFault[1] := FALSE;
    IF ((rTMR1_CenterLVDT_L_ChA_mm >= rTMR1_CenterLVDT_L_ChB_mm) AND (rTMR1_CenterLVDT_L_ChA_mm <= rTMR1_CenterLVDT_L_ChC_mm)) OR ((rTMR1_CenterLVDT_L_ChA_mm <= rTMR1_CenterLVDT_L_ChB_mm) AND (rTMR1_CenterLVDT_L_ChA_mm >= rTMR1_CenterLVDT_L_ChC_mm)) THEN
        arrTMR_VotedVal[1] := rTMR1_CenterLVDT_L_ChA_mm;
    ELSIF ((rTMR1_CenterLVDT_L_ChB_mm >= rTMR1_CenterLVDT_L_ChA_mm) AND (rTMR1_CenterLVDT_L_ChB_mm <= rTMR1_CenterLVDT_L_ChC_mm)) OR ((rTMR1_CenterLVDT_L_ChB_mm <= rTMR1_CenterLVDT_L_ChA_mm) AND (rTMR1_CenterLVDT_L_ChB_mm >= rTMR1_CenterLVDT_L_ChC_mm)) THEN
        arrTMR_VotedVal[1] := rTMR1_CenterLVDT_L_ChB_mm;
    ELSE
        arrTMR_VotedVal[1] := rTMR1_CenterLVDT_L_ChC_mm;
    END_IF;
    arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.90;
ELSIF (NOT arrTMR_FaultChA[1]) AND (NOT arrTMR_FaultChB[1]) THEN
    (* Degraded 1oo2 Consensus: ChA + ChB Active [mm] *)
    IF arrTMR_Mode[1] <> 2 THEN
        arrTMR_BumplessOffset[1] := arrTMR_PrevVoted[1] - (0.5 * (rTMR1_CenterLVDT_L_ChA_mm + rTMR1_CenterLVDT_L_ChB_mm));
    END_IF;
    arrTMR_Mode[1] := 2;
    arrTMR_Degraded[1] := TRUE;
    IF (arrTMR_DiscTimerAB_ms[1] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[1] := TRUE; (* Discrepancy in 1oo2 mode -> Fail-Safe *)
    ELSE
        arrTMR_TotalFault[1] := FALSE;
        arrTMR_VotedVal[1] := (0.5 * (rTMR1_CenterLVDT_L_ChA_mm + rTMR1_CenterLVDT_L_ChB_mm)) + arrTMR_BumplessOffset[1];
        arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChB[1]) AND (NOT arrTMR_FaultChC[1]) THEN
    (* Degraded 1oo2 Consensus: ChB + ChC Active [mm] *)
    IF arrTMR_Mode[1] <> 2 THEN
        arrTMR_BumplessOffset[1] := arrTMR_PrevVoted[1] - (0.5 * (rTMR1_CenterLVDT_L_ChB_mm + rTMR1_CenterLVDT_L_ChC_mm));
    END_IF;
    arrTMR_Mode[1] := 2;
    arrTMR_Degraded[1] := TRUE;
    IF (arrTMR_DiscTimerBC_ms[1] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[1] := TRUE;
    ELSE
        arrTMR_TotalFault[1] := FALSE;
        arrTMR_VotedVal[1] := (0.5 * (rTMR1_CenterLVDT_L_ChB_mm + rTMR1_CenterLVDT_L_ChC_mm)) + arrTMR_BumplessOffset[1];
        arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChC[1]) AND (NOT arrTMR_FaultChA[1]) THEN
    (* Degraded 1oo2 Consensus: ChC + ChA Active [mm] *)
    IF arrTMR_Mode[1] <> 2 THEN
        arrTMR_BumplessOffset[1] := arrTMR_PrevVoted[1] - (0.5 * (rTMR1_CenterLVDT_L_ChC_mm + rTMR1_CenterLVDT_L_ChA_mm));
    END_IF;
    arrTMR_Mode[1] := 2;
    arrTMR_Degraded[1] := TRUE;
    IF (arrTMR_DiscTimerCA_ms[1] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[1] := TRUE;
    ELSE
        arrTMR_TotalFault[1] := FALSE;
        arrTMR_VotedVal[1] := (0.5 * (rTMR1_CenterLVDT_L_ChC_mm + rTMR1_CenterLVDT_L_ChA_mm)) + arrTMR_BumplessOffset[1];
        arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChA[1]) THEN
    (* Single-Channel Fallback 1oo1: ChA Only [mm] *)
    IF arrTMR_Mode[1] <> 1 THEN
        arrTMR_BumplessOffset[1] := arrTMR_PrevVoted[1] - rTMR1_CenterLVDT_L_ChA_mm;
    END_IF;
    arrTMR_Mode[1] := 1;
    arrTMR_Degraded[1] := TRUE;
    arrTMR_TotalFault[1] := FALSE;
    arrTMR_VotedVal[1] := rTMR1_CenterLVDT_L_ChA_mm + arrTMR_BumplessOffset[1];
    arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.98;
ELSIF (NOT arrTMR_FaultChB[1]) THEN
    (* Single-Channel Fallback 1oo1: ChB Only [mm] *)
    IF arrTMR_Mode[1] <> 1 THEN
        arrTMR_BumplessOffset[1] := arrTMR_PrevVoted[1] - rTMR1_CenterLVDT_L_ChB_mm;
    END_IF;
    arrTMR_Mode[1] := 1;
    arrTMR_Degraded[1] := TRUE;
    arrTMR_TotalFault[1] := FALSE;
    arrTMR_VotedVal[1] := rTMR1_CenterLVDT_L_ChB_mm + arrTMR_BumplessOffset[1];
    arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.98;
ELSIF (NOT arrTMR_FaultChC[1]) THEN
    (* Single-Channel Fallback 1oo1: ChC Only [mm] *)
    IF arrTMR_Mode[1] <> 1 THEN
        arrTMR_BumplessOffset[1] := arrTMR_PrevVoted[1] - rTMR1_CenterLVDT_L_ChC_mm;
    END_IF;
    arrTMR_Mode[1] := 1;
    arrTMR_Degraded[1] := TRUE;
    arrTMR_TotalFault[1] := FALSE;
    arrTMR_VotedVal[1] := rTMR1_CenterLVDT_L_ChC_mm + arrTMR_BumplessOffset[1];
    arrTMR_BumplessOffset[1] := arrTMR_BumplessOffset[1] * 0.98;
ELSE
    (* Total Triad Loss 0oo3 -> Hold Last Safe Value & Assert Fault *)
    arrTMR_Mode[1] := 0;
    arrTMR_Degraded[1] := TRUE;
    arrTMR_TotalFault[1] := TRUE;
    arrTMR_VotedVal[1] := arrTMR_PrevVoted[1];
END_IF;

(* Step 1.1.5: Rate-Limited Bumpless Transition Guard [mm/scan] *)
IF iScanCounter > 2 THEN
    IF (arrTMR_VotedVal[1] - arrTMR_PrevVoted[1]) > arrTMR_MaxSlewPerScan[1] THEN
        arrTMR_VotedVal[1] := arrTMR_PrevVoted[1] + arrTMR_MaxSlewPerScan[1];
    ELSIF (arrTMR_PrevVoted[1] - arrTMR_VotedVal[1]) > arrTMR_MaxSlewPerScan[1] THEN
        arrTMR_VotedVal[1] := arrTMR_PrevVoted[1] - arrTMR_MaxSlewPerScan[1];
    END_IF;
END_IF;

(* --- TMR TRIAD 2: Right Wheel Centering LVDT Displacement [mm] --- *)
(* Step 1.2.1: Out-of-Range & Hardware Loop Health Screening [mm] *)
IF (NOT bTMR2_ChA_Health) OR (rTMR2_CenterLVDT_R_ChA_mm < -5.00) OR (rTMR2_CenterLVDT_R_ChA_mm > 160.00) THEN
    arrTMR_FaultChA[2] := TRUE;
ELSIF bCmdResetFaults AND bTMR2_ChA_Health AND (rTMR2_CenterLVDT_R_ChA_mm >= -5.00) AND (rTMR2_CenterLVDT_R_ChA_mm <= 160.00) THEN
    arrTMR_FaultChA[2] := FALSE;
END_IF;

IF (NOT bTMR2_ChB_Health) OR (rTMR2_CenterLVDT_R_ChB_mm < -5.00) OR (rTMR2_CenterLVDT_R_ChB_mm > 160.00) THEN
    arrTMR_FaultChB[2] := TRUE;
ELSIF bCmdResetFaults AND bTMR2_ChB_Health AND (rTMR2_CenterLVDT_R_ChB_mm >= -5.00) AND (rTMR2_CenterLVDT_R_ChB_mm <= 160.00) THEN
    arrTMR_FaultChB[2] := FALSE;
END_IF;

IF (NOT bTMR2_ChC_Health) OR (rTMR2_CenterLVDT_R_ChC_mm < -5.00) OR (rTMR2_CenterLVDT_R_ChC_mm > 160.00) THEN
    arrTMR_FaultChC[2] := TRUE;
ELSIF bCmdResetFaults AND bTMR2_ChC_Health AND (rTMR2_CenterLVDT_R_ChC_mm >= -5.00) AND (rTMR2_CenterLVDT_R_ChC_mm <= 160.00) THEN
    arrTMR_FaultChC[2] := FALSE;
END_IF;

(* Step 1.2.2: Pairwise Discrepancy Timing (AB, BC, CA) [ms] *)
IF (NOT arrTMR_FaultChA[2]) AND (NOT arrTMR_FaultChB[2]) THEN
    IF ABS(rTMR2_CenterLVDT_R_ChA_mm - rTMR2_CenterLVDT_R_ChB_mm) > arrTMR_DiscrepLimit[2] THEN
        arrTMR_DiscTimerAB_ms[2] := arrTMR_DiscTimerAB_ms[2] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerAB_ms[2] := MAX(0.0, arrTMR_DiscTimerAB_ms[2] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerAB_ms[2] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChB[2]) AND (NOT arrTMR_FaultChC[2]) THEN
    IF ABS(rTMR2_CenterLVDT_R_ChB_mm - rTMR2_CenterLVDT_R_ChC_mm) > arrTMR_DiscrepLimit[2] THEN
        arrTMR_DiscTimerBC_ms[2] := arrTMR_DiscTimerBC_ms[2] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerBC_ms[2] := MAX(0.0, arrTMR_DiscTimerBC_ms[2] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerBC_ms[2] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChC[2]) AND (NOT arrTMR_FaultChA[2]) THEN
    IF ABS(rTMR2_CenterLVDT_R_ChC_mm - rTMR2_CenterLVDT_R_ChA_mm) > arrTMR_DiscrepLimit[2] THEN
        arrTMR_DiscTimerCA_ms[2] := arrTMR_DiscTimerCA_ms[2] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerCA_ms[2] := MAX(0.0, arrTMR_DiscTimerCA_ms[2] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerCA_ms[2] := 0.0;
END_IF;

(* Step 1.2.3: Majority Isolation of Rogue Channel via Pairwise Consensus *)
IF (arrTMR_DiscTimerAB_ms[2] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[2] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[2] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChA[2] := TRUE; (* ChA isolated by B-C consensus [mm] *)
END_IF;
IF (arrTMR_DiscTimerAB_ms[2] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[2] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[2] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChB[2] := TRUE; (* ChB isolated by C-A consensus [mm] *)
END_IF;
IF (arrTMR_DiscTimerBC_ms[2] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[2] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerAB_ms[2] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChC[2] := TRUE; (* ChC isolated by A-B consensus [mm] *)
END_IF;

(* Step 1.2.4: Dynamic 2oo3 -> 1oo2 -> 1oo1 Voting & Bumpless Slew Protection *)
arrTMR_PrevVoted[2] := arrTMR_VotedVal[2];
IF (NOT arrTMR_FaultChA[2]) AND (NOT arrTMR_FaultChB[2]) AND (NOT arrTMR_FaultChC[2]) THEN
    (* Healthy 2oo3 Median Selection Algorithm [mm] *)
    arrTMR_Mode[2] := 3;
    arrTMR_Degraded[2] := FALSE;
    arrTMR_TotalFault[2] := FALSE;
    IF ((rTMR2_CenterLVDT_R_ChA_mm >= rTMR2_CenterLVDT_R_ChB_mm) AND (rTMR2_CenterLVDT_R_ChA_mm <= rTMR2_CenterLVDT_R_ChC_mm)) OR ((rTMR2_CenterLVDT_R_ChA_mm <= rTMR2_CenterLVDT_R_ChB_mm) AND (rTMR2_CenterLVDT_R_ChA_mm >= rTMR2_CenterLVDT_R_ChC_mm)) THEN
        arrTMR_VotedVal[2] := rTMR2_CenterLVDT_R_ChA_mm;
    ELSIF ((rTMR2_CenterLVDT_R_ChB_mm >= rTMR2_CenterLVDT_R_ChA_mm) AND (rTMR2_CenterLVDT_R_ChB_mm <= rTMR2_CenterLVDT_R_ChC_mm)) OR ((rTMR2_CenterLVDT_R_ChB_mm <= rTMR2_CenterLVDT_R_ChA_mm) AND (rTMR2_CenterLVDT_R_ChB_mm >= rTMR2_CenterLVDT_R_ChC_mm)) THEN
        arrTMR_VotedVal[2] := rTMR2_CenterLVDT_R_ChB_mm;
    ELSE
        arrTMR_VotedVal[2] := rTMR2_CenterLVDT_R_ChC_mm;
    END_IF;
    arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.90;
ELSIF (NOT arrTMR_FaultChA[2]) AND (NOT arrTMR_FaultChB[2]) THEN
    (* Degraded 1oo2 Consensus: ChA + ChB Active [mm] *)
    IF arrTMR_Mode[2] <> 2 THEN
        arrTMR_BumplessOffset[2] := arrTMR_PrevVoted[2] - (0.5 * (rTMR2_CenterLVDT_R_ChA_mm + rTMR2_CenterLVDT_R_ChB_mm));
    END_IF;
    arrTMR_Mode[2] := 2;
    arrTMR_Degraded[2] := TRUE;
    IF (arrTMR_DiscTimerAB_ms[2] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[2] := TRUE; (* Discrepancy in 1oo2 mode -> Fail-Safe *)
    ELSE
        arrTMR_TotalFault[2] := FALSE;
        arrTMR_VotedVal[2] := (0.5 * (rTMR2_CenterLVDT_R_ChA_mm + rTMR2_CenterLVDT_R_ChB_mm)) + arrTMR_BumplessOffset[2];
        arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChB[2]) AND (NOT arrTMR_FaultChC[2]) THEN
    (* Degraded 1oo2 Consensus: ChB + ChC Active [mm] *)
    IF arrTMR_Mode[2] <> 2 THEN
        arrTMR_BumplessOffset[2] := arrTMR_PrevVoted[2] - (0.5 * (rTMR2_CenterLVDT_R_ChB_mm + rTMR2_CenterLVDT_R_ChC_mm));
    END_IF;
    arrTMR_Mode[2] := 2;
    arrTMR_Degraded[2] := TRUE;
    IF (arrTMR_DiscTimerBC_ms[2] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[2] := TRUE;
    ELSE
        arrTMR_TotalFault[2] := FALSE;
        arrTMR_VotedVal[2] := (0.5 * (rTMR2_CenterLVDT_R_ChB_mm + rTMR2_CenterLVDT_R_ChC_mm)) + arrTMR_BumplessOffset[2];
        arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChC[2]) AND (NOT arrTMR_FaultChA[2]) THEN
    (* Degraded 1oo2 Consensus: ChC + ChA Active [mm] *)
    IF arrTMR_Mode[2] <> 2 THEN
        arrTMR_BumplessOffset[2] := arrTMR_PrevVoted[2] - (0.5 * (rTMR2_CenterLVDT_R_ChC_mm + rTMR2_CenterLVDT_R_ChA_mm));
    END_IF;
    arrTMR_Mode[2] := 2;
    arrTMR_Degraded[2] := TRUE;
    IF (arrTMR_DiscTimerCA_ms[2] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[2] := TRUE;
    ELSE
        arrTMR_TotalFault[2] := FALSE;
        arrTMR_VotedVal[2] := (0.5 * (rTMR2_CenterLVDT_R_ChC_mm + rTMR2_CenterLVDT_R_ChA_mm)) + arrTMR_BumplessOffset[2];
        arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChA[2]) THEN
    (* Single-Channel Fallback 1oo1: ChA Only [mm] *)
    IF arrTMR_Mode[2] <> 1 THEN
        arrTMR_BumplessOffset[2] := arrTMR_PrevVoted[2] - rTMR2_CenterLVDT_R_ChA_mm;
    END_IF;
    arrTMR_Mode[2] := 1;
    arrTMR_Degraded[2] := TRUE;
    arrTMR_TotalFault[2] := FALSE;
    arrTMR_VotedVal[2] := rTMR2_CenterLVDT_R_ChA_mm + arrTMR_BumplessOffset[2];
    arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.98;
ELSIF (NOT arrTMR_FaultChB[2]) THEN
    (* Single-Channel Fallback 1oo1: ChB Only [mm] *)
    IF arrTMR_Mode[2] <> 1 THEN
        arrTMR_BumplessOffset[2] := arrTMR_PrevVoted[2] - rTMR2_CenterLVDT_R_ChB_mm;
    END_IF;
    arrTMR_Mode[2] := 1;
    arrTMR_Degraded[2] := TRUE;
    arrTMR_TotalFault[2] := FALSE;
    arrTMR_VotedVal[2] := rTMR2_CenterLVDT_R_ChB_mm + arrTMR_BumplessOffset[2];
    arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.98;
ELSIF (NOT arrTMR_FaultChC[2]) THEN
    (* Single-Channel Fallback 1oo1: ChC Only [mm] *)
    IF arrTMR_Mode[2] <> 1 THEN
        arrTMR_BumplessOffset[2] := arrTMR_PrevVoted[2] - rTMR2_CenterLVDT_R_ChC_mm;
    END_IF;
    arrTMR_Mode[2] := 1;
    arrTMR_Degraded[2] := TRUE;
    arrTMR_TotalFault[2] := FALSE;
    arrTMR_VotedVal[2] := rTMR2_CenterLVDT_R_ChC_mm + arrTMR_BumplessOffset[2];
    arrTMR_BumplessOffset[2] := arrTMR_BumplessOffset[2] * 0.98;
ELSE
    (* Total Triad Loss 0oo3 -> Hold Last Safe Value & Assert Fault *)
    arrTMR_Mode[2] := 0;
    arrTMR_Degraded[2] := TRUE;
    arrTMR_TotalFault[2] := TRUE;
    arrTMR_VotedVal[2] := arrTMR_PrevVoted[2];
END_IF;

(* Step 1.2.5: Rate-Limited Bumpless Transition Guard [mm/scan] *)
IF iScanCounter > 2 THEN
    IF (arrTMR_VotedVal[2] - arrTMR_PrevVoted[2]) > arrTMR_MaxSlewPerScan[2] THEN
        arrTMR_VotedVal[2] := arrTMR_PrevVoted[2] + arrTMR_MaxSlewPerScan[2];
    ELSIF (arrTMR_PrevVoted[2] - arrTMR_VotedVal[2]) > arrTMR_MaxSlewPerScan[2] THEN
        arrTMR_VotedVal[2] := arrTMR_PrevVoted[2] - arrTMR_MaxSlewPerScan[2];
    END_IF;
END_IF;

(* --- TMR TRIAD 3: Pneumatic Clamp Main Header Pressure [bar] --- *)
(* Step 1.3.1: Out-of-Range & Hardware Loop Health Screening [bar] *)
IF (NOT bTMR3_ChA_Health) OR (rTMR3_AirPress_ChA_bar < 0.00) OR (rTMR3_AirPress_ChA_bar > 12.00) THEN
    arrTMR_FaultChA[3] := TRUE;
ELSIF bCmdResetFaults AND bTMR3_ChA_Health AND (rTMR3_AirPress_ChA_bar >= 0.00) AND (rTMR3_AirPress_ChA_bar <= 12.00) THEN
    arrTMR_FaultChA[3] := FALSE;
END_IF;

IF (NOT bTMR3_ChB_Health) OR (rTMR3_AirPress_ChB_bar < 0.00) OR (rTMR3_AirPress_ChB_bar > 12.00) THEN
    arrTMR_FaultChB[3] := TRUE;
ELSIF bCmdResetFaults AND bTMR3_ChB_Health AND (rTMR3_AirPress_ChB_bar >= 0.00) AND (rTMR3_AirPress_ChB_bar <= 12.00) THEN
    arrTMR_FaultChB[3] := FALSE;
END_IF;

IF (NOT bTMR3_ChC_Health) OR (rTMR3_AirPress_ChC_bar < 0.00) OR (rTMR3_AirPress_ChC_bar > 12.00) THEN
    arrTMR_FaultChC[3] := TRUE;
ELSIF bCmdResetFaults AND bTMR3_ChC_Health AND (rTMR3_AirPress_ChC_bar >= 0.00) AND (rTMR3_AirPress_ChC_bar <= 12.00) THEN
    arrTMR_FaultChC[3] := FALSE;
END_IF;

(* Step 1.3.2: Pairwise Discrepancy Timing (AB, BC, CA) [ms] *)
IF (NOT arrTMR_FaultChA[3]) AND (NOT arrTMR_FaultChB[3]) THEN
    IF ABS(rTMR3_AirPress_ChA_bar - rTMR3_AirPress_ChB_bar) > arrTMR_DiscrepLimit[3] THEN
        arrTMR_DiscTimerAB_ms[3] := arrTMR_DiscTimerAB_ms[3] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerAB_ms[3] := MAX(0.0, arrTMR_DiscTimerAB_ms[3] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerAB_ms[3] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChB[3]) AND (NOT arrTMR_FaultChC[3]) THEN
    IF ABS(rTMR3_AirPress_ChB_bar - rTMR3_AirPress_ChC_bar) > arrTMR_DiscrepLimit[3] THEN
        arrTMR_DiscTimerBC_ms[3] := arrTMR_DiscTimerBC_ms[3] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerBC_ms[3] := MAX(0.0, arrTMR_DiscTimerBC_ms[3] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerBC_ms[3] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChC[3]) AND (NOT arrTMR_FaultChA[3]) THEN
    IF ABS(rTMR3_AirPress_ChC_bar - rTMR3_AirPress_ChA_bar) > arrTMR_DiscrepLimit[3] THEN
        arrTMR_DiscTimerCA_ms[3] := arrTMR_DiscTimerCA_ms[3] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerCA_ms[3] := MAX(0.0, arrTMR_DiscTimerCA_ms[3] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerCA_ms[3] := 0.0;
END_IF;

(* Step 1.3.3: Majority Isolation of Rogue Channel via Pairwise Consensus *)
IF (arrTMR_DiscTimerAB_ms[3] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[3] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[3] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChA[3] := TRUE; (* ChA isolated by B-C consensus [bar] *)
END_IF;
IF (arrTMR_DiscTimerAB_ms[3] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[3] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[3] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChB[3] := TRUE; (* ChB isolated by C-A consensus [bar] *)
END_IF;
IF (arrTMR_DiscTimerBC_ms[3] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[3] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerAB_ms[3] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChC[3] := TRUE; (* ChC isolated by A-B consensus [bar] *)
END_IF;

(* Step 1.3.4: Dynamic 2oo3 -> 1oo2 -> 1oo1 Voting & Bumpless Slew Protection *)
arrTMR_PrevVoted[3] := arrTMR_VotedVal[3];
IF (NOT arrTMR_FaultChA[3]) AND (NOT arrTMR_FaultChB[3]) AND (NOT arrTMR_FaultChC[3]) THEN
    (* Healthy 2oo3 Median Selection Algorithm [bar] *)
    arrTMR_Mode[3] := 3;
    arrTMR_Degraded[3] := FALSE;
    arrTMR_TotalFault[3] := FALSE;
    IF ((rTMR3_AirPress_ChA_bar >= rTMR3_AirPress_ChB_bar) AND (rTMR3_AirPress_ChA_bar <= rTMR3_AirPress_ChC_bar)) OR ((rTMR3_AirPress_ChA_bar <= rTMR3_AirPress_ChB_bar) AND (rTMR3_AirPress_ChA_bar >= rTMR3_AirPress_ChC_bar)) THEN
        arrTMR_VotedVal[3] := rTMR3_AirPress_ChA_bar;
    ELSIF ((rTMR3_AirPress_ChB_bar >= rTMR3_AirPress_ChA_bar) AND (rTMR3_AirPress_ChB_bar <= rTMR3_AirPress_ChC_bar)) OR ((rTMR3_AirPress_ChB_bar <= rTMR3_AirPress_ChA_bar) AND (rTMR3_AirPress_ChB_bar >= rTMR3_AirPress_ChC_bar)) THEN
        arrTMR_VotedVal[3] := rTMR3_AirPress_ChB_bar;
    ELSE
        arrTMR_VotedVal[3] := rTMR3_AirPress_ChC_bar;
    END_IF;
    arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.90;
ELSIF (NOT arrTMR_FaultChA[3]) AND (NOT arrTMR_FaultChB[3]) THEN
    (* Degraded 1oo2 Consensus: ChA + ChB Active [bar] *)
    IF arrTMR_Mode[3] <> 2 THEN
        arrTMR_BumplessOffset[3] := arrTMR_PrevVoted[3] - (0.5 * (rTMR3_AirPress_ChA_bar + rTMR3_AirPress_ChB_bar));
    END_IF;
    arrTMR_Mode[3] := 2;
    arrTMR_Degraded[3] := TRUE;
    IF (arrTMR_DiscTimerAB_ms[3] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[3] := TRUE; (* Discrepancy in 1oo2 mode -> Fail-Safe *)
    ELSE
        arrTMR_TotalFault[3] := FALSE;
        arrTMR_VotedVal[3] := (0.5 * (rTMR3_AirPress_ChA_bar + rTMR3_AirPress_ChB_bar)) + arrTMR_BumplessOffset[3];
        arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChB[3]) AND (NOT arrTMR_FaultChC[3]) THEN
    (* Degraded 1oo2 Consensus: ChB + ChC Active [bar] *)
    IF arrTMR_Mode[3] <> 2 THEN
        arrTMR_BumplessOffset[3] := arrTMR_PrevVoted[3] - (0.5 * (rTMR3_AirPress_ChB_bar + rTMR3_AirPress_ChC_bar));
    END_IF;
    arrTMR_Mode[3] := 2;
    arrTMR_Degraded[3] := TRUE;
    IF (arrTMR_DiscTimerBC_ms[3] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[3] := TRUE;
    ELSE
        arrTMR_TotalFault[3] := FALSE;
        arrTMR_VotedVal[3] := (0.5 * (rTMR3_AirPress_ChB_bar + rTMR3_AirPress_ChC_bar)) + arrTMR_BumplessOffset[3];
        arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChC[3]) AND (NOT arrTMR_FaultChA[3]) THEN
    (* Degraded 1oo2 Consensus: ChC + ChA Active [bar] *)
    IF arrTMR_Mode[3] <> 2 THEN
        arrTMR_BumplessOffset[3] := arrTMR_PrevVoted[3] - (0.5 * (rTMR3_AirPress_ChC_bar + rTMR3_AirPress_ChA_bar));
    END_IF;
    arrTMR_Mode[3] := 2;
    arrTMR_Degraded[3] := TRUE;
    IF (arrTMR_DiscTimerCA_ms[3] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[3] := TRUE;
    ELSE
        arrTMR_TotalFault[3] := FALSE;
        arrTMR_VotedVal[3] := (0.5 * (rTMR3_AirPress_ChC_bar + rTMR3_AirPress_ChA_bar)) + arrTMR_BumplessOffset[3];
        arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChA[3]) THEN
    (* Single-Channel Fallback 1oo1: ChA Only [bar] *)
    IF arrTMR_Mode[3] <> 1 THEN
        arrTMR_BumplessOffset[3] := arrTMR_PrevVoted[3] - rTMR3_AirPress_ChA_bar;
    END_IF;
    arrTMR_Mode[3] := 1;
    arrTMR_Degraded[3] := TRUE;
    arrTMR_TotalFault[3] := FALSE;
    arrTMR_VotedVal[3] := rTMR3_AirPress_ChA_bar + arrTMR_BumplessOffset[3];
    arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.98;
ELSIF (NOT arrTMR_FaultChB[3]) THEN
    (* Single-Channel Fallback 1oo1: ChB Only [bar] *)
    IF arrTMR_Mode[3] <> 1 THEN
        arrTMR_BumplessOffset[3] := arrTMR_PrevVoted[3] - rTMR3_AirPress_ChB_bar;
    END_IF;
    arrTMR_Mode[3] := 1;
    arrTMR_Degraded[3] := TRUE;
    arrTMR_TotalFault[3] := FALSE;
    arrTMR_VotedVal[3] := rTMR3_AirPress_ChB_bar + arrTMR_BumplessOffset[3];
    arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.98;
ELSIF (NOT arrTMR_FaultChC[3]) THEN
    (* Single-Channel Fallback 1oo1: ChC Only [bar] *)
    IF arrTMR_Mode[3] <> 1 THEN
        arrTMR_BumplessOffset[3] := arrTMR_PrevVoted[3] - rTMR3_AirPress_ChC_bar;
    END_IF;
    arrTMR_Mode[3] := 1;
    arrTMR_Degraded[3] := TRUE;
    arrTMR_TotalFault[3] := FALSE;
    arrTMR_VotedVal[3] := rTMR3_AirPress_ChC_bar + arrTMR_BumplessOffset[3];
    arrTMR_BumplessOffset[3] := arrTMR_BumplessOffset[3] * 0.98;
ELSE
    (* Total Triad Loss 0oo3 -> Hold Last Safe Value & Assert Fault *)
    arrTMR_Mode[3] := 0;
    arrTMR_Degraded[3] := TRUE;
    arrTMR_TotalFault[3] := TRUE;
    arrTMR_VotedVal[3] := arrTMR_PrevVoted[3];
END_IF;

(* Step 1.3.5: Rate-Limited Bumpless Transition Guard [bar/scan] *)
IF iScanCounter > 2 THEN
    IF (arrTMR_VotedVal[3] - arrTMR_PrevVoted[3]) > arrTMR_MaxSlewPerScan[3] THEN
        arrTMR_VotedVal[3] := arrTMR_PrevVoted[3] + arrTMR_MaxSlewPerScan[3];
    ELSIF (arrTMR_PrevVoted[3] - arrTMR_VotedVal[3]) > arrTMR_MaxSlewPerScan[3] THEN
        arrTMR_VotedVal[3] := arrTMR_PrevVoted[3] - arrTMR_MaxSlewPerScan[3];
    END_IF;
END_IF;

(* --- TMR TRIAD 4: Front-Axle Master Roller Dyno Tachometer [km/h] --- *)
(* Step 1.4.1: Out-of-Range & Hardware Loop Health Screening [km/h] *)
IF (NOT bTMR4_ChA_Health) OR (rTMR4_FrontTach_ChA_kmh < -10.00) OR (rTMR4_FrontTach_ChA_kmh > 150.00) THEN
    arrTMR_FaultChA[4] := TRUE;
ELSIF bCmdResetFaults AND bTMR4_ChA_Health AND (rTMR4_FrontTach_ChA_kmh >= -10.00) AND (rTMR4_FrontTach_ChA_kmh <= 150.00) THEN
    arrTMR_FaultChA[4] := FALSE;
END_IF;

IF (NOT bTMR4_ChB_Health) OR (rTMR4_FrontTach_ChB_kmh < -10.00) OR (rTMR4_FrontTach_ChB_kmh > 150.00) THEN
    arrTMR_FaultChB[4] := TRUE;
ELSIF bCmdResetFaults AND bTMR4_ChB_Health AND (rTMR4_FrontTach_ChB_kmh >= -10.00) AND (rTMR4_FrontTach_ChB_kmh <= 150.00) THEN
    arrTMR_FaultChB[4] := FALSE;
END_IF;

IF (NOT bTMR4_ChC_Health) OR (rTMR4_FrontTach_ChC_kmh < -10.00) OR (rTMR4_FrontTach_ChC_kmh > 150.00) THEN
    arrTMR_FaultChC[4] := TRUE;
ELSIF bCmdResetFaults AND bTMR4_ChC_Health AND (rTMR4_FrontTach_ChC_kmh >= -10.00) AND (rTMR4_FrontTach_ChC_kmh <= 150.00) THEN
    arrTMR_FaultChC[4] := FALSE;
END_IF;

(* Step 1.4.2: Pairwise Discrepancy Timing (AB, BC, CA) [ms] *)
IF (NOT arrTMR_FaultChA[4]) AND (NOT arrTMR_FaultChB[4]) THEN
    IF ABS(rTMR4_FrontTach_ChA_kmh - rTMR4_FrontTach_ChB_kmh) > arrTMR_DiscrepLimit[4] THEN
        arrTMR_DiscTimerAB_ms[4] := arrTMR_DiscTimerAB_ms[4] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerAB_ms[4] := MAX(0.0, arrTMR_DiscTimerAB_ms[4] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerAB_ms[4] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChB[4]) AND (NOT arrTMR_FaultChC[4]) THEN
    IF ABS(rTMR4_FrontTach_ChB_kmh - rTMR4_FrontTach_ChC_kmh) > arrTMR_DiscrepLimit[4] THEN
        arrTMR_DiscTimerBC_ms[4] := arrTMR_DiscTimerBC_ms[4] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerBC_ms[4] := MAX(0.0, arrTMR_DiscTimerBC_ms[4] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerBC_ms[4] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChC[4]) AND (NOT arrTMR_FaultChA[4]) THEN
    IF ABS(rTMR4_FrontTach_ChC_kmh - rTMR4_FrontTach_ChA_kmh) > arrTMR_DiscrepLimit[4] THEN
        arrTMR_DiscTimerCA_ms[4] := arrTMR_DiscTimerCA_ms[4] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerCA_ms[4] := MAX(0.0, arrTMR_DiscTimerCA_ms[4] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerCA_ms[4] := 0.0;
END_IF;

(* Step 1.4.3: Majority Isolation of Rogue Channel via Pairwise Consensus *)
IF (arrTMR_DiscTimerAB_ms[4] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[4] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[4] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChA[4] := TRUE; (* ChA isolated by B-C consensus [km/h] *)
END_IF;
IF (arrTMR_DiscTimerAB_ms[4] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[4] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[4] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChB[4] := TRUE; (* ChB isolated by C-A consensus [km/h] *)
END_IF;
IF (arrTMR_DiscTimerBC_ms[4] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[4] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerAB_ms[4] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChC[4] := TRUE; (* ChC isolated by A-B consensus [km/h] *)
END_IF;

(* Step 1.4.4: Dynamic 2oo3 -> 1oo2 -> 1oo1 Voting & Bumpless Slew Protection *)
arrTMR_PrevVoted[4] := arrTMR_VotedVal[4];
IF (NOT arrTMR_FaultChA[4]) AND (NOT arrTMR_FaultChB[4]) AND (NOT arrTMR_FaultChC[4]) THEN
    (* Healthy 2oo3 Median Selection Algorithm [km/h] *)
    arrTMR_Mode[4] := 3;
    arrTMR_Degraded[4] := FALSE;
    arrTMR_TotalFault[4] := FALSE;
    IF ((rTMR4_FrontTach_ChA_kmh >= rTMR4_FrontTach_ChB_kmh) AND (rTMR4_FrontTach_ChA_kmh <= rTMR4_FrontTach_ChC_kmh)) OR ((rTMR4_FrontTach_ChA_kmh <= rTMR4_FrontTach_ChB_kmh) AND (rTMR4_FrontTach_ChA_kmh >= rTMR4_FrontTach_ChC_kmh)) THEN
        arrTMR_VotedVal[4] := rTMR4_FrontTach_ChA_kmh;
    ELSIF ((rTMR4_FrontTach_ChB_kmh >= rTMR4_FrontTach_ChA_kmh) AND (rTMR4_FrontTach_ChB_kmh <= rTMR4_FrontTach_ChC_kmh)) OR ((rTMR4_FrontTach_ChB_kmh <= rTMR4_FrontTach_ChA_kmh) AND (rTMR4_FrontTach_ChB_kmh >= rTMR4_FrontTach_ChC_kmh)) THEN
        arrTMR_VotedVal[4] := rTMR4_FrontTach_ChB_kmh;
    ELSE
        arrTMR_VotedVal[4] := rTMR4_FrontTach_ChC_kmh;
    END_IF;
    arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.90;
ELSIF (NOT arrTMR_FaultChA[4]) AND (NOT arrTMR_FaultChB[4]) THEN
    (* Degraded 1oo2 Consensus: ChA + ChB Active [km/h] *)
    IF arrTMR_Mode[4] <> 2 THEN
        arrTMR_BumplessOffset[4] := arrTMR_PrevVoted[4] - (0.5 * (rTMR4_FrontTach_ChA_kmh + rTMR4_FrontTach_ChB_kmh));
    END_IF;
    arrTMR_Mode[4] := 2;
    arrTMR_Degraded[4] := TRUE;
    IF (arrTMR_DiscTimerAB_ms[4] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[4] := TRUE; (* Discrepancy in 1oo2 mode -> Fail-Safe *)
    ELSE
        arrTMR_TotalFault[4] := FALSE;
        arrTMR_VotedVal[4] := (0.5 * (rTMR4_FrontTach_ChA_kmh + rTMR4_FrontTach_ChB_kmh)) + arrTMR_BumplessOffset[4];
        arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChB[4]) AND (NOT arrTMR_FaultChC[4]) THEN
    (* Degraded 1oo2 Consensus: ChB + ChC Active [km/h] *)
    IF arrTMR_Mode[4] <> 2 THEN
        arrTMR_BumplessOffset[4] := arrTMR_PrevVoted[4] - (0.5 * (rTMR4_FrontTach_ChB_kmh + rTMR4_FrontTach_ChC_kmh));
    END_IF;
    arrTMR_Mode[4] := 2;
    arrTMR_Degraded[4] := TRUE;
    IF (arrTMR_DiscTimerBC_ms[4] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[4] := TRUE;
    ELSE
        arrTMR_TotalFault[4] := FALSE;
        arrTMR_VotedVal[4] := (0.5 * (rTMR4_FrontTach_ChB_kmh + rTMR4_FrontTach_ChC_kmh)) + arrTMR_BumplessOffset[4];
        arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChC[4]) AND (NOT arrTMR_FaultChA[4]) THEN
    (* Degraded 1oo2 Consensus: ChC + ChA Active [km/h] *)
    IF arrTMR_Mode[4] <> 2 THEN
        arrTMR_BumplessOffset[4] := arrTMR_PrevVoted[4] - (0.5 * (rTMR4_FrontTach_ChC_kmh + rTMR4_FrontTach_ChA_kmh));
    END_IF;
    arrTMR_Mode[4] := 2;
    arrTMR_Degraded[4] := TRUE;
    IF (arrTMR_DiscTimerCA_ms[4] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[4] := TRUE;
    ELSE
        arrTMR_TotalFault[4] := FALSE;
        arrTMR_VotedVal[4] := (0.5 * (rTMR4_FrontTach_ChC_kmh + rTMR4_FrontTach_ChA_kmh)) + arrTMR_BumplessOffset[4];
        arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChA[4]) THEN
    (* Single-Channel Fallback 1oo1: ChA Only [km/h] *)
    IF arrTMR_Mode[4] <> 1 THEN
        arrTMR_BumplessOffset[4] := arrTMR_PrevVoted[4] - rTMR4_FrontTach_ChA_kmh;
    END_IF;
    arrTMR_Mode[4] := 1;
    arrTMR_Degraded[4] := TRUE;
    arrTMR_TotalFault[4] := FALSE;
    arrTMR_VotedVal[4] := rTMR4_FrontTach_ChA_kmh + arrTMR_BumplessOffset[4];
    arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.98;
ELSIF (NOT arrTMR_FaultChB[4]) THEN
    (* Single-Channel Fallback 1oo1: ChB Only [km/h] *)
    IF arrTMR_Mode[4] <> 1 THEN
        arrTMR_BumplessOffset[4] := arrTMR_PrevVoted[4] - rTMR4_FrontTach_ChB_kmh;
    END_IF;
    arrTMR_Mode[4] := 1;
    arrTMR_Degraded[4] := TRUE;
    arrTMR_TotalFault[4] := FALSE;
    arrTMR_VotedVal[4] := rTMR4_FrontTach_ChB_kmh + arrTMR_BumplessOffset[4];
    arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.98;
ELSIF (NOT arrTMR_FaultChC[4]) THEN
    (* Single-Channel Fallback 1oo1: ChC Only [km/h] *)
    IF arrTMR_Mode[4] <> 1 THEN
        arrTMR_BumplessOffset[4] := arrTMR_PrevVoted[4] - rTMR4_FrontTach_ChC_kmh;
    END_IF;
    arrTMR_Mode[4] := 1;
    arrTMR_Degraded[4] := TRUE;
    arrTMR_TotalFault[4] := FALSE;
    arrTMR_VotedVal[4] := rTMR4_FrontTach_ChC_kmh + arrTMR_BumplessOffset[4];
    arrTMR_BumplessOffset[4] := arrTMR_BumplessOffset[4] * 0.98;
ELSE
    (* Total Triad Loss 0oo3 -> Hold Last Safe Value & Assert Fault *)
    arrTMR_Mode[4] := 0;
    arrTMR_Degraded[4] := TRUE;
    arrTMR_TotalFault[4] := TRUE;
    arrTMR_VotedVal[4] := arrTMR_PrevVoted[4];
END_IF;

(* Step 1.4.5: Rate-Limited Bumpless Transition Guard [km/h/scan] *)
IF iScanCounter > 2 THEN
    IF (arrTMR_VotedVal[4] - arrTMR_PrevVoted[4]) > arrTMR_MaxSlewPerScan[4] THEN
        arrTMR_VotedVal[4] := arrTMR_PrevVoted[4] + arrTMR_MaxSlewPerScan[4];
    ELSIF (arrTMR_PrevVoted[4] - arrTMR_VotedVal[4]) > arrTMR_MaxSlewPerScan[4] THEN
        arrTMR_VotedVal[4] := arrTMR_PrevVoted[4] - arrTMR_MaxSlewPerScan[4];
    END_IF;
END_IF;

(* --- TMR TRIAD 5: Rear-Axle Master Roller Dyno Tachometer [km/h] --- *)
(* Step 1.5.1: Out-of-Range & Hardware Loop Health Screening [km/h] *)
IF (NOT bTMR5_ChA_Health) OR (rTMR5_RearTach_ChA_kmh < -10.00) OR (rTMR5_RearTach_ChA_kmh > 150.00) THEN
    arrTMR_FaultChA[5] := TRUE;
ELSIF bCmdResetFaults AND bTMR5_ChA_Health AND (rTMR5_RearTach_ChA_kmh >= -10.00) AND (rTMR5_RearTach_ChA_kmh <= 150.00) THEN
    arrTMR_FaultChA[5] := FALSE;
END_IF;

IF (NOT bTMR5_ChB_Health) OR (rTMR5_RearTach_ChB_kmh < -10.00) OR (rTMR5_RearTach_ChB_kmh > 150.00) THEN
    arrTMR_FaultChB[5] := TRUE;
ELSIF bCmdResetFaults AND bTMR5_ChB_Health AND (rTMR5_RearTach_ChB_kmh >= -10.00) AND (rTMR5_RearTach_ChB_kmh <= 150.00) THEN
    arrTMR_FaultChB[5] := FALSE;
END_IF;

IF (NOT bTMR5_ChC_Health) OR (rTMR5_RearTach_ChC_kmh < -10.00) OR (rTMR5_RearTach_ChC_kmh > 150.00) THEN
    arrTMR_FaultChC[5] := TRUE;
ELSIF bCmdResetFaults AND bTMR5_ChC_Health AND (rTMR5_RearTach_ChC_kmh >= -10.00) AND (rTMR5_RearTach_ChC_kmh <= 150.00) THEN
    arrTMR_FaultChC[5] := FALSE;
END_IF;

(* Step 1.5.2: Pairwise Discrepancy Timing (AB, BC, CA) [ms] *)
IF (NOT arrTMR_FaultChA[5]) AND (NOT arrTMR_FaultChB[5]) THEN
    IF ABS(rTMR5_RearTach_ChA_kmh - rTMR5_RearTach_ChB_kmh) > arrTMR_DiscrepLimit[5] THEN
        arrTMR_DiscTimerAB_ms[5] := arrTMR_DiscTimerAB_ms[5] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerAB_ms[5] := MAX(0.0, arrTMR_DiscTimerAB_ms[5] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerAB_ms[5] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChB[5]) AND (NOT arrTMR_FaultChC[5]) THEN
    IF ABS(rTMR5_RearTach_ChB_kmh - rTMR5_RearTach_ChC_kmh) > arrTMR_DiscrepLimit[5] THEN
        arrTMR_DiscTimerBC_ms[5] := arrTMR_DiscTimerBC_ms[5] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerBC_ms[5] := MAX(0.0, arrTMR_DiscTimerBC_ms[5] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerBC_ms[5] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChC[5]) AND (NOT arrTMR_FaultChA[5]) THEN
    IF ABS(rTMR5_RearTach_ChC_kmh - rTMR5_RearTach_ChA_kmh) > arrTMR_DiscrepLimit[5] THEN
        arrTMR_DiscTimerCA_ms[5] := arrTMR_DiscTimerCA_ms[5] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerCA_ms[5] := MAX(0.0, arrTMR_DiscTimerCA_ms[5] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerCA_ms[5] := 0.0;
END_IF;

(* Step 1.5.3: Majority Isolation of Rogue Channel via Pairwise Consensus *)
IF (arrTMR_DiscTimerAB_ms[5] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[5] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[5] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChA[5] := TRUE; (* ChA isolated by B-C consensus [km/h] *)
END_IF;
IF (arrTMR_DiscTimerAB_ms[5] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[5] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[5] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChB[5] := TRUE; (* ChB isolated by C-A consensus [km/h] *)
END_IF;
IF (arrTMR_DiscTimerBC_ms[5] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[5] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerAB_ms[5] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChC[5] := TRUE; (* ChC isolated by A-B consensus [km/h] *)
END_IF;

(* Step 1.5.4: Dynamic 2oo3 -> 1oo2 -> 1oo1 Voting & Bumpless Slew Protection *)
arrTMR_PrevVoted[5] := arrTMR_VotedVal[5];
IF (NOT arrTMR_FaultChA[5]) AND (NOT arrTMR_FaultChB[5]) AND (NOT arrTMR_FaultChC[5]) THEN
    (* Healthy 2oo3 Median Selection Algorithm [km/h] *)
    arrTMR_Mode[5] := 3;
    arrTMR_Degraded[5] := FALSE;
    arrTMR_TotalFault[5] := FALSE;
    IF ((rTMR5_RearTach_ChA_kmh >= rTMR5_RearTach_ChB_kmh) AND (rTMR5_RearTach_ChA_kmh <= rTMR5_RearTach_ChC_kmh)) OR ((rTMR5_RearTach_ChA_kmh <= rTMR5_RearTach_ChB_kmh) AND (rTMR5_RearTach_ChA_kmh >= rTMR5_RearTach_ChC_kmh)) THEN
        arrTMR_VotedVal[5] := rTMR5_RearTach_ChA_kmh;
    ELSIF ((rTMR5_RearTach_ChB_kmh >= rTMR5_RearTach_ChA_kmh) AND (rTMR5_RearTach_ChB_kmh <= rTMR5_RearTach_ChC_kmh)) OR ((rTMR5_RearTach_ChB_kmh <= rTMR5_RearTach_ChA_kmh) AND (rTMR5_RearTach_ChB_kmh >= rTMR5_RearTach_ChC_kmh)) THEN
        arrTMR_VotedVal[5] := rTMR5_RearTach_ChB_kmh;
    ELSE
        arrTMR_VotedVal[5] := rTMR5_RearTach_ChC_kmh;
    END_IF;
    arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.90;
ELSIF (NOT arrTMR_FaultChA[5]) AND (NOT arrTMR_FaultChB[5]) THEN
    (* Degraded 1oo2 Consensus: ChA + ChB Active [km/h] *)
    IF arrTMR_Mode[5] <> 2 THEN
        arrTMR_BumplessOffset[5] := arrTMR_PrevVoted[5] - (0.5 * (rTMR5_RearTach_ChA_kmh + rTMR5_RearTach_ChB_kmh));
    END_IF;
    arrTMR_Mode[5] := 2;
    arrTMR_Degraded[5] := TRUE;
    IF (arrTMR_DiscTimerAB_ms[5] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[5] := TRUE; (* Discrepancy in 1oo2 mode -> Fail-Safe *)
    ELSE
        arrTMR_TotalFault[5] := FALSE;
        arrTMR_VotedVal[5] := (0.5 * (rTMR5_RearTach_ChA_kmh + rTMR5_RearTach_ChB_kmh)) + arrTMR_BumplessOffset[5];
        arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChB[5]) AND (NOT arrTMR_FaultChC[5]) THEN
    (* Degraded 1oo2 Consensus: ChB + ChC Active [km/h] *)
    IF arrTMR_Mode[5] <> 2 THEN
        arrTMR_BumplessOffset[5] := arrTMR_PrevVoted[5] - (0.5 * (rTMR5_RearTach_ChB_kmh + rTMR5_RearTach_ChC_kmh));
    END_IF;
    arrTMR_Mode[5] := 2;
    arrTMR_Degraded[5] := TRUE;
    IF (arrTMR_DiscTimerBC_ms[5] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[5] := TRUE;
    ELSE
        arrTMR_TotalFault[5] := FALSE;
        arrTMR_VotedVal[5] := (0.5 * (rTMR5_RearTach_ChB_kmh + rTMR5_RearTach_ChC_kmh)) + arrTMR_BumplessOffset[5];
        arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChC[5]) AND (NOT arrTMR_FaultChA[5]) THEN
    (* Degraded 1oo2 Consensus: ChC + ChA Active [km/h] *)
    IF arrTMR_Mode[5] <> 2 THEN
        arrTMR_BumplessOffset[5] := arrTMR_PrevVoted[5] - (0.5 * (rTMR5_RearTach_ChC_kmh + rTMR5_RearTach_ChA_kmh));
    END_IF;
    arrTMR_Mode[5] := 2;
    arrTMR_Degraded[5] := TRUE;
    IF (arrTMR_DiscTimerCA_ms[5] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[5] := TRUE;
    ELSE
        arrTMR_TotalFault[5] := FALSE;
        arrTMR_VotedVal[5] := (0.5 * (rTMR5_RearTach_ChC_kmh + rTMR5_RearTach_ChA_kmh)) + arrTMR_BumplessOffset[5];
        arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChA[5]) THEN
    (* Single-Channel Fallback 1oo1: ChA Only [km/h] *)
    IF arrTMR_Mode[5] <> 1 THEN
        arrTMR_BumplessOffset[5] := arrTMR_PrevVoted[5] - rTMR5_RearTach_ChA_kmh;
    END_IF;
    arrTMR_Mode[5] := 1;
    arrTMR_Degraded[5] := TRUE;
    arrTMR_TotalFault[5] := FALSE;
    arrTMR_VotedVal[5] := rTMR5_RearTach_ChA_kmh + arrTMR_BumplessOffset[5];
    arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.98;
ELSIF (NOT arrTMR_FaultChB[5]) THEN
    (* Single-Channel Fallback 1oo1: ChB Only [km/h] *)
    IF arrTMR_Mode[5] <> 1 THEN
        arrTMR_BumplessOffset[5] := arrTMR_PrevVoted[5] - rTMR5_RearTach_ChB_kmh;
    END_IF;
    arrTMR_Mode[5] := 1;
    arrTMR_Degraded[5] := TRUE;
    arrTMR_TotalFault[5] := FALSE;
    arrTMR_VotedVal[5] := rTMR5_RearTach_ChB_kmh + arrTMR_BumplessOffset[5];
    arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.98;
ELSIF (NOT arrTMR_FaultChC[5]) THEN
    (* Single-Channel Fallback 1oo1: ChC Only [km/h] *)
    IF arrTMR_Mode[5] <> 1 THEN
        arrTMR_BumplessOffset[5] := arrTMR_PrevVoted[5] - rTMR5_RearTach_ChC_kmh;
    END_IF;
    arrTMR_Mode[5] := 1;
    arrTMR_Degraded[5] := TRUE;
    arrTMR_TotalFault[5] := FALSE;
    arrTMR_VotedVal[5] := rTMR5_RearTach_ChC_kmh + arrTMR_BumplessOffset[5];
    arrTMR_BumplessOffset[5] := arrTMR_BumplessOffset[5] * 0.98;
ELSE
    (* Total Triad Loss 0oo3 -> Hold Last Safe Value & Assert Fault *)
    arrTMR_Mode[5] := 0;
    arrTMR_Degraded[5] := TRUE;
    arrTMR_TotalFault[5] := TRUE;
    arrTMR_VotedVal[5] := arrTMR_PrevVoted[5];
END_IF;

(* Step 1.5.5: Rate-Limited Bumpless Transition Guard [km/h/scan] *)
IF iScanCounter > 2 THEN
    IF (arrTMR_VotedVal[5] - arrTMR_PrevVoted[5]) > arrTMR_MaxSlewPerScan[5] THEN
        arrTMR_VotedVal[5] := arrTMR_PrevVoted[5] + arrTMR_MaxSlewPerScan[5];
    ELSIF (arrTMR_PrevVoted[5] - arrTMR_VotedVal[5]) > arrTMR_MaxSlewPerScan[5] THEN
        arrTMR_VotedVal[5] := arrTMR_PrevVoted[5] - arrTMR_MaxSlewPerScan[5];
    END_IF;
END_IF;

(* --- TMR TRIAD 6: Robotic Steering Wheel Reaction Torque [Nm] --- *)
(* Step 1.6.1: Out-of-Range & Hardware Loop Health Screening [Nm] *)
IF (NOT bTMR6_ChA_Health) OR (rTMR6_SteerTrq_ChA_Nm < -60.00) OR (rTMR6_SteerTrq_ChA_Nm > 60.00) THEN
    arrTMR_FaultChA[6] := TRUE;
ELSIF bCmdResetFaults AND bTMR6_ChA_Health AND (rTMR6_SteerTrq_ChA_Nm >= -60.00) AND (rTMR6_SteerTrq_ChA_Nm <= 60.00) THEN
    arrTMR_FaultChA[6] := FALSE;
END_IF;

IF (NOT bTMR6_ChB_Health) OR (rTMR6_SteerTrq_ChB_Nm < -60.00) OR (rTMR6_SteerTrq_ChB_Nm > 60.00) THEN
    arrTMR_FaultChB[6] := TRUE;
ELSIF bCmdResetFaults AND bTMR6_ChB_Health AND (rTMR6_SteerTrq_ChB_Nm >= -60.00) AND (rTMR6_SteerTrq_ChB_Nm <= 60.00) THEN
    arrTMR_FaultChB[6] := FALSE;
END_IF;

IF (NOT bTMR6_ChC_Health) OR (rTMR6_SteerTrq_ChC_Nm < -60.00) OR (rTMR6_SteerTrq_ChC_Nm > 60.00) THEN
    arrTMR_FaultChC[6] := TRUE;
ELSIF bCmdResetFaults AND bTMR6_ChC_Health AND (rTMR6_SteerTrq_ChC_Nm >= -60.00) AND (rTMR6_SteerTrq_ChC_Nm <= 60.00) THEN
    arrTMR_FaultChC[6] := FALSE;
END_IF;

(* Step 1.6.2: Pairwise Discrepancy Timing (AB, BC, CA) [ms] *)
IF (NOT arrTMR_FaultChA[6]) AND (NOT arrTMR_FaultChB[6]) THEN
    IF ABS(rTMR6_SteerTrq_ChA_Nm - rTMR6_SteerTrq_ChB_Nm) > arrTMR_DiscrepLimit[6] THEN
        arrTMR_DiscTimerAB_ms[6] := arrTMR_DiscTimerAB_ms[6] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerAB_ms[6] := MAX(0.0, arrTMR_DiscTimerAB_ms[6] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerAB_ms[6] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChB[6]) AND (NOT arrTMR_FaultChC[6]) THEN
    IF ABS(rTMR6_SteerTrq_ChB_Nm - rTMR6_SteerTrq_ChC_Nm) > arrTMR_DiscrepLimit[6] THEN
        arrTMR_DiscTimerBC_ms[6] := arrTMR_DiscTimerBC_ms[6] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerBC_ms[6] := MAX(0.0, arrTMR_DiscTimerBC_ms[6] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerBC_ms[6] := 0.0;
END_IF;

IF (NOT arrTMR_FaultChC[6]) AND (NOT arrTMR_FaultChA[6]) THEN
    IF ABS(rTMR6_SteerTrq_ChC_Nm - rTMR6_SteerTrq_ChA_Nm) > arrTMR_DiscrepLimit[6] THEN
        arrTMR_DiscTimerCA_ms[6] := arrTMR_DiscTimerCA_ms[6] + rScanCycleTime_ms;
    ELSE
        arrTMR_DiscTimerCA_ms[6] := MAX(0.0, arrTMR_DiscTimerCA_ms[6] - (0.5 * rScanCycleTime_ms));
    END_IF;
ELSE
    arrTMR_DiscTimerCA_ms[6] := 0.0;
END_IF;

(* Step 1.6.3: Majority Isolation of Rogue Channel via Pairwise Consensus *)
IF (arrTMR_DiscTimerAB_ms[6] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[6] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[6] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChA[6] := TRUE; (* ChA isolated by B-C consensus [Nm] *)
END_IF;
IF (arrTMR_DiscTimerAB_ms[6] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerBC_ms[6] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[6] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChB[6] := TRUE; (* ChB isolated by C-A consensus [Nm] *)
END_IF;
IF (arrTMR_DiscTimerBC_ms[6] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerCA_ms[6] >= arrTMR_DiscTripTime_ms) AND (arrTMR_DiscTimerAB_ms[6] < arrTMR_DiscTripTime_ms) THEN
    arrTMR_FaultChC[6] := TRUE; (* ChC isolated by A-B consensus [Nm] *)
END_IF;

(* Step 1.6.4: Dynamic 2oo3 -> 1oo2 -> 1oo1 Voting & Bumpless Slew Protection *)
arrTMR_PrevVoted[6] := arrTMR_VotedVal[6];
IF (NOT arrTMR_FaultChA[6]) AND (NOT arrTMR_FaultChB[6]) AND (NOT arrTMR_FaultChC[6]) THEN
    (* Healthy 2oo3 Median Selection Algorithm [Nm] *)
    arrTMR_Mode[6] := 3;
    arrTMR_Degraded[6] := FALSE;
    arrTMR_TotalFault[6] := FALSE;
    IF ((rTMR6_SteerTrq_ChA_Nm >= rTMR6_SteerTrq_ChB_Nm) AND (rTMR6_SteerTrq_ChA_Nm <= rTMR6_SteerTrq_ChC_Nm)) OR ((rTMR6_SteerTrq_ChA_Nm <= rTMR6_SteerTrq_ChB_Nm) AND (rTMR6_SteerTrq_ChA_Nm >= rTMR6_SteerTrq_ChC_Nm)) THEN
        arrTMR_VotedVal[6] := rTMR6_SteerTrq_ChA_Nm;
    ELSIF ((rTMR6_SteerTrq_ChB_Nm >= rTMR6_SteerTrq_ChA_Nm) AND (rTMR6_SteerTrq_ChB_Nm <= rTMR6_SteerTrq_ChC_Nm)) OR ((rTMR6_SteerTrq_ChB_Nm <= rTMR6_SteerTrq_ChA_Nm) AND (rTMR6_SteerTrq_ChB_Nm >= rTMR6_SteerTrq_ChC_Nm)) THEN
        arrTMR_VotedVal[6] := rTMR6_SteerTrq_ChB_Nm;
    ELSE
        arrTMR_VotedVal[6] := rTMR6_SteerTrq_ChC_Nm;
    END_IF;
    arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.90;
ELSIF (NOT arrTMR_FaultChA[6]) AND (NOT arrTMR_FaultChB[6]) THEN
    (* Degraded 1oo2 Consensus: ChA + ChB Active [Nm] *)
    IF arrTMR_Mode[6] <> 2 THEN
        arrTMR_BumplessOffset[6] := arrTMR_PrevVoted[6] - (0.5 * (rTMR6_SteerTrq_ChA_Nm + rTMR6_SteerTrq_ChB_Nm));
    END_IF;
    arrTMR_Mode[6] := 2;
    arrTMR_Degraded[6] := TRUE;
    IF (arrTMR_DiscTimerAB_ms[6] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[6] := TRUE; (* Discrepancy in 1oo2 mode -> Fail-Safe *)
    ELSE
        arrTMR_TotalFault[6] := FALSE;
        arrTMR_VotedVal[6] := (0.5 * (rTMR6_SteerTrq_ChA_Nm + rTMR6_SteerTrq_ChB_Nm)) + arrTMR_BumplessOffset[6];
        arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChB[6]) AND (NOT arrTMR_FaultChC[6]) THEN
    (* Degraded 1oo2 Consensus: ChB + ChC Active [Nm] *)
    IF arrTMR_Mode[6] <> 2 THEN
        arrTMR_BumplessOffset[6] := arrTMR_PrevVoted[6] - (0.5 * (rTMR6_SteerTrq_ChB_Nm + rTMR6_SteerTrq_ChC_Nm));
    END_IF;
    arrTMR_Mode[6] := 2;
    arrTMR_Degraded[6] := TRUE;
    IF (arrTMR_DiscTimerBC_ms[6] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[6] := TRUE;
    ELSE
        arrTMR_TotalFault[6] := FALSE;
        arrTMR_VotedVal[6] := (0.5 * (rTMR6_SteerTrq_ChB_Nm + rTMR6_SteerTrq_ChC_Nm)) + arrTMR_BumplessOffset[6];
        arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChC[6]) AND (NOT arrTMR_FaultChA[6]) THEN
    (* Degraded 1oo2 Consensus: ChC + ChA Active [Nm] *)
    IF arrTMR_Mode[6] <> 2 THEN
        arrTMR_BumplessOffset[6] := arrTMR_PrevVoted[6] - (0.5 * (rTMR6_SteerTrq_ChC_Nm + rTMR6_SteerTrq_ChA_Nm));
    END_IF;
    arrTMR_Mode[6] := 2;
    arrTMR_Degraded[6] := TRUE;
    IF (arrTMR_DiscTimerCA_ms[6] >= arrTMR_DiscTripTime_ms) THEN
        arrTMR_TotalFault[6] := TRUE;
    ELSE
        arrTMR_TotalFault[6] := FALSE;
        arrTMR_VotedVal[6] := (0.5 * (rTMR6_SteerTrq_ChC_Nm + rTMR6_SteerTrq_ChA_Nm)) + arrTMR_BumplessOffset[6];
        arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.96;
    END_IF;
ELSIF (NOT arrTMR_FaultChA[6]) THEN
    (* Single-Channel Fallback 1oo1: ChA Only [Nm] *)
    IF arrTMR_Mode[6] <> 1 THEN
        arrTMR_BumplessOffset[6] := arrTMR_PrevVoted[6] - rTMR6_SteerTrq_ChA_Nm;
    END_IF;
    arrTMR_Mode[6] := 1;
    arrTMR_Degraded[6] := TRUE;
    arrTMR_TotalFault[6] := FALSE;
    arrTMR_VotedVal[6] := rTMR6_SteerTrq_ChA_Nm + arrTMR_BumplessOffset[6];
    arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.98;
ELSIF (NOT arrTMR_FaultChB[6]) THEN
    (* Single-Channel Fallback 1oo1: ChB Only [Nm] *)
    IF arrTMR_Mode[6] <> 1 THEN
        arrTMR_BumplessOffset[6] := arrTMR_PrevVoted[6] - rTMR6_SteerTrq_ChB_Nm;
    END_IF;
    arrTMR_Mode[6] := 1;
    arrTMR_Degraded[6] := TRUE;
    arrTMR_TotalFault[6] := FALSE;
    arrTMR_VotedVal[6] := rTMR6_SteerTrq_ChB_Nm + arrTMR_BumplessOffset[6];
    arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.98;
ELSIF (NOT arrTMR_FaultChC[6]) THEN
    (* Single-Channel Fallback 1oo1: ChC Only [Nm] *)
    IF arrTMR_Mode[6] <> 1 THEN
        arrTMR_BumplessOffset[6] := arrTMR_PrevVoted[6] - rTMR6_SteerTrq_ChC_Nm;
    END_IF;
    arrTMR_Mode[6] := 1;
    arrTMR_Degraded[6] := TRUE;
    arrTMR_TotalFault[6] := FALSE;
    arrTMR_VotedVal[6] := rTMR6_SteerTrq_ChC_Nm + arrTMR_BumplessOffset[6];
    arrTMR_BumplessOffset[6] := arrTMR_BumplessOffset[6] * 0.98;
ELSE
    (* Total Triad Loss 0oo3 -> Hold Last Safe Value & Assert Fault *)
    arrTMR_Mode[6] := 0;
    arrTMR_Degraded[6] := TRUE;
    arrTMR_TotalFault[6] := TRUE;
    arrTMR_VotedVal[6] := arrTMR_PrevVoted[6];
END_IF;

(* Step 1.6.5: Rate-Limited Bumpless Transition Guard [Nm/scan] *)
IF iScanCounter > 2 THEN
    IF (arrTMR_VotedVal[6] - arrTMR_PrevVoted[6]) > arrTMR_MaxSlewPerScan[6] THEN
        arrTMR_VotedVal[6] := arrTMR_PrevVoted[6] + arrTMR_MaxSlewPerScan[6];
    ELSIF (arrTMR_PrevVoted[6] - arrTMR_VotedVal[6]) > arrTMR_MaxSlewPerScan[6] THEN
        arrTMR_VotedVal[6] := arrTMR_PrevVoted[6] - arrTMR_MaxSlewPerScan[6];
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e     *)
(*          DUAL-CHANNEL CROSS-MONITORING, EDM, OVERSPEED & STO/SS1           *)
(* ============================================================================ *)

(* --- Step 6.1: Dual-Channel E-Stop Perimeter Cross-Monitoring (<= 50 ms) --- *)
IF bSafe_EStop_ChA <> bSafe_EStop_ChB THEN
    rSafe_EStop_Disc_ms := rSafe_EStop_Disc_ms + rScanCycleTime_ms;
ELSE
    rSafe_EStop_Disc_ms := 0.0;
END_IF;
IF (NOT bSafe_EStop_ChA) OR (NOT bSafe_EStop_ChB) OR (rSafe_EStop_Disc_ms >= 50.0) THEN
    bSafe_Fault_EStop := TRUE;
    bSafetyLatchedTrip := TRUE;
ELSE
    IF bSafe_SafetyResetBtn AND bSafe_EStop_ChA AND bSafe_EStop_ChB THEN
        bSafe_Fault_EStop := FALSE;
    END_IF;
END_IF;

(* --- Step 6.2: Entry/Exit Light Curtain Dual-Channel Monitoring (<= 50 ms) --- *)
IF bSafe_LightCurtain_ChA <> bSafe_LightCurtain_ChB THEN
    rSafe_Curtain_Disc_ms := rSafe_Curtain_Disc_ms + rScanCycleTime_ms;
ELSE
    rSafe_Curtain_Disc_ms := 0.0;
END_IF;
IF (NOT bSafe_LightCurtain_ChA) OR (NOT bSafe_LightCurtain_ChB) OR (rSafe_Curtain_Disc_ms >= 50.0) THEN
    bSafe_Fault_Curtain := TRUE;
    IF (iPackML_State = 2) AND (iPackML_SubStep >= 60) THEN
        bSafetyLatchedTrip := TRUE; (* Light curtain breach during high-speed dyno spin *)
    END_IF;
ELSE
    IF bSafe_SafetyResetBtn AND bSafe_LightCurtain_ChA AND bSafe_LightCurtain_ChB THEN
        bSafe_Fault_Curtain := FALSE;
    END_IF;
END_IF;

(* --- Step 6.3: Under-Chassis Inspection Pit Gate Guard Interlock (<= 50 ms) --- *)
IF bSafe_PitGate_ChA <> bSafe_PitGate_ChB THEN
    rSafe_PitGate_Disc_ms := rSafe_PitGate_Disc_ms + rScanCycleTime_ms;
ELSE
    rSafe_PitGate_Disc_ms := 0.0;
END_IF;
IF (NOT bSafe_PitGate_ChA) OR (NOT bSafe_PitGate_ChB) OR (rSafe_PitGate_Disc_ms >= 50.0) THEN
    bSafe_Fault_PitGate := TRUE;
    bSafetyLatchedTrip := TRUE;
ELSE
    IF bSafe_SafetyResetBtn AND bSafe_PitGate_ChA AND bSafe_PitGate_ChB THEN
        bSafe_Fault_PitGate := FALSE;
    END_IF;
END_IF;

(* --- Step 6.4: Tire-in-Roller-Pocket Capture Dual-Channel Verification --- *)
IF bSafe_WheelCapture_ChA <> bSafe_WheelCapture_ChB THEN
    rSafe_WheelCap_Disc_ms := rSafe_WheelCap_Disc_ms + rScanCycleTime_ms;
ELSE
    rSafe_WheelCap_Disc_ms := 0.0;
END_IF;
IF (rOut_DynoMeanSpeed_kmh > 3.0) AND ((NOT bSafe_WheelCapture_ChA) OR (NOT bSafe_WheelCapture_ChB) OR (rSafe_WheelCap_Disc_ms >= 50.0)) THEN
    bSafe_Fault_ClampLoss := TRUE;
    bSafetyLatchedTrip := TRUE; (* Vehicle shifted out of roller pocket during spin *)
END_IF;

(* --- Step 6.5: Clamp Pressure Loss & Wheel Chock Supervision Under Spin --- *)
IF (rOut_DynoMeanSpeed_kmh > 5.0) AND ((arrTMR_VotedVal[3] < 4.50) OR (NOT bWheelChockFrontLocked) OR (NOT bWheelChockRearLocked)) THEN
    bSafe_Fault_ClampLoss := TRUE;
    bSafetyLatchedTrip := TRUE;
END_IF;

(* --- Step 6.6: PL e / SIL 3 Roller Dyno Overspeed Protection (> 132 km/h) --- *)
IF (rRoller_FL_Speed_kmh > 132.0) OR (rRoller_FR_Speed_kmh > 132.0) OR (rRoller_RL_Speed_kmh > 132.0) OR (rRoller_RR_Speed_kmh > 132.0) OR (arrTMR_VotedVal[4] > 132.0) OR (arrTMR_VotedVal[5] > 132.0) THEN
    bSafe_Fault_Overspeed := TRUE;
    bSafetyLatchedTrip := TRUE;
END_IF;

(* --- Step 6.7: External Device Monitoring (EDM) Contactor Weld Check --- *)
IF (NOT bCmd_DynoServoEnable) AND (NOT bSafe_STO_EDM_Feedback) THEN
    rSafe_EDM_Timer_ms := rSafe_EDM_Timer_ms + rScanCycleTime_ms;
    IF rSafe_EDM_Timer_ms >= 150.0 THEN
        bSafe_Fault_EDM := TRUE;
        bSafetyLatchedTrip := TRUE;
    END_IF;
ELSE
    rSafe_EDM_Timer_ms := 0.0;
END_IF;

(* --- Step 6.8: Two-Hand / Keyed Safety Relay Reset Logic --- *)
IF bSafe_SafetyResetBtn AND (NOT bSafe_Fault_EStop) AND (NOT bSafe_Fault_Curtain) AND (NOT bSafe_Fault_PitGate) THEN
    IF (rRoller_FL_Speed_kmh <= 0.2) AND (rRoller_FR_Speed_kmh <= 0.2) AND (rRoller_RL_Speed_kmh <= 0.2) AND (rRoller_RR_Speed_kmh <= 0.2) THEN
        bSafe_Fault_Overspeed := FALSE;
        bSafe_Fault_ClampLoss := FALSE;
        bSafe_Fault_EDM := FALSE;
        bSafetyLatchedTrip := FALSE;
    END_IF;
END_IF;

(* --- Step 6.9: Cat 4 PL e SS1 Deceleration & STO Safe Torque Off Output --- *)
bSafetyChainHealthy := (NOT bSafe_Fault_EStop) AND (NOT bSafe_Fault_Curtain) AND (NOT bSafe_Fault_PitGate) AND (NOT bSafe_Fault_Overspeed) AND (NOT bSafe_Fault_EDM) AND (NOT bSafe_Fault_ClampLoss) AND (NOT bSafetyLatchedTrip);
bOut_SafetyHealthy_PLe := bSafetyChainHealthy;

IF NOT bSafetyChainHealthy THEN
    bOut_SafeStop1_SS1 := TRUE;
    rSafe_SS1_RampTimer_ms := rSafe_SS1_RampTimer_ms + rScanCycleTime_ms;
    IF (rOut_DynoMeanSpeed_kmh <= 0.5) OR (rSafe_SS1_RampTimer_ms >= 1200.0) OR bSafe_Fault_EStop OR bSafe_Fault_EDM THEN
        bOut_SafeTorqueOff_STO := TRUE; (* Engage hard STO after SS1 ramp or immediate E-Stop *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
    ELSE
        bOut_SafeTorqueOff_STO := FALSE;
    END_IF;
ELSE
    bOut_SafeStop1_SS1 := FALSE;
    bOut_SafeTorqueOff_STO := FALSE;
    rSafe_SS1_RampTimer_ms := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION OMAC PACKML FINITE STATE MACHINE *)
(*          States: 0=IDLE, 1=STARTING, 2=EXECUTE, 3=COMPLETING, 4=COMPLETE,  *)
(*          5=RESETTING, 6=HOLDING, 7=HELD, 8=UNHOLDING, 9=SUSPENDING,          *)
(*          10=SUSPENDED, 11=UNSUSPENDING, 12=ABORTING, 13=ABORTED,             *)
(*          14=CLEARING, 15=STOPPING, 16=STOPPED                                *)
(* ============================================================================ *)

(* State Dwell Timer Update [ms] *)
IF iPackML_State <> iPackML_PrevState THEN
    rPackML_DwellTimer_ms := 0.0;
    iPackML_PrevState := iPackML_State;
ELSE
    rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rScanCycleTime_ms;
END_IF;

(* Global Safety & Abort Override Priority Guard *)
IF (NOT bSafetyChainHealthy) OR bSafetyLatchedTrip OR bCmdAbortCell THEN
    IF (iPackML_State <> 12) AND (iPackML_State <> 13) AND (iPackML_State <> 14) THEN
        iPackML_State := 12; (* Transition -> ABORTING *)
    END_IF;
ELSIF bCmdStopCycle THEN
    IF (iPackML_State <> 12) AND (iPackML_State <> 13) AND (iPackML_State <> 14) AND (iPackML_State <> 15) AND (iPackML_State <> 16) THEN
        iPackML_State := 15; (* Transition -> STOPPING *)
    END_IF;
END_IF;

CASE iPackML_State OF
    0: (* === PACKML STATE 0: IDLE === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        bCmd_LaserShutterOpen := FALSE;
        bCmd_SteerRobot_Engage := FALSE;
        bCmd_SteerRobot_LockZero := FALSE;
        rCmd_WheelbaseServoPos_mm := rTargetWheelbase_mm;
        rCycleElapsed_ms := 0.0;
        IF bEnableCell AND bCmdStartCycle AND bSafetyChainHealthy AND (NOT arrTMR_TotalFault[3]) THEN
            iPackML_SubStep := 0;
            rSubStep_Timer_ms := 0.0;
            bLatch_VehicleCaptured := FALSE;
            bLatch_StaticLaserDone := FALSE;
            bLatch_SteerLockDone := FALSE;
            bLatch_DynamicTestDone := FALSE;
            bLatch_CoastDownDone := FALSE;
            bOut_GeometryPass := FALSE;
            bOut_DynoDynamicPass := FALSE;
            iPackML_State := 1; (* IDLE -> STARTING *)
        END_IF;

    1: (* === PACKML STATE 1: STARTING === *)
        rCmd_WheelbaseServoPos_mm := rTargetWheelbase_mm;
        bCmd_RollerLiftRaise := TRUE;
        rCmd_ClampPressureProp_bar := 6.50; (* Pre-charge clamp header [bar] *)
        bCmd_LaserCalibrateZero := TRUE;
        IF bWheelbaseServoInPos AND (arrTMR_VotedVal[3] >= 5.80) AND (rPackML_DwellTimer_ms >= 350.0) THEN
            bCmd_LaserCalibrateZero := FALSE;
            iPackML_SubStep := 10;
            rSubStep_Timer_ms := 0.0;
            iPackML_State := 2; (* STARTING -> EXECUTE *)
        END_IF;

    2: (* === PACKML STATE 2: EXECUTE (MULTI-STEP ALIGNMENT & 120 km/h DYNO) === *)
        rCycleElapsed_ms := rCycleElapsed_ms + rScanCycleTime_ms;
        rSubStep_Timer_ms := rSubStep_Timer_ms + rScanCycleTime_ms;
        IF bCmdHoldCycle THEN
            iPackML_State := 6; (* EXECUTE -> HOLDING *)
        ELSIF bCmdSuspendCycle OR (arrTMR_VotedVal[3] < 5.20) THEN
            iPackML_State := 9; (* EXECUTE -> SUSPENDING *)
        ELSE
            CASE iPackML_SubStep OF
                10: (* SubStep 10: Vehicle Entry & Tire-in-Roller Capture *)
                    bCmd_RollerLiftRaise := FALSE;
                    bCmd_PneumaticCenterExtend := FALSE;
                    bCmd_PneumaticClampEngage := FALSE;
                    rDynoRampTarget_kmh := 0.0;
                    IF bSafe_WheelCapture_ChA AND bSafe_WheelCapture_ChB AND bWheelChockFrontLocked AND bWheelChockRearLocked THEN
                        IF rSubStep_Timer_ms >= 400.0 THEN
                            bLatch_VehicleCaptured := TRUE;
                            iPackML_SubStep := 20;
                            rSubStep_Timer_ms := 0.0;
                        END_IF;
                    END_IF;

                20: (* SubStep 20: Pneumatic Wheel Centering Rollers Extend *)
                    bCmd_PneumaticCenterExtend := TRUE;
                    rCmd_ClampPressureProp_bar := 6.80; (* Centering pressure [bar] *)
                    IF (ABS(arrTMR_VotedVal[1] - arrTMR_VotedVal[2]) <= 3.0) AND (arrTMR_VotedVal[1] >= 45.0) AND (rSubStep_Timer_ms >= 600.0) THEN
                        iPackML_SubStep := 30;
                        rSubStep_Timer_ms := 0.0;
                    END_IF;

                30: (* SubStep 30: High-Force Clamping & Laser Pod Shutter Open *)
                    bCmd_PneumaticClampEngage := TRUE;
                    rCmd_ClampPressureProp_bar := 7.40; (* Clamp pressure [bar] *)
                    bCmd_LaserShutterOpen := TRUE;
                    IF (rPneumatic_ClampForce_kN >= 12.0) AND bLaser_FL_SignalValid AND bLaser_FR_SignalValid AND bLaser_RL_SignalValid AND bLaser_RR_SignalValid THEN
                        IF rSubStep_Timer_ms >= 500.0 THEN
                            iPackML_SubStep := 40;
                            rSubStep_Timer_ms := 0.0;
                        END_IF;
                    END_IF;

                40: (* SubStep 40: Static 3D Laser Geometric Alignment Sweep *)
                    bCmd_LaserShutterOpen := TRUE;
                    IF (rSubStep_Timer_ms >= 1500.0) THEN
                        IF (ABS(rCalc_FrontTotalToe_deg) <= 0.25) AND (ABS(rCalc_RearTotalToe_deg) <= 0.22) AND (ABS(rCalc_ThrustAngle_deg) <= 0.15) THEN
                            bOut_GeometryPass := TRUE;
                        ELSE
                            bOut_GeometryPass := FALSE;
                        END_IF;
                        bLatch_StaticLaserDone := TRUE;
                        iPackML_SubStep := 50;
                        rSubStep_Timer_ms := 0.0;
                    END_IF;

                50: (* SubStep 50: Robotic Steering Wheel Lock & Torque Handshake *)
                    bCmd_SteerRobot_Engage := TRUE;
                    rCmd_SteerRobot_Target_deg := 0.0; (* Straight-ahead zero lock [deg] *)
                    rCmd_SteerRobot_MaxTrq_Nm := 28.0; (* Max steering clamp torque [Nm] *)
                    IF bSteerRobot_Ready AND bSteerRobot_Clamped AND (NOT bSteerRobot_Fault) THEN
                        bCmd_SteerRobot_LockZero := TRUE;
                        IF (ABS(rSteerRobot_Angle_deg) <= 0.35) AND (ABS(arrTMR_VotedVal[6]) <= 18.0) AND (rSubStep_Timer_ms >= 800.0) THEN
                            bLatch_SteerLockDone := TRUE;
                            iPackML_SubStep := 60;
                            rSubStep_Timer_ms := 0.0;
                        END_IF;
                    END_IF;

                60: (* SubStep 60: Dual-Axle Dyno Ramp-Up to 120 km/h via MPC *)
                    bCmd_PneumaticCenterExtend := FALSE; (* Clear centering arms before spin *)
                    bCmd_DynoServoEnable := TRUE;
                    bCmd_RollerBrakeRelease := TRUE;
                    IF rDynoRampTarget_kmh < MIN(120.0, MAX(20.0, rTargetDynoSpeed_kmh)) THEN
                        rDynoRampTarget_kmh := MIN(MIN(120.0, MAX(20.0, rTargetDynoSpeed_kmh)), rDynoRampTarget_kmh + (24.0 * rTs)); (* 24 km/h/s smooth ramp *)
                    END_IF;
                    IF (ABS(rOut_DynoMeanSpeed_kmh - MIN(120.0, MAX(20.0, rTargetDynoSpeed_kmh))) <= 1.2) AND (rOut_DynoSyncError_kmh <= 0.8) THEN
                        IF rSubStep_Timer_ms >= 1000.0 THEN
                            iPackML_SubStep := 70;
                            rSubStep_Timer_ms := 0.0;
                        END_IF;
                    END_IF;

                70: (* SubStep 70: High-Speed 120 km/h Dynamic Alignment & Skew Audit *)
                    rDynoRampTarget_kmh := MIN(120.0, MAX(20.0, rTargetDynoSpeed_kmh));
                    IF rSubStep_Timer_ms >= 2500.0 THEN
                        IF (rOut_DynoSyncError_kmh <= 1.20) AND (ABS(rOut_ChassisSkewAngle_mrad) <= 3.50) AND (ABS(rOut_AxleSetbackDiff_mm) <= 3.50) THEN
                            bOut_DynoDynamicPass := TRUE;
                        ELSE
                            bOut_DynoDynamicPass := FALSE;
                        END_IF;
                        bLatch_DynamicTestDone := TRUE;
                        iPackML_SubStep := 80;
                        rSubStep_Timer_ms := 0.0;
                    END_IF;

                80: (* SubStep 80: Regenerative Coast-Down & Drag/NVH Audit *)
                    IF rDynoRampTarget_kmh > 0.0 THEN
                        rDynoRampTarget_kmh := MAX(0.0, rDynoRampTarget_kmh - (30.0 * rTs)); (* 30 km/h/s regen decel *)
                    END_IF;
                    IF (rOut_DynoMeanSpeed_kmh <= 0.35) AND (rDynoRampTarget_kmh <= 0.01) THEN
                        IF rSubStep_Timer_ms >= 600.0 THEN
                            bCmd_RollerBrakeRelease := FALSE;
                            bCmd_DynoServoEnable := FALSE;
                            bLatch_CoastDownDone := TRUE;
                            iPackML_SubStep := 90;
                            rSubStep_Timer_ms := 0.0;
                        END_IF;
                    END_IF;

                90: (* SubStep 90: Unclamp, Retract Steering Robot & Prepare Exit *)
                    bCmd_SteerRobot_LockZero := FALSE;
                    bCmd_SteerRobot_Engage := FALSE;
                    bCmd_PneumaticClampEngage := FALSE;
                    bCmd_LaserShutterOpen := FALSE;
                    bCmd_RollerLiftRaise := TRUE;
                    IF (NOT bSteerRobot_Clamped) AND (rPneumatic_ClampForce_kN <= 0.5) AND (rSubStep_Timer_ms >= 500.0) THEN
                        iPackML_State := 3; (* EXECUTE -> COMPLETING *)
                    END_IF;
            ELSE
                iPackML_SubStep := 10;
            END_CASE;
        END_IF;

    3: (* === PACKML STATE 3: COMPLETING === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        bCmd_LaserShutterOpen := FALSE;
        bCmd_PneumaticClampEngage := FALSE;
        bCmd_PneumaticCenterExtend := FALSE;
        IF (rPackML_DwellTimer_ms >= 300.0) AND (rOut_DynoMeanSpeed_kmh <= 0.25) THEN
            iPackML_State := 4; (* COMPLETING -> COMPLETE *)
        END_IF;

    4: (* === PACKML STATE 4: COMPLETE === *)
        bCmd_DynoServoEnable := FALSE;
        IF bCmdResetFaults OR (NOT bCmdStartCycle) THEN
            iPackML_State := 5; (* COMPLETE -> RESETTING *)
        END_IF;

    5: (* === PACKML STATE 5: RESETTING === *)
        iPackML_SubStep := 0;
        rSubStep_Timer_ms := 0.0;
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        IF (rPackML_DwellTimer_ms >= 250.0) AND bSafetyChainHealthy THEN
            iPackML_State := 0; (* RESETTING -> IDLE *)
        END_IF;

    6: (* === PACKML STATE 6: HOLDING === *)
        rDynoRampTarget_kmh := MAX(0.0, rDynoRampTarget_kmh - (35.0 * rTs)); (* Controlled decel *)
        IF rOut_DynoMeanSpeed_kmh <= 0.4 THEN
            bCmd_RollerBrakeRelease := FALSE;
            bCmd_DynoServoEnable := FALSE;
            iPackML_State := 7; (* HOLDING -> HELD *)
        END_IF;

    7: (* === PACKML STATE 7: HELD === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        IF bCmdUnholdCycle AND bSafetyChainHealthy THEN
            iPackML_State := 8; (* HELD -> UNHOLDING *)
        END_IF;

    8: (* === PACKML STATE 8: UNHOLDING === *)
        IF (rPackML_DwellTimer_ms >= 250.0) AND bSafetyChainHealthy THEN
            iPackML_State := 2; (* UNHOLDING -> EXECUTE *)
        END_IF;

    9: (* === PACKML STATE 9: SUSPENDING === *)
        rDynoRampTarget_kmh := MAX(0.0, rDynoRampTarget_kmh - (30.0 * rTs));
        IF rOut_DynoMeanSpeed_kmh <= 0.4 THEN
            bCmd_RollerBrakeRelease := FALSE;
            bCmd_DynoServoEnable := FALSE;
            iPackML_State := 10; (* SUSPENDING -> SUSPENDED *)
        END_IF;

    10: (* === PACKML STATE 10: SUSPENDED === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        IF bCmdUnsuspendCycle AND (arrTMR_VotedVal[3] >= 5.50) AND bSafetyChainHealthy THEN
            iPackML_State := 11; (* SUSPENDED -> UNSUSPENDING *)
        END_IF;

    11: (* === PACKML STATE 11: UNSUSPENDING === *)
        IF (rPackML_DwellTimer_ms >= 250.0) AND (arrTMR_VotedVal[3] >= 5.50) THEN
            iPackML_State := 2; (* UNSUSPENDING -> EXECUTE *)
        END_IF;

    12: (* === PACKML STATE 12: ABORTING === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        bCmd_LaserShutterOpen := FALSE;
        bCmd_SteerRobot_LockZero := FALSE;
        bCmd_SteerRobot_Engage := FALSE;
        bCmd_PneumaticClampEngage := FALSE;
        bCmd_PneumaticCenterExtend := FALSE;
        IF (rOut_DynoMeanSpeed_kmh <= 0.5) OR (rPackML_DwellTimer_ms >= 2000.0) THEN
            iPackML_State := 13; (* ABORTING -> ABORTED *)
        END_IF;

    13: (* === PACKML STATE 13: ABORTED === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        IF bCmdResetFaults AND bSafetyChainHealthy AND (NOT bSafetyLatchedTrip) THEN
            iPackML_State := 14; (* ABORTED -> CLEARING *)
        END_IF;

    14: (* === PACKML STATE 14: CLEARING === *)
        iPackML_SubStep := 0;
        rSubStep_Timer_ms := 0.0;
        IF (rPackML_DwellTimer_ms >= 350.0) AND bSafetyChainHealthy THEN
            iPackML_State := 16; (* CLEARING -> STOPPED *)
        END_IF;

    15: (* === PACKML STATE 15: STOPPING === *)
        rDynoRampTarget_kmh := MAX(0.0, rDynoRampTarget_kmh - (35.0 * rTs));
        bCmd_LaserShutterOpen := FALSE;
        bCmd_SteerRobot_LockZero := FALSE;
        IF rOut_DynoMeanSpeed_kmh <= 0.3 THEN
            bCmd_RollerBrakeRelease := FALSE;
            bCmd_DynoServoEnable := FALSE;
            bCmd_PneumaticClampEngage := FALSE;
            bCmd_PneumaticCenterExtend := FALSE;
            iPackML_State := 16; (* STOPPING -> STOPPED *)
        END_IF;

    16: (* === PACKML STATE 16: STOPPED === *)
        bCmd_DynoServoEnable := FALSE;
        bCmd_RollerBrakeRelease := FALSE;
        rDynoRampTarget_kmh := 0.0;
        IF bCmdResetFaults AND bSafetyChainHealthy AND (NOT bSafetyLatchedTrip) THEN
            iPackML_State := 5; (* STOPPED -> RESETTING *)
        END_IF;
ELSE
    iPackML_State := 12; (* Fail-Safe Unknown State -> ABORTING *)
END_CASE;

iOut_PackML_State := iPackML_State;
iOut_PackML_SubStep := iPackML_SubStep;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES 3D LASER KINEMATICS & 8x8 STATE-SPACE OBSERVER     *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - y_hat[k])               *)
(*          y_hat[k] = C*x[k] + D*u[k]                                        *)
(* ============================================================================ *)

(* --- Step 2.1: Runout-Compensated 3D Laser Triangulation Wheel Geometry --- *)
IF bLaser_FL_SignalValid THEN
    rCalc_FrontLeftToe_deg := rLaser_FL_Toe_deg - (0.042 * rLaser_FL_Runout_mm); (* FL toe [deg] *)
ELSE
    rCalc_FrontLeftToe_deg := rCalc_FrontLeftToe_deg; (* Hold last valid FL toe [deg] *)
END_IF;
IF bLaser_FR_SignalValid THEN
    rCalc_FrontRightToe_deg := rLaser_FR_Toe_deg - (0.042 * rLaser_FR_Runout_mm); (* FR toe [deg] *)
ELSE
    rCalc_FrontRightToe_deg := rCalc_FrontRightToe_deg;
END_IF;
IF bLaser_RL_SignalValid THEN
    rCalc_RearLeftToe_deg := rLaser_RL_Toe_deg - (0.042 * rLaser_RL_Runout_mm); (* RL toe [deg] *)
ELSE
    rCalc_RearLeftToe_deg := rCalc_RearLeftToe_deg;
END_IF;
IF bLaser_RR_SignalValid THEN
    rCalc_RearRightToe_deg := rLaser_RR_Toe_deg - (0.042 * rLaser_RR_Runout_mm); (* RR toe [deg] *)
ELSE
    rCalc_RearRightToe_deg := rCalc_RearRightToe_deg;
END_IF;

(* Aggregate SAE J670 Total Toe, Thrust Angle, Cross Camber, Cross Caster & Setback *)
rCalc_FrontTotalToe_deg := rCalc_FrontLeftToe_deg + rCalc_FrontRightToe_deg; (* Front total toe [deg] *)
rCalc_RearTotalToe_deg  := rCalc_RearLeftToe_deg + rCalc_RearRightToe_deg; (* Rear total toe [deg] *)
rCalc_ThrustAngle_deg   := 0.5 * (rCalc_RearLeftToe_deg - rCalc_RearRightToe_deg); (* Geometric thrust line [deg] *)
rOut_FrontTotalToe_deg  := rCalc_FrontTotalToe_deg;
rOut_FrontTotalToe_mrad := rCalc_FrontTotalToe_deg * rDegToMrad; (* Front total toe [mrad] *)
rOut_RearTotalToe_deg   := rCalc_RearTotalToe_deg;
rOut_RearTotalToe_mrad  := rCalc_RearTotalToe_deg * rDegToMrad; (* Rear total toe [mrad] *)
rOut_ThrustAngle_deg    := rCalc_ThrustAngle_deg;
rOut_FrontCrossCamber_deg := rLaser_FL_Camber_deg - rLaser_FR_Camber_deg; (* Front cross camber [deg] *)
rOut_RearCrossCamber_deg  := rLaser_RL_Camber_deg - rLaser_RR_Camber_deg; (* Rear cross camber [deg] *)
rOut_FrontCrossCaster_deg := rLaser_FL_Caster_deg - rLaser_FR_Caster_deg; (* Front cross caster [deg] *)

rCalc_FrontSetback_mm := rLaser_FL_Setback_mm - rLaser_FR_Setback_mm; (* Front axle setback [mm] *)
rCalc_RearSetback_mm  := rLaser_RL_Setback_mm - rLaser_RR_Setback_mm; (* Rear axle setback [mm] *)
rOut_AxleSetbackDiff_mm := rCalc_FrontSetback_mm - rCalc_RearSetback_mm; (* Inter-axle setback diff [mm] *)

IF rTargetTrackFront_mm > 500.0 THEN
    rCalc_TrackSkewFront_mrad := (rCalc_FrontSetback_mm / rTargetTrackFront_mm) * 1000.0; (* Front skew [mrad] *)
ELSE
    rCalc_TrackSkewFront_mrad := 0.0;
END_IF;
IF rTargetTrackRear_mm > 500.0 THEN
    rCalc_TrackSkewRear_mrad := (rCalc_RearSetback_mm / rTargetTrackRear_mm) * 1000.0; (* Rear skew [mrad] *)
ELSE
    rCalc_TrackSkewRear_mrad := 0.0;
END_IF;

(* Ackermann Geometry Divergence Check during Steering Lock Sweep *)
IF ABS(rSteerRobot_Angle_deg) > 1.0 THEN
    rCalc_AckermannErr_deg := (rCalc_FrontLeftToe_deg - rCalc_FrontRightToe_deg) - (0.085 * rSteerRobot_Angle_deg); (* [deg] *)
ELSE
    rCalc_AckermannErr_deg := 0.0;
END_IF;

(* --- Step 2.2: Dynamic Tire Slip Ratio & Mean Speed Fusion --- *)
rOut_DynoMeanSpeed_kmh := 0.25 * (rRoller_FL_Speed_kmh + rRoller_FR_Speed_kmh + rRoller_RL_Speed_kmh + rRoller_RR_Speed_kmh); (* [km/h] *)
rOut_DynoSyncError_kmh := MAX(ABS(rRoller_FL_Speed_kmh - rRoller_FR_Speed_kmh), MAX(ABS(rRoller_RL_Speed_kmh - rRoller_RR_Speed_kmh), ABS((0.5 * (rRoller_FL_Speed_kmh + rRoller_FR_Speed_kmh)) - (0.5 * (rRoller_RL_Speed_kmh + rRoller_RR_Speed_kmh))))); (* [km/h] *)

IF ABS(arrTMR_VotedVal[4]) > 2.0 THEN
    rCalc_TireSlipRatioF_pct := (((0.5 * (rRoller_FL_Speed_kmh + rRoller_FR_Speed_kmh)) - arrTMR_VotedVal[4]) / MAX(2.0, ABS(arrTMR_VotedVal[4]))) * 100.0; (* Front slip [%] *)
ELSE
    rCalc_TireSlipRatioF_pct := 0.0;
END_IF;
IF ABS(arrTMR_VotedVal[5]) > 2.0 THEN
    rCalc_TireSlipRatioR_pct := (((0.5 * (rRoller_RL_Speed_kmh + rRoller_RR_Speed_kmh)) - arrTMR_VotedVal[5]) / MAX(2.0, ABS(arrTMR_VotedVal[5]))) * 100.0; (* Rear slip [%] *)
ELSE
    rCalc_TireSlipRatioR_pct := 0.0;
END_IF;

(* Dynamic Lateral Load Transfer Estimate from Centering LVDT Differential [N] *)
rCalc_LatLoadTransfer_N := (arrTMR_VotedVal[1] - arrTMR_VotedVal[2]) * 145.0; (* Lateral centering force delta [N] *)

(* --- Step 2.3: Construct 8-Element Sensor Measurement Vector vecY_meas[1..8] --- *)
vecY_meas[1] := (0.65 * rRoller_FL_Speed_kmh) + (0.35 * arrTMR_VotedVal[4]); (* Fused FL speed [km/h] *)
vecY_meas[2] := (0.65 * rRoller_FR_Speed_kmh) + (0.35 * arrTMR_VotedVal[4]); (* Fused FR speed [km/h] *)
vecY_meas[3] := (0.65 * rRoller_RL_Speed_kmh) + (0.35 * arrTMR_VotedVal[5]); (* Fused RL speed [km/h] *)
vecY_meas[4] := (0.65 * rRoller_RR_Speed_kmh) + (0.35 * arrTMR_VotedVal[5]); (* Fused RR speed [km/h] *)
vecY_meas[5] := (rCalc_ThrustAngle_deg * rDegToMrad) + (0.5 * (rCalc_TrackSkewFront_mrad - rCalc_TrackSkewRear_mrad)); (* Skew [mrad] *)
vecY_meas[6] := ((rRoller_FR_Speed_kmh - rRoller_FL_Speed_kmh) * 0.42) + ((rRoller_RR_Speed_kmh - rRoller_RL_Speed_kmh) * 0.31); (* Yaw rate [mrad/s] *)
vecY_meas[7] := rOut_AxleSetbackDiff_mm + (0.08 * (arrTMR_VotedVal[1] - arrTMR_VotedVal[2])); (* Setback slip [mm] *)
vecY_meas[8] := arrTMR_VotedVal[6]; (* TMR-voted steering compliance torque [Nm] *)

(* --- Step 2.4: Explicit Unrolled Output Prediction y_hat[k] = C*x[k] + D*u[k] --- *)
vecY_hat[1] := (matC[1,1] * vecX_hat[1]) + (matC[1,2] * vecX_hat[2]) + (matC[1,3] * vecX_hat[3]) + (matC[1,4] * vecX_hat[4]) + (matC[1,5] * vecX_hat[5]) + (matC[1,6] * vecX_hat[6]) + (matC[1,7] * vecX_hat[7]) + (matC[1,8] * vecX_hat[8])
             + (matD[1,1] * vecU_applied[1]) + (matD[1,2] * vecU_applied[2]) + (matD[1,3] * vecU_applied[3]) + (matD[1,4] * vecU_applied[4]); (* Predicted output y_hat[1] *)
vecY_innov[1] := vecY_meas[1] - vecY_hat[1]; (* Observer innovation e[1] *)
vecY_hat[2] := (matC[2,1] * vecX_hat[1]) + (matC[2,2] * vecX_hat[2]) + (matC[2,3] * vecX_hat[3]) + (matC[2,4] * vecX_hat[4]) + (matC[2,5] * vecX_hat[5]) + (matC[2,6] * vecX_hat[6]) + (matC[2,7] * vecX_hat[7]) + (matC[2,8] * vecX_hat[8])
             + (matD[2,1] * vecU_applied[1]) + (matD[2,2] * vecU_applied[2]) + (matD[2,3] * vecU_applied[3]) + (matD[2,4] * vecU_applied[4]); (* Predicted output y_hat[2] *)
vecY_innov[2] := vecY_meas[2] - vecY_hat[2]; (* Observer innovation e[2] *)
vecY_hat[3] := (matC[3,1] * vecX_hat[1]) + (matC[3,2] * vecX_hat[2]) + (matC[3,3] * vecX_hat[3]) + (matC[3,4] * vecX_hat[4]) + (matC[3,5] * vecX_hat[5]) + (matC[3,6] * vecX_hat[6]) + (matC[3,7] * vecX_hat[7]) + (matC[3,8] * vecX_hat[8])
             + (matD[3,1] * vecU_applied[1]) + (matD[3,2] * vecU_applied[2]) + (matD[3,3] * vecU_applied[3]) + (matD[3,4] * vecU_applied[4]); (* Predicted output y_hat[3] *)
vecY_innov[3] := vecY_meas[3] - vecY_hat[3]; (* Observer innovation e[3] *)
vecY_hat[4] := (matC[4,1] * vecX_hat[1]) + (matC[4,2] * vecX_hat[2]) + (matC[4,3] * vecX_hat[3]) + (matC[4,4] * vecX_hat[4]) + (matC[4,5] * vecX_hat[5]) + (matC[4,6] * vecX_hat[6]) + (matC[4,7] * vecX_hat[7]) + (matC[4,8] * vecX_hat[8])
             + (matD[4,1] * vecU_applied[1]) + (matD[4,2] * vecU_applied[2]) + (matD[4,3] * vecU_applied[3]) + (matD[4,4] * vecU_applied[4]); (* Predicted output y_hat[4] *)
vecY_innov[4] := vecY_meas[4] - vecY_hat[4]; (* Observer innovation e[4] *)
vecY_hat[5] := (matC[5,1] * vecX_hat[1]) + (matC[5,2] * vecX_hat[2]) + (matC[5,3] * vecX_hat[3]) + (matC[5,4] * vecX_hat[4]) + (matC[5,5] * vecX_hat[5]) + (matC[5,6] * vecX_hat[6]) + (matC[5,7] * vecX_hat[7]) + (matC[5,8] * vecX_hat[8])
             + (matD[5,1] * vecU_applied[1]) + (matD[5,2] * vecU_applied[2]) + (matD[5,3] * vecU_applied[3]) + (matD[5,4] * vecU_applied[4]); (* Predicted output y_hat[5] *)
vecY_innov[5] := vecY_meas[5] - vecY_hat[5]; (* Observer innovation e[5] *)
vecY_hat[6] := (matC[6,1] * vecX_hat[1]) + (matC[6,2] * vecX_hat[2]) + (matC[6,3] * vecX_hat[3]) + (matC[6,4] * vecX_hat[4]) + (matC[6,5] * vecX_hat[5]) + (matC[6,6] * vecX_hat[6]) + (matC[6,7] * vecX_hat[7]) + (matC[6,8] * vecX_hat[8])
             + (matD[6,1] * vecU_applied[1]) + (matD[6,2] * vecU_applied[2]) + (matD[6,3] * vecU_applied[3]) + (matD[6,4] * vecU_applied[4]); (* Predicted output y_hat[6] *)
vecY_innov[6] := vecY_meas[6] - vecY_hat[6]; (* Observer innovation e[6] *)
vecY_hat[7] := (matC[7,1] * vecX_hat[1]) + (matC[7,2] * vecX_hat[2]) + (matC[7,3] * vecX_hat[3]) + (matC[7,4] * vecX_hat[4]) + (matC[7,5] * vecX_hat[5]) + (matC[7,6] * vecX_hat[6]) + (matC[7,7] * vecX_hat[7]) + (matC[7,8] * vecX_hat[8])
             + (matD[7,1] * vecU_applied[1]) + (matD[7,2] * vecU_applied[2]) + (matD[7,3] * vecU_applied[3]) + (matD[7,4] * vecU_applied[4]); (* Predicted output y_hat[7] *)
vecY_innov[7] := vecY_meas[7] - vecY_hat[7]; (* Observer innovation e[7] *)
vecY_hat[8] := (matC[8,1] * vecX_hat[1]) + (matC[8,2] * vecX_hat[2]) + (matC[8,3] * vecX_hat[3]) + (matC[8,4] * vecX_hat[4]) + (matC[8,5] * vecX_hat[5]) + (matC[8,6] * vecX_hat[6]) + (matC[8,7] * vecX_hat[7]) + (matC[8,8] * vecX_hat[8])
             + (matD[8,1] * vecU_applied[1]) + (matD[8,2] * vecU_applied[2]) + (matD[8,3] * vecU_applied[3]) + (matD[8,4] * vecU_applied[4]); (* Predicted output y_hat[8] *)
vecY_innov[8] := vecY_meas[8] - vecY_hat[8]; (* Observer innovation e[8] *)

(* --- Step 2.5: Explicit Unrolled State Propagation x[k+1] = A*x[k] + B*u[k] + L*e[k] --- *)
vecX_pred_k1[1] := (matA[1,1] * vecX_hat[1]) + (matA[1,2] * vecX_hat[2]) + (matA[1,3] * vecX_hat[3]) + (matA[1,4] * vecX_hat[4]) + (matA[1,5] * vecX_hat[5]) + (matA[1,6] * vecX_hat[6]) + (matA[1,7] * vecX_hat[7]) + (matA[1,8] * vecX_hat[8])
                 + (matB[1,1] * vecU_applied[1]) + (matB[1,2] * vecU_applied[2]) + (matB[1,3] * vecU_applied[3]) + (matB[1,4] * vecU_applied[4])
                 + (matL_Obs[1,1] * vecY_innov[1]) + (matL_Obs[1,2] * vecY_innov[2]) + (matL_Obs[1,3] * vecY_innov[3]) + (matL_Obs[1,4] * vecY_innov[4]) + (matL_Obs[1,5] * vecY_innov[5]) + (matL_Obs[1,6] * vecY_innov[6]) + (matL_Obs[1,7] * vecY_innov[7]) + (matL_Obs[1,8] * vecY_innov[8]); (* State update x[1] *)
vecX_pred_k1[2] := (matA[2,1] * vecX_hat[1]) + (matA[2,2] * vecX_hat[2]) + (matA[2,3] * vecX_hat[3]) + (matA[2,4] * vecX_hat[4]) + (matA[2,5] * vecX_hat[5]) + (matA[2,6] * vecX_hat[6]) + (matA[2,7] * vecX_hat[7]) + (matA[2,8] * vecX_hat[8])
                 + (matB[2,1] * vecU_applied[1]) + (matB[2,2] * vecU_applied[2]) + (matB[2,3] * vecU_applied[3]) + (matB[2,4] * vecU_applied[4])
                 + (matL_Obs[2,1] * vecY_innov[1]) + (matL_Obs[2,2] * vecY_innov[2]) + (matL_Obs[2,3] * vecY_innov[3]) + (matL_Obs[2,4] * vecY_innov[4]) + (matL_Obs[2,5] * vecY_innov[5]) + (matL_Obs[2,6] * vecY_innov[6]) + (matL_Obs[2,7] * vecY_innov[7]) + (matL_Obs[2,8] * vecY_innov[8]); (* State update x[2] *)
vecX_pred_k1[3] := (matA[3,1] * vecX_hat[1]) + (matA[3,2] * vecX_hat[2]) + (matA[3,3] * vecX_hat[3]) + (matA[3,4] * vecX_hat[4]) + (matA[3,5] * vecX_hat[5]) + (matA[3,6] * vecX_hat[6]) + (matA[3,7] * vecX_hat[7]) + (matA[3,8] * vecX_hat[8])
                 + (matB[3,1] * vecU_applied[1]) + (matB[3,2] * vecU_applied[2]) + (matB[3,3] * vecU_applied[3]) + (matB[3,4] * vecU_applied[4])
                 + (matL_Obs[3,1] * vecY_innov[1]) + (matL_Obs[3,2] * vecY_innov[2]) + (matL_Obs[3,3] * vecY_innov[3]) + (matL_Obs[3,4] * vecY_innov[4]) + (matL_Obs[3,5] * vecY_innov[5]) + (matL_Obs[3,6] * vecY_innov[6]) + (matL_Obs[3,7] * vecY_innov[7]) + (matL_Obs[3,8] * vecY_innov[8]); (* State update x[3] *)
vecX_pred_k1[4] := (matA[4,1] * vecX_hat[1]) + (matA[4,2] * vecX_hat[2]) + (matA[4,3] * vecX_hat[3]) + (matA[4,4] * vecX_hat[4]) + (matA[4,5] * vecX_hat[5]) + (matA[4,6] * vecX_hat[6]) + (matA[4,7] * vecX_hat[7]) + (matA[4,8] * vecX_hat[8])
                 + (matB[4,1] * vecU_applied[1]) + (matB[4,2] * vecU_applied[2]) + (matB[4,3] * vecU_applied[3]) + (matB[4,4] * vecU_applied[4])
                 + (matL_Obs[4,1] * vecY_innov[1]) + (matL_Obs[4,2] * vecY_innov[2]) + (matL_Obs[4,3] * vecY_innov[3]) + (matL_Obs[4,4] * vecY_innov[4]) + (matL_Obs[4,5] * vecY_innov[5]) + (matL_Obs[4,6] * vecY_innov[6]) + (matL_Obs[4,7] * vecY_innov[7]) + (matL_Obs[4,8] * vecY_innov[8]); (* State update x[4] *)
vecX_pred_k1[5] := (matA[5,1] * vecX_hat[1]) + (matA[5,2] * vecX_hat[2]) + (matA[5,3] * vecX_hat[3]) + (matA[5,4] * vecX_hat[4]) + (matA[5,5] * vecX_hat[5]) + (matA[5,6] * vecX_hat[6]) + (matA[5,7] * vecX_hat[7]) + (matA[5,8] * vecX_hat[8])
                 + (matB[5,1] * vecU_applied[1]) + (matB[5,2] * vecU_applied[2]) + (matB[5,3] * vecU_applied[3]) + (matB[5,4] * vecU_applied[4])
                 + (matL_Obs[5,1] * vecY_innov[1]) + (matL_Obs[5,2] * vecY_innov[2]) + (matL_Obs[5,3] * vecY_innov[3]) + (matL_Obs[5,4] * vecY_innov[4]) + (matL_Obs[5,5] * vecY_innov[5]) + (matL_Obs[5,6] * vecY_innov[6]) + (matL_Obs[5,7] * vecY_innov[7]) + (matL_Obs[5,8] * vecY_innov[8]); (* State update x[5] *)
vecX_pred_k1[6] := (matA[6,1] * vecX_hat[1]) + (matA[6,2] * vecX_hat[2]) + (matA[6,3] * vecX_hat[3]) + (matA[6,4] * vecX_hat[4]) + (matA[6,5] * vecX_hat[5]) + (matA[6,6] * vecX_hat[6]) + (matA[6,7] * vecX_hat[7]) + (matA[6,8] * vecX_hat[8])
                 + (matB[6,1] * vecU_applied[1]) + (matB[6,2] * vecU_applied[2]) + (matB[6,3] * vecU_applied[3]) + (matB[6,4] * vecU_applied[4])
                 + (matL_Obs[6,1] * vecY_innov[1]) + (matL_Obs[6,2] * vecY_innov[2]) + (matL_Obs[6,3] * vecY_innov[3]) + (matL_Obs[6,4] * vecY_innov[4]) + (matL_Obs[6,5] * vecY_innov[5]) + (matL_Obs[6,6] * vecY_innov[6]) + (matL_Obs[6,7] * vecY_innov[7]) + (matL_Obs[6,8] * vecY_innov[8]); (* State update x[6] *)
vecX_pred_k1[7] := (matA[7,1] * vecX_hat[1]) + (matA[7,2] * vecX_hat[2]) + (matA[7,3] * vecX_hat[3]) + (matA[7,4] * vecX_hat[4]) + (matA[7,5] * vecX_hat[5]) + (matA[7,6] * vecX_hat[6]) + (matA[7,7] * vecX_hat[7]) + (matA[7,8] * vecX_hat[8])
                 + (matB[7,1] * vecU_applied[1]) + (matB[7,2] * vecU_applied[2]) + (matB[7,3] * vecU_applied[3]) + (matB[7,4] * vecU_applied[4])
                 + (matL_Obs[7,1] * vecY_innov[1]) + (matL_Obs[7,2] * vecY_innov[2]) + (matL_Obs[7,3] * vecY_innov[3]) + (matL_Obs[7,4] * vecY_innov[4]) + (matL_Obs[7,5] * vecY_innov[5]) + (matL_Obs[7,6] * vecY_innov[6]) + (matL_Obs[7,7] * vecY_innov[7]) + (matL_Obs[7,8] * vecY_innov[8]); (* State update x[7] *)
vecX_pred_k1[8] := (matA[8,1] * vecX_hat[1]) + (matA[8,2] * vecX_hat[2]) + (matA[8,3] * vecX_hat[3]) + (matA[8,4] * vecX_hat[4]) + (matA[8,5] * vecX_hat[5]) + (matA[8,6] * vecX_hat[6]) + (matA[8,7] * vecX_hat[7]) + (matA[8,8] * vecX_hat[8])
                 + (matB[8,1] * vecU_applied[1]) + (matB[8,2] * vecU_applied[2]) + (matB[8,3] * vecU_applied[3]) + (matB[8,4] * vecU_applied[4])
                 + (matL_Obs[8,1] * vecY_innov[1]) + (matL_Obs[8,2] * vecY_innov[2]) + (matL_Obs[8,3] * vecY_innov[3]) + (matL_Obs[8,4] * vecY_innov[4]) + (matL_Obs[8,5] * vecY_innov[5]) + (matL_Obs[8,6] * vecY_innov[6]) + (matL_Obs[8,7] * vecY_innov[7]) + (matL_Obs[8,8] * vecY_innov[8]); (* State update x[8] *)

(* Commit Observer State Vector with Physical Bounds Guard *)
vecX_hat[1] := MAX(-15.0, MIN(140.0, vecX_pred_k1[1])); (* Clamp roller speed x[1] [km/h] *)
vecX_hat[2] := MAX(-15.0, MIN(140.0, vecX_pred_k1[2])); (* Clamp roller speed x[2] [km/h] *)
vecX_hat[3] := MAX(-15.0, MIN(140.0, vecX_pred_k1[3])); (* Clamp roller speed x[3] [km/h] *)
vecX_hat[4] := MAX(-15.0, MIN(140.0, vecX_pred_k1[4])); (* Clamp roller speed x[4] [km/h] *)
vecX_hat[5] := MAX(-50.0, MIN(50.0, vecX_pred_k1[5]));   (* Clamp chassis yaw skew [mrad] *)
vecX_hat[6] := MAX(-120.0, MIN(120.0, vecX_pred_k1[6])); (* Clamp chassis yaw rate [mrad/s] *)
vecX_hat[7] := MAX(-25.0, MIN(25.0, vecX_pred_k1[7]));   (* Clamp axle setback slip [mm] *)
vecX_hat[8] := MAX(-80.0, MIN(80.0, vecX_pred_k1[8]));   (* Clamp steering compliance torque [Nm] *)
rOut_ChassisSkewAngle_mrad := vecX_hat[5]; (* Publish observer chassis skew [mrad] *)

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8 HORIZON)            *)
(*          Unrolled Forward Rollout, Adjoint Co-State Backprop,              *)
(*          Projected Gradient Descent (PGD) & Actuator Slew-Rate Clamping    *)
(* ============================================================================ *)

(* --- Step 3.1: Update Dynamic Reference Vector vecX_ref[1..8] --- *)
vecX_ref[1] := rDynoRampTarget_kmh; (* FL roller speed setpoint [km/h] *)
vecX_ref[2] := rDynoRampTarget_kmh; (* FR roller speed setpoint [km/h] *)
vecX_ref[3] := rDynoRampTarget_kmh; (* RL roller speed setpoint [km/h] *)
vecX_ref[4] := rDynoRampTarget_kmh; (* RR roller speed setpoint [km/h] *)
vecX_ref[5] := 0.0;                 (* Zero chassis yaw skew target [mrad] *)
vecX_ref[6] := 0.0;                 (* Zero chassis yaw skew rate target [mrad/s] *)
vecX_ref[7] := 0.0;                 (* Zero axle setback slip target [mm] *)
vecX_ref[8] := 0.0;                 (* Zero steering compliance torque target [Nm] *)

(* Warm-Start Horizon Control Trajectory mpcU[0..7, 1..4] via Horizon Shift *)
mpcU[0,1] := mpcU[1,1]; (* Warm-start shift u[0,1] [Nm] *)
mpcU[0,2] := mpcU[1,2]; (* Warm-start shift u[0,2] [Nm] *)
mpcU[0,3] := mpcU[1,3]; (* Warm-start shift u[0,3] [Nm] *)
mpcU[0,4] := mpcU[1,4]; (* Warm-start shift u[0,4] [Nm] *)
mpcU[1,1] := mpcU[2,1]; (* Warm-start shift u[1,1] [Nm] *)
mpcU[1,2] := mpcU[2,2]; (* Warm-start shift u[1,2] [Nm] *)
mpcU[1,3] := mpcU[2,3]; (* Warm-start shift u[1,3] [Nm] *)
mpcU[1,4] := mpcU[2,4]; (* Warm-start shift u[1,4] [Nm] *)
mpcU[2,1] := mpcU[3,1]; (* Warm-start shift u[2,1] [Nm] *)
mpcU[2,2] := mpcU[3,2]; (* Warm-start shift u[2,2] [Nm] *)
mpcU[2,3] := mpcU[3,3]; (* Warm-start shift u[2,3] [Nm] *)
mpcU[2,4] := mpcU[3,4]; (* Warm-start shift u[2,4] [Nm] *)
mpcU[3,1] := mpcU[4,1]; (* Warm-start shift u[3,1] [Nm] *)
mpcU[3,2] := mpcU[4,2]; (* Warm-start shift u[3,2] [Nm] *)
mpcU[3,3] := mpcU[4,3]; (* Warm-start shift u[3,3] [Nm] *)
mpcU[3,4] := mpcU[4,4]; (* Warm-start shift u[3,4] [Nm] *)
mpcU[4,1] := mpcU[5,1]; (* Warm-start shift u[4,1] [Nm] *)
mpcU[4,2] := mpcU[5,2]; (* Warm-start shift u[4,2] [Nm] *)
mpcU[4,3] := mpcU[5,3]; (* Warm-start shift u[4,3] [Nm] *)
mpcU[4,4] := mpcU[5,4]; (* Warm-start shift u[4,4] [Nm] *)
mpcU[5,1] := mpcU[6,1]; (* Warm-start shift u[5,1] [Nm] *)
mpcU[5,2] := mpcU[6,2]; (* Warm-start shift u[5,2] [Nm] *)
mpcU[5,3] := mpcU[6,3]; (* Warm-start shift u[5,3] [Nm] *)
mpcU[5,4] := mpcU[6,4]; (* Warm-start shift u[5,4] [Nm] *)
mpcU[6,1] := mpcU[7,1]; (* Warm-start shift u[6,1] [Nm] *)
mpcU[6,2] := mpcU[7,2]; (* Warm-start shift u[6,2] [Nm] *)
mpcU[6,3] := mpcU[7,3]; (* Warm-start shift u[6,3] [Nm] *)
mpcU[6,4] := mpcU[7,4]; (* Warm-start shift u[6,4] [Nm] *)
mpcU[7,1] := mpcU[6,1]; (* Terminal warm-start copy u[7,1] [Nm] *)
mpcU[7,2] := mpcU[6,2]; (* Terminal warm-start copy u[7,2] [Nm] *)
mpcU[7,3] := mpcU[6,3]; (* Terminal warm-start copy u[7,3] [Nm] *)
mpcU[7,4] := mpcU[6,4]; (* Terminal warm-start copy u[7,4] [Nm] *)

(* Anchor Initial Horizon State mpcX[0, 1..8] to Observer State vecX_hat *)
mpcX[0,1] := vecX_hat[1];
mpcX[0,2] := vecX_hat[2];
mpcX[0,3] := vecX_hat[3];
mpcX[0,4] := vecX_hat[4];
mpcX[0,5] := vecX_hat[5];
mpcX[0,6] := vecX_hat[6];
mpcX[0,7] := vecX_hat[7];
mpcX[0,8] := vecX_hat[8];

IF bCmd_DynoServoEnable AND bSafetyChainHealthy AND (NOT bOut_SafeTorqueOff_STO) THEN
    (* ====================================================================== *)
    (* MPC PGD ITERATION 1 OF 2 (EXPLICIT UNROLLED N=8 HORIZON)              *)
    (* ====================================================================== *)
    (* Forward State Trajectory Rollout k = 0..7 *)
    (* Horizon Step k = 0 -> 1 *)
    mpcX[1,1] := (matA[1,1] * mpcX[0,1]) + (matA[1,2] * mpcX[0,2]) + (matA[1,3] * mpcX[0,3]) + (matA[1,4] * mpcX[0,4]) + (matA[1,5] * mpcX[0,5]) + (matA[1,6] * mpcX[0,6]) + (matA[1,7] * mpcX[0,7]) + (matA[1,8] * mpcX[0,8])
                 + (matB[1,1] * mpcU[0,1]) + (matB[1,2] * mpcU[0,2]) + (matB[1,3] * mpcU[0,3]) + (matB[1,4] * mpcU[0,4]);
    mpcX[1,2] := (matA[2,1] * mpcX[0,1]) + (matA[2,2] * mpcX[0,2]) + (matA[2,3] * mpcX[0,3]) + (matA[2,4] * mpcX[0,4]) + (matA[2,5] * mpcX[0,5]) + (matA[2,6] * mpcX[0,6]) + (matA[2,7] * mpcX[0,7]) + (matA[2,8] * mpcX[0,8])
                 + (matB[2,1] * mpcU[0,1]) + (matB[2,2] * mpcU[0,2]) + (matB[2,3] * mpcU[0,3]) + (matB[2,4] * mpcU[0,4]);
    mpcX[1,3] := (matA[3,1] * mpcX[0,1]) + (matA[3,2] * mpcX[0,2]) + (matA[3,3] * mpcX[0,3]) + (matA[3,4] * mpcX[0,4]) + (matA[3,5] * mpcX[0,5]) + (matA[3,6] * mpcX[0,6]) + (matA[3,7] * mpcX[0,7]) + (matA[3,8] * mpcX[0,8])
                 + (matB[3,1] * mpcU[0,1]) + (matB[3,2] * mpcU[0,2]) + (matB[3,3] * mpcU[0,3]) + (matB[3,4] * mpcU[0,4]);
    mpcX[1,4] := (matA[4,1] * mpcX[0,1]) + (matA[4,2] * mpcX[0,2]) + (matA[4,3] * mpcX[0,3]) + (matA[4,4] * mpcX[0,4]) + (matA[4,5] * mpcX[0,5]) + (matA[4,6] * mpcX[0,6]) + (matA[4,7] * mpcX[0,7]) + (matA[4,8] * mpcX[0,8])
                 + (matB[4,1] * mpcU[0,1]) + (matB[4,2] * mpcU[0,2]) + (matB[4,3] * mpcU[0,3]) + (matB[4,4] * mpcU[0,4]);
    mpcX[1,5] := (matA[5,1] * mpcX[0,1]) + (matA[5,2] * mpcX[0,2]) + (matA[5,3] * mpcX[0,3]) + (matA[5,4] * mpcX[0,4]) + (matA[5,5] * mpcX[0,5]) + (matA[5,6] * mpcX[0,6]) + (matA[5,7] * mpcX[0,7]) + (matA[5,8] * mpcX[0,8])
                 + (matB[5,1] * mpcU[0,1]) + (matB[5,2] * mpcU[0,2]) + (matB[5,3] * mpcU[0,3]) + (matB[5,4] * mpcU[0,4]);
    mpcX[1,6] := (matA[6,1] * mpcX[0,1]) + (matA[6,2] * mpcX[0,2]) + (matA[6,3] * mpcX[0,3]) + (matA[6,4] * mpcX[0,4]) + (matA[6,5] * mpcX[0,5]) + (matA[6,6] * mpcX[0,6]) + (matA[6,7] * mpcX[0,7]) + (matA[6,8] * mpcX[0,8])
                 + (matB[6,1] * mpcU[0,1]) + (matB[6,2] * mpcU[0,2]) + (matB[6,3] * mpcU[0,3]) + (matB[6,4] * mpcU[0,4]);
    mpcX[1,7] := (matA[7,1] * mpcX[0,1]) + (matA[7,2] * mpcX[0,2]) + (matA[7,3] * mpcX[0,3]) + (matA[7,4] * mpcX[0,4]) + (matA[7,5] * mpcX[0,5]) + (matA[7,6] * mpcX[0,6]) + (matA[7,7] * mpcX[0,7]) + (matA[7,8] * mpcX[0,8])
                 + (matB[7,1] * mpcU[0,1]) + (matB[7,2] * mpcU[0,2]) + (matB[7,3] * mpcU[0,3]) + (matB[7,4] * mpcU[0,4]);
    mpcX[1,8] := (matA[8,1] * mpcX[0,1]) + (matA[8,2] * mpcX[0,2]) + (matA[8,3] * mpcX[0,3]) + (matA[8,4] * mpcX[0,4]) + (matA[8,5] * mpcX[0,5]) + (matA[8,6] * mpcX[0,6]) + (matA[8,7] * mpcX[0,7]) + (matA[8,8] * mpcX[0,8])
                 + (matB[8,1] * mpcU[0,1]) + (matB[8,2] * mpcU[0,2]) + (matB[8,3] * mpcU[0,3]) + (matB[8,4] * mpcU[0,4]);
    (* Horizon Step k = 1 -> 2 *)
    mpcX[2,1] := (matA[1,1] * mpcX[1,1]) + (matA[1,2] * mpcX[1,2]) + (matA[1,3] * mpcX[1,3]) + (matA[1,4] * mpcX[1,4]) + (matA[1,5] * mpcX[1,5]) + (matA[1,6] * mpcX[1,6]) + (matA[1,7] * mpcX[1,7]) + (matA[1,8] * mpcX[1,8])
                 + (matB[1,1] * mpcU[1,1]) + (matB[1,2] * mpcU[1,2]) + (matB[1,3] * mpcU[1,3]) + (matB[1,4] * mpcU[1,4]);
    mpcX[2,2] := (matA[2,1] * mpcX[1,1]) + (matA[2,2] * mpcX[1,2]) + (matA[2,3] * mpcX[1,3]) + (matA[2,4] * mpcX[1,4]) + (matA[2,5] * mpcX[1,5]) + (matA[2,6] * mpcX[1,6]) + (matA[2,7] * mpcX[1,7]) + (matA[2,8] * mpcX[1,8])
                 + (matB[2,1] * mpcU[1,1]) + (matB[2,2] * mpcU[1,2]) + (matB[2,3] * mpcU[1,3]) + (matB[2,4] * mpcU[1,4]);
    mpcX[2,3] := (matA[3,1] * mpcX[1,1]) + (matA[3,2] * mpcX[1,2]) + (matA[3,3] * mpcX[1,3]) + (matA[3,4] * mpcX[1,4]) + (matA[3,5] * mpcX[1,5]) + (matA[3,6] * mpcX[1,6]) + (matA[3,7] * mpcX[1,7]) + (matA[3,8] * mpcX[1,8])
                 + (matB[3,1] * mpcU[1,1]) + (matB[3,2] * mpcU[1,2]) + (matB[3,3] * mpcU[1,3]) + (matB[3,4] * mpcU[1,4]);
    mpcX[2,4] := (matA[4,1] * mpcX[1,1]) + (matA[4,2] * mpcX[1,2]) + (matA[4,3] * mpcX[1,3]) + (matA[4,4] * mpcX[1,4]) + (matA[4,5] * mpcX[1,5]) + (matA[4,6] * mpcX[1,6]) + (matA[4,7] * mpcX[1,7]) + (matA[4,8] * mpcX[1,8])
                 + (matB[4,1] * mpcU[1,1]) + (matB[4,2] * mpcU[1,2]) + (matB[4,3] * mpcU[1,3]) + (matB[4,4] * mpcU[1,4]);
    mpcX[2,5] := (matA[5,1] * mpcX[1,1]) + (matA[5,2] * mpcX[1,2]) + (matA[5,3] * mpcX[1,3]) + (matA[5,4] * mpcX[1,4]) + (matA[5,5] * mpcX[1,5]) + (matA[5,6] * mpcX[1,6]) + (matA[5,7] * mpcX[1,7]) + (matA[5,8] * mpcX[1,8])
                 + (matB[5,1] * mpcU[1,1]) + (matB[5,2] * mpcU[1,2]) + (matB[5,3] * mpcU[1,3]) + (matB[5,4] * mpcU[1,4]);
    mpcX[2,6] := (matA[6,1] * mpcX[1,1]) + (matA[6,2] * mpcX[1,2]) + (matA[6,3] * mpcX[1,3]) + (matA[6,4] * mpcX[1,4]) + (matA[6,5] * mpcX[1,5]) + (matA[6,6] * mpcX[1,6]) + (matA[6,7] * mpcX[1,7]) + (matA[6,8] * mpcX[1,8])
                 + (matB[6,1] * mpcU[1,1]) + (matB[6,2] * mpcU[1,2]) + (matB[6,3] * mpcU[1,3]) + (matB[6,4] * mpcU[1,4]);
    mpcX[2,7] := (matA[7,1] * mpcX[1,1]) + (matA[7,2] * mpcX[1,2]) + (matA[7,3] * mpcX[1,3]) + (matA[7,4] * mpcX[1,4]) + (matA[7,5] * mpcX[1,5]) + (matA[7,6] * mpcX[1,6]) + (matA[7,7] * mpcX[1,7]) + (matA[7,8] * mpcX[1,8])
                 + (matB[7,1] * mpcU[1,1]) + (matB[7,2] * mpcU[1,2]) + (matB[7,3] * mpcU[1,3]) + (matB[7,4] * mpcU[1,4]);
    mpcX[2,8] := (matA[8,1] * mpcX[1,1]) + (matA[8,2] * mpcX[1,2]) + (matA[8,3] * mpcX[1,3]) + (matA[8,4] * mpcX[1,4]) + (matA[8,5] * mpcX[1,5]) + (matA[8,6] * mpcX[1,6]) + (matA[8,7] * mpcX[1,7]) + (matA[8,8] * mpcX[1,8])
                 + (matB[8,1] * mpcU[1,1]) + (matB[8,2] * mpcU[1,2]) + (matB[8,3] * mpcU[1,3]) + (matB[8,4] * mpcU[1,4]);
    (* Horizon Step k = 2 -> 3 *)
    mpcX[3,1] := (matA[1,1] * mpcX[2,1]) + (matA[1,2] * mpcX[2,2]) + (matA[1,3] * mpcX[2,3]) + (matA[1,4] * mpcX[2,4]) + (matA[1,5] * mpcX[2,5]) + (matA[1,6] * mpcX[2,6]) + (matA[1,7] * mpcX[2,7]) + (matA[1,8] * mpcX[2,8])
                 + (matB[1,1] * mpcU[2,1]) + (matB[1,2] * mpcU[2,2]) + (matB[1,3] * mpcU[2,3]) + (matB[1,4] * mpcU[2,4]);
    mpcX[3,2] := (matA[2,1] * mpcX[2,1]) + (matA[2,2] * mpcX[2,2]) + (matA[2,3] * mpcX[2,3]) + (matA[2,4] * mpcX[2,4]) + (matA[2,5] * mpcX[2,5]) + (matA[2,6] * mpcX[2,6]) + (matA[2,7] * mpcX[2,7]) + (matA[2,8] * mpcX[2,8])
                 + (matB[2,1] * mpcU[2,1]) + (matB[2,2] * mpcU[2,2]) + (matB[2,3] * mpcU[2,3]) + (matB[2,4] * mpcU[2,4]);
    mpcX[3,3] := (matA[3,1] * mpcX[2,1]) + (matA[3,2] * mpcX[2,2]) + (matA[3,3] * mpcX[2,3]) + (matA[3,4] * mpcX[2,4]) + (matA[3,5] * mpcX[2,5]) + (matA[3,6] * mpcX[2,6]) + (matA[3,7] * mpcX[2,7]) + (matA[3,8] * mpcX[2,8])
                 + (matB[3,1] * mpcU[2,1]) + (matB[3,2] * mpcU[2,2]) + (matB[3,3] * mpcU[2,3]) + (matB[3,4] * mpcU[2,4]);
    mpcX[3,4] := (matA[4,1] * mpcX[2,1]) + (matA[4,2] * mpcX[2,2]) + (matA[4,3] * mpcX[2,3]) + (matA[4,4] * mpcX[2,4]) + (matA[4,5] * mpcX[2,5]) + (matA[4,6] * mpcX[2,6]) + (matA[4,7] * mpcX[2,7]) + (matA[4,8] * mpcX[2,8])
                 + (matB[4,1] * mpcU[2,1]) + (matB[4,2] * mpcU[2,2]) + (matB[4,3] * mpcU[2,3]) + (matB[4,4] * mpcU[2,4]);
    mpcX[3,5] := (matA[5,1] * mpcX[2,1]) + (matA[5,2] * mpcX[2,2]) + (matA[5,3] * mpcX[2,3]) + (matA[5,4] * mpcX[2,4]) + (matA[5,5] * mpcX[2,5]) + (matA[5,6] * mpcX[2,6]) + (matA[5,7] * mpcX[2,7]) + (matA[5,8] * mpcX[2,8])
                 + (matB[5,1] * mpcU[2,1]) + (matB[5,2] * mpcU[2,2]) + (matB[5,3] * mpcU[2,3]) + (matB[5,4] * mpcU[2,4]);
    mpcX[3,6] := (matA[6,1] * mpcX[2,1]) + (matA[6,2] * mpcX[2,2]) + (matA[6,3] * mpcX[2,3]) + (matA[6,4] * mpcX[2,4]) + (matA[6,5] * mpcX[2,5]) + (matA[6,6] * mpcX[2,6]) + (matA[6,7] * mpcX[2,7]) + (matA[6,8] * mpcX[2,8])
                 + (matB[6,1] * mpcU[2,1]) + (matB[6,2] * mpcU[2,2]) + (matB[6,3] * mpcU[2,3]) + (matB[6,4] * mpcU[2,4]);
    mpcX[3,7] := (matA[7,1] * mpcX[2,1]) + (matA[7,2] * mpcX[2,2]) + (matA[7,3] * mpcX[2,3]) + (matA[7,4] * mpcX[2,4]) + (matA[7,5] * mpcX[2,5]) + (matA[7,6] * mpcX[2,6]) + (matA[7,7] * mpcX[2,7]) + (matA[7,8] * mpcX[2,8])
                 + (matB[7,1] * mpcU[2,1]) + (matB[7,2] * mpcU[2,2]) + (matB[7,3] * mpcU[2,3]) + (matB[7,4] * mpcU[2,4]);
    mpcX[3,8] := (matA[8,1] * mpcX[2,1]) + (matA[8,2] * mpcX[2,2]) + (matA[8,3] * mpcX[2,3]) + (matA[8,4] * mpcX[2,4]) + (matA[8,5] * mpcX[2,5]) + (matA[8,6] * mpcX[2,6]) + (matA[8,7] * mpcX[2,7]) + (matA[8,8] * mpcX[2,8])
                 + (matB[8,1] * mpcU[2,1]) + (matB[8,2] * mpcU[2,2]) + (matB[8,3] * mpcU[2,3]) + (matB[8,4] * mpcU[2,4]);
    (* Horizon Step k = 3 -> 4 *)
    mpcX[4,1] := (matA[1,1] * mpcX[3,1]) + (matA[1,2] * mpcX[3,2]) + (matA[1,3] * mpcX[3,3]) + (matA[1,4] * mpcX[3,4]) + (matA[1,5] * mpcX[3,5]) + (matA[1,6] * mpcX[3,6]) + (matA[1,7] * mpcX[3,7]) + (matA[1,8] * mpcX[3,8])
                 + (matB[1,1] * mpcU[3,1]) + (matB[1,2] * mpcU[3,2]) + (matB[1,3] * mpcU[3,3]) + (matB[1,4] * mpcU[3,4]);
    mpcX[4,2] := (matA[2,1] * mpcX[3,1]) + (matA[2,2] * mpcX[3,2]) + (matA[2,3] * mpcX[3,3]) + (matA[2,4] * mpcX[3,4]) + (matA[2,5] * mpcX[3,5]) + (matA[2,6] * mpcX[3,6]) + (matA[2,7] * mpcX[3,7]) + (matA[2,8] * mpcX[3,8])
                 + (matB[2,1] * mpcU[3,1]) + (matB[2,2] * mpcU[3,2]) + (matB[2,3] * mpcU[3,3]) + (matB[2,4] * mpcU[3,4]);
    mpcX[4,3] := (matA[3,1] * mpcX[3,1]) + (matA[3,2] * mpcX[3,2]) + (matA[3,3] * mpcX[3,3]) + (matA[3,4] * mpcX[3,4]) + (matA[3,5] * mpcX[3,5]) + (matA[3,6] * mpcX[3,6]) + (matA[3,7] * mpcX[3,7]) + (matA[3,8] * mpcX[3,8])
                 + (matB[3,1] * mpcU[3,1]) + (matB[3,2] * mpcU[3,2]) + (matB[3,3] * mpcU[3,3]) + (matB[3,4] * mpcU[3,4]);
    mpcX[4,4] := (matA[4,1] * mpcX[3,1]) + (matA[4,2] * mpcX[3,2]) + (matA[4,3] * mpcX[3,3]) + (matA[4,4] * mpcX[3,4]) + (matA[4,5] * mpcX[3,5]) + (matA[4,6] * mpcX[3,6]) + (matA[4,7] * mpcX[3,7]) + (matA[4,8] * mpcX[3,8])
                 + (matB[4,1] * mpcU[3,1]) + (matB[4,2] * mpcU[3,2]) + (matB[4,3] * mpcU[3,3]) + (matB[4,4] * mpcU[3,4]);
    mpcX[4,5] := (matA[5,1] * mpcX[3,1]) + (matA[5,2] * mpcX[3,2]) + (matA[5,3] * mpcX[3,3]) + (matA[5,4] * mpcX[3,4]) + (matA[5,5] * mpcX[3,5]) + (matA[5,6] * mpcX[3,6]) + (matA[5,7] * mpcX[3,7]) + (matA[5,8] * mpcX[3,8])
                 + (matB[5,1] * mpcU[3,1]) + (matB[5,2] * mpcU[3,2]) + (matB[5,3] * mpcU[3,3]) + (matB[5,4] * mpcU[3,4]);
    mpcX[4,6] := (matA[6,1] * mpcX[3,1]) + (matA[6,2] * mpcX[3,2]) + (matA[6,3] * mpcX[3,3]) + (matA[6,4] * mpcX[3,4]) + (matA[6,5] * mpcX[3,5]) + (matA[6,6] * mpcX[3,6]) + (matA[6,7] * mpcX[3,7]) + (matA[6,8] * mpcX[3,8])
                 + (matB[6,1] * mpcU[3,1]) + (matB[6,2] * mpcU[3,2]) + (matB[6,3] * mpcU[3,3]) + (matB[6,4] * mpcU[3,4]);
    mpcX[4,7] := (matA[7,1] * mpcX[3,1]) + (matA[7,2] * mpcX[3,2]) + (matA[7,3] * mpcX[3,3]) + (matA[7,4] * mpcX[3,4]) + (matA[7,5] * mpcX[3,5]) + (matA[7,6] * mpcX[3,6]) + (matA[7,7] * mpcX[3,7]) + (matA[7,8] * mpcX[3,8])
                 + (matB[7,1] * mpcU[3,1]) + (matB[7,2] * mpcU[3,2]) + (matB[7,3] * mpcU[3,3]) + (matB[7,4] * mpcU[3,4]);
    mpcX[4,8] := (matA[8,1] * mpcX[3,1]) + (matA[8,2] * mpcX[3,2]) + (matA[8,3] * mpcX[3,3]) + (matA[8,4] * mpcX[3,4]) + (matA[8,5] * mpcX[3,5]) + (matA[8,6] * mpcX[3,6]) + (matA[8,7] * mpcX[3,7]) + (matA[8,8] * mpcX[3,8])
                 + (matB[8,1] * mpcU[3,1]) + (matB[8,2] * mpcU[3,2]) + (matB[8,3] * mpcU[3,3]) + (matB[8,4] * mpcU[3,4]);
    (* Horizon Step k = 4 -> 5 *)
    mpcX[5,1] := (matA[1,1] * mpcX[4,1]) + (matA[1,2] * mpcX[4,2]) + (matA[1,3] * mpcX[4,3]) + (matA[1,4] * mpcX[4,4]) + (matA[1,5] * mpcX[4,5]) + (matA[1,6] * mpcX[4,6]) + (matA[1,7] * mpcX[4,7]) + (matA[1,8] * mpcX[4,8])
                 + (matB[1,1] * mpcU[4,1]) + (matB[1,2] * mpcU[4,2]) + (matB[1,3] * mpcU[4,3]) + (matB[1,4] * mpcU[4,4]);
    mpcX[5,2] := (matA[2,1] * mpcX[4,1]) + (matA[2,2] * mpcX[4,2]) + (matA[2,3] * mpcX[4,3]) + (matA[2,4] * mpcX[4,4]) + (matA[2,5] * mpcX[4,5]) + (matA[2,6] * mpcX[4,6]) + (matA[2,7] * mpcX[4,7]) + (matA[2,8] * mpcX[4,8])
                 + (matB[2,1] * mpcU[4,1]) + (matB[2,2] * mpcU[4,2]) + (matB[2,3] * mpcU[4,3]) + (matB[2,4] * mpcU[4,4]);
    mpcX[5,3] := (matA[3,1] * mpcX[4,1]) + (matA[3,2] * mpcX[4,2]) + (matA[3,3] * mpcX[4,3]) + (matA[3,4] * mpcX[4,4]) + (matA[3,5] * mpcX[4,5]) + (matA[3,6] * mpcX[4,6]) + (matA[3,7] * mpcX[4,7]) + (matA[3,8] * mpcX[4,8])
                 + (matB[3,1] * mpcU[4,1]) + (matB[3,2] * mpcU[4,2]) + (matB[3,3] * mpcU[4,3]) + (matB[3,4] * mpcU[4,4]);
    mpcX[5,4] := (matA[4,1] * mpcX[4,1]) + (matA[4,2] * mpcX[4,2]) + (matA[4,3] * mpcX[4,3]) + (matA[4,4] * mpcX[4,4]) + (matA[4,5] * mpcX[4,5]) + (matA[4,6] * mpcX[4,6]) + (matA[4,7] * mpcX[4,7]) + (matA[4,8] * mpcX[4,8])
                 + (matB[4,1] * mpcU[4,1]) + (matB[4,2] * mpcU[4,2]) + (matB[4,3] * mpcU[4,3]) + (matB[4,4] * mpcU[4,4]);
    mpcX[5,5] := (matA[5,1] * mpcX[4,1]) + (matA[5,2] * mpcX[4,2]) + (matA[5,3] * mpcX[4,3]) + (matA[5,4] * mpcX[4,4]) + (matA[5,5] * mpcX[4,5]) + (matA[5,6] * mpcX[4,6]) + (matA[5,7] * mpcX[4,7]) + (matA[5,8] * mpcX[4,8])
                 + (matB[5,1] * mpcU[4,1]) + (matB[5,2] * mpcU[4,2]) + (matB[5,3] * mpcU[4,3]) + (matB[5,4] * mpcU[4,4]);
    mpcX[5,6] := (matA[6,1] * mpcX[4,1]) + (matA[6,2] * mpcX[4,2]) + (matA[6,3] * mpcX[4,3]) + (matA[6,4] * mpcX[4,4]) + (matA[6,5] * mpcX[4,5]) + (matA[6,6] * mpcX[4,6]) + (matA[6,7] * mpcX[4,7]) + (matA[6,8] * mpcX[4,8])
                 + (matB[6,1] * mpcU[4,1]) + (matB[6,2] * mpcU[4,2]) + (matB[6,3] * mpcU[4,3]) + (matB[6,4] * mpcU[4,4]);
    mpcX[5,7] := (matA[7,1] * mpcX[4,1]) + (matA[7,2] * mpcX[4,2]) + (matA[7,3] * mpcX[4,3]) + (matA[7,4] * mpcX[4,4]) + (matA[7,5] * mpcX[4,5]) + (matA[7,6] * mpcX[4,6]) + (matA[7,7] * mpcX[4,7]) + (matA[7,8] * mpcX[4,8])
                 + (matB[7,1] * mpcU[4,1]) + (matB[7,2] * mpcU[4,2]) + (matB[7,3] * mpcU[4,3]) + (matB[7,4] * mpcU[4,4]);
    mpcX[5,8] := (matA[8,1] * mpcX[4,1]) + (matA[8,2] * mpcX[4,2]) + (matA[8,3] * mpcX[4,3]) + (matA[8,4] * mpcX[4,4]) + (matA[8,5] * mpcX[4,5]) + (matA[8,6] * mpcX[4,6]) + (matA[8,7] * mpcX[4,7]) + (matA[8,8] * mpcX[4,8])
                 + (matB[8,1] * mpcU[4,1]) + (matB[8,2] * mpcU[4,2]) + (matB[8,3] * mpcU[4,3]) + (matB[8,4] * mpcU[4,4]);
    (* Horizon Step k = 5 -> 6 *)
    mpcX[6,1] := (matA[1,1] * mpcX[5,1]) + (matA[1,2] * mpcX[5,2]) + (matA[1,3] * mpcX[5,3]) + (matA[1,4] * mpcX[5,4]) + (matA[1,5] * mpcX[5,5]) + (matA[1,6] * mpcX[5,6]) + (matA[1,7] * mpcX[5,7]) + (matA[1,8] * mpcX[5,8])
                 + (matB[1,1] * mpcU[5,1]) + (matB[1,2] * mpcU[5,2]) + (matB[1,3] * mpcU[5,3]) + (matB[1,4] * mpcU[5,4]);
    mpcX[6,2] := (matA[2,1] * mpcX[5,1]) + (matA[2,2] * mpcX[5,2]) + (matA[2,3] * mpcX[5,3]) + (matA[2,4] * mpcX[5,4]) + (matA[2,5] * mpcX[5,5]) + (matA[2,6] * mpcX[5,6]) + (matA[2,7] * mpcX[5,7]) + (matA[2,8] * mpcX[5,8])
                 + (matB[2,1] * mpcU[5,1]) + (matB[2,2] * mpcU[5,2]) + (matB[2,3] * mpcU[5,3]) + (matB[2,4] * mpcU[5,4]);
    mpcX[6,3] := (matA[3,1] * mpcX[5,1]) + (matA[3,2] * mpcX[5,2]) + (matA[3,3] * mpcX[5,3]) + (matA[3,4] * mpcX[5,4]) + (matA[3,5] * mpcX[5,5]) + (matA[3,6] * mpcX[5,6]) + (matA[3,7] * mpcX[5,7]) + (matA[3,8] * mpcX[5,8])
                 + (matB[3,1] * mpcU[5,1]) + (matB[3,2] * mpcU[5,2]) + (matB[3,3] * mpcU[5,3]) + (matB[3,4] * mpcU[5,4]);
    mpcX[6,4] := (matA[4,1] * mpcX[5,1]) + (matA[4,2] * mpcX[5,2]) + (matA[4,3] * mpcX[5,3]) + (matA[4,4] * mpcX[5,4]) + (matA[4,5] * mpcX[5,5]) + (matA[4,6] * mpcX[5,6]) + (matA[4,7] * mpcX[5,7]) + (matA[4,8] * mpcX[5,8])
                 + (matB[4,1] * mpcU[5,1]) + (matB[4,2] * mpcU[5,2]) + (matB[4,3] * mpcU[5,3]) + (matB[4,4] * mpcU[5,4]);
    mpcX[6,5] := (matA[5,1] * mpcX[5,1]) + (matA[5,2] * mpcX[5,2]) + (matA[5,3] * mpcX[5,3]) + (matA[5,4] * mpcX[5,4]) + (matA[5,5] * mpcX[5,5]) + (matA[5,6] * mpcX[5,6]) + (matA[5,7] * mpcX[5,7]) + (matA[5,8] * mpcX[5,8])
                 + (matB[5,1] * mpcU[5,1]) + (matB[5,2] * mpcU[5,2]) + (matB[5,3] * mpcU[5,3]) + (matB[5,4] * mpcU[5,4]);
    mpcX[6,6] := (matA[6,1] * mpcX[5,1]) + (matA[6,2] * mpcX[5,2]) + (matA[6,3] * mpcX[5,3]) + (matA[6,4] * mpcX[5,4]) + (matA[6,5] * mpcX[5,5]) + (matA[6,6] * mpcX[5,6]) + (matA[6,7] * mpcX[5,7]) + (matA[6,8] * mpcX[5,8])
                 + (matB[6,1] * mpcU[5,1]) + (matB[6,2] * mpcU[5,2]) + (matB[6,3] * mpcU[5,3]) + (matB[6,4] * mpcU[5,4]);
    mpcX[6,7] := (matA[7,1] * mpcX[5,1]) + (matA[7,2] * mpcX[5,2]) + (matA[7,3] * mpcX[5,3]) + (matA[7,4] * mpcX[5,4]) + (matA[7,5] * mpcX[5,5]) + (matA[7,6] * mpcX[5,6]) + (matA[7,7] * mpcX[5,7]) + (matA[7,8] * mpcX[5,8])
                 + (matB[7,1] * mpcU[5,1]) + (matB[7,2] * mpcU[5,2]) + (matB[7,3] * mpcU[5,3]) + (matB[7,4] * mpcU[5,4]);
    mpcX[6,8] := (matA[8,1] * mpcX[5,1]) + (matA[8,2] * mpcX[5,2]) + (matA[8,3] * mpcX[5,3]) + (matA[8,4] * mpcX[5,4]) + (matA[8,5] * mpcX[5,5]) + (matA[8,6] * mpcX[5,6]) + (matA[8,7] * mpcX[5,7]) + (matA[8,8] * mpcX[5,8])
                 + (matB[8,1] * mpcU[5,1]) + (matB[8,2] * mpcU[5,2]) + (matB[8,3] * mpcU[5,3]) + (matB[8,4] * mpcU[5,4]);
    (* Horizon Step k = 6 -> 7 *)
    mpcX[7,1] := (matA[1,1] * mpcX[6,1]) + (matA[1,2] * mpcX[6,2]) + (matA[1,3] * mpcX[6,3]) + (matA[1,4] * mpcX[6,4]) + (matA[1,5] * mpcX[6,5]) + (matA[1,6] * mpcX[6,6]) + (matA[1,7] * mpcX[6,7]) + (matA[1,8] * mpcX[6,8])
                 + (matB[1,1] * mpcU[6,1]) + (matB[1,2] * mpcU[6,2]) + (matB[1,3] * mpcU[6,3]) + (matB[1,4] * mpcU[6,4]);
    mpcX[7,2] := (matA[2,1] * mpcX[6,1]) + (matA[2,2] * mpcX[6,2]) + (matA[2,3] * mpcX[6,3]) + (matA[2,4] * mpcX[6,4]) + (matA[2,5] * mpcX[6,5]) + (matA[2,6] * mpcX[6,6]) + (matA[2,7] * mpcX[6,7]) + (matA[2,8] * mpcX[6,8])
                 + (matB[2,1] * mpcU[6,1]) + (matB[2,2] * mpcU[6,2]) + (matB[2,3] * mpcU[6,3]) + (matB[2,4] * mpcU[6,4]);
    mpcX[7,3] := (matA[3,1] * mpcX[6,1]) + (matA[3,2] * mpcX[6,2]) + (matA[3,3] * mpcX[6,3]) + (matA[3,4] * mpcX[6,4]) + (matA[3,5] * mpcX[6,5]) + (matA[3,6] * mpcX[6,6]) + (matA[3,7] * mpcX[6,7]) + (matA[3,8] * mpcX[6,8])
                 + (matB[3,1] * mpcU[6,1]) + (matB[3,2] * mpcU[6,2]) + (matB[3,3] * mpcU[6,3]) + (matB[3,4] * mpcU[6,4]);
    mpcX[7,4] := (matA[4,1] * mpcX[6,1]) + (matA[4,2] * mpcX[6,2]) + (matA[4,3] * mpcX[6,3]) + (matA[4,4] * mpcX[6,4]) + (matA[4,5] * mpcX[6,5]) + (matA[4,6] * mpcX[6,6]) + (matA[4,7] * mpcX[6,7]) + (matA[4,8] * mpcX[6,8])
                 + (matB[4,1] * mpcU[6,1]) + (matB[4,2] * mpcU[6,2]) + (matB[4,3] * mpcU[6,3]) + (matB[4,4] * mpcU[6,4]);
    mpcX[7,5] := (matA[5,1] * mpcX[6,1]) + (matA[5,2] * mpcX[6,2]) + (matA[5,3] * mpcX[6,3]) + (matA[5,4] * mpcX[6,4]) + (matA[5,5] * mpcX[6,5]) + (matA[5,6] * mpcX[6,6]) + (matA[5,7] * mpcX[6,7]) + (matA[5,8] * mpcX[6,8])
                 + (matB[5,1] * mpcU[6,1]) + (matB[5,2] * mpcU[6,2]) + (matB[5,3] * mpcU[6,3]) + (matB[5,4] * mpcU[6,4]);
    mpcX[7,6] := (matA[6,1] * mpcX[6,1]) + (matA[6,2] * mpcX[6,2]) + (matA[6,3] * mpcX[6,3]) + (matA[6,4] * mpcX[6,4]) + (matA[6,5] * mpcX[6,5]) + (matA[6,6] * mpcX[6,6]) + (matA[6,7] * mpcX[6,7]) + (matA[6,8] * mpcX[6,8])
                 + (matB[6,1] * mpcU[6,1]) + (matB[6,2] * mpcU[6,2]) + (matB[6,3] * mpcU[6,3]) + (matB[6,4] * mpcU[6,4]);
    mpcX[7,7] := (matA[7,1] * mpcX[6,1]) + (matA[7,2] * mpcX[6,2]) + (matA[7,3] * mpcX[6,3]) + (matA[7,4] * mpcX[6,4]) + (matA[7,5] * mpcX[6,5]) + (matA[7,6] * mpcX[6,6]) + (matA[7,7] * mpcX[6,7]) + (matA[7,8] * mpcX[6,8])
                 + (matB[7,1] * mpcU[6,1]) + (matB[7,2] * mpcU[6,2]) + (matB[7,3] * mpcU[6,3]) + (matB[7,4] * mpcU[6,4]);
    mpcX[7,8] := (matA[8,1] * mpcX[6,1]) + (matA[8,2] * mpcX[6,2]) + (matA[8,3] * mpcX[6,3]) + (matA[8,4] * mpcX[6,4]) + (matA[8,5] * mpcX[6,5]) + (matA[8,6] * mpcX[6,6]) + (matA[8,7] * mpcX[6,7]) + (matA[8,8] * mpcX[6,8])
                 + (matB[8,1] * mpcU[6,1]) + (matB[8,2] * mpcU[6,2]) + (matB[8,3] * mpcU[6,3]) + (matB[8,4] * mpcU[6,4]);
    (* Horizon Step k = 7 -> 8 *)
    mpcX[8,1] := (matA[1,1] * mpcX[7,1]) + (matA[1,2] * mpcX[7,2]) + (matA[1,3] * mpcX[7,3]) + (matA[1,4] * mpcX[7,4]) + (matA[1,5] * mpcX[7,5]) + (matA[1,6] * mpcX[7,6]) + (matA[1,7] * mpcX[7,7]) + (matA[1,8] * mpcX[7,8])
                 + (matB[1,1] * mpcU[7,1]) + (matB[1,2] * mpcU[7,2]) + (matB[1,3] * mpcU[7,3]) + (matB[1,4] * mpcU[7,4]);
    mpcX[8,2] := (matA[2,1] * mpcX[7,1]) + (matA[2,2] * mpcX[7,2]) + (matA[2,3] * mpcX[7,3]) + (matA[2,4] * mpcX[7,4]) + (matA[2,5] * mpcX[7,5]) + (matA[2,6] * mpcX[7,6]) + (matA[2,7] * mpcX[7,7]) + (matA[2,8] * mpcX[7,8])
                 + (matB[2,1] * mpcU[7,1]) + (matB[2,2] * mpcU[7,2]) + (matB[2,3] * mpcU[7,3]) + (matB[2,4] * mpcU[7,4]);
    mpcX[8,3] := (matA[3,1] * mpcX[7,1]) + (matA[3,2] * mpcX[7,2]) + (matA[3,3] * mpcX[7,3]) + (matA[3,4] * mpcX[7,4]) + (matA[3,5] * mpcX[7,5]) + (matA[3,6] * mpcX[7,6]) + (matA[3,7] * mpcX[7,7]) + (matA[3,8] * mpcX[7,8])
                 + (matB[3,1] * mpcU[7,1]) + (matB[3,2] * mpcU[7,2]) + (matB[3,3] * mpcU[7,3]) + (matB[3,4] * mpcU[7,4]);
    mpcX[8,4] := (matA[4,1] * mpcX[7,1]) + (matA[4,2] * mpcX[7,2]) + (matA[4,3] * mpcX[7,3]) + (matA[4,4] * mpcX[7,4]) + (matA[4,5] * mpcX[7,5]) + (matA[4,6] * mpcX[7,6]) + (matA[4,7] * mpcX[7,7]) + (matA[4,8] * mpcX[7,8])
                 + (matB[4,1] * mpcU[7,1]) + (matB[4,2] * mpcU[7,2]) + (matB[4,3] * mpcU[7,3]) + (matB[4,4] * mpcU[7,4]);
    mpcX[8,5] := (matA[5,1] * mpcX[7,1]) + (matA[5,2] * mpcX[7,2]) + (matA[5,3] * mpcX[7,3]) + (matA[5,4] * mpcX[7,4]) + (matA[5,5] * mpcX[7,5]) + (matA[5,6] * mpcX[7,6]) + (matA[5,7] * mpcX[7,7]) + (matA[5,8] * mpcX[7,8])
                 + (matB[5,1] * mpcU[7,1]) + (matB[5,2] * mpcU[7,2]) + (matB[5,3] * mpcU[7,3]) + (matB[5,4] * mpcU[7,4]);
    mpcX[8,6] := (matA[6,1] * mpcX[7,1]) + (matA[6,2] * mpcX[7,2]) + (matA[6,3] * mpcX[7,3]) + (matA[6,4] * mpcX[7,4]) + (matA[6,5] * mpcX[7,5]) + (matA[6,6] * mpcX[7,6]) + (matA[6,7] * mpcX[7,7]) + (matA[6,8] * mpcX[7,8])
                 + (matB[6,1] * mpcU[7,1]) + (matB[6,2] * mpcU[7,2]) + (matB[6,3] * mpcU[7,3]) + (matB[6,4] * mpcU[7,4]);
    mpcX[8,7] := (matA[7,1] * mpcX[7,1]) + (matA[7,2] * mpcX[7,2]) + (matA[7,3] * mpcX[7,3]) + (matA[7,4] * mpcX[7,4]) + (matA[7,5] * mpcX[7,5]) + (matA[7,6] * mpcX[7,6]) + (matA[7,7] * mpcX[7,7]) + (matA[7,8] * mpcX[7,8])
                 + (matB[7,1] * mpcU[7,1]) + (matB[7,2] * mpcU[7,2]) + (matB[7,3] * mpcU[7,3]) + (matB[7,4] * mpcU[7,4]);
    mpcX[8,8] := (matA[8,1] * mpcX[7,1]) + (matA[8,2] * mpcX[7,2]) + (matA[8,3] * mpcX[7,3]) + (matA[8,4] * mpcX[7,4]) + (matA[8,5] * mpcX[7,5]) + (matA[8,6] * mpcX[7,6]) + (matA[8,7] * mpcX[7,7]) + (matA[8,8] * mpcX[7,8])
                 + (matB[8,1] * mpcU[7,1]) + (matB[8,2] * mpcU[7,2]) + (matB[8,3] * mpcU[7,3]) + (matB[8,4] * mpcU[7,4]);

    (* Terminal Adjoint Co-State Boundary Condition: lambda[8] = P_term * (x[8] - x_ref) *)
    mpcLambda[8,1] := (matP_Term[1,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[1,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[1,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[1,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[1,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[1,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[1,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[1,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,2] := (matP_Term[2,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[2,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[2,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[2,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[2,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[2,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[2,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[2,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,3] := (matP_Term[3,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[3,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[3,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[3,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[3,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[3,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[3,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[3,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,4] := (matP_Term[4,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[4,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[4,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[4,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[4,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[4,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[4,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[4,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,5] := (matP_Term[5,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[5,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[5,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[5,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[5,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[5,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[5,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[5,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,6] := (matP_Term[6,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[6,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[6,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[6,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[6,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[6,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[6,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[6,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,7] := (matP_Term[7,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[7,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[7,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[7,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[7,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[7,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[7,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[7,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,8] := (matP_Term[8,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[8,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[8,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[8,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[8,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[8,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[8,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[8,8] * (mpcX[8,8] - vecX_ref[8]));

    (* Backward Adjoint Co-State Propagation k = 7 DOWNTO 0: lambda[k] = Q*(x[k]-x_ref) + A^T*lambda[k+1] *)
    (* Adjoint Step k = 7 *)
    mpcLambda[7,1] := (matQ[1,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[8,1]) + (matA[2,1] * mpcLambda[8,2]) + (matA[3,1] * mpcLambda[8,3]) + (matA[4,1] * mpcLambda[8,4]) + (matA[5,1] * mpcLambda[8,5]) + (matA[6,1] * mpcLambda[8,6]) + (matA[7,1] * mpcLambda[8,7]) + (matA[8,1] * mpcLambda[8,8]);
    mpcLambda[7,2] := (matQ[2,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[8,1]) + (matA[2,2] * mpcLambda[8,2]) + (matA[3,2] * mpcLambda[8,3]) + (matA[4,2] * mpcLambda[8,4]) + (matA[5,2] * mpcLambda[8,5]) + (matA[6,2] * mpcLambda[8,6]) + (matA[7,2] * mpcLambda[8,7]) + (matA[8,2] * mpcLambda[8,8]);
    mpcLambda[7,3] := (matQ[3,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[8,1]) + (matA[2,3] * mpcLambda[8,2]) + (matA[3,3] * mpcLambda[8,3]) + (matA[4,3] * mpcLambda[8,4]) + (matA[5,3] * mpcLambda[8,5]) + (matA[6,3] * mpcLambda[8,6]) + (matA[7,3] * mpcLambda[8,7]) + (matA[8,3] * mpcLambda[8,8]);
    mpcLambda[7,4] := (matQ[4,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[8,1]) + (matA[2,4] * mpcLambda[8,2]) + (matA[3,4] * mpcLambda[8,3]) + (matA[4,4] * mpcLambda[8,4]) + (matA[5,4] * mpcLambda[8,5]) + (matA[6,4] * mpcLambda[8,6]) + (matA[7,4] * mpcLambda[8,7]) + (matA[8,4] * mpcLambda[8,8]);
    mpcLambda[7,5] := (matQ[5,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[8,1]) + (matA[2,5] * mpcLambda[8,2]) + (matA[3,5] * mpcLambda[8,3]) + (matA[4,5] * mpcLambda[8,4]) + (matA[5,5] * mpcLambda[8,5]) + (matA[6,5] * mpcLambda[8,6]) + (matA[7,5] * mpcLambda[8,7]) + (matA[8,5] * mpcLambda[8,8]);
    mpcLambda[7,6] := (matQ[6,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[8,1]) + (matA[2,6] * mpcLambda[8,2]) + (matA[3,6] * mpcLambda[8,3]) + (matA[4,6] * mpcLambda[8,4]) + (matA[5,6] * mpcLambda[8,5]) + (matA[6,6] * mpcLambda[8,6]) + (matA[7,6] * mpcLambda[8,7]) + (matA[8,6] * mpcLambda[8,8]);
    mpcLambda[7,7] := (matQ[7,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[8,1]) + (matA[2,7] * mpcLambda[8,2]) + (matA[3,7] * mpcLambda[8,3]) + (matA[4,7] * mpcLambda[8,4]) + (matA[5,7] * mpcLambda[8,5]) + (matA[6,7] * mpcLambda[8,6]) + (matA[7,7] * mpcLambda[8,7]) + (matA[8,7] * mpcLambda[8,8]);
    mpcLambda[7,8] := (matQ[8,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[8,1]) + (matA[2,8] * mpcLambda[8,2]) + (matA[3,8] * mpcLambda[8,3]) + (matA[4,8] * mpcLambda[8,4]) + (matA[5,8] * mpcLambda[8,5]) + (matA[6,8] * mpcLambda[8,6]) + (matA[7,8] * mpcLambda[8,7]) + (matA[8,8] * mpcLambda[8,8]);
    (* Adjoint Step k = 6 *)
    mpcLambda[6,1] := (matQ[1,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[7,1]) + (matA[2,1] * mpcLambda[7,2]) + (matA[3,1] * mpcLambda[7,3]) + (matA[4,1] * mpcLambda[7,4]) + (matA[5,1] * mpcLambda[7,5]) + (matA[6,1] * mpcLambda[7,6]) + (matA[7,1] * mpcLambda[7,7]) + (matA[8,1] * mpcLambda[7,8]);
    mpcLambda[6,2] := (matQ[2,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[7,1]) + (matA[2,2] * mpcLambda[7,2]) + (matA[3,2] * mpcLambda[7,3]) + (matA[4,2] * mpcLambda[7,4]) + (matA[5,2] * mpcLambda[7,5]) + (matA[6,2] * mpcLambda[7,6]) + (matA[7,2] * mpcLambda[7,7]) + (matA[8,2] * mpcLambda[7,8]);
    mpcLambda[6,3] := (matQ[3,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[7,1]) + (matA[2,3] * mpcLambda[7,2]) + (matA[3,3] * mpcLambda[7,3]) + (matA[4,3] * mpcLambda[7,4]) + (matA[5,3] * mpcLambda[7,5]) + (matA[6,3] * mpcLambda[7,6]) + (matA[7,3] * mpcLambda[7,7]) + (matA[8,3] * mpcLambda[7,8]);
    mpcLambda[6,4] := (matQ[4,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[7,1]) + (matA[2,4] * mpcLambda[7,2]) + (matA[3,4] * mpcLambda[7,3]) + (matA[4,4] * mpcLambda[7,4]) + (matA[5,4] * mpcLambda[7,5]) + (matA[6,4] * mpcLambda[7,6]) + (matA[7,4] * mpcLambda[7,7]) + (matA[8,4] * mpcLambda[7,8]);
    mpcLambda[6,5] := (matQ[5,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[7,1]) + (matA[2,5] * mpcLambda[7,2]) + (matA[3,5] * mpcLambda[7,3]) + (matA[4,5] * mpcLambda[7,4]) + (matA[5,5] * mpcLambda[7,5]) + (matA[6,5] * mpcLambda[7,6]) + (matA[7,5] * mpcLambda[7,7]) + (matA[8,5] * mpcLambda[7,8]);
    mpcLambda[6,6] := (matQ[6,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[7,1]) + (matA[2,6] * mpcLambda[7,2]) + (matA[3,6] * mpcLambda[7,3]) + (matA[4,6] * mpcLambda[7,4]) + (matA[5,6] * mpcLambda[7,5]) + (matA[6,6] * mpcLambda[7,6]) + (matA[7,6] * mpcLambda[7,7]) + (matA[8,6] * mpcLambda[7,8]);
    mpcLambda[6,7] := (matQ[7,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[7,1]) + (matA[2,7] * mpcLambda[7,2]) + (matA[3,7] * mpcLambda[7,3]) + (matA[4,7] * mpcLambda[7,4]) + (matA[5,7] * mpcLambda[7,5]) + (matA[6,7] * mpcLambda[7,6]) + (matA[7,7] * mpcLambda[7,7]) + (matA[8,7] * mpcLambda[7,8]);
    mpcLambda[6,8] := (matQ[8,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[7,1]) + (matA[2,8] * mpcLambda[7,2]) + (matA[3,8] * mpcLambda[7,3]) + (matA[4,8] * mpcLambda[7,4]) + (matA[5,8] * mpcLambda[7,5]) + (matA[6,8] * mpcLambda[7,6]) + (matA[7,8] * mpcLambda[7,7]) + (matA[8,8] * mpcLambda[7,8]);
    (* Adjoint Step k = 5 *)
    mpcLambda[5,1] := (matQ[1,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[6,1]) + (matA[2,1] * mpcLambda[6,2]) + (matA[3,1] * mpcLambda[6,3]) + (matA[4,1] * mpcLambda[6,4]) + (matA[5,1] * mpcLambda[6,5]) + (matA[6,1] * mpcLambda[6,6]) + (matA[7,1] * mpcLambda[6,7]) + (matA[8,1] * mpcLambda[6,8]);
    mpcLambda[5,2] := (matQ[2,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[6,1]) + (matA[2,2] * mpcLambda[6,2]) + (matA[3,2] * mpcLambda[6,3]) + (matA[4,2] * mpcLambda[6,4]) + (matA[5,2] * mpcLambda[6,5]) + (matA[6,2] * mpcLambda[6,6]) + (matA[7,2] * mpcLambda[6,7]) + (matA[8,2] * mpcLambda[6,8]);
    mpcLambda[5,3] := (matQ[3,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[6,1]) + (matA[2,3] * mpcLambda[6,2]) + (matA[3,3] * mpcLambda[6,3]) + (matA[4,3] * mpcLambda[6,4]) + (matA[5,3] * mpcLambda[6,5]) + (matA[6,3] * mpcLambda[6,6]) + (matA[7,3] * mpcLambda[6,7]) + (matA[8,3] * mpcLambda[6,8]);
    mpcLambda[5,4] := (matQ[4,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[6,1]) + (matA[2,4] * mpcLambda[6,2]) + (matA[3,4] * mpcLambda[6,3]) + (matA[4,4] * mpcLambda[6,4]) + (matA[5,4] * mpcLambda[6,5]) + (matA[6,4] * mpcLambda[6,6]) + (matA[7,4] * mpcLambda[6,7]) + (matA[8,4] * mpcLambda[6,8]);
    mpcLambda[5,5] := (matQ[5,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[6,1]) + (matA[2,5] * mpcLambda[6,2]) + (matA[3,5] * mpcLambda[6,3]) + (matA[4,5] * mpcLambda[6,4]) + (matA[5,5] * mpcLambda[6,5]) + (matA[6,5] * mpcLambda[6,6]) + (matA[7,5] * mpcLambda[6,7]) + (matA[8,5] * mpcLambda[6,8]);
    mpcLambda[5,6] := (matQ[6,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[6,1]) + (matA[2,6] * mpcLambda[6,2]) + (matA[3,6] * mpcLambda[6,3]) + (matA[4,6] * mpcLambda[6,4]) + (matA[5,6] * mpcLambda[6,5]) + (matA[6,6] * mpcLambda[6,6]) + (matA[7,6] * mpcLambda[6,7]) + (matA[8,6] * mpcLambda[6,8]);
    mpcLambda[5,7] := (matQ[7,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[6,1]) + (matA[2,7] * mpcLambda[6,2]) + (matA[3,7] * mpcLambda[6,3]) + (matA[4,7] * mpcLambda[6,4]) + (matA[5,7] * mpcLambda[6,5]) + (matA[6,7] * mpcLambda[6,6]) + (matA[7,7] * mpcLambda[6,7]) + (matA[8,7] * mpcLambda[6,8]);
    mpcLambda[5,8] := (matQ[8,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[6,1]) + (matA[2,8] * mpcLambda[6,2]) + (matA[3,8] * mpcLambda[6,3]) + (matA[4,8] * mpcLambda[6,4]) + (matA[5,8] * mpcLambda[6,5]) + (matA[6,8] * mpcLambda[6,6]) + (matA[7,8] * mpcLambda[6,7]) + (matA[8,8] * mpcLambda[6,8]);
    (* Adjoint Step k = 4 *)
    mpcLambda[4,1] := (matQ[1,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[5,1]) + (matA[2,1] * mpcLambda[5,2]) + (matA[3,1] * mpcLambda[5,3]) + (matA[4,1] * mpcLambda[5,4]) + (matA[5,1] * mpcLambda[5,5]) + (matA[6,1] * mpcLambda[5,6]) + (matA[7,1] * mpcLambda[5,7]) + (matA[8,1] * mpcLambda[5,8]);
    mpcLambda[4,2] := (matQ[2,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[5,1]) + (matA[2,2] * mpcLambda[5,2]) + (matA[3,2] * mpcLambda[5,3]) + (matA[4,2] * mpcLambda[5,4]) + (matA[5,2] * mpcLambda[5,5]) + (matA[6,2] * mpcLambda[5,6]) + (matA[7,2] * mpcLambda[5,7]) + (matA[8,2] * mpcLambda[5,8]);
    mpcLambda[4,3] := (matQ[3,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[5,1]) + (matA[2,3] * mpcLambda[5,2]) + (matA[3,3] * mpcLambda[5,3]) + (matA[4,3] * mpcLambda[5,4]) + (matA[5,3] * mpcLambda[5,5]) + (matA[6,3] * mpcLambda[5,6]) + (matA[7,3] * mpcLambda[5,7]) + (matA[8,3] * mpcLambda[5,8]);
    mpcLambda[4,4] := (matQ[4,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[5,1]) + (matA[2,4] * mpcLambda[5,2]) + (matA[3,4] * mpcLambda[5,3]) + (matA[4,4] * mpcLambda[5,4]) + (matA[5,4] * mpcLambda[5,5]) + (matA[6,4] * mpcLambda[5,6]) + (matA[7,4] * mpcLambda[5,7]) + (matA[8,4] * mpcLambda[5,8]);
    mpcLambda[4,5] := (matQ[5,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[5,1]) + (matA[2,5] * mpcLambda[5,2]) + (matA[3,5] * mpcLambda[5,3]) + (matA[4,5] * mpcLambda[5,4]) + (matA[5,5] * mpcLambda[5,5]) + (matA[6,5] * mpcLambda[5,6]) + (matA[7,5] * mpcLambda[5,7]) + (matA[8,5] * mpcLambda[5,8]);
    mpcLambda[4,6] := (matQ[6,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[5,1]) + (matA[2,6] * mpcLambda[5,2]) + (matA[3,6] * mpcLambda[5,3]) + (matA[4,6] * mpcLambda[5,4]) + (matA[5,6] * mpcLambda[5,5]) + (matA[6,6] * mpcLambda[5,6]) + (matA[7,6] * mpcLambda[5,7]) + (matA[8,6] * mpcLambda[5,8]);
    mpcLambda[4,7] := (matQ[7,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[5,1]) + (matA[2,7] * mpcLambda[5,2]) + (matA[3,7] * mpcLambda[5,3]) + (matA[4,7] * mpcLambda[5,4]) + (matA[5,7] * mpcLambda[5,5]) + (matA[6,7] * mpcLambda[5,6]) + (matA[7,7] * mpcLambda[5,7]) + (matA[8,7] * mpcLambda[5,8]);
    mpcLambda[4,8] := (matQ[8,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[5,1]) + (matA[2,8] * mpcLambda[5,2]) + (matA[3,8] * mpcLambda[5,3]) + (matA[4,8] * mpcLambda[5,4]) + (matA[5,8] * mpcLambda[5,5]) + (matA[6,8] * mpcLambda[5,6]) + (matA[7,8] * mpcLambda[5,7]) + (matA[8,8] * mpcLambda[5,8]);
    (* Adjoint Step k = 3 *)
    mpcLambda[3,1] := (matQ[1,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[4,1]) + (matA[2,1] * mpcLambda[4,2]) + (matA[3,1] * mpcLambda[4,3]) + (matA[4,1] * mpcLambda[4,4]) + (matA[5,1] * mpcLambda[4,5]) + (matA[6,1] * mpcLambda[4,6]) + (matA[7,1] * mpcLambda[4,7]) + (matA[8,1] * mpcLambda[4,8]);
    mpcLambda[3,2] := (matQ[2,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[4,1]) + (matA[2,2] * mpcLambda[4,2]) + (matA[3,2] * mpcLambda[4,3]) + (matA[4,2] * mpcLambda[4,4]) + (matA[5,2] * mpcLambda[4,5]) + (matA[6,2] * mpcLambda[4,6]) + (matA[7,2] * mpcLambda[4,7]) + (matA[8,2] * mpcLambda[4,8]);
    mpcLambda[3,3] := (matQ[3,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[4,1]) + (matA[2,3] * mpcLambda[4,2]) + (matA[3,3] * mpcLambda[4,3]) + (matA[4,3] * mpcLambda[4,4]) + (matA[5,3] * mpcLambda[4,5]) + (matA[6,3] * mpcLambda[4,6]) + (matA[7,3] * mpcLambda[4,7]) + (matA[8,3] * mpcLambda[4,8]);
    mpcLambda[3,4] := (matQ[4,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[4,1]) + (matA[2,4] * mpcLambda[4,2]) + (matA[3,4] * mpcLambda[4,3]) + (matA[4,4] * mpcLambda[4,4]) + (matA[5,4] * mpcLambda[4,5]) + (matA[6,4] * mpcLambda[4,6]) + (matA[7,4] * mpcLambda[4,7]) + (matA[8,4] * mpcLambda[4,8]);
    mpcLambda[3,5] := (matQ[5,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[4,1]) + (matA[2,5] * mpcLambda[4,2]) + (matA[3,5] * mpcLambda[4,3]) + (matA[4,5] * mpcLambda[4,4]) + (matA[5,5] * mpcLambda[4,5]) + (matA[6,5] * mpcLambda[4,6]) + (matA[7,5] * mpcLambda[4,7]) + (matA[8,5] * mpcLambda[4,8]);
    mpcLambda[3,6] := (matQ[6,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[4,1]) + (matA[2,6] * mpcLambda[4,2]) + (matA[3,6] * mpcLambda[4,3]) + (matA[4,6] * mpcLambda[4,4]) + (matA[5,6] * mpcLambda[4,5]) + (matA[6,6] * mpcLambda[4,6]) + (matA[7,6] * mpcLambda[4,7]) + (matA[8,6] * mpcLambda[4,8]);
    mpcLambda[3,7] := (matQ[7,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[4,1]) + (matA[2,7] * mpcLambda[4,2]) + (matA[3,7] * mpcLambda[4,3]) + (matA[4,7] * mpcLambda[4,4]) + (matA[5,7] * mpcLambda[4,5]) + (matA[6,7] * mpcLambda[4,6]) + (matA[7,7] * mpcLambda[4,7]) + (matA[8,7] * mpcLambda[4,8]);
    mpcLambda[3,8] := (matQ[8,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[4,1]) + (matA[2,8] * mpcLambda[4,2]) + (matA[3,8] * mpcLambda[4,3]) + (matA[4,8] * mpcLambda[4,4]) + (matA[5,8] * mpcLambda[4,5]) + (matA[6,8] * mpcLambda[4,6]) + (matA[7,8] * mpcLambda[4,7]) + (matA[8,8] * mpcLambda[4,8]);
    (* Adjoint Step k = 2 *)
    mpcLambda[2,1] := (matQ[1,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[3,1]) + (matA[2,1] * mpcLambda[3,2]) + (matA[3,1] * mpcLambda[3,3]) + (matA[4,1] * mpcLambda[3,4]) + (matA[5,1] * mpcLambda[3,5]) + (matA[6,1] * mpcLambda[3,6]) + (matA[7,1] * mpcLambda[3,7]) + (matA[8,1] * mpcLambda[3,8]);
    mpcLambda[2,2] := (matQ[2,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[3,1]) + (matA[2,2] * mpcLambda[3,2]) + (matA[3,2] * mpcLambda[3,3]) + (matA[4,2] * mpcLambda[3,4]) + (matA[5,2] * mpcLambda[3,5]) + (matA[6,2] * mpcLambda[3,6]) + (matA[7,2] * mpcLambda[3,7]) + (matA[8,2] * mpcLambda[3,8]);
    mpcLambda[2,3] := (matQ[3,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[3,1]) + (matA[2,3] * mpcLambda[3,2]) + (matA[3,3] * mpcLambda[3,3]) + (matA[4,3] * mpcLambda[3,4]) + (matA[5,3] * mpcLambda[3,5]) + (matA[6,3] * mpcLambda[3,6]) + (matA[7,3] * mpcLambda[3,7]) + (matA[8,3] * mpcLambda[3,8]);
    mpcLambda[2,4] := (matQ[4,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[3,1]) + (matA[2,4] * mpcLambda[3,2]) + (matA[3,4] * mpcLambda[3,3]) + (matA[4,4] * mpcLambda[3,4]) + (matA[5,4] * mpcLambda[3,5]) + (matA[6,4] * mpcLambda[3,6]) + (matA[7,4] * mpcLambda[3,7]) + (matA[8,4] * mpcLambda[3,8]);
    mpcLambda[2,5] := (matQ[5,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[3,1]) + (matA[2,5] * mpcLambda[3,2]) + (matA[3,5] * mpcLambda[3,3]) + (matA[4,5] * mpcLambda[3,4]) + (matA[5,5] * mpcLambda[3,5]) + (matA[6,5] * mpcLambda[3,6]) + (matA[7,5] * mpcLambda[3,7]) + (matA[8,5] * mpcLambda[3,8]);
    mpcLambda[2,6] := (matQ[6,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[3,1]) + (matA[2,6] * mpcLambda[3,2]) + (matA[3,6] * mpcLambda[3,3]) + (matA[4,6] * mpcLambda[3,4]) + (matA[5,6] * mpcLambda[3,5]) + (matA[6,6] * mpcLambda[3,6]) + (matA[7,6] * mpcLambda[3,7]) + (matA[8,6] * mpcLambda[3,8]);
    mpcLambda[2,7] := (matQ[7,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[3,1]) + (matA[2,7] * mpcLambda[3,2]) + (matA[3,7] * mpcLambda[3,3]) + (matA[4,7] * mpcLambda[3,4]) + (matA[5,7] * mpcLambda[3,5]) + (matA[6,7] * mpcLambda[3,6]) + (matA[7,7] * mpcLambda[3,7]) + (matA[8,7] * mpcLambda[3,8]);
    mpcLambda[2,8] := (matQ[8,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[3,1]) + (matA[2,8] * mpcLambda[3,2]) + (matA[3,8] * mpcLambda[3,3]) + (matA[4,8] * mpcLambda[3,4]) + (matA[5,8] * mpcLambda[3,5]) + (matA[6,8] * mpcLambda[3,6]) + (matA[7,8] * mpcLambda[3,7]) + (matA[8,8] * mpcLambda[3,8]);
    (* Adjoint Step k = 1 *)
    mpcLambda[1,1] := (matQ[1,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[2,1]) + (matA[2,1] * mpcLambda[2,2]) + (matA[3,1] * mpcLambda[2,3]) + (matA[4,1] * mpcLambda[2,4]) + (matA[5,1] * mpcLambda[2,5]) + (matA[6,1] * mpcLambda[2,6]) + (matA[7,1] * mpcLambda[2,7]) + (matA[8,1] * mpcLambda[2,8]);
    mpcLambda[1,2] := (matQ[2,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[2,1]) + (matA[2,2] * mpcLambda[2,2]) + (matA[3,2] * mpcLambda[2,3]) + (matA[4,2] * mpcLambda[2,4]) + (matA[5,2] * mpcLambda[2,5]) + (matA[6,2] * mpcLambda[2,6]) + (matA[7,2] * mpcLambda[2,7]) + (matA[8,2] * mpcLambda[2,8]);
    mpcLambda[1,3] := (matQ[3,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[2,1]) + (matA[2,3] * mpcLambda[2,2]) + (matA[3,3] * mpcLambda[2,3]) + (matA[4,3] * mpcLambda[2,4]) + (matA[5,3] * mpcLambda[2,5]) + (matA[6,3] * mpcLambda[2,6]) + (matA[7,3] * mpcLambda[2,7]) + (matA[8,3] * mpcLambda[2,8]);
    mpcLambda[1,4] := (matQ[4,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[2,1]) + (matA[2,4] * mpcLambda[2,2]) + (matA[3,4] * mpcLambda[2,3]) + (matA[4,4] * mpcLambda[2,4]) + (matA[5,4] * mpcLambda[2,5]) + (matA[6,4] * mpcLambda[2,6]) + (matA[7,4] * mpcLambda[2,7]) + (matA[8,4] * mpcLambda[2,8]);
    mpcLambda[1,5] := (matQ[5,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[2,1]) + (matA[2,5] * mpcLambda[2,2]) + (matA[3,5] * mpcLambda[2,3]) + (matA[4,5] * mpcLambda[2,4]) + (matA[5,5] * mpcLambda[2,5]) + (matA[6,5] * mpcLambda[2,6]) + (matA[7,5] * mpcLambda[2,7]) + (matA[8,5] * mpcLambda[2,8]);
    mpcLambda[1,6] := (matQ[6,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[2,1]) + (matA[2,6] * mpcLambda[2,2]) + (matA[3,6] * mpcLambda[2,3]) + (matA[4,6] * mpcLambda[2,4]) + (matA[5,6] * mpcLambda[2,5]) + (matA[6,6] * mpcLambda[2,6]) + (matA[7,6] * mpcLambda[2,7]) + (matA[8,6] * mpcLambda[2,8]);
    mpcLambda[1,7] := (matQ[7,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[2,1]) + (matA[2,7] * mpcLambda[2,2]) + (matA[3,7] * mpcLambda[2,3]) + (matA[4,7] * mpcLambda[2,4]) + (matA[5,7] * mpcLambda[2,5]) + (matA[6,7] * mpcLambda[2,6]) + (matA[7,7] * mpcLambda[2,7]) + (matA[8,7] * mpcLambda[2,8]);
    mpcLambda[1,8] := (matQ[8,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[2,1]) + (matA[2,8] * mpcLambda[2,2]) + (matA[3,8] * mpcLambda[2,3]) + (matA[4,8] * mpcLambda[2,4]) + (matA[5,8] * mpcLambda[2,5]) + (matA[6,8] * mpcLambda[2,6]) + (matA[7,8] * mpcLambda[2,7]) + (matA[8,8] * mpcLambda[2,8]);
    (* Adjoint Step k = 0 *)
    mpcLambda[0,1] := (matQ[1,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[1,1]) + (matA[2,1] * mpcLambda[1,2]) + (matA[3,1] * mpcLambda[1,3]) + (matA[4,1] * mpcLambda[1,4]) + (matA[5,1] * mpcLambda[1,5]) + (matA[6,1] * mpcLambda[1,6]) + (matA[7,1] * mpcLambda[1,7]) + (matA[8,1] * mpcLambda[1,8]);
    mpcLambda[0,2] := (matQ[2,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[1,1]) + (matA[2,2] * mpcLambda[1,2]) + (matA[3,2] * mpcLambda[1,3]) + (matA[4,2] * mpcLambda[1,4]) + (matA[5,2] * mpcLambda[1,5]) + (matA[6,2] * mpcLambda[1,6]) + (matA[7,2] * mpcLambda[1,7]) + (matA[8,2] * mpcLambda[1,8]);
    mpcLambda[0,3] := (matQ[3,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[1,1]) + (matA[2,3] * mpcLambda[1,2]) + (matA[3,3] * mpcLambda[1,3]) + (matA[4,3] * mpcLambda[1,4]) + (matA[5,3] * mpcLambda[1,5]) + (matA[6,3] * mpcLambda[1,6]) + (matA[7,3] * mpcLambda[1,7]) + (matA[8,3] * mpcLambda[1,8]);
    mpcLambda[0,4] := (matQ[4,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[1,1]) + (matA[2,4] * mpcLambda[1,2]) + (matA[3,4] * mpcLambda[1,3]) + (matA[4,4] * mpcLambda[1,4]) + (matA[5,4] * mpcLambda[1,5]) + (matA[6,4] * mpcLambda[1,6]) + (matA[7,4] * mpcLambda[1,7]) + (matA[8,4] * mpcLambda[1,8]);
    mpcLambda[0,5] := (matQ[5,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[1,1]) + (matA[2,5] * mpcLambda[1,2]) + (matA[3,5] * mpcLambda[1,3]) + (matA[4,5] * mpcLambda[1,4]) + (matA[5,5] * mpcLambda[1,5]) + (matA[6,5] * mpcLambda[1,6]) + (matA[7,5] * mpcLambda[1,7]) + (matA[8,5] * mpcLambda[1,8]);
    mpcLambda[0,6] := (matQ[6,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[1,1]) + (matA[2,6] * mpcLambda[1,2]) + (matA[3,6] * mpcLambda[1,3]) + (matA[4,6] * mpcLambda[1,4]) + (matA[5,6] * mpcLambda[1,5]) + (matA[6,6] * mpcLambda[1,6]) + (matA[7,6] * mpcLambda[1,7]) + (matA[8,6] * mpcLambda[1,8]);
    mpcLambda[0,7] := (matQ[7,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[1,1]) + (matA[2,7] * mpcLambda[1,2]) + (matA[3,7] * mpcLambda[1,3]) + (matA[4,7] * mpcLambda[1,4]) + (matA[5,7] * mpcLambda[1,5]) + (matA[6,7] * mpcLambda[1,6]) + (matA[7,7] * mpcLambda[1,7]) + (matA[8,7] * mpcLambda[1,8]);
    mpcLambda[0,8] := (matQ[8,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[1,1]) + (matA[2,8] * mpcLambda[1,2]) + (matA[3,8] * mpcLambda[1,3]) + (matA[4,8] * mpcLambda[1,4]) + (matA[5,8] * mpcLambda[1,5]) + (matA[6,8] * mpcLambda[1,6]) + (matA[7,8] * mpcLambda[1,7]) + (matA[8,8] * mpcLambda[1,8]);

    (* Control Gradient Evaluation & Projected Gradient Step k = 0..7: gradU = R*u + B^T*lambda[k+1] *)
    (* Gradient & Box Projection at Horizon Step k = 0 *)
    mpcGradU[0,1] := (matR[1,1] * mpcU[0,1]) + (matR[1,2] * mpcU[0,2]) + (matR[1,3] * mpcU[0,3]) + (matR[1,4] * mpcU[0,4])
                     + (matB[1,1] * mpcLambda[1,1]) + (matB[2,1] * mpcLambda[1,2]) + (matB[3,1] * mpcLambda[1,3]) + (matB[4,1] * mpcLambda[1,4]) + (matB[5,1] * mpcLambda[1,5]) + (matB[6,1] * mpcLambda[1,6]) + (matB[7,1] * mpcLambda[1,7]) + (matB[8,1] * mpcLambda[1,8]);
    mpcU[0,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,1] - (rMPC_PGD_Alpha * mpcGradU[0,1])));
    mpcGradU[0,2] := (matR[2,1] * mpcU[0,1]) + (matR[2,2] * mpcU[0,2]) + (matR[2,3] * mpcU[0,3]) + (matR[2,4] * mpcU[0,4])
                     + (matB[1,2] * mpcLambda[1,1]) + (matB[2,2] * mpcLambda[1,2]) + (matB[3,2] * mpcLambda[1,3]) + (matB[4,2] * mpcLambda[1,4]) + (matB[5,2] * mpcLambda[1,5]) + (matB[6,2] * mpcLambda[1,6]) + (matB[7,2] * mpcLambda[1,7]) + (matB[8,2] * mpcLambda[1,8]);
    mpcU[0,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,2] - (rMPC_PGD_Alpha * mpcGradU[0,2])));
    mpcGradU[0,3] := (matR[3,1] * mpcU[0,1]) + (matR[3,2] * mpcU[0,2]) + (matR[3,3] * mpcU[0,3]) + (matR[3,4] * mpcU[0,4])
                     + (matB[1,3] * mpcLambda[1,1]) + (matB[2,3] * mpcLambda[1,2]) + (matB[3,3] * mpcLambda[1,3]) + (matB[4,3] * mpcLambda[1,4]) + (matB[5,3] * mpcLambda[1,5]) + (matB[6,3] * mpcLambda[1,6]) + (matB[7,3] * mpcLambda[1,7]) + (matB[8,3] * mpcLambda[1,8]);
    mpcU[0,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,3] - (rMPC_PGD_Alpha * mpcGradU[0,3])));
    mpcGradU[0,4] := (matR[4,1] * mpcU[0,1]) + (matR[4,2] * mpcU[0,2]) + (matR[4,3] * mpcU[0,3]) + (matR[4,4] * mpcU[0,4])
                     + (matB[1,4] * mpcLambda[1,1]) + (matB[2,4] * mpcLambda[1,2]) + (matB[3,4] * mpcLambda[1,3]) + (matB[4,4] * mpcLambda[1,4]) + (matB[5,4] * mpcLambda[1,5]) + (matB[6,4] * mpcLambda[1,6]) + (matB[7,4] * mpcLambda[1,7]) + (matB[8,4] * mpcLambda[1,8]);
    mpcU[0,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,4] - (rMPC_PGD_Alpha * mpcGradU[0,4])));
    (* Gradient & Box Projection at Horizon Step k = 1 *)
    mpcGradU[1,1] := (matR[1,1] * mpcU[1,1]) + (matR[1,2] * mpcU[1,2]) + (matR[1,3] * mpcU[1,3]) + (matR[1,4] * mpcU[1,4])
                     + (matB[1,1] * mpcLambda[2,1]) + (matB[2,1] * mpcLambda[2,2]) + (matB[3,1] * mpcLambda[2,3]) + (matB[4,1] * mpcLambda[2,4]) + (matB[5,1] * mpcLambda[2,5]) + (matB[6,1] * mpcLambda[2,6]) + (matB[7,1] * mpcLambda[2,7]) + (matB[8,1] * mpcLambda[2,8]);
    mpcU[1,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,1] - (rMPC_PGD_Alpha * mpcGradU[1,1])));
    mpcGradU[1,2] := (matR[2,1] * mpcU[1,1]) + (matR[2,2] * mpcU[1,2]) + (matR[2,3] * mpcU[1,3]) + (matR[2,4] * mpcU[1,4])
                     + (matB[1,2] * mpcLambda[2,1]) + (matB[2,2] * mpcLambda[2,2]) + (matB[3,2] * mpcLambda[2,3]) + (matB[4,2] * mpcLambda[2,4]) + (matB[5,2] * mpcLambda[2,5]) + (matB[6,2] * mpcLambda[2,6]) + (matB[7,2] * mpcLambda[2,7]) + (matB[8,2] * mpcLambda[2,8]);
    mpcU[1,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,2] - (rMPC_PGD_Alpha * mpcGradU[1,2])));
    mpcGradU[1,3] := (matR[3,1] * mpcU[1,1]) + (matR[3,2] * mpcU[1,2]) + (matR[3,3] * mpcU[1,3]) + (matR[3,4] * mpcU[1,4])
                     + (matB[1,3] * mpcLambda[2,1]) + (matB[2,3] * mpcLambda[2,2]) + (matB[3,3] * mpcLambda[2,3]) + (matB[4,3] * mpcLambda[2,4]) + (matB[5,3] * mpcLambda[2,5]) + (matB[6,3] * mpcLambda[2,6]) + (matB[7,3] * mpcLambda[2,7]) + (matB[8,3] * mpcLambda[2,8]);
    mpcU[1,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,3] - (rMPC_PGD_Alpha * mpcGradU[1,3])));
    mpcGradU[1,4] := (matR[4,1] * mpcU[1,1]) + (matR[4,2] * mpcU[1,2]) + (matR[4,3] * mpcU[1,3]) + (matR[4,4] * mpcU[1,4])
                     + (matB[1,4] * mpcLambda[2,1]) + (matB[2,4] * mpcLambda[2,2]) + (matB[3,4] * mpcLambda[2,3]) + (matB[4,4] * mpcLambda[2,4]) + (matB[5,4] * mpcLambda[2,5]) + (matB[6,4] * mpcLambda[2,6]) + (matB[7,4] * mpcLambda[2,7]) + (matB[8,4] * mpcLambda[2,8]);
    mpcU[1,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,4] - (rMPC_PGD_Alpha * mpcGradU[1,4])));
    (* Gradient & Box Projection at Horizon Step k = 2 *)
    mpcGradU[2,1] := (matR[1,1] * mpcU[2,1]) + (matR[1,2] * mpcU[2,2]) + (matR[1,3] * mpcU[2,3]) + (matR[1,4] * mpcU[2,4])
                     + (matB[1,1] * mpcLambda[3,1]) + (matB[2,1] * mpcLambda[3,2]) + (matB[3,1] * mpcLambda[3,3]) + (matB[4,1] * mpcLambda[3,4]) + (matB[5,1] * mpcLambda[3,5]) + (matB[6,1] * mpcLambda[3,6]) + (matB[7,1] * mpcLambda[3,7]) + (matB[8,1] * mpcLambda[3,8]);
    mpcU[2,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,1] - (rMPC_PGD_Alpha * mpcGradU[2,1])));
    mpcGradU[2,2] := (matR[2,1] * mpcU[2,1]) + (matR[2,2] * mpcU[2,2]) + (matR[2,3] * mpcU[2,3]) + (matR[2,4] * mpcU[2,4])
                     + (matB[1,2] * mpcLambda[3,1]) + (matB[2,2] * mpcLambda[3,2]) + (matB[3,2] * mpcLambda[3,3]) + (matB[4,2] * mpcLambda[3,4]) + (matB[5,2] * mpcLambda[3,5]) + (matB[6,2] * mpcLambda[3,6]) + (matB[7,2] * mpcLambda[3,7]) + (matB[8,2] * mpcLambda[3,8]);
    mpcU[2,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,2] - (rMPC_PGD_Alpha * mpcGradU[2,2])));
    mpcGradU[2,3] := (matR[3,1] * mpcU[2,1]) + (matR[3,2] * mpcU[2,2]) + (matR[3,3] * mpcU[2,3]) + (matR[3,4] * mpcU[2,4])
                     + (matB[1,3] * mpcLambda[3,1]) + (matB[2,3] * mpcLambda[3,2]) + (matB[3,3] * mpcLambda[3,3]) + (matB[4,3] * mpcLambda[3,4]) + (matB[5,3] * mpcLambda[3,5]) + (matB[6,3] * mpcLambda[3,6]) + (matB[7,3] * mpcLambda[3,7]) + (matB[8,3] * mpcLambda[3,8]);
    mpcU[2,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,3] - (rMPC_PGD_Alpha * mpcGradU[2,3])));
    mpcGradU[2,4] := (matR[4,1] * mpcU[2,1]) + (matR[4,2] * mpcU[2,2]) + (matR[4,3] * mpcU[2,3]) + (matR[4,4] * mpcU[2,4])
                     + (matB[1,4] * mpcLambda[3,1]) + (matB[2,4] * mpcLambda[3,2]) + (matB[3,4] * mpcLambda[3,3]) + (matB[4,4] * mpcLambda[3,4]) + (matB[5,4] * mpcLambda[3,5]) + (matB[6,4] * mpcLambda[3,6]) + (matB[7,4] * mpcLambda[3,7]) + (matB[8,4] * mpcLambda[3,8]);
    mpcU[2,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,4] - (rMPC_PGD_Alpha * mpcGradU[2,4])));
    (* Gradient & Box Projection at Horizon Step k = 3 *)
    mpcGradU[3,1] := (matR[1,1] * mpcU[3,1]) + (matR[1,2] * mpcU[3,2]) + (matR[1,3] * mpcU[3,3]) + (matR[1,4] * mpcU[3,4])
                     + (matB[1,1] * mpcLambda[4,1]) + (matB[2,1] * mpcLambda[4,2]) + (matB[3,1] * mpcLambda[4,3]) + (matB[4,1] * mpcLambda[4,4]) + (matB[5,1] * mpcLambda[4,5]) + (matB[6,1] * mpcLambda[4,6]) + (matB[7,1] * mpcLambda[4,7]) + (matB[8,1] * mpcLambda[4,8]);
    mpcU[3,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,1] - (rMPC_PGD_Alpha * mpcGradU[3,1])));
    mpcGradU[3,2] := (matR[2,1] * mpcU[3,1]) + (matR[2,2] * mpcU[3,2]) + (matR[2,3] * mpcU[3,3]) + (matR[2,4] * mpcU[3,4])
                     + (matB[1,2] * mpcLambda[4,1]) + (matB[2,2] * mpcLambda[4,2]) + (matB[3,2] * mpcLambda[4,3]) + (matB[4,2] * mpcLambda[4,4]) + (matB[5,2] * mpcLambda[4,5]) + (matB[6,2] * mpcLambda[4,6]) + (matB[7,2] * mpcLambda[4,7]) + (matB[8,2] * mpcLambda[4,8]);
    mpcU[3,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,2] - (rMPC_PGD_Alpha * mpcGradU[3,2])));
    mpcGradU[3,3] := (matR[3,1] * mpcU[3,1]) + (matR[3,2] * mpcU[3,2]) + (matR[3,3] * mpcU[3,3]) + (matR[3,4] * mpcU[3,4])
                     + (matB[1,3] * mpcLambda[4,1]) + (matB[2,3] * mpcLambda[4,2]) + (matB[3,3] * mpcLambda[4,3]) + (matB[4,3] * mpcLambda[4,4]) + (matB[5,3] * mpcLambda[4,5]) + (matB[6,3] * mpcLambda[4,6]) + (matB[7,3] * mpcLambda[4,7]) + (matB[8,3] * mpcLambda[4,8]);
    mpcU[3,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,3] - (rMPC_PGD_Alpha * mpcGradU[3,3])));
    mpcGradU[3,4] := (matR[4,1] * mpcU[3,1]) + (matR[4,2] * mpcU[3,2]) + (matR[4,3] * mpcU[3,3]) + (matR[4,4] * mpcU[3,4])
                     + (matB[1,4] * mpcLambda[4,1]) + (matB[2,4] * mpcLambda[4,2]) + (matB[3,4] * mpcLambda[4,3]) + (matB[4,4] * mpcLambda[4,4]) + (matB[5,4] * mpcLambda[4,5]) + (matB[6,4] * mpcLambda[4,6]) + (matB[7,4] * mpcLambda[4,7]) + (matB[8,4] * mpcLambda[4,8]);
    mpcU[3,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,4] - (rMPC_PGD_Alpha * mpcGradU[3,4])));
    (* Gradient & Box Projection at Horizon Step k = 4 *)
    mpcGradU[4,1] := (matR[1,1] * mpcU[4,1]) + (matR[1,2] * mpcU[4,2]) + (matR[1,3] * mpcU[4,3]) + (matR[1,4] * mpcU[4,4])
                     + (matB[1,1] * mpcLambda[5,1]) + (matB[2,1] * mpcLambda[5,2]) + (matB[3,1] * mpcLambda[5,3]) + (matB[4,1] * mpcLambda[5,4]) + (matB[5,1] * mpcLambda[5,5]) + (matB[6,1] * mpcLambda[5,6]) + (matB[7,1] * mpcLambda[5,7]) + (matB[8,1] * mpcLambda[5,8]);
    mpcU[4,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,1] - (rMPC_PGD_Alpha * mpcGradU[4,1])));
    mpcGradU[4,2] := (matR[2,1] * mpcU[4,1]) + (matR[2,2] * mpcU[4,2]) + (matR[2,3] * mpcU[4,3]) + (matR[2,4] * mpcU[4,4])
                     + (matB[1,2] * mpcLambda[5,1]) + (matB[2,2] * mpcLambda[5,2]) + (matB[3,2] * mpcLambda[5,3]) + (matB[4,2] * mpcLambda[5,4]) + (matB[5,2] * mpcLambda[5,5]) + (matB[6,2] * mpcLambda[5,6]) + (matB[7,2] * mpcLambda[5,7]) + (matB[8,2] * mpcLambda[5,8]);
    mpcU[4,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,2] - (rMPC_PGD_Alpha * mpcGradU[4,2])));
    mpcGradU[4,3] := (matR[3,1] * mpcU[4,1]) + (matR[3,2] * mpcU[4,2]) + (matR[3,3] * mpcU[4,3]) + (matR[3,4] * mpcU[4,4])
                     + (matB[1,3] * mpcLambda[5,1]) + (matB[2,3] * mpcLambda[5,2]) + (matB[3,3] * mpcLambda[5,3]) + (matB[4,3] * mpcLambda[5,4]) + (matB[5,3] * mpcLambda[5,5]) + (matB[6,3] * mpcLambda[5,6]) + (matB[7,3] * mpcLambda[5,7]) + (matB[8,3] * mpcLambda[5,8]);
    mpcU[4,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,3] - (rMPC_PGD_Alpha * mpcGradU[4,3])));
    mpcGradU[4,4] := (matR[4,1] * mpcU[4,1]) + (matR[4,2] * mpcU[4,2]) + (matR[4,3] * mpcU[4,3]) + (matR[4,4] * mpcU[4,4])
                     + (matB[1,4] * mpcLambda[5,1]) + (matB[2,4] * mpcLambda[5,2]) + (matB[3,4] * mpcLambda[5,3]) + (matB[4,4] * mpcLambda[5,4]) + (matB[5,4] * mpcLambda[5,5]) + (matB[6,4] * mpcLambda[5,6]) + (matB[7,4] * mpcLambda[5,7]) + (matB[8,4] * mpcLambda[5,8]);
    mpcU[4,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,4] - (rMPC_PGD_Alpha * mpcGradU[4,4])));
    (* Gradient & Box Projection at Horizon Step k = 5 *)
    mpcGradU[5,1] := (matR[1,1] * mpcU[5,1]) + (matR[1,2] * mpcU[5,2]) + (matR[1,3] * mpcU[5,3]) + (matR[1,4] * mpcU[5,4])
                     + (matB[1,1] * mpcLambda[6,1]) + (matB[2,1] * mpcLambda[6,2]) + (matB[3,1] * mpcLambda[6,3]) + (matB[4,1] * mpcLambda[6,4]) + (matB[5,1] * mpcLambda[6,5]) + (matB[6,1] * mpcLambda[6,6]) + (matB[7,1] * mpcLambda[6,7]) + (matB[8,1] * mpcLambda[6,8]);
    mpcU[5,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,1] - (rMPC_PGD_Alpha * mpcGradU[5,1])));
    mpcGradU[5,2] := (matR[2,1] * mpcU[5,1]) + (matR[2,2] * mpcU[5,2]) + (matR[2,3] * mpcU[5,3]) + (matR[2,4] * mpcU[5,4])
                     + (matB[1,2] * mpcLambda[6,1]) + (matB[2,2] * mpcLambda[6,2]) + (matB[3,2] * mpcLambda[6,3]) + (matB[4,2] * mpcLambda[6,4]) + (matB[5,2] * mpcLambda[6,5]) + (matB[6,2] * mpcLambda[6,6]) + (matB[7,2] * mpcLambda[6,7]) + (matB[8,2] * mpcLambda[6,8]);
    mpcU[5,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,2] - (rMPC_PGD_Alpha * mpcGradU[5,2])));
    mpcGradU[5,3] := (matR[3,1] * mpcU[5,1]) + (matR[3,2] * mpcU[5,2]) + (matR[3,3] * mpcU[5,3]) + (matR[3,4] * mpcU[5,4])
                     + (matB[1,3] * mpcLambda[6,1]) + (matB[2,3] * mpcLambda[6,2]) + (matB[3,3] * mpcLambda[6,3]) + (matB[4,3] * mpcLambda[6,4]) + (matB[5,3] * mpcLambda[6,5]) + (matB[6,3] * mpcLambda[6,6]) + (matB[7,3] * mpcLambda[6,7]) + (matB[8,3] * mpcLambda[6,8]);
    mpcU[5,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,3] - (rMPC_PGD_Alpha * mpcGradU[5,3])));
    mpcGradU[5,4] := (matR[4,1] * mpcU[5,1]) + (matR[4,2] * mpcU[5,2]) + (matR[4,3] * mpcU[5,3]) + (matR[4,4] * mpcU[5,4])
                     + (matB[1,4] * mpcLambda[6,1]) + (matB[2,4] * mpcLambda[6,2]) + (matB[3,4] * mpcLambda[6,3]) + (matB[4,4] * mpcLambda[6,4]) + (matB[5,4] * mpcLambda[6,5]) + (matB[6,4] * mpcLambda[6,6]) + (matB[7,4] * mpcLambda[6,7]) + (matB[8,4] * mpcLambda[6,8]);
    mpcU[5,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,4] - (rMPC_PGD_Alpha * mpcGradU[5,4])));
    (* Gradient & Box Projection at Horizon Step k = 6 *)
    mpcGradU[6,1] := (matR[1,1] * mpcU[6,1]) + (matR[1,2] * mpcU[6,2]) + (matR[1,3] * mpcU[6,3]) + (matR[1,4] * mpcU[6,4])
                     + (matB[1,1] * mpcLambda[7,1]) + (matB[2,1] * mpcLambda[7,2]) + (matB[3,1] * mpcLambda[7,3]) + (matB[4,1] * mpcLambda[7,4]) + (matB[5,1] * mpcLambda[7,5]) + (matB[6,1] * mpcLambda[7,6]) + (matB[7,1] * mpcLambda[7,7]) + (matB[8,1] * mpcLambda[7,8]);
    mpcU[6,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,1] - (rMPC_PGD_Alpha * mpcGradU[6,1])));
    mpcGradU[6,2] := (matR[2,1] * mpcU[6,1]) + (matR[2,2] * mpcU[6,2]) + (matR[2,3] * mpcU[6,3]) + (matR[2,4] * mpcU[6,4])
                     + (matB[1,2] * mpcLambda[7,1]) + (matB[2,2] * mpcLambda[7,2]) + (matB[3,2] * mpcLambda[7,3]) + (matB[4,2] * mpcLambda[7,4]) + (matB[5,2] * mpcLambda[7,5]) + (matB[6,2] * mpcLambda[7,6]) + (matB[7,2] * mpcLambda[7,7]) + (matB[8,2] * mpcLambda[7,8]);
    mpcU[6,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,2] - (rMPC_PGD_Alpha * mpcGradU[6,2])));
    mpcGradU[6,3] := (matR[3,1] * mpcU[6,1]) + (matR[3,2] * mpcU[6,2]) + (matR[3,3] * mpcU[6,3]) + (matR[3,4] * mpcU[6,4])
                     + (matB[1,3] * mpcLambda[7,1]) + (matB[2,3] * mpcLambda[7,2]) + (matB[3,3] * mpcLambda[7,3]) + (matB[4,3] * mpcLambda[7,4]) + (matB[5,3] * mpcLambda[7,5]) + (matB[6,3] * mpcLambda[7,6]) + (matB[7,3] * mpcLambda[7,7]) + (matB[8,3] * mpcLambda[7,8]);
    mpcU[6,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,3] - (rMPC_PGD_Alpha * mpcGradU[6,3])));
    mpcGradU[6,4] := (matR[4,1] * mpcU[6,1]) + (matR[4,2] * mpcU[6,2]) + (matR[4,3] * mpcU[6,3]) + (matR[4,4] * mpcU[6,4])
                     + (matB[1,4] * mpcLambda[7,1]) + (matB[2,4] * mpcLambda[7,2]) + (matB[3,4] * mpcLambda[7,3]) + (matB[4,4] * mpcLambda[7,4]) + (matB[5,4] * mpcLambda[7,5]) + (matB[6,4] * mpcLambda[7,6]) + (matB[7,4] * mpcLambda[7,7]) + (matB[8,4] * mpcLambda[7,8]);
    mpcU[6,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,4] - (rMPC_PGD_Alpha * mpcGradU[6,4])));
    (* Gradient & Box Projection at Horizon Step k = 7 *)
    mpcGradU[7,1] := (matR[1,1] * mpcU[7,1]) + (matR[1,2] * mpcU[7,2]) + (matR[1,3] * mpcU[7,3]) + (matR[1,4] * mpcU[7,4])
                     + (matB[1,1] * mpcLambda[8,1]) + (matB[2,1] * mpcLambda[8,2]) + (matB[3,1] * mpcLambda[8,3]) + (matB[4,1] * mpcLambda[8,4]) + (matB[5,1] * mpcLambda[8,5]) + (matB[6,1] * mpcLambda[8,6]) + (matB[7,1] * mpcLambda[8,7]) + (matB[8,1] * mpcLambda[8,8]);
    mpcU[7,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,1] - (rMPC_PGD_Alpha * mpcGradU[7,1])));
    mpcGradU[7,2] := (matR[2,1] * mpcU[7,1]) + (matR[2,2] * mpcU[7,2]) + (matR[2,3] * mpcU[7,3]) + (matR[2,4] * mpcU[7,4])
                     + (matB[1,2] * mpcLambda[8,1]) + (matB[2,2] * mpcLambda[8,2]) + (matB[3,2] * mpcLambda[8,3]) + (matB[4,2] * mpcLambda[8,4]) + (matB[5,2] * mpcLambda[8,5]) + (matB[6,2] * mpcLambda[8,6]) + (matB[7,2] * mpcLambda[8,7]) + (matB[8,2] * mpcLambda[8,8]);
    mpcU[7,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,2] - (rMPC_PGD_Alpha * mpcGradU[7,2])));
    mpcGradU[7,3] := (matR[3,1] * mpcU[7,1]) + (matR[3,2] * mpcU[7,2]) + (matR[3,3] * mpcU[7,3]) + (matR[3,4] * mpcU[7,4])
                     + (matB[1,3] * mpcLambda[8,1]) + (matB[2,3] * mpcLambda[8,2]) + (matB[3,3] * mpcLambda[8,3]) + (matB[4,3] * mpcLambda[8,4]) + (matB[5,3] * mpcLambda[8,5]) + (matB[6,3] * mpcLambda[8,6]) + (matB[7,3] * mpcLambda[8,7]) + (matB[8,3] * mpcLambda[8,8]);
    mpcU[7,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,3] - (rMPC_PGD_Alpha * mpcGradU[7,3])));
    mpcGradU[7,4] := (matR[4,1] * mpcU[7,1]) + (matR[4,2] * mpcU[7,2]) + (matR[4,3] * mpcU[7,3]) + (matR[4,4] * mpcU[7,4])
                     + (matB[1,4] * mpcLambda[8,1]) + (matB[2,4] * mpcLambda[8,2]) + (matB[3,4] * mpcLambda[8,3]) + (matB[4,4] * mpcLambda[8,4]) + (matB[5,4] * mpcLambda[8,5]) + (matB[6,4] * mpcLambda[8,6]) + (matB[7,4] * mpcLambda[8,7]) + (matB[8,4] * mpcLambda[8,8]);
    mpcU[7,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,4] - (rMPC_PGD_Alpha * mpcGradU[7,4])));

    (* ====================================================================== *)
    (* MPC PGD ITERATION 2 OF 2 (EXPLICIT UNROLLED N=8 HORIZON)              *)
    (* ====================================================================== *)
    (* Forward State Trajectory Rollout k = 0..7 *)
    (* Horizon Step k = 0 -> 1 *)
    mpcX[1,1] := (matA[1,1] * mpcX[0,1]) + (matA[1,2] * mpcX[0,2]) + (matA[1,3] * mpcX[0,3]) + (matA[1,4] * mpcX[0,4]) + (matA[1,5] * mpcX[0,5]) + (matA[1,6] * mpcX[0,6]) + (matA[1,7] * mpcX[0,7]) + (matA[1,8] * mpcX[0,8])
                 + (matB[1,1] * mpcU[0,1]) + (matB[1,2] * mpcU[0,2]) + (matB[1,3] * mpcU[0,3]) + (matB[1,4] * mpcU[0,4]);
    mpcX[1,2] := (matA[2,1] * mpcX[0,1]) + (matA[2,2] * mpcX[0,2]) + (matA[2,3] * mpcX[0,3]) + (matA[2,4] * mpcX[0,4]) + (matA[2,5] * mpcX[0,5]) + (matA[2,6] * mpcX[0,6]) + (matA[2,7] * mpcX[0,7]) + (matA[2,8] * mpcX[0,8])
                 + (matB[2,1] * mpcU[0,1]) + (matB[2,2] * mpcU[0,2]) + (matB[2,3] * mpcU[0,3]) + (matB[2,4] * mpcU[0,4]);
    mpcX[1,3] := (matA[3,1] * mpcX[0,1]) + (matA[3,2] * mpcX[0,2]) + (matA[3,3] * mpcX[0,3]) + (matA[3,4] * mpcX[0,4]) + (matA[3,5] * mpcX[0,5]) + (matA[3,6] * mpcX[0,6]) + (matA[3,7] * mpcX[0,7]) + (matA[3,8] * mpcX[0,8])
                 + (matB[3,1] * mpcU[0,1]) + (matB[3,2] * mpcU[0,2]) + (matB[3,3] * mpcU[0,3]) + (matB[3,4] * mpcU[0,4]);
    mpcX[1,4] := (matA[4,1] * mpcX[0,1]) + (matA[4,2] * mpcX[0,2]) + (matA[4,3] * mpcX[0,3]) + (matA[4,4] * mpcX[0,4]) + (matA[4,5] * mpcX[0,5]) + (matA[4,6] * mpcX[0,6]) + (matA[4,7] * mpcX[0,7]) + (matA[4,8] * mpcX[0,8])
                 + (matB[4,1] * mpcU[0,1]) + (matB[4,2] * mpcU[0,2]) + (matB[4,3] * mpcU[0,3]) + (matB[4,4] * mpcU[0,4]);
    mpcX[1,5] := (matA[5,1] * mpcX[0,1]) + (matA[5,2] * mpcX[0,2]) + (matA[5,3] * mpcX[0,3]) + (matA[5,4] * mpcX[0,4]) + (matA[5,5] * mpcX[0,5]) + (matA[5,6] * mpcX[0,6]) + (matA[5,7] * mpcX[0,7]) + (matA[5,8] * mpcX[0,8])
                 + (matB[5,1] * mpcU[0,1]) + (matB[5,2] * mpcU[0,2]) + (matB[5,3] * mpcU[0,3]) + (matB[5,4] * mpcU[0,4]);
    mpcX[1,6] := (matA[6,1] * mpcX[0,1]) + (matA[6,2] * mpcX[0,2]) + (matA[6,3] * mpcX[0,3]) + (matA[6,4] * mpcX[0,4]) + (matA[6,5] * mpcX[0,5]) + (matA[6,6] * mpcX[0,6]) + (matA[6,7] * mpcX[0,7]) + (matA[6,8] * mpcX[0,8])
                 + (matB[6,1] * mpcU[0,1]) + (matB[6,2] * mpcU[0,2]) + (matB[6,3] * mpcU[0,3]) + (matB[6,4] * mpcU[0,4]);
    mpcX[1,7] := (matA[7,1] * mpcX[0,1]) + (matA[7,2] * mpcX[0,2]) + (matA[7,3] * mpcX[0,3]) + (matA[7,4] * mpcX[0,4]) + (matA[7,5] * mpcX[0,5]) + (matA[7,6] * mpcX[0,6]) + (matA[7,7] * mpcX[0,7]) + (matA[7,8] * mpcX[0,8])
                 + (matB[7,1] * mpcU[0,1]) + (matB[7,2] * mpcU[0,2]) + (matB[7,3] * mpcU[0,3]) + (matB[7,4] * mpcU[0,4]);
    mpcX[1,8] := (matA[8,1] * mpcX[0,1]) + (matA[8,2] * mpcX[0,2]) + (matA[8,3] * mpcX[0,3]) + (matA[8,4] * mpcX[0,4]) + (matA[8,5] * mpcX[0,5]) + (matA[8,6] * mpcX[0,6]) + (matA[8,7] * mpcX[0,7]) + (matA[8,8] * mpcX[0,8])
                 + (matB[8,1] * mpcU[0,1]) + (matB[8,2] * mpcU[0,2]) + (matB[8,3] * mpcU[0,3]) + (matB[8,4] * mpcU[0,4]);
    (* Horizon Step k = 1 -> 2 *)
    mpcX[2,1] := (matA[1,1] * mpcX[1,1]) + (matA[1,2] * mpcX[1,2]) + (matA[1,3] * mpcX[1,3]) + (matA[1,4] * mpcX[1,4]) + (matA[1,5] * mpcX[1,5]) + (matA[1,6] * mpcX[1,6]) + (matA[1,7] * mpcX[1,7]) + (matA[1,8] * mpcX[1,8])
                 + (matB[1,1] * mpcU[1,1]) + (matB[1,2] * mpcU[1,2]) + (matB[1,3] * mpcU[1,3]) + (matB[1,4] * mpcU[1,4]);
    mpcX[2,2] := (matA[2,1] * mpcX[1,1]) + (matA[2,2] * mpcX[1,2]) + (matA[2,3] * mpcX[1,3]) + (matA[2,4] * mpcX[1,4]) + (matA[2,5] * mpcX[1,5]) + (matA[2,6] * mpcX[1,6]) + (matA[2,7] * mpcX[1,7]) + (matA[2,8] * mpcX[1,8])
                 + (matB[2,1] * mpcU[1,1]) + (matB[2,2] * mpcU[1,2]) + (matB[2,3] * mpcU[1,3]) + (matB[2,4] * mpcU[1,4]);
    mpcX[2,3] := (matA[3,1] * mpcX[1,1]) + (matA[3,2] * mpcX[1,2]) + (matA[3,3] * mpcX[1,3]) + (matA[3,4] * mpcX[1,4]) + (matA[3,5] * mpcX[1,5]) + (matA[3,6] * mpcX[1,6]) + (matA[3,7] * mpcX[1,7]) + (matA[3,8] * mpcX[1,8])
                 + (matB[3,1] * mpcU[1,1]) + (matB[3,2] * mpcU[1,2]) + (matB[3,3] * mpcU[1,3]) + (matB[3,4] * mpcU[1,4]);
    mpcX[2,4] := (matA[4,1] * mpcX[1,1]) + (matA[4,2] * mpcX[1,2]) + (matA[4,3] * mpcX[1,3]) + (matA[4,4] * mpcX[1,4]) + (matA[4,5] * mpcX[1,5]) + (matA[4,6] * mpcX[1,6]) + (matA[4,7] * mpcX[1,7]) + (matA[4,8] * mpcX[1,8])
                 + (matB[4,1] * mpcU[1,1]) + (matB[4,2] * mpcU[1,2]) + (matB[4,3] * mpcU[1,3]) + (matB[4,4] * mpcU[1,4]);
    mpcX[2,5] := (matA[5,1] * mpcX[1,1]) + (matA[5,2] * mpcX[1,2]) + (matA[5,3] * mpcX[1,3]) + (matA[5,4] * mpcX[1,4]) + (matA[5,5] * mpcX[1,5]) + (matA[5,6] * mpcX[1,6]) + (matA[5,7] * mpcX[1,7]) + (matA[5,8] * mpcX[1,8])
                 + (matB[5,1] * mpcU[1,1]) + (matB[5,2] * mpcU[1,2]) + (matB[5,3] * mpcU[1,3]) + (matB[5,4] * mpcU[1,4]);
    mpcX[2,6] := (matA[6,1] * mpcX[1,1]) + (matA[6,2] * mpcX[1,2]) + (matA[6,3] * mpcX[1,3]) + (matA[6,4] * mpcX[1,4]) + (matA[6,5] * mpcX[1,5]) + (matA[6,6] * mpcX[1,6]) + (matA[6,7] * mpcX[1,7]) + (matA[6,8] * mpcX[1,8])
                 + (matB[6,1] * mpcU[1,1]) + (matB[6,2] * mpcU[1,2]) + (matB[6,3] * mpcU[1,3]) + (matB[6,4] * mpcU[1,4]);
    mpcX[2,7] := (matA[7,1] * mpcX[1,1]) + (matA[7,2] * mpcX[1,2]) + (matA[7,3] * mpcX[1,3]) + (matA[7,4] * mpcX[1,4]) + (matA[7,5] * mpcX[1,5]) + (matA[7,6] * mpcX[1,6]) + (matA[7,7] * mpcX[1,7]) + (matA[7,8] * mpcX[1,8])
                 + (matB[7,1] * mpcU[1,1]) + (matB[7,2] * mpcU[1,2]) + (matB[7,3] * mpcU[1,3]) + (matB[7,4] * mpcU[1,4]);
    mpcX[2,8] := (matA[8,1] * mpcX[1,1]) + (matA[8,2] * mpcX[1,2]) + (matA[8,3] * mpcX[1,3]) + (matA[8,4] * mpcX[1,4]) + (matA[8,5] * mpcX[1,5]) + (matA[8,6] * mpcX[1,6]) + (matA[8,7] * mpcX[1,7]) + (matA[8,8] * mpcX[1,8])
                 + (matB[8,1] * mpcU[1,1]) + (matB[8,2] * mpcU[1,2]) + (matB[8,3] * mpcU[1,3]) + (matB[8,4] * mpcU[1,4]);
    (* Horizon Step k = 2 -> 3 *)
    mpcX[3,1] := (matA[1,1] * mpcX[2,1]) + (matA[1,2] * mpcX[2,2]) + (matA[1,3] * mpcX[2,3]) + (matA[1,4] * mpcX[2,4]) + (matA[1,5] * mpcX[2,5]) + (matA[1,6] * mpcX[2,6]) + (matA[1,7] * mpcX[2,7]) + (matA[1,8] * mpcX[2,8])
                 + (matB[1,1] * mpcU[2,1]) + (matB[1,2] * mpcU[2,2]) + (matB[1,3] * mpcU[2,3]) + (matB[1,4] * mpcU[2,4]);
    mpcX[3,2] := (matA[2,1] * mpcX[2,1]) + (matA[2,2] * mpcX[2,2]) + (matA[2,3] * mpcX[2,3]) + (matA[2,4] * mpcX[2,4]) + (matA[2,5] * mpcX[2,5]) + (matA[2,6] * mpcX[2,6]) + (matA[2,7] * mpcX[2,7]) + (matA[2,8] * mpcX[2,8])
                 + (matB[2,1] * mpcU[2,1]) + (matB[2,2] * mpcU[2,2]) + (matB[2,3] * mpcU[2,3]) + (matB[2,4] * mpcU[2,4]);
    mpcX[3,3] := (matA[3,1] * mpcX[2,1]) + (matA[3,2] * mpcX[2,2]) + (matA[3,3] * mpcX[2,3]) + (matA[3,4] * mpcX[2,4]) + (matA[3,5] * mpcX[2,5]) + (matA[3,6] * mpcX[2,6]) + (matA[3,7] * mpcX[2,7]) + (matA[3,8] * mpcX[2,8])
                 + (matB[3,1] * mpcU[2,1]) + (matB[3,2] * mpcU[2,2]) + (matB[3,3] * mpcU[2,3]) + (matB[3,4] * mpcU[2,4]);
    mpcX[3,4] := (matA[4,1] * mpcX[2,1]) + (matA[4,2] * mpcX[2,2]) + (matA[4,3] * mpcX[2,3]) + (matA[4,4] * mpcX[2,4]) + (matA[4,5] * mpcX[2,5]) + (matA[4,6] * mpcX[2,6]) + (matA[4,7] * mpcX[2,7]) + (matA[4,8] * mpcX[2,8])
                 + (matB[4,1] * mpcU[2,1]) + (matB[4,2] * mpcU[2,2]) + (matB[4,3] * mpcU[2,3]) + (matB[4,4] * mpcU[2,4]);
    mpcX[3,5] := (matA[5,1] * mpcX[2,1]) + (matA[5,2] * mpcX[2,2]) + (matA[5,3] * mpcX[2,3]) + (matA[5,4] * mpcX[2,4]) + (matA[5,5] * mpcX[2,5]) + (matA[5,6] * mpcX[2,6]) + (matA[5,7] * mpcX[2,7]) + (matA[5,8] * mpcX[2,8])
                 + (matB[5,1] * mpcU[2,1]) + (matB[5,2] * mpcU[2,2]) + (matB[5,3] * mpcU[2,3]) + (matB[5,4] * mpcU[2,4]);
    mpcX[3,6] := (matA[6,1] * mpcX[2,1]) + (matA[6,2] * mpcX[2,2]) + (matA[6,3] * mpcX[2,3]) + (matA[6,4] * mpcX[2,4]) + (matA[6,5] * mpcX[2,5]) + (matA[6,6] * mpcX[2,6]) + (matA[6,7] * mpcX[2,7]) + (matA[6,8] * mpcX[2,8])
                 + (matB[6,1] * mpcU[2,1]) + (matB[6,2] * mpcU[2,2]) + (matB[6,3] * mpcU[2,3]) + (matB[6,4] * mpcU[2,4]);
    mpcX[3,7] := (matA[7,1] * mpcX[2,1]) + (matA[7,2] * mpcX[2,2]) + (matA[7,3] * mpcX[2,3]) + (matA[7,4] * mpcX[2,4]) + (matA[7,5] * mpcX[2,5]) + (matA[7,6] * mpcX[2,6]) + (matA[7,7] * mpcX[2,7]) + (matA[7,8] * mpcX[2,8])
                 + (matB[7,1] * mpcU[2,1]) + (matB[7,2] * mpcU[2,2]) + (matB[7,3] * mpcU[2,3]) + (matB[7,4] * mpcU[2,4]);
    mpcX[3,8] := (matA[8,1] * mpcX[2,1]) + (matA[8,2] * mpcX[2,2]) + (matA[8,3] * mpcX[2,3]) + (matA[8,4] * mpcX[2,4]) + (matA[8,5] * mpcX[2,5]) + (matA[8,6] * mpcX[2,6]) + (matA[8,7] * mpcX[2,7]) + (matA[8,8] * mpcX[2,8])
                 + (matB[8,1] * mpcU[2,1]) + (matB[8,2] * mpcU[2,2]) + (matB[8,3] * mpcU[2,3]) + (matB[8,4] * mpcU[2,4]);
    (* Horizon Step k = 3 -> 4 *)
    mpcX[4,1] := (matA[1,1] * mpcX[3,1]) + (matA[1,2] * mpcX[3,2]) + (matA[1,3] * mpcX[3,3]) + (matA[1,4] * mpcX[3,4]) + (matA[1,5] * mpcX[3,5]) + (matA[1,6] * mpcX[3,6]) + (matA[1,7] * mpcX[3,7]) + (matA[1,8] * mpcX[3,8])
                 + (matB[1,1] * mpcU[3,1]) + (matB[1,2] * mpcU[3,2]) + (matB[1,3] * mpcU[3,3]) + (matB[1,4] * mpcU[3,4]);
    mpcX[4,2] := (matA[2,1] * mpcX[3,1]) + (matA[2,2] * mpcX[3,2]) + (matA[2,3] * mpcX[3,3]) + (matA[2,4] * mpcX[3,4]) + (matA[2,5] * mpcX[3,5]) + (matA[2,6] * mpcX[3,6]) + (matA[2,7] * mpcX[3,7]) + (matA[2,8] * mpcX[3,8])
                 + (matB[2,1] * mpcU[3,1]) + (matB[2,2] * mpcU[3,2]) + (matB[2,3] * mpcU[3,3]) + (matB[2,4] * mpcU[3,4]);
    mpcX[4,3] := (matA[3,1] * mpcX[3,1]) + (matA[3,2] * mpcX[3,2]) + (matA[3,3] * mpcX[3,3]) + (matA[3,4] * mpcX[3,4]) + (matA[3,5] * mpcX[3,5]) + (matA[3,6] * mpcX[3,6]) + (matA[3,7] * mpcX[3,7]) + (matA[3,8] * mpcX[3,8])
                 + (matB[3,1] * mpcU[3,1]) + (matB[3,2] * mpcU[3,2]) + (matB[3,3] * mpcU[3,3]) + (matB[3,4] * mpcU[3,4]);
    mpcX[4,4] := (matA[4,1] * mpcX[3,1]) + (matA[4,2] * mpcX[3,2]) + (matA[4,3] * mpcX[3,3]) + (matA[4,4] * mpcX[3,4]) + (matA[4,5] * mpcX[3,5]) + (matA[4,6] * mpcX[3,6]) + (matA[4,7] * mpcX[3,7]) + (matA[4,8] * mpcX[3,8])
                 + (matB[4,1] * mpcU[3,1]) + (matB[4,2] * mpcU[3,2]) + (matB[4,3] * mpcU[3,3]) + (matB[4,4] * mpcU[3,4]);
    mpcX[4,5] := (matA[5,1] * mpcX[3,1]) + (matA[5,2] * mpcX[3,2]) + (matA[5,3] * mpcX[3,3]) + (matA[5,4] * mpcX[3,4]) + (matA[5,5] * mpcX[3,5]) + (matA[5,6] * mpcX[3,6]) + (matA[5,7] * mpcX[3,7]) + (matA[5,8] * mpcX[3,8])
                 + (matB[5,1] * mpcU[3,1]) + (matB[5,2] * mpcU[3,2]) + (matB[5,3] * mpcU[3,3]) + (matB[5,4] * mpcU[3,4]);
    mpcX[4,6] := (matA[6,1] * mpcX[3,1]) + (matA[6,2] * mpcX[3,2]) + (matA[6,3] * mpcX[3,3]) + (matA[6,4] * mpcX[3,4]) + (matA[6,5] * mpcX[3,5]) + (matA[6,6] * mpcX[3,6]) + (matA[6,7] * mpcX[3,7]) + (matA[6,8] * mpcX[3,8])
                 + (matB[6,1] * mpcU[3,1]) + (matB[6,2] * mpcU[3,2]) + (matB[6,3] * mpcU[3,3]) + (matB[6,4] * mpcU[3,4]);
    mpcX[4,7] := (matA[7,1] * mpcX[3,1]) + (matA[7,2] * mpcX[3,2]) + (matA[7,3] * mpcX[3,3]) + (matA[7,4] * mpcX[3,4]) + (matA[7,5] * mpcX[3,5]) + (matA[7,6] * mpcX[3,6]) + (matA[7,7] * mpcX[3,7]) + (matA[7,8] * mpcX[3,8])
                 + (matB[7,1] * mpcU[3,1]) + (matB[7,2] * mpcU[3,2]) + (matB[7,3] * mpcU[3,3]) + (matB[7,4] * mpcU[3,4]);
    mpcX[4,8] := (matA[8,1] * mpcX[3,1]) + (matA[8,2] * mpcX[3,2]) + (matA[8,3] * mpcX[3,3]) + (matA[8,4] * mpcX[3,4]) + (matA[8,5] * mpcX[3,5]) + (matA[8,6] * mpcX[3,6]) + (matA[8,7] * mpcX[3,7]) + (matA[8,8] * mpcX[3,8])
                 + (matB[8,1] * mpcU[3,1]) + (matB[8,2] * mpcU[3,2]) + (matB[8,3] * mpcU[3,3]) + (matB[8,4] * mpcU[3,4]);
    (* Horizon Step k = 4 -> 5 *)
    mpcX[5,1] := (matA[1,1] * mpcX[4,1]) + (matA[1,2] * mpcX[4,2]) + (matA[1,3] * mpcX[4,3]) + (matA[1,4] * mpcX[4,4]) + (matA[1,5] * mpcX[4,5]) + (matA[1,6] * mpcX[4,6]) + (matA[1,7] * mpcX[4,7]) + (matA[1,8] * mpcX[4,8])
                 + (matB[1,1] * mpcU[4,1]) + (matB[1,2] * mpcU[4,2]) + (matB[1,3] * mpcU[4,3]) + (matB[1,4] * mpcU[4,4]);
    mpcX[5,2] := (matA[2,1] * mpcX[4,1]) + (matA[2,2] * mpcX[4,2]) + (matA[2,3] * mpcX[4,3]) + (matA[2,4] * mpcX[4,4]) + (matA[2,5] * mpcX[4,5]) + (matA[2,6] * mpcX[4,6]) + (matA[2,7] * mpcX[4,7]) + (matA[2,8] * mpcX[4,8])
                 + (matB[2,1] * mpcU[4,1]) + (matB[2,2] * mpcU[4,2]) + (matB[2,3] * mpcU[4,3]) + (matB[2,4] * mpcU[4,4]);
    mpcX[5,3] := (matA[3,1] * mpcX[4,1]) + (matA[3,2] * mpcX[4,2]) + (matA[3,3] * mpcX[4,3]) + (matA[3,4] * mpcX[4,4]) + (matA[3,5] * mpcX[4,5]) + (matA[3,6] * mpcX[4,6]) + (matA[3,7] * mpcX[4,7]) + (matA[3,8] * mpcX[4,8])
                 + (matB[3,1] * mpcU[4,1]) + (matB[3,2] * mpcU[4,2]) + (matB[3,3] * mpcU[4,3]) + (matB[3,4] * mpcU[4,4]);
    mpcX[5,4] := (matA[4,1] * mpcX[4,1]) + (matA[4,2] * mpcX[4,2]) + (matA[4,3] * mpcX[4,3]) + (matA[4,4] * mpcX[4,4]) + (matA[4,5] * mpcX[4,5]) + (matA[4,6] * mpcX[4,6]) + (matA[4,7] * mpcX[4,7]) + (matA[4,8] * mpcX[4,8])
                 + (matB[4,1] * mpcU[4,1]) + (matB[4,2] * mpcU[4,2]) + (matB[4,3] * mpcU[4,3]) + (matB[4,4] * mpcU[4,4]);
    mpcX[5,5] := (matA[5,1] * mpcX[4,1]) + (matA[5,2] * mpcX[4,2]) + (matA[5,3] * mpcX[4,3]) + (matA[5,4] * mpcX[4,4]) + (matA[5,5] * mpcX[4,5]) + (matA[5,6] * mpcX[4,6]) + (matA[5,7] * mpcX[4,7]) + (matA[5,8] * mpcX[4,8])
                 + (matB[5,1] * mpcU[4,1]) + (matB[5,2] * mpcU[4,2]) + (matB[5,3] * mpcU[4,3]) + (matB[5,4] * mpcU[4,4]);
    mpcX[5,6] := (matA[6,1] * mpcX[4,1]) + (matA[6,2] * mpcX[4,2]) + (matA[6,3] * mpcX[4,3]) + (matA[6,4] * mpcX[4,4]) + (matA[6,5] * mpcX[4,5]) + (matA[6,6] * mpcX[4,6]) + (matA[6,7] * mpcX[4,7]) + (matA[6,8] * mpcX[4,8])
                 + (matB[6,1] * mpcU[4,1]) + (matB[6,2] * mpcU[4,2]) + (matB[6,3] * mpcU[4,3]) + (matB[6,4] * mpcU[4,4]);
    mpcX[5,7] := (matA[7,1] * mpcX[4,1]) + (matA[7,2] * mpcX[4,2]) + (matA[7,3] * mpcX[4,3]) + (matA[7,4] * mpcX[4,4]) + (matA[7,5] * mpcX[4,5]) + (matA[7,6] * mpcX[4,6]) + (matA[7,7] * mpcX[4,7]) + (matA[7,8] * mpcX[4,8])
                 + (matB[7,1] * mpcU[4,1]) + (matB[7,2] * mpcU[4,2]) + (matB[7,3] * mpcU[4,3]) + (matB[7,4] * mpcU[4,4]);
    mpcX[5,8] := (matA[8,1] * mpcX[4,1]) + (matA[8,2] * mpcX[4,2]) + (matA[8,3] * mpcX[4,3]) + (matA[8,4] * mpcX[4,4]) + (matA[8,5] * mpcX[4,5]) + (matA[8,6] * mpcX[4,6]) + (matA[8,7] * mpcX[4,7]) + (matA[8,8] * mpcX[4,8])
                 + (matB[8,1] * mpcU[4,1]) + (matB[8,2] * mpcU[4,2]) + (matB[8,3] * mpcU[4,3]) + (matB[8,4] * mpcU[4,4]);
    (* Horizon Step k = 5 -> 6 *)
    mpcX[6,1] := (matA[1,1] * mpcX[5,1]) + (matA[1,2] * mpcX[5,2]) + (matA[1,3] * mpcX[5,3]) + (matA[1,4] * mpcX[5,4]) + (matA[1,5] * mpcX[5,5]) + (matA[1,6] * mpcX[5,6]) + (matA[1,7] * mpcX[5,7]) + (matA[1,8] * mpcX[5,8])
                 + (matB[1,1] * mpcU[5,1]) + (matB[1,2] * mpcU[5,2]) + (matB[1,3] * mpcU[5,3]) + (matB[1,4] * mpcU[5,4]);
    mpcX[6,2] := (matA[2,1] * mpcX[5,1]) + (matA[2,2] * mpcX[5,2]) + (matA[2,3] * mpcX[5,3]) + (matA[2,4] * mpcX[5,4]) + (matA[2,5] * mpcX[5,5]) + (matA[2,6] * mpcX[5,6]) + (matA[2,7] * mpcX[5,7]) + (matA[2,8] * mpcX[5,8])
                 + (matB[2,1] * mpcU[5,1]) + (matB[2,2] * mpcU[5,2]) + (matB[2,3] * mpcU[5,3]) + (matB[2,4] * mpcU[5,4]);
    mpcX[6,3] := (matA[3,1] * mpcX[5,1]) + (matA[3,2] * mpcX[5,2]) + (matA[3,3] * mpcX[5,3]) + (matA[3,4] * mpcX[5,4]) + (matA[3,5] * mpcX[5,5]) + (matA[3,6] * mpcX[5,6]) + (matA[3,7] * mpcX[5,7]) + (matA[3,8] * mpcX[5,8])
                 + (matB[3,1] * mpcU[5,1]) + (matB[3,2] * mpcU[5,2]) + (matB[3,3] * mpcU[5,3]) + (matB[3,4] * mpcU[5,4]);
    mpcX[6,4] := (matA[4,1] * mpcX[5,1]) + (matA[4,2] * mpcX[5,2]) + (matA[4,3] * mpcX[5,3]) + (matA[4,4] * mpcX[5,4]) + (matA[4,5] * mpcX[5,5]) + (matA[4,6] * mpcX[5,6]) + (matA[4,7] * mpcX[5,7]) + (matA[4,8] * mpcX[5,8])
                 + (matB[4,1] * mpcU[5,1]) + (matB[4,2] * mpcU[5,2]) + (matB[4,3] * mpcU[5,3]) + (matB[4,4] * mpcU[5,4]);
    mpcX[6,5] := (matA[5,1] * mpcX[5,1]) + (matA[5,2] * mpcX[5,2]) + (matA[5,3] * mpcX[5,3]) + (matA[5,4] * mpcX[5,4]) + (matA[5,5] * mpcX[5,5]) + (matA[5,6] * mpcX[5,6]) + (matA[5,7] * mpcX[5,7]) + (matA[5,8] * mpcX[5,8])
                 + (matB[5,1] * mpcU[5,1]) + (matB[5,2] * mpcU[5,2]) + (matB[5,3] * mpcU[5,3]) + (matB[5,4] * mpcU[5,4]);
    mpcX[6,6] := (matA[6,1] * mpcX[5,1]) + (matA[6,2] * mpcX[5,2]) + (matA[6,3] * mpcX[5,3]) + (matA[6,4] * mpcX[5,4]) + (matA[6,5] * mpcX[5,5]) + (matA[6,6] * mpcX[5,6]) + (matA[6,7] * mpcX[5,7]) + (matA[6,8] * mpcX[5,8])
                 + (matB[6,1] * mpcU[5,1]) + (matB[6,2] * mpcU[5,2]) + (matB[6,3] * mpcU[5,3]) + (matB[6,4] * mpcU[5,4]);
    mpcX[6,7] := (matA[7,1] * mpcX[5,1]) + (matA[7,2] * mpcX[5,2]) + (matA[7,3] * mpcX[5,3]) + (matA[7,4] * mpcX[5,4]) + (matA[7,5] * mpcX[5,5]) + (matA[7,6] * mpcX[5,6]) + (matA[7,7] * mpcX[5,7]) + (matA[7,8] * mpcX[5,8])
                 + (matB[7,1] * mpcU[5,1]) + (matB[7,2] * mpcU[5,2]) + (matB[7,3] * mpcU[5,3]) + (matB[7,4] * mpcU[5,4]);
    mpcX[6,8] := (matA[8,1] * mpcX[5,1]) + (matA[8,2] * mpcX[5,2]) + (matA[8,3] * mpcX[5,3]) + (matA[8,4] * mpcX[5,4]) + (matA[8,5] * mpcX[5,5]) + (matA[8,6] * mpcX[5,6]) + (matA[8,7] * mpcX[5,7]) + (matA[8,8] * mpcX[5,8])
                 + (matB[8,1] * mpcU[5,1]) + (matB[8,2] * mpcU[5,2]) + (matB[8,3] * mpcU[5,3]) + (matB[8,4] * mpcU[5,4]);
    (* Horizon Step k = 6 -> 7 *)
    mpcX[7,1] := (matA[1,1] * mpcX[6,1]) + (matA[1,2] * mpcX[6,2]) + (matA[1,3] * mpcX[6,3]) + (matA[1,4] * mpcX[6,4]) + (matA[1,5] * mpcX[6,5]) + (matA[1,6] * mpcX[6,6]) + (matA[1,7] * mpcX[6,7]) + (matA[1,8] * mpcX[6,8])
                 + (matB[1,1] * mpcU[6,1]) + (matB[1,2] * mpcU[6,2]) + (matB[1,3] * mpcU[6,3]) + (matB[1,4] * mpcU[6,4]);
    mpcX[7,2] := (matA[2,1] * mpcX[6,1]) + (matA[2,2] * mpcX[6,2]) + (matA[2,3] * mpcX[6,3]) + (matA[2,4] * mpcX[6,4]) + (matA[2,5] * mpcX[6,5]) + (matA[2,6] * mpcX[6,6]) + (matA[2,7] * mpcX[6,7]) + (matA[2,8] * mpcX[6,8])
                 + (matB[2,1] * mpcU[6,1]) + (matB[2,2] * mpcU[6,2]) + (matB[2,3] * mpcU[6,3]) + (matB[2,4] * mpcU[6,4]);
    mpcX[7,3] := (matA[3,1] * mpcX[6,1]) + (matA[3,2] * mpcX[6,2]) + (matA[3,3] * mpcX[6,3]) + (matA[3,4] * mpcX[6,4]) + (matA[3,5] * mpcX[6,5]) + (matA[3,6] * mpcX[6,6]) + (matA[3,7] * mpcX[6,7]) + (matA[3,8] * mpcX[6,8])
                 + (matB[3,1] * mpcU[6,1]) + (matB[3,2] * mpcU[6,2]) + (matB[3,3] * mpcU[6,3]) + (matB[3,4] * mpcU[6,4]);
    mpcX[7,4] := (matA[4,1] * mpcX[6,1]) + (matA[4,2] * mpcX[6,2]) + (matA[4,3] * mpcX[6,3]) + (matA[4,4] * mpcX[6,4]) + (matA[4,5] * mpcX[6,5]) + (matA[4,6] * mpcX[6,6]) + (matA[4,7] * mpcX[6,7]) + (matA[4,8] * mpcX[6,8])
                 + (matB[4,1] * mpcU[6,1]) + (matB[4,2] * mpcU[6,2]) + (matB[4,3] * mpcU[6,3]) + (matB[4,4] * mpcU[6,4]);
    mpcX[7,5] := (matA[5,1] * mpcX[6,1]) + (matA[5,2] * mpcX[6,2]) + (matA[5,3] * mpcX[6,3]) + (matA[5,4] * mpcX[6,4]) + (matA[5,5] * mpcX[6,5]) + (matA[5,6] * mpcX[6,6]) + (matA[5,7] * mpcX[6,7]) + (matA[5,8] * mpcX[6,8])
                 + (matB[5,1] * mpcU[6,1]) + (matB[5,2] * mpcU[6,2]) + (matB[5,3] * mpcU[6,3]) + (matB[5,4] * mpcU[6,4]);
    mpcX[7,6] := (matA[6,1] * mpcX[6,1]) + (matA[6,2] * mpcX[6,2]) + (matA[6,3] * mpcX[6,3]) + (matA[6,4] * mpcX[6,4]) + (matA[6,5] * mpcX[6,5]) + (matA[6,6] * mpcX[6,6]) + (matA[6,7] * mpcX[6,7]) + (matA[6,8] * mpcX[6,8])
                 + (matB[6,1] * mpcU[6,1]) + (matB[6,2] * mpcU[6,2]) + (matB[6,3] * mpcU[6,3]) + (matB[6,4] * mpcU[6,4]);
    mpcX[7,7] := (matA[7,1] * mpcX[6,1]) + (matA[7,2] * mpcX[6,2]) + (matA[7,3] * mpcX[6,3]) + (matA[7,4] * mpcX[6,4]) + (matA[7,5] * mpcX[6,5]) + (matA[7,6] * mpcX[6,6]) + (matA[7,7] * mpcX[6,7]) + (matA[7,8] * mpcX[6,8])
                 + (matB[7,1] * mpcU[6,1]) + (matB[7,2] * mpcU[6,2]) + (matB[7,3] * mpcU[6,3]) + (matB[7,4] * mpcU[6,4]);
    mpcX[7,8] := (matA[8,1] * mpcX[6,1]) + (matA[8,2] * mpcX[6,2]) + (matA[8,3] * mpcX[6,3]) + (matA[8,4] * mpcX[6,4]) + (matA[8,5] * mpcX[6,5]) + (matA[8,6] * mpcX[6,6]) + (matA[8,7] * mpcX[6,7]) + (matA[8,8] * mpcX[6,8])
                 + (matB[8,1] * mpcU[6,1]) + (matB[8,2] * mpcU[6,2]) + (matB[8,3] * mpcU[6,3]) + (matB[8,4] * mpcU[6,4]);
    (* Horizon Step k = 7 -> 8 *)
    mpcX[8,1] := (matA[1,1] * mpcX[7,1]) + (matA[1,2] * mpcX[7,2]) + (matA[1,3] * mpcX[7,3]) + (matA[1,4] * mpcX[7,4]) + (matA[1,5] * mpcX[7,5]) + (matA[1,6] * mpcX[7,6]) + (matA[1,7] * mpcX[7,7]) + (matA[1,8] * mpcX[7,8])
                 + (matB[1,1] * mpcU[7,1]) + (matB[1,2] * mpcU[7,2]) + (matB[1,3] * mpcU[7,3]) + (matB[1,4] * mpcU[7,4]);
    mpcX[8,2] := (matA[2,1] * mpcX[7,1]) + (matA[2,2] * mpcX[7,2]) + (matA[2,3] * mpcX[7,3]) + (matA[2,4] * mpcX[7,4]) + (matA[2,5] * mpcX[7,5]) + (matA[2,6] * mpcX[7,6]) + (matA[2,7] * mpcX[7,7]) + (matA[2,8] * mpcX[7,8])
                 + (matB[2,1] * mpcU[7,1]) + (matB[2,2] * mpcU[7,2]) + (matB[2,3] * mpcU[7,3]) + (matB[2,4] * mpcU[7,4]);
    mpcX[8,3] := (matA[3,1] * mpcX[7,1]) + (matA[3,2] * mpcX[7,2]) + (matA[3,3] * mpcX[7,3]) + (matA[3,4] * mpcX[7,4]) + (matA[3,5] * mpcX[7,5]) + (matA[3,6] * mpcX[7,6]) + (matA[3,7] * mpcX[7,7]) + (matA[3,8] * mpcX[7,8])
                 + (matB[3,1] * mpcU[7,1]) + (matB[3,2] * mpcU[7,2]) + (matB[3,3] * mpcU[7,3]) + (matB[3,4] * mpcU[7,4]);
    mpcX[8,4] := (matA[4,1] * mpcX[7,1]) + (matA[4,2] * mpcX[7,2]) + (matA[4,3] * mpcX[7,3]) + (matA[4,4] * mpcX[7,4]) + (matA[4,5] * mpcX[7,5]) + (matA[4,6] * mpcX[7,6]) + (matA[4,7] * mpcX[7,7]) + (matA[4,8] * mpcX[7,8])
                 + (matB[4,1] * mpcU[7,1]) + (matB[4,2] * mpcU[7,2]) + (matB[4,3] * mpcU[7,3]) + (matB[4,4] * mpcU[7,4]);
    mpcX[8,5] := (matA[5,1] * mpcX[7,1]) + (matA[5,2] * mpcX[7,2]) + (matA[5,3] * mpcX[7,3]) + (matA[5,4] * mpcX[7,4]) + (matA[5,5] * mpcX[7,5]) + (matA[5,6] * mpcX[7,6]) + (matA[5,7] * mpcX[7,7]) + (matA[5,8] * mpcX[7,8])
                 + (matB[5,1] * mpcU[7,1]) + (matB[5,2] * mpcU[7,2]) + (matB[5,3] * mpcU[7,3]) + (matB[5,4] * mpcU[7,4]);
    mpcX[8,6] := (matA[6,1] * mpcX[7,1]) + (matA[6,2] * mpcX[7,2]) + (matA[6,3] * mpcX[7,3]) + (matA[6,4] * mpcX[7,4]) + (matA[6,5] * mpcX[7,5]) + (matA[6,6] * mpcX[7,6]) + (matA[6,7] * mpcX[7,7]) + (matA[6,8] * mpcX[7,8])
                 + (matB[6,1] * mpcU[7,1]) + (matB[6,2] * mpcU[7,2]) + (matB[6,3] * mpcU[7,3]) + (matB[6,4] * mpcU[7,4]);
    mpcX[8,7] := (matA[7,1] * mpcX[7,1]) + (matA[7,2] * mpcX[7,2]) + (matA[7,3] * mpcX[7,3]) + (matA[7,4] * mpcX[7,4]) + (matA[7,5] * mpcX[7,5]) + (matA[7,6] * mpcX[7,6]) + (matA[7,7] * mpcX[7,7]) + (matA[7,8] * mpcX[7,8])
                 + (matB[7,1] * mpcU[7,1]) + (matB[7,2] * mpcU[7,2]) + (matB[7,3] * mpcU[7,3]) + (matB[7,4] * mpcU[7,4]);
    mpcX[8,8] := (matA[8,1] * mpcX[7,1]) + (matA[8,2] * mpcX[7,2]) + (matA[8,3] * mpcX[7,3]) + (matA[8,4] * mpcX[7,4]) + (matA[8,5] * mpcX[7,5]) + (matA[8,6] * mpcX[7,6]) + (matA[8,7] * mpcX[7,7]) + (matA[8,8] * mpcX[7,8])
                 + (matB[8,1] * mpcU[7,1]) + (matB[8,2] * mpcU[7,2]) + (matB[8,3] * mpcU[7,3]) + (matB[8,4] * mpcU[7,4]);

    (* Terminal Adjoint Co-State Boundary Condition: lambda[8] = P_term * (x[8] - x_ref) *)
    mpcLambda[8,1] := (matP_Term[1,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[1,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[1,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[1,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[1,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[1,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[1,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[1,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,2] := (matP_Term[2,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[2,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[2,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[2,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[2,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[2,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[2,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[2,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,3] := (matP_Term[3,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[3,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[3,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[3,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[3,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[3,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[3,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[3,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,4] := (matP_Term[4,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[4,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[4,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[4,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[4,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[4,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[4,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[4,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,5] := (matP_Term[5,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[5,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[5,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[5,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[5,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[5,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[5,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[5,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,6] := (matP_Term[6,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[6,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[6,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[6,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[6,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[6,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[6,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[6,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,7] := (matP_Term[7,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[7,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[7,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[7,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[7,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[7,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[7,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[7,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,8] := (matP_Term[8,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[8,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[8,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[8,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[8,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[8,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[8,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[8,8] * (mpcX[8,8] - vecX_ref[8]));

    (* Backward Adjoint Co-State Propagation k = 7 DOWNTO 0: lambda[k] = Q*(x[k]-x_ref) + A^T*lambda[k+1] *)
    (* Adjoint Step k = 7 *)
    mpcLambda[7,1] := (matQ[1,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[8,1]) + (matA[2,1] * mpcLambda[8,2]) + (matA[3,1] * mpcLambda[8,3]) + (matA[4,1] * mpcLambda[8,4]) + (matA[5,1] * mpcLambda[8,5]) + (matA[6,1] * mpcLambda[8,6]) + (matA[7,1] * mpcLambda[8,7]) + (matA[8,1] * mpcLambda[8,8]);
    mpcLambda[7,2] := (matQ[2,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[8,1]) + (matA[2,2] * mpcLambda[8,2]) + (matA[3,2] * mpcLambda[8,3]) + (matA[4,2] * mpcLambda[8,4]) + (matA[5,2] * mpcLambda[8,5]) + (matA[6,2] * mpcLambda[8,6]) + (matA[7,2] * mpcLambda[8,7]) + (matA[8,2] * mpcLambda[8,8]);
    mpcLambda[7,3] := (matQ[3,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[8,1]) + (matA[2,3] * mpcLambda[8,2]) + (matA[3,3] * mpcLambda[8,3]) + (matA[4,3] * mpcLambda[8,4]) + (matA[5,3] * mpcLambda[8,5]) + (matA[6,3] * mpcLambda[8,6]) + (matA[7,3] * mpcLambda[8,7]) + (matA[8,3] * mpcLambda[8,8]);
    mpcLambda[7,4] := (matQ[4,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[8,1]) + (matA[2,4] * mpcLambda[8,2]) + (matA[3,4] * mpcLambda[8,3]) + (matA[4,4] * mpcLambda[8,4]) + (matA[5,4] * mpcLambda[8,5]) + (matA[6,4] * mpcLambda[8,6]) + (matA[7,4] * mpcLambda[8,7]) + (matA[8,4] * mpcLambda[8,8]);
    mpcLambda[7,5] := (matQ[5,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[8,1]) + (matA[2,5] * mpcLambda[8,2]) + (matA[3,5] * mpcLambda[8,3]) + (matA[4,5] * mpcLambda[8,4]) + (matA[5,5] * mpcLambda[8,5]) + (matA[6,5] * mpcLambda[8,6]) + (matA[7,5] * mpcLambda[8,7]) + (matA[8,5] * mpcLambda[8,8]);
    mpcLambda[7,6] := (matQ[6,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[8,1]) + (matA[2,6] * mpcLambda[8,2]) + (matA[3,6] * mpcLambda[8,3]) + (matA[4,6] * mpcLambda[8,4]) + (matA[5,6] * mpcLambda[8,5]) + (matA[6,6] * mpcLambda[8,6]) + (matA[7,6] * mpcLambda[8,7]) + (matA[8,6] * mpcLambda[8,8]);
    mpcLambda[7,7] := (matQ[7,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[8,1]) + (matA[2,7] * mpcLambda[8,2]) + (matA[3,7] * mpcLambda[8,3]) + (matA[4,7] * mpcLambda[8,4]) + (matA[5,7] * mpcLambda[8,5]) + (matA[6,7] * mpcLambda[8,6]) + (matA[7,7] * mpcLambda[8,7]) + (matA[8,7] * mpcLambda[8,8]);
    mpcLambda[7,8] := (matQ[8,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[8,1]) + (matA[2,8] * mpcLambda[8,2]) + (matA[3,8] * mpcLambda[8,3]) + (matA[4,8] * mpcLambda[8,4]) + (matA[5,8] * mpcLambda[8,5]) + (matA[6,8] * mpcLambda[8,6]) + (matA[7,8] * mpcLambda[8,7]) + (matA[8,8] * mpcLambda[8,8]);
    (* Adjoint Step k = 6 *)
    mpcLambda[6,1] := (matQ[1,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[7,1]) + (matA[2,1] * mpcLambda[7,2]) + (matA[3,1] * mpcLambda[7,3]) + (matA[4,1] * mpcLambda[7,4]) + (matA[5,1] * mpcLambda[7,5]) + (matA[6,1] * mpcLambda[7,6]) + (matA[7,1] * mpcLambda[7,7]) + (matA[8,1] * mpcLambda[7,8]);
    mpcLambda[6,2] := (matQ[2,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[7,1]) + (matA[2,2] * mpcLambda[7,2]) + (matA[3,2] * mpcLambda[7,3]) + (matA[4,2] * mpcLambda[7,4]) + (matA[5,2] * mpcLambda[7,5]) + (matA[6,2] * mpcLambda[7,6]) + (matA[7,2] * mpcLambda[7,7]) + (matA[8,2] * mpcLambda[7,8]);
    mpcLambda[6,3] := (matQ[3,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[7,1]) + (matA[2,3] * mpcLambda[7,2]) + (matA[3,3] * mpcLambda[7,3]) + (matA[4,3] * mpcLambda[7,4]) + (matA[5,3] * mpcLambda[7,5]) + (matA[6,3] * mpcLambda[7,6]) + (matA[7,3] * mpcLambda[7,7]) + (matA[8,3] * mpcLambda[7,8]);
    mpcLambda[6,4] := (matQ[4,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[7,1]) + (matA[2,4] * mpcLambda[7,2]) + (matA[3,4] * mpcLambda[7,3]) + (matA[4,4] * mpcLambda[7,4]) + (matA[5,4] * mpcLambda[7,5]) + (matA[6,4] * mpcLambda[7,6]) + (matA[7,4] * mpcLambda[7,7]) + (matA[8,4] * mpcLambda[7,8]);
    mpcLambda[6,5] := (matQ[5,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[7,1]) + (matA[2,5] * mpcLambda[7,2]) + (matA[3,5] * mpcLambda[7,3]) + (matA[4,5] * mpcLambda[7,4]) + (matA[5,5] * mpcLambda[7,5]) + (matA[6,5] * mpcLambda[7,6]) + (matA[7,5] * mpcLambda[7,7]) + (matA[8,5] * mpcLambda[7,8]);
    mpcLambda[6,6] := (matQ[6,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[7,1]) + (matA[2,6] * mpcLambda[7,2]) + (matA[3,6] * mpcLambda[7,3]) + (matA[4,6] * mpcLambda[7,4]) + (matA[5,6] * mpcLambda[7,5]) + (matA[6,6] * mpcLambda[7,6]) + (matA[7,6] * mpcLambda[7,7]) + (matA[8,6] * mpcLambda[7,8]);
    mpcLambda[6,7] := (matQ[7,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[7,1]) + (matA[2,7] * mpcLambda[7,2]) + (matA[3,7] * mpcLambda[7,3]) + (matA[4,7] * mpcLambda[7,4]) + (matA[5,7] * mpcLambda[7,5]) + (matA[6,7] * mpcLambda[7,6]) + (matA[7,7] * mpcLambda[7,7]) + (matA[8,7] * mpcLambda[7,8]);
    mpcLambda[6,8] := (matQ[8,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[7,1]) + (matA[2,8] * mpcLambda[7,2]) + (matA[3,8] * mpcLambda[7,3]) + (matA[4,8] * mpcLambda[7,4]) + (matA[5,8] * mpcLambda[7,5]) + (matA[6,8] * mpcLambda[7,6]) + (matA[7,8] * mpcLambda[7,7]) + (matA[8,8] * mpcLambda[7,8]);
    (* Adjoint Step k = 5 *)
    mpcLambda[5,1] := (matQ[1,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[6,1]) + (matA[2,1] * mpcLambda[6,2]) + (matA[3,1] * mpcLambda[6,3]) + (matA[4,1] * mpcLambda[6,4]) + (matA[5,1] * mpcLambda[6,5]) + (matA[6,1] * mpcLambda[6,6]) + (matA[7,1] * mpcLambda[6,7]) + (matA[8,1] * mpcLambda[6,8]);
    mpcLambda[5,2] := (matQ[2,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[6,1]) + (matA[2,2] * mpcLambda[6,2]) + (matA[3,2] * mpcLambda[6,3]) + (matA[4,2] * mpcLambda[6,4]) + (matA[5,2] * mpcLambda[6,5]) + (matA[6,2] * mpcLambda[6,6]) + (matA[7,2] * mpcLambda[6,7]) + (matA[8,2] * mpcLambda[6,8]);
    mpcLambda[5,3] := (matQ[3,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[6,1]) + (matA[2,3] * mpcLambda[6,2]) + (matA[3,3] * mpcLambda[6,3]) + (matA[4,3] * mpcLambda[6,4]) + (matA[5,3] * mpcLambda[6,5]) + (matA[6,3] * mpcLambda[6,6]) + (matA[7,3] * mpcLambda[6,7]) + (matA[8,3] * mpcLambda[6,8]);
    mpcLambda[5,4] := (matQ[4,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[6,1]) + (matA[2,4] * mpcLambda[6,2]) + (matA[3,4] * mpcLambda[6,3]) + (matA[4,4] * mpcLambda[6,4]) + (matA[5,4] * mpcLambda[6,5]) + (matA[6,4] * mpcLambda[6,6]) + (matA[7,4] * mpcLambda[6,7]) + (matA[8,4] * mpcLambda[6,8]);
    mpcLambda[5,5] := (matQ[5,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[6,1]) + (matA[2,5] * mpcLambda[6,2]) + (matA[3,5] * mpcLambda[6,3]) + (matA[4,5] * mpcLambda[6,4]) + (matA[5,5] * mpcLambda[6,5]) + (matA[6,5] * mpcLambda[6,6]) + (matA[7,5] * mpcLambda[6,7]) + (matA[8,5] * mpcLambda[6,8]);
    mpcLambda[5,6] := (matQ[6,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[6,1]) + (matA[2,6] * mpcLambda[6,2]) + (matA[3,6] * mpcLambda[6,3]) + (matA[4,6] * mpcLambda[6,4]) + (matA[5,6] * mpcLambda[6,5]) + (matA[6,6] * mpcLambda[6,6]) + (matA[7,6] * mpcLambda[6,7]) + (matA[8,6] * mpcLambda[6,8]);
    mpcLambda[5,7] := (matQ[7,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[6,1]) + (matA[2,7] * mpcLambda[6,2]) + (matA[3,7] * mpcLambda[6,3]) + (matA[4,7] * mpcLambda[6,4]) + (matA[5,7] * mpcLambda[6,5]) + (matA[6,7] * mpcLambda[6,6]) + (matA[7,7] * mpcLambda[6,7]) + (matA[8,7] * mpcLambda[6,8]);
    mpcLambda[5,8] := (matQ[8,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[6,1]) + (matA[2,8] * mpcLambda[6,2]) + (matA[3,8] * mpcLambda[6,3]) + (matA[4,8] * mpcLambda[6,4]) + (matA[5,8] * mpcLambda[6,5]) + (matA[6,8] * mpcLambda[6,6]) + (matA[7,8] * mpcLambda[6,7]) + (matA[8,8] * mpcLambda[6,8]);
    (* Adjoint Step k = 4 *)
    mpcLambda[4,1] := (matQ[1,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[5,1]) + (matA[2,1] * mpcLambda[5,2]) + (matA[3,1] * mpcLambda[5,3]) + (matA[4,1] * mpcLambda[5,4]) + (matA[5,1] * mpcLambda[5,5]) + (matA[6,1] * mpcLambda[5,6]) + (matA[7,1] * mpcLambda[5,7]) + (matA[8,1] * mpcLambda[5,8]);
    mpcLambda[4,2] := (matQ[2,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[5,1]) + (matA[2,2] * mpcLambda[5,2]) + (matA[3,2] * mpcLambda[5,3]) + (matA[4,2] * mpcLambda[5,4]) + (matA[5,2] * mpcLambda[5,5]) + (matA[6,2] * mpcLambda[5,6]) + (matA[7,2] * mpcLambda[5,7]) + (matA[8,2] * mpcLambda[5,8]);
    mpcLambda[4,3] := (matQ[3,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[5,1]) + (matA[2,3] * mpcLambda[5,2]) + (matA[3,3] * mpcLambda[5,3]) + (matA[4,3] * mpcLambda[5,4]) + (matA[5,3] * mpcLambda[5,5]) + (matA[6,3] * mpcLambda[5,6]) + (matA[7,3] * mpcLambda[5,7]) + (matA[8,3] * mpcLambda[5,8]);
    mpcLambda[4,4] := (matQ[4,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[5,1]) + (matA[2,4] * mpcLambda[5,2]) + (matA[3,4] * mpcLambda[5,3]) + (matA[4,4] * mpcLambda[5,4]) + (matA[5,4] * mpcLambda[5,5]) + (matA[6,4] * mpcLambda[5,6]) + (matA[7,4] * mpcLambda[5,7]) + (matA[8,4] * mpcLambda[5,8]);
    mpcLambda[4,5] := (matQ[5,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[5,1]) + (matA[2,5] * mpcLambda[5,2]) + (matA[3,5] * mpcLambda[5,3]) + (matA[4,5] * mpcLambda[5,4]) + (matA[5,5] * mpcLambda[5,5]) + (matA[6,5] * mpcLambda[5,6]) + (matA[7,5] * mpcLambda[5,7]) + (matA[8,5] * mpcLambda[5,8]);
    mpcLambda[4,6] := (matQ[6,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[5,1]) + (matA[2,6] * mpcLambda[5,2]) + (matA[3,6] * mpcLambda[5,3]) + (matA[4,6] * mpcLambda[5,4]) + (matA[5,6] * mpcLambda[5,5]) + (matA[6,6] * mpcLambda[5,6]) + (matA[7,6] * mpcLambda[5,7]) + (matA[8,6] * mpcLambda[5,8]);
    mpcLambda[4,7] := (matQ[7,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[5,1]) + (matA[2,7] * mpcLambda[5,2]) + (matA[3,7] * mpcLambda[5,3]) + (matA[4,7] * mpcLambda[5,4]) + (matA[5,7] * mpcLambda[5,5]) + (matA[6,7] * mpcLambda[5,6]) + (matA[7,7] * mpcLambda[5,7]) + (matA[8,7] * mpcLambda[5,8]);
    mpcLambda[4,8] := (matQ[8,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[5,1]) + (matA[2,8] * mpcLambda[5,2]) + (matA[3,8] * mpcLambda[5,3]) + (matA[4,8] * mpcLambda[5,4]) + (matA[5,8] * mpcLambda[5,5]) + (matA[6,8] * mpcLambda[5,6]) + (matA[7,8] * mpcLambda[5,7]) + (matA[8,8] * mpcLambda[5,8]);
    (* Adjoint Step k = 3 *)
    mpcLambda[3,1] := (matQ[1,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[4,1]) + (matA[2,1] * mpcLambda[4,2]) + (matA[3,1] * mpcLambda[4,3]) + (matA[4,1] * mpcLambda[4,4]) + (matA[5,1] * mpcLambda[4,5]) + (matA[6,1] * mpcLambda[4,6]) + (matA[7,1] * mpcLambda[4,7]) + (matA[8,1] * mpcLambda[4,8]);
    mpcLambda[3,2] := (matQ[2,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[4,1]) + (matA[2,2] * mpcLambda[4,2]) + (matA[3,2] * mpcLambda[4,3]) + (matA[4,2] * mpcLambda[4,4]) + (matA[5,2] * mpcLambda[4,5]) + (matA[6,2] * mpcLambda[4,6]) + (matA[7,2] * mpcLambda[4,7]) + (matA[8,2] * mpcLambda[4,8]);
    mpcLambda[3,3] := (matQ[3,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[4,1]) + (matA[2,3] * mpcLambda[4,2]) + (matA[3,3] * mpcLambda[4,3]) + (matA[4,3] * mpcLambda[4,4]) + (matA[5,3] * mpcLambda[4,5]) + (matA[6,3] * mpcLambda[4,6]) + (matA[7,3] * mpcLambda[4,7]) + (matA[8,3] * mpcLambda[4,8]);
    mpcLambda[3,4] := (matQ[4,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[4,1]) + (matA[2,4] * mpcLambda[4,2]) + (matA[3,4] * mpcLambda[4,3]) + (matA[4,4] * mpcLambda[4,4]) + (matA[5,4] * mpcLambda[4,5]) + (matA[6,4] * mpcLambda[4,6]) + (matA[7,4] * mpcLambda[4,7]) + (matA[8,4] * mpcLambda[4,8]);
    mpcLambda[3,5] := (matQ[5,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[4,1]) + (matA[2,5] * mpcLambda[4,2]) + (matA[3,5] * mpcLambda[4,3]) + (matA[4,5] * mpcLambda[4,4]) + (matA[5,5] * mpcLambda[4,5]) + (matA[6,5] * mpcLambda[4,6]) + (matA[7,5] * mpcLambda[4,7]) + (matA[8,5] * mpcLambda[4,8]);
    mpcLambda[3,6] := (matQ[6,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[4,1]) + (matA[2,6] * mpcLambda[4,2]) + (matA[3,6] * mpcLambda[4,3]) + (matA[4,6] * mpcLambda[4,4]) + (matA[5,6] * mpcLambda[4,5]) + (matA[6,6] * mpcLambda[4,6]) + (matA[7,6] * mpcLambda[4,7]) + (matA[8,6] * mpcLambda[4,8]);
    mpcLambda[3,7] := (matQ[7,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[4,1]) + (matA[2,7] * mpcLambda[4,2]) + (matA[3,7] * mpcLambda[4,3]) + (matA[4,7] * mpcLambda[4,4]) + (matA[5,7] * mpcLambda[4,5]) + (matA[6,7] * mpcLambda[4,6]) + (matA[7,7] * mpcLambda[4,7]) + (matA[8,7] * mpcLambda[4,8]);
    mpcLambda[3,8] := (matQ[8,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[4,1]) + (matA[2,8] * mpcLambda[4,2]) + (matA[3,8] * mpcLambda[4,3]) + (matA[4,8] * mpcLambda[4,4]) + (matA[5,8] * mpcLambda[4,5]) + (matA[6,8] * mpcLambda[4,6]) + (matA[7,8] * mpcLambda[4,7]) + (matA[8,8] * mpcLambda[4,8]);
    (* Adjoint Step k = 2 *)
    mpcLambda[2,1] := (matQ[1,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[3,1]) + (matA[2,1] * mpcLambda[3,2]) + (matA[3,1] * mpcLambda[3,3]) + (matA[4,1] * mpcLambda[3,4]) + (matA[5,1] * mpcLambda[3,5]) + (matA[6,1] * mpcLambda[3,6]) + (matA[7,1] * mpcLambda[3,7]) + (matA[8,1] * mpcLambda[3,8]);
    mpcLambda[2,2] := (matQ[2,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[3,1]) + (matA[2,2] * mpcLambda[3,2]) + (matA[3,2] * mpcLambda[3,3]) + (matA[4,2] * mpcLambda[3,4]) + (matA[5,2] * mpcLambda[3,5]) + (matA[6,2] * mpcLambda[3,6]) + (matA[7,2] * mpcLambda[3,7]) + (matA[8,2] * mpcLambda[3,8]);
    mpcLambda[2,3] := (matQ[3,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[3,1]) + (matA[2,3] * mpcLambda[3,2]) + (matA[3,3] * mpcLambda[3,3]) + (matA[4,3] * mpcLambda[3,4]) + (matA[5,3] * mpcLambda[3,5]) + (matA[6,3] * mpcLambda[3,6]) + (matA[7,3] * mpcLambda[3,7]) + (matA[8,3] * mpcLambda[3,8]);
    mpcLambda[2,4] := (matQ[4,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[3,1]) + (matA[2,4] * mpcLambda[3,2]) + (matA[3,4] * mpcLambda[3,3]) + (matA[4,4] * mpcLambda[3,4]) + (matA[5,4] * mpcLambda[3,5]) + (matA[6,4] * mpcLambda[3,6]) + (matA[7,4] * mpcLambda[3,7]) + (matA[8,4] * mpcLambda[3,8]);
    mpcLambda[2,5] := (matQ[5,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[3,1]) + (matA[2,5] * mpcLambda[3,2]) + (matA[3,5] * mpcLambda[3,3]) + (matA[4,5] * mpcLambda[3,4]) + (matA[5,5] * mpcLambda[3,5]) + (matA[6,5] * mpcLambda[3,6]) + (matA[7,5] * mpcLambda[3,7]) + (matA[8,5] * mpcLambda[3,8]);
    mpcLambda[2,6] := (matQ[6,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[3,1]) + (matA[2,6] * mpcLambda[3,2]) + (matA[3,6] * mpcLambda[3,3]) + (matA[4,6] * mpcLambda[3,4]) + (matA[5,6] * mpcLambda[3,5]) + (matA[6,6] * mpcLambda[3,6]) + (matA[7,6] * mpcLambda[3,7]) + (matA[8,6] * mpcLambda[3,8]);
    mpcLambda[2,7] := (matQ[7,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[3,1]) + (matA[2,7] * mpcLambda[3,2]) + (matA[3,7] * mpcLambda[3,3]) + (matA[4,7] * mpcLambda[3,4]) + (matA[5,7] * mpcLambda[3,5]) + (matA[6,7] * mpcLambda[3,6]) + (matA[7,7] * mpcLambda[3,7]) + (matA[8,7] * mpcLambda[3,8]);
    mpcLambda[2,8] := (matQ[8,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[3,1]) + (matA[2,8] * mpcLambda[3,2]) + (matA[3,8] * mpcLambda[3,3]) + (matA[4,8] * mpcLambda[3,4]) + (matA[5,8] * mpcLambda[3,5]) + (matA[6,8] * mpcLambda[3,6]) + (matA[7,8] * mpcLambda[3,7]) + (matA[8,8] * mpcLambda[3,8]);
    (* Adjoint Step k = 1 *)
    mpcLambda[1,1] := (matQ[1,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[2,1]) + (matA[2,1] * mpcLambda[2,2]) + (matA[3,1] * mpcLambda[2,3]) + (matA[4,1] * mpcLambda[2,4]) + (matA[5,1] * mpcLambda[2,5]) + (matA[6,1] * mpcLambda[2,6]) + (matA[7,1] * mpcLambda[2,7]) + (matA[8,1] * mpcLambda[2,8]);
    mpcLambda[1,2] := (matQ[2,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[2,1]) + (matA[2,2] * mpcLambda[2,2]) + (matA[3,2] * mpcLambda[2,3]) + (matA[4,2] * mpcLambda[2,4]) + (matA[5,2] * mpcLambda[2,5]) + (matA[6,2] * mpcLambda[2,6]) + (matA[7,2] * mpcLambda[2,7]) + (matA[8,2] * mpcLambda[2,8]);
    mpcLambda[1,3] := (matQ[3,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[2,1]) + (matA[2,3] * mpcLambda[2,2]) + (matA[3,3] * mpcLambda[2,3]) + (matA[4,3] * mpcLambda[2,4]) + (matA[5,3] * mpcLambda[2,5]) + (matA[6,3] * mpcLambda[2,6]) + (matA[7,3] * mpcLambda[2,7]) + (matA[8,3] * mpcLambda[2,8]);
    mpcLambda[1,4] := (matQ[4,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[2,1]) + (matA[2,4] * mpcLambda[2,2]) + (matA[3,4] * mpcLambda[2,3]) + (matA[4,4] * mpcLambda[2,4]) + (matA[5,4] * mpcLambda[2,5]) + (matA[6,4] * mpcLambda[2,6]) + (matA[7,4] * mpcLambda[2,7]) + (matA[8,4] * mpcLambda[2,8]);
    mpcLambda[1,5] := (matQ[5,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[2,1]) + (matA[2,5] * mpcLambda[2,2]) + (matA[3,5] * mpcLambda[2,3]) + (matA[4,5] * mpcLambda[2,4]) + (matA[5,5] * mpcLambda[2,5]) + (matA[6,5] * mpcLambda[2,6]) + (matA[7,5] * mpcLambda[2,7]) + (matA[8,5] * mpcLambda[2,8]);
    mpcLambda[1,6] := (matQ[6,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[2,1]) + (matA[2,6] * mpcLambda[2,2]) + (matA[3,6] * mpcLambda[2,3]) + (matA[4,6] * mpcLambda[2,4]) + (matA[5,6] * mpcLambda[2,5]) + (matA[6,6] * mpcLambda[2,6]) + (matA[7,6] * mpcLambda[2,7]) + (matA[8,6] * mpcLambda[2,8]);
    mpcLambda[1,7] := (matQ[7,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[2,1]) + (matA[2,7] * mpcLambda[2,2]) + (matA[3,7] * mpcLambda[2,3]) + (matA[4,7] * mpcLambda[2,4]) + (matA[5,7] * mpcLambda[2,5]) + (matA[6,7] * mpcLambda[2,6]) + (matA[7,7] * mpcLambda[2,7]) + (matA[8,7] * mpcLambda[2,8]);
    mpcLambda[1,8] := (matQ[8,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[2,1]) + (matA[2,8] * mpcLambda[2,2]) + (matA[3,8] * mpcLambda[2,3]) + (matA[4,8] * mpcLambda[2,4]) + (matA[5,8] * mpcLambda[2,5]) + (matA[6,8] * mpcLambda[2,6]) + (matA[7,8] * mpcLambda[2,7]) + (matA[8,8] * mpcLambda[2,8]);
    (* Adjoint Step k = 0 *)
    mpcLambda[0,1] := (matQ[1,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[1,1]) + (matA[2,1] * mpcLambda[1,2]) + (matA[3,1] * mpcLambda[1,3]) + (matA[4,1] * mpcLambda[1,4]) + (matA[5,1] * mpcLambda[1,5]) + (matA[6,1] * mpcLambda[1,6]) + (matA[7,1] * mpcLambda[1,7]) + (matA[8,1] * mpcLambda[1,8]);
    mpcLambda[0,2] := (matQ[2,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[1,1]) + (matA[2,2] * mpcLambda[1,2]) + (matA[3,2] * mpcLambda[1,3]) + (matA[4,2] * mpcLambda[1,4]) + (matA[5,2] * mpcLambda[1,5]) + (matA[6,2] * mpcLambda[1,6]) + (matA[7,2] * mpcLambda[1,7]) + (matA[8,2] * mpcLambda[1,8]);
    mpcLambda[0,3] := (matQ[3,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[1,1]) + (matA[2,3] * mpcLambda[1,2]) + (matA[3,3] * mpcLambda[1,3]) + (matA[4,3] * mpcLambda[1,4]) + (matA[5,3] * mpcLambda[1,5]) + (matA[6,3] * mpcLambda[1,6]) + (matA[7,3] * mpcLambda[1,7]) + (matA[8,3] * mpcLambda[1,8]);
    mpcLambda[0,4] := (matQ[4,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[1,1]) + (matA[2,4] * mpcLambda[1,2]) + (matA[3,4] * mpcLambda[1,3]) + (matA[4,4] * mpcLambda[1,4]) + (matA[5,4] * mpcLambda[1,5]) + (matA[6,4] * mpcLambda[1,6]) + (matA[7,4] * mpcLambda[1,7]) + (matA[8,4] * mpcLambda[1,8]);
    mpcLambda[0,5] := (matQ[5,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[1,1]) + (matA[2,5] * mpcLambda[1,2]) + (matA[3,5] * mpcLambda[1,3]) + (matA[4,5] * mpcLambda[1,4]) + (matA[5,5] * mpcLambda[1,5]) + (matA[6,5] * mpcLambda[1,6]) + (matA[7,5] * mpcLambda[1,7]) + (matA[8,5] * mpcLambda[1,8]);
    mpcLambda[0,6] := (matQ[6,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[1,1]) + (matA[2,6] * mpcLambda[1,2]) + (matA[3,6] * mpcLambda[1,3]) + (matA[4,6] * mpcLambda[1,4]) + (matA[5,6] * mpcLambda[1,5]) + (matA[6,6] * mpcLambda[1,6]) + (matA[7,6] * mpcLambda[1,7]) + (matA[8,6] * mpcLambda[1,8]);
    mpcLambda[0,7] := (matQ[7,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[1,1]) + (matA[2,7] * mpcLambda[1,2]) + (matA[3,7] * mpcLambda[1,3]) + (matA[4,7] * mpcLambda[1,4]) + (matA[5,7] * mpcLambda[1,5]) + (matA[6,7] * mpcLambda[1,6]) + (matA[7,7] * mpcLambda[1,7]) + (matA[8,7] * mpcLambda[1,8]);
    mpcLambda[0,8] := (matQ[8,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[1,1]) + (matA[2,8] * mpcLambda[1,2]) + (matA[3,8] * mpcLambda[1,3]) + (matA[4,8] * mpcLambda[1,4]) + (matA[5,8] * mpcLambda[1,5]) + (matA[6,8] * mpcLambda[1,6]) + (matA[7,8] * mpcLambda[1,7]) + (matA[8,8] * mpcLambda[1,8]);

    (* Control Gradient Evaluation & Projected Gradient Step k = 0..7: gradU = R*u + B^T*lambda[k+1] *)
    (* Gradient & Box Projection at Horizon Step k = 0 *)
    mpcGradU[0,1] := (matR[1,1] * mpcU[0,1]) + (matR[1,2] * mpcU[0,2]) + (matR[1,3] * mpcU[0,3]) + (matR[1,4] * mpcU[0,4])
                     + (matB[1,1] * mpcLambda[1,1]) + (matB[2,1] * mpcLambda[1,2]) + (matB[3,1] * mpcLambda[1,3]) + (matB[4,1] * mpcLambda[1,4]) + (matB[5,1] * mpcLambda[1,5]) + (matB[6,1] * mpcLambda[1,6]) + (matB[7,1] * mpcLambda[1,7]) + (matB[8,1] * mpcLambda[1,8]);
    mpcU[0,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,1] - (rMPC_PGD_Alpha * mpcGradU[0,1])));
    mpcGradU[0,2] := (matR[2,1] * mpcU[0,1]) + (matR[2,2] * mpcU[0,2]) + (matR[2,3] * mpcU[0,3]) + (matR[2,4] * mpcU[0,4])
                     + (matB[1,2] * mpcLambda[1,1]) + (matB[2,2] * mpcLambda[1,2]) + (matB[3,2] * mpcLambda[1,3]) + (matB[4,2] * mpcLambda[1,4]) + (matB[5,2] * mpcLambda[1,5]) + (matB[6,2] * mpcLambda[1,6]) + (matB[7,2] * mpcLambda[1,7]) + (matB[8,2] * mpcLambda[1,8]);
    mpcU[0,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,2] - (rMPC_PGD_Alpha * mpcGradU[0,2])));
    mpcGradU[0,3] := (matR[3,1] * mpcU[0,1]) + (matR[3,2] * mpcU[0,2]) + (matR[3,3] * mpcU[0,3]) + (matR[3,4] * mpcU[0,4])
                     + (matB[1,3] * mpcLambda[1,1]) + (matB[2,3] * mpcLambda[1,2]) + (matB[3,3] * mpcLambda[1,3]) + (matB[4,3] * mpcLambda[1,4]) + (matB[5,3] * mpcLambda[1,5]) + (matB[6,3] * mpcLambda[1,6]) + (matB[7,3] * mpcLambda[1,7]) + (matB[8,3] * mpcLambda[1,8]);
    mpcU[0,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,3] - (rMPC_PGD_Alpha * mpcGradU[0,3])));
    mpcGradU[0,4] := (matR[4,1] * mpcU[0,1]) + (matR[4,2] * mpcU[0,2]) + (matR[4,3] * mpcU[0,3]) + (matR[4,4] * mpcU[0,4])
                     + (matB[1,4] * mpcLambda[1,1]) + (matB[2,4] * mpcLambda[1,2]) + (matB[3,4] * mpcLambda[1,3]) + (matB[4,4] * mpcLambda[1,4]) + (matB[5,4] * mpcLambda[1,5]) + (matB[6,4] * mpcLambda[1,6]) + (matB[7,4] * mpcLambda[1,7]) + (matB[8,4] * mpcLambda[1,8]);
    mpcU[0,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[0,4] - (rMPC_PGD_Alpha * mpcGradU[0,4])));
    (* Gradient & Box Projection at Horizon Step k = 1 *)
    mpcGradU[1,1] := (matR[1,1] * mpcU[1,1]) + (matR[1,2] * mpcU[1,2]) + (matR[1,3] * mpcU[1,3]) + (matR[1,4] * mpcU[1,4])
                     + (matB[1,1] * mpcLambda[2,1]) + (matB[2,1] * mpcLambda[2,2]) + (matB[3,1] * mpcLambda[2,3]) + (matB[4,1] * mpcLambda[2,4]) + (matB[5,1] * mpcLambda[2,5]) + (matB[6,1] * mpcLambda[2,6]) + (matB[7,1] * mpcLambda[2,7]) + (matB[8,1] * mpcLambda[2,8]);
    mpcU[1,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,1] - (rMPC_PGD_Alpha * mpcGradU[1,1])));
    mpcGradU[1,2] := (matR[2,1] * mpcU[1,1]) + (matR[2,2] * mpcU[1,2]) + (matR[2,3] * mpcU[1,3]) + (matR[2,4] * mpcU[1,4])
                     + (matB[1,2] * mpcLambda[2,1]) + (matB[2,2] * mpcLambda[2,2]) + (matB[3,2] * mpcLambda[2,3]) + (matB[4,2] * mpcLambda[2,4]) + (matB[5,2] * mpcLambda[2,5]) + (matB[6,2] * mpcLambda[2,6]) + (matB[7,2] * mpcLambda[2,7]) + (matB[8,2] * mpcLambda[2,8]);
    mpcU[1,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,2] - (rMPC_PGD_Alpha * mpcGradU[1,2])));
    mpcGradU[1,3] := (matR[3,1] * mpcU[1,1]) + (matR[3,2] * mpcU[1,2]) + (matR[3,3] * mpcU[1,3]) + (matR[3,4] * mpcU[1,4])
                     + (matB[1,3] * mpcLambda[2,1]) + (matB[2,3] * mpcLambda[2,2]) + (matB[3,3] * mpcLambda[2,3]) + (matB[4,3] * mpcLambda[2,4]) + (matB[5,3] * mpcLambda[2,5]) + (matB[6,3] * mpcLambda[2,6]) + (matB[7,3] * mpcLambda[2,7]) + (matB[8,3] * mpcLambda[2,8]);
    mpcU[1,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,3] - (rMPC_PGD_Alpha * mpcGradU[1,3])));
    mpcGradU[1,4] := (matR[4,1] * mpcU[1,1]) + (matR[4,2] * mpcU[1,2]) + (matR[4,3] * mpcU[1,3]) + (matR[4,4] * mpcU[1,4])
                     + (matB[1,4] * mpcLambda[2,1]) + (matB[2,4] * mpcLambda[2,2]) + (matB[3,4] * mpcLambda[2,3]) + (matB[4,4] * mpcLambda[2,4]) + (matB[5,4] * mpcLambda[2,5]) + (matB[6,4] * mpcLambda[2,6]) + (matB[7,4] * mpcLambda[2,7]) + (matB[8,4] * mpcLambda[2,8]);
    mpcU[1,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[1,4] - (rMPC_PGD_Alpha * mpcGradU[1,4])));
    (* Gradient & Box Projection at Horizon Step k = 2 *)
    mpcGradU[2,1] := (matR[1,1] * mpcU[2,1]) + (matR[1,2] * mpcU[2,2]) + (matR[1,3] * mpcU[2,3]) + (matR[1,4] * mpcU[2,4])
                     + (matB[1,1] * mpcLambda[3,1]) + (matB[2,1] * mpcLambda[3,2]) + (matB[3,1] * mpcLambda[3,3]) + (matB[4,1] * mpcLambda[3,4]) + (matB[5,1] * mpcLambda[3,5]) + (matB[6,1] * mpcLambda[3,6]) + (matB[7,1] * mpcLambda[3,7]) + (matB[8,1] * mpcLambda[3,8]);
    mpcU[2,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,1] - (rMPC_PGD_Alpha * mpcGradU[2,1])));
    mpcGradU[2,2] := (matR[2,1] * mpcU[2,1]) + (matR[2,2] * mpcU[2,2]) + (matR[2,3] * mpcU[2,3]) + (matR[2,4] * mpcU[2,4])
                     + (matB[1,2] * mpcLambda[3,1]) + (matB[2,2] * mpcLambda[3,2]) + (matB[3,2] * mpcLambda[3,3]) + (matB[4,2] * mpcLambda[3,4]) + (matB[5,2] * mpcLambda[3,5]) + (matB[6,2] * mpcLambda[3,6]) + (matB[7,2] * mpcLambda[3,7]) + (matB[8,2] * mpcLambda[3,8]);
    mpcU[2,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,2] - (rMPC_PGD_Alpha * mpcGradU[2,2])));
    mpcGradU[2,3] := (matR[3,1] * mpcU[2,1]) + (matR[3,2] * mpcU[2,2]) + (matR[3,3] * mpcU[2,3]) + (matR[3,4] * mpcU[2,4])
                     + (matB[1,3] * mpcLambda[3,1]) + (matB[2,3] * mpcLambda[3,2]) + (matB[3,3] * mpcLambda[3,3]) + (matB[4,3] * mpcLambda[3,4]) + (matB[5,3] * mpcLambda[3,5]) + (matB[6,3] * mpcLambda[3,6]) + (matB[7,3] * mpcLambda[3,7]) + (matB[8,3] * mpcLambda[3,8]);
    mpcU[2,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,3] - (rMPC_PGD_Alpha * mpcGradU[2,3])));
    mpcGradU[2,4] := (matR[4,1] * mpcU[2,1]) + (matR[4,2] * mpcU[2,2]) + (matR[4,3] * mpcU[2,3]) + (matR[4,4] * mpcU[2,4])
                     + (matB[1,4] * mpcLambda[3,1]) + (matB[2,4] * mpcLambda[3,2]) + (matB[3,4] * mpcLambda[3,3]) + (matB[4,4] * mpcLambda[3,4]) + (matB[5,4] * mpcLambda[3,5]) + (matB[6,4] * mpcLambda[3,6]) + (matB[7,4] * mpcLambda[3,7]) + (matB[8,4] * mpcLambda[3,8]);
    mpcU[2,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[2,4] - (rMPC_PGD_Alpha * mpcGradU[2,4])));
    (* Gradient & Box Projection at Horizon Step k = 3 *)
    mpcGradU[3,1] := (matR[1,1] * mpcU[3,1]) + (matR[1,2] * mpcU[3,2]) + (matR[1,3] * mpcU[3,3]) + (matR[1,4] * mpcU[3,4])
                     + (matB[1,1] * mpcLambda[4,1]) + (matB[2,1] * mpcLambda[4,2]) + (matB[3,1] * mpcLambda[4,3]) + (matB[4,1] * mpcLambda[4,4]) + (matB[5,1] * mpcLambda[4,5]) + (matB[6,1] * mpcLambda[4,6]) + (matB[7,1] * mpcLambda[4,7]) + (matB[8,1] * mpcLambda[4,8]);
    mpcU[3,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,1] - (rMPC_PGD_Alpha * mpcGradU[3,1])));
    mpcGradU[3,2] := (matR[2,1] * mpcU[3,1]) + (matR[2,2] * mpcU[3,2]) + (matR[2,3] * mpcU[3,3]) + (matR[2,4] * mpcU[3,4])
                     + (matB[1,2] * mpcLambda[4,1]) + (matB[2,2] * mpcLambda[4,2]) + (matB[3,2] * mpcLambda[4,3]) + (matB[4,2] * mpcLambda[4,4]) + (matB[5,2] * mpcLambda[4,5]) + (matB[6,2] * mpcLambda[4,6]) + (matB[7,2] * mpcLambda[4,7]) + (matB[8,2] * mpcLambda[4,8]);
    mpcU[3,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,2] - (rMPC_PGD_Alpha * mpcGradU[3,2])));
    mpcGradU[3,3] := (matR[3,1] * mpcU[3,1]) + (matR[3,2] * mpcU[3,2]) + (matR[3,3] * mpcU[3,3]) + (matR[3,4] * mpcU[3,4])
                     + (matB[1,3] * mpcLambda[4,1]) + (matB[2,3] * mpcLambda[4,2]) + (matB[3,3] * mpcLambda[4,3]) + (matB[4,3] * mpcLambda[4,4]) + (matB[5,3] * mpcLambda[4,5]) + (matB[6,3] * mpcLambda[4,6]) + (matB[7,3] * mpcLambda[4,7]) + (matB[8,3] * mpcLambda[4,8]);
    mpcU[3,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,3] - (rMPC_PGD_Alpha * mpcGradU[3,3])));
    mpcGradU[3,4] := (matR[4,1] * mpcU[3,1]) + (matR[4,2] * mpcU[3,2]) + (matR[4,3] * mpcU[3,3]) + (matR[4,4] * mpcU[3,4])
                     + (matB[1,4] * mpcLambda[4,1]) + (matB[2,4] * mpcLambda[4,2]) + (matB[3,4] * mpcLambda[4,3]) + (matB[4,4] * mpcLambda[4,4]) + (matB[5,4] * mpcLambda[4,5]) + (matB[6,4] * mpcLambda[4,6]) + (matB[7,4] * mpcLambda[4,7]) + (matB[8,4] * mpcLambda[4,8]);
    mpcU[3,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[3,4] - (rMPC_PGD_Alpha * mpcGradU[3,4])));
    (* Gradient & Box Projection at Horizon Step k = 4 *)
    mpcGradU[4,1] := (matR[1,1] * mpcU[4,1]) + (matR[1,2] * mpcU[4,2]) + (matR[1,3] * mpcU[4,3]) + (matR[1,4] * mpcU[4,4])
                     + (matB[1,1] * mpcLambda[5,1]) + (matB[2,1] * mpcLambda[5,2]) + (matB[3,1] * mpcLambda[5,3]) + (matB[4,1] * mpcLambda[5,4]) + (matB[5,1] * mpcLambda[5,5]) + (matB[6,1] * mpcLambda[5,6]) + (matB[7,1] * mpcLambda[5,7]) + (matB[8,1] * mpcLambda[5,8]);
    mpcU[4,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,1] - (rMPC_PGD_Alpha * mpcGradU[4,1])));
    mpcGradU[4,2] := (matR[2,1] * mpcU[4,1]) + (matR[2,2] * mpcU[4,2]) + (matR[2,3] * mpcU[4,3]) + (matR[2,4] * mpcU[4,4])
                     + (matB[1,2] * mpcLambda[5,1]) + (matB[2,2] * mpcLambda[5,2]) + (matB[3,2] * mpcLambda[5,3]) + (matB[4,2] * mpcLambda[5,4]) + (matB[5,2] * mpcLambda[5,5]) + (matB[6,2] * mpcLambda[5,6]) + (matB[7,2] * mpcLambda[5,7]) + (matB[8,2] * mpcLambda[5,8]);
    mpcU[4,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,2] - (rMPC_PGD_Alpha * mpcGradU[4,2])));
    mpcGradU[4,3] := (matR[3,1] * mpcU[4,1]) + (matR[3,2] * mpcU[4,2]) + (matR[3,3] * mpcU[4,3]) + (matR[3,4] * mpcU[4,4])
                     + (matB[1,3] * mpcLambda[5,1]) + (matB[2,3] * mpcLambda[5,2]) + (matB[3,3] * mpcLambda[5,3]) + (matB[4,3] * mpcLambda[5,4]) + (matB[5,3] * mpcLambda[5,5]) + (matB[6,3] * mpcLambda[5,6]) + (matB[7,3] * mpcLambda[5,7]) + (matB[8,3] * mpcLambda[5,8]);
    mpcU[4,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,3] - (rMPC_PGD_Alpha * mpcGradU[4,3])));
    mpcGradU[4,4] := (matR[4,1] * mpcU[4,1]) + (matR[4,2] * mpcU[4,2]) + (matR[4,3] * mpcU[4,3]) + (matR[4,4] * mpcU[4,4])
                     + (matB[1,4] * mpcLambda[5,1]) + (matB[2,4] * mpcLambda[5,2]) + (matB[3,4] * mpcLambda[5,3]) + (matB[4,4] * mpcLambda[5,4]) + (matB[5,4] * mpcLambda[5,5]) + (matB[6,4] * mpcLambda[5,6]) + (matB[7,4] * mpcLambda[5,7]) + (matB[8,4] * mpcLambda[5,8]);
    mpcU[4,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[4,4] - (rMPC_PGD_Alpha * mpcGradU[4,4])));
    (* Gradient & Box Projection at Horizon Step k = 5 *)
    mpcGradU[5,1] := (matR[1,1] * mpcU[5,1]) + (matR[1,2] * mpcU[5,2]) + (matR[1,3] * mpcU[5,3]) + (matR[1,4] * mpcU[5,4])
                     + (matB[1,1] * mpcLambda[6,1]) + (matB[2,1] * mpcLambda[6,2]) + (matB[3,1] * mpcLambda[6,3]) + (matB[4,1] * mpcLambda[6,4]) + (matB[5,1] * mpcLambda[6,5]) + (matB[6,1] * mpcLambda[6,6]) + (matB[7,1] * mpcLambda[6,7]) + (matB[8,1] * mpcLambda[6,8]);
    mpcU[5,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,1] - (rMPC_PGD_Alpha * mpcGradU[5,1])));
    mpcGradU[5,2] := (matR[2,1] * mpcU[5,1]) + (matR[2,2] * mpcU[5,2]) + (matR[2,3] * mpcU[5,3]) + (matR[2,4] * mpcU[5,4])
                     + (matB[1,2] * mpcLambda[6,1]) + (matB[2,2] * mpcLambda[6,2]) + (matB[3,2] * mpcLambda[6,3]) + (matB[4,2] * mpcLambda[6,4]) + (matB[5,2] * mpcLambda[6,5]) + (matB[6,2] * mpcLambda[6,6]) + (matB[7,2] * mpcLambda[6,7]) + (matB[8,2] * mpcLambda[6,8]);
    mpcU[5,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,2] - (rMPC_PGD_Alpha * mpcGradU[5,2])));
    mpcGradU[5,3] := (matR[3,1] * mpcU[5,1]) + (matR[3,2] * mpcU[5,2]) + (matR[3,3] * mpcU[5,3]) + (matR[3,4] * mpcU[5,4])
                     + (matB[1,3] * mpcLambda[6,1]) + (matB[2,3] * mpcLambda[6,2]) + (matB[3,3] * mpcLambda[6,3]) + (matB[4,3] * mpcLambda[6,4]) + (matB[5,3] * mpcLambda[6,5]) + (matB[6,3] * mpcLambda[6,6]) + (matB[7,3] * mpcLambda[6,7]) + (matB[8,3] * mpcLambda[6,8]);
    mpcU[5,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,3] - (rMPC_PGD_Alpha * mpcGradU[5,3])));
    mpcGradU[5,4] := (matR[4,1] * mpcU[5,1]) + (matR[4,2] * mpcU[5,2]) + (matR[4,3] * mpcU[5,3]) + (matR[4,4] * mpcU[5,4])
                     + (matB[1,4] * mpcLambda[6,1]) + (matB[2,4] * mpcLambda[6,2]) + (matB[3,4] * mpcLambda[6,3]) + (matB[4,4] * mpcLambda[6,4]) + (matB[5,4] * mpcLambda[6,5]) + (matB[6,4] * mpcLambda[6,6]) + (matB[7,4] * mpcLambda[6,7]) + (matB[8,4] * mpcLambda[6,8]);
    mpcU[5,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[5,4] - (rMPC_PGD_Alpha * mpcGradU[5,4])));
    (* Gradient & Box Projection at Horizon Step k = 6 *)
    mpcGradU[6,1] := (matR[1,1] * mpcU[6,1]) + (matR[1,2] * mpcU[6,2]) + (matR[1,3] * mpcU[6,3]) + (matR[1,4] * mpcU[6,4])
                     + (matB[1,1] * mpcLambda[7,1]) + (matB[2,1] * mpcLambda[7,2]) + (matB[3,1] * mpcLambda[7,3]) + (matB[4,1] * mpcLambda[7,4]) + (matB[5,1] * mpcLambda[7,5]) + (matB[6,1] * mpcLambda[7,6]) + (matB[7,1] * mpcLambda[7,7]) + (matB[8,1] * mpcLambda[7,8]);
    mpcU[6,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,1] - (rMPC_PGD_Alpha * mpcGradU[6,1])));
    mpcGradU[6,2] := (matR[2,1] * mpcU[6,1]) + (matR[2,2] * mpcU[6,2]) + (matR[2,3] * mpcU[6,3]) + (matR[2,4] * mpcU[6,4])
                     + (matB[1,2] * mpcLambda[7,1]) + (matB[2,2] * mpcLambda[7,2]) + (matB[3,2] * mpcLambda[7,3]) + (matB[4,2] * mpcLambda[7,4]) + (matB[5,2] * mpcLambda[7,5]) + (matB[6,2] * mpcLambda[7,6]) + (matB[7,2] * mpcLambda[7,7]) + (matB[8,2] * mpcLambda[7,8]);
    mpcU[6,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,2] - (rMPC_PGD_Alpha * mpcGradU[6,2])));
    mpcGradU[6,3] := (matR[3,1] * mpcU[6,1]) + (matR[3,2] * mpcU[6,2]) + (matR[3,3] * mpcU[6,3]) + (matR[3,4] * mpcU[6,4])
                     + (matB[1,3] * mpcLambda[7,1]) + (matB[2,3] * mpcLambda[7,2]) + (matB[3,3] * mpcLambda[7,3]) + (matB[4,3] * mpcLambda[7,4]) + (matB[5,3] * mpcLambda[7,5]) + (matB[6,3] * mpcLambda[7,6]) + (matB[7,3] * mpcLambda[7,7]) + (matB[8,3] * mpcLambda[7,8]);
    mpcU[6,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,3] - (rMPC_PGD_Alpha * mpcGradU[6,3])));
    mpcGradU[6,4] := (matR[4,1] * mpcU[6,1]) + (matR[4,2] * mpcU[6,2]) + (matR[4,3] * mpcU[6,3]) + (matR[4,4] * mpcU[6,4])
                     + (matB[1,4] * mpcLambda[7,1]) + (matB[2,4] * mpcLambda[7,2]) + (matB[3,4] * mpcLambda[7,3]) + (matB[4,4] * mpcLambda[7,4]) + (matB[5,4] * mpcLambda[7,5]) + (matB[6,4] * mpcLambda[7,6]) + (matB[7,4] * mpcLambda[7,7]) + (matB[8,4] * mpcLambda[7,8]);
    mpcU[6,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[6,4] - (rMPC_PGD_Alpha * mpcGradU[6,4])));
    (* Gradient & Box Projection at Horizon Step k = 7 *)
    mpcGradU[7,1] := (matR[1,1] * mpcU[7,1]) + (matR[1,2] * mpcU[7,2]) + (matR[1,3] * mpcU[7,3]) + (matR[1,4] * mpcU[7,4])
                     + (matB[1,1] * mpcLambda[8,1]) + (matB[2,1] * mpcLambda[8,2]) + (matB[3,1] * mpcLambda[8,3]) + (matB[4,1] * mpcLambda[8,4]) + (matB[5,1] * mpcLambda[8,5]) + (matB[6,1] * mpcLambda[8,6]) + (matB[7,1] * mpcLambda[8,7]) + (matB[8,1] * mpcLambda[8,8]);
    mpcU[7,1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,1] - (rMPC_PGD_Alpha * mpcGradU[7,1])));
    mpcGradU[7,2] := (matR[2,1] * mpcU[7,1]) + (matR[2,2] * mpcU[7,2]) + (matR[2,3] * mpcU[7,3]) + (matR[2,4] * mpcU[7,4])
                     + (matB[1,2] * mpcLambda[8,1]) + (matB[2,2] * mpcLambda[8,2]) + (matB[3,2] * mpcLambda[8,3]) + (matB[4,2] * mpcLambda[8,4]) + (matB[5,2] * mpcLambda[8,5]) + (matB[6,2] * mpcLambda[8,6]) + (matB[7,2] * mpcLambda[8,7]) + (matB[8,2] * mpcLambda[8,8]);
    mpcU[7,2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,2] - (rMPC_PGD_Alpha * mpcGradU[7,2])));
    mpcGradU[7,3] := (matR[3,1] * mpcU[7,1]) + (matR[3,2] * mpcU[7,2]) + (matR[3,3] * mpcU[7,3]) + (matR[3,4] * mpcU[7,4])
                     + (matB[1,3] * mpcLambda[8,1]) + (matB[2,3] * mpcLambda[8,2]) + (matB[3,3] * mpcLambda[8,3]) + (matB[4,3] * mpcLambda[8,4]) + (matB[5,3] * mpcLambda[8,5]) + (matB[6,3] * mpcLambda[8,6]) + (matB[7,3] * mpcLambda[8,7]) + (matB[8,3] * mpcLambda[8,8]);
    mpcU[7,3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,3] - (rMPC_PGD_Alpha * mpcGradU[7,3])));
    mpcGradU[7,4] := (matR[4,1] * mpcU[7,1]) + (matR[4,2] * mpcU[7,2]) + (matR[4,3] * mpcU[7,3]) + (matR[4,4] * mpcU[7,4])
                     + (matB[1,4] * mpcLambda[8,1]) + (matB[2,4] * mpcLambda[8,2]) + (matB[3,4] * mpcLambda[8,3]) + (matB[4,4] * mpcLambda[8,4]) + (matB[5,4] * mpcLambda[8,5]) + (matB[6,4] * mpcLambda[8,6]) + (matB[7,4] * mpcLambda[8,7]) + (matB[8,4] * mpcLambda[8,8]);
    mpcU[7,4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[7,4] - (rMPC_PGD_Alpha * mpcGradU[7,4])));

    (* --- Step 3.2: Evaluate Exact Quadratic Stage & Terminal Cost J(x, u) --- *)
    rMPC_StageCost := 0.0;
    (* Stage Cost Contribution at k = 0 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,1] * ((matR[1,1] * mpcU[0,1]) + (matR[1,2] * mpcU[0,2]) + (matR[1,3] * mpcU[0,3]) + (matR[1,4] * mpcU[0,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,2] * ((matR[2,1] * mpcU[0,1]) + (matR[2,2] * mpcU[0,2]) + (matR[2,3] * mpcU[0,3]) + (matR[2,4] * mpcU[0,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,3] * ((matR[3,1] * mpcU[0,1]) + (matR[3,2] * mpcU[0,2]) + (matR[3,3] * mpcU[0,3]) + (matR[3,4] * mpcU[0,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,4] * ((matR[4,1] * mpcU[0,1]) + (matR[4,2] * mpcU[0,2]) + (matR[4,3] * mpcU[0,3]) + (matR[4,4] * mpcU[0,4])));
    (* Stage Cost Contribution at k = 1 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,1] * ((matR[1,1] * mpcU[1,1]) + (matR[1,2] * mpcU[1,2]) + (matR[1,3] * mpcU[1,3]) + (matR[1,4] * mpcU[1,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,2] * ((matR[2,1] * mpcU[1,1]) + (matR[2,2] * mpcU[1,2]) + (matR[2,3] * mpcU[1,3]) + (matR[2,4] * mpcU[1,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,3] * ((matR[3,1] * mpcU[1,1]) + (matR[3,2] * mpcU[1,2]) + (matR[3,3] * mpcU[1,3]) + (matR[3,4] * mpcU[1,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,4] * ((matR[4,1] * mpcU[1,1]) + (matR[4,2] * mpcU[1,2]) + (matR[4,3] * mpcU[1,3]) + (matR[4,4] * mpcU[1,4])));
    (* Stage Cost Contribution at k = 2 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,1] * ((matR[1,1] * mpcU[2,1]) + (matR[1,2] * mpcU[2,2]) + (matR[1,3] * mpcU[2,3]) + (matR[1,4] * mpcU[2,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,2] * ((matR[2,1] * mpcU[2,1]) + (matR[2,2] * mpcU[2,2]) + (matR[2,3] * mpcU[2,3]) + (matR[2,4] * mpcU[2,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,3] * ((matR[3,1] * mpcU[2,1]) + (matR[3,2] * mpcU[2,2]) + (matR[3,3] * mpcU[2,3]) + (matR[3,4] * mpcU[2,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,4] * ((matR[4,1] * mpcU[2,1]) + (matR[4,2] * mpcU[2,2]) + (matR[4,3] * mpcU[2,3]) + (matR[4,4] * mpcU[2,4])));
    (* Stage Cost Contribution at k = 3 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,1] * ((matR[1,1] * mpcU[3,1]) + (matR[1,2] * mpcU[3,2]) + (matR[1,3] * mpcU[3,3]) + (matR[1,4] * mpcU[3,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,2] * ((matR[2,1] * mpcU[3,1]) + (matR[2,2] * mpcU[3,2]) + (matR[2,3] * mpcU[3,3]) + (matR[2,4] * mpcU[3,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,3] * ((matR[3,1] * mpcU[3,1]) + (matR[3,2] * mpcU[3,2]) + (matR[3,3] * mpcU[3,3]) + (matR[3,4] * mpcU[3,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,4] * ((matR[4,1] * mpcU[3,1]) + (matR[4,2] * mpcU[3,2]) + (matR[4,3] * mpcU[3,3]) + (matR[4,4] * mpcU[3,4])));
    (* Stage Cost Contribution at k = 4 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,1] * ((matR[1,1] * mpcU[4,1]) + (matR[1,2] * mpcU[4,2]) + (matR[1,3] * mpcU[4,3]) + (matR[1,4] * mpcU[4,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,2] * ((matR[2,1] * mpcU[4,1]) + (matR[2,2] * mpcU[4,2]) + (matR[2,3] * mpcU[4,3]) + (matR[2,4] * mpcU[4,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,3] * ((matR[3,1] * mpcU[4,1]) + (matR[3,2] * mpcU[4,2]) + (matR[3,3] * mpcU[4,3]) + (matR[3,4] * mpcU[4,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,4] * ((matR[4,1] * mpcU[4,1]) + (matR[4,2] * mpcU[4,2]) + (matR[4,3] * mpcU[4,3]) + (matR[4,4] * mpcU[4,4])));
    (* Stage Cost Contribution at k = 5 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,1] * ((matR[1,1] * mpcU[5,1]) + (matR[1,2] * mpcU[5,2]) + (matR[1,3] * mpcU[5,3]) + (matR[1,4] * mpcU[5,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,2] * ((matR[2,1] * mpcU[5,1]) + (matR[2,2] * mpcU[5,2]) + (matR[2,3] * mpcU[5,3]) + (matR[2,4] * mpcU[5,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,3] * ((matR[3,1] * mpcU[5,1]) + (matR[3,2] * mpcU[5,2]) + (matR[3,3] * mpcU[5,3]) + (matR[3,4] * mpcU[5,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,4] * ((matR[4,1] * mpcU[5,1]) + (matR[4,2] * mpcU[5,2]) + (matR[4,3] * mpcU[5,3]) + (matR[4,4] * mpcU[5,4])));
    (* Stage Cost Contribution at k = 6 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,1] * ((matR[1,1] * mpcU[6,1]) + (matR[1,2] * mpcU[6,2]) + (matR[1,3] * mpcU[6,3]) + (matR[1,4] * mpcU[6,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,2] * ((matR[2,1] * mpcU[6,1]) + (matR[2,2] * mpcU[6,2]) + (matR[2,3] * mpcU[6,3]) + (matR[2,4] * mpcU[6,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,3] * ((matR[3,1] * mpcU[6,1]) + (matR[3,2] * mpcU[6,2]) + (matR[3,3] * mpcU[6,3]) + (matR[3,4] * mpcU[6,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,4] * ((matR[4,1] * mpcU[6,1]) + (matR[4,2] * mpcU[6,2]) + (matR[4,3] * mpcU[6,3]) + (matR[4,4] * mpcU[6,4])));
    (* Stage Cost Contribution at k = 7 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,1] * ((matR[1,1] * mpcU[7,1]) + (matR[1,2] * mpcU[7,2]) + (matR[1,3] * mpcU[7,3]) + (matR[1,4] * mpcU[7,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,2] * ((matR[2,1] * mpcU[7,1]) + (matR[2,2] * mpcU[7,2]) + (matR[2,3] * mpcU[7,3]) + (matR[2,4] * mpcU[7,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,3] * ((matR[3,1] * mpcU[7,1]) + (matR[3,2] * mpcU[7,2]) + (matR[3,3] * mpcU[7,3]) + (matR[3,4] * mpcU[7,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,4] * ((matR[4,1] * mpcU[7,1]) + (matR[4,2] * mpcU[7,2]) + (matR[4,3] * mpcU[7,3]) + (matR[4,4] * mpcU[7,4])));

    rMPC_TerminalCost := 0.0;
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,1] - vecX_ref[1]) * ((matP_Term[1,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[1,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[1,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[1,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[1,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[1,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[1,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[1,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,2] - vecX_ref[2]) * ((matP_Term[2,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[2,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[2,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[2,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[2,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[2,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[2,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[2,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,3] - vecX_ref[3]) * ((matP_Term[3,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[3,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[3,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[3,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[3,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[3,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[3,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[3,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,4] - vecX_ref[4]) * ((matP_Term[4,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[4,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[4,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[4,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[4,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[4,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[4,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[4,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,5] - vecX_ref[5]) * ((matP_Term[5,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[5,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[5,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[5,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[5,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[5,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[5,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[5,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,6] - vecX_ref[6]) * ((matP_Term[6,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[6,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[6,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[6,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[6,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[6,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[6,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[6,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,7] - vecX_ref[7]) * ((matP_Term[7,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[7,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[7,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[7,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[7,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[7,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[7,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[7,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,8] - vecX_ref[8]) * ((matP_Term[8,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[8,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[8,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[8,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[8,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[8,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[8,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[8,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_ObjectiveJ := rMPC_StageCost + rMPC_TerminalCost; (* Total MPC objective J [cost] *)

    (* --- Step 3.3: Extract Receding First Control Move u*[0] with Slew-Rate Clamping --- *)
    IF (mpcU[0,1] - mpcU_Prev[1]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[1] := mpcU_Prev[1] + (rMaxTorqueSlew_Nm_s * rTs);
    ELSIF (mpcU_Prev[1] - mpcU[0,1]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[1] := mpcU_Prev[1] - (rMaxTorqueSlew_Nm_s * rTs);
    ELSE
        vecU_applied[1] := mpcU[0,1];
    END_IF;
    vecU_applied[1] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, vecU_applied[1]));
    mpcU_Prev[1] := vecU_applied[1];
    rCmd_Roller_FL_Torque_Nm := vecU_applied[1]; (* Commit roller torque [Nm] *)
    IF (mpcU[0,2] - mpcU_Prev[2]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[2] := mpcU_Prev[2] + (rMaxTorqueSlew_Nm_s * rTs);
    ELSIF (mpcU_Prev[2] - mpcU[0,2]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[2] := mpcU_Prev[2] - (rMaxTorqueSlew_Nm_s * rTs);
    ELSE
        vecU_applied[2] := mpcU[0,2];
    END_IF;
    vecU_applied[2] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, vecU_applied[2]));
    mpcU_Prev[2] := vecU_applied[2];
    rCmd_Roller_FR_Torque_Nm := vecU_applied[2]; (* Commit roller torque [Nm] *)
    IF (mpcU[0,3] - mpcU_Prev[3]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[3] := mpcU_Prev[3] + (rMaxTorqueSlew_Nm_s * rTs);
    ELSIF (mpcU_Prev[3] - mpcU[0,3]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[3] := mpcU_Prev[3] - (rMaxTorqueSlew_Nm_s * rTs);
    ELSE
        vecU_applied[3] := mpcU[0,3];
    END_IF;
    vecU_applied[3] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, vecU_applied[3]));
    mpcU_Prev[3] := vecU_applied[3];
    rCmd_Roller_RL_Torque_Nm := vecU_applied[3]; (* Commit roller torque [Nm] *)
    IF (mpcU[0,4] - mpcU_Prev[4]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[4] := mpcU_Prev[4] + (rMaxTorqueSlew_Nm_s * rTs);
    ELSIF (mpcU_Prev[4] - mpcU[0,4]) > (rMaxTorqueSlew_Nm_s * rTs) THEN
        vecU_applied[4] := mpcU_Prev[4] - (rMaxTorqueSlew_Nm_s * rTs);
    ELSE
        vecU_applied[4] := mpcU[0,4];
    END_IF;
    vecU_applied[4] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, vecU_applied[4]));
    mpcU_Prev[4] := vecU_applied[4];
    rCmd_Roller_RR_Torque_Nm := vecU_applied[4]; (* Commit roller torque [Nm] *)
ELSE
    (* Drive Disabled or STO Active -> Zero Torque & Reset MPC Horizon *)
    rMPC_ObjectiveJ := 0.0;
    vecU_applied[1] := 0.0;
    mpcU_Prev[1] := 0.0;
    rCmd_Roller_FL_Torque_Nm := 0.0;
    vecU_applied[2] := 0.0;
    mpcU_Prev[2] := 0.0;
    rCmd_Roller_FR_Torque_Nm := 0.0;
    vecU_applied[3] := 0.0;
    mpcU_Prev[3] := 0.0;
    rCmd_Roller_RL_Torque_Nm := 0.0;
    vecU_applied[4] := 0.0;
    mpcU_Prev[4] := 0.0;
    rCmd_Roller_RR_Torque_Nm := 0.0;
END_IF;

(* Speed Reference Synchronization Outputs [km/h] *)
rCmd_Roller_FL_SpeedRef_kmh := rDynoRampTarget_kmh;
rCmd_Roller_FR_SpeedRef_kmh := rDynoRampTarget_kmh;
rCmd_Roller_RL_SpeedRef_kmh := rDynoRampTarget_kmh;
rCmd_Roller_RR_SpeedRef_kmh := rDynoRampTarget_kmh;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS,   *)
(*          ON/OFF DEBOUNCE TIMERS, CHATTER DETECTION & PRIORITY ESCALATION     *)
(* ============================================================================ *)

(* Map Live Process Variables arrAlm_PV[1..16] *)
arrAlm_PV[1]  := rOut_FrontTotalToe_deg;                               (* Front total toe [deg] *)
arrAlm_PV[2]  := rOut_RearTotalToe_deg;                                (* Rear total toe [deg] *)
arrAlm_PV[3]  := rOut_ThrustAngle_deg;                                 (* Thrust angle [deg] *)
arrAlm_PV[4]  := rOut_FrontCrossCamber_deg;                            (* Front cross camber [deg] *)
arrAlm_PV[5]  := rOut_FrontCrossCaster_deg;                            (* Front cross caster [deg] *)
arrAlm_PV[6]  := rOut_AxleSetbackDiff_mm;                              (* Axle setback diff [mm] *)
arrAlm_PV[7]  := rOut_DynoMeanSpeed_kmh;                               (* Mean dyno speed [km/h] *)
arrAlm_PV[8]  := rOut_DynoSyncError_kmh;                               (* Inter-axle sync error [km/h] *)
arrAlm_PV[9]  := arrTMR_VotedVal[3];                                   (* Clamp air pressure [bar] *)
arrAlm_PV[10] := arrTMR_VotedVal[1];                                   (* Centering LVDT Left [mm] *)
arrAlm_PV[11] := arrTMR_VotedVal[2];                                   (* Centering LVDT Right [mm] *)
arrAlm_PV[12] := arrTMR_VotedVal[6];                                   (* Steering robot torque [Nm] *)
arrAlm_PV[13] := rDyno_DriveTemp_degC;                                 (* Dyno IGBT heatsink [deg C] *)
arrAlm_PV[14] := rDyno_DCBusVoltage_V;                                 (* Dyno DC bus voltage [V] *)
arrAlm_PV[15] := rRollerLift_HydPress_bar;                             (* Lift hydraulic pressure [bar] *)
arrAlm_PV[16] := rWheelbaseServoPos_mm - rCmd_WheelbaseServoPos_mm;    (* Wheelbase servo err [mm] *)

iOut_HighestAlarmPriority := 0;
iOut_ActiveAlarmCount := 0;

(* --- ISA-18.2 ALARM TAG 01: Front Total Toe [deg] --- *)
IF NOT arrAlm_Shelved[1] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[1] >= arrAlm_HH_SP[1] THEN
        arrAlm_OnTimer_ms[1] := arrAlm_OnTimer_ms[1] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[1] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[1] THEN
                arrAlm_HH_Active[1] := TRUE;
                arrAlm_Acked[1] := FALSE;
                arrAlm_TransitionCnt[1] := arrAlm_TransitionCnt[1] + 1;
            END_IF;
            arrAlm_OffTimer_ms[1] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[1] AND (arrAlm_PV[1] <= (arrAlm_HH_SP[1] - arrAlm_Deadband[1])) THEN
        arrAlm_OffTimer_ms[1] := arrAlm_OffTimer_ms[1] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[1] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[1] := FALSE;
            arrAlm_OnTimer_ms[1] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[1] >= arrAlm_H_SP[1]) AND (NOT arrAlm_HH_Active[1]) THEN
        IF NOT arrAlm_H_Active[1] THEN
            arrAlm_OnTimer_ms[1] := arrAlm_OnTimer_ms[1] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[1] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[1] := TRUE;
                arrAlm_Acked[1] := FALSE;
                arrAlm_TransitionCnt[1] := arrAlm_TransitionCnt[1] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[1] AND (arrAlm_PV[1] <= (arrAlm_H_SP[1] - arrAlm_Deadband[1])) THEN
        arrAlm_H_Active[1] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[1] <= arrAlm_LL_SP[1] THEN
        arrAlm_OnTimer_ms[1] := arrAlm_OnTimer_ms[1] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[1] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[1] THEN
                arrAlm_LL_Active[1] := TRUE;
                arrAlm_Acked[1] := FALSE;
                arrAlm_TransitionCnt[1] := arrAlm_TransitionCnt[1] + 1;
            END_IF;
            arrAlm_OffTimer_ms[1] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[1] AND (arrAlm_PV[1] >= (arrAlm_LL_SP[1] + arrAlm_Deadband[1])) THEN
        arrAlm_OffTimer_ms[1] := arrAlm_OffTimer_ms[1] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[1] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[1] := FALSE;
            arrAlm_OnTimer_ms[1] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[1] <= arrAlm_L_SP[1]) AND (NOT arrAlm_LL_Active[1]) THEN
        IF NOT arrAlm_L_Active[1] THEN
            arrAlm_OnTimer_ms[1] := arrAlm_OnTimer_ms[1] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[1] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[1] := TRUE;
                arrAlm_Acked[1] := FALSE;
                arrAlm_TransitionCnt[1] := arrAlm_TransitionCnt[1] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[1] AND (arrAlm_PV[1] >= (arrAlm_L_SP[1] + arrAlm_Deadband[1])) THEN
        arrAlm_L_Active[1] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[1] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[1] >= 6 THEN
        bAlm_ChatterDetected[1] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[1] OR arrAlm_LL_Active[1] THEN
        arrAlm_Priority[1] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[1] OR arrAlm_L_Active[1] THEN
        IF bAlm_ChatterDetected[1] THEN
            arrAlm_Priority[1] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[1] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[1] := 0;
        arrAlm_OnTimer_ms[1] := 0.0;
    END_IF;
    IF arrAlm_Priority[1] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[1];
    END_IF;
ELSE
    arrAlm_Priority[1] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 02: Rear Total Toe [deg] --- *)
IF NOT arrAlm_Shelved[2] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[2] >= arrAlm_HH_SP[2] THEN
        arrAlm_OnTimer_ms[2] := arrAlm_OnTimer_ms[2] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[2] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[2] THEN
                arrAlm_HH_Active[2] := TRUE;
                arrAlm_Acked[2] := FALSE;
                arrAlm_TransitionCnt[2] := arrAlm_TransitionCnt[2] + 1;
            END_IF;
            arrAlm_OffTimer_ms[2] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[2] AND (arrAlm_PV[2] <= (arrAlm_HH_SP[2] - arrAlm_Deadband[2])) THEN
        arrAlm_OffTimer_ms[2] := arrAlm_OffTimer_ms[2] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[2] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[2] := FALSE;
            arrAlm_OnTimer_ms[2] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[2] >= arrAlm_H_SP[2]) AND (NOT arrAlm_HH_Active[2]) THEN
        IF NOT arrAlm_H_Active[2] THEN
            arrAlm_OnTimer_ms[2] := arrAlm_OnTimer_ms[2] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[2] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[2] := TRUE;
                arrAlm_Acked[2] := FALSE;
                arrAlm_TransitionCnt[2] := arrAlm_TransitionCnt[2] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[2] AND (arrAlm_PV[2] <= (arrAlm_H_SP[2] - arrAlm_Deadband[2])) THEN
        arrAlm_H_Active[2] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[2] <= arrAlm_LL_SP[2] THEN
        arrAlm_OnTimer_ms[2] := arrAlm_OnTimer_ms[2] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[2] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[2] THEN
                arrAlm_LL_Active[2] := TRUE;
                arrAlm_Acked[2] := FALSE;
                arrAlm_TransitionCnt[2] := arrAlm_TransitionCnt[2] + 1;
            END_IF;
            arrAlm_OffTimer_ms[2] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[2] AND (arrAlm_PV[2] >= (arrAlm_LL_SP[2] + arrAlm_Deadband[2])) THEN
        arrAlm_OffTimer_ms[2] := arrAlm_OffTimer_ms[2] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[2] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[2] := FALSE;
            arrAlm_OnTimer_ms[2] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[2] <= arrAlm_L_SP[2]) AND (NOT arrAlm_LL_Active[2]) THEN
        IF NOT arrAlm_L_Active[2] THEN
            arrAlm_OnTimer_ms[2] := arrAlm_OnTimer_ms[2] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[2] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[2] := TRUE;
                arrAlm_Acked[2] := FALSE;
                arrAlm_TransitionCnt[2] := arrAlm_TransitionCnt[2] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[2] AND (arrAlm_PV[2] >= (arrAlm_L_SP[2] + arrAlm_Deadband[2])) THEN
        arrAlm_L_Active[2] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[2] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[2] >= 6 THEN
        bAlm_ChatterDetected[2] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[2] OR arrAlm_LL_Active[2] THEN
        arrAlm_Priority[2] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[2] OR arrAlm_L_Active[2] THEN
        IF bAlm_ChatterDetected[2] THEN
            arrAlm_Priority[2] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[2] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[2] := 0;
        arrAlm_OnTimer_ms[2] := 0.0;
    END_IF;
    IF arrAlm_Priority[2] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[2];
    END_IF;
ELSE
    arrAlm_Priority[2] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 03: Geometric Thrust Angle [deg] --- *)
IF NOT arrAlm_Shelved[3] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[3] >= arrAlm_HH_SP[3] THEN
        arrAlm_OnTimer_ms[3] := arrAlm_OnTimer_ms[3] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[3] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[3] THEN
                arrAlm_HH_Active[3] := TRUE;
                arrAlm_Acked[3] := FALSE;
                arrAlm_TransitionCnt[3] := arrAlm_TransitionCnt[3] + 1;
            END_IF;
            arrAlm_OffTimer_ms[3] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[3] AND (arrAlm_PV[3] <= (arrAlm_HH_SP[3] - arrAlm_Deadband[3])) THEN
        arrAlm_OffTimer_ms[3] := arrAlm_OffTimer_ms[3] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[3] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[3] := FALSE;
            arrAlm_OnTimer_ms[3] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[3] >= arrAlm_H_SP[3]) AND (NOT arrAlm_HH_Active[3]) THEN
        IF NOT arrAlm_H_Active[3] THEN
            arrAlm_OnTimer_ms[3] := arrAlm_OnTimer_ms[3] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[3] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[3] := TRUE;
                arrAlm_Acked[3] := FALSE;
                arrAlm_TransitionCnt[3] := arrAlm_TransitionCnt[3] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[3] AND (arrAlm_PV[3] <= (arrAlm_H_SP[3] - arrAlm_Deadband[3])) THEN
        arrAlm_H_Active[3] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[3] <= arrAlm_LL_SP[3] THEN
        arrAlm_OnTimer_ms[3] := arrAlm_OnTimer_ms[3] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[3] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[3] THEN
                arrAlm_LL_Active[3] := TRUE;
                arrAlm_Acked[3] := FALSE;
                arrAlm_TransitionCnt[3] := arrAlm_TransitionCnt[3] + 1;
            END_IF;
            arrAlm_OffTimer_ms[3] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[3] AND (arrAlm_PV[3] >= (arrAlm_LL_SP[3] + arrAlm_Deadband[3])) THEN
        arrAlm_OffTimer_ms[3] := arrAlm_OffTimer_ms[3] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[3] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[3] := FALSE;
            arrAlm_OnTimer_ms[3] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[3] <= arrAlm_L_SP[3]) AND (NOT arrAlm_LL_Active[3]) THEN
        IF NOT arrAlm_L_Active[3] THEN
            arrAlm_OnTimer_ms[3] := arrAlm_OnTimer_ms[3] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[3] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[3] := TRUE;
                arrAlm_Acked[3] := FALSE;
                arrAlm_TransitionCnt[3] := arrAlm_TransitionCnt[3] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[3] AND (arrAlm_PV[3] >= (arrAlm_L_SP[3] + arrAlm_Deadband[3])) THEN
        arrAlm_L_Active[3] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[3] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[3] >= 6 THEN
        bAlm_ChatterDetected[3] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[3] OR arrAlm_LL_Active[3] THEN
        arrAlm_Priority[3] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[3] OR arrAlm_L_Active[3] THEN
        IF bAlm_ChatterDetected[3] THEN
            arrAlm_Priority[3] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[3] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[3] := 0;
        arrAlm_OnTimer_ms[3] := 0.0;
    END_IF;
    IF arrAlm_Priority[3] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[3];
    END_IF;
ELSE
    arrAlm_Priority[3] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 04: Front Cross Camber [deg] --- *)
IF NOT arrAlm_Shelved[4] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[4] >= arrAlm_HH_SP[4] THEN
        arrAlm_OnTimer_ms[4] := arrAlm_OnTimer_ms[4] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[4] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[4] THEN
                arrAlm_HH_Active[4] := TRUE;
                arrAlm_Acked[4] := FALSE;
                arrAlm_TransitionCnt[4] := arrAlm_TransitionCnt[4] + 1;
            END_IF;
            arrAlm_OffTimer_ms[4] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[4] AND (arrAlm_PV[4] <= (arrAlm_HH_SP[4] - arrAlm_Deadband[4])) THEN
        arrAlm_OffTimer_ms[4] := arrAlm_OffTimer_ms[4] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[4] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[4] := FALSE;
            arrAlm_OnTimer_ms[4] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[4] >= arrAlm_H_SP[4]) AND (NOT arrAlm_HH_Active[4]) THEN
        IF NOT arrAlm_H_Active[4] THEN
            arrAlm_OnTimer_ms[4] := arrAlm_OnTimer_ms[4] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[4] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[4] := TRUE;
                arrAlm_Acked[4] := FALSE;
                arrAlm_TransitionCnt[4] := arrAlm_TransitionCnt[4] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[4] AND (arrAlm_PV[4] <= (arrAlm_H_SP[4] - arrAlm_Deadband[4])) THEN
        arrAlm_H_Active[4] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[4] <= arrAlm_LL_SP[4] THEN
        arrAlm_OnTimer_ms[4] := arrAlm_OnTimer_ms[4] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[4] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[4] THEN
                arrAlm_LL_Active[4] := TRUE;
                arrAlm_Acked[4] := FALSE;
                arrAlm_TransitionCnt[4] := arrAlm_TransitionCnt[4] + 1;
            END_IF;
            arrAlm_OffTimer_ms[4] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[4] AND (arrAlm_PV[4] >= (arrAlm_LL_SP[4] + arrAlm_Deadband[4])) THEN
        arrAlm_OffTimer_ms[4] := arrAlm_OffTimer_ms[4] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[4] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[4] := FALSE;
            arrAlm_OnTimer_ms[4] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[4] <= arrAlm_L_SP[4]) AND (NOT arrAlm_LL_Active[4]) THEN
        IF NOT arrAlm_L_Active[4] THEN
            arrAlm_OnTimer_ms[4] := arrAlm_OnTimer_ms[4] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[4] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[4] := TRUE;
                arrAlm_Acked[4] := FALSE;
                arrAlm_TransitionCnt[4] := arrAlm_TransitionCnt[4] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[4] AND (arrAlm_PV[4] >= (arrAlm_L_SP[4] + arrAlm_Deadband[4])) THEN
        arrAlm_L_Active[4] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[4] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[4] >= 6 THEN
        bAlm_ChatterDetected[4] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[4] OR arrAlm_LL_Active[4] THEN
        arrAlm_Priority[4] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[4] OR arrAlm_L_Active[4] THEN
        IF bAlm_ChatterDetected[4] THEN
            arrAlm_Priority[4] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[4] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[4] := 0;
        arrAlm_OnTimer_ms[4] := 0.0;
    END_IF;
    IF arrAlm_Priority[4] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[4];
    END_IF;
ELSE
    arrAlm_Priority[4] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 05: Front Cross Caster [deg] --- *)
IF NOT arrAlm_Shelved[5] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[5] >= arrAlm_HH_SP[5] THEN
        arrAlm_OnTimer_ms[5] := arrAlm_OnTimer_ms[5] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[5] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[5] THEN
                arrAlm_HH_Active[5] := TRUE;
                arrAlm_Acked[5] := FALSE;
                arrAlm_TransitionCnt[5] := arrAlm_TransitionCnt[5] + 1;
            END_IF;
            arrAlm_OffTimer_ms[5] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[5] AND (arrAlm_PV[5] <= (arrAlm_HH_SP[5] - arrAlm_Deadband[5])) THEN
        arrAlm_OffTimer_ms[5] := arrAlm_OffTimer_ms[5] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[5] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[5] := FALSE;
            arrAlm_OnTimer_ms[5] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[5] >= arrAlm_H_SP[5]) AND (NOT arrAlm_HH_Active[5]) THEN
        IF NOT arrAlm_H_Active[5] THEN
            arrAlm_OnTimer_ms[5] := arrAlm_OnTimer_ms[5] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[5] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[5] := TRUE;
                arrAlm_Acked[5] := FALSE;
                arrAlm_TransitionCnt[5] := arrAlm_TransitionCnt[5] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[5] AND (arrAlm_PV[5] <= (arrAlm_H_SP[5] - arrAlm_Deadband[5])) THEN
        arrAlm_H_Active[5] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[5] <= arrAlm_LL_SP[5] THEN
        arrAlm_OnTimer_ms[5] := arrAlm_OnTimer_ms[5] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[5] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[5] THEN
                arrAlm_LL_Active[5] := TRUE;
                arrAlm_Acked[5] := FALSE;
                arrAlm_TransitionCnt[5] := arrAlm_TransitionCnt[5] + 1;
            END_IF;
            arrAlm_OffTimer_ms[5] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[5] AND (arrAlm_PV[5] >= (arrAlm_LL_SP[5] + arrAlm_Deadband[5])) THEN
        arrAlm_OffTimer_ms[5] := arrAlm_OffTimer_ms[5] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[5] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[5] := FALSE;
            arrAlm_OnTimer_ms[5] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[5] <= arrAlm_L_SP[5]) AND (NOT arrAlm_LL_Active[5]) THEN
        IF NOT arrAlm_L_Active[5] THEN
            arrAlm_OnTimer_ms[5] := arrAlm_OnTimer_ms[5] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[5] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[5] := TRUE;
                arrAlm_Acked[5] := FALSE;
                arrAlm_TransitionCnt[5] := arrAlm_TransitionCnt[5] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[5] AND (arrAlm_PV[5] >= (arrAlm_L_SP[5] + arrAlm_Deadband[5])) THEN
        arrAlm_L_Active[5] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[5] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[5] >= 6 THEN
        bAlm_ChatterDetected[5] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[5] OR arrAlm_LL_Active[5] THEN
        arrAlm_Priority[5] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[5] OR arrAlm_L_Active[5] THEN
        IF bAlm_ChatterDetected[5] THEN
            arrAlm_Priority[5] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[5] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[5] := 0;
        arrAlm_OnTimer_ms[5] := 0.0;
    END_IF;
    IF arrAlm_Priority[5] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[5];
    END_IF;
ELSE
    arrAlm_Priority[5] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 06: Inter-Axle Setback Differential [mm] --- *)
IF NOT arrAlm_Shelved[6] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[6] >= arrAlm_HH_SP[6] THEN
        arrAlm_OnTimer_ms[6] := arrAlm_OnTimer_ms[6] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[6] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[6] THEN
                arrAlm_HH_Active[6] := TRUE;
                arrAlm_Acked[6] := FALSE;
                arrAlm_TransitionCnt[6] := arrAlm_TransitionCnt[6] + 1;
            END_IF;
            arrAlm_OffTimer_ms[6] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[6] AND (arrAlm_PV[6] <= (arrAlm_HH_SP[6] - arrAlm_Deadband[6])) THEN
        arrAlm_OffTimer_ms[6] := arrAlm_OffTimer_ms[6] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[6] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[6] := FALSE;
            arrAlm_OnTimer_ms[6] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[6] >= arrAlm_H_SP[6]) AND (NOT arrAlm_HH_Active[6]) THEN
        IF NOT arrAlm_H_Active[6] THEN
            arrAlm_OnTimer_ms[6] := arrAlm_OnTimer_ms[6] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[6] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[6] := TRUE;
                arrAlm_Acked[6] := FALSE;
                arrAlm_TransitionCnt[6] := arrAlm_TransitionCnt[6] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[6] AND (arrAlm_PV[6] <= (arrAlm_H_SP[6] - arrAlm_Deadband[6])) THEN
        arrAlm_H_Active[6] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[6] <= arrAlm_LL_SP[6] THEN
        arrAlm_OnTimer_ms[6] := arrAlm_OnTimer_ms[6] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[6] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[6] THEN
                arrAlm_LL_Active[6] := TRUE;
                arrAlm_Acked[6] := FALSE;
                arrAlm_TransitionCnt[6] := arrAlm_TransitionCnt[6] + 1;
            END_IF;
            arrAlm_OffTimer_ms[6] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[6] AND (arrAlm_PV[6] >= (arrAlm_LL_SP[6] + arrAlm_Deadband[6])) THEN
        arrAlm_OffTimer_ms[6] := arrAlm_OffTimer_ms[6] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[6] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[6] := FALSE;
            arrAlm_OnTimer_ms[6] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[6] <= arrAlm_L_SP[6]) AND (NOT arrAlm_LL_Active[6]) THEN
        IF NOT arrAlm_L_Active[6] THEN
            arrAlm_OnTimer_ms[6] := arrAlm_OnTimer_ms[6] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[6] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[6] := TRUE;
                arrAlm_Acked[6] := FALSE;
                arrAlm_TransitionCnt[6] := arrAlm_TransitionCnt[6] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[6] AND (arrAlm_PV[6] >= (arrAlm_L_SP[6] + arrAlm_Deadband[6])) THEN
        arrAlm_L_Active[6] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[6] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[6] >= 6 THEN
        bAlm_ChatterDetected[6] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[6] OR arrAlm_LL_Active[6] THEN
        arrAlm_Priority[6] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[6] OR arrAlm_L_Active[6] THEN
        IF bAlm_ChatterDetected[6] THEN
            arrAlm_Priority[6] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[6] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[6] := 0;
        arrAlm_OnTimer_ms[6] := 0.0;
    END_IF;
    IF arrAlm_Priority[6] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[6];
    END_IF;
ELSE
    arrAlm_Priority[6] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 07: Dyno Mean Road Speed [km/h] --- *)
IF NOT arrAlm_Shelved[7] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[7] >= arrAlm_HH_SP[7] THEN
        arrAlm_OnTimer_ms[7] := arrAlm_OnTimer_ms[7] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[7] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[7] THEN
                arrAlm_HH_Active[7] := TRUE;
                arrAlm_Acked[7] := FALSE;
                arrAlm_TransitionCnt[7] := arrAlm_TransitionCnt[7] + 1;
            END_IF;
            arrAlm_OffTimer_ms[7] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[7] AND (arrAlm_PV[7] <= (arrAlm_HH_SP[7] - arrAlm_Deadband[7])) THEN
        arrAlm_OffTimer_ms[7] := arrAlm_OffTimer_ms[7] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[7] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[7] := FALSE;
            arrAlm_OnTimer_ms[7] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[7] >= arrAlm_H_SP[7]) AND (NOT arrAlm_HH_Active[7]) THEN
        IF NOT arrAlm_H_Active[7] THEN
            arrAlm_OnTimer_ms[7] := arrAlm_OnTimer_ms[7] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[7] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[7] := TRUE;
                arrAlm_Acked[7] := FALSE;
                arrAlm_TransitionCnt[7] := arrAlm_TransitionCnt[7] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[7] AND (arrAlm_PV[7] <= (arrAlm_H_SP[7] - arrAlm_Deadband[7])) THEN
        arrAlm_H_Active[7] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[7] <= arrAlm_LL_SP[7] THEN
        arrAlm_OnTimer_ms[7] := arrAlm_OnTimer_ms[7] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[7] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[7] THEN
                arrAlm_LL_Active[7] := TRUE;
                arrAlm_Acked[7] := FALSE;
                arrAlm_TransitionCnt[7] := arrAlm_TransitionCnt[7] + 1;
            END_IF;
            arrAlm_OffTimer_ms[7] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[7] AND (arrAlm_PV[7] >= (arrAlm_LL_SP[7] + arrAlm_Deadband[7])) THEN
        arrAlm_OffTimer_ms[7] := arrAlm_OffTimer_ms[7] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[7] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[7] := FALSE;
            arrAlm_OnTimer_ms[7] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[7] <= arrAlm_L_SP[7]) AND (NOT arrAlm_LL_Active[7]) THEN
        IF NOT arrAlm_L_Active[7] THEN
            arrAlm_OnTimer_ms[7] := arrAlm_OnTimer_ms[7] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[7] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[7] := TRUE;
                arrAlm_Acked[7] := FALSE;
                arrAlm_TransitionCnt[7] := arrAlm_TransitionCnt[7] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[7] AND (arrAlm_PV[7] >= (arrAlm_L_SP[7] + arrAlm_Deadband[7])) THEN
        arrAlm_L_Active[7] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[7] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[7] >= 6 THEN
        bAlm_ChatterDetected[7] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[7] OR arrAlm_LL_Active[7] THEN
        arrAlm_Priority[7] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[7] OR arrAlm_L_Active[7] THEN
        IF bAlm_ChatterDetected[7] THEN
            arrAlm_Priority[7] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[7] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[7] := 0;
        arrAlm_OnTimer_ms[7] := 0.0;
    END_IF;
    IF arrAlm_Priority[7] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[7];
    END_IF;
ELSE
    arrAlm_Priority[7] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 08: Inter-Axle Dyno Speed Sync Error [km/h] --- *)
IF NOT arrAlm_Shelved[8] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[8] >= arrAlm_HH_SP[8] THEN
        arrAlm_OnTimer_ms[8] := arrAlm_OnTimer_ms[8] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[8] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[8] THEN
                arrAlm_HH_Active[8] := TRUE;
                arrAlm_Acked[8] := FALSE;
                arrAlm_TransitionCnt[8] := arrAlm_TransitionCnt[8] + 1;
            END_IF;
            arrAlm_OffTimer_ms[8] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[8] AND (arrAlm_PV[8] <= (arrAlm_HH_SP[8] - arrAlm_Deadband[8])) THEN
        arrAlm_OffTimer_ms[8] := arrAlm_OffTimer_ms[8] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[8] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[8] := FALSE;
            arrAlm_OnTimer_ms[8] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[8] >= arrAlm_H_SP[8]) AND (NOT arrAlm_HH_Active[8]) THEN
        IF NOT arrAlm_H_Active[8] THEN
            arrAlm_OnTimer_ms[8] := arrAlm_OnTimer_ms[8] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[8] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[8] := TRUE;
                arrAlm_Acked[8] := FALSE;
                arrAlm_TransitionCnt[8] := arrAlm_TransitionCnt[8] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[8] AND (arrAlm_PV[8] <= (arrAlm_H_SP[8] - arrAlm_Deadband[8])) THEN
        arrAlm_H_Active[8] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[8] <= arrAlm_LL_SP[8] THEN
        arrAlm_OnTimer_ms[8] := arrAlm_OnTimer_ms[8] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[8] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[8] THEN
                arrAlm_LL_Active[8] := TRUE;
                arrAlm_Acked[8] := FALSE;
                arrAlm_TransitionCnt[8] := arrAlm_TransitionCnt[8] + 1;
            END_IF;
            arrAlm_OffTimer_ms[8] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[8] AND (arrAlm_PV[8] >= (arrAlm_LL_SP[8] + arrAlm_Deadband[8])) THEN
        arrAlm_OffTimer_ms[8] := arrAlm_OffTimer_ms[8] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[8] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[8] := FALSE;
            arrAlm_OnTimer_ms[8] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[8] <= arrAlm_L_SP[8]) AND (NOT arrAlm_LL_Active[8]) THEN
        IF NOT arrAlm_L_Active[8] THEN
            arrAlm_OnTimer_ms[8] := arrAlm_OnTimer_ms[8] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[8] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[8] := TRUE;
                arrAlm_Acked[8] := FALSE;
                arrAlm_TransitionCnt[8] := arrAlm_TransitionCnt[8] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[8] AND (arrAlm_PV[8] >= (arrAlm_L_SP[8] + arrAlm_Deadband[8])) THEN
        arrAlm_L_Active[8] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[8] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[8] >= 6 THEN
        bAlm_ChatterDetected[8] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[8] OR arrAlm_LL_Active[8] THEN
        arrAlm_Priority[8] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[8] OR arrAlm_L_Active[8] THEN
        IF bAlm_ChatterDetected[8] THEN
            arrAlm_Priority[8] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[8] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[8] := 0;
        arrAlm_OnTimer_ms[8] := 0.0;
    END_IF;
    IF arrAlm_Priority[8] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[8];
    END_IF;
ELSE
    arrAlm_Priority[8] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 09: Pneumatic Clamp Header Pressure [bar] --- *)
IF NOT arrAlm_Shelved[9] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[9] >= arrAlm_HH_SP[9] THEN
        arrAlm_OnTimer_ms[9] := arrAlm_OnTimer_ms[9] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[9] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[9] THEN
                arrAlm_HH_Active[9] := TRUE;
                arrAlm_Acked[9] := FALSE;
                arrAlm_TransitionCnt[9] := arrAlm_TransitionCnt[9] + 1;
            END_IF;
            arrAlm_OffTimer_ms[9] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[9] AND (arrAlm_PV[9] <= (arrAlm_HH_SP[9] - arrAlm_Deadband[9])) THEN
        arrAlm_OffTimer_ms[9] := arrAlm_OffTimer_ms[9] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[9] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[9] := FALSE;
            arrAlm_OnTimer_ms[9] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[9] >= arrAlm_H_SP[9]) AND (NOT arrAlm_HH_Active[9]) THEN
        IF NOT arrAlm_H_Active[9] THEN
            arrAlm_OnTimer_ms[9] := arrAlm_OnTimer_ms[9] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[9] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[9] := TRUE;
                arrAlm_Acked[9] := FALSE;
                arrAlm_TransitionCnt[9] := arrAlm_TransitionCnt[9] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[9] AND (arrAlm_PV[9] <= (arrAlm_H_SP[9] - arrAlm_Deadband[9])) THEN
        arrAlm_H_Active[9] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[9] <= arrAlm_LL_SP[9] THEN
        arrAlm_OnTimer_ms[9] := arrAlm_OnTimer_ms[9] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[9] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[9] THEN
                arrAlm_LL_Active[9] := TRUE;
                arrAlm_Acked[9] := FALSE;
                arrAlm_TransitionCnt[9] := arrAlm_TransitionCnt[9] + 1;
            END_IF;
            arrAlm_OffTimer_ms[9] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[9] AND (arrAlm_PV[9] >= (arrAlm_LL_SP[9] + arrAlm_Deadband[9])) THEN
        arrAlm_OffTimer_ms[9] := arrAlm_OffTimer_ms[9] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[9] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[9] := FALSE;
            arrAlm_OnTimer_ms[9] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[9] <= arrAlm_L_SP[9]) AND (NOT arrAlm_LL_Active[9]) THEN
        IF NOT arrAlm_L_Active[9] THEN
            arrAlm_OnTimer_ms[9] := arrAlm_OnTimer_ms[9] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[9] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[9] := TRUE;
                arrAlm_Acked[9] := FALSE;
                arrAlm_TransitionCnt[9] := arrAlm_TransitionCnt[9] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[9] AND (arrAlm_PV[9] >= (arrAlm_L_SP[9] + arrAlm_Deadband[9])) THEN
        arrAlm_L_Active[9] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[9] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[9] >= 6 THEN
        bAlm_ChatterDetected[9] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[9] OR arrAlm_LL_Active[9] THEN
        arrAlm_Priority[9] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[9] OR arrAlm_L_Active[9] THEN
        IF bAlm_ChatterDetected[9] THEN
            arrAlm_Priority[9] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[9] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[9] := 0;
        arrAlm_OnTimer_ms[9] := 0.0;
    END_IF;
    IF arrAlm_Priority[9] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[9];
    END_IF;
ELSE
    arrAlm_Priority[9] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 10: Left Wheel Centering LVDT [mm] --- *)
IF NOT arrAlm_Shelved[10] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[10] >= arrAlm_HH_SP[10] THEN
        arrAlm_OnTimer_ms[10] := arrAlm_OnTimer_ms[10] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[10] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[10] THEN
                arrAlm_HH_Active[10] := TRUE;
                arrAlm_Acked[10] := FALSE;
                arrAlm_TransitionCnt[10] := arrAlm_TransitionCnt[10] + 1;
            END_IF;
            arrAlm_OffTimer_ms[10] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[10] AND (arrAlm_PV[10] <= (arrAlm_HH_SP[10] - arrAlm_Deadband[10])) THEN
        arrAlm_OffTimer_ms[10] := arrAlm_OffTimer_ms[10] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[10] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[10] := FALSE;
            arrAlm_OnTimer_ms[10] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[10] >= arrAlm_H_SP[10]) AND (NOT arrAlm_HH_Active[10]) THEN
        IF NOT arrAlm_H_Active[10] THEN
            arrAlm_OnTimer_ms[10] := arrAlm_OnTimer_ms[10] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[10] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[10] := TRUE;
                arrAlm_Acked[10] := FALSE;
                arrAlm_TransitionCnt[10] := arrAlm_TransitionCnt[10] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[10] AND (arrAlm_PV[10] <= (arrAlm_H_SP[10] - arrAlm_Deadband[10])) THEN
        arrAlm_H_Active[10] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[10] <= arrAlm_LL_SP[10] THEN
        arrAlm_OnTimer_ms[10] := arrAlm_OnTimer_ms[10] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[10] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[10] THEN
                arrAlm_LL_Active[10] := TRUE;
                arrAlm_Acked[10] := FALSE;
                arrAlm_TransitionCnt[10] := arrAlm_TransitionCnt[10] + 1;
            END_IF;
            arrAlm_OffTimer_ms[10] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[10] AND (arrAlm_PV[10] >= (arrAlm_LL_SP[10] + arrAlm_Deadband[10])) THEN
        arrAlm_OffTimer_ms[10] := arrAlm_OffTimer_ms[10] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[10] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[10] := FALSE;
            arrAlm_OnTimer_ms[10] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[10] <= arrAlm_L_SP[10]) AND (NOT arrAlm_LL_Active[10]) THEN
        IF NOT arrAlm_L_Active[10] THEN
            arrAlm_OnTimer_ms[10] := arrAlm_OnTimer_ms[10] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[10] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[10] := TRUE;
                arrAlm_Acked[10] := FALSE;
                arrAlm_TransitionCnt[10] := arrAlm_TransitionCnt[10] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[10] AND (arrAlm_PV[10] >= (arrAlm_L_SP[10] + arrAlm_Deadband[10])) THEN
        arrAlm_L_Active[10] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[10] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[10] >= 6 THEN
        bAlm_ChatterDetected[10] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[10] OR arrAlm_LL_Active[10] THEN
        arrAlm_Priority[10] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[10] OR arrAlm_L_Active[10] THEN
        IF bAlm_ChatterDetected[10] THEN
            arrAlm_Priority[10] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[10] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[10] := 0;
        arrAlm_OnTimer_ms[10] := 0.0;
    END_IF;
    IF arrAlm_Priority[10] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[10];
    END_IF;
ELSE
    arrAlm_Priority[10] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 11: Right Wheel Centering LVDT [mm] --- *)
IF NOT arrAlm_Shelved[11] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[11] >= arrAlm_HH_SP[11] THEN
        arrAlm_OnTimer_ms[11] := arrAlm_OnTimer_ms[11] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[11] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[11] THEN
                arrAlm_HH_Active[11] := TRUE;
                arrAlm_Acked[11] := FALSE;
                arrAlm_TransitionCnt[11] := arrAlm_TransitionCnt[11] + 1;
            END_IF;
            arrAlm_OffTimer_ms[11] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[11] AND (arrAlm_PV[11] <= (arrAlm_HH_SP[11] - arrAlm_Deadband[11])) THEN
        arrAlm_OffTimer_ms[11] := arrAlm_OffTimer_ms[11] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[11] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[11] := FALSE;
            arrAlm_OnTimer_ms[11] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[11] >= arrAlm_H_SP[11]) AND (NOT arrAlm_HH_Active[11]) THEN
        IF NOT arrAlm_H_Active[11] THEN
            arrAlm_OnTimer_ms[11] := arrAlm_OnTimer_ms[11] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[11] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[11] := TRUE;
                arrAlm_Acked[11] := FALSE;
                arrAlm_TransitionCnt[11] := arrAlm_TransitionCnt[11] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[11] AND (arrAlm_PV[11] <= (arrAlm_H_SP[11] - arrAlm_Deadband[11])) THEN
        arrAlm_H_Active[11] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[11] <= arrAlm_LL_SP[11] THEN
        arrAlm_OnTimer_ms[11] := arrAlm_OnTimer_ms[11] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[11] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[11] THEN
                arrAlm_LL_Active[11] := TRUE;
                arrAlm_Acked[11] := FALSE;
                arrAlm_TransitionCnt[11] := arrAlm_TransitionCnt[11] + 1;
            END_IF;
            arrAlm_OffTimer_ms[11] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[11] AND (arrAlm_PV[11] >= (arrAlm_LL_SP[11] + arrAlm_Deadband[11])) THEN
        arrAlm_OffTimer_ms[11] := arrAlm_OffTimer_ms[11] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[11] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[11] := FALSE;
            arrAlm_OnTimer_ms[11] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[11] <= arrAlm_L_SP[11]) AND (NOT arrAlm_LL_Active[11]) THEN
        IF NOT arrAlm_L_Active[11] THEN
            arrAlm_OnTimer_ms[11] := arrAlm_OnTimer_ms[11] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[11] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[11] := TRUE;
                arrAlm_Acked[11] := FALSE;
                arrAlm_TransitionCnt[11] := arrAlm_TransitionCnt[11] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[11] AND (arrAlm_PV[11] >= (arrAlm_L_SP[11] + arrAlm_Deadband[11])) THEN
        arrAlm_L_Active[11] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[11] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[11] >= 6 THEN
        bAlm_ChatterDetected[11] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[11] OR arrAlm_LL_Active[11] THEN
        arrAlm_Priority[11] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[11] OR arrAlm_L_Active[11] THEN
        IF bAlm_ChatterDetected[11] THEN
            arrAlm_Priority[11] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[11] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[11] := 0;
        arrAlm_OnTimer_ms[11] := 0.0;
    END_IF;
    IF arrAlm_Priority[11] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[11];
    END_IF;
ELSE
    arrAlm_Priority[11] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 12: Steering Robot Reaction Torque [Nm] --- *)
IF NOT arrAlm_Shelved[12] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[12] >= arrAlm_HH_SP[12] THEN
        arrAlm_OnTimer_ms[12] := arrAlm_OnTimer_ms[12] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[12] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[12] THEN
                arrAlm_HH_Active[12] := TRUE;
                arrAlm_Acked[12] := FALSE;
                arrAlm_TransitionCnt[12] := arrAlm_TransitionCnt[12] + 1;
            END_IF;
            arrAlm_OffTimer_ms[12] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[12] AND (arrAlm_PV[12] <= (arrAlm_HH_SP[12] - arrAlm_Deadband[12])) THEN
        arrAlm_OffTimer_ms[12] := arrAlm_OffTimer_ms[12] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[12] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[12] := FALSE;
            arrAlm_OnTimer_ms[12] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[12] >= arrAlm_H_SP[12]) AND (NOT arrAlm_HH_Active[12]) THEN
        IF NOT arrAlm_H_Active[12] THEN
            arrAlm_OnTimer_ms[12] := arrAlm_OnTimer_ms[12] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[12] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[12] := TRUE;
                arrAlm_Acked[12] := FALSE;
                arrAlm_TransitionCnt[12] := arrAlm_TransitionCnt[12] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[12] AND (arrAlm_PV[12] <= (arrAlm_H_SP[12] - arrAlm_Deadband[12])) THEN
        arrAlm_H_Active[12] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[12] <= arrAlm_LL_SP[12] THEN
        arrAlm_OnTimer_ms[12] := arrAlm_OnTimer_ms[12] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[12] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[12] THEN
                arrAlm_LL_Active[12] := TRUE;
                arrAlm_Acked[12] := FALSE;
                arrAlm_TransitionCnt[12] := arrAlm_TransitionCnt[12] + 1;
            END_IF;
            arrAlm_OffTimer_ms[12] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[12] AND (arrAlm_PV[12] >= (arrAlm_LL_SP[12] + arrAlm_Deadband[12])) THEN
        arrAlm_OffTimer_ms[12] := arrAlm_OffTimer_ms[12] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[12] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[12] := FALSE;
            arrAlm_OnTimer_ms[12] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[12] <= arrAlm_L_SP[12]) AND (NOT arrAlm_LL_Active[12]) THEN
        IF NOT arrAlm_L_Active[12] THEN
            arrAlm_OnTimer_ms[12] := arrAlm_OnTimer_ms[12] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[12] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[12] := TRUE;
                arrAlm_Acked[12] := FALSE;
                arrAlm_TransitionCnt[12] := arrAlm_TransitionCnt[12] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[12] AND (arrAlm_PV[12] >= (arrAlm_L_SP[12] + arrAlm_Deadband[12])) THEN
        arrAlm_L_Active[12] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[12] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[12] >= 6 THEN
        bAlm_ChatterDetected[12] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[12] OR arrAlm_LL_Active[12] THEN
        arrAlm_Priority[12] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[12] OR arrAlm_L_Active[12] THEN
        IF bAlm_ChatterDetected[12] THEN
            arrAlm_Priority[12] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[12] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[12] := 0;
        arrAlm_OnTimer_ms[12] := 0.0;
    END_IF;
    IF arrAlm_Priority[12] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[12];
    END_IF;
ELSE
    arrAlm_Priority[12] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 13: Dyno Servo IGBT Heatsink Temp [deg C] --- *)
IF NOT arrAlm_Shelved[13] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[13] >= arrAlm_HH_SP[13] THEN
        arrAlm_OnTimer_ms[13] := arrAlm_OnTimer_ms[13] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[13] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[13] THEN
                arrAlm_HH_Active[13] := TRUE;
                arrAlm_Acked[13] := FALSE;
                arrAlm_TransitionCnt[13] := arrAlm_TransitionCnt[13] + 1;
            END_IF;
            arrAlm_OffTimer_ms[13] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[13] AND (arrAlm_PV[13] <= (arrAlm_HH_SP[13] - arrAlm_Deadband[13])) THEN
        arrAlm_OffTimer_ms[13] := arrAlm_OffTimer_ms[13] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[13] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[13] := FALSE;
            arrAlm_OnTimer_ms[13] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[13] >= arrAlm_H_SP[13]) AND (NOT arrAlm_HH_Active[13]) THEN
        IF NOT arrAlm_H_Active[13] THEN
            arrAlm_OnTimer_ms[13] := arrAlm_OnTimer_ms[13] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[13] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[13] := TRUE;
                arrAlm_Acked[13] := FALSE;
                arrAlm_TransitionCnt[13] := arrAlm_TransitionCnt[13] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[13] AND (arrAlm_PV[13] <= (arrAlm_H_SP[13] - arrAlm_Deadband[13])) THEN
        arrAlm_H_Active[13] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[13] <= arrAlm_LL_SP[13] THEN
        arrAlm_OnTimer_ms[13] := arrAlm_OnTimer_ms[13] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[13] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[13] THEN
                arrAlm_LL_Active[13] := TRUE;
                arrAlm_Acked[13] := FALSE;
                arrAlm_TransitionCnt[13] := arrAlm_TransitionCnt[13] + 1;
            END_IF;
            arrAlm_OffTimer_ms[13] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[13] AND (arrAlm_PV[13] >= (arrAlm_LL_SP[13] + arrAlm_Deadband[13])) THEN
        arrAlm_OffTimer_ms[13] := arrAlm_OffTimer_ms[13] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[13] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[13] := FALSE;
            arrAlm_OnTimer_ms[13] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[13] <= arrAlm_L_SP[13]) AND (NOT arrAlm_LL_Active[13]) THEN
        IF NOT arrAlm_L_Active[13] THEN
            arrAlm_OnTimer_ms[13] := arrAlm_OnTimer_ms[13] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[13] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[13] := TRUE;
                arrAlm_Acked[13] := FALSE;
                arrAlm_TransitionCnt[13] := arrAlm_TransitionCnt[13] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[13] AND (arrAlm_PV[13] >= (arrAlm_L_SP[13] + arrAlm_Deadband[13])) THEN
        arrAlm_L_Active[13] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[13] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[13] >= 6 THEN
        bAlm_ChatterDetected[13] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[13] OR arrAlm_LL_Active[13] THEN
        arrAlm_Priority[13] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[13] OR arrAlm_L_Active[13] THEN
        IF bAlm_ChatterDetected[13] THEN
            arrAlm_Priority[13] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[13] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[13] := 0;
        arrAlm_OnTimer_ms[13] := 0.0;
    END_IF;
    IF arrAlm_Priority[13] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[13];
    END_IF;
ELSE
    arrAlm_Priority[13] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 14: Dyno Servo DC Bus Voltage [V] --- *)
IF NOT arrAlm_Shelved[14] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[14] >= arrAlm_HH_SP[14] THEN
        arrAlm_OnTimer_ms[14] := arrAlm_OnTimer_ms[14] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[14] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[14] THEN
                arrAlm_HH_Active[14] := TRUE;
                arrAlm_Acked[14] := FALSE;
                arrAlm_TransitionCnt[14] := arrAlm_TransitionCnt[14] + 1;
            END_IF;
            arrAlm_OffTimer_ms[14] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[14] AND (arrAlm_PV[14] <= (arrAlm_HH_SP[14] - arrAlm_Deadband[14])) THEN
        arrAlm_OffTimer_ms[14] := arrAlm_OffTimer_ms[14] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[14] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[14] := FALSE;
            arrAlm_OnTimer_ms[14] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[14] >= arrAlm_H_SP[14]) AND (NOT arrAlm_HH_Active[14]) THEN
        IF NOT arrAlm_H_Active[14] THEN
            arrAlm_OnTimer_ms[14] := arrAlm_OnTimer_ms[14] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[14] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[14] := TRUE;
                arrAlm_Acked[14] := FALSE;
                arrAlm_TransitionCnt[14] := arrAlm_TransitionCnt[14] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[14] AND (arrAlm_PV[14] <= (arrAlm_H_SP[14] - arrAlm_Deadband[14])) THEN
        arrAlm_H_Active[14] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[14] <= arrAlm_LL_SP[14] THEN
        arrAlm_OnTimer_ms[14] := arrAlm_OnTimer_ms[14] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[14] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[14] THEN
                arrAlm_LL_Active[14] := TRUE;
                arrAlm_Acked[14] := FALSE;
                arrAlm_TransitionCnt[14] := arrAlm_TransitionCnt[14] + 1;
            END_IF;
            arrAlm_OffTimer_ms[14] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[14] AND (arrAlm_PV[14] >= (arrAlm_LL_SP[14] + arrAlm_Deadband[14])) THEN
        arrAlm_OffTimer_ms[14] := arrAlm_OffTimer_ms[14] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[14] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[14] := FALSE;
            arrAlm_OnTimer_ms[14] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[14] <= arrAlm_L_SP[14]) AND (NOT arrAlm_LL_Active[14]) THEN
        IF NOT arrAlm_L_Active[14] THEN
            arrAlm_OnTimer_ms[14] := arrAlm_OnTimer_ms[14] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[14] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[14] := TRUE;
                arrAlm_Acked[14] := FALSE;
                arrAlm_TransitionCnt[14] := arrAlm_TransitionCnt[14] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[14] AND (arrAlm_PV[14] >= (arrAlm_L_SP[14] + arrAlm_Deadband[14])) THEN
        arrAlm_L_Active[14] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[14] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[14] >= 6 THEN
        bAlm_ChatterDetected[14] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[14] OR arrAlm_LL_Active[14] THEN
        arrAlm_Priority[14] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[14] OR arrAlm_L_Active[14] THEN
        IF bAlm_ChatterDetected[14] THEN
            arrAlm_Priority[14] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[14] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[14] := 0;
        arrAlm_OnTimer_ms[14] := 0.0;
    END_IF;
    IF arrAlm_Priority[14] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[14];
    END_IF;
ELSE
    arrAlm_Priority[14] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 15: Hydraulic Capture Lift Pressure [bar] --- *)
IF NOT arrAlm_Shelved[15] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[15] >= arrAlm_HH_SP[15] THEN
        arrAlm_OnTimer_ms[15] := arrAlm_OnTimer_ms[15] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[15] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[15] THEN
                arrAlm_HH_Active[15] := TRUE;
                arrAlm_Acked[15] := FALSE;
                arrAlm_TransitionCnt[15] := arrAlm_TransitionCnt[15] + 1;
            END_IF;
            arrAlm_OffTimer_ms[15] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[15] AND (arrAlm_PV[15] <= (arrAlm_HH_SP[15] - arrAlm_Deadband[15])) THEN
        arrAlm_OffTimer_ms[15] := arrAlm_OffTimer_ms[15] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[15] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[15] := FALSE;
            arrAlm_OnTimer_ms[15] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[15] >= arrAlm_H_SP[15]) AND (NOT arrAlm_HH_Active[15]) THEN
        IF NOT arrAlm_H_Active[15] THEN
            arrAlm_OnTimer_ms[15] := arrAlm_OnTimer_ms[15] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[15] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[15] := TRUE;
                arrAlm_Acked[15] := FALSE;
                arrAlm_TransitionCnt[15] := arrAlm_TransitionCnt[15] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[15] AND (arrAlm_PV[15] <= (arrAlm_H_SP[15] - arrAlm_Deadband[15])) THEN
        arrAlm_H_Active[15] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[15] <= arrAlm_LL_SP[15] THEN
        arrAlm_OnTimer_ms[15] := arrAlm_OnTimer_ms[15] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[15] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[15] THEN
                arrAlm_LL_Active[15] := TRUE;
                arrAlm_Acked[15] := FALSE;
                arrAlm_TransitionCnt[15] := arrAlm_TransitionCnt[15] + 1;
            END_IF;
            arrAlm_OffTimer_ms[15] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[15] AND (arrAlm_PV[15] >= (arrAlm_LL_SP[15] + arrAlm_Deadband[15])) THEN
        arrAlm_OffTimer_ms[15] := arrAlm_OffTimer_ms[15] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[15] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[15] := FALSE;
            arrAlm_OnTimer_ms[15] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[15] <= arrAlm_L_SP[15]) AND (NOT arrAlm_LL_Active[15]) THEN
        IF NOT arrAlm_L_Active[15] THEN
            arrAlm_OnTimer_ms[15] := arrAlm_OnTimer_ms[15] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[15] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[15] := TRUE;
                arrAlm_Acked[15] := FALSE;
                arrAlm_TransitionCnt[15] := arrAlm_TransitionCnt[15] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[15] AND (arrAlm_PV[15] >= (arrAlm_L_SP[15] + arrAlm_Deadband[15])) THEN
        arrAlm_L_Active[15] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[15] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[15] >= 6 THEN
        bAlm_ChatterDetected[15] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[15] OR arrAlm_LL_Active[15] THEN
        arrAlm_Priority[15] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[15] OR arrAlm_L_Active[15] THEN
        IF bAlm_ChatterDetected[15] THEN
            arrAlm_Priority[15] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[15] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[15] := 0;
        arrAlm_OnTimer_ms[15] := 0.0;
    END_IF;
    IF arrAlm_Priority[15] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[15];
    END_IF;
ELSE
    arrAlm_Priority[15] := 0;
END_IF;

(* --- ISA-18.2 ALARM TAG 16: Wheelbase Servo Following Error [mm] --- *)
IF NOT arrAlm_Shelved[16] THEN
    (* High-High (HH) Priority-4 Evaluation with Hysteresis Deadband *)
    IF arrAlm_PV[16] >= arrAlm_HH_SP[16] THEN
        arrAlm_OnTimer_ms[16] := arrAlm_OnTimer_ms[16] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[16] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_HH_Active[16] THEN
                arrAlm_HH_Active[16] := TRUE;
                arrAlm_Acked[16] := FALSE;
                arrAlm_TransitionCnt[16] := arrAlm_TransitionCnt[16] + 1;
            END_IF;
            arrAlm_OffTimer_ms[16] := 0.0;
        END_IF;
    ELSIF arrAlm_HH_Active[16] AND (arrAlm_PV[16] <= (arrAlm_HH_SP[16] - arrAlm_Deadband[16])) THEN
        arrAlm_OffTimer_ms[16] := arrAlm_OffTimer_ms[16] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[16] >= rAlm_DebounceOff_ms THEN
            arrAlm_HH_Active[16] := FALSE;
            arrAlm_OnTimer_ms[16] := 0.0;
        END_IF;
    END_IF;

    (* High (H) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[16] >= arrAlm_H_SP[16]) AND (NOT arrAlm_HH_Active[16]) THEN
        IF NOT arrAlm_H_Active[16] THEN
            arrAlm_OnTimer_ms[16] := arrAlm_OnTimer_ms[16] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[16] >= rAlm_DebounceOn_ms THEN
                arrAlm_H_Active[16] := TRUE;
                arrAlm_Acked[16] := FALSE;
                arrAlm_TransitionCnt[16] := arrAlm_TransitionCnt[16] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_H_Active[16] AND (arrAlm_PV[16] <= (arrAlm_H_SP[16] - arrAlm_Deadband[16])) THEN
        arrAlm_H_Active[16] := FALSE;
    END_IF;

    (* Low-Low (LL) Priority-4 Evaluation with Deadband *)
    IF arrAlm_PV[16] <= arrAlm_LL_SP[16] THEN
        arrAlm_OnTimer_ms[16] := arrAlm_OnTimer_ms[16] + rScanCycleTime_ms;
        IF arrAlm_OnTimer_ms[16] >= rAlm_DebounceOn_ms THEN
            IF NOT arrAlm_LL_Active[16] THEN
                arrAlm_LL_Active[16] := TRUE;
                arrAlm_Acked[16] := FALSE;
                arrAlm_TransitionCnt[16] := arrAlm_TransitionCnt[16] + 1;
            END_IF;
            arrAlm_OffTimer_ms[16] := 0.0;
        END_IF;
    ELSIF arrAlm_LL_Active[16] AND (arrAlm_PV[16] >= (arrAlm_LL_SP[16] + arrAlm_Deadband[16])) THEN
        arrAlm_OffTimer_ms[16] := arrAlm_OffTimer_ms[16] + rScanCycleTime_ms;
        IF arrAlm_OffTimer_ms[16] >= rAlm_DebounceOff_ms THEN
            arrAlm_LL_Active[16] := FALSE;
            arrAlm_OnTimer_ms[16] := 0.0;
        END_IF;
    END_IF;

    (* Low (L) Priority-2 Evaluation with Deadband *)
    IF (arrAlm_PV[16] <= arrAlm_L_SP[16]) AND (NOT arrAlm_LL_Active[16]) THEN
        IF NOT arrAlm_L_Active[16] THEN
            arrAlm_OnTimer_ms[16] := arrAlm_OnTimer_ms[16] + rScanCycleTime_ms;
            IF arrAlm_OnTimer_ms[16] >= rAlm_DebounceOn_ms THEN
                arrAlm_L_Active[16] := TRUE;
                arrAlm_Acked[16] := FALSE;
                arrAlm_TransitionCnt[16] := arrAlm_TransitionCnt[16] + 1;
            END_IF;
        END_IF;
    ELSIF arrAlm_L_Active[16] AND (arrAlm_PV[16] >= (arrAlm_L_SP[16] + arrAlm_Deadband[16])) THEN
        arrAlm_L_Active[16] := FALSE;
    END_IF;

    (* Global Ack, Priority Escalation & Chatter Suppression *)
    IF bAlarmAckGlobal THEN
        arrAlm_Acked[16] := TRUE;
    END_IF;
    IF arrAlm_TransitionCnt[16] >= 6 THEN
        bAlm_ChatterDetected[16] := TRUE;
    END_IF;
    IF arrAlm_HH_Active[16] OR arrAlm_LL_Active[16] THEN
        arrAlm_Priority[16] := 4; (* Critical Safety/Process Priority 4 *)
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSIF arrAlm_H_Active[16] OR arrAlm_L_Active[16] THEN
        IF bAlm_ChatterDetected[16] THEN
            arrAlm_Priority[16] := 3; (* Escalated Chattering Priority 3 *)
        ELSE
            arrAlm_Priority[16] := 2; (* High/Low Warning Priority 2 *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        arrAlm_Priority[16] := 0;
        arrAlm_OnTimer_ms[16] := 0.0;
    END_IF;
    IF arrAlm_Priority[16] > iOut_HighestAlarmPriority THEN
        iOut_HighestAlarmPriority := arrAlm_Priority[16];
    END_IF;
ELSE
    arrAlm_Priority[16] := 0;
END_IF;

(* ============================================================================ *)
(* PHASE 7: ROLLING 50-VEHICLE SPC Cpk ENGINE & 32-BIT BIT-PACKED TELEMETRY    *)
(* ============================================================================ *)

(* --- Step 7.1: Rising-Edge Vehicle Completion Logging to 50-Vehicle Ring --- *)
IF (iPackML_State = 4) AND (NOT bSPC_PrevRecordEdge) THEN
    bSPC_PrevRecordEdge := TRUE;
    iTotalVehiclesTested := iTotalVehiclesTested + 1;
    IF bOut_GeometryPass AND bOut_DynoDynamicPass THEN
        iTotalVehiclesPassed := iTotalVehiclesPassed + 1;
    END_IF;
    arrSPC_FrontToe[iSPC_WriteIdx]    := rOut_FrontTotalToe_deg;
    arrSPC_ThrustAngle[iSPC_WriteIdx] := rOut_ThrustAngle_deg;
    arrSPC_DynoSyncErr[iSPC_WriteIdx] := rOut_DynoSyncError_kmh;
    arrSPC_RearToe[iSPC_WriteIdx]     := rOut_RearTotalToe_deg;
    arrSPC_CrossCamber[iSPC_WriteIdx] := rOut_FrontCrossCamber_deg;
    arrSPC_SteerTrq[iSPC_WriteIdx]    := arrTMR_VotedVal[6];
    IF iSPC_WriteIdx >= 50 THEN
        iSPC_WriteIdx := 1;
    ELSE
        iSPC_WriteIdx := iSPC_WriteIdx + 1;
    END_IF;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
ELSIF iPackML_State <> 4 THEN
    bSPC_PrevRecordEdge := FALSE;
END_IF;

(* --- Step 7.2: Explicit Unrolled 50-Sample Rolling Cpk Calculation --- *)
IF iSPC_SampleCount >= 5 THEN
    (* 7.2.1: Front Total Toe Rolling Mean & Sigma (USL=+0.25 deg, LSL=-0.25 deg) *)
    rSPC_Mean_FT := (arrSPC_FrontToe[1] + arrSPC_FrontToe[2] + arrSPC_FrontToe[3] + arrSPC_FrontToe[4] + arrSPC_FrontToe[5] + arrSPC_FrontToe[6] + arrSPC_FrontToe[7] + arrSPC_FrontToe[8] + arrSPC_FrontToe[9] + arrSPC_FrontToe[10] + arrSPC_FrontToe[11] + arrSPC_FrontToe[12] + arrSPC_FrontToe[13] + arrSPC_FrontToe[14] + arrSPC_FrontToe[15] + arrSPC_FrontToe[16] + arrSPC_FrontToe[17] + arrSPC_FrontToe[18] + arrSPC_FrontToe[19] + arrSPC_FrontToe[20] + arrSPC_FrontToe[21] + arrSPC_FrontToe[22] + arrSPC_FrontToe[23] + arrSPC_FrontToe[24] + arrSPC_FrontToe[25] + arrSPC_FrontToe[26] + arrSPC_FrontToe[27] + arrSPC_FrontToe[28] + arrSPC_FrontToe[29] + arrSPC_FrontToe[30] + arrSPC_FrontToe[31] + arrSPC_FrontToe[32] + arrSPC_FrontToe[33] + arrSPC_FrontToe[34] + arrSPC_FrontToe[35] + arrSPC_FrontToe[36] + arrSPC_FrontToe[37] + arrSPC_FrontToe[38] + arrSPC_FrontToe[39] + arrSPC_FrontToe[40] + arrSPC_FrontToe[41] + arrSPC_FrontToe[42] + arrSPC_FrontToe[43] + arrSPC_FrontToe[44] + arrSPC_FrontToe[45] + arrSPC_FrontToe[46] + arrSPC_FrontToe[47] + arrSPC_FrontToe[48] + arrSPC_FrontToe[49] + arrSPC_FrontToe[50]) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount));
    rSPC_Std_FT := SQRT(MAX(1.0E-9, (((arrSPC_FrontToe[1] - rSPC_Mean_FT) * (arrSPC_FrontToe[1] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[2] - rSPC_Mean_FT) * (arrSPC_FrontToe[2] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[3] - rSPC_Mean_FT) * (arrSPC_FrontToe[3] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[4] - rSPC_Mean_FT) * (arrSPC_FrontToe[4] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[5] - rSPC_Mean_FT) * (arrSPC_FrontToe[5] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[6] - rSPC_Mean_FT) * (arrSPC_FrontToe[6] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[7] - rSPC_Mean_FT) * (arrSPC_FrontToe[7] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[8] - rSPC_Mean_FT) * (arrSPC_FrontToe[8] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[9] - rSPC_Mean_FT) * (arrSPC_FrontToe[9] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[10] - rSPC_Mean_FT) * (arrSPC_FrontToe[10] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[11] - rSPC_Mean_FT) * (arrSPC_FrontToe[11] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[12] - rSPC_Mean_FT) * (arrSPC_FrontToe[12] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[13] - rSPC_Mean_FT) * (arrSPC_FrontToe[13] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[14] - rSPC_Mean_FT) * (arrSPC_FrontToe[14] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[15] - rSPC_Mean_FT) * (arrSPC_FrontToe[15] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[16] - rSPC_Mean_FT) * (arrSPC_FrontToe[16] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[17] - rSPC_Mean_FT) * (arrSPC_FrontToe[17] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[18] - rSPC_Mean_FT) * (arrSPC_FrontToe[18] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[19] - rSPC_Mean_FT) * (arrSPC_FrontToe[19] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[20] - rSPC_Mean_FT) * (arrSPC_FrontToe[20] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[21] - rSPC_Mean_FT) * (arrSPC_FrontToe[21] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[22] - rSPC_Mean_FT) * (arrSPC_FrontToe[22] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[23] - rSPC_Mean_FT) * (arrSPC_FrontToe[23] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[24] - rSPC_Mean_FT) * (arrSPC_FrontToe[24] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[25] - rSPC_Mean_FT) * (arrSPC_FrontToe[25] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[26] - rSPC_Mean_FT) * (arrSPC_FrontToe[26] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[27] - rSPC_Mean_FT) * (arrSPC_FrontToe[27] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[28] - rSPC_Mean_FT) * (arrSPC_FrontToe[28] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[29] - rSPC_Mean_FT) * (arrSPC_FrontToe[29] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[30] - rSPC_Mean_FT) * (arrSPC_FrontToe[30] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[31] - rSPC_Mean_FT) * (arrSPC_FrontToe[31] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[32] - rSPC_Mean_FT) * (arrSPC_FrontToe[32] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[33] - rSPC_Mean_FT) * (arrSPC_FrontToe[33] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[34] - rSPC_Mean_FT) * (arrSPC_FrontToe[34] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[35] - rSPC_Mean_FT) * (arrSPC_FrontToe[35] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[36] - rSPC_Mean_FT) * (arrSPC_FrontToe[36] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[37] - rSPC_Mean_FT) * (arrSPC_FrontToe[37] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[38] - rSPC_Mean_FT) * (arrSPC_FrontToe[38] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[39] - rSPC_Mean_FT) * (arrSPC_FrontToe[39] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[40] - rSPC_Mean_FT) * (arrSPC_FrontToe[40] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[41] - rSPC_Mean_FT) * (arrSPC_FrontToe[41] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[42] - rSPC_Mean_FT) * (arrSPC_FrontToe[42] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[43] - rSPC_Mean_FT) * (arrSPC_FrontToe[43] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[44] - rSPC_Mean_FT) * (arrSPC_FrontToe[44] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[45] - rSPC_Mean_FT) * (arrSPC_FrontToe[45] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[46] - rSPC_Mean_FT) * (arrSPC_FrontToe[46] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[47] - rSPC_Mean_FT) * (arrSPC_FrontToe[47] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[48] - rSPC_Mean_FT) * (arrSPC_FrontToe[48] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[49] - rSPC_Mean_FT) * (arrSPC_FrontToe[49] - rSPC_Mean_FT)) + ((arrSPC_FrontToe[50] - rSPC_Mean_FT) * (arrSPC_FrontToe[50] - rSPC_Mean_FT))) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount - 1))));
    rOut_SPC_Cpk_FrontToe := MIN((0.25 - rSPC_Mean_FT) / (3.0 * rSPC_Std_FT), (rSPC_Mean_FT - (-0.25)) / (3.0 * rSPC_Std_FT)); (* Front Toe Cpk [idx] *)

    (* 7.2.2: Thrust Angle Rolling Mean & Sigma (USL=+0.15 deg, LSL=-0.15 deg) *)
    rSPC_Mean_TA := (arrSPC_ThrustAngle[1] + arrSPC_ThrustAngle[2] + arrSPC_ThrustAngle[3] + arrSPC_ThrustAngle[4] + arrSPC_ThrustAngle[5] + arrSPC_ThrustAngle[6] + arrSPC_ThrustAngle[7] + arrSPC_ThrustAngle[8] + arrSPC_ThrustAngle[9] + arrSPC_ThrustAngle[10] + arrSPC_ThrustAngle[11] + arrSPC_ThrustAngle[12] + arrSPC_ThrustAngle[13] + arrSPC_ThrustAngle[14] + arrSPC_ThrustAngle[15] + arrSPC_ThrustAngle[16] + arrSPC_ThrustAngle[17] + arrSPC_ThrustAngle[18] + arrSPC_ThrustAngle[19] + arrSPC_ThrustAngle[20] + arrSPC_ThrustAngle[21] + arrSPC_ThrustAngle[22] + arrSPC_ThrustAngle[23] + arrSPC_ThrustAngle[24] + arrSPC_ThrustAngle[25] + arrSPC_ThrustAngle[26] + arrSPC_ThrustAngle[27] + arrSPC_ThrustAngle[28] + arrSPC_ThrustAngle[29] + arrSPC_ThrustAngle[30] + arrSPC_ThrustAngle[31] + arrSPC_ThrustAngle[32] + arrSPC_ThrustAngle[33] + arrSPC_ThrustAngle[34] + arrSPC_ThrustAngle[35] + arrSPC_ThrustAngle[36] + arrSPC_ThrustAngle[37] + arrSPC_ThrustAngle[38] + arrSPC_ThrustAngle[39] + arrSPC_ThrustAngle[40] + arrSPC_ThrustAngle[41] + arrSPC_ThrustAngle[42] + arrSPC_ThrustAngle[43] + arrSPC_ThrustAngle[44] + arrSPC_ThrustAngle[45] + arrSPC_ThrustAngle[46] + arrSPC_ThrustAngle[47] + arrSPC_ThrustAngle[48] + arrSPC_ThrustAngle[49] + arrSPC_ThrustAngle[50]) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount));
    rSPC_Std_TA := SQRT(MAX(1.0E-9, (((arrSPC_ThrustAngle[1] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[1] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[2] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[2] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[3] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[3] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[4] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[4] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[5] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[5] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[6] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[6] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[7] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[7] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[8] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[8] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[9] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[9] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[10] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[10] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[11] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[11] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[12] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[12] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[13] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[13] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[14] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[14] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[15] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[15] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[16] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[16] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[17] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[17] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[18] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[18] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[19] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[19] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[20] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[20] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[21] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[21] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[22] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[22] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[23] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[23] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[24] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[24] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[25] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[25] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[26] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[26] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[27] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[27] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[28] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[28] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[29] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[29] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[30] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[30] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[31] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[31] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[32] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[32] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[33] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[33] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[34] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[34] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[35] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[35] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[36] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[36] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[37] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[37] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[38] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[38] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[39] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[39] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[40] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[40] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[41] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[41] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[42] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[42] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[43] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[43] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[44] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[44] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[45] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[45] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[46] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[46] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[47] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[47] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[48] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[48] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[49] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[49] - rSPC_Mean_TA)) + ((arrSPC_ThrustAngle[50] - rSPC_Mean_TA) * (arrSPC_ThrustAngle[50] - rSPC_Mean_TA))) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount - 1))));
    rOut_SPC_Cpk_ThrustAngle := MIN((0.15 - rSPC_Mean_TA) / (3.0 * rSPC_Std_TA), (rSPC_Mean_TA - (-0.15)) / (3.0 * rSPC_Std_TA)); (* Thrust Angle Cpk [idx] *)

    (* 7.2.3: Dyno 120 km/h Sync Error Rolling Mean & Sigma (USL=+1.20 km/h, LSL=0.0 km/h) *)
    rSPC_Mean_DS := (arrSPC_DynoSyncErr[1] + arrSPC_DynoSyncErr[2] + arrSPC_DynoSyncErr[3] + arrSPC_DynoSyncErr[4] + arrSPC_DynoSyncErr[5] + arrSPC_DynoSyncErr[6] + arrSPC_DynoSyncErr[7] + arrSPC_DynoSyncErr[8] + arrSPC_DynoSyncErr[9] + arrSPC_DynoSyncErr[10] + arrSPC_DynoSyncErr[11] + arrSPC_DynoSyncErr[12] + arrSPC_DynoSyncErr[13] + arrSPC_DynoSyncErr[14] + arrSPC_DynoSyncErr[15] + arrSPC_DynoSyncErr[16] + arrSPC_DynoSyncErr[17] + arrSPC_DynoSyncErr[18] + arrSPC_DynoSyncErr[19] + arrSPC_DynoSyncErr[20] + arrSPC_DynoSyncErr[21] + arrSPC_DynoSyncErr[22] + arrSPC_DynoSyncErr[23] + arrSPC_DynoSyncErr[24] + arrSPC_DynoSyncErr[25] + arrSPC_DynoSyncErr[26] + arrSPC_DynoSyncErr[27] + arrSPC_DynoSyncErr[28] + arrSPC_DynoSyncErr[29] + arrSPC_DynoSyncErr[30] + arrSPC_DynoSyncErr[31] + arrSPC_DynoSyncErr[32] + arrSPC_DynoSyncErr[33] + arrSPC_DynoSyncErr[34] + arrSPC_DynoSyncErr[35] + arrSPC_DynoSyncErr[36] + arrSPC_DynoSyncErr[37] + arrSPC_DynoSyncErr[38] + arrSPC_DynoSyncErr[39] + arrSPC_DynoSyncErr[40] + arrSPC_DynoSyncErr[41] + arrSPC_DynoSyncErr[42] + arrSPC_DynoSyncErr[43] + arrSPC_DynoSyncErr[44] + arrSPC_DynoSyncErr[45] + arrSPC_DynoSyncErr[46] + arrSPC_DynoSyncErr[47] + arrSPC_DynoSyncErr[48] + arrSPC_DynoSyncErr[49] + arrSPC_DynoSyncErr[50]) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount));
    rSPC_Std_DS := SQRT(MAX(1.0E-9, (((arrSPC_DynoSyncErr[1] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[1] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[2] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[2] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[3] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[3] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[4] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[4] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[5] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[5] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[6] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[6] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[7] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[7] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[8] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[8] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[9] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[9] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[10] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[10] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[11] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[11] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[12] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[12] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[13] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[13] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[14] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[14] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[15] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[15] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[16] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[16] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[17] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[17] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[18] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[18] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[19] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[19] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[20] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[20] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[21] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[21] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[22] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[22] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[23] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[23] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[24] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[24] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[25] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[25] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[26] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[26] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[27] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[27] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[28] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[28] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[29] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[29] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[30] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[30] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[31] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[31] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[32] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[32] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[33] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[33] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[34] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[34] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[35] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[35] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[36] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[36] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[37] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[37] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[38] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[38] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[39] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[39] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[40] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[40] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[41] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[41] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[42] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[42] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[43] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[43] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[44] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[44] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[45] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[45] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[46] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[46] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[47] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[47] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[48] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[48] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[49] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[49] - rSPC_Mean_DS)) + ((arrSPC_DynoSyncErr[50] - rSPC_Mean_DS) * (arrSPC_DynoSyncErr[50] - rSPC_Mean_DS))) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount - 1))));
    rOut_SPC_Cpk_DynoSync := (1.20 - rSPC_Mean_DS) / (3.0 * rSPC_Std_DS); (* Dyno Sync Cpk [idx] *)

    (* 7.2.4: Rear Toe, Cross Camber & Steering Torque Auxiliary Cpk KPIs *)
    rSPC_Cpk_RearToe := (0.22 - ABS((arrSPC_RearToe[1] + arrSPC_RearToe[2] + arrSPC_RearToe[3] + arrSPC_RearToe[4] + arrSPC_RearToe[5] + arrSPC_RearToe[6] + arrSPC_RearToe[7] + arrSPC_RearToe[8] + arrSPC_RearToe[9] + arrSPC_RearToe[10] + arrSPC_RearToe[11] + arrSPC_RearToe[12] + arrSPC_RearToe[13] + arrSPC_RearToe[14] + arrSPC_RearToe[15] + arrSPC_RearToe[16] + arrSPC_RearToe[17] + arrSPC_RearToe[18] + arrSPC_RearToe[19] + arrSPC_RearToe[20] + arrSPC_RearToe[21] + arrSPC_RearToe[22] + arrSPC_RearToe[23] + arrSPC_RearToe[24] + arrSPC_RearToe[25] + arrSPC_RearToe[26] + arrSPC_RearToe[27] + arrSPC_RearToe[28] + arrSPC_RearToe[29] + arrSPC_RearToe[30] + arrSPC_RearToe[31] + arrSPC_RearToe[32] + arrSPC_RearToe[33] + arrSPC_RearToe[34] + arrSPC_RearToe[35] + arrSPC_RearToe[36] + arrSPC_RearToe[37] + arrSPC_RearToe[38] + arrSPC_RearToe[39] + arrSPC_RearToe[40] + arrSPC_RearToe[41] + arrSPC_RearToe[42] + arrSPC_RearToe[43] + arrSPC_RearToe[44] + arrSPC_RearToe[45] + arrSPC_RearToe[46] + arrSPC_RearToe[47] + arrSPC_RearToe[48] + arrSPC_RearToe[49] + arrSPC_RearToe[50]) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount)))) / MAX(0.01, 3.0 * rSPC_Std_FT);
    rSPC_Cpk_CrossCamber := (0.50 - ABS((arrSPC_CrossCamber[1] + arrSPC_CrossCamber[2] + arrSPC_CrossCamber[3] + arrSPC_CrossCamber[4] + arrSPC_CrossCamber[5] + arrSPC_CrossCamber[6] + arrSPC_CrossCamber[7] + arrSPC_CrossCamber[8] + arrSPC_CrossCamber[9] + arrSPC_CrossCamber[10] + arrSPC_CrossCamber[11] + arrSPC_CrossCamber[12] + arrSPC_CrossCamber[13] + arrSPC_CrossCamber[14] + arrSPC_CrossCamber[15] + arrSPC_CrossCamber[16] + arrSPC_CrossCamber[17] + arrSPC_CrossCamber[18] + arrSPC_CrossCamber[19] + arrSPC_CrossCamber[20] + arrSPC_CrossCamber[21] + arrSPC_CrossCamber[22] + arrSPC_CrossCamber[23] + arrSPC_CrossCamber[24] + arrSPC_CrossCamber[25] + arrSPC_CrossCamber[26] + arrSPC_CrossCamber[27] + arrSPC_CrossCamber[28] + arrSPC_CrossCamber[29] + arrSPC_CrossCamber[30] + arrSPC_CrossCamber[31] + arrSPC_CrossCamber[32] + arrSPC_CrossCamber[33] + arrSPC_CrossCamber[34] + arrSPC_CrossCamber[35] + arrSPC_CrossCamber[36] + arrSPC_CrossCamber[37] + arrSPC_CrossCamber[38] + arrSPC_CrossCamber[39] + arrSPC_CrossCamber[40] + arrSPC_CrossCamber[41] + arrSPC_CrossCamber[42] + arrSPC_CrossCamber[43] + arrSPC_CrossCamber[44] + arrSPC_CrossCamber[45] + arrSPC_CrossCamber[46] + arrSPC_CrossCamber[47] + arrSPC_CrossCamber[48] + arrSPC_CrossCamber[49] + arrSPC_CrossCamber[50]) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount)))) / MAX(0.01, 3.0 * rSPC_Std_FT);
    rSPC_Cpk_SteerTrq := (18.0 - ABS((arrSPC_SteerTrq[1] + arrSPC_SteerTrq[2] + arrSPC_SteerTrq[3] + arrSPC_SteerTrq[4] + arrSPC_SteerTrq[5] + arrSPC_SteerTrq[6] + arrSPC_SteerTrq[7] + arrSPC_SteerTrq[8] + arrSPC_SteerTrq[9] + arrSPC_SteerTrq[10] + arrSPC_SteerTrq[11] + arrSPC_SteerTrq[12] + arrSPC_SteerTrq[13] + arrSPC_SteerTrq[14] + arrSPC_SteerTrq[15] + arrSPC_SteerTrq[16] + arrSPC_SteerTrq[17] + arrSPC_SteerTrq[18] + arrSPC_SteerTrq[19] + arrSPC_SteerTrq[20] + arrSPC_SteerTrq[21] + arrSPC_SteerTrq[22] + arrSPC_SteerTrq[23] + arrSPC_SteerTrq[24] + arrSPC_SteerTrq[25] + arrSPC_SteerTrq[26] + arrSPC_SteerTrq[27] + arrSPC_SteerTrq[28] + arrSPC_SteerTrq[29] + arrSPC_SteerTrq[30] + arrSPC_SteerTrq[31] + arrSPC_SteerTrq[32] + arrSPC_SteerTrq[33] + arrSPC_SteerTrq[34] + arrSPC_SteerTrq[35] + arrSPC_SteerTrq[36] + arrSPC_SteerTrq[37] + arrSPC_SteerTrq[38] + arrSPC_SteerTrq[39] + arrSPC_SteerTrq[40] + arrSPC_SteerTrq[41] + arrSPC_SteerTrq[42] + arrSPC_SteerTrq[43] + arrSPC_SteerTrq[44] + arrSPC_SteerTrq[45] + arrSPC_SteerTrq[46] + arrSPC_SteerTrq[47] + arrSPC_SteerTrq[48] + arrSPC_SteerTrq[49] + arrSPC_SteerTrq[50]) / INT_TO_LREAL(DINT_TO_INT(iSPC_SampleCount)))) / MAX(0.5, 3.0 * rSPC_Std_DS);
ELSE
    rOut_SPC_Cpk_FrontToe := 1.67;
    rOut_SPC_Cpk_ThrustAngle := 1.67;
    rOut_SPC_Cpk_DynoSync := 1.67;
END_IF;

(* --- Step 7.3: 32-Bit Bit-Packed Industrial Telemetry DWORD Registers --- *)
dwTelemetry_StatusWord0 := 16#00000000;
dwTelemetry_StatusWord0.0 := bEnableCell;
dwTelemetry_StatusWord0.1 := bCmd_DynoServoEnable;
dwTelemetry_StatusWord0.2 := bCmd_RollerBrakeRelease;
dwTelemetry_StatusWord0.3 := bCmd_PneumaticCenterExtend;
dwTelemetry_StatusWord0.4 := bCmd_PneumaticClampEngage;
dwTelemetry_StatusWord0.5 := bCmd_LaserShutterOpen;
dwTelemetry_StatusWord0.6 := bCmd_SteerRobot_Engage;
dwTelemetry_StatusWord0.7 := bCmd_SteerRobot_LockZero;
dwTelemetry_StatusWord0.8 := bLatch_VehicleCaptured;
dwTelemetry_StatusWord0.9 := bLatch_StaticLaserDone;
dwTelemetry_StatusWord0.10 := bLatch_SteerLockDone;
dwTelemetry_StatusWord0.11 := bLatch_DynamicTestDone;
dwTelemetry_StatusWord0.12 := bLatch_CoastDownDone;
dwTelemetry_StatusWord0.13 := bOut_GeometryPass;
dwTelemetry_StatusWord0.14 := bOut_DynoDynamicPass;
dwTelemetry_StatusWord0.15 := bWheelbaseServoInPos;
dwTelemetry_StatusWord0 := dwTelemetry_StatusWord0 OR SHL(DINT_TO_DWORD(iPackML_State AND 16#1F), 16);
dwTelemetry_StatusWord0 := dwTelemetry_StatusWord0 OR SHL(DINT_TO_DWORD((iPackML_SubStep / 10) AND 16#0F), 24);

dwTelemetry_StatusWord1 := 16#00000000;
dwTelemetry_StatusWord1.0   := arrTMR_Degraded[1];
dwTelemetry_StatusWord1.1 := arrTMR_TotalFault[1];
dwTelemetry_StatusWord1.2 := arrTMR_FaultChA[1];
dwTelemetry_StatusWord1.3 := arrTMR_FaultChB[1];
dwTelemetry_StatusWord1.4 := arrTMR_FaultChC[1];
dwTelemetry_StatusWord1.5   := arrTMR_Degraded[2];
dwTelemetry_StatusWord1.6 := arrTMR_TotalFault[2];
dwTelemetry_StatusWord1.7 := arrTMR_FaultChA[2];
dwTelemetry_StatusWord1.8 := arrTMR_FaultChB[2];
dwTelemetry_StatusWord1.9 := arrTMR_FaultChC[2];
dwTelemetry_StatusWord1.10   := arrTMR_Degraded[3];
dwTelemetry_StatusWord1.11 := arrTMR_TotalFault[3];
dwTelemetry_StatusWord1.12 := arrTMR_FaultChA[3];
dwTelemetry_StatusWord1.13 := arrTMR_FaultChB[3];
dwTelemetry_StatusWord1.14 := arrTMR_FaultChC[3];
dwTelemetry_StatusWord1.15   := arrTMR_Degraded[4];
dwTelemetry_StatusWord1.16 := arrTMR_TotalFault[4];
dwTelemetry_StatusWord1.17 := arrTMR_FaultChA[4];
dwTelemetry_StatusWord1.18 := arrTMR_FaultChB[4];
dwTelemetry_StatusWord1.19 := arrTMR_FaultChC[4];
dwTelemetry_StatusWord1.20   := arrTMR_Degraded[5];
dwTelemetry_StatusWord1.21 := arrTMR_TotalFault[5];
dwTelemetry_StatusWord1.22 := arrTMR_FaultChA[5];
dwTelemetry_StatusWord1.23 := arrTMR_FaultChB[5];
dwTelemetry_StatusWord1.24 := arrTMR_FaultChC[5];
dwTelemetry_StatusWord1.25   := arrTMR_Degraded[6];
dwTelemetry_StatusWord1.26 := arrTMR_TotalFault[6];
dwTelemetry_StatusWord1.27 := arrTMR_FaultChA[6];
dwTelemetry_StatusWord1.28 := arrTMR_FaultChB[6];
dwTelemetry_StatusWord1.29 := arrTMR_FaultChC[6];
dwTelemetry_StatusWord1.30 := bLaser_FL_SignalValid AND bLaser_FR_SignalValid;
dwTelemetry_StatusWord1.31 := bLaser_RL_SignalValid AND bLaser_RR_SignalValid;

dwTelemetry_AlarmWord0 := 16#00000000;
dwTelemetry_AlarmWord0.0 := arrAlm_H_Active[1] OR arrAlm_L_Active[1];
dwTelemetry_AlarmWord0.1 := arrAlm_HH_Active[1] OR arrAlm_LL_Active[1];
dwTelemetry_AlarmWord0.2 := arrAlm_H_Active[2] OR arrAlm_L_Active[2];
dwTelemetry_AlarmWord0.3 := arrAlm_HH_Active[2] OR arrAlm_LL_Active[2];
dwTelemetry_AlarmWord0.4 := arrAlm_H_Active[3] OR arrAlm_L_Active[3];
dwTelemetry_AlarmWord0.5 := arrAlm_HH_Active[3] OR arrAlm_LL_Active[3];
dwTelemetry_AlarmWord0.6 := arrAlm_H_Active[4] OR arrAlm_L_Active[4];
dwTelemetry_AlarmWord0.7 := arrAlm_HH_Active[4] OR arrAlm_LL_Active[4];
dwTelemetry_AlarmWord0.8 := arrAlm_H_Active[5] OR arrAlm_L_Active[5];
dwTelemetry_AlarmWord0.9 := arrAlm_HH_Active[5] OR arrAlm_LL_Active[5];
dwTelemetry_AlarmWord0.10 := arrAlm_H_Active[6] OR arrAlm_L_Active[6];
dwTelemetry_AlarmWord0.11 := arrAlm_HH_Active[6] OR arrAlm_LL_Active[6];
dwTelemetry_AlarmWord0.12 := arrAlm_H_Active[7] OR arrAlm_L_Active[7];
dwTelemetry_AlarmWord0.13 := arrAlm_HH_Active[7] OR arrAlm_LL_Active[7];
dwTelemetry_AlarmWord0.14 := arrAlm_H_Active[8] OR arrAlm_L_Active[8];
dwTelemetry_AlarmWord0.15 := arrAlm_HH_Active[8] OR arrAlm_LL_Active[8];
dwTelemetry_AlarmWord0.16 := arrAlm_H_Active[9] OR arrAlm_L_Active[9];
dwTelemetry_AlarmWord0.17 := arrAlm_HH_Active[9] OR arrAlm_LL_Active[9];
dwTelemetry_AlarmWord0.18 := arrAlm_H_Active[10] OR arrAlm_L_Active[10];
dwTelemetry_AlarmWord0.19 := arrAlm_HH_Active[10] OR arrAlm_LL_Active[10];
dwTelemetry_AlarmWord0.20 := arrAlm_H_Active[11] OR arrAlm_L_Active[11];
dwTelemetry_AlarmWord0.21 := arrAlm_HH_Active[11] OR arrAlm_LL_Active[11];
dwTelemetry_AlarmWord0.22 := arrAlm_H_Active[12] OR arrAlm_L_Active[12];
dwTelemetry_AlarmWord0.23 := arrAlm_HH_Active[12] OR arrAlm_LL_Active[12];
dwTelemetry_AlarmWord0.24 := arrAlm_H_Active[13] OR arrAlm_L_Active[13];
dwTelemetry_AlarmWord0.25 := arrAlm_HH_Active[13] OR arrAlm_LL_Active[13];
dwTelemetry_AlarmWord0.26 := arrAlm_H_Active[14] OR arrAlm_L_Active[14];
dwTelemetry_AlarmWord0.27 := arrAlm_HH_Active[14] OR arrAlm_LL_Active[14];
dwTelemetry_AlarmWord0.28 := arrAlm_H_Active[15] OR arrAlm_L_Active[15];
dwTelemetry_AlarmWord0.29 := arrAlm_HH_Active[15] OR arrAlm_LL_Active[15];
dwTelemetry_AlarmWord0.30 := arrAlm_H_Active[16] OR arrAlm_L_Active[16];
dwTelemetry_AlarmWord0.31 := arrAlm_HH_Active[16] OR arrAlm_LL_Active[16];

dwTelemetry_SafetyWord0 := 16#00000000;
dwTelemetry_SafetyWord0.0 := bOut_SafetyHealthy_PLe;
dwTelemetry_SafetyWord0.1 := bSafetyLatchedTrip;
dwTelemetry_SafetyWord0.2 := bOut_SafeTorqueOff_STO;
dwTelemetry_SafetyWord0.3 := bOut_SafeStop1_SS1;
dwTelemetry_SafetyWord0.4 := bSafe_Fault_EStop;
dwTelemetry_SafetyWord0.5 := bSafe_Fault_Curtain;
dwTelemetry_SafetyWord0.6 := bSafe_Fault_PitGate;
dwTelemetry_SafetyWord0.7 := bSafe_Fault_Overspeed;
dwTelemetry_SafetyWord0.8 := bSafe_Fault_EDM;
dwTelemetry_SafetyWord0.9 := bSafe_Fault_ClampLoss;
dwTelemetry_SafetyWord0.10 := bSafe_EStop_ChA AND bSafe_EStop_ChB;
dwTelemetry_SafetyWord0.11 := bSafe_LightCurtain_ChA AND bSafe_LightCurtain_ChB;
dwTelemetry_SafetyWord0.12 := bSafe_PitGate_ChA AND bSafe_PitGate_ChB;
dwTelemetry_SafetyWord0.13 := bSafe_WheelCapture_ChA AND bSafe_WheelCapture_ChB;
dwTelemetry_SafetyWord0.14 := bSafe_STO_EDM_Feedback;
dwTelemetry_SafetyWord0.15 := bWheelChockFrontLocked AND bWheelChockRearLocked;

END_FUNCTION_BLOCK