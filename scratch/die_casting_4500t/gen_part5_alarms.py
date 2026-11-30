#!/usr/bin/env python3
"""
gen_part5_alarms.py
Generates Phase 5: Completely unrolled ANSI/ISA-18.2 Multi-Tier Process Alarms
across 16 Giga-Press process variables with HH, H, L, LL limits, deadband hysteresis,
debounce timers, shelving, priority escalation, and 24-zone thermal fault register.
"""

def generate_part5() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE       === *)")
    a("(* ================================================================================================== *)")
    a("")
    a("(* Step 5.1: Map Live Voted Telemetry & Diagnostics into 16-Channel ISA-18.2 PV Vector *)")
    a("arrISA_PV[1]  := rVotedClampForce_kN;       (* Clamping Force [kN] *)")
    a("arrISA_PV[2]  := rTieBarEccentricity_pct;   (* Tie-Bar Load Asymmetry [%] *)")
    a("arrISA_PV[3]  := rPeakShotVelThisCycle_mps; (* Fast-Shot Peak Velocity [m/s] *)")
    a("arrISA_PV[4]  := rVotedShotPress_bar;       (* Shot / Intensifier Hydraulic Pressure [bar] *)")
    a("arrISA_PV[5]  := rVotedMoldVacuum_mbar;     (* Active Mold Cavity Vacuum [mbar] *)")
    a("arrISA_PV[6]  := rVotedAccumPress_bar;      (* N2 Fast-Shot Accumulator Pressure [bar] *)")
    a("arrISA_PV[7]  := rVotedMeltTemp_degC;       (* Molten Aluminum Melt Temperature [deg C] *)")
    a("arrISA_PV[8]  := rHydOilTemp_degC;          (* Main HPU Reservoir Oil Temperature [deg C] *)")
    a("arrISA_PV[9]  := rHydMainLinePress_bar;     (* Main HPU Line Pressure [bar] *)")
    a("arrISA_PV[10] := rMeasuredBiscuit_mm;       (* Solidified Biscuit Thickness [mm] *)")
    a("arrISA_PV[11] := rHotOilMeanTemp_degC;      (* Hot Oil Die Manifold Mean Temp [deg C] *)")
    a("arrISA_PV[12] := rWaterMeanTemp_degC;       (* Water Spot-Cool Manifold Mean Temp [deg C] *)")
    a("arrISA_PV[13] := rShotRodBackPress_bar;     (* Shot Cylinder Rod Backpressure [bar] *)")
    a("arrISA_PV[14] := rPeakShotAccel_G;          (* Peak Fast-Shot Acceleration [G] *)")
    a("arrISA_PV[15] := rInnovNorm;                (* 8x8 Kalman Observer Innovation Norm [-] *)")
    a("arrISA_PV[16] := rLastCycleTime_s;          (* Shot-to-Shot Production Cycle Time [s] *)")
    a("")
    a("udiAlarmWord_ISA_HH := 0;")
    a("udiAlarmWord_ISA_H  := 0;")
    a("udiAlarmWord_ISA_L  := 0;")
    a("udiAlarmWord_ISA_LL := 0;")
    a("bAnyCriticalTrip := FALSE;")
    a("")

    pv_meta = [
        (1,  "Clamping Force [kN]",            "16#00000001", True),
        (2,  "Tie-Bar Eccentricity [%]",       "16#00000002", True),
        (3,  "Fast-Shot Velocity [m/s]",       "16#00000004", False),
        (4,  "Shot Intensifier Press [bar]",   "16#00000008", True),
        (5,  "Cavity Vacuum Pressure [mbar]",  "16#00000010", False),
        (6,  "Accumulator N2 Press [bar]",     "16#00000020", True),
        (7,  "Aluminum Melt Temp [deg C]",     "16#00000040", False),
        (8,  "Hydraulic Oil Temp [deg C]",     "16#00000080", True),
        (9,  "HPU Main Line Press [bar]",      "16#00000100", True),
        (10, "Biscuit Thickness [mm]",         "16#00000200", False),
        (11, "Hot Oil Manifold Mean [deg C]",  "16#00000400", False),
        (12, "Water Manifold Mean [deg C]",    "16#00000800", False),
        (13, "Shot Rod Back Pressure [bar]",   "16#00001000", True),
        (14, "Peak Shot Acceleration [G]",     "16#00002000", False),
        (15, "Observer Innovation Norm [-]",   "16#00004000", False),
        (16, "Shot-to-Shot Cycle Time [s]",    "16#00008000", False),
    ]

    for idx, desc, bitmask, is_trip in pv_meta:
        a(f"(* --- ISA-18.2 Channel {idx}: {desc} --- *)")
        a(f"IF bAlarmShelveCmd AND (NOT arrISA_HH_Active[{idx}]) AND (NOT arrISA_LL_Active[{idx}]) THEN")
        a(f"    arrISA_Shelved[{idx}] := TRUE;")
        a(f"ELSIF NOT bAlarmShelveCmd THEN")
        a(f"    arrISA_Shelved[{idx}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* High-High (HH) Critical Evaluation with Hysteresis & Debounce [ms] *)")
        a(f"IF arrISA_PV[{idx}] >= arrISA_HH_Limit[{idx}] THEN")
        a(f"    arrISA_HH_Timer_ms[{idx}] := arrISA_HH_Timer_ms[{idx}] + rCycleTime_ms;")
        a(f"    IF arrISA_HH_Timer_ms[{idx}] >= arrISA_OnDelay_ms[{idx}] THEN")
        a(f"        arrISA_HH_Active[{idx}] := TRUE;")
        a("    END_IF;")
        a(f"ELSIF arrISA_PV[{idx}] <= (arrISA_HH_Limit[{idx}] - arrISA_Deadband[{idx}]) THEN")
        a(f"    arrISA_HH_Timer_ms[{idx}] := 0.0;")
        a(f"    arrISA_HH_Active[{idx}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* High (H) Warning Evaluation with Hysteresis & Debounce [ms] *)")
        a(f"IF (arrISA_PV[{idx}] >= arrISA_H_Limit[{idx}]) AND (NOT arrISA_Shelved[{idx}]) THEN")
        a(f"    arrISA_H_Timer_ms[{idx}] := arrISA_H_Timer_ms[{idx}] + rCycleTime_ms;")
        a(f"    IF arrISA_H_Timer_ms[{idx}] >= arrISA_OnDelay_ms[{idx}] THEN")
        a(f"        arrISA_H_Active[{idx}] := TRUE;")
        a("    END_IF;")
        a(f"ELSIF arrISA_PV[{idx}] <= (arrISA_H_Limit[{idx}] - arrISA_Deadband[{idx}]) THEN")
        a(f"    arrISA_H_Timer_ms[{idx}] := 0.0;")
        a(f"    arrISA_H_Active[{idx}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* Low (L) Warning Evaluation with Hysteresis & Debounce [ms] *)")
        a(f"IF (arrISA_PV[{idx}] <= arrISA_L_Limit[{idx}]) AND (NOT arrISA_Shelved[{idx}]) THEN")
        a(f"    arrISA_L_Timer_ms[{idx}] := arrISA_L_Timer_ms[{idx}] + rCycleTime_ms;")
        a(f"    IF arrISA_L_Timer_ms[{idx}] >= arrISA_OnDelay_ms[{idx}] THEN")
        a(f"        arrISA_L_Active[{idx}] := TRUE;")
        a("    END_IF;")
        a(f"ELSIF arrISA_PV[{idx}] >= (arrISA_L_Limit[{idx}] + arrISA_Deadband[{idx}]) THEN")
        a(f"    arrISA_L_Timer_ms[{idx}] := 0.0;")
        a(f"    arrISA_L_Active[{idx}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* Low-Low (LL) Critical Evaluation with Hysteresis & Debounce [ms] *)")
        a(f"IF arrISA_PV[{idx}] <= arrISA_LL_Limit[{idx}] THEN")
        a(f"    arrISA_LL_Timer_ms[{idx}] := arrISA_LL_Timer_ms[{idx}] + rCycleTime_ms;")
        a(f"    IF arrISA_LL_Timer_ms[{idx}] >= arrISA_OnDelay_ms[{idx}] THEN")
        a(f"        arrISA_LL_Active[{idx}] := TRUE;")
        a("    END_IF;")
        a(f"ELSIF arrISA_PV[{idx}] >= (arrISA_LL_Limit[{idx}] + arrISA_Deadband[{idx}]) THEN")
        a(f"    arrISA_LL_Timer_ms[{idx}] := 0.0;")
        a(f"    arrISA_LL_Active[{idx}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* Dynamic Priority Escalation & Acknowledgement State *)")
        a(f"IF arrISA_HH_Active[{idx}] OR arrISA_LL_Active[{idx}] THEN")
        a(f"    arrISA_Priority[{idx}] := 4; (* Critical *)")
        if is_trip:
            a(f"    IF iPackML_State = 6 THEN bAnyCriticalTrip := TRUE; END_IF;")
        a(f"ELSIF arrISA_H_Active[{idx}] OR arrISA_L_Active[{idx}] THEN")
        a(f"    arrISA_Priority[{idx}] := 3; (* High *)")
        a("ELSE")
        a(f"    arrISA_Priority[{idx}] := 1; (* Normal / Diagnostic *)")
        a("END_IF;")
        a("")
        a(f"IF bAlarmAckGlobal THEN")
        a(f"    arrISA_Acked[{idx}] := TRUE;")
        a(f"ELSIF (NOT arrISA_HH_Active[{idx}]) AND (NOT arrISA_H_Active[{idx}]) AND (NOT arrISA_L_Active[{idx}]) AND (NOT arrISA_LL_Active[{idx}]) THEN")
        a(f"    arrISA_Acked[{idx}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"IF arrISA_HH_Active[{idx}] THEN udiAlarmWord_ISA_HH := udiAlarmWord_ISA_HH OR {bitmask}; END_IF;")
        a(f"IF arrISA_H_Active[{idx}]  THEN udiAlarmWord_ISA_H  := udiAlarmWord_ISA_H  OR {bitmask}; END_IF;")
        a(f"IF arrISA_L_Active[{idx}]  THEN udiAlarmWord_ISA_L  := udiAlarmWord_ISA_L  OR {bitmask}; END_IF;")
        a(f"IF arrISA_LL_Active[{idx}] THEN udiAlarmWord_ISA_LL := udiAlarmWord_ISA_LL OR {bitmask}; END_IF;")
        a("")

    a("(* Step 5.2: Bit-Pack 24-Zone Die Thermal Fault Register *)")
    a("udiThermalZoneAlarmWord := 0;")
    for z in range(1, 25):
        mask = f"16#{(1 << (z - 1)):08X}"
        a(f"IF arrZoneFaultFlag[{z}] THEN udiThermalZoneAlarmWord := udiThermalZoneAlarmWord OR {mask}; END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part5()
    print(f"Part 5 chars: {len(txt):,}")
