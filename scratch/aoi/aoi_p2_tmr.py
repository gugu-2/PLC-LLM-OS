# scratch/aoi/aoi_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting,
Dynamic Discrepancy Debounce Timers, Channel Fault Isolation, and Bumpless Degradation.
Implements voting logic across 6 critical sensor triads:
1. X-axis Gantry Linear Optical Scale Feedback
2. Y-axis Gantry Cross-Beam Linear Optical Scale Feedback
3. Z-axis Voice Coil Autofocus High-Resolution Scale
4. Dynamic Substrate Warpage Laser Distance Triangulation Sensors
5. Pneumatic PCB Clamping Pressure Transmitters
6. Strobe LED Illuminator Pulse Driver Current Monitors
"""

def generate_part2():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "name": "X-Gantry Optical Scale Triad",
            "tag": "EncX",
            "unit": "mm",
            "chA": "rEncX_ChA",
            "chB": "rEncX_ChB",
            "chC": "rEncX_ChC",
            "diffAB": "rEncX_DiffAB",
            "diffBC": "rEncX_DiffBC",
            "diffCA": "rEncX_DiffCA",
            "voted": "rEncX_VotedVal",
            "tol": "rEncX_Tol",
            "discAB": "bEncX_DiscAB",
            "discBC": "bEncX_DiscBC",
            "discCA": "bEncX_DiscCA",
            "faultA": "bEncX_ChA_Fault",
            "faultB": "bEncX_ChB_Fault",
            "faultC": "bEncX_ChC_Fault",
            "degraded": "bEncX_Degraded",
            "triadFault": "bEncX_TriadFault",
            "tonAB": "tonEncX_DiscAB",
            "tonBC": "tonEncX_DiscBC",
            "tonCA": "tonEncX_DiscCA",
            "time_pt": "T#10MS",
            "min_val": "-10.0",
            "max_val": "650.0",
            "default_val": "0.0",
            "desc": "Linear glass scale optical reading on main longitudinal gantry rail"
        },
        {
            "name": "Y-Gantry Optical Scale Triad",
            "tag": "EncY",
            "unit": "mm",
            "chA": "rEncY_ChA",
            "chB": "rEncY_ChB",
            "chC": "rEncY_ChC",
            "diffAB": "rEncY_DiffAB",
            "diffBC": "rEncY_DiffBC",
            "diffCA": "rEncY_DiffCA",
            "voted": "rEncY_VotedVal",
            "tol": "rEncY_Tol",
            "discAB": "bEncY_DiscAB",
            "discBC": "bEncY_DiscBC",
            "discCA": "bEncY_DiscCA",
            "faultA": "bEncY_ChA_Fault",
            "faultB": "bEncY_ChB_Fault",
            "faultC": "bEncY_ChC_Fault",
            "degraded": "bEncY_Degraded",
            "triadFault": "bEncY_TriadFault",
            "tonAB": "tonEncY_DiscAB",
            "tonBC": "tonEncY_DiscBC",
            "tonCA": "tonEncY_DiscCA",
            "time_pt": "T#10MS",
            "min_val": "-10.0",
            "max_val": "550.0",
            "default_val": "0.0",
            "desc": "Linear optical scale reading on transversal cross-beam gantry"
        },
        {
            "name": "Z-Autofocus Voice Coil Linear Scale Triad",
            "tag": "EncZ",
            "unit": "um",
            "chA": "rEncZ_ChA",
            "chB": "rEncZ_ChB",
            "chC": "rEncZ_ChC",
            "diffAB": "rEncZ_DiffAB",
            "diffBC": "rEncZ_DiffBC",
            "diffCA": "rEncZ_DiffCA",
            "voted": "rEncZ_VotedVal",
            "tol": "rEncZ_Tol",
            "discAB": "bEncZ_DiscAB",
            "discBC": "bEncZ_DiscBC",
            "discCA": "bEncZ_DiscCA",
            "faultA": "bEncZ_ChA_Fault",
            "faultB": "bEncZ_ChB_Fault",
            "faultC": "bEncZ_ChC_Fault",
            "degraded": "bEncZ_Degraded",
            "triadFault": "bEncZ_TriadFault",
            "tonAB": "tonEncZ_DiscAB",
            "tonBC": "tonEncZ_DiscBC",
            "tonCA": "tonEncZ_DiscCA",
            "time_pt": "T#6MS",
            "min_val": "-50.0",
            "max_val": "2500.0",
            "default_val": "150.0",
            "desc": "High-speed voice coil optical focal distance encoder"
        },
        {
            "name": "Substrate Warpage Laser Distance Triad",
            "tag": "LaserWarp",
            "unit": "mm",
            "chA": "rLaserWarp_ChA",
            "chB": "rLaserWarp_ChB",
            "chC": "rLaserWarp_ChC",
            "diffAB": "rLaserWarp_DiffAB",
            "diffBC": "rLaserWarp_DiffBC",
            "diffCA": "rLaserWarp_DiffCA",
            "voted": "rLaserWarp_VotedVal",
            "tol": "rLaserWarp_Tol",
            "discAB": "bLaserWarp_DiscAB",
            "discBC": "bLaserWarp_DiscBC",
            "discCA": "bLaserWarp_DiscCA",
            "faultA": "bLaserWarp_ChA_Fault",
            "faultB": "bLaserWarp_ChB_Fault",
            "faultC": "bLaserWarp_ChC_Fault",
            "degraded": "bLaserWarp_Degraded",
            "triadFault": "bLaserWarp_TriadFault",
            "tonAB": "tonLaserWarp_DiscAB",
            "tonBC": "tonLaserWarp_DiscBC",
            "tonCA": "tonLaserWarp_DiscCA",
            "time_pt": "T#15MS",
            "min_val": "-15.0",
            "max_val": "15.0",
            "default_val": "0.0",
            "desc": "Dynamic optical triangulation laser displacement sensor triad"
        },
        {
            "name": "Pneumatic PCB Clamp Pressure Triad",
            "tag": "ClampPress",
            "unit": "bar",
            "chA": "rClampPress_ChA",
            "chB": "rClampPress_ChB",
            "chC": "rClampPress_ChC",
            "diffAB": "rClampPress_DiffAB",
            "diffBC": "rClampPress_DiffBC",
            "diffCA": "rClampPress_DiffCA",
            "voted": "rClampPress_VotedVal",
            "tol": "rClampPress_Tol",
            "discAB": "bClampPress_DiscAB",
            "discBC": "bClampPress_DiscBC",
            "discCA": "bClampPress_DiscCA",
            "faultA": "bClampPress_ChA_Fault",
            "faultB": "bClampPress_ChB_Fault",
            "faultC": "bClampPress_ChC_Fault",
            "degraded": "bClampPress_Degraded",
            "triadFault": "bClampPress_TriadFault",
            "tonAB": "tonClampPress_DiscAB",
            "tonBC": "tonClampPress_DiscBC",
            "tonCA": "tonClampPress_DiscCA",
            "time_pt": "T#25MS",
            "min_val": "0.0",
            "max_val": "12.0",
            "default_val": "6.20",
            "desc": "Conveyor PCB edge clamping pneumatic cylinder pressure transducer"
        },
        {
            "name": "Strobe Illuminator Driver Current Triad",
            "tag": "StrobeCurr",
            "unit": "mA",
            "chA": "rStrobeCurr_ChA",
            "chB": "rStrobeCurr_ChB",
            "chC": "rStrobeCurr_ChC",
            "diffAB": "rStrobeCurr_DiffAB",
            "diffBC": "rStrobeCurr_DiffBC",
            "diffCA": "rStrobeCurr_DiffCA",
            "voted": "rStrobeCurr_VotedVal",
            "tol": "rStrobeCurr_Tol",
            "discAB": "bStrobeCurr_DiscAB",
            "discBC": "bStrobeCurr_DiscBC",
            "discCA": "bStrobeCurr_DiscCA",
            "faultA": "bStrobeCurr_ChA_Fault",
            "faultB": "bStrobeCurr_ChB_Fault",
            "faultC": "bStrobeCurr_ChC_Fault",
            "degraded": "bStrobeCurr_Degraded",
            "triadFault": "bStrobeCurr_TriadFault",
            "tonAB": "tonStrobeCurr_DiscAB",
            "tonBC": "tonStrobeCurr_DiscBC",
            "tonCA": "tonStrobeCurr_DiscCA",
            "time_pt": "T#8MS",
            "min_val": "0.0",
            "max_val": "1000.0",
            "default_val": "250.0",
            "desc": "Dome illuminator high-speed constant current strobe driver feedback"
        }
    ]

    for idx, t in enumerate(triads, 1):
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Sensor Triad {idx}: {t['name']} [{t['unit']}] *)")
        lines.append(f"(* Functional Role: {t['desc']} *)")
        lines.append(f"(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append("")

        # Range sanity validation
        lines.append(f"(* Step 1.{idx}.1: Plausibility & Out-of-Range Sensor Clamping *)")
        lines.append(f"IF ({t['chA']} < {t['min_val']}) OR ({t['chA']} > {t['max_val']}) THEN")
        lines.append(f"    {t['faultA']} := TRUE; (* Out of physical operating boundary [{t['unit']}] *)")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['chB']} < {t['min_val']}) OR ({t['chB']} > {t['max_val']}) THEN")
        lines.append(f"    {t['faultB']} := TRUE; (* Out of physical operating boundary [{t['unit']}] *)")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['chC']} < {t['min_val']}) OR ({t['chC']} > {t['max_val']}) THEN")
        lines.append(f"    {t['faultC']} := TRUE; (* Out of physical operating boundary [{t['unit']}] *)")
        lines.append(f"END_IF;")
        lines.append("")

        # Difference computation
        lines.append(f"(* Step 1.{idx}.2: Pairwise Differential Distance Calculation *)")
        lines.append(f"{t['diffAB']} := ABS({t['chA']} - {t['chB']}); (* Differential Delta A-B [{t['unit']}] *)")
        lines.append(f"{t['diffBC']} := ABS({t['chB']} - {t['chC']}); (* Differential Delta B-C [{t['unit']}] *)")
        lines.append(f"{t['diffCA']} := ABS({t['chC']} - {t['chA']}); (* Differential Delta C-A [{t['unit']}] *)")
        lines.append("")

        # Discrepancy Debounce Timers
        lines.append(f"(* Step 1.{idx}.3: Temporal Discrepancy Integration & Debouncing *)")
        lines.append(f"{t['tonAB']}(IN := ({t['diffAB']} > {t['tol']}), PT := {t['time_pt']});")
        lines.append(f"{t['discAB']} := {t['tonAB']}.Q;")
        lines.append(f"{t['tonBC']}(IN := ({t['diffBC']} > {t['tol']}), PT := {t['time_pt']});")
        lines.append(f"{t['discBC']} := {t['tonBC']}.Q;")
        lines.append(f"{t['tonCA']}(IN := ({t['diffCA']} > {t['tol']}), PT := {t['time_pt']});")
        lines.append(f"{t['discCA']} := {t['tonCA']}.Q;")
        lines.append("")

        # Fault Isolation Logic
        lines.append(f"(* Step 1.{idx}.4: Deterministic Channel Fault Isolation *)")
        lines.append(f"IF {t['discAB']} AND {t['discCA']} AND NOT {t['discBC']} THEN")
        lines.append(f"    (* Channel A deviates from both Channel B and Channel C while B and C agree *)")
        lines.append(f"    {t['faultA']} := TRUE;")
        lines.append(f"    {t['faultB']} := FALSE;")
        lines.append(f"    {t['faultC']} := FALSE;")
        lines.append(f"ELSIF {t['discAB']} AND {t['discBC']} AND NOT {t['discCA']} THEN")
        lines.append(f"    (* Channel B deviates from both Channel A and Channel C while A and C agree *)")
        lines.append(f"    {t['faultA']} := FALSE;")
        lines.append(f"    {t['faultB']} := TRUE;")
        lines.append(f"    {t['faultC']} := FALSE;")
        lines.append(f"ELSIF {t['discBC']} AND {t['discCA']} AND NOT {t['discAB']} THEN")
        lines.append(f"    (* Channel C deviates from both Channel A and Channel B while A and B agree *)")
        lines.append(f"    {t['faultA']} := FALSE;")
        lines.append(f"    {t['faultB']} := FALSE;")
        lines.append(f"    {t['faultC']} := TRUE;")
        lines.append(f"ELSIF {t['discAB']} AND {t['discBC']} AND {t['discCA']} THEN")
        lines.append(f"    (* Multi-channel divergence: all three channels diverge from one another *)")
        lines.append(f"    {t['faultA']} := TRUE;")
        lines.append(f"    {t['faultB']} := TRUE;")
        lines.append(f"    {t['faultC']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Reset channel faults if discrepancies clear and acknowledge triggered
        lines.append(f"IF bAckFault AND NOT {t['discAB']} AND NOT {t['discBC']} AND NOT {t['discCA']} THEN")
        lines.append(f"    {t['faultA']} := FALSE;")
        lines.append(f"    {t['faultB']} := FALSE;")
        lines.append(f"    {t['faultC']} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # 2oo3 Voting & Degradation Logic
        lines.append(f"(* Step 1.{idx}.5: Bumpless Failover Voting Engine & Safe State Fallback *)")
        lines.append(f"IF NOT {t['faultA']} AND NOT {t['faultB']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chB']} + {t['chC']}) / 3.0;")
        lines.append(f"    {t['degraded']} := FALSE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSIF {t['faultA']} AND NOT {t['faultB']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)")
        lines.append(f"    {t['voted']} := ({t['chB']} + {t['chC']}) / 2.0;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSIF NOT {t['faultA']} AND {t['faultB']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chC']}) / 2.0;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSIF NOT {t['faultA']} AND NOT {t['faultB']} AND {t['faultC']} THEN")
        lines.append(f"    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chB']}) / 2.0;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSIF NOT {t['faultA']} AND {t['faultB']} AND {t['faultC']} THEN")
        lines.append(f"    (* Critical Fallback 1oo1: Only Channel A healthy *)")
        lines.append(f"    {t['voted']} := {t['chA']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSIF {t['faultA']} AND NOT {t['faultB']} AND {t['faultC']} THEN")
        lines.append(f"    (* Critical Fallback 1oo1: Only Channel B healthy *)")
        lines.append(f"    {t['voted']} := {t['chB']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSIF {t['faultA']} AND {t['faultB']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* Critical Fallback 1oo1: Only Channel C healthy *)")
        lines.append(f"    {t['voted']} := {t['chC']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)")
        lines.append(f"    {t['voted']} := {t['default_val']}; (* Safe default value [{t['unit']}] *)")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['triadFault']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Step 1.7: Triad Status Register Telemetry Packing into dwAlarmWord5 *)")
    lines.append("dwAlarmWord5 := 16#00000000;")
    lines.append("IF bEncX_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;")
    lines.append("IF bEncX_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;")
    lines.append("IF bEncY_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;")
    lines.append("IF bEncY_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;")
    lines.append("IF bEncZ_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;")
    lines.append("IF bEncZ_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;")
    lines.append("IF bLaserWarp_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;")
    lines.append("IF bLaserWarp_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;")
    lines.append("IF bClampPress_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF;")
    lines.append("IF bClampPress_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF;")
    lines.append("IF bStrobeCurr_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000400; END_IF;")
    lines.append("IF bStrobeCurr_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000800; END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part2()
    print(f"Generated Phase 2 length: {len(content)} characters, {len(content.splitlines())} lines")
