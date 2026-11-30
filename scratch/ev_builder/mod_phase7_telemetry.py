# scratch/ev_builder/mod_phase7_telemetry.py
"""
Generates Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Status Registers.
"""

def generate_phase7():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                                      *)")
    a("(* ==================================================================================================================== *)")
    a("(* Computes overall powertrain energy balance, mechanical delivered power, combined inverter efficiency, and packs     *)")
    a("(* all discrete states into 4 primary 32-bit Status Words (dwStatusWord1..4) and 8 ISA-18.2 Alarm Words.               *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* Step 7.1: Powertrain Energy Balance & Instantaneous Efficiency Analytics *)")
    a("rTotalAxleDeliveredTorque := rTorqueCommandLeftMotor + rTorqueCommandRightMotor;")
    a("rTotalAxleMechanicalPowerKW := (rTotalAxleDeliveredTorque * (rVehicleSpeedKmh / 3.6 / rParam_WheelRadius_Rw)) * 0.001;")
    a("rTotalElectricalPowerKW := (rTMR_DCLinkVolt_VotedOutput * rBatteryPackCurrentBus) * 0.001;")
    a("IF (rTotalElectricalPowerKW > 5.0 AND rTotalAxleMechanicalPowerKW > 0.0) THEN")
    a("    rCombinedInverterEfficiency := (rTotalAxleMechanicalPowerKW / rTotalElectricalPowerKW) * 100.0;")
    a("    IF (rCombinedInverterEfficiency > 98.50) THEN rCombinedInverterEfficiency := 98.50; END_IF;")
    a("    IF (rCombinedInverterEfficiency < 50.00) THEN rCombinedInverterEfficiency := 50.00; END_IF;")
    a("ELSE")
    a("    rCombinedInverterEfficiency := 95.00;")
    a("END_IF;")
    a("")

    a("(* Step 7.2: Packing dwStatusWord1 (Primary Operating Status Register) *)")
    a("dwStatusWord1 := 16#00000000;")
    a("IF bInverterReadyToDrive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    a("IF bMainContactorClosed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    a("IF bPrechargeComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    a("IF bInverterGeneralFault THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    a("IF bActiveShortCircuitActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    a("IF bSafeTorqueOffConfirmed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    a("IF bRegenBrakingActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    a("IF bTorqueVectoringEngaged THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    a("IF bTractionControlASR_Active THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;")
    a("IF bThermalDeratingWarning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;")
    a("IF bAntiJerkDampingActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;")
    a("IF bDualMotorEfficiencyMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;")
    a("IF bHillHoldAssistRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;")
    a("IF bDynoBenchCalibrationMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;")
    a("IF bTractionControlOverride THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;")
    a("IF bFastDischargeBleederCommand THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;")
    a("IF bPrechargeRelayCommand THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;")
    a("IF bMainContactorCommand THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;")
    a("dwStatusWord1 := dwStatusWord1 OR SHL(UDINT_TO_DWORD(udiPackML_CurrentState AND 16#0F), 20);")
    a("")

    a("(* Step 7.3: Packing dwStatusWord2 (Vehicle Dynamics & Inverter Modulation Modes) *)")
    a("dwStatusWord2 := 16#00000000;")
    a("IF (rModulationIndex_L >= 0.90) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;")
    a("IF (rModulationIndex_R >= 0.90) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;")
    a("IF (rFSM_FluxWeakening_Id_L < -10.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;")
    a("IF (rFSM_FluxWeakening_Id_R < -10.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;")
    a("IF (ABS(rFSM_TorqueVectoring_DeltaT) > 10.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;")
    a("IF (rFSM_ASR_TorqueReduction_L > 10.0 OR rFSM_ASR_TorqueReduction_R > 10.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;")
    a("IF (ABS(rDCLinkCapacitorDampingVoltage) > 1.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;")
    a("IF (rCarrierPhaseShiftDegrees > 90.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;")
    a("")

    a("(* Step 7.4: Packing dwStatusWord3 (2oo3 TMR Sensor Redundancy & Degradation Modes) *)")
    a("dwStatusWord3 := 16#00000000;")
    triad_names = ["PhaseCur_L", "DCLinkVolt", "RotorAngle_L", "SiCTemp_L", "PhaseCur_R", "RotorAngle_R", "SiCTemp_R", "DeltaP_Coolant"]
    for idx, tname in enumerate(triad_names):
        shift = idx * 3
        a(f"dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iTMR_{tname}_DegradedState AND 16#07), {shift});")
    a("")

    a("(* Step 7.5: Packing dwStatusWord4 (ISO 13849-1 Category 4 Safety Interlock Status) *)")
    a("dwStatusWord4 := 16#00000000;")
    a("IF bHVIL_LoopCircuit_A THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;")
    a("IF bHVIL_LoopCircuit_B THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;")
    a("IF bHardwareSTO_Channel_A THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;")
    a("IF bHardwareSTO_Channel_B THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;")
    a("IF bPyrofuseContinuityOk THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;")
    a("IF bSiC_DesatTrip_Echo_L THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;")
    a("IF bSiC_DesatTrip_Echo_R THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;")
    a("IF bSIF_HVIL_FaultTripped THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;")
    a("IF bSIF_STO_FaultTripped THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF;")
    a("IF bSIF_PyrofuseBlownTrip THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF;")
    a("IF bSIF_DesatHardwareLatch_L THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF;")
    a("IF bSIF_DesatHardwareLatch_R THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF;")
    a("IF bSIF_ASC_HardwareEngaged THEN dwStatusWord4 := dwStatusWord4 OR 16#00001000; END_IF;")
    a("")

    a("(* Step 7.6: Packing ANSI/ISA-18.2 Alarm Words (dwAlarmWord1..4) *)")
    alarm_vars = [
        "DCLinkVoltage", "LeftPhaseCurrentRMS", "RightPhaseCurrentRMS",
        "LeftSiCJunctionTemp", "RightSiCJunctionTemp", "LeftMotorStatorTemp",
        "RightMotorStatorTemp", "LeftResolverAmplitude", "RightResolverAmplitude",
        "CoolingDiffPressure", "HalfShaftTorqueRipple", "BatteryPackSoC"
    ]
    a("dwAlarmWord1_ISA_HH := 16#00000000;")
    a("dwAlarmWord2_ISA_H := 16#00000000;")
    a("dwAlarmWord3_ISA_L := 16#00000000;")
    a("dwAlarmWord4_ISA_LL := 16#00000000;")
    for idx, av in enumerate(alarm_vars):
        mask = hex(1 << idx)
        a(f"IF bAlarm_{av}_Latched_HH THEN dwAlarmWord1_ISA_HH := dwAlarmWord1_ISA_HH OR {mask}; END_IF;")
        a(f"IF bAlarm_{av}_Latched_H THEN dwAlarmWord2_ISA_H := dwAlarmWord2_ISA_H OR {mask}; END_IF;")
        a(f"IF bAlarm_{av}_Latched_L THEN dwAlarmWord3_ISA_L := dwAlarmWord3_ISA_L OR {mask}; END_IF;")
        a(f"IF bAlarm_{av}_Latched_LL THEN dwAlarmWord4_ISA_LL := dwAlarmWord4_ISA_LL OR {mask}; END_IF;")
    a("")

    a("(* Step 7.7: Packing Diagnostic & Derate Alarm Registers (dwAlarmWord5..8) *)")
    a("dwAlarmWord5_Diagnostics := 16#00000000;")
    for idx, tname in enumerate(triad_names):
        shift = idx * 3
        a(f"IF bTMR_{tname}_TripAB THEN dwAlarmWord5_Diagnostics := dwAlarmWord5_Diagnostics OR SHL(16#01, {shift}); END_IF;")
        a(f"IF bTMR_{tname}_TripBC THEN dwAlarmWord5_Diagnostics := dwAlarmWord5_Diagnostics OR SHL(16#02, {shift}); END_IF;")
        a(f"IF bTMR_{tname}_TripCA THEN dwAlarmWord5_Diagnostics := dwAlarmWord5_Diagnostics OR SHL(16#04, {shift}); END_IF;")
    a("")

    a("dwAlarmWord6_ThermalLimits := 16#00000000;")
    a("IF (rTMR_SiCTemp_L_VotedOutput > 145.0) THEN dwAlarmWord6_ThermalLimits := dwAlarmWord6_ThermalLimits OR 16#00000001; END_IF;")
    a("IF (rTMR_SiCTemp_R_VotedOutput > 145.0) THEN dwAlarmWord6_ThermalLimits := dwAlarmWord6_ThermalLimits OR 16#00000002; END_IF;")
    a("IF (rEstimatedMotorTempHotspot_L > 160.0) THEN dwAlarmWord6_ThermalLimits := dwAlarmWord6_ThermalLimits OR 16#00000004; END_IF;")
    a("IF (rEstimatedMotorTempHotspot_R > 160.0) THEN dwAlarmWord6_ThermalLimits := dwAlarmWord6_ThermalLimits OR 16#00000008; END_IF;")
    a("IF (rTMR_SiCTemp_L_VotedOutput > 165.0) THEN dwAlarmWord6_ThermalLimits := dwAlarmWord6_ThermalLimits OR 16#00000010; END_IF;")
    a("IF (rTMR_SiCTemp_R_VotedOutput > 165.0) THEN dwAlarmWord6_ThermalLimits := dwAlarmWord6_ThermalLimits OR 16#00000020; END_IF;")
    a("")

    a("dwAlarmWord7_DerateReason := 16#00000000;")
    a("IF bThermalDeratingWarning THEN dwAlarmWord7_DerateReason := dwAlarmWord7_DerateReason OR 16#00000001; END_IF;")
    a("IF (rBatteryPackSoC < 20.0) THEN dwAlarmWord7_DerateReason := dwAlarmWord7_DerateReason OR 16#00000002; END_IF;")
    a("IF (rBatteryPackVoltageBus < 650.0) THEN dwAlarmWord7_DerateReason := dwAlarmWord7_DerateReason OR 16#00000004; END_IF;")
    a("IF (rTMR_DeltaP_Coolant_VotedOutput < 0.80) THEN dwAlarmWord7_DerateReason := dwAlarmWord7_DerateReason OR 16#00000008; END_IF;")
    a("")

    a("dwAlarmWord8_SafetyInterlock := 16#00000000;")
    a("IF bSIF_HVIL_FaultTripped THEN dwAlarmWord8_SafetyInterlock := dwAlarmWord8_SafetyInterlock OR 16#00000001; END_IF;")
    a("IF bSIF_STO_FaultTripped THEN dwAlarmWord8_SafetyInterlock := dwAlarmWord8_SafetyInterlock OR 16#00000002; END_IF;")
    a("IF bSIF_PyrofuseBlownTrip THEN dwAlarmWord8_SafetyInterlock := dwAlarmWord8_SafetyInterlock OR 16#00000004; END_IF;")
    a("IF bSIF_DesatHardwareLatch_L THEN dwAlarmWord8_SafetyInterlock := dwAlarmWord8_SafetyInterlock OR 16#00000008; END_IF;")
    a("IF bSIF_DesatHardwareLatch_R THEN dwAlarmWord8_SafetyInterlock := dwAlarmWord8_SafetyInterlock OR 16#00000010; END_IF;")
    a("IF bSIF_ASC_HardwareEngaged THEN dwAlarmWord8_SafetyInterlock := dwAlarmWord8_SafetyInterlock OR 16#00000020; END_IF;")
    a("")

    a("END_FUNCTION_BLOCK")
    return lines

print("mod_phase7_telemetry loaded.")
