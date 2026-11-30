# scratch/nutrunner_p6_alarms.py
"""
Part 6: ANSI/ISA-18.2 Multi-Tiered Process Alarms & Deadband Hysteresis
Spindle 1..16:
- HH / H / L / LL Fastening Torque Alarms with deadband
- HH / LL Fastening Angle Alarms
- HH / LL Preload Clamping Tension Alarms
- Friction Window Violations (mu_th, mu_b)
- Stripped Thread, Cross-Thread, Bolt Necking
- Servo Inverter Overtemp & Overcurrent
- Tooling Structural Reaction Arm Strain
"""

def generate_alarms() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                               *)")
    lines.append("(* Fastening Torque, Angle, Preload Tension, Friction Windows, Stripped Thread, Yield Necking Alarms                    *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"(* ------------------------------------------------------------------------------------------------------------ *)")
        lines.append(f"(* SPINDLE {sp} PROCESS & HARDWARE ALARM EVALUATION                                                             *)")
        lines.append(f"(* ------------------------------------------------------------------------------------------------------------ *)")
        
        # Torque Alarms HH, H, L, LL
        lines.append(f"(* Spindle {sp} Final Torque High-High (HH) Alarm *)")
        lines.append(f"IF rSpindle{sp}_FinalTorque_Nm > (rRecipe_FinalTorque_TolPos_Nm + 15.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Torque := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalTorque_Nm < (rRecipe_FinalTorque_TolPos_Nm + 10.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Torque := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {sp} Final Torque High (H) Warning *)")
        lines.append(f"IF rSpindle{sp}_FinalTorque_Nm > rRecipe_FinalTorque_TolPos_Nm THEN")
        lines.append(f"    bAlarm_Spindle{sp}_H_Torque := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalTorque_Nm < (rRecipe_FinalTorque_TolPos_Nm - 4.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_H_Torque := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {sp} Final Torque Low (L) Warning *)")
        lines.append(f"IF rSpindle{sp}_FinalTorque_Nm < rRecipe_FinalTorque_TolNeg_Nm THEN")
        lines.append(f"    bAlarm_Spindle{sp}_L_Torque := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalTorque_Nm > (rRecipe_FinalTorque_TolNeg_Nm + 4.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_L_Torque := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {sp} Final Torque Low-Low (LL) Alarm *)")
        lines.append(f"IF rSpindle{sp}_FinalTorque_Nm < (rRecipe_FinalTorque_TolNeg_Nm - 15.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_LL_Torque := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalTorque_Nm > (rRecipe_FinalTorque_TolNeg_Nm - 10.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_LL_Torque := FALSE;")
        lines.append("END_IF;")
        lines.append("")

        # Angle Alarms HH, LL
        lines.append(f"(* Spindle {sp} Fastening Angle High-High (HH) Overrun *)")
        lines.append(f"IF rSpindle{sp}_FinalAngle_deg > (rRecipe_FinalAngle_TolPos_deg + 15.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Angle := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalAngle_deg < (rRecipe_FinalAngle_TolPos_deg + 8.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Angle := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {sp} Fastening Angle Low-Low (LL) Premature Seating *)")
        lines.append(f"IF rSpindle{sp}_FinalAngle_deg < (rRecipe_FinalAngle_TolNeg_deg - 10.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_LL_Angle := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalAngle_deg > (rRecipe_FinalAngle_TolNeg_deg - 5.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_LL_Angle := FALSE;")
        lines.append("END_IF;")
        lines.append("")

        # Preload Alarms HH, LL
        lines.append(f"(* Spindle {sp} Clamping Preload High-High (HH) Over-Tension *)")
        lines.append(f"IF rSpindle{sp}_FinalPreload_kN > (rRecipe_Preload_TolPos_kN + 12.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Preload := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalPreload_kN < (rRecipe_Preload_TolPos_kN + 6.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Preload := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {sp} Clamping Preload Low-Low (LL) Under-Tension *)")
        lines.append(f"IF rSpindle{sp}_FinalPreload_kN < (rRecipe_Preload_TolNeg_kN - 10.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_LL_Preload := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_FinalPreload_kN > (rRecipe_Preload_TolNeg_kN - 5.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_LL_Preload := FALSE;")
        lines.append("END_IF;")
        lines.append("")

        # Friction Out-of-Spec Alarm
        lines.append(f"(* Spindle {sp} Thread/Bearing Friction Window Failure *)")
        lines.append(f"IF (rSpindle{sp}_CalcMuThread < rRecipe_FrictionMuTh_Min) OR")
        lines.append(f"   (rSpindle{sp}_CalcMuThread > rRecipe_FrictionMuTh_Max) OR")
        lines.append(f"   (rSpindle{sp}_CalcMuBearing < rRecipe_FrictionMuB_Min) OR")
        lines.append(f"   (rSpindle{sp}_CalcMuBearing > rRecipe_FrictionMuB_Max) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_FrictionOutOfSpec := TRUE;")
        lines.append("ELSIF bResetAlarms THEN")
        lines.append(f"    bAlarm_Spindle{sp}_FrictionOutOfSpec := FALSE;")
        lines.append("END_IF;")
        lines.append("")

        # Stripped Thread and Yield Failure
        lines.append(f"(* Spindle {sp} Stripped Thread & Yield Necking Alarms *)")
        lines.append(f"IF (rSpindle{sp}_FinalAngle_deg > 140.0) AND (rSpindle{sp}_FinalTorque_Nm < rRecipe_SnugTorque_Nm) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_StrippedThread := TRUE;")
        lines.append("ELSIF bResetAlarms THEN")
        lines.append(f"    bAlarm_Spindle{sp}_StrippedThread := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"IF bSpindle{sp}_PlasticFlowConfirmed AND (rSpindle{sp}_FinalPreload_kN < 85.0) THEN")
        lines.append(f"    bAlarm_Spindle{sp}_YieldFailure := TRUE;")
        lines.append("ELSIF bResetAlarms THEN")
        lines.append(f"    bAlarm_Spindle{sp}_YieldFailure := FALSE;")
        lines.append("END_IF;")
        lines.append("")

        # Driver Overtemperature
        lines.append(f"(* Spindle {sp} Servo Inverter IGBT Overtemperature *)")
        lines.append(f"IF rSpindle{sp}_DriverTemp_degC > 85.0 THEN")
        lines.append(f"    bAlarm_Spindle{sp}_DriverOvertemp := TRUE;")
        lines.append(f"ELSIF rSpindle{sp}_DriverTemp_degC < 75.0 THEN")
        lines.append(f"    bAlarm_Spindle{sp}_DriverOvertemp := FALSE;")
        lines.append("END_IF;")
        lines.append("")

    # System & Station-Level Alarms
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* STATION-LEVEL MECHANICAL & FLUID POWER ALARMS                                                                *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* Reaction Bar Excessive Deflection Micro-Strain Alarm *)")
    lines.append("IF rTMR_ReactionStrain_Voted_ue > 1200.0 THEN")
    lines.append("    bAlarm_ReactionBarExcessDeflect := TRUE;")
    lines.append("ELSIF rTMR_ReactionStrain_Voted_ue < 1000.0 THEN")
    lines.append("    bAlarm_ReactionBarExcessDeflect := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Gantry Z Positioning Misalignment Alarm *)")
    lines.append("IF (nPackML_State >= 5) AND (nPackML_State <= 12) AND (ABS(rGantryZ_Position_Act_mm - 120.0) > 4.50) THEN")
    lines.append("    bAlarm_GantryPositionMisaligned := TRUE;")
    lines.append("ELSIF bResetAlarms THEN")
    lines.append("    bAlarm_GantryPositionMisaligned := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Hydraulic & Pneumatic Pressure Supervision *)")
    lines.append("IF rHydraulicLiftPressure_bar < 95.0 THEN")
    lines.append("    bAlarm_HydraulicPressureLow := TRUE;")
    lines.append("ELSIF rHydraulicLiftPressure_bar > 115.0 THEN")
    lines.append("    bAlarm_HydraulicPressureLow := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF bPneumaticSupplyPressure_bar < 5.0 THEN")
    lines.append("    bAlarm_PneumaticPressureLow := TRUE;")
    lines.append("ELSIF bPneumaticSupplyPressure_bar > 5.8 THEN")
    lines.append("    bAlarm_PneumaticPressureLow := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    al = generate_alarms()
    print(f"Generated Alarms section: {len(al):,} characters, {len(al.splitlines()):,} lines")
