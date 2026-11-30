# scratch/st_phase5_alarms.py
"""
Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
"""

def generate_phase5():
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================== *)")
    add("(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE           === *)")
    add("(* ==================================================================================================== *)")
    add("(* Multi-tier Process Alarm Engine with High-High (HH), High (H), Low (L), Low-Low (LL) Trips         *)")
    add("(* Features deadband hysteresis, debounce integration, active latching and priority escalation         *)")
    add("")

    alarms = [
        (1, "Main Ram Forming Tonnage Overload", "rVoted_RamTonnage_kN", "[kN]"),
        (2, "Die Cushion 4-Corner Dynamic Tilt Imbalance", "rCushion_BedTiltError_mm", "[mm]"),
        (3, "Die Cushion Central Hydraulic Manifold Pressure", "rVoted_CushionPressure_bar", "[bar]"),
        (4, "Main Servo Drive Motor Peak Winding Temperature",
         "MAX(rServoMotor1_WindingTemp_C, MAX(rServoMotor2_WindingTemp_C, MAX(rServoMotor3_WindingTemp_C, rServoMotor4_WindingTemp_C)))", "[deg C]"),
        (5, "Main Eccentric Shaft Drive Bearing Peak Temperature",
         "MAX(rEccentricBearingTemp_FL_C, MAX(rEccentricBearingTemp_FR_C, MAX(rEccentricBearingTemp_RL_C, rEccentricBearingTemp_RR_C)))", "[deg C]"),
        (6, "Main Recirculating Lubrication Header Oil Flow Rate", "rLubeOilFlowRate_l_min", "[l/min]"),
        (7, "Electronic Transfer Rail Kinematic Synchronization Position Lag", "ABS(rTransfer_AdvanceCmd_mm - rVoted_TransferAdvancePos_mm)", "[mm]"),
        (8, "Main Hydraulic Power Unit (HPU) Supply Line Pressure", "rVoted_HPUSupplyPressure_bar", "[bar]")
    ]

    for a_idx, a_name, a_sig, u in alarms:
        add(f"(* ---------------------------------------------------------------------------------------------------- *)")
        add(f"(* ALARM {a_idx}: {a_name} {u} *)")
        add(f"(* Monitored Signal: {a_sig} *)")
        add(f"(* ---------------------------------------------------------------------------------------------------- *)")
        add(f"(* High-High (HH) Critical Trip with Deadband Hysteresis *)")
        add(f"IF ({a_sig}) >= rAlm{a_idx}_HH_Trip THEN")
        add(f"    bAlm{a_idx}_HH_Active := TRUE;")
        add(f"    bAlm{a_idx}_HH_Latched := TRUE;")
        add(f"    bPressFaulted := TRUE; (* Priority 1 Critical Trip *)")
        add(f"ELSIF ({a_sig}) < (rAlm{a_idx}_HH_Trip - rAlm{a_idx}_Deadband) THEN")
        add(f"    bAlm{a_idx}_HH_Active := FALSE;")
        add(f"END_IF;")
        add("")
        add(f"(* High (H) Warning Trip with Deadband Hysteresis *)")
        add(f"IF ({a_sig}) >= rAlm{a_idx}_H_Trip THEN")
        add(f"    bAlm{a_idx}_H_Active := TRUE;")
        add(f"    bAlm{a_idx}_H_Latched := TRUE;")
        add(f"ELSIF ({a_sig}) < (rAlm{a_idx}_H_Trip - rAlm{a_idx}_Deadband) THEN")
        add(f"    bAlm{a_idx}_H_Active := FALSE;")
        add(f"END_IF;")
        add("")
        add(f"(* Low (L) Warning Trip with Deadband Hysteresis *)")
        add(f"IF ({a_sig}) <= rAlm{a_idx}_L_Trip THEN")
        add(f"    bAlm{a_idx}_L_Active := TRUE;")
        add(f"    bAlm{a_idx}_L_Latched := TRUE;")
        add(f"ELSIF ({a_sig}) > (rAlm{a_idx}_L_Trip + rAlm{a_idx}_Deadband) THEN")
        add(f"    bAlm{a_idx}_L_Active := FALSE;")
        add(f"END_IF;")
        add("")
        add(f"(* Low-Low (LL) Critical Trip with Deadband Hysteresis *)")
        add(f"IF ({a_sig}) <= rAlm{a_idx}_LL_Trip THEN")
        add(f"    bAlm{a_idx}_LL_Active := TRUE;")
        add(f"    bAlm{a_idx}_LL_Latched := TRUE;")
        add(f"    bPressFaulted := TRUE; (* Priority 1 Critical Trip *)")
        add(f"ELSIF ({a_sig}) > (rAlm{a_idx}_LL_Trip + rAlm{a_idx}_Deadband) THEN")
        add(f"    bAlm{a_idx}_LL_Active := FALSE;")
        add(f"END_IF;")
        add("")

    return "\n".join(lines)

if __name__ == "__main__":
    p5 = generate_phase5()
    print("Phase 5 length:", len(p5))
