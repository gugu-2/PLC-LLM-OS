# -*- coding: utf-8 -*-
"""
p7_alarms.py - Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms
with Deadband Hysteresis, Debounce Escalation, Bit Packing & Diagnostics
for FB_FoodBev_Dairy_SprayDryer_FluidizedBed_Agglomeration.
"""

def generate_p7_alarms() -> str:
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE ESCALATION              *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* Implements 28 industrial alarms across Priority 1 (Emergency/Trip), Priority 2 (Warning), and Priority 3 (Advisory):     *)")
    lines.append("(* Each alarm includes:                                                                                                     *)")
    lines.append("(*   1. Directional threshold comparison (HH, H, L, LL) with deadband hysteresis to prevent chatter                         *)")
    lines.append("(*   2. Deterministic on-delay debounce integration over cycle scan time Ts                                                 *)")
    lines.append("(*   3. ISA-18.2 4-state lifecycle: 1=NORMAL, 2=UNACK_ALARM, 3=ACK_ALARM, 4=RTN_UNACK                                      *)")
    lines.append("(*   4. Historical activation trip counting                                                                                 *)")
    lines.append("(*   5. Master alarm priority escalation to bAlarmTripActive and bAlarmWarningActive                                        *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("")

    # Alarm table definition
    # (id, tag, desc, var, trip_val, rec_val, is_high, debounce_ms, priority, unit)
    alarms = [
        (1, "ExhaustTemp_HH", "Chamber Exhaust Air Temperature High-High Critical Scorch Trip", "rVotedExhaustTemp_degC", 115.0, 108.0, True, 30.0, 1, "deg C"),
        (2, "ExhaustTemp_LL", "Chamber Exhaust Air Temperature Low-Low Moisture Condensation Risk Trip", "rVotedExhaustTemp_degC", 65.0, 70.0, False, 40.0, 1, "deg C"),
        (3, "ExhaustTemp_H", "Chamber Exhaust Air Temperature High Warning", "rVotedExhaustTemp_degC", 102.0, 98.0, True, 60.0, 2, "deg C"),
        (4, "ExhaustTemp_L", "Chamber Exhaust Air Temperature Low Warning", "rVotedExhaustTemp_degC", 75.0, 78.0, False, 60.0, 2, "deg C"),
        (5, "HomogPress_HH", "High-Pressure Homogenizer Stage 1 Pressure High-High Burst Trip", "rVotedHomogPress_bar", 280.0, 265.0, True, 20.0, 1, "bar"),
        (6, "HomogPress_LL", "High-Pressure Homogenizer Stage 1 Pressure Low-Low Emulsion Risk Trip", "rVotedHomogPress_bar", 140.0, 155.0, False, 30.0, 1, "bar"),
        (7, "HomogPress_H", "High-Pressure Homogenizer Stage 1 Pressure High Warning", "rVotedHomogPress_bar", 245.0, 235.0, True, 50.0, 2, "bar"),
        (8, "HomogPress_L", "High-Pressure Homogenizer Stage 1 Pressure Low Warning", "rVotedHomogPress_bar", 165.0, 175.0, False, 50.0, 2, "bar"),
        (9, "ChamberDraft_HH", "Chamber Static Draft High-High Loss of Vacuum / Positive Pressure Puff Trip", "rVotedChamberDraft_Pa", -10.0, -30.0, True, 25.0, 1, "Pa"),
        (10, "ChamberDraft_LL", "Chamber Static Draft Low-Low Deep Vacuum Implosion Hazard Trip", "rVotedChamberDraft_Pa", -350.0, -280.0, False, 25.0, 1, "Pa"),
        (11, "ChamberDraft_H", "Chamber Static Draft High Loss of Vacuum Warning", "rVotedChamberDraft_Pa", -40.0, -55.0, True, 60.0, 2, "Pa"),
        (12, "ChamberDraft_L", "Chamber Static Draft Low Excessive Vacuum Warning", "rVotedChamberDraft_Pa", -150.0, -130.0, False, 60.0, 2, "Pa"),
        (13, "ExhaustCO_HH", "Exhaust Duct Carbon Monoxide High-High Smoldering Powder Fire Trip", "rVotedExhaustCO_ppm", 25.0, 15.0, True, 20.0, 1, "ppm"),
        (14, "ExhaustCO_H", "Exhaust Duct Carbon Monoxide High Pre-Smolder Warning", "rVotedExhaustCO_ppm", 10.0, 6.0, True, 40.0, 2, "ppm"),
        (15, "FluidBedZ1_HH", "Fluid Bed Zone 1 Powder Temperature High-High Trip", "rFluidBedZ1Temp_degC", 118.0, 112.0, True, 40.0, 1, "deg C"),
        (16, "FluidBedZ1_L", "Fluid Bed Zone 1 Powder Temperature Low Warning", "rFluidBedZ1Temp_degC", 85.0, 90.0, False, 80.0, 2, "deg C"),
        (17, "FluidBedZ3_H", "Fluid Bed Zone 3 Chilled Conditioning Powder Temp High Caking Warning", "rFluidBedZ3Temp_degC", 32.0, 28.0, True, 80.0, 2, "deg C"),
        (18, "FluidBedDP_HH", "Fluid Bed Distributor Plate Differential Pressure High-High Blinding Trip", "rFluidBedDiffPress_Pa", 1800.0, 1600.0, True, 50.0, 1, "Pa"),
        (19, "FluidBedDP_LL", "Fluid Bed Distributor Plate Differential Low-Low Channeling / Loss of Bed Trip", "rFluidBedDiffPress_Pa", 300.0, 450.0, False, 50.0, 1, "Pa"),
        (20, "BaghouseDP_HH", "Sanitary Baghouse Tube Sheet Differential Pressure High-High Blinding Trip", "rBaghouseDiffPress_Pa", 2200.0, 1950.0, True, 50.0, 1, "Pa"),
        (21, "BaghouseDP_LL", "Sanitary Baghouse Tube Sheet Differential Low-Low Torn Bag Trip", "rBaghouseDiffPress_Pa", 250.0, 380.0, False, 40.0, 1, "Pa"),
        (22, "EmissionDust_H", "Exhaust Stack Dust Particulate Concentration High Warning", "rEmissionDust_mgNm3", 8.0, 4.5, True, 100.0, 2, "mg/Nm3"),
        (23, "BurnerFlame_LL", "Direct-Fired Gas Burner Flame Scanner Intensity Low-Low Flameout Trip", "rBurnerFlameSignal_pct", 25.0, 55.0, False, 15.0, 1, "%"),
        (24, "GasInletPress_LL", "Natural Gas Supply Header Pressure Low-Low Trip", "rBurnerGasInletPress_mbar", 75.0, 90.0, False, 30.0, 1, "mbar"),
        (25, "PowderMoisture_HH", "NIR Final Powder Moisture High-High Microbiological Risk Trip", "rPowderMoisture_pct", 4.80, 4.40, True, 60.0, 1, "%"),
        (26, "PowderMoisture_LL", "NIR Final Powder Moisture Low-Low Over-Drying Scorch Warning", "rPowderMoisture_pct", 3.20, 3.50, False, 80.0, 2, "%"),
        (27, "LecithinFlow_L", "Lecithin Continuous Spray Mass Flow Low Instantizing Warning", "rLecithinFlow_Lh", 12.0, 16.0, False, 80.0, 2, "L/h"),
        (28, "CIPConductivity_L", "CIP Caustic Wash Chemical Conductivity Low Inadequate Concentration Warning", "rCIPReturnConductivity_mScm", 45.0, 52.0, False, 150.0, 2, "mS/cm"),
    ]

    for alm in alarms:
        i, tag, desc, var, trip_val, rec_val, is_high, debounce_ms, priority, unit = alm
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM {i:02d}: [{tag}] - {desc} *)")
        lines.append(f"(* Priority: {priority} (1=Emergency/Trip, 2=Warning, 3=Advisory), Debounce: {debounce_ms:.1f} ms *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"aAlarm_Priority[{i}] := {priority};")
        lines.append(f"aAlarm_TripLimit[{i}] := {trip_val:.4f};")
        lines.append(f"aAlarm_Deadband[{i}] := {abs(trip_val - rec_val):.4f};")
        lines.append(f"aAlarm_DebounceLimit_s[{i}] := {debounce_ms / 1000.0:.4f};")
        lines.append("")

        if is_high:
            lines.append(f"(* High-Going Threshold Evaluation: Trip >= {trip_val:.2f} {unit}, Reset < {rec_val:.2f} {unit} *)")
            lines.append(f"IF ({var} >= {trip_val:.4f}) THEN")
            lines.append(f"    aAlarm_Timer_s[{i}] := aAlarm_Timer_s[{i}] + (rScanTime_ms / 1000.0);")
            lines.append(f"    IF aAlarm_Timer_s[{i}] >= aAlarm_DebounceLimit_s[{i}] THEN")
            lines.append(f"        aAlarm_Active[{i}] := TRUE;")
            lines.append(f"        IF (aAlarm_State[{i}] = 1 (* NORMAL *)) THEN")
            lines.append(f"            aAlarm_State[{i}] := 2; (* Transition to UNACK_ALARM *)")
            lines.append(f"            aAlarm_TripCount[{i}] := aAlarm_TripCount[{i}] + 1;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({var} < {rec_val:.4f}) THEN")
            lines.append(f"    aAlarm_Timer_s[{i}] := 0.0;")
            lines.append(f"    aAlarm_Active[{i}] := FALSE;")
            lines.append(f"    IF (aAlarm_State[{i}] = 3 (* ACK_ALARM *)) THEN")
            lines.append(f"        aAlarm_State[{i}] := 1; (* Return to NORMAL *)")
            lines.append(f"    ELSIF (aAlarm_State[{i}] = 2 (* UNACK_ALARM *)) THEN")
            lines.append(f"        aAlarm_State[{i}] := 4; (* Transition to RTN_UNACK *)")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
        else:
            lines.append(f"(* Low-Going Threshold Evaluation: Trip <= {trip_val:.2f} {unit}, Reset > {rec_val:.2f} {unit} *)")
            lines.append(f"IF ({var} <= {trip_val:.4f}) THEN")
            lines.append(f"    aAlarm_Timer_s[{i}] := aAlarm_Timer_s[{i}] + (rScanTime_ms / 1000.0);")
            lines.append(f"    IF aAlarm_Timer_s[{i}] >= aAlarm_DebounceLimit_s[{i}] THEN")
            lines.append(f"        aAlarm_Active[{i}] := TRUE;")
            lines.append(f"        IF (aAlarm_State[{i}] = 1 (* NORMAL *)) THEN")
            lines.append(f"            aAlarm_State[{i}] := 2; (* Transition to UNACK_ALARM *)")
            lines.append(f"            aAlarm_TripCount[{i}] := aAlarm_TripCount[{i}] + 1;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({var} > {rec_val:.4f}) THEN")
            lines.append(f"    aAlarm_Timer_s[{i}] := 0.0;")
            lines.append(f"    aAlarm_Active[{i}] := FALSE;")
            lines.append(f"    IF (aAlarm_State[{i}] = 3 (* ACK_ALARM *)) THEN")
            lines.append(f"        aAlarm_State[{i}] := 1; (* Return to NORMAL *)")
            lines.append(f"    ELSIF (aAlarm_State[{i}] = 2 (* UNACK_ALARM *)) THEN")
            lines.append(f"        aAlarm_State[{i}] := 4; (* Transition to RTN_UNACK *)")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")

        lines.append(f"(* Operator Acknowledge Handling *)")
        lines.append(f"IF bAckAlarm THEN")
        lines.append(f"    IF (aAlarm_State[{i}] = 2 (* UNACK_ALARM *)) THEN")
        lines.append(f"        aAlarm_State[{i}] := 3; (* Transition to ACK_ALARM *)")
        lines.append(f"    ELSIF (aAlarm_State[{i}] = 4 (* RTN_UNACK *)) THEN")
        lines.append(f"        aAlarm_State[{i}] := 1; (* Return to NORMAL *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF bResetAlarm AND (NOT aAlarm_Active[{i}]) THEN")
        lines.append(f"    aAlarm_State[{i}] := 1; (* Force reset to NORMAL if healthy *)")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* 6.2 MASTER ALARM PRIORITY ESCALATION & TRIP EVALUATION                                                                   *)")
    lines.append("(* Priority 1 Trip Alarms: 01, 02, 05, 06, 09, 10, 13, 15, 18, 19, 20, 21, 23, 24, 25                                        *)")
    lines.append("(* Priority 2 Warning Alarms: 03, 04, 07, 08, 11, 12, 14, 16, 17, 22, 26, 27, 28                                            *)")
    lines.append("(* ======================================================================================================================== *)")
    p1_alarms = [1, 2, 5, 6, 9, 10, 13, 15, 18, 19, 20, 21, 23, 24, 25]
    p1_cond = " OR ".join([f"(aAlarm_State[{a}] = 2) OR (aAlarm_State[{a}] = 3)" for a in p1_alarms])
    lines.append(f"IF {p1_cond} THEN")
    lines.append(f"    bAlarmTripActive := TRUE;")
    lines.append(f"ELSE")
    lines.append(f"    bAlarmTripActive := FALSE;")
    lines.append(f"END_IF;")
    lines.append("")

    p2_alarms = [3, 4, 7, 8, 11, 12, 14, 16, 17, 22, 26, 27, 28]
    p2_cond = " OR ".join([f"(aAlarm_State[{a}] = 2) OR (aAlarm_State[{a}] = 3)" for a in p2_alarms])
    lines.append(f"IF {p2_cond} THEN")
    lines.append(f"    bAlarmWarningActive := TRUE;")
    lines.append(f"ELSE")
    lines.append(f"    bAlarmWarningActive := FALSE;")
    lines.append(f"END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p7 = generate_p7_alarms()
    print(f"p7_alarms generated: {len(p7):,} characters")
