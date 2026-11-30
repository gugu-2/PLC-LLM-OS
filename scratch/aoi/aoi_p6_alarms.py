# scratch/aoi/aoi_p6_alarms.py
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management System
Exhaustive High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations
with 5% hysteresis deadband calculation, TON debounce timers, priority escalation,
and 32-bit packed telemetry into dwAlarmWord1 (HH), dwAlarmWord2 (H), dwAlarmWord3 (L), dwAlarmWord4 (LL).
"""

def generate_part6():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS & DEBOUNCE           *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    alarms = [
        {
            "num": 1,
            "name": "Lifted Lead Defect Height",
            "val": "rInspectedLiftedLeadHeight",
            "unit": "um",
            "hh_lim": "30.0",
            "h_lim": "20.0",
            "has_low": False,
            "l_lim": "0.0",
            "ll_lim": "0.0",
            "deadband": "1.50",
            "ton_hh": "tonAlarm1_HH",
            "ton_h": "tonAlarm1_H",
            "b_hh": "bAlarm1_HH",
            "b_h": "bAlarm1_H",
            "b_l": None,
            "b_ll": None,
            "time_pt": "T#10MS",
            "bit": "16#00000001",
            "desc": "Gull-wing lead heel elevation gap exceeding IPC-A-610 Class 3 limits"
        },
        {
            "num": 2,
            "name": "Component Coplanarity Failure",
            "val": "rInspectedComponentCoplanarity",
            "unit": "um",
            "hh_lim": "50.0",
            "h_lim": "35.0",
            "has_low": False,
            "l_lim": "0.0",
            "ll_lim": "0.0",
            "deadband": "2.00",
            "ton_hh": "tonAlarm2_HH",
            "ton_h": "tonAlarm2_H",
            "b_hh": "bAlarm2_HH",
            "b_h": "bAlarm2_H",
            "b_l": None,
            "b_ll": None,
            "time_pt": "T#10MS",
            "bit": "16#00000002",
            "desc": "BGA ball grid / QFN package seating coplanarity excursion"
        },
        {
            "num": 3,
            "name": "Solder Paste Volume Excursion",
            "val": "rInspectedSolderVolumePercent",
            "unit": "%",
            "hh_lim": "220.0",
            "h_lim": "175.0",
            "has_low": True,
            "l_lim": "75.0",
            "ll_lim": "50.0",
            "deadband": "5.00",
            "ton_hh": "tonAlarm3_HH",
            "ton_h": "tonAlarm3_H",
            "ton_l": "tonAlarm3_L",
            "ton_ll": "tonAlarm3_LL",
            "b_hh": "bAlarm3_HH",
            "b_h": "bAlarm3_H",
            "b_l": "bAlarm3_L",
            "b_ll": "bAlarm3_LL",
            "time_pt": "T#15MS",
            "bit": "16#00000004",
            "desc": "3D Solder paste reflow volume deviation from pad target"
        },
        {
            "num": 4,
            "name": "False Call Rate Escalation",
            "val": "rFalseCallRatePpm",
            "unit": "ppm",
            "hh_lim": "300.0",
            "h_lim": "150.0",
            "has_low": False,
            "l_lim": "0.0",
            "ll_lim": "0.0",
            "deadband": "10.00",
            "ton_hh": "tonAlarm4_HH",
            "ton_h": "tonAlarm4_H",
            "b_hh": "bAlarm4_HH",
            "b_h": "bAlarm4_H",
            "b_l": None,
            "b_ll": None,
            "time_pt": "T#100MS",
            "bit": "16#00000008",
            "desc": "Operator-overruled defect pseudo-alarm statistical threshold"
        },
        {
            "num": 5,
            "name": "Camera Hardware Sync Trigger Jitter",
            "val": "rTriggerJitter",
            "unit": "us",
            "hh_lim": "100.0",
            "h_lim": "50.0",
            "has_low": False,
            "l_lim": "0.0",
            "ll_lim": "0.0",
            "deadband": "4.00",
            "ton_hh": "tonAlarm5_HH",
            "ton_h": "tonAlarm5_H",
            "b_hh": "bAlarm5_HH",
            "b_h": "bAlarm5_H",
            "b_l": None,
            "b_ll": None,
            "time_pt": "T#20MS",
            "bit": "16#00000010",
            "desc": "12MP telecentric camera trigger synchronization latency jitter"
        },
        {
            "num": 6,
            "name": "Pneumatic PCB Clamp Pressure Loss",
            "val": "rClampPress_VotedVal",
            "unit": "bar",
            "hh_lim": "8.50",
            "h_lim": "7.50",
            "has_low": True,
            "l_lim": "5.50",
            "ll_lim": "4.50",
            "deadband": "0.25",
            "ton_hh": "tonAlarm6_HH",
            "ton_h": "tonAlarm6_H",
            "ton_l": "tonAlarm6_L",
            "ton_ll": "tonAlarm6_LL",
            "b_hh": "bAlarm6_HH",
            "b_h": "bAlarm6_H",
            "b_l": "bAlarm6_L",
            "b_ll": "bAlarm6_LL",
            "time_pt": "T#25MS",
            "bit": "16#00000020",
            "desc": "Conveyor pneumatic edge clamp cylinder holding pressure"
        },
        {
            "num": 7,
            "name": "Linear Motor Primary Coil Over-Temperature",
            "val": "rMotorMaxTemp",
            "unit": "deg C",
            "hh_lim": "95.0",
            "h_lim": "80.0",
            "has_low": False,
            "l_lim": "0.0",
            "ll_lim": "0.0",
            "deadband": "3.00",
            "ton_hh": "tonAlarm7_HH",
            "ton_h": "tonAlarm7_H",
            "b_hh": "bAlarm7_HH",
            "b_h": "bAlarm7_H",
            "b_l": None,
            "b_ll": None,
            "time_pt": "T#50MS",
            "bit": "16#00000040",
            "desc": "Linear synchronous motor primary coil thermal protection"
        },
        {
            "num": 8,
            "name": "Substrate Warpage Excessive Curvature",
            "val": "rSubstrateWarpageMaxZ",
            "unit": "mm",
            "hh_lim": "2.50",
            "h_lim": "1.80",
            "has_low": False,
            "l_lim": "0.0",
            "ll_lim": "0.0",
            "deadband": "0.10",
            "ton_hh": "tonAlarm8_HH",
            "ton_h": "tonAlarm8_H",
            "b_hh": "bAlarm8_HH",
            "b_h": "bAlarm8_H",
            "b_l": None,
            "b_ll": None,
            "time_pt": "T#30MS",
            "bit": "16#00000080",
            "desc": "Dynamic 16-point thin-plate spline maximum elevation sag"
        },
        {
            "num": 9,
            "name": "Optical Strobe Radiant Flux Degradation",
            "val": "rStrobeFluxPercent",
            "unit": "%",
            "hh_lim": "0.0",
            "h_lim": "0.0",
            "has_low": True,
            "has_high": False,
            "l_lim": "85.0",
            "ll_lim": "70.0",
            "deadband": "2.50",
            "ton_l": "tonAlarm9_L",
            "ton_ll": "tonAlarm9_LL",
            "b_l": "bAlarm9_L",
            "b_ll": "bAlarm9_LL",
            "time_pt": "T#40MS",
            "bit": "16#00000100",
            "desc": "Dome illuminator optical radiant output aging degradation"
        },
        {
            "num": 10,
            "name": "Moire Fringe Contrast Ratio Deficit",
            "val": "rMoireContrastRatio",
            "unit": "-",
            "hh_lim": "0.0",
            "h_lim": "0.0",
            "has_low": True,
            "has_high": False,
            "l_lim": "0.40",
            "ll_lim": "0.25",
            "deadband": "0.03",
            "ton_l": "tonAlarm10_L",
            "ton_ll": "tonAlarm10_LL",
            "b_l": "bAlarm10_L",
            "b_ll": "bAlarm10_LL",
            "time_pt": "T#20MS",
            "bit": "16#00000200",
            "desc": "Optical projection fringe contrast visibility deficit"
        }
    ]

    # Initialize Alarm Words
    lines.append("(* Step 5.0: Reset Telemetry Alarm Registers Before Cyclic Evaluation *)")
    lines.append("dwAlarmWord1 := 16#00000000; (* High-High Critical Trips [-] *)")
    lines.append("dwAlarmWord2 := 16#00000000; (* High Warning Excursions [-] *)")
    lines.append("dwAlarmWord3 := 16#00000000; (* Low Warning Excursions [-] *)")
    lines.append("dwAlarmWord4 := 16#00000000; (* Low-Low Critical Trips [-] *)")
    lines.append("")

    # Update motor max temp
    lines.append("rMotorMaxTemp := rTempMotorX1;")
    lines.append("IF rTempMotorX2 > rMotorMaxTemp THEN rMotorMaxTemp := rTempMotorX2; END_IF;")
    lines.append("IF rTempMotorY1 > rMotorMaxTemp THEN rMotorMaxTemp := rTempMotorY1; END_IF;")
    lines.append("IF rTempMotorY2 > rMotorMaxTemp THEN rMotorMaxTemp := rTempMotorY2; END_IF;")
    lines.append("")

    for a in alarms:
        num = a["num"]
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Alarm {num}: {a['name']} [{a['unit']}] *)")
        lines.append(f"(* Functional Role: {a['desc']} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")

        has_high = a.get("has_high", True)
        has_low = a.get("has_low", False)

        if has_high:
            # High-High Alarm
            lines.append(f"(* High-High Critical Evaluation *)")
            lines.append(f"IF {a['val']} > {a['hh_lim']} THEN")
            lines.append(f"    {a['ton_hh']}(IN := TRUE, PT := {a['time_pt']});")
            lines.append(f"    IF {a['ton_hh']}.Q THEN")
            lines.append(f"        {a['b_hh']} := TRUE; (* Critical HH Alarm Active *)")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {a['val']} < ({a['hh_lim']} - {a['deadband']}) THEN")
            lines.append(f"    {a['ton_hh']}(IN := FALSE);")
            lines.append(f"    IF bAckFault THEN")
            lines.append(f"        {a['b_hh']} := FALSE; (* Reset with Acknowledge *)")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append(f"IF {a['b_hh']} THEN dwAlarmWord1 := dwAlarmWord1 OR {a['bit']}; END_IF;")
            lines.append("")

            # High Warning Alarm
            lines.append(f"(* High Warning Evaluation *)")
            lines.append(f"IF {a['val']} > {a['h_lim']} THEN")
            lines.append(f"    {a['ton_h']}(IN := TRUE, PT := {a['time_pt']});")
            lines.append(f"    IF {a['ton_h']}.Q THEN")
            lines.append(f"        {a['b_h']} := TRUE; (* Warning H Alarm Active *)")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {a['val']} < ({a['h_lim']} - {a['deadband']}) THEN")
            lines.append(f"    {a['ton_h']}(IN := FALSE);")
            lines.append(f"    IF bAckFault THEN")
            lines.append(f"        {a['b_h']} := FALSE; (* Reset with Acknowledge *)")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append(f"IF {a['b_h']} THEN dwAlarmWord2 := dwAlarmWord2 OR {a['bit']}; END_IF;")
            lines.append("")

        if has_low:
            # Low Warning Alarm
            lines.append(f"(* Low Warning Evaluation *)")
            lines.append(f"IF {a['val']} < {a['l_lim']} THEN")
            lines.append(f"    {a['ton_l']}(IN := TRUE, PT := {a['time_pt']});")
            lines.append(f"    IF {a['ton_l']}.Q THEN")
            lines.append(f"        {a['b_l']} := TRUE; (* Warning L Alarm Active *)")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {a['val']} > ({a['l_lim']} + {a['deadband']}) THEN")
            lines.append(f"    {a['ton_l']}(IN := FALSE);")
            lines.append(f"    IF bAckFault THEN")
            lines.append(f"        {a['b_l']} := FALSE; (* Reset with Acknowledge *)")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append(f"IF {a['b_l']} THEN dwAlarmWord3 := dwAlarmWord3 OR {a['bit']}; END_IF;")
            lines.append("")

            # Low-Low Critical Alarm
            lines.append(f"(* Low-Low Critical Evaluation *)")
            lines.append(f"IF {a['val']} < {a['ll_lim']} THEN")
            lines.append(f"    {a['ton_ll']}(IN := TRUE, PT := {a['time_pt']});")
            lines.append(f"    IF {a['ton_ll']}.Q THEN")
            lines.append(f"        {a['b_ll']} := TRUE; (* Critical LL Alarm Active *)")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {a['val']} > ({a['ll_lim']} + {a['deadband']}) THEN")
            lines.append(f"    {a['ton_ll']}(IN := FALSE);")
            lines.append(f"    IF bAckFault THEN")
            lines.append(f"        {a['b_ll']} := FALSE; (* Reset with Acknowledge *)")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append(f"IF {a['b_ll']} THEN dwAlarmWord4 := dwAlarmWord4 OR {a['bit']}; END_IF;")
            lines.append("")

    # Master Warning and Error Summaries
    lines.append("(* Step 5.11: Master Alarm Flag Escalation *)")
    lines.append("IF (dwAlarmWord1 <> 16#00000000) OR (dwAlarmWord4 <> 16#00000000) THEN")
    lines.append("    bError := TRUE; (* Fatal critical alarm trip *)")
    lines.append("END_IF;")
    lines.append("IF (dwAlarmWord2 <> 16#00000000) OR (dwAlarmWord3 <> 16#00000000) THEN")
    lines.append("    bWarning := TRUE; (* Non-fatal process warning *)")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part6()
    print(f"Generated Phase 6 length: {len(content)} characters, {len(content.splitlines())} lines")
