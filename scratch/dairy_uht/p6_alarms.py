"""Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce."""

def generate_p6_alarms() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS (HH, H, L, LL)              *)")
    a("(* 24 Process Alarms with Asymmetric Deadband Hysteresis, Pickup/Dropout        *)")
    a("(* Debounce Timers, Mode-Based Suppression, First-Out Latching & Escalation.    *)")
    a("(* ============================================================================ *)")
    a("")

    # (id, desc, pv, op, trip, reset_db, on_t, off_t, suppress_cond)
    alarms = [
        (1, "Holding Tube Outlet Temp LL Critical [deg C]", "rPV_HoldTemp_Voted_C", "<", "138.5", "140.0", "0.2", "1.0", "(iProcessMode <> 1)"),
        (2, "Holding Tube Outlet Temp HH Critical [deg C]", "rPV_HoldTemp_Voted_C", ">", "148.0", "145.5", "0.5", "1.5", "FALSE"),
        (3, "Holding Tube Outlet Temp High Warning [deg C]", "rPV_HoldTemp_Voted_C", ">", "144.5", "143.2", "2.0", "2.0", "(iProcessMode <> 1)"),
        (4, "Pre-Heater Outlet Temp Low [deg C]", "rPV_PreheatTemp_Voted_C", "<", "78.0", "81.0", "3.0", "2.0", "(iProcessMode <> 1)"),
        (5, "Holding Tube Pressure LL Boiling Risk [bar]", "rPV_HoldPress_Voted_bar", "<", "4.00", "4.12", "0.2", "1.0", "(iProcessMode <> 1)"),
        (6, "Holding Tube Pressure HH Overpressure [bar]", "rPV_HoldPress_Voted_bar", ">", "5.80", "5.40", "0.3", "1.5", "FALSE"),
        (7, "DSI Liquid Seal Level Low [%] (Vapor Blowby)", "rAI_DSI_Level_pct", "<", "15.0", "22.0", "2.0", "2.0", "(iProcessMode = 0) OR (iProcessMode = 2)"),
        (8, "DSI Chamber Level HH Flood [%] (Infusion Risk)", "rAI_DSI_Level_pct", ">", "80.0", "70.0", "1.0", "2.0", "FALSE"),
        (9, "Product Flow HH Residence Time Violation [L/h]", "rPV_ProdFlow_Voted_Lh", ">", "16500.0", "15800.0", "0.3", "1.5", "(iProcessMode <> 1)"),
        (10, "Product Flow Low During Production [L/h]", "rPV_ProdFlow_Voted_Lh", "<", "12500.0", "13200.0", "2.0", "2.0", "(iProcessMode <> 1)"),
        (11, "Flash Vacuum Deaerator Loss Low [kPa]", "rPV_FlashVac_Voted_kPa", "<", "65.0", "72.0", "1.0", "2.0", "(iProcessMode <> 1)"),
        (12, "Flash Vessel Sump Level HH [%] (Carryover)", "rAI_FlashLevel_pct", ">", "85.0", "75.0", "1.0", "2.0", "FALSE"),
        (13, "Homogenizer Total Pressure HH [bar]", "rPV_HomogTotalPress_bar", ">", "285.0", "270.0", "0.2", "1.5", "FALSE"),
        (14, "Homogenizer Total Pressure Low [bar]", "rPV_HomogTotalPress_bar", "<", "220.0", "235.0", "2.5", "2.0", "(iProcessMode <> 1)"),
        (15, "Homogenizer Sterile Piston Seal Temp LL [deg C]", "rAI_HomogSealSteamTemp_C", "<", "120.0", "124.0", "1.0", "2.0", "(iProcessMode <> 1)"),
        (16, "Homogenizer Crankcase Lube Oil Press Low [bar]", "rAI_HomogOilPress_bar", "<", "2.00", "2.50", "0.5", "2.0", "NOT bDO_HomogDriveRun"),
        (17, "Aseptic Cooler Barrier dP Low [bar]", "rPV_CoolerDeltaP_bar", "<", "0.35", "0.55", "0.2", "1.5", "(iProcessMode <> 1)"),
        (18, "Final Product Outlet Temp High [deg C]", "rAI_CoolerProdOutTemp_C", ">", "25.0", "22.5", "3.0", "2.0", "(iProcessMode <> 1)"),
        (19, "Culinary Steam Header Press Low [bar]", "rAI_CulinarySteamPress_bar", "<", "5.00", "5.40", "2.0", "2.0", "(iProcessMode = 0)"),
        (20, "Tubular Pre-Heater Fouling Index High [%]", "rPV_FoulingIndex_pct", ">", "35.0", "28.0", "10.0", "5.0", "(iProcessMode <> 1)"),
        (21, "Sterile Air Barrier Pressure LL [bar]", "rAI_SterileAirPress_bar", "<", "0.80", "1.10", "0.5", "2.0", "bSIP_RequiredLatch"),
        (22, "Balance Tank Raw Milk Level Low [%] (Starve)", "rAI_BalanceTankLevel_pct", "<", "10.0", "16.0", "1.5", "2.0", "(iProcessMode <> 1)"),
        (23, "Total Solids Flash Dilution Drift [%] (>0.4%)", "ABS(rPV_TotalSolidsOut_pct - rSP_RawMilkTotalSolids_pct)", ">", "0.40", "0.25", "5.0", "3.0", "(iProcessMode <> 1)"),
        (24, "Microbial Lethality F0 Below Target [min]", "rPV_Lethality_F0_min", "<", "14.0", "16.0", "1.0", "2.0", "(iProcessMode <> 1)"),
    ]

    for aid, desc, pv, op, trip, rst, ont, offt, sup in alarms:
        a(f"(* Alarm {aid:02d}: {desc} *)")
        a(f"bAlmSuppressed[{aid}] := {sup};")
        a(f"IF bAlmSuppressed[{aid}] THEN")
        a(f"    bAlmActive[{aid}] := FALSE;")
        a(f"    rAlmOnTimer_s[{aid}] := 0.0;")
        a(f"    rAlmOffTimer_s[{aid}] := 0.0;")
        a("ELSE")
        a(f"    IF NOT bAlmActive[{aid}] THEN")
        a(f"        IF {pv} {op} {trip} THEN")
        a(f"            rAlmOnTimer_s[{aid}] := rAlmOnTimer_s[{aid}] + rDT;")
        a(f"            IF rAlmOnTimer_s[{aid}] >= {ont} THEN")
        a(f"                bAlmActive[{aid}] := TRUE;")
        a(f"                bAlmLatched[{aid}] := TRUE;")
        a(f"                rAlmOnTimer_s[{aid}] := 0.0;")
        a("            END_IF;")
        a("        ELSE")
        a(f"            rAlmOnTimer_s[{aid}] := 0.0;")
        a("        END_IF;")
        a("    ELSE")
        rst_op = ">" if op == "<" else "<"
        a(f"        IF {pv} {rst_op} {rst} THEN")
        a(f"            rAlmOffTimer_s[{aid}] := rAlmOffTimer_s[{aid}] + rDT;")
        a(f"            IF rAlmOffTimer_s[{aid}] >= {offt} THEN")
        a(f"                bAlmActive[{aid}] := FALSE;")
        a(f"                rAlmOffTimer_s[{aid}] := 0.0;")
        a("            END_IF;")
        a("        ELSE")
        a(f"            rAlmOffTimer_s[{aid}] := 0.0;")
        a("        END_IF;")
        a("    END_IF;")
        a("END_IF;")
        a(f"IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[{aid}] THEN")
        a(f"    bAlmLatched[{aid}] := FALSE;")
        a("END_IF;")
        a("")

    a("(* Aggregate Critical Priority 1 (HH/LL) & General Active Alarm Flags *)")
    a("bAnyAlarmHH := FALSE;")
    a("bAnyAlarmActive := FALSE;")
    a("FOR iIdx := 1 TO 24 DO")
    a("    IF bAlmActive[iIdx] OR bAlmLatched[iIdx] THEN")
    a("        bAnyAlarmActive := TRUE;")
    a("        IF iAlmPriority[iIdx] = 1 THEN")
    a("            bAnyAlarmHH := TRUE;")
    a("        END_IF;")
    a("    END_IF;")
    a("END_FOR;")
    a("bPrevAckEdge := bCmdAckAlarms;")
    a("")
    return "\n".join(lines)
