"""
Phase 0: Variable Declarations (VAR_INPUT, VAR_OUTPUT, VAR) for
FB_Automotive_EV_Battery_CellToPack_LaserWelding_OCT
"""
from p0_config import FB_NAME, banner


def build_vars() -> str:
    parts = []
    parts.append(f"FUNCTION_BLOCK {FB_NAME}\n")
    parts.append(banner(
        "LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE - IEC 61131-3 PRODUCTION CONTROLLER",
        "DOMAIN: AUTOMOTIVE & EV BATTERY CELL-TO-PACK (CTP) HIGH-SPEED LASER BUSBAR WELDING & OCT"
    ))
    parts.append(
        "(* CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION:                                                           *)\n"
        "(*   1. High-Power Fiber Laser    : 6.0 kW Single-Mode Yb-Fiber Laser @ 1070 [nm] Wavelength (TEM00, M2 < 1.1)   *)\n"
        "(*   2. 2D Galvanometer Scanner   : 1 kHz High-Speed Wobble Scanning Head (Circular, Infinity, Sine, Spiral)     *)\n"
        "(*   3. In-Line Coaxial OCT       : 50 kHz Low-Coherence Interferometry Keyhole Depth & Seam Profilometer [um]   *)\n"
        "(*   4. Clamping Matrix           : 4-Zone Pneumatic Clamping Bank with Strain-Gauge Force Feedback [kN]         *)\n"
        "(*   5. Dual In-Line Pyrometers   : Coaxial Two-Color Melt Pool [deg C] & Off-Axis High-Speed Spatter Detector   *)\n"
        "(*   6. Shielding Gas & Cross-Jet : Argon/N2 Mass Flow Regulation [L/min] & Protective Air-Knife [bar]           *)\n"
        "(*   7. Safety Instrumented System: ISO 13849-1 Cat 4 PL e & IEC 60825-1 Class 4 Active Laser Enclosure Interlock*)\n"
        "(* ============================================================================================================ *)\n\n"
    )

    # -------------------------------------------------------------------------
    # VAR_INPUT
    # -------------------------------------------------------------------------
    parts.append("VAR_INPUT\n")
    parts.append("    (* === SYSTEM CLOCK, AUTOMATION MASTER COMMANDS & PACKML INTERFACE === *)\n")
    inputs = [
        ("bEnableCell", "BOOL", "FALSE", "Master station automation enable permissive command [bool]"),
        ("lrScanTime_ms", "LREAL", "2.0", "Deterministic PLC cyclic task scan execution period [ms]"),
        ("bCmdStart", "BOOL", "FALSE", "PackML cycle start pushbutton command [bool]"),
        ("bCmdStop", "BOOL", "FALSE", "PackML controlled cycle stop sequence request [bool]"),
        ("bCmdHold", "BOOL", "FALSE", "PackML active process hold request command [bool]"),
        ("bCmdUnhold", "BOOL", "FALSE", "PackML process unhold resume execution command [bool]"),
        ("bCmdSuspend", "BOOL", "FALSE", "PackML upstream cell starve / downstream pack block suspend [bool]"),
        ("bCmdUnsuspend", "BOOL", "FALSE", "PackML unsuspend resume production command [bool]"),
        ("bCmdReset", "BOOL", "FALSE", "PackML fault reset and system clearing trigger [bool]"),
        ("bCmdAbort", "BOOL", "FALSE", "PackML emergency software abort command [bool]"),
        ("bCmdClear", "BOOL", "FALSE", "PackML clear faults from aborted state command [bool]"),
        ("bMpcAutoMode", "BOOL", "TRUE", "Enable receding-horizon MPC closed-loop keyhole control [bool]"),
        ("iRecipeID", "INT", "201", "Cell-to-Pack recipe selector (201=Blade LFP CTP, 202=4680 Matrix CTP) [id]"),
        ("bPackCarrierPresent", "BOOL", "FALSE", "Battery pack carrier pallet clamped in precision datum nest [bool]"),
        ("bPackBarcodeValid", "BOOL", "FALSE", "MES RFID & 2D DataMatrix pack trace verification valid [bool]"),
        ("iTotalWeldJoints", "INT", "32", "Total laser busbar tab weld joints configured per pack [count]"),
        ("iWobblePatternSelect", "INT", "1", "Wobble trajectory type (1=Circle, 2=Infinity/Eight, 3=Transverse Sine, 4=Spiral) [id]"),

        ("    (* === 2oo3 TMR TRIAD 1: 6 kW FIBER LASER OUTPUT POWER PHOTODIODES [kW] === *)", None, None, None),
        ("lrLaserPwr_ChA_kW", "LREAL", "0.0", "Fiber laser source optical output monitor Channel A [kW]"),
        ("lrLaserPwr_ChB_kW", "LREAL", "0.0", "Fiber laser source optical output monitor Channel B [kW]"),
        ("lrLaserPwr_ChC_kW", "LREAL", "0.0", "Fiber laser source optical output monitor Channel C [kW]"),
        ("bLaserPwrOk_ChA", "BOOL", "TRUE", "Laser power monitor Channel A calibration & circuit health OK [bool]"),
        ("bLaserPwrOk_ChB", "BOOL", "TRUE", "Laser power monitor Channel B calibration & circuit health OK [bool]"),
        ("bLaserPwrOk_ChC", "BOOL", "TRUE", "Laser power monitor Channel C calibration & circuit health OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 2: COAXIAL OCT KEYHOLE DEPTH MEASUREMENT [um] === *)", None, None, None),
        ("lrOctDepth_ChA_um", "LREAL", "0.0", "OCT coaxial keyhole capillary penetration depth Channel A [um]"),
        ("lrOctDepth_ChB_um", "LREAL", "0.0", "OCT coaxial keyhole capillary penetration depth Channel B [um]"),
        ("lrOctDepth_ChC_um", "LREAL", "0.0", "OCT coaxial keyhole capillary penetration depth Channel C [um]"),
        ("bOctDepthOk_ChA", "BOOL", "TRUE", "OCT interferometer Channel A signal-to-noise ratio SNR OK [bool]"),
        ("bOctDepthOk_ChB", "BOOL", "TRUE", "OCT interferometer Channel B signal-to-noise ratio SNR OK [bool]"),
        ("bOctDepthOk_ChC", "BOOL", "TRUE", "OCT interferometer Channel C signal-to-noise ratio SNR OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 3: COAXIAL TWO-COLOR MELT POOL PYROMETER [deg C] === *)", None, None, None),
        ("lrMeltPyro_ChA_degC", "LREAL", "25.0", "Coaxial two-color fast infrared pyrometer Channel A [deg C]"),
        ("lrMeltPyro_ChB_degC", "LREAL", "25.0", "Coaxial two-color fast infrared pyrometer Channel B [deg C]"),
        ("lrMeltPyro_ChC_degC", "LREAL", "25.0", "Coaxial two-color fast infrared pyrometer Channel C [deg C]"),
        ("bMeltPyroOk_ChA", "BOOL", "TRUE", "Coaxial melt pool pyrometer Channel A sensor health OK [bool]"),
        ("bMeltPyroOk_ChB", "BOOL", "TRUE", "Coaxial melt pool pyrometer Channel B sensor health OK [bool]"),
        ("bMeltPyroOk_ChC", "BOOL", "TRUE", "Coaxial melt pool pyrometer Channel C sensor health OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 4: SHIELDING GAS SUPPLY FLOW RATE [L/min] === *)", None, None, None),
        ("lrShieldGasFlow_ChA_Lpm", "LREAL", "0.0", "Coaxial Argon shielding gas mass flowmeter Channel A [L/min]"),
        ("lrShieldGasFlow_ChB_Lpm", "LREAL", "0.0", "Coaxial Argon shielding gas mass flowmeter Channel B [L/min]"),
        ("lrShieldGasFlow_ChC_Lpm", "LREAL", "0.0", "Coaxial Argon shielding gas mass flowmeter Channel C [L/min]"),
        ("bShieldGasFlowOk_ChA", "BOOL", "TRUE", "Shielding gas mass flowmeter Channel A calibration valid [bool]"),
        ("bShieldGasFlowOk_ChB", "BOOL", "TRUE", "Shielding gas mass flowmeter Channel B calibration valid [bool]"),
        ("bShieldGasFlowOk_ChC", "BOOL", "TRUE", "Shielding gas mass flowmeter Channel C calibration valid [bool]"),

        ("    (* === 2oo3 TMR TRIAD 5: CLAMPING MATRIX ZONE 1 STRAIN-GAUGE LOAD CELL [kN] === *)", None, None, None),
        ("lrClampForceZ1_ChA_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 1 load cell Channel A [kN]"),
        ("lrClampForceZ1_ChB_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 1 load cell Channel B [kN]"),
        ("lrClampForceZ1_ChC_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 1 load cell Channel C [kN]"),
        ("bClampForceZ1Ok_ChA", "BOOL", "TRUE", "Clamping Zone 1 load cell Channel A bridge excitation OK [bool]"),
        ("bClampForceZ1Ok_ChB", "BOOL", "TRUE", "Clamping Zone 1 load cell Channel B bridge excitation OK [bool]"),
        ("bClampForceZ1Ok_ChC", "BOOL", "TRUE", "Clamping Zone 1 load cell Channel C bridge excitation OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 6: CLAMPING MATRIX ZONE 2 STRAIN-GAUGE LOAD CELL [kN] === *)", None, None, None),
        ("lrClampForceZ2_ChA_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 2 load cell Channel A [kN]"),
        ("lrClampForceZ2_ChB_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 2 load cell Channel B [kN]"),
        ("lrClampForceZ2_ChC_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 2 load cell Channel C [kN]"),
        ("bClampForceZ2Ok_ChA", "BOOL", "TRUE", "Clamping Zone 2 load cell Channel A bridge excitation OK [bool]"),
        ("bClampForceZ2Ok_ChB", "BOOL", "TRUE", "Clamping Zone 2 load cell Channel B bridge excitation OK [bool]"),
        ("bClampForceZ2Ok_ChC", "BOOL", "TRUE", "Clamping Zone 2 load cell Channel C bridge excitation OK [bool]"),

        ("    (* === ADDITIONAL CLAMPING MATRIX & POSITION SENSORS === *)", None, None, None),
        ("lrClampForceZ3_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 3 load cell feedback [kN]"),
        ("lrClampForceZ4_kN", "LREAL", "0.0", "Pneumatic clamping matrix Zone 4 load cell feedback [kN]"),
        ("lrClampLvdtPos_mm", "LREAL", "0.0", "Pneumatic clamping bridge tool LVDT stroke displacement [mm]"),
        ("bClampToolingLocked", "BOOL", "FALSE", "Pneumatic clamp toggle lock mechanical over-center confirmed [bool]"),

        ("    (* === IN-LINE OPTICAL COHERENCE TOMOGRAPHY (OCT) SURFACE PROFILOMETRY === *)", None, None, None),
        ("lrOctPreWeldSeamGap_um", "LREAL", "0.0", "OCT pre-weld scan measured busbar-to-tab micro-gap [um]"),
        ("lrOctPreWeldStepHeight_um", "LREAL", "0.0", "OCT pre-weld scan measured joint elevation step mismatch [um]"),
        ("lrOctPostWeldBeadHeight_um", "LREAL", "0.0", "OCT post-weld scan top bead crown topography height [um]"),
        ("lrOctPostWeldBeadWidth_um", "LREAL", "0.0", "OCT post-weld scan fusion seam width [um]"),
        ("lrOctPostWeldUndercut_um", "LREAL", "0.0", "OCT post-weld scan measured surface undercut depression [um]"),
        ("iOctPinholeCount", "INT", "0", "OCT post-weld surface pore / blowout defect count [count]"),

        ("    (* === 2D GALVO SCAN HEAD, LASER SOURCE & OPTICS FEEDBACK === *)", None, None, None),
        ("lrGalvoEncPosX_mm", "LREAL", "0.0", "Galvanometer X-axis optical encoder position feedback [mm]"),
        ("lrGalvoEncPosY_mm", "LREAL", "0.0", "Galvanometer Y-axis optical encoder position feedback [mm]"),
        ("lrGalvoContourError_um", "LREAL", "0.0", "Galvanometer 2D dynamic vector contour following error [um]"),
        ("lrGalvoMirrorTempX_degC", "LREAL", "24.5", "Galvanometer X-mirror motor core temperature [deg C]"),
        ("lrGalvoMirrorTempY_degC", "LREAL", "24.8", "Galvanometer Y-mirror motor core temperature [deg C]"),
        ("lrOpticCoverGlassTemp_degC", "LREAL", "23.0", "F-theta scanning lens protective cover slide temp [deg C]"),
        ("lrLaserBackReflection_W", "LREAL", "0.0", "Fiber laser core 1070 nm back-reflection monitor [W]"),
        ("lrLaserCavityTemp_degC", "LREAL", "22.0", "Fiber laser diode pump modules mean cavity temperature [deg C]"),
        ("lrLaserChillerTemp_degC", "LREAL", "21.0", "Optics & laser source DI-water chiller supply temperature [deg C]"),
        ("lrLaserChillerFlow_Lpm", "LREAL", "32.0", "Laser source DI-water chiller loop volumetric flow [L/min]"),

        ("    (* === SHIELDING GAS, CROSS-JET & ENCLOSURE ENVIRONMENT === *)", None, None, None),
        ("lrShieldGasPress_bar", "LREAL", "4.8", "Argon shielding gas nozzle supply manifold pressure [bar]"),
        ("lrCrossJetPress_bar", "LREAL", "6.2", "Optics protection laminar air-knife cross-jet pressure [bar]"),
        ("lrEnclosureDiffPress_Pa", "LREAL", "35.0", "Laser safety Class 4 enclosure negative differential pressure [Pa]"),
        ("lrExhaustAirFlow_m3h", "LREAL", "850.0", "Fume extraction HEPA active ventilation volumetric flow [m3/h]"),

        ("    (* === IN-LINE PYROMETERS & THERMAL DETECTORS === *)", None, None, None),
        ("lrSpatterIrSignal_V", "LREAL", "0.0", "Off-axis high-speed IR photodiode spatter ejection voltage [V]"),
        ("lrBusbarSubstrateTemp_degC", "LREAL", "26.0", "Intermetallic substrate heat-affected zone IR temperature [deg C]"),

        ("    (* === RECIPE PROCESS TARGETS & OPERATOR TRIMS === *)", None, None, None),
        ("lrTargetLaserPwr_kW", "LREAL", "4.8", "Recipe target fiber laser emission power [kW]"),
        ("lrTargetWeldVel_mms", "LREAL", "180.0", "Recipe target galvo seam feed travel speed [mm/s]"),
        ("lrTargetKeyholeDepth_um", "LREAL", "1250.0", "Recipe target keyhole capillary penetration depth [um]"),
        ("lrTargetMeltTemp_degC", "LREAL", "1480.0", "Recipe target copper/aluminum melt pool core temp [deg C]"),
        ("lrTargetWobbleFreq_Hz", "LREAL", "650.0", "Recipe target wobble oscillation frequency [Hz]"),
        ("lrTargetWobbleAmp_mm", "LREAL", "0.45", "Recipe target wobble oscillation radius amplitude [mm]"),
        ("lrTargetClampForce_kN", "LREAL", "14.0", "Recipe target total clamping matrix compressive force [kN]"),
        ("lrTargetGasFlow_Lpm", "LREAL", "25.0", "Recipe target coaxial Argon shielding gas flow [L/min]"),
        ("lrManualPwrTrim_kW", "LREAL", "0.0", "Authorized operator manual laser power trim offset [kW]"),
        ("lrManualDepthTrim_um", "LREAL", "0.0", "Authorized operator manual penetration depth offset [um]"),

        ("    (* === ISO 13849-1 CAT 4 PL e & CLASS 4 LASER SAFETY INTERLOCK CHANNELS === *)", None, None, None),
        ("bSafetyEStop_ChA", "BOOL", "TRUE", "Emergency Stop dual-channel NC loop Channel A [bool]"),
        ("bSafetyEStop_ChB", "BOOL", "TRUE", "Emergency Stop dual-channel NC loop Channel B [bool]"),
        ("bSafetyDoorLock_ChA", "BOOL", "TRUE", "Laser enclosure safety guard door interlock Channel A [bool]"),
        ("bSafetyDoorLock_ChB", "BOOL", "TRUE", "Laser enclosure safety guard door interlock Channel B [bool]"),
        ("bSafetyLightCurtain_ChA", "BOOL", "TRUE", "Pack infeed pallet OSSD safety light curtain Channel A [bool]"),
        ("bSafetyLightCurtain_ChB", "BOOL", "TRUE", "Pack infeed pallet OSSD safety light curtain Channel B [bool]"),
        ("bSafetyShutterEdm_ChA", "BOOL", "TRUE", "Fiber laser safety beam shutter EDM contact Channel A [bool]"),
        ("bSafetyShutterEdm_ChB", "BOOL", "TRUE", "Fiber laser safety beam shutter EDM contact Channel B [bool]"),
        ("bSafetyBeamTrap_ChA", "BOOL", "TRUE", "Active laser enclosure beam dump thermal wall Channel A [bool]"),
        ("bSafetyBeamTrap_ChB", "BOOL", "TRUE", "Active laser enclosure beam dump thermal wall Channel B [bool]"),
        ("bSafetyExhaustFlowSwitch", "BOOL", "TRUE", "HEPA fume extraction differential airflow safety switch [bool]"),
        ("bSafetyPneumaticDumpEdm", "BOOL", "TRUE", "Safe pneumatic clamping dump valve spool EDM feedback [bool]"),
        ("bSafetyKeyedResetEdge", "BOOL", "FALSE", "Supervised keyed safety relay manual reset rising edge [bool]"),

        ("    (* === ISA-18.2 ALARM OPERATOR ACKNOWLEDGMENT & SHELVING COMMANDS === *)", None, None, None),
        ("bAlarmAckAll", "BOOL", "FALSE", "Operator HMI global alarm acknowledgment command pulse [bool]"),
        ("bAlarmShelveCmd", "BOOL", "FALSE", "Authorized supervisor temporary alarm shelving command [bool]"),
        ("iAlarmShelveChannel", "INT", "0", "Target alarm channel index (1..24) for shelving [id]"),
    ]
    for name, dtype, init, comment in inputs:
        if dtype is None:
            parts.append(f"\n{name}\n")
        else:
            parts.append(f"    {name:<30} : {dtype:<8} := {init:<8}; (* {comment} *)\n")
    parts.append("END_VAR\n\n")

    # -------------------------------------------------------------------------
    # VAR_OUTPUT
    # -------------------------------------------------------------------------
    parts.append("VAR_OUTPUT\n")
    outputs = [
        ("    (* === ACTUATOR CONTROL & MOTION COMMAND OUTPUTS === *)", None, None, None),
        ("lrCmdLaserPower_kW", "LREAL", "0.0", "Commanded fiber laser analog/EtherCAT emission power [kW]"),
        ("lrCmdLaserPulseFreq_kHz", "LREAL", "0.0", "Commanded laser power modulation pulse frequency [kHz]"),
        ("lrCmdGalvoPosX_mm", "LREAL", "0.0", "Commanded 2D galvanometer scanner X-axis trajectory setpoint [mm]"),
        ("lrCmdGalvoPosY_mm", "LREAL", "0.0", "Commanded 2D galvanometer scanner Y-axis trajectory setpoint [mm]"),
        ("lrCmdGalvoVelocity_mms", "LREAL", "0.0", "Commanded galvanometer linear seam welding feed velocity [mm/s]"),
        ("lrCmdWobbleFreq_Hz", "LREAL", "0.0", "Commanded multi-pattern wobble oscillation frequency [Hz]"),
        ("lrCmdWobbleAmp_mm", "LREAL", "0.0", "Commanded multi-pattern wobble oscillation amplitude [mm]"),
        ("lrCmdOpticFocusShift_um", "LREAL", "0.0", "Commanded dynamic focal shift collimator position [um]"),
        ("lrCmdGasValve_pct", "LREAL", "0.0", "Commanded coaxial Argon mass flow proportional valve [%]"),
        ("lrCmdGasFlow_Lpm", "LREAL", "0.0", "Commanded coaxial shielding gas mass flow rate setpoint [L/min]"),
        ("lrCmdClampPressZ1_bar", "LREAL", "0.0", "Commanded clamping matrix Zone 1 proportional pressure [bar]"),
        ("lrCmdClampPressZ2_bar", "LREAL", "0.0", "Commanded clamping matrix Zone 2 proportional pressure [bar]"),
        ("lrCmdClampPressZ3_bar", "LREAL", "0.0", "Commanded clamping matrix Zone 3 proportional pressure [bar]"),
        ("lrCmdClampPressZ4_bar", "LREAL", "0.0", "Commanded clamping matrix Zone 4 proportional pressure [bar]"),
        ("bCmdLaserEmissionEnable", "BOOL", "FALSE", "Hardware safety gate permissive for 6 kW laser emission [bool]"),
        ("bCmdLaserShutterOpen", "BOOL", "FALSE", "Command to open fiber laser optical safety beam shutter [bool]"),
        ("bCmdCrossJetAirSolenoid", "BOOL", "FALSE", "Command to energize optics protection cross-jet air knife [bool]"),
        ("bCmdClampDownstroke", "BOOL", "FALSE", "Command to extend pneumatic multi-zone clamping tooling [bool]"),
        ("bCmdClampLockSolenoid", "BOOL", "FALSE", "Command to engage pneumatic clamp mechanical toggle lock [bool]"),
        ("bCmdPalletNestLock", "BOOL", "FALSE", "Command to lock battery pack pallet locating pins [bool]"),
        ("bCmdFumeExtractorHigh", "BOOL", "FALSE", "Command high-capacity HEPA laser fume extraction boost [bool]"),

        ("    (* === PACKML CONTROLLER STATE, KPI & OBSERVATION SIGNALS === *)", None, None, None),
        ("iPackML_State", "INT", "2", "Active PackML machine state code (1..17, 2=STOPPED, 6=EXECUTE) [id]"),
        ("iPackML_SubStep", "INT", "0", "Deterministic sub-phase execution sequence inside EXECUTE [id]"),
        ("iActiveWeldJoint", "INT", "0", "Currently welding Cell-to-Pack busbar joint index (1..32) [count]"),
        ("lrVotedLaserPwr_kW", "LREAL", "0.0", "2oo3 TMR voted fiber laser source optical output power [kW]"),
        ("lrVotedOctDepth_um", "LREAL", "0.0", "2oo3 TMR voted coaxial OCT keyhole capillary penetration [um]"),
        ("lrVotedMeltTemp_degC", "LREAL", "25.0", "2oo3 TMR voted coaxial melt pool core peak temperature [deg C]"),
        ("lrVotedGasFlow_Lpm", "LREAL", "0.0", "2oo3 TMR voted coaxial Argon shielding gas flow rate [L/min]"),
        ("lrVotedClampForceZ1_kN", "LREAL", "0.0", "2oo3 TMR voted clamping matrix Zone 1 load cell force [kN]"),
        ("lrVotedClampForceZ2_kN", "LREAL", "0.0", "2oo3 TMR voted clamping matrix Zone 2 load cell force [kN]"),
        ("lrTotalClampForce_kN", "LREAL", "0.0", "Sum of all 4 clamping matrix zone compressive forces [kN]"),
        ("lrObsKeyholeDepth_um", "LREAL", "0.0", "State-space observer estimated keyhole capillary depth [um]"),
        ("lrObsMeltTemp_degC", "LREAL", "25.0", "State-space observer estimated melt pool temperature [deg C]"),
        ("lrObsHazTemp_degC", "LREAL", "25.0", "State-space observer estimated busbar HAZ temperature [deg C]"),
        ("lrJointPulseEnergy_J", "LREAL", "0.0", "Integrated laser energy delivered to active weld joint [J]"),
        ("lrMpcObjectiveCost", "LREAL", "0.0", "Receding-horizon MPC quadratic cost performance index [cost]"),
        ("lrCycleDuration_s", "LREAL", "0.0", "Total active battery pack busbar welding cycle time [s]"),
        ("lrCellOeePercent_pct", "LREAL", "100.0", "Rolling cell Overall Equipment Effectiveness metric [%]"),

        ("    (* === PROCESS SAFETY, ALARM SUMMARY & QUALITY VERDICT === *)", None, None, None),
        ("bSafetyTripLatched", "BOOL", "FALSE", "ISO 13849-1 Cat 4 PL e laser safety trip latched flag [bool]"),
        ("bSafetyResetRequired", "BOOL", "FALSE", "Supervised keyed safety relay reset required status [bool]"),
        ("bLaserInterlockPermissive", "BOOL", "FALSE", "Class 4 laser safety enclosure interlock permissive [bool]"),
        ("bAnyCriticalAlarmP1", "BOOL", "FALSE", "ISA-18.2 Priority 1 Critical trip alarm active [bool]"),
        ("bAnyHighAlarmP2", "BOOL", "FALSE", "ISA-18.2 Priority 2 High warning alarm active [bool]"),
        ("iActiveAlarmCount", "INT", "0", "Total number of active unacknowledged/latched alarms [count]"),
        ("lrSpcDepthCpk", "LREAL", "1.67", "Rolling 50-pack keyhole penetration depth capability Cpk [index]"),
        ("lrSpcEnergyCpk", "LREAL", "1.67", "Rolling 50-pack busbar joint laser pulse energy Cpk [index]"),
        ("lrSpcTempCpk", "LREAL", "1.67", "Rolling 50-pack melt pool peak temperature Cpk [index]"),
        ("lrSpcClampCpk", "LREAL", "1.67", "Rolling 50-pack multi-zone clamping force Cpk [index]"),
        ("lrSpcGapCpk", "LREAL", "1.67", "Rolling 50-pack pre-weld joint micro-gap Cpk [index]"),
        ("lrSpcBeadCpk", "LREAL", "1.67", "Rolling 50-pack post-weld top bead height Cpk [index]"),
        ("bPackWeldQualityPass", "BOOL", "FALSE", "Comprehensive 32-joint CTP laser weld inspection pass [bool]"),

        ("    (* === 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & STATUS REGISTERS === *)", None, None, None),
        ("dwTelemetryReg01_Tmr", "DWORD", "16#00000000", "Bit-packed 2oo3 TMR triad health & degradation modes [bits]"),
        ("dwTelemetryReg02_Mpc", "DWORD", "16#00000000", "Bit-packed State-Space observer & MPC solver status [bits]"),
        ("dwTelemetryReg03_PackML", "DWORD", "16#00000000", "Bit-packed PackML machine states & cycle substeps [bits]"),
        ("dwTelemetryReg04_Laser", "DWORD", "16#00000000", "Bit-packed 6 kW fiber laser & 2D galvo scanner word [bits]"),
        ("dwTelemetryReg05_OctClamp", "DWORD", "16#00000000", "Bit-packed OCT interferometer & clamping matrix word [bits]"),
        ("dwTelemetryReg06_Alarms", "DWORD", "16#00000000", "Bit-packed ISA-18.2 active alarm channels 1..24 [bits]"),
        ("dwTelemetryReg07_Safety", "DWORD", "16#00000000", "Bit-packed Cat 4 PL e laser safety SIF loop channels [bits]"),
        ("dwTelemetryReg08_SpcOee", "DWORD", "16#00000000", "Bit-packed 50-pack SPC Cpk & OEE statistical flags [bits]"),
    ]
    for name, dtype, init, comment in outputs:
        if dtype is None:
            parts.append(f"\n{name}\n")
        else:
            parts.append(f"    {name:<30} : {dtype:<8} := {init:<12}; (* {comment} *)\n")
    parts.append("END_VAR\n\n")

    # -------------------------------------------------------------------------
    # VAR (Internal variables)
    # -------------------------------------------------------------------------
    parts.append("VAR\n")
    parts.append("    (* === SYSTEM TIMING, CYCLIC SCAN NORMALIZATION & FIRST SCAN === *)\n")
    parts.append("    bFirstScanDone                 : BOOL     := FALSE;       (* First scan initialization flag [bool] *)\n")
    parts.append("    udiScanCounter                 : UDINT    := 0;           (* Total PLC scan executions [count] *)\n")
    parts.append("    lrDt_s                         : LREAL    := 0.002;       (* Normalized scan delta time in seconds [s] *)\n")
    parts.append("    iLoopIdx                       : INT      := 0;           (* General vector loop index *)\n")
    parts.append("    iLoopJ                         : INT      := 0;           (* Secondary loop index *)\n")
    parts.append("    iLoopK                         : INT      := 0;           (* Horizon step loop index *)\n\n")

    # 6 TMR Triads
    triads = [
        ("LaserPwr", "Fiber Laser Output Power [kW]", "0.15", "80.0"),
        ("OctDepth", "OCT Keyhole Capillary Depth [um]", "45.0", "50.0"),
        ("MeltPyro", "Coaxial Melt Pool Pyrometer [deg C]", "40.0", "60.0"),
        ("GasFlow", "Shielding Gas Mass Flow Rate [L/min]", "1.80", "120.0"),
        ("ClampForceZ1", "Clamping Matrix Zone 1 Load Cell [kN]", "0.35", "100.0"),
        ("ClampForceZ2", "Clamping Matrix Zone 2 Load Cell [kN]", "0.35", "100.0"),
    ]
    parts.append("    (* === PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING STRUCTURES (6 TRIADS) === *)\n")
    for tname, tdesc, tol, tout in triads:
        parts.append(f"    (* Triad: {tdesc} *)\n")
        parts.append(f"    lrTmr{tname}_Tol              : LREAL    := {tol}; (* Discrepancy tolerance for {tdesc} *)\n")
        parts.append(f"    lrTmr{tname}_Timeout_ms       : LREAL    := {tout}; (* Discrepancy debounce timer limit [ms] *)\n")
        parts.append(f"    lrTmr{tname}_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)\n")
        parts.append(f"    lrTmr{tname}_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)\n")
        parts.append(f"    lrTmr{tname}_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)\n")
        parts.append(f"    bTmr{tname}_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)\n")
        parts.append(f"    bTmr{tname}_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)\n")
        parts.append(f"    bTmr{tname}_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)\n")
        parts.append(f"    iTmr{tname}_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Fallback, 0=TriadFail *)\n")
        parts.append(f"    lrTmr{tname}_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)\n")
        parts.append(f"    lrTmr{tname}_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)\n")
        parts.append(f"    lrTmr{tname}_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)\n")
        parts.append(f"    lrTmr{tname}_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)\n")
        parts.append(f"    lrTmr{tname}_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)\n")
        parts.append(f"    lrTmr{tname}_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)\n")
        parts.append(f"    bTmr{tname}_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)\n")

    # Discrete State-Space Matrices & Vectors (8x8)
    parts.append("\n    (* === PHASE 2: 8x8 FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MATRICES & VECTORS === *)\n")
    parts.append("    (* State Vector x[1..8]:                                                                         *)\n")
    parts.append("    (*   x[1]=KeyholeDepth[um], x[2]=MeltPoolTemp[degC], x[3]=HazTemp[degC], x[4]=JointGap[um],      *)\n")
    parts.append("    (*   x[5]=ClampForce[kN], x[6]=GasBoundaryPress[bar], x[7]=GalvoContourErr[um], x[8]=OpticTempRise[degC]*)\n")
    parts.append("    matA_Nom                       : ARRAY[1..8, 1..8] OF LREAL; (* Nominal discrete dynamic state matrix A [dimless] *)\n")
    parts.append("    matB_Nom                       : ARRAY[1..8, 1..8] OF LREAL; (* Nominal discrete input actuation matrix B [phys/u] *)\n")
    parts.append("    matC_Obs                       : ARRAY[1..8, 1..8] OF LREAL; (* State-to-measurement observation matrix C [y/x] *)\n")
    parts.append("    matD_Obs                       : ARRAY[1..8, 1..8] OF LREAL; (* Direct feedthrough matrix D [y/u] *)\n")
    parts.append("    matL_Gain                      : ARRAY[1..8, 1..8] OF LREAL; (* Luenberger innovation feedback gain matrix L [x/y] *)\n")
    parts.append("    matA_Dyn                       : ARRAY[1..8, 1..8] OF LREAL; (* Parameter-varying discrete state matrix A(k) *)\n")
    parts.append("    matB_Dyn                       : ARRAY[1..8, 1..8] OF LREAL; (* Parameter-varying discrete input matrix B(k) *)\n")
    parts.append("    vecX_Est                       : ARRAY[1..8] OF LREAL;       (* State estimate vector x_hat[1..8] *)\n")
    parts.append("    vecX_Next                      : ARRAY[1..8] OF LREAL;       (* Propagated state vector x_hat[k+1] *)\n")
    parts.append("    vecX_Ref                       : ARRAY[1..8] OF LREAL;       (* Reference trajectory target vector x_ref[1..8] *)\n")
    parts.append("    vecY_Meas                      : ARRAY[1..8] OF LREAL;       (* Sensor measurement vector y_meas[1..8] *)\n")
    parts.append("    vecY_Hat                       : ARRAY[1..8] OF LREAL;       (* Estimated output vector y_hat[1..8] *)\n")
    parts.append("    vecInnov                       : ARRAY[1..8] OF LREAL;       (* Measurement innovation residual vector [y-y_hat] *)\n")
    parts.append("    vecU_Act                       : ARRAY[1..8] OF LREAL;       (* Applied plant control input vector u[k] *)\n")
    parts.append("    vecU_Prev                      : ARRAY[1..8] OF LREAL;       (* Previous step actuation control vector u[k-1] *)\n")
    parts.append("    lrObsResidualNorm              : LREAL    := 0.0;            (* Euclidean norm of measurement innovation ||e|| *)\n")
    parts.append("    lrKeyholeAbsorptionEta         : LREAL    := 0.85;           (* 1070 nm fiber laser keyhole optical absorption *)\n")
    parts.append("    lrThermalCouplingAlpha         : LREAL    := 1.0;            (* Substrate intermetallic thermal diffusion gain *)\n")
    parts.append("    lrWobblePlasmaCoupling         : LREAL    := 1.0;            (* Wobble plume shielding suppression efficiency *)\n")

    # Receding-Horizon MPC Optimization (N=8)
    parts.append("\n    (* === PHASE 3: RECEDING-HORIZON MPC QUADRATIC MATRICES & TRAJECTORY HORIZON BUFFERS === *)\n")
    parts.append("    matQ_State                     : ARRAY[1..8, 1..8] OF LREAL; (* Quadratic state deviation penalty matrix Q *)\n")
    parts.append("    matP_Term                      : ARRAY[1..8, 1..8] OF LREAL; (* Terminal Riccati state penalty matrix P *)\n")
    parts.append("    matR_Input                     : ARRAY[1..8, 1..8] OF LREAL; (* Actuator move-suppression penalty matrix R *)\n")
    parts.append("    vecU_Min                       : ARRAY[1..8] OF LREAL;       (* Lower actuator physical saturation bounds *)\n")
    parts.append("    vecU_Max                       : ARRAY[1..8] OF LREAL;       (* Upper actuator physical saturation bounds *)\n")
    parts.append("    vecDU_Max                      : ARRAY[1..8] OF LREAL;       (* Actuator slew rate limits per scan [unit/scan] *)\n")
    parts.append("    matU_Horizon                   : ARRAY[0..7, 1..8] OF LREAL; (* Control input sequence U[0..7, 1..8] *)\n")
    parts.append("    matX_Horizon                   : ARRAY[0..8, 1..8] OF LREAL; (* State prediction trajectory X[0..8, 1..8] *)\n")
    parts.append("    matE_Horizon                   : ARRAY[0..8, 1..8] OF LREAL; (* State tracking error horizon E[0..8, 1..8] *)\n")
    parts.append("    matLambda                      : ARRAY[0..8, 1..8] OF LREAL; (* Adjoint costate vector horizon Lambda[0..8, 1..8] *)\n")
    parts.append("    matGradU                       : ARRAY[0..7, 1..8] OF LREAL; (* Objective gradient dJ/dU[0..7, 1..8] *)\n")
    parts.append("    lrMpcStepSize                  : LREAL    := 0.0035;         (* Projected gradient descent step size alpha *)\n")
    parts.append("    iMpcIter                       : INT      := 0;              (* PGD iteration counter (1..4) *)\n")
    parts.append("    lrMpcStageCost                 : LREAL    := 0.0;            (* Stage tracking quadratic cost *)\n")
    parts.append("    lrMpcTermCost                  : LREAL    := 0.0;            (* Terminal state quadratic cost *)\n")
    parts.append("    lrMpcMoveCost                  : LREAL    := 0.0;            (* Slew rate suppression quadratic cost *)\n")
    parts.append("    lrMpcBumplessTrack_u1          : LREAL    := 0.0;            (* Bumpless transfer tracking filter for Laser Pwr *)\n")
    parts.append("    lrMpcBumplessTrack_u2          : LREAL    := 0.0;            (* Bumpless transfer tracking filter for Galvo Vel *)\n")

    # 2D Galvo Wobble Trajectory Internal Registers
    parts.append("\n    (* === 2D GALVO WOBBLE TRAJECTORY GENERATION INTERNAL REGISTERS === *)\n")
    parts.append("    lrWobbleTheta_rad              : LREAL    := 0.0;   (* Active wobble trajectory angle in radians [rad] *)\n")
    parts.append("    lrWobbleDeltaX_mm              : LREAL    := 0.0;   (* Dynamic X-axis wobble offset from centerline [mm] *)\n")
    parts.append("    lrWobbleDeltaY_mm              : LREAL    := 0.0;   (* Dynamic Y-axis wobble offset from centerline [mm] *)\n")
    parts.append("    lrSeamCenterlineX_mm           : LREAL    := 0.0;   (* Active busbar seam centerline X position [mm] *)\n")
    parts.append("    lrSeamCenterlineY_mm           : LREAL    := 0.0;   (* Active busbar seam centerline Y position [mm] *)\n")
    parts.append("    lrSeamLength_mm                : LREAL    := 22.0;  (* Total linear length of individual tab weld seam [mm] *)\n")
    parts.append("    lrSeamProgress_mm              : LREAL    := 0.0;   (* Linear travel distance completed on active joint [mm] *)\n")

    # Joint Array & Tab Data Buffers (1..32 tabs)
    parts.append("\n    (* === CELL-TO-PACK 32-JOINT INSPECTION & TELEMETRY ARRAYS === *)\n")
    parts.append("    arrJointKeyholeDepth_um        : ARRAY[1..32] OF LREAL; (* Mean keyhole depth per joint [um] *)\n")
    parts.append("    arrJointPulseEnergy_J          : ARRAY[1..32] OF LREAL; (* Integrated laser pulse energy [J] *)\n")
    parts.append("    arrJointMeltTemp_degC          : ARRAY[1..32] OF LREAL; (* Peak melt pool temperature per joint [deg C] *)\n")
    parts.append("    arrJointPreWeldGap_um          : ARRAY[1..32] OF LREAL; (* Pre-weld OCT measured gap width [um] *)\n")
    parts.append("    arrJointPostWeldBead_um        : ARRAY[1..32] OF LREAL; (* Post-weld OCT top bead crown height [um] *)\n")
    parts.append("    arrJointQualityPass            : ARRAY[1..32] OF BOOL;  (* Individual tab quality pass verdict [bool] *)\n")
    parts.append("    bAllJointsQualityOk            : BOOL     := FALSE; (* Summary pass over all 32 busbar welds *)\n")
    parts.append("    lrJointWeldTimer_ms            : LREAL    := 0.0;   (* Per-busbar tab laser weld dwell timer [ms] *)\n")
    parts.append("    lrJointWeldEnergyAcc_J         : LREAL    := 0.0;   (* Energy accumulator for active busbar joint [J] *)\n")
    parts.append("    lrJointPeakTemp_degC           : LREAL    := 25.0;  (* Peak melt pool temp recorded for active joint *)\n")
    parts.append("    lrJointPeakDepth_um            : LREAL    := 0.0;   (* Peak keyhole depth recorded for active joint *)\n")

    # PackML FSM Control & Sequencing
    parts.append("\n    (* === PHASE 4: PACKML DETERMINISTIC 17-STATE FSM VARIABLES & TIMERS === *)\n")
    parts.append("    iPackML_PrevState              : INT      := 2;     (* Previous scan PackML state for transition edge *)\n")
    parts.append("    lrStateDwellTimer_ms           : LREAL    := 0.0;   (* Current PackML state elapsed dwell [ms] *)\n")
    parts.append("    lrSubStepTimer_ms              : LREAL    := 0.0;   (* Sub-phase execution dwell timer [ms] *)\n")
    parts.append("    lrCycleTimer_ms                : LREAL    := 0.0;   (* Total active pack welding cycle timer [ms] *)\n")
    parts.append("    udiPacksCompleted              : UDINT    := 0;     (* Total battery pack assemblies processed [count] *)\n")
    parts.append("    udiPacksGood                   : UDINT    := 0;     (* Total battery packs passing quality inspection [count] *)\n")
    parts.append("    udiPacksScrap                  : UDINT    := 0;     (* Total rejected / rework battery packs [count] *)\n")

    # ISA-18.2 Process Alarms (24 Channels)
    parts.append("\n    (* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ARRAYS (24 CHANNELS) === *)\n")
    parts.append("    arrAlmActive                   : ARRAY[1..24] OF BOOL;       (* Debounced active alarm status [bool] *)\n")
    parts.append("    arrAlmLatched                  : ARRAY[1..24] OF BOOL;       (* Latched alarm status awaiting ack [bool] *)\n")
    parts.append("    arrAlmAcked                    : ARRAY[1..24] OF BOOL;       (* Operator acknowledged alarm flag [bool] *)\n")
    parts.append("    arrAlmShelved                  : ARRAY[1..24] OF BOOL;       (* Operator temporarily shelved alarm [bool] *)\n")
    parts.append("    arrAlmTier                     : ARRAY[1..24] OF INT;        (* 0=Norm, 1=LL, 2=L, 3=H, 4=HH [tier] *)\n")
    parts.append("    arrAlmPriority                 : ARRAY[1..24] OF INT;        (* 1=Crit(P1), 2=High(P2), 3=Med(P3), 4=Diag *)\n")
    parts.append("    arrAlmOnDelay_ms               : ARRAY[1..24] OF LREAL;      (* Trip on-delay debounce accumulator [ms] *)\n")
    parts.append("    arrAlmOffDelay_ms              : ARRAY[1..24] OF LREAL;      (* Clear off-delay debounce accumulator [ms] *)\n")
    parts.append("    arrAlmShelveTimer_ms           : ARRAY[1..24] OF LREAL;      (* Elapsed shelving duration timer [ms] *)\n")
    parts.append("    arrAlmEscalateTimer_ms         : ARRAY[1..24] OF LREAL;      (* Unacknowledged priority escalation timer [ms] *)\n")
    parts.append("    arrAlmBlinkBit                 : ARRAY[1..24] OF BOOL;       (* 1 Hz flashing indicator bit for HMI *)\n")
    parts.append("    lrAlmBlinkTimer_ms             : LREAL    := 0.0;            (* 1 Hz flash clock timer accumulator [ms] *)\n")

    # ISO 13849-1 Cat 4 PL e Safety Variables
    parts.append("\n    (* === PHASE 6: ISO 13849-1 CAT 4 PL e SIF DUAL-CHANNEL DISCREPANCY TIMERS === *)\n")
    parts.append("    lrSifEStopDiscTimer_ms         : LREAL    := 0.0;   (* E-Stop dual-channel discrepancy timer [ms] *)\n")
    parts.append("    lrSifDoorDiscTimer_ms          : LREAL    := 0.0;   (* Door interlock dual-channel discrepancy timer [ms] *)\n")
    parts.append("    lrSifCurtainDiscTimer_ms       : LREAL    := 0.0;   (* Light curtain dual-channel discrepancy timer [ms] *)\n")
    parts.append("    lrSifShutterDiscTimer_ms       : LREAL    := 0.0;   (* Laser shutter EDM dual-channel discrepancy timer [ms] *)\n")
    parts.append("    lrSifBeamTrapDiscTimer_ms      : LREAL    := 0.0;   (* Active beam trap dual-channel discrepancy timer [ms] *)\n")
    parts.append("    bSifEStopOk                    : BOOL     := FALSE; (* Dual-channel E-Stop safety circuit healthy [bool] *)\n")
    parts.append("    bSifDoorOk                     : BOOL     := FALSE; (* Dual-channel door interlock circuit healthy [bool] *)\n")
    parts.append("    bSifCurtainOk                  : BOOL     := FALSE; (* Dual-channel light curtain safety circuit healthy [bool] *)\n")
    parts.append("    bSifShutterEdmOk               : BOOL     := FALSE; (* Laser beam shutter dual EDM feedback healthy [bool] *)\n")
    parts.append("    bSifBeamTrapOk                 : BOOL     := FALSE; (* Active laser beam enclosure barrier healthy [bool] *)\n")
    parts.append("    bSifExhaustOk                  : BOOL     := FALSE; (* HEPA fume extraction differential airflow healthy [bool] *)\n")
    parts.append("    bSifPneumaticSafeOk            : BOOL     := FALSE; (* Clamping pneumatic safety dump spool healthy [bool] *)\n")
    parts.append("    bPrevSafetyKeyedReset          : BOOL     := FALSE; (* Edge detector memory for keyed safety reset *)\n")
    parts.append("    bSifChannelFault               : BOOL     := FALSE; (* Dual-channel cross-short / discrepancy fault [bool] *)\n")

    # Rolling 50-Pack Circular SPC Buffers & Statistics
    parts.append("\n    (* === PHASE 7: ROLLING 50-PACK STATISTICAL PROCESS CONTROL (SPC) BUFFERS === *)\n")
    parts.append("    arrSpcDepth_um                 : ARRAY[1..50] OF LREAL; (* Mean keyhole penetration depth buffer [um] *)\n")
    parts.append("    arrSpcEnergy_J                 : ARRAY[1..50] OF LREAL; (* Laser weld joint pulse energy buffer [J] *)\n")
    parts.append("    arrSpcMeltTemp_degC            : ARRAY[1..50] OF LREAL; (* Peak melt pool core temperature buffer [deg C] *)\n")
    parts.append("    arrSpcClampForce_kN            : ARRAY[1..50] OF LREAL; (* Multi-zone clamping compressive force buffer [kN] *)\n")
    parts.append("    arrSpcJointGap_um              : ARRAY[1..50] OF LREAL; (* Pre-weld OCT joint micro-gap buffer [um] *)\n")
    parts.append("    arrSpcBeadHeight_um            : ARRAY[1..50] OF LREAL; (* Post-weld top bead crown height buffer [um] *)\n")
    parts.append("    iSpcWriteIdx                   : INT      := 1;     (* Circular write pointer (1..50) [id] *)\n")
    parts.append("    iSpcSampleCount                : INT      := 0;     (* Valid populated SPC samples (0..50) [count] *)\n")
    parts.append("    bSpcRecordTrigger              : BOOL     := FALSE; (* Single-scan trigger on pack completion [bool] *)\n")
    parts.append("    lrSpcMean                      : LREAL    := 0.0;   (* Statistical accumulator mean value *)\n")
    parts.append("    lrSpcVar                       : LREAL    := 0.0;   (* Statistical accumulator variance value *)\n")
    parts.append("    lrSpcStdDev                    : LREAL    := 0.0;   (* Statistical sample standard deviation *)\n")
    parts.append("    lrSpcCpu                       : LREAL    := 0.0;   (* Upper process capability index Cpu *)\n")
    parts.append("    lrSpcCpl                       : LREAL    := 0.0;   (* Lower process capability index Cpl *)\n")
    parts.append("    lrSpcClampForceCpk             : LREAL    := 1.67;  (* Clamping force process capability index Cpk *)\n")
    parts.append("    lrSpcGapCpk                    : LREAL    := 1.67;  (* Pre-weld joint micro-gap capability index Cpk *)\n")
    parts.append("    bSpcWesternElectricAlert       : BOOL     := FALSE; (* Nelson / Western Electric SPC rule alert [bool] *)\n")

    # Overall Equipment Effectiveness (OEE) Counters
    parts.append("\n    (* === OVERALL EQUIPMENT EFFECTIVENESS (OEE) CALCULATION TIMERS === *)\n")
    parts.append("    lrTotalRunTime_s               : LREAL    := 0.0;   (* Cumulative productive execution run time [s] *)\n")
    parts.append("    lrTotalDowntime_s              : LREAL    := 0.0;   (* Cumulative station downtime and fault time [s] *)\n")
    parts.append("    lrOeeAvailability              : LREAL    := 1.0;   (* Availability ratio (RunTime / PlannedTime) *)\n")
    parts.append("    lrOeePerformance               : LREAL    := 1.0;   (* Performance ratio (IdealCycle / ActualCycle) *)\n")
    parts.append("    lrOeeQuality                   : LREAL    := 1.0;   (* Quality ratio (GoodPacks / TotalPacks) *)\n")

    parts.append("END_VAR\n\n")
    return "".join(parts)


if __name__ == "__main__":
    text = build_vars()
    print(f"p1_vars chars: {len(text):,}")
