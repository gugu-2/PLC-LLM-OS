# scratch/pnp_p6_alarms.py
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
System: High-Speed Multi-Head Surface Mount Technology (SMT) Component Pick-and-Place Machine
Features:
- Multi-tier alarms: High-High (HH), High (H), Low (L), Low-Low (LL)
- Vacuum level drop (component drop detection during high-speed travel)
- Gantry linear motor following error (X1, X2, Y1, Y2)
- Vision placement offset mismatch (> 15 um)
- Tape feeder consecutive pick miss counter (>= 3 consecutive misses)
- Granite base seismic vibration spike (> 2.5 m/s2)
- Pneumatic board clamping pressure loss
- Deadband hysteresis and debounce qualification timers
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                 *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* --- 1. GANTRY LINEAR AXES FOLLOWING ERROR SUPERVISION --- *)")
    axes = [
        ("X1", "fGantryX1_Voted_um", "fMPC_X_Trajectory_k0_s0"),
        ("X2", "fGantryX2_Voted_um", "fMPC_X_Trajectory_k0_s2"),
        ("Y1", "fGantryY1_Voted_um", "fMPC_X_Trajectory_k0_s4"),
        ("Y2", "fGantryY2_Voted_um", "fMPC_X_Trajectory_k0_s6"),
    ]
    for axis, voted_pos, target_pos in axes:
        a(f"(* Axis {axis} Tracking Error Evaluation *)")
        a(f"IF ABS({voted_pos} - {target_pos}) > 35.0 THEN")
        a(f"    (* Following error exceeds critical trip limit *)")
        a(f"    tAlarmTimer_FollowingErr := tAlarmTimer_FollowingErr + REAL_TO_TIME(LREAL_TO_REAL(fDeltaT_s * 1000.0));")
        a(f"    IF tAlarmTimer_FollowingErr >= T#5MS THEN")
        a(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Gantry {axis} High-High Following Error Trip *)")
        a(f"        bSystemFaulted := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF ABS({voted_pos} - {target_pos}) < (35.0 - fAlarmDeadband_Pos_um) THEN")
        a(f"    tAlarmTimer_FollowingErr := T#0MS;")
        a(f"END_IF;")
    a("")

    a("(* --- 2. 16-NOZZLE VACUUM DROP (COMPONENT LOSS IN FLIGHT) DETECTION --- *)")
    for i in range(1, 17):
        a(f"IF bNozzleVacuumValve_H{i:02d}_Cmd AND (nPackML_State = 12 (* GANTRY_TRAVEL *)) THEN")
        a(f"    IF fNozzleVac_Voted_H{i:02d}_mbar > (fNozzleVacuumThreshold_mbar + fAlarmDeadband_Vac_mbar) THEN")
        a(f"        tAlarmTimer_VacDrop_H{i:02d} := tAlarmTimer_VacDrop_H{i:02d} + REAL_TO_TIME(LREAL_TO_REAL(fDeltaT_s * 1000.0));")
        a(f"        IF tAlarmTimer_VacDrop_H{i:02d} >= T#3MS THEN")
        a(f"            bAlarmLatched_VacDrop_H{i:02d} := TRUE;")
        a(f"            nConsecutiveMisses_H{i:02d} := nConsecutiveMisses_H{i:02d} + 1;")
        if i <= 8:
            a(f"            dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, {i+7}); (* Head {i:02d} Component Dropped Alarm *)")
        else:
            a(f"            dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, {i-1}); (* Head {i:02d} Component Dropped Alarm *)")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        tAlarmTimer_VacDrop_H{i:02d} := T#0MS;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"IF bReset OR bClearFaults THEN")
        a(f"    bAlarmLatched_VacDrop_H{i:02d} := FALSE;")
        a(f"    nConsecutiveMisses_H{i:02d} := 0;")
        a(f"END_IF;")
        a(f"IF nConsecutiveMisses_H{i:02d} >= 3 THEN")
        a(f"    (* 3 Consecutive pick failures on Head {i:02d}: Flag Feeder Empty or Nozzle Clogged *)")
        a(f"    dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, {i-1}); (* Feeder {i:02d} Pick Exhaustion Fault *)")
        a(f"    bSystemFaulted := TRUE;")
        a(f"END_IF;")
    a("")

    a("(* --- 3. FLY-BY VISION ALIGNMENT & 3D LASER COPLANARITY ANOMALY DETECTION --- *)")
    for i in range(1, 17):
        a(f"IF (ABS(fVisionOffset_X_H{i:02d}_um) > 15.0) OR (ABS(fVisionOffset_Y_H{i:02d}_um) > 15.0) THEN")
        a(f"    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, {i-1}); (* Head {i:02d} Component Position Out Of Tolerance *)")
        a(f"END_IF;")
        a(f"IF fVisionCoplanarityMaxDev_H{i:02d}_um > 12.0 THEN")
        a(f"    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, {i+15}); (* Head {i:02d} Lead Coplanarity Defect *)")
        a(f"    nDefectivePurgedCount := nDefectivePurgedCount + 1;")
        a(f"END_IF;")
    a("")

    a("(* --- 4. MACHINE GRANITE BASE VIBRATION SPIKE MONITORING --- *)")
    a("IF (ABS(fBaseAccelX_Voted_mps2) > fMaxPermissibleVibration_mps2) OR ")
    a("   (ABS(fBaseAccelY_Voted_mps2) > fMaxPermissibleVibration_mps2) OR ")
    a("   (ABS(fBaseAccelZ_Voted_mps2) > fMaxPermissibleVibration_mps2) THEN")
    a("    tAlarmTimer_BaseVib := tAlarmTimer_BaseVib + REAL_TO_TIME(LREAL_TO_REAL(fDeltaT_s * 1000.0));")
    a("    IF tAlarmTimer_BaseVib >= T#4MS THEN")
    a("        dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; (* Granite Base Seismic Vibration Spike HH Trip *)")
    a("        bSystemFaulted := TRUE;")
    a("    END_IF;")
    a("ELSIF (ABS(fBaseAccelX_Voted_mps2) < (fMaxPermissibleVibration_mps2 - fAlarmDeadband_Vib_mps2)) AND")
    a("      (ABS(fBaseAccelY_Voted_mps2) < (fMaxPermissibleVibration_mps2 - fAlarmDeadband_Vib_mps2)) AND")
    a("      (ABS(fBaseAccelZ_Voted_mps2) < (fMaxPermissibleVibration_mps2 - fAlarmDeadband_Vib_mps2)) THEN")
    a("    tAlarmTimer_BaseVib := T#0MS;")
    a("END_IF;")
    a("")

    a("(* --- 5. PNEUMATIC UTILITY & BOARD CLAMP PRESSURE VERIFICATION --- *)")
    a("IF fPneumaticMainLine_bar < 4.8 THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Low Main Air Pressure LL Trip *)")
    a("    bSystemFaulted := TRUE;")
    a("END_IF;")
    a("IF fVacuumEjectorHeader_kPa > -60.0 THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Inadequate Central Venturi Vacuum Trip *)")
    a("    bSystemFaulted := TRUE;")
    a("END_IF;")
    a("IF (nPackML_State >= 6 AND nPackML_State <= 15) AND (NOT bPCBClampedSensor) THEN")
    a("    tAlarmTimer_ClampPressure := tAlarmTimer_ClampPressure + REAL_TO_TIME(LREAL_TO_REAL(fDeltaT_s * 1000.0));")
    a("    IF tAlarmTimer_ClampPressure >= T#10MS THEN")
    a("        dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* In-Process PCB Clamp Pressure Loss HH Trip *)")
    a("        bSystemFaulted := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    tAlarmTimer_ClampPressure := T#0MS;")
    a("END_IF;")
    a("")

    a("(* --- 6. MASTER FAULT RESET & ALARM CLEARANCE --- *)")
    a("IF bReset OR bClearFaults THEN")
    a("    IF NOT bEmergencyStopActive AND bSafetySystemOk THEN")
    a("        dwAlarmWord2 := 16#00000000;")
    a("        dwAlarmWord3 := 16#00000000;")
    a("        dwAlarmWord4 := 16#00000000;")
    a("        dwAlarmWord5 := 16#00000000;")
    a("        dwAlarmWord6 := 16#00000000;")
    a("        dwAlarmWord7 := 16#00000000;")
    a("        dwAlarmWord8 := 16#00000000;")
    a("        bSystemFaulted := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_alarms()
    print(f"Phase 6 Generated: {len(content)} characters, {len(content.splitlines())} lines.")
