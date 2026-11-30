# scratch/flipchip_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation
System: High-Speed Automated Thermo-Compression Flip-Chip Die Bonder
Triads:
1. Bond Head Voice Coil Piezoelectric Force Sensors (Ch A, B, C) [N]
2. Z-Axis Linear Optical Glass Scale Encoders (Ch A, B, C) [um]
3. Pulse Heater Ceramic Thermocouples (Ch A, B, C) [deg C]
4. Vacuum Collet Piezoresistive Pressure Transducers (Ch A, B, C) [kPa]
5. Atmosphere Oxygen & Formic Acid Gas Concentration Analyzers (Ch A, B, C) [ppm] / [%]
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("")

    triads = [
        {
            "name": "Bond Head Voice Coil Dynamic Contact Force",
            "tag": "Force",
            "unit": "[N]",
            "inA": "rBondForce_Sensor_ChA",
            "inB": "rBondForce_Sensor_ChB",
            "inC": "rBondForce_Sensor_ChC",
            "tol": "1.5",
            "debounce": "T#15MS",
            "slew": "25.0", # N per ms
            "voted_out": "rEstimated_BondForce_Voted",
            "filtered": "rFiltered_BondForce",
            "alarm_bit": 1
        },
        {
            "name": "Bond Head Z-Axis Linear Optical Glass Scale Position",
            "tag": "ZEnc",
            "unit": "[um]",
            "inA": "rZPosition_Encoder_ChA",
            "inB": "rZPosition_Encoder_ChB",
            "inC": "rZPosition_Encoder_ChC",
            "tol": "0.15",
            "debounce": "T#10MS",
            "slew": "5.0", # um per ms (5000 mm/s)
            "voted_out": "rEstimated_BondHead_Z_Voted",
            "filtered": "rFiltered_BondHead_Z",
            "alarm_bit": 2
        },
        {
            "name": "Ceramic Pulse Heater Core Thin-Film Thermocouple",
            "tag": "Temp",
            "unit": "[deg C]",
            "inA": "rPulseHeater_Temp_ChA",
            "inB": "rPulseHeater_Temp_ChB",
            "inC": "rPulseHeater_Temp_ChC",
            "tol": "5.0",
            "debounce": "T#20MS",
            "slew": "1.0", # deg C per ms (1000 C/s max)
            "voted_out": "rEstimated_Heater_Temp_Voted",
            "filtered": "rFiltered_Heater_Temp",
            "alarm_bit": 3
        },
        {
            "name": "Vacuum Collet Piezoresistive Holding Pressure",
            "tag": "Vac",
            "unit": "[kPa]",
            "inA": "rColletVacuum_Press_ChA",
            "inB": "rColletVacuum_Press_ChB",
            "inC": "rColletVacuum_Press_ChC",
            "tol": "3.5",
            "debounce": "T#25MS",
            "slew": "2.0", # kPa per ms
            "voted_out": "rFiltered_Collet_Vacuum",
            "filtered": "rFiltered_Collet_Vacuum",
            "alarm_bit": 4
        },
        {
            "name": "Shroud Reducing Reflow Atmosphere Oxygen Purity",
            "tag": "O2",
            "unit": "[ppm]",
            "inA": "rAtmosphere_O2_Conc_ChA",
            "inB": "rAtmosphere_O2_Conc_ChB",
            "inC": "rAtmosphere_O2_Conc_ChC",
            "tol": "1.8",
            "debounce": "T#50MS",
            "slew": "0.2", # ppm per ms
            "voted_out": "rEstimated_OxygenPPM_Voted",
            "filtered": "rFiltered_O2_Concentration",
            "alarm_bit": 5
        }
    ]

    for t in triads:
        tag = t["tag"]
        a(f"(* --- 2oo3 TMR Sensor Triad Evaluation: {t['name']} {t['unit']} --- *)")
        a(f"rDelta_{tag}_AB := ABS({t['inA']} - {t['inB']});")
        a(f"rDelta_{tag}_BC := ABS({t['inB']} - {t['inC']});")
        a(f"rDelta_{tag}_CA := ABS({t['inC']} - {t['inA']});")
        a("")

        # Discrepancy checks & debounce timers
        a(f"IF rDelta_{tag}_AB > {t['tol']} THEN")
        a(f"    bDiscrepancy_{tag}_AB := TRUE;")
        a(f"    tTimer_{tag}_AB := tTimer_{tag}_AB + tScanCycleTime;")
        a(f"ELSE")
        a(f"    bDiscrepancy_{tag}_AB := FALSE;")
        a(f"    IF tTimer_{tag}_AB > tScanCycleTime THEN")
        a(f"        tTimer_{tag}_AB := tTimer_{tag}_AB - tScanCycleTime;")
        a(f"    ELSE")
        a(f"        tTimer_{tag}_AB := T#0S;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"IF rDelta_{tag}_BC > {t['tol']} THEN")
        a(f"    bDiscrepancy_{tag}_BC := TRUE;")
        a(f"    tTimer_{tag}_BC := tTimer_{tag}_BC + tScanCycleTime;")
        a(f"ELSE")
        a(f"    bDiscrepancy_{tag}_BC := FALSE;")
        a(f"    IF tTimer_{tag}_BC > tScanCycleTime THEN")
        a(f"        tTimer_{tag}_BC := tTimer_{tag}_BC - tScanCycleTime;")
        a(f"    ELSE")
        a(f"        tTimer_{tag}_BC := T#0S;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"IF rDelta_{tag}_CA > {t['tol']} THEN")
        a(f"    bDiscrepancy_{tag}_CA := TRUE;")
        a(f"    tTimer_{tag}_CA := tTimer_{tag}_CA + tScanCycleTime;")
        a(f"ELSE")
        a(f"    bDiscrepancy_{tag}_CA := FALSE;")
        a(f"    IF tTimer_{tag}_CA > tScanCycleTime THEN")
        a(f"        tTimer_{tag}_CA := tTimer_{tag}_CA - tScanCycleTime;")
        a(f"    ELSE")
        a(f"        tTimer_{tag}_CA := T#0S;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        # Fault isolation logic
        a(f"(* Channel Fault Isolation based on Cross-Pair Discrepancy Persistence *)")
        a(f"IF tTimer_{tag}_AB >= {t['debounce']} AND tTimer_{tag}_CA >= {t['debounce']} AND tTimer_{tag}_BC < {t['debounce']} THEN")
        a(f"    bHealthy_{tag}_ChA := FALSE; (* Channel A isolated as faulty *)")
        a(f"END_IF;")
        a(f"IF tTimer_{tag}_AB >= {t['debounce']} AND tTimer_{tag}_BC >= {t['debounce']} AND tTimer_{tag}_CA < {t['debounce']} THEN")
        a(f"    bHealthy_{tag}_ChB := FALSE; (* Channel B isolated as faulty *)")
        a(f"END_IF;")
        a(f"IF tTimer_{tag}_BC >= {t['debounce']} AND tTimer_{tag}_CA >= {t['debounce']} AND tTimer_{tag}_AB < {t['debounce']} THEN")
        a(f"    bHealthy_{tag}_ChC := FALSE; (* Channel C isolated as faulty *)")
        a(f"END_IF;")
        a(f"IF tTimer_{tag}_AB >= {t['debounce']} AND tTimer_{tag}_BC >= {t['debounce']} AND tTimer_{tag}_CA >= {t['debounce']} THEN")
        a(f"    bHealthy_{tag}_ChA := FALSE; (* Catastrophic triad discrepancy *)")
        a(f"    bHealthy_{tag}_ChB := FALSE;")
        a(f"    bHealthy_{tag}_ChC := FALSE;")
        a(f"    bGeneralFaultTrip := TRUE;")
        a(f"END_IF;")
        a("")

        # 2oo3 Voting & Degradation
        a(f"(* 2oo3 Triple Modular Redundancy Voting and Bumpless Graceful Degradation *)")
        a(f"IF bHealthy_{tag}_ChA AND bHealthy_{tag}_ChB AND bHealthy_{tag}_ChC THEN")
        a(f"    (* All 3 channels healthy: True 2oo3 Median Selection *)")
        a(f"    IF ({t['inA']} >= {t['inB']} AND {t['inA']} <= {t['inC']}) OR ({t['inA']} >= {t['inC']} AND {t['inA']} <= {t['inB']}) THEN")
        a(f"        rEstimated_{tag}_RawVoted := {t['inA']};")
        a(f"    ELSIF ({t['inB']} >= {t['inA']} AND {t['inB']} <= {t['inC']}) OR ({t['inB']} >= {t['inC']} AND {t['inB']} <= {t['inA']}) THEN")
        a(f"        rEstimated_{tag}_RawVoted := {t['inB']};")
        a(f"    ELSE")
        a(f"        rEstimated_{tag}_RawVoted := {t['inC']};")
        a(f"    END_IF;")
        a(f"ELSIF bHealthy_{tag}_ChA AND bHealthy_{tag}_ChB AND NOT bHealthy_{tag}_ChC THEN")
        a(f"    (* Degraded 2-channel operation: Channel C isolated, averaging A and B *)")
        a(f"    rEstimated_{tag}_RawVoted := ({t['inA']} + {t['inB']}) * 0.5;")
        a(f"ELSIF bHealthy_{tag}_ChB AND bHealthy_{tag}_ChC AND NOT bHealthy_{tag}_ChA THEN")
        a(f"    (* Degraded 2-channel operation: Channel A isolated, averaging B and C *)")
        a(f"    rEstimated_{tag}_RawVoted := ({t['inB']} + {t['inC']}) * 0.5;")
        a(f"ELSIF bHealthy_{tag}_ChA AND bHealthy_{tag}_ChC AND NOT bHealthy_{tag}_ChB THEN")
        a(f"    (* Degraded 2-channel operation: Channel B isolated, averaging A and C *)")
        a(f"    rEstimated_{tag}_RawVoted := ({t['inA']} + {t['inC']}) * 0.5;")
        a(f"ELSIF bHealthy_{tag}_ChA AND NOT bHealthy_{tag}_ChB AND NOT bHealthy_{tag}_ChC THEN")
        a(f"    (* Simplex fallback operation: Only Channel A surviving *)")
        a(f"    rEstimated_{tag}_RawVoted := {t['inA']};")
        a(f"ELSIF bHealthy_{tag}_ChB AND NOT bHealthy_{tag}_ChA AND NOT bHealthy_{tag}_ChC THEN")
        a(f"    (* Simplex fallback operation: Only Channel B surviving *)")
        a(f"    rEstimated_{tag}_RawVoted := {t['inB']};")
        a(f"ELSIF bHealthy_{tag}_ChC AND NOT bHealthy_{tag}_ChA AND NOT bHealthy_{tag}_ChB THEN")
        a(f"    (* Simplex fallback operation: Only Channel C surviving *)")
        a(f"    rEstimated_{tag}_RawVoted := {t['inC']};")
        a(f"ELSE")
        a(f"    (* Zero surviving channels: Triad shutdown *)")
        a(f"    rEstimated_{tag}_RawVoted := {t['filtered']};")
        a(f"    bGeneralFaultTrip := TRUE;")
        a(f"END_IF;")
        a("")

        # Bumpless Rate Limiter Filter
        a(f"(* Bumpless Slew-Rate Limiting Filter to Prevent Control Step Transients During Degradation *)")
        a(f"IF ABS(rEstimated_{tag}_RawVoted - {t['filtered']}) > {t['slew']} THEN")
        a(f"    IF rEstimated_{tag}_RawVoted > {t['filtered']} THEN")
        a(f"        {t['filtered']} := {t['filtered']} + {t['slew']};")
        a(f"    ELSE")
        a(f"        {t['filtered']} := {t['filtered']} - {t['slew']};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    {t['filtered']} := rEstimated_{tag}_RawVoted;")
        a(f"END_IF;")
        a(f"{t['voted_out']} := {t['filtered']};")
        a("")

    # Also handle Formic acid triad
    a("(* --- Shroud Formic Acid Gas Concentration Triad (Infrared Absorption) [%] --- *)")
    a("rDelta_Formic_AB := ABS(rAtmosphere_FormicAcid_Conc_ChA - rAtmosphere_FormicAcid_Conc_ChB);")
    a("rDelta_Formic_BC := ABS(rAtmosphere_FormicAcid_Conc_ChB - rAtmosphere_FormicAcid_Conc_ChC);")
    a("rDelta_Formic_CA := ABS(rAtmosphere_FormicAcid_Conc_ChC - rAtmosphere_FormicAcid_Conc_ChA);")
    a("IF (rAtmosphere_FormicAcid_Conc_ChA >= rAtmosphere_FormicAcid_Conc_ChB AND rAtmosphere_FormicAcid_Conc_ChA <= rAtmosphere_FormicAcid_Conc_ChC) OR (rAtmosphere_FormicAcid_Conc_ChA >= rAtmosphere_FormicAcid_Conc_ChC AND rAtmosphere_FormicAcid_Conc_ChA <= rAtmosphere_FormicAcid_Conc_ChB) THEN")
    a("    rEstimated_FormicAcid_Voted := rAtmosphere_FormicAcid_Conc_ChA;")
    a("ELSIF (rAtmosphere_FormicAcid_Conc_ChB >= rAtmosphere_FormicAcid_Conc_ChA AND rAtmosphere_FormicAcid_Conc_ChB <= rAtmosphere_FormicAcid_Conc_ChC) OR (rAtmosphere_FormicAcid_Conc_ChB >= rAtmosphere_FormicAcid_Conc_ChC AND rAtmosphere_FormicAcid_Conc_ChB <= rAtmosphere_FormicAcid_Conc_ChA) THEN")
    a("    rEstimated_FormicAcid_Voted := rAtmosphere_FormicAcid_Conc_ChB;")
    a("ELSE")
    a("    rEstimated_FormicAcid_Voted := rAtmosphere_FormicAcid_Conc_ChC;")
    a("END_IF;")
    a("rFiltered_FormicAcid_Concentration := rEstimated_FormicAcid_Voted;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_tmr()
    print(f"Generated Phase 2 TMR logic: {len(content):,} characters")
