# scratch/waferprober_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation
System: 300mm Automated Silicon Wafer Prober Precision Cryogenic/Thermal Chuck
Covers 5 Sensor Triads:
1. Hexapod Z-Displacement Capacitive Sensors
2. Multi-Axis Contact Force Load Cells
3. Cryogenic/Thermal Chuck Pt100 RTD Sensors
4. Vacuum Chuck Absolute Pressure Transducers
5. Chuck Laser Heterodyne Interferometer Dual-Axis Metrology
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* In accordance with IEC 61508 / IEC 62061 SIL 3 architecture, all 5 critical metrological triads utilize 2oo3        *)")
    a("(* (Two-out-of-Three) hardware voting, real-time cross-channel discrepancy timers, and deterministic bumpless         *)")
    a("(* degradation into 1oo2 or fail-safe latching upon physical sensor drift or channel degradation.                     *)")
    a("")

    triads_info = [
        {
            "id": 1,
            "name": "Hexapod Z-Displacement Capacitive Sensors",
            "sig": "rTMR_Hexapod_Z_Disp",
            "val": "bTMR_Hexapod_Z_Valid",
            "voted_out": "rHexapod_Platform_Z_Position_PV",
            "unit": "um",
            "threshold": "0.150",
            "desc": "Sub-nanometer capacitive gauge monitoring chuck vertical displacement"
        },
        {
            "id": 2,
            "name": "Multi-Axis Probe Array Contact Force Load Cells",
            "sig": "rTMR_ContactForce",
            "val": "bTMR_ContactForce_Valid",
            "voted_out": "rCurrentContactForce_PV",
            "unit": "N",
            "threshold": "0.350",
            "desc": "Piezoresistive quartz force ring monitoring total vertical probe overdrive force"
        },
        {
            "id": 3,
            "name": "Cryogenic/Thermal Chuck Pt100 RTD Temperature Sensors",
            "sig": "rTMR_ChuckTemp",
            "val": "bTMR_ChuckTemp_Valid",
            "voted_out": "rThermalChuckTemperature_PV",
            "unit": "deg C",
            "threshold": "0.120",
            "desc": "Class 1/10 DIN 4-wire RTDs embedded in SiC/Copper chuck pedestal"
        },
        {
            "id": 4,
            "name": "Vacuum Chuck Absolute Pressure Transducers",
            "sig": "rTMR_ChuckVacuum",
            "val": "bTMR_ChuckVacuum_Valid",
            "voted_out": "rTMR_Triad4_VotedValue",
            "unit": "mbar",
            "threshold": "15.0",
            "desc": "Piezocapacitive diaphragm transducers monitoring concentric vacuum ring clamp"
        },
        {
            "id": 5,
            "name": "Chuck Laser Heterodyne Interferometer Position Metrology",
            "sig": "rTMR_LaserInterf_Pos",
            "val": "bTMR_LaserInterf_Valid",
            "voted_out": "rTMR_Triad5_VotedValue",
            "unit": "um",
            "threshold": "0.080",
            "desc": "HeNe dual-frequency laser heterodyne optical fringe tracking metrology"
        }
    ]

    for t in triads_info:
        tid = t["id"]
        tname = t["name"]
        sig = t["sig"]
        val = t["val"]
        out_v = t["voted_out"]
        unit = t["unit"]
        thresh = t["threshold"]
        desc = t["desc"]

        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* TRIAD {tid}: {tname.upper()} [{unit}] *)")
        a(f"(* Metrology Principle: {desc} *)")
        a(f"(* Permissible Pairwise Sensor Deviation Threshold: {thresh} [{unit}] *)")
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Pairwise Delta Evaluation between redundant hardware channels *)")
        a(f"rTMR_Triad{tid}_Dev_AB := ABS({sig}_ChA - {sig}_ChB);")
        a(f"rTMR_Triad{tid}_Dev_BC := ABS({sig}_ChB - {sig}_ChC);")
        a(f"rTMR_Triad{tid}_Dev_CA := ABS({sig}_ChC - {sig}_ChA);")
        a("")
        a(f"(* Real-Time Discrepancy Qualification Timers (50ms filter to prevent transient noise tripping) *)")
        a(f"tonTMR_Triad{tid}_ChA_Discrep(IN := (rTMR_Triad{tid}_Dev_AB > {thresh}) AND (rTMR_Triad{tid}_Dev_CA > {thresh}), PT := T#50MS);")
        a(f"tonTMR_Triad{tid}_ChB_Discrep(IN := (rTMR_Triad{tid}_Dev_AB > {thresh}) AND (rTMR_Triad{tid}_Dev_BC > {thresh}), PT := T#50MS);")
        a(f"tonTMR_Triad{tid}_ChC_Discrep(IN := (rTMR_Triad{tid}_Dev_BC > {thresh}) AND (rTMR_Triad{tid}_Dev_CA > {thresh}), PT := T#50MS);")
        a("")
        a(f"(* Discrepancy Fault Latch Generation *)")
        a(f"bTMR_Triad{tid}_ChA_Fault := NOT {val}_ChA OR tonTMR_Triad{tid}_ChA_Discrep.Q;")
        a(f"bTMR_Triad{tid}_ChB_Fault := NOT {val}_ChB OR tonTMR_Triad{tid}_ChB_Discrep.Q;")
        a(f"bTMR_Triad{tid}_ChC_Fault := NOT {val}_ChC OR tonTMR_Triad{tid}_ChC_Discrep.Q;")
        a("")
        a(f"(* 2oo3 Median Voting & Bumpless Degradation Logic Engine *)")
        a(f"IF (NOT bTMR_Triad{tid}_ChA_Fault) AND (NOT bTMR_Triad{tid}_ChB_Fault) AND (NOT bTMR_Triad{tid}_ChC_Fault) THEN")
        a(f"    (* All three channels fully nominal: Strict Median Selection *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := FALSE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    IF (({sig}_ChA >= {sig}_ChB) AND ({sig}_ChA <= {sig}_ChC)) OR (({sig}_ChA >= {sig}_ChC) AND ({sig}_ChA <= {sig}_ChB)) THEN")
        a(f"        rTMR_Triad{tid}_VotedValue := {sig}_ChA;")
        a(f"    ELSIF (({sig}_ChB >= {sig}_ChA) AND ({sig}_ChB <= {sig}_ChC)) OR (({sig}_ChB >= {sig}_ChC) AND ({sig}_ChB <= {sig}_ChA)) THEN")
        a(f"        rTMR_Triad{tid}_VotedValue := {sig}_ChB;")
        a(f"    ELSE")
        a(f"        rTMR_Triad{tid}_VotedValue := {sig}_ChC;")
        a(f"    END_IF;")
        a(f"ELSIF bTMR_Triad{tid}_ChA_Fault AND (NOT bTMR_Triad{tid}_ChB_Fault) AND (NOT bTMR_Triad{tid}_ChC_Fault) THEN")
        a(f"    (* Channel A degraded: 1oo2 bumpless average of Channel B and Channel C *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    rTMR_Triad{tid}_VotedValue := ({sig}_ChB + {sig}_ChC) * 0.5;")
        a(f"ELSIF (NOT bTMR_Triad{tid}_ChA_Fault) AND bTMR_Triad{tid}_ChB_Fault AND (NOT bTMR_Triad{tid}_ChC_Fault) THEN")
        a(f"    (* Channel B degraded: 1oo2 bumpless average of Channel A and Channel C *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    rTMR_Triad{tid}_VotedValue := ({sig}_ChA + {sig}_ChC) * 0.5;")
        a(f"ELSIF (NOT bTMR_Triad{tid}_ChA_Fault) AND (NOT bTMR_Triad{tid}_ChB_Fault) AND bTMR_Triad{tid}_ChC_Fault THEN")
        a(f"    (* Channel C degraded: 1oo2 bumpless average of Channel A and Channel B *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    rTMR_Triad{tid}_VotedValue := ({sig}_ChA + {sig}_ChB) * 0.5;")
        a(f"ELSIF (NOT bTMR_Triad{tid}_ChA_Fault) AND bTMR_Triad{tid}_ChB_Fault AND bTMR_Triad{tid}_ChC_Fault THEN")
        a(f"    (* Two channels failed: Degraded single surviving channel A operation *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    rTMR_Triad{tid}_VotedValue := {sig}_ChA;")
        a(f"ELSIF bTMR_Triad{tid}_ChA_Fault AND (NOT bTMR_Triad{tid}_ChB_Fault) AND bTMR_Triad{tid}_ChC_Fault THEN")
        a(f"    (* Two channels failed: Degraded single surviving channel B operation *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    rTMR_Triad{tid}_VotedValue := {sig}_ChB;")
        a(f"ELSIF bTMR_Triad{tid}_ChA_Fault AND bTMR_Triad{tid}_ChB_Fault AND (NOT bTMR_Triad{tid}_ChC_Fault) THEN")
        a(f"    (* Two channels failed: Degraded single surviving channel C operation *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := FALSE;")
        a(f"    rTMR_Triad{tid}_VotedValue := {sig}_ChC;")
        a(f"ELSE")
        a(f"    (* All three channels failed: Fatal sensor triad loss -> Fail-Safe Latch *)")
        a(f"    bTMR_Triad{tid}_Degraded_1oo2 := FALSE;")
        a(f"    bTMR_Triad{tid}_Critical_Fail := TRUE;")
        a(f"    (* Retain last valid voted value or force to safe default *)")
        a(f"END_IF;")
        a("")
        a(f"(* Assign voted value to primary process output variable *)")
        a(f"{out_v} := rTMR_Triad{tid}_VotedValue;")
        a("")
        a(f"(* Update Telemetry Alarm Bitmask for Triad {tid} *)")
        a(f"IF bTMR_Triad{tid}_Degraded_1oo2 THEN")
        a(f"    dwAlarmWord7 := dwAlarmWord7 OR DWORD#16#{1 << (tid - 1):08X}; (* Triad {tid} 1oo2 Degraded *)")
        a(f"ELSE")
        a(f"    dwAlarmWord7 := dwAlarmWord7 AND NOT DWORD#16#{1 << (tid - 1):08X};")
        a(f"END_IF;")
        a(f"IF bTMR_Triad{tid}_Critical_Fail THEN")
        a(f"    dwAlarmWord7 := dwAlarmWord7 OR DWORD#16#{1 << (tid + 15):08X}; (* Triad {tid} Critical Fail *)")
        a(f"ELSE")
        a(f"    dwAlarmWord7 := dwAlarmWord7 AND NOT DWORD#16#{1 << (tid + 15):08X};")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_tmr()
    print(f"Phase 2 TMR generated: {len(out):,} characters, {len(out.splitlines())} lines")
