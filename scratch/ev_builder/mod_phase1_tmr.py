# scratch/ev_builder/mod_phase1_tmr.py
"""
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation for 8 Sensor Triads.
"""

def generate_phase1():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    a("(* ==================================================================================================================== *)")
    a("(* 8 Critical Powertrain Sensor Triads are evaluated independently with 1 kHz deterministic execution:                   *)")
    a("(*   1. Triad 1: Inverter Left Phase U Current Hall Effect Transducers (Ia_L) [A]                                       *)")
    a("(*   2. Triad 2: High-Voltage DC-Link Precision Resistor Voltage Dividers (Vdc) [V]                                     *)")
    a("(*   3. Triad 3: Left Motor High-Speed Rotor Angle Dual-Resolver (Theta_L) [deg]                                        *)")
    a("(*   4. Triad 4: Left SiC Power Module Substrate NTC Thermistors (T_SiC_L) [deg C]                                      *)")
    a("(*   5. Triad 5: Inverter Right Phase U Current Hall Effect Transducers (Ia_R) [A]                                      *)")
    a("(*   6. Triad 6: Right Motor High-Speed Rotor Angle Dual-Resolver (Theta_R) [deg]                                       *)")
    a("(*   7. Triad 7: Right SiC Power Module Substrate NTC Thermistors (T_SiC_R) [deg C]                                     *)")
    a("(*   8. Triad 8: Liquid Coolant Cold Plate Differential Pressure Transducers (DeltaP_Coolant) [bar]                      *)")
    a("(* ==================================================================================================================== *)")
    a("")

    triad_specs = [
        ("PhaseCur_L", "Left Inverter Phase U Current", "rTMR_PhaseCur_L_ChA", "rTMR_PhaseCur_L_ChB", "rTMR_PhaseCur_L_ChC",
         "bTMR_PhaseCur_L_Valid_ChA", "bTMR_PhaseCur_L_Valid_ChB", "bTMR_PhaseCur_L_Valid_ChC",
         "-1250.0", "1250.0", "25.0", "5.0", "15000.0", "[A]", "arrState_y_pred[3]"),
        
        ("DCLinkVolt", "DC-Link Bus Voltage", "rTMR_DCLinkVolt_ChA", "rTMR_DCLinkVolt_ChB", "rTMR_DCLinkVolt_ChC",
         "bTMR_DCLinkVolt_Valid_ChA", "bTMR_DCLinkVolt_Valid_ChB", "bTMR_DCLinkVolt_Valid_ChC",
         "0.0", "1050.0", "12.0", "2.0", "5000.0", "[V]", "rBatteryPackVoltageBus"),
        
        ("RotorAngle_L", "Left Motor Rotor Electrical Angle", "rTMR_RotorAngle_L_ChA", "rTMR_RotorAngle_L_ChB", "rTMR_RotorAngle_L_ChC",
         "bTMR_RotorAngle_L_Valid_ChA", "bTMR_RotorAngle_L_Valid_ChB", "bTMR_RotorAngle_L_Valid_ChC",
         "-5.0", "365.0", "3.0", "0.5", "180000.0", "[deg]", "(arrState_x[1] * rConst_RadToDeg)"),
        
        ("SiCTemp_L", "Left SiC Module Junction Temperature", "rTMR_SiCTemp_L_ChA", "rTMR_SiCTemp_L_ChB", "rTMR_SiCTemp_L_ChC",
         "bTMR_SiCTemp_L_Valid_ChA", "bTMR_SiCTemp_L_Valid_ChB", "bTMR_SiCTemp_L_Valid_ChC",
         "-45.0", "200.0", "4.0", "1.0", "150.0", "[deg C]", "(rCoolantInletTemperature + 35.0)"),
        
        ("PhaseCur_R", "Right Inverter Phase U Current", "rTMR_PhaseCur_R_ChA", "rTMR_PhaseCur_R_ChB", "rTMR_PhaseCur_R_ChC",
         "bTMR_PhaseCur_R_Valid_ChA", "bTMR_PhaseCur_R_Valid_ChB", "bTMR_PhaseCur_R_Valid_ChC",
         "-1250.0", "1250.0", "25.0", "5.0", "15000.0", "[A]", "arrState_y_pred[5]"),
        
        ("RotorAngle_R", "Right Motor Rotor Electrical Angle", "rTMR_RotorAngle_R_ChA", "rTMR_RotorAngle_R_ChB", "rTMR_RotorAngle_R_ChC",
         "bTMR_RotorAngle_R_Valid_ChA", "bTMR_RotorAngle_R_Valid_ChB", "bTMR_RotorAngle_R_Valid_ChC",
         "-5.0", "365.0", "3.0", "0.5", "180000.0", "[deg]", "(arrState_x[2] * rConst_RadToDeg)"),
        
        ("SiCTemp_R", "Right SiC Module Junction Temperature", "rTMR_SiCTemp_R_ChA", "rTMR_SiCTemp_R_ChB", "rTMR_SiCTemp_R_ChC",
         "bTMR_SiCTemp_R_Valid_ChA", "bTMR_SiCTemp_R_Valid_ChB", "bTMR_SiCTemp_R_Valid_ChC",
         "-45.0", "200.0", "4.0", "1.0", "150.0", "[deg C]", "(rCoolantInletTemperature + 35.0)"),
        
        ("DeltaP_Coolant", "Coolant Cold Plate Differential Pressure", "rTMR_DeltaP_Coolant_ChA", "rTMR_DeltaP_Coolant_ChB", "rTMR_DeltaP_Coolant_ChC",
         "bTMR_DeltaP_Coolant_Valid_ChA", "bTMR_DeltaP_Coolant_Valid_ChB", "bTMR_DeltaP_Coolant_Valid_ChC",
         "-0.2", "7.0", "0.25", "0.05", "10.0", "[bar]", "(rCoolantInletPressure - rCoolantOutletPressure)")
    ]

    for idx, (tname, desc, inA, inB, inC, valA, valB, valC, rMin, rMax, tol, dband, slew, unit, fallback_val) in enumerate(triad_specs, 1):
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* TRIAD {idx}: {desc} ({tname}) {unit}                                                                              *)")
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"rTMR_{tname}_SensA := {inA};")
        a(f"rTMR_{tname}_SensB := {inB};")
        a(f"rTMR_{tname}_SensC := {inC};")
        a(f"bTMR_{tname}_ValidA := {valA};")
        a(f"bTMR_{tname}_ValidB := {valB};")
        a(f"bTMR_{tname}_ValidC := {valC};")
        a(f"rTMR_{tname}_TolBand := {tol};")
        a(f"rTMR_{tname}_MaxSlewRatePerSec := {slew};")
        a("")
        a(f"(* Boundary Plausibility Clamping & Integrity Diagnostics *)")
        a(f"IF (rTMR_{tname}_SensA < {rMin} OR rTMR_{tname}_SensA > {rMax}) THEN")
        a(f"    bTMR_{tname}_ValidA := FALSE;")
        a(f"END_IF;")
        a(f"IF (rTMR_{tname}_SensB < {rMin} OR rTMR_{tname}_SensB > {rMax}) THEN")
        a(f"    bTMR_{tname}_ValidB := FALSE;")
        a(f"END_IF;")
        a(f"IF (rTMR_{tname}_SensC < {rMin} OR rTMR_{tname}_SensC > {rMax}) THEN")
        a(f"    bTMR_{tname}_ValidC := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Pairwise Inter-Channel Discrepancy Computation *)")
        a(f"rTMR_{tname}_DiffAB := ABS(rTMR_{tname}_SensA - rTMR_{tname}_SensB);")
        a(f"rTMR_{tname}_DiffBC := ABS(rTMR_{tname}_SensB - rTMR_{tname}_SensC);")
        a(f"rTMR_{tname}_DiffCA := ABS(rTMR_{tname}_SensC - rTMR_{tname}_SensA);")
        a("")
        a(f"(* Channel AB Discrepancy Timer with Debounce Hysteresis (50.0 ms Persistence) *)")
        a(f"IF (rTMR_{tname}_DiffAB > rTMR_{tname}_TolBand) THEN")
        a(f"    rTMR_{tname}_TimerAB_Ms := rTMR_{tname}_TimerAB_Ms + rCycleTimeClockMs;")
        a(f"    IF (rTMR_{tname}_TimerAB_Ms >= 50.0) THEN")
        a(f"        bTMR_{tname}_TripAB := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF (rTMR_{tname}_DiffAB < (rTMR_{tname}_TolBand - {dband})) THEN")
        a(f"    IF (rTMR_{tname}_TimerAB_Ms > 0.0) THEN")
        a(f"        rTMR_{tname}_TimerAB_Ms := rTMR_{tname}_TimerAB_Ms - (rCycleTimeClockMs * 2.0);")
        a(f"        IF (rTMR_{tname}_TimerAB_Ms < 0.0) THEN")
        a(f"            rTMR_{tname}_TimerAB_Ms := 0.0;")
        a(f"            bTMR_{tname}_TripAB := FALSE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Channel BC Discrepancy Timer with Debounce Hysteresis (50.0 ms Persistence) *)")
        a(f"IF (rTMR_{tname}_DiffBC > rTMR_{tname}_TolBand) THEN")
        a(f"    rTMR_{tname}_TimerBC_Ms := rTMR_{tname}_TimerBC_Ms + rCycleTimeClockMs;")
        a(f"    IF (rTMR_{tname}_TimerBC_Ms >= 50.0) THEN")
        a(f"        bTMR_{tname}_TripBC := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF (rTMR_{tname}_DiffBC < (rTMR_{tname}_TolBand - {dband})) THEN")
        a(f"    IF (rTMR_{tname}_TimerBC_Ms > 0.0) THEN")
        a(f"        rTMR_{tname}_TimerBC_Ms := rTMR_{tname}_TimerBC_Ms - (rCycleTimeClockMs * 2.0);")
        a(f"        IF (rTMR_{tname}_TimerBC_Ms < 0.0) THEN")
        a(f"            rTMR_{tname}_TimerBC_Ms := 0.0;")
        a(f"            bTMR_{tname}_TripBC := FALSE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Channel CA Discrepancy Timer with Debounce Hysteresis (50.0 ms Persistence) *)")
        a(f"IF (rTMR_{tname}_DiffCA > rTMR_{tname}_TolBand) THEN")
        a(f"    rTMR_{tname}_TimerCA_Ms := rTMR_{tname}_TimerCA_Ms + rCycleTimeClockMs;")
        a(f"    IF (rTMR_{tname}_TimerCA_Ms >= 50.0) THEN")
        a(f"        bTMR_{tname}_TripCA := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF (rTMR_{tname}_DiffCA < (rTMR_{tname}_TolBand - {dband})) THEN")
        a(f"    IF (rTMR_{tname}_TimerCA_Ms > 0.0) THEN")
        a(f"        rTMR_{tname}_TimerCA_Ms := rTMR_{tname}_TimerCA_Ms - (rCycleTimeClockMs * 2.0);")
        a(f"        IF (rTMR_{tname}_TimerCA_Ms < 0.0) THEN")
        a(f"            rTMR_{tname}_TimerCA_Ms := 0.0;")
        a(f"            bTMR_{tname}_TripCA := FALSE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Fault Reset Intervention *)")
        a(f"IF bInverterFaultReset THEN")
        a(f"    rTMR_{tname}_TimerAB_Ms := 0.0;")
        a(f"    rTMR_{tname}_TimerBC_Ms := 0.0;")
        a(f"    rTMR_{tname}_TimerCA_Ms := 0.0;")
        a(f"    bTMR_{tname}_TripAB := FALSE;")
        a(f"    bTMR_{tname}_TripBC := FALSE;")
        a(f"    bTMR_{tname}_TripCA := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* 2oo3 -> 1oo2 -> 1oo1 -> Cyber-Physical Observer Degradation State Machine *)")
        a(f"IF (bTMR_{tname}_ValidA AND bTMR_{tname}_ValidB AND bTMR_{tname}_ValidC AND NOT bTMR_{tname}_TripAB AND NOT bTMR_{tname}_TripBC AND NOT bTMR_{tname}_TripCA) THEN")
        a(f"    (* Healthy 2oo3 State: Full Triple Modular Redundancy Median Voting *)")
        a(f"    iTMR_{tname}_DegradedState := 0;")
        a(f"    IF ((rTMR_{tname}_SensA >= rTMR_{tname}_SensB AND rTMR_{tname}_SensA <= rTMR_{tname}_SensC) OR (rTMR_{tname}_SensA >= rTMR_{tname}_SensC AND rTMR_{tname}_SensA <= rTMR_{tname}_SensB)) THEN")
        a(f"        rTMR_{tname}_VotedRaw := rTMR_{tname}_SensA;")
        a(f"    ELSIF ((rTMR_{tname}_SensB >= rTMR_{tname}_SensA AND rTMR_{tname}_SensB <= rTMR_{tname}_SensC) OR (rTMR_{tname}_SensB >= rTMR_{tname}_SensC AND rTMR_{tname}_SensB <= rTMR_{tname}_SensA)) THEN")
        a(f"        rTMR_{tname}_VotedRaw := rTMR_{tname}_SensB;")
        a(f"    ELSE")
        a(f"        rTMR_{tname}_VotedRaw := rTMR_{tname}_SensC;")
        a(f"    END_IF;")
        a(f"ELSIF ((bTMR_{tname}_ValidB AND bTMR_{tname}_ValidC AND NOT bTMR_{tname}_TripBC) AND (NOT bTMR_{tname}_ValidA OR (bTMR_{tname}_TripAB AND bTMR_{tname}_TripCA))) THEN")
        a(f"    (* Degraded 1oo2 State: Channel A Defective, Average B and C *)")
        a(f"    iTMR_{tname}_DegradedState := 1;")
        a(f"    rTMR_{tname}_VotedRaw := (rTMR_{tname}_SensB + rTMR_{tname}_SensC) * 0.50;")
        a(f"ELSIF ((bTMR_{tname}_ValidA AND bTMR_{tname}_ValidC AND NOT bTMR_{tname}_TripCA) AND (NOT bTMR_{tname}_ValidB OR (bTMR_{tname}_TripAB AND bTMR_{tname}_TripBC))) THEN")
        a(f"    (* Degraded 1oo2 State: Channel B Defective, Average A and C *)")
        a(f"    iTMR_{tname}_DegradedState := 1;")
        a(f"    rTMR_{tname}_VotedRaw := (rTMR_{tname}_SensA + rTMR_{tname}_SensC) * 0.50;")
        a(f"ELSIF ((bTMR_{tname}_ValidA AND bTMR_{tname}_ValidB AND NOT bTMR_{tname}_TripAB) AND (NOT bTMR_{tname}_ValidC OR (bTMR_{tname}_TripBC AND bTMR_{tname}_TripCA))) THEN")
        a(f"    (* Degraded 1oo2 State: Channel C Defective, Average A and B *)")
        a(f"    iTMR_{tname}_DegradedState := 1;")
        a(f"    rTMR_{tname}_VotedRaw := (rTMR_{tname}_SensA + rTMR_{tname}_SensB) * 0.50;")
        a(f"ELSIF (bTMR_{tname}_ValidA AND NOT bTMR_{tname}_ValidB AND NOT bTMR_{tname}_ValidC) THEN")
        a(f"    (* Degraded 1oo1 State: Only Channel A Surviving *)")
        a(f"    iTMR_{tname}_DegradedState := 2;")
        a(f"    rTMR_{tname}_VotedRaw := rTMR_{tname}_SensA;")
        a(f"ELSIF (bTMR_{tname}_ValidB AND NOT bTMR_{tname}_ValidA AND NOT bTMR_{tname}_ValidC) THEN")
        a(f"    (* Degraded 1oo1 State: Only Channel B Surviving *)")
        a(f"    iTMR_{tname}_DegradedState := 2;")
        a(f"    rTMR_{tname}_VotedRaw := rTMR_{tname}_SensB;")
        a(f"ELSIF (bTMR_{tname}_ValidC AND NOT bTMR_{tname}_ValidA AND NOT bTMR_{tname}_ValidB) THEN")
        a(f"    (* Degraded 1oo1 State: Only Channel C Surviving *)")
        a(f"    iTMR_{tname}_DegradedState := 2;")
        a(f"    rTMR_{tname}_VotedRaw := rTMR_{tname}_SensC;")
        a(f"ELSE")
        a(f"    (* Degradation Fallback State 3: Model Observer Analytical Redundancy *)")
        a(f"    iTMR_{tname}_DegradedState := 3;")
        a(f"    rTMR_{tname}_VotedRaw := {fallback_val};")
        a(f"END_IF;")
        a("")
        a(f"(* Bumpless Dynamic Rate Limiter (Prevents Step-Discontinuities During Triad Mode Switches) *)")
        a(f"rTempCalc_A := rTMR_{tname}_VotedRaw - rTMR_{tname}_PrevOutput;")
        a(f"rTempCalc_B := rTMR_{tname}_MaxSlewRatePerSec * (rCycleTimeClockMs * 0.001);")
        a(f"IF (rTempCalc_A > rTempCalc_B) THEN")
        a(f"    rTMR_{tname}_VotedOutput := rTMR_{tname}_PrevOutput + rTempCalc_B;")
        a(f"ELSIF (rTempCalc_A < -rTempCalc_B) THEN")
        a(f"    rTMR_{tname}_VotedOutput := rTMR_{tname}_PrevOutput - rTempCalc_B;")
        a(f"ELSE")
        a(f"    rTMR_{tname}_VotedOutput := rTMR_{tname}_VotedRaw;")
        a(f"END_IF;")
        a(f"rTMR_{tname}_PrevOutput := rTMR_{tname}_VotedOutput;")
        a("")

    return lines

print("mod_phase1_tmr loaded.")
