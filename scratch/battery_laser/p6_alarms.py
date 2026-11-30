"""
Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis,
On/Off Debounce Timers, Shelving, Latching & Priority Escalation (24 Channels)
"""
from p0_config import banner


def build_alarms() -> str:
    parts = []
    parts.append(banner(
        "PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE (24 CHANNELS)",
        "TIERS: HH (P1), H (P2), L (P2), LL (P1) | DEADBAND HYSTERESIS, DEBOUNCE, SHELVING & ESCALATION"
    ))

    channels = [
        (1, "lrVotedLaserPwr_kW", "[kW]", 6.30, 5.80, -0.01, -0.03, 0.15, 40.0, 200.0),
        (2, "lrBackReflection_W", "[W]", 450.0, 250.0, -1.0, -2.0, 20.0, 30.0, 150.0),
        (3, "lrVotedMeltTemp_degC", "[deg C]", 1850.0, 1650.0, 10.0, 2.0, 25.0, 50.0, 200.0),
        (4, "lrOctKeyholeDepth_um", "[um]", 2400.0, 2050.0, -5.0, -10.0, 40.0, 60.0, 200.0),
        (5, "lrGalvoFollowErr_um", "[um]", 180.0, 90.0, -90.0, -180.0, 10.0, 40.0, 150.0),
        (6, "lrOpticCoverGlassTemp_degC", "[deg C]", 68.0, 52.0, 12.0, 8.0, 2.0, 250.0, 500.0),
        (7, "lrLaserChillerTemp_degC", "[deg C]", 29.0, 25.0, 16.0, 12.0, 1.0, 300.0, 500.0),
        (8, "lrLaserChillerFlow_Lpm", "[L/min]", 45.0, 38.0, 20.0, 15.0, 1.2, 150.0, 300.0),
        (9, "lrArgonGasPress_bar", "[bar]", 8.50, 7.20, 2.80, 1.80, 0.25, 120.0, 250.0),
        (10, "lrArgonGasFlow_Lpm", "[L/min]", 35.0, 28.0, 10.0, 4.0, 1.0, 120.0, 250.0),
        (11, "lrCrossJetPress_bar", "[bar]", 8.50, 7.50, 4.00, 2.80, 0.20, 100.0, 250.0),
        (12, "lrBusbarSeamTemp_degC", "[deg C]", 140.0, 95.0, 10.0, 5.0, 3.0, 200.0, 400.0),
        (13, "lrVotedPressA_bar", "[bar]", 115.0, 92.0, 1.0, -0.2, 2.5, 80.0, 200.0),
        (14, "lrVotedPressB_bar", "[bar]", 115.0, 92.0, 1.0, -0.2, 2.5, 80.0, 200.0),
        (15, "ABS(lrVotedPressA_bar - lrVotedPressB_bar)", "[bar]", 18.0, 10.0, -1.0, -2.0, 1.0, 120.0, 250.0),
        (16, "lrMixRatioError_pct", "[%]", 6.5, 3.5, -3.5, -6.5, 0.4, 150.0, 300.0),
        (17, "lrPasteMixerTemp_degC", "[deg C]", 52.0, 44.0, 24.0, 18.0, 1.5, 300.0, 500.0),
        (18, "lrObsViscosity_Pas", "[Pa*s]", 28.0, 20.0, 6.0, 4.0, 0.8, 300.0, 500.0),
        (19, "lrVotedClampPos_mm", "[mm]", 55.0, 48.0, -0.5, -1.5, 0.5, 100.0, 200.0),
        (20, "lrVotedClampForce_kN", "[kN]", 22.0, 17.5, -0.2, -0.4, 0.3, 100.0, 200.0),
        (21, "lrEnclosureDiffPress_Pa", "[Pa]", 90.0, 65.0, 12.0, 5.0, 2.0, 250.0, 500.0),
        (22, "lrRobotSyncJitter_ms", "[ms]", 2.5, 1.2, -0.1, -0.2, 0.1, 60.0, 200.0),
        (23, "lrObsResidualNorm", "[norm]", 120.0, 65.0, -1.0, -2.0, 4.0, 200.0, 400.0),
        (24, "lrCycleTimer_ms", "[ms]", 38000.0, 30000.0, -1.0, -2.0, 250.0, 100.0, 200.0),
    ]

    parts.append(
        "(* --- GLOBAL ISA-18.2 ALARM SUMMARY RESET BEFORE SCAN --- *)\n"
        "bAnyCriticalAlarmP1 := FALSE;\n"
        "bAnyHighAlarmP2     := FALSE;\n"
        "iActiveAlarmCount   := 0;\n\n"
    )

    for ch, expr, unit, hh, h, l, ll, db, on_ms, off_ms in channels:
        parts.append(f"(* --- ISA-18.2 ALARM CHANNEL {ch:02d}: {expr} {unit} --- *)\n")
        # Tier evaluation with deadband hysteresis
        parts.append(
            f"IF ({expr}) >= {hh:.2f} THEN\n"
            f"    arrAlmTier[{ch}] := 4; (* HH Critical Trip *)\n"
            f"ELSIF ({expr}) <= {ll:.2f} THEN\n"
            f"    arrAlmTier[{ch}] := 1; (* LL Critical Trip *)\n"
            f"ELSIF (({expr}) >= {h:.2f}) AND ((arrAlmTier[{ch}] <> 4) OR (({expr}) < ({hh:.2f} - {db:.2f}))) THEN\n"
            f"    arrAlmTier[{ch}] := 3; (* H High Warning *)\n"
            f"ELSIF (({expr}) <= {l:.2f}) AND ((arrAlmTier[{ch}] <> 1) OR (({expr}) > ({ll:.2f} + {db:.2f}))) THEN\n"
            f"    arrAlmTier[{ch}] := 2; (* L Low Warning *)\n"
            f"ELSIF ((arrAlmTier[{ch}] = 3) AND (({expr}) < ({h:.2f} - {db:.2f}))) OR ((arrAlmTier[{ch}] = 2) AND (({expr}) > ({l:.2f} + {db:.2f}))) OR ((arrAlmTier[{ch}] = 4) AND (({expr}) < ({hh:.2f} - {db:.2f}))) OR ((arrAlmTier[{ch}] = 1) AND (({expr}) > ({ll:.2f} + {db:.2f}))) THEN\n"
            f"    arrAlmTier[{ch}] := 0; (* Normal within deadband *)\n"
            f"END_IF;\n\n"
        )

        # On-delay & off-delay debounce
        parts.append(
            f"IF arrAlmTier[{ch}] > 0 THEN\n"
            f"    arrAlmOffDelay_ms[{ch}] := 0.0;\n"
            f"    arrAlmOnDelay_ms[{ch}] := arrAlmOnDelay_ms[{ch}] + lrScanTime_ms;\n"
            f"    IF arrAlmOnDelay_ms[{ch}] >= {on_ms:.1f} THEN\n"
            f"        arrAlmActive[{ch}] := TRUE;\n"
            f"        IF NOT arrAlmLatched[{ch}] THEN\n"
            f"            arrAlmLatched[{ch}] := TRUE;\n"
            f"            arrAlmAcked[{ch}] := FALSE;\n"
            f"        END_IF;\n"
            f"    END_IF;\n"
            f"ELSE\n"
            f"    arrAlmOnDelay_ms[{ch}] := 0.0;\n"
            f"    IF arrAlmActive[{ch}] THEN\n"
            f"        arrAlmOffDelay_ms[{ch}] := arrAlmOffDelay_ms[{ch}] + lrScanTime_ms;\n"
            f"        IF arrAlmOffDelay_ms[{ch}] >= {off_ms:.1f} THEN\n"
            f"            arrAlmActive[{ch}] := FALSE;\n"
            f"        END_IF;\n"
            f"    END_IF;\n"
            f"END_IF;\n\n"
        )

        # Shelving, Ack & Priority Escalation
        parts.append(
            f"IF bAlarmShelveCmd AND (iAlarmShelveChannel = {ch}) AND ((arrAlmTier[{ch}] = 2) OR (arrAlmTier[{ch}] = 3)) THEN\n"
            f"    arrAlmShelved[{ch}] := TRUE;\n"
            f"    arrAlmShelveTimer_ms[{ch}] := 0.0;\n"
            f"END_IF;\n"
            f"IF arrAlmShelved[{ch}] THEN\n"
            f"    arrAlmShelveTimer_ms[{ch}] := arrAlmShelveTimer_ms[{ch}] + lrScanTime_ms;\n"
            f"    IF (arrAlmShelveTimer_ms[{ch}] >= 1800000.0) OR (arrAlmTier[{ch}] = 1) OR (arrAlmTier[{ch}] = 4) THEN\n"
            f"        arrAlmShelved[{ch}] := FALSE;\n"
            f"    END_IF;\n"
            f"END_IF;\n"
            f"IF bAlarmAckAll THEN\n"
            f"    arrAlmAcked[{ch}] := TRUE;\n"
            f"    arrAlmEscalateTimer_ms[{ch}] := 0.0;\n"
            f"    IF NOT arrAlmActive[{ch}] THEN\n"
            f"        arrAlmLatched[{ch}] := FALSE;\n"
            f"    END_IF;\n"
            f"END_IF;\n"
            f"IF (arrAlmTier[{ch}] = 4) OR (arrAlmTier[{ch}] = 1) THEN\n"
            f"    arrAlmPriority[{ch}] := 1; (* P1 Critical *)\n"
            f"ELSIF (arrAlmTier[{ch}] = 3) OR (arrAlmTier[{ch}] = 2) THEN\n"
            f"    IF (NOT arrAlmAcked[{ch}]) AND arrAlmActive[{ch}] THEN\n"
            f"        arrAlmEscalateTimer_ms[{ch}] := arrAlmEscalateTimer_ms[{ch}] + lrScanTime_ms;\n"
            f"        IF arrAlmEscalateTimer_ms[{ch}] >= 15000.0 THEN\n"
            f"            arrAlmPriority[{ch}] := 1; (* Escalated P2->P1 *)\n"
            f"        ELSE\n"
            f"            arrAlmPriority[{ch}] := 2; (* P2 High *)\n"
            f"        END_IF;\n"
            f"    ELSE\n"
            f"        arrAlmPriority[{ch}] := 2;\n"
            f"    END_IF;\n"
            f"ELSE\n"
            f"    arrAlmPriority[{ch}] := 4;\n"
            f"    arrAlmEscalateTimer_ms[{ch}] := 0.0;\n"
            f"END_IF;\n"
            f"IF (arrAlmActive[{ch}] OR arrAlmLatched[{ch}]) AND (NOT arrAlmShelved[{ch}]) THEN\n"
            f"    iActiveAlarmCount := iActiveAlarmCount + 1;\n"
            f"    IF arrAlmPriority[{ch}] = 1 THEN\n"
            f"        bAnyCriticalAlarmP1 := TRUE;\n"
            f"    ELSIF arrAlmPriority[{ch}] = 2 THEN\n"
            f"        bAnyHighAlarmP2 := TRUE;\n"
            f"    END_IF;\n"
            f"END_IF;\n\n"
        )

    return "".join(parts)
