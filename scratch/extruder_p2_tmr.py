#!/usr/bin/env python3
"""
scratch/extruder_p2_tmr.py
Generates Phase 2: Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Debounce
and Bumpless Rate-of-Change Degradation for 6 Sensor Triads.
"""

def generate_p2_tmr() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS FILTER   *)")
    lines.append("(* Six Redundant Sensor Triads:                                                             *)")
    lines.append("(* 1. Extruder Melt Pressure [bar]                                                          *)")
    lines.append("(* 2. Adapter Die Melt Temperature [deg C]                                                  *)")
    lines.append("(* 3. Barrel Zone 06 Deep-Well Temperature [deg C]                                          *)")
    lines.append("(* 4. Melt Gear Pump Suction Pressure [bar]                                                 *)")
    lines.append("(* 5. High-Vacuum Devolatilization Level [bar]                                              *)")
    lines.append("(* 6. Main Screw Drive Shaft Torque Load [%]                                                *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    triads = [
        {
            "name": "MeltPress",
            "desc": "Extruder Discharge Melt Pressure Transducers",
            "unit": "bar",
            "in_A": "rSensor_MeltPress_ChA", "in_B": "rSensor_MeltPress_ChB", "in_C": "rSensor_MeltPress_ChC",
            "hlth_A": "bSensor_MeltPress_Health_ChA", "hlth_B": "bSensor_MeltPress_Health_ChB", "hlth_C": "bSensor_MeltPress_Health_ChC",
            "out_voted": "rMeltPress_Voted",
            "safe_default": "45.0",
            "slew_rate": "35.0"
        },
        {
            "name": "DieTemp",
            "desc": "Adapter Die Melt Temperature Thermocouples",
            "unit": "deg C",
            "in_A": "rSensor_DieTemp_ChA", "in_B": "rSensor_DieTemp_ChB", "in_C": "rSensor_DieTemp_ChC",
            "hlth_A": "bSensor_DieTemp_Health_ChA", "hlth_B": "bSensor_DieTemp_Health_ChB", "hlth_C": "bSensor_DieTemp_Health_ChC",
            "out_voted": "rDieTemp_Voted",
            "safe_default": "220.0",
            "slew_rate": "10.0"
        },
        {
            "name": "Z6Temp",
            "desc": "Barrel Zone 06 Dispersive Kneading Deep-Well RTD",
            "unit": "deg C",
            "in_A": "rSensor_Z6Temp_ChA", "in_B": "rSensor_Z6Temp_ChB", "in_C": "rSensor_Z6Temp_ChC",
            "hlth_A": "bSensor_Z6Temp_Health_ChA", "hlth_B": "bSensor_Z6Temp_Health_ChB", "hlth_C": "bSensor_Z6Temp_Health_ChC",
            "out_voted": "rZ6Temp_Voted",
            "safe_default": "210.0",
            "slew_rate": "10.0"
        },
        {
            "name": "GearInPress",
            "desc": "Melt Gear Pump Inlet Suction Pressure Transducers",
            "unit": "bar",
            "in_A": "rSensor_GearInPress_ChA", "in_B": "rSensor_GearInPress_ChB", "in_C": "rSensor_GearInPress_ChC",
            "hlth_A": "bSensor_GearInPress_Health_ChA", "hlth_B": "bSensor_GearInPress_Health_ChB", "hlth_C": "bSensor_GearInPress_Health_ChC",
            "out_voted": "rGearInPress_Voted",
            "safe_default": "45.0",
            "slew_rate": "30.0"
        },
        {
            "name": "Vac",
            "desc": "High-Vacuum Degassing Vent Piezoresistive Transmitters",
            "unit": "bar",
            "in_A": "rSensor_Vac_ChA", "in_B": "rSensor_Vac_ChB", "in_C": "rSensor_Vac_ChC",
            "hlth_A": "bSensor_Vac_Health_ChA", "hlth_B": "bSensor_Vac_Health_ChB", "hlth_C": "bSensor_Vac_Health_ChC",
            "out_voted": "rVacuumLevel_Voted",
            "safe_default": "-0.980",
            "slew_rate": "0.20"
        },
        {
            "name": "Torque",
            "desc": "Main Drive Inverter Motor Shaft Torque Load Telemetry",
            "unit": "%",
            "in_A": "rSensor_Torque_ChA", "in_B": "rSensor_Torque_ChB", "in_C": "rSensor_Torque_ChC",
            "hlth_A": "bSensor_Torque_Health_ChA", "hlth_B": "bSensor_Torque_Health_ChB", "hlth_C": "bSensor_Torque_Health_ChC",
            "out_voted": "rTorque_Voted",
            "safe_default": "50.0",
            "slew_rate": "50.0"
        }
    ]

    for t in triads:
        name = t["name"]
        unit = t["unit"]
        lines.append(f"(* --- TMR Triad: {t['desc']} [{unit}] --- *)")
        lines.append(f"(* Step 1: Health Evaluation and Discrepancy Debounce Accumulation *)")
        lines.append(f"IF NOT {t['hlth_A']} THEN")
        lines.append(f"    bTMR_{name}_ChA_Faulted := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['hlth_B']} THEN")
        lines.append(f"    bTMR_{name}_ChB_Faulted := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['hlth_C']} THEN")
        lines.append(f"    bTMR_{name}_ChC_Faulted := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Discrepancy calculations
        lines.append(f"(* Pairwise Inter-Channel Discrepancy Calculations *)")
        lines.append(f"IF ({t['in_A']} - {t['in_B']}) > rTMR_{name}_Tolerance OR ({t['in_B']} - {t['in_A']}) > rTMR_{name}_Tolerance THEN")
        lines.append(f"    IF ({t['in_A']} - {t['in_C']}) > rTMR_{name}_Tolerance OR ({t['in_C']} - {t['in_A']}) > rTMR_{name}_Tolerance THEN")
        lines.append(f"        rTMR_{name}_Timer_A_Discrep := rTMR_{name}_Timer_A_Discrep + rCycleDeltaSec;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{name}_Timer_A_Discrep := 0.0;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF ({t['in_B']} - {t['in_C']}) > rTMR_{name}_Tolerance OR ({t['in_C']} - {t['in_B']}) > rTMR_{name}_Tolerance THEN")
        lines.append(f"        rTMR_{name}_Timer_B_Discrep := rTMR_{name}_Timer_B_Discrep + rCycleDeltaSec;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{name}_Timer_B_Discrep := 0.0;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    rTMR_{name}_Timer_A_Discrep := 0.0;")
        lines.append(f"    rTMR_{name}_Timer_B_Discrep := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['in_C']} - {t['in_A']}) > rTMR_{name}_Tolerance OR ({t['in_A']} - {t['in_C']}) > rTMR_{name}_Tolerance THEN")
        lines.append(f"    IF ({t['in_C']} - {t['in_B']}) > rTMR_{name}_Tolerance OR ({t['in_B']} - {t['in_C']}) > rTMR_{name}_Tolerance THEN")
        lines.append(f"        rTMR_{name}_Timer_C_Discrep := rTMR_{name}_Timer_C_Discrep + rCycleDeltaSec;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{name}_Timer_C_Discrep := 0.0;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    rTMR_{name}_Timer_C_Discrep := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        # Latch faults on timer expiration
        lines.append(f"(* Latch Fault when Discrepancy Exceeds Debounce Window *)")
        lines.append(f"IF rTMR_{name}_Timer_A_Discrep >= rTMR_{name}_DebounceLimitSec THEN")
        lines.append(f"    bTMR_{name}_ChA_Faulted := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF rTMR_{name}_Timer_B_Discrep >= rTMR_{name}_DebounceLimitSec THEN")
        lines.append(f"    bTMR_{name}_ChB_Faulted := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF rTMR_{name}_Timer_C_Discrep >= rTMR_{name}_DebounceLimitSec THEN")
        lines.append(f"    bTMR_{name}_ChC_Faulted := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Reset command processing
        lines.append(f"(* Manual Reset and Re-Validation of Sensors *)")
        lines.append(f"IF bReset THEN")
        lines.append(f"    IF {t['hlth_A']} AND rTMR_{name}_Timer_A_Discrep < rTMR_{name}_DebounceLimitSec THEN")
        lines.append(f"        bTMR_{name}_ChA_Faulted := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {t['hlth_B']} AND rTMR_{name}_Timer_B_Discrep < rTMR_{name}_DebounceLimitSec THEN")
        lines.append(f"        bTMR_{name}_ChB_Faulted := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {t['hlth_C']} AND rTMR_{name}_Timer_C_Discrep < rTMR_{name}_DebounceLimitSec THEN")
        lines.append(f"        bTMR_{name}_ChC_Faulted := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Degradation Mode Selection
        lines.append(f"(* Step 2: Degradation Architecture Selection & Voting *)")
        lines.append(f"IF NOT bTMR_{name}_ChA_Faulted AND NOT bTMR_{name}_ChB_Faulted AND NOT bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* All 3 Channels Healthy: Full 2oo3 Median Voting Algorithm *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 3;")
        lines.append(f"    IF ({t['in_A']} <= {t['in_B']} AND {t['in_B']} <= {t['in_C']}) OR ({t['in_C']} <= {t['in_B']} AND {t['in_B']} <= {t['in_A']}) THEN")
        lines.append(f"        rTMR_{name}_Voted_Prev := {t['in_B']};")
        lines.append(f"    ELSIF ({t['in_B']} <= {t['in_A']} AND {t['in_A']} <= {t['in_C']}) OR ({t['in_C']} <= {t['in_A']} AND {t['in_A']} <= {t['in_B']}) THEN")
        lines.append(f"        rTMR_{name}_Voted_Prev := {t['in_A']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{name}_Voted_Prev := {t['in_C']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF NOT bTMR_{name}_ChA_Faulted AND NOT bTMR_{name}_ChB_Faulted AND bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* Channel C Tripped: Degraded 1oo2 Average Between A & B *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 2;")
        lines.append(f"    rTMR_{name}_Voted_Prev := 0.50 * ({t['in_A']} + {t['in_B']});")
        lines.append(f"ELSIF NOT bTMR_{name}_ChA_Faulted AND bTMR_{name}_ChB_Faulted AND NOT bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* Channel B Tripped: Degraded 1oo2 Average Between A & C *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 2;")
        lines.append(f"    rTMR_{name}_Voted_Prev := 0.50 * ({t['in_A']} + {t['in_C']});")
        lines.append(f"ELSIF bTMR_{name}_ChA_Faulted AND NOT bTMR_{name}_ChB_Faulted AND NOT bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* Channel A Tripped: Degraded 1oo2 Average Between B & C *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 2;")
        lines.append(f"    rTMR_{name}_Voted_Prev := 0.50 * ({t['in_B']} + {t['in_C']});")
        lines.append(f"ELSIF NOT bTMR_{name}_ChA_Faulted AND bTMR_{name}_ChB_Faulted AND bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* Channels B & C Tripped: Emergency 1oo1 Single Survivor Ch A *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 1;")
        lines.append(f"    rTMR_{name}_Voted_Prev := {t['in_A']};")
        lines.append(f"ELSIF bTMR_{name}_ChA_Faulted AND NOT bTMR_{name}_ChB_Faulted AND bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* Channels A & C Tripped: Emergency 1oo1 Single Survivor Ch B *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 1;")
        lines.append(f"    rTMR_{name}_Voted_Prev := {t['in_B']};")
        lines.append(f"ELSIF bTMR_{name}_ChA_Faulted AND bTMR_{name}_ChB_Faulted AND NOT bTMR_{name}_ChC_Faulted THEN")
        lines.append(f"    (* Channels A & B Tripped: Emergency 1oo1 Single Survivor Ch C *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 1;")
        lines.append(f"    rTMR_{name}_Voted_Prev := {t['in_C']};")
        lines.append(f"ELSE")
        lines.append(f"    (* All 3 Channels Discredited: Failsafe Fallback to Conservative Parameter *)")
        lines.append(f"    nTMR_{name}_DegradationMode := 0;")
        lines.append(f"    rTMR_{name}_Voted_Prev := {t['safe_default']};")
        lines.append(f"END_IF;")
        lines.append("")

        # Step 3: Bumpless Rate-of-Change Filter and Output Assignment
        lines.append(f"(* Step 3: Bumpless Slew Rate Clamping & Signal Assignment *)")
        lines.append(f"IF ({t['out_voted']} - rTMR_{name}_Voted_Prev) > (rTMR_{name}_SlewMaxRate * rCycleDeltaSec) THEN")
        lines.append(f"    {t['out_voted']} := {t['out_voted']} - (rTMR_{name}_SlewMaxRate * rCycleDeltaSec);")
        lines.append(f"ELSIF (rTMR_{name}_Voted_Prev - {t['out_voted']}) > (rTMR_{name}_SlewMaxRate * rCycleDeltaSec) THEN")
        lines.append(f"    {t['out_voted']} := {t['out_voted']} + (rTMR_{name}_SlewMaxRate * rCycleDeltaSec);")
        lines.append(f"ELSE")
        lines.append(f"    {t['out_voted']} := rTMR_{name}_Voted_Prev;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p2_tmr()
    print(f"Phase 2 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
