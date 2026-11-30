(* =================================================================================================== *)
(* PHASE 9: 50-COIL STATISTICAL PROCESS CONTROL (SPC) & 32-BIT BIT-PACKED TELEMETRY REGISTERS          *)
(* Moving Mean, Variance, Cp/Cpk Capability Indices & Industrial SCADA Status Registers                 *)
(* =================================================================================================== *)

(* 1. Rolling 50-Coil Finished Gauge Statistical Process Control *)
IF bCoilCompletionDetected THEN
    arrSPC_CoilHistoryBuffer[nSPC_BufferWriteIndex] := fExitStripThicknessVoted;
    nSPC_BufferWriteIndex := (nSPC_BufferWriteIndex MOD 50) + 1;
    IF nSPC_CoilsLoggedCount < 50 THEN
        nSPC_CoilsLoggedCount := nSPC_CoilsLoggedCount + 1;
    END_IF;

    (* Compute 50-Coil Moving Average Thickness *)
    fSPC_SumThickness := 0.0;
    FOR iLoopVar1 := 1 TO 50 DO
        fSPC_SumThickness := fSPC_SumThickness + arrSPC_CoilHistoryBuffer[iLoopVar1];
    END_FOR;
    fSPC_RunningMeanThickness_mm := fSPC_SumThickness / 50.0;

    (* Compute Sample Standard Deviation in um *)
    fSPC_SumSquaredThickness := 0.0;
    FOR iLoopVar1 := 1 TO 50 DO
        fTempRealCalc1 := arrSPC_CoilHistoryBuffer[iLoopVar1] - fSPC_RunningMeanThickness_mm;
        fSPC_SumSquaredThickness := fSPC_SumSquaredThickness + (fTempRealCalc1 * fTempRealCalc1);
    END_FOR;
    fSPC_RunningStdDev_um := SQRT(MAX(1.0E-6, fSPC_SumSquaredThickness / 49.0)) * 1000.0;

    (* Process Potential Capability Cp *)
    fTempRealCalc2 := MAX(0.0005, fSPC_RunningStdDev_um * 0.001);
    fSPC_ProcessCapability_Cp := (fSPC_UpperSpecLimit_USL - fSPC_LowerSpecLimit_LSL) / (6.0 * fTempRealCalc2);

    (* Realized Performance Capability Cpk *)
    fTempRealCalc3 := (fSPC_UpperSpecLimit_USL - fSPC_RunningMeanThickness_mm) / (3.0 * fTempRealCalc2);
    fTempRealCalc4 := (fSPC_RunningMeanThickness_mm - fSPC_LowerSpecLimit_LSL) / (3.0 * fTempRealCalc2);
    fSPC_ProcessCapability_Cpk := MIN(fTempRealCalc3, fTempRealCalc4);
END_IF;

(* 2. Assemble 32-Bit Telemetry Status Words *)
(* Word 1: PackML State & Safety Interlocks *)
dwMillTelemetryStatus_Word1 := 16#00000000;
dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR (DINT_TO_DWORD(nPackML_CurrentState) AND 16#0000001F);
IF bSIF_SafetySystemHealthy      THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000020; END_IF;
IF bSIF_EmergencyGapTripActive   THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000040; END_IF;
IF bPackML_InExecute             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000080; END_IF;
IF bPackML_InHolding             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000100; END_IF;
IF bPackML_InSuspended           THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000200; END_IF;
IF bPackML_InAborted             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000400; END_IF;
IF bStripThreadingActive         THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000800; END_IF;
IF bStripTailoutActive           THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00001000; END_IF;
IF bAnyCriticalAlarmActive       THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00002000; END_IF;

(* Word 2: Stands F1 to F7 Bite Occupancy *)
dwMillTelemetryStatus_Word2 := 16#00000000;
IF arrStandBiteOccupied[1] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000001; END_IF;
IF arrStandBiteOccupied[2] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000002; END_IF;
IF arrStandBiteOccupied[3] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000004; END_IF;
IF arrStandBiteOccupied[4] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000008; END_IF;
IF arrStandBiteOccupied[5] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000010; END_IF;
IF arrStandBiteOccupied[6] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000020; END_IF;
IF arrStandBiteOccupied[7] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000040; END_IF;

(* Word 3: TMR Redundancy Degrade Modes *)
dwMillTelemetryStatus_Word3 := 16#00000000;
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR (INT_TO_DWORD(nTMR1_Thickness_OperatingDegradeMode) AND 16#00000007);
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR2_F4Force_OperatingDegradeMode) AND 16#00000007), 4);
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR3_L3Tension_OperatingDegradeMode) AND 16#00000007), 8);
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR4_ExitPyrometer_OperatingDegradeMode) AND 16#00000007), 12);

(* Word 4: Quality & Cpk Capability Gate *)
dwMillTelemetryStatus_Word4 := 16#00000000;
IF fSPC_ProcessCapability_Cpk >= 1.33 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000001; END_IF;
IF fSPC_ProcessCapability_Cp  >= 1.67 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000002; END_IF;
IF ABS(fExitStripThicknessError_um) <= 25.0 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000004; END_IF;
IF ABS(fExitStripResidualFlatness_I) <= 10.0 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000008; END_IF;

END_FUNCTION_BLOCK
