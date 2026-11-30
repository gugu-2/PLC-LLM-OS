# scratch/hotstripmill/hotstrip_p2_tmr.py
"""
Generates Phase 2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers all 39 sensor triads across stands F1-F7 and loopers L1-L6.
Target length: ~50,000 - 60,000 chars.
"""

def generate_p2() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* Architectural Standard: IEC 61508 SIL 3 / ISO 13849-1 Cat 4 Fault-Tolerant Redundancy               *)")
    lines.append("(* 39 Sensor Triads: 6 Looper Angles, 6 Looper Pressures, 7 Drive Torques, 6 Pyrometers, 7 Roll Forces, 7 WRB Pressures *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    def make_tmr_block(tag: str, unit: str, ch1: str, ch2: str, ch3: str,
                       mid: str, prev: str, ch1_ok: str, ch2_ok: str, ch3_ok: str,
                       degraded: str, fault: str, t1: str, t2: str, t3: str,
                       tol: float, max_slew: float, debounce_ticks: int = 40) -> list:
        b = []
        b.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        b.append(f"(* 2oo3 TMR Sensor Voting: {tag} [{unit}] *)")
        b.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        b.append(f"IF ABS({ch1} - {ch2}) > {tol} THEN {t1} := {t1} + 1;")
        b.append(f"ELSE IF {t1} > 0 THEN {t1} := {t1} - 1; END_IF; END_IF;")
        b.append(f"IF ABS({ch2} - {ch3}) > {tol} THEN {t2} := {t2} + 1;")
        b.append(f"ELSE IF {t2} > 0 THEN {t2} := {t2} - 1; END_IF; END_IF;")
        b.append(f"IF ABS({ch3} - {ch1}) > {tol} THEN {t3} := {t3} + 1;")
        b.append(f"ELSE IF {t3} > 0 THEN {t3} := {t3} - 1; END_IF; END_IF;")
        b.append(f"{ch1_ok} := NOT ({t1} > {debounce_ticks} AND {t3} > {debounce_ticks});")
        b.append(f"{ch2_ok} := NOT ({t1} > {debounce_ticks} AND {t2} > {debounce_ticks});")
        b.append(f"{ch3_ok} := NOT ({t2} > {debounce_ticks} AND {t3} > {debounce_ticks});")
        b.append(f"IF {ch1_ok} AND {ch2_ok} AND {ch3_ok} THEN")
        b.append(f"    {degraded} := FALSE; {fault} := FALSE;")
        b.append(f"    IF ({ch1} >= {ch2} AND {ch1} <= {ch3}) OR ({ch1} >= {ch3} AND {ch1} <= {ch2}) THEN")
        b.append(f"        {mid} := {ch1};")
        b.append(f"    ELSIF ({ch2} >= {ch1} AND {ch2} <= {ch3}) OR ({ch2} >= {ch3} AND {ch2} <= {ch1}) THEN")
        b.append(f"        {mid} := {ch2};")
        b.append(f"    ELSE")
        b.append(f"        {mid} := {ch3};")
        b.append(f"    END_IF;")
        b.append(f"ELSIF {ch1_ok} AND {ch2_ok} THEN")
        b.append(f"    {degraded} := TRUE; {fault} := FALSE; {mid} := 0.5 * ({ch1} + {ch2});")
        b.append(f"ELSIF {ch2_ok} AND {ch3_ok} THEN")
        b.append(f"    {degraded} := TRUE; {fault} := FALSE; {mid} := 0.5 * ({ch2} + {ch3});")
        b.append(f"ELSIF {ch1_ok} AND {ch3_ok} THEN")
        b.append(f"    {degraded} := TRUE; {fault} := FALSE; {mid} := 0.5 * ({ch1} + {ch3});")
        b.append(f"ELSIF {ch1_ok} THEN")
        b.append(f"    {degraded} := TRUE; {fault} := FALSE; {mid} := {ch1};")
        b.append(f"ELSIF {ch2_ok} THEN")
        b.append(f"    {degraded} := TRUE; {fault} := FALSE; {mid} := {ch2};")
        b.append(f"ELSIF {ch3_ok} THEN")
        b.append(f"    {degraded} := TRUE; {fault} := FALSE; {mid} := {ch3};")
        b.append(f"ELSE")
        b.append(f"    {degraded} := TRUE; {fault} := TRUE; {mid} := {prev};")
        b.append(f"END_IF;")
        b.append(f"IF ({mid} - {prev}) > {max_slew} THEN {mid} := {prev} + {max_slew};")
        b.append(f"ELSIF ({mid} - {prev}) < -{max_slew} THEN {mid} := {prev} - {max_slew}; END_IF;")
        b.append(f"{prev} := {mid};")
        b.append("")
        return b

    # 1. Looper Angular Position Triads (L1 to L6)
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* SECTION 1.1: LOOPER ANGULAR POSITION RESOLVER/ENCODER TRIADS (L1 THROUGH L6)                        *)")
    lines.append("(* ==================================================================================================== *)")
    for i in range(1, 7):
        lines.extend(make_tmr_block(
            tag=f"Looper L{i} Angular Position", unit="deg",
            ch1=f"rLooperAngle_L{i}_Ch1", ch2=f"rLooperAngle_L{i}_Ch2", ch3=f"rLooperAngle_L{i}_Ch3",
            mid=f"rTMR_LooperAngle_L{i}_Mid", prev=f"rTMR_LooperAngle_L{i}_Prev",
            ch1_ok=f"bTMR_LooperAngle_L{i}_Ch1_OK", ch2_ok=f"bTMR_LooperAngle_L{i}_Ch2_OK", ch3_ok=f"bTMR_LooperAngle_L{i}_Ch3_OK",
            degraded=f"bTMR_LooperAngle_L{i}_Degraded", fault=f"bTMR_LooperAngle_L{i}_Fault",
            t1=f"nDiscrepancyTimer_Angle_L{i}_Ch1", t2=f"nDiscrepancyTimer_Angle_L{i}_Ch2", t3=f"nDiscrepancyTimer_Angle_L{i}_Ch3",
            tol=1.2, max_slew=2.5, debounce_ticks=40
        ))

    # 2. Looper Differential Pressure Triads (L1 to L6)
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* SECTION 1.2: LOOPER CYLINDER DIFFERENTIAL PRESSURE TRANSDUCER TRIADS (L1 THROUGH L6)                *)")
    lines.append("(* ==================================================================================================== *)")
    for i in range(1, 7):
        lines.extend(make_tmr_block(
            tag=f"Looper L{i} Cylinder Differential Pressure", unit="bar",
            ch1=f"rLooperDiffPress_L{i}_Ch1", ch2=f"rLooperDiffPress_L{i}_Ch2", ch3=f"rLooperDiffPress_L{i}_Ch3",
            mid=f"rTMR_LooperPress_L{i}_Mid", prev=f"rTMR_LooperPress_L{i}_Prev",
            ch1_ok=f"bTMR_LooperPress_L{i}_Ch1_OK", ch2_ok=f"bTMR_LooperPress_L{i}_Ch2_OK", ch3_ok=f"bTMR_LooperPress_L{i}_Ch3_OK",
            degraded=f"bTMR_LooperPress_L{i}_Degraded", fault=f"bTMR_LooperPress_L{i}_Fault",
            t1=f"nDiscrepancyTimer_Press_L{i}_Ch1", t2=f"nDiscrepancyTimer_Press_L{i}_Ch2", t3=f"nDiscrepancyTimer_Press_L{i}_Ch3",
            tol=5.5, max_slew=15.0, debounce_ticks=30
        ))

    # 3. Stand Main Drive Motor Torque Triads (F1 to F7)
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* SECTION 1.3: STAND MAIN DRIVE MOTOR TORQUE ESTIMATOR TRIADS (F1 THROUGH F7)                         *)")
    lines.append("(* ==================================================================================================== *)")
    for i in range(1, 8):
        lines.extend(make_tmr_block(
            tag=f"Stand F{i} Main Drive Motor Torque", unit="kN.m",
            ch1=f"rStandTorque_F{i}_Ch1", ch2=f"rStandTorque_F{i}_Ch2", ch3=f"rStandTorque_F{i}_Ch3",
            mid=f"rTMR_StandTorque_F{i}_Mid", prev=f"rTMR_StandTorque_F{i}_Prev",
            ch1_ok=f"bTMR_StandTorque_F{i}_Ch1_OK", ch2_ok=f"bTMR_StandTorque_F{i}_Ch2_OK", ch3_ok=f"bTMR_StandTorque_F{i}_Ch3_OK",
            degraded=f"bTMR_StandTorque_F{i}_Degraded", fault=f"bTMR_StandTorque_F{i}_Fault",
            t1=f"nDiscrepancyTimer_Torque_F{i}_Ch1", t2=f"nDiscrepancyTimer_Torque_F{i}_Ch2", t3=f"nDiscrepancyTimer_Torque_F{i}_Ch3",
            tol=12.0, max_slew=25.0, debounce_ticks=35
        ))

    # 4. Inter-Stand Optical Pyrometer Triads (Z1 to Z6)
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* SECTION 1.4: INTER-STAND STRIP OPTICAL PYROMETER TEMPERATURE TRIADS (Z1 THROUGH Z6)                 *)")
    lines.append("(* ==================================================================================================== *)")
    for i in range(1, 7):
        lines.extend(make_tmr_block(
            tag=f"Zone Z{i} Strip Optical Pyrometer Temperature", unit="deg C",
            ch1=f"rStripTemp_Z{i}_Ch1", ch2=f"rStripTemp_Z{i}_Ch2", ch3=f"rStripTemp_Z{i}_Ch3",
            mid=f"rTMR_StripTemp_Z{i}_Mid", prev=f"rTMR_StripTemp_Z{i}_Prev",
            ch1_ok=f"bTMR_StripTemp_Z{i}_Ch1_OK", ch2_ok=f"bTMR_StripTemp_Z{i}_Ch2_OK", ch3_ok=f"bTMR_StripTemp_Z{i}_Ch3_OK",
            degraded=f"bTMR_StripTemp_Z{i}_Degraded", fault=f"bTMR_StripTemp_Z{i}_Fault",
            t1=f"nDiscrepancyTimer_Temp_Z{i}_Ch1", t2=f"nDiscrepancyTimer_Temp_Z{i}_Ch2", t3=f"nDiscrepancyTimer_Temp_Z{i}_Ch3",
            tol=15.0, max_slew=30.0, debounce_ticks=40
        ))

    # 5. Mill Roll Force Load Cell Triads (F1 to F7)
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* SECTION 1.5: STAND ROLL SEPARATING FORCE LOAD CELL TRIADS (F1 THROUGH F7)                           *)")
    lines.append("(* ==================================================================================================== *)")
    for i in range(1, 8):
        lines.extend(make_tmr_block(
            tag=f"Stand F{i} Roll Separating Force", unit="kN",
            ch1=f"rRollForce_F{i}_Ch1", ch2=f"rRollForce_F{i}_Ch2", ch3=f"rRollForce_F{i}_Ch3",
            mid=f"rTMR_RollForce_F{i}_Mid", prev=f"rTMR_RollForce_F{i}_Prev",
            ch1_ok=f"bTMR_RollForce_F{i}_Ch1_OK", ch2_ok=f"bTMR_RollForce_F{i}_Ch2_OK", ch3_ok=f"bTMR_RollForce_F{i}_Ch3_OK",
            degraded=f"bTMR_RollForce_F{i}_Degraded", fault=f"bTMR_RollForce_F{i}_Fault",
            t1=f"nDiscrepancyTimer_Force_F{i}_Ch1", t2=f"nDiscrepancyTimer_Force_F{i}_Ch2", t3=f"nDiscrepancyTimer_Force_F{i}_Ch3",
            tol=450.0, max_slew=1200.0, debounce_ticks=25
        ))

    # 6. Work Roll Bending Pressure Triads (F1 to F7)
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* SECTION 1.6: WORK ROLL BENDING HYDRAULIC PRESSURE TRIADS (F1 THROUGH F7)                            *)")
    lines.append("(* ==================================================================================================== *)")
    for i in range(1, 8):
        lines.extend(make_tmr_block(
            tag=f"Stand F{i} Work Roll Bending Pressure", unit="bar",
            ch1=f"rWRB_Press_F{i}_Ch1", ch2=f"rWRB_Press_F{i}_Ch2", ch3=f"rWRB_Press_F{i}_Ch3",
            mid=f"rTMR_WRB_Press_F{i}_Mid", prev=f"rTMR_WRB_Press_F{i}_Prev",
            ch1_ok=f"bTMR_WRB_Press_F{i}_Ch1_OK", ch2_ok=f"bTMR_WRB_Press_F{i}_Ch2_OK", ch3_ok=f"bTMR_WRB_Press_F{i}_Ch3_OK",
            degraded=f"bTMR_WRB_Press_F{i}_Degraded", fault=f"bTMR_WRB_Press_F{i}_Fault",
            t1=f"nDiscrepancyTimer_WRB_F{i}_Ch1", t2=f"nDiscrepancyTimer_WRB_F{i}_Ch2", t3=f"nDiscrepancyTimer_WRB_F{i}_Ch3",
            tol=6.0, max_slew=20.0, debounce_ticks=30
        ))

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p2()
    print(f"Phase 2 generated: {len(code):,} characters, {len(code.splitlines())} lines.")
