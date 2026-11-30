"""
scratch/waferclean/waferclean_p6_alarms.py
Generates Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix with Deadband Hysteresis & Debounce.
Covers 15 Exhaustive Process & Hardware Limit Alarms:
  1. Megasonic Reflected RF Power High-High (> 25.0 W)
  2. Megasonic Reflected RF Power High (> 15.0 W)
  3. Wafer Surface High-High Over-Temperature (> 75.0 deg C)
  4. Wafer Surface High Temperature Warning (> 68.0 deg C)
  5. DHF Acid Dispense Low-Low Starvation (< 800.0 ml/min)
  6. DHF Acid Dispense Low Warning (< 1000.0 ml/min)
  7. Exhaust Duct Volatile Ozone Gas High-High Leak (> 0.100 ppm)
  8. Exhaust Duct Volatile Ozone Gas High Warning (> 0.050 ppm)
  9. Chamber Sealed Static Pressure High-High (> 5.0 mbar)
  10. Chamber Exhaust Vacuum Starvation Low-Low (< -15.0 mbar)
  11. Mag-Lev Spindle Imbalance Radial Vibration High-High (> 15.0 um)
  12. Megasonic PZT Transducer Body Over-Temp High-High (> 60.0 deg C)
  13. Exhaust Plenum HF Acid Vapor High-High (> 1.5 ppm)
  14. Liquid Film Rupture Dry-Spot Risk
  15. TMR Sensor Triad Discrepancy Degradation
"""

def generate_phase6_alarms() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("(* Deadband hysteresis calculation (2.5% span) *)")
    lines.append("")
    
    alarm_defs = [
        ("RF_Reflected_HH", "rEstimated_ReflectedPower_Voted", "rLimit_RF_Reflected_HH", "HIGH", 0.625, "Critical RF Impedance Mismatch"),
        ("RF_Reflected_H", "rEstimated_ReflectedPower_Voted", "rLimit_RF_Reflected_H", "HIGH", 0.375, "High Reflected RF Warning"),
        ("WaferTemp_HH", "rEstimated_WaferTemp_Voted", "rLimit_WaferTemp_HH", "HIGH", 1.875, "Wafer Surface Thermal Runaway Trip"),
        ("WaferTemp_H", "rEstimated_WaferTemp_Voted", "rLimit_WaferTemp_H", "HIGH", 1.700, "Wafer Surface High Temperature Warning"),
        ("DHF_Flow_LL", "rEstimated_DHF_Flow_Voted", "rLimit_DHF_Flow_LL", "LOW", 20.0, "DHF Acid Starvation Low-Low Trip"),
        ("DHF_Flow_L", "rEstimated_DHF_Flow_Voted", "rLimit_DHF_Flow_L", "LOW", 25.0, "DHF Acid Low Flow Delivery Warning"),
        ("ExhaustOzone_HH", "rEstimated_ExhaustOzone_Voted", "rLimit_ExhaustOzone_HH", "HIGH", 0.0025, "Exhaust Ozone Toxic Leak High-High Trip"),
        ("ExhaustOzone_H", "rEstimated_ExhaustOzone_Voted", "rLimit_ExhaustOzone_H", "HIGH", 0.0012, "Exhaust Ozone Concentration High Warning"),
        ("ChamberPress_HH", "rEstimated_ChamberPress_Voted", "rLimit_ChamberPress_HH", "HIGH", 0.125, "Process Bowl Over-Pressure High-High Trip"),
        ("ChamberPress_LL", "rEstimated_ChamberPress_Voted", "rLimit_ChamberPress_LL", "LOW", 0.375, "Exhaust Scrubber Vacuum Deficit Low-Low Trip"),
        ("ChuckVibration_HH", "rChuck_RadialVibration_um", "rLimit_ChuckVibration_HH", "HIGH", 0.375, "Mag-Lev Spindle Imbalance Vibration High-High Trip"),
        ("PiezoTemp_HH", "rEstimated_PiezoTemp_Voted", "rLimit_PiezoTemp_HH", "HIGH", 1.500, "Megasonic PZT Crystal Over-Temperature Trip"),
        ("AcidVapor_HH", "rEstimated_AcidVapor_Voted", "1.50", "HIGH", 0.0375, "Exhaust Plenum HF Toxic Acid Vapor High-High Trip")
    ]
    
    for tag, var, lim, mode, db, desc in alarm_defs:
        lines.append(f"(* Alarm: {tag} — {desc} *)")
        if mode == "HIGH":
            lines.append(f"IF {var} >= {lim} THEN")
            lines.append(f"    bAlarmCondition_{tag} := TRUE;")
            lines.append(f"ELSIF {var} < ({lim} - {db:.4f}) THEN")
            lines.append(f"    bAlarmCondition_{tag} := FALSE;")
            lines.append(f"END_IF;")
        else: # LOW
            lines.append(f"IF {var} <= {lim} THEN")
            lines.append(f"    bAlarmCondition_{tag} := TRUE;")
            lines.append(f"ELSIF {var} > ({lim} + {db:.4f}) THEN")
            lines.append(f"    bAlarmCondition_{tag} := FALSE;")
            lines.append(f"END_IF;")
            
        lines.append(f"IF bAlarmCondition_{tag} THEN")
        lines.append(f"    tDebounce_{tag} := tDebounce_{tag} + tTaskScanTime;")
        lines.append(f"ELSE")
        lines.append(f"    IF tDebounce_{tag} > tTaskScanTime THEN")
        lines.append(f"        tDebounce_{tag} := tDebounce_{tag} - tTaskScanTime;")
        lines.append(f"    ELSE")
        lines.append(f"        tDebounce_{tag} := T#0S;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF tDebounce_{tag} >= tAlarmDebounceTime THEN")
        lines.append(f"    bAlarmLatched_{tag} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF bMasterReset AND (NOT bAlarmCondition_{tag}) THEN")
        lines.append(f"    bAlarmLatched_{tag} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    # Alarm 14: Liquid film rupture dry-spot risk
    lines.append("(* Alarm: FilmRupture_Risk — Boundary Layer Dewetting & Dry-Spot Hazard *)")
    lines.append("IF (ePackMLState = 10) AND (nSubPhase_Current >= 2) AND (nSubPhase_Current <= 7) AND (rEstimated_LiquidFilmThickness < 8.0) AND (rFiltered_ChuckSpeed > 1000.0) THEN")
    lines.append("    bAlarmCondition_FilmRupture_Risk := TRUE;")
    lines.append("ELSIF rEstimated_LiquidFilmThickness > 15.0 THEN")
    lines.append("    bAlarmCondition_FilmRupture_Risk := FALSE;")
    lines.append("END_IF;")
    lines.append("IF bAlarmCondition_FilmRupture_Risk THEN")
    lines.append("    tDebounce_FilmRupture_Risk := tDebounce_FilmRupture_Risk + tTaskScanTime;")
    lines.append("ELSE")
    lines.append("    tDebounce_FilmRupture_Risk := T#0S;")
    lines.append("END_IF;")
    lines.append("IF tDebounce_FilmRupture_Risk >= T#100MS THEN")
    lines.append("    bAlarmLatched_FilmRupture_Risk := TRUE;")
    lines.append("END_IF;")
    lines.append("IF bMasterReset AND (NOT bAlarmCondition_FilmRupture_Risk) THEN")
    lines.append("    bAlarmLatched_FilmRupture_Risk := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Alarm 15: General TMR sensor degradation
    lines.append("(* Alarm: Discrepancy_General — TMR Channel Discrepancy & Health Degradation *)")
    lines.append("bAlarmCondition_Discrepancy_General := (NOT bHealthy_Spindle_ChA) OR (NOT bHealthy_Spindle_ChB) OR (NOT bHealthy_Spindle_ChC) OR")
    lines.append("                                       (NOT bHealthy_WaferTemp_ChA) OR (NOT bHealthy_WaferTemp_ChB) OR (NOT bHealthy_WaferTemp_ChC) OR")
    lines.append("                                       (NOT bHealthy_RF_Fwd_ChA) OR (NOT bHealthy_RF_Fwd_ChB) OR (NOT bHealthy_RF_Fwd_ChC) OR")
    lines.append("                                       (NOT bHealthy_Ozone_ChA) OR (NOT bHealthy_Ozone_ChB) OR (NOT bHealthy_Ozone_ChC);")
    lines.append("IF bAlarmCondition_Discrepancy_General THEN")
    lines.append("    tDebounce_Discrepancy_General := tDebounce_Discrepancy_General + tTaskScanTime;")
    lines.append("ELSE")
    lines.append("    tDebounce_Discrepancy_General := T#0S;")
    lines.append("END_IF;")
    lines.append("IF tDebounce_Discrepancy_General >= T#500MS THEN")
    lines.append("    bAlarmLatched_Discrepancy_General := TRUE;")
    lines.append("END_IF;")
    lines.append("IF bMasterReset AND (NOT bAlarmCondition_Discrepancy_General) THEN")
    lines.append("    bAlarmLatched_Discrepancy_General := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Global Alarm Latched Summary & Severity Escalation *)")
    lines.append("IF bAlarmLatched_RF_Reflected_HH OR bAlarmLatched_WaferTemp_HH OR bAlarmLatched_DHF_Flow_LL OR")
    lines.append("   bAlarmLatched_ExhaustOzone_HH OR bAlarmLatched_ChamberPress_HH OR bAlarmLatched_ChuckVibration_HH OR")
    lines.append("   bAlarmLatched_PiezoTemp_HH OR bAlarmLatched_AcidVapor_HH THEN")
    lines.append("    bGeneralFaultLatch := TRUE;")
    lines.append("    IF ePackMLState = 10 THEN")
    lines.append("        ePackMLState := 15; (* Immediate Abort *)")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase6_alarms()
    print(f"Generated Phase 6 length: {len(code):,} chars, {len(code.splitlines()):,} lines")
