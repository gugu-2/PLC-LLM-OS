# scratch/thermosonic_loop_shaping/gen_p5_isa18_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms.
16 comprehensive process alarms with trip debounce, reset debounce (hysteresis deadband),
unacknowledged flashing status, latched states, first-out sequence tracking,
and priority escalation for high-speed thermosonic wire bonder.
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
        (1,  "Z-Axis Following Error Critical Trip HH",
         "ABS(rVoted_Z_EncoderPos_um - x_Ref[1]) > aAlm_TripSP[1]",
         "ABS(rVoted_Z_EncoderPos_um - x_Ref[1]) < aAlm_ResetSP[1]",
         "[um]", "Voice Coil Following Error"),
        (2,  "1st Bond Touchdown Force Overshoot Trip HH",
         "rVoted_BondForce_mN > aAlm_TripSP[2]",
         "rVoted_BondForce_mN < aAlm_ResetSP[2]",
         "[mN]", "Bond Head Piezo Force Sensor"),
        (3,  "Ultrasonic Transducer PLL Phase Error High H",
         "ABS(rUS_PhaseError_deg) > aAlm_TripSP[3]",
         "ABS(rUS_PhaseError_deg) < aAlm_ResetSP[3]",
         "[deg]", "Transducer V-I Phase Detector Error"),
        (4,  "Transducer Resonant Frequency Deviation High H",
         "ABS(rVoted_US_Frequency_kHz - rUS_NominalFrequency_kHz) > aAlm_TripSP[4]",
         "ABS(rVoted_US_Frequency_kHz - rUS_NominalFrequency_kHz) < aAlm_ResetSP[4]",
         "[kHz]", "Resonance Frequency Tracking Deviation"),
        (5,  "EFO Spark Plasma Arc Voltage Out of Window HH",
         "(rVoted_EFO_ArcVoltage_V > aAlm_TripSP[5]) OR (bEFO_TriggerFire AND (rVoted_EFO_ArcVoltage_V < 450.0))",
         "(rVoted_EFO_ArcVoltage_V < aAlm_ResetSP[5]) AND (rVoted_EFO_ArcVoltage_V > 600.0)",
         "[V]", "Electronic Flame-Off Arc Potential"),
        (6,  "Free Air Ball FAB Diameter Deviation High H",
         "ABS(rEstimated_FAB_Diameter_um - rEFO_TargetFAB_Diameter_SP) > 6.0",
         "ABS(rEstimated_FAB_Diameter_um - rEFO_TargetFAB_Diameter_SP) < 3.5",
         "[um]", "Free Air Ball Optical / Arc Estimator"),
        (7,  "Workholder Vacuum Chuck Pressure Loss Trip HH",
         "rVoted_WorkholderVacuum_kPa > aAlm_TripSP[7]",
         "rVoted_WorkholderVacuum_kPa < aAlm_ResetSP[7]",
         "[kPa]", "Workholder Differential Vacuum"),
        (8,  "Heated Stage Zone 1 Die Stage Over-Temperature HH",
         "rVoted_WorkholderTemp_Z1_degC > aAlm_TripSP[8]",
         "rVoted_WorkholderTemp_Z1_degC < aAlm_ResetSP[8]",
         "[deg C]", "Die Pedestal Thermocouple"),
        (9,  "Heated Stage Zone 2 Leadframe Over-Temperature HH",
         "rVoted_WorkholderTemp_Z2_degC > aAlm_TripSP[9]",
         "rVoted_WorkholderTemp_Z2_degC < aAlm_ResetSP[9]",
         "[deg C]", "Leadframe Rail Thermocouple"),
        (10, "Wire Spool Despooler Feed Drag Tension Abnormal HH",
         "rWireTension_DragForce_mN > aAlm_TripSP[10]",
         "rWireTension_DragForce_mN < aAlm_ResetSP[10]",
         "[mN]", "Despooler Tension Arm Sensor"),
        (11, "Wire Clamp Solenoid Actuation Failure HH",
         "bWireClamp_SolenoidCmd AND (rBondSubStateDwell > 0.0050) AND (eBondCycle_SubState = 11)",
         "NOT bWireClamp_SolenoidCmd",
         "[-]", "Wire Clamp Solenoid State"),
        (12, "Soft-Touchdown Contact Search Timeout HH",
         "(eBondCycle_SubState = 4) AND (rBondSubStateDwell >= 0.0050)",
         "bSoftTouchdownDetected OR (eBondCycle_SubState <> 4)",
         "[-]", "Die Pad Contact Search Watchdog"),
        (13, "Ball Bond Squash Thickness Low-Low LL",
         "bBond1_Complete AND (rEstimated_Bond1_SquashThickness_um < aAlm_TripSP[13])",
         "rEstimated_Bond1_SquashThickness_um > aAlm_ResetSP[13]",
         "[um]", "Deformed Ball Squash Thickness"),
        (14, "Voice Coil Motor Drive Current Saturation Warning H",
         "ABS(rVoiceCoil_CurrentCmd_mA) > aAlm_TripSP[14]",
         "ABS(rVoiceCoil_CurrentCmd_mA) < aAlm_ResetSP[14]",
         "[mA]", "VCM Drive Current Command"),
        (15, "Die Pad PR Optical Align Offset High H",
         "SQRT(rPR_DiePadOffsetX_um * rPR_DiePadOffsetX_um + rPR_DiePadOffsetY_um * rPR_DiePadOffsetY_um) > aAlm_TripSP[15]",
         "SQRT(rPR_DiePadOffsetX_um * rPR_DiePadOffsetX_um + rPR_DiePadOffsetY_um * rPR_DiePadOffsetY_um) < aAlm_ResetSP[15]",
         "[um]", "Pattern Recognition Align Vector"),
        (16, "2oo3 TMR Sensor Triad Discrepancy Latched Fault H",
         "aTMR_DiscrepancyLatched[1] OR aTMR_DiscrepancyLatched[2] OR aTMR_DiscrepancyLatched[3] OR aTMR_DiscrepancyLatched[4] OR aTMR_DiscrepancyLatched[5] OR aTMR_DiscrepancyLatched[6] OR aTMR_DiscrepancyLatched[7] OR aTMR_DiscrepancyLatched[8]",
         "NOT (aTMR_DiscrepancyLatched[1] OR aTMR_DiscrepancyLatched[2] OR aTMR_DiscrepancyLatched[3] OR aTMR_DiscrepancyLatched[4] OR aTMR_DiscrepancyLatched[5] OR aTMR_DiscrepancyLatched[6] OR aTMR_DiscrepancyLatched[7] OR aTMR_DiscrepancyLatched[8])",
         "[-]", "TMR Triad Discrepancy Health")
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

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ASSEMBLE 32-BIT BIT-PACKED ISA-18.2 PROCESS ALARM SUMMARY REGISTERS                                  *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("dwAlarmSummary_01 := 16#00000000;")
    for idx in range(1, 17):
        bit_val = 1 << (idx - 1)
        a(f"IF aAlm_Active[{idx}] THEN")
        a(f"    dwAlarmSummary_01 := dwAlarmSummary_01 OR 16#{bit_val:08X};")
        a(f"END_IF;")
    a("")
    a("dwAlarmSummary_02 := 16#00000000;")
    for idx in range(1, 17):
        bit_val = 1 << (idx - 1)
        a(f"IF aAlm_Latched[{idx}] THEN")
        a(f"    dwAlarmSummary_02 := dwAlarmSummary_02 OR 16#{bit_val:08X};")
        a(f"END_IF;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5()
    print(f"Generated Phase 5: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
