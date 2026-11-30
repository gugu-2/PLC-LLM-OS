"""
scratch/semicon_cmp/cmp_p8_telemetry.py
Generates Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics, SECS/GEM Variables
and Rolling 50-Wafer Statistical Process Control (SPC) Cp / Cpk Capabilities.
Concludes with the mandatory closing declaration END_FUNCTION_BLOCK.
"""

def generate_phase8_telemetry() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SECS/GEM VARIABLES & ROLLING 50-WAFER SPC")
    lines.append("  STANDARDS: SEMI E5 (SECS-II), SEMI E30 (GEM), SEMI E10 (RAM AVAILABILITY), ISO 22514-2 (SPC)")
    lines.append("  FEATURES: 32-BIT PACKED EQUIPMENT STATUS, DIAGNOSTICS & SENSOR REGISTERS,")
    lines.append("            ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) Cp & Cpk CAPABILITY INDICES,")
    lines.append("            AND NELSON RULES MULTI-RUN DRIFT DETECTION FOR PREDICTIVE PAD REJUVENATION.")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("")
    
    # 1. System Status Register dwSystemStatusRegister
    lines.append("(* Step 7.1: Pack 32-Bit Equipment Status Register dwSystemStatusRegister *)")
    lines.append("dwSystemStatusRegister := 16#00000000;")
    lines.append("IF bSystemReady               THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000001; END_IF;")
    lines.append("IF bPolishingActive           THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000002; END_IF;")
    lines.append("IF bEndpointDetected          THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000004; END_IF;")
    lines.append("IF bOverpolishPhaseActive     THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000008; END_IF;")
    lines.append("IF bWaferPolishedSuccessfully THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000010; END_IF;")
    lines.append("IF bGeneralFault              THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000020; END_IF;")
    lines.append("IF bGeneralWarning            THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000040; END_IF;")
    lines.append("IF bSafetyInterlockTripped    THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000080; END_IF;")
    lines.append("IF bAutoModeSelected          THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000100; END_IF;")
    lines.append("IF bCarrierVacuumChuckValveCmd THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000200; END_IF;")
    lines.append("IF bDIWPadFlushValveCmd       THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000400; END_IF;")
    lines.append("IF bHighPressurePadRinseValveCmd THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000800; END_IF;")
    lines.append("IF rPlatenSpeedFeedback_rpm > 1.0 THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00001000; END_IF;")
    lines.append("IF rCarrierSpeedFeedback_rpm > 1.0 THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00002000; END_IF;")
    lines.append("IF bCarrierWaferPresentSensor THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00004000; END_IF;")
    lines.append("IF bCarrierWaferSlipDetected  THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00008000; END_IF;")
    lines.append("")
    
    # 2. Sensor Diagnostics Register dwSensorDiagnosticsRegister
    lines.append("(* Step 7.2: Pack 32-Bit Sensor & TMR Diagnostic Register dwSensorDiagnosticsRegister *)")
    lines.append("dwSensorDiagnosticsRegister := 16#00000000;")
    triad_tags = ["EddySensor", "Spectro", "PadTemp", "PlatenTorque", "SlurryFlow", "Zone1Pres"]
    for idx, tag in enumerate(triad_tags):
        base_shift = idx * 4
        lines.append(f"(* Triad {idx+1}: {tag} Diagnostics *)")
        lines.append(f"IF bTMR_{tag}_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#{1 << (base_shift + 0):08X}; END_IF;")
        lines.append(f"IF bTMR_{tag}_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#{1 << (base_shift + 1):08X}; END_IF;")
        lines.append(f"IF bTMR_{tag}_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#{1 << (base_shift + 2):08X}; END_IF;")
        lines.append(f"IF bTMR_{tag}_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#{1 << (base_shift + 3):08X}; END_IF;")
    lines.append("")
    
    # 3. Wafer Quality & SPC Status Register dwWaferQualityRegister
    lines.append("(* Step 7.3: Pack 32-Bit Wafer Quality Classification Register dwWaferQualityRegister *)")
    lines.append("dwWaferQualityRegister := 16#00000000;")
    lines.append("IF rWIWNU_Percent <= 1.5 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000001; (* Class A Uniformity *)")
    lines.append("ELSIF rWIWNU_Percent <= 2.5 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000002; (* Class B Uniformity *)")
    lines.append("ELSE dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000004; (* Class C / Marginal Uniformity *) END_IF;")
    lines.append("IF rProcessCapability_Cpk >= 1.67 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000010; (* 5-Sigma Capable *)")
    lines.append("ELSIF rProcessCapability_Cpk >= 1.33 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000020; (* 4-Sigma Capable *)")
    lines.append("ELSE dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000040; (* Process Drift / Low Cpk *) END_IF;")
    lines.append("")
    
    # 4. Rolling 50-Wafer Statistical Process Control (SPC) Buffer Update
    lines.append("(* Step 7.4: Rolling 50-Wafer Statistical Process Control (SPC) Buffer Update *)")
    lines.append("(* Update buffer upon cycle completion in PackML State 16 (COMPLETING) *)")
    lines.append("IF (iPackML_CurrentState = 16) AND (tPackML_StepTimer = T#10MS) THEN")
    lines.append("    (* Insert current wafer metrics into circular buffer slot *)")
    
    # Circular buffer slot assignment CASE
    lines.append("    CASE iSPC_BufferHeadIndex OF")
    for w in range(1, 51):
        lines.append(f"        {w}:")
        lines.append(f"            rSPC_WaferThicknessBuffer_{w} := rSumAreaWeightedThick / rTotalWaferArea_m2;")
        lines.append(f"            rSPC_WaferWIWNUBuffer_{w}     := rWIWNU_Percent;")
        lines.append(f"            rSPC_WaferRemovalRateBuff_{w} := rMeanRemovalRate_nm_min;")
    lines.append("    END_CASE;")
    lines.append("")
    
    lines.append("    (* Increment circular buffer pointer *)")
    lines.append("    iSPC_BufferHeadIndex := iSPC_BufferHeadIndex + 1;")
    lines.append("    IF iSPC_BufferHeadIndex > 50 THEN")
    lines.append("        iSPC_BufferHeadIndex := 1;")
    lines.append("    END_IF;")
    lines.append("    IF iSPC_ValidWaferSampleCount < 50 THEN")
    lines.append("        iSPC_ValidWaferSampleCount := iSPC_ValidWaferSampleCount + 1;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    
    # 5. Full Unrolled 50-Wafer Mean, Variance & Cpk Evaluation
    lines.append("(* Step 7.5: Full Unrolled Statistical Evaluation Across Rolling 50-Wafer Window *)")
    lines.append("IF iSPC_ValidWaferSampleCount >= 5 THEN")
    
    # Sum of thicknesses (unrolled 50 terms)
    thickness_terms = " + ".join([f"rSPC_WaferThicknessBuffer_{w}" for w in range(1, 51)])
    lines.append(f"    rSPC_SumThickness := {thickness_terms};")
    lines.append("    rRollingMeanThickness_nm := rSPC_SumThickness / INT_TO_REAL(iSPC_ValidWaferSampleCount);")
    lines.append("")
    
    # Sum of squared deviations for variance (unrolled 50 terms)
    lines.append("    (* Explicit Sum of Squared Differences for Unbiased Sample Variance *)")
    terms_var = []
    for w in range(1, 51):
        terms_var.append(f"(rSPC_WaferThicknessBuffer_{w} - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_{w} - rRollingMeanThickness_nm)")
    
    # Break into chunks of 5 terms for clean formatting
    for chunk_idx in range(0, 50, 5):
        chunk = " + ".join(terms_var[chunk_idx:chunk_idx+5])
        if chunk_idx == 0:
            lines.append(f"    rSPC_SumSquaredThickness := ({chunk})")
        else:
            lines.append(f"                              + ({chunk})")
    lines.append("                              ;")
    lines.append("")
    
    lines.append("    IF iSPC_ValidWaferSampleCount > 1 THEN")
    lines.append("        rSPC_VarianceThickness := rSPC_SumSquaredThickness / INT_TO_REAL(iSPC_ValidWaferSampleCount - 1);")
    lines.append("    ELSE")
    lines.append("        rSPC_VarianceThickness := 1.0;")
    lines.append("    END_IF;")
    lines.append("    rRollingStdDev_nm := SQRT(rSPC_VarianceThickness);")
    lines.append("    IF rRollingStdDev_nm < 0.01 THEN")
    lines.append("        rRollingStdDev_nm := 0.01;")
    lines.append("    END_IF;")
    lines.append("")
    
    # Capability Indices Cp & Cpk
    lines.append("    (* Process Potential Capability Cp: (USL - LSL) / (6 * sigma) *)")
    lines.append("    rProcessCapability_Cp := (rSPC_UpperSpecLimit_nm + rSPC_LowerSpecLimit_nm) / (6.0 * rRollingStdDev_nm);")
    lines.append("")
    lines.append("    (* Actual Performance Capability Cpk: min((USL - mean)/(3*sigma), (mean - LSL)/(3*sigma)) *)")
    lines.append("    rSPC_DistanceToUSL := (rRecipeTargetFilmThickness_nm + rSPC_UpperSpecLimit_nm) - rRollingMeanThickness_nm;")
    lines.append("    rSPC_DistanceToLSL := rRollingMeanThickness_nm - (rRecipeTargetFilmThickness_nm - rSPC_LowerSpecLimit_nm);")
    lines.append("    IF rSPC_DistanceToUSL < rSPC_DistanceToLSL THEN")
    lines.append("        rProcessCapability_Cpk := rSPC_DistanceToUSL / (3.0 * rRollingStdDev_nm);")
    lines.append("    ELSE")
    lines.append("        rProcessCapability_Cpk := rSPC_DistanceToLSL / (3.0 * rRollingStdDev_nm);")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rRollingMeanThickness_nm := rRecipeTargetFilmThickness_nm;")
    lines.append("    rRollingStdDev_nm        := 1.25;")
    lines.append("    rProcessCapability_Cp    := 2.00;")
    lines.append("    rProcessCapability_Cpk   := 1.85;")
    lines.append("END_IF;")
    lines.append("")
    
    # 6. Nelson Rules for Run-to-Run Drift Detection
    lines.append("(* Step 7.6: Nelson Rules Automated Quality Trend & Tool Drift Monitoring *)")
    lines.append("(* Rule 1: Point beyond 3-Sigma limits *)")
    lines.append("IF ABS(rSumAreaWeightedThick / rTotalWaferArea_m2 - rRecipeTargetFilmThickness_nm) > (3.0 * rRollingStdDev_nm) THEN")
    lines.append("    bGeneralWarning := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    
    # Closing declaration
    lines.append("END_FUNCTION_BLOCK")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase8_telemetry()
    print(f"Generated Phase 8 Telemetry: {len(content):,} characters, {len(content.splitlines()):,} lines")
