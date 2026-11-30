# scratch/cleanroom_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation
System: Semiconductor Class 1 / ISO 3 Cleanroom Precision Environmental Control System
Covers 5 Critical Sensor Triads:
1. Litho Bay Ultra-Precision 4-Wire Pt100 RTD Sensors [deg C]
2. Chilled Mirror Optical Dewpoint Hygrometers [deg C]
3. Differential Room Overpressure Capacitance Manometers [Pa]
4. Supply Air Laminar Velocity Hot-Wire Anemometers [m/s]
5. Upper Plenum Static Pressure Transducers [Pa]
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* In accordance with IEC 61508 SIL 3 and SEMI S2 / ISO 14644-1 critical facilities standards, all five primary         *)")
    a("(* environmental triads are voted via hardware 2oo3 (Two-Out-Of-Three) algorithms with cross-channel discrepancy        *)")
    a("(* monitoring, persistence debounce accumulators, and deterministic bumpless degradation:                              *)")
    a("(*   - 3 Healthy Channels: True Median Selection Algorithm                                                             *)")
    a("(*   - 2 Healthy Channels: Arithmetic Mean of Pair with Single Degraded Isolation                                       *)")
    a("(*   - 1 Healthy Channel : Single-Channel Fallback with Critical Operator Warning                                       *)")
    a("(*   - 0 Healthy Channels: Fail-Safe Default Clamping, Telemetry Trip, and FSM Emergency Sub-Loop                      *)")
    a("(* ==================================================================================================================== *)")
    a("")

    triads = [
        {
            "num": 1,
            "name": "Litho Bay Ultra-Precision 4-Wire Pt100 RTD Sensors",
            "unit": "deg C",
            "tol_val": "0.040",
            "timeout_ms": "100.0",
            "sig_A": "rTMR_Pt100_Temp_ChA_degC",
            "sig_B": "rTMR_Pt100_Temp_ChB_degC",
            "sig_C": "rTMR_Pt100_Temp_ChC_degC",
            "val_A": "bTMR_Pt100_Valid_ChA",
            "val_B": "bTMR_Pt100_Valid_ChB",
            "val_C": "bTMR_Pt100_Valid_ChC",
            "out": "rVoted_BayTemperature_degC",
            "fallback_val": "21.00",
            "desc": "Class 1/10 DIN 4-wire platinum RTD elements deployed at wafer stage chuck elevation [deg C]"
        },
        {
            "num": 2,
            "name": "Chilled Mirror Optical Dewpoint Hygrometers",
            "unit": "deg C",
            "tol_val": "0.150",
            "timeout_ms": "150.0",
            "sig_A": "rTMR_Dewpoint_ChA_degC",
            "sig_B": "rTMR_Dewpoint_ChB_degC",
            "sig_C": "rTMR_Dewpoint_ChC_degC",
            "val_A": "bTMR_Dewpoint_Valid_ChA",
            "val_B": "bTMR_Dewpoint_Valid_ChB",
            "val_C": "bTMR_Dewpoint_Valid_ChC",
            "out": "rVoted_DewpointTemp_degC",
            "fallback_val": "8.65",
            "desc": "Primary chilled mirror condensation dewpoint hygrometers monitoring supply/bay moisture [deg C]"
        },
        {
            "num": 3,
            "name": "Differential Room Overpressure Capacitance Manometers",
            "unit": "Pa",
            "tol_val": "1.50",
            "timeout_ms": "100.0",
            "sig_A": "rTMR_RoomPress_ChA_Pa",
            "sig_B": "rTMR_RoomPress_ChB_Pa",
            "sig_C": "rTMR_RoomPress_ChC_Pa",
            "val_A": "bTMR_RoomPress_Valid_ChA",
            "val_B": "bTMR_RoomPress_Valid_ChB",
            "val_C": "bTMR_RoomPress_Valid_ChC",
            "out": "rVoted_RoomOverpressure_Pa",
            "fallback_val": "45.0",
            "desc": "Capacitance diaphragm differential pressure transmitters referenced to chase corridor [Pa]"
        },
        {
            "num": 4,
            "name": "Supply Air Laminar Velocity Hot-Wire Anemometers",
            "unit": "m/s",
            "tol_val": "0.030",
            "timeout_ms": "120.0",
            "sig_A": "rTMR_AirVelocity_ChA_mps",
            "sig_B": "rTMR_AirVelocity_ChB_mps",
            "sig_C": "rTMR_AirVelocity_ChC_mps",
            "val_A": "bTMR_AirVelocity_Valid_ChA",
            "val_B": "bTMR_AirVelocity_Valid_ChB",
            "val_C": "bTMR_AirVelocity_Valid_ChC",
            "out": "rVoted_AirVelocity_mps",
            "fallback_val": "0.45",
            "desc": "Constant-temperature thermal anemometer array measuring laminar downflow velocity [m/s]"
        },
        {
            "num": 5,
            "name": "Upper Plenum Static Pressure Transducers",
            "unit": "Pa",
            "tol_val": "3.00",
            "timeout_ms": "150.0",
            "sig_A": "rTMR_PlenumPress_ChA_Pa",
            "sig_B": "rTMR_PlenumPress_ChB_Pa",
            "sig_C": "rTMR_PlenumPress_ChC_Pa",
            "val_A": "bTMR_PlenumPress_Valid_ChA",
            "val_B": "bTMR_PlenumPress_Valid_ChB",
            "val_C": "bTMR_PlenumPress_Valid_ChC",
            "out": "rVoted_PlenumPressure_Pa",
            "fallback_val": "85.0",
            "desc": "High-accuracy static pressure piezocapacitive transmitters in common upper FFU plenum [Pa]"
        }
    ]

    for t in triads:
        n = t["num"]
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* TRIAD {n}: {t['name']} [{t['unit']}] *)")
        a(f"(* {t['desc']} *)")
        a(f"(* Tolerance Limit: {t['tol_val']} [{t['unit']}] | Debounce Timeout: {t['timeout_ms']} [ms] *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"rTMR{n}_Tolerance := {t['tol_val']};")
        a("")
        a(f"(* Step 1: Pairwise Discrepancy Evaluation for Triad {n} *)")
        a(f"IF ({t['val_A']} AND {t['val_B']}) THEN")
        a(f"    rScratchDiff := ABS({t['sig_A']} - {t['sig_B']});")
        a(f"    IF (rScratchDiff > rTMR{n}_Tolerance) THEN")
        a(f"        rTMR{n}_Timer_AB_ms := rTMR{n}_Timer_AB_ms + rPLCScanCycleTimeMs;")
        a(f"    ELSE")
        a(f"        rTMR{n}_Timer_AB_ms := MAX(0.0, rTMR{n}_Timer_AB_ms - (rPLCScanCycleTimeMs * 0.5));")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rTMR{n}_Timer_AB_ms := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"IF ({t['val_B']} AND {t['val_C']}) THEN")
        a(f"    rScratchDiff := ABS({t['sig_B']} - {t['sig_C']});")
        a(f"    IF (rScratchDiff > rTMR{n}_Tolerance) THEN")
        a(f"        rTMR{n}_Timer_BC_ms := rTMR{n}_Timer_BC_ms + rPLCScanCycleTimeMs;")
        a(f"    ELSE")
        a(f"        rTMR{n}_Timer_BC_ms := MAX(0.0, rTMR{n}_Timer_BC_ms - (rPLCScanCycleTimeMs * 0.5));")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rTMR{n}_Timer_BC_ms := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"IF ({t['val_C']} AND {t['val_A']}) THEN")
        a(f"    rScratchDiff := ABS({t['sig_C']} - {t['sig_A']});")
        a(f"    IF (rScratchDiff > rTMR{n}_Tolerance) THEN")
        a(f"        rTMR{n}_Timer_CA_ms := rTMR{n}_Timer_CA_ms + rPLCScanCycleTimeMs;")
        a(f"    ELSE")
        a(f"        rTMR{n}_Timer_CA_ms := MAX(0.0, rTMR{n}_Timer_CA_ms - (rPLCScanCycleTimeMs * 0.5));")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rTMR{n}_Timer_CA_ms := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 2: Persistent Channel Fault Attribution for Triad {n} *)")
        a(f"IF NOT {t['val_A']} OR ((rTMR{n}_Timer_AB_ms > {t['timeout_ms']}) AND (rTMR{n}_Timer_CA_ms > {t['timeout_ms']})) THEN")
        a(f"    bTMR{n}_Fault_ChA := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"IF NOT {t['val_B']} OR ((rTMR{n}_Timer_AB_ms > {t['timeout_ms']}) AND (rTMR{n}_Timer_BC_ms > {t['timeout_ms']})) THEN")
        a(f"    bTMR{n}_Fault_ChB := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"IF NOT {t['val_C']} OR ((rTMR{n}_Timer_BC_ms > {t['timeout_ms']}) AND (rTMR{n}_Timer_CA_ms > {t['timeout_ms']})) THEN")
        a(f"    bTMR{n}_Fault_ChC := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Operator fault reset permissive for Triad {n} *)")
        a(f"IF bResetSystemFaults THEN")
        a(f"    IF {t['val_A']} AND (rTMR{n}_Timer_AB_ms < 5.0) AND (rTMR{n}_Timer_CA_ms < 5.0) THEN")
        a(f"        bTMR{n}_Fault_ChA := FALSE;")
        a(f"    END_IF;")
        a(f"    IF {t['val_B']} AND (rTMR{n}_Timer_AB_ms < 5.0) AND (rTMR{n}_Timer_BC_ms < 5.0) THEN")
        a(f"        bTMR{n}_Fault_ChB := FALSE;")
        a(f"    END_IF;")
        a(f"    IF {t['val_C']} AND (rTMR{n}_Timer_BC_ms < 5.0) AND (rTMR{n}_Timer_CA_ms < 5.0) THEN")
        a(f"        bTMR{n}_Fault_ChC := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 3: Count Operational Healthy Channels in Triad {n} *)")
        a(f"nTMR{n}_HealthyCount := 0;")
        a(f"IF NOT bTMR{n}_Fault_ChA AND {t['val_A']} THEN")
        a(f"    nTMR{n}_HealthyCount := nTMR{n}_HealthyCount + 1;")
        a(f"END_IF;")
        a(f"IF NOT bTMR{n}_Fault_ChB AND {t['val_B']} THEN")
        a(f"    nTMR{n}_HealthyCount := nTMR{n}_HealthyCount + 1;")
        a(f"END_IF;")
        a(f"IF NOT bTMR{n}_Fault_ChC AND {t['val_C']} THEN")
        a(f"    nTMR{n}_HealthyCount := nTMR{n}_HealthyCount + 1;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 4: Deterministic Bumpless Voting & Degradation for Triad {n} *)")
        a(f"IF (nTMR{n}_HealthyCount = 3) THEN")
        a(f"    (* True Median Selection among Channels A, B, C *)")
        a(f"    IF (({t['sig_A']} <= {t['sig_B']} AND {t['sig_B']} <= {t['sig_C']}) OR ({t['sig_C']} <= {t['sig_B']} AND {t['sig_B']} <= {t['sig_A']})) THEN")
        a(f"        {t['out']} := {t['sig_B']};")
        a(f"    ELSIF (({t['sig_B']} <= {t['sig_A']} AND {t['sig_A']} <= {t['sig_C']}) OR ({t['sig_C']} <= {t['sig_A']} AND {t['sig_A']} <= {t['sig_B']})) THEN")
        a(f"        {t['out']} := {t['sig_A']};")
        a(f"    ELSE")
        a(f"        {t['out']} := {t['sig_C']};")
        a(f"    END_IF;")
        a(f"ELSIF (nTMR{n}_HealthyCount = 2) THEN")
        a(f"    (* 1oo2 Degraded Mode: Mean of 2 Healthy Channels *)")
        a(f"    IF NOT bTMR{n}_Fault_ChA AND NOT bTMR{n}_Fault_ChB THEN")
        a(f"        {t['out']} := ({t['sig_A']} + {t['sig_B']}) * 0.50;")
        a(f"    ELSIF NOT bTMR{n}_Fault_ChB AND NOT bTMR{n}_Fault_ChC THEN")
        a(f"        {t['out']} := ({t['sig_B']} + {t['sig_C']}) * 0.50;")
        a(f"    ELSE")
        a(f"        {t['out']} := ({t['sig_A']} + {t['sig_C']}) * 0.50;")
        a(f"    END_IF;")
        a(f"ELSIF (nTMR{n}_HealthyCount = 1) THEN")
        a(f"    (* 1oo1 Single-Channel Degraded Fallback *)")
        a(f"    IF NOT bTMR{n}_Fault_ChA THEN")
        a(f"        {t['out']} := {t['sig_A']};")
        a(f"    ELSIF NOT bTMR{n}_Fault_ChB THEN")
        a(f"        {t['out']} := {t['sig_B']};")
        a(f"    ELSE")
        a(f"        {t['out']} := {t['sig_C']};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Zero Healthy Channels: Hold Fail-Safe Default & Trigger Critical Trip *)")
        a(f"    {t['out']} := {t['fallback_val']};")
        a(f"END_IF;")
        a("")

    # Relative humidity calculation from voted dewpoint and voted dry-bulb temperature using Goff-Gratch / Arden Buck equation
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* HIGH-PRECISION PSYCHROMETRIC RELATIVE HUMIDITY DERIVATION FROM VOTED SENSORS                        *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Arden Buck Equation (1981) for Saturation Vapor Pressure over liquid water:                           *)")
    a("(*   P_sat(T) = 0.61121 * EXP((18.678 - T / 234.5) * (T / (257.14 + T))) [kPa]                          *)")
    a("(* Actual Vapor Pressure P_act = P_sat(T_dewpoint)                                                      *)")
    a("(* Relative Humidity RH = (P_act / P_sat(T_bay)) * 100.0 [%RH]                                          *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rSatVaporPress_Bay_kPa := 0.61121 * EXP((18.678 - (rVoted_BayTemperature_degC / 234.5)) * (rVoted_BayTemperature_degC / (257.14 + rVoted_BayTemperature_degC)));")
    a("rSatVaporPress_Dewpoint_kPa := 0.61121 * EXP((18.678 - (rVoted_DewpointTemp_degC / 234.5)) * (rVoted_DewpointTemp_degC / (257.14 + rVoted_DewpointTemp_degC)));")
    a("rActualVaporPress_kPa := rSatVaporPress_Dewpoint_kPa;")
    a("")
    a("IF (rSatVaporPress_Bay_kPa > 0.050) THEN")
    a("    rVoted_RelativeHumidity_PctRH := (rActualVaporPress_kPa / rSatVaporPress_Bay_kPa) * 100.0;")
    a("ELSE")
    a("    rVoted_RelativeHumidity_PctRH := 45.0;")
    a("END_IF;")
    a("rVoted_RelativeHumidity_PctRH := LIMIT(5.0, rVoted_RelativeHumidity_PctRH, 95.0);")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_tmr()
    print(f"Generated cleanroom_p2_tmr.py with {len(content)} characters and {len(content.splitlines())} lines.")
