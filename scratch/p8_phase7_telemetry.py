# scratch/p8_phase7_telemetry.py
# -*- coding: utf-8 -*-
"""
Part 8: Phase 7 32-Bit Bit-Packed Industrial Telemetry & Diagnostics
Target: ~15,000 to 20,000 characters of detailed IEC 61131-3 code.
"""

def get_phase7_telemetry():
    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS*)")
    lines.append("(* ENCODES REAL-TIME OPERATIONAL METRICS, PACKML STATES, TMR MODES & SUBSYSTEMS   *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # Reset status words each scan
    lines.append("(* Sub-Step 7.1: Status Word Recurrent Reconstruction *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("dwStatusWord3 := 16#00000000;")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("")

    # Status Word 1 Packing: Core Discrete Flags & PackML State
    lines.append("(* Sub-Step 7.2: Status Word 1 (System States & Active PackML Sequencer) *)")
    lines.append("IF bCasterRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    lines.append("IF bDynamicSoftReductionActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    lines.append("IF bSecondaryCoolingActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    lines.append("IF bQuickOpenTriggered THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    lines.append("IF bBreakoutStickerWarning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    lines.append("IF bSafetyInterlockTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    lines.append("IF bDummyBarInserted THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    lines.append("IF bLadleTurretReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    lines.append("IF bTundishSlideGateOpen THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;")
    lines.append("IF bFlyingTorchReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;")
    lines.append("IF bManualOverride THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;")
    lines.append("")
    lines.append("(* PackML State Bits Packed into Byte 2 (Bits 16-23) *)")
    lines.append("dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(ePackMLState), 16);")
    lines.append("")

    # Status Word 3 Packing: DSR Segment Engagement
    lines.append("(* Sub-Step 7.3: Status Word 3 (8-Segment DSR Taper & Hydraulic Clamping Status) *)")
    for s in range(8):
        lines.append(f"IF (fSegmentPressCmd_{s+1}_bar >= 140.00000000) AND (fSegmentPressCmd_{s+1}_bar <= 265.00000000) THEN")
        lines.append(f"    dwStatusWord3 := dwStatusWord3 OR {hex(1 << s)};")
        lines.append(f"END_IF;")
        lines.append(f"IF ABS(fSegmentGapCmd_{s+1}_mm - fVoted_RollGap_mm) <= 1.00000000 THEN")
        lines.append(f"    dwStatusWord3 := dwStatusWord3 OR {hex(1 << (s + 8))};")
        lines.append(f"END_IF;")
        lines.append(f"IF fSegmentForceFB_{s+1}_kN <= 3500.00000000 THEN")
        lines.append(f"    dwStatusWord3 := dwStatusWord3 OR {hex(1 << (s + 16))};")
        lines.append(f"END_IF;")
        lines.append("")

    # Status Word 4 Packing: 12-Zone Secondary Spray Mist Status
    lines.append("(* Sub-Step 7.4: Status Word 4 (12-Zone Spray Mist Active & Air Flow Verification) *)")
    for z in range(12):
        lines.append(f"IF fZoneWaterFlowCmd_{z+1}_lpmin >= 25.00000000 THEN")
        lines.append(f"    dwStatusWord4 := dwStatusWord4 OR {hex(1 << z)};")
        lines.append(f"END_IF;")
        lines.append(f"IF fZoneAirPressFB_{z+1}_bar >= 3.00000000 THEN")
        lines.append(f"    dwStatusWord4 := dwStatusWord4 OR {hex(1 << (z + 16))};")
        lines.append(f"END_IF;")
        lines.append("")

    # Recurrent Execution Task Counter
    lines.append("(* Sub-Step 7.5: Recurrent Scan Execution Counter Step *)")
    lines.append("nExecutionCounter := nExecutionCounter + 1;")
    lines.append("IF nExecutionCounter >= 2147483640 THEN")
    lines.append("    nExecutionCounter := 1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    return "\n".join(lines)
