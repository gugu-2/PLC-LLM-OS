(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SPC METRICS & DIAGNOSTIC REGISTERS                 *)
(* ==================================================================================================== *)
(* Architecture:                                                                                        *)
(*   - 32-Bit Supervisory Status Words dwStatusWord1..4 for SCADA/MES Telemetry Communication         *)
(*   - Real-Time Rolling Statistical Process Control (SPC) Calculating Arithmetic Mean, Variance & Cpk  *)
(*   - Monolithic Automotive Giga-Casting Quality Pass / Rejection Gate Decision Logic                 *)
(* ==================================================================================================== *)

(* --- Real-Time Statistical Process Control (SPC) Rolling Buffer Update --- *)
IF bCycleCompletePulse THEN
    (* Push Latest Shot Metrics into Circular Quality History Array (N=30 Shots) *)
    arrHist_IntensPres[nSPC_SampleIndex] := rAct_PeakIntensificationPres;
    arrHist_FastShotVel[nSPC_SampleIndex] := rAct_VotedPlungerVel;
    arrHist_BiscuitThick[nSPC_SampleIndex] := rDieBiscuitMeasuredThickness;
    arrHist_VacuumLevel[nSPC_SampleIndex] := rAct_VotedCavityVacuum;
    
    (* Increment Circular Pointer *)
    nSPC_SampleIndex := (nSPC_SampleIndex MOD 30) + 1;
    IF nSPC_SamplesPopulated < 30 THEN
        nSPC_SamplesPopulated := nSPC_SamplesPopulated + 1;
    END_IF;
END_IF;

(* --- Rolling Mean & Variance Computation Across Populated Quality Samples --- *)
IF nSPC_SamplesPopulated >= 5 THEN
    rSPC_SumIntensPres := 0.0;
    rSPC_SumFastShotVel := 0.0;
    rSPC_SumBiscuitThick := 0.0;
    rSPC_SumVacuumLevel := 0.0;
    
    FOR iLoopIdx := 1 TO nSPC_SamplesPopulated DO
        rSPC_SumIntensPres := rSPC_SumIntensPres + arrHist_IntensPres[iLoopIdx];
        rSPC_SumFastShotVel := rSPC_SumFastShotVel + arrHist_FastShotVel[iLoopIdx];
        rSPC_SumBiscuitThick := rSPC_SumBiscuitThick + arrHist_BiscuitThick[iLoopIdx];
        rSPC_SumVacuumLevel := rSPC_SumVacuumLevel + arrHist_VacuumLevel[iLoopIdx];
    END_FOR;
    
    rSPC_MeanIntensPres := rSPC_SumIntensPres / INT_TO_REAL(nSPC_SamplesPopulated);
    rSPC_MeanFastShotVel := rSPC_SumFastShotVel / INT_TO_REAL(nSPC_SamplesPopulated);
    rSPC_MeanBiscuitThick := rSPC_SumBiscuitThick / INT_TO_REAL(nSPC_SamplesPopulated);
    rSPC_MeanVacuumLevel := rSPC_SumVacuumLevel / INT_TO_REAL(nSPC_SamplesPopulated);
    
    rSPC_VarIntensPres := 0.0;
    rSPC_VarFastShotVel := 0.0;
    rSPC_VarBiscuitThick := 0.0;
    rSPC_VarVacuumLevel := 0.0;
    
    FOR iLoopIdx := 1 TO nSPC_SamplesPopulated DO
        rTempFloat1 := arrHist_IntensPres[iLoopIdx] - rSPC_MeanIntensPres;
        rSPC_VarIntensPres := rSPC_VarIntensPres + (rTempFloat1 * rTempFloat1);
        rTempFloat2 := arrHist_FastShotVel[iLoopIdx] - rSPC_MeanFastShotVel;
        rSPC_VarFastShotVel := rSPC_VarFastShotVel + (rTempFloat2 * rTempFloat2);
        rTempFloat3 := arrHist_BiscuitThick[iLoopIdx] - rSPC_MeanBiscuitThick;
        rSPC_VarBiscuitThick := rSPC_VarBiscuitThick + (rTempFloat3 * rTempFloat3);
        rTempFloat4 := arrHist_VacuumLevel[iLoopIdx] - rSPC_MeanVacuumLevel;
        rSPC_VarVacuumLevel := rSPC_VarVacuumLevel + (rTempFloat4 * rTempFloat4);
    END_FOR;
    
    rSPC_StdDevIntensPres := SQRT((rSPC_VarIntensPres / INT_TO_REAL(nSPC_SamplesPopulated - 1)) + 0.001);
    rSPC_StdDevFastShotVel := SQRT((rSPC_VarFastShotVel / INT_TO_REAL(nSPC_SamplesPopulated - 1)) + 0.00001);
    rSPC_StdDevBiscuitThick := SQRT((rSPC_VarBiscuitThick / INT_TO_REAL(nSPC_SamplesPopulated - 1)) + 0.001);
    rSPC_StdDevVacuumLevel := SQRT((rSPC_VarVacuumLevel / INT_TO_REAL(nSPC_SamplesPopulated - 1)) + 0.001);
    
    (* Process Capability Index Cpk for Intensification Pressure [bar]: USL=1300, LSL=1100 *)
    rTempFloat1 := (1300.0 - rSPC_MeanIntensPres) / (3.0 * rSPC_StdDevIntensPres);
    rTempFloat2 := (rSPC_MeanIntensPres - 1100.0) / (3.0 * rSPC_StdDevIntensPres);
    IF rTempFloat1 < rTempFloat2 THEN rCpk_IntensificationPres := rTempFloat1; ELSE rCpk_IntensificationPres := rTempFloat2; END_IF;
    
    (* Process Capability Index Cpk for Fast Injection Velocity [m/s]: USL=8.9, LSL=8.1 *)
    rTempFloat3 := (8.90 - rSPC_MeanFastShotVel) / (3.0 * rSPC_StdDevFastShotVel);
    rTempFloat4 := (rSPC_MeanFastShotVel - 8.10) / (3.0 * rSPC_StdDevFastShotVel);
    IF rTempFloat3 < rTempFloat4 THEN rCpk_FastShotVelocity := rTempFloat3; ELSE rCpk_FastShotVelocity := rTempFloat4; END_IF;
    
    (* Process Capability Index Cpk for Casting Biscuit Thickness [mm]: USL=29, LSL=21 *)
    rTempFloat1 := (29.0 - rSPC_MeanBiscuitThick) / (3.0 * rSPC_StdDevBiscuitThick);
    rTempFloat2 := (rSPC_MeanBiscuitThick - 21.0) / (3.0 * rSPC_StdDevBiscuitThick);
    IF rTempFloat1 < rTempFloat2 THEN rCpk_BiscuitThickness := rTempFloat1; ELSE rCpk_BiscuitThickness := rTempFloat2; END_IF;
    
    (* Process Capability Index Cpk for Cavity Deep Vacuum Level [mbar]: USL=30 mbar *)
    rCpk_CavityVacuumLevel := (30.0 - rSPC_MeanVacuumLevel) / (3.0 * rSPC_StdDevVacuumLevel);
ELSE
    rCpk_IntensificationPres := 1.67;
    rCpk_FastShotVelocity := 1.67;
    rCpk_BiscuitThickness := 1.67;
    rCpk_CavityVacuumLevel := 1.67;
END_IF;

(* --- Monolithic Automotive Structural Casting Quality Gate Decision --- *)
IF (rAct_PeakIntensificationPres >= 1050.0) AND (rAct_PeakIntensificationPres <= 1350.0) AND 
   (rAct_IntensificationRiseTimeMs <= 18.0) AND (rAct_VotedCavityVacuum <= 35.0) AND 
   NOT bCastingPartRejectDivert THEN
    bCastingPartQualityOK := 1.0; (* Valid Monolithic Casting Pass Gate *)
ELSE
    bCastingPartQualityOK := 0.0; (* Rejection Gate Active *)
    bCastingPartRejectDivert := TRUE; (* Divert to Scrap Chute *)
END_IF;

(* --- 32-Bit Supervisory Telemetry Status Words Assembly --- *)
dwStatusWord1 := 16#00000000;
IF bEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bManualMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bSemiAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bStationReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bStationActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bStationFaulted THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bSafetyCircuitHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nFSM_State), 8);
dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(nCastingPartRecipeID AND 16#000000FF), 16);
IF bDryCycleSimMode THEN dwStatusWord1 := dwStatusWord1 OR 16#01000000; END_IF;
IF bCycleCompletePulse THEN dwStatusWord1 := dwStatusWord1 OR 16#02000000; END_IF;

dwStatusWord2 := 16#00000000;
IF bPlungerKneeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bCmd_AccumulatorFastChargeValve THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bCmd_AccumulatorSafetyDumpValve THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bCmd_VacuumChillVentSolOpen THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bCmd_MechanicalDropBarRetract THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bCmd_LadlePourPermissive THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bCmd_DieSprayRobotPermissive THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF bCmd_PartExtractorPermissive THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
IF bCmd_SqueezePin_1_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF bCmd_SqueezePin_2_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;
IF bCmd_SqueezePin_3_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF bCmd_SqueezePin_4_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;
IF bCmd_SqueezePin_5_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;
IF bCmd_SqueezePin_6_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF;
IF bCmd_SqueezePin_7_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF;
IF bCmd_SqueezePin_8_Advance THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF;
IF bPin_1_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF;
IF bPin_2_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF;
IF bPin_3_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF;
IF bPin_4_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF;
IF bPin_5_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF;
IF bPin_6_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF;
IF bPin_7_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF;
IF bPin_8_SolidFreezeDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00800000; END_IF;

dwStatusWord3 := 16#00000000;
dwStatusWord3 := dwStatusWord3 OR BYTE_TO_DWORD(byTMR_SensorHealthMask);
IF (bCastingPartQualityOK > 0.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00040000; END_IF;
IF bCastingPartRejectDivert THEN dwStatusWord3 := dwStatusWord3 OR 16#00080000; END_IF;

dwStatusWord4 := 16#00000000;
IF bEStopCircuitsClosed THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bFrontDoorClosed THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bRearDoorClosed THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF (bSplashShieldClosed_ChA AND bSplashShieldClosed_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF (bRobotCellInterlockSafe_ChA AND bRobotCellInterlockSafe_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF (bCorePullSlideSafetyPins_ChA AND bCorePullSlideSafetyPins_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF (bMechanicalDropBarEngaged_ChA AND bMechanicalDropBarEngaged_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF bSafetyFaultLatched THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;

END_FUNCTION_BLOCK