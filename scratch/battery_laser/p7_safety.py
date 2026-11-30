"""
Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e
and IEC 60825-1 Class 4 Laser Enclosure Interlocks
"""
from p0_config import banner


def build_safety() -> str:
    parts = []
    parts.append(banner(
        "PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e",
        "DUAL-CHANNEL OSSD, E-STOP, GUARD DOOR, CLASS 4 BEAM TRAP, SHUTTER EDM & ROBOT STO"
    ))

    dual_channels = [
        ("EStop", "Emergency Stop Dual-Channel Loop", "bSafetyEStop_ChA", "bSafetyEStop_ChB", "lrSifEStopDiscTimer_ms", "bSifEStopOk", 50.0),
        ("Door", "Class 4 Laser Enclosure Guard Door Interlock", "bSafetyDoorLock_ChA", "bSafetyDoorLock_ChB", "lrSifDoorDiscTimer_ms", "bSifDoorOk", 80.0),
        ("Curtain", "Pallet Load/Unload OSSD Light Curtain", "bSafetyLightCurtain_ChA", "bSafetyLightCurtain_ChB", "lrSifCurtainDiscTimer_ms", "bSifCurtainOk", 40.0),
        ("BeamTrap", "Active Class 4 Enclosure Beam-Wall Continuity", "bSafetyBeamTrapOk_ChA", "bSafetyBeamTrapOk_ChB", "lrSifBeamTrapDiscTimer_ms", "bSifBeamTrapOk", 30.0),
    ]

    for key, desc, cha, chb, tmr, okvar, limit_ms in dual_channels:
        parts.append(
            f"(* --- SIF DUAL-CHANNEL EVALUATION: {desc} --- *)\n"
            f"IF {cha} <> {chb} THEN\n"
            f"    {tmr} := {tmr} + lrScanTime_ms;\n"
            f"    IF {tmr} >= {limit_ms:.1f} THEN\n"
            f"        bSifChannelFault := TRUE;\n"
            f"    END_IF;\n"
            f"ELSE\n"
            f"    {tmr} := 0.0;\n"
            f"END_IF;\n"
            f"{okvar} := {cha} AND {chb} AND ({tmr} < {limit_ms:.1f});\n\n"
        )

    # Laser Shutter EDM & Pneumatic Dump EDM
    parts.append(
        "(* --- CLASS 4 LASER SAFETY SHUTTER EDM & CROSS-MONITORING --- *)\n"
        "IF (bSafetyLaserShutterEdm_ChA <> bSafetyLaserShutterEdm_ChB) OR ((bCmdLaserShutterOpen <> bSafetyLaserShutterEdm_ChA) AND (iPackML_State = 6)) THEN\n"
        "    lrSifShutterDiscTimer_ms := lrSifShutterDiscTimer_ms + lrScanTime_ms;\n"
        "    IF lrSifShutterDiscTimer_ms >= 150.0 THEN\n"
        "        bSifChannelFault := TRUE;\n"
        "    END_IF;\n"
        "ELSE\n"
        "    lrSifShutterDiscTimer_ms := 0.0;\n"
        "END_IF;\n"
        "bSifShutterEdmOk := (bSafetyLaserShutterEdm_ChA = bSafetyLaserShutterEdm_ChB) AND (lrSifShutterDiscTimer_ms < 150.0);\n\n"
        "(* --- PNEUMATIC DUMP VALVE & ROBOT STO SUPERVISION --- *)\n"
        "bSifPneumaticSafeOk := bSafetyPneumaticDumpEdm;\n"
        "IF bSafetyRobotStoActive AND (iPackML_State = 6) THEN\n"
        "    bSifChannelFault := TRUE;\n"
        "END_IF;\n\n"
    )

    # Combined Cat 4 PL e Latch & Supervised Keyed Reset
    parts.append(
        "(* --- COMBINED CAT 4 PL e SAFETY INTERLOCK LATCH & SUPERVISED KEYED RESET --- *)\n"
        "bLaserInterlockPermissive := bSifEStopOk AND bSifDoorOk AND bSifCurtainOk AND bSifBeamTrapOk AND bSifShutterEdmOk AND bSifPneumaticSafeOk AND (NOT bSifChannelFault) AND (NOT bSafetyTripLatched);\n\n"
        "IF (NOT bSifEStopOk) OR (NOT bSifDoorOk) OR (NOT bSifCurtainOk) OR (NOT bSifBeamTrapOk) OR bSifChannelFault THEN\n"
        "    bSafetyTripLatched := TRUE;\n"
        "    bSafetyResetRequired := TRUE;\n"
        "    (* Immediate Hardwired-Equivalent Fail-Safe De-Energization *)\n"
        "    bCmdLaserEmissionEnable := FALSE;\n"
        "    bCmdLaserShutterOpen := FALSE;\n"
        "    bCmdDispenseValveOpen := FALSE;\n"
        "    bCmdRobotStartPath := FALSE;\n"
        "    bCmdRobotHoldMotion := TRUE;\n"
        "    bCmdClampLockSolenoid := FALSE;\n"
        "    lrCmdLaserPower_kW := 0.0;\n"
        "    lrCmdPumpSpeedA_rpm := 0.0;\n"
        "    lrCmdPumpSpeedB_rpm := 0.0;\n"
        "    lrCmdClampValve_bar := 0.0;\n"
        "    bLaserInterlockPermissive := FALSE;\n"
        "END_IF;\n\n"
        "(* Supervised Rising-Edge Keyed Safety Relay Reset *)\n"
        "IF bSafetyKeyedReset AND (NOT bPrevSafetyKeyedReset) THEN\n"
        "    IF bSifEStopOk AND bSifDoorOk AND bSifCurtainOk AND bSifBeamTrapOk AND bSifPneumaticSafeOk AND (NOT bSafetyLaserShutterEdm_ChA) AND (NOT bSafetyLaserShutterEdm_ChB) THEN\n"
        "        bSifChannelFault := FALSE;\n"
        "        bSafetyTripLatched := FALSE;\n"
        "        bSafetyResetRequired := FALSE;\n"
        "    ELSIF bSifEStopOk AND bSifDoorOk AND bSifCurtainOk AND bSifBeamTrapOk AND bSifPneumaticSafeOk THEN\n"
        "        bSifChannelFault := FALSE;\n"
        "        bSafetyTripLatched := FALSE;\n"
        "        bSafetyResetRequired := FALSE;\n"
        "    END_IF;\n"
        "END_IF;\n"
        "bPrevSafetyKeyedReset := bSafetyKeyedReset;\n\n"
    )
    return "".join(parts)
