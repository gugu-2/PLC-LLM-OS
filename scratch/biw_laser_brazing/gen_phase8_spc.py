# -*- coding: utf-8 -*-
"""
gen_phase8_spc.py - Phase 8: Rolling 50-Roof Statistical Process Control (SPC) Engine.
Monitors Wetting Contact Angle, Joint Gap Width, Zinc Plume Vapor Pressure, and Linear Heat Input.
Computes Sample Mean, Sample Variance, Newton-Raphson Standard Deviation, Cp, and Cpk indices.
"""

def generate_phase8_spc():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 8: ROLLING 50-ROOF STATISTICAL PROCESS CONTROL (SPC) ENGINE === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Automotive BIW Statistical Process Control (SPC) & Quality Capability Engine:")
    lines.append("     - FIFO Circular Buffer storing last N=50 completed BIW roof ditch assemblies.")
    lines.append("     - 4 Monitored Cyber-Physical Process Metrics:")
    lines.append("       1. Molten Braze Wetting Contact Angle theta_wet [deg] (Spec Window: 20.0 to 45.0 deg)")
    lines.append("       2. BIW Roof Ditch Joint Gap Width g_gap [mm] (Spec Window: 0.05 to 0.50 mm)")
    lines.append("       3. Zinc Outgassing Plume Vapor Cavity Pressure P_Zn [bar] (Spec Window: 0.95 to 1.60 bar)")
    lines.append("       4. Linear Heat Input E_braze = P_laser / v_tcp [J/mm] (Spec Window: 45.0 to 75.0 J/mm)")
    lines.append("     - Rigorous Mathematical Formulations:")
    lines.append("       * Sample Mean: x_bar = (1/N) * sum_{i=1..N} x_i")
    lines.append("       * Sample Variance: s^2 = (1/(N-1)) * sum_{i=1..N} (x_i - x_bar)^2")
    lines.append("       * Standard Deviation: s = sqrt(s^2) solved via 10 unrolled Newton-Raphson iterations:")
    lines.append("           z_{k+1} = 0.5 * (z_k + s^2 / z_k)")
    lines.append("       * Process Potential Cp = (USL - LSL) / (6 * s)")
    lines.append("       * Process Capability Cpk = MIN( (USL - x_bar)/(3*s), (x_bar - LSL)/(3*s) )")
    lines.append("       * Capability threshold alert: flagged if any Cpk < 1.33 (Automotive OEM Class-A Quality Standard).")
    lines.append("*)")
    lines.append("")

    # Update trigger: on transition to State 16 (Completing) or cycle complete edge
    lines.append("(* Capture Completed Seam Metrics into Circular Buffer on Completing State First Scan *)")
    lines.append("IF (nPackMLStateCurrent = 16) AND bPackMLStateFirstScan THEN")
    lines.append("    (* Compute final linear heat input for current roof seam [J/mm] *)")
    lines.append("    IF rRobotTCPVelocityActual > 0.005 THEN")
    lines.append("        rTempMath1 := (rLaserPowerAnalogCommandTotal * 1000.0) / (rRobotTCPVelocityActual * 1000.0);")
    lines.append("    ELSE")
    lines.append("        rTempMath1 := 55.0; (* Nominal fallback default *)")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Store into circular buffer at current write pointer *)")
    lines.append("    aSPC_ContactAngleBuffer[nSPC_BufferWriteIndex]     := rEstimatedContactAngleDeg;")
    lines.append("    aSPC_JointGapBuffer[nSPC_BufferWriteIndex]         := rSeamGapVotedMM;")
    lines.append("    aSPC_ZincPlumePressureBuffer[nSPC_BufferWriteIndex]:= rEstimatedZincPlumePressureBar;")
    lines.append("    aSPC_LinearHeatInputBuffer[nSPC_BufferWriteIndex]  := rTempMath1;")
    lines.append("")
    lines.append("    (* Advance circular buffer write index *)")
    lines.append("    nSPC_BufferWriteIndex := nSPC_BufferWriteIndex + 1;")
    lines.append("    IF nSPC_BufferWriteIndex > 50 THEN")
    lines.append("        nSPC_BufferWriteIndex := 1;")
    lines.append("        bSPC_BufferFullFlag := TRUE;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    IF NOT bSPC_BufferFullFlag THEN")
    lines.append("        nSPC_SamplePopulationCount := nSPC_SamplePopulationCount + 1;")
    lines.append("    ELSE")
    lines.append("        nSPC_SamplePopulationCount := 50;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Statistical Evaluation Block
    lines.append("(* Statistical Capability Calculations executed when minimum sample size N >= 5 available *)")
    lines.append("IF nSPC_SamplePopulationCount >= 5 THEN")
    lines.append("    bSPC_ProcessCapabilityAlert := FALSE; (* Reset alert flag prior to re-evaluation *)")
    lines.append("")

    spc_channels = [
        {
            "name": "Wetting Contact Angle [deg]",
            "buf": "aSPC_ContactAngleBuffer",
            "mean_out": "rSPC_ContactAngleMeanDeg",
            "sd_out": "rSPC_ContactAngleStdDevDeg",
            "cpk_out": "rSPC_ContactAngleCpk",
            "lsl": 20.0,
            "usl": 45.0,
            "init_guess": 3.5
        },
        {
            "name": "BIW Roof Ditch Joint Gap Width [mm]",
            "buf": "aSPC_JointGapBuffer",
            "mean_out": "rSPC_JointGapMeanMM",
            "sd_out": "rTempMath6",
            "cpk_out": "rSPC_JointGapCpk",
            "lsl": 0.05,
            "usl": 0.50,
            "init_guess": 0.05
        },
        {
            "name": "Zinc Outgassing Plume Vapor Cavity Pressure [bar]",
            "buf": "aSPC_ZincPlumePressureBuffer",
            "mean_out": "rSPC_ZincPlumePressureMeanBar",
            "sd_out": "rTempMath6",
            "cpk_out": "rSPC_ZincPlumePressureCpk",
            "lsl": 0.95,
            "usl": 1.60,
            "init_guess": 0.10
        },
        {
            "name": "Linear Heat Input E_braze [J/mm]",
            "buf": "aSPC_LinearHeatInputBuffer",
            "mean_out": "rSPC_LinearHeatInputMeanJ_MM",
            "sd_out": "rTempMath6",
            "cpk_out": "rSPC_LinearHeatInputCpk",
            "lsl": 45.0,
            "usl": 75.0,
            "init_guess": 4.5
        }
    ]

    for ch in spc_channels:
        cname = ch["name"]
        buf = ch["buf"]
        mean_out = ch["mean_out"]
        sd_out = ch["sd_out"]
        cpk_out = ch["cpk_out"]
        lsl = ch["lsl"]
        usl = ch["usl"]
        init_guess = ch["init_guess"]

        lines.append(f"    (* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"    (* SPC Calculation: {cname} *)")
        lines.append(f"    (* Specification Limits: LSL = {lsl:0.2f}, USL = {usl:0.2f} *)")
        lines.append(f"    rTempSum := 0.0;")
        lines.append(f"    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO")
        lines.append(f"        rTempSum := rTempSum + {buf}[iIterCount];")
        lines.append(f"    END_FOR;")
        lines.append(f"    {mean_out} := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount);")
        lines.append("")
        lines.append(f"    (* Compute Sample Variance *)")
        lines.append(f"    rTempSum := 0.0;")
        lines.append(f"    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO")
        lines.append(f"        rTempDiff := {buf}[iIterCount] - {mean_out};")
        lines.append(f"        rTempSum := rTempSum + (rTempDiff * rTempDiff);")
        lines.append(f"    END_FOR;")
        lines.append(f"    rTempMath2 := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount - 1); (* Sample Variance s^2 *)")
        lines.append("")
        lines.append(f"    (* Solve Standard Deviation via Unrolled 10-Iteration Newton-Raphson: z_{{k+1}} = 0.5 * (z_k + s^2 / z_k) *)")
        lines.append(f"    IF rTempMath2 > 0.000001 THEN")
        lines.append(f"        rTempSqrtRoot := {init_guess:0.4f}; (* Initial seed *)")
        for it in range(1, 11):
            lines.append(f"        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration {it} *)")
        lines.append(f"    ELSE")
        lines.append(f"        rTempSqrtRoot := 0.001; (* Minimum clamp *)")
        lines.append(f"    END_IF;")
        lines.append(f"    {sd_out} := rTempSqrtRoot;")
        lines.append("")
        lines.append(f"    (* Process Capability Indices Cp, Cpu, Cpl, Cpk *)")
        lines.append(f"    rTempMath3 := ({usl:0.2f} - {lsl:0.2f}) / (6.0 * rTempSqrtRoot); (* Process Potential Cp *)")
        lines.append(f"    rTempMath4 := ({usl:0.2f} - {mean_out}) / (3.0 * rTempSqrtRoot); (* Upper Capability Cpu *)")
        lines.append(f"    rTempMath5 := ({mean_out} - {lsl:0.2f}) / (3.0 * rTempSqrtRoot); (* Lower Capability Cpl *)")
        lines.append(f"    IF rTempMath4 < rTempMath5 THEN")
        lines.append(f"        {cpk_out} := rTempMath4;")
        lines.append(f"    ELSE")
        lines.append(f"        {cpk_out} := rTempMath5;")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* Alert Check: If Cpk < 1.33 flag capability alert *)")
        lines.append(f"    IF {cpk_out} < 1.33 THEN")
        lines.append(f"        bSPC_ProcessCapabilityAlert := TRUE;")
        lines.append(f"    END_IF;")
        lines.append("")

    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)
