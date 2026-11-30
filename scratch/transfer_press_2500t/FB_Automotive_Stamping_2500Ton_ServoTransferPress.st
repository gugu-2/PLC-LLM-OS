FUNCTION_BLOCK FB_Automotive_Stamping_2500Ton_ServoTransferPress
(* ============================================================================================================ *)
(* LUMINA V7 CYBER-PHYSICAL AUTOMATION ARCHITECTURE — IEC 61131-3 STRUCTURED TEXT                              *)
(* DOMAIN        : Automotive & Commercial Vehicles — Heavy Body-In-White (BIW) Stamping Automation            *)
(* TARGET ASSET  : 2,500-Ton (25,000 kN) 5-Station Multi-Axis Mechanical Servo Transfer Stamping Press         *)
(* ARCHITECTURE  : 10x 2oo3 TMR Triads + 8x8 Discrete State-Space Observer + N=8 Unrolled PGD-MPC              *)
(*               : + 17-State OMAC PackML FSM + 32-Tag ANSI/ISA-18.2 Alarms + ISO 13849-1 Cat 4 / PL e SIS   *)
(*               : + Rolling 50-Stroke SPC (Cp/Cpk/Nelson Rules) & 32-Bit Industrial Telemetry Registers       *)
(* ============================================================================================================ *)

VAR_INPUT
    bEnable : BOOL := FALSE; (* Master PLC Function Block enable *)
    bCmdStartAuto : BOOL := FALSE; (* PackML START command for automatic production cycle *)
    bCmdStopCycle : BOOL := FALSE; (* PackML STOP command (controlled top-dead-center stop) *)
    bCmdHold : BOOL := FALSE; (* PackML HOLD command (dwell at safe cam angle) *)
    bCmdUnhold : BOOL := FALSE; (* PackML UNHOLD command (resume from HELD) *)
    bCmdReset : BOOL := FALSE; (* PackML RESET command (clear latched faults & transition to IDLE) *)
    bCmdAbort : BOOL := FALSE; (* PackML ABORT command (immediate Category 1 stop) *)
    bCmdClear : BOOL := FALSE; (* PackML CLEAR command (from ABORTED to STOPPED) *)
    bCmdSuspend : BOOL := FALSE; (* PackML SUSPEND command (upstream coil/blank starvation) *)
    bCmdUnsuspend : BOOL := FALSE; (* PackML UNSUSPEND command (upstream material ready) *)
    bCmdInchingForward : BOOL := FALSE; (* Manual setup inching forward command [<= 10 spm] *)
    bCmdInchingReverse : BOOL := FALSE; (* Manual setup inching reverse command [<= 10 spm] *)
    bCmdSingleStroke : BOOL := FALSE; (* Single-stroke tryout cycle trigger *)
    bCmdDieChangeMode : BOOL := FALSE; (* Automated quick die-change (QDC) sequence request *)
    bAckAllAlarms : BOOL := FALSE; (* HMI operator global alarm acknowledgment pulse *)
    iSelectedMode : INT := 1; (* Operating mode: 1=AutoCont, 2=SingleStroke, 3=Inching, 4=PendulumTryout, 5=DieChange *)
    iSelectedCamProfile : INT := 1; (* Active electronic cam curve ID (1=DeepDrawPendulum, 2=HighSpeedSync, 3=CoiningDwell, 4=SoftTouch) *)
    iActiveDieRecipeID : INT := 101; (* Active 5-station progressive/transfer die recipe number *)
    rTargetStrokeRate_spm : REAL := 28.0; (* Target production stroke rate [spm] (range 5.0..45.0) *)
    rTargetShutHeight_mm : REAL := 1150.0; (* Target die shut height at BDC [mm] *)
    rTargetCushionForce_kN : REAL := 400.0; (* Target hydro-pneumatic die cushion blank-holder force [kN] *)
    rTargetTransferPitchX_mm : REAL := 850.0; (* Target transfer feeder bar advance pitch [mm] *)
    rTargetTransferClampY_mm : REAL := 180.0; (* Target transfer gripper Y-axis clamp stroke [mm] *)
    rTargetTransferLiftZ_mm : REAL := 120.0; (* Target transfer bar Z-axis lift stroke [mm] *)
    rCycleTime_ms : REAL := 2.0; (* Deterministic PLC task scan cycle period [ms] *)
    rSlidePos_ChA_mm : REAL := 0.0; (* Slide position linear encoder Channel A [mm] (0=TDC, 800=BDC) *)
    rSlidePos_ChB_mm : REAL := 0.0; (* Slide position linear encoder Channel B [mm] (0=TDC, 800=BDC) *)
    rSlidePos_ChC_mm : REAL := 0.0; (* Slide position linear encoder Channel C [mm] (0=TDC, 800=BDC) *)
    rCrankAngle_ChA_deg : REAL := 0.0; (* Main eccentric crank angle resolver Channel A [deg] (0..360) *)
    rCrankAngle_ChB_deg : REAL := 0.0; (* Main eccentric crank angle resolver Channel B [deg] (0..360) *)
    rCrankAngle_ChC_deg : REAL := 0.0; (* Main eccentric crank angle resolver Channel C [deg] (0..360) *)
    rCushPress_ChA_bar : REAL := 120.0; (* Die cushion main cylinder pressure sensor A [bar] *)
    rCushPress_ChB_bar : REAL := 120.0; (* Die cushion main cylinder pressure sensor B [bar] *)
    rCushPress_ChC_bar : REAL := 120.0; (* Die cushion main cylinder pressure sensor C [bar] *)
    rTransXPos_ChA_mm : REAL := 0.0; (* Transfer bar X-axis left rail linear scale A [mm] *)
    rTransXPos_ChB_mm : REAL := 0.0; (* Transfer bar X-axis right rail linear scale B [mm] *)
    rTransXPos_ChC_mm : REAL := 0.0; (* Transfer bar X-axis servo motor encoder C [mm] *)
    rTransZPos_ChA_mm : REAL := 0.0; (* Transfer bar Z-axis left lift scale A [mm] *)
    rTransZPos_ChB_mm : REAL := 0.0; (* Transfer bar Z-axis right lift scale B [mm] *)
    rTransZPos_ChC_mm : REAL := 0.0; (* Transfer bar Z-axis servo motor encoder C [mm] *)
    rHydSysPress_ChA_bar : REAL := 210.0; (* Hydraulic overload & clamp system pressure A [bar] *)
    rHydSysPress_ChB_bar : REAL := 210.0; (* Hydraulic overload & clamp system pressure B [bar] *)
    rHydSysPress_ChC_bar : REAL := 210.0; (* Hydraulic overload & clamp system pressure C [bar] *)
    rLoadFL_ChA_kN : REAL := 0.0; (* Front-Left upright strain gauge bridge A [kN] *)
    rLoadFL_ChB_kN : REAL := 0.0; (* Front-Left upright strain gauge bridge B [kN] *)
    rLoadFL_ChC_kN : REAL := 0.0; (* Front-Left upright strain gauge bridge C [kN] *)
    rLoadFR_ChA_kN : REAL := 0.0; (* Front-Right upright strain gauge bridge A [kN] *)
    rLoadFR_ChB_kN : REAL := 0.0; (* Front-Right upright strain gauge bridge B [kN] *)
    rLoadFR_ChC_kN : REAL := 0.0; (* Front-Right upright strain gauge bridge C [kN] *)
    rLoadRL_ChA_kN : REAL := 0.0; (* Rear-Left upright strain gauge bridge A [kN] *)
    rLoadRL_ChB_kN : REAL := 0.0; (* Rear-Left upright strain gauge bridge B [kN] *)
    rLoadRL_ChC_kN : REAL := 0.0; (* Rear-Left upright strain gauge bridge C [kN] *)
    rLoadRR_ChA_kN : REAL := 0.0; (* Rear-Right upright strain gauge bridge A [kN] *)
    rLoadRR_ChB_kN : REAL := 0.0; (* Rear-Right upright strain gauge bridge B [kN] *)
    rLoadRR_ChC_kN : REAL := 0.0; (* Rear-Right upright strain gauge bridge C [kN] *)
    rSlideVel_mm_s : REAL := 0.0; (* Measured slide vertical velocity [mm/s] *)
    rMainServoTorque_Pct : REAL := 0.0; (* Main AC servo motor drive feedback torque [%] *)
    rMainServoDCBus_V : REAL := 680.0; (* Active front-end regenerative DC-bus voltage [V] *)
    rMainMotorTemp_degC : REAL := 58.0; (* Main eccentric servo stator winding temperature [deg C] *)
    rCushPos_mm : REAL := 0.0; (* Die cushion platen vertical displacement [mm] *)
    rCushN2Press_bar : REAL := 85.0; (* Die cushion nitrogen accumulator pre-charge pressure [bar] *)
    rTransYPos_mm : REAL := 0.0; (* Transfer bar Y-axis clamp/unclamp position [mm] *)
    rTransXFollowingErr_mm : REAL := 0.0; (* Transfer X-axis left-right rail synchronization error [mm] *)
    rTransZFollowingErr_mm : REAL := 0.0; (* Transfer Z-axis left-right rail synchronization error [mm] *)
    rCrownTemp_degC : REAL := 32.0; (* Press crown tie-rod thermal reference temperature [deg C] *)
    rEccBearingTemp_degC : REAL := 46.0; (* Main eccentric bronze bushing oil film temperature [deg C] *)
    rGearboxLubePress_bar : REAL := 4.8; (* Main planetary/helical gearbox lubrication pressure [bar] *)
    rCounterbalPress_bar : REAL := 6.2; (* Pneumatic slide counterbalance cylinder pressure [bar] *)
    rDieLubeFlow_L_min : REAL := 1.4; (* Blank & die-cavity electrostatic oil spray flow [L/min] *)
    rDoubleBlankThick_mm : REAL := 1.2; (* Laser/inductive double-blank detector sheet thickness [mm] *)
    bStn1PartPresent : BOOL := TRUE; (* Station 1 (Deep Draw) part-in-die optical sensor *)
    bStn2PartPresent : BOOL := TRUE; (* Station 2 (Trim & Pierce) part-in-die sensor *)
    bStn3PartPresent : BOOL := TRUE; (* Station 3 (Flange & Form) part-in-die sensor *)
    bStn4PartPresent : BOOL := TRUE; (* Station 4 (Cam Restrike) part-in-die sensor *)
    bStn5PartPresent : BOOL := TRUE; (* Station 5 (Final Calibration & Exit) part-in-die sensor *)
    bTransferGripClosed : BOOL := FALSE; (* Transfer gripper vacuum/finger closed confirmation *)
    bSafetyEStop_ChA : BOOL := TRUE; (* Master E-Stop safety relay loop Channel A (1=Healthy) *)
    bSafetyEStop_ChB : BOOL := TRUE; (* Master E-Stop safety relay loop Channel B (1=Healthy) *)
    bLightCurtainFront_ChA : BOOL := TRUE; (* Front Type 4 AOPD light curtain Channel A (1=Clear) *)
    bLightCurtainFront_ChB : BOOL := TRUE; (* Front Type 4 AOPD light curtain Channel B (1=Clear) *)
    bLightCurtainRear_ChA : BOOL := TRUE; (* Rear Type 4 AOPD light curtain Channel A (1=Clear) *)
    bLightCurtainRear_ChB : BOOL := TRUE; (* Rear Type 4 AOPD light curtain Channel B (1=Clear) *)
    bSafetyGateDoors_ChA : BOOL := TRUE; (* Die area guard doors interlock Channel A (1=ClosedLocked) *)
    bSafetyGateDoors_ChB : BOOL := TRUE; (* Die area guard doors interlock Channel B (1=ClosedLocked) *)
    bDualValveFbk_ChA : BOOL := TRUE; (* Dual clutch/brake safety valve dynamic spool feedback A *)
    bDualValveFbk_ChB : BOOL := TRUE; (* Dual clutch/brake safety valve dynamic spool feedback B *)
    bWedgeLockRetract_ChA : BOOL := TRUE; (* Mechanical locking wedge blocks fully retracted A *)
    bWedgeLockRetract_ChB : BOOL := TRUE; (* Mechanical locking wedge blocks fully retracted B *)
    bBolsterClamped_ChA : BOOL := TRUE; (* Moving bolster hydraulic clamps locked Channel A *)
    bBolsterClamped_ChB : BOOL := TRUE; (* Moving bolster hydraulic clamps locked Channel B *)
    bSafetyResetPulse : BOOL := FALSE; (* Dedicated blue safety reset button rising edge *)
END_VAR

VAR_OUTPUT
    iPackMLState : INT := 0; (* Active OMAC PackML state code (0..17) *)
    iPackMLMode : INT := 1; (* Active PackML operating mode (1..5) *)
    iSubPhaseStep : INT := 0; (* Active production sub-phase step inside EXECUTE (0..999) *)
    bReadyForAuto : BOOL := FALSE; (* Press & transfer line ready for automatic cycling *)
    bCycleRunning : BOOL := FALSE; (* Press currently executing production strokes *)
    bAtTopDeadCenter : BOOL := FALSE; (* Slide positioned within TDC stop window [+/- 1.5 deg] *)
    bAtBottomDeadCenter : BOOL := FALSE; (* Slide passing BDC forming zone [178.0..182.0 deg] *)
    rCmdMainServoTorque_Pct : REAL := 0.0; (* Commanded main eccentric AC servo motor torque [%] *)
    rCmdMainServoSpeed_deg_s : REAL := 0.0; (* Commanded main eccentric cam angular velocity [deg/s] *)
    rCmdCushionValve_Pct : REAL := 0.0; (* Commanded hydro-pneumatic die cushion proportional valve [%] *)
    rCmdTransferXVel_mm_s : REAL := 0.0; (* Commanded transfer feeder bar X-axis cam velocity [mm/s] *)
    rCmdTransferYPos_mm : REAL := 0.0; (* Commanded transfer feeder bar Y-axis clamp position [mm] *)
    rCmdTransferZVel_mm_s : REAL := 0.0; (* Commanded transfer feeder bar Z-axis lift velocity [mm/s] *)
    rCmdDieLubeDuty_Pct : REAL := 0.0; (* Commanded electrostatic die lubrication pulse duty [%] *)
    rCmdCrownCoolValve_Pct : REAL := 0.0; (* Commanded press crown thermal cooling valve [%] *)
    rCmdCounterbalTrim_bar : REAL := 6.2; (* Commanded pneumatic counterbalance pressure regulator [bar] *)
    rVotedSlidePos_mm : REAL := 0.0; (* 2oo3 TMR voted slide vertical position [mm] *)
    rVotedCrankAngle_deg : REAL := 0.0; (* 2oo3 TMR voted main crank angle [deg] *)
    rVotedCushionPress_bar : REAL := 0.0; (* 2oo3 TMR voted die cushion pressure [bar] *)
    rVotedTransXPos_mm : REAL := 0.0; (* 2oo3 TMR voted transfer X-axis position [mm] *)
    rVotedTransZPos_mm : REAL := 0.0; (* 2oo3 TMR voted transfer Z-axis position [mm] *)
    rVotedHydSysPress_bar : REAL := 0.0; (* 2oo3 TMR voted hydraulic system pressure [bar] *)
    rTotalTonnage_kN : REAL := 0.0; (* Total 4-corner voted forming tonnage [kN] *)
    rCornerLoadFL_kN : REAL := 0.0; (* 2oo3 voted Front-Left corner upright load [kN] *)
    rCornerLoadFR_kN : REAL := 0.0; (* 2oo3 voted Front-Right corner upright load [kN] *)
    rCornerLoadRL_kN : REAL := 0.0; (* 2oo3 voted Rear-Left corner upright load [kN] *)
    rCornerLoadRR_kN : REAL := 0.0; (* 2oo3 voted Rear-Right corner upright load [kN] *)
    rEccentricMomentX_kNm : REAL := 0.0; (* Left-Right off-center eccentric bending moment [kNm] *)
    rEccentricMomentY_kNm : REAL := 0.0; (* Front-Rear off-center eccentric bending moment [kNm] *)
    rActualCushionForce_kN : REAL := 0.0; (* Calculated net die cushion blank-holder force [kN] *)
    rTransSyncErrorMax_mm : REAL := 0.0; (* Peak left/right transfer bar synchronization lag [mm] *)
    rThermalDriftComp_mm : REAL := 0.0; (* Active BDC thermal stretch compensation offset [mm] *)
    rMPCOptimalCost : REAL := 0.0; (* Receding-horizon MPC quadratic cost function value [-] *)
    rObserverResidualNorm : REAL := 0.0; (* State-space Luenberger observer L2 innovation norm [-] *)
    rRegenEnergyPerStroke_kJ : REAL := 0.0; (* Kinetic energy recovered to DC-bus per deceleration [kJ] *)
    rActualStrokeRate_spm : REAL := 0.0; (* Measured production throughput rate [spm] *)
    bSafetyPermissiveOK : BOOL := FALSE; (* Master Cat 4 PL e safety permissive status *)
    bCmdDualSafetyValveOut : BOOL := FALSE; (* Energize dual clutch/brake safety valves *)
    bCmdWedgeLockEngage : BOOL := FALSE; (* Engage mechanical ram locking wedge blocks *)
    bCmdSafeTorqueOff : BOOL := FALSE; (* Activate hardware Safe Torque Off (STO) on servo drives *)
    bCmdSafeLimitedSpeed : BOOL := FALSE; (* Activate Safe Limited Speed (SLS <= 10 spm) *)
    bSafetyTripLatched : BOOL := FALSE; (* Latched Category 4 safety trip requiring dual reset *)
    bAlarmActive : BOOL := FALSE; (* At least one unacknowledged or active ISA-18.2 alarm *)
    bCriticalTripAlarm : BOOL := FALSE; (* Priority 1 critical process trip alarm active *)
    iFirstOutAlarmID : INT := 0; (* ISA-18.2 first-out alarm identifier (0=None) *)
    rSPC_TonnageCpk : REAL := 1.67; (* Rolling 50-stroke process capability index Cpk for tonnage [-] *)
    rSPC_BDCPosCpk : REAL := 1.67; (* Rolling 50-stroke process capability index Cpk for BDC [mm] *)
    dwTelemetryWord0 : DWORD := 0; (* 32-bit bit-packed PackML, Mode, Safety & Drive Status *)
    dwTelemetryWord1 : DWORD := 0; (* 32-bit bit-packed 2oo3 TMR Triad Health & Degradation Flags *)
    dwTelemetryWord2 : DWORD := 0; (* 32-bit bit-packed ISA-18.2 High-Priority Alarms (0..31) *)
    dwTelemetryWord3 : DWORD := 0; (* 32-bit bit-packed ISA-18.2 Medium/Low Alarms & SPC Flags *)
    dwTelemetryWord4 : DWORD := 0; (* 32-bit bit-packed 5-Station Die Part Tracking & Transfer Sync *)
    dwTelemetryWord5 : DWORD := 0; (* 32-bit bit-packed OEE Stroke Counter & Regen Energy Telemetry *)
END_VAR

VAR
    (* === SYSTEM TIMING & GENERAL HOUSEKEEPING === *)
    rTs_sec : REAL := 0.002; (* Discrete sampling interval [s] *)
    bInitialized : BOOL := FALSE; (* First-scan cold-start initialization flag *)
    udiScanCounter : UDINT := 0; (* Monotonic PLC scan execution counter [-] *)
    rPressUpTime_hr : REAL := 0.0; (* Cumulative servo press operating hours [hr] *)
    rPrevCrankAngle_deg : REAL := 0.0; (* Previous scan crank angle for stroke wrap detection [deg] *)
    bStrokeWrapPulse : BOOL := FALSE; (* One-scan pulse on TDC 360->0 deg transition *)
    bBDCDetectedPulse : BOOL := FALSE; (* One-scan pulse when slide crosses BDC 180.0 deg *)
    rStrokePeakTonnage_kN : REAL := 0.0; (* Peak forming load latched within current stroke [kN] *)
    rStrokePeakCushForce_kN : REAL := 0.0; (* Peak die cushion force latched within current stroke [kN] *)
    rStrokePeakXErr_mm : REAL := 0.0; (* Peak transfer X-axis sync error within current stroke [mm] *)
    rStrokeBDCActual_mm : REAL := 800.0; (* Measured slide position at exact BDC [mm] *)
    rStrokePeriod_ms : REAL := 2142.8; (* Measured time between consecutive TDC crossings [ms] *)
    rStrokeTimer_ms : REAL := 0.0; (* Intra-stroke elapsed timer [ms] *)
    rAbsEccMomentX_kNm : REAL := 0.0; (* Absolute X eccentric moment for alarm comparison [kNm] *)
    rAbsEccMomentY_kNm : REAL := 0.0; (* Absolute Y eccentric moment for alarm comparison [kNm] *)
    rAbsTransXErr_mm : REAL := 0.0; (* Absolute transfer X-axis sync error [mm] *)
    rAbsTransZErr_mm : REAL := 0.0; (* Absolute transfer Z-axis sync error [mm] *)
    rAbsServoTorque_Pct : REAL := 0.0; (* Absolute main servo motor torque [%] *)
    rCornerSpread_kN : REAL := 0.0; (* Max-Min corner load spread across 4 uprights [kN] *)
    rPressBedSpanX_m : REAL := 4.80; (* Effective center-to-center upright span X-axis [m] *)
    rPressBedSpanY_m : REAL := 2.40; (* Effective center-to-center upright span Y-axis [m] *)
    rCushionPistonArea_m2 : REAL := 0.014; (* Effective 4-cylinder die cushion hydraulic area [m2] *)

    (* === PHASE 1: 10-TRIAD 2oo3 TMR VOTING, DISCREPANCY TIMERS & HEALTH FLAGS === *)
    (* Triad 1: Main Slide Vertical Linear Position [mm] *)
    bTMR_SlidePos_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_SlidePos_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_SlidePos_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_SlidePos_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [mm] *)
    rTMR_SlidePos_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [mm] *)
    rTMR_SlidePos_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [mm] *)
    rTMR_SlidePos_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_SlidePos_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_SlidePos_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_SlidePos_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_SlidePos_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_SlidePos_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_SlidePos_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_SlidePos_Voted : REAL := 0.0; (* Bumpless voted output [mm] *)
    rTMR_SlidePos_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [mm] *)
    rTMR_SlidePos_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [mm] *)
    (* Triad 2: Main Eccentric Crank Resolver Angle [deg] *)
    bTMR_CrankAngle_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_CrankAngle_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_CrankAngle_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_CrankAngle_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [deg] *)
    rTMR_CrankAngle_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [deg] *)
    rTMR_CrankAngle_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [deg] *)
    rTMR_CrankAngle_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_CrankAngle_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_CrankAngle_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_CrankAngle_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_CrankAngle_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_CrankAngle_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_CrankAngle_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_CrankAngle_Voted : REAL := 0.0; (* Bumpless voted output [deg] *)
    rTMR_CrankAngle_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [deg] *)
    rTMR_CrankAngle_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [deg] *)
    (* Triad 3: Die Cushion Hydraulic Cylinder Pressure [bar] *)
    bTMR_CushPress_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_CushPress_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_CushPress_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_CushPress_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [bar] *)
    rTMR_CushPress_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [bar] *)
    rTMR_CushPress_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [bar] *)
    rTMR_CushPress_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_CushPress_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_CushPress_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_CushPress_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_CushPress_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_CushPress_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_CushPress_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_CushPress_Voted : REAL := 0.0; (* Bumpless voted output [bar] *)
    rTMR_CushPress_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [bar] *)
    rTMR_CushPress_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [bar] *)
    (* Triad 4: Transfer Feeder Bar X-Axis Advance Position [mm] *)
    bTMR_TransX_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_TransX_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_TransX_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_TransX_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [mm] *)
    rTMR_TransX_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [mm] *)
    rTMR_TransX_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [mm] *)
    rTMR_TransX_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_TransX_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_TransX_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_TransX_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_TransX_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_TransX_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_TransX_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_TransX_Voted : REAL := 0.0; (* Bumpless voted output [mm] *)
    rTMR_TransX_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [mm] *)
    rTMR_TransX_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [mm] *)
    (* Triad 5: Transfer Feeder Bar Z-Axis Lift Position [mm] *)
    bTMR_TransZ_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_TransZ_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_TransZ_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_TransZ_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [mm] *)
    rTMR_TransZ_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [mm] *)
    rTMR_TransZ_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [mm] *)
    rTMR_TransZ_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_TransZ_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_TransZ_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_TransZ_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_TransZ_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_TransZ_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_TransZ_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_TransZ_Voted : REAL := 0.0; (* Bumpless voted output [mm] *)
    rTMR_TransZ_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [mm] *)
    rTMR_TransZ_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [mm] *)
    (* Triad 6: Hydraulic Overload & Clamp System Pressure [bar] *)
    bTMR_HydSys_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_HydSys_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_HydSys_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_HydSys_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [bar] *)
    rTMR_HydSys_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [bar] *)
    rTMR_HydSys_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [bar] *)
    rTMR_HydSys_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_HydSys_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_HydSys_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_HydSys_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_HydSys_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_HydSys_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_HydSys_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_HydSys_Voted : REAL := 210.0; (* Bumpless voted output [bar] *)
    rTMR_HydSys_PrevVoted : REAL := 210.0; (* Previous scan voted output for bumpless slew [bar] *)
    rTMR_HydSys_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [bar] *)
    (* Triad 7: Front-Left Upright Strain Bridge Load [kN] *)
    bTMR_CornerFL_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_CornerFL_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_CornerFL_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_CornerFL_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [kN] *)
    rTMR_CornerFL_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [kN] *)
    rTMR_CornerFL_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [kN] *)
    rTMR_CornerFL_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_CornerFL_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_CornerFL_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_CornerFL_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_CornerFL_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_CornerFL_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_CornerFL_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_CornerFL_Voted : REAL := 0.0; (* Bumpless voted output [kN] *)
    rTMR_CornerFL_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [kN] *)
    rTMR_CornerFL_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [kN] *)
    (* Triad 8: Front-Right Upright Strain Bridge Load [kN] *)
    bTMR_CornerFR_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_CornerFR_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_CornerFR_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_CornerFR_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [kN] *)
    rTMR_CornerFR_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [kN] *)
    rTMR_CornerFR_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [kN] *)
    rTMR_CornerFR_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_CornerFR_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_CornerFR_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_CornerFR_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_CornerFR_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_CornerFR_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_CornerFR_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_CornerFR_Voted : REAL := 0.0; (* Bumpless voted output [kN] *)
    rTMR_CornerFR_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [kN] *)
    rTMR_CornerFR_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [kN] *)
    (* Triad 9: Rear-Left Upright Strain Bridge Load [kN] *)
    bTMR_CornerRL_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_CornerRL_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_CornerRL_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_CornerRL_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [kN] *)
    rTMR_CornerRL_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [kN] *)
    rTMR_CornerRL_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [kN] *)
    rTMR_CornerRL_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_CornerRL_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_CornerRL_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_CornerRL_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_CornerRL_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_CornerRL_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_CornerRL_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_CornerRL_Voted : REAL := 0.0; (* Bumpless voted output [kN] *)
    rTMR_CornerRL_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [kN] *)
    rTMR_CornerRL_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [kN] *)
    (* Triad 10: Rear-Right Upright Strain Bridge Load [kN] *)
    bTMR_CornerRR_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)
    bTMR_CornerRR_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)
    bTMR_CornerRR_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)
    rTMR_CornerRR_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [kN] *)
    rTMR_CornerRR_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [kN] *)
    rTMR_CornerRR_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [kN] *)
    rTMR_CornerRR_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)
    rTMR_CornerRR_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)
    rTMR_CornerRR_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)
    bTMR_CornerRR_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)
    bTMR_CornerRR_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)
    bTMR_CornerRR_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)
    iTMR_CornerRR_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)
    rTMR_CornerRR_Voted : REAL := 0.0; (* Bumpless voted output [kN] *)
    rTMR_CornerRR_PrevVoted : REAL := 0.0; (* Previous scan voted output for bumpless slew [kN] *)
    rTMR_CornerRR_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [kN] *)
    iTMR_DegradedTriadCount : INT := 0; (* Total count of TMR triads below full 2oo3 redundancy *)
    bTMR_CriticalLoss : BOOL := FALSE; (* At least one triad reached mode 0 total failure *)

    (* === PHASE 2: 8x8 STATE-SPACE OBSERVER MATRICES & ELECTRONIC CAMMING VARIABLES === *)
    cA_1_1 : REAL := 0.998500; (* State matrix A(1,1) [-] *)
    cA_1_2 : REAL := 0.002000; (* State matrix A(1,2) [-] *)
    cA_1_3 : REAL := 0.000400; (* State matrix A(1,3) [-] *)
    cA_1_4 : REAL := 0.000000; (* State matrix A(1,4) [-] *)
    cA_1_5 : REAL := -0.000100; (* State matrix A(1,5) [-] *)
    cA_1_6 : REAL := 0.000000; (* State matrix A(1,6) [-] *)
    cA_1_7 : REAL := 0.000000; (* State matrix A(1,7) [-] *)
    cA_1_8 : REAL := 0.000200; (* State matrix A(1,8) [-] *)
    cA_2_1 : REAL := -0.042000; (* State matrix A(2,1) [-] *)
    cA_2_2 : REAL := 0.965000; (* State matrix A(2,2) [-] *)
    cA_2_3 : REAL := 0.185000; (* State matrix A(2,3) [-] *)
    cA_2_4 : REAL := 0.001200; (* State matrix A(2,4) [-] *)
    cA_2_5 : REAL := -0.018000; (* State matrix A(2,5) [-] *)
    cA_2_6 : REAL := 0.000000; (* State matrix A(2,6) [-] *)
    cA_2_7 : REAL := 0.000000; (* State matrix A(2,7) [-] *)
    cA_2_8 : REAL := -0.000500; (* State matrix A(2,8) [-] *)
    cA_3_1 : REAL := -0.001500; (* State matrix A(3,1) [-] *)
    cA_3_2 : REAL := -0.012000; (* State matrix A(3,2) [-] *)
    cA_3_3 : REAL := 0.912000; (* State matrix A(3,3) [-] *)
    cA_3_4 : REAL := 0.000000; (* State matrix A(3,4) [-] *)
    cA_3_5 : REAL := 0.004500; (* State matrix A(3,5) [-] *)
    cA_3_6 : REAL := 0.000000; (* State matrix A(3,6) [-] *)
    cA_3_7 : REAL := 0.000000; (* State matrix A(3,7) [-] *)
    cA_3_8 : REAL := 0.000000; (* State matrix A(3,8) [-] *)
    cA_4_1 : REAL := 0.001800; (* State matrix A(4,1) [-] *)
    cA_4_2 : REAL := 0.001500; (* State matrix A(4,2) [-] *)
    cA_4_3 : REAL := 0.000000; (* State matrix A(4,3) [-] *)
    cA_4_4 : REAL := 0.996000; (* State matrix A(4,4) [-] *)
    cA_4_5 : REAL := 0.003200; (* State matrix A(4,5) [-] *)
    cA_4_6 : REAL := 0.000000; (* State matrix A(4,6) [-] *)
    cA_4_7 : REAL := 0.000000; (* State matrix A(4,7) [-] *)
    cA_4_8 : REAL := 0.000000; (* State matrix A(4,8) [-] *)
    cA_5_1 : REAL := -0.025000; (* State matrix A(5,1) [-] *)
    cA_5_2 : REAL := -0.085000; (* State matrix A(5,2) [-] *)
    cA_5_3 : REAL := 0.000000; (* State matrix A(5,3) [-] *)
    cA_5_4 : REAL := -0.045000; (* State matrix A(5,4) [-] *)
    cA_5_5 : REAL := 0.942000; (* State matrix A(5,5) [-] *)
    cA_5_6 : REAL := 0.000000; (* State matrix A(5,6) [-] *)
    cA_5_7 : REAL := 0.000000; (* State matrix A(5,7) [-] *)
    cA_5_8 : REAL := 0.000100; (* State matrix A(5,8) [-] *)
    cA_6_1 : REAL := 0.000000; (* State matrix A(6,1) [-] *)
    cA_6_2 : REAL := 0.000300; (* State matrix A(6,2) [-] *)
    cA_6_3 : REAL := 0.000100; (* State matrix A(6,3) [-] *)
    cA_6_4 : REAL := 0.000000; (* State matrix A(6,4) [-] *)
    cA_6_5 : REAL := 0.000000; (* State matrix A(6,5) [-] *)
    cA_6_6 : REAL := 0.885000; (* State matrix A(6,6) [-] *)
    cA_6_7 : REAL := 0.001500; (* State matrix A(6,7) [-] *)
    cA_6_8 : REAL := 0.000000; (* State matrix A(6,8) [-] *)
    cA_7_1 : REAL := 0.000200; (* State matrix A(7,1) [-] *)
    cA_7_2 : REAL := 0.000400; (* State matrix A(7,2) [-] *)
    cA_7_3 : REAL := 0.000000; (* State matrix A(7,3) [-] *)
    cA_7_4 : REAL := 0.000000; (* State matrix A(7,4) [-] *)
    cA_7_5 : REAL := 0.000000; (* State matrix A(7,5) [-] *)
    cA_7_6 : REAL := 0.001200; (* State matrix A(7,6) [-] *)
    cA_7_7 : REAL := 0.892000; (* State matrix A(7,7) [-] *)
    cA_7_8 : REAL := 0.000000; (* State matrix A(7,8) [-] *)
    cA_8_1 : REAL := 0.000100; (* State matrix A(8,1) [-] *)
    cA_8_2 : REAL := 0.000000; (* State matrix A(8,2) [-] *)
    cA_8_3 : REAL := 0.000300; (* State matrix A(8,3) [-] *)
    cA_8_4 : REAL := 0.000000; (* State matrix A(8,4) [-] *)
    cA_8_5 : REAL := 0.000000; (* State matrix A(8,5) [-] *)
    cA_8_6 : REAL := 0.000000; (* State matrix A(8,6) [-] *)
    cA_8_7 : REAL := 0.000000; (* State matrix A(8,7) [-] *)
    cA_8_8 : REAL := 0.999400; (* State matrix A(8,8) [-] *)
    cB_1_1 : REAL := 0.000300; (* Input matrix B(1,1) [-] *)
    cB_1_2 : REAL := -0.000100; (* Input matrix B(1,2) [-] *)
    cB_1_3 : REAL := 0.000000; (* Input matrix B(1,3) [-] *)
    cB_1_4 : REAL := 0.000000; (* Input matrix B(1,4) [-] *)
    cB_1_5 : REAL := 0.000000; (* Input matrix B(1,5) [-] *)
    cB_1_6 : REAL := 0.000000; (* Input matrix B(1,6) [-] *)
    cB_1_7 : REAL := 0.000000; (* Input matrix B(1,7) [-] *)
    cB_1_8 : REAL := 0.000100; (* Input matrix B(1,8) [-] *)
    cB_2_1 : REAL := 0.240000; (* Input matrix B(2,1) [-] *)
    cB_2_2 : REAL := -0.015000; (* Input matrix B(2,2) [-] *)
    cB_2_3 : REAL := 0.000000; (* Input matrix B(2,3) [-] *)
    cB_2_4 : REAL := 0.000000; (* Input matrix B(2,4) [-] *)
    cB_2_5 : REAL := 0.000000; (* Input matrix B(2,5) [-] *)
    cB_2_6 : REAL := -0.002000; (* Input matrix B(2,6) [-] *)
    cB_2_7 : REAL := 0.000000; (* Input matrix B(2,7) [-] *)
    cB_2_8 : REAL := 0.012000; (* Input matrix B(2,8) [-] *)
    cB_3_1 : REAL := 0.088000; (* Input matrix B(3,1) [-] *)
    cB_3_2 : REAL := 0.001000; (* Input matrix B(3,2) [-] *)
    cB_3_3 : REAL := 0.000000; (* Input matrix B(3,3) [-] *)
    cB_3_4 : REAL := 0.000000; (* Input matrix B(3,4) [-] *)
    cB_3_5 : REAL := 0.000000; (* Input matrix B(3,5) [-] *)
    cB_3_6 : REAL := -0.000500; (* Input matrix B(3,6) [-] *)
    cB_3_7 : REAL := 0.000000; (* Input matrix B(3,7) [-] *)
    cB_3_8 : REAL := 0.000000; (* Input matrix B(3,8) [-] *)
    cB_4_1 : REAL := 0.000000; (* Input matrix B(4,1) [-] *)
    cB_4_2 : REAL := 0.014000; (* Input matrix B(4,2) [-] *)
    cB_4_3 : REAL := 0.000000; (* Input matrix B(4,3) [-] *)
    cB_4_4 : REAL := 0.000000; (* Input matrix B(4,4) [-] *)
    cB_4_5 : REAL := 0.000000; (* Input matrix B(4,5) [-] *)
    cB_4_6 : REAL := 0.000000; (* Input matrix B(4,6) [-] *)
    cB_4_7 : REAL := 0.000000; (* Input matrix B(4,7) [-] *)
    cB_4_8 : REAL := 0.000000; (* Input matrix B(4,8) [-] *)
    cB_5_1 : REAL := 0.000000; (* Input matrix B(5,1) [-] *)
    cB_5_2 : REAL := 0.420000; (* Input matrix B(5,2) [-] *)
    cB_5_3 : REAL := 0.000000; (* Input matrix B(5,3) [-] *)
    cB_5_4 : REAL := 0.000000; (* Input matrix B(5,4) [-] *)
    cB_5_5 : REAL := 0.000000; (* Input matrix B(5,5) [-] *)
    cB_5_6 : REAL := 0.000000; (* Input matrix B(5,6) [-] *)
    cB_5_7 : REAL := 0.000000; (* Input matrix B(5,7) [-] *)
    cB_5_8 : REAL := 0.000000; (* Input matrix B(5,8) [-] *)
    cB_6_1 : REAL := 0.000200; (* Input matrix B(6,1) [-] *)
    cB_6_2 : REAL := 0.000000; (* Input matrix B(6,2) [-] *)
    cB_6_3 : REAL := 0.065000; (* Input matrix B(6,3) [-] *)
    cB_6_4 : REAL := 0.001200; (* Input matrix B(6,4) [-] *)
    cB_6_5 : REAL := 0.000000; (* Input matrix B(6,5) [-] *)
    cB_6_6 : REAL := 0.000000; (* Input matrix B(6,6) [-] *)
    cB_6_7 : REAL := 0.000000; (* Input matrix B(6,7) [-] *)
    cB_6_8 : REAL := 0.000000; (* Input matrix B(6,8) [-] *)
    cB_7_1 : REAL := 0.000100; (* Input matrix B(7,1) [-] *)
    cB_7_2 : REAL := 0.000000; (* Input matrix B(7,2) [-] *)
    cB_7_3 : REAL := 0.000800; (* Input matrix B(7,3) [-] *)
    cB_7_4 : REAL := 0.000500; (* Input matrix B(7,4) [-] *)
    cB_7_5 : REAL := 0.072000; (* Input matrix B(7,5) [-] *)
    cB_7_6 : REAL := 0.000000; (* Input matrix B(7,6) [-] *)
    cB_7_7 : REAL := 0.000000; (* Input matrix B(7,7) [-] *)
    cB_7_8 : REAL := 0.000000; (* Input matrix B(7,8) [-] *)
    cB_8_1 : REAL := 0.000200; (* Input matrix B(8,1) [-] *)
    cB_8_2 : REAL := 0.000100; (* Input matrix B(8,2) [-] *)
    cB_8_3 : REAL := 0.000000; (* Input matrix B(8,3) [-] *)
    cB_8_4 : REAL := 0.000000; (* Input matrix B(8,4) [-] *)
    cB_8_5 : REAL := 0.000000; (* Input matrix B(8,5) [-] *)
    cB_8_6 : REAL := -0.000100; (* Input matrix B(8,6) [-] *)
    cB_8_7 : REAL := -0.000800; (* Input matrix B(8,7) [-] *)
    cB_8_8 : REAL := 0.000000; (* Input matrix B(8,8) [-] *)
    cC_1_1 : REAL := 1.000000; (* Output matrix C(1,1) [-] *)
    cC_1_2 : REAL := 0.000000; (* Output matrix C(1,2) [-] *)
    cC_1_3 : REAL := 0.000000; (* Output matrix C(1,3) [-] *)
    cC_1_4 : REAL := 0.000000; (* Output matrix C(1,4) [-] *)
    cC_1_5 : REAL := 0.000000; (* Output matrix C(1,5) [-] *)
    cC_1_6 : REAL := 0.000000; (* Output matrix C(1,6) [-] *)
    cC_1_7 : REAL := 0.000000; (* Output matrix C(1,7) [-] *)
    cC_1_8 : REAL := 1.000000; (* Output matrix C(1,8) [-] *)
    cC_2_1 : REAL := 0.000000; (* Output matrix C(2,1) [-] *)
    cC_2_2 : REAL := 1.000000; (* Output matrix C(2,2) [-] *)
    cC_2_3 : REAL := 0.000000; (* Output matrix C(2,3) [-] *)
    cC_2_4 : REAL := 0.000000; (* Output matrix C(2,4) [-] *)
    cC_2_5 : REAL := 0.000000; (* Output matrix C(2,5) [-] *)
    cC_2_6 : REAL := 0.000000; (* Output matrix C(2,6) [-] *)
    cC_2_7 : REAL := 0.000000; (* Output matrix C(2,7) [-] *)
    cC_2_8 : REAL := 0.000000; (* Output matrix C(2,8) [-] *)
    cC_3_1 : REAL := 18.500000; (* Output matrix C(3,1) [-] *)
    cC_3_2 : REAL := 0.250000; (* Output matrix C(3,2) [-] *)
    cC_3_3 : REAL := 145.000000; (* Output matrix C(3,3) [-] *)
    cC_3_4 : REAL := 0.000000; (* Output matrix C(3,4) [-] *)
    cC_3_5 : REAL := 2.400000; (* Output matrix C(3,5) [-] *)
    cC_3_6 : REAL := 0.000000; (* Output matrix C(3,6) [-] *)
    cC_3_7 : REAL := 0.000000; (* Output matrix C(3,7) [-] *)
    cC_3_8 : REAL := 12.000000; (* Output matrix C(3,8) [-] *)
    cC_4_1 : REAL := 0.000000; (* Output matrix C(4,1) [-] *)
    cC_4_2 : REAL := 0.000000; (* Output matrix C(4,2) [-] *)
    cC_4_3 : REAL := 0.000000; (* Output matrix C(4,3) [-] *)
    cC_4_4 : REAL := 0.450000; (* Output matrix C(4,4) [-] *)
    cC_4_5 : REAL := 2.857000; (* Output matrix C(4,5) [-] *)
    cC_4_6 : REAL := 0.000000; (* Output matrix C(4,6) [-] *)
    cC_4_7 : REAL := 0.000000; (* Output matrix C(4,7) [-] *)
    cC_4_8 : REAL := 0.000000; (* Output matrix C(4,8) [-] *)
    cC_5_1 : REAL := 0.000000; (* Output matrix C(5,1) [-] *)
    cC_5_2 : REAL := 0.000000; (* Output matrix C(5,2) [-] *)
    cC_5_3 : REAL := 0.000000; (* Output matrix C(5,3) [-] *)
    cC_5_4 : REAL := 0.000000; (* Output matrix C(5,4) [-] *)
    cC_5_5 : REAL := 1.000000; (* Output matrix C(5,5) [-] *)
    cC_5_6 : REAL := 0.000000; (* Output matrix C(5,6) [-] *)
    cC_5_7 : REAL := 0.000000; (* Output matrix C(5,7) [-] *)
    cC_5_8 : REAL := 0.000000; (* Output matrix C(5,8) [-] *)
    cC_6_1 : REAL := 0.000000; (* Output matrix C(6,1) [-] *)
    cC_6_2 : REAL := 0.000000; (* Output matrix C(6,2) [-] *)
    cC_6_3 : REAL := 0.000000; (* Output matrix C(6,3) [-] *)
    cC_6_4 : REAL := 0.000000; (* Output matrix C(6,4) [-] *)
    cC_6_5 : REAL := 0.000000; (* Output matrix C(6,5) [-] *)
    cC_6_6 : REAL := 1.000000; (* Output matrix C(6,6) [-] *)
    cC_6_7 : REAL := 0.000000; (* Output matrix C(6,7) [-] *)
    cC_6_8 : REAL := 0.000000; (* Output matrix C(6,8) [-] *)
    cC_7_1 : REAL := 0.000000; (* Output matrix C(7,1) [-] *)
    cC_7_2 : REAL := 0.000000; (* Output matrix C(7,2) [-] *)
    cC_7_3 : REAL := 0.000000; (* Output matrix C(7,3) [-] *)
    cC_7_4 : REAL := 0.000000; (* Output matrix C(7,4) [-] *)
    cC_7_5 : REAL := 0.000000; (* Output matrix C(7,5) [-] *)
    cC_7_6 : REAL := 0.000000; (* Output matrix C(7,6) [-] *)
    cC_7_7 : REAL := 1.000000; (* Output matrix C(7,7) [-] *)
    cC_7_8 : REAL := 0.000000; (* Output matrix C(7,8) [-] *)
    cC_8_1 : REAL := 0.000000; (* Output matrix C(8,1) [-] *)
    cC_8_2 : REAL := 0.000000; (* Output matrix C(8,2) [-] *)
    cC_8_3 : REAL := 0.020000; (* Output matrix C(8,3) [-] *)
    cC_8_4 : REAL := 0.000000; (* Output matrix C(8,4) [-] *)
    cC_8_5 : REAL := 0.005000; (* Output matrix C(8,5) [-] *)
    cC_8_6 : REAL := 0.000000; (* Output matrix C(8,6) [-] *)
    cC_8_7 : REAL := 0.000000; (* Output matrix C(8,7) [-] *)
    cC_8_8 : REAL := 45.000000; (* Output matrix C(8,8) [-] *)
    cD_1_1 : REAL := 0.000000; (* Feedthrough matrix D(1,1) [-] *)
    cD_1_2 : REAL := 0.000000; (* Feedthrough matrix D(1,2) [-] *)
    cD_1_3 : REAL := 0.000000; (* Feedthrough matrix D(1,3) [-] *)
    cD_1_4 : REAL := 0.000000; (* Feedthrough matrix D(1,4) [-] *)
    cD_1_5 : REAL := 0.000000; (* Feedthrough matrix D(1,5) [-] *)
    cD_1_6 : REAL := 0.000000; (* Feedthrough matrix D(1,6) [-] *)
    cD_1_7 : REAL := 0.000000; (* Feedthrough matrix D(1,7) [-] *)
    cD_1_8 : REAL := 0.000000; (* Feedthrough matrix D(1,8) [-] *)
    cD_2_1 : REAL := 0.000000; (* Feedthrough matrix D(2,1) [-] *)
    cD_2_2 : REAL := 0.000000; (* Feedthrough matrix D(2,2) [-] *)
    cD_2_3 : REAL := 0.000000; (* Feedthrough matrix D(2,3) [-] *)
    cD_2_4 : REAL := 0.000000; (* Feedthrough matrix D(2,4) [-] *)
    cD_2_5 : REAL := 0.000000; (* Feedthrough matrix D(2,5) [-] *)
    cD_2_6 : REAL := 0.000000; (* Feedthrough matrix D(2,6) [-] *)
    cD_2_7 : REAL := 0.000000; (* Feedthrough matrix D(2,7) [-] *)
    cD_2_8 : REAL := 0.000000; (* Feedthrough matrix D(2,8) [-] *)
    cD_3_1 : REAL := 1.250000; (* Feedthrough matrix D(3,1) [-] *)
    cD_3_2 : REAL := 0.150000; (* Feedthrough matrix D(3,2) [-] *)
    cD_3_3 : REAL := 0.000000; (* Feedthrough matrix D(3,3) [-] *)
    cD_3_4 : REAL := 0.000000; (* Feedthrough matrix D(3,4) [-] *)
    cD_3_5 : REAL := 0.000000; (* Feedthrough matrix D(3,5) [-] *)
    cD_3_6 : REAL := 0.000000; (* Feedthrough matrix D(3,6) [-] *)
    cD_3_7 : REAL := 0.000000; (* Feedthrough matrix D(3,7) [-] *)
    cD_3_8 : REAL := 0.000000; (* Feedthrough matrix D(3,8) [-] *)
    cD_4_1 : REAL := 0.000000; (* Feedthrough matrix D(4,1) [-] *)
    cD_4_2 : REAL := 0.085000; (* Feedthrough matrix D(4,2) [-] *)
    cD_4_3 : REAL := 0.000000; (* Feedthrough matrix D(4,3) [-] *)
    cD_4_4 : REAL := 0.000000; (* Feedthrough matrix D(4,4) [-] *)
    cD_4_5 : REAL := 0.000000; (* Feedthrough matrix D(4,5) [-] *)
    cD_4_6 : REAL := 0.000000; (* Feedthrough matrix D(4,6) [-] *)
    cD_4_7 : REAL := 0.000000; (* Feedthrough matrix D(4,7) [-] *)
    cD_4_8 : REAL := 0.000000; (* Feedthrough matrix D(4,8) [-] *)
    cD_5_1 : REAL := 0.000000; (* Feedthrough matrix D(5,1) [-] *)
    cD_5_2 : REAL := 0.030000; (* Feedthrough matrix D(5,2) [-] *)
    cD_5_3 : REAL := 0.000000; (* Feedthrough matrix D(5,3) [-] *)
    cD_5_4 : REAL := 0.000000; (* Feedthrough matrix D(5,4) [-] *)
    cD_5_5 : REAL := 0.000000; (* Feedthrough matrix D(5,5) [-] *)
    cD_5_6 : REAL := 0.000000; (* Feedthrough matrix D(5,6) [-] *)
    cD_5_7 : REAL := 0.000000; (* Feedthrough matrix D(5,7) [-] *)
    cD_5_8 : REAL := 0.000000; (* Feedthrough matrix D(5,8) [-] *)
    cD_6_1 : REAL := 0.000000; (* Feedthrough matrix D(6,1) [-] *)
    cD_6_2 : REAL := 0.000000; (* Feedthrough matrix D(6,2) [-] *)
    cD_6_3 : REAL := 0.002000; (* Feedthrough matrix D(6,3) [-] *)
    cD_6_4 : REAL := 0.000000; (* Feedthrough matrix D(6,4) [-] *)
    cD_6_5 : REAL := 0.000000; (* Feedthrough matrix D(6,5) [-] *)
    cD_6_6 : REAL := 0.000000; (* Feedthrough matrix D(6,6) [-] *)
    cD_6_7 : REAL := 0.000000; (* Feedthrough matrix D(6,7) [-] *)
    cD_6_8 : REAL := 0.000000; (* Feedthrough matrix D(6,8) [-] *)
    cD_7_1 : REAL := 0.000000; (* Feedthrough matrix D(7,1) [-] *)
    cD_7_2 : REAL := 0.000000; (* Feedthrough matrix D(7,2) [-] *)
    cD_7_3 : REAL := 0.000000; (* Feedthrough matrix D(7,3) [-] *)
    cD_7_4 : REAL := 0.000000; (* Feedthrough matrix D(7,4) [-] *)
    cD_7_5 : REAL := 0.002000; (* Feedthrough matrix D(7,5) [-] *)
    cD_7_6 : REAL := 0.000000; (* Feedthrough matrix D(7,6) [-] *)
    cD_7_7 : REAL := 0.000000; (* Feedthrough matrix D(7,7) [-] *)
    cD_7_8 : REAL := 0.000000; (* Feedthrough matrix D(7,8) [-] *)
    cD_8_1 : REAL := 0.000000; (* Feedthrough matrix D(8,1) [-] *)
    cD_8_2 : REAL := 0.000000; (* Feedthrough matrix D(8,2) [-] *)
    cD_8_3 : REAL := 0.000000; (* Feedthrough matrix D(8,3) [-] *)
    cD_8_4 : REAL := 0.000000; (* Feedthrough matrix D(8,4) [-] *)
    cD_8_5 : REAL := 0.000000; (* Feedthrough matrix D(8,5) [-] *)
    cD_8_6 : REAL := 0.000000; (* Feedthrough matrix D(8,6) [-] *)
    cD_8_7 : REAL := -0.005000; (* Feedthrough matrix D(8,7) [-] *)
    cD_8_8 : REAL := 0.000000; (* Feedthrough matrix D(8,8) [-] *)
    cL_1_1 : REAL := 0.240000; (* Luenberger observer gain L(1,1) [-] *)
    cL_1_2 : REAL := 0.001000; (* Luenberger observer gain L(1,2) [-] *)
    cL_1_3 : REAL := 0.000500; (* Luenberger observer gain L(1,3) [-] *)
    cL_1_4 : REAL := 0.000000; (* Luenberger observer gain L(1,4) [-] *)
    cL_1_5 : REAL := 0.000000; (* Luenberger observer gain L(1,5) [-] *)
    cL_1_6 : REAL := 0.000000; (* Luenberger observer gain L(1,6) [-] *)
    cL_1_7 : REAL := 0.000000; (* Luenberger observer gain L(1,7) [-] *)
    cL_1_8 : REAL := -0.005000; (* Luenberger observer gain L(1,8) [-] *)
    cL_2_1 : REAL := 0.080000; (* Luenberger observer gain L(2,1) [-] *)
    cL_2_2 : REAL := 0.310000; (* Luenberger observer gain L(2,2) [-] *)
    cL_2_3 : REAL := 0.008000; (* Luenberger observer gain L(2,3) [-] *)
    cL_2_4 : REAL := 0.000000; (* Luenberger observer gain L(2,4) [-] *)
    cL_2_5 : REAL := -0.002000; (* Luenberger observer gain L(2,5) [-] *)
    cL_2_6 : REAL := 0.000000; (* Luenberger observer gain L(2,6) [-] *)
    cL_2_7 : REAL := 0.000000; (* Luenberger observer gain L(2,7) [-] *)
    cL_2_8 : REAL := 0.000000; (* Luenberger observer gain L(2,8) [-] *)
    cL_3_1 : REAL := 0.005000; (* Luenberger observer gain L(3,1) [-] *)
    cL_3_2 : REAL := 0.015000; (* Luenberger observer gain L(3,2) [-] *)
    cL_3_3 : REAL := 0.004500; (* Luenberger observer gain L(3,3) [-] *)
    cL_3_4 : REAL := 0.000000; (* Luenberger observer gain L(3,4) [-] *)
    cL_3_5 : REAL := 0.001000; (* Luenberger observer gain L(3,5) [-] *)
    cL_3_6 : REAL := 0.000000; (* Luenberger observer gain L(3,6) [-] *)
    cL_3_7 : REAL := 0.000000; (* Luenberger observer gain L(3,7) [-] *)
    cL_3_8 : REAL := 0.000000; (* Luenberger observer gain L(3,8) [-] *)
    cL_4_1 : REAL := 0.000000; (* Luenberger observer gain L(4,1) [-] *)
    cL_4_2 : REAL := 0.000000; (* Luenberger observer gain L(4,2) [-] *)
    cL_4_3 : REAL := 0.000000; (* Luenberger observer gain L(4,3) [-] *)
    cL_4_4 : REAL := 0.220000; (* Luenberger observer gain L(4,4) [-] *)
    cL_4_5 : REAL := 0.008000; (* Luenberger observer gain L(4,5) [-] *)
    cL_4_6 : REAL := 0.000000; (* Luenberger observer gain L(4,6) [-] *)
    cL_4_7 : REAL := 0.000000; (* Luenberger observer gain L(4,7) [-] *)
    cL_4_8 : REAL := 0.000000; (* Luenberger observer gain L(4,8) [-] *)
    cL_5_1 : REAL := 0.000000; (* Luenberger observer gain L(5,1) [-] *)
    cL_5_2 : REAL := -0.002000; (* Luenberger observer gain L(5,2) [-] *)
    cL_5_3 : REAL := 0.001000; (* Luenberger observer gain L(5,3) [-] *)
    cL_5_4 : REAL := 0.035000; (* Luenberger observer gain L(5,4) [-] *)
    cL_5_5 : REAL := 0.280000; (* Luenberger observer gain L(5,5) [-] *)
    cL_5_6 : REAL := 0.000000; (* Luenberger observer gain L(5,6) [-] *)
    cL_5_7 : REAL := 0.000000; (* Luenberger observer gain L(5,7) [-] *)
    cL_5_8 : REAL := 0.000000; (* Luenberger observer gain L(5,8) [-] *)
    cL_6_1 : REAL := 0.000000; (* Luenberger observer gain L(6,1) [-] *)
    cL_6_2 : REAL := 0.000000; (* Luenberger observer gain L(6,2) [-] *)
    cL_6_3 : REAL := 0.000000; (* Luenberger observer gain L(6,3) [-] *)
    cL_6_4 : REAL := 0.000000; (* Luenberger observer gain L(6,4) [-] *)
    cL_6_5 : REAL := 0.000000; (* Luenberger observer gain L(6,5) [-] *)
    cL_6_6 : REAL := 0.340000; (* Luenberger observer gain L(6,6) [-] *)
    cL_6_7 : REAL := 0.002000; (* Luenberger observer gain L(6,7) [-] *)
    cL_6_8 : REAL := 0.000000; (* Luenberger observer gain L(6,8) [-] *)
    cL_7_1 : REAL := 0.000000; (* Luenberger observer gain L(7,1) [-] *)
    cL_7_2 : REAL := 0.000000; (* Luenberger observer gain L(7,2) [-] *)
    cL_7_3 : REAL := 0.000000; (* Luenberger observer gain L(7,3) [-] *)
    cL_7_4 : REAL := 0.000000; (* Luenberger observer gain L(7,4) [-] *)
    cL_7_5 : REAL := 0.000000; (* Luenberger observer gain L(7,5) [-] *)
    cL_7_6 : REAL := 0.002000; (* Luenberger observer gain L(7,6) [-] *)
    cL_7_7 : REAL := 0.340000; (* Luenberger observer gain L(7,7) [-] *)
    cL_7_8 : REAL := 0.000000; (* Luenberger observer gain L(7,8) [-] *)
    cL_8_1 : REAL := 0.002000; (* Luenberger observer gain L(8,1) [-] *)
    cL_8_2 : REAL := 0.000000; (* Luenberger observer gain L(8,2) [-] *)
    cL_8_3 : REAL := 0.000100; (* Luenberger observer gain L(8,3) [-] *)
    cL_8_4 : REAL := 0.000000; (* Luenberger observer gain L(8,4) [-] *)
    cL_8_5 : REAL := 0.000000; (* Luenberger observer gain L(8,5) [-] *)
    cL_8_6 : REAL := 0.000000; (* Luenberger observer gain L(8,6) [-] *)
    cL_8_7 : REAL := 0.000000; (* Luenberger observer gain L(8,7) [-] *)
    cL_8_8 : REAL := 0.015000; (* Luenberger observer gain L(8,8) [-] *)
    rObs_x1 : REAL := 0.0; (* Posterior estimated state x[1] *)
    rObs_xPred1 : REAL := 0.0; (* Prior predicted state x_pred[1] *)
    rObs_yMeas1 : REAL := 0.0; (* Scaled measurement vector y_meas[1] *)
    rObs_yHat1 : REAL := 0.0; (* Predicted output vector y_hat[1] *)
    rObs_innov1 : REAL := 0.0; (* Observer innovation e[1] = yMeas[1] - yHat[1] *)
    rObs_uPrev1 : REAL := 0.0; (* Applied control input u[1] from previous scan *)
    rObs_x2 : REAL := 0.0; (* Posterior estimated state x[2] *)
    rObs_xPred2 : REAL := 0.0; (* Prior predicted state x_pred[2] *)
    rObs_yMeas2 : REAL := 0.0; (* Scaled measurement vector y_meas[2] *)
    rObs_yHat2 : REAL := 0.0; (* Predicted output vector y_hat[2] *)
    rObs_innov2 : REAL := 0.0; (* Observer innovation e[2] = yMeas[2] - yHat[2] *)
    rObs_uPrev2 : REAL := 0.0; (* Applied control input u[2] from previous scan *)
    rObs_x3 : REAL := 0.0; (* Posterior estimated state x[3] *)
    rObs_xPred3 : REAL := 0.0; (* Prior predicted state x_pred[3] *)
    rObs_yMeas3 : REAL := 0.0; (* Scaled measurement vector y_meas[3] *)
    rObs_yHat3 : REAL := 0.0; (* Predicted output vector y_hat[3] *)
    rObs_innov3 : REAL := 0.0; (* Observer innovation e[3] = yMeas[3] - yHat[3] *)
    rObs_uPrev3 : REAL := 0.0; (* Applied control input u[3] from previous scan *)
    rObs_x4 : REAL := 0.0; (* Posterior estimated state x[4] *)
    rObs_xPred4 : REAL := 0.0; (* Prior predicted state x_pred[4] *)
    rObs_yMeas4 : REAL := 0.0; (* Scaled measurement vector y_meas[4] *)
    rObs_yHat4 : REAL := 0.0; (* Predicted output vector y_hat[4] *)
    rObs_innov4 : REAL := 0.0; (* Observer innovation e[4] = yMeas[4] - yHat[4] *)
    rObs_uPrev4 : REAL := 0.0; (* Applied control input u[4] from previous scan *)
    rObs_x5 : REAL := 0.0; (* Posterior estimated state x[5] *)
    rObs_xPred5 : REAL := 0.0; (* Prior predicted state x_pred[5] *)
    rObs_yMeas5 : REAL := 0.0; (* Scaled measurement vector y_meas[5] *)
    rObs_yHat5 : REAL := 0.0; (* Predicted output vector y_hat[5] *)
    rObs_innov5 : REAL := 0.0; (* Observer innovation e[5] = yMeas[5] - yHat[5] *)
    rObs_uPrev5 : REAL := 0.0; (* Applied control input u[5] from previous scan *)
    rObs_x6 : REAL := 0.0; (* Posterior estimated state x[6] *)
    rObs_xPred6 : REAL := 0.0; (* Prior predicted state x_pred[6] *)
    rObs_yMeas6 : REAL := 0.0; (* Scaled measurement vector y_meas[6] *)
    rObs_yHat6 : REAL := 0.0; (* Predicted output vector y_hat[6] *)
    rObs_innov6 : REAL := 0.0; (* Observer innovation e[6] = yMeas[6] - yHat[6] *)
    rObs_uPrev6 : REAL := 0.0; (* Applied control input u[6] from previous scan *)
    rObs_x7 : REAL := 0.0; (* Posterior estimated state x[7] *)
    rObs_xPred7 : REAL := 0.0; (* Prior predicted state x_pred[7] *)
    rObs_yMeas7 : REAL := 0.0; (* Scaled measurement vector y_meas[7] *)
    rObs_yHat7 : REAL := 0.0; (* Predicted output vector y_hat[7] *)
    rObs_innov7 : REAL := 0.0; (* Observer innovation e[7] = yMeas[7] - yHat[7] *)
    rObs_uPrev7 : REAL := 0.0; (* Applied control input u[7] from previous scan *)
    rObs_x8 : REAL := 0.0; (* Posterior estimated state x[8] *)
    rObs_xPred8 : REAL := 0.0; (* Prior predicted state x_pred[8] *)
    rObs_yMeas8 : REAL := 0.0; (* Scaled measurement vector y_meas[8] *)
    rObs_yHat8 : REAL := 0.0; (* Predicted output vector y_hat[8] *)
    rObs_innov8 : REAL := 0.0; (* Observer innovation e[8] = yMeas[8] - yHat[8] *)
    rObs_uPrev8 : REAL := 0.0; (* Applied control input u[8] from previous scan *)
    rCamRefSlidePos_mm : REAL := 0.0; (* Electronic cam target slide vertical position [mm] *)
    rCamRefSlideVel_mm_s : REAL := 0.0; (* Electronic cam target slide vertical velocity [mm/s] *)
    rCamRefCushPos_mm : REAL := 0.0; (* Electronic cam target die cushion position [mm] *)
    rCamRefCushPress_bar : REAL := 120.0; (* Electronic cam target cushion pressure [bar] *)
    rCamRefTransX_mm : REAL := 0.0; (* Electronic cam target transfer bar X position [mm] *)
    rCamRefTransY_mm : REAL := 0.0; (* Electronic cam target transfer bar Y clamp position [mm] *)
    rCamRefTransZ_mm : REAL := 0.0; (* Electronic cam target transfer bar Z lift position [mm] *)
    rCamPhaseNorm : REAL := 0.0; (* Normalized cam spline parameter s in [0.0..1.0] [-] *)
    rCamPolyS2 : REAL := 0.0; (* Polynomial s^2 term [-] *)
    rCamPolyS3 : REAL := 0.0; (* Polynomial s^3 term [-] *)
    rCamPolyS4 : REAL := 0.0; (* Polynomial s^4 term [-] *)
    rCamPolyS5 : REAL := 0.0; (* Polynomial s^5 term [-] *)
    rCamEccOmega_rad_s : REAL := 0.0; (* Target eccentric angular velocity [rad/s] *)
    rCamLinkKinRatio : REAL := 1.0; (* Eccentric link-drive mechanical advantage ratio [-] *)
    rCamCushionPreAccel_bar : REAL := 0.0; (* Cushion pre-acceleration pressure feedforward [bar] *)
    bTransferCollisionWindowSafe : BOOL := TRUE; (* True when crank angle allows transfer bar entry *)

    (* === PHASE 3: RECEDING-HORIZON MPC (N=8) UNROLLED PGD SOLVER VARIABLES === *)
    cMPC_Q1 : REAL := 180.0000; (* State tracking weight Q(1,1) [-] *)
    cMPC_P1 : REAL := 360.0000; (* Terminal Riccati weight P(1,1) [-] *)
    cMPC_R1 : REAL := 0.8500; (* Control effort weight R(1,1) [-] *)
    cMPC_S1 : REAL := 2.4000; (* Slew-rate penalty weight S(1,1) [-] *)
    cMPC_Umin1 : REAL := -120.0000; (* Lower box limit u_min[1] *)
    cMPC_Umax1 : REAL := 120.0000; (* Upper box limit u_max[1] *)
    cMPC_DUmax1 : REAL := 18.0000; (* Max per-step slew rate du_max[1] *)
    rMPC_URef1 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[1] *)
    cMPC_Q2 : REAL := 22.0000; (* State tracking weight Q(2,2) [-] *)
    cMPC_P2 : REAL := 45.0000; (* Terminal Riccati weight P(2,2) [-] *)
    cMPC_R2 : REAL := 0.6500; (* Control effort weight R(2,2) [-] *)
    cMPC_S2 : REAL := 1.8000; (* Slew-rate penalty weight S(2,2) [-] *)
    cMPC_Umin2 : REAL := -100.0000; (* Lower box limit u_min[2] *)
    cMPC_Umax2 : REAL := 100.0000; (* Upper box limit u_max[2] *)
    cMPC_DUmax2 : REAL := 15.0000; (* Max per-step slew rate du_max[2] *)
    rMPC_URef2 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[2] *)
    cMPC_Q3 : REAL := 15.0000; (* State tracking weight Q(3,3) [-] *)
    cMPC_P3 : REAL := 30.0000; (* Terminal Riccati weight P(3,3) [-] *)
    cMPC_R3 : REAL := 0.4500; (* Control effort weight R(3,3) [-] *)
    cMPC_S3 : REAL := 1.2000; (* Slew-rate penalty weight S(3,3) [-] *)
    cMPC_Umin3 : REAL := -100.0000; (* Lower box limit u_min[3] *)
    cMPC_Umax3 : REAL := 100.0000; (* Upper box limit u_max[3] *)
    cMPC_DUmax3 : REAL := 22.0000; (* Max per-step slew rate du_max[3] *)
    rMPC_URef3 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[3] *)
    cMPC_Q4 : REAL := 85.0000; (* State tracking weight Q(4,4) [-] *)
    cMPC_P4 : REAL := 170.0000; (* Terminal Riccati weight P(4,4) [-] *)
    cMPC_R4 : REAL := 0.5000; (* Control effort weight R(4,4) [-] *)
    cMPC_S4 : REAL := 1.2000; (* Slew-rate penalty weight S(4,4) [-] *)
    cMPC_Umin4 : REAL := -100.0000; (* Lower box limit u_min[4] *)
    cMPC_Umax4 : REAL := 100.0000; (* Upper box limit u_max[4] *)
    cMPC_DUmax4 : REAL := 20.0000; (* Max per-step slew rate du_max[4] *)
    rMPC_URef4 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[4] *)
    cMPC_Q5 : REAL := 48.0000; (* State tracking weight Q(5,5) [-] *)
    cMPC_P5 : REAL := 96.0000; (* Terminal Riccati weight P(5,5) [-] *)
    cMPC_R5 : REAL := 0.4500; (* Control effort weight R(5,5) [-] *)
    cMPC_S5 : REAL := 1.2000; (* Slew-rate penalty weight S(5,5) [-] *)
    cMPC_Umin5 : REAL := -100.0000; (* Lower box limit u_min[5] *)
    cMPC_Umax5 : REAL := 100.0000; (* Upper box limit u_max[5] *)
    cMPC_DUmax5 : REAL := 22.0000; (* Max per-step slew rate du_max[5] *)
    rMPC_URef5 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[5] *)
    cMPC_Q6 : REAL := 650.0000; (* State tracking weight Q(6,6) [-] *)
    cMPC_P6 : REAL := 1300.0000; (* Terminal Riccati weight P(6,6) [-] *)
    cMPC_R6 : REAL := 0.2000; (* Control effort weight R(6,6) [-] *)
    cMPC_S6 : REAL := 0.3000; (* Slew-rate penalty weight S(6,6) [-] *)
    cMPC_Umin6 : REAL := 0.0000; (* Lower box limit u_min[6] *)
    cMPC_Umax6 : REAL := 100.0000; (* Upper box limit u_max[6] *)
    cMPC_DUmax6 : REAL := 10.0000; (* Max per-step slew rate du_max[6] *)
    rMPC_URef6 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[6] *)
    cMPC_Q7 : REAL := 650.0000; (* State tracking weight Q(7,7) [-] *)
    cMPC_P7 : REAL := 1300.0000; (* Terminal Riccati weight P(7,7) [-] *)
    cMPC_R7 : REAL := 0.1500; (* Control effort weight R(7,7) [-] *)
    cMPC_S7 : REAL := 0.2500; (* Slew-rate penalty weight S(7,7) [-] *)
    cMPC_Umin7 : REAL := 0.0000; (* Lower box limit u_min[7] *)
    cMPC_Umax7 : REAL := 100.0000; (* Upper box limit u_max[7] *)
    cMPC_DUmax7 : REAL := 8.0000; (* Max per-step slew rate du_max[7] *)
    rMPC_URef7 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[7] *)
    cMPC_Q8 : REAL := 40.0000; (* State tracking weight Q(8,8) [-] *)
    cMPC_P8 : REAL := 80.0000; (* Terminal Riccati weight P(8,8) [-] *)
    cMPC_R8 : REAL := 0.2500; (* Control effort weight R(8,8) [-] *)
    cMPC_S8 : REAL := 0.4000; (* Slew-rate penalty weight S(8,8) [-] *)
    cMPC_Umin8 : REAL := 4.0000; (* Lower box limit u_min[8] *)
    cMPC_Umax8 : REAL := 8.5000; (* Upper box limit u_max[8] *)
    cMPC_DUmax8 : REAL := 0.2500; (* Max per-step slew rate du_max[8] *)
    rMPC_URef8 : REAL := 0.0; (* Steady-state feedforward control reference u_ref[8] *)
    rMPC_AlphaStep : REAL := 0.00045; (* PGD fixed step size alpha [-] *)
    rMPC_Disturb1 : REAL := 0.0; (* Estimated forming disturbance on slide pos [mm] *)
    rMPC_Disturb2 : REAL := 0.0; (* Estimated forming disturbance on slide vel [mm/s] *)
    rMPC_Disturb5 : REAL := 0.0; (* Estimated cushion oil compressibility disturbance [bar] *)
    rMPC_GradNorm : REAL := 0.0; (* KKT projected gradient L2 residual [-] *)
    rMPC_CostStage : REAL := 0.0; (* Stage quadratic cost accumulator [-] *)
    rMPC_CostTerm : REAL := 0.0; (* Terminal quadratic cost accumulator [-] *)
    rMPC_CostSlew : REAL := 0.0; (* Control slew quadratic cost accumulator [-] *)
    rMPC_X_k0_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=0 *)
    rMPC_Xref_k0_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=0 *)
    rMPC_Lam_k0_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=0 *)
    rMPC_X_k0_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=0 *)
    rMPC_Xref_k0_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=0 *)
    rMPC_Lam_k0_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=0 *)
    rMPC_X_k0_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=0 *)
    rMPC_Xref_k0_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=0 *)
    rMPC_Lam_k0_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=0 *)
    rMPC_X_k0_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=0 *)
    rMPC_Xref_k0_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=0 *)
    rMPC_Lam_k0_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=0 *)
    rMPC_X_k0_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=0 *)
    rMPC_Xref_k0_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=0 *)
    rMPC_Lam_k0_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=0 *)
    rMPC_X_k0_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=0 *)
    rMPC_Xref_k0_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=0 *)
    rMPC_Lam_k0_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=0 *)
    rMPC_X_k0_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=0 *)
    rMPC_Xref_k0_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=0 *)
    rMPC_Lam_k0_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=0 *)
    rMPC_X_k0_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=0 *)
    rMPC_Xref_k0_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=0 *)
    rMPC_Lam_k0_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=0 *)
    rMPC_X_k1_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=1 *)
    rMPC_Xref_k1_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=1 *)
    rMPC_Lam_k1_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=1 *)
    rMPC_X_k1_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=1 *)
    rMPC_Xref_k1_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=1 *)
    rMPC_Lam_k1_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=1 *)
    rMPC_X_k1_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=1 *)
    rMPC_Xref_k1_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=1 *)
    rMPC_Lam_k1_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=1 *)
    rMPC_X_k1_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=1 *)
    rMPC_Xref_k1_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=1 *)
    rMPC_Lam_k1_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=1 *)
    rMPC_X_k1_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=1 *)
    rMPC_Xref_k1_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=1 *)
    rMPC_Lam_k1_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=1 *)
    rMPC_X_k1_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=1 *)
    rMPC_Xref_k1_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=1 *)
    rMPC_Lam_k1_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=1 *)
    rMPC_X_k1_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=1 *)
    rMPC_Xref_k1_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=1 *)
    rMPC_Lam_k1_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=1 *)
    rMPC_X_k1_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=1 *)
    rMPC_Xref_k1_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=1 *)
    rMPC_Lam_k1_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=1 *)
    rMPC_X_k2_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=2 *)
    rMPC_Xref_k2_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=2 *)
    rMPC_Lam_k2_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=2 *)
    rMPC_X_k2_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=2 *)
    rMPC_Xref_k2_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=2 *)
    rMPC_Lam_k2_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=2 *)
    rMPC_X_k2_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=2 *)
    rMPC_Xref_k2_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=2 *)
    rMPC_Lam_k2_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=2 *)
    rMPC_X_k2_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=2 *)
    rMPC_Xref_k2_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=2 *)
    rMPC_Lam_k2_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=2 *)
    rMPC_X_k2_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=2 *)
    rMPC_Xref_k2_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=2 *)
    rMPC_Lam_k2_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=2 *)
    rMPC_X_k2_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=2 *)
    rMPC_Xref_k2_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=2 *)
    rMPC_Lam_k2_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=2 *)
    rMPC_X_k2_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=2 *)
    rMPC_Xref_k2_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=2 *)
    rMPC_Lam_k2_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=2 *)
    rMPC_X_k2_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=2 *)
    rMPC_Xref_k2_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=2 *)
    rMPC_Lam_k2_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=2 *)
    rMPC_X_k3_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=3 *)
    rMPC_Xref_k3_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=3 *)
    rMPC_Lam_k3_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=3 *)
    rMPC_X_k3_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=3 *)
    rMPC_Xref_k3_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=3 *)
    rMPC_Lam_k3_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=3 *)
    rMPC_X_k3_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=3 *)
    rMPC_Xref_k3_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=3 *)
    rMPC_Lam_k3_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=3 *)
    rMPC_X_k3_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=3 *)
    rMPC_Xref_k3_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=3 *)
    rMPC_Lam_k3_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=3 *)
    rMPC_X_k3_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=3 *)
    rMPC_Xref_k3_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=3 *)
    rMPC_Lam_k3_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=3 *)
    rMPC_X_k3_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=3 *)
    rMPC_Xref_k3_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=3 *)
    rMPC_Lam_k3_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=3 *)
    rMPC_X_k3_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=3 *)
    rMPC_Xref_k3_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=3 *)
    rMPC_Lam_k3_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=3 *)
    rMPC_X_k3_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=3 *)
    rMPC_Xref_k3_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=3 *)
    rMPC_Lam_k3_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=3 *)
    rMPC_X_k4_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=4 *)
    rMPC_Xref_k4_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=4 *)
    rMPC_Lam_k4_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=4 *)
    rMPC_X_k4_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=4 *)
    rMPC_Xref_k4_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=4 *)
    rMPC_Lam_k4_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=4 *)
    rMPC_X_k4_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=4 *)
    rMPC_Xref_k4_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=4 *)
    rMPC_Lam_k4_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=4 *)
    rMPC_X_k4_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=4 *)
    rMPC_Xref_k4_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=4 *)
    rMPC_Lam_k4_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=4 *)
    rMPC_X_k4_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=4 *)
    rMPC_Xref_k4_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=4 *)
    rMPC_Lam_k4_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=4 *)
    rMPC_X_k4_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=4 *)
    rMPC_Xref_k4_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=4 *)
    rMPC_Lam_k4_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=4 *)
    rMPC_X_k4_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=4 *)
    rMPC_Xref_k4_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=4 *)
    rMPC_Lam_k4_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=4 *)
    rMPC_X_k4_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=4 *)
    rMPC_Xref_k4_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=4 *)
    rMPC_Lam_k4_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=4 *)
    rMPC_X_k5_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=5 *)
    rMPC_Xref_k5_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=5 *)
    rMPC_Lam_k5_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=5 *)
    rMPC_X_k5_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=5 *)
    rMPC_Xref_k5_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=5 *)
    rMPC_Lam_k5_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=5 *)
    rMPC_X_k5_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=5 *)
    rMPC_Xref_k5_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=5 *)
    rMPC_Lam_k5_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=5 *)
    rMPC_X_k5_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=5 *)
    rMPC_Xref_k5_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=5 *)
    rMPC_Lam_k5_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=5 *)
    rMPC_X_k5_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=5 *)
    rMPC_Xref_k5_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=5 *)
    rMPC_Lam_k5_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=5 *)
    rMPC_X_k5_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=5 *)
    rMPC_Xref_k5_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=5 *)
    rMPC_Lam_k5_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=5 *)
    rMPC_X_k5_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=5 *)
    rMPC_Xref_k5_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=5 *)
    rMPC_Lam_k5_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=5 *)
    rMPC_X_k5_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=5 *)
    rMPC_Xref_k5_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=5 *)
    rMPC_Lam_k5_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=5 *)
    rMPC_X_k6_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=6 *)
    rMPC_Xref_k6_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=6 *)
    rMPC_Lam_k6_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=6 *)
    rMPC_X_k6_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=6 *)
    rMPC_Xref_k6_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=6 *)
    rMPC_Lam_k6_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=6 *)
    rMPC_X_k6_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=6 *)
    rMPC_Xref_k6_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=6 *)
    rMPC_Lam_k6_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=6 *)
    rMPC_X_k6_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=6 *)
    rMPC_Xref_k6_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=6 *)
    rMPC_Lam_k6_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=6 *)
    rMPC_X_k6_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=6 *)
    rMPC_Xref_k6_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=6 *)
    rMPC_Lam_k6_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=6 *)
    rMPC_X_k6_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=6 *)
    rMPC_Xref_k6_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=6 *)
    rMPC_Lam_k6_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=6 *)
    rMPC_X_k6_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=6 *)
    rMPC_Xref_k6_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=6 *)
    rMPC_Lam_k6_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=6 *)
    rMPC_X_k6_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=6 *)
    rMPC_Xref_k6_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=6 *)
    rMPC_Lam_k6_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=6 *)
    rMPC_X_k7_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=7 *)
    rMPC_Xref_k7_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=7 *)
    rMPC_Lam_k7_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=7 *)
    rMPC_X_k7_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=7 *)
    rMPC_Xref_k7_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=7 *)
    rMPC_Lam_k7_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=7 *)
    rMPC_X_k7_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=7 *)
    rMPC_Xref_k7_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=7 *)
    rMPC_Lam_k7_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=7 *)
    rMPC_X_k7_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=7 *)
    rMPC_Xref_k7_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=7 *)
    rMPC_Lam_k7_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=7 *)
    rMPC_X_k7_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=7 *)
    rMPC_Xref_k7_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=7 *)
    rMPC_Lam_k7_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=7 *)
    rMPC_X_k7_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=7 *)
    rMPC_Xref_k7_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=7 *)
    rMPC_Lam_k7_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=7 *)
    rMPC_X_k7_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=7 *)
    rMPC_Xref_k7_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=7 *)
    rMPC_Lam_k7_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=7 *)
    rMPC_X_k7_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=7 *)
    rMPC_Xref_k7_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=7 *)
    rMPC_Lam_k7_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=7 *)
    rMPC_X_k8_1 : REAL := 0.0; (* Predicted state x_1 at horizon step k=8 *)
    rMPC_Xref_k8_1 : REAL := 0.0; (* Reference state x_ref_1 at horizon step k=8 *)
    rMPC_Lam_k8_1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=8 *)
    rMPC_X_k8_2 : REAL := 0.0; (* Predicted state x_2 at horizon step k=8 *)
    rMPC_Xref_k8_2 : REAL := 0.0; (* Reference state x_ref_2 at horizon step k=8 *)
    rMPC_Lam_k8_2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=8 *)
    rMPC_X_k8_3 : REAL := 0.0; (* Predicted state x_3 at horizon step k=8 *)
    rMPC_Xref_k8_3 : REAL := 0.0; (* Reference state x_ref_3 at horizon step k=8 *)
    rMPC_Lam_k8_3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=8 *)
    rMPC_X_k8_4 : REAL := 0.0; (* Predicted state x_4 at horizon step k=8 *)
    rMPC_Xref_k8_4 : REAL := 0.0; (* Reference state x_ref_4 at horizon step k=8 *)
    rMPC_Lam_k8_4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=8 *)
    rMPC_X_k8_5 : REAL := 0.0; (* Predicted state x_5 at horizon step k=8 *)
    rMPC_Xref_k8_5 : REAL := 0.0; (* Reference state x_ref_5 at horizon step k=8 *)
    rMPC_Lam_k8_5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=8 *)
    rMPC_X_k8_6 : REAL := 0.0; (* Predicted state x_6 at horizon step k=8 *)
    rMPC_Xref_k8_6 : REAL := 0.0; (* Reference state x_ref_6 at horizon step k=8 *)
    rMPC_Lam_k8_6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=8 *)
    rMPC_X_k8_7 : REAL := 0.0; (* Predicted state x_7 at horizon step k=8 *)
    rMPC_Xref_k8_7 : REAL := 0.0; (* Reference state x_ref_7 at horizon step k=8 *)
    rMPC_Lam_k8_7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=8 *)
    rMPC_X_k8_8 : REAL := 0.0; (* Predicted state x_8 at horizon step k=8 *)
    rMPC_Xref_k8_8 : REAL := 0.0; (* Reference state x_ref_8 at horizon step k=8 *)
    rMPC_Lam_k8_8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=8 *)
    rMPC_U_k0_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=0 *)
    rMPC_G_k0_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=0 *)
    rMPC_U_k0_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=0 *)
    rMPC_G_k0_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=0 *)
    rMPC_U_k0_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=0 *)
    rMPC_G_k0_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=0 *)
    rMPC_U_k0_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=0 *)
    rMPC_G_k0_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=0 *)
    rMPC_U_k0_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=0 *)
    rMPC_G_k0_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=0 *)
    rMPC_U_k0_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=0 *)
    rMPC_G_k0_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=0 *)
    rMPC_U_k0_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=0 *)
    rMPC_G_k0_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=0 *)
    rMPC_U_k0_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=0 *)
    rMPC_G_k0_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=0 *)
    rMPC_U_k1_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=1 *)
    rMPC_G_k1_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=1 *)
    rMPC_U_k1_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=1 *)
    rMPC_G_k1_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=1 *)
    rMPC_U_k1_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=1 *)
    rMPC_G_k1_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=1 *)
    rMPC_U_k1_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=1 *)
    rMPC_G_k1_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=1 *)
    rMPC_U_k1_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=1 *)
    rMPC_G_k1_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=1 *)
    rMPC_U_k1_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=1 *)
    rMPC_G_k1_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=1 *)
    rMPC_U_k1_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=1 *)
    rMPC_G_k1_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=1 *)
    rMPC_U_k1_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=1 *)
    rMPC_G_k1_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=1 *)
    rMPC_U_k2_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=2 *)
    rMPC_G_k2_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=2 *)
    rMPC_U_k2_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=2 *)
    rMPC_G_k2_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=2 *)
    rMPC_U_k2_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=2 *)
    rMPC_G_k2_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=2 *)
    rMPC_U_k2_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=2 *)
    rMPC_G_k2_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=2 *)
    rMPC_U_k2_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=2 *)
    rMPC_G_k2_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=2 *)
    rMPC_U_k2_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=2 *)
    rMPC_G_k2_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=2 *)
    rMPC_U_k2_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=2 *)
    rMPC_G_k2_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=2 *)
    rMPC_U_k2_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=2 *)
    rMPC_G_k2_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=2 *)
    rMPC_U_k3_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=3 *)
    rMPC_G_k3_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=3 *)
    rMPC_U_k3_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=3 *)
    rMPC_G_k3_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=3 *)
    rMPC_U_k3_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=3 *)
    rMPC_G_k3_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=3 *)
    rMPC_U_k3_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=3 *)
    rMPC_G_k3_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=3 *)
    rMPC_U_k3_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=3 *)
    rMPC_G_k3_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=3 *)
    rMPC_U_k3_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=3 *)
    rMPC_G_k3_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=3 *)
    rMPC_U_k3_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=3 *)
    rMPC_G_k3_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=3 *)
    rMPC_U_k3_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=3 *)
    rMPC_G_k3_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=3 *)
    rMPC_U_k4_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=4 *)
    rMPC_G_k4_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=4 *)
    rMPC_U_k4_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=4 *)
    rMPC_G_k4_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=4 *)
    rMPC_U_k4_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=4 *)
    rMPC_G_k4_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=4 *)
    rMPC_U_k4_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=4 *)
    rMPC_G_k4_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=4 *)
    rMPC_U_k4_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=4 *)
    rMPC_G_k4_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=4 *)
    rMPC_U_k4_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=4 *)
    rMPC_G_k4_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=4 *)
    rMPC_U_k4_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=4 *)
    rMPC_G_k4_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=4 *)
    rMPC_U_k4_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=4 *)
    rMPC_G_k4_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=4 *)
    rMPC_U_k5_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=5 *)
    rMPC_G_k5_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=5 *)
    rMPC_U_k5_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=5 *)
    rMPC_G_k5_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=5 *)
    rMPC_U_k5_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=5 *)
    rMPC_G_k5_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=5 *)
    rMPC_U_k5_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=5 *)
    rMPC_G_k5_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=5 *)
    rMPC_U_k5_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=5 *)
    rMPC_G_k5_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=5 *)
    rMPC_U_k5_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=5 *)
    rMPC_G_k5_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=5 *)
    rMPC_U_k5_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=5 *)
    rMPC_G_k5_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=5 *)
    rMPC_U_k5_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=5 *)
    rMPC_G_k5_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=5 *)
    rMPC_U_k6_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=6 *)
    rMPC_G_k6_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=6 *)
    rMPC_U_k6_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=6 *)
    rMPC_G_k6_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=6 *)
    rMPC_U_k6_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=6 *)
    rMPC_G_k6_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=6 *)
    rMPC_U_k6_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=6 *)
    rMPC_G_k6_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=6 *)
    rMPC_U_k6_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=6 *)
    rMPC_G_k6_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=6 *)
    rMPC_U_k6_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=6 *)
    rMPC_G_k6_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=6 *)
    rMPC_U_k6_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=6 *)
    rMPC_G_k6_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=6 *)
    rMPC_U_k6_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=6 *)
    rMPC_G_k6_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=6 *)
    rMPC_U_k7_1 : REAL := 0.0; (* Decision control u_1 at horizon step k=7 *)
    rMPC_G_k7_1 : REAL := 0.0; (* Objective gradient dJ/du_1 at horizon step k=7 *)
    rMPC_U_k7_2 : REAL := 0.0; (* Decision control u_2 at horizon step k=7 *)
    rMPC_G_k7_2 : REAL := 0.0; (* Objective gradient dJ/du_2 at horizon step k=7 *)
    rMPC_U_k7_3 : REAL := 0.0; (* Decision control u_3 at horizon step k=7 *)
    rMPC_G_k7_3 : REAL := 0.0; (* Objective gradient dJ/du_3 at horizon step k=7 *)
    rMPC_U_k7_4 : REAL := 0.0; (* Decision control u_4 at horizon step k=7 *)
    rMPC_G_k7_4 : REAL := 0.0; (* Objective gradient dJ/du_4 at horizon step k=7 *)
    rMPC_U_k7_5 : REAL := 0.0; (* Decision control u_5 at horizon step k=7 *)
    rMPC_G_k7_5 : REAL := 0.0; (* Objective gradient dJ/du_5 at horizon step k=7 *)
    rMPC_U_k7_6 : REAL := 0.0; (* Decision control u_6 at horizon step k=7 *)
    rMPC_G_k7_6 : REAL := 0.0; (* Objective gradient dJ/du_6 at horizon step k=7 *)
    rMPC_U_k7_7 : REAL := 0.0; (* Decision control u_7 at horizon step k=7 *)
    rMPC_G_k7_7 : REAL := 0.0; (* Objective gradient dJ/du_7 at horizon step k=7 *)
    rMPC_U_k7_8 : REAL := 0.0; (* Decision control u_8 at horizon step k=7 *)
    rMPC_G_k7_8 : REAL := 0.0; (* Objective gradient dJ/du_8 at horizon step k=7 *)

    (* === PHASE 4: 17-STATE OMAC PACKML FSM & 5-STATION TRANSFER SEQUENCER === *)
    iPackMLPrevState : INT := 0; (* Previous scan PackML state for transition edge detection *)
    rPackMLStateDwell_ms : REAL := 0.0; (* Time elapsed in current PackML state [ms] *)
    rPreChargeDwell_ms : REAL := 0.0; (* Hydraulic & servo DC-bus precharge timer [ms] *)
    rStoppingCoastTime_ms : REAL := 0.0; (* Controlled deceleration to TDC timer [ms] *)
    rAbortBrakeTime_ms : REAL := 0.0; (* Emergency Category 1/0 stopping timer [ms] *)
    rDieChangeTimer_ms : REAL := 0.0; (* Automated bolster/die change step timer [ms] *)
    bStopAtTDCRequested : BOOL := FALSE; (* Latched request to stop cleanly at 0.0 deg TDC *)
    bSingleStrokeActive : BOOL := FALSE; (* Single-stroke cycle armed flag *)
    bSingleStrokeDone : BOOL := FALSE; (* Single-stroke cycle completed TDC arrival flag *)
    bPendulumReversing : BOOL := FALSE; (* Pendulum tryout forward/reverse toggle flag *)
    bStn1_PartTracked : BOOL := FALSE; (* Station 1 shift-register virtual part occupied *)
    rStn1_PeakLoad_kN : REAL := 0.0; (* Station 1 estimated forming contribution [kN] *)
    bStn1_MissingPartFault : BOOL := FALSE; (* Station 1 unexpected part loss *)
    bStn1_OverfeedFault : BOOL := FALSE; (* Station 1 unexpected part still present *)
    bStn2_PartTracked : BOOL := FALSE; (* Station 2 shift-register virtual part occupied *)
    rStn2_PeakLoad_kN : REAL := 0.0; (* Station 2 estimated forming contribution [kN] *)
    bStn2_MissingPartFault : BOOL := FALSE; (* Station 2 unexpected part loss *)
    bStn2_OverfeedFault : BOOL := FALSE; (* Station 2 unexpected part still present *)
    bStn3_PartTracked : BOOL := FALSE; (* Station 3 shift-register virtual part occupied *)
    rStn3_PeakLoad_kN : REAL := 0.0; (* Station 3 estimated forming contribution [kN] *)
    bStn3_MissingPartFault : BOOL := FALSE; (* Station 3 unexpected part loss *)
    bStn3_OverfeedFault : BOOL := FALSE; (* Station 3 unexpected part still present *)
    bStn4_PartTracked : BOOL := FALSE; (* Station 4 shift-register virtual part occupied *)
    rStn4_PeakLoad_kN : REAL := 0.0; (* Station 4 estimated forming contribution [kN] *)
    bStn4_MissingPartFault : BOOL := FALSE; (* Station 4 unexpected part loss *)
    bStn4_OverfeedFault : BOOL := FALSE; (* Station 4 unexpected part still present *)
    bStn5_PartTracked : BOOL := FALSE; (* Station 5 shift-register virtual part occupied *)
    rStn5_PeakLoad_kN : REAL := 0.0; (* Station 5 estimated forming contribution [kN] *)
    bStn5_MissingPartFault : BOOL := FALSE; (* Station 5 unexpected part loss *)
    bStn5_OverfeedFault : BOOL := FALSE; (* Station 5 unexpected part still present *)
    iTransferCyclePhase : INT := 0; (* 0=HomeWait, 1=UnclampReturn, 2=PickClamp, 3=LiftAdvance, 4=PlaceRelease *)
    bTransferPartConfirmed : BOOL := FALSE; (* All occupied stations verified prior to downstroke *)
    rTransferWindowStart_deg : REAL := 235.0; (* Crank angle opening transfer window [deg] *)
    rTransferWindowEnd_deg : REAL := 115.0; (* Crank angle closing transfer window [deg] *)

    (* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE (32 TAGS) === *)
    bALM_TOTAL_TONNAGE_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_TOTAL_TONNAGE_HH *)
    bALM_TOTAL_TONNAGE_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_TOTAL_TONNAGE_HH *)
    bALM_TOTAL_TONNAGE_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_TOTAL_TONNAGE_HH *)
    bALM_TOTAL_TONNAGE_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_TOTAL_TONNAGE_HH *)
    rALM_TOTAL_TONNAGE_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_TOTAL_TONNAGE_HH [ms] *)
    rALM_TOTAL_TONNAGE_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_TOTAL_TONNAGE_HH [ms] *)
    bALM_TOTAL_TONNAGE_H_Raw : BOOL := FALSE; (* Raw comparator state for ALM_TOTAL_TONNAGE_H *)
    bALM_TOTAL_TONNAGE_H_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_TOTAL_TONNAGE_H *)
    bALM_TOTAL_TONNAGE_H_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_TOTAL_TONNAGE_H *)
    bALM_TOTAL_TONNAGE_H_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_TOTAL_TONNAGE_H *)
    rALM_TOTAL_TONNAGE_H_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_TOTAL_TONNAGE_H [ms] *)
    rALM_TOTAL_TONNAGE_H_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_TOTAL_TONNAGE_H [ms] *)
    bALM_CORNER_FL_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CORNER_FL_HH *)
    bALM_CORNER_FL_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CORNER_FL_HH *)
    bALM_CORNER_FL_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CORNER_FL_HH *)
    bALM_CORNER_FL_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CORNER_FL_HH *)
    rALM_CORNER_FL_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CORNER_FL_HH [ms] *)
    rALM_CORNER_FL_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CORNER_FL_HH [ms] *)
    bALM_CORNER_FR_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CORNER_FR_HH *)
    bALM_CORNER_FR_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CORNER_FR_HH *)
    bALM_CORNER_FR_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CORNER_FR_HH *)
    bALM_CORNER_FR_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CORNER_FR_HH *)
    rALM_CORNER_FR_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CORNER_FR_HH [ms] *)
    rALM_CORNER_FR_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CORNER_FR_HH [ms] *)
    bALM_CORNER_RL_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CORNER_RL_HH *)
    bALM_CORNER_RL_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CORNER_RL_HH *)
    bALM_CORNER_RL_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CORNER_RL_HH *)
    bALM_CORNER_RL_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CORNER_RL_HH *)
    rALM_CORNER_RL_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CORNER_RL_HH [ms] *)
    rALM_CORNER_RL_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CORNER_RL_HH [ms] *)
    bALM_CORNER_RR_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CORNER_RR_HH *)
    bALM_CORNER_RR_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CORNER_RR_HH *)
    bALM_CORNER_RR_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CORNER_RR_HH *)
    bALM_CORNER_RR_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CORNER_RR_HH *)
    rALM_CORNER_RR_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CORNER_RR_HH [ms] *)
    rALM_CORNER_RR_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CORNER_RR_HH [ms] *)
    bALM_ECC_MOMENT_X_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_ECC_MOMENT_X_HH *)
    bALM_ECC_MOMENT_X_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_ECC_MOMENT_X_HH *)
    bALM_ECC_MOMENT_X_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_ECC_MOMENT_X_HH *)
    bALM_ECC_MOMENT_X_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_ECC_MOMENT_X_HH *)
    rALM_ECC_MOMENT_X_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_ECC_MOMENT_X_HH [ms] *)
    rALM_ECC_MOMENT_X_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_ECC_MOMENT_X_HH [ms] *)
    bALM_ECC_MOMENT_Y_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_ECC_MOMENT_Y_HH *)
    bALM_ECC_MOMENT_Y_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_ECC_MOMENT_Y_HH *)
    bALM_ECC_MOMENT_Y_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_ECC_MOMENT_Y_HH *)
    bALM_ECC_MOMENT_Y_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_ECC_MOMENT_Y_HH *)
    rALM_ECC_MOMENT_Y_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_ECC_MOMENT_Y_HH [ms] *)
    rALM_ECC_MOMENT_Y_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_ECC_MOMENT_Y_HH [ms] *)
    bALM_CUSH_PRESS_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CUSH_PRESS_HH *)
    bALM_CUSH_PRESS_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CUSH_PRESS_HH *)
    bALM_CUSH_PRESS_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CUSH_PRESS_HH *)
    bALM_CUSH_PRESS_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CUSH_PRESS_HH *)
    rALM_CUSH_PRESS_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CUSH_PRESS_HH [ms] *)
    rALM_CUSH_PRESS_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CUSH_PRESS_HH [ms] *)
    bALM_CUSH_PRESS_LL_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CUSH_PRESS_LL *)
    bALM_CUSH_PRESS_LL_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CUSH_PRESS_LL *)
    bALM_CUSH_PRESS_LL_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CUSH_PRESS_LL *)
    bALM_CUSH_PRESS_LL_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CUSH_PRESS_LL *)
    rALM_CUSH_PRESS_LL_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CUSH_PRESS_LL [ms] *)
    rALM_CUSH_PRESS_LL_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CUSH_PRESS_LL [ms] *)
    bALM_CUSH_N2_L_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CUSH_N2_L *)
    bALM_CUSH_N2_L_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CUSH_N2_L *)
    bALM_CUSH_N2_L_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CUSH_N2_L *)
    bALM_CUSH_N2_L_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CUSH_N2_L *)
    rALM_CUSH_N2_L_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CUSH_N2_L [ms] *)
    rALM_CUSH_N2_L_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CUSH_N2_L [ms] *)
    bALM_CUSH_N2_H_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CUSH_N2_H *)
    bALM_CUSH_N2_H_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CUSH_N2_H *)
    bALM_CUSH_N2_H_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CUSH_N2_H *)
    bALM_CUSH_N2_H_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CUSH_N2_H *)
    rALM_CUSH_N2_H_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CUSH_N2_H [ms] *)
    rALM_CUSH_N2_H_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CUSH_N2_H [ms] *)
    bALM_TRANS_X_SYNC_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_TRANS_X_SYNC_HH *)
    bALM_TRANS_X_SYNC_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_TRANS_X_SYNC_HH *)
    bALM_TRANS_X_SYNC_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_TRANS_X_SYNC_HH *)
    bALM_TRANS_X_SYNC_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_TRANS_X_SYNC_HH *)
    rALM_TRANS_X_SYNC_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_TRANS_X_SYNC_HH [ms] *)
    rALM_TRANS_X_SYNC_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_TRANS_X_SYNC_HH [ms] *)
    bALM_TRANS_X_SYNC_H_Raw : BOOL := FALSE; (* Raw comparator state for ALM_TRANS_X_SYNC_H *)
    bALM_TRANS_X_SYNC_H_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_TRANS_X_SYNC_H *)
    bALM_TRANS_X_SYNC_H_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_TRANS_X_SYNC_H *)
    bALM_TRANS_X_SYNC_H_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_TRANS_X_SYNC_H *)
    rALM_TRANS_X_SYNC_H_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_TRANS_X_SYNC_H [ms] *)
    rALM_TRANS_X_SYNC_H_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_TRANS_X_SYNC_H [ms] *)
    bALM_TRANS_Z_SYNC_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_TRANS_Z_SYNC_HH *)
    bALM_TRANS_Z_SYNC_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_TRANS_Z_SYNC_HH *)
    bALM_TRANS_Z_SYNC_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_TRANS_Z_SYNC_HH *)
    bALM_TRANS_Z_SYNC_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_TRANS_Z_SYNC_HH *)
    rALM_TRANS_Z_SYNC_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_TRANS_Z_SYNC_HH [ms] *)
    rALM_TRANS_Z_SYNC_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_TRANS_Z_SYNC_HH [ms] *)
    bALM_TRANS_Z_SYNC_H_Raw : BOOL := FALSE; (* Raw comparator state for ALM_TRANS_Z_SYNC_H *)
    bALM_TRANS_Z_SYNC_H_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_TRANS_Z_SYNC_H *)
    bALM_TRANS_Z_SYNC_H_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_TRANS_Z_SYNC_H *)
    bALM_TRANS_Z_SYNC_H_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_TRANS_Z_SYNC_H *)
    rALM_TRANS_Z_SYNC_H_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_TRANS_Z_SYNC_H [ms] *)
    rALM_TRANS_Z_SYNC_H_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_TRANS_Z_SYNC_H [ms] *)
    bALM_HYD_SYS_LL_Raw : BOOL := FALSE; (* Raw comparator state for ALM_HYD_SYS_LL *)
    bALM_HYD_SYS_LL_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_HYD_SYS_LL *)
    bALM_HYD_SYS_LL_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_HYD_SYS_LL *)
    bALM_HYD_SYS_LL_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_HYD_SYS_LL *)
    rALM_HYD_SYS_LL_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_HYD_SYS_LL [ms] *)
    rALM_HYD_SYS_LL_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_HYD_SYS_LL [ms] *)
    bALM_HYD_SYS_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_HYD_SYS_HH *)
    bALM_HYD_SYS_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_HYD_SYS_HH *)
    bALM_HYD_SYS_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_HYD_SYS_HH *)
    bALM_HYD_SYS_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_HYD_SYS_HH *)
    rALM_HYD_SYS_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_HYD_SYS_HH [ms] *)
    rALM_HYD_SYS_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_HYD_SYS_HH [ms] *)
    bALM_SERVO_TORQUE_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_SERVO_TORQUE_HH *)
    bALM_SERVO_TORQUE_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_SERVO_TORQUE_HH *)
    bALM_SERVO_TORQUE_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_SERVO_TORQUE_HH *)
    bALM_SERVO_TORQUE_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_SERVO_TORQUE_HH *)
    rALM_SERVO_TORQUE_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_SERVO_TORQUE_HH [ms] *)
    rALM_SERVO_TORQUE_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_SERVO_TORQUE_HH [ms] *)
    bALM_DC_BUS_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_DC_BUS_HH *)
    bALM_DC_BUS_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_DC_BUS_HH *)
    bALM_DC_BUS_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_DC_BUS_HH *)
    bALM_DC_BUS_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_DC_BUS_HH *)
    rALM_DC_BUS_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_DC_BUS_HH [ms] *)
    rALM_DC_BUS_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_DC_BUS_HH [ms] *)
    bALM_DC_BUS_LL_Raw : BOOL := FALSE; (* Raw comparator state for ALM_DC_BUS_LL *)
    bALM_DC_BUS_LL_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_DC_BUS_LL *)
    bALM_DC_BUS_LL_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_DC_BUS_LL *)
    bALM_DC_BUS_LL_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_DC_BUS_LL *)
    rALM_DC_BUS_LL_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_DC_BUS_LL [ms] *)
    rALM_DC_BUS_LL_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_DC_BUS_LL [ms] *)
    bALM_MOTOR_TEMP_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_MOTOR_TEMP_HH *)
    bALM_MOTOR_TEMP_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_MOTOR_TEMP_HH *)
    bALM_MOTOR_TEMP_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_MOTOR_TEMP_HH *)
    bALM_MOTOR_TEMP_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_MOTOR_TEMP_HH *)
    rALM_MOTOR_TEMP_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_MOTOR_TEMP_HH [ms] *)
    rALM_MOTOR_TEMP_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_MOTOR_TEMP_HH [ms] *)
    bALM_MOTOR_TEMP_H_Raw : BOOL := FALSE; (* Raw comparator state for ALM_MOTOR_TEMP_H *)
    bALM_MOTOR_TEMP_H_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_MOTOR_TEMP_H *)
    bALM_MOTOR_TEMP_H_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_MOTOR_TEMP_H *)
    bALM_MOTOR_TEMP_H_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_MOTOR_TEMP_H *)
    rALM_MOTOR_TEMP_H_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_MOTOR_TEMP_H [ms] *)
    rALM_MOTOR_TEMP_H_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_MOTOR_TEMP_H [ms] *)
    bALM_ECC_BRG_TEMP_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_ECC_BRG_TEMP_HH *)
    bALM_ECC_BRG_TEMP_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_ECC_BRG_TEMP_HH *)
    bALM_ECC_BRG_TEMP_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_ECC_BRG_TEMP_HH *)
    bALM_ECC_BRG_TEMP_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_ECC_BRG_TEMP_HH *)
    rALM_ECC_BRG_TEMP_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_ECC_BRG_TEMP_HH [ms] *)
    rALM_ECC_BRG_TEMP_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_ECC_BRG_TEMP_HH [ms] *)
    bALM_GEAR_LUBE_LL_Raw : BOOL := FALSE; (* Raw comparator state for ALM_GEAR_LUBE_LL *)
    bALM_GEAR_LUBE_LL_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_GEAR_LUBE_LL *)
    bALM_GEAR_LUBE_LL_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_GEAR_LUBE_LL *)
    bALM_GEAR_LUBE_LL_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_GEAR_LUBE_LL *)
    rALM_GEAR_LUBE_LL_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_GEAR_LUBE_LL [ms] *)
    rALM_GEAR_LUBE_LL_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_GEAR_LUBE_LL [ms] *)
    bALM_COUNTERBAL_LL_Raw : BOOL := FALSE; (* Raw comparator state for ALM_COUNTERBAL_LL *)
    bALM_COUNTERBAL_LL_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_COUNTERBAL_LL *)
    bALM_COUNTERBAL_LL_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_COUNTERBAL_LL *)
    bALM_COUNTERBAL_LL_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_COUNTERBAL_LL *)
    rALM_COUNTERBAL_LL_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_COUNTERBAL_LL [ms] *)
    rALM_COUNTERBAL_LL_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_COUNTERBAL_LL [ms] *)
    bALM_COUNTERBAL_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_COUNTERBAL_HH *)
    bALM_COUNTERBAL_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_COUNTERBAL_HH *)
    bALM_COUNTERBAL_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_COUNTERBAL_HH *)
    bALM_COUNTERBAL_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_COUNTERBAL_HH *)
    rALM_COUNTERBAL_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_COUNTERBAL_HH [ms] *)
    rALM_COUNTERBAL_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_COUNTERBAL_HH [ms] *)
    bALM_DIE_LUBE_L_Raw : BOOL := FALSE; (* Raw comparator state for ALM_DIE_LUBE_L *)
    bALM_DIE_LUBE_L_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_DIE_LUBE_L *)
    bALM_DIE_LUBE_L_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_DIE_LUBE_L *)
    bALM_DIE_LUBE_L_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_DIE_LUBE_L *)
    rALM_DIE_LUBE_L_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_DIE_LUBE_L [ms] *)
    rALM_DIE_LUBE_L_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_DIE_LUBE_L [ms] *)
    bALM_DOUBLE_BLANK_HH_Raw : BOOL := FALSE; (* Raw comparator state for ALM_DOUBLE_BLANK_HH *)
    bALM_DOUBLE_BLANK_HH_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_DOUBLE_BLANK_HH *)
    bALM_DOUBLE_BLANK_HH_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_DOUBLE_BLANK_HH *)
    bALM_DOUBLE_BLANK_HH_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_DOUBLE_BLANK_HH *)
    rALM_DOUBLE_BLANK_HH_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_DOUBLE_BLANK_HH [ms] *)
    rALM_DOUBLE_BLANK_HH_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_DOUBLE_BLANK_HH [ms] *)
    bALM_CROWN_TEMP_H_Raw : BOOL := FALSE; (* Raw comparator state for ALM_CROWN_TEMP_H *)
    bALM_CROWN_TEMP_H_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_CROWN_TEMP_H *)
    bALM_CROWN_TEMP_H_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_CROWN_TEMP_H *)
    bALM_CROWN_TEMP_H_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_CROWN_TEMP_H *)
    rALM_CROWN_TEMP_H_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_CROWN_TEMP_H [ms] *)
    rALM_CROWN_TEMP_H_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_CROWN_TEMP_H [ms] *)
    bALM_SPC_TONNAGE_CPK_L_Raw : BOOL := FALSE; (* Raw comparator state for ALM_SPC_TONNAGE_CPK_L *)
    bALM_SPC_TONNAGE_CPK_L_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_SPC_TONNAGE_CPK_L *)
    bALM_SPC_TONNAGE_CPK_L_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_SPC_TONNAGE_CPK_L *)
    bALM_SPC_TONNAGE_CPK_L_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_SPC_TONNAGE_CPK_L *)
    rALM_SPC_TONNAGE_CPK_L_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_SPC_TONNAGE_CPK_L [ms] *)
    rALM_SPC_TONNAGE_CPK_L_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_SPC_TONNAGE_CPK_L [ms] *)
    bALM_SPC_BDC_CPK_L_Raw : BOOL := FALSE; (* Raw comparator state for ALM_SPC_BDC_CPK_L *)
    bALM_SPC_BDC_CPK_L_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for ALM_SPC_BDC_CPK_L *)
    bALM_SPC_BDC_CPK_L_Unack : BOOL := FALSE; (* Unacknowledged latch for ALM_SPC_BDC_CPK_L *)
    bALM_SPC_BDC_CPK_L_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for ALM_SPC_BDC_CPK_L *)
    rALM_SPC_BDC_CPK_L_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for ALM_SPC_BDC_CPK_L [ms] *)
    rALM_SPC_BDC_CPK_L_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for ALM_SPC_BDC_CPK_L [ms] *)
    iActiveAlarmCount : INT := 0; (* Count of currently active ISA-18.2 alarms *)
    iHighestActivePrio : INT := 99; (* Highest active alarm severity 1=Crit..4=Adv, 99=None *)
    rFirstOutTimestamp_ms : REAL := 0.0; (* Scan uptime when first-out fault latched [ms] *)

    (* === PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS) === *)
    rSIF_EStop_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Master Dual-Channel E-Stop Loop [ms] *)
    bSIF_EStop_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Master Dual-Channel E-Stop Loop *)
    bSIF_EStop_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Master Dual-Channel E-Stop Loop *)
    rSIF_AOPDFront_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Front Type 4 Light Curtain [ms] *)
    bSIF_AOPDFront_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Front Type 4 Light Curtain *)
    bSIF_AOPDFront_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Front Type 4 Light Curtain *)
    rSIF_AOPDRear_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Rear Type 4 Light Curtain [ms] *)
    bSIF_AOPDRear_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Rear Type 4 Light Curtain *)
    bSIF_AOPDRear_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Rear Type 4 Light Curtain *)
    rSIF_GuardDoors_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Die Area Interlocked Guard Doors [ms] *)
    bSIF_GuardDoors_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Die Area Interlocked Guard Doors *)
    bSIF_GuardDoors_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Die Area Interlocked Guard Doors *)
    rSIF_DualValve_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Dual Clutch/Brake Safety Valve Feedback [ms] *)
    bSIF_DualValve_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Dual Clutch/Brake Safety Valve Feedback *)
    bSIF_DualValve_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Dual Clutch/Brake Safety Valve Feedback *)
    rSIF_WedgeLocks_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Mechanical Ram Locking Wedge Blocks [ms] *)
    bSIF_WedgeLocks_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Mechanical Ram Locking Wedge Blocks *)
    bSIF_WedgeLocks_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Mechanical Ram Locking Wedge Blocks *)
    rSIF_BolsterClamp_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: Moving Bolster Hydraulic Clamps [ms] *)
    bSIF_BolsterClamp_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: Moving Bolster Hydraulic Clamps *)
    bSIF_BolsterClamp_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: Moving Bolster Hydraulic Clamps *)
    rSIF_BrakeStopTmr_ms : REAL := 0.0; (* Dynamic stopping time monitor [ms] (limit <= 120 ms) *)
    rSIF_StopStartAngle_deg : REAL := 0.0; (* Crank angle captured when Stop Cat 0/1 issued [deg] *)
    rSIF_BrakeOverrun_deg : REAL := 0.0; (* Measured overrun angle during brake test [deg] *)
    bSIF_BrakeTestFault : BOOL := FALSE; (* Latched stopping time/angle violation *)
    bSIF_DualValveCycleCheckOK : BOOL := TRUE; (* Per-stroke dynamic dual-valve spool check *)
    bSIF_OverTonnageHardwareTrip : BOOL := FALSE; (* Instantaneous > 26250 kN or > 3500 kNm safety trip *)
    bSIF_SLS_SpeedViolation : BOOL := FALSE; (* Safe Limited Speed > 10 spm during setup/inching *)
    bPrevSafetyResetPulse : BOOL := FALSE; (* Edge detector for safety reset button *)
    rSIF_DiagnosticCoverage_Pct : REAL := 99.4; (* Online estimated PL e Diagnostic Coverage DCavg [%] *)

    (* === PHASE 7: ROLLING 50-STROKE SPC (Cp/Cpk/NELSON) & 32-BIT TELEMETRY === *)
    iSPC_HeadIdx : INT := 0; (* Circular buffer head index 0..49 *)
    iSPC_SampleCount : INT := 0; (* Valid samples accumulated 0..50 *)
    arrSPC_Tonnage_kN : ARRAY[0..49] OF REAL; (* 50-stroke rolling total tonnage buffer [kN] *)
    arrSPC_BDCPos_mm : ARRAY[0..49] OF REAL; (* 50-stroke rolling BDC position buffer [mm] *)
    arrSPC_CushForce_kN : ARRAY[0..49] OF REAL; (* 50-stroke rolling cushion force buffer [kN] *)
    arrSPC_TransXErr_mm : ARRAY[0..49] OF REAL; (* 50-stroke rolling transfer sync error buffer [mm] *)
    arrSPC_StrokeRate_spm : ARRAY[0..49] OF REAL; (* 50-stroke rolling stroke rate buffer [spm] *)
    arrSPC_EccMomX_kNm : ARRAY[0..49] OF REAL; (* 50-stroke rolling eccentric moment buffer [kNm] *)
    rSPC_TonMean_kN : REAL := 18500.0; (* Mean tonnage over 50 strokes [kN] *)
    rSPC_TonStd_kN : REAL := 120.0; (* Std deviation tonnage over 50 strokes [kN] *)
    rSPC_TonCp : REAL := 2.00; (* Process capability Cp for tonnage [-] *)
    rSPC_BDCMean_mm : REAL := 800.0; (* Mean BDC position over 50 strokes [mm] *)
    rSPC_BDCStd_mm : REAL := 0.015; (* Std deviation BDC position over 50 strokes [mm] *)
    rSPC_BDCCp : REAL := 2.00; (* Process capability Cp for BDC position [-] *)
    rSPC_CushMean_kN : REAL := 400.0; (* Mean die cushion force over 50 strokes [kN] *)
    rSPC_CushStd_kN : REAL := 4.5; (* Std deviation cushion force [kN] *)
    rSPC_CushCpk : REAL := 1.85; (* Cushion blank-holder Cpk [-] *)
    rSPC_TransXMean_mm : REAL := 0.020; (* Mean peak transfer X sync error [mm] *)
    bSPC_NelsonRule1 : BOOL := FALSE; (* Nelson Rule 1: Point outside 3-sigma control limit *)
    bSPC_NelsonRule2 : BOOL := FALSE; (* Nelson Rule 2: 9 consecutive points same side of mean *)
    bSPC_NelsonRule3 : BOOL := FALSE; (* Nelson Rule 3: 6 consecutive points monotonically trending *)
    udiTotalStrokeCount : UDINT := 0; (* Lifetime/batch good production stroke counter [-] *)
    udiScrapRejectCount : UDINT := 0; (* Rejected strokes due to double-blank/tonnage/sync fault [-] *)
    rTotalRegenEnergy_kJ : REAL := 0.0; (* Cumulative DC-bus regenerated braking energy [kJ] *)
    rInstantPower_kW : REAL := 0.0; (* Instantaneous main servo electrical power [kW] *)
    rOEE_Availability_Pct : REAL := 100.0; (* Real-time OEE Availability factor [%] *)
    rOEE_Performance_Pct : REAL := 100.0; (* Real-time OEE Performance factor [%] *)
    rOEE_Quality_Pct : REAL := 100.0; (* Real-time OEE Quality factor [%] *)
    iLoopIdx : INT := 0; (* General bounded loop index *)
    rTempSumA : REAL := 0.0; (* General numerical accumulator A *)
    rTempSumB : REAL := 0.0; (* General numerical accumulator B *)
    rTempVarA : REAL := 0.0; (* General numerical scratch variable A *)
    rTempVarB : REAL := 0.0; (* General numerical scratch variable B *)
    rTempVarC : REAL := 0.0; (* General numerical scratch variable C *)
    rTempMin : REAL := 0.0; (* General scalar minimum helper *)
    rTempMax : REAL := 0.0; (* General scalar maximum helper *)
END_VAR

(* ============================================================================================================ *)
(* INITIALIZATION, SCAN TIMING & STROKE BOUNDARY CAPTURE                                                        *)
(* ============================================================================================================ *)
IF NOT bInitialized THEN
    FOR iLoopIdx := 0 TO 49 DO
        arrSPC_Tonnage_kN[iLoopIdx] := 18500.0;
        arrSPC_BDCPos_mm[iLoopIdx] := 800.0;
        arrSPC_CushForce_kN[iLoopIdx] := 400.0;
        arrSPC_TransXErr_mm[iLoopIdx] := 0.015;
        arrSPC_StrokeRate_spm[iLoopIdx] := 28.0;
        arrSPC_EccMomX_kNm[iLoopIdx] := 120.0;
    END_FOR;
    rObs_x1 := 0.0;
    rObs_x2 := 0.0;
    rObs_x3 := 0.0;
    rObs_x4 := 0.0;
    rObs_x5 := 120.0;
    rObs_x6 := 0.0;
    rObs_x7 := 0.0;
    rObs_x8 := 0.0;
    iPackMLState := 2; (* Start cleanly in PackML STOPPED state *)
    iPackMLPrevState := 2;
    bInitialized := TRUE;
END_IF;

IF rCycleTime_ms >= 0.5 AND rCycleTime_ms <= 20.0 THEN
    rTs_sec := rCycleTime_ms * 0.001;
ELSE
    rTs_sec := 0.002;
END_IF;
udiScanCounter := udiScanCounter + 1;
rPressUpTime_hr := rPressUpTime_hr + (rTs_sec / 3600.0);

IF NOT bEnable THEN
    rCmdMainServoTorque_Pct := 0.0;
    rCmdMainServoSpeed_deg_s := 0.0;
    rCmdCushionValve_Pct := 0.0;
    rCmdTransferXVel_mm_s := 0.0;
    rCmdTransferZVel_mm_s := 0.0;
    bCmdDualSafetyValveOut := FALSE;
    bCmdSafeTorqueOff := TRUE;
    bReadyForAuto := FALSE;
    bCycleRunning := FALSE;
    RETURN;
END_IF;

(* ============================================================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                 *)
(* ============================================================================================================ *)
iTMR_DegradedTriadCount := 0;
bTMR_CriticalLoss := FALSE;

(* --- TMR TRIAD 01: Main Slide Vertical Linear Position [mm] (Range -5.0..825.0 [mm], Tol 0.25 [mm], Debounce 20.0 [ms]) --- *)
rTMR_SlidePos_PrevVoted := rTMR_SlidePos_Voted;
bTMR_SlidePos_ValidA := (rSlidePos_ChA_mm >= -5.000) AND (rSlidePos_ChA_mm <= 825.000);
bTMR_SlidePos_ValidB := (rSlidePos_ChB_mm >= -5.000) AND (rSlidePos_ChB_mm <= 825.000);
bTMR_SlidePos_ValidC := (rSlidePos_ChC_mm >= -5.000) AND (rSlidePos_ChC_mm <= 825.000);

rTMR_SlidePos_DiffAB := ABS(rSlidePos_ChA_mm - rSlidePos_ChB_mm);
rTMR_SlidePos_DiffBC := ABS(rSlidePos_ChB_mm - rSlidePos_ChC_mm);
rTMR_SlidePos_DiffAC := ABS(rSlidePos_ChA_mm - rSlidePos_ChC_mm);

(* Pairwise Discrepancy Persistence Timers for SlidePos [mm] *)
IF bTMR_SlidePos_ValidA AND bTMR_SlidePos_ValidB AND (rTMR_SlidePos_DiffAB > 0.2500) THEN
    rTMR_SlidePos_TmrAB_ms := rTMR_SlidePos_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_SlidePos_TmrAB_ms > 0.0 THEN
        rTMR_SlidePos_TmrAB_ms := MAX(0.0, rTMR_SlidePos_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_SlidePos_ValidB AND bTMR_SlidePos_ValidC AND (rTMR_SlidePos_DiffBC > 0.2500) THEN
    rTMR_SlidePos_TmrBC_ms := rTMR_SlidePos_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_SlidePos_TmrBC_ms > 0.0 THEN
        rTMR_SlidePos_TmrBC_ms := MAX(0.0, rTMR_SlidePos_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_SlidePos_ValidA AND bTMR_SlidePos_ValidC AND (rTMR_SlidePos_DiffAC > 0.2500) THEN
    rTMR_SlidePos_TmrAC_ms := rTMR_SlidePos_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_SlidePos_TmrAC_ms > 0.0 THEN
        rTMR_SlidePos_TmrAC_ms := MAX(0.0, rTMR_SlidePos_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_SlidePos_ValidA) OR ((rTMR_SlidePos_TmrAB_ms >= 20.00) AND (rTMR_SlidePos_TmrAC_ms >= 20.00) AND (rTMR_SlidePos_TmrBC_ms < 20.00)) THEN
    bTMR_SlidePos_FaultA := TRUE;
END_IF;
IF (NOT bTMR_SlidePos_ValidB) OR ((rTMR_SlidePos_TmrAB_ms >= 20.00) AND (rTMR_SlidePos_TmrBC_ms >= 20.00) AND (rTMR_SlidePos_TmrAC_ms < 20.00)) THEN
    bTMR_SlidePos_FaultB := TRUE;
END_IF;
IF (NOT bTMR_SlidePos_ValidC) OR ((rTMR_SlidePos_TmrAC_ms >= 20.00) AND (rTMR_SlidePos_TmrBC_ms >= 20.00) AND (rTMR_SlidePos_TmrAB_ms < 20.00)) THEN
    bTMR_SlidePos_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_SlidePos_ValidA AND (rTMR_SlidePos_DiffAB <= 0.2500 OR rTMR_SlidePos_DiffAC <= 0.2500) THEN
        bTMR_SlidePos_FaultA := FALSE;
    END_IF;
    IF bTMR_SlidePos_ValidB AND (rTMR_SlidePos_DiffAB <= 0.2500 OR rTMR_SlidePos_DiffBC <= 0.2500) THEN
        bTMR_SlidePos_FaultB := FALSE;
    END_IF;
    IF bTMR_SlidePos_ValidC AND (rTMR_SlidePos_DiffAC <= 0.2500 OR rTMR_SlidePos_DiffBC <= 0.2500) THEN
        bTMR_SlidePos_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_SlidePos_FaultA) AND (NOT bTMR_SlidePos_FaultB) AND (NOT bTMR_SlidePos_FaultC) THEN
    iTMR_SlidePos_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rSlidePos_ChA_mm >= rSlidePos_ChB_mm) AND (rSlidePos_ChA_mm <= rSlidePos_ChC_mm)) OR ((rSlidePos_ChA_mm >= rSlidePos_ChC_mm) AND (rSlidePos_ChA_mm <= rSlidePos_ChB_mm)) THEN
        rTempVarA := rSlidePos_ChA_mm;
    ELSIF ((rSlidePos_ChB_mm >= rSlidePos_ChA_mm) AND (rSlidePos_ChB_mm <= rSlidePos_ChC_mm)) OR ((rSlidePos_ChB_mm >= rSlidePos_ChC_mm) AND (rSlidePos_ChB_mm <= rSlidePos_ChA_mm)) THEN
        rTempVarA := rSlidePos_ChB_mm;
    ELSE
        rTempVarA := rSlidePos_ChC_mm;
    END_IF;
    rTMR_SlidePos_BumplessBias := rTMR_SlidePos_BumplessBias * 0.90;
    rTMR_SlidePos_Voted := rTempVarA + rTMR_SlidePos_BumplessBias;
ELSIF (NOT bTMR_SlidePos_FaultA) AND (NOT bTMR_SlidePos_FaultB) AND bTMR_SlidePos_FaultC THEN
    iTMR_SlidePos_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rSlidePos_ChA_mm + rSlidePos_ChB_mm);
    IF rTMR_SlidePos_TmrAB_ms < 20.00 THEN
        rTMR_SlidePos_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_SlidePos_PrevVoted);
    ELSE
        rTMR_SlidePos_Voted := rTMR_SlidePos_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_SlidePos_FaultA) AND bTMR_SlidePos_FaultB AND (NOT bTMR_SlidePos_FaultC) THEN
    iTMR_SlidePos_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rSlidePos_ChA_mm + rSlidePos_ChC_mm);
    IF rTMR_SlidePos_TmrAC_ms < 20.00 THEN
        rTMR_SlidePos_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_SlidePos_PrevVoted);
    ELSE
        rTMR_SlidePos_Voted := rTMR_SlidePos_PrevVoted;
    END_IF;
ELSIF bTMR_SlidePos_FaultA AND (NOT bTMR_SlidePos_FaultB) AND (NOT bTMR_SlidePos_FaultC) THEN
    iTMR_SlidePos_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rSlidePos_ChB_mm + rSlidePos_ChC_mm);
    IF rTMR_SlidePos_TmrBC_ms < 20.00 THEN
        rTMR_SlidePos_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_SlidePos_PrevVoted);
    ELSE
        rTMR_SlidePos_Voted := rTMR_SlidePos_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_SlidePos_FaultA) AND bTMR_SlidePos_FaultB AND bTMR_SlidePos_FaultC THEN
    iTMR_SlidePos_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_SlidePos_Voted := (0.70 * rSlidePos_ChA_mm) + (0.30 * rTMR_SlidePos_PrevVoted);
ELSIF bTMR_SlidePos_FaultA AND (NOT bTMR_SlidePos_FaultB) AND bTMR_SlidePos_FaultC THEN
    iTMR_SlidePos_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_SlidePos_Voted := (0.70 * rSlidePos_ChB_mm) + (0.30 * rTMR_SlidePos_PrevVoted);
ELSIF bTMR_SlidePos_FaultA AND bTMR_SlidePos_FaultB AND (NOT bTMR_SlidePos_FaultC) THEN
    iTMR_SlidePos_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_SlidePos_Voted := (0.70 * rSlidePos_ChC_mm) + (0.30 * rTMR_SlidePos_PrevVoted);
ELSE
    iTMR_SlidePos_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_SlidePos_Voted := 0.000;
END_IF;
rVotedSlidePos_mm := rTMR_SlidePos_Voted;

(* --- TMR TRIAD 02: Main Eccentric Crank Resolver Angle [deg] (Range 0.0..360.0 [deg], Tol 0.5 [deg], Debounce 16.0 [ms]) --- *)
rTMR_CrankAngle_PrevVoted := rTMR_CrankAngle_Voted;
bTMR_CrankAngle_ValidA := (rCrankAngle_ChA_deg >= 0.000) AND (rCrankAngle_ChA_deg <= 360.000);
bTMR_CrankAngle_ValidB := (rCrankAngle_ChB_deg >= 0.000) AND (rCrankAngle_ChB_deg <= 360.000);
bTMR_CrankAngle_ValidC := (rCrankAngle_ChC_deg >= 0.000) AND (rCrankAngle_ChC_deg <= 360.000);

(* Angular modular difference handling on 0..360 [deg] resolver *)
rTempVarA := ABS(rCrankAngle_ChA_deg - rCrankAngle_ChB_deg);
IF rTempVarA > 180.0 THEN
    rTempVarA := 360.0 - rTempVarA;
END_IF;
rTMR_CrankAngle_DiffAB := rTempVarA;
rTempVarB := ABS(rCrankAngle_ChB_deg - rCrankAngle_ChC_deg);
IF rTempVarB > 180.0 THEN
    rTempVarB := 360.0 - rTempVarB;
END_IF;
rTMR_CrankAngle_DiffBC := rTempVarB;
rTempVarC := ABS(rCrankAngle_ChA_deg - rCrankAngle_ChC_deg);
IF rTempVarC > 180.0 THEN
    rTempVarC := 360.0 - rTempVarC;
END_IF;
rTMR_CrankAngle_DiffAC := rTempVarC;

(* Pairwise Discrepancy Persistence Timers for CrankAngle [deg] *)
IF bTMR_CrankAngle_ValidA AND bTMR_CrankAngle_ValidB AND (rTMR_CrankAngle_DiffAB > 0.5000) THEN
    rTMR_CrankAngle_TmrAB_ms := rTMR_CrankAngle_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_CrankAngle_TmrAB_ms > 0.0 THEN
        rTMR_CrankAngle_TmrAB_ms := MAX(0.0, rTMR_CrankAngle_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CrankAngle_ValidB AND bTMR_CrankAngle_ValidC AND (rTMR_CrankAngle_DiffBC > 0.5000) THEN
    rTMR_CrankAngle_TmrBC_ms := rTMR_CrankAngle_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CrankAngle_TmrBC_ms > 0.0 THEN
        rTMR_CrankAngle_TmrBC_ms := MAX(0.0, rTMR_CrankAngle_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CrankAngle_ValidA AND bTMR_CrankAngle_ValidC AND (rTMR_CrankAngle_DiffAC > 0.5000) THEN
    rTMR_CrankAngle_TmrAC_ms := rTMR_CrankAngle_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CrankAngle_TmrAC_ms > 0.0 THEN
        rTMR_CrankAngle_TmrAC_ms := MAX(0.0, rTMR_CrankAngle_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_CrankAngle_ValidA) OR ((rTMR_CrankAngle_TmrAB_ms >= 16.00) AND (rTMR_CrankAngle_TmrAC_ms >= 16.00) AND (rTMR_CrankAngle_TmrBC_ms < 16.00)) THEN
    bTMR_CrankAngle_FaultA := TRUE;
END_IF;
IF (NOT bTMR_CrankAngle_ValidB) OR ((rTMR_CrankAngle_TmrAB_ms >= 16.00) AND (rTMR_CrankAngle_TmrBC_ms >= 16.00) AND (rTMR_CrankAngle_TmrAC_ms < 16.00)) THEN
    bTMR_CrankAngle_FaultB := TRUE;
END_IF;
IF (NOT bTMR_CrankAngle_ValidC) OR ((rTMR_CrankAngle_TmrAC_ms >= 16.00) AND (rTMR_CrankAngle_TmrBC_ms >= 16.00) AND (rTMR_CrankAngle_TmrAB_ms < 16.00)) THEN
    bTMR_CrankAngle_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_CrankAngle_ValidA AND (rTMR_CrankAngle_DiffAB <= 0.5000 OR rTMR_CrankAngle_DiffAC <= 0.5000) THEN
        bTMR_CrankAngle_FaultA := FALSE;
    END_IF;
    IF bTMR_CrankAngle_ValidB AND (rTMR_CrankAngle_DiffAB <= 0.5000 OR rTMR_CrankAngle_DiffBC <= 0.5000) THEN
        bTMR_CrankAngle_FaultB := FALSE;
    END_IF;
    IF bTMR_CrankAngle_ValidC AND (rTMR_CrankAngle_DiffAC <= 0.5000 OR rTMR_CrankAngle_DiffBC <= 0.5000) THEN
        bTMR_CrankAngle_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_CrankAngle_FaultA) AND (NOT bTMR_CrankAngle_FaultB) AND (NOT bTMR_CrankAngle_FaultC) THEN
    iTMR_CrankAngle_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rCrankAngle_ChA_deg >= rCrankAngle_ChB_deg) AND (rCrankAngle_ChA_deg <= rCrankAngle_ChC_deg)) OR ((rCrankAngle_ChA_deg >= rCrankAngle_ChC_deg) AND (rCrankAngle_ChA_deg <= rCrankAngle_ChB_deg)) THEN
        rTempVarA := rCrankAngle_ChA_deg;
    ELSIF ((rCrankAngle_ChB_deg >= rCrankAngle_ChA_deg) AND (rCrankAngle_ChB_deg <= rCrankAngle_ChC_deg)) OR ((rCrankAngle_ChB_deg >= rCrankAngle_ChC_deg) AND (rCrankAngle_ChB_deg <= rCrankAngle_ChA_deg)) THEN
        rTempVarA := rCrankAngle_ChB_deg;
    ELSE
        rTempVarA := rCrankAngle_ChC_deg;
    END_IF;
    rTMR_CrankAngle_BumplessBias := rTMR_CrankAngle_BumplessBias * 0.90;
    rTMR_CrankAngle_Voted := rTempVarA + rTMR_CrankAngle_BumplessBias;
ELSIF (NOT bTMR_CrankAngle_FaultA) AND (NOT bTMR_CrankAngle_FaultB) AND bTMR_CrankAngle_FaultC THEN
    iTMR_CrankAngle_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rCrankAngle_ChA_deg + rCrankAngle_ChB_deg);
    IF rTMR_CrankAngle_TmrAB_ms < 16.00 THEN
        rTMR_CrankAngle_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CrankAngle_PrevVoted);
    ELSE
        rTMR_CrankAngle_Voted := rTMR_CrankAngle_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CrankAngle_FaultA) AND bTMR_CrankAngle_FaultB AND (NOT bTMR_CrankAngle_FaultC) THEN
    iTMR_CrankAngle_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rCrankAngle_ChA_deg + rCrankAngle_ChC_deg);
    IF rTMR_CrankAngle_TmrAC_ms < 16.00 THEN
        rTMR_CrankAngle_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CrankAngle_PrevVoted);
    ELSE
        rTMR_CrankAngle_Voted := rTMR_CrankAngle_PrevVoted;
    END_IF;
ELSIF bTMR_CrankAngle_FaultA AND (NOT bTMR_CrankAngle_FaultB) AND (NOT bTMR_CrankAngle_FaultC) THEN
    iTMR_CrankAngle_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rCrankAngle_ChB_deg + rCrankAngle_ChC_deg);
    IF rTMR_CrankAngle_TmrBC_ms < 16.00 THEN
        rTMR_CrankAngle_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CrankAngle_PrevVoted);
    ELSE
        rTMR_CrankAngle_Voted := rTMR_CrankAngle_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CrankAngle_FaultA) AND bTMR_CrankAngle_FaultB AND bTMR_CrankAngle_FaultC THEN
    iTMR_CrankAngle_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CrankAngle_Voted := (0.70 * rCrankAngle_ChA_deg) + (0.30 * rTMR_CrankAngle_PrevVoted);
ELSIF bTMR_CrankAngle_FaultA AND (NOT bTMR_CrankAngle_FaultB) AND bTMR_CrankAngle_FaultC THEN
    iTMR_CrankAngle_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CrankAngle_Voted := (0.70 * rCrankAngle_ChB_deg) + (0.30 * rTMR_CrankAngle_PrevVoted);
ELSIF bTMR_CrankAngle_FaultA AND bTMR_CrankAngle_FaultB AND (NOT bTMR_CrankAngle_FaultC) THEN
    iTMR_CrankAngle_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CrankAngle_Voted := (0.70 * rCrankAngle_ChC_deg) + (0.30 * rTMR_CrankAngle_PrevVoted);
ELSE
    iTMR_CrankAngle_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_CrankAngle_Voted := 0.000;
END_IF;
rVotedCrankAngle_deg := rTMR_CrankAngle_Voted;

(* --- TMR TRIAD 03: Die Cushion Hydraulic Cylinder Pressure [bar] (Range 0.0..320.0 [bar], Tol 4.5 [bar], Debounce 30.0 [ms]) --- *)
rTMR_CushPress_PrevVoted := rTMR_CushPress_Voted;
bTMR_CushPress_ValidA := (rCushPress_ChA_bar >= 0.000) AND (rCushPress_ChA_bar <= 320.000);
bTMR_CushPress_ValidB := (rCushPress_ChB_bar >= 0.000) AND (rCushPress_ChB_bar <= 320.000);
bTMR_CushPress_ValidC := (rCushPress_ChC_bar >= 0.000) AND (rCushPress_ChC_bar <= 320.000);

rTMR_CushPress_DiffAB := ABS(rCushPress_ChA_bar - rCushPress_ChB_bar);
rTMR_CushPress_DiffBC := ABS(rCushPress_ChB_bar - rCushPress_ChC_bar);
rTMR_CushPress_DiffAC := ABS(rCushPress_ChA_bar - rCushPress_ChC_bar);

(* Pairwise Discrepancy Persistence Timers for CushPress [bar] *)
IF bTMR_CushPress_ValidA AND bTMR_CushPress_ValidB AND (rTMR_CushPress_DiffAB > 4.5000) THEN
    rTMR_CushPress_TmrAB_ms := rTMR_CushPress_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_CushPress_TmrAB_ms > 0.0 THEN
        rTMR_CushPress_TmrAB_ms := MAX(0.0, rTMR_CushPress_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CushPress_ValidB AND bTMR_CushPress_ValidC AND (rTMR_CushPress_DiffBC > 4.5000) THEN
    rTMR_CushPress_TmrBC_ms := rTMR_CushPress_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CushPress_TmrBC_ms > 0.0 THEN
        rTMR_CushPress_TmrBC_ms := MAX(0.0, rTMR_CushPress_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CushPress_ValidA AND bTMR_CushPress_ValidC AND (rTMR_CushPress_DiffAC > 4.5000) THEN
    rTMR_CushPress_TmrAC_ms := rTMR_CushPress_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CushPress_TmrAC_ms > 0.0 THEN
        rTMR_CushPress_TmrAC_ms := MAX(0.0, rTMR_CushPress_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_CushPress_ValidA) OR ((rTMR_CushPress_TmrAB_ms >= 30.00) AND (rTMR_CushPress_TmrAC_ms >= 30.00) AND (rTMR_CushPress_TmrBC_ms < 30.00)) THEN
    bTMR_CushPress_FaultA := TRUE;
END_IF;
IF (NOT bTMR_CushPress_ValidB) OR ((rTMR_CushPress_TmrAB_ms >= 30.00) AND (rTMR_CushPress_TmrBC_ms >= 30.00) AND (rTMR_CushPress_TmrAC_ms < 30.00)) THEN
    bTMR_CushPress_FaultB := TRUE;
END_IF;
IF (NOT bTMR_CushPress_ValidC) OR ((rTMR_CushPress_TmrAC_ms >= 30.00) AND (rTMR_CushPress_TmrBC_ms >= 30.00) AND (rTMR_CushPress_TmrAB_ms < 30.00)) THEN
    bTMR_CushPress_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_CushPress_ValidA AND (rTMR_CushPress_DiffAB <= 4.5000 OR rTMR_CushPress_DiffAC <= 4.5000) THEN
        bTMR_CushPress_FaultA := FALSE;
    END_IF;
    IF bTMR_CushPress_ValidB AND (rTMR_CushPress_DiffAB <= 4.5000 OR rTMR_CushPress_DiffBC <= 4.5000) THEN
        bTMR_CushPress_FaultB := FALSE;
    END_IF;
    IF bTMR_CushPress_ValidC AND (rTMR_CushPress_DiffAC <= 4.5000 OR rTMR_CushPress_DiffBC <= 4.5000) THEN
        bTMR_CushPress_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_CushPress_FaultA) AND (NOT bTMR_CushPress_FaultB) AND (NOT bTMR_CushPress_FaultC) THEN
    iTMR_CushPress_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rCushPress_ChA_bar >= rCushPress_ChB_bar) AND (rCushPress_ChA_bar <= rCushPress_ChC_bar)) OR ((rCushPress_ChA_bar >= rCushPress_ChC_bar) AND (rCushPress_ChA_bar <= rCushPress_ChB_bar)) THEN
        rTempVarA := rCushPress_ChA_bar;
    ELSIF ((rCushPress_ChB_bar >= rCushPress_ChA_bar) AND (rCushPress_ChB_bar <= rCushPress_ChC_bar)) OR ((rCushPress_ChB_bar >= rCushPress_ChC_bar) AND (rCushPress_ChB_bar <= rCushPress_ChA_bar)) THEN
        rTempVarA := rCushPress_ChB_bar;
    ELSE
        rTempVarA := rCushPress_ChC_bar;
    END_IF;
    rTMR_CushPress_BumplessBias := rTMR_CushPress_BumplessBias * 0.90;
    rTMR_CushPress_Voted := rTempVarA + rTMR_CushPress_BumplessBias;
ELSIF (NOT bTMR_CushPress_FaultA) AND (NOT bTMR_CushPress_FaultB) AND bTMR_CushPress_FaultC THEN
    iTMR_CushPress_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rCushPress_ChA_bar + rCushPress_ChB_bar);
    IF rTMR_CushPress_TmrAB_ms < 30.00 THEN
        rTMR_CushPress_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CushPress_PrevVoted);
    ELSE
        rTMR_CushPress_Voted := rTMR_CushPress_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CushPress_FaultA) AND bTMR_CushPress_FaultB AND (NOT bTMR_CushPress_FaultC) THEN
    iTMR_CushPress_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rCushPress_ChA_bar + rCushPress_ChC_bar);
    IF rTMR_CushPress_TmrAC_ms < 30.00 THEN
        rTMR_CushPress_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CushPress_PrevVoted);
    ELSE
        rTMR_CushPress_Voted := rTMR_CushPress_PrevVoted;
    END_IF;
ELSIF bTMR_CushPress_FaultA AND (NOT bTMR_CushPress_FaultB) AND (NOT bTMR_CushPress_FaultC) THEN
    iTMR_CushPress_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rCushPress_ChB_bar + rCushPress_ChC_bar);
    IF rTMR_CushPress_TmrBC_ms < 30.00 THEN
        rTMR_CushPress_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CushPress_PrevVoted);
    ELSE
        rTMR_CushPress_Voted := rTMR_CushPress_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CushPress_FaultA) AND bTMR_CushPress_FaultB AND bTMR_CushPress_FaultC THEN
    iTMR_CushPress_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CushPress_Voted := (0.70 * rCushPress_ChA_bar) + (0.30 * rTMR_CushPress_PrevVoted);
ELSIF bTMR_CushPress_FaultA AND (NOT bTMR_CushPress_FaultB) AND bTMR_CushPress_FaultC THEN
    iTMR_CushPress_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CushPress_Voted := (0.70 * rCushPress_ChB_bar) + (0.30 * rTMR_CushPress_PrevVoted);
ELSIF bTMR_CushPress_FaultA AND bTMR_CushPress_FaultB AND (NOT bTMR_CushPress_FaultC) THEN
    iTMR_CushPress_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CushPress_Voted := (0.70 * rCushPress_ChC_bar) + (0.30 * rTMR_CushPress_PrevVoted);
ELSE
    iTMR_CushPress_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_CushPress_Voted := 0.000;
END_IF;
rVotedCushionPress_bar := rTMR_CushPress_Voted;

(* --- TMR TRIAD 04: Transfer Feeder Bar X-Axis Advance Position [mm] (Range -50.0..1250.0 [mm], Tol 0.1 [mm], Debounce 12.0 [ms]) --- *)
rTMR_TransX_PrevVoted := rTMR_TransX_Voted;
bTMR_TransX_ValidA := (rTransXPos_ChA_mm >= -50.000) AND (rTransXPos_ChA_mm <= 1250.000);
bTMR_TransX_ValidB := (rTransXPos_ChB_mm >= -50.000) AND (rTransXPos_ChB_mm <= 1250.000);
bTMR_TransX_ValidC := (rTransXPos_ChC_mm >= -50.000) AND (rTransXPos_ChC_mm <= 1250.000);

rTMR_TransX_DiffAB := ABS(rTransXPos_ChA_mm - rTransXPos_ChB_mm);
rTMR_TransX_DiffBC := ABS(rTransXPos_ChB_mm - rTransXPos_ChC_mm);
rTMR_TransX_DiffAC := ABS(rTransXPos_ChA_mm - rTransXPos_ChC_mm);

(* Pairwise Discrepancy Persistence Timers for TransX [mm] *)
IF bTMR_TransX_ValidA AND bTMR_TransX_ValidB AND (rTMR_TransX_DiffAB > 0.1000) THEN
    rTMR_TransX_TmrAB_ms := rTMR_TransX_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_TransX_TmrAB_ms > 0.0 THEN
        rTMR_TransX_TmrAB_ms := MAX(0.0, rTMR_TransX_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_TransX_ValidB AND bTMR_TransX_ValidC AND (rTMR_TransX_DiffBC > 0.1000) THEN
    rTMR_TransX_TmrBC_ms := rTMR_TransX_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_TransX_TmrBC_ms > 0.0 THEN
        rTMR_TransX_TmrBC_ms := MAX(0.0, rTMR_TransX_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_TransX_ValidA AND bTMR_TransX_ValidC AND (rTMR_TransX_DiffAC > 0.1000) THEN
    rTMR_TransX_TmrAC_ms := rTMR_TransX_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_TransX_TmrAC_ms > 0.0 THEN
        rTMR_TransX_TmrAC_ms := MAX(0.0, rTMR_TransX_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_TransX_ValidA) OR ((rTMR_TransX_TmrAB_ms >= 12.00) AND (rTMR_TransX_TmrAC_ms >= 12.00) AND (rTMR_TransX_TmrBC_ms < 12.00)) THEN
    bTMR_TransX_FaultA := TRUE;
END_IF;
IF (NOT bTMR_TransX_ValidB) OR ((rTMR_TransX_TmrAB_ms >= 12.00) AND (rTMR_TransX_TmrBC_ms >= 12.00) AND (rTMR_TransX_TmrAC_ms < 12.00)) THEN
    bTMR_TransX_FaultB := TRUE;
END_IF;
IF (NOT bTMR_TransX_ValidC) OR ((rTMR_TransX_TmrAC_ms >= 12.00) AND (rTMR_TransX_TmrBC_ms >= 12.00) AND (rTMR_TransX_TmrAB_ms < 12.00)) THEN
    bTMR_TransX_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_TransX_ValidA AND (rTMR_TransX_DiffAB <= 0.1000 OR rTMR_TransX_DiffAC <= 0.1000) THEN
        bTMR_TransX_FaultA := FALSE;
    END_IF;
    IF bTMR_TransX_ValidB AND (rTMR_TransX_DiffAB <= 0.1000 OR rTMR_TransX_DiffBC <= 0.1000) THEN
        bTMR_TransX_FaultB := FALSE;
    END_IF;
    IF bTMR_TransX_ValidC AND (rTMR_TransX_DiffAC <= 0.1000 OR rTMR_TransX_DiffBC <= 0.1000) THEN
        bTMR_TransX_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_TransX_FaultA) AND (NOT bTMR_TransX_FaultB) AND (NOT bTMR_TransX_FaultC) THEN
    iTMR_TransX_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rTransXPos_ChA_mm >= rTransXPos_ChB_mm) AND (rTransXPos_ChA_mm <= rTransXPos_ChC_mm)) OR ((rTransXPos_ChA_mm >= rTransXPos_ChC_mm) AND (rTransXPos_ChA_mm <= rTransXPos_ChB_mm)) THEN
        rTempVarA := rTransXPos_ChA_mm;
    ELSIF ((rTransXPos_ChB_mm >= rTransXPos_ChA_mm) AND (rTransXPos_ChB_mm <= rTransXPos_ChC_mm)) OR ((rTransXPos_ChB_mm >= rTransXPos_ChC_mm) AND (rTransXPos_ChB_mm <= rTransXPos_ChA_mm)) THEN
        rTempVarA := rTransXPos_ChB_mm;
    ELSE
        rTempVarA := rTransXPos_ChC_mm;
    END_IF;
    rTMR_TransX_BumplessBias := rTMR_TransX_BumplessBias * 0.90;
    rTMR_TransX_Voted := rTempVarA + rTMR_TransX_BumplessBias;
ELSIF (NOT bTMR_TransX_FaultA) AND (NOT bTMR_TransX_FaultB) AND bTMR_TransX_FaultC THEN
    iTMR_TransX_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rTransXPos_ChA_mm + rTransXPos_ChB_mm);
    IF rTMR_TransX_TmrAB_ms < 12.00 THEN
        rTMR_TransX_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_TransX_PrevVoted);
    ELSE
        rTMR_TransX_Voted := rTMR_TransX_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_TransX_FaultA) AND bTMR_TransX_FaultB AND (NOT bTMR_TransX_FaultC) THEN
    iTMR_TransX_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rTransXPos_ChA_mm + rTransXPos_ChC_mm);
    IF rTMR_TransX_TmrAC_ms < 12.00 THEN
        rTMR_TransX_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_TransX_PrevVoted);
    ELSE
        rTMR_TransX_Voted := rTMR_TransX_PrevVoted;
    END_IF;
ELSIF bTMR_TransX_FaultA AND (NOT bTMR_TransX_FaultB) AND (NOT bTMR_TransX_FaultC) THEN
    iTMR_TransX_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rTransXPos_ChB_mm + rTransXPos_ChC_mm);
    IF rTMR_TransX_TmrBC_ms < 12.00 THEN
        rTMR_TransX_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_TransX_PrevVoted);
    ELSE
        rTMR_TransX_Voted := rTMR_TransX_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_TransX_FaultA) AND bTMR_TransX_FaultB AND bTMR_TransX_FaultC THEN
    iTMR_TransX_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_TransX_Voted := (0.70 * rTransXPos_ChA_mm) + (0.30 * rTMR_TransX_PrevVoted);
ELSIF bTMR_TransX_FaultA AND (NOT bTMR_TransX_FaultB) AND bTMR_TransX_FaultC THEN
    iTMR_TransX_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_TransX_Voted := (0.70 * rTransXPos_ChB_mm) + (0.30 * rTMR_TransX_PrevVoted);
ELSIF bTMR_TransX_FaultA AND bTMR_TransX_FaultB AND (NOT bTMR_TransX_FaultC) THEN
    iTMR_TransX_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_TransX_Voted := (0.70 * rTransXPos_ChC_mm) + (0.30 * rTMR_TransX_PrevVoted);
ELSE
    iTMR_TransX_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_TransX_Voted := 0.000;
END_IF;
rVotedTransXPos_mm := rTMR_TransX_Voted;

(* --- TMR TRIAD 05: Transfer Feeder Bar Z-Axis Lift Position [mm] (Range -10.0..250.0 [mm], Tol 0.1 [mm], Debounce 12.0 [ms]) --- *)
rTMR_TransZ_PrevVoted := rTMR_TransZ_Voted;
bTMR_TransZ_ValidA := (rTransZPos_ChA_mm >= -10.000) AND (rTransZPos_ChA_mm <= 250.000);
bTMR_TransZ_ValidB := (rTransZPos_ChB_mm >= -10.000) AND (rTransZPos_ChB_mm <= 250.000);
bTMR_TransZ_ValidC := (rTransZPos_ChC_mm >= -10.000) AND (rTransZPos_ChC_mm <= 250.000);

rTMR_TransZ_DiffAB := ABS(rTransZPos_ChA_mm - rTransZPos_ChB_mm);
rTMR_TransZ_DiffBC := ABS(rTransZPos_ChB_mm - rTransZPos_ChC_mm);
rTMR_TransZ_DiffAC := ABS(rTransZPos_ChA_mm - rTransZPos_ChC_mm);

(* Pairwise Discrepancy Persistence Timers for TransZ [mm] *)
IF bTMR_TransZ_ValidA AND bTMR_TransZ_ValidB AND (rTMR_TransZ_DiffAB > 0.1000) THEN
    rTMR_TransZ_TmrAB_ms := rTMR_TransZ_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_TransZ_TmrAB_ms > 0.0 THEN
        rTMR_TransZ_TmrAB_ms := MAX(0.0, rTMR_TransZ_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_TransZ_ValidB AND bTMR_TransZ_ValidC AND (rTMR_TransZ_DiffBC > 0.1000) THEN
    rTMR_TransZ_TmrBC_ms := rTMR_TransZ_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_TransZ_TmrBC_ms > 0.0 THEN
        rTMR_TransZ_TmrBC_ms := MAX(0.0, rTMR_TransZ_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_TransZ_ValidA AND bTMR_TransZ_ValidC AND (rTMR_TransZ_DiffAC > 0.1000) THEN
    rTMR_TransZ_TmrAC_ms := rTMR_TransZ_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_TransZ_TmrAC_ms > 0.0 THEN
        rTMR_TransZ_TmrAC_ms := MAX(0.0, rTMR_TransZ_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_TransZ_ValidA) OR ((rTMR_TransZ_TmrAB_ms >= 12.00) AND (rTMR_TransZ_TmrAC_ms >= 12.00) AND (rTMR_TransZ_TmrBC_ms < 12.00)) THEN
    bTMR_TransZ_FaultA := TRUE;
END_IF;
IF (NOT bTMR_TransZ_ValidB) OR ((rTMR_TransZ_TmrAB_ms >= 12.00) AND (rTMR_TransZ_TmrBC_ms >= 12.00) AND (rTMR_TransZ_TmrAC_ms < 12.00)) THEN
    bTMR_TransZ_FaultB := TRUE;
END_IF;
IF (NOT bTMR_TransZ_ValidC) OR ((rTMR_TransZ_TmrAC_ms >= 12.00) AND (rTMR_TransZ_TmrBC_ms >= 12.00) AND (rTMR_TransZ_TmrAB_ms < 12.00)) THEN
    bTMR_TransZ_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_TransZ_ValidA AND (rTMR_TransZ_DiffAB <= 0.1000 OR rTMR_TransZ_DiffAC <= 0.1000) THEN
        bTMR_TransZ_FaultA := FALSE;
    END_IF;
    IF bTMR_TransZ_ValidB AND (rTMR_TransZ_DiffAB <= 0.1000 OR rTMR_TransZ_DiffBC <= 0.1000) THEN
        bTMR_TransZ_FaultB := FALSE;
    END_IF;
    IF bTMR_TransZ_ValidC AND (rTMR_TransZ_DiffAC <= 0.1000 OR rTMR_TransZ_DiffBC <= 0.1000) THEN
        bTMR_TransZ_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_TransZ_FaultA) AND (NOT bTMR_TransZ_FaultB) AND (NOT bTMR_TransZ_FaultC) THEN
    iTMR_TransZ_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rTransZPos_ChA_mm >= rTransZPos_ChB_mm) AND (rTransZPos_ChA_mm <= rTransZPos_ChC_mm)) OR ((rTransZPos_ChA_mm >= rTransZPos_ChC_mm) AND (rTransZPos_ChA_mm <= rTransZPos_ChB_mm)) THEN
        rTempVarA := rTransZPos_ChA_mm;
    ELSIF ((rTransZPos_ChB_mm >= rTransZPos_ChA_mm) AND (rTransZPos_ChB_mm <= rTransZPos_ChC_mm)) OR ((rTransZPos_ChB_mm >= rTransZPos_ChC_mm) AND (rTransZPos_ChB_mm <= rTransZPos_ChA_mm)) THEN
        rTempVarA := rTransZPos_ChB_mm;
    ELSE
        rTempVarA := rTransZPos_ChC_mm;
    END_IF;
    rTMR_TransZ_BumplessBias := rTMR_TransZ_BumplessBias * 0.90;
    rTMR_TransZ_Voted := rTempVarA + rTMR_TransZ_BumplessBias;
ELSIF (NOT bTMR_TransZ_FaultA) AND (NOT bTMR_TransZ_FaultB) AND bTMR_TransZ_FaultC THEN
    iTMR_TransZ_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rTransZPos_ChA_mm + rTransZPos_ChB_mm);
    IF rTMR_TransZ_TmrAB_ms < 12.00 THEN
        rTMR_TransZ_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_TransZ_PrevVoted);
    ELSE
        rTMR_TransZ_Voted := rTMR_TransZ_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_TransZ_FaultA) AND bTMR_TransZ_FaultB AND (NOT bTMR_TransZ_FaultC) THEN
    iTMR_TransZ_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rTransZPos_ChA_mm + rTransZPos_ChC_mm);
    IF rTMR_TransZ_TmrAC_ms < 12.00 THEN
        rTMR_TransZ_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_TransZ_PrevVoted);
    ELSE
        rTMR_TransZ_Voted := rTMR_TransZ_PrevVoted;
    END_IF;
ELSIF bTMR_TransZ_FaultA AND (NOT bTMR_TransZ_FaultB) AND (NOT bTMR_TransZ_FaultC) THEN
    iTMR_TransZ_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rTransZPos_ChB_mm + rTransZPos_ChC_mm);
    IF rTMR_TransZ_TmrBC_ms < 12.00 THEN
        rTMR_TransZ_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_TransZ_PrevVoted);
    ELSE
        rTMR_TransZ_Voted := rTMR_TransZ_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_TransZ_FaultA) AND bTMR_TransZ_FaultB AND bTMR_TransZ_FaultC THEN
    iTMR_TransZ_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_TransZ_Voted := (0.70 * rTransZPos_ChA_mm) + (0.30 * rTMR_TransZ_PrevVoted);
ELSIF bTMR_TransZ_FaultA AND (NOT bTMR_TransZ_FaultB) AND bTMR_TransZ_FaultC THEN
    iTMR_TransZ_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_TransZ_Voted := (0.70 * rTransZPos_ChB_mm) + (0.30 * rTMR_TransZ_PrevVoted);
ELSIF bTMR_TransZ_FaultA AND bTMR_TransZ_FaultB AND (NOT bTMR_TransZ_FaultC) THEN
    iTMR_TransZ_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_TransZ_Voted := (0.70 * rTransZPos_ChC_mm) + (0.30 * rTMR_TransZ_PrevVoted);
ELSE
    iTMR_TransZ_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_TransZ_Voted := 0.000;
END_IF;
rVotedTransZPos_mm := rTMR_TransZ_Voted;

(* --- TMR TRIAD 06: Hydraulic Overload & Clamp System Pressure [bar] (Range 10.0..350.0 [bar], Tol 6.0 [bar], Debounce 40.0 [ms]) --- *)
rTMR_HydSys_PrevVoted := rTMR_HydSys_Voted;
bTMR_HydSys_ValidA := (rHydSysPress_ChA_bar >= 10.000) AND (rHydSysPress_ChA_bar <= 350.000);
bTMR_HydSys_ValidB := (rHydSysPress_ChB_bar >= 10.000) AND (rHydSysPress_ChB_bar <= 350.000);
bTMR_HydSys_ValidC := (rHydSysPress_ChC_bar >= 10.000) AND (rHydSysPress_ChC_bar <= 350.000);

rTMR_HydSys_DiffAB := ABS(rHydSysPress_ChA_bar - rHydSysPress_ChB_bar);
rTMR_HydSys_DiffBC := ABS(rHydSysPress_ChB_bar - rHydSysPress_ChC_bar);
rTMR_HydSys_DiffAC := ABS(rHydSysPress_ChA_bar - rHydSysPress_ChC_bar);

(* Pairwise Discrepancy Persistence Timers for HydSys [bar] *)
IF bTMR_HydSys_ValidA AND bTMR_HydSys_ValidB AND (rTMR_HydSys_DiffAB > 6.0000) THEN
    rTMR_HydSys_TmrAB_ms := rTMR_HydSys_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_HydSys_TmrAB_ms > 0.0 THEN
        rTMR_HydSys_TmrAB_ms := MAX(0.0, rTMR_HydSys_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_HydSys_ValidB AND bTMR_HydSys_ValidC AND (rTMR_HydSys_DiffBC > 6.0000) THEN
    rTMR_HydSys_TmrBC_ms := rTMR_HydSys_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_HydSys_TmrBC_ms > 0.0 THEN
        rTMR_HydSys_TmrBC_ms := MAX(0.0, rTMR_HydSys_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_HydSys_ValidA AND bTMR_HydSys_ValidC AND (rTMR_HydSys_DiffAC > 6.0000) THEN
    rTMR_HydSys_TmrAC_ms := rTMR_HydSys_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_HydSys_TmrAC_ms > 0.0 THEN
        rTMR_HydSys_TmrAC_ms := MAX(0.0, rTMR_HydSys_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_HydSys_ValidA) OR ((rTMR_HydSys_TmrAB_ms >= 40.00) AND (rTMR_HydSys_TmrAC_ms >= 40.00) AND (rTMR_HydSys_TmrBC_ms < 40.00)) THEN
    bTMR_HydSys_FaultA := TRUE;
END_IF;
IF (NOT bTMR_HydSys_ValidB) OR ((rTMR_HydSys_TmrAB_ms >= 40.00) AND (rTMR_HydSys_TmrBC_ms >= 40.00) AND (rTMR_HydSys_TmrAC_ms < 40.00)) THEN
    bTMR_HydSys_FaultB := TRUE;
END_IF;
IF (NOT bTMR_HydSys_ValidC) OR ((rTMR_HydSys_TmrAC_ms >= 40.00) AND (rTMR_HydSys_TmrBC_ms >= 40.00) AND (rTMR_HydSys_TmrAB_ms < 40.00)) THEN
    bTMR_HydSys_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_HydSys_ValidA AND (rTMR_HydSys_DiffAB <= 6.0000 OR rTMR_HydSys_DiffAC <= 6.0000) THEN
        bTMR_HydSys_FaultA := FALSE;
    END_IF;
    IF bTMR_HydSys_ValidB AND (rTMR_HydSys_DiffAB <= 6.0000 OR rTMR_HydSys_DiffBC <= 6.0000) THEN
        bTMR_HydSys_FaultB := FALSE;
    END_IF;
    IF bTMR_HydSys_ValidC AND (rTMR_HydSys_DiffAC <= 6.0000 OR rTMR_HydSys_DiffBC <= 6.0000) THEN
        bTMR_HydSys_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_HydSys_FaultA) AND (NOT bTMR_HydSys_FaultB) AND (NOT bTMR_HydSys_FaultC) THEN
    iTMR_HydSys_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rHydSysPress_ChA_bar >= rHydSysPress_ChB_bar) AND (rHydSysPress_ChA_bar <= rHydSysPress_ChC_bar)) OR ((rHydSysPress_ChA_bar >= rHydSysPress_ChC_bar) AND (rHydSysPress_ChA_bar <= rHydSysPress_ChB_bar)) THEN
        rTempVarA := rHydSysPress_ChA_bar;
    ELSIF ((rHydSysPress_ChB_bar >= rHydSysPress_ChA_bar) AND (rHydSysPress_ChB_bar <= rHydSysPress_ChC_bar)) OR ((rHydSysPress_ChB_bar >= rHydSysPress_ChC_bar) AND (rHydSysPress_ChB_bar <= rHydSysPress_ChA_bar)) THEN
        rTempVarA := rHydSysPress_ChB_bar;
    ELSE
        rTempVarA := rHydSysPress_ChC_bar;
    END_IF;
    rTMR_HydSys_BumplessBias := rTMR_HydSys_BumplessBias * 0.90;
    rTMR_HydSys_Voted := rTempVarA + rTMR_HydSys_BumplessBias;
ELSIF (NOT bTMR_HydSys_FaultA) AND (NOT bTMR_HydSys_FaultB) AND bTMR_HydSys_FaultC THEN
    iTMR_HydSys_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rHydSysPress_ChA_bar + rHydSysPress_ChB_bar);
    IF rTMR_HydSys_TmrAB_ms < 40.00 THEN
        rTMR_HydSys_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_HydSys_PrevVoted);
    ELSE
        rTMR_HydSys_Voted := rTMR_HydSys_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_HydSys_FaultA) AND bTMR_HydSys_FaultB AND (NOT bTMR_HydSys_FaultC) THEN
    iTMR_HydSys_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rHydSysPress_ChA_bar + rHydSysPress_ChC_bar);
    IF rTMR_HydSys_TmrAC_ms < 40.00 THEN
        rTMR_HydSys_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_HydSys_PrevVoted);
    ELSE
        rTMR_HydSys_Voted := rTMR_HydSys_PrevVoted;
    END_IF;
ELSIF bTMR_HydSys_FaultA AND (NOT bTMR_HydSys_FaultB) AND (NOT bTMR_HydSys_FaultC) THEN
    iTMR_HydSys_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rHydSysPress_ChB_bar + rHydSysPress_ChC_bar);
    IF rTMR_HydSys_TmrBC_ms < 40.00 THEN
        rTMR_HydSys_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_HydSys_PrevVoted);
    ELSE
        rTMR_HydSys_Voted := rTMR_HydSys_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_HydSys_FaultA) AND bTMR_HydSys_FaultB AND bTMR_HydSys_FaultC THEN
    iTMR_HydSys_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_HydSys_Voted := (0.70 * rHydSysPress_ChA_bar) + (0.30 * rTMR_HydSys_PrevVoted);
ELSIF bTMR_HydSys_FaultA AND (NOT bTMR_HydSys_FaultB) AND bTMR_HydSys_FaultC THEN
    iTMR_HydSys_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_HydSys_Voted := (0.70 * rHydSysPress_ChB_bar) + (0.30 * rTMR_HydSys_PrevVoted);
ELSIF bTMR_HydSys_FaultA AND bTMR_HydSys_FaultB AND (NOT bTMR_HydSys_FaultC) THEN
    iTMR_HydSys_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_HydSys_Voted := (0.70 * rHydSysPress_ChC_bar) + (0.30 * rTMR_HydSys_PrevVoted);
ELSE
    iTMR_HydSys_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_HydSys_Voted := 210.000;
END_IF;
rVotedHydSysPress_bar := rTMR_HydSys_Voted;

(* --- TMR TRIAD 07: Front-Left Upright Strain Bridge Load [kN] (Range -100.0..8500.0 [kN], Tol 120.0 [kN], Debounce 10.0 [ms]) --- *)
rTMR_CornerFL_PrevVoted := rTMR_CornerFL_Voted;
bTMR_CornerFL_ValidA := (rLoadFL_ChA_kN >= -100.000) AND (rLoadFL_ChA_kN <= 8500.000);
bTMR_CornerFL_ValidB := (rLoadFL_ChB_kN >= -100.000) AND (rLoadFL_ChB_kN <= 8500.000);
bTMR_CornerFL_ValidC := (rLoadFL_ChC_kN >= -100.000) AND (rLoadFL_ChC_kN <= 8500.000);

rTMR_CornerFL_DiffAB := ABS(rLoadFL_ChA_kN - rLoadFL_ChB_kN);
rTMR_CornerFL_DiffBC := ABS(rLoadFL_ChB_kN - rLoadFL_ChC_kN);
rTMR_CornerFL_DiffAC := ABS(rLoadFL_ChA_kN - rLoadFL_ChC_kN);

(* Pairwise Discrepancy Persistence Timers for CornerFL [kN] *)
IF bTMR_CornerFL_ValidA AND bTMR_CornerFL_ValidB AND (rTMR_CornerFL_DiffAB > 120.0000) THEN
    rTMR_CornerFL_TmrAB_ms := rTMR_CornerFL_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerFL_TmrAB_ms > 0.0 THEN
        rTMR_CornerFL_TmrAB_ms := MAX(0.0, rTMR_CornerFL_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerFL_ValidB AND bTMR_CornerFL_ValidC AND (rTMR_CornerFL_DiffBC > 120.0000) THEN
    rTMR_CornerFL_TmrBC_ms := rTMR_CornerFL_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerFL_TmrBC_ms > 0.0 THEN
        rTMR_CornerFL_TmrBC_ms := MAX(0.0, rTMR_CornerFL_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerFL_ValidA AND bTMR_CornerFL_ValidC AND (rTMR_CornerFL_DiffAC > 120.0000) THEN
    rTMR_CornerFL_TmrAC_ms := rTMR_CornerFL_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerFL_TmrAC_ms > 0.0 THEN
        rTMR_CornerFL_TmrAC_ms := MAX(0.0, rTMR_CornerFL_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_CornerFL_ValidA) OR ((rTMR_CornerFL_TmrAB_ms >= 10.00) AND (rTMR_CornerFL_TmrAC_ms >= 10.00) AND (rTMR_CornerFL_TmrBC_ms < 10.00)) THEN
    bTMR_CornerFL_FaultA := TRUE;
END_IF;
IF (NOT bTMR_CornerFL_ValidB) OR ((rTMR_CornerFL_TmrAB_ms >= 10.00) AND (rTMR_CornerFL_TmrBC_ms >= 10.00) AND (rTMR_CornerFL_TmrAC_ms < 10.00)) THEN
    bTMR_CornerFL_FaultB := TRUE;
END_IF;
IF (NOT bTMR_CornerFL_ValidC) OR ((rTMR_CornerFL_TmrAC_ms >= 10.00) AND (rTMR_CornerFL_TmrBC_ms >= 10.00) AND (rTMR_CornerFL_TmrAB_ms < 10.00)) THEN
    bTMR_CornerFL_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_CornerFL_ValidA AND (rTMR_CornerFL_DiffAB <= 120.0000 OR rTMR_CornerFL_DiffAC <= 120.0000) THEN
        bTMR_CornerFL_FaultA := FALSE;
    END_IF;
    IF bTMR_CornerFL_ValidB AND (rTMR_CornerFL_DiffAB <= 120.0000 OR rTMR_CornerFL_DiffBC <= 120.0000) THEN
        bTMR_CornerFL_FaultB := FALSE;
    END_IF;
    IF bTMR_CornerFL_ValidC AND (rTMR_CornerFL_DiffAC <= 120.0000 OR rTMR_CornerFL_DiffBC <= 120.0000) THEN
        bTMR_CornerFL_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_CornerFL_FaultA) AND (NOT bTMR_CornerFL_FaultB) AND (NOT bTMR_CornerFL_FaultC) THEN
    iTMR_CornerFL_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rLoadFL_ChA_kN >= rLoadFL_ChB_kN) AND (rLoadFL_ChA_kN <= rLoadFL_ChC_kN)) OR ((rLoadFL_ChA_kN >= rLoadFL_ChC_kN) AND (rLoadFL_ChA_kN <= rLoadFL_ChB_kN)) THEN
        rTempVarA := rLoadFL_ChA_kN;
    ELSIF ((rLoadFL_ChB_kN >= rLoadFL_ChA_kN) AND (rLoadFL_ChB_kN <= rLoadFL_ChC_kN)) OR ((rLoadFL_ChB_kN >= rLoadFL_ChC_kN) AND (rLoadFL_ChB_kN <= rLoadFL_ChA_kN)) THEN
        rTempVarA := rLoadFL_ChB_kN;
    ELSE
        rTempVarA := rLoadFL_ChC_kN;
    END_IF;
    rTMR_CornerFL_BumplessBias := rTMR_CornerFL_BumplessBias * 0.90;
    rTMR_CornerFL_Voted := rTempVarA + rTMR_CornerFL_BumplessBias;
ELSIF (NOT bTMR_CornerFL_FaultA) AND (NOT bTMR_CornerFL_FaultB) AND bTMR_CornerFL_FaultC THEN
    iTMR_CornerFL_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadFL_ChA_kN + rLoadFL_ChB_kN);
    IF rTMR_CornerFL_TmrAB_ms < 10.00 THEN
        rTMR_CornerFL_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerFL_PrevVoted);
    ELSE
        rTMR_CornerFL_Voted := rTMR_CornerFL_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerFL_FaultA) AND bTMR_CornerFL_FaultB AND (NOT bTMR_CornerFL_FaultC) THEN
    iTMR_CornerFL_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadFL_ChA_kN + rLoadFL_ChC_kN);
    IF rTMR_CornerFL_TmrAC_ms < 10.00 THEN
        rTMR_CornerFL_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerFL_PrevVoted);
    ELSE
        rTMR_CornerFL_Voted := rTMR_CornerFL_PrevVoted;
    END_IF;
ELSIF bTMR_CornerFL_FaultA AND (NOT bTMR_CornerFL_FaultB) AND (NOT bTMR_CornerFL_FaultC) THEN
    iTMR_CornerFL_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadFL_ChB_kN + rLoadFL_ChC_kN);
    IF rTMR_CornerFL_TmrBC_ms < 10.00 THEN
        rTMR_CornerFL_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerFL_PrevVoted);
    ELSE
        rTMR_CornerFL_Voted := rTMR_CornerFL_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerFL_FaultA) AND bTMR_CornerFL_FaultB AND bTMR_CornerFL_FaultC THEN
    iTMR_CornerFL_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerFL_Voted := (0.70 * rLoadFL_ChA_kN) + (0.30 * rTMR_CornerFL_PrevVoted);
ELSIF bTMR_CornerFL_FaultA AND (NOT bTMR_CornerFL_FaultB) AND bTMR_CornerFL_FaultC THEN
    iTMR_CornerFL_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerFL_Voted := (0.70 * rLoadFL_ChB_kN) + (0.30 * rTMR_CornerFL_PrevVoted);
ELSIF bTMR_CornerFL_FaultA AND bTMR_CornerFL_FaultB AND (NOT bTMR_CornerFL_FaultC) THEN
    iTMR_CornerFL_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerFL_Voted := (0.70 * rLoadFL_ChC_kN) + (0.30 * rTMR_CornerFL_PrevVoted);
ELSE
    iTMR_CornerFL_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_CornerFL_Voted := 0.000;
END_IF;
rCornerLoadFL_kN := rTMR_CornerFL_Voted;

(* --- TMR TRIAD 08: Front-Right Upright Strain Bridge Load [kN] (Range -100.0..8500.0 [kN], Tol 120.0 [kN], Debounce 10.0 [ms]) --- *)
rTMR_CornerFR_PrevVoted := rTMR_CornerFR_Voted;
bTMR_CornerFR_ValidA := (rLoadFR_ChA_kN >= -100.000) AND (rLoadFR_ChA_kN <= 8500.000);
bTMR_CornerFR_ValidB := (rLoadFR_ChB_kN >= -100.000) AND (rLoadFR_ChB_kN <= 8500.000);
bTMR_CornerFR_ValidC := (rLoadFR_ChC_kN >= -100.000) AND (rLoadFR_ChC_kN <= 8500.000);

rTMR_CornerFR_DiffAB := ABS(rLoadFR_ChA_kN - rLoadFR_ChB_kN);
rTMR_CornerFR_DiffBC := ABS(rLoadFR_ChB_kN - rLoadFR_ChC_kN);
rTMR_CornerFR_DiffAC := ABS(rLoadFR_ChA_kN - rLoadFR_ChC_kN);

(* Pairwise Discrepancy Persistence Timers for CornerFR [kN] *)
IF bTMR_CornerFR_ValidA AND bTMR_CornerFR_ValidB AND (rTMR_CornerFR_DiffAB > 120.0000) THEN
    rTMR_CornerFR_TmrAB_ms := rTMR_CornerFR_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerFR_TmrAB_ms > 0.0 THEN
        rTMR_CornerFR_TmrAB_ms := MAX(0.0, rTMR_CornerFR_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerFR_ValidB AND bTMR_CornerFR_ValidC AND (rTMR_CornerFR_DiffBC > 120.0000) THEN
    rTMR_CornerFR_TmrBC_ms := rTMR_CornerFR_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerFR_TmrBC_ms > 0.0 THEN
        rTMR_CornerFR_TmrBC_ms := MAX(0.0, rTMR_CornerFR_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerFR_ValidA AND bTMR_CornerFR_ValidC AND (rTMR_CornerFR_DiffAC > 120.0000) THEN
    rTMR_CornerFR_TmrAC_ms := rTMR_CornerFR_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerFR_TmrAC_ms > 0.0 THEN
        rTMR_CornerFR_TmrAC_ms := MAX(0.0, rTMR_CornerFR_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_CornerFR_ValidA) OR ((rTMR_CornerFR_TmrAB_ms >= 10.00) AND (rTMR_CornerFR_TmrAC_ms >= 10.00) AND (rTMR_CornerFR_TmrBC_ms < 10.00)) THEN
    bTMR_CornerFR_FaultA := TRUE;
END_IF;
IF (NOT bTMR_CornerFR_ValidB) OR ((rTMR_CornerFR_TmrAB_ms >= 10.00) AND (rTMR_CornerFR_TmrBC_ms >= 10.00) AND (rTMR_CornerFR_TmrAC_ms < 10.00)) THEN
    bTMR_CornerFR_FaultB := TRUE;
END_IF;
IF (NOT bTMR_CornerFR_ValidC) OR ((rTMR_CornerFR_TmrAC_ms >= 10.00) AND (rTMR_CornerFR_TmrBC_ms >= 10.00) AND (rTMR_CornerFR_TmrAB_ms < 10.00)) THEN
    bTMR_CornerFR_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_CornerFR_ValidA AND (rTMR_CornerFR_DiffAB <= 120.0000 OR rTMR_CornerFR_DiffAC <= 120.0000) THEN
        bTMR_CornerFR_FaultA := FALSE;
    END_IF;
    IF bTMR_CornerFR_ValidB AND (rTMR_CornerFR_DiffAB <= 120.0000 OR rTMR_CornerFR_DiffBC <= 120.0000) THEN
        bTMR_CornerFR_FaultB := FALSE;
    END_IF;
    IF bTMR_CornerFR_ValidC AND (rTMR_CornerFR_DiffAC <= 120.0000 OR rTMR_CornerFR_DiffBC <= 120.0000) THEN
        bTMR_CornerFR_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_CornerFR_FaultA) AND (NOT bTMR_CornerFR_FaultB) AND (NOT bTMR_CornerFR_FaultC) THEN
    iTMR_CornerFR_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rLoadFR_ChA_kN >= rLoadFR_ChB_kN) AND (rLoadFR_ChA_kN <= rLoadFR_ChC_kN)) OR ((rLoadFR_ChA_kN >= rLoadFR_ChC_kN) AND (rLoadFR_ChA_kN <= rLoadFR_ChB_kN)) THEN
        rTempVarA := rLoadFR_ChA_kN;
    ELSIF ((rLoadFR_ChB_kN >= rLoadFR_ChA_kN) AND (rLoadFR_ChB_kN <= rLoadFR_ChC_kN)) OR ((rLoadFR_ChB_kN >= rLoadFR_ChC_kN) AND (rLoadFR_ChB_kN <= rLoadFR_ChA_kN)) THEN
        rTempVarA := rLoadFR_ChB_kN;
    ELSE
        rTempVarA := rLoadFR_ChC_kN;
    END_IF;
    rTMR_CornerFR_BumplessBias := rTMR_CornerFR_BumplessBias * 0.90;
    rTMR_CornerFR_Voted := rTempVarA + rTMR_CornerFR_BumplessBias;
ELSIF (NOT bTMR_CornerFR_FaultA) AND (NOT bTMR_CornerFR_FaultB) AND bTMR_CornerFR_FaultC THEN
    iTMR_CornerFR_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadFR_ChA_kN + rLoadFR_ChB_kN);
    IF rTMR_CornerFR_TmrAB_ms < 10.00 THEN
        rTMR_CornerFR_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerFR_PrevVoted);
    ELSE
        rTMR_CornerFR_Voted := rTMR_CornerFR_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerFR_FaultA) AND bTMR_CornerFR_FaultB AND (NOT bTMR_CornerFR_FaultC) THEN
    iTMR_CornerFR_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadFR_ChA_kN + rLoadFR_ChC_kN);
    IF rTMR_CornerFR_TmrAC_ms < 10.00 THEN
        rTMR_CornerFR_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerFR_PrevVoted);
    ELSE
        rTMR_CornerFR_Voted := rTMR_CornerFR_PrevVoted;
    END_IF;
ELSIF bTMR_CornerFR_FaultA AND (NOT bTMR_CornerFR_FaultB) AND (NOT bTMR_CornerFR_FaultC) THEN
    iTMR_CornerFR_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadFR_ChB_kN + rLoadFR_ChC_kN);
    IF rTMR_CornerFR_TmrBC_ms < 10.00 THEN
        rTMR_CornerFR_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerFR_PrevVoted);
    ELSE
        rTMR_CornerFR_Voted := rTMR_CornerFR_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerFR_FaultA) AND bTMR_CornerFR_FaultB AND bTMR_CornerFR_FaultC THEN
    iTMR_CornerFR_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerFR_Voted := (0.70 * rLoadFR_ChA_kN) + (0.30 * rTMR_CornerFR_PrevVoted);
ELSIF bTMR_CornerFR_FaultA AND (NOT bTMR_CornerFR_FaultB) AND bTMR_CornerFR_FaultC THEN
    iTMR_CornerFR_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerFR_Voted := (0.70 * rLoadFR_ChB_kN) + (0.30 * rTMR_CornerFR_PrevVoted);
ELSIF bTMR_CornerFR_FaultA AND bTMR_CornerFR_FaultB AND (NOT bTMR_CornerFR_FaultC) THEN
    iTMR_CornerFR_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerFR_Voted := (0.70 * rLoadFR_ChC_kN) + (0.30 * rTMR_CornerFR_PrevVoted);
ELSE
    iTMR_CornerFR_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_CornerFR_Voted := 0.000;
END_IF;
rCornerLoadFR_kN := rTMR_CornerFR_Voted;

(* --- TMR TRIAD 09: Rear-Left Upright Strain Bridge Load [kN] (Range -100.0..8500.0 [kN], Tol 120.0 [kN], Debounce 10.0 [ms]) --- *)
rTMR_CornerRL_PrevVoted := rTMR_CornerRL_Voted;
bTMR_CornerRL_ValidA := (rLoadRL_ChA_kN >= -100.000) AND (rLoadRL_ChA_kN <= 8500.000);
bTMR_CornerRL_ValidB := (rLoadRL_ChB_kN >= -100.000) AND (rLoadRL_ChB_kN <= 8500.000);
bTMR_CornerRL_ValidC := (rLoadRL_ChC_kN >= -100.000) AND (rLoadRL_ChC_kN <= 8500.000);

rTMR_CornerRL_DiffAB := ABS(rLoadRL_ChA_kN - rLoadRL_ChB_kN);
rTMR_CornerRL_DiffBC := ABS(rLoadRL_ChB_kN - rLoadRL_ChC_kN);
rTMR_CornerRL_DiffAC := ABS(rLoadRL_ChA_kN - rLoadRL_ChC_kN);

(* Pairwise Discrepancy Persistence Timers for CornerRL [kN] *)
IF bTMR_CornerRL_ValidA AND bTMR_CornerRL_ValidB AND (rTMR_CornerRL_DiffAB > 120.0000) THEN
    rTMR_CornerRL_TmrAB_ms := rTMR_CornerRL_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerRL_TmrAB_ms > 0.0 THEN
        rTMR_CornerRL_TmrAB_ms := MAX(0.0, rTMR_CornerRL_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerRL_ValidB AND bTMR_CornerRL_ValidC AND (rTMR_CornerRL_DiffBC > 120.0000) THEN
    rTMR_CornerRL_TmrBC_ms := rTMR_CornerRL_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerRL_TmrBC_ms > 0.0 THEN
        rTMR_CornerRL_TmrBC_ms := MAX(0.0, rTMR_CornerRL_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerRL_ValidA AND bTMR_CornerRL_ValidC AND (rTMR_CornerRL_DiffAC > 120.0000) THEN
    rTMR_CornerRL_TmrAC_ms := rTMR_CornerRL_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerRL_TmrAC_ms > 0.0 THEN
        rTMR_CornerRL_TmrAC_ms := MAX(0.0, rTMR_CornerRL_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_CornerRL_ValidA) OR ((rTMR_CornerRL_TmrAB_ms >= 10.00) AND (rTMR_CornerRL_TmrAC_ms >= 10.00) AND (rTMR_CornerRL_TmrBC_ms < 10.00)) THEN
    bTMR_CornerRL_FaultA := TRUE;
END_IF;
IF (NOT bTMR_CornerRL_ValidB) OR ((rTMR_CornerRL_TmrAB_ms >= 10.00) AND (rTMR_CornerRL_TmrBC_ms >= 10.00) AND (rTMR_CornerRL_TmrAC_ms < 10.00)) THEN
    bTMR_CornerRL_FaultB := TRUE;
END_IF;
IF (NOT bTMR_CornerRL_ValidC) OR ((rTMR_CornerRL_TmrAC_ms >= 10.00) AND (rTMR_CornerRL_TmrBC_ms >= 10.00) AND (rTMR_CornerRL_TmrAB_ms < 10.00)) THEN
    bTMR_CornerRL_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_CornerRL_ValidA AND (rTMR_CornerRL_DiffAB <= 120.0000 OR rTMR_CornerRL_DiffAC <= 120.0000) THEN
        bTMR_CornerRL_FaultA := FALSE;
    END_IF;
    IF bTMR_CornerRL_ValidB AND (rTMR_CornerRL_DiffAB <= 120.0000 OR rTMR_CornerRL_DiffBC <= 120.0000) THEN
        bTMR_CornerRL_FaultB := FALSE;
    END_IF;
    IF bTMR_CornerRL_ValidC AND (rTMR_CornerRL_DiffAC <= 120.0000 OR rTMR_CornerRL_DiffBC <= 120.0000) THEN
        bTMR_CornerRL_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_CornerRL_FaultA) AND (NOT bTMR_CornerRL_FaultB) AND (NOT bTMR_CornerRL_FaultC) THEN
    iTMR_CornerRL_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rLoadRL_ChA_kN >= rLoadRL_ChB_kN) AND (rLoadRL_ChA_kN <= rLoadRL_ChC_kN)) OR ((rLoadRL_ChA_kN >= rLoadRL_ChC_kN) AND (rLoadRL_ChA_kN <= rLoadRL_ChB_kN)) THEN
        rTempVarA := rLoadRL_ChA_kN;
    ELSIF ((rLoadRL_ChB_kN >= rLoadRL_ChA_kN) AND (rLoadRL_ChB_kN <= rLoadRL_ChC_kN)) OR ((rLoadRL_ChB_kN >= rLoadRL_ChC_kN) AND (rLoadRL_ChB_kN <= rLoadRL_ChA_kN)) THEN
        rTempVarA := rLoadRL_ChB_kN;
    ELSE
        rTempVarA := rLoadRL_ChC_kN;
    END_IF;
    rTMR_CornerRL_BumplessBias := rTMR_CornerRL_BumplessBias * 0.90;
    rTMR_CornerRL_Voted := rTempVarA + rTMR_CornerRL_BumplessBias;
ELSIF (NOT bTMR_CornerRL_FaultA) AND (NOT bTMR_CornerRL_FaultB) AND bTMR_CornerRL_FaultC THEN
    iTMR_CornerRL_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadRL_ChA_kN + rLoadRL_ChB_kN);
    IF rTMR_CornerRL_TmrAB_ms < 10.00 THEN
        rTMR_CornerRL_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerRL_PrevVoted);
    ELSE
        rTMR_CornerRL_Voted := rTMR_CornerRL_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerRL_FaultA) AND bTMR_CornerRL_FaultB AND (NOT bTMR_CornerRL_FaultC) THEN
    iTMR_CornerRL_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadRL_ChA_kN + rLoadRL_ChC_kN);
    IF rTMR_CornerRL_TmrAC_ms < 10.00 THEN
        rTMR_CornerRL_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerRL_PrevVoted);
    ELSE
        rTMR_CornerRL_Voted := rTMR_CornerRL_PrevVoted;
    END_IF;
ELSIF bTMR_CornerRL_FaultA AND (NOT bTMR_CornerRL_FaultB) AND (NOT bTMR_CornerRL_FaultC) THEN
    iTMR_CornerRL_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadRL_ChB_kN + rLoadRL_ChC_kN);
    IF rTMR_CornerRL_TmrBC_ms < 10.00 THEN
        rTMR_CornerRL_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerRL_PrevVoted);
    ELSE
        rTMR_CornerRL_Voted := rTMR_CornerRL_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerRL_FaultA) AND bTMR_CornerRL_FaultB AND bTMR_CornerRL_FaultC THEN
    iTMR_CornerRL_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerRL_Voted := (0.70 * rLoadRL_ChA_kN) + (0.30 * rTMR_CornerRL_PrevVoted);
ELSIF bTMR_CornerRL_FaultA AND (NOT bTMR_CornerRL_FaultB) AND bTMR_CornerRL_FaultC THEN
    iTMR_CornerRL_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerRL_Voted := (0.70 * rLoadRL_ChB_kN) + (0.30 * rTMR_CornerRL_PrevVoted);
ELSIF bTMR_CornerRL_FaultA AND bTMR_CornerRL_FaultB AND (NOT bTMR_CornerRL_FaultC) THEN
    iTMR_CornerRL_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerRL_Voted := (0.70 * rLoadRL_ChC_kN) + (0.30 * rTMR_CornerRL_PrevVoted);
ELSE
    iTMR_CornerRL_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_CornerRL_Voted := 0.000;
END_IF;
rCornerLoadRL_kN := rTMR_CornerRL_Voted;

(* --- TMR TRIAD 10: Rear-Right Upright Strain Bridge Load [kN] (Range -100.0..8500.0 [kN], Tol 120.0 [kN], Debounce 10.0 [ms]) --- *)
rTMR_CornerRR_PrevVoted := rTMR_CornerRR_Voted;
bTMR_CornerRR_ValidA := (rLoadRR_ChA_kN >= -100.000) AND (rLoadRR_ChA_kN <= 8500.000);
bTMR_CornerRR_ValidB := (rLoadRR_ChB_kN >= -100.000) AND (rLoadRR_ChB_kN <= 8500.000);
bTMR_CornerRR_ValidC := (rLoadRR_ChC_kN >= -100.000) AND (rLoadRR_ChC_kN <= 8500.000);

rTMR_CornerRR_DiffAB := ABS(rLoadRR_ChA_kN - rLoadRR_ChB_kN);
rTMR_CornerRR_DiffBC := ABS(rLoadRR_ChB_kN - rLoadRR_ChC_kN);
rTMR_CornerRR_DiffAC := ABS(rLoadRR_ChA_kN - rLoadRR_ChC_kN);

(* Pairwise Discrepancy Persistence Timers for CornerRR [kN] *)
IF bTMR_CornerRR_ValidA AND bTMR_CornerRR_ValidB AND (rTMR_CornerRR_DiffAB > 120.0000) THEN
    rTMR_CornerRR_TmrAB_ms := rTMR_CornerRR_TmrAB_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerRR_TmrAB_ms > 0.0 THEN
        rTMR_CornerRR_TmrAB_ms := MAX(0.0, rTMR_CornerRR_TmrAB_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerRR_ValidB AND bTMR_CornerRR_ValidC AND (rTMR_CornerRR_DiffBC > 120.0000) THEN
    rTMR_CornerRR_TmrBC_ms := rTMR_CornerRR_TmrBC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerRR_TmrBC_ms > 0.0 THEN
        rTMR_CornerRR_TmrBC_ms := MAX(0.0, rTMR_CornerRR_TmrBC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;
IF bTMR_CornerRR_ValidA AND bTMR_CornerRR_ValidC AND (rTMR_CornerRR_DiffAC > 120.0000) THEN
    rTMR_CornerRR_TmrAC_ms := rTMR_CornerRR_TmrAC_ms + rCycleTime_ms;
ELSE
    IF rTMR_CornerRR_TmrAC_ms > 0.0 THEN
        rTMR_CornerRR_TmrAC_ms := MAX(0.0, rTMR_CornerRR_TmrAC_ms - rCycleTime_ms * 2.0);
    END_IF;
END_IF;

(* Fault Isolation Logic: Isolate single drifting channel when other two agree *)
IF (NOT bTMR_CornerRR_ValidA) OR ((rTMR_CornerRR_TmrAB_ms >= 10.00) AND (rTMR_CornerRR_TmrAC_ms >= 10.00) AND (rTMR_CornerRR_TmrBC_ms < 10.00)) THEN
    bTMR_CornerRR_FaultA := TRUE;
END_IF;
IF (NOT bTMR_CornerRR_ValidB) OR ((rTMR_CornerRR_TmrAB_ms >= 10.00) AND (rTMR_CornerRR_TmrBC_ms >= 10.00) AND (rTMR_CornerRR_TmrAC_ms < 10.00)) THEN
    bTMR_CornerRR_FaultB := TRUE;
END_IF;
IF (NOT bTMR_CornerRR_ValidC) OR ((rTMR_CornerRR_TmrAC_ms >= 10.00) AND (rTMR_CornerRR_TmrBC_ms >= 10.00) AND (rTMR_CornerRR_TmrAB_ms < 10.00)) THEN
    bTMR_CornerRR_FaultC := TRUE;
END_IF;
IF bCmdReset OR bAckAllAlarms THEN
    IF bTMR_CornerRR_ValidA AND (rTMR_CornerRR_DiffAB <= 120.0000 OR rTMR_CornerRR_DiffAC <= 120.0000) THEN
        bTMR_CornerRR_FaultA := FALSE;
    END_IF;
    IF bTMR_CornerRR_ValidB AND (rTMR_CornerRR_DiffAB <= 120.0000 OR rTMR_CornerRR_DiffBC <= 120.0000) THEN
        bTMR_CornerRR_FaultB := FALSE;
    END_IF;
    IF bTMR_CornerRR_ValidC AND (rTMR_CornerRR_DiffAC <= 120.0000 OR rTMR_CornerRR_DiffBC <= 120.0000) THEN
        bTMR_CornerRR_FaultC := FALSE;
    END_IF;
END_IF;

(* 2oo3 Median Selection & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Fail-Safe *)
IF (NOT bTMR_CornerRR_FaultA) AND (NOT bTMR_CornerRR_FaultB) AND (NOT bTMR_CornerRR_FaultC) THEN
    iTMR_CornerRR_Mode := 3;
    (* Exact 3-input median without branch ambiguity *)
    IF ((rLoadRR_ChA_kN >= rLoadRR_ChB_kN) AND (rLoadRR_ChA_kN <= rLoadRR_ChC_kN)) OR ((rLoadRR_ChA_kN >= rLoadRR_ChC_kN) AND (rLoadRR_ChA_kN <= rLoadRR_ChB_kN)) THEN
        rTempVarA := rLoadRR_ChA_kN;
    ELSIF ((rLoadRR_ChB_kN >= rLoadRR_ChA_kN) AND (rLoadRR_ChB_kN <= rLoadRR_ChC_kN)) OR ((rLoadRR_ChB_kN >= rLoadRR_ChC_kN) AND (rLoadRR_ChB_kN <= rLoadRR_ChA_kN)) THEN
        rTempVarA := rLoadRR_ChB_kN;
    ELSE
        rTempVarA := rLoadRR_ChC_kN;
    END_IF;
    rTMR_CornerRR_BumplessBias := rTMR_CornerRR_BumplessBias * 0.90;
    rTMR_CornerRR_Voted := rTempVarA + rTMR_CornerRR_BumplessBias;
ELSIF (NOT bTMR_CornerRR_FaultA) AND (NOT bTMR_CornerRR_FaultB) AND bTMR_CornerRR_FaultC THEN
    iTMR_CornerRR_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadRR_ChA_kN + rLoadRR_ChB_kN);
    IF rTMR_CornerRR_TmrAB_ms < 10.00 THEN
        rTMR_CornerRR_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerRR_PrevVoted);
    ELSE
        rTMR_CornerRR_Voted := rTMR_CornerRR_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerRR_FaultA) AND bTMR_CornerRR_FaultB AND (NOT bTMR_CornerRR_FaultC) THEN
    iTMR_CornerRR_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadRR_ChA_kN + rLoadRR_ChC_kN);
    IF rTMR_CornerRR_TmrAC_ms < 10.00 THEN
        rTMR_CornerRR_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerRR_PrevVoted);
    ELSE
        rTMR_CornerRR_Voted := rTMR_CornerRR_PrevVoted;
    END_IF;
ELSIF bTMR_CornerRR_FaultA AND (NOT bTMR_CornerRR_FaultB) AND (NOT bTMR_CornerRR_FaultC) THEN
    iTMR_CornerRR_Mode := 2;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTempVarA := 0.5 * (rLoadRR_ChB_kN + rLoadRR_ChC_kN);
    IF rTMR_CornerRR_TmrBC_ms < 10.00 THEN
        rTMR_CornerRR_Voted := (0.85 * rTempVarA) + (0.15 * rTMR_CornerRR_PrevVoted);
    ELSE
        rTMR_CornerRR_Voted := rTMR_CornerRR_PrevVoted;
    END_IF;
ELSIF (NOT bTMR_CornerRR_FaultA) AND bTMR_CornerRR_FaultB AND bTMR_CornerRR_FaultC THEN
    iTMR_CornerRR_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerRR_Voted := (0.70 * rLoadRR_ChA_kN) + (0.30 * rTMR_CornerRR_PrevVoted);
ELSIF bTMR_CornerRR_FaultA AND (NOT bTMR_CornerRR_FaultB) AND bTMR_CornerRR_FaultC THEN
    iTMR_CornerRR_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerRR_Voted := (0.70 * rLoadRR_ChB_kN) + (0.30 * rTMR_CornerRR_PrevVoted);
ELSIF bTMR_CornerRR_FaultA AND bTMR_CornerRR_FaultB AND (NOT bTMR_CornerRR_FaultC) THEN
    iTMR_CornerRR_Mode := 1;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    rTMR_CornerRR_Voted := (0.70 * rLoadRR_ChC_kN) + (0.30 * rTMR_CornerRR_PrevVoted);
ELSE
    iTMR_CornerRR_Mode := 0;
    iTMR_DegradedTriadCount := iTMR_DegradedTriadCount + 1;
    bTMR_CriticalLoss := TRUE;
    rTMR_CornerRR_Voted := 0.000;
END_IF;
rCornerLoadRR_kN := rTMR_CornerRR_Voted;

(* --- 4-CORNER TONNAGE AGGREGATION, ECCENTRIC MOMENT & DIE CUSHION FORCE --- *)
rTotalTonnage_kN := rCornerLoadFL_kN + rCornerLoadFR_kN + rCornerLoadRL_kN + rCornerLoadRR_kN;
(* Left-Right X Moment [kNm] = ((FR + RR) - (FL + RL)) * (SpanX / 2) *)
rEccentricMomentX_kNm := ((rCornerLoadFR_kN + rCornerLoadRR_kN) - (rCornerLoadFL_kN + rCornerLoadRL_kN)) * (0.5 * rPressBedSpanX_m);
(* Front-Rear Y Moment [kNm] = ((FL + FR) - (RL + RR)) * (SpanY / 2) *)
rEccentricMomentY_kNm := ((rCornerLoadFL_kN + rCornerLoadFR_kN) - (rCornerLoadRL_kN + rCornerLoadRR_kN)) * (0.5 * rPressBedSpanY_m);
rAbsEccMomentX_kNm := ABS(rEccentricMomentX_kNm);
rAbsEccMomentY_kNm := ABS(rEccentricMomentY_kNm);

rTempMin := MIN(MIN(rCornerLoadFL_kN, rCornerLoadFR_kN), MIN(rCornerLoadRL_kN, rCornerLoadRR_kN));
rTempMax := MAX(MAX(rCornerLoadFL_kN, rCornerLoadFR_kN), MAX(rCornerLoadRL_kN, rCornerLoadRR_kN));
rCornerSpread_kN := rTempMax - rTempMin;

(* Hydro-Pneumatic Die Cushion Force [kN] = P[bar] * 100[kPa/bar] * Area[m2] *)
rActualCushionForce_kN := rVotedCushionPress_bar * 100.0 * rCushionPistonArea_m2;
rAbsTransXErr_mm := ABS(rTransXFollowingErr_mm);
rAbsTransZErr_mm := ABS(rTransZFollowingErr_mm);
rTransSyncErrorMax_mm := MAX(rAbsTransXErr_mm, rAbsTransZErr_mm);
rAbsServoTorque_Pct := ABS(rMainServoTorque_Pct);

(* TDC / BDC Boundary Detection & Intra-Stroke Peak Capture *)
bAtTopDeadCenter := (rVotedCrankAngle_deg <= 1.5) OR (rVotedCrankAngle_deg >= 358.5);
bAtBottomDeadCenter := (rVotedCrankAngle_deg >= 178.0) AND (rVotedCrankAngle_deg <= 182.0);
bStrokeWrapPulse := (rPrevCrankAngle_deg > 300.0) AND (rVotedCrankAngle_deg < 60.0);
bBDCDetectedPulse := (rPrevCrankAngle_deg < 180.0) AND (rVotedCrankAngle_deg >= 180.0);
rStrokeTimer_ms := rStrokeTimer_ms + rCycleTime_ms;
IF rTotalTonnage_kN > rStrokePeakTonnage_kN THEN
    rStrokePeakTonnage_kN := rTotalTonnage_kN;
END_IF;
IF rActualCushionForce_kN > rStrokePeakCushForce_kN THEN
    rStrokePeakCushForce_kN := rActualCushionForce_kN;
END_IF;
IF rAbsTransXErr_mm > rStrokePeakXErr_mm THEN
    rStrokePeakXErr_mm := rAbsTransXErr_mm;
END_IF;
IF bBDCDetectedPulse THEN
    rStrokeBDCActual_mm := rVotedSlidePos_mm;
END_IF;
IF bStrokeWrapPulse THEN
    IF rStrokeTimer_ms > 200.0 THEN
        rStrokePeriod_ms := rStrokeTimer_ms;
        rActualStrokeRate_spm := 60000.0 / rStrokePeriod_ms;
    END_IF;
    rStrokeTimer_ms := 0.0;
END_IF;
rPrevCrankAngle_deg := rVotedCrankAngle_deg;

(* ============================================================================================================ *)
(* PHASE 2: DYNAMIC ELECTRONIC CAMMING & FIRST-PRINCIPLES 8x8 DISCRETE STATE-SPACE OBSERVER                     *)
(* ============================================================================================================ *)
(* --- 2.1 DYNAMIC ELECTRONIC CAMMING CURVE GENERATOR (ECCENTRIC LINK-DRIVE + 3D TRANSFER RAIL SPLINES) --- *)
(* Base crank angular speed [deg/s] from target stroke rate [spm] *)
rCamEccOmega_rad_s := (rTargetStrokeRate_spm * 6.0) * 0.0174532925;

(* Select Electronic Cam Curve Profile across 4 Industrial Stamping Profiles *)
CASE iSelectedCamProfile OF
    1: (* Profile 1: Deep-Draw Pendulum Link-Drive (Soft Impact @ 135 deg, Dwell @ 180 deg, Fast Return) *)
        IF rVotedCrankAngle_deg < 110.0 THEN
            (* Rapid approach segment 0..110 [deg]: 5th-order smooth jerk-free polynomial *)
            rCamPhaseNorm := rVotedCrankAngle_deg / 110.0;
            rCamPolyS2 := rCamPhaseNorm * rCamPhaseNorm;
            rCamPolyS3 := rCamPolyS2 * rCamPhaseNorm;
            rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
            rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
            rCamRefSlidePos_mm := 520.0 * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5));
            rCamRefSlideVel_mm_s := (520.0 / 110.0) * (rTargetStrokeRate_spm * 6.0) * ((30.0 * rCamPolyS2) - (60.0 * rCamPolyS3) + (30.0 * rCamPolyS4));
            rCamLinkKinRatio := 1.05;
        ELSIF rVotedCrankAngle_deg < 175.0 THEN
            (* Controlled constant-velocity deep-draw window 110..175 [deg] *)
            rCamPhaseNorm := (rVotedCrankAngle_deg - 110.0) / 65.0;
            rCamPolyS2 := rCamPhaseNorm * rCamPhaseNorm;
            rCamPolyS3 := rCamPolyS2 * rCamPhaseNorm;
            rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
            rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
            rCamRefSlidePos_mm := 520.0 + (280.0 * ((1.25 * rCamPhaseNorm) - (0.35 * rCamPolyS3) + (0.10 * rCamPolyS5)));
            IF rCamRefSlidePos_mm > 800.0 THEN
                rCamRefSlidePos_mm := 800.0;
            END_IF;
            rCamRefSlideVel_mm_s := (280.0 / 65.0) * (rTargetStrokeRate_spm * 6.0) * (1.25 - (1.05 * rCamPolyS2) + (0.50 * rCamPolyS4));
            rCamLinkKinRatio := 2.85;
        ELSIF rVotedCrankAngle_deg <= 185.0 THEN
            (* Bottom-Dead-Center Coining & Material Stress-Relief Dwell 175..185 [deg] *)
            rCamRefSlidePos_mm := 800.0;
            rCamRefSlideVel_mm_s := 0.0;
            rCamLinkKinRatio := 4.50;
        ELSIF rVotedCrankAngle_deg < 270.0 THEN
            (* Controlled Stripping & Cushion Follow-Up Return 185..270 [deg] *)
            rCamPhaseNorm := (rVotedCrankAngle_deg - 185.0) / 85.0;
            rCamPolyS2 := rCamPhaseNorm * rCamPhaseNorm;
            rCamPolyS3 := rCamPolyS2 * rCamPhaseNorm;
            rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
            rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
            rCamRefSlidePos_mm := 800.0 - (380.0 * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5)));
            rCamRefSlideVel_mm_s := -(380.0 / 85.0) * (rTargetStrokeRate_spm * 6.0) * ((30.0 * rCamPolyS2) - (60.0 * rCamPolyS3) + (30.0 * rCamPolyS4));
            rCamLinkKinRatio := 1.65;
        ELSE
            (* High-Speed Return to TDC 270..360 [deg] *)
            rCamPhaseNorm := (rVotedCrankAngle_deg - 270.0) / 90.0;
            rCamPolyS2 := rCamPhaseNorm * rCamPhaseNorm;
            rCamPolyS3 := rCamPolyS2 * rCamPhaseNorm;
            rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
            rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
            rCamRefSlidePos_mm := 420.0 * (1.0 - ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5)));
            rCamRefSlideVel_mm_s := -(420.0 / 90.0) * (rTargetStrokeRate_spm * 6.0) * ((30.0 * rCamPolyS2) - (60.0 * rCamPolyS3) + (30.0 * rCamPolyS4));
            rCamLinkKinRatio := 1.00;
        END_IF;
    2: (* Profile 2: High-Speed Continuous Harmonic Sync (Up to 45 [spm] Blanking/Shallow Draw) *)
        rCamPhaseNorm := rVotedCrankAngle_deg * 0.0174532925;
        rCamRefSlidePos_mm := 400.0 * (1.0 - COS(rCamPhaseNorm));
        rCamRefSlideVel_mm_s := 400.0 * rCamEccOmega_rad_s * SIN(rCamPhaseNorm);
        rCamLinkKinRatio := 1.25 + (1.50 * (1.0 - COS(rCamPhaseNorm)));
    3: (* Profile 3: Precision Coining & Restrike Double-Hit Dwell Profile *)
        IF rVotedCrankAngle_deg < 150.0 THEN
            rCamPhaseNorm := rVotedCrankAngle_deg / 150.0;
            rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
            rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
            rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
            rCamRefSlidePos_mm := 800.0 * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5));
            rCamRefSlideVel_mm_s := (800.0 / 150.0) * (rTargetStrokeRate_spm * 6.0) * ((30.0 * rCamPhaseNorm * rCamPhaseNorm) - (60.0 * rCamPolyS3) + (30.0 * rCamPolyS4));
            rCamLinkKinRatio := 1.90;
        ELSIF rVotedCrankAngle_deg <= 210.0 THEN
            (* Extended 60 [deg] BDC Coining Hold *)
            rCamRefSlidePos_mm := 800.0;
            rCamRefSlideVel_mm_s := 0.0;
            rCamLinkKinRatio := 5.00;
        ELSE
            rCamPhaseNorm := (rVotedCrankAngle_deg - 210.0) / 150.0;
            rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
            rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
            rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
            rCamRefSlidePos_mm := 800.0 * (1.0 - ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5)));
            rCamRefSlideVel_mm_s := -(800.0 / 150.0) * (rTargetStrokeRate_spm * 6.0) * ((30.0 * rCamPhaseNorm * rCamPhaseNorm) - (60.0 * rCamPolyS3) + (30.0 * rCamPolyS4));
            rCamLinkKinRatio := 1.35;
        END_IF;
    ELSE (* Profile 4: Soft-Touch Cushion Pre-Acceleration & Noise-Reduction Profile *)
        rCamPhaseNorm := rVotedCrankAngle_deg * 0.0174532925;
        rCamRefSlidePos_mm := 400.0 * (1.0 - COS(rCamPhaseNorm)) - (24.0 * SIN(2.0 * rCamPhaseNorm));
        IF rCamRefSlidePos_mm < 0.0 THEN
            rCamRefSlidePos_mm := 0.0;
        ELSIF rCamRefSlidePos_mm > 800.0 THEN
            rCamRefSlidePos_mm := 800.0;
        END_IF;
        rCamRefSlideVel_mm_s := (400.0 * SIN(rCamPhaseNorm) - (48.0 * COS(2.0 * rCamPhaseNorm))) * rCamEccOmega_rad_s;
        rCamLinkKinRatio := 2.10;
END_CASE;

(* --- 2.2 HYDRO-PNEUMATIC DIE CUSHION PRE-ACCELERATION & BHF PROFILE --- *)
IF (rVotedCrankAngle_deg >= 105.0) AND (rVotedCrankAngle_deg < 120.0) THEN
    (* Pre-accelerate die cushion downward 15 [deg] prior to upper die contact to eliminate impact shock *)
    rCamPhaseNorm := (rVotedCrankAngle_deg - 105.0) / 15.0;
    rCamRefCushPos_mm := 180.0 - (12.0 * rCamPhaseNorm * rCamPhaseNorm);
    rCamRefCushPress_bar := (rTargetCushionForce_kN / (100.0 * rCushionPistonArea_m2)) * 0.72;
    rCamCushionPreAccel_bar := 14.0 * rCamPhaseNorm;
ELSIF (rVotedCrankAngle_deg >= 120.0) AND (rVotedCrankAngle_deg <= 185.0) THEN
    (* Active blank-holder draw stroke: track slide travel down to 0 [mm] cushion bottom *)
    rCamRefCushPos_mm := MAX(0.0, 800.0 - rCamRefSlidePos_mm);
    rCamRefCushPress_bar := rTargetCushionForce_kN / (100.0 * rCushionPistonArea_m2);
    rCamCushionPreAccel_bar := 0.0;
ELSIF (rVotedCrankAngle_deg > 185.0) AND (rVotedCrankAngle_deg <= 240.0) THEN
    (* Controlled delay-ejector recovery to prevent part springback distortion *)
    rCamPhaseNorm := (rVotedCrankAngle_deg - 185.0) / 55.0;
    rCamRefCushPos_mm := 180.0 * ((3.0 * rCamPhaseNorm * rCamPhaseNorm) - (2.0 * rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm));
    rCamRefCushPress_bar := (rTargetCushionForce_kN / (100.0 * rCushionPistonArea_m2)) * 0.35;
    rCamCushionPreAccel_bar := 0.0;
ELSE
    rCamRefCushPos_mm := 180.0;
    rCamRefCushPress_bar := (rTargetCushionForce_kN / (100.0 * rCushionPistonArea_m2)) * 0.55;
    rCamCushionPreAccel_bar := 0.0;
END_IF;

(* --- 2.3 3D DUAL-AXIS ELECTRONIC TRANSFER FEEDER BAR CAMMING (X/Y/Z < 0.1 mm SYNC) --- *)
bTransferCollisionWindowSafe := (rVotedCrankAngle_deg >= rTransferWindowStart_deg) OR (rVotedCrankAngle_deg <= rTransferWindowEnd_deg);
IF (rVotedCrankAngle_deg >= 235.0) AND (rVotedCrankAngle_deg < 275.0) THEN
    (* Phase A: Transfer Y-Axis Clamp Gripper Inward & Z-Axis Initial Lift *)
    rCamPhaseNorm := (rVotedCrankAngle_deg - 235.0) / 40.0;
    rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
    rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
    rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
    rCamRefTransX_mm := 0.0;
    rCamRefTransY_mm := rTargetTransferClampY_mm * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5));
    rCamRefTransZ_mm := rTargetTransferLiftZ_mm * 0.5 * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5));
ELSIF (rVotedCrankAngle_deg >= 275.0) AND (rVotedCrankAngle_deg <= 360.0) THEN
    (* Phase B: High-Speed X-Axis Part Advance Pitch + Full Z-Lift Clearance *)
    rCamPhaseNorm := (rVotedCrankAngle_deg - 275.0) / 110.0;
    rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
    rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
    rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
    rCamRefTransX_mm := rTargetTransferPitchX_mm * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5));
    rCamRefTransY_mm := rTargetTransferClampY_mm;
    rCamRefTransZ_mm := rTargetTransferLiftZ_mm;
ELSIF rVotedCrankAngle_deg < 25.0 THEN
    (* Phase C: Finish X-Axis Advance Settling into Next Die Station *)
    rCamPhaseNorm := (rVotedCrankAngle_deg + 85.0) / 110.0;
    rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
    rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
    rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
    rCamRefTransX_mm := rTargetTransferPitchX_mm * ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5));
    rCamRefTransY_mm := rTargetTransferClampY_mm;
    rCamRefTransZ_mm := rTargetTransferLiftZ_mm * (1.0 - (0.3 * (rVotedCrankAngle_deg / 25.0)));
ELSIF (rVotedCrankAngle_deg >= 25.0) AND (rVotedCrankAngle_deg < 65.0) THEN
    (* Phase D: Z-Axis Lower onto Die Locating Pins & Y-Axis Unclamp *)
    rCamPhaseNorm := (rVotedCrankAngle_deg - 25.0) / 40.0;
    rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
    rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
    rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
    rCamRefTransX_mm := rTargetTransferPitchX_mm;
    rCamRefTransY_mm := rTargetTransferClampY_mm * (1.0 - ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5)));
    rCamRefTransZ_mm := rTargetTransferLiftZ_mm * 0.7 * (1.0 - ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5)));
ELSIF (rVotedCrankAngle_deg >= 65.0) AND (rVotedCrankAngle_deg <= 115.0) THEN
    (* Phase E: Fast X-Axis Return Stroke Outside Die Envelope *)
    rCamPhaseNorm := (rVotedCrankAngle_deg - 65.0) / 50.0;
    rCamPolyS3 := rCamPhaseNorm * rCamPhaseNorm * rCamPhaseNorm;
    rCamPolyS4 := rCamPolyS3 * rCamPhaseNorm;
    rCamPolyS5 := rCamPolyS4 * rCamPhaseNorm;
    rCamRefTransX_mm := rTargetTransferPitchX_mm * (1.0 - ((10.0 * rCamPolyS3) - (15.0 * rCamPolyS4) + (6.0 * rCamPolyS5)));
    rCamRefTransY_mm := 0.0;
    rCamRefTransZ_mm := 0.0;
ELSE
    (* Phase F: Die Forming Zone (115..235 deg) — Transfer Rails Parked Safely Outside Die *)
    rCamRefTransX_mm := 0.0;
    rCamRefTransY_mm := 0.0;
    rCamRefTransZ_mm := 0.0;
END_IF;

(* --- 2.4 THERMAL CROWN STRETCH & BDC COMPENSATION MODEL --- *)
(* Steel press uprights & tie-rods expand ~11.5 [um/m/degC] across 3.8 [m] effective frame height *)
rThermalDriftComp_mm := (rCrownTemp_degC - 22.0) * 0.0115 * 3.80;
IF rThermalDriftComp_mm < -0.50 THEN
    rThermalDriftComp_mm := -0.50;
ELSIF rThermalDriftComp_mm > 1.80 THEN
    rThermalDriftComp_mm := 1.80;
END_IF;

(* --- 2.5 ASSEMBLE SCALED MEASUREMENT VECTOR y_meas[1..8] --- *)
rObs_yMeas1 := rVotedSlidePos_mm - rCamRefSlidePos_mm;
rObs_yMeas2 := rSlideVel_mm_s - rCamRefSlideVel_mm_s;
rObs_yMeas3 := rTotalTonnage_kN * 0.001;
rObs_yMeas4 := rActualCushionForce_kN * 0.01;
rObs_yMeas5 := rVotedCushionPress_bar;
rObs_yMeas6 := rTransXFollowingErr_mm;
rObs_yMeas7 := rTransZFollowingErr_mm;
rObs_yMeas8 := rCrownTemp_degC - 22.0;

(* --- 2.6 EXPLICIT UNROLLED 8x8 STATE PROPAGATION: x_pred = A*x + B*u --- *)
rObs_xPred1 := ((0.998500 * rObs_x1) + (0.002000 * rObs_x2) + (0.000400 * rObs_x3) + (0.000000 * rObs_x4) + (-0.000100 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000200 * rObs_x8)) + ((0.000300 * rObs_uPrev1) + (-0.000100 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000100 * rObs_uPrev8));
rObs_xPred2 := ((-0.042000 * rObs_x1) + (0.965000 * rObs_x2) + (0.185000 * rObs_x3) + (0.001200 * rObs_x4) + (-0.018000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (-0.000500 * rObs_x8)) + ((0.240000 * rObs_uPrev1) + (-0.015000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (-0.002000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.012000 * rObs_uPrev8));
rObs_xPred3 := ((-0.001500 * rObs_x1) + (-0.012000 * rObs_x2) + (0.912000 * rObs_x3) + (0.000000 * rObs_x4) + (0.004500 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.088000 * rObs_uPrev1) + (0.001000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (-0.000500 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_xPred4 := ((0.001800 * rObs_x1) + (0.001500 * rObs_x2) + (0.000000 * rObs_x3) + (0.996000 * rObs_x4) + (0.003200 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.014000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_xPred5 := ((-0.025000 * rObs_x1) + (-0.085000 * rObs_x2) + (0.000000 * rObs_x3) + (-0.045000 * rObs_x4) + (0.942000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000100 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.420000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_xPred6 := ((0.000000 * rObs_x1) + (0.000300 * rObs_x2) + (0.000100 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (0.885000 * rObs_x6) + (0.001500 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000200 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.065000 * rObs_uPrev3) + (0.001200 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_xPred7 := ((0.000200 * rObs_x1) + (0.000400 * rObs_x2) + (0.000000 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (0.001200 * rObs_x6) + (0.892000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000100 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.000800 * rObs_uPrev3) + (0.000500 * rObs_uPrev4) + (0.072000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_xPred8 := ((0.000100 * rObs_x1) + (0.000000 * rObs_x2) + (0.000300 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.999400 * rObs_x8)) + ((0.000200 * rObs_uPrev1) + (0.000100 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (-0.000100 * rObs_uPrev6) + (-0.000800 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));

(* --- 2.7 EXPLICIT UNROLLED 8x8 OUTPUT PREDICTION: y_hat = C*x + D*u --- *)
rObs_yHat1 := ((1.000000 * rObs_x1) + (0.000000 * rObs_x2) + (0.000000 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (1.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat2 := ((0.000000 * rObs_x1) + (1.000000 * rObs_x2) + (0.000000 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat3 := ((18.500000 * rObs_x1) + (0.250000 * rObs_x2) + (145.000000 * rObs_x3) + (0.000000 * rObs_x4) + (2.400000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (12.000000 * rObs_x8)) + ((1.250000 * rObs_uPrev1) + (0.150000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat4 := ((0.000000 * rObs_x1) + (0.000000 * rObs_x2) + (0.000000 * rObs_x3) + (0.450000 * rObs_x4) + (2.857000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.085000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat5 := ((0.000000 * rObs_x1) + (0.000000 * rObs_x2) + (0.000000 * rObs_x3) + (0.000000 * rObs_x4) + (1.000000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.030000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat6 := ((0.000000 * rObs_x1) + (0.000000 * rObs_x2) + (0.000000 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (1.000000 * rObs_x6) + (0.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.002000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat7 := ((0.000000 * rObs_x1) + (0.000000 * rObs_x2) + (0.000000 * rObs_x3) + (0.000000 * rObs_x4) + (0.000000 * rObs_x5) + (0.000000 * rObs_x6) + (1.000000 * rObs_x7) + (0.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.002000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (0.000000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));
rObs_yHat8 := ((0.000000 * rObs_x1) + (0.000000 * rObs_x2) + (0.020000 * rObs_x3) + (0.000000 * rObs_x4) + (0.005000 * rObs_x5) + (0.000000 * rObs_x6) + (0.000000 * rObs_x7) + (45.000000 * rObs_x8)) + ((0.000000 * rObs_uPrev1) + (0.000000 * rObs_uPrev2) + (0.000000 * rObs_uPrev3) + (0.000000 * rObs_uPrev4) + (0.000000 * rObs_uPrev5) + (0.000000 * rObs_uPrev6) + (-0.005000 * rObs_uPrev7) + (0.000000 * rObs_uPrev8));

(* --- 2.8 INNOVATION VECTOR & L2 NORM COMPUTATION --- *)
rObs_innov1 := rObs_yMeas1 - rObs_yHat1;
rObs_innov2 := rObs_yMeas2 - rObs_yHat2;
rObs_innov3 := rObs_yMeas3 - rObs_yHat3;
rObs_innov4 := rObs_yMeas4 - rObs_yHat4;
rObs_innov5 := rObs_yMeas5 - rObs_yHat5;
rObs_innov6 := rObs_yMeas6 - rObs_yHat6;
rObs_innov7 := rObs_yMeas7 - rObs_yHat7;
rObs_innov8 := rObs_yMeas8 - rObs_yHat8;
rObserverResidualNorm := SQRT(
    (rObs_innov1 * rObs_innov1) + (rObs_innov2 * rObs_innov2) +
    (rObs_innov3 * rObs_innov3) + (rObs_innov4 * rObs_innov4) +
    (rObs_innov5 * rObs_innov5) + (rObs_innov6 * rObs_innov6) +
    (rObs_innov7 * rObs_innov7) + (rObs_innov8 * rObs_innov8));

(* --- 2.9 EXPLICIT UNROLLED LUENBERGER OBSERVER CORRECTION: x[k+1] = x_pred + L*e --- *)
rObs_x1 := rObs_xPred1 + ((0.240000 * rObs_innov1) + (0.001000 * rObs_innov2) + (0.000500 * rObs_innov3) + (0.000000 * rObs_innov4) + (0.000000 * rObs_innov5) + (0.000000 * rObs_innov6) + (0.000000 * rObs_innov7) + (-0.005000 * rObs_innov8));
rObs_x2 := rObs_xPred2 + ((0.080000 * rObs_innov1) + (0.310000 * rObs_innov2) + (0.008000 * rObs_innov3) + (0.000000 * rObs_innov4) + (-0.002000 * rObs_innov5) + (0.000000 * rObs_innov6) + (0.000000 * rObs_innov7) + (0.000000 * rObs_innov8));
rObs_x3 := rObs_xPred3 + ((0.005000 * rObs_innov1) + (0.015000 * rObs_innov2) + (0.004500 * rObs_innov3) + (0.000000 * rObs_innov4) + (0.001000 * rObs_innov5) + (0.000000 * rObs_innov6) + (0.000000 * rObs_innov7) + (0.000000 * rObs_innov8));
rObs_x4 := rObs_xPred4 + ((0.000000 * rObs_innov1) + (0.000000 * rObs_innov2) + (0.000000 * rObs_innov3) + (0.220000 * rObs_innov4) + (0.008000 * rObs_innov5) + (0.000000 * rObs_innov6) + (0.000000 * rObs_innov7) + (0.000000 * rObs_innov8));
rObs_x5 := rObs_xPred5 + ((0.000000 * rObs_innov1) + (-0.002000 * rObs_innov2) + (0.001000 * rObs_innov3) + (0.035000 * rObs_innov4) + (0.280000 * rObs_innov5) + (0.000000 * rObs_innov6) + (0.000000 * rObs_innov7) + (0.000000 * rObs_innov8));
rObs_x6 := rObs_xPred6 + ((0.000000 * rObs_innov1) + (0.000000 * rObs_innov2) + (0.000000 * rObs_innov3) + (0.000000 * rObs_innov4) + (0.000000 * rObs_innov5) + (0.340000 * rObs_innov6) + (0.002000 * rObs_innov7) + (0.000000 * rObs_innov8));
rObs_x7 := rObs_xPred7 + ((0.000000 * rObs_innov1) + (0.000000 * rObs_innov2) + (0.000000 * rObs_innov3) + (0.000000 * rObs_innov4) + (0.000000 * rObs_innov5) + (0.002000 * rObs_innov6) + (0.340000 * rObs_innov7) + (0.000000 * rObs_innov8));
rObs_x8 := rObs_xPred8 + ((0.002000 * rObs_innov1) + (0.000000 * rObs_innov2) + (0.000100 * rObs_innov3) + (0.000000 * rObs_innov4) + (0.000000 * rObs_innov5) + (0.000000 * rObs_innov6) + (0.000000 * rObs_innov7) + (0.015000 * rObs_innov8));

(* Physical State-Space Anti-Windup Clamping *)
rObs_x1 := LIMIT(-50.0, rObs_x1, 50.0);
rObs_x2 := LIMIT(-1500.0, rObs_x2, 1500.0);
rObs_x3 := LIMIT(-150.0, rObs_x3, 150.0);
rObs_x4 := LIMIT(-50.0, rObs_x4, 250.0);
rObs_x5 := LIMIT(0.0, rObs_x5, 320.0);
rObs_x6 := LIMIT(-25.0, rObs_x6, 25.0);
rObs_x7 := LIMIT(-25.0, rObs_x7, 25.0);
rObs_x8 := LIMIT(-2.0, rObs_x8, 5.0);

(* ============================================================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                    *)
(* ============================================================================================================ *)
(* --- 3.1 INITIALIZE HORIZON STATE X_k0 & FEEDFORWARD DISTURBANCE / REFERENCE TRAJECTORY --- *)
rMPC_X_k0_1 := rObs_x1;
rMPC_X_k0_2 := rObs_x2;
rMPC_X_k0_3 := rObs_x3;
rMPC_X_k0_4 := rObs_x4;
rMPC_X_k0_5 := rObs_x5;
rMPC_X_k0_6 := rObs_x6;
rMPC_X_k0_7 := rObs_x7;
rMPC_X_k0_8 := rObs_x8;
rMPC_Disturb1 := rThermalDriftComp_mm * 0.05;
rMPC_Disturb2 := -0.004 * rTotalTonnage_kN;
rMPC_Disturb5 := rCamCushionPreAccel_bar;

(* Feedforward control references across 8 MIMO channels *)
rMPC_URef1 := LIMIT(-110.0, (rCamRefSlideVel_mm_s * 0.085) + (rTotalTonnage_kN * 0.0022), 110.0);
rMPC_URef2 := LIMIT(-95.0, (rCamRefCushPress_bar - rVotedCushionPress_bar) * 0.85, 95.0);
rMPC_URef3 := LIMIT(-95.0, (rCamRefTransX_mm - rVotedTransXPos_mm) * 1.40, 95.0);
rMPC_URef4 := LIMIT(-95.0, (rCamRefTransY_mm - rTransYPos_mm) * 1.15, 95.0);
rMPC_URef5 := LIMIT(-95.0, (rCamRefTransZ_mm - rVotedTransZPos_mm) * 1.45, 95.0);
IF (rVotedCrankAngle_deg >= 290.0) OR (rVotedCrankAngle_deg <= 40.0) THEN
    rMPC_URef6 := 65.0; (* Active electrostatic blank spray pulse during feed *)
ELSE
    rMPC_URef6 := 5.0;
END_IF;
rMPC_URef7 := LIMIT(0.0, (rCrownTemp_degC - 26.0) * 6.5, 100.0);
rMPC_URef8 := 6.20;

(* Horizon Reference Step k=0 *)
rMPC_Xref_k0_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k0_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k0_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k0_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k0_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k0_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k0_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k0_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=1 *)
rMPC_Xref_k1_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k1_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k1_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k1_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k1_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k1_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k1_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k1_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=2 *)
rMPC_Xref_k2_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k2_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k2_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k2_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k2_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k2_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k2_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k2_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=3 *)
rMPC_Xref_k3_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k3_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k3_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k3_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k3_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k3_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k3_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k3_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=4 *)
rMPC_Xref_k4_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k4_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k4_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k4_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k4_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k4_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k4_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k4_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=5 *)
rMPC_Xref_k5_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k5_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k5_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k5_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k5_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k5_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k5_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k5_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=6 *)
rMPC_Xref_k6_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k6_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k6_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k6_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k6_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k6_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k6_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k6_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=7 *)
rMPC_Xref_k7_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k7_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k7_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k7_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k7_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k7_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k7_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k7_8 := 0.0; (* Zero crown thermal drift [mm] *)
(* Horizon Reference Step k=8 *)
rMPC_Xref_k8_1 := 0.0; (* Zero slide tracking error [mm] *)
rMPC_Xref_k8_2 := 0.0; (* Zero velocity deviation [mm/s] *)
rMPC_Xref_k8_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)
rMPC_Xref_k8_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)
rMPC_Xref_k8_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)
rMPC_Xref_k8_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)
rMPC_Xref_k8_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)
rMPC_Xref_k8_8 := 0.0; (* Zero crown thermal drift [mm] *)

(* Warm-Start Horizon Control Shift U[k] <- U[k+1] *)
rMPC_U_k0_1 := rMPC_U_k1_1;
rMPC_U_k0_2 := rMPC_U_k1_2;
rMPC_U_k0_3 := rMPC_U_k1_3;
rMPC_U_k0_4 := rMPC_U_k1_4;
rMPC_U_k0_5 := rMPC_U_k1_5;
rMPC_U_k0_6 := rMPC_U_k1_6;
rMPC_U_k0_7 := rMPC_U_k1_7;
rMPC_U_k0_8 := rMPC_U_k1_8;
rMPC_U_k1_1 := rMPC_U_k2_1;
rMPC_U_k1_2 := rMPC_U_k2_2;
rMPC_U_k1_3 := rMPC_U_k2_3;
rMPC_U_k1_4 := rMPC_U_k2_4;
rMPC_U_k1_5 := rMPC_U_k2_5;
rMPC_U_k1_6 := rMPC_U_k2_6;
rMPC_U_k1_7 := rMPC_U_k2_7;
rMPC_U_k1_8 := rMPC_U_k2_8;
rMPC_U_k2_1 := rMPC_U_k3_1;
rMPC_U_k2_2 := rMPC_U_k3_2;
rMPC_U_k2_3 := rMPC_U_k3_3;
rMPC_U_k2_4 := rMPC_U_k3_4;
rMPC_U_k2_5 := rMPC_U_k3_5;
rMPC_U_k2_6 := rMPC_U_k3_6;
rMPC_U_k2_7 := rMPC_U_k3_7;
rMPC_U_k2_8 := rMPC_U_k3_8;
rMPC_U_k3_1 := rMPC_U_k4_1;
rMPC_U_k3_2 := rMPC_U_k4_2;
rMPC_U_k3_3 := rMPC_U_k4_3;
rMPC_U_k3_4 := rMPC_U_k4_4;
rMPC_U_k3_5 := rMPC_U_k4_5;
rMPC_U_k3_6 := rMPC_U_k4_6;
rMPC_U_k3_7 := rMPC_U_k4_7;
rMPC_U_k3_8 := rMPC_U_k4_8;
rMPC_U_k4_1 := rMPC_U_k5_1;
rMPC_U_k4_2 := rMPC_U_k5_2;
rMPC_U_k4_3 := rMPC_U_k5_3;
rMPC_U_k4_4 := rMPC_U_k5_4;
rMPC_U_k4_5 := rMPC_U_k5_5;
rMPC_U_k4_6 := rMPC_U_k5_6;
rMPC_U_k4_7 := rMPC_U_k5_7;
rMPC_U_k4_8 := rMPC_U_k5_8;
rMPC_U_k5_1 := rMPC_U_k6_1;
rMPC_U_k5_2 := rMPC_U_k6_2;
rMPC_U_k5_3 := rMPC_U_k6_3;
rMPC_U_k5_4 := rMPC_U_k6_4;
rMPC_U_k5_5 := rMPC_U_k6_5;
rMPC_U_k5_6 := rMPC_U_k6_6;
rMPC_U_k5_7 := rMPC_U_k6_7;
rMPC_U_k5_8 := rMPC_U_k6_8;
rMPC_U_k6_1 := rMPC_U_k7_1;
rMPC_U_k6_2 := rMPC_U_k7_2;
rMPC_U_k6_3 := rMPC_U_k7_3;
rMPC_U_k6_4 := rMPC_U_k7_4;
rMPC_U_k6_5 := rMPC_U_k7_5;
rMPC_U_k6_6 := rMPC_U_k7_6;
rMPC_U_k6_7 := rMPC_U_k7_7;
rMPC_U_k6_8 := rMPC_U_k7_8;
rMPC_U_k7_1 := rMPC_URef1;
rMPC_U_k7_2 := rMPC_URef2;
rMPC_U_k7_3 := rMPC_URef3;
rMPC_U_k7_4 := rMPC_URef4;
rMPC_U_k7_5 := rMPC_URef5;
rMPC_U_k7_6 := rMPC_URef6;
rMPC_U_k7_7 := rMPC_URef7;
rMPC_U_k7_8 := rMPC_URef8;

(* --- 3.2 UNROLLED PGD ITERATION 1 OF 2: FORWARD ROLLOUT -> ADJOINT -> GRADIENT -> PROJECTION --- *)
(* Forward Rollout Step k=0 -> k=1 *)
rMPC_X_k1_1 := ((0.998500 * rMPC_X_k0_1) + (0.002000 * rMPC_X_k0_2) + (0.000400 * rMPC_X_k0_3) + (-0.000100 * rMPC_X_k0_5) + (0.000200 * rMPC_X_k0_8)) + ((0.000300 * rMPC_U_k0_1) + (-0.000100 * rMPC_U_k0_2) + (0.000100 * rMPC_U_k0_8)) + rMPC_Disturb1;
rMPC_X_k1_2 := ((-0.042000 * rMPC_X_k0_1) + (0.965000 * rMPC_X_k0_2) + (0.185000 * rMPC_X_k0_3) + (0.001200 * rMPC_X_k0_4) + (-0.018000 * rMPC_X_k0_5) + (-0.000500 * rMPC_X_k0_8)) + ((0.240000 * rMPC_U_k0_1) + (-0.015000 * rMPC_U_k0_2) + (-0.002000 * rMPC_U_k0_6) + (0.012000 * rMPC_U_k0_8)) + rMPC_Disturb2;
rMPC_X_k1_3 := ((-0.001500 * rMPC_X_k0_1) + (-0.012000 * rMPC_X_k0_2) + (0.912000 * rMPC_X_k0_3) + (0.004500 * rMPC_X_k0_5)) + ((0.088000 * rMPC_U_k0_1) + (0.001000 * rMPC_U_k0_2) + (-0.000500 * rMPC_U_k0_6));
rMPC_X_k1_4 := ((0.001800 * rMPC_X_k0_1) + (0.001500 * rMPC_X_k0_2) + (0.996000 * rMPC_X_k0_4) + (0.003200 * rMPC_X_k0_5)) + ((0.014000 * rMPC_U_k0_2));
rMPC_X_k1_5 := ((-0.025000 * rMPC_X_k0_1) + (-0.085000 * rMPC_X_k0_2) + (-0.045000 * rMPC_X_k0_4) + (0.942000 * rMPC_X_k0_5) + (0.000100 * rMPC_X_k0_8)) + ((0.420000 * rMPC_U_k0_2)) + rMPC_Disturb5;
rMPC_X_k1_6 := ((0.000300 * rMPC_X_k0_2) + (0.000100 * rMPC_X_k0_3) + (0.885000 * rMPC_X_k0_6) + (0.001500 * rMPC_X_k0_7)) + ((0.000200 * rMPC_U_k0_1) + (0.065000 * rMPC_U_k0_3) + (0.001200 * rMPC_U_k0_4));
rMPC_X_k1_7 := ((0.000200 * rMPC_X_k0_1) + (0.000400 * rMPC_X_k0_2) + (0.001200 * rMPC_X_k0_6) + (0.892000 * rMPC_X_k0_7)) + ((0.000100 * rMPC_U_k0_1) + (0.000800 * rMPC_U_k0_3) + (0.000500 * rMPC_U_k0_4) + (0.072000 * rMPC_U_k0_5));
rMPC_X_k1_8 := ((0.000100 * rMPC_X_k0_1) + (0.000300 * rMPC_X_k0_3) + (0.999400 * rMPC_X_k0_8)) + ((0.000200 * rMPC_U_k0_1) + (0.000100 * rMPC_U_k0_2) + (-0.000100 * rMPC_U_k0_6) + (-0.000800 * rMPC_U_k0_7));
(* Forward Rollout Step k=1 -> k=2 *)
rMPC_X_k2_1 := ((0.998500 * rMPC_X_k1_1) + (0.002000 * rMPC_X_k1_2) + (0.000400 * rMPC_X_k1_3) + (-0.000100 * rMPC_X_k1_5) + (0.000200 * rMPC_X_k1_8)) + ((0.000300 * rMPC_U_k1_1) + (-0.000100 * rMPC_U_k1_2) + (0.000100 * rMPC_U_k1_8)) + rMPC_Disturb1;
rMPC_X_k2_2 := ((-0.042000 * rMPC_X_k1_1) + (0.965000 * rMPC_X_k1_2) + (0.185000 * rMPC_X_k1_3) + (0.001200 * rMPC_X_k1_4) + (-0.018000 * rMPC_X_k1_5) + (-0.000500 * rMPC_X_k1_8)) + ((0.240000 * rMPC_U_k1_1) + (-0.015000 * rMPC_U_k1_2) + (-0.002000 * rMPC_U_k1_6) + (0.012000 * rMPC_U_k1_8)) + rMPC_Disturb2;
rMPC_X_k2_3 := ((-0.001500 * rMPC_X_k1_1) + (-0.012000 * rMPC_X_k1_2) + (0.912000 * rMPC_X_k1_3) + (0.004500 * rMPC_X_k1_5)) + ((0.088000 * rMPC_U_k1_1) + (0.001000 * rMPC_U_k1_2) + (-0.000500 * rMPC_U_k1_6));
rMPC_X_k2_4 := ((0.001800 * rMPC_X_k1_1) + (0.001500 * rMPC_X_k1_2) + (0.996000 * rMPC_X_k1_4) + (0.003200 * rMPC_X_k1_5)) + ((0.014000 * rMPC_U_k1_2));
rMPC_X_k2_5 := ((-0.025000 * rMPC_X_k1_1) + (-0.085000 * rMPC_X_k1_2) + (-0.045000 * rMPC_X_k1_4) + (0.942000 * rMPC_X_k1_5) + (0.000100 * rMPC_X_k1_8)) + ((0.420000 * rMPC_U_k1_2)) + rMPC_Disturb5;
rMPC_X_k2_6 := ((0.000300 * rMPC_X_k1_2) + (0.000100 * rMPC_X_k1_3) + (0.885000 * rMPC_X_k1_6) + (0.001500 * rMPC_X_k1_7)) + ((0.000200 * rMPC_U_k1_1) + (0.065000 * rMPC_U_k1_3) + (0.001200 * rMPC_U_k1_4));
rMPC_X_k2_7 := ((0.000200 * rMPC_X_k1_1) + (0.000400 * rMPC_X_k1_2) + (0.001200 * rMPC_X_k1_6) + (0.892000 * rMPC_X_k1_7)) + ((0.000100 * rMPC_U_k1_1) + (0.000800 * rMPC_U_k1_3) + (0.000500 * rMPC_U_k1_4) + (0.072000 * rMPC_U_k1_5));
rMPC_X_k2_8 := ((0.000100 * rMPC_X_k1_1) + (0.000300 * rMPC_X_k1_3) + (0.999400 * rMPC_X_k1_8)) + ((0.000200 * rMPC_U_k1_1) + (0.000100 * rMPC_U_k1_2) + (-0.000100 * rMPC_U_k1_6) + (-0.000800 * rMPC_U_k1_7));
(* Forward Rollout Step k=2 -> k=3 *)
rMPC_X_k3_1 := ((0.998500 * rMPC_X_k2_1) + (0.002000 * rMPC_X_k2_2) + (0.000400 * rMPC_X_k2_3) + (-0.000100 * rMPC_X_k2_5) + (0.000200 * rMPC_X_k2_8)) + ((0.000300 * rMPC_U_k2_1) + (-0.000100 * rMPC_U_k2_2) + (0.000100 * rMPC_U_k2_8)) + rMPC_Disturb1;
rMPC_X_k3_2 := ((-0.042000 * rMPC_X_k2_1) + (0.965000 * rMPC_X_k2_2) + (0.185000 * rMPC_X_k2_3) + (0.001200 * rMPC_X_k2_4) + (-0.018000 * rMPC_X_k2_5) + (-0.000500 * rMPC_X_k2_8)) + ((0.240000 * rMPC_U_k2_1) + (-0.015000 * rMPC_U_k2_2) + (-0.002000 * rMPC_U_k2_6) + (0.012000 * rMPC_U_k2_8)) + rMPC_Disturb2;
rMPC_X_k3_3 := ((-0.001500 * rMPC_X_k2_1) + (-0.012000 * rMPC_X_k2_2) + (0.912000 * rMPC_X_k2_3) + (0.004500 * rMPC_X_k2_5)) + ((0.088000 * rMPC_U_k2_1) + (0.001000 * rMPC_U_k2_2) + (-0.000500 * rMPC_U_k2_6));
rMPC_X_k3_4 := ((0.001800 * rMPC_X_k2_1) + (0.001500 * rMPC_X_k2_2) + (0.996000 * rMPC_X_k2_4) + (0.003200 * rMPC_X_k2_5)) + ((0.014000 * rMPC_U_k2_2));
rMPC_X_k3_5 := ((-0.025000 * rMPC_X_k2_1) + (-0.085000 * rMPC_X_k2_2) + (-0.045000 * rMPC_X_k2_4) + (0.942000 * rMPC_X_k2_5) + (0.000100 * rMPC_X_k2_8)) + ((0.420000 * rMPC_U_k2_2)) + rMPC_Disturb5;
rMPC_X_k3_6 := ((0.000300 * rMPC_X_k2_2) + (0.000100 * rMPC_X_k2_3) + (0.885000 * rMPC_X_k2_6) + (0.001500 * rMPC_X_k2_7)) + ((0.000200 * rMPC_U_k2_1) + (0.065000 * rMPC_U_k2_3) + (0.001200 * rMPC_U_k2_4));
rMPC_X_k3_7 := ((0.000200 * rMPC_X_k2_1) + (0.000400 * rMPC_X_k2_2) + (0.001200 * rMPC_X_k2_6) + (0.892000 * rMPC_X_k2_7)) + ((0.000100 * rMPC_U_k2_1) + (0.000800 * rMPC_U_k2_3) + (0.000500 * rMPC_U_k2_4) + (0.072000 * rMPC_U_k2_5));
rMPC_X_k3_8 := ((0.000100 * rMPC_X_k2_1) + (0.000300 * rMPC_X_k2_3) + (0.999400 * rMPC_X_k2_8)) + ((0.000200 * rMPC_U_k2_1) + (0.000100 * rMPC_U_k2_2) + (-0.000100 * rMPC_U_k2_6) + (-0.000800 * rMPC_U_k2_7));
(* Forward Rollout Step k=3 -> k=4 *)
rMPC_X_k4_1 := ((0.998500 * rMPC_X_k3_1) + (0.002000 * rMPC_X_k3_2) + (0.000400 * rMPC_X_k3_3) + (-0.000100 * rMPC_X_k3_5) + (0.000200 * rMPC_X_k3_8)) + ((0.000300 * rMPC_U_k3_1) + (-0.000100 * rMPC_U_k3_2) + (0.000100 * rMPC_U_k3_8)) + rMPC_Disturb1;
rMPC_X_k4_2 := ((-0.042000 * rMPC_X_k3_1) + (0.965000 * rMPC_X_k3_2) + (0.185000 * rMPC_X_k3_3) + (0.001200 * rMPC_X_k3_4) + (-0.018000 * rMPC_X_k3_5) + (-0.000500 * rMPC_X_k3_8)) + ((0.240000 * rMPC_U_k3_1) + (-0.015000 * rMPC_U_k3_2) + (-0.002000 * rMPC_U_k3_6) + (0.012000 * rMPC_U_k3_8)) + rMPC_Disturb2;
rMPC_X_k4_3 := ((-0.001500 * rMPC_X_k3_1) + (-0.012000 * rMPC_X_k3_2) + (0.912000 * rMPC_X_k3_3) + (0.004500 * rMPC_X_k3_5)) + ((0.088000 * rMPC_U_k3_1) + (0.001000 * rMPC_U_k3_2) + (-0.000500 * rMPC_U_k3_6));
rMPC_X_k4_4 := ((0.001800 * rMPC_X_k3_1) + (0.001500 * rMPC_X_k3_2) + (0.996000 * rMPC_X_k3_4) + (0.003200 * rMPC_X_k3_5)) + ((0.014000 * rMPC_U_k3_2));
rMPC_X_k4_5 := ((-0.025000 * rMPC_X_k3_1) + (-0.085000 * rMPC_X_k3_2) + (-0.045000 * rMPC_X_k3_4) + (0.942000 * rMPC_X_k3_5) + (0.000100 * rMPC_X_k3_8)) + ((0.420000 * rMPC_U_k3_2)) + rMPC_Disturb5;
rMPC_X_k4_6 := ((0.000300 * rMPC_X_k3_2) + (0.000100 * rMPC_X_k3_3) + (0.885000 * rMPC_X_k3_6) + (0.001500 * rMPC_X_k3_7)) + ((0.000200 * rMPC_U_k3_1) + (0.065000 * rMPC_U_k3_3) + (0.001200 * rMPC_U_k3_4));
rMPC_X_k4_7 := ((0.000200 * rMPC_X_k3_1) + (0.000400 * rMPC_X_k3_2) + (0.001200 * rMPC_X_k3_6) + (0.892000 * rMPC_X_k3_7)) + ((0.000100 * rMPC_U_k3_1) + (0.000800 * rMPC_U_k3_3) + (0.000500 * rMPC_U_k3_4) + (0.072000 * rMPC_U_k3_5));
rMPC_X_k4_8 := ((0.000100 * rMPC_X_k3_1) + (0.000300 * rMPC_X_k3_3) + (0.999400 * rMPC_X_k3_8)) + ((0.000200 * rMPC_U_k3_1) + (0.000100 * rMPC_U_k3_2) + (-0.000100 * rMPC_U_k3_6) + (-0.000800 * rMPC_U_k3_7));
(* Forward Rollout Step k=4 -> k=5 *)
rMPC_X_k5_1 := ((0.998500 * rMPC_X_k4_1) + (0.002000 * rMPC_X_k4_2) + (0.000400 * rMPC_X_k4_3) + (-0.000100 * rMPC_X_k4_5) + (0.000200 * rMPC_X_k4_8)) + ((0.000300 * rMPC_U_k4_1) + (-0.000100 * rMPC_U_k4_2) + (0.000100 * rMPC_U_k4_8)) + rMPC_Disturb1;
rMPC_X_k5_2 := ((-0.042000 * rMPC_X_k4_1) + (0.965000 * rMPC_X_k4_2) + (0.185000 * rMPC_X_k4_3) + (0.001200 * rMPC_X_k4_4) + (-0.018000 * rMPC_X_k4_5) + (-0.000500 * rMPC_X_k4_8)) + ((0.240000 * rMPC_U_k4_1) + (-0.015000 * rMPC_U_k4_2) + (-0.002000 * rMPC_U_k4_6) + (0.012000 * rMPC_U_k4_8)) + rMPC_Disturb2;
rMPC_X_k5_3 := ((-0.001500 * rMPC_X_k4_1) + (-0.012000 * rMPC_X_k4_2) + (0.912000 * rMPC_X_k4_3) + (0.004500 * rMPC_X_k4_5)) + ((0.088000 * rMPC_U_k4_1) + (0.001000 * rMPC_U_k4_2) + (-0.000500 * rMPC_U_k4_6));
rMPC_X_k5_4 := ((0.001800 * rMPC_X_k4_1) + (0.001500 * rMPC_X_k4_2) + (0.996000 * rMPC_X_k4_4) + (0.003200 * rMPC_X_k4_5)) + ((0.014000 * rMPC_U_k4_2));
rMPC_X_k5_5 := ((-0.025000 * rMPC_X_k4_1) + (-0.085000 * rMPC_X_k4_2) + (-0.045000 * rMPC_X_k4_4) + (0.942000 * rMPC_X_k4_5) + (0.000100 * rMPC_X_k4_8)) + ((0.420000 * rMPC_U_k4_2)) + rMPC_Disturb5;
rMPC_X_k5_6 := ((0.000300 * rMPC_X_k4_2) + (0.000100 * rMPC_X_k4_3) + (0.885000 * rMPC_X_k4_6) + (0.001500 * rMPC_X_k4_7)) + ((0.000200 * rMPC_U_k4_1) + (0.065000 * rMPC_U_k4_3) + (0.001200 * rMPC_U_k4_4));
rMPC_X_k5_7 := ((0.000200 * rMPC_X_k4_1) + (0.000400 * rMPC_X_k4_2) + (0.001200 * rMPC_X_k4_6) + (0.892000 * rMPC_X_k4_7)) + ((0.000100 * rMPC_U_k4_1) + (0.000800 * rMPC_U_k4_3) + (0.000500 * rMPC_U_k4_4) + (0.072000 * rMPC_U_k4_5));
rMPC_X_k5_8 := ((0.000100 * rMPC_X_k4_1) + (0.000300 * rMPC_X_k4_3) + (0.999400 * rMPC_X_k4_8)) + ((0.000200 * rMPC_U_k4_1) + (0.000100 * rMPC_U_k4_2) + (-0.000100 * rMPC_U_k4_6) + (-0.000800 * rMPC_U_k4_7));
(* Forward Rollout Step k=5 -> k=6 *)
rMPC_X_k6_1 := ((0.998500 * rMPC_X_k5_1) + (0.002000 * rMPC_X_k5_2) + (0.000400 * rMPC_X_k5_3) + (-0.000100 * rMPC_X_k5_5) + (0.000200 * rMPC_X_k5_8)) + ((0.000300 * rMPC_U_k5_1) + (-0.000100 * rMPC_U_k5_2) + (0.000100 * rMPC_U_k5_8)) + rMPC_Disturb1;
rMPC_X_k6_2 := ((-0.042000 * rMPC_X_k5_1) + (0.965000 * rMPC_X_k5_2) + (0.185000 * rMPC_X_k5_3) + (0.001200 * rMPC_X_k5_4) + (-0.018000 * rMPC_X_k5_5) + (-0.000500 * rMPC_X_k5_8)) + ((0.240000 * rMPC_U_k5_1) + (-0.015000 * rMPC_U_k5_2) + (-0.002000 * rMPC_U_k5_6) + (0.012000 * rMPC_U_k5_8)) + rMPC_Disturb2;
rMPC_X_k6_3 := ((-0.001500 * rMPC_X_k5_1) + (-0.012000 * rMPC_X_k5_2) + (0.912000 * rMPC_X_k5_3) + (0.004500 * rMPC_X_k5_5)) + ((0.088000 * rMPC_U_k5_1) + (0.001000 * rMPC_U_k5_2) + (-0.000500 * rMPC_U_k5_6));
rMPC_X_k6_4 := ((0.001800 * rMPC_X_k5_1) + (0.001500 * rMPC_X_k5_2) + (0.996000 * rMPC_X_k5_4) + (0.003200 * rMPC_X_k5_5)) + ((0.014000 * rMPC_U_k5_2));
rMPC_X_k6_5 := ((-0.025000 * rMPC_X_k5_1) + (-0.085000 * rMPC_X_k5_2) + (-0.045000 * rMPC_X_k5_4) + (0.942000 * rMPC_X_k5_5) + (0.000100 * rMPC_X_k5_8)) + ((0.420000 * rMPC_U_k5_2)) + rMPC_Disturb5;
rMPC_X_k6_6 := ((0.000300 * rMPC_X_k5_2) + (0.000100 * rMPC_X_k5_3) + (0.885000 * rMPC_X_k5_6) + (0.001500 * rMPC_X_k5_7)) + ((0.000200 * rMPC_U_k5_1) + (0.065000 * rMPC_U_k5_3) + (0.001200 * rMPC_U_k5_4));
rMPC_X_k6_7 := ((0.000200 * rMPC_X_k5_1) + (0.000400 * rMPC_X_k5_2) + (0.001200 * rMPC_X_k5_6) + (0.892000 * rMPC_X_k5_7)) + ((0.000100 * rMPC_U_k5_1) + (0.000800 * rMPC_U_k5_3) + (0.000500 * rMPC_U_k5_4) + (0.072000 * rMPC_U_k5_5));
rMPC_X_k6_8 := ((0.000100 * rMPC_X_k5_1) + (0.000300 * rMPC_X_k5_3) + (0.999400 * rMPC_X_k5_8)) + ((0.000200 * rMPC_U_k5_1) + (0.000100 * rMPC_U_k5_2) + (-0.000100 * rMPC_U_k5_6) + (-0.000800 * rMPC_U_k5_7));
(* Forward Rollout Step k=6 -> k=7 *)
rMPC_X_k7_1 := ((0.998500 * rMPC_X_k6_1) + (0.002000 * rMPC_X_k6_2) + (0.000400 * rMPC_X_k6_3) + (-0.000100 * rMPC_X_k6_5) + (0.000200 * rMPC_X_k6_8)) + ((0.000300 * rMPC_U_k6_1) + (-0.000100 * rMPC_U_k6_2) + (0.000100 * rMPC_U_k6_8)) + rMPC_Disturb1;
rMPC_X_k7_2 := ((-0.042000 * rMPC_X_k6_1) + (0.965000 * rMPC_X_k6_2) + (0.185000 * rMPC_X_k6_3) + (0.001200 * rMPC_X_k6_4) + (-0.018000 * rMPC_X_k6_5) + (-0.000500 * rMPC_X_k6_8)) + ((0.240000 * rMPC_U_k6_1) + (-0.015000 * rMPC_U_k6_2) + (-0.002000 * rMPC_U_k6_6) + (0.012000 * rMPC_U_k6_8)) + rMPC_Disturb2;
rMPC_X_k7_3 := ((-0.001500 * rMPC_X_k6_1) + (-0.012000 * rMPC_X_k6_2) + (0.912000 * rMPC_X_k6_3) + (0.004500 * rMPC_X_k6_5)) + ((0.088000 * rMPC_U_k6_1) + (0.001000 * rMPC_U_k6_2) + (-0.000500 * rMPC_U_k6_6));
rMPC_X_k7_4 := ((0.001800 * rMPC_X_k6_1) + (0.001500 * rMPC_X_k6_2) + (0.996000 * rMPC_X_k6_4) + (0.003200 * rMPC_X_k6_5)) + ((0.014000 * rMPC_U_k6_2));
rMPC_X_k7_5 := ((-0.025000 * rMPC_X_k6_1) + (-0.085000 * rMPC_X_k6_2) + (-0.045000 * rMPC_X_k6_4) + (0.942000 * rMPC_X_k6_5) + (0.000100 * rMPC_X_k6_8)) + ((0.420000 * rMPC_U_k6_2)) + rMPC_Disturb5;
rMPC_X_k7_6 := ((0.000300 * rMPC_X_k6_2) + (0.000100 * rMPC_X_k6_3) + (0.885000 * rMPC_X_k6_6) + (0.001500 * rMPC_X_k6_7)) + ((0.000200 * rMPC_U_k6_1) + (0.065000 * rMPC_U_k6_3) + (0.001200 * rMPC_U_k6_4));
rMPC_X_k7_7 := ((0.000200 * rMPC_X_k6_1) + (0.000400 * rMPC_X_k6_2) + (0.001200 * rMPC_X_k6_6) + (0.892000 * rMPC_X_k6_7)) + ((0.000100 * rMPC_U_k6_1) + (0.000800 * rMPC_U_k6_3) + (0.000500 * rMPC_U_k6_4) + (0.072000 * rMPC_U_k6_5));
rMPC_X_k7_8 := ((0.000100 * rMPC_X_k6_1) + (0.000300 * rMPC_X_k6_3) + (0.999400 * rMPC_X_k6_8)) + ((0.000200 * rMPC_U_k6_1) + (0.000100 * rMPC_U_k6_2) + (-0.000100 * rMPC_U_k6_6) + (-0.000800 * rMPC_U_k6_7));
(* Forward Rollout Step k=7 -> k=8 *)
rMPC_X_k8_1 := ((0.998500 * rMPC_X_k7_1) + (0.002000 * rMPC_X_k7_2) + (0.000400 * rMPC_X_k7_3) + (-0.000100 * rMPC_X_k7_5) + (0.000200 * rMPC_X_k7_8)) + ((0.000300 * rMPC_U_k7_1) + (-0.000100 * rMPC_U_k7_2) + (0.000100 * rMPC_U_k7_8)) + rMPC_Disturb1;
rMPC_X_k8_2 := ((-0.042000 * rMPC_X_k7_1) + (0.965000 * rMPC_X_k7_2) + (0.185000 * rMPC_X_k7_3) + (0.001200 * rMPC_X_k7_4) + (-0.018000 * rMPC_X_k7_5) + (-0.000500 * rMPC_X_k7_8)) + ((0.240000 * rMPC_U_k7_1) + (-0.015000 * rMPC_U_k7_2) + (-0.002000 * rMPC_U_k7_6) + (0.012000 * rMPC_U_k7_8)) + rMPC_Disturb2;
rMPC_X_k8_3 := ((-0.001500 * rMPC_X_k7_1) + (-0.012000 * rMPC_X_k7_2) + (0.912000 * rMPC_X_k7_3) + (0.004500 * rMPC_X_k7_5)) + ((0.088000 * rMPC_U_k7_1) + (0.001000 * rMPC_U_k7_2) + (-0.000500 * rMPC_U_k7_6));
rMPC_X_k8_4 := ((0.001800 * rMPC_X_k7_1) + (0.001500 * rMPC_X_k7_2) + (0.996000 * rMPC_X_k7_4) + (0.003200 * rMPC_X_k7_5)) + ((0.014000 * rMPC_U_k7_2));
rMPC_X_k8_5 := ((-0.025000 * rMPC_X_k7_1) + (-0.085000 * rMPC_X_k7_2) + (-0.045000 * rMPC_X_k7_4) + (0.942000 * rMPC_X_k7_5) + (0.000100 * rMPC_X_k7_8)) + ((0.420000 * rMPC_U_k7_2)) + rMPC_Disturb5;
rMPC_X_k8_6 := ((0.000300 * rMPC_X_k7_2) + (0.000100 * rMPC_X_k7_3) + (0.885000 * rMPC_X_k7_6) + (0.001500 * rMPC_X_k7_7)) + ((0.000200 * rMPC_U_k7_1) + (0.065000 * rMPC_U_k7_3) + (0.001200 * rMPC_U_k7_4));
rMPC_X_k8_7 := ((0.000200 * rMPC_X_k7_1) + (0.000400 * rMPC_X_k7_2) + (0.001200 * rMPC_X_k7_6) + (0.892000 * rMPC_X_k7_7)) + ((0.000100 * rMPC_U_k7_1) + (0.000800 * rMPC_U_k7_3) + (0.000500 * rMPC_U_k7_4) + (0.072000 * rMPC_U_k7_5));
rMPC_X_k8_8 := ((0.000100 * rMPC_X_k7_1) + (0.000300 * rMPC_X_k7_3) + (0.999400 * rMPC_X_k7_8)) + ((0.000200 * rMPC_U_k7_1) + (0.000100 * rMPC_U_k7_2) + (-0.000100 * rMPC_U_k7_6) + (-0.000800 * rMPC_U_k7_7));
(* Terminal Adjoint Co-State Lambda_k8 = P * (X_k8 - Xref_k8) *)
rMPC_Lam_k8_1 := cMPC_P1 * (rMPC_X_k8_1 - rMPC_Xref_k8_1);
rMPC_Lam_k8_2 := cMPC_P2 * (rMPC_X_k8_2 - rMPC_Xref_k8_2);
rMPC_Lam_k8_3 := cMPC_P3 * (rMPC_X_k8_3 - rMPC_Xref_k8_3);
rMPC_Lam_k8_4 := cMPC_P4 * (rMPC_X_k8_4 - rMPC_Xref_k8_4);
rMPC_Lam_k8_5 := cMPC_P5 * (rMPC_X_k8_5 - rMPC_Xref_k8_5);
rMPC_Lam_k8_6 := cMPC_P6 * (rMPC_X_k8_6 - rMPC_Xref_k8_6);
rMPC_Lam_k8_7 := cMPC_P7 * (rMPC_X_k8_7 - rMPC_Xref_k8_7);
rMPC_Lam_k8_8 := cMPC_P8 * (rMPC_X_k8_8 - rMPC_Xref_k8_8);
(* Backward Adjoint Sweep Step k=7 *)
rMPC_Lam_k7_1 := (cMPC_Q1 * (rMPC_X_k7_1 - rMPC_Xref_k7_1)) + ((0.998500 * rMPC_Lam_k8_1) + (-0.042000 * rMPC_Lam_k8_2) + (-0.001500 * rMPC_Lam_k8_3) + (0.001800 * rMPC_Lam_k8_4) + (-0.025000 * rMPC_Lam_k8_5) + (0.000200 * rMPC_Lam_k8_7) + (0.000100 * rMPC_Lam_k8_8));
rMPC_Lam_k7_2 := (cMPC_Q2 * (rMPC_X_k7_2 - rMPC_Xref_k7_2)) + ((0.002000 * rMPC_Lam_k8_1) + (0.965000 * rMPC_Lam_k8_2) + (-0.012000 * rMPC_Lam_k8_3) + (0.001500 * rMPC_Lam_k8_4) + (-0.085000 * rMPC_Lam_k8_5) + (0.000300 * rMPC_Lam_k8_6) + (0.000400 * rMPC_Lam_k8_7));
rMPC_Lam_k7_3 := (cMPC_Q3 * (rMPC_X_k7_3 - rMPC_Xref_k7_3)) + ((0.000400 * rMPC_Lam_k8_1) + (0.185000 * rMPC_Lam_k8_2) + (0.912000 * rMPC_Lam_k8_3) + (0.000100 * rMPC_Lam_k8_6) + (0.000300 * rMPC_Lam_k8_8));
rMPC_Lam_k7_4 := (cMPC_Q4 * (rMPC_X_k7_4 - rMPC_Xref_k7_4)) + ((0.001200 * rMPC_Lam_k8_2) + (0.996000 * rMPC_Lam_k8_4) + (-0.045000 * rMPC_Lam_k8_5));
rMPC_Lam_k7_5 := (cMPC_Q5 * (rMPC_X_k7_5 - rMPC_Xref_k7_5)) + ((-0.000100 * rMPC_Lam_k8_1) + (-0.018000 * rMPC_Lam_k8_2) + (0.004500 * rMPC_Lam_k8_3) + (0.003200 * rMPC_Lam_k8_4) + (0.942000 * rMPC_Lam_k8_5));
rMPC_Lam_k7_6 := (cMPC_Q6 * (rMPC_X_k7_6 - rMPC_Xref_k7_6)) + ((0.885000 * rMPC_Lam_k8_6) + (0.001200 * rMPC_Lam_k8_7));
rMPC_Lam_k7_7 := (cMPC_Q7 * (rMPC_X_k7_7 - rMPC_Xref_k7_7)) + ((0.001500 * rMPC_Lam_k8_6) + (0.892000 * rMPC_Lam_k8_7));
rMPC_Lam_k7_8 := (cMPC_Q8 * (rMPC_X_k7_8 - rMPC_Xref_k7_8)) + ((0.000200 * rMPC_Lam_k8_1) + (-0.000500 * rMPC_Lam_k8_2) + (0.000100 * rMPC_Lam_k8_5) + (0.999400 * rMPC_Lam_k8_8));
(* Backward Adjoint Sweep Step k=6 *)
rMPC_Lam_k6_1 := (cMPC_Q1 * (rMPC_X_k6_1 - rMPC_Xref_k6_1)) + ((0.998500 * rMPC_Lam_k7_1) + (-0.042000 * rMPC_Lam_k7_2) + (-0.001500 * rMPC_Lam_k7_3) + (0.001800 * rMPC_Lam_k7_4) + (-0.025000 * rMPC_Lam_k7_5) + (0.000200 * rMPC_Lam_k7_7) + (0.000100 * rMPC_Lam_k7_8));
rMPC_Lam_k6_2 := (cMPC_Q2 * (rMPC_X_k6_2 - rMPC_Xref_k6_2)) + ((0.002000 * rMPC_Lam_k7_1) + (0.965000 * rMPC_Lam_k7_2) + (-0.012000 * rMPC_Lam_k7_3) + (0.001500 * rMPC_Lam_k7_4) + (-0.085000 * rMPC_Lam_k7_5) + (0.000300 * rMPC_Lam_k7_6) + (0.000400 * rMPC_Lam_k7_7));
rMPC_Lam_k6_3 := (cMPC_Q3 * (rMPC_X_k6_3 - rMPC_Xref_k6_3)) + ((0.000400 * rMPC_Lam_k7_1) + (0.185000 * rMPC_Lam_k7_2) + (0.912000 * rMPC_Lam_k7_3) + (0.000100 * rMPC_Lam_k7_6) + (0.000300 * rMPC_Lam_k7_8));
rMPC_Lam_k6_4 := (cMPC_Q4 * (rMPC_X_k6_4 - rMPC_Xref_k6_4)) + ((0.001200 * rMPC_Lam_k7_2) + (0.996000 * rMPC_Lam_k7_4) + (-0.045000 * rMPC_Lam_k7_5));
rMPC_Lam_k6_5 := (cMPC_Q5 * (rMPC_X_k6_5 - rMPC_Xref_k6_5)) + ((-0.000100 * rMPC_Lam_k7_1) + (-0.018000 * rMPC_Lam_k7_2) + (0.004500 * rMPC_Lam_k7_3) + (0.003200 * rMPC_Lam_k7_4) + (0.942000 * rMPC_Lam_k7_5));
rMPC_Lam_k6_6 := (cMPC_Q6 * (rMPC_X_k6_6 - rMPC_Xref_k6_6)) + ((0.885000 * rMPC_Lam_k7_6) + (0.001200 * rMPC_Lam_k7_7));
rMPC_Lam_k6_7 := (cMPC_Q7 * (rMPC_X_k6_7 - rMPC_Xref_k6_7)) + ((0.001500 * rMPC_Lam_k7_6) + (0.892000 * rMPC_Lam_k7_7));
rMPC_Lam_k6_8 := (cMPC_Q8 * (rMPC_X_k6_8 - rMPC_Xref_k6_8)) + ((0.000200 * rMPC_Lam_k7_1) + (-0.000500 * rMPC_Lam_k7_2) + (0.000100 * rMPC_Lam_k7_5) + (0.999400 * rMPC_Lam_k7_8));
(* Backward Adjoint Sweep Step k=5 *)
rMPC_Lam_k5_1 := (cMPC_Q1 * (rMPC_X_k5_1 - rMPC_Xref_k5_1)) + ((0.998500 * rMPC_Lam_k6_1) + (-0.042000 * rMPC_Lam_k6_2) + (-0.001500 * rMPC_Lam_k6_3) + (0.001800 * rMPC_Lam_k6_4) + (-0.025000 * rMPC_Lam_k6_5) + (0.000200 * rMPC_Lam_k6_7) + (0.000100 * rMPC_Lam_k6_8));
rMPC_Lam_k5_2 := (cMPC_Q2 * (rMPC_X_k5_2 - rMPC_Xref_k5_2)) + ((0.002000 * rMPC_Lam_k6_1) + (0.965000 * rMPC_Lam_k6_2) + (-0.012000 * rMPC_Lam_k6_3) + (0.001500 * rMPC_Lam_k6_4) + (-0.085000 * rMPC_Lam_k6_5) + (0.000300 * rMPC_Lam_k6_6) + (0.000400 * rMPC_Lam_k6_7));
rMPC_Lam_k5_3 := (cMPC_Q3 * (rMPC_X_k5_3 - rMPC_Xref_k5_3)) + ((0.000400 * rMPC_Lam_k6_1) + (0.185000 * rMPC_Lam_k6_2) + (0.912000 * rMPC_Lam_k6_3) + (0.000100 * rMPC_Lam_k6_6) + (0.000300 * rMPC_Lam_k6_8));
rMPC_Lam_k5_4 := (cMPC_Q4 * (rMPC_X_k5_4 - rMPC_Xref_k5_4)) + ((0.001200 * rMPC_Lam_k6_2) + (0.996000 * rMPC_Lam_k6_4) + (-0.045000 * rMPC_Lam_k6_5));
rMPC_Lam_k5_5 := (cMPC_Q5 * (rMPC_X_k5_5 - rMPC_Xref_k5_5)) + ((-0.000100 * rMPC_Lam_k6_1) + (-0.018000 * rMPC_Lam_k6_2) + (0.004500 * rMPC_Lam_k6_3) + (0.003200 * rMPC_Lam_k6_4) + (0.942000 * rMPC_Lam_k6_5));
rMPC_Lam_k5_6 := (cMPC_Q6 * (rMPC_X_k5_6 - rMPC_Xref_k5_6)) + ((0.885000 * rMPC_Lam_k6_6) + (0.001200 * rMPC_Lam_k6_7));
rMPC_Lam_k5_7 := (cMPC_Q7 * (rMPC_X_k5_7 - rMPC_Xref_k5_7)) + ((0.001500 * rMPC_Lam_k6_6) + (0.892000 * rMPC_Lam_k6_7));
rMPC_Lam_k5_8 := (cMPC_Q8 * (rMPC_X_k5_8 - rMPC_Xref_k5_8)) + ((0.000200 * rMPC_Lam_k6_1) + (-0.000500 * rMPC_Lam_k6_2) + (0.000100 * rMPC_Lam_k6_5) + (0.999400 * rMPC_Lam_k6_8));
(* Backward Adjoint Sweep Step k=4 *)
rMPC_Lam_k4_1 := (cMPC_Q1 * (rMPC_X_k4_1 - rMPC_Xref_k4_1)) + ((0.998500 * rMPC_Lam_k5_1) + (-0.042000 * rMPC_Lam_k5_2) + (-0.001500 * rMPC_Lam_k5_3) + (0.001800 * rMPC_Lam_k5_4) + (-0.025000 * rMPC_Lam_k5_5) + (0.000200 * rMPC_Lam_k5_7) + (0.000100 * rMPC_Lam_k5_8));
rMPC_Lam_k4_2 := (cMPC_Q2 * (rMPC_X_k4_2 - rMPC_Xref_k4_2)) + ((0.002000 * rMPC_Lam_k5_1) + (0.965000 * rMPC_Lam_k5_2) + (-0.012000 * rMPC_Lam_k5_3) + (0.001500 * rMPC_Lam_k5_4) + (-0.085000 * rMPC_Lam_k5_5) + (0.000300 * rMPC_Lam_k5_6) + (0.000400 * rMPC_Lam_k5_7));
rMPC_Lam_k4_3 := (cMPC_Q3 * (rMPC_X_k4_3 - rMPC_Xref_k4_3)) + ((0.000400 * rMPC_Lam_k5_1) + (0.185000 * rMPC_Lam_k5_2) + (0.912000 * rMPC_Lam_k5_3) + (0.000100 * rMPC_Lam_k5_6) + (0.000300 * rMPC_Lam_k5_8));
rMPC_Lam_k4_4 := (cMPC_Q4 * (rMPC_X_k4_4 - rMPC_Xref_k4_4)) + ((0.001200 * rMPC_Lam_k5_2) + (0.996000 * rMPC_Lam_k5_4) + (-0.045000 * rMPC_Lam_k5_5));
rMPC_Lam_k4_5 := (cMPC_Q5 * (rMPC_X_k4_5 - rMPC_Xref_k4_5)) + ((-0.000100 * rMPC_Lam_k5_1) + (-0.018000 * rMPC_Lam_k5_2) + (0.004500 * rMPC_Lam_k5_3) + (0.003200 * rMPC_Lam_k5_4) + (0.942000 * rMPC_Lam_k5_5));
rMPC_Lam_k4_6 := (cMPC_Q6 * (rMPC_X_k4_6 - rMPC_Xref_k4_6)) + ((0.885000 * rMPC_Lam_k5_6) + (0.001200 * rMPC_Lam_k5_7));
rMPC_Lam_k4_7 := (cMPC_Q7 * (rMPC_X_k4_7 - rMPC_Xref_k4_7)) + ((0.001500 * rMPC_Lam_k5_6) + (0.892000 * rMPC_Lam_k5_7));
rMPC_Lam_k4_8 := (cMPC_Q8 * (rMPC_X_k4_8 - rMPC_Xref_k4_8)) + ((0.000200 * rMPC_Lam_k5_1) + (-0.000500 * rMPC_Lam_k5_2) + (0.000100 * rMPC_Lam_k5_5) + (0.999400 * rMPC_Lam_k5_8));
(* Backward Adjoint Sweep Step k=3 *)
rMPC_Lam_k3_1 := (cMPC_Q1 * (rMPC_X_k3_1 - rMPC_Xref_k3_1)) + ((0.998500 * rMPC_Lam_k4_1) + (-0.042000 * rMPC_Lam_k4_2) + (-0.001500 * rMPC_Lam_k4_3) + (0.001800 * rMPC_Lam_k4_4) + (-0.025000 * rMPC_Lam_k4_5) + (0.000200 * rMPC_Lam_k4_7) + (0.000100 * rMPC_Lam_k4_8));
rMPC_Lam_k3_2 := (cMPC_Q2 * (rMPC_X_k3_2 - rMPC_Xref_k3_2)) + ((0.002000 * rMPC_Lam_k4_1) + (0.965000 * rMPC_Lam_k4_2) + (-0.012000 * rMPC_Lam_k4_3) + (0.001500 * rMPC_Lam_k4_4) + (-0.085000 * rMPC_Lam_k4_5) + (0.000300 * rMPC_Lam_k4_6) + (0.000400 * rMPC_Lam_k4_7));
rMPC_Lam_k3_3 := (cMPC_Q3 * (rMPC_X_k3_3 - rMPC_Xref_k3_3)) + ((0.000400 * rMPC_Lam_k4_1) + (0.185000 * rMPC_Lam_k4_2) + (0.912000 * rMPC_Lam_k4_3) + (0.000100 * rMPC_Lam_k4_6) + (0.000300 * rMPC_Lam_k4_8));
rMPC_Lam_k3_4 := (cMPC_Q4 * (rMPC_X_k3_4 - rMPC_Xref_k3_4)) + ((0.001200 * rMPC_Lam_k4_2) + (0.996000 * rMPC_Lam_k4_4) + (-0.045000 * rMPC_Lam_k4_5));
rMPC_Lam_k3_5 := (cMPC_Q5 * (rMPC_X_k3_5 - rMPC_Xref_k3_5)) + ((-0.000100 * rMPC_Lam_k4_1) + (-0.018000 * rMPC_Lam_k4_2) + (0.004500 * rMPC_Lam_k4_3) + (0.003200 * rMPC_Lam_k4_4) + (0.942000 * rMPC_Lam_k4_5));
rMPC_Lam_k3_6 := (cMPC_Q6 * (rMPC_X_k3_6 - rMPC_Xref_k3_6)) + ((0.885000 * rMPC_Lam_k4_6) + (0.001200 * rMPC_Lam_k4_7));
rMPC_Lam_k3_7 := (cMPC_Q7 * (rMPC_X_k3_7 - rMPC_Xref_k3_7)) + ((0.001500 * rMPC_Lam_k4_6) + (0.892000 * rMPC_Lam_k4_7));
rMPC_Lam_k3_8 := (cMPC_Q8 * (rMPC_X_k3_8 - rMPC_Xref_k3_8)) + ((0.000200 * rMPC_Lam_k4_1) + (-0.000500 * rMPC_Lam_k4_2) + (0.000100 * rMPC_Lam_k4_5) + (0.999400 * rMPC_Lam_k4_8));
(* Backward Adjoint Sweep Step k=2 *)
rMPC_Lam_k2_1 := (cMPC_Q1 * (rMPC_X_k2_1 - rMPC_Xref_k2_1)) + ((0.998500 * rMPC_Lam_k3_1) + (-0.042000 * rMPC_Lam_k3_2) + (-0.001500 * rMPC_Lam_k3_3) + (0.001800 * rMPC_Lam_k3_4) + (-0.025000 * rMPC_Lam_k3_5) + (0.000200 * rMPC_Lam_k3_7) + (0.000100 * rMPC_Lam_k3_8));
rMPC_Lam_k2_2 := (cMPC_Q2 * (rMPC_X_k2_2 - rMPC_Xref_k2_2)) + ((0.002000 * rMPC_Lam_k3_1) + (0.965000 * rMPC_Lam_k3_2) + (-0.012000 * rMPC_Lam_k3_3) + (0.001500 * rMPC_Lam_k3_4) + (-0.085000 * rMPC_Lam_k3_5) + (0.000300 * rMPC_Lam_k3_6) + (0.000400 * rMPC_Lam_k3_7));
rMPC_Lam_k2_3 := (cMPC_Q3 * (rMPC_X_k2_3 - rMPC_Xref_k2_3)) + ((0.000400 * rMPC_Lam_k3_1) + (0.185000 * rMPC_Lam_k3_2) + (0.912000 * rMPC_Lam_k3_3) + (0.000100 * rMPC_Lam_k3_6) + (0.000300 * rMPC_Lam_k3_8));
rMPC_Lam_k2_4 := (cMPC_Q4 * (rMPC_X_k2_4 - rMPC_Xref_k2_4)) + ((0.001200 * rMPC_Lam_k3_2) + (0.996000 * rMPC_Lam_k3_4) + (-0.045000 * rMPC_Lam_k3_5));
rMPC_Lam_k2_5 := (cMPC_Q5 * (rMPC_X_k2_5 - rMPC_Xref_k2_5)) + ((-0.000100 * rMPC_Lam_k3_1) + (-0.018000 * rMPC_Lam_k3_2) + (0.004500 * rMPC_Lam_k3_3) + (0.003200 * rMPC_Lam_k3_4) + (0.942000 * rMPC_Lam_k3_5));
rMPC_Lam_k2_6 := (cMPC_Q6 * (rMPC_X_k2_6 - rMPC_Xref_k2_6)) + ((0.885000 * rMPC_Lam_k3_6) + (0.001200 * rMPC_Lam_k3_7));
rMPC_Lam_k2_7 := (cMPC_Q7 * (rMPC_X_k2_7 - rMPC_Xref_k2_7)) + ((0.001500 * rMPC_Lam_k3_6) + (0.892000 * rMPC_Lam_k3_7));
rMPC_Lam_k2_8 := (cMPC_Q8 * (rMPC_X_k2_8 - rMPC_Xref_k2_8)) + ((0.000200 * rMPC_Lam_k3_1) + (-0.000500 * rMPC_Lam_k3_2) + (0.000100 * rMPC_Lam_k3_5) + (0.999400 * rMPC_Lam_k3_8));
(* Backward Adjoint Sweep Step k=1 *)
rMPC_Lam_k1_1 := (cMPC_Q1 * (rMPC_X_k1_1 - rMPC_Xref_k1_1)) + ((0.998500 * rMPC_Lam_k2_1) + (-0.042000 * rMPC_Lam_k2_2) + (-0.001500 * rMPC_Lam_k2_3) + (0.001800 * rMPC_Lam_k2_4) + (-0.025000 * rMPC_Lam_k2_5) + (0.000200 * rMPC_Lam_k2_7) + (0.000100 * rMPC_Lam_k2_8));
rMPC_Lam_k1_2 := (cMPC_Q2 * (rMPC_X_k1_2 - rMPC_Xref_k1_2)) + ((0.002000 * rMPC_Lam_k2_1) + (0.965000 * rMPC_Lam_k2_2) + (-0.012000 * rMPC_Lam_k2_3) + (0.001500 * rMPC_Lam_k2_4) + (-0.085000 * rMPC_Lam_k2_5) + (0.000300 * rMPC_Lam_k2_6) + (0.000400 * rMPC_Lam_k2_7));
rMPC_Lam_k1_3 := (cMPC_Q3 * (rMPC_X_k1_3 - rMPC_Xref_k1_3)) + ((0.000400 * rMPC_Lam_k2_1) + (0.185000 * rMPC_Lam_k2_2) + (0.912000 * rMPC_Lam_k2_3) + (0.000100 * rMPC_Lam_k2_6) + (0.000300 * rMPC_Lam_k2_8));
rMPC_Lam_k1_4 := (cMPC_Q4 * (rMPC_X_k1_4 - rMPC_Xref_k1_4)) + ((0.001200 * rMPC_Lam_k2_2) + (0.996000 * rMPC_Lam_k2_4) + (-0.045000 * rMPC_Lam_k2_5));
rMPC_Lam_k1_5 := (cMPC_Q5 * (rMPC_X_k1_5 - rMPC_Xref_k1_5)) + ((-0.000100 * rMPC_Lam_k2_1) + (-0.018000 * rMPC_Lam_k2_2) + (0.004500 * rMPC_Lam_k2_3) + (0.003200 * rMPC_Lam_k2_4) + (0.942000 * rMPC_Lam_k2_5));
rMPC_Lam_k1_6 := (cMPC_Q6 * (rMPC_X_k1_6 - rMPC_Xref_k1_6)) + ((0.885000 * rMPC_Lam_k2_6) + (0.001200 * rMPC_Lam_k2_7));
rMPC_Lam_k1_7 := (cMPC_Q7 * (rMPC_X_k1_7 - rMPC_Xref_k1_7)) + ((0.001500 * rMPC_Lam_k2_6) + (0.892000 * rMPC_Lam_k2_7));
rMPC_Lam_k1_8 := (cMPC_Q8 * (rMPC_X_k1_8 - rMPC_Xref_k1_8)) + ((0.000200 * rMPC_Lam_k2_1) + (-0.000500 * rMPC_Lam_k2_2) + (0.000100 * rMPC_Lam_k2_5) + (0.999400 * rMPC_Lam_k2_8));
(* Objective Gradient dJ/dU & Projected Box/Slew Update *)
rMPC_G_k0_1 := (cMPC_R1 * (rMPC_U_k0_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k0_1) - rObs_uPrev1 - rMPC_U_k1_1)) + ((0.000300 * rMPC_Lam_k1_1) + (0.240000 * rMPC_Lam_k1_2) + (0.088000 * rMPC_Lam_k1_3) + (0.000200 * rMPC_Lam_k1_6) + (0.000100 * rMPC_Lam_k1_7) + (0.000200 * rMPC_Lam_k1_8));
rMPC_U_k0_1 := LIMIT(cMPC_Umin1, rMPC_U_k0_1 - (rMPC_AlphaStep * rMPC_G_k0_1), cMPC_Umax1);
rMPC_U_k0_1 := LIMIT(rObs_uPrev1 - cMPC_DUmax1, rMPC_U_k0_1, rObs_uPrev1 + cMPC_DUmax1);
rMPC_G_k0_2 := (cMPC_R2 * (rMPC_U_k0_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k0_2) - rObs_uPrev2 - rMPC_U_k1_2)) + ((-0.000100 * rMPC_Lam_k1_1) + (-0.015000 * rMPC_Lam_k1_2) + (0.001000 * rMPC_Lam_k1_3) + (0.014000 * rMPC_Lam_k1_4) + (0.420000 * rMPC_Lam_k1_5) + (0.000100 * rMPC_Lam_k1_8));
rMPC_U_k0_2 := LIMIT(cMPC_Umin2, rMPC_U_k0_2 - (rMPC_AlphaStep * rMPC_G_k0_2), cMPC_Umax2);
rMPC_U_k0_2 := LIMIT(rObs_uPrev2 - cMPC_DUmax2, rMPC_U_k0_2, rObs_uPrev2 + cMPC_DUmax2);
rMPC_G_k0_3 := (cMPC_R3 * (rMPC_U_k0_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k0_3) - rObs_uPrev3 - rMPC_U_k1_3)) + ((0.065000 * rMPC_Lam_k1_6) + (0.000800 * rMPC_Lam_k1_7));
rMPC_U_k0_3 := LIMIT(cMPC_Umin3, rMPC_U_k0_3 - (rMPC_AlphaStep * rMPC_G_k0_3), cMPC_Umax3);
rMPC_U_k0_3 := LIMIT(rObs_uPrev3 - cMPC_DUmax3, rMPC_U_k0_3, rObs_uPrev3 + cMPC_DUmax3);
rMPC_G_k0_4 := (cMPC_R4 * (rMPC_U_k0_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k0_4) - rObs_uPrev4 - rMPC_U_k1_4)) + ((0.001200 * rMPC_Lam_k1_6) + (0.000500 * rMPC_Lam_k1_7));
rMPC_U_k0_4 := LIMIT(cMPC_Umin4, rMPC_U_k0_4 - (rMPC_AlphaStep * rMPC_G_k0_4), cMPC_Umax4);
rMPC_U_k0_4 := LIMIT(rObs_uPrev4 - cMPC_DUmax4, rMPC_U_k0_4, rObs_uPrev4 + cMPC_DUmax4);
rMPC_G_k0_5 := (cMPC_R5 * (rMPC_U_k0_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k0_5) - rObs_uPrev5 - rMPC_U_k1_5)) + ((0.072000 * rMPC_Lam_k1_7));
rMPC_U_k0_5 := LIMIT(cMPC_Umin5, rMPC_U_k0_5 - (rMPC_AlphaStep * rMPC_G_k0_5), cMPC_Umax5);
rMPC_U_k0_5 := LIMIT(rObs_uPrev5 - cMPC_DUmax5, rMPC_U_k0_5, rObs_uPrev5 + cMPC_DUmax5);
rMPC_G_k0_6 := (cMPC_R6 * (rMPC_U_k0_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k0_6) - rObs_uPrev6 - rMPC_U_k1_6)) + ((-0.002000 * rMPC_Lam_k1_2) + (-0.000500 * rMPC_Lam_k1_3) + (-0.000100 * rMPC_Lam_k1_8));
rMPC_U_k0_6 := LIMIT(cMPC_Umin6, rMPC_U_k0_6 - (rMPC_AlphaStep * rMPC_G_k0_6), cMPC_Umax6);
rMPC_U_k0_6 := LIMIT(rObs_uPrev6 - cMPC_DUmax6, rMPC_U_k0_6, rObs_uPrev6 + cMPC_DUmax6);
rMPC_G_k0_7 := (cMPC_R7 * (rMPC_U_k0_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k0_7) - rObs_uPrev7 - rMPC_U_k1_7)) + ((-0.000800 * rMPC_Lam_k1_8));
rMPC_U_k0_7 := LIMIT(cMPC_Umin7, rMPC_U_k0_7 - (rMPC_AlphaStep * rMPC_G_k0_7), cMPC_Umax7);
rMPC_U_k0_7 := LIMIT(rObs_uPrev7 - cMPC_DUmax7, rMPC_U_k0_7, rObs_uPrev7 + cMPC_DUmax7);
rMPC_G_k0_8 := (cMPC_R8 * (rMPC_U_k0_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k0_8) - rObs_uPrev8 - rMPC_U_k1_8)) + ((0.000100 * rMPC_Lam_k1_1) + (0.012000 * rMPC_Lam_k1_2));
rMPC_U_k0_8 := LIMIT(cMPC_Umin8, rMPC_U_k0_8 - (rMPC_AlphaStep * rMPC_G_k0_8), cMPC_Umax8);
rMPC_U_k0_8 := LIMIT(rObs_uPrev8 - cMPC_DUmax8, rMPC_U_k0_8, rObs_uPrev8 + cMPC_DUmax8);
rMPC_G_k1_1 := (cMPC_R1 * (rMPC_U_k1_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k1_1) - rMPC_U_k0_1 - rMPC_U_k2_1)) + ((0.000300 * rMPC_Lam_k2_1) + (0.240000 * rMPC_Lam_k2_2) + (0.088000 * rMPC_Lam_k2_3) + (0.000200 * rMPC_Lam_k2_6) + (0.000100 * rMPC_Lam_k2_7) + (0.000200 * rMPC_Lam_k2_8));
rMPC_U_k1_1 := LIMIT(cMPC_Umin1, rMPC_U_k1_1 - (rMPC_AlphaStep * rMPC_G_k1_1), cMPC_Umax1);
rMPC_U_k1_1 := LIMIT(rMPC_U_k0_1 - cMPC_DUmax1, rMPC_U_k1_1, rMPC_U_k0_1 + cMPC_DUmax1);
rMPC_G_k1_2 := (cMPC_R2 * (rMPC_U_k1_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k1_2) - rMPC_U_k0_2 - rMPC_U_k2_2)) + ((-0.000100 * rMPC_Lam_k2_1) + (-0.015000 * rMPC_Lam_k2_2) + (0.001000 * rMPC_Lam_k2_3) + (0.014000 * rMPC_Lam_k2_4) + (0.420000 * rMPC_Lam_k2_5) + (0.000100 * rMPC_Lam_k2_8));
rMPC_U_k1_2 := LIMIT(cMPC_Umin2, rMPC_U_k1_2 - (rMPC_AlphaStep * rMPC_G_k1_2), cMPC_Umax2);
rMPC_U_k1_2 := LIMIT(rMPC_U_k0_2 - cMPC_DUmax2, rMPC_U_k1_2, rMPC_U_k0_2 + cMPC_DUmax2);
rMPC_G_k1_3 := (cMPC_R3 * (rMPC_U_k1_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k1_3) - rMPC_U_k0_3 - rMPC_U_k2_3)) + ((0.065000 * rMPC_Lam_k2_6) + (0.000800 * rMPC_Lam_k2_7));
rMPC_U_k1_3 := LIMIT(cMPC_Umin3, rMPC_U_k1_3 - (rMPC_AlphaStep * rMPC_G_k1_3), cMPC_Umax3);
rMPC_U_k1_3 := LIMIT(rMPC_U_k0_3 - cMPC_DUmax3, rMPC_U_k1_3, rMPC_U_k0_3 + cMPC_DUmax3);
rMPC_G_k1_4 := (cMPC_R4 * (rMPC_U_k1_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k1_4) - rMPC_U_k0_4 - rMPC_U_k2_4)) + ((0.001200 * rMPC_Lam_k2_6) + (0.000500 * rMPC_Lam_k2_7));
rMPC_U_k1_4 := LIMIT(cMPC_Umin4, rMPC_U_k1_4 - (rMPC_AlphaStep * rMPC_G_k1_4), cMPC_Umax4);
rMPC_U_k1_4 := LIMIT(rMPC_U_k0_4 - cMPC_DUmax4, rMPC_U_k1_4, rMPC_U_k0_4 + cMPC_DUmax4);
rMPC_G_k1_5 := (cMPC_R5 * (rMPC_U_k1_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k1_5) - rMPC_U_k0_5 - rMPC_U_k2_5)) + ((0.072000 * rMPC_Lam_k2_7));
rMPC_U_k1_5 := LIMIT(cMPC_Umin5, rMPC_U_k1_5 - (rMPC_AlphaStep * rMPC_G_k1_5), cMPC_Umax5);
rMPC_U_k1_5 := LIMIT(rMPC_U_k0_5 - cMPC_DUmax5, rMPC_U_k1_5, rMPC_U_k0_5 + cMPC_DUmax5);
rMPC_G_k1_6 := (cMPC_R6 * (rMPC_U_k1_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k1_6) - rMPC_U_k0_6 - rMPC_U_k2_6)) + ((-0.002000 * rMPC_Lam_k2_2) + (-0.000500 * rMPC_Lam_k2_3) + (-0.000100 * rMPC_Lam_k2_8));
rMPC_U_k1_6 := LIMIT(cMPC_Umin6, rMPC_U_k1_6 - (rMPC_AlphaStep * rMPC_G_k1_6), cMPC_Umax6);
rMPC_U_k1_6 := LIMIT(rMPC_U_k0_6 - cMPC_DUmax6, rMPC_U_k1_6, rMPC_U_k0_6 + cMPC_DUmax6);
rMPC_G_k1_7 := (cMPC_R7 * (rMPC_U_k1_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k1_7) - rMPC_U_k0_7 - rMPC_U_k2_7)) + ((-0.000800 * rMPC_Lam_k2_8));
rMPC_U_k1_7 := LIMIT(cMPC_Umin7, rMPC_U_k1_7 - (rMPC_AlphaStep * rMPC_G_k1_7), cMPC_Umax7);
rMPC_U_k1_7 := LIMIT(rMPC_U_k0_7 - cMPC_DUmax7, rMPC_U_k1_7, rMPC_U_k0_7 + cMPC_DUmax7);
rMPC_G_k1_8 := (cMPC_R8 * (rMPC_U_k1_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k1_8) - rMPC_U_k0_8 - rMPC_U_k2_8)) + ((0.000100 * rMPC_Lam_k2_1) + (0.012000 * rMPC_Lam_k2_2));
rMPC_U_k1_8 := LIMIT(cMPC_Umin8, rMPC_U_k1_8 - (rMPC_AlphaStep * rMPC_G_k1_8), cMPC_Umax8);
rMPC_U_k1_8 := LIMIT(rMPC_U_k0_8 - cMPC_DUmax8, rMPC_U_k1_8, rMPC_U_k0_8 + cMPC_DUmax8);
rMPC_G_k2_1 := (cMPC_R1 * (rMPC_U_k2_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k2_1) - rMPC_U_k1_1 - rMPC_U_k3_1)) + ((0.000300 * rMPC_Lam_k3_1) + (0.240000 * rMPC_Lam_k3_2) + (0.088000 * rMPC_Lam_k3_3) + (0.000200 * rMPC_Lam_k3_6) + (0.000100 * rMPC_Lam_k3_7) + (0.000200 * rMPC_Lam_k3_8));
rMPC_U_k2_1 := LIMIT(cMPC_Umin1, rMPC_U_k2_1 - (rMPC_AlphaStep * rMPC_G_k2_1), cMPC_Umax1);
rMPC_U_k2_1 := LIMIT(rMPC_U_k1_1 - cMPC_DUmax1, rMPC_U_k2_1, rMPC_U_k1_1 + cMPC_DUmax1);
rMPC_G_k2_2 := (cMPC_R2 * (rMPC_U_k2_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k2_2) - rMPC_U_k1_2 - rMPC_U_k3_2)) + ((-0.000100 * rMPC_Lam_k3_1) + (-0.015000 * rMPC_Lam_k3_2) + (0.001000 * rMPC_Lam_k3_3) + (0.014000 * rMPC_Lam_k3_4) + (0.420000 * rMPC_Lam_k3_5) + (0.000100 * rMPC_Lam_k3_8));
rMPC_U_k2_2 := LIMIT(cMPC_Umin2, rMPC_U_k2_2 - (rMPC_AlphaStep * rMPC_G_k2_2), cMPC_Umax2);
rMPC_U_k2_2 := LIMIT(rMPC_U_k1_2 - cMPC_DUmax2, rMPC_U_k2_2, rMPC_U_k1_2 + cMPC_DUmax2);
rMPC_G_k2_3 := (cMPC_R3 * (rMPC_U_k2_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k2_3) - rMPC_U_k1_3 - rMPC_U_k3_3)) + ((0.065000 * rMPC_Lam_k3_6) + (0.000800 * rMPC_Lam_k3_7));
rMPC_U_k2_3 := LIMIT(cMPC_Umin3, rMPC_U_k2_3 - (rMPC_AlphaStep * rMPC_G_k2_3), cMPC_Umax3);
rMPC_U_k2_3 := LIMIT(rMPC_U_k1_3 - cMPC_DUmax3, rMPC_U_k2_3, rMPC_U_k1_3 + cMPC_DUmax3);
rMPC_G_k2_4 := (cMPC_R4 * (rMPC_U_k2_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k2_4) - rMPC_U_k1_4 - rMPC_U_k3_4)) + ((0.001200 * rMPC_Lam_k3_6) + (0.000500 * rMPC_Lam_k3_7));
rMPC_U_k2_4 := LIMIT(cMPC_Umin4, rMPC_U_k2_4 - (rMPC_AlphaStep * rMPC_G_k2_4), cMPC_Umax4);
rMPC_U_k2_4 := LIMIT(rMPC_U_k1_4 - cMPC_DUmax4, rMPC_U_k2_4, rMPC_U_k1_4 + cMPC_DUmax4);
rMPC_G_k2_5 := (cMPC_R5 * (rMPC_U_k2_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k2_5) - rMPC_U_k1_5 - rMPC_U_k3_5)) + ((0.072000 * rMPC_Lam_k3_7));
rMPC_U_k2_5 := LIMIT(cMPC_Umin5, rMPC_U_k2_5 - (rMPC_AlphaStep * rMPC_G_k2_5), cMPC_Umax5);
rMPC_U_k2_5 := LIMIT(rMPC_U_k1_5 - cMPC_DUmax5, rMPC_U_k2_5, rMPC_U_k1_5 + cMPC_DUmax5);
rMPC_G_k2_6 := (cMPC_R6 * (rMPC_U_k2_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k2_6) - rMPC_U_k1_6 - rMPC_U_k3_6)) + ((-0.002000 * rMPC_Lam_k3_2) + (-0.000500 * rMPC_Lam_k3_3) + (-0.000100 * rMPC_Lam_k3_8));
rMPC_U_k2_6 := LIMIT(cMPC_Umin6, rMPC_U_k2_6 - (rMPC_AlphaStep * rMPC_G_k2_6), cMPC_Umax6);
rMPC_U_k2_6 := LIMIT(rMPC_U_k1_6 - cMPC_DUmax6, rMPC_U_k2_6, rMPC_U_k1_6 + cMPC_DUmax6);
rMPC_G_k2_7 := (cMPC_R7 * (rMPC_U_k2_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k2_7) - rMPC_U_k1_7 - rMPC_U_k3_7)) + ((-0.000800 * rMPC_Lam_k3_8));
rMPC_U_k2_7 := LIMIT(cMPC_Umin7, rMPC_U_k2_7 - (rMPC_AlphaStep * rMPC_G_k2_7), cMPC_Umax7);
rMPC_U_k2_7 := LIMIT(rMPC_U_k1_7 - cMPC_DUmax7, rMPC_U_k2_7, rMPC_U_k1_7 + cMPC_DUmax7);
rMPC_G_k2_8 := (cMPC_R8 * (rMPC_U_k2_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k2_8) - rMPC_U_k1_8 - rMPC_U_k3_8)) + ((0.000100 * rMPC_Lam_k3_1) + (0.012000 * rMPC_Lam_k3_2));
rMPC_U_k2_8 := LIMIT(cMPC_Umin8, rMPC_U_k2_8 - (rMPC_AlphaStep * rMPC_G_k2_8), cMPC_Umax8);
rMPC_U_k2_8 := LIMIT(rMPC_U_k1_8 - cMPC_DUmax8, rMPC_U_k2_8, rMPC_U_k1_8 + cMPC_DUmax8);
rMPC_G_k3_1 := (cMPC_R1 * (rMPC_U_k3_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k3_1) - rMPC_U_k2_1 - rMPC_U_k4_1)) + ((0.000300 * rMPC_Lam_k4_1) + (0.240000 * rMPC_Lam_k4_2) + (0.088000 * rMPC_Lam_k4_3) + (0.000200 * rMPC_Lam_k4_6) + (0.000100 * rMPC_Lam_k4_7) + (0.000200 * rMPC_Lam_k4_8));
rMPC_U_k3_1 := LIMIT(cMPC_Umin1, rMPC_U_k3_1 - (rMPC_AlphaStep * rMPC_G_k3_1), cMPC_Umax1);
rMPC_U_k3_1 := LIMIT(rMPC_U_k2_1 - cMPC_DUmax1, rMPC_U_k3_1, rMPC_U_k2_1 + cMPC_DUmax1);
rMPC_G_k3_2 := (cMPC_R2 * (rMPC_U_k3_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k3_2) - rMPC_U_k2_2 - rMPC_U_k4_2)) + ((-0.000100 * rMPC_Lam_k4_1) + (-0.015000 * rMPC_Lam_k4_2) + (0.001000 * rMPC_Lam_k4_3) + (0.014000 * rMPC_Lam_k4_4) + (0.420000 * rMPC_Lam_k4_5) + (0.000100 * rMPC_Lam_k4_8));
rMPC_U_k3_2 := LIMIT(cMPC_Umin2, rMPC_U_k3_2 - (rMPC_AlphaStep * rMPC_G_k3_2), cMPC_Umax2);
rMPC_U_k3_2 := LIMIT(rMPC_U_k2_2 - cMPC_DUmax2, rMPC_U_k3_2, rMPC_U_k2_2 + cMPC_DUmax2);
rMPC_G_k3_3 := (cMPC_R3 * (rMPC_U_k3_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k3_3) - rMPC_U_k2_3 - rMPC_U_k4_3)) + ((0.065000 * rMPC_Lam_k4_6) + (0.000800 * rMPC_Lam_k4_7));
rMPC_U_k3_3 := LIMIT(cMPC_Umin3, rMPC_U_k3_3 - (rMPC_AlphaStep * rMPC_G_k3_3), cMPC_Umax3);
rMPC_U_k3_3 := LIMIT(rMPC_U_k2_3 - cMPC_DUmax3, rMPC_U_k3_3, rMPC_U_k2_3 + cMPC_DUmax3);
rMPC_G_k3_4 := (cMPC_R4 * (rMPC_U_k3_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k3_4) - rMPC_U_k2_4 - rMPC_U_k4_4)) + ((0.001200 * rMPC_Lam_k4_6) + (0.000500 * rMPC_Lam_k4_7));
rMPC_U_k3_4 := LIMIT(cMPC_Umin4, rMPC_U_k3_4 - (rMPC_AlphaStep * rMPC_G_k3_4), cMPC_Umax4);
rMPC_U_k3_4 := LIMIT(rMPC_U_k2_4 - cMPC_DUmax4, rMPC_U_k3_4, rMPC_U_k2_4 + cMPC_DUmax4);
rMPC_G_k3_5 := (cMPC_R5 * (rMPC_U_k3_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k3_5) - rMPC_U_k2_5 - rMPC_U_k4_5)) + ((0.072000 * rMPC_Lam_k4_7));
rMPC_U_k3_5 := LIMIT(cMPC_Umin5, rMPC_U_k3_5 - (rMPC_AlphaStep * rMPC_G_k3_5), cMPC_Umax5);
rMPC_U_k3_5 := LIMIT(rMPC_U_k2_5 - cMPC_DUmax5, rMPC_U_k3_5, rMPC_U_k2_5 + cMPC_DUmax5);
rMPC_G_k3_6 := (cMPC_R6 * (rMPC_U_k3_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k3_6) - rMPC_U_k2_6 - rMPC_U_k4_6)) + ((-0.002000 * rMPC_Lam_k4_2) + (-0.000500 * rMPC_Lam_k4_3) + (-0.000100 * rMPC_Lam_k4_8));
rMPC_U_k3_6 := LIMIT(cMPC_Umin6, rMPC_U_k3_6 - (rMPC_AlphaStep * rMPC_G_k3_6), cMPC_Umax6);
rMPC_U_k3_6 := LIMIT(rMPC_U_k2_6 - cMPC_DUmax6, rMPC_U_k3_6, rMPC_U_k2_6 + cMPC_DUmax6);
rMPC_G_k3_7 := (cMPC_R7 * (rMPC_U_k3_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k3_7) - rMPC_U_k2_7 - rMPC_U_k4_7)) + ((-0.000800 * rMPC_Lam_k4_8));
rMPC_U_k3_7 := LIMIT(cMPC_Umin7, rMPC_U_k3_7 - (rMPC_AlphaStep * rMPC_G_k3_7), cMPC_Umax7);
rMPC_U_k3_7 := LIMIT(rMPC_U_k2_7 - cMPC_DUmax7, rMPC_U_k3_7, rMPC_U_k2_7 + cMPC_DUmax7);
rMPC_G_k3_8 := (cMPC_R8 * (rMPC_U_k3_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k3_8) - rMPC_U_k2_8 - rMPC_U_k4_8)) + ((0.000100 * rMPC_Lam_k4_1) + (0.012000 * rMPC_Lam_k4_2));
rMPC_U_k3_8 := LIMIT(cMPC_Umin8, rMPC_U_k3_8 - (rMPC_AlphaStep * rMPC_G_k3_8), cMPC_Umax8);
rMPC_U_k3_8 := LIMIT(rMPC_U_k2_8 - cMPC_DUmax8, rMPC_U_k3_8, rMPC_U_k2_8 + cMPC_DUmax8);
rMPC_G_k4_1 := (cMPC_R1 * (rMPC_U_k4_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k4_1) - rMPC_U_k3_1 - rMPC_U_k5_1)) + ((0.000300 * rMPC_Lam_k5_1) + (0.240000 * rMPC_Lam_k5_2) + (0.088000 * rMPC_Lam_k5_3) + (0.000200 * rMPC_Lam_k5_6) + (0.000100 * rMPC_Lam_k5_7) + (0.000200 * rMPC_Lam_k5_8));
rMPC_U_k4_1 := LIMIT(cMPC_Umin1, rMPC_U_k4_1 - (rMPC_AlphaStep * rMPC_G_k4_1), cMPC_Umax1);
rMPC_U_k4_1 := LIMIT(rMPC_U_k3_1 - cMPC_DUmax1, rMPC_U_k4_1, rMPC_U_k3_1 + cMPC_DUmax1);
rMPC_G_k4_2 := (cMPC_R2 * (rMPC_U_k4_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k4_2) - rMPC_U_k3_2 - rMPC_U_k5_2)) + ((-0.000100 * rMPC_Lam_k5_1) + (-0.015000 * rMPC_Lam_k5_2) + (0.001000 * rMPC_Lam_k5_3) + (0.014000 * rMPC_Lam_k5_4) + (0.420000 * rMPC_Lam_k5_5) + (0.000100 * rMPC_Lam_k5_8));
rMPC_U_k4_2 := LIMIT(cMPC_Umin2, rMPC_U_k4_2 - (rMPC_AlphaStep * rMPC_G_k4_2), cMPC_Umax2);
rMPC_U_k4_2 := LIMIT(rMPC_U_k3_2 - cMPC_DUmax2, rMPC_U_k4_2, rMPC_U_k3_2 + cMPC_DUmax2);
rMPC_G_k4_3 := (cMPC_R3 * (rMPC_U_k4_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k4_3) - rMPC_U_k3_3 - rMPC_U_k5_3)) + ((0.065000 * rMPC_Lam_k5_6) + (0.000800 * rMPC_Lam_k5_7));
rMPC_U_k4_3 := LIMIT(cMPC_Umin3, rMPC_U_k4_3 - (rMPC_AlphaStep * rMPC_G_k4_3), cMPC_Umax3);
rMPC_U_k4_3 := LIMIT(rMPC_U_k3_3 - cMPC_DUmax3, rMPC_U_k4_3, rMPC_U_k3_3 + cMPC_DUmax3);
rMPC_G_k4_4 := (cMPC_R4 * (rMPC_U_k4_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k4_4) - rMPC_U_k3_4 - rMPC_U_k5_4)) + ((0.001200 * rMPC_Lam_k5_6) + (0.000500 * rMPC_Lam_k5_7));
rMPC_U_k4_4 := LIMIT(cMPC_Umin4, rMPC_U_k4_4 - (rMPC_AlphaStep * rMPC_G_k4_4), cMPC_Umax4);
rMPC_U_k4_4 := LIMIT(rMPC_U_k3_4 - cMPC_DUmax4, rMPC_U_k4_4, rMPC_U_k3_4 + cMPC_DUmax4);
rMPC_G_k4_5 := (cMPC_R5 * (rMPC_U_k4_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k4_5) - rMPC_U_k3_5 - rMPC_U_k5_5)) + ((0.072000 * rMPC_Lam_k5_7));
rMPC_U_k4_5 := LIMIT(cMPC_Umin5, rMPC_U_k4_5 - (rMPC_AlphaStep * rMPC_G_k4_5), cMPC_Umax5);
rMPC_U_k4_5 := LIMIT(rMPC_U_k3_5 - cMPC_DUmax5, rMPC_U_k4_5, rMPC_U_k3_5 + cMPC_DUmax5);
rMPC_G_k4_6 := (cMPC_R6 * (rMPC_U_k4_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k4_6) - rMPC_U_k3_6 - rMPC_U_k5_6)) + ((-0.002000 * rMPC_Lam_k5_2) + (-0.000500 * rMPC_Lam_k5_3) + (-0.000100 * rMPC_Lam_k5_8));
rMPC_U_k4_6 := LIMIT(cMPC_Umin6, rMPC_U_k4_6 - (rMPC_AlphaStep * rMPC_G_k4_6), cMPC_Umax6);
rMPC_U_k4_6 := LIMIT(rMPC_U_k3_6 - cMPC_DUmax6, rMPC_U_k4_6, rMPC_U_k3_6 + cMPC_DUmax6);
rMPC_G_k4_7 := (cMPC_R7 * (rMPC_U_k4_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k4_7) - rMPC_U_k3_7 - rMPC_U_k5_7)) + ((-0.000800 * rMPC_Lam_k5_8));
rMPC_U_k4_7 := LIMIT(cMPC_Umin7, rMPC_U_k4_7 - (rMPC_AlphaStep * rMPC_G_k4_7), cMPC_Umax7);
rMPC_U_k4_7 := LIMIT(rMPC_U_k3_7 - cMPC_DUmax7, rMPC_U_k4_7, rMPC_U_k3_7 + cMPC_DUmax7);
rMPC_G_k4_8 := (cMPC_R8 * (rMPC_U_k4_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k4_8) - rMPC_U_k3_8 - rMPC_U_k5_8)) + ((0.000100 * rMPC_Lam_k5_1) + (0.012000 * rMPC_Lam_k5_2));
rMPC_U_k4_8 := LIMIT(cMPC_Umin8, rMPC_U_k4_8 - (rMPC_AlphaStep * rMPC_G_k4_8), cMPC_Umax8);
rMPC_U_k4_8 := LIMIT(rMPC_U_k3_8 - cMPC_DUmax8, rMPC_U_k4_8, rMPC_U_k3_8 + cMPC_DUmax8);
rMPC_G_k5_1 := (cMPC_R1 * (rMPC_U_k5_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k5_1) - rMPC_U_k4_1 - rMPC_U_k6_1)) + ((0.000300 * rMPC_Lam_k6_1) + (0.240000 * rMPC_Lam_k6_2) + (0.088000 * rMPC_Lam_k6_3) + (0.000200 * rMPC_Lam_k6_6) + (0.000100 * rMPC_Lam_k6_7) + (0.000200 * rMPC_Lam_k6_8));
rMPC_U_k5_1 := LIMIT(cMPC_Umin1, rMPC_U_k5_1 - (rMPC_AlphaStep * rMPC_G_k5_1), cMPC_Umax1);
rMPC_U_k5_1 := LIMIT(rMPC_U_k4_1 - cMPC_DUmax1, rMPC_U_k5_1, rMPC_U_k4_1 + cMPC_DUmax1);
rMPC_G_k5_2 := (cMPC_R2 * (rMPC_U_k5_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k5_2) - rMPC_U_k4_2 - rMPC_U_k6_2)) + ((-0.000100 * rMPC_Lam_k6_1) + (-0.015000 * rMPC_Lam_k6_2) + (0.001000 * rMPC_Lam_k6_3) + (0.014000 * rMPC_Lam_k6_4) + (0.420000 * rMPC_Lam_k6_5) + (0.000100 * rMPC_Lam_k6_8));
rMPC_U_k5_2 := LIMIT(cMPC_Umin2, rMPC_U_k5_2 - (rMPC_AlphaStep * rMPC_G_k5_2), cMPC_Umax2);
rMPC_U_k5_2 := LIMIT(rMPC_U_k4_2 - cMPC_DUmax2, rMPC_U_k5_2, rMPC_U_k4_2 + cMPC_DUmax2);
rMPC_G_k5_3 := (cMPC_R3 * (rMPC_U_k5_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k5_3) - rMPC_U_k4_3 - rMPC_U_k6_3)) + ((0.065000 * rMPC_Lam_k6_6) + (0.000800 * rMPC_Lam_k6_7));
rMPC_U_k5_3 := LIMIT(cMPC_Umin3, rMPC_U_k5_3 - (rMPC_AlphaStep * rMPC_G_k5_3), cMPC_Umax3);
rMPC_U_k5_3 := LIMIT(rMPC_U_k4_3 - cMPC_DUmax3, rMPC_U_k5_3, rMPC_U_k4_3 + cMPC_DUmax3);
rMPC_G_k5_4 := (cMPC_R4 * (rMPC_U_k5_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k5_4) - rMPC_U_k4_4 - rMPC_U_k6_4)) + ((0.001200 * rMPC_Lam_k6_6) + (0.000500 * rMPC_Lam_k6_7));
rMPC_U_k5_4 := LIMIT(cMPC_Umin4, rMPC_U_k5_4 - (rMPC_AlphaStep * rMPC_G_k5_4), cMPC_Umax4);
rMPC_U_k5_4 := LIMIT(rMPC_U_k4_4 - cMPC_DUmax4, rMPC_U_k5_4, rMPC_U_k4_4 + cMPC_DUmax4);
rMPC_G_k5_5 := (cMPC_R5 * (rMPC_U_k5_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k5_5) - rMPC_U_k4_5 - rMPC_U_k6_5)) + ((0.072000 * rMPC_Lam_k6_7));
rMPC_U_k5_5 := LIMIT(cMPC_Umin5, rMPC_U_k5_5 - (rMPC_AlphaStep * rMPC_G_k5_5), cMPC_Umax5);
rMPC_U_k5_5 := LIMIT(rMPC_U_k4_5 - cMPC_DUmax5, rMPC_U_k5_5, rMPC_U_k4_5 + cMPC_DUmax5);
rMPC_G_k5_6 := (cMPC_R6 * (rMPC_U_k5_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k5_6) - rMPC_U_k4_6 - rMPC_U_k6_6)) + ((-0.002000 * rMPC_Lam_k6_2) + (-0.000500 * rMPC_Lam_k6_3) + (-0.000100 * rMPC_Lam_k6_8));
rMPC_U_k5_6 := LIMIT(cMPC_Umin6, rMPC_U_k5_6 - (rMPC_AlphaStep * rMPC_G_k5_6), cMPC_Umax6);
rMPC_U_k5_6 := LIMIT(rMPC_U_k4_6 - cMPC_DUmax6, rMPC_U_k5_6, rMPC_U_k4_6 + cMPC_DUmax6);
rMPC_G_k5_7 := (cMPC_R7 * (rMPC_U_k5_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k5_7) - rMPC_U_k4_7 - rMPC_U_k6_7)) + ((-0.000800 * rMPC_Lam_k6_8));
rMPC_U_k5_7 := LIMIT(cMPC_Umin7, rMPC_U_k5_7 - (rMPC_AlphaStep * rMPC_G_k5_7), cMPC_Umax7);
rMPC_U_k5_7 := LIMIT(rMPC_U_k4_7 - cMPC_DUmax7, rMPC_U_k5_7, rMPC_U_k4_7 + cMPC_DUmax7);
rMPC_G_k5_8 := (cMPC_R8 * (rMPC_U_k5_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k5_8) - rMPC_U_k4_8 - rMPC_U_k6_8)) + ((0.000100 * rMPC_Lam_k6_1) + (0.012000 * rMPC_Lam_k6_2));
rMPC_U_k5_8 := LIMIT(cMPC_Umin8, rMPC_U_k5_8 - (rMPC_AlphaStep * rMPC_G_k5_8), cMPC_Umax8);
rMPC_U_k5_8 := LIMIT(rMPC_U_k4_8 - cMPC_DUmax8, rMPC_U_k5_8, rMPC_U_k4_8 + cMPC_DUmax8);
rMPC_G_k6_1 := (cMPC_R1 * (rMPC_U_k6_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k6_1) - rMPC_U_k5_1 - rMPC_U_k7_1)) + ((0.000300 * rMPC_Lam_k7_1) + (0.240000 * rMPC_Lam_k7_2) + (0.088000 * rMPC_Lam_k7_3) + (0.000200 * rMPC_Lam_k7_6) + (0.000100 * rMPC_Lam_k7_7) + (0.000200 * rMPC_Lam_k7_8));
rMPC_U_k6_1 := LIMIT(cMPC_Umin1, rMPC_U_k6_1 - (rMPC_AlphaStep * rMPC_G_k6_1), cMPC_Umax1);
rMPC_U_k6_1 := LIMIT(rMPC_U_k5_1 - cMPC_DUmax1, rMPC_U_k6_1, rMPC_U_k5_1 + cMPC_DUmax1);
rMPC_G_k6_2 := (cMPC_R2 * (rMPC_U_k6_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k6_2) - rMPC_U_k5_2 - rMPC_U_k7_2)) + ((-0.000100 * rMPC_Lam_k7_1) + (-0.015000 * rMPC_Lam_k7_2) + (0.001000 * rMPC_Lam_k7_3) + (0.014000 * rMPC_Lam_k7_4) + (0.420000 * rMPC_Lam_k7_5) + (0.000100 * rMPC_Lam_k7_8));
rMPC_U_k6_2 := LIMIT(cMPC_Umin2, rMPC_U_k6_2 - (rMPC_AlphaStep * rMPC_G_k6_2), cMPC_Umax2);
rMPC_U_k6_2 := LIMIT(rMPC_U_k5_2 - cMPC_DUmax2, rMPC_U_k6_2, rMPC_U_k5_2 + cMPC_DUmax2);
rMPC_G_k6_3 := (cMPC_R3 * (rMPC_U_k6_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k6_3) - rMPC_U_k5_3 - rMPC_U_k7_3)) + ((0.065000 * rMPC_Lam_k7_6) + (0.000800 * rMPC_Lam_k7_7));
rMPC_U_k6_3 := LIMIT(cMPC_Umin3, rMPC_U_k6_3 - (rMPC_AlphaStep * rMPC_G_k6_3), cMPC_Umax3);
rMPC_U_k6_3 := LIMIT(rMPC_U_k5_3 - cMPC_DUmax3, rMPC_U_k6_3, rMPC_U_k5_3 + cMPC_DUmax3);
rMPC_G_k6_4 := (cMPC_R4 * (rMPC_U_k6_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k6_4) - rMPC_U_k5_4 - rMPC_U_k7_4)) + ((0.001200 * rMPC_Lam_k7_6) + (0.000500 * rMPC_Lam_k7_7));
rMPC_U_k6_4 := LIMIT(cMPC_Umin4, rMPC_U_k6_4 - (rMPC_AlphaStep * rMPC_G_k6_4), cMPC_Umax4);
rMPC_U_k6_4 := LIMIT(rMPC_U_k5_4 - cMPC_DUmax4, rMPC_U_k6_4, rMPC_U_k5_4 + cMPC_DUmax4);
rMPC_G_k6_5 := (cMPC_R5 * (rMPC_U_k6_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k6_5) - rMPC_U_k5_5 - rMPC_U_k7_5)) + ((0.072000 * rMPC_Lam_k7_7));
rMPC_U_k6_5 := LIMIT(cMPC_Umin5, rMPC_U_k6_5 - (rMPC_AlphaStep * rMPC_G_k6_5), cMPC_Umax5);
rMPC_U_k6_5 := LIMIT(rMPC_U_k5_5 - cMPC_DUmax5, rMPC_U_k6_5, rMPC_U_k5_5 + cMPC_DUmax5);
rMPC_G_k6_6 := (cMPC_R6 * (rMPC_U_k6_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k6_6) - rMPC_U_k5_6 - rMPC_U_k7_6)) + ((-0.002000 * rMPC_Lam_k7_2) + (-0.000500 * rMPC_Lam_k7_3) + (-0.000100 * rMPC_Lam_k7_8));
rMPC_U_k6_6 := LIMIT(cMPC_Umin6, rMPC_U_k6_6 - (rMPC_AlphaStep * rMPC_G_k6_6), cMPC_Umax6);
rMPC_U_k6_6 := LIMIT(rMPC_U_k5_6 - cMPC_DUmax6, rMPC_U_k6_6, rMPC_U_k5_6 + cMPC_DUmax6);
rMPC_G_k6_7 := (cMPC_R7 * (rMPC_U_k6_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k6_7) - rMPC_U_k5_7 - rMPC_U_k7_7)) + ((-0.000800 * rMPC_Lam_k7_8));
rMPC_U_k6_7 := LIMIT(cMPC_Umin7, rMPC_U_k6_7 - (rMPC_AlphaStep * rMPC_G_k6_7), cMPC_Umax7);
rMPC_U_k6_7 := LIMIT(rMPC_U_k5_7 - cMPC_DUmax7, rMPC_U_k6_7, rMPC_U_k5_7 + cMPC_DUmax7);
rMPC_G_k6_8 := (cMPC_R8 * (rMPC_U_k6_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k6_8) - rMPC_U_k5_8 - rMPC_U_k7_8)) + ((0.000100 * rMPC_Lam_k7_1) + (0.012000 * rMPC_Lam_k7_2));
rMPC_U_k6_8 := LIMIT(cMPC_Umin8, rMPC_U_k6_8 - (rMPC_AlphaStep * rMPC_G_k6_8), cMPC_Umax8);
rMPC_U_k6_8 := LIMIT(rMPC_U_k5_8 - cMPC_DUmax8, rMPC_U_k6_8, rMPC_U_k5_8 + cMPC_DUmax8);
rMPC_G_k7_1 := (cMPC_R1 * (rMPC_U_k7_1 - rMPC_URef1)) + (cMPC_S1 * (rMPC_U_k7_1 - rMPC_U_k6_1)) + ((0.000300 * rMPC_Lam_k8_1) + (0.240000 * rMPC_Lam_k8_2) + (0.088000 * rMPC_Lam_k8_3) + (0.000200 * rMPC_Lam_k8_6) + (0.000100 * rMPC_Lam_k8_7) + (0.000200 * rMPC_Lam_k8_8));
rMPC_U_k7_1 := LIMIT(cMPC_Umin1, rMPC_U_k7_1 - (rMPC_AlphaStep * rMPC_G_k7_1), cMPC_Umax1);
rMPC_U_k7_1 := LIMIT(rMPC_U_k6_1 - cMPC_DUmax1, rMPC_U_k7_1, rMPC_U_k6_1 + cMPC_DUmax1);
rMPC_G_k7_2 := (cMPC_R2 * (rMPC_U_k7_2 - rMPC_URef2)) + (cMPC_S2 * (rMPC_U_k7_2 - rMPC_U_k6_2)) + ((-0.000100 * rMPC_Lam_k8_1) + (-0.015000 * rMPC_Lam_k8_2) + (0.001000 * rMPC_Lam_k8_3) + (0.014000 * rMPC_Lam_k8_4) + (0.420000 * rMPC_Lam_k8_5) + (0.000100 * rMPC_Lam_k8_8));
rMPC_U_k7_2 := LIMIT(cMPC_Umin2, rMPC_U_k7_2 - (rMPC_AlphaStep * rMPC_G_k7_2), cMPC_Umax2);
rMPC_U_k7_2 := LIMIT(rMPC_U_k6_2 - cMPC_DUmax2, rMPC_U_k7_2, rMPC_U_k6_2 + cMPC_DUmax2);
rMPC_G_k7_3 := (cMPC_R3 * (rMPC_U_k7_3 - rMPC_URef3)) + (cMPC_S3 * (rMPC_U_k7_3 - rMPC_U_k6_3)) + ((0.065000 * rMPC_Lam_k8_6) + (0.000800 * rMPC_Lam_k8_7));
rMPC_U_k7_3 := LIMIT(cMPC_Umin3, rMPC_U_k7_3 - (rMPC_AlphaStep * rMPC_G_k7_3), cMPC_Umax3);
rMPC_U_k7_3 := LIMIT(rMPC_U_k6_3 - cMPC_DUmax3, rMPC_U_k7_3, rMPC_U_k6_3 + cMPC_DUmax3);
rMPC_G_k7_4 := (cMPC_R4 * (rMPC_U_k7_4 - rMPC_URef4)) + (cMPC_S4 * (rMPC_U_k7_4 - rMPC_U_k6_4)) + ((0.001200 * rMPC_Lam_k8_6) + (0.000500 * rMPC_Lam_k8_7));
rMPC_U_k7_4 := LIMIT(cMPC_Umin4, rMPC_U_k7_4 - (rMPC_AlphaStep * rMPC_G_k7_4), cMPC_Umax4);
rMPC_U_k7_4 := LIMIT(rMPC_U_k6_4 - cMPC_DUmax4, rMPC_U_k7_4, rMPC_U_k6_4 + cMPC_DUmax4);
rMPC_G_k7_5 := (cMPC_R5 * (rMPC_U_k7_5 - rMPC_URef5)) + (cMPC_S5 * (rMPC_U_k7_5 - rMPC_U_k6_5)) + ((0.072000 * rMPC_Lam_k8_7));
rMPC_U_k7_5 := LIMIT(cMPC_Umin5, rMPC_U_k7_5 - (rMPC_AlphaStep * rMPC_G_k7_5), cMPC_Umax5);
rMPC_U_k7_5 := LIMIT(rMPC_U_k6_5 - cMPC_DUmax5, rMPC_U_k7_5, rMPC_U_k6_5 + cMPC_DUmax5);
rMPC_G_k7_6 := (cMPC_R6 * (rMPC_U_k7_6 - rMPC_URef6)) + (cMPC_S6 * (rMPC_U_k7_6 - rMPC_U_k6_6)) + ((-0.002000 * rMPC_Lam_k8_2) + (-0.000500 * rMPC_Lam_k8_3) + (-0.000100 * rMPC_Lam_k8_8));
rMPC_U_k7_6 := LIMIT(cMPC_Umin6, rMPC_U_k7_6 - (rMPC_AlphaStep * rMPC_G_k7_6), cMPC_Umax6);
rMPC_U_k7_6 := LIMIT(rMPC_U_k6_6 - cMPC_DUmax6, rMPC_U_k7_6, rMPC_U_k6_6 + cMPC_DUmax6);
rMPC_G_k7_7 := (cMPC_R7 * (rMPC_U_k7_7 - rMPC_URef7)) + (cMPC_S7 * (rMPC_U_k7_7 - rMPC_U_k6_7)) + ((-0.000800 * rMPC_Lam_k8_8));
rMPC_U_k7_7 := LIMIT(cMPC_Umin7, rMPC_U_k7_7 - (rMPC_AlphaStep * rMPC_G_k7_7), cMPC_Umax7);
rMPC_U_k7_7 := LIMIT(rMPC_U_k6_7 - cMPC_DUmax7, rMPC_U_k7_7, rMPC_U_k6_7 + cMPC_DUmax7);
rMPC_G_k7_8 := (cMPC_R8 * (rMPC_U_k7_8 - rMPC_URef8)) + (cMPC_S8 * (rMPC_U_k7_8 - rMPC_U_k6_8)) + ((0.000100 * rMPC_Lam_k8_1) + (0.012000 * rMPC_Lam_k8_2));
rMPC_U_k7_8 := LIMIT(cMPC_Umin8, rMPC_U_k7_8 - (rMPC_AlphaStep * rMPC_G_k7_8), cMPC_Umax8);
rMPC_U_k7_8 := LIMIT(rMPC_U_k6_8 - cMPC_DUmax8, rMPC_U_k7_8, rMPC_U_k6_8 + cMPC_DUmax8);

(* --- 3.3 UNROLLED PGD ITERATION 2 OF 2: FORWARD ROLLOUT -> ADJOINT -> GRADIENT -> PROJECTION --- *)
(* Forward Rollout Step k=0 -> k=1 *)
rMPC_X_k1_1 := ((0.998500 * rMPC_X_k0_1) + (0.002000 * rMPC_X_k0_2) + (0.000400 * rMPC_X_k0_3) + (-0.000100 * rMPC_X_k0_5) + (0.000200 * rMPC_X_k0_8)) + ((0.000300 * rMPC_U_k0_1) + (-0.000100 * rMPC_U_k0_2) + (0.000100 * rMPC_U_k0_8)) + rMPC_Disturb1;
rMPC_X_k1_2 := ((-0.042000 * rMPC_X_k0_1) + (0.965000 * rMPC_X_k0_2) + (0.185000 * rMPC_X_k0_3) + (0.001200 * rMPC_X_k0_4) + (-0.018000 * rMPC_X_k0_5) + (-0.000500 * rMPC_X_k0_8)) + ((0.240000 * rMPC_U_k0_1) + (-0.015000 * rMPC_U_k0_2) + (-0.002000 * rMPC_U_k0_6) + (0.012000 * rMPC_U_k0_8)) + rMPC_Disturb2;
rMPC_X_k1_3 := ((-0.001500 * rMPC_X_k0_1) + (-0.012000 * rMPC_X_k0_2) + (0.912000 * rMPC_X_k0_3) + (0.004500 * rMPC_X_k0_5)) + ((0.088000 * rMPC_U_k0_1) + (0.001000 * rMPC_U_k0_2) + (-0.000500 * rMPC_U_k0_6));
rMPC_X_k1_4 := ((0.001800 * rMPC_X_k0_1) + (0.001500 * rMPC_X_k0_2) + (0.996000 * rMPC_X_k0_4) + (0.003200 * rMPC_X_k0_5)) + ((0.014000 * rMPC_U_k0_2));
rMPC_X_k1_5 := ((-0.025000 * rMPC_X_k0_1) + (-0.085000 * rMPC_X_k0_2) + (-0.045000 * rMPC_X_k0_4) + (0.942000 * rMPC_X_k0_5) + (0.000100 * rMPC_X_k0_8)) + ((0.420000 * rMPC_U_k0_2)) + rMPC_Disturb5;
rMPC_X_k1_6 := ((0.000300 * rMPC_X_k0_2) + (0.000100 * rMPC_X_k0_3) + (0.885000 * rMPC_X_k0_6) + (0.001500 * rMPC_X_k0_7)) + ((0.000200 * rMPC_U_k0_1) + (0.065000 * rMPC_U_k0_3) + (0.001200 * rMPC_U_k0_4));
rMPC_X_k1_7 := ((0.000200 * rMPC_X_k0_1) + (0.000400 * rMPC_X_k0_2) + (0.001200 * rMPC_X_k0_6) + (0.892000 * rMPC_X_k0_7)) + ((0.000100 * rMPC_U_k0_1) + (0.000800 * rMPC_U_k0_3) + (0.000500 * rMPC_U_k0_4) + (0.072000 * rMPC_U_k0_5));
rMPC_X_k1_8 := ((0.000100 * rMPC_X_k0_1) + (0.000300 * rMPC_X_k0_3) + (0.999400 * rMPC_X_k0_8)) + ((0.000200 * rMPC_U_k0_1) + (0.000100 * rMPC_U_k0_2) + (-0.000100 * rMPC_U_k0_6) + (-0.000800 * rMPC_U_k0_7));
(* Forward Rollout Step k=1 -> k=2 *)
rMPC_X_k2_1 := ((0.998500 * rMPC_X_k1_1) + (0.002000 * rMPC_X_k1_2) + (0.000400 * rMPC_X_k1_3) + (-0.000100 * rMPC_X_k1_5) + (0.000200 * rMPC_X_k1_8)) + ((0.000300 * rMPC_U_k1_1) + (-0.000100 * rMPC_U_k1_2) + (0.000100 * rMPC_U_k1_8)) + rMPC_Disturb1;
rMPC_X_k2_2 := ((-0.042000 * rMPC_X_k1_1) + (0.965000 * rMPC_X_k1_2) + (0.185000 * rMPC_X_k1_3) + (0.001200 * rMPC_X_k1_4) + (-0.018000 * rMPC_X_k1_5) + (-0.000500 * rMPC_X_k1_8)) + ((0.240000 * rMPC_U_k1_1) + (-0.015000 * rMPC_U_k1_2) + (-0.002000 * rMPC_U_k1_6) + (0.012000 * rMPC_U_k1_8)) + rMPC_Disturb2;
rMPC_X_k2_3 := ((-0.001500 * rMPC_X_k1_1) + (-0.012000 * rMPC_X_k1_2) + (0.912000 * rMPC_X_k1_3) + (0.004500 * rMPC_X_k1_5)) + ((0.088000 * rMPC_U_k1_1) + (0.001000 * rMPC_U_k1_2) + (-0.000500 * rMPC_U_k1_6));
rMPC_X_k2_4 := ((0.001800 * rMPC_X_k1_1) + (0.001500 * rMPC_X_k1_2) + (0.996000 * rMPC_X_k1_4) + (0.003200 * rMPC_X_k1_5)) + ((0.014000 * rMPC_U_k1_2));
rMPC_X_k2_5 := ((-0.025000 * rMPC_X_k1_1) + (-0.085000 * rMPC_X_k1_2) + (-0.045000 * rMPC_X_k1_4) + (0.942000 * rMPC_X_k1_5) + (0.000100 * rMPC_X_k1_8)) + ((0.420000 * rMPC_U_k1_2)) + rMPC_Disturb5;
rMPC_X_k2_6 := ((0.000300 * rMPC_X_k1_2) + (0.000100 * rMPC_X_k1_3) + (0.885000 * rMPC_X_k1_6) + (0.001500 * rMPC_X_k1_7)) + ((0.000200 * rMPC_U_k1_1) + (0.065000 * rMPC_U_k1_3) + (0.001200 * rMPC_U_k1_4));
rMPC_X_k2_7 := ((0.000200 * rMPC_X_k1_1) + (0.000400 * rMPC_X_k1_2) + (0.001200 * rMPC_X_k1_6) + (0.892000 * rMPC_X_k1_7)) + ((0.000100 * rMPC_U_k1_1) + (0.000800 * rMPC_U_k1_3) + (0.000500 * rMPC_U_k1_4) + (0.072000 * rMPC_U_k1_5));
rMPC_X_k2_8 := ((0.000100 * rMPC_X_k1_1) + (0.000300 * rMPC_X_k1_3) + (0.999400 * rMPC_X_k1_8)) + ((0.000200 * rMPC_U_k1_1) + (0.000100 * rMPC_U_k1_2) + (-0.000100 * rMPC_U_k1_6) + (-0.000800 * rMPC_U_k1_7));
(* Forward Rollout Step k=2 -> k=3 *)
rMPC_X_k3_1 := ((0.998500 * rMPC_X_k2_1) + (0.002000 * rMPC_X_k2_2) + (0.000400 * rMPC_X_k2_3) + (-0.000100 * rMPC_X_k2_5) + (0.000200 * rMPC_X_k2_8)) + ((0.000300 * rMPC_U_k2_1) + (-0.000100 * rMPC_U_k2_2) + (0.000100 * rMPC_U_k2_8)) + rMPC_Disturb1;
rMPC_X_k3_2 := ((-0.042000 * rMPC_X_k2_1) + (0.965000 * rMPC_X_k2_2) + (0.185000 * rMPC_X_k2_3) + (0.001200 * rMPC_X_k2_4) + (-0.018000 * rMPC_X_k2_5) + (-0.000500 * rMPC_X_k2_8)) + ((0.240000 * rMPC_U_k2_1) + (-0.015000 * rMPC_U_k2_2) + (-0.002000 * rMPC_U_k2_6) + (0.012000 * rMPC_U_k2_8)) + rMPC_Disturb2;
rMPC_X_k3_3 := ((-0.001500 * rMPC_X_k2_1) + (-0.012000 * rMPC_X_k2_2) + (0.912000 * rMPC_X_k2_3) + (0.004500 * rMPC_X_k2_5)) + ((0.088000 * rMPC_U_k2_1) + (0.001000 * rMPC_U_k2_2) + (-0.000500 * rMPC_U_k2_6));
rMPC_X_k3_4 := ((0.001800 * rMPC_X_k2_1) + (0.001500 * rMPC_X_k2_2) + (0.996000 * rMPC_X_k2_4) + (0.003200 * rMPC_X_k2_5)) + ((0.014000 * rMPC_U_k2_2));
rMPC_X_k3_5 := ((-0.025000 * rMPC_X_k2_1) + (-0.085000 * rMPC_X_k2_2) + (-0.045000 * rMPC_X_k2_4) + (0.942000 * rMPC_X_k2_5) + (0.000100 * rMPC_X_k2_8)) + ((0.420000 * rMPC_U_k2_2)) + rMPC_Disturb5;
rMPC_X_k3_6 := ((0.000300 * rMPC_X_k2_2) + (0.000100 * rMPC_X_k2_3) + (0.885000 * rMPC_X_k2_6) + (0.001500 * rMPC_X_k2_7)) + ((0.000200 * rMPC_U_k2_1) + (0.065000 * rMPC_U_k2_3) + (0.001200 * rMPC_U_k2_4));
rMPC_X_k3_7 := ((0.000200 * rMPC_X_k2_1) + (0.000400 * rMPC_X_k2_2) + (0.001200 * rMPC_X_k2_6) + (0.892000 * rMPC_X_k2_7)) + ((0.000100 * rMPC_U_k2_1) + (0.000800 * rMPC_U_k2_3) + (0.000500 * rMPC_U_k2_4) + (0.072000 * rMPC_U_k2_5));
rMPC_X_k3_8 := ((0.000100 * rMPC_X_k2_1) + (0.000300 * rMPC_X_k2_3) + (0.999400 * rMPC_X_k2_8)) + ((0.000200 * rMPC_U_k2_1) + (0.000100 * rMPC_U_k2_2) + (-0.000100 * rMPC_U_k2_6) + (-0.000800 * rMPC_U_k2_7));
(* Forward Rollout Step k=3 -> k=4 *)
rMPC_X_k4_1 := ((0.998500 * rMPC_X_k3_1) + (0.002000 * rMPC_X_k3_2) + (0.000400 * rMPC_X_k3_3) + (-0.000100 * rMPC_X_k3_5) + (0.000200 * rMPC_X_k3_8)) + ((0.000300 * rMPC_U_k3_1) + (-0.000100 * rMPC_U_k3_2) + (0.000100 * rMPC_U_k3_8)) + rMPC_Disturb1;
rMPC_X_k4_2 := ((-0.042000 * rMPC_X_k3_1) + (0.965000 * rMPC_X_k3_2) + (0.185000 * rMPC_X_k3_3) + (0.001200 * rMPC_X_k3_4) + (-0.018000 * rMPC_X_k3_5) + (-0.000500 * rMPC_X_k3_8)) + ((0.240000 * rMPC_U_k3_1) + (-0.015000 * rMPC_U_k3_2) + (-0.002000 * rMPC_U_k3_6) + (0.012000 * rMPC_U_k3_8)) + rMPC_Disturb2;
rMPC_X_k4_3 := ((-0.001500 * rMPC_X_k3_1) + (-0.012000 * rMPC_X_k3_2) + (0.912000 * rMPC_X_k3_3) + (0.004500 * rMPC_X_k3_5)) + ((0.088000 * rMPC_U_k3_1) + (0.001000 * rMPC_U_k3_2) + (-0.000500 * rMPC_U_k3_6));
rMPC_X_k4_4 := ((0.001800 * rMPC_X_k3_1) + (0.001500 * rMPC_X_k3_2) + (0.996000 * rMPC_X_k3_4) + (0.003200 * rMPC_X_k3_5)) + ((0.014000 * rMPC_U_k3_2));
rMPC_X_k4_5 := ((-0.025000 * rMPC_X_k3_1) + (-0.085000 * rMPC_X_k3_2) + (-0.045000 * rMPC_X_k3_4) + (0.942000 * rMPC_X_k3_5) + (0.000100 * rMPC_X_k3_8)) + ((0.420000 * rMPC_U_k3_2)) + rMPC_Disturb5;
rMPC_X_k4_6 := ((0.000300 * rMPC_X_k3_2) + (0.000100 * rMPC_X_k3_3) + (0.885000 * rMPC_X_k3_6) + (0.001500 * rMPC_X_k3_7)) + ((0.000200 * rMPC_U_k3_1) + (0.065000 * rMPC_U_k3_3) + (0.001200 * rMPC_U_k3_4));
rMPC_X_k4_7 := ((0.000200 * rMPC_X_k3_1) + (0.000400 * rMPC_X_k3_2) + (0.001200 * rMPC_X_k3_6) + (0.892000 * rMPC_X_k3_7)) + ((0.000100 * rMPC_U_k3_1) + (0.000800 * rMPC_U_k3_3) + (0.000500 * rMPC_U_k3_4) + (0.072000 * rMPC_U_k3_5));
rMPC_X_k4_8 := ((0.000100 * rMPC_X_k3_1) + (0.000300 * rMPC_X_k3_3) + (0.999400 * rMPC_X_k3_8)) + ((0.000200 * rMPC_U_k3_1) + (0.000100 * rMPC_U_k3_2) + (-0.000100 * rMPC_U_k3_6) + (-0.000800 * rMPC_U_k3_7));
(* Forward Rollout Step k=4 -> k=5 *)
rMPC_X_k5_1 := ((0.998500 * rMPC_X_k4_1) + (0.002000 * rMPC_X_k4_2) + (0.000400 * rMPC_X_k4_3) + (-0.000100 * rMPC_X_k4_5) + (0.000200 * rMPC_X_k4_8)) + ((0.000300 * rMPC_U_k4_1) + (-0.000100 * rMPC_U_k4_2) + (0.000100 * rMPC_U_k4_8)) + rMPC_Disturb1;
rMPC_X_k5_2 := ((-0.042000 * rMPC_X_k4_1) + (0.965000 * rMPC_X_k4_2) + (0.185000 * rMPC_X_k4_3) + (0.001200 * rMPC_X_k4_4) + (-0.018000 * rMPC_X_k4_5) + (-0.000500 * rMPC_X_k4_8)) + ((0.240000 * rMPC_U_k4_1) + (-0.015000 * rMPC_U_k4_2) + (-0.002000 * rMPC_U_k4_6) + (0.012000 * rMPC_U_k4_8)) + rMPC_Disturb2;
rMPC_X_k5_3 := ((-0.001500 * rMPC_X_k4_1) + (-0.012000 * rMPC_X_k4_2) + (0.912000 * rMPC_X_k4_3) + (0.004500 * rMPC_X_k4_5)) + ((0.088000 * rMPC_U_k4_1) + (0.001000 * rMPC_U_k4_2) + (-0.000500 * rMPC_U_k4_6));
rMPC_X_k5_4 := ((0.001800 * rMPC_X_k4_1) + (0.001500 * rMPC_X_k4_2) + (0.996000 * rMPC_X_k4_4) + (0.003200 * rMPC_X_k4_5)) + ((0.014000 * rMPC_U_k4_2));
rMPC_X_k5_5 := ((-0.025000 * rMPC_X_k4_1) + (-0.085000 * rMPC_X_k4_2) + (-0.045000 * rMPC_X_k4_4) + (0.942000 * rMPC_X_k4_5) + (0.000100 * rMPC_X_k4_8)) + ((0.420000 * rMPC_U_k4_2)) + rMPC_Disturb5;
rMPC_X_k5_6 := ((0.000300 * rMPC_X_k4_2) + (0.000100 * rMPC_X_k4_3) + (0.885000 * rMPC_X_k4_6) + (0.001500 * rMPC_X_k4_7)) + ((0.000200 * rMPC_U_k4_1) + (0.065000 * rMPC_U_k4_3) + (0.001200 * rMPC_U_k4_4));
rMPC_X_k5_7 := ((0.000200 * rMPC_X_k4_1) + (0.000400 * rMPC_X_k4_2) + (0.001200 * rMPC_X_k4_6) + (0.892000 * rMPC_X_k4_7)) + ((0.000100 * rMPC_U_k4_1) + (0.000800 * rMPC_U_k4_3) + (0.000500 * rMPC_U_k4_4) + (0.072000 * rMPC_U_k4_5));
rMPC_X_k5_8 := ((0.000100 * rMPC_X_k4_1) + (0.000300 * rMPC_X_k4_3) + (0.999400 * rMPC_X_k4_8)) + ((0.000200 * rMPC_U_k4_1) + (0.000100 * rMPC_U_k4_2) + (-0.000100 * rMPC_U_k4_6) + (-0.000800 * rMPC_U_k4_7));
(* Forward Rollout Step k=5 -> k=6 *)
rMPC_X_k6_1 := ((0.998500 * rMPC_X_k5_1) + (0.002000 * rMPC_X_k5_2) + (0.000400 * rMPC_X_k5_3) + (-0.000100 * rMPC_X_k5_5) + (0.000200 * rMPC_X_k5_8)) + ((0.000300 * rMPC_U_k5_1) + (-0.000100 * rMPC_U_k5_2) + (0.000100 * rMPC_U_k5_8)) + rMPC_Disturb1;
rMPC_X_k6_2 := ((-0.042000 * rMPC_X_k5_1) + (0.965000 * rMPC_X_k5_2) + (0.185000 * rMPC_X_k5_3) + (0.001200 * rMPC_X_k5_4) + (-0.018000 * rMPC_X_k5_5) + (-0.000500 * rMPC_X_k5_8)) + ((0.240000 * rMPC_U_k5_1) + (-0.015000 * rMPC_U_k5_2) + (-0.002000 * rMPC_U_k5_6) + (0.012000 * rMPC_U_k5_8)) + rMPC_Disturb2;
rMPC_X_k6_3 := ((-0.001500 * rMPC_X_k5_1) + (-0.012000 * rMPC_X_k5_2) + (0.912000 * rMPC_X_k5_3) + (0.004500 * rMPC_X_k5_5)) + ((0.088000 * rMPC_U_k5_1) + (0.001000 * rMPC_U_k5_2) + (-0.000500 * rMPC_U_k5_6));
rMPC_X_k6_4 := ((0.001800 * rMPC_X_k5_1) + (0.001500 * rMPC_X_k5_2) + (0.996000 * rMPC_X_k5_4) + (0.003200 * rMPC_X_k5_5)) + ((0.014000 * rMPC_U_k5_2));
rMPC_X_k6_5 := ((-0.025000 * rMPC_X_k5_1) + (-0.085000 * rMPC_X_k5_2) + (-0.045000 * rMPC_X_k5_4) + (0.942000 * rMPC_X_k5_5) + (0.000100 * rMPC_X_k5_8)) + ((0.420000 * rMPC_U_k5_2)) + rMPC_Disturb5;
rMPC_X_k6_6 := ((0.000300 * rMPC_X_k5_2) + (0.000100 * rMPC_X_k5_3) + (0.885000 * rMPC_X_k5_6) + (0.001500 * rMPC_X_k5_7)) + ((0.000200 * rMPC_U_k5_1) + (0.065000 * rMPC_U_k5_3) + (0.001200 * rMPC_U_k5_4));
rMPC_X_k6_7 := ((0.000200 * rMPC_X_k5_1) + (0.000400 * rMPC_X_k5_2) + (0.001200 * rMPC_X_k5_6) + (0.892000 * rMPC_X_k5_7)) + ((0.000100 * rMPC_U_k5_1) + (0.000800 * rMPC_U_k5_3) + (0.000500 * rMPC_U_k5_4) + (0.072000 * rMPC_U_k5_5));
rMPC_X_k6_8 := ((0.000100 * rMPC_X_k5_1) + (0.000300 * rMPC_X_k5_3) + (0.999400 * rMPC_X_k5_8)) + ((0.000200 * rMPC_U_k5_1) + (0.000100 * rMPC_U_k5_2) + (-0.000100 * rMPC_U_k5_6) + (-0.000800 * rMPC_U_k5_7));
(* Forward Rollout Step k=6 -> k=7 *)
rMPC_X_k7_1 := ((0.998500 * rMPC_X_k6_1) + (0.002000 * rMPC_X_k6_2) + (0.000400 * rMPC_X_k6_3) + (-0.000100 * rMPC_X_k6_5) + (0.000200 * rMPC_X_k6_8)) + ((0.000300 * rMPC_U_k6_1) + (-0.000100 * rMPC_U_k6_2) + (0.000100 * rMPC_U_k6_8)) + rMPC_Disturb1;
rMPC_X_k7_2 := ((-0.042000 * rMPC_X_k6_1) + (0.965000 * rMPC_X_k6_2) + (0.185000 * rMPC_X_k6_3) + (0.001200 * rMPC_X_k6_4) + (-0.018000 * rMPC_X_k6_5) + (-0.000500 * rMPC_X_k6_8)) + ((0.240000 * rMPC_U_k6_1) + (-0.015000 * rMPC_U_k6_2) + (-0.002000 * rMPC_U_k6_6) + (0.012000 * rMPC_U_k6_8)) + rMPC_Disturb2;
rMPC_X_k7_3 := ((-0.001500 * rMPC_X_k6_1) + (-0.012000 * rMPC_X_k6_2) + (0.912000 * rMPC_X_k6_3) + (0.004500 * rMPC_X_k6_5)) + ((0.088000 * rMPC_U_k6_1) + (0.001000 * rMPC_U_k6_2) + (-0.000500 * rMPC_U_k6_6));
rMPC_X_k7_4 := ((0.001800 * rMPC_X_k6_1) + (0.001500 * rMPC_X_k6_2) + (0.996000 * rMPC_X_k6_4) + (0.003200 * rMPC_X_k6_5)) + ((0.014000 * rMPC_U_k6_2));
rMPC_X_k7_5 := ((-0.025000 * rMPC_X_k6_1) + (-0.085000 * rMPC_X_k6_2) + (-0.045000 * rMPC_X_k6_4) + (0.942000 * rMPC_X_k6_5) + (0.000100 * rMPC_X_k6_8)) + ((0.420000 * rMPC_U_k6_2)) + rMPC_Disturb5;
rMPC_X_k7_6 := ((0.000300 * rMPC_X_k6_2) + (0.000100 * rMPC_X_k6_3) + (0.885000 * rMPC_X_k6_6) + (0.001500 * rMPC_X_k6_7)) + ((0.000200 * rMPC_U_k6_1) + (0.065000 * rMPC_U_k6_3) + (0.001200 * rMPC_U_k6_4));
rMPC_X_k7_7 := ((0.000200 * rMPC_X_k6_1) + (0.000400 * rMPC_X_k6_2) + (0.001200 * rMPC_X_k6_6) + (0.892000 * rMPC_X_k6_7)) + ((0.000100 * rMPC_U_k6_1) + (0.000800 * rMPC_U_k6_3) + (0.000500 * rMPC_U_k6_4) + (0.072000 * rMPC_U_k6_5));
rMPC_X_k7_8 := ((0.000100 * rMPC_X_k6_1) + (0.000300 * rMPC_X_k6_3) + (0.999400 * rMPC_X_k6_8)) + ((0.000200 * rMPC_U_k6_1) + (0.000100 * rMPC_U_k6_2) + (-0.000100 * rMPC_U_k6_6) + (-0.000800 * rMPC_U_k6_7));
(* Forward Rollout Step k=7 -> k=8 *)
rMPC_X_k8_1 := ((0.998500 * rMPC_X_k7_1) + (0.002000 * rMPC_X_k7_2) + (0.000400 * rMPC_X_k7_3) + (-0.000100 * rMPC_X_k7_5) + (0.000200 * rMPC_X_k7_8)) + ((0.000300 * rMPC_U_k7_1) + (-0.000100 * rMPC_U_k7_2) + (0.000100 * rMPC_U_k7_8)) + rMPC_Disturb1;
rMPC_X_k8_2 := ((-0.042000 * rMPC_X_k7_1) + (0.965000 * rMPC_X_k7_2) + (0.185000 * rMPC_X_k7_3) + (0.001200 * rMPC_X_k7_4) + (-0.018000 * rMPC_X_k7_5) + (-0.000500 * rMPC_X_k7_8)) + ((0.240000 * rMPC_U_k7_1) + (-0.015000 * rMPC_U_k7_2) + (-0.002000 * rMPC_U_k7_6) + (0.012000 * rMPC_U_k7_8)) + rMPC_Disturb2;
rMPC_X_k8_3 := ((-0.001500 * rMPC_X_k7_1) + (-0.012000 * rMPC_X_k7_2) + (0.912000 * rMPC_X_k7_3) + (0.004500 * rMPC_X_k7_5)) + ((0.088000 * rMPC_U_k7_1) + (0.001000 * rMPC_U_k7_2) + (-0.000500 * rMPC_U_k7_6));
rMPC_X_k8_4 := ((0.001800 * rMPC_X_k7_1) + (0.001500 * rMPC_X_k7_2) + (0.996000 * rMPC_X_k7_4) + (0.003200 * rMPC_X_k7_5)) + ((0.014000 * rMPC_U_k7_2));
rMPC_X_k8_5 := ((-0.025000 * rMPC_X_k7_1) + (-0.085000 * rMPC_X_k7_2) + (-0.045000 * rMPC_X_k7_4) + (0.942000 * rMPC_X_k7_5) + (0.000100 * rMPC_X_k7_8)) + ((0.420000 * rMPC_U_k7_2)) + rMPC_Disturb5;
rMPC_X_k8_6 := ((0.000300 * rMPC_X_k7_2) + (0.000100 * rMPC_X_k7_3) + (0.885000 * rMPC_X_k7_6) + (0.001500 * rMPC_X_k7_7)) + ((0.000200 * rMPC_U_k7_1) + (0.065000 * rMPC_U_k7_3) + (0.001200 * rMPC_U_k7_4));
rMPC_X_k8_7 := ((0.000200 * rMPC_X_k7_1) + (0.000400 * rMPC_X_k7_2) + (0.001200 * rMPC_X_k7_6) + (0.892000 * rMPC_X_k7_7)) + ((0.000100 * rMPC_U_k7_1) + (0.000800 * rMPC_U_k7_3) + (0.000500 * rMPC_U_k7_4) + (0.072000 * rMPC_U_k7_5));
rMPC_X_k8_8 := ((0.000100 * rMPC_X_k7_1) + (0.000300 * rMPC_X_k7_3) + (0.999400 * rMPC_X_k7_8)) + ((0.000200 * rMPC_U_k7_1) + (0.000100 * rMPC_U_k7_2) + (-0.000100 * rMPC_U_k7_6) + (-0.000800 * rMPC_U_k7_7));
(* Terminal Adjoint Co-State Lambda_k8 = P * (X_k8 - Xref_k8) *)
rMPC_Lam_k8_1 := cMPC_P1 * (rMPC_X_k8_1 - rMPC_Xref_k8_1);
rMPC_Lam_k8_2 := cMPC_P2 * (rMPC_X_k8_2 - rMPC_Xref_k8_2);
rMPC_Lam_k8_3 := cMPC_P3 * (rMPC_X_k8_3 - rMPC_Xref_k8_3);
rMPC_Lam_k8_4 := cMPC_P4 * (rMPC_X_k8_4 - rMPC_Xref_k8_4);
rMPC_Lam_k8_5 := cMPC_P5 * (rMPC_X_k8_5 - rMPC_Xref_k8_5);
rMPC_Lam_k8_6 := cMPC_P6 * (rMPC_X_k8_6 - rMPC_Xref_k8_6);
rMPC_Lam_k8_7 := cMPC_P7 * (rMPC_X_k8_7 - rMPC_Xref_k8_7);
rMPC_Lam_k8_8 := cMPC_P8 * (rMPC_X_k8_8 - rMPC_Xref_k8_8);
(* Backward Adjoint Sweep Step k=7 *)
rMPC_Lam_k7_1 := (cMPC_Q1 * (rMPC_X_k7_1 - rMPC_Xref_k7_1)) + ((0.998500 * rMPC_Lam_k8_1) + (-0.042000 * rMPC_Lam_k8_2) + (-0.001500 * rMPC_Lam_k8_3) + (0.001800 * rMPC_Lam_k8_4) + (-0.025000 * rMPC_Lam_k8_5) + (0.000200 * rMPC_Lam_k8_7) + (0.000100 * rMPC_Lam_k8_8));
rMPC_Lam_k7_2 := (cMPC_Q2 * (rMPC_X_k7_2 - rMPC_Xref_k7_2)) + ((0.002000 * rMPC_Lam_k8_1) + (0.965000 * rMPC_Lam_k8_2) + (-0.012000 * rMPC_Lam_k8_3) + (0.001500 * rMPC_Lam_k8_4) + (-0.085000 * rMPC_Lam_k8_5) + (0.000300 * rMPC_Lam_k8_6) + (0.000400 * rMPC_Lam_k8_7));
rMPC_Lam_k7_3 := (cMPC_Q3 * (rMPC_X_k7_3 - rMPC_Xref_k7_3)) + ((0.000400 * rMPC_Lam_k8_1) + (0.185000 * rMPC_Lam_k8_2) + (0.912000 * rMPC_Lam_k8_3) + (0.000100 * rMPC_Lam_k8_6) + (0.000300 * rMPC_Lam_k8_8));
rMPC_Lam_k7_4 := (cMPC_Q4 * (rMPC_X_k7_4 - rMPC_Xref_k7_4)) + ((0.001200 * rMPC_Lam_k8_2) + (0.996000 * rMPC_Lam_k8_4) + (-0.045000 * rMPC_Lam_k8_5));
rMPC_Lam_k7_5 := (cMPC_Q5 * (rMPC_X_k7_5 - rMPC_Xref_k7_5)) + ((-0.000100 * rMPC_Lam_k8_1) + (-0.018000 * rMPC_Lam_k8_2) + (0.004500 * rMPC_Lam_k8_3) + (0.003200 * rMPC_Lam_k8_4) + (0.942000 * rMPC_Lam_k8_5));
rMPC_Lam_k7_6 := (cMPC_Q6 * (rMPC_X_k7_6 - rMPC_Xref_k7_6)) + ((0.885000 * rMPC_Lam_k8_6) + (0.001200 * rMPC_Lam_k8_7));
rMPC_Lam_k7_7 := (cMPC_Q7 * (rMPC_X_k7_7 - rMPC_Xref_k7_7)) + ((0.001500 * rMPC_Lam_k8_6) + (0.892000 * rMPC_Lam_k8_7));
rMPC_Lam_k7_8 := (cMPC_Q8 * (rMPC_X_k7_8 - rMPC_Xref_k7_8)) + ((0.000200 * rMPC_Lam_k8_1) + (-0.000500 * rMPC_Lam_k8_2) + (0.000100 * rMPC_Lam_k8_5) + (0.999400 * rMPC_Lam_k8_8));
(* Backward Adjoint Sweep Step k=6 *)
rMPC_Lam_k6_1 := (cMPC_Q1 * (rMPC_X_k6_1 - rMPC_Xref_k6_1)) + ((0.998500 * rMPC_Lam_k7_1) + (-0.042000 * rMPC_Lam_k7_2) + (-0.001500 * rMPC_Lam_k7_3) + (0.001800 * rMPC_Lam_k7_4) + (-0.025000 * rMPC_Lam_k7_5) + (0.000200 * rMPC_Lam_k7_7) + (0.000100 * rMPC_Lam_k7_8));
rMPC_Lam_k6_2 := (cMPC_Q2 * (rMPC_X_k6_2 - rMPC_Xref_k6_2)) + ((0.002000 * rMPC_Lam_k7_1) + (0.965000 * rMPC_Lam_k7_2) + (-0.012000 * rMPC_Lam_k7_3) + (0.001500 * rMPC_Lam_k7_4) + (-0.085000 * rMPC_Lam_k7_5) + (0.000300 * rMPC_Lam_k7_6) + (0.000400 * rMPC_Lam_k7_7));
rMPC_Lam_k6_3 := (cMPC_Q3 * (rMPC_X_k6_3 - rMPC_Xref_k6_3)) + ((0.000400 * rMPC_Lam_k7_1) + (0.185000 * rMPC_Lam_k7_2) + (0.912000 * rMPC_Lam_k7_3) + (0.000100 * rMPC_Lam_k7_6) + (0.000300 * rMPC_Lam_k7_8));
rMPC_Lam_k6_4 := (cMPC_Q4 * (rMPC_X_k6_4 - rMPC_Xref_k6_4)) + ((0.001200 * rMPC_Lam_k7_2) + (0.996000 * rMPC_Lam_k7_4) + (-0.045000 * rMPC_Lam_k7_5));
rMPC_Lam_k6_5 := (cMPC_Q5 * (rMPC_X_k6_5 - rMPC_Xref_k6_5)) + ((-0.000100 * rMPC_Lam_k7_1) + (-0.018000 * rMPC_Lam_k7_2) + (0.004500 * rMPC_Lam_k7_3) + (0.003200 * rMPC_Lam_k7_4) + (0.942000 * rMPC_Lam_k7_5));
rMPC_Lam_k6_6 := (cMPC_Q6 * (rMPC_X_k6_6 - rMPC_Xref_k6_6)) + ((0.885000 * rMPC_Lam_k7_6) + (0.001200 * rMPC_Lam_k7_7));
rMPC_Lam_k6_7 := (cMPC_Q7 * (rMPC_X_k6_7 - rMPC_Xref_k6_7)) + ((0.001500 * rMPC_Lam_k7_6) + (0.892000 * rMPC_Lam_k7_7));
rMPC_Lam_k6_8 := (cMPC_Q8 * (rMPC_X_k6_8 - rMPC_Xref_k6_8)) + ((0.000200 * rMPC_Lam_k7_1) + (-0.000500 * rMPC_Lam_k7_2) + (0.000100 * rMPC_Lam_k7_5) + (0.999400 * rMPC_Lam_k7_8));
(* Backward Adjoint Sweep Step k=5 *)
rMPC_Lam_k5_1 := (cMPC_Q1 * (rMPC_X_k5_1 - rMPC_Xref_k5_1)) + ((0.998500 * rMPC_Lam_k6_1) + (-0.042000 * rMPC_Lam_k6_2) + (-0.001500 * rMPC_Lam_k6_3) + (0.001800 * rMPC_Lam_k6_4) + (-0.025000 * rMPC_Lam_k6_5) + (0.000200 * rMPC_Lam_k6_7) + (0.000100 * rMPC_Lam_k6_8));
rMPC_Lam_k5_2 := (cMPC_Q2 * (rMPC_X_k5_2 - rMPC_Xref_k5_2)) + ((0.002000 * rMPC_Lam_k6_1) + (0.965000 * rMPC_Lam_k6_2) + (-0.012000 * rMPC_Lam_k6_3) + (0.001500 * rMPC_Lam_k6_4) + (-0.085000 * rMPC_Lam_k6_5) + (0.000300 * rMPC_Lam_k6_6) + (0.000400 * rMPC_Lam_k6_7));
rMPC_Lam_k5_3 := (cMPC_Q3 * (rMPC_X_k5_3 - rMPC_Xref_k5_3)) + ((0.000400 * rMPC_Lam_k6_1) + (0.185000 * rMPC_Lam_k6_2) + (0.912000 * rMPC_Lam_k6_3) + (0.000100 * rMPC_Lam_k6_6) + (0.000300 * rMPC_Lam_k6_8));
rMPC_Lam_k5_4 := (cMPC_Q4 * (rMPC_X_k5_4 - rMPC_Xref_k5_4)) + ((0.001200 * rMPC_Lam_k6_2) + (0.996000 * rMPC_Lam_k6_4) + (-0.045000 * rMPC_Lam_k6_5));
rMPC_Lam_k5_5 := (cMPC_Q5 * (rMPC_X_k5_5 - rMPC_Xref_k5_5)) + ((-0.000100 * rMPC_Lam_k6_1) + (-0.018000 * rMPC_Lam_k6_2) + (0.004500 * rMPC_Lam_k6_3) + (0.003200 * rMPC_Lam_k6_4) + (0.942000 * rMPC_Lam_k6_5));
rMPC_Lam_k5_6 := (cMPC_Q6 * (rMPC_X_k5_6 - rMPC_Xref_k5_6)) + ((0.885000 * rMPC_Lam_k6_6) + (0.001200 * rMPC_Lam_k6_7));
rMPC_Lam_k5_7 := (cMPC_Q7 * (rMPC_X_k5_7 - rMPC_Xref_k5_7)) + ((0.001500 * rMPC_Lam_k6_6) + (0.892000 * rMPC_Lam_k6_7));
rMPC_Lam_k5_8 := (cMPC_Q8 * (rMPC_X_k5_8 - rMPC_Xref_k5_8)) + ((0.000200 * rMPC_Lam_k6_1) + (-0.000500 * rMPC_Lam_k6_2) + (0.000100 * rMPC_Lam_k6_5) + (0.999400 * rMPC_Lam_k6_8));
(* Backward Adjoint Sweep Step k=4 *)
rMPC_Lam_k4_1 := (cMPC_Q1 * (rMPC_X_k4_1 - rMPC_Xref_k4_1)) + ((0.998500 * rMPC_Lam_k5_1) + (-0.042000 * rMPC_Lam_k5_2) + (-0.001500 * rMPC_Lam_k5_3) + (0.001800 * rMPC_Lam_k5_4) + (-0.025000 * rMPC_Lam_k5_5) + (0.000200 * rMPC_Lam_k5_7) + (0.000100 * rMPC_Lam_k5_8));
rMPC_Lam_k4_2 := (cMPC_Q2 * (rMPC_X_k4_2 - rMPC_Xref_k4_2)) + ((0.002000 * rMPC_Lam_k5_1) + (0.965000 * rMPC_Lam_k5_2) + (-0.012000 * rMPC_Lam_k5_3) + (0.001500 * rMPC_Lam_k5_4) + (-0.085000 * rMPC_Lam_k5_5) + (0.000300 * rMPC_Lam_k5_6) + (0.000400 * rMPC_Lam_k5_7));
rMPC_Lam_k4_3 := (cMPC_Q3 * (rMPC_X_k4_3 - rMPC_Xref_k4_3)) + ((0.000400 * rMPC_Lam_k5_1) + (0.185000 * rMPC_Lam_k5_2) + (0.912000 * rMPC_Lam_k5_3) + (0.000100 * rMPC_Lam_k5_6) + (0.000300 * rMPC_Lam_k5_8));
rMPC_Lam_k4_4 := (cMPC_Q4 * (rMPC_X_k4_4 - rMPC_Xref_k4_4)) + ((0.001200 * rMPC_Lam_k5_2) + (0.996000 * rMPC_Lam_k5_4) + (-0.045000 * rMPC_Lam_k5_5));
rMPC_Lam_k4_5 := (cMPC_Q5 * (rMPC_X_k4_5 - rMPC_Xref_k4_5)) + ((-0.000100 * rMPC_Lam_k5_1) + (-0.018000 * rMPC_Lam_k5_2) + (0.004500 * rMPC_Lam_k5_3) + (0.003200 * rMPC_Lam_k5_4) + (0.942000 * rMPC_Lam_k5_5));
rMPC_Lam_k4_6 := (cMPC_Q6 * (rMPC_X_k4_6 - rMPC_Xref_k4_6)) + ((0.885000 * rMPC_Lam_k5_6) + (0.001200 * rMPC_Lam_k5_7));
rMPC_Lam_k4_7 := (cMPC_Q7 * (rMPC_X_k4_7 - rMPC_Xref_k4_7)) + ((0.001500 * rMPC_Lam_k5_6) + (0.892000 * rMPC_Lam_k5_7));
rMPC_Lam_k4_8 := (cMPC_Q8 * (rMPC_X_k4_8 - rMPC_Xref_k4_8)) + ((0.000200 * rMPC_Lam_k5_1) + (-0.000500 * rMPC_Lam_k5_2) + (0.000100 * rMPC_Lam_k5_5) + (0.999400 * rMPC_Lam_k5_8));
(* Backward Adjoint Sweep Step k=3 *)
rMPC_Lam_k3_1 := (cMPC_Q1 * (rMPC_X_k3_1 - rMPC_Xref_k3_1)) + ((0.998500 * rMPC_Lam_k4_1) + (-0.042000 * rMPC_Lam_k4_2) + (-0.001500 * rMPC_Lam_k4_3) + (0.001800 * rMPC_Lam_k4_4) + (-0.025000 * rMPC_Lam_k4_5) + (0.000200 * rMPC_Lam_k4_7) + (0.000100 * rMPC_Lam_k4_8));
rMPC_Lam_k3_2 := (cMPC_Q2 * (rMPC_X_k3_2 - rMPC_Xref_k3_2)) + ((0.002000 * rMPC_Lam_k4_1) + (0.965000 * rMPC_Lam_k4_2) + (-0.012000 * rMPC_Lam_k4_3) + (0.001500 * rMPC_Lam_k4_4) + (-0.085000 * rMPC_Lam_k4_5) + (0.000300 * rMPC_Lam_k4_6) + (0.000400 * rMPC_Lam_k4_7));
rMPC_Lam_k3_3 := (cMPC_Q3 * (rMPC_X_k3_3 - rMPC_Xref_k3_3)) + ((0.000400 * rMPC_Lam_k4_1) + (0.185000 * rMPC_Lam_k4_2) + (0.912000 * rMPC_Lam_k4_3) + (0.000100 * rMPC_Lam_k4_6) + (0.000300 * rMPC_Lam_k4_8));
rMPC_Lam_k3_4 := (cMPC_Q4 * (rMPC_X_k3_4 - rMPC_Xref_k3_4)) + ((0.001200 * rMPC_Lam_k4_2) + (0.996000 * rMPC_Lam_k4_4) + (-0.045000 * rMPC_Lam_k4_5));
rMPC_Lam_k3_5 := (cMPC_Q5 * (rMPC_X_k3_5 - rMPC_Xref_k3_5)) + ((-0.000100 * rMPC_Lam_k4_1) + (-0.018000 * rMPC_Lam_k4_2) + (0.004500 * rMPC_Lam_k4_3) + (0.003200 * rMPC_Lam_k4_4) + (0.942000 * rMPC_Lam_k4_5));
rMPC_Lam_k3_6 := (cMPC_Q6 * (rMPC_X_k3_6 - rMPC_Xref_k3_6)) + ((0.885000 * rMPC_Lam_k4_6) + (0.001200 * rMPC_Lam_k4_7));
rMPC_Lam_k3_7 := (cMPC_Q7 * (rMPC_X_k3_7 - rMPC_Xref_k3_7)) + ((0.001500 * rMPC_Lam_k4_6) + (0.892000 * rMPC_Lam_k4_7));
rMPC_Lam_k3_8 := (cMPC_Q8 * (rMPC_X_k3_8 - rMPC_Xref_k3_8)) + ((0.000200 * rMPC_Lam_k4_1) + (-0.000500 * rMPC_Lam_k4_2) + (0.000100 * rMPC_Lam_k4_5) + (0.999400 * rMPC_Lam_k4_8));
(* Backward Adjoint Sweep Step k=2 *)
rMPC_Lam_k2_1 := (cMPC_Q1 * (rMPC_X_k2_1 - rMPC_Xref_k2_1)) + ((0.998500 * rMPC_Lam_k3_1) + (-0.042000 * rMPC_Lam_k3_2) + (-0.001500 * rMPC_Lam_k3_3) + (0.001800 * rMPC_Lam_k3_4) + (-0.025000 * rMPC_Lam_k3_5) + (0.000200 * rMPC_Lam_k3_7) + (0.000100 * rMPC_Lam_k3_8));
rMPC_Lam_k2_2 := (cMPC_Q2 * (rMPC_X_k2_2 - rMPC_Xref_k2_2)) + ((0.002000 * rMPC_Lam_k3_1) + (0.965000 * rMPC_Lam_k3_2) + (-0.012000 * rMPC_Lam_k3_3) + (0.001500 * rMPC_Lam_k3_4) + (-0.085000 * rMPC_Lam_k3_5) + (0.000300 * rMPC_Lam_k3_6) + (0.000400 * rMPC_Lam_k3_7));
rMPC_Lam_k2_3 := (cMPC_Q3 * (rMPC_X_k2_3 - rMPC_Xref_k2_3)) + ((0.000400 * rMPC_Lam_k3_1) + (0.185000 * rMPC_Lam_k3_2) + (0.912000 * rMPC_Lam_k3_3) + (0.000100 * rMPC_Lam_k3_6) + (0.000300 * rMPC_Lam_k3_8));
rMPC_Lam_k2_4 := (cMPC_Q4 * (rMPC_X_k2_4 - rMPC_Xref_k2_4)) + ((0.001200 * rMPC_Lam_k3_2) + (0.996000 * rMPC_Lam_k3_4) + (-0.045000 * rMPC_Lam_k3_5));
rMPC_Lam_k2_5 := (cMPC_Q5 * (rMPC_X_k2_5 - rMPC_Xref_k2_5)) + ((-0.000100 * rMPC_Lam_k3_1) + (-0.018000 * rMPC_Lam_k3_2) + (0.004500 * rMPC_Lam_k3_3) + (0.003200 * rMPC_Lam_k3_4) + (0.942000 * rMPC_Lam_k3_5));
rMPC_Lam_k2_6 := (cMPC_Q6 * (rMPC_X_k2_6 - rMPC_Xref_k2_6)) + ((0.885000 * rMPC_Lam_k3_6) + (0.001200 * rMPC_Lam_k3_7));
rMPC_Lam_k2_7 := (cMPC_Q7 * (rMPC_X_k2_7 - rMPC_Xref_k2_7)) + ((0.001500 * rMPC_Lam_k3_6) + (0.892000 * rMPC_Lam_k3_7));
rMPC_Lam_k2_8 := (cMPC_Q8 * (rMPC_X_k2_8 - rMPC_Xref_k2_8)) + ((0.000200 * rMPC_Lam_k3_1) + (-0.000500 * rMPC_Lam_k3_2) + (0.000100 * rMPC_Lam_k3_5) + (0.999400 * rMPC_Lam_k3_8));
(* Backward Adjoint Sweep Step k=1 *)
rMPC_Lam_k1_1 := (cMPC_Q1 * (rMPC_X_k1_1 - rMPC_Xref_k1_1)) + ((0.998500 * rMPC_Lam_k2_1) + (-0.042000 * rMPC_Lam_k2_2) + (-0.001500 * rMPC_Lam_k2_3) + (0.001800 * rMPC_Lam_k2_4) + (-0.025000 * rMPC_Lam_k2_5) + (0.000200 * rMPC_Lam_k2_7) + (0.000100 * rMPC_Lam_k2_8));
rMPC_Lam_k1_2 := (cMPC_Q2 * (rMPC_X_k1_2 - rMPC_Xref_k1_2)) + ((0.002000 * rMPC_Lam_k2_1) + (0.965000 * rMPC_Lam_k2_2) + (-0.012000 * rMPC_Lam_k2_3) + (0.001500 * rMPC_Lam_k2_4) + (-0.085000 * rMPC_Lam_k2_5) + (0.000300 * rMPC_Lam_k2_6) + (0.000400 * rMPC_Lam_k2_7));
rMPC_Lam_k1_3 := (cMPC_Q3 * (rMPC_X_k1_3 - rMPC_Xref_k1_3)) + ((0.000400 * rMPC_Lam_k2_1) + (0.185000 * rMPC_Lam_k2_2) + (0.912000 * rMPC_Lam_k2_3) + (0.000100 * rMPC_Lam_k2_6) + (0.000300 * rMPC_Lam_k2_8));
rMPC_Lam_k1_4 := (cMPC_Q4 * (rMPC_X_k1_4 - rMPC_Xref_k1_4)) + ((0.001200 * rMPC_Lam_k2_2) + (0.996000 * rMPC_Lam_k2_4) + (-0.045000 * rMPC_Lam_k2_5));
rMPC_Lam_k1_5 := (cMPC_Q5 * (rMPC_X_k1_5 - rMPC_Xref_k1_5)) + ((-0.000100 * rMPC_Lam_k2_1) + (-0.018000 * rMPC_Lam_k2_2) + (0.004500 * rMPC_Lam_k2_3) + (0.003200 * rMPC_Lam_k2_4) + (0.942000 * rMPC_Lam_k2_5));
rMPC_Lam_k1_6 := (cMPC_Q6 * (rMPC_X_k1_6 - rMPC_Xref_k1_6)) + ((0.885000 * rMPC_Lam_k2_6) + (0.001200 * rMPC_Lam_k2_7));
rMPC_Lam_k1_7 := (cMPC_Q7 * (rMPC_X_k1_7 - rMPC_Xref_k1_7)) + ((0.001500 * rMPC_Lam_k2_6) + (0.892000 * rMPC_Lam_k2_7));
rMPC_Lam_k1_8 := (cMPC_Q8 * (rMPC_X_k1_8 - rMPC_Xref_k1_8)) + ((0.000200 * rMPC_Lam_k2_1) + (-0.000500 * rMPC_Lam_k2_2) + (0.000100 * rMPC_Lam_k2_5) + (0.999400 * rMPC_Lam_k2_8));
(* Objective Gradient dJ/dU & Projected Box/Slew Update *)
rMPC_G_k0_1 := (cMPC_R1 * (rMPC_U_k0_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k0_1) - rObs_uPrev1 - rMPC_U_k1_1)) + ((0.000300 * rMPC_Lam_k1_1) + (0.240000 * rMPC_Lam_k1_2) + (0.088000 * rMPC_Lam_k1_3) + (0.000200 * rMPC_Lam_k1_6) + (0.000100 * rMPC_Lam_k1_7) + (0.000200 * rMPC_Lam_k1_8));
rMPC_U_k0_1 := LIMIT(cMPC_Umin1, rMPC_U_k0_1 - (rMPC_AlphaStep * rMPC_G_k0_1), cMPC_Umax1);
rMPC_U_k0_1 := LIMIT(rObs_uPrev1 - cMPC_DUmax1, rMPC_U_k0_1, rObs_uPrev1 + cMPC_DUmax1);
rMPC_G_k0_2 := (cMPC_R2 * (rMPC_U_k0_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k0_2) - rObs_uPrev2 - rMPC_U_k1_2)) + ((-0.000100 * rMPC_Lam_k1_1) + (-0.015000 * rMPC_Lam_k1_2) + (0.001000 * rMPC_Lam_k1_3) + (0.014000 * rMPC_Lam_k1_4) + (0.420000 * rMPC_Lam_k1_5) + (0.000100 * rMPC_Lam_k1_8));
rMPC_U_k0_2 := LIMIT(cMPC_Umin2, rMPC_U_k0_2 - (rMPC_AlphaStep * rMPC_G_k0_2), cMPC_Umax2);
rMPC_U_k0_2 := LIMIT(rObs_uPrev2 - cMPC_DUmax2, rMPC_U_k0_2, rObs_uPrev2 + cMPC_DUmax2);
rMPC_G_k0_3 := (cMPC_R3 * (rMPC_U_k0_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k0_3) - rObs_uPrev3 - rMPC_U_k1_3)) + ((0.065000 * rMPC_Lam_k1_6) + (0.000800 * rMPC_Lam_k1_7));
rMPC_U_k0_3 := LIMIT(cMPC_Umin3, rMPC_U_k0_3 - (rMPC_AlphaStep * rMPC_G_k0_3), cMPC_Umax3);
rMPC_U_k0_3 := LIMIT(rObs_uPrev3 - cMPC_DUmax3, rMPC_U_k0_3, rObs_uPrev3 + cMPC_DUmax3);
rMPC_G_k0_4 := (cMPC_R4 * (rMPC_U_k0_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k0_4) - rObs_uPrev4 - rMPC_U_k1_4)) + ((0.001200 * rMPC_Lam_k1_6) + (0.000500 * rMPC_Lam_k1_7));
rMPC_U_k0_4 := LIMIT(cMPC_Umin4, rMPC_U_k0_4 - (rMPC_AlphaStep * rMPC_G_k0_4), cMPC_Umax4);
rMPC_U_k0_4 := LIMIT(rObs_uPrev4 - cMPC_DUmax4, rMPC_U_k0_4, rObs_uPrev4 + cMPC_DUmax4);
rMPC_G_k0_5 := (cMPC_R5 * (rMPC_U_k0_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k0_5) - rObs_uPrev5 - rMPC_U_k1_5)) + ((0.072000 * rMPC_Lam_k1_7));
rMPC_U_k0_5 := LIMIT(cMPC_Umin5, rMPC_U_k0_5 - (rMPC_AlphaStep * rMPC_G_k0_5), cMPC_Umax5);
rMPC_U_k0_5 := LIMIT(rObs_uPrev5 - cMPC_DUmax5, rMPC_U_k0_5, rObs_uPrev5 + cMPC_DUmax5);
rMPC_G_k0_6 := (cMPC_R6 * (rMPC_U_k0_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k0_6) - rObs_uPrev6 - rMPC_U_k1_6)) + ((-0.002000 * rMPC_Lam_k1_2) + (-0.000500 * rMPC_Lam_k1_3) + (-0.000100 * rMPC_Lam_k1_8));
rMPC_U_k0_6 := LIMIT(cMPC_Umin6, rMPC_U_k0_6 - (rMPC_AlphaStep * rMPC_G_k0_6), cMPC_Umax6);
rMPC_U_k0_6 := LIMIT(rObs_uPrev6 - cMPC_DUmax6, rMPC_U_k0_6, rObs_uPrev6 + cMPC_DUmax6);
rMPC_G_k0_7 := (cMPC_R7 * (rMPC_U_k0_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k0_7) - rObs_uPrev7 - rMPC_U_k1_7)) + ((-0.000800 * rMPC_Lam_k1_8));
rMPC_U_k0_7 := LIMIT(cMPC_Umin7, rMPC_U_k0_7 - (rMPC_AlphaStep * rMPC_G_k0_7), cMPC_Umax7);
rMPC_U_k0_7 := LIMIT(rObs_uPrev7 - cMPC_DUmax7, rMPC_U_k0_7, rObs_uPrev7 + cMPC_DUmax7);
rMPC_G_k0_8 := (cMPC_R8 * (rMPC_U_k0_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k0_8) - rObs_uPrev8 - rMPC_U_k1_8)) + ((0.000100 * rMPC_Lam_k1_1) + (0.012000 * rMPC_Lam_k1_2));
rMPC_U_k0_8 := LIMIT(cMPC_Umin8, rMPC_U_k0_8 - (rMPC_AlphaStep * rMPC_G_k0_8), cMPC_Umax8);
rMPC_U_k0_8 := LIMIT(rObs_uPrev8 - cMPC_DUmax8, rMPC_U_k0_8, rObs_uPrev8 + cMPC_DUmax8);
rMPC_G_k1_1 := (cMPC_R1 * (rMPC_U_k1_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k1_1) - rMPC_U_k0_1 - rMPC_U_k2_1)) + ((0.000300 * rMPC_Lam_k2_1) + (0.240000 * rMPC_Lam_k2_2) + (0.088000 * rMPC_Lam_k2_3) + (0.000200 * rMPC_Lam_k2_6) + (0.000100 * rMPC_Lam_k2_7) + (0.000200 * rMPC_Lam_k2_8));
rMPC_U_k1_1 := LIMIT(cMPC_Umin1, rMPC_U_k1_1 - (rMPC_AlphaStep * rMPC_G_k1_1), cMPC_Umax1);
rMPC_U_k1_1 := LIMIT(rMPC_U_k0_1 - cMPC_DUmax1, rMPC_U_k1_1, rMPC_U_k0_1 + cMPC_DUmax1);
rMPC_G_k1_2 := (cMPC_R2 * (rMPC_U_k1_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k1_2) - rMPC_U_k0_2 - rMPC_U_k2_2)) + ((-0.000100 * rMPC_Lam_k2_1) + (-0.015000 * rMPC_Lam_k2_2) + (0.001000 * rMPC_Lam_k2_3) + (0.014000 * rMPC_Lam_k2_4) + (0.420000 * rMPC_Lam_k2_5) + (0.000100 * rMPC_Lam_k2_8));
rMPC_U_k1_2 := LIMIT(cMPC_Umin2, rMPC_U_k1_2 - (rMPC_AlphaStep * rMPC_G_k1_2), cMPC_Umax2);
rMPC_U_k1_2 := LIMIT(rMPC_U_k0_2 - cMPC_DUmax2, rMPC_U_k1_2, rMPC_U_k0_2 + cMPC_DUmax2);
rMPC_G_k1_3 := (cMPC_R3 * (rMPC_U_k1_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k1_3) - rMPC_U_k0_3 - rMPC_U_k2_3)) + ((0.065000 * rMPC_Lam_k2_6) + (0.000800 * rMPC_Lam_k2_7));
rMPC_U_k1_3 := LIMIT(cMPC_Umin3, rMPC_U_k1_3 - (rMPC_AlphaStep * rMPC_G_k1_3), cMPC_Umax3);
rMPC_U_k1_3 := LIMIT(rMPC_U_k0_3 - cMPC_DUmax3, rMPC_U_k1_3, rMPC_U_k0_3 + cMPC_DUmax3);
rMPC_G_k1_4 := (cMPC_R4 * (rMPC_U_k1_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k1_4) - rMPC_U_k0_4 - rMPC_U_k2_4)) + ((0.001200 * rMPC_Lam_k2_6) + (0.000500 * rMPC_Lam_k2_7));
rMPC_U_k1_4 := LIMIT(cMPC_Umin4, rMPC_U_k1_4 - (rMPC_AlphaStep * rMPC_G_k1_4), cMPC_Umax4);
rMPC_U_k1_4 := LIMIT(rMPC_U_k0_4 - cMPC_DUmax4, rMPC_U_k1_4, rMPC_U_k0_4 + cMPC_DUmax4);
rMPC_G_k1_5 := (cMPC_R5 * (rMPC_U_k1_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k1_5) - rMPC_U_k0_5 - rMPC_U_k2_5)) + ((0.072000 * rMPC_Lam_k2_7));
rMPC_U_k1_5 := LIMIT(cMPC_Umin5, rMPC_U_k1_5 - (rMPC_AlphaStep * rMPC_G_k1_5), cMPC_Umax5);
rMPC_U_k1_5 := LIMIT(rMPC_U_k0_5 - cMPC_DUmax5, rMPC_U_k1_5, rMPC_U_k0_5 + cMPC_DUmax5);
rMPC_G_k1_6 := (cMPC_R6 * (rMPC_U_k1_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k1_6) - rMPC_U_k0_6 - rMPC_U_k2_6)) + ((-0.002000 * rMPC_Lam_k2_2) + (-0.000500 * rMPC_Lam_k2_3) + (-0.000100 * rMPC_Lam_k2_8));
rMPC_U_k1_6 := LIMIT(cMPC_Umin6, rMPC_U_k1_6 - (rMPC_AlphaStep * rMPC_G_k1_6), cMPC_Umax6);
rMPC_U_k1_6 := LIMIT(rMPC_U_k0_6 - cMPC_DUmax6, rMPC_U_k1_6, rMPC_U_k0_6 + cMPC_DUmax6);
rMPC_G_k1_7 := (cMPC_R7 * (rMPC_U_k1_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k1_7) - rMPC_U_k0_7 - rMPC_U_k2_7)) + ((-0.000800 * rMPC_Lam_k2_8));
rMPC_U_k1_7 := LIMIT(cMPC_Umin7, rMPC_U_k1_7 - (rMPC_AlphaStep * rMPC_G_k1_7), cMPC_Umax7);
rMPC_U_k1_7 := LIMIT(rMPC_U_k0_7 - cMPC_DUmax7, rMPC_U_k1_7, rMPC_U_k0_7 + cMPC_DUmax7);
rMPC_G_k1_8 := (cMPC_R8 * (rMPC_U_k1_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k1_8) - rMPC_U_k0_8 - rMPC_U_k2_8)) + ((0.000100 * rMPC_Lam_k2_1) + (0.012000 * rMPC_Lam_k2_2));
rMPC_U_k1_8 := LIMIT(cMPC_Umin8, rMPC_U_k1_8 - (rMPC_AlphaStep * rMPC_G_k1_8), cMPC_Umax8);
rMPC_U_k1_8 := LIMIT(rMPC_U_k0_8 - cMPC_DUmax8, rMPC_U_k1_8, rMPC_U_k0_8 + cMPC_DUmax8);
rMPC_G_k2_1 := (cMPC_R1 * (rMPC_U_k2_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k2_1) - rMPC_U_k1_1 - rMPC_U_k3_1)) + ((0.000300 * rMPC_Lam_k3_1) + (0.240000 * rMPC_Lam_k3_2) + (0.088000 * rMPC_Lam_k3_3) + (0.000200 * rMPC_Lam_k3_6) + (0.000100 * rMPC_Lam_k3_7) + (0.000200 * rMPC_Lam_k3_8));
rMPC_U_k2_1 := LIMIT(cMPC_Umin1, rMPC_U_k2_1 - (rMPC_AlphaStep * rMPC_G_k2_1), cMPC_Umax1);
rMPC_U_k2_1 := LIMIT(rMPC_U_k1_1 - cMPC_DUmax1, rMPC_U_k2_1, rMPC_U_k1_1 + cMPC_DUmax1);
rMPC_G_k2_2 := (cMPC_R2 * (rMPC_U_k2_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k2_2) - rMPC_U_k1_2 - rMPC_U_k3_2)) + ((-0.000100 * rMPC_Lam_k3_1) + (-0.015000 * rMPC_Lam_k3_2) + (0.001000 * rMPC_Lam_k3_3) + (0.014000 * rMPC_Lam_k3_4) + (0.420000 * rMPC_Lam_k3_5) + (0.000100 * rMPC_Lam_k3_8));
rMPC_U_k2_2 := LIMIT(cMPC_Umin2, rMPC_U_k2_2 - (rMPC_AlphaStep * rMPC_G_k2_2), cMPC_Umax2);
rMPC_U_k2_2 := LIMIT(rMPC_U_k1_2 - cMPC_DUmax2, rMPC_U_k2_2, rMPC_U_k1_2 + cMPC_DUmax2);
rMPC_G_k2_3 := (cMPC_R3 * (rMPC_U_k2_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k2_3) - rMPC_U_k1_3 - rMPC_U_k3_3)) + ((0.065000 * rMPC_Lam_k3_6) + (0.000800 * rMPC_Lam_k3_7));
rMPC_U_k2_3 := LIMIT(cMPC_Umin3, rMPC_U_k2_3 - (rMPC_AlphaStep * rMPC_G_k2_3), cMPC_Umax3);
rMPC_U_k2_3 := LIMIT(rMPC_U_k1_3 - cMPC_DUmax3, rMPC_U_k2_3, rMPC_U_k1_3 + cMPC_DUmax3);
rMPC_G_k2_4 := (cMPC_R4 * (rMPC_U_k2_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k2_4) - rMPC_U_k1_4 - rMPC_U_k3_4)) + ((0.001200 * rMPC_Lam_k3_6) + (0.000500 * rMPC_Lam_k3_7));
rMPC_U_k2_4 := LIMIT(cMPC_Umin4, rMPC_U_k2_4 - (rMPC_AlphaStep * rMPC_G_k2_4), cMPC_Umax4);
rMPC_U_k2_4 := LIMIT(rMPC_U_k1_4 - cMPC_DUmax4, rMPC_U_k2_4, rMPC_U_k1_4 + cMPC_DUmax4);
rMPC_G_k2_5 := (cMPC_R5 * (rMPC_U_k2_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k2_5) - rMPC_U_k1_5 - rMPC_U_k3_5)) + ((0.072000 * rMPC_Lam_k3_7));
rMPC_U_k2_5 := LIMIT(cMPC_Umin5, rMPC_U_k2_5 - (rMPC_AlphaStep * rMPC_G_k2_5), cMPC_Umax5);
rMPC_U_k2_5 := LIMIT(rMPC_U_k1_5 - cMPC_DUmax5, rMPC_U_k2_5, rMPC_U_k1_5 + cMPC_DUmax5);
rMPC_G_k2_6 := (cMPC_R6 * (rMPC_U_k2_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k2_6) - rMPC_U_k1_6 - rMPC_U_k3_6)) + ((-0.002000 * rMPC_Lam_k3_2) + (-0.000500 * rMPC_Lam_k3_3) + (-0.000100 * rMPC_Lam_k3_8));
rMPC_U_k2_6 := LIMIT(cMPC_Umin6, rMPC_U_k2_6 - (rMPC_AlphaStep * rMPC_G_k2_6), cMPC_Umax6);
rMPC_U_k2_6 := LIMIT(rMPC_U_k1_6 - cMPC_DUmax6, rMPC_U_k2_6, rMPC_U_k1_6 + cMPC_DUmax6);
rMPC_G_k2_7 := (cMPC_R7 * (rMPC_U_k2_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k2_7) - rMPC_U_k1_7 - rMPC_U_k3_7)) + ((-0.000800 * rMPC_Lam_k3_8));
rMPC_U_k2_7 := LIMIT(cMPC_Umin7, rMPC_U_k2_7 - (rMPC_AlphaStep * rMPC_G_k2_7), cMPC_Umax7);
rMPC_U_k2_7 := LIMIT(rMPC_U_k1_7 - cMPC_DUmax7, rMPC_U_k2_7, rMPC_U_k1_7 + cMPC_DUmax7);
rMPC_G_k2_8 := (cMPC_R8 * (rMPC_U_k2_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k2_8) - rMPC_U_k1_8 - rMPC_U_k3_8)) + ((0.000100 * rMPC_Lam_k3_1) + (0.012000 * rMPC_Lam_k3_2));
rMPC_U_k2_8 := LIMIT(cMPC_Umin8, rMPC_U_k2_8 - (rMPC_AlphaStep * rMPC_G_k2_8), cMPC_Umax8);
rMPC_U_k2_8 := LIMIT(rMPC_U_k1_8 - cMPC_DUmax8, rMPC_U_k2_8, rMPC_U_k1_8 + cMPC_DUmax8);
rMPC_G_k3_1 := (cMPC_R1 * (rMPC_U_k3_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k3_1) - rMPC_U_k2_1 - rMPC_U_k4_1)) + ((0.000300 * rMPC_Lam_k4_1) + (0.240000 * rMPC_Lam_k4_2) + (0.088000 * rMPC_Lam_k4_3) + (0.000200 * rMPC_Lam_k4_6) + (0.000100 * rMPC_Lam_k4_7) + (0.000200 * rMPC_Lam_k4_8));
rMPC_U_k3_1 := LIMIT(cMPC_Umin1, rMPC_U_k3_1 - (rMPC_AlphaStep * rMPC_G_k3_1), cMPC_Umax1);
rMPC_U_k3_1 := LIMIT(rMPC_U_k2_1 - cMPC_DUmax1, rMPC_U_k3_1, rMPC_U_k2_1 + cMPC_DUmax1);
rMPC_G_k3_2 := (cMPC_R2 * (rMPC_U_k3_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k3_2) - rMPC_U_k2_2 - rMPC_U_k4_2)) + ((-0.000100 * rMPC_Lam_k4_1) + (-0.015000 * rMPC_Lam_k4_2) + (0.001000 * rMPC_Lam_k4_3) + (0.014000 * rMPC_Lam_k4_4) + (0.420000 * rMPC_Lam_k4_5) + (0.000100 * rMPC_Lam_k4_8));
rMPC_U_k3_2 := LIMIT(cMPC_Umin2, rMPC_U_k3_2 - (rMPC_AlphaStep * rMPC_G_k3_2), cMPC_Umax2);
rMPC_U_k3_2 := LIMIT(rMPC_U_k2_2 - cMPC_DUmax2, rMPC_U_k3_2, rMPC_U_k2_2 + cMPC_DUmax2);
rMPC_G_k3_3 := (cMPC_R3 * (rMPC_U_k3_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k3_3) - rMPC_U_k2_3 - rMPC_U_k4_3)) + ((0.065000 * rMPC_Lam_k4_6) + (0.000800 * rMPC_Lam_k4_7));
rMPC_U_k3_3 := LIMIT(cMPC_Umin3, rMPC_U_k3_3 - (rMPC_AlphaStep * rMPC_G_k3_3), cMPC_Umax3);
rMPC_U_k3_3 := LIMIT(rMPC_U_k2_3 - cMPC_DUmax3, rMPC_U_k3_3, rMPC_U_k2_3 + cMPC_DUmax3);
rMPC_G_k3_4 := (cMPC_R4 * (rMPC_U_k3_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k3_4) - rMPC_U_k2_4 - rMPC_U_k4_4)) + ((0.001200 * rMPC_Lam_k4_6) + (0.000500 * rMPC_Lam_k4_7));
rMPC_U_k3_4 := LIMIT(cMPC_Umin4, rMPC_U_k3_4 - (rMPC_AlphaStep * rMPC_G_k3_4), cMPC_Umax4);
rMPC_U_k3_4 := LIMIT(rMPC_U_k2_4 - cMPC_DUmax4, rMPC_U_k3_4, rMPC_U_k2_4 + cMPC_DUmax4);
rMPC_G_k3_5 := (cMPC_R5 * (rMPC_U_k3_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k3_5) - rMPC_U_k2_5 - rMPC_U_k4_5)) + ((0.072000 * rMPC_Lam_k4_7));
rMPC_U_k3_5 := LIMIT(cMPC_Umin5, rMPC_U_k3_5 - (rMPC_AlphaStep * rMPC_G_k3_5), cMPC_Umax5);
rMPC_U_k3_5 := LIMIT(rMPC_U_k2_5 - cMPC_DUmax5, rMPC_U_k3_5, rMPC_U_k2_5 + cMPC_DUmax5);
rMPC_G_k3_6 := (cMPC_R6 * (rMPC_U_k3_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k3_6) - rMPC_U_k2_6 - rMPC_U_k4_6)) + ((-0.002000 * rMPC_Lam_k4_2) + (-0.000500 * rMPC_Lam_k4_3) + (-0.000100 * rMPC_Lam_k4_8));
rMPC_U_k3_6 := LIMIT(cMPC_Umin6, rMPC_U_k3_6 - (rMPC_AlphaStep * rMPC_G_k3_6), cMPC_Umax6);
rMPC_U_k3_6 := LIMIT(rMPC_U_k2_6 - cMPC_DUmax6, rMPC_U_k3_6, rMPC_U_k2_6 + cMPC_DUmax6);
rMPC_G_k3_7 := (cMPC_R7 * (rMPC_U_k3_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k3_7) - rMPC_U_k2_7 - rMPC_U_k4_7)) + ((-0.000800 * rMPC_Lam_k4_8));
rMPC_U_k3_7 := LIMIT(cMPC_Umin7, rMPC_U_k3_7 - (rMPC_AlphaStep * rMPC_G_k3_7), cMPC_Umax7);
rMPC_U_k3_7 := LIMIT(rMPC_U_k2_7 - cMPC_DUmax7, rMPC_U_k3_7, rMPC_U_k2_7 + cMPC_DUmax7);
rMPC_G_k3_8 := (cMPC_R8 * (rMPC_U_k3_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k3_8) - rMPC_U_k2_8 - rMPC_U_k4_8)) + ((0.000100 * rMPC_Lam_k4_1) + (0.012000 * rMPC_Lam_k4_2));
rMPC_U_k3_8 := LIMIT(cMPC_Umin8, rMPC_U_k3_8 - (rMPC_AlphaStep * rMPC_G_k3_8), cMPC_Umax8);
rMPC_U_k3_8 := LIMIT(rMPC_U_k2_8 - cMPC_DUmax8, rMPC_U_k3_8, rMPC_U_k2_8 + cMPC_DUmax8);
rMPC_G_k4_1 := (cMPC_R1 * (rMPC_U_k4_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k4_1) - rMPC_U_k3_1 - rMPC_U_k5_1)) + ((0.000300 * rMPC_Lam_k5_1) + (0.240000 * rMPC_Lam_k5_2) + (0.088000 * rMPC_Lam_k5_3) + (0.000200 * rMPC_Lam_k5_6) + (0.000100 * rMPC_Lam_k5_7) + (0.000200 * rMPC_Lam_k5_8));
rMPC_U_k4_1 := LIMIT(cMPC_Umin1, rMPC_U_k4_1 - (rMPC_AlphaStep * rMPC_G_k4_1), cMPC_Umax1);
rMPC_U_k4_1 := LIMIT(rMPC_U_k3_1 - cMPC_DUmax1, rMPC_U_k4_1, rMPC_U_k3_1 + cMPC_DUmax1);
rMPC_G_k4_2 := (cMPC_R2 * (rMPC_U_k4_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k4_2) - rMPC_U_k3_2 - rMPC_U_k5_2)) + ((-0.000100 * rMPC_Lam_k5_1) + (-0.015000 * rMPC_Lam_k5_2) + (0.001000 * rMPC_Lam_k5_3) + (0.014000 * rMPC_Lam_k5_4) + (0.420000 * rMPC_Lam_k5_5) + (0.000100 * rMPC_Lam_k5_8));
rMPC_U_k4_2 := LIMIT(cMPC_Umin2, rMPC_U_k4_2 - (rMPC_AlphaStep * rMPC_G_k4_2), cMPC_Umax2);
rMPC_U_k4_2 := LIMIT(rMPC_U_k3_2 - cMPC_DUmax2, rMPC_U_k4_2, rMPC_U_k3_2 + cMPC_DUmax2);
rMPC_G_k4_3 := (cMPC_R3 * (rMPC_U_k4_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k4_3) - rMPC_U_k3_3 - rMPC_U_k5_3)) + ((0.065000 * rMPC_Lam_k5_6) + (0.000800 * rMPC_Lam_k5_7));
rMPC_U_k4_3 := LIMIT(cMPC_Umin3, rMPC_U_k4_3 - (rMPC_AlphaStep * rMPC_G_k4_3), cMPC_Umax3);
rMPC_U_k4_3 := LIMIT(rMPC_U_k3_3 - cMPC_DUmax3, rMPC_U_k4_3, rMPC_U_k3_3 + cMPC_DUmax3);
rMPC_G_k4_4 := (cMPC_R4 * (rMPC_U_k4_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k4_4) - rMPC_U_k3_4 - rMPC_U_k5_4)) + ((0.001200 * rMPC_Lam_k5_6) + (0.000500 * rMPC_Lam_k5_7));
rMPC_U_k4_4 := LIMIT(cMPC_Umin4, rMPC_U_k4_4 - (rMPC_AlphaStep * rMPC_G_k4_4), cMPC_Umax4);
rMPC_U_k4_4 := LIMIT(rMPC_U_k3_4 - cMPC_DUmax4, rMPC_U_k4_4, rMPC_U_k3_4 + cMPC_DUmax4);
rMPC_G_k4_5 := (cMPC_R5 * (rMPC_U_k4_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k4_5) - rMPC_U_k3_5 - rMPC_U_k5_5)) + ((0.072000 * rMPC_Lam_k5_7));
rMPC_U_k4_5 := LIMIT(cMPC_Umin5, rMPC_U_k4_5 - (rMPC_AlphaStep * rMPC_G_k4_5), cMPC_Umax5);
rMPC_U_k4_5 := LIMIT(rMPC_U_k3_5 - cMPC_DUmax5, rMPC_U_k4_5, rMPC_U_k3_5 + cMPC_DUmax5);
rMPC_G_k4_6 := (cMPC_R6 * (rMPC_U_k4_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k4_6) - rMPC_U_k3_6 - rMPC_U_k5_6)) + ((-0.002000 * rMPC_Lam_k5_2) + (-0.000500 * rMPC_Lam_k5_3) + (-0.000100 * rMPC_Lam_k5_8));
rMPC_U_k4_6 := LIMIT(cMPC_Umin6, rMPC_U_k4_6 - (rMPC_AlphaStep * rMPC_G_k4_6), cMPC_Umax6);
rMPC_U_k4_6 := LIMIT(rMPC_U_k3_6 - cMPC_DUmax6, rMPC_U_k4_6, rMPC_U_k3_6 + cMPC_DUmax6);
rMPC_G_k4_7 := (cMPC_R7 * (rMPC_U_k4_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k4_7) - rMPC_U_k3_7 - rMPC_U_k5_7)) + ((-0.000800 * rMPC_Lam_k5_8));
rMPC_U_k4_7 := LIMIT(cMPC_Umin7, rMPC_U_k4_7 - (rMPC_AlphaStep * rMPC_G_k4_7), cMPC_Umax7);
rMPC_U_k4_7 := LIMIT(rMPC_U_k3_7 - cMPC_DUmax7, rMPC_U_k4_7, rMPC_U_k3_7 + cMPC_DUmax7);
rMPC_G_k4_8 := (cMPC_R8 * (rMPC_U_k4_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k4_8) - rMPC_U_k3_8 - rMPC_U_k5_8)) + ((0.000100 * rMPC_Lam_k5_1) + (0.012000 * rMPC_Lam_k5_2));
rMPC_U_k4_8 := LIMIT(cMPC_Umin8, rMPC_U_k4_8 - (rMPC_AlphaStep * rMPC_G_k4_8), cMPC_Umax8);
rMPC_U_k4_8 := LIMIT(rMPC_U_k3_8 - cMPC_DUmax8, rMPC_U_k4_8, rMPC_U_k3_8 + cMPC_DUmax8);
rMPC_G_k5_1 := (cMPC_R1 * (rMPC_U_k5_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k5_1) - rMPC_U_k4_1 - rMPC_U_k6_1)) + ((0.000300 * rMPC_Lam_k6_1) + (0.240000 * rMPC_Lam_k6_2) + (0.088000 * rMPC_Lam_k6_3) + (0.000200 * rMPC_Lam_k6_6) + (0.000100 * rMPC_Lam_k6_7) + (0.000200 * rMPC_Lam_k6_8));
rMPC_U_k5_1 := LIMIT(cMPC_Umin1, rMPC_U_k5_1 - (rMPC_AlphaStep * rMPC_G_k5_1), cMPC_Umax1);
rMPC_U_k5_1 := LIMIT(rMPC_U_k4_1 - cMPC_DUmax1, rMPC_U_k5_1, rMPC_U_k4_1 + cMPC_DUmax1);
rMPC_G_k5_2 := (cMPC_R2 * (rMPC_U_k5_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k5_2) - rMPC_U_k4_2 - rMPC_U_k6_2)) + ((-0.000100 * rMPC_Lam_k6_1) + (-0.015000 * rMPC_Lam_k6_2) + (0.001000 * rMPC_Lam_k6_3) + (0.014000 * rMPC_Lam_k6_4) + (0.420000 * rMPC_Lam_k6_5) + (0.000100 * rMPC_Lam_k6_8));
rMPC_U_k5_2 := LIMIT(cMPC_Umin2, rMPC_U_k5_2 - (rMPC_AlphaStep * rMPC_G_k5_2), cMPC_Umax2);
rMPC_U_k5_2 := LIMIT(rMPC_U_k4_2 - cMPC_DUmax2, rMPC_U_k5_2, rMPC_U_k4_2 + cMPC_DUmax2);
rMPC_G_k5_3 := (cMPC_R3 * (rMPC_U_k5_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k5_3) - rMPC_U_k4_3 - rMPC_U_k6_3)) + ((0.065000 * rMPC_Lam_k6_6) + (0.000800 * rMPC_Lam_k6_7));
rMPC_U_k5_3 := LIMIT(cMPC_Umin3, rMPC_U_k5_3 - (rMPC_AlphaStep * rMPC_G_k5_3), cMPC_Umax3);
rMPC_U_k5_3 := LIMIT(rMPC_U_k4_3 - cMPC_DUmax3, rMPC_U_k5_3, rMPC_U_k4_3 + cMPC_DUmax3);
rMPC_G_k5_4 := (cMPC_R4 * (rMPC_U_k5_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k5_4) - rMPC_U_k4_4 - rMPC_U_k6_4)) + ((0.001200 * rMPC_Lam_k6_6) + (0.000500 * rMPC_Lam_k6_7));
rMPC_U_k5_4 := LIMIT(cMPC_Umin4, rMPC_U_k5_4 - (rMPC_AlphaStep * rMPC_G_k5_4), cMPC_Umax4);
rMPC_U_k5_4 := LIMIT(rMPC_U_k4_4 - cMPC_DUmax4, rMPC_U_k5_4, rMPC_U_k4_4 + cMPC_DUmax4);
rMPC_G_k5_5 := (cMPC_R5 * (rMPC_U_k5_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k5_5) - rMPC_U_k4_5 - rMPC_U_k6_5)) + ((0.072000 * rMPC_Lam_k6_7));
rMPC_U_k5_5 := LIMIT(cMPC_Umin5, rMPC_U_k5_5 - (rMPC_AlphaStep * rMPC_G_k5_5), cMPC_Umax5);
rMPC_U_k5_5 := LIMIT(rMPC_U_k4_5 - cMPC_DUmax5, rMPC_U_k5_5, rMPC_U_k4_5 + cMPC_DUmax5);
rMPC_G_k5_6 := (cMPC_R6 * (rMPC_U_k5_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k5_6) - rMPC_U_k4_6 - rMPC_U_k6_6)) + ((-0.002000 * rMPC_Lam_k6_2) + (-0.000500 * rMPC_Lam_k6_3) + (-0.000100 * rMPC_Lam_k6_8));
rMPC_U_k5_6 := LIMIT(cMPC_Umin6, rMPC_U_k5_6 - (rMPC_AlphaStep * rMPC_G_k5_6), cMPC_Umax6);
rMPC_U_k5_6 := LIMIT(rMPC_U_k4_6 - cMPC_DUmax6, rMPC_U_k5_6, rMPC_U_k4_6 + cMPC_DUmax6);
rMPC_G_k5_7 := (cMPC_R7 * (rMPC_U_k5_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k5_7) - rMPC_U_k4_7 - rMPC_U_k6_7)) + ((-0.000800 * rMPC_Lam_k6_8));
rMPC_U_k5_7 := LIMIT(cMPC_Umin7, rMPC_U_k5_7 - (rMPC_AlphaStep * rMPC_G_k5_7), cMPC_Umax7);
rMPC_U_k5_7 := LIMIT(rMPC_U_k4_7 - cMPC_DUmax7, rMPC_U_k5_7, rMPC_U_k4_7 + cMPC_DUmax7);
rMPC_G_k5_8 := (cMPC_R8 * (rMPC_U_k5_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k5_8) - rMPC_U_k4_8 - rMPC_U_k6_8)) + ((0.000100 * rMPC_Lam_k6_1) + (0.012000 * rMPC_Lam_k6_2));
rMPC_U_k5_8 := LIMIT(cMPC_Umin8, rMPC_U_k5_8 - (rMPC_AlphaStep * rMPC_G_k5_8), cMPC_Umax8);
rMPC_U_k5_8 := LIMIT(rMPC_U_k4_8 - cMPC_DUmax8, rMPC_U_k5_8, rMPC_U_k4_8 + cMPC_DUmax8);
rMPC_G_k6_1 := (cMPC_R1 * (rMPC_U_k6_1 - rMPC_URef1)) + (cMPC_S1 * ((2.0 * rMPC_U_k6_1) - rMPC_U_k5_1 - rMPC_U_k7_1)) + ((0.000300 * rMPC_Lam_k7_1) + (0.240000 * rMPC_Lam_k7_2) + (0.088000 * rMPC_Lam_k7_3) + (0.000200 * rMPC_Lam_k7_6) + (0.000100 * rMPC_Lam_k7_7) + (0.000200 * rMPC_Lam_k7_8));
rMPC_U_k6_1 := LIMIT(cMPC_Umin1, rMPC_U_k6_1 - (rMPC_AlphaStep * rMPC_G_k6_1), cMPC_Umax1);
rMPC_U_k6_1 := LIMIT(rMPC_U_k5_1 - cMPC_DUmax1, rMPC_U_k6_1, rMPC_U_k5_1 + cMPC_DUmax1);
rMPC_G_k6_2 := (cMPC_R2 * (rMPC_U_k6_2 - rMPC_URef2)) + (cMPC_S2 * ((2.0 * rMPC_U_k6_2) - rMPC_U_k5_2 - rMPC_U_k7_2)) + ((-0.000100 * rMPC_Lam_k7_1) + (-0.015000 * rMPC_Lam_k7_2) + (0.001000 * rMPC_Lam_k7_3) + (0.014000 * rMPC_Lam_k7_4) + (0.420000 * rMPC_Lam_k7_5) + (0.000100 * rMPC_Lam_k7_8));
rMPC_U_k6_2 := LIMIT(cMPC_Umin2, rMPC_U_k6_2 - (rMPC_AlphaStep * rMPC_G_k6_2), cMPC_Umax2);
rMPC_U_k6_2 := LIMIT(rMPC_U_k5_2 - cMPC_DUmax2, rMPC_U_k6_2, rMPC_U_k5_2 + cMPC_DUmax2);
rMPC_G_k6_3 := (cMPC_R3 * (rMPC_U_k6_3 - rMPC_URef3)) + (cMPC_S3 * ((2.0 * rMPC_U_k6_3) - rMPC_U_k5_3 - rMPC_U_k7_3)) + ((0.065000 * rMPC_Lam_k7_6) + (0.000800 * rMPC_Lam_k7_7));
rMPC_U_k6_3 := LIMIT(cMPC_Umin3, rMPC_U_k6_3 - (rMPC_AlphaStep * rMPC_G_k6_3), cMPC_Umax3);
rMPC_U_k6_3 := LIMIT(rMPC_U_k5_3 - cMPC_DUmax3, rMPC_U_k6_3, rMPC_U_k5_3 + cMPC_DUmax3);
rMPC_G_k6_4 := (cMPC_R4 * (rMPC_U_k6_4 - rMPC_URef4)) + (cMPC_S4 * ((2.0 * rMPC_U_k6_4) - rMPC_U_k5_4 - rMPC_U_k7_4)) + ((0.001200 * rMPC_Lam_k7_6) + (0.000500 * rMPC_Lam_k7_7));
rMPC_U_k6_4 := LIMIT(cMPC_Umin4, rMPC_U_k6_4 - (rMPC_AlphaStep * rMPC_G_k6_4), cMPC_Umax4);
rMPC_U_k6_4 := LIMIT(rMPC_U_k5_4 - cMPC_DUmax4, rMPC_U_k6_4, rMPC_U_k5_4 + cMPC_DUmax4);
rMPC_G_k6_5 := (cMPC_R5 * (rMPC_U_k6_5 - rMPC_URef5)) + (cMPC_S5 * ((2.0 * rMPC_U_k6_5) - rMPC_U_k5_5 - rMPC_U_k7_5)) + ((0.072000 * rMPC_Lam_k7_7));
rMPC_U_k6_5 := LIMIT(cMPC_Umin5, rMPC_U_k6_5 - (rMPC_AlphaStep * rMPC_G_k6_5), cMPC_Umax5);
rMPC_U_k6_5 := LIMIT(rMPC_U_k5_5 - cMPC_DUmax5, rMPC_U_k6_5, rMPC_U_k5_5 + cMPC_DUmax5);
rMPC_G_k6_6 := (cMPC_R6 * (rMPC_U_k6_6 - rMPC_URef6)) + (cMPC_S6 * ((2.0 * rMPC_U_k6_6) - rMPC_U_k5_6 - rMPC_U_k7_6)) + ((-0.002000 * rMPC_Lam_k7_2) + (-0.000500 * rMPC_Lam_k7_3) + (-0.000100 * rMPC_Lam_k7_8));
rMPC_U_k6_6 := LIMIT(cMPC_Umin6, rMPC_U_k6_6 - (rMPC_AlphaStep * rMPC_G_k6_6), cMPC_Umax6);
rMPC_U_k6_6 := LIMIT(rMPC_U_k5_6 - cMPC_DUmax6, rMPC_U_k6_6, rMPC_U_k5_6 + cMPC_DUmax6);
rMPC_G_k6_7 := (cMPC_R7 * (rMPC_U_k6_7 - rMPC_URef7)) + (cMPC_S7 * ((2.0 * rMPC_U_k6_7) - rMPC_U_k5_7 - rMPC_U_k7_7)) + ((-0.000800 * rMPC_Lam_k7_8));
rMPC_U_k6_7 := LIMIT(cMPC_Umin7, rMPC_U_k6_7 - (rMPC_AlphaStep * rMPC_G_k6_7), cMPC_Umax7);
rMPC_U_k6_7 := LIMIT(rMPC_U_k5_7 - cMPC_DUmax7, rMPC_U_k6_7, rMPC_U_k5_7 + cMPC_DUmax7);
rMPC_G_k6_8 := (cMPC_R8 * (rMPC_U_k6_8 - rMPC_URef8)) + (cMPC_S8 * ((2.0 * rMPC_U_k6_8) - rMPC_U_k5_8 - rMPC_U_k7_8)) + ((0.000100 * rMPC_Lam_k7_1) + (0.012000 * rMPC_Lam_k7_2));
rMPC_U_k6_8 := LIMIT(cMPC_Umin8, rMPC_U_k6_8 - (rMPC_AlphaStep * rMPC_G_k6_8), cMPC_Umax8);
rMPC_U_k6_8 := LIMIT(rMPC_U_k5_8 - cMPC_DUmax8, rMPC_U_k6_8, rMPC_U_k5_8 + cMPC_DUmax8);
rMPC_G_k7_1 := (cMPC_R1 * (rMPC_U_k7_1 - rMPC_URef1)) + (cMPC_S1 * (rMPC_U_k7_1 - rMPC_U_k6_1)) + ((0.000300 * rMPC_Lam_k8_1) + (0.240000 * rMPC_Lam_k8_2) + (0.088000 * rMPC_Lam_k8_3) + (0.000200 * rMPC_Lam_k8_6) + (0.000100 * rMPC_Lam_k8_7) + (0.000200 * rMPC_Lam_k8_8));
rMPC_U_k7_1 := LIMIT(cMPC_Umin1, rMPC_U_k7_1 - (rMPC_AlphaStep * rMPC_G_k7_1), cMPC_Umax1);
rMPC_U_k7_1 := LIMIT(rMPC_U_k6_1 - cMPC_DUmax1, rMPC_U_k7_1, rMPC_U_k6_1 + cMPC_DUmax1);
rMPC_G_k7_2 := (cMPC_R2 * (rMPC_U_k7_2 - rMPC_URef2)) + (cMPC_S2 * (rMPC_U_k7_2 - rMPC_U_k6_2)) + ((-0.000100 * rMPC_Lam_k8_1) + (-0.015000 * rMPC_Lam_k8_2) + (0.001000 * rMPC_Lam_k8_3) + (0.014000 * rMPC_Lam_k8_4) + (0.420000 * rMPC_Lam_k8_5) + (0.000100 * rMPC_Lam_k8_8));
rMPC_U_k7_2 := LIMIT(cMPC_Umin2, rMPC_U_k7_2 - (rMPC_AlphaStep * rMPC_G_k7_2), cMPC_Umax2);
rMPC_U_k7_2 := LIMIT(rMPC_U_k6_2 - cMPC_DUmax2, rMPC_U_k7_2, rMPC_U_k6_2 + cMPC_DUmax2);
rMPC_G_k7_3 := (cMPC_R3 * (rMPC_U_k7_3 - rMPC_URef3)) + (cMPC_S3 * (rMPC_U_k7_3 - rMPC_U_k6_3)) + ((0.065000 * rMPC_Lam_k8_6) + (0.000800 * rMPC_Lam_k8_7));
rMPC_U_k7_3 := LIMIT(cMPC_Umin3, rMPC_U_k7_3 - (rMPC_AlphaStep * rMPC_G_k7_3), cMPC_Umax3);
rMPC_U_k7_3 := LIMIT(rMPC_U_k6_3 - cMPC_DUmax3, rMPC_U_k7_3, rMPC_U_k6_3 + cMPC_DUmax3);
rMPC_G_k7_4 := (cMPC_R4 * (rMPC_U_k7_4 - rMPC_URef4)) + (cMPC_S4 * (rMPC_U_k7_4 - rMPC_U_k6_4)) + ((0.001200 * rMPC_Lam_k8_6) + (0.000500 * rMPC_Lam_k8_7));
rMPC_U_k7_4 := LIMIT(cMPC_Umin4, rMPC_U_k7_4 - (rMPC_AlphaStep * rMPC_G_k7_4), cMPC_Umax4);
rMPC_U_k7_4 := LIMIT(rMPC_U_k6_4 - cMPC_DUmax4, rMPC_U_k7_4, rMPC_U_k6_4 + cMPC_DUmax4);
rMPC_G_k7_5 := (cMPC_R5 * (rMPC_U_k7_5 - rMPC_URef5)) + (cMPC_S5 * (rMPC_U_k7_5 - rMPC_U_k6_5)) + ((0.072000 * rMPC_Lam_k8_7));
rMPC_U_k7_5 := LIMIT(cMPC_Umin5, rMPC_U_k7_5 - (rMPC_AlphaStep * rMPC_G_k7_5), cMPC_Umax5);
rMPC_U_k7_5 := LIMIT(rMPC_U_k6_5 - cMPC_DUmax5, rMPC_U_k7_5, rMPC_U_k6_5 + cMPC_DUmax5);
rMPC_G_k7_6 := (cMPC_R6 * (rMPC_U_k7_6 - rMPC_URef6)) + (cMPC_S6 * (rMPC_U_k7_6 - rMPC_U_k6_6)) + ((-0.002000 * rMPC_Lam_k8_2) + (-0.000500 * rMPC_Lam_k8_3) + (-0.000100 * rMPC_Lam_k8_8));
rMPC_U_k7_6 := LIMIT(cMPC_Umin6, rMPC_U_k7_6 - (rMPC_AlphaStep * rMPC_G_k7_6), cMPC_Umax6);
rMPC_U_k7_6 := LIMIT(rMPC_U_k6_6 - cMPC_DUmax6, rMPC_U_k7_6, rMPC_U_k6_6 + cMPC_DUmax6);
rMPC_G_k7_7 := (cMPC_R7 * (rMPC_U_k7_7 - rMPC_URef7)) + (cMPC_S7 * (rMPC_U_k7_7 - rMPC_U_k6_7)) + ((-0.000800 * rMPC_Lam_k8_8));
rMPC_U_k7_7 := LIMIT(cMPC_Umin7, rMPC_U_k7_7 - (rMPC_AlphaStep * rMPC_G_k7_7), cMPC_Umax7);
rMPC_U_k7_7 := LIMIT(rMPC_U_k6_7 - cMPC_DUmax7, rMPC_U_k7_7, rMPC_U_k6_7 + cMPC_DUmax7);
rMPC_G_k7_8 := (cMPC_R8 * (rMPC_U_k7_8 - rMPC_URef8)) + (cMPC_S8 * (rMPC_U_k7_8 - rMPC_U_k6_8)) + ((0.000100 * rMPC_Lam_k8_1) + (0.012000 * rMPC_Lam_k8_2));
rMPC_U_k7_8 := LIMIT(cMPC_Umin8, rMPC_U_k7_8 - (rMPC_AlphaStep * rMPC_G_k7_8), cMPC_Umax8);
rMPC_U_k7_8 := LIMIT(rMPC_U_k6_8 - cMPC_DUmax8, rMPC_U_k7_8, rMPC_U_k6_8 + cMPC_DUmax8);

(* --- 3.5 FINAL QUADRATIC MPC COST FUNCTION J & KKT RESIDUAL NORM --- *)
rMPC_CostStage := 0.0;
rMPC_CostSlew := 0.0;
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k0_1 - rMPC_Xref_k0_1) * (rMPC_X_k0_1 - rMPC_Xref_k0_1)) + (cMPC_R1 * (rMPC_U_k0_1 - rMPC_URef1) * (rMPC_U_k0_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k0_1 - rObs_uPrev1) * (rMPC_U_k0_1 - rObs_uPrev1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k0_2 - rMPC_Xref_k0_2) * (rMPC_X_k0_2 - rMPC_Xref_k0_2)) + (cMPC_R2 * (rMPC_U_k0_2 - rMPC_URef2) * (rMPC_U_k0_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k0_2 - rObs_uPrev2) * (rMPC_U_k0_2 - rObs_uPrev2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k0_3 - rMPC_Xref_k0_3) * (rMPC_X_k0_3 - rMPC_Xref_k0_3)) + (cMPC_R3 * (rMPC_U_k0_3 - rMPC_URef3) * (rMPC_U_k0_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k0_3 - rObs_uPrev3) * (rMPC_U_k0_3 - rObs_uPrev3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k0_4 - rMPC_Xref_k0_4) * (rMPC_X_k0_4 - rMPC_Xref_k0_4)) + (cMPC_R4 * (rMPC_U_k0_4 - rMPC_URef4) * (rMPC_U_k0_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k0_4 - rObs_uPrev4) * (rMPC_U_k0_4 - rObs_uPrev4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k0_5 - rMPC_Xref_k0_5) * (rMPC_X_k0_5 - rMPC_Xref_k0_5)) + (cMPC_R5 * (rMPC_U_k0_5 - rMPC_URef5) * (rMPC_U_k0_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k0_5 - rObs_uPrev5) * (rMPC_U_k0_5 - rObs_uPrev5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k0_6 - rMPC_Xref_k0_6) * (rMPC_X_k0_6 - rMPC_Xref_k0_6)) + (cMPC_R6 * (rMPC_U_k0_6 - rMPC_URef6) * (rMPC_U_k0_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k0_6 - rObs_uPrev6) * (rMPC_U_k0_6 - rObs_uPrev6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k0_7 - rMPC_Xref_k0_7) * (rMPC_X_k0_7 - rMPC_Xref_k0_7)) + (cMPC_R7 * (rMPC_U_k0_7 - rMPC_URef7) * (rMPC_U_k0_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k0_7 - rObs_uPrev7) * (rMPC_U_k0_7 - rObs_uPrev7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k0_8 - rMPC_Xref_k0_8) * (rMPC_X_k0_8 - rMPC_Xref_k0_8)) + (cMPC_R8 * (rMPC_U_k0_8 - rMPC_URef8) * (rMPC_U_k0_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k0_8 - rObs_uPrev8) * (rMPC_U_k0_8 - rObs_uPrev8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k1_1 - rMPC_Xref_k1_1) * (rMPC_X_k1_1 - rMPC_Xref_k1_1)) + (cMPC_R1 * (rMPC_U_k1_1 - rMPC_URef1) * (rMPC_U_k1_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k1_1 - rMPC_U_k0_1) * (rMPC_U_k1_1 - rMPC_U_k0_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k1_2 - rMPC_Xref_k1_2) * (rMPC_X_k1_2 - rMPC_Xref_k1_2)) + (cMPC_R2 * (rMPC_U_k1_2 - rMPC_URef2) * (rMPC_U_k1_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k1_2 - rMPC_U_k0_2) * (rMPC_U_k1_2 - rMPC_U_k0_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k1_3 - rMPC_Xref_k1_3) * (rMPC_X_k1_3 - rMPC_Xref_k1_3)) + (cMPC_R3 * (rMPC_U_k1_3 - rMPC_URef3) * (rMPC_U_k1_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k1_3 - rMPC_U_k0_3) * (rMPC_U_k1_3 - rMPC_U_k0_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k1_4 - rMPC_Xref_k1_4) * (rMPC_X_k1_4 - rMPC_Xref_k1_4)) + (cMPC_R4 * (rMPC_U_k1_4 - rMPC_URef4) * (rMPC_U_k1_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k1_4 - rMPC_U_k0_4) * (rMPC_U_k1_4 - rMPC_U_k0_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k1_5 - rMPC_Xref_k1_5) * (rMPC_X_k1_5 - rMPC_Xref_k1_5)) + (cMPC_R5 * (rMPC_U_k1_5 - rMPC_URef5) * (rMPC_U_k1_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k1_5 - rMPC_U_k0_5) * (rMPC_U_k1_5 - rMPC_U_k0_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k1_6 - rMPC_Xref_k1_6) * (rMPC_X_k1_6 - rMPC_Xref_k1_6)) + (cMPC_R6 * (rMPC_U_k1_6 - rMPC_URef6) * (rMPC_U_k1_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k1_6 - rMPC_U_k0_6) * (rMPC_U_k1_6 - rMPC_U_k0_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k1_7 - rMPC_Xref_k1_7) * (rMPC_X_k1_7 - rMPC_Xref_k1_7)) + (cMPC_R7 * (rMPC_U_k1_7 - rMPC_URef7) * (rMPC_U_k1_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k1_7 - rMPC_U_k0_7) * (rMPC_U_k1_7 - rMPC_U_k0_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k1_8 - rMPC_Xref_k1_8) * (rMPC_X_k1_8 - rMPC_Xref_k1_8)) + (cMPC_R8 * (rMPC_U_k1_8 - rMPC_URef8) * (rMPC_U_k1_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k1_8 - rMPC_U_k0_8) * (rMPC_U_k1_8 - rMPC_U_k0_8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k2_1 - rMPC_Xref_k2_1) * (rMPC_X_k2_1 - rMPC_Xref_k2_1)) + (cMPC_R1 * (rMPC_U_k2_1 - rMPC_URef1) * (rMPC_U_k2_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k2_1 - rMPC_U_k1_1) * (rMPC_U_k2_1 - rMPC_U_k1_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k2_2 - rMPC_Xref_k2_2) * (rMPC_X_k2_2 - rMPC_Xref_k2_2)) + (cMPC_R2 * (rMPC_U_k2_2 - rMPC_URef2) * (rMPC_U_k2_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k2_2 - rMPC_U_k1_2) * (rMPC_U_k2_2 - rMPC_U_k1_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k2_3 - rMPC_Xref_k2_3) * (rMPC_X_k2_3 - rMPC_Xref_k2_3)) + (cMPC_R3 * (rMPC_U_k2_3 - rMPC_URef3) * (rMPC_U_k2_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k2_3 - rMPC_U_k1_3) * (rMPC_U_k2_3 - rMPC_U_k1_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k2_4 - rMPC_Xref_k2_4) * (rMPC_X_k2_4 - rMPC_Xref_k2_4)) + (cMPC_R4 * (rMPC_U_k2_4 - rMPC_URef4) * (rMPC_U_k2_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k2_4 - rMPC_U_k1_4) * (rMPC_U_k2_4 - rMPC_U_k1_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k2_5 - rMPC_Xref_k2_5) * (rMPC_X_k2_5 - rMPC_Xref_k2_5)) + (cMPC_R5 * (rMPC_U_k2_5 - rMPC_URef5) * (rMPC_U_k2_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k2_5 - rMPC_U_k1_5) * (rMPC_U_k2_5 - rMPC_U_k1_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k2_6 - rMPC_Xref_k2_6) * (rMPC_X_k2_6 - rMPC_Xref_k2_6)) + (cMPC_R6 * (rMPC_U_k2_6 - rMPC_URef6) * (rMPC_U_k2_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k2_6 - rMPC_U_k1_6) * (rMPC_U_k2_6 - rMPC_U_k1_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k2_7 - rMPC_Xref_k2_7) * (rMPC_X_k2_7 - rMPC_Xref_k2_7)) + (cMPC_R7 * (rMPC_U_k2_7 - rMPC_URef7) * (rMPC_U_k2_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k2_7 - rMPC_U_k1_7) * (rMPC_U_k2_7 - rMPC_U_k1_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k2_8 - rMPC_Xref_k2_8) * (rMPC_X_k2_8 - rMPC_Xref_k2_8)) + (cMPC_R8 * (rMPC_U_k2_8 - rMPC_URef8) * (rMPC_U_k2_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k2_8 - rMPC_U_k1_8) * (rMPC_U_k2_8 - rMPC_U_k1_8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k3_1 - rMPC_Xref_k3_1) * (rMPC_X_k3_1 - rMPC_Xref_k3_1)) + (cMPC_R1 * (rMPC_U_k3_1 - rMPC_URef1) * (rMPC_U_k3_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k3_1 - rMPC_U_k2_1) * (rMPC_U_k3_1 - rMPC_U_k2_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k3_2 - rMPC_Xref_k3_2) * (rMPC_X_k3_2 - rMPC_Xref_k3_2)) + (cMPC_R2 * (rMPC_U_k3_2 - rMPC_URef2) * (rMPC_U_k3_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k3_2 - rMPC_U_k2_2) * (rMPC_U_k3_2 - rMPC_U_k2_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k3_3 - rMPC_Xref_k3_3) * (rMPC_X_k3_3 - rMPC_Xref_k3_3)) + (cMPC_R3 * (rMPC_U_k3_3 - rMPC_URef3) * (rMPC_U_k3_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k3_3 - rMPC_U_k2_3) * (rMPC_U_k3_3 - rMPC_U_k2_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k3_4 - rMPC_Xref_k3_4) * (rMPC_X_k3_4 - rMPC_Xref_k3_4)) + (cMPC_R4 * (rMPC_U_k3_4 - rMPC_URef4) * (rMPC_U_k3_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k3_4 - rMPC_U_k2_4) * (rMPC_U_k3_4 - rMPC_U_k2_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k3_5 - rMPC_Xref_k3_5) * (rMPC_X_k3_5 - rMPC_Xref_k3_5)) + (cMPC_R5 * (rMPC_U_k3_5 - rMPC_URef5) * (rMPC_U_k3_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k3_5 - rMPC_U_k2_5) * (rMPC_U_k3_5 - rMPC_U_k2_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k3_6 - rMPC_Xref_k3_6) * (rMPC_X_k3_6 - rMPC_Xref_k3_6)) + (cMPC_R6 * (rMPC_U_k3_6 - rMPC_URef6) * (rMPC_U_k3_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k3_6 - rMPC_U_k2_6) * (rMPC_U_k3_6 - rMPC_U_k2_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k3_7 - rMPC_Xref_k3_7) * (rMPC_X_k3_7 - rMPC_Xref_k3_7)) + (cMPC_R7 * (rMPC_U_k3_7 - rMPC_URef7) * (rMPC_U_k3_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k3_7 - rMPC_U_k2_7) * (rMPC_U_k3_7 - rMPC_U_k2_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k3_8 - rMPC_Xref_k3_8) * (rMPC_X_k3_8 - rMPC_Xref_k3_8)) + (cMPC_R8 * (rMPC_U_k3_8 - rMPC_URef8) * (rMPC_U_k3_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k3_8 - rMPC_U_k2_8) * (rMPC_U_k3_8 - rMPC_U_k2_8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k4_1 - rMPC_Xref_k4_1) * (rMPC_X_k4_1 - rMPC_Xref_k4_1)) + (cMPC_R1 * (rMPC_U_k4_1 - rMPC_URef1) * (rMPC_U_k4_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k4_1 - rMPC_U_k3_1) * (rMPC_U_k4_1 - rMPC_U_k3_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k4_2 - rMPC_Xref_k4_2) * (rMPC_X_k4_2 - rMPC_Xref_k4_2)) + (cMPC_R2 * (rMPC_U_k4_2 - rMPC_URef2) * (rMPC_U_k4_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k4_2 - rMPC_U_k3_2) * (rMPC_U_k4_2 - rMPC_U_k3_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k4_3 - rMPC_Xref_k4_3) * (rMPC_X_k4_3 - rMPC_Xref_k4_3)) + (cMPC_R3 * (rMPC_U_k4_3 - rMPC_URef3) * (rMPC_U_k4_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k4_3 - rMPC_U_k3_3) * (rMPC_U_k4_3 - rMPC_U_k3_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k4_4 - rMPC_Xref_k4_4) * (rMPC_X_k4_4 - rMPC_Xref_k4_4)) + (cMPC_R4 * (rMPC_U_k4_4 - rMPC_URef4) * (rMPC_U_k4_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k4_4 - rMPC_U_k3_4) * (rMPC_U_k4_4 - rMPC_U_k3_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k4_5 - rMPC_Xref_k4_5) * (rMPC_X_k4_5 - rMPC_Xref_k4_5)) + (cMPC_R5 * (rMPC_U_k4_5 - rMPC_URef5) * (rMPC_U_k4_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k4_5 - rMPC_U_k3_5) * (rMPC_U_k4_5 - rMPC_U_k3_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k4_6 - rMPC_Xref_k4_6) * (rMPC_X_k4_6 - rMPC_Xref_k4_6)) + (cMPC_R6 * (rMPC_U_k4_6 - rMPC_URef6) * (rMPC_U_k4_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k4_6 - rMPC_U_k3_6) * (rMPC_U_k4_6 - rMPC_U_k3_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k4_7 - rMPC_Xref_k4_7) * (rMPC_X_k4_7 - rMPC_Xref_k4_7)) + (cMPC_R7 * (rMPC_U_k4_7 - rMPC_URef7) * (rMPC_U_k4_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k4_7 - rMPC_U_k3_7) * (rMPC_U_k4_7 - rMPC_U_k3_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k4_8 - rMPC_Xref_k4_8) * (rMPC_X_k4_8 - rMPC_Xref_k4_8)) + (cMPC_R8 * (rMPC_U_k4_8 - rMPC_URef8) * (rMPC_U_k4_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k4_8 - rMPC_U_k3_8) * (rMPC_U_k4_8 - rMPC_U_k3_8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k5_1 - rMPC_Xref_k5_1) * (rMPC_X_k5_1 - rMPC_Xref_k5_1)) + (cMPC_R1 * (rMPC_U_k5_1 - rMPC_URef1) * (rMPC_U_k5_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k5_1 - rMPC_U_k4_1) * (rMPC_U_k5_1 - rMPC_U_k4_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k5_2 - rMPC_Xref_k5_2) * (rMPC_X_k5_2 - rMPC_Xref_k5_2)) + (cMPC_R2 * (rMPC_U_k5_2 - rMPC_URef2) * (rMPC_U_k5_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k5_2 - rMPC_U_k4_2) * (rMPC_U_k5_2 - rMPC_U_k4_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k5_3 - rMPC_Xref_k5_3) * (rMPC_X_k5_3 - rMPC_Xref_k5_3)) + (cMPC_R3 * (rMPC_U_k5_3 - rMPC_URef3) * (rMPC_U_k5_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k5_3 - rMPC_U_k4_3) * (rMPC_U_k5_3 - rMPC_U_k4_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k5_4 - rMPC_Xref_k5_4) * (rMPC_X_k5_4 - rMPC_Xref_k5_4)) + (cMPC_R4 * (rMPC_U_k5_4 - rMPC_URef4) * (rMPC_U_k5_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k5_4 - rMPC_U_k4_4) * (rMPC_U_k5_4 - rMPC_U_k4_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k5_5 - rMPC_Xref_k5_5) * (rMPC_X_k5_5 - rMPC_Xref_k5_5)) + (cMPC_R5 * (rMPC_U_k5_5 - rMPC_URef5) * (rMPC_U_k5_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k5_5 - rMPC_U_k4_5) * (rMPC_U_k5_5 - rMPC_U_k4_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k5_6 - rMPC_Xref_k5_6) * (rMPC_X_k5_6 - rMPC_Xref_k5_6)) + (cMPC_R6 * (rMPC_U_k5_6 - rMPC_URef6) * (rMPC_U_k5_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k5_6 - rMPC_U_k4_6) * (rMPC_U_k5_6 - rMPC_U_k4_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k5_7 - rMPC_Xref_k5_7) * (rMPC_X_k5_7 - rMPC_Xref_k5_7)) + (cMPC_R7 * (rMPC_U_k5_7 - rMPC_URef7) * (rMPC_U_k5_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k5_7 - rMPC_U_k4_7) * (rMPC_U_k5_7 - rMPC_U_k4_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k5_8 - rMPC_Xref_k5_8) * (rMPC_X_k5_8 - rMPC_Xref_k5_8)) + (cMPC_R8 * (rMPC_U_k5_8 - rMPC_URef8) * (rMPC_U_k5_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k5_8 - rMPC_U_k4_8) * (rMPC_U_k5_8 - rMPC_U_k4_8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k6_1 - rMPC_Xref_k6_1) * (rMPC_X_k6_1 - rMPC_Xref_k6_1)) + (cMPC_R1 * (rMPC_U_k6_1 - rMPC_URef1) * (rMPC_U_k6_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k6_1 - rMPC_U_k5_1) * (rMPC_U_k6_1 - rMPC_U_k5_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k6_2 - rMPC_Xref_k6_2) * (rMPC_X_k6_2 - rMPC_Xref_k6_2)) + (cMPC_R2 * (rMPC_U_k6_2 - rMPC_URef2) * (rMPC_U_k6_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k6_2 - rMPC_U_k5_2) * (rMPC_U_k6_2 - rMPC_U_k5_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k6_3 - rMPC_Xref_k6_3) * (rMPC_X_k6_3 - rMPC_Xref_k6_3)) + (cMPC_R3 * (rMPC_U_k6_3 - rMPC_URef3) * (rMPC_U_k6_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k6_3 - rMPC_U_k5_3) * (rMPC_U_k6_3 - rMPC_U_k5_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k6_4 - rMPC_Xref_k6_4) * (rMPC_X_k6_4 - rMPC_Xref_k6_4)) + (cMPC_R4 * (rMPC_U_k6_4 - rMPC_URef4) * (rMPC_U_k6_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k6_4 - rMPC_U_k5_4) * (rMPC_U_k6_4 - rMPC_U_k5_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k6_5 - rMPC_Xref_k6_5) * (rMPC_X_k6_5 - rMPC_Xref_k6_5)) + (cMPC_R5 * (rMPC_U_k6_5 - rMPC_URef5) * (rMPC_U_k6_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k6_5 - rMPC_U_k5_5) * (rMPC_U_k6_5 - rMPC_U_k5_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k6_6 - rMPC_Xref_k6_6) * (rMPC_X_k6_6 - rMPC_Xref_k6_6)) + (cMPC_R6 * (rMPC_U_k6_6 - rMPC_URef6) * (rMPC_U_k6_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k6_6 - rMPC_U_k5_6) * (rMPC_U_k6_6 - rMPC_U_k5_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k6_7 - rMPC_Xref_k6_7) * (rMPC_X_k6_7 - rMPC_Xref_k6_7)) + (cMPC_R7 * (rMPC_U_k6_7 - rMPC_URef7) * (rMPC_U_k6_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k6_7 - rMPC_U_k5_7) * (rMPC_U_k6_7 - rMPC_U_k5_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k6_8 - rMPC_Xref_k6_8) * (rMPC_X_k6_8 - rMPC_Xref_k6_8)) + (cMPC_R8 * (rMPC_U_k6_8 - rMPC_URef8) * (rMPC_U_k6_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k6_8 - rMPC_U_k5_8) * (rMPC_U_k6_8 - rMPC_U_k5_8));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q1 * (rMPC_X_k7_1 - rMPC_Xref_k7_1) * (rMPC_X_k7_1 - rMPC_Xref_k7_1)) + (cMPC_R1 * (rMPC_U_k7_1 - rMPC_URef1) * (rMPC_U_k7_1 - rMPC_URef1));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S1 * (rMPC_U_k7_1 - rMPC_U_k6_1) * (rMPC_U_k7_1 - rMPC_U_k6_1));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q2 * (rMPC_X_k7_2 - rMPC_Xref_k7_2) * (rMPC_X_k7_2 - rMPC_Xref_k7_2)) + (cMPC_R2 * (rMPC_U_k7_2 - rMPC_URef2) * (rMPC_U_k7_2 - rMPC_URef2));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S2 * (rMPC_U_k7_2 - rMPC_U_k6_2) * (rMPC_U_k7_2 - rMPC_U_k6_2));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q3 * (rMPC_X_k7_3 - rMPC_Xref_k7_3) * (rMPC_X_k7_3 - rMPC_Xref_k7_3)) + (cMPC_R3 * (rMPC_U_k7_3 - rMPC_URef3) * (rMPC_U_k7_3 - rMPC_URef3));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S3 * (rMPC_U_k7_3 - rMPC_U_k6_3) * (rMPC_U_k7_3 - rMPC_U_k6_3));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q4 * (rMPC_X_k7_4 - rMPC_Xref_k7_4) * (rMPC_X_k7_4 - rMPC_Xref_k7_4)) + (cMPC_R4 * (rMPC_U_k7_4 - rMPC_URef4) * (rMPC_U_k7_4 - rMPC_URef4));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S4 * (rMPC_U_k7_4 - rMPC_U_k6_4) * (rMPC_U_k7_4 - rMPC_U_k6_4));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q5 * (rMPC_X_k7_5 - rMPC_Xref_k7_5) * (rMPC_X_k7_5 - rMPC_Xref_k7_5)) + (cMPC_R5 * (rMPC_U_k7_5 - rMPC_URef5) * (rMPC_U_k7_5 - rMPC_URef5));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S5 * (rMPC_U_k7_5 - rMPC_U_k6_5) * (rMPC_U_k7_5 - rMPC_U_k6_5));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q6 * (rMPC_X_k7_6 - rMPC_Xref_k7_6) * (rMPC_X_k7_6 - rMPC_Xref_k7_6)) + (cMPC_R6 * (rMPC_U_k7_6 - rMPC_URef6) * (rMPC_U_k7_6 - rMPC_URef6));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S6 * (rMPC_U_k7_6 - rMPC_U_k6_6) * (rMPC_U_k7_6 - rMPC_U_k6_6));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q7 * (rMPC_X_k7_7 - rMPC_Xref_k7_7) * (rMPC_X_k7_7 - rMPC_Xref_k7_7)) + (cMPC_R7 * (rMPC_U_k7_7 - rMPC_URef7) * (rMPC_U_k7_7 - rMPC_URef7));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S7 * (rMPC_U_k7_7 - rMPC_U_k6_7) * (rMPC_U_k7_7 - rMPC_U_k6_7));
rMPC_CostStage := rMPC_CostStage + (cMPC_Q8 * (rMPC_X_k7_8 - rMPC_Xref_k7_8) * (rMPC_X_k7_8 - rMPC_Xref_k7_8)) + (cMPC_R8 * (rMPC_U_k7_8 - rMPC_URef8) * (rMPC_U_k7_8 - rMPC_URef8));
rMPC_CostSlew := rMPC_CostSlew + (cMPC_S8 * (rMPC_U_k7_8 - rMPC_U_k6_8) * (rMPC_U_k7_8 - rMPC_U_k6_8));
rMPC_CostTerm := 0.0;
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P1 * (rMPC_X_k8_1 - rMPC_Xref_k8_1) * (rMPC_X_k8_1 - rMPC_Xref_k8_1));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P2 * (rMPC_X_k8_2 - rMPC_Xref_k8_2) * (rMPC_X_k8_2 - rMPC_Xref_k8_2));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P3 * (rMPC_X_k8_3 - rMPC_Xref_k8_3) * (rMPC_X_k8_3 - rMPC_Xref_k8_3));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P4 * (rMPC_X_k8_4 - rMPC_Xref_k8_4) * (rMPC_X_k8_4 - rMPC_Xref_k8_4));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P5 * (rMPC_X_k8_5 - rMPC_Xref_k8_5) * (rMPC_X_k8_5 - rMPC_Xref_k8_5));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P6 * (rMPC_X_k8_6 - rMPC_Xref_k8_6) * (rMPC_X_k8_6 - rMPC_Xref_k8_6));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P7 * (rMPC_X_k8_7 - rMPC_Xref_k8_7) * (rMPC_X_k8_7 - rMPC_Xref_k8_7));
rMPC_CostTerm := rMPC_CostTerm + (cMPC_P8 * (rMPC_X_k8_8 - rMPC_Xref_k8_8) * (rMPC_X_k8_8 - rMPC_Xref_k8_8));
rMPCOptimalCost := rMPC_CostStage + rMPC_CostSlew + rMPC_CostTerm;
rMPC_GradNorm := SQRT((rMPC_G_k0_1 * rMPC_G_k0_1) + (rMPC_G_k0_2 * rMPC_G_k0_2) + (rMPC_G_k0_3 * rMPC_G_k0_3) + (rMPC_G_k0_4 * rMPC_G_k0_4) + (rMPC_G_k0_5 * rMPC_G_k0_5) + (rMPC_G_k0_6 * rMPC_G_k0_6) + (rMPC_G_k0_7 * rMPC_G_k0_7) + (rMPC_G_k0_8 * rMPC_G_k0_8));

(* ============================================================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC OMAC PACKML FINITE STATE MACHINE & 5-STATION DIE SEQUENCER                   *)
(* ============================================================================================================ *)
(* Track dwell time inside active PackML state [ms] *)
IF iPackMLState <> iPackMLPrevState THEN
    rPackMLStateDwell_ms := 0.0;
    iPackMLPrevState := iPackMLState;
ELSE
    rPackMLStateDwell_ms := rPackMLStateDwell_ms + rCycleTime_ms;
END_IF;

(* Mode arbitration: allow mode change only in STOPPED (2), IDLE (4), or COMPLETE (17) *)
IF (iPackMLState = 2) OR (iPackMLState = 4) OR (iPackMLState = 17) THEN
    IF (iSelectedMode >= 1) AND (iSelectedMode <= 5) THEN
        iPackMLMode := iSelectedMode;
    ELSE
        iPackMLMode := 1;
    END_IF;
END_IF;

(* Global PackML Safety & Critical Alarm Abort Override *)
IF (NOT bSafetyPermissiveOK) OR bCmdAbort OR bCriticalTripAlarm OR bTMR_CriticalLoss THEN
    IF (iPackMLState <> 8) AND (iPackMLState <> 9) THEN
        iPackMLState := 8; (* ABORTING *)
        rAbortBrakeTime_ms := 0.0;
        iSubPhaseStep := 800;
    END_IF;
END_IF;

(* 17-State PackML Deterministic Execution Engine *)
CASE iPackMLState OF
    0: (* UNDEFINED -> Auto-transition to STOPPED *)
        iSubPhaseStep := 0;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        iPackMLState := 2;

    1: (* CLEARING: Verify safety relays reset, purge hydraulic overload, retract ram wedges *)
        iSubPhaseStep := 10;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        IF bSafetyPermissiveOK AND (NOT bCriticalTripAlarm) AND (rPackMLStateDwell_ms >= 250.0) THEN
            iPackMLState := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED: Servo drives disabled, dual safety valves de-energized, wedges engaged if idle *)
        iSubPhaseStep := 20;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        bStopAtTDCRequested := FALSE;
        bSingleStrokeActive := FALSE;
        IF bCmdReset AND bSafetyPermissiveOK AND (NOT bCriticalTripAlarm) THEN
            rPreChargeDwell_ms := 0.0;
            iPackMLState := 15; (* RESETTING *)
        END_IF;

    15: (* RESETTING: Precharge regenerative DC-bus, pressurize hydraulic clamp & cushion N2 *)
        iSubPhaseStep := 150;
        bCycleRunning := FALSE;
        rPreChargeDwell_ms := rPreChargeDwell_ms + rCycleTime_ms;
        IF (rMainServoDCBus_V >= 620.0) AND (rVotedHydSysPress_bar >= 190.0) AND (rGearboxLubePress_bar >= 3.2) AND (rPackMLStateDwell_ms >= 400.0) THEN
            IF bAtTopDeadCenter OR (iPackMLMode = 3) OR (iPackMLMode = 5) THEN
                iPackMLState := 4; (* IDLE *)
            ELSE
                iSubPhaseStep := 155; (* Wait for manual TDC homing *)
                IF bCmdInchingForward THEN
                    iPackMLState := 4;
                END_IF;
            END_IF;
        END_IF;
        IF bCmdStopCycle THEN
            iPackMLState := 7; (* STOPPING *)
        END_IF;

    4: (* IDLE: Press pressurized, safety healthy, ready to accept START or INCHING *)
        iSubPhaseStep := 40;
        bReadyForAuto := bSafetyPermissiveOK AND (NOT bCriticalTripAlarm) AND bAtTopDeadCenter;
        bCycleRunning := FALSE;
        IF bCmdStopCycle THEN
            iPackMLState := 7; (* STOPPING *)
        ELSIF (iPackMLMode = 1) AND bCmdStartAuto AND bReadyForAuto THEN
            iPackMLState := 3; (* STARTING *)
        ELSIF (iPackMLMode = 2) AND bCmdSingleStroke AND bReadyForAuto THEN
            bSingleStrokeActive := TRUE;
            bSingleStrokeDone := FALSE;
            iPackMLState := 3; (* STARTING *)
        ELSIF (iPackMLMode = 3) AND (bCmdInchingForward OR bCmdInchingReverse) AND bSafetyPermissiveOK THEN
            iPackMLState := 3; (* STARTING into SLS Inching *)
        ELSIF (iPackMLMode = 4) AND bCmdStartAuto AND bReadyForAuto THEN
            iPackMLState := 3; (* STARTING into Pendulum Tryout *)
        ELSIF (iPackMLMode = 5) AND bCmdDieChangeMode AND bSafetyPermissiveOK THEN
            rDieChangeTimer_ms := 0.0;
            iPackMLState := 3; (* STARTING into Auto Die Change *)
        END_IF;

    3: (* STARTING: Release ram locking wedges, energize dual safety valves, sync transfer home *)
        iSubPhaseStep := 300;
        bReadyForAuto := TRUE;
        bCycleRunning := FALSE;
        IF bCmdStopCycle THEN
            iPackMLState := 7; (* STOPPING *)
        ELSIF bWedgeLockRetract_ChA AND bWedgeLockRetract_ChB AND bDualValveFbk_ChA AND bDualValveFbk_ChB AND (rPackMLStateDwell_ms >= 120.0) THEN
            iPackMLState := 6; (* EXECUTE *)
            iSubPhaseStep := 600;
        END_IF;

    6: (* EXECUTE: Active Production Forming & Synchronized 5-Station Transfer Cycling *)
        bReadyForAuto := FALSE;
        bCycleRunning := TRUE;
        (* Check PackML transition requests *)
        IF bCmdStopCycle THEN
            bStopAtTDCRequested := TRUE;
            IF bAtTopDeadCenter THEN
                iPackMLState := 7; (* STOPPING *)
            END_IF;
        ELSIF bCmdHold THEN
            iPackMLState := 10; (* HOLDING *)
        ELSIF bCmdSuspend THEN
            iPackMLState := 13; (* SUSPENDING *)
        END_IF;

        (* Mode-Specific Sub-Phase Execution inside EXECUTE *)
        CASE iPackMLMode OF
            1: (* AUTO CONTINUOUS PRODUCTION *)
                IF (rVotedCrankAngle_deg >= 0.0) AND (rVotedCrankAngle_deg < 115.0) THEN
                    iSubPhaseStep := 610; (* Downstroke Approach & Transfer Return *)
                ELSIF (rVotedCrankAngle_deg >= 115.0) AND (rVotedCrankAngle_deg < 175.0) THEN
                    iSubPhaseStep := 620; (* Die Cushion Contact & Deep-Draw Forming *)
                ELSIF (rVotedCrankAngle_deg >= 175.0) AND (rVotedCrankAngle_deg <= 185.0) THEN
                    iSubPhaseStep := 630; (* BDC Dwell / Coining / 4-Corner Tonnage Verification *)
                ELSIF (rVotedCrankAngle_deg > 185.0) AND (rVotedCrankAngle_deg < 235.0) THEN
                    iSubPhaseStep := 640; (* Upstroke Stripping & Cushion Delayed Recovery *)
                ELSE
                    iSubPhaseStep := 650; (* Transfer Safe Window: 3D Clamp-Lift-Advance-Place *)
                END_IF;
                (* 5-Station Die Part Tracking Shift Register *)
                IF (rVotedCrankAngle_deg >= 235.0) AND (rVotedCrankAngle_deg < 275.0) THEN
                    iTransferCyclePhase := 2; (* Pick & Clamp *)
                ELSIF (rVotedCrankAngle_deg >= 275.0) OR (rVotedCrankAngle_deg < 25.0) THEN
                    iTransferCyclePhase := 3; (* Lift & Advance Pitch *)
                ELSIF (rVotedCrankAngle_deg >= 25.0) AND (rVotedCrankAngle_deg < 65.0) THEN
                    iTransferCyclePhase := 4; (* Place & Release *)
                ELSIF (rVotedCrankAngle_deg >= 65.0) AND (rVotedCrankAngle_deg <= 115.0) THEN
                    iTransferCyclePhase := 1; (* Return Empty *)
                ELSE
                    iTransferCyclePhase := 0; (* Parked Safe During Draw *)
                END_IF;
                (* Verify Station 1..5 Part Occupancy at Crank 105 [deg] Prior to Die Closure *)
                IF (rVotedCrankAngle_deg >= 102.0) AND (rVotedCrankAngle_deg <= 108.0) THEN
                    bStn1_MissingPartFault := bStn1_PartTracked AND (NOT bStn1PartPresent);
                    bStn2_MissingPartFault := bStn2_PartTracked AND (NOT bStn2PartPresent);
                    bStn3_MissingPartFault := bStn3_PartTracked AND (NOT bStn3PartPresent);
                    bStn4_MissingPartFault := bStn4_PartTracked AND (NOT bStn4PartPresent);
                    bStn5_MissingPartFault := bStn5_PartTracked AND (NOT bStn5PartPresent);
                    bTransferPartConfirmed := (NOT bStn1_MissingPartFault) AND (NOT bStn2_MissingPartFault) AND (NOT bStn3_MissingPartFault) AND (NOT bStn4_MissingPartFault) AND (NOT bStn5_MissingPartFault);
                    IF NOT bTransferPartConfirmed THEN
                        iPackMLState := 10; (* Auto-HOLD on part loss before die crush *)
                    END_IF;
                END_IF;
                IF bStrokeWrapPulse THEN
                    bStn5_PartTracked := bStn4_PartTracked;
                    bStn4_PartTracked := bStn3_PartTracked;
                    bStn3_PartTracked := bStn2_PartTracked;
                    bStn2_PartTracked := bStn1_PartTracked;
                    bStn1_PartTracked := bStn1PartPresent;
                END_IF;

            2: (* SINGLE-STROKE TRYOUT *)
                iSubPhaseStep := 660;
                IF bStrokeWrapPulse AND bSingleStrokeActive THEN
                    bSingleStrokeDone := TRUE;
                    bSingleStrokeActive := FALSE;
                    iPackMLState := 16; (* COMPLETING *)
                END_IF;

            3: (* MANUAL SETUP INCHING <= 10 spm *)
                iSubPhaseStep := 670;
                IF (NOT bCmdInchingForward) AND (NOT bCmdInchingReverse) THEN
                    iPackMLState := 10; (* HOLDING when inch pushbutton released *)
                END_IF;

            4: (* PENDULUM DIE-TRYOUT OSCILLATION 120..240 deg *)
                iSubPhaseStep := 680;
                IF rVotedCrankAngle_deg >= 238.0 THEN
                    bPendulumReversing := TRUE;
                ELSIF rVotedCrankAngle_deg <= 122.0 THEN
                    bPendulumReversing := FALSE;
                END_IF;

            5: (* AUTOMATED QUICK DIE CHANGE - QDC *)
                rDieChangeTimer_ms := rDieChangeTimer_ms + rCycleTime_ms;
                IF rDieChangeTimer_ms < 2000.0 THEN
                    iSubPhaseStep := 691; (* Unclamp upper/lower hydraulic die clamps *)
                ELSIF rDieChangeTimer_ms < 5000.0 THEN
                    iSubPhaseStep := 692; (* Park transfer rails outward & lift bolster lifters *)
                ELSIF rDieChangeTimer_ms < 8000.0 THEN
                    iSubPhaseStep := 693; (* Roll out moving bolster & index new die recipe *)
                ELSE
                    iSubPhaseStep := 694; (* Re-clamp bolster & complete die change *)
                    IF bBolsterClamped_ChA AND bBolsterClamped_ChB THEN
                        iPackMLState := 16; (* COMPLETING *)
                    END_IF;
                END_IF;
        END_CASE;

    16: (* COMPLETING: Decelerate smoothly to TDC 0.0 deg & park transfer rails *)
        iSubPhaseStep := 160;
        bCycleRunning := FALSE;
        IF bAtTopDeadCenter AND (ABS(rSlideVel_mm_s) < 5.0) THEN
            iPackMLState := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE: Batch or Single Stroke Finished cleanly at TDC *)
        iSubPhaseStep := 170;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        IF bCmdReset THEN
            iPackMLState := 15; (* RESETTING *)
        ELSIF bCmdStopCycle THEN
            iPackMLState := 7; (* STOPPING *)
        END_IF;

    10: (* HOLDING: Controlled deceleration to safe dwell angle & maintain cushion pressure *)
        iSubPhaseStep := 100;
        bCycleRunning := FALSE;
        IF ABS(rSlideVel_mm_s) <= 2.5 THEN
            iPackMLState := 11; (* HELD *)
        END_IF;

    11: (* HELD: Slide held motionless by servo zero-speed torque + holding brake *)
        iSubPhaseStep := 110;
        bCycleRunning := FALSE;
        IF bCmdStopCycle THEN
            iPackMLState := 7; (* STOPPING *)
        ELSIF bCmdUnhold AND bSafetyPermissiveOK AND (NOT bCriticalTripAlarm) THEN
            iPackMLState := 12; (* UNHOLDING *)
        ELSIF (iPackMLMode = 3) AND (bCmdInchingForward OR bCmdInchingReverse) AND bSafetyPermissiveOK THEN
            iPackMLState := 12; (* UNHOLDING back into Inching *)
        END_IF;

    12: (* UNHOLDING: Re-synchronize electronic cam phase & transfer rail offsets *)
        iSubPhaseStep := 120;
        IF bDualValveFbk_ChA AND bDualValveFbk_ChB AND (rTransSyncErrorMax_mm < 0.05) AND (rPackMLStateDwell_ms >= 80.0) THEN
            iPackMLState := 6; (* EXECUTE *)
        END_IF;

    13: (* SUSPENDING: Upstream coil/destacker starvation — park cleanly at TDC *)
        iSubPhaseStep := 130;
        bCycleRunning := FALSE;
        IF bAtTopDeadCenter AND (ABS(rSlideVel_mm_s) < 5.0) THEN
            iPackMLState := 5; (* SUSPENDED *)
        END_IF;

    5: (* SUSPENDED: Waiting at TDC with DC-bus & hydraulics warm for upstream blank *)
        iSubPhaseStep := 50;
        bCycleRunning := FALSE;
        IF bCmdStopCycle THEN
            iPackMLState := 7; (* STOPPING *)
        ELSIF bCmdUnsuspend AND bSafetyPermissiveOK THEN
            iPackMLState := 14; (* UNSUSPENDING *)
        END_IF;

    14: (* UNSUSPENDING: Ramp main eccentric cam back up to target stroke rate *)
        iSubPhaseStep := 140;
        IF rPackMLStateDwell_ms >= 100.0 THEN
            iPackMLState := 6; (* EXECUTE *)
        END_IF;

    7: (* STOPPING: Controlled TDC return & mechanical wedge block engagement *)
        iSubPhaseStep := 700;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        rStoppingCoastTime_ms := rStoppingCoastTime_ms + rCycleTime_ms;
        IF (ABS(rSlideVel_mm_s) <= 2.0) AND (bAtTopDeadCenter OR (rStoppingCoastTime_ms >= 1500.0)) THEN
            rStoppingCoastTime_ms := 0.0;
            iPackMLState := 2; (* STOPPED *)
        END_IF;

    8: (* ABORTING: Category 1/0 Dynamic Brake Stop + STO + Dual Safety Valve Dump *)
        iSubPhaseStep := 800;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        rAbortBrakeTime_ms := rAbortBrakeTime_ms + rCycleTime_ms;
        IF (ABS(rSlideVel_mm_s) <= 1.0) OR (rAbortBrakeTime_ms >= 250.0) THEN
            iPackMLState := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED: Latched safe state — requires Safety Reset + PackML CLEAR *)
        iSubPhaseStep := 900;
        bReadyForAuto := FALSE;
        bCycleRunning := FALSE;
        IF bCmdClear AND bSafetyPermissiveOK AND (NOT bCriticalTripAlarm) AND (NOT bSafetyTripLatched) THEN
            iPackMLState := 1; (* CLEARING *)
        END_IF;
END_CASE;

(* --- 4.2 ACTUATOR COMMAND ARBITRATION & BUMPLESS OUTPUT MAPPING --- *)
IF (iPackMLState = 6) AND bSafetyPermissiveOK THEN
    IF iPackMLMode = 3 THEN (* Inching Mode: Enforce SLS <= 10 spm *)
        IF bCmdInchingForward THEN
            rCmdMainServoSpeed_deg_s := 36.0; (* 6 spm *)
            rCmdMainServoTorque_Pct := LIMIT(-65.0, rMPC_U_k0_1 * 0.55, 65.0);
        ELSIF bCmdInchingReverse THEN
            rCmdMainServoSpeed_deg_s := -36.0;
            rCmdMainServoTorque_Pct := LIMIT(-65.0, rMPC_U_k0_1 * 0.55, 65.0);
        ELSE
            rCmdMainServoSpeed_deg_s := 0.0;
            rCmdMainServoTorque_Pct := 0.0;
        END_IF;
    ELSIF iPackMLMode = 4 THEN (* Pendulum Tryout Mode *)
        IF bPendulumReversing THEN
            rCmdMainServoSpeed_deg_s := -(rTargetStrokeRate_spm * 4.5);
        ELSE
            rCmdMainServoSpeed_deg_s := rTargetStrokeRate_spm * 4.5;
        END_IF;
        rCmdMainServoTorque_Pct := LIMIT(-120.0, rMPC_U_k0_1, 120.0);
    ELSIF iPackMLMode = 5 THEN (* Die Change Mode *)
        rCmdMainServoSpeed_deg_s := 0.0;
        rCmdMainServoTorque_Pct := 0.0;
    ELSE (* Continuous Auto or Single Stroke: Full MPC Optimal Control *)
        rCmdMainServoSpeed_deg_s := LIMIT(0.0, rTargetStrokeRate_spm * 6.0, 270.0);
        rCmdMainServoTorque_Pct := LIMIT(-120.0, rMPC_U_k0_1, 120.0);
    END_IF;
    rCmdCushionValve_Pct := LIMIT(-100.0, rMPC_U_k0_2, 100.0);
    rCmdTransferXVel_mm_s := LIMIT(-3500.0, rMPC_U_k0_3 * 35.0, 3500.0);
    rCmdTransferYPos_mm := LIMIT(0.0, rCamRefTransY_mm + (rMPC_U_k0_4 * 0.25), 250.0);
    rCmdTransferZVel_mm_s := LIMIT(-2200.0, rMPC_U_k0_5 * 22.0, 2200.0);
    rCmdDieLubeDuty_Pct := LIMIT(0.0, rMPC_U_k0_6, 100.0);
    rCmdCrownCoolValve_Pct := LIMIT(0.0, rMPC_U_k0_7, 100.0);
    rCmdCounterbalTrim_bar := LIMIT(4.0, rMPC_U_k0_8, 8.5);
ELSIF (iPackMLState = 7) OR (iPackMLState = 13) OR (iPackMLState = 16) THEN
    (* Controlled Ramp to TDC *)
    rCmdMainServoSpeed_deg_s := LIMIT(0.0, (360.0 - rVotedCrankAngle_deg) * 1.8, 90.0);
    rCmdMainServoTorque_Pct := LIMIT(-80.0, rMPC_U_k0_1 * 0.60, 80.0);
    rCmdCushionValve_Pct := 0.0;
    rCmdTransferXVel_mm_s := 0.0;
    rCmdTransferZVel_mm_s := 0.0;
    rCmdDieLubeDuty_Pct := 0.0;
ELSE
    (* Safe Zero-Motion Hold or Aborted Dump *)
    rCmdMainServoSpeed_deg_s := 0.0;
    rCmdMainServoTorque_Pct := 0.0;
    rCmdCushionValve_Pct := 0.0;
    rCmdTransferXVel_mm_s := 0.0;
    rCmdTransferYPos_mm := rTransYPos_mm;
    rCmdTransferZVel_mm_s := 0.0;
    rCmdDieLubeDuty_Pct := 0.0;
    rCmdCrownCoolValve_Pct := LIMIT(0.0, (rCrownTemp_degC - 26.0) * 6.5, 100.0);
    rCmdCounterbalTrim_bar := 6.20;
END_IF;

(* Store applied control vector u_prev[1..8] for next scan observer & MPC slew limit *)
rObs_uPrev1 := rCmdMainServoTorque_Pct;
rObs_uPrev2 := rCmdCushionValve_Pct;
rObs_uPrev3 := rCmdTransferXVel_mm_s * 0.02857;
rObs_uPrev4 := (rCmdTransferYPos_mm - rTransYPos_mm) * 1.0;
rObs_uPrev5 := rCmdTransferZVel_mm_s * 0.04545;
rObs_uPrev6 := rCmdDieLubeDuty_Pct;
rObs_uPrev7 := rCmdCrownCoolValve_Pct;
rObs_uPrev8 := rCmdCounterbalTrim_bar;

(* ============================================================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & FIRST-OUT CAPTURE      *)
(* ============================================================================================================ *)
iActiveAlarmCount := 0;
iHighestActivePrio := 99;
bCriticalTripAlarm := FALSE;

IF bCmdReset OR bAckAllAlarms THEN
    IF iActiveAlarmCount = 0 THEN
        iFirstOutAlarmID := 0;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 01 [ID=101, Prio=1]: Total 4-corner forming tonnage exceeds 102 pct rated 25000 kN [kN] --- *)
bALM_TOTAL_TONNAGE_HH_Suppressed := FALSE;
IF rTotalTonnage_kN >= 25500.0000 THEN
    bALM_TOTAL_TONNAGE_HH_Raw := TRUE;
ELSIF rTotalTonnage_kN <= 25150.0000 THEN
    bALM_TOTAL_TONNAGE_HH_Raw := FALSE;
END_IF;
IF bALM_TOTAL_TONNAGE_HH_Raw AND (NOT bALM_TOTAL_TONNAGE_HH_Suppressed) THEN
    rALM_TOTAL_TONNAGE_HH_OffTimer_ms := 0.0;
    IF rALM_TOTAL_TONNAGE_HH_OnTimer_ms < 8.00 THEN
        rALM_TOTAL_TONNAGE_HH_OnTimer_ms := rALM_TOTAL_TONNAGE_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_TOTAL_TONNAGE_HH_Active THEN
            bALM_TOTAL_TONNAGE_HH_Active := TRUE;
            bALM_TOTAL_TONNAGE_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 101;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_TOTAL_TONNAGE_HH_OnTimer_ms := 0.0;
    IF bALM_TOTAL_TONNAGE_HH_Active THEN
        IF rALM_TOTAL_TONNAGE_HH_OffTimer_ms < 100.0 THEN
            rALM_TOTAL_TONNAGE_HH_OffTimer_ms := rALM_TOTAL_TONNAGE_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_TOTAL_TONNAGE_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_TOTAL_TONNAGE_HH_Active) THEN
    bALM_TOTAL_TONNAGE_HH_Unack := FALSE;
END_IF;
IF bALM_TOTAL_TONNAGE_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 02 [ID=102, Prio=2]: Total 4-corner forming tonnage high warning (> 24000 kN) [kN] --- *)
bALM_TOTAL_TONNAGE_H_Suppressed := FALSE;
IF rTotalTonnage_kN >= 24000.0000 THEN
    bALM_TOTAL_TONNAGE_H_Raw := TRUE;
ELSIF rTotalTonnage_kN <= 23700.0000 THEN
    bALM_TOTAL_TONNAGE_H_Raw := FALSE;
END_IF;
IF bALM_TOTAL_TONNAGE_H_Raw AND (NOT bALM_TOTAL_TONNAGE_H_Suppressed) THEN
    rALM_TOTAL_TONNAGE_H_OffTimer_ms := 0.0;
    IF rALM_TOTAL_TONNAGE_H_OnTimer_ms < 20.00 THEN
        rALM_TOTAL_TONNAGE_H_OnTimer_ms := rALM_TOTAL_TONNAGE_H_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_TOTAL_TONNAGE_H_Active THEN
            bALM_TOTAL_TONNAGE_H_Active := TRUE;
            bALM_TOTAL_TONNAGE_H_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 102;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_TOTAL_TONNAGE_H_OnTimer_ms := 0.0;
    IF bALM_TOTAL_TONNAGE_H_Active THEN
        IF rALM_TOTAL_TONNAGE_H_OffTimer_ms < 100.0 THEN
            rALM_TOTAL_TONNAGE_H_OffTimer_ms := rALM_TOTAL_TONNAGE_H_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_TOTAL_TONNAGE_H_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_TOTAL_TONNAGE_H_Active) THEN
    bALM_TOTAL_TONNAGE_H_Unack := FALSE;
END_IF;
IF bALM_TOTAL_TONNAGE_H_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 03 [ID=103, Prio=1]: Front-Left upright corner overload (> 7500 kN) [kN] --- *)
bALM_CORNER_FL_HH_Suppressed := FALSE;
IF rCornerLoadFL_kN >= 7500.0000 THEN
    bALM_CORNER_FL_HH_Raw := TRUE;
ELSIF rCornerLoadFL_kN <= 7350.0000 THEN
    bALM_CORNER_FL_HH_Raw := FALSE;
END_IF;
IF bALM_CORNER_FL_HH_Raw AND (NOT bALM_CORNER_FL_HH_Suppressed) THEN
    rALM_CORNER_FL_HH_OffTimer_ms := 0.0;
    IF rALM_CORNER_FL_HH_OnTimer_ms < 8.00 THEN
        rALM_CORNER_FL_HH_OnTimer_ms := rALM_CORNER_FL_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CORNER_FL_HH_Active THEN
            bALM_CORNER_FL_HH_Active := TRUE;
            bALM_CORNER_FL_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 103;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CORNER_FL_HH_OnTimer_ms := 0.0;
    IF bALM_CORNER_FL_HH_Active THEN
        IF rALM_CORNER_FL_HH_OffTimer_ms < 100.0 THEN
            rALM_CORNER_FL_HH_OffTimer_ms := rALM_CORNER_FL_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CORNER_FL_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CORNER_FL_HH_Active) THEN
    bALM_CORNER_FL_HH_Unack := FALSE;
END_IF;
IF bALM_CORNER_FL_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 04 [ID=104, Prio=1]: Front-Right upright corner overload (> 7500 kN) [kN] --- *)
bALM_CORNER_FR_HH_Suppressed := FALSE;
IF rCornerLoadFR_kN >= 7500.0000 THEN
    bALM_CORNER_FR_HH_Raw := TRUE;
ELSIF rCornerLoadFR_kN <= 7350.0000 THEN
    bALM_CORNER_FR_HH_Raw := FALSE;
END_IF;
IF bALM_CORNER_FR_HH_Raw AND (NOT bALM_CORNER_FR_HH_Suppressed) THEN
    rALM_CORNER_FR_HH_OffTimer_ms := 0.0;
    IF rALM_CORNER_FR_HH_OnTimer_ms < 8.00 THEN
        rALM_CORNER_FR_HH_OnTimer_ms := rALM_CORNER_FR_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CORNER_FR_HH_Active THEN
            bALM_CORNER_FR_HH_Active := TRUE;
            bALM_CORNER_FR_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 104;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CORNER_FR_HH_OnTimer_ms := 0.0;
    IF bALM_CORNER_FR_HH_Active THEN
        IF rALM_CORNER_FR_HH_OffTimer_ms < 100.0 THEN
            rALM_CORNER_FR_HH_OffTimer_ms := rALM_CORNER_FR_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CORNER_FR_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CORNER_FR_HH_Active) THEN
    bALM_CORNER_FR_HH_Unack := FALSE;
END_IF;
IF bALM_CORNER_FR_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 05 [ID=105, Prio=1]: Rear-Left upright corner overload (> 7500 kN) [kN] --- *)
bALM_CORNER_RL_HH_Suppressed := FALSE;
IF rCornerLoadRL_kN >= 7500.0000 THEN
    bALM_CORNER_RL_HH_Raw := TRUE;
ELSIF rCornerLoadRL_kN <= 7350.0000 THEN
    bALM_CORNER_RL_HH_Raw := FALSE;
END_IF;
IF bALM_CORNER_RL_HH_Raw AND (NOT bALM_CORNER_RL_HH_Suppressed) THEN
    rALM_CORNER_RL_HH_OffTimer_ms := 0.0;
    IF rALM_CORNER_RL_HH_OnTimer_ms < 8.00 THEN
        rALM_CORNER_RL_HH_OnTimer_ms := rALM_CORNER_RL_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CORNER_RL_HH_Active THEN
            bALM_CORNER_RL_HH_Active := TRUE;
            bALM_CORNER_RL_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 105;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CORNER_RL_HH_OnTimer_ms := 0.0;
    IF bALM_CORNER_RL_HH_Active THEN
        IF rALM_CORNER_RL_HH_OffTimer_ms < 100.0 THEN
            rALM_CORNER_RL_HH_OffTimer_ms := rALM_CORNER_RL_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CORNER_RL_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CORNER_RL_HH_Active) THEN
    bALM_CORNER_RL_HH_Unack := FALSE;
END_IF;
IF bALM_CORNER_RL_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 06 [ID=106, Prio=1]: Rear-Right upright corner overload (> 7500 kN) [kN] --- *)
bALM_CORNER_RR_HH_Suppressed := FALSE;
IF rCornerLoadRR_kN >= 7500.0000 THEN
    bALM_CORNER_RR_HH_Raw := TRUE;
ELSIF rCornerLoadRR_kN <= 7350.0000 THEN
    bALM_CORNER_RR_HH_Raw := FALSE;
END_IF;
IF bALM_CORNER_RR_HH_Raw AND (NOT bALM_CORNER_RR_HH_Suppressed) THEN
    rALM_CORNER_RR_HH_OffTimer_ms := 0.0;
    IF rALM_CORNER_RR_HH_OnTimer_ms < 8.00 THEN
        rALM_CORNER_RR_HH_OnTimer_ms := rALM_CORNER_RR_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CORNER_RR_HH_Active THEN
            bALM_CORNER_RR_HH_Active := TRUE;
            bALM_CORNER_RR_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 106;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CORNER_RR_HH_OnTimer_ms := 0.0;
    IF bALM_CORNER_RR_HH_Active THEN
        IF rALM_CORNER_RR_HH_OffTimer_ms < 100.0 THEN
            rALM_CORNER_RR_HH_OffTimer_ms := rALM_CORNER_RR_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CORNER_RR_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CORNER_RR_HH_Active) THEN
    bALM_CORNER_RR_HH_Unack := FALSE;
END_IF;
IF bALM_CORNER_RR_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 07 [ID=107, Prio=1]: Left-Right eccentric off-center moment critical [kNm] --- *)
bALM_ECC_MOMENT_X_HH_Suppressed := FALSE;
IF rAbsEccMomentX_kNm >= 3200.0000 THEN
    bALM_ECC_MOMENT_X_HH_Raw := TRUE;
ELSIF rAbsEccMomentX_kNm <= 3080.0000 THEN
    bALM_ECC_MOMENT_X_HH_Raw := FALSE;
END_IF;
IF bALM_ECC_MOMENT_X_HH_Raw AND (NOT bALM_ECC_MOMENT_X_HH_Suppressed) THEN
    rALM_ECC_MOMENT_X_HH_OffTimer_ms := 0.0;
    IF rALM_ECC_MOMENT_X_HH_OnTimer_ms < 12.00 THEN
        rALM_ECC_MOMENT_X_HH_OnTimer_ms := rALM_ECC_MOMENT_X_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_ECC_MOMENT_X_HH_Active THEN
            bALM_ECC_MOMENT_X_HH_Active := TRUE;
            bALM_ECC_MOMENT_X_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 107;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_ECC_MOMENT_X_HH_OnTimer_ms := 0.0;
    IF bALM_ECC_MOMENT_X_HH_Active THEN
        IF rALM_ECC_MOMENT_X_HH_OffTimer_ms < 100.0 THEN
            rALM_ECC_MOMENT_X_HH_OffTimer_ms := rALM_ECC_MOMENT_X_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_ECC_MOMENT_X_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_ECC_MOMENT_X_HH_Active) THEN
    bALM_ECC_MOMENT_X_HH_Unack := FALSE;
END_IF;
IF bALM_ECC_MOMENT_X_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 08 [ID=108, Prio=1]: Front-Rear eccentric off-center moment critical [kNm] --- *)
bALM_ECC_MOMENT_Y_HH_Suppressed := FALSE;
IF rAbsEccMomentY_kNm >= 2800.0000 THEN
    bALM_ECC_MOMENT_Y_HH_Raw := TRUE;
ELSIF rAbsEccMomentY_kNm <= 2700.0000 THEN
    bALM_ECC_MOMENT_Y_HH_Raw := FALSE;
END_IF;
IF bALM_ECC_MOMENT_Y_HH_Raw AND (NOT bALM_ECC_MOMENT_Y_HH_Suppressed) THEN
    rALM_ECC_MOMENT_Y_HH_OffTimer_ms := 0.0;
    IF rALM_ECC_MOMENT_Y_HH_OnTimer_ms < 12.00 THEN
        rALM_ECC_MOMENT_Y_HH_OnTimer_ms := rALM_ECC_MOMENT_Y_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_ECC_MOMENT_Y_HH_Active THEN
            bALM_ECC_MOMENT_Y_HH_Active := TRUE;
            bALM_ECC_MOMENT_Y_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 108;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_ECC_MOMENT_Y_HH_OnTimer_ms := 0.0;
    IF bALM_ECC_MOMENT_Y_HH_Active THEN
        IF rALM_ECC_MOMENT_Y_HH_OffTimer_ms < 100.0 THEN
            rALM_ECC_MOMENT_Y_HH_OffTimer_ms := rALM_ECC_MOMENT_Y_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_ECC_MOMENT_Y_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_ECC_MOMENT_Y_HH_Active) THEN
    bALM_ECC_MOMENT_Y_HH_Unack := FALSE;
END_IF;
IF bALM_ECC_MOMENT_Y_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 09 [ID=109, Prio=1]: Die cushion hydraulic pressure critical overpressure [bar] --- *)
bALM_CUSH_PRESS_HH_Suppressed := FALSE;
IF rVotedCushionPress_bar >= 275.0000 THEN
    bALM_CUSH_PRESS_HH_Raw := TRUE;
ELSIF rVotedCushionPress_bar <= 267.0000 THEN
    bALM_CUSH_PRESS_HH_Raw := FALSE;
END_IF;
IF bALM_CUSH_PRESS_HH_Raw AND (NOT bALM_CUSH_PRESS_HH_Suppressed) THEN
    rALM_CUSH_PRESS_HH_OffTimer_ms := 0.0;
    IF rALM_CUSH_PRESS_HH_OnTimer_ms < 20.00 THEN
        rALM_CUSH_PRESS_HH_OnTimer_ms := rALM_CUSH_PRESS_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CUSH_PRESS_HH_Active THEN
            bALM_CUSH_PRESS_HH_Active := TRUE;
            bALM_CUSH_PRESS_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 109;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CUSH_PRESS_HH_OnTimer_ms := 0.0;
    IF bALM_CUSH_PRESS_HH_Active THEN
        IF rALM_CUSH_PRESS_HH_OffTimer_ms < 100.0 THEN
            rALM_CUSH_PRESS_HH_OffTimer_ms := rALM_CUSH_PRESS_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CUSH_PRESS_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CUSH_PRESS_HH_Active) THEN
    bALM_CUSH_PRESS_HH_Unack := FALSE;
END_IF;
IF bALM_CUSH_PRESS_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 10 [ID=110, Prio=2]: Die cushion hydraulic pressure low loss of preload [bar] --- *)
bALM_CUSH_PRESS_LL_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rVotedCushionPress_bar <= 18.0000 THEN
    bALM_CUSH_PRESS_LL_Raw := TRUE;
ELSIF rVotedCushionPress_bar >= 22.0000 THEN
    bALM_CUSH_PRESS_LL_Raw := FALSE;
END_IF;
IF bALM_CUSH_PRESS_LL_Raw AND (NOT bALM_CUSH_PRESS_LL_Suppressed) THEN
    rALM_CUSH_PRESS_LL_OffTimer_ms := 0.0;
    IF rALM_CUSH_PRESS_LL_OnTimer_ms < 100.00 THEN
        rALM_CUSH_PRESS_LL_OnTimer_ms := rALM_CUSH_PRESS_LL_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CUSH_PRESS_LL_Active THEN
            bALM_CUSH_PRESS_LL_Active := TRUE;
            bALM_CUSH_PRESS_LL_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 110;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CUSH_PRESS_LL_OnTimer_ms := 0.0;
    IF bALM_CUSH_PRESS_LL_Active THEN
        IF rALM_CUSH_PRESS_LL_OffTimer_ms < 100.0 THEN
            rALM_CUSH_PRESS_LL_OffTimer_ms := rALM_CUSH_PRESS_LL_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CUSH_PRESS_LL_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CUSH_PRESS_LL_Active) THEN
    bALM_CUSH_PRESS_LL_Unack := FALSE;
END_IF;
IF bALM_CUSH_PRESS_LL_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 11 [ID=111, Prio=3]: Die cushion N2 accumulator bladder precharge low [bar] --- *)
bALM_CUSH_N2_L_Suppressed := FALSE;
IF rCushN2Press_bar <= 68.0000 THEN
    bALM_CUSH_N2_L_Raw := TRUE;
ELSIF rCushN2Press_bar >= 71.0000 THEN
    bALM_CUSH_N2_L_Raw := FALSE;
END_IF;
IF bALM_CUSH_N2_L_Raw AND (NOT bALM_CUSH_N2_L_Suppressed) THEN
    rALM_CUSH_N2_L_OffTimer_ms := 0.0;
    IF rALM_CUSH_N2_L_OnTimer_ms < 500.00 THEN
        rALM_CUSH_N2_L_OnTimer_ms := rALM_CUSH_N2_L_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CUSH_N2_L_Active THEN
            bALM_CUSH_N2_L_Active := TRUE;
            bALM_CUSH_N2_L_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 111;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CUSH_N2_L_OnTimer_ms := 0.0;
    IF bALM_CUSH_N2_L_Active THEN
        IF rALM_CUSH_N2_L_OffTimer_ms < 100.0 THEN
            rALM_CUSH_N2_L_OffTimer_ms := rALM_CUSH_N2_L_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CUSH_N2_L_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CUSH_N2_L_Active) THEN
    bALM_CUSH_N2_L_Unack := FALSE;
END_IF;
IF bALM_CUSH_N2_L_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 12 [ID=112, Prio=3]: Die cushion N2 accumulator pressure high [bar] --- *)
bALM_CUSH_N2_H_Suppressed := FALSE;
IF rCushN2Press_bar >= 115.0000 THEN
    bALM_CUSH_N2_H_Raw := TRUE;
ELSIF rCushN2Press_bar <= 112.0000 THEN
    bALM_CUSH_N2_H_Raw := FALSE;
END_IF;
IF bALM_CUSH_N2_H_Raw AND (NOT bALM_CUSH_N2_H_Suppressed) THEN
    rALM_CUSH_N2_H_OffTimer_ms := 0.0;
    IF rALM_CUSH_N2_H_OnTimer_ms < 500.00 THEN
        rALM_CUSH_N2_H_OnTimer_ms := rALM_CUSH_N2_H_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CUSH_N2_H_Active THEN
            bALM_CUSH_N2_H_Active := TRUE;
            bALM_CUSH_N2_H_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 112;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CUSH_N2_H_OnTimer_ms := 0.0;
    IF bALM_CUSH_N2_H_Active THEN
        IF rALM_CUSH_N2_H_OffTimer_ms < 100.0 THEN
            rALM_CUSH_N2_H_OffTimer_ms := rALM_CUSH_N2_H_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CUSH_N2_H_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CUSH_N2_H_Active) THEN
    bALM_CUSH_N2_H_Unack := FALSE;
END_IF;
IF bALM_CUSH_N2_H_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 13 [ID=113, Prio=1]: Transfer bar X-axis rail synchronization error > 0.10 mm [mm] --- *)
bALM_TRANS_X_SYNC_HH_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rAbsTransXErr_mm >= 0.1000 THEN
    bALM_TRANS_X_SYNC_HH_Raw := TRUE;
ELSIF rAbsTransXErr_mm <= 0.0800 THEN
    bALM_TRANS_X_SYNC_HH_Raw := FALSE;
END_IF;
IF bALM_TRANS_X_SYNC_HH_Raw AND (NOT bALM_TRANS_X_SYNC_HH_Suppressed) THEN
    rALM_TRANS_X_SYNC_HH_OffTimer_ms := 0.0;
    IF rALM_TRANS_X_SYNC_HH_OnTimer_ms < 6.00 THEN
        rALM_TRANS_X_SYNC_HH_OnTimer_ms := rALM_TRANS_X_SYNC_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_TRANS_X_SYNC_HH_Active THEN
            bALM_TRANS_X_SYNC_HH_Active := TRUE;
            bALM_TRANS_X_SYNC_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 113;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_TRANS_X_SYNC_HH_OnTimer_ms := 0.0;
    IF bALM_TRANS_X_SYNC_HH_Active THEN
        IF rALM_TRANS_X_SYNC_HH_OffTimer_ms < 100.0 THEN
            rALM_TRANS_X_SYNC_HH_OffTimer_ms := rALM_TRANS_X_SYNC_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_TRANS_X_SYNC_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_TRANS_X_SYNC_HH_Active) THEN
    bALM_TRANS_X_SYNC_HH_Unack := FALSE;
END_IF;
IF bALM_TRANS_X_SYNC_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 14 [ID=114, Prio=2]: Transfer bar X-axis rail synchronization warning > 0.075 mm [mm] --- *)
bALM_TRANS_X_SYNC_H_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rAbsTransXErr_mm >= 0.0750 THEN
    bALM_TRANS_X_SYNC_H_Raw := TRUE;
ELSIF rAbsTransXErr_mm <= 0.0600 THEN
    bALM_TRANS_X_SYNC_H_Raw := FALSE;
END_IF;
IF bALM_TRANS_X_SYNC_H_Raw AND (NOT bALM_TRANS_X_SYNC_H_Suppressed) THEN
    rALM_TRANS_X_SYNC_H_OffTimer_ms := 0.0;
    IF rALM_TRANS_X_SYNC_H_OnTimer_ms < 12.00 THEN
        rALM_TRANS_X_SYNC_H_OnTimer_ms := rALM_TRANS_X_SYNC_H_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_TRANS_X_SYNC_H_Active THEN
            bALM_TRANS_X_SYNC_H_Active := TRUE;
            bALM_TRANS_X_SYNC_H_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 114;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_TRANS_X_SYNC_H_OnTimer_ms := 0.0;
    IF bALM_TRANS_X_SYNC_H_Active THEN
        IF rALM_TRANS_X_SYNC_H_OffTimer_ms < 100.0 THEN
            rALM_TRANS_X_SYNC_H_OffTimer_ms := rALM_TRANS_X_SYNC_H_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_TRANS_X_SYNC_H_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_TRANS_X_SYNC_H_Active) THEN
    bALM_TRANS_X_SYNC_H_Unack := FALSE;
END_IF;
IF bALM_TRANS_X_SYNC_H_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 15 [ID=115, Prio=1]: Transfer bar Z-axis lift synchronization error > 0.10 mm [mm] --- *)
bALM_TRANS_Z_SYNC_HH_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rAbsTransZErr_mm >= 0.1000 THEN
    bALM_TRANS_Z_SYNC_HH_Raw := TRUE;
ELSIF rAbsTransZErr_mm <= 0.0800 THEN
    bALM_TRANS_Z_SYNC_HH_Raw := FALSE;
END_IF;
IF bALM_TRANS_Z_SYNC_HH_Raw AND (NOT bALM_TRANS_Z_SYNC_HH_Suppressed) THEN
    rALM_TRANS_Z_SYNC_HH_OffTimer_ms := 0.0;
    IF rALM_TRANS_Z_SYNC_HH_OnTimer_ms < 6.00 THEN
        rALM_TRANS_Z_SYNC_HH_OnTimer_ms := rALM_TRANS_Z_SYNC_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_TRANS_Z_SYNC_HH_Active THEN
            bALM_TRANS_Z_SYNC_HH_Active := TRUE;
            bALM_TRANS_Z_SYNC_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 115;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_TRANS_Z_SYNC_HH_OnTimer_ms := 0.0;
    IF bALM_TRANS_Z_SYNC_HH_Active THEN
        IF rALM_TRANS_Z_SYNC_HH_OffTimer_ms < 100.0 THEN
            rALM_TRANS_Z_SYNC_HH_OffTimer_ms := rALM_TRANS_Z_SYNC_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_TRANS_Z_SYNC_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_TRANS_Z_SYNC_HH_Active) THEN
    bALM_TRANS_Z_SYNC_HH_Unack := FALSE;
END_IF;
IF bALM_TRANS_Z_SYNC_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 16 [ID=116, Prio=2]: Transfer bar Z-axis lift synchronization warning > 0.075 mm [mm] --- *)
bALM_TRANS_Z_SYNC_H_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rAbsTransZErr_mm >= 0.0750 THEN
    bALM_TRANS_Z_SYNC_H_Raw := TRUE;
ELSIF rAbsTransZErr_mm <= 0.0600 THEN
    bALM_TRANS_Z_SYNC_H_Raw := FALSE;
END_IF;
IF bALM_TRANS_Z_SYNC_H_Raw AND (NOT bALM_TRANS_Z_SYNC_H_Suppressed) THEN
    rALM_TRANS_Z_SYNC_H_OffTimer_ms := 0.0;
    IF rALM_TRANS_Z_SYNC_H_OnTimer_ms < 12.00 THEN
        rALM_TRANS_Z_SYNC_H_OnTimer_ms := rALM_TRANS_Z_SYNC_H_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_TRANS_Z_SYNC_H_Active THEN
            bALM_TRANS_Z_SYNC_H_Active := TRUE;
            bALM_TRANS_Z_SYNC_H_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 116;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_TRANS_Z_SYNC_H_OnTimer_ms := 0.0;
    IF bALM_TRANS_Z_SYNC_H_Active THEN
        IF rALM_TRANS_Z_SYNC_H_OffTimer_ms < 100.0 THEN
            rALM_TRANS_Z_SYNC_H_OffTimer_ms := rALM_TRANS_Z_SYNC_H_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_TRANS_Z_SYNC_H_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_TRANS_Z_SYNC_H_Active) THEN
    bALM_TRANS_Z_SYNC_H_Unack := FALSE;
END_IF;
IF bALM_TRANS_Z_SYNC_H_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 17 [ID=117, Prio=1]: Hydraulic overload protection pressure critically low [bar] --- *)
bALM_HYD_SYS_LL_Suppressed := FALSE;
IF rVotedHydSysPress_bar <= 175.0000 THEN
    bALM_HYD_SYS_LL_Raw := TRUE;
ELSIF rVotedHydSysPress_bar >= 183.0000 THEN
    bALM_HYD_SYS_LL_Raw := FALSE;
END_IF;
IF bALM_HYD_SYS_LL_Raw AND (NOT bALM_HYD_SYS_LL_Suppressed) THEN
    rALM_HYD_SYS_LL_OffTimer_ms := 0.0;
    IF rALM_HYD_SYS_LL_OnTimer_ms < 50.00 THEN
        rALM_HYD_SYS_LL_OnTimer_ms := rALM_HYD_SYS_LL_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_HYD_SYS_LL_Active THEN
            bALM_HYD_SYS_LL_Active := TRUE;
            bALM_HYD_SYS_LL_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 117;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_HYD_SYS_LL_OnTimer_ms := 0.0;
    IF bALM_HYD_SYS_LL_Active THEN
        IF rALM_HYD_SYS_LL_OffTimer_ms < 100.0 THEN
            rALM_HYD_SYS_LL_OffTimer_ms := rALM_HYD_SYS_LL_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_HYD_SYS_LL_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_HYD_SYS_LL_Active) THEN
    bALM_HYD_SYS_LL_Unack := FALSE;
END_IF;
IF bALM_HYD_SYS_LL_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 18 [ID=118, Prio=2]: Hydraulic system relief pressure exceeded [bar] --- *)
bALM_HYD_SYS_HH_Suppressed := FALSE;
IF rVotedHydSysPress_bar >= 265.0000 THEN
    bALM_HYD_SYS_HH_Raw := TRUE;
ELSIF rVotedHydSysPress_bar <= 257.0000 THEN
    bALM_HYD_SYS_HH_Raw := FALSE;
END_IF;
IF bALM_HYD_SYS_HH_Raw AND (NOT bALM_HYD_SYS_HH_Suppressed) THEN
    rALM_HYD_SYS_HH_OffTimer_ms := 0.0;
    IF rALM_HYD_SYS_HH_OnTimer_ms < 50.00 THEN
        rALM_HYD_SYS_HH_OnTimer_ms := rALM_HYD_SYS_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_HYD_SYS_HH_Active THEN
            bALM_HYD_SYS_HH_Active := TRUE;
            bALM_HYD_SYS_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 118;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_HYD_SYS_HH_OnTimer_ms := 0.0;
    IF bALM_HYD_SYS_HH_Active THEN
        IF rALM_HYD_SYS_HH_OffTimer_ms < 100.0 THEN
            rALM_HYD_SYS_HH_OffTimer_ms := rALM_HYD_SYS_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_HYD_SYS_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_HYD_SYS_HH_Active) THEN
    bALM_HYD_SYS_HH_Unack := FALSE;
END_IF;
IF bALM_HYD_SYS_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 19 [ID=119, Prio=2]: Main eccentric servo drive peak torque saturation [%] --- *)
bALM_SERVO_TORQUE_HH_Suppressed := FALSE;
IF rAbsServoTorque_Pct >= 115.0000 THEN
    bALM_SERVO_TORQUE_HH_Raw := TRUE;
ELSIF rAbsServoTorque_Pct <= 110.0000 THEN
    bALM_SERVO_TORQUE_HH_Raw := FALSE;
END_IF;
IF bALM_SERVO_TORQUE_HH_Raw AND (NOT bALM_SERVO_TORQUE_HH_Suppressed) THEN
    rALM_SERVO_TORQUE_HH_OffTimer_ms := 0.0;
    IF rALM_SERVO_TORQUE_HH_OnTimer_ms < 100.00 THEN
        rALM_SERVO_TORQUE_HH_OnTimer_ms := rALM_SERVO_TORQUE_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_SERVO_TORQUE_HH_Active THEN
            bALM_SERVO_TORQUE_HH_Active := TRUE;
            bALM_SERVO_TORQUE_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 119;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_SERVO_TORQUE_HH_OnTimer_ms := 0.0;
    IF bALM_SERVO_TORQUE_HH_Active THEN
        IF rALM_SERVO_TORQUE_HH_OffTimer_ms < 100.0 THEN
            rALM_SERVO_TORQUE_HH_OffTimer_ms := rALM_SERVO_TORQUE_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_SERVO_TORQUE_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_SERVO_TORQUE_HH_Active) THEN
    bALM_SERVO_TORQUE_HH_Unack := FALSE;
END_IF;
IF bALM_SERVO_TORQUE_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 20 [ID=120, Prio=1]: Servo regenerative DC-bus overvoltage [V] --- *)
bALM_DC_BUS_HH_Suppressed := FALSE;
IF rMainServoDCBus_V >= 790.0000 THEN
    bALM_DC_BUS_HH_Raw := TRUE;
ELSIF rMainServoDCBus_V <= 772.0000 THEN
    bALM_DC_BUS_HH_Raw := FALSE;
END_IF;
IF bALM_DC_BUS_HH_Raw AND (NOT bALM_DC_BUS_HH_Suppressed) THEN
    rALM_DC_BUS_HH_OffTimer_ms := 0.0;
    IF rALM_DC_BUS_HH_OnTimer_ms < 20.00 THEN
        rALM_DC_BUS_HH_OnTimer_ms := rALM_DC_BUS_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_DC_BUS_HH_Active THEN
            bALM_DC_BUS_HH_Active := TRUE;
            bALM_DC_BUS_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 120;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_DC_BUS_HH_OnTimer_ms := 0.0;
    IF bALM_DC_BUS_HH_Active THEN
        IF rALM_DC_BUS_HH_OffTimer_ms < 100.0 THEN
            rALM_DC_BUS_HH_OffTimer_ms := rALM_DC_BUS_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_DC_BUS_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_DC_BUS_HH_Active) THEN
    bALM_DC_BUS_HH_Unack := FALSE;
END_IF;
IF bALM_DC_BUS_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 21 [ID=121, Prio=1]: Servo DC-bus undervoltage brownout [V] --- *)
bALM_DC_BUS_LL_Suppressed := FALSE;
IF rMainServoDCBus_V <= 540.0000 THEN
    bALM_DC_BUS_LL_Raw := TRUE;
ELSIF rMainServoDCBus_V >= 558.0000 THEN
    bALM_DC_BUS_LL_Raw := FALSE;
END_IF;
IF bALM_DC_BUS_LL_Raw AND (NOT bALM_DC_BUS_LL_Suppressed) THEN
    rALM_DC_BUS_LL_OffTimer_ms := 0.0;
    IF rALM_DC_BUS_LL_OnTimer_ms < 20.00 THEN
        rALM_DC_BUS_LL_OnTimer_ms := rALM_DC_BUS_LL_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_DC_BUS_LL_Active THEN
            bALM_DC_BUS_LL_Active := TRUE;
            bALM_DC_BUS_LL_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 121;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_DC_BUS_LL_OnTimer_ms := 0.0;
    IF bALM_DC_BUS_LL_Active THEN
        IF rALM_DC_BUS_LL_OffTimer_ms < 100.0 THEN
            rALM_DC_BUS_LL_OffTimer_ms := rALM_DC_BUS_LL_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_DC_BUS_LL_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_DC_BUS_LL_Active) THEN
    bALM_DC_BUS_LL_Unack := FALSE;
END_IF;
IF bALM_DC_BUS_LL_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 22 [ID=122, Prio=1]: Main servo stator winding overtemperature trip [deg C] --- *)
bALM_MOTOR_TEMP_HH_Suppressed := FALSE;
IF rMainMotorTemp_degC >= 125.0000 THEN
    bALM_MOTOR_TEMP_HH_Raw := TRUE;
ELSIF rMainMotorTemp_degC <= 120.0000 THEN
    bALM_MOTOR_TEMP_HH_Raw := FALSE;
END_IF;
IF bALM_MOTOR_TEMP_HH_Raw AND (NOT bALM_MOTOR_TEMP_HH_Suppressed) THEN
    rALM_MOTOR_TEMP_HH_OffTimer_ms := 0.0;
    IF rALM_MOTOR_TEMP_HH_OnTimer_ms < 1000.00 THEN
        rALM_MOTOR_TEMP_HH_OnTimer_ms := rALM_MOTOR_TEMP_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_MOTOR_TEMP_HH_Active THEN
            bALM_MOTOR_TEMP_HH_Active := TRUE;
            bALM_MOTOR_TEMP_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 122;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_MOTOR_TEMP_HH_OnTimer_ms := 0.0;
    IF bALM_MOTOR_TEMP_HH_Active THEN
        IF rALM_MOTOR_TEMP_HH_OffTimer_ms < 100.0 THEN
            rALM_MOTOR_TEMP_HH_OffTimer_ms := rALM_MOTOR_TEMP_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_MOTOR_TEMP_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_MOTOR_TEMP_HH_Active) THEN
    bALM_MOTOR_TEMP_HH_Unack := FALSE;
END_IF;
IF bALM_MOTOR_TEMP_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 23 [ID=123, Prio=3]: Main servo stator winding temperature high warning [deg C] --- *)
bALM_MOTOR_TEMP_H_Suppressed := FALSE;
IF rMainMotorTemp_degC >= 105.0000 THEN
    bALM_MOTOR_TEMP_H_Raw := TRUE;
ELSIF rMainMotorTemp_degC <= 100.0000 THEN
    bALM_MOTOR_TEMP_H_Raw := FALSE;
END_IF;
IF bALM_MOTOR_TEMP_H_Raw AND (NOT bALM_MOTOR_TEMP_H_Suppressed) THEN
    rALM_MOTOR_TEMP_H_OffTimer_ms := 0.0;
    IF rALM_MOTOR_TEMP_H_OnTimer_ms < 1000.00 THEN
        rALM_MOTOR_TEMP_H_OnTimer_ms := rALM_MOTOR_TEMP_H_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_MOTOR_TEMP_H_Active THEN
            bALM_MOTOR_TEMP_H_Active := TRUE;
            bALM_MOTOR_TEMP_H_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 123;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_MOTOR_TEMP_H_OnTimer_ms := 0.0;
    IF bALM_MOTOR_TEMP_H_Active THEN
        IF rALM_MOTOR_TEMP_H_OffTimer_ms < 100.0 THEN
            rALM_MOTOR_TEMP_H_OffTimer_ms := rALM_MOTOR_TEMP_H_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_MOTOR_TEMP_H_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_MOTOR_TEMP_H_Active) THEN
    bALM_MOTOR_TEMP_H_Unack := FALSE;
END_IF;
IF bALM_MOTOR_TEMP_H_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 24 [ID=124, Prio=1]: Eccentric bronze bushing oil film thermal seizure risk [deg C] --- *)
bALM_ECC_BRG_TEMP_HH_Suppressed := FALSE;
IF rEccBearingTemp_degC >= 78.0000 THEN
    bALM_ECC_BRG_TEMP_HH_Raw := TRUE;
ELSIF rEccBearingTemp_degC <= 75.0000 THEN
    bALM_ECC_BRG_TEMP_HH_Raw := FALSE;
END_IF;
IF bALM_ECC_BRG_TEMP_HH_Raw AND (NOT bALM_ECC_BRG_TEMP_HH_Suppressed) THEN
    rALM_ECC_BRG_TEMP_HH_OffTimer_ms := 0.0;
    IF rALM_ECC_BRG_TEMP_HH_OnTimer_ms < 500.00 THEN
        rALM_ECC_BRG_TEMP_HH_OnTimer_ms := rALM_ECC_BRG_TEMP_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_ECC_BRG_TEMP_HH_Active THEN
            bALM_ECC_BRG_TEMP_HH_Active := TRUE;
            bALM_ECC_BRG_TEMP_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 124;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_ECC_BRG_TEMP_HH_OnTimer_ms := 0.0;
    IF bALM_ECC_BRG_TEMP_HH_Active THEN
        IF rALM_ECC_BRG_TEMP_HH_OffTimer_ms < 100.0 THEN
            rALM_ECC_BRG_TEMP_HH_OffTimer_ms := rALM_ECC_BRG_TEMP_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_ECC_BRG_TEMP_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_ECC_BRG_TEMP_HH_Active) THEN
    bALM_ECC_BRG_TEMP_HH_Unack := FALSE;
END_IF;
IF bALM_ECC_BRG_TEMP_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 25 [ID=125, Prio=1]: Main helical gearbox lubrication pressure failure [bar] --- *)
bALM_GEAR_LUBE_LL_Suppressed := FALSE;
IF rGearboxLubePress_bar <= 2.2000 THEN
    bALM_GEAR_LUBE_LL_Raw := TRUE;
ELSIF rGearboxLubePress_bar >= 2.5000 THEN
    bALM_GEAR_LUBE_LL_Raw := FALSE;
END_IF;
IF bALM_GEAR_LUBE_LL_Raw AND (NOT bALM_GEAR_LUBE_LL_Suppressed) THEN
    rALM_GEAR_LUBE_LL_OffTimer_ms := 0.0;
    IF rALM_GEAR_LUBE_LL_OnTimer_ms < 200.00 THEN
        rALM_GEAR_LUBE_LL_OnTimer_ms := rALM_GEAR_LUBE_LL_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_GEAR_LUBE_LL_Active THEN
            bALM_GEAR_LUBE_LL_Active := TRUE;
            bALM_GEAR_LUBE_LL_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 125;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_GEAR_LUBE_LL_OnTimer_ms := 0.0;
    IF bALM_GEAR_LUBE_LL_Active THEN
        IF rALM_GEAR_LUBE_LL_OffTimer_ms < 100.0 THEN
            rALM_GEAR_LUBE_LL_OffTimer_ms := rALM_GEAR_LUBE_LL_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_GEAR_LUBE_LL_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_GEAR_LUBE_LL_Active) THEN
    bALM_GEAR_LUBE_LL_Unack := FALSE;
END_IF;
IF bALM_GEAR_LUBE_LL_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 26 [ID=126, Prio=2]: Pneumatic slide counterbalance pressure low [bar] --- *)
bALM_COUNTERBAL_LL_Suppressed := FALSE;
IF rCounterbalPress_bar <= 4.2000 THEN
    bALM_COUNTERBAL_LL_Raw := TRUE;
ELSIF rCounterbalPress_bar >= 4.6000 THEN
    bALM_COUNTERBAL_LL_Raw := FALSE;
END_IF;
IF bALM_COUNTERBAL_LL_Raw AND (NOT bALM_COUNTERBAL_LL_Suppressed) THEN
    rALM_COUNTERBAL_LL_OffTimer_ms := 0.0;
    IF rALM_COUNTERBAL_LL_OnTimer_ms < 250.00 THEN
        rALM_COUNTERBAL_LL_OnTimer_ms := rALM_COUNTERBAL_LL_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_COUNTERBAL_LL_Active THEN
            bALM_COUNTERBAL_LL_Active := TRUE;
            bALM_COUNTERBAL_LL_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 126;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_COUNTERBAL_LL_OnTimer_ms := 0.0;
    IF bALM_COUNTERBAL_LL_Active THEN
        IF rALM_COUNTERBAL_LL_OffTimer_ms < 100.0 THEN
            rALM_COUNTERBAL_LL_OffTimer_ms := rALM_COUNTERBAL_LL_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_COUNTERBAL_LL_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_COUNTERBAL_LL_Active) THEN
    bALM_COUNTERBAL_LL_Unack := FALSE;
END_IF;
IF bALM_COUNTERBAL_LL_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 2 < iHighestActivePrio THEN
        iHighestActivePrio := 2;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 27 [ID=127, Prio=3]: Pneumatic slide counterbalance pressure high [bar] --- *)
bALM_COUNTERBAL_HH_Suppressed := FALSE;
IF rCounterbalPress_bar >= 8.2000 THEN
    bALM_COUNTERBAL_HH_Raw := TRUE;
ELSIF rCounterbalPress_bar <= 7.8000 THEN
    bALM_COUNTERBAL_HH_Raw := FALSE;
END_IF;
IF bALM_COUNTERBAL_HH_Raw AND (NOT bALM_COUNTERBAL_HH_Suppressed) THEN
    rALM_COUNTERBAL_HH_OffTimer_ms := 0.0;
    IF rALM_COUNTERBAL_HH_OnTimer_ms < 250.00 THEN
        rALM_COUNTERBAL_HH_OnTimer_ms := rALM_COUNTERBAL_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_COUNTERBAL_HH_Active THEN
            bALM_COUNTERBAL_HH_Active := TRUE;
            bALM_COUNTERBAL_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 127;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_COUNTERBAL_HH_OnTimer_ms := 0.0;
    IF bALM_COUNTERBAL_HH_Active THEN
        IF rALM_COUNTERBAL_HH_OffTimer_ms < 100.0 THEN
            rALM_COUNTERBAL_HH_OffTimer_ms := rALM_COUNTERBAL_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_COUNTERBAL_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_COUNTERBAL_HH_Active) THEN
    bALM_COUNTERBAL_HH_Unack := FALSE;
END_IF;
IF bALM_COUNTERBAL_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 28 [ID=128, Prio=3]: Electrostatic blank lubrication oil flow low [L/min] --- *)
bALM_DIE_LUBE_L_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rDieLubeFlow_L_min <= 0.3500 THEN
    bALM_DIE_LUBE_L_Raw := TRUE;
ELSIF rDieLubeFlow_L_min >= 0.4500 THEN
    bALM_DIE_LUBE_L_Raw := FALSE;
END_IF;
IF bALM_DIE_LUBE_L_Raw AND (NOT bALM_DIE_LUBE_L_Suppressed) THEN
    rALM_DIE_LUBE_L_OffTimer_ms := 0.0;
    IF rALM_DIE_LUBE_L_OnTimer_ms < 1000.00 THEN
        rALM_DIE_LUBE_L_OnTimer_ms := rALM_DIE_LUBE_L_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_DIE_LUBE_L_Active THEN
            bALM_DIE_LUBE_L_Active := TRUE;
            bALM_DIE_LUBE_L_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 128;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_DIE_LUBE_L_OnTimer_ms := 0.0;
    IF bALM_DIE_LUBE_L_Active THEN
        IF rALM_DIE_LUBE_L_OffTimer_ms < 100.0 THEN
            rALM_DIE_LUBE_L_OffTimer_ms := rALM_DIE_LUBE_L_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_DIE_LUBE_L_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_DIE_LUBE_L_Active) THEN
    bALM_DIE_LUBE_L_Unack := FALSE;
END_IF;
IF bALM_DIE_LUBE_L_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 29 [ID=129, Prio=1]: Double-blank sheet stack detected at feeder infeed [mm] --- *)
bALM_DOUBLE_BLANK_HH_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rDoubleBlankThick_mm >= 1.6500 THEN
    bALM_DOUBLE_BLANK_HH_Raw := TRUE;
ELSIF rDoubleBlankThick_mm <= 1.6000 THEN
    bALM_DOUBLE_BLANK_HH_Raw := FALSE;
END_IF;
IF bALM_DOUBLE_BLANK_HH_Raw AND (NOT bALM_DOUBLE_BLANK_HH_Suppressed) THEN
    rALM_DOUBLE_BLANK_HH_OffTimer_ms := 0.0;
    IF rALM_DOUBLE_BLANK_HH_OnTimer_ms < 4.00 THEN
        rALM_DOUBLE_BLANK_HH_OnTimer_ms := rALM_DOUBLE_BLANK_HH_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_DOUBLE_BLANK_HH_Active THEN
            bALM_DOUBLE_BLANK_HH_Active := TRUE;
            bALM_DOUBLE_BLANK_HH_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 129;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_DOUBLE_BLANK_HH_OnTimer_ms := 0.0;
    IF bALM_DOUBLE_BLANK_HH_Active THEN
        IF rALM_DOUBLE_BLANK_HH_OffTimer_ms < 100.0 THEN
            rALM_DOUBLE_BLANK_HH_OffTimer_ms := rALM_DOUBLE_BLANK_HH_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_DOUBLE_BLANK_HH_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_DOUBLE_BLANK_HH_Active) THEN
    bALM_DOUBLE_BLANK_HH_Unack := FALSE;
END_IF;
IF bALM_DOUBLE_BLANK_HH_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 1 < iHighestActivePrio THEN
        iHighestActivePrio := 1;
    END_IF;
    bCriticalTripAlarm := TRUE;
END_IF;

(* --- ISA-18.2 ALARM 30 [ID=130, Prio=4]: Press crown thermal growth exceeds compensation envelope [deg C] --- *)
bALM_CROWN_TEMP_H_Suppressed := FALSE;
IF rCrownTemp_degC >= 48.0000 THEN
    bALM_CROWN_TEMP_H_Raw := TRUE;
ELSIF rCrownTemp_degC <= 46.0000 THEN
    bALM_CROWN_TEMP_H_Raw := FALSE;
END_IF;
IF bALM_CROWN_TEMP_H_Raw AND (NOT bALM_CROWN_TEMP_H_Suppressed) THEN
    rALM_CROWN_TEMP_H_OffTimer_ms := 0.0;
    IF rALM_CROWN_TEMP_H_OnTimer_ms < 2000.00 THEN
        rALM_CROWN_TEMP_H_OnTimer_ms := rALM_CROWN_TEMP_H_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_CROWN_TEMP_H_Active THEN
            bALM_CROWN_TEMP_H_Active := TRUE;
            bALM_CROWN_TEMP_H_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 130;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_CROWN_TEMP_H_OnTimer_ms := 0.0;
    IF bALM_CROWN_TEMP_H_Active THEN
        IF rALM_CROWN_TEMP_H_OffTimer_ms < 100.0 THEN
            rALM_CROWN_TEMP_H_OffTimer_ms := rALM_CROWN_TEMP_H_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_CROWN_TEMP_H_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_CROWN_TEMP_H_Active) THEN
    bALM_CROWN_TEMP_H_Unack := FALSE;
END_IF;
IF bALM_CROWN_TEMP_H_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 4 < iHighestActivePrio THEN
        iHighestActivePrio := 4;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 31 [ID=131, Prio=3]: 50-stroke forming tonnage Cpk degraded below 1.33 [-] --- *)
bALM_SPC_TONNAGE_CPK_L_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rSPC_TonnageCpk <= 1.3300 THEN
    bALM_SPC_TONNAGE_CPK_L_Raw := TRUE;
ELSIF rSPC_TonnageCpk >= 1.4100 THEN
    bALM_SPC_TONNAGE_CPK_L_Raw := FALSE;
END_IF;
IF bALM_SPC_TONNAGE_CPK_L_Raw AND (NOT bALM_SPC_TONNAGE_CPK_L_Suppressed) THEN
    rALM_SPC_TONNAGE_CPK_L_OffTimer_ms := 0.0;
    IF rALM_SPC_TONNAGE_CPK_L_OnTimer_ms < 100.00 THEN
        rALM_SPC_TONNAGE_CPK_L_OnTimer_ms := rALM_SPC_TONNAGE_CPK_L_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_SPC_TONNAGE_CPK_L_Active THEN
            bALM_SPC_TONNAGE_CPK_L_Active := TRUE;
            bALM_SPC_TONNAGE_CPK_L_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 131;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_SPC_TONNAGE_CPK_L_OnTimer_ms := 0.0;
    IF bALM_SPC_TONNAGE_CPK_L_Active THEN
        IF rALM_SPC_TONNAGE_CPK_L_OffTimer_ms < 100.0 THEN
            rALM_SPC_TONNAGE_CPK_L_OffTimer_ms := rALM_SPC_TONNAGE_CPK_L_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_SPC_TONNAGE_CPK_L_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_SPC_TONNAGE_CPK_L_Active) THEN
    bALM_SPC_TONNAGE_CPK_L_Unack := FALSE;
END_IF;
IF bALM_SPC_TONNAGE_CPK_L_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM 32 [ID=132, Prio=3]: 50-stroke BDC repeatability Cpk degraded below 1.33 [-] --- *)
bALM_SPC_BDC_CPK_L_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
IF rSPC_BDCPosCpk <= 1.3300 THEN
    bALM_SPC_BDC_CPK_L_Raw := TRUE;
ELSIF rSPC_BDCPosCpk >= 1.4100 THEN
    bALM_SPC_BDC_CPK_L_Raw := FALSE;
END_IF;
IF bALM_SPC_BDC_CPK_L_Raw AND (NOT bALM_SPC_BDC_CPK_L_Suppressed) THEN
    rALM_SPC_BDC_CPK_L_OffTimer_ms := 0.0;
    IF rALM_SPC_BDC_CPK_L_OnTimer_ms < 100.00 THEN
        rALM_SPC_BDC_CPK_L_OnTimer_ms := rALM_SPC_BDC_CPK_L_OnTimer_ms + rCycleTime_ms;
    ELSE
        IF NOT bALM_SPC_BDC_CPK_L_Active THEN
            bALM_SPC_BDC_CPK_L_Active := TRUE;
            bALM_SPC_BDC_CPK_L_Unack := TRUE;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 132;
                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rALM_SPC_BDC_CPK_L_OnTimer_ms := 0.0;
    IF bALM_SPC_BDC_CPK_L_Active THEN
        IF rALM_SPC_BDC_CPK_L_OffTimer_ms < 100.0 THEN
            rALM_SPC_BDC_CPK_L_OffTimer_ms := rALM_SPC_BDC_CPK_L_OffTimer_ms + rCycleTime_ms;
        ELSE
            bALM_SPC_BDC_CPK_L_Active := FALSE;
        END_IF;
    END_IF;
END_IF;
IF bAckAllAlarms AND (NOT bALM_SPC_BDC_CPK_L_Active) THEN
    bALM_SPC_BDC_CPK_L_Unack := FALSE;
END_IF;
IF bALM_SPC_BDC_CPK_L_Active THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF 3 < iHighestActivePrio THEN
        iHighestActivePrio := 3;
    END_IF;
END_IF;

bAlarmActive := (iActiveAlarmCount > 0);

(* ============================================================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                       *)
(* ============================================================================================================ *)
(* --- Cat 4 Dual-Channel Cross-Monitor: Master Dual-Channel Emergency Stop Loop (Max Discrepancy <= 30.0 [ms]) --- *)
IF (bSafetyEStop_ChA XOR bSafetyEStop_ChB) THEN
    rSIF_EStop_DiscTmr_ms := rSIF_EStop_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_EStop_DiscTmr_ms >= 30.0 THEN
        bSIF_EStop_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_EStop_DiscTmr_ms := 0.0;
END_IF;
bSIF_EStop_Healthy := bSafetyEStop_ChA AND bSafetyEStop_ChB AND (NOT bSIF_EStop_DiscFault);

(* --- Cat 4 Dual-Channel Cross-Monitor: Front Type 4 AOPD Light Curtain (Max Discrepancy <= 40.0 [ms]) --- *)
IF (bLightCurtainFront_ChA XOR bLightCurtainFront_ChB) THEN
    rSIF_AOPDFront_DiscTmr_ms := rSIF_AOPDFront_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_AOPDFront_DiscTmr_ms >= 40.0 THEN
        bSIF_AOPDFront_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_AOPDFront_DiscTmr_ms := 0.0;
END_IF;
bSIF_AOPDFront_Healthy := bLightCurtainFront_ChA AND bLightCurtainFront_ChB AND (NOT bSIF_AOPDFront_DiscFault);

(* --- Cat 4 Dual-Channel Cross-Monitor: Rear Type 4 AOPD Light Curtain (Max Discrepancy <= 40.0 [ms]) --- *)
IF (bLightCurtainRear_ChA XOR bLightCurtainRear_ChB) THEN
    rSIF_AOPDRear_DiscTmr_ms := rSIF_AOPDRear_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_AOPDRear_DiscTmr_ms >= 40.0 THEN
        bSIF_AOPDRear_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_AOPDRear_DiscTmr_ms := 0.0;
END_IF;
bSIF_AOPDRear_Healthy := bLightCurtainRear_ChA AND bLightCurtainRear_ChB AND (NOT bSIF_AOPDRear_DiscFault);

(* --- Cat 4 Dual-Channel Cross-Monitor: Die Area Interlocked Safety Guard Doors (Max Discrepancy <= 50.0 [ms]) --- *)
IF (bSafetyGateDoors_ChA XOR bSafetyGateDoors_ChB) THEN
    rSIF_GuardDoors_DiscTmr_ms := rSIF_GuardDoors_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_GuardDoors_DiscTmr_ms >= 50.0 THEN
        bSIF_GuardDoors_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_GuardDoors_DiscTmr_ms := 0.0;
END_IF;
bSIF_GuardDoors_Healthy := bSafetyGateDoors_ChA AND bSafetyGateDoors_ChB AND (NOT bSIF_GuardDoors_DiscFault);

(* --- Cat 4 Dual-Channel Cross-Monitor: Dual Clutch/Brake Safety Valve Spool Monitor (Max Discrepancy <= 24.0 [ms]) --- *)
IF (bDualValveFbk_ChA XOR bDualValveFbk_ChB) THEN
    rSIF_DualValve_DiscTmr_ms := rSIF_DualValve_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_DualValve_DiscTmr_ms >= 24.0 THEN
        bSIF_DualValve_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_DualValve_DiscTmr_ms := 0.0;
END_IF;
bSIF_DualValve_Healthy := bDualValveFbk_ChA AND bDualValveFbk_ChB AND (NOT bSIF_DualValve_DiscFault);

(* --- Cat 4 Dual-Channel Cross-Monitor: Mechanical Ram Locking Wedge Blocks (Max Discrepancy <= 50.0 [ms]) --- *)
IF (bWedgeLockRetract_ChA XOR bWedgeLockRetract_ChB) THEN
    rSIF_WedgeLocks_DiscTmr_ms := rSIF_WedgeLocks_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_WedgeLocks_DiscTmr_ms >= 50.0 THEN
        bSIF_WedgeLocks_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_WedgeLocks_DiscTmr_ms := 0.0;
END_IF;
bSIF_WedgeLocks_Healthy := bWedgeLockRetract_ChA AND bWedgeLockRetract_ChB AND (NOT bSIF_WedgeLocks_DiscFault);

(* --- Cat 4 Dual-Channel Cross-Monitor: Moving Bolster Hydraulic Lock Interlock (Max Discrepancy <= 50.0 [ms]) --- *)
IF (bBolsterClamped_ChA XOR bBolsterClamped_ChB) THEN
    rSIF_BolsterClamp_DiscTmr_ms := rSIF_BolsterClamp_DiscTmr_ms + rCycleTime_ms;
    IF rSIF_BolsterClamp_DiscTmr_ms >= 50.0 THEN
        bSIF_BolsterClamp_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF_BolsterClamp_DiscTmr_ms := 0.0;
END_IF;
bSIF_BolsterClamp_Healthy := bBolsterClamped_ChA AND bBolsterClamped_ChB AND (NOT bSIF_BolsterClamp_DiscFault);

(* --- Dual Press Clutch/Brake Valve Dynamic Cycle-by-Cycle Self-Test --- *)
IF bStrokeWrapPulse THEN
    bSIF_DualValveCycleCheckOK := bDualValveFbk_ChA AND bDualValveFbk_ChB;
END_IF;

(* --- Safe Limited Speed (SLS <= 10 [spm] = 60.0 [deg/s]) Enforcement in Inching Mode --- *)
IF iPackMLMode = 3 THEN
    bCmdSafeLimitedSpeed := TRUE;
    IF ABS(rCmdMainServoSpeed_deg_s) > 60.0 THEN
        bSIF_SLS_SpeedViolation := TRUE;
    END_IF;
ELSE
    bCmdSafeLimitedSpeed := FALSE;
END_IF;

(* --- Instantaneous Over-Tonnage & Eccentric Moment Cat 4 Hardware Trip --- *)
IF (rTotalTonnage_kN > 26250.0) OR (rAbsEccMomentX_kNm > 3500.0) OR (rAbsEccMomentY_kNm > 3100.0) THEN
    bSIF_OverTonnageHardwareTrip := TRUE;
END_IF;

(* --- Dynamic Brake Stopping Time (<= 120 [ms]) & Overrun Angle Monitor --- *)
IF (iPackMLState = 8) AND (ABS(rSlideVel_mm_s) > 5.0) THEN
    IF rSIF_BrakeStopTmr_ms = 0.0 THEN
        rSIF_StopStartAngle_deg := rVotedCrankAngle_deg;
    END_IF;
    rSIF_BrakeStopTmr_ms := rSIF_BrakeStopTmr_ms + rCycleTime_ms;
    rSIF_BrakeOverrun_deg := ABS(rVotedCrankAngle_deg - rSIF_StopStartAngle_deg);
    IF rSIF_BrakeStopTmr_ms > 120.0 THEN
        bSIF_BrakeTestFault := TRUE;
    END_IF;
ELSE
    IF ABS(rSlideVel_mm_s) <= 5.0 THEN
        rSIF_BrakeStopTmr_ms := 0.0;
    END_IF;
END_IF;

(* --- Master Cat 4 / PL e Safety Permissive & Latched Trip Logic --- *)
IF (NOT bSIF_EStop_Healthy) OR (NOT bSIF_GuardDoors_Healthy) OR (NOT bSIF_DualValveCycleCheckOK) OR bSIF_BrakeTestFault OR bSIF_OverTonnageHardwareTrip OR bSIF_SLS_SpeedViolation THEN
    bSafetyTripLatched := TRUE;
END_IF;
IF (iPackMLState = 6) AND ((NOT bSIF_AOPDFront_Healthy) OR (NOT bSIF_AOPDRear_Healthy)) THEN
    bSafetyTripLatched := TRUE;
END_IF;

(* Dedicated Rising-Edge Blue Safety Reset Arbitration *)
IF bSafetyResetPulse AND (NOT bPrevSafetyResetPulse) THEN
    IF bSafetyEStop_ChA AND bSafetyEStop_ChB AND bLightCurtainFront_ChA AND bLightCurtainFront_ChB AND bLightCurtainRear_ChA AND bLightCurtainRear_ChB AND bSafetyGateDoors_ChA AND bSafetyGateDoors_ChB THEN
        bSIF_EStop_DiscFault := FALSE;
        bSIF_AOPDFront_DiscFault := FALSE;
        bSIF_AOPDRear_DiscFault := FALSE;
        bSIF_GuardDoors_DiscFault := FALSE;
        bSIF_DualValve_DiscFault := FALSE;
        bSIF_WedgeLocks_DiscFault := FALSE;
        bSIF_BolsterClamp_DiscFault := FALSE;
        bSIF_BrakeTestFault := FALSE;
        bSIF_DualValveCycleCheckOK := TRUE;
        bSIF_OverTonnageHardwareTrip := FALSE;
        bSIF_SLS_SpeedViolation := FALSE;
        bSafetyTripLatched := FALSE;
    END_IF;
END_IF;
bPrevSafetyResetPulse := bSafetyResetPulse;

bSafetyPermissiveOK := bSIF_EStop_Healthy AND bSIF_AOPDFront_Healthy AND bSIF_AOPDRear_Healthy AND bSIF_GuardDoors_Healthy AND bSIF_BolsterClamp_Healthy AND (NOT bSafetyTripLatched);
bCmdDualSafetyValveOut := bSafetyPermissiveOK AND ((iPackMLState = 3) OR (iPackMLState = 6) OR (iPackMLState = 7) OR (iPackMLState = 12) OR (iPackMLState = 14) OR (iPackMLState = 16));
bCmdWedgeLockEngage := (NOT bSafetyPermissiveOK) OR (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);
bCmdSafeTorqueOff := (NOT bSafetyPermissiveOK) OR (iPackMLState = 8) OR (iPackMLState = 9);

(* ============================================================================================================ *)
(* PHASE 7: ROLLING 50-STROKE SPC (Cp/Cpk/NELSON RULES), REGEN ENERGY & 32-BIT BIT-PACKED TELEMETRY             *)
(* ============================================================================================================ *)
(* --- 7.1 KINETIC ENERGY RECOVERY & DC-BUS REGENERATION BALANCE [kJ] --- *)
rInstantPower_kW := (rMainServoTorque_Pct * 0.01) * 1850.0 * (ABS(rCmdMainServoSpeed_deg_s) / 180.0);
IF (iPackMLState = 6) AND (rVotedCrankAngle_deg > 185.0) AND (rMainServoTorque_Pct < 0.0) THEN
    rRegenEnergyPerStroke_kJ := rRegenEnergyPerStroke_kJ + (ABS(rInstantPower_kW) * rTs_sec * 0.88);
    rTotalRegenEnergy_kJ := rTotalRegenEnergy_kJ + (ABS(rInstantPower_kW) * rTs_sec * 0.88);
END_IF;

(* --- 7.2 50-STROKE CIRCULAR SPC BUFFER UPDATE ON TDC STROKE COMPLETION --- *)
IF bStrokeWrapPulse AND (iPackMLState = 6) THEN
    arrSPC_Tonnage_kN[iSPC_HeadIdx] := rStrokePeakTonnage_kN;
    arrSPC_BDCPos_mm[iSPC_HeadIdx] := rStrokeBDCActual_mm;
    arrSPC_CushForce_kN[iSPC_HeadIdx] := rStrokePeakCushForce_kN;
    arrSPC_TransXErr_mm[iSPC_HeadIdx] := rStrokePeakXErr_mm;
    arrSPC_StrokeRate_spm[iSPC_HeadIdx] := rActualStrokeRate_spm;
    arrSPC_EccMomX_kNm[iSPC_HeadIdx] := rAbsEccMomentX_kNm;
    iSPC_HeadIdx := (iSPC_HeadIdx + 1) MOD 50;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
    IF (rStrokePeakTonnage_kN <= 24500.0) AND (rStrokePeakXErr_mm <= 0.10) AND (NOT bALM_DOUBLE_BLANK_HH_Active) THEN
        udiTotalStrokeCount := udiTotalStrokeCount + 1;
    ELSE
        udiScrapRejectCount := udiScrapRejectCount + 1;
    END_IF;
    (* Reset intra-stroke peak latches for next stroke *)
    rStrokePeakTonnage_kN := 0.0;
    rStrokePeakCushForce_kN := 0.0;
    rStrokePeakXErr_mm := 0.0;
    rRegenEnergyPerStroke_kJ := 0.0;

    (* Compute Rolling 50-Stroke Mean, StdDev, Cp & Cpk for Total Forming Tonnage [kN] *)
    rTempSumA := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rTempSumA := rTempSumA + arrSPC_Tonnage_kN[iLoopIdx];
    END_FOR;
    rSPC_TonMean_kN := rTempSumA / 50.0;
    rTempSumB := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rTempVarA := arrSPC_Tonnage_kN[iLoopIdx] - rSPC_TonMean_kN;
        rTempSumB := rTempSumB + (rTempVarA * rTempVarA);
    END_FOR;
    rSPC_TonStd_kN := MAX(1.0, SQRT(rTempSumB / 49.0));
    (* USL = 24000 kN, LSL = 12000 kN *)
    rSPC_TonCp := (24000.0 - 12000.0) / (6.0 * rSPC_TonStd_kN);
    rTempVarB := (24000.0 - rSPC_TonMean_kN) / (3.0 * rSPC_TonStd_kN);
    rTempVarC := (rSPC_TonMean_kN - 12000.0) / (3.0 * rSPC_TonStd_kN);
    rSPC_TonnageCpk := LIMIT(0.0, MIN(rTempVarB, rTempVarC), 5.0);

    (* Compute Rolling 50-Stroke Mean, StdDev, Cp & Cpk for BDC Repeatability [mm] *)
    rTempSumA := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rTempSumA := rTempSumA + arrSPC_BDCPos_mm[iLoopIdx];
    END_FOR;
    rSPC_BDCMean_mm := rTempSumA / 50.0;
    rTempSumB := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rTempVarA := arrSPC_BDCPos_mm[iLoopIdx] - rSPC_BDCMean_mm;
        rTempSumB := rTempSumB + (rTempVarA * rTempVarA);
    END_FOR;
    rSPC_BDCStd_mm := MAX(0.002, SQRT(rTempSumB / 49.0));
    (* USL = 800.12 mm, LSL = 799.88 mm *)
    rSPC_BDCCp := (800.12 - 799.88) / (6.0 * rSPC_BDCStd_mm);
    rTempVarB := (800.12 - rSPC_BDCMean_mm) / (3.0 * rSPC_BDCStd_mm);
    rTempVarC := (rSPC_BDCMean_mm - 799.88) / (3.0 * rSPC_BDCStd_mm);
    rSPC_BDCPosCpk := LIMIT(0.0, MIN(rTempVarB, rTempVarC), 5.0);

    (* Compute Rolling 50-Stroke Die Cushion Force & Transfer X Sync Averages *)
    rTempSumA := 0.0;
    rTempSumB := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rTempSumA := rTempSumA + arrSPC_CushForce_kN[iLoopIdx];
        rTempSumB := rTempSumB + arrSPC_TransXErr_mm[iLoopIdx];
    END_FOR;
    rSPC_CushMean_kN := rTempSumA / 50.0;
    rSPC_TransXMean_mm := rTempSumB / 50.0;
    rTempSumB := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        rTempVarA := arrSPC_CushForce_kN[iLoopIdx] - rSPC_CushMean_kN;
        rTempSumB := rTempSumB + (rTempVarA * rTempVarA);
    END_FOR;
    rSPC_CushStd_kN := MAX(0.5, SQRT(rTempSumB / 49.0));
    rSPC_CushCpk := LIMIT(0.0, MIN((440.0 - rSPC_CushMean_kN) / (3.0 * rSPC_CushStd_kN), (rSPC_CushMean_kN - 360.0) / (3.0 * rSPC_CushStd_kN)), 5.0);

    (* Nelson Run-Rules 1, 2, 3 & OEE Quality/Performance Updates *)
    bSPC_NelsonRule1 := ABS(arrSPC_Tonnage_kN[(iSPC_HeadIdx + 49) MOD 50] - rSPC_TonMean_kN) > (3.0 * rSPC_TonStd_kN);
    (* Nelson Rule 2: 9 consecutive points on the same side of the rolling mean *)
    bSPC_NelsonRule2 := FALSE;
    rTempSumA := 0.0;
    rTempSumB := 0.0;
    FOR iLoopIdx := 0 TO 8 DO
        rTempVarA := arrSPC_Tonnage_kN[(iSPC_HeadIdx + 49 - iLoopIdx) MOD 50];
        IF rTempVarA > rSPC_TonMean_kN THEN
            rTempSumA := rTempSumA + 1.0;
        ELSIF rTempVarA < rSPC_TonMean_kN THEN
            rTempSumB := rTempSumB + 1.0;
        END_IF;
    END_FOR;
    IF (rTempSumA >= 9.0) OR (rTempSumB >= 9.0) THEN
        bSPC_NelsonRule2 := TRUE;
    END_IF;
    (* Nelson Rule 3: 6 consecutive points monotonically increasing or decreasing *)
    bSPC_NelsonRule3 := FALSE;
    rTempSumA := 0.0;
    rTempSumB := 0.0;
    FOR iLoopIdx := 0 TO 4 DO
        rTempVarA := arrSPC_Tonnage_kN[(iSPC_HeadIdx + 49 - iLoopIdx) MOD 50];
        rTempVarB := arrSPC_Tonnage_kN[(iSPC_HeadIdx + 48 - iLoopIdx) MOD 50];
        IF rTempVarA > rTempVarB THEN
            rTempSumA := rTempSumA + 1.0;
        ELSIF rTempVarA < rTempVarB THEN
            rTempSumB := rTempSumB + 1.0;
        END_IF;
    END_FOR;
    IF (rTempSumA >= 5.0) OR (rTempSumB >= 5.0) THEN
        bSPC_NelsonRule3 := TRUE;
    END_IF;
    IF (udiTotalStrokeCount + udiScrapRejectCount) > 0 THEN
        rOEE_Quality_Pct := (UDINT_TO_REAL(udiTotalStrokeCount) / UDINT_TO_REAL(udiTotalStrokeCount + udiScrapRejectCount)) * 100.0;
    END_IF;
    rOEE_Performance_Pct := LIMIT(0.0, (rActualStrokeRate_spm / MAX(1.0, rTargetStrokeRate_spm)) * 100.0, 100.0);
END_IF;

(* --- 7.3 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS (DWORD 0..5) --- *)
(* Telemetry Word 0: PackML State [0..4], Mode [5..7], SubPhase [8..17], Safety & Motion Bits [18..31] *)
dwTelemetryWord0 := INT_TO_DWORD(iPackMLState) AND 16#0000001F;
dwTelemetryWord0 := dwTelemetryWord0 OR SHL(INT_TO_DWORD(iPackMLMode) AND 16#00000007, 5);
dwTelemetryWord0 := dwTelemetryWord0 OR SHL(INT_TO_DWORD(iSubPhaseStep) AND 16#000003FF, 8);
IF bReadyForAuto THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00040000; END_IF;
IF bCycleRunning THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00080000; END_IF;
IF bAtTopDeadCenter THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00100000; END_IF;
IF bAtBottomDeadCenter THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00200000; END_IF;
IF bSafetyPermissiveOK THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00400000; END_IF;
IF bCmdDualSafetyValveOut THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00800000; END_IF;
IF bCmdWedgeLockEngage THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#01000000; END_IF;
IF bCmdSafeTorqueOff THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#02000000; END_IF;
IF bCmdSafeLimitedSpeed THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#04000000; END_IF;
IF bSafetyTripLatched THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#08000000; END_IF;
IF bTransferCollisionWindowSafe THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#10000000; END_IF;
IF bAlarmActive THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#20000000; END_IF;
IF bCriticalTripAlarm THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#40000000; END_IF;
IF bTMR_CriticalLoss THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#80000000; END_IF;

(* Telemetry Word 1: 10-Triad 2oo3 TMR Channel Fault Bits [0..29] & Degraded Flag [30..31] *)
dwTelemetryWord1 := 0;
IF bTMR_SlidePos_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000001; END_IF;
IF bTMR_SlidePos_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000002; END_IF;
IF bTMR_SlidePos_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000004; END_IF;
IF bTMR_CrankAngle_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000008; END_IF;
IF bTMR_CrankAngle_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000010; END_IF;
IF bTMR_CrankAngle_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000020; END_IF;
IF bTMR_CushPress_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000040; END_IF;
IF bTMR_CushPress_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000080; END_IF;
IF bTMR_CushPress_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000100; END_IF;
IF bTMR_TransX_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000200; END_IF;
IF bTMR_TransX_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000400; END_IF;
IF bTMR_TransX_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00000800; END_IF;
IF bTMR_TransZ_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00001000; END_IF;
IF bTMR_TransZ_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00002000; END_IF;
IF bTMR_TransZ_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00004000; END_IF;
IF bTMR_HydSys_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00008000; END_IF;
IF bTMR_HydSys_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00010000; END_IF;
IF bTMR_HydSys_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00020000; END_IF;
IF bTMR_CornerFL_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00040000; END_IF;
IF bTMR_CornerFL_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00080000; END_IF;
IF bTMR_CornerFL_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00100000; END_IF;
IF bTMR_CornerFR_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00200000; END_IF;
IF bTMR_CornerFR_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00400000; END_IF;
IF bTMR_CornerFR_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00800000; END_IF;
IF bTMR_CornerRL_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#01000000; END_IF;
IF bTMR_CornerRL_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#02000000; END_IF;
IF bTMR_CornerRL_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#04000000; END_IF;
IF bTMR_CornerRR_FaultA THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#08000000; END_IF;
IF bTMR_CornerRR_FaultB THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#10000000; END_IF;
IF bTMR_CornerRR_FaultC THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#20000000; END_IF;
IF iTMR_DegradedTriadCount > 0 THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#40000000; END_IF;
IF bTMR_CriticalLoss THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#80000000; END_IF;

(* Telemetry Word 2: 32-Bit ISA-18.2 Active Alarm Bitmask (Tags 101..132) *)
dwTelemetryWord2 := 0;
IF bALM_TOTAL_TONNAGE_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000001; END_IF;
IF bALM_TOTAL_TONNAGE_H_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000002; END_IF;
IF bALM_CORNER_FL_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000004; END_IF;
IF bALM_CORNER_FR_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000008; END_IF;
IF bALM_CORNER_RL_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000010; END_IF;
IF bALM_CORNER_RR_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000020; END_IF;
IF bALM_ECC_MOMENT_X_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000040; END_IF;
IF bALM_ECC_MOMENT_Y_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000080; END_IF;
IF bALM_CUSH_PRESS_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000100; END_IF;
IF bALM_CUSH_PRESS_LL_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000200; END_IF;
IF bALM_CUSH_N2_L_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000400; END_IF;
IF bALM_CUSH_N2_H_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000800; END_IF;
IF bALM_TRANS_X_SYNC_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00001000; END_IF;
IF bALM_TRANS_X_SYNC_H_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00002000; END_IF;
IF bALM_TRANS_Z_SYNC_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00004000; END_IF;
IF bALM_TRANS_Z_SYNC_H_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00008000; END_IF;
IF bALM_HYD_SYS_LL_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00010000; END_IF;
IF bALM_HYD_SYS_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00020000; END_IF;
IF bALM_SERVO_TORQUE_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00040000; END_IF;
IF bALM_DC_BUS_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00080000; END_IF;
IF bALM_DC_BUS_LL_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00100000; END_IF;
IF bALM_MOTOR_TEMP_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00200000; END_IF;
IF bALM_MOTOR_TEMP_H_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00400000; END_IF;
IF bALM_ECC_BRG_TEMP_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00800000; END_IF;
IF bALM_GEAR_LUBE_LL_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#01000000; END_IF;
IF bALM_COUNTERBAL_LL_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#02000000; END_IF;
IF bALM_COUNTERBAL_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#04000000; END_IF;
IF bALM_DIE_LUBE_L_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#08000000; END_IF;
IF bALM_DOUBLE_BLANK_HH_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#10000000; END_IF;
IF bALM_CROWN_TEMP_H_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#20000000; END_IF;
IF bALM_SPC_TONNAGE_CPK_L_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#40000000; END_IF;
IF bALM_SPC_BDC_CPK_L_Active THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#80000000; END_IF;

(* Telemetry Word 3: 32-Bit ISA-18.2 Unacknowledged Alarm Latch Bitmask *)
dwTelemetryWord3 := 0;
IF bALM_TOTAL_TONNAGE_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000001; END_IF;
IF bALM_TOTAL_TONNAGE_H_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000002; END_IF;
IF bALM_CORNER_FL_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000004; END_IF;
IF bALM_CORNER_FR_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000008; END_IF;
IF bALM_CORNER_RL_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000010; END_IF;
IF bALM_CORNER_RR_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000020; END_IF;
IF bALM_ECC_MOMENT_X_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000040; END_IF;
IF bALM_ECC_MOMENT_Y_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000080; END_IF;
IF bALM_CUSH_PRESS_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000100; END_IF;
IF bALM_CUSH_PRESS_LL_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000200; END_IF;
IF bALM_CUSH_N2_L_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000400; END_IF;
IF bALM_CUSH_N2_H_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00000800; END_IF;
IF bALM_TRANS_X_SYNC_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00001000; END_IF;
IF bALM_TRANS_X_SYNC_H_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00002000; END_IF;
IF bALM_TRANS_Z_SYNC_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00004000; END_IF;
IF bALM_TRANS_Z_SYNC_H_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00008000; END_IF;
IF bALM_HYD_SYS_LL_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00010000; END_IF;
IF bALM_HYD_SYS_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00020000; END_IF;
IF bALM_SERVO_TORQUE_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00040000; END_IF;
IF bALM_DC_BUS_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00080000; END_IF;
IF bALM_DC_BUS_LL_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00100000; END_IF;
IF bALM_MOTOR_TEMP_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00200000; END_IF;
IF bALM_MOTOR_TEMP_H_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00400000; END_IF;
IF bALM_ECC_BRG_TEMP_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#00800000; END_IF;
IF bALM_GEAR_LUBE_LL_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#01000000; END_IF;
IF bALM_COUNTERBAL_LL_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#02000000; END_IF;
IF bALM_COUNTERBAL_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#04000000; END_IF;
IF bALM_DIE_LUBE_L_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#08000000; END_IF;
IF bALM_DOUBLE_BLANK_HH_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#10000000; END_IF;
IF bALM_CROWN_TEMP_H_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#20000000; END_IF;
IF bALM_SPC_TONNAGE_CPK_L_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#40000000; END_IF;
IF bALM_SPC_BDC_CPK_L_Unack THEN dwTelemetryWord3 := dwTelemetryWord3 OR 16#80000000; END_IF;

(* Telemetry Word 4: 5-Station Die Part Tracking, Missing-Part Faults & Transfer Phase *)
dwTelemetryWord4 := INT_TO_DWORD(iTransferCyclePhase) AND 16#00000007;
IF bStn1_PartTracked THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000008; END_IF;
IF bStn1_MissingPartFault THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000100; END_IF;
IF bStn2_PartTracked THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000010; END_IF;
IF bStn2_MissingPartFault THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000200; END_IF;
IF bStn3_PartTracked THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000020; END_IF;
IF bStn3_MissingPartFault THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000400; END_IF;
IF bStn4_PartTracked THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000040; END_IF;
IF bStn4_MissingPartFault THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000800; END_IF;
IF bStn5_PartTracked THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00000080; END_IF;
IF bStn5_MissingPartFault THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00001000; END_IF;
IF bTransferPartConfirmed THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00002000; END_IF;
IF bSPC_NelsonRule1 THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00004000; END_IF;
IF bSIF_DualValveCycleCheckOK THEN dwTelemetryWord4 := dwTelemetryWord4 OR 16#00008000; END_IF;
dwTelemetryWord4 := dwTelemetryWord4 OR SHL(INT_TO_DWORD(iActiveDieRecipeID) AND 16#0000FFFF, 16);

(* Telemetry Word 5: 32-Bit Production Stroke Counter & OEE Quality Byte *)
dwTelemetryWord5 := (UDINT_TO_DWORD(udiTotalStrokeCount) AND 16#00FFFFFF) OR SHL(REAL_TO_DWORD(rOEE_Quality_Pct) AND 16#000000FF, 24);

END_FUNCTION_BLOCK
