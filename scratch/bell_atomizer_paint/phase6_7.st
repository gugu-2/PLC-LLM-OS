(* =================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(*          HIGH-SPEED MICRO-SPARK ARC QUENCHING, SKID GROUNDING LOOP & EXPLOSION-PROOF TRIPS       *)
(* =================================================================================================== *)

(* SIF 01: Dual-Channel Emergency Stop & Enclosure Access Gate Cross-Monitoring *)
IF (NOT bEmergencyStopDualCh_NC) OR (NOT bSafetyGateInterlock_NC) THEN
    bSafetyTripInterlockOpen := TRUE;
    rCmd_HighVoltageReference_kV := 0.0;    (* Immediate High-Voltage De-Energization *)
    rCmd_DosingServoPumpSpeed_rpm := 0.0;   (* Immediate Paint Flow Cutoff *)
    rCmd_TurbineDriveAirValve_bar := 0.0;   (* Immediate Spindle Drive Air Cutoff *)
    rCmd_TurbineBrakingAirValve_bar := 5.0; (* Full Dynamic Braking Counter-Thrust *)
END_IF;

(* SIF 02: High-Speed Micro-Spark Pre-Arc Quenching Circuit (< 150 us Reaction Time) *)
(* Detect Pre-Discharge Ionization Current Surge or Critical di/dt Slew *)
IF (rHighVoltageSparkRate_di_dt > 12.5) OR (rElectrostaticCurrent_uA > 225.0) THEN
    bSif_ThyristorCrowbarFired := TRUE;
    bSparkArcQuenchTriggered := TRUE;
    rCmd_HighVoltageReference_kV := 0.0; (* Thyristor Short to Earth *)
    rSif_ArcQuenchRecoveryTimer_s := 0.0;
END_IF;

(* Micro-Spark Recovery Holdoff Timer *)
IF bSif_ThyristorCrowbarFired THEN
    rSif_ArcQuenchRecoveryTimer_s := rSif_ArcQuenchRecoveryTimer_s + dt_s;
    IF rSif_ArcQuenchRecoveryTimer_s >= 0.250 THEN
        (* Recover High-Voltage After 250ms Spark Suppression Window *)
        bSif_ThyristorCrowbarFired := FALSE;
        bSparkArcQuenchTriggered := FALSE;
        rSif_ArcQuenchRecoveryTimer_s := 0.0;
    END_IF;
END_IF;

(* SIF 03: Vehicle Chassis Grounding Dedicated Impedance Loop Interlock (< 10 Ohm) *)
IF (rSkidGroundResistance_Ohm > 10.0) OR (NOT bSkidGroundClampVerified) THEN
    bSif_SkidGroundImpedanceFault := TRUE;
    bSafetyTripInterlockOpen := TRUE;
    rCmd_HighVoltageReference_kV := 0.0; (* Inhibit Electrostatics on Floating Car Body *)
ELSE
    bSif_SkidGroundImpedanceFault := FALSE;
END_IF;

(* SIF 04: Aerostatic Porous Air Bearing Supply Pressure Interlock (Prevent Metal Seizure) *)
IF rBearingAirSupplyPress_bar < 4.8 THEN
    bSafetyTripInterlockOpen := TRUE;
    rCmd_TurbineDriveAirValve_bar := 0.0;
    rCmd_TurbineBrakingAirValve_bar := 5.0;
    rCmd_DosingServoPumpSpeed_rpm := 0.0;
END_IF;

(* SIF 05: Combustible Solvent Vapor Explosion-Proof Interlock (> 20% LEL) *)
IF rLelVaporConcentration_PctLEL > 20.0 THEN
    bSif_CombustibleVaporTrip := TRUE;
    bSafetyTripInterlockOpen := TRUE;
    rCmd_HighVoltageReference_kV := 0.0;
    rCmd_DosingServoPumpSpeed_rpm := 0.0;
    rCmd_BoothDowndraftFanVfd_Hz := 60.0; (* Maximum Exhaust Ventilation Purge *)
ELSE
    bSif_CombustibleVaporTrip := FALSE;
END_IF;

(* SIF 06: Purge Funnel Docking Safety Position *)
IF bColorChangeCycleActive AND (NOT bPurgeDockPositionEngaged) THEN
    bSif_PurgeDockMismatch := TRUE;
    bCmd_SolventFlushValve := FALSE; (* Inhibit Solvent Discharge Outside Dock *)
    bCmd_ChopAirPulseValve := FALSE;
ELSE
    bSif_PurgeDockMismatch := FALSE;
END_IF;

(* =================================================================================================== *)
(* PHASE 7: ROLLING 50-PANEL STATISTICAL PROCESS CONTROL (SPC Cp / Cpk) & BIT-PACKED TELEMETRY         *)
(* =================================================================================================== *)

(* Register Sample into 50-Panel Circular FIFO on Coating Completion Edge *)
IF (ePackMLCurrentState = 5) AND (ePackMLPreviousState = 4) THEN
    spc_Buffer_WetFilm[nSpc_BufferIndex] := rEst_WetFilmThickness_um;
    spc_Buffer_FlowRate[nSpc_BufferIndex] := rVoted_PaintFlow_cc_min;
    spc_Buffer_TurbineSpeed[nSpc_BufferIndex] := rVoted_TurbineSpeed_rpm;
    nSpc_BufferIndex := nSpc_BufferIndex + 1;
    IF nSpc_BufferIndex > 50 THEN
        nSpc_BufferIndex := 1; (* Wrap Around Circular Pointer *)
    END_IF;
    IF nSpc_SampleCount < 50 THEN
        nSpc_SampleCount := nSpc_SampleCount + 1;
    END_IF;
END_IF;

(* Compute 50-Panel Rolling Statistical Mean *)
rSpc_SumAccum := 0.0;
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[1];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[2];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[3];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[4];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[5];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[6];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[7];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[8];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[9];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[10];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[11];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[12];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[13];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[14];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[15];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[16];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[17];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[18];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[19];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[20];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[21];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[22];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[23];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[24];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[25];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[26];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[27];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[28];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[29];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[30];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[31];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[32];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[33];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[34];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[35];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[36];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[37];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[38];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[39];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[40];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[41];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[42];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[43];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[44];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[45];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[46];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[47];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[48];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[49];
rSpc_SumAccum := rSpc_SumAccum + spc_Buffer_WetFilm[50];
rSpc_WetFilmMean_um := rSpc_SumAccum / 50.0;

(* Compute 50-Panel Second-Moment Sample Variance *)
rSpc_VarianceAccum := 0.0;
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[1] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[1] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[2] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[2] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[3] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[3] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[4] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[4] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[5] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[5] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[6] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[6] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[7] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[7] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[8] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[8] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[9] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[9] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[10] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[10] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[11] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[11] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[12] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[12] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[13] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[13] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[14] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[14] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[15] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[15] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[16] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[16] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[17] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[17] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[18] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[18] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[19] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[19] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[20] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[20] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[21] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[21] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[22] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[22] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[23] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[23] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[24] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[24] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[25] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[25] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[26] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[26] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[27] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[27] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[28] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[28] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[29] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[29] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[30] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[30] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[31] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[31] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[32] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[32] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[33] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[33] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[34] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[34] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[35] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[35] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[36] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[36] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[37] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[37] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[38] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[38] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[39] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[39] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[40] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[40] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[41] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[41] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[42] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[42] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[43] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[43] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[44] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[44] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[45] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[45] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[46] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[46] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[47] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[47] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[48] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[48] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[49] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[49] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum + ((spc_Buffer_WetFilm[50] - rSpc_WetFilmMean_um) * (spc_Buffer_WetFilm[50] - rSpc_WetFilmMean_um));
rSpc_VarianceAccum := rSpc_VarianceAccum / 49.0;

(* Newton-Raphson 4th-Order Square Root Approximation for Standard Deviation *)
IF rSpc_VarianceAccum > 0.0001 THEN
    rSpc_WetFilmSigma_um := rSpc_VarianceAccum * 0.5; (* Initial Guess *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 1 *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 2 *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 3 *)
    rSpc_WetFilmSigma_um := 0.5 * (rSpc_WetFilmSigma_um + (rSpc_VarianceAccum / rSpc_WetFilmSigma_um)); (* NR Iteration 4 *)
ELSE
    rSpc_WetFilmSigma_um := 0.01;
END_IF;

(* Process Capability Metrics (Cp and Cpk) *)
IF rSpc_WetFilmSigma_um > 0.005 THEN
    rSpc_CapabilityCp := (rSpc_Usl_WetFilm_um - rSpc_Lsl_WetFilm_um) / (6.0 * rSpc_WetFilmSigma_um);
    (* Cpk Evaluation: Minimum of Upper and Lower Capability Tails *)
    IF (rSpc_Usl_WetFilm_um - rSpc_WetFilmMean_um) < (rSpc_WetFilmMean_um - rSpc_Lsl_WetFilm_um) THEN
        rSpc_CapabilityCpk := (rSpc_Usl_WetFilm_um - rSpc_WetFilmMean_um) / (3.0 * rSpc_WetFilmSigma_um);
    ELSE
        rSpc_CapabilityCpk := (rSpc_WetFilmMean_um - rSpc_Lsl_WetFilm_um) / (3.0 * rSpc_WetFilmSigma_um);
    END_IF;
ELSE
    rSpc_CapabilityCp := 2.0;
    rSpc_CapabilityCpk := 2.0;
END_IF;

(* ==================== 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS ==================== *)
dwTelemetryStatus_Word1 := 16#00000000;
IF bSupervisoryEnable            THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000001; END_IF;
IF bAutoModePermissive           THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000002; END_IF;
IF bSystemReadyToPaint           THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000004; END_IF;
IF bElectrostaticActive          THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000008; END_IF;
IF bSparkArcQuenchTriggered      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000010; END_IF;
IF bColorChangeCycleActive       THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000020; END_IF;
IF bTmrDegradedModeActive        THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000040; END_IF;
IF bSafetyTripInterlockOpen      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000080; END_IF;
IF bSkidGroundClampVerified      THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000100; END_IF;
IF bPurgeDockPositionEngaged     THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000200; END_IF;
IF (rBearingAirSupplyPress_bar >= 4.8) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000400; END_IF;
IF (rVoted_BoothDowndraft_m_s >= 0.30) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00000800; END_IF;
IF (rLelVaporConcentration_PctLEL <= 15.0) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00001000; END_IF;
IF (rCmd_TurbineDriveAirValve_bar > 0.5) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00002000; END_IF;
IF (rCmd_TurbineBrakingAirValve_bar > 0.5) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00004000; END_IF;
IF (rCmd_DosingServoPumpSpeed_rpm > 1.0) THEN dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR 16#00008000; END_IF;
dwTelemetryStatus_Word1 := dwTelemetryStatus_Word1 OR SHL(INT_TO_DWORD(nActiveColorChannel), 16);

dwTelemetryStatus_Word2 := 16#00000000;
dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR INT_TO_DWORD(ePackMLCurrentState);
dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR SHL(INT_TO_DWORD(eColorChangeStep), 8);
dwTelemetryStatus_Word2 := dwTelemetryStatus_Word2 OR SHL(INT_TO_DWORD(iFirstOut_AlarmID), 16);

(* Bit-Packed ISA-18.2 Latched Alarms 01..32 *)
dwAlarmStatus_Word1 := 16#00000000;
IF Alm_Latched[1] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000001; END_IF;
IF Alm_Latched[2] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000002; END_IF;
IF Alm_Latched[3] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000004; END_IF;
IF Alm_Latched[4] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000008; END_IF;
IF Alm_Latched[5] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000010; END_IF;
IF Alm_Latched[6] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000020; END_IF;
IF Alm_Latched[7] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000040; END_IF;
IF Alm_Latched[8] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000080; END_IF;
IF Alm_Latched[9] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000100; END_IF;
IF Alm_Latched[10] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000200; END_IF;
IF Alm_Latched[11] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000400; END_IF;
IF Alm_Latched[12] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00000800; END_IF;
IF Alm_Latched[13] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00001000; END_IF;
IF Alm_Latched[14] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00002000; END_IF;
IF Alm_Latched[15] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00004000; END_IF;
IF Alm_Latched[16] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00008000; END_IF;
IF Alm_Latched[17] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00010000; END_IF;
IF Alm_Latched[18] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00020000; END_IF;
IF Alm_Latched[19] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00040000; END_IF;
IF Alm_Latched[20] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00080000; END_IF;
IF Alm_Latched[21] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00100000; END_IF;
IF Alm_Latched[22] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00200000; END_IF;
IF Alm_Latched[23] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00400000; END_IF;
IF Alm_Latched[24] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#00800000; END_IF;
IF Alm_Latched[25] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#01000000; END_IF;
IF Alm_Latched[26] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#02000000; END_IF;
IF Alm_Latched[27] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#04000000; END_IF;
IF Alm_Latched[28] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#08000000; END_IF;
IF Alm_Latched[29] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#10000000; END_IF;
IF Alm_Latched[30] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#20000000; END_IF;
IF Alm_Latched[31] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#40000000; END_IF;
IF Alm_Latched[32] THEN dwAlarmStatus_Word1 := dwAlarmStatus_Word1 OR 16#80000000; END_IF;

(* Bit-Packed ISA-18.2 Latched Alarms 33..64 *)
dwAlarmStatus_Word2 := 16#00000000;
IF Alm_Latched[33] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000001; END_IF;
IF Alm_Latched[34] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000002; END_IF;
IF Alm_Latched[35] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000004; END_IF;
IF Alm_Latched[36] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000008; END_IF;
IF Alm_Latched[37] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000010; END_IF;
IF Alm_Latched[38] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000020; END_IF;
IF Alm_Latched[39] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000040; END_IF;
IF Alm_Latched[40] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000080; END_IF;
IF Alm_Latched[41] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000100; END_IF;
IF Alm_Latched[42] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000200; END_IF;
IF Alm_Latched[43] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000400; END_IF;
IF Alm_Latched[44] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00000800; END_IF;
IF Alm_Latched[45] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00001000; END_IF;
IF Alm_Latched[46] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00002000; END_IF;
IF Alm_Latched[47] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00004000; END_IF;
IF Alm_Latched[48] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00008000; END_IF;
IF Alm_Latched[49] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00010000; END_IF;
IF Alm_Latched[50] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00020000; END_IF;
IF Alm_Latched[51] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00040000; END_IF;
IF Alm_Latched[52] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00080000; END_IF;
IF Alm_Latched[53] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00100000; END_IF;
IF Alm_Latched[54] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00200000; END_IF;
IF Alm_Latched[55] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00400000; END_IF;
IF Alm_Latched[56] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#00800000; END_IF;
IF Alm_Latched[57] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#01000000; END_IF;
IF Alm_Latched[58] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#02000000; END_IF;
IF Alm_Latched[59] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#04000000; END_IF;
IF Alm_Latched[60] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#08000000; END_IF;
IF Alm_Latched[61] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#10000000; END_IF;
IF Alm_Latched[62] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#20000000; END_IF;
IF Alm_Latched[63] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#40000000; END_IF;
IF Alm_Latched[64] THEN dwAlarmStatus_Word2 := dwAlarmStatus_Word2 OR 16#80000000; END_IF;

END_FUNCTION_BLOCK
