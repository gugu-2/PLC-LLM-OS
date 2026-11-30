# scratch/ccm/ccm_p7_safety.py
# -*- coding: utf-8 -*-
"""
Module 7: Phase 6 Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
Includes:
- Dual-channel E-stop cross-monitoring with discrepancy timer
- High-speed tundish slide gate emergency cutoff (< 0.8s)
- Secondary cooling steam explosion containment lock
- Hydraulic accumulator high-pressure isolation
- Flying torch cut enclosure safety interlock
"""

def generate_phase6_safety():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    lines.append("(* 6.1 Dual-Channel Emergency Stop Cross-Monitoring *)")
    lines.append("IF bMaster_EmergencyStop_ChA <> bMaster_EmergencyStop_ChB THEN")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        nSIF_EStop_Discrepancy_ms := nSIF_EStop_Discrepancy_ms + 1;")
    lines.append("    END_IF;")
    lines.append("    IF nSIF_EStop_Discrepancy_ms >= 100 THEN")
    lines.append("        (* Cross-channel discrepancy fault *)")
    lines.append("        bSIF_EStop_ChA_Healthy := FALSE;")
    lines.append("        bSIF_EStop_ChB_Healthy := FALSE;")
    lines.append("        dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: E-Stop Channel Discrepancy *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    nSIF_EStop_Discrepancy_ms := 0;")
    lines.append("    bSIF_EStop_ChA_Healthy := bMaster_EmergencyStop_ChA;")
    lines.append("    bSIF_EStop_ChB_Healthy := bMaster_EmergencyStop_ChB;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 6.2 High-Speed Emergency Molten Steel Cutoff Gate (< 800 ms PL e Response) *)")
    lines.append("IF (NOT bSIF_EStop_ChA_Healthy) OR (NOT bSIF_EStop_ChB_Healthy) OR bBOEW_Sticker_Warning_Latched OR bSIF_EmergencyDump_Latched THEN")
    lines.append("    bTundish_EmergencyGate_Drop := TRUE; (* Gravity + pneumatic spring dump *)")
    lines.append("    rTundish_SlideGate_Cmd_Pct := 0.0;")
    lines.append("    bStrand_PinchRoll_Clamp_Cmd := TRUE; (* Lock pinch rolls onto billet to prevent runout *)")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Tundish Emergency Cutoff Tripped *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 6.3 Secondary Spray Chamber Steam Explosion Containment Lock *)")
    lines.append("(* Spray chamber enclosure doors must remain pneumatically locked during casting *)")
    lines.append("IF (rVoted_Strand_Speed_m_min > 0.05) OR (nFSM_State >= 40 AND nFSM_State <= 140) THEN")
    lines.append("    bSIF_SteamExplosion_ZoneLock := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF_SteamExplosion_ZoneLock := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 6.4 Hydraulic Accumulator High-Pressure Isolation *)")
    lines.append("IF (NOT bSIF_EStop_ChA_Healthy) OR (rOsc_HydraulicPressure_bar < 90.0) THEN")
    lines.append("    bSIF_HydraulicAccumulator_Lock := TRUE; (* Isolate high-pressure fluid reservoir *)")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Bit 3: Hydraulic Accumulator Dumped *)")
    lines.append("ELSE")
    lines.append("    bSIF_HydraulicAccumulator_Lock := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 6.5 Flying Torch Enclosure Perimeter Protection *)")
    lines.append("IF (NOT bSIF_TorchEnclosure_Safe) AND (nFSM_State = 100) THEN")
    lines.append("    bTorch_Cutting_Oxygen_Solenoid := FALSE;")
    lines.append("    bTorch_Carriage_Clamping_Cmd := FALSE;")
    lines.append("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Bit 0: Torch Laser Fence Breach *)")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6_safety()
    print(f"Phase 6 Safety length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
