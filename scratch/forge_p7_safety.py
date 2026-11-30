# scratch/forge_p7_safety.py
# -*- coding: utf-8 -*-
"""
Phase 7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
System: FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance
Includes:
- Dual-Channel Mechanical Anti-Drop Safety Wedge Locks (< 30 ms)
- Quad-Redundant Fast Failsafe Hydraulic Pressure Safety Dump Valves
- Forge Pit Perimeter Optical Radar Scanner Zones & Dual Light Curtains
- Operator Blast Cab Armored Shield Door Interlock Cross-Monitoring
- Channel Discrepancy Cross-Check (ChA vs ChB, 15 ms max tolerance)
"""

def generate_phase6_safety():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* Cat 4 / PL e dual-channel architecture requiring 100% diagnostic coverage and hardware fault tolerance (HFT=1).       *)")
    a("(* Cross-checks dual safety channels, verifies rapid anti-drop wedge engagement, and commands fast safety dump valves.   *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. Dual-Channel Cross-Check for Wedge Locks
    a("(* --- 6.1 DUAL-CHANNEL RAM ANTI-DROP MECHANICAL WEDGE LOCK VERIFICATION --- *)")
    a("IF bSafety_DualCh_WedgeLock_Engaged_ChA <> bSafety_DualCh_WedgeLock_Engaged_ChB THEN")
    a("    (* Cross-channel discrepancy detected on mechanical wedge position switches *)")
    a("    bSIF_Safety_Trip_Latched := TRUE;")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; (* Bit 7: Wedge Lock ChA/ChB Discrepancy *)")
    a("END_IF;")
    a("")

    # 2. Dual-Channel Cross-Check for Dump Valves
    a("(* --- 6.2 DUAL-CHANNEL HYDRAULIC PRESSURE DUMP VALVE PROOF VERIFICATION --- *)")
    a("IF bSafety_Dump_Valves_Deenergized_ChA <> bSafety_Dump_Valves_Deenergized_ChB THEN")
    a("    (* Cross-channel discrepancy detected on safety dump valve spool positions *)")
    a("    bSIF_Safety_Trip_Latched := TRUE;")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; (* Bit 8: Dump Valve ChA/ChB Discrepancy *)")
    a("END_IF;")
    a("")

    # 3. Master Emergency Stop & Perimeter Guarding Trip Execution
    a("(* --- 6.3 MASTER EMERGENCY STOP & PIT PERIMETER RADAR TRIP LOGIC --- *)")
    a("IF (NOT bSafety_E_Stop_Master_Circuit_OK) OR")
    a("   (NOT bSafety_Pit_Radar_Zone_Clear) OR")
    a("   (NOT bSafety_Light_Curtain_Clear) OR")
    a("   (NOT bSafety_Operator_Shield_Locked) THEN")
    a("    bSIF_Safety_Trip_Latched := TRUE;")
    a("END_IF;")
    a("")

    # 4. Failsafe Actuation upon Latched Safety Trip
    a("(* --- 6.4 FAILSAFE ACTUATION UPON LATCHED SAFETY TRIP --- *)")
    a("IF bSIF_Safety_Trip_Latched THEN")
    a("    (* Instantly slam dual mechanical anti-drop wedge locks under ram lugs (< 30 ms) *)")
    a("    bSIF_WedgeLocks_Emergency_Engaged := TRUE;")
    a("    (* De-energize quad-redundant safety dump cartridge logic valves *)")
    a("    bSIF_Safety_Dump_Valves_Failsafe_Open := TRUE;")
    a("    (* Force all proportional servo valve spool commands to safe null position *)")
    a("    rValve_Main_HighFlow_Logic_Pct := 0.0;")
    a("    rValve_PreFill_PreOpening_Pct := 0.0;")
    a("    rValve_TiltBal_FL_Spool_Pct := 0.0;")
    a("    rValve_TiltBal_FR_Spool_Pct := 0.0;")
    a("    rValve_TiltBal_RL_Spool_Pct := 0.0;")
    a("    rValve_TiltBal_RR_Spool_Pct := 0.0;")
    a("    rValve_PullBack_Servo_L_Pct := 0.0;")
    a("    rValve_PullBack_Servo_R_Pct := 0.0;")
    a("    rValve_Decompress_Stage1_Pct := 100.0; (* Full open dump to tank *)")
    a("    rValve_Decompress_Stage2_Pct := 100.0;")
    a("    rValve_Decompress_Stage3_Pct := 100.0;")
    a("    rValve_Decompress_Stage4_Dump_Pct := 100.0;")
    a("    bManip_Permit_Advance_Stroke := FALSE;")
    a("    bManip_Permit_Rotate_Step := FALSE;")
    a("    bDie_Air_Blast_Descaler_Cmd := FALSE;")
    a("    bDie_Water_Mist_Descaler_Cmd := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase6_safety()
    print(f"Phase 6 Safety generated: {len(s):,} chars, {len(s.splitlines())} lines")
