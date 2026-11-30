# -*- coding: utf-8 -*-
"""
gen_phase8_spc.py - Phase 8: Rolling 50-Wafer Statistical Process Control (SPC) Engine.
Unrolled Sample Mean, Unbiased Sample Variance, 6-Iteration Newton-Raphson Standard Deviation,
Process Capability Metrics (Cp, Cpu, Cpl, Cpk), and Nelson Rules 1, 2, 3 Detection
for FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard.
"""

def generate_phase8_spc():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 8: ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) ENGINE === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Advanced Statistical Process Control (SPC) Architecture:")
    lines.append("   - Circular FIFO Buffer tracking last 50 production wafer test cycles")
    lines.append("   - Fully Unrolled Sample Mean Evaluation: x_bar = (1 / N) * sum_{i=1..50} x[i]")
    lines.append("   - Fully Unrolled Sample Variance Evaluation: s^2 = (1 / (N - 1)) * sum_{i=1..50} (x[i] - x_bar)^2")
    lines.append("   - Deterministic 6-Iteration Newton-Raphson Square Root Algorithm evaluating sample standard deviation s")
    lines.append("   - Real-time Process Capability Indices: Cp, Cpu, Cpl, and Cpk = MIN(Cpu, Cpl)")
    lines.append("   - Nelson / Western Electric Statistical Control Rules:")
    lines.append("       * Rule 1: One point beyond 3-sigma upper/lower control limits (Outlier detection)")
    lines.append("       * Rule 2: Nine consecutive points on same side of center line (Mean shift detection)")
    lines.append("       * Rule 3: Six consecutive points steadily increasing or decreasing (Tool wear trend)")
    lines.append("   Tracked Quality Metrics:")
    lines.append("     1. Contact Overdrive Force [N] (USL = 250.0 N, LSL = 50.0 N)")
    lines.append("     2. Kelvin Contact Resistance [mOhm] (USL = 350.0 mOhm, LSL = 0.0 mOhm)")
    lines.append("     3. Optical Probe Scrub Mark Length [um] (USL = 40.0 um, LSL = 8.0 um)")
    lines.append("*)")
    lines.append("")

    # Update circular FIFO buffer on wafer completion pulse
    lines.append("(* Step 8.1: Update circular FIFO sample buffers upon wafer completion *)")
    lines.append("IF bWaferTestCompletedInternal THEN")
    lines.append("    aSPC_OverdriveForceBuffer[nSPC_BufferPointer] := rVotedOverdriveForceN;")
    lines.append("    aSPC_ContactResBuffer[nSPC_BufferPointer] := rVotedContactResistanceMOhm;")
    lines.append("    aSPC_ScrubLengthBuffer[nSPC_BufferPointer] := rOpticalScrubLengthMeasuredUM;")
    lines.append("    nSPC_BufferPointer := nSPC_BufferPointer + 1;")
    lines.append("    IF nSPC_BufferPointer > 50 THEN")
    lines.append("        nSPC_BufferPointer := 1;")
    lines.append("        bSPC_BufferFilled := TRUE;")
    lines.append("    END_IF;")
    lines.append("    IF nSPC_PopulatedSampleCount < 50 THEN")
    lines.append("        nSPC_PopulatedSampleCount := nSPC_PopulatedSampleCount + 1;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    metrics = [
        {
            "name": "CONTACT OVERDRIVE FORCE [N]",
            "buf": "aSPC_OverdriveForceBuffer",
            "mean": "rSPC_OverdriveForceMeanN",
            "std": "rSPC_OverdriveForceStdDevN",
            "cpk": "rSPC_OverdriveForceCpk",
            "cpu": "rSPC_ForceCpu",
            "cpl": "rSPC_ForceCpl",
            "rule1": "bSPC_Force_Rule1_Outlier",
            "rule2": "bSPC_Force_Rule2_RunOf9",
            "rule3": "bSPC_Force_Rule3_TrendOf6",
            "usl": "250.0",
            "lsl": "50.0",
            "has_lsl": True
        },
        {
            "name": "KELVIN CONTACT RESISTANCE [mOhm]",
            "buf": "aSPC_ContactResBuffer",
            "mean": "rSPC_ContactResMeanMOhm",
            "std": "rSPC_ContactResStdDevMOhm",
            "cpk": "rSPC_ContactResCpk",
            "cpu": "rSPC_ResistanceCpu",
            "cpl": "rSPC_ResistanceCpl",
            "rule1": "bSPC_Res_Rule1_Outlier",
            "rule2": "bSPC_Res_Rule2_RunOf9",
            "rule3": "bSPC_Res_Rule3_TrendOf6",
            "usl": "350.0",
            "lsl": "0.0",
            "has_lsl": False
        },
        {
            "name": "OPTICAL SCRUB MARK LENGTH [um]",
            "buf": "aSPC_ScrubLengthBuffer",
            "mean": "rSPC_ScrubLengthMeanUM",
            "std": "rSPC_ScrubLengthStdDevUM",
            "cpk": "rSPC_ScrubLengthCpk",
            "cpu": "rSPC_ScrubLengthCpu",
            "cpl": "rSPC_ScrubLengthCpl",
            "rule1": "bSPC_Scrub_Rule1_Outlier",
            "rule2": "bSPC_Scrub_Rule2_RunOf9",
            "rule3": "bSPC_Scrub_Rule3_TrendOf6",
            "usl": "40.0",
            "lsl": "8.0",
            "has_lsl": True
        }
    ]

    for m in metrics:
        mname = m["name"]
        mbuf = m["buf"]
        lines.append(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* SPC EVALUATION: {mname} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"IF nSPC_PopulatedSampleCount >= 5 THEN")
        lines.append(f"    (* Step A: Unrolled sample sum for arithmetic mean *)")
        lines.append(f"    rTempSum := 0.0;")
        for i in range(1, 51):
            lines.append(f"    rTempSum := rTempSum + {mbuf}[{i}];")
        lines.append(f"    {m['mean']} := rTempSum / 50.0;")
        lines.append("")

        lines.append(f"(* Step B: Unrolled sum of squared differences for sample variance *)")
        lines.append("    rTempSumSquares := 0.0;")
        for i in range(1, 51):
            lines.append(f"    rTempDiff := {mbuf}[{i}] - {m['mean']};")
            lines.append(f"    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);")
        lines.append("    rTempSumSquares := rTempSumSquares / 49.0; (* Unbiased sample variance s^2 *)")
        lines.append("")

        lines.append(f"(* Step C: Deterministic 6-Iteration Newton-Raphson Square Root for Standard Deviation *)")
        lines.append("    IF rTempSumSquares > 0.0001 THEN")
        lines.append("        rNewtonSqrtEstimate := rTempSumSquares * 0.50; (* Initial seed guess *)")
        for it in range(1, 7):
            lines.append(f"        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration {it} *)")
        lines.append(f"        {m['std']} := rNewtonSqrtEstimate;")
        lines.append("    ELSE")
        lines.append(f"        {m['std']} := 0.001; (* Non-zero floor *)")
        lines.append("    END_IF;")
        lines.append("")

        lines.append(f"(* Step D: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)")
        if m["has_lsl"]:
            lines.append(f"    rTempSum := ({m['usl']} - {m['lsl']}) / (6.0 * {m['std']});")
            lines.append(f"    {m['cpu']} := ({m['usl']} - {m['mean']}) / (3.0 * {m['std']});")
            lines.append(f"    {m['cpl']} := ({m['mean']} - {m['lsl']}) / (3.0 * {m['std']});")
            lines.append(f"    IF {m['cpu']} < {m['cpl']} THEN")
            lines.append(f"        {m['cpk']} := {m['cpu']};")
            lines.append("    ELSE")
            lines.append(f"        {m['cpk']} := {m['cpl']};")
            lines.append("    END_IF;")
        else:
            lines.append(f"    {m['cpu']} := ({m['usl']} - {m['mean']}) / (3.0 * {m['std']});")
            lines.append(f"    {m['cpk']} := {m['cpu']};")
        lines.append("")

        lines.append(f"(* Step E: Nelson Rule 1 Evaluation (Outlier outside +/- 3-sigma control limits) *)")
        lines.append(f"    IF ({mbuf}[50] > ({m['mean']} + (3.0 * {m['std']}))) OR ({mbuf}[50] < ({m['mean']} - (3.0 * {m['std']}))) THEN")
        lines.append(f"        {m['rule1']} := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        {m['rule1']} := FALSE;")
        lines.append("    END_IF;")
        lines.append("")

        lines.append(f"(* Step F: Nelson Rule 2 Evaluation (9 points in a row on same side of center line) *)")
        lines.append(f"    IF (({mbuf}[42] > {m['mean']}) AND ({mbuf}[43] > {m['mean']}) AND ({mbuf}[44] > {m['mean']}) AND ({mbuf}[45] > {m['mean']}) AND ({mbuf}[46] > {m['mean']}) AND ({mbuf}[47] > {m['mean']}) AND ({mbuf}[48] > {m['mean']}) AND ({mbuf}[49] > {m['mean']}) AND ({mbuf}[50] > {m['mean']})) OR (({mbuf}[42] < {m['mean']}) AND ({mbuf}[43] < {m['mean']}) AND ({mbuf}[44] < {m['mean']}) AND ({mbuf}[45] < {m['mean']}) AND ({mbuf}[46] < {m['mean']}) AND ({mbuf}[47] < {m['mean']}) AND ({mbuf}[48] < {m['mean']}) AND ({mbuf}[49] < {m['mean']}) AND ({mbuf}[50] < {m['mean']})) THEN")
        lines.append(f"        {m['rule2']} := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        {m['rule2']} := FALSE;")
        lines.append("    END_IF;")
        lines.append("")

        lines.append(f"(* Step G: Nelson Rule 3 Evaluation (6 points in a row steadily trending up or down) *)")
        lines.append(f"    IF (({mbuf}[50] > {mbuf}[49]) AND ({mbuf}[49] > {mbuf}[48]) AND ({mbuf}[48] > {mbuf}[47]) AND ({mbuf}[47] > {mbuf}[46]) AND ({mbuf}[46] > {mbuf}[45])) OR (({mbuf}[50] < {mbuf}[49]) AND ({mbuf}[49] < {mbuf}[48]) AND ({mbuf}[48] < {mbuf}[47]) AND ({mbuf}[47] < {mbuf}[46]) AND ({mbuf}[46] < {mbuf}[45])) THEN")
        lines.append(f"        {m['rule3']} := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        {m['rule3']} := FALSE;")
        lines.append("    END_IF;")
        lines.append("END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p8 = generate_phase8_spc()
    print(f"Phase 8 SPC generated: {len(p8):,} characters, {len(p8.splitlines()):,} lines.")
