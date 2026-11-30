"""
scratch/semicon_cmp/cmp_p2_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 6 distinct sensor triads with complete voting logic, pairwise discrepancy timing,
hardware fault overrides, bumpless degradation (3 healthy -> 2oo3 median, 2 healthy -> 1oo2 mean,
1 healthy -> single channel hold, 0 healthy -> safety trip), and engineering unit conversions.
"""

def generate_phase2_tmr() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION")
    lines.append("  COVERS 6 CRITICAL PROCESS SENSOR TRIADS:")
    lines.append("    1. IN-SITU EDDY CURRENT RESONANT COIL FREQUENCY & LIFTOFF [kHz, um -> nm]")
    lines.append("    2. IN-SITU OPTICAL REFLECTOMETRY SPECTROMETER INTENSITY & FRINGE PEAK [%, nm]")
    lines.append("    3. POLISHING PAD SURFACE MULTI-POINT INFRARED PYROMETERS [deg C]")
    lines.append("    4. PLATEN DIRECT-DRIVE ELECTROMAGNETIC TORQUE SENSORS [Nm]")
    lines.append("    5. SLURRY CHEMICAL DELIVERY CORIOLIS MASS FLOWMETERS [mL/min]")
    lines.append("    6. MULTI-ZONE CARRIER HEAD MEMBRANE PRESSURE TRANSDUCERS (ZONE 1) [kPa]")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("")
    
    # Initialization of discrepancy limits
    lines.append("(* Step 1.1: Initialize Triad Discrepancy Threshold Limits *)")
    lines.append("rTMR_EddySensor_DiscrepancyLimit := 8.5;     (* Eddy frequency tolerance: 8.5 kHz *)")
    lines.append("rTMR_Spectro_DiscrepancyLimit    := 5.0;     (* Optical reflectance tolerance: 5.0 % *)")
    lines.append("rTMR_PadTemp_DiscrepancyLimit    := 3.0;     (* Pad surface temperature tolerance: 3.0 deg C *)")
    lines.append("rTMR_PlatenTorque_DiscrepancyLimit := 25.0; (* Platen spindle torque tolerance: 25.0 Nm *)")
    lines.append("rTMR_SlurryFlow_DiscrepancyLimit := 15.0;   (* Slurry dispense flow tolerance: 15.0 mL/min *)")
    lines.append("rTMR_Zone1Pres_DiscrepancyLimit  := 2.5;    (* Carrier Zone 1 pressure tolerance: 2.5 kPa *)")
    lines.append("")
    
    # Definition of triads
    triads = [
        {
            "tag": "EddySensor",
            "name": "In-Situ Eddy Current Resonant Coil",
            "cha": "rEddyCurrentRawFreq_ChA",
            "chb": "rEddyCurrentRawFreq_ChB",
            "chc": "rEddyCurrentRawFreq_ChC",
            "fa": "bEddySensorDiagnosticFault_ChA",
            "fb": "bEddySensorDiagnosticFault_ChB",
            "fc": "bEddySensorDiagnosticFault_ChC",
            "unit": "kHz",
            "max_skew_time": "T#200MS"
        },
        {
            "tag": "Spectro",
            "name": "In-Situ Optical Reflectometry Spectrometer",
            "cha": "rSpectroIntensity_ChA",
            "chb": "rSpectroIntensity_ChB",
            "chc": "rSpectroIntensity_ChC",
            "fa": "bSpectroDiagnosticFault_ChA",
            "fb": "bSpectroDiagnosticFault_ChB",
            "fc": "bSpectroDiagnosticFault_ChC",
            "unit": "%",
            "max_skew_time": "T#250MS"
        },
        {
            "tag": "PadTemp",
            "name": "Polishing Pad Surface Infrared Pyrometer",
            "cha": "rPadTempPyrometer_ChA",
            "chb": "rPadTempPyrometer_ChB",
            "chc": "rPadTempPyrometer_ChC",
            "fa": "bPadPyrometerFault_ChA",
            "fb": "bPadPyrometerFault_ChB",
            "fc": "bPadPyrometerFault_ChC",
            "unit": "deg C",
            "max_skew_time": "T#300MS"
        },
        {
            "tag": "PlatenTorque",
            "name": "Platen Direct-Drive Motor Torque",
            "cha": "rPlatenTorqueFeedback_ChA",
            "chb": "rPlatenTorqueFeedback_ChB",
            "chc": "rPlatenTorqueFeedback_ChC",
            "fa": "bPlatenDriveFault_ChA",
            "fb": "bPlatenDriveFault_ChB",
            "fc": "bPlatenDriveFault_ChC",
            "unit": "Nm",
            "max_skew_time": "T#150MS"
        },
        {
            "tag": "SlurryFlow",
            "name": "Slurry Chemical Delivery Coriolis Flowmeter",
            "cha": "rSlurryFlowRate_ChA",
            "chb": "rSlurryFlowRate_ChB",
            "chc": "rSlurryFlowRate_ChC",
            "fa": "bSlurryFlowmeterFault_ChA",
            "fb": "bSlurryFlowmeterFault_ChB",
            "fc": "bSlurryFlowmeterFault_ChC",
            "unit": "mL/min",
            "max_skew_time": "T#250MS"
        },
        {
            "tag": "Zone1Pres",
            "name": "Carrier Head Zone 1 (Center) Pressure Barometers",
            "cha": "rZone1PressureFeedback_ChA",
            "chb": "rZone1PressureFeedback_ChB",
            "chc": "rZone1PressureFeedback_ChC",
            "fa": "FALSE",
            "fb": "FALSE",
            "fc": "FALSE",
            "unit": "kPa",
            "max_skew_time": "T#150MS"
        }
    ]
    
    for idx, t in enumerate(triads, 1):
        tag = t["tag"]
        name = t["name"]
        cha = t["cha"]
        chb = t["chb"]
        chc = t["chc"]
        fa = t["fa"]
        fb = t["fb"]
        fc = t["fc"]
        unit = t["unit"]
        skew = t["max_skew_time"]
        
        lines.append(f"(* ========================================================================= *)")
        lines.append(f"(* TRIAD {idx}: {name.upper()} [{unit}] *)")
        lines.append(f"(* ========================================================================= *)")
        
        # Pairwise differences
        lines.append(f"rTMR_{tag}_DiffAB := ABS({cha} - {chb});")
        lines.append(f"rTMR_{tag}_DiffBC := ABS({chb} - {chc});")
        lines.append(f"rTMR_{tag}_DiffCA := ABS({chc} - {cha});")
        lines.append("")
        
        # Discrepancy Timer AB
        lines.append(f"IF rTMR_{tag}_DiffAB > rTMR_{tag}_DiscrepancyLimit THEN")
        lines.append(f"    tTMR_{tag}_TimerAB := tTMR_{tag}_TimerAB + T#10MS;")
        lines.append(f"    IF tTMR_{tag}_TimerAB >= {skew} THEN")
        lines.append(f"        bTMR_{tag}_DiscrepancyFaultAB := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tTMR_{tag}_TimerAB := T#0MS;")
        lines.append(f"    IF bMasterReset THEN")
        lines.append(f"        bTMR_{tag}_DiscrepancyFaultAB := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Discrepancy Timer BC
        lines.append(f"IF rTMR_{tag}_DiffBC > rTMR_{tag}_DiscrepancyLimit THEN")
        lines.append(f"    tTMR_{tag}_TimerBC := tTMR_{tag}_TimerBC + T#10MS;")
        lines.append(f"    IF tTMR_{tag}_TimerBC >= {skew} THEN")
        lines.append(f"        bTMR_{tag}_DiscrepancyFaultBC := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tTMR_{tag}_TimerBC := T#0MS;")
        lines.append(f"    IF bMasterReset THEN")
        lines.append(f"        bTMR_{tag}_DiscrepancyFaultBC := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Discrepancy Timer CA
        lines.append(f"IF rTMR_{tag}_DiffCA > rTMR_{tag}_DiscrepancyLimit THEN")
        lines.append(f"    tTMR_{tag}_TimerCA := tTMR_{tag}_TimerCA + T#10MS;")
        lines.append(f"    IF tTMR_{tag}_TimerCA >= {skew} THEN")
        lines.append(f"        bTMR_{tag}_DiscrepancyFaultCA := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tTMR_{tag}_TimerCA := T#0MS;")
        lines.append(f"    IF bMasterReset THEN")
        lines.append(f"        bTMR_{tag}_DiscrepancyFaultCA := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Channel Fault Isolation
        lines.append(f"(* Channel Fault Isolation for {name} *)")
        lines.append(f"bTMR_{tag}_ChA_Faulted := (bTMR_{tag}_DiscrepancyFaultAB AND bTMR_{tag}_DiscrepancyFaultCA) OR {fa};")
        lines.append(f"bTMR_{tag}_ChB_Faulted := (bTMR_{tag}_DiscrepancyFaultAB AND bTMR_{tag}_DiscrepancyFaultBC) OR {fb};")
        lines.append(f"bTMR_{tag}_ChC_Faulted := (bTMR_{tag}_DiscrepancyFaultBC AND bTMR_{tag}_DiscrepancyFaultCA) OR {fc};")
        lines.append("")
        
        # Count Healthy Channels
        lines.append(f"iTMR_{tag}_HealthyCount := 3;")
        lines.append(f"IF bTMR_{tag}_ChA_Faulted THEN")
        lines.append(f"    iTMR_{tag}_HealthyCount := iTMR_{tag}_HealthyCount - 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF bTMR_{tag}_ChB_Faulted THEN")
        lines.append(f"    iTMR_{tag}_HealthyCount := iTMR_{tag}_HealthyCount - 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF bTMR_{tag}_ChC_Faulted THEN")
        lines.append(f"    iTMR_{tag}_HealthyCount := iTMR_{tag}_HealthyCount - 1;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Bumpless Voting Logic
        lines.append(f"(* Bumpless Voting Logic for {name} *)")
        lines.append(f"IF iTMR_{tag}_HealthyCount = 3 THEN")
        lines.append(f"    (* Nominal 2oo3 Median Selection *)")
        lines.append(f"    IF (({cha} >= {chb}) AND ({cha} <= {chc})) OR (({cha} >= {chc}) AND ({cha} <= {chb})) THEN")
        lines.append(f"        rTMR_{tag}_VotedValue := {cha};")
        lines.append(f"    ELSIF (({chb} >= {cha}) AND ({chb} <= {chc})) OR (({chb} >= {chc}) AND ({chb} <= {cha})) THEN")
        lines.append(f"        rTMR_{tag}_VotedValue := {chb};")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{tag}_VotedValue := {chc};")
        lines.append(f"    END_IF;")
        lines.append(f"    bTMR_{tag}_DegradedMode := FALSE;")
        lines.append(f"    bTMR_{tag}_TriadTripFault := FALSE;")
        lines.append(f"ELSIF iTMR_{tag}_HealthyCount = 2 THEN")
        lines.append(f"    (* Degraded 1oo2 Midpoint Selection *)")
        lines.append(f"    IF (NOT bTMR_{tag}_ChA_Faulted) AND (NOT bTMR_{tag}_ChB_Faulted) THEN")
        lines.append(f"        rTMR_{tag}_VotedValue := ({cha} + {chb}) * 0.5;")
        lines.append(f"    ELSIF (NOT bTMR_{tag}_ChB_Faulted) AND (NOT bTMR_{tag}_ChC_Faulted) THEN")
        lines.append(f"        rTMR_{tag}_VotedValue := ({chb} + {chc}) * 0.5;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{tag}_VotedValue := ({cha} + {chc}) * 0.5;")
        lines.append(f"    END_IF;")
        lines.append(f"    bTMR_{tag}_DegradedMode := TRUE;")
        lines.append(f"    bTMR_{tag}_TriadTripFault := FALSE;")
        lines.append(f"ELSIF iTMR_{tag}_HealthyCount = 1 THEN")
        lines.append(f"    (* Critical Single-Channel Fallback *)")
        lines.append(f"    IF NOT bTMR_{tag}_ChA_Faulted THEN")
        lines.append(f"        rTMR_{tag}_VotedValue := {cha};")
        lines.append(f"    ELSIF NOT bTMR_{tag}_ChB_Faulted THEN")
        lines.append(f"        rTMR_{tag}_VotedValue := {chb};")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{tag}_VotedValue := {chc};")
        lines.append(f"    END_IF;")
        lines.append(f"    bTMR_{tag}_DegradedMode := TRUE;")
        lines.append(f"    bTMR_{tag}_TriadTripFault := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Total Redundancy Exhaustion - Triad Trip *)")
        lines.append(f"    bTMR_{tag}_TriadTripFault := TRUE;")
        lines.append(f"    bTMR_{tag}_DegradedMode := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    # Physical conversion and final telemetry mapping
    lines.append("(* ========================================================================= *)")
    lines.append("(* STEP 1.3: PHYSICAL CALIBRATION & IN-SITU ENDPOINT SIGNAL PROCESSING       *)")
    lines.append("(* ========================================================================= *)")
    lines.append("(* Eddy Current: Resonant Frequency & Liftoff to Copper Film Thickness [nm] *)")
    lines.append("(* Calibration polynomial: Thickness = c0 + c1*DeltaF + c2*(DeltaF)^2 + c_liftoff*(Liftoff - 1500) *)")
    lines.append("rVotedEddyThickness_nm := 1250.0 - (rTMR_EddySensor_VotedValue - 100.0) * 14.25")
    lines.append("                         + (rTMR_EddySensor_VotedValue - 100.0) * (rTMR_EddySensor_VotedValue - 100.0) * 0.045")
    lines.append("                         - (rEddyCurrentLiftoff_ChA - 1500.0) * 0.125;")
    lines.append("IF rVotedEddyThickness_nm < 0.0 THEN")
    lines.append("    rVotedEddyThickness_nm := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Optical Reflectometry: Peak Reflection Intensity & Fringe Wavelength *)")
    lines.append("rVotedSpectroReflectance_pct := rTMR_Spectro_VotedValue;")
    lines.append("rVotedPadTemp_degC           := rTMR_PadTemp_VotedValue;")
    lines.append("rVotedPlatenTorque_Nm        := rTMR_PlatenTorque_VotedValue;")
    lines.append("rVotedSlurryFlow_mL_min      := rTMR_SlurryFlow_VotedValue;")
    lines.append("rVotedZone1Pres_kPa          := rTMR_Zone1Pres_VotedValue;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_tmr()
    print(f"Generated Phase 2 TMR: {len(content):,} characters, {len(content.splitlines()):,} lines")
