(* =================================================================================================== *)
(* PHASE 1: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)
(* Dual-Channel Redundant Cross-Monitoring, 15 ms Discrepancy Debounce & Fast Hydraulic Gap Opening    *)
(* =================================================================================================== *)

IF NOT bEnable THEN
    bSIF_EmergencyGapTripActive  := TRUE;
    bSIF_FastDumpSolenoidsActive := TRUE;
    bSIF_MillEmergencyCoastActive:= TRUE;
    bSIF_SafetySystemHealthy     := FALSE;
    dwSIF_FaultDiagnosticCode    := 16#00000001; (* Bit 0: Block Disabled *)
    RETURN;
END_IF;

(* --- CHANNEL A & CHANNEL B DISCREPANCY CROSS-MONITORING --- *)
(* 1. Emergency Stop Dual-Channel Consistency Check *)
IF (bSafetyEmergencyStop_ChA XOR bSafetyEmergencyStop_ChB) THEN
    fSIF_EstopDiscrepTimer := fSIF_EstopDiscrepTimer + fCycleTime_dt;
    IF fSIF_EstopDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_EstopDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_EstopDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_EstopDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 2. Perimeter Interlock Gates Dual-Channel Consistency Check *)
IF (bSafetyGatesClosed_ChA XOR bSafetyGatesClosed_ChB) THEN
    fSIF_GateDiscrepTimer := fSIF_GateDiscrepTimer + fCycleTime_dt;
    IF fSIF_GateDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_GateDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_GateDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_GateDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 3. Emergency Fast-Opening Hydraulic Accumulator Pressure Switches Check *)
IF (bHydraulicAccumOk_ChA XOR bHydraulicAccumOk_ChB) THEN
    fSIF_AccumDiscrepTimer := fSIF_AccumDiscrepTimer + fCycleTime_dt;
    IF fSIF_AccumDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_AccumDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_AccumDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_AccumDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Strip Cobble Optical / Radar High-Speed Transducer Consistency Check *)
IF (bStripCobbleTrip_ChA XOR bStripCobbleTrip_ChB) THEN
    fSIF_CobbleDiscrepTimer := fSIF_CobbleDiscrepTimer + fCycleTime_dt;
    IF fSIF_CobbleDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_CobbleDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_CobbleDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_CobbleDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 5. Roll Bite Mechanical Jam & Motor Locked Rotor Overload Check *)
IF (bRollBiteJamTrip_ChA XOR bRollBiteJamTrip_ChB) THEN
    fSIF_JamDiscrepTimer := fSIF_JamDiscrepTimer + fCycleTime_dt;
    IF fSIF_JamDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_JamDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_JamDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_JamDiscrepFault := FALSE;
    END_IF;
END_IF;

(* Stand F1 to F7 Hydraulic Cylinder High-Pressure Burst Protection *)
(* Stand F1 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF1_CylPressure_Cap_DS > 330.0) OR (fF1_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF1_RollForceLoadCell_DS > 42000.0) OR (fF1_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F2 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF2_CylPressure_Cap_DS > 330.0) OR (fF2_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF2_RollForceLoadCell_DS > 42000.0) OR (fF2_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F3 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF3_CylPressure_Cap_DS > 330.0) OR (fF3_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF3_RollForceLoadCell_DS > 42000.0) OR (fF3_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F4 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF4_CylPressure_Cap_DS > 330.0) OR (fF4_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF4_RollForceLoadCell_DS > 42000.0) OR (fF4_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F5 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF5_CylPressure_Cap_DS > 330.0) OR (fF5_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF5_RollForceLoadCell_DS > 42000.0) OR (fF5_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F6 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF6_CylPressure_Cap_DS > 330.0) OR (fF6_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF6_RollForceLoadCell_DS > 42000.0) OR (fF6_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F7 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF7_CylPressure_Cap_DS > 330.0) OR (fF7_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF7_RollForceLoadCell_DS > 42000.0) OR (fF7_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;

(* --- EVALUATE OVERALL SIF TRIP CONDITIONS --- *)
IF (NOT bSafetyEmergencyStop_ChA) OR (NOT bSafetyEmergencyStop_ChB) OR
   (NOT bSafetyGatesClosed_ChA)   OR (NOT bSafetyGatesClosed_ChB)   OR
   (NOT bHydraulicAccumOk_ChA)    OR (NOT bHydraulicAccumOk_ChB)    OR
   bStripCobbleTrip_ChA           OR bStripCobbleTrip_ChB           OR
   bRollBiteJamTrip_ChA           OR bRollBiteJamTrip_ChB           OR
   bSIF_EstopDiscrepFault         OR bSIF_GateDiscrepFault          OR
   bSIF_AccumDiscrepFault         OR bSIF_CobbleDiscrepFault        OR
   bSIF_JamDiscrepFault           OR bSIF_FastDumpLatched THEN
    bSIF_EmergencyGapTripActive   := TRUE;
    bSIF_FastDumpSolenoidsActive  := TRUE;
    bSIF_MillEmergencyCoastActive := TRUE;
    bSIF_SafetySystemHealthy      := FALSE;
    fSIF_FastDumpPulseStretcher   := 0.500; (* Hold dump active for 500 ms minimum *)
ELSE
    IF fSIF_FastDumpPulseStretcher > 0.0 THEN
        fSIF_FastDumpPulseStretcher  := fSIF_FastDumpPulseStretcher - fCycleTime_dt;
        bSIF_FastDumpSolenoidsActive := TRUE;
    ELSE
        fSIF_FastDumpPulseStretcher  := 0.0;
        bSIF_FastDumpSolenoidsActive := FALSE;
        bSIF_EmergencyGapTripActive  := FALSE;
        bSIF_MillEmergencyCoastActive:= FALSE;
        bSIF_SafetySystemHealthy     := TRUE;
    END_IF;
END_IF;

(* Assemble SIF Diagnostic Register Bitfield *)
dwSIF_FaultDiagnosticCode := 16#00000000;
IF (NOT bSafetyEmergencyStop_ChA) OR (NOT bSafetyEmergencyStop_ChB) THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000002;
END_IF;
IF (NOT bSafetyGatesClosed_ChA) OR (NOT bSafetyGatesClosed_ChB) THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000004;
END_IF;
IF (NOT bHydraulicAccumOk_ChA) OR (NOT bHydraulicAccumOk_ChB) THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000008;
END_IF;
IF bStripCobbleTrip_ChA OR bStripCobbleTrip_ChB THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000010;
END_IF;
IF bRollBiteJamTrip_ChA OR bRollBiteJamTrip_ChB THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF bSIF_EstopDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000100;
END_IF;
IF bSIF_GateDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000200;
END_IF;
IF bSIF_AccumDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000400;
END_IF;
IF bSIF_CobbleDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000800;
END_IF;
IF bSIF_JamDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00001000;
END_IF;
IF bSIF_FastDumpLatched THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00002000;
END_IF;
