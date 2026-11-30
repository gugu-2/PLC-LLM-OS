#!/usr/bin/env python3
"""
scratch/walking_beam/beam_p6_alarms.py
Generates Phase 6 ST: ANSI/ISA-18.2 Multi-Tier Process Alarm Management System
with Deadband Hysteresis, Debounce Filtering, Priority Escalation & Master Trip Latches.
16 Process & Quality Alarms across 4 Functional Tiers (Emergency, High, Medium, Low).
"""

def generate_phase6_alarms() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)")
    lines.append("(* 16 MULTI-TIER PROCESS ALARMS, DEBOUNCE TIMERS, HYSTERESIS DEADBAND, & MASTER TRIP PROPAGATION         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    def make_alarm_pair(tag, title, var, unit, hh_val, h_val, deadband_val, hh_time, h_time, priority, desc):
        b = []
        b.append("(* ---------------------------------------------------------------------------------------------------- *)")
        b.append(f"(* ALARM: {title.upper()} ({unit}) — PRIORITY: {priority.upper()} *)")
        b.append(f"(* {desc} *)")
        b.append(f"(* HH Trip: {hh_val} {unit} | H Warning: {h_val} {unit} | Deadband: {deadband_val} {unit} *)")
        b.append("(* ---------------------------------------------------------------------------------------------------- *)")
        # HH
        b.append(f"IF {var} >= {hh_val} THEN")
        b.append(f"    tAlarm_{tag}_HH_Timer := tAlarm_{tag}_HH_Timer + fCycleTime_s;")
        b.append(f"    IF tAlarm_{tag}_HH_Timer >= {hh_time} THEN")
        b.append(f"        bAlarm_{tag}_HH_Active := TRUE;")
        b.append(f"        bStatus_GeneralFault := TRUE;")
        b.append(f"    END_IF;")
        b.append(f"ELSIF {var} <= ({hh_val} - {deadband_val}) THEN")
        b.append(f"    tAlarm_{tag}_HH_Timer := 0.0;")
        b.append(f"    IF bProcess_FaultResetCmd THEN")
        b.append(f"        bAlarm_{tag}_HH_Active := FALSE;")
        b.append(f"    END_IF;")
        b.append(f"ELSE")
        b.append(f"    tAlarm_{tag}_HH_Timer := 0.0;")
        b.append(f"END_IF;")
        b.append("")
        # H
        b.append(f"IF {var} >= {h_val} THEN")
        b.append(f"    tAlarm_{tag}_H_Timer := tAlarm_{tag}_H_Timer + fCycleTime_s;")
        b.append(f"    IF tAlarm_{tag}_H_Timer >= {h_time} THEN")
        b.append(f"        bAlarm_{tag}_H_Active := TRUE;")
        b.append(f"    END_IF;")
        b.append(f"ELSIF {var} <= ({h_val} - {deadband_val}) THEN")
        b.append(f"    tAlarm_{tag}_H_Timer := 0.0;")
        b.append(f"    IF bProcess_FaultResetCmd THEN")
        b.append(f"        bAlarm_{tag}_H_Active := FALSE;")
        b.append(f"    END_IF;")
        b.append(f"ELSE")
        b.append(f"    tAlarm_{tag}_H_Timer := 0.0;")
        b.append(f"END_IF;")
        b.append("")
        return "\n".join(b)

    def make_low_alarm_pair(tag, title, var, unit, ll_val, l_val, deadband_val, ll_time, l_time, priority, desc):
        b = []
        b.append("(* ---------------------------------------------------------------------------------------------------- *)")
        b.append(f"(* ALARM: {title.upper()} ({unit}) — PRIORITY: {priority.upper()} *)")
        b.append(f"(* {desc} *)")
        b.append(f"(* LL Trip: {ll_val} {unit} | L Warning: {l_val} {unit} | Deadband: {deadband_val} {unit} *)")
        b.append("(* ---------------------------------------------------------------------------------------------------- *)")
        # LL
        b.append(f"IF {var} <= {ll_val} THEN")
        b.append(f"    tAlarm_{tag}_LL_Timer := tAlarm_{tag}_LL_Timer + fCycleTime_s;")
        b.append(f"    IF tAlarm_{tag}_LL_Timer >= {ll_time} THEN")
        b.append(f"        bAlarm_{tag}_LL_Active := TRUE;")
        b.append(f"        bStatus_GeneralFault := TRUE;")
        b.append(f"    END_IF;")
        b.append(f"ELSIF {var} >= ({ll_val} + {deadband_val}) THEN")
        b.append(f"    tAlarm_{tag}_LL_Timer := 0.0;")
        b.append(f"    IF bProcess_FaultResetCmd THEN")
        b.append(f"        bAlarm_{tag}_LL_Active := FALSE;")
        b.append(f"    END_IF;")
        b.append(f"ELSE")
        b.append(f"    tAlarm_{tag}_LL_Timer := 0.0;")
        b.append(f"END_IF;")
        b.append("")
        # L
        b.append(f"IF {var} <= {l_val} THEN")
        b.append(f"    tAlarm_{tag}_L_Timer := tAlarm_{tag}_L_Timer + fCycleTime_s;")
        b.append(f"    IF tAlarm_{tag}_L_Timer >= {l_time} THEN")
        b.append(f"        bAlarm_{tag}_L_Active := TRUE;")
        b.append(f"    END_IF;")
        b.append(f"ELSIF {var} >= ({l_val} + {deadband_val}) THEN")
        b.append(f"    tAlarm_{tag}_L_Timer := 0.0;")
        b.append(f"    IF bProcess_FaultResetCmd THEN")
        b.append(f"        bAlarm_{tag}_L_Active := FALSE;")
        b.append(f"    END_IF;")
        b.append(f"ELSE")
        b.append(f"    tAlarm_{tag}_L_Timer := 0.0;")
        b.append(f"END_IF;")
        b.append("")
        return "\n".join(b)

    # 1. Zone 1 Roof Over-Temp
    lines.append(make_alarm_pair(
        "Zone1_RoofTemp", "Zone 1 Roof Refractory Over-Temperature",
        "fStatus_Zone1_Temp_degC", "[deg C]", "980.0", "920.0", "15.0", "0.200", "1.000",
        "High", "Protects charge recovery zone refractory and recuperator intake from extreme thermal excursion"
    ))

    # 2. Zone 2 Roof Over-Temp
    lines.append(make_alarm_pair(
        "Zone2_RoofTemp", "Zone 2 Roof Refractory Over-Temperature",
        "fStatus_Zone2_Temp_degC", "[deg C]", "1180.0", "1120.0", "15.0", "0.200", "1.000",
        "High", "Protects pre-heat zone ceramic fiber module lining from excessive temperature delamination"
    ))

    # 3. Zone 3 Roof Over-Temp
    lines.append(make_alarm_pair(
        "Zone3_RoofTemp", "Zone 3 Roof Refractory Over-Temperature",
        "fStatus_Zone3_Temp_degC", "[deg C]", "1320.0", "1280.0", "15.0", "0.200", "1.000",
        "Critical Emergency", "Prevents burner block spalling and alumina-silicate refractory melting in main heating zone"
    ))

    # 4. Zone 4 Roof Over-Temp
    lines.append(make_alarm_pair(
        "RoofOverTemp", "Zone 4 Roof Refractory Over-Temperature",
        "fStatus_Zone4_Temp_degC", "[deg C]", "fLimit_RoofOverTemp_HH_degC", "fLimit_RoofOverTemp_H_degC", "fLimit_RoofTemp_Deadband_degC",
        "0.200", "1.000", "Critical Emergency", "Soaking zone roof refractory over-temperature safety shutdown interlock"
    ))

    # 5. Natural Gas Header Low Pressure
    lines.append(make_low_alarm_pair(
        "GasPres", "Natural Gas Supply Header Pressure Deficit",
        "fTMR_GasPres_Voted_mbar", "[mbar]", "fLimit_GasPres_LL_mbar", "fLimit_GasPres_L_mbar", "fLimit_GasPres_Deadband_mbar",
        "0.050", "0.300", "Critical Emergency", "Fuel starvation leading to unstable flame propagation and burner flashback"
    ))

    # 6. Combustion Air Differential Low Pressure
    lines.append(make_low_alarm_pair(
        "AirDiff", "Combustion Air Blower Differential Pressure Loss",
        "fTMR_AirDiff_Voted_mbar", "[mbar]", "fLimit_AirDiff_LL_mbar", "fLimit_AirDiff_L_mbar", "fLimit_AirDiff_Deadband_mbar",
        "0.100", "0.500", "Critical Emergency", "Loss of combustion air causes unburned fuel accumulation and explosive hazard"
    ))

    # 7. Flue Gas Combustibles CO High
    lines.append(make_alarm_pair(
        "CO", "Flue Gas Unburned Combustibles CO Concentration",
        "fFeedback_CombustiblesCO_ppm", "[ppm]", "fLimit_CO_HH_ppm", "fLimit_CO_H_ppm", "fLimit_CO_Deadband_ppm",
        "0.500", "2.000", "High", "Indicates sub-stoichiometric incomplete combustion or burner misfire"
    ))

    # 8. Hydraulic Walking Beam Skew Tilt Deflection
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* ALARM: HYDRAULIC WALKING BEAM SKEW TILT DEFLECTION (mm) — PRIORITY: CRITICAL EMERGENCY              *)")
    lines.append("(* Differential tilt between dual lift cylinders; prevents mechanical binding and hearth damage        *)")
    lines.append("(* HH Trip: 3.00 mm | H Warning: 1.50 mm | Deadband: 0.20 mm                                            *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF ABS(fSkewError_mm) >= fLimit_BeamSkew_HH_mm THEN")
    lines.append("    tAlarm_BeamSkew_HH_Timer := tAlarm_BeamSkew_HH_Timer + fCycleTime_s;")
    lines.append("    IF tAlarm_BeamSkew_HH_Timer >= 0.050 THEN")
    lines.append("        bAlarm_BeamSkew_HH_Active := TRUE;")
    lines.append("        bStatus_GeneralFault := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSIF ABS(fSkewError_mm) <= (fLimit_BeamSkew_HH_mm - fLimit_BeamSkew_Deadband_mm) THEN")
    lines.append("    tAlarm_BeamSkew_HH_Timer := 0.0;")
    lines.append("    IF bProcess_FaultResetCmd THEN bAlarm_BeamSkew_HH_Active := FALSE; END_IF;")
    lines.append("ELSE")
    lines.append("    tAlarm_BeamSkew_HH_Timer := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF ABS(fSkewError_mm) >= fLimit_BeamSkew_H_mm THEN")
    lines.append("    tAlarm_BeamSkew_H_Timer := tAlarm_BeamSkew_H_Timer + fCycleTime_s;")
    lines.append("    IF tAlarm_BeamSkew_H_Timer >= 0.200 THEN")
    lines.append("        bAlarm_BeamSkew_H_Active := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSIF ABS(fSkewError_mm) <= (fLimit_BeamSkew_H_mm - fLimit_BeamSkew_Deadband_mm) THEN")
    lines.append("    tAlarm_BeamSkew_H_Timer := 0.0;")
    lines.append("    IF bProcess_FaultResetCmd THEN bAlarm_BeamSkew_H_Active := FALSE; END_IF;")
    lines.append("ELSE")
    lines.append("    tAlarm_BeamSkew_H_Timer := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # 9. Billet Discharge Cold Core Quality Limit
    lines.append(make_low_alarm_pair(
        "DischargeCore", "Metallurgical Billet Discharge Centerline Core Temperature",
        "fStatus_DischargeCoreEstimate_degC", "[deg C]", "fLimit_DischargeCore_LL_degC", "fLimit_DischargeCore_L_degC", "fLimit_DischargeCore_Deadband_degC",
        "0.500", "1.000", "High Quality", "Prevents roll breakage and dimensional defects in roughing mill due to cold steel core"
    ))

    # 10. Flue Gas Residual Oxygen Deficit
    lines.append(make_low_alarm_pair(
        "FlueO2_Deficit", "Flue Gas Residual Oxygen Deficit",
        "fTMR_FlueO2_Voted_Pct", "[%]", "0.80", "1.20", "0.20",
        "1.000", "3.000", "Medium", "Oxygen deficiency causes excessive carbon monoxide formation and energy inefficiency"
    ))

    # 11. Metallic Recuperator Entry Over-Temperature
    lines.append(make_alarm_pair(
        "Recup_Temp", "Metallic Recuperator Flue Gas Entry Over-Temperature",
        "fFeedback_FlueGasTemp_RecupIn_degC", "[deg C]", "890.0", "840.0", "15.0", "0.500", "2.000",
        "High Equipment", "Protects stainless steel recuperator heat exchange tubes from creep and thermal rupture"
    ))

    # 12. Hydraulic HPU Oil Over-Temperature
    lines.append(make_alarm_pair(
        "HPU_OilTemp", "Hydraulic Power Unit Bulk Oil Over-Temperature",
        "fFeedback_HydHPU_OilTemp_degC", "[deg C]", "65.0", "55.0", "3.0", "1.000", "3.000",
        "Medium", "High oil temperature degrades viscosity and accelerates hydraulic seal failure"
    ))

    # 13. Furnace Skid-Pipe Cooling Water Flow Loss
    lines.append(make_low_alarm_pair(
        "CoolingWaterFlow", "Skid-Pipe & Door Frame Cooling Water Flow Loss",
        "fFeedback_CoolingWaterFlow_m3h", "[m3/h]", "180.0", "240.0", "10.0",
        "0.200", "1.000", "Critical Emergency", "Prevents structural collapse and steam explosion of walking beam support pipes"
    ))

    # 14. Skid-Mark Localized Cold Spot Delta-T
    lines.append(make_alarm_pair(
        "SkidColdSpot", "Localized Skid-Mark Cold Spot Thermal Gradient",
        "fStatus_SkidMarkColdSpotDelta_degC", "[deg C]", "45.0", "25.0", "4.0", "1.000", "3.000",
        "Medium Quality", "Prevents rolling chatter and metallurgical hardness bands across billet width"
    ))

    # 15. Furnace Chamber Static Draft Pressure High
    lines.append(make_alarm_pair(
        "ChamberDraft", "Furnace Chamber Positive Static Pressure Flare-Out",
        "fFeedback_ChamberDraftPress_mbar", "[mbar]", "0.300", "0.150", "0.020", "0.500", "2.000",
        "High Environmental", "Positive furnace pressure causes hot gas sting-out through doors and mechanical seals"
    ))

    # 16. Billet Core-to-Surface High Thermal Gradient
    lines.append(make_alarm_pair(
        "CoreSurfaceGrad", "Billet Core-to-Surface Thermal Non-Uniformity",
        "fStatus_BilletCoreToSurfaceGradient_degC", "[deg C]", "35.0", "20.0", "3.0", "1.000", "3.000",
        "Medium Quality", "Ensures billet cross-section is thermally homogenized prior to mill breakdown"
    ))

    # Master Trip Escalation to Safety Interlocks
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* ANSI/ISA-18.2 PRIORITY ESCALATION & EMERGENCY TRIP PROPAGATION                                      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF bAlarm_RoofOverTemp_HH_Active OR bAlarm_GasPres_LL_Active OR bAlarm_AirDiff_LL_Active OR")
    lines.append("   bAlarm_CO_HH_Active OR bAlarm_BeamSkew_HH_Active OR bAlarm_CoolingWaterFlow_LL_Active THEN")
    lines.append("    bStatus_GeneralFault := TRUE;")
    lines.append("    (* Emergency Trip Action: Fast Double Block and Bleed Gas Shutoff (< 100 ms) *)")
    lines.append("    bActuator_SafetyShutoffValve1 := FALSE;")
    lines.append("    bActuator_SafetyShutoffValve2 := FALSE;")
    lines.append("    bActuator_SafetyVentValve := TRUE;")
    lines.append("    bStatus_GasSafetyShutoffTripped := TRUE;")
    lines.append("    (* Immediate Hydraulic Motion Halt *)")
    lines.append("    fActuator_HydLiftLeft_Cmd_Pct := 0.0;")
    lines.append("    fActuator_HydLiftRight_Cmd_Pct := 0.0;")
    lines.append("    fActuator_HydTraverse_Cmd_Pct := 0.0;")
    lines.append("    ePackMLState := 14; (* Escalate PackML to ABORTING *)")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase6_alarms()
    print(f"Generated P6 Alarms: {len(txt):,} characters, {len(txt.splitlines())} lines.")
