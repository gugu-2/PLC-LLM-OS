import shutil

# Copy modules p2 to p7
for f in ['spotweld_p2_tmr.py', 'spotweld_p3_observer.py', 'spotweld_p4_mpc.py', 'spotweld_p5_fsm.py', 'spotweld_p6_alarms.py', 'spotweld_p7_safety.py']:
    shutil.copyfile(f'scratch/spotweld/{f}', f'scratch/{f}')
    print(f"Copied scratch/{f}")

# Read p8
with open('scratch/spotweld/spotweld_p8_telemetry.py', 'r', encoding='utf-8') as f:
    p8 = f.read()

# Additional alarm word packing lines
additional_alarm_pack = '''    (* --- Alarm Word 3: Robot Interference Zone Lockouts --- *)
    dwAlarmWord3_ZoneInterlocks := 16#00000000;
    IF NOT bRobot1_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000001; END_IF; (* Bit 0: R1 safe zone breach *)
    IF NOT bRobot2_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000002; END_IF; (* Bit 1: R2 safe zone breach *)
    IF NOT bRobot3_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000004; END_IF; (* Bit 2: R3 safe zone breach *)
    IF NOT bRobot4_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000008; END_IF; (* Bit 3: R4 safe zone breach *)
    IF bRobot1_ZoneRequestUnderbody AND NOT bRobot1_ZoneGrantUnderbody THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000010; END_IF;
    IF bRobot2_ZoneRequestUnderbody AND NOT bRobot2_ZoneGrantUnderbody THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000020; END_IF;
    IF bRobot3_ZoneRequestSideOuter AND NOT bRobot3_ZoneGrantSideOuter THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000040; END_IF;
    IF bRobot4_ZoneRequestSideOuter AND NOT bRobot4_ZoneGrantSideOuter THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000080; END_IF;

    (* --- Alarm Word 5: Category 4 PL e / SIL 3 Safety Interlock Word --- *)
    dwAlarmWord5_SafetyInterlocks := 16#00000000;
    IF NOT bStationEStopDualChA THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000001; END_IF; (* Bit 0: E-Stop ChA trip *)
    IF NOT bStationEStopDualChB THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000002; END_IF; (* Bit 1: E-Stop ChB trip *)
    IF (bStationEStopDualChA <> bStationEStopDualChB) THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000004; END_IF; (* Bit 2: Discrepancy cross-fault *)
    IF bStationFaultTripped THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000008; END_IF; (* Bit 3: Cell master fault trip *)

    (* --- Alarm Word 6: Electrode Cap Dresser Diagnostics Word --- *)
    dwAlarmWord6_CapDresserFaults := 16#00000000;
    IF NOT bCapDresser1_ChipsVacuumOK THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000001; END_IF; (* Bit 0: Dresser 1 vacuum low *)
    IF NOT bCapDresser2_ChipsVacuumOK THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000002; END_IF; (* Bit 1: Dresser 2 vacuum low *)
    IF rCapDresser1_CutterTorqueNm > 14.5 THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000004; END_IF; (* Bit 2: Dresser 1 motor torque high *)
    IF rCapDresser2_CutterTorqueNm > 14.5 THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000008; END_IF; (* Bit 3: Dresser 2 motor torque high *)
    IF rElectrodeCapFaceDiameter_R1_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000010; END_IF; (* Bit 4: R1 cap wear limit *)
    IF rElectrodeCapFaceDiameter_R2_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000020; END_IF; (* Bit 5: R2 cap wear limit *)
    IF rElectrodeCapFaceDiameter_R3_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000040; END_IF; (* Bit 6: R3 cap wear limit *)
    IF rElectrodeCapFaceDiameter_R4_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000080; END_IF; (* Bit 7: R4 cap wear limit *)

    (* --- Alarm Word 7: MFDC Inverter Thermal & Electrical Trip Word --- *)
    dwAlarmWord7_InverterThermalTrips := 16#00000000;
    IF rMFDC_WaterTempInlet_degC >= rAlarmTrip_WaterTemp_HighHigh_C THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000001; END_IF; (* Bit 0: Inlet water HH *)
    IF rMFDC_WaterTempOutlet_degC >= rAlarmTrip_WaterTemp_HighHigh_C THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000002; END_IF; (* Bit 1: Outlet water HH *)
    IF rMFDC_WaterTempOutlet_degC >= rAlarmTrip_WaterTemp_High_DegC THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000004; END_IF; (* Bit 2: Outlet water H *)
    IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000008; END_IF; (* Bit 3: Water flow LL timeout *)

    (* --- Alarm Word 8: Fieldbus Industrial Network Communication Diagnostics Word --- *)
    dwAlarmWord8_FieldbusDiagnostics := 16#00000000;
    IF NOT bClampAllClosedVerified AND (nStationActiveState >= 5) AND (nStationActiveState <= 11) THEN
        dwAlarmWord8_FieldbusDiagnostics := dwAlarmWord8_FieldbusDiagnostics OR 16#00000001; (* Bit 0: Tooling clamp lost during weld cycle *)
    END_IF;
    IF NOT bClampAllOpenedVerified AND (nStationActiveState = 15) THEN
        dwAlarmWord8_FieldbusDiagnostics := dwAlarmWord8_FieldbusDiagnostics OR 16#00000002; (* Bit 1: Tooling clamp unclamp fail at discharge *)
    END_IF;
    IF NOT bSkidInPositionPE2 AND (nStationActiveState >= 3) AND (nStationActiveState <= 14) THEN
        dwAlarmWord8_FieldbusDiagnostics := dwAlarmWord8_FieldbusDiagnostics OR 16#00000004; (* Bit 2: Skid shifted out of position *)
    END_IF;'''

target_marker = 'lines.append("    rStatisticalCpk_WeldEnergy := rSPC_EnergyCpk;")'

lines = p8.splitlines()
out_lines = []
for line in lines:
    out_lines.append(line)
    if 'rStatisticalCpk_WeldEnergy := rSPC_EnergyCpk;' in line:
        for append_line in additional_alarm_pack.splitlines():
            out_lines.append(f'    lines.append("{append_line}")')

p8_updated = "\n".join(out_lines)

with open('scratch/spotweld_p8_telemetry.py', 'w', encoding='utf-8') as f:
    f.write(p8_updated)

print("scratch/spotweld_p8_telemetry.py written with dwAlarmWord1..8!")
