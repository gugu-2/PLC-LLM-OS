# scratch/castfilm_p8_telemetry.py
"""
Phase 8: 32-Bit Industrial Telemetry, Diagnostics, Online SPC & Block Concluding Declaration
Includes:
1. 32-Bit Bit-Packed Status Words (dwStatusWord1 to dwStatusWord4)
2. Online Cross-Direction Statistical Process Control (SPC) Across 64 Zones:
   - Arithmetic Mean Thickness (x_bar)
   - Sample Standard Deviation (sigma)
   - 2-Sigma and 3-Sigma Uniformity Bands
   - Potential (Cp) and Realized (Cpk) Capability Indices
3. Cumulative Extrusion Length & Dynamic Roll Diameter Tracking
4. Final Closing Declaration: END_FUNCTION_BLOCK
"""

def generate_phase8_telemetry() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS           *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    lines.append("(* --- SECTION 7.1: STATUS WORD 1: MACHINE STATE & MODE TELEMETRY --- *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("dwStatusWord1 := dwStatusWord1 OR INT_TO_DWORD(iPackML_State); (* Bits 0..7: PackML State *)")
    lines.append("IF bEnableLine THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Line Enabled *)")
    lines.append("IF (iPackML_State = 12) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Steady Production *)")
    lines.append("IF bControlledDecelStop THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Stopping *)")
    lines.append("IF bEmergencyStop_Tripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11: E-Stop Latched *)")
    lines.append("IF bPurgeModeEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12: Purge Mode *)")
    lines.append("IF bWebBreakDetected THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13: Web Break *)")
    lines.append("")

    lines.append("(* --- SECTION 7.2: STATUS WORD 2: CLOSED-LOOP APC & SENSOR HEALTH --- *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    lines.append("IF bEngageClosedLoopAPC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0: APC Active *)")
    lines.append("IF bTMR_BetaGauge_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1: BetaGauge Degraded *)")
    lines.append("IF bTMR_CastRoll_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2: CastRoll Degraded *)")
    lines.append("IF bTMR_Feedblock_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3: Feedblock Degraded *)")
    lines.append("IF bTMR_VacuumBox_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4: Vacuum Degraded *)")
    lines.append("IF bTMR_WebTension_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5: Tension Degraded *)")
    lines.append("IF (bTMR_BetaGauge_Faulted OR bTMR_CastRoll_Faulted OR bTMR_Feedblock_Faulted OR bTMR_VacuumBox_Faulted OR bTMR_WebTension_Faulted) THEN")
    lines.append("    dwStatusWord2 := dwStatusWord2 OR 16#00000040; (* Bit 6: Severe Sensor Triad Fault *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 7.3: STATUS WORD 3: ACTUATOR & AUXILIARY SYNCHRONIZATION --- *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    lines.append("IF (rCastRoll_ActualSpeed_mpm >= 590.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0: At Speed *)")
    lines.append("IF bEdgeSlitters_DeployCmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1: Slitters Engaged *)")
    lines.append("IF bAirKnife_IsolationValve_Open THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2: Air Knife On *)")
    lines.append("IF bTurret_IndexStartCmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3: Turret Rotating *)")
    lines.append("IF bFlyingSpliceKnife_FireCmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4: Splice Knife Fired *)")
    lines.append("IF bSpliceSuccessful THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5: Splice Successful *)")
    lines.append("")

    lines.append("(* --- SECTION 7.4: STATUS WORD 4: ISO 13849-1 CATEGORY 4 PL e SAFETY DIAGNOSTICS --- *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("IF bSafetySystem_Healthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0: Safety Healthy *)")
    lines.append("IF bEmergencyStop_ChA AND bEmergencyStop_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1: E-Stop OK *)")
    lines.append("IF bSafetyCurtain_CastNip_ChA AND bSafetyCurtain_CastNip_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2: Curtain Clear *)")
    lines.append("IF bSafetyDoor_Winder_ChA AND bSafetyDoor_Winder_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3: Guard Closed *)")
    lines.append("IF bThermalCutout_DieLip_ChA AND bThermalCutout_DieLip_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4: Thermal Cutout OK *)")
    lines.append("IF bContactorEDM_Master_ChA AND bContactorEDM_Master_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Bit 5: EDM OK *)")
    lines.append("IF bSafety_InternalFaultLatch THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF; (* Bit 6: Discrepancy Fault *)")
    lines.append("")

    lines.append("(* --- SECTION 7.5: REAL-TIME CROSS-DIRECTION STATISTICAL PROCESS CONTROL (SPC) --- *)")
    lines.append("(* Explicit Arithmetic Mean Thickness Across 64 Traversing Profile Measurement Zones *)")
    terms_sum = " + ".join([f"rBetaGauge_ProfileZone_{i:02d}" for i in range(1, 65)])
    lines.append(f"rSPC_SumThickness := {terms_sum};")
    lines.append("rFilm_Thickness_Mean_um := rSPC_SumThickness / 64.0;")
    lines.append("")

    lines.append("(* Explicit Variance & Standard Deviation Summation Across 64 Zones *)")
    terms_var = " + ".join([f"((rBetaGauge_ProfileZone_{i:02d} - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_{i:02d} - rFilm_Thickness_Mean_um))" for i in range(1, 65)])
    lines.append(f"rSPC_SumSquaredDifference := {terms_var};")
    lines.append("rFilm_Thickness_StdDev_um := SQRT(rSPC_SumSquaredDifference / 63.0);")
    lines.append("IF (rFilm_Thickness_StdDev_um < 0.05) THEN")
    lines.append("    rFilm_Thickness_StdDev_um := 0.05; (* Statistical Minimum Noise Floor *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 2-Sigma and 3-Sigma Cross-Direction Uniformity Tolerances *)")
    lines.append("rFilm_Thickness_2Sigma_um := 2.0 * rFilm_Thickness_StdDev_um;")
    lines.append("rFilm_Thickness_3Sigma_um := 3.0 * rFilm_Thickness_StdDev_um;")
    lines.append("")

    lines.append("(* Statistical Process Capability Indices Cp & Cpk (USL = 51.5 um, LSL = 48.5 um) *)")
    lines.append("rFilm_Process_Cp := (rSPC_USL_um - rSPC_LSL_um) / (6.0 * rFilm_Thickness_StdDev_um);")
    lines.append("IF ((rSPC_USL_um - rFilm_Thickness_Mean_um) < (rFilm_Thickness_Mean_um - rSPC_LSL_um)) THEN")
    lines.append("    rFilm_Process_Cpk := (rSPC_USL_um - rFilm_Thickness_Mean_um) / (3.0 * rFilm_Thickness_StdDev_um);")
    lines.append("ELSE")
    lines.append("    rFilm_Process_Cpk := (rFilm_Thickness_Mean_um - rSPC_LSL_um) / (3.0 * rFilm_Thickness_StdDev_um);")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 7.6: CUMULATIVE LINE METRICS & ACTIVE WINDER ROLL DIAMETER --- *)")
    lines.append("IF (rCastRoll_ActualSpeed_mpm > 1.0) THEN")
    lines.append("    rFilm_TotalLineLinearLength_m := rFilm_TotalLineLinearLength_m + ((rCastRoll_ActualSpeed_mpm / 60.0) * rDeltaTime_Scan_s);")
    lines.append("END_IF;")
    lines.append("IF bSpliceSuccessful THEN")
    lines.append("    rFilm_TotalLineLinearLength_m := 0.0; (* Reset for New Core *)")
    lines.append("    rWinder_RollDiameter_mm       := 150.0; (* 6-inch Steel Core Baseline OD *)")
    lines.append("ELSE")
    lines.append("    (* Dynamic Geometric Roll Diameter: D = SQRT(D0^2 + (4 * L * t_film / pi)) *)")
    lines.append("    rWinder_RollDiameter_mm := SQRT((150.0 * 150.0) + ((4.0 * rFilm_TotalLineLinearLength_m * 1000.0 * (rFilm_Thickness_Mean_um * 0.001)) / 3.14159265));")
    lines.append("END_IF;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase8_telemetry()
    print(f"Generated Phase 8: {len(content):,} characters, {content.count(chr(10))+1} lines")
