# scratch/biw_framing/gen_p1_vars.py
"""
Generates Phase 1: Header, VAR_INPUT, VAR_OUTPUT, VAR_IN_OUT, and VAR declarations
for FB_Automotive_BIW_FramingStation_GeoClamping.
"""

def generate_p1():
    lines = []
    lines.append("FUNCTION_BLOCK FB_Automotive_BIW_FramingStation_GeoClamping")
    lines.append("(* ========================================================================================= *)")
    lines.append("(* LUMINA CYBER-PHYSICAL SYSTEMS ADVANCED AUTOMATION ARCHITECTURE                             *)")
    lines.append("(* ASSET: HIGH-SPEED AUTOMOTIVE BIW MAIN FRAMING & GEO-LOCATING STATION                     *)")
    lines.append("(* REPEATABILITY: +-0.03 mm | 4 OVERHEAD SERVO FRAMING GATES | 64 MONITORED TOGGLE CLAMPS    *)")
    lines.append("(* 8 WELDING ROBOTS INTERFERENCE MANAGEMENT | REAL-TIME 3D LASER RADAR OBSERVER             *)")
    lines.append("(* COMPLIANCE: IEC 61131-3, ANSI/ISA-18.2, ISO 13849-1 CAT 4 / PL e, PACKML TR88.00.02      *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # VAR_INPUT
    lines.append("VAR_INPUT")
    lines.append("    (* --- SYSTEM CLOCK & MASTER PLC CONTROL --- *)")
    lines.append("    dt_CycleTime                        : TIME := T#10MS;               (* PLC real-time task scan cycle period [ms] *)")
    lines.append("    bMasterAutoEnable                   : BOOL := FALSE;                (* Cell supervisory automatic mode enable [boolean] *)")
    lines.append("    bCycleStartPB                       : BOOL := FALSE;                (* Station operator cycle start pushbutton command [boolean] *)")
    lines.append("    bCycleStopPB                        : BOOL := FALSE;                (* Station operator normal cycle stop pushbutton command [boolean] *)")
    lines.append("    bResetPB                            : BOOL := FALSE;                (* Master alarm acknowledge and fault reset pushbutton [boolean] *)")
    lines.append("    bEmergencyStopPB_ChA                : BOOL := TRUE;                 (* Hardwired dual-channel emergency stop circuit Ch A [boolean] *)")
    lines.append("    bEmergencyStopPB_ChB                : BOOL := TRUE;                 (* Hardwired dual-channel emergency stop circuit Ch B [boolean] *)")
    lines.append("    bSafetyGatesClosed_ChA              : BOOL := TRUE;                 (* Perimeter physical interlock guard door Ch A [boolean] *)")
    lines.append("    bSafetyGatesClosed_ChB              : BOOL := TRUE;                 (* Perimeter physical interlock guard door Ch B [boolean] *)")
    lines.append("    bPitLaserScannerClear_ChA           : BOOL := TRUE;                 (* Optical safety laser scanner zone Ch A [boolean] *)")
    lines.append("    bPitLaserScannerClear_ChB           : BOOL := TRUE;                 (* Optical safety laser scanner zone Ch B [boolean] *)")
    lines.append("")
    lines.append("    (* --- SKID INFEED CONVEYOR & UNDERBODY LIFTER SENSORS --- *)")
    lines.append("    bSkidInPosition                     : BOOL := FALSE;                (* Geometry skid arrived at station center datum [boolean] *)")
    lines.append("    rSkidDockingPosition_X              : REAL := 0.0;                  (* Skid longitudinal positioning linear encoder [mm] *)")
    lines.append("    bSkidShotPinsLocked                 : BOOL := FALSE;                (* Mechanical shot pins engaged into skid tooling bushings [boolean] *)")
    lines.append("    bLifterAtLowerDatum                 : BOOL := TRUE;                 (* Underbody transfer lifter down limit sensor [boolean] *)")
    lines.append("    bLifterAtUpperDatum                 : BOOL := FALSE;                (* Underbody transfer lifter raised to carline datum [boolean] *)")
    lines.append("    rLifterPosition_Z                   : REAL := 0.0;                  (* Vertical body lifter absolute height encoder [mm] *)")
    lines.append("    rLifterMotorSpeed                   : REAL := 0.0;                  (* Body lifter servo motor angular speed [rpm] *)")
    lines.append("    rLifterMotorTorque                  : REAL := 0.0;                  (* Body lifter servo motor actual output torque [N*m] *)")
    lines.append("")
    
    # Framing Gates 1..4 TMR Sensors
    gate_names = [
        ("Gate1_LH", "Left Body Side Framing Gate (LH Gate)"),
        ("Gate2_RH", "Right Body Side Framing Gate (RH Gate)"),
        ("Gate3_Roof", "Overhead Roof Bow & Windshield Tooling Gate (Top Gate)"),
        ("Gate4_End", "Underbody & Rear Bulkhead Geo-Gate (End Gate)")
    ]
    
    for g_prefix, g_desc in gate_names:
        lines.append(f"    (* --- TOOLING GATE: {g_desc} TMR FEEDBACK --- *)")
        lines.append(f"    r{g_prefix}_EncX_ChA                : REAL := 0.0;                  (* {g_desc} X-axis optical linear scale Ch A [mm] *)")
        lines.append(f"    r{g_prefix}_EncX_ChB                : REAL := 0.0;                  (* {g_desc} X-axis optical linear scale Ch B [mm] *)")
        lines.append(f"    r{g_prefix}_EncX_ChC                : REAL := 0.0;                  (* {g_desc} X-axis optical linear scale Ch C [mm] *)")
        lines.append(f"    r{g_prefix}_EncY_ChA                : REAL := 0.0;                  (* {g_desc} Y-axis optical linear scale Ch A [mm] *)")
        lines.append(f"    r{g_prefix}_EncY_ChB                : REAL := 0.0;                  (* {g_desc} Y-axis optical linear scale Ch B [mm] *)")
        lines.append(f"    r{g_prefix}_EncY_ChC                : REAL := 0.0;                  (* {g_desc} Y-axis optical linear scale Ch C [mm] *)")
        lines.append(f"    r{g_prefix}_EncZ_ChA                : REAL := 0.0;                  (* {g_desc} Z-axis optical linear scale Ch A [mm] *)")
        lines.append(f"    r{g_prefix}_EncZ_ChB                : REAL := 0.0;                  (* {g_desc} Z-axis optical linear scale Ch B [mm] *)")
        lines.append(f"    r{g_prefix}_EncZ_ChC                : REAL := 0.0;                  (* {g_desc} Z-axis optical linear scale Ch C [mm] *)")
        lines.append(f"    r{g_prefix}_MotorVelocity           : REAL := 0.0;                  (* Brushless servo drive rotational speed [rpm] *)")
        lines.append(f"    r{g_prefix}_MotorTorque             : REAL := 0.0;                  (* Brushless servo drive active electromagnetic torque [N*m] *)")
        lines.append(f"    r{g_prefix}_VibrationAcc            : REAL := 0.0;                  (* Structural piezoelectric accelerometer [mm/s^2] *)")
        lines.append(f"    b{g_prefix}_DockingShotPin_ChA      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch A [boolean] *)")
        lines.append(f"    b{g_prefix}_DockingShotPin_ChB      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch B [boolean] *)")
        lines.append(f"    b{g_prefix}_DockingShotPin_ChC      : BOOL := FALSE;                (* Precision docking mechanical shot-pin Ch C [boolean] *)")
        lines.append(f"    b{g_prefix}_AntiFallCatchEngaged    : BOOL := FALSE;                (* Heavy carriage gravity safety catch pin switch [boolean] *)")
        lines.append("")

    # Pneumatics & Manifold TMR
    lines.append("    (* --- MAIN PNEUMATIC CLAMPING MANIFOLD TMR PRESSURE SENSORS --- *)")
    lines.append("    rManifoldPress_PT_A                 : REAL := 6.0;                  (* Clamping header piezoresistive transmitter A [bar] *)")
    lines.append("    rManifoldPress_PT_B                 : REAL := 6.0;                  (* Clamping header piezoresistive transmitter B [bar] *)")
    lines.append("    rManifoldPress_PT_C                 : REAL := 6.0;                  (* Clamping header piezoresistive transmitter C [bar] *)")
    lines.append("    rSupplyRegulatorPress               : REAL := 6.0;                  (* Proportional main pressure regulator downstream sensor [bar] *)")
    lines.append("")

    # Master Locating Pins 1..4 (TMR Force Load Cells + Servo Stroke)
    pin_descs = [
        ("Pin1_UnderbodyFrontLH", "Underbody Front-Left Master Locating Pin #1 (4-Way Round)"),
        ("Pin2_UnderbodyFrontRH", "Underbody Front-Right Master Locating Pin #2 (2-Way Diamond)"),
        ("Pin3_UnderbodyRearLH", "Underbody Rear-Left Master Locating Pin #3 (4-Way Round)"),
        ("Pin4_UnderbodyRearRH", "Underbody Rear-Right Master Locating Pin #4 (2-Way Diamond)"),
        ("Pin5_SideLH_A_Pillar", "Left Body Side A-Pillar Dynamic Locating Pin #5"),
        ("Pin6_SideLH_C_Pillar", "Left Body Side C-Pillar Dynamic Locating Pin #6"),
        ("Pin7_SideRH_A_Pillar", "Right Body Side A-Pillar Dynamic Locating Pin #7"),
        ("Pin8_SideRH_C_Pillar", "Right Body Side C-Pillar Dynamic Locating Pin #8")
    ]
    for p_pref, p_desc in pin_descs:
        lines.append(f"    (* --- LOCATING PIN: {p_desc} --- *)")
        lines.append(f"    r{p_pref}_Force_ChA                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch A [kN] *)")
        lines.append(f"    r{p_pref}_Force_ChB                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch B [kN] *)")
        lines.append(f"    r{p_pref}_Force_ChC                 : REAL := 0.0;                  (* Pin insertion strain-gauge load cell Ch C [kN] *)")
        lines.append(f"    r{p_pref}_StrokePos                 : REAL := 0.0;                  (* Pin electric/hydraulic servo stroke linear transducer [mm] *)")
        lines.append(f"    b{p_pref}_HomeLS                    : BOOL := TRUE;                 (* Pin retracted home inductive limit switch [boolean] *)")
        lines.append(f"    b{p_pref}_EngagedLS                 : BOOL := FALSE;                (* Pin fully engaged seat confirmation proximity switch [boolean] *)")
        lines.append("")

    # 64 Clamps Sensor Inputs
    lines.append("    (* --- 64 DYNAMIC PNEUMATIC CLAMPS TRANSDUCER & LOAD CELL INPUTS --- *)")
    for i in range(1, 65):
        c_str = f"{i:02d}"
        if i <= 16:
            zone = "LH Gate Lower/Sill"
        elif i <= 32:
            zone = "RH Gate Lower/Sill"
        elif i <= 48:
            zone = "Underbody Crossmembers"
        else:
            zone = "Roof Bows & Windshield Header"
        lines.append(f"    rClampStroke_{c_str}                : REAL := 0.0;                  (* Clamp #{c_str} ({zone}) linear transducer stroke [mm] *)")
        lines.append(f"    rClampForce_{c_str}                 : REAL := 0.0;                  (* Clamp #{c_str} ({zone}) dynamic load cell clamping force [kN] *)")
        lines.append(f"    bClampOpenLS_{c_str}                : BOOL := TRUE;                 (* Clamp #{c_str} ({zone}) inductive arm open limit switch [boolean] *)")
        lines.append(f"    bClampClosedLS_{c_str}              : BOOL := FALSE;                (* Clamp #{c_str} ({zone}) inductive arm closed toggle lock switch [boolean] *)")
    lines.append("")

    # Optical Laser Radar Triangulation Sensors
    lines.append("    (* --- REAL-TIME OPTICAL LASER RADAR 3D COORDINATE DATUM SENSORS --- *)")
    for d in range(1, 5):
        lines.append(f"    rLaserDatum{d}_MeasX                : REAL := 0.0;                  (* Optical triangulation head #{d} vehicle carline X datum [mm] *)")
        lines.append(f"    rLaserDatum{d}_MeasY                : REAL := 0.0;                  (* Optical triangulation head #{d} vehicle carline Y datum [mm] *)")
        lines.append(f"    rLaserDatum{d}_MeasZ                : REAL := 0.0;                  (* Optical triangulation head #{d} vehicle carline Z datum [mm] *)")
        lines.append(f"    rLaserDatum{d}_Confidence           : REAL := 100.0;                (* Optical laser reflection intensity & signal confidence [%] *)")
    lines.append("")

    # Welding Robots Handshake (Robots 1..8)
    lines.append("    (* --- MULTI-ROBOT FRAMING WELDING INTERFERENCE & STATUS (ROBOTS 1..8) --- *)")
    for r in range(1, 9):
        lines.append(f"    bRobot_InHome_{r:02d}                : BOOL := TRUE;                 (* Welding Robot #{r:02d} arm retracted in safe home position [boolean] *)")
        lines.append(f"    bRobot_ReqZone_{r:02d}               : BOOL := FALSE;                (* Welding Robot #{r:02d} requesting framing zone entry hardware grant [boolean] *)")
        lines.append(f"    bRobot_WeldingActive_{r:02d}         : BOOL := FALSE;                (* Welding Robot #{r:02d} spot/laser welding arc/gun active [boolean] *)")
        lines.append(f"    bRobot_TackDone_{r:02d}              : BOOL := FALSE;                (* Welding Robot #{r:02d} tack weld schedule executed successfully [boolean] *)")
        lines.append(f"    rRobot_GunReactionForce_{r:02d}      : REAL := 0.0;                  (* Welding Robot #{r:02d} servo spot weld gun tip reaction force [kN] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    lines.append("    (* --- PACKML & SYSTEM OVERALL STATUS --- *)")
    lines.append("    ePackMLState_Out                    : INT := 1;                     (* PackML deterministic state code: 1=STOPPED, 2=STARTING, 3=IDLE, 4=SUSPENDING, 5=SUSPENDED, 6=UNSUSPENDING, 7=HOLDING, 8=HELD, 9=UNHOLDING, 10=EXECUTE, 11=COMPLETING, 12=COMPLETE, 13=RESETTING, 14=STOPPING, 15=CLEARING, 16=ABORTING, 17=ABORTED [-] *)")
    lines.append("    iFramingSubPhase_Out                : INT := 1;                     (* Unrolled Framing Execution Subphase (1..12) [-] *)")
    lines.append("    bStationReadyForInfeed              : BOOL := FALSE;                (* Station ready to accept incoming geometry skid [boolean] *)")
    lines.append("    bFramingInExecution                 : BOOL := FALSE;                (* Geo-framing unification and clamping cycle active [boolean] *)")
    lines.append("    bFramingCycleComplete               : BOOL := FALSE;                (* Main framing and geo-welding cycle complete pulse [boolean] *)")
    lines.append("    bGeneralStationFault                : BOOL := FALSE;                (* Latched general critical station fault trip [boolean] *)")
    lines.append("    bSafetyCircuitHealthy               : BOOL := TRUE;                 (* ISO 13849-1 Cat 4 safety dual-channel loop healthy [boolean] *)")
    lines.append("")
    lines.append("    (* --- UNDERBODY TRANSFER LIFTER SERVO COMMANDS --- *)")
    lines.append("    bLifterRaiseCommand                 : BOOL := FALSE;                (* Underbody lifter raise to framing elevation command [boolean] *)")
    lines.append("    bLifterLowerCommand                 : BOOL := FALSE;                (* Underbody lifter lower to conveyor deck command [boolean] *)")
    lines.append("    rLifterSpeedSetpt                   : REAL := 0.0;                  (* Underbody lifter servo velocity setpoint [mm/s] *)")
    lines.append("    rLifterTorqueLimitSetpt             : REAL := 0.0;                  (* Underbody lifter dynamic torque limit setpoint [N*m] *)")
    lines.append("    bLifterShotPinsExtend               : BOOL := FALSE;                (* Engage precision mechanical shot pins into skid [boolean] *)")
    lines.append("")

    # Framing Gate Commands (Gates 1..4)
    for g_prefix, g_desc in gate_names:
        lines.append(f"    (* --- TOOLING GATE: {g_desc} ACTUATOR COMMANDS --- *)")
        lines.append(f"    b{g_prefix}_EnableServoDrive        : BOOL := FALSE;                (* Brushless servo drive controller enable command [boolean] *)")
        lines.append(f"    r{g_prefix}_VelocityCmd             : REAL := 0.0;                  (* Multi-axis synchronized velocity command [mm/s] *)")
        lines.append(f"    r{g_prefix}_TorqueLimitCmd          : REAL := 0.0;                  (* Dynamic torque limit feedforward setpoint [N*m] *)")
        lines.append(f"    b{g_prefix}_ShotPinEngageCmd        : BOOL := FALSE;                (* Docking mechanical locking shot-pin hydraulic advance [boolean] *)")
        lines.append(f"    b{g_prefix}_CatchSolenoidRelease    : BOOL := FALSE;                (* Energize safety anti-fall catch pin release solenoid [boolean] *)")
        lines.append(f"    b{g_prefix}_DockingLocked           : BOOL := FALSE;                (* Gate firmly docked and confirmed in kinematic lock block [boolean] *)")
        lines.append("")

    # Locating Pin Actuator Commands (Pins 1..8)
    for p_pref, p_desc in pin_descs:
        lines.append(f"    (* --- LOCATING PIN: {p_desc} COMMANDS --- *)")
        lines.append(f"    b{p_pref}_AdvanceCmd                : BOOL := FALSE;                (* Dynamic servo pin insertion advance command [boolean] *)")
        lines.append(f"    b{p_pref}_RetractCmd                : BOOL := TRUE;                 (* Dynamic servo pin retract command [boolean] *)")
        lines.append(f"    r{p_pref}_VelocitySetpt             : REAL := 0.0;                  (* Controlled insertion stroke velocity [mm/s] *)")
        lines.append(f"    r{p_pref}_MaxForceLimitSetpt        : REAL := 3.5;                  (* Anti-jam Hertzian peak force threshold limit [kN] *)")
        lines.append(f"    b{p_pref}_InPosition                : BOOL := FALSE;                (* Pin fully seated within geometric tolerance [boolean] *)")
        lines.append("")

    # Proportional Pneumatic Pressure Regulator Command
    lines.append("    (* --- PROPORTIONAL PNEUMATIC PRESSURE REGULATION VALVE --- *)")
    lines.append("    rManifoldPressure_Cmd               : REAL := 6.0;                  (* Proportional valve output manifold pressure command [bar] *)")
    lines.append("")

    # 64 Clamps Actuator Outputs
    lines.append("    (* --- 64 PNEUMATIC CLAMPS ACTUATOR SOLENOID COMMANDS --- *)")
    for i in range(1, 65):
        c_str = f"{i:02d}"
        lines.append(f"    bClampCloseSol_{c_str}              : BOOL := FALSE;                (* Clamp #{c_str} pneumatic toggle close solenoid valve [boolean] *)")
        lines.append(f"    bClampOpenSol_{c_str}               : BOOL := TRUE;                 (* Clamp #{c_str} pneumatic toggle open solenoid valve [boolean] *)")
    lines.append("")

    # Multi-Robot Hardware Clearances
    lines.append("    (* --- MULTI-ROBOT FRAMING WELDING HARDWARE SAFETY GRANTS --- *)")
    for r in range(1, 9):
        lines.append(f"    bRobot_InterferenceGrant_{r:02d}    : BOOL := FALSE;                (* Hardware safety zone entry grant permission to Robot #{r:02d} [boolean] *)")
        lines.append(f"    bRobot_TackWeldPermit_{r:02d}       : BOOL := FALSE;                (* Spot/laser welding tack pulse fire authorization [boolean] *)")
    lines.append("")

    # Quality & Diagnostic Telemetry Outputs
    lines.append("    (* --- REAL-TIME 3D BODY GEOMETRIC TRANSFORMATION & SPC OUTPUTS --- *)")
    lines.append("    rBodyCalculated_Flush_Front         : REAL := 0.0;                  (* 3D laser observer front windshield flush deviation [mm] *)")
    lines.append("    rBodyCalculated_Gap_Rear            : REAL := 0.0;                  (* 3D laser observer rear quarter-panel gap deviation [mm] *)")
    lines.append("    rBodyCalculated_Torsion_Deg         : REAL := 0.0;                  (* Unibody spatial torsion angle around longitudinal axis [deg] *)")
    lines.append("    rBodyMaxComplianceDeflection        : REAL := 0.0;                  (* Peak elastic deflection of sheet metal flanges [mm] *)")
    lines.append("    dwStatusWord1                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 1 [bitfield] *)")
    lines.append("    dwStatusWord2                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 2 [bitfield] *)")
    lines.append("    dwStatusWord3                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 3 [bitfield] *)")
    lines.append("    dwStatusWord4                       : DWORD := 16#00000000;         (* Bit-packed station operational status register 4 [bitfield] *)")
    lines.append("    dwAlarmWord1                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 1 (Gates & Lifter) [bitfield] *)")
    lines.append("    dwAlarmWord2                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 2 (Pins & Pressure) [bitfield] *)")
    lines.append("    dwAlarmWord3                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 3 (Clamps 01..16) [bitfield] *)")
    lines.append("    dwAlarmWord4                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 4 (Clamps 17..32) [bitfield] *)")
    lines.append("    dwAlarmWord5                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 5 (Clamps 33..48) [bitfield] *)")
    lines.append("    dwAlarmWord6                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 6 (Clamps 49..64) [bitfield] *)")
    lines.append("    dwAlarmWord7                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 7 (Geometry & Laser) [bitfield] *)")
    lines.append("    dwAlarmWord8                        : DWORD := 16#00000000;         (* ISA-18.2 Process Alarm Register 8 (Robots & SIF Safety) [bitfield] *)")
    lines.append("    dwClampHealthBitmask1               : DWORD := 16#FFFFFFFF;         (* Health status bitmask for Clamps 01..32 [bitfield] *)")
    lines.append("    dwClampHealthBitmask2               : DWORD := 16#FFFFFFFF;         (* Health status bitmask for Clamps 33..64 [bitfield] *)")
    lines.append("    rSPC_Flush_Mean                     : REAL := 0.0;                  (* Rolling 50-body flush mean deviation [mm] *)")
    lines.append("    rSPC_Flush_StdDev                   : REAL := 0.0;                  (* Rolling 50-body flush standard deviation [mm] *)")
    lines.append("    rSPC_Flush_Cpk                      : REAL := 2.0;                  (* Statistical process capability index Cpk [-] *)")
    lines.append("    rStationOEE_Percent                 : REAL := 95.0;                 (* Overall Equipment Effectiveness metric [%] *)")
    lines.append("    diCycleCountTotal                   : DINT := 0;                    (* Total bodies processed cumulative count [count] *)")
    lines.append("    diCycleCountGood                    : DINT := 0;                    (* Total dimensionally conforming bodies count [count] *)")
    lines.append("    diCycleCountScrap                   : DINT := 0;                    (* Total dimensional scrap/rework bodies count [count] *)")
    lines.append("    rActualCycleTimeSec                 : REAL := 0.0;                  (* Last body framing duration cycle time [s] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR_IN_OUT (Persistent recipe & station calibration parameters)
    lines.append("VAR_IN_OUT")
    lines.append("    (* --- RECIPE & STATION GEOMETRIC CALIBRATION PARAMETERS --- *)")
    lines.append("    rRecipeNominalFlush_Front           : REAL;                         (* Engineering nominal target windshield flush dimension [mm] *)")
    lines.append("    rRecipeNominalGap_Rear              : REAL;                         (* Engineering nominal target rear body gap dimension [mm] *)")
    lines.append("    rToleranceFlushMax                  : REAL;                         (* Upper specification limit for windshield flush [mm] *)")
    lines.append("    rToleranceFlushMin                  : REAL;                         (* Lower specification limit for windshield flush [mm] *)")
    lines.append("    rToleranceGapMax                    : REAL;                         (* Upper specification limit for body gap [mm] *)")
    lines.append("    rToleranceGapMin                    : REAL;                         (* Lower specification limit for body gap [mm] *)")
    lines.append("    rMaxPermissiblePinForce_kN          : REAL;                         (* Critical jam limit for dynamic pin insertion [kN] *)")
    lines.append("    rMinPermissibleClampForce_kN        : REAL;                         (* Minimum holding threshold for pneumatic clamps [kN] *)")
    lines.append("    rMaxPermissibleClampForce_kN        : REAL;                         (* Maximum crush limit for sheet metal flanges [kN] *)")
    lines.append("    tClampSequenceBankDelay             : TIME;                         (* Delay interval between clamp bank firing stages [ms] *)")
    lines.append("END_VAR")
    lines.append("")

    # Internal VAR
    lines.append("VAR")
    lines.append("    (* --- STATE-SPACE 8x8 CYBER-PHYSICAL OBSERVER MATRICES --- *)")
    lines.append("    matA                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete state transition matrix A [-] *)")
    lines.append("    matB                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete input distribution matrix B [-] *)")
    lines.append("    matC                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete output observation matrix C [-] *)")
    lines.append("    matD                                : ARRAY[1..8, 1..8] OF REAL;    (* Discrete feedthrough matrix D [-] *)")
    lines.append("    x_state                             : ARRAY[1..8] OF REAL;          (* State vector x[k]: [Delta_x_gate, Delta_y_gate, Defl_x_body, Defl_y_body, F_pin, P_clamp, M_torsion, a_vib] *)")
    lines.append("    x_state_next                        : ARRAY[1..8] OF REAL;          (* Predicted state vector x[k+1] *)")
    lines.append("    u_control                           : ARRAY[1..8] OF REAL;          (* Control input vector u[k]: [Torque_x, Torque_y, Force_pin, Press_reg, Damping_hyd, Clamp_force, Mass_damp, Weld_feedfwd] *)")
    lines.append("    y_obs                               : ARRAY[1..8] OF REAL;          (* System observed output vector y[k] *)")
    lines.append("    x_ref                               : ARRAY[1..8] OF REAL;          (* Target reference state setpoint vector *)")
    lines.append("")
    lines.append("    (* --- MODEL PREDICTIVE CONTROL (MPC) MATRICES & TRAJECTORIES (HORIZON N=8) --- *)")
    lines.append("    matQ                                : ARRAY[1..8, 1..8] OF REAL;    (* State error quadratic penalty matrix Q [-] *)")
    lines.append("    matR                                : ARRAY[1..8, 1..8] OF REAL;    (* Actuator effort quadratic penalty matrix R [-] *)")
    lines.append("    matP                                : ARRAY[1..8, 1..8] OF REAL;    (* Terminal state error quadratic penalty matrix P [-] *)")
    lines.append("    x_pred                              : ARRAY[0..8, 1..8] OF REAL;    (* Horizon forward state prediction trajectory [0..8, 1..8] *)")
    lines.append("    u_pred                              : ARRAY[0..7, 1..8] OF REAL;    (* Horizon forward control optimization sequence [0..7, 1..8] *)")
    lines.append("    lambda_costate                      : ARRAY[0..8, 1..8] OF REAL;    (* Backward adjoint costate recursion vectors [0..8, 1..8] *)")
    lines.append("    grad_u                              : ARRAY[0..7, 1..8] OF REAL;    (* Projected gradient descent control gradient [0..7, 1..8] *)")
    lines.append("    u_prev_cycle                        : ARRAY[1..8] OF REAL;          (* Previous cycle control inputs for slew rate limiting *)")
    lines.append("    rMPC_AlphaStep                      : REAL := 0.045;                (* PGD gradient step size parameter [-] *)")
    lines.append("    rMPC_SlewMax                        : REAL := 0.150;                (* Maximum permissible actuator slew per cycle [unit/s] *)")
    lines.append("")
    lines.append("    (* --- 3D RIGID-BODY KINEMATICS & COMPLIANT SHEET METAL TRANSFORMATION --- *)")
    lines.append("    matHomog_T                          : ARRAY[1..4, 1..4] OF REAL;    (* 4x4 Homogeneous coordinate transformation matrix [-] *)")
    lines.append("    matRot_R                            : ARRAY[1..3, 1..3] OF REAL;    (* 3x3 Rodrigues rotation matrix [-] *)")
    lines.append("    matStiffness_K                      : ARRAY[1..4, 1..4] OF REAL;    (* 4x4 Compliant sheet metal stiffness matrix [N/mm] *)")
    lines.append("    rRodrigues_Theta                    : REAL := 0.0;                  (* Spatial rotation angle around instantaneous Euler axis [rad] *)")
    lines.append("    rRodrigues_Kx                       : REAL := 0.0;                  (* Euler unit rotation axis vector X-component [-] *)")
    lines.append("    rRodrigues_Ky                       : REAL := 0.0;                  (* Euler unit rotation axis vector Y-component [-] *)")
    lines.append("    rRodrigues_Kz                       : REAL := 1.0;                  (* Euler unit rotation axis vector Z-component [-] *)")
    lines.append("    rTransX                             : REAL := 0.0;                  (* Spatial translation vector X-displacement [mm] *)")
    lines.append("    rTransY                             : REAL := 0.0;                  (* Spatial translation vector Y-displacement [mm] *)")
    lines.append("    rTransZ                             : REAL := 0.0;                  (* Spatial translation vector Z-displacement [mm] *)")
    lines.append("    rHertzianContactStress              : REAL := 0.0;                  (* Dynamic locating pin Hertzian contact pressure [N/mm^2] *)")
    lines.append("    rPinFrictionForce                   : REAL := 0.0;                  (* Dynamic tapered pin friction force [kN] *)")
    lines.append("    rPinJamIndex                        : REAL := 0.0;                  (* Geometric wedging jam indicator ratio [-] *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR SENSOR VOTING STRUCTURES & DISCREPANCY TIMERS --- *)")
    triad_info = [
        ("TMR_Gate1_X", "Gate 1 (LH) X-axis linear optical scale triad"),
        ("TMR_Gate1_Y", "Gate 1 (LH) Y-axis linear optical scale triad"),
        ("TMR_Gate2_X", "Gate 2 (RH) X-axis linear optical scale triad"),
        ("TMR_Gate2_Y", "Gate 2 (RH) Y-axis linear optical scale triad"),
        ("TMR_Gate3_Z", "Gate 3 (Roof) Z-axis linear optical scale triad"),
        ("TMR_Gate4_X", "Gate 4 (End) X-axis linear optical scale triad"),
        ("TMR_ManifoldPress", "Main pneumatic manifold pressure transmitter triad"),
        ("TMR_Pin1_Force", "Master Locating Pin #1 insertion load cell triad"),
        ("TMR_Pin2_Force", "Master Locating Pin #2 insertion load cell triad"),
        ("TMR_LaserDatum1", "Primary optical laser datum #1 X/Y/Z triangulation triad")
    ]
    for t_pref, t_desc in triad_info:
        lines.append(f"    (* 2oo3 Triad: {t_desc} *)")
        lines.append(f"    r{t_pref}_Voted                     : REAL := 0.0;                  (* Voted healthy output value [process unit] *)")
        lines.append(f"    r{t_pref}_DevA                      : REAL := 0.0;                  (* Channel A absolute deviation [process unit] *)")
        lines.append(f"    r{t_pref}_DevB                      : REAL := 0.0;                  (* Channel B absolute deviation [process unit] *)")
        lines.append(f"    r{t_pref}_DevC                      : REAL := 0.0;                  (* Channel C absolute deviation [process unit] *)")
        lines.append(f"    b{t_pref}_ChA_Fault                 : BOOL := FALSE;                (* Channel A discrepancy fault latched [boolean] *)")
        lines.append(f"    b{t_pref}_ChB_Fault                 : BOOL := FALSE;                (* Channel B discrepancy fault latched [boolean] *)")
        lines.append(f"    b{t_pref}_ChC_Fault                 : BOOL := FALSE;                (* Channel C discrepancy fault latched [boolean] *)")
        lines.append(f"    b{t_pref}_Degraded                  : BOOL := FALSE;                (* Triad operating in 1oo2 or 1oo1 degraded mode [boolean] *)")
        lines.append(f"    b{t_pref}_CriticalTrip              : BOOL := FALSE;                (* Triad failure total disagreement trip [boolean] *)")
        lines.append(f"    ton{t_pref}_Discrepancy             : TON;                          (* Discrepancy debounce timer [TON] *)")
        lines.append("")

    # PackML FSM variables
    lines.append("    (* --- PACKML DETERMINISTIC 17-STATE FSM VARIABLES & TIMERS --- *)")
    lines.append("    ePackMLState                        : INT := 1;                     (* Internal PackML machine state [-] *)")
    lines.append("    ePackMLState_Prev                   : INT := 1;                     (* Previous PackML machine state [-] *)")
    lines.append("    iFramingSubPhase                    : INT := 1;                     (* Current framing execution subphase (1..12) [-] *)")
    lines.append("    tonStateDwell                       : TON;                          (* State dwell timing function block [TON] *)")
    lines.append("    tonSubPhaseDwell                    : TON;                          (* Execution subphase timing function block [TON] *)")
    lines.append("    tonSkidDockingTimeout               : TON;                          (* Infeed skid docking timeout monitor [TON] *)")
    lines.append("    tonGateAdvanceTimeout               : TON;                          (* Tooling gates synchronous docking timeout [TON] *)")
    lines.append("    tonPinEngageTimeout                 : TON;                          (* Locating pins insertion timeout monitor [TON] *)")
    lines.append("    tonClampingSeqTimer                 : TON;                          (* 64-clamp 4-bank sequenced lock timer [TON] *)")
    lines.append("    tonLaserScanTimer                   : TON;                          (* 3D optical laser coordinate scan timer [TON] *)")
    lines.append("    tonRobotWeldSyncTimer               : TON;                          (* Multi-robot tack weld synchronization timer [TON] *)")
    lines.append("    tonClampReleaseTimer                : TON;                          (* Clamp unclamp sequenced release timer [TON] *)")
    lines.append("    tonPinRetractTimeout                : TON;                          (* Locating pins retract timeout monitor [TON] *)")
    lines.append("    tonGateRetractTimeout               : TON;                          (* Tooling gates retract to park timeout [TON] *)")
    lines.append("    tonLifterTransferTimer              : TON;                          (* Lifter vertical lower transfer timer [TON] *)")
    lines.append("")

    # S-Curve Kinematic Motion Variables (Gates 1..4)
    lines.append("    (* --- S-CURVE 7-SEGMENT KINEMATIC TRAJECTORY GENERATOR REGISTERS --- *)")
    for g_prefix, g_desc in gate_names:
        lines.append(f"    (* S-Curve: {g_desc} *)")
        lines.append(f"    r{g_prefix}_TrajPos                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory position [mm] *)")
        lines.append(f"    r{g_prefix}_TrajVel                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory velocity [mm/s] *)")
        lines.append(f"    r{g_prefix}_TrajAcc                 : REAL := 0.0;                  (* Interpolated instantaneous trajectory acceleration [mm/s^2] *)")
        lines.append(f"    r{g_prefix}_TrajJerk                : REAL := 0.0;                  (* Commanded jerk rate of acceleration change [mm/s^3] *)")
        lines.append(f"    r{g_prefix}_TargetPos               : REAL := 1250.0;               (* Final docking target position setpoint [mm] *)")
        lines.append(f"    i{g_prefix}_ProfileSegment          : INT := 0;                     (* S-curve profile phase segment index (0..7) [-] *)")
        lines.append("")

    # Clamp Debounce Timers & Health Monitoring (ARRAY-based for 64 Clamps)
    lines.append("    (* --- 64 PNEUMATIC CLAMPS MONITORING ARRAYS & STATUS --- *)")
    lines.append("    tonClampClose                       : ARRAY[1..64] OF TON;          (* 64 Clamps close stroke travel debounce timers [TON] *)")
    lines.append("    tonClampOpen                        : ARRAY[1..64] OF TON;          (* 64 Clamps open stroke travel debounce timers [TON] *)")
    lines.append("    tonClampForce                       : ARRAY[1..64] OF TON;          (* 64 Clamps force verification debounce timers [TON] *)")
    lines.append("    bClampFault_CloseTimeout            : ARRAY[1..64] OF BOOL;         (* 64 Clamps close timeout fault flags [boolean] *)")
    lines.append("    bClampFault_OpenTimeout             : ARRAY[1..64] OF BOOL;         (* 64 Clamps open timeout fault flags [boolean] *)")
    lines.append("    bClampFault_ForceLow                : ARRAY[1..64] OF BOOL;         (* 64 Clamps force low fault flags [boolean] *)")
    lines.append("    bClampFault_ForceHigh               : ARRAY[1..64] OF BOOL;         (* 64 Clamps force high fault flags [boolean] *)")
    lines.append("    bClampHealth_OK                     : ARRAY[1..64] OF BOOL;         (* 64 Clamps operational health flags [boolean] *)")
    lines.append("")

    # ISA-18.2 Process Alarm Timers & Trip Records
    lines.append("    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM TRIP TIMERS & BLOCKS --- *)")
    lines.append("    tonAlarm_ManifoldPress_LL           : TON;                          (* Manifold Low-Low trip debounce timer [TON] *)")
    lines.append("    tonAlarm_ManifoldPress_L            : TON;                          (* Manifold Low warning debounce timer [TON] *)")
    lines.append("    tonAlarm_ManifoldPress_H            : TON;                          (* Manifold High warning debounce timer [TON] *)")
    lines.append("    tonAlarm_ManifoldPress_HH           : TON;                          (* Manifold High-High trip debounce timer [TON] *)")
    for p_pref, p_desc in pin_descs[:4]:
        lines.append(f"    tonAlarm_{p_pref}_Force_H           : TON;                          (* {p_desc} High force warning timer [TON] *)")
        lines.append(f"    tonAlarm_{p_pref}_Force_HH          : TON;                          (* {p_desc} High-High jam trip timer [TON] *)")
    for g_prefix, g_desc in gate_names:
        lines.append(f"    tonAlarm_{g_prefix}_PosDev_H        : TON;                          (* {g_desc} docking deviation warning timer [TON] *)")
        lines.append(f"    tonAlarm_{g_prefix}_PosDev_HH       : TON;                          (* {g_desc} docking deviation critical trip timer [TON] *)")
    lines.append("    tonAlarm_FlushDev_H                 : TON;                          (* Body windshield flush error warning timer [TON] *)")
    lines.append("    tonAlarm_FlushDev_HH                : TON;                          (* Body windshield flush error critical trip timer [TON] *)")
    lines.append("    tonAlarm_GapDev_H                   : TON;                          (* Body rear gap error warning timer [TON] *)")
    lines.append("    tonAlarm_GapDev_HH                  : TON;                          (* Body rear gap error critical trip timer [TON] *)")
    lines.append("")

    # ISO 13849-1 Cat 4 / SIL 3 Safety Registers
    lines.append("    (* --- ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM TIMERS & REGISTERS --- *)")
    lines.append("    tonSafetyDiscrepancy_EStop          : TON;                          (* E-Stop dual-channel cross-monitoring discrepancy timer [TON] *)")
    lines.append("    tonSafetyDiscrepancy_Gates          : TON;                          (* Perimeter safety gate dual-channel discrepancy timer [TON] *)")
    lines.append("    tonSafetyDiscrepancy_PitScanner     : TON;                          (* Pit safety laser scanner dual-channel discrepancy timer [TON] *)")
    lines.append("    tonAntiFallCatchDropResponse        : TON;                          (* Tooling gate anti-fall catch pin drop response timer [TON] *)")
    lines.append("    bSafetySTO_Command                  : BOOL := FALSE;                (* Safe Torque Off (STO) active drive cutoff signal [boolean] *)")
    lines.append("    bSafetyFaultLatched                 : BOOL := FALSE;                (* Latched Category 4 safety violation trip [boolean] *)")
    lines.append("")

    # SPC Rolling History Buffers & Welford Statistics
    lines.append("    (* --- STATISTICAL PROCESS CONTROL (SPC) 50-BODY CIRCULAR BUFFER --- *)")
    lines.append("    arrSPC_FlushHistory                 : ARRAY[1..50] OF REAL;         (* Circular buffer for windshield flush measurements [mm] *)")
    lines.append("    arrSPC_GapHistory                   : ARRAY[1..50] OF REAL;         (* Circular buffer for body rear gap measurements [mm] *)")
    lines.append("    arrSPC_TorsionHistory               : ARRAY[1..50] OF REAL;         (* Circular buffer for body torsion angles [deg] *)")
    lines.append("    arrSPC_PinForceHistory              : ARRAY[1..50] OF REAL;         (* Circular buffer for master pin insertion forces [kN] *)")
    lines.append("    iSPCIndex                           : INT := 1;                     (* Rolling buffer write index pointer (1..50) [-] *)")
    lines.append("    bSPCBufferFilled                    : BOOL := FALSE;                (* Set TRUE once circular buffer contains >= 50 bodies [boolean] *)")
    lines.append("    rWelford_M                          : REAL := 0.0;                  (* Running mean accumulator for flush [mm] *)")
    lines.append("    rWelford_S                          : REAL := 0.0;                  (* Running sum-of-squared differences accumulator for flush [mm^2] *)")
    lines.append("    iWelford_K                          : DINT := 0;                    (* Running count of processed items [-] *)")
    lines.append("")

    # Loop iteration indices & temporary math variables
    lines.append("    (* --- INTERNAL COMPUTATION WORKSPACE VARIABLES --- *)")
    lines.append("    iLoop_i                             : INT := 1;                     (* Primary matrix/array iteration loop index [-] *)")
    lines.append("    iLoop_j                             : INT := 1;                     (* Secondary matrix/array iteration loop index [-] *)")
    lines.append("    iLoop_k                             : INT := 0;                     (* Horizon step iteration loop index [-] *)")
    lines.append("    rTempSum                            : REAL := 0.0;                  (* Temporary mathematical summation accumulator [-] *)")
    lines.append("    rTempDiff                           : REAL := 0.0;                  (* Temporary mathematical difference buffer [-] *)")
    lines.append("    rTempProd                           : REAL := 0.0;                  (* Temporary mathematical product buffer [-] *)")
    lines.append("    bInitExecuted                       : BOOL := FALSE;                (* First-cycle cold initialization flag [boolean] *)")
    lines.append("    tonCycleTimer                       : TON;                          (* Master cycle execution duration timer [TON] *)")
    lines.append("END_VAR")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p1()
    print(f"Phase 1 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
