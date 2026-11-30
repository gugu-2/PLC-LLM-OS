"""
gen_p6_p7_safety_spc.py - Phase 6 Safety Instrumented System (SIS/SIF) Cat 4 PL e Interlocks
and Phase 7 Rolling 50-Panel SPC (Cp/Cpk) & 32-Bit Bit-Packed Industrial Telemetry Registers.
For FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.
"""

def generate_p6_p7():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)")
    lines.append("(*          HIGH-SPEED MICRO-SPARK ARC QUENCHING, SKID GROUNDING LOOP & EXPLOSION-PROOF TRIPS       *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    # SIF 1: Dual-Channel E-Stop & Safety Gate
    lines.append("(* SIF 01: Dual-Channel Emergency Stop & Enclosure Access Gate Cross-Monitoring *)")
    lines.append("IF (NOT bEmergencyStopDualCh_NC) OR (NOT bSafetyGateInterlock_NC) THEN")
    lines.append("    bSafetyTripInterlockOpen := TRUE;")
    lines.append("    rCmd_HighVoltageReference_kV := 0.0;    (* Immediate High-Voltage De-Energization *)")
    lines.append("    rCmd_DosingServoPumpSpeed_rpm := 0.0;   (* Immediate Paint Flow Cutoff *)")
    lines.append("    rCmd_TurbineDriveAirValve_bar := 0.0;   (* Immediate Spindle Drive Air Cutoff *)")
    lines.append("    rCmd_TurbineBrakingAirValve_bar := 5.0; (* Full Dynamic Braking Counter-Thrust *)")
    lines.append("END_IF;")
    lines.append("")

    # SIF 2: Micro-Spark Pre-Arc Quenching (dI/dt)
    lines.append("(* SIF 02: High-Speed Micro-Spark Pre-Arc Quenching Circuit (< 150 us Reaction Time) *)")
    lines.append("(* Detect Pre-Discharge Ionization Current Surge or Critical di/dt Slew *)")
    lines.append("IF (rHighVoltageSparkRate_di_dt > 12.5) OR (rElectrostaticCurrent_uA > 225.0) THEN")
    lines.append("    bSif_ThyristorCrowbarFired := TRUE;")
    lines.append("    bSparkArcQuenchTriggered := TRUE;")
    lines.append("    rCmd_HighVoltageReference_kV := 0.0; (* Thyristor Short to Earth *)")
    lines.append("    rSif_ArcQuenchRecoveryTimer_s := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Micro-Spark Recovery Holdoff Timer *)")
    lines.append("IF bSif_ThyristorCrowbarFired THEN")
    lines.append("    rSif_ArcQuenchRecoveryTimer_s := rSif_ArcQuenchRecoveryTimer_s + dt_s;")
    lines.append("    IF rSif_ArcQuenchRecoveryTimer_s >= 0.250 THEN")
    lines.append("        (* Recover High-Voltage After 250ms Spark Suppression Window *)")
    lines.append("        bSif_ThyristorCrowbarFired := FALSE;")
    lines.append("        bSparkArcQuenchTriggered := FALSE;")
    lines.append("        rSif_ArcQuenchRecoveryTimer_s := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 3: Skid Earth Ground Impedance Loop Tester
    lines.append("(* SIF 03: Vehicle Chassis Grounding Dedicated Impedance Loop Interlock (< 10 Ohm) *)")
    lines.append("IF (rSkidGroundResistance_Ohm > 10.0) OR (NOT bSkidGroundClampVerified) THEN")
    lines.append("    bSif_SkidGroundImpedanceFault := TRUE;")
    lines.append("    bSafetyTripInterlockOpen := TRUE;")
    lines.append("    rCmd_HighVoltageReference_kV := 0.0; (* Inhibit Electrostatics on Floating Car Body *)")
    lines.append("ELSE")
    lines.append("    bSif_SkidGroundImpedanceFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 4: Aerostatic Spindle Air Bearing Minimum Pressure Interlock
    lines.append("(* SIF 04: Aerostatic Porous Air Bearing Supply Pressure Interlock (Prevent Metal Seizure) *)")
    lines.append("IF rBearingAirSupplyPress_bar < 4.8 THEN")
    lines.append("    bSafetyTripInterlockOpen := TRUE;")
    lines.append("    rCmd_TurbineDriveAirValve_bar := 0.0;")
    lines.append("    rCmd_TurbineBrakingAirValve_bar := 5.0;")
    lines.append("    rCmd_DosingServoPumpSpeed_rpm := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 5: Combustible Solvent Vapor LEL Flame-Proof Interlock
    lines.append("(* SIF 05: Combustible Solvent Vapor Explosion-Proof Interlock (> 20% LEL) *)")
    lines.append("IF rLelVaporConcentration_PctLEL > 20.0 THEN")
    lines.append("    bSif_CombustibleVaporTrip := TRUE;")
    lines.append("    bSafetyTripInterlockOpen := TRUE;")
    lines.append("    rCmd_HighVoltageReference_kV := 0.0;")
    lines.append("    rCmd_DosingServoPumpSpeed_rpm := 0.0;")
    lines.append("    rCmd_BoothDowndraftFanVfd_Hz := 60.0; (* Maximum Exhaust Ventilation Purge *)")
    lines.append("ELSE")
    lines.append("    bSif_CombustibleVaporTrip := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 6: Purge Funnel Position Docking Interlock
    lines.append("(* SIF 06: Purge Funnel Docking Safety Position *)")
    lines.append("IF bColorChangeCycleActive AND (NOT bPurgeDockPositionEngaged) THEN")
    lines.append("    bSif_PurgeDockMismatch := TRUE;")
    lines.append("    bCmd_SolventFlushValve := FALSE; (* Inhibit Solvent Discharge Outside Dock *)")
    lines.append("    bCmd_ChopAirPulseValve := FALSE;")
    lines.append("ELSE")
    lines.append("    bSif_PurgeDockMismatch := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Phase 7 SPC and Telemetry
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 7: ROLLING 50-PANEL STATISTICAL PROCESS CONTROL (SPC Cp / Cpk) & BIT-PACKED TELEMETRY         *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")
    lines.append("(* Register Sample into 50-Panel Circular FIFO on Coating Completion Edge *)")
    lines.append("IF (ePackMLCurrentState = 5) AND (ePackMLPreviousState = 4) THEN")
    lines.append("    spc_Buffer_WetFilm[nSpc_BufferIndex] := rEst_WetFilmThickness_um;")
    lines.append("    spc_Buffer_FlowRate[nSpc_BufferIndex] := rVoted_PaintFlow_cc_min;")
    lines.append("    spc_Buffer_TurbineSpeed[nSpc_BufferIndex] := rVoted_TurbineSpeed_rpm;")
    lines.append("    nSpc_BufferIndex := nSpc_BufferIndex + 1;")
    lines.append("    IF nSpc_BufferIndex > 50 THEN")
    lines.append("        nSpc_BufferIndex := 1; (* Wrap Around Circular Pointer *)")
    lines.append("    END_IF;")
    lines.append("    IF nSpc_SampleCount < 50 THEN")
    lines.append("        nSpc_SampleCount := nSpc_SampleCount + 1;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Compute 50-Panel Rolling Statistical Mean *)")
    lines.append("rSpc_SumAccum := 0.0;")
    for i in range(1, 51):
        lines.append(f"rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[{i}];")
    lines.append("rSpc_WetFilmMean_um := rSpc_SumAccum / 50.0;")
    lines.append("")

    lines.append("(* Compute 50-Panel Second-Moment Sample Variance *)")
    lines.append("rSpc_VarianceAccum := 0.0;")
    for i in range(1, 51):
        lines.append(f"rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[{i}] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[{i}] - rSpc_WetFilmMean_um));")
    lines.append("rSpc_VarianceAccum := rSpc_VarianceAccum / 49.0;")
    lines.append("")

    lines.append("(* Newton-Raphson 4th-Order Square Root Approximation for Standard Deviation *)")
    lines.append("IF rSpc_VarianceAccum > 0.0001 THEN")
    lines.append("    rSpc_WetFilmSigma_um := rSpc_VarianceAccum * 0.5; (* Initial Guess *)")
    for nr in range(1, 5):
        lines.append(f"    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration {nr} *)")
    lines.append("ELSE")
    lines.append("    rSpc_WetFilmSigma_um := 0.01;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Process Capability Metrics (Cp and Cpk) *)")
    lines.append("IF rSpc_WetFilmSigma_um > 0.005 THEN")
    lines.append("    rSpc_CapabilityCp := (rSpc_Usl_WetFilm_um - rSpc_Lsl_WetFilm_um) / (6.0 * rSpc_WetFilmSigma_um);")
    lines.append("    (* Cpk Evaluation: Minimum of Upper and Lower Capability Tails *)")
    lines.append("    IF (rSpc_Usl_WetFilm_um - rSpc_WetFilmMean_um) < (rSpc_WetFilmMean_um - rSpc_Lsl_WetFilm_um) THEN")
    lines.append("        rSpc_CapabilityCpk := (rSpc_Usl_WetFilm_um - rSpc_WetFilmMean_um) / (3.0 * rSpc_WetFilmSigma_um);")
    lines.append("    ELSE")
    lines.append("        rSpc_CapabilityCpk := (rSpc_WetFilmMean_um - rSpc_Lsl_WetFilm_um) / (3.0 * rSpc_WetFilmSigma_um);")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rSpc_CapabilityCp := 2.0;")
    lines.append("    rSpc_CapabilityCpk := 2.0;")
    lines.append("END_IF;")
    lines.append("")

    # Bit-packed Telemetry Words
    lines.append("(* ==================== 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS ==================== *)")
    lines.append("dwTelemetryStatus_Word1 := 16#00000000;")
    lines.append("IF bSupervisoryEnable            THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000001; END_IF;")
    lines.append("IF bAutoModePermissive           THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000002; END_IF;")
    lines.append("IF bSystemReadyToPaint           THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000004; END_IF;")
    lines.append("IF bElectrostaticActive          THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000008; END_IF;")
    lines.append("IF bSparkArcQuenchTriggered      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000010; END_IF;")
    lines.append("IF bColorChangeCycleActive       THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000020; END_IF;")
    lines.append("IF bTmrDegradedModeActive        THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000040; END_IF;")
    lines.append("IF bSafetyTripInterlockOpen      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000080; END_IF;")
    lines.append("IF bSkidGroundClampVerified      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000100; END_IF;")
    lines.append("IF bPurgeDockPositionEngaged     THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000200; END_IF;")
    lines.append("IF (rBearingAirSupplyPress_bar >= 4.8) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000400; END_IF;")
    lines.append("IF (rVoted_BoothDowndraft_m_s >= 0.30) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000800; END_IF;")
    lines.append("IF (rLelVaporConcentration_PctLEL <= 15.0) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00001000; END_IF;")
    lines.append("IF (rCmd_TurbineDriveAirValve_bar > 0.5) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00002000; END_IF;")
    lines.append("IF (rCmd_TurbineBrakingAirValve_bar > 0.5) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00004000; END_IF;")
    lines.append("IF (rCmd_DosingServoPumpSpeed_rpm > 1.0) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00008000; END_IF;")
    lines.append("dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR SHL(INT_TO_DWORD(nActiveColorChannel), 16);")
    lines.append("")

    lines.append("dwTelemetryStatus_Word2 := 16#00000000;")
    lines.append("dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR INT_TO_DWORD(ePackMLCurrentState);")
    lines.append("dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR SHL(INT_TO_DWORD(eColorChangeStep), 8);")
    lines.append("dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR SHL(INT_TO_DWORD(iFirstOut_AlarmID), 16);")
    lines.append("")

    # Bit-packed Alarm Word 1 (Alarms 1..32)
    lines.append("(* Bit-Packed ISA-18.2 Latched Alarms 01..32 *)")
    lines.append("dwAlarmStatus_Word1 := 16#00000000;")
    for alm_idx in range(1, 33):
        mask = 1 << (alm_idx - 1)
        hex_str = f"16#{mask:08X}"
        lines.append(f"IF Alm_Latched[{alm_idx}] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR {hex_str}; END_IF;")
    lines.append("")

    # Bit-packed Alarm Word 2 (Alarms 33..64)
    lines.append("(* Bit-Packed ISA-18.2 Latched Alarms 33..64 *)")
    lines.append("dwAlarmStatus_Word2 := 16#00000000;")
    for alm_idx in range(33, 65):
        mask = 1 << (alm_idx - 33)
        hex_str = f"16#{mask:08X}"
        lines.append(f"IF Alm_Latched[{alm_idx}] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR {hex_str}; END_IF;")
    lines.append("")

    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p6_p7()
    print(f"Generated Phase 6 & 7: {len(content)} characters, {len(content.splitlines())} lines")
    with open("scratch/bell_atomizer_paint/phase6_7.st", "w", encoding="utf-8") as f:
        f.write(content)
