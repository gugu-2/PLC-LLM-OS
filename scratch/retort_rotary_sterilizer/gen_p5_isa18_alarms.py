# scratch/retort_rotary_sterilizer/gen_p5_isa18_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Engine.
Covers 8 critical industrial variables:
  1. Retort Vessel Steam Temperature [deg C]
  2. Retort Vessel Shell Total Static Pressure [bar]
  3. Dynamic Overpressure Margin [bar]
  4. Quench Cold Water Spray Pressure [bar]
  5. Rotor Reel Drive Torque [Nm]
  6. Infeed Airlock Differential Pressure [mbar]
  7. Condensate Sump Liquid Level [mm]
  8. Can Cold-Spot Lethality Accumulation Deficit [F0]
"""

def generate_phase5() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)")
    a("(* Alarm Architecture: 4-Tier Hierarchical Trip Limits (HH, H, L, LL) across 8 Process Channels.        *)")
    a("(* Features: Deadband hysteresis to prevent chatter, independent persistence debounce integrators,      *)")
    a("(*           state latching for safety-critical trips (HH/LL), and operator acknowledgment logic.    *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* First scan initialization of alarm thresholds and deadbands *)")
    a("IF bFirstScan THEN")
    a("    (* Channel 1: Retort Vessel Steam Temperature [deg C] *)")
    a("    aAlarm_HH_Limit[1] := 138.0; (* Dangerous Over-Cooking / Vessel Thermal Stress *)")
    a("    aAlarm_H_Limit[1] := 134.0;  (* Thermal High Warning *)")
    a("    aAlarm_L_Limit[1] := 118.0;  (* Under-Processing Thermal Risk Warning *)")
    a("    aAlarm_LL_Limit[1] := 112.0; (* Critical Inactivation Loss Trip *)")
    a("    aAlarm_Deadband[1] := 0.75;  (* Hysteresis [deg C] *)")
    a("    aAlarm_DebounceTime[1] := 1.50; (* Debounce [sec] *)")
    a("")
    a("    (* Channel 2: Retort Vessel Total Pressure [bar] *)")
    a("    aAlarm_HH_Limit[2] := 4.20; (* Structural Overpressure Risk *)")
    a("    aAlarm_H_Limit[2] := 3.80;  (* High Operating Pressure *)")
    a("    aAlarm_L_Limit[2] := 1.80;  (* Low Pressure Warning *)")
    a("    aAlarm_LL_Limit[2] := 1.20; (* Critical Pressure Loss (Pouch Burst Danger) *)")
    a("    aAlarm_Deadband[2] := 0.050; (* Hysteresis [bar] *)")
    a("    aAlarm_DebounceTime[2] := 1.00; (* Debounce [sec] *)")
    a("")
    a("    (* Channel 3: Dynamic Overpressure Margin [bar] *)")
    a("    aAlarm_HH_Limit[3] := 1.20; (* Excess Overpressure (Can Paneling / Buckling Danger) *)")
    a("    aAlarm_H_Limit[3] := 0.85;  (* Overpressure Warning High *)")
    a("    aAlarm_L_Limit[3] := 0.15;  (* Overpressure Warning Low *)")
    a("    aAlarm_LL_Limit[3] := 0.05; (* Critical Under-Overpressure (Pouch Seal Rupture Risk) *)")
    a("    aAlarm_Deadband[3] := 0.030; (* Hysteresis [bar] *)")
    a("    aAlarm_DebounceTime[3] := 0.80; (* Debounce [sec] *)")
    a("")
    a("    (* Channel 4: Quench Cold Water Spray Pressure [bar] *)")
    a("    aAlarm_HH_Limit[4] := 6.50; (* Water Header Overpressure *)")
    a("    aAlarm_H_Limit[4] := 5.20;  (* Water Header High *)")
    a("    aAlarm_L_Limit[4] := 2.20;  (* Inadequate Quench Spray Flow Warning *)")
    a("    aAlarm_LL_Limit[4] := 1.20; (* Critical Cooling Loss Trip *)")
    a("    aAlarm_Deadband[4] := 0.100; (* Hysteresis [bar] *)")
    a("    aAlarm_DebounceTime[4] := 2.00; (* Debounce [sec] *)")
    a("")
    a("    (* Channel 5: Spiral Rotor Drive Torque [Nm] *)")
    a("    aAlarm_HH_Limit[5] := 1850.0; (* Mechanical Can Jam Immediate Shear Protection *)")
    a("    aAlarm_H_Limit[5] := 1450.0; (* High Friction Warning *)")
    a("    aAlarm_L_Limit[5] := 150.0;  (* Unloaded / Disengaged Drive Warning *)")
    a("    aAlarm_LL_Limit[5] := 50.0;   (* Broken Coupling / Shaft Disconnect *)")
    a("    aAlarm_Deadband[5] := 35.0;  (* Hysteresis [Nm] *)")
    a("    aAlarm_DebounceTime[5] := 0.50; (* Fast Debounce [sec] *)")
    a("")
    a("    (* Channel 6: Infeed Airlock Differential Pressure [mbar] *)")
    a("    aAlarm_HH_Limit[6] := 1800.0; (* Seal Chamber Overpressure *)")
    a("    aAlarm_H_Limit[6] := 1200.0; (* High Differential Warning *)")
    a("    aAlarm_L_Limit[6] := -200.0; (* Negative Pressure Warning *)")
    a("    aAlarm_LL_Limit[6] := -400.0; (* Severe Seal Inversion Trip *)")
    a("    aAlarm_Deadband[6] := 25.0;  (* Hysteresis [mbar] *)")
    a("    aAlarm_DebounceTime[6] := 1.50; (* Debounce [sec] *)")
    a("")
    a("    (* Channel 7: Condensate Sump Liquid Level [mm] *)")
    a("    aAlarm_HH_Limit[7] := 180.0; (* Sump Flooding / Can Water-Logging Danger *)")
    a("    aAlarm_H_Limit[7] := 120.0; (* Sump Level High Warning *)")
    a("    aAlarm_L_Limit[7] := 15.0;  (* Low Level Warning *)")
    a("    aAlarm_LL_Limit[7] := 0.0;   (* Dry Sump / Steam Blow-Through Danger *)")
    a("    aAlarm_Deadband[7] := 5.0;   (* Hysteresis [mm] *)")
    a("    aAlarm_DebounceTime[7] := 2.50; (* Debounce [sec] *)")
    a("")
    a("    (* Channel 8: Can Cold-Spot Lethality Accumulation Deficit [F0] *)")
    a("    aAlarm_HH_Limit[8] := 16.0; (* Over-Cook Thermal Degradation *)")
    a("    aAlarm_H_Limit[8] := 12.0; (* High Lethality Warning *)")
    a("    aAlarm_L_Limit[8] := 5.80; (* Marginal Lethality Warning *)")
    a("    aAlarm_LL_Limit[8] := 4.50; (* Critical Under-Processing Defect Latch *)")
    a("    aAlarm_Deadband[8] := 0.20; (* Hysteresis [F0] *)")
    a("    aAlarm_DebounceTime[8] := 3.00; (* Debounce [sec] *)")
    a("END_IF;")
    a("")

    channels = [
        {"idx": 1, "var": "x_State[1]", "name": "Vessel Steam Temperature", "unit": "deg C"},
        {"idx": 2, "var": "x_State[2]", "name": "Vessel Total Pressure", "unit": "bar"},
        {"idx": 3, "var": "rOverpressureMargin_Act", "name": "Dynamic Overpressure Margin", "unit": "bar"},
        {"idx": 4, "var": "aTMR_VotedValue[3]", "name": "Quench Spray Pressure", "unit": "bar"},
        {"idx": 5, "var": "rTQ_RotorTorque_Nm", "name": "Spiral Rotor Torque", "unit": "Nm"},
        {"idx": 6, "var": "aTMR_VotedValue[4]", "name": "Airlock Differential Pressure", "unit": "mbar"},
        {"idx": 7, "var": "rLT_CondensateSumpLevel_mm", "name": "Condensate Sump Level", "unit": "mm"},
        {"idx": 8, "var": "rOut_MinZoneLethality_F0", "name": "Minimum Zone Lethality", "unit": "F0"}
    ]

    for c in channels:
        idx = c["idx"]
        var = c["var"]
        name = c["name"]
        unit = c["unit"]

        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* Alarm Channel #{idx}: {name} [{unit}] Evaluation                                                      *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* High-High (HH) Alarm Evaluation *)")
        a(f"IF {var} >= aAlarm_HH_Limit[{idx}] THEN")
        a(f"    aAlarm_Timer_HH[{idx}] := aAlarm_Timer_HH[{idx}] + rCycleDt_sec;")
        a(f"    IF aAlarm_Timer_HH[{idx}] >= aAlarm_DebounceTime[{idx}] THEN")
        a(f"        aAlarm_Active_HH[{idx}] := TRUE;")
        a(f"        aAlarm_Latched_HH[{idx}] := TRUE;")
        a(f"        aAlarm_Unacknowledged[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {var} < (aAlarm_HH_Limit[{idx}] - aAlarm_Deadband[{idx}]) THEN")
        a(f"    aAlarm_Timer_HH[{idx}] := 0.0;")
        a(f"    aAlarm_Active_HH[{idx}] := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* High (H) Warning Evaluation *)")
        a(f"IF {var} >= aAlarm_H_Limit[{idx}] AND {var} < aAlarm_HH_Limit[{idx}] THEN")
        a(f"    aAlarm_Timer_H[{idx}] := aAlarm_Timer_H[{idx}] + rCycleDt_sec;")
        a(f"    IF aAlarm_Timer_H[{idx}] >= aAlarm_DebounceTime[{idx}] THEN")
        a(f"        aAlarm_Active_H[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {var} < (aAlarm_H_Limit[{idx}] - aAlarm_Deadband[{idx}]) THEN")
        a(f"    aAlarm_Timer_H[{idx}] := 0.0;")
        a(f"    aAlarm_Active_H[{idx}] := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* Low (L) Warning Evaluation *)")
        a(f"IF {var} <= aAlarm_L_Limit[{idx}] AND {var} > aAlarm_LL_Limit[{idx}] THEN")
        a(f"    aAlarm_Timer_L[{idx}] := aAlarm_Timer_L[{idx}] + rCycleDt_sec;")
        a(f"    IF aAlarm_Timer_L[{idx}] >= aAlarm_DebounceTime[{idx}] THEN")
        a(f"        aAlarm_Active_L[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {var} > (aAlarm_L_Limit[{idx}] + aAlarm_Deadband[{idx}]) THEN")
        a(f"    aAlarm_Timer_L[{idx}] := 0.0;")
        a(f"    aAlarm_Active_L[{idx}] := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* Low-Low (LL) Alarm Evaluation *)")
        a(f"IF {var} <= aAlarm_LL_Limit[{idx}] THEN")
        a(f"    aAlarm_Timer_LL[{idx}] := aAlarm_Timer_LL[{idx}] + rCycleDt_sec;")
        a(f"    IF aAlarm_Timer_LL[{idx}] >= aAlarm_DebounceTime[{idx}] THEN")
        a(f"        aAlarm_Active_LL[{idx}] := TRUE;")
        a(f"        aAlarm_Latched_LL[{idx}] := TRUE;")
        a(f"        aAlarm_Unacknowledged[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {var} > (aAlarm_LL_Limit[{idx}] + aAlarm_Deadband[{idx}]) THEN")
        a(f"    aAlarm_Timer_LL[{idx}] := 0.0;")
        a(f"    aAlarm_Active_LL[{idx}] := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* Operator Reset & Unlatch for Channel #{idx} *)")
        a(f"IF bCmd_AlarmAck THEN")
        a(f"    aAlarm_Unacknowledged[{idx}] := FALSE;")
        a(f"    IF NOT aAlarm_Active_HH[{idx}] THEN")
        a(f"        aAlarm_Latched_HH[{idx}] := FALSE;")
        a(f"    END_IF;")
        a(f"    IF NOT aAlarm_Active_LL[{idx}] THEN")
        a(f"        aAlarm_Latched_LL[{idx}] := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    a("(* Process Deviation Latch: If Temperature or Pressure violates limits during active cook *)")
    a("IF (nPackML_State = 7) AND (aAlarm_Active_L[1] OR aAlarm_Active_LL[1] OR aAlarm_Active_L[2] OR aAlarm_Active_LL[2]) THEN")
    a("    bOut_ProcessDeviationActive := TRUE;")
    a("ELSIF NOT aAlarm_Active_L[1] AND NOT aAlarm_Active_LL[1] AND NOT aAlarm_Active_L[2] AND NOT aAlarm_Active_LL[2] THEN")
    a("    bOut_ProcessDeviationActive := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p5 = generate_phase5()
    print(f"Phase 5 generated: {len(p5):,d} characters, {len(p5.splitlines()):,d} lines")
