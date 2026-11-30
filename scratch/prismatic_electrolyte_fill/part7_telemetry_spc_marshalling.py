# scratch/prismatic_electrolyte_fill/part7_telemetry_spc_marshalling.py
# -*- coding: utf-8 -*-
"""
Part 7: Phase 7 - 32-Bit Bit-Packed Industrial Telemetry, Diagnostics, Rolling 50-Cell SPC Cpk Buffers,
        Output Marshalling & Closing Line END_FUNCTION_BLOCK
Target: FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
"""

def get_part7():
    lines = []
    lines.append("""
(*
========================================================================================================================
PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-CELL SPC C_pk BUFFERS
========================================================================================================================
Statistical Process Control & Diagnostic Architecture:
  - Circular Rolling Quality Buffer tracking the last 50 processed prismatic cells net dosing mass
  - In-line evaluation of Sample Mean mu, Sample Variance s^2, and Standard Deviation sigma via unrolled
    Newton-Raphson iterative square root approximation
  - Real-time potential capability index C_p = (USL - LSL) / (6 * sigma) and minimum capability index C_pk
  - 32-Bit Bit-Packed Standard Telemetry Words for SCADA / MES / IIoT Gateway integration:
      * dw_StationStatusWord1 : Discrete station states, actuator positions & PackML status
      * dw_StationStatusWord2 : 2oo3 TMR sensor health states, degradation modes & quality gates
      * dw_ProcessAlarmWord1  : ISA-18.2 Process Alarms (dosing mass, vacuum leak, wetting saturation, seal press)
      * dw_ProcessAlarmWord2  : Environmental & Machine Alarms (glovebox O2/H2O/VOC, vibration, temperature)
      * dw_SafetyStatusWord   : ISO 13849-1 Category 4 Safety Circuit status and cross-channel discrepancies
  - Final Actuator Output Marshalling, Command Clamping & Slew Rate Saturation Bounds
========================================================================================================================
*)

(* ==================================================================================================================== *)
(* 7.1 STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-CELL SAMPLE BUFFER CALCULATION                                      *)
(* ==================================================================================================================== *)
(* On conclusion of cell filling cycle in State 14 (first scan edge), record net dosing mass into circular buffer *)
IF (n_PackMLStateIndex = 14) AND bStateFirstScan THEN
    aSPC_DoseHistory_g[nSPC_BufferPointer] := r_VotedCellNetWeight_g;
    nSPC_BufferPointer := nSPC_BufferPointer + 1;
    IF nSPC_BufferPointer >= 50 THEN
        nSPC_BufferPointer := 0;
    END_IF;

    IF nSPC_PopulationCount < 50 THEN
        nSPC_PopulationCount := nSPC_PopulationCount + 1;
    END_IF;
END_IF;

(* Continuous Rolling Mean mu and Variance Evaluation across Populated Samples *)
IF nSPC_PopulationCount >= 5 THEN
    rSPC_SumDoseWeights := 0.0;
    FOR iSPC := 0 TO 49 DO
        IF iSPC < nSPC_PopulationCount THEN
            rSPC_SumDoseWeights := rSPC_SumDoseWeights + aSPC_DoseHistory_g[iSPC];
        END_IF;
    END_FOR;

    r_SPC_RollingMeanDoseMass_g := rSPC_SumDoseWeights / INT_TO_REAL(nSPC_PopulationCount);

    (* Calculate Sum of Squared Deviations: Sum( (x_i - mu)^2 ) *)
    rSPC_SumSquaredDeviations := 0.0;
    FOR iSPC := 0 TO 49 DO
        IF iSPC < nSPC_PopulationCount THEN
            rScratch_1 := aSPC_DoseHistory_g[iSPC] - r_SPC_RollingMeanDoseMass_g;
            rSPC_SumSquaredDeviations := rSPC_SumSquaredDeviations + (rScratch_1 * rScratch_1);
        END_IF;
    END_FOR;

    (* Sample Variance s^2 = SumSquaredDeviations / (N - 1) *)
    rSPC_SampleVariance := rSPC_SumSquaredDeviations / INT_TO_REAL(nSPC_PopulationCount - 1);
    IF rSPC_SampleVariance < 0.00001 THEN
        rSPC_SampleVariance := 0.00001;
    END_IF;

    (* Newton-Raphson Iterative Square Root Approximation for Standard Deviation sigma: x_{n+1} = 0.5 * (x_n + S / x_n) *)
    rSqrtGuess := 0.050;
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    r_SPC_RollingStdDevDoseMass_g := rSqrtGuess;

    (* Compute Potential Process Capability Index C_p = (USL - LSL) / (6 * sigma) *)
    IF r_SPC_RollingStdDevDoseMass_g > 0.0005 THEN
        r_SPC_ProcessCapability_Cp := (rSPC_UpperSpecLimit_g - rSPC_LowerSpecLimit_g) / (6.0 * r_SPC_RollingStdDevDoseMass_g);

        (* Compute Minimum Capability Index C_pk = min((USL - mu) / (3*s), (mu - LSL) / (3*s)) *)
        rScratch_2 := (rSPC_UpperSpecLimit_g - r_SPC_RollingMeanDoseMass_g) / (3.0 * r_SPC_RollingStdDevDoseMass_g);
        rScratch_3 := (r_SPC_RollingMeanDoseMass_g - rSPC_LowerSpecLimit_g) / (3.0 * r_SPC_RollingStdDevDoseMass_g);

        IF rScratch_2 < rScratch_3 THEN
            r_SPC_ProcessCapability_Cpk := rScratch_2;
        ELSE
            r_SPC_ProcessCapability_Cpk := rScratch_3;
        END_IF;
    ELSE
        r_SPC_ProcessCapability_Cp := 2.00;
        r_SPC_ProcessCapability_Cpk := 2.00;
    END_IF;
END_IF;

(* ==================================================================================================================== *)
(* 7.2 32-BIT BIT-PACKED INDUSTRIAL DIAGNOSTIC & TELEMETRY REGISTERS                                                    *)
(* ==================================================================================================================== *)
(* Construct dw_StationStatusWord1: Operational States, Valve Solenoids & PackML Index *)
dw_StationStatusWord1 := 16#00000000;
IF b_StationReadyForInfeed             THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000001; END_IF;
IF b_CellFillingActive                THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000002; END_IF;
IF b_CellFillingCycleComplete         THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000004; END_IF;
IF b_CellQualityPassed_QG             THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000008; END_IF;
IF b_CellQualityRejected_NG           THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000010; END_IF;
IF b_StationEmergencyTripActive       THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000020; END_IF;
IF b_ChamberRoughingVacuumValveOpen   THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000040; END_IF;
IF b_ChamberDeepVacuumRootsValveOpen  THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000080; END_IF;
IF b_ChamberN2VentValveOpen           THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000100; END_IF;
IF b_ElectrolyteInjectionNozzleExtend THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000200; END_IF;
IF b_ElectrolyteShutoffNeedleValveOpen THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000400; END_IF;
IF b_N2PulsationSoakValveOpen         THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000800; END_IF;
IF b_AcousticTransducersClampExtend   THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00001000; END_IF;
IF b_BallPlugFeederColletAdvance      THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00002000; END_IF;
IF b_PalletClampDeclampCommand        THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00004000; END_IF;
IF b_HazardousSolventEmergencyDumpOpen THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00008000; END_IF;
(* PackML State Index packed into upper 16 bits *)
dw_StationStatusWord1 := dw_StationStatusWord1 OR SHL(INT_TO_DWORD(n_PackMLStateIndex AND 16#00FF), 16);
dw_StationStatusWord1 := dw_StationStatusWord1 OR SHL(INT_TO_DWORD(n_SubSequenceStepIndex AND 16#00FF), 24);

(* Construct dw_StationStatusWord2: 2oo3 TMR Sensor Suite Health Flags & Modes *)
dw_StationStatusWord2 := 16#00000000;
IF bVac01_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000001; END_IF;
IF bVac02_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000002; END_IF;
IF bVac03_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000004; END_IF;
IF bVac_DegradedDuplex  THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000008; END_IF;
IF bVac_CriticalTrip    THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000010; END_IF;

IF bCor01_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000020; END_IF;
IF bCor02_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000040; END_IF;
IF bCor03_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000080; END_IF;
IF bCor_DegradedDuplex  THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000100; END_IF;
IF bCor_CriticalTrip    THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000200; END_IF;

IF bUS01_Healthy        THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000400; END_IF;
IF bUS02_Healthy        THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000800; END_IF;
IF bUS03_Healthy        THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00001000; END_IF;
IF bUS_DegradedDuplex   THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00002000; END_IF;
IF bUS_CriticalTrip     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00004000; END_IF;

IF bScale01_Healthy     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00008000; END_IF;
IF bScale02_Healthy     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00010000; END_IF;
IF bScale03_Healthy     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00020000; END_IF;
IF bScale_DegradedDuplex THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00040000; END_IF;
IF bScale_CriticalTrip   THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00080000; END_IF;
IF bBallSealForceValid  THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00100000; END_IF;

(* Construct dw_ProcessAlarmWord1: ANSI/ISA-18.2 Process Trips & Warnings *)
dw_ProcessAlarmWord1 := 16#00000000;
IF bAlarm_DoseMass_HH          THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_DoseMass_H           THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_DoseMass_L           THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_DoseMass_LL          THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_VacDecayLeak_HH      THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_DeepVacTimeout_HH    THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_WettingIncomplete_H  THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000040; END_IF;
IF bAlarm_WettingTimeout_HH    THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000080; END_IF;
IF bAlarm_BallSealForce_HH     THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000100; END_IF;
IF bAlarm_BallSealForce_LL     THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000200; END_IF;

(* Construct dw_ProcessAlarmWord2: Glovebox Atmosphere, Chiller & Vibration Trips *)
dw_ProcessAlarmWord2 := 16#00000000;
IF bAlarm_GloveboxO2_HH        THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_GloveboxO2_H         THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_GloveboxMoisture_HH  THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_GloveboxMoisture_H   THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000008; END_IF;
IF bAlarm_GloveboxSolvent_HH   THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000010; END_IF;
IF bAlarm_GloveboxSolvent_H    THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000020; END_IF;
IF bAlarm_CentrifugeVib_HH     THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000040; END_IF;
IF bAlarm_ElectrolyteTemp_H    THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000080; END_IF;
IF bAlarm_ElectrolyteTemp_L    THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000100; END_IF;

(* Construct dw_SafetyStatusWord: ISO 13849-1 Category 4 Safety Diagnostics *)
dw_SafetyStatusWord := 16#00000000;
IF bSafety_EStopHealthy_ChA    THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000001; END_IF;
IF bSafety_EStopHealthy_ChB    THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000002; END_IF;
IF bSafety_EStopLatched        THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000004; END_IF;
IF bSafety_DoorInterlock_ChA   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000008; END_IF;
IF bSafety_DoorInterlock_ChB   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000010; END_IF;
IF bSafety_DoorGuardUnlocked   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000020; END_IF;
IF bSafety_BurstDiscHealthy    THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000040; END_IF;
IF bSafety_ExhaustDamperTrip   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000080; END_IF;
IF bSafety_HardwareChainHealthy THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000100; END_IF;

(* ==================================================================================================================== *)
(* 7.3 FINAL ACTUATOR COMMAND MARSHALLING, PHYSICAL BOUND CLAMPING & SAFETY INTERLOCKING                                 *)
(* ==================================================================================================================== *)
(* Clamp Proportional Vacuum Throttle Valve Demand [0.0% to 100.0%] *)
IF r_VacuumThrottleValveCommand_Pct < 0.0 THEN
    r_VacuumThrottleValveCommand_Pct := 0.0;
ELSIF r_VacuumThrottleValveCommand_Pct > 100.0 THEN
    r_VacuumThrottleValveCommand_Pct := 100.0;
END_IF;

(* Clamp Metering Dosing Pump Velocity Demand [0.0 g/s to 50.0 g/s] *)
IF (NOT b_CellFillingActive) OR (NOT bSafety_HardwareChainHealthy) THEN
    r_DosingPumpSpeedCommand_gs := 0.0;
ELSE
    IF r_DosingPumpSpeedCommand_gs < 0.0 THEN
        r_DosingPumpSpeedCommand_gs := 0.0;
    ELSIF r_DosingPumpSpeedCommand_gs > 50.0 THEN
        r_DosingPumpSpeedCommand_gs := 50.0;
    END_IF;
END_IF;

(* Clamp Positive Pressure Nitrogen Soak Valve Demand [0.0% to 100.0%] *)
IF r_N2SoakValveCommand_Pct < 0.0 THEN
    r_N2SoakValveCommand_Pct := 0.0;
ELSIF r_N2SoakValveCommand_Pct > 100.0 THEN
    r_N2SoakValveCommand_Pct := 100.0;
END_IF;

(* Clamp Glovebox Purge Blower Speed Demand [10.0% to 100.0%] *)
IF r_GloveboxPurgeBlowerCommand_Pct < 10.0 THEN
    r_GloveboxPurgeBlowerCommand_Pct := 10.0;
ELSIF r_GloveboxPurgeBlowerCommand_Pct > 100.0 THEN
    r_GloveboxPurgeBlowerCommand_Pct := 100.0;
END_IF;

(* Clamp Centrifugal Degasser Rotor Velocity Demand [0.0 RPM to 600.0 RPM] *)
IF (n_PackMLStateIndex <> 11) OR (NOT bSafety_HardwareChainHealthy) THEN
    r_CentrifugeSpeedDemand_RPM := 0.0;
ELSE
    IF r_CentrifugeSpeedDemand_RPM < 0.0 THEN
        r_CentrifugeSpeedDemand_RPM := 0.0;
    ELSIF r_CentrifugeSpeedDemand_RPM > 600.0 THEN
        r_CentrifugeSpeedDemand_RPM := 600.0;
    END_IF;
END_IF;

(* Clamp Ultrasonic Pulse Generator Power Demand [0.0% to 100.0%] *)
IF r_UltraPulsePowerCommand_Pct < 0.0 THEN
    r_UltraPulsePowerCommand_Pct := 0.0;
ELSIF r_UltraPulsePowerCommand_Pct > 100.0 THEN
    r_UltraPulsePowerCommand_Pct := 100.0;
END_IF;

(* Total Processed Cell Count lower 16 bits packed into bits 16..31 of dw_StationStatusWord2 *)
dw_StationStatusWord2 := dw_StationStatusWord2 OR SHL(DINT_TO_DWORD(n_TotalCellsProcessedCount AND 16#0000FFFF), 16);

END_FUNCTION_BLOCK
""")

    return "\n".join(lines)

if __name__ == '__main__':
    p7 = get_part7()
    print(f"Part 7 character length: {len(p7)}")
