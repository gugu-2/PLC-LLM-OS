# scratch/brewery_lauter_tun_rake/gen_p7_telemetry.py
"""
Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Rolling 50-Brew SPC Cpk Engine
System: Heavy Industrial Commercial Brewhouse 12-Meter Diameter Lauter Tun
"""

def generate_telemetry():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-BREW SPC Cpk ENGINE                        *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* Step 7.1: SCADA 32-Bit Status Words Bit-Packing *)")
    a("dwTelemetryWord1 := 16#00000000;")
    a("dwTelemetryWord1 := dwTelemetryWord1 OR SHL(INT_TO_DWORD(iPackMLState), 0);")
    a("dwTelemetryWord1 := dwTelemetryWord1 OR SHL(INT_TO_DWORD(iLauterSubPhase), 8);")
    a("IF bLauterTunReady THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00010000; END_IF;")
    a("IF bLauterTunRunning THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00020000; END_IF;")
    a("IF bLauterTunComplete THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00040000; END_IF;")
    a("IF bLauterTunAborted THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00080000; END_IF;")
    a("IF bLauterTunHeld THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00100000; END_IF;")
    a("IF bSafetySystemHealthy THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00200000; END_IF;")
    a("IF bEmergencyStopTripped THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00400000; END_IF;")
    a("IF bGravitySiphonDecoupleActive THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00800000; END_IF;")
    a("IF bRakeGrainFluffingProfileActive THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#01000000; END_IF;")
    a("IF bPlowSequenceActive THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#02000000; END_IF;")
    a("")

    a("dwTelemetryWord2 := 16#00000000;")
    a("IF (rWortRunoffPumpVFD_Pct > 1.0) THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000001; END_IF;")
    a("IF (rMasterRunoffThrottlingValve_Pct > 5.0) THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000002; END_IF;")
    a("IF bVorlaufRecircValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000004; END_IF;")
    a("IF bKettleTransferValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000008; END_IF;")
    a("IF bWortUnderletPrefillValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000010; END_IF;")
    a("IF bRakeDriveForwardRunCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000020; END_IF;")
    a("IF bRakeDriveReverseRotationCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000040; END_IF;")
    a("IF bSpargeSprayRing1_InnerCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000080; END_IF;")
    a("IF bSpargeSprayRing2_MidCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000100; END_IF;")
    a("IF bSpargeSprayRing3_OuterCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000200; END_IF;")
    a("IF bSpentGrainPlowDoor1_Cmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000400; END_IF;")
    a("IF bSpentGrainPlowDoor2_Cmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000800; END_IF;")
    a("IF bSpentGrainSiloConveyorPermissive THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00001000; END_IF;")
    a("IF bCIPSupplyValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00002000; END_IF;")
    a("IF bCIPUnderletFlushValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00004000; END_IF;")
    a("IF bCIPRotarySprayHeadCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00008000; END_IF;")
    a("")

    a("dwTelemetryWord3 := 16#00000000; (* 2oo3 TMR Health Bitfield *)")
    triads_names = ["DiffPress", "SpargeTemp", "RunoffFlow", "Turbidity", "RakeHeight", "RakeSpeed", "HydraulicPress", "WortExtract"]
    for idx, tname in enumerate(triads_names):
        shift = idx * 3
        a(f"dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_{tname}_HealthStatus), {shift});")
    a("")

    a("dwTelemetryWord4 := 16#00000000; (* 18-Zone Manifold Isolation Flags *)")
    for z in range(1, 19):
        shift = z - 1
        a(f"IF bZoneIsolatedFlag_{z} THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, {shift}); END_IF;")
    a("")

    a("(* Step 7.2: Overall Brewhouse Malt Extract Recovery Efficiency Calculation *)")
    a("IF (rRecipeGristMassKg > 1000.0) AND (rAccumulatedRunoffVolume_HL > 10.0) THEN")
    a("    (* Total extract mass recovered = Volume * 100 * Density(Plato) * Plato / 100 *)")
    a("    rCalculatedExtractRecovery_Pct := ((rAccumulatedRunoffVolume_HL * 100.0 * (1.0 + (0.004 * rVotedWortExtract_Plato)) * (rVotedWortExtract_Plato * 0.01)) / (rRecipeGristMassKg * 0.785)) * 100.0;")
    a("    IF (rCalculatedExtractRecovery_Pct < 40.0) THEN rCalculatedExtractRecovery_Pct := 40.0; END_IF;")
    a("    IF (rCalculatedExtractRecovery_Pct > 98.0) THEN rCalculatedExtractRecovery_Pct := 98.0; END_IF;")
    a("ELSE")
    a("    rCalculatedExtractRecovery_Pct := 0.0;")
    a("END_IF;")
    a("")

    a("(* Step 7.3: Rolling 50-Brew Statistical Process Control (SPC) Cpk Engine *)")
    a("IF (iPackMLState = 16) AND (iLauterSubPhasePrevious <> 16) THEN")
    a("    (* Batch completion edge detected: Push newest brew metrics into rolling 50-brew historical array *)")
    a("    iSPC_BrewCounter := iSPC_BrewCounter + 1;")
    for i in range(50, 1, -1):
        a(f"    rSPC_TurbidityHistory_{i} := rSPC_TurbidityHistory_{i-1};")
        a(f"    rSPC_DurationHistory_{i} := rSPC_DurationHistory_{i-1};")
        a(f"    rSPC_ExtractYieldHistory_{i} := rSPC_ExtractYieldHistory_{i-1};")
    a("    rSPC_TurbidityHistory_1 := rVotedTurbidity_EBC;")
    a("    rSPC_DurationHistory_1 := rLauteringDurationMinutes;")
    a("    rSPC_ExtractYieldHistory_1 := rCalculatedExtractRecovery_Pct;")
    a("END_IF;")
    a("iLauterSubPhasePrevious := iPackMLState;")
    a("")

    a("(* Rolling Mean Calculations across 50 Historical Batches *)")
    sum_turb = " + ".join([f"rSPC_TurbidityHistory_{i}" for i in range(1, 51)])
    sum_dur = " + ".join([f"rSPC_DurationHistory_{i}" for i in range(1, 51)])
    sum_yld = " + ".join([f"rSPC_ExtractYieldHistory_{i}" for i in range(1, 51)])
    a(f"rSPC_Turbidity_Mean := ({sum_turb}) * 0.02;")
    a(f"rSPC_Duration_Mean := ({sum_dur}) * 0.02;")
    a(f"rSPC_Yield_Mean := ({sum_yld}) * 0.02;")
    a("")

    a("(* Rolling Variance & Standard Deviation Calculations *)")
    var_turb = " + ".join([f"((rSPC_TurbidityHistory_{i} - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_{i} - rSPC_Turbidity_Mean))" for i in range(1, 51)])
    var_dur = " + ".join([f"((rSPC_DurationHistory_{i} - rSPC_Duration_Mean) * (rSPC_DurationHistory_{i} - rSPC_Duration_Mean))" for i in range(1, 51)])
    var_yld = " + ".join([f"((rSPC_ExtractYieldHistory_{i} - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_{i} - rSPC_Yield_Mean))" for i in range(1, 51)])
    a(f"rSPC_Turbidity_Variance := ({var_turb}) / 49.0;")
    a(f"rSPC_Duration_StdDev := SQRT(MAX(0.01, ({var_dur}) / 49.0));")
    a(f"rSPC_Yield_StdDev := SQRT(MAX(0.01, ({var_yld}) / 49.0));")
    a("rSPC_Turbidity_StdDev := SQRT(MAX(0.001, rSPC_Turbidity_Variance));")
    a("")

    a("(* Process Capability Indices (Cp, Cpk) Calculations *)")
    a("(* Turbidity USL = 12.0 EBC, Lower boundary = 0.0 EBC *)")
    a("rSPC_Turbidity_Cp := 12.0 / (6.0 * rSPC_Turbidity_StdDev);")
    a("rSPC_Turbidity_Cpk := (12.0 - rSPC_Turbidity_Mean) / (3.0 * rSPC_Turbidity_StdDev);")
    a("")
    a("(* Lautering Duration USL = 120.0 min, LSL = 75.0 min *)")
    a("rSPC_Duration_Cpk := MIN((120.0 - rSPC_Duration_Mean) / (3.0 * rSPC_Duration_StdDev), (rSPC_Duration_Mean - 75.0) / (3.0 * rSPC_Duration_StdDev));")
    a("")
    a("(* Extract Recovery Yield USL = 86.0 %, LSL = 72.0 % *)")
    a("rSPC_Yield_Cpk := MIN((86.0 - rSPC_Yield_Mean) / (3.0 * rSPC_Yield_StdDev), (rSPC_Yield_Mean - 72.0) / (3.0 * rSPC_Yield_StdDev));")
    a("")
    a("END_FUNCTION_BLOCK")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_telemetry()
    print(f"gen_p7_telemetry generated: {len(txt):,} characters, {len(txt.splitlines()):,} lines")
