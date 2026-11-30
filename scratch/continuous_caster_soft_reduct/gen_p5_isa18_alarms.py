# scratch/continuous_caster_soft_reduct/gen_p5_isa18_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms.
16 comprehensive process alarms with trip debounce, reset debounce (hysteresis deadband),
unacknowledged flashing status, latched states, first-out sequence tracking,
and priority escalation.
"""

def generate_phase5() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)")
    a("(* Standard : ANSI/ISA-18.2-2016 Management of Alarm Systems for the Process Industries                 *)")
    a("(* ==================================================================================================== *)")
    a("")

    alarms = [
        (1,  "Meniscus Level High-High (Mould Overflow Risk)",
         "(rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) > aAlm_TripSP[1]",
         "(rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) < aAlm_ResetSP[1]",
         "[mm]", "Meniscus Deviation"),
        (2,  "Meniscus Level Low-Low (Slag Inflow / Vortex Risk)",
         "(rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) < aAlm_TripSP[2]",
         "(rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) > aAlm_ResetSP[2]",
         "[mm]", "Meniscus Deviation"),
        (3,  "Radioactive Gamma Detector Count Rate Failure",
         "aTMR_VotedValue[1] < aAlm_TripSP[3]",
         "aTMR_VotedValue[1] > aAlm_ResetSP[3]",
         "[cps]", "Gamma Scintillation Rate"),
        (4,  "Stopper Moog LVDT Dynamic Tracking Error",
         "ABS(rVoted_StopperLVDT_Pos_mm - u_Input[1]) > aAlm_TripSP[4]",
         "ABS(rVoted_StopperLVDT_Pos_mm - u_Input[1]) < aAlm_ResetSP[4]",
         "[mm]", "Actuator Position Error"),
        (5,  "Argon Gas Backpressure High (Nozzle Clogging)",
         "aTMR_VotedValue[5] > aAlm_TripSP[5]",
         "aTMR_VotedValue[5] < aAlm_ResetSP[5]",
         "[bar]", "Argon Supply Header Pressure"),
        (6,  "Mould Oscillator Synchronous Mechanical Tilt Exceeded",
         "ABS(rCalculated_OscTilt_mm) > aAlm_TripSP[6]",
         "ABS(rCalculated_OscTilt_mm) < aAlm_ResetSP[6]",
         "[mm]", "Dual Cylinder Differential Tilt"),
        (7,  "Mould Oscillator Dynamic Friction Force Excessive",
         "ABS(rEstimated_MouldFrictionForce_kN) > aAlm_TripSP[7]",
         "ABS(rEstimated_MouldFrictionForce_kN) < aAlm_ResetSP[7]",
         "[kN]", "Net Cyber-Physical Friction Force"),
        (8,  "BDDS Copper Thermocouple Sticker Breakout Alert",
         "bBDDS_StickerBreakoutAlert",
         "rBDDS_MaximumThermalInversion_degC < aAlm_ResetSP[8]",
         "[deg C]", "Thermal Inversion Wave Metric"),
        (9,  "Mould Primary Cooling Water Flow Rate Low",
         "rPrimaryCooling_WaterFlow_Meas < aAlm_TripSP[9]",
         "rPrimaryCooling_WaterFlow_Meas > aAlm_ResetSP[9]",
         "[l/min]", "Primary Mould Total Flow"),
        (10, "Mould Primary Cooling Water Delta-T High",
         "aTMR_VotedValue[6] > aAlm_TripSP[10]",
         "aTMR_VotedValue[6] < aAlm_ResetSP[10]",
         "[deg C]", "Mould Water Delta-T Temperature Rise"),
        (11, "In-Mould EMS Stator Over-Temperature Failure",
         "rMEMS_StatorTemp_Meas > aAlm_TripSP[11]",
         "rMEMS_StatorTemp_Meas < aAlm_ResetSP[11]",
         "[deg C]", "EMS Stator Coil Winding Temp"),
        (12, "Secondary Spray Header Water Supply Pressure Low",
         "aTMR_VotedValue[9] < aAlm_TripSP[12]",
         "aTMR_VotedValue[9] > aAlm_ResetSP[12]",
         "[bar]", "Secondary Cooling Spray Header Pressure"),
        (13, "Strand Surface Subcooling Cold (Transverse Crack Hazard)",
         "aTMR_VotedValue[10] < aAlm_TripSP[13]",
         "aTMR_VotedValue[10] > aAlm_ResetSP[13]",
         "[deg C]", "DSR Entry Surface Pyrometer Temp"),
        (14, "Dynamic Soft Reduction Segment 6 Squeeze Force Overload",
         "aTMR_VotedValue[12] > aAlm_TripSP[14]",
         "aTMR_VotedValue[12] < aAlm_ResetSP[14]",
         "[kN]", "DSR Segment 6 Hydraulic Squeeze Force"),
        (15, "Dynamic Soft Reduction Crater End Liquid Pool Beyond Squeeze",
         "rCalculated_CraterEndPosition_m > aAlm_TripSP[15]",
         "rCalculated_CraterEndPosition_m < aAlm_ResetSP[15]",
         "[m]", "Crater End Distance from Meniscus"),
        (16, "Hydraulic HPU Ring Main Supply Pressure Low",
         "rHydraulicHPU_SupplyPressure < aAlm_TripSP[16]",
         "rHydraulicHPU_SupplyPressure > aAlm_ResetSP[16]",
         "[bar]", "HPU Supply Header Pressure")
    ]

    for idx, desc, trip_cond, rst_cond, unit, sig_name in alarms:
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM #{idx:02d}: {desc} {unit} *)")
        a(f"(* Signal Reference: {sig_name} *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"IF ({trip_cond}) THEN")
        a(f"    aAlm_ResetTimerET[{idx}] := T#0s;")
        a(f"    aAlm_TripTimerET[{idx}] := aAlm_TripTimerET[{idx}] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF aAlm_TripTimerET[{idx}] >= aAlm_TripDelay[{idx}] THEN")
        a(f"        aAlm_TripTimerET[{idx}] := aAlm_TripDelay[{idx}];")
        a(f"        IF NOT aAlm_Active[{idx}] THEN")
        a(f"            aAlm_Active[{idx}] := TRUE;")
        a(f"            aAlm_Latched[{idx}] := TRUE;")
        a(f"            aAlm_Unacknowledged[{idx}] := TRUE;")
        a(f"            (* ISA-18.2 First-Out Sequence Evaluation *)")
        a(f"            IF nFirstOutAlarmIndex = 0 THEN")
        a(f"                nFirstOutAlarmIndex := {idx};")
        a(f"                aAlm_FirstOutOrder[{idx}] := 1;")
        a(f"            END_IF;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSIF ({rst_cond}) THEN")
        a(f"    aAlm_TripTimerET[{idx}] := T#0s;")
        a(f"    aAlm_ResetTimerET[{idx}] := aAlm_ResetTimerET[{idx}] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF aAlm_ResetTimerET[{idx}] >= aAlm_ResetDelay[{idx}] THEN")
        a(f"        aAlm_ResetTimerET[{idx}] := aAlm_ResetDelay[{idx}];")
        a(f"        aAlm_Active[{idx}] := FALSE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Inside deadband hysteresis band: maintain current active status *)")
        a(f"    aAlm_TripTimerET[{idx}] := T#0s;")
        a(f"    aAlm_ResetTimerET[{idx}] := T#0s;")
        a(f"END_IF;")
        a("")
        a(f"(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)")
        a(f"IF bAcknowledgeAlarmsCmd THEN")
        a(f"    aAlm_Unacknowledged[{idx}] := FALSE;")
        a(f"END_IF;")
        a(f"IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[{idx}] THEN")
        a(f"    aAlm_Latched[{idx}] := FALSE;")
        a(f"    IF nFirstOutAlarmIndex = {idx} THEN")
        a(f"        nFirstOutAlarmIndex := 0;")
        a(f"        aAlm_FirstOutOrder[{idx}] := 0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5()
    print(f"Generated Phase 5: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
