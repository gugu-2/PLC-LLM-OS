(* =================================================================================================== *)
(* PHASE 4: DYNAMIC INTER-STAND LOOPERS & 2D WORK ROLL THERMAL CROWN / BENDING OBSERVER                *)
(* Loopers L1 to L6 Dynamics, Tension Observer, 112-Node Finite-Difference Heat Diffusion & Legendre    *)
(* =================================================================================================== *)

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L1: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F1 TO F2)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL1_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL1_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL1_CylinderBoreDiameter * fL1_CylinderBoreDiameter * 0.25) - (fL1_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL1_CylinderBoreDiameter * fL1_CylinderBoreDiameter - fL1_CylinderRodDiameter * fL1_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL1_ArmDeadWeight_kg * 9.81 * (fL1_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL1_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL1_TensionFilter_State := fL1_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL1_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF1_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL1_EstimatedSpecificTension := (fL1_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL1_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL1_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL1_TargetLooperAngle - fL1_LooperArmAngle; (* Angle Error [deg] *)
fL1_AngleIntegralError := LIMIT(-25.0, fL1_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL1_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL1_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL1_TargetSpecificTension - fL1_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL1_TensionIntegralError := LIMIT(-50.0, fL1_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL1_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL1_TensionIntegralError * 0.12), 25.0);
fF2_CmdMainMotorSpeedTrim := fL1_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L2: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F2 TO F3)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL2_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL2_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL2_CylinderBoreDiameter * fL2_CylinderBoreDiameter * 0.25) - (fL2_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL2_CylinderBoreDiameter * fL2_CylinderBoreDiameter - fL2_CylinderRodDiameter * fL2_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL2_ArmDeadWeight_kg * 9.81 * (fL2_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL2_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL2_TensionFilter_State := fL2_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL2_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF2_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL2_EstimatedSpecificTension := (fL2_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL2_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL2_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL2_TargetLooperAngle - fL2_LooperArmAngle; (* Angle Error [deg] *)
fL2_AngleIntegralError := LIMIT(-25.0, fL2_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL2_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL2_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL2_TargetSpecificTension - fL2_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL2_TensionIntegralError := LIMIT(-50.0, fL2_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL2_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL2_TensionIntegralError * 0.12), 25.0);
fF3_CmdMainMotorSpeedTrim := fL2_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L3: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F3 TO F4)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL3_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL3_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL3_CylinderBoreDiameter * fL3_CylinderBoreDiameter * 0.25) - (fL3_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL3_CylinderBoreDiameter * fL3_CylinderBoreDiameter - fL3_CylinderRodDiameter * fL3_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL3_ArmDeadWeight_kg * 9.81 * (fL3_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL3_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL3_TensionFilter_State := fL3_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL3_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF3_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL3_EstimatedSpecificTension := (fL3_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL3_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL3_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL3_TargetLooperAngle - fL3_LooperArmAngle; (* Angle Error [deg] *)
fL3_AngleIntegralError := LIMIT(-25.0, fL3_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL3_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL3_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL3_TargetSpecificTension - fL3_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL3_TensionIntegralError := LIMIT(-50.0, fL3_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL3_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL3_TensionIntegralError * 0.12), 25.0);
fF4_CmdMainMotorSpeedTrim := fL3_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L4: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F4 TO F5)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL4_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL4_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL4_CylinderBoreDiameter * fL4_CylinderBoreDiameter * 0.25) - (fL4_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL4_CylinderBoreDiameter * fL4_CylinderBoreDiameter - fL4_CylinderRodDiameter * fL4_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL4_ArmDeadWeight_kg * 9.81 * (fL4_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL4_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL4_TensionFilter_State := fL4_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL4_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF4_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL4_EstimatedSpecificTension := (fL4_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL4_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL4_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL4_TargetLooperAngle - fL4_LooperArmAngle; (* Angle Error [deg] *)
fL4_AngleIntegralError := LIMIT(-25.0, fL4_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL4_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL4_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL4_TargetSpecificTension - fL4_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL4_TensionIntegralError := LIMIT(-50.0, fL4_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL4_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL4_TensionIntegralError * 0.12), 25.0);
fF5_CmdMainMotorSpeedTrim := fL4_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L5: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F5 TO F6)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL5_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL5_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL5_CylinderBoreDiameter * fL5_CylinderBoreDiameter * 0.25) - (fL5_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL5_CylinderBoreDiameter * fL5_CylinderBoreDiameter - fL5_CylinderRodDiameter * fL5_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL5_ArmDeadWeight_kg * 9.81 * (fL5_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL5_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL5_TensionFilter_State := fL5_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL5_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF5_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL5_EstimatedSpecificTension := (fL5_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL5_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL5_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL5_TargetLooperAngle - fL5_LooperArmAngle; (* Angle Error [deg] *)
fL5_AngleIntegralError := LIMIT(-25.0, fL5_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL5_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL5_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL5_TargetSpecificTension - fL5_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL5_TensionIntegralError := LIMIT(-50.0, fL5_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL5_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL5_TensionIntegralError * 0.12), 25.0);
fF6_CmdMainMotorSpeedTrim := fL5_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L6: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F6 TO F7)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL6_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL6_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL6_CylinderBoreDiameter * fL6_CylinderBoreDiameter * 0.25) - (fL6_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL6_CylinderBoreDiameter * fL6_CylinderBoreDiameter - fL6_CylinderRodDiameter * fL6_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL6_ArmDeadWeight_kg * 9.81 * (fL6_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL6_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL6_TensionFilter_State := fL6_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL6_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF6_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL6_EstimatedSpecificTension := (fL6_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL6_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL6_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL6_TargetLooperAngle - fL6_LooperArmAngle; (* Angle Error [deg] *)
fL6_AngleIntegralError := LIMIT(-25.0, fL6_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL6_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL6_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL6_TargetSpecificTension - fL6_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL6_TensionIntegralError := LIMIT(-50.0, fL6_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL6_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL6_TensionIntegralError * 0.12), 25.0);
fF7_CmdMainMotorSpeedTrim := fL6_CmdDownstreamSpeedTrim;

(* =================================================================================================== *)
(* 2D WORK ROLL THERMAL CROWN & WEAR MODEL (16 AXIAL BARREL SLICES PER STAND, F1 TO F7)                 *)
(* Radial Heat Diffusion, Strip Contact Influx, Spray Convective Extraction & Archard Wear              *)
(* =================================================================================================== *)
(* Stand F1: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F1 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[1] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[1] - arrF1_RollTemp_Surface[1]) * 18.5;
arrF1_RollTemp_Surface[1] := arrF1_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[1] := arrF1_RollTemp_Core[1] + (((arrF1_RollTemp_Surface[1] - arrF1_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[1] := arrF1_RollWearProfile_um[1] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[1] := arrF1_ThermalCrownProfile_um[1] - arrF1_RollWearProfile_um[1];
(* Stand F1 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[2] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[2] - arrF1_RollTemp_Surface[2]) * 18.5;
arrF1_RollTemp_Surface[2] := arrF1_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[2] := arrF1_RollTemp_Core[2] + (((arrF1_RollTemp_Surface[2] - arrF1_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[2] := arrF1_RollWearProfile_um[2] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[2] := arrF1_ThermalCrownProfile_um[2] - arrF1_RollWearProfile_um[2];
(* Stand F1 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[3] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[3] - arrF1_RollTemp_Surface[3]) * 18.5;
arrF1_RollTemp_Surface[3] := arrF1_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[3] := arrF1_RollTemp_Core[3] + (((arrF1_RollTemp_Surface[3] - arrF1_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[3] := arrF1_RollWearProfile_um[3] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[3] := arrF1_ThermalCrownProfile_um[3] - arrF1_RollWearProfile_um[3];
(* Stand F1 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[4] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[4] - arrF1_RollTemp_Surface[4]) * 18.5;
arrF1_RollTemp_Surface[4] := arrF1_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[4] := arrF1_RollTemp_Core[4] + (((arrF1_RollTemp_Surface[4] - arrF1_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[4] := arrF1_RollWearProfile_um[4] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[4] := arrF1_ThermalCrownProfile_um[4] - arrF1_RollWearProfile_um[4];
(* Stand F1 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[5] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[5] - arrF1_RollTemp_Surface[5]) * 18.5;
arrF1_RollTemp_Surface[5] := arrF1_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[5] := arrF1_RollTemp_Core[5] + (((arrF1_RollTemp_Surface[5] - arrF1_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[5] := arrF1_RollWearProfile_um[5] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[5] := arrF1_ThermalCrownProfile_um[5] - arrF1_RollWearProfile_um[5];
(* Stand F1 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[6] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[6] - arrF1_RollTemp_Surface[6]) * 18.5;
arrF1_RollTemp_Surface[6] := arrF1_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[6] := arrF1_RollTemp_Core[6] + (((arrF1_RollTemp_Surface[6] - arrF1_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[6] := arrF1_RollWearProfile_um[6] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[6] := arrF1_ThermalCrownProfile_um[6] - arrF1_RollWearProfile_um[6];
(* Stand F1 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[7] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[7] - arrF1_RollTemp_Surface[7]) * 18.5;
arrF1_RollTemp_Surface[7] := arrF1_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[7] := arrF1_RollTemp_Core[7] + (((arrF1_RollTemp_Surface[7] - arrF1_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[7] := arrF1_RollWearProfile_um[7] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[7] := arrF1_ThermalCrownProfile_um[7] - arrF1_RollWearProfile_um[7];
(* Stand F1 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[8] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[8] - arrF1_RollTemp_Surface[8]) * 18.5;
arrF1_RollTemp_Surface[8] := arrF1_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[8] := arrF1_RollTemp_Core[8] + (((arrF1_RollTemp_Surface[8] - arrF1_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[8] := arrF1_RollWearProfile_um[8] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[8] := arrF1_ThermalCrownProfile_um[8] - arrF1_RollWearProfile_um[8];
(* Stand F1 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[9] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[9] - arrF1_RollTemp_Surface[9]) * 18.5;
arrF1_RollTemp_Surface[9] := arrF1_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[9] := arrF1_RollTemp_Core[9] + (((arrF1_RollTemp_Surface[9] - arrF1_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[9] := arrF1_RollWearProfile_um[9] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[9] := arrF1_ThermalCrownProfile_um[9] - arrF1_RollWearProfile_um[9];
(* Stand F1 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[10] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[10] - arrF1_RollTemp_Surface[10]) * 18.5;
arrF1_RollTemp_Surface[10] := arrF1_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[10] := arrF1_RollTemp_Core[10] + (((arrF1_RollTemp_Surface[10] - arrF1_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[10] := arrF1_RollWearProfile_um[10] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[10] := arrF1_ThermalCrownProfile_um[10] - arrF1_RollWearProfile_um[10];
(* Stand F1 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[11] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[11] - arrF1_RollTemp_Surface[11]) * 18.5;
arrF1_RollTemp_Surface[11] := arrF1_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[11] := arrF1_RollTemp_Core[11] + (((arrF1_RollTemp_Surface[11] - arrF1_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[11] := arrF1_RollWearProfile_um[11] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[11] := arrF1_ThermalCrownProfile_um[11] - arrF1_RollWearProfile_um[11];
(* Stand F1 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[12] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[12] - arrF1_RollTemp_Surface[12]) * 18.5;
arrF1_RollTemp_Surface[12] := arrF1_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[12] := arrF1_RollTemp_Core[12] + (((arrF1_RollTemp_Surface[12] - arrF1_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[12] := arrF1_RollWearProfile_um[12] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[12] := arrF1_ThermalCrownProfile_um[12] - arrF1_RollWearProfile_um[12];
(* Stand F1 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[13] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[13] - arrF1_RollTemp_Surface[13]) * 18.5;
arrF1_RollTemp_Surface[13] := arrF1_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[13] := arrF1_RollTemp_Core[13] + (((arrF1_RollTemp_Surface[13] - arrF1_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[13] := arrF1_RollWearProfile_um[13] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[13] := arrF1_ThermalCrownProfile_um[13] - arrF1_RollWearProfile_um[13];
(* Stand F1 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[14] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[14] - arrF1_RollTemp_Surface[14]) * 18.5;
arrF1_RollTemp_Surface[14] := arrF1_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[14] := arrF1_RollTemp_Core[14] + (((arrF1_RollTemp_Surface[14] - arrF1_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[14] := arrF1_RollWearProfile_um[14] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[14] := arrF1_ThermalCrownProfile_um[14] - arrF1_RollWearProfile_um[14];
(* Stand F1 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[15] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[15] - arrF1_RollTemp_Surface[15]) * 18.5;
arrF1_RollTemp_Surface[15] := arrF1_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[15] := arrF1_RollTemp_Core[15] + (((arrF1_RollTemp_Surface[15] - arrF1_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[15] := arrF1_RollWearProfile_um[15] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[15] := arrF1_ThermalCrownProfile_um[15] - arrF1_RollWearProfile_um[15];
(* Stand F1 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[16] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[16] - arrF1_RollTemp_Surface[16]) * 18.5;
arrF1_RollTemp_Surface[16] := arrF1_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[16] := arrF1_RollTemp_Core[16] + (((arrF1_RollTemp_Surface[16] - arrF1_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[16] := arrF1_RollWearProfile_um[16] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[16] := arrF1_ThermalCrownProfile_um[16] - arrF1_RollWearProfile_um[16];
(* Stand F1 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF1_CalculatedCrown_C2 := ((arrF1_NetRollProfile_um[8] + arrF1_NetRollProfile_um[9]) * 0.5) - ((arrF1_NetRollProfile_um[1] + arrF1_NetRollProfile_um[16]) * 0.5);
fF1_CalculatedCrown_C4 := ((arrF1_NetRollProfile_um[4] + arrF1_NetRollProfile_um[13]) * 0.5) - ((arrF1_NetRollProfile_um[1] + arrF1_NetRollProfile_um[8] + arrF1_NetRollProfile_um[9] + arrF1_NetRollProfile_um[16]) * 0.25);

(* Stand F2: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F2 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[1] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[1] - arrF2_RollTemp_Surface[1]) * 18.5;
arrF2_RollTemp_Surface[1] := arrF2_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[1] := arrF2_RollTemp_Core[1] + (((arrF2_RollTemp_Surface[1] - arrF2_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[1] := arrF2_RollWearProfile_um[1] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[1] := arrF2_ThermalCrownProfile_um[1] - arrF2_RollWearProfile_um[1];
(* Stand F2 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[2] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[2] - arrF2_RollTemp_Surface[2]) * 18.5;
arrF2_RollTemp_Surface[2] := arrF2_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[2] := arrF2_RollTemp_Core[2] + (((arrF2_RollTemp_Surface[2] - arrF2_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[2] := arrF2_RollWearProfile_um[2] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[2] := arrF2_ThermalCrownProfile_um[2] - arrF2_RollWearProfile_um[2];
(* Stand F2 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[3] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[3] - arrF2_RollTemp_Surface[3]) * 18.5;
arrF2_RollTemp_Surface[3] := arrF2_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[3] := arrF2_RollTemp_Core[3] + (((arrF2_RollTemp_Surface[3] - arrF2_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[3] := arrF2_RollWearProfile_um[3] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[3] := arrF2_ThermalCrownProfile_um[3] - arrF2_RollWearProfile_um[3];
(* Stand F2 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[4] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[4] - arrF2_RollTemp_Surface[4]) * 18.5;
arrF2_RollTemp_Surface[4] := arrF2_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[4] := arrF2_RollTemp_Core[4] + (((arrF2_RollTemp_Surface[4] - arrF2_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[4] := arrF2_RollWearProfile_um[4] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[4] := arrF2_ThermalCrownProfile_um[4] - arrF2_RollWearProfile_um[4];
(* Stand F2 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[5] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[5] - arrF2_RollTemp_Surface[5]) * 18.5;
arrF2_RollTemp_Surface[5] := arrF2_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[5] := arrF2_RollTemp_Core[5] + (((arrF2_RollTemp_Surface[5] - arrF2_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[5] := arrF2_RollWearProfile_um[5] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[5] := arrF2_ThermalCrownProfile_um[5] - arrF2_RollWearProfile_um[5];
(* Stand F2 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[6] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[6] - arrF2_RollTemp_Surface[6]) * 18.5;
arrF2_RollTemp_Surface[6] := arrF2_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[6] := arrF2_RollTemp_Core[6] + (((arrF2_RollTemp_Surface[6] - arrF2_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[6] := arrF2_RollWearProfile_um[6] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[6] := arrF2_ThermalCrownProfile_um[6] - arrF2_RollWearProfile_um[6];
(* Stand F2 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[7] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[7] - arrF2_RollTemp_Surface[7]) * 18.5;
arrF2_RollTemp_Surface[7] := arrF2_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[7] := arrF2_RollTemp_Core[7] + (((arrF2_RollTemp_Surface[7] - arrF2_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[7] := arrF2_RollWearProfile_um[7] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[7] := arrF2_ThermalCrownProfile_um[7] - arrF2_RollWearProfile_um[7];
(* Stand F2 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[8] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[8] - arrF2_RollTemp_Surface[8]) * 18.5;
arrF2_RollTemp_Surface[8] := arrF2_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[8] := arrF2_RollTemp_Core[8] + (((arrF2_RollTemp_Surface[8] - arrF2_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[8] := arrF2_RollWearProfile_um[8] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[8] := arrF2_ThermalCrownProfile_um[8] - arrF2_RollWearProfile_um[8];
(* Stand F2 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[9] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[9] - arrF2_RollTemp_Surface[9]) * 18.5;
arrF2_RollTemp_Surface[9] := arrF2_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[9] := arrF2_RollTemp_Core[9] + (((arrF2_RollTemp_Surface[9] - arrF2_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[9] := arrF2_RollWearProfile_um[9] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[9] := arrF2_ThermalCrownProfile_um[9] - arrF2_RollWearProfile_um[9];
(* Stand F2 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[10] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[10] - arrF2_RollTemp_Surface[10]) * 18.5;
arrF2_RollTemp_Surface[10] := arrF2_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[10] := arrF2_RollTemp_Core[10] + (((arrF2_RollTemp_Surface[10] - arrF2_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[10] := arrF2_RollWearProfile_um[10] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[10] := arrF2_ThermalCrownProfile_um[10] - arrF2_RollWearProfile_um[10];
(* Stand F2 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[11] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[11] - arrF2_RollTemp_Surface[11]) * 18.5;
arrF2_RollTemp_Surface[11] := arrF2_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[11] := arrF2_RollTemp_Core[11] + (((arrF2_RollTemp_Surface[11] - arrF2_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[11] := arrF2_RollWearProfile_um[11] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[11] := arrF2_ThermalCrownProfile_um[11] - arrF2_RollWearProfile_um[11];
(* Stand F2 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[12] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[12] - arrF2_RollTemp_Surface[12]) * 18.5;
arrF2_RollTemp_Surface[12] := arrF2_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[12] := arrF2_RollTemp_Core[12] + (((arrF2_RollTemp_Surface[12] - arrF2_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[12] := arrF2_RollWearProfile_um[12] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[12] := arrF2_ThermalCrownProfile_um[12] - arrF2_RollWearProfile_um[12];
(* Stand F2 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[13] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[13] - arrF2_RollTemp_Surface[13]) * 18.5;
arrF2_RollTemp_Surface[13] := arrF2_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[13] := arrF2_RollTemp_Core[13] + (((arrF2_RollTemp_Surface[13] - arrF2_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[13] := arrF2_RollWearProfile_um[13] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[13] := arrF2_ThermalCrownProfile_um[13] - arrF2_RollWearProfile_um[13];
(* Stand F2 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[14] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[14] - arrF2_RollTemp_Surface[14]) * 18.5;
arrF2_RollTemp_Surface[14] := arrF2_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[14] := arrF2_RollTemp_Core[14] + (((arrF2_RollTemp_Surface[14] - arrF2_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[14] := arrF2_RollWearProfile_um[14] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[14] := arrF2_ThermalCrownProfile_um[14] - arrF2_RollWearProfile_um[14];
(* Stand F2 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[15] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[15] - arrF2_RollTemp_Surface[15]) * 18.5;
arrF2_RollTemp_Surface[15] := arrF2_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[15] := arrF2_RollTemp_Core[15] + (((arrF2_RollTemp_Surface[15] - arrF2_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[15] := arrF2_RollWearProfile_um[15] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[15] := arrF2_ThermalCrownProfile_um[15] - arrF2_RollWearProfile_um[15];
(* Stand F2 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[16] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[16] - arrF2_RollTemp_Surface[16]) * 18.5;
arrF2_RollTemp_Surface[16] := arrF2_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[16] := arrF2_RollTemp_Core[16] + (((arrF2_RollTemp_Surface[16] - arrF2_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[16] := arrF2_RollWearProfile_um[16] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[16] := arrF2_ThermalCrownProfile_um[16] - arrF2_RollWearProfile_um[16];
(* Stand F2 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF2_CalculatedCrown_C2 := ((arrF2_NetRollProfile_um[8] + arrF2_NetRollProfile_um[9]) * 0.5) - ((arrF2_NetRollProfile_um[1] + arrF2_NetRollProfile_um[16]) * 0.5);
fF2_CalculatedCrown_C4 := ((arrF2_NetRollProfile_um[4] + arrF2_NetRollProfile_um[13]) * 0.5) - ((arrF2_NetRollProfile_um[1] + arrF2_NetRollProfile_um[8] + arrF2_NetRollProfile_um[9] + arrF2_NetRollProfile_um[16]) * 0.25);

(* Stand F3: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F3 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[1] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[1] - arrF3_RollTemp_Surface[1]) * 18.5;
arrF3_RollTemp_Surface[1] := arrF3_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[1] := arrF3_RollTemp_Core[1] + (((arrF3_RollTemp_Surface[1] - arrF3_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[1] := arrF3_RollWearProfile_um[1] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[1] := arrF3_ThermalCrownProfile_um[1] - arrF3_RollWearProfile_um[1];
(* Stand F3 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[2] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[2] - arrF3_RollTemp_Surface[2]) * 18.5;
arrF3_RollTemp_Surface[2] := arrF3_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[2] := arrF3_RollTemp_Core[2] + (((arrF3_RollTemp_Surface[2] - arrF3_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[2] := arrF3_RollWearProfile_um[2] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[2] := arrF3_ThermalCrownProfile_um[2] - arrF3_RollWearProfile_um[2];
(* Stand F3 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[3] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[3] - arrF3_RollTemp_Surface[3]) * 18.5;
arrF3_RollTemp_Surface[3] := arrF3_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[3] := arrF3_RollTemp_Core[3] + (((arrF3_RollTemp_Surface[3] - arrF3_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[3] := arrF3_RollWearProfile_um[3] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[3] := arrF3_ThermalCrownProfile_um[3] - arrF3_RollWearProfile_um[3];
(* Stand F3 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[4] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[4] - arrF3_RollTemp_Surface[4]) * 18.5;
arrF3_RollTemp_Surface[4] := arrF3_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[4] := arrF3_RollTemp_Core[4] + (((arrF3_RollTemp_Surface[4] - arrF3_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[4] := arrF3_RollWearProfile_um[4] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[4] := arrF3_ThermalCrownProfile_um[4] - arrF3_RollWearProfile_um[4];
(* Stand F3 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[5] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[5] - arrF3_RollTemp_Surface[5]) * 18.5;
arrF3_RollTemp_Surface[5] := arrF3_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[5] := arrF3_RollTemp_Core[5] + (((arrF3_RollTemp_Surface[5] - arrF3_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[5] := arrF3_RollWearProfile_um[5] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[5] := arrF3_ThermalCrownProfile_um[5] - arrF3_RollWearProfile_um[5];
(* Stand F3 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[6] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[6] - arrF3_RollTemp_Surface[6]) * 18.5;
arrF3_RollTemp_Surface[6] := arrF3_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[6] := arrF3_RollTemp_Core[6] + (((arrF3_RollTemp_Surface[6] - arrF3_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[6] := arrF3_RollWearProfile_um[6] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[6] := arrF3_ThermalCrownProfile_um[6] - arrF3_RollWearProfile_um[6];
(* Stand F3 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[7] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[7] - arrF3_RollTemp_Surface[7]) * 18.5;
arrF3_RollTemp_Surface[7] := arrF3_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[7] := arrF3_RollTemp_Core[7] + (((arrF3_RollTemp_Surface[7] - arrF3_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[7] := arrF3_RollWearProfile_um[7] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[7] := arrF3_ThermalCrownProfile_um[7] - arrF3_RollWearProfile_um[7];
(* Stand F3 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[8] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[8] - arrF3_RollTemp_Surface[8]) * 18.5;
arrF3_RollTemp_Surface[8] := arrF3_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[8] := arrF3_RollTemp_Core[8] + (((arrF3_RollTemp_Surface[8] - arrF3_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[8] := arrF3_RollWearProfile_um[8] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[8] := arrF3_ThermalCrownProfile_um[8] - arrF3_RollWearProfile_um[8];
(* Stand F3 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[9] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[9] - arrF3_RollTemp_Surface[9]) * 18.5;
arrF3_RollTemp_Surface[9] := arrF3_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[9] := arrF3_RollTemp_Core[9] + (((arrF3_RollTemp_Surface[9] - arrF3_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[9] := arrF3_RollWearProfile_um[9] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[9] := arrF3_ThermalCrownProfile_um[9] - arrF3_RollWearProfile_um[9];
(* Stand F3 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[10] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[10] - arrF3_RollTemp_Surface[10]) * 18.5;
arrF3_RollTemp_Surface[10] := arrF3_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[10] := arrF3_RollTemp_Core[10] + (((arrF3_RollTemp_Surface[10] - arrF3_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[10] := arrF3_RollWearProfile_um[10] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[10] := arrF3_ThermalCrownProfile_um[10] - arrF3_RollWearProfile_um[10];
(* Stand F3 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[11] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[11] - arrF3_RollTemp_Surface[11]) * 18.5;
arrF3_RollTemp_Surface[11] := arrF3_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[11] := arrF3_RollTemp_Core[11] + (((arrF3_RollTemp_Surface[11] - arrF3_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[11] := arrF3_RollWearProfile_um[11] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[11] := arrF3_ThermalCrownProfile_um[11] - arrF3_RollWearProfile_um[11];
(* Stand F3 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[12] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[12] - arrF3_RollTemp_Surface[12]) * 18.5;
arrF3_RollTemp_Surface[12] := arrF3_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[12] := arrF3_RollTemp_Core[12] + (((arrF3_RollTemp_Surface[12] - arrF3_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[12] := arrF3_RollWearProfile_um[12] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[12] := arrF3_ThermalCrownProfile_um[12] - arrF3_RollWearProfile_um[12];
(* Stand F3 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[13] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[13] - arrF3_RollTemp_Surface[13]) * 18.5;
arrF3_RollTemp_Surface[13] := arrF3_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[13] := arrF3_RollTemp_Core[13] + (((arrF3_RollTemp_Surface[13] - arrF3_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[13] := arrF3_RollWearProfile_um[13] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[13] := arrF3_ThermalCrownProfile_um[13] - arrF3_RollWearProfile_um[13];
(* Stand F3 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[14] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[14] - arrF3_RollTemp_Surface[14]) * 18.5;
arrF3_RollTemp_Surface[14] := arrF3_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[14] := arrF3_RollTemp_Core[14] + (((arrF3_RollTemp_Surface[14] - arrF3_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[14] := arrF3_RollWearProfile_um[14] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[14] := arrF3_ThermalCrownProfile_um[14] - arrF3_RollWearProfile_um[14];
(* Stand F3 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[15] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[15] - arrF3_RollTemp_Surface[15]) * 18.5;
arrF3_RollTemp_Surface[15] := arrF3_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[15] := arrF3_RollTemp_Core[15] + (((arrF3_RollTemp_Surface[15] - arrF3_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[15] := arrF3_RollWearProfile_um[15] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[15] := arrF3_ThermalCrownProfile_um[15] - arrF3_RollWearProfile_um[15];
(* Stand F3 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[16] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[16] - arrF3_RollTemp_Surface[16]) * 18.5;
arrF3_RollTemp_Surface[16] := arrF3_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[16] := arrF3_RollTemp_Core[16] + (((arrF3_RollTemp_Surface[16] - arrF3_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[16] := arrF3_RollWearProfile_um[16] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[16] := arrF3_ThermalCrownProfile_um[16] - arrF3_RollWearProfile_um[16];
(* Stand F3 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF3_CalculatedCrown_C2 := ((arrF3_NetRollProfile_um[8] + arrF3_NetRollProfile_um[9]) * 0.5) - ((arrF3_NetRollProfile_um[1] + arrF3_NetRollProfile_um[16]) * 0.5);
fF3_CalculatedCrown_C4 := ((arrF3_NetRollProfile_um[4] + arrF3_NetRollProfile_um[13]) * 0.5) - ((arrF3_NetRollProfile_um[1] + arrF3_NetRollProfile_um[8] + arrF3_NetRollProfile_um[9] + arrF3_NetRollProfile_um[16]) * 0.25);

(* Stand F4: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F4 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[1] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[1] - arrF4_RollTemp_Surface[1]) * 18.5;
arrF4_RollTemp_Surface[1] := arrF4_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[1] := arrF4_RollTemp_Core[1] + (((arrF4_RollTemp_Surface[1] - arrF4_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[1] := arrF4_RollWearProfile_um[1] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[1] := arrF4_ThermalCrownProfile_um[1] - arrF4_RollWearProfile_um[1];
(* Stand F4 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[2] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[2] - arrF4_RollTemp_Surface[2]) * 18.5;
arrF4_RollTemp_Surface[2] := arrF4_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[2] := arrF4_RollTemp_Core[2] + (((arrF4_RollTemp_Surface[2] - arrF4_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[2] := arrF4_RollWearProfile_um[2] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[2] := arrF4_ThermalCrownProfile_um[2] - arrF4_RollWearProfile_um[2];
(* Stand F4 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[3] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[3] - arrF4_RollTemp_Surface[3]) * 18.5;
arrF4_RollTemp_Surface[3] := arrF4_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[3] := arrF4_RollTemp_Core[3] + (((arrF4_RollTemp_Surface[3] - arrF4_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[3] := arrF4_RollWearProfile_um[3] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[3] := arrF4_ThermalCrownProfile_um[3] - arrF4_RollWearProfile_um[3];
(* Stand F4 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[4] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[4] - arrF4_RollTemp_Surface[4]) * 18.5;
arrF4_RollTemp_Surface[4] := arrF4_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[4] := arrF4_RollTemp_Core[4] + (((arrF4_RollTemp_Surface[4] - arrF4_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[4] := arrF4_RollWearProfile_um[4] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[4] := arrF4_ThermalCrownProfile_um[4] - arrF4_RollWearProfile_um[4];
(* Stand F4 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[5] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[5] - arrF4_RollTemp_Surface[5]) * 18.5;
arrF4_RollTemp_Surface[5] := arrF4_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[5] := arrF4_RollTemp_Core[5] + (((arrF4_RollTemp_Surface[5] - arrF4_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[5] := arrF4_RollWearProfile_um[5] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[5] := arrF4_ThermalCrownProfile_um[5] - arrF4_RollWearProfile_um[5];
(* Stand F4 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[6] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[6] - arrF4_RollTemp_Surface[6]) * 18.5;
arrF4_RollTemp_Surface[6] := arrF4_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[6] := arrF4_RollTemp_Core[6] + (((arrF4_RollTemp_Surface[6] - arrF4_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[6] := arrF4_RollWearProfile_um[6] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[6] := arrF4_ThermalCrownProfile_um[6] - arrF4_RollWearProfile_um[6];
(* Stand F4 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[7] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[7] - arrF4_RollTemp_Surface[7]) * 18.5;
arrF4_RollTemp_Surface[7] := arrF4_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[7] := arrF4_RollTemp_Core[7] + (((arrF4_RollTemp_Surface[7] - arrF4_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[7] := arrF4_RollWearProfile_um[7] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[7] := arrF4_ThermalCrownProfile_um[7] - arrF4_RollWearProfile_um[7];
(* Stand F4 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[8] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[8] - arrF4_RollTemp_Surface[8]) * 18.5;
arrF4_RollTemp_Surface[8] := arrF4_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[8] := arrF4_RollTemp_Core[8] + (((arrF4_RollTemp_Surface[8] - arrF4_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[8] := arrF4_RollWearProfile_um[8] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[8] := arrF4_ThermalCrownProfile_um[8] - arrF4_RollWearProfile_um[8];
(* Stand F4 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[9] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[9] - arrF4_RollTemp_Surface[9]) * 18.5;
arrF4_RollTemp_Surface[9] := arrF4_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[9] := arrF4_RollTemp_Core[9] + (((arrF4_RollTemp_Surface[9] - arrF4_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[9] := arrF4_RollWearProfile_um[9] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[9] := arrF4_ThermalCrownProfile_um[9] - arrF4_RollWearProfile_um[9];
(* Stand F4 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[10] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[10] - arrF4_RollTemp_Surface[10]) * 18.5;
arrF4_RollTemp_Surface[10] := arrF4_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[10] := arrF4_RollTemp_Core[10] + (((arrF4_RollTemp_Surface[10] - arrF4_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[10] := arrF4_RollWearProfile_um[10] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[10] := arrF4_ThermalCrownProfile_um[10] - arrF4_RollWearProfile_um[10];
(* Stand F4 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[11] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[11] - arrF4_RollTemp_Surface[11]) * 18.5;
arrF4_RollTemp_Surface[11] := arrF4_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[11] := arrF4_RollTemp_Core[11] + (((arrF4_RollTemp_Surface[11] - arrF4_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[11] := arrF4_RollWearProfile_um[11] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[11] := arrF4_ThermalCrownProfile_um[11] - arrF4_RollWearProfile_um[11];
(* Stand F4 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[12] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[12] - arrF4_RollTemp_Surface[12]) * 18.5;
arrF4_RollTemp_Surface[12] := arrF4_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[12] := arrF4_RollTemp_Core[12] + (((arrF4_RollTemp_Surface[12] - arrF4_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[12] := arrF4_RollWearProfile_um[12] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[12] := arrF4_ThermalCrownProfile_um[12] - arrF4_RollWearProfile_um[12];
(* Stand F4 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[13] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[13] - arrF4_RollTemp_Surface[13]) * 18.5;
arrF4_RollTemp_Surface[13] := arrF4_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[13] := arrF4_RollTemp_Core[13] + (((arrF4_RollTemp_Surface[13] - arrF4_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[13] := arrF4_RollWearProfile_um[13] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[13] := arrF4_ThermalCrownProfile_um[13] - arrF4_RollWearProfile_um[13];
(* Stand F4 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[14] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[14] - arrF4_RollTemp_Surface[14]) * 18.5;
arrF4_RollTemp_Surface[14] := arrF4_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[14] := arrF4_RollTemp_Core[14] + (((arrF4_RollTemp_Surface[14] - arrF4_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[14] := arrF4_RollWearProfile_um[14] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[14] := arrF4_ThermalCrownProfile_um[14] - arrF4_RollWearProfile_um[14];
(* Stand F4 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[15] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[15] - arrF4_RollTemp_Surface[15]) * 18.5;
arrF4_RollTemp_Surface[15] := arrF4_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[15] := arrF4_RollTemp_Core[15] + (((arrF4_RollTemp_Surface[15] - arrF4_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[15] := arrF4_RollWearProfile_um[15] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[15] := arrF4_ThermalCrownProfile_um[15] - arrF4_RollWearProfile_um[15];
(* Stand F4 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[16] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[16] - arrF4_RollTemp_Surface[16]) * 18.5;
arrF4_RollTemp_Surface[16] := arrF4_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[16] := arrF4_RollTemp_Core[16] + (((arrF4_RollTemp_Surface[16] - arrF4_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[16] := arrF4_RollWearProfile_um[16] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[16] := arrF4_ThermalCrownProfile_um[16] - arrF4_RollWearProfile_um[16];
(* Stand F4 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF4_CalculatedCrown_C2 := ((arrF4_NetRollProfile_um[8] + arrF4_NetRollProfile_um[9]) * 0.5) - ((arrF4_NetRollProfile_um[1] + arrF4_NetRollProfile_um[16]) * 0.5);
fF4_CalculatedCrown_C4 := ((arrF4_NetRollProfile_um[4] + arrF4_NetRollProfile_um[13]) * 0.5) - ((arrF4_NetRollProfile_um[1] + arrF4_NetRollProfile_um[8] + arrF4_NetRollProfile_um[9] + arrF4_NetRollProfile_um[16]) * 0.25);

(* Stand F5: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F5 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[1] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[1] - arrF5_RollTemp_Surface[1]) * 18.5;
arrF5_RollTemp_Surface[1] := arrF5_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[1] := arrF5_RollTemp_Core[1] + (((arrF5_RollTemp_Surface[1] - arrF5_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[1] := arrF5_RollWearProfile_um[1] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[1] := arrF5_ThermalCrownProfile_um[1] - arrF5_RollWearProfile_um[1];
(* Stand F5 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[2] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[2] - arrF5_RollTemp_Surface[2]) * 18.5;
arrF5_RollTemp_Surface[2] := arrF5_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[2] := arrF5_RollTemp_Core[2] + (((arrF5_RollTemp_Surface[2] - arrF5_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[2] := arrF5_RollWearProfile_um[2] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[2] := arrF5_ThermalCrownProfile_um[2] - arrF5_RollWearProfile_um[2];
(* Stand F5 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[3] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[3] - arrF5_RollTemp_Surface[3]) * 18.5;
arrF5_RollTemp_Surface[3] := arrF5_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[3] := arrF5_RollTemp_Core[3] + (((arrF5_RollTemp_Surface[3] - arrF5_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[3] := arrF5_RollWearProfile_um[3] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[3] := arrF5_ThermalCrownProfile_um[3] - arrF5_RollWearProfile_um[3];
(* Stand F5 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[4] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[4] - arrF5_RollTemp_Surface[4]) * 18.5;
arrF5_RollTemp_Surface[4] := arrF5_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[4] := arrF5_RollTemp_Core[4] + (((arrF5_RollTemp_Surface[4] - arrF5_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[4] := arrF5_RollWearProfile_um[4] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[4] := arrF5_ThermalCrownProfile_um[4] - arrF5_RollWearProfile_um[4];
(* Stand F5 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[5] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[5] - arrF5_RollTemp_Surface[5]) * 18.5;
arrF5_RollTemp_Surface[5] := arrF5_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[5] := arrF5_RollTemp_Core[5] + (((arrF5_RollTemp_Surface[5] - arrF5_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[5] := arrF5_RollWearProfile_um[5] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[5] := arrF5_ThermalCrownProfile_um[5] - arrF5_RollWearProfile_um[5];
(* Stand F5 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[6] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[6] - arrF5_RollTemp_Surface[6]) * 18.5;
arrF5_RollTemp_Surface[6] := arrF5_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[6] := arrF5_RollTemp_Core[6] + (((arrF5_RollTemp_Surface[6] - arrF5_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[6] := arrF5_RollWearProfile_um[6] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[6] := arrF5_ThermalCrownProfile_um[6] - arrF5_RollWearProfile_um[6];
(* Stand F5 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[7] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[7] - arrF5_RollTemp_Surface[7]) * 18.5;
arrF5_RollTemp_Surface[7] := arrF5_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[7] := arrF5_RollTemp_Core[7] + (((arrF5_RollTemp_Surface[7] - arrF5_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[7] := arrF5_RollWearProfile_um[7] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[7] := arrF5_ThermalCrownProfile_um[7] - arrF5_RollWearProfile_um[7];
(* Stand F5 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[8] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[8] - arrF5_RollTemp_Surface[8]) * 18.5;
arrF5_RollTemp_Surface[8] := arrF5_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[8] := arrF5_RollTemp_Core[8] + (((arrF5_RollTemp_Surface[8] - arrF5_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[8] := arrF5_RollWearProfile_um[8] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[8] := arrF5_ThermalCrownProfile_um[8] - arrF5_RollWearProfile_um[8];
(* Stand F5 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[9] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[9] - arrF5_RollTemp_Surface[9]) * 18.5;
arrF5_RollTemp_Surface[9] := arrF5_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[9] := arrF5_RollTemp_Core[9] + (((arrF5_RollTemp_Surface[9] - arrF5_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[9] := arrF5_RollWearProfile_um[9] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[9] := arrF5_ThermalCrownProfile_um[9] - arrF5_RollWearProfile_um[9];
(* Stand F5 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[10] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[10] - arrF5_RollTemp_Surface[10]) * 18.5;
arrF5_RollTemp_Surface[10] := arrF5_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[10] := arrF5_RollTemp_Core[10] + (((arrF5_RollTemp_Surface[10] - arrF5_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[10] := arrF5_RollWearProfile_um[10] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[10] := arrF5_ThermalCrownProfile_um[10] - arrF5_RollWearProfile_um[10];
(* Stand F5 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[11] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[11] - arrF5_RollTemp_Surface[11]) * 18.5;
arrF5_RollTemp_Surface[11] := arrF5_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[11] := arrF5_RollTemp_Core[11] + (((arrF5_RollTemp_Surface[11] - arrF5_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[11] := arrF5_RollWearProfile_um[11] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[11] := arrF5_ThermalCrownProfile_um[11] - arrF5_RollWearProfile_um[11];
(* Stand F5 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[12] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[12] - arrF5_RollTemp_Surface[12]) * 18.5;
arrF5_RollTemp_Surface[12] := arrF5_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[12] := arrF5_RollTemp_Core[12] + (((arrF5_RollTemp_Surface[12] - arrF5_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[12] := arrF5_RollWearProfile_um[12] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[12] := arrF5_ThermalCrownProfile_um[12] - arrF5_RollWearProfile_um[12];
(* Stand F5 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[13] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[13] - arrF5_RollTemp_Surface[13]) * 18.5;
arrF5_RollTemp_Surface[13] := arrF5_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[13] := arrF5_RollTemp_Core[13] + (((arrF5_RollTemp_Surface[13] - arrF5_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[13] := arrF5_RollWearProfile_um[13] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[13] := arrF5_ThermalCrownProfile_um[13] - arrF5_RollWearProfile_um[13];
(* Stand F5 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[14] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[14] - arrF5_RollTemp_Surface[14]) * 18.5;
arrF5_RollTemp_Surface[14] := arrF5_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[14] := arrF5_RollTemp_Core[14] + (((arrF5_RollTemp_Surface[14] - arrF5_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[14] := arrF5_RollWearProfile_um[14] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[14] := arrF5_ThermalCrownProfile_um[14] - arrF5_RollWearProfile_um[14];
(* Stand F5 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[15] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[15] - arrF5_RollTemp_Surface[15]) * 18.5;
arrF5_RollTemp_Surface[15] := arrF5_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[15] := arrF5_RollTemp_Core[15] + (((arrF5_RollTemp_Surface[15] - arrF5_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[15] := arrF5_RollWearProfile_um[15] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[15] := arrF5_ThermalCrownProfile_um[15] - arrF5_RollWearProfile_um[15];
(* Stand F5 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[16] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[16] - arrF5_RollTemp_Surface[16]) * 18.5;
arrF5_RollTemp_Surface[16] := arrF5_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[16] := arrF5_RollTemp_Core[16] + (((arrF5_RollTemp_Surface[16] - arrF5_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[16] := arrF5_RollWearProfile_um[16] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[16] := arrF5_ThermalCrownProfile_um[16] - arrF5_RollWearProfile_um[16];
(* Stand F5 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF5_CalculatedCrown_C2 := ((arrF5_NetRollProfile_um[8] + arrF5_NetRollProfile_um[9]) * 0.5) - ((arrF5_NetRollProfile_um[1] + arrF5_NetRollProfile_um[16]) * 0.5);
fF5_CalculatedCrown_C4 := ((arrF5_NetRollProfile_um[4] + arrF5_NetRollProfile_um[13]) * 0.5) - ((arrF5_NetRollProfile_um[1] + arrF5_NetRollProfile_um[8] + arrF5_NetRollProfile_um[9] + arrF5_NetRollProfile_um[16]) * 0.25);

(* Stand F6: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F6 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[1] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[1] - arrF6_RollTemp_Surface[1]) * 18.5;
arrF6_RollTemp_Surface[1] := arrF6_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[1] := arrF6_RollTemp_Core[1] + (((arrF6_RollTemp_Surface[1] - arrF6_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[1] := arrF6_RollWearProfile_um[1] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[1] := arrF6_ThermalCrownProfile_um[1] - arrF6_RollWearProfile_um[1];
(* Stand F6 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[2] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[2] - arrF6_RollTemp_Surface[2]) * 18.5;
arrF6_RollTemp_Surface[2] := arrF6_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[2] := arrF6_RollTemp_Core[2] + (((arrF6_RollTemp_Surface[2] - arrF6_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[2] := arrF6_RollWearProfile_um[2] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[2] := arrF6_ThermalCrownProfile_um[2] - arrF6_RollWearProfile_um[2];
(* Stand F6 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[3] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[3] - arrF6_RollTemp_Surface[3]) * 18.5;
arrF6_RollTemp_Surface[3] := arrF6_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[3] := arrF6_RollTemp_Core[3] + (((arrF6_RollTemp_Surface[3] - arrF6_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[3] := arrF6_RollWearProfile_um[3] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[3] := arrF6_ThermalCrownProfile_um[3] - arrF6_RollWearProfile_um[3];
(* Stand F6 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[4] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[4] - arrF6_RollTemp_Surface[4]) * 18.5;
arrF6_RollTemp_Surface[4] := arrF6_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[4] := arrF6_RollTemp_Core[4] + (((arrF6_RollTemp_Surface[4] - arrF6_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[4] := arrF6_RollWearProfile_um[4] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[4] := arrF6_ThermalCrownProfile_um[4] - arrF6_RollWearProfile_um[4];
(* Stand F6 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[5] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[5] - arrF6_RollTemp_Surface[5]) * 18.5;
arrF6_RollTemp_Surface[5] := arrF6_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[5] := arrF6_RollTemp_Core[5] + (((arrF6_RollTemp_Surface[5] - arrF6_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[5] := arrF6_RollWearProfile_um[5] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[5] := arrF6_ThermalCrownProfile_um[5] - arrF6_RollWearProfile_um[5];
(* Stand F6 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[6] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[6] - arrF6_RollTemp_Surface[6]) * 18.5;
arrF6_RollTemp_Surface[6] := arrF6_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[6] := arrF6_RollTemp_Core[6] + (((arrF6_RollTemp_Surface[6] - arrF6_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[6] := arrF6_RollWearProfile_um[6] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[6] := arrF6_ThermalCrownProfile_um[6] - arrF6_RollWearProfile_um[6];
(* Stand F6 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[7] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[7] - arrF6_RollTemp_Surface[7]) * 18.5;
arrF6_RollTemp_Surface[7] := arrF6_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[7] := arrF6_RollTemp_Core[7] + (((arrF6_RollTemp_Surface[7] - arrF6_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[7] := arrF6_RollWearProfile_um[7] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[7] := arrF6_ThermalCrownProfile_um[7] - arrF6_RollWearProfile_um[7];
(* Stand F6 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[8] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[8] - arrF6_RollTemp_Surface[8]) * 18.5;
arrF6_RollTemp_Surface[8] := arrF6_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[8] := arrF6_RollTemp_Core[8] + (((arrF6_RollTemp_Surface[8] - arrF6_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[8] := arrF6_RollWearProfile_um[8] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[8] := arrF6_ThermalCrownProfile_um[8] - arrF6_RollWearProfile_um[8];
(* Stand F6 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[9] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[9] - arrF6_RollTemp_Surface[9]) * 18.5;
arrF6_RollTemp_Surface[9] := arrF6_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[9] := arrF6_RollTemp_Core[9] + (((arrF6_RollTemp_Surface[9] - arrF6_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[9] := arrF6_RollWearProfile_um[9] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[9] := arrF6_ThermalCrownProfile_um[9] - arrF6_RollWearProfile_um[9];
(* Stand F6 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[10] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[10] - arrF6_RollTemp_Surface[10]) * 18.5;
arrF6_RollTemp_Surface[10] := arrF6_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[10] := arrF6_RollTemp_Core[10] + (((arrF6_RollTemp_Surface[10] - arrF6_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[10] := arrF6_RollWearProfile_um[10] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[10] := arrF6_ThermalCrownProfile_um[10] - arrF6_RollWearProfile_um[10];
(* Stand F6 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[11] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[11] - arrF6_RollTemp_Surface[11]) * 18.5;
arrF6_RollTemp_Surface[11] := arrF6_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[11] := arrF6_RollTemp_Core[11] + (((arrF6_RollTemp_Surface[11] - arrF6_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[11] := arrF6_RollWearProfile_um[11] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[11] := arrF6_ThermalCrownProfile_um[11] - arrF6_RollWearProfile_um[11];
(* Stand F6 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[12] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[12] - arrF6_RollTemp_Surface[12]) * 18.5;
arrF6_RollTemp_Surface[12] := arrF6_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[12] := arrF6_RollTemp_Core[12] + (((arrF6_RollTemp_Surface[12] - arrF6_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[12] := arrF6_RollWearProfile_um[12] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[12] := arrF6_ThermalCrownProfile_um[12] - arrF6_RollWearProfile_um[12];
(* Stand F6 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[13] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[13] - arrF6_RollTemp_Surface[13]) * 18.5;
arrF6_RollTemp_Surface[13] := arrF6_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[13] := arrF6_RollTemp_Core[13] + (((arrF6_RollTemp_Surface[13] - arrF6_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[13] := arrF6_RollWearProfile_um[13] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[13] := arrF6_ThermalCrownProfile_um[13] - arrF6_RollWearProfile_um[13];
(* Stand F6 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[14] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[14] - arrF6_RollTemp_Surface[14]) * 18.5;
arrF6_RollTemp_Surface[14] := arrF6_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[14] := arrF6_RollTemp_Core[14] + (((arrF6_RollTemp_Surface[14] - arrF6_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[14] := arrF6_RollWearProfile_um[14] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[14] := arrF6_ThermalCrownProfile_um[14] - arrF6_RollWearProfile_um[14];
(* Stand F6 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[15] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[15] - arrF6_RollTemp_Surface[15]) * 18.5;
arrF6_RollTemp_Surface[15] := arrF6_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[15] := arrF6_RollTemp_Core[15] + (((arrF6_RollTemp_Surface[15] - arrF6_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[15] := arrF6_RollWearProfile_um[15] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[15] := arrF6_ThermalCrownProfile_um[15] - arrF6_RollWearProfile_um[15];
(* Stand F6 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[16] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[16] - arrF6_RollTemp_Surface[16]) * 18.5;
arrF6_RollTemp_Surface[16] := arrF6_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[16] := arrF6_RollTemp_Core[16] + (((arrF6_RollTemp_Surface[16] - arrF6_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[16] := arrF6_RollWearProfile_um[16] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[16] := arrF6_ThermalCrownProfile_um[16] - arrF6_RollWearProfile_um[16];
(* Stand F6 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF6_CalculatedCrown_C2 := ((arrF6_NetRollProfile_um[8] + arrF6_NetRollProfile_um[9]) * 0.5) - ((arrF6_NetRollProfile_um[1] + arrF6_NetRollProfile_um[16]) * 0.5);
fF6_CalculatedCrown_C4 := ((arrF6_NetRollProfile_um[4] + arrF6_NetRollProfile_um[13]) * 0.5) - ((arrF6_NetRollProfile_um[1] + arrF6_NetRollProfile_um[8] + arrF6_NetRollProfile_um[9] + arrF6_NetRollProfile_um[16]) * 0.25);

(* Stand F7: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F7 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[1] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[1] - arrF7_RollTemp_Surface[1]) * 18.5;
arrF7_RollTemp_Surface[1] := arrF7_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[1] := arrF7_RollTemp_Core[1] + (((arrF7_RollTemp_Surface[1] - arrF7_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[1] := arrF7_RollWearProfile_um[1] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[1] := arrF7_ThermalCrownProfile_um[1] - arrF7_RollWearProfile_um[1];
(* Stand F7 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[2] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[2] - arrF7_RollTemp_Surface[2]) * 18.5;
arrF7_RollTemp_Surface[2] := arrF7_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[2] := arrF7_RollTemp_Core[2] + (((arrF7_RollTemp_Surface[2] - arrF7_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[2] := arrF7_RollWearProfile_um[2] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[2] := arrF7_ThermalCrownProfile_um[2] - arrF7_RollWearProfile_um[2];
(* Stand F7 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[3] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[3] - arrF7_RollTemp_Surface[3]) * 18.5;
arrF7_RollTemp_Surface[3] := arrF7_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[3] := arrF7_RollTemp_Core[3] + (((arrF7_RollTemp_Surface[3] - arrF7_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[3] := arrF7_RollWearProfile_um[3] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[3] := arrF7_ThermalCrownProfile_um[3] - arrF7_RollWearProfile_um[3];
(* Stand F7 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[4] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[4] - arrF7_RollTemp_Surface[4]) * 18.5;
arrF7_RollTemp_Surface[4] := arrF7_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[4] := arrF7_RollTemp_Core[4] + (((arrF7_RollTemp_Surface[4] - arrF7_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[4] := arrF7_RollWearProfile_um[4] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[4] := arrF7_ThermalCrownProfile_um[4] - arrF7_RollWearProfile_um[4];
(* Stand F7 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[5] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[5] - arrF7_RollTemp_Surface[5]) * 18.5;
arrF7_RollTemp_Surface[5] := arrF7_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[5] := arrF7_RollTemp_Core[5] + (((arrF7_RollTemp_Surface[5] - arrF7_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[5] := arrF7_RollWearProfile_um[5] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[5] := arrF7_ThermalCrownProfile_um[5] - arrF7_RollWearProfile_um[5];
(* Stand F7 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[6] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[6] - arrF7_RollTemp_Surface[6]) * 18.5;
arrF7_RollTemp_Surface[6] := arrF7_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[6] := arrF7_RollTemp_Core[6] + (((arrF7_RollTemp_Surface[6] - arrF7_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[6] := arrF7_RollWearProfile_um[6] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[6] := arrF7_ThermalCrownProfile_um[6] - arrF7_RollWearProfile_um[6];
(* Stand F7 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[7] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[7] - arrF7_RollTemp_Surface[7]) * 18.5;
arrF7_RollTemp_Surface[7] := arrF7_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[7] := arrF7_RollTemp_Core[7] + (((arrF7_RollTemp_Surface[7] - arrF7_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[7] := arrF7_RollWearProfile_um[7] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[7] := arrF7_ThermalCrownProfile_um[7] - arrF7_RollWearProfile_um[7];
(* Stand F7 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[8] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[8] - arrF7_RollTemp_Surface[8]) * 18.5;
arrF7_RollTemp_Surface[8] := arrF7_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[8] := arrF7_RollTemp_Core[8] + (((arrF7_RollTemp_Surface[8] - arrF7_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[8] := arrF7_RollWearProfile_um[8] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[8] := arrF7_ThermalCrownProfile_um[8] - arrF7_RollWearProfile_um[8];
(* Stand F7 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[9] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[9] - arrF7_RollTemp_Surface[9]) * 18.5;
arrF7_RollTemp_Surface[9] := arrF7_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[9] := arrF7_RollTemp_Core[9] + (((arrF7_RollTemp_Surface[9] - arrF7_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[9] := arrF7_RollWearProfile_um[9] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[9] := arrF7_ThermalCrownProfile_um[9] - arrF7_RollWearProfile_um[9];
(* Stand F7 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[10] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[10] - arrF7_RollTemp_Surface[10]) * 18.5;
arrF7_RollTemp_Surface[10] := arrF7_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[10] := arrF7_RollTemp_Core[10] + (((arrF7_RollTemp_Surface[10] - arrF7_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[10] := arrF7_RollWearProfile_um[10] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[10] := arrF7_ThermalCrownProfile_um[10] - arrF7_RollWearProfile_um[10];
(* Stand F7 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[11] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[11] - arrF7_RollTemp_Surface[11]) * 18.5;
arrF7_RollTemp_Surface[11] := arrF7_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[11] := arrF7_RollTemp_Core[11] + (((arrF7_RollTemp_Surface[11] - arrF7_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[11] := arrF7_RollWearProfile_um[11] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[11] := arrF7_ThermalCrownProfile_um[11] - arrF7_RollWearProfile_um[11];
(* Stand F7 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[12] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[12] - arrF7_RollTemp_Surface[12]) * 18.5;
arrF7_RollTemp_Surface[12] := arrF7_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[12] := arrF7_RollTemp_Core[12] + (((arrF7_RollTemp_Surface[12] - arrF7_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[12] := arrF7_RollWearProfile_um[12] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[12] := arrF7_ThermalCrownProfile_um[12] - arrF7_RollWearProfile_um[12];
(* Stand F7 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[13] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[13] - arrF7_RollTemp_Surface[13]) * 18.5;
arrF7_RollTemp_Surface[13] := arrF7_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[13] := arrF7_RollTemp_Core[13] + (((arrF7_RollTemp_Surface[13] - arrF7_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[13] := arrF7_RollWearProfile_um[13] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[13] := arrF7_ThermalCrownProfile_um[13] - arrF7_RollWearProfile_um[13];
(* Stand F7 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[14] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[14] - arrF7_RollTemp_Surface[14]) * 18.5;
arrF7_RollTemp_Surface[14] := arrF7_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[14] := arrF7_RollTemp_Core[14] + (((arrF7_RollTemp_Surface[14] - arrF7_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[14] := arrF7_RollWearProfile_um[14] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[14] := arrF7_ThermalCrownProfile_um[14] - arrF7_RollWearProfile_um[14];
(* Stand F7 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[15] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[15] - arrF7_RollTemp_Surface[15]) * 18.5;
arrF7_RollTemp_Surface[15] := arrF7_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[15] := arrF7_RollTemp_Core[15] + (((arrF7_RollTemp_Surface[15] - arrF7_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[15] := arrF7_RollWearProfile_um[15] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[15] := arrF7_ThermalCrownProfile_um[15] - arrF7_RollWearProfile_um[15];
(* Stand F7 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[16] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[16] - arrF7_RollTemp_Surface[16]) * 18.5;
arrF7_RollTemp_Surface[16] := arrF7_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[16] := arrF7_RollTemp_Core[16] + (((arrF7_RollTemp_Surface[16] - arrF7_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[16] := arrF7_RollWearProfile_um[16] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[16] := arrF7_ThermalCrownProfile_um[16] - arrF7_RollWearProfile_um[16];
(* Stand F7 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF7_CalculatedCrown_C2 := ((arrF7_NetRollProfile_um[8] + arrF7_NetRollProfile_um[9]) * 0.5) - ((arrF7_NetRollProfile_um[1] + arrF7_NetRollProfile_um[16]) * 0.5);
fF7_CalculatedCrown_C4 := ((arrF7_NetRollProfile_um[4] + arrF7_NetRollProfile_um[13]) * 0.5) - ((arrF7_NetRollProfile_um[1] + arrF7_NetRollProfile_um[8] + arrF7_NetRollProfile_um[9] + arrF7_NetRollProfile_um[16]) * 0.25);

(* Exit Strip Profile Crown & Residual Flatness *)
fExitStripProfileCrownC2_um := fF7_CalculatedCrown_C2;
fExitStripProfileCrownC4_um := fF7_CalculatedCrown_C4;
fExitStripResidualFlatness_I := ((fExitStripProfileCrownC2_um - fRefStripTargetCrown_C2) * 1.25) + (fExitStripProfileCrownC4_um * 0.85);

(* Multi-Zone Strip Cooling Spray Controls *)
fTempRealCalc1 := fExitFinishingTempVoted_degC - fRefFinishingTemp_FDT;
fDescalingHeaderControlCmd := 100.0;
fInterstandCoolingDuty_F1F2 := LIMIT(10.0, 50.0 + (fTempRealCalc1 * 0.8), 100.0);
fInterstandCoolingDuty_F2F3 := LIMIT(10.0, 50.0 + (fTempRealCalc1 * 0.8), 100.0);
fInterstandCoolingDuty_F3F4 := LIMIT(10.0, 45.0 + (fTempRealCalc1 * 0.7), 100.0);
fInterstandCoolingDuty_F4F5 := LIMIT(10.0, 40.0 + (fTempRealCalc1 * 0.6), 100.0);
fInterstandCoolingDuty_F5F6 := LIMIT(10.0, 35.0 + (fTempRealCalc1 * 0.5), 100.0);
fInterstandCoolingDuty_F6F7 := LIMIT(10.0, 30.0 + (fTempRealCalc1 * 0.4), 100.0);
