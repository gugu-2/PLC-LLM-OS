"""
Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics, Rolling 50-Module SPC Cpk
& Overall Equipment Effectiveness (OEE)
"""
from p0_config import banner


def _bit_pack_block(reg_name: str, bits: list) -> str:
    lines = [f"{reg_name} := 16#00000000;\n"]
    for bit_idx, cond, desc in bits:
        mask = f"16#{1 << bit_idx:08X}"
        lines.append(
            f"IF {cond} THEN\n"
            f"    {reg_name} := {reg_name} OR {mask}; (* BIT {bit_idx:02d}: {desc} *)\n"
            f"END_IF;\n"
        )
    lines.append("\n")
    return "".join(lines)


def build_telemetry() -> str:
    parts = []
    parts.append(banner(
        "PHASE 7: 32-BIT BIT-PACKED TELEMETRY, ROLLING 50-MODULE SPC Cpk & OEE ENGINE",
        "8 x 32-BIT TELEMETRY REGISTERS + 6 x 50-MODULE SPC BUFFERS + WESTERN ELECTRIC DRIFT RULES"
    ))

    # 1. Rolling 50-Module SPC Buffer Insertion & Statistical Cpk Calculation
    parts.append(
        "(* --- ROLLING 50-MODULE SPC CIRCULAR BUFFER CAPTURE ON MODULE COMPLETION --- *)\n"
        "IF bSpcRecordTrigger THEN\n"
        "    (* Average 24-tab depth and pulse energy for module SPC record *)\n"
        "    lrSpcMean := 0.0;\n"
        "    lrSpcVar  := 0.0;\n"
        "    FOR iLoopIdx := 1 TO 24 DO\n"
        "        lrSpcMean := lrSpcMean + arrTabDepth_um[iLoopIdx];\n"
        "        lrSpcVar  := lrSpcVar  + arrTabEnergy_J[iLoopIdx];\n"
        "    END_FOR;\n"
        "    arrSpcDepth_um[iSpcWriteIdx]      := lrSpcMean / 24.0;\n"
        "    arrSpcEnergy_J[iSpcWriteIdx]      := lrSpcVar / 24.0;\n"
        "    arrSpcMeltTemp_degC[iSpcWriteIdx] := lrVotedMeltTemp_degC;\n"
        "    arrSpcBeadMass_g[iSpcWriteIdx]    := lrPasteBeadMass_g;\n"
        "    arrSpcMixRatio_pct[iSpcWriteIdx]  := lrMixRatioError_pct;\n"
        "    arrSpcClampForce_kN[iSpcWriteIdx] := lrVotedClampForce_kN;\n\n"
        "    iSpcWriteIdx := iSpcWriteIdx + 1;\n"
        "    IF iSpcWriteIdx > 50 THEN\n"
        "        iSpcWriteIdx := 1;\n"
        "    END_IF;\n"
        "    IF iSpcSampleCount < 50 THEN\n"
        "        iSpcSampleCount := iSpcSampleCount + 1;\n"
        "    END_IF;\n"
        "END_IF;\n\n"
    )

    spc_metrics = [
        ("arrSpcDepth_um", "lrSpcKeyholeCpk", 1150.0, 1750.0, "Keyhole Weld Penetration Depth [um]"),
        ("arrSpcEnergy_J", "lrSpcEnergyCpk", 140.0, 195.0, "Busbar Laser Pulse Energy [J]"),
        ("arrSpcMeltTemp_degC", "lrSpcMeltTempCpk", 1220.0, 1540.0, "Melt Pool Peak Temperature [deg C]"),
        ("arrSpcBeadMass_g", "lrSpcBeadMassCpk", 174.0, 196.0, "Gap Filler Dispensed Bead Mass [g]"),
        ("arrSpcMixRatio_pct", "lrSpcMixRatioCpk", -3.5, 3.5, "2K Gap Filler A:B Mix Ratio Error [%]"),
        ("arrSpcClampForce_kN", "lrSpcClampForceCpk", 11.2, 13.8, "Pneumatic Clamping Force [kN]"),
    ]

    for arr_name, cpk_out, lsl, usl, desc in spc_metrics:
        parts.append(
            f"(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: {desc} (LSL={lsl}, USL={usl}) --- *)\n"
            f"lrSpcMean := 0.0;\n"
            f"FOR iLoopIdx := 1 TO 50 DO\n"
            f"    lrSpcMean := lrSpcMean + {arr_name}[iLoopIdx];\n"
            f"END_FOR;\n"
            f"lrSpcMean := lrSpcMean / 50.0;\n"
            f"lrSpcVar := 0.0;\n"
            f"FOR iLoopIdx := 1 TO 50 DO\n"
            f"    lrSpcVar := lrSpcVar + (({arr_name}[iLoopIdx] - lrSpcMean) * ({arr_name}[iLoopIdx] - lrSpcMean));\n"
            f"END_FOR;\n"
            f"lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);\n"
            f"lrSpcCpu := ({usl} - lrSpcMean) / (3.0 * lrSpcStdDev);\n"
            f"lrSpcCpl := (lrSpcMean - ({lsl})) / (3.0 * lrSpcStdDev);\n"
            f"IF lrSpcCpu < lrSpcCpl THEN\n"
            f"    {cpk_out} := lrSpcCpu;\n"
            f"ELSE\n"
            f"    {cpk_out} := lrSpcCpl;\n"
            f"END_IF;\n"
            f"IF {cpk_out} < 0.0 THEN\n"
            f"    {cpk_out} := 0.0;\n"
            f"ELSIF {cpk_out} > 5.0 THEN\n"
            f"    {cpk_out} := 5.0;\n"
            f"END_IF;\n\n"
        )

    # Western Electric Drift Detection & OEE
    parts.append(
        "(* --- WESTERN ELECTRIC SPC DRIFT DETECTION & OEE CALCULATION --- *)\n"
        "bSpcWesternElectricAlert := (lrSpcKeyholeCpk < 1.33) OR (lrSpcEnergyCpk < 1.33) OR (lrSpcBeadMassCpk < 1.33) OR (lrSpcMixRatioCpk < 1.33);\n\n"
        "IF iPackML_State = 6 THEN\n"
        "    lrTotalRunTime_s := lrTotalRunTime_s + lrDt_s;\n"
        "ELSIF (iPackML_State = 8) OR (iPackML_State = 9) OR (iPackML_State = 10) OR (iPackML_State = 11) THEN\n"
        "    lrTotalDowntime_s := lrTotalDowntime_s + lrDt_s;\n"
        "END_IF;\n"
        "IF (lrTotalRunTime_s + lrTotalDowntime_s) > 1.0 THEN\n"
        "    lrOeeAvailability := lrTotalRunTime_s / (lrTotalRunTime_s + lrTotalDowntime_s);\n"
        "ELSE\n"
        "    lrOeeAvailability := 1.0;\n"
        "END_IF;\n"
        "IF lrCycleTime_ms > 1000.0 THEN\n"
        "    lrOeePerformance := 24500.0 / lrCycleTime_ms;\n"
        "    IF lrOeePerformance > 1.0 THEN\n"
        "        lrOeePerformance := 1.0;\n"
        "    END_IF;\n"
        "ELSE\n"
        "    lrOeePerformance := 1.0;\n"
        "END_IF;\n"
        "IF udiModulesCompleted > 0 THEN\n"
        "    lrOeeQuality := UDINT_TO_LREAL(udiModulesGood) / UDINT_TO_LREAL(udiModulesCompleted);\n"
        "ELSE\n"
        "    lrOeeQuality := 1.0;\n"
        "END_IF;\n"
        "lrOeePercentage_pct := lrOeeAvailability * lrOeePerformance * lrOeeQuality * 100.0;\n\n"
    )

    # 8 x 32-Bit Telemetry Registers (full bit-by-bit packing!)
    parts.append("(* --- 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS 01..08 --- *)\n")

    reg1_bits = [
        (0, "bTmrLvdt_TriadHealthy", "TMR Triad 1 Clamp LVDT Healthy"),
        (1, "bTmrLvdt_FaultChA", "TMR Triad 1 LVDT ChA Fault"),
        (2, "bTmrLvdt_FaultChB", "TMR Triad 1 LVDT ChB Fault"),
        (3, "bTmrLvdt_FaultChC", "TMR Triad 1 LVDT ChC Fault"),
        (4, "iTmrLvdt_VoteMode = 2", "TMR Triad 1 LVDT Degraded 1oo2"),
        (5, "bTmrForce_TriadHealthy", "TMR Triad 2 Clamp Force Healthy"),
        (6, "bTmrForce_FaultChA", "TMR Triad 2 Force ChA Fault"),
        (7, "bTmrForce_FaultChB", "TMR Triad 2 Force ChB Fault"),
        (8, "bTmrForce_FaultChC", "TMR Triad 2 Force ChC Fault"),
        (9, "iTmrForce_VoteMode = 2", "TMR Triad 2 Force Degraded 1oo2"),
        (10, "bTmrLaserPwr_TriadHealthy", "TMR Triad 3 Laser Power Healthy"),
        (11, "bTmrLaserPwr_FaultChA", "TMR Triad 3 Laser Power ChA Fault"),
        (12, "bTmrLaserPwr_FaultChB", "TMR Triad 3 Laser Power ChB Fault"),
        (13, "bTmrLaserPwr_FaultChC", "TMR Triad 3 Laser Power ChC Fault"),
        (14, "iTmrLaserPwr_VoteMode = 2", "TMR Triad 3 Laser Power Degraded 1oo2"),
        (15, "bTmrMeltPyro_TriadHealthy", "TMR Triad 4 Melt Pyrometer Healthy"),
        (16, "bTmrMeltPyro_FaultChA", "TMR Triad 4 Pyrometer ChA Fault"),
        (17, "bTmrMeltPyro_FaultChB", "TMR Triad 4 Pyrometer ChB Fault"),
        (18, "bTmrMeltPyro_FaultChC", "TMR Triad 4 Pyrometer ChC Fault"),
        (19, "iTmrMeltPyro_VoteMode = 2", "TMR Triad 4 Pyrometer Degraded 1oo2"),
        (20, "bTmrPressA_TriadHealthy", "TMR Triad 5 Part-A Pressure Healthy"),
        (21, "bTmrPressA_FaultChA", "TMR Triad 5 Part-A ChA Fault"),
        (22, "bTmrPressA_FaultChB", "TMR Triad 5 Part-A ChB Fault"),
        (23, "bTmrPressA_FaultChC", "TMR Triad 5 Part-A ChC Fault"),
        (24, "iTmrPressA_VoteMode = 2", "TMR Triad 5 Part-A Degraded 1oo2"),
        (25, "bTmrPressB_TriadHealthy", "TMR Triad 6 Part-B Pressure Healthy"),
        (26, "bTmrPressB_FaultChA", "TMR Triad 6 Part-B ChA Fault"),
        (27, "bTmrPressB_FaultChB", "TMR Triad 6 Part-B ChB Fault"),
        (28, "bTmrPressB_FaultChC", "TMR Triad 6 Part-B ChC Fault"),
        (29, "iTmrPressB_VoteMode = 2", "TMR Triad 6 Part-B Degraded 1oo2"),
        (30, "(iTmrLvdt_VoteMode = 0) OR (iTmrLaserPwr_VoteMode = 0)", "Critical Triad Loss"),
        (31, "bFirstScanDone", "Controller Matrices Initialized"),
    ]
    parts.append(_bit_pack_block("dwTelemetryReg01_Tmr", reg1_bits))

    reg2_bits = [
        (0, "bMpcAutoMode", "MPC Closed-Loop Auto Enabled"),
        (1, "(iPackML_State = 6) AND bMpcAutoMode", "MPC Active Optimization Running"),
        (2, "lrObsResidualNorm > 65.0", "Observer Innovation High"),
        (3, "lrObsResidualNorm > 120.0", "Observer Model Mismatch Critical"),
        (4, "lrMpcObjectiveCost > 500.0", "MPC Cost Elevated"),
        (5, "lrKeyholeEfficiencyEta < 0.65", "Low Keyhole Coupling Efficiency"),
        (6, "lrViscosityArrheniusFactor > 1.5", "High Gap Filler Viscosity State"),
        (7, "lrViscosityArrheniusFactor < 0.7", "Low Gap Filler Viscosity State"),
        (8, "matU_Horizon[0, 1] >= 5.95", "MPC Laser Power Saturated Upper"),
        (9, "matU_Horizon[0, 5] >= 175.0", "MPC Pump A Speed Saturated Upper"),
        (10, "matU_Horizon[0, 6] >= 175.0", "MPC Pump B Speed Saturated Upper"),
        (11, "ABS(vecInnov[1]) > 45.0", "Pyrometer Innovation Drift"),
        (12, "ABS(vecInnov[2]) > 80.0", "OCT Keyhole Innovation Drift"),
        (13, "ABS(vecInnov[5]) > 4.0", "Part-A Pressure Innovation Drift"),
        (14, "ABS(vecInnov[6]) > 4.0", "Part-B Pressure Innovation Drift"),
        (15, "ABS(vecInnov[8]) > 1.5", "Clamp LVDT Innovation Drift"),
    ]
    parts.append(_bit_pack_block("dwTelemetryReg02_Mpc", reg2_bits))

    reg3_bits = [(s - 1, f"iPackML_State = {s}", f"PackML State {s} Active") for s in range(1, 18)]
    reg3_bits.extend([
        (18, "iPackML_SubStep = 50", "SubStep Clamping Active"),
        (19, "iPackML_SubStep = 100", "SubStep 2K Dispensing Active"),
        (20, "iPackML_SubStep = 150", "SubStep Robot Retract & Gas Ramp"),
        (21, "iPackML_SubStep = 200", "SubStep Laser Shutter Arming"),
        (22, "iPackML_SubStep = 220", "SubStep 24-Tab Busbar Laser Welding"),
        (23, "iPackML_SubStep = 300", "SubStep Post-Weld Purge"),
        (24, "iPackML_SubStep = 350", "SubStep Clamp Unload & SPC"),
        (25, "bModulePalletPresent", "Module Pallet Present"),
        (26, "bModuleBarcodeValid", "MES Barcode Valid"),
        (27, "bAllTabsQualityOk", "All 24 Busbar Tabs Pass"),
        (28, "bDispenseQualityOk", "2K Thermal Paste Dispense Pass"),
        (29, "bModuleQualityPass", "Final Battery Module Quality Pass"),
        (30, "bEnableCell", "Master Cell Automation Enabled"),
        (31, "iRecipeID = 102", "Recipe 102 (4680 Cylindrical) Active"),
    ])
    parts.append(_bit_pack_block("dwTelemetryReg03_PackML", reg3_bits))

    reg4_bits = [
        (0, "bCmdLaserEmissionEnable", "Laser Emission Gate Enabled"),
        (1, "bCmdLaserShutterOpen", "Class 4 Safety Shutter Commanded Open"),
        (2, "lrVotedLaserPwr_kW > 0.2", "Laser Beam Emission Active"),
        (3, "lrBackReflection_W > 180.0", "High Back-Reflection Warning"),
        (4, "lrGalvoFollowErr_um > 60.0", "Galvo Contour Tracking Lag"),
        (5, "lrOpticCoverGlassTemp_degC > 48.0", "Protective Cover Glass Thermal Drift"),
        (6, "lrLaserChillerFlow_Lpm < 22.0", "Laser Chiller Flow Low"),
        (7, "lrArgonGasFlow_Lpm >= 15.0", "Argon Shielding Flow Verified"),
        (8, "lrCrossJetPress_bar >= 4.5", "Optic Cross-Jet Air Knife Verified"),
        (9, "bCmdFumeExtractorHigh", "HEPA Fume Extraction High Speed"),
        (10, "iActiveBusbarTab >= 1", "Busbar Tab Sequence Started"),
        (11, "iActiveBusbarTab >= 12", "Busbar Bank 2+ Active"),
        (12, "iActiveBusbarTab = 24", "Final Busbar Tab #24 Active"),
    ]
    parts.append(_bit_pack_block("dwTelemetryReg04_Laser", reg4_bits))

    reg5_bits = [
        (0, "bCmdDispenseValveOpen", "Static Mixer Needle Valve Open"),
        (1, "bCmdRobotStartPath", "6-Axis Robot Dispense Path Triggered"),
        (2, "bRobotDispenseAck", "6-Axis Robot Path Handshake Active"),
        (3, "bRobotPathComplete", "6-Axis Robot Path Complete"),
        (4, "bRobotInHomePos", "6-Axis Robot Safe Home Position"),
        (5, "bCmdRobotHoldMotion", "6-Axis Robot Motion Hold Active"),
        (6, "bCmdClampLockSolenoid", "Module Clamp Lock Solenoid Energized"),
        (7, "lrVotedClampPos_mm >= 41.5", "Module Clamp LVDT Locked"),
        (8, "lrVotedClampForce_kN >= 11.5", "Module Clamp Force Verified"),
        (9, "ABS(lrMixRatioError_pct) <= 2.0", "1:1 Volumetric Mix Ratio Nominal"),
        (10, "lrCmdNozzleHeater_pct > 5.0", "Nozzle Thermal Conditioning Heating"),
        (11, "bCmdPurgeMixerSolvent", "Static Mixer Purge Active"),
    ]
    parts.append(_bit_pack_block("dwTelemetryReg05_Dispense", reg5_bits))

    reg6_bits = [(ch - 1, f"arrAlmActive[{ch}] OR arrAlmLatched[{ch}]", f"ISA-18.2 Alarm Ch{ch:02d}") for ch in range(1, 25)]
    reg6_bits.extend([
        (28, "bAnyCriticalAlarmP1", "Any Priority 1 Critical Alarm"),
        (29, "bAnyHighAlarmP2", "Any Priority 2 High Alarm"),
        (30, "iActiveAlarmCount > 0", "At Least One Active Alarm"),
        (31, "bAlarmAckAll", "Global Alarm Ack Pulse"),
    ])
    parts.append(_bit_pack_block("dwTelemetryReg06_Alarms", reg6_bits))

    reg7_bits = [
        (0, "bSifEStopOk", "SIF E-Stop Dual-Channel OK"),
        (1, "bSifDoorOk", "SIF Laser Enclosure Guard Door OK"),
        (2, "bSifCurtainOk", "SIF OSSD Light Curtain Clear"),
        (3, "bSifShutterEdmOk", "SIF Laser Shutter EDM Consistent"),
        (4, "bSifBeamTrapOk", "SIF Class 4 Beam Trap Continuity OK"),
        (5, "bSifPneumaticSafeOk", "SIF Pneumatic Exhaust Dump EDM OK"),
        (6, "bSafetyRobotStoActive", "6-Axis Robot STO Active"),
        (7, "bSifChannelFault", "SIF Dual-Channel Discrepancy Fault"),
        (8, "bSafetyTripLatched", "Cat 4 PL e Safety Trip Latched"),
        (9, "bSafetyResetRequired", "Keyed Safety Reset Required"),
        (10, "bLaserInterlockPermissive", "Combined Class 4 Safety Permissive"),
    ]
    parts.append(_bit_pack_block("dwTelemetryReg07_Safety", reg7_bits))

    reg8_bits = [
        (0, "lrSpcKeyholeCpk >= 1.67", "Keyhole Depth Capable Cpk >= 1.67"),
        (1, "lrSpcEnergyCpk >= 1.67", "Pulse Energy Capable Cpk >= 1.67"),
        (2, "lrSpcBeadMassCpk >= 1.67", "Gap Filler Mass Capable Cpk >= 1.67"),
        (3, "lrSpcMixRatioCpk >= 1.67", "A:B Mix Ratio Capable Cpk >= 1.67"),
        (4, "lrSpcMeltTempCpk >= 1.67", "Melt Pool Temp Capable Cpk >= 1.67"),
        (5, "lrSpcClampForceCpk >= 1.67", "Clamp Force Capable Cpk >= 1.67"),
        (6, "bSpcWesternElectricAlert", "Western Electric SPC Drift Alert"),
        (7, "iSpcSampleCount >= 50", "50-Module Rolling Window Full"),
        (8, "lrOeePercentage_pct >= 85.0", "World-Class OEE >= 85%"),
    ]
    parts.append(_bit_pack_block("dwTelemetryReg08_SpcOee", reg8_bits))

    parts.append("END_FUNCTION_BLOCK\n")
    return "".join(parts)
