"""
Phase 0: Variable Declarations (VAR_INPUT, VAR_OUTPUT, VAR) for
FB_Automotive_EV_BatteryPack_LaserBusbarWelding_Dispensing
"""
from p0_config import FB_NAME, banner


def build_vars() -> str:
    parts = []
    parts.append(f"FUNCTION_BLOCK {FB_NAME}\n")
    parts.append(banner(
        "LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - IEC 61131-3 PRODUCTION CONTROLLER",
        "DOMAIN: AUTOMOTIVE EV BATTERY PACK LASER BUSBAR WELDING & GAP FILLER DISPENSING CELL"
    ))
    parts.append(
        "(* ASSET ARCHITECTURE SUMMARY:                                                                                 *)\n"
        "(*   1. Fiber Laser Subsystem     : 6.0 kW Continuous/Modulated Yb-Fiber Laser @ 1070 [nm] Wavelength          *)\n"
        "(*   2. 3D Galvo Scan Head        : High-Dynamic X/Y/Z Galvo Scanner with Dynamic Focal Shift [um]             *)\n"
        "(*   3. Melt Pool & Keyhole Optics: Coaxial Dual-Wavelength Pyrometer [deg C] & OCT Keyhole Depth [um]         *)\n"
        "(*   4. Thermal Paste Extrusion   : Dual-Component 1:1 Polyurethane Gap Filler Pumps [bar], [mL/s]             *)\n"
        "(*   5. 6-Axis Articulated Robot  : Synchronized Dispensing Path Execution & EtherCAT Safe Motion [mm/s]       *)\n"
        "(*   6. Module Clamping Tooling   : Pneumatic Precision Clamp Bank with 2oo3 LVDT [mm] & Force [kN] Voting    *)\n"
        "(*   7. Safety Instrumented System: ISO 13849-1 Cat 4 PL e & IEC 60825-1 Class 4 Laser Enclosure Interlocks   *)\n"
        "(* ============================================================================================================ *)\n\n"
    )

    # -------------------------------------------------------------------------
    # VAR_INPUT
    # -------------------------------------------------------------------------
    parts.append("VAR_INPUT\n")
    parts.append("    (* === SYSTEM CLOCK, MODE COMMANDS & PACKML OPERATOR INTERFACE === *)\n")
    inputs = [
        ("bEnableCell", "BOOL", "FALSE", "Master cell automation enable command [bool]"),
        ("lrScanTime_ms", "LREAL", "2.0", "Deterministic PLC cyclic task scan period [ms]"),
        ("bCmdStart", "BOOL", "FALSE", "PackML operator cycle start pushbutton [bool]"),
        ("bCmdStop", "BOOL", "FALSE", "PackML controlled cycle stop command [bool]"),
        ("bCmdHold", "BOOL", "FALSE", "PackML process hold request command [bool]"),
        ("bCmdUnhold", "BOOL", "FALSE", "PackML process unhold resume command [bool]"),
        ("bCmdSuspend", "BOOL", "FALSE", "PackML upstream/downstream starve suspend command [bool]"),
        ("bCmdUnsuspend", "BOOL", "FALSE", "PackML unsuspend resume command [bool]"),
        ("bCmdReset", "BOOL", "FALSE", "PackML fault reset / clear command [bool]"),
        ("bCmdAbort", "BOOL", "FALSE", "PackML immediate abort command [bool]"),
        ("bCmdClear", "BOOL", "FALSE", "PackML aborted state clear command [bool]"),
        ("bMpcAutoMode", "BOOL", "TRUE", "Enable receding-horizon MPC closed-loop control vs manual trim [bool]"),
        ("iRecipeID", "INT", "101", "Active EV battery module recipe selector (101=24S-Prismatic, 102=4680-Cylindrical) [id]"),
        ("bModulePalletPresent", "BOOL", "FALSE", "Battery module carrier pallet locked in datum nest sensor [bool]"),
        ("bModuleBarcodeValid", "BOOL", "FALSE", "MES RFID/DataMatrix cell trace barcode verification valid [bool]"),
        ("iTargetBusbarTabs", "INT", "24", "Total busbar-to-cell terminal weld joints per module [count]"),

        ("    (* === 2oo3 TMR TRIAD 1: PNEUMATIC CLAMP LVDT POSITION SENSORS [mm] === *)", None, None, None),
        ("lrClampLvdtPos_ChA_mm", "LREAL", "0.0", "Pneumatic clamp tooling LVDT Channel A displacement [mm]"),
        ("lrClampLvdtPos_ChB_mm", "LREAL", "0.0", "Pneumatic clamp tooling LVDT Channel B displacement [mm]"),
        ("lrClampLvdtPos_ChC_mm", "LREAL", "0.0", "Pneumatic clamp tooling LVDT Channel C displacement [mm]"),
        ("bClampLvdtOk_ChA", "BOOL", "TRUE", "Clamp LVDT Channel A hardware/NAMUR health bit [bool]"),
        ("bClampLvdtOk_ChB", "BOOL", "TRUE", "Clamp LVDT Channel B hardware/NAMUR health bit [bool]"),
        ("bClampLvdtOk_ChC", "BOOL", "TRUE", "Clamp LVDT Channel C hardware/NAMUR health bit [bool]"),

        ("    (* === 2oo3 TMR TRIAD 2: CLAMPING FORCE LOAD CELLS [kN] === *)", None, None, None),
        ("lrClampForce_ChA_kN", "LREAL", "0.0", "Pneumatic module clamp load cell Channel A force [kN]"),
        ("lrClampForce_ChB_kN", "LREAL", "0.0", "Pneumatic module clamp load cell Channel B force [kN]"),
        ("lrClampForce_ChC_kN", "LREAL", "0.0", "Pneumatic module clamp load cell Channel C force [kN]"),
        ("bClampForceOk_ChA", "BOOL", "TRUE", "Clamp load cell Channel A bridge excitation OK [bool]"),
        ("bClampForceOk_ChB", "BOOL", "TRUE", "Clamp load cell Channel B bridge excitation OK [bool]"),
        ("bClampForceOk_ChC", "BOOL", "TRUE", "Clamp load cell Channel C bridge excitation OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 3: 6 kW FIBER LASER OUTPUT POWER PHOTODIODES [kW] === *)", None, None, None),
        ("lrLaserPwr_ChA_kW", "LREAL", "0.0", "Fiber laser output photodiode Channel A optical power [kW]"),
        ("lrLaserPwr_ChB_kW", "LREAL", "0.0", "Fiber laser output photodiode Channel B optical power [kW]"),
        ("lrLaserPwr_ChC_kW", "LREAL", "0.0", "Fiber laser output photodiode Channel C optical power [kW]"),
        ("bLaserPwrOk_ChA", "BOOL", "TRUE", "Laser power monitor Channel A calibration valid [bool]"),
        ("bLaserPwrOk_ChB", "BOOL", "TRUE", "Laser power monitor Channel B calibration valid [bool]"),
        ("bLaserPwrOk_ChC", "BOOL", "TRUE", "Laser power monitor Channel C calibration valid [bool]"),

        ("    (* === 2oo3 TMR TRIAD 4: COAXIAL MELT POOL PYROMETER TRIAD [deg C] === *)", None, None, None),
        ("lrMeltPyro_ChA_degC", "LREAL", "25.0", "Coaxial two-color melt pool pyrometer Channel A [deg C]"),
        ("lrMeltPyro_ChB_degC", "LREAL", "25.0", "Coaxial two-color melt pool pyrometer Channel B [deg C]"),
        ("lrMeltPyro_ChC_degC", "LREAL", "25.0", "Coaxial two-color melt pool pyrometer Channel C [deg C]"),
        ("bMeltPyroOk_ChA", "BOOL", "TRUE", "Coaxial melt pool pyrometer Channel A sensor OK [bool]"),
        ("bMeltPyroOk_ChB", "BOOL", "TRUE", "Coaxial melt pool pyrometer Channel B sensor OK [bool]"),
        ("bMeltPyroOk_ChC", "BOOL", "TRUE", "Coaxial melt pool pyrometer Channel C sensor OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 5: GAP FILLER PART-A RESIN MANIFOLD PRESSURE [bar] === *)", None, None, None),
        ("lrResinPressA_ChA_bar", "LREAL", "0.0", "Gap filler Part-A resin manifold pressure transducer A [bar]"),
        ("lrResinPressA_ChB_bar", "LREAL", "0.0", "Gap filler Part-A resin manifold pressure transducer B [bar]"),
        ("lrResinPressA_ChC_bar", "LREAL", "0.0", "Gap filler Part-A resin manifold pressure transducer C [bar]"),
        ("bResinPressAOk_ChA", "BOOL", "TRUE", "Part-A pressure transducer Channel A diagnostic OK [bool]"),
        ("bResinPressAOk_ChB", "BOOL", "TRUE", "Part-A pressure transducer Channel B diagnostic OK [bool]"),
        ("bResinPressAOk_ChC", "BOOL", "TRUE", "Part-A pressure transducer Channel C diagnostic OK [bool]"),

        ("    (* === 2oo3 TMR TRIAD 6: GAP FILLER PART-B HARDENER MANIFOLD PRESSURE [bar] === *)", None, None, None),
        ("lrHardenerPressB_ChA_bar", "LREAL", "0.0", "Gap filler Part-B hardener manifold pressure transducer A [bar]"),
        ("lrHardenerPressB_ChB_bar", "LREAL", "0.0", "Gap filler Part-B hardener manifold pressure transducer B [bar]"),
        ("lrHardenerPressB_ChC_bar", "LREAL", "0.0", "Gap filler Part-B hardener manifold pressure transducer C [bar]"),
        ("bHardenerPressBOk_ChA", "BOOL", "TRUE", "Part-B pressure transducer Channel A diagnostic OK [bool]"),
        ("bHardenerPressBOk_ChB", "BOOL", "TRUE", "Part-B pressure transducer Channel B diagnostic OK [bool]"),
        ("bHardenerPressBOk_ChC", "BOOL", "TRUE", "Part-B pressure transducer Channel C diagnostic OK [bool]"),

        ("    (* === ADDITIONAL PROCESS TELEMETRY, LASER OPTICS, DISPENSER & ROBOT FEEDBACK === *)", None, None, None),
        ("lrOctKeyholeDepth_um", "LREAL", "0.0", "Low-coherence OCT optical keyhole penetration depth [um]"),
        ("lrBackReflection_W", "LREAL", "0.0", "Fiber laser back-reflection photodiode power at 1070 nm [W]"),
        ("lrGalvoPosX_mm", "LREAL", "0.0", "3D Galvo scan head X-mirror encoder feedback [mm]"),
        ("lrGalvoPosY_mm", "LREAL", "0.0", "3D Galvo scan head Y-mirror encoder feedback [mm]"),
        ("lrGalvoFocusZ_um", "LREAL", "0.0", "3D Galvo dynamic focal shift lens position [um]"),
        ("lrGalvoFollowErr_um", "LREAL", "0.0", "3D Galvo tracking contour following error [um]"),
        ("lrOpticCoverGlassTemp_degC", "LREAL", "24.0", "Scan head protective window thermal sensor [deg C]"),
        ("lrLaserChillerTemp_degC", "LREAL", "21.0", "Laser source & optics DI-water chiller supply temp [deg C]"),
        ("lrLaserChillerFlow_Lpm", "LREAL", "28.0", "Laser optical cavity cooling water volumetric flow [L/min]"),
        ("lrArgonGasPress_bar", "LREAL", "4.5", "Coaxial shielding Argon gas manifold pressure [bar]"),
        ("lrArgonGasFlow_Lpm", "LREAL", "18.0", "Coaxial Argon nozzle shielding flow rate [L/min]"),
        ("lrCrossJetPress_bar", "LREAL", "5.5", "Optic spatter-protection air knife cross-jet pressure [bar]"),
        ("lrBusbarSeamTemp_degC", "LREAL", "25.0", "Busbar-terminal intermetallic substrate IR temperature [deg C]"),
        ("lrPasteMixerTemp_degC", "LREAL", "32.0", "Static mixer outlet polyurethane thermal paste temp [deg C]"),
        ("lrPasteFlowRateA_mLs", "LREAL", "0.0", "Part-A gear flowmeter instantaneous volumetric flow [mL/s]"),
        ("lrPasteFlowRateB_mLs", "LREAL", "0.0", "Part-B gear flowmeter instantaneous volumetric flow [mL/s]"),
        ("lrPasteBeadMass_g", "LREAL", "0.0", "Integrated thermal gap filler dispensed bead mass [g]"),
        ("lrEnclosureDiffPress_Pa", "LREAL", "25.0", "Class 4 laser enclosure HEPA fume extraction delta-P [Pa]"),
        ("lrRobotTcpVel_mms", "LREAL", "0.0", "6-Axis dispensing robot TCP actual linear velocity [mm/s]"),
        ("lrRobotSyncJitter_ms", "LREAL", "0.2", "EtherCAT distributed clock robot-PLC sync jitter [ms]"),
        ("bRobotInHomePos", "BOOL", "TRUE", "6-Axis dispensing robot safe home position confirmed [bool]"),
        ("bRobotDispenseAck", "BOOL", "FALSE", "6-Axis robot path handshake active acknowledgment [bool]"),
        ("bRobotPathComplete", "BOOL", "FALSE", "6-Axis robot trajectory segment completion pulse [bool]"),
        ("lrTargetWeldPower_kW", "LREAL", "4.2", "Recipe target fiber laser busbar weld power [kW]"),
        ("lrTargetMeltTemp_degC", "LREAL", "1380.0", "Recipe target copper/aluminum melt pool temp [deg C]"),
        ("lrTargetKeyholeDepth_um", "LREAL", "1450.0", "Recipe target keyhole weld penetration depth [um]"),
        ("lrTargetClampForce_kN", "LREAL", "12.5", "Recipe target pneumatic module clamp force [kN]"),
        ("lrTargetPasteTemp_degC", "LREAL", "35.0", "Recipe target gap filler conditioning temperature [deg C]"),
        ("lrTargetPastePressA_bar", "LREAL", "48.0", "Recipe target Part-A extrusion manifold pressure [bar]"),
        ("lrTargetPastePressB_bar", "LREAL", "48.0", "Recipe target Part-B extrusion manifold pressure [bar]"),
        ("lrManualLaserTrim_kW", "LREAL", "0.0", "Manual operator trim laser power offset [kW]"),
        ("lrManualPumpTrim_rpm", "LREAL", "0.0", "Manual operator trim metering pump speed offset [rpm]"),

        ("    (* === ISO 13849-1 CAT 4 PL e & IEC 60825-1 CLASS 4 SAFETY INTERLOCK CHANNELS === *)", None, None, None),
        ("bSafetyEStop_ChA", "BOOL", "TRUE", "Emergency Stop dual-channel NC loop Channel A [bool]"),
        ("bSafetyEStop_ChB", "BOOL", "TRUE", "Emergency Stop dual-channel NC loop Channel B [bool]"),
        ("bSafetyDoorLock_ChA", "BOOL", "TRUE", "Laser enclosure guard door interlock Channel A [bool]"),
        ("bSafetyDoorLock_ChB", "BOOL", "TRUE", "Laser enclosure guard door interlock Channel B [bool]"),
        ("bSafetyLightCurtain_ChA", "BOOL", "TRUE", "Pallet load/unload OSSD light curtain Channel A [bool]"),
        ("bSafetyLightCurtain_ChB", "BOOL", "TRUE", "Pallet load/unload OSSD light curtain Channel B [bool]"),
        ("bSafetyLaserShutterEdm_ChA", "BOOL", "TRUE", "Class 4 laser beam shutter EDM feedback Channel A [bool]"),
        ("bSafetyLaserShutterEdm_ChB", "BOOL", "TRUE", "Class 4 laser beam shutter EDM feedback Channel B [bool]"),
        ("bSafetyBeamTrapOk_ChA", "BOOL", "TRUE", "Active laser enclosure beam-wall continuity Channel A [bool]"),
        ("bSafetyBeamTrapOk_ChB", "BOOL", "TRUE", "Active laser enclosure beam-wall continuity Channel B [bool]"),
        ("bSafetyPneumaticDumpEdm", "BOOL", "TRUE", "Safe pneumatic exhaust dump valve spool EDM [bool]"),
        ("bSafetyRobotStoActive", "BOOL", "FALSE", "6-Axis robot Safe Torque Off (STO) feedback active [bool]"),
        ("bSafetyKeyedReset", "BOOL", "FALSE", "Supervised keyed safety relay manual reset edge [bool]"),

        ("    (* === ISA-18.2 ALARM OPERATOR ACKNOWLEDGMENT & SHELVING === *)", None, None, None),
        ("bAlarmAckAll", "BOOL", "FALSE", "Operator HMI global alarm acknowledgment pulse [bool]"),
        ("bAlarmShelveCmd", "BOOL", "FALSE", "Authorized supervisor temporary P3/P4 alarm shelve [bool]"),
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
        ("    (* === ACTUATOR COMMAND OUTPUTS === *)", None, None, None),
        ("lrCmdLaserPower_kW", "LREAL", "0.0", "Commanded fiber laser analog/EtherCAT power [kW]"),
        ("lrCmdLaserPulseFreq_kHz", "LREAL", "0.0", "Commanded fiber laser modulation frequency [kHz]"),
        ("lrCmdGalvoVelocity_mms", "LREAL", "0.0", "Commanded 3D Galvo wobble/scan velocity [mm/s]"),
        ("lrCmdGalvoFocusZ_um", "LREAL", "0.0", "Commanded 3D Galvo dynamic focal shift offset [um]"),
        ("lrCmdGalvoWobbleAmp_um", "LREAL", "250.0", "Commanded circular/infinity wobble amplitude [um]"),
        ("lrCmdArgonValve_pct", "LREAL", "0.0", "Commanded coaxial Argon proportional valve [%]"),
        ("lrCmdPumpSpeedA_rpm", "LREAL", "0.0", "Commanded Part-A resin servo metering pump speed [rpm]"),
        ("lrCmdPumpSpeedB_rpm", "LREAL", "0.0", "Commanded Part-B hardener servo metering pump speed [rpm]"),
        ("lrCmdNozzleHeater_pct", "LREAL", "0.0", "Commanded dispensing nozzle PID heater duty [%]"),
        ("lrCmdClampValve_bar", "LREAL", "0.0", "Commanded pneumatic proportional clamp pressure [bar]"),
        ("bCmdLaserEmissionEnable", "BOOL", "FALSE", "Hardwired gate permission for 6 kW laser emission [bool]"),
        ("bCmdLaserShutterOpen", "BOOL", "FALSE", "Command to open Class 4 optical safety shutter [bool]"),
        ("bCmdClampLockSolenoid", "BOOL", "FALSE", "Command to actuate module clamping cylinder lock [bool]"),
        ("bCmdDispenseValveOpen", "BOOL", "FALSE", "Command to open 2K static mixer needle dispense valve [bool]"),
        ("bCmdRobotStartPath", "BOOL", "FALSE", "Handshake trigger for 6-axis robot dispensing path [bool]"),
        ("bCmdRobotHoldMotion", "BOOL", "FALSE", "Handshake motion hold to 6-axis robot controller [bool]"),
        ("bCmdPurgeMixerSolvent", "BOOL", "FALSE", "Command for automated static mixer purge cycle [bool]"),
        ("bCmdFumeExtractorHigh", "BOOL", "FALSE", "Command high-speed HEPA laser fume extraction [bool]"),

        ("    (* === PACKML STATE, PROCESS KPI & OBSERVER DIAGNOSTICS === *)", None, None, None),
        ("iPackML_State", "INT", "2", "Active PackML state code (1..17, 2=STOPPED) [id]"),
        ("iPackML_SubStep", "INT", "0", "Granular execution substep inside EXECUTE state [id]"),
        ("iActiveBusbarTab", "INT", "0", "Currently welding busbar-to-cell tab index (0..24) [count]"),
        ("lrVotedClampPos_mm", "LREAL", "0.0", "2oo3 TMR voted pneumatic clamp LVDT position [mm]"),
        ("lrVotedClampForce_kN", "LREAL", "0.0", "2oo3 TMR voted module clamping force [kN]"),
        ("lrVotedLaserPwr_kW", "LREAL", "0.0", "2oo3 TMR voted fiber laser output power [kW]"),
        ("lrVotedMeltTemp_degC", "LREAL", "25.0", "2oo3 TMR voted melt pool peak temperature [deg C]"),
        ("lrVotedPressA_bar", "LREAL", "0.0", "2oo3 TMR voted Part-A resin manifold pressure [bar]"),
        ("lrVotedPressB_bar", "LREAL", "0.0", "2oo3 TMR voted Part-B hardener manifold pressure [bar]"),
        ("lrObsKeyholeDepth_um", "LREAL", "0.0", "State-space observer estimated keyhole depth [um]"),
        ("lrObsViscosity_Pas", "LREAL", "12.5", "Estimated polyurethane gap filler viscosity [Pa*s]"),
        ("lrWeldPulseEnergy_J", "LREAL", "0.0", "Integrated per-tab laser pulse energy [J]"),
        ("lrMixRatioError_pct", "LREAL", "0.0", "Part-A to Part-B volumetric ratio deviation [%]"),
        ("lrMpcObjectiveCost", "LREAL", "0.0", "Receding-horizon MPC quadratic cost function J [cost]"),
        ("lrCycleTime_ms", "LREAL", "0.0", "Measured active battery module cycle duration [ms]"),
        ("lrOeePercentage_pct", "LREAL", "100.0", "Rolling cell Overall Equipment Effectiveness [%]"),

        ("    (* === SAFETY, ALARM & SPC OUTPUT SUMMARY === *)", None, None, None),
        ("bSafetyTripLatched", "BOOL", "FALSE", "ISO 13849-1 Cat 4 PL e safety trip latched [bool]"),
        ("bSafetyResetRequired", "BOOL", "FALSE", "Supervised keyed safety reset required flag [bool]"),
        ("bLaserInterlockPermissive", "BOOL", "FALSE", "Combined Class 4 laser safety permissive status [bool]"),
        ("bAnyCriticalAlarmP1", "BOOL", "FALSE", "ISA-18.2 Priority 1 Critical alarm active [bool]"),
        ("bAnyHighAlarmP2", "BOOL", "FALSE", "ISA-18.2 Priority 2 High alarm active [bool]"),
        ("iActiveAlarmCount", "INT", "0", "Total active unacknowledged/latched ISA-18.2 alarms [count]"),
        ("lrSpcKeyholeCpk", "LREAL", "1.67", "Rolling 50-module keyhole penetration depth Cpk [index]"),
        ("lrSpcEnergyCpk", "LREAL", "1.67", "Rolling 50-module laser pulse energy Cpk [index]"),
        ("lrSpcBeadMassCpk", "LREAL", "1.67", "Rolling 50-module gap filler bead mass Cpk [index]"),
        ("lrSpcMixRatioCpk", "LREAL", "1.67", "Rolling 50-module A:B mix ratio Cpk [index]"),
        ("bModuleQualityPass", "BOOL", "FALSE", "Final battery module weld + dispense quality verdict [bool]"),

        ("    (* === 32-BIT BIT-PACKED TELEMETRY REGISTERS === *)", None, None, None),
        ("dwTelemetryReg01_Tmr", "DWORD", "16#00000000", "Bit-packed 2oo3 TMR triad health & vote modes [bits]"),
        ("dwTelemetryReg02_Mpc", "DWORD", "16#00000000", "Bit-packed State-Space & MPC solver diagnostics [bits]"),
        ("dwTelemetryReg03_PackML", "DWORD", "16#00000000", "Bit-packed PackML state & cycle substep word [bits]"),
        ("dwTelemetryReg04_Laser", "DWORD", "16#00000000", "Bit-packed 6 kW fiber laser & galvo diagnostics [bits]"),
        ("dwTelemetryReg05_Dispense", "DWORD", "16#00000000", "Bit-packed 2K gap filler pump & robot status [bits]"),
        ("dwTelemetryReg06_Alarms", "DWORD", "16#00000000", "Bit-packed ISA-18.2 active alarm channels 1..24 [bits]"),
        ("dwTelemetryReg07_Safety", "DWORD", "16#00000000", "Bit-packed Cat 4 PL e SIF & EDM channel states [bits]"),
        ("dwTelemetryReg08_SpcOee", "DWORD", "16#00000000", "Bit-packed 50-module SPC Cpk & OEE quality flags [bits]"),
    ]
    for name, dtype, init, comment in outputs:
        if dtype is None:
            parts.append(f"\n{name}\n")
        else:
            parts.append(f"    {name:<30} : {dtype:<8} := {init:<12}; (* {comment} *)\n")
    parts.append("END_VAR\n\n")

    # -------------------------------------------------------------------------
    # VAR (INTERNAL)
    # -------------------------------------------------------------------------
    parts.append("VAR\n")
    parts.append("    (* === INITIALIZATION & SCAN DIAGNOSTICS === *)\n")
    parts.append("    bFirstScanDone                 : BOOL     := FALSE; (* First-scan matrix & buffer initialization flag [bool] *)\n")
    parts.append("    lrDt_s                         : LREAL    := 0.002; (* Normalized PLC scan time in seconds [s] *)\n")
    parts.append("    udiScanCounter                 : UDINT    := 0;     (* Monotonic PLC cyclic execution counter [count] *)\n")
    parts.append("    iLoopIdx                       : INT      := 0;     (* General bounded loop iterator [index] *)\n")
    parts.append("    iLoopJ                         : INT      := 0;     (* Secondary matrix column iterator [index] *)\n")
    parts.append("    iLoopK                         : INT      := 0;     (* Horizon step iterator [index] *)\n\n")

    # 6 TMR Triads
    triads = [
        ("Lvdt", "Clamp LVDT Position [mm]", "0.50", "150.0"),
        ("Force", "Clamp Force Load Cell [kN]", "0.40", "150.0"),
        ("LaserPwr", "Fiber Laser Output Power [kW]", "0.18", "100.0"),
        ("MeltPyro", "Coaxial Melt Pool Pyrometer [deg C]", "35.0", "120.0"),
        ("PressA", "Part-A Resin Manifold Pressure [bar]", "1.50", "150.0"),
        ("PressB", "Part-B Hardener Manifold Pressure [bar]", "1.50", "150.0"),
    ]
    parts.append("    (* === PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING STRUCTURES === *)\n")
    for tname, tdesc, tol, tout in triads:
        parts.append(f"    (* Triad: {tdesc} *)\n")
        parts.append(f"    lrTmr{tname}_Tol              : LREAL    := {tol}; (* Discrepancy threshold for {tdesc} *)\n")
        parts.append(f"    lrTmr{tname}_Timeout_ms       : LREAL    := {tout}; (* Discrepancy debounce timer limit [ms] *)\n")
        parts.append(f"    lrTmr{tname}_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)\n")
        parts.append(f"    lrTmr{tname}_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)\n")
        parts.append(f"    lrTmr{tname}_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)\n")
        parts.append(f"    bTmr{tname}_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)\n")
        parts.append(f"    bTmr{tname}_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)\n")
        parts.append(f"    bTmr{tname}_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)\n")
        parts.append(f"    iTmr{tname}_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)\n")
        parts.append(f"    lrTmr{tname}_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)\n")
        parts.append(f"    lrTmr{tname}_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)\n")
        parts.append(f"    lrTmr{tname}_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)\n")
        parts.append(f"    lrTmr{tname}_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)\n")
        parts.append(f"    lrTmr{tname}_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)\n")
        parts.append(f"    lrTmr{tname}_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)\n")
        parts.append(f"    bTmr{tname}_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)\n")

    parts.append("\n    (* === PHASE 2: 8x8 DISCRETE CYBER-PHYSICAL STATE-SPACE OBSERVER MATRICES === *)\n")
    parts.append("    (* State Vector x[1..8]:                                                                         *)\n")
    parts.append("    (*   x[1]=MeltPoolTemp[degC], x[2]=KeyholeDepth[um], x[3]=BusbarThermalDiff[degC],               *)\n")
    parts.append("    (*   x[4]=GalvoFocusErr[um], x[5]=PressA[bar], x[6]=PressB[bar], x[7]=MixerTemp[degC], x[8]=ClampDeflect[mm] *)\n")
    parts.append("    matA_Nom                       : ARRAY[1..8, 1..8] OF LREAL; (* Nominal discrete state matrix A [dimless] *)\n")
    parts.append("    matA_Dyn                       : ARRAY[1..8, 1..8] OF LREAL; (* Gain-scheduled state matrix A(k) [dimless] *)\n")
    parts.append("    matB_Nom                       : ARRAY[1..8, 1..8] OF LREAL; (* Nominal discrete input matrix B [phys/u] *)\n")
    parts.append("    matB_Dyn                       : ARRAY[1..8, 1..8] OF LREAL; (* Gain-scheduled input matrix B(k) [phys/u] *)\n")
    parts.append("    matC_Obs                       : ARRAY[1..8, 1..8] OF LREAL; (* Output observation matrix C [y/x] *)\n")
    parts.append("    matD_Obs                       : ARRAY[1..8, 1..8] OF LREAL; (* Direct feedthrough matrix D [y/u] *)\n")
    parts.append("    matL_Gain                      : ARRAY[1..8, 1..8] OF LREAL; (* Luenberger observer correction gain L *)\n")
    parts.append("    vecX_Est                       : ARRAY[1..8] OF LREAL;       (* Current estimated state vector x_hat[k] *)\n")
    parts.append("    vecX_Next                      : ARRAY[1..8] OF LREAL;       (* Propagated state vector x_hat[k+1] *)\n")
    parts.append("    vecU_Act                       : ARRAY[1..8] OF LREAL;       (* Applied plant control input vector u[k] *)\n")
    parts.append("    vecY_Meas                      : ARRAY[1..8] OF LREAL;       (* Conditioned sensor measurement vector y[k] *)\n")
    parts.append("    vecY_Hat                       : ARRAY[1..8] OF LREAL;       (* Predicted output y_hat[k] = C*x + D*u *)\n")
    parts.append("    vecInnov                       : ARRAY[1..8] OF LREAL;       (* Observer innovation e_y[k] = y_meas - y_hat *)\n")
    parts.append("    lrObsResidualNorm              : LREAL    := 0.0;            (* Euclidean norm of observer innovation *)\n")
    parts.append("    lrThermalCouplingAlpha         : LREAL    := 1.0;            (* Busbar reflectivity/thermal gain factor *)\n")
    parts.append("    lrViscosityArrheniusFactor     : LREAL    := 1.0;            (* Polyurethane Arrhenius viscosity factor *)\n")
    parts.append("    lrKeyholeEfficiencyEta         : LREAL    := 0.82;           (* 1070nm keyhole coupling absorption eta *)\n")

    parts.append("\n    (* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZER (N=8 HORIZON, UNROLLED PGD) === *)\n")
    parts.append("    matQ_State                     : ARRAY[1..8, 1..8] OF LREAL; (* Stage state error weight matrix Q *)\n")
    parts.append("    matP_Term                      : ARRAY[1..8, 1..8] OF LREAL; (* Terminal Riccati penalty matrix P *)\n")
    parts.append("    matR_Input                     : ARRAY[1..8, 1..8] OF LREAL; (* Input move suppression weight matrix R *)\n")
    parts.append("    vecX_Ref                       : ARRAY[1..8] OF LREAL;       (* Dynamic trajectory reference x_ref[1..8] *)\n")
    parts.append("    vecU_Min                       : ARRAY[1..8] OF LREAL;       (* Lower actuator physical saturation bounds *)\n")
    parts.append("    vecU_Max                       : ARRAY[1..8] OF LREAL;       (* Upper actuator physical saturation bounds *)\n")
    parts.append("    vecDU_Max                      : ARRAY[1..8] OF LREAL;       (* Actuator slew rate limits per scan [unit/scan] *)\n")
    parts.append("    vecU_Prev                      : ARRAY[1..8] OF LREAL;       (* Previous cycle control vector u[k-1] *)\n")
    parts.append("    matU_Horizon                   : ARRAY[0..7, 1..8] OF LREAL; (* Unrolled control sequence U[0..7, 1..8] *)\n")
    parts.append("    matX_Horizon                   : ARRAY[0..8, 1..8] OF LREAL; (* Unrolled state trajectory X[0..8, 1..8] *)\n")
    parts.append("    matE_Horizon                   : ARRAY[0..8, 1..8] OF LREAL; (* State tracking errors X[k] - X_ref *)\n")
    parts.append("    matLambda                      : ARRAY[0..8, 1..8] OF LREAL; (* Backward adjoint costate variables lambda *)\n")
    parts.append("    matGradU                       : ARRAY[0..7, 1..8] OF LREAL; (* Objective gradient dJ/dU[0..7, 1..8] *)\n")
    parts.append("    lrMpcStepSize                  : LREAL    := 0.0045;         (* Projected gradient descent step alpha *)\n")
    parts.append("    iMpcIter                       : INT      := 0;              (* PGD iteration index (1..4 per scan) *)\n")
    parts.append("    lrMpcStageCost                 : LREAL    := 0.0;            (* Accumulated stage quadratic cost *)\n")
    parts.append("    lrMpcTermCost                  : LREAL    := 0.0;            (* Terminal quadratic penalty cost *)\n")
    parts.append("    lrMpcMoveCost                  : LREAL    := 0.0;            (* Actuator delta-u slew penalty cost *)\n")
    parts.append("    lrMpcBumplessTrack_u1          : LREAL    := 0.0;            (* Bumpless transfer shadow filter u1 [kW] *)\n")
    parts.append("    lrMpcBumplessTrack_u5          : LREAL    := 0.0;            (* Bumpless transfer shadow filter u5 [rpm] *)\n")
    parts.append("    lrMpcBumplessTrack_u6          : LREAL    := 0.0;            (* Bumpless transfer shadow filter u6 [rpm] *)\n")

    parts.append("\n    (* === PHASE 4: 17-STATE PACKML FSM & SUBSTEP EXECUTION VARIABLES === *)\n")
    parts.append("    iPackML_PrevState              : INT      := 2;              (* Previous scan PackML state for entry edge *)\n")
    parts.append("    lrStateDwellTimer_ms           : LREAL    := 0.0;            (* Current PackML state elapsed dwell [ms] *)\n")
    parts.append("    lrSubStepTimer_ms              : LREAL    := 0.0;            (* Current execution substep timer [ms] *)\n")
    parts.append("    lrCycleTimer_ms                : LREAL    := 0.0;            (* Active battery module total cycle timer [ms] *)\n")
    parts.append("    lrTabWeldTimer_ms              : LREAL    := 0.0;            (* Per-busbar tab laser weld timer [ms] *)\n")
    parts.append("    lrTabWeldEnergyAcc_J           : LREAL    := 0.0;            (* Per-tab integrated laser energy [J] *)\n")
    parts.append("    lrTabPeakTemp_degC             : LREAL    := 25.0;           (* Peak melt pool temp recorded for active tab *)\n")
    parts.append("    lrTabPeakDepth_um              : LREAL    := 0.0;            (* Peak keyhole depth recorded for active tab *)\n")
    parts.append("    arrTabEnergy_J                 : ARRAY[1..24] OF LREAL;      (* Logged pulse energy per busbar tab [J] *)\n")
    parts.append("    arrTabDepth_um                 : ARRAY[1..24] OF LREAL;      (* Logged OCT keyhole depth per tab [um] *)\n")
    parts.append("    arrTabPass                     : ARRAY[1..24] OF BOOL;       (* Per-tab metallurgical quality pass flag *)\n")
    parts.append("    lrDispenseTargetMass_g         : LREAL    := 185.0;          (* Recipe target gap filler bead mass [g] *)\n")
    parts.append("    lrDispenseAccumVolA_mL         : LREAL    := 0.0;            (* Integrated Part-A resin volume [mL] *)\n")
    parts.append("    lrDispenseAccumVolB_mL         : LREAL    := 0.0;            (* Integrated Part-B hardener volume [mL] *)\n")
    parts.append("    lrNozzlePidInteg               : LREAL    := 0.0;            (* Dispensing nozzle thermal PID integral *)\n")
    parts.append("    lrNozzlePidPrevErr             : LREAL    := 0.0;            (* Dispensing nozzle thermal PID prev error *)\n")
    parts.append("    bAllTabsQualityOk              : BOOL     := FALSE;          (* Summary pass over all 24 busbar welds *)\n")
    parts.append("    bDispenseQualityOk             : BOOL     := FALSE;          (* Summary pass for 2K thermal paste bead *)\n")
    parts.append("    udiModulesCompleted            : UDINT    := 0;              (* Total processed EV battery modules [count] *)\n")
    parts.append("    udiModulesGood                 : UDINT    := 0;              (* Total quality-passed EV modules [count] *)\n")
    parts.append("    udiModulesScrap                : UDINT    := 0;              (* Total rejected/rework EV modules [count] *)\n")

    parts.append("\n    (* === PHASE 5: ANSI/ISA-18.2 24-CHANNEL MULTI-TIER PROCESS ALARM ENGINE === *)\n")
    parts.append("    arrAlmActive                   : ARRAY[1..24] OF BOOL;       (* Instantaneous alarm condition active *)\n")
    parts.append("    arrAlmLatched                  : ARRAY[1..24] OF BOOL;       (* Latched unacknowledged/held alarm *)\n")
    parts.append("    arrAlmAcked                    : ARRAY[1..24] OF BOOL;       (* Operator acknowledged status *)\n")
    parts.append("    arrAlmShelved                  : ARRAY[1..24] OF BOOL;       (* Temporarily shelved status *)\n")
    parts.append("    arrAlmTier                     : ARRAY[1..24] OF INT;        (* 1=LL, 2=L, 3=H, 4=HH active tier *)\n")
    parts.append("    arrAlmPriority                 : ARRAY[1..24] OF INT;        (* 1=Crit(P1), 2=High(P2), 3=Med(P3), 4=Diag *)\n")
    parts.append("    arrAlmOnDelay_ms               : ARRAY[1..24] OF LREAL;      (* On-delay debounce accumulator [ms] *)\n")
    parts.append("    arrAlmOffDelay_ms              : ARRAY[1..24] OF LREAL;      (* Off-delay clear debounce accumulator [ms] *)\n")
    parts.append("    arrAlmShelveTimer_ms           : ARRAY[1..24] OF LREAL;      (* Shelving expiration timer [ms] *)\n")
    parts.append("    arrAlmEscalateTimer_ms         : ARRAY[1..24] OF LREAL;      (* Unacked alarm priority escalation timer [ms] *)\n")

    parts.append("\n    (* === PHASE 6: ISO 13849-1 CAT 4 PL e SAFETY INSTRUMENTED SYSTEM === *)\n")
    parts.append("    lrSifEStopDiscTimer_ms         : LREAL    := 0.0;            (* E-Stop dual-channel discrepancy timer [ms] *)\n")
    parts.append("    lrSifDoorDiscTimer_ms          : LREAL    := 0.0;            (* Enclosure door dual-channel disc timer [ms] *)\n")
    parts.append("    lrSifCurtainDiscTimer_ms       : LREAL    := 0.0;            (* OSSD light curtain discrepancy timer [ms] *)\n")
    parts.append("    lrSifShutterDiscTimer_ms       : LREAL    := 0.0;            (* Laser shutter EDM discrepancy timer [ms] *)\n")
    parts.append("    lrSifBeamTrapDiscTimer_ms      : LREAL    := 0.0;            (* Beam-wall continuity discrepancy timer [ms] *)\n")
    parts.append("    bSifEStopOk                    : BOOL     := FALSE;          (* Evaluated dual-channel E-Stop healthy *)\n")
    parts.append("    bSifDoorOk                     : BOOL     := FALSE;          (* Evaluated dual-channel enclosure door closed *)\n")
    parts.append("    bSifCurtainOk                  : BOOL     := FALSE;          (* Evaluated dual-channel light curtain clear *)\n")
    parts.append("    bSifShutterEdmOk               : BOOL     := FALSE;          (* Evaluated laser shutter EDM consistent *)\n")
    parts.append("    bSifBeamTrapOk                 : BOOL     := FALSE;          (* Evaluated Class 4 beam trap continuity OK *)\n")
    parts.append("    bSifPneumaticSafeOk            : BOOL     := FALSE;          (* Evaluated pneumatic dump valve EDM OK *)\n")
    parts.append("    bPrevSafetyKeyedReset          : BOOL     := FALSE;          (* Edge detector for keyed safety reset *)\n")
    parts.append("    bSifChannelFault               : BOOL     := FALSE;          (* Dual-channel cross-short / discrepancy fault *)\n")

    parts.append("\n    (* === PHASE 7: ROLLING 50-MODULE SPC BUFFERS & TELEMETRY ACCUMULATORS === *)\n")
    parts.append("    arrSpcDepth_um                 : ARRAY[1..50] OF LREAL;      (* 50-module keyhole penetration depth buffer [um] *)\n")
    parts.append("    arrSpcEnergy_J                 : ARRAY[1..50] OF LREAL;      (* 50-module busbar laser pulse energy buffer [J] *)\n")
    parts.append("    arrSpcMeltTemp_degC            : ARRAY[1..50] OF LREAL;      (* 50-module melt pool peak temp buffer [deg C] *)\n")
    parts.append("    arrSpcBeadMass_g               : ARRAY[1..50] OF LREAL;      (* 50-module thermal paste bead mass buffer [g] *)\n")
    parts.append("    arrSpcMixRatio_pct             : ARRAY[1..50] OF LREAL;      (* 50-module A:B mix ratio deviation buffer [%] *)\n")
    parts.append("    arrSpcClampForce_kN            : ARRAY[1..50] OF LREAL;      (* 50-module clamp force consistency buffer [kN] *)\n")
    parts.append("    iSpcWriteIdx                   : INT      := 1;              (* Circular write pointer (1..50) *)\n")
    parts.append("    iSpcSampleCount                : INT      := 0;              (* Valid populated SPC samples (0..50) *)\n")
    parts.append("    bSpcRecordTrigger              : BOOL     := FALSE;          (* Single-scan trigger on module completion *)\n")
    parts.append("    lrSpcMean                      : LREAL    := 0.0;            (* Working SPC sample mean *)\n")
    parts.append("    lrSpcVar                       : LREAL    := 0.0;            (* Working SPC sample variance *)\n")
    parts.append("    lrSpcStdDev                    : LREAL    := 0.0;            (* Working SPC sample standard deviation *)\n")
    parts.append("    lrSpcCpu                       : LREAL    := 0.0;            (* Working upper capability index *)\n")
    parts.append("    lrSpcCpl                       : LREAL    := 0.0;            (* Working lower capability index *)\n")
    parts.append("    lrSpcMeltTempCpk               : LREAL    := 1.67;           (* Computed melt pool temperature Cpk *)\n")
    parts.append("    lrSpcClampForceCpk             : LREAL    := 1.67;           (* Computed clamping force Cpk *)\n")
    parts.append("    bSpcWesternElectricAlert       : BOOL     := FALSE;          (* Western Electric SPC drift rule triggered *)\n")
    parts.append("    lrTotalRunTime_s               : LREAL    := 0.0;            (* Cumulative cell operating time [s] *)\n")
    parts.append("    lrTotalDowntime_s              : LREAL    := 0.0;            (* Cumulative cell fault/hold downtime [s] *)\n")
    parts.append("    lrOeeAvailability              : LREAL    := 1.0;            (* OEE availability ratio [0..1] *)\n")
    parts.append("    lrOeePerformance               : LREAL    := 1.0;            (* OEE performance ratio [0..1] *)\n")
    parts.append("    lrOeeQuality                   : LREAL    := 1.0;            (* OEE quality yield ratio [0..1] *)\n")
    parts.append("END_VAR\n\n")

    return "".join(parts)
