# scratch/flipchip_p8_telemetry.py
"""
Phase 8: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Real-Time SPC Cpk Engine
System: High-Speed Automated Thermo-Compression Flip-Chip Die Bonder
Includes:
- 4x 32-bit bit-packed Status Words (dwStatusWord1..4)
- 8x 32-bit bit-packed Alarm Words (dwAlarmWord1..8)
- Real-time rolling 32-sample SPC engine for 5 critical quality metrics:
  * Standoff Height Collapse [um]
  * Placement Accuracy X [um]
  * Placement Accuracy Y [um]
  * Peak Bond Force [N]
  * Peak Bond Temperature [deg C]
- Unrolled Newton-Raphson standard deviation & Cpk capability calculation
- Closing END_FUNCTION_BLOCK
"""

def generate_telemetry():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME SPC CPK ENGINE                             *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* --- Bit-Packed Status Word 1: PackML & Machine State Telemetry --- *)")
    a("dwStatusWord1 := 16#00000000;")
    a("IF bSystemReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    a("IF bCycleBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    a("IF bCycleComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    a("IF bGeneralFaultTrip THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    a("IF bSafetyInterlockTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    a("IF bElectromagneticRetractSol_Energized THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    a("IF bSoftTouch_ContactConfirmed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    a("IF bLiquidusMeltingConfirmed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    a("IF bSolidificationConfirmed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;")
    a("IF bVision_DieLookUp_Valid THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;")
    a("IF bVision_SubstrateLookDown_Valid THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;")
    a("IF bInertGasPurgeOverride THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;")
    a("dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(nPackMLState_Current), 16);")
    a("")

    a("(* --- Bit-Packed Status Word 2: Multi-Axis Motion & Collet Subsystem --- *)")
    a("dwStatusWord2 := 16#00000000;")
    a("IF rColletVacuum_Valve_Command > 10.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;")
    a("IF rColletBlowOff_AirPuff_Command > 10.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;")
    a("IF rBondHead_Z_Velocity_Setpoint > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;")
    a("IF rBondHead_Z_Velocity_Setpoint < -1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;")
    a("IF bHealthy_Force_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;")
    a("IF bHealthy_Force_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;")
    a("IF bHealthy_Force_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;")
    a("IF bHealthy_ZEnc_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;")
    a("IF bHealthy_ZEnc_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;")
    a("IF bHealthy_ZEnc_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;")
    a("IF bHealthy_Vac_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;")
    a("IF bHealthy_Vac_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;")
    a("IF bHealthy_Vac_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;")
    a("")

    a("(* --- Bit-Packed Status Word 3: Thermal Pulse Heater & Gas Shroud Telemetry --- *)")
    a("dwStatusWord3 := 16#00000000;")
    a("IF rPulseHeater_DutyCycle_Command > 5.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;")
    a("IF rCoolingQuench_CDA_Valve_Command > 10.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;")
    a("IF rFormicAcid_CarrierGas_Valve_Command > 5.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;")
    a("IF rNitrogenPurge_Valve_Command > 10.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;")
    a("IF bHealthy_Temp_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;")
    a("IF bHealthy_Temp_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;")
    a("IF bHealthy_Temp_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;")
    a("IF bHealthy_O2_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;")
    a("IF bHealthy_O2_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF;")
    a("IF bHealthy_O2_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF;")
    a("")

    a("(* --- Bit-Packed Status Word 4: Production Counter Register --- *)")
    a("dwStatusWord4 := UDINT_TO_DWORD(udiGoodDieCounter);")
    a("")

    a("(* --- Bit-Packed Alarm Words 1 to 8 (ISA-18.2 Process Alarms) --- *)")
    a("dwAlarmWord1 := 16#00000000;")
    a("IF bAlarm_Active_1 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;")
    a("IF bAlarm_Active_2 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;")
    a("IF bAlarm_Active_3 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;")
    a("IF bAlarm_Active_4 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;")
    a("IF bAlarm_Active_5 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;")
    a("IF bAlarm_Active_6 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;")
    a("IF bAlarm_Active_7 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;")
    a("IF bAlarm_Active_8 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;")
    a("IF bAlarm_Active_9 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;")
    a("IF bAlarm_Active_10 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;")
    a("IF bAlarm_Active_11 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;")
    a("IF bAlarm_Active_12 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;")
    a("IF bAlarm_Active_13 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; END_IF;")
    a("IF bAlarm_Active_14 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; END_IF;")
    a("IF bAlarm_Active_15 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; END_IF;")
    a("IF bAlarm_Active_16 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; END_IF;")
    a("")
    a("dwAlarmWord2 := 16#00000000;")
    a("IF bAlarm_Latched_1 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;")
    a("IF bAlarm_Latched_2 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;")
    a("IF bAlarm_Latched_3 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;")
    a("IF bAlarm_Latched_4 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;")
    a("IF bAlarm_Latched_5 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;")
    a("IF bAlarm_Latched_6 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;")
    a("IF bAlarm_Latched_7 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;")
    a("IF bAlarm_Latched_8 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;")
    a("IF bAlarm_Latched_9 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;")
    a("IF bAlarm_Latched_10 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;")
    a("IF bAlarm_Latched_11 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;")
    a("IF bAlarm_Latched_12 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;")
    a("IF bAlarm_Latched_13 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; END_IF;")
    a("IF bAlarm_Latched_14 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; END_IF;")
    a("IF bAlarm_Latched_15 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; END_IF;")
    a("IF bAlarm_Latched_16 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; END_IF;")
    a("")
    a("dwAlarmWord3 := 16#00000000;")
    a("dwAlarmWord4 := 16#00000000;")
    a("dwAlarmWord5 := 16#00000000;")
    a("dwAlarmWord6 := 16#00000000;")
    a("dwAlarmWord7 := 16#00000000;")
    a("dwAlarmWord8 := 16#00000000;")
    a("")

    a("(* ==================================================================================================================== *)")
    a("(* REAL-TIME STATISTICAL PROCESS CONTROL (SPC) CPK ENGINE (32-SAMPLE ROLLING BUFFER)                                    *)")
    a("(* Calculates Mean, Variance, StdDev, and Cpk for Standoff, Placement X/Y, Peak Force, and Peak Temp                     *)")
    a("(* ==================================================================================================================== *)")
    a("")

    metrics = [
        {
            "tag": "Standoff",
            "val": "rEstimated_SolderStandoffHeight",
            "usl": "45.0",
            "lsl": "25.0",
            "target": "35.0",
            "cpk_out": "rSPC_Cpk_StandoffHeight"
        },
        {
            "tag": "PlacementX",
            "val": "rEstimated_PlacementError_X",
            "usl": "0.50",
            "lsl": "-0.50",
            "target": "0.00",
            "cpk_out": "rSPC_Cpk_PlacementAccuracy_X"
        },
        {
            "tag": "PlacementY",
            "val": "rEstimated_PlacementError_Y",
            "usl": "0.50",
            "lsl": "-0.50",
            "target": "0.00",
            "cpk_out": "rSPC_Cpk_PlacementAccuracy_Y"
        },
        {
            "tag": "BondForce",
            "val": "rEstimated_BondForce_Voted",
            "usl": "220.0",
            "lsl": "180.0",
            "target": "200.0",
            "cpk_out": "rSPC_Cpk_PeakBondForce"
        },
        {
            "tag": "BondTemp",
            "val": "rEstimated_DieInterface_Temp",
            "usl": "315.0",
            "lsl": "285.0",
            "target": "300.0",
            "cpk_out": "rSPC_Cpk_PeakBondTemp"
        }
    ]

    for m in metrics:
        v = m["tag"]
        a(f"(* --- SPC Real-Time Capability Calculation: {v} --- *)")
        a(f"rSPC_USL_{v} := {m['usl']};")
        a(f"rSPC_LSL_{v} := {m['lsl']};")
        a("")
        a("(* Update rolling circular buffer upon bond cycle completion *)")
        a("IF bCycleComplete THEN")
        a(f"    CASE nSPC_BufferIndex_{v} OF")
        for s in range(32):
            a(f"        {s}: rSPC_FIFO_{v}_{s:02d} := {m['val']};")
        a("    END_CASE;")
        a(f"    nSPC_BufferIndex_{v} := (nSPC_BufferIndex_{v} + 1) MOD 32;")
        a(f"    IF nSPC_SampleCount_{v} < 32 THEN")
        a(f"        nSPC_SampleCount_{v} := nSPC_SampleCount_{v} + 1;")
        a(f"    END_IF;")
        a("END_IF;")
        a("")

        # Calculate sum and mean
        a(f"IF nSPC_SampleCount_{v} >= 16 THEN")
        sum_terms = " + ".join([f"rSPC_FIFO_{v}_{s:02d}" for s in range(32)])
        a(f"    rSPC_Sum_{v} := {sum_terms};")
        a(f"    rSPC_Mean_{v} := rSPC_Sum_{v} / 32.0;")
        a("")

        # Calculate variance
        diff_sq_terms = " + ".join([f"((rSPC_FIFO_{v}_{s:02d} - rSPC_Mean_{v}) * (rSPC_FIFO_{v}_{s:02d} - rSPC_Mean_{v}))" for s in range(32)])
        a(f"    rSPC_Variance_{v} := ({diff_sq_terms}) / 31.0;")
        a("")

        # Newton-Raphson standard deviation
        a(f"    IF rSPC_Variance_{v} > 0.000001 THEN")
        a(f"        rSqrtApproximationTerm := rSPC_Variance_{v} * 0.5;")
        for it in range(1, 11):
            a(f"        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_{v} / rSqrtApproximationTerm));")
        a(f"        rSPC_StdDev_{v} := rSqrtApproximationTerm;")
        a(f"        rSPC_Cpu_{v} := (rSPC_USL_{v} - rSPC_Mean_{v}) / (3.0 * rSPC_StdDev_{v});")
        a(f"        rSPC_Cpl_{v} := (rSPC_Mean_{v} - rSPC_LSL_{v}) / (3.0 * rSPC_StdDev_{v});")
        a(f"        IF rSPC_Cpu_{v} < rSPC_Cpl_{v} THEN")
        a(f"            {m['cpk_out']} := rSPC_Cpu_{v};")
        a(f"        ELSE")
        a(f"            {m['cpk_out']} := rSPC_Cpl_{v};")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        {m['cpk_out']} := 2.50; (* Perfect capability default *)")
        a(f"    END_IF;")
        a("ELSE")
        a(f"    {m['cpk_out']} := 1.67; (* Initial default capability *)")
        a("END_IF;")
        a("")

    a("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_telemetry()
    print(f"Generated Phase 8 Telemetry logic: {len(content):,} characters")
