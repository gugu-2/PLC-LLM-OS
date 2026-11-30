"""
p0_config.py
Domain configuration, physical constants, matrices, and signal definitions for:
2,500-Ton (25,000 kN) Multi-Station High-Speed Mechanical Servo Transfer Stamping Press
Function Block: FB_Automotive_Stamping_2500Ton_ServoTransferPress
"""

FB_NAME = "FB_Automotive_Stamping_2500Ton_ServoTransferPress"

# ---------------------------------------------------------------------------
# 1. INPUT SIGNALS (Minimum 25 -> We define 64 deeply typed physical inputs)
# ---------------------------------------------------------------------------
VAR_INPUTS = [
    # Operator & MES/SCADA Commands
    ("bEnable", "BOOL", "FALSE", "Master PLC Function Block enable"),
    ("bCmdStartAuto", "BOOL", "FALSE", "PackML START command for automatic production cycle"),
    ("bCmdStopCycle", "BOOL", "FALSE", "PackML STOP command (controlled top-dead-center stop)"),
    ("bCmdHold", "BOOL", "FALSE", "PackML HOLD command (dwell at safe cam angle)"),
    ("bCmdUnhold", "BOOL", "FALSE", "PackML UNHOLD command (resume from HELD)"),
    ("bCmdReset", "BOOL", "FALSE", "PackML RESET command (clear latched faults & transition to IDLE)"),
    ("bCmdAbort", "BOOL", "FALSE", "PackML ABORT command (immediate Category 1 stop)"),
    ("bCmdClear", "BOOL", "FALSE", "PackML CLEAR command (from ABORTED to STOPPED)"),
    ("bCmdSuspend", "BOOL", "FALSE", "PackML SUSPEND command (upstream coil/blank starvation)"),
    ("bCmdUnsuspend", "BOOL", "FALSE", "PackML UNSUSPEND command (upstream material ready)"),
    ("bCmdInchingForward", "BOOL", "FALSE", "Manual setup inching forward command [<= 10 spm]"),
    ("bCmdInchingReverse", "BOOL", "FALSE", "Manual setup inching reverse command [<= 10 spm]"),
    ("bCmdSingleStroke", "BOOL", "FALSE", "Single-stroke tryout cycle trigger"),
    ("bCmdDieChangeMode", "BOOL", "FALSE", "Automated quick die-change (QDC) sequence request"),
    ("bAckAllAlarms", "BOOL", "FALSE", "HMI operator global alarm acknowledgment pulse"),
    ("iSelectedMode", "INT", "1", "Operating mode: 1=AutoCont, 2=SingleStroke, 3=Inching, 4=PendulumTryout, 5=DieChange"),
    ("iSelectedCamProfile", "INT", "1", "Active electronic cam curve ID (1=DeepDrawPendulum, 2=HighSpeedSync, 3=CoiningDwell, 4=SoftTouch)"),
    ("iActiveDieRecipeID", "INT", "101", "Active 5-station progressive/transfer die recipe number"),
    ("rTargetStrokeRate_spm", "REAL", "28.0", "Target production stroke rate [spm] (range 5.0..45.0)"),
    ("rTargetShutHeight_mm", "REAL", "1150.0", "Target die shut height at BDC [mm]"),
    ("rTargetCushionForce_kN", "REAL", "400.0", "Target hydro-pneumatic die cushion blank-holder force [kN]"),
    ("rTargetTransferPitchX_mm", "REAL", "850.0", "Target transfer feeder bar advance pitch [mm]"),
    ("rTargetTransferClampY_mm", "REAL", "180.0", "Target transfer gripper Y-axis clamp stroke [mm]"),
    ("rTargetTransferLiftZ_mm", "REAL", "120.0", "Target transfer bar Z-axis lift stroke [mm]"),
    ("rCycleTime_ms", "REAL", "2.0", "Deterministic PLC task scan cycle period [ms]"),

    # TMR Triad 1: Main Slide Vertical Position (Linear Glass Scales A/B/C) [mm]
    ("rSlidePos_ChA_mm", "REAL", "0.0", "Slide position linear encoder Channel A [mm] (0=TDC, 800=BDC)"),
    ("rSlidePos_ChB_mm", "REAL", "0.0", "Slide position linear encoder Channel B [mm] (0=TDC, 800=BDC)"),
    ("rSlidePos_ChC_mm", "REAL", "0.0", "Slide position linear encoder Channel C [mm] (0=TDC, 800=BDC)"),

    # TMR Triad 2: Eccentric Crank Angle Resolvers (A/B/C) [deg]
    ("rCrankAngle_ChA_deg", "REAL", "0.0", "Main eccentric crank angle resolver Channel A [deg] (0..360)"),
    ("rCrankAngle_ChB_deg", "REAL", "0.0", "Main eccentric crank angle resolver Channel B [deg] (0..360)"),
    ("rCrankAngle_ChC_deg", "REAL", "0.0", "Main eccentric crank angle resolver Channel C [deg] (0..360)"),

    # TMR Triad 3: Hydro-Pneumatic Die Cushion Hydraulic Pressure (A/B/C) [bar]
    ("rCushPress_ChA_bar", "REAL", "120.0", "Die cushion main cylinder pressure sensor A [bar]"),
    ("rCushPress_ChB_bar", "REAL", "120.0", "Die cushion main cylinder pressure sensor B [bar]"),
    ("rCushPress_ChC_bar", "REAL", "120.0", "Die cushion main cylinder pressure sensor C [bar]"),

    # TMR Triad 4: Transfer Feeder Bar X-Axis Synchronization Position (A/B/C) [mm]
    ("rTransXPos_ChA_mm", "REAL", "0.0", "Transfer bar X-axis left rail linear scale A [mm]"),
    ("rTransXPos_ChB_mm", "REAL", "0.0", "Transfer bar X-axis right rail linear scale B [mm]"),
    ("rTransXPos_ChC_mm", "REAL", "0.0", "Transfer bar X-axis servo motor encoder C [mm]"),

    # TMR Triad 5: Transfer Feeder Bar Z-Axis Lift Position (A/B/C) [mm]
    ("rTransZPos_ChA_mm", "REAL", "0.0", "Transfer bar Z-axis left lift scale A [mm]"),
    ("rTransZPos_ChB_mm", "REAL", "0.0", "Transfer bar Z-axis right lift scale B [mm]"),
    ("rTransZPos_ChC_mm", "REAL", "0.0", "Transfer bar Z-axis servo motor encoder C [mm]"),

    # TMR Triad 6: Main Hydraulic Power Unit & Counterbalance Pressure (A/B/C) [bar]
    ("rHydSysPress_ChA_bar", "REAL", "210.0", "Hydraulic overload & clamp system pressure A [bar]"),
    ("rHydSysPress_ChB_bar", "REAL", "210.0", "Hydraulic overload & clamp system pressure B [bar]"),
    ("rHydSysPress_ChC_bar", "REAL", "210.0", "Hydraulic overload & clamp system pressure C [bar]"),

    # 4-Corner Upright Strain Gauge Tonnage Bridges (Each corner has 3 redundant bridges = 12 channels) [kN]
    ("rLoadFL_ChA_kN", "REAL", "0.0", "Front-Left upright strain gauge bridge A [kN]"),
    ("rLoadFL_ChB_kN", "REAL", "0.0", "Front-Left upright strain gauge bridge B [kN]"),
    ("rLoadFL_ChC_kN", "REAL", "0.0", "Front-Left upright strain gauge bridge C [kN]"),
    ("rLoadFR_ChA_kN", "REAL", "0.0", "Front-Right upright strain gauge bridge A [kN]"),
    ("rLoadFR_ChB_kN", "REAL", "0.0", "Front-Right upright strain gauge bridge B [kN]"),
    ("rLoadFR_ChC_kN", "REAL", "0.0", "Front-Right upright strain gauge bridge C [kN]"),
    ("rLoadRL_ChA_kN", "REAL", "0.0", "Rear-Left upright strain gauge bridge A [kN]"),
    ("rLoadRL_ChB_kN", "REAL", "0.0", "Rear-Left upright strain gauge bridge B [kN]"),
    ("rLoadRL_ChC_kN", "REAL", "0.0", "Rear-Left upright strain gauge bridge C [kN]"),
    ("rLoadRR_ChA_kN", "REAL", "0.0", "Rear-Right upright strain gauge bridge A [kN]"),
    ("rLoadRR_ChB_kN", "REAL", "0.0", "Rear-Right upright strain gauge bridge B [kN]"),
    ("rLoadRR_ChC_kN", "REAL", "0.0", "Rear-Right upright strain gauge bridge C [kN]"),

    # Additional Physical Process & Drive Feedback Sensors
    ("rSlideVel_mm_s", "REAL", "0.0", "Measured slide vertical velocity [mm/s]"),
    ("rMainServoTorque_Pct", "REAL", "0.0", "Main AC servo motor drive feedback torque [%]"),
    ("rMainServoDCBus_V", "REAL", "680.0", "Active front-end regenerative DC-bus voltage [V]"),
    ("rMainMotorTemp_degC", "REAL", "58.0", "Main eccentric servo stator winding temperature [deg C]"),
    ("rCushPos_mm", "REAL", "0.0", "Die cushion platen vertical displacement [mm]"),
    ("rCushN2Press_bar", "REAL", "85.0", "Die cushion nitrogen accumulator pre-charge pressure [bar]"),
    ("rTransYPos_mm", "REAL", "0.0", "Transfer bar Y-axis clamp/unclamp position [mm]"),
    ("rTransXFollowingErr_mm", "REAL", "0.0", "Transfer X-axis left-right rail synchronization error [mm]"),
    ("rTransZFollowingErr_mm", "REAL", "0.0", "Transfer Z-axis left-right rail synchronization error [mm]"),
    ("rCrownTemp_degC", "REAL", "32.0", "Press crown tie-rod thermal reference temperature [deg C]"),
    ("rEccBearingTemp_degC", "REAL", "46.0", "Main eccentric bronze bushing oil film temperature [deg C]"),
    ("rGearboxLubePress_bar", "REAL", "4.8", "Main planetary/helical gearbox lubrication pressure [bar]"),
    ("rCounterbalPress_bar", "REAL", "6.2", "Pneumatic slide counterbalance cylinder pressure [bar]"),
    ("rDieLubeFlow_L_min", "REAL", "1.4", "Blank & die-cavity electrostatic oil spray flow [L/min]"),
    ("rDoubleBlankThick_mm", "REAL", "1.2", "Laser/inductive double-blank detector sheet thickness [mm]"),

    # 5-Station Die Part-Presence & Tooling Sensors
    ("bStn1PartPresent", "BOOL", "TRUE", "Station 1 (Deep Draw) part-in-die optical sensor"),
    ("bStn2PartPresent", "BOOL", "TRUE", "Station 2 (Trim & Pierce) part-in-die sensor"),
    ("bStn3PartPresent", "BOOL", "TRUE", "Station 3 (Flange & Form) part-in-die sensor"),
    ("bStn4PartPresent", "BOOL", "TRUE", "Station 4 (Cam Restrike) part-in-die sensor"),
    ("bStn5PartPresent", "BOOL", "TRUE", "Station 5 (Final Calibration & Exit) part-in-die sensor"),
    ("bTransferGripClosed", "BOOL", "FALSE", "Transfer gripper vacuum/finger closed confirmation"),

    # ISO 13849-1 Category 4 PL e Dual-Channel Safety Inputs
    ("bSafetyEStop_ChA", "BOOL", "TRUE", "Master E-Stop safety relay loop Channel A (1=Healthy)"),
    ("bSafetyEStop_ChB", "BOOL", "TRUE", "Master E-Stop safety relay loop Channel B (1=Healthy)"),
    ("bLightCurtainFront_ChA", "BOOL", "TRUE", "Front Type 4 AOPD light curtain Channel A (1=Clear)"),
    ("bLightCurtainFront_ChB", "BOOL", "TRUE", "Front Type 4 AOPD light curtain Channel B (1=Clear)"),
    ("bLightCurtainRear_ChA", "BOOL", "TRUE", "Rear Type 4 AOPD light curtain Channel A (1=Clear)"),
    ("bLightCurtainRear_ChB", "BOOL", "TRUE", "Rear Type 4 AOPD light curtain Channel B (1=Clear)"),
    ("bSafetyGateDoors_ChA", "BOOL", "TRUE", "Die area guard doors interlock Channel A (1=ClosedLocked)"),
    ("bSafetyGateDoors_ChB", "BOOL", "TRUE", "Die area guard doors interlock Channel B (1=ClosedLocked)"),
    ("bDualValveFbk_ChA", "BOOL", "TRUE", "Dual clutch/brake safety valve dynamic spool feedback A"),
    ("bDualValveFbk_ChB", "BOOL", "TRUE", "Dual clutch/brake safety valve dynamic spool feedback B"),
    ("bWedgeLockRetract_ChA", "BOOL", "TRUE", "Mechanical locking wedge blocks fully retracted A"),
    ("bWedgeLockRetract_ChB", "BOOL", "TRUE", "Mechanical locking wedge blocks fully retracted B"),
    ("bBolsterClamped_ChA", "BOOL", "TRUE", "Moving bolster hydraulic clamps locked Channel A"),
    ("bBolsterClamped_ChB", "BOOL", "TRUE", "Moving bolster hydraulic clamps locked Channel B"),
    ("bSafetyResetPulse", "BOOL", "FALSE", "Dedicated blue safety reset button rising edge"),
]

# ---------------------------------------------------------------------------
# 2. OUTPUT SIGNALS (Minimum 20 -> We define 48 strongly typed physical outputs)
# ---------------------------------------------------------------------------
VAR_OUTPUTS = [
    ("iPackMLState", "INT", "0", "Active OMAC PackML state code (0..17)"),
    ("iPackMLMode", "INT", "1", "Active PackML operating mode (1..5)"),
    ("iSubPhaseStep", "INT", "0", "Active production sub-phase step inside EXECUTE (0..999)"),
    ("bReadyForAuto", "BOOL", "FALSE", "Press & transfer line ready for automatic cycling"),
    ("bCycleRunning", "BOOL", "FALSE", "Press currently executing production strokes"),
    ("bAtTopDeadCenter", "BOOL", "FALSE", "Slide positioned within TDC stop window [+/- 1.5 deg]"),
    ("bAtBottomDeadCenter", "BOOL", "FALSE", "Slide passing BDC forming zone [178.0..182.0 deg]"),

    # Servo & Hydraulic Actuator Commands (MPC + Cam Outputs)
    ("rCmdMainServoTorque_Pct", "REAL", "0.0", "Commanded main eccentric AC servo motor torque [%]"),
    ("rCmdMainServoSpeed_deg_s", "REAL", "0.0", "Commanded main eccentric cam angular velocity [deg/s]"),
    ("rCmdCushionValve_Pct", "REAL", "0.0", "Commanded hydro-pneumatic die cushion proportional valve [%]"),
    ("rCmdTransferXVel_mm_s", "REAL", "0.0", "Commanded transfer feeder bar X-axis cam velocity [mm/s]"),
    ("rCmdTransferYPos_mm", "REAL", "0.0", "Commanded transfer feeder bar Y-axis clamp position [mm]"),
    ("rCmdTransferZVel_mm_s", "REAL", "0.0", "Commanded transfer feeder bar Z-axis lift velocity [mm/s]"),
    ("rCmdDieLubeDuty_Pct", "REAL", "0.0", "Commanded electrostatic die lubrication pulse duty [%]"),
    ("rCmdCrownCoolValve_Pct", "REAL", "0.0", "Commanded press crown thermal cooling valve [%]"),
    ("rCmdCounterbalTrim_bar", "REAL", "6.2", "Commanded pneumatic counterbalance pressure regulator [bar]"),

    # Voted Physical Process Measurements & Tonnage Diagnostics
    ("rVotedSlidePos_mm", "REAL", "0.0", "2oo3 TMR voted slide vertical position [mm]"),
    ("rVotedCrankAngle_deg", "REAL", "0.0", "2oo3 TMR voted main crank angle [deg]"),
    ("rVotedCushionPress_bar", "REAL", "0.0", "2oo3 TMR voted die cushion pressure [bar]"),
    ("rVotedTransXPos_mm", "REAL", "0.0", "2oo3 TMR voted transfer X-axis position [mm]"),
    ("rVotedTransZPos_mm", "REAL", "0.0", "2oo3 TMR voted transfer Z-axis position [mm]"),
    ("rVotedHydSysPress_bar", "REAL", "0.0", "2oo3 TMR voted hydraulic system pressure [bar]"),
    ("rTotalTonnage_kN", "REAL", "0.0", "Total 4-corner voted forming tonnage [kN]"),
    ("rCornerLoadFL_kN", "REAL", "0.0", "2oo3 voted Front-Left corner upright load [kN]"),
    ("rCornerLoadFR_kN", "REAL", "0.0", "2oo3 voted Front-Right corner upright load [kN]"),
    ("rCornerLoadRL_kN", "REAL", "0.0", "2oo3 voted Rear-Left corner upright load [kN]"),
    ("rCornerLoadRR_kN", "REAL", "0.0", "2oo3 voted Rear-Right corner upright load [kN]"),
    ("rEccentricMomentX_kNm", "REAL", "0.0", "Left-Right off-center eccentric bending moment [kNm]"),
    ("rEccentricMomentY_kNm", "REAL", "0.0", "Front-Rear off-center eccentric bending moment [kNm]"),
    ("rActualCushionForce_kN", "REAL", "0.0", "Calculated net die cushion blank-holder force [kN]"),
    ("rTransSyncErrorMax_mm", "REAL", "0.0", "Peak left/right transfer bar synchronization lag [mm]"),
    ("rThermalDriftComp_mm", "REAL", "0.0", "Active BDC thermal stretch compensation offset [mm]"),

    # MPC, Observer & Energy Diagnostics
    ("rMPCOptimalCost", "REAL", "0.0", "Receding-horizon MPC quadratic cost function value [-]"),
    ("rObserverResidualNorm", "REAL", "0.0", "State-space Luenberger observer L2 innovation norm [-]"),
    ("rRegenEnergyPerStroke_kJ", "REAL", "0.0", "Kinetic energy recovered to DC-bus per deceleration [kJ]"),
    ("rActualStrokeRate_spm", "REAL", "0.0", "Measured production throughput rate [spm]"),

    # Safety Instrumented Outputs (Cat 4 / PL e)
    ("bSafetyPermissiveOK", "BOOL", "FALSE", "Master Cat 4 PL e safety permissive status"),
    ("bCmdDualSafetyValveOut", "BOOL", "FALSE", "Energize dual clutch/brake safety valves"),
    ("bCmdWedgeLockEngage", "BOOL", "FALSE", "Engage mechanical ram locking wedge blocks"),
    ("bCmdSafeTorqueOff", "BOOL", "FALSE", "Activate hardware Safe Torque Off (STO) on servo drives"),
    ("bCmdSafeLimitedSpeed", "BOOL", "FALSE", "Activate Safe Limited Speed (SLS <= 10 spm)"),
    ("bSafetyTripLatched", "BOOL", "FALSE", "Latched Category 4 safety trip requiring dual reset"),

    # Alarms, SPC & 32-Bit Telemetry Words
    ("bAlarmActive", "BOOL", "FALSE", "At least one unacknowledged or active ISA-18.2 alarm"),
    ("bCriticalTripAlarm", "BOOL", "FALSE", "Priority 1 critical process trip alarm active"),
    ("iFirstOutAlarmID", "INT", "0", "ISA-18.2 first-out alarm identifier (0=None)"),
    ("rSPC_TonnageCpk", "REAL", "1.67", "Rolling 50-stroke process capability index Cpk for tonnage [-]"),
    ("rSPC_BDCPosCpk", "REAL", "1.67", "Rolling 50-stroke process capability index Cpk for BDC [mm]"),
    ("dwTelemetryWord0", "DWORD", "0", "32-bit bit-packed PackML, Mode, Safety & Drive Status"),
    ("dwTelemetryWord1", "DWORD", "0", "32-bit bit-packed 2oo3 TMR Triad Health & Degradation Flags"),
    ("dwTelemetryWord2", "DWORD", "0", "32-bit bit-packed ISA-18.2 High-Priority Alarms (0..31)"),
    ("dwTelemetryWord3", "DWORD", "0", "32-bit bit-packed ISA-18.2 Medium/Low Alarms & SPC Flags"),
    ("dwTelemetryWord4", "DWORD", "0", "32-bit bit-packed 5-Station Die Part Tracking & Transfer Sync"),
    ("dwTelemetryWord5", "DWORD", "0", "32-bit bit-packed OEE Stroke Counter & Regen Energy Telemetry"),
]

# ---------------------------------------------------------------------------
# 3. 2oo3 TMR SENSOR TRIADS (6 System Triads + 4 Corner Strain Triads = 10 Triads)
# ---------------------------------------------------------------------------
TMR_TRIADS = [
    {
        "name": "SlidePos",
        "desc": "Main Slide Vertical Linear Position",
        "unit": "mm",
        "chA": "rSlidePos_ChA_mm",
        "chB": "rSlidePos_ChB_mm",
        "chC": "rSlidePos_ChC_mm",
        "out": "rVotedSlidePos_mm",
        "min_val": -5.0,
        "max_val": 825.0,
        "disc_tol": 0.25,
        "disc_time_ms": 20.0,
        "fallback": 0.0,
    },
    {
        "name": "CrankAngle",
        "desc": "Main Eccentric Crank Resolver Angle",
        "unit": "deg",
        "chA": "rCrankAngle_ChA_deg",
        "chB": "rCrankAngle_ChB_deg",
        "chC": "rCrankAngle_ChC_deg",
        "out": "rVotedCrankAngle_deg",
        "min_val": 0.0,
        "max_val": 360.0,
        "disc_tol": 0.50,
        "disc_time_ms": 16.0,
        "fallback": 0.0,
    },
    {
        "name": "CushPress",
        "desc": "Die Cushion Hydraulic Cylinder Pressure",
        "unit": "bar",
        "chA": "rCushPress_ChA_bar",
        "chB": "rCushPress_ChB_bar",
        "chC": "rCushPress_ChC_bar",
        "out": "rVotedCushionPress_bar",
        "min_val": 0.0,
        "max_val": 320.0,
        "disc_tol": 4.5,
        "disc_time_ms": 30.0,
        "fallback": 0.0,
    },
    {
        "name": "TransX",
        "desc": "Transfer Feeder Bar X-Axis Advance Position",
        "unit": "mm",
        "chA": "rTransXPos_ChA_mm",
        "chB": "rTransXPos_ChB_mm",
        "chC": "rTransXPos_ChC_mm",
        "out": "rVotedTransXPos_mm",
        "min_val": -50.0,
        "max_val": 1250.0,
        "disc_tol": 0.10,
        "disc_time_ms": 12.0,
        "fallback": 0.0,
    },
    {
        "name": "TransZ",
        "desc": "Transfer Feeder Bar Z-Axis Lift Position",
        "unit": "mm",
        "chA": "rTransZPos_ChA_mm",
        "chB": "rTransZPos_ChB_mm",
        "chC": "rTransZPos_ChC_mm",
        "out": "rVotedTransZPos_mm",
        "min_val": -10.0,
        "max_val": 250.0,
        "disc_tol": 0.10,
        "disc_time_ms": 12.0,
        "fallback": 0.0,
    },
    {
        "name": "HydSys",
        "desc": "Hydraulic Overload & Clamp System Pressure",
        "unit": "bar",
        "chA": "rHydSysPress_ChA_bar",
        "chB": "rHydSysPress_ChB_bar",
        "chC": "rHydSysPress_ChC_bar",
        "out": "rVotedHydSysPress_bar",
        "min_val": 10.0,
        "max_val": 350.0,
        "disc_tol": 6.0,
        "disc_time_ms": 40.0,
        "fallback": 210.0,
    },
    {
        "name": "CornerFL",
        "desc": "Front-Left Upright Strain Bridge Load",
        "unit": "kN",
        "chA": "rLoadFL_ChA_kN",
        "chB": "rLoadFL_ChB_kN",
        "chC": "rLoadFL_ChC_kN",
        "out": "rCornerLoadFL_kN",
        "min_val": -100.0,
        "max_val": 8500.0,
        "disc_tol": 120.0,
        "disc_time_ms": 10.0,
        "fallback": 0.0,
    },
    {
        "name": "CornerFR",
        "desc": "Front-Right Upright Strain Bridge Load",
        "unit": "kN",
        "chA": "rLoadFR_ChA_kN",
        "chB": "rLoadFR_ChB_kN",
        "chC": "rLoadFR_ChC_kN",
        "out": "rCornerLoadFR_kN",
        "min_val": -100.0,
        "max_val": 8500.0,
        "disc_tol": 120.0,
        "disc_time_ms": 10.0,
        "fallback": 0.0,
    },
    {
        "name": "CornerRL",
        "desc": "Rear-Left Upright Strain Bridge Load",
        "unit": "kN",
        "chA": "rLoadRL_ChA_kN",
        "chB": "rLoadRL_ChB_kN",
        "chC": "rLoadRL_ChC_kN",
        "out": "rCornerLoadRL_kN",
        "min_val": -100.0,
        "max_val": 8500.0,
        "disc_tol": 120.0,
        "disc_time_ms": 10.0,
        "fallback": 0.0,
    },
    {
        "name": "CornerRR",
        "desc": "Rear-Right Upright Strain Bridge Load",
        "unit": "kN",
        "chA": "rLoadRR_ChA_kN",
        "chB": "rLoadRR_ChB_kN",
        "chC": "rLoadRR_ChC_kN",
        "out": "rCornerLoadRR_kN",
        "min_val": -100.0,
        "max_val": 8500.0,
        "disc_tol": 120.0,
        "disc_time_ms": 10.0,
        "fallback": 0.0,
    },
]

# ---------------------------------------------------------------------------
# 4. 8x8 STATE-SPACE MATRICES (Ts = 0.002 s, Physically Scaled Cyber-Physical Model)
# States:
#   x1: Slide Vertical Position Deviation [mm]
#   x2: Slide Vertical Velocity [mm/s]
#   x3: Eccentric Drive Torque State [%]
#   x4: Die Cushion Platen Position [mm]
#   x5: Die Cushion Hydraulic Pressure [bar]
#   x6: Transfer Bar X-Axis Sync Lag [mm]
#   x7: Transfer Bar Z-Axis Sync Lag [mm]
#   x8: Crown Thermal Strain / Stretch [mm]
# ---------------------------------------------------------------------------
A_MAT = [
    [0.9985, 0.0020, 0.0004, 0.0000, -0.0001, 0.0000, 0.0000, 0.0002],
    [-0.0420, 0.9650, 0.1850, 0.0012, -0.0180, 0.0000, 0.0000, -0.0005],
    [-0.0015, -0.0120, 0.9120, 0.0000, 0.0045, 0.0000, 0.0000, 0.0000],
    [0.0018, 0.0015, 0.0000, 0.9960, 0.0032, 0.0000, 0.0000, 0.0000],
    [-0.0250, -0.0850, 0.0000, -0.0450, 0.9420, 0.0000, 0.0000, 0.0001],
    [0.0000, 0.0003, 0.0001, 0.0000, 0.0000, 0.8850, 0.0015, 0.0000],
    [0.0002, 0.0004, 0.0000, 0.0000, 0.0000, 0.0012, 0.8920, 0.0000],
    [0.0001, 0.0000, 0.0003, 0.0000, 0.0000, 0.0000, 0.0000, 0.9994],
]

B_MAT = [
    [0.0003, -0.0001, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0001],
    [0.2400, -0.0150, 0.0000, 0.0000, 0.0000, -0.0020, 0.0000, 0.0120],
    [0.0880, 0.0010, 0.0000, 0.0000, 0.0000, -0.0005, 0.0000, 0.0000],
    [0.0000, 0.0140, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.4200, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0002, 0.0000, 0.0650, 0.0012, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0001, 0.0000, 0.0008, 0.0005, 0.0720, 0.0000, 0.0000, 0.0000],
    [0.0002, 0.0001, 0.0000, 0.0000, 0.0000, -0.0001, -0.0008, 0.0000],
]

C_MAT = [
    [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000],
    [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [18.500, 0.2500, 145.00, 0.0000, 2.4000, 0.0000, 0.0000, 12.000],
    [0.0000, 0.0000, 0.0000, 0.4500, 2.8570, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
    [0.0000, 0.0000, 0.0200, 0.0000, 0.0050, 0.0000, 0.0000, 45.000],
]

D_MAT = [
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [1.2500, 0.1500, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0300, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0020, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0020, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0050, 0.0000],
]

L_MAT = [
    [0.2400, 0.0010, 0.0005, 0.0000, 0.0000, 0.0000, 0.0000, -0.0050],
    [0.0800, 0.3100, 0.0080, 0.0000, -0.0020, 0.0000, 0.0000, 0.0000],
    [0.0050, 0.0150, 0.0045, 0.0000, 0.0010, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.2200, 0.0080, 0.0000, 0.0000, 0.0000],
    [0.0000, -0.0020, 0.0010, 0.0350, 0.2800, 0.0000, 0.0000, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.3400, 0.0020, 0.0000],
    [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0020, 0.3400, 0.0000],
    [0.0020, 0.0000, 0.0001, 0.0000, 0.0000, 0.0000, 0.0000, 0.0150],
]

# MPC Cost Weights (Q: 8 state weights, P: 8 terminal weights, R: 8 input weights, S: 8 slew weights)
Q_DIAG = [180.0, 22.0, 15.0, 85.0, 48.0, 650.0, 650.0, 40.0]
P_DIAG = [360.0, 45.0, 30.0, 170.0, 96.0, 1300.0, 1300.0, 80.0]
R_DIAG = [0.85, 0.65, 0.45, 0.50, 0.45, 0.20, 0.15, 0.25]
S_DIAG = [2.40, 1.80, 1.20, 1.20, 1.20, 0.30, 0.25, 0.40]

U_MIN = [-120.0, -100.0, -100.0, -100.0, -100.0, 0.0, 0.0, 4.0]
U_MAX = [120.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 8.5]
DU_MAX = [18.0, 15.0, 22.0, 20.0, 22.0, 10.0, 8.0, 0.25]

# ---------------------------------------------------------------------------
# 5. ISA-18.2 PROCESS ALARMS (32 Alarms with HH/H/L/LL, Hysteresis, Debounce)
# ---------------------------------------------------------------------------
# Priority: 1=Emergency/Critical, 2=High, 3=Medium, 4=Advisory
ISA_ALARMS = [
    {"id": 101, "tag": "ALM_TOTAL_TONNAGE_HH", "var": "rTotalTonnage_kN", "dir": "HIGH", "sp": 25500.0, "hyst": 350.0, "delay_ms": 8.0, "prio": 1, "unit": "kN", "desc": "Total 4-corner forming tonnage exceeds 102 pct rated 25000 kN"},
    {"id": 102, "tag": "ALM_TOTAL_TONNAGE_H", "var": "rTotalTonnage_kN", "dir": "HIGH", "sp": 24000.0, "hyst": 300.0, "delay_ms": 20.0, "prio": 2, "unit": "kN", "desc": "Total 4-corner forming tonnage high warning (> 24000 kN)"},
    {"id": 103, "tag": "ALM_CORNER_FL_HH", "var": "rCornerLoadFL_kN", "dir": "HIGH", "sp": 7500.0, "hyst": 150.0, "delay_ms": 8.0, "prio": 1, "unit": "kN", "desc": "Front-Left upright corner overload (> 7500 kN)"},
    {"id": 104, "tag": "ALM_CORNER_FR_HH", "var": "rCornerLoadFR_kN", "dir": "HIGH", "sp": 7500.0, "hyst": 150.0, "delay_ms": 8.0, "prio": 1, "unit": "kN", "desc": "Front-Right upright corner overload (> 7500 kN)"},
    {"id": 105, "tag": "ALM_CORNER_RL_HH", "var": "rCornerLoadRL_kN", "dir": "HIGH", "sp": 7500.0, "hyst": 150.0, "delay_ms": 8.0, "prio": 1, "unit": "kN", "desc": "Rear-Left upright corner overload (> 7500 kN)"},
    {"id": 106, "tag": "ALM_CORNER_RR_HH", "var": "rCornerLoadRR_kN", "dir": "HIGH", "sp": 7500.0, "hyst": 150.0, "delay_ms": 8.0, "prio": 1, "unit": "kN", "desc": "Rear-Right upright corner overload (> 7500 kN)"},
    {"id": 107, "tag": "ALM_ECC_MOMENT_X_HH", "var": "rAbsEccMomentX_kNm", "dir": "HIGH", "sp": 3200.0, "hyst": 120.0, "delay_ms": 12.0, "prio": 1, "unit": "kNm", "desc": "Left-Right eccentric off-center moment critical"},
    {"id": 108, "tag": "ALM_ECC_MOMENT_Y_HH", "var": "rAbsEccMomentY_kNm", "dir": "HIGH", "sp": 2800.0, "hyst": 100.0, "delay_ms": 12.0, "prio": 1, "unit": "kNm", "desc": "Front-Rear eccentric off-center moment critical"},
    {"id": 109, "tag": "ALM_CUSH_PRESS_HH", "var": "rVotedCushionPress_bar", "dir": "HIGH", "sp": 275.0, "hyst": 8.0, "delay_ms": 20.0, "prio": 1, "unit": "bar", "desc": "Die cushion hydraulic pressure critical overpressure"},
    {"id": 110, "tag": "ALM_CUSH_PRESS_LL", "var": "rVotedCushionPress_bar", "dir": "LOW", "sp": 18.0, "hyst": 4.0, "delay_ms": 100.0, "prio": 2, "unit": "bar", "desc": "Die cushion hydraulic pressure low loss of preload"},
    {"id": 111, "tag": "ALM_CUSH_N2_L", "var": "rCushN2Press_bar", "dir": "LOW", "sp": 68.0, "hyst": 3.0, "delay_ms": 500.0, "prio": 3, "unit": "bar", "desc": "Die cushion N2 accumulator bladder precharge low"},
    {"id": 112, "tag": "ALM_CUSH_N2_H", "var": "rCushN2Press_bar", "dir": "HIGH", "sp": 115.0, "hyst": 3.0, "delay_ms": 500.0, "prio": 3, "unit": "bar", "desc": "Die cushion N2 accumulator pressure high"},
    {"id": 113, "tag": "ALM_TRANS_X_SYNC_HH", "var": "rAbsTransXErr_mm", "dir": "HIGH", "sp": 0.10, "hyst": 0.02, "delay_ms": 6.0, "prio": 1, "unit": "mm", "desc": "Transfer bar X-axis rail synchronization error > 0.10 mm"},
    {"id": 114, "tag": "ALM_TRANS_X_SYNC_H", "var": "rAbsTransXErr_mm", "dir": "HIGH", "sp": 0.075, "hyst": 0.015, "delay_ms": 12.0, "prio": 2, "unit": "mm", "desc": "Transfer bar X-axis rail synchronization warning > 0.075 mm"},
    {"id": 115, "tag": "ALM_TRANS_Z_SYNC_HH", "var": "rAbsTransZErr_mm", "dir": "HIGH", "sp": 0.10, "hyst": 0.02, "delay_ms": 6.0, "prio": 1, "unit": "mm", "desc": "Transfer bar Z-axis lift synchronization error > 0.10 mm"},
    {"id": 116, "tag": "ALM_TRANS_Z_SYNC_H", "var": "rAbsTransZErr_mm", "dir": "HIGH", "sp": 0.075, "hyst": 0.015, "delay_ms": 12.0, "prio": 2, "unit": "mm", "desc": "Transfer bar Z-axis lift synchronization warning > 0.075 mm"},
    {"id": 117, "tag": "ALM_HYD_SYS_LL", "var": "rVotedHydSysPress_bar", "dir": "LOW", "sp": 175.0, "hyst": 8.0, "delay_ms": 50.0, "prio": 1, "unit": "bar", "desc": "Hydraulic overload protection pressure critically low"},
    {"id": 118, "tag": "ALM_HYD_SYS_HH", "var": "rVotedHydSysPress_bar", "dir": "HIGH", "sp": 265.0, "hyst": 8.0, "delay_ms": 50.0, "prio": 2, "unit": "bar", "desc": "Hydraulic system relief pressure exceeded"},
    {"id": 119, "tag": "ALM_SERVO_TORQUE_HH", "var": "rAbsServoTorque_Pct", "dir": "HIGH", "sp": 115.0, "hyst": 5.0, "delay_ms": 100.0, "prio": 2, "unit": "%", "desc": "Main eccentric servo drive peak torque saturation"},
    {"id": 120, "tag": "ALM_DC_BUS_HH", "var": "rMainServoDCBus_V", "dir": "HIGH", "sp": 790.0, "hyst": 18.0, "delay_ms": 20.0, "prio": 1, "unit": "V", "desc": "Servo regenerative DC-bus overvoltage"},
    {"id": 121, "tag": "ALM_DC_BUS_LL", "var": "rMainServoDCBus_V", "dir": "LOW", "sp": 540.0, "hyst": 18.0, "delay_ms": 20.0, "prio": 1, "unit": "V", "desc": "Servo DC-bus undervoltage brownout"},
    {"id": 122, "tag": "ALM_MOTOR_TEMP_HH", "var": "rMainMotorTemp_degC", "dir": "HIGH", "sp": 125.0, "hyst": 5.0, "delay_ms": 1000.0, "prio": 1, "unit": "deg C", "desc": "Main servo stator winding overtemperature trip"},
    {"id": 123, "tag": "ALM_MOTOR_TEMP_H", "var": "rMainMotorTemp_degC", "dir": "HIGH", "sp": 105.0, "hyst": 5.0, "delay_ms": 1000.0, "prio": 3, "unit": "deg C", "desc": "Main servo stator winding temperature high warning"},
    {"id": 124, "tag": "ALM_ECC_BRG_TEMP_HH", "var": "rEccBearingTemp_degC", "dir": "HIGH", "sp": 78.0, "hyst": 3.0, "delay_ms": 500.0, "prio": 1, "unit": "deg C", "desc": "Eccentric bronze bushing oil film thermal seizure risk"},
    {"id": 125, "tag": "ALM_GEAR_LUBE_LL", "var": "rGearboxLubePress_bar", "dir": "LOW", "sp": 2.2, "hyst": 0.3, "delay_ms": 200.0, "prio": 1, "unit": "bar", "desc": "Main helical gearbox lubrication pressure failure"},
    {"id": 126, "tag": "ALM_COUNTERBAL_LL", "var": "rCounterbalPress_bar", "dir": "LOW", "sp": 4.2, "hyst": 0.4, "delay_ms": 250.0, "prio": 2, "unit": "bar", "desc": "Pneumatic slide counterbalance pressure low"},
    {"id": 127, "tag": "ALM_COUNTERBAL_HH", "var": "rCounterbalPress_bar", "dir": "HIGH", "sp": 8.2, "hyst": 0.4, "delay_ms": 250.0, "prio": 3, "unit": "bar", "desc": "Pneumatic slide counterbalance pressure high"},
    {"id": 128, "tag": "ALM_DIE_LUBE_L", "var": "rDieLubeFlow_L_min", "dir": "LOW", "sp": 0.35, "hyst": 0.1, "delay_ms": 1000.0, "prio": 3, "unit": "L/min", "desc": "Electrostatic blank lubrication oil flow low"},
    {"id": 129, "tag": "ALM_DOUBLE_BLANK_HH", "var": "rDoubleBlankThick_mm", "dir": "HIGH", "sp": 1.65, "hyst": 0.05, "delay_ms": 4.0, "prio": 1, "unit": "mm", "desc": "Double-blank sheet stack detected at feeder infeed"},
    {"id": 130, "tag": "ALM_CROWN_TEMP_H", "var": "rCrownTemp_degC", "dir": "HIGH", "sp": 48.0, "hyst": 2.0, "delay_ms": 2000.0, "prio": 4, "unit": "deg C", "desc": "Press crown thermal growth exceeds compensation envelope"},
    {"id": 131, "tag": "ALM_SPC_TONNAGE_CPK_L", "var": "rSPC_TonnageCpk", "dir": "LOW", "sp": 1.33, "hyst": 0.08, "delay_ms": 100.0, "prio": 3, "unit": "-", "desc": "50-stroke forming tonnage Cpk degraded below 1.33"},
    {"id": 132, "tag": "ALM_SPC_BDC_CPK_L", "var": "rSPC_BDCPosCpk", "dir": "LOW", "sp": 1.33, "hyst": 0.08, "delay_ms": 100.0, "prio": 3, "unit": "-", "desc": "50-stroke BDC repeatability Cpk degraded below 1.33"},
]
